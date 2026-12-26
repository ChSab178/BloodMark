# Appearance

Use Settings → Appearance → Color theme → Choose, or search for Preferences: Color Theme in the command palette. Type a fuzzy query, use arrows to preview, Enter to apply and Escape to return to the committed palette. Mouse selection commits directly. With Follow system on, the next focus transition can restore the system preference. Select a theme, then choose Use for light or Use for dark to change the sidebar switch.

Built-ins are Bloodmark Dark, Bloodmark Light, Midnight, Graphite, Carbon, Paper, Sepia, Forest, Ocean, High Contrast Dark and High Contrast Light. The last two have increased divider and syntax contrast. Neither has undergone a full accessibility audit.

## Install and customize

1. Choose Install theme and select [Ember](examples/ember.bloodtheme.json). If a native picker is unavailable, enter the absolute path.
2. [Check the installed result](verification/screenshots/installed-theme.png). Open Themes and search for Ember. Installed files live in `~/.bloodmark/themes` under the theme ID. Editing a file and returning to the window triggers revalidation. Reload themes does this explicitly. There is no polling or background watcher.
3. Edit overrides accepts one JSON object, for example `{"editor.cursor":"#EA6433","syntax.bold":"#A04130"}`. Overrides apply to all themes. Use an empty object to clear them.
4. Duplicate theme installs a child referring to the active ID. Export theme saves its definition to an unused path. Include any custom parents when sharing. Local overrides are separate.
5. Remove current theme requires confirmation and refuses built-ins or parents in use. Reset appearance clears overrides and resets appearance preferences. Custom files stay installed.

Theme font sizes are opt-in. Adjusting a personal size disables suggestions. Previewing a palette preserves the source, selection, history and scroll model. System preference lookup uses GNOME gsettings on Linux, defaults on macOS and the Personalize setting on Windows, queried on startup or focus regain. Availability depends on the desktop.

## Import VS Code

Select Import VS Code and choose a standalone UTF-8 JSON theme. The converter reads a subset of editor, sideBar, list, statusBar, textLink, focus, caret and line-number colors. TextMate foreground mappings include Markdown headings, bold, italic, raw, quotes, lists, links and punctuation. Semantic string, comment, keyword and operator colors map approximately to code, quote, heading and punctuation. Semantic colors win. Import discards unknown properties. Missing type defaults to dark.

No JSONC, extension packages, include resolution, code execution, external resources, icon packs, TextMate evaluation, transparent colors or complete VS Code compatibility. Use six hex digits or a lowercase ff opacity suffix. Do not share converted themes without permission. See the [VS Code guide](https://code.visualstudio.com/api/extension-guides/color-theme) and [color reference](https://code.visualstudio.com/api/references/theme-color).
