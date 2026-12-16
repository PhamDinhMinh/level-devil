# Phase 4.2.1 · Mass Production Optimization: implementation report

Branch `feat/mass-production-optimization` (not merged). The owner approved the audit
([PHASE_4_2_1_MASS_PRODUCTION_AUDIT.md](PHASE_4_2_1_MASS_PRODUCTION_AUDIT.md)), its 7 decisions and the M1–M4
order on 2026-12-16. This report closes M1–M4 and stops at the **Review Gate**. Level 011–015 are not started.

How to use the new workflow: [LEVEL_PRODUCTION_GUIDE.md §11](LEVEL_PRODUCTION_GUIDE.md#11-mass-production-workflow-phase-421).

## 1. Done conditions

| Condition | Result | Evidence |
|---|---|---|
| Level 001–010 gameplay unchanged | Yes: no scene, `.tres`, engine trap or physics file changed | `git diff ab7b161 -- scenes data` is empty |
| Generated scenes of 001–010 byte-identical | Yes | `build_batch01.py 1-10 --check`: "all outputs match the specs" (also run by every `qa_scope.py batch`) |
| Full regression passes | Yes (see §4) | `tests/output/scope_batch.json` (git-ignored, local) |
| Device replay without time stretch | Yes: 50 / 50 stages first try, frame-synchronised | `qa_app.py play 1-5`, `play 6-10` (§4) |
| Pencil exporter proven on Level 009 | Yes: 5 cards in scratch frame `f83yk7` beside board 60.9; approved boards untouched | §3 M3 |
| Batch report matches the spec | Yes: generated from the spec; `--check` passes | [BATCH_02.md](BATCH_02.md) |
| Before / after table, measured vs estimated | §5 | |
| Guide, CLAUDE.md, roadmap, handoff updated | Yes | §6 |

## 2. Commits

| Milestone | Commit | Content |
|---|---|---|
| M1 | `25fd7a9` | spec keys `map`, `wrong`, `why`, `decisions`, `views`, `name`; mapping checks; `qa/levels/*.json`; `QaSpec`; 006–010 backfilled; `--check` |
| M2 | `c6bf388`, `5d4f860` | `--scope` / `--stage` / `--shared=0`; `tools/qa_scope.py`; state-based device replay (`perf_trace` play mode, `qa_app.py play`, `check-release`) |
| M3 | `14e1fb4` | `stage_snapshot`, `pencil_export.py`, `design/specs/l009.*`, 009·2 `views` |
| M4 | this commit | `CEILING_REACH`, `feasibility_probe`, `batch_report.py`, `templates/BATCH_NN.md`, `BATCH_02.md`, docs |

The `.pen` (scratch frame `f83yk7` with the generated Level 009 cards) waits for the owner's Cmd+S and goes in its
own commit.

## 3. What was built

### M1 · Spec as the single source
- Stage keys: `map` (R/A rows: id, reference text, node names, status), `wrong` (label, bot route, traps that must
  fire), `why`, `decisions`, `name`, `views`; level keys `name`, `reference`. None of them reaches the `.tscn` / `.tres`,
  so 001–010 stay byte-identical.
- Generator checks: R and A ids run 1..n, R rows are RETAINED or an approved CHANGED, A rows are ADDED, node names exist,
  every trap node is mapped, wrong-route syntax, fired traps are trap nodes; map and at least one wrong route are
  mandatory from Level 006.
- 006–010 backfilled: 103 RETAINED and 51 ADDED rows, 105 wrong routes. Suite 19 `spec_wrong_routes_die`: each route
  dies, fires what it names, then the solution still clears after a restart (006: 73 checks, 007: 85, 008: 86, 009: 111,
  010: 90; 0 failed).
- `qa/levels/lNNN.json`: solutions, wrong routes and mapping for the QA tools. Excluded from the release export
  (`exclude_filter` gains `qa/*`).

### M2 · QA scopes and device replay
- `--scope=stage|level|batch`, `--stage=`, `--shared=0`; skipped suites are reported as SKIP with the reason.
- `tools/qa_scope.py` decides from `git diff` against the last green full run: a change to any non-content file
  (engine, generator, validator, runner, tests, shared scripts) runs the full regression; spec / scene / QA-data
  changes add those levels. Batch is always the full run plus `build_batch01 --check`. No existing test was removed
  or disabled.
- Device replay: the debug build's autoplay plays the spec solutions with the SolutionBot (frame-synchronised, real
  InputMap actions) and prints `QA_EVENT` lines; `qa_app.py play` collects them. Debug / QA builds only:
  `autoplay_request` returns nothing in a release build (suite 14), and `qa_app.py check-release` proves a release APK
  holds no QA data. QaPlay stays for real touch input.

