# Bloodmark

A local Markdown editor written in Blood 0.0.23 with the native `pkg/ui` toolkit. Development build, **not ready for daily use**. See [test evidence](TESTING.md) and [limitations](KNOWN_LIMITATIONS.md) before editing important files.

## Start

Install Blood 0.0.23 and the [platform prerequisites](BUILD.md). On Linux, the window needs Vulkan and wgpu-native v29 at **build time and runtime**. A compiler-only environment can run headless tests.

```sh
export PATH="$HOME/.blood/bin:$PATH"
scripts/renderer.sh
scripts/offline.sh test
scripts/offline.sh check
scripts/offline.sh release
build/linux-x86_64/bloodmark
```

Open a workspace and document by passing both paths. The fixture script copies the notes into a disposable workspace and uses a separate home directory.

```sh
scripts/fixture.sh
```

Click the source to start typing. Shift+F10 opens actions for a named document. Ctrl+Shift+P opens commands. Use Command on macOS. Choose Favorite from Commands for the reference document. Click the filename to access background documents including unsaved drafts. New files use Save as. Existing files autosave after one second by default. In Settings choose After delay, On focus loss, On switch or Disabled. A recovered draft stays local until saved or edited.

Settings, recent paths, the open workspace and recovery data live in `~/.bloodmark/session.json`. Recovery includes plaintext unsaved text and its baseline. The editor does not send documents to a server. External web links require confirmation. Review [file safety](ARCHITECTURE.md) before use.

## Desktop evidence

[Dark split](verification/screenshots/dark-split.png) · [Light split](verification/screenshots/light-split.png) · [Theme preview](verification/screenshots/theme-preview.png) · [Wayland](verification/screenshots/wayland.png) · [Recovery](verification/screenshots/recovery.png)

Use Settings → Appearance → Themes for the local theme library. See [customization](THEMES.md), [measured performance](PERFORMANCE.md), [platform results](PLATFORM_SUPPORT.md), [packaging](PACKAGING.md) and [remaining work](PROGRESS.md).

## Project map

- `main.blood`, `platform.blood` manage the native host and platform integration.
- `document.blood`, `markdown.blood`, `input.blood` handle text, Markdown and editing.
- `commands.blood`, `storage.blood` handle commands, files and recovery.
- `themes.blood`, `appearance.blood` and `vscode.blood` handle the library and importer. `language.blood` provides script fonts and partial message lookup.
- `theme.blood`, `layout.blood`, `panes.blood`, `panels.blood` draw the UI.
- `package.blood`, `tests.blood`, `scripts/`, `vendor/` support building and verification.
- `fixtures/`, `design/references/`, `assets/`, `licenses/` hold the sample, design, local resources and notices.
