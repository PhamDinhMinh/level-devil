# World 01 · Engine and Gameplay Foundation Fixes (Phase 4.1.1 R1.3)

Branch `feat/world-01-difficulty-rework` · 2026-12-14 · follows the user's approval of **P-S2** as the official physics.

## 1. Summary

| Item | Status | Regression test |
|---|---|---|
| **P-S2 baseline** | Official for all 200 levels. A stage opts in with `Stage.baseline_physics`; the 25 Batch 01 stages stay on legacy physics until R2 / R3 redesigns them | `24.test_baseline_hook_is_per_stage` |
| **HOLE-01** floor carries Nib | Fixed | `22.test_hole01_*`, `24.test_hole01_ps2_floor_leaves_nib_in_both_directions`, `24.test_hole01_carrier_platform_still_carries` |
| **HOLE-02** edge support | Measured and correct for P-S2 on both edges; no invisible support or kill zone | `24.test_hole02_*` (3 tests) |
| **HOLE-03** nervous floor | Seen = solid proven; `drop` option added; each Dip decided in R2 | `24.test_hole03_*` (2 tests) |
| **HINT-01** helper hints | Fixed (engine defaults) | `24.test_hint01_*` (4 tests) |
| **W01-002** flip vs held input | Fixed (keyboard and touch) | `24.test_w01002_*` (3 tests) |
| Shared mechanisms on P-S2 | 12 mechanisms checked | `24.test_ps2_*` (7 tests) + the HOLE tests |
| Validator | Trap hole ≥ 48 pt; chase not slower than the run (baseline stages) | `18.test_baseline_rules_hole_width_and_chase` |
| Camera R | Lab prototype **R+BAND** (floor pinned at 70 % of the screen) | `23.test_lab_switching_and_cleanup` |
| Difficulty rules | DIFFICULTY_SYSTEM rewritten; the rules that made L001–005 easy removed | — |

Nothing in the 25 stages' layouts, the save or best times was changed. R2 and Phase 4.2 were not started. The L006–010 research is untouched.

## 2. P-S2 baseline and the per-stage hook

- `Stage.BASELINE_TUNING` = `res://player/player_tuning_ps2.tres`, exactly the R1.2.1 values (no re-tune): run 244 pt/s, apex 60 pt, air ≈ 0.434 s, running jump ≈ 105 pt, collider 24 × 36, hurtbox 18 × 30, coyote 2 f, buffer 0 f, release deceleration 0.09 s, fixed jump height, instant turn, full air control.
- `Stage.baseline_physics` (default false) gives the player that tuning before it enters the tree, so the collider and hurtbox are fitted from the start and death, respawn and Restart keep it.
- **No mass application.** Every Level 001–005 scene still has `baseline_physics = false` (asserted by the test). They will switch one by one in R3, after the R2 redesign on the 48 pt module.
- [PHYSICS_TUNING.md](PHYSICS_TUNING.md) now holds the official standard. The legacy table stays for the old layouts.

## 3. HOLE-01 · the collapsing floor carried Nib

**Cause.**
- `collapsing_floor` is an `AnimatableBody2D` with `sync_to_physics`.
- When it dropped, it accelerated at `fall_gravity` (1130 pt/s², the same as legacy gravity) while staying solid until it was 520 pt down. That disable was also deferred by one frame.
- Nib therefore rode the falling segment as a moving floor: `is_on_floor()` stayed true, and he could jump out of the opened hole.

**Fix** (`traps/collapsing_floor.gd`).
- `_start_drop()` sets `collision_layer = 0` on the frame the drop starts. A layer change takes effect at once, so there is no deferred lag.
- From that frame the falling segment is visual only, so the animation no longer depends on collision.
- `_restore()` puts layer 1 back.
- Intentional carriers are a different trap (`moving_block`) and are untouched.

**Before / after.**

| Measure | Before | After |
|---|---|---|
| Suite 22, every L001 / L004 `collapsing_floor` (legacy physics): frames Nib is still "on floor" in the first 6 after the drop | 6 / 6 | **0 / 6** |
| Suite 22: highest point Nib can reach above the old floor top after the drop | +27.9 pt (he jumps out) | **−56.7 pt** (he cannot) |
| Suite 24, P-S2 (middle, both inner edges, running right, running left): on-floor frames in the first 6 | 6 in every case | **0 in every case** |
| P-S2, 6 pt of collider still on the fixed floor next to the segment | stays | stays (real support, correct) |
| `moving_block` carrier (rise 48 pt, then slide 240 pt) | carries | carries (unchanged) |

