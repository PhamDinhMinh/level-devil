# Reference L34 — measured notes (Batch 08, owner's play, passive recording)

Status: **5 / 5 stages measured.** Recorded 2026-12-23, the owner played, Claude recorded passively; all five stages cleared through the door, none with Skip.
One agent measured each stage. Captures: `~/qaplay-runs/batch08/b08_l33_c04` (start of S1), `b08_l34_c01`, `b08_l34_c02`, on the home Mac only (not in git).
Units: screen px of the 1600 × 720 capture (± 3 px), about 33 ms between samples, play px = screen px − 160. The reference calls the level "Thorny".

**The level's idea: spikes that do not stay what or where they were.** What is safe and what kills changes from stage to stage, and the rows come, go and run.

| Stage | Safe / deadly | The way |
|---|---|---|
| S1 | left of the staircase the spikes are safe and the bare floor kills; right of it the other way round | from spike row to spike row, then normally again |
| S2 | normal; the spikes come up floor by floor, every 1.75 s | up a zigzag tower, over a button that cannot be avoided |
| S3 | normal; groups of spikes roll towards him on a clock | jump them in the gaps between hanging blocks; a pit that is not drawn leads under them; the last gaps close for 2.5 s |
| S4 | normal; the rows hop, and the floor in front of row 2 goes | one run in one rhythm, a jump for each row |
| S5 | normal; the floor drops into a spiked pit that becomes a lift | hold the direction in the fall, hop to the lift, ride up on the side without ceiling teeth |

Owner's remarks: none for this level.

---

## S1 (the world upside down: the spikes are safe and the bare floor kills, but only up to the staircase; behind it spikes kill and the floor is safe again) — cleared by the owner (slices `l34s1a` = `b08_l33_c04` 168–240 s, `l34s1b` = `b08_l34_c01` 0–14 s)

Owner's play, recorded passively. "c04" / "c01" = seconds of the two source chunks; c01 time + 242.32 = c04 time (from the capture clocks); 2.5 s between them are not recorded (c04 240.0 → c01 0.10).
Positions are screen px (capture px / 0.35; Nib ± 3, terrain edges ± 2); play px = screen − 160. "Nib x" = centre of his black box, body ≈ 14 wide. Samples ≈ 33 ms.
Nib was already standing in the room at c04 156.9 (overview run); first input c04 171.48. **16 lives, 15 deaths, 1 clear** through the door at c01 **10.15**, not with Skip. Advertisement from c01 12.34.
Life 16 starts inside the unrecorded gap; its first recorded frame is the jump from row 1 to row 2.

**In one breath:** a floor with rows of spikes and bare gaps. Whoever keeps to the bare floor dies on it; the spikes are only a picture and carry him. So he hops from spike row to spike row. The first spiked block jumps 48 px away from him
as he jumps at it, and leaves bare (deadly) floor where it stood. Three spiked steps, all safe. Behind them it is the usual world again: floor safe, the last spike row kills. Then a jump into the door on its block.

### Geometry (px; everything on a 48 px grid)

| Element | screen x | **play x** | y | Notes |
|---|---|---|---|---|
| Floor | whole width | 0–1280 | **384** | no walls or ceiling seen |
| Spawn block | 248–296 | **88–136** | top 336 | no teeth; Nib centre 271 (play 111), feet 336 |
| Row 1 | 296–392 | **136–232** | teeth 370–384 | 2 tiles, 6 teeth; **safe** |
| bare gap a | 392–440 | 232–280 | 384 | **kills** |
| Row 2 | 440–488 | **280–328** | same | 1 tile, 3 teeth; safe |
| bare gap b | 488–536 | 328–376 | | kills by inference (nobody touched it away from its left edge) |
| Row 3 | 536–584 | **376–424** | | safe |
| bare gap c | 584–632 | 424–472 | | not touched |
| Row 4 | 632–728 | **472–568** | | 2 tiles; safe |
| Block **M** (moves) | 728–776 → **776–824** | **568–616 → 616–664** | top 336, teeth to 320 | top safe |
| bare floor right of M at the start / left of M after the move | 776–824 / 728–776 | 616–664 / 568–616 | 384 | the left one **kills** (life 13) |
| Row 5 | 824–920 | **664–760** | | 2 tiles; safe; touches M after its move |
| bare gap d | 920–968 | 760–808 | 384 | **kills** (life 15) |
| Step 1 / 2 / 3 | 968–1016 / 1016–1064 / 1064–1112 | **808–856 / 856–904 / 904–952** | tops 336 / 288 / 240, teeth 16 higher | all tops safe |
| Floor right of the steps | 1112–1208 | **952–1048** | 384 | **safe** |
| Row 6 | 1208–1256 | **1048–1096** | teeth 370–384 | **kills** |
| Floor before the door | 1256–1304 | **1096–1144** | 384 | **safe** |
| Door block / door | 1304–1352 | **1144–1192** | block top 336, door 288–336 | normal look, the real door |

```
y 240                                                                     ^^^
y 288                                                                  ^^^|3|                        [D]
y 336   [N]                                  ^^^ ->                 ^^^|2 | |                        [D]
y 384 ==| |^^^^^^____^^^____^^^____^^^^^^    |M|     ^^^^^^____|1 |  | |=========^^^=====|#|===
play  88 136   232  280 328 376 424 472   568  616   664   760  808 856 904 952   1048 1096 1144
           safe  X   safe  X  safe  X   safe  (X after M moved)  safe   X   safe steps | safe   X   safe
```

The deadly and the harmless spikes look exactly the same, and so do the deadly and the harmless floor. Nothing pops out of the floor when it kills: Nib simply bursts.

**Nib:** usual: ≈ 245–255 px/s, jump ≈ 57–60 px, ≈ 0.43 s in the air, ≈ 100 px far. No slowing on the spikes. On a spike row he stands on the floor line (384), inside the teeth; on the blocks on the block top, also inside the teeth.
A Jump pressed in the air is not remembered (c04 190.56–190.69: pressed 1–2 frames before landing and held, no jump, he walked on and died).

### Rules

