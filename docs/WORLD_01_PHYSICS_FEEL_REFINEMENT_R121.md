# World 01 · R1.2.1 Physics Feel Refinement

Phase 4.1.1, step R1.2.1. Branch `feat/world-01-difficulty-rework`. Date 2026-12-14.

**Status: four jump variants in the Physics Lab, waiting for the user to choose.** Production physics is not approved and not changed. The 25 stages, Pencil and R1.3 are untouched.

Why this step: after playing R1.2 the user found P-S much better than Current, but still felt that Nib **jumps higher and stays in the air longer** than in the reference. R1.2.1 re-measures the reference frame by frame and adds four arc variants to the lab.

Related: [R1.2 prototype report](WORLD_01_PHYSICS_PROTOTYPE_REPORT.md) · [R1.1 scale and physics report](WORLD_01_GAMEPLAY_SCALE_AND_PHYSICS_REPORT.md).

Labels: **M-dev** measured on the OPPO; **M-hl** measured headless at a fixed 60 Hz step; **E** estimated.

---

## 1. Summary

- **The user's feeling is right.** With the same capture method on both games, our P-S Nib's head rises **64–66 px** and the reference character's **58 px**. P-S stays in the air ≈ 1 frame longer (451 vs 434 ms) and jumps ≈ 5 px further (110 vs 104–106 px).
- **Why R1.1 got 64 / 0.45 s / 110:** the reference character changes to a tucked leap pose in the air. Its **feet** rise 64 px (the pose pulls them up 6 px), and the pose change shows one frame before the body moves. R1.1 tracked the feet and counted that frame. The body (head) rises 58 px and is in the air ≈ 0.43 s.
- **P-S2 (60 pt / 0.43 s) matches the reference best:**
  - same air time (434 ms);
  - same running-jump distance (105 px);
  - head within 2 px (one capture pixel);
  - per-frame RMS difference 2.7 px, against 6.1 for P-S.
- P-S3 has the right apex but lands ≈ 2 frames early. P-S4 is lower and shorter than the reference.
- Camera matters too. At camera **M** Nib is drawn 1.48× larger on screen than the reference character, so every jump also *looks* 48 % taller in screen pixels. Camera **R** shows the reference's on-screen size (§4).

## 2. Re-measuring the reference

Reference stage `RC-SAW` (long flat floor). QaPlay: key DOWN/UP injected on the phone with < 0.2 ms lateness; capture 800 × 360 at 60 fps (1 capture px = 2 device px). Runs:
- 5 standing jumps: the first press after opening the level was swallowed, so 4 were analysed;
- 4 running jumps (2 right, 2 left): the 2 right-hand jumps were analysed; the left-hand runs went outside the analysed crop.

Our game was captured the same way in the lab at camera R, where 1 pt ≈ 1.0 device px and Nib is 39 px tall, the same as the reference character (38 px).

**Tracking:** the bounding box of the dark character pixels in every frame.
- *Head* = top of the silhouette above its standing line.
- *Feet* = bottom of the silhouette.
- A jump starts and ends where the head is more than 4 px above its standing line. This rule holds for standing and running jumps and is not affected by run-cycle poses.

### 2.1 Reference results (M-dev)

| | Standing (4 runs) | Running (2 runs) |
|---|---|---|
| Head apex | **58 px** (all runs identical) | **58 px** |
| Feet apex | 64 px (leap pose tucks the feet 6 px) | 64 px |
| Silhouette height | standing 38 px; leap pose 32 px | |
| Frames with head > 4 px | 25 | 25 |
| Span (last grounded → first landed frame) | **434–437 ms** | **431–434 ms** |
| Rise / apex plateau / fall (feet) | 13 / 3 / 12 frames | |
| Horizontal distance (centre) | 0 | **104–106 px** |
| Key → first visible change | 40–45 ms | |

Per-frame head height (px), identical in all standing and running runs:

`8 16 24 30 36 40 46 48 52 54 56 58 58 58 56 54 52 50 46 42 38 32 26 18 12`

- **Rise:** 8 px per frame at take-off (≈ 480 px/s), slowing to 2 px per frame near the top.
- **Apex:** 3 frames at the top.
- **Fall:** speeds up to 8 px per frame and lands at ≈ 12 px per frame. The arc is close to a parabola with apex 58 and air ≈ 0.43 s (E).

### 2.2 Height ratios (head-based, H = standing silhouette)

