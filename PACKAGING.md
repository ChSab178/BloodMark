# Development packages

Use [BUILD.md](BUILD.md) first. Compiler and source archives are build inputs only. Native distributions need their OS runtime libraries. Third-party notices are under licenses/. No publisher license was provided for Bloodmark. Obtain authorization and review the bundled dependency notices before redistribution.

## Linux

```sh
scripts/renderer.sh
scripts/offline.sh release
scripts/package-linux.sh
(cd build/dist && sha256sum -c SHA256SUMS)
scripts/test-packages.sh
```

The x86-64 script strips a staged copy, keeps an unstripped executable in build/, and creates a tarball. Install dpkg-deb and rpmbuild for DEB and RPM. The builder also recognizes checksum-pinned AppImage tools at the following locations. Continuous upstream URLs may roll forward. If the digest changes, review a new pin before execution.

```sh
mkdir -p build/deps
curl -fsSL https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage -o build/deps/appimagetool-x86_64.AppImage
curl -fsSL https://github.com/AppImage/type2-runtime/releases/download/continuous/runtime-x86_64 -o build/deps/runtime-x86_64
chmod +x build/deps/appimagetool-x86_64.AppImage
scripts/package-linux.sh
```

The portable tar layout contains bloodmark/bloodmark, lib, assets and licenses. Unpack into a new user-owned directory. DEB and RPM install under /usr/lib/bloodmark with a /usr/bin link, desktop entry and SVG icon. The menu entry advertises Markdown and text MIME types. It does not change the default editor.

```sh
mkdir -p "$HOME/.local/opt/bloodmark-0.1"
tar -xzf build/dist/Bloodmark-0.1.0-linux-x86_64.tar.gz -C "$HOME/.local/opt/bloodmark-0.1"
"$HOME/.local/opt/bloodmark-0.1/bloodmark/bloodmark"
```

All four unpacked local artifacts launched in isolated X11. No real host package installation, clean-distro install, FUSE mount, uninstallation or file-association acceptance test was performed. AppImage intentionally uses host graphics and system text libraries. AppStream metadata and Flatpak are outstanding. The RPM has explicit runtime requirements and skips automatic postprocessing. For a package install use the distro package manager and remove with the same manager. Removing a portable directory or uninstalling preserves ~/.bloodmark.

## Windows and Apple

Run scripts/package.ps1 in developer PowerShell to build the native executable, portable ZIP and optionally Inno Setup installer. Unzip everything together and run bloodmark.exe. The installer targets a per-user program folder. Both are unsigned and untested on end-user Windows desktops.

Use scripts/package-macos.sh to prepare the native app, ad hoc signature, ZIP and DMG on macOS. Local ad hoc signing provides no publisher identity or notarization. Do not bypass OS security checks. Platform results and build boundaries are tracked separately in PLATFORM_SUPPORT.md.

## Artifact inventory

Linux, Windows and Apple Silicon packages collected locally are under build/dist/. See [checksums](verification/ARTIFACTS.sha256). Hosted actions expire after one day. The ignored build folder also contains earlier exploratory headless builds. Use only the versioned files listed in the current checksum manifest. Rebuilding can produce different hashes.

## Collect the tested CI outputs

Use the following while the [four hosted artifacts](https://github.com/ChSab178/BloodMark/actions/runs/51957136128) are retained. Choose a fresh download directory for a new run.

```sh
gh run download 51957136128 -R ChSab178/BloodMark -D build/hosted-51957136128
python3 verification/tools/check_artifacts.py build/hosted-51957136128
# Use the same editor revision for the local Linux build. Require all four local packagers.
export BLOODMARK_DIST="$PWD/build/all-bfcf379"
scripts/package-linux.sh
CHECK_SHORTCUTS=1 scripts/test-packages.sh
packaging/assemble.sh build/hosted-51957136128 "$BLOODMARK_DIST" build/complete-bfcf379
```

The assembly script refuses to overwrite a previous set. It copies ten named packages into a new directory, verifies the DMG and writes a fresh SHA-256 manifest. Keep the full set together. A Linux-only rebuild cannot refresh the other platforms.

The archive check reads the executable headers, validates asset and license paths, checks ZIP integrity and checks the test logs. The macOS workflow also runs codesign verification and hdiutil verify. The Windows installer has a 32-bit Inno Setup bootstrapper and contains the x86-64 application. No local Windows or Mac installation was attempted. The [hosted Ubuntu x64 artifact](verification/screenshots/ubuntu-on-fedora.png) also launched on the Fedora virtual desktop. The bundled wgpu library is 7,675,432 bytes.

The [archive inspection](verification/hosted-checks.txt) and [checksums](verification/ARTIFACTS.sha256) refer to hosted builds at bfcf379 and refreshed local Linux packages with the Wayland controls and selection fixes. Sizes are in bytes.

| Filename | Bytes |
|---|---:|
| Bloodmark-0.1.0-linux-x86_64.tar.gz | 5,420,915 |
| Bloodmark-arm64.dmg | 3,149,419 |
| Bloodmark-macOS-arm64.zip | 2,625,099 |
| Bloodmark-setup-x64.exe | 4,179,367 |
| Bloodmark-ubuntu-arm64.tar.gz | 5,745,593 |
| Bloodmark-ubuntu-x86_64.tar.gz | 5,787,990 |
| Bloodmark-windows-x86_64.zip | 2,454,218 |
| Bloodmark-x86_64.AppImage | 5,921,272 |
| bloodmark-0.1.0-3.x86_64.rpm | 5,399,876 |
| bloodmark_0.1.0-3_amd64.deb | 3,940,152 |

The development RPM was rebuilt with identical payload files and a Wayland client library requirement. Fedora 45 DNF resolved the local transaction with all repositories disabled and --assumeno. Installation was not performed. If DNF warns of a pending offline update, finish that update before installing.
