# Reference L46: measured notes (Batch 16, owner's play, passive recording)

> Built as our Level 046 "All the Way Up"; **renumbered Level 050 on 2026-12-25** (the last level of the game). The R46-n-k ids name this reference level and stay.

Status: **5 / 5 stages measured** (one agent per stage). Recorded 2026-12-24, the owner played, Claude recorded passively; **all five stages cleared through the door, none with Skip.**
Captures: `~/qaplay-runs/batch16/` (`b16_l46_c01` to `_c13`), on the home Mac only (`MacBook-Pro-cua-MAC-2`), not in git.
Units: each stage names its own.

**The level's idea: a climb.** Hardly anything kills; what goes wrong costs height and time.

| Stage | The climb | Lives / time |
|---|---|---|
| S1 | a zigzag of floors with holes and a false door | 1 life, 177 s, about 10 costly falls |
| S2 | steps he cannot see, then two corridors with a pillar that runs | 1 life, about 247 s, 16 setbacks |
| S3 | a narrow tower from spring to spring | 1 life, about 490 s, 41 climbs that ended on the floor |
| S4 | round a tower, hatched squares send him to the other side | 1 life, about 300 s |
| S5 | one mountain, about 4,700 px high, no saved place | 1 life, about 27 minutes |

**The end of the game** (`b16_l46_c13` from 136 s; once more in `~/qaplay-runs/batch17/b17_l47_c01` from 61 s): after the last door he comes up a shaft into open country, the sides close in on him until only a strip is left,
two eyes and "To Be Continued…" appear, then the map. There is no Level 47.

---

## S1 (four corridors in a zigzag, floors that go): cleared by the owner through the door in one life (`b16_l46_c01`, slices `l46s1_*`)

Times are seconds of b16_l46_c01. First input about 15.97, in the door **192.57** (door shuts to 193.6, advert 194.3): **176.6 s, one life, no death, no Skip**. About 10 costly falls and 4 small slips.
Units: play px = screen px − 160. Nib's run about 250 px/s, jump 57 high. Edges ± 3, times ± 0.05.

**In one breath:** nothing kills; he goes right, left, right up a zigzag to a door at the top right, and on every corridor a piece of floor lets him down one or more storeys: a fake floor in the first, a pillar that shoves him down the shaft, a floor that runs away behind him, a hole that opens ahead of him, and a door whose floor is missing while the real one comes out of the wall on the other side.

### Geometry (play px, 48 px grid, x = 41 + 48k)

| Element | x | y | Notes |
|---|---|---|---|
| Bottom corridor | 951–1241 | floor 576 | step 903–951 at 528; the way back to corridor 1 |
| Hidden tunnel | about 183–903 | floor 576 | under corridor 1, drawn as solid ground until he is in it |
| Corridor 1 | to 903 | floor 480, ceiling 384 | the fake floor at about 183–231 |
| Left steps | 89–137 / 41–89 | 432 / 384 | up to corridor 2 |
| Corridor 2 | 137–1097 | floor 336, slab 336–384 | |
| Pillar | 1001–1097 | 288–336 | two halves: inner 1001–1049, outer 1049–1097 |
| Corridor 3 | to 1001 | floor 192, slab 192–240, space 144–192 | |
| Left ledge | 137 | 144 | up to the roof |
| Roof (top corridor) | 183–1143 | floor 48 | |
| Door pocket | 1145–1241 | floor 144 | block 1097–1241 × 144–192 under it |
| Right shaft | 1097–1241 | from the pocket's block to the bottom | |
| Visible door | 1193–1241 | 144 | false |

### Rules

