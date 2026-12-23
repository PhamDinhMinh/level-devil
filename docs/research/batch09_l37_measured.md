# Reference L37 — measured notes (Batch 09, owner's play, passive recording)

Status: **5 / 5 stages measured** (S3, S4 and S5 by one agent each). Recorded 2026-12-24, the owner played, Claude recorded passively; **all five stages cleared through the door, none with Skip.**
Captures: `~/qaplay-runs/batch09/b09_l37_c01`, `b09_l37_c02`, on the home Mac only (not in git).
Units: about 33 ms between samples, screen px of the 1600 × 720 capture (capture / 0.35; edges ± 1–2, Nib ± 3), play px = screen px − 160. "Nib x" = centre of his black box, "feet" = its lower edge.

**The level's idea: the ground is slanted, and what stands on it does not stay.** Balls come down a ramp, a mountain comes apart, a toothed ceiling closes on a mountain, hills grow, a zigzag ceiling shuts on a zigzag floor.

## Stage map

| Stage | Chunk, seconds | Cleared | Ends |
|---|---|---|---|
| (world map, devil screen) | c01 0–4.6 | | |
| S1 | c01 4.6–75.2 | yes, in the door **73.75** | ad 75.2–100, ad-free offer, devil screen |
| S2 | c01 103.9–138.5 | yes, in the door **137.05** | devil screen |
| S3 | c01 140.3–190.0 | yes, ≈ 188.6 | ad 190–217, devil screen |
| S4 | c01 218.4–239.97 and c02 0–9.9 | yes, c02 ≈ 8.55 | the break between the chunks falls inside the clearing life |
| S5 | c02 11.7–32.9 | yes, c02 ≈ 31.6 | devil screen, world map from 35.8 |
| (world map, nobody plays) | c02 35.8–120.0 | | devil screen 120.0–121.8 |
| **Level 38 S1** | c02 **121.8** to the end | not in c02 | not part of these notes |

"Skip >>" was on offer in S1 from ≈ 53, in S3 from ≈ 157, in S4 from ≈ 233; never used.

---

## S1 (a long ramp up to the door; two big balls drop on its top and bounce down at him, a third one shoots out from behind the door) — cleared by the owner (recording `b09_l37_c01`)

Times are seconds of c01. On screen from 4.8, first input 11.4. **6 lives, 5 deaths, 1 clear**, in the door at **73.75**. Clearing life 58.2 → 73.75 = 15.5 s.
Recording holes > 0.15 s: **27.86–28.11** (life 3, ball 1 comes in), 59.57–59.76 (life 6, ball 1 comes in), 70.58–70.73. Triggers are covered by the other lives.

**In one breath:** flat ground, then one long even ramp of 17° to a flat top with the door. When he is a quarter of the way up, a ball as high as two and a half Nibs drops on the top of the ramp and comes down in long bounces; 1.8 s later a second one takes exactly the same way. Between the bounces there is room to stand. Who simply runs on meets ball 2 at the very top. Both balls hit the wall at the bottom, come back up to the middle of the ramp and swing there for good. One step below the top a third ball shoots out from behind the door, flat and fast, faster than he can reach the door: he has to touch the line, go back down and let it pass over him.

### Geometry (screen px; play px in brackets)

| Element | x | y | Notes |
|---|---|---|---|
| Left wall | up to 208 (48) | top at 192 | solid; the balls bounce off it |
| Lower floor | 208–320 (48–160) | 480 | flat |
| **Ramp** | **320 → 1256** (160 → 1096) | **480 → 192** | one straight line; rise 288 over 936, slope 0.307, **17.1°** (fit over 300 columns: slope 0.3066, ends 324 and 1259, ± 4) |
| Upper floor | 1256–1440 (1096–1280) | 192 | flat to the edge of the picture, nothing behind the door |
| Spawn | centre 273 (113) | feet 480 | falls in |
| Door | centre 1328 (1168), about 40 wide | 149–192 | real, never moves |
| Balls | **radius 48** (diameter 96) | | terrain colour, plain discs, no teeth |

Ramp height at x: **y = 480 − 0.3077 · (x − 320)**.

```
y 144                                                        (1) (2) drop here        <=== (3) 750 px/s
y 192                                                          x 1186 ____1256__[door 1328]________
                                                          ____----
                                       ____----    17 deg
y 480  |wall|__N__320____----
            208 273
 triggers (Nib x):       ball 1: <= 576                    ball 3: ~ 1183      (ball 2: 1.8 s after ball 1)
```

### Nib on the ramp

| | along x | Evidence |
|---|---|---|
| flat | **243.5 px/s** | S2, two runs |
| **up the ramp** | **243 px/s** (239.9–244.2), y −71 to −79 | 15 runs of 0.4–1.1 s. **The same as on the flat, not slower** (so ≈ 254 along the slope) |
| **down the ramp** | ≈ **240 px/s** (253, 223, 214 in three taps of 0.1–0.25 s) | short taps only, so ± 20; no sign of being faster or slower than up |
| standing | does not slide | 607 for 1.9 s, 1181 for 1.1 s, 1219 for 3 s |
| jump | rises 58–64 above the ramp under him | as on the flat (57 from where he takes off) |

He stands upright; his uphill lower corner touches the ramp, his feet are drawn 1–4 px above the line under his centre.

### How the balls move (numbers to type in)

Balls 1 and 2 take **the same way in every life** (12 runs, spread ± 8 px in the first 4 s). The motion is a plain model:

- gravity **480 px/s²**;
- speed limit **360 px/s on each axis separately** (they come in already at 360 down);
- a hit on the ramp, the floor or the wall is a **perfect mirror, no loss** (the speed is mirrored at the surface normal, then cut to 360 per axis). The wall mirrors x only;
- start: centre **x 1186**, comes through the top edge of the picture (centre y −48) at 360 px/s straight down;
- they pass through each other, no hit between balls (seen 4.8 s after the start in three lives, and in life 3 at ≈ 41.6).

The model with these numbers is within 2–3 px (90 %: 5 px) of the recording up to the wall and about 12 px until 4.7 s. After that small hops add up and it drifts (≈ 25 px at 7 s); use the table for the later part. t = seconds after the ball's centre passes y −48:

| t | centre | what |
|---|---|---|
| 0.60 | 1186, 164 | **bounce 1**: (0, 360) → (−200, −298) |
| 1.22 | 1062, 71 | top of the arc, its lower side at 119, ramp there 252 |
| 2.11 | 881, 255 | **bounce 2**: (−203, 360) → (−360, −185) |
| 2.5 | 742, 224 | top of the second arc |
| 3.40 | 430, 395 | **bounce 3**: (−360, 360) → (−360, −92) |
| 3.85 | 256, 408 | **left wall**: → (+360, down) |
| 4.02 | 297, 431 | corner between floor and ramp, starts up |
| 4.4–7 | 440, 391 → 620, 330 → 720, 296 → 800, 270 → **870, 254** | up the ramp in low hops (its lower side 0–15 px above the ramp), slowing down evenly: 350 px/s at 4.2, 240 at 5.2, 135 at 6, 0 at **7.0** |
| 7–10 | back down | second wall hit at ≈ 10.1 |
| later | turns at ≈ 870 again, or lower (750–820) | swings between the wall and at most **x 873**, seen up to 15 s; never comes to rest, never goes away |

