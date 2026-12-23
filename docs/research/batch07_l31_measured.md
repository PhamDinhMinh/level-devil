# Reference L31 — measured notes (Batch 07, owner's play, passive recording)

Status: **5 / 5 stages measured.** Recorded 2026-12-23, the owner played, Claude recorded passively; all five stages cleared through the door. Five agents
measured one stage each; the lead read frames of every stage ("Cross-check").
Captures: `~/qaplay-runs/batch07/b07_l31_c01` … `c03`, cut into the slices `l31s1a`, `l31s1b`, `l31s2` … `l31s5`, on the office Mac only (not in git). These notes
are meant to be enough without the video.

## Level summary: wheels of spiked balls (reference Part 3, door 1)

One idea: **spiked balls on a circle. The motion is always one plain formula that can be read; the trap is that one step of Nib changes a number in it**
(radius, speed, direction, or what is fixed to the circle). Nib moves as always: 244 px/s, jump 57 px.

| Stage | Task | What changes | Lives | Deaths | R-IDs |
|---|---|---|---|---|---|
| S1 | Down through three storeys that one wheel of 8 balls turns through | Two balls step inward; the wheel turns round; it runs more than twice as fast and the two balls swing out across the door | 15 | 14 | R31-1-… |
| S2 | Get into a ring of 8 balls | It shuts round him, spins 9 times faster and travels to the door by the clock; he must stay inside; a block rises on the last leg | 10 | 9 | R31-2-1…10 |
| S3 | Two rings turning against each other through a flat floor | At the middle the door leaves its place and rides on a circle; he has to stand where it comes through the floor | 2 | 1 | R31-3-1…10 |
| S4 | Along a thin line through two wheels, down a slot, back over islands | Each button lets one wheel fall; the second also closes the last gap and pushes in a slanted roof | 2 | 1 | R31-4-1…11 |
| S5 | No floor: Nib circles round a ring, Left / Right slide the ring | Half-way the circling turns round, once | 7 | 6 | R31-5-1…9 |

31 deaths; the death counter on the map went from 1074 to 1105, which agrees.

## Method and units

Screen px of the 1600 × 720 landscape capture, capture scale 0.35 (one capture px = 2.86 screen px: positions ± 3 px), ≈ 33 ms between samples. Play px =
screen px − 160 (y unchanged). Every motion law was fitted and then compared with the frames (mean errors ≈ 1–2 px; S5 is a simulation of a whole life, 1–12 px).

| Slice | Source | Screen |
|---|---|---|
| l31s1a, l31s1b | c01 → c02 (≈ 1.5 s between them not recorded) | **S1** to the clear at c02 40.65 |
| l31s2 | c02 | **S2** to the clear |
| l31s3 | c02 141.3–183.0 | **S3** to the clear at 178.41 |
| l31s4 | c02 181.0–224.0 | **S4** to the clear at 221.90 |
| l31s5 | c03 | **S5** to the clear at 88.26 |

## Cross-check by the lead (frames read)

- S1, c02 39.3–40.9: two balls far out of the wheel, running after Nib on the ground, one of them at the door just after he is in: confirmed.
- S2, c02 100.2–112.9: the slow wide ring, the tight ring round Nib on the shelf, in the shaft and on the ground, the block under him on the last leg: confirmed.
- S3, c02 167.4–177.9: door on the floor at the right, gone after he passes the middle, then above, below, on the floor at the right, and coming down on the left
  where he waits; the inner ring looks the same every 1.5 s (45° at 30°/s): confirmed.
- S4, c02 211.0–218.1: left wheel in the air falling, two of its balls lying on the island; right wheel falling, ledge closed to the wall, slab out, one ball
  lying on the right block: confirmed.
- S5, c03 76.4–87.7: the balls' places, the ring sliding through them, Nib on his circle, the way round reversed on the right half: confirmed.

---

## S1 (a wheel of eight spiked balls turns across three storeys; it is always the same clock, and three places on the way change it: two balls step inward, the wheel turns round, then it runs more than twice as fast and the two balls swing far out) — cleared by the owner (recording `b07_l31_c01`, `b07_l31_c02`)

Owner's play, recorded passively. Times are seconds of the source chunk. c02 time = c01 time − 241.468 (≈ 1.5 s between the slices are not recorded, in the middle of life 14).
The stage opens at c01 40.44 (first input 52.78). In the door c02 **40.65**, devil transition c02 ≈ 42. **15 lives, 14 deaths, 1 clear**; every death is a ball. Clearing life c02 19.75 → 40.65 = **20.9 s**.
Positions are screen px (± 2–3 px); play px = screen px − 160. Samples ≈ 33 ms apart. **All ball positions follow one formula** (below); it was compared with every fully visible ball
in every frame with Nib alive: 21 061 ball sightings, mean error **0.9 px**, 99 % within 2.8 px, largest 10 px.
Recording holes over 0.09 s: c01 41.84 (0.15), 46.93 (0.12), 52.03 (0.32), 67.67 (0.22), 73.00 (0.10), 93.67 (0.25), 224.18 (0.18); c02 41.77 (0.12).

### Geometry (px)

| Element | x | y | Notes |
|---|---|---|---|
| Room (air) | **296–1304** | 0–528 | walls left and right, same brown as floors and balls (≈ 171,125,80); air ≈ (254,173,76); no ceiling in the picture |
| Floor 1 (top) | 296–**1256** | **144–192** | gap at the right end 1256–1304 (48 px) |
| Floor 2 | **344**–1304 | **336–384** | gap at the left end 296–344 (48 px) |
| Ground | 296–1304 | top **528** | no gap |
| Spawn | centre 367 | feet 144 | on floor 1, left |
| Door | 1208–1256 (centre 1232) | 480–528 | normal grey door, never moves |
| **Wheel centre** | **800** | **336** | = middle of the room, on the top edge of floor 2 (circle fit over 973–2833 points: 800.0 / 336.0 every time) |
| Balls | 8, each ≈ **48 × 48** spiked | | drawn in the terrain colour, pass **behind / through the floors** without stopping: inside a floor they cannot be seen |
| Outer radius | **192** (fit 192.0) | | outer balls reach x 608–992, y 144–528 (centres): top = floor 1's top edge, bottom = the ground line |
| Inner radius | **96** (fit 96.0) | | after trigger A |
| Far radius | **405** (404–406) | | after trigger C |

```
x    296  344                      608       800       992                    1256 1304
      |                                  o (90)                                 |   |
144  N============================ o ====== O ====== o =======================  [gap]|   floor 1   N -> right
      |                       (135)                 (45)                           |
      |                                   i                                        |
336  [gap]========================O=======+=======O================================|   floor 2   left <- N
      |                         (180)     i      (0)                               |
      |                       (225)                 (315)                    [door]|
528  ============================= o ====== O ====== o ===================== 1208-1256   ground   N -> right
      trigger B (ground) x 480            (270)      C (ground) x 960   A (floor 2) x 932
      O/o = the eight balls at the spawn moment (slot numbers in degrees); i = the two inner places after A
```

**Nib in this stage:** usual. Walk 245 px/s (median of 527 windows), every jump rises 57 px (head), 0.40–0.44 s from leaving the floor to landing, ≈ 97–107 px far at full walk (54 jumps). Controls normal.

### The motion (formula)

`x = 800 + r·cos θ`, `y = 336 − r·sin θ`, `θ = slot + φ` (degrees, positive = counter-clockwise on the screen). One φ for all eight balls.

| Slot (θ at the spawn) | 0 | 45 | **90** | 135 | 180 | 225 | **270** | 315 |
|---|---|---|---|---|---|---|---|---|
| Place at the spawn | 992,336 | 936,200 | **800,144** | 664,200 | 608,336 | 664,472 | **800,528** | 936,472 |
| r | 192 always | 192 | **192 → 96 → 405** | 192 | 192 | 192 | **192 → 96 → 405** | 192 |

| Phase | φ | r of balls 90 and 270 |
|---|---|---|
| 1: from the moment Nib appears (t0) | φ = **+30 °/s** × (t − t0), from φ = 0 | 192 |
| 2: after A (tA) | unchanged | 192 → 96 at 192 px/s, **0.50 s**, linear |
| 3: after B (tB) | **−30 °/s** from the φ reached | 96 |
| 4: after C (tC) | **−70 °/s** from the φ reached | 96 → 405 at **241 px/s**, ≈ **1.28 s**, linear, then stays 405 |