| Id | What | Set off by | Same each time | Evidence |
|---|---|---|---|---|
| R46-1-1 | Fake floor in corridor 1, x about 183–231, cannot be seen. Below it he walks the hidden tunnel to the right; the step at 903–951 opens when he is at about 850 and shuts when he is past about 1000–1014 | place, always there | yes | falls 20.0, 29.4; step opens 24.71, 35.78; jumped over 55.3, 164.2 |
| R46-1-2 | Pillar: the inner half rises 288 → 240 in about 0.07 s, waits 0.30–0.37 s, slides right over the outer half at about 170 px/s and shoves him into the shaft. He has to jump onto it; about 1.33 s later it is gone, and the base fills up again at 250–300 px/s | standing on the outer half (x about 1055 or more) | yes, 10 times | 50.36, 61.19, 64.95, 71.7, 91.03, 103.1, 115.6, 126.3, 170.1, 173.9 |
| R46-1-3 | Corridor 3 goes behind him: the right end draws back at 120 px/s for 1.9–2.0 s to about x 750, then all but a piece 569–711 is taken at about 665 px/s; the left end reaches 137–200 about 2.77 s after the start; about 0.8 s later it grows back from the left at about 450 px/s | passing (or landing at) x about 860–868; from then on a clock | yes | started late at 82.8, caught at 85.5; got through 77.1, 131.6, 147.0, 178.8 |
| R46-1-4 | Roof: gap 857–905 opens ahead of him in 0.14 s, shut after about 1.0 s; about 2.0 s after the start it opens again, 857–953, shut at about 3.5 s; then nothing | x about 747–753 on the way right | yes | 81.97, 140.45, 151.51, 182.74 |
| R46-1-5 | The visible door is false and the floor before it (x about 1190 and more) is none: he falls to the very bottom. After about 0.77 s in the pocket the real door slides out of the wall at the left, 1143 → about 1097–1100, at about 90 px/s | walking to the door / standing in the pocket | twice | fell 158.9; door 157.46 → 158.23, 191.29 → 192.06; in it 192.57 |

### Falls

| Cause | Times | Cost each |
|---|---|---|
| Fake floor (R46-1-1) | 20.0, 29.4 (jumping while in it does not help) | 9–12 s |
| Pillar, to the bottom (R46-1-2) | 51.1 | 10 s |
| Pillar, small slips to corridor 2 | 62.2, 65.9, 171 and one more | 3–7 s |
| Corridor 3 (R46-1-3); a jump to the ledge too early bumps the ceiling | 85.6, 96.2, 108.0, 120.6 | 10.4, 11.7, 12.5, 10.9 s |
| Roof (R46-1-4) | 82.5 (first gap), 142.6 (second, wide one) | about 9 s, and corridor 3 again |
| False door (R46-1-5) | 158.9 | 32 s |

**Winning route:** jump over x 183–231; on the pillar go to the outer half, jump onto the inner one as it comes, up; run left without a stop and jump from the last piece to the ledge; on the roof stand still before 857 until both gaps have come and gone (151.5–155.2, 182.7–186.4); in the pocket stand still until the real door is out, and go left.

### UNKNOWN
- Whether the fake floor is there from the start or only from his first run. He never stood beside it.
- Whether corridor 3 starts by his place or by his landing; both fit the four starts.
- Whether the visible door could be entered at all; he fell before he got there.
- Whether the roof's gaps come a third time after a longer wait.
- The jump over the fake floor at about 41.2 is not certain in the picture.

### Ours (046·1): numbers after the build
Clean climb by the pillar 16.2 s, by the step 12.5 s. Take-offs 10 frames or more on the pillar way, 6 on the step; the jump on the pillar 19 frames. After a fall into the first gap the whole life takes 14.5 s, by the lift.

---

## S2 (a climb over things he cannot see, then two corridors with a pillar that runs): cleared by the owner through the door (recording `b16_l46_c01` 225.3 s to its end, `b16_l46_c02` 0 to 232.95 s)

Units: play px (screen px − 160), y 0 = the floor of corridor A, y grows downwards; a value read from 0.35 scale is good to ± 3. Times are seconds of c02 unless "c01" stands before them.
**No death at all: nothing in this stage kills. 1 life, 16 setbacks (10 long falls, 1 push-out, 4 drops through a tile, 1 fall from the rungs), about 247 s from the first key (c01 226.3) to the door (232.95).** The camera follows him up and down; the room is 1280 wide and about 1000 high.

