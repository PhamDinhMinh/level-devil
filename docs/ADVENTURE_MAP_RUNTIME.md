# Adventure Map runtime (Phase 3)

How the Adventure Map is built from data, how the camera and input work, and which design rules it enforces.

Design source: Pencil boards 11–21 (10 world maps plus components); see [WORLD_MAP_DESIGN.md](WORLD_MAP_DESIGN.md).

Code:

- [scenes/map/adventure_map.gd](../scenes/map/adventure_map.gd): screen, camera, input, HUD, Level Card placement
- [scenes/map/map_node.gd](../scenes/map/map_node.gd): one level node, drawn in code
- [scenes/map/map_markers.gd](../scenes/map/map_markers.gd): start flag, chests, gate
- [scenes/map/node_state.gd](../scenes/map/node_state.gd): node state from the save
- [scenes/map/level_card.gd](../scenes/map/level_card.gd)
- [core/map/map_data.gd](../core/map/map_data.gd): JSON parsing, path sampling, cover-crop and overscroll maths

## Data

| Data | File | Source |
|---|---|---|
| Node positions, node type, path | `data/adventure_map_nodes.json` (schema `adventure_map_nodes/v1`) | Pencil export; identical to `design/data/adventure_map_nodes.json` |
| Start flag, chests, gate, path colours | `data/map_markers.json` (schema `map_markers/v1`) | read from boards 11–20 |
| World name, level range, art, released flag | `data/worlds/wNN.tres` (`WorldDef`) | `tools/build_data.gd` |
| Map art | `art/maps/wNN_*_bg.jpg` | AI placeholder art (see [Assets](#assets)) |
| Overview thumbnails | `art/maps/thumbs/wNN_thumb.jpg`, 320 × 144 | `tools/build_thumbs.gd` |

- The map canvas is 1688 × 780 pt, twice the 844 × 390 design viewport.
- There are 10 worlds × 20 nodes = levels 1–200, each id exactly once. Level 20 of each world is the boss.
- The JSON is parsed once, on first use, and cached on the `WorldRegistry` instance (`map_data()`), never in a static.
- Nothing about a world is hard-coded in the map script. A new world needs only a new `WorldDef` and new JSON entries.

## Scene structure

```
AdventureMap (Screen, full rect)
├─ Map (Node2D, position = -cam)       map space
│  ├─ Art (Sprite2D, cover-cropped like Pencil "fill")
│  ├─ PathShadow / PathBorder / PathSurface (Line2D 24 / 22 / 14 pt, per-world colours)
│  ├─ Markers (start flag, 3 chests, gate)
│  ├─ Node_001 … Node_020 (MapNode)
│  └─ PlayerMarker (Nib in a bubble above the current level)
├─ HudLayer (CanvasLayer 10)           screen space, never moved by the camera
│  └─ Hud: vignette, Home, title chip, Settings, Prev / Next, WORLDS, recenter, PLAY nnn, Level Card, lock notice
└─ modal layer (CanvasLayer 20, from Screen)
```

The camera is manual: the `Map` node is offset by `-cam`, and `cam` is the top-left corner of the view in map space. There is no Camera2D, so the HUD and modals are never transformed and input coordinates stay simple.

## Node states

From `NodeState.of(level, is_boss)`, which reads the save and `WorldRegistry` only. The first matching row wins:

| Condition | State | Look (board 21) |
|---|---|---|
| level in no world | `unavailable` | #24203A, 75 % opacity |
| progress has not unlocked it | `locked` / `boss_locked` | #6B6488, lock, small number |
| unlocked, but its world is unreleased or the level has no content | `coming_soon` | #3A3555, hourglass, no pips |
| completed | `completed` | gold, green check badge |
| current level, stages started | `in_progress` | cream, gold arc = stages / 5 |
| current level | `current` | gold, pulsing white ring |
| boss, playable | `boss` | red 60 pt, gold ring, horns |
| otherwise | `unlocked` | cream |

- **Selected** is a UI overlay on top of these states (blue fill, light ring), never a stored state.
- **Pips** (5 × 7 × 5 pt in a dark pill) show stage progress.
- **Playable.** Only Level 001 is playable today. Level 002 shows Coming Soon after Level 001 is completed.
- **Unlock rule.** Level n+1 unlocks when level n is completed. A world unlocks when the previous world's boss level is completed.
- **Unreleased worlds** (W02–W10) render their nodes as locked or Coming Soon. They show a banner in the bottom HUD band ("Complete World 0N to unlock" / "Coming soon"), and the map stays browsable as a preview.

## Camera

- **Limits.** The camera can travel over the map canvas plus an overscroll of `min(64 pt, art bleed)` per axis. The art is cover-cropped, so 1584 × 672 images have about 75 pt of horizontal bleed and 1376 × 768 images about 81 pt of vertical bleed. Overscrolling never reveals empty background (test `test_overscroll_never_reveals_empty_background`).
- **Clear area.** This is the safe area minus the HUD bands (64 pt top, 56 pt bottom) and the arrow gutters (56 pt each side). Focus puts a node at its centre (`cam_for()`).
- **Auto-focus** on open, in order of priority:
  1. the level after `just_completed`, if it is unlocked;
  2. `focus_level`;
  3. the current level;
  4. the world's first level.
- **Recenter.** The flag button next to WORLDS eases back to the current level. PLAY nnn plays the current level, or focuses its card when it has no gameplay.
- **Easing.** Exponential, inside `_process`, with no tween. It is instant with Reduced Motion or with Map Animation off.

## Input

| Input | Effect |
|---|---|
| One-finger drag / mouse drag | Pans after a 10 pt slop. On release, flings with exponential friction, capped at 3000 pt/s. Uses process time, not wall-clock time. |
| Second finger | Ignored (no pinch zoom). |
| Mouse wheel | Pans 60 pt vertically; with Shift, horizontally. Horizontal wheel pans horizontally. |
| Tap | Hit test by distance to node centres (badge + 4 pt). The minimum gap between hit areas is ≥ 0 on all 10 maps (`test_no_overlapping_hit_areas`), so taps are never ambiguous. |
| Left / right (keys, D-pad, move actions) | Walks the nodes that open a card. Accept plays. |
| Back | Closes the card, then goes to World Overview. |

Desktop mouse arrives as touch (`emulate_touch_from_mouse`). Mouse buttons emulated from touch are ignored, so nothing is handled twice.

Tap results:

- **Node that opens a card:** a pop animation, then the Level Card opens.
- **Locked or unavailable node:** the node shakes and a toast explains why.
- **Chest or gate:** a toast only.
- **Empty map:** closes the card.

## HUD and safe area

- The layout follows the board 21 "Map HUD" component. Every element sits inside `Screen.safe_rect()`: design insets of 44 / 12 / 44 / 16 pt, widened by the device cutout on mobile.
- **Prev / Next arrows** are hidden:
  - when there is no adjacent world (W01 has no Prev, W10 no Next);
  - whenever, at the current camera position, the arrow would overlap any node, the gate or the boss, because it would steal their taps. This covers W03, W05 and W10 Next (`test_next_arrow_never_covers_gate_or_boss`).
- **Tested:** every node of every world can be brought fully inside the safe area, clear of the HUD bands, at 4:3, 16:10, 16:9, 19.5:9, 21:9 and 22:9 (`test_every_node_reachable_in_safe_area_all_aspects`), including the first and last node of each map.
- **W05 boss:** stays inside the right inset at maximum scroll.
- **Locked notice** (W09 and any locked world): a compact banner in the bottom HUD band, never over the node area.

## Level Card

- **Size and style:** 240 pt wide, #251F45, radius 16, 3 pt blue stroke.
- **Contents** (real data only):
  - world number and level number;
  - 5 stage bars;
  - status line;
  - deaths and best time (hidden for Coming Soon);
  - action: PLAY / CONTINUE · STAGE n / REPLAY, or a disabled COMING SOON.
- **No** stars, coins or rewards.
- **Placement:** the first position that fits, trying right, then left, then above, then below the node. Each candidate slides inside the safe area, and none may overlap the node or any HUD element. When nothing fits, the camera eases (no jump) until the node sits in the clear area, where a side position always fits.
- **Tested:** every card-opening node of W01 and W08 at four aspect ratios (`test_level_card_placement_never_covers_node_or_hud`).
- **Compact card** (board 43, Phase 4.1): used when the viewport is under 400 pt tall, which means every landscape phone (the base viewport is 844 × 390 with aspect "expand"). It is one 272 × 64 row:
  - a level badge (gold on a chest level not yet completed);
  - one status line: `0/5 · new`, `2/5 · resume S3`, `5/5 · best 1:55.0`, `chest · n/5` or `coming soon`;
  - 16 × 6 pips with 3 pt gaps;
  - a flat 48 × 48 gold action tile (play / replay icon, or a disabled hourglass).
  
  There is no close button: tapping the map outside closes it. It goes 12 pt above the node, else 12 pt below, with the side spots as fallbacks. Neighbour nodes, the Nib marker and chests are soft obstacles. Taller screens (tablets) keep the full card. Tested in `test_compact_level_card_on_short_screens`.

## Chests, gate, boss

These have visual states only (board 21 components). Map props keep a soft drop shadow, which is allowed for map art.

- **Chest:**
  - `locked` until its level is completed, then `claimable` (gold with a red "!" badge);
  - `opened` only if the save lists it in `chests`.
  - **Chest rewards are not released.** A tap shows "Chests open in a future update", and nothing is written to the save. Rewards and economy are out of scope until a reward design exists.
- **Gate** to the next world:
  - `locked` until the boss is beaten;
  - then `open` (arrow, leads to the next world's map) or `coming_soon` (unreleased world);
  - not drawn after W10.
- **Boss node:** visual only. There is no boss gameplay in Phase 3.

## Progression

- Level Complete → MAP calls `Nav.exit_gameplay(level, completed=true)`.
- The map focuses the newly unlocked level, pops it and shows the toast "Level 002 unlocked!".
- After a world's boss level, the map shows **World Complete** instead (`ui/overlays/world_complete.gd`):
  - world deaths and levels cleared;
  - the next world's status (unlocked, or coming in a future update);
  - Continue opens the next map when the gate is open.
- Real play cannot reach World Complete in Phase 3, because the W01 boss has no content. It is exercised with a save fixture in `test_world_complete_screen_fixture`. The game never marks W01 complete by itself.

## Animation budget

| Animation | How | Reduced Motion / Map Animation OFF |
|---|---|---|
| Current-node ring pulse | `sin()` in `MapNode._process`, redraw only for that node | static ring |
| Nib idle | frame swap every 0.5 s in `_process` | frozen |
| Selection pop / locked shake | one-shot tween, killed before reuse | none |
| Camera focus / recenter | exponential ease in `_process` | instant |
| Fling | velocity decay in `_process` | no fling |
| Unlock | pop + toast | toast only |
| World transition | Nav fade 0.14 s + 0.16 s | instant |

`test_animations_respect_reduced_motion_and_clean_up` checks that no tween keeps running after a selection. `test_map_open_close_cycles_do_not_leak` builds 20 maps and checks the object count stays flat.

## Assets

- **Art:** the 10 map images are the existing AI-generated placeholders (`design/assets/maps`), copied to `art/maps/` as JPEG. They are **not final art**: licence status is "AI placeholder, internal prototype only", and they must be replaced before any store release (Phase 4 art plan, in PHASE_3_IMPLEMENTATION_REPORT.md).
- **Memory:** only one map image is loaded at a time, at native size (1584 × 672 or 1376 × 768). There is no upscaled copy; the GPU scales it to cover, by up to 1.23×.
- **Thumbnails:** 320 × 144, loaded lazily for visible cards ± 1 in the World Overview. Requests are released when the screen closes.
