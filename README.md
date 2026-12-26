# Bloodmark

**A native, local-first Markdown editor written in Blood.**

Bloodmark combines source editing, live split preview, document navigation and local themes in one desktop application. It uses the native `pkg/ui` toolkit, keeps session and recovery data on your machine, and does not send document content to a server.

> **Development build:** Bloodmark is not ready for daily use on important documents. Platform support, known blockers and tested behavior are documented in [Platform support](PLATFORM_SUPPORT.md), [Known limitations](KNOWN_LIMITATIONS.md) and [Testing](TESTING.md).

<p align="center">
  <img src="verification/screenshots/dark-split.png" alt="Bloodmark dark theme with source and preview panes" width="49%">
  <img src="verification/screenshots/light-split.png" alt="Bloodmark light theme with source and preview panes" width="49%">
</p>

## Features

- **Native editing:** Source, split and preview modes; UTF-8 text; selection; undo/redo; line numbers; wrapping; clipboard support; bracket pairs and indentation.
- **Markdown:** GFM task lists, headings, emphasis, inline code, lists, quotes, fenced blocks and source-linked task toggles.
- **Workspace:** File tree, nested folders, recent files, favorites, quick open, workspace search and multiple document buffers.
- **File operations:** Open, new, save, Save as, Save all, rename/move, duplicate, reveal folder, conflict refusal and session recovery.
- **Find and replace:** Case and whole-word filters, selection scope, replace-one and undoable replace-all.
- **Autosave:** Delay, focus-loss, document-switch or disabled modes; configurable autosave delay.
- **Export:** Copy, HTML, plain text or Markdown export.
- **Appearance:** Eleven built-in themes, custom local themes, VS Code theme import, window zoom and independent source/reading font sizes.
- **Keyboard workflow:** Command palette, document actions, formatting shortcuts and keyboard navigation for dialogs and panels.

See the complete checklist and shortcuts in [FEATURES.md](FEATURES.md).

## Installation

No stable release is published yet. Build Bloodmark from source using Blood 0.0.23, or use development artifacts from GitHub Actions. The exact, tested platform boundaries are in [PLATFORM_SUPPORT.md](PLATFORM_SUPPORT.md).

### Linux

**Ubuntu 24.04 x86-64 / ARM64**

```bash
sudo apt-get update
sudo apt-get install clang-19 lld-19 libwayland-dev libxcb1-dev libxcb-randr0-dev \
  libxkbcommon-dev libharfbuzz-dev libfreetype-dev libfontconfig1-dev libvulkan1 \
  mesa-vulkan-drivers libdbus-1-dev curl unzip xvfb xauth xdotool \
  imagemagick x11-xserver-utils time
export PATH="/usr/lib/llvm-19/bin:$PATH"
```

**Fedora**

```bash
sudo dnf install clang lld wayland-devel libxcb-devel libxkbcommon-devel \
  freetype-devel harfbuzz-devel fontconfig-devel vulkan-loader \
  mesa-vulkan-drivers curl unzip dbus-devel
```

Then run the pinned offline build:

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

Linux requires a working Vulkan implementation, plus X11 or Wayland libraries. Keep `bloodmark`, `lib`, `assets` and `licenses` together. Mesa/lavapipe is used for virtual-display testing; it is not a guarantee of hardware compatibility.

To build Linux packages:

```bash
scripts/package-linux.sh
ls -lh build/dist
```

The result can include a portable tarball, DEB, RPM and AppImage. Full details are in [PACKAGING.md](PACKAGING.md).

### Windows

Windows x64 is partially implemented and verified only on hosted Windows 2025. A physical Windows desktop and native interactions have not been fully verified.

From an **x64 Visual Studio Developer PowerShell 7** session with Windows SDK, C++ tools, LLVM and LLD:

```powershell
git clone https://github.com/ChSab178/BloodMark.git
cd BloodMark

New-Item -Force -ItemType Directory build | Out-Null
Invoke-WebRequest `
  https://github.com/anomalyco/blood/releases/download/v0.0.23/blood-0.0.23-windows-x86_64.zip `
  -OutFile build/compiler.zip
Expand-Archive build/compiler.zip build/toolchain -Force

$env:Path = (
  Get-ChildItem build/toolchain -Filter blood.exe -Recurse |
  Select-Object -First 1
).DirectoryName + ';' + $env:Path