Ball 3 is another thing: centre y **144** (on the upper floor), **750 px/s** to the left (749.5, 750.6), no gravity, no bounce: it keeps its height past the end of the floor and leaves the picture on the left.

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R37-1-1** | **Ball 1 drops on the top of the ramp** | Nib comes up the ramp: his x is **576, 576, 573, 576, 561** when the ball's lower side enters the picture (life 3: 610, in a hole). It starts somewhere above the picture, so the line itself lies a little lower: ≈ 540–576 | as above | enters at 12.836, 22.924, ≈ 28.0, 46.596, 53.985, 59.651. Not the clock: 8.0, 1.6, 1.3, 2.5, 1.4, 1.4 s after the spawn |
| **R37-1-2** | **Ball 2, the same way** | **1.80 s after ball 1** (1.788, 1.797, 1.790, 1.800, 1.814, 1.795), nothing else: Nib stood at 607 in life 1 and ran at 1016 in life 2 | identical path | 6 of 6 |
| **R37-1-3** | **Ball 3 from behind the door** | Nib x ≥ **≈ 1183** (once per life; on the ground or in the air) | comes in from the right edge at y 144, 750 px/s. Back-reckoned it starts at about x 1520–1530 the moment he crosses the line | life 4: he crosses 1184 at 50.00, ball at 1456 at 50.100. Life 6: 1181–1186 at the top of a jump at 67.14, ball at 1469 at 67.208. Life 3 stood still at **1181** for 1.1 s: nothing. Life 6 crossed the line again at 69 and later: nothing |
| **R37-1-4** | **All balls kill** | touch, from any side, also from below or behind | burst at once | 5 of 5 deaths |
| **R37-1-5** | The balls stay | — | ball 1 and 2 swing in the lower part for good; ball 3 is gone | life 6, to the end |
| **R37-1-6** | The door is real, also **from the air** | overlap | he comes down into it from a jump, feet ≈ 43 above the floor | 73.75 |
| **R37-1-7** | Everything resets | death | ramp empty. The balls go on after the burst until the room is reset, 1.3–4.6 s later | all |

**Windows.**
- **Under the arcs.** Between bounce 1 and bounce 2 a standing Nib is safe from about x **950 to 1120**: he stood at 1027–1033 while ball 2 went over him (lives 3, 6) and at 1024. Between bounce 2 and 3 he stood at 607 (life 1).
- **Running straight on is death by design:** from the line at 576 he is at the top (≈ 1160) 2.4 s later; that is when ball 2 comes down there (1.8 + 0.6). Lives 2 and 5 died of it.
- **Ball 3 cannot be outrun:** it is at the door 0.2 s after he crosses the line, he needs 0.5 s. A jump (57) does not clear it (96 high). It passes over him if the ramp under him is lower than y ≈ 230, i.e. **x < ≈ 1130** (reckoned from sizes; he was at 1010–1060 when it passed).
- Above x ≈ 930 nothing comes any more after ball 2 and ball 3.

### Attempts

| # | Spawn | Burst | Killed by | How |
|---|---|---|---|---|
| 1 | 4.84 | 16.70 | ball 2 | lets ball 1 pass at 607, walks on to 854 and stops where bounce 2 comes down (879) |
| 2 | 21.3 | 25.37 | ball 2 | runs without a stop; stands at 1133 as it bounces on the top (1186) |
| 3 | 26.7 | 42.40 | ball 1/2 | waits at 1021 and 1181, then goes **back down** to look; they come up at him at 810 |
| 4 | 44.15 | 50.30 | **ball 3** | does all right, runs for the door: ball 3 meets him in the jump at 1260 |
| 5 | 52.6 | 56.35 | ball 2 | as 2, at 1150 |
| **6** | 58.2 | — | **cleared 73.75** | below |

### Winning route (life 6)

| Time | Input | Nib x | What happens |
|---|---|---|---|
| 58.40–61.49 | Right | 276 → 1033 | ball 1 enters at 59.65, goes over him; **stands** at 1033, ball 2 enters at 61.45 |
| 61.49–62.73 | none | 1033 | ball 2 bounces on the top and goes over him |
| 62.7–66.0 | Right, Jump, Left, three times | 1033 → 1107, 1154, 1159 → 1067 | tries the ground, always back |
| 66.61–67.07 | Right, Jump | 1064 → 1179 | jump at the top |
| 67.14 | in the air | 1181–1186 | **crosses the line, ball 3 starts** |
| 67.21–67.91 | **Left** | 1181 → 1016 | back down; ball 3 passes over |
| 68.18–68.84, 69.65 | Right, Jump | 1010 → 1219 | up again, no fourth ball; hops on the spot for 3 s |
| 72.84–73.75 | Right, Jump | 1219 → 1319 | over the edge into the door |

### Observation versus inference

- **Solid:** geometry, ball size, ball paths and 1.80 s (6 lives), speeds up the ramp, ball 3's speed and that it comes once.
- **Two lives only:** the line of ball 3.
- **Inference:** design values gravity 480, cap 360, 750, 1.8 s; ball 3 starts at x ≈ 1520.

**UNKNOWN**
- The exact line of ball 1 (somewhere in 540–576) and how high above the picture it starts.
- Whether ball 3 needs ball 2 to have come first (it always had).
- Whether ball 3 would also come if he waited very long below the line (he never waited more than ≈ 5 s).
- A long walk down the ramp (only taps).

---

## S2 (one mountain splits into two under his feet; a huge swirl saw stands between them; the mountains sink and the saw rushes left: only the right one saves him) — cleared by the owner (recording `b09_l37_c01`)

Times are seconds of c01. On screen from 104.2. **4 lives, 3 deaths, 1 clear**, in the door at **137.05**. Clearing life 129.7 → 137.05 = 7.4 s. Skip not offered. Holes > 0.15 s: 130.08–130.55 (flat run), 136.23–136.36 (harmless).

**In one breath:** a mountain of 45° stands between him and the door. Halfway up it comes apart: two mountains of the same size slide away from each other, one with him on it, and the gap between them grows from the top. In it a saw as big as a house turns. He has about a second to jump across the gap onto the right one. That one carries him over the door, stops and sinks into the ground; then the saw rushes off to the left. On the left mountain it catches him. On the right one he gets down beside the door.

### Geometry (screen px; play px in brackets)

| Element | x | y | Notes |
|---|---|---|---|
| Floor | the whole width, 160–1440 | 480 | flat, **no walls** |
| **Mountain at rest** | **672–1216** (512–1056), top **944** (784) | 480 → **208** | 45° on both sides, 272 high, 544 wide (measured feet 675 / 1215, top 944, ± 2) |
| Two mountains, apart | tops at **656** and **1232** (496 / 1072); measured 660 / 1230 | same | each 288 further out. The right one stands over the door and hides it |
| Saw | centre **944, ≈ 438** (784) | top at 288–291 | **radius ≈ 148–150**, about 8 long bent arms, terrain colour, its lower part in the floor |
| Spawn | centre 273 (113) | feet 480 | |
| Door | centre 1328 (1168) | 432–480 | real, never moves; not hidden at rest, hidden from ≈ 1.2 s to the end of the sinking |

```
              t0                       t0 + 3.0 s                          t0 + 4.0 s ...
y 208         /\                 /\                 /\
             /  \               /  \    \|/        /  \              sinking 169 px/s
            /    \    ->       / N  \  -(S)-      /  N \      <=== (S) 750 px/s      N on the floor, door free
y 480 _____/      \__[D]__   _/______\__/|\______/______\__   ________________________N_[D]__
          672 944 1216        660 (656)  944       1230 (1232)
```

### Nib on the mountain

