# Reference L38 — measured notes (Batch 09, owner's play, passive recording)

Status: **measured, cleared**. Recorded 2026-12-24, the owner played, Claude recorded passively; five agents measured one part each. **Level 38 is ONE long scrolling stage** (4512 wide), not five:
the five squares at the top never change. 45 lives, 44 deaths, 1 clear (35.6 s, no Skip); every death starts it again from the beginning, the reference has no flags.
Captures: `~/qaplay-runs/batch09/b09_l37_c02` (from 121.8 s), `b09_l38_c01` … `c04`, on the home Mac only (not in git).
Units: level px = (capture x − 56) / 0.35 + camera; edges ± 2, Nib ± 3; about 33 ms between samples. "Nib x" = centre, "feet" = lower edge.

**The level's idea: everything of Levels 33–37 behind each other.** Harmless teeth and deadly bare tiles, forbidden buttons, walls that push, floors that are only a picture, a false door.

## Map of the stage

| Part | level x | What is there | Ours (038·1) |
|---|---|---|---|
| P1 | 0–960 | spikes close in from both sides, 45° ramp, a ball through the ceiling | part A |
| P2 | 940–1560 | the pit with the ring of saws, spikes on stairs | part B |
| P3 | 1500–2160 | block as a lift under a toothed ceiling | part C |
| P4 | 2100–2920 | upper corridor, spiked block that pushes, forbidden Right, middle corridor, forbidden Jump, hollow tile | part D |
| P5 | 2200–3190 | lower corridor, pushing wall, half saw, ladder of thin planks | part D |
| P6 | 3160–4494 | false door, tunnel, last room, real door | part E |

## The whole run (life c03 104.12 → 139.74 = **35.6 s**, the only clear; no Skip)

| Time (c03) | Input | Nib x / feet | What happens |
|---|---|---|---|
| 104.02 | Right | 111 / 431 | starts at once, Right almost without a break to 106.8 |
| 104.92, 105.55 | Jump + Right | 307, 461 | over the two groups of teeth on the first floor; then up the slope |
| 106.79–107.56 | **none** | 684 / 260 | stops **on the slope**; the ball drops out of the ceiling gap and passes **over** him, rolls away down behind him |
| 107.56–109.20 | Right | → 993 / 109 | up over the top of the slope and off its end |
| 109.30–109.75 | **Left** | 993 → 900 | falls and steers back **left**, down between the turning saws, close to the wall |
| 109.98–111.55 | Right | 884 → 1259 / 577 | on the bottom; walks right **through the row of teeth** unharmed |
| 111.35, 111.96, 112.6, 113.16 | Jump + Right | 1213, 1267, 1374, 1475 | up the stairs, standing only on the toothed tiles (the bare ones kill, P3) |
| 113.89, 114.63 | Jump + Right | 1553 → 1650; 1657 → 1765 | on to the last tile; over the first pit onto the block |
| 115.67–116.42 | Right | 1770 → 1954 | past the middle: the slab lifts |
| 116.55–117.42 | **Left** | 1950 → 1746 | rides it to its toothless left end |
| 117.42–118.56 | none | 1733 / 143 | stands there while the ceiling's teeth are out |
| 118.56–122.05 | Right | 1736 → 2589 / 143 | along the upper floor, over the bump at 2546–2571; from here a new press of Right kills (one already held is spared for a moment), he lets go |
| 122.05–123.42 | **none** | 2597 | waits; the toothed block comes from the left |
| 123.42–124.0 | none | 2599 → 2881 | it pushes him at 450 px/s off the end of the floor into the shaft; its teeth do not hurt |
| 124.36–127.13 | Left | 2881 → 2214 / 334 | lands in the upper corridor, walks left all the way, through the picture floor |
| 127.13–128.69 | **none** | 2213 → 2608 / 529 | falls past the switch, the wall pushes him right |
| 128.69–128.83 | Jump | 2608 → 2733 | over the half saw |
| to 130.23 | none | → 3076 | pushed to the ladder, the wall shuts behind him |
| 130.23–131.97 | Jump × 9 taps | 3079 / 529 → 289 | up the five planks (four taps too early or wasted) |
| 132.24–132.41 | Right, short | → 3130 / 289 | onto the pillar, stands 0.5 s |
| 132.94–133.61 | Right, then Jump + Right held | 3147 → 3294 | **over the false door**; the tunnel opens below him |
| 133.61–137.15 | Right | 3303 → 4161 / 431 | through the tunnel; **lets go at its mouth** |
| 137.15–137.85 | none | 4161 | teeth 137.21, hole 137.64 |
| 137.85–137.92 | Right, tap | 4161 → 4196 | one step up to the hole (edge 4214) |
| 137.92–139.27 | **none** | 4196 | waits; teeth in at 138.60, waits 0.7 s more |
| 139.27–139.74 | Jump + Right | 4198 → 4310 | over the hole **into the second door** |

After it: the door closes 139.8–140.3, empty room, advertisement from ≈ 141–145, the map from ≈ 182. The five squares at the top never changed in this level.
Of the 35.6 s about 10 s are waiting with no button held; five times the right answer is **to do nothing** (slope, slab, toothed block, pushing wall, last room), twice it is to go **left**.

## P1 (x 0–960: spikes close in from both sides, a 45° ramp up, one ball comes down through the hole in the ceiling) — Level 38 is one long scrolling stage, cleared by the owner

Recordings `b09_l37_c02` (from 121.8), `b09_l38_c01`, `_c02`, `_c03`; "c37 / c01 / c02 / c03" = chunk, then seconds of that chunk.
**45 lives, 44 deaths, 1 clear** (c03 104.12 → 139.75, through the second door at level x ≈ 4336). 12 of the 44 deaths happen in this part. After the clear he opened the level again (2 more lives, one of them dies here).
Coordinates: **level x** = (capture x − 56) / 0.35 + camera, y = capture y / 0.35; at camera 0 that is play px. Edges ± 2, Nib ± 3. "Nib x" = centre of his box, "feet" = its lower edge. About 33 ms between samples.
Holes > 0.15 s inside this part: 123.55–123.69 (life 1); the laws do not rest on it.

**In one breath:** he stands between two rows of three teeth. The moment he walks right, the row in front of him comes slowly towards him; one second later the row behind him shoots after him, more than twice as fast as he runs. He has to jump over the first and be on the ramp before the second. On the ramp a ball as high as two and a half Nibs drops through the hole in the ceiling, hits the ramp near its top and flies left, close over the ramp. Whoever runs on meets it; whoever stands still in the lower half of the ramp has it pass over his head. The top is quiet.

### Geometry (level px)

| Element | x | y | Notes |
|---|---|---|---|
| Floor | 0–520 | 431 | flat. **No wall on the left:** the picture ends at 0 and he can go out there and dies |
| **Ramp** | 520 → 854 | 431 → 97 | straight, **45°** |
| Flat top | 854–951 | 97 | 97 wide, ends in the air |
| Under the top | (951, 97) → (951, 143) → (809, 286) → wall x 809 down | | 45° overhang; the pit (P2) begins right of it |
| Ceiling | 0–666 and 809 → ≈ 1670 | lower edge 49 | |
| **Hole in the ceiling** | **666–809** | | 143 wide, the ball comes through it |
| Spikes A (left) | 40–89 at rest | 417–431 | 3 teeth, about 46–49 wide, 14 high |
| Spikes B (right) | 426–471 at rest | 417–431 | the same |
| **Ball** | | | terrain colour, **radius 48**, plain disc |
| Spawn | centre 111 | feet 431 | standing |

