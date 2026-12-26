#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
[[ $(uname -sm) == 'Linux x86_64' ]]
base=$PWD
export PATH="$PWD/build/deps/tools/usr/bin:$PATH"
temp=$(mktemp -d "$PWD/build/pack.XXXXXXXX")
trap 'rm -rf "$temp"' EXIT
out=${BLOODMARK_DIST:-$PWD/build/dist}
mkdir -p "$out"
source_dir=$PWD/build/linux-x86_64
target=$temp/root/usr/lib/bloodmark
prefix=$temp/root/usr
mkdir -p "$target" "$prefix/bin" "$prefix/share/applications" "$prefix/share/icons/hicolor/scalable/apps"
cp -a "$source_dir"/{assets,licenses,lib,bloodmark} "$target/"
ln -s ../lib/bloodmark/bloodmark "$prefix/bin/bloodmark"
cp packaging/bloodmark.desktop "$prefix/share/applications/"
cp assets/bloodmark.svg "$prefix/share/icons/hicolor/scalable/apps/"
cp "$target/bloodmark" build/bloodmark-unstripped
strip --strip-unneeded "$target/bloodmark" "$target/lib/libwgpu_native.so"
ldd "$target/bloodmark" | grep -F "$target/lib/libwgpu_native.so"
tar -C "$prefix/lib" -czf "$out/Bloodmark-0.1.0-linux-x86_64.tar.gz" bloodmark
if command -v dpkg-deb >/dev/null; then
    mkdir "$temp/root/DEBIAN"
    cat > "$temp/root/DEBIAN/control" <<'DEB'
Package: bloodmark
Version: 0.1.0-3
Architecture: amd64
Maintainer: Bloodmark <ChSab178@users.noreply.github.com>
Depends: libc6 (>= 2.38), libwayland-client0, libxkbcommon0, libxcb1, libxcb-randr0, libharfbuzz0b, libfontconfig1, libfreetype6, libvulkan1, libgcc-s1
Recommends: zenity, xdg-utils
Description: Native Markdown editor for development testing
DEB
    dpkg-deb --root-owner-group -Zxz -z5 --build "$temp/root" "$out/bloodmark_0.1.0-3_amd64.deb"
    dpkg-deb -x "$out/bloodmark_0.1.0-3_amd64.deb" "$temp/deb"
    cmp "$temp/deb/usr/bin/bloodmark" "$target/bloodmark"
fi
if [[ -x build/deps/appimagetool-x86_64.AppImage ]]; then
    echo 'e8c1169c4af66c3184d7ee110713d4be04befe671fa358e2c1591ee840553b03  build/deps/appimagetool-x86_64.AppImage
617aa77314d57c8b8e4fae9c3f0b35af7b30d5529cb69e98f64f92510ed98a46  build/deps/runtime-x86_64' | sha256sum -c -
    mkdir "$temp/AppDir"
    cp -a "$prefix" "$temp/AppDir/"
    cp packaging/bloodmark.desktop assets/bloodmark.svg assets/bloodmark.png "$temp/AppDir/"
    ln -s usr/bin/bloodmark "$temp/AppDir/AppRun"
    ARCH=x86_64 build/deps/appimagetool-x86_64.AppImage --appimage-extract-and-run --runtime-file "$base/build/deps/runtime-x86_64" "$temp/AppDir" "$out/Bloodmark-x86_64.AppImage"
    (cd "$temp"; "$out/Bloodmark-x86_64.AppImage" --appimage-extract >/dev/null; cmp squashfs-root/AppRun "$target/bloodmark")
fi
if command -v rpmbuild >/dev/null; then
    rpmbuild -bb --define "_tmppath $temp" --define "_topdir $temp/rpm" --define "stage $temp/root" --define "__os_install_post %{nil}" --define "__check_files %{nil}" --define "_build_id_links none" packaging/bloodmark.spec
    cp "$temp"/rpm/RPMS/x86_64/*.rpm "$out"
    rpm -qpl "$out/bloodmark-0.1.0-3.x86_64.rpm" | grep '/usr/lib/bloodmark/bloodmark'
fi
(cd "$out" && sha256sum Bloodmark* bloodmark* >SHA256SUMS && sha256sum -c SHA256SUMS)
