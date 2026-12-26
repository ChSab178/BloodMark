# Bloodmark visual system

The source of truth is `design/references/desing.png`, 1122 × 1402. Each state occupies about 1122 × 701. The dark reference occupies the upper half. Only one state is drawn at a time.

The sidebar ends around x=252, the pane divider around x=681, the toolbar near y=61, pane labels near y=105 and the footer starts near y=648. The view uses 252 logical points by default for the sidebar, 60 for the toolbar, 44 for pane headings and 52 for footers. Divider handles offer a 5-point target with a one-point stroke. Layout uses the viewport and host scaling.

`theme.blood` defines sRGB tokens, text, tool geometry and outline canvas icons. Dark paper is #101013 with #18181B navigation. Warm light paper is #FCF9F5 with #F0EBE5 navigation. The logo combines an orange drop with a cutout nib, with SVG artwork in assets. The sidebar uses native vector drawing.

System sans text serves navigation. Local Liberation Mono and Serif files are registered for the editor and preview, with system fallback. Default source and reading sizes are 15 and 19 points. Keep the page unadorned. Do not add covers, gradients, illustrations, badges or duplicate theme panels.

These dimensions are design targets. Headless geometry tests verify a subset. The rendered appearance still requires screenshot comparison.
