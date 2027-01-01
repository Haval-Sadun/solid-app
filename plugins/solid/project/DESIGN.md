# {{AppName}}: Design
Version: 0.1 · Status: DRAFT · Based on SPEC v{{x}} · Date: {{YYYY-MM-DD}}

> **How it looks.** Written by `/solid:design`, approved by you from the pictures in `design/preview.html`.
> The product uses these values and no others; `sh tool/check.sh` compares them with its theme file.

## 1. Direction
- Feeling: {{calm, warm, quick}}
- Not wanted: {{…}}
- Examples and what is good about them: {{`design/examples/…`: the big photos}}
- Colours offered and chosen: {{Forest, Clay, Night → owner took Clay}}
- Styles offered and chosen: {{A calm, B bold, C classic → owner took B with the buttons of A}}
- How it speaks: {{informal, short}}

## 2. Colours
> Names by role (`primary`, `onPrimary`, `surface`, `error` …), not by colour. Dark: "-" without a dark mode.

| Name | Light | Dark | Used for | From |
|---|---|---|---|---|
| `primary` | {{#hex}} | {{#hex}} | {{main button}} | {{logo}} |

## 3. Sizes and type
> One number per row, spaces and icon sizes included. The same name stands in the theme file.

| Name | Value | Used for | From |
|---|---|---|---|
| `radiusCard` | {{number}} | {{cards}} | {{sketch B}} |

Font: {{Roboto / name, file in `design/fonts/`, licence}}

## 4. Parts
> Every part that appears more than once, with its colours, sizes, variants (main, quiet, deleting) and states (normal, pressed, not available, loading; website: mouse over it, chosen by keyboard). An icon without a word: its name for reading aloud.

- **Main button:** {{…}}

## 5. Screens
> From top to bottom, as in `design/preview.html`.

- **S01 {{Home}}:** {{…}} · States: {{normal, empty, no internet}}

## 6. Pictures, icon, logo
| What | File | From |
|---|---|---|
| {{app icon}} | {{`design/icon.html`, or the owner's file}} | {{owner}} |

## Changes
| Version | Date | What changed | Why |
|---|---|---|---|
| 0.1 | {{date}} | first draft | n/a |