**Notes.**
- The "before" run on P-S2 was made by swapping the R1.2.1 version of the file back in, then restoring the fix.
- HOLE-01 is removed from `OPEN_BUGS` in suite 22, which now asserts the fixed behaviour.

## 4. HOLE-02 · hole edges with the P-S2 collider

**Cause.**
- The legacy collider is 18 pt wide inside a 30 pt sprite.
- Nib stood until his centre was 9 pt past the edge, with most of the sprite over the hole.

**Result with P-S2** (24 pt collider; suite 24, a 48 pt hole, both edges).

| Case | Left edge | Right edge |
|---|---|---|
| 1 pt of collider on the floor | stands | stands |
| No collider on the floor | falls | falls |

- When he falls, at most 3 pt of the 30 pt sprite still overlaps the floor (legacy: 6 pt).
- There is **no standing on air** and **no early fall** while 1 pt of real support remains.

**Trap hole width, full-speed run without jumping** (both directions).

| Hole | Right | Left |
|---|---|---|
| 24 pt | runs over | runs over |
| 48 pt | falls in | falls in |
| 72 pt | falls in | falls in |

This confirms the approved rule that trap holes are ≥ 48 pt. The validator now enforces it on baseline stages (`TRAP_HOLE_NARROW`).

**Invisible collision or death zones.**
- After a `collapsing_floor` and a `collapse_wave` have finished, Nib was dropped over every 12 pt column of the opened floor.
- He fell freely and stayed alive in every column: no leftover solid and no invisible hazard (`test_hole02_no_invisible_support_or_death_zone_over_open_holes`).

## 5. HOLE-03 · nervous floor

**Review.**
- `nervous_floor` is one `AnimatableBody2D`, and its visual is a child of that body. The drawn tile and its collision therefore move together.
- The test measures 0.0 pt between them in every frame of the sink and recovery.
- Nib's feet follow within one frame of the tile's motion (≤ 1.67 pt during the 0.12 s sink).
- The only visual-only motion is the ±2 pt sideways wobble.
- So the mechanism never keeps collision that the picture does not show.

**What was wrong is the design.** A 12 pt dip looks like a hole opening, and it never drops Nib. The audit called this "a hole that doesn't work".

**Change.** A new `drop` option: after the wobble, the support goes on that frame (as in HOLE-01) and the tile falls away as a visual, so Nib falls. Reset restores the tile and its collision.

**Decision left to R2.** The two Dips (001·1, 001·5) are kept in the old data as they are, because the scope excludes stage redesign. R2 removes each Dip or converts it to `drop`. The production guide now says a visual must never move without its collision unless the stage is built on that deception and its board says so.

Other floor mechanisms were already consistent (audit §5):
- `collapse_wave`: one deferred frame, negligible;
- `fake_floor`, `shifting_gap`, `disappearing_platform`: support off together with the visual;
- `hidden_platform`: invisible but solid by design;
- `moving_block`: carries by design.

## 6. HINT-01 · hints that gave the answer away

A new engine policy, `core/stage/gameplay_policy.gd` (`GameplayPolicy`), sets every helper to the harder default.

> **R2.0 update (user decision, 2026-12-14):** the rule badge and rule lines are now **never** shown, not even after a death (`cue_after_deaths` / `lines_after_deaths` default −1). The two rows below record the R1.3 state.

| Signal | Before | After |
|---|---|---|
| Touch arrows while controls are reversed | swapped ("the arrow shows where it goes") | **never swap** (`TouchControls.icon_for`) |
| Memory marks (cracks, grooves, rails, outlines) | on wherever the data set `memory_mark` (12 traps in L001–005) | **off**: the data flag is ignored |
| Found hidden platform after a death (`keep_revealed`) | stayed visible | **hidden again** on every life |
| Control-rule badge over Nib | from the start | **after the first death in the stage** (`cue_after_deaths` = 1) |
| Rule lines | drawn from the start | **after the first death in the stage** (`lines_after_deaths` = 1) |
| Secret traps | no pre-show already | unchanged: no warning, no guide |

Each mechanism is kept behind its flag or export, so a future assist option or a stage that really needs it (with a reason on its board) can turn it back on.

**Deferred to R2** (stage data, not engine):
- the embers that mark every stone in 004·2 and 004·4;
- the long shakes and tells listed in audit §3.3;
- the safety nets.

Suites 20 and 21 were updated:
- the memory-mark mechanism tests switch the flag on explicitly;
- the Batch 01 wrong-move test now asserts that **no** mark appears.