**In one breath.** He runs right along the floor, climbs three thin rungs at the right end to a long shelf, runs back left, and near the middle an invisible spring throws him three times as high as he jumps. There he lands on steps nobody can see, jumps from one to the next to the left over an invisible hole, and gets into corridor A. A pillar comes out of the right wall and pushes him all the way back unless he jumps it at one place. Corridor B above it has a hole in its floor that opens before his feet and drops him back in front of the pillar. Rungs at the left end jump sideways under him; at the top a last pillar runs at him from the door and dives under him.

### Geometry
| Thing | x | y | Note |
|---|---|---|---|
| Floor | 40 – 1240 | 577 | he starts at x 353 |
| Ledges at the left wall | 40 – 86 | 406 – 454, and a low step at 554 | way up to the shelf without the rungs |
| Shelf | 137 – 1191 | 383 – 431 | |
| Rungs 1 (three) | 1194 – 1237 | 529, 480, 431 | drawn only when he comes near (R46-2-1) |
| Spring, invisible | 721 – 768 (feet centre 711 – 773) | 383 | nothing at all is drawn |
| Step 1, invisible | about 650 – 700 | 289 | stood on once (4.99 – 5.39) |
| Step 2, invisible | about 590 – 645 | 240 | |
| Step 3, invisible, long | about 233 – 580 | 191 | walked from 350 to 224 without a break (25.07 – 25.61) |
| Hole in it | about 185 – 233 | – | he falls at centre 193 – 224 (seven times) |
| Step 4 | about 160 – 185 | 191 | stood at centre 176 – 181 |
| Step 5 | about 125 – 160 | 143 | stood at 136 and 153 |
| Steps 6 and 7 | about 125 – 185 | 94 and 49 | 49 also catches him when the pillar pushes him out of the corridor |
| Corridor A floor | 186 – 1240 | 0 – 48 | height inside 97 |
| Corridor B floor | 186 – 1143 | −143 – −97 | one tile of it, 617 – 663, opens |
| Steps between A and B | 1143 – 1191 and 1191 – 1240 | −49, −97 | at the right |
| Slab under the door | 186 – 1240 | −337 – −240 | door at about x 908 |
| Rungs 2 (three) | 89 – 131, after the move 137 – 180 | −191, −240, −289 | |

### Rules
| Id | Rule | Seen |
|---|---|---|
| R46-2-1 | The rungs at the right are not there until he comes within about 110 px (centre about 1090, going right); they are one-way (he jumps up through them) and go again when he walks away (centre about 970 on the shelf). | 17.7, 20.7; every climb |
| R46-2-2 | The spring throws him by itself as soon as he steps on it, jump or no jump: 186 px high (a jump is 62). If he lands on it again it throws again. | 17 throws |
| R46-2-3 | The steps over the wide space are never drawn, not even while he stands on them. They do not move and do not break. | all crossings |
| R46-2-4 | There is one hole in the row, at 185 – 233: he falls back to the FLOOR (577), a whole climb lost. Fell too far left (centre under about 90) he lands on the ledge at 406 instead and is back on the shelf after one jump. | falls below |
| R46-2-5 | Going right past x about 707 in corridor A brings a pillar 48 wide and as high as the corridor out of the right wall. It runs left at 300 px/s (he walks 247) to the left wall and is gone. It pushes, it does not kill: caught, he is pushed out over the left end and lands on step 7. | 7 starts: 150.4, 157.4, 167.1, 187.6, 195.9, 206.1, 214.1 |
| R46-2-6 | **It can be jumped only at one place:** when he jumps close to it while it is between about x 690 and 590 it sinks to half its height (48) and he gets over. At 152.7 he jumped it at x 480: it stayed full and pushed him out; at 152.0 – 152.4 it went by the same place without a jump of his and stayed full. | 6 of 7 passed |
| R46-2-7 | In corridor B, the tile 617 – 663 of the floor goes when he comes from the right (centre about 680); it is back after 1.5 s, by the clock. He falls into corridor A, left of the place that sets off the pillar: one more round. Jumped over at 220.5 – 220.9, or waited for (177.8) and jumped at 179.4. | 165.4, 177.8, 194.7, 202.75, 213.2, 220.5 |
| R46-2-8 | Jumping from the top rung of rungs 2 moves all three 49 px to the right at once: straight up he falls through (183.7, down to step 7, corridor A again); jumping right he lands on them (226.3). | 2 tries |
| R46-2-9 | On the top, at centre about 429 a pillar comes up out of the floor just before the door (857 – 903), runs left at 300 px/s and **dives into the floor before it reaches him** (at about 600), comes up behind him (at about 450) and goes on. He stood still at 467. What happens to somebody who runs into it: UNKNOWN. | 228.3 – 231.4 |

