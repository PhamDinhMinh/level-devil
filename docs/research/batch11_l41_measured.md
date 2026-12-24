# Reference L41 — measured notes (Batch 11, owner's play, passive recording)

Status: **5 / 5 stages measured** (one agent per stage). Recorded 2026-12-24 on the office Mac, the owner played, Claude recorded passively; **all five stages cleared through the door, none with Skip.**
Captures: `~/qaplay-runs/batch11/` (`b11_p1_r01_c01` … `_c05`), on the office Mac only, not in git.
Units: screen px of the 1600 × 720 capture, play px = screen px − 160.

**The level's idea: Nib runs by himself.** The player has one button, and it means something else in every stage.

| Stage | How he runs | What Jump does | Lives / deaths | Cleared |
|---|---|---|---|---|
| S1 | on the spot, the world comes at 450 px/s | jump | 11 / 10 | c01 225.15 |
| S2 | on the spot, the world comes at 750 px/s | gravity turns over | 4 / 3 | c02 97.85 |
| S3 | to and fro in a corridor | he turns round | 16 / 15 | c03 42.87 |
| S4 | to and fro along a slab | to the other side of the slab | 5 / 4 | c03 129.68 |
| S5 | to and fro in a room | jump | 37 / 36 | c05 146.80 |

---

## S1 (a treadmill road: Nib runs on the spot, seven things slide at him by the clock, a claw waits behind him): cleared by the owner through the door (runs `l41_s1a`, `l41_s1b`, cut from `b11_p1_r01_c01`)

Times are seconds of b11_p1_r01_c01; **T** = the first key of a life. Room on screen at 29.01 or a little earlier (the run starts there), first input 31.27. **11 lives, 10 deaths, 1 clear**, in the door at **225.15** (T + 17.69); black screen with an advertisement at 227.46.
Units: about 67 ms between samples up to 150 s, 33 ms after; screen px of the 1600 × 720 capture (edges ± 3, times ± 0.03–0.07 s), play px = screen px − 160. "Left edge" = the edge that faces Nib.
Recording holes during play: 107.74 (0.13 s), 118.44 (0.17 s), 181.86 (0.10 s), 195.46 (0.23 s; the game itself lost ≈ 0.14 s there). "Skip >>" is on offer from the 5th life on (seen at 116.9), never used.

**In one breath:** he stands still until the first key; from then on he runs on the spot at screen x 417 and only Jump does anything, while the world comes from the right at 450 px/s: a block to jump; the same block again, but it lifts 48 px just before him, so that whoever jumps hits it and whoever runs on passes under it; a third block that is already up in the air and comes **down** just before him, so that now he does have to jump; a row of teeth that suddenly goes faster; a half saw that stops 200 px in front of him for 0.58 s and then comes on; a single tooth at double speed that, when it has gone by, **comes back from behind**; and a door that rises on a block at the last moment, so that he has to jump into it. Blocks do not kill, they shove him back towards the claw at the left edge, and he never gets the lost ground back.

### Geometry (screen px; play px in brackets)

| Element | x | y | Notes |
|---|---|---|---|
| Road | 160–1440 (0–1280) | 337–383 (≈ 336–384) | one flat bar, 48 thick, no gaps, no marks: its motion cannot be seen. Sky above and below |
| Nib | centre **417** (257), or 422 (262) when the first key is Right | feet 337 | 40 tall, 14 wide standing, 27 wide in the widest running pose |
| Claw | 160 to 280–294 (0 to 120–134), waving | ≈ 200–430 | terrain colour, in front of and behind the road, always there, does not advance |
| O1, O2, O3 blocks | 48 wide | 48 high | terrain |
| O4 three teeth | 48 wide | 17 high | 3 × 16 |
| O5 half saw | 48 wide | 26 high | upper half of a small round saw, on the road |
| O6 single tooth | 18 wide | 17 high | |
| Door | 48 wide with its frame, light part ≈ 36 | 48 high, light part 43 | then on a 48 × 48 block: 96 in all |

```
 claw      Nib                                                                      right edge
 /\/\      417         583        690      806    916                                 1440
 >>>>--     o           |          |        |      |                                    | <- 450 px/s
=========================================================================================
                    631: O5 stops   O3 lifts at 806, drops at 583   O4 speeds up at 916
                    583: O2 lifts   690: the door lifts                 (all = left edge of the thing)
```

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R41-1-1** | **Nothing happens before the first key** | first key of a life, Right (3 lives) or Jump (8) | he stands still (29.0–31.27, 47.07–48.35, 95.04–96.11 …), then goes over to the running pose and the clock starts. If the first key is Jump he also jumps. The first key Right moves him ≈ 5 px (417 → 422), once | 11 of 11: first block at the right edge 0.27–0.34 s after the key |
| **R41-1-2** | **He runs on the spot, the world moves** | after T | his x does not change by itself. Right held 0.8 s (31.27–32.07) and 0.94 s (145.71–146.64), Left held 0.2 s (146.84–147.04): no further change. Only blocks change his x | all lives |
| **R41-1-3** | **The things come by the clock** | time since T only | see the sequence table. Same in every life, whatever he does, also when he is dead (lives 3, 4, 6, 7, 9 ran on to the door without him). After the door nothing more comes (life 3: from 80.0 to 94.6 empty road) | all lives |
| **R41-1-4** | **O1, an honest block** | T + 0 | 450 px/s on the road, never changes | 11 of 11 |
| **R41-1-5** | **O2 lifts** | its left edge at **583** (166 px from his centre) | goes up 48 px in ≈ 0.11 s (450 px/s up: 45° line), stays up: 48 px free under it, he runs through | 11 of 11, middle of the lift at 551–563 |
| **R41-1-6** | **O3 lifts early and comes down before him** | left edge at **806** up, at **580** down | up 48 px, hangs 0.5 s, down 48 px, each in ≈ 0.11 s; on the road again at ≈ 532 | up 11 of 11 (middle 779–790), down 11 of 11 (middle 552–561) |
| **R41-1-7** | **O4 speeds up** | left edge at **≈ 916** (901–923) | 450 → **750 px/s** (747–764), to the end | 11 of 11 |
| **R41-1-8** | **O5 stops and comes on** | left edge at **631** (214 px from his centre) | comes at **525 px/s**, stands still **0.58 s** (0.568–0.587), goes on at 525 | 11 of 11 |
| **R41-1-9** | **O6 comes back** | time, or the place it has reached out of sight | goes left at **900 px/s**, passes him, disappears behind the claw and off the picture; comes out again from the left **1.1 s** after it left the picture (out ≈ T + 12.57, in at T + 13.65) going right at **750 px/s**, passes him from behind at T + 14.0 and leaves at the right | 7 of 7 lives that ran so long |
| **R41-1-10** | **The door lifts** | its left edge at **690** | slides on the road at 450, then a 48 px block grows under it in ≈ 0.11 s; goes on at 450 with the door on top, passes him at T + 17.6 and goes off at the left if missed | door seen in 7 lives (1, 3, 4, 6, 7, 9, 11); whole lift in 4 (3, 4, 9, 11: middle at 666–673), its first frames in life 6; the room was reset before that in 1 and 7 |
| **R41-1-11** | **Blocks are solid, not deadly** | touch | from the side: he is shoved left with the block at its speed, also in the air, until he is under it or over it; what he has lost stays lost. On top: he stands and runs on it, the block slides away under his feet, he is not carried; he can jump from it | shoved: lives 1 (twice), 3 (twice), 10, 11 (door block). On top: O1 in 9 lives (1–3, 6–11: in the air and on the block 0.50–0.69 s instead of 0.40–0.44), O3 in life 4 |
| **R41-1-12** | **The claw kills** | his centre at ≈ 293 (133) | bursts. At 308 (148) he lived for 7 s | death: life 3; living at 308: life 1, 38.1–45.1 |
| **R41-1-13** | Teeth and saw kill | touch | he dies when the near edge is about at his centre (last living frames: saw edge 3–20 px in front of the centre) | saw 4 ×, returning tooth 5 × |
| **R41-1-14** | Start again | a key press, not before ≈ 0.9 s after the death | Nib stands in the room **0.40 s** after the press; that press does not start the clock | presses 0.85–0.87 s after death ignored, 0.94 s taken; 10 of 10 new lives (0.40–0.47) |

All places are **screen places, not distances from Nib**: with Nib shoved back to 378 (life 1), 357 (life 10), 308 (life 1) or dead (life 3) every change came at the same x. Since the speeds are constant, "place" and "time since T" cannot be told apart.

### Sequence (seconds after T, left edge; the same in all lives, ± 0.03 s)

| # | Thing | Enters (1440) | Speed | Change (left edge, time) | At Nib's centre (417) | What to do |
|---|---|---|---|---|---|---|
| O1 | block 48 × 48 | 0.30 | 450 | none | 2.57 | jump |
| O2 | block 48 × 48 | 2.30 | 450 | lifts 583 → 535, 4.21–4.31 | 4.57 | **do not jump** |
| O3 | block 48 × 48 | 4.30 | 450 | lifts 806 → 758, 5.71–5.82; drops 580 → 532, 6.21–6.32 | 6.57 | jump |
| O4 | 3 teeth 48 × 17 | 6.30 | 450 → 750 | faster from 916, 7.46 | 8.13 | jump early |
| O5 | half saw 48 × 26 | 8.26 | 525 | stands at 631, 9.79–10.37 | 10.78 | wait, then jump |
| O6 | tooth 18 × 17 | 11.15 | 900 | — | 12.29 | jump |
| O6 back | the same tooth | from the left, 160 at 13.65 | 750 | — | **13.99** (from behind), 1440 at 15.36 | jump at ≈ 13.9 |
| Door | 48 × 48 | 15.30 | 450 | lifts 690 → 642, 16.97–17.07 | 17.57 | jump into it |

Distance between neighbours while both run at 450: **900 px** left edge to left edge (O1–O2, O2–O3, O3–O4). O4–O5 1.96 s, O5–O6 2.90 s, O6–door 4.15 s.
One simple law gives all of it: everything appears with its left edge at **1575** (play 1415; its centre ≈ 1600 for the 48 px things) at **T + 0, 2, 4, 6, 8, 11 and 15 s** and then runs at its own speed.

### Nib's movement compared with the usual

| | measured | usual |
|---|---|---|
| walk | none; the road is 450 px/s "fast" | 244 |
| jump | rise 55–58 px, in the air 0.40–0.44 s, up ≈ 0.20 | 57 |
| tap or hold | the same height (press 65 ms and 400 ms: top in the same row) | the same |
| in the air | no second jump seen; holding the key through a landing does not jump again | |
| from a block | life 4: top 101 px above his standing height (48 + 55) at 102.93 | |

