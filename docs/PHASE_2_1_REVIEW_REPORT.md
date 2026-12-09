# Phase 2.1 Review Report — Code Review, Gameplay Polish & Flat UI

Date 2026-12-09 · Godot 4.7.2 (Compatibility) · branch `feat/godot-core-prototype` (not merged).
Platforms: macOS (Apple M2) for the automated suites; **one Android phone (OPPO CPH1933, Android 11, debug APK)** for smoke, cold-start, soak and visual checks.

Scope kept: no Phase 3 work, no map runtime, no Level 002+, no emulator, no ads/IAP/analytics. Nothing was rewritten; every change is a targeted fix on the Phase 2 code.

## Classification key

| Label | Meaning |
|---|---|
| **Confirmed bug → Fixed** | Reproduced on the old code by a test or on the device, then fixed. The regression test fails on the old code and passes now |
| **Potential risk → Fixed** | Found by reading code; no failure observed, but the failure path is real. Fixed and covered by a fault-injection test |
| **Not reproducible** | Suspected, tested, behaved correctly on the old code. Test kept as a guard |
| **Deferred** | Real, known, not fixed in this phase (reason given) |

## Findings

### §3 Flat UI (high priority)

| # | Finding | Class | Fix / evidence |
|---|---|---|---|
| UI-1 | Buttons had a darker bottom base (bevel "lip"), the pressed state moved the content down 3 pt, and panels had a drop shadow. The brief asks for flat buttons | Confirmed (design change) → Fixed | `ui/theme/ui_theme.gd`: one flat StyleBox per state, same content margins in every state (no shift), pressed = background darkened 14 %, hover lightened 8 %, focus = 2 pt outline ring (`expand_margin` 3) drawn over the button, disabled = background blended 65 % to surface + text at 45 % alpha. Panel shadow removed. HUD stage pips lost their dark base strip. Tests `08_flat_ui` (5). Rules: [FLAT_UI_GUIDELINES.md](FLAT_UI_GUIDELINES.md) |
| UI-2 | Pencil components still had the base/shadow | Fixed | Btn/Primary, Secondary, Danger, Success, IconBtn: stroke 0. Shadow removed from Panel, Knobs, Level Card, 7 dialogs, 10 node badges. Map chests keep their shadow (map artwork, not UI). Screenshots: `docs/screenshots/phase-2-1/pencil/` |
| UI-4 | **Found on the device:** after a tap, the button kept its lighter hover fill (touch-to-mouse emulation leaves the pointer "hovering"), e.g. Settings stayed highlighted after Back closed the Settings panel | Confirmed → Fixed | On touch builds (`OS.has_feature("mobile")`) hover = normal; pressed and focus unchanged; desktop keeps hover. `test_touch_theme_has_no_sticky_hover`. Re-checked on the phone (captures 24 and 44) |
| UI-3 | Before/after Godot screenshots | Done | `docs/screenshots/phase-2-1/before/` and `after/` (10 screens each, desktop capture taken before the switch to device-only QA), plus device captures in `device/` |

### §4 Player animation lifecycle

| # | Finding | Class | Fix / evidence |
|---|---|---|---|
| P-1 | Restart during the door fade left the player at alpha 0.2 on the new attempt (the old `await tween.finished` resumed later and the tween was never killed) | Confirmed → Fixed | Player owns one `_anim_tween`; `_begin_sequence()` kills it and bumps `_seq`; callbacks check `_seq`. `test_restart_during_enter_door` |
| P-2 | Restart during the death burst left burst particles on screen | Confirmed → Fixed | `Stage.reset_stage()` frees `DeathBurst` children and clears shake/camera offset. `test_restart_during_death_burst` |
| P-3 | Restart kept facing / `flip_h` and the landing squash timer | Confirmed → Fixed | `_clear_motion()`. `test_restart_resets_facing_and_landing` |
| P-4 | Restart during respawn materialise | Not reproducible (old code already safe) | Guard test `test_restart_during_respawn` |
| P-5 | Scene freed during the door animation → stale signal | Fixed by P-1 design | `test_scene_freed_during_door_no_stale_signal`; 50 restarts mid-sequence leave 0 tweens |

### §5 Trap engine Tween lifecycle