| R-ID | Rule | Trigger | Behaviour | Evidence |
|---|---|---|---|---|
| **R34-1-1** | **Left of the steps the bare floor kills** | Nib touches bare floor, x < 968 | at once. By walking off a row: as soon as his body is over the edge by a few px (row 1: last alive 383–384, i.e. body to 391 of 392; row 2: 483; row 5: 916). By falling: last alive feet ≤ 374, dead in the next sample, so at the floor line or less than ≈ 10 px above it | 14 of the 15 deaths; **check: all 693 recorded low samples (feet ≥ 371) with his body inside a row were survived; only 5 samples had it outside and all 5 are the last living one** |
| **R34-1-2** | **The same left of the spawn block** | walking off to the left | dead on the floor at 197 (play 37) | life 2, c04 174.85 |
| **R34-1-3** | **Spike rows 1–5 are harmless** | — | he lands, stands (up to 1.0 s) and walks in them, no time limit seen, no matter which buttons | rows 1–4 in many lives, row 5 in lives 14, 15, 16 |
| **R34-1-4** | **The teeth on M and on steps 1–3 are harmless** | — | he stands on the block tops | M: lives 14, 15, 16; steps: lives 14, 16 |
| **R34-1-5** | **Block M jumps one tile to the right** | **the start of a jump near it**: Nib x 699, 710, 710, 720 (4 of 4) | in the same sample as his take-off, no delay; 728 → 776 at **300 px/s** (measured left edges 733, 743, 753, 763, 773, 777), 0.16 s; stays. Moves as a whole with its teeth | c04 209.77, 217.73, 236.69; c01 2.90 |
| R34-1-5b | … not by walking or standing | walked 664 → 719 and stood there 0.5 s, right in front of M: nothing. A jump on the spot at **669** (c04 216.25): nothing | so the limit is between 669 and 699 (tile edge 680 fits: second tile of row 4) | lives 13, 14 |
| R34-1-5c | … once only | second jump at it from 699–710 | M stays; that jump lands on it | lives 14, 15, 16 |
| **R34-1-6** | **Right of the steps the world is normal** | — | bare floor 1112–1208 and 1256–1304 safe (he stands on it ≈ 0.4–0.6 s) | life 16, c01 7.95–8.9 and 9.39–10.02 |
| **R34-1-7** | **Row 6 kills** | falls on it at x 1217 | last alive feet 360, dead in the next sample = at the tips of the teeth | life 14, c04 226.85 |
| **R34-1-8** | **The door is real** | jump into it from the floor at 1294 | last seen x 1299, feet 331; his grey shadow stands in it, teeth close c01 ≈ 10.7, door gone 10.9 | c01 10.15 |
| R34-1-9 | Everything resets | death | M back at 728; respawn 1.3–2.1 s later (5.1 s after life 14) | all lives |

Nothing else moves in this stage. No trap by time.

### Attempts (c04 seconds unless noted)

| # | First seen | Death | At (screen x) | How |
|---|---|---|---|---|
| 1 | before 168 | 171.95 | 383 → gap a | walks right through row 1, off its end |
| 2 | 173.38 | 174.85 | 197 | tries left: floor behind the spawn block |
| 3 | 176.39 | 178.81 | 384 → gap a | stands safely in row 1 at 316 and 353, then one step too far |
| 4 | 180.22 | 181.05 | 383 → gap a | like 1 |
| 5 | 182.40 | 185.88 | 483 → gap b | first jump row 1 → 2, then walks out of row 2 |
| 6 | 187.79 | 188.42–188.75 | ≈ 483 → gap b (inferred) | jumps to row 2 with Right held; the death is in a 0.33 s recording hole, the debris is at the right end of row 2 |
| 7 | 190.22 | 190.72 | 383 → gap a | Jump pressed too early (in the air) |
| 8 | 192.16 | 193.00 | 429 → gap a | jump cut short by letting go of Right |
| 9 | 195.09 | 195.59 | 383 → gap a | Jump pressed too early (in the air) |
| 10 | 196.89 | 197.83 | 409 → gap a | jump cut short |
| 11 | 199.58 | 200.38 | 437 → gap a | jump a few px short of row 2 |
| 12 | 201.82 | 202.35 | 383 → gap a | Jump one frame too late |
| 13 | 203.83 | 210.20 | 761 → where M stood | rows 1–4, jumps at M from 720; M steps away, he falls into the bare tile |
| 14 | 211.68 | 226.85 | 1217 → **row 6** | everything right up to step 3, then a jump from it onto the last row |
| 15 | 231.96 | 239.50 | 916 → gap d | walks out of row 5 |
| **16** | not recorded | **cleared c01 10.15** | — | below |

Totals: gap a 9, gap b 2, left floor 1, M's old place 1, gap d 1, row 6 1 = 15.

### Winning route (life 16, c01 seconds)

| Time | Input | Nib x (screen) | What happens |
|---|---|---|---|
| 0.10 | Jump + Right, let go 0.13 | 456 → 470 | lands in row 2, stands 0.6 s |
| 0.80 | Jump, Right 0.05 later | 470 → 567 | lands in row 3 |
| 1.57 | Jump + Right | 570 → 676 | row 4 |
| 2.37–2.47 | Right (tap) | 679 → 710 | walks on inside row 4, M still |
| **2.90** | **Jump only** | 710 | **M goes 728 → 776**; he comes down on the same place |
| 3.57 | Jump, Right 0.03 later | 709 → 819 | over the bare tile onto M |
| 4.34 | Right (tap) | 826 → 856 | drops off M into row 5 |
| 4.77 | Right (tap) | 866 → 896 | walks inside row 5 |
| 5.38 | Jump + Right | 899 → 1007 | over gap d onto step 1 |
| 6.18 | Jump + Right | 1007 → 1050 | step 2 |
| 6.68 | Jump, Right 0.03 later | 1049 → 1104 | step 3 |
| 7.48 | Right (tap) | 1111 → 1141 | **drops** straight down on the floor in front of row 6: safe |
| 8.28 | Right (tap) | 1149 → 1179 | walks on the bare floor |
| 8.92 | Jump + Right | 1187 → 1296 | over row 6, lands 1296 at 9.39 against the door block |
| 10.02 | Jump + Right | 1294 → 1299 | up the block into the door, 10.15 |

He always lets go and stands after each hop; a jump with Right held to the end lands ≈ 100 px on, so on the one-tile rows 2 and 3 he must stop at once (life 6).

### UNKNOWN

- **What makes the right side normal:** (a) simply the place (left part "swapped" objects, right part normal ones; my reading), or (b) a switch-over when he gets on or over the steps. Nobody went back left after the steps, nor reached the right side another way. Nothing visible changes.
- **M's trigger:** the Jump button, the take-off, or a zone in the air over x ≈ 680–728. Jump and take-off fall in the same sample in all 4 cases; nobody flew into that zone from further left (a jump from 669 with Right held was not tried).
- Exact left limit of that trigger: between 669 and 699.
- Whether the deadly floor is the floor itself or a thin strip on it (under ≈ 10 px). Not as high as the drawn teeth (14): with feet at 374 he still lived in 3 falls (197, 437, 761).
- Gap c, the bare tile right of M before its move, and the floor right of the door block: never touched.
- Whether M would push or crush: he was never in its way.

---

## S2 (a tower of zigzag shelves: a button that cannot be avoided starts a flood of spikes, one surface every 1.75 s; shelf 2 opens for 1 s, the top shelf opens and a block pushes him) — cleared by the owner (recording `b08_l34_c01`, slice `l34s2`)

Owner's play, recorded passively. Times are seconds of c01. Positions are screen px (capture px / 0.35; Nib ± 3 px, terrain ± 1–2 px); play px = screen px − 160. Samples ≈ 33 ms apart. "Nib x" = centre of his black box.
Room seen from **26.14**, first input **27.77**. **8 lives, 7 deaths, 1 clear**: in the door at **124.98**. Clearing life ≈ 105.3 → 124.98 = **≈ 19.7 s**, of which ≈ 11.5 s after the button. Left through the door, **not** with Skip (offered since ≈ 62; his grey shadow stands in the door, the door sinks ≈ 125.6). An advertisement follows (≈ 127).
Recording holes over 0.1 s: 33.36 (0.24), 38.53 (0.13), 56.35 (0.23), 84.52 (0.15), 115.22 (0.25), 117.74 (0.37), 126.23 (0.28). No trigger lies in one; the one at 115.2 shifts the flood clock of life 8 by 0.13 s.

