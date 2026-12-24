# Reference L43: measured notes (Batch 13, owner's play, passive recording)

Status: **5 / 5 stages measured** (one agent per stage, one for the movement). Recorded 2026-12-24, the owner played, Claude recorded passively; **all five stages cleared through the door, none with Skip.**
Captures: `~/qaplay-runs/batch13/` (`b13_l43_c01` to `_c03`; the later pieces of that run hold Level 44 and 45), on the home Mac only (`MacBook-Pro-cua-MAC-2`), not in git.
Units: each stage names its own.

**The level's idea: Nib hardly weighs anything.** He sinks slowly, steers at once and glides on; the rooms are taller than the screen and are flown through rather than walked. In S5 he rises instead of sinking.

| Stage | What it is | Lives / deaths | Cleared |
|---|---|---|---|
| S1 | a funnel, a slab that wanders, springs that run after him, a shaft with claws | 18 / 17 | c02 11.25 |
| S2 | four rows of sliding saws, flown through twice | 2 / 1 | c02 68.35 |
| S3 | a column of five discs that comes for him, a spring that appears when it is needed | 3 / 2 | c02 130.55 |
| S4 | a zigzag corridor with toothed steps, seven doors of which one is real | 4 / 3 | c02 177.39 |
| S5 | he rises through nine floors and the picture leaves without him | 10 / 9 | c03 133.25 |

**The owner's remark after playing: "quite easy".** Ours is therefore made clearly harder than the reference.

---

# Nib's movement in reference L43 (measured 2026-12-24 from b13_l43_c01, _c02, _c03; every frame, about 33 ms apart, not input by us)

Units: screen px of 1600 × 720 = our pt (1 capture px = 2.86 px, so single positions are ± 3; speeds over 0.6 s and more ± 2 %). Heights are taken in the room (screen + scroll of the picture).
**In one breath:** every stage has its own weight. He sinks (S1, S2 slowly, S3 hardly at all, S4 fast), always with a top speed that he reaches at once; he steers in the air as on the ground, at full speed in one frame, and glides on for a moment when the button is let go. Jump does nothing in the air. In S5 the same Nib goes up.

| | S1 | S2 | S3 | S4 | S5 |
|---|---|---|---|---|---|
| Way he goes | down | down | down | down | **up** |
| Top speed (px/s) | **108** | **107** | **36** | **429** | **255** |
| Gravity on the way there (px/s²) | 400–480 | 360 | 200–800 (too short to tell) | about 1700 | **230** |
| … reached after | 0.25 s | 0.3 s | < 0.2 s | 0.25 s | 1.1 s (after about 140 px) |
| Run speed, ground = air (px/s) | **600** | **450** | **300** | **450** | **520** |
| Stops after letting go in (s) / px | 0.33 / 100 | 0.25 / 56 | 0.17 / 25 | 0.25 / 56 | 0.29 / 75 |
| Jump from the ground | 240 high, top after 0.87 s | never pressed: UNKNOWN | UNKNOWN | 57 high, top after 0.20 s (as our P-S2) | no jump: it lets go of the ground |

## Evidence
- **Sinking.** S1: walk-offs at c01 41.85, 47.77, 74.05, 89.39, 105.21, 114.90: the same curve (3 px after 0.13 s, 9 / 0.20, 14 / 0.27, 23 / 0.33, then 7.2 px per 67 ms). Free windows of 0.6 s: more than 100, median 107. S2: c02 16.94, 39.48; the rows of discs pass him at the same speed (sheet 19.0–24.9 s: 106).
  S3: c02 91.27, 112.06 and 37 windows between 91 and 129: 34–38. S4: c02 135.23, 157.99 and 20 windows: 426–434. No drift with depth: 429 in the first corridor and in the last.
- **S1 jump.** c01 32.76, hold 0.10 s: 26 px after 67 ms, 60, 89, 114, 140, 163, 186, 200, 214, 223, 231, 237, 240 (0.80–0.87 s). Fit: 540–555 px/s at the start, 640 px/s² up. The button was let go after 0.10 s and nothing was cut off, so a short press is a full jump. (He weighs a little less on the way down than up; not worth an option.)
- **S4 jump.** c02 143.27, hold 0.10 s: 23, 46, 54, 54, 46, 23, −6 every 67 ms.
- **Jump in the air** does nothing: S1 c01 134.83, 135.23; S3 c02 104.17; S4 c02 135.60, 136.27, 136.67; S5 c02 231.17 (up): the speed is the same before, during and after. No flap.
- **Sideways.** From standing the first sample is already 80–100 % of full speed, then S1 20, S2 / S4 15, S3 10, S5 17.4 px per 33 ms. A change of side is full speed the other way in the same sample (S1 c01 43.72, 44.29, 44.69; S2 17.34; S4 137.61; S5 226.96), no slide first.
  Let go, S1 (c01 42.29): 19, 19, 14, 14, 11, 10, 7, 6, 3, 0 px per sample. The same steady braking of about 1800 px/s² in every stage, on the ground too (c01 71.07), so the glide grows with the square of the speed.
