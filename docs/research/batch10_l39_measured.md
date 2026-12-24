# Reference L39 — measured notes (Batch 10, owner's play, passive recording)

Status: **5 / 5 stages measured** (one agent per stage). Recorded 2026-12-24 on the office Mac, the owner played, Claude recorded passively; **all five stages cleared through the door, none with Skip.**
Captures: `~/qaplay-runs/batch10/` (`b10_l39_c01` = c01, `b10_l39_r02_c01` = r1, `b10_l39_r02_c02` = r2), on the office Mac only, not in git. The Wi-Fi link broke at 9:16; the phone went on recording, so S1 and the first visit to S2 are complete.
Units: about 33 ms between samples, screen px of the 1600 × 720 capture, play px = screen px − 160.

**The level's idea: gravity turns over by itself, every two seconds.** Up is weak (210–275 px/s², no limit), down is the usual weight. Nothing he presses changes the clock; the picture shakes 0.2 s with each turn, never before it.
Whoever has nothing over his head when it turns leaves through the top of the picture. A turn takes the speed out of a fall; a jump under way keeps its speed.

| Stage | Chunk, seconds | Lives / deaths | Cleared |
|---|---|---|---|
| S1 | c01 24.7–98 | 7 / 6 | 96.82 |
| S2 | c01 100–153.8 and r1 111.7–131.3 | 6 / 4 | c01 151.59, r1 129.87 |
| S3 | r1 133.2–167.8 | 3 / 2 | 166.10 |
| S4 | r1 198.5–240 and r2 0–0.3 | 4 / 3 | in the first frame of r2 (the entry itself falls into the break between the chunks) |
| S5 | r2 3–133 | 17 / 16 | 132.16 |

---

## S1 (two storeys, a row of teeth in each, door at the lower left; gravity turns over every 2 seconds, and downstairs the row of teeth runs left with him as soon as he is above it): cleared by the owner through the door (recording `b10_l39_c01`)

Times are seconds of c01. Room opens at 24.7, first input 25.53. **7 lives, 6 deaths, 1 clear**, in the door at **96.82** (devil screen from 98.2, S2 on screen at 100.1; no ad). Clearing life 76.44 → 96.82 = 20.4 s.
Units: about 33 ms between samples, screen px of the 1600 × 720 capture (edges ± 1.5, Nib ± 3), play px = screen px − 160. "Nib x" = centre of mass of his black box, "feet" = its lower edge.
Recording holes > 0.09 s: 24.19–24.59 and 97.94–98.04 only, none during play. "Skip >>" on offer from 69.89 (after the 4th death); never used.

**In one breath:** nothing in the room moves at first, but 2.0 s after he appears gravity turns over: he floats up, slowly, and hangs under the ceiling; 2.0 s later he falls back at full weight; and so on for ever, whatever he does. Neither row of teeth can be jumped (240 wide, a jump carries about 113), so he has to cross each one on the ceiling inside one "up" phase. Upstairs the only trap is the clock: too early he is still on the floor in front of the teeth, too late he drops into them. Downstairs, the moment he passes the middle of the row from the right, the whole row slides 143 px to the left at nearly his own speed and so stays under him; it moves once, then stands still, 241 px from the door. He has to cross in two goes: set the row off, turn back, come down on its right, and cross it in the next up phase.

### Geometry (screen px; play px in brackets)

| Element | x | y | Notes |
|---|---|---|---|
| Room | 200–1400 (40–1240) | 49–529 | walls and ceiling solid, no way out |
| Upper floor | 200–**1304** (40–1144) | top 289, underside **337** | one slab 48 thick |
| Opening | 1304–1400 (1144–1240) | | 96 wide, against the right wall |
| Lower floor | 200–1400 | 529 | |
| Upper corridor / lower corridor | | 49–289 (240 high) / 337–529 (192 high) | |
| **Upper teeth** | **680–920** (520–760) | 273–289 | 15 teeth, 16 wide, 16 high; terrain colour; **never move** (all lives) |
| **Lower teeth** | **680–920** (520–760) at rest, **537–777** (377–617) after R39-1-3 | 513–529 | the same row, right under the upper one |
| Spawn | centre 271–276 (111–116) | feet 289 | on the upper floor; puts himself together out of the dots on the spot |
| Door | 248–296 (88–136), centre 272 | 480–529 | on the lower floor, straight below the spawn; real, never moves |