### Speeds
Walk 247 px/s; jump 62 high, about 125 far, 0.5 s in the air; spring 186 high; fall at most 600 px/s; pillars 300 px/s; the camera is with him within about 0.3 s.

### Falls and what they cost
| Fall | From | Where | Back at the same height |
|---|---|---|---|
| 11.0 | jump at 241 → 199 | hole, floor | 23.6 (12.6 s) |
| 25.6 | walked off at 224 | hole, floor | 37.5 |
| 38.1 | jump from about 250 | hole, floor | 49.7 |
| 50.8 | hole, centre 224 → 193 | floor | 61.8 |
| 65.3 | from step 4, jumped on to the left past step 5 | ledge 406, then slid off the shelf's end to the floor (67.0) | 77 |
| 78.8 | hole, 216 | floor | 89.5 |
| 91.8 | hole, 196 | floor | 102.4 |
| 105.3 | from step 5 jumped left instead of straight up | ledge 406, then off the shelf's end (106.8) | 116 |
| 117.5 | hole, 210 | floor | 128 |
| 130.3 | from step 4 too far left | ledge 406, off the shelf's end (131.8) | 141.5 |
| 153.9 | the pillar pushed him out of corridor A | step 7 | 155.0 |
| 165.4, 194.7, 202.8, 213.2 | the hole in corridor B | corridor A | 7 to 10 s each |
| 183.8 | the rungs moved | step 7 | about 38 s |

So ten long falls (to the floor or the ledge) of 10 – 13 s each made up half of the stage, then one push-out, four drops through corridor B and one fall from the rungs.

### The winning way
Rungs 1, shelf, spring, step 2 (601 – 633), step 3, jump from 247 over the hole to 153 (143.7 – 144.1), straight up twice, corridor A, jump the pillar at 690 – 700 (215.7), steps at the right, jump the opening tile (220.5), wait at 216, rungs 2, from the top one to the right (226.0), stand still at 467 while the pillar dives by, door at 232.95.

### UNKNOWN
Whether the pillar at the top pushes; the exact edges of the invisible steps (± 12); whether the pillar of corridor A can also be jumped by somebody standing right under the tile that opens; what happened to rungs 2 afterwards (they were back at 184.9, about 1.2 s after they moved, when he had gone).

---

# Reference L46 S3 (measured 2026-12-24)

Source: `~/qaplay-runs/batch16/` b16_l46_c03 32 s to its end, c04, c05 to 40.6 s (560 x 252, scale 0.35, about 33 ms a sample). The clearing climb (c05 5 - 42 s) was
read frame by frame, the rest every 0.4 s, the turns of the niche every 0.17 s. Play px, floor 576, y < 0 = above the first screen.

**In one breath:** a tower 530 wide and 1370 high, climbed from spring to spring; every spring throws equally high and as often as he likes; one row of springs slides;
the door at the top stands in a niche that turns away when he comes to its open side. Nothing kills. 8 min 12 s, 41 climbs that ended on the floor, then the clear.

## Geometry (play px, tops)

| y | What | x |
|---|---|---|
| 576 | floor; a spring in it | 374 - 906; spring at 832 |
| 423 | block 45 x 45 with a spring | 666 - 711 |
| 280 | block with a spring | 520 - 569 |
| 140 | **the row**: small flying springs, 148 apart, 3 or 4 to be seen | slides over the whole width |
| -9 | block at the right wall | 857 - 906 |
| -106 | block | 569 - 614 |
| -154 | block | 760 - 809 |
| -203 | block at the left wall | 374 - 423 |
| about -390 | flying spring at the left wall | about 387 |
| -451 | two blocks | 520 - 569, 711 - 760 |
| -509 | block at the right wall | 857 - 906 |
| -560 | two flying springs side by side | 571 - 611, 620 - 660 |
| -700 | two flying springs | 471 - 520, 760 - 809 |
| -789 | slab of the niche, 47 thick; on it the door (one half) and a wall up to the ceiling (other half) | 569 - 663 |