### M3 · Pencil cards from the spec
- `tools/levels/stage_snapshot.gd` plays the solution headless and reads what the game shows (terrain, block visuals,
  spikes, springs, doors, domes, tiles, Nib and his body scale), the trap fire frames, trigger zones and the route.
- `tools/levels/pencil_export.py` turns it into R2.1 card data (Player view, triggered, late, DEV overlay with R/A
  zones and the bot route, notes from `why` / `map` / `wrong` / `decisions`) and a Pencil snippet. View frames and
  captions can be overridden with the spec's `views` (used for 009·2 to reproduce the approved board).
- Proof on Level 009 in scratch frame `f83yk7` (top level, x 15592): 009·1 `lzVlT`, 009·2 `CUi8U`, 009·3 `R6jRYl`,
  009·4 `ru2Wp`, 009·5 `i0gpZ`. The Player-view geometry is identical to the approved cards of 60.9 (PNG compare).
  Differences: the automatic view 2 / 3 frames can pick a different moment than the hand-made board (009·5 view 2 is
  0.1 s before the A1 floor spikes rise); captions are generated (hand captions via `views.captions`); the tier has
  no "(ref D3)" suffix.
- VTC: the rest view comes from the game state, so a disguised piece is drawn as the terrain it imitates and a sunk
  hidden spike row is not drawn. No pre-motion tell can appear on a card that the game does not show.

### M4 · Batch doc, ceiling rule, feasibility
- `CEILING_REACH`: the reach graph can cap each jump's rise by the best headroom on its take-off surface. It is a
  warning from Level 011 and **info** (report-only) on 001–010, which never fails `test_18`. New `test_18` case covers
  both severities.
- `tools/levels/feasibility_probe.gd` (report only): after each step where Nib stands, a 2 s pause (then the rest of
  the script) and a run-on toward the exit. Jump windows stay in suite 19 (timing windows), wrong routes in M1.
- `tools/levels/batch_report.py` fills the generated sections of `docs/BATCH_NN.md` (overview, R/A mapping, routes,
  evidence, feasibility) from the spec, `qa/levels`, the test report, the device replay and the validator; refuses
  a stale QA json; `--check` fails when the doc is out of date. Template: `docs/templates/BATCH_NN.md`. Pilot:
  [BATCH_02.md](BATCH_02.md) (existing Batch 02 docs are linked, not copied).

## 4. Test results

| Run | Result |
|---|---|
| Full fixed regression (`qa_scope.py batch`, M4) | **GREEN**: 403 tests · 10,751 checks · 0 failed · 1 skip (13_soak, opt-in) · 127.4 s. The run before it failed 1 test, `14_navigation.test_settings_open_close_100_cycles_no_growth` (object samples +24 > 20). That test is pre-existing noise: from 2026-12-10 to 2026-12-16 the same metric moved between −32 and +33, and it already failed on 2026-12-15 (+33). Suite 14 runs before the suites M4 touches. Not edited, not disabled; rerun green |
| `build_batch01.py 1-10 --check` | all outputs match the specs |
| Validator 001–010 | 0 errors · 0 warnings · 1 info (`CEILING_REACH` 008·3) |
| Suite 18 (validator) | 12 tests · 95 checks · 0 failed |
| Device `play 1-5` / `play 6-10` (OPPO, QA app) | 25 / 25 and 25 / 25 cleared first try, 0 deaths, no stretch; 006–010 in 3 min 55 s, avg FPS 58.0–59.7; frame counts equal the headless run (009·2: 600 f) |
| `check-release` | release APK: no QA data; QA APK: flagged (rc 1) as expected |
| Feasibility probes 001–010 | 50 / 50 baselines clear; findings in §7 |