| # | Finding | Class | Fix / evidence |
|---|---|---|---|
| T-1 | A cyclic trap never reset kept every finished Tween in its tracked list. Hidden Spikes, 1,000 cycles on the old code: 3,999 Tween refs, +3,793 objects, ≈ 2.3 KB per cycle | Confirmed → Fixed. **Retention, not a leak**: everything was released on the next reset | `_tween()` prunes finished tweens. After: tracked ≤ 2, object slope < 0.25 / cycle, memory slope < 1 KB / cycle, nodes flat, connection counts unchanged. `10_trap_stress` (5 tests). Details in [TRAP_ENGINE_ARCHITECTURE.md](TRAP_ENGINE_ARCHITECTURE.md) |
| T-2 | A disabled trap's zones were re-armed by `reset()` | Potential risk → Fixed | `z.armed = enabled` after `rearm()`. `test_disabled_trap_after_reset` |

### §6 Save hardening

All tests use `user://test_save.json`; perf runs use `user://perf_save.json`. The player's save was never touched.

| # | Finding | Class | Fix / evidence |
|---|---|---|---|
| S-1 | If the final rename failed, the main save had already been removed. A crash at that moment lost all progress | Potential risk → Fixed | Write temp → read back and verify → copy main to `.bak` via `.bak.tmp` → rename temp over main. Main is never deleted first. `test_fault_rename`, `test_crash_after_temp_before_rename` |
| S-2 | A failed `complete_stage` save cleared the dirty flag, so the progress was never retried | Potential risk → Fixed | `_fail()` keeps data dirty and emits `save_failed`; next checkpoint retries. `test_fault_temp_open`, `test_fault_temp_short_write`, `test_real_storage_failure_temp_is_directory` |
| S-3 | Backup copy errors were ignored | Potential risk → Fixed | Checked; `last_backup_ok` exposed. `test_fault_backup_copy` |
| S-4 | Load order and recovery | Hardened | main → leftover `.tmp` (if valid) → `.bak` → defaults; stale temps removed. `test_main_corrupt_backup_ok`, `test_backup_corrupt_main_ok`, `test_crash_during_save_partial_temp` |
| S-5 | A save from a newer build would be "migrated" down and overwritten | Potential risk → Fixed | Future schema → read-only session, file untouched. `test_future_schema_not_downgraded` |
| S-6 | Migration ran in place; a failure could corrupt progress | Potential risk → Fixed | Schema v2. Migration works on a copy, keeps a one-time `save.json.v1` copy, returns to read-only on failure. `test_migration_v1_to_v2_keeps_original`, `test_migration_failure_keeps_progress` |
| S-8 | **Found on the device:** SaveService (autoload 5) validated the save before WorldRegistry (autoload 6) had loaded its worlds, so the known level count was 0 and every level entry was dropped at app start. The launcher showed "deaths 0" while `save.json` held 57; the next save would have overwritten the file. Introduced by the Phase 2.1 validation (S-7) and missed by tests that call `load_save()` after boot | Confirmed bug (regression from S-7) → Fixed | `WorldRegistry.total_levels()` loads the worlds on demand; `_max_levels()` treats an unknown count (≤ 0) as the 200-level fallback and never drops levels. Test `test_load_before_registry_ready_keeps_progress` reproduces the boot state. Re-checked on the phone: launcher shows deaths 57 from the file |
| S-7 | Inconsistent data (completed without 5 stages, `current_level` below progress, duplicate chests) | Fixed | `_validate()` repairs and counts `validation_fixes`. `test_inconsistent_data_repaired`, `test_current_level_never_below_progress`. The Phase 2 test `06_services.save_wrong_types` was adjusted: its type checks moved to level 2 and it now expects `current_level` 2, because the new validation derives `current_level` from the completed chain. No assertion was removed |

### §7 Level runner

| # | Finding | Class | Fix / evidence |
|---|---|---|---|
| R-1 | Esc / Back with Settings open over Pause unpaused the game behind the modal | Confirmed → Fixed | Modal stack in `LevelRunner`; Back/Esc closes the top modal first. `test_back_closes_settings_over_pause_first`, `test_esc_closes_confirm_over_pause_first`, `test_resume_closes_stacked_modals`, `test_focus_stays_in_top_modal`, `test_pause_is_not_stacked_twice` |
| R-2 | Android Back quit the app (reproduced on the phone) | Confirmed → Fixed | `quit_on_go_back = false`; Back → `handle_back()`: in game it pauses / closes the top modal; on the launcher it closes the top panel, then quits through `Game.quit_game()` (flushes the save). Re-checked on the phone |
| R-3 | R / restart during Level Complete unfroze the player | Confirmed → Fixed | Restart blocked while a modal is open or the level is done. `test_restart_blocked_behind_modals_and_level_complete`, `test_level_complete_locks_player` |
| R-4 | Focus loss during a stage transition never paused | Confirmed → Fixed | Pause request deferred and applied in `_end_transition()`. `test_focus_loss_during_transition_pauses_after`, `test_back_during_transition_pauses_after` |
| R-5 | The player could move ≈ 29 pt during the fade-in of the next stage | Confirmed → Fixed | New stage's player has input off until the transition ends. `test_no_control_during_transition` |
| R-6 | Duplicate `stage_cleared` / level completion | Not reproducible in play; guarded | Stale or repeated clears ignored; `complete_stage` returns false on a repeat and saves once. `test_duplicate_stage_clear_counted_once`, `test_duplicate_level_completion_once`, `test_duplicate_stage_completion_saves_once` |