One turn = 12.0 s in phases 1–3, 5.14 s in phase 4. Rim speed at r 192: 100 px/s, in phase 4 235 px/s; the far balls at r 405: ≈ 495 px/s.
A ball passes a given place of the outer circle every 1.5 s in phase 1. From A on the outer circle has six balls and **two holes of 90°** (at slots 90 and 270): 1.5, 1.5, 3.0 s, …; in phase 4: 0.64, 0.64, 1.29 s.

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R31-1-1** | **The wheel is a clock** | time since Nib appears | eight balls, 45° apart, r 192, **+30.0 °/s** (29.98–30.08 in 15 lives), whether Nib stands, walks or jumps. On floor 1 the balls come **towards** Nib (top runs left); on the ground they run right, **with** him | life 1: 12.3 s standing (c01 40.45–52.78), same line; all lives |
| **R31-1-2** | **Two balls step inward (A)** | Nib centre x ≤ **932** (930–933) going left on **floor 2**, 7 of 7 lives; on the floor (feet 326–337) or in a jump (feet 289). Passing 932 on floor 1 does nothing (10 of 10) | no delay seen. Balls **90 and 270** (always these two, whatever their place at that moment) slide along their spoke 192 → **96 px** at 191 px/s (190–193) in **0.50 s**, and keep turning with the wheel. The other six stay | starts c01 72.848, 119.997, 145.129, 199.801, 213.382; c02 5.064, 25.496 = 10.0, 7.1, 5.7, 7.0, 7.2, 7.1, 5.7 s after the spawn |
| **R31-1-3** | **The wheel turns round (B)** | Nib centre x ≥ **480** (478–481) going right on the **ground**, 6 of 6 lives. Passing 480 on floor 1 (15 lives) or floor 2 (6 lives) does nothing | all eight, from one sample to the next, **+30 → −30.0 °/s**, no slowing down. On the ground the balls now come **towards** Nib | c01 83.960, 124.511, 149.507, 220.835; c02 12.936, 35.256 = 21.1, 11.6, 10.0, 14.6, 15.0, 15.5 s after the spawn |
| **R31-1-4** | **The wheel races and two balls swing out (C)** | Nib centre x ≥ **960** (959, 960) going right on the **ground**, 2 of 2 lives. Passing 960 on floor 1 or 2 does nothing | both from the same moment, no delay seen: φ −30 → **−70.0 °/s**; balls 90 and 270 go out along their spoke 96 → **405 px** at 241 px/s in ≈ 1.28 s and stay on that circle. They cross floors and walls and sweep over the ground in front of the door (at r 405 the ball is at ground height, y ≈ 505, at x ≈ 1168), one of the two every 2.57 s | c01 178.784; c02 39.600 |
| **R31-1-5** | **Each change works once per life** | — | life 3: after B he goes back over 480 (84.18) and over it again (85.98): the wheel keeps −30 °/s to his death 21 s later. A was never crossed twice: UNKNOWN | c01 84.18–107.45 |
| **R31-1-6** | **Balls kill** | touch | last living sample: ball centre 16–34 px from the nearest edge of Nib's picture (box ≈ 17 × 37), so the kill comes at about ≤ 20–24 px = the drawn ball. Passing at 25 px survived many times (life 7: 8+ balls over his head at x 639 on the ground) and single samples at 19–24 px. The wheel goes on during the death | 14 deaths |
| **R31-1-7** | **Everything resets** | death | 1.0–1.7 s after the death (once 4.5 s, life 7) the wheel stands still at φ = 0 with all balls at r 192, for ≈ 0.25–0.35 s; it starts in the sample in which Nib appears | all lives |
| **R31-1-8** | **Nothing else moves** | — | floors, ground and door never change; no part of the picture is left unexplained by the formula (checked in all frames) | both slices |

### Attempts

| # | Spawn | Death | Killed by (slot) | How far (Nib x) and how |
|---|---|---|---|---|
| 1 | c01 40.44 | 55.57 | 0, floor 1 | 749; watches 12 s, walks right into the ball coming towards him |
| 2 | 57.14 | 61.19 | 315, floor 1 | 819; jumps one ball, lands before the next |
| 3 | 62.83 | 107.49 | 0, ground | 833; first to reach floor 2 (67.4) and the ground (83.2). A 72.85, B 83.96. Waits at 507 and 616, jumps, stands at 833, ball comes from the right |
| 4 | 109.01 | 111.19 | 0, floor 1 | 881; after one jump, ball rises out of the floor under him |
| 5 | 112.90 | 129.34 | 45, ground | 699; A 120.00, B 124.51; jumps into the ball |
| 6 | 130.81 | 137.78 | 180, floor 2 | 1001 going left, before A; jumps up into the outer ball at the right rim |
| 7 | 139.47 | 179.88 | **270, ground, swinging out** | 1116; A 145.13, B 149.51, stands at 639 from 159 to 176.8 (safe), C 178.78, **stops at 1105–1116** and is hit from above 1.07 s after C |
| 8 | 184.65 | 191.04 | 180, floor 2 | 1024 going left, before A; walks into it |
| 9 | 192.80 | 200.55 | **270, floor 2, on the inner circle** | 757; walks on left after A (199.80), meets the ball that has just stepped in |
| 10 | 201.97 | 204.16 | 0, floor 1 | 864; ball rises out of the floor |
| 11 | 206.20 | 226.35 | 0, ground | 793; A 213.38, B 220.84; jumps one ball, stands, next one comes from the right |
| 12 | 227.72 | 229.92 | 0, floor 1 | 873; ball rises out of the floor |
| 13 | 231.31 | 237.91 | 180, floor 2 | 1016 going left, before A; walks into it |
| 14 | 239.43 | c02 18.43 | 0, ground | 819; A c02 5.06, B 12.94; jumps one ball, stands, next one comes from the right |
| **15** | c02 19.75 | **cleared 40.65** | — | — |

Totals: floor 1 five (slot 0 four times, 315 once), floor 2 four (outer ball at the right rim three, inner ball one), ground four on the wheel, one by a ball swinging out. The "Skip >>" offer is there from life 5 on.

### Winning route (life 15, c02; clock = s after the spawn)

| Time | Clock | Input | Nib x | What happens |
|---|---|---|---|---|
| 19.77 | 0.0 | Jump, then Right held | 367 | runs right on floor 1 |
| 21.34 | 1.6 | Jump, Right held | 739 → ≈ 845 | over the first ball at the top |
| 21.81 | 2.1 | Jump, Right held | 853 → ≈ 950 | over the next one, runs on to the gap |
| ≈ 23.5–24.1 | 3.8 | release, 23.71 Left | 1281 → 1176 | falls through the right gap, on floor 2 at ≈ 23.98 |
| 24.71–25.11 | 5.0 | nothing | 1039 | waits just outside the wheel |
| 25.11–26.12 | 5.4 | Left | 1027 → 781 | slips in behind an outer ball; **A at 25.50**; stops in the middle of the inner circle |
| 26.12–32.07 | 6.4 | short steps (773 → 816 → 736 → 670) | 660–816 | stands at 773–816 from 26.1 to 30.3 while the inner balls go round him, then moves out to the ring between the circles |
| 32.07–34.37 | 12.3 | Left | 659 → 307 | out of the wheel, falls through the left gap (≈ 33.5), ground at 33.84 |
| 34.57–35.51 | 14.8 | Right | 313 → 541 | **B at 35.26**; waits at 541–591 |
| 37.55 | 17.8 | Right, 37.88 Jump | 591, 673 → 773 | over a ball coming from the right, lands ≈ 38.28 |
| 38.62–38.85 | 18.9 | Right | 793 → 847 | |
| 39.05 / 39.18 | 19.3 | Jump on the spot / + Right held | 856 → 933 | over the next ball, lands ≈ 39.48 |
| 39.48–40.05 | 19.7 | Right held | 933 → 1071 | **C at 39.60, does not stop** |
| 40.05 | 20.3 | Jump, Right held | 1071 → 1178 | clear of the wheel; the far ball (slot 90) is still up on the right |
| 40.65 | 20.9 | — | 1207 | in the door; 0.2 s later that ball sweeps past in front of the door (1164,493 at 40.85) |

In both lives with C a ball of the pair was on the right side (θ 65° and 53° at C), about 1.1–1.3 s from the ground in front of the door: Nib needs ≈ 1.0 s from C to the door at full walk. Who stops, dies (life 7).

### Safe places

Seen: floor 1 left of the wheel (12 s, x 367); floor 2 right of it (x ≈ 1040–1110); ground x 541–639 before the wheel (639 for 17.6 s: balls pass 25 px from his head); floor 2 at x 773–816 inside the inner circle (4.2 s).
Calculated from the formula with a 24 px ball, not tried on purpose: on floor 2 centre x 800 ± 54 (inside the inner circle) and ≈ 800 ± 128–156 (between the circles, x 644–672 and 928–956); on the ground x ≤ 640 and x ≥ 960 until C.
On the ground between, there is no safe place to stand: every death at x 793–833 was a stop after a good jump.

### Observation versus inference

- **Solid:** the formula. Second test with nothing fitted per life (start = first sample with Nib; A, B, C = the samples in which his x passes 932, 480, 960): mean error per life 0.7–3.6 px
  (life 10 left out: its first clean sample was 0.15 s late). Fully visible places: 20 072 predicted, 58 without a ball within 9 px, nearly all of them partly under a floor edge or in life 11 after c01 224.2.
- **Solid:** time, not Nib, drives the wheel; A, B, C are places, not times (time after the spawn 5.7–10.0 s for A and 10.0–21.1 s for B, x the same within ± 2 px).
- **Observed once:** in life 11 the wheel is ≈ 9 px (≈ 0.09 s) behind the formula after the recording hole at c01 224.18. Inference: the game itself stuttered there. The very first sample of c02 is also 8 px off (time stamp at the start of the recording); the next ones fit.
- **Inference:** the triggers look at x inside one storey. A fired once in the air; B and C were only seen on the ground.
- **Inference:** the true trigger lines may be tile lines met by Nib's front edge (488 and 968 to the right, 920 to the left, tiles of 48 px from x 296): the measured centres are 8, 8 and 12 px before them. Building with the measured centres is safe.
- **Inference:** "behind the floor". Balls and floors have the same colour; in front or behind cannot be told. A ball half out of floor 1 kills (lives 1, 2, 4, 10, 12).
- **Inference:** far radius 405: 192 + 213 or 96 + 309 has no round tile number; measured 404–406 on the full circle of life 7 (c01 180.1–184.2).

### UNKNOWN

- Whether A can fire again after going back over 932, and what B or C would do without A before them (never possible to see: the way passes A, B, C in this order).
- What happens after C if Nib goes back left of 960.
- Whether x ≈ 1232 in front of or inside the door is safe from the far balls for someone who stands there (nobody did).
- Any fourth change after C: none in 5.5 s (life 7, dead since 1.1 s) and 2.5 s (life 15, in the door).
- Whether a ball completely inside a floor can kill through it: no case.
- Exact contact shape of a ball (circle or box); only the 20–24 px estimate.

---

## S2 (a ring of eight spiked balls: get into it, then stay inside while it travels to the door) — cleared by the owner (recording `b07_l31_c02`, slice `l31s2`)

Eight spiked balls stand on a circle that turns slowly just left of Nib's spawn, over the shelf. Nib has to walk in through a gap. When he reaches x ≈ 1078
the ring shuts: it shrinks, spins nine times faster, and one second later sets off on a **fixed, timed journey**: left along the shelf, down the shaft, right along
the ground, and it stops exactly around the door. **It does not follow Nib**; it looks so only because Nib survives only inside it. On the last leg a block rises
out of the ground in the middle of the way and makes him jump, inside the moving ring.

