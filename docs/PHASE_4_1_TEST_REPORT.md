# Phase 4.1 Test Report — Batch 1 (Level 001–005)

Date 2026-12-11 · Godot 4.7.2 headless on the development Mac (Apple M2) · runner `tools/run_tests.sh` · reports `tests/output/<name>.json` (git-ignored) · branch `feat/world-01-batch-01`.

Fixed-step, real-time and soak runs are reported separately. Device QA is in [PHASE_4_1_PERFORMANCE_REPORT.md](PHASE_4_1_PERFORMANCE_REPORT.md). A skipped test is reported as skipped, not as a pass. **No assertion was relaxed or removed in Phase 4.1.** Time budgets of the long bot tests were raised so that they scale with the number of stages (25 instead of 5).

## 1. Runs

| Run | Command | Tests | Checks | Passed | Failed | Skipped | Wall clock |
|---|---|---|---|---|---|---|---|
| **Fixed step** (`--fixed-fps 60`) | `tools/run_tests.sh -- --out=p41_fixed_final` (final M7 code) | 273 | 5,886 | 272 | **0** | 1 (`13_soak`, opt-in) | 34 s |
| **Real time A**, suites 00–18 (+ first 5 tests of 19) | `TEST_TIMEOUT=5400 tools/run_tests.sh --realtime` | 228 run | — | 228 | **0** | 1 (`13_soak`, opt-in) | 5,400 s: stopped by the time limit inside suite 19 (no summary line) |
| **Real time B**, suites 19–21 on the final M7 code | `TEST_TIMEOUT=10800 tools/run_tests.sh --realtime -- --suite=19_gameplay_bot,20_engine_foundation,21_batch01_stages` | 50 | 1,340 | 50 | **0** | 0 | 2,238 s (37 min) |
| **Soak**, real time, 20 min | `tools/run_tests.sh --realtime -- --suite=13_soak --soak=20` | 1 | 7 | 7 | **0** | 0 | 1,223 s (20.4 min, 35 cycles) |
| **Level validator** | `godot --headless --path . res://tools/levels/validate_levels.tscn` | — | — | 5 levels, 25 stages | **0 errors**, 0 warnings | — | seconds |

**Real time is reported as two runs.** Phase 4.1 more than doubles the real-time length: suites 19 and 21 replay all 25 bot routes in real time, several times (death reset, restart mid-route, pause, every wrong move). Run A (the full suite) passed every test it reached — suites 00–18 complete (223 tests) and the first 5 tests of suite 19 — and was then stopped by its 90-minute limit; an earlier attempt with the runner's default `TEST_TIMEOUT=900` stopped at 900 s inside suite 14 (152 tests, all passed). Run B runs suites 19–21 to the end on the final M7 code (Restart Stage fix for found stones, rule-line patterns), so the stage suites are covered on exactly the code that ships. The runner default is unchanged.

**Harness fix found in M7:** `19_gameplay_bot.test_timing_windows_and_difficulty_estimate` is meant to skip itself in real time (it binary-searches every take-off, deterministic only in fixed step, and is measured in the fixed-step run). Its check looked for a `--realtime` argument, but `tools/run_tests.sh --realtime` passes `--mode=realtime`, so the test ran in full in real time: about 45 min with Phase 4.0's 5 stages, several hours with 25. That is why run A hit its limit there, and a first run B was stopped after 40 minutes in the same test. The check now matches `--mode=realtime`; the test still runs, and still gates, in the fixed-step run. No assertion changed.

The skip: without `--soak=N`, `13_soak.test_long_session` records one check, "SKIPPED (opt-in: --soak=MINUTES)". The soak run above runs it for real.

Baseline: 230 tests / 4,558 checks (Phase 4.0). All 230 are kept, unchanged in intent. Phase 4.1 adds **43 tests** and 1,328 checks:

| Suite | Tests | Checks | What it covers |
|---|---|---|---|
| `20_engine_foundation` (new) | 35 | 202 | Batch 1 engine: `moving_block` (sequence, push, carry, crush, hold zones, loop re-arm), `hidden_platform` (reveal, keep through death, hidden again by Restart Stage, vanish, dodge), `pickup` (collect, hazard, meaning change, drift), `control_rule` (reverse, jump remap, jump strength, toggles, lines), memory marks (hidden until fired, kept through death, cleared by Restart Stage, never saved, no collision or timing change), Bright Hills decor, the bot following reversed controls. Reset, pause / resume, death, restart, scene transition and memory checks for every new trap |
| `21_batch01_stages` (new) | 5 | 561 | Every declared wrong move of the 25 stages dies (or is trolled) and leaves the expected memory marks; pause in the middle of a trap then the solution clears; the HUD rule catches a covered door; reachability follows block carries; Level 005 rule lines never rely on colour alone (one line pattern per rule colour, three distinct patterns) |
| `19_gameplay_bot` | 10 | 102 → 614 | The same tests now run the 25 batch 1 stages: intended solutions clear, naive runs get trolled where declared, death → reset → clear, restart mid-route, LevelRunner chains the five levels, D-estimate within one tier of the declared tier |
| `11_save_faults` (+2) | 21 | 142 | Save schema v3 migration (v2 → v3 with Level 001 complete, and in the middle of a Level 001 run): the old-layout Level 001 best time and run are cleared, completion, stages, deaths, unlocks and chests are kept; best times of a v3 save are untouched (replaces the v2 test) |
| `15_adventure_map` (+1) | 27 | 3,072 | Compact Level Card on short screens (272 × 64, no close button, 5 pips, 48 × 48 flat play tile, never covers its node, inside the safe area; 1024 × 768 keeps the full card) |
| `17_trap_engine_v2` | 15 | 146 → 154 | Test file unchanged; the catalogue test now also checks the four batch 1 traps |

