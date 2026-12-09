# Regression Test Report — Phase 2.1

Date 2026-12-09 · Godot 4.7.2 · macOS (Apple M2), headless · branch `feat/godot-core-prototype`.
Device checks (Android phone CPH1933) are listed in [PHASE_2_1_REVIEW_REPORT.md](PHASE_2_1_REVIEW_REPORT.md) §14; this file covers the automated suites.

## Summary

| Run | Command | Tests | Checks | Failed | Skipped | Exit messages |
|---|---|---|---|---|---|---|
| Baseline (Phase 2 code, start of 2.1) | `tools/run_tests.sh` | 77 | 398 | 0 | 0 | Font / RID / "resources still in use" leak warnings |
| **Final, fixed-step** | `tools/run_tests.sh` | **135** | **1,030** | **0** | 1 (soak, opt-in) | **None** |
| **Final, real time** | `TEST_TIMEOUT=1700 tools/run_tests.sh --realtime -- --out=report_realtime` | **135** | **1,030** | **0** | 1 (soak, opt-in) | **None** (14.4 min wall time) |
| **Soak, 20 min, real time** | `TEST_TIMEOUT=1700 tools/run_tests.sh --realtime -- --suite=13_soak --soak=20` | 1 | 7 | **0** | — | 6 ObjectDB `RefCounted` (ref count 0), see §Soak |

"Skipped" is honest: without `--soak=MIN`, `test_13_soak` records one check named `SKIPPED (opt-in: --soak=MINUTES)` and a `skipped` metric. It does not count as a soak pass.

`tools/run_tests.sh` wraps Godot in `timeout ${TEST_TIMEOUT:-900}`. The first 20-minute soak was killed by that 900 s default at 14.7 min (no failure, no report); it was re-run with `TEST_TIMEOUT=1700`. Long runs must set it.

## Per suite (fixed-step)

| Suite | Baseline tests / checks | Final tests / checks | Notes |
|---|---|---|---|
| 00_project | 4 / 29 | 4 / 29 | |
| 01_physics | 9 / 21 | 9 / 21 | |
| 02_routes | 5 / 12 | 5 / 12 | All five routes still clear with 0 deaths after the Stage 03 change |
| 03_traps | 20 / 94 | 23 / 105 | S03 window threshold raised to ≥ 30 pt; new: stop-and-jump window, short hop still trapped, one-way width = art tiles |
| 04_death | 6 / 36 | 6 / 36 | |
| 05_flow | 12 / 62 | 12 / 62 | |
| 06_services | 19 / 142 | 19 / 144 | `save_wrong_types`: type checks moved to level 2, expects `current_level` 2 (new validation derives it from the completed chain). No assertion removed |
| 07_input_edge | 2 / 2 | 2 / 2 | |
| 08_flat_ui | — | 6 / 354 | Every button variation × state: no shadow, no bottom base, same content margins, radius, focus ring outside, disabled muted; touch theme has no sticky hover |
| 09_lifecycle | — | 8 / 53 | Restart / pause / scene free during door, respawn, death burst and flash |
| 10_trap_stress | — | 5 / 70 | Hidden Spikes 1,000 cycles (slope-based), reset at every phase, re-arm inside zone, disabled through reset, all traps after many restarts |
| 11_save_faults | — | 16 / 83 | Fault injection on every write step, real storage failure, corrupt main/backup, crash mid-save, future schema, migration and its failure, inconsistent data, duplicate completion, **boot-order load** |
| 12_runner_modals | — | 19 / 58 | Modal stack and Back/Esc, restart locks, focus loss and Back during transitions, duplicate clears, active run time and best time |
| 13_soak | — | 1 / 1 | Skipped unless `--soak=MIN` |
| **Total** | **77 / 398** | **135 / 1,030** | |

## What each new test proves failed before

Each Phase 2.1 bug test was first run on the unfixed code and failed there, unless the review report classes the finding as "Not reproducible" or "Potential risk". Examples of old-code failures:

