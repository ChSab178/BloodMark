#!/usr/bin/env bash
# Assemble a new directory only after the full four-job workflow passes.
set -euo pipefail
cd "$(dirname "$0")/.."
ci=${1:?Pass the directory downloaded from a full Native run}
local_dir=${2:?Pass a fresh local Linux package directory}
out=${3:?Pass a new output directory}
[[ ! -e $out && ! -L $out ]] || { echo "Output already exists" >&2; exit 1; }
python3 verification/tools/check_artifacts.py "$ci"
7z t "$ci/Native-macos-26/build/Bloodmark-arm64.dmg" >/dev/null
(cd "$local_dir" && sha256sum -c SHA256SUMS)
mkdir -p "$(dirname "$out")"
stage=$(mktemp -d "$out.tmp.XXXXXXXX")
trap 'rm -rf "$stage"' EXIT
cp "$local_dir"/{Bloodmark-0.1.0-linux-x86_64.tar.gz,Bloodmark-x86_64.AppImage,bloodmark-0.1.0-4.x86_64.rpm,bloodmark_0.1.0-4_amd64.deb} "$stage/"
cp "$ci/Native-macos-26/build/"{Bloodmark-arm64.dmg,Bloodmark-macOS-arm64.zip} "$stage/"
cp "$ci/Native-windows-2025/build/"{Bloodmark-setup-x64.exe,Bloodmark-windows-x86_64.zip} "$stage/"
cp "$ci/Native-ubuntu-24.04/build/linux.tar.gz" "$stage/Bloodmark-ubuntu-x86_64.tar.gz"
cp "$ci/Native-ubuntu-24.04-arm/build/linux.tar.gz" "$stage/Bloodmark-ubuntu-arm64.tar.gz"
(cd "$stage" && sha256sum Bloodmark* bloodmark* >SHA256SUMS && sha256sum -c SHA256SUMS)
mv -T "$stage" "$out"