**In one breath:** climb five shelves, right, left, right, left, right, to the door at the top right. On shelf 1 lies a small button; the ceiling is too low to jump over it. It sinks and spikes come up on the floor he has left, then on one higher surface after another every 1.75 s. He has 14 s until the top shelf. On shelf 2 a 48 px hole opens in front of him and closes again after 1 s: wait. On shelf 3 the top shelf opens above him and 0.5 s later a block shoots out of the left step and pushes him to the right, into a dead end. Jump over the block; then it is the step up through the hole, a short cut to the door.

### Geometry (px; everything on a 48 px grid)

| Element | screen x | play x | top y | Notes |
|---|---|---|---|---|
| Floor **F0** | 440–1112 | 280–952 | 576 | solid to the bottom of the picture |
| Step **R0** | 1112–1160 | 952–1000 | 528 | right end of the floor |
| Shelf **S1** | 488–1064 | 328–904 | 480 | 48 thick (underside 528) |
| Step **L1** | 440–488 | 280–328 | 432 | left end of S1 |
| Shelf **S2** | 536–1112 | 376–952 | 384 | underside 432 |
| Step **R2** | 1112–1160 | 952–1000 | 336 | right end of S2 |
| Shelf **S3** | 488–1064 | 328–904 | 288 | underside 336 |
| Step **L3** | 440–488 | 280–328 | 240 | left end of S3 |
| Top shelf **S4** | 536–1160 | 376–1000 | 192 | underside 240 |
| Door (real) | 1112–1160, centre 1136 | 952–1000, 976 | ≈ 144–192 | at the right end of S4 |
| Spawn | 464 | 304 | feet 576 | |
| **Button** on S1 | 549–571, centre 560 | 389–411, 400 | 463 (17 high) | same brown; pressed ≈ 6 high; stays down for the life |
| **Hole A** in S2 | 1016–1064 | 856–904 | 384–432 | 48 wide; opens and closes |
| **Hole B** in S4 | 632–728 | 472–568 | 192–240 | 96 wide; stays open. Left of it an island 536–632 |
| **Block** on S3 | rest 680–728 | 520–568 | 240–288 | 48 × 48; under the right half of hole B |

Open sides: nothing left of 440 and right of 1160; falling there kills at the bottom of the picture. Between a step and the shelf above lie 48 px across and 48 px up.
Headroom on F0 (up to x 1064), S1, S2 and S3 is only 48 px, Nib is ≈ 40 high: a jump there is a hop of ≈ 9 px.

**Nib:** usual: 244 px/s, jump ≈ 57–63 px, normal controls.

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R34-2-1** | **The button** | Nib x ≤ **≈ 597** going left on S1 (last sample up 604, 604, 604, 604, 599; first down 593, 596, 596, 596, 590), so ≈ 37 px before its centre, just before his picture touches it. On the floor or in a hop alike | sinks in one sample from 17 to ≈ 6 px, stays down. No other effect seen than the flood. Lives 1, 3, 6 never got there: no spikes at all | 39.29, 58.09, 68.28, 89.55, 113.48 |
| **R34-2-2** | **Flood of spikes, by time** | the button, + ≈ 0.12 s (0.10–0.13; 5 of 5) | first spikes on **F0**, then one surface higher every **1.75 s**: table below. His place does not matter: they come under his feet, and they go on after his death (life 5: L3) and after the door (126.06) | 5 lives |
| **R34-2-3** | Look of the spikes | — | the **whole** surface at once, ≈ 14 px high, pitch ≈ 16 px (3 per 48 px), out in ≈ 0.07 s, no warning; stay. The rested block gets them together with L3 | |
| **R34-2-4** | **Spikes kill** | touch, also when they come out under a standing Nib | bursts at once | 45.88, 61.72, 78.89, 103.82 |
| **R34-2-5** | **Hole A opens in front of him** | Nib x ≥ **953** (± 3) going right on S2 (4 of 4) | right edge stands at 1064, the left edge runs **towards him** 1064 → 1016 at 300 px/s, 0.16 s | starts 45.30, 71.19, 92.43, 116.33 |
| **R34-2-6** | **Hole A closes again** | **time: 1.0 s after it began to open** (4 of 4; also with Nib dead) | left edge runs back to 1064 at 300 px/s; the floor is whole and stays so (he walked over it in 3 of 3 lives) | 46.30, 72.20, 93.43, 117.33 |
| **R34-2-7** | **Hole B opens in the top shelf** | Nib x ≤ **697** going left on S3 (698, 697, 697; 3 of 3) | right edge stands at 728, the left edge runs left to 632 at 300 px/s, 0.32 s; stays open | 75.66, 96.77, 121.01 |
| **R34-2-8** | **The block** | **time: 0.5 s after hole B starts** (0.49–0.51, 3 of 3; Nib at 624, 641, 659) | comes out of step L3 (right edge from 488), slides right on S3 at 300 px/s, 0.8 s, stops at 680–728. Step L3 looks unchanged | 76.16, 97.28, 121.50; at rest 76.97, 98.08, 122.31 |
| **R34-2-9** | **It pushes, it does not kill** | touches him on S3 | takes him along at 300 px/s (life 5: 596 → 741), leaves him on its right, under the closed part of S4: headroom 48, he cannot get over it, and the way back is full of spikes. **Dead end**, S3 spikes kill him 1.9 s later | 76.47–78.89 |
| **R34-2-10** | **It is solid and a step** | — | he stands on it (y 240) in hole B; from there one jump up to S4 | 98.14, 123.12 |
| **R34-2-11** | Reset | death | everything back: no spikes, button up, no holes, no block | all lives |

**Flood clock** (s after the spikes on F0; + 0.12 for the time after the button):

| Surface | F0 | R0 | S1 | L1 | S2 | R2 | S3 | L3 + block | S4 |
|---|---|---|---|---|---|---|---|---|---|
| y | 576 | 528 | 480 | 432 | 384 | 336 | 288 | 240 | 192 |
| nominal 1.75 × n | 0 | 1.75 | 3.5 | 5.25 | 7.0 | 8.75 | 10.5 | 12.25 | 14.0 |
| life 2 | 39.39 | 1.73 | 3.47 | 5.26 | – (dead) | | | | |
| life 4 | 58.22 | 1.74 | 3.48 | | | | | | |
| life 5 | 68.42 | 1.74 | 3.47 | 5.25 | 6.98 | 8.75 | 10.46 | 12.33 | |
| life 7 | 89.69 | 1.74 | 3.48 | 5.25 | 6.95 | 8.75 | 10.46 | 12.33 | 13.97 |
| life 8 (hole + 0.13) | 113.60 | 1.87 | 3.60 | 5.38 | 7.10 | 8.87 | 10.6 | 12.45 | – (cleared) |

The same as a line rising at 48 / 1.75 = 27.4 px/s. The deviations (≤ 0.08) are the same in every life, so they may be the game's own.

### Attempts