| Test | Old-code result |
|---|---|
| `test_restart_during_enter_door` | Player alpha 0.2 after restart |
| `test_hidden_spikes_1000_cycles_no_reset` | 3,999 tracked Tween refs, +3,793 objects |
| `test_back_closes_settings_over_pause_first` | Game unpaused behind Settings |
| `test_level_complete_locks_player` | Player movable after R on Level Complete |
| `test_no_control_during_transition` | Player moved ≈ 29 pt during fade-in |
| `test_run_time_excludes_pause_and_settings` | Best time included a 5 s pause |
| `test_resume_mid_level_continues_time_and_best_time` | Best time 10,243 ms (Stage 5 only) |
| `margin_s03_platform_takeoff_window` (≥ 30 pt) | 14 pt |
| `test_load_before_registry_ready_keeps_progress` | All level entries dropped (`current_level` 0) |
| `test_touch_theme_has_no_sticky_hover` | Hover fill differed from normal on touch |

## Soak (20 minutes, real time, headless Mac)

`test_13_soak.gd` repeats one cycle and samples after each. A cycle is:

- a full Level 001 run through the LevelRunner with the input bot route (all 5 stages, transitions, Level Complete);
- on a fresh Stage 3 runner: 4 hazard deaths, 6 restarts, and 3 times Pause → Settings → Back → Exit confirm → Back → Back (resume);
- 2 language switches with a live HUD;
- a save reload.

| Metric | Result |
|---|---|
| Duration / cycles | 20.2 min / 29 complete Level 001 runs |
| Events | 116 deaths, 174 restarts, 87 pauses, 58 language switches, 29 save reloads |
| Nodes after each cycle | 20, identical in all 29 samples |
| Objects | 1,716 → 1,717 after cycle 0, then flat (slope 0.00 / cycle) |
| Orphan nodes / resources | 0 / 87 in every sample |
| Static memory | 33.68 → 34.34 MB; slope 0.025 MB / cycle (limit 0.05). Mostly two steps (+0.12 MB at cycle 9, +0.24 MB at cycle 19), otherwise ≈ +0.01 MB / cycle |

**Reading:** no object, node or resource growth over 29 runs. The small static-memory rise is classed as a **potential risk, not a confirmed leak**. Its step shape suggests allocator pools, and object counts don't move. A 20-minute device soak showed no PSS growth (review report §14). Suggested follow-up: a 60-minute soak with `--verbose` memory breakdown.

**Exit message, soak suite only:** `6 ObjectDB instances were leaked at exit`, all `RefCounted` with reference count 0. The count is the same after a 30-second soak and the 20-minute one, so it doesn't grow with play. Reference count 0 at exit is the signature of coroutine states suspended in an `await` that never resumed when the process quits. The full suites (which don't run the soak loop) exit clean. Status: open, source not pinned down. Next step: bisect the soak cycle (language switch with live HUD / save reload / pause sequence).

The 1-minute soak (`--soak=1`) fails its own `≥ 3 samples` check by design: one cycle takes ≈ 42 s, so use `--soak=3` or more.

The soak ran on the code before two late fixes (S-8 boot-order load, UI-4 touch hover). Both touch startup and theme only; the soak loop doesn't exercise either, and the final suites above include them.

## Method notes

- Tests never touch the player's files: `user://test_save.json`, `user://test_settings.cfg`; perf and QA autoplay use `user://perf_save.json`.
- Commits during Phase 2.1 were gated on the runner printing ` 0 failed`. One early milestone commit (save hardening, `002318c`) slipped through with a failing stress assertion; the next commit (`ad64db1`) replaced that assertion with the slope-based one, and nothing was rewritten in history.
- No assertion was deleted or loosened to make a test pass. Two thresholds changed by design: the S03 take-off window minimum went up (stricter), and the trap stress check moved from absolute counts to least-squares slope over 10 samples (same intent; absolute counts were noisy across Godot's object pools).