./scripts/package.ps1
./build/windows-x86_64/bloodmark.exe
```

The package script creates a portable ZIP and, when Inno Setup 6 is available, a per-user installer. Both are unsigned and should be treated as development artifacts.

### macOS

Use macOS 15 or later on Apple Silicon with Xcode command line tools:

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

Apple Silicon is partially implemented: native tests and package structure pass, but visual and interaction verification on physical macOS hardware remains incomplete. Intel macOS is currently blocked by the Blood 0.0.23 toolchain.

The package script prepares an app bundle, ad hoc signature, ZIP and DMG. The application is not notarized. macOS may ask you to review and allow the development app before opening it.

### Download hosted development artifacts

GitHub Actions may provide temporary Linux, Windows and macOS development artifacts:

```bash
gh run download RUN_ID --repo ChSab178/BloodMark -D build/downloaded-artifacts
python3 verification/tools/check_artifacts.py build/downloaded-artifacts
```

Replace `RUN_ID` with the ID of a native workflow run. Artifacts expire and are not installers for supported, signed releases.

## Quick start

Run the editor from the repository root:

```bash
./build/linux-x86_64/bloodmark
# Windows: .\build\windows-x86_64\bloodmark.exe
# macOS: open build/Bloodmark.app
```

To launch the disposable fixture and test session:

```bash
scripts/fixture.sh
```

Click the source pane to start editing. Use **Ctrl+N** for a new file and **Ctrl+O** to open a file. Use **Ctrl+K** for quick open and **Ctrl+Shift+P** for the command palette. On macOS, use **Command** instead of **Ctrl**.

## Editing and settings

- Press **Ctrl+=** / **Ctrl++** to zoom in, **Ctrl+-** to zoom out and **Ctrl+0** to reset. Zoom ranges from 75% to 150% in five-percent steps.
- Open Settings with **Ctrl+,**.
- Choose **Saving** to select After delay, On focus loss, On switch or Disabled.
- Choose **Appearance → Color theme → Choose** to browse built-in and installed themes.
- Shift+F10 or the document action menu opens actions for the active file.
- External links require confirmation. Recovered drafts remain local until saved or edited.

<p align="center">
  <img src="verification/screenshots/settings.png" alt="Bloodmark settings dialog" width="49%">
  <img src="verification/screenshots/theme-preview.png" alt="Bloodmark theme preview" width="49%">
</p>

Settings, recent paths, workspace state and recovery data are stored under `~/.bloodmark` on Linux and macOS or your Bloodmark user profile on Windows. Recovery includes plaintext unsaved text and its baseline. Treat the data as sensitive and review [ARCHITECTURE.md](ARCHITECTURE.md) before relying on recovery.

<p align="center">
  <img src="verification/screenshots/recovery.png" alt="Bloodmark recovery interface" width="49%">
  <img src="verification/screenshots/replace.png" alt="Bloodmark find and replace dialog" width="49%">
</p>

## Development

Bloodmark is a single Blood package using Blood 0.0.23 and the native UI, app, document, desktop and Markdown packages.

```bash
scripts/offline.sh test
scripts/offline.sh check
scripts/offline.sh dev
scripts/offline.sh release
blood test --engine native
blood check
blood lint
```

Linux native graphics dependencies must remain available for renderer builds and desktop launches. Offline build and package wrappers are detailed in [BUILD.md](BUILD.md).

## Project map

| Path | Responsibility |
|---|---|
| [package.blood](package.blood) | Package dependencies and `bloodmark.main` entry point |
| [src/app](src/app) | Window lifecycle, commands, sessions and storage |
| [src/editor](src/editor) | Document model, input, Markdown and search |
| [src/ui](src/ui) | Layout, panes, settings, panels and shortcuts |
| [src/themes](src/themes) | Theme tokens, appearance settings and theme import |
| [src/platform](src/platform) | Desktop services, locales and script fonts |
| [tests](tests) | Native editor and theme tests |
| [assets](assets) | Fonts, icons and built-in themes |
| [verification](verification) | Screenshots, test evidence and artifact checks |
| [benchmarks](benchmarks) | Performance harness |
| [scripts](scripts) and [packaging](packaging) | Build and distribution tooling |
| [vendor](vendor) and [licenses](licenses) | Pinned dependencies and notices |

## Documentation

- [Build and run](BUILD.md)
- [Features and shortcuts](FEATURES.md)
- [Architecture and file safety](ARCHITECTURE.md)
- [Themes and VS Code imports](THEMES.md)
- [Linux, Windows and macOS support](PLATFORM_SUPPORT.md)
- [Packaging](PACKAGING.md)
- [Testing evidence](TESTING.md)
- [Known limitations](KNOWN_LIMITATIONS.md)
- [Contributing](CONTRIBUTING.md)
