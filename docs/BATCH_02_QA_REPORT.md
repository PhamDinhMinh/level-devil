# Batch 02 (Level 006–010) · end-of-batch QA report

Branch `feat/world-01-batch-02`, 2026-12-15. Not merged to main. The design and the per-level implementation logs
are in [BATCH_02_STAGE_MAPPING.md](BATCH_02_STAGE_MAPPING.md); progress and handoff are in
[BATCH_02_PROGRESS.md](BATCH_02_PROGRESS.md).

## Summary

| Item | Result |
|---|---|
| Stages built | 25 / 25 (006–010 × 5) |
| RETAINED / ADDED present | 006 20 / 10 · 007 20 / 10 · 008 23 / 10 · 009 21 / 10 · 010 19 / 11 |
| Validator | 10 levels, 50 stages, 0 errors, 0 warnings |
| Fixed-step regression `--level=001-010` | 395 tests, 9965 checks, 0 failed, 5 skipped (filter / realtime-only) |
| Suite 27 (trap look, VTC wait sweep) | 7 / 7 |
| Suite 30 (batch 02 components) | 35 / 35 |
| Solution bot | 25 / 25 stages clear with 0 deaths; restart, death reset and soak green |
| Frozen Level 001–005 | unchanged behaviour (a 005·3 regression from 008's `fire_count` was found and fixed) |
| OPPO replays (QA app) | 006, 007 and 008·1–2 cleared; 008·3–5, 009, 010 **pending** (phone offline) |
| FPS / RAM on the device | **pending** (phone offline) |
| Release APK | built and signed (`build/level-devil-2-b02-release-signed.apk`, not committed); `adb install -r` **pending** |
| Pencil boards | 60.7–60.10: 60.7 and 60.8 synced, 60.9 and 60.10 **pending**; the `.pen` waits for the owner's Cmd+S |

## Narrowest take-off windows (fixed step)

| Level | ·1 | ·2 | ·3 | ·4 | ·5 |
|---|---|---|---|---|---|
| 009 | 8 f | 8 f | 18 f | 16 f | 16 f |
| 010 | 7 f | 8 f | 9 f | 9 f | 9 f (frame windows) |

Every window meets its tier floor (D4 7 f, D5 6 f, D6 5 f). Levels 006–008: see their implementation logs.

## Issues found and fixed in this pass

- **005·3 regression (frozen level).** TrapBase `fire_count` (008) made a chained trap follow only the first
  emission; 005·3 R4 counts three of R1's fires, so the late row never came. Default 1 follows every emission
  again; only n > 1 picks the n-th. Covered by suite 21.
- **010·2 sink wave.** The plan's 0.45 s per pad could not be run (168 pt pitch, 244 pt/s run); 0.62 s per pad.
- **010·1 sets.** 3-tooth sets left a 4 f take-off, under the D5 floor; 2-tooth sets with 72 pt islands.
- **010·3 skip.** Steering in the drop skipped `Land`; a terrain lip closes it.
- Full list per level: the mapping doc's implementation logs.

## Device QA (pending)

To fill once the phone is back on adb:
- QA app replays: 008·3–5, 009·1–5, 010·1–5 (clear, deaths, any visible pre-motion tell);
- FPS (p50 / p95 / slow frames) and RAM per level 006–010; trap lifecycle (node count flat across restarts);
- release install with `adb install -r` after a save backup; the save must match the backup.

## Gameplay Review Gate

After the device QA, the game is opened on the OPPO and work stops for the owner to play all 25 stages.
