# Visual Direction

Boards: **01 Visual Direction**, **08 World Themes**, **11–20 Adventure Maps**.

## Two deliberate styles

| | Gameplay | Adventure Map |
|---|---|---|
| Style | Minimalist flat pixel art | Premium, detailed painted pixel art |
| Pixel scale | 1 art px = 3 pt, tile 8 art px = 24 pt, nearest filter | Painted backgrounds 1688 × 780 (2 × 2 viewports) |
| Palette | 2–3 flat colours per screen: warm paper bg `gp-bg #EFD9B4`, near-black terrain `gp-terrain #2B2233`, red accent `gp-scarf #E8483B` | One dominant hue and one accent per world (`wNN-primary/secondary/accent`) |
| Effects | No gradients or blur. Motion sells jokes (0.08 s pops, small shakes) | Ambient FX layer (L1): water, smoke, birds, fog, embers |
| Rule | Traps look identical to safe tiles until triggered | No text or logos in art. All labels are live UI |

UI bridges the two styles with deep-indigo panels (`ui-surface #251F45`), gold accents (`accent-gold #FFC83D`) and pixel display type.

## Do

- Keep silhouettes readable at 30 × 39 pt.
- Reuse components and tokens (see [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md)).
- Telegraph **safe** routes (springs, platforms), not traps.
- Pair colour with an icon or shape for every state (locked, completed and so on).
- Keep the 44 pt left/right safe insets free for UI.

## Don't

- Copy any existing game's character, logo, levels or exact art.
- Bake the game name into artwork. The name is the `app_name` config value.
- Use gradients or blur in gameplay sprites.
- Put precise platforming under touch-control zones (pink in the stage technical layouts).

## Character

"Nib" is an original small horned imp silhouette with a red scarf and two eye pixels. It is designed to read at 10 × 13 art px. See board 04.

## Adventure map art

Ten AI-assisted painted-pixel backgrounds are stored in `design/assets/maps/wNN_<name>_bg.png`. They are source art for design. Final production art may be repainted or upscaled ([ASSET_MANIFEST.md](ASSET_MANIFEST.md)). Each map has a landmark finale at Level 20, a winding path and world-specific ambient FX notes (board 11–20 "World Notes").

## Accessibility

- Reduced Motion halves shakes, replaces Screen Flip with a fade and disables map ambient FX.
- The Flash Effects toggle disables the white death flash.
- Hazards stay readable without colour (spike shapes), and states always carry icons.