- **Smallest tap** in S1 therefore moves him about 110 px: small corrections are made by tapping back.

## S5, up
- He **stands** on his block as anywhere, for as long as he likes (1.5 s in life 1). He goes up once he leaves it: over the edge (c02 216.33, 226.53, 233.44) or by Jump (c02 209.02), which gives no push of its own: 11 px after 0.13 s, 26 / 0.40, 57 / 0.60, 91 / 0.80, 137 / 1.00, 206 / 1.27 on all four.
- Under something he **hangs** and can go sideways along it at once (c03 1.7–2.4, 22.0–22.6). He stays upright in every frame; he is not turned over. Jump there: not tried, UNKNOWN.
- It never turns over: he goes up in every frame of every life in c02 and c03 up to 163 s, where the stage ends for the recording.

## The picture
- S1–S3: it stands until his feet are at 53–57 % of the screen (y 385–410), then goes with him and keeps him there; it stands when he stands, and goes back up when he is thrown up (c01 58.9, 61.9: he rises at 600–760 px/s there, faster than a jump: something throws him; see S1_measured.md).
- S4: from the first moment; he is held at **33 %** (feet y 240): 480 px of room under him, 1.1 s at that speed.
- S5: it stands until he has come up to about 63 %, then **goes on by itself at 250–257 px/s**, his own top speed, whatever he does. Free, he is at 56–60 %. Hanging he falls behind (c02 213.0: 53 % → out at 214.2; c03 1.7, 22.4: the same) and, once free, he does not catch up (c03 21.0: 79 % for a second).
  Wholly out of the picture at the bottom he is dead without being touched (c02 213.0–215.8, 231.7; the burst is not seen, the next life starts).

---

## S1 (a funnel, a slab that wanders, springs that run after him, a shaft with claws): cleared by the owner through the door

Recording b13_l43_c01 25.0 – 239.6 and b13_l43_c02 0 – 12.6. **18 lives, 17 deaths, 1 clear**, in the door at c02 11.25 (the life began in c01 at 234.9: about 28 s with the change of chunk). No Skip (offered from the 4th death on).
Units: play px = capture px / 0.35 (x: − 160); room y counted from the upper edge of the first picture. Edges ± 3, Nib ± 4, times ± 0.033 s. Found by laying all 6 857 frames onto one picture of the room (mismatch ≤ 1 %).

**In one breath:** he hops off a small block into a funnel with a toothed floor and one gap in its middle. As soon as he is through the neck the floor slides and the gap stands at the right. He slips through it, it shuts above him, and a second later the whole underside grows teeth. Below it stands a spring right under the gap: whoever touches it is thrown into those teeth.
He goes round slab 2 on the left (the shaft on the right is a dead end with claws); the spring slides after him over the slab above, a second one comes towards him on slab 3. Round slab 3 on the right, and then far to the left to a door on a ledge 48 wide; half way there a small block with a third spring, which throws him at an underside with teeth and one bare place.

### Geometry (play px; the room is 1280 wide and 1968 high, screen 720)

| Element | x | y | Notes |
|---|---|---|---|
| Side walls | 0–40, 1240–1280 | whole height | |
| Spawn block | 617–665 | 144–192 | he stands on it, feet 140 |
| Funnel | steps of 48 from both walls | 144–560 | neck x 329–951 at y 383–432 |
| **Floor 1** | 40–1240, gap **569–711** (142 wide) | 577–626 | teeth on top, pitch 16, tips 560; between x 183 and 1097 |
| Corridor 1 | 40–1240 | 626–768 | |
| **Slab 2** | 183–1097 | 768–816 | left prong 183–231 down to 920, teeth under it; right prong 1048–1097 down to **1776** |
| Teeth under slab 2 | 234–469 and 666–900 | 816–832 | always there; bare: 471–666 and 900–1048 |
| Right shaft | 1097–1240 | 768–1632 | **dead end**, claws on its floor (tips 1563, floor 1634–1728) |
| Left way | 40–183 | 768–920 | |
| **Slab 3** | 40–903 | 1104–1152 | right prong 855–903 down to 1440 |
| Right way | 903–1048 | 1104–1440 | |
| Small block | 471–520 | 1560–1611 | spring on it |
| **Door** | 46–84 on a ledge 40–88 | feet 1680, ledge to 1728 | never moves |
| Bottom | — | open | he dies at y ≥ about 1860 |