### §8 Playtime / Best Time

| # | Finding | Class | Fix / evidence |
|---|---|---|---|
| B-1 | Best time was wall clock from level start: a 5 s pause added 5 s; after a resume only Stage 5 was counted (10,243 ms for a full level) | Confirmed → Fixed | **Rule:** active time = physics time while the level is running, deaths and respawns included; pause, settings, confirm, stage transitions and Level Complete excluded. Stored per level as `run_ms` at every checkpoint and on app pause/close, so a resumed run continues its clock. A best time is recorded only for a run that started at Stage 1 (`run_valid`); debug stage jumps never set one. Replay starts a new run and only improves the best. Tests: `test_run_time_excludes_pause_and_settings`, `test_run_time_counts_deaths_excludes_transition`, `test_resume_mid_level_continues_time_and_best_time`, `test_replay_starts_new_run_and_only_improves_best`, `test_debug_stage_jump_gives_no_best_time` |
| B-2 | Migration of old best times | Safe for progress; known limitation for old times | v1→v2 keeps `best_time_ms` as stored (`test_migration_v1_to_v2_keeps_original`) and keeps the original file as `save.json.v1`. In-progress levels get `run_ms` 0 and `run_valid` false, so a half-finished v1 run can't produce a best time. **Limitation:** a v1 best time was wall clock, so it can be too high (pauses) or too low (the resume bug), and a too-low value would block new records. Accepted because no build with v1 saves was ever released; if one had been, the right fix is to clear v1 best times during migration |

### §9 Stage 03 take-off window

| Finding | Class | Fix / evidence |
|---|---|---|
| Measured take-off window onto the one-way platform was 14 pt (x 269–282), too tight for a teaching stage | Confirmed → Fixed | Platform moved 360,216 → **348,228** (12 left, 12 lower), width 144 kept so the two 72-pt art tiles match the collider (a 156-wide attempt drew 216 pt of art over a 156 pt collider; reverted, guard test added). Measured: full-speed **244–282 (39 pt)**, stop-and-jump **248–282 (36 pt)**, turn-and-jump only from 2 positions (physics of reversing). Short hops still die on the hidden spikes, so the trap still teaches. Pencil board 31 updated. See [LEVEL_001_DESIGN.md](LEVEL_001_DESIGN.md) |

### §10 Pencil

| Finding | Class | Result |
|---|---|---|
| Stage boards 29–33 didn't match Godot geometry (S02 trigger band, S03 platforms, S04 P2 x, S05 fake trigger and spring pad) | Confirmed → Fixed | Previews, tech layouts and state frames synced; each tech layout has an "Intended route (bot trajectory)" path recorded from Godot. No boards duplicated |
| Flat UI across the 36 boards | Fixed | See UI-2. 19 intentional clips (settings scroll list, node glows) left as designed |
| **Pencil file not yet saved to disk** | Open (needs the user) | The Pencil app holds the changes in memory. Press **Cmd+S** in Pencil with `design/level-devil.pen` open; then it can be committed |

### §11 Cold start (device, evidence first)

Instrumentation: `autoload/perf_trace.gd` (first autoload) records marks, spans and per-frame times; 10 cold starts per variant on the phone (`am start -W` + an autoplay that clears Stage 1 and enters Stage 2). Raw data: `docs/perf/coldstart_before/`, `docs/perf/coldstart_after/`; aggregation script `tools/perf_aggregate.py`.

