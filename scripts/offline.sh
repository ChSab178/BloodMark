#!/bin/sh
# Compile from a temporary workspace with the tagged upstream source subset.
set -eu
cd "$(dirname "$0")/.."
base=$PWD
blood=${BLOOD:-blood}
if ! command -v "$blood" >/dev/null; then blood="$HOME/.blood/bin/blood"; fi
temp=$(mktemp -d "${TMPDIR:-/tmp}/bloodmark-build.XXXXXXXX")
trap 'rm -rf "$temp"' EXIT
mkdir "$temp/src" "$temp/src/app"
if command -v sha256sum >/dev/null; then sha256sum -c vendor/SHA256SUMS; else shasum -a 256 -c vendor/SHA256SUMS; fi
tar -C "$temp/src" -xzf vendor/blood-0.0.23-src.tar.gz
cp vendor/shaders.metallib "$temp/src/pkg/ui/mac/"
cp -R src tests "$temp/src/app/"
sed 's/, source: .Blood//g;s/, allow_callbacks: \["blood_ui_live_relayout_cb"\]//' package.blood > "$temp/src/app/package.blood"
if [ "$(uname -s)" = Linux ]; then
    (cd "$temp/src" && git apply --no-index "$base/packaging/wayland.patch")
fi
cd "$temp/src/app"
mkdir -p "$base/build"
export BLOOD_DB="$base/build/offline-db"
case ${1:-test} in
 intel)
    test "$(uname -s)" = Darwin
    "$blood" build bloodmark.main --release --target macos-x64 -o bloodmark-intel
    cp bloodmark-intel "$base/build/" ;;
 bench)
    cp "$base/benchmarks/bench.blood" measure.blood
    echo "namespace bloodmark.perf" > entry.blood
    echo "pub fn main() needs { std.sys.Stdio, std.sys.Env, std.sys.Fs } fails { std.sys.IoError } { bloodmark.benchmark()? }" >> entry.blood
    "$blood" build bloodmark.perf.main --release -o benchmark
    cp benchmark "$base/build/" ;;
 test) "$blood" test --engine native --show-output ;;
 check) "$blood" check && "$blood" lint ;;
 dev|release)
    if [ "$(uname -s)" = Linux ]; then
        test -f "$base/build/deps/wgpu/lib/libwgpu_native.so" || { echo "Run scripts/renderer.sh first" >&2; exit 1; }
        export BLOOD_CC="$base/scripts/wgpu-cc" BLOOD_CPU=generic
    fi
    target="$base/build/$(uname -s | tr '[:upper:]' '[:lower:]')-$(uname -m)"
    mkdir -p "$target"
    "$blood" build bloodmark.main "--$1" -o bloodmark
    cp bloodmark "$target/"
    if [ "$(uname -s)" = Linux ]; then
        mkdir -p "$target/lib"
        cp "$base/build/deps/wgpu/lib/libwgpu_native.so" "$target/lib/"
        ldd "$target/bloodmark" | grep "libwgpu_native.*=> .*lib/libwgpu_native"
    fi
    cp -R "$base/assets" "$base/licenses" "$target/"
    echo "$target/bloodmark" ;;
 *) echo 'Choose test, check, dev or release' >&2; exit 1 ;;
esac