Springs: a flat plate 48 × 3 on a short foot, 8 high; S-a on slab 2 at x 1048–1097, S-b on slab 3 at 855–903, S-c on the small block.

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R43-1-1** | Out at the top = dead | one jump from the start block (or from the stairs) is enough; feet above y ≈ 65 | the picture does not follow him up | lives 1, 2, 3, 11 (4 deaths) |
| **R43-1-2** | **The gap wanders** | his feet at y **437** (a line; just below the neck), x anywhere (296–386 cap) | the piece 711–1094 slides left at **300 px/s** for 0.47 s until it meets 569. Gap now **951–1094** | 16 of 16 lives that came so far |
| **R43-1-3** | The gap shuts | feet at y ≈ 627 (through it) | the right piece slides left, 300 px/s, 0.47 s | 15 of 15 |
| **R43-1-4** | Teeth under floor 1 | 1.07 s after R43-1-3 (1.04–1.10, 10 lives) | whole underside at once, x 40–1097 | 14 of 14 |
| **R43-1-5** | S-a slides over slab 2 | 1.83 s after R43-1-4 (1.82–1.86, 9 lives) | from 1048 to **280** at 605 px/s; stands there above the left way | 11 lives |
| **R43-1-6** | S-b comes towards him | he passes x ≈ **597** going right, between slab 2 and 3 | from 855 to 88 at 262 px/s | 10 lives, his x at the start 250–273 cap |
| **R43-1-7** | A spring throws | touch from above | plate up 34 px, he leaves it at 940 px/s and is still at 730 px/s 0.55 s later (slowed by ≈ 400 px/s²): 420 px up and more; every time something stopped him first | S-a life 6, S-b life 5, S-c lives 8, 10, 13, 16, 18 |
| **R43-1-8** | The bare place under slab 2 moves | S-b thrown (life 5) | the teeth 279–469 slide right to 474–663, 330 px/s, 0.58 s; bare now 280–474 | one life |
| **R43-1-9** | Teeth under slab 3 | S-c thrown | whole underside but **614–760**, at once | 5 of 5; it killed 8, 10, 13, 16 |
| **R43-1-10** | Door | feet at the ledge | shuts behind him; nothing about it changes | once |

### Movement (his key state read from the buttons)

Sinks at **108 px/s** (median of 2 294 samples 100–115), at once, no run-up; steers at **600 px/s** in the air, at once in both directions, and stops at once when the key is let go; on the ground about 290 px/s. Jump: 465 px/s at first, slowed by ≈ 500–650 px/s² (feet 140 → 69 in 0.17 s and going on): some 200 high.

### Lives

| # | From | Dies at (x, feet) | Of what |
|---|---|---|---|
| 1, 3, 11 | 25.0 / 38.0 / 132.5 | (483 / 637 / 637, 65) | over the top |
| 2 | 28.8 | (1133, 117 going up) | landed on the right stairs, jumped, over the top |
| 4 | 41.3 | (807, 557) | floor 1: went for the old gap |
| 5 | 47.4 | (173, 674) | S-b at the left end, thrown up the left way into the teeth of floor 1 |
| 6 | 65.3 | (1040, 666) | fell straight through the gap onto S-a, teeth of floor 1 |
| 7 | 73.8 | (1107, 1566) | right shaft, claws |
| 8, 10, 13, 16 | 88.6 / 114.4 / 140.3 / 200.3 | (411 / 477 / 261 / 520, ≈ 1205) | S-c, teeth under slab 3 |
| 9 | 104.7 | (167, 949) | teeth of the left prong of slab 2 |
| 12 | 134.4 | (954, 569) | teeth at the edge of the new gap |
| 14, 15, 17 | 157.6 / 180.5 / 215.6 | (50 / 105 / 1047, > 1857) | missed the door, fell out of the room |
| **18** | 234.9 | — | cleared |

**Winning route (life 18):** right, through the new gap at 951, left over S-a's slab, down the left way at the wall (x 51), right between slab 2 and 3 over S-b, down the right way (x 1037), left; he touched S-c by chance, came up under the bare place (x 697–840), sank again and steered to the wall above the door: dead straight down onto it.

### UNKNOWN
- Whether S-b also moves the teeth of R43-1-8 by itself, or only when it throws (one life).
- What kills in R43-1-1 (a line above the picture or an invisible edge).
- Whether the door can be entered from the side (he came from above).

---

## S2 (four rows of saws that slide sideways; the room is flown through twice): cleared by the owner through the door (run `l43s2_a`, cut from `b13_l43_c02`)

Times are seconds of b13_l43_c02. Room complete at 14.70, first input 16.94. **2 lives, 1 death, 1 clear**, in the door at **68.35** (it shuts until 68.9). No Skip, no jump at all. The clearing life lasts 39.0 → 68.35 = 29 s, from the first key (39.48) 28.9 s.
Correction to the stage map: the "lives" at 32 s and 54 s are not lives. **He falls out at the bottom and comes back at the top with everything as it was: the same life, a second lap.**
Units: about 33 ms between samples, screen px of the 1600 × 720 capture (± 1.5), **play x = screen x − 160**. "World y" = screen y at the start of the stage, going on downwards (picture moves with him). "x" of Nib = middle of his black box, "feet" = its lower edge.
Recording holes > 0.09 s: 14.05–14.44, 18.31–18.44, 33.78–33.96, 44.05–44.30, 44.34–44.47, 49.45–49.67, 64.77–64.94, 69.82–70.47. None hides an event.

