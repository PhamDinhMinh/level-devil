# Level 001 Design

> **SUPERSEDED (2026-12-10).** This is the prototype Level 001. It is replaced by the batch 1 design "The Floor Lies" (boards 37.1–37.5, [WORLD_01_CONTENT_PLAN.md](WORLD_01_CONTENT_PLAN.md) § Batch 1 final designs) once that is approved and built. Kept as a record.

Boards: **29–33** (one per stage). Implemented and playtested in Phase 2. The deviations from the boards are marked below and listed in [PHASE_2_IMPLEMENTATION_REPORT.md](PHASE_2_IMPLEMENTATION_REPORT.md). Each board has a gameplay preview with the HUD, a technical layout (24 pt grid, collision, triggers, hazards, spawn, exit, anchors, camera bounds, safe area, touch zones), the trap in Before / Triggered / After states, and spec cards (spawn, exit, bounds, collision, triggers, solution, Godot notes).

## Shared stage conventions

| Item | Value |
|---|---|
| Stage world | 840 × 384 pt = 35 × 16 tiles (tile 24 pt), single screen, origin top-left |
| Floor top | y = 288 (row 12), so the standing player (30 × 39) is at y = 249 |
| Why 288 | Floor is kept above the touch controls (Move zones from y 298, Jump from y 286). No precise footing sits under a button |
| Camera | Camera2D fixed, limits 0,0 → 840,384. Wider or taller screens show extended background only ([board 34](#responsive)) |
| Safe area | L/R 44, T 12, B 16. All goals sit inside it |
| Kill plane | y > 420 means death |
| Spawn | (48, 249) top-left of the 30 × 39 art box = **feet (63, 288)** in Godot (all positions in the scenes are feet points: x = box x + 15, y = box y + 39). Facing right in all stages |
| Respawn | ≤ 0.65 s and full stage `reset()`. No Game Over dialog |
| HUD | "LEVEL 001", stage pips (done / current / todo), death counter, pause, restart |

Technical overlay colours: cyan = collision, magenta = trigger, red = hazard, green = exit, blue = spawn, gold = door anchors, yellow = camera, neon green = safe area, pink = touch zones.

---

## Stage 01 — First Steps

**Goal:** teach run, jump and instant respawn, and hint that "the level reacts". Target: clear in ≤ 3 tries.

| | |
|---|---|
| Collision | Solid 0,288 288×96 · 360,288 192×96 · step 552,264 48×24 · 600,288 96×96 · nervous tile 696,288 48×96 (AnimatableBody2D) · 744,288 96×96 |
| Pit | 288–360 (3 tiles, a teaching death) |
| Trigger | T1 nervous: 672,192 24×96 |
| Exit | Door at (780, 240) |
| Trap | **Nervous Floor** (harmless). Before: the tile looks like the floor. Triggered: wobbles 0.15 s and sinks 12 pt, with a creak SFX. After: stays 12 pt lower as a tiny step |
| Solution | Run → jump the 3-tile pit → hop the 1-tile step → cross the sinking tile → door |
| Godot | `RectTerrain` (rect list → one StaticBody2D, L1) for static solids. Nervous tile = AnimatableBody2D + TriggerZone (L5, mask L2), Tween `position.y += 12`. Exit = `ExitDoor` (feet within ±15 pt, grounded). No checkpoint |
| Phase 2 playtest | Route verified by the input bot (`tests/suites/test_02_routes.gd`), clear in 4.85 s. Walking onto the sunken tile is safe, but the 12 pt lip at x 744 means the player must hop out (or jump the tile) |

## Stage 02 — Trust Issues

**Goal:** core troll #1, Collapsing Floor. Target: 2–5 deaths.

| | |
|---|---|
| Collision | Solid 0,288 216×96 · collapse segment 216,288 240×96 (AnimatableBody2D) · 456,288 384×96 |
| One-way | 288,216 72×12 |
| Trigger | T1 **264,270 192×18** — a thin band on the segment's top surface, from x 264 to its right end (changed in Phase 2: the original 312–336 strip could be jumped over, letting the player cross without arming the trap). Landing anywhere on 264–456 arms it; the platform route never touches it |
| Exit | (780, 240) |
| Trap | **Collapsing Floor**. Before: identical to safe ground, no cracks. Triggered: shakes 0.25 s, then falls (gravity 1130) and its collision is disabled. After: the pit stays open until respawn, then the segment snaps back |
| Solution | Jump onto the one-way platform (measured take-off window x 198–256) → walk right → jump ~4 tiles with height advantage to the right floor → door. **Sprinting fails:** once the band is touched the floor drops after 0.25 s, and the player is still ≥ 150 pt (≈ 0.9 s of running) from solid ground. A test sweeps sprint-and-jump take-offs every 6 pt from x 266 to 434; none survives |
| Godot | Segment = AnimatableBody2D (L1) + child Area2D T1 (L5). AnimationPlayer "shake", then a fall tween. `Stage.reset()` restores the transform and collision. One-way = StaticBody2D `one_way_collision` (L6) |
| Tuning risk | Platform top is 72 pt above the floor vs a 78.05 pt apex (6 pt margin). **Phase 2 result:** reachable from a ~58 pt take-off window with a full-height jump; no change needed, fallback y 222 not used |

## Stage 03 — Hidden Danger

**Goal:** core troll #2, Hidden Spikes. Target: 2–5 deaths.

| | |
|---|---|
| Collision | Solid 0,288 840×96 |
| One-way | **348,228 144×12** (two 72-wide platforms). Phase 2.1: moved from 360,216 (12 pt left, 12 pt lower) |
| Hazards | Visible spikes 288,276 48×12 · hidden spikes 384,276 72×12 |
| Trigger | T1 reveal 336,120 48×168 (any height, so jumping over still arms it) |
| Exit | (780, 240) |
| Trap | **Hidden Spikes**. Before: floor 384–456 looks flat. Triggered: 3 spikes pop in 0.08 s (hurtbox active at 50 %). After: up for 1.2 s, retract over 0.2 s, re-arm on the next T1 entry |
| Solution | Jump the visible spikes onto the one-way platforms → walk → drop at x ≥ 492 → door. The Phase 1 "wait 1.2 s and cross" alternative does **not** work: after retracting, the zone re-arms and fires again as soon as the player re-enters it |
| Take-off window (Phase 2.1) | Phase 2 measured x 269–282 (**14 pt**), too tight for a teaching stage. The platform was moved to 348,228, keeping its width (two 72-pt art tiles = collider). Measured with the input bot: full-speed run-and-jump x **244–282 (39 pt)**; stop-then-jump **248–282 (36 pt)**; turn-around-and-jump (3 frames) only from 2 positions, a physics limit of reversing velocity. Short hops (6–14 jump frames) from the floor still land on the hidden spikes, so the trap keeps its job. Guard tests: `margin_s03_platform_takeoff_window` (≥ 30 pt), `margin_s03_stop_and_jump_window`, `s03_short_hop_still_trapped`, `one_way_platform_width_matches_art_tiles` |
| Godot | `HiddenSpikes` (TrapBase): spike row behind the terrain (z 0) lowered 12 pt, `Hazard` (L3) active from 50 % of the 0.08 s pop. Tweens, no AnimationPlayer |

## Stage 04 — Runaway Exit

**Goal:** core troll #3, Moving Exit. Target: 3–6 tries.

| | |
|---|---|
| Collision | Solid 0,288 840×96 · ledge 744,216 96×72 · A2 ledge 24,144 96×24 |
| One-way | P1 360,216 72×12 · P2 **216,144 72×12** (moved 24 pt right in Phase 2: from 192 the P1→P2 gap was 96 pt, beyond the ≈ 82 pt a 72 pt-up jump can cover) |
| Triggers | T1→A1 552,192 48×96 · T2→A2 742,120 48×96 |
| Door anchors | A0 (600, 240) floor → A1 (790, 168) on the ledge → A2 (54, 96) on the high ledge above the spawn point (final, no trigger) |
| Trap | **Moving Exit** (2 hops). Hop = 0.35 s arc. The door's Area2D is disabled while hopping, so it can't kill |
| Solution | Approach A0 → door hops to A1 → climb ledge → door hops to A2. Climb P1 → P2 → jump 3 tiles left to the A2 ledge → door |
| Godot | `MovingExit` (TrapBase) with `anchors: Array[Vector2]` (feet points (615,288), (805,216), (69,144)), `max_hops = anchors − 1 = 2`, triggers per hop index (out-of-order entries ignored). 0.35 s parabolic tween; the door is disabled while hopping. Reset returns it to A0 |
| Phase 2 playtest | Route verified by the bot: floor → step (both hops) → drop → P1 → P2 → ledge → door, 9.3 s |

## Stage 05 — The Final Trick

**Goal:** finale with Fake Exit. Clearing it unlocks Level 002. Target: 2–4 deaths.

| | |
|---|---|
| Collision | Solid 0,288 432×96 · 504,288 336×96 · high ledge 720,132 120×24 |
| Pit | 432–504 (3 tiles) |
| Hazard | Hidden spikes 672,276 48×12 (under the fake door) |
| Triggers | T1 fake **690,240 30×48** (narrowed in Phase 2 to the doorway itself, so it fires when the player walks into the door) · the spring is a **solid 24×18 pad** at x 600–624 (top y 270) that launches when stood on |
| Exits | Fake door at (690, 240) · **real door at (780, 84)** on the high ledge |
| Trap | **Fake Exit**. Before: the door is identical to the real one. Triggered: crumbles into pixels (0.2 s) and 2 spikes pop under the player. After: spikes stay and the door is gone until respawn |
| Solution | Jump the pit → hop onto the spring pad → launch (apex ≈ 181 pt) while holding right → land on the high ledge → real door. Measured: apex 43 pt above the ledge top, landing at x ≈ 740 (20 pt past the ledge edge) |
| Phase 2 change | In Phase 1 the spring was a walk-through Area2D. Running into it at full speed launched the player over the fake door and onto the ledge by accident, which skipped the stage's trick. As a solid pad you must deliberately hop onto it |
| Godot | `FakeExit` (TrapBase): door sprite fades out in 0.2 s and fires the linked `HiddenSpikes` (up_time −1 = stay up). `Spring`: StaticBody2D (L1) that calls `Player.launch(−640)` when stood on. Real exit → `Stage.cleared` → `LevelRunner` → `SaveService.complete_stage(1, 5, 5)` (marks completed, unlocks 002) → Level Complete overlay |

## Flow after Stage 5

Level Complete (board 28) shows "Level 002 unlocked". In Phase 2, Level 002 has no content, so NEXT opens the **Coming Soon** screen. `LevelRunner` checks `WorldRegistry.is_playable()` and loads nothing. MENU returns to the debug launcher (the map is Phase 3).

## Responsive

See board 34: the stage stays fully visible at 16:9, 19.5:9, 20:9, 21:9 and 4:3. Extra area is filled with extended background and ground bleed.