### At which distance he jumped (left edge of the thing minus his centre, at the press)

| Thing | Worked | Did not work |
|---|---|---|
| O1 | +14 … +138 (11 ×; from the early ones he lands on the block, which is fine) | — |
| O2 | no jump: 8 × | +97, +120, +127: hits its side in the air, shoved 417 → 331, 422 → 378, 417 → 357 |
| O3 | +35 … +102 (9 ×) | +182 (life 3, at x 331): comes down in front of it, shoved into the claw; +5 (life 1): shoved 378 → 308, lived |
| O4 | +47 … +135 (10 ×) | — |
| O5 | +14 … +79 (6 ×), T + 10.67–10.84 | +208 at T + 9.93, while it was standing (life 2); no jump (5, 8), pressed in the last frame (10) |
| O6 | +50 … +228 (6 ×), T + 12.03–12.24 | — |
| O6 back | T + **13.88**, tooth 83 px behind him (life 11) | no jump (1, 4); T + 13.56, 13.56, 13.65 (6, 7, 9): comes down on it |

### Attempts

| # | Appears | T | Death | T + | Killed by | How |
|---|---|---|---|---|---|---|
| 1 | ≤ 29.01 | 31.27 | 45.14 | 13.87 | tooth from behind | jumped at O2, shoved to 378; O3 shoved him to 308; stood waiting |
| 2 | 47.07 | 48.35 | 59.12 | 10.78 | half saw | jumped when it stopped, was down again when it came on |
| 3 | 60.57 | 61.98 | 68.86 | 6.88 | **claw** | jumped at O2, shoved to 331; jumped O3 too early, shoved into the claw. Then watched the empty run to its end |
| 4 | 95.04 | 96.11 | 110.09 | 13.97 | tooth from behind | no jump |
| 5 | 114.22 | 114.49 | 125.32 | 10.83 | half saw | no jump |
| 6 | 127.32 | 127.66 | 141.63 | 13.97 | tooth from behind | jumps at 13.03 and 13.57, comes down on it |
| 7 | 144.97 | 145.71 | 159.64 | 13.94 | tooth from behind | jump at 13.53, comes down on it |
| 8 | 162.75 | 163.11 | 173.94 | 10.83 | half saw | no jump (key in the frame of the death) |
| 9 | 175.28 | 175.31 | 189.35 | 14.03 | tooth from behind | jump at 13.63, comes down on it |
| 10 | 194.39 | 194.93 | 205.99 | 11.06 | half saw | jumped at O2, shoved to 357; pressed too late |
| **11** | 207.42 | 207.46 | — | — | **cleared 225.15** (17.69) | below |

### Winning route (life 11; only Jump)

| T + | Time | Press | What happens |
|---|---|---|---|
| 0.00 | 207.46 | 0.07 s | starts the clock (a jump on the spot; another at 0.57) |
| 2.31 | 209.76 | 0.17 s | on O1 at 210.07, runs on it 0.13 s, down at 210.40 |
| — | | none | under O2 (211.7–212.2) |
| 6.50 | 213.96 | 0.13 s | over O3, which had dropped at 213.67–213.79 |
| 7.97 | 215.43 | 0.30 s | over O4 |
| 10.73 | 218.19 | 0.10 s | over O5, which stood from 217.25 to 217.83 |
| 12.16 | 219.62 | 0.13 s | over O6 |
| 13.90 | 221.36 | 0.34 s | O6 passes under him from behind (221.43–221.56) |
| 17.56 | 225.02 | 0.10 s | the block with the door is already touching him: it shoves him 417 → 386 while he rises beside it; at 225.12 his feet are over its top edge and his centre is at the left edge of the door's light part |
| 17.69 | 225.15 | — | he is gone, the door shuts (jagged rows from above, his grey shape in it), the picture shakes, the door rides off at the left (225.69) |

He really went in through the door: 225.12 beside it, 225.15 shut door with his shape inside. Then the empty road until 227.19 with the Skip button unchanged, black screen of the advertisement at 227.46.

### Observation versus inference

- **Solid:** geometry; clock by the first key; order, speeds and places of all changes; blocks shove, claw, saw and tooth kill; the clear through the door.
- **Checked by prediction** (one law for all 11 lives, only T fitted per life, by O1, −0.04 to +0.03 s; life 10 −0.155 s because of the hole at 195.46). Error of the left edge, median / 95 % / max in px: O1 0.9 / 3 / 35 (the 35 only before the hole in life 10), O2 3.9 / 10 / 12, O3 3.7 / 9 / 11, O4 4.6 / 14 / 16, O5 7 / 14 / 17, O6 6 / 13 / 16, O6 back 4 / 15 / 17, door 5 / 8 / 9. Heights: 95 % within 3 px, max 12 px during a lift. 3312 samples. The later things are on average 4–7 px behind the law (≈ 0.01 s).
- **Inferred:** the starting place 1575 and the even seconds (they fit three different speeds, but nothing is visible right of 1440); that the tooth coming back is the same tooth; that a missed door is lost for this life (after it nothing came in life 3).

### UNKNOWN

- Where and when O6 turns (between ≈ T + 12.5 and T + 13.6 it is behind the claw or off the picture), and whether that depends on time or place.
- Whether the changes hang on time or on place (same thing at constant speed).
- What the door's block does to a Nib who does not jump (shoved into the claw?), and how early he may jump at the door: only one try, at the last moment.
- Whether he can enter by standing on the block, and whether the door on the road, before it lifts, could be entered (it is 273 px from him then).
- The exact limit of the claw between 293 and 308, and whether it is a line or the drawn shape.
- What Left does as the first key; whether Left or Right would move him in the air.
- How he jumped from the top of O3 in life 4 (102.73–102.80): no second press was seen, but one shorter than 67 ms could be missed.
- Deadly areas of teeth and saw to the pixel; the latest working press for O4 and O6.

---

## S2 (a corridor on a treadmill: Nib stands at one x, blocks slide at him from the right, the jump button turns him over between floor and ceiling, claws behind him): cleared by the owner through the door (recording `l41_s2`, cut from `b11_p1_r01_c02`)

Times are ms (or s) of b11_p1_r01_c02. Room on screen at 17.18, first press 27.556. **4 lives, 3 deaths, 1 clear**, in the door at **97.82–97.85** (door shuts 97.85–98.5, black wipe from about 99.2, then an advertisement). Clearing life 79.952 (first press) → 97.85 = **17.9 s**.
Units: about 33.4 ms between samples; screen px of the 1600 × 720 capture (block edges ± 1.5 because the edge pixels are blended, Nib and heights ± 3); play px = screen px − 160 in x. "Nib x" = centre of mass of his black shape. "+s" = seconds **since the first press of the life** (press seen when the button is orange, up to 33 ms late).
Recording holes > 0.1 s in play: 29.83–29.96, 35.14–35.26, 45.83–45.95, 51.47–51.68, 57.15–57.43, 62.81–63.10, 73.92–74.17, 85.60–85.84, 97.10–97.38 (all bridged by the constant speeds). "Skip >>" was never on the screen in this stage.

**In one breath:** nothing happens until the first press of jump (it only makes him hop 14 px); from then on a fixed film runs by the clock: every 1.000 s a block 48 wide slides in from the right at 750 px/s, floor, ceiling, floor, ceiling …, and each press of jump throws Nib right over to the other side (0.34 s, 600 px/s). Blocks do not kill, they **shove him left**, and about 165 px behind him wait claws that do; ground lost is never won back. The rhythm "flip every second" is then broken: no. 6 changes from the ceiling to the floor on its way (stay where you are), from no. 7 the blocks are twice as high (half the corridor), no. 12 drops from the ceiling to the floor **and goes back up** (flip as usual, do not believe it), 3 s of nothing, no. 15 comes on the floor and grows a second block on the ceiling (that one is a **ghost**, he goes through it), and the door comes on the floor, turns over to the ceiling half way, while a big saw wheel comes out of the claws along the floor.

### Geometry (screen px; play px in brackets)

| Element | x | y | Notes |
|---|---|---|---|
| Corridor | 160–1440 (0–1280), open at the right edge | **240–431** | 192 high; the whole width of the room; terrain above and below |
| Claws (left wall) | solid to about 200–214, tips waving to **254** in the middle, **266** at the floor and the ceiling (40–54, tips to 94–106) | 240–431 | terrain colour, a picture loop of **0.50 s** (15 frames), always there, does not advance; **kills** |
| Nib | **415.7** (256) | feet 431 or head side at 240 | standing box 14 × 37, running 26 × 31 |
| Low block | 48 wide | floor 383–431, ceiling 240–288 | 48 × 48 (± 1), terrain colour |
| Tall block | 48 wide | floor 335–431, ceiling 240–336 | 48 × 96 = half the corridor |
| Door | 48 wide with its frame, white part 34–37 | floor 386–431, ceiling 240–286 | hangs upside down on the ceiling |
| Saw | centre comes to rest at **477** (317) | visible part 348–431, about 150 wide (402–554 with the blades) | half wheel standing out of the floor, curved blades, turning with a picture loop of 0.50 s, terrain colour |

