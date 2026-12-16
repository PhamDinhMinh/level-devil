# Batch 02 (Level 006–010) · end-of-batch QA report

Branch `feat/world-01-batch-02`, 2026-12-15 to 2026-12-16. **Accepted by the user 2026-12-16; merged into `main`, tag `phase-4.2-complete`.** The design and the per-level implementation logs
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
| OPPO replays (QA app) | 25 / 25 stages cleared (006, 007, 008·1–2 on 2026-12-15; 008·3–010·5 on 2026-12-16) |
| FPS / RAM on the device | 25 / 25 by the debug `r3 6-10` autoplay in the QA app: avg 58.2–59.6 FPS, p95 ≤ 18.9 ms, PSS flat ≈ 182–188 MB |
| Release APK | rebuilt and signed 2026-12-16 (`build/level-devil-2-b02-release-signed.apk`, not committed); installed with `adb install -r`, save kept |
| Pencil boards | 60.6–60.10 synced to the built stages; 60.9 geometry rebuilt 2026-12-16 (owner's Cmd+S, own commit) |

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

## Device QA (OPPO CPH1933, Android 11, 2026-12-16)

All automated runs are in the QA app `dev.internal.leveldevil2.qa` (own save, seeded with `qa_app.py seed`);
the main app was touched only by the release install.

### QA app replays (QaPlay, open-loop, keys from `trace_solution --inputs=1`)

| Stages | Result | Notes |
|---|---|---|
| 008·3, 008·4, 008·5 | cleared, 0 deaths | "LEVEL 008 CLEAR" 0 deaths on the 008·5 seed |
| 009·1–5 | cleared in one run, 0 deaths | "LEVEL 009 CLEAR" 0 deaths, 1:55 |
| 010·1 | cleared | open-loop timing drift: died at the third set (≈ 2.2 s) unstretched and at +1.5 %; cleared with waits +2.2 % |
| 010·2 | cleared | cleared unstretched, +0.8 % and +1.5 %; +2.2 % died |
| 010·3 | cleared | unstretched |
| 010·4 | cleared | +0.8 % (unstretched and +1.5 % fell short) |
| 010·5 | cleared, 0 deaths | "LEVEL 010 CLEAR" (Level 011 shows "Coming soon") |

The failed attempts are replay timing, not stage faults: the same scripts clear headless with 0 deaths and the
bot clears 25 / 25 on the device (below). Each 010 stage was replayed from a fresh seed of that stage.
VTC: frames checked by eye (008·3, 009·2, 010·1): the waiting 009·2 platform, the 009·2 start floor and the 010·1
pop spikes look like plain terrain until they move; no crack, flicker or early cue was seen.

### Performance and trap lifecycle (debug `r3 6-10` autoplay, QA app, perf save)

The R3 perf pass now takes a level range (flag file `r3 6-10`, debug builds only; the earlier levels are unlocked
on the perf save, which is wiped on every autoplay). Every stage is played by its SolutionBot route.

| Stage | FPS | p50 ms | p95 ms | p99 ms | max ms | slow | static MB | nodes |
|---|---|---|---|---|---|---|---|---|
| 006·1 | 58.2 | 16.65 | 18.24 | 20.5 | 205.9 | 2 | 47.9 | 317 |
| 006·2 | 58.9 | 16.68 | 18.57 | 22.9 | 67.5 | 2 | 48.5 | 395 |
| 006·3 | 59.6 | 16.68 | 18.16 | 19.5 | 60.0 | 2 | 48.0 | 193 |
| 006·4 | 59.5 | 16.69 | 18.27 | 19.2 | 65.8 | 1 | 48.4 | 317 |
| 006·5 | 59.0 | 16.74 | 18.77 | 20.0 | 103.0 | 1 | 49.4 | 339 |
| 007·1 | 58.3 | 16.69 | 18.09 | 23.5 | 119.3 | 2 | 49.0 | 271 |
| 007·2 | 59.3 | 16.69 | 18.55 | 19.5 | 70.6 | 2 | 48.9 | 216 |
| 007·3 | 59.5 | 16.66 | 17.88 | 19.6 | 64.4 | 1 | 49.1 | 303 |
| 007·4 | 59.5 | 16.67 | 18.17 | 19.0 | 73.1 | 1 | 49.5 | 416 |
| 007·5 | 59.1 | 16.71 | 18.16 | 19.1 | 99.0 | 1 | 49.3 | 294 |
| 008·1 | 58.4 | 16.61 | 17.98 | 20.0 | 98.3 | 2 | 49.1 | 261 |
| 008·2 | 59.5 | 16.68 | 18.09 | 18.8 | 60.1 | 2 | 49.3 | 325 |
| 008·3 | 59.6 | 16.69 | 18.45 | 19.9 | 54.6 | 2 | 48.9 | 177 |
| 008·4 | 59.6 | 16.69 | 18.31 | 20.5 | 49.0 | 1 | 49.5 | 375 |
| 008·5 | 59.3 | 16.69 | 18.14 | 19.2 | 93.5 | 1 | 49.6 | 355 |
| 009·1 | 58.4 | 16.70 | 17.97 | 51.4 | 90.4 | 3 | 48.8 | 136 |
| 009·2 | 59.6 | 16.72 | 18.27 | 19.3 | 60.9 | 1 | 49.4 | 307 |
| 009·3 | 59.5 | 16.67 | 18.82 | 20.3 | 66.7 | 2 | 48.8 | 115 |
| 009·4 | 59.5 | 16.71 | 18.35 | 19.9 | 74.0 | 1 | 49.2 | 233 |
| 009·5 | 59.4 | 16.74 | 18.37 | 19.2 | 87.3 | 2 | 49.2 | 185 |
| 010·1 | 59.2 | 16.64 | 18.66 | 20.6 | 72.8 | 3 | 49.1 | 180 |
| 010·2 | 59.5 | 16.62 | 18.92 | 22.8 | 65.5 | 1 | 49.6 | 341 |
| 010·3 | 59.6 | 16.68 | 18.70 | 20.2 | 58.2 | 2 | 49.0 | 168 |
| 010·4 | 59.4 | 16.72 | 18.59 | 20.4 | 72.2 | 2 | 49.4 | 304 |
| 010·5 | 59.5 | 16.72 | 18.26 | 20.5 | 80.8 | 1 | 49.1 | 129 |

- 25 / 25 cleared by the bot, 0 deaths, no timeout (`PERF_R3_DONE 25 done`). "slow" = frames over 33.3 ms (1–3 per
  stage). Which frames the max-ms values come from was not traced; the worst is 006·1 (205.9 ms, the first stage
  of the pass).
- Memory: Godot static memory stays 47.9–49.6 MB over the 25 stages and their transitions; `dumpsys meminfo`
  TOTAL PSS sampled every 15 s stayed 182–188 MB with no upward trend. Node counts vary with each stage's
  content (115–416) with no growth from 006 to 010. Restart / death resets are covered
  headless by `09_lifecycle` and `10_trap_stress` (green in the fixed regression).
- Debug build, one device; release-build and low-end-device timing are not measured here.

### Release install

- `build/level-devil-2-b02-release-signed.apk` rebuilt from `feat/world-01-batch-02`, signed with the editor debug
  key, certificate SHA-256 `778994c6…53a2de` (matches the installed app). Not committed.
- Main save backed up first (`~/ld2-save-backup-20261216-1023.json`, outside the repo, read-only: schema 3,
  current level 7, 6 levels, 527 deaths), then `adb install -r`: Success.
- The release build is not debuggable, so `run-as` can no longer read the save; checked on the main menu instead:
  "CONTINUE · LV 007" and progress 6 / 200, as in the backup; no DEBUG button.

## Dome look (owner request after the gameplay acceptance, 2026-12-16)

**First pass (1d0f4c2, rejected):** the reference mound was stretched to fill each trigger rect. The owner found
it too big. **Second pass (this update):** a fixed reference size, with the trigger shrunk to the mound by the
owner's decision.

**Reference, measured on the OPPO** (original Level 9, paused, no gameplay input; captures stay on the office machine
and are not committed). Both screenshots are 1600 × 720, so 1 px = 1 pt in both games:

| | Original | Ours |
|---|---|---|
| Terrain module | 48 px block | 48 pt |
| Floor dome | 30 × 18: foot 30 × 3, body 24 × 12, cap 18 × 3 (10 × 6 art px of 3 px) | the same, fixed |
| Ceiling dome (L9 S1, under a ceiling at y 192) | foot 30 × 3 at y 192–194, body 24 × 12, cap 18 × 3: the exact vertical flip (**measured**, no longer an assumption) | the same, flipped |
| Character | 15 × 39 px figure | Nib sprite 30 × 39 (collider 24 × 36) |
| Dome : module | 0.63 × 0.38 | 0.63 × 0.38 |
| Dome height : character height | 18 : 39 | 18 : 39 |

**Implementation:**
- `traps/body_dome.gd` `_DomeVisual`: `SIZE` = 30 × 18 and `visual_rect(trigger, hanging)`. The mound is centred
  on the trigger, with its foot on the trigger's bottom (floor) or top (ceiling). It is never stretched. Tiers
  are 6 × 1, 8 × 4 and 10 × 1 art px. Up-facing steps get a 3 pt surface strip `#C8FFEA`; a hanging dome gets the
  3 pt dark edge `#13897C`. No outline, shadow, gradient, animation or tell.
- **Trigger = visual** (owner's choice "Thu trigger về 30 × 18"). Every Level 009 `dome_rect` is now the 30 × 18
  mound, so Nib changes only on contact. The geometry moved so each dome is reached exactly as before: `Ceil2`,
  `CeilC` and `Stal` are 30 pt lower, and a 30 × 12 floor notch under the last 009·1 dome keeps its hop window.
  The full table is in `docs/BATCH_02_STAGE_MAPPING.md` under "Dome trigger 30 × 18".
- **Pencil:** board 49 `SM/Size dome` and `SM/Size dome (ceiling)` are 30 × 18 (Spec text updated). Renderer
  R2.1 `R21.dome` always places the fixed component, anchored. On board 60.9, the 48 dome nodes and the moved
  terrain (`Ceil2`, `CeilC`, `Stal`, the `Lower` notch) match the build, and the note is updated.

**Gameplay checks (the trigger change is a gameplay change):**
- Bot clears 009·1–5 in 281 / 599 / 562 / 428 / 608 frames, the same as before.
- Validator: 10 levels, 50 stages, 0 errors, 0 warnings.
- `--level=009`: 399 tests, 7091 checks, 0 failed.
- Hop-window sweeps (bot take-off x, before → after):
  - 009·1 Last: 972–1002 → 972–1002 (with the notch; on a flat floor it would shrink to 980–990, about 3 f).
  - 009·5 Lintel: 984–1072 → 986–1058, still above the D5 floor.
- **009·2 R (fixed after the owner's review):** with the 30 × 18 trigger, tiny could hop R and clear the 72 pt
  last gap. A shortcut that already existed (touch R, walk on, jump the gap with TALL's jump multiplier; 370 f)
  skipped R4, R5 and A1. Both broke required challenges, so both are now closed:
  - "Takeoff" waits sunk below the room and rises with R's revert;
  - the last gap is 96 pt (far ledge x 1176).
  Bot: the intended route clears; every skip attempt dies. Last-jump window 16.7 → 10.8 f; the narrowest window
  in the stage is still 9.8 f. Device: `oppo_009-2_takeoff_sunk.png`.

**Tests:**
- `test_body_dome_look_is_the_reference_mound`: fixed 30 × 18 for any trigger size, centred, foot anchor for floor
  and ceiling, and tier sizes.
- `test_body_dome_level_009_trigger_is_the_mound`: every 009 trigger is 30 × 18, equals the visual, and its foot
  rests on terrain.
- `test_body_dome_changes_nib_only_on_contact`: 1 pt from the foot leaves Nib unchanged; touching the foot fires
  the dome.
- `test_body_dome_level_009_orientation` (unchanged).
- `test_009_2_takeoff_rises_only_with_the_revert`: the edge starts sunk, R's form alone leaves it, R's revert raises it.

**Device:**
- QA-app screenshots of the new build:
  - `docs/screenshots/phase-4-2/dome_look/oppo_009-{1..5}_domes_30x18.png`.
  - Our-game crops, 1d0f4c2 against the fix at ×3: `cmp_009-1_floor_1d0f4c2_vs_30x18.png` and
    `cmp_009-1_ceiling_1d0f4c2_vs_30x18.png`.
- The three-way comparisons (original | 1d0f4c2 | fix) contain pixels from the original game, so they stay on the
  office machine, outside the repository: `~/ld2-dome-compare-20261216/` (`floor_…`, `ceiling_…`, `full_…`).
- Release APK rebuilt and signed (cert `778994c6…`), then installed with `adb install -r`: Success. The main menu
  still shows the owner's progress (CONTINUE · LV 009, 8 / 200).

## Gameplay Review Gate (closed)

- **2026-12-16:** the user played Level 006–010 on the OPPO release build and accepted the gameplay (difficulty,
  traps, controls).
- Follow-up requests, done the same day:
  - the size-dome look at the measured reference 30 × 18, with trigger = mound;
  - the 009·2 skip closed (take-off edge rises with R's revert, last gap 96 pt).
- **The user replayed Level 009 and accepted the gameplay and the Size Dome design.**
- Phase 4.2 is closed: merged into `main`, tag `phase-4.2-complete`.
- Level 011–015 is on hold: the user first wants the workflow optimised for mass production.

### Final checks (no code changed after them)

| Check | Result |
|---|---|
| Validator | 10 levels, 50 stages, 0 errors, 0 warnings |
| `--level=009` after the last change (009·2 fix) | 400 tests, 7087 checks, 0 failed |
| `--level=001-010` (before the dome / 009·2 changes, which touch only Level 009 and `body_dome`) | 395 tests, 0 failed |
| Bot | 25 / 25 stages clear; 009·2 skip attempts all die |
| OPPO | QA-app replays 25 / 25; perf `r3 6-10` 25 / 25, 0 deaths, avg FPS 58.2–59.6, p95 ≤ 18.9 ms, PSS 182–188 MB; release (cert `778994c6…`) installed with `adb install -r`, save kept |
| Pencil | boards 49 and 60.6–60.10 synced; `.pen` committed (last 2c02fd5) |
