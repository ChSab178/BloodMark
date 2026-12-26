# Architecture

One `ui.app.Runner` owns a native window. Its shell declares initial dimensions, minimum size, close policy and theme. Input goes through the native window and the shared `Msg` dispatcher. The UI reads an immutable application snapshot during draw. This is one source tree for all native hosts.

## Source layout

The [project map](README.md#project-map) groups files by responsibility inside one package. All modules keep the existing bloodmark namespace. The entry point lives in src/app/main.blood. The build wrappers stage src/ and tests/ recursively alongside the manifest. Blood recognizes the native test filenames and excludes them from release builds. The benchmark wrapper adds its entry point only to a temporary build tree.

## Ownership

`App.doc.body` is the active `ui.doc.Document`. Edits pass through its revision-checked replace, undo and redo operations. UTF-8 byte offsets refer to the current revision. Selection is snapped to grapheme boundaries. The line index, word count and preview are derived values. Inactive documents retain their own history and selection in `App.others`. The filename opens a picker for these buffers. Disk baselines are independent of undo history.

`md.parse_events` in GFM mode provides blocks and source ranges. Preview task actions identify source byte positions, validate the bracket marker and replace one byte through the editor. Preview text is drawn with native nodes. The standalone HTML export uses the safe Markdown renderer plus a restrictive content security policy. Local or remote image fetching is disabled.

## Scheduling

The source renders a bounded set of visible rows. The preview paginates long block sequences. Each native edit delta identifies the old line interval to replace. Multiline edits, single-line edits, undo and redo share a line index with cached word counts. Preserve counts outside the changed interval, shift later byte offsets and recount the affected lines. The native buffer splices UTF-8 and bounds history to 512 edits and 16 MiB per document. A separate rope would duplicate ownership. Baseline profiling showed that counting and parsing dominated splicing.

Small documents refresh the preview immediately. At 65,536 bytes before an edit, mark the preview stale and defer the full GFM parse 55 ms. A generation check coalesces obsolete work. Source-only mode delays pending parses until needed. Reject stale checkbox actions and flush before plain-text export or switching to a preview. All of this work still runs in the event loop. Timers carry generations so obsolete autosaves and recovery requests are ignored. Workspace search uses a separate generation and processes bounded groups of files between UI turns. Individual file reads and directory enumeration are synchronous.

## File safety

The standard library abstracts filesystem differences. The desktop adapter delegates clipboard operations to the live window, uses Blood dialogs on Apple and Windows, and launches Zenity without a shell on Linux. If unavailable, an in-app path field is offered. On Linux, confirmed HTTP(S) links go to xdg-open as a separate argument.

A session lock prevents two running instances sharing one recovery file. Existing saves compare bytes to the original baseline, reject missing or changed files and stage through `std.sys.AtomicFile`, recheck the baseline and call `commit_durable(.Stable)`. POSIX staging requests existing permission bits filtered through umask for named documents and private mode for state files. Final-component links and multiple hard links are refused for replacement. Reads use the stat size and bounded no-follow helper. New files use exclusive creation and sync. Save as retains the old path on failure. UTF-8 BOM and uniform CRLF are preserved. A failed save leaves the in-memory document dirty. The filesystem check and write are separate operations. This is not a transactional compare-and-swap.

Autosave triggers are mutually exclusive and persisted in autosave.json. Named files default to a one-second delay. Switching or focus loss can be chosen instead. A recovered draft remains in memory without automatic publication until edited. The session is atomically replaced after a recovery delay, document switches and normal exit. Corrupt session data is preserved and recovery is disabled for that run. Drafts can be recovered on restart. Quitting with dirty documents offers a recovery option. Never treat recovery as the only backup.

## Themes and native adapters

`Registry` holds parsed data and a resolved Theme. Startup, install, explicit reload and focus regain scan bounded sets of regular files. The dispatcher owns preview and commit transitions. Only committed IDs go to appearance.json. Theme failure keeps the last usable in-memory registry. A window-level binding cannot cross a modal barrier, so modal shortcuts live inside the panel.

Platform differences in clipboard, pickers, reveal and system preference lookup live in src/platform/platform.blood. The runner owns font registration, handles, scale and window lifetime. The Mac bundle uses Resources, other hosts use sibling assets. File operations use the Blood host implementation. Some controls have English fallback labels in assets/locales. Command IDs remain English.
