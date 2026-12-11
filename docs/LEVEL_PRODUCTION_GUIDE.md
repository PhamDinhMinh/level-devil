# Level Production Guide (Phase 4.0, QA cadence updated at the Phase 4.1 closeout)

This is the pipeline for producing a level, from idea to a validated, bot-verified level. It is for designers and developers adding levels 002+.

The tools copy and check; they never invent stages. **No procedural mass generation**: every stage is designed by hand against a teaching goal.

```
Concept (WORLD_xx_CONTENT_PLAN)  →  Pencil board (stage template)  →  new_level skeleton
   →  build stages in Godot  →  fill StageDef design data + bot solution
   →  validate_levels (static)  →  gameplay bot (dynamic)  →  device check  →  commit
```

## 1. Concept

1. Pick the level's **teaching goal**: one mechanic in five framings (introduce → repeat → disguise → invert → combine). See [DIFFICULTY_SYSTEM.md](DIFFICULTY_SYSTEM.md) §5-stage structure.
2. Choose traps from [TRAP_CATALOG.md](TRAP_CATALOG.md) that are allowed at the target tier (`min_tier`).
3. Write each stage as a single line: goal, trap, trigger, the wrong move, and the counterplay.
4. Check it against [REFERENCE_GAMEPLAY_RESEARCH.md](REFERENCE_GAMEPLAY_RESEARCH.md) §6 (anti-clone rules).

## 2. Pencil board

Draw the stage on a copy of the **Stage Template** board in `design/level-devil.pen`, in the Level Production section. Use the 35 × 16 tile grid (840 × 384 pt) and show the BEFORE, TRIGGERED and AFTER states. Keep the Phase 3 brand: flat colours, no shadow, bevel or 3D.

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

## 5. Design data

In `data/levels/lNNN.tres`, for every stage, set:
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

Every stage is played by hand: intended route, every declared wrong move, death and respawn, memory marks, Restart Stage and pause. The bot and the QaPlay replay do not replace this.

## 9. Done means

- [ ] `validate_levels` reports 0 errors, and every warning has a recorded decision
- [ ] The bot suite is green for the level
- [ ] It was played on the device; deaths are within `expected_deaths` or the range was updated
- [ ] Pencil board updated (final layout plus states)
- [ ] No layout copied from the reference game
- [ ] Targeted tests for the level's traps and mechanics pass (suites 20 / 21 filtered to them)
- [ ] Any new polish item is added to the world's polish backlog ([WORLD_01_POLISH_BACKLOG.md](WORLD_01_POLISH_BACKLOG.md) for World 01)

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
