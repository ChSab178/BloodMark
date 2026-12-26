# Known limitations and release blockers

## Platform validation

The supplied Linux executable exits with status 2 on this machine. The environment has no wgpu-native v29 renderer and disallows desktop socket access. Installing the renderer requires recompilation. The automated headless tests make no claim about rasterized text, icons, smoothness, native IME or screenshot fidelity.

No Windows or Apple build succeeded. The Linux host lacks Windows and Apple SDKs. The Intel macOS target also encountered compiler relocation errors. Windows desktop support is experimental upstream. Blood 0.0.23 documents missing Linux screen reader support, Wayland input methods and horizontal scrolling. See [pkg/ui](https://github.com/anomalyco/blood/blob/v0.0.23/pkg/ui/README.md) and [the Windows guide](https://github.com/anomalyco/blood/blob/v0.0.23/docs/windows-bootstrap.md).

## Protect your work

- Use disposable files for evaluation. No manual desktop audit or abrupt power-loss test has occurred. Recovery is plaintext, typically queued 250 ms after an edit. The latest keystrokes may be lost on termination. No encryption, versioned backups or recovery browser.
- Conflict checks occur at save time. There is a race between checking and replacing a file. Renames also check availability before moving. Concurrent external writers are not safe. No filesystem watcher, merge UI, permission or ACL preservation guarantee, or cross-volume move.
- New files use exclusive creation. Write failure can leave a partial new destination. Choose a new name and retry. The existing document stays in memory. UTF-8 only. Mixed line endings are not reliably round-tripped. Symbolic links are skipped in the tree.
- Keep recovery and settings separate from real files when testing. Corrupt sessions are left intact. Recovery is disabled until an unreadable session is repaired or moved aside. Save all cannot assign paths to untitled files.
- No delete/trash or file drag and drop. Recent history has a fixed limit. Search skips hidden entries, stops at depth 48 and 500 results, and skips files over 4 MiB for content search. Search uses disk content and may miss unsaved changes. Search work is split into UI turns, not a separate worker.

## Functional gaps

- The preview implements a subset of the presentation supported by the parser. Tables and code use text presentation. No syntax coloring inside code blocks, rendered local or external images, advanced table layout, anchor navigation, diagrams, math, footnotes or interactive table of contents. Nested list and quote structure, strikethrough and ordered numbering are approximate. Large paragraphs use simplified styling. Relative link handling is restrictive. The preview is paged at 150 blocks. Sync is one-way from source top line to preview block.
- The editor uses logical lines, monospace hit estimates and grapheme-aware wrapping. Bidirectional text shaping, composition, tab stops, pixel-perfect clicks, very long lines, horizontal navigation, drag autoscroll and scroll restoration are incomplete or unverified. Syntax coloring is heuristic. Matching bracket emphasis, regex search and highlighting all matches are missing.
- The command picker is keyboard oriented. Search result emphasis, shortcut hints, editable bindings, complete screen reader navigation, reduced motion, system theme following, interface scale and font family selection are incomplete or absent. Settings are compact toggles, not a complete preferences window.
- Autosave supports a typing delay or disabled. No focus-loss or switch-triggered file save. Ctrl+W and Quit may require another close after saving. OS window controls, picker behavior, visual hover state, clipboard, tooltips, scaling and drag behavior require desktop testing.
- Parsing, word count and the line index currently rebuild synchronously per edit. Large workspaces, very long documents and dense markup can exceed frame or node budgets. No sustained typing, idle CPU, startup or memory qualification.
- Export supports Markdown, standalone styled HTML and plain text. No PDF or print pipeline. No production installer, app icon registration, signed distribution or update mechanism.
