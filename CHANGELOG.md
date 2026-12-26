# Changelog

## 0.1.0 development

- Fixed full-window zoom, including below 100%, and separated text sizing from interface scale.
- Replaced the Settings command list with General, Appearance, Editing and Saving pages.

- Added shared native Blood editor, file tree, modes, theme tokens and local fonts.
- Added GFM preview, editable task markers, selection-aware search and document history.
- Added filesystem adapters, draft recovery, explicit conflict checks and export paths.
- Added native automated tests, reference fixture, an offline source bundle and platform packaging scripts.

This build has not passed graphical or cross-platform acceptance.

### Native verification update

- Integrated checksum-pinned wgpu-native v29 and restored the pinned Metal shader.
- Added a file row action menu and Shift+F10 fallback for hosts that drop right-clicks.
- Added native hosted jobs, Linux package builders, a Windows installer, graphical fixture and crash tests.
- Cache word counts through multiline edits, undo and redo and coalesce preview work for large documents.
- Added runtime themes, inheritance, a VS Code color subset, overrides and keyboard preview.
- Fixed modal key routing, mixed-script rendering on Linux and Windows path handling.
- Added focus-loss and document-switch autosave with recovered-draft protection.
- Changed saves to durable staged writes with a second conflict check and private defaults.