Known noise (unchanged from before this phase): leak warnings at exit (2 RIDs, 5 ObjectDB) and a "Unicode parsing
error" line printed during `00_project` script compile; both pass.

## 5. Before / after

**Measured** = run on this machine or the OPPO in this phase. **Estimate** = not measured yet; the real effect is
measured on Batch 03 (audit §9).

| Item | Before | After | Kind |
|---|---|---|---|
| Test run while iterating one level (009) | 47.7 s, 400 tests (`--level=009`) | 19.3 s level scope; 9.3 s one stage | measured |
| Full fixed regression at the batch gate (001–010) | 107.9 s, 395 tests (Batch 02 gate, 2026-12-16) | 116.5–127.4 s, 402–403 tests (3 runs; suite 19 alone varied 71–79 s with the same code). The added cost is +5.8 s of wrong routes; the rest is run-to-run noise. The full run is not reduced on purpose | measured |
| Wrong routes run automatically | 1 per stage (the naive run) | 105 spec routes on 006–010 (+5.8 s in the full run) | measured |
| Device replay of 25 stages | open-loop QaPlay, ≈ 1.5 % stretch, Level 010 needed up to 3 stretch values per stage | 25 / 25 first try, 0 stretch values (frame-synchronised) | measured |
| Check that generated files match the spec | none (by hand) | `--check` over 10 levels in < 1 s | measured |
| Pencil card for one level | node-by-node edits (e.g. 48 domes + 24 terrain nodes in Batch 02) | 1 export (≈ 10 s headless) + 1 `execute` per stage | measured for 009 |
| Owner Cmd+S per batch | 7 (Batch 02) | 2 (Design Gate, closeout) | estimate |
| Hand-typed numeric lines in the batch doc | 423 of 1,606 (`BATCH_02_STAGE_MAPPING.md`) | 0 in generated sections (`BATCH_02.md`, 727 lines generated + links) | measured for Batch 02 |
| Generic feasibility probes | by hand | 50 stages, 271 probe points (542 runs + 50 baselines) in 26.9 s headless | measured |
| Owner-found shortcuts after review | 1 (009·2) | target 0 | estimate |

## 6. Docs updated

[LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md) (§5 note, §9 done items, new §11),
[templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md) (Design Gate tooling, closeout),
[LEVEL_SCHEMA.md](LEVEL_SCHEMA.md) (info severity, `CEILING_REACH`), [templates/BATCH_NN.md](templates/BATCH_NN.md),
[BATCH_02.md](BATCH_02.md), [DEVELOPMENT_ROADMAP.md](DEVELOPMENT_ROADMAP.md) (row 4.2.1),
[SESSION_CONTINUITY_NOTES.md](SESSION_CONTINUITY_NOTES.md) (commands, gotchas), `CLAUDE.md` (level production rules).

## 7. Findings on the accepted Level 001–010 (report only, nothing changed)

From the M1 wrong-route backfill:
- **006·4**: stepping back onto the Lip drops Nib alive into a pit-corner pocket (≈ x 970, y 576): Restart-only softlock.
  Only a very short hop is killed by the Lip.
