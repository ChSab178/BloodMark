# Platform verification

All targets share Blood 0.0.23, pkg/ui and the same editor sources. See the [pinned target matrix](https://github.com/anomalyco/blood/blob/v0.0.23/docs/targets.md), [native host documentation](https://github.com/anomalyco/blood/blob/v0.0.23/pkg/ui/README.md) and [Windows bootstrap](https://github.com/anomalyco/blood/blob/v0.0.23/docs/windows-bootstrap.md).

| Host | Status | Evidence and boundary |
|---|---|---|
| Fedora 45 x86-64 | IMPLEMENTED AND VERIFIED | Offline release compiled, 32 native tests passed, [X11](verification/screenshots/dark-split.png) and [Wayland](verification/screenshots/wayland.png) fixture launches on private virtual displays with lavapipe. Selected UI interactions verified on X11 |
| Ubuntu 24.04 x86-64 | IMPLEMENTED AND VERIFIED | [Native CI](https://github.com/ChSab178/BloodMark/actions/runs/51957136128/job/160641909187), 32 tests, dev and optimized builds, [Xvfb screenshot](verification/screenshots/ubuntu-x86_64.png) and tarball checked |
| Ubuntu 24.04 ARM64 | IMPLEMENTED AND VERIFIED | [Native CI](https://github.com/ChSab178/BloodMark/actions/runs/51957136128/job/160641909167), 32 tests, dev and optimized builds, [Xvfb screenshot](verification/screenshots/ubuntu-arm64.png) and tarball checked |
| Arch, Debian, Mint, additional Fedora/Ubuntu configurations | IMPLEMENTED BUT UNVERIFIED | Shared Linux sources. No distro-specific acceptance |
| Windows x64 hosted image | PARTIALLY IMPLEMENTED | [Windows 2025 job](https://github.com/ChSab178/BloodMark/actions/runs/51957136128/job/160641909215) ran 32 tests, built the release, portable ZIP and installer. Reported a top-level window five seconds after launch. No client-pixel verification |
| Windows 10/11 x64 | IMPLEMENTED BUT UNVERIFIED | Experimental upstream. Server evidence does not verify either client OS or desktop integration |
| Windows ARM64 | BLOCKED BY TOOLCHAIN | Upstream cross-target ABI checks only, no released native compiler |
| macOS Apple Silicon | PARTIALLY IMPLEMENTED | Native compiler and 32 tests passed. See Apple verification below |
| macOS Intel | BLOCKED BY TOOLCHAIN | No 0.0.23 Intel host compiler. macos-x64 is cross-only. See Apple verification below |

## Hardware and graphics

The physical test host has an i5-8265U and 7.4 GiB usable memory. This is the oldest locally tested CPU, not a minimum. Compiler downloads list Haswell / Zen or newer and Graviton2 / Pi 5 class on Linux. Desktop builds on Linux request BLOOD_CPU=generic. The local ELF note reports x86-64-baseline. The toolchain, linked compiler runtime, drivers and third-party library paths have not been certified on pre-AVX systems. The local application imports GLIBC_2.38. Do not equate the compiler glibc floor with the app's.

Linux uses wgpu-native v29.0.1.1 and Vulkan, XCB or Wayland, HarfBuzz, FreeType and Fontconfig. A working Vulkan implementation is needed. Mesa lavapipe passed virtual smoke tests. The application does not implement automatic CPU fallback. D3D12, DirectWrite and Win32 are upstream Windows components. Metal, CoreText and AppKit are upstream Apple components. Physical GPU compatibility, battery life, multi-monitor migration and high refresh remain open. No tier-wide certification. Tiers 1 and 4 in particular need dedicated hardware.

Linux Xft.dpi runs cover 100, 125, 150, 175, 200 and 250 percent. Application zoom is separate. Settings → General exposes 75% through 150% in steps of five percentage points. The native host applies this independently of display DPI. Window, file chooser, shell integration, clipboard, fonts and system preferences vary with the host. Native controls and full assistive technology behavior need human review.


## Apple verification

[Apple Silicon on macOS 26](https://github.com/ChSab178/BloodMark/actions/runs/51957136128/job/160641908924) passed 32 native tests. Moving non-code assets out of Contents/MacOS fixed the initial signing error. The runner built the release, verified the ad hoc signature and DMG checksum and observed the process still alive after six seconds. No window pixels, Metal frame or native interactions were verified on this host.

The [separate Intel probe](https://github.com/ChSab178/BloodMark/actions/runs/51951929683/job/160625547241) failed during code emission with unsupported subtraction relocations and an inline assembly error. This was an optional step on an ARM host. A green parent job does not verify the Intel target. No Intel or universal binary was produced.