**In one breath:** he stands on a small block under the top edge and sinks past four rows of small saws; every second row goes the other way, all at the same speed. Under the last row he sees the door on a small block at the left. As he comes near its height the door runs to the right wall, too fast to be caught, and all saws grow to twice their size. He sinks past it, out of the picture, and comes in again at the top: now the same four rows with large saws. This time the door stays at the right wall and he lands in front of it.

### Geometry (play px)

| Element | x | world y | Notes |
|---|---|---|---|
| Walls | 0–51 and 1240–1280 | whole height | he hugs them unharmed (x 110 and 1230 seen); the saws go in and out behind them |
| Room | 51–1240 | 0–1775 | picture 720 high; it follows him from feet 411 on and stops at 1055 |
| Start block | 617–663 (46) | 143–189 | he stands on it at 640; sinking past it is harmless on both sides |
| Row 1 | saws at pitch 252, one step of 290 | 455 | goes **left** |
| Row 2 | the same | 743 | goes **right** |
| Row 3 | the same | 1031 | **left** |
| Row 4 | the same | 1319 | **right** |
| Rows apart | | 288 | |
| Door | 160 at first, 1120 afterwards | foot 1678 | on a block 46 wide that goes with it |
| Below the door | open | > 1700 | way out of the picture, to the top |

```
      51                                                      1240
 143  |                          [#] start                       |
 455  |   <- o     o     o     o      o     o  row 1             |
 743  |   -> o     o     o     o      o     o  row 2             |
1031  |   <- o     o     o     o      o     o  row 3             |
1319  |   -> o     o     o     o      o     o  row 4             |
1678  |  [D]·····································> [D]           |
1775  +  open: out here, in again at the top                     +
```

### Movement (stage 2)

| | measured |
|---|---|
| Sinking | **110 px/s**, constant (37 px per 0.333 s, all lives), with or without a key |
| Sideways in the air | **450 px/s** (30 px per 0.067 s; 212 → 407 in 0.434 s), full at once within 1–2 samples |
| After letting go | slides on about 25–45 px, then hangs still sideways |
| Jump | never pressed in this stage: UNKNOWN |

### Saws

| | measured |
|---|---|
| Size | small **51**, large **102** across |
| Speed | **150 px/s**, both sizes, both laps, all rows (50 px per 0.333 s) |
| Spacing in a row | 252 between middles, one step of 290 where the row closes its loop. Free between two: small **201** (239), large **150** (188) |
| Passing one row | (51 + about 37 of Nib) / 110 = 0.8 s small, (102 + 37) / 110 = 1.26 s large: in that time the row goes 120 / 190 px. Large: hanging still does not do any more, he must go along with the row |

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R43-2-1** | Rows run from the first picture on | entry | they stand still while he appears (38.7–38.97), then run without a break; not tied to his input | 2 of 2 lives |
| **R43-2-2** | The directions alternate | – | left, right, left, right | both lives, both laps |
| **R43-2-3** | **The door runs away** | his height: feet at world 1486 (screen 431 and 434), his x being 484 and 381 | from 160 to 1120 at **750 px/s**, 1.28 s, then for good | 2 of 2 (29.60, 52.17) |
| **R43-2-4** | **All saws grow** | the same moment | 51 → 102 in about 0.55 s, all rows, also those out of the picture; they stay large | 2 of 2 |
| **R43-2-5** | **The room is a loop** | he sinks out of the picture (feet about 1730) | the next sample he is at the top: feet 185, same x, same way of moving; start block, saws at their places; saws go on without a jump, still large | 2 of 2 (31.82, 54.37) |
| **R43-2-6** | On the second lap the door stands at 1120 and nothing more happens | – | it lets him in at x 1142 | 1 of 1 |
| **R43-2-7** | A death resets all | death | small saws, door at 160 | 1 of 1 (38.71) |

**What makes the saws large: his height at the door (R43-2-3/4), not a time and not a life.** Large rows are always the second lap.

### Lives

| # | Appears | End | Killed by | How |
|---|---|---|---|---|
| 1 | 14.7 | dead 37.41 | large saw, row 2, lap 2 | row 1 large passed; in row 2 he hung at the right (1135), the saw came from the left behind him (984 → …) and one from the wall in front (1255): steered left into it |
| 2 | 39.0 | **door 68.35** | – | lap 1 39.5 → 54.37, lap 2 54.37 → 68.35 |

### The winning route (life 2, play x)

Lap 1: left to 404, wait, 230, 110 (row 1 passed at the left wall) → right 670 → 850 (row 2) → left 540, 420, 320 (row 3) → right 654, 774 (row 4) → left towards the door until 264, it runs; right after it, 1078 at the bottom edge: too late.
Lap 2: right wall 1230 → 858, 932 (row 1) → 718 → 978, 1082 (row 2, near the right wall) → 638, 522 (row 3) → 744, 827 (row 4) → 954, 1074, 1142 → door.
Steering in short taps (0.1–0.3 s), then hanging still and looking: 26 presses in 29 s.