| # | Alive | Death | Killed by | How |
|---|---|---|---|---|
| 1 | 26.1 | 31.8 | right side | stands on R0 at its edge (1164), taps Right, falls off |
| 2 | ≈ 33.3 | 45.88 | S1 spikes through **hole A** | walks on without stopping, falls through at 1054 |
| 3 | ≈ 47.4 | 51.15 | right side | holds Right too long in the jump onto R0, lands beyond it (1178) |
| 4 | 52.7 | 61.72 | **S1 spikes** | two jumps from L1 fail (against the edge of S2 at 536, back down on S1); stands on S1 when its turn comes |
| 5 | 62.9 | 78.89 | **S3 spikes** | the block pushes him into the dead end |
| 6 | 82.0 | 82.52 | left side | Left at the spawn, walks off the floor |
| 7 | 83.9 | 103.82 | **S4 spikes** | over the block, back left, L3, island, over hole B; dawdles on S4 (102.35–103.32 standing at 950); spikes 14.0 s after F0, he lands in them ≈ 55 px from the door cell's centre |
| **8** | ≈ 105.3 | **cleared 124.98** | — | below |

Totals: sides 3, spikes 4 (S1 2, S3 1, S4 1).

### Winning route (life 8)

| Time | Input | Nib x | What happens |
|---|---|---|---|
| 105.9–111.04 | Right, Jump + Right at 1084 | 464 → 1124 | onto R0 (once back down and up again); lets go in the air |
| 111.31 | Left, Jump + Left | 1124 → 1076 | onto S1 |
| to 113.48 | Left held | 593 | **button down**; F0 spikes 113.60 |
| 113.75–113.95 | Jump + Left from 526 | → 471 | onto L1 |
| 114.22 | Right, Jump + Right from 478 | → 544 | onto S2 |
| 116.33 | Right held | 953 | **hole A opens**; lets go at 984, stops at **996** |
| 116.4–117.7 | nothing | 996 | waits; closes 117.33–117.50 |
| ≈ 117.8–118.41 | Right, Jump + Right from 1081 | → 1141 | over the closed hole onto R2 |
| 118.78–119.08 | Left, Jump + Left | → 1076 → 1030 | onto S3 (S2 spikes only at 120.71) |
| 119.68–121.15 | Left held | 697 → 659 | **hole B opens** 121.01; he stops under it |
| 121.50 | nothing | 659 | block comes out of L3 |
| **121.92** | **Jump on the spot** | 659 | the block passes under him (he is up at 226–243 while it is at 566–723); taps Left, comes down behind it at **644** (122.45) |
| 122.72–122.99 | Right, Jump + Right from 670 | → 719 | onto the block at rest (y 240) |
| 123.18 | Jump + Right | 719 → 771 | up through hole B onto S4 (S3 spikes 124.22) |
| to 124.98 | Right held, Jump at 1039 | → 1130 | falls into the door from above; S4 spikes would have come ≈ 127.7 |

Spare time against the flood: S1 3.4 s, S2 2.5 s, S3 1.4 s, S4 ≈ 2.7 s.
Other way (life 7): Jump + a little Right from 641, stands on the block for a moment, goes back left, L3, jump to the island (536–632), jump over hole B from 622, lands on S4 at ≈ 725. It works but costs ≈ 3.5 s more.

### UNKNOWN

- Whether the spikes on F0 are set off by the button + 0.12 s or by his place (x ≈ 565, on the button). All five lives walk through at the same speed. The clock and the picture are the same either way.
- Whether the flood is a list of times or a line rising 27.4 px/s (see the clock).
- Whether hole A can be hopped over (headroom 48, never tried in earnest) and whether hole A or B would open again on a second crossing in the opposite direction. Hole A did not open again after it had closed.
- Where the block goes if he goes fast enough to L3 before it comes out (it starts 0.5 s after hole B; he then needs x < 488 from 697 = 0.86 s, so walking he cannot).
- Nobody touched the block in the first moment at L3; squeezing never happened.

Work files: `trk.txt` (Nib and buttons per sample), `ev.txt` (terrain events), `trk.py`, `ev.py`, `flood.py`, sheets, all in this folder.

---

## S3 (groups of spikes roll towards him on a fixed clock, he can only jump them in the gaps between the hanging blocks; a pit he cannot see; near the door the gaps close for 2.5 s) — cleared by the owner (slices `l34s3a` = `b08_l34_c01` 182–240 s, `l34s3b` = `b08_l34_c02` 0–41 s)

Owner's play, recorded passively. All times are seconds of **c01**; c01 = c02 + **241.84** (capture clocks). Not recorded: 240.01–241.94.
Positions are screen px (capture px / 0.35; Nib ± 3, edges ± 2); play px = screen − 160. "Nib x" = centre of his black box. Samples ≈ 33 ms.
Room from 182.8, first input 183.57. **9 lives, 8 deaths, 1 clear** through the door at **279.14** (c02 37.30), not with Skip (offered from ≈ 226; last input is Right into the door, his grey shadow stands in it, the door sinks 279.6–279.9). Advertisement from ≈ 280.8.
Holes over 0.2 s inside a life: 205.84 (0.22), 213.61 (0.32), 221.35 (0.28), 237.07 (0.33); no trigger lies in one.

**In one breath:** a flat floor under a row of hanging blocks, door at the right. One group of three spikes stands before the door; at his first steps it slides left towards him, and new groups come up at the same place on a fixed clock. Under a block he has only 48 px of headroom and cannot jump a group; in a gap he can. Then he falls into a pit that is not drawn (he is seen inside the brown); it is no death but a tunnel **under** the spikes, with two jumps up at its end. Near the door the next two gaps close over him for 2.5 s: run back to the gap at 824–920, wait, go again. Afterwards the gap before the door is 48 px wider.

### Geometry (px; 48 px grid)

| Element | screen x | **play x** | y | Notes |
|---|---|---|---|---|
| Floor | whole width | 0–1280 | **384** | drawn unbroken; safe wherever he walked, except the left edge |
| Hanging blocks | ..–248, 344–440, 536–632, 728–824, 920–1016, 1112–1208, 1304–.. | **..–88, 184–280, 376–472, 568–664, 760–856, 952–1048, 1144–1280** | 288–336 | 96 wide, 96 gaps, solid at the sides (he stops at 910 and 1103). Headroom 48 |
| Gaps (jump places) | 248–344, 440–536, 632–728, 824–920, 1016–1112, 1208–1304 | **88–184, 280–376, 472–568, 664–760, 856–952, 1048–1144** | | the last two close (R34-3-8) |
| Spawn | 224 | **64** | feet 384 | |
| Spike group | 48 wide, first at 1256–1304 (centre 1280) | **1096–1144** (1120) | 370–384 | 3 teeth, 14 high |
| **Pit mouth P** (not drawn) | **728–776** | **568–616** | 384 → 480 | under the left half of block 4 |
| **Tunnel** (not drawn) | 728–920 | **568–760** | 432–480 | floor 480; under 776–872 only 48 high |
| **Way out E** (not drawn) | **872–920** | **712–760** | ledge at 432, top at 384 | R34-3-6 |
| Door (real) | 1352–1400 | **1192–1240** | 336–384 | |

```
y 288 ███    ███    ███    ███      ███      ███      ████████
y 336 ███    ███    ███    ███      ███      ███      ████████
y 384 _N__________________ P __________E________________^^^__[D]__     <- <- 171 px/s
y 432                     | |======|--|  ledge 432
y 480                     |___________|  tunnel
play  64  184 280 376 472 568 616 664 712 760 856 952 1048 1144 1192
```
(blocks not to scale)

**Nib:** usual: ≈ 245 px/s, jump 63 px high, ≈ 0.45 s; under a block or in the tunnel a jump is a hop of ≈ 10–14 px. Controls normal.
He **never** stood on the hanging blocks: his feet never got above y 320, their top is 288.