```
   160   254       416                                            1026  1215       1440
240 ########################################################################################
    ##>>>         .                                [6: ceiling ->\ ][12: ceiling ->\ ]  <== 750 px/s
    ##>>         (o) Nib stays at this x                    842 /12 back up \ 6 to floor
    ##>>>       _/|_                                [blk]
431 ########################################################################################
      claws   saw rests at 477 (from +17.7 s)
```

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R41-2-1** | **Nothing moves until the first press** | first press of jump | before it Nib stands (10.3 s in life 1, 0.9 s in life 2), only the claws wave. The press gives a **hop of 14 px (feet 17), 0.20–0.24 s**, not a flip, the same for 67, 99, 100 and 167 ms of holding; from then on he shows the running pose and the clock starts | 4 of 4 lives: 27.556, 44.766, 65.735, 79.952 |
| **R41-2-2** | **The world runs, he does not** | clock | Nib's x stays 415.3–416.0 for as long as nothing touches him; everything else moves left, blocks at **750 px/s** (mean of 47 tracks 749.9; 746–760) | all lives |
| **R41-2-3** | **Fixed film by time** | first press | block n has its left edge at x 1440 at **+0.25 s + (n − 1) × 1.000 s** (life by life +0.260, +0.263, +0.245, +0.245). The same in every life, whatever he does; it even runs on after his death (life 1: no. 15 passed the empty room at 41.8–43.4) | 12 + 13 + 12 + 13 block passages, see prediction |
| **R41-2-4** | **Jump = gravity turns over** | press, on the floor or on the ceiling | he goes the whole way over, his picture is upside down from the first frame; holding does not matter (99–369 ms the same). About 3000 px/s² (2800–3400 fit equally well) up to **600 px/s**; touches the other side **0.33–0.37 s** after the press seen (42 flips measured) | all 44 flips; one ended in the claws before he was over |
| **R41-2-5** | **Blocks shove, they do not kill** | block's left edge at his side | he is carried left with 750 px/s (his centre 2–3 px right of the block's left edge in the same picture) until he is above / below the block; then he stands at the new x **for good** | life 1: 415 → 367 (34.17–34.27); life 2: 415 → 404 (57.4); life 4: 415 → 370 (92.55–92.62) |
| **R41-2-6** | **Claws kill** | carried into them | dead at Nib x between 256 and 230 (life 1), 243 and 224 (life 3), i.e. when he is about in the tips | 40.42, 78.60 |
| **R41-2-7** | **No. 6 changes sides** | its left edge at x ≈ **1026** (+0.55 s after its own entry), 0.8 s before it reaches him | low block comes on the ceiling and slides down to the floor with 750 px/s as well (so on a 45° line), 143 px in 0.19 s, arrives at x ≈ 883, stays on the floor. Not set off by Nib | 4 of 4 lives |
| **R41-2-8** | **No. 12 changes sides and changes back** | left edge ≈ **1215** (+0.30 s after entry), back at ≈ **842** (+0.80 s) | tall block: ceiling → floor in 0.13 s, 0.37 s on the floor, floor → ceiling in 0.13 s, at the ceiling again at x ≈ 746 = **0.43 s before it reaches him** | 4 of 4 (Nib at 367 in life 1, 415 in the others: the same places) |
| **R41-2-9** | **No. 15 grows a ghost on the ceiling** | left edge ≈ **1026** (+0.55 s after entry) | low block on the floor; straight above it a second 48 × 48 grows out of the ceiling with 300 px/s (0.16 s). The ceiling one is **not solid**: Nib on the ceiling goes through it, drawn in front of it, x unchanged | life 2 (60.41–60.51, x 404 → 404), life 4 (95.60–95.70, x 370 → 370); also came in life 1 with nobody there |
| **R41-2-10** | **The door comes on the floor and turns over** | clock | centre at 1440 at +16.30…16.32, **680 px/s** (675–686, a little slower than the blocks). From left edge ≈ 1090 (+16.80) it shrinks to a point in the middle of the corridor and grows again upside down, full size on the ceiling at left edge ≈ 905 (**+17.06**), 0.25 s in all, x speed unchanged | life 2, life 4 |
| **R41-2-11** | **A saw wheel comes along the floor from behind** | clock, first tip out of the claws at **+17.14 … +17.18** | centre moves right at **450 px/s** (438, 451), arrives at 477 at **+17.69** and stays there turning. Kills | life 2 (killed him at 62.16, saw centre 328–346, Nib x 404 on the floor); life 4 |
| **R41-2-12** | **The door comes to him** | Nib on the ceiling | he is in when the door's centre is 11 px right of him or nearer (last seen at 381 against 370, gone in the next picture); it shuts while it goes on to its place at x 200–248 in the claws, where it stops. An unused door stops there too, open (life 2) | 97.815 → 97.852 |
| **R41-2-13** | **New life by pressing jump** | press ≥ about 0.9 s after death | room is reset 0.13 s after the press (3 of 3), Nib whole 0.27–0.30 s later. A press 0.13 s after death did nothing (62.31) | 43.396 → 43.529; 64.934 → 65.068; 79.488 → 79.619 |

Left and Right were never pressed. No block gives a sign before it changes sides.

### The sequence (every life the same)

Distance in px = how far apart the left edges are (750 px/s × time). "At him" = left edge at x 423, he being at 415.

| No. | Entry (left edge at 1440) | At him | Distance to the one before | Comes on | At him it is on | Size | What the player has to do |
|---|---|---|---|---|---|---|---|
| 1 | +0.25 | +1.61 | – | floor | floor | 48 × 48 | flip up |
| 2 | +1.25 | +2.61 | 750 | ceiling | ceiling | 48 × 48 | flip down |
| 3 | +2.25 | +3.61 | 750 | floor | floor | 48 × 48 | flip up |
| 4 | +3.25 | +4.61 | 750 | ceiling | ceiling | 48 × 48 | flip down |
| 5 | +4.25 | +5.61 | 750 | floor | floor | 48 × 48 | flip up |
| **6** | +5.25 | +6.61 | 750 | **ceiling** | **floor** | 48 × 48 | **stay** on the ceiling |
| 7 | +6.25 | +7.61 | 750 | floor | floor | 48 × **96** | stay on the ceiling |
| 8 | +7.25 | +8.61 | 750 | ceiling | ceiling | 48 × 96 | flip down |
| 9 | +8.25 | +9.61 | 750 | floor | floor | 48 × 96 | flip up |
| 10 | +9.25 | +10.61 | 750 | ceiling | ceiling | 48 × 96 | flip down |
| 11 | +10.25 | +11.61 | 750 | floor | floor | 48 × 96 | flip up |
| **12** | +11.25 | +12.61 | 750 | **ceiling, then floor** | **ceiling** | 48 × 96 | flip down as usual |
| (13, 14) | – | – | – | nothing: 3.0 s of rest | | | |
| **15** | +14.25 | +15.61 | **2250** | floor, then floor **and ceiling (ghost)** | both | 2 × 48 × 48, 95 px free between | flip up as usual, go through the ghost |
| **Door** | +16.27 (left edge) | in at **+17.88** (Nib x 370) | about 2 s after no. 15 | floor | **ceiling** | 48 × 46 | stay on the ceiling |
| **Saw** | tip out of the claws +17.16 | at 477 +17.69 | – | floor, from the **left** | floor | ⌀ about 150, half | stay on the ceiling |

### How early he has to flip

Lead = time from the press to "at him". All flips of the four lives:

| No. | life 1 | life 2 | life 3 | life 4 |
|---|---|---|---|---|
| 1 | **175 ms** | 708 | 428 | 331 |
| 2 | 372 | 622 | 627 | 496 |
| 3 | 637 | 653 | 824 | 692 |
| 4 | 600 | 685 | 588 | 691 |
| 5 | 565 | 680 | 351 | 654 |
| 6 | had flipped down (529 ms before), **back up 61 ms: lost 48 px** | stays | stays | stays |
| 7 | stays | stays | stays | stays |
| 8 | 939 | 475 | 612 | 681 |
| 9 | 870 | 638 | 759 | 812 |
| 10 | 566 | 537 | 690 | 611 |
| 11 | 731 | 632 | 620 | 740 |
| 12 | none, stays on the ceiling: **dead** | **263: lost 11 px** | **15: dead** | **236: lost 45 px** |
| 15 | dead | 488 | dead | 590 |

So a low block needs ≤ 175 ms without loss, a tall one more than 263 ms. Reckoned from the flip law: low about 0.16–0.17 s, tall about 0.27–0.29 s; and he may leave a side again as soon as the block there has passed (its right edge left of him, 0.08 s after "at him"; done at 59 ms in life 1 no. 8). Window for each flip therefore about 0.75 s with low and 0.65 s with tall blocks.
Room for mistakes: 415 → about 250 = **165 px = 0.22 s** of shoving in all.

### Nib's movement compared with the usual

| | measured | usual |
|---|---|---|
| walk | none, he runs on the spot at x 415.7 | 244 px/s |
| jump | first press only: 14 px, 0.20–0.24 s | 57 px, 0.42 s |
| flip | 192 px corridor, 152 px of his own way, 0.33–0.37 s from the press seen, top speed 600 px/s | fall limit 600: the same; gravity 3000 ± 300 against 2400 (fit not sharp) |
| in the air | see UNKNOWN | |

### Attempts

| # | Appears | First press | Burst | Killed by | How |
|---|---|---|---|---|---|
| 1 | 17.25 | 27.556 | 40.42 (+12.9) | **no. 12 into the claws** | flips down for no. 6, which comes down too: flips back late, 48 px lost; from no. 7 on fine; sees no. 12 go to the floor and stays on the ceiling: carried from 367 into the claws |
| 2 | 43.83 | 44.766 | 62.16 (+17.4) | **saw** | stays up for no. 6; no. 12 almost too late (11 px lost); through the ghost; flips **down** at 60.37 to meet the door on the floor; the door turns over, the saw takes him from behind |
| 3 | 65.37 | 65.735 | 78.60 (+12.9) | **no. 12 into the claws** | as life 1, presses when it touches him (15 ms): carried all the way while falling |
| **4** | 79.89 | 79.952 | – | **cleared 97.85 (+17.9)** | below |

### Winning route (life 4; presses, s after the first one)

| Time | + | Input | Nib | What happens |
|---|---|---|---|---|
| 79.952 | 0 | Jump | hop | film starts |
| 80.152 | 0.20 | Jump | – | in the last frame of the hop: **no effect** |
| 81.223 | 1.27 | Jump | up | over no. 1 |
| 82.059 | 2.11 | Jump | down | under no. 2 |
| 82.862 | 2.91 | Jump | up | no. 3 |
| 83.863 | 3.91 | Jump | down | no. 4 |
| 84.900 | 4.95 | Jump | up | no. 5; stays for no. 6 (which comes down) and no. 7 |
| 87.874 | 7.92 | Jump | down | no. 8 |
| 88.742 | 8.79 | Jump | up | no. 9 |
| 89.943 | 9.99 | Jump | down | no. 10 |
| 90.815 | 10.86 | Jump | up | no. 11 |
| 92.318 | 12.37 | Jump | down | waits until no. 12 is back on the ceiling: 0.03 s late, shoved 415 → 370 |
| 95.026 | 15.07 | Jump | up | over no. 15, through its ghost at 95.6 |
| 97.82–97.85 | 17.88 | none | in the door | door comes along the ceiling, saw stands below at 477 |

13 presses, 11 flips. He really entered the door: his picture goes from the door at 97.852, the door shuts, black, then the advertisement; no Skip.

### Observation versus inference

