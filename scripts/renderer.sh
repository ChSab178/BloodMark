#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
case $(uname -m) in
 x86_64) sha=95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a ;;
 aarch64) sha=015fcdf1dbae82e614a783cc38017e5399ae0927a889fe9b69c9b664bc61b47a ;;
 *) exit 1 ;;
esac
mkdir -p build/deps
cd build/deps
file="wgpu-linux-$(uname -m)-release.zip"
if ! test -f "$file"; then
    curl -fLsS --retry 2 "https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/$file" -o "$file.part"
    mv "$file.part" "$file"
fi
echo "$sha  $file" | sha256sum -c -
unzip -oq "$file" -d wgpu
