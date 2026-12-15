# World 01 · Batch 01 · Visual Trap Consistency Review

Phase 4.1.1, after the user's R4 play (2026-12-15). Branch `feat/world-01-difficulty-rework`.

**Why.** The user played all 25 stages of Level 001–005 on the OPPO. They found the gameplay good, with one
problem: objects that later fall looked different from normal objects, so the trap was obvious before it fired.

**Rule applied.** Before it acts, a disguised trap piece is drawn exactly like the normal terrain it pretends
to be: same body, pixel dots, mint top, underside edge, bleed, and no seam. The fix reuses the existing
Sunset Mint terrain renderer; no new asset was added. A piece looks different only once it moves. Designed
tells stay unchanged: the 003·4 cluster wobble (0.15 s), the honest ink movers (003·3 block, 003·4 ride) and
the visible spike rows.

**Unchanged:** gameplay, layout, timing, physics, collision, hazards, difficulty and every trap parameter.
Only drawing code changed.

## 1. Audit

Every trap kind in the 25 stages was checked: falling blocks and falling spikes, collapsing floors,
collapse waves, shifting gaps, moving blocks (walls, pillars, slabs, dips), hidden and sliding spikes,
hidden platforms, embers and spike rows.

**How.** The Sunset Mint terrain is drawn only from flat rectangles. Its draw calls can therefore be recorded
and painted into an image headless, which gives the exact picture. Suite 27 (`test_27_trap_look`) paints each
stage at rest twice:
1. as the game draws it;
2. as a single terrain that includes each trap piece's rest rectangle.

The two pictures must match pixel for pixel. It also checks that every spike row stands on a surface or
hangs flush from one, with one tooth size per stage.

| Stage | Piece | Tell before the fix (pixels that differed from terrain) |
|---|---|---|
| **002·4** | `Block`, the falling roof block | A bright mint "floor" top in the middle of the dark roof underside, plus a missing underside edge (864 px). This is the case the user saw |
| **003·4** | `K1`, `K2`, the falling spike clusters | The teeth hung 12 pt below their roof stubs, leaving a visible gap. Static ceiling rows hang flush |
| **003·5** | `Wall`, the closing wall | The floor's mint line ran on under the wall's foot (576 px). A real wall merges with the floor |
| **004·3** | `Slab`, the ceiling slab | A mint walkable line showed on the ceiling where the slab sits (3 474 px) |
| **001·4** | `Pillar`, the block that sinks | The floor line showed under the block (1 170 px) |
| 002·5 | `D1`, the sinking dip | No bottom bleed (below the screen at rest). After it sank 24 pt, a strip of sky opened at the screen bottom |

The other trap pieces in the 25 stages already matched: collapse floors and waves, shifting gaps, and
sliding and hidden spikes, which all use the 15 pt tooth and sit on the surface.

## 2. Fix (Godot)

- **`BlockVisual`** (`core/stage/block_visual.gd`). `Stage._ready` links every terrain-look piece to the
  stage's `RectTerrain` (`BlockVisual.link_stage`). While a piece is at its rest place:
  - it draws its top and underside edge only where the joined terrain would draw them;
  - it uses the terrain's bleed and dot rules (`RectTerrain.bleed_rect`, `body_min_y`);
  - it paints over the terrain edges the joined mass would hide (the roof edge above the 002·4 block, the floor
    line under the 003·5 wall).

  When it leaves the rest place it is drawn as its own block: full top, own underside edge, no cover. A
  transform notification triggers one redraw when the piece leaves or returns; there is no per-frame work.
- **`FallingBlock`** (spike style). When the row hangs under a roof stub, the 12 pt above the teeth is drawn
  as a stub piece (terrain look, joined to the stub at rest, never a mint top). The row then hangs flush like
  every ceiling row, and once dropped the piece falls with the teeth. The hazard rect, fall and timing are unchanged.
- **`RectTerrain`**: `paint_sunset(ci)`, static `bleed_rect`, `body_min_y` (shared, same output).
  **`DrawRecorder`**: records draw calls for the headless picture tests.

**After activation (fairness).**
- 002·4: the block drops with its own mint top and lands as a readable step.
- 003·4: each cluster falls as a roof chunk with its teeth.
- 003·5: the wall slides as its own block.
- 004·3: the slab slams down with its top, opening the slot it came from.
- 001·4: the block sinks as its own block.

