# Architecture

One `ui.app.Runner` owns a native window. Its shell declares initial dimensions, minimum size, close policy and theme. Input goes through the native window and the shared `Msg` dispatcher. The UI reads an immutable application snapshot during draw. This is one source tree for all native hosts.

## Ownership

`App.doc.body` is the active `ui.doc.Document`. Edits pass through its revision-checked replace, undo and redo operations. UTF-8 byte offsets refer to the current revision. Selection is snapped to grapheme boundaries. The line index, word count and preview are derived values. Inactive documents retain their own history and selection in `App.others`. The filename opens a picker for these buffers. Disk baselines are independent of undo history.

`md.parse_events` in GFM mode provides blocks and source ranges. Preview task actions identify source byte positions, validate the bracket marker and replace one byte through the editor. Preview text is drawn with native nodes. The standalone HTML export uses the safe Markdown renderer plus a restrictive content security policy. Local or remote image fetching is disabled.

## Scheduling

The source renders a bounded set of visible rows. The preview paginates long block sequences. Each edit synchronously updates derived content. Timers carry generations so obsolete autosaves and recovery requests are ignored. Workspace search uses a separate generation and processes bounded groups of files between UI turns. Individual file reads and directory enumeration are synchronous.

## File safety

The standard library abstracts filesystem differences. The desktop adapter delegates clipboard operations to the live window, uses Blood dialogs on Apple and Windows, and launches Zenity without a shell on Linux. If unavailable, an in-app path field is offered. On Linux, confirmed HTTP(S) links go to xdg-open as a separate argument.

A session lock prevents two running instances sharing one recovery file. Existing saves compare bytes to the original baseline, reject missing or changed files and use `std.sys.Fs.write_atomic`. New files use exclusive creation and sync. Save as retains the old path on failure. UTF-8 BOM and uniform CRLF are preserved. A failed save leaves the in-memory document dirty. The filesystem check and write are separate operations. This is not a transactional compare-and-swap.

The session is atomically replaced after a recovery delay, document switches and normal exit. Corrupt session data is preserved and recovery is disabled for that run. Drafts can be recovered on restart. Quitting with dirty documents offers a recovery option. Never treat recovery as the only backup.
