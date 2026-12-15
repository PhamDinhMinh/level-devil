# Batch 02 (Level 006–010) · implementation progress and handoff

Branch `feat/world-01-batch-02`. This file is updated after every level, so the work can move to another machine.
The design source of truth is [BATCH_02_STAGE_MAPPING.md](BATCH_02_STAGE_MAPPING.md). Its "Implementation log"
section lists every change made at implementation.

## Status

| Level | Stages | State | Commits |
|---|---|---|---|
| 006 Moving Platforms | 5 / 5 | Done: validator, bot, `--level=006` regression, OPPO, skip check, Pencil sync. R-ID audit 20 / 20 | 3f0f16e (code + docs), 3d14107 (Pencil) |
| VTC review | — | Done: collapsing-floor cracks removed (engine), 006·2 board seam fixed, rule + checklist + suite 27 test. See [BATCH_02_VTC_REVIEW.md](BATCH_02_VTC_REVIEW.md) | ab118af |
| VTC engine round 2 | — | Done: every trap's trigger→motion wait is silent (`pre_motion_tells` off); 003·4 K1/K2 wobble removed (0.15 s kept); cue at the motion; shared suite 27 wait sweep (23 traps) + per-kind fixtures. See review §11 | 2eaabfd (engine), e992da1 (Pencil) |
| 007 Springs | 5 / 5 | Done: validator 0/0, bot 5/5 (0 deaths), `--level=002-007` 383 tests 0 failed, `--level=007` after fixes 0 real fails (1 flaky count, see log), OPPO in the QA app (LEVEL 007 CLEAR, 0 deaths), skip check, R-ID audit 20 / 20. Fixes: 007·1 A1 spikes x 960–1056, A2 SpringTrap `scoop`; 007·5 A2 spikes on the landing module. Pencil 60.7 synced (.pen waits for Cmd+S) | see git log |
| 008 Teleport Tiles | 5 / 5 | Done: validator 0/0, bot 5/5 (0 deaths), `--level=008` 387 tests 0 failed (also in a clean worktree), skip check, R-ID audit 23 / 23. Fixes: 008·4 rest chunk under the last reform (a held run cleared it), 008·3 A2 6 spikes, 008·5 door tile 42 pt (window). Engine: Teleporter `on: signal`, `free_feet_near`, `can_hurt` for deadly exits, TrapBase `fire_count`, validator warp edges. OPPO: 008·1–2 cleared; 008·3–5 **pending** (phone dropped off adb). Pencil 60.8 synced, **pending Cmd+S** | see git log |
| 009 Size Domes | 5 / 5 | Done: validator 0/0, bot 5/5 (0 deaths), `--level=009` 391 tests 0 failed, Suites 27 / 30 green, skip check, R-ID audit 21 / 21. Engine: BodyDome `crush` / `revert_time` / `reach_rects`, rising `collapse_wave`, wall `hidden_spikes`, per-spring launch in the validator. OPPO and Pencil 60.9 **pending** (phone offline; board after device QA) | see git log |
| 010 Door Games | 5 / 5 | Done: validator 0/0, bot 5/5 (0 deaths), `--level=010` 391 tests 0 failed, Suite 30 35 / 35, skip check, R-ID audit 19 / 19. Engine: MovingExit `hop_arcs` / `hop_times` / `hop_open`, MovingBlock `stand_time`, PuppetDoor `marks`; validator open slide / puppet exit / decoy spring. OPPO and Pencil 60.10 **pending** | see git log |

After 010:
- full fixed regression and Suite 27: **done** (see the Handoff);
- FPS, RAM and trap lifecycle on the device: **pending** (phone offline);
- release APK via `adb install -r` (keep the save): **built, install pending**;
- report in `docs/`: [BATCH_02_QA_REPORT.md](BATCH_02_QA_REPORT.md) (device sections pending).

Then **stop at the Gameplay Review Gate**: the owner plays all 25 stages. No merge to main and no Level 011+.

## Per-level checklist

