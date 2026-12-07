# Level 001 Playtest Report

Date 2026-12-07 · Build: branch `feat/godot-core-prototype` · Godot 4.7.2 · macOS (Apple M2) · tuning from [PHYSICS_TUNING.md](PHYSICS_TUNING.md).

## How it was tested

- **Automated play:** an input bot drives `move_left` / `move_right` / `jump` through the InputMap, the same path keyboard, gamepad and touch use. It never teleports the player or changes game state. It ran in fixed-step headless mode (deterministic) and in real time (`tests/suites/test_02_routes.gd`, `test_03_traps.gd`, `test_05_flow.gd`).
- **Visual check:** windowed screenshots of every stage, trap moment and overlay (`tests/qa/qa_capture.tscn` → `tests/output/screens/`).
- **Not tested:** no human playtest sessions, no Android device (see [ANDROID_BUILD_GUIDE.md](ANDROID_BUILD_GUIDE.md)). Difficulty targets (deaths per stage) are therefore **not validated with players**.

## Results per stage

| Stage | Intended route cleared with 0 deaths | Bot clear time | Trap kills the naive approach | Notes |
|---|---|---|---|---|
| 01 First Steps | ✅ | 4.85 s | Nervous floor scares only (by design) | Standing on the sunken tile, the 12 pt lip at x 744 blocks walking; a hop gets out. Kept: it reads as "the floor moved" |
| 02 Trust Issues | ✅ | 4.70 s | ✅ walking onto the segment → falls; jumping onto its start → falls | Sprint-and-jump at every take-off x 266–434 (step 6) fails. Platform take-off window x 198–256 |
| 03 Hidden Danger | ✅ | 4.70 s | ✅ hidden spikes; visible spikes also kill | Floor take-off window onto the platform is x 269–282 (14 pt). From inside the trigger zone a standing jump is easy |
| 04 Runaway Exit | ✅ | 9.28 s | ✅ running at the first door makes it hop away | Door made both hops; cannot be cleared mid-hop (door disabled while moving) |
| 05 The Final Trick | ✅ | 5.37 s | ✅ walking into the fake door → spikes | Spring apex clears the ledge by 43 pt, landing x ≈ 740 (20 pt past the edge) |
| Full level (LevelRunner) | ✅ 5/5 in order, 0 deaths | ≈ 29 s + transitions | — | Level Complete shown, Level 002 unlocked, Coming Soon guard on NEXT |

## Geometry changed in Phase 2 (minimal, docs updated)

| Stage | Change | Why |
|---|---|---|
| 02 | Collapse trigger 312,240 24×48 → **264,270 192×18** (band on the segment's surface) | The narrow strip could be jumped over, so the player crossed without arming the trap |
| 02 | Doc wording "120 pt in 0.25 s" replaced | It mixed distance and shake time. Correct statement: after the band is touched the floor drops in 0.25 s while safe ground is still ≥ 150 pt (≈ 0.9 s) away |
| 04 | P2 192,144 → **216,144** | The P1 → P2 gap (96 pt at +72 pt height) was beyond the ≈ 82 pt reachable |
| 05 | Spring Area2D (walk-in) → **solid 24×18 pad**, launches when stood on | Running into the walk-in spring launched the player past the fake door onto the ledge by accident, skipping the trick |
| 05 | Fake-exit trigger 660,240 60×48 → **690,240 30×48** | Fires when the player walks into the door, not on approach |

Global jump height was not raised. The Stage 02 fallback (platform at y 222) was not needed: the 6 pt clearance works with a full-height jump from a ~58 pt window.

## Death / respawn

- Each death is counted exactly once (re-entrant `die()` calls ignored) and the save file is not written per death.
- The current stage only is reset, in place. The player is back at the spawn with control in **566.7 ms** (34 frames). Real-time measurement over 100 deaths: median 566.7 ms, max 570.3 ms. Target ≤ 650 ms ✅.
- Flash OFF uses a red tint. Shake OFF keeps the camera still. Auto Retry OFF waits for a jump or tap with a hint.

## Feel observations (bot-based, to confirm with people)

- Stage 03's floor take-off is the tightest moment of the level (14 pt ≈ 5 frames of running). It's meant to be the "aha": most players will first land in the trigger zone, get trolled, then jump from there.
- Stage 04 is the longest stage (9 s for a perfect run). Consider it a candidate for "too long" in human tests.
- Stage 05: the spring pad is 18 pt tall. Hopping onto it is easy, but a player running at full speed bonks into its side. That's intentional now (see the change above), but watch for confusion.

## Open items

1. Human playtest with 5+ players to validate the death targets in [LEVEL_001_DESIGN.md](LEVEL_001_DESIGN.md).
2. Android device test of touch controls on the tight moments (S03 take-off, S05 spring hop).
3. The Pencil stage boards 29–33 still show the Phase 1 geometry for the 5 changes above. Update them when the design file is next edited.
