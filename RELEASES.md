# Bloodmark releases

## Latest release: v0.1.0

[Open the GitHub release page](https://github.com/ChSab178/BloodMark/releases/tag/v0.1.0) to download an asset. This is a **prerelease for evaluation**, not a production-ready release. The application is unsigned on Windows and macOS, macOS is not notarized, and clean-system installation has not been qualified on every listed distribution.

### Linux

| File | Architecture | Recommended for |
|---|---|---|
| [AppImage](https://github.com/ChSab178/BloodMark/releases/download/v0.1.0/Bloodmark-x86_64.AppImage) | x86-64 | Ubuntu, Fedora, Debian, openSUSE and other desktop distributions with the required host libraries |
| [Ubuntu/Debian package](https://github.com/ChSab178/BloodMark/releases/download/v0.1.0/bloodmark_0.1.0-4_amd64.deb) | x86-64 | Ubuntu 24.04+ and compatible Debian-based systems |
| [Fedora/RPM package](https://github.com/ChSab178/BloodMark/releases/download/v0.1.0/bloodmark-0.1.0-4.x86_64.rpm) | x86-64 | Fedora and compatible RPM-based systems |
| [Portable tarball](https://github.com/ChSab178/BloodMark/releases/download/v0.1.0/Bloodmark-0.1.0-linux-x86_64.tar.gz) | x86-64 | Other glibc-based Linux desktops |
| [Portable ARM64 tarball](https://github.com/ChSab178/BloodMark/releases/download/v0.1.0/Bloodmark-0.1.0-linux-arm64.tar.gz) | ARM64 | ARM64 Linux desktops |

#### Install on Ubuntu or Debian

Download the `.deb` from the release page, then install it with APT:

```bash
sudo apt install ./bloodmark_0.1.0-4_amd64.deb
```

APT installs missing dependencies from the configured repositories. Start Bloodmark from the application menu or run `bloodmark`. Remove it with `sudo apt remove bloodmark`.

#### Install on Fedora

Download the `.rpm` from the release page, then install it with DNF:

```bash
sudo dnf install ./bloodmark-0.1.0-4.x86_64.rpm
```

DNF resolves dependencies from the configured repositories. Start Bloodmark from the application menu or run `bloodmark`. Remove it with `sudo dnf remove bloodmark`.

#### Run the AppImage

```bash
chmod +x Bloodmark-x86_64.AppImage
./Bloodmark-x86_64.AppImage
```

The AppImage does not include system graphics, Vulkan, text-rendering or desktop-integration libraries. It needs a compatible glibc, Vulkan driver and X11 or Wayland desktop stack. If it does not start, use the terminal output to diagnose a missing host library. The AppImage has not been tested on every distribution named above; these are compatible package families, not a distro certification.

#### Run the portable tarball

Keep the executable, `lib`, `assets` and `licenses` directories together. For x86-64:

```bash
mkdir -p "$HOME/.local/opt/bloodmark"
tar -xzf Bloodmark-0.1.0-linux-x86_64.tar.gz -C "$HOME/.local/opt/bloodmark"
"$HOME/.local/opt/bloodmark/linux-x86_64/bloodmark"
```

The archive contains a `linux-x86_64` directory. The ARM64 archive uses `linux-aarch64`; use an ARM64 operating system and a compatible Vulkan implementation.

### Windows

| File | Architecture |
|---|---|
| [Installer](https://github.com/ChSab178/BloodMark/releases/download/v0.1.0/Bloodmark-setup-x64.exe) | x64 |
| [Portable ZIP](https://github.com/ChSab178/BloodMark/releases/download/v0.1.0/Bloodmark-windows-x86_64.zip) | x64 |

The Windows artifacts are unsigned. The installer and desktop integration have not been qualified on end-user Windows installations.

### macOS

| File | Architecture |
|---|---|
| [Disk image](https://github.com/ChSab178/BloodMark/releases/download/v0.1.0/Bloodmark-arm64.dmg) | Apple Silicon |
| [ZIP](https://github.com/ChSab178/BloodMark/releases/download/v0.1.0/Bloodmark-macOS-arm64.zip) | Apple Silicon |

The app is ad hoc signed, not notarized, and has limited visual verification on physical Macs. Intel macOS is not available.

## Verify downloads

Download [`SHA256SUMS.txt`](https://github.com/ChSab178/BloodMark/releases/download/v0.1.0/SHA256SUMS.txt) alongside the release assets and verify a local asset:

```bash
sha256sum -c SHA256SUMS.txt
```

Only files present in the checksum manifest are verified by that command. Checksums detect accidental corruption; they do not prove publisher identity.

## Compatibility and support

The Linux editor requires a 64-bit glibc system, Vulkan, and compatible X11 or Wayland, XCB, HarfBuzz, FreeType and Fontconfig libraries. The DEB package declares dependencies for apt; the RPM declares runtime dependencies for dnf. Installation was not performed on clean machines across all distributions. See [platform verification](PLATFORM_SUPPORT.md) and [known limitations](KNOWN_LIMITATIONS.md) before relying on Bloodmark for important files.

Bloodmark stores settings and recovery data locally. Unsaved recovery data includes plaintext document content. Review [file safety and storage](ARCHITECTURE.md).

## Release contents

Every release should include platform-specific artifacts, a checksum manifest, concise installation steps and the exact compatibility/verification boundaries for that build. The current artifacts were built and tested by the [native GitHub Actions workflow](https://github.com/ChSab178/BloodMark/actions/workflows/native.yml); its Linux x86-64 distro packages are validated by extraction and fixture launch, not by clean-system installation.