## Rules

| id | Rule | Seen |
|---|---|---|
| R46-3-1 | Every spring throws him 170 - 189 pt up in 0.37 - 0.43 s, at every landing, without end. He bounces on one spot to get things in line | c05: every single throw; 17.2 - 18.9, 26.0 - 28.2 s on the spot |
| R46-3-2 | Flying springs are open from below: he goes up through them and is thrown when he comes down on them, also in the middle of a rise that has just carried him over (two throws in one rise: 306 - 371 pt) | c05 14.4, 24.1, 32.5, 37.2 s |
| R46-3-3 | The row slides to the right at 33 pt/s and comes in again at the left; it never stops or turns | c05 5 - 23 s, c03 |
| R46-3-4 | Nothing else in the tower moves, opens or gives way when he comes. The blocks are solid from below: his head stops there | c05 against c03, c04 |
| R46-3-5 | He steers in the air at his running speed, about 243 pt/s; from the floor he jumps 66 pt | c05 13.7 - 14.2 s |
| R46-3-6 | The niche is open to the right. When he comes in front of the open side at the height of the door (x about 730 - 790) it turns within 0.3 - 0.4 s and is open to the left | c04 61.5 s, 139.5 s, c05 37.9 s |
| R46-3-7 | About 6.2 s after that it turns back by itself, slowly (1.7 - 2 s), wherever he is | c04 67.6 - 69.3 s, 145.8 - 147.8 s |
| R46-3-8 | Nothing kills; what he misses lets him fall, to the next thing under him or to the floor | all |

## The falls (41 climbs of more than 250 pt that ended on the floor)

| Highest | How many | Where he missed (read from the height, not looked at one by one) |
|---|---|---|
| 277 - 357 | 12 | from the second block to the row: no spring of the row was there |
| 569 - 637 | 18 | over the row, before the blocks at -106 / -154 / -9 |
| 880 - 926 | 8 | between the blocks and the left wall, -203 to -451 |
| 1403 - 1454 | 3 | at the door: the niche had turned (c03 82 s, c04 63 s, 139 s) |

So 38 look like his own misses (nothing there moves but the row); only the last three have to do with a trick. The time went into repetition, not into anything to find out.

## The winning route (c05 23 - 40.6 s)

Floor spring - right block - left block - row at its left end - blocks at -106, -154 - right wall - -154 - -106 - left wall - flying spring -390 - the pair in the middle - right block -451 -
right wall -509 - flying spring right -700 - in front of the door: it turns (37.9 s) - down to the block -451 - the pair - flying spring left - into the niche from the left (40.6 s, 2.7 s after the turn).

## UNKNOWN

- How near he has to come for the niche to turn: only the places above are seen.
- Whether it also turns away on the left side: he was there only within the 6 s.
- Whether holding Jump changes a throw: he never held it on a spring.
- What the row does at its first start (the stage begins behind a transition).

---

## S4 (round the tower: hatched squares that send him to the other side): cleared by the owner (recording `b16_l46_c05` 63.6 s to its end, `b16_l46_c06` 0 to 120.9 s)

Units: play px (screen px − 160) for x; **h = height above the floor, upwards** (the room is a tower on a floor, 1826 high; h good to ± 5, in the older climbs to ± 40 because the
camera had to be followed picture by picture over evenly spaced rungs). Times are seconds of c06 unless "c05" stands before them.
**No death at all: the "dust" is not a death, it is a hatched square: he dissolves there and is put together somewhere else 0.65 – 0.70 s later. One life, about 300 s, 14 times up to the first square.**

