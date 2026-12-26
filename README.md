# Bloodmark

Bloodmark is a native, local-first Markdown editor built with Blood and `pkg/ui`.

<p align="center">
  <img src="verification/screenshots/dark-split.png" alt="Bloodmark in dark mode" width="49%">
  <img src="verification/screenshots/light-split.png" alt="Bloodmark in light mode" width="49%">
</p>

## Features

- Source, split and live preview modes
- Native file tree, quick open and workspace search
- Markdown headings, lists, quotes, code, links and task lists
- Find and replace
- Undo and redo
- New, open, save, Save as and Save all
- Autosave and local recovery
- Eleven built-in themes, custom themes and VS Code theme import
- HTML, text and Markdown export
- Window zoom and configurable source and reading font sizes

## Releases

Downloads are published on the [GitHub Releases page](https://github.com/ChSab178/BloodMark/releases). See the [release and installation guide](RELEASES.md) for per-platform instructions, dependencies and verification limits.

Bloodmark is a development release and is not ready for important documents. Available artifacts are unsigned and should be treated as early builds.

| Platform | Downloads |
|---|---|
| Ubuntu/Debian x86-64 | [DEB package](https://github.com/ChSab178/BloodMark/releases/download/v0.1.0/bloodmark_0.1.0-4_amd64.deb) |
| Fedora/RPM x86-64 | [RPM package](https://github.com/ChSab178/BloodMark/releases/download/v0.1.0/bloodmark-0.1.0-4.x86_64.rpm) |
| Linux x86-64 | [AppImage](https://github.com/ChSab178/BloodMark/releases/download/v0.1.0/Bloodmark-x86_64.AppImage) · [tarball](https://github.com/ChSab178/BloodMark/releases/download/v0.1.0/Bloodmark-0.1.0-linux-x86_64.tar.gz) |
| Linux ARM64 | [tarball](https://github.com/ChSab178/BloodMark/releases/download/v0.1.0/Bloodmark-0.1.0-linux-arm64.tar.gz) |
| Windows x64 | [Portable ZIP](https://github.com/ChSab178/BloodMark/releases/download/v0.1.0/Bloodmark-windows-x86_64.zip) · [Installer](https://github.com/ChSab178/BloodMark/releases/download/v0.1.0/Bloodmark-setup-x64.exe) |
| macOS Apple Silicon | [ZIP](https://github.com/ChSab178/BloodMark/releases/download/v0.1.0/Bloodmark-macOS-arm64.zip) · [DMG](https://github.com/ChSab178/BloodMark/releases/download/v0.1.0/Bloodmark-arm64.dmg) |

[SHA-256 checksums](https://github.com/ChSab178/BloodMark/releases/download/v0.1.0/SHA256SUMS.txt)

Platform support and verification limits are listed in [PLATFORM_SUPPORT.md](PLATFORM_SUPPORT.md).

## Build from source

Bloodmark requires Blood 0.0.23 and the native platform dependencies.

### Linux

Ubuntu 24.04:

```bash
sudo apt-get update
sudo apt-get install clang-19 lld-19 libwayland-dev libxcb1-dev \
  libxcb-randr0-dev libxkbcommon-dev libharfbuzz-dev libfreetype-dev \
  libfontconfig1-dev libvulkan1 mesa-vulkan-drivers libdbus-1-dev \
  curl unzip xvfb xauth xdotool imagemagick
export PATH="/usr/lib/llvm-19/bin:$PATH"
```

Build and run:

```bash
git clone https://github.com/ChSab178/BloodMark.git
cd BloodMark
mkdir -p build/toolchain

curl -fsSL https://github.com/anomalyco/blood/releases/download/v0.0.23/blood-0.0.23-linux-x86_64.tar.gz \
  -o build/compiler.tar.gz
tar -C build/toolchain -xzf build/compiler.tar.gz
export PATH="$(dirname "$(find "$PWD/build/toolchain" -type f -name blood | head -1)"):$PATH"

scripts/renderer.sh
scripts/offline.sh test
scripts/offline.sh check
scripts/offline.sh release
"build/linux-$(uname -m)/bloodmark"
```

Use [BUILD.md](BUILD.md) for Fedora packages and complete platform instructions.

### Windows

Open an x64 Visual Studio Developer PowerShell session with Windows SDK, C++ tools, LLVM and LLD, then:

```powershell
git clone https://github.com/ChSab178/BloodMark.git
cd BloodMark
New-Item -Force -ItemType Directory build | Out-Null
Invoke-WebRequest https://github.com/anomalyco/blood/releases/download/v0.0.23/blood-0.0.23-windows-x86_64.zip -OutFile build/compiler.zip
Expand-Archive build/compiler.zip build/toolchain -Force
$env:Path = (Get-ChildItem build/toolchain -Filter blood.exe -Recurse | Select-Object -First 1).DirectoryName + ';' + $env:Path
./scripts/package.ps1
./build/windows-x86_64/bloodmark.exe
```

Windows builds are unsigned and have not been fully verified on end-user desktops.

### macOS

Use macOS 15 or later on Apple Silicon:

```bash
git clone https://github.com/ChSab178/BloodMark.git
cd BloodMark
mkdir -p build/toolchain

curl -fsSL https://github.com/anomalyco/blood/releases/download/v0.0.23/blood-0.0.23-macos-arm64.tar.gz \
  -o build/compiler.tar.gz
tar -C build/toolchain -xzf build/compiler.tar.gz
export PATH="$(dirname "$(find "$PWD/build/toolchain" -type f -name blood | head -1)"):$PATH"

scripts/package-macos.sh
open build/Bloodmark.app
```

macOS builds are ad hoc signed and not notarized. Intel macOS is currently blocked by the Blood toolchain.

## Screenshots

<p align="center">
  <img src="verification/screenshots/settings.png" alt="Settings" width="49%">
  <img src="verification/screenshots/theme-preview.png" alt="Theme preview" width="49%">
</p>

<p align="center">
  <img src="verification/screenshots/recovery.png" alt="Recovery" width="49%">
  <img src="verification/screenshots/replace.png" alt="Find and replace" width="49%">
</p>

## Keyboard shortcuts

| Action | Shortcut |
|---|---|
| New file | Ctrl+N / Command+N |
| Open file | Ctrl+O / Command+O |
| Save | Ctrl+S / Command+S |
| Save as | Ctrl+Shift+S / Command+Shift+S |
| Quick open | Ctrl+K / Command+K |
| Command palette | Ctrl+Shift+P / Command+Shift+P |
| Find | Ctrl+F / Command+F |
| Replace | Ctrl+H / Command+Option+F |
| Settings | Ctrl+, / Command+, |

## Documentation

- [Features](FEATURES.md)
- [Building and running](BUILD.md)
- [Platform support](PLATFORM_SUPPORT.md)
- [Packaging](PACKAGING.md)
- [Testing](TESTING.md)
- [Known limitations](KNOWN_LIMITATIONS.md)
- [Architecture](ARCHITECTURE.md)
- [Themes](THEMES.md)
- [Releases and installation guide](RELEASES.md)