- **Solid:** geometry, the sequence, speeds, all three changing blocks, the ghost on the ceiling, claws, door, saw, the first press starting it, deaths.
- **Checked by prediction:** left edge = 1440 − 750 × (t − t0 − (n − 1) × 1.000) with one t0 per life for the whole life: 2162 positions, median error 2.2 / 2.3 / 2.6 / 4.2 px, max 9 / 9 / 8 / 13 px, no block missing and none extra. Heights of all blocks from x alone (1026, 1215, 842 as given): 1918 positions, median 1 px, 95 % ≤ 2 px, max 7.6 px (no. 12). Saw at the same + time in both lives: within about 7 px.
- **Inferred:** "by time" and "by distance run" cannot be told apart, as the speed never changes. The places 1026 / 1215 / 842 may as well be 0.55 / 0.30 / 0.80 s after entry. Door and saw may be tied to each other instead of to the clock (the saw's tip shows 0.1 s after the door is on the ceiling). Flip gravity 3000. Windows.

### UNKNOWN

- What Left and Right do (never pressed), and whether they would start the film.
- Whether he can flip in the air: no press fell into a flip. The only early press (80.152, just landing from the hop) did nothing.
- Whether the **floor** block of no. 15 is solid: nobody touched it (Nib was on the ceiling both times).
- Whether the top of a block carries him, and what happens if a block changing sides (no. 6, no. 12) comes down on him or presses him against the floor.
- What happens after the door is missed with Nib on the floor and alive (cannot be: the saw's place covers x 402–554, and it sweeps everything left of that); whether the door can be entered on the floor side before it turns (it turns 650 px away from him).
- Where the saw starts (it comes out of the claws; its centre was left of 220 before +17.13) and its exact killing area.
- Whether anything comes after +18 s if he does not enter.

---

## S3 (one low corridor of 13 cells, Nib runs by himself, the jump button only turns him round, a real door that changes sides): cleared by the owner through the door (runs `l41_s3a` = b11_p1_r01_c02 141.5–240.0 s, `l41_s3b` = b11_p1_r01_c03 0–63 s)

Times: **a**xxx = seconds of c02, **b**xx = seconds of c03 (b0 = a241.697). First input a150.38. **16 lives, 15 deaths, 1 clear**: in the door at **b42.87** (door shuts b42.9–43.4, gone b43.6, advertisement from b44.48). Clearing life b21.96 → b42.87 = 20.9 s.
Units: ≈ 33 ms between samples, screen px of the 1600 × 720 capture (edges ± 1.5, Nib ± 3), play px = screen px − 160 (in brackets). "x" of Nib = centre of mass of his black shape. "+t" = seconds after the event named.
Recording holes: **a240.00 → b0.08 (1.78 s, between the two chunks, in the middle of life 12)**, and short ones during play a170.78–171.21, a177.13–177.48 (death 5), a205.60–205.83, b6.16–6.31, b13.98–14.18, b32.21–32.59. "Skip >>" on offer from the 5th death; never used.

**In one breath:** the corridor is hardly higher than he is and there is no jumping: he runs by himself at the usual speed and the jump button turns him round on the spot. The door is at the right end. Near it, teeth come up in front of it and grow towards him cell by cell, so he must turn and run; at the left end a button rises that must NOT be stepped on (it brings teeth down from the whole ceiling). Then everything goes; half a second later teeth grow in from both ends, one cell a second, until only two cells in the middle are free, and he has to turn to and fro there until they go back. The next time he runs to the door it slides into the wall and comes out at the left end. On the way to it teeth grow out from there, so he must turn again and run back to the right, where this time the button at the end is the right thing: it takes all teeth away. Then he runs left for good, with a half saw behind him that is a little faster than he is, into the door.

### Geometry (screen px; play px in brackets)

| Element | x | y | Notes |
|---|---|---|---|
| Corridor | 488–1112 (328–952) | 240–288 | 624 × 48 = **13 cells of 48**; everything else solid terrain, nothing else in the room |
| Spawn | 511–516 (351–356), centre of the first cell | feet 288 | stands still until the first key |
| Nib at the walls | 501 left, 1102 right | | runs on the spot there until he is turned |
| Door, right | cell 1064–1112 (904–952), light part 1071–1106 | 245–288 | real; **nobody ever got into it here** |
| Door, left | cell 488–536 (328–376), light part 494–529 | 245–288 | the one he leaves by |
| Teeth | rows of whole cells, 3 teeth per cell, 16 wide, 14–16 high, terrain colour | floor 272–288 | come up within 1–2 frames (≤ 0.07 s) |
| Teeth of the ceiling | 488–1064, whole corridor except the door cell | 240–254 | only R41-3-5 |
| Button, left | 497–526 (337–366), 29 wide, 17 high, pressed 6 high | 271–288 | looks like the usual nub |
| Button, right | 1074–1103 (914–943), the same (mirror image) | | |
| Half saw | about 72 across, centre on the floor line, 37 stand out | 251–288 | 11 px free under the ceiling: no way over it |

```
488  536  584  632  680  728  776  824  872  920  968 1016 1064 1112
 |S/DL|    |    |    |    |    |    |    |    |    |    | DR |     S spawn, DL / DR door left / right
 |BtnL|                                  916 = line      |BtnR|     1003-1007 = line of the door
phase 1, right row grows left:      6<-- 5<-- 4<-- 3<-- 2<-- 1      0.25 s a cell
phase 2, both grow inwards: 1->2->3->4->5 |  free   | 5<-4<-3<-2<-1  1 s a cell, free at the end 728-824
phase 4, left row grows right:  1->2->3->4->5->6->7->8->9->10->11    0.25 s a cell
```

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R41-3-1** | **He runs by himself** | the **first key of a life, any key** (Right, Left and Jump all did it) | he sets off to the right at 244 px/s and never stops except at a wall. The world does not move | first key Right a150.38, a154.27; Left a158.58 (runs right all the same); Jump in 10 lives. For the other three see "Odd" |
| **R41-3-2** | **Jump = turn round** | each press | he turns at once (within 1–2 frames), full speed the other way, no sliding, no hop: head and feet stay on 246–249 / 280–289 in all 3400 frames. One turn per press, holding (up to 0.24 s) does nothing more. Works from a wall too | 141 turns while running; 7 presses without effect, see "Odd" |
| **R41-3-3** | **Left / Right do nothing** while he runs | — | Left held 0.20 and 0.40 s while running right, Right held 0.33 s running right, Right and Left at the left wall: no change | a155.68, a158.58, a159.55, a161.09, a162.09. Never tried: a key held against him for longer, and on the way back in the open |
| **R41-3-4** | **Phase 1: teeth in front of the door, growing** | x ≈ **916** going right (furthest without: 907; two lives turned at about 918–921 and still set it off); teeth seen ≈ 0.05 s later, when he is at 930–939 if he runs on | **a script by time from there, wherever he is**: cell 1016–1064 at 0, then 968 at +0.25, 920 at +0.5, 872 at +0.75, 824 at +1.0, 776 at +1.25; all stay; **left button up at +1.22**; teeth and button **gone at +1.92** | 16 of 16 lives; +1.92 in all 6 that lived so long (1.90–1.95) |
| **R41-3-5** | **The left button is a trap** | he steps on it: x between 553 and 545 going left | goes down at once; **0.10 s** later teeth hang from the whole ceiling: dead wherever he is | lives 3 and 6 (0.094, 0.100 s). Life 6 had already turned back and died at 568. Turned at 558 (b25.59): nothing |
| **R41-3-6** | **Phase 2: teeth from both ends** | time only: **+2.49** after the start of phase 1 (0.57 s after it went) | first cell at each end at +2.49 (488–536 and 1016–1064), one more cell at each side at +3.49, +4.49, +5.49, +6.49; free between them 480 → 384 → 288 → 192 → **96 px (728–824)** for **0.43 s**; then back again one cell per 0.1 s: +6.92, 7.02, 7.12, 7.22, gone at **+7.32** | lives 7, 9, 12, 13, 16; same times ± 0.03 |
| **R41-3-7** | then quiet | — | nothing between +7.32 and the door line (2.0, 4.8 and 3.2 s seen) | lives 9, 12, 16 |
| **R41-3-8** | **The door runs away** | first x ≈ **1005** (1003.9 not yet, 1006.8 begins) going right, after phase 2 | slides right into the wall at ≈ 180 px/s (gone after 0.27 s), comes out of the left wall 0.54–0.57 s after it began, stands at the left after **0.80 s** in all. Once per life | a210.996, a237.93, b34.63 (3 of 3). Turned at 1004 first (b33.53): stays. Later passes with the door on the left: nothing |
| **R41-3-9** | **Phase 4: teeth out of the left end** | x ≈ **676–685** going left (first teeth seen at 676 and 668), door on the left | cell 536–584 at 0, then one more to the right every **0.25 s** (632, 680, 728, 776, 824, 872, 920, 968 …, 192 px/s), **does not stop by itself**: in life 12 on to the right wall (11 cells); **right button up at +0.70** | lives 9, 12, 16; steps in life 16: 0.24, 0.50, 0.74, 1.00, 1.24, 1.50, 1.74 |
| **R41-3-10** | **The right button is the way out** | he steps on it: x between 1048 and 1057 going right | goes down, **all teeth gone in the next frame**, no teeth from the ceiling; it stays down | b39.91, life 16 only |
| **R41-3-11** | **Half saw behind him** | after the right button; ≈ 1.0 s after it was pressed **or** he runs left past ≈ 1020: cannot be told apart | comes up out of the floor at centre ≈ 1085 (first seen b40.98, full height b41.38–41.41), then runs left at **300 px/s** (centre 1013 at b41.65, 653 at b42.85), stops at the door, centre 560, b43.18 | life 16 only |
| **R41-3-12** | **The door lets him in** | left door, x ≈ 543 going left | he is in, door shuts with teeth, gone 0.7 s later | b42.87 |
| **R41-3-13** | Teeth kill | touch | running into a row: when his centre is 0–6 px past its edge. A cell that comes up under him kills at once | 13 deaths |

No trap gives a sign beforehand.

**Checked against all lives by prediction:** the script of phases 1 and 2 with the times above, from the first frame with teeth only: 1364 frames in 16 lives, 47 differ, **every one within 45 ms of a change** (the grid is 33 ms). Nib's x from the presses of Jump alone (± 244 px/s, walls at 501 and 1102, nothing else): 10 lives, whole lives of up to 21 s without correction, median error 0.4–10 px, max 45 px (adds up from the 33 ms grid): there is no other turn and nothing else slows him.

### The laps of the clearing life (life 16, b21.96 → b42.87)

| Lap | Time | Direction, x | What he does | What happens |
|---|---|---|---|---|
| 1 | b21.98–24.10 | right 516 → 921 (with a turn at 564 and back at 522 on the way) | **Jump at 914** | phase 1 starts b24.14, he has turned already |
| 2 | b24.10–25.62 | left 921 → 553 | **Jump at 558** | teeth follow him, 776 is the last cell; button up b25.36; not stepped on |
| 3 | b25.62–26.63 | right 553 → 802 | **Jump at 795** | all gone b26.06; phase 2 starts b26.63 |
| 4 | b26.63–31.4 | to and fro, turns at 725, 775, 684, 727, 594, 818, 765, 808, 765, 809, 765, 801, 766, 802, 766 | a press every 0.2 s once it is narrow | cells at b27.63, 28.63, 29.63, 30.63; back b31.07; gone b31.44 |
| 5 | b31.5–34.86 | turns at 793, 750, 793, 689, **1004**, 878, then right to 1050 | Jump at 1044 | **door leaves b34.63** (x 1012), out at the left b35.17–35.43 |
| 6 | b34.86–36.2 | left 1050 → 703 | Jump at 709: back again (not needed), Jump at 914 | nothing (703 is short of the line) |
| 7 | b37.1–38.24 | left 921 → 650 | **Jump at 656** | teeth from the left end b38.14 |
| 8 | b38.24–40.51 | right 650 → 1102 | runs on to the wall, 0.4 s there | right button up b38.84, **pressed b39.91**: all teeth gone |
| 9 | b40.51–42.87 | left 1102 → 543 | **Jump** at the wall, then nothing | half saw up b40.98, runs after him; **in the door b42.87** |

### Attempts

| # | First key | Phase 1 starts | Dead | At x | By |
|---|---|---|---|---|---|
| 1 | a150.38 (Right) | a152.05 | a152.32 | ≈ 990 | 2nd cell of phase 1 comes up under him; he only held Right |
| 2 | a154.27 (Right) | a155.94 | a156.20 | ≈ 988 | the same; tried Left |
| 3 | a158.58 (Left) | a164.16 | a165.93 | 520 | finds the turn (a159.85); **left button, ceiling teeth** |
| 4 | a170.15 | a171.88 | a173.47 | 775 | turns back at 693, runs into cell 776 before phase 1 goes |
| 5 | a175.26 | a177.00 | a177.1–177.48 | ≈ 980 | 2nd cell, no turn |
| 6 | a178.70 | a181.31 | a183.33 | 566 | left button; had turned at 545, too late |
| 7 | a184.71 | a186.42 | a193.23 | 830 | phase 2 at its narrowest, right row (824) |
| 8 | a194.77 | a196.51 | a197.74 | 811 | turned right too early: cell 776 comes up under him |
| 9 | a199.12 | a201.70 | a214.16 | 607 | phase 4: 2nd cell comes up under him, did not turn |
| 10 | at the spawn a215.5 | a217.55 | a217.80 | 992 | 2nd cell of phase 1; five presses without effect, see "Odd" |
| 11 | at the spawn a219.3 | a221.67 | a221.93 | 994 | the same, one press without effect |
| 12 | a223.28 | a225.78 | b1.14 | 965 | phase 4: turned at 1004, 953 and 1004 instead of running on to the button; the row caught up (cell 920–968) |
| 13 | b3.55 | b5.26 | b11.96 | 728 | phase 2 at its narrowest, left row (728) |
| 14 | at the spawn b13.4 | b15.85 | b16.11 | 994 | 2nd cell of phase 1, one press without effect |
| 15 | b17.59 | b20.36 | b20.62 | 972 | turned at 984, too late: 2nd cell under him |
| **16** | b21.96 | b24.14 | — | | **cleared b42.87** |

Respawn 1.2–3.3 s after the death (the player presses retry); everything is reset, door at the right.

### Windows (reckoned from the numbers above)

- Phase 1: after the line at 916 he has ≈ 0.25 s before cell 968–1016 comes; he must have turned and be left of 968 by then: press at x ≲ 960 (962 lived in life 6, 967 in life 13; 984 died).
- Way back: he makes 244 px/s, the row 192 px/s, so he gets away. The button comes up at +1.22; he must turn before 553 and not be right of 776 before +1.92.
- Phase 2 at its narrowest: 96 px for 0.43 s = 0.39 s per crossing: 1–2 turns are enough, he made 3.
- Phase 4: turn within ≈ 0.2 s after the first cell (right of 632 when the 2nd comes), then run without turning: 1057 is reached 1.6–1.9 s after the start, the row would be at 872–920.
- Saw: when it started to run it was about 150 px behind him (edge to centre), at the door 74 px. It gains 56 px/s, so ≈ 1 s of slack at the start.

### Odd (seen, not explained)

In **lives 10, 11 and 14 the press of Jump stopped working** after two turns (7 presses, at 544, 593, 641, 893, 942; 915; 967: the button lights up, he runs on) and he died of it. These are exactly the three lives in which Jump was held down while he was being put together again at the spawn, so that he started by himself; in the other 13 lives every press worked. Looks like a fault of the original game's input, not a trap. **Suggestion: do not copy.**

### The end: was it the door or Skip?

The door. b42.82 he is at 550, b42.85 at 543 in front of the open door, b42.88 he is gone, the door shuts with its teeth (b42.9–43.4) and sinks (b43.45–43.6), no key is pressed (last one b40.51). The empty room stays (saw at 560, right button down, no door, no Nib) until the advertisement at b44.48. The frame at b59.5 after it shows **the same empty room**, HUD still on square 3; then the AD-FREE offer (from b60.96) and the change to stage 4 (b76.6 in the overview). Nothing points to Skip: the door had already taken him in and shut.

### Observation versus inference

- **Solid:** geometry; turn on Jump; no jump; phase 1 and 2 by time from one line; door line; the left button kills, the right one frees (one life); order of everything.
- **Inferred:** the exact lines (916, ≈ 1005, 676–685) assume the ≈ 0.05 s between line and first sight; phase 4's start in life 12 lies in the recording hole and is reckoned back from its steps (≈ a240.74).
- **One life only:** right button and saw.

### UNKNOWN

- What sets off the saw (time since the button, or his place), whether it comes if he does not turn, and that it kills (nobody touched it; its look says so).
- What the right-hand door does if he reached it in time (impossible with the teeth as they are), and whether it would also move if he crossed 1005 for the first time during phases 1–2.
- Whether phase 4 would ever stop without the button.
- What Left / Right do when held against his direction for longer than 0.4 s.
- Whether pressing the left button would also change the later phases (both lives died of it at once).
- Whether the left button comes up a second time later: not seen in lives 9, 12, 16 after phase 1.

---

## S4 (two rooms, one above and one below a thin slab; Nib runs by himself, the jump button puts him on the other side of the slab): cleared by the owner through the door (recording `l41_s4`, cut from `b11_p1_r01_c03`)

Times are seconds of b11_p1_r01_c03. Room on screen at 76.65, first key 77.72, first step 78.85. **5 lives, 4 deaths, 1 clear**, in the door at **129.68** (door shut and gone 130.25–130.35, picture still from 130.98, black at 131.3, then an advertisement). Clearing life 113.70 → 129.68 = **16.0 s**, 14 presses of Jump.
Units: about 33 ms between samples, screen px of the 1600 × 720 capture (edges ± 1.5, Nib ± 3), play px = screen px − 160. "x" of Nib = centre of mass of his black shape. **T** = on the top of the slab (upper room), **B** = under it (lower room, he hangs upside down). A "leg" = one run from one end to the other.
Recording holes > 0.09 s: 76.13–76.54, 84.12–84.50, 91.00–91.27, 98.12–98.39, 105.24–105.54, 105.61–105.74, 112.42–112.76, **126.44–126.64**, 126.71–126.81, 130.98–131.17. "Skip >>" on offer from 112.32 (after the 4th death); never used.

**In one breath:** he runs to and fro along a slab, turning by himself near each wall, and cannot be stopped or turned; the only thing the player can do is to flip him through the slab with Jump, and he runs on in the same direction on the other side. Every time he turns, everything on the slab changes: first one tooth on top; then teeth top–bottom–top; then the same three places with rows of three, where the last row jumps to the other side of the slab just before he gets there (so the learnt rhythm "flip, flip, flip" kills); then no teeth but two saws coming towards him, one on top and one below behind it, slow at first and then suddenly 2.7 × as fast; then a door that rises in the upper room, waits 0.2 s and runs away from him, slower than he is, so that he catches it if he is on top.

### Geometry (screen px; play px in brackets)

| Element | x | y | Notes |
|---|---|---|---|
| Rooms | 345–1255 (185–1095) | upper: above 289 up to the picture edge; lower: 337 down to the picture edge | side walls only; no ceiling or floor in the picture |
| **Slab** | whole width | **289–337** | 48 thick, terrain colour |
| Middle | 800 (640) | | everything is symmetrical about it |
| Spawn | 1184–1187 (1024–1027), on T | feet 289 | stands still there until Left or Right |
| **Turning places** | **395 ± 2** and **1205 ± 2** (235, 1045) | T or B | 50 px before the wall; 405 px from the middle |
| Teeth places | centres **560, 800, 1040** (400, 640, 880) | T: 273–289, B: 337–353 | 240 px apart |
| Single tooth | 791–808 (16 wide) | 16 high | terrain colour |
| Row of three | 536–584, 776–824, 1016–1064 (48 wide) | 16 high | |
| Saws | about 49 across, with small teeth and a hole in the middle | T: stick 28 px out above the slab; B: 23 px out below it | terrain colour; most of the disc is out on one side, the lower part is hidden in the slab |
| Door | 48 × 48 with frame, rises at centre **992** (832), x 968–1017 | 241–289 (T) | light grey, dark red frame |

```
      345 395        560        800        1040       1205 1255
 leg1  |  <----------------------^---------------(start 1184) |   T
       |======================================================|
 leg2  |  -------->   ^                      ^           -->  |   T
       |======================================================|
       |                          v                           |   B
 leg3  |  <--------  ^^^ (goes)             ^^^  <----------  |   T
       |======================================================|
       |             vvv (comes at x 747) vvv                 |   B
 leg4  |  -------->                         <<< saw 1 (T)     |
       |======================================================|
       |                                       <<< saw 2 (B)  |   240 px behind saw 1
 leg5  |            <-- door runs left  [door 992]   <------  |   T
```

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R41-4-1** | **He runs by himself** | first Left **or** Right; Jump does nothing before that (2, 4 and 1 presses while he stood there in lives 1, 4, 5) | always starts to the **left**, also with Right (life 2). Speed **244 px/s** (240–250, more than 30 runs) on both sides, both ways, the whole stage: no change by time or trap. HE moves, the world stands still | Left: 78.86, 104.17, 113.73; Right: 82.35; life 3: starts at 91.15 in a recording hole, key not seen |
| **R41-4-1a** | Left and Right do nothing once he runs | — | Right pressed at 79.96–80.06, 0.4 s before death 1: x goes on at 244 px/s | one try only |
| **R41-4-2** | **He turns by himself** near the walls | x ≈ 395 going left, ≈ 1205 going right, on T and on B | turns at once at full speed, no pause | left 85.74, 94.57, 107.42, 117.24, 124.01; right 89.20, 97.83, 110.69, 120.50, 127.28 |
| **R41-4-3** | **Jump = to the other side of the slab** | key down, anywhere, T→B and B→T | he does not go through visibly: he shrinks on the spot to nothing (0.07 s), begins to grow again, and at **0.13 s** after the press is there full size on the other side, upside down when below. He runs on all the time in the same direction; it costs him about 4 px (one game frame). One press = one flip however long it is held (held 0.07 to at least 0.40 s: always one). No jump in the usual sense, no height, no flight. Shortest seen between two flips 0.27 s | 35 flips; first full frame at +0.132 to +0.136 s in all 34 whose key-down is seen |
| **R41-4-3a** | A turn that falls into a flip counts twice | he passes 395 during the 0.1 s | he comes out still going to the wall, and turns (again) at 395. The teeth change only once. Net effect: 0.1–0.2 s later at the next obstacle | 85.57 (life 2), 117.04 (life 5), 2 of 2 |
| **R41-4-4** | **Leg 1:** one tooth **T 800** | there from the start | stands still | 5 of 5 lives |
| **R41-4-5** | **Everything changes when he turns** | the moment of turning (first frame of sinking at x 397–407 on the left, 1202–1205 on the right) | old teeth sink in ≈ 0.05 s, new ones come out in the next ≈ 0.08 s: complete 0.13 s after the start. He is then ≈ 25 px from the turning place, at least 125 px from any tooth. No sign beforehand | 5 left turns, 5 right turns |
| **R41-4-6** | **Leg 2** (to the right): singles **T 560, B 800, T 1040** | 1st left turn | stand still | lives 2, 3, 4, 5 |
| **R41-4-7** | **Leg 3** (to the left): rows of three **T 1040, B 800, T 560** | 1st right turn | same places, each 48 wide | lives 2, 3, 4, 5 |
| **R41-4-8** | **The last row changes sides** | he passes x ≈ **747** (between 751 and 744) going left | the row T 560 sinks and comes out at **B 560** at the same time, complete in 0.10 s; he is then at 719, 135 px from its edge. The other two rows stay | 99.81 (life 3), 122.45 (life 5): 2 of 2, frame for frame the same; both times he was on T |
| **R41-4-9** | **Leg 4** (to the right): **saw 1** on T | 2nd left turn: all teeth go, the saw comes out of the right wall in the same 0.05 s | centre 1280 (in the wall) at 123.97, moves left at **178 px/s** | life 5 only |
| **R41-4-10** | **Saw 2** on B, **240 px behind** saw 1 | first seen 125.374, 1.4 s after saw 1; he is at x 733, saw 1 at 1033. It fits a start from the same place 1280 when saw 1 has gone 240 px (125.33) | the same speed as saw 1 at every moment | life 5 only |
| **R41-4-11** | **Both saws suddenly speed up** | 125.45, together: he at x ≈ 752, saw 1 at ≈ 1018, saw 2 at ≈ 1258; 1.48 s after saw 1 set off | 178 → **479 px/s** at once, then steady across the whole room and into the left wall (saw 1 gone 126.90, saw 2 gone 127.40) | life 5 only |
| **R41-4-12** | **Leg 5** (to the left): **the door rises in the upper room** | 2nd right turn (127.27, he was on B) | at centre 992, 213 px in front of him; out in ≈ 0.14 s | life 5 only |
| **R41-4-13** | **The door runs away** | 0.22 s after it began to rise (127.49) | to the left at **180 px/s**, steady over 490 px (max. deviation 2 px). He is 64 px/s faster. It does not stop or change when he comes near | life 5 only |
| **R41-4-14** | **He enters it from the side, running** | T; his centre at the door's right edge (633 at 129.649 with the door 580–628; gone at 129.683) | teeth come down in the door and his grey shape is seen in it; it carries him on at 180 px/s for 0.55 s, sinks into the slab at centre 495 (130.25–130.35) | the clear |
| **R41-4-15** | A **third saw** on T | first seen at the left wall at 130.29, while the door sinks | runs to the right at ≈ **465 px/s** over the place where the door was; the picture stops with it at 640 (130.98). Without effect, the stage is already won | life 5 only |
| **R41-4-16** | Teeth kill | touch | he bursts when his centre is 0–8 px from the edge of a row of three, 5–17 px from the single tooth (last frame alive to first frame dead: T 800 single 825–813, edge 808; T 1040: 1063–1071 and 1057–1065, edge 1064; B 560: 577–585, edge 584). Saws: nobody was hit | 4 deaths |
| **R41-4-17** | Everything resets | death | 1.0–1.5 s after the burst the room is as at the start and he is put together at 1184–1187 on T in 0.3 s; he stands until Left or Right | 4 of 4 |

### What each leg asks for (sequence, the same in every life)

| Leg | Direction | From – to | Teeth / things (side, x) | Where he must be | Set off by | Seen in lives |
|---|---|---|---|---|---|---|
| 1 | left | 1184 → 395 | T 800 (1) | B at 800 | start | 1–5 |
| 2 | right | 395 → 1205 | T 560 (1), B 800 (1), T 1040 (1) | B, T, B | 1st left turn | 2–5 |
| 3 | left | 1205 → 395 | T 1040 (3), B 800 (3), **T 560 (3) → B 560 (3)** | B, T, **T** | 1st right turn; the change at x 747 | 2–5 (change: 3, 5) |
| 4 | right | 395 → 1205 | saw 1 T, saw 2 B 240 px behind | B until saw 1 is past, then T before saw 2 | 2nd left turn; speed-up see R41-4-11 | 5 |
| 5 | left | 1205 → door | door T from 992, runs left | **T** | 2nd right turn | 5 |

A leg of 810 px takes 3.32 s. Distance between two obstacles in legs 2 and 3: 240 px = 0.98 s.

**Meeting the saws (life 5):** he and saw 1 are at the same x at 125.82 (x 843), he and saw 2 at 126.15 (x 925): **0.33 s** between them, for a flip of 0.13 s. The owner pressed at 126.007, saw 2 then 103 px in front of him, and was full size on T at 126.142, 3 px from its centre.

### Nib's movement compared with the usual

| | measured | usual |
|---|---|---|
| run | 244 px/s, by himself, no start-up, no stopping | 244, on the keys |
| turning | by himself at 395 / 1205 | by the keys |
| jump | none: Jump flips him to the other side of the slab in 0.13 s | rise 57 in 0.23 s |
| on B | upside down, feet at 337, same speed; Jump brings him back up | |

After each flip his shape is also shifted by a fixed amount: in lives 3, 4, 5 +8 px to the right whichever way he goes, in life 2 about −4 px. Cause unknown (life 2 is the only one started with Right); without meaning for the play.

### Attempts

| # | Appears | Starts | Death | Killed by | How far, how |
|---|---|---|---|---|---|
| 1 | 76.78 | 78.85 Left | 80.35 | T 800, leg 1 | never presses Jump while running (presses Right) |
| 2 | 82.18 | 82.37 Right | 89.77 | T 1040 (3), leg 3 | legs 1, 2 clean; stays on T; Jump at 89.785, in the frame in which he bursts |
| 3 | 91.1 | 91.15 | 100.54 | **B 560 (3), leg 3** | keeps the rhythm and flips down at 702 when the row has already changed sides |
| 4 | 101.93 | 104.15 Left | 111.27 | T 1040 (3), leg 3 | comes up at 1199, does not flip again |
| **5** | 112.4–112.8 | 113.70 Left | — | **cleared 129.68** | below |

### Winning route (life 5; key = Jump at that time and x)

| Time | x | To | What happens |
|---|---|---|---|
| 113.73 | 1184 | | Left: he starts to the left |
| 114.00 | 1113 | B | under T 800 |
| 115.83 | 679 | T | |
| 117.04 | 397 | B | leg 2 comes; flip and turn at the same moment, so he turns again at 395 (117.24) |
| 118.27 | 652 | T | after T 560, before B 800 |
| 119.27 | 901 | B | after B 800, before T 1040 |
| 120.29 | 1152 | T | turns 120.50, **leg 3** comes |
| 120.63 | 1170 | B | under T 1040 |
| 121.66 | 930 | T | over B 800 |
| 122.45 | 747 | | row T 560 changes to B |
| 122.77 | 670 | B | wrong side (row edge 86 px away), |
| 123.03 | 618 | T | and back again at once, 34 px before the row; goes over 560 at 123.32 |
| 124.01 | 395 | | turns; teeth gone, **saw 1** comes on T |
| 124.10 | 420 | B | 125.45 the saws speed up; saw 1 passes above him at 125.82 |
| 126.01 | 889 | T | saw 2 passes under him at 126.15 |
| ≈ 126.54 | ≈ 1022 | B | in a recording hole; not needed for anything seen |
| 127.28 | 1205 | | turns on B; **door** rises on T |
| 127.51 | 1148 | T | runs after the door |
| 129.68 | ≈ 625 | | in the door |

So the least number of presses would be: down (leg 1), up, down (leg 2; he can stay on B from leg 1 through T 560), stay on B round the turn and under T 1040, up before B 800, **stay up** over 560, down for saw 1, up for saw 2, stay up to the door = **6 presses** (down, up, down, up, down, up). Reckoned, nobody played it like that; with this route he would turn on T before the door comes, which was not seen (see UNKNOWN).

### Observation versus inference

- **Solid:** geometry; automatic run; Left/Right only as a start; the flip and its 0.13 s; the turning places; the teeth of legs 1–3; the change of the last row; speeds of saws and door; the entry into the door (no key on Skip, his shape seen in the closing door, all five squares filled on the next stage at 148.7 after the advertisement).
- **Checked by prediction:** a model with nothing but start time, 244 px/s, turning places and the times of the Jump presses (4 px loss and the shift per flip, turn repeated if it falls into a flip) gives his x to the end of each life: life 3 237 samples, median error 1.5 px, max 16; life 4 190 samples, 1.7, max 12; life 5 429 samples over 16 s, 2.7, max 13; life 2 193 samples, 6.5, max 13. Without the repeated turn lives 2 and 5 are out by 24–35 px (median). The larger errors lie in the frames in which he is shrinking or turning.
- Straight-line fits: saw 1 2.2 / 2.5 px, saw 2 2.4 px, door 2.0 px at most.
- **Door, reckoned:** gap 213 px, door stands 0.22 s, then 64 px/s closing speed: catch about 129.6; seen 129.68.
- **Inferred:** "turn repeated" as the explanation of the two odd turns (2 cases); saw start in the wall at 1280; saw 2's start; that he could stay on B from leg 1 into leg 2 (life 4 did just that: down at 1113, up at 661).

### UNKNOWN

- All of legs 4 and 5 was seen in **one life only**: whether saws and door are the same every time.
- What sets off the speed-up of the saws (his x ≈ 752, saw 1's place, the distance of 266 px between them, or 1.48 s) and saw 2 (his x ≈ 723, saw 1's 240 px, or 1.36 s).
- Whether the last row of leg 3 always goes to B, or to the side where he is **not** (both times he was on T).
- Whether the door always rises on T, or on the side where he is not (he was on B).
- What happens if he does not catch the door: whether it stops or goes into the left wall (it would be there about 130.9), whether he turns once more, whether legs start again.
- What sets off the third saw (door shutting, time since the door rose = 3.0 s, or the door's place), and whether it is meant for a player who misses the door.
- Whether he can be hit during the 0.13 s of a flip, and on which side he counts then (his shape stays on the old side until the last frame).
- Whether presses closer than 0.27 s apart count, and whether a press during a flip is kept.
- Whether Left / Right really never matter while he runs (one press of Right only; Left never tried).
- The exact killing area of the saws; whether the door can be entered from the front (left) side.
- Whether the restart after a death comes by itself or by a key (keys were pressed in the pause after all four deaths).

---

## S5 (one bare room, he runs to and fro by himself, every crossing brings another trap): cleared by the owner through the door (runs `l41_s5a`…`f`, cut from `b11_p1_r01_c03`, `_c04`, `_c05`)

Times are seconds of the source chunk, written `c03 150.70`, `c04 …`, `c05 …`; c04 starts 241.65 s after c03, c05 241.64 s after c04 (two lives run over a chunk border). **37 lives, 36 deaths, 1 clear.** Clearing life c05 121.83 (first key) → **146.80 in the door** = 25.0 s; "Skip >>" was on offer and not used; advertisement from c05 148.56.
Fine data (every frame, 33 ms): `s5c` = life 21, `s5f` = life 37. All other lives every third frame (100 ms, he moves 24 px between two samples).
Units: screen px of 1600 × 720 (edges ± 1.5–3), play px = screen − 160. "x" = centre of mass of Nib. Heights are above the floor (y 337). In the running and jumping pose the lowest black pixel is up to 8–11 px above his real feet, so "66" read at the top of a jump is the usual 57.

**In one breath:** he starts at the first key and then runs by himself, left and right do nothing, he can only jump; at each wall he turns round and the room changes: whatever stood there sinks just before he reaches the wall, and when he is 75 px on his way back the next set rises. Seven crossings: one tooth; two teeth, of which the second slips 46 px away from him just when he wants to jump it; two teeth, of which the second rushes at him; three half saws, of which the middle one leaps into the air, so he must **not** jump there; three blocks with teeth in the two gaps; an empty floor with a spring board, then a big wheel of claws rises behind it, far too big for a jump, and the spring board throws him over; at last a door, with a spring board in front and teeth behind: this time the spring board throws him over the door into the teeth and he has to jump **over the board** and run into the door.

### Geometry (screen px; play px in brackets)

| Element | x | height above floor / y | Notes |
|---|---|---|---|
| Room | 344–1257 (184–1097) | floor y 337, open at the top (no ceiling in the picture) | plain rectangle, terrain all round |
| Spawn | 416 (256) | floor | stands facing until the first key |
| Turning points | x 357 left, 1246 right (his edge at the wall) | | |
| **T1** tooth (crossing 1) | 791–809, tip 800 | 17 | all teeth: 1 tooth = 16–18 wide, 16–17 high, triangle, terrain colour |
| **T2a**, **T2b** (crossing 2) | 934–954 (tip 944) and 646–666 (tip 656) | 17 | T2b slips to 600–617 (tip 608) |
| **T3a**, **T3b** (crossing 3) | 551–569 (tip 560) and 1031–1049 (tip 1040) | 17 | T3b runs to 600–617 (tip 608) |
| **Saws** (crossing 4) | 583–634, 775–826, 966–1017, centres 608, 800, 992 | 26 above the floor (half a disc of ≈ 51) | the middle one rises to 48–97 above the floor = whole disc in the air |
| **Blocks** (crossing 5) | 680–729, 777–823, 871–920 | 48 | 48 × 48, gaps 48 wide, in each gap **3 teeth** side by side (729–777, 823–871), 16–17 high |
| **Spring board P1** (crossing 6) | 729–777, middle 752 | 11 at rest, **34** when it has fired | T shape: plate 46–48 wide and ≈ 4 thick on a thin stem |
| **Claw wheel** (crossing 6) | 583–734, centre 658 | 74, centre at floor level, radius ≈ 75 | hub with curved claws, about 8 round the full circle (4–5 visible), upper half above the floor. Its right edge reaches 5 px over the board's left edge |
| **Door** (crossing 7) | 1111–1160, light 1117–1154 | 48 (light 43) | real |
| **Spring board P2** (crossing 7) | 1017–1063, middle 1040 | 11 / 34 | 48 px in front of the door |
| **T7** teeth behind the door | 1163–1254, 6 teeth | 17 | fill the floor from the door to the wall |

```
 344                                     800                                      1257
  |  S            c1 ->                   ^                                         |
  |            ^608 <-^656   <- c2                 ^944                             |
  |          ^560 ^608 <<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  ^1040      c3 ->       |
  |            (608)          <- c4     (800)            (992)                      |
  |  c5 ->           [680]^^^[777]^^^[871]                                          |
  |           (((wheel 658)))=P1=            <- c6                                  |
  |  c7 ->                                               =P2=  [DOOR]^^^^^^         |
```

### Rules

"Range" = the places between which it started in every life, cut together over all lives.

| R-ID | Rule | Trigger (range, lives) | Behaviour | Evidence |
|---|---|---|---|---|
| **R41-5-1** | He runs by himself | the first key (jump; in 2 lives Left, life 11 and life 2) | ± 244 px/s from then to the end, on the ground, in the air, after landing, also while a trap moves. Never starts without a key: stood 5.4 s in life 1 | 37 of 37 |
| **R41-5-2** | Left / Right do nothing while he runs | pressed in running (c04 12.95, 47.65, 47.75) and for 3 s standing at a block (c04 48.45–51.93) | no change of speed or direction. **Only exception:** Left as the *starting* key makes him go a few px left (418 → 409) and then he is running right although Left is still held (c03 156.88–156.98; c04 12.75: 412) | 3 lives |
| **R41-5-3** | A wall turns him | touch, x 357 / 1246 | at once, no stop, also in the air (c03 154.08). A wall **does not kill**: no death at a wall in 37 lives. (The black dots at the left wall on the overview are the pieces he is put together from at the start) | all |
| **R41-5-4** | A block does not turn him | touch from the side | he runs on the spot at x 670 (block 680) as long as nobody jumps: 4 s in c04 48.35–52.40 | 6 lives |
| **R41-5-5** | The set goes away just before the wall | x ≈ **1235** (1230–1238) going right, x ≈ **368** (365–370) going left | everything sinks where it stands, in 1–2 frames (blocks, middle saw 0.1 s; wheel ≈ 0.2 s) | 33 / 22 / 18 / 14 / 2 / 2 times for crossings 1–6 |
| **R41-5-6** | T1 | crossing 1, x **498–501** | up in 1–2 frames, 300 px ahead, stays | 37 lives |
| **R41-5-7** | T2a + T2b | crossing 2, x **1175–1167** (all fine data: between 1176 and 1167) | both together; T2a 225 px ahead | 33 |
| **R41-5-8** | T2b slips away to the left | x **778** (784–776), on the ground or in the air | 646 → 600 in 0.1 s (≈ 450 px/s), stops there for good. He is 122 px before it: whoever jumps for the old place comes down on the new one | 28 of 28 |
| **R41-5-9** | T3a + T3b | crossing 3, x **428–433** | both together | 23 |
| **R41-5-10** | T3b runs at him | x **702–704** | from 1031 to the left with **448 px/s** (447.0, 448.4) to 600, 0.96 s, stops there next to T3a (31 px between them). They meet at x ≈ 820. Goes on when he is dead | 21 of 21 |
| **R41-5-11** | Saws | crossing 4, x **1170–1167** | all three up in 0.07–0.1 s | 18 |
| **R41-5-12** | The middle saw leaps | x **927–922**, on the ground or in a jump | rises 71 px in 0.16 s (≈ 450 px/s), lower edge 48 above the floor, hangs there until the wall. He runs under it standing (he is ≈ 37 high); a jump under it kills (life 6) | 16 of 16 |
| **R41-5-13** | Blocks and gap teeth | crossing 5, x **445–447** | up to 48 in ≈ 0.1 s (14, 34, 48 in three frames) | 14 |
| **R41-5-14** | P1 | crossing 6, x **1121–1119** | up in 1–2 frames, 11 high, alone in the room for 0.9 s | 2 of 2 |
| **R41-5-15** | Claw wheel | crossing 6, x **901–893**, once running, once in a jump | out of the floor at 658 in ≈ 0.2 s to its full 74; turns anticlockwise all the time, about one turn a second (estimate from one claw's step of ≈ 0.13 s, 8 claws). Stays in place | 2 of 2 |
| **R41-5-16** | Spring board | his middle over the plate (x 779 running left on P1; 765 landing on P1; between 1007 and 1015 running right on P2) | the plate shoots up from 11 to 34 at once, stays 0.17–0.2 s, sinks back. He is thrown up **≈ 180 px** (read 188–191), 0.39 s up, 0.83 s in all, and flies **≈ 203 px** at his usual 244 px/s (779 → 575, 765 → 562, 1015 → ≈ 1216). No key needed. Pressing jump in the air adds nothing | 3 of 3 |
| **R41-5-17** | Door | crossing 7, x **456–462** | rises out of the floor in 0.13 s (11, 26, 40, 48) | 2 of 2 |
| **R41-5-18** | P2 + T7 together | crossing 7, x **893–896** | up in 1–2 frames, 120 px before the board | 2 of 2 |
| **R41-5-19** | The door takes him | he runs into it on the floor, x ≈ 1111–1118 | he stands in it as a grey shape, door bites shut 147.3–147.5 and is gone, teeth T7 stay to 148.5 | life 37 |
| **R41-5-20** | Everything resets | death | room empty 1.1–1.3 s after death (longer in some lives, up to 4.2), he is back 0.3 s later at 416 and waits for a key. Always from crossing 1: no flags | 36 |

**Place or time?** He never changes his speed, so for most lines "at x = …" and "so long after the turn" are the same thing. Take the place. No trap gives a sign beforehand. Nothing differs from life to life.

### Sequence of one full life (life 37, s after the first key)

| s | x, direction | What happens |
|---|---|---|
| 0.00 | 416 → | first key |
| 0.36 | 500 → | T1 |
| 3.40 | 1236 → | T1 sinks, wall at 3.46 |
| 3.76 | 1171 ← | T2a, T2b |
| 5.37 | 778 ← | T2b slips to 600 |
| 7.07 | 367 ← | sink, wall 7.13 |
| 7.44 | 431 → | T3a, T3b |
| 8.57 | 703 → | T3b sets off, at 600 at 9.5 |
| 10.76 | 1236 → | sink, wall 10.82 |
| 11.15 | 1169 ← | saws |
| 12.16 | 924 ← | middle saw leaps, up at 12.30 |
| 14.43 | 367 ← | sink, wall 14.48 |
| 14.88 | 446 → | blocks |
| 18.12 | 1236 → | sink, wall 18.17 |
| 18.73 | 1120 ← | P1 |
| 19.62 | 897 ← | wheel |
| 20.10 | 779 ← | thrown up by P1, down at 575 at 20.93 |
| 21.79 | 367 ← | P1 and wheel sink, wall 21.85 |
| 22.30 | 460 → | door |
| 24.09 | 895 → | P2 and T7 |
| 24.97 | 1111 → | in the door |

One crossing = 889 px = 3.65 s.

### Nib's movement compared with the usual

| | measured | usual |
|---|---|---|
| run | 243.3–245.2 px/s in 14 straight fits over whole crossings | 244 |
| jump | 57 up (read 66), ≈ 0.45–0.5 s, **≈ 120 px long** (105–123) | 57 |
| holding / tapping | the same: a tap of 33 ms and a press of 400 ms both read 66 at the top | |
| jump in the air | no (c04 156.22, c05 142.0) | |
| from a 48-px block | the same jump, top 105 above the floor | |

### Where the jumps were taken (place of lift-off)

Lives in 100 ms steps give the last sample on the ground, true value up to 24 px further on; **bold** = exact (33 ms).

| Trap | Taken and lived | Taken and died |
|---|---|---|
| T1 | 701–773, **730**, **741** | 661 (comes down on it at 781, life 29), 693, 701 (both on the falling side, 794 and 798) |
| T2a | 976–1044, **979**, **1021** | 1053, 1055, 1062 (too early, down at 956–964) |
| T2b | 638–**653** … 701, **645** | 707, 710, 715, 715, 732, 732: all jumped for the **old** place and came down at 610–633 on the new one |
| T3a | 493–**541** | — |
| T3b, coming | 761–798, **779**, **787** | — (all who died there did not jump) |
| right saw | 1025–1064, **1025**, **1053** | — |
| middle saw | not at all | 859 (life 6) |
| left saw | 639–697, **645**, **659** | 699 (life 28, down at 601) |
| block 1 | **598**, 587–**624**, 638 | 567–592 hit its side and stand at 670 |
| P2 (jump over it) | **979**, down at 1096 | — |

**Blocks, reckoned from the jump law and checked on the lives:** to come down on block 1 he has to lift off between ≈ **596 and 638**. (The six that hit the side had lifted off at ≈ 592 or before, the eight that got on at ≈ 593 or later.) On the block he may not wait: he runs on. A second jump at once (lift-off ≤ ≈ **711**) brings him onto block 2 (down at **806**, **818**), there he must jump again at once (**806**, **827**) and then flies over block 3 or touches only its right corner.
Those who jumped off block 1 later (≈ 715–738) came down past the edge of block 2 and into gap 2 (838–861). From a standstill at 670 a jump just about crosses block 1 at its height; all 6 who did that died (5 in gap 1, 1 in gap 2). Coming too early at block 1 is therefore nearly a death sentence, though a slow one: pressing jump again on landing at ≈ 715–729 would be possible by the numbers; life 25 did it and fell into gap 2.

### Attempts

| # | First key | Death | Crossing | Killed by |
|---|---|---|---|---|
| 1 | c03 150.70 (stood 5.4 s) | 155.3 | 2 | T2a, jumped too early |
| 2 | 156.9 | 165.9 | 3 | T3b, ran into it |
| 3 | 167.4 | 172.0 | 2 | T2a, too early |
| 4 | 174.4 | 180.4 | 2 | **T2b**, slipped under him |
| 5 | 181.9 | 190.8 | 3 | T3b, no jump |
| 6 | 192.3 | 204.8 | 4 | **middle saw**, jumped under it |
| 7 | 206.9 | 223.4 | 5 | gap 1, from a standstill at the block |
| 8 | 226.1 | 233.9 | 3 | T3a, no jump |
| 9 | 235.4 | c04 11.1 | 5 | gap 1, from a standstill |
| 10 | c04 12.7 | 18.7 | 2 | T2b |
| 11 | 20.1 | 24.8 | 2 | T2a, too early |
| 12 | 26.1 | 30.7 | 2 | T2a, no jump |
| 13 | 32.4 | 52.8 | 5 | gap 1, stood 4 s at the block |
| 14 | 54.5 | 60.6 | 2 | T2b |
| 15 | 62.3 | 70.2 | 3 | T3a, no jump |
| 16 | 71.6 | 88.2 | 5 | gap 2 |
| 17 | 89.7 | 91.3 | 1 | T1, too early, came down on it |
| 18 | 92.7 | 98.7 | 2 | T2b |
| 19 | 100.2 | 116.8 | 5 | gap 1, from a standstill |
| 20 | 119.2 | 135.7 | 5 | gap 1, from a standstill |
| **21** | 139.57 | **164.95** | **7** | **T7**: thrown over the door by P2 |
| 22 | 169.0 | 180.6 | 4 | right saw, no jump |
| 23 | 182.3 | 198.9 | 5 | gap 2 |
| 24 | 200.6 | 206.5 | 2 | T2b |
| 25 | 208.5 | 225.4 | 5 | gap 2, after a standstill |
| 26 | 226.8 | 232.8 | 2 | T2b |
| 27 | 234.5 | c05 4.6 | 4 | right saw, no jump |
| 28 | c05 6.1 | 19.7 | 4 | left saw, too early |
| 29 | 22.8 | 24.3 | 1 | T1, came down on it |
| 30 | 26.3 | 42.9 | 5 | gap 2 |
| 31 | 44.3 | 45.8 | 1 | T1, no jump |
| 32 | 47.6 | 64.2 | 5 | gap 2 |
| 33 | 69.5 | 86.1 | 5 | gap 2 |
| 34 | 87.6 | 89.2 | 1 | T1, too early, came down on it |
| 35 | 90.9 | 100.1 | 3 | T3b, no jump |
| 36 | 101.4 | 118.0 | 5 | gap 2 |
| **37** | 121.83 | — | — | **cleared 146.80** |

Deaths by crossing: 1st 4, 2nd 10 (6 of them T2b), 3rd 5, 4th 4, 5th 12 (5 in gap 1, 7 in gap 2), 6th 0, 7th 1.

### Winning route (life 37): jumps only

| # | Pressed (c05) | Lift-off x → down x | Over |
|---|---|---|---|
| 1 | 121.83 | 416 → 521 | nothing (the key that starts him) |
| 2 | 123.13 | 730 → 840 | T1 |
| 3 | ≈ 126.4 (hole in the recording) | ≈ 985 → 872 | T2a |
| 4 | 127.74 | 645 → 535 | T2b, already at its new place |
| 5 | 129.73 | 541 → 644 | T3a |
| 6 | 130.73 | 787 → 897 | T3b, passing under him at ≈ 820 |
| 7 | 133.55 | 1025 → 919 | right saw |
| – | – | 919 → 660 | **no jump** under the middle saw |
| 8 | 135.06 | 659 → 547 | left saw |
| 9 | 137.33 | 598 → 682 | onto block 1 |
| 10 | 137.73 | 691 → 806 | block 1 → block 2 |
| 11 | 138.20 | 806 → 922, runs off, floor at 979 | over gap 2, corner of block 3 |
| 12 | 141.32 | 927 → 822 | nothing (needless) |
| – | – | 779 → 575 | P1 throws him over the wheel |
| 13 | 146.25 | 979 → 1096 | **over P2**, runs into the door at 1111 |

Life 21 did the same up to the door (jumps at 741, 978, 652, 521, 779, 1053, 645, 624, 700, 823, 870) but ran onto P2.

### Observation versus inference

- **Solid:** geometry; seven crossings in fixed order; all lines above; run speed; the wall only turns; left and right do nothing in the run; both boards throw him; door real.
- **Checked by prediction over all lives:** his place from one sample per crossing with 244 px/s: 4020 samples, median error 1.5 px, 95 % under 5 px. T3b from the moment he passes 703 with 448 px/s down to 600: 466 samples in 21 lives, median 0.0, 95 % under 12 px. Height of the middle saw from the moment he passes 926 with 448 px/s: 419 samples in 16 lives, median 0.0, 95 % under 3 px. Larger single errors (27, 36 px) sit beside holes in the recording. Lift-off window of block 1 (596–638) from the jump law: agrees with all 14 lives that came so far, to about 4 px.
- **Seen only twice (lives 21 and 37):** crossings 6 and 7. Both lives agree to within one frame.
- **Inferred:** wheel: number of claws and turning speed; that the wheel kills (nobody touched it); that the jumps before P1 were needless; that place, not time, is the trigger.

### UNKNOWN

- What happens if he jumps **over P1**, or lands left of it: the wheel is 74 high and 150 wide, an ordinary jump cannot clear it, but nobody tried.
- What a jump off P1 / P2 pressed at the very moment of the throw does (the key was pressed in the air only).
- Whether he can enter the door from above or in the air (life 21 passed high over it; life 37 ran in on the floor).
- Whether he could stand still at the block until the set changes (nothing happened in 4 s).
- What Right as the starting key does (it was pressed only together with or after jump), and how far Left takes him at most.
- The exact killing area of teeth, saws and wheel.
- What the game shows after the advertisement (next level or map): not looked at beyond c05 175 s.
