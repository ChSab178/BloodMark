#!/bin/bash
set -eu
export PATH="$PWD/build/deps/tools/usr/bin:$PWD/build/deps/wayland/usr/bin:$PATH" LD_LIBRARY_PATH="$PWD/build/deps/tools/usr/lib64:$PWD/build/deps/wayland/usr/lib64"
export VK_DRIVER_FILES=${VK_DRIVER_FILES:-/usr/share/vulkan/icd.d/lvp_icd.x86_64.json}
if [[ ${1:-} != private ]]; then exec xvfb-run -a -s "-screen 0 1600x1000x24 -noreset -nolisten tcp" bash "$0" private; fi
tmp=$(mktemp -d)
export HOME=$tmp XDG_RUNTIME_DIR=$tmp XDG_CACHE_HOME=$tmp/cache XDG_CONFIG_HOME=$tmp/config XDG_STATE_HOME=$tmp/state WLR_BACKENDS=x11 WLR_RENDERER=pixman
unset WAYLAND_DISPLAY DBUS_SESSION_BUS_ADDRESS
cp -r fixtures "$tmp/notes"
cage -- bash -c 'unset DISPLAY; exec "${BLOODMARK_BIN:-build/linux-x86_64/bloodmark}" "$HOME/notes" "$HOME/notes/Essays/The quiet hours.md"' >"$tmp/log" 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true; rm -rf "$tmp"' EXIT
sleep 3
id=$(xdotool search --onlyvisible --name ".*"|tail -1)

xdotool windowfocus "$id"
xdotool mousemove --window "$id" 411 137 click 1
file="$HOME/notes/Essays/The quiet hours.md"
key() { xdotool key --clearmodifiers "$1"; sleep .23; }
expect() { key ctrl+s; cmp "$tmp/expected" "$file"; }
key ctrl+a
import -window "$id" verification/screenshots/select-all.png
key ctrl+c
xdotool type --delay 90 'one two'
sleep .4
printf 'one two' >"$tmp/expected"
expect
key ctrl+Home
key ctrl+shift+Right
key ctrl+b
printf '**one** two' >"$tmp/expected"
expect
key ctrl+z
printf 'one two' >"$tmp/expected"
expect
key ctrl+End
key ctrl+BackSpace
printf 'one ' >"$tmp/expected"
expect
key ctrl+a
key ctrl+v
cp "fixtures/Essays/The quiet hours.md" "$tmp/expected"
expect
key ctrl+a
key ctrl+x
: >"$tmp/expected"
expect
key ctrl+z
cp "fixtures/Essays/The quiet hours.md" "$tmp/expected"
expect
key ctrl+shift+z
: >"$tmp/expected"
expect
key ctrl+v
cp "fixtures/Essays/The quiet hours.md" "$tmp/expected"
expect
check_zoom() {
    key "$1"
    grep -Fq "\"scale\":$2" "$HOME/.bloodmark/appearance.json"
}
check_zoom ctrl+equal 105
check_zoom ctrl+shift+equal 110
check_zoom ctrl+0 100
check_zoom ctrl+minus 95
key ctrl+comma
check_zoom ctrl+0 100
key Escape
expect
echo "Wayland shortcut checks passed"
