# Build and run

The editor uses [Blood 0.0.23](https://github.com/anomalyco/blood/releases/tag/v0.0.23), ui, ui.app, ui.doc, ui.desktop and md. See [native UI](https://github.com/anomalyco/blood/blob/v0.0.23/pkg/ui/README.md) and [targets](https://github.com/anomalyco/blood/blob/v0.0.23/docs/targets.md). Use matching sources under vendor/ for offline builds. The Python performance reporter is outside the application.

## Linux x86-64

Install build tools and native headers. For Ubuntu 24.04 the hosted job uses the following commands.

```sh
sudo apt-get update
sudo apt-get install clang-19 lld-19 libwayland-dev libxcb1-dev libxcb-randr0-dev libxkbcommon-dev libharfbuzz-dev libfreetype-dev libfontconfig1-dev libvulkan1 mesa-vulkan-drivers libdbus-1-dev curl unzip xvfb xauth xdotool imagemagick x11-xserver-utils time
export PATH="/usr/lib/llvm-19/bin:$PATH"
```

These Fedora packages provide the corresponding dependencies with current Clang.

```sh
sudo dnf install clang lld wayland-devel libxcb-devel libxkbcommon-devel freetype-devel harfbuzz-devel fontconfig-devel vulkan-loader mesa-vulkan-drivers curl unzip dbus-devel
```

Install the pinned compiler in a private directory. Keep its standard store alongside it. Skip the download when an identical version is installed.

```sh
mkdir -p build/toolchain
curl -fsSL https://github.com/anomalyco/blood/releases/download/v0.0.23/blood-0.0.23-linux-x86_64.tar.gz -o build/compiler.tar.gz
echo '22bc7b4896607dfc0d69dab91db54416b94367b81646e77d12054f682866ec9a  build/compiler.tar.gz' | sha256sum -c -
tar -C build/toolchain -xzf build/compiler.tar.gz
export PATH="$(dirname "$(find "$PWD/build/toolchain" -type f -name blood | head -1)"):$PATH"
blood --version
scripts/renderer.sh
```

The renderer script downloads wgpu-native v29.0.1.1 once, verifies SHA-256 and extracts the matching release. It recognizes x86_64 and aarch64. After provisioning, build offline from the project root.

```sh
scripts/offline.sh test
scripts/offline.sh check
scripts/offline.sh dev
scripts/offline.sh release
"build/linux-$(uname -m)/bloodmark"
```

The Linux release and dev commands use BLOOD_CPU=generic and a BLOOD_CC wrapper to locate the headers and link the sibling lib directory. Do not move the binary away from lib, assets and licenses. A missing Vulkan driver or display can still prevent launch. Check `ldd build/linux-x86_64/bloodmark` and run it in a terminal for diagnostics. Zenity and xdg-open are optional. Install Noto fonts for script coverage. The fixture launcher copies sample notes into a disposable home.

## Windows

Use the [experimental toolchain](https://github.com/anomalyco/blood/blob/v0.0.23/docs/windows-bootstrap.md). On an x64 Visual Studio developer PowerShell 7 session with Windows SDK, C++ tools, LLVM and LLD, use the pinned ZIP. CI used Clang 20.1.8. Inno Setup 6 is optional.

```powershell
New-Item -Force -ItemType Directory build | Out-Null
Invoke-WebRequest https://github.com/anomalyco/blood/releases/download/v0.0.23/blood-0.0.23-windows-x86_64.zip -OutFile build/compiler.zip
if ((Get-FileHash build/compiler.zip).Hash -ne '5db3eb5c56217271f373b0000e5e6f8943a2eb22bf043af9d9da8aa95a2869dc') { throw 'Bad compiler digest' }
Expand-Archive build/compiler.zip build/toolchain -Force
$env:Path = (Get-ChildItem build/toolchain -Filter blood.exe -Recurse | Select-Object -First 1).DirectoryName + ';' + $env:Path
./scripts/package.ps1
./build/windows-x86_64/bloodmark.exe
```

## Apple Silicon

Use macOS 15+ with Xcode command line tools supporting C23 and Metal. Install the pinned release from the project root.

```sh
mkdir -p build/toolchain
curl -fsSL https://github.com/anomalyco/blood/releases/download/v0.0.23/blood-0.0.23-macos-arm64.tar.gz -o build/compiler.tar.gz
echo 'f211878a859e2c230a952092a10b07979783afc18d68ab321f4ea927c3e34355  build/compiler.tar.gz' | shasum -a 256 -c -
tar -C build/toolchain -xzf build/compiler.tar.gz
export PATH="$(dirname "$(find "$PWD/build/toolchain" -type f -name blood | head -1)"):$PATH"
scripts/package-macos.sh
open build/Bloodmark.app
```

Intel is an optional compile probe via `scripts/offline.sh intel` on Apple Silicon. See PLATFORM_SUPPORT.md before attempting to distribute a bundle.

## CI

Check `gh repo view --json visibility` and [current billing rules](https://docs.github.com/en/billing/concepts/product-billing/github-actions). Only dispatch on the public repository using [standard runners](https://docs.github.com/en/actions/reference/runners/github-hosted-runners). Native jobs are gated off on private repositories. Push and pull request filters select lightweight Linux validation. Manual choices include apple, windows, desktop, full and stress. Choose one. Actions have read-only repository access and one-day artifact retention. No publishing step exists.

```sh
export GH_REPO=ChSab178/BloodMark
gh workflow list
gh workflow run native.yml --ref development/native-editor -f full=true
gh run list --limit 5
# Substitute the run ID returned by the dispatch
gh run watch RUN_ID --exit-status
gh run view RUN_ID --log-failed
gh run download RUN_ID -D build/hosted-RUN_ID
# For the four-job full workflow
python3 verification/tools/check_artifacts.py build/hosted-RUN_ID
```

Linux builds require Git. scripts/offline.sh applies packaging/wayland.patch only to the temporary Blood 0.0.23 host and bootstrap. It adds Wayland window actions through the existing WindowHost FFI and checks compositor decoration and maximized state. Use the offline wrapper for this integration. The upstream archive remains unchanged.

Run all commands at the project root. The build wrappers copy both source trees recursively, preserving paths under the temporary app package. The Linux host patch targets app/src/app/main.blood there. The Windows script uses a fresh staging directory on every invocation so obsolete filenames cannot become duplicate declarations.
