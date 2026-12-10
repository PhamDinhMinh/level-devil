# Phase 4.0 Test Report

Date 2026-12-10 · Godot 4.7.2 headless on the development Mac (Apple M2) · runner `tools/run_tests.sh` · reports `tests/output/<name>.json` (git-ignored) · branch `feat/level-production-foundation`.

Fixed-step, real-time and soak runs are reported separately. A skipped test is reported as skipped, not as a pass. **No assertion was relaxed or removed in Phase 4.0.**

## 1. Runs

| Run | Command | Tests | Checks | Passed | Failed | Skipped | Wall clock |
|---|---|---|---|---|---|---|---|
| **Fixed step** (`--fixed-fps 60`) | `tools/run_tests.sh` | 230 | 4,558 | 229 | **0** | 1 (`13_soak`, opt-in) | ≈ 3 min |
| **Real time** | `TEST_TIMEOUT=3000 tools/run_tests.sh --realtime` | 230 | 4,558 | 229 | **0** | 1 (`13_soak`, opt-in) | 2,821 s (47 min; suite 19 replays every route in real time) |
| **Soak**, real time, 20 min | `tools/run_tests.sh --realtime -- --suite=13_soak --soak=20` | 1 | 7 | 1 | **0** | 0 | 1,214 s (20.2 min) |

The skip: without `--soak=N`, `13_soak.test_long_session` records one check, "SKIPPED (opt-in: --soak=MINUTES)". It is counted in the test total but is not a gameplay check. The soak run above runs it for real.

Baseline: 192 tests / 4,213 checks (Phase 3). All 192 are kept, unchanged in intent. Phase 4.0 adds **38 tests**:

| Suite | Tests | Checks | What it covers |
|---|---|---|---|
| `17_trap_engine_v2` (new) | 15 | 146 | Zone conditions (jump, grounded / airborne, direction return trigger), trigger delay cancelled on reset, chains (`fire_with`) and gates (`armed_by`) as trap combinations, audio cue override and mute, `apply_params` validation, the six new traps (behaviour, kill, reset), catalog ids |
| `18_level_validation` (new) | 10 | 86 | Real levels validate clean, good fixture clean, spawn and exit rules, reachability with jump physics, trap rules (params, triggers, dependencies, bounds), schema v2 rules and tags, similarity detection, v1 resources load and Level 001 unchanged, level files load one at a time, `new_level` skeleton |
| `19_gameplay_bot` (new) | 10 | 102 | Solution scripts parse; intended solutions clear every Level 001 stage; naive runs get trolled; death → trap reset → clear; restart mid-route → clear; timing windows and D-estimate; LevelRunner chains stages, saves and resumes; templates are playable; a broken route never hangs; repeated solutions without growth |
| `14_navigation` (+2) | 16 | 63 | Settings 100 open / close cycles; threaded loads across 1,000 stage paths |
| `15_adventure_map` (+1) | 26 | 3,057 | Level Card avoids neighbour nodes and the marker |

Harness change: `tests/test_main.gd` reports a timeout once, instead of re-running `_finish` every frame until exit. No check is affected.

## 2. Suites (fixed-step run)

| Suite | Tests | Checks | Failed |
|---|---|---|---|
| 00_project | 4 | 29 | 0 |
| 01_physics | 9 | 21 | 0 |
| 02_routes | 5 | 12 | 0 |
| 03_traps | 23 | 105 | 0 |
| 04_death | 6 | 36 | 0 |
| 05_flow | 12 | 62 | 0 |
| 06_services | 19 | 146 | 0 |
| 07_input_edge | 2 | 2 | 0 |
| 08_flat_ui | 8 | 317 | 0 |
| 09_lifecycle | 8 | 53 | 0 |
| 10_trap_stress | 5 | 70 | 0 |
| 11_save_faults | 19 | 119 | 0 |
| 12_runner_modals | 19 | 58 | 0 |
| 13_soak | 1 | 1 (skipped) | 0 |
| 14_navigation | 16 | 63 | 0 |
| 15_adventure_map | 26 | 3,057 | 0 |
| 16_meta_settings | 13 | 73 | 0 |
| 17_trap_engine_v2 | 15 | 146 | 0 |
| 18_level_validation | 10 | 86 | 0 |
| 19_gameplay_bot | 10 | 102 | 0 |
| **Total** | **230** | **4,558** | **0** |

