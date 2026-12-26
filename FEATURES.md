# Feature checklist

[Testing](TESTING.md) records which paths were exercised. A check here means code exists, with scope as described.

- [x] One Blood native UI codebase, minimum and initial window sizing, dark and paper themes, local fonts, outline drawing, source/split/preview modes and focus layout.
- [x] File tree, nested directories, recently accessed files, favorites, workspace search, quick open, active document menu, history and multiple buffers.
- [x] UTF-8 document model, selection, insertion, deletion, keyboard and pointer navigation, clipboard adapter, undo, redo, line numbers, wrapping, bracket pairs, simple indentation, fence and list continuation.
- [x] GFM parsing, source-linked task toggles, clickable links with confirmation, bold/italic/inline code spans, headings, lists, quote bars, code text and copy action.
- [x] Native file picker adapters, open, new, save, Save as, Save all for named buffers, rename/move, duplicate, reveal folder, conflict refusal, session recovery and autosave.
- [x] Find, previous/next, case and whole word filters, selection scope, replace one and undoable replace-all.
- [x] Export to HTML, plain text and Markdown, or copy to clipboard.
- [x] Settings for theme, wrapping, line numbers, automatic pairs, list continuation, source-driven scroll sync, tab width, autosave trigger and delay and font sizes.
- [ ] Full reference comparison, native platform testing, release packaging, performance qualification, accessibility and outstanding product features in [Known limitations](KNOWN_LIMITATIONS.md).

## Keyboard map

Use Ctrl on Linux and Windows, Command on macOS. Escape dismisses panels or exits focus mode.

| Modifier | Keys and actions |
| --- | --- |
| Ctrl | N new, O open, S save, W close, Z undo, Y redo |
| Ctrl | A select all, C copy, X cut, V paste, B bold, I italic |
| Ctrl | 1 source, 2 split, 3 preview, K quick open, F find, H replace |
| Ctrl | comma settings, equals larger, minus smaller, 0 reset |
| Ctrl+Shift | O folder, S Save as, Z redo, P commands, F workspace search |
| Ctrl+Shift | B sidebar, L link, C fence, E export, plus larger |
| None | F11 fullscreen, arrow keys and Enter for panel choices |

The filename opens inactive documents. Hover over a file and select its three-dot icon, or press Shift+F10 on the active file, to open document actions. Use Commands to favorite the active file. The Settings rows toggle or cycle their values. Autosave cycles between After delay, On focus loss, On switch and Disabled. Delay is configured separately.

## Runtime customization

Open Settings → Appearance for [theme installation, overrides and preferences](THEMES.md). Ctrl+Shift+P also exposes Preferences: Color Theme. The native renderer supports optional theme font sizes, three application scale steps and eleven built-ins. See [verification matrix](TESTING.md) for tested scope.

In the source editor, use Ctrl+Home or Ctrl+End to move to document boundaries, Ctrl+Left or Ctrl+Right to move by word and Ctrl+Backspace or Ctrl+Delete to remove words. Hold Shift with navigation to extend the selection. Ctrl+A selects the entire source.
