# Brand identity: app icon proposals (Phase 3)

**Status: waiting for approval.** No concept has been chosen, and the project's official icon is unchanged. "Level Devil 2" is a working title only.

- **Pencil:** board **29 — Brand Identity (App Icon Concepts)** in `design/level-devil.pen`.
- **Export of the board:** `docs/screenshots/phase-3/brand_identity_board.png`.
- **Per-concept previews:** `docs/screenshots/phase-3/icon_concept_cN_512.png`.

## Rules followed

- Built from the real Nib sprite (`art/sprites/player_sheet.png`, 12 × 16 cells): black pixel character, red scarf, cream eyes, horns. The sprite pixels are copied, not redrawn.
- Minimal pixel art on a 64 × 64 master, high contrast, flat colour.
- No text, no shadow, no bevel, no 3D.
- Not based on the original Level Devil icon. No red devil face on black, and no copied layout.
- Palettes tried: yellow, orange-yellow, purple and red.

## The five concepts

| # | Concept | Background | Idea | Notes |
|---|---|---|---|---|
| 1 | Jump over spikes | yellow #FFC83D | Nib mid-jump (`jump` frame ×2) over three spikes, with a short arc behind | Clearest "platformer with traps" read. Spikes and ground use the gameplay terrain colours. |
| 2 | Face close-up | orange-yellow #FF9F1C | Head and scarf at ×6 fill the icon | Strongest at 48 px. The horns read as the brand mark. Says least about the gameplay. |
| 3 | Falling off a platform | purple #6E4BD8 | Nib (`fall` ×2) tumbling off a crumbling ledge | Sells "the level betrays you". The ledge touches the left edge, so a circle mask trims it. |
| 4 | Running to the exit | yellow #FFD447 | Nib (`run1` ×2) sprinting to the glowing door | Shows the goal of every level. The door glow is the game's only gold accent. |
| 5 | Mascot + surprise trap | red #E23B3B + cream disc | Surprised Nib with a "!" shape as a spike shoots out of the floor | A cream spotlight keeps the black body and red scarf readable on red. Busiest at 48 px. |

## Size and mask test

Each concept is exported at 48, 64, 128, 512 and 1024 px. The board shows:

- the 1024 version at 256;
- 128 / 64 / 48 inside a 22 % rounded square;
- 64 px inside a circle and a squircle launcher mask.

Observations:

- Concepts 2 and 1 stay readable at 48 px. In concepts 4 and 5 the character becomes about 12 px tall at 48 px.
- Concept 3 loses the ledge corner under a circle mask.

## Export pipeline (ready, not applied)

`tools/build_icons.gd`. Run it with:

```
godot --headless --path . -s res://tools/build_icons.gd
```

| Output | Path | Use |
|---|---|---|
| Master 64 × 64 | `art/brand/concepts/cN_master.png` (committed; excluded from the APK) | source of truth |
| Previews 48 / 64 / 128 / 512 / 1024 | `design/assets/brand/cN_S.png` (committed) | Pencil board, size test |
| Google Play 512 × 512 | `build/brand/cN/play_512.png` (not committed) | store listing |
| App Store 1024 × 1024 | `build/brand/cN/ios_1024.png` (not committed) | iOS later |
| Android adaptive foreground 432 × 432 | `build/brand/cN/adaptive_fg_432.png` | 108 dp at xxxhdpi; the art (256 px) sits inside the 66 dp safe zone (264 px) |
| Android adaptive background 432 × 432 | `build/brand/cN/adaptive_bg_432.png` | solid background colour |
| Godot icon 256 | `build/brand/cN/godot_icon_256.png` | `application/config/icon` |

- Upscales are integer nearest-neighbour only, so the pixels stay crisp.
- 48 px is a filtered downscale, which is how launchers shrink icons anyway.

Applying the chosen concept is a small follow-up after approval:

1. Copy its outputs.
2. Set `application/config/icon`.
3. Set the Android preset's `launcher_icons/*` entries.

## Pending

- Approval of one concept, or of changes to one.
- After approval: a final polish pass (concept 3's ledge for circle masks; concepts 4 and 5 at 48 px), then the pipeline above.