Spec §18 coverage map:

- **Trap engine, trap combinations, trigger dependencies:** 17.
- **Stage schema, level schema, stage validator:** 18.
- **Gameplay bot:** 19.
- **Restart lifecycle:** 04, 09, 19.
- **Resource loading:** 14 (tokens, 1,000 paths), 15 (map cycles).
- **Save compatibility:** 06, 11, 18 (v1 level data), 19 (save / resume).
- **Debug / release isolation:** 14 (`test_launcher_is_debug_only`, `test_release_cannot_read_autoplay_or_jump_stages`).
- **Phase 3 issues handled:** 14 (Settings cycles, threaded loads), 15 (Level Card).

## 3. Engine warnings

| Run | Messages |
|---|---|
| Fixed step | None at exit |
| Real time (this run) | None at exit |
| Real time, `13_soak,14_navigation` × 8 (investigation) | `Parameter "t" is null` in 4 of 8 runs, `DummyTexture` RID leak in 1 of 8, `2 ObjectDB instances leaked` in 8 of 8 (subset runs only) |
| Soak | `4 ObjectDB instances were leaked at exit`, the same count after a 2-minute soak (3 cycles) and after 20 minutes (29 cycles): bounded, not growing with session length. These are the engine's preload tokens: Level 001 stages warmed on loader threads load scripts with constant preloads (`one_way_platform`, `spring`, `fake_exit`, `hidden_spikes`, …). No `Parameter "t" is null`, no RID leak |

All of these are engine issues, reproduced in standalone projects with no project code ([tools/repro/](../tools/repro/README.md)). Analysis: [PHASE_4_0_PERFORMANCE_REPORT.md](PHASE_4_0_PERFORMANCE_REPORT.md) §2.

Expected errors and warnings in the log come only from fault-injection tests:

- corrupt or unwritable save and settings files;
- failed v1 migration;
- save schema v99.

They are unchanged since Phase 3.

## 4. Memory trend (real-time run)

| Test | Samples | Result |
|---|---|---|
| `04_death` 100 deaths | objects 1,848 → 1,849; nodes 79 → 79; static +25 KB | flat |
| `10_trap_stress` hidden spikes 1,000 cycles | objects 1,825 at every sample; static slope 0.007 KB / cycle | flat |
| `14` navigation 100 cycles | objects 2,123 / 1,911 / 1,957 / 2,123 / 1,911 (screen-dependent, no trend); nodes Δ 0 | flat |
| `14` threaded loads (same 2 paths × 4) | 1,842 × 4 | flat |
| `14` Settings 100 cycles | 1,948 / 1,948 / 1,947 / 1,948 / 1,949 | flat |
| `14` 1,000 stage paths | 1,845 → 1,846 (then constant) | flat |
| `15` map open / close cycles | objects Δ 0 | flat |
| `19` solution soak | 1,930 / 1,929 / 1,929 / 1,929 | flat |
| `13_soak` 20 min | 29 cycles (each: Level 001 complete, 4 deaths, 6 restarts, 3 pauses, 2 locale switches, save reload): objects 1,729 → 1,730, slope 0.0 / cycle; nodes 23 every cycle; orphans 0; resources 90; static 34.46 → 34.93 MB, slope 0.019 MB / cycle (limit 0.05) | flat (all 7 checks pass). The +0.47 MB of static memory over 29 cycles is within the limit; it is likely the engine's Control growth (each cycle rebuilds UI on 2 locale switches and 3 pauses), not measured separately |
| Device (CPH1933) | PSS 172.2–172.8 MB over 30 Overview ↔ Map cycles | flat |

## 5. Limitations

- **Bot coverage:** the bot proves that each stage's **intended solution** clears and that the naive run dies where declared. It does not prove that every stage is solvable in every way, or that no unintended shortcut exists.
- **Reachability check:** ignores ceilings and moving geometry; it is a production aid, not a proof.
- **Similarity score:** a warning, not a verdict; design review decides.
- **Level 001 is the prototype level.** Phase 4.1 redesigns it (scope change, 2026-12-10). Its tests and solutions will be replaced with the new stages.
- **Headless only:** no rendering checks; visual QA was done on the phone (see the performance report). One device, debug build. Real two-finger touch could not be injected; run and jump together went through the uhid keyboard.
- **Investigation counts:** the real-time engine-message rates come from 8 runs; they vary with timing.
