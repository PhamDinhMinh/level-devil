# World Map Design

Boards: **08 World Themes**, **09 Adventure Map Components**, **10 World Overview**, **11–20 Adventure Map World 01–10**, **21 Level Node States**.
Data: [`design/data/adventure_map_nodes.json`](../design/data/adventure_map_nodes.json) (schema `adventure_map_nodes/v1`, 10 worlds, **200 unique levels**).

## Map structure

| Item | Value |
|---|---|
| Map canvas | 1688 × 780 pt (2 × 2 phone viewports), camera-scrolled with drag and fling |
| Viewport | 844 × 390. The camera is clamped to the map bounds |
| Path | One cubic-bezier SVG path per world (`path_svg`). Nodes are evenly spaced by arc length |
| Nodes per world | 20 (Lv 20 = boss). Chests at Lv 5, 10, 15. Start flag at the path start. Gate beyond Lv 20 |
| Node size | Badge 48 (boss 60). Component width 64 (boss 76). Placement x = nx − 32, y = ny − 24 (boss −38/−30) |

### Layers

| Layer | Content |
|---|---|
| L0 Background Art | Painted pixel map (`design/assets/maps/wNN_<name>_bg.png`) |
| L1 Ambient FX | Per-world loops (water, smoke, birds…). Disabled by Map Animation OFF, Battery Saver or Reduced Motion |
| L2 Path | Shadow 24 (#00000044, +4 y), border 22 (`wNN-path-border`), surface 14 (`wNN-path-surface`) |
| L3 Nodes & Markers | Level nodes, chests, start flag, gate, player marker, level card |
| L4 Foreground Vignette | Radial darkening at the edges |
| L5 HUD | `Map/HUD`: world title and progress, Home, Settings, Prev/Next World, Worlds, Play/Continue |

### Placement rules (verified by QA script, 0 overlaps)

- Gate: at node 20 x ± 72 (whichever side stays inside the map), y + 20.
- Chest: on the side of the path normal with the greatest distance to the other nodes and the marker (58–70 pt offset).
- Start flag: offset 40 pt away from node 1 along the start→node 1 direction.
- Player marker: above the current node (−66 pt).
- Level Card (Selected state): above the node on the map. In the phone preview it is shown in screen space beside the node.
- **HUD arrows:** Prev/Next World arrows hide when the camera rests at the map edge next to the gate, because the gate is the affordance there (W03, W05, W10 previews). Next World is also hidden when no next world is released.

## Node states (board 21)

Locked, Unlocked, Current, Selected, In Progress (pips show stage count), Completed, Coming Soon, Unavailable, Boss, Boss Locked.
Each node has 5 stage pips (green = done).

## Worlds

| # | World | Levels | Landmarks (finale at Lv 20) | Path | Snapshot shown on board |
|---|---|---|---|---|---|
| 01 | Green Kingdom | 001–020 | Hill castle, river with 3 bridges, windmill village | Dirt trail #5A3A1E / #E8C98A | Lv 1–6 done, Lv 7 current (2/5), chest L5 opened |
| 02 | Mystic Forest | 021–040 | Crystal shrine, glowing mushrooms, ruin arches | Mossy earth #2B1D3D / #CDB27A | Just unlocked, Lv 21 current |
| 03 | Lost Desert | 041–060 | Pyramid & temple court, oasis, canyon | Sand-brick #7A4A20 / #F2D49A | Lv 41–59 done, boss Lv 60 current |
| 04 | Frozen Kingdom | 061–080 | Ice palace, frozen lake, igloos | Packed snow #3A6EA5 / #F4FAFF | Lv 61–70 done, chest L70 claimable, Lv 71 current |
| 05 | Pirate Islands | 081–100 | Lighthouse, Skull Rock, ship, docks | Planks #5A3418 / #D9A35F | World complete, gate open |
| 06 | Volcano Land | 101–120 | Erupting volcano, rock arch over lava | Basalt #2A1A12 / #B9A58F | Lv 101–103 done, Lv 104 at 4/5 |
| 07 | Sky Kingdom | 121–140 | Sky temple, floating islands, waterfalls | Gold trail #8C6A1E / #FFF1C2 | Lv 121–134 done, Lv 135 current |
| 08 | Mechanical City | 141–160 | Clock tower, factories, viaduct, airships | Brass road #2A2F36 / #C7A27A | Lv 149 selected, Level Card open |
| 09 | Nightmare Realm | 161–180 | Haunted castle, graveyard, toxic swamp | Bone cobbles #1C1A2B / #A99BC2 | Locked world preview (dimmed, unlock hint) |
| 10 | Devil Kingdom | 181–200 | Demon fortress, lava moats, rib-bone bridge | Obsidian #4A0E14 / #E2B8A0 | All 200 done, gate "World 11 — Coming Soon" |

Each map board also has World Notes: mood and light, ambient FX, music direction and future trap flavour.

## World Overview (board 10)

- A horizontal snap carousel of `WorldDef` cards (176 × 236), with the current world auto-centred.
- Card states: Completed (green border and check), Current (gold border, CONTINUE), Locked (dimmed art with unlock rule), Coming Soon (generic card for `released = false`).
- **Extensible:** cards come from `WorldRegistry.all()`. After the last released world, exactly one Coming Soon card is appended. Above 12 worlds the page dots collapse to a "7 / 15" counter. Cards are virtualised (±3 instantiated).
- Total progress chip = sum of completed levels across all worlds (for example 27 / 200).

## JSON schema (`adventure_map_nodes/v1`)

```json
{
  "schema": "adventure_map_nodes/v1",
  "map_size": [1688, 780], "viewport": [844, 390], "node_diameter": 48,
  "worlds": [{
    "world": 1, "id": "w01_green_kingdom", "background": "assets/maps/w01_green_kingdom_bg.png",
    "first_level": 1, "path_svg": "M36 424 C…", "path_length": 1550, "start": [36, 424],
    "nodes": [{ "level": 1, "index": 1, "pos": [114, 418], "type": "normal" }, …]
  }]
}
```

`type` is `normal`, `chest` (Lv 5/10/15) or `boss` (Lv 20). `index` is 1-based within the world.

## Known issue

At maximum camera scroll the W05 boss node (x 1636) sits partly inside the right safe inset. Proposed fix for Phase 2: 64 pt camera overscroll on map edges, or nudge node 20 to x ≤ 1600 in the JSON. Tracked in [DESIGN_QA_REPORT.md](DESIGN_QA_REPORT.md).
