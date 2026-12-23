# Level Production Guide (Phase 4.0; QA cadence from the Phase 4.1 closeout; physics and difficulty rules from Phase 4.1.1 R1.3)

This is the pipeline for producing a level, from idea to a validated, bot-verified level. It is for designers and developers adding levels 002+.

The tools copy and check; they never invent stages. **No procedural mass generation**: every stage is designed by hand against a teaching goal.

> **From Level 006 on, the design source is the reference stage, not a free concept.** The rules are in [GAMEPLAY_DESIGN_RULES.md](GAMEPLAY_DESIGN_RULES.md) (Reference-first, Additive Difficulty Upgrade, plus Visual Trap Consistency, mandatory for Level 006–200). Each batch of 5 levels passes the Research, Design, Gameplay Review and Closeout gates ([templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md)).

```
Reference research + trap mapping (RETAINED / ADDED)  →  Pencil board  →  new_level skeleton
   →  build stages in Godot  →  fill StageDef design data + bot solution
   →  validate_levels (static)  →  gameplay bot (dynamic)  →  device check  →  commit
```

## 0. Ground rules (R1.3, 2026-12-14; strategy rules 2026-12-15)

- **Reference-first, Additive Difficulty Upgrade (2026-12-15, mandatory):**
  - Our Level N / Stage k keeps **all** the trap logic, trigger conditions, order and challenges of reference Level N / Stage k, then adds traps and difficulty.
  - Never remove, reduce, simplify, slow down or reorder a reference trap, and never replace one with an easier mechanic.
  - An unresearched mechanic is UNKNOWN, never guessed.
  - Any exception needs the user's approval first.
  - See [GAMEPLAY_DESIGN_RULES.md](GAMEPLAY_DESIGN_RULES.md) §1.
- **Own expression:** our own layout, art, sound and code. Never copy reference layouts, coordinates or assets.
- **Visual Trap Consistency (2026-12-15, mandatory):**
  - A disguised trap is identical to normal terrain until it fires, and resets exactly.
  - Spike rows use one size, flush to their surface.
  - Suite 27 checks every produced stage automatically ([GAMEPLAY_DESIGN_RULES.md](GAMEPLAY_DESIGN_RULES.md) §3).