1. Spec in `tools/levels/batch02/lNNN.py`, then `python3 -I tools/levels/build_batch01.py N`.
2. Validator: `godot --headless --path . res://tools/levels/validate_levels.tscn`. It must show 0 errors and 0
   warnings.
3. Regression: `tools/run_tests.sh -- --level=NNN --out=lNNN`.
4. Device play, in the **QA app only**: `tools/android/qa_app.py`. The procedure is in
   [ANDROID_BUILD_GUIDE.md](ANDROID_BUILD_GUIDE.md).
5. Skip check.
6. Log the fixes in the mapping doc's Implementation log, with an R-ID audit.
7. Sync the Pencil board. The owner saves with Cmd+S, then the `.pen` gets its own commit.
8. Commit as the repo identity, with no AI attribution, then push.

## Working notes (solution bot and routes)

- `to X` picks its direction when it starts. If Nib is already past X, the bot walks back. Use `hop`, or
  `jump N` then `dir 0`, and take off past each landing. A landing slides ≈ 25 pt after `dir 0`.
- Added spikes that pop after a landing must sit on the landing module. A running Nib is still over the next
  module when they pop, so he could never outrun them.
- A chase must not be slower than the run (244 pt/s), or the validator warns `CHASE_SLOW`.
- Every tag must come from the GameplayTags vocabulary, or the validator reports `TAG_UNKNOWN`.
- QaPlay script files take one step per line; pipe-joined scripts crash `QaPlay.compile`. A 1.5 % time stretch
  can be needed on the device.
- Headless Godot runs restart the adb server: reconnect with `adb connect <device>`.
- VTC: no picture or sound change before a hidden trap moves. Every `shake_time`, `wobble_time`, blink or
  `twitch_time` is an invisible delay. A new trap kind with a wait overrides `pre_motion_time()`, uses
  `_wobble_or_wait` / `_announce_*`, and adds a fixture to suite 27's `_kind_fixtures()`. Check device
  frames by eye, as well as suite 27.

## Handoff (2026-12-15: all 25 stages built; blocked on the device)

State: Levels 006–010 are committed and pushed (25 / 25 stages). Headless end-of-batch QA is green:
`--level=001-010` 395 tests, 9965 checks, 0 failed (Suite 27 7 / 7, Suite 30 35 / 35); validator 10 levels /
50 stages, 0 / 0. A 005·3 regression caused by 008's `fire_count` was found and fixed in the 009 commit.
Report: [BATCH_02_QA_REPORT.md](BATCH_02_QA_REPORT.md).

**Blocker:** the OPPO (192.168.52.140:5555) refuses adb since the 008 session ("Use USB to" dialog). The owner
must re-enable wireless debugging (or plug in USB).

Resume order once the phone is back:
1. `adb connect 192.168.52.140:5555`; QA app replays (`tools/android/qa_app.py`, QA package only): 008·3–5,
   009·1–5, 010·1–5. One step per line in QaPlay scripts; allow a 1.5 % time stretch.
2. FPS / RAM / trap lifecycle on the device for 006–010.
3. Back up the main save, then `adb install -r build/level-devil-2-b02-release-signed.apk` (already built from
   the 010 commit: `--export-release`, arm64, signed with the editor debug key, certificate `778994c6…`, so the
   save is kept; not committed). Rebuild it if the code changes.
4. Pencil boards 60.9 and 60.10: sync to the built stages; then the owner presses Cmd+S for all pending boards
   (60.7, 60.8, 60.9, 60.10) and the `.pen` gets its own commit.
5. Fill the device sections of the QA report; open the game and stop at the **Gameplay Review Gate**.

Working gotchas:
- Bot `launched` also matches a bounce that is still rising: put a `wait` before it.
- Bot `aim X` steers onto a spring the player can see (used in 007·5).
- zsh `noclobber`: write scratch files with `>|`.
- Headless Godot restarts the adb server: `adb connect 192.168.52.140:5555` afterwards.