```
y  49  ________________________   (ball)  __________________________
y  97                           \ hole /        ____top____
                                          /    /   854-951
                                        /    /   \_ overhang 45 deg
                                      /    /
y 431  AAA   N          BBB        /_____|  wall x 809, pit
       40-89 111       426-471   520
```

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R38-P1-1** | **Spikes B come towards him** | the **first step to the right** (0.03–0.07 s after Right). Not time: he stood 2.0 s (c03 193.96), 1.2 s (c37 131.57) and nothing moved. Not Left: 0.4 s of Left and a jump left (c37 129.4) moved nothing | left at **75 px/s**, left edge 426 → **328**, there they stop for good (after ≈ 1.3 s). They go on whether he runs, stands or turns back | every life that went right |
| **R38-P1-2** | **Spikes A shoot after him** | **1.03–1.07 s after the first step to the right** (B's left edge is then at ≈ 348). His place does not matter: x 203, 227, 317–334 or 369–376 at that moment | right at **578 px/s** (571–592) along the floor, straight through the spikes B, front at the ramp's foot (520) ≈ 1.79 s after the first step; then they go into the ramp and are gone | every life that went right; the times fit in all of them |
| **R38-P1-3** | **The ball falls through the hole** | **a line in his way, not the clock:** all lives give the same delay for any x between 180 and 520 (e.g. first seen 0.94 s after x 480, ± 0.02). Lives that dawdled 0.2 s at the start got it 0.2 s later, while spikes A kept their time | **once per life**. Path below. Falls as if let go from rest at centre y ≈ −140 the moment he passes **x ≈ 470** (reckoned back from its speed) | 35 lives, path the same within ± 5 px |
| **R38-P1-4** | Spikes and ball kill | touch, also from the side, from behind, from below | burst at once | 11 deaths |
| **R38-P1-5** | Out of the picture on the left kills | x ≈ 0 | burst at the edge | c37 129.86 (one life) |
| **R38-P1-6** | The top is safe | — | he stood there up to 12 s (c37 162–175), nothing happens | several lives |

**The ball's path** (t = 0 when its centre is at y 52, just out of the ceiling; ≈ 1.26 s after he passes x 470):

| t | centre | what |
|---|---|---|
| −0.24 | 755, −13 | coming in, 235 px/s down, a slight drift to the left |
| 0 | 755, 52 | 304 px/s down |
| **0.30** | **746, 137** | **hits the ramp**: (−35, 375) → **(−311, 95)** |
| 0.64 | 629, 186 | |
| 0.96 | 530, 254 | |
| 1.28 | 431, 344 | |
| **≈ 1.38** | **≈ 402, 383** | **hits the floor**: down 340 → up ≈ 245, x speed stays ≈ −310 |
| 1.76 | 282, 312 | |
| ≈ 2.4 | 82, 258 | top of the arc (one life only) |
| ≈ 2.7 | −18 | out of the picture on the left, never comes back |

Gravity **240 px/s²** (fits 237–241). It is not a perfect mirror as in Level 37: it keeps its speed along the surface and only ≈ 0.65–0.7 of the speed into it. To rebuild it, copy the two speeds after the hits.

### Nib

| | | Evidence |
|---|---|---|
| flat | 243–247 px/s | c03 104.1–104.8 |
| up the 45° ramp, walking | **157 px/s along x** (157–159) | 4 runs |
| jumping up the ramp with Right held | almost as fast as on the flat along x | all lives |
| standing on the ramp | does not slide | 0.5–5 s |
| box | about 40 high standing | |

### Windows

- **Over spikes B:** he meets them at 340–400, 0.8–0.95 s after the start. All who got over jumped at **x 299–353**. Too early: jump at 274 (c01 10.2), he comes down on them at 373.
- **Before spikes A:** he must be on the ramp, x ≥ ≈ 530, about 1.8 s after the first step. One jump over B and running on is enough: c02 202.10 had only that one, stood at x 531–533 and they went into the ramp right below him. Most lives jumped a second time (x 426–533) and had them pass below in the air.
- **Under the ball:** standing still anywhere from **x 513 to 684** is safe. The gap over his head is ≈ 11 px at 684 (clearing life), ≈ 25–30 at 656, ≈ 45 at 616. From 531 down to 513 it is large, too.
- **Running on is death:** without a stop he is at x 724 when the ball comes down there (5 of 5). **Going up while it passes is death as well:** two lives left x 656 and met its lower side at 684.
- After it has gone by, the way to the top is free, ≈ 1.0–1.5 s.

### Deaths in this part

| Life | Burst | Killed by | How |
|---|---|---|---|
| c37 122.31 | 123.80 at x 179 | spikes A | right to 279, turns back, runs into them |
| c37 125.13, 127.27 | 125.2, 127.5 at x 94 | spikes A at rest | walks left into them |
| c37 129.01 | 129.86 at x ≈ 5 | left edge | jumps over A to the left, out of the picture |
| c37 131.57 | 134.07 at x 233 | spikes A | stops at 233, hit from behind |
| c01 9.56 | 10.63 at x 373 | spikes B | jumped too early |
| c01 44.76, 83.19, 216.93; c02 7.54; (after the clear) c03 193.96 | at x 724 | ball | ran up without a stop |
| c37 208.81, c02 197.13 | at x 684 | ball, lower side | stood at 656, walked on up while it was above him |

### Clearing life (c03, from 104.12)

| Time | Input | Nib x | What happens |
|---|---|---|---|
| 104.12–106.7 | Right all the time | 111 → 684 | spikes B start at 104.19 |
| 104.92 | + Jump | 307 → 430 | over B; spikes A start at 105.19 |
| 105.55 | + Jump | 461 → 545 | A pass below him, at the ramp at ≈ 105.95 |
| 106.0–106.75 | Right | 559 → 684 | up the ramp in hops; ball first seen 106.53 |
| **106.79–107.55** | **none** | **684** | **stands**; the ball hits the ramp at 107.10 and passes over his head at ≈ 107.31 |
| 107.59–109.1 | Right | 684 → 851 (108.60) → 951 | up and over the top, off its end (part P2) |

### Observation versus inference

- **Solid:** geometry, spike speeds and times, ball path up to the floor, that the ball hangs on a place and spikes A on a time, windows.
- **One life only:** the left edge; the ball after t ≈ 2.1.
- **Inference:** ball released from rest at x ≈ 470, y ≈ −140; design values 75, 578 (perhaps 576 or 580), 240.

**UNKNOWN**
- Whether spikes B start with the button Right, with the first movement to the right, or on a line at x ≈ 115–120: all three fall together.
- Whether spikes A have a timer of their own (≈ 1 s) or start when B reach ≈ 350: B always run the same way, so both fit.
- The exact line of the ball: somewhere in 180–531; 470 only if it is let go from rest and without a delay.
- Whether the ball also comes when he turns back after the line (nobody did).

## P2 (level x 940 to 1560: the pit. Everything that looks deadly is harmless, everything that looks safe kills: the six turning saws and all spikes do nothing; the two gaps in the ring, the bare tiles behind the spikes and the wall switch are the traps)

Owner's play, recorded passively. c37 = `b09_l37_c02`, c01 / c02 / c03 = `b09_l38_c01 / c02 / c03`; times are seconds of the chunk. **All positions in level px**, x = (capture x - 56) / 0.35 + cam, y = capture y / 0.35
(terrain ± 1-2, Nib ± 3). "Nib x" = centre of his box (about 26 wide, 40 high), y = feet. Samples 33 ms.
**33 drops into the pit**: 7 died in the ring on the way down, 26 reached the floor. The life that clears the level: c03 **104.12 → 139.75**; it is in this part from 108.9 to 114.7.
Recording holes in this part: c37 188.51-188.69, 206.07-206.20, 222.66-222.78, 238.92-239.28; c01 95.86-96.09, 113.26-113.40; none hides a death.

**In one breath:** a 45° slope ends on a small flat top high above a pit. In the pit six saws turn slowly on a circle, with two gaps opposite each other; the pit floor ends in a row of spikes, then come stairs, each step half spikes, half bare. He waits for a gap and jumps through it: dead, nothing to be seen.
**The visible saws do nothing, he can fall straight through them; the gaps are what kills.** Same on the ground: the spikes are safe to stand on, the clean tile right behind each one kills.
The bump on the left wall looks like the switch to press: it opens the floor under him. So: jump off, steer left through the saws, land, run right over the spikes, hop from spikes to spikes.

### Geometry (level px, 48 px grid)

| Element | x | y | Notes |
|---|---|---|---|
| Flat top (end of P1's slope) | 851-951 | 97 | overhang: its right face goes down to y 145, then 45° back down-left to (808, 289) |
| Left wall of the pit | face 808 | 289-577 | |
| Ceiling | to about 1674 | 0-48 | flat, nothing happens on it here |
| Pit floor, bare | 808-1096 | 577 | 6 tiles; the left three (808-952) open, see R38-P2-5 |
| Pit floor, spikes | 1096-1240 | 577, tips 560 | 3 tiles, about 10 teeth, **harmless** |
| Step 1 | 1240-1336 | 529 | spikes 1240-1288 (3 teeth, 14 high), bare **1288-1336 kills** |
| Step 2 | 1336-1432 | 480 | spikes 1336-1384, bare **1384-1432 kills** |
| Top | 1432-1674 | 431 | spikes 1432-1480, bare **1480-1528 kills**, spikes 1528-1576, bare **1576-1624 kills**, bare 1624-1674 **safe** |
| Shaft (P3) | 1674-1722 | open below | then the next floor at the same height 431 |
| Wall switch | 808-826 | 540-563 | nub 18 out of the wall, 24 high, its foot 14 above the floor |
| Ring | centre **(1024, 360)** | | saw centres on **radius 144**; saws 48 across (radius 24) |

```
y  97  ______
            |            o   o                      ring centre (1024,360), r 144, turns ANTICLOCKWISE 30 deg/s
          /         o           o                   6 saws drawn (o), 45 deg apart in two arcs of three
        /             (x)                           2 gaps, 90 deg wide, opposite: (x) = hidden killer
       |            o           o
       |                o   o            _^K^K..|   |      y 431   ^ spikes = safe, K bare = kills, . bare = safe
       |                  (x)        ^K_|       |   |      y 480
       *nub                      ^K_|           |   |      y 529
       |_________^^^^^^^^^^^^^^^|                          y 577
      808  952  1096          1240  1336  1432  1674 1722
```

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R38-P2-1** | **The ring turns** | his **first step right** in the life (at x 111, far to the left); not Jump, not Left, not the clock | from rest at once with **30.0 deg/s, anticlockwise**, constant until the reset. One turn 12 s; it looks the same every 6 s | speed 29.9-30.1 in every clean fit, error < 1.5 deg. Start minus first step 0.02-0.05 s: c37 135.71, 156.36; c01 12.20, 208.09; c02 132.45; c03 65.29, 104.19, 196.03. Jump on the spot c01 207.45: still. Left c37 129.4-129.9: still. Standing 4.4 s c03 224.8-229.2: still |
| **R38-P2-2** | **Same phase in every life** | reset | at rest the saws stand at **0, 45, 135, 180, 225, 315 deg** (0 = right, counted anticlockwise), the gaps are at the **top (90) and bottom (270)**. After t s of the life's clock add 30 t | all lives |
| **R38-P2-3** | **The six visible saws are harmless** | - | he falls and walks through them, no push, no slowing | about 20 drops with his box over a saw, for up to 8 samples in a row, e.g. c01 94.22-94.42, 109.09, 143.11; c02 48.0, 76.6; c03 109.6-109.75. Nobody ever died at one |
| **R38-P2-4** | **The two gaps kill** | touch | an invisible killer in the middle of each gap, turning with the ring. Best fit: a disc round a point at **radius about 120 (116-124)** from the ring's centre, at 90 + 30 t and 270 + 30 t deg, **radius about 35** (the fit is best with the points 4 deg ahead, which is within the error); i.e. it covers the gap from r about 85 to 155. Bursts at once | all 8 ring deaths touch it on the next sample (gap 33 px or less from its middle), no living sample ever came nearer than 41. Deaths: c37 154.09, 175.49, 182.70, 194.36, 205.84; c01 8.19, 215.25; c02 216.87 |
| **R38-P2-5** | **The wall switch is a trap** | he enters the last tile before the wall, low down: x about 870 on the floor, x 844 with feet 526 in the air. Fits "his box enters x 808-856, y 528-576". **No contact with the nub needed** (30 px away on the floor) | the nub goes into the wall and in the same moment the floor 808-952 opens **from its right end to the left at 600 px/s**, open after 0.24 s; stays open. He falls out of the picture. The wall of the hole at 952 holds him: running right does not save him | c37 224.11 → dead 224.5; c02 208.89 → dead 209.24. In all other lives he stayed at x ≥ 876 and nothing moved |
| **R38-P2-6** | **All spikes are harmless** | - | he stands, walks, lands and jumps on them like floor (feet on the floor line, among the teeth) | pit row: every crossing, stood 0.4 s at 1224 (c01 22.1-22.4). Steps and top: e.g. c01 1244-1279 for 1.5 s, 1341 for 1.2 s, 1461 for 0.9 s; c03 all five crossings |
| **R38-P2-7** | **The bare tile right behind each spike tile kills** | walking onto it | burst as his centre is ≈ 8 past the end of the spikes; nothing is drawn there, before or after. Standing with his centre exactly on the last tooth is alive (1284, 1384) | one death on each of the four: step 1 c02 139.93 (x 1287→1296); step 2 c01 1.03 (1387→1393); top c01 26.49 (1480→1486) and c01 42.85 (1579→1587). **So P3's rule holds on the lower steps too** |
| R38-P2-8 | where that rule ends | - | bare pit floor 808-1096 is safe (stood 2.5 s at 1019); bare 1624-1674 is safe (stood at 1630-1673 in every crossing) | |
| R38-P2-9 | Falling out kills; everything resets | death | saws back at rest, switch out, floor shut; next life about 1.4-3 s later | all lives |

The killer on a bare tile is a little narrower than the tile: alive with his box 9-16 px over its left end, and standing with his left side 7-8 px inside its right end (x 1533, 1630). Flying over it, the lowest living feet were 28-29 above the floor on three of them, 14 (at its left end only, x 1581) on the last.

**What still moves:** only the ring. Steps, spikes and top never move.

### Where the hidden killers are (t = seconds since his first step right)

| t | hidden at (deg) | the upper one, about (x, y) | meaning |
|---|---|---|---|
| 0 | 90 / 270 | (1024, 240) | on top, right under a jump to the right |
| 3.0 | 180 / 0 | (904, 360) / (1144, 360) | left and right: **the straight drop down the middle is free** |
| 5.0 | 240 / 60 | (1084, 256) | upper right: who jumps off to the right lands in it; the left is free |
| 5.5 | 255 / 75 | (1055, 244) | |
| 6.0 | 270 / 90 | (1024, 240) | on top again |

Walking without a stop he is at the edge at t ≈ 4.9-5.2, so the obvious jump forward meets the killer (c37 182.70, c01 8.19), and he has to come back **left**.
The two waits of c37 that lived (3 s on the flat top each; off the edge at 222.2 and 235.1, ring 68 and 75 deg past its rest look) dropped at x 1021 **between two drawn saws**, while the gaps lay left and right.

### Joins

- **From P1:** he walks up the slope (about 170-175 px/s in x) onto the flat top, feet 97, and goes over the edge at 951 at 243 px/s, or stops there (safe: he stood there 13.6 s in c37, 161.5-175.1).
- He falls at up to **600 px/s**; from the edge to the pit floor (480 down) takes ≈ 1.0 s. In the air he steers at ≈ 243-270 px/s.
- **To P3:** he leaves by a jump from x ≈ 1650 (feet 431) over the shaft 1674-1722, landing at ≈ 1750-1770 on the same height. Two lives fell into the shaft: c01 62.16 (landed too far right, x 1683) and c01 101.37 (x 1700).
- Between the wall and the ring's saws are 48 px, under the ring 48 px: walking below it is always free (head at 537); **jumping there is not** (c01 215.25, jump at x 1061 into the lower killer).

### Deaths in this part

| Life ends | Where (x, feet) | Killed by | How |
|---|---|---|---|
| c37 154.09 | 1007, 209 | hidden killer | waited 6 s on the top, then jumped into the upper gap |
| c37 175.49 | 966, 209 | hidden killer | waited 13 s, same |
| c37 182.70 | 1030, 189 | hidden killer | no wait, straight on to the right |
| c37 194.36 | 1096, 349 | hidden killer | came in between two saws, steered right inside the ring |
| c37 205.84 | 954, 349 | hidden killer | came in between two saws, steered left inside the ring |
| c37 224.5 | 866 | **switch**, hole | on the floor he walked left to the nub |
| c01 1.03 | 1387, 471 | bare tile, step 2 | stepped off the spikes |
| c01 8.19 | 1009, 200 | hidden killer | no wait, straight on |
| c01 26.49 | 1480 | bare tile, top 1 | stepped off the spikes |
| c01 42.85 | 1579 | bare tile, top 2 | stepped off the spikes |
| c01 215.25 | 1087, 526 | hidden killer | jumped under the ring |
| c02 139.93 | 1287, 520 | bare tile, step 1 | held Right after landing |
| c02 209.24 | 926, 611 | **switch**, hole | steered left too long (x 843) |
| c02 216.87 | 983, 466 | hidden killer (lower) | fell on the left, turned right too early |

### The way through (c03, clearing life; first step 104.19)

| Time | Input | Nib x | What happens |
|---|---|---|---|
| 108.63-109.2 | Right | 861 → 1000 | over the flat top and off the edge, **no jump, no wait** (t = 4.9) |
| 109.23 | none | 1004, feet 131 | just above the ring |
| 109.30-109.72 | **Left** | 996 → 903 | through two drawn saws on the upper left, feet 189 → 420 |
| 109.75-109.95 | none | 894 → 884 | straight down beside the wall, only 14 px from setting off the switch (870) |
| 109.98 | **Right** (held) | 884 | in the moment he lands (feet 577) |
| 110.9-111.2 | Right | 1099 → 1180 | runs over the spike row |
| 111.25 | Jump + Right | 1194 → 1253 | up onto step 1, on its spikes, stops at 1264 |
| 111.95 | Jump + Right | 1270 → 1341 | over the bare half onto the spikes of step 2, stops at 1364 |
| 112.6 | Jump + Right | 1375 → 1439 | onto the first spikes of the top, stops at 1467 |
| 113.15 | Jump + Right | 1470 → 1547 | onto the second spikes, stops at 1550 |
| 113.9 | Jump + Right | 1550 → 1647 | over the last deadly tile onto 1650 |
| 114.65 | Jump + Right | 1660 → 1767 | over the shaft, P3 |

Every success from c01 33.4 on uses this route: over the edge at t ≈ 5.0-5.9, back left at once, floor at x 904-996, then right. The left limit is hard (x 870 opens the floor), the right limit moves with the killer.
Three drops lived the other way, down the middle: c37 222.2 and 235.07, c01 19.92 (ring 68, 75 and 52 deg past its rest look at the edge; through the ring's top at x 1021, 1021, 1056).

### Observation versus inference

- **Solid:** ring centre, radius, speed, phase, trigger; drawn saws and spikes harmless; the four deadly bare tiles; order and speed of the opening floor.
- **Inference:** the size and shape of the hidden killer (it is never drawn; fitted from 8 deaths and all living samples). A natural design value would be a saw-sized or slightly bigger disc in each of the two empty 45 deg places, a little further in than the saws; a square or a short bar turning along fits as well.
- **Two lives only:** the switch.

**UNKNOWN**
- Switch: whether a zone in front of it (fits both lives) or the nub with a large touch box sets it off.
- Ring: whether "first step right" is his place (x > about 113) or the Right button; both begin in the same sample.
- Bare tiles: hidden spikes or a kill zone; their height (nobody flew lower than 28 over the middle).
- Whether the drawn saws turn on themselves: not settled at this resolution.

## P3 (level x 1500 to 2160: top of the stairs with a deadly bare tile, a pit, a block whose top lifts him to a ceiling that grows teeth, a second pit under a ledge, start of the upper corridor)

Owner's play, recorded passively. Chunks c01 / c02 = `b09_l38_c01` / `_c02`, times in seconds of the chunk, samples ≈ 33 ms. All places in **level px** (edges ± 2, Nib ± 3); "Nib x" = centre of his black box, "feet" = its lower edge (while he runs the box is up to 8 px short of the floor).
17 lives came as far as the top of the stairs: **7 deaths here** (one just before x 1500), **10 got through** (c01 164, 187, 230; c02 21, 52, 80, 109, 152, 179, 230). The lift was ridden **13 times**.
Recording holes in rides: c01 79.75–80.00 (life 4, just before the teeth), none at a lift start.

**In one breath:** on the last step the toothed tiles are harmless and the bare tile behind each one kills. From the last toothed tile he jumps the bare one, lands on the last tile before a pit and jumps that. The next block looks solid and is quiet until he comes to its middle; then its top layer, 8 tiles wide and 1 thick, breaks off and carries him up, 1 s slowly, then twice as fast. Just after it speeds up, teeth come out of the whole ceiling above it, **except over the leftmost tile**. The slab stops so close under them that he is killed anywhere else. So as soon as it lifts he turns round and runs back left, against the way he wants to go, stands on the first tile, waits until the teeth go in (0.9 s), and walks right along the slab, which now is the floor of the upper corridor.

### Geometry (level px; 48 px grid)

| Element | x | y | Notes |
|---|---|---|---|
| Top step of the stairs | 1431–1671 (5 tiles) | floor **431** | solid down to the bottom of the picture; the step before it is at 480 |
| Toothed tile A | 1431–1479 | teeth 417–431 | three teeth, 14 high; **harmless**, he stands in them |
| Bare tile A' | 1479–1527 | 431 | **kills** (R38-P3-1), nothing to be seen |
| Toothed tile B | 1527–1575 | teeth 417–431 | **harmless** |
| Bare tile B' | 1575–1623 | 431 | **kills** |
| Last tile C | 1623–1671 | 431 | bare and **safe**: he stood on it in every life that went on |
| Pit 1 | 1671–1720 | open to the bottom | 49 wide; open upwards too |
| Block | 1720–2103 (8 tiles) | top **431**, solid to the bottom | looks like one piece |
| — its top layer = **the slab** | 1720–2103 | 431–480 | 383 × 48; **moves**, ends at 146–194 |
| — what stays below | 1720–2103 | top **480** | plain ground after the lift |
| Ceiling over the stairs | to 1671 | lower edge 49 | |
| Ceiling over the block | 1720–2103 | lower edge **97** | **teeth on 1769–2103**, 97–111 (14 long, 7 tiles × 3); **none on 1720–1768** |
| Pit 2 | 2103–2151 | open below the ledge | its far side is the wall 2151–2200 |
| Ledge | 2103–2151 | **143/146**–191 | sticks out left from the wall over pit 2; its top is level with the raised slab |
| Upper corridor floor | from 2103 on, right | **≈ 145** | one flat floor with the raised slab (P4 goes on here) |
| Ceiling piece | 2151–2200 | to 97 | plain, no teeth seen; between 2103 and 2151 and right of 2200 the top is open |

No bump, no switch and no separate tile in this part. The slab is not a switch: it does not go down, and it goes by place.

```
y  49 ________________                                                             
y  97                 |  |........vvvvvvvvvvvvvvvvvvvvvvv|   |####|      (teeth only 1769-2103)
y 146                 |  |===== slab, up =================|--ledge----- corridor ->
                                      ^ 300 px/s                 |wall
y 281  ............................... speed changes
                                      ^ 150 px/s                 |
y 431  AAA xxx BBB xxx CCC|  |===== slab, at rest ============|  |
y 480                     |P1|     ground that stays          |P2|
x     1431 1479 1527 1575 1623 1671 1720  1769    1902^  2103 2151 2200
       safe kill safe kill safe            safe end   trigger
```

**Nib:** runs ≈ 245–250 px/s, on the moving slab too; coasts 10–20 px after letting go. Jump: 62 high, ≈ 0.47–0.50 s in the air, 105–115 far at a run. He is 37 high standing. Jump held down does not jump again: it must be let go and pressed anew.

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R38-P3-1** | **Teeth safe, bare tile deadly** | his **centre** comes ≈ 1–5 px onto the bare tile, on foot | burst within one sample; nothing visible comes out | c01 26.47 (last alive x 1480, tile A') and c01 42.82 (x 1579, tile B'). He had stood in the teeth 0.9 s and 0.8 s before. In 17 lives he stood in the teeth of B at 1530–1579 (up to 1.2 s), landed in them, walked in them (c02 22.57–22.70, x 1536 → 1567): never harmed. Nobody ever stood with his centre at 1480–1529 or 1580–1629 and lived |
| **R38-P3-2** | **The last tile is safe** | — | centre 1630–1699 | all 15 lives that reached it, up to 3 s (c01 117–120) |
| **R38-P3-3** | **The slab lifts** | **Nib x ≥ ≈ 1902** (extrapolated 1898–1903 in 13 rides), i.e. his front edge at the slab's middle (1911) | no delay seen. Not time: he stood on the block 1.9 s (c01 76.6) and twice 2.7 s (c01 120.6, 124.2) and nothing moved. Not a button: Right held in 12 rides, but c01 78.95 no button, he coasted over the line. Turning round at 1859 (c01 123.8, 189.9) and stopping at **1901** for 0.1 s (c01 191.76) did not start it | starts: c01 78.95, 127.51, 151.08, 167.91, 194.02, 233.62; c02 25.40, 56.63, 83.66, 112.77, 154.82, 181.71, 234.01 |
| **R38-P3-4** | **Two speeds** | clock / height | **150 px/s** (148.9–150.3) from 431 to y ≈ 281 = **1.0 s**, then **300 px/s** (298–303) to 146: **stop at +1.45 s** | fits of 13 rides, error ≤ 3 px |
| **R38-P3-5** | It goes on without him, and stays up | — | rises with him gone (c01 128.7), stands still at the top for the rest of the life; no way back down seen | c01 128.96–134.4; every passing life |
| **R38-P3-6** | **The ceiling grows teeth** | slab top at y ≈ 257–263 = **+1.08 to 1.12 s** after the start | out within one sample, on 1769–2103 only; stay **0.87–0.91 s**; in again at **≈ +1.98 s**. Once per life | 13 of 13 rides. Nib's x does not matter: out with him at 1739 (about to fall off the left end), 1756–1824, 1930 |
| **R38-P3-7** | **The teeth kill** | his head touches them: feet ≈ 149–157, i.e. in the last 0.03 s of the lift | burst | c01 80.42 at x 1930, c01 152.53 at x 1821 |
| **R38-P3-8** | **The left end is safe** | Nib x ≤ ≈ 1764 when the slab arrives | 49 px between slab and bare ceiling, he fits (37) | 10 rides, x 1727–1764 at the stop, all lived |
| **R38-P3-9** | **Pits kill** | falling out of the picture | falls at ≈ 600 px/s | c01 62.16, 101.37 (pit 1), 134.40 (pit 2) |
| **R38-P3-10** | **After the lift the lower ground is a dead end** | — | he can drop from the stairs onto it (floor 480, simply walking off tile C over pit 1) and run under the slab; crossing 1902 again does nothing. The ledge and the wall at 2151 close the way | c01 132.1–134.4 |
| **R38-P3-11** | Everything resets | death | slab back at rest, no teeth | all lives |

### The lift second by second (t = 0 when Nib's centre passes ≈ 1902)

| t | Slab top | What |
|---|---|---|
| 0 | 431 | he still runs right, no warning before |
| +0.23 … +0.42 | 397 … 368 | he presses Left, at x 1919–1979 (farthest right 1924–1979) |
| +1.00 | 281 | the slab doubles its speed |
| +1.10 | ≈ 257 | teeth come out over 1769–2103 |
| +0.95 … +1.35 | | he gets left of 1766 (the ten who lived: 1.03–1.35) |
| **+1.45** | **146** | stop: everyone right of ≈ 1766 is dead |
| +1.98 | 146 | teeth in |
| +2.3 … +2.5 | 146 | he walks off to the right |

Needed at least: back from 1902 to 1764 = 138 px = 0.56 s. So the latest turn is about **+0.85 s** if he stops at once, and before the teeth are seen: who waits for them (+1.1 s) is too late unless he is already left of ≈ 1850.

### Attempts that ended here

| Life (spawn) | Dies | Killed by | How |
|---|---|---|---|
| c01 12.0 | 26.50 | bare tile A' | stands in the teeth of A, then walks right (P2 border) |
| c01 28.1 | 42.86 | bare tile B' | stands in the teeth of B 0.8 s, then walks right |
| c01 49.0 | 62.16 | pit 1 | jumps B → C with Jump held on; it does not jump again, he runs off the edge at 1671 |
| c01 64.0 | 80.42 | **ceiling teeth** | first lift: stops at 1930 and rides up standing, no button |
| c01 88.3 | 101.37 | pit 1 | jumps straight up from C (x 1647) and presses Right only at the top: touches the block's edge at 1710 and falls |
| c01 102.9 | 134.40 | pit 2 | runs left at +0.28, does not stop: falls off the left end at 1720 (+1.15), lands on C at 431, waits, runs under the slab, jumps at the wall |
| c01 137.0 | 152.53 | **ceiling teeth** | runs left but stops at x 1821 |

### The way through (c02, life from 99.05; the other nine are the same)

| Time | Input | Nib x | What happens |
|---|---|---|---|
| 109.12–109.49 | none | 1443 → 1461 | stands in the teeth of A |
| 109.49–109.89 | Jump + Right | 1461 → 1561 | over the bare tile A' into the teeth of B, stands 0.4 s |
| 110.33–110.76 | Jump, then + Right to 110.59 | 1567 → 1630 | over the bare tile B' onto tile C, waits 0.7 s |
| 111.46–111.98 | Jump + Right | 1636 → 1763 | over pit 1 onto the block |
| 112.28 | Right | 1783 → 1979 | **passes 1902: the slab lifts at 112.77** |
| 113.18 | **Left** | 1979 → 1769 | runs back (+0.42) |
| 113.85 | | 1816 | teeth come out |
| 114.05 | none | 1761 | stops on the first tile; slab stops 114.22 |
| 114.75 | none | 1761 | teeth in |
| 115.19 → | Right | 1764 → 2199 at 116.96 | walks along slab, ledge and corridor without a break |

### Joins

- **From P2:** he comes from the step at 480 (left of 1431) by a jump and lands in the teeth of A at x 1433–1467, feet 431, usually standing still. Nothing in P3 moves before the lift; the ring of saws of P2 stays left of ≈ 1200 here. The rule "teeth safe, bare tile deadly" is the stairs' rule; P2 has the lower steps.
- **To P4:** he walks over x 2160–2200 on the floor at ≈ 145 at full speed (≈ 250 px/s), nothing in his way, ≈ 1.8 s after leaving the slab's left end. In all five lives looked at, Left is pressed for ≈ 0.15–0.2 s together with Right at 2180–2235; he runs on without slowing.

### Observation versus inference

- **Solid:** all sizes, the two speeds, the trigger place, times and range of the teeth, the free first tile (13 rides).
- **Two lives only:** the deadly bare tiles (one death on each). That it is the tile and not "leaving the teeth on foot" is inferred: he jumps from tile to tile every other time.
- **Likely design values:** slab 8 × 1 tiles, 150 px/s for 1.0 s, then 300 px/s for 0.45 s; teeth at +1.1 s for 0.9 s; trigger at the slab's middle.

**UNKNOWN**
- Teeth by the slab's height (≈ 257) or by a clock (+1.1 s): the two always fall together. Nib's own height (feet ≈ 260) is a third candidate: he was still standing on the slab every time they came out, so it cannot be told apart.
- Whether the lift needs him to stand: nobody jumped over x 1902. Also nobody came at it from the right.
- Whether jumping from the slab's right end onto the ledge (2103–2151, open above) in the last 0.2 s would work: never tried.
- Whether standing in the free first tile's edge zone 1764–1769 kills: the highest x that lived is 1764.
- Whether the last tile C is safe by design or the deadly tile simply is the one next to the teeth.

## P4 (level x 2100 to 2920: upper corridor going right, spiked block, shaft, middle corridor going back left, hollow tile) — cleared by the owner (recording `b09_l38_c03`)

Owner's play, recorded passively. Times are seconds of the chunk named (c01, c02, c03 = `b09_l38_c0N`). Everything in LEVEL px (edges ± 2, Nib ± 3). "Nib x" = centre of his black box, y = his feet. Samples ≈ 33 ms.
**15 lives came here**, **6 died inside P4, all six by a button, none by a moving thing**; 9 went on into P5. The clearing life (c03 104.12–139.75) passes P4 at **119.99–127.46 (7.5 s)**. c04 holds no Level 38.
Recording holes that matter: c02 239.997 → c03 0.08 (chunk border), c01 203.67–203.91.

**In one breath:** he walks right along an upper corridor, under a harmless-looking piece of wall that hangs from the ceiling, up to a barrier with a floor switch in front of it. The switch opens the barrier. Half a second later the hanging wall **behind** him, now with spikes, drops to the floor, and from that moment **the Right button kills**, pressed or still held. The way is right, so he must let go and stand still: the spiked block comes at 450 px/s and, instead of killing him, **pushes him** through the open barrier to the end of the floor. He drops down a shaft, brushes a wall switch, and walks back left in the middle corridor. There **Jump kills** as well (and Right still does), exactly where a ceiling switch hangs that only a jump could reach: it is bait. At the far left the last floor tile looks solid and is hollow: he walks onto it and falls through into the lower corridor (P5).

It is the L33 idea again (forbidden buttons, a pusher with spikes that is a friend, hollow ground), three pieces in a row.

### Geometry (level px; 48 grid, lines at 2104 + 48 k)

| Element | x | y | Notes |
|---|---|---|---|
| Upper floor slab | 2104–2872 | 144–240 (2104–2152 only to 192) | he arrives level from the left, on P3's raised slab (top 143). Its right end is the shaft |
| **Hanging wall = block B** | **2152–2200** | at rest **0–97** | 47 free under it, he walks under it without a jump. Flat at rest; later spikes, 14 px, six rows, on its **right** side (to 2214) |
| **Floor switch S1** | **2546–2571** | 126–143 (17 high) | pressed: 3 px stay visible; does not come up again in that life |
| **Barrier** | **2584–2632** | 0–143, whole height | 13 px behind S1. Opens: 0–49 stays up, the lower part sinks into the floor |
| Block B parked | body 2824–2872, spikes to 2886 | 49–143 | flush with the end of the floor, spikes over the shaft |
| Shaft | 2872–2920 | 143 → 336 | 48 wide |
| **Wall switch S2** | 2903–2920, on the right wall | 277–300 | pressed: about 8 px stay visible |
| Middle corridor | 2200–2920 | ceiling 240, floor **336** | 96 high |
| **Ceiling switch S3** | **2357–2380** (foot 2354–2383) | 240–257 | never pressed in any life |
| **Hollow tile** | **2200–2248** | 336–384 | last tile of the middle floor; looks like the rest, the picture never changes, also while he falls through |
| Notch below it | 2200–2248 | 384–432 | open, leads into the lower corridor |
| Lower corridor (P5) | from 2200 | ceiling 432, floor 528 | wall switch S4 on its left wall, 2200–2217, y 466–490 |

```
y   0        |B |                        |#|                 | right wall
y  97        |__|  drops 48, runs right  |#| barrier         |
y 143 ==N============================[S1]|#|=========| shaft |
                                                     |       |
y 240 | wall |==========[S3]=========================|   [S2]|  y 277-300
y 336 | wall |(hollow)==========================  <--- N walks left
y 384 |      | notch |===================================================
y 432 |      |
y 528 |     [S4]>   lower corridor, P5
x   2152  2200  2248   2368       2546 2584 2632   2872    2920
```

**Nib:** walks 243 px/s, falls at up to 600 px/s; box 18 wide standing, 26 in the air, 37–40 high.

### Laws

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R38-P4-1** | **S1 opens the barrier** | touch of S1 walking right: first down at Nib x 2524–2539 | S1 down in one sample; the barrier's lower part sinks from y 49 to 143 at ≈ 600 px/s, **open 0.13–0.17 s** after the touch. He walks through without stopping | 15 of 15 touches |
| **R38-P4-2** | **The hanging wall gets spikes** | S1 + **0.13–0.17 s** (c03 82.78 reads 0.25 only because of a 0.15 s hole) | six rows, 14 px, on its right side, while still under the ceiling; ≈ 350 px behind him | all lives |
| **R38-P4-3** | **It drops** | S1 + **0.50 s** (0.50–0.54) | 48 px down to the floor in ≈ 0.1 s (≈ 500 px/s), then stands ≈ 0.13 s | c01 173.55 → 174.05, 199.71 → 200.22; c02 30.99 → 31.53, 62.27 → 62.80, 89.29 → 89.79; c03 121.81 → 122.32 and the rest |
| **R38-P4-4** | **It runs right** | S1 + **≈ 0.73 s** (0.70–0.75) | **450 px/s** (448–453 in 11 fits, error ≤ 5 px), 672 px in **1.5 s**, stops dead with its body flush at 2872 and stays | 11 of 11 fits. The same whether he stands on S1 (2551), at 2574–2604 or past the barrier (2616–2630): a clock from S1, not his place |
| **R38-P4-5** | **The spikes do not kill, the block carries him** | the body's face reaches him | the spikes pass straight through his picture; from then on he moves at 450 px/s with his centre on the body's face (13 px behind the spike tips), standing, no button. Past the end of the floor he drops straight down the shaft at x ≈ 2881 | 12 of 12 full rides alive |
| **R38-P4-6** | **Right kills from S1 + 0.5 s on** | Right goes down, or **is still held** | bursts in the same sample, no hazard near him | **pressed:** c01 174.350 (x 2627, S1 + 0.80 s, block 400 px away); c03 2.482 (upper floor, near S1, long after the block had passed); c02 4.193 (middle corridor, x 2274); c02 166.163 (lower floor, x 2253, P5). **held:** c03 220.275 (x ≈ 2655, never let go; S1 219.740, alive at + 0.50 s, dead at + 0.53 s, the same sample in which the wall starts to drop) |
| **R38-P4-7** | **A held Right is spared until then** | — | let go at S1 + 0.07 … 0.37 s: alive every time (latest 0.35 and 0.37 s, both x 2617). Same as R33-4-3 (alive 0.37, dead 0.53) | 14 of 14 |
| **R38-P4-8** | **Left is always free** | — | in the shaft before S2 (c02 33.50, 120.75, 189.74), in the whole middle corridor, and on the upper floor after S1 (c03 0.48–2.32) | all lives |
| **R38-P4-9** | **S2 is pressed by falling past it** | feet at y ≈ 266–277, x ≈ 2881 | sinks to ≈ 8 px. Nobody missed it. His drawn edge is still ≈ 9 px short of it, so its zone is wider than its picture. **Nothing visible follows** | 12 of 12 |
| **R38-P4-10** | **Jump kills in the middle corridor** | Jump goes down | bursts in the same sample, before he leaves the floor | c01 205.078 (x ≈ 2400, walking left, just before S3); c02 38.962 (x 2363, **standing right under S3 for 1.4 s, then Jump**) |
| **R38-P4-11** | **S3 is bait** | — | only the jump that kills could reach it; walking under it does nothing | 10 lives walked under it, 2 others tried to jump |
| **R38-P4-12** | **The last tile is hollow** | his whole box is over 2200–2248 (centre ≤ ≈ 2236) | he drops through at once, no crack, no change of picture, no button needed. Standing at 2274 for 1.2 s: nothing | 9 of 9 who got there |
| **R38-P4-13** | **Everything resets** | death | B up at 2152, barrier shut, all switches out | all lives |

What the switches do to the buttons (a reading, see UNKNOWN):

| After | Left | Right | Jump |
|---|---|---|---|
| start | free | free | free (used in P1–P3) |
| S1 + 0.5 s | free | **kills** | not tried |
| S2 | free | **kills** (c02 4.193) | **kills** (2 of 2) |
| S4 (P5) | not looked at here | **kills** (c02 166.163) | **free** (c02 95.872, 125.128, 194.148; c03 30.318, 61.697, 89.533, 128.697) |

### Lives

| # | In P4 | S1 down | Right let go | End |
|---|---|---|---|---|
| 1 | c01 171.75–174.35 | 173.55 | 173.92 (x 2617) | **dead: Right pressed again**, x 2627, wall just landed |
| 2 | c01 197.9–205.08 | 199.71 | 199.95 | rides, drops; **dead: Jump** just before S3 |
| 3 | c01 237.4–c02 4.19 | 239.21 | 239.38 | rides; stops at 2274 for 1.2 s; **dead: Right** |
| 4 | c02 29.2–38.96 | 30.99 | 31.06 (stops on S1, 2551) | rides; stands under S3; **dead: Jump** |
| 5–9 | c02 from 60.5, 87.5, 116.5, 158.5, 185.5 | 62.27, 89.29, 118.31, 160.35, 187.27 | + 0.17–0.20 s | through to P5 |
| 10 | c02 237.76–c03 2.48 | 239.56 | 239.73 | see below; **dead: Right** on the upper floor |
| 11–13 | c03 from 21.1, 52.6, 80.7 | 22.87, 54.40, 82.53 | + 0.33, 0.27, 0.35 s | through to P5 |
| **14** | **c03 119.99–127.46** | 121.81 | 122.05 | **through; this life clears the level** |
| 15 | c03 217.9–220.28 (new game after the clear) | 219.74 | **never** | **dead: Right still held** at + 0.53 s |

Life 10, most likely a slip of the reference and not a rule: the block was pushing him (c03 0.08), and a sample or two later (0.14) he stands **behind** it with no button held, right after the chunk border; the block goes on and parks. He is then shut in: block in front, only Left free. He walks back left and dies on the first Right.

### The way through (clearing life, c03)

| Time | Input | Nib x, feet | What happens |
|---|---|---|---|
| 118.56 | **Right** (held) | 1736, 143 | from P3's raised slab onto the upper floor and under B |
| 121.81 | Right | 2536 | **S1 down**, barrier opens |
| 121.95 | Right | 2567 | spikes on B, far behind him |
| **122.05** | **let go** | 2589 → 2597 | stands in the open barrier; **no button for 2.3 s** |
| 122.32 / 122.53 | none | 2599 | B drops / B runs |
| 123.45 | none | 2599 | B reaches him, pushes him at 450 px/s |
| 124.12–124.52 | none, from 124.36 **Left** | 2881, 143 → 337 | off the end, down the shaft; **S2** at 124.39 |
| 124.36–127.1 | **Left** (held, no stop) | 2884 → 2221 | walks left at 243 px/s, under S3 at 126.5 |
| 127.03–127.09 | Left | 2236 → 2221 | starts to fall through the hollow tile |
| 127.13 | let go | 2214, 349 | falls past S4 (y 466–490); a 48 px wall comes out of the left wall and pushes him right at ≈ 300 px/s: **P5 begins**, feet on 528 at 127.46 |

In short: Right until just past S1, nothing, then Left. No jump anywhere in P4.

### Joins

- **From P3:** level walk at y 143; nothing in P4 moves before S1. B hangs over the entrance (2152–2200).
- **To P5:** he falls in at x 2211–2236, up to 600 px/s, onto y 528; S4 is pressed in the fall. P5's pusher already moves him when he lands (no button needed). Right stays deadly there, Jump works again. B, barrier, S1 and S2 stay as they are.

### Observation versus inference

- **Solid:** places, sizes, speeds, the clock from S1, the push, the hollow tile, Right deadly (5 deaths, one of them in P5), Jump deadly in the middle corridor (2 deaths).
- **One life only:** death by a Right that was merely held (life 15); Left on the upper floor after S1 (life 10).
- **Inference, likely design values:** spikes + 0.15 s, Right forbidden and drop + 0.5 s, run + 0.75 s, 450 px/s over 14 tiles.
- **Margin:** he has ≈ 0.5 s after S1 to let go of Right (≈ 120 px of walking). Letting go early costs nothing; he may even stand on S1 (life 4).

**UNKNOWN**
- **Since when Jump kills:** (a) S2 forbids it (a switch with no other effect, and Jump is free again after S4), or (b) S1 already forbids Right and Jump and S2 is only show. Nobody jumped between S1 and S2. (a) is the simpler reading.
- What S3 would do. Never touched.
- Whether a held Jump is spared for 0.5 s after S2, as Right is after S1.
- Whether B's spikes kill in another way (jumping or walking Left into them), and whether B kills while it drops. Never tried; in the push they are harmless.
- Whether he can stand for ever at the bottom of the shaft: longest ≈ 0.7 s, nothing came.

**Tool note:** where the light background lies behind a button, its middle reads green 154; a held button reads 184. The L/R/J flags of the event tool (threshold 100) are therefore wrong in places ("110" at c01 172.18 is Right alone). The inputs above use 184.

## P5 (level x 2200 to 3190: a floor that is not there at the end of the upper corridor, a wall that pushes him right, a half saw, a ladder of five thin planks)

Owner's play, recorded passively. c02 / c03 = `b09_l38_c02` / `_c03`, times in seconds of the chunk, samples ≈ 33 ms. All places in **level px** (edges ± 2, Nib ± 3); "Nib x" = centre of his black box, "feet" = its lower edge.
**9 lives came down here** (dropped at c02 68.0, 94.7, 123.6, 165.7, 192.7; c03 28.8, 60.4, 88.0, 127.2): **6 deaths, 3 got through** (c02 123, c03 88, c03 127). No recording hole on a trigger.

**In one breath:** he walks left to the end of the upper corridor; the last tile of its floor looks solid and is only a picture: he falls through it. On the way down he brushes a small switch on the left wall. A wall as high as the corridor comes out of the left end at 300 px/s and pushes him right, through the whole lower corridor, without any button. Half a saw rises in the floor in the way; one jump, late enough, clears it. The wall stops at the foot of a ladder and shuts the corridor behind him. Five thin planks, then a pillar top.

### Geometry (level px; 48 px grid)

| Element | x | y | Notes |
|---|---|---|---|
| Upper corridor | 2200–2917 | 240 → floor **334** | P4; he comes from the right, walking left |
| **Picture floor** | **2200–2249** (1 tile) | 334–386 | drawn like the floor beside it, before and after; **not solid**, does not change when he falls through |
| Notch below it | 2200–2249 | 386–431 | open; the only hint: the lower corridor's ceiling is one tile higher here |
| Slab between the corridors | 2249–3063 | 334–431 | solid |
| Lower corridor | 2200–3063 (+ ladder shaft) | ceiling 431, floor **529** | 98 high |
| **Switch** on the left wall | 2200–2220 | 466–494 | sticks out ≈ 20, rounded; pressed ≈ 6 left (to ≈ 2206), stays pressed |
| **Pushing wall** | starts at 2151–2200 (inside the left wall), ends at **3014–3063** | 431–529 | 1 tile wide, full height of the corridor |
| **Half saw** | centre **2655**, 2631–2680 at the floor | top **503** (26 high) | only its upper half shows; turns; **does not travel** |
| Ladder shaft | 3063–3111 | open upwards | bottom = corridor floor 529 |
| Planks (5) | 3066–3109 | tops **480, 431, 383, 334, 289**; ≈ 6 thick | drawn as three dashes; one-way: up through them, stand on them |
| Pillar | 3111–3160 | top **289** | level with the top plank; right of it the door room (P6), floor 431 |

```
y 240  __________________________________________________________________     |        |
y 334  [picture]==========================================================   =|---- 289|##
y 386  [notch  ]##########################################################    |---- 334|##
y 431  |        ________________________________________________________##    |---- 383|##___ P6 floor 431
y 466  o switch -> wall 300 px/s ->            (jump 2580-2610)                |---- 431|##
y 529  |______________________________________________/saw\_______________[wall]|__480___|##
x     2200    2249                                2631 2655 2680       3014  3063     3111 3160
```

**Nib:** runs ≈ 250 px/s; pushed exactly 300 px/s (wall's front edge = his centre − 7). Falls at ≈ 600 px/s at most. Jump: feet rise **63** (529 → 466), **0.42 s** in the air, the same for a 0.10 s tap and a 0.27 s hold. While the wall pushes he flies on at 300 px/s: a jump is ≈ **126 px** long.

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R38-P5-1** | **The last floor tile is a picture** | his centre passes x ≈ 2240 going left | he falls as at any edge; nothing opens, moves or closes | 9 of 9; he stood safely at 2253–2283 before (c02 2.9–4.2 at 2274) |
| **R38-P5-2** | **The switch starts the wall** | touched in the fall, feet at ≈ 455–465 | cannot be missed: the shaft is 49 wide and he drops at x 2211–2236. The wall shows in the next sample (≤ 0.03 s) | switch first down at c02 68.252, 94.937, 123.857, 165.996, 192.913; c03 29.08, 60.46, 88.195, 127.36 |
| **R38-P5-3** | **The wall pushes** | the switch | **300 px/s** (6 lives, ≤ 2 px off a straight line), no run-up, never waits, takes him along before he has landed. Pushing never kills. It goes on alone when he is dead | 3017 reached ≈ 2.9 s after the switch (c02 126.73) |
| **R38-P5-4** | **It stops at the ladder** | front edge at 3063 | stays; the way back is shut. He slides on a little and stands at 3076–3079 under the planks | c02 126.73, c03 91.1, 130.2; c02 195.85 without him |
| **R38-P5-5** | **The half saw rises** | **≈ 0.57–0.60 s after the switch** = wall's front at ≈ 2375 (cannot be told apart) | up to 503 in ≈ 0.1 s, then stays for the life. Not Nib's place: it also rose at c02 166.55 when he had been dead for 0.4 s | c02 68.82, 95.50, 124.45, 193.50; c03 29.65, 88.75, 127.93 |
| **R38-P5-6** | **It kills** | touch, also its right flank when he comes down | he needs to land with his centre right of ≈ 2695 | five deaths, table below |
| **R38-P5-7** | **Only one jump fits** | take-off at x ≈ **2580–2610** (corridor of 0.1 s) | cleared from take-off ≈ 2580 (c02 125.11), 2606 (c03 89.52), 2608 (c03 128.69). From ≈ **2572** he comes down on the saw's right edge: dead 3 of 3. From ≈ 2485: lands at 2610, dead | |
| **R38-P5-8** | **Right kills down here** | the button goes down | burst in the same sample, nothing near him | c02 166.163, 0.17 s after the switch, Nib 2253, just landed. **One case.** Same picture as the Right / Jump deaths of the upper corridor (c02 4.19 Right at 2274, c02 38.96 Jump at 2363) and the upper floor (c03 2.48 Right at 2561), see P4 |
| **R38-P5-9** | **Jump is free here, Left never tried** | — | first Jump 0.9–1.4 s after the switch, 8 lives; all jumps on the ladder | |
| **R38-P5-10** | **The ladder is plain** | — | nothing falls, nothing comes; no time limit seen (up to 1.5 s spent). One tap of Jump per plank, 5 in all | 3 lives, 1.6–2.0 s |
| **R38-P5-11** | **On the top plank Right is free again** | — | c02 128.77; c03 93.34, 93.88, 94.58; c03 132.24, 132.94: all alive | see UNKNOWN |

### Attempts

| Life (drop) | Jump at the saw | End | Killed by |
|---|---|---|---|
| c02 68.0 | none | 69.69 | half saw, pushed into it standing (last alive x 2633) |
| c02 94.7 | 95.87, x 2485 | 96.37 | half saw: far too early, back on the floor before it |
| **c02 123.6** | 125.11, x 2580 | — | through; ladder 126.8–128.7 → P6 |
| c02 165.7 | — | 166.163 | **pressed Right** on landing |
| c02 192.7 | 194.14, x 2572 | 194.50 | half saw, on its right flank (last alive 2679, feet 503) |
| c03 28.8 | 30.31, x 2572 | 30.68 | same |
| c03 60.4 | 61.69, x 2572 | 62.05 | same |
| **c03 88.0** | 89.52, x 2606 | — | through; ladder 91.2–93.2 → P6 |
| **c03 127.2** | 128.69, x 2608 | — | through; ladder 130.2–132.0 → P6, **clears** |

Saw 5, forbidden button 1.

### Joins
- **From P4:** he arrives in the upper corridor by falling down the shaft at its right end (x ≈ 2881), presses Left at ≈ 2880 and holds it to the end, ≈ 2.7 s, feet 334. Letting go of Left anywhere between 2246 and 2210 is fine.
- **To P6:** he stands on the top plank or on the pillar (feet 289) as long as he likes; nothing moves in P6 until he is down in the door room.

### UNKNOWN
- **When Right becomes free again** between the landing (deadly, one case) and the top plank (free, 6 presses). Candidates: the switch frees it after a short delay; the wall's stop does; or it is bound to the place. Nobody pressed Right while pushed or on the lower planks.
- Whether the saw is started by the clock or by the wall: always the same moment.
- What Left does in the lower corridor. Whether he could stand on the wall's far side: never seen.

## P6 (level x 3160 to 4494: a door that kills, a tunnel that opens in the solid wall behind it, a long quiet run, three teeth and a hole before the second door) — **the level is cleared here, c03 139.74**

Same units and sources. **3 lives came here: 2 deaths, 1 clear.** Lives: c02 128.8–130.2 (dies at the first door), c03 93.3–99.74 (dies at the teeth), c03 132.2–**139.74** (clear). Hole: c03 99.33–99.44, 137.99–138.10 (he stands still); neither hides a trigger.

**In one breath:** the pillar drops him into a small shut room with a door. The door is false and kills. While he falls the wall behind the door opens at floor level: a tunnel exactly one tile high. He must jump over the door, land behind it and run 860 px through the tunnel, where nothing happens. As he comes out of it three teeth rise in front of the second door, and 0.43 s later the floor before them slides away. Who runs on is dead; who stops in the mouth of the tunnel waits until the teeth go in and jumps the hole into the door.

### Geometry (level px)

| Element | x | y | Notes |
|---|---|---|---|
| Pillar | 3111–3160 | top 289 | run-up only 49 px, or 96 with the top plank |
| First room | 3160–3303 (3 tiles) | floor **431**, open upwards | shut on the right until he falls in |
| **First door (false)** | 3203–3257 | 383–431 | drawn exactly like the real one |
| **Tunnel** | **3303–4166** (18 tiles) | **386–431** | does not exist at first: solid wall 0–614 |
| Last room | 4166–4406 (5 tiles) | floor 431, open upwards | right wall 4406 |
| **Hole** | **4214–4263** (1 tile) | open to the bottom | floor whole at first |
| **Teeth** | **4263–4309** (1 tile) | 417–431 (14 high) | three teeth, right against the door |
| **Second door (real)** | **4309–4360** | 383–431 | |
| Camera's right end | cam 3214 | | the picture ends at 4494 |

```
y 289 |####|                #################################################      :
y 386 |####|     _____      #________________ tunnel, 863 long ______________      :       _____
y 431 |####|____[FALSE]_____ ................................................______|hole|^^^[DOOR]___|
x    3111 3160  3203 3257  3303                                             4166  4214 4263 4309 4360 4406
 triggers:  feet pass y ≈ 292 -> tunnel opens              Nib x ≈ 4157 -> teeth, +0.43 s hole
```

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R38-P6-1** | **The tunnel opens** | he **falls into the room**: feet at y ≈ 290–297, just below the pillar's top | its floor goes down from 386 to 431 at ≈ **300 px/s**, 0.15 s, over the whole length at once; stays open | starts c02 129.23 (Nib x 3196), c03 95.04 (3262), 133.45 (3258). So the **height**, not x, not a button (Right held in two, not in the first), not time (0.3–1.2 s on the pillar) |
| **R38-P6-2** | **The first door kills** | his **centre** crosses its left edge (≈ 3207) | burst, blood, no door animation | c02 130.223. He had landed beside it at 3204–3207 and stood 0.73 s **overlapping its frame** unharmed; the first step right killed him in the same sample. The real door takes him at the same line (last seen 4310, edge 4309). Right is free 100 px further on the same floor (c03 95.88). See UNKNOWN |
| **R38-P6-3** | **Over the door is safe** | — | take-off at ≈ 3147 from the pillar with Right + Jump held, lands at 3306, just inside the tunnel mouth, which is open 0.09 s before he gets there | c03 94.60 → 95.28; 132.99 → 133.70 |
| **R38-P6-4** | **The tunnel is quiet** | — | 3.4 s at 250 px/s, no trap in either life. Too low to jump (45, he is 37) | c03 95.9–99.3, 133.6–137.2 |
| **R38-P6-5** | **The teeth** | **Nib x ≥ ≈ 4157** (4156 and 4159), i.e. his front at the tunnel's mouth | out in ≈ 0.05 s; stay **1.39 s**; then gone for good (not again in the 1.1 s until the clear, though he moved on to 4196) | out c03 99.29 and 137.21; in 138.60 |
| **R38-P6-6** | **The hole** | **0.42–0.44 s after the teeth**, wherever he is | the floor slides away to the left under the tunnel's floor: the gap starts at the teeth (4263) and grows to 4214 in ≈ 0.13 s (≈ 350 px/s); stays open | c03 99.71 (Nib running, 4259), 137.64 (Nib standing at 4161) |
| **R38-P6-7** | **The teeth kill** | touch | burst | c03 99.74, last alive x 4259 |
| **R38-P6-8** | **The second door is real** | his centre at its edge | swallows him, grey shadow, teeth close, no blood | c03 139.74 |

The trap of the last room: running, he reaches the teeth 0.45 s after they rise, exactly when the hole opens under him: stopping short of the teeth would not save him either, he has to stop left of 4214.

### Attempts
| Life | Killed by | How |
|---|---|---|
| c02 99.05–130.22 | **false door** | steps off the pillar without a jump, comes down right beside it, waits 0.7 s, walks in |
| c03 63.47–99.74 | **teeth** | over the door, through the tunnel, runs on without a stop |
| **c03 104.12–139.74** | **cleared** | see below |

### UNKNOWN
- c02 130.223: false door, or Right forbidden at that moment? For the door: same line as the real one, Right free in this room's other presses. Against: only one case, and he never touched it with no button pressed.
- Walking off the pillar and landing left of the door, then jumping over it from standing: never tried; it should work (3160–3200 is free floor, jump 63 high, door 48).
- Whether the teeth come again if he goes back and crosses 4157 a second time.
- Whether a jump right at the tunnel's mouth over hole and teeth (4214 → 4309 = 95, jump ≈ 110–115) would do it without waiting: not tried.
