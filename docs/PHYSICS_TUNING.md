# Physics Tuning

Godot 4.7.2. The controller (`player/player.gd`) has no movement constants of its own; every value lives in a `PlayerTuning` resource, and a test (`test_player_tuning_centralized`) checks that.

Units: 1 pt = 1 Godot px on the 844 × 390 canvas. 1 art px = 3 pt. Internal tile = 24 pt. **Gameplay module = 48 pt** (2 × 2 tiles). Physics runs at 60 Hz.

## Official baseline · P-S2 (approved by the user, 2026-12-14)

**P-S2 is the official physics for all 200 levels.** Resource: `res://player/player_tuning_ps2.tres`, exposed as `Stage.BASELINE_TUNING`. Its values are fixed: no per-stage or per-trap re-tuning. A trap that misbehaves is fixed in the trap, never by changing these numbers.

A stage uses the baseline once its layout is normalised to the 48 pt module: `Stage.baseline_physics = true`. The 25 Batch 01 stages are not normalised yet, so they keep the legacy tuning below until R2 / R3 redesigns them. **Do not switch an old layout to P-S2 without redesigning it** (no mass application). The Physics Lab (Debug → Physics Lab) keeps every variant for regression and research.

| Parameter | P-S2 | Measured (suites 23 / 24) | Reference (R1.2.1, head-based) |
|---|---|---|---|
| Run speed | 244 pt/s | 244.0 | 230–245 (R1.1) |
| Acceleration | 1 frame (0.0167 s) | 1 frame | near-instant |
| Release deceleration | 0.09 s | ≈ 9 pt slide | ≈ 0.08 s slide |
| Turnaround | instant (`instant_turn`) | 1 frame | near-instant |
| Air control | full | — | full |
| Jump velocity | −558.1 pt/s | — | — |
| Gravity | 2596 pt/s² | — | — |
| Apex (v²/2g) | 60 pt | 60.0 | 58 px head rise |
| Air time (flat) | ≈ 0.433 s | 26 frames | ≈ 0.434 s |
| Running jump | ≈ 105 pt | 105.7 | 104–106 px |
| Jump height | fixed (`jump_cut` = 1) | — | fixed |
| Coyote | 2 frames (`coyote_frames`) | — | — |
| Jump buffer | 0 frames (`buffer_frames`) | — | none |
| Fall speed cap | 600 pt/s | 600 | — |
| Spring launch | −969 pt/s, not cut | apex 180.9 pt (3 × the jump) | — |
| Collider | 24 × 36 pt | — | — |
| Hurtbox | 18 × 30 pt | — | — |
| Spikes | 15 pt tall (`tall`), hazard inside the teeth (`visual_hazard`) | jump window over 48 × 15 spikes: 10 f | — |
| Trap hole | **≥ 48 pt** (validator `TRAP_HOLE_NARROW` on baseline stages) | a full-speed run crosses 24 pt, falls into 48 and 72 pt (suite 24) | — |

Geometry with P-S2 (Physics Lab, fixed step): pit jump windows 48 / 96 / 120 / 144 pt = 23 / 11 / 5 / 0 frames; steps of 24 and 48 pt are climbable, 72 pt is not. Edge support: Nib stands while at least 1 pt of the 24 pt collider is on the floor and falls with none, on both edges (suite 24 `test_hole02_ps2_edge_support_both_sides`). The 30 pt sprite is 3 pt wider than the collider on each side, so at the moment he falls at most 3 pt of sprite still overlaps the floor (legacy 18 pt collider: 6 pt).

Camera (R2.0, pending the Camera Gate): **REF**, a fixed room per stage measured from the reference. A 1296 × 720 pt room is seen through a 1280 × 720 view (`Stage.view_rect`), at 1 pt = 1 device px on the OPPO, so Nib is 39 px (5.4 % of the height) like the reference hero. The death shake is 6 pt for 0.6 s; the buttons sit under the 580 line. R+BAND (the 70 % floor rule) was not approved and stays only as a lab comparison. See [WORLD_01_CAMERA_REFERENCE_REPORT.md](WORLD_01_CAMERA_REFERENCE_REPORT.md).

Reports: [WORLD_01_GAMEPLAY_SCALE_AND_PHYSICS_REPORT.md](WORLD_01_GAMEPLAY_SCALE_AND_PHYSICS_REPORT.md) (R1.1), [WORLD_01_PHYSICS_PROTOTYPE_REPORT.md](WORLD_01_PHYSICS_PROTOTYPE_REPORT.md) (R1.2), [WORLD_01_PHYSICS_FEEL_REFINEMENT_R121.md](WORLD_01_PHYSICS_FEEL_REFINEMENT_R121.md) (R1.2.1), [WORLD_01_ENGINE_REWORK_REPORT.md](WORLD_01_ENGINE_REWORK_REPORT.md) (R1.3), [WORLD_01_CAMERA_REFERENCE_REPORT.md](WORLD_01_CAMERA_REFERENCE_REPORT.md) (R2.0).

