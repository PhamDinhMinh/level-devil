# Player Specification — "Nib"

Boards: **04 Player Design**, **05 Player Animation**. Reusable components: `Player/*` (13 frames).

## Identity

Nib is an original tiny ink-dark imp with two horn nubs and a red scarf. It is not derived from any existing game character.
- Body `#16121C`, scarf `#E8483B` (the only saturated cluster, which doubles as a facing and velocity cue), eyes `#FFF6E5`.
- Contrast on `gp-bg` is 12.9 : 1.

## Grid and scale

| Item | Value |
|---|---|
| Character art | 10 × 13 art px = 30 × 39 pt (1 art px = 3 pt) |
| Sprite-sheet cell | 12 × 16 art px, feet at row 14 |
| Origin | Bottom-centre (feet) = art px (5, 13) |
| Collider | CharacterBody2D RectangleShape2D 18 × 33 pt (6 × 11 art px), horns excluded |
| Hurtbox | Area2D 12 × 27 pt (smaller than art, so hits are forgiving) |
| Facing | Right by default. Left = `AnimatedSprite2D.flip_h = velocity.x < 0`. No separate left sprites |

## Movement tuning

Implemented in Phase 2 (`player/player_tuning.tres`); measured values and integration details are in [PHYSICS_TUNING.md](PHYSICS_TUNING.md).

| Parameter | Value |
|---|---|
| Run speed | 165 pt/s (about 6.9 tiles/s), accel 0.06 s, decel 0.04 s |
| Jump | v0 = −420 pt/s, gravity 1130 pt/s², apex 78 pt (3.25 tiles), airtime 0.74 s |
| Variable jump | Releasing early multiplies vy by 0.45 |
| Max horizontal gap | 5 tiles (120 pt) |
| Coyote time / jump buffer | 0.08 s / 0.10 s |
| Fall speed cap | 600 pt/s |
| Spring launch | v0 = −640 pt/s (apex about 181 pt) |

## Animations (10 states)

| # | State | Frames | Timing | Notes |
|---|---|---|---|---|
| 01 | Idle | idle1, idle2 | 2 fps loop | Breath bob, scarf sway |
| 02 | Run | run1, run2 | 10 fps loop | Scarf streams back |
| 03 | Jump | jump | Hold while vy < 0 | Legs tucked |
| 04 | Fall | fall | Hold while vy > 0 | Arms up, scarf rises |
| 05 | Landing | land | 0.08 s, then Idle/Run | Squash, 2 px dust |
| 06 | Death | flash + runtime burst | 0.05 + 0.12 + 0.2 s | Flash → pixel burst → scatter |
| 07 | Respawn | sp1, sp2, idle1 | 0.06 s × 3 | Materialises bottom-up at the spawn point |
| 08 | Victory | victory, idle1 | 0.6 s, 1 hop | Arms up |
| 09 | Enter Door | door (+ fades 55 % / 20 %) | 0.1 s × 3 | Back view fades into the doorway |
| 10 | Surprise | surprise + "!" | 0.4 s | Troll beat (used in trap reveals) |

Sprite sheet column order: idle1 idle2 run1 run2 jump fall land flash spawn1 spawn2 victory door surprise.

## Death and respawn (no dialog)

1. 0.00 s: hit, then the white flash (0.05 s). Flash Effects OFF uses a red tint instead.
2. 0.05 s: pixel burst (0.12 s). The sprite's own pixels fly out radially using 24 pooled nodes for determinism. Screen shake 4 pt / 0.12 s if Screen Shake is on.
3. 0.17 s: scatter and fade (0.2 s).
4. 0.37 s: respawn at the stage spawn (0.18 s).
5. 0.55–0.65 s: control returns. The death counter increments and the stage resets.

Phase 2 measurement: control returns at **0.567 s** (34 frames) after the hit, every time; real-time median 566.7 ms over 100 deaths. The death counter increments at the hit (step 1), and the stage is reset just before the respawn (step 4).

With Auto Retry OFF, the player waits for a tap after step 3. There is still no Game Over dialog.

### Animation lifecycle (Phase 2.1)

Every timed player animation (respawn materialise, door fade) runs on one tracked tween and finishes through a callback tagged with a sequence number. Restart, death, reset or freeze cancels the running sequence and clears leftover visual state: alpha and white flash, facing and `flip_h`, the landing squash timer, the fall-peak height and the animation lock. A restart can never resume an old sequence or keep the old pose. Covered by `test_09_lifecycle.gd` (8 tests).
