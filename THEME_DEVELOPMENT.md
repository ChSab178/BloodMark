# Author a theme

Start with [Ember](examples/ember.bloodtheme.json). Open the [v1 schema](bloodmark-theme.schema.json) for token names and types. Set a unique lowercase ASCII ID and a short display name. Save UTF-8 JSON as `my.ink.bloodtheme.json` and install from Appearance.

```json
{
  "schemaVersion": 1, "id": "my.ink", "name": "Ink", "type": "light",
  "version": "1.0.0", "extends": "bloodmark.light",
  "colors": {"preview.heading": "#123344", "editor.cursor": "#9C2811"},
  "syntax": {"heading": "#884010", "link": "#126180"},
  "typography": {"editorFontSize": 16, "previewFontSize": 20}
}
```

Use a regular file up to 65,536 bytes. IDs permit lowercase letters, digits, periods, underscores and hyphens, start with an alphanumeric and cannot contain consecutive periods. Bloodmark reserves the bloodmark. prefix. Parents resolve by ID only. Use at most 16 layers including the theme. Each token group accepts at most 96 entries. The schema is stricter than runtime about unknown keys. Unsupported values never load resources. Runtime ignores extra metadata, rejects malformed colors and bounds font sizes. Keep names within 80 UTF-8 bytes.

Resolution starts with the chosen light or dark base, then merges ancestor definitions, the child and user overrides. Related fields such as the foreground of a paragraph inherit defaults when unspecified. Color values are opaque #RRGGBB. Syntax names live in the syntax object or use the syntax. prefix in overrides. Size suggestions do not change session defaults. Font families and line height are outside v1.

Before distributing, switch themes with a selection, preview and cancel, test high-DPI and narrow layouts, and verify foreground, selected text, disabled controls, checked tasks and errors in both panes.
