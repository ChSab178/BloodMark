#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tools=$PWD/build/deps/wayland/usr
export PATH="$tools/bin:$PATH" LD_LIBRARY_PATH="$tools/lib64${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
export HOME=$scratch XDG_RUNTIME_DIR=$scratch XDG_CACHE_HOME=$scratch/cache XDG_CONFIG_HOME=$scratch/config
export WLR_BACKENDS=headless WLR_HEADLESS_OUTPUTS=1 WLR_RENDERER=pixman
unset DISPLAY WAYLAND_DISPLAY DBUS_SESSION_BUS_ADDRESS
cp -R fixtures "$HOME/notes"
mkdir -p verification/screenshots
timeout 15s cage -- bash -ec '
    unset DISPLAY
    "${BLOODMARK_BIN:-build/linux-x86_64/bloodmark}" "$HOME/notes" "$HOME/notes/Essays/The quiet hours.md" &
    pid=$!
    trap "kill $pid 2>/dev/null || true" EXIT
    sleep 3
    kill -0 "$pid"
    grim verification/screenshots/wayland.png
    ps -o rss,etime -p "$pid"
'
test -s verification/screenshots/wayland.png