## 7. W01-002 · the flip line and held input

**What was measured.** A flip line swaps left / right and reverses the current speed.

- **Same button held through the line.** The new meaning of that button already points backwards, so the back-slide happened: 12 / 12 frames.
- **Changing to the other button at the line** (a player reacting). That button now points forward again. With instant turn, the next frame set full forward speed: **0 back-slide frames, on keyboard and on touch**.

This is how held input overrode the flip.

**Fix.**
- New `Player.push_x(v, frames)`: it sets `velocity.x` and ignores horizontal input for that many frames. Gravity and jump are untouched.
- New `ControlRule.flip_lock_frames` (default 8): a flip line uses `push_x(-vx, 8)`.
- Death, respawn and Restart clear the lock (`_clear_motion`), so control is never lost.
- Global physics is unchanged.

**After** (suite 24, real InputMap actions and real touch events through `TouchControls`):

| Input | Back-slide frames (of 12) | First forward frame |
|---|---|---|
| Keys, hold the same button | 12 | — |
| Keys, switch at the line | **8** | 9th frame (no lag) |
| Touch, hold | 12 | — |
| Touch, switch (thumb slides to the other button) | **8** | 9th frame (no lag) |

W01-002 stays *In progress* until 005·5 is redesigned and played on the phone (backlog acceptance criteria).

## 8. Camera R and the touch-control band

**Problem.**
- On the OPPO, the touch buttons cover the bottom of the screen (y ≈ 550–680 of 720 px).
- With camera M in zone 14, the move buttons sit on the floor line at Nib's feet (phone screenshot, 2026-12-14).
- Nothing in the R or M camera guarantees a clear band. Where the floor lands depends on the camera's follow offset and on how tall the room is.

**Prototype.** A fourth lab camera option, **R+BAND** (zoom 0.54):
- the camera follows x;
- y is pinned so that the **main floor top sits at 70 % of the view height** (≈ 504 of 720 px);
- the camera rises only when Nib climbs into the top 15 % of the view.

The bottom 30 % then shows only the ground fill under the floor. Terrain already draws 1200 pt below every floor slab; pits stay open.

**Measured.**
- Suite 23, zones 1 and 14: the floor top is at **0.700** of the view in R+BAND (headless).
- Headless renders a square 844 × 844 view, so the R and M numbers there (0.65 and 0.73) do not match the phone.
- On the 20:9 phone (§11.2), R+BAND puts the floor at ≈ 70 % of the screen height and the buttons start at ≈ 76 %.

**Proposed production rule:**
- **Floor and Nib:** keep the main floor top ≤ 70 % of the screen height, so neither enters the control band.
- **Stage design:** keep the bottom 30 % free of anything the player must read. That covers a pit's far edge, spikes on the main floor, and the exit door.
- **Final camera:** decided after the user plays R+BAND on the phone.

## 9. Shared mechanisms with P-S2

Each line is a suite 24 test on a `baseline_physics` stage with real input. No baseline value was changed to make a trap pass.

| Mechanism | Result |
|---|---|
| Moving platform / carrier (`moving_block` rider) | Lifted 48 pt and carried 240 pt, still standing |
| Moving block push and crush | Crushed against a wall (cause `crush`) |
| Spring | Apex 180.9 pt = v²/2g for −969 pt/s (3 × the jump) |
| Sliding hazard (15 pt teeth, hazard inside the art) | Kills the 18 × 30 hurtbox |
| Falling block | Kills Nib under it |
| Collapse wave | Drops Nib standing on the strip |
| Collapsing floor | §3 |
| Hidden platform (VANISH) | Drops Nib when it vanishes |
| Nervous floor (dip and `drop`) | §5 |
| Control rules (reverse) | Right moves left at P-S2 speed |
| Flip lines | §7 |
| Death and respawn | Respawn ≤ 40 frames; baseline kept; stage death count 1 |
| Restart | Baseline kept; not counted as a death; a running flip lock is cleared |
| Pause / resume | Motion kept (244 pt/s before and after) |
| Trap reset and cleanup | 5 fire / reset cycles: all BEFORE, 0 live tweens, collision restored, no leftover nodes |

**Not run on P-S2 in R1.3:**
- `fake_floor`, `shifting_gap`, `disappearing_platform`, `moving_exit`, `pickup`, `fake_exit`, `hidden_spikes` (the floor-removing ones among them were already checked for HOLE-style support in suite 22, on legacy physics).
- Their legacy behaviour is covered by suites 03, 10, 17, 20 and 22.
- They are re-validated on P-S2 when R3 builds the redesigned stages.