Owner's play, recorded passively. Times are seconds of chunk c02. Stage visible from ≈ 43.9 (transition), first input 49.5, in the door **114.35**; the ring is still seen turning to 115.4, then the advertisement.
**10 lives, 9 deaths, 1 clear.** Clearing life 100.30 → 114.35 = **14.05 s**. Positions are screen px (± 3); play px = screen px − 160. Samples ≈ 33 ms; no recording hole over 0.1 s
between 43.9 and 115.4 (largest 0.08 s at 53.08). Room colour (254,173,76), terrain and balls (171,125,80).

### Geometry (px)

The picture is a frame of 23 tiles of 48 px, x 248–1352; outside it (160–248 and 1352–1440) the room colour is drawn. Tile lines: x = 248 + 48k, y = 48k.

| Element | x | y | Notes |
|---|---|---|---|
| Left wall / right wall | 248–296 / 1304–1352 | 0–576 | to the top of the picture |
| Shelf (upper floor) | 344–1304 | 144–192 | joined to the right wall; gap 296–344 at its left end = the way down |
| Hanging wall | 392–440 | 192–384 | under the shelf; right side of the shaft |
| Shaft | 296–392 | 192–432 | open to the right under the hanging wall (384–432 high opening) |
| Step 1 / 2 / 3 / 4 (three dashes each, ≈ 6–8 thick) | 296–344 / 344–392 / 296–344 / 344–392 | top 240 / 288 / 336 / 384 | one tile wide, zigzag left-right-left-right; Nib stands on them and walks off the side |
| Ground | 296–1304 | 432–576 | flat |
| Spawn | centre 1284 | feet 143 | on the shelf, 20 px from the right wall |
| Ring at the start | centre **(1040, 120)**, radius **192** | | ball centre height = 24 above the shelf |
| Balls | 8, every 45°, ≈ 48 × 48 (17 × 17 capture px, teeth included) | | the sprite itself does not turn |
| Block (hidden at first) | **824–872** | rises to top **384** | one tile, on the ground |
| Door | 1209–1257 (centre 1232) | 384–432 | never moves |

```
y 120           o  o  o   ring R 192, centre 1040                      N spawn 1284
y 144     |   =========================================================|   shelf 344-1304
y 240     |---  #                                                      |   step 1 296-344
y 288     |  ---#  hanging wall 392-440                                |   step 2 344-392
y 336     |---  #                                                      |   step 3
y 384     |  ---               [block 824-872]                 [door]  |   step 4; door 1209-1257
y 432     |============================================================|   ground
path of the ring centre: (1040,120) --> (344,120) --> (344,408) --> (1232,408) = door centre
```

### The motion law (all balls, one formula)

s = the time of the spawn (0.29 s after the reset picture appears), T = the moment Nib gets to x ≈ 1078. Angles in degrees, screen y down, so a falling angle = **counter-clockwise on screen**.
Ball k (k = 0…7): `x = cx + R·cos(φ + 45k)`, `y = cy + R·sin(φ + 45k)`. All balls share centre, radius and spin; only the 45° step differs.

| Clock | Centre (cx, cy) | R | φ |
|---|---|---|---|
| before s | (1040, 120) | 192 | 0, standing still (ball 0 at (1232, 120), between Nib and the ring) |
| s → T | (1040, 120) | 192 | −**20**°/s·(t − s) (ball speed 67 px/s) |
| T → T + 0.25 | (1040, 120) | 192 → **144**, linear | from T on: **−180**°/s (ball speed 452 px/s), never stops again |
| → T + 1.0 | (1040, 120) | 144 | ″ |
| T + 1.0 → T + 4.5 | cx 1040 → **344**, linear, **199 px/s**, 3.5 s | 144 | ″ |
| → T + 5.5 | (344, 120), waits 1.0 s | 144 | ″ |
| T + 5.5 → T + 7.9 | cy 120 → **408**, linear, **120 px/s**, 2.4 s | 144 | ″ |
| → T + 8.0 | (344, 408), waits 0.1 s | 144 | ″ |
| T + 8.0 → T + 12.0 | cx 344 → **1232**, linear, **222 px/s**, 4.0 s | 144 | ″ |
| after T + 12.0 | (1232, 408) = door | 144 | ″ (watched to T + 13.3) |

No easing anywhere (straight-line fit leaves ≤ 2 px while Nib lives), no breathing, no lag.

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R31-2-1** | **A slow ring bars the way** | spawn, 10 of 10 lives | 8 balls, centre (1040, 120), R 192, φ = 0 at the spawn, −20°/s (fits −19.9 … −20.2). The same in every life. A gap (22.5° between two balls) is at Nib's height at **1.125 s + n · 2.25 s** after the spawn; free width there ≈ 147 − 48 = 99 px. It waits for ever (5.7 s watched in life 1) | spin starts 44.077, 51.862, 53.538, 64.478, 68.185, 79.604, 81.506, 90.743, 98.763, 100.303 |
| **R31-2-2** | **The ring shuts on him** | Nib centre x ≤ **≈ 1078** (last sample before 1081–1087, first after 1071–1079; interpolated 1075–1080), walking left, 5 of 5 lives; the other 5 lives died at x ≥ 1213 and it never happened | no delay seen: R 192 → 144 in **0.25 s** (190 px/s) and the spin jumps from −20 to **−180°/s** in the same moment | T = 55.268, 69.658, 83.261, 92.416, 102.073 |
| **R31-2-3** | **It travels left** | **time: T + 1.0 s** (0.98–1.00), 5 of 5; Nib was standing or walking anywhere from 924 to 996 | centre 1040 → 344 in 3.5 s, 199 px/s. **Nib's stops, steps and fall do not change it** (he stood still through its first 0.5–0.6 s in lives 3, 8, 10) | 56.258, 70.640, 84.264, 93.418, 103.077 |
| **R31-2-4** | **It waits, then goes down the shaft** | **time: T + 5.5 s** (5.49, 5.50, 5.50; 3 of 3 lives that lived so long) | rests 1.0 s at (344, 120), then centre y 120 → 408 in 2.4 s, 120 px/s. During the rest the lowest balls pass right under step 1 | 60.754, 75.158, 107.568 |
| **R31-2-5** | **It goes right to the door** | **time: T + 8.0 s** (7.99, 8.00; 2 of 2) | after 0.1 s of rest, centre x 344 → 1232 in 4.0 s, 222 px/s (a little slower than Nib), then stays around the door, still spinning | 77.643, 110.077 |
| **R31-2-6** | **A block rises in the way** | one life only: start **111.55** (± 0.015) = **T + 9.48 s**, Nib centre x ≈ **619**, ring centre ≈ 671. Nib's place or the clock: UNKNOWN | 48 × 48 at x 824–872 comes **up out of the ground** 432 → 384, linear, **0.40 s** (120 px/s). Solid: Nib was stopped at x 814; can be jumped. Stays to the end. Balls pass through it | rise 111.55–111.95; Nib against it 112.35–112.58 |
| **R31-2-7** | **Balls go through everything** | — | shelf, walls, steps, block and ground do not stop them and hide them (same colour); they are also drawn outside the frame (x < 248, x > 1352) | everywhere, e.g. 59.5–62.6, 114.2–115.4 |
| **R31-2-8** | **A ball kills** | touch; also from above, below and behind | last sample before death: ball centre 24–39 px from the edge of his 14 × 36 body (19 in the jump of life 1), next sample dead. **Safe:** Nib standing on step 1 at x 309–321 while balls pass under his feet, ball centre only 16–18 px below his feet line (teeth reach ≈ 8 px over it): 4 of 4 lives that stood there (3, 5, 7, 10). So the hit shape is smaller than the picture, at least at the feet | deaths below; safe 60.2–60.7, 74.6–75.2, 88.2, 107.0–107.6 |
| **R31-2-9** | **Death stops the script, not the ring** | death | picture shakes ± 4 px ≈ 0.5 s; the balls keep spinning and a leg that has begun **runs on to its end**, but **the next leg does not begin** (3 of 3: down leg missing after 88.67 and 97.09, right leg missing after 62.87) | 62.9–64.2, 78.2–79.3, 88.7–90.4, 97.1–98.4 |
| **R31-2-10** | **Everything resets** | death | the reset picture comes 1.2–1.8 s after the death (3.1 s once), with ring at φ = 0, R 192, no block; Nib and the spin start 0.29 s later | all lives |