**In one breath.** He starts at the very top in a pocket under the door, walks out and falls down the shaft inside the tower to the floor. A spring at the left throws him to the first rungs
on the left side. The rungs end under a hatched square: it puts him out in the free air on the right side, lower; he steers back to the rungs there; they end under a second square, which puts
him on the left side above the first one. There the tower pushes him: cells come out one after the other below him, and a block four cells high shoots out just above him. He waits it out
and climbs into a third square: right side again, three rungs and a spring. Straight up over the spring is a fourth square, and that one puts him into the shaft: down to the floor.
The way on is a second spring that comes out of the tower beside that square while he is in the air. After that a passage through the tower opens, rungs on the left lead to the top,
and the slab with the door slides aside as he comes and leaves a hole: down the shaft once more. The next time the door is where it went, and he jumps to it.

### Geometry
| Thing | x | h | Note |
|---|---|---|---|
| Tower | 471 – 809 (7 cells) | 49 – 1826 | open below: he walks under it |
| Shaft in it | 614 – 666 | 0 – 1531 | one cell wide |
| Spring on the floor | middle about 352 | 0 | throws 186 high, twice as in stage 2 |
| Rungs left 1 | 429 – 469 | 146, 194, 240, 289, 337, 386, 431 | every rung of the stage: 49 apart, one-way |
| Square 1 (left) | 429 – 469 | 489 – 529 | 40 × 40, does not move |
| Rungs right 1 | 811 – 851 | 146 … 480 | the first can be reached from the floor only with a spring |
| Square 2 (right) | 811 – 851 | 543 – 583 | 54 higher than square 1 |
| Rungs left 2 | 429 – 469 | 617 … 1003 | |
| Square 3 (left) and 4 (right) | as above | 1054 – 1094 | |
| Rungs right 2 | 811 – 851 | 714, 763, 811, 860 | a spring stands on the top one |
| Spring that comes out | middle about 926 | 1057 | in the tower until it is wanted |
| Rungs right 3 | 811 – 851 | 1191, 1243, 1291 | |
| Passage | 471 – 809 | 1291 – 1340 | closed until he comes |
| Rungs left 3 | 429 – 469 | 1291 … 1826 | |
| Rim, step | outer cell, next cell | 1826, 1777 | both sides |
| Hollow and slab | 569 – 711, slab 48 thick | door at 1680 | under it a pocket (h 1531 – 1580) to the right of the shaft |

### Rules
| Id | Rule | Seen |
|---|---|---|
| R46-4-1 | He starts in the pocket under the door; the only way out is the shaft: 2.8 s of falling at 600 px/s. | c05 64.1 |
| R46-4-2 | Touching a square dissolves him; 0.65 – 0.70 s later he stands (or hangs) at the square's exit without any speed. | 44 times |
| R46-4-3 | Square 1 → free air at the right, x 927, h 300: he has to steer left at once, 60 px, or he lands on the floor. | 14 times; to the floor c05 72.5, 177.6, c06 19.4, 52.4 |
| R46-4-4 | Square 2 → left side, on the rung at 734, above square 1. | 13 times |
| R46-4-5 | Square 3 → right side, h about 735, on the rungs under the spring. | 11 times |
| R46-4-6 | **Square 4 → into the shaft (x 640, h about 1110): the floor.** It hangs exactly over the spring: who goes straight up is in it. | c05 125.4, 147.5, 168.3, 198.7, c06 11.4, 43.3 |
| R46-4-7 | On the left, from his third rung on, cells of the tower come out below him, one every 0.45 s upwards, each in three pushes of 14 (0.15 s apart) to 45: the width of the rungs. They stop below the rung at 869. They push and do not kill. | every climb; 101.8 – 103.9 |
| R46-4-8 | When he jumps from the rung at 869 a block of four cells (h 926 – 1131) shoots out over the rungs, 94 wide in 0.27 s, stands 1.1 s and goes back with the cells. In the air before it he is pushed out and falls to the floor; on the rung under it he is safe. | pushed c05 87.7, 105.3; waited all other times |
| R46-4-9 | The spring on the rungs right 2 throws him to about h 1040. While he is in the air the other spring comes out of the tower at the right (0.3 s), waits about 1.6 s and goes back in. It throws him another 186: over square 4 to rungs right 3. | 36.9, 38.8, 71.2, 108.8 |
| R46-4-10 | If he falls past rungs right 2 he comes down on square 2 from above and is on the left side again. | c05 218.9, 230.0 |
| R46-4-11 | The passage opens when he is on the rungs right 3 (at h 1243), the hole of the shaft in its floor is covered then; when he has gone up on the left it closes again behind him. | 74.0, 110.7 |
| R46-4-12 | When he comes over the rim the slab with the door slides 96 to the right in about 0.3 s and stays there: where it was is a hole, and under it the shaft. After the fall it is still at the right: a jump from the step to the door. | moved 83.3, fell 87.7, cleared 120.2 – 120.9 |

