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
Xvfb "$DISPLAY" -screen 0 1920x1080x24 -nolisten tcp -auth "$XAUTHORITY" > "$scratch/x.log" 2>&1 &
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
xdotool windowfocus "$id" windowsize "$id" 1122 701
sleep 1
cat "$scratch/editor.log"
import -window "$id" verification/screenshots/initial.png
ps -o rss,time,etime -p "$app"
