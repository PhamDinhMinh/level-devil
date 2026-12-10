# Phase 3 Test Report

Date 2026-12-09 (real-time run 2026-12-10) · Godot 4.7.2 headless on the development Mac (Apple M2) · runner `tools/run_tests.sh` · report `tests/output/<name>.json` (git-ignored).

The fixed-step and real-time runs are reported separately. A "skipped" test is reported as skipped, not as a pass.

## Runs

| Run | Command | Tests | Checks | Failed | Skipped | Exit messages |
|---|---|---|---|---|---|---|
| **Fixed step** (deterministic, `--fixed-fps 60`) | `tools/run_tests.sh` | 192 | 4,213 | **0** | 1 (`13_soak`, opt-in) | none |
| **Real time** (wall-clock timings meaningful) | `TEST_TIMEOUT=3000 tools/run_tests.sh --realtime` | 192 | 4,213 | **0** | 1 (`13_soak`, opt-in) | Intermittent, headless only: `Parameter "t" is null` (dummy renderer `texture_2d_initialize`) and 1 dummy-texture RID at exit; see the known issue below. Last runs 2026-12-10 on `main` (`fda49c3`), 888 s wall clock, exit 0. Expected engine errors and warnings come only from fault-injection tests (corrupt or unwritable save and settings files, failed v1 migration, save schema v99) |
| **Soak, 60 min real time** | `tools/run_tests.sh --realtime -- --suite=13_soak --soak=60` | 1 | 7 | **0** | — | 4 RefCounted (engine LoadTokens, bounded; see the performance report) |

How the skip shows: without `--soak=N` the soak test records a single check, "SKIPPED (opt-in: --soak=MINUTES)". It is counted in the test total above but is not a gameplay check.

**App icon 1B (2026-12-10):** the change touches only `application/config/icon`, the Android launcher icons and the files in `art/icon/`. No gameplay code changed. Fixed-step and real-time runs both pass: 192 tests, 4,213 checks, 0 failed. On the CPH1933 the app updated with its data kept, and the save still loads.

**Known issue (intermittent, headless only):**

- **What:** some real-time runs print `ERROR: Parameter "t" is null` at `texture_2d_initialize` (dummy renderer) as `14_navigation` starts, and one leaked `DummyTexture` RID at exit.
- **When:**
  - Both runs on `main` (`fda49c3`) printed it. Earlier full runs on the same code did not.
  - It reproduces only when another suite runs first, even the 30 ms `13_soak`, and not on every run.
  - It already happens on `d54b0b5`, before the icon change: 2 of 5 runs of `13_soak,14_navigation`. So it was not introduced by the icon or the merge.
- **Likely source:** the lazily built `GradientTexture2D` scrim and vignette (main menu, map) in the engine's dummy renderer, while the tests open and close screens within a few frames.
- **Impact:** every check passes, and it was not seen on the device (logcat clean).
- **Plan:** tracked in the roadmap's deferred list. Investigate in Phase 4, for example by building the gradients as static images.

The 60-minute soak ran on the code from `ab3a885`. Since then only the PerfTrace mark cap and two tests were added, and both are covered by the fixed-step run.

## Suites (fixed-step run)

| Suite | Tests | Checks | Phase 3 changes |
|---|---|---|---|
| 00_project | 4 | 29 | — |
| 01_physics | 9 | 21 | — |
| 02_routes | 5 | 12 | — |
| 03_traps | 23 | 105 | — |
| 04_death | 6 | 36 | — |
| 05_flow | 12 | 62 | — |
| 06_services | 19 | 146 | `SettingsPanel` → `SettingsScreen`; internal `meta/` keys are not controls |
| 07_input_edge | 2 | 2 | — |
| 08_flat_ui | 8 | 317 | Includes the no-visible-focus-ring checks |
| 09_lifecycle | 8 | 53 | — |
| 10_trap_stress | 5 | 70 | — |
| 11_save_faults | 19 | 119 | §17: v1 → v2 migration clears v1 best times only; v0 the same; v2 best times untouched |
| 12_runner_modals | 19 | 58 | Pause opens `SettingsScreen` without Reset Progress |
| 13_soak | 1 | 1 | Skipped unless `--soak` |
| **14_navigation** (new) | 14 | 55 | One screen at a time, double-tap guard, hierarchical Back, modal-first Back, launcher debug-only, release can't read autoplay or jump stages, gameplay exit → map of that level, unplayable level never loads, fresh install → Level 001, opening screens never writes the save, 100-cycle stress, threaded-load tokens bounded, **PerfTrace marks bounded** |
| **15_adventure_map** (new) | 25 | 3,054 | Data (10 × 20 nodes, 200 unique levels), hit areas, states from save, overscroll never shows empty background, every node reachable inside the safe area at 6 aspect ratios (4:3 … 22:9), W05 boss inset, arrows never cover gate/boss, auto-focus and recenter, drag/fling/tap, wheel/keys, locked node, chest/gate visual only, card placement never covers node or HUD, card content, Back closes card first, just-completed focus, World Complete, Level Complete → map, reduced motion, open/close cycles, live locale, resize/focus loss, arrows reachable and banner untrimmed |
| **16_meta_settings** (new) | 13 | 73 | Tabs, every control persists to disk, controls preview follows settings, Reset Settings keeps progress, Reset Progress separate and confirmed, Pause hides Reset Progress, locale switch keeps tab, language picker (shipped only, live), first-run answer survives Reset Settings, World Overview from registry and save, VI keys with diacritics, Main Menu live locale and no hard-coded text, **one sound per action (§16)** |
| **Total** | **192** | **4,213** | |

## Navigation coverage after the focus-ring removal

Focus rings are invisible (`StyleBoxEmpty`), but focus still moves. The following tests keep that covered:

- `08_flat_ui::test_no_focus_ring_on_any_control_type`, `test_focus_navigation_still_works_without_ring` (focus moves between dialog buttons with no ring);
- `12_runner_modals::test_focus_stays_in_top_modal`;
- `14_navigation::test_modal_closes_before_screen_back`;
- `15_adventure_map::test_wheel_and_keyboard` (keyboard node selection);
- `16_meta_settings::test_locale_switch_keeps_tab` (focus returns to the current tab after a rebuild).

## Device testing

There are no automated tests on the device. Manual smoke QA on the phone is reported in [PHASE_3_ANDROID_QA.md](PHASE_3_ANDROID_QA.md), and device performance and long sessions in [PHASE_3_PERFORMANCE_REPORT.md](PHASE_3_PERFORMANCE_REPORT.md).

## Assertions

No assertion was removed or loosened in Phase 3. Two fling checks in `test_15::test_drag_pans_and_tap_selects` were rewritten during M2: they now check the drag position before release and that inertia decays within the camera limits. The earlier version measured a wall-clock fling, which is not meaningful under fixed step. Each check still fails on the bug it targets.

## Not covered by automation

- Visual layout on real devices beyond the one phone (screenshots only).
- Audio output quality (only play counts and bus state are checked).
- Gamepad on Android, tablets, RTL locales (none shipped).
