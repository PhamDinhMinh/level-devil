# Reference L36 — measured notes (Batch 08, owner's play, passive recording)

Status: **5 / 5 stages measured.** Recorded 2026-12-23, the owner played, Claude recorded passively; all five stages cleared through the door, none with Skip.
One agent measured each stage. Captures: `~/qaplay-runs/batch08/b08_l36_c01`, `b08_l36_c02`, `b08_l36_c03`, on the home Mac only (not in git).
Units: about 33 ms between samples, screen px of the 1600 × 720 capture (± 3 px), play px = screen px − 160. S2 is written in play px, the others in screen px.

**The level's idea: what carries him does not wait for him.** Every stage is one ride. The ride starts with his first step, keeps its own clock, and he has to be in the right place on it.

| Stage | What carries him | The way |
|---|---|---|
| S1 | a slow plank under a row of blocks | over the blocks; block 2 comes after him; bait the teeth of the last block |
| S2 | a plank that passes under two stairs | over the stairs, wait for the plank at the first shaft; at the second turn back into the gap that opens behind him |
| S3 | a plank of six tiles that falls apart | jump the front tile and the rear tile as they shoot, then on to the last tile and into the door |
| S4 | a lift with three stops under toothed pillars | at an end, in the middle, on an outer third |
| S5 | a plank that slides away under him, two wall buttons | keep walking on it, jump the pillars' teeth; it gets shorter each time |

## S1 (a slow plank carries him under a row of blocks; block 2 comes after him from behind and shoves him off; block 4 grows spikes once when he jumps at it) — cleared by the owner (recording `b08_l36_c01`, slice `l36s1`)

Owner's play, recorded passively. Times are seconds of c01; positions screen px (capture / 0.35; edges ± 1–2, Nib ± 3); play px = screen px − 160. "Nib x" = centre of his black box. Samples ≈ 33 ms.
Room visible from ≈ 98.0. **6 lives, 5 deaths, 1 clear**: in the door at **157.03–157.06**. Clearing life 138.2 → 157.06 = **18.9 s**. Left through the door, **not** by Skip.
Recording holes: 110.84 (0.27 s), 118.16 (0.30), 121.34 (0.27), 125.73 (0.28), 156.59 (0.28; Nib in mid-jump). None covers a trigger.

**In one breath:** no floor. One plank, 192 wide, sets off to the right with his first step and goes at a constant 81 px/s until it docks at the door. It waits for nobody and stops for nothing. Four solid blocks stand at body height just above its path: they hold him back while the plank slides away below, so he has to go over each one. When he comes past x ≈ 765, block 2, **already behind him**, rushes 192 px right at 450 px/s and sweeps him off the plank. The first jump up at block 4 brings spikes out on its top for 0.9 s, once. A hop on the spot in front of it uses them up.

### Geometry (screen px; play px in brackets)

| Element | x | y | Notes |
|---|---|---|---|
| Plank, at rest | 104.5–296.5 (−55.5…136.5) | 288–336 | 192 × 48; its left 55 px are outside the picture |
| Plank, docked | 1160–1352 (1000–1192) | same | flush against the door's block, one flat floor up to the door |
| Spawn | centre 224 (64) | feet 288 | falls in / assembles there |
| Block 1 | 344–392 (184–232) | 240–288 | solid, 48 × 48, never moves |
| Block 2, at rest | 632–680 (472–520) | same | solid, **moves** |
| Block 2, after its run | 824–872 (664–712) | same | stays; 48 px gap to block 3 |
| Block 3 | 920–968 (760–808) | same | solid, never moves |
| Block 4 | 1208–1256 (1048–1096) | same | solid, never moves; **spikes on top** ≈ 14 px high (to y 226), three points |
| Door block / door | 1352–1400 (1192–1240) | 288–336 / 240–288 | real door, feet level = top of the plank |

Block spacing 288 px (240 clear between them). The underside of the blocks is exactly the top of the plank. No floor or ceiling.

```
y 240         [B1]               [B2] ~~450 px/s~~> [B2']  [B3]                 [B4]^^^       [door]
y 288  =========N==>  81 px/s                                                                 [block]
x    104  224  296 344 392      632 680           824 872 920 968            1208 1256      1352 1400
 triggers (Nib x):  first step -> plank      765 -> block 2 runs      jump at ≈1185-1190 -> spikes on B4
```

**Nib:** walks ≈ 243 px/s; on the plank its 81 px/s is **added** (≈ 325 px/s going right). In the air only his own ≈ 243–254 px/s, nothing from the plank. Standing on the plank he rides at 80–81 px/s; standing on a block he stays where he is. A block in front stops him and the plank slips on under his feet, harmlessly.

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R36-1-1** | **The plank sets off** | his **first step right** (Nib x leaves 224; first movement at 226–233). Not by the clock: he stood still 1.0 s in life 1 and nothing moved. Not by Jump: held in life 4 (116.53–116.60) without effect, though he was still spawning | no delay seen, no run-up | start (fit) 99.021, 104.598, 108.147, 116.712, 130.057, 138.551; Right first seen 99.046, 104.595, 108.103, 116.627, 130.076, 138.580 |
| **R36-1-2** | **It never waits** | — | **81.0–81.25 px/s** in all 6 lives (largest error of a straight line 1.3–3.4 px). Same with Nib on it, standing on a block, blocked, in the air or dead; no button changes it | all lives |
| **R36-1-3** | **It docks at the door** | its right end reaches 1352 | stops dead and stays; 1055.5 px = **13.0 s** after its start | 151.51 (predicted 151.55), life 6 only |
| **R36-1-4** | **Blocks are plain solid** | — | top can be stood on, sides only stop him. The plank passes below | block 1 lives 1, 4, 5, 6; block 2 from the left lives 4, 5, 6; block 3 lives 4, 6 |
| **R36-1-5** | **Block 2 comes from behind** | **Nib x ≥ ≈ 765** (764, 766, 761–773) | no delay seen; 632 → 824 = 192 px right at **≈ 450 px/s** (446–457), **0.43 s**, then stays for the life. It pushes him at its own speed, does not kill by itself, and stops 48 px short of block 3 | starts 114.13, 123.84, 145.25. Riding with no button held (life 3), at the start of a jump (life 4), walking (life 6): so place, not a button. Plank's right end then at 783, 876, 840 and 5.98, 7.13, 6.69 s after its start: so neither plank nor clock. Life 5 never got past x ≈ 625 and the block stood still |
| **R36-1-6** | **Spikes on block 4, once** | he **jumps** at it from the left: spikes start when his feet reach the height of its top (y ≈ 240) at x ≈ 1185–1191 | out in ≈ 0.07 s to y 226, stay **≈ 0.9 s** in all, then gone for the rest of the life | 128.49 (life 4), 150.58 (life 6). Second jump over it (151.83) and 1 s standing on top (155.6–156.6): nothing |
| **R36-1-7** | **The spikes kill** | touch | burst at once. Last alive x 1205, feet 226 | 128.569 alive → 128.603 burst |
| **R36-1-8** | **Falling kills** | bottom of the picture | burst, room shakes | 103.26, ≈ 106.73, 115.36, 136.74 (lives 1, 2, 3, 5) |
| **R36-1-9** | **Everything resets** | death | plank at rest, block 2 back at 632, no spikes; room reset 1.1–1.5 s after the burst | all lives |

R36-1-6, why height and not x alone: in life 6 he had already stood at x 1184–1190 for ≈ 0.1 s and rose there; spikes came 0.12 s after take-off. In life 4 he flew in from 1164 and they came 0.09 s after take-off. Feet crossing y 240 fits both within one sample.

### Attempts