### Rules

| R-ID | Rule | Trigger | Behaviour | Evidence |
|---|---|---|---|---|
| **R34-3-1** | **The first group starts** | Nib x ≥ **244** (play **84**) going right: 243.2–246.0 in 8 of 8 | at once, left at **171 px/s** (170.6–171.3), constant; out at the left edge of the picture 6.5 s later. It does not follow or wait for him | T0 = 183.64, 191.94, 196.83, 226.45, 243.37, 250.02, 256.35, 263.06 |
| R34-3-1b | … by place, not by input | — | life 4 pressed Left only and stood 0.5 s at 196: the group stood still until his death | 224.07–224.9 |
| **R34-3-2** | **New groups by time** | T0 | each comes up out of the floor at 1256–1304 (≈ 0.07 s), stands a little, then slides like the first. Clock table below: a cycle of **9.60 s with 3 groups**. The same with Nib in the pit, standing, going back | every life; repeats within ± 0.03 s |
| **R34-3-3** | **They kill** | touch, from the side, from above, **also from below in the pit mouth** when his jump brings his head to floor level | bursts at once | table of deaths |
| **R34-3-4** | **Jump them in a gap only** | — | cleared in the gaps 280–376, 664–760 and 856–952. The group is 48 wide, so he must be nearly at full height over it | 188.1, 201.0, 215.3, 217.1, 238.2, 268.8, 270.7, 274.97, 277.0 |
| **R34-3-5** | **Pit P** | walking over play 568–616, from the left or the right | open from the start as far as seen, nothing moves in the picture; he drops 96 px onto 480. Harmless. From the bottom at P one jump (63) is not enough to get out (tried 4 times) | from the left 205.87, 228.85, 245.58, 252.11, 258.5, 265.14; from the right 219.93 |
| **R34-3-6** | **Way out E** | first jump at play 750 (against the right wall) | rises 63 px and comes down on a **ledge at 432**; the second jump takes him to 384 and right onto the floor. Afterwards E is solid from above: he walked and stood on it | lives 3, 5, 6, 7, 8, 9; solid: 218.4–219.6, 267.1–267.5, 273.0–273.4 |
| **R34-3-7** | **The tunnel is safe from the spikes** | — | groups pass over him standing on 480 and on the ledge (group over his place at ≈ 232.1 while he stood on 432, life 5) | lives 3, 5–9 |
| **R34-3-8** | **The last two gaps close** | Nib x ≥ **≈ 1148** (play ≈ **988**) going right: 1145, 1150 (2 of 2 who got there) | gap 1016–1112 and gap 1208–1304 fill at the same time, their right edge running **left** at **300 px/s**, 0.32 s. Solid ceiling from 920 (play 760) to the end; no crush, headroom 48 | starts 234.848, 271.655 |
| **R34-3-9** | **They open again** | **time: 2.49 s after the start of the closing** (2.488, 2.492; Nib at 841 and 836, standing) | the edges run back right at 300 px/s. The first stops at 1112 after 0.32 s, the second goes on to **1352** (0.48 s): the last gap is now **1208–1352** (play **1048–1192**), right up to the door. Once per life: crossing 988 again does nothing | 237.336, 274.147; second crossing 239.8, 277.6 |
| **R34-3-10** | **Left edge of the picture kills** | walking off left, last seen x 169 (play 9) | bursts there, not by a fall and with no spikes near | life 4, 224.87 |
| **R34-3-11** | **The door is real** | walks in, last seen 1353 | | 279.14 |
| R34-3-12 | Reset | death | one group standing at 1280, gaps as at the start | all lives |

**Spike clock** (s after T0; centre of a moving group = 1280 − 171 × (t − start)):

| Group | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|
| comes up | (stands there) | 3.24 | 6.48 | 9.24 | 12.85 | 16.09 | 18.85 |
| starts to slide | 0 | **3.48** | **6.59** | **9.60** | 13.08 | 16.19 | 19.20 |

So the starts are 3.48, 3.11, 3.01 s apart and repeat (600, 532, 515 px between groups).

### Attempts

| # | T0 | Death | At (screen x) | How |
|---|---|---|---|---|
| 1 | 183.64 | 190.52 | 681 | jumps group 1; goes back, then jumps at group 2 from 641: Jump while still under the block, only a hop, runs into it |
| 2 | 191.94 | 195.33 | 676 | group 1: Jump in the gap 632–728, but too late (feet 13 px up at the teeth) |
| 3 | 196.83 | 222.67 | 741, in the pit | goes back twice to jump groups in gap 440–536; falls into P, learns the tunnel, comes out, jumps at 215.3 and 217.1, turns round at 1093, walks left, falls into P again, jumps there as group 7 passes over the mouth |
| 4 | – | 224.91 | 169 | walks off to the left |
| 5 | 226.45 | ≈ 241.8 (not recorded) | ≈ 870–890 by the debris | first time to play 1061: gaps close, back to 841, waits, jumps groups at 234.2 and 238.1; at 1173 the next one comes up in front of him, he turns back at 239.98 with it ≈ 10 px behind him and dies in or near gap 824–920 |
| 6 | 243.37 | 247.98 | 1099 | group 2: jump at 1049, lets go of Right, comes down on it from above |
| 7 | 250.02 | 254.91 | 1024 | group 2: Jump at 1019–1024, still partly under the block: hop of 13 px, dead |
| 8 | 256.35 | 261.03 | 1054 | the same from 1023, hops, walks into group 2 |
| **9** | 263.06 | **cleared 279.14** | — | below |

Totals: spikes 7 (side or hop 4, from above 1, from below in the pit 1, not recorded 1), left edge 1 = 8.

### Winning route (last life; T = s after T0 263.056)

| Time | T | Input | Nib x (screen) | What happens |
|---|---|---|---|---|
| 263.0–265.1 | 0–2.1 | Right held | 224 → 744 | no jump needed: he is in the pit when group 1 comes |
| 265.1–266.0 | 2.1 | Right held | 767 → 910 | falls to 480; group 1 passes overhead; walks through the tunnel to its right wall |
| 266.21 | 3.15 | Jump (Right held) | 910 | up onto the ledge 432 |
| 266.68 | 3.62 | Jump + Right | 910 → 921 | out at 384 |
| 267.11 | 4.05 | Left | 916 → 844 | back into gap 824–920, waits 1.2 s |
| 268.75 | 5.69 | Jump, Right 0.07 later | 846 → 910 → 964 | over **group 2** |
| 269.2–270.4 | | Right, a tap back Left | → 1031 | waits at the left end of gap 1016–1112 |
| 270.72 | 7.66 | Jump, Right 0.03 later | 1031 → 1121 | over **group 3** |
| 271.59 | 8.53 | Right | 1133 → 1196 | **gaps close from 271.655** |
| 272.02 | 8.97 | Left held | 1196 → 836 | runs back in 1.5 s under the closed ceiling, group 4 behind him (starts 272.655; 245 against 171 px/s) |
| 273.5–274.96 | | nothing | **836** | waits; gaps open 274.147 |
| 274.96 | 11.91 | Jump + Right | 836 → 950 | over **group 4** |
| 275.80 | | Right | 959 → 1050 | waits |
| 277.03 | 13.98 | Jump, Right 0.03 later | 1050 → 1114 | over **group 5** |
| to 278.24 | | Right held | → 1286 | |
| 278.21 | 15.15 | Jump on the spot | 1286 → 1304 | in the new part of the last gap; no group was there: not needed |
| 278.94 | 15.88 | Right | 1304 → 1353 | into the door 279.14 |