| | along x | Evidence |
|---|---|---|
| **up, 45°, at rest** | **154 px/s** (y −152) | life 2, 115.01–115.68, no jump. ≈ 218 along the slope, 0.63 × flat |
| up, while the mountain slides away under him at 96 | he hardly gets on: +5 to +10 px/s on the screen, y −112 = **≈ 105 px/s on the mountain** | lives 2 and 4 |
| **down, 45°** | not walked here (one tap of 0.1 s); S3 has 172 | |
| standing | does not slide; **carried exactly** (96 px/s sideways, 169 px/s down) | all |
| jump | as on the flat; with Right held he crosses 243 px/s in the air, so **jumping up the mountain is much faster than walking** | lives 1, 2, 4 |

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R37-2-1** | **The mountain splits** | Nib x ≥ **≈ 809–813** on the left flank (play ≈ 650), feet 326–329. Not the clock (2.9, 2.8, 2.3 s after the spawn) | two equal mountains slide apart at **96 px/s** each, for **3.00 s = 288 px**, then stop. (Probably two from the start, one behind the other.) | t0 = **107.104, 115.711, 132.015**; speeds 95.9, 96.1, 96.1 |
| **R37-2-2** | **The saw between them** | none: it stands there and turns, hidden inside the mountain | seen as soon as the gap is deep enough (first tips ≈ 1.2 s after t0, whole from ≈ 3 s). It does not rise or grow | tips at the same height from 108.3 to 111.1 |
| **R37-2-3** | **The mountains sink** | clock, **t0 + 3.00 s** (110.100, 118.705, 135.012) | both straight down at **169 px/s** (168.2–169.9), gone after 1.6 s (t0 + 4.6). They carry him down | 3 of 3 |
| **R37-2-4** | **The saw rushes left** | clock, **t0 + 4.0 s** (3.99, 3.99, 4.00) | **≈ 750 px/s** along the floor, out of the picture after ≈ 1.2 s, does not come back | 111.10, 119.71, 136.01. Same with him on the left (life 1) or on the right (2, 4) |
| **R37-2-5** | **The saw kills** | touch | burst | 111.30: Nib at 684, feet 420; saw's centre ≈ 795 |
| **R37-2-6** | **The picture's left edge kills** | walking out of it: Nib x < ≈ 165 (play ≈ 5) | burst | 125.84, 127.78 |
| **R37-2-7** | The door is real | overlap | he walks in | 137.05 |
| **R37-2-8** | Everything resets | death | one mountain again, at rest | all |

**Windows.** The gap's width at the height of the tops is 192 px/s · t; its bottom lies at y 208 + 96 t. A jump carries ≈ 110 px. Life 2 jumped over the left top at t0 + 0.55 s, came down in the gap (feet 266 at 979, t0 + 1.04), jumped again at once and was over the right top at t0 + 1.4. Life 4 went the same way: t0 + 0.85, in the gap at 1.4 (feet 271), over the top at 1.75. The saw's tips reach y 288, so the gap is deadly from about t0 + 1.2 s on for who stops in it (reckoned; nobody did).
On the right mountain he may stop anywhere on its right flank: he stood 20–40 px right of the top (lives 2, 4), was carried over the door and let down at x 1253–1273, 55 px left of it.

### Attempts

| # | Spawn | Burst | Killed by | How |
|---|---|---|---|---|
| 1 | 104.2 | 111.30 | **saw** | reaches the left top late (t0 + 0.6), stays there, is let down with it and run over |
| 2 | 112.9 | 125.84 | left edge | **gets across and down beside the door**, all is over; then walks left, away from the door, out of the picture |
| 3 | 127.3 | 127.78 | left edge | still holds Left, walks straight out |
| **4** | 129.7 | — | **cleared 137.05** | below |

### Winning route (life 4)

| Time | t0 + | Input | Nib x, feet | What happens |
|---|---|---|---|---|
| 129.7–132.0 | | Right, three jumps | 273 → 813 | up the left flank; **the split starts 132.015** |
| 132.0–132.6 | 0–0.6 | Right | 813 → 827 | walks, hardly gets on |
| 132.62, 132.86 | 0.6, 0.85 | Right + Jump, twice | 827 → 873 → 994 | over the left top, into the gap |
| 133.42 | 1.4 | Right | 1010, 271 | touches the right mountain low in the gap |
| 133.56 | 1.55 | Right + Jump | 1051 → 1136 | over the right top |
| 133.96–136.6 | 1.95–4.6 | **none** | 1147 → 1253 | carried right, then down; the saw goes left at 136.01 |
| 136.86–137.05 | | Right | 1261 → 1300 | into the door |

### Observation versus inference

- **Solid:** sizes, the split's speed and length, the clock t0 + 3.0 / + 4.0 (3 lives, two different places of Nib), the saw's speed.
- **Inference:** design values: 96 px/s for 3 s = 6 tiles, saw 750 px/s, sinking 168 px/s; the saw has stood in the mountain since the start (never seen before the split; it fits in completely).
- Spin: anticlockwise, roughly 400°/s; at 33 ms per sample this is uncertain.

**UNKNOWN**
- What the gap does to a Nib who stays in it (saw or squeezed: never happened).
- Whether the split also starts for x ≥ 811 high in the air (he was on the ground or just above it).
- The picture's right edge: probably deadly like the left one, never tried.
- Walking down 45° here (S3 has it).

---

## S3 (a tunnel over a mountain; past the foot of the climb the picture trembles, 0.94 s later the whole toothed ceiling comes down; on the summit the same again with a block of its own) — cleared by the owner (recording `b09_l37_c01`)

Owner's play, recorded passively. Times are seconds of c01. **All positions are play px** (= capture / 0.35 − 160; y = capture / 0.35; edges ± 1–2, Nib ± 3). "Nib x" = centre of his black box; standing he is ≈ 15 wide, 40 tall. Samples ≈ 33 ms.
**7 lives, 6 deaths, 1 clear**: last seen in front of the door 188.51, his shadow in it 188.58. Clearing life 173.56 → 188.55 = **15.0 s**. Through the door, **not** by Skip (on offer from ≈ 158).
Recording holes: 146.99–147.26, 152.94–153.07, 189.78–189.95. None covers a trigger.

**In one breath:** floor, 45° climb, short flat summit, 45° descent, floor, door. The ceiling follows the mountain about 96 above it, its two slanted faces full of teeth. When he has climbed about 100 px (x ≈ 288) the picture trembles; 0.94 s later the whole ceiling drops 96 at 300 px/s, closes the tunnel, stays 0.68 s, goes back up and never comes again. He can neither outrun it to the summit nor wait it out on the slope: he has to turn round and be on the floor left of x ≈ 150. On the summit (x ≈ 624) the second warning, the same 0.94 s: now a flat block over the summit drops 72 and grows teeth. This time the answer is the opposite one: keep going, over the edge and a little way down the far side. After that nothing more happens.

### Geometry (play px)

| Element | Line / place | Notes |
|---|---|---|
| Left floor | y 576, x 0–186 | the **left edge of the picture (x 0) is open and kills** |
| Climb | **(186, 576) → (570.5, 191.5)**, x + y = 762 | 45°, 384 high |
| Summit | y 191.5, x 570.5–711 | 140 wide |
| Descent | **(711, 191.5) → (1095.5, 576)**, y − x = −519.5 | mirror image, axis x ≈ 641 |
| Right floor / door | y 576, x 1095.5 → 1280 / door x 1144–1192, y 528–576 | real door |
| Ceiling, left face, at rest | (0, 281) → (184, 465), y = x + 281 | **no teeth**; wedge tip x 184–200, y ≈ 465 (111 above the floor) |
| Ceiling over the climb, at rest | solid edge x + y ≈ 651 (111 vertically above the slope), teeth ≈ 15 more | from tooth tips to slope **≈ 96 vertically**, ≈ 68 square to the slope. Teeth ≈ 11 px apart along x |
| Ceiling over the descent | mirror: y − x ≈ −634.5, teeth likewise | right wedge tip x ≈ 1082–1098, right face without teeth |
| Ceiling over the summit, at rest | y 96.5, x ≈ 555–730, flat, no teeth | this is the bottom of the **summit block** (x **520–760**, 240 wide); 95 above the summit |
| Big ceiling's own middle | hidden at rest at y ≈ 47.5; lowered y 143.5 for x 603–682 | without teeth |