| # | Spawn | Leaves the plank | Killed by | How |
|---|---|---|---|---|
| 1 | 98.0 | 102.3 | fall | jumps onto block 1 at once, waits on it until the plank is below, gets on, then walks right off the **front** end (Nib 579, end 567) |
| 2 | 104.4 | 105.8 | fall | goes over block 1 without waiting: the front end is only at ≈ 397 when he comes down at 413 |
| 3 | 107.9 | 114.4 | **block 2** | rides on, no button; it hits him at 114.36 (Nib 784), pushes him 97 px in 0.2 s, off the front end (≈ 806) at about 114.45 |
| 4 | 116.4 | — | **spikes** | jumps as block 2 starts, it passes **under** him, he lands on it. Goes back down behind it, over blocks 2 and 3, rides to 1161 and jumps straight onto block 4 |
| 5 | 129.9 | 135.8 | fall | held by block 2, jumps up twice, on the second jump goes back left and misses the **rear** end (Nib 558, end 571) |
| **6** | 138.2 | — | **cleared 157.06** | see below |

Totals: falls by his own step 3, pushed off by block 2 1, spikes 1.

### Winning route (life 6)

| Time | Input | Nib x | What happens |
|---|---|---|---|
| 138.58 | Right | 224 | plank starts |
| 138.95–139.22 | Jump + Right | 307 → 376 | lands on block 1, **waits 2.3 s** while the plank goes under it |
| 141.55–142.09 | Jump + Right (held) | 384 → 516 | down on the plank (391–583) |
| 142.72 | Right, short | 584 → 616 | then carried on until block 2 stops him at 624 |
| 143.49 | Jump + Right | 624 → 661 | on top of block 2 |
| 144.34 | Jump + Right | 661 → ≈ 724 | down on the plank |
| 145.15–145.28 | Right | 730 → 773 | **passes 765: block 2 starts 145.25** |
| ≈ 145.53 | none | 804 | it reaches him and shoves him to 867 |
| 145.65 | **Jump**, then Left | 867 → 881 → 833 | jumps just before the plank ends (871), comes back **onto block 2**, now at 824–872 |
| 146.68 | Jump + Right | 830 → 916 | on top of block 3; waits, one step right to 941 |
| 148.65–149.19 | Jump + Right | 946 → 1076 | down on the plank |
| to 150.46 | none | 1076 → 1190 | carried to block 4 |
| 150.46 | **Jump on the spot** | 1190 | **spikes come out 150.58**, he comes down beside them |
| to 151.83 | none | 1198 | held by the block; spikes gone 151.47; plank docks 151.51 |
| 151.83–152.40 | Jump + Right | 1199 → 1304 | over block 4 onto the docked plank |
| 153.6–155.6 | Left, hops | 1307 → 1247 | plays about, goes back onto block 4 (not needed) |
| 156.59–157.02 | Jump + Right | 1251 → 1353 | into the door |

End: his grey shadow in the door from 157.06, teeth close it ≈ 157.6, it sinks into the floor by 157.8, empty room until 158.58, then an advertisement. Skip was on offer from ≈ 130; the last inputs lead into the door and the door closes on him before the advertisement.

### Observation versus inference