### UNKNOWN

- Whether the door could be caught on lap 1 with a head start from the right (it needs 1.28 s, he reaches its height about 1.7 s later): from the numbers he could stand on its way or reach it at 1120 (960 px are 2.1 s for him from 160, only 0.3 s from 1000). Never tried.
- Whether touching the start block from above on lap 2 lets him stand on it.
- What the wall does to a saw's loop outside the picture (rows seem to have 5 saws and a loop of about 1300).
- Whether Jump does anything in the air.

---

## S3 (one room on one screen, a column of five discs that comes for him, a spring that only appears when it is needed): cleared by the owner through the door (recording `l43s3_a`, cut from `b13_l43_c02`)

Times are seconds of b13_l43_c02. Room on screen from 89.8, first input 91.3. **3 lives, 2 deaths, 1 clear** (progress squares blink at 100.8 and 111.9), in the door at **130.55**. Clearing life 111.3 → 130.55 = 19.3 s, from the first key (112.1) 18.4 s. No Skip offered, no advertisement inside the stage.
Units: about 33 ms between samples, **play px** = screen px − 160 (x), y as on the screen; edges ± 1.5, Nib ± 3. Nib's box is about 26 × 34; "x" = middle of the box, "feet" = its lower edge. The picture does not move in this stage.

**In one breath:** he sinks from a ledge high at the left towards a door on a small block at the lower right; nothing else is in the room. When his feet pass y ≈ 388 a column of five discs comes out of the right wall, quicker than he is. He has to turn round and run all the way back to the left wall; the column stops 23 px beside his box, and under his feet a ledge with a spring has just come out of the wall. The spring throws him over the column. On his way back to the door the column follows at his own speed; as it passes x 736 its middle disc stays behind, and through that hole it passes him where he hangs at the right wall. Then he sinks into the door.

### Geometry (play px)

| Element | x | y | Notes |
|---|---|---|---|
| Walls | –40 (left), 1248– (right) | full height | no floor in the picture, none seen |
| Start ledge | 40–88 | 144–192 | 48 × 48 on the left wall; spawn x 52, feet 142 |
| **Door** | about 1200–1248 | 48 high, foot 528 | on a block 48 × 48 (1200–1248, 528–576) at the right wall; real, never moves |
| **Column** | rest 1213 when first seen | 5 discs, middles 299, 353, 407, 461, 515 | each 49 across, pitch 54, so 274 to 540 without a hole he fits through |
| **Ledge with spring** (hidden) | 40–88 | 528–576, plate of the spring 520 | comes out of the left wall |

### Nib in this stage

| | measured |
|---|---|
| Sinking | **36.2 px/s, constant** (142 → 260 → 382 over 6.9 s, no acceleration to be seen) |
| Steering in the air | **300 px/s** at once in both directions; let go he glides on for less than 25 px (movement_measured.md: 0.17 s) |
| Off the spring | about 870 px/s up for 0.33 s, feet 520 → 225 at 0.37 s, then he sinks again at 36 px/s at once |
| Jump in the air | not tried |

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R43-3-1** | **The column comes** | Nib's feet at y **387–390** | first seen at the right wall, runs left at **370 px/s** at once; its discs do not follow his height | 3 of 3: feet 387, 388, 390 with his x at 1185, 804, 761; the times differ (7.1, 7.3, 7.9 s after the start), so it is the height |
| **R43-3-2** | It stops at the left | its middle at x **112** | stands there; its left edge 88 is 23 px from his box when he hugs the wall (40–65) | lives 2 and 3 |
| **R43-3-3** | **The ledge with the spring grows** | the column's middle at x ≈ 162–167 | 48 px out of the wall in about 0.13 s (370 px/s, the column's speed) | lives 2 (he was dead already) and 3: tied to the column, not to him |
| **R43-3-4** | **The spring** | his feet on the plate (520) | throws him up to feet 225, over the top of the column (274); works by itself, no key | life 3, 122.72 |
| R43-3-5 | The ledge goes back | — | into the wall at 123.95–124.02, he was at x 235–245 then. Trigger unknown (his x or 1.25 s after the bounce) | life 3 |
| **R43-3-6** | **The column comes back** | he passes x ≈ **470** going right (124.71) | to the right at **300 px/s**, exactly his speed, 360 px behind him. A second reading, "2.0 s after the bounce", is not excluded | life 3 |
| **R43-3-7** | **One disc stays behind** | the column's middle at x **736** | the third disc (382–431) stops there and stays for good; the other four go on, with a hole of **57 px** (380–437) | life 3, 126.79 |
| **R43-3-8** | It passes him | he hangs at the right wall, box 382–414 | the four discs run into the right wall over him, gone at 128.4. He was in the hole with 2 px above and 23 below | life 3 |
| R43-3-9 | Door | his feet at about 494 | he is in | 130.55 |
| R43-3-10 | A death resets everything | — | he can move again about 1.9 s after the burst | 2 of 2 |