| | Reference | P-S | P-S2 | P-S3 | P-S4 |
|---|---|---|---|---|---|
| Head apex / H | 58 / 38 = **1.53 H** | 1.64 H | **1.54 H** | 1.44 H | 1.33 H |
| Spare over a 48 step (apex − 48) | ≈ 10 (head) / 16 (feet) | 16 | 12 | 8 | 4 |
| Spare over a 15 spike set (apex − 15) | 43 | 49 | 45 | 41 | 37 |

The engine apex is used for our sets (64 / 60 / 56 / 52). The tile (48), spike set (48 × 15), step module and Nib's size are unchanged in all variants.

## 3. Variants in the Physics Lab

Only gravity, jump velocity and spring velocity change. Everything else is the P-S resource, checked by `test_variants_differ_only_in_the_arc`:
- run speed 244 pt/s, acceleration and deceleration;
- instant turnaround, coyote 2 frames, buffer option, no jump cut;
- collider 24 × 36, hurtbox 18 × 30, max fall 600.

The spring velocity is scaled so the spring still lifts Nib 181 pt, so spring geometry stays fair.

| Variant | Gravity pt/s² | Jump v pt/s | Spring v | Apex M-hl | Air M-hl | Running jump M-hl |
|---|---|---|---|---|---|---|
| P-S | 2530 | −569.0 | −957 | 63.97 | 27 f = 0.450 s | 109.8 |
| **P-S2** | 2596 | −558.1 | −969 | 60.06 | 26 f = 0.433 s | 105.7 |
| P-S3 | 2805 | −560.5 | −1008 | 56.07 | 24 f = 0.400 s | 97.6 |
| P-S4 | 2881 | −547.8 | −1021 | 52.09 | 23 f = 0.383 s | 93.5 |

Values are fitted with the player's own split-gravity step at 60 Hz, so the targets hold exactly in whole frames. Files: `player/player_tuning_ps2.tres`, `_ps3.tres`, `_ps4.tres`. These are lab variants, not approved production values.

### 3.1 Measured on the OPPO (same method as the reference, camera R)

| | Head apex | Frames head > 4 px | Span | Running distance | Per-frame RMS vs reference |
|---|---|---|---|---|---|
| **Reference** | **58** | **25** | **434 ms** | **104–106** | — |
| P-S | 64 | 26 | 451 ms | 110 | 6.1 px |
| **P-S2** | **60** | **25** | **434 ms** | **105** | **2.7 px** |
| P-S3 | 56–58 | 23 | 401 ms | 97 | 5.9 px |
| P-S4 | 52 | 22 | 381 ms | 93 | 10.3 px |

![Head height per frame](research/r1-2-1/head_curves.svg)

Per-frame head height (px), the table view of the chart above:

| Frame | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 | 19 | 20 | 21 | 22 | 23 | 24 | 25 | 26 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Ref | 8 | 16 | 24 | 30 | 36 | 40 | 46 | 48 | 52 | 54 | 56 | 58 | 58 | 58 | 56 | 54 | 52 | 50 | 46 | 42 | 38 | 32 | 26 | 18 | 12 | |
| P-S | 10 | 18 | 26 | 32 | 40 | 44 | 50 | 54 | 58 | 60 | 62 | 64 | 64 | 64 | 64 | 62 | 60 | 58 | 54 | 50 | 44 | 40 | 32 | 26 | 18 | 10 |
| P-S2 | 10 | 18 | 26 | 32 | 38 | 44 | 48 | 52 | 56 | 58 | 60 | 60 | 60 | 60 | 58 | 58 | 54 | 52 | 48 | 42 | 36 | 30 | 24 | 16 | 8 | |
| P-S3 | 12 | 20 | 28 | 34 | 40 | 44 | 48 | 52 | 56 | 58 | 58 | 58 | 58 | 56 | 56 | 52 | 48 | 44 | 40 | 34 | 26 | 20 | 12 | | | |
| P-S4 | 10 | 18 | 24 | 30 | 36 | 40 | 44 | 48 | 50 | 52 | 52 | 52 | 52 | 50 | 48 | 44 | 40 | 36 | 30 | 24 | 16 | 8 | | | | |

Data: [research/r1-2-1/head_curves.json](research/r1-2-1/head_curves.json). Run log (text only): [research/r1-2-1/attempts.jsonl](research/r1-2-1/attempts.jsonl).

### 3.2 Steps, spikes, pits and windows (M-hl sweeps, one press per take-off frame)