- **Solid:** all places, sizes, speeds; plank independent of Nib once started; block 2 by place; spikes only on the first jump; block 2 pushes and does not kill.
- **Two lives only:** the spikes (4 and 6). **One life only:** docking.
- **Inference:** likely design values: plank 80 px/s, block 2 four tiles (192) at 450 px/s, spikes ≈ 0.9 s.
- **Margins:** block 2 reaches a riding Nib ≈ 0.23–0.28 s after its start; one jump at the trigger clears it (life 4). Hence the two answers: jump as it comes, or have more plank in front of him than it can push him along (its front ends at 872, so he is left at ≈ 881; the plank's right end would have to be beyond that).

**UNKNOWN**
- Plank start: "first step / x > ≈ 226" or "Right held". Right was the first direction in every life; life 4 held it ≈ 0.09 s before the plank moved, but he was still landing. A first step **left** was never tried.
- Whether block 2 looks at x only, or also at his being past it (he always was).
- Spikes: a zone above/beside the top of block 4, or a jump pressed near it (0.09 and 0.12 s after take-off, sampled every 0.033 s). Coming at it higher, or from the right as the first contact, was never tried.
- Whether block 2 would crush him against block 3 (it leaves 48 px, so probably not).
- Whether he could simply walk into the door from the docked plank: level floor, nothing in between, but he jumped in.

## S2 (one plank runs right to left under two stairs he has to climb over; at the first shaft it peeks out, jumps back and makes him wait; at the second the obvious shaft is a trap and a gap that opens behind him is the way) — cleared by the owner (recordings `b08_l36_c01` + `c02`, slices `l36s2a`, `l36s2b`)

Owner's play, recorded passively. **Times are seconds of c01; for c02 add 241.614** (from the two `t0`), so c02 time = T − 241.614. **All x are play px** (capture / 0.35 − 160; ± 3, fitted edges ± 1), y = capture / 0.35. "Nib x" = centre of his black box, y = his feet. Samples ≈ 33 ms.
Room visible from ≈ 171.0. **9 lives, 8 deaths, 1 clear**: in the door at **287.50–287.57** (c02 45.9). Clearing life 269.9 → 287.5 = **17.6 s**. **Skip was not used.**
Holes: 194.37 (0.15 s), 212.35 (0.22), 222.62 (0.23), 227.67 (0.18), **240.00–241.71 (between the chunks; life 7 climbs the last step and the gap opens in it)**, 249.52 (0.20), 262.02 (0.28), 277.27 (0.27), 284.89 (0.27).

**In one breath:** no floor, only a plank 3 tiles wide. His first step left sets it off; it carries him at 84 px/s to a stair hanging from nothing, which stops him while the plank slides on below. He climbs five steps of 48 and stands above a shaft down. The plank's edge shows in the shaft, jumps back 23 px and hides for 1.3 s: who drops at the sight of it falls. Then it goes on, at 66 px/s, to the end. He drops on it, rides to a second, identical stair and climbs again. When he comes onto the top column, the column right **behind** him disappears and leaves a gap. The shaft in front, which was right the first time, shuts under him and holds him until the plank is gone. He must turn back right, drop through the gap and ride to the door.

### Geometry (play px; 48 px grid)

| Element | x | y | Notes |
|---|---|---|---|
| Plank, at rest | 1144–1288 | 432–480 | 144 × 48; its last 8 px are outside the picture (edge at 1280) |
| Spawn | centre 1216–1219 | feet 432 | middle of the plank |
| Right stair, steps from the right | 952–1000 · 904–952 · 856–904 · 808–856 · top 760–808 | tops 384 · 336 · 288 · 240 · **192** | one solid piece, flat underside **432** = top of the plank; 760–1000 |
| Right shaft | 712–760 | 96 down to 384, open below | wall on its left to y 384 |
| Left stair | 424–472 · 376–424 · 328–376 · **280–328** · top **232–280** | same tops | the same stair 528 px further left; 232–472 |
| Left shaft | 184–232 | same | |
| Ceiling | above each stair 96, then down in steps of 48 at 856, 904, 952, 1000, 1048 (left: −528) | 96 … 384 | 96 free above the top steps, 144 above the lower ones; between and beside the stairs the ceiling is at 384, so on the plank he has only 48 |
| Shaft block | 184–232 | 336–384 | appears in the left shaft |
| Door block / door | 0–89 / 44–85 | 432–480 / ≈ 387–432 | sill level with the plank; the plank slides **behind** the door block and out of the picture |

```
y  96        ____                                 ____
y 192       |s |[T]\__                           |s |[T]\__        T = top step
y 240       |h |[T][g]\__                        |h |      \__     g = gap 280-328 (opens)
y 336       |##|[T][g]   \__                     |a |         \__  ## = block that shuts the shaft
y 384 ______|  |[T][g][     ]__________________|f |[            ]________________
y 432 [D]                                         t                         N
y 480 [block]                                            84 px/s <--- [==plank==]
x   0  89   184 232 280 328   472              712 760          1000    1144  1288
```

**Nib:** walks ≈ 240–250 px/s, falls at up to ≈ 600 px/s. The plank carries him exactly. A step in front stops him and the plank goes on under his feet, harmlessly. Each step is 48 px; he climbs all five in ≈ 1.6 s with Left held and nine quick taps on Jump (some of them fall in the air).

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R36-2-1** | **The plank sets off** | his **first step left** from the spawn, Nib x between 1210 and 1201. Not time (stands 1.0 s in life 2), not Jump (held on landing, life 2: nothing), not Left alone: held while he is still appearing it does nothing (lives 6, 9), and in life 4 it was let go before he crossed the line, and the plank started | no delay seen; **84.3 px/s** left (84.1–84.5) | start (fit) 172.268, 179.435, 186.363, 188.765, 200.391, 219.897, 227.830, 251.713, 270.344 |
| **R36-2-2** | **It waits for nobody** | — | same speed with him on it, blocked, climbing or dead | all lives |
| **R36-2-3** | **It peeks out and jumps back** | the plank's own place or clock: left edge at 736–737, **4.84–4.88 s** after its start. Not Nib: he was on top at 781–821 (6 lives), on the plank at 741 (life 2), dead (life 1) | it shows 23 px (half a tile) in the shaft, then is at **760** within one sample (≥ 700 px/s, perhaps at once): hidden exactly under the stair, the shaft empty | seen at 760: 177.126, 184.310, 193.601, 205.262, 224.763, 232.696, 256.575, 275.203 (8 of 8) |
| **R36-2-4** | **It waits, then goes on slower** | clock, **1.30–1.34 s** after the jump back | left at **66.3 px/s** to the end, no further stop | leaves 185.62, 194.94, 206.58, 226.10, 234.00, 257.90, 276.54 (lives 2, 4–9; Nib falling or dead in 2 and 6) |
| **R36-2-5** | **The gap opens behind him** | Nib comes over the top column of the left stair: x between 284–289 and 276–281, still in the air. Not the plank: its left edge was at 300, 160, 337 | column 280–328 (y 240–432) is eaten from right to left in ≈ 0.08 s (≈ 600 px/s) and stays open for the life. It **helps** | 213.50, 266.92, 282.92; life 7 in the hole between chunks |
| **R36-2-6** | **The foot of the top column goes too** | **≈ 0.24 s** after R36-2-5 | the bottom tile of 232–280 goes from 432 up to 384 in ≈ 0.08 s. Only so can he ride on under it to the door | first change 213.735, ≈ 267.18, 283.157 (3 of 3) |
| **R36-2-7** | **The left shaft shuts** | Nib falls in the shaft: x 196, feet between 266 and 286, ≈ 0.2 s after he began to fall | the block comes out of the column's side to the left, 48 px in ≈ 0.08 s, top 336. He lands on it: not hurt, but shut in (he needs 144 px up, a jump is ≈ 57) | 243.34 (life 7 only) |
| **R36-2-8** | **… and opens when it is too late** | ≈ **5.2 s** after shutting; jumping (11 presses) does nothing | goes back in ≈ 0.08 s; the plank has been gone for ≈ 2 s; he falls | 248.52 (life 7) |
| **R36-2-9** | **Nothing at the right stair** | — | no gap and no block there; its shaft is the way | lives 4, 5, 7, 8, 9 |
| **R36-2-10** | **Falling kills** | bottom of the picture | burst, room shakes | 8 of 8 deaths |
| **R36-2-11** | **The door is real** | Nib x ≈ 85 on the plank | shadow, teeth, the door sinks | 287.5 |
| **R36-2-12** | Everything resets | death | plank back at 1144, gap shut, next life 0.9–1.8 s after the burst | all lives |

**Windows.** Right shaft: he lands at x 724, so the plank's left edge must be below ≈ 731 and its right above ≈ 717, i.e. **0.4–2.8 s after it leaves**; stepping off the top takes ≈ 0.6 s to the landing. Left gap: he lands at 290–301, plank left edge ≈ 142–308, i.e. 6.8–9.3 s after it leaves.

### Attempts

| # | Spawn | Burst | Killed by | How |
|---|---|---|---|---|
| 1 | 171.0 | 177.09 | no plank | climbs without a pause and drops through the right shaft at ≈ 176.1; passes 432 at 176.64, the plank's edge is still at 775 |
| 2 | 178.4 | 184.95 | **the plank jumps back** | drops so that he lands on the edge (741, ≈ 184.25); at 184.31 it is gone from under him |
| 3 | 186.0 | 187.25 | front end | walks left on the plank faster than it goes, off its front at 1099 |
| 4 | 188.4 | 197.97 | front end | waits, drops at 196.3 and lands well, but keeps Left held and runs off the front (595, edge 603) |
| 5 | 199.6 | 218.42 | rear end | does everything right as far as x 130, 45 px from the door; then taps Right and jumps right, off the rear end (199, end 157). Nothing in the room made him |
| 6 | 219.4 | 226.16 | no plank | drops at 225.03, in the 1.3 s in which the plank stands hidden |
| 7 | 227.4 | 249.39 | **the shut shaft** | takes the left shaft as he did the right one: shut in 243.4–248.5 |
| 8 | 251.2 | ≈ 268.65 | too late | stands 2.7 s on two steps of the left stair; through the gap he passes 432 at 268.12, the plank's right end is at 227 |
| **9** | 269.9 | — | **cleared 287.5** | below |

Totals: off the plank's ends by himself 3, dropped with no plank below 3, plank jumps back 1, shut shaft 1.

### Winning route (life 9)

| Time | Input | Nib x | Plank left edge | What happens |
|---|---|---|---|---|
| 270.32–270.49 | Left | 1216 → 1161 | starts 270.34 | rides, no button |
| 272.06–273.63 | Left (nearly held), 9 × Jump | 1016 → 819 | 1000 → 867 | up the right stair, five steps |
| 274.50 | Left, short | 799 → 770 | 793 | stands on the top step, **waits 2.7 s** |
| 275.20 | none | 770 | 737 → **760** | the plank peeks out and jumps back |
| 276.54 | none | 770 | leaves 760 | |
| 277.21–277.54 | Left | 767 → 724 | 717 | into the right shaft; lands ≈ 277.8 |
| 278.11, short | Left | 699 → 681 | 657 | nearer to the middle, then rides, no button |
| 280.98–282.62 | Left, 8 × Jump | 484 → 293 | 466 → 357 | up the left stair |
| 282.66–282.96 | Jump, then Left | 293 → 261 | 354 → 334 | onto the top column; **gap opens 282.92**, foot gone 283.16–283.22 |
| 283.56–283.72 | **Right**, two taps | 253 → 293 → 301 | 297 → 283 | turns back, into the gap; lands 284.25 on 253–397 |
| 283.72 to the end | **none** | 301 → 87 | 249 → 33 | the plank carries him under the column and into the door |

End: shadow and teeth in the door from ≈ 287.6, it sinks 288.1–288.3, empty room to ≈ 289.1, then an advertisement (c02 47.6–78). After it the same empty room (door gone, gap open) for a moment, the devil screen, and **stage 3** starts (c02 ≈ 81). "Skip >>" was on offer from ≈ 200 on and stood there untouched after the door had closed: not skipped.

### Observation versus inference

- **Solid:** places and sizes; plank start, speeds, jump back and wait (7–9 lives); gap by Nib's place (3 lives, plank in three different places).
- **One life only:** the shut shaft and its opening.
- **Inference:** likely design values: 84 and 66 px/s; peek half a tile (24); wait 1.25–1.33 s; moving pieces 600 px/s; shaft shut 5 s.

**UNKNOWN**
1. Plank start: "x below ≈ 1205" or "the first step he walks". A first step to the right was never tried.
2. Jump back: the plank's place (736) or its clock (≈ 4.85 s); the same thing at constant speed. Whether it moves at once or very fast: one sample.
3. Gap: only x (≈ 280), or x together with height; he always came from the step beside it. He was in the air each time.
4. Shaft: Nib's height (≈ 260–285), or ≈ 0.1–0.2 s after x < 232. One life.
5. Opening of the shaft: a clock from the shutting (5.2 s), or the plank having gone. One life.
6. R36-2-6: a clock (0.24 s) after the gap, or a second step of the same movement; for building it is the same.
7. Whether the left shaft also shuts if he enters it after having gone back into the gap: never tried.

## S3 (a six-tile plank carries him to the door and loses its tiles on the way: the front tile rises and shoots back at him, the middle drops out, the rear tile rises and shoots him from behind, then the rest falls tile by tile) — cleared by the owner (recording `b08_l36_c02`, slice `l36s3`)

Owner's play, recorded passively. Times are seconds of c02; positions screen px (capture / 0.35; fitted edges ± 1–2, Nib ± 3); play px = screen px − 160. "Nib x" = centre of his black box, y = his feet. Samples ≈ 33 ms.
Room visible from ≈ 80.6. **11 lives, 10 deaths, 1 clear**: in the door at **198.17–198.20**. Clearing life 185.87 → 198.2 = **12.3 s**, of which 12.0 s after the plank's start. **Skip was not used** (see the end).
Recording holes in play: 85.15 (0.35 s; covers the first rise of life 1), 98.03 (0.20), 102.93 (0.25), 110.66, 136.58 (0.13), 148.74, 156.51, 164.13 (0.22), 171.78 (0.37). Event times below are straight-line fits, so better than one sample (± 0.02 s).

**In one breath:** no floor. The plank sets off with his first step, 81 px/s, like the plank of S1, and carries him. When **he** passes x ≈ 480 the front tile rises to body height and 1 s later shoots **left** over the plank at 460 px/s. When he passes ≈ 765 the middle tile drops out (3 → 2 + 2 tiles with a hole). When he passes ≈ 1006 the rear tile rises and 1 s later shoots **right**; from the same moment a clock runs that drops the other rear tile (+2.24 s), the rear half of his own pair (+2.49 s) and the last tile (+3.75 s). He has to stand on the front tile and jump from it into the door before that. The flying tiles do not kill; they push, or carry him if he stands on them. Every death is a fall.

### Geometry (screen px; play px in brackets)

| Element | x | y | Notes |
|---|---|---|---|
| Plank, at rest | 104–392 (−56…232) | 431–480 (likely 432–480) | 6 tiles of 48; the left 56 px are outside the picture |
| Spawn | centre 247–252 (≈ 88–92) | feet 431 | assembles there |
| Tiles 1…6, from the rear, at rest | 104, 152, 200, 248, 296, 344 (left edges) | same | tile k is at rest place + s; **s** = way of the plank |
| Tile 6 (front) and tile 1 (rear), risen | on top of their neighbours' level | 383/386–431 | exactly one tile up: stands on the line of Nib's body |
| Door block / door | 1352–1400 (1192–1240) | 431–480 / ≈ 383–431 | real door; sill level with the plank's top |

No floor, no ceiling, no other piece.

```
rest       [1][2][3][4][5][6]                                                      [door]
                N -->  81 px/s                                                     [block]
x≥480:     [1][2][3][4][5]  6^   then  <~~~460 px/s~~~ 6
x≥765:     [1][2]   [4][5]         3 drops
x≥1006:    1^ [2]   [4][5]         then 1 ~~~460 px/s~~~>  through the door block and away
 +2.24               [4][5]        2 drops
 +2.49                  [5]        4 drops
 +3.75                             5 drops
```

**Nib:** as in S1: walks ≈ 243 px/s, the plank's 81 px/s is added while he stands on it, nothing from it in the air (x constant in a jump without a button). Jump ≈ 63 px high.

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R36-3-1** | **The plank sets off** | his **first step right** (first movement at Nib x 250–255) | at once, no run-up, constant **81.0–81.7 px/s** in all 11 lives (long fits 81.33–81.42). Not time (life 1: 2.9 s idle), not a jump on the spot (lives 1, 5) | 83.50, 88.90, 94.61, 110.43, 123.37, 128.65, 140.80, 153.15, 166.35, 181.17, 186.15 |
| **R36-3-2** | **It never waits** | — | same speed with Nib standing, jumping, carried off or dead | all lives |
| **R36-3-3** | **The front tile (6) rises** | **Nib x ≥ ≈ 480** (his place in the room) | goes up 48 px at ≈ 74 px/s (0.65 s) while it keeps travelling with the plank; a Nib on it is lifted | table A: Nib 475–492 in all 9 clean lives, plank's way 97 to 272 px, time since the start 1.2 to 3.3 s. So neither clock nor plank. He need not stand on it (lives 3, 11: he was one or more tiles behind) |
| **R36-3-4** | **It shoots back** | **0.98 s after R36-3-3** (0.970–0.992); no input or place of Nib matters | from rest at once **≈ 462 px/s left** (460–470), at body height over the whole plank, out of the picture on the left. **Pushes** a Nib in its way at its own speed off the rear end; **carries** one who stands on it; does not kill | delay in the 9 lives with a clean rise; the shot itself in all 11 |
| **R36-3-5** | **The middle tile (3) drops** | **Nib x ≥ ≈ 765** (last/first sample 752/764, 764/767, 764/767, 764/767, 758/764, 767/775, 764/767) | falls at once, straight down (it stops travelling), constant **600 px/s**. Leaves a 48 px hole between two pairs | 7 of 7; plank's way 428 to 515 px, 5.3 to 6.3 s after the start. Harmless unless he stands on it: Nib would have to be 200–248 behind the plank's zero (rest place + s) at that moment; lives 3 and 8 stood just in front of it |
| **R36-3-6** | **The rear tile (1) rises** | **Nib x ≥ ≈ 1006** (1004–1010 in 7 of 7; plank's way 668 to 737) | as R36-3-3: 48 px, ≈ 74 px/s, travelling on | table A |
| **R36-3-7** | **It shoots forward** | **0.99 s after R36-3-6** (0.984–1.002) | **≈ 460 px/s right** over the plank, reaches a Nib on the front pair ≈ 0.4 s later, passes **behind** the door block and leaves the picture. Pushes him off the front end or carries him; does not kill. In front of the door it is out of the way ≈ 1.1 s after the shot | 7 of 7 |
| **R36-3-8** | **The rest falls by a clock from R36-3-6** | tile 2 at **+2.24 s** (2.235–2.262), tile 4 at **+2.49 s** (2.481–2.507), tile 5 at **+3.75 s** (3.743–3.747) | each stops travelling and sinks straight down at a constant **300 px/s** (half of the middle tile). A Nib on it sinks with it and can still jump off | tile 2 and 4: 7 of 7, tile 5: 4 of 4 seen. Runs on when he is dead (lives 4, 6, 7, 8), so not his place; plank's way 851 to 919 px, so not the plank's place |
| **R36-3-9** | **The plank docks** | front end reaches the door block (s ≈ 1007) | stands flush at 1352; **the clock goes on**: tile 5 falls 0.4 s later all the same | life 3 only: docked 107.02, fell 107.41 |
| **R36-3-10** | **The door is real** | Nib in it (centre ≥ ≈ 1372) also from above, in the air | grey shadow, teeth, the door closes and sinks | 198.17–198.20 |
| **R36-3-11** | **Falling kills** | bottom of the picture | burst, room shakes | all 10 deaths |
| **R36-3-12** | **Everything resets** | death | all six tiles back at rest; room back 1.1–1.5 s after he falls out | all lives |

**Table A** (fitted times; s = way of the plank at that moment)

| Life | start | tile 6 rises (Nib, s) | shot | tile 3 drops (Nib, s) | tile 1 rises (Nib, s) | shot | tile 2 / 4 / 5 fall, after "tile 1 rises" |
|---|---|---|---|---|---|---|---|
| 1 | 83.50 | in the hole (461→487) | 86.38 | — | — | — | — |
| 2 | 88.90 | ≈ 90.74 (≈ 480, 150) | 91.72 | — | — | — | — |
| 3 | 94.61 | 97.95 (481–484, 272) | 98.92 | 100.89 (752–764, 511) | 103.66 (1004–1007, 737) | 104.65 | 2.24 / 2.49 / 3.75 |
| 4 | 110.43 | 112.20 (478–481, 145) | 113.19 | 116.41 (764–767, 487) | 118.93 (1004–1007, 692) | 119.92 | 2.24 / 2.49 |
| 5 | 123.37 | 124.90 (475–478, 124) | 125.87 | — | — | — | — |
| 6 | 128.65 | 129.84 (478–481, 97) | 130.83 | 134.13 (764–767, 446) | 137.08 (1004–1007, 686) | 138.07 | 2.24 / 2.50 |
| 7 | 140.80 | 142.47 (478–481, 136) | 143.46 | 146.30 (764–767, 448) | 149.26 (1007–1010, 688) | 150.26 | 2.26 / 2.48 |
| 8 | 153.15 | 154.54 (481–492, 113) | 155.53 | 159.48 (758–764, 515) | 161.69 (1007–1010, 695) | 162.68 | 2.24 / 2.49 / 3.75 |
| 9 | 166.35 | 167.66 (478–481, 106) | 168.63 | 172.28 (767–775, 483) | 174.56 (1007–1010, 668) | 175.56 | 2.26 / 2.51 / 3.74 |
| 10 | 181.17 | 182.74 (478–481, 128) | 183.73 | — | — | — | — |
| **11** | 186.15 | 188.59 (478–481, 198) | 189.58 | 191.42 (764–767, 428) | 194.37 (1004–1007, 669) | 195.36 | 2.24 / 2.49 / 3.75 |

(The start is the zero of the fitted line; life 2's rise is reckoned back from its shot, because the fit was spoiled.)

### Attempts

| # | Room | Death | Lost to | How (all end in a fall) |
|---|---|---|---|---|
| 1 | 80.6 | 87.44 | tile 6 | stands on the plank, no button; pushed left from 558 off the rear end (Nib 287) |
| 2 | 88.7 | 93.05 | tile 6 | jumps at it 0.25 s before the shot, lands on top, is carried back; steps off at 374, plank's rear end already at 386 |
| 3 | 94.4 | 108.60 | the clock | jumps over tile 6 and over tile 1. Last tile docks at the door; he jumps up at 1290–1315, comes down on it at 1315 and **stands 0.13 s without a button** when it falls; jumps off it too late, passes **under** the door block |
| 4 | 109.9 | 121.06 | tile 1 | lifted by tile 6, gets down and hops over it. Later stands still: pushed from 1121 off the front end (Nib 1207), jump too late |
| 5 | 122.3 | 127.24 | tile 6 | rides on top of it, does not jump off in time |
| 6 | 128.5 | 139.32 | his jump back | rides tile 6, jumps back onto the plank. Jumps tile 1 at 1101 but holds Left 0.25 s: comes down at 1051, his pair begins at 1074: into the hole |
| 7 | 140.7 | 151.34 | his jump back | the same: Left 0.2 s, comes down at 1041, the pair begins at 1063 |
| 8 | 152.4 | 164.45 | tile 1 | lands on top of tile 1 and rides it to the door (1354, feet 380, level with the door's top), then turns Left and falls in front of it at 1318 |
| 9 | 165.9 | 179.37 | the clock | everything right, but stays on the last tile until it falls (178.30, Nib 1281); jumps from it 0.3 s later, too low, passes under the door |
| 10 | 180.9 | 184.70 | his jump | jumps **forward** from the risen tile 6 and comes down at 630, in front of the plank (front end 587) |
| **11** | 185.87 | — | **cleared 198.2** | see below |

Totals: tile 6 3 (+ 1 by his own jump off it), tile 1 2, jump back into the hole 2, the clock 2.

### Winning route (life 11)

| Time | Input | Nib x | What happens |
|---|---|---|---|
| 186.07–186.24 | Right (and Jump, no effect seen) | 251 → 272 | plank starts 186.15 |
| 186.30–186.44 | Jump + Right | 290 → 330 | a hop, not needed |
| to 189.48 | none | 330 → 547 | is carried; **passes 480: tile 6 rises 188.59**, he stays one tile behind it |
| 189.48–189.81 | **Jump + Right** | 551 → 632 | up 0.1 s before the shot (189.58); **tile 6 passes under him** (he at 601–610, feet 368); lands at 647 on the plank's front tile (413–653) |
| to 195.63 | none, 5.7 s | 647 → 1107 | stands on the front pair; tile 3 drops 191.42; tile 1 rises 194.37, shoots 195.36 |
| 195.63–195.83 | **Jump**, a touch of Left (0.13 s) | 1108 → 1078 | tile 1 passes under him; he lands at 1081 on tile 4 (pair 1057–1153) |
| 196.26–196.36 | Right | 1092 → 1144 | onto tile 5 (from 1131). Tile 2 falls 196.61 |
| 196.90–196.96 | Right, short | 1184 → 1212 | middle of tile 5; tile 4 has just fallen (196.86) |
| to 197.80 | none | 1212 → 1281 | carried on tile 5 |
| 197.80–198.2 | **Jump + Right** | 1281 → 1372 | from tile 5 (1243–1291), 61 px short of the door block, into the door from above; tile 5 falls behind him 198.12 |

End: shadow and teeth in the door from 198.20 on, closed ≈ 198.8, sunk into the block by ≈ 199.0; empty room until ≈ 199.6; advertisement slides in from 199.7. "Skip >>" was on offer from ≈ 122.6 and still stands there unchanged after the door has gone. The last inputs are Jump + Right into the door, and the door closes **0.9 s before** the advertisement: **not skipped**.

### Observation versus inference

- **Solid:** the three places (480, 765, 1006), the delays, speeds, order of the falls; tiles push or carry and do not kill.
- **Few lives:** docking (life 3 only), carried by tile 1 (life 8 only), tile 5's fall (4 lives).
- **Inference, likely design values:** plank 80 px/s; rise 48 px in ≈ 0.65 s and shot ≈ 1.0 s after the trigger, at ≈ 460 px/s; falls 600 and 300 px/s; clock 2.25 / 2.5 / 3.75 s. 765 is the same line as block 2 of S1.
- **Margin at the door:** the last tile falls 3.75 s after he passes 1006 = 305 px further on. Its front end is then at 344 + s + 305 (s at the trigger): 1317 in lives 9 and 11, 35 px short of the door block, so a jump is needed. If he passes 1006 while standing **at least 40 px behind the plank's front end** (s ≥ 702) the plank docks before the fall, and by R36-3-9 he has a level way into the door for (s − 702) / 81 seconds. Only life 3 got there (0.4 s) and did not use it.

**UNKNOWN**
- Plank start: "first step / x > ≈ 250" or "Right pressed": Right was the first direction in every life; a first step Left was never tried.
- Whether the three lines look at his x only or also need him alive or on the plank (he was always on the plank, on the risen tile or just above it).
- Whether he can walk from the docked last tile into the door (level floor, never tried).
- Whether tile 1 or 6 can crush him against something: nothing stands in their way in this room.
- Whether the door's top can be stood on (life 8 was at 1354 with feet 380 for one or two samples while jumping).
- What he would do standing on tile 3 when it drops, or on tile 2 or 4: never happened. By tile 5 he sinks with it and can still jump.

## S4 (a lift that runs on its own clock and stops under three pillars: the teeth show where he must stand on the first two, on the third they lie and the lift itself opens) — cleared by the owner (recording `b08_l36_c03`, slice `l36s4`)

Owner's play, recorded passively. Times are seconds of c03. Positions are screen px (Nib ± 3 px, edges ± 1–2 px); play px = screen px − 160. "Nib x" = centre of his black box.
The slice holds the **whole stage**: teeth/eyes transition 5–6.3 with 3 squares filled before it, room from ≈ 6.3, first input 7.03 (HUD: 4 squares filled during this stage).
**2 lives, 1 death, 1 clear** in the door at **39.85**. Clearing life 13.3 → 39.85 = 26.6 s. Skip **not** used: his shadow stands in the door, its teeth close 40.3–40.5, the door sinks, then the normal transition 41.2.
Recording holes over 0.1 s: 10.77 (0.15), 18.32 (0.27, hides slab 1 falling in life 2), 25.99 (0.33), 33.68 (0.32). No trigger is lost in life 1.

**In one breath:** the floor of the spawn pit is a lift. His first step sets it off; it then runs a fixed course (down, right, right, right, right, up) at 74 px/s and stops 2 s under each of three pillars.
Under pillars 1 and 2 the bottom of the pillar drops on the lift 0.75 s after the stop; only its teeth reach a standing Nib, so he must stand where there are none (pillar 1: at either end; pillar 2: in the middle).
Pillar 3 has teeth everywhere and looks hopeless, but it does **not** drop: instead the middle third of the lift opens for 0.9 s. He must stand on an outer third. Then the lift carries him up and closes the gap to the door. The door is real and nothing guards it.

### Geometry (screen px; cell = 48)

| Element | x | y | Notes |
|---|---|---|---|
| Spawn pit | 200–344 | open at the top, floor 192 | left wall 160–200 down to 240; right wall = pillar 1 |
| Spawn | centre 272 | feet 192 | = lift centre |
| **Lift** at rest | **200–344** (3 cells) | **192–240** | flush with wall and pillar 1, cannot be told from terrain |
| Pillar 1 | 344–488 | 0–240, teeth 240–254 | teeth **only on the middle cell** (392–440; drawn 394–437) |
| Pillar 2 | 632–776 | same | teeth on the **left and right cells** (632–680, 728–776); middle 680–728 bare |
| Pillar 3 | 920–1064 | same | teeth on **all** three cells |
| Door ledge | 1208–1440 | 192–240 | niche above it x 1208–1351, ceiling y 97 |
| **Door** (real) | 1257–1303, centre 1280 | 143–192 | |
| Shafts between the pillars | 488–632, 776–920, 1064–1208 | open at the top | nothing below the lift: open to the bottom of the picture |

```
 wall|  N   |### P1 ###|      |### P2 ###|      |### P3 ###|      |#########
     |      |##########|      |##########|      |##########|      | niche [D]|
y192 |=LIFT=|##########|      |##########|      |##########| (end)|##########
y240  200 344    vvv    488 632 vvv    vvv 776 920 vvvvvvvvv 1064  1208
                 stop 1            stop 2           stop 3    stop 4 -> up
y336        [ lift top; bottom 384 ] ------------------------------>
```

Lift course (left edge, top): (200,192) ↓ (200,336) → **344** stop → **632** stop → **920** stop → 1064 ↑ (1064,192), where it stays.
No pause at the two corners (down→right, right→up).

### Rules

| R-ID | Rule | Trigger | Behaviour | Evidence |
|---|---|---|---|---|
| **R36-4-1** | **The lift starts with his first step** | first Right input / first movement (Nib x ≈ 287 in both lives) | goes down at once (≤ 0.05 s after the button lights) | L1: Right seen 7.03 (x 281), start 7.06. L2: Right seen 13.73 (x 281), start 13.76. Not time: he had stood ≈ 0.7 s and ≈ 0.45 s |
| **R36-4-2** | **After that it is a clock** | — | **74 px/s** on every leg, both directions (fits 73.4–73.9); needs neither him nor his place: in life 1 it left stop 1 on time, 1.1 s after his death | all legs |
| **R36-4-3** | **It stops 2.0 s under each pillar** | lift exactly under the pillar | halts of 1.98 (L1), 2.01 / 1.98 / 1.99 (L2) | 10.96→12.94; 17.63→19.65; 23.54→25.53; 29.44→31.43 |
| **R36-4-4** | **Pillars 1 and 2 drop their lowest cell** | **0.75 s after the stop** (0.75 L1, 0.73 pillar 2) | the bottom 144 × 48 slab with its teeth goes 48 px down at **300 px/s** (0.16 s): body 240–288, teeth to 302; is back up from **1.50 s** after the stop, again 300 px/s | P1: 11.71 down, 12.47 up; L2 seen down 18.59, up 19.15. P2: 24.27 down, 25.03 up |
| **R36-4-5** | **Only the teeth kill** a standing Nib | Nib under a tooth | head top 297, slab body ends at 288 (9 px of air), teeth at 302 | death 11.86–11.89 at x 435 (last tooth ends 437); alive at 484 under slab 1 and at 701 under slab 2 |
| **R36-4-6** | **Pillar 3 is a bluff** | — | full row of teeth, never moves | whole of stop 3, 29.44–31.43 |
| **R36-4-7** | **The lift opens under pillar 3** | 0.75 s after the stop | middle cell 968–1016 goes: left edge stands still, right edge runs 968 → 1016 at **300 px/s** (0.16 s); closes the same way backwards from 1.50 s. Fully open ≈ 0.59 s, some gap ≈ 0.91 s | 30.19 open, 30.94 shuts, 31.10 whole |
| **R36-4-8** | **The lift becomes the bridge** | end of the clock | rises 144 px to y 192, flush between pillar 3 and the ledge, stays | 33.38–35.36, still there 39.8 |
| **R36-4-9** | **The door is real** | Nib in it | clears; no trap in the niche during the 4.5 s he spent there, walking, turning back and jumping | 39.85 |
| **R36-4-10** | **Everything resets** | death | respawn at 272, seen 1.4 s after the death (13.30), lift back | L1→L2 |

Clock from the start of the lift (T = 0; L2 T0 = 13.76): corner 1.95 · stop 1 3.9 · slab 4.65–5.55 · off 5.9 · stop 2 9.8 · slab 10.5–11.4 · off 11.75 · stop 3 15.7 · gap 16.4–17.35 · off 17.65 · corner 19.6 · top 21.6.
Life 1 agrees: stop 3.90, slab 4.65, off 5.89.

Safe strips at the stops (Nib x, centre; his box is ≈ 14 wide): stop 1 left of ≈ 387 or right of ≈ 445 (proved: 484); stop 2 ≈ 687–721 (proved: 701); stop 3 left or right cell (proved: 1007, at the very edge).

**Nib in this stage:** usual walk and jump; the lift carries him without slip. No jump was ever made on the moving lift.

### Attempts

| # | Start | End | Killed by | How |
|---|---|---|---|---|
| 1 | input 7.03 | death 11.86–11.89 | teeth of pillar 1 | one step right, one back left, stands still at x 435 = under the last tooth |
| **2** | input 13.73 | **cleared 39.85** | — | below |

### Winning route (life 2)

| Time | Input | Nib x | What happens |
|---|---|---|---|
| 13.73–13.77 | Right (tap) | 275 → 301 | lift starts 13.76 |
| 14.80–14.90 | Right | 301 → 341 | to the **right end** of the lift |
| 17.63–19.65 | nothing | 484 | stop 1; slab 1 beside him, teeth 47 px to his left |
| 21.32–21.38, 21.82–21.89 | Left, Left | ends on the lift's **middle** (lift centre − 3) | two small steps on the way |
| 23.54–25.53 | nothing | 701 | stop 2; slab 2 over him, its bare middle 9 px above his head |
| 28.14–28.20 | Left | 892 → 867 | first to the left part, |
| 28.60–28.73 | Right | 890 → 967 | then back to the right part |
| 29.44–31.10 | nothing | 1001 → 1007 | stop 3; the gap opens to his very feet: he hangs on the edge of the right third |
| 31.21–31.24 | Right | 1007 → 1044 | a step away from the edge, after it had shut |
| 33.4–35.36 | nothing | 1187 | lifted to the ledge |
| 37.3–38.0 | Left | 1187 → 1075 | walks back over the bridge (not needed) |
| 38.37–39.81 | Right, two jumps | 1075 → 1255 | jumps into the door, which stands on open floor |

### UNKNOWN

1. **What exactly starts the lift:** first Right press, any input/movement, or a line at Nib x ≈ 281–288. Both lives began with a step right from the same spot, so the video cannot separate them. Standing time is excluded.
2. At stop 3 he moved ≈ 4–6 px right (1001 → 1007) in the same sample in which the gap began (30.21), with no button lit. Then he stood with his box 1000–1014 beside the edge at 1016 without falling. Either his body is wider than the picture, or the edge pushed/held him. Read as "just on the edge", not as a rule.
3. Whether the slab **body** kills (a jump under it), or whether it can be stood on; not tried. Likewise pillar 3's teeth: never touched, taken as deadly.
4. What happens if he leaves the lift or falls through the gap: not tried (open bottom, presumably death).
5. Whether the left end at stop 1 and the left third at stop 3 are really safe: from the geometry yes, not tried.

## S5 (one plank is the whole way: it slides UNDER Nib without carrying him, he walks to stay on it; two wall buttons lift it twice and make it shorter each time) — cleared by the owner (recording `b08_l36_c03`, slice `l36s5`)

Owner's play, recorded passively. Times are seconds of c03. Positions are screen px (capture px / 0.35; ± 3 px, fitted edges ± 1); **play px = screen px − 160** (given in the geometry table). Samples ≈ 33 ms apart. "Nib x" = centre of his black box, y = his feet.
Room visible from **≈ 43.1**, first input **46.86**. **6 lives, 5 deaths, 1 clear**: through the door at **138.85**. Clearing life 112.64 → 138.85 = **26.2 s**. **Skip was not used** (see the end). No pause. Recording holes over 0.1 s in play: 43.77 (0.28), 51.41 (0.32), 59.13 (0.17), 66.71 (0.32), 101.05 (0.27), 118.93 (0.32), 126.70 (0.12); none covers a trigger.

**In one breath:** the floor is all spikes, the door is high up in the right wall. Nib stands on a plank of 5 tiles. As soon as he steps right it runs right at 120 px/s, half his own speed, and it does **not** take him along: standing still he stays where he is in the room and the plank slides away under him. One spiked pillar comes up in its path; its teeth stick out of the plank and he jumps it. The plank stops at the right wall until he touches the button there. The button makes the plank 4 tiles and sends all three pillars up; the plank lifts him over them and runs back left through three rows of teeth. At the left wall a second button makes it 3 tiles and lifts it slowly to the height of the door. It runs right, stops in the middle, becomes 2 tiles, runs on, becomes 1 tile while running, and stops at the foot of the door.

### Geometry (px)

| Element | screen x | play x | y | Notes |
|---|---|---|---|---|
| Room | 344–1256 | 184–1096 | ceiling 96, floor spikes tips 560, foot 576 | closed; 19 tiles wide, spikes over the whole floor, they kill |
| Spawn | centre 464–467 | 304–307 | feet 480 | on the plank |
| Plank, start | **344–584** | 184–424 | top **480**, 48 thick (480–528) | 240 = 5 tiles, touches the left wall |
| Pillar left **P1** | **584–632** | 424–472 | see laws | 48 wide, 3 teeth, 16 high |
| Pillar middle **P2** | **776–824** | 616–664 | | same |
| Pillar right **P3** | **968–1016** | 808–856 | | same; the three lie 192 apart, P2 in the exact middle of the room |
| Button **R** in the right wall | 1237–1256 | 1077–1096 | 442–468 | ≈ 26 tall, 19 out; pressed 7 out. There from the start |
| Button **L** in the left wall | 344–363 | 184–203 | 300–324 | ≈ 24 tall, 19 out; pressed 7 out. **Hidden at first** |
| Door | 1262–1297 light part, recess 1256–1304 | 1096–1144 | 96–144 | in a recess of the right wall directly under the ceiling; its sill is at y 144 |
| Plank stops | right wall 1016–1256 (5 tiles) → 1040–1232 (4) · left wall 344–536 (4) → 368–512 (3) · middle 728–872 (3) → 752–848 (2) · end 1208–1256 (1) | −160 | tops 480, **336**, **144** | |

```
y  96 ______________________________________________________________________
      |                                                                      [D]
y 144 | level 3:  [===3===] ---->  [===3=>2==] ---->  shrinks to 1  ---> [1]|====
      |            ^ 64 px/s        stop 1.5 s                              |
y 300 L                                                                     |
y 336 | level 2: [==4==] <---- P1^^^ <------- P2^^^ <------- P3^^^ <--- [==4==]
      |                       |   |          |   |          |   |        ^ 224 px/s
y 455 |                       |   |          |   |          |   |           R
y 480 | [=====5=====] ------------------->   P2^^^  ---------------->[=====5=====]
y 560 |^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^|
x    344       584 632        776 824        968 1016               1256
```

**Nib in this stage:** the usual: walks ≈ 242–246 px/s, jump 57 px, ≈ 0.47 s in the air, 113–123 px far while walking. Standing on the plank adds **no** sideways speed; he is only taken up with it.

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R36-5-1** | **The plank starts** | **Nib's place: x ≥ ≈ 468**, i.e. 1–4 px to the right of the spawn, on the floor or in the air (last sample before / first after: 464→469, 466→470, 467→473, 467→469, 464→473, 464→473) | runs right at **120 px/s** (119.5–119.8) at once. Not time (3.5 s idle in life 1: nothing), not a jump on the spot (lives 1, 3: starts only with Right), not the first input: in **life 2** he pressed Jump and Left at once and stood at 436 for 0.35 s, nothing; it started 57.49 when he came back over 466–470 | 46.898, 57.490, 68.619, 79.361, 108.617, 112.728 |
| **R36-5-2** | **The plank does not carry him sideways** | always, on all three levels | standing still his x stays constant to the pixel while the plank slides away: 896 for 1.0 s, 996 for 1.0 s, 616 for 0.9 s, 1129 for 1.2 s. He loses 120 px/s against it. Up it takes him along exactly | every life |
| **R36-5-3** | **P2 comes up in front of the plank** | **1.00–1.02 s after the start** = the plank has gone 120 px (its edges at 464 / 704). Not his place: he was at 499, 530, 564, 616, 607, 559 | tips 560 → **464** in 0.20 s (≈ 480 px/s): the body ends level with the plank's top, the 16 px teeth stand above it. The plank runs **through** it (front edge there 0.6 s later). Teeth kill, also from the side | 6 of 6 |
| **R36-5-4** | **Stop at the right wall** | plank at 1016–1256, 5.60 s after the start | stands there and **waits for the button**, no limit seen (2.1 s in life 4) | 52.51, 63.10, 74.21, 84.98, 118.32 |
| **R36-5-5** | **Button R** | Nib touches it (x ≥ ≈ 1224–1230 going right with feet at 480; or in a fall as soon as his feet reach ≈ 431–437). Too high in a jump: nothing yet (life 4: at 1229 with feet 429, 86.15; at 1236–1241 with feet 417–426, 86.91–87.01, then it goes in at 87.05 with feet 431) | goes in at once and stays in. **Clock from the touch: +0.25** P1 and P3 go up, tips 560 → **320** at 600 px/s (0.40 s), P2 464 → **320** at ≈ 450 px/s (0.32 s); **+0.25** the plank also shrinks, both ends towards its middle, 48 px/s each, 240 → **192** in 0.50 s; **+0.75** it rises 480 → **336** at ≈ 224 px/s, there at **+1.38**; **+1.98** it runs left at 120 px/s | touch 53.213, 63.371, 74.148, 87.047, 118.525. Delays: pillars 0.23–0.25, rise 0.73–0.75, top 1.38–1.40, left 1.97–2.00 (5 of 5) |
| R36-5-5b | … the button also works before the plank is at the wall | life 3: touch 74.148, plank still at 1009, it arrives 74.21 | the plank goes on to the wall; same clock | 1 life |
| R36-5-5c | … the clock does not need him | life 1: dead from 54.24 on | plank rises, waits and leaves with the same times (+1.97) | 1 life |
| **R36-5-6** | **Three rows of teeth on the way back** | always there after R36-5-5 | tips 320, 16 px above the plank's top 336; the plank slides through P3, P2, P1. Between two pillars there are 144 px to stand on | — |
| **R36-5-7** | **Button L comes out** | **4.13–4.14 s after the plank has left the right side** = plank at 544–736 (its middle at 640). Nib was at 699 and 667 | 0 → 19 px out of the wall in ≈ 0.07 s (≈ 300 px/s) | 93.16, 124.66 (2 of 2) |
| **R36-5-8** | **Stop at the left wall** | plank at 344–536, 5.80 s after leaving | waits for button L (0.3 s seen in both lives) | 94.835, 126.328 |
| **R36-5-9** | **Button L** | Nib touches it (x ≤ ≈ 376) on the plank or in a jump | in at once, stays in. **+0.25** the plank shrinks 192 → **144** in 0.5 s, both ends; **+0.75** it rises 336 → **144** at **64 px/s**, **3.0 s** long, there at **+3.75**; then it leaves to the right **at once** at 120 px/s. No new pillar, the old ones stay | touch 95.134, 126.661 (2 of 2) |
| **R36-5-10** | **Stop in the middle** | plank at 728–872 (middle 800), 3.0 s after leaving | stands **1.5 s**: 0.5 s nothing, 0.5 s shrinking 144 → **96** (752–848, both ends 48 px/s), 0.5 s nothing; then on to the right at 120 px/s | stops 101.884, 133.395; goes on +1.47…1.49 |
| **R36-5-11** | **It shrinks while running** | 1.5 s after it goes on (rear end at ≈ 936, front ≈ 1032) | for 1.0 s the rear end runs 144 px/s, the front end 96: 96 → **48** px; then 120 again | 104.92–105.9, 136.42–137.42; life 4 with him dead: the same |
| **R36-5-12** | **End** | plank at 1208–1256, 3.6 s after it goes on (5.1 s after the stop in the middle) | stands at the foot of the door, top = sill (144); he walks in. Stays there (1 s seen with him dead, life 4) | 106.96, 138.50 |
| **R36-5-13** | **The door is real** | Nib in the recess, x ≥ ≈ 1256 | grey shadow, teeth, the door sinks | 138.85 |
| **R36-5-14** | Everything resets | death | respawn 1.3–3.6 s later: plank 5 tiles at the left, pillars down, both buttons back | all lives |

Shortest clock with both buttons touched on arrival: 5.6 + 2.0 + 5.8 + 3.75 + 3.0 + 1.5 + 3.6 = **25.2 s** from the start to the foot of the door (life 6: 25.8 s, R touched 0.2 s and L 0.33 s after the arrival).

### Attempts

| # | Spawn | Death | Killed by | How |
|---|---|---|---|---|
| 1 | 43.2 | 54.24 | **the shrinking plank** → floor spikes | touches R and stays at 1241, hard at the wall. The right end draws in from 1256 to 1232: he falls behind it |
| 2 | 56.8 | 67.13 | **P3's teeth** | stands still at 1084 until the plank's right end has slid to him, has to jump from there, x 1086 at 66.70 (then 0.32 s recording hole): one jump is ≈ 120 px, he comes down at ≈ 988 on the teeth. The jumps that cleared P3 left from 1053 (life 4) and 1059 (life 6) |
| 3 | 68.5 | 77.24 | **P3's teeth, from the side** | walks left without jumping, last alive at 1021, jump pressed in the frame he touches (1016) |
| 4 | 78.9 | 104.58 | **the plank slid away** → floor spikes | stands still at 793 after the stop in the middle; the 96 px plank goes on and its rear end passes him at 103.79; Right comes 0.07 s too late |
| 5 | 108.2 | 111.34 | **P2's teeth, from the side** | walks right, jump in the frame he touches (774, teeth from 776) |
| **6** | 112.64 | **cleared 138.85** | — | |

Totals: teeth of the pillars 3 (P2 1, P3 2), off the plank 2.

### Winning route (life 6)

| Time | Input | Nib x | Plank | What happens |
|---|---|---|---|---|
| 112.74 | Right, short taps | 464 → 516 → 559 → 639 | starts 112.73 | keeps to the plank with taps; **P2 up 113.75** |
| 115.18–115.4 | Right + Jump | 747 → lands ≈ 850 | 640–880 | over P2 |
| 116.05–118.1 | taps Right | 904 → 999 → 1090 → 1140 | 743 → 1000 | |
| 118.19 | Right + Jump | 1164 → 1224 | stops 118.32 | comes down on **button R 118.525** |
| 118.66 | Left 0.1 s | 1219 → **1184** | shrinks 118.78, pillars up | away from the wall: this is what life 1 did not do |
| 119.31, 120.18 | Left taps | 1144, then **1104** | up 119.26–119.90, leaves 120.51 | stands and lets the plank come through |
| 121.25, 121.82 | Left | 1073, 1061 → 1059 | | |
| 121.85–122.4 | Left + Jump | 1059 → lands ≈ 930, stops 904 | 880–1072 | over P3 |
| 122.99 | Left tap | 867 | | |
| 123.52–124.1 | Left + Jump | 859 → lands ≈ 737, stops 704 | 680–872 | over P2 |
| 124.39 | Left tap | 667 | button L out 124.66 | |
| 124.99–125.6 | Jump + Left | 667 → lands ≈ 555, walks on, stops 484 | 504–696 | over P1 |
| 126.23–126.63 | Left + Jump | 481 → 373 | stops 126.33 | jump into **button L 126.661** |
| 126.98, 127.82 | Right taps | 421, **456** | shrinks 126.91, up 127.38–130.39 | stands near the middle of the 3 tiles |
| 131.03–133.8 | taps Right | 456 → 573 → 651 → 741 → 787 → **830** | leaves 130.39, **stops 133.40** | |
| 134.30 | Left tap | 799 | 134.40 it is 2 tiles | back to the middle of it |
| 135.30–138.2 | taps Right (8) | 799 → 911 → 990 → 1064 → 1141 → 1210 | goes on 134.89, shrinks 136.42–137.42, stops 138.50 | a tap about every 0.3 s |
| 138.64, 138.875 | Right | 1210 → 1253 → in | 1208–1256 | into the door |

After it: door full of his shadow 138.87–139.4, gone 139.55; the empty room until 140.3; advertisement from 140.4. "Skip >>" was on offer from ≈ 109 on and still stood there unchanged after the door had closed (frames 138.6–140.3); the last inputs are Right taps into the door and the door closes **0.9 s before** the advertisement: **not skipped**.

### Check by prediction

Life 6 from the laws: start 112.728 + 5.60 = 118.33 (measured 118.324); touch 118.525 + 1.98 = 120.51 (120.514); + 4.13 = 124.64 (124.658); + 5.80 = 126.31 (126.328); touch 126.661 + 3.75 = 130.41 (130.386–130.392); + 3.0 = 133.39 (133.395); + 1.5 = 134.89 (134.889); + 3.6 = 138.49 (138.50). All within one sample.

### UNKNOWN / not settled

1. R36-5-3, 5-7 and 5-11: **time or the plank's own place** as the trigger cannot be told apart, because the plank always runs at the same speed. Nib's place is ruled out. For building it is the same.
2. R36-5-8: how long the plank waits at the left wall without a touch (only 0.3 s seen). By R36-5-4 it is most likely without limit.
3. Whether the plank waits in the middle for any reason but its clock: Nib was at 793 and 787 when it stopped, both times on it. The 1.5 s are equal in both lives, so a clock is most likely.
4. R36-5-1: exact line 467–470 (one sample of his walk is 8 px). "Any step to the right of the spawn" and "x ≥ 468" cannot be told apart; going left does not count (life 2).
5. Whether he can be pushed or crushed by the plank from the side or from below: never happened.
6. The plank's upward speed on the first lift: 222–224 px/s fitted; the time 0.63–0.65 s is the safer number.

