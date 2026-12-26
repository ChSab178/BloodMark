# Build and installation

Use Blood 0.0.23. Check `blood --version` before resolving dependencies. The editor has direct dependencies on ui, ui.app, ui.doc, ui.desktop and md. See the [tagged native UI prerequisites](https://github.com/anomalyco/blood/blob/v0.0.23/pkg/ui/README.md), [Windows instructions](https://github.com/anomalyco/blood/blob/v0.0.23/docs/windows-bootstrap.md) and [Blood skill](https://github.com/anomalyco/blood/blob/v0.0.23/skills/blood/SKILL.md).

## Linux

Use x86-64-v3, Clang 19+, Vulkan, wgpu-native v29, Wayland, XCB and XCB RandR, xkbcommon, FreeType, HarfBuzz and Fontconfig development headers and libraries. A desktop build needs the wgpu headers under /usr/local/include/webgpu and the library under /usr/local/lib, or follow the upstream BLOOD_CC wrapper instructions. Check for both webgpu.h and wgpu.h **before building**. Without them the toolkit can compile a headless binary that exits with code 2 on launch. Zenity and xdg-open provide optional native desktop integration.

Offline build, tested on the Linux host with Blood installed, from the project root:

```sh
export PATH="$HOME/.blood/bin:$PATH"
scripts/offline.sh test
scripts/offline.sh check
scripts/offline.sh dev
scripts/offline.sh release
build/linux-x86_64/bloodmark
```

Use the source archive in vendor/ only with matching compiler 0.0.23. The script checks its digest and builds a temporary workspace. See vendor/README.md. The generated executable searches for assets/fonts beside itself. To use another directory set BLOODMARK_ASSETS to the full path to assets. Keep the assets and licenses folders with the executable. Rebuild on the target machine after installing missing native dependencies.

For an online checkout use Blood's package manager. This path needs outbound GitHub access the first time. It was blocked in the development sandbox.

```sh
blood pkg lock
blood test --engine native --show-output
blood check
blood lint
mkdir -p build/local
blood build bloodmark.main --dev -o build/local/bloodmark
BLOODMARK_ASSETS="$PWD/assets" build/local/bloodmark
blood build bloodmark.main --release -o build/local/bloodmark
cp -R assets licenses build/local/
```

After verifying a graphical build, copy that directory to a private application directory. Launch the executable directly. Run tests separately on Fedora, Ubuntu and Arch, under both Wayland and X11. No distro compatibility claim is made.

## Windows

Experimental upstream. Install Windows 10/11 x86-64, Blood, LLVM with lld-link, MSVC C++ Build Tools, Windows SDK and PowerShell. Use a developer shell. Native host uses Win32, DirectWrite and Direct3D 12. For an online build run:

```powershell
./scripts/package.ps1
./build/windows-x86_64/bloodmark.exe
```

The script prepares a portable ZIP. Windows linking and packaging have not been verified. Test Unicode paths, file locking, clipboard, display scaling and graphics before release.

## macOS

Use macOS 15+ on Apple Silicon with Xcode Command Line Tools 16.3+ and Blood. The native host uses AppKit, Metal and CoreText.

```sh
scripts/package-macos.sh
open build/Bloodmark.app
```

The packaging script is untested and uses ad hoc signing for local testing. Distribution requires a real signing identity and notarization. Intel macOS has no native Blood installer in this version. Cross-compilation is unverified for this app.

## Distribution status

No production installer is available. The current Linux artifact is for build verification only. Do not ship it as a usable editor. See TESTING.md for target-specific evidence.