```
y  49  ______________________________________________________________ ceiling
      |                                                              |
      |  N spawn                                                     |
y 289 |__272__________________/\/\/\/\/\_______________________      |
y 337 |_______________________680____920_____________________1304    |
      |                     <<<< 143                            1400 |
      | [door]        ........|.../\/\/\                             |
y 529 |__272__________537_____680__^_920_____________________________|
     200                          840  = line that sets the lower row off (from the right, lower corridor)
 clock:  0 -- 2.0 s normal -- 4.0 s UP -- 6.0 s normal -- 8.0 s UP ...   (0 = Nib appears)
```

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R39-1-1** | **Gravity turns over, on a clock** | time only. First turn to "up" **2.0 s after he appears** (2.02, 2.03, 1.99, 2.01, 2.02 s; = 2.3 s after the room is reset), then **every 2.00 s** (life 7: ten turns from 78.46 to 96.47, 9 periods = 18.01 s; life 4: 57.80 → 67.82 = 5 × 2.00). Not his first input (0.0–1.5 s before the turn), not a place, not a jump | up phase and normal phase 2.0 s each, without end, in both corridors; it runs on after a death until the room is reset (shake at 41.05, 1.6 s after burst 2) | up at 26.85, 30.86, 37.02, 43.78, 47.8, 51.79, 57.80, 61.80, 65.80, 78.46, 82.48, 86.47, 90.46, 94.45; (37.02, 43.78, 47.8, 57.80 and 86.47 are set from the neighbouring turns and agree with the frames; the rest are fitted); back to normal at 28.85, 32.87, 39.01, 45.78, 49.79, 53.80, 59.79, 63.82, 67.82, 80.47, 84.49, 88.47, 92.47, 96.47 |
| **R39-1-1a** | **Up is weak, down is heavy** | — | **Up: 219 px/s²** (214–222 in 9 fits, rms 1 px), no limit met; upper storey 200 px in **1.35 s**, lower storey 152 px in **1.18 s**. **Down: ≈ 2300 px/s²** (1975–2680), limit **≈ 600 px/s** (577–606): 200 px in 0.46 s, 152 px in 0.38 s, both reckoned from the law and seen (28.85 → 29.32) | as above |
| **R39-1-1b** | The turn to "up" wipes his falling speed | turn while he falls | he stops in the air, hangs for ≈ 0.1 s and rises from there from rest | life 4 at 57.80 (feet 271 → 269), life 7 at 86.47 (feet 477, 477, 477, 471) |
| **R39-1-2** | The picture shakes at each turn | the turn itself | ± 2 px at most (1 capture px), from ≈ 0.05 s to ≈ 0.25 s **after** the turn. No sign beforehand | seen at the turns, both kinds (e.g. 26.90–27.10, 28.90–29.10, 80.51–80.68) |
| **R39-1-3** | **The lower row slides left, once** | Nib in the **lower** corridor passes **x ≈ 840** (680 play; 40 right of the row's middle) going left: **838.6** and **840.5** (fitted). Both times he hung on the underside in an up phase. Not reached by life 4, which turned at **848**: nothing | whole row, both edges together, **−225 px/s** (−222, −226), **143 px** in 0.63 s, stops dead at 537–777. **Does not follow him**: goes the full way even when he stops (705) or turns back (life 7). Stays there to the end of the life; back at 680 when the room resets | life 1: 32.758; life 7: 87.751. Upstairs he passed x 840 five times (lives 1, 2, 4, 7 to the right, life 2 also to the left at 39.11): nothing. After the move life 7 passed it twice more downstairs (89.04 on the ground to the right, 90.77 in the air to the left): nothing |
| **R39-1-4** | All teeth kill | touch, from above or from the side | burst at once, picture shakes ≈ 0.35 s | 6 of 6 deaths |
| **R39-1-5** | The door is real, also from above | overlap | he falls into it with feet at ≈ 500, 30 above the floor | 96.82 |
| **R39-1-6** | Everything resets | death | room reset 1.05–2.0 s after the burst, Nib 0.3 s later, clock starts anew | all |

**Windows (reckoned from the laws, except where a life is named).**
- A jump: 57 high, ≈ 0.46 s, ≈ 113 px long. The row with his width is ≈ 268. So neither row can be crossed in normal gravity.
- **Upstairs, no stop:** who runs from the spawn at once is at the teeth (x ≈ 666) after 1.6 s, **0.4 s too early**: lives 5 and 6 died so. Life 1 set off 0.70 s after he appeared, was at 603 at the turn and floated over without any jump. Life 4 left the ground just before the turn, at 641.
- **Upstairs, too late:** he may not be over 666–934 when gravity comes back. From the row's left edge he needs 1.1 s: he must be past x ≈ 666 at most ≈ 1.3 s after the turn (2.0 s hanging + ≈ 0.45 s of fall down to the tips − 1.1 s).
- **Downstairs, no turning back:** the row goes 225 px/s, he 244: he does not get out in front of it, he passes its left end only after it has stopped, ≈ 1.3 s after the line. Together with the fall this works only if he crosses 840 within ≈ 1.0 s after the turn (nobody tried it). Life 1 crossed it 1.90 s and life 7 1.29 s after the turn.
- **Downstairs, second go:** from right of the row (≥ 791) to left of it (≤ 523) = 268 px = 1.1 s of 2.0. Easy.

### Nib's movement compared with the usual

| | measured | usual |
|---|---|---|
| walk, both floors | 243.4–244.3 px/s | 244 |
| **along the ceiling / underside** | 243–247 px/s, both ways | the same speed |
| in the air (floating up, falling) | 237–243 px/s, steers freely | the same |
| after letting go of a direction | slides on ≈ 11–15 px in ≈ 0.13 s, on the ground and on the ceiling | not in the brief |
| jump in normal gravity | 57 (head 249 → 192) | 57 |
| **jump on the ceiling / while floating** | **does nothing** (45.29, 49.44 on the ceiling; 52.18 in the air) | — |
| look | he is **not** turned over: he hangs with his head at the ceiling, upright, in the jump pose, no walking steps | |

He leaves the upper floor when his centre is at ≈ 1318–1322. No sticking, throwing or wrapping. (The frames "outside the room at the right" of the overview are the 96 px opening.)

### Attempts

| # | Appears | Burst | Killed by | How |
|---|---|---|---|---|
| 1 | 24.80 | 33.24 | **lower teeth, moved** | over the upper row at the first go, down the opening, up to the underside at 32.04, over the line at 32.76; gravity comes back at 32.87 and he falls into the row at x 742 (row then 577–817; at its old place it would have killed him too) |
| 2 | 34.99 | 39.47 | upper teeth | on the ceiling to 967, past the row, then goes **back left** and is over it (757) when he falls |
| 3 | 41.79 | 54.24 | upper teeth | stays at 601 for 9 s and watches two rounds; then starts right **on the ceiling just before the turn** (53.58) and falls at 768 |
| 4 | 55.79 | 68.74 | lower teeth, at rest | upper row well done; downstairs to 848 on the underside, turns round (no trigger), lands at 984, walks left on the ground into the right end of the row |
| 5 | 70.16 | 71.91 | upper teeth | runs at once, jumps at 590: lands in the row 0.25 s before the first turn (reckoned 72.17) |
| 6 | 73.30 | 75.12 | upper teeth | the same, jumps too early (561), lands at 670, touches the first tooth |
| **7** | 76.44 | — | **cleared 96.82** | below |

### Winning route (life 7)

| Time | Input | Nib x | What happens |
|---|---|---|---|
| 76.44–77.94 | Right | 272 → 638 | up to the teeth |
| 77.94–78.11 | Jump, lets go of Right | 638 → 652 | jumps on the spot, lands 78.38, stands |
| **78.46** | none | 652 | **up** (1): floats |
| 79.18–81.95 | Right | 652 → 811 (ceiling, 79.81) → 978 | over the row; **80.47 normal**, lands at 1087 (80.95), runs on |
| 81.92–82.43 | Right, then Left from 82.15 | 1324 → 1342 → 1273 | through the opening, lands downstairs |
| **82.48**–83.42 | Left | 1255 → 1018 | **up** (2): touches the underside at 83.66, stands there; **84.49 normal**, lands 84.89 |
| 85.06–85.16 | Left | 1018 → 979 | stands right of the row |
| 86.20–86.33 | Jump | 979 | jump 0.27 s before the turn: **86.47 up** (3) catches him 46 px above the floor, so he is at the underside earlier (87.47, 1.0 s) |
| 87.20–88.30 | Left | 976 → 696 | **crosses the line at 87.75, the row runs with him** |
| 88.44–89.44 | **Right** | 696 → 952 | turns back; **88.47 normal**, comes down at 807 beside the row (its right end now 777) |
| 90.01–90.27 | Left | 952 → 876 | stands right of the row |
| **90.46**, 91.17–92.81 | Left | 839 → 436 | **up** (4): under the slab over the whole row in one go; **92.47 normal**, lands at 427 (92.88), left of the row |
| 93.43–94.13 | taps Left, one jump | 427 → 349 | towards the door, waits |
| **94.45**, 96.20–96.51 | Left | 349 → 268 | **up** (5): hangs above the door |
| **96.47** | none | 256 | **normal**: falls into the door, 96.82 |

### Observation versus inference

- **Solid:** geometry; the clock (23 turns fitted in 5 lives); up and down laws; the lower row's distance, speed, single move (2 lives, all other lives at rest); upper row never moves; ceiling jumps do nothing.
- **Checked by prediction:** clock + laws, started from his place at each turn, against 1174 samples of feet height in 5 lives (jumps and the fall down the opening left out): median error 0.3 px, 90 % within 6.3 px. The worst (10–22 px) come from turns that met him in mid-air, where the start height was read one sample too early. Lower row with 225 px/s and 143 px: at most 4 px off (2 lives).
- **Inferred:** that the first turn hangs on his appearing and not on the room reset 0.3 s before it (the two always go together); that the line at 840 needs only his x and the lower corridor; the windows above.
- The turns of lives 5 and 6 were not seen (dead 0.25 s and 0.18 s before them).

### UNKNOWN

- Whether the line at 840 also works on the **ground**, in normal gravity, or going from left to right (in life 7 he went back over it to the right after the row had moved: nothing more happened).
- Whether a second move of the lower row exists for some other place: after the first none was seen, up to the door.
- What a turn to "normal" does while he is still on the way up (he was always at the ceiling already), and whether the upward speed has a limit above 300 px/s.
- What happens when a turn to "up" meets him in the opening (it leads up to the ceiling at 49).
- The exact size of the teeth's killing area: in life 1 he went over the first teeth with his feet level with their tips (x 670, feet 274) and lived.

---

## S2 (gravity turns over every 2 seconds, and the ceiling above him opens except for one tile at a time) — cleared by the owner twice (runs `l39_s2a` = c01 100.0–153.8, `l39_s2b` = r1 111.7–131.3)

Times: a = seconds of c01 (lives 1–5), b = seconds of r1 (life 6, second visit after a restart of the game). **6 lives, 4 deaths, 2 clears**: in the door at **a 151.6** and **b 129.87**, both through the door.
Clearing lives: 137.64 → 151.6 = 14.0 s, and 111.86 → 129.87 = 18.0 s (he stood still for the first 3.5 s).
Units: screen px (play px = x − 160). "Nib x" = centre of his black box, "feet" = its lower edge (standing 431 = floor 432; in the air his picture ends ≈ 5 higher, so floor = 426). Edges ± 3, Nib ± 3, times ± 0.03.
Recording holes > 0.15 s: a 153.00–153.61 (door already closed), b 111.19–111.60 (before the spawn). No hole falls on a trigger.

**In one breath:** a big empty room with a ceiling and a flat floor. Two seconds after he appears gravity turns over: he floats up, slowly at first, then faster and faster; two seconds later he drops like a stone; and so on for as long as he lives, **up 2 s, down 2 s**, whatever he does. At every turn the picture shakes for 0.2 s, that is the only sign. While he walks right the ceiling comes apart in three sections, each when he gets close to it; of each section **one single tile stays**, and that is the only thing that can hold him in the next "up". Whoever is not under it flies out of the top of the picture and bursts. At the far right he drops through a gap into a low passage leading back left to the door. There **the floor above him, which is the roof of the passage, runs away to the left** as he sets off, and gravity turns just then: he is sucked out of the passage through the whole room. The last ceiling tile, the one that has just held him, meanwhile **slides off to the right into the corner**. He has to steer up into the corner after it, hang there, drop back down the gap and run to the door within the one "down" phase.

### Geometry (screen px; everything sits on a 48 px grid, x = 8 + 48·k)

| Element | x | y | Notes |
|---|---|---|---|
| Room | 208 → 1400 (48 → 1240) | 48 → 432 | walls left and right; top row 0–48 is the ceiling |
| Ceiling, fixed part | up to 296 (136) | 0–48 | over the spawn, never opens |
| **Ceiling section A** | **296–632**, 7 tiles | 0–48 | stays: tile **440–488** (328 play) |
| **Ceiling section B** | **632–968**, 7 tiles | 0–48 | stays: tile **776–824** |
| **Ceiling section C** | **968–1400**, 9 tiles | 0–48 | stays: tile **1160–1208**, later it moves (R39-2-7) |
| Floor | 208–1352 | 432–480 | one tile thick over the passage |
| Gap at the right | 1352–1400, 1 tile | 432–480 | open from the start |
| Low passage | 1016–1400 | 480 → 528 | 1 tile high |
| Door pit | 1016–1160 | floor **576** | 1 tile deeper |
| Door | centre 1088 (928), 48 wide | 528–576 | real, never moves |
| Spawn | centre 273 (113) | on the floor 432 | the dots gather there, no fall |

```
y 0-48   |####|--A--[#]--A--|--B--[#]--B--|----C----[#]----C-------|      [#] = the tile that stays
          160  296  440-488 632  776-824 968      1160-1208 ->->-> 1352-1400
              N at 273                                              |
y 432    |_____N____________________________________________    |   |   gap 1352-1400
y 480    |#############################| <--<-- roof runs away [#]  |   |   (1016-1304 goes, 1304-1352 stays)
y 528    |#############################|        ____________________|
y 576    |#############################|_[door]_|1160
                                      1016 1088
 lines (Nib x):  A >= 288      B >= 574       C >= 912          floor: <= 1321, going left in the passage
```

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R39-2-1** | **Gravity turns over on a clock** | time only: **2.0 s after the spawn, then every 2.0 s** (normal first). 24 turns fitted in 6 lives; fitted times − spawn: 2.00–2.04 · 3.98–4.03 · 6.02–6.06 · 7.99, 8.02 · 10.00–10.04 · 12.00 · 14.04 · 16.02. Same clock whether he stood still (life 6), walked, hung, or was in the passage. Resets with each life | **up:** he lifts off the floor by himself and accelerates evenly at **275 px/s²** (fits 268–296), no speed limit seen (still accelerating at ≈ 460 px/s). **down:** he falls with ≈ 2200 px/s² (1940–2600, few samples) up to a limit of **600 px/s** (590–611) | table below |
| **R39-2-2** | The turn is announced by nothing before it, only a **shake with it** | every turn | the whole picture jumps ± 3 px for ≈ 0.2 s, from ≈ 0.06 s after the turn. All turns of all 6 lives show it. Nothing else changes (no colour, no wind; Nib is not drawn upside down) | shake at spawn + 2.06–2.27, 4.05–4.28, 6.07–6.29, 8.06–8.23, 10.06–10.29 … |
| **R39-2-3** | **Section A opens, one tile stays** | Nib x ≥ **288** (285–289, 6 of 6 lives), at any height: life 6 crossed it in the air near the ceiling, feet 126 | two gaps start at the two ends of the section (296 and 632) and close in on the tile that stays: left edge 296 → 440, right edge 632 → 488, **96 px/s, 1.5 s** | a 101.87, 110.29, 115.15, 128.61, 137.78; b 115.36 |
| **R39-2-4** | **Section B, the same** | Nib x ≥ **574** (573–575, 4 of 4) | 632 → 776 and 968 → 824, 96 px/s, 1.5 s | a 116.42, 130.22, 138.97; b 116.77 |
| **R39-2-5** | **Section C, the same** | Nib x ≥ **912** (910–914, 4 of 4) | 968 → 1160 and 1400 → 1208, 128 px/s, 1.5 s. Afterwards the ceiling is open over the gap too | a 119.89, 133.37, 142.50; b 120.87 |
| **R39-2-6** | **The roof of the passage runs away** | in the low passage, going left, Nib x ≤ **1321** (1320, 1322, 1320; 3 of 3) | the floor 1016–1304 draws back to the left: its right edge 1304 → 1016 at **300 px/s, 0.96 s**. The tile **1304–1352 stays** in place. Door and pit stay | a 124.74, 147.46; b 125.38 |
| **R39-2-7** | **The last ceiling tile slides into the right corner** | **1.0 s after R39-2-6** (0.99, 1.01, 0.98), no position of Nib fits (1181, 1230, 1267); "when the roof is gone" (0.96) would fit as well | tile 1160–1208 → **1352–1400** at **300 px/s, 0.64 s**, stays there for good and closes the ceiling over the gap | a 125.73, 148.47; b 126.36 |
| **R39-2-8** | **Out of the top = death** | gravity up and no tile over him | he goes on to the edge of the picture and bursts when his feet are at y ≈ 10–30 | 4 of 4 deaths |
| **R39-2-9** | The ceiling holds him | head on a tile (feet 83, standing pose of a fall) | he hangs there until the turn. Along the closed ceiling he can move, 192 px/s (life 6, 330 → 379). Hung with his centre at 471 on tile A; 789, 799, 804, 819 on B; 1176, 1179, 1179 on C; 1390 on the tile in the corner | 10 hangs |
| **R39-2-10** | **A corner pushes him off** | he comes up under the tile with only 8 of his ≈ 20 px under it (life 4: x 1210, tile ends 1208) | he is set aside to 1219 in one frame and goes on up, past the tile | a 136.02–136.05 |
| **R39-2-11** | The door is real | overlap from the right, still falling into the pit, Nib x ≈ 1118, feet 557–574 | he is gone, teeth close in the door, the door sinks | a 151.59, b 129.87 |
| **R39-2-12** | Everything resets with a death | — | the ceiling is whole again and the clock starts at 0. Without a death nothing ever comes back | all |

**How the clock lies on the way** (time the line is crossed inside the 4 s cycle, 0 = turn to "down"; up from 2.0): A at 0.15–0.57 when he walks at once, 1.63 (life 1), 3.51 (life 6); B at 1.33, 1.49, 1.79, 0.90; C at 0.86–1.00.
Walking on without a stop he is at B's line 1.3–1.5 s after the spawn, is lifted at x ≈ 700–760 and reaches tile B by steering.

**Times worth knowing** (measured motion, y = feet): from the floor to a ceiling tile (426 → 83) **1.58 s**, so he hangs for 0.4 s; from the passage (522 → 83) 1.79 s, so 0.2 s; from the floor to the edge of the picture ≈ 1.7 s; drop from a tile to the floor 0.71 s, to the passage ≈ 0.9 s.

**The last run is tight.** From the corner tile (x 1390) to the door in one "down": drop ≈ 0.9 s, run 1390 → 1118 1.1 s. He was in the door **1.94 s** (life 5) and **1.99 s** (life 6) after the turn; both times Left was pressed before he landed (0.1–0.2 s).

### Nib's movement compared with the usual

| | measured | usual |
|---|---|---|
| walk on the floor, right / left | 244 / 243 px/s | 244 |
| sideways while floating up or dropping after a turn | **196 px/s** (193–198, 10 runs) | 245 in his own jump (life 5) |
| jump under normal gravity | rises **57**, 0.47 s in the air | 57 |
| Jump pressed while he floats up | **no effect** (life 4, a 134.69–134.79, 0.23 s after lift-off: same curve before and after) | |
| letting go of the key in the air | glides on ≈ 10–15 px | |
| body width against tiles and walls | half ≈ 10 (stops at 1390 at the wall 1400, at 1294 at the tile 1304) | |

He is not thrown, does not wrap round, passes through nothing.

### Attempts

| # | Spawn | Burst | Killed by | How |
|---|---|---|---|---|
| 1 | a 100.23 | 107.98 | open ceiling A | floats up at 456, hangs on tile A at 471 and drops back; walks to 556 and **stands still under the hole**; the next "up" (106.29) takes him out |
| 2 | a 109.72 | 113.46 | open ceiling A | stands at 316, lifted at 111.73, steers right too late: passes 10 px left of tile A (430; the tile starts at 440) |
| 3 | a 114.93 | 126.84 | roof runs away + tile C gone | tiles B and C all right, into the passage at 124.5; roof opens at 124.74, "up" at 124.93: steers left to 1164, under the place where tile C was, sees it leave, goes after it, too late: out at 1310 (tile then at 1352) |
| 4 | a 128.43 | 136.15 | corner of tile C | on tile B at 804; lifted at 1206–1210, tile C ends at 1208: pushed off the corner |
| **5** | a 137.64 | — | **cleared 151.59** | below |
| **6** | b 111.86 | — | **cleared 129.87** | second visit, first try. Stands still at the spawn, is lifted at 113.89 to the closed ceiling, crosses line A up there, never uses tile A |

### Winning route (life 5; life 6 in brackets where it differs)

| Time (a) | Input | Nib x | What happens |
|---|---|---|---|
| 137.74–139.85 | Right (one Jump at 137.9, not needed) | 276 → 779 | A opens 137.78, B opens 138.97; **up at 139.68** |
| 139.85–141.67 | short Right at 140.45 | 787 → 819 | hangs under tile B from 141.25 |
| 141.67 | — | 819 | **down** |
| 142.09–143.76 | Right | 824 → 1213 | C opens 142.50; **up at 143.66** |
| 143.96–144.12 | **Left** | 1214 → 1179 | back under tile C (this is what life 4 did not do); hangs from 145.2 |
| 145.67 | — | 1179 | **down** |
| 146.09–147.03 | Right | 1181 → 1390 | lands, runs into the gap |
| 147.20–148.10 | Left | 1384 → 1187 | in the passage; roof runs away from 147.46; **up at 147.68** |
| 148.22–149.65 | **Right, held** | 1181 → 1390 | floats up through the open roof, steers after tile C, which slides 148.47–149.11; hangs in the corner at 1390 from ≈ 149.5 (life 6: turns back earlier, at 1213, is held for 0.17 s at 1294 by the tile that stays at 1304, then over it) |
| 149.66 | — | 1390 | **down**, through the gap |
| 150.39–151.59 | **Left** | 1390 → 1119 | lands 150.55, runs, drops into the pit and the door |

After the door: life 5 door closes (151.7–152.3), room stands empty to 153.8, then an **advertisement** (TikTok, on screen at 153.9); life 6 devil screen from 131.28, next stage at 133.2. "Skip >>" was on offer during the whole of life 5; **not used**, the frames show him in the closing door both times.

### Checked by prediction

One set of numbers for all six lives (lines 288 / 574 / 912 / 1321, 1.5 s, 300 px/s, tile C 1.0 s later, turns at spawn + 2.01·, 275 up, 2200 / 600 down) against every frame:

| | frames | median error | 90 % | max |
|---|---|---|---|---|
| ceiling A, both edges | 648 | 0.5–1.0 px | 1.8 | 3.3 |
| ceiling B, both edges | 428 | 1.0 | 1.6 | 3.1 |
| ceiling C, both edges | 430 | 1.0 | 2.7 | 4.4 |
| roof of the passage | 117 | 2.0 | 4.0 | 5.3 |
| tile C sliding | 78 | 1.0 | 2.4 | 5.2 |
| Nib floating up | 723 | 2.1 | 6.6 | 14 (≈ 0.03 s at 460 px/s) |
| Nib dropping | 219 | 3.0 | 14 | 22 (≈ 0.04 s at 600 px/s) |

### Observation versus inference

- **Solid:** the 2 s clock and its independence from place, input and traps (6 lives, 24 turns fitted, shake at all of them); all ceiling edges, speeds and lines; the 300 px/s of roof and tile; deaths; door.
- **Three lives only:** the line of the roof (1321) and the 1.0 s of tile C.
- **Inference:** design values 1.5 s per section, 300 px/s, 2.0 s. The lines fit "his front edge reaches a grid line" (296, 584, 920). The first, whole ceiling tile over the spawn is the only place where doing nothing is safe for ever. R39-2-7 as "1.0 s" and not "after the roof".
- **Inference, not tried by him:** from tile C the door cannot be reached in the same "down" (drop + run ≈ 2.5 s > 2.0 s), so the roof always catches him in the passage. The tile that stays at 1304–1352 has its underside at 480: standing under it he would be held during "up".

**UNKNOWN**
- What Jump does while he hangs on the ceiling, or on the floor in the moment of the turn (never pressed there).
- Whether the roof of the passage holds him if he is lifted right of the line 1321, before it runs away.
- Whether the closing sections or the sliding tile push or crush him when they touch his side (never happened).
- A speed limit for floating up (> 460 px/s if there is one).
- Whether line C or B can be crossed before the section before it has finished closing, with another result (life 3 and 5 crossed B while A was still moving: no change).
- The exact limit of the overlap at which a corner pushes him off (8 px: pushed; 15 px: held).

---

## S3 (gravity turns over every 2 seconds; a sliding platform is the only ceiling; four switches open a grille over the door) — cleared by the owner (recording `b10_l39_r02_c01`, slice `l39_s3`)

Times are seconds of r1. Screen px (play px = screen px − 160). "Nib x" = centre of his black box, "head" / "feet" = its upper / lower edge (standing 489 / 529, in the air the box is 34 high). Positions ± 2, Nib ± 3, sample step 33 ms.
On screen from 133.2. **3 lives, 2 deaths, 1 clear**, in the door at **166.10** (last frame outside 166.064, first with his silhouette in the door 166.131). Clearing life 147.8 → 166.1 = 18.3 s. Advertisement 167.8–≈ 196, devil screen ≈ 197.
Recording holes: 133.57–133.72 (standing at the start) and 149.52–149.62 (walking), nothing happens in them.

**In one breath:** a square room open at the top, a door in a pit in the middle of the floor behind a grille of four bars. Without any input gravity turns over every 2.0 s: 2 s down (the usual gravity), 2 s up (about a tenth of it, no speed limit). Whoever starts to float from the floor reaches the top edge of the picture ≈ 0.03 s before gravity turns back, and dies there. The only thing that stops him is a platform near the top, which starts to slide the moment he first walks and goes from wall to wall. Four switches come out one after the other (right wall, left wall, floor right, floor left); each takes one bar away, the lowest first, and brings out the next switch. So each up phase must end under the platform, and each down phase goes to the next switch. When the fourth bar is gone, wait on the floor beside the pit for a down phase and drop in.

### Geometry (screen px; play px in brackets)

| Element | x | y | Notes |
|---|---|---|---|
| Room | 393–1210 (233–1050), 817 wide = 17 tiles of 48 | 0–529 | walls solid, **no ceiling** |
| Floor | 393–1210 | 529 | flat; the grille is walked on like floor |
| Pit | 778–826 (618–666), 48 wide | 529–577 above the door | centre ≈ 802 |
| Door | ≈ 784–818, centre ≈ 801 | 577–626, frame on top | real, never moves |
| Grille, 4 bars, across the pit | 778–826 | bar 1 529–534, bar 2 540–546, bar 3 551–557, bar 4 563–570 | top bar flush with the floor; gaps ≈ 6 |
| Platform | 240 wide, at the start 680–920 (centre 800) | 49–97 | terrain colour, plain, 48 high |
| Switch 1 | right wall, out ≈ 18 px (tip ≈ 1191) | 298–329, centre 313 | pressed: ≈ 6 px still out |
| Switch 2 | left wall, mirror image (tip ≈ 412) | 298–329 | same |
| Switch 3 | floor, 1073–1104, centre 1088 (928) | 511–529 | same |
| Switch 4 | floor, 497–529, centre 513 (353) | 511–529 | same |
| Spawn | centre 799–804 (639–644), on the grille | falls in from head ≈ 391 | |

```
y   0  - - - - - - - - - - - - open: he dies here - - - - - - - - - - -
y  49        <===== [######## 240 wide ########] =====>  120 px/s
y  97
       |                                                              |
y 313  |(2)                                                        (1)|
       |                                                              |
y 529  |______(4)______________|====|________________(3)______________|
      393     513            778|====|826            1088           1210
                                |door|  577-626
```

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R39-3-1** | **Gravity turns over on a clock** | time only: the first turn **2.04–2.09 s after he starts to drop in** (3 of 3 lives; 2.34 s after the room is reset, lives 2 and 3), then every **2.00 s**, up and down in turn. Not a jump, not his x, not a switch: he stood, walked, hung or fell at the turns | up phase: **256 px/s² upwards** (seven fits 252–269), no speed limit seen (≈ 500 px/s at the top, 650 with a jump). Down phase: 2450 px/s² and 600 px/s at most (594–598), i.e. the usual gravity. The turn acts at once, on the floor too | up at 135.30, 139.3, 144.68, 150.13, 154.13, 158.13, 162.13; down at 137.28, 152.13, 156.13, 160.13, 164.13 |
| **R39-3-2** | The turn is announced by nothing; it is **accompanied by a shake** | each turn | the whole picture shakes ± 2–3 px for ≈ 0.2 s, starting 0.03–0.06 s after the turn | all 12 turns in play; also at 141.33 and 146.71, just after the two deaths, where the clock would have turned next (or the shake of the burst) |
| **R39-3-3** | **The open top kills** | his head ≈ 0–12 px above the top edge | burst | 2 of 2 deaths. Floating from rest on the floor: death 1.97 s after the turn, 0.03 s before gravity would have turned back |
| **R39-3-4** | **The platform is a ceiling** | head reaches 97 | he stops there and hangs, can walk along the underside at ≈ 248 px/s (151.93–152.13), is **not carried** (x stays 924.8 and 775.2 while the platform moves on), falls at the next turn | 5 of 5 contacts. From rest on the floor it takes 1.75 s to get there, so he hangs 0.25 s |
| **R39-3-5** | **The platform starts with his first step** | first left / right movement in the life (either direction) | always starts to the **right**, **121.4 px/s**, turns at once at each wall (it goes ≈ 2 px into the wall: centre 1092 right, 508 left). It stood still for 7.0 s in life 1 although he jumped twice | starts 140.20 (he goes left), 143.01 (left), 148.37 (right) |
| **R39-3-6** | The platform **doubles back once** | UNKNOWN, see below. Clearing life only | going right it turns left at centre **710** (157.25), goes 61 px back, turns right again at **≈ 649** (157.74, 0.49 s later), same speed | 157.25: Nib walking right on the floor at x 794; 157.74: at x 912 |
| **R39-3-7** | **Switch 1 comes out** | his first step (same as R39-3-5) | starts **0.25 s** later, out within 0.07–0.1 s | 140.45, 143.26, 148.62 |
| **R39-3-8** | **A switch is pressed by coming near**, not by touching the drawn knob | his box meets a **48 × 48 square centred on the knob, on the wall / floor**: switch 1, 2: 48 out from the wall, y 289–337; 3: x 1064–1112; 4: x 489–537; 3 and 4 presumably y 481–529 | sinks at once to 6 px, stays down. From the floor, from the air, from below, from the side | 5 presses, below |
| **R39-3-9** | **Each switch takes away one bar, the lowest first** | press | 1 → bar 4, 2 → bar 3, 3 → bar 2, 4 → bar 1 (top). Bar gone **0.10 s** after the press (0.07–0.13) | 146.115, 151.327, ≤ 155.338, 158.446, 161.920 |
| **R39-3-10** | **The next switch comes out** | press of the one before | **0.27 s** after the press, out within 0.1 s: right wall → left wall → floor right → floor left | 146.27, 151.49, 155.50, 158.60 |
| **R39-3-11** | The door is real | falling into it in a down phase | silhouette in the door, door shuts and sinks | 166.10 |
| **R39-3-12** | Everything resets | death | platform back at 800 and still, all four bars, no switch, clock restarted | 142.34, 147.82 |

**The five presses** (Nib's box in the last frame before and the first frame after):

| Switch | Life | Before | After | What the 48 px square predicts |
|---|---|---|---|---|
| 1 | 2 | right edge 1160, y 271–303 (145.980) | right edge 1168, y 260–294 (146.014) | right edge 1162 |
| 1 | 3 | against the wall, head 346 (151.193) | head 337 (151.226) | head 337 |
| 2 | 3 | against the wall, head 346 (155.203) | head ≈ 337 (155.237) | head 337 |
| 3 | 3 | right edge 1064, feet 517 (158.313) | right edge 1071, feet 514 (158.346) | right edge 1064 |
| 4 | 3 | left edge 541 (161.786) | left edge 533 (161.819) | left edge 537 |

### Nib's movement

| | measured | usual |
|---|---|---|
| walk on the floor | 242–244 px/s | 244 |
| sideways while floating up, and along the underside of the platform | 242–252 px/s | — |
| sideways while falling in a down phase | **194–195 px/s** | the usual air speed ≈ 195 |
| fall | 2450 px/s², limit 600 | same |
| floor to platform (392 px up) | 1.75 s from rest; ≈ 0.67 s with a jump just before the turn (life 1) | — |
| platform to floor | ≈ 0.78 s, so 1.2 s of walking (≈ 295 px) remain in the down phase | — |
| jump on the floor in a down phase | start ≈ 530 px/s (usual). Used twice, both times within 0.1 s of a turn, so **no complete normal jump was seen** | rise 57 |
| jump button in an up phase | **no effect**: 136.97–137.12 hanging, 154.17–154.27 just off the floor | |

A jump at the last moment of a down phase keeps its 530 px/s when gravity turns: he shoots up (540 → 660 px/s) and hangs under the platform 1.3 s instead of 0.25 s (life 1, 135.29). In the second case (139.23) the button was let go before the turn, the rise stopped at 40 px and he floated from there, 0.1 s earlier at the top.
He is drawn upright in both phases.

### All attempts

| Life | Room reset | Death | Killed by | How far |
|---|---|---|---|---|
| 1 | ≈ 133.2 | **≈ 141.22** at x ≈ 790 | floated out of the top, just past the left end of the platform (its left edge 785 when his right edge was 783, 141.135) | stood still, two jumps; first step 140.20, no switch pressed |
| 2 | 142.33 | **≈ 146.63** at x ≈ 1180 | floated out of the top beside the right wall; platform at 826–1066, 100 px away | switch 1 at 146.01 |
| 3 | 147.80 | — | **cleared 166.10** | |

### Winning route (life 3)

| Time | Input | What |
|---|---|---|
| 148.35 | right, held to 150.17 | walks to the right wall (x 1198); platform starts, switch 1 comes out |
| 150.13 | none | up phase: floats up along the wall; **switch 1 at 151.21** |
| 151.41 | left, held to 154.65 | leaves the wall, reaches the platform at 151.89 at x 1085: only ≈ 5 px of overlap with its right end (1076) |
| 152.13 | (left) | falls, lands 152.89 at x ≈ 875, walks left |
| 154.13 | (left; a jump press without effect) | up phase from x ≈ 570, against the left wall (x 430) from 154.75; **switch 2 at 155.22** |
| 155.57 | right to 155.97 | reaches the platform (427–667) at 155.90, x 517 |
| 156.07 | right, held to 158.31 | falls 156.13, lands 156.93 at x ≈ 716, walks right **over the grille** (bars 1 and 2 left); platform doubles back 157.25–157.74 |
| 158.13 | (right) | up phase begins at x ≈ 1008; **switch 3 at 158.33** in the first 0.2 s of the float, feet 12–15 above the floor |
| 158.47 | left to 158.97 | drifts to x 925, reaches the platform (789–1029) at 159.88 |
| 160.14 | left, held to 161.90 | falls 160.13, lands 160.90 at x ≈ 770, walks left; **switch 4 at 161.80** |
| 162.04 | right to 163.07 | up phase 162.13, drifts to x 775, reaches the platform (671–911) at 163.89 |
| 164.13 | none | falls straight down, lands 164.91 at x 775 (still on the floor: his standing box 769–783 overlaps the pit edge 778 by ≈ 5), stands 0.9 s |
| 165.81 | right to ≈ 165.91 | steps into the pit, in the door 166.10, 0.03 s before the next turn |

So one switch per phase: 1 and 2 are pressed in up phases, 3 at the very start of an up phase, 4 in a down phase.

### Model checked against the frames

- **Vertical, whole clearing life with one clock** (first turn 150.13, period 2.000, 256 up, 2450 down, limit 600, stops at 97 and at the floor), nothing refitted between phases: 497 samples of 149.0–165.8, median error **1.7 px**, 90 % **4.1**, max **12.1** (just before he touches the platform). Life 2, 90 samples: median 1.2, 90 % 3.0, max 10.1. Life 1 with the jump at the turn (135.30): 90 % 7.0, max 9.5.
- **Platform**, clearing life 148.4–157.23, one start time, two wall turns: mean error **0.7 px**, max **2.2**. Lives 1 and 2 with speed and limits a little rougher: max 2.3 and 3.9.
- Press square 48 × 48: right to within one sample (≤ 8 px) in 5 of 5.

### Observation versus inference

- **Seen:** the turns, their period, both accelerations, the deaths at the top, hanging and not being carried, start of platform and switch 1 with the first step, order of switches and bars, presses without contact with the drawn knob, the door entry.
- **Inferred:** that the clock starts with the spawn (3 lives agree within 0.05 s); the 48 px square (one or two edges tested per switch, never all four); that the jump of 135.29 was pressed just before the turn and not just after it (supported by the press of 154.17, 0.04 s after a turn, which did nothing); that the platform starts by itself to the right in every life (3 of 3).
- **Not the cause of a turn:** the jump button (life 1 looks like it: jumps at 135.29 and 139.23 fall next to turns by chance; the other turns come without a press).

### UNKNOWN

1. **Trigger of the platform's double-back** (one life only). Candidates: his x ≥ ≈ 794 (the door's column) while switch 3 is out; a time, 8.9 s after the platform's start or 1.75 s after switch 3 came out; the return at 157.74 by his x ≥ ≈ 912 or simply 0.5 s later. Not "x 794" alone: he passed it to the right at 144.52 (life 2, switch 1 out) without effect. Lives 1 and 2 ended before the platform had run 5 s, so they do not exclude a time.
2. What happens when the platform slides away from over him while he hangs; whether its sides and its top are solid.
3. What happens in an up phase inside the open pit, or on the rest of the grille; whether he can fall past a grille with the top bar gone but others left (the order makes it impossible).
4. Whether a normal jump (57 px) in the middle of a down phase is unchanged; whether the platform would start with a jump alone after longer than 7 s.
5. Vertical size of the press zones of switches 3 and 4 (is jumping over one possible?).
6. Whether the platform doubles back again later (none in 157.8–166.1).
7. Exact death line at the top (head between 0 and ≈ 12 px outside).

---

## S4 (gravity turns over every two seconds; a platform with teeth underneath, a pillar and a door that flees) — cleared by the owner (recordings `b10_l39_r02_c01`, `b10_l39_r02_c02`)

Times are seconds of r1 (`b10_l39_r02_c01`). Times of r2 are given on the r1 clock: **r2 + 241.458**. On screen from ≈ 198.5, first input 199.83. **4 lives, 3 deaths, 1 clear**; he is in the door in the first frame of r2 (**241.565**), it shuts on him 241.62–241.72.
Clearing life 221.55 → ≤ 241.565 = 20.0 s. No Skip button on screen, no advertisement; the devil screen and S5 follow (r2 1.0–2.9).
**Hole at the break between the chunks: 239.998 → 241.565, inside the clearing life: the entry into the door itself is not recorded.** Other holes only before the stage (196.44–196.57, 198.11–198.49).

**In one breath:** a platform floats in the middle of the room, Nib on its left end, the door on its right end, a slab over the whole of it, a floor far below. The slab goes up out of the picture as soon as he moves. Two seconds after he appears gravity turns over: with no button pressed he floats up, slowly first, then faster, for two seconds; then two seconds of normal gravity; and so on for ever. Whoever is on top of the platform when it turns leaves through the top of the picture and dies. So he has to get down to the floor, be somewhere without a ceiling (or under the one gap in the teeth) when it turns, and let it carry him up. But when he comes up beside the right end, the door runs to the left end, faster than he walks, and a pillar comes up in his way. Then: down again, underneath to the left, and up beside the left end, where the door now stands still.

### Geometry (screen px; play x = screen x − 160)

| Element | x | y | Notes |
|---|---|---|---|
| Platform | **489–1111** (329–951) | top **240**, underside **334** | 13 cells of 48 (489 + 624 = 1113) |
| Slab above it | 489–1111 | lower side **143** (top out of the picture) | gap of 97 to the platform; leaves (R39-4-1) |
| Floor | 160–1440, whole width | **529** | no holes, never moves |
| Side walls | none seen | | he was between x 413 and 1190 only |
| Spawn | centre **513** (353) | feet 240 | on the platform's left end |
| Door, start | frame 1066–1111, light part 1071–1106 | 191–240 | on the right end |
| Door, end | light part from **494** (frame 489–534) | same | on the left end |
| Pillar, up | **920–969** (49 wide) | top **146**, 94 above the platform | cell 10 of the platform |
| Teeth | under the platform, 334 → tips **351** (17 high), pitch ≈ 16–17 | | one gap of 48 without teeth: **489–537** or **920–969** |

```
y 0   ------------------ top of the picture = death ------------------
      |////////////////////// slab, leaves /////////////////////|  y 143
y 146                                     [pillar]
                                          |920-969|       [door]
y 240   N 513 _____________________________|_______|_______1066-1111
        |489             platform                                1111|
y 334   |  gap A  vvvvvvvvvvvvvvvvvvvvvvvvvv gap B  vvvvvvvvvvvvvvvvv|   (only one of the two is open)
         489-537                            920-969

y 529 ________________________________ floor ______________________________________
```

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R39-4-1** | **The slab leaves** | his first movement (4 of 4: after standing 1.1, 0.17, 0.52, 0.0 s) | straight up at **300 px/s**, all of it, out of the picture after ≈ 0.48 s; never comes back in that life | starts 199.815, 203.905, 217.292, 221.553 |
| **R39-4-2** | **Gravity turns over, by the clock** | first turn **2.0 s after he stands at the spawn** (2.01, 2.02, 1.99, 2.02), then **2.0 s up, 2.0 s normal, 2.0 s up …** No matter where he is or what he presses | **Up:** his vertical speed is set to 0, then an even pull of **≈ 210 px/s² upward** (fits 204–218): after 0.5 s 26 px, 1.0 s 105, 1.5 s 236, **2.0 s 420 px**. Lifts him off the ground, walking or standing. **Back to normal:** the speed is set to 0 again (from ≈ 420 px/s up to nothing within one frame), then the usual fall, at most 600 px/s | up from 200.74, 205.76, 209.77, 213.78, 218.77, 223.58, 227.56, 231.58, 235.57 (239.57). Normal from ≈ 207.76, 211.76, 225.57, 229.57, 233.57, 237.57 |
| **R39-4-3** | **The top of the picture kills** | leaving through it | bursts when about half of him is out (last whole picture: drawn feet at 23, 20, 23) | 3 of 3 deaths: 202.19, 215.22, 220.17 |
| **R39-4-4** | **A pillar comes up out of the platform** | Nib **above** the platform and nearer than about one cell to it: his centre at **≈ 862, 861** going right, **≈ 1031, 1030** going left (= his front edge at the lines 873 and 1017, one cell of 48 each side of the pillar). Height does not matter: once he was in the air, feet at ≈ 100 | up 94 px at **≈ 420 px/s** (0.22 s), stands, goes down again at the same speed **1.75 s after it began to rise** (1.75, 1.76, 1.75, 1.74), whether he is beside it or gone. Solid: he is stopped at centre 910 (left) or 981 (right). Did not touch him from below | up 201.285, 212.145, 218.797, 229.625; down 203.02, 213.91, 220.56, 231.36. **Not** set off by passing underneath (life 2 at 206.4 and 208.4, life 4 at 224.2, 226.0, 232.5) |
| **R39-4-5** | **Teeth come out of the underside** | he is **below** the platform and his centre goes under its left edge: between 484 and 501 (≈ 489–497) | all at once, full length within about two frames, everywhere except gap A (489–537). They stay until the end of the life | 204.86 and 222.58; never in lives 1 and 3 (he stayed on top) |
| **R39-4-6** | **The gap moves away from A to B** | below, going right, his centre at **≈ 814** (life 2) and **≈ 814** (life 4); front edge ≈ 825 = a cell line | the nine cells of teeth between the two gaps slide **48 px to the left** in ≈ 0.10 s (≈ 480–500 px/s): A shuts, B (920–969) opens. Before he gets there, so he can use B | 206.20, 223.91 |
| **R39-4-7** | **The gap moves back from B to A** | below, going left, his centre at **≈ 910** | the same teeth slide 48 px to the right in ≈ 0.10 s | 233.99, **one life only** |
| **R39-4-8** | **The door runs to the left end** | he comes up **beside the right end**: drawn feet at y **≈ 328** both times (about the height of the underside), x 1148 and 1124 | **300 px/s** (299, 299) along the platform, 577 px in **1.92 s**, stops at the left end (light part from 494) and stays there. Does not wait or follow; faster than his 244 | 211.13–213.05, 228.92–230.84 |
| **R39-4-9** | The door at the left end is real and stays | he touches it | the usual shutting of the door over him | open with him in it 241.565 and 241.596, shut 241.72 |
| **R39-4-10** | Everything resets | death | slab, door right, no teeth, clock from 0. The room comes back 1.1–1.2 s after the burst | 203.42, 216.46, 221.24 |

**What follows from the numbers.**
- On the platform (feet 240) an upward turn is deadly after **1.46 s**; the pillar beside him does not help, he slides up along it and over it (lives 1, 3). Walking off the right end does not help either (life 2).
- From the floor (feet 529) two seconds carry him to drawn feet ≈ 95–106: above the platform and above the pillar's foot, **not** out of the picture. Safe without doing anything, if nothing is over him.
- Under the platform he is stopped by the underside after ≈ 1.2 s and hangs there for the remaining 0.8 s, then drops. Only a gap is without teeth.
- From the right end he cannot catch the door: 300 against 244 px/s, and the pillar stops him at 981 for 1.75 s.

### How Nib moves here

| | Value | Compared with the usual |
|---|---|---|
| walk | **243–244 px/s** (242.7, 243.8, 244.0, 243.6, −244.3) | the same |
| in the air / floating, sideways | ≈ **210–220 px/s** (217, 218, 219, 208), full control left and right, also while he floats up | about a tenth slower than on the ground |
| jump (normal gravity) | rises ≈ **63** (240 → drawn 177; 529 → 466) | the same |
| jump cut by a turn | life 3: speed set to 0 about 8 px above the platform, floats up from there without having landed. Life 4: he jumps at 239.35, is at the top (drawn feet 463–466) when it turns, so he starts 60 px higher | |
| Jump while floating | pressed 227.80–227.83, no effect on his path | |
| hanging under the platform | upright, feet down (not turned over), head at the underside | walking there was not tried |
| falling | usual, at most 600 px/s | the same |

Drawn feet in the floating / jumping pose are ≈ 6–9 px higher than in the standing pose; the start of a float is drawn feet ≈ 521 (floor) or ≈ 235 (platform).

### Attempts

| # | Stands from | Burst | Killed by | How |
|---|---|---|---|---|
| 1 | 198.73 | 202.19 | top of the picture | holds Right. Floats off at x ≈ 745, stopped by the pillar at 910, goes up along it and over it, out at x 1023 |
| 2 | 203.74 | 215.22 | top of the picture | goes down on the left (x 421), under the platform to the right; the 1st turn takes him to gap B (stands at 967 under it); out on the right, waits at 1147, 2nd turn carries him up, the door runs. Lands on the platform at 212.13, pillar in front of him; waits 1 s, walks off to the right, **3rd turn catches him at the edge**, out at x 1185 |
| 3 | 216.77 | 220.17 | top of the picture | as 1, with a jump at 218.36; turn at the end of the jump |
| **4** | 221.55 | — | **cleared, in the door ≤ 241.565** | below |

### Winning route (life 4)

| Time | Input | Nib x | What happens |
|---|---|---|---|
| 221.55–222.03 | Left | 513 → 420 | off the left end; slab leaves |
| 222.22–224.41 | Right | 413 → 925 | on the floor 222.35; teeth 222.58; **turn 1 (up) 223.58** at x 742; gap moves to B 223.91 |
| 224.76–225.57 | none | 936 | hangs in gap B; normal again 225.57, drops |
| 225.85–226.85 | Right | 936 → 1190 | on the floor, out on the right |
| 227.56 | none | 1190 | **turn 2 (up)** |
| 228.60–230.06 | Left | 1190 → 981 | against the end of the platform (1124) until he is above it, then over it; **door runs 228.92**; pillar 229.63 |
| 229.57 | (Left) | 1040 | normal again, lands behind the pillar 229.94 |
| 230.27–231.03 | Right | 981 → 1161 | back off the right end before the next turn; on the floor 231.48 |
| 231.24–232.00, 232.50–232.67 | Left | 1161 → 985 → 936 | **turn 3 (up) 231.58**; steers himself under gap B, hangs there 232.78–233.57 |
| 233.87–235.60 | Left | 936 → 505 | on the floor under the teeth; gap moves back to A 233.99 |
| 235.57–237.57 | none | 505 | **turn 4 (up)**: hangs in gap A from 236.76, drops |
| 238.38–238.55 | Left | 504 → 456 | on the floor, one step out from under the platform, waits |
| 239.35–239.48 | Jump | 455 | jumps just before **turn 5 (up) 239.57** |
| 239.998 | none | 455, feet 446 | last frame of r1 |
| ≤ 241.565 | Right | in the door | in the door at the left end; Right is still held |

### Observation versus inference

- **Solid:** geometry; the clock of gravity (9 turns in 4 lives); the way he floats; the door's speed; the pillar's times; the slab.
- **Checked by predicting and comparing with the frames.** Floating up, one model for all (turn at stand + 2.02 + 4k s, 210 px/s², fixed start height): 342 frames in 9 floats, mean error 2.1 px, 90 % within 4.6, worst 9.3 (life 3; 2.5 with its own best start time). Door 300 px/s: 114 frames, mean 1.1, worst 2.8. Pillar (420 px/s, down after 1.75 s): 232 frames, mean 1.0, worst 7.7 (only while it moves). Slab 300 px/s: 54 frames, mean 1.4, worst 3.0.
- **Inferred:** the clock starts when he appears, not at his first input (first input to turn varies 1.1–2.0 s, appearing to turn 1.99–2.02). That the slab reacts to movement rather than to the button (cannot be told apart).
- **Inferred: the teeth kill.** Nobody died on them. In life 2 he hangs at x 967 in gap B with his right foot and side drawn over the first tooth beyond it (drawn 954–980, teeth from 969) and lives: what touches is narrower than what is drawn, by about 10 px or more.
- **Inferred: the door's line is a height** (feet ≈ 328) on the right of the platform. Both times it is also 1.36 s after the turn, because he rises the same way from the floor; the two cannot be told apart by numbers. It is not the clock alone: at the same moment of other turns, while he hung under the platform, the door stood still (207.12, 224.93).
- **Inferred:** the last 1.57 s. The model puts his feet level with the platform's top at ≈ 241.06; from then on a step to the right brings him to the door.

### UNKNOWN

- How he goes into the door exactly (hole 239.998–241.565), and at what time and height it takes him.
- What happens if he comes up on the **left** while the door is still on the right (does the door stay? does the pillar come?).
- Whether the door also runs when he walks up to it on the platform. Nobody got nearer than x 1024, and that was at the top of the picture.
- Whether the pillar comes up a second time in one life; whether it lifts or hurts someone standing on it.
- Whether the gap goes back and forth every time (A → B seen twice, B → A once), and whether B → A needs the door to be on the left or only the line at 910.
- Whether he can walk along the underside in a gap while he hangs; whether Jump does something there.
- Whether the slab stays if he never moves, and what the first turn does then.
- Whether the picture has walls or wraps at the sides.

---

## S5 (a room without a floor; every 2 seconds his gravity turns over, up and down in turn; two blocks are only painted; the door slides away once) — cleared by the owner through the door (recording `b10_l39_r02_c02`)

Times are seconds of chunk r2 (slice `l39_s5`, 2.0–135.5). HUD five squares. **17 lives, 16 deaths, 1 clear**, in the door at **132.16** (life 17, on screen from 112.78 = 19.4 s; from his first input 115.62 = 16.5 s).
"Skip >>" is on offer from ≈ 21.5, never used. Teeth close the door 132.7–132.95, the advertisement starts at 133.85.
Recording: no hole > 0.15 s inside a life. x and y are screen px (play x = x − 160). "Head" = top of Nib's picture; his feet standing = head + 40 (the picture in the air is drawn only 32–34 high).

**In one breath:** he starts on a ledge at the right edge, there is no floor anywhere. 2.0 s after he appears the picture trembles and he begins to *rise*, slowly and faster and faster, until 2.0 s later it trembles again and he drops like a stone. This goes on for ever, 2 s up, 2 s down, whatever he does. Out of the top = dead, out of the bottom = dead. He has to hang under a solid piece or be on the way sideways while it is "up", and be over a step while it is "down". The steps are thin and open from below. The square in the middle and the small stub at the upper right look like safe ceiling / floor but are only painted: he goes through. When he comes up to the door from below right, its block jumps one tile to the right, onto his path; he has to go down again, wait a whole turn and come up on its left side.

### Geometry (screen px; play x in brackets; ± 3)

| Element | x | y | Notes |
|---|---|---|---|
| Start ledge | 1351–1440 (1191–1280) | 289–337 | **solid**, also from below: he hung under it at head 337 (life 11) |
| Upper ledge | 1351–1440 (1191–1280) | 143–191 | **solid**: the roof over the start; he hangs under it at head 194 (6 lives) |
| Lower right step | 1354–1440 (1194–1280) | 529 | thin |
| Right pillar | 1063–1111 (903–951) | from the top to 386 | **solid**; pressed against it his centre stops at 1124 |
| Steps right of the middle, bottom to top | 1020–1109, 971–1060, 923–1014, 874–966, 829–917 | 480, 431, 386, 337, 289 | thin, each ≈ 90 wide (2 tiles), next one 48 to the left and 48 up |
| Steps left of the middle, top to bottom | 589–677, 540–629, 491–580, 443–534, 394–486 | 289, 337, 386, 431, 480 | thin, the mirror picture |
| Middle stub | 729–777 (569–617) | top to 97 | **solid** from the right side (lives 6, 15: centre stops at 789) and from below (life 10: head stops at 97); upper part behind the HUD squares |
| **Middle square** | 729–777 (569–617) | 337–386 | **only painted**, he falls through behind it (2 lives) |
| **Upper right stub** | 1209–1257 (1049–1097) | 49–94 | **only painted**, he rises through behind it (1 life). Later half hidden by "Skip >>" |
| Left pillar | 391–440 (231–280) | from the top to 386 | **solid**; pressed against its right side his centre stops at 453 |
| Step under the door | 203–294 (43–134) | 337 | thin |
| Door block | 200–249 (40–89), after the trick **249–297** (89–137) | 143–191 | **solid** from below (hangs at head 194) |
| Door | on the block, 48 wide | 97–143 | real; taken from the air and from the side |
| Spawn | centre 1379 (1219) | feet 289 | forms on the spot |
| Death lines | top: head ≈ −10 (feet still ≈ 20 below the edge); bottom: feet ≈ 755; **right edge**: centre ≈ 1437 | | the left edge was never tried |

Thin step = dashed line 5 px thick: open from below in both directions of gravity, carries from above.

```
y   0        ||                    |mid|                   ||          (painted
y  97 [D]    ||                    |stub|                  ||           stub 1209)     
y 143 [B]->  ||                                            ||                    ======== upper ledge
y 194        ||                                            ||                      N hangs here
y 289        ||          -----                  -----      ||                    ==N===== start ledge
y 337 -----  ||       -----      (painted sq)      -----   ||
y 386        ||    -----                              ----- ||
y 431            -----                                  -----
y 480          -----                                      -----
y 529                                                                            -------- lower right step
      203    391  443  540  589     729-777    829  923  1020 1063               1351-1440
```

### How gravity turns (numbers to type in)

- **Clock:** first turn (to "up") **2.03 s after Nib appears** (≈ 2.3 s after the room is drawn); after that **every 2.00 s**, up, down, up, down … Life 17: turn 1 at 114.80, turn 9 at 130.80, 16.0 s for 8 turns. The clock does not care for his place, jumps or walking, it goes on after his death, and starts anew with the new life.
- **At every turn his vertical speed is set to 0** (up and down).
- **"Up": 210 px/s² upwards**, no limit seen up to ≈ 400 px/s. From rest he rises 105·t²: 26 px in 0.5 s, 105 in 1 s, 236 in 1.5 s, **420 in the full 2 s**.
- **"Down": normal** 2350 px/s², limit 600 px/s (0.26 s to reach it): 57 px in 0.22 s, ≈ 1120 px in the 2 s.
- He is **not** turned upside down: head up all the time, the "in the air" picture while "up", also while he hangs under a ceiling. Left / Right work as always, in the air too: **243 px/s**; after letting go he glides ≈ 10–20 px.
- The whole picture trembles 2–3 px for **0.20–0.25 s** at each turn. The first trembling frame comes 0–60 ms *after* the turn: it is no warning.

### Rules

| R-ID | Rule | Trigger | Behaviour | Evidence |
|---|---|---|---|---|
| **R39-5-1** | **Gravity turns over every 2 s** | the clock only: 2.03 s after he appears, then every 2.00 s | as above | 11 of 11 lives that lasted > 2.1 s; first trembling frame 2.07–2.11 s after he appears in all 11 (e.g. 5.074, 15.651, 23.889, 31.975, 50.706, 58.324, 73.195, 79.850, 84.806, 101.116, 114.849); 27 more turns 2.00 s apart (± 0.07, the recording's grid). It also goes on after a death: 38.006 → 41.985, two periods |
| **R39-5-2** | **The middle square is painted** | none | falls through at full speed, hidden behind it | life 6 (38.54–38.64), life 15 (107.66–107.76); no change of speed, square stays |
| **R39-5-3** | **The upper right stub is painted** | none | rises through it, hidden behind it | life 3, 16.82–17.06; no change of speed |
| **R39-5-4** | **The door block slides one tile to the right** | Nib coming from the right below it, his centre at x **304 → 296** (y head 280 → 271, "up"). One life | **+48 px at ≈ 600 px/s**, 0.08 s (left edge 200, 220, 240, 249 at 124.038, .071, .106, .138), then stays for good; the door goes with it, the step under it does not | life 17. It ends exactly over him: he bumps its underside at 124.34 (centre 253) |
| **R39-5-5** | It does it only once | — | he hung under it twice more, walked to 217, rose past its left side, touched the door: nothing moved | 124.14–132.2 |
| **R39-5-6** | Top, bottom and right edge of the picture kill | leaving it | burst | top 5, bottom 10, right edge 1 (47.17, he walked along the lower right step to 1434) |
| **R39-5-7** | Thin steps are open from below | — | rises through them without losing speed, also with a normal jump (27.40: jumps from 480 onto 431) | right side: 289, 337, 386 4 × each, 431 6 ×. Landings: 480R, 431R, 529R, 289L, 337L, 386L, 431L, 480L, door step |

Nothing else moves in any life (picture compared frame by frame; only the trembling and the door block).

**What follows from the numbers.**
- **He must touch the upper ledge first.** Hanging there kills his speed; from its left end (free at x ≈ 1345) he then rises slowly. If he walks out *before* he touches it (he touches 0.72 s after the turn), he is out of the top before the next turn: lives 3 and 12.
- Pressing Left 0.79–0.93 s after the turn (lives 5, 6, 13, 15, 17) brings him to the right pillar at head 54–94 when it turns to "down". The pillar guides him straight down (x 1124), he steers left as soon as he is under y 386 and lands on 480R (1020–1109). 7 of 7 (these five, and lives 9 and 10, which came up from 529R).
- From 480R up to head 0 he has 440 px = more than the 420 of one turn: he cannot fall out of the top from there with a clean start. From 431 or higher he can.
- **A jump in the same moment as the turn to "up" keeps its jump speed** (≈ 520–600 px/s): straight out of the top in 0.7 s (life 5, 27.90).
- On the left side he must be on **480L** when it turns to "up": only from there he gets under the left pillar (386), and only in the first **≈ 0.7 s** (rise 54 px). From 337L he comes up on the wrong side of the pillar and is caught between pillar and nothing: out of the top (lives 10 and 13).

### Nib's movement compared with the usual

| | here | usual |
|---|---|---|
| walk, on the ground and in the air | 243 (air 235–244, ground 230–248) | 244 |
| jump, "down" phase | 55–57 (249 → 194); 63 seen once where he came to stand on a step | 57 |
| fall | 2350 px/s², limit 600 | same |
| "up" phase | 210 px/s² upwards, speed 0 at the start | does not exist |
| wrapping round the picture, being thrown, sticking | none | |

What looked like "being thrown" in the overview is the slow rise.

### Attempts

| # | Appears | Burst | Killed by | How far |
|---|---|---|---|---|
| 1 | 2.97 | 8.15 | bottom | waits, hangs under the roof, out to 1219; turn to "down" at 7.05 above nothing |
| 2 | 9.69 | 10.95 | bottom | walks off to the left at once |
| 3 | 13.55 | 17.19 | **top** | leaves before touching the roof; rises through the painted stub at 1223 |
| 4 | 18.56 | 20.03 | bottom | jumps to the left at once |
| 5 | 21.82 | 28.60 | **top** | pillar, 480R, jumps to 431R, jumps again exactly at the turn (27.90) |
| 6 | 29.90 | 39.21 | bottom | 480R, up over the right side, stops at the middle stub (789); falls through the **painted square** |
| 7 | 43.19 | 44.36 | bottom | drops off the left end, steers back right too late (1364 at the bottom) |
| 8 | 46.00 | 47.20 | **right edge** | drops, steers back, lands on 529R, runs on out of the picture |
| 9 | 48.60 | 54.31 | bottom | 529R, up, pillar, 480R; runs off its left end, Jump pressed a moment too late does nothing (53.81) |
| 10 | 56.22 | 68.01 | **top** | 529R, pillar, 480R, up, middle stub, 289L, 337L; "up" catches him at 514, wrong side of the left pillar |
| 11 | 71.12 | 75.94 | bottom | 529R, hangs under the **start** ledge, out too late, 1240 at the turn, misses 480R |
| 12 | 77.77 | 81.38 | **top** | leaves before touching the roof |
| 13 | 82.74 | 94.53 | **top** | the right way to 337L; waits there one second too long; as 10 |
| 14 | 95.87 | 96.97 | bottom | as 7 |
| 15 | 99.04 | 108.33 | bottom | as 6: middle stub from the right, **painted square** |
| 16 | 109.97 | 111.24 | bottom | walks off at once |
| **17** | 112.78 | — | **cleared 132.16** | below |

### Winning route (life 17)

| Time | Turn | Input | Nib (centre x, head y) | What happens |
|---|---|---|---|---|
| 112.78–114.80 | down | none | 1379, 249 | waits on the start ledge |
| 114.80 | **up** | none | 1379, 249 → 194 | rises 55, hangs under the upper ledge from 115.52 |
| 115.62–116.62 | up | Left | 1370 → 1124, 194 → 107 | out from under it, up to the right pillar |
| 116.80 | **down** | Left held | 1124, 74 → 389 | falls along the pillar, under its end to the left |
| 117.54 | down | Left to 117.79 | 1105 → 1037, 440 | lands on **480R**, stops near its left end, waits 1.1 s |
| 118.80 | **up** | none | 1037, 440 → 411 | rises |
| 119.33–121.60 | up | Left | 1033 → 664, 411 → 17 | over the whole right side, through 431, 386, 337, 289; passes the left end of the middle stub at 116 → 103 (724, clear by a few px) |
| 120.80 | **down** | Left held | 664, 17 → 297 | falls to the left |
| 121.40 | down | Left | 553, 297 | **337L**, runs on, off its left end |
| 121.70 | down | none | 509, 346 | **386L**, stands 0.24 s |
| 121.94–122.27 | down | Left | 504 → 434 | off it, touches the edge of 431L, drops past it |
| 122.47 | down | none | 425, 440 | **480L**, under the left pillar |
| 122.80 | **up** | none | 425, 440 → 406 | rises |
| 123.37–123.60 | up | Left | 421 → 364, 406 → 371 | passes **under the left pillar** with 0–3 px to spare (head 389 at 389, 383 at 381) |
| 123.84–124.21 | up | Left | 350 → 264, 329 → 234 | **at 304 → 296 the door block jumps right**, 124.04–124.14 |
| 124.34 | up | none | 253, 194 | hangs under the block |
| 124.80 / 125.10 | **down** | none | 253, 297 | lands on the step under the door |
| 126.80–128.80 | **up** | none | 253, 194 from 127.79 | waits one more turn, hangs under the block again |
| 128.80 / 129.11 | **down** | Left 129.39–129.49 | 253 → 217, 297 | goes to the left end of the step |
| 130.80 | **up** | none | 217, 297 → 134 | rises past the left side of the block |
| 132.06 | up | Right | 219 → 244, 131 → 103 | into the **door** from the left, 132.16 |

(Turn times from the model: 114.80 + 2 s steps.)

### Check of the model

A small simulation got only: the moment Nib appears, his measured x, his jump presses and (life 17) the time of the block's slide. It then predicted his height for the whole life with the numbers above (solid pieces and steps from the table, square and stub left out, support ± 4 px beyond a step's end).
**All 17 lives, 2877 frames: median error 1.0 px, 90 % ≤ 6 px, 95 % ≤ 8.5 px, largest 23 px** (one frame at 600 px/s is 20 px). All landings, hangs and exits come out right.
The same with one thing changed: speed kept at the turn → 90 % 33 px, largest 191; period 1.98 or 2.02 s → 90 % 19–23 px, largest ≈ 290; 220 px/s² → 90 % 14 px, largest 79; 200 px/s² → 90 % 7.6 px. (210, 2.03, 2.00 and ± 4 were tuned on these same lives; there is no second recording to test them on.)

### Observation versus inference

- **Solid:** clock, speeds, speed 0 at the turn, which pieces carry (all but the ones named below), painted square (2 lives), geometry, the clear.
- **One life only:** painted upper right stub; the slide of the door block (distance, speed, once); hanging under the start ledge and under the middle stub; death at the right edge; landings on 386L, 431L, 480L, door step.
- **Inference:** what sets off the door block is his x (≈ 300, his left side at the right end of the step under the door ≈ 290); it could as well be nearness to the door, a height or a time (1.24 s after the turn). That the clock counts from his appearing and not from the drawing of the room (constant distance between the two).

**UNKNOWN**
- The exact trigger of the door block, and whether it would come if he approached from the left, from above or during "down".
- Whether he can still take the door from the right after the slide (x > 310, there is free space to the pillar at 391).
- What Jump does while he hangs under a ceiling or rises: never pressed.
- Whether the left edge of the picture kills.
- Whether steps 386R, 337R, 289R carry him (only ever passed from below), and 431L in its middle.
- Whether the underside of a pillar stops him like the ledges (he always slipped past), and a speed limit for the rise above ≈ 400 px/s (600 after the jump at the turn).
- Whether the upper right stub is painted in every life (only life 3 got there).

