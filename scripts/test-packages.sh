#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$PWD/build/deps/tools/usr/bin:$PATH"
dist=${BLOODMARK_DIST:-$PWD/build/dist}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
(
    cd "$dist"
    sha256sum -c SHA256SUMS
    tar -C "$work" -xzf Bloodmark-0.1.0-linux-x86_64.tar.gz
    dpkg-deb -x bloodmark_0.1.0-3_amd64.deb "$work/deb"
    cd "$work"
    "$dist/Bloodmark-x86_64.AppImage" --appimage-extract >/dev/null
    mkdir rpm
    cd rpm
    rpm2cpio "$dist/bloodmark-0.1.0-3.x86_64.rpm" | cpio -idm
)
for entry in deb/usr/bin/bloodmark rpm/usr/bin/bloodmark squashfs-root/AppRun; do
    cmp "$work/bloodmark/bloodmark" "$work/$entry"
done
echo "Verified identical executable in all four Linux x86-64 packages"
for spec in bloodmark/bloodmark deb/usr/bin/bloodmark rpm/usr/bin/bloodmark squashfs-root/AppRun; do
    echo "Launching $spec"
    BLOODMARK_BIN="$work/$spec" scripts/virtual-display.sh "package-${spec%%/*}"
    if [[ ${CHECK_SHORTCUTS:-0} == 1 ]]; then
        BLOODMARK_BIN="$work/$spec" verification/tools/shortcuts.sh
    fi
done
