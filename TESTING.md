# Verification matrix

Use disposable workspaces and separate user homes. Reproduce builds via [BUILD.md](BUILD.md) and model timings via [BENCHMARKS.md](BENCHMARKS.md). The [local log](verification/linux-test.txt) records 32 executed and 32 passing native tests. The initial checkout contained 16 passing tests, including cases added after the older 13-test report. [Check and lint](verification/linux-check.txt) completed with 93 advice diagnostics, including vendored UI code. Previous Linux cross-build errors in verification/*-cross-build.txt are historical.

| Feature | Status | Exercise and expectation | Observed result |
|---|---|---|---|
| Native model | IMPLEMENTED AND VERIFIED | 350 seeded edits with selection, undo, Unicode and punctuation should agree with full indexing | Pass, line starts, counts and flushed preview text agree |
| Real text events | IMPLEMENTED AND VERIFIED | Commit English and Urdu, change mode and keep text | Pass in native headless scene |
| Grapheme editing | IMPLEMENTED AND VERIFIED | Move past and delete complete combining, CJK and joined emoji clusters | Pass for covered examples |
| GFM tasks | IMPLEMENTED AND VERIFIED | Route a checkbox to the correct original offset, undo and redo | Pass in parser and headless interaction tests |
| Editing helpers | IMPLEMENTED AND VERIFIED | Check markers, fences, continuation, wrapping, formatting and undo | Pass for covered examples |
| Find and replace | IMPLEMENTED AND VERIFIED | Replace Unicode, case, word and selection matches, undo as one edit | Pass, desktop [replace dialog](verification/screenshots/replace.png) shows actual results |
| Files and workspace | IMPLEMENTED AND VERIFIED | Exclusive create, read, save, switch, search nested paths, rename, remove and refuse overwrite | Pass on the tested native hosts |
| File safety | IMPLEMENTED AND VERIFIED | Reject changed baselines and Linux final symlinks, check private mode and Unicode path | Pass on the tested paths |
| Autosave | IMPLEMENTED AND VERIFIED | Cycle delay, focus loss, document switch and disabled, then restore a recovered document | Native tests passed for selected triggers, conflicts, persisted mode and no automatic save of untouched recovered content |
| Theme files | IMPLEMENTED AND VERIFIED | Validate 11 palettes and Ember against schema, sample contrast | [Pass](verification/contrast.txt) for checked pairs. Does not certify accessibility |
| Recovery | IMPLEMENTED AND VERIFIED | Refuse a second session, persist a named change, protect an external edit, kill the fixture and relaunch | Pass on X11, [log](verification/recovery.txt) and [recovered draft](verification/screenshots/recovery.png) |
| Themes | IMPLEMENTED AND VERIFIED | Resolve inheritance, reject cycles, invalid colors and oversize input, repeat preview and cancellation 100 times | Pass for covered inputs and selection/undo checks |
| VS Code subset | IMPLEMENTED AND VERIFIED | Map TextMate and semantic color fixtures, omit external include | Pass for test file only |
| Theme reload | PARTIALLY IMPLEMENTED | Reload corrupted active theme and preserve current colors | Pass for explicit reload, focus-based refresh needs wider desktop testing |
| Document actions | IMPLEMENTED AND VERIFIED | Open from row menu and Shift+F10, choose Favorite | X11 [action menu](verification/screenshots/document-actions.png) opens. Bookmark visible in both split views. Original secondary-click attempt failed on X11 |
| Modal keyboard | IMPLEMENTED AND VERIFIED | Open Settings, navigate with arrows and Escape, open Themes via Enter | First capture exposed blocked keys. Regression test and recapture pass |
| Native graphics | IMPLEMENTED AND VERIFIED | Xvfb + lavapipe and Cage with DISPLAY unset should draw the actual fixture | Pass on Fedora x86-64. Also inspected Ubuntu hosted X11 screenshots for both architectures |
| Responsive layout | PARTIALLY IMPLEMENTED | Inspect 800 × 520 and six sizes through 4K plus Xft.dpi 96–240 | Captured, principal panes remain visible. Physical monitor changes and all panels at every size unverified |
| Packaged Linux content | IMPLEMENTED AND VERIFIED | Extract four formats, verify hashes and launch fixture from each | [Pass](verification/package-tests.txt) on build host only |
| Export formats | IMPLEMENTED AND VERIFIED | Use Zenity to export Markdown, HTML and text in private X11 | [Pass](verification/actions.txt). Markdown bytes match, HTML includes CSP and heading, text removes emphasis syntax. Separate malicious-input unit test passed |
| Clipboard and Save as | IMPLEMENTED AND VERIFIED | Copy all source to a new document via native X11 clipboard, paste and Save as using Zenity | Copied file matches original bytes |
| Install custom theme | IMPLEMENTED AND VERIFIED | Choose Ember in Zenity, compare installed file and persisted ID, restart | [Installed and selected](verification/screenshots/installed-theme.png). Initial driver left a GTK completion suffix in the path. Corrected driver passed |
| PDF and print | NOT IMPLEMENTED | Generate and inspect a PDF | No print backend |
| Windows | PARTIALLY IMPLEMENTED | Native tests, release, ZIP, installer and smoke process | 32 passed and top-level window detected. No screenshot, end-user OS test or installer execution |
| macOS ARM64 | PARTIALLY IMPLEMENTED | Verify app structure, package, code signature and process liveness | 32 passed, app signed ad hoc, DMG verified, process stayed up six seconds. No visual check |
| macOS Intel | BLOCKED BY TOOLCHAIN | Cross-compile the same entry point on ARM64 | Failed at code emission, see [platform matrix](PLATFORM_SUPPORT.md) |
| Desktop accessibility | IMPLEMENTED BUT UNVERIFIED | Check labels, focus, scaling and spoken output on supported desktops | No complete screen reader audit |
| Full interaction audit | NOT IMPLEMENTED | Click every action, validate every preference, platform clipboard, drag and IME | Only selected interactions tested |
| Power-loss scenarios | NOT IMPLEMENTED | Inject disk full and directory sync errors, validate recovery on removable media | Process termination tested separately |

[Four-platform CI](https://github.com/ChSab178/BloodMark/actions/runs/51957136128) and the local suite used application revision bfcf379. Each native suite executed 32 cases with zero skipped or refused. Windows ran on a hosted server. Intel Apple was a separate unsuccessful probe. Earlier tests and hosted stress results refer to the revisions recorded in their sections.

## Reproduction

The X11 suite needs Xvfb, xauth, openssl, xdotool, ImageMagick import, procfs and a Vulkan ICD. Supply VK_DRIVER_FILES for the desired test ICD. The isolated scripts never use the logged-in desktop. Run the recovery mode only against the disposable fixture. It kills its own child.

```sh
scripts/offline.sh test
scripts/offline.sh check
scripts/offline.sh release
export VK_DRIVER_FILES=/usr/share/vulkan/icd.d/lvp_icd.x86_64.json
SCREEN=3840x2160 scripts/virtual-display.sh suite
scripts/virtual-display.sh recovery
# Fedora X11 test also needs Zenity, xvfb-run and GNU timeout
timeout 95 verification/tools/desktop-actions.sh
scripts/virtual-display.sh latency
scripts/virtual-display.sh stress
LARGE=1 scripts/virtual-display.sh large
for factor in 100 125 150 175 200 250; do
  SCREEN=3100x1900 DPI=$((factor*96/100)) WIDTH=$((1122*factor/100)) HEIGHT=$((701*factor/100)) scripts/virtual-display.sh "scale-$factor"
done
scripts/wayland-smoke.sh
```

Run `python3 verification/tools/check_themes.py` with jsonschema installed to validate palette data. The latency check uses Python and libXtst. Use the actual ICD filename on your system. Scaling uses xrdb. Wayland requires Cage, wlroots headless/pixman and grim. These scripts test fixture states, with no automated pixel-perfect verdict. Compare [dark](verification/screenshots/dark-split.png) and [light](verification/screenshots/light-split.png) at 1122 × 701 against [the reference](design/references/desing.png). Review the [capture gallery](verification/screenshots/) for all modes, settings, appearance, themes, palette, focus, replace, unsaved, empty, narrow and large documents.

Before release, repeat on physical displays, exercise native file pickers and system clipboard, crash during a publish, test offline installation on clean systems, check auxiliary windows and fullscreen, and review assistive technologies with native speakers.

## Fedora RPM revision 2

30/30 native tests passed locally with Blood 0.0.23. The new 800 × 520 test checks the minimize, maximize, restore and close actions, including the unsaved quit prompt. Reusing a cached scene across externally changed maximize states initially missed the changed button. The test now constructs each state independently, so it does not prove live transitions. The [Wayland capture](verification/screenshots/wayland.png) shows the controls. In a nested Cage session on Xvfb, clicks produced xdg_toplevel.set_minimized, unset_maximized and destroy. Cage kept the window maximized. Actual GNOME minimize, maximize, restore and drag behavior remains unverified. DNF resolved an upgrade from revision 1 with --assumeno. The installed package was left untouched because DNF reported a pending offline transaction. Earlier hosted and package results above predate this revision.

## Fedora RPM revision 3

32/32 local native tests passed. The original Ctrl+A changed the selection but the text nodes painted no background. The [corrected capture](verification/screenshots/select-all.png) shows selection across syntax runs and newline cells. Run `verification/tools/shortcuts.sh` from the repository root with Cage, Xvfb, xdotool, ImageMagick and a Vulkan ICD. The script passed on a nested Wayland desktop. It checks saved bytes after select-all replacement, Ctrl+Home, Ctrl+Shift+Right, bold, undo, Ctrl+End, word deletion, clipboard copy, paste, cut and redo. DNF resolved the revision 2 to 3 upgrade in a dry run. The same editor revision passed 32 native tests on both Windows and macOS. Native keyboard events and system clipboard behavior on those desktops still need manual verification.


## Shared shortcuts across packages

The [package test](verification/package-tests.txt) verified identical stripped executables for the Linux x86-64 portable archive, RPM, DEB and AppImage. Each extracted package launched on a private X11 display and passed the nested Wayland keyboard test. Reproduce with `CHECK_SHORTCUTS=1 scripts/test-packages.sh`. The test requires the dependencies above and a Cage build that supports an X11 backend. The four hosted jobs exercised the same selection, shortcut and Unicode tests via the native headless harness. On macOS the primary shortcut modifier maps to Command. System-level keyboard testing remains separate.

The downloaded Ubuntu x86-64 archive also passed the [Wayland keyboard test on Fedora](verification/ubuntu-on-fedora.txt).

## Source layout regression checks

Revision 4219ed5 moved 18 source and test files with identical content. Local Fedora checks passed in the required order with Blood 0.0.23. The offline suite ran 32 of 32 tests, check and lint completed with 93 advice diagnostics, and the optimized Linux build linked the bundled wgpu library. The quick benchmark completed the 100, 1,000 and 10,000 line runs.

On private displays the X11 suite and Wayland smoke test passed. A byte comparison against revision 6ac8921 matched both themes in all three modes, the narrow window, Settings, Themes, Replace, select-all and Wayland screenshots. The reference comparison metrics were unchanged. The installed-theme retest differed in the breadcrumb containing the generated temporary directory. Clipboard, Save as, three exports, theme installation and restart, Wayland shortcuts, session locking, conflict protection, autosave and forced-termination recovery passed. The four Linux x86-64 formats rebuilt in a separate output directory, contained identical editor binaries and launched after extraction. The previously distributed artifacts and their checksums remain unchanged.

[Full native CI for the source move](https://github.com/ChSab178/BloodMark/actions/runs/51958039901) passed on Ubuntu 24.04 x86-64 and ARM64, Windows Server 2025 x64 and macOS 26 ARM64. Each executed all 32 tests with zero failures, skips or refusals. Both Ubuntu jobs mapped windows. Windows detected a top-level window. macOS verified the DMG and observed the process running for six seconds. No Windows or Mac pixel comparison was performed.

## Window zoom and Settings (252b075)

Blood 0.0.23 offline native tests passed 33/33 on Fedora x86-64. Check, lint (advice only) and release build succeeded. The new key regression covers zoom with theme sizes enabled, below-default scaling, reset and modal shortcuts. Layout checks cover all four pages at 800×520.

Xvfb with software Vulkan rendered [General](verification/screenshots/settings.png), [light mode](verification/screenshots/settings-light.png), [Appearance](verification/screenshots/appearance.png) and [Editing](verification/screenshots/settings-editing.png). Clicks changed zoom, light mode, sections and wrapping. The suite opened the theme browser with Enter twice. Nested Wayland delivered Ctrl+=, Ctrl+Shift+=, Ctrl+0 and Ctrl+- with recorded scales of 105, 110, 100 and 95 percent. Run `verification/tools/shortcuts.sh` to repeat the Wayland checks. Physical desktop input, assistive technology and non-Linux zoom behavior still require review.

The X11 fixture stopped at 75% and 150%. After quitting at 150%, the next launch displayed 150% and Ctrl+- saved 145%. At 800×520 and 150% the compact dialog hides explanations and scrolls. The desktop integration test also passed clipboard, Save as, HTML/Markdown/text export, theme installation and relaunch. All four locally extracted packages passed the extended shortcut script and used identical executables.