**How narrow it is.** The way left: from x 761 he needs 2.4 s to the wall and the column 3.0 s to its place, 0.6 s to spare; from x > ≈ 860 it catches him. The hole: his box is about 33, the hole 57, so his height may be 24 px off, that is **0.66 s** of sinking; the bounce sets his height, and the way back takes it to the right height by itself if he goes at once.

### Lives

| # | Start – death | What happened |
|---|---|---|
| 1 | 91.3 – 98.42 | went straight to the right wall and hugged it, sinking; at feet 388 the column came out of the wall: dead 0.2 s later. He did not know |
| 2 | 100.6 – 109.87 | stopped in the middle twice; the column came with him at x 804, he went on to the right for 0.25 s, then turned: caught at x 385 |
| 3 | 112.1 – 130.55 | waited at 761, turned at once, left wall, spring, over the column, right wall, through the hole, door. **Clear** |

**The winning route:** R to x ≈ 760, wait until the column shows, L to the left wall and stay, spring by itself, R without a stop to the right wall and stay, sink through the hole and into the door.

### UNKNOWN
What the room is like below y 720 (nobody was there); whether the single disc kills (nobody touched it); R43-3-5's and R43-3-6's trigger, see there; what the column does if he waits above it at the left; whether a jump works in the air.

---

## S4 (a zigzag corridor whose steps carry teeth, a gap beside a dead pocket, seven doors of which one is real): cleared by the owner through the door (recordings `l43s4_a`, `l43s4_full`, cut from `b13_l43_c02`)

Times are seconds of b13_l43_c02. Room visible from about 134.0. **4 lives, 3 deaths, 1 clear** in the first door from the left at **177.39** (last seen at x 483, feet 5031 at 177.29; door shuts 177.4–178.0; cut to an advertisement 179.2). No Skip.
Clearing life 165.6 → 177.4 = 11.8 s.
Units: about 33 ms between samples, **play px = screen px − 160** for x; **room y** = screen y + scroll of the camera (0 at the start of a life), stitched from the moving picture: ± 3 px inside one screen, ± 15 px over the whole room (the scroll is summed up frame by frame; at the end it is 1597 capture px in life 2 and 1602 in life 4). "feet" = lower edge of Nib's black shape.

**In one breath:** he steps off a small block in the middle of the top and falls through a corridor that zigzags with exactly his own slope: hold the direction of the corridor and he stays in the middle of it. Every step of the lower side has three teeth, the steps of the upper (hanging) side are bare. At the second bend on the right the corridor is split by an island: left of it a shaft of three cells goes on, right of it is a pocket with teeth on its floor; whoever keeps holding right lands in it. After three more, narrower bends comes a shaft with one door at its right end; when he is close, six more doors with a piece of floor each grow out of nothing beside it. The row looks the same everywhere. The leftmost door is real; the sixth is air, and so is the floor under it.

### Geometry (48 px grid; open spans per row, play x; y = middle of the row)

| Part | y | open span | Notes |
|---|---|---|---|
| Start | 60–240 | 40 – 1240 | block 48 × 48 under him, x 617–663, top 143; spawn x 637 |
| Funnel | 214 → 551 | 40–1143 → 329–809 | teeth on both sides (both face up) |
| Leg 1 to the right | 600 → 934 | 377–857 → 711–1191 | **480 wide**, slope 1 : 1 |
| Bend at the right wall | 934–1080 | 711/809 – 1191 | |
| Leg 2 to the left | 1126 → 1703 | 711–1191 → 89–569 | 480 wide |
| Bend at the left wall | 1751–1991 | 40 – 377…520 | |
| Leg 3 to the right | 2040 → 2663 | 40–520 → 711–1143 | 480 wide, 430 at the end |
| **Island** | 2880–3115 | 1049–1097, to the wall 1240 at y 2951–3000 | teeth on its steps and on the pocket floor (top 2951) |
| **Shaft beside it** | 2830–3115 | **903–1049** | 146 wide = 3 cells; under the island the corridor opens again to 1240 |
| Leg 4 to the left | 3191 → 3720 | 857–1191 → 329–663 | **334 wide** |
| Leg 5 to the right | 3766 → 4054 | 280–617 → 569–903 | 337 wide |
| Leg 6 to the left | 4103 → 4486 | 663–1000 → 280–617 | 337 wide |
| Leg 7 to the right | 4534 → 4631 | 329–663 → 423–760 | 337 wide |
| Last shaft | 4680 – 5091 | 471–809 | 7 cells |
| Doors | feet 5091, heads 5043 | 471–809 | seven, 48 apart; floor slab 5091–5140, open air under it |

Teeth: three per step of 48, on every upward face between the funnel and leg 7; none on the hanging side, none on the walls, none in the last shaft.

### Movement in the air