Design guess: slope feet 184 / 1096, summit 568–712, y 192 and 576, ceiling 96 above.

```
y  96            ______[ summit block 520-760 ]______
y 192          /^^ 570 ______ 711 ^^\                       N1 = 288  whole ceiling
             /^^ /              \ ^^\                       N2 = 624  summit block
y 465 \    /^^ /                  \ ^^\    /
y 576 _\v/___/186               1095\___\v/__[door 1144-1192]
      0  safe<150   N1 288    N2 624   >742 safe from the block
```

**Nib on slopes:** flat **243–246 px/s** (summit too). Up the climb **157 px/s along x** (156, 157, 158; = 222 along the slope), down **172 px/s along x** (171–175; = 243 along the slope). No slipping: he stands still anywhere on a slope. He stands on the lower corner of his box, so on the climb his feet are ≈ 7 above the line at his centre.
**Jump on the climb** (one, life 2, from standing at x ≈ 268): rises ≈ 40 px in 0.10 s and **dies on the teeth** (headroom over the standing Nib ≈ 45). No jump in the tunnel. The clearing life never pressed Jump.

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R37-3-1** | **Warning 1: the picture trembles** | **Nib x ≥ ≈ 288** (between 284 and 290), first time | whole picture ± 1–3 px, 0.94 s long, until the drop. Harmless | starts 142.61, 150.87, 154.98, 160.83, 165.00, 178.70 (lives 1, 3–7). Alive but standing at x 269–273 for 0.2–0.7 s without it: 147.3–148.0, 159.15–159.35, 174.56–174.75, 176.46–176.70 |
| **R37-3-2** | **The whole ceiling drops** | **0.94 s after** 288 (0.92–0.95), whatever he does meanwhile | **300 px/s, 96 px, 0.32 s**; no run-up. Lowered, the teeth touch both slopes, the wedge tips stand ≈ 15 above the floor | drops start 143.55, 151.81, 155.88, 161.76, 165.91, 179.62. In life 1 he ran on, 3 and 7 stopped and turned at once, 5 turned after 0.35 s: same delay |
| **R37-3-3** | **It goes up again** | 0.68 s after landing (0.67–0.69) | 300 px/s, 0.32 s. Trigger to fully open **≈ 2.26 s** | up from 144.55, 152.80, 162.77, 166.89, 180.62 (lives 1, 3, 5, 6, 7) |
| **R37-3-4** | **Once per life** | — | passing 288 a second time, and all the rest of the way, nothing | lives 6 (168.6) and 7 (181.9) |
| **R37-3-5** | **Warning 2: trembles again** | **Nib x ≈ 624** (between 618 and 630), on the summit | as warning 1, 0.94 s | 170.45, 183.75 (lives 6, 7) |
| **R37-3-6** | **The summit block drops** | 0.94 s after 624 | x 520–760, flat underside, **300 px/s, 72 px** (y 96.5 → 168.5), 0.24 s. **0.05–0.1 s after it has landed teeth come out below** to y 183 (8 above the summit). Lies ≈ 0.77 s, teeth in as it leaves, back up in 0.24 s. The big ceiling does not move | drops start 171.36, 184.68; up from 172.37, 185.69 |
| **R37-3-7** | **What kills** | — | teeth of the slanted ceiling on touch; the wedge tip from above; the summit block already **crushes with its flat underside** (life 6: pushed 8–16 into the ground, burst 0.1 s after contact, before the teeth were out); the open left edge of the picture | see lives |
| **R37-3-8** | **Nothing after the summit** | — | the descent, the floor and the door are honest | life 7 only: 186.35–188.55 in one run |
| **R37-3-9** | **Everything resets on death** | — | ceiling up, both triggers live again | all lives |

**Safe places**
- Ceiling: left floor under the toothless face. Lowered, that face is y = x + 377, so a standing Nib (head y 536) is clear at **x ≤ ≈ 150**. At landing he was at x 94 (life 4), 76 (life 6), 113 (life 7).
- Under the lowered ceiling's own middle 48 px stay free (x ≈ 603–682), enough for Nib (40). **Never reached**: from 288 it takes ≈ 1.9 s, the teeth are on him after ≈ 1.1 s.
- Summit block: on the descent at **x ≥ ≈ 742** (head below the tooth tips, y 183). Life 7 stood at 756, partly under the block, 5 px to spare.

**Time budget (computed):** turn at 288: 102 px down the slope (0.59 s) + 36 px of floor (0.15 s) = 0.74 s; the face reaches head height at x 150 about 1.26 s after the trigger, so **≈ 0.5 s to react**. Summit: 624 → 711 (0.36 s) + 31 down (0.18 s) = 0.54 s against ≈ 1.12 s until the block is at his head, so ≈ 0.55 s spare.

### Attempts

| # | Spawn | Dead at | Killed by | How |
|---|---|---|---|---|
| 1 | 140.47 | 143.75, x ≈ 465 | teeth of the ceiling | stands 1.2 s (nothing happens), then runs straight up, ignores the tremble |
| 2 | 145.85 | 148.11, x 268 | teeth, own jump | stops at 268 (not yet at the trigger), jumps |
| 3 | 149.83 | 151.95, x 224 | teeth of the ceiling | stops at 333, turns 0.43 s after the trigger: 75 px short |
| 4 | 153.77 | 156.61, x ≈ 5 | **left edge** | turned in time, ceiling lands behind him, but Left stays held and he runs out of the picture |
| 5 | 158.2 | 161.98, x 196 | wedge tip | feints once below the trigger, then triggers, turns after 0.33 s, **lets go of Left at the foot of the slope** as the ceiling starts: stands under the tip |
| 6 | 163.8 | 171.64, x 633 | summit block, crushed | first trap solved (waits at x 70); stops on the summit at 633 when it trembles and stands there |
| **7** | 173.56 | — | **cleared 188.55** | see below |

Totals: ceiling 3 (lives 1, 3, 5), own jump 1, left edge 1, summit block 1.

### Winning route (life 7)

| Time | Input | Nib x | What happens |
|---|---|---|---|
| 173.72–174.56 | Right | 112 → 270 | stops just below the trigger; nothing |
| 174.76–175.46 | Left | 270 → 136 | back to the floor |
| 175.63–176.46 | Right | 130 → 273 | again just below; nothing |
| 176.70–177.50 | Left | 273 → 119 | back |
| 177.70–178.77 | Right | 113 → 300 | **passes 288: tremble 178.70** |
| 178.97–180.04 | Left | 300 → 90 | ceiling drops 179.62, lands 179.94; he is at 113 |
| to 180.51 | none | 90 | waits 0.47 s |
| 180.51–180.88 | Right | 90 → 178 | starts while it is still down; it rises 180.62–180.94 |
| 181.08–184.22 | Right | 184 → 736 | up the climb and over the summit without a stop; **passes 624: tremble 183.75** |
| 184.22–184.58 | none | 736 | stands just over the edge |
| 184.58–184.68 | Right, a tap | 736 → 756 | 0.1 s before the drop; at 736 his head would have met the teeth |
| 184.68–186.35 | none | 756 | block drops 184.68, teeth, rises 185.69–185.93 |
| 186.35–188.55 | Right | 756 → ≈ 1140 | down the descent, floor, into the door |

End: shadow in the door 188.58, teeth close it, the door sinks 189.1–189.3, empty room, then the next screen.

### Observation versus inference