| Measure (median of 10) | Before | After |
|---|---|---|
| `am start` TotalTime | 1,521 ms | 1,544 ms (one outlier run at 2,147 ms; min 1,490) |
| Process start → first autoload `_init` | 1,049 ms | 1,042 ms |
| Autoload `_init` → boot scene (engine script/resource load) | 536 ms | 515 ms |
| Theme / fonts / save | 20 / 18 / 9 ms | same |
| Launcher ready → first frame | 42 ms | 54 ms |
| Stage 1 load on Play | 40 ms | **0 ms** (warmed on the launcher) |
| Stage 2 load in transition | 38 ms | **0.1 ms** (warmed during Stage 1) |
| Frame p99 over the run | 48.4 ms | **24.2 ms** |
| Average FPS over the run | 57.8 | 58.3 |
| Worst frame (frame 1, launcher build) | 156 ms | 165 ms (unchanged, see below) |

Conclusions:

- About 1.5 s of the start is the Android/Godot engine before project code runs (≈ 1.05 s to the first autoload plus ≈ 0.5 s of engine loading between autoloads and the boot scene). Project autoloads total ≈ 55 ms. There is nothing project-side to optimise there.
- The visible hitches were the stage loads (64 ms frame on Play, 48 ms in the transition). Fixed by a threaded `ResourceLoader.load_threaded_request` warm-up of only the **next** stage (launcher warms the level scene and the resume stage; each stage warms the following one). No bulk preloading of levels.
- The frame-1 launcher build (~160 ms) is the first draw behind the splash; it is not a gameplay hitch. Deferred.
- The 583 ms frame seen once on macOS in Phase 2 was not re-measured: windowed runs on the Mac were dropped at the user's request; the device data above replaces it.
- Debug APK only. These are not release-build or multi-device numbers.

### §12 Long session and exit warnings

| Finding | Class | Fix / evidence |
|---|---|---|
| "N resources still in use / RID leaked at exit" (fonts, shaped text, theme) and leftover audio playbacks | Confirmed → Fixed | Font cache moved from a static var to `Game.font_cache`; `Game._exit_tree` clears root theme, fallback font and default theme; `Audio.shutdown()` stops players and drops streams; `Game.quit_game()` flushes, shuts audio, waits 120 ms real time, then quits (WM close request routed there; `auto_accept_quit = false`). Every suite run now exits with **no** leak messages |
| 20-minute soak, Mac headless real time (29 full Level 001 runs, 116 deaths, 174 restarts, 87 Pause→Settings→Confirm sequences, 58 language switches, 29 save reloads) | Passed; one **potential risk** | Nodes 20, objects 1,717, resources 87, orphans 0: identical in all 29 samples. Static memory 33.68 → 34.34 MB (0.025 MB per run, mostly two steps): not a confirmed leak; follow-up 60-min soak suggested. See [REGRESSION_TEST_REPORT.md](REGRESSION_TEST_REPORT.md) |
| 20-minute soak, Android phone | Passed | See the device section below |
| The runner's 900 s `timeout` killed the first soak at 14.7 min | Test tooling | Re-run with `TEST_TIMEOUT=1700`; documented |
| A `static var` added to `UiTheme` during 2.1 (touch hover flag) brought the exit warnings back (9 ObjectDB, 1 resource: `ui_theme.gd`) | Confirmed → Fixed before commit | Replaced by a `build(code, touch)` parameter; exits clean again |

### §14 Visual QA (Android phone, 1600 × 720, 20:9)

Captures: `docs/screenshots/phase-2-1/device/` (23 PNG, taken with `adb exec-out screencap`, input with `adb shell input`). No windows were opened on the Mac.

| Screen | File | Result |
|---|---|---|
| Launcher EN / VI | `01`, `02` | Flat buttons, Vietnamese in Noto Sans with full diacritics |
| Stage 01–05 with HUD | `11`–`15` | All stages render; HUD inside the safe area; Stage 03 platform art at the new position matches the collider |
| Restart (HUD) | `20`, `21` | Pressed tint, player back at spawn, no leftover pose |
| Pause EN / VI | `22`, `28` | Focus ring on Resume, flat buttons |
| Settings EN / VI | `23`, `29` | Close button focused; scroll list |
| Back over Settings → Pause → Back → game | `24`, `27` | Closes one modal per Back, then resumes. No sticky hover after the UI-4 fix |
| Confirm exit EN / VI, Stay | `25`, `30`, `26` | Focus on Stay |
| Level Complete | `40` | Debug flag shortcut (`perf_autoplay` = `complete`: Stage 5 is started and cleared through the normal `cleared` signal, on the perf save). Time 0:01 is the active time from the Stage 5 start; no best time recorded (not a full run) |
| Coming Soon (NEXT) → Back | `41`, `42` | Back returns to the launcher |
| Launcher: Settings → Back → Back | `43`, `44` | First Back closes Settings, second quits the app (process gone, save intact: deaths 57, `current_level` 1) |