After R34-3-8 fires there is no jump place right of 920 for ≈ 2.8 s; the next group forces him back to 824–920.

### UNKNOWN

- **Pit P:** always there, or opening as he comes? It is never drawn, so the video cannot show it. Every life that reached it fell in; **nobody jumped over it** (the block above it leaves only a hop).
- **Way out E:** (a) a ledge at 432 and a floor at 384 that let him through from below (one-way; my reading, both landings fit a free fall), or (b) hidden blocks that rise under him after each jump. Nobody walked over E before he had been in the tunnel, and nobody fell through it.
- **Exact limits of the tunnel and E:** from where he was stopped (741, 767, 910) and from the hops, rounded to the 48 grid; the ceiling between 872 and 920 is not seen.
- Whether a group kills while it comes up or stands at 1256–1304: nobody touched it there (taken as yes).
- Left edge: the edge itself, or an invisible thing there. One case.
- Whether group 6 could catch him at the door: he was in at T 16.08, just before it was due (16.09); none came up after the clear.
- The trigger at play 988: 1145 and 1150 with ± 3; the grid line 1152 (play 992) is possible.
- The exact place and moment of the death of life 5.

---

## S4 (three spike rows lunge at whoever comes near; the floor opens half a second after the first lunge) — cleared by the owner (slice `l34s4` = `b08_l34_c02` 88–126 s)

Owner's play, recorded passively. Times = seconds of chunk c02. Positions are screen px (capture px / 0.35; Nib ± 3, terrain edges ± 2); **play px = screen − 160**. "Nib x" = centre of his black box, standing body ≈ 14 wide. Samples ≈ 33 ms.
Devil face 90.3–92.4, Nib in the room 92.42. **4 lives, 3 deaths, 1 clear** through the door, last seen 122.30, gone 122.33 (no Skip). The next stage follows (Nib at another height from 125.74).

**In one breath:** a flat floor with four rows of three spikes and a door. Here the bare floor is safe (unlike S1) and the spikes are the enemy. Row 1 is honest. Row 2 hops 24 px to the right, into his landing place, as he comes near, and hops back, and 0.5 s later
the floor tile in front of it is gone. Row 3 lunges 24 px towards him and goes back. Row 4 first creeps **away** from him, so that he jumps too short, then rushes back under him, and at last races right up to the door. Whoever keeps running and jumps each row once is through.

### Geometry (px; 48 px grid)

| Element | screen x | **play x** | y | Notes |
|---|---|---|---|---|
| Floor | whole width | 0–1280 | top **288**, bottom **432** (144 thick), empty below | **safe** wherever he stood |
| Spawn | 271 | **111** | feet 288 | no block |
| Row 1 | 488–536 | **328–376** | teeth ≈ 274–288 | 3 teeth; never moves |
| Floor tile **G** (goes away) | 632–680 | **472–520** | 288–432 | whole thickness; right against row 2 |
| Row 2 | 680–728 → 704–752 → back | **520–568 → 544–592 → back** | | hops right |
| Row 3 | 872–920 → 848–896 → back | **712–760 → 688–736 → back** | | hops left |
| Row 4 | 1064–1112 → 1100–1148 → 908–956 → 1256–1304 | **904–952 → 940–988 → 748–796 → 1096–1144** | | goes three ways; its end touches the door frame |
| Door | 1304–1352 | **1144–1192** | 240–288, on the floor | real |

```
y 240                                                                            [D]
y 288 =[N]=========^^^======|G |^^^=========^^^=========^^^======================[D]===
play   111      328 376  472 520 568     712 760     904 952                 1144 1192
                  row 1   gap  row 2        row 3       row 4
```

### Rules

| R-ID | Rule | Trigger | Behaviour | Evidence |
|---|---|---|---|---|
| **R34-4-1** | **The bare floor is safe** | — | stands up to 1.6–2 s on it, walks everywhere between the rows | all lives |
| **R34-4-2** | **Row 2 hops right and back** | **Nib's x reaches ≈ 620 (play ≈ 460)**, 60 px before the row, at once | +24 px at ≈ 300 px/s (0.08 s), waits ≈ 0.1 s, back at 300. Whole hop ≈ 0.25 s | 4 of 4: 95.61, 101.03, 108.61, 119.52 |
| **R34-4-3** | **Floor tile G disappears** | **0.50 s after the start of row 2's hop** (a timer; not his place) | its left edge stays, the hole grows **from its right edge (680) to the left (632)** at ≈ 300 px/s, 0.16 s, over the full thickness; stays open for the rest of the life | first seen 96.130, 101.561, 109.131, 120.056: each 0.50 s after the first moved sample (95.629, 101.060, 108.629, 119.555). Nib was standing on it (life 1), jumping back left of it (2), already behind row 2 (3, 4) |
| **R34-4-4** | **Row 3 hops left, towards him, and back** | **x ≈ 813 (play ≈ 653)**, 59 px before the row, at once | −24 px at ≈ 300 px/s, waits ≈ 0.1 s, back. No hole follows | 2 of 2: 110.82, 120.31 |
| **R34-4-5** | **Row 4 creeps away, rushes back, then races to the door** | **x ≈ 1007 (play ≈ 847)**, 57 px before the row, at once | (a) **right 36 px at ≈ 76 px/s, ≈ 0.48 s**; (b) no pause, **left 192 px at ≈ 300 px/s, 0.64 s**, over row 3's right part; (c) waits ≈ 0.2 s; (d) **right 348 px at ≈ 465 px/s, ≈ 0.75 s**, stops against the door frame and stays. Whole run ≈ 2.1 s | 2 of 2: 115.15, 121.10; the same path and times, though Nib was dead in one and running to the door in the other: **a fixed path, it does not follow him** |
| R34-4-6 | The triggers are places, not buttons | — | row 2: Right just pressed (life 1), coasting with nothing held (2), Right held (3, 4). Row 3: coasting (3), Right held (4). Row 4: at the start of a jump (3), walking (4). Standing at 619 for 0.4 s and at 1004–1006 for 1.6 s, and a jump on the spot there (114.44): nothing | |
| R34-4-7 | Row 2 only once per life | crosses 620 again at 104.47 | no second hop | life 2; rows 3 and 4: not tried |
| **R34-4-8** | **Row 4 kills** | its teeth reach his body: row's left edge ≈ 1037 against his right side ≈ 1036 | bursts at once; row 4 finishes its path | life 3, 115.93 |
| R34-4-9 | The hole kills | falls through | bursts below the screen floor, last seen feet 611–614 (≈ 0.65 s after leaving the floor) | lives 1, 2 |
| R34-4-10 | The door is real | walks in on the floor | grey shadow in it, teeth close; row 4 arrives when the door is already gone | 122.33 |
| R34-4-11 | Everything resets on death | | floor whole, rows home at the respawn, ≈ 1.7–2.0 s after the death | all |

**Nib:** ≈ 255 px/s, jump ≈ 63 px, ≈ 0.43–0.47 s in the air, ≈ 105 px far; after letting go of Right he slides ≈ 15 px on. Usual values.

### Attempts

