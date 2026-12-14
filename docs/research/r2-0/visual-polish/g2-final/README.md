# Sunset Mint (G2 final): trial in Physics Lab Zones 16 and 19

> **Approved 2026-12-14** for World 01: the palette, terrain, background, brick margin walls, production components, the minimal HUD and the outline buttons. Render performance of the margins is tracked as W01-014 for R3.

G2 Sunset Mint Vivid was chosen as the planned art direction for World 01. This folder holds the final polish, the production component kit and a trial build on the OPPO.
It changes only visuals and UI. The REF camera, P-S2 physics, Nib's size, colliders and hurtboxes, object sizes, trap behaviour and gameplay scale are unchanged.

## Images

| File | What |
|---|---|
| `oppo_z19_start.png` | OPPO CPH1933, 1600×720, Zone 19 just entered (raw `screencap`, uncropped) |
| `oppo_z19_collapsed.png` | Same, after the floor collapsed: Nib stopped at the edge of the real 96 pt hole |
| `oppo_z16_multi_level.png` | Zone 16: walls, ceiling, the 432 shelf with the door, the 576 floor, spring and spikes |
| `pencil_g2_final_showcase.png` | Pencil board 49: G2 final in the G1–G3 showcase room |
| `pencil_g2_final_zone16.png` | Pencil board 49: G2 final in the Zone 16 layout (compare with the OPPO capture) |
| `pencil_board49_kit_overview.png` | Board 49: both rooms and the 13 production components (0.4 scale) |

## Final polish compared with G2

- **Hills:** saturation −13 %. Far `#F9BFAC`, mid `#F9AAA5`, near `#F295A7`. They are stepped pixel ridges tied to the floor height.
- **Pixel detail on the ground body:** 30 % less, ≈ 47 % of grid cells instead of 67 %.
- **Kept from G2:** the mint surface `#C8FFEA` and the teal body `#1FB39C`.
- **Door:** it now uses the official asset colours, frame `#2B2233` and panel `#FFF4D6` (`#FFC83D` when open). G2 had a mint panel. Spikes and the spring are the official `#2B2233` PNGs.
- **Screen sides:** the two large pink areas are now decorative walls. They are light teal `#8FD3C4` with brick seams `#80C7B7`, run the full height and have no mint top.
  - They are lighter and textured, so they never read as ground.
  - The real walls in Zone 16 are terrain teal, so the two are clearly different.
- **HUD:** only Pause (left), the 5 stage pips (centre) and Restart (right). They are 44 pt outline boxes inside the 1280×720 play area.
  - Removed: the skull icon, the death count and the LEVEL 001 label. There is no timer and no score.
  - Deaths are still counted inside the game (the stage and the lab counter, for QA and difficulty). The save schema is unchanged.
  - The lab shows the pips as "stage 2 of 5, 1 done" so that all three pip states are visible. A lab zone is a single stage.
- **Touch controls:** flat outline rectangles with no fill, shadow, gradient, bevel or focus ring.
  - Left and Right are 180×74 with a mint outline. Jump is 160×74 with a yellow outline.
  - They sit inside the play area, below the 580 control line.

## Production components (Pencil `SM/*` → Godot)

| Component | Pencil | Godot |
|---|---|---|
| Ground | SM/Ground | `RectTerrain` (`SunsetMint.draw_body` / `draw_top`) |
| Wall | SM/Wall | `RectTerrain`: a solid without a visible top |
| Ceiling | SM/Ceiling | `RectTerrain` (`draw_bottom_edge`) |
| Platform | SM/Platform | `RectTerrain`: shelf with a top and a bottom edge |
| Collapsing floor | SM/Collapsing floor | `BlockVisual` → `SunsetMint.draw_block`, pixel-identical to Ground |
| Moving platform | SM/Moving platform | `BlockVisual` with stone → `SunsetMint.draw_mover` |
| Spikes / Spring / Door | SM/Spikes, SM/Spring, SM/Door | the official sprites, unchanged |
| Background | SM/Background | `BackgroundHills` → `SunsetMint.draw_background` |
| Margin wall | SM/Margin wall | `ViewMask` → `SunsetMint.draw_margins` |
| HUD | SM/HUD | `Hud.set_sunset`, `StagePips.set_sunset` |
| Touch controls | SM/Touch controls | `TouchControls.set_sunset` |

**How hidden traps stay hidden.**
- The pixel dots and the surface notches sit on grids fixed to the world, and every piece is clipped to its own rect. A collapse segment is therefore pixel-identical to the floor next to it.
- There are no side lines, so no seam marks where a trap begins.

**How the style is switched.** `Game.art_style` selects the look. The lab sets `&"sunset_mint"` only for Zones 16 and 19 with the REF camera. Every production stage keeps Bright Hills.

## Tests

`tests/suites/test_26_sunset_mint.gd` runs 8 tests with 106 checks.
- **Style scope:** the style applies only to Zones 16 and 19, and production stages keep Bright Hills.
- **Gameplay unchanged:** solids, traps, hazards, props, spawn and the player are identical in both styles.
- **Seamless traps:** the collapse segments join the floor with no seam (dots and notches checked).
- **Top surface:** the mint surface follows the collision top exactly.
- **HUD:** it is minimal and inside the play area. Deaths are still counted.
- **Buttons:** they have the design sizes, sit below the control line, and multi-touch still works.
- **Decor only:** the margins and background have no collision and never cover the play area.
- **Palette:** colours match board 49 and the official door PNG.

Headless Godot has no renderer, so this visual regression compares the exact rects and colours the art code produces, not screenshots. The screenshots above come from the device.

Related suites 01, 03, 07, 08, 17, 20, 22, 23, 24 and 25 pass. No full regression and no real-time or soak run was done.
