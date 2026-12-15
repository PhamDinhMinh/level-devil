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
- full fixed regression and Suite 27;
- FPS, RAM and trap lifecycle;
- release APK via `adb install -r` (keep the save);
- report in `docs/`.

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

## Handoff (paused 2026-12-15, account switch)

State: Level 007 built and passing locally but **not committed** (see the 007 row). Uncommitted files:
`core/traps/trap_base.gd`, `core/validation/solution_bot.gd`, `core/validation/stage_geometry.gd`,
`traps/spring_trap.gd`, `tools/levels/build_batch01.py`, `tests/suites/test_19_gameplay_bot.gd`,
`tests/suites/test_30_batch02_components.gd`, `tools/levels/batch02/l007.py`, `data/levels/l007.tres`,
`scenes/stages/l007/`.

Resume order:
1. `tools/run_tests.sh -- --level=NNN --out=X` for 002 to 007 (the run was interrupted); validator.
2. Mapping doc "Implementation log" for Level 007 + R-ID audit (22 RETAINED / 10 ADDED).
3. OPPO play in the QA app only (`tools/android/qa_app.py`), skip check.
4. Pencil board 60.7 sync (owner presses Cmd+S; `.pen` gets its own commit), then commit + push.
5. Level 008–010 the same way; then the final regression, perf, release APK (`adb install -r`), report,
   and stop at the Gameplay Review Gate.

Level 007 implementation notes (log these in the mapping doc):
- 007·1: the shelf bounce lands straight on F1; the hood is not tagged low_ceiling (a jump clears it by
  60 pt); a held run stops against the shelf spring, so `naive_dies` is false.
- 007·2: R3 zone is y 288–432 (a jump or a bounce over pit 3, not a walking drop); R4/A2 re-arm uses the
  new `rearm_with` on Pit3's `bounced`.
- 007·3: the solo spring stops at x 984; SpringTrap edge slop fix (a pad sliding away carried Nib on
  its corner without launching).
- 007·4: carpet chain delays include the 0.5 s start (a chain counts from the source's TRIGGERED).
- 007·5: in P-S2 the bounce cycle is 0.8 s, so the shifts come just after contacts 2–4 (times kept).

Working gotchas:
- Bot `launched` also matches a bounce that is still rising: put a `wait` before it.
- Bot `aim X` steers onto a spring the player can see (used in 007·5).
- zsh `noclobber`: write scratch files with `>|`.
- Headless Godot restarts the adb server: `adb connect 192.168.52.140:5555` afterwards.