| | measured |
|---|---|
| Fall | constant **430–435 px/s** from about 0.35 s after stepping off (first 0.2 s: 130, 170, 250, 380) |
| Steering | **445–455 px/s**, full speed at the next sample (≤ 0.07 s) |
| Let go | 450 → 310 → 150 → 55 in about 0.25 s; he glides on 45–60 px |
| Corridor against steering | slope 1 : 1 = 435 px/s sideways needed, 450 available: holding the direction all the time gains only 3 %, one hold per leg is enough |
| Camera | he is held at screen y ≈ 225 (feet); it stops at the bottom when the floor under the doors is in the picture (scroll ≈ 4570) |

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R43-4-1** | The start waits | his first step | nothing moves until then | 4 lives |
| **R43-4-2** | Teeth of the steps kill | touch | at once | lives 1, 3 (on the island) |
| **R43-4-3** | **The island** | — | whoever holds right to the end of leg 3 is over it. The way is the shaft 903–1049: he must let go at x ≈ 1000 and come back left | died: 1 (x 1107, feet 2917), 3 (x 1050, feet 2866, on its left corner). Passed: 2 (x 935), 4 (x 935) |
| **R43-4-4** | One door stands from the beginning | — | the seventh (right end), with its own piece of floor 48 × 48 | lives 2, 4 |
| **R43-4-5** | **Six more doors grow beside it** | feet ≈ 4705 (4711 seen in both lives, not yet 4697) | doors and pieces of floor grow out of points from their middles, full size after about 0.27 s and then one closed slab. 0.9 s from the trigger to the floor | lives 2 (154.23), 4 (176.52) |
| **R43-4-6** | **The sixth door is air** | feet reach it at x 747 | he falls through the door and the slab under it, picture unchanged, dies below at about 155.55 | life 2 |
| **R43-4-7** | **The first door (left end) is real** | touch at x 483 | he is in at once, from the air | life 4 (177.39) |

### Lives

| Life | From – to | Cause |
|---|---|---|
| 1 | 133.9 – 141.78 | held right until 141.53, pocket: teeth of the island |
| 2 | 142.9 – 155.6 | through everything; right again in the last shaft, the sixth door and its floor were air |
| 3 | 157.4 – 164.46 | let go at 164.10 at x 1034, too late: left corner of the island |
| 4 | 165.6 – 177.39 | cleared: first door |

### UNKNOWN
- Doors 2, 3, 4, 5 and **7** (the one that stands there first) were never touched: whether they are air, or only the first one is real, is not to be settled.
- Whether the hanging side or the walls do anything when touched: never touched. Whether the last shaft has another trigger.
- What killed him under the slab (teeth or the lower edge of the room): below the picture.
- Any hint which door is real: none seen (same picture, same size, same time of growing for doors 1–6).

---

## S5 (gravity points up: he rises through nine floors with openings that betray, and the picture leaves without him): cleared by the owner through the door (recordings `l43s5_a` from `b13_l43_c02`, `l43s5_b` from `b13_l43_c03`)

Times: "c02 …" = seconds of b13_l43_c02, plain numbers = seconds of b13_l43_c03. Room on screen from c02 207.5. **10 lives, 9 deaths, 1 clear**, in the door at **133.25** (door shuts 133.3–134; advertisement 135.3–163; level transition 166; map on screen 169.3–190.4; the first room of Level 44 is visible from about 191–193.4 in the same chunk). Clearing life 112.5 → 133.25, from the first key (113.4) 19.8 s. Skip offered from life 6 on, not used.
Units: about 33 ms between samples, **play px = screen px − 160** (x); **room y** = screen y at the start of a life, negative = above, stitched from the moving picture (± 3 inside one screen, ± 15 over the whole height). "feet" = lower edge of his black shape, he stays upright, feet down.

**In one breath:** he stands on a small block; the first key lifts him off and from then on he rises by himself, always, to the end. Nothing in the room has teeth. The floors hang in his way with one opening each, and whoever is under the slab stands still while the picture goes on at his own speed: when he has left it at the lower edge he is dead. The first ways through (the middle channel, the wide middle of the shelves) close when he is just below them, later openings slide aside or shut and another opens at the other end; at the very top a disc grows in front of the hanging door, and whoever sails past the door leaves the room at the top.

### Geometry (room y, 48 px grid, room 40–1240)