### Speeds
Walk 247 px/s, jump 62 high, spring 186 high, fall at most 600 px/s, one rung about 0.45 s with his way of pressing; rungs 0.31 s at best.

### What it cost
| Fall to the floor | From h | By |
|---|---|---|
| c05 72.5, 177.6 (and c06 19.4, 52.4) | 300 – 490 | steered too late out of square 1 |
| c05 87.7, 105.3 | 900 – 1110 | the block four cells high |
| c05 125.4, 147.5, 168.3, 198.7, c06 11.4, 43.3 | 1040 – 1077 | square 4: six times, the trap of this stage |
| c06 87.7 | 1530 | the hole where the door had been |
| c05 107.6, 130.9, 172.5, 180.7, c06 92.3 | 180 – 280 | missed the first rungs from the floor spring |

The climb that cleared took 30.7 s (90.2 – 120.9).

### UNKNOWN
Whether the squares do the same when touched from the side; what the pushing cells do to somebody who stands still for good among them; whether the slab moves to the left for somebody who comes from the right
(nobody came from there: the rungs at the right end at 1291); whether the passage lets him through a second time when it has closed.

---

## S5 (one mountain, about 4,700 px high): cleared by the owner through the door at the very top (recording `b16_l46_c06` 165 s to `b16_l46_c13` 118.1 s)

Units: play px (screen px − 160), y 0 = the floor he starts on, up is negative. The picture was put together from the moving camera piece by piece: a height is good to ± 5 inside a section, to about ± 50 from the start to the top. Times are "piece seconds".
**No death at all: nothing in this stage kills. 1 life, about 27 minutes from the first key to the door, 3 of them standing still (c07 145 – c08 67).** No flag, no saved place. The camera follows him; the room is 1280 wide.
A clean climb would be about 110 s (added up from the best passes: c12 33 – 80 s, c12 198 – 238 s, c13 97 – 118 s). Everything else is falling and climbing again.

**In one breath.** Stairs to the right, a row back, a ladder in a shaft, a stepped hill with a slab that pushes him off, four tall pillars with a foot that lifts him, springs that slide away, a slab where a pillar walks after him, sliding slabs, a corridor whose floor is drawn back, a corridor with a hole, twelve blocks that shrink by a clock, and at the top a last corridor where a pillar comes from the door. The hole that opens in that floor is the only shelter from it.

### Sections (geometry)
| Id | Thing | x | y | Note |
|---|---|---|---|---|
| R46-5-1 | staircase of blocks to the right; a row of four back to the left; steps at the left wall | whole width | 0 to −346; −406; −443, −491 | steps of about 48 |
| R46-5-2 | corridor, then a ladder of about 11 rungs in a shaft 48 wide | 763 – 806 | −530 to −1020 | |
| R46-5-3 | stepped hill (top −1257); a small block with 3 rungs over it | block 186 – 231 | block −1151 | stairs go on to the upper right |
| R46-5-4 | four pillars, 48 wide, each with a foot at its lower left | 569, 760, 951, 1146 | tops −1726, −1820, −1917, −1986; feet about −1486 | |
| R46-5-5 | two spring blocks up to the left, then a row of four | 1049, 951; 857, 666, 471, 280 | −1754 …; −2043 | one more block at 137 – 183, −2186 |
| R46-5-6 | long slab, ladder over its right end | 231 – 1094 | −2420 | |
| R46-5-7 | row of slabs 96 wide, gaps 97 | whole width | above −2514 | steps at the left wall |
| R46-5-8 | corridor with a small block with eyes, steps at its right end | | | |
| R46-5-9 | corridor back to the left, ledge at the left wall, stairs, a hole 140 wide in the floor, stairs, 6 to 8 rungs at the right wall | hole 811 – 949 | | falls of section 10 end here |
| R46-5-10 | twelve blocks in the air in three falling rows, going left | 949 to 137 | | steps and rungs at the left wall |
| R46-5-11 | two short corridors with stairs at the left; top corridor 67 high, door at its right end | 89 – 1240 | about −4680 | |