| # | From | Death | At (screen x) | How |
|---|---|---|---|---|
| 1 | 92.42 | 96.98 | 646 → hole G | jumps row 1, small steps; Right tap from 619: row 2 hops; he stops at 644, **on tile G**, and stands. 0.5 s later the floor goes from under him |
| 2 | ≈ 98.8 | 105.29 | 641 → hole G | coasts over 620 (row 2 hops), jumps **back left** at 101.33, lands safe at 582 beside the new hole. Then short Right taps towards its edge (610, 619 …): the last one slides him in. The hole was there, he just walked into it |
| 3 | ≈ 107.0 | 115.93 | 1029 ← row 4 | rows 1 and 2 in one run; stops at 781; steps to 816 (row 3 hops), waits, jumps it 112.67; stops at 1004 for 1.6 s, one jump on the spot; jumps 115.14 with Right for only one or two samples, row 4 creeps away, he turns back with Left in the air, lands at 1029 at 115.61 and **stands**: row 4 comes back and hits him 0.3 s later |
| **4** | ≈ 117.6 | **cleared 122.33** | — | below |

Totals: hole G 2, row 4 1.

### Winning route (life 4): Right held from 118.12 to the door without a break, four jumps

| Time | Input | Nib x (screen / play) | What happens |
|---|---|---|---|
| 118.12 | Right down | 276 / 116 | runs |
| 118.89 | Jump | 462 / 302 | over row 1, lands 581 at 119.35 |
| 119.53 | — | 621 / 461 | row 2 hops right (704–752) |
| **119.61** | **Jump** | 643 / 483 (from tile G) | over row 2, which is back home by 119.76; lands 753 at 120.06, 1 px beyond row 2's farthest reach |
| 120.06 | — | 753 / 593 | tile G opens behind him |
| 120.31 | — | 813 / 653 | row 3 hops left (848–896) |
| **120.36** | **Jump** | 826 / 666 | over row 3, lands 938 at 120.82 |
| 121.10 | — | 1007 / 847 | row 4 starts to creep right |
| **121.21** | **Jump** | 1030 / 870 | passes over row 4 while it still creeps; it turns back under him at ≈ 121.57 (1100–1148). At 121.63 his feet are at 271 (≈ 3 px above the tips) over its right end; lands 1141 at 121.66, ≈ 11 px clear |
| 121.66–122.30 | Right | 1141 → 1301 | row 4 runs away to the left; he walks into the door, 0.13 s before row 4 sets off back to the right |

From row 4's trigger to the door he needs 1.2 s; row 4 is back at the door only ≈ 2.1 s after the trigger. So there are ≈ 0.8 s to spare, but not for one who stops.

### UNKNOWN

- **Whether rows 1, 2 and 3 kill.** Nobody touched them (nearest: he landed at the edge of row 1 at 541 and lived). Only row 4 is proven. They look the same, and he treated them all as deadly.
- Whether row 4 kills in its last run to the right (nobody was there); by its look and by life 3 it should.
- Whether the triggers work high in the air (all seen on the floor or just at take-off), and whether they are strips at a place or a distance to the row (57–60 px): the same here, for the rows are at home each time.
- Whether the hole's timer starts from row 2's hop or from a zone of its own at the same place: always 0.50 s, cannot be told apart.
- Whether the hole can be jumped once open: 48 px wide, but row 2 stands right behind it, so 96 px together with a jump of ≈ 105; nobody tried (life 2 fell in first).
- Rows 3 and 4 a second time in the same life: not tried.

---

## S5 (the floor behind the spikes drops away into a deep spiked pit; hopping three spike groups on its bottom turns the bottom into a lift; at the top the right half of the ceiling grows teeth, so he must ride up on the left) — cleared by the owner (slice `l34s5` = `b08_l34_c02` 122–184 s)

Owner's play, recorded passively. Times are seconds of c02. Positions are screen px (capture px / 0.35; Nib ± 3, terrain edges ± 2); play px = screen − 160. "Nib x" = centre of his black box, body ≈ 14 wide, 40 high standing. Samples ≈ 33 ms.
Room visible from **125.74**, first input 127.94. **7 lives, 6 deaths, 1 clear** through the door at **179.10–179.14**, not with Skip. Advertisement from ≈ 180.6.
Recording holes over 0.1 s: 130.58–130.90, 133.74–133.96, 156.18–156.41, 163.90–164.18 (the last one covers the start of the pit in life 7; computed back from the speed).

**In one breath:** a low corridor, one group of three spikes, the door in sight. As he jumps over the spikes the whole floor behind them, 720 px, falls away faster than he does, and teeth come up at its bottom. He must keep Right held to clear the first, wide field of teeth,
then hop over two groups; the jump over the third one starts the lift: teeth in, the whole bottom goes up, past the corridor floor, until there is just room for him under the ceiling. There the right half of the ceiling grows teeth: who rode up on the right dies. 1.5 s later the lift
goes down to floor level and stays: the corridor is whole again and nothing more happens on the way to the door.

**All spikes kill here and all bare floor is safe** (not the swapped world of S1). The exception is time: the pit teeth are gone as soon as the lift starts.

### Geometry (px; 48 px grid)

| Element | screen x | **play x** | y | Notes |
|---|---|---|---|---|
| Corridor | 200–1400 | **40–1240** | ceiling 48, floor **144** | closed at both ends; 96 high |
| Spawn | 271 | **111** | feet 144 | |
| Front spikes | 488–536 | **328–376** | teeth 130–144 | 3 teeth; there from the start; **kill** |
| Pit | 536–1256 | **376–1096** | 144 → bottom **576** | 720 wide (15 tiles), 432 deep; straight walls |
| Pit teeth G1 | 536–680 | **376–520** | teeth 562–576 | **3 tiles, 9 teeth** |
| bare b1 | 680–776 | 520–616 | 576 | landing place, 2 tiles |
| G2 | 776–824 | **616–664** | 562–576 | 1 tile, 3 teeth, like all that follow |
| bare b2 | 824–872 | 664–712 | | |
| G3 | 872–920 | **712–760** | | |
| bare b3 | 920–968 | 760–808 | | |
| G4 | 968–1016 | **808–856** | | the lift trigger is over it |
| bare b4 / G5 / b5 / G6 / b6 | 1016–1064 / 1064–1112 / 1112–1160 / 1160–1208 / 1208–1256 | 856–904 / **904–952** / 952–1000 / **1000–1048** / 1048–1096 | | nobody got there before the lift started |
| Lift at its top | **488–1304** | **328–1144** | top **96** | wider than the pit: above floor level it also covers the front spikes and reaches to the door frame. 48 px of room are left under the ceiling, Nib is 40 |
| Ceiling teeth | 1016–1400 | **856–1240** | 48 → 62 | 8 tiles, 24 teeth; only at the lift's top |
| Door | 1304–1352 | **1144–1192** | 96–144 | real; its top is level with the lift's top |

```
y  48  ______________________________________________________vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv     (teeth only while the lift is at the top)
y  96        - - - - - - - - - - lift top - - - - - - - - - - - - - - - - - - - -[D]
y 144  ==N=====^^^|                                                        |======[D]====
                  |                      pit                               |
y 576             |^^^^^^^^^______^^^___^^^___^^^___^^^___^^^___|
play  40 111  328 376      520   616 664 712 760 808 856 904 952 1000 1048 1096  1144 1192 1240
                 ^ 364 opens the pit          ^ 820 starts the lift
```

