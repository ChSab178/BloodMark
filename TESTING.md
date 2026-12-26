# Verification matrix

Linux x86-64, Blood 0.0.23 (#304e45c1), Clang 23.1.8. Final offline run with the bundled runtime package sources. See [native test output](verification/linux-test.txt), [compiler and lint summary](verification/linux-check.txt), [build](verification/linux-build.txt) and [launch](verification/linux-launch.txt).

```sh
scripts/offline.sh test
scripts/offline.sh check
scripts/offline.sh release
scripts/fixture.sh
```

**16 native tests passed, 0 failed, 0 refused.** Check succeeded. Lint completed with advisory findings. The two application advisories concern a copyable layout struct and a manual search loop. Other advisories are from upstream packages.

| Feature | Implementation and test | Expected | Observed | Verdict and remaining scope |
| --- | --- | --- | --- | --- |
| Linux release | Compile offline on Fedora host | Executable | build/linux-x86_64/bloodmark | Pass for compile only |
| Linux window | Launch fixture | Native window | Exited 2, compiled without wgpu-native v29 | Blocked. No pixels verified |
| Windows x86-64 | Cross-build with x86_64-pc-windows-msvc | Executable | [Missing math.h](verification/windows-cross-build.txt) | Blocked by target headers |
| macOS arm64 | Cross-build with arm64-apple-macos | Executable | [Host header mismatch](verification/macos-arm-cross-build.txt) | Blocked, no Apple SDK |
| macOS Intel | Cross-build with x86_64-apple-macos | Executable | [Unsupported relocation](verification/macos-intel-cross-build.txt) | Failed during compilation |
| Reference layout | ui.Scene, FakeShell, OutlineText, 1122 × 701, all modes and both themes | Sidebar 252, toolbar 60, split panes 430 each | All dimensions matched. Default dark split layout lint returned no findings | Pass headless only |
| Toolbar and tasks | Scene pointer down/up events on actual controls | Mode and theme change, task updates Markdown | Correct state and text | Pass headless |
| Editor input | Pointer, text commit, Enter, Urdu commit and Ctrl+3 | Multiline text, preview mode | Matched | Pass headless. Native IME and bidirectional display untested |
| Markdown tasks | GFM source offsets and undo/redo | Only intended marker changes | Matched | Pass for fixture types |
| Search, word counts | Mixed English, Urdu, emoji and replacement | Correct selection, count and undo | Matched | Pass for tested inputs |
| Case and selection | Whole word and folded-case replace-all in a range | Outside text stays unchanged, single undo | Matched | Pass |
| Formatting | Continue task, exit empty item, wrap selection, syntax check | Correct strings and selection | Matched | Pass for cases tested |
| Wrapping | UTF-8 visual row segments | Boundaries, continuation line IDs | Matched | Pass, visual hit accuracy unverified |
| Edge cases | Empty buffer, fence completion, malformed input and 40,000-character line | No trap, bounded rows | Matched | Pass for tested inputs |
| HTML | Export script and unsafe URL input | Safe output and h1 | No script or javascript href | Pass for tested input. Other export workflows unverified |
| Session codec | Round-trip preferences and unsaved snapshot | Retain draft and light preference | Matched | Pass |
| File safety and recovery | Temporary directory, CRLF, write, change externally, recover JSON | Preserve disk and unsaved text | Conflicting saves refused before and after restore | Pass. No disk-full or power-failure simulation |
| Workspace | Nested directory and space in filename, search, switch dirty buffer, rename, delete externally | Correct result and preserved state | Matched | Pass |
| Autosave | Dispatch stale and current generation events | Skip obsolete, save current | Matched | Pass for handler. Wall-clock timer unverified |
| Panels and focus | 800 × 520 headless settings, commands, replace, files, quick open, about and export | Panel bounds resolve, focus hides sidebar | Matched | Pass for layout. Full settings interaction audit outstanding |
| OS integration | Dialogs, clipboard, file manager, shortcuts and fullscreen | Native behavior | No graphical session | Unverified |

## Measurements

The final native test created a 10,000-line in-memory document with English and Urdu text and inline Markdown. It measured 45.06 ms for construction and 42.45 ms for inserting one character and rebuilding derived state. The test uses std.perf.now_ns. These are single observations including parsing and word count. They exclude disk reads, display, input scheduling and GPU paint. No startup, idle CPU, peak RSS, sustained typing, frame rate or end-to-end latency results are available.

## Desktop acceptance still required

1. Install the [build dependencies](BUILD.md), rebuild, and run scripts/fixture.sh on a real graphical desktop. The script prints its temporary location. Keep the fixture isolated and confirm no existing personal session is open.
2. Favorite the active note from Commands. Resize the client area to 1122 × 701 logical points. Capture dark and light split view separately. Compare with the upper and lower halves of design/references/desing.png. Check line spacing, serif metrics, gutters, logo, controls, accent, footer, borders and selection. Use the real word count.
3. Capture dark source, light source, dark preview, light preview, settings, commands, replace, focus, closed workspace and an unsaved untitled document. Store all twelve actual application screenshots with platform and scale details. No generated image should substitute for these.
4. Exercise every visible control, menu, setting and shortcut at 800 × 520 and 1440 × 900. Test zoom, DPI, keyboard-only navigation, clipboard, composition, RTL, disabled controls, external changes, rename collisions, a read-only directory, failed writes, process termination and recovery. Use disposable files.
5. Repeat on Fedora, Ubuntu and Arch with Wayland and X11, Windows 10/11 x86-64 and macOS Apple Silicon. Verify Intel separately only if a working toolchain becomes available. Compare screenshots, file bytes, latency, startup, CPU and memory before approving a release.