## 10. Validator and documents

**Validator** (`core/validation/level_validator.gd`):
- it uses the stage's own physics (baseline or legacy) for reachability;
- `TRAP_HOLE_NARROW` (error, baseline stages): a floor-removing trap opens less than 48 pt;
- `CHASE_SLOW` (warning, baseline stages): a collapse wave slower than the run;
- `WAVE_SPEED` ("a wave must be slower than the run") now applies to legacy stages only.

**Documents:**
- [DIFFICULTY_SYSTEM.md](DIFFICULTY_SYSTEM.md): rewritten, with principles, hint defaults, new tier windows (hard floor 5 f for one action), the +2 spike stage, the approved Level 001–020 curve, and a list of the removed rules.
- [LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md): new §0 ground rules (P-S2, 48 pt module, difficulty, hints, honesty, camera band) and build notes.
- [PHYSICS_TUNING.md](PHYSICS_TUNING.md): the official P-S2 standard.
- [TRAP_CATALOG.md](TRAP_CATALOG.md), [LEVEL_SCHEMA.md](LEVEL_SCHEMA.md): trap behaviour and the new codes.
- [WORLD_01_POLISH_BACKLOG.md](WORLD_01_POLISH_BACKLOG.md), [DEVELOPMENT_ROADMAP.md](DEVELOPMENT_ROADMAP.md).

## 11. Tests run

- **Targeted, fixed step:**
  - suite 24 (new): 22 tests, 110 checks;
  - suite 22: 6 tests, 142 checks;
  - suite 20: 35 tests, 202 checks;
  - suite 21: 5 tests, 561 checks;
  - suite 18: 11 tests, 92 checks;
  - suite 23 (lab tests): pass.
- **Full regression, fixed step:** see §11.1.
- **Real time:** none. Baseline physics did not change in R1.3, and the flip lock counts physics frames, so no long real-time sweep was needed (the R1.2 real-time run of suite 23 still covers the arc).
- **Device:** see §11.2.

### 11.1 Full regression

All 25 suites (00–24), fixed step, one run at the end of R1.3: **325 tests, 6356 checks, 0 failed.** (Suite 00 prints load errors for `tools/repro/control_growth`, a folder excluded by `.gdignore`; they were already there and do not fail the run.)

### 11.2 Device

- **Build and install.** A debug APK was built and installed on the OPPO CPH1933 with `install -r`, keeping the data. The save was intact afterwards: 5 / 200, Continue Lv 006.
- **What was checked on the phone:** the R+BAND framing, in Physics Lab zones 1 and 14 with P-S2.
  - **Before** (camera M, zone 14): the move buttons sit on the floor line at Nib's feet ([phone_camera_m_zone14_overlap.png](research/r1-3/phone_camera_m_zone14_overlap.png)).
  - **After** (R+BAND): the floor top sits at ≈ 70 % of the screen height and the buttons start at ≈ 76 %, so Nib, the floor line, the pit edges and the spikes are above the buttons ([phone_rband_zone01.png](research/r1-3/phone_rband_zone01.png), [phone_rband_zone14.png](research/r1-3/phone_rband_zone14.png)). The gap is about 44 px on the phone.
- **Not checked on the phone:**
  - **The HINT-01 and W01-002 behaviour.** No production stage is on P-S2 yet, and those fixes are frame-exact engine logic that suite 24 drives with real touch events.
  - **Where to check them.** They are checked by hand on the redesigned stages in R3 / R4.
- **State left on the phone:** the lab is open on P-S2 · R+BAND · zone 14.

## 12. Still open (not closed by R1.3)

- **W01-001** (L003 S4 windows) and **W01-003** (L001 S2 take-off): open until they are verified on the redesigned stages.
- **W01-002, W01-011, W01-012:** fixed in the engine, verified on the stages in R2 / R3.
- **Production camera:** R+BAND is a proposal, waiting for the user's play.
- **Stage data hints** (embers, long tells, safety nets) and the two Dips: R2.
- **Difficulty estimator:** calibrated on legacy physics, re-checked on P-S2 in R3.

## 13. For the user's review

1. Play **Physics Lab → camera R+BAND** on the OPPO (zones 1 and 14). Are Nib and the floor clear of the buttons, and is the framing acceptable?
2. Confirm the hint defaults in §6, especially the rule badge and lines after the first death (rather than never).
3. Confirm the R2 direction for the two Dips: remove, or convert to `drop`.
4. Then R2 (the Pencil redesign of the 25 stages) can start.
