# Physics Tuning

Phase 2 · Godot 4.7.2 · values in `res://player/player_tuning.tres` (class `PlayerTuning`). The controller (`player/player.gd`) has no movement constants of its own; a test (`test_player_tuning_centralized`) checks that.

Units: 1 pt = 1 Godot px on the 844 × 390 canvas. 1 art px = 3 pt. Tile = 24 pt. Physics runs at 60 Hz.

## Values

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

This is exact for constant acceleration, so the apex is v²/2g = 78.05 pt. Applying all the gravity before the move, as most simple controllers do, gives about 74.6 pt at 60 Hz, below the height the level design assumes.

Other rules:

- **Horizontal:** `move_toward` the target speed. The rate is `run_speed / accel_time` when speeding up in the same direction, and `run_speed / decel_time` when stopping or turning (a full turnaround takes ≤ 8 frames).
- **Coyote:** `_coyote = coyote_time` while on the floor; it counts down in the air. A jump needs `_buffer > 0` and `_coyote > 0`.
- **Buffer:** a jump press sets `_buffer = jump_buffer`, which counts down every frame.
- **Cut:** releasing jump while rising multiplies `vy` by 0.45 once. Springs use `launch()`, which cannot be cut.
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

1. Edit `player/player_tuning.tres` in the Inspector.
2. Run `tools/run_tests.sh`. The physics suite checks the derived values (apex, air time, spring apex) against the formulas, and the route and margin suites show whether every Level 001 stage is still clearable.
3. Update this file.