| Element | x | y | Notes |
|---|---|---|---|
| Start block | 617–663 | 577–625 | spawn x 639 |
| **Combs** | 137–569 and 711–1143 | roof −384 to −336, teeth of the comb (48 wide, 144 apart) down to 192 | open: channel 569–711 (142), sides 40–137 and 1143–1240 (97) |
| **Shelves** | 40–423 and 857–1240, each with a leg 48 wide | −911 to −866, legs to −720 | middle open 434; block against the wall 40–89 / 1191–1240 from −720 upward |
| Funnel | 89–1191 → 471–809 | −951 → −1331 | steps of 48, bare |
| Neck | 520–760 | −1571 to −1331 | 240 wide |
| Slab A | open 231–471 | −1809 to −1763 | |
| Slab B | open 614–809 | −2049 to −2000 | |
| Slab C | open 471–617 | −2271 to −2226 | |
| **Block D** | open 580–700 (120) | −2837 to −2503 | 334 high |
| Slab E | open 760–1240 | −3260 to −3211 | |
| Slab F | open 40–520 | −3720 to −3671 | |
| Pillar and **door** | 617–663 | pillar −4440 to −4346, door −4346 to −4298 | hangs head up under the ceiling pillar; beside it the room is open at the top |
| **Disc** | middle 640 | middle −4176, 72 across | grows, see R43-5-9 |

### Movement

| | measured |
|---|---|
| Rising | from rest with 250–290 px/s², limit **255 px/s** after about 1 s; no way to slow down |
| Steering | **515–520 px/s** at once, in both directions; on release 520 → 330 → 200 → 0 in about 0.25 s (glides on 50–60) |
| Jump | on the block only starts him, no more height than a step to the side; in the air nothing |
| **Picture** | sets off about 0.85 s after him, reaches **255 px/s** and holds it; it does **not** wait. His feet are then at screen y 430, after 15 s at 375. It stops only at the top of the room |
| Gravity | up from the first key to the end, in all lives. It never turns |

### Rules

| R-ID | Rule | Trigger | Behaviour | Evidence |
|---|---|---|---|---|
| **R43-5-1** | He rises | first key, any | see above | 10 lives |
| **R43-5-2** | **The picture leaves him** | he stands under a slab | the picture goes on at 255 px/s; dead when his head is at the lower edge (feet about 740). From the stop to the death 1.3–1.6 s | lives 1, 2, 3, 4, 5, 7 |
| **R43-5-3** | **The middle channel shuts** | in the channel, feet ≈ −100 | the two pieces beside it slide in at 435 px/s, 0.3 s; the cells next to them are open instead (374–503, 777–906) | life 3; never when he was elsewhere (9 lives) |
| **R43-5-4** | **The shelves change places** | feet ≈ −685, wherever he is (x 204–1059) | both slide to the middle at 600 px/s, 0.47 s: 377–903 is shut, 89–377 and 903–1191 are open | 9 of 9 |
| R43-5-5 | Slabs A, B, C stand still | — | | 7 lives |
| **R43-5-6** | **The hole of D steps aside** | feet ≈ −2350, 150 below it | 48 to the right at 310 px/s | 6 of 6 |
| **R43-5-7** | **E grows after him** | feet ≈ −2938 | its end runs right at 300 px/s, 760 → 1000; 1000–1240 stays open | 6 of 6 |
| **R43-5-8** | **F changes sides** | feet ≈ −3307 | the piece in front runs left at 300 px/s until 40; at the right 760–951 opens | 5 of 5 |
| **R43-5-9** | **The disc** | feet ≈ −3990 | grows out of a point in about 0.3 s, 120 below the door; kills | lives 6, 8, 9, 10 |
| **R43-5-10** | Out at the top kills | feet above about −4440 | dust falls in | lives 8, 9 |
| **R43-5-11** | Door | touched from below or the side near its lower half | he is in | life 10, x 699 → 650, feet about −4260 |

### Lives

| # | Life | Cause |
|---|---|---|
| 1 | c02 207.5 – 214.3 | into a cell of the comb: roof |
| 2 | c02 216.0 – 224.0 | right wall past the comb, then the wide middle: shelves shut over him |
| 3 | c02 226.3 – 231.8 | the middle channel: shut |
| 4 | c02 233.1 – 2.9 | left side twice; under slab A at x 533, reached the opening too late |
| 5 | 5.3 – 23.0 | to F; E ran before him, he turned back to the left under it |
| 6 | 24.3 – 45.3 | whole way; straight up at the door: disc |
| 7 | 46.7 – 65.7 | under F: the left opening shut in front of him |
| 8 | 66.9 – 88.4 | past the disc, held left too late (feet about −4450): over the door, out at the top |
| 9 | 90.2 – 111.2 | past the disc, too early: 10 px under the door through to the other side, out at the top |
| 10 | 112.5 – 133.25 | **clear** |

**The winning route:** R to the wall, up beside the comb; L to x 993, wait there while the shelves change; L into the neck; L (A), R (B), L (C), R into D and a little more right; R at once to the wall (E); L to x 700, back to 800 (F); straight up at 800 past the disc; short L into the door.

**How narrow:** D 120 wide for a body of 26, but the hole moves 0.6 s before him; the door from 800: L between feet ≈ −4215 and ≈ −4280 (about 0.25 s).

### UNKNOWN
Whether the shelves or the pieces of the comb kill or carry (nobody was between them); what the first key "Jump" alone would do on a second press; whether the channel shuts also from the neighbouring cell's height (nobody was in it twice); whether the disc's growth depends on his height or on the picture (both fit); the head side of the door.
