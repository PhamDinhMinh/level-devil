# Design QA Report — Phase 1 (updated Phase 2.1)

Date: 2026-12-07 · File: `design/level-devil.pen` · Screenshots: `design/screenshots/` (36 board exports, JPEG at 0.5×).

## 1. Inventory (measured from the file by script)

| Item | Required | Delivered | Result |
|---|---|---|---|
| Boards (00–35, named, ordered) | 36 | 36 | ✅ |
| Board overlaps | 0 | 0 (bounding-box check on all top-level frames) | ✅ |
| Reusable components | — | 76 (UI 12, Player 13, Node 10, Map 10, GP 22, HUD 9) | ✅ |
| Variables (tokens) | Tokens as variables | 124 | ✅ |
| Game component behaviour cards | 25 | 25 (board 06) | ✅ |
| Traps with Before / Triggered / After | ≥ 30 | 32 (board 07) | ✅ |
| Player animation states | 10 | 10 (13 frames) | ✅ |
| Adventure maps | 10 distinct | 10 (unique art, paths, landmarks, snapshots) | ✅ |
| Map nodes | 200 | 200 on canvases, 200 unique levels in JSON | ✅ |
| Node states | 8 (+ boss) | 10 components | ✅ |
| Level 001 stages | 5 | 5 boards (29–33), each with preview, tech layout, 3 trap states, 4 spec cards | ✅ |
| Responsive references | 16:9, 19.5:9, 20:9, 21:9, 4:3 | 5 variants (board 34) | ✅ |
| Secondary screens | Splash, Pause, Level/World Complete, Restart/Exit/Reset confirmations, Settings dialog, Language picker, Control customization, Coming Soon, Loading transition, death/respawn | All on boards 24, 26 and 28 | ✅ |
| Docs | 13 | 13 in `docs/` | ✅ |

## 2. Checks performed

- **Visual screenshots** (TakeScreenshot) of every new screen: stage previews and tech layouts, trap states, dialogs, World Overview, responsive variants, all 10 map phone previews, and boards 00, 03, 06, 07, 08, 23, 26, 27. The user also confirmed the Main Menu ("Looks right") and editor rendering earlier.
- **Text clipping scan**: every text node in the file was checked for `partially/fully clipped`. One issue (board 06 "fake_door" label) was found and fixed. 0 remaining.
- **Map overlap script** (`qa_maps.py`, Pillow): node, chest, gate, start flag and marker boxes on all 10 maps, with 0 overlaps after fixes. Local composites were used.
- **Physics sanity** of Level 001 geometry against the player tuning (apex 78 pt, gap ≤ 5 tiles, spring apex ≈ 181 pt). All intended routes are reachable on paper. Not playtested.
- **Data**: `adventure_map_nodes.json` parsed. It has 200 nodes, chest at index 5/10/15 and boss at 20 for every world.
- **Docs vs design**: the counts, component names, setting keys, locale list, coordinates and world notes in the docs were taken from the file by script.

## 3. Fixed during QA

| Issue | Fix |
|---|---|
| Quick Settings dialog (board 28) overflowed: link clipped, sliders over labels | Widened to 620, removed the Screen Shake row (it remains in full Settings) |
| W08 phone preview: Level Card hidden behind the top HUD | Card moved into screen space beside the selected node |
| W03 / W05 / W10 previews: Next World arrow covered the gate or boss | Rule added: arrow hidden at the map edge next to the gate, or when no next world is released |
| W09 preview: locked overlay off-centre in the crop | Camera crop centred on the overlay |
| Stage boards: tech legend named the wrong colours | Legend text corrected to the token colours |
| Stage ground layers named "bta" | Renamed to "Ground" (50 layers) |
| Board 35 sprite-sheet cell size (10×13) disagreed with board 05 (12×16) | Board 35 corrected |
| Earlier milestone fixes: map overlaps (100 positions), `$app-name` literal text, trap data syntax | See commit history |

## 4. Open issues (not fixed)

