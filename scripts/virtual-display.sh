#!/usr/bin/env bash
# Run only disposable fixture processes on a private X server.
set -euo pipefail
cd "$(dirname "$0")/.."
tools=$PWD/build/deps/tools/usr
export PATH="$tools/bin:$PATH"
export LD_LIBRARY_PATH="$tools/lib64${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
scratch=$(mktemp -d)
export HOME=$scratch XDG_CONFIG_HOME=$scratch/config XDG_CACHE_HOME=$scratch/cache XDG_STATE_HOME=$scratch/state XDG_RUNTIME_DIR=$scratch/runtime XAUTHORITY=$scratch/auth
mkdir -p "$XDG_RUNTIME_DIR" "$HOME/notes" verification/screenshots
cp -R fixtures/. "$HOME/notes/"
unset WAYLAND_DISPLAY DBUS_SESSION_BUS_ADDRESS
export DISPLAY=:$((100 + RANDOM % 5000))
touch "$XAUTHORITY"
xauth add "$DISPLAY" . "$(openssl rand -hex 16)"
Xvfb "$DISPLAY" -noreset -screen 0 ${SCREEN:-1920x1080}x24 -nolisten tcp -auth "$XAUTHORITY" > "$scratch/x.log" 2>&1 &
server=$!
cleanup() {
    if [[ -n ${app:-} ]]; then kill "$app" 2>/dev/null || :; fi
    kill "$server" 2>/dev/null || :
    rm -rf "$scratch"
}
trap cleanup EXIT
sleep .4
kill -0 "$server" || { cat "$scratch/x.log"; exit 1; }
bin=${BLOODMARK_BIN:-build/linux-x86_64/bloodmark}
if [[ ${DPI:-96} != 96 ]]; then echo "Xft.dpi: $DPI" | xrdb -merge; fi
if [[ ${LARGE:-0} = 1 ]]; then awk 'BEGIN{for(i=0;i<10000;i++)print i%8==0?"# Chapter "i:i%2?"English اردو français 日本語":""}' > "$HOME/notes/Essays/The quiet hours.md"; fi
start=$(date +%s%N)
"$bin" "$HOME/notes" "$HOME/notes/Essays/The quiet hours.md" > "$scratch/editor.log" 2>&1 &
app=$!
if ! command -v xdotool >/dev/null || ! xdotool version >/dev/null 2>&1; then
    sleep 3
    cat "$scratch/editor.log"
    kill -0 "$app"
    import -window root verification/screenshots/initial.png
    exit
fi
for i in {1..200}; do
    id=$(xdotool search --onlyvisible --name Bloodmark 2>/dev/null | head -1 || :)
    if [[ -n "$id" ]]; then break; fi
    kill -0 "$app" 2>/dev/null || { cat "$scratch/editor.log"; exit 1; }
    sleep .05
done
test -n "$id" || { cat "$scratch/editor.log"; exit 1; }
echo "Window visible after $((($(date +%s%N)-start)/1000000)) ms"
xdotool windowfocus "$id" windowsize "$id" "${WIDTH:-1122}" "${HEIGHT:-701}"
sleep 1
cat "$scratch/editor.log"
out=verification/screenshots
shot() {
    sleep .35
    import -window "$id" "$out/$1.png"
}
key() { xdotool key --clearmodifiers "$@"; sleep .2; }
click() { xdotool mousemove --window "$id" "$1" "$2" click 1; sleep .2; }
if [[ ${1:-} != suite ]]; then
    shot "${1:-smoke}"
    ps -o rss,time,etime -p "$app"
    exit
fi
# Exercise real menu, layout and input events. No screenshots are synthesized.
xdotool mousemove --window "$id" 111 378 click 3
sleep .3
key Return
click 592 498
key End
shot dark-split
grep -E '^(Rss|Private_Clean|Private_Dirty|Pss):' "/proc/$app/smaps_rollup"
ticks() { awk '{print $14+$15}' "/proc/$app/stat"; }
prior=$(ticks)
sleep 10
echo "Idle CPU ticks $(( $(ticks) - prior )) over 10s, CLK_TCK $(getconf CLK_TCK)"
key ctrl+1; shot dark-source
key ctrl+3; shot dark-preview
key ctrl+2; click 220 674; shot light-split
key ctrl+1; shot light-source
key ctrl+3; shot light-preview
key ctrl+2; click 220 674
key ctrl+comma; shot settings
key Return; shot appearance
key Return; shot themes
key Down; shot theme-preview
key Escape
key ctrl+shift+p; shot palette
key Escape
key ctrl+h; xdotool type --delay 80 'page'; shot replace
key Escape
click 1086 677; shot focus
key Escape
xdotool windowsize "$id" 800 520
shot narrow
for spec in 1280x720 1366x768 1600x900 1920x1080 2560x1440 3840x2160; do
    xdotool windowsize "$id" "${spec%x*}" "${spec#*x}"
    shot "size-$spec"
done
xdotool windowsize "$id" 1122 701
sleep .3
key ctrl+n; click 377 139
xdotool type --delay 60 'Unsaved draft'
shot unsaved
key ctrl+shift+p; xdotool type --delay 50 'close workspace'; key Return
key ctrl+n
shot empty
grep -E '^(VmHWM|VmRSS):' "/proc/$app/status"
cat "$scratch/editor.log"