## Legacy tuning (Level 001–005 until R2 / R3)

`res://player/player_tuning.tres`, label "current". Kept only for the old, non-normalised layouts and their regression suites. No new content uses it.


| Parameter | Value | Spec | Measured (automated test) |
|---|---|---|---|
| Run speed | 165 pt/s | 165 | 165.0 |
| Acceleration time (0 → max) | 0.06 s | 0.06 | 4 frames (0.067 s) |
| Deceleration time (max → 0) | 0.04 s | 0.04 | 3 frames (0.05 s) |
| Jump velocity | −420 pt/s | −420 | — |
| Gravity | 1130 pt/s² | 1130 | — |
| Full jump apex | 78.05 pt (v²/2g) | 78 | **78.11** |
| Air time (flat) | 0.743 s | 0.74 | 0.75 s (45 frames) |
| Running jump distance | 122.6 pt (theory) | ≤ 120 gap | 126.5 (includes the accel/landing frames) |
| Variable jump cut | ×0.45 on release while rising | 0.45 | apex 21 / 41 / 62 / 78 pt for 2 / 6 / 12 / 40-frame holds |
| Coyote time | 0.08 s | 0.08 | jump OK when pressed ≤ 3 frames after leaving the edge (+1 input tick), refused at ≥ 5 |
| Jump buffer | 0.10 s | 0.10 | jump OK when pressed 3–5 frames before landing, dropped at ≥ 9 |
| Fall speed cap | 600 pt/s | 600 | 600.0 |
| Spring launch | −640 pt/s, not cut by releasing | −640 | apex 181.3 pt above the pad top |
| Collider | 18 × 33 pt, origin at the feet | 18 × 33 | — |
| Hurtbox | 12 × 27 pt | 12 × 27 | — |
| Art | 30 × 39 pt (10 × 13 art px in a 12 × 16 cell) | 30 × 39 | — |

Global jump height was **not** changed. Level geometry was adjusted instead (see [LEVEL_001_DESIGN.md](LEVEL_001_DESIGN.md)).

## Integration

Gravity is applied in two halves around `move_and_slide()`:

```
vy += g·dt/2 ; move_and_slide() ; vy += g·dt/2
```

This is exact for constant acceleration, so the apex is v²/2g (78.05 pt legacy, 60 pt P-S2). Applying all the gravity before the move, as most simple controllers do, gives about 74.6 pt at 60 Hz, below the height the level design assumes.

Other rules:

- **Horizontal:** `move_toward` the target speed. The rate is `run_speed / accel_time` when speeding up in the same direction, and `run_speed / decel_time` when stopping or turning (legacy: a full turnaround takes ≤ 8 frames). With `instant_turn` (P-S2) a reversal reaches the new top speed at once.
- **Flip lock (R1.3, W01-002):** `Player.push_x(v, frames)` sets `velocity.x` and ignores horizontal input for that many frames. Only a ControlRule flip line uses it (`flip_lock_frames`, default 8). Death, Restart and respawn clear it.
- **Coyote:** frame-exact when `coyote_frames` ≥ 0 (P-S2: 2 frames after leaving the floor); legacy uses `coyote_time` in seconds.
- **Buffer:** frame-exact when `buffer_frames` ≥ 0 (P-S2: 0, a press only counts on the frame it happens); legacy uses `jump_buffer` in seconds.
- **Cut:** releasing jump while rising multiplies `vy` by `jump_cut` once (legacy 0.45; P-S2 1.0 = fixed height). Springs use `launch()`, which cannot be cut.
- **Floor:** `floor_snap_length` = 6 and `floor_constant_speed` = true. When on the floor or hitting a ceiling, `vy` is set to 0.
- **Kill plane:** feet below y 420 means death by fall.

## Input latency

`Input.action_press()` and real key events take effect on the **next** physics tick (engine behaviour in 4.7). The coyote and buffer numbers above include that tick. A key or touch tap that is pressed and released inside one tick still jumps (`test_07_input_edge`).

## Collision layers

| Layer | Use |
|---|---|
| L1 World | Terrain, spring pad, trap bodies |
| L2 Player | Player body |
| L3 Hazard | Spike hazards (player hurtbox mask) |
| L4 Interactable | Reserved |
| L5 Trigger | Trap trigger zones (mask L2) |
| L6 OneWay | One-way platforms (`one_way_collision`, margin 4) |

## Changing a value

The P-S2 baseline is approved and frozen. Changing it needs the user's explicit decision, a new lab variant first, and a full physics re-measure (suites 01, 23, 24, real time where they need it). For the legacy tuning:

1. Edit `player/player_tuning.tres` in the Inspector.
2. Run `tools/run_tests.sh`. The physics suite checks the derived values (apex, air time, spring apex) against the formulas, and the route and margin suites show whether every Level 001 stage is still clearable.
3. Update this file.