| # | Issue | Impact | Proposal |
|---|---|---|---|
| 1 | W05 boss node (x 1636) sits partly inside the right safe inset at max scroll | Minor; boss slightly under the screen edge on notched phones | 64 pt camera overscroll on map edges, or move node 20 to x ≤ 1600 |
| 2 | Map background PNGs are 1376–1584 px wide (< 1688) and a different aspect ratio, scaled with `fill` | Soft on device; crop differs slightly from source | Repaint or upscale to 1688 × 780 and 3376 × 1560, then re-verify path alignment |
| 3 | Map art is AI-assisted placeholder | Licensing and provenance must be reviewed before release | Art review in Phase 4 |
| 4 | Variable-bound text does not render in Pencil | The game name is a literal "Level Devil 2" in 5 text nodes named `Game Name [config:app_name]` | Runtime reads `app_info.tres`. Rename = config change only |
| 5 | Stage 02 one-way platform is 72 pt above the floor vs a 78 pt jump apex (6 pt margin) | May feel tight | **Resolved in Phase 2:** reachable from a ~58 pt take-off window (bot sweep); fallback not needed |
| 6 | Pixel fonts' coverage for vi / tr diacritics not verified | Possible fallback glyphs | **Resolved in Phase 2:** Pixelify Sans lacks 96 Vietnamese glyphs, Silkscreen lacks 110 Vietnamese + 6 Turkish. Vietnamese uses Noto Sans for every font role (no per-glyph mixing). Test `fonts_cover_shipped_strings` |
| 7 | Settings defaults and slider ranges are proposals | — | Implemented as proposed (`autoload/settings.gd`); still to confirm with players |
| 8 | 4:3 tablet variant shows the HUD at 1.0×; the 1.25× UI scale is described, not drawn | Visual reference only | Implement via anchors and scale |
| 9 | Stray text node "22 — Main Menu" (Inter 12, not part of any board) moved aside to (−1200, 0) | None | **Deleted in Phase 2** after verifying it was a top-level unnamed text outside all boards and unreferenced (the board frame `erlzb` carries the same name) |
| 10 | Tool: Pencil does not autosave | Unsaved edits could be lost | User saves with Cmd+S before each commit |

## 5. Tool limitations observed

- Early in the session, screenshots and exports did not render nested nodes. This works now; all board exports in `design/screenshots/` are complete renders.
- Bounds of nested nodes were reported with a +50 pt per-level offset in one API path. Layout checks use `ctx.bounds` from visitors instead.
- Variable-bound text content is not rendered (see open issue 4).

## 6. Not done / out of scope

No code, builds, release, AdMob, IAP, Firebase. Levels 002–200 have map nodes and data only. Audio is not produced. Level 001 has not been playtested (no build exists).

## 7. Phase 2 follow-up

Level 001 was implemented and playtested by bot in Phase 2. Five geometry changes (S02 trigger, S04 P2, S05 spring and fake-exit trigger) are documented in [LEVEL_001_DESIGN.md](LEVEL_001_DESIGN.md). **Synced to boards 29–33 in Phase 2.1** (see §8).

## 8. Phase 2.1 sync (2026-12-09)

| Change | Boards |
|---|---|
| Stage geometry matched to the Godot scenes: S02 trigger band 264,270 192×18; S03 one-way platforms at 348 / 420, y 228 (Phase 2.1 take-off fix); S04 P2 x 216; S05 fake-exit trigger 690,240 30×48 and solid spring pad 600,270 24×18 | 29–33: preview, tech layout, state frames, cards, legend |
| "Intended route (bot trajectory)" white path added to each tech layout, traced from the Godot input-bot run | 29–33 |
| **Flat UI:** buttons lose the bottom base and bevel (stroke 0 on Btn/Primary, Secondary, Danger, Success, IconBtn); shadows removed from Panel, Knobs, Level Card, the 7 dialogs and the 10 level-node badges. Token board shows `button-flat`, `ui-no-shadow` and `shadow-map-prop` (map artwork only; chests keep their shadow) | 02, 09, 21, 27, 28 and every board that uses those components |
| Checks | No boards duplicated (36 boards). 19 clipped children remain, all intentional (settings scroll list, node glows) |

Exports: `docs/screenshots/phase-2-1/pencil/`. Rules: [FLAT_UI_GUIDELINES.md](FLAT_UI_GUIDELINES.md).

**Save state:** Pencil does not autosave (open issue 10). The Phase 2.1 edits are in the open Pencil document and must be saved with Cmd+S before `design/level-devil.pen` can be committed.