## 3. Evidence

**Headless pictures (suite 27).** All 25 stages are pixel-identical to terrain at rest. Every spike row sits
flush. A triggered piece gets its own look, and a reset rejoins it to the terrain.

**Device (OPPO CPH1933).** The debug `vis` autoplay showed every stage at rest twice: with the old drawing
(`BlockVisual.unlink_stage`, which restores the exact pre-fix path) and with the new one. The fixed stages
were shown a third time just after their trap fired.
- Raw 1600 × 720 screencaps: [research/visual-trap-review/device/](research/visual-trap-review/device/)
  (`NNN_S_before.png`, `_after.png`, `_fired.png`).
- Zoomed before/after crops and full before / after / fired strips:
  [research/visual-trap-review/compare/](research/visual-trap-review/compare/).
- Before-vs-after pixel diff on the device: only 001·4, 002·4, 003·4, 003·5 and 004·3 changed (the same
  pixel counts as the headless audit). The other 20 stages are byte-identical.

**Pencil (board 50).** The changed player views now match the game:
- 002·4: the roof block joins the roof at the start, falls as its own block and becomes the step.
- 003·4: the hanging stubs carry the 12 pt piece, and the fallen clusters carry it too.
- 003·5: the closing wall and the landing pillar are terrain look (they were ink).
- 004·3: the dropped slab is the built 192 × 24 terrain block (it was a 192 × 156 ink block).
- 001·4: the pillar joins the floor.

PNG exports are in [research/visual-trap-review/pencil/](research/visual-trap-review/pencil/). The pre-review
board is in commit `1449940`.

## 4. Regression, performance, build

| Check | Result |
|---|---|
| Full suite (`tools/run_tests.sh`) | **344 tests, 8 069 checks, 0 failed** (adds suite 27: 3 tests) |
| OPPO `r3` autoplay (debug build, every stage by its solution) | **25 / 25 cleared, 0 deaths**. Per stage: avg 57.6–59.4 FPS, p50 16.6–16.8 ms, p95 17.9–20.3 ms, 1–3 frames over 33 ms. Raw data: [perf_r3_oppo.json](research/visual-trap-review/perf_r3_oppo.json) |
| OPPO memory | PSS 184–190 MB, flat across all 25 stages ([pss_samples.txt](research/visual-trap-review/pss_samples.txt)); static memory 46.0–48.5 MB |
| Draw cost of the fix | No new texture. Two small canvas items (the 003·4 stub pieces). A few extra rects in pieces that are already drawn, cached by the canvas (redrawn only when a piece leaves or returns) |
| Release APK | Exported with `--export-release`, signed with the editor debug key (same certificate `778994c6…`), installed with `install -r`. The user's save is byte-identical to the backup taken before the session; the menu shows 5 / 200 and Continue · LV 006 |

There is no device frame-time baseline from before the fix. The R3 harness had never completed on the phone
(see below), so this pass is the first device measurement of the 25 stages. The fix changes only cached 2D
draw lists, so it is not expected to change FPS; the numbers above are the measurement.

**Found while doing the pass (new backlog item W01-018).** When the export converts text resources to
binary (Godot 4.7.2), the `PackedStringArray` fields of `StageDef` (`solution`, `tags`) come out empty. All
other fields survive. Gameplay does not read them. The release and the user's builds are unaffected, but the
on-device bot had nothing to play. For this pass the debug APK was built once with
`editor/export/convert_text_resources_to_binary=false`. That setting was not committed. The release APK is built
the normal way.

## 5. R3 status after the user's play

- The user played all 25 stages and reported the gameplay as good; the visual tells were the only finding.
  That finding is fixed here.
- The OPPO performance pass is done (§4).
- The items the R3 report left for the phone (003·4 dodge, W01-002 on touch, 004·5 drop, 005·3 rows 1–2)
  drew no complaint in that play. They stay for the user to confirm at the Gameplay Review Gate; this
  report closes none of them.
- The comparison with the reference is still the user's call (no "harder" claim is made here).

Next: the user re-checks the new APK on the OPPO (the five stages above in particular). Batch 02 stays paused.