| | P-S | P-S2 | P-S3 | P-S4 | Reference (R1.1 E) |
|---|---|---|---|---|---|
| Step 24 / 48 / 72 | ✓ / ✓ / ✗ | ✓ / ✓ / ✗ | ✓ / ✓ / ✗ | ✓ / ✓ (4 pt spare) / ✗ | ✓ / ✓ / ✗ |
| Spike set 48 × 15 (frames) | 11 | 10 | 8 | 7 | ≈ 8 |
| Spike set 48 × 12 | 11 | 10 | 8 | 7 | — |
| Spike set 96 × 15 | 0 | 0 | 0 | 0 | impossible |
| Pit 48 | 24 | 23 | 21 | 20 | ≈ 20 |
| Pit 96 | 12 | 11 | 9 | 8 | ≈ 9 |
| Pit 120 | 6 | 5 | 3 | 2 | — |
| Pit 144 | 0 | 0 | 0 | 0 | impossible |

All variants keep the D6 rules: 48 climbs, 72 does not, 96 spike sets and 144 pits are impossible. Lower arcs give narrower windows; none is wider than P-S (`test_variant_windows_not_wider_than_ps`).

The reference windows above are R1.1 estimates made with the 64 / 0.45 s arc. With the corrected reference arc (58 / 0.43 s) they would be slightly narrower. P-S2's remaining 1–3 frames of extra window come from the collider, coyote and hurtbox (R1.2 §10), not from the arc.

## 4. Camera, animation and landing

- **Camera:** at M (0.8) one pt is 1.48 device px, so Nib is 58 px tall on screen and a P-S2 jump moves his head ≈ 89 px. The reference character is 38 px tall and its head moves 58 px. The ratios are the same, but the absolute motion on the phone is 48 % larger. At R (0.54) the on-screen size equals the reference. Worth trying P-S2 with both M and R.
- **Vertical camera follow:** in zones with floors at the world bottom, the lab camera is held by its bottom limit at M and R, so jumps do not move the camera. At K the camera can follow up to ≈ 37 pt during a jump (E, from the camera limits), which makes the jump look smaller on screen. This applies only to the lab camera; the production stages are unchanged.
- **Animation:**
  - The reference switches to a wide, low leap pose (32 px) in the air, which reads as "lower".
  - Nib keeps an upright jump pose with pointed ears, which reads as "taller".
  - This is a look difference, not physics. Changing Nib's art is out of scope (official sprite only); it is noted for the user.
- **Landing:** the reference lands from ≈ 12 px per frame; P-S2 from ≈ 8–10. Both show the standing pose on the first grounded frame.

## 5. Side-by-side video

Synchronised clips (aligned on take-off, the same device scale, ×4 zoom, guide lines at the standing head, the reference apex of 58 px and 65 px):
- reference vs P-S and reference vs P-S2, at 60 fps and in slow motion at 10 fps;
- a stacked clip of both comparisons.

They contain reference-game frames, so they stay **outside the repository** in the session scratchpad, as for every earlier reference capture. The head-curve chart (§3.1) carries the same comparison as data.

## 6. Tests

| Run | Result | Time |
|---|---|---|
| Suite 23, fixed step (23 tests, incl. 7 new) | **23 tests, 208 checks, 0 failed** | 11 s |
| Full suite, fixed step | **302 tests, 6236 checks, 0 failed** | 47 s |
| Real time: `variant_arcs`, `variants_differ`, `lab_` (3), `ps_` (5) | 10 tests, 142 checks, 0 failed | ≈ 2 min |

New tests:
- `test_variants_differ_only_in_the_arc`: all non-arc values equal P-S; spring height equal.
- `test_variant_arcs_measured`: apex ± 0.5, exact air frames, running distance ± 1.5, standing = running height.
- `test_variant_obstacles_ps`, `_ps2`, `_ps3`, `_ps4`: steps, spike and pit windows; D6 rules.
- `test_variant_windows_not_wider_than_ps`.
- `test_lab_switching_and_cleanup` now switches through every variant: each switch reaches the player, keeps the buffer choice, resets Nib at the spawn and leaves one player.

The 22-minute real-time window sweep was not repeated per variant (user instruction). The window sweeps are deterministic at a fixed step.

## 7. For the user to choose

In the lab (DEBUG → PHYSICS LAB → pause → PHYSICS: CURRENT · P-S · P-S2 · P-S3 · P-S4):

1. **Which arc feels most like the reference?** The measurements point to **P-S2**: same air time and distance, head within 2 px. Compare P-S2 against P-S and P-S3 in zones 1, 2, 6 and 14.
2. **Camera:** M or R for the final choice? R matches the reference's on-screen size; M is larger and easier to read.
3. Is anything still "floaty" with P-S2 at camera R? If so, the remaining difference is the pose and art (§4), not the arc.

No production change until the user confirms. Then R1.3 (engine fixes), then R2 (Pencil).
