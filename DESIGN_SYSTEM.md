# Bloodmark visual system

The source of truth is `design/references/desing.png`, 1122 × 1402. Each state occupies about 1122 × 701. The dark reference occupies the upper half. Only one state is drawn at a time.

The sidebar ends around x=252, the pane divider around x=681, the toolbar near y=61, pane labels near y=105 and the footer starts near y=648. The view uses 252 logical points by default for the sidebar, 60 for the toolbar, 44 for pane headings and 52 for footers. Divider handles offer a 5-point target with a one-point stroke. Layout uses the viewport and host scaling.

`src/themes/theme.blood` defines sRGB tokens, text, tool geometry and outline canvas icons. Dark paper is #101013 with #18181B navigation. Warm light paper is #FCF9F5 with #F0EBE5 navigation. The logo combines an orange drop with a cutout nib, with SVG artwork in assets. The sidebar uses native vector drawing.

System sans text serves navigation. Local Liberation Mono and Serif files are registered for the editor and preview, with system fallback. Default source and reading sizes are 15 and 19 points. Keep the page unadorned. Do not add covers, gradients, illustrations, badges or duplicate theme panels.

The [dark](verification/screenshots/dark-split.png) and [light](verification/screenshots/light-split.png) captures were checked against the original. The center rule falls near x=689 instead of x=681. The header, brand, gutter and footer follow the source proportions. The second pass enlarged the title, adjusted checkbox spacing and drew an explicit nib cutout. Liberation metrics, icon outlines, system shortcuts, alphabetical tree order, trailing newline and computed counts differ from the illustration. No artwork is added to the document.

Keep color resolution in src/themes/theme.blood. Use [v1 tokens](bloodmark-theme.schema.json) and the runtime palettes under assets/themes. Font suggestions require consent. Test split, source, preview, narrow layouts and keyboard focus in both reference themes before changing dimensions.

The latest reference capture sets the favorite through the live document menu. The bookmark is an outline to match the file icons. The rendered fixture reports 41 words. The reference illustration shows 64. Keep the live count tied to the document.

Run `verification/tools/compare.sh` with ImageMagick 7 after a fresh suite. It checks dimensions and reports [regional pixel errors](verification/comparison.txt) without rescaling. Normalized full-image RMSE is 0.159528 for dark and 0.168294 for light. The preview has the largest measured difference, particularly the serif metrics, checkbox sizes and inline wrapping. A shifted glyph affects many pixels. Use this as a regression baseline alongside the captures, never as a percentage match or an accessibility verdict.
