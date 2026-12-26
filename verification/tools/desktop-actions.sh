#!/usr/bin/env bash
# X11 integration against a throwaway home. All keystrokes stay on xvfb-run.
set -euo pipefail
cd "$(dirname "$0")/../.."
tools="$PWD/build/deps/tools/usr"
export PATH="$tools/bin:$PATH" LD_LIBRARY_PATH="$tools/lib64${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
if [[ ${BLOODMARK_GUI_TEST:-} != isolated || ${1:-} != isolated ]]; then
    export BLOODMARK_GUI_TEST=isolated
    exec xvfb-run -a -s "-screen 0 1920x1080x24 -nolisten tcp -noreset" bash "$0" isolated
fi
unset WAYLAND_DISPLAY DBUS_SESSION_BUS_ADDRESS
scratch=$(mktemp -d)
export HOME="$scratch" XDG_CONFIG_HOME="$scratch/config" XDG_CACHE_HOME="$scratch/cache" XDG_STATE_HOME="$scratch/state" XDG_RUNTIME_DIR="$scratch" XDG_DATA_HOME="$scratch/data" GTK_USE_PORTAL=0 GSETTINGS_BACKEND=memory
trap 'if [[ -n ${app:-} ]]; then kill "$app" 2>/dev/null || :; fi; rm -rf "$scratch"' EXIT
cp -R fixtures "$HOME/notes"
file="$HOME/notes/Essays/The quiet hours.md"
app_bin=build/linux-$(uname -m)/bloodmark
"$app_bin" "$HOME/notes" "$file" > "$HOME/log" 2>&1 &
app=$!
id=$(timeout 8 xdotool search --onlyvisible --sync --name Bloodmark | head -1)
xdotool windowfocus "$id" windowsize "$id" 1122 701
key() { xdotool key --clearmodifiers "$1"; sleep .25; }
type_text() { xdotool type --delay 40 "$1"; sleep .35; }
choose_file() {
    sleep .8
    local dialog
    dialog=$(timeout 5 xdotool search --onlyvisible --sync --class zenity | head -1)
    xdotool windowfocus "$dialog"
    key ctrl+l
    key ctrl+a
    type_text "$1"
    # Remove any tail proposed by the GTK location entry.
    key shift+End
    key Delete
    key Return
    sleep 1
    xdotool windowfocus "$id"
}
sleep .8
xdotool mousemove --window "$id" 550 498 click 1
key ctrl+a
key ctrl+c
key ctrl+n
xdotool mousemove --window "$id" 380 138 click 1
key ctrl+v
sleep .6
grep -Fq 'The quiet hours' "$HOME/.bloodmark/session.json"
key ctrl+shift+s
choose_file "$HOME/copied.md"
cmp "$file" "$HOME/copied.md"
echo "Clipboard and Save as match the Markdown fixture"
for ext in html md txt; do
    key ctrl+shift+e
    if [[ $ext != html ]]; then key Down; fi
    if [[ $ext == txt ]]; then key Down; fi
    key Return
    dest="$HOME/export.$ext"
    choose_file "$dest"
    test -s "$dest"
    grep -Fq 'The quiet hours' "$dest"
    case "$ext" in
        html) grep -q '<h1' "$dest"; grep -q 'Content-Security-Policy' "$dest" ;;
        md) cmp "$file" "$dest" ;;
        txt) if grep -Fq '**writing**' "$dest"; then exit 1; fi ;;
    esac
    echo "Verified $ext export"
done
key ctrl+comma
key Return
key Down
key Down
key Return
cp examples/ember.bloodtheme.json "$HOME/ember.json"
choose_file "$HOME/ember.json"
cmp "$HOME/ember.json" "$HOME/.bloodmark/themes/local.ember.bloodtheme.json"
grep -Fq local.ember "$HOME/.bloodmark/appearance.json"
echo "Installed Ember and persisted active theme"
key Escape
key ctrl+shift+p
type_text "quit"
key Return
wait "$app"
app=""
"$app_bin" >"$HOME/log" 2>&1 &
app=$!
id=$(timeout 8 xdotool search --onlyvisible --sync --name Bloodmark | head -1)
xdotool windowfocus "$id" windowsize "$id" 1122 701
sleep 1
key ctrl+shift+p
type_text "color theme"
key Return
sleep .5
import -window "$id" verification/screenshots/installed-theme.png
grep -Fq local.ember "$HOME/.bloodmark/appearance.json"
echo "Relaunched and opened installed theme browser"