- **Solid:** lines, speeds, both drops and delays; the first trigger is a place, not time, button or direction (six lives, reached by running, by stopping, after feints); one drop per life.
- **Two lives only:** the summit trap (6, 7). **One life only:** the jump on the slope, the open left edge, the descent.
- **Inference:** design values 300 px/s, 96 px (big ceiling) and 72 px (summit block), warning ≈ 0.9–0.95 s, hold ≈ 0.7 s; triggers on 6 and 13 tiles of 48 (288, 624).

**UNKNOWN**
- Whether the toothless left face kills, pushes or only blocks (nobody touched it).
- Whether the tooth-free pocket under the lowered ceiling (x 603–682) would really be safe; it cannot be reached in time.
- Whether going **back** down the climb (x ≤ ≈ 540) also saves him from the summit block, and whether simply running on without a stop at 736 works (by the numbers, both yes).
- Whether the summit block falls a second time (life 7 passed 624 once; it did not fall again while he was beyond it).
- Whether the right edge of the picture is open too.
- Trigger 2 "x ≥ 624" or "on the summit and near its middle": two samples, both from the left.

## S4 (four equal hills on a flat floor, door on the left; each hill does something else as he comes: two slide away from under him and bare teeth, one runs at him, the last grows over the whole screen) — cleared by the owner through the door (recordings `b09_l37_c01` 218.5 → end, `b09_l37_c02` 0 → 10.0)

Owner's play, recorded passively. **Times are seconds of c01; for c02 add 241.606** (from the two `t0`); c02 times are written "c02 n". **All x are play px** (capture / 0.35 − 160, ± 3), y = capture / 0.35, down is larger. "Nib x" = centre of his black box, "feet" = its lower edge. Samples ≈ 33 ms; start times come from fitted lines (± 0.02 s).
**6 lives, 5 deaths, 1 clear.** In the door at **c02 8.46–8.49** (= 250.08). Clearing life 235.5 → 250.1 = 14.6 s, of which about 4 s is hopping on the spot for fun. **Skip was on offer (from ≈ 232.6) but not used**; the door closes on his shadow, sinks, the next stage follows (c02 12).
Holes: 219.737–219.904 (life 1, covers the start of hill 4), **239.97–241.66 (between the chunks; life 6 goes from x 636 to 547 on flat floor)**. No other hole inside a life that matters.

**In one breath:** he walks left over four hills, 160 wide and 80 high. On the first (hill 4, right) the hill darts 48 to the right as he nears the top and leaves three teeth where its left foot was. At the foot of the second (hill 3) hill 2 in the distance swells up for a moment, a feint, and half a second after that hill 3 itself slides 96 to the right under him and leaves six teeth: he must already be jumping off its top. Hill 2 then runs 240 to the right, straight at him; it only lifts him up and passes under him. Hill 1 grows without stopping, from 80 to about 340 high, carries him up to the very top of the picture and half covers the door; he has to get over its top and come down on the door's side.

### Geometry at rest

Floor y 336 (measured 337), flat over the whole picture, no pits seen, no ceiling. **All slopes are exactly 45°** (1 capture px per px).

| Element | Left foot → top → right foot (x, y) | Notes |
|---|---|---|
| Hill 1 | (321, 336) → (401, 256) → (481, 336) | grows |
| Hill 2 | (561, 336) → (641, 256) → (721, 336) | feints, runs, sinks |
| Hill 3 | (801, 336) → (881, 256) → (961, 336) | slides |
| Hill 4 | (1041, 336) → (1121, 256) → (1201, 336) | slides |
| Teeth A (under hill 4) | visible x ≈ 1048–1096, tops y ≈ 320 | 3 teeth, 16 high, ≈ 16 apart |
| Teeth B (under hill 3) | visible x ≈ 811–907, tops y ≈ 320 | 6 teeth, same size |
| Door | 40–89, y 289–336 | 48 × 48, centre ≈ 64; about 40 px of floor to its left |
| Spawn | x 1216–1219, feet 336 | |

Hill tops are 240 apart; 80 of flat floor between two hills. The teeth do not come out: they stand still, hidden inside the hill, and the hill uncovers them.