- 006·2: two documented skip checks do not reproduce with the bot; 006·5: the step-4 jump cannot be written as a route.
- Dead ends without death (the doc implies a death or does not mention them): 006·1 waiting at the start; 006·3 waiting on
  the seed, and the ledge jump sticks at the wall; 007·1 shelf spring bounces forever; 007·2 bait spring bounces forever
  (accepted); 007·3 stopping on the ledge, the Pop pad blocks Nib (the doc says it dies); 007·4 a no-steer shaft drop lands
  safely; 008·3 the closed hatch only bonks; 009·3 waiting 120 f closes the lid (the doc says 50 f is enough; it is not);
  009·5 skipping the tiny dome is blocked at the gate; 010·2 standing on the far ledge; 010·3 the Land lip does nothing.
- 009·1: the R2 run margin is ≈ 10 f, not the documented 7 f (an 11 f pause is the first death).
- 009·2: "leave before the revert" dies in the pit at x 900, not in the last gap.
- Coordinate drift between the Design Gate text and the spec (007, 008, 009·2 R5 gap x 1080–1152 vs 1176): the spec
  and the implementation log are right.

From M4:
- `CEILING_REACH` info on **008·3**: the static estimate sees no path once ceilings count, because the way up opens
  during play (the hatch). The bot clears it: a false positive of the static rule, kept as info.
- Feasibility "pause-stuck" (a 2 s pause, then the scripted rest no longer clears): 006·3 (8 points), 006·5 (1),
  007·1 (2), 007·2 (3), 007·3 (2), 007·4 (1), 007·5 (1), 008·3 (1), 009·4 (1). Most are moving-block / spring stages where
  a fixed script loses its sync after a pause; a player waits for the next cycle. Not verified as softlocks: a human
  check is needed for each before any action.
- Feasibility "bypass" 009·3: a run-on after `to 900` clears without the scripted `wait 70`. Nib still turns wide and
  crosses the pit, so no trap is skipped; the scripted wait is just slack.
- No real shortcut was found in any level.

## 8. Review Gate: owner decisions (2026-12-16) and closeout

The owner accepted M1–M4 on 2026-12-16 and decided:

1. **006·4 softlock: fixed** (the only gameplay change to Level 001–010 in this phase, allowed by the owner). Cause:
   the 24 pt P-S2 collider stood on 1.6 pt of pit floor past the last tooth's hazard (inset 3 pt); the 18 pt hurtbox
   missed it. Fix: the pit floor and the `Pit` row run on under the Lip column (x 960–1008, 28 → 30 teeth), hidden
   inside the Lip until it drops; after the drop the hole kills like the rest of the pit. No redesign, no trap removed,
   no easier route. Regression: spec wrong route "step back onto the Lip from the ledge: the hole kills" (suite 19)
   fails on the old scene (`deaths 0`) and passes on the fix; stepping back to any x 962–1000 dies and respawns.
   Backlog W01-023 (closed).
2. `CEILING_REACH` on 008·3: recorded false positive, no change (W01-025).
3. Pause-stuck points: backlog W01-024, no gameplay change until confirmed.
4. Flaky navigation test, leak and Unicode warnings: technical backlog W01-026, no refactor round.
5. The scratch frame `f83yk7` stays in Pencil as the reference for the card generator (`.pen` committed on its own).

Closeout results:

| Check | Result |
|---|---|
| Targeted QA for the fix (`qa_scope.py level 6`) | GREEN: 135 tests run (268 out of scope), 0 failed, 15.9 s |
| Regression route before / after the fix | old scene: fails (`deaths 0`); fixed scene: passes (suite 19, 22 checks) |
| Final full fixed regression (`qa_scope.py batch`) | **GREEN: 403 tests · 0 failed · 114.0 s**, plus `build_batch01 --check 1-10` clean |
| Level 001–010 changed since `ab7b161` | only `scenes/stages/l006/s04.tscn` (pit floor 672 → 720 pt, `Pit` 28 → 30 teeth) and the 006 QA json (one more wrong route); every other scene and every `.tres` byte-identical |
| M1–M4 done conditions (§1) | all still hold; `BATCH_02.md --check` passes after the fix |
| Device | not re-run for this geometry-only fix (headless bot covers it; Batch 03 device QA will include 006 in the regression replay) |

Merged into `main`; tag `phase-4.2.1-complete`.
