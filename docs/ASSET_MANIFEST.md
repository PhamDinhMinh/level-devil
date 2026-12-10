# Asset Manifest

Status legend: **Design** = exists in the Pencil file or repo as design source · **Needed** = must be produced for Phase 2 · **Placeholder** = usable for prototyping only.

## In repository

| Path | Contents | Status |
|---|---|---|
| `design/level-devil.pen` | 36 boards (00–35), 76 reusable components, 124 variables | Design |
| `design/data/adventure_map_nodes.json` | 10 worlds × 20 nodes (200 levels): paths, positions, node types | Design (Phase 2 imports it) |
| `design/assets/maps/w01_green_kingdom_bg.png` | 1584 × 672, ~1.0 MB | Placeholder art (AI-assisted) |
| `design/assets/maps/w02_mystic_forest_bg.png` | 1376 × 768 | Placeholder art |
| `design/assets/maps/w03_lost_desert_bg.png` | 1376 × 768 | Placeholder art |
| `design/assets/maps/w04_frozen_kingdom_bg.png` | 1376 × 768 | Placeholder art |
| `design/assets/maps/w05_pirate_islands_bg.png` | 1584 × 672 | Placeholder art |
| `design/assets/maps/w06_volcano_land_bg.png` | 1584 × 672 | Placeholder art |
| `design/assets/maps/w07_sky_kingdom_bg.png` | 1376 × 768 | Placeholder art |
| `design/assets/maps/w08_mechanical_city_bg.png` | 1584 × 672 | Placeholder art |
| `design/assets/maps/w09_nightmare_realm_bg.png` | 1376 × 768 | Placeholder art |
| `design/assets/maps/w10_devil_kingdom_bg.png` | 1584 × 672 | Placeholder art |
| `design/screenshots/*.png` | QA screenshots exported from the Pencil file | Reference |

**Map art note:** the source images are smaller than the 1688 × 780 map canvas and use a different aspect ratio. They are scaled and cropped with `fill` in the design. Production maps must be painted or upscaled to **1688 × 780** (phone) and **3376 × 1560** (@2x tablet), with the path and node positions re-checked against the JSON. They also need a licence and provenance review before release.

## Produced in Phase 2

| Path | Contents | Source / licence |
|---|---|---|
| `art/sprites/player_sheet.png` | 156 × 16, 13 cells of 12 × 16 (idle1 idle2 run1 run2 jump fall land flash spawn1 spawn2 victory door surprise), feet at (6, 14) | Exported 1:1 from the Pencil `Player/*` components and downsampled 3:1 by `tools/export_sprites.py` (verified uniform 3 × 3 blocks). Original |
| `art/sprites/props/*.png` | door, door_open, spike, spring, spring_compressed, platform, one_way, tile, platform_cracked, checkpoint_off, checkpoint_on | Same pipeline from `GP/*` components. Original |
| `art/icon/*.png` | Official app icon 1B (since 2026-12-10; replaced the placeholder `art/icon.svg`): App Store 1024, Google Play 512, Godot 256, Android 192 and adaptive layers 432 | Built from the Nib sprite by `tools/build_icons.gd -- official`. Original |
| `art/fonts/` | Pixelify Sans, Silkscreen (Regular/Bold), Noto Sans + OFL texts | SIL Open Font License 1.1 |
| `audio/sfx/*.wav` | jump, land, death, respawn, door, trap, spring, ui_tap, creak | Synthesised by `tools/gen_audio.py`, CC0 (see `audio/LICENSE.md`). Nothing taken from other games |
| `audio/music/prototype_loop.wav` | 8.7 s loop | Same, CC0 |
| Terrain, HUD, icons | Drawn at runtime (`RectTerrain`, `BlockVisual`, `PixelIcon`, `TouchControls`) from the design tokens | Code |

Map backgrounds remain unused in Phase 2 (the map is Phase 3).

## Originally listed as needed for Phase 2 (exported from the Pencil components)

| Asset | Spec | Source in design |
|---|---|---|
| `art/sprites/player_sheet.png` | 13 frames, 12 × 16 art-px cells, 1 art px = 1 texel | `Player/*` components, board 05 |
| `art/tiles/terrain.png` | 8 × 8 art-px tiles: ground, top edge, wall, ceiling | `GP/Tile`, board 06 |
| `art/sprites/props/*.png` | door, door_open, door_locked, portal, spike, spring (2), key, switch (2), checkpoint (2), platform, one_way, platform_cracked, conveyor, pressure_plate, locked_gate, ladder, block | `GP/*` components |
| `art/ui/map/*.png` | Level node badges (10 states), player marker, start flag, chests (3), gates (3) | `Node/*`, `Map/*` |
| `art/ui/hud/*.png` or theme | Move / Jump buttons, pips (3), death counter, level label | `HUD/*` |
| `ui/theme/tokens.tres` | Colours, sizes, fonts from the 124 variables | Board 02 |
| Fonts | Pixelify Sans, Silkscreen, Noto Sans (+ JP/KR/SC/TC/Arabic/Devanagari/Thai/Cyrillic) | OFL. Verify glyph coverage |
| Icons | Lucide icon set (as used in the design), or redrawn pixel icons | Board 02 / UI boards |
| Audio | Music per world (direction on boards 11–20), SFX: jump, land, death, respawn, door, trap pop, creak, spring, UI tap | Not produced in Phase 1 |
| Particles | Death pixel burst (runtime, from sprite pixels), map ambient FX loops per world | Boards 04, 11–20 notes |

## Naming

`snake_case`, world art prefixed `wNN_`, states as suffixes (`door_open`, `node_locked`), and no game name in file names or art.
