# Level 001 Design

Boards: **29–33** (one per stage). Each board has a gameplay preview with the HUD, a technical layout (24 pt grid, collision, triggers, hazards, spawn, exit, anchors, camera bounds, safe area, touch zones), the trap in Before / Triggered / After states, and spec cards (spawn, exit, bounds, collision, triggers, solution, Godot notes).

## Shared stage conventions

| Item | Value |
|---|---|
| Stage world | 840 × 384 pt = 35 × 16 tiles (tile 24 pt), single screen, origin top-left |
| Floor top | y = 288 (row 12), so the standing player (30 × 39) is at y = 249 |
| Why 288 | Floor is kept above the touch controls (Move zones from y 298, Jump from y 286). No precise footing sits under a button |
| Camera | Camera2D fixed, limits 0,0 → 840,384. Wider or taller screens show extended background only ([board 34](#responsive)) |
| Safe area | L/R 44, T 12, B 16. All goals sit inside it |
| Kill plane | y > 420 means death |
| Spawn | (48, 249) facing right in all stages |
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
| Godot | TileMapLayer for static solids. Nervous tile = AnimatableBody2D + Area2D (L5, mask L2), Tween `position.y += 12`. Exit = Area2D (L4). No checkpoint |

## Stage 02 — Trust Issues

**Goal:** core troll #1, Collapsing Floor. Target: 2–5 deaths.

| | |
|---|---|
| Collision | Solid 0,288 216×96 · collapse segment 216,288 240×96 (AnimatableBody2D) · 456,288 384×96 |
| One-way | 288,216 72×12 |
| Trigger | T1 312,240 24×48 (floor level only, so jumping over does not arm it) |
| Exit | (780, 240) |
| Trap | **Collapsing Floor**. Before: identical to safe ground, no cracks. Triggered: shakes 0.25 s, then falls (gravity 1130) and its collision is disabled. After: the pit stays open until respawn, then the segment snaps back |
| Solution | Jump onto the one-way platform from x ≈ 250 → walk right → jump 4 tiles (96 pt) with height advantage to the right floor → door. Sprinting fails (120 pt in 0.25 s) |
| Godot | Segment = AnimatableBody2D (L1) + child Area2D T1 (L5). AnimationPlayer "shake", then a fall tween. `Stage.reset()` restores the transform and collision. One-way = StaticBody2D `one_way_collision` (L6) |
| Tuning risk | Platform top is 72 pt above the floor with a 78 pt apex (6 pt margin). Playtest. Fallback: lower the platform to y 222 |

## Stage 03 — Hidden Danger

**Goal:** core troll #2, Hidden Spikes. Target: 2–5 deaths.

| | |
|---|---|
| Collision | Solid 0,288 840×96 |
| One-way | 360,216 144×12 (two 72-wide platforms) |
| Hazards | Visible spikes 288,276 48×12 · hidden spikes 384,276 72×12 |
| Trigger | T1 reveal 336,120 48×168 (any height, so jumping over still arms it) |
| Exit | (780, 240) |
| Trap | **Hidden Spikes**. Before: floor 384–456 looks flat. Triggered: 3 spikes pop in 0.08 s (hurtbox active at 50 %). After: up for 1.2 s, retract over 0.2 s, re-arm on the next T1 entry |
| Solution | Jump the visible spikes onto the one-way platforms → walk → drop at x ≥ 504 → door. Alternative: trigger from the left, wait 1.2 s, cross |
| Godot | HiddenSpikes Node2D with Area2D hurtbox (L3), monitoring false until armed. AnimationPlayer "pop" / "retract" |

## Stage 04 — Runaway Exit

**Goal:** core troll #3, Moving Exit. Target: 3–6 tries.

| | |
|---|---|
| Collision | Solid 0,288 840×96 · ledge 744,216 96×72 · A2 ledge 24,144 96×24 |
| One-way | P1 360,216 72×12 · P2 192,144 72×12 |
| Triggers | T1→A1 552,192 48×96 · T2→A2 742,120 48×96 |
| Door anchors | A0 (600, 240) floor → A1 (790, 168) on the ledge → A2 (54, 96) on the high ledge above the spawn point (final, no trigger) |
| Trap | **Moving Exit** (2 hops). Hop = 0.35 s arc. The door's Area2D is disabled while hopping, so it can't kill |
| Solution | Approach A0 → door hops to A1 → climb ledge → door hops to A2. Climb P1 → P2 → jump 3 tiles left to the A2 ledge → door |
| Godot | RunawayExit node with `anchors: Array[Marker2D]`, `max_hops = 2`. Tween arc. Reset to A0 on respawn |

## Stage 05 — The Final Trick

**Goal:** finale with Fake Exit. Clearing it unlocks Level 002. Target: 2–4 deaths.

| | |
|---|---|
| Collision | Solid 0,288 432×96 · 504,288 336×96 · high ledge 720,132 120×24 |
| Pit | 432–504 (3 tiles) |
| Hazard | Hidden spikes 672,276 48×12 (under the fake door) |
| Triggers | T1 fake 660,240 60×48 · spring 600,262 24×26 |
| Exits | Fake door at (690, 240) · **real door at (780, 84)** on the high ledge |
| Trap | **Fake Exit**. Before: the door is identical to the real one. Triggered: crumbles into pixels (0.2 s) and 2 spikes pop under the player. After: spikes stay and the door is gone until respawn |
| Solution | Jump the pit → step on the spring (x 600) while holding right → launch (apex ≈ 181 pt) onto the high ledge → real door |
| Godot | FakeExit Area2D (L5) → crumble particles + enable HiddenSpikes. Spring Area2D (L4) sets vy = −640. Real Exit emits `stage_cleared(5)` → `LevelController.complete_level()` → `SaveService.unlock(2)` → Level Complete dialog |

## Flow after Stage 5

Level Complete (board 28) shows "Level 002 unlocked". NEXT goes straight to Level 002 Stage 1; MAP returns to the map and plays the unlock animation on node 002.

## Responsive

See board 34: the stage stays fully visible at 16:9, 19.5:9, 20:9, 21:9 and 4:3. Extra area is filled with extended background and ground bleed.
