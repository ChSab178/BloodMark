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

## Zoom and settings

Press **Ctrl+=** or **Ctrl++** to zoom in, **Ctrl+-** to zoom out and **Ctrl+0** to reset. Use Command on macOS. Zoom adjusts the whole window in five percentage point steps from 75% to 150%. The setting is saved in `~/.bloodmark/appearance.json`.

Open [Settings](verification/screenshots/settings.png) with **Ctrl+,**. General has zoom controls and a clickable percentage for reset. Appearance manages theme files and system preferences. [Editing](verification/screenshots/settings-editing.png) changes source and reading sizes independently of zoom. Saving controls autosave. Use Left and Right to change sections, Up and Down to choose a row, Enter to activate it and Escape to close.

Click the source to start typing. Shift+F10 opens actions for a named document. Ctrl+Shift+P opens commands. Use Command on macOS. Choose Favorite from Commands for the reference document. Click the filename to access background documents including unsaved drafts. New files use Save as. Existing files autosave after one second by default. In Settings → Saving choose After delay, On focus loss, On switch or Disabled. A recovered draft stays local until saved or edited.

Settings, recent paths, the open workspace and recovery data live in `~/.bloodmark/session.json`. Recovery includes plaintext unsaved text and its baseline. The editor does not send documents to a server. External web links require confirmation. Review [file safety](ARCHITECTURE.md) before use.

## Desktop evidence

[Dark split](verification/screenshots/dark-split.png) · [Light split](verification/screenshots/light-split.png) · [Theme preview](verification/screenshots/theme-preview.png) · [Wayland](verification/screenshots/wayland.png) · [Recovery](verification/screenshots/recovery.png)

Use Settings → Appearance → Color theme → Choose for the local theme library. See [customization](THEMES.md), [measured performance](PERFORMANCE.md), [platform results](PLATFORM_SUPPORT.md), [packaging](PACKAGING.md) and [remaining work](PROGRESS.md).

## Project map

Bloodmark is a single Blood package. Run the existing build and test commands from the repository root.

| Path | Responsibility |
|---|---|
| [package.blood](package.blood) | Dependencies and entry point `bloodmark.main` |
| [src/app](src/app) | Window lifecycle, command dispatch, sessions and storage |
| [src/editor](src/editor) | Document model, input, Markdown and search |
| [src/ui](src/ui) | Layout, panes, settings, panels and shortcuts |
| [src/themes](src/themes) | Design tokens, appearance settings, theme loading and VS Code import |
| [src/platform](src/platform) | Desktop services, locale and script fonts |
| [tests](tests) | Native editor and theme tests |
| [benchmarks](benchmarks) and [verification](verification) | Performance harness, desktop checks and evidence |
| [assets](assets), [fixtures](fixtures) and [design](design) | Runtime assets, sample workspace and visual reference |
| [scripts](scripts), [packaging](packaging), [vendor](vendor) and [licenses](licenses) | Build tools, distribution, pinned dependencies and notices |