### Rules
| Id | Rule | Seen |
|---|---|---|
| R46-5-3 | When he stands on the small block a slab 48 wide comes out of the wall over the rungs and pushes him off; it stays out about 2 s and goes back. Then the rungs are free. | c08 |
| R46-5-4 | A foot lifts him at about 300 px/s to the top of its pillar as soon as he stands on it, and goes back later. A missed jump costs one ride. | c08, c12 58 – 75 |
| R46-5-5 | Springs throw 160 to 180 high. The two on the left slide away to the left as he comes: the last fast (up to 400 px/s), the one before slowly (75 to 190 px/s). | c08, c09 |
| R46-5-6 | Once he walks right along the slab a pillar 48 × 96 comes up behind him (x 329) and walks right at 155 px/s to the slab's end, where it stops. A tile (660 – 711) sinks in front of him. The lowest rung jumps about 100 aside. The way up is from the top of the pillar to the moved rung. Pushed off: springs, pillars or hill. | c09, c10, c12 97 – 193 |
| R46-5-7 | The row slides right at about 72 px/s and comes in again at the other side. | c10 |
| R46-5-8 | The corridor's floor is drawn back from the left behind him. | c10 108 – 162, c12 222 |
| R46-5-10 | All twelve blocks shrink together from 48 to about 15 and grow back in about 0.7 s; one round about 7.2 s, by the clock whatever he does. He waits for the big ones at the ladder's top and goes at once. | c13 18 – 26, 82, 97 – 104 |
| R46-5-11a | In the top corridor, at centre about 500, a pillar as wide as a tile and as high as the corridor comes out beside the door (x about 1050) and stands half a second, and walks left at about 225 px/s. A tile of the floor (about 760 – 808) sinks 48. | c11 224.0 – 229.1, c13 113 – 118 |
| R46-5-11b | The left wall is hollow: the pillar pushes him over it into a shaft at the far left, and he falls the whole height to the start (9 s). | c11 229.6 – 238.5 |
| R46-5-11c | **The sunken tile is the shelter:** he lets himself into it, the pillar passes over his head (c13 115.0 – 115.5), he jumps out and walks to the door. The door does nothing more. | c13 114 – 118.1 |

### Falls (coarse)
| Where from | Lands on | How often | Cost |
|---|---|---|---|
| hill, rungs with the slab (3) | hill or floor | several | 5 to 30 s |
| pillars (4) | feet, hill | several | 5 to 15 s |
| springs (5), slab (6) | springs, pillars, hill, once the floor | about 15; c12: 104, 143, 159, 176 s | 10 to 40 s |
| blocks that shrink (10) | the floor with the hole below | about 15 in c10 – c11, 7 more in c13 (3, 13, 28, 39, 45, 58, 73, 86 s: about 10 to 13 s each) | 10 s |
| top corridor (11) | the start | once (c11 229.6) | the whole mountain: 4 min to be back at section 10 (c12 238), 6 min to the door |

### The way that clears
Section 10 at c13 97.0 – 103.5 (six and a half seconds, one shrink of the blocks, without a stop), rungs and steps at the left wall, stairs right, corridor left (107), rungs, top corridor (111.5), into the sunken tile at 114.4, out at 115.8, door at 118.0.

### Speeds
Walk 247 px/s, jump 62 high, about 125 far; the longest fall 9 s.

### UNKNOWN
What sets off the block with eyes (section 8); the exact trigger lines of sections 5 to 8 (seen in motion only, the camera moves); whether the pillar of the top corridor can be jumped; whether the last tile sinks because he comes or because the pillar does.