What it means for play: the surely free room inside the closed ring is a circle of ≈ 100 px round the moving centre (for Nib's body centre). While alive he was never more than 118 px from it (shelf, a moment between two balls), 108 in the shaft,
106 on the ground. The gaps of the closed ring (110 px centre to centre, ≈ 62 free, passing at 452 px/s) were never used. Only the distance to the centre counts. On the shelf leg he must average 199 px/s left, then be on step 1 for the wait, then go down four steps in ≈ 2 s, then run right at 222 px/s average including the jump over the block.

**Nib in this stage:** walks 241–246 px/s (13 runs of 0.5–2 s; one 238), jump rises 57 px (head; 2 flat-ground jumps, sampled), 0.43 s from Jump lit to the landing on flat ground. Same as usual; controls normal.

### Attempts

| # | Spawn (spin starts) | Trigger T | Death | Killed by | How far and how |
|---|---|---|---|---|---|
| 1 | 44.08 | — | 49.79 | ring, upper ball at (1215, 42) | waits 5.4 s, goes at the right moment (gap at floor height) but **jumps** at 1239 and hits the ball above; 1213 |
| 2 | 51.86 | — | 52.10 | ball 0 | walks at once into it, 1267 |
| 3 | 53.54 | 55.268 | 62.87 | upper ball going down with the ring | all along the shelf, step 1, step 2; leaves step 2 to the left too late, ball comes on his head at (341, 289), 100 px above the centre |
| 4 | 64.48 | — | 64.81 | ball 0 | walks at once, 1263 |
| 5 | 68.19 | 69.658 | 78.15 | trailing ball on the ground leg | reaches step 4, goes back left as the ring leaves right; hit from the left at (351, 380) |
| 6 | 79.60 | — | 79.82 | ball 0 | walks at once, 1267 |
| 7 | 81.51 | 83.261 | 88.68 | lower ball | steps off step 1 to the right 0.1 s before the ring starts down; (367, 237) |
| 8 | 90.74 | 92.416 | 97.09 | lower ball sweeping step 1 | falls from the shelf to step 1 along the left wall while a ball passes there, (309, 217) |
| 9 | 98.76 | — | 98.83 | ball 0 | walks with the button already held, 1267 |
| **10** | 100.30 | 102.073 | **cleared 114.35** | — | — |

### Winning route (life 10; Nib centre, feet; ring centre)

| Time | T + | Input | Nib | Ring centre | What happens |
|---|---|---|---|---|---|
| 100.32–101.25 | | nothing | 1284, 143 | 1040, 120 | waits 0.95 s for the gap |
| 101.25–102.59 | | Left | 1274 → 950 | | crosses the ring line x 1232 at spawn + 1.15 s; T at 1078 |
| 102.59–103.56 | +0.5 | nothing | 944 | 1040 → 943 | stands, the ring starts and comes over him |
| 103.56–106.67 | +1.5 | Left in five pushes with short stops (104.43–.63, 105.06–.23, 105.53–.73, 105.97–106.17, 106.37–.53) | 939 → 333 | 943 → 344 | keeps close to the centre, steps off the shelf end |
| 106.67–108.27 | +4.6 | nothing | 321, 240 | 344, 120 → 204 | on **step 1**: waits out the 1.0 s rest and the first 0.7 s of the way down |
| 108.27–108.44 | +6.2 | Right | 324 → 364, to step 2 (375, 288) | 204 → 224 | |
| 108.81–109.11 | +6.7 | Left | to step 3 (309, 336) | 268 → 304 | |
| 109.31–109.61 | +7.2 | Right | to step 4 (382, 384) | 328 → 364 | |
| 109.74–109.98 | +7.7 | Left | 381 → 324, falls to the ground | 381 → 408 | goes round the lower end |
| 110.11–110.55 / 110.81 → | +8.0 | Right, a stop of 0.27 s, Right held to the end | 319 → 424 / 439 → | 352 → 449 / 508 → | under the hanging wall |
| 111.55 | +9.48 | | 619 | 671 | block rises |
| 112.35–112.51 | +10.3 | Right held | 814 | 850 → 886 | pressed against the block |
| 112.515–112.60 | +10.44 | + Jump | 814 → 884 | | over the block; he is now left of the centre by up to ≈ 90 |
| 113.986–114.14 | +11.9 | + Jump | 1151 → 1240, feet 369 at the top | 1213 → 1232 | jumps **down into the door from above**; in at 114.35 |

### Prediction check

The formula was run with the round numbers of the table; per life only s and T were set from that life. Compared with every fully visible ball of all ten lives (6 993 ball positions, first 0.6 s of shaking after a death left out):
**mean error 1.5 px, 95 % ≤ 4.0 px, worst 9.1 px**; clearing life alone: slow 0.7, left 1.6, down 1.3, right 1.2, at the door 1.4 px (worst 6.1). Phase error mean 0.5°, worst 2.1°. One capture pixel is 2.9 px and a time error of
5 ms is already 2.3 px at 452 px/s, so nothing is left over to explain.

### Observation versus inference

- **Observed:** all positions, speeds, times and the ring numbers; that Nib's standing still, dropping and dying in a leg do not alter that leg; the block's rise; safe balls under step 1.
- **Rejected by the numbers:** centre = Nib now, Nib some time ago, or smoothed Nib (life 3: Nib stands at 996 from 55.6 to 56.9 while the centre rests at 1040, then goes 1040 → 917 past him; in the shaft he stands still 1.5 s while it rests and then leaves; after a death it goes on alone at the same speed). No dependence on facing, jumps or buttons.
- **Inferred:** legs after T are pure time (the delay is the same to 0.01–0.02 s in 5, 3 and 2 lives with Nib in different places); "next leg does not begin after a death" (3 cases) read as a stopped script; the trigger is his place and not the time since the spawn (T − s was 1.47–1.77 s, x always the same).
- Steps read as one-way because they are thin dashes; only walking off them and standing on them was seen.

### UNKNOWN

1. Whether the block is set off by Nib's x (≈ 619) or by time (T + 9.48): one life only.
2. Whether Nib's own x triggers at 1078 with his centre or with an edge; whether a jump over that place counts (he always walked).
3. Exact hit shapes of ball and Nib (only the ranges of R31-2-8).
4. Whether the steps let him through from below, and whether they can be left downwards (never tried).
5. What the ring does if Nib is outside it but alive after T (never happened), or goes back over x 1078 to the right.
6. Whether the block hurts or lifts Nib if he stands on x 824–872 when it rises.

---

## S3 (two rings of spiked balls turn against each other through a flat floor; when Nib passes the middle the door leaves its place and joins the outer ring, the other way round) — cleared by the owner (recording `b07_l31_c02`)

Owner's play, recorded passively. Times are seconds of chunk c02 (slice `l31s3`, 141.3–183.0 s). Scene opens c02 144.8–145.0, first input **148.45**, in the door **178.41** (last frame with Nib outside 178.380), devil transition from 179.75. **2 lives, 1 death, 1 clear.** Clearing life 162.97 → 178.41 = **15.4 s**.
Positions are screen px (± 2–3 px); play px = screen px − 160. Samples ≈ 33 ms apart. Recording holes: 160.316 → 160.416 (0.10 s) and 179.55 → 179.65 (0.10 s); none at the trigger, the death or the entry.
**There is no trap in this stage that depends on chance or on how fast Nib walks: one closed formula per object, started by the life and changed once by Nib's position.** It was checked against every frame (see "Check of the formulas").

### Geometry (px)

| Element | x | y | Notes |
|---|---|---|---|
| Floor | 160–1440 | **336–384** | one flat slab, 48 thick, whole width, no gap; no walls, no ceiling, nothing else solid. The room colour goes on below it |
| Centre of everything (**C**) | **800** | **336** | middle of the room, exactly on the walking line. Nothing is drawn there |
| Spawn | centre 367 | feet 336 | Nib 14–20 wide, 40 high |
| **Inner ring**, 8 balls | radius **192** (4 tiles) round C | — | every 45°. Cuts the walking line at x **608** and **992** |
| **Outer ring**, 4 balls | radius **360** (7.5 tiles) round C, later **432** (9 tiles) | — | every 90°. Cuts the walking line at x **440** and **1160**, later **368** and **1232**. Top and bottom (y −24, 696; later −96, 768) are partly or wholly outside the picture |
| Ball | 48 × 48 | | 12 spiked balls in all, same brown as the floor (≈ 171,125,80), room ≈ 254,173,76. Upright, the picture does not spin. Hidden while inside the floor (same colour) |
| Door | **1256–1304** (centre 1280) at first | 288–336 (centre 312) | normal door, 48 × 48. Later its centre is on a circle of radius **432** round C; it always stays upright. It passes behind the floor; balls are drawn in front of it |

```
                 o(270)                          o = outer ball (4)   i = inner ball (8)
            .            .
        .      i  i  i      .                    outer ring: clockwise on the screen
      .     i           i     .                  inner ring: counter-clockwise
y 288      |                  .    |                                     [door]
y 336  N   o     i     C     i     o             T = trigger x 862-864    1280
     =======================================T================================
x     367 440   608   800   992  1160
        .     i           i     .                door after the trigger: counter-clockwise,
          .    i   i   i      .                  radius 432, crosses the floor at x 368 and 1232
                 o(90)
```

**Angles** below: degrees, 0 = right of C, 90 = below C, 180 = left, 270 (= −90) = above; position = (800 + r·cos a, 336 + r·sin a), y downwards. So a growing angle turns **clockwise** on the screen.

**Nib in this stage:** the usual one. Walk 243–249 px/s both ways; every jump lifts the head 297 → 240 = **57 px**, button held 0.10–0.20 s; ≈ 0.45 s from the first frame with Jump lit to the landing (4 jumps, all from the floor). Slides ≈ 10–18 px after the button is let go. Controls normal.

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R31-3-1** | **The inner ring turns** | start of the life: **t0 = the moment Nib is whole at the spawn** (145.05; 162.99), no input needed | 8 balls k = 0…7, radius 192, **a = 45k − 30·(t − t0)**: **counter-clockwise, 30°/s** (30.0 fitted in both lives), one turn 12 s, ball speed 100 px/s. At t0 balls stand at 0, 45, 90 … 315. Goes on without change through the trigger, the death and the entry | whole slice, 145.05–162.67 and 162.99–179.9 |
| **R31-3-2** | **The outer ring turns the other way** | same t0 | 4 balls k = 0…3, radius 360, **a = 90k + 30·(t − t0)**: **clockwise, 30°/s**, ball speed 188 px/s. At t0 at 0, 90, 180, 270. On the left (x 440) balls come **up** out of the floor, on the right (x 1160) they go down into it | 145.05–154.41, 162.99–167.74 |
| **R31-3-3** | **The door runs away and joins the ring** | **Nib's centre x ≥ 862–864**, going right, once: at 861 (154.402; 167.687) nothing yet, door already moving at 864 (154.437; 167.753). 2 of 2 lives, both times **in the air** (jump). Fitted start **tT = 154.42** and **167.74** | no delay seen. Door centre from (1280, 312), i.e. r 480.6, a −2.86°: **a = −2.86 − 50·(t − tT)** at once at full speed, **counter-clockwise**, one turn 7.2 s; radius shrinks at **≈ 97 px/s**, **r = max(432, 480.6 − 97·(t − tT))**, i.e. 432 after ≈ 0.5 s, then constant. Ring speed 377 px/s. So it goes up from the right, over the top (off the picture), **down on the left through the floor at x ≈ 368**, below, and **up through the floor on the right at x ≈ 1232**, round and round; never stops, never turns back | 154.42 →162.67; 167.74 → entry and on |
| **R31-3-4** | **The outer ring grows and speeds up** | **same moment tT** (fitted from the balls alone 154.41; 167.745) | angle goes on from where it is, still clockwise, at **50°/s** (one turn 7.2 s): **a = 90k + 30·(tT − t0) + 50·(t − tT)**; radius **r = min(432, 360 + 96·(t − tT))**, 432 after 0.75 s, then constant. Ball speed 377 px/s. Door and outer balls are now on the same circle in opposite directions: the door meets an outer ball every 0.9 s; they pass through each other | 154.42 → 162.67; 167.74 → 179.9 |
| **R31-3-5** | **The inner ring does not react** | — | radius and 30°/s unchanged after tT | both lives |
| **R31-3-6** | **Balls kill** | touch | killed between 161.387 (Nib centre 401, ball centre (368, 339) with only its tips out of the floor) and 161.438 (ball (368, 320)). Survived: ball centre 46 px from Nib's middle (163.14), 47 px (166.78, 161.387). Burst into black pieces, room shakes ± 3–6 px for ≈ 0.6 s. Balls and door go on turning during the death | 161.42 |
| **R31-3-7** | **Going into the door** | Nib on the floor at the place where the door comes through it | entry at 178.414 with Nib at x 347 (22 px left of the door's centre 369), the door's lower edge at that moment exactly on the walking line (centre y 311). **Not yet** at 178.380, although he already overlaps the door's left part (door bottom y ≈ 325). Missed at 171.26–171.33: Nib at 313–330 when the door reached the floor, 39–56 px too far left | 178.38–178.45, 171.1–171.5 |
| **R31-3-8** | **The door takes Nib along** | entry | he is shown as a grey figure in the middle of the door, a shutter closes from the top; the door goes on along its circle through the floor (178.45–178.55), a ball passes over it at 178.88 without effect; the closing door shrinks away and is gone at ≈ 179.15; devil transition from 179.75 | 178.41–179.95 |
| **R31-3-9** | **Everything resets** | death | 162.707 (1.3 s after the death) the first picture is back: door at 1280, both rings at their start angles, **standing still until Nib is whole** (162.97–162.99) | 162.67–163.04 |
| **R31-3-10** | **Going back over the trigger does nothing** | — | in life 1 back over 862 to the left (157.8), in life 2 (168.3): no change of any motion | both |

**Timetable from the formulas** (s after t0 or tT):

| What | Where on the walking line | When |
|---|---|---|
| Inner ball centre on the line | x 608 going **down**, x 992 going **up** | t0 + 1.5·n (n = 0, 1, 2 …), always |
| Outer ball centre on the line, before the trigger | x 440 going **up**, x 1160 going **down** | t0 + 3·n |
| Outer ball centre on the line, after | x 368 going **up**, x 1232 going **down** (440 → 368, 1160 → 1232 while the radius grows) | every 1.8 s; phase = 30·(tT − t0) mod 90 at tT |
| Door bottom edge touches the line, left | x ≈ 369 going down | **tT + 3.48**, 10.68, 17.88 … |
| Door centre on the line, left | x 368 | tT + 3.54, 10.74 … |
| Door wholly inside the floor, left (door and floor are both 48 high) | x ≈ 369 | tT + 3.61, then it shows below the floor; wholly below it at 3.73 |
| Door wholly above the line, right (bottom edge on it) | x ≈ 1231 going up | tT + 7.21, 14.41 … |

So on each side the door is at the walking line for only ≈ 0.13 s per pass, once per 7.2 s.

### Check of the formulas

Every fully visible ball (8–12 per frame) and the door in every frame of both lives compared with the formulas above (only t0 and tT fitted per life, C = (800, 336)):

| Object | Samples | Mean error | Largest error |
|---|---|---|---|
| Inner balls | 7119 | 1.0 px | 5.1 px (7.6 in the late frame 160.42) |
| Outer balls before the trigger | 1221 | 1.8 px | 4.8 px |
| Outer balls after it | 1145 | 2.1 px | 6.6 px (8.5 while the room shakes) |
| Door at rest | 423 | 0.3 px | 0.3 px |
| Door on its way | 263 | 1.9 px | 4.7 px (9.0 while the room shakes) |

2 detected balls out of 9487 are not at a predicted place within 25 px (both in the late frame 160.416, 27–28 px off). 59 of 8502 predicted visible balls were not detected; they lie on the Right button's outline, over / touching the door, in the late frame 160.416, or in the closing transition (179.88). **No 13th ball, and no other object, was detected.** Free line fits give inner −30.01 / −30.00, outer 29.97 / 30.00 then 50.00 / 50.03, door −50.01 / −50.03 °/s; largest residue of any single angle 1.5°. No easing seen in angle or radius.

Not the cause of the motion, tested on the numbers: Nib's x, distance walked and buttons (the angles run on evenly while he stands, walks both ways and jumps). Not the cause of the trigger: time (9.37 s after t0 in life 1, 4.74 s in life 2), ring phase (outer 11.3° / 52.3° mod 90), a Jump press (3rd jump of life 1, 1st of life 2, pressed ≈ 0.35 s before).

### Attempts

| # | Nib whole | Death | Killed by | How far (Nib x) and how |
|---|---|---|---|---|
| 1 | 145.05 | **161.42** | outer ball coming up out of the floor on the left (k = 3, at (368, 339 → 320)) | waits 3.4 s at 367, walks under the left outer ball, waits at 527, passes the inner ring at 608, two jumps on the spot at 729, waits at 816; jumps right, **trigger at 154.42** (x 862–864), on to 899. Door gone. Waits 2.5 s, turns left: 790, 701, then runs left 160.18–161.42 and walks into the ball at x 397 |
| **2** | 162.97 | **cleared 178.41** | — | see below |

### Winning route (life 2)

| Time | Input | Nib x | What happens |
|---|---|---|---|
| 162.91–163.01 | Right (tap) | 371 → 396 | stands 45 px beside the outer ball rising at 440 |
| 163.64–163.78 | Right | 399 → 450 | passes under that ball |
| 164.21–164.34, 164.78–164.91 | Right, Right | 450 → 504 → 561 | waits in front of the inner ring (608) for 1.4 s, lets one ball go down |
| 166.45–167.62 | Right held, Jump 167.42–167.55 | 564 → 864 | through x 608 under the next ball (ball centre at y 266, 47 px from him), then a jump: **trigger 167.74** in the air at 864. Lands 167.855 |
| 168.32–168.76 | Left | 864 → 739 | turns back at once, the door is still climbing on the right |
| 169.16–170.93 | Left held | 739 → 287 | through the inner ring at 608 (≈ 169.7) and over x 368 (≈ 170.66), an outer ball already above him |
| 171.13–171.40 | Right | 287 → 361 | **first pass of the door at 171.22: too far left (313)**, it sinks into the floor in front of him |
| 171.90–172.20 | Left | 361 → 264 | gets out of the way of the outer ball rising at 368 (≈ 172.1) |
| 172.50–173.60 | Right, then Left | 264 → 393 → 293 | walks to and fro while the door is below |
| 173.6–175.37 | nothing | 293 | outer balls rise at 368 in front of him (≈ 173.9, 175.7); door comes up on the right at 174.9, far away |
| 175.37–175.44 | Left (tap) | 293 → 259 | waits 2.4 s at **259**, 109 px left of the crossing, out of reach of every ball |
| 177.91–178.21 | Right | 259 → 344–347 | starts when the door is high on the left (420, 134) coming down; an outer ball has just risen past; stops with the door above his right side |
| 178.41 | Right just pressed again | 347 | **the door comes down on him, its bottom reaches the floor: he is in**, second pass (tT + 10.68) |

### Observation versus inference

Observed: everything in the tables above; both lives have the same formulas and differ only in t0 and tT.

Inferred:
- The trigger is a line at Nib's x ≈ 862–864 (play ≈ 702–704). x is the only thing the two cases share in the tests made; that it also works for a Nib walking on the floor is not seen.
- The balls' upright 48 px picture is taken as one 48 px tile (radii 192 = 4, 360 = 7.5, 432 = 9 tiles; door start 480 = 10 tiles right of C).
- The door's first radius change (480.6 → 432) and the balls' (360 → 432) look like one speed of ≈ 96 px/s (2 tiles/s) towards one common radius.
- Idea of the stage: the door on the right looks reachable, but it leaves about 416 px before Nib gets there; from then on it must be caught where the ring crosses the floor, at x 368 or 1232, with the outer balls coming through the same two places every 1.8 s.
- Resting places never reached by a ball's 48 px picture on the floor: left of ≈ 344, ≈ 464–584, ≈ 632–968, ≈ 1016–1136 and right of ≈ 1256 (from the radii, for the ball's 24 px half-width without Nib's own ≈ 8 px; before the trigger x 368, after it x 440 is free too; only 259, 293, 504–561, 701–899 were stood on for long).
- Entry needs the door's base to be (nearly) at the walking line. The alternative, that the short press of Right at 178.41 pushed him the last pixels into the door, cannot be excluded: both fall into the same 0.034 s.

### UNKNOWN

- What happens if Nib crosses 862–864 walking on the floor (both crossings were in a jump), and the exact threshold inside 861–864.
- Whether the door can be entered on the right side (x ≈ 1232, coming up), in the air, or while it is partly in the floor: never tried. The least overlap the door needs.
- Exact kill distance: between the 46–47 px (centre to Nib's middle) survived and the ≈ 27 px at the death (161.42). Whether a ball still inside the floor (tips only) kills a Nib standing on it.
- Whether there is another trick further right (x > 899), at the picture's edges, or at the door's old place: Nib never went right of 899 or left of 259.
- Whether anything changes later than 12 s after the trigger (longest time watched: 12.2 s in life 2).
- Whether the picture edges kill in this stage.

---

## S4 (two wheels of spiked balls around two blocks; each button lets one wheel fall; the second one also closes the last gap and pushes in a slanted roof) — cleared by the owner (recording `b07_l31_c02`)

Owner's play, recorded passively. Times are seconds of chunk c02 (slice `l31s4`, 181.0–224.0). **2 lives, 1 death, 1 clear.** Life 1: spawn 181.79, falls out of the room, gone 199.60. Life 2: spawn 201.27, in the door **221.90** = **20.6 s**.
Positions are screen px of 1600 × 720 (one capture px = 2.86 px; centres ± 2 px); play px = screen px − 160. Samples ≈ 33 ms apart. Recording holes over 0.1 s: 181.19 (0.37, before the stage), 198.80 (0.18), 223.14 (0.19, after the clear).

**Summary.** Nib starts at the right end of a long thin line high up, exactly above the door. Two wheels of six spiked balls turn through that line. Each wheel is two groups of three balls with a hole between the groups. The turning depends **only on the time since the spawn** (40°/s, one turn in 9 s, always anticlockwise on the picture); it does not look at Nib. He has to walk left through both wheels, fall down the slot at the left wall, and go back right over islands of floor. The first button on the way (cannot be avoided on foot) makes the **left wheel fall straight down on him**; the second one makes the **right wheel fall**, and at the same moment closes the gap in front of the door and pushes a **45° slab** out of the right wall. The slab is a roof: it catches the two balls that come down on the right and rolls them away to the left, behind him. After that nothing moves and the way into the door is free.

### Geometry (px)

| Element | x | y | Notes |
|---|---|---|---|
| Left wall / right wall | to 296 / from 1304 | full height | same brown as terrain |
| Thin dashed line (platform) | **≈ 346–1300** | 191–197 (feet 191) | carries Nib; falling balls go through it. Joins the right wall; at the left end a **slot of one tile, 296–≈ 346**, is open |
| Hanging block L / block R | 488–536 (centre **512**) / 1016–1064 (centre **1040**) | 192–240 | 48 × 48, directly under the line; solid for a falling ball (R31-4-9) |
| Wheel centre L / R | **512 / 1040** | **168** | nothing is drawn there; 48 px above the block's centre |
| Wheel radius | 180 (ball centre) | | circle fits: 179.98–180.02 in both lives |
| Spiked ball | ≈ 48 × 48 picture | | 12 balls (6 per wheel); the ones above the picture top (y < 0) are not visible |
| Island 1 | 392–632 | top 577, bottom 623 | 5 tiles |
| Gap 1–2 | 632–728 | | 2 tiles, bottomless |
| Island 2 | 728–824 | 577–623 | 2 tiles |
| Gap 2–3 | 824–920 | | 2 tiles, bottomless |
| Island 3 | 920–1160 | 577–623 | 5 tiles |
| Gap 3–ledge | 1160–1256 | | 2 tiles; **closed by button 2** |
| Door ledge | 1256–1304 | 577–623 | 1 tile, runs into the right wall |
| Button 1 / button 2 | 594–623 (centre **608**) / 1026–1054 (centre **1040**) | top 557, on the floor | 28 wide, 20 high; pressed: top 571 |
| Slab (hidden at first) | end place: centre **(1187, 413)**, lower left end x 1086, highest point y 311, **lowest point (1119, 515)** | | 240 × 48 (5 × 1 tiles), tilted 45°, right end up. 62 px free below its lowest point |
| Spawn | 1279 | feet 191 | Nib ≈ 14–20 wide, 37–40 high |
| Door | 1257–1300 (centre 1279) | 529–577 | normal grey door, never moves |

```
y -12           .  o o .                          . o o .
             o           o                     o          o
y 168       o      L      |  <- 180 ->        o     R      |
y 191  |slot|---------------------------------------------------- N |   N = spawn 1279
y 240  |        o  [##]   o                     o  [##]   o         |
y 348  |            o o                             o o             |
       |                                                       // <-- slab (after button 2)
       |                                                     //     |
y 577  |      ======B1=        ====        ====B2=====       [door] |
x      296   392    608 632   728 824     920  1040  1160   1256  1304
                                                     <-- ledge slides left 96
```

**Nib in this stage:** walks 243–246 px/s; jump rises 57 px (head 537 → 480); ≈ 0.48 s in the air for a flat jump, ≈ 114 px far at full walk (627 → 741, 830 → 944); falls at most ≈ 600 px/s; steers in the air at 243 px/s. Controls normal. No difference from the usual Nib.

### Law of motion of the wheels

Angle θ anticlockwise from the right (y down on the screen), t in seconds, t0 = start of the turning:

    θ(t) = θrest + 40° · (t − t0)          ball centre = (cx + 180·cos θ , 168 − 180·sin θ)
    left  wheel (cx  512): θrest = 101.25, 135, 168.75, 281.25, 315, 348.75
    right wheel (cx 1040): θrest =  11.25,  45,  78.75, 191.25, 225, 258.75

So: three balls 33.75° apart (106 px along the arc), a hole of 112.5°, three balls, a hole of 112.5°; the left wheel is 90° ahead of the right one. Ball speed along the circle 126 px/s. Any fixed point of a circle sees the same picture every **4.5 s**: ball centres pass at 0, 0.84 and 1.69 s, then **2.81 s without a ball**.

| Ball | L1 | L2 | L3 | L4 | L5 | L6 | R1 | R2 | R3 | R4 | R5 | R6 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| θrest | 101.25 | 135 | 168.75 | 281.25 | 315 | 348.75 | 11.25 | 45 | 78.75 | 191.25 | 225 | 258.75 |

Fits: speed 39.96 / 39.96 °/s (life 1, L / R), 39.98 / 40.00 °/s (life 2), straight line through 18 s of life 1 within 0.7°. t0 = 181.793 (life 1) and 201.267 (life 2).
**Check by prediction:** the formula against every whole ball box: life 1, 4962 boxes, median error 1.3 px, 95 % under 3.0, largest 5.3; life 2 (only t0 new), 2581 boxes, median 0.8 px, 95 % under 2.1, largest 6.0.

The balls cross the line (Nib's height) at x **332 / 692** (left wheel) and **860 / 1220** (right wheel): going **down** at the left side of each wheel, **up** at the right side. Places where Nib stood on the line for a long time without harm: 1279–1287 (right of the right wheel), 767 and 724 (between the wheels), 490, 441, 413 (inside the left wheel).

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R31-4-1** | **Two wheels turn on the clock** | time since spawn only | formula above; constant 40°/s while Nib stands, walks, falls; not changed by Nib's place or direction. Both start together | c02 181.79–199.6 and 201.27–215.99 |
| **R31-4-2** | **Wheels start again with every life** | death → respawn | both jump back to θrest in one sample (200.951 → 200.985), stand still **0.28 s** while Nib is put together from dots, then turn from the moment he stands there (first frame with Nib 201.29) | 181.69–181.82, 200.985–201.29 |
| **R31-4-3** | **The way down is the slot at the left wall** | Nib walks off the left end of the line | he drops between wall and line end (x 309, touching the wall). The islands start only at 392, so he must steer right in the air | 198.60–199.6 (dead), 208.84–209.57 |
| **R31-4-4** | **Button 1: the left wheel falls** | Nib touches the button from the left: centre between **573** (not yet) and **581** (pressed), i.e. ≤ 35…27 px left of its centre; 1 life | no delay (≤ 0.03 s). The turning of the left wheel stops at once and all six balls fall **straight down** from where they are: x fixed, no sideways speed, start speed 0, **g ≈ 1900 px/s²** (fits 1882–1942), no top speed seen up to ≈ 1400 px/s. The right wheel goes on turning undisturbed. Button stays down for the rest of the life | press 210.375–210.409; six fits give 210.396–210.406 |
| **R31-4-5** | **Balls that meet floor lie still on it, the others fall out** | — | ball centre stays at y ≈ 554, at the x it fell on. Here 459 and 564 stayed on island 1; 333, 373, 650, 691 fell past it. The balls at 373 and 650 overlapped the island's corners by 5–6 px of picture and were **not** held or turned aside. Lying balls never move again | 210.88 (564), 211.18–211.31 (459; sinks ≈ 6 px, comes up 0.13 s later) |
| **R31-4-6** | **Button 2: the right wheel falls** | centre between **1001** (not yet) and **1009** (pressed): 39…31 px left of its centre; 1 life | exactly as R31-4-4 (g 1873–1908 on the four long fits), all six at once | press 215.960–215.991; ball fits 215.984–215.996 |
| **R31-4-7** | **… and the last gap closes** | same press | the door ledge grows out of the wall to the **left**: edge 1256 → 1160, **96 px, 300 px/s, 0.32 s**; then island 3 and ledge are one floor to the wall. The door does not move. Stays | 215.991 → 216.311 (line fit, error ≤ 1.1 px) |
| **R31-4-8** | **… and the slab comes out of the right wall** | same press | already tilted 45°, slides **left** without turning: **≈ 240 px, 750 px/s, 0.32 s** (starts and stops with the ledge; first seen 216.058, hidden before behind the wall). Stays for the rest of the life. **Solid**: balls roll on it, Nib hits his head on its underside | 215.988 → 216.309 (fit; back-extended to 1326); head 220.42, 220.86, 221.25 |
| **R31-4-9** | **What becomes of the right wheel** | — | six ways, x at the drop: **930** and **953** lie on island 3, overlapping (balls do not push each other); **1054** lies on it by the button; **1026** lands on block R and stays there (centre y 171); **1151** and **1127** hit the slab (≈ 216.39 and ≈ 216.64), roll down it to the left, leave its end at ≈ 700–750 px/s, run through / over the lying balls, off island 3. One falls into gap 2–3 (217.11–217.18), the other runs over island 2 at 750 px/s, hits the edge of island 1 (x 637, 217.31), comes back slowly and falls into gap 1–2 (gone 217.7) | 216.0–217.7 |
| **R31-4-10** | **The room below kills** | Nib falls past the islands | gone at the bottom picture edge; dots fly; respawn (wheels back, dots gathering) 1.4 s later, Nib there 1.7 s later | 199.58–199.61 |
| **R31-4-11** | **Door** | Nib walks into it | normal: Nib last seen at centre 1256, inside from the next sample; the door shuts and sinks 222.4–222.6 | 221.887 / 221.921 |

**Positions at the drops (prediction / seen).** Left wheel, press 210.40, turning time 9.13 s, ball centre x: 460.7 / 459, 373.5 / 373, 333.0 / 333, 563.3 / 564, 650.5 / 650, 691.0 / 691. Right wheel, press 215.99, turning time 14.72 s: 950.7 / 953, 1052.6 / 1054, 1150.2 / 1151, 1129.3 / 1127, 1027.4 / 1026, 929.8 / 930. **Because the wheels turn, the pattern on the floor is different for every press time.**

**Why he lived at button 1.** He let go of Right on the press and stopped at **611**, on the button. The balls came down at 564 (floor at 0.48 s after the press) and 650 (passing him at ≈ 0.52 s): 16 px of air on his left, 8 px on his right. **Calculated, not seen:** standing at 611, a ball's picture touches Nib in ≈ 2 / 3 of all press times (≈ 1 / 2 with a 7 px smaller hit shape).

**Why he lived at button 2.** He kept running. The ball over 1151 would have passed his height at ≈ 216.49, when he was at 1130 (calculated: a hit); the slab caught it at ≈ 216.39.

### Attempts

| # | Spawn | Death | Killed by | How far (Nib x) and how |
|---|---|---|---|---|
| 1 | c02 181.79 | 199.60 | the bottomless room | waits 5.8 s at the spawn, tries a few steps left and back (1204, 188.0), waits; from 191.04 left through the right wheel, stops at 767, through the left wheel, stops at 490 and 441, off the line 198.6. Falls along the wall and presses Right only at **199.27** (feet y 534): at floor height he is at 327, 65 px short of island 1, passes under it |
| **2** | 201.27 | **cleared 221.90** | — | the same way, presses Right in the slot at feet y ≈ **264** and lands on island 1 at 431 |

No death by a ball was seen.

### Winning route (life 2, c02)

| Time | Input | Nib x | What happens |
|---|---|---|---|
| 201.29–201.75 | none | 1279 | wheels start 201.27 |
| ≈ 201.75–204.0 | Left | 1279 → 724 | crosses 1220 at turning time 0.72 s (in the hole) and 860 at 2.22 s: a ball is just coming down there, he passes under it with its spikes at the top of his head (centres 43 px apart, 203.46–203.60) and is not hurt |
| 204.06–204.33 | none | 724 | short stop between the wheels |
| 204.35–205.55 | Left | 724 → 413 | crosses 692 at 3.19 s, in the hole; stops **inside** the left wheel |
| 205.63–208.50 | none | 413 | three balls (L4, L5, L6) go down past x 332 in front of him |
| 208.52–208.93 | Left | 413 → 309 | crosses 332 at 7.57 s, in the hole; off the line into the slot |
| 209.07–209.83 | Right | 309 → 496 | from feet y 264 in the air; lands at 431 (209.57) |
| 209.94–210.13 | none | 507 | short stop on island 1 |
| 210.15–210.49 | Right | 516 → 604 | **button 1** at 210.40, lets go, stops at 611 |
| 210.61–213.15 | none | 611 | the left wheel falls around him |
| 213.18–213.87 | Right, Jump 213.21–213.83 | 619 → 801 | over gap 1–2, lands at 741 |
| 213.99–215.12 | none | 801 | stands on island 2 |
| 215.15–216.74 | Right, Jump 215.25–215.54 | 804 → 1187 | over gap 2–3, lands at 944; **button 2** at 215.99, keeps running under the slab |
| 216.65–216.81 | Jump | 1171 → 1201 | a jump on the spot behind the slab's lower end |
| 216.8–221.45 | a few jumps, small steps left | 1150–1201 | nothing more happens; at 1150 his head hits the slab |
| 221.48–221.90 | Right | 1153 → 1256 | walks into the door |

### Observation versus inference

- **Observed / measured:** the wheel formula (two lives, checked by prediction), reset and still time, straight fall with g ≈ 1900, both presses, ledge and slab movements, resting places, rolling, Nib's head stopped by the slab, death at the bottom, door.
- **Inferred:** one common start signal for ledge, slab and right wheel (starts agree within 0.01 s: 215.988, 215.991, 215.984–215.996). The slab's start place (centre ≈ 1427, behind the wall) comes from extending its line back over the first 0.07 s. The slab is there to protect Nib and the door. g is probably the round 1920 (= 40 tiles/s²); that is a guess, the fits say ≈ 1900. Hit shapes of balls and Nib are smaller than the pictures (4 px of overlap with Nib without harm; 5–6 px with island corners without contact).
- **Inferred:** a touch of a ball kills. It fits the spikes and the way the owner waited for the holes, but it was not seen.

### UNKNOWN

- Whether the balls kill at all, and whether **lying** or rolling balls still do (Nib never touched one).
- Whether the buttons can be jumped over, and what happens then (he always walked into them). Without button 2 the last gap stays 96 px wide, the same as the gaps he jumped, so the door may be reachable without it: not tried.
- Whether jumping onto a button from above or touching it from the right presses it.
- Whether the line can be jumped through from below or dropped through.
- The latest height at which Right in the slot still reaches island 1: feet y 264 worked, 534 did not. Calculated from the speeds: ≈ 400.
- Whether a ball could be held by an island corner with more than 6 px of overlap; exact hit shapes.
- What exactly happens between the two rolling balls and the lying ones (they overlap on the picture 216.7–216.95; which of the two ends in which gap is not certain).
- Whether the slab hurts or pushes Nib while it slides (he was at 1009–1080, left of it).

---

## S5 (no floor at all: Nib circles round a ring like a moon, Left / Right slide the ring, and he has to weave between the spiked balls; half-way the circling turns round once) — cleared by the owner (recording `l31s5`, cut from `b07_l31_c03`)

Owner's play, recorded passively. Times are seconds of the source chunk c03. Positions are screen px (1600 × 720, capture px / 0.35, ± 3 px), ≈ 33 ms between samples. "Nib x, y" = centre of his picture.
Stage visible from ≈ 17.7. **7 lives, 6 deaths, 1 clear.** All six deaths on balls of the middle row. **Cleared through the door at 88.26, not with the Skip button** (see "End"). Clearing life 76.44 → 88.26 = **11.8 s**.
Holes in the recording over 0.1 s: 17.30–17.70 (transition), 29.96–30.11, 66.57–66.72 (dead), 77.01–77.28, 82.76–82.88.
Method: a script read Nib, the ring and the lit buttons in all 2280 frames; speeds are line fits over whole lives; then a small simulation with the rounded laws below was run on the recorded buttons and compared with the frames ("Prediction check").

### Geometry (px)

Everything stands still for the whole stage: in 1061 checked frames with Nib alive nothing changed in the picture except Nib, the ring, the buttons and the HUD.
Balls: spiked, 48 × 48 over the spikes, same brown as the block. Room (254,173,76), balls / block / ring (171,125,80), door grey (≈ 200) with a brown frame.

| Element | Centre x | Centre y | Notes |
|---|---|---|---|
| Top row, 9 balls | 224, 368, 512, 656, 800, 944, 1088, 1232, 1376 | **72** | pitch 144 (3 tiles). First one behind the pause button |
| **Middle row, 5 balls** | **368, 608, 800, 992, 1184** | **312** | gaps 240, 192, 192, 192. **The only ones that ever touched him** |
| Bottom row, 9 balls | 224, 368, 512, 656, 800, 944, 1088, 1232, 1376 | **552** | same x as the top row |
| Block (spawn) | 272 (248–296) | 337–385 | one 48 px tile, the only ground |
| Spawn | Nib 272, feet on 337 | | |
| Door | 1327 (1302–1351) | 288–342 | right end of the middle row |
| **Ring** (not there at first) | appears at **416** | **312** | circle 48 px across with a 17 px ring in the middle; lies on the line of the middle row |

```
y  72   *     *     *     *      *     *     *     *     *
y 172            (highest point of the orbit: 316 - 144)
y 312      N  *  (R)    *       *       *       *     [door]
y 337     [##]
y 460            (lowest point of the orbit: 316 + 144)
y 552   *     *     *     *      *     *     *     *     *
x      224   368   512   656    800   944  1088  1232  1376       middle row: 368 608 800 992 1184, door 1327
          272    416                 880 = turn line                              N = Nib, R = ring
```

"Plain disc" of the overview = the ring lying exactly on a ball of the same colour. Balls do not change into anything.

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R31-5-1** | **The first input binds Nib to a ring** | **Jump** pressed (life 1), or **Right** pressed (lives 2–7; he walks 12–16 px, to x 284–288, first). Not by time: he stood 3.3 s in life 1 and nothing happened | He takes his in-the-air pose, the ring is there from one sample to the next at **(416, 312)** = spawn + 144, and Nib is **put on the circle at its left end, x 272** (jumps back up to 16 px if he had walked). 0.03–0.10 s from the lit button to the first circling. He never does a normal jump | ring first seen 21.273, 32.216, 36.060, 49.494, 68.489, 73.370, 76.645 |
| **R31-5-2** | **Nib circles round the ring** | bound | radius **144 px** (3 tiles; mean 143.95, sd 0.5), centre of the circle = the ring (his picture's centre circles round y 316, 4 px below the ring's centre: only the sprite's middle). **Constant 100 °/s** (99.5–100.9 in 7 lives), one turn = **3.6 s**, ≈ 251 px/s along the circle. No gravity, no speeding up or slowing down. Starts **clockwise** (left end → up → right → down). He stays upright. He never leaves the ring until death or door | all lives |
| **R31-5-3** | **Left / Right move the ring, not Nib** | button held | ring slides on y 312 at **130 px/s** (127–133 in 19 stretches), at once, no acceleration, stops at once on release. Nib is carried along rigidly: his angle runs on unchanged. Right → right, Left → left (normal). Ring passes freely through balls. Seen between x 416 and 1190 | Left: 22.745, 40.806, 47.791, 64.063, 80.954; Right: over 30 presses |
| **R31-5-4** | **Jump does nothing while bound** | Jump held 51.464–52.13 | no change of radius, speed, direction or ring; he stays bound | one press only (life 4) |
| **R31-5-5** | **The circling turns round, once** | Nib's x reaches **≈ 880** for the first time in the life (measured highest 883, 882 with the ring still, ≈ 888 with the ring moving right). 3 of 3 lives that got there; never in the 4 lives that stayed below (max 808) | at once the same speed the other way, **−100 °/s = anticlockwise** (−99.8 … −100.1), same radius, ring untouched. No sign, no pause. **Later crossings of 880 to the right change nothing** (life 4 ≈ 60.6 and on to 1138, life 7 ≈ 83.3 and on to 1308; both in the lower half of the circle). Always seen at y 202–225 in the upper right part of the circle | turns 44.70 (life 3), 58.03 (life 4), 81.54 (life 7); ring at 780 / 787 / 790 |
| **R31-5-6** | **Balls kill** | touch | alive at 30 px beside a ball's centre (28.459, height difference 4) and at 32 px above / below (30.145, 47.791); dead one sample later at (computed) dx, dy = (10,−24), (13,−31), (−26,24), (−14,−31), (31,24), (−25,−28). So roughly a box of **± 29 px wide, ± 31 px high** round the ball's centre for Nib's centre. Dots fly, room shakes | 6 deaths |
| **R31-5-7** | Top and bottom rows are only a frame | — | The orbit spans y 172–460; boxes of the outer balls end at ≈ 103 and begin at ≈ 521. A bound Nib can never reach them (computed) | no contact in 7 lives |
| **R31-5-7b** | **The block is no obstacle for a bound Nib** | — | in life 1 he flew up straight through it: centre at (289,380), (284,364), (279,348), inside the block's 248–296 × 337–385. No stop, no landing, no harm | 24.614–24.782 |
| **R31-5-8** | **The door** is normal | Nib touches it: still flying at x 1303, inside after x 1308 (from the left and below) | swallows him, closes ≈ 0.5 s later. Does not move, did not dodge | 88.224 → 88.258 |
| **R31-5-9** | Reset | death | 1.3–2.0 s later Nib stands on the block, no ring, direction clockwise again. Until then the ring stays and still obeys Right / Left. A button held during the respawn counts at once (life 6) | 30.68–31.48, 47.8–49.0, 66.4–66.85, 73.30 |

**Motion for the rebuild** (t0 = binding): ring x: `X = 416`, `dX/dt = +130` with Right, `−130` with Left, 0 without; ring y 312.
`θ = 180°`, `dθ/dt = +100 °/s · s`, `s = +1` until Nib's x first reaches 880, then `s = −1` for the rest of the life. `Nib = (X + 144·cos θ, 316 + 144·sin θ)` (y down, so θ growing = clockwise on the screen).

**What the player must do:** Nib crosses the line of the balls twice per turn, at X + 144 and X − 144, every 1.8 s. At that moment he must be ≥ 30 px away from every ball centre. Without any button he is safe for ever at the start (crosses at 272 and 560: a whole turn seen, 21.27–24.9).

**Nib compared with the usual:** no walking (only the first 12–16 px on the block, too short for a speed), no jump rise of 57 px, no fall. While Right is held his own speed is 251 px/s along the circle plus 130 to the side.

### Attempts

| # | Nib visible | Bound | Death | Killed by | How far |
|---|---|---|---|---|---|
| 1 | 17.93 | 21.27 (Jump) | 30.18 | ball 800, coming down on it from above | Nib 810, ring 668, 2½ turns, tries Left and Right |
| 2 | 31.82 | 32.22 | 33.89 | ball 608, from above | Nib 621, ring 481, first half turn |
| 3 | 35.83 | 36.06 | 47.82 | ball 992, from below, after the turn | Nib 970, ring 825. **Turn at 44.70** |
| 4 | 49.33 | 49.49 | 66.44 | ball 992, from above | Nib had been at 1138 (ring 1021), circled there, held Right too long at the top left and came down on it. **Turn at 58.03** |
| 5 | 68.42 | 68.49 | 72.00 | ball 608, from below (going up on the left side) | Nib had been at 722; Right held 2.8 s without a stop, ring 781 |
| 6 | 73.30 | 73.37 | 75.07 | ball 800, from above | Right held from the start: ring 633, Nib 775 |
| **7** | 76.44 | 76.65 | **door 88.26** | — | **Turn at 81.54** |

### Crossings of the ball line (how close it can be)

Right end going down before the turn, left end going up; after the turn the other way round. Nib x at the moment (ring x):

- between block and ball 368: 276 (420), life 1
- between 368 and 608: 400 (548), 442 (591), 450 (595), 480 (628), 502 (651), 564 (420)
- between 608 and 800: 647 (503), 654 (799), 654 (799), 655 (512), 671 (819), 699 (555), 703 (563), 724 (585), 725 (874), 738 (595)
- between 800 and 992: 847 (990), 942 (799)
- between 992 and 1184: 1134 (990), 1138 (995)

### Winning route (life 7)

| Time | Input | Ring x | Nib |
|---|---|---|---|
| 76.578–77.80 | **Right** | 416 → 568 | bound 76.65; over the top, clockwise |
| 77.80–78.35 | nothing | 568 | down on the right side |
| 78.350–80.47 | **Right** (2.1 s) | 568 → 847 | down through **724** at 78.44 (608 \| 800), under, up on the left through **671** at 80.24 (same gap, now from below) |
| 80.954–81.37 | **Left** | 847 → 790 | pulls the ring back, over the top |
| **81.54** | nothing | 790 | x 882: **turns round**, goes back over the top, anticlockwise |
| 82.225–83.56 | **Right** | 790 → 969 | down on the left through **725** at 82.82 (608 \| 800), then underneath to the right |
| 84.014–84.16 | **Right**, short | 969 → 990 | underneath, right |
| 84.16–86.87 | nothing | 990 | up on the right through **1134** at 84.63 (992 \| 1184), over the top, down on the left through **847** at 86.43 (800 \| 992) |
| 86.887–88.26 | **Right** held | 990 → ≈ 1173 | underneath to the right, passes below ball 1184, comes up on the right side at x ≈ 1310 **into the door at 88.26** |

Jump is not needed. The last approach works because the ring ends ≈ 1170: 1170 + 144 ≈ the door.

### End: door or Skip?

**He went into the door.** Frames: 88.157 / 88.194 / 88.224 Nib flies up into the left part of the door (1298,335) → (1303,327) → (1308,319); 88.258 he is gone from the room and his grey figure stands inside the door, whose teeth come down; 88.7–88.95 the door closes and shrinks to a line; the room stays until ≈ 89.8, then the advertisement. The red Skip button was only shown (from 68.4 on, hidden during deaths); Nib entered the door 1.5 s or more before anything else happened.

### Prediction check

Simulation with the rounded constants (144 px, 100 °/s, 130 px/s, start 416, turn at x 880) and only the lit buttons as input. One free number per life, the starting moment (± 0.06 s), set on the first second; the rest of the life is predicted.

| Life | Predicted length | Mean / max error of Nib (px) | Error at the end |
|---|---|---|---|
| 1 | 7.8 s, 2 turns | 1.9 / 6.4 | 4 |
| 2, 5, 6 | 0.7–2.5 s | 1.1 / 1.7, 4.1 / 5.0, 3.0 / 4.8 | 1, 4, 5 |
| 3 (with turn) | 10.7 s | 7.3 / 21 | 16 |
| 4 (with turn) | 15.9 s | 12.1 / 32 | 17 |
| 7 (with turn) | 10.5 s | 4.7 / 9.5 | 3 |

The larger errors in lives 3 and 4 come after the turn: a turn placed 0.037 s late (life 4) shifts him by 7° (19 px) from there on, and the ring's place, summed up from buttons seen only every 33 ms, is 9–10 px off at the end. Fitted on its own, the time after the turn is as regular as before it (sd 0.5–0.8°). With the ring taken from the frames instead of from the buttons: life 4 4.7 / 10 px, life 3 8.7 / 25 px (not better: there the turn came ≈ 0.03 s later than the rule x = 880 says).

### Observation versus inference

- **Solid:** geometry; the ring's place and speed; radius, 100 °/s, constant in both directions; that the ring and not Nib is steered; the end in the door; nothing else moves.
- **Solid:** the turn is not tied to time (8.6, 8.5, 4.9 s after binding), to the number of turns or to the ring's place (in life 5 the ring reached 781, in life 7 it had been at 847 before: no turn while Nib was left of 880).
- **Inference:** the turn's trigger is Nib's x alone at ≈ 880 (= 15 tiles from the left edge of the room). 3 lives. In life 3 he got to ≈ 888: one tick late at a higher speed, or a trigger box with some shape. All three were at y 202–225.
- **Inference:** "once". The line may just as well **set** the direction to anticlockwise every time (a repeat would not be seen). It is not a switch that flips at every crossing. After the turn he never crossed 880 to the right in the upper half.
- **Inference:** the binding hangs on the first input. With Right it could also be a place (x ≈ 282–284) or leaving the ground; the samples cannot tell these apart.
- **Inference:** the box of R31-5-6: six deaths, positions of the death frames computed, ± 4 px.
- The ring's drawing seems to run ≈ 1 sample ahead of Nib while it moves (4 px); taken as an effect of drawing, not a rule.

**UNKNOWN**
- What **Left** does as first input (never pressed on the block), and whether he could walk off the block without being bound.
- Whether Jump does something in other parts of the circle or as a short tap (one long press only, 51.46–52.13).
- Whether the turn also comes when Nib passes 880 in the lower half of the circle, or going left. Whether there is another turn line further right: he got to 1138 (lives 4 and 7) and, on the lower right only, to 1308; none was seen.
- Whether the ring has limits (seen 416–1190), and what happens when Nib leaves the room at a side.
- Whether the door can be entered from above or from the right.
- Exact kill boxes. Sound: the recording has none.