## 2. Suites (fixed-step run)

| Suite | Tests | Checks | Failed |
|---|---|---|---|
| 00_project | 4 | 29 | 0 |
| 01_physics | 9 | 21 | 0 |
| 02_routes | 5 | 14 | 0 |
| 03_traps | 23 | 105 | 0 |
| 04_death | 6 | 37 | 0 |
| 05_flow | 12 | 62 | 0 |
| 06_services | 19 | 146 | 0 |
| 07_input_edge | 2 | 2 | 0 |
| 08_flat_ui | 8 | 317 | 0 |
| 09_lifecycle | 8 | 53 | 0 |
| 10_trap_stress | 5 | 74 | 0 |
| 11_save_faults | 21 | 142 | 0 |
| 12_runner_modals | 19 | 58 | 0 |
| 13_soak | 1 | 1 (skipped) | 0 |
| 14_navigation | 16 | 63 | 0 |
| 15_adventure_map | 27 | 3,072 | 0 |
| 16_meta_settings | 13 | 73 | 0 |
| 17_trap_engine_v2 | 15 | 154 | 0 |
| 18_level_validation | 10 | 86 | 0 |
| 19_gameplay_bot | 10 | 614 | 0 |
| 20_engine_foundation | 35 | 202 | 0 |
| 21_batch01_stages | 5 | 561 | 0 |
| **Total** | **273** | **5,886** | **0** |

Coverage of the Phase 4.1 QA list:

- **Intended solution of every stage:** 19 (bot, real input), plus the device sweep.
- **Wrong moves and softlocks:** 21 (every wrong move on the boards), 19 (naive runs, a broken route never hangs).
- **Death, respawn, restart, pause, resume:** 04, 09, 20, 21, 19.
- **Memory Mark rules:** 20 (hidden until fired, kept through death, cleared by Restart Stage, stage change and leaving the level, not saved, visual only).
- **Save and unlock:** 06, 11 (schema v3), 15 (Level 002–005 nodes current once unlocked, Coming Soon only for levels without content), 19 (save / resume across the five levels).
- **HUD covering exits, spawns or hazards:** 18 and 21 (`EXIT_UNDER_HUD`, `SPAWN_UNDER_HUD`), 06 (`test_hud_layout_aspects` at 16:9, 19.5:9, 20:9, 21:9, 4:3).
- **Difficulty:** 19 (estimate within one tier of the declared D; control changes counted for Level 005).
- **Debug / release isolation:** 14 (`test_launcher_is_debug_only`, `test_release_cannot_read_autoplay_or_jump_stages`).

## 3. Engine warnings

| Run | Messages |
|---|---|
| Fixed step | None at exit |
| Real time | Run A: only the expected fault-injection messages listed below. Run B (19–21) and the 04 / 10 memory runs: none |
| Soak | `1 ObjectDB instance was leaked at exit` only (Phase 4.0's soak reported 4; the engine's threaded-preload tokens analysed in Phase 4.0 §2, bounded, not per cycle) |

Expected errors and warnings in the log come only from fault-injection tests (corrupt or unwritable save and settings files, failed migration, save schema v99) and from `00_project.test_all_scenes_load` probing a missing `res://main.gd`. They are unchanged since Phase 4.0. Engine messages already analysed in Phase 4.0 ([PHASE_4_0_PERFORMANCE_REPORT.md](PHASE_4_0_PERFORMANCE_REPORT.md) §2) are not repeated here.

## 4. Memory trend

| Test | Result |
|---|---|
| `04_death` 100 deaths (real time) | objects 1,816 → 1,818, nodes 79 → 79, static memory +32 KB; respawn 550 ms (wall max 564 ms) |
| `10_trap_stress` hidden spikes 1,000 cycles (real time) | objects flat at about 1,757 (slope 0.0); static 35,680 → 35,697 KB (0.01 KB per cycle) |
| `20` scene transition memory (all batch 1 traps) | objects and nodes flat across stage loads (fixed and real time) |
| `19` solution soak (25 stages, real time) | objects 1,755 → 1,754; foundation drift 0 |
| `13_soak` 20 min | 35 cycles: 140 deaths, 35 levels, 70 locale switches, 105 pauses, 210 restarts, 35 save reloads. Objects 1,736 → 1,737 (slope 0.0), nodes 23, orphans 0, resources 95; static 37.69 → 38.63 MB, slope 0.025 MB per cycle (limit 0.05) |
| Device (CPH1933), M6 build: 149 deaths on Level 002 Stage 1 | PSS 153.8 → 150.1 MB, flat (samples every 10–20 s) |
| Device (CPH1933), final M7 APK: 56 more deaths on Level 002 Stage 1 | PSS 183.2 → 150.6 MB, then flat at 150.6 ± 0.1 MB (samples every 10 s); see the performance report |

## 5. Limitations

- **Bot coverage:** the bot proves that each stage's intended solution clears and that each declared wrong move dies. It does not prove that no unintended shortcut exists; the device playthroughs and wrong-move checks are the human-side check, by one tester.
- **Reachability check:** follows block carries and jump strength rules, but ignores ceilings; it is a production aid, not a proof.
- **Headless only:** no rendering checks. Visual QA was done on the phone and against the Pencil boards.
- **One device**, debug build. **No real multi-device testing was done.** Screen sizes other than the phone's 20:9 were checked by the automated layout tests only (accepted for Phase 4.1); the phone refuses `wm size`. Real multi-device testing is on the mandatory QA list before a production release (roadmap, Phase 6).
