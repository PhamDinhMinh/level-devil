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
| 007 Springs | 0 / 5 | Next. Engine work in progress, not committed: `fire_signal`, `spring_rects`, `approach_require` | — |
| 008 Teleport Tiles | 0 / 5 | Planned. Engine: Teleporter signal step (008·5) | — |
| 009 Size Domes | 0 / 5 | Planned. Engine: BodyDome shrink time (009·4) | — |
| 010 Door Games | 0 / 5 | Planned. Engine: stand-timer pads (010·2) | — |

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