- **Physics:** every new or redesigned stage sets `Stage.baseline_physics = true` and is designed for P-S2 ([PHYSICS_TUNING.md](PHYSICS_TUNING.md)). Never re-tune physics for one stage or one trap. Old, non-normalised layouts stay on legacy physics until they are redesigned.
- **Grid:** design in the **48 pt gameplay module** (2 × 2 internal tiles of 24 pt). Trap holes ≥ 48 pt. With P-S2: pits of 48 / 96 / 120 pt give 23 / 11 / 5 f jump windows and 144 pt is impossible; steps of 24 and 48 pt are climbable, 72 pt is not; a running jump covers ≈ 105 pt.
- **Difficulty:** at least the reference level ([DIFFICULTY_SYSTEM.md](DIFFICULTY_SYSTEM.md) Principles). Physics like the original, gameplay harder: more trap layers, surprises and combinations. No safe path that neutralises a trap. Chases are not slower than the player by default. Not every stage needs a warning; surprise deaths are allowed.
- **Hints:** no arrow swap, no memory marks, no `keep_revealed`, no pre-shown secret traps, no guide lines, no rule badge or rule lines (never, not even after a death; engine defaults, `GameplayPolicy` and `control_rule`). Keep only the effects that show what the character and the objects really do.
- **Never** difficulty from collision bugs, imprecise input, randomness or softlocks. What looks like a hole must drop Nib; what looks like floor must hold him; a visual must never move without its collision (or the other way) unless the stage is built on that deception and the board says so.
- **Camera (R2.0 proposal, pending the user's Camera Gate):** fixed room per stage like the reference: a 1296 × 720 pt room (27 × 15 modules) shown through `Stage.view_rect = Rect2(8, 0, 1280, 720)`. No follow or zoom. Lowest standable floor ≤ 576 (`Stage.CONTROL_LINE`); pits may run to 720; keep the top corners (y < 96) free for the HUD. The touch buttons stay under the 580 line. See [WORLD_01_CAMERA_REFERENCE_REPORT.md](WORLD_01_CAMERA_REFERENCE_REPORT.md) §9.

## 1. Reference mapping (replaces the old free "Concept" step)

The steps below apply from Level 006. The old step had designers pick a teaching goal and traps themselves; that step is void.

1. Take the batch's Research Gate inventory:
   - every trap of reference Level N / Stage k, with an R-ID;
   - its trigger, behaviour, timing and order;
   - the UNKNOWN items.
2. Fill in the [stage trap mapping](templates/STAGE_TRAP_MAPPING_TEMPLATE.md):
   - every R-ID is RETAINED, built with an existing component from [TRAP_CATALOG.md](TRAP_CATALOG.md) wherever possible;
   - then add ADDED traps that add real challenge.
3. Write the challenge order (reference order kept, additions inserted), the intended solution, the skip check and why the stage is harder.
4. Use our own layout on the 48 pt module ([REFERENCE_GAMEPLAY_RESEARCH.md](REFERENCE_GAMEPLAY_RESEARCH.md) §6): never the reference's room shapes or coordinates.
5. Pass the Design Gate checklist before any Godot work.

## 2. Pencil board

Draw the stage in the REF frame (1296 × 720 room, 48 pt module, the official Nib components) as on board 50 in `design/level-devil.pen`. Show the BEFORE, TRIGGERED and AFTER states and a DEV overlay with the R- and A-IDs. The old 35 × 16 tile Stage Template board (840 × 384 pt) is outdated. Disguised pieces are drawn exactly like the terrain around them. Pencil has no autosave: ask the user to press Cmd+S before committing the `.pen` file. Keep the Phase 3 brand: flat colours, no shadow, bevel or 3D.

## 3. Skeleton

```
godot --headless --path . res://tools/levels/new_level.tscn -- --level=2 \
      --templates=t_corridor,t_gauntlet,t_two_tier,t_corridor,t_gauntlet
```

This writes `scenes/stages/l002/s01..s05.tscn`, copied from `scenes/stages/_templates/` with ids rewritten to `l002_sNN`, and `data/levels/l002.tres` (schema v2).

- It refuses to overwrite without `--force`.
- Templates: `t_corridor` (proximity drop before the goal), `t_gauntlet` (static spikes plus a jump-reactive slide), `t_two_tier` (disappearing platform up to a ledge).
- The skeleton **fails validation on purpose**: `DESIGN_NO_GOAL`, `DESIGN_DIFFICULTY`, `BOT_NO_SOLUTION`, and `DUPLICATE_LAYOUT` where a template is reused. That stops it shipping before it is designed.

> A `data/levels/lNNN.tres` whose scenes exist is **playable** in the game. Create skeletons on a working branch only.

## 4. Build the stages

- Edit the copied scenes: change `Terrain.solids`, add traps from the catalogue, move the spawn and the `Exit`.
- Every trap needs a `trap_id` prefixed with the stage id, for example `l002_s03_slide`.
- Chains: use `fire_with` / `armed_by` with relative paths such as `../OtherTrap`. Delays: `trigger_delay`.
- Verb-reactive traps: `zone_require = JUMP | AIRBORNE | GROUNDED`. For return triggers, set `zone_dir = -1` on a zone the player has already passed.
- Keep `StageDef.spawn` equal to `Stage.spawn_point`.
- Set `baseline_physics = true` on the Stage root (P-S2).
- A floor that drops uses `collapsing_floor`, `collapse_wave` or `nervous_floor` with `drop = true`: their support goes on the frame the drop starts. A carrier that should take Nib with it is a `moving_block` (it carries by design).
- Flip lines (`control_rule` `flip_velocity`) hold the reversed speed for `flip_lock_frames` (8) whatever the player holds; leave it unless the board says otherwise.

## 5. Design data

From Level 006 the stage spec `tools/levels/batch0N/lNNN.py` is the only source (Phase 4.2.1, §11): the generator writes the `.tres` below and the scenes; never edit them by hand. For every stage, set:
- `difficulty` (D1–D7);
- `teaching_goal`;
- `mechanic`;
- `tags` (from [LEVEL_SCHEMA.md](LEVEL_SCHEMA.md) §Tags);
- `par_time_s`;
- `expected_deaths`;
- `naive_dies`;
- **`solution`**: the bot script for the intended route ([GAMEPLAY_VALIDATION_GUIDE.md](GAMEPLAY_VALIDATION_GUIDE.md)).

Also set the level-level `teaching_goal` and `tags`.

## 6. Validate (static)

```
godot --headless --path . res://tools/levels/validate_levels.tscn -- --json=user://level_validation.json
```

The exit code is 1 on any error (`--strict` also fails on warnings). Each line shows severity, code, level, stage and message. Codes are explained in [LEVEL_SCHEMA.md](LEVEL_SCHEMA.md) §Validation codes. The test suite runs the same validator over `data/levels` (`test_18_level_validation`), so CI fails on a broken level.

## 7. Gameplay bot (dynamic)

`tests/suites/test_19_gameplay_bot.gd` runs, for every stage of every level that has a `solution`:
- the intended solution must clear;
- a naive run (hold toward the exit) must die if `naive_dies`;
- death → respawn → the solution must clear again, with traps fully reset;
- restart in the middle of a trap, then the solution;
- the level runner must chain all 5 stages, save, and resume.

See [GAMEPLAY_VALIDATION_GUIDE.md](GAMEPLAY_VALIDATION_GUIDE.md) for the script language and metrics (clear time against `par_time_s`, timing windows).

## 8. Device check

Build, then `adb install -r` on the QA phone (never wipe data). Play each stage by hand and record deaths against `expected_deaths`. See [ANDROID_BUILD_GUIDE.md](ANDROID_BUILD_GUIDE.md).

Every stage is played by hand: intended route, every declared wrong move, death and respawn, Restart Stage and pause, on touch. The bot and the QaPlay replay do not replace this.

## 9. Done means

- [ ] `validate_levels` reports 0 errors, and every warning has a recorded decision
- [ ] The bot suite is green for the level
- [ ] It was played on the device; deaths are within `expected_deaths` or the range was updated (never by making it easier than the reference)
- [ ] It is on the P-S2 baseline (`baseline_physics`), trap holes ≥ 48 pt, and no hint beyond the engine defaults
- [ ] Pencil board updated (final layout plus states)
- [ ] No layout copied from the reference game
- [ ] From Level 006: the mapping table shows 100 % of the reference traps RETAINED in order, plus ADDED traps, and the Design Gate was approved
- [ ] Suite 27 (Visual Trap Consistency) passes for the level's stages
- [ ] Targeted tests for the level's traps and mechanics pass (suites 20 / 21 filtered to them)
- [ ] Any new polish item is added to the world's polish backlog ([WORLD_01_POLISH_BACKLOG.md](WORLD_01_POLISH_BACKLOG.md) for World 01)
- [ ] From Level 011 (Phase 4.2.1): `build_batch01.py --check` passes, the spec has `map`, `wrong` and `why`, the wrong routes die (suite 19), `CEILING_REACH` and the feasibility probe findings each have a decision, and the batch doc's generated sections are current (`batch_report.py --check`)

## 10. QA cadence (from Phase 4.2)

The cadence approved at the Phase 4.1 closeout. The full rules, including the runner work, are in [DEVELOPMENT_ROADMAP.md](DEVELOPMENT_ROADMAP.md#qa-strategy-from-phase-42).

| When | Run |
|---|---|
| Each level | Validator · solution bot for the level · targeted trap / mechanic tests · all 5 stages played on the phone |
| Each batch (5 levels) | Full fixed-step suite · regression for what the batch touched · quick FPS / RAM check on the phone · short batch report |
| Each world (20 levels) | Full real-time suite · 20-minute soak · 100+ death stress on the phone · performance and memory leaks · full regression |
| Engine, physics, save or lifecycle change | The deep tests for that area right away, whatever the cadence |

Do not re-run long real-time or soak tests for layout, colour or stage-data changes that cannot affect what those tests check. Report every test as PASS, FAIL, SKIP, TIMEOUT or NOT RUN, with the wall time per suite. Flag a suite that runs much longer than before.

Commands (Phase 4.2 M0 runner):

```
tools/run_tests.sh -- --level=006 --out=l006           # one level: its stages + the traps it uses + shared engine
tools/run_tests.sh -- --batch=2 --out=batch02          # levels 006-010 (use the full run for the batch gate)
tools/run_tests.sh -- --trap=pickup,moving_block        # one trap's tests and the stages that use it
tools/run_tests.sh -- --level=006 --list=1             # show what would run
tools/run_tests.sh --realtime -- --level=006           # real-time timing for one level
tools/run_tests.sh                                      # full fixed-step suite (no filter)
```

The summary prints the time per suite, `PASS · FAIL · SKIP · TIMEOUT · NOT RUN`, and `SLOW` / `LONG` warnings against the last complete, unfiltered, green run of the same mode (`tests/output/timing_<mode>.json`). A filtered run never replaces that baseline.

## 11. Mass-production workflow (Phase 4.2.1)

Approved by the owner on 2026-12-16 and in force from Batch 03 (Level 011+); report: [PHASE_4_2_1_IMPLEMENTATION_REPORT.md](PHASE_4_2_1_IMPLEMENTATION_REPORT.md). Generated-card reference: Pencil scratch frame `f83yk7` (Level 009).

**One source.** The spec `tools/levels/batch0N/lNNN.py` holds the layout, the traps, the solution and, per stage:
`map` (R/A rows: id, reference text, node names, status), `wrong` (label, bot route, traps that must fire), `why`,
`decisions`, `name`, and optional `views` (Pencil card frames / captions). `LEVEL` holds `name`, `reference`, `goal`, `tags`.
The generator checks the mapping (ids in order, statuses, node names, every trap mapped, map + a wrong route mandatory
from Level 006) and writes the scenes, the `.tres` and `qa/levels/lNNN.json` (QA data, excluded from the release export).

```
python3 tools/levels/build_batch01.py 11-15            # write scenes, .tres and qa/levels/*.json
python3 tools/levels/build_batch01.py 1-10 --check     # nothing written; exit 1 if any output differs from its spec
```

**Slopes (Batch 09, reference L37).** Beside `"solids"` a stage may have `"slopes"`: ground with a sloping top, solid like the rects.

```python
"solids": [r(0, 480, 300, 240), r(888, 300, 408, 420)],
"slopes": [ramp(300, 480, 888, 300)],                          # foot, head, left to right; solid down to 720 (a fifth value: another bottom)
"slopes": [[(192, 576), (576, 192), (720, 192), (1104, 576)]],  # or any convex polygon; several side by side make a zigzag
```

Up to 45° (steeper: the builder and `SLOPE_TOO_STEEP` refuse it). End a slope exactly where the rect beside it begins, at the same height. Nib keeps
his run speed across the screen up to 17.5°; at 45° he gets on at 0.64 of it going up and 0.71 going down (`PlayerTuning.slope_free_deg`,
`slope_up_speed`, `slope_down_speed`; measured in reference L37), evenly in between. He stands without sliding and jumps as from level ground. His box rests on its uphill corner, so on 45° his middle is 12 pt above the ground there: put a door or a start
on level ground. Mint top, dark row, dots and hidden pieces follow by themselves. A stage without the key is built, played and drawn as before.

Ground with slanted faces that moves is a `moving_block` with `polys` (in place of `block_rect`), teeth on a slanted face are `hidden_spikes` with `slant`:

```python
("trap", "Hill", {"script": "moving_block", "polys": [[(300, 480), (380, 400), (460, 480)]], "stone": False, "crush": False, "carry_x": False,
    "trigger_rect": r(180, 200, 40, 280), "steps": [{"to": v(480, 0), "speed": 300}, {"polys": [[(240, 480), (380, 340), (520, 480)]], "time": 1.0}]}),
("trap", "RoofTeeth", {"script": "hidden_spikes", "slant": [(400, 200), (480, 280)], "ceiling": True, "rides_on": Path("../Roof"), "up_at_start": True, "visual_hazard": True}),
```

Several polygons in `polys` are one body without lines between them. Coordinates are those of the room at rest; a step's `polys` are too, before its `to` is added.

**QA scopes.** `tools/qa_scope.py` picks the run from what changed since the last green full run
(`tests/output/qa_scope_state.json`): any change outside the level content (engine, generator, validator, runner,
tests, shared scripts) runs the full regression; a spec / scene / QA-data change runs only those levels.

```
python3 tools/qa_scope.py stage 11 3      # one stage while iterating (content suites only, when nothing shared changed)
python3 tools/qa_scope.py level 11        # one level
python3 tools/qa_scope.py batch           # always the full fixed regression + build_batch01 --check 1-N
python3 tools/qa_scope.py level 11 --dry  # show the decision
```

**Device replay.** `python3 tools/android/qa_app.py play 11-15 [S-T]` plays the spec solutions on the phone in the QA app
(`dev.internal.leveldevil2.qa`, separate save) with the SolutionBot, frame-synchronised (no time stretch), and writes
`tests/output/device_play_*.json`. QaPlay stays for real touch-input checks. `qa_app.py check-release APK` proves a release APK
carries no QA data. Never run it while the owner is playing.

**Pencil cards.** `python3 tools/levels/pencil_export.py 11` plays each stage headless (`tools/levels/stage_snapshot.tscn`),
reads what the game shows (so disguised pieces look like terrain: VTC by construction) and writes
`design/specs/l011.json` + `l011.pencil.js` (R2.1 cards: Player view, triggered, late, DEV overlay, notes). Run the `.js`
in Pencil (`DEST_ID` = the target frame). Never patch a generated card: change the spec or its `views`, then regenerate.
Approved boards are never overwritten; new cards go to a new frame. The owner saves (Cmd+S) before the `.pen` commit.
**Pencil files (owner, 2026-12-22):** `design/level-devil.pen` holds the cards up to Level 029, `design/level-devil-030-060.pen` those of Level 030–060 (same
components, variables and node ids; GitHub refuses a file over 100 MB). Pass the right file's uri to Pencil; details in [HANDOFF_BATCH_06.md](HANDOFF_BATCH_06.md).

**Feasibility probes (report only).** `godot --headless --path . res://tools/levels/feasibility_probe.tscn --fixed-fps 60 -- --level=11 --out=$PWD/tests/output/feas/l011.json`
pauses 2 s after each standing step and tries a run-on toward the exit: stuck (script desync or softlock), blocked
(a wall), bypass (a run-on clears while the skipped steps still held a jump / wait / aim). Each finding gets a decision
at the Design Gate. Jump windows are measured by suite 19 (timing windows); the ceiling rule is `CEILING_REACH`.

**Input-tolerance probe (report only, Phase 4.3).** `godot --headless --path . res://tools/levels/tolerance_probe.tscn --fixed-fps 60 -- --level=11 --out=$PWD/tests/output/tolerance/l011.json`
replays the solution with one action at a time 2 / 5 f late or early, or 6 / 12 / 18 f late (a reaction 100 / 200 /
300 ms slow), and for tap rhythms one press shifted ±2 / ±5 f with the rest on time. `--try=FILE --stages=N` plays
hand-written variants (a later saw cycle, another take-off spot, a stop) to see whether a late player can adapt.
A late-2 failure often only means the bot's press sits at the edge of a wide window: sweep the take-off spot with
`--try` before calling a stage strict. Never grade difficulty on these numbers alone; the owner's hands decide
(Batch 03 report: [BATCH_03_DIFFICULTY.md](BATCH_03_DIFFICULTY.md)).

**Batch doc.** One `docs/BATCH_NN.md` from [templates/BATCH_NN.md](templates/BATCH_NN.md):
`python3 tools/levels/batch_report.py 11-15 --doc docs/BATCH_03.md` fills the generated sections (overview, R/A mapping,
routes, evidence, feasibility) from the spec and `tests/output`; `--check` fails when the doc is stale. Research notes,
decisions and the handoff are hand-written; rules are linked, not repeated. The QA report is written once, at the batch end.

**A fix to an accepted level** (as 006·4, Phase 4.2.1) goes into its spec, adds the failing route to `wrong` as the
regression, and is proven both ways (the route fails on the old scene, passes on the fix) before the commit.