**Aspect ratios:** only 20:9 was checked on the device. `adb shell wm size` is blocked on this OPPO phone (`WRITE_SECURE_SETTINGS`), so 16:9, 19.5:9, 21:9 and 4:3 rely on the automated `hud_layout_aspects` test (every HUD element inside the safe rect, no overlaps), not on device captures.

### Android device smoke (CPH1933, debug APK)

| Check | Result |
|---|---|
| Install / launch | OK, landscape |
| Android Back | Fixed (R-2); verified in game, in panels and on the launcher |
| 20-minute UI soak (`adb` loop: run into the pit, jumps, HUD restart, Pause → Settings → Back → Back, every 4th loop Exit → Confirm → language switch → Stage 1) | 56 loops in 20.3 min, 57 deaths; **same process the whole time**, no FATAL / SIGSEGV / ANR / SCRIPT ERROR in logcat; game responsive at the end |
| Memory during the soak (`dumpsys meminfo`, every 30 s for the last 12.5 min) | Total PSS 188 → 177 MB (min 172.8, max 192.8), native heap 61.7–63.8 MB flat, graphics 42.4 → 32.7 MB (one drop, then flat). No upward trend. The first 7.5 minutes have no memory samples: the soak script's own sampler parsed the wrong `dumpsys` column, which was caught and replaced by a separate sampler |
| Save on device storage | Survives app restarts; boot-order bug S-8 found and fixed here |

Scope: one phone, debug build. This is a smoke test, not an Android performance or compatibility claim.

## Tests

| Run | Tests | Checks | Failed | Exit |
|---|---|---|---|---|
| Baseline (start of 2.1) | 77 | 398 | 0 | leak warnings |
| Final fixed-step | **135** | **1,030** | **0** (1 opt-in soak check recorded as SKIPPED) | clean |
| Final real time (14.4 min) | **135** | **1,030** | **0** | clean |
| Soak 20 min | 1 | 7 | 0 | 6 suspended-coroutine objects (open, see regression report) |

No assertion was removed or loosened to pass. Changed by design: S03 window minimum raised to 30 pt (stricter); the trap stress test judges trends by slope instead of absolute counts; `save_wrong_types` adjusted to the new `current_level` rule (S-7).

Full detail: [REGRESSION_TEST_REPORT.md](REGRESSION_TEST_REPORT.md).

## Deferred / open

| Item | Why |
|---|---|
| Pencil Cmd+S and commit of `design/level-devil.pen` | Needs the user to save in the Pencil app |
| Frame-1 launcher build (~160 ms) on device | Behind the splash, not gameplay; would need a lighter first screen (Phase 3 main menu) |
| Release-build and multi-device Android performance | One debug device only; no Android performance claim is made |
| Human playtest of difficulty (especially Stage 03 after the change) | Needs people |
| Turn-and-jump onto S03 platform works from only 2 positions | Physics of velocity reversal; documented, not a bug |
| Soak static memory +0.025 MB per Level 001 run | Potential risk, not a confirmed leak (objects/nodes flat; device PSS didn't grow). Needs a 60-min soak |
| Soak suite exit: 6 `RefCounted` at ref count 0 | Constant, doesn't grow; likely suspended test coroutines. Source not pinned down |
| Aspect ratios other than 20:9 on device | `wm size` blocked on this phone; covered only by the automated layout test |

## Commits (Phase 2.1)

| Commit | Milestone |
|---|---|
| `28a69e9` | Flat UI theme |
| `6e81a48` | Player tween lifecycle |
| `c190f8f` | Android ETC2/ASTC import |
| `458c066` | Trap tween pruning |
| `002318c` | Save hardening, schema v2 |
| `ad64db1` | Stress test judged by slope |
| `5f21e91` | Runner modals, Back, locks, active run time |
| `f028103`, `52d44ff` | Stage 03 take-off window |
| `89898f0` | Clean shutdown |
| `b6ab6a9` | Startup instrumentation and next-stage warm-up |
| `477fada` | Save loads before WorldRegistry (S-8, found on device) |
| `224b316` | No sticky hover on touch (UI-4, found on device) |
| `3c9845f` | Soak suite, device QA shortcut |
| `1e4a10a` | Pencil file (flat UI, boards 29–33) |
| `523738b` | Docs and screenshots |
