# Drawing an app

A phone is `<div class="phone" id="s01_empty_light">` = screen, state, light or dark
(`s01_light` is the normal state), 360×640, no status bar. The line height of all texts is one number without a unit, like 1.3: a row `lineHeight` in `DESIGN.md` and `line-height: var(--lineHeight)` in the drawing.
For tablets → `class="phone tablet"` (800×1280); for both → phones, and the main screens once more as tablet (`s01_tablet_light`). A longer page gets one more phone, scrolled to the end (`s01_end_light`).
The app icon, if the owner has none: `design/icon.html`, one full square of 1024×1024 with a simple sign on a filled ground, no text; shown in the
preview with `<iframe class="app-icon" src="icon.html"></iframe>`.
Icons: `<i class="icon">delete_outlined</i>`, always with an ending: `_baseline`, `_outlined`, `_rounded`; without it nothing is seen. No emoji.
A page with large system text is drawn as `<div class="phone large">`: its text sizes don't count as new ones. Only in `design/older.html`, never in `preview.html` (there every page is a state of the product); what is arranged differently then stands in `DESIGN.md`.