```
y 256                [H1]           [H2]           [H3]           [H4]
y 336  [door]________/  \___________/  \___________/BB\___________/A \__N
x      40-89       321 401 481    561 641 721    801 881 961   1041 1121 1201  1216
after:             H1 57..745, 340 high          H3 897..977..1057   H4 1089..1169..1249
Nib x triggers:    ~535 (H1 grows)   ~727 (H2 runs)     ~958 (H2 feint, then H3)    ~1147 (H4)
```

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R37-S4-1** | **Hill 4 darts away** | **Nib x ≤ ≈ 1147** (between 1153 and 1147), going left, on the slope or in the air (feet 251–277) | at once, **+48 px right in 0.10 s (≈ 480 px/s)**, stays; teeth A are bare | fitted start / Nib x: life 2 224.167 / 1145; life 4 229.077 / 1145; life 5 233.639 / 1144; life 6 236.027 / 1147; life 1 in a hole, between x 1153 and 1113. **Life 4 was at x 1153 for 0.5 s, 0.3 s of it standing (Left let go): nothing.** So place, not button or clock |
| **R37-S4-2** | **Hill 2 feints** | **Nib x ≤ ≈ 958**: he steps on the foot of hill 3 | hill 2 swells about its centre, still 45°: 80 → 103 high, feet 540 / 740, in 0.07 s; holds; back to 80; **0.32 s in all**. Touches nothing, harmless | start / Nib x: life 1 221.348 / 957; life 4 230.833 / 959; life 6 236.88 / 958. Life 1 stood at x 969 for 0.8 s: nothing |
| **R37-S4-3** | **Hill 3 slides away under him** | **0.49 s after R37-S4-2** (best fit) | **+96 px right at 300 px/s, 0.32 s**, stays (897 / 977 / 1057, on the left end of teeth A); teeth B are bared from the left | start 221.846, 231.317, 237.380 = 0.498, 0.484, 0.500 s after the feint. Nib then x 899 standing, 890 standing, 846 in the air |
| **R37-S4-4** | **Hill 2 runs at him** | life 6 only: start 237.868, Nib x ≈ 727 just landed (see UNKNOWN) | **+240 px right at 300 px/s, 0.80 s**, stops at 801 / 881 / 961 (hill 3's old place, covers teeth B again); waits ≈ 0.43 s; **sinks straight into the floor at 300 px/s in 0.27 s** (239.10–239.37), teeth B bare again | life 6 only |
| **R37-S4-5** | **Hill 1 grows** | life 6 only: start c02 0.32, **Nib x ≈ 535** (between 539 and 531), Left just pressed. He had stood at 547 for 0.2 s: nothing | about its centre 401, still 45°: **height and each foot + 150 px/s, 1.75 s**, 80 → ≈ 342 high; feet 57–745, top just out of the picture; then stays. Covers the right 32 px of the door | life 6 only |
| **R37-S4-6** | **A moving hill carries, never kills** | — | standing without a button he is lifted by the slope that comes under him and pushed a little along it; as soon as the top is past him he goes down the back slope **straight down, x unchanged**. No crush, no fall damage | hill 3 lives 1, 4 (x 896 and 887 fixed); hill 2 life 6 (x 724 → 750, feet 306 → 260, then down); hill 1 life 6 (x 476 → 491, feet 274 → 214 in 0.5 s) |
| **R37-S4-7** | **Teeth kill** | touch | burst at once | last alive: life 1 x 896 feet 326; life 2 x 1084 feet 311; life 4 x 887 feet 320; life 5 x 1094 feet 323 |
| **R37-S4-8** | **Leaving to the right kills** | running right past x ≈ 1270 | burst at the edge of the picture, at body height, no fall seen | life 3 |
| **R37-S4-9** | **Everything resets** | death | hills back when he re-forms, 1.3–1.5 s after the burst | all |

**Nib:** flat ≈ **246–250 px/s**, the same in the air. **On a slope ≈ 160–180 px/s horizontally, up and down alike** (≈ 230–250 along the slope, so his speed follows the ground). He **does not slide** on 45°: stood 1.5 s on hill 1 at x 231, feet 154. Jumps from a slope go **straight up like on flat floor**, not away from the slope: full jump rises ≈ 63–65, back at the same height after ≈ 0.48 s, so ≈ 120 px of reach level, ≈ 150 px from a hill top down to the floor. No balls in this stage.

### Attempts

| # | Lives from → to | Killed by | How |
|---|---|---|---|
| 1 | 218.6 → 222.2 | teeth B | one long jump from hill 4's right slope (1170) over teeth A, lands 1039. Stands at 969. Jumps on to hill 3, **lands on its top (899) and waits**; 0.2 s later it slides off, he goes straight down into the teeth |
| 2 | 223.7 → 224.47 | teeth A | jumps earlier (1190), lets Left go at the top of the jump, comes down at 1084 |
| 3 | 225.8 → 226.39 | right edge | walks right, away from the hills |
| 4 | 227.9 → 231.63 | teeth B | hop to 1153, waits; hop past the trigger, comes down **on hill 4's new left slope at 1124 and is safe there**; jumps from it over teeth A to 990. Then as life 1: lands on hill 3's top (889) and waits |
| 5 | 233.1 → 234.03 | teeth A | jump from 1193, loses speed on the top, lands at the hill's new foot (1099), one step left into the teeth |
| **6** | 235.5 → 250.08 | **cleared** | below |

Teeth A 2, teeth B 2, right edge 1.

### Winning route (life 6)

| Time | Input | Nib x | What happens |
|---|---|---|---|
| 235.61–236.08 | Left | 1219 → 1146 | walks up hill 4; **it darts off at 236.03** |
| 236.09–236.66 | Jump (0.3 s) + Left | 1146 → ≈ 1000 | full jump near the top, right over teeth A |
| 236.66–236.95 | Left | → 947 | foot of hill 3 passed at 236.88: **hill 2 feints** |
| 236.95–237.20 | Jump + Left | 947 → 889 | up to the top of hill 3 |
| **237.25**–237.83 | **Jump + Left at once** | 881 → 734 | leaves the top 0.05 s after landing and **0.13 s before hill 3 goes (237.38)**; flies over all six teeth |
| 237.87 | Left, then none | 727 | **hill 2 comes**; it lifts him, its top passes under him at 238.2 (x 750) |
| 238.42–238.95 | Jump, then Left | 747 → 655 | off its back slope to the floor |
| 239.0–239.97 | none | 636 | stands; hill 2 sinks behind him |
| hole, c02 0.09 | a jump left | 547 | stands 0.2 s |
| c02 0.30 | Left + Jump | 547 → 476 | **hill 1 starts to grow**, he lands on it |
| c02 0.6–1.15 | none | 476 → 491 | is carried up |
| c02 1.17–2.0 | Left, two jumps | 491 → ≈ 340 | walking alone hardly gains on it; the jumps take him over the top at ≈ c02 1.7, while it still grows (feet y ≈ 34, his head at the upper edge of the picture; nothing there stops or kills him) |
| c02 2.3–2.85 | Left | → 231 | down the left slope, stands |
| c02 4.4–6.8 | Jump five times on the spot | 231 | for fun, nothing reacts |
| c02 6.84–7.75 | Left, two jumps | 231 → 19 | from the slope at 186 (feet 200) over the door, lands left of it |
| c02 8.35–8.47 | **Right** | 19 → ≈ 45 | walks into the door from its **left** side |

### Observation versus inference

- **Solid (3–5 lives):** hill 4 by place; the feint by place; hill 3 a fixed time after it; all sizes and speeds; teeth stand still and are uncovered.
- **One life only:** hill 2's run and sinking, hill 1's growth.
- **Inference:** design values likely 48 / 96 / 240 px of travel (1, 2, 5 tiles), 480, 300, 300 px/s, growth 150 px/s. The lesson per hill: do not land just behind the top (4), do not rest on the top (3), stay calm (2), keep going up (1).
- **Not tried, follows from the shapes:** setting off hill 3 from its foot, stepping back and waiting: it would stop with its left slope from 897 on, and he could then jump the teeth from there, as life 4 did on hill 4.

**UNKNOWN**
- Hill 3: started by the clock 0.49 s after x ≈ 958, or by a second place at x ≈ 900 with ≈ 0.25 s of delay (0.27, 0.22, 0.24 s). The clock fits better (spread 0.016 against 0.05 s). Turning back before 900 would settle it.
- Hill 2's run: by place (x ≈ 727, just past its foot 721), by his landing, or by the clock **0.49 s after hill 3 starts** (237.380 → 237.868, the same interval as before). Lives 1 and 4 were dead by then and hill 2 stood still.
- What makes hill 2 sink: clock (≈ 0.43 s after it stops) or his place (x ≈ 636).
- Hill 1: place x ≈ 535 or his first Left / step after standing there.
- Whether hill 2 could push him into teeth B if he held Right.
- Whether the door also takes him from the slope side (its right part is behind hill 1). His body brushed its upper left corner in the air at x 31 without going in.
- What kills beyond the right edge (a wall that kills, or a pit out of sight). The left edge was not tried.

## S5 (zigzag corridor, floor and ceiling are the same saw line; nothing happens on the way out; at the last peak the door jumps back to the spawn, and on the way back the whole ceiling comes down and closes the corridor) — cleared by the owner (recording `b09_l37_c02`, seconds 11.8–32.4)

Owner's play, recorded passively. Times are seconds of c02; positions screen px (capture / 0.35; terrain ± 1–2, Nib ± 3); **play px = screen px − 160** (in brackets). "Nib x" = centre of his black box, y = feet. Samples ≈ 33 ms.
Room visible from ≈ 11.8 (HUD: 5 squares filled). **2 lives, 1 death, 1 clear**: in the door at **31.45–31.48**. Clearing life 20.86 → 31.47 = **10.6 s**. **Skip was not on offer** in this stage and not used.
Recording hole in play: 28.074–28.407 (Nib in mid-jump, x 959 → 889; no change of the room lies in it).

**In one breath:** a corridor with a saw floor (five peaks, four valleys, all 45°) under a ceiling of the same shape. No spikes, no balls. He runs to the right; the door stands behind the fifth peak. As he reaches that peak (x ≈ 1270), the door shrinks away in 0.2 s and 0.2 s later grows again **exactly at his spawn**, at the other end. He has to go all the way back. When he is about half way (x ≈ 660), the ceiling starts down at 51 px/s and fits into the floor like a second set of teeth: shut after 3.0 s. He is over the last peak ≈ 0.3 s before it would have touched him. Life 1 ended before any of this: he turned round by himself at x 830, went back left and jumped out of the picture on the left.

### Geometry (screen px; play px in brackets)

Every slope is 45° (dx = dy), corners sharp.

| Element | Points (x, y) | Notes |
|---|---|---|
| **Floor line** | (160, 480) → (240, 480) → **(320, 400)** → (440, 520) → **(560, 400)** → (680, 520) → **(800, 400)** → (920, 520) → **(1040, 400)** → (1160, 520) → **(1280, 400)** → (1360, 480) → (1440, 480) | play x: 0, 80, **160**, 280, **400**, 520, **640**, 760, **880**, 1000, **1120**, 1200, 1280. Peaks 240 apart, y 400; valleys y 520; end flats y 480, 80 wide |
| **Ceiling line, at rest** | (160, 288) → (360, 288) → **(440, 368)** → (560, 248) → **(680, 368)** → (800, 248) → **(920, 368)** → (1040, 248) → **(1160, 368)** → (1240, 288) → (1440, 288) | play x: 0, 200, **280**, 400, **520**, 640, **760**, 880, **1000**, 1080, 1280. Between 440 and 1160 it is the floor line moved **152 up** |
| Corridor | 152 high (vertical), ≈ 107 across the slope | mirror-symmetric about x 800 (640) |
| Moving part of the ceiling | the four teeth and everything above them; its outer flanks go on at 45° **up and outward** from (440, 368) and (1160, 368) into the still ceiling | as it sinks, the flat ceiling at y 288 gets shorter: its corner moves outward from x 360 to ≈ 208, and from 1240 to ≈ 1392 |
| Ceiling, shut | 152 lower: teeth in the valleys at y 520 | solid from x 320 to 1280; left and right remain two chambers ending in a point at (320, 400) / (1280, 400) |
| Spawn | centre 224 (64), feet 480 | |
| Door, first | centre 1376 (1216), 1352–1400 wide incl. frame, y 431–480 | its left edge just touches the foot of the last slope |
| Door, second | centre **224 (64)**, 200–248, same y | = spawn = mirror image of the first |
| Edges | x 160 (0) and 1440 (1280), both open | see R37-5-6 |

```
y 248          /\        /\        /\                 ceiling (rest)
y 288 ____    /  \      /  \      /  \    ____
y 368     \  /    \    /    \    /    \  /
           \/      \  /      \  /      \/
y 400   /\   tooth  /\        /\        /\        /\
y 480 _/  \        /  \      /  \      /  \      /  \_
y 520 N    \/        \/        \/        \/          D     floor
x   224 320 440    560  680  800  920  1040 1160 1280 1376
 way out: nothing.   Nib x ~1270 going right -> door 1376 vanishes, back at 224
 way back:           Nib x ~660 going left   -> ceiling down 152 px in 3.0 s
```

**Nib on the slopes**
- **Walking: his speed along the slope stays the usual ≈ 243 px/s**, so x changes by only **≈ 171–175 px/s** (downhill fits 171, 171, 175, 174). Uphill 149–162 px/s to the right, up to 173 to the left (short fits, his box wobbles by ± 4 px; nominal is probably the same 172).
- He stands still on a slope without sliding and stops at once (x 358.6 for 0.23 s, x 830 for 0.23 s).
- He stands on the corner of his body: drawn feet are ≈ 10–13 px above the slope under his centre (half his width).
- **In the air 240–244 px/s sideways**, the usual. So on slopes jumping is ≈ 1.4 times as fast as walking. The owner's way back: 1303 → 251 in 4.95 s = 212 px/s on average.
- Jump height the usual ≈ 57–60 px from the place of take-off, slope or not. From just before a peak (feet ≈ 390–395) the apex is at feet y 340–346, and he comes down 0.45–0.55 s later ≈ 110–130 px further on, near the next valley (550 → ≈ 687; 793 → ≈ 930; 567 → 434; 331 → 193). From the middle of an up-slope he lands again on the same slope ≈ 50 px further (484 → 540).
- No double jump; Jump pressed in the air does nothing.

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R37-5-1** | **Nothing on the way out** | — | the zigzag is plain ground, no teeth, no balls, ceiling still | life 1: 224 → 830 and back, 6.7 s; life 2: 224 → 1270, 5.0 s |
| **R37-5-2** | **The door leaves** | **Nib x ≈ 1270 (1110)**, just before the fifth peak (last sample before 1268.6, first after 1274.3), going right, on the ground | shrinks to its centre (1376, ≈ 455) in **≈ 0.2 s**: full 25.937, a little smaller 25.970, a dot 26.137. He is still 80–100 px away, so it cannot be caught | life 2 only. Not Jump: that button first lights at 26.002, after the start. Not time: life 1 was 6.7 s after its first step (this one 5.0 s) and the door still stood |
| **R37-5-3** | **… and comes back at the spawn** | clock: **0.2 s** nothing, then | grows from its centre at (224, ≈ 455) in **≈ 0.2 s**: a dot 26.37, full 26.57. Total 0.6 s after the trigger. Stays there | life 2 |
| **R37-5-4** | **The ceiling comes down** | only after R37-5-2. Start 29.42 (fit 29.426, first change seen 29.445): Nib then at **x ≈ 660 (500)** going left, in a jump, feet 445. Place or clock: see UNKNOWN 1 | the whole saw part goes straight down at **≈ 51 px/s**, constant, no run-up (fit 51.1, largest error 1.7 px, 82 samples); 152 px in **3.0 s**, shut 32.40–32.42; goes on although he is already in the door (from 31.47). No warning, no shaking seen | life 2. In life 1 he crossed 660 twice (right 15.32, left 17.15) and nothing moved: so place alone is not enough, the door must have left first |
| **R37-5-5** | **The second door is real** | Nib x ≈ 250 (90) or less, on the last slope | grey shadow from 31.48, teeth close 31.95–32.1, sunk 32.2 | 31.47 |
| **R37-5-6** | **Leaving the picture on the left kills** | Nib crosses x ≈ 160 (0) | burst at body height, room shakes | life 1: jumps at x 171 (19.386), not in the picture 19.42, burst 19.453. No spike or wall to be seen there |
| R37-5-7 | Everything resets | death | next life 1.4 s after the burst (20.857), door at the right | 1 life |

**Touching the resting ceiling:** at the top of his jumps his head came within ≈ 2–7 px of a ceiling slope several times (16.71–16.85, 17.85–17.95, 22.80–22.86, 23.87–23.97, 27.04–27.14) and nothing happened; his flight was not visibly changed. It has no drawn teeth.

### Time budget of the way back (reckoned from the measured laws)

- A Nib who **walks on a slope** has ≈ 90–98 px over his head at rest, so the ceiling reaches him **≈ 1.8–1.9 s** after its start (≈ 31.3); on top of a peak or in a valley ≈ 2.1 s (≈ 31.5).
- Once he is over the first peak (x < 320) he is safe: the outer flank goes up and outward.
- From 660 to 320 are 340 px: walking all the way ≈ 2.0 s, i.e. **just too late or on the very edge**; at the owner's pace (209 px/s, with jumps) 1.63 s. He was over the peak at ≈ 31.06.
- Smallest gap over his head: 13.0 px at 30.715 (x 384, in a jump), 14.3 px at 30.914 (x 347, walking up the last slope): a margin of **≈ 0.25–0.3 s**.

### Attempts

| # | Spawn | End | Killed by | How |
|---|---|---|---|---|
| 1 | 11.87 | burst 19.45 | the left edge of the picture | walks right (stops at 359), hops to 830, stops there 0.23 s, turns round **by himself** at 16.35, hops all the way back past the spawn and jumps out at the left. Nothing in the room had changed |
| **2** | 20.86 | **cleared 31.47** | — | below |

### Winning route (life 2)

| Time | Input | Nib x | What happens |
|---|---|---|---|
| 20.95–21.29 | Right | 224 → 281 | up the first slope |
| 21.32 | Jump + Right | 290 → ≈ 437 | over peak 1 into valley 1 |
| 22.13 / 22.33 | Jump + Right | 467 / 516 | two hops up the slope |
| 22.53 | Jump + Right | 550 → ≈ 687 | over peak 2 into valley 2 |
| 23.20 / 23.43 | Jump + Right | 704 / 759 | hops up |
| 23.63 | Jump + Right | 793 → ≈ 930 | over peak 3 into valley 3 |
| 24.33 / 24.53 | Jump + Right | 953 / 1001 | hops up |
| 24.63–25.27 | Right | 1016 → 1133 | walks over peak 4 and down |
| 25.30 | Jump + Right | 1139 → ≈ 1227 | over valley 4 |
| 25.67–25.97 | Right | 1227 → 1274 | up to peak 5; **door goes 25.95** |
| 26.00–26.04 | Jump + Right, let go at once | 1281 → 1309 | jumps, sees it, comes down behind the peak |
| **26.50** | **Left** (held to the end) | 1307 | 0.35 s after the door was gone; door full at the left 26.57 |
| 26.87 | Left + Jump | 1239 → ≈ 1139 | over valley 4's right slope |
| 27.37 / 27.61 | Jump | 1127 / 1071 | up, then over peak 4 (peak of the jump at ≈ 1020) down to valley 3 |
| 28.04–28.41 | Jump tapped | 967 → 889 | recording hole |
| 28.68 | Jump | 836 → ≈ 707 | over peak 3 into valley 2 |
| 29.31 | Jump | 689 → 619 | **ceiling starts 29.42** |
| 29.71 | Jump | 601 → ≈ 473 | over peak 2 into valley 1 |
| 30.25–30.55 | Left | 473 → 424 | **walks** through the valley |
| 30.58 | Jump | 419 → ≈ 364 | hop up the slope, smallest gap 13 px |
| 30.81–31.45 | Left | 364 → 251 | walks over peak 1 (31.06) and down into the door |

He holds the direction all the time; Jump is tapped about every 0.2–0.4 s, many taps fall in the air.

End: the ceiling finishes its way (32.41), the picture stands until the devil screen ≈ 32.9; the map from ≈ 36–38. So this was the last stage of the level.

### Observation versus inference

- **Solid:** the two lines, slope speeds, the door's path and times, the ceiling's speed, way and end.
- **One life only:** everything about the door and the ceiling (R37-5-2 … 5-5).
- **Inference, likely design values:** door 0.2 s out, 0.2 s pause, 0.2 s in; ceiling 152 px in 3.0 s (50.7 px/s); lines at play x ≈ 1110 (10 px before the last peak) and ≈ 500.

**UNKNOWN**
1. **What starts the ceiling:** (a) Nib's place, x ≤ ≈ 660 (play 500; last/first sample 664/656, start could lie one sample earlier: 673), once the door has moved; or (b) a clock: 3.47 s after the door's trigger, 3.05 s after the second door begins to appear, 2.86 s after it is full, 2.92 s after he first presses Left. One life, so it cannot be told apart. A clock counted from the door is quite possible (≈ 3.0–3.5 s are round numbers). For building it matters: with (a) a slow Nib gets the same budget, with (b) he does not.
2. **Whether the ceiling kills or only blocks/crushes** when it touches him: never happened. Being caught between the two lines is presumably death.
3. R37-5-2: place (1270) or "standing on the last slope / feet higher than ≈ 400"; the same thing here. Jumping past the line at height was not tried.
4. Whether the right edge (x 1440) kills like the left one: not tried.
5. Whether the left edge kills by itself or there is something outside the picture: the picture shows nothing.
6. Nothing rolls or bounces in this stage, so no ball data from here.

## What our engine lacks

Found by **reading only** (no Godot run while recording). What says "should work" needs a test in the engine first.

**Is there a walkable slope today?** Not as terrain. `RectTerrain` (core/stage/rect_terrain.gd) takes upright `Rect2` only. The one slanted solid is `rotating_body` (traps/rotating_body.gd): one box that can rest at an angle (`tilt`), turn, and slide with `steps` `to`. Its only slanted use at rest is the roof of 031·4 (45°), which is for a ball, not for Nib. He does stand on tilted boxes: suite 32 checks 15° and 29°.

**Nib himself** (player/player.gd): a `CharacterBody2D` with an upright 24 × 36 box. `floor_max_angle` is never set, so Godot's 45° holds: **45° is exactly the limit**; it should count as floor, but a rounding error to the wrong side makes it a wall. Set it to ≈ 50° for stages with slopes, or build 44°. `floor_snap_length` 6 is enough for walking down 45° at his speed.

| Point | Reference | Ours as it is | Needed |
|---|---|---|---|
| Speed up/down 17° | 243 along x, as on the flat | `floor_constant_speed = true`: 244 **along the slope** → 233 along x (−4 %) | nothing, or accept |
| Speed at 45° | 154–157 up, 172 down along x (down: S3) | 172 both ways | a factor for uphill, if the timing of S2 / S3 needs it (off by default) |
| Look on a slope | uphill corner touches, feet 1–4 px (17°) to ≈ 8 px (45°) above the line | same principle, wider box: feet 3.7 pt (17°), **12 pt (45°)** above the surface under his centre | lower the sprite on slopes, or accept; look at it |
| **Terrain with slanted edges** (S1 ramp; S3 and S5 floors and ceilings; S4 hills) | everywhere | missing | a **polygon terrain piece**: `ConvexPolygonShape2D` / polygon collision, static, drawn as terrain |
| **Moving mountain that carries, sinks** (S2; hills that grow in S4; ceilings in S3, S5) | rides exactly | a mountain can be faked: a square `rotating_body` of side 385, `tilt` 45, centre on the floor line, `behind_terrain`, `steps` with `to`. Carrying and sinking should work | the polygon piece as a mover (steps `to` / `time` / `speed` / `wait` as `moving_block` has), with carry and crush |
| Mint top on slopes | – | `BlockVisual` paints the mint top on the box's upper side only: a box turned 45° shows it on **one** flank, the other looks like an underside; no joining with the floor (`exposed`, covers work on upright rects) | draw the top along every upward edge of the polygon and clean corners where it meets the floor |
| **Balls that bounce on a slope** (S1) | gravity 480, cap 360 per axis, perfect mirror, wall | `ball_body` bounces on level floors only (`floor_y`, `apex_y`, `period`, `vx`), it is solid and kills only from above; `ball_ring.slope` lets a ball **run** down one line, no bounce, no way back up | a lethal ball with the model in S1 (deterministic at fixed step, or the arcs worked out once and played back) |
| Ball 3 of S1, saw of S2 | straight, 750 px/s | `saw_blade` with `steps` `to` + `speed`, `behind_terrain`, `radius` 150; `sliding_hazard` | look only: a plain disc and a swirl do not exist; the saw look we have is fine. Check the draw order: the S2 saw must be hidden by the mountain and stand in front of the sky |
| Teeth along a slope (S3, S5) | ceiling of teeth at 45° | `spikes` and `hidden_spikes` know up, down, left, right only | rows at any angle, with a kill shape that follows, fixed to a moving polygon |
| Door entered from the air (S1) | yes | `ExitDoor.enter_airborne` exists | set it |
| Deadly sides of the room (S2) | yes | `Stage.open_sides` exists | set it |

**Tools that know rectangles only**
- `core/validation/stage_geometry.gd` and the level validator use `solid_rects()`. `rotating_body.solid_rects()` returns the box **without its tilt**: a faked mountain would count as an upright square of 385 (wrong `SPAWN_BLOCKED` / `EXIT_BLOCKED` / jump paths). Reachability has no walking along a slope. Either teach it polygon tops as a chain of small steps, or rely on `dynamic_reach` + the bot.
- `tools/levels/stage_snapshot.gd` already writes turned boxes as four corner points (`q`), so the cards can show slants; a polygon needs the same with n points.
- Suite 27 (trap look) and `DrawRecorder` record rects and polylines only (`draw_rect`, `draw_polyline`); filled polygons are not covered.
- `SolutionBot` should be able to play it: it walks and jumps by position; waits for "on floor" work on slopes if the angle counts as floor.

**Recommended order:** (1) one polygon terrain component, static and moving, with mint tops, for all five stages; (2) `floor_max_angle` and the sprite's height on slopes, with a test that walks 17° and 45° up, down, over a top and through a valley; (3) teeth on a slanted edge; (4) the bouncing ball.