**Nib:** usual: ≈ 245–250 px/s, jump ≈ 57–65 px (feet 576 → 511), ≈ 0.43 s, ≈ 100 px far; falls at most 600 px/s. Pressing Jump and Right together or Right one sample later makes no difference.

### Rules

| R-ID | Rule | Trigger | Behaviour | Evidence |
|---|---|---|---|---|
| **R34-5-1** | **The front spikes kill** | falls into them | bursts | lives 1 (523, last feet 126) and 5 (524, last feet 120) |
| **R34-5-2** | **The floor behind them falls away** | **Nib's place: x ≥ ≈ 524 (play 364)** going right; always in the jump over the spikes | no delay. The whole floor 536–1256 goes down as one piece at **600 px/s**, 144 → 576 in **0.72 s**, once | computed Nib x at the start: 524, 524–525, 525, 524, 523, 523 (lives 2–7). Take-off places 456–473 differ, buttons too |
| R34-5-2b | … it does not open | he stays left of 524 | life 1 died at 523 and the floor stayed (watched to 134.3). Life 5 died at 524 in the same sample: it opened, and went on to the bottom with him dead | 133.14 against 157.99 |
| **R34-5-3** | **The pit teeth come up only at the end** | the floor nearly down (≈ 10 px before 576) | out in ≈ 0.02–0.03 s. This is why some pictures show a pit without teeth: the floor is still falling. The same 24 teeth in every life | first seen 136.50, 140.91, 148.69, 158.69, 161.09, 164.78 |
| **R34-5-4** | **All pit teeth he touched kill** | falling (G1) or walking (G2, G4) into them | bursts. Standing with the body just overlapping the drawn edge (967 at G4 for 1.2 s) is harmless, one step more is not | life 2 G1 at 629; life 6 G2 at 779; life 3 G4 at 967 |
| **R34-5-5** | **The bare pit floor is safe** | — | stood on b1 (750–759), b2 (825–861), b3 (930–967) for up to 1.3 s; no time limit seen (life 3 spent 4.4 s down there) | lives 3, 4, 7 |
| **R34-5-6** | **The bottom becomes a lift** | **Nib's place: x ≥ ≈ 980 (play 820)** going right, in the jump over G4 (computed 980 and 981; feet ≈ 525) | no delay. All pit teeth go in at once (≤ 0.05 s), the whole bottom rises at **300 px/s**, 576 → **96** in **1.6 s**, without stopping at the corridor floor. He lands on it and is carried; he can walk on it over the places where teeth were | starts 152.69, 168.12. Not by time: life 3 stood at 967 and nothing came |
| **R34-5-7** | **The ceiling teeth** | the lift arrives at the top | come out of the ceiling x ≥ 1016 in ≈ 0.07 s (first seen 154.31, 169.73) | lives 4, 7 |
| **R34-5-8** | **They kill him who stands under them** | on the lift at its top, x 1029 | his head is at 56, the tips at 62: no way to survive below them | life 4: stood still at 1029 all the way up, dead 154.31 |
| **R34-5-9** | **Left of them the top is safe** | x < 1016 | he stands and walks under the bare ceiling, not crushed | life 7: 844 → 761, for 1.5 s |
| **R34-5-10** | **The lift goes down again to floor level** | **time: 1.5 s after it arrived** (1.51, 1.50), whether he is alive or dead | ceiling teeth in (≤ 0.05 s), 300 px/s, 96 → 144 in 0.16 s, **stays there**: the corridor is whole again, front spikes visible again | 155.80, 171.22 |
| **R34-5-11** | **Then nothing more** | — | he walks and jumps 744–1301 to and fro over the closed floor for 7 s: no trap | life 7, 172.2–179.1 |
| **R34-5-12** | **The door is real** | walks into it from the left | last seen 1301; his grey shadow stands in it, teeth close, door gone ≈ 179.9 | 179.14 |
| R34-5-13 | Everything resets | death | floor whole; he stands again 1.3–2.1 s after the burst | all lives |

**Way out of the pit:** only the lift. It is 432 deep; nobody tried the walls.

### Attempts

| # | First seen | Death | At (screen x) | How |
|---|---|---|---|---|
| 1 | 125.74 | 133.17 | 523 → front spikes | tries jumps on the spot and to the left first; then jumps too early (from 433) |
| 2 | 134.63 | 136.60 | 629 → G1 | pit opens; lets go of Right at ≈ 615, drops straight into the wide teeth |
| 3 | 138.04 | 145.55 | 967 → G4 | holds Right, lands at 741; hops G2 and G3; then steps right instead of jumping |
| 4 | 146.96 | 154.31 | 1029 → **ceiling teeth** | hops G2, G3, G4; stands still on the lift |
| 5 | 156.41 | 158.02 | 524 → front spikes | jumps too early (from ≈ 436); the pit opens in the same moment |
| 6 | 159.35 | 161.47 | 779 → G2 | holds Right too long after landing, walks into G2 |
| **7** | 163.03 | **cleared 179.14** | — | below |

Totals: front spikes 2, G1 1, G2 1, G4 1, ceiling teeth 1 = 6.

### Winning route (life 7)

| Time | Input | Nib x (screen) | What happens |
|---|---|---|---|
| 163.07 | Right held | 281 → 467 | |
| 163.83 | Jump + Right | 467 | over the front spikes; **≈ 164.06 the floor falls** (523) |
| to 164.95 | **Right held in the whole fall** | → 741 | lands on b1 behind G1, stops at 750 |
| 165.45 / 165.52 | Right / Jump + Right | 754 / 770 → 847 | over G2 |
| 166.15 | Jump, Right 0.03 later | 847 → 930 | over G3 |
| 167.32 | Right (tap) | 939 → 961 | up to G4 |
| 168.03 | Jump, Right 0.03 later | 961 → 1053 | over G4; **168.12 the lift starts** (981); he comes down on it, stops at 1064 |
| **168.79–169.65** | **Left held** | 1064 → 844 | walks left on the rising lift, past 1016 at 168.97; lift at the top 169.72, teeth on the right |
| 170.5–170.75 | Left (tap) | 844 → 761 | waits |
| 171.22–171.38 | — | 761 | lift down to the corridor floor |
| 172.2–178.9 | to and fro, then Right with jumps | 761 → 1174 → 744 → 1301 | cautious, not needed |
| 179.10 | Right held | 1301 | into the door |

He has 1.6 s from the lift's start to get left of 1016; from 1064 that takes ≈ 0.25 s, he began after 0.67 s.

### UNKNOWN

- Whether the two triggers (524, 980) hold at any height: every crossing was in a jump.
- Whether the pit opens or the lift starts a second time: after the lift he never went back left of 744, but he crossed 980 three times (twice going right) without effect.
- Whether going right instead of left on the rising lift can save him: the ceiling teeth reach over the door to the right wall, and the pit wall ends only 0.16 s before the top. Not tried.
- Staying on the lift under the right half but in the few px at its edge (1009–1023): not tried.
- G3, G5, G6 as killers: by inference (same look, same rows); nobody touched them. The pit walls, b4–b6 before the lift, and the floor right of the door: not touched.
- Whether jumping under the ceiling teeth line or while the lift comes down does anything: not tried.
