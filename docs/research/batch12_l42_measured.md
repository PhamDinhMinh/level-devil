# Reference L42 — measured notes (Batch 12, owner's play, passive recording)

Status: **5 / 5 stages measured** (one agent per stage). Recorded 2026-12-24, the owner played, Claude recorded passively; **all five stages cleared through the door, none with Skip.**
Captures: `~/qaplay-runs/batch12/` (`b12_l42_c01` … `_c05`), on this Mac only, not in git.
Units: screen px of the 1600 × 720 capture, play px = screen px − 160, unless a stage says otherwise.

**The level's idea: a small block with a face walks through the room ("the walker").** Four stages long it is harmless, a step, a clock and a presser of buttons; in the fifth it kills.

| Stage | The walker | Lives / deaths | Cleared |
|---|---|---|---|
| S1 | the step he needs, and it presses the button that arms the floors | 6 / 5 | c01 100.35 |
| S2 | a clock on its way to a button; every button of his makes it quicker | 7 / 6 | c01 221.97 |
| S3 | a row of up to 16, stepping stones over a slab that runs away | 6 / 5 | c02 60.80 |
| S4 | a lift that grows with every button | 17 / 16 | c04 41.08 |
| S5 | three of them, and here they kill; the second copies his jumps | 37 / 36 | c05 152.2 |


---

## S1 (three corridors in a zigzag, a walking block that presses the buttons, a second one that drops from the ceiling): cleared by the owner through the door (recording `l42_s1`, cut from `b12_l42_c01`)

Times are seconds of b12_l42_c01. Room on screen at 11.5, first input 13.10. **6 lives, 5 deaths, 1 clear**, in the door at **100.35** (last seen at x 1156 at 100.33; door shuts 100.85–101.1, dark change of stage from 101.87, stage 2 appears about 103.6; no advertisement, no Skip). Clearing life 77.96 → 100.35 = 22.4 s, from the first key (79.01) 21.3 s.
Units: about 33 ms between samples, screen px of the 1600 × 720 capture (edges ± 1.5, Nib ± 3), **play px = screen px − 160**. "x" of Nib = centre of mass of his black shape, "feet" = its lower edge; "x" of a walker = its **left edge** unless "centre" is said. **W1** = walker in the bottom corridor, **W2** = the one behind the dashed square, **BL** / **BU** = lower / upper button.
Recording holes > 0.09 s: 23.66–23.83, 28.77–29.11 (**the 2nd death is in it**), 33.85–34.07, 38.95–39.18, 44.09–44.43, 59.60–59.81, 101.49–101.60, 103.14–103.56. "Skip >>" on offer in life 5 (seen at 66.6, not yet at 64.2, i.e. after the 4th death); never used.

**In one breath:** he starts in the bottom corridor between a button (left wall) and a block with a face that comes walking towards that button. The way up is 96 px high, too much for his jump, so he needs the block as a step: he pushes it all the way to the right into the shaft, gets on it and jumps up to the middle corridor. From there it is a race to the left end: the block walks back to the button below, and when he is a quarter of the way it suddenly runs (96 → 225 px/s). It presses the button just as he hops into the pocket at the left; teeth shoot out of both lower floors. The same button lets a second block fall out of the ceiling of the top corridor, and that one walks left towards a second button in the pocket which takes the whole top floor away. He must not touch that button, and must not simply jump over the second block either: he pushes it in front of him all the way to the door, jumps over it there, lets it run off, and steps into the door.

### Geometry (screen px; play px in brackets). Everything lies on a 48 px grid

| Element | x | y | Notes |
|---|---|---|---|
| Top corridor | 200–1208 (40–1048) | 144–288 | 144 high; floor from 344 to 1208 |
| **Pocket** (left end) | 200–344 (40–184) | 288–336 | open to the top corridor above; its floor (y 336) only 200–296, the part 296–344 is the hole down to the middle corridor |
| **Slab 1** = top floor | 344–1208 (184–1048), then solid | 288–336 | 48 thick; the part 344–1160 is movable (R42-1-9), 1160–1208 under the door stays |
| Middle corridor | 296–1400 (136–1240) | 336–384 | 48 high |
| Slab 2 = middle floor | (solid) –1304 (1144) | 384–432 | right end at 1304 |
| Right shaft | 1304–1400 (1144–1240) | 336–480 | 96 wide, 96 up from the bottom floor to slab 2 |
| Bottom corridor | 440–1400 (280–1240) | 432–480 | 48 high (a walker is 42: nobody gets over it in here) |
| Spawn | 707 (547) | feet 480 | 704 in some lives |
| **W1** start | 1064–1106 (904–946) | 438–480 | |
| **Dashed square** with W2 in it | 776–824 (616–664) | 48–96 | outline with the two eyes, visible from the start; above it solid |
| **W2's shaft** (after BL) | 776–824 | 48–144 | opens into the top corridor |
| **BL** | 440–457 (280–297) | base 440–472, cap about 446–467 | on the left wall, sticks out 17; pressed ≈ 3–5 |
| **BU** | 200–217 (40–57) | base 296–328, cap about 300–322 | on the left wall of the pocket, same shape |
| **Door** | 1160–1208 (1000–1048) | 240–288 | right end of the top corridor, against the wall 1208; real, never moves |
| **Teeth, middle** | 296–1304 (136–1144) | 368–384 | 63 teeth, pitch 16, 16 high (measured 14–16), whole floor |
| **Teeth, bottom** | 440–1400 (280–1240) | 464–480 | 60 teeth, pitch 16, whole floor (seen from 486; the first ones are behind W1) |

Pocket floor and top corridor never get teeth.

```
                          [W2] 776-824
      200    296 344       |  |                                   1160 1208 1400
 144  +-------------------+    +-------------------------------------+
      |                                                          [door]
 288  |          =================== slab 1 =========================####
      |BU>       ====================================================####
 336  #######|    ....................................................    |
      #######|  teeth ^^^^^^^^^ (after BL)                               |
 384  ############################ slab 2 =================|1304         |
 432  ##########440+---------------------------------------+             |
      #############|BL>      Nib 707        <- W1 1064                   |
 480  ####################################################################
```

### The walker (both the same)

| | measured |
|---|---|
| Size | 42 wide, 42 high with short legs (body about 34 + legs 8), terrain colour, two eyes about 13 px under its top. Standing on it Nib's feet are at 437 (floor 480) and 342 (floor 384) |
| Direction | always left. It never turns, neither at the wall nor at Nib |
| **Slow** | **96 px/s** (95.4–96.7 in 11 stretches, residual ≤ 2 px) |
| **Fast** | W1 **225** px/s (224.3–227.1, 4 lives), W2 **255** px/s (254.6 and 253.5) |
| Starts | W1: 2 frames (0.07 s) after Nib's first movement; stands still until then (all lives, up to 1.5 s seen) |
| Idle Nib in its way | slow: it stops, he is not moved (33.8–35.5, 46.3–47.0, 82.9–83.4, 84.55–84.7). Fast: it shoves him along at **12 px/s** (96.4–98.96: 1136 → 1104) |
| Nib pushes it to the **right** (against its walk) | slow: **242 px/s**, his full walk (5 long pushes, one in each of lives 2–6); fast: only **115 px/s** (91.55–96.05, 520 px). His centre is then 14 in front of its left edge |
| Nib pushes it to the **left** (in its direction) | slow: **187–189 px/s**, slower than he walks alone (22.85–23.38, 28.28–28.76). Fast: never done |
| Pushed against the wall | he stops too (1344 beside W1 at 1357–1400) |
| Nib on top | solid; **he is not carried**: it walks on under him at 96 and he drops when no overlap is left (20.95–21.2, 35.9–36.2, 59.0–59.15, 69.1–69.2, 84.95–85.35) |
| Kills? | no, not by touch, from any side it was touched. Never fell on him, never crushed him against a wall |
| Teeth | do not hurt it: W1 stands, W2 falls and walks (76.0–78.0, at 96 px/s) in them |
| Edges | walks off them; falls with about 1900 px/s² (fit: 85 px in 0.29 s), going on at its walking speed in the air |

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R42-1-1** | W1 sets off for BL | Nib's first movement, either direction | left at 96 px/s. Undisturbed 1064 → 460 would take 6.3 s | 6 of 6 lives |
| **R42-1-2** | **W1 is the step** | — | the step of slab 2 is 96, his jump 57: without W1 he fails (24.76–25.1, feet only up to 417). From W1 in the shaft: 437 − 57 = 380 < 384, just enough | up in 4 of 4 tries with a jump off W1 from there (36.2, 59.35, 69.3, 85.36); in life 2 he waited too long on it and dropped |
| **R42-1-3** | **W1 begins to run** | Nib in the **middle corridor, x ≈ 1074.7** (play 915) going left | 96 → 225 px/s at once, no sign; stays so to the button | 4 of 4 lives: 1074.7, 1074.1, 1075.1, 1075.2, with W1 at left edges 1181, 1198, 1207, 1161 and heights/times all different, so it is his place that counts |
| **R42-1-4** | **BL can be pressed by both** | W1's left edge at ≈ 460, or Nib's side at ≈ 457 | Nib: life 1 (14.80–14.84). W1: lives 2 (28.74–28.77, pushed by Nib), 3 (40.52–40.55), 4 (63.69–63.73), 5 (73.72–73.75), 6 (89.52–89.56). Same effect. Once, stays in; W1 walks on to the wall (440) and stands there for good | 6 of 6 |
| **R42-1-5** | **Teeth out of both lower floors** | BL | middle corridor: first seen 0.03 s after, full after 0.07 s; bottom: 0.10–0.13 s after. Stay to the end of the life. Kill at once; only W1, W2 and the pocket are safe | 6 of 6; killed him in all five lost lives |
| **R42-1-6** | **W2 drops** | BL, the same moment | the bottom of the dashed square opens sideways within 0.07 s; W2 starts to fall 0.15 s after the press, is out of the shaft after ≈ 0.45 s and on slab 1 after ≈ 0.6 s, already walking left (x 780 → 770) at 96 px/s | 6 of 6 (complete in lives 3, 5, 6) |
| **R42-1-7** | **W2 begins to run** | Nib in the **top corridor, x ≈ 478.6** (play 319) going right, W2 then at 681 | 96 → 255 px/s towards him, at once | life 6 only (91.05). Lives 3 and 5 fit: he was never beyond 412, W2 stayed slow |
| **R42-1-8** | W2 goes for BU | — | off slab 1 at 344 it drops onto the pocket floor (46.1–46.25) if its left part finds it, and walks on towards BU. Nib standing in the pocket at 273 stopped it at 283–326, only 13 px of it on the pocket floor (46.3–47.0); a short push to the right dropped it into the hole, where it stands at 298–340 in the teeth, a **safe step** 6 px lower than the pocket floor | life 3. **It was never seen to reach BU** |
| **R42-1-9** | **BU takes the top floor away** | Nib touches BU (from above in life 3, 49.44; walking in life 5, 73.93) | slab 1 opens at both ends at once, 1 frame later: left edge 344 → 728, right edge 1160 → 776, both at **195 px/s**, 1.97 s. A square of 48 × 48 (728–776, y 288–336) is left, stands **1.0 s**, then shrinks to its middle and is gone after 0.45 s (52.46–52.91). 1160–1208 under the door stays. Never comes back. The top corridor is then useless: from the pocket the far bank is 816 px away | 2 of 2 |
| **R42-1-10** | Door | Nib at x ≈ 1158 on the floor | he is in. The door does not stop W2, which stood in front of / half behind it (1146–1188) | 100.35 |
| **R42-1-11** | Everything resets | death | Nib's dots gather again 0.8–2.5 s after the burst (the retry is probably the player's); W1, buttons, teeth, slab as at the start | 5 of 5 |

**The two races (reckoned from the laws, checked where a life is named).**
- *Race 1.* From the line 1074.7 he needs 3.09 s to x 320, where he must be in the air. W1 needs (left edge − 460) / 225. So **W1's left edge must be ≥ ≈ 1155 when he passes 1074.7**, that is ≥ ≈ 1245 when he steps onto slab 2. Seen: 1181, 1198, 1207, 1161, slack between his passing x 320 and the press 0.11, 0.18, 0.21, 0.01 s. In the clearing life he had idled 0.4 s on W1: the last moment.
- *The hop into the pocket.* The ceiling (slab 1) ends at 344 and the wall of the pocket floor stands at 296: jump between x ≈ 335 and 307. Life 4 pressed Jump at 353, still under the slab: head on the ceiling, no height, he stood at 307 against the wall with the key held (no second jump) and the teeth came.
- *Race 2.* W2 left alone presses BU (inferred) about (x − 334) / 255 + 0.5 s after he has jumped over it at x; he needs (1158 − x) / 244 to the door, and the floor goes first right in front of the door. Equal at x ≈ 690. So jumping over W2 where they meet (573) would be about 1 s too late (a gap of up to ≈ 100 px could still be jumped, so a little less in practice); pushing it to the right first is what makes it work. He pushed it to 1135.

### The sequence (what he meets)

1. Bottom corridor: Nib between BL and W1. Touch BL: dead 0.1 s later. Let W1 pass is impossible (corridor 48, walker 42).
2. Push W1 right into the shaft (242 px/s), jump on it, then up left onto slab 2.
3. Middle corridor to the left; at 1074.7 W1 runs.
4. Hop into the pocket; BL is pressed below: teeth, W2 falls. **Stop before BU** (he stopped at 250; BU ends at 217, 26 px left of his box).
5. Up on slab 1 (48 high), right; at 478.6 W2 runs at him; push it to the door at 115 px/s.
6. At the door it blocks: with W2 between him and the door he cannot get in. Jump straight up (or stand and be shoved back at 12 px/s), it runs through under him, walk into the door.

### Nib's movement compared with the usual

| | measured | usual |
|---|---|---|
| walk | 243.1–245.1 px/s, both ways, 8 stretches | 244 |
| jump | feet 288 → 231 = 57 (98.98–99.21); in the air 0.55 s | 57 |
| jump in the middle corridor | 8 px of headroom, nothing | |
| after letting go | slides ≈ 12–15 px | the same |

Nothing odd in his own movement.

### Attempts

| # | Appears | First burst | Killed by | How |
|---|---|---|---|---|
| 1 | room 11.5 | 14.92 | bottom teeth | walks left and presses BL himself (14.82) |
| 2 | 17.4–17.7 | 28.8–29.1 (hole) | bottom teeth | pushes W1 into the shaft, gets on it, waits, drops off as it walks away; shoves it left for a moment, goes back and jumps in vain without it, catches it up and himself pushes it into BL (28.76) |
| 3 | 29.9–30.2 | 54.54 | middle teeth | everything right up to the pocket (40.55). Waits 40.75–47.05 for W2 to come over, holds it back with his body, pushes it into the hole as a step; stands on it; goes back and presses BU (49.44); watches the floor go; then jumps from W2 to the right into nothing |
| 4 | 55.8–56.05 | 63.75 | middle teeth | jump into the pocket pressed too early, under the slab |
| 5 | 65.9–66.1 | 75.54 | middle teeth | reaches the pocket and runs on into BU (73.93); hurries up to the right (75.04) but the edge is already at 590: falls at 411 |
| **6** | 78.0–78.3 | — | **cleared 100.35** | below |

The long wait of 41–48 s is therefore his own choice (dealing with W2 in the pocket), no trap of the room. The changed floor at 50–55 and 74–77 is BU, pressed by Nib both times.

### Winning route (life 6)

| Time | Input | Nib x | What happens |
|---|---|---|---|
| 79.01–81.7 | Right | 704 → 1344 | W1 met at 80.07 (its left edge 971), pushed to the wall of the shaft (1357–1400) |
| 82.7–83.8 | Left, then Right in taps | 1344 → 1313 → 1341 | W1 follows and is held |
| 84.09–84.5 | Jump, Left | 1341 → 1316 | comes down left of W1, which is held at 1329 |
| 84.62 | Jump | 1316 | straight up; W1 walks in under him; stands on it from 84.95 (feet 437) |
| 85.36–89.75 | Left (+ Jump 85.36) | 1316 → 261 | onto slab 2 at 85.5; line 1074.7 at 86.44; **Jump at 331 (89.47)**; W1 presses BL at 89.54; into the pocket |
| 89.8–90.1 | none | 250 | teeth out, W2 falls |
| 90.10–96.32 | Right, Jump at 274 (90.21) | 250 → 1135 | on slab 1 from 90.5; line 478.6 at 91.05; W2 met at 91.47 (he 573), pushed on at 115 px/s |
| 96.32–98.96 | none | 1136 → 1104 | W2 in front of the door shoves him back 12 px/s |
| 98.98 | Jump on the spot | 1104 | W2 passes under him (free from 99.12), 255 px/s |
| 99.53–100.12 | none | 1104 | |
| 100.12–100.35 | Right | 1104 → 1158 | in the door; W2 is then at 795 |

### Observation versus inference

- **Solid:** geometry; walker size, speeds, pushing, no carrying, no kill by touch; both buttons, what they do and who pressed them; the line 1074.7; the floor's retreat; no advertisement.
- **Checked by prediction:** W1 after the line (96 before, 225 after): 376 samples in 4 lives, median error −2.6 … +1.7 px, max 4.7. Moment of the press from the line alone: 40.525, 63.720, 73.732, 89.556 against the seen frames 40.518–40.551, 63.691–63.726, 73.716–73.750, 89.522–89.557: all four inside. Edges of slab 1 with 195 px/s from 344 and 1160: 105 samples in 2 lives, median ≤ 0.5, max 5.1 px (the drawing's steps). W2 after the press (centre = 800 − 96 × (t − press − 0.47)): 69 samples in 3 lives, median 1.5–3.2, max 4.6 px.
- **Inferred:** W2 would press BU (it walks there, BU is at its height, W1 does the same with BL); race 2; that 1074.7 and 478.6 are lines and not something else (for 478.6 one life only: it could also be a distance of ≈ 200 between them, lives 3 and 5 had never less than 240 in the open); the retry pauses.

### UNKNOWN

- Whether W2 really presses BU (never seen), and whether BU then does the same.
- W2's running line: exact kind (line or distance), one life only. Whether either line works in the other direction or while Nib is in the air (he walked over both).
- Whether Nib pushed left by a fast walker is dragged on at full speed when he is against a wall (squeezed), and whether that kills.
- What a walker does that falls on him, and what happens if he stands on a fast one.
- Whether he could get in the door with W2 pressed against the wall behind it (1166–1208): he let go at 1135 with W2 at 1146.
- The exact killing area of the teeth; the exact moment of death 2 (hole).
- Whether a short press gives a lower jump.

---

## S2 (tall room, three ledges with a button each, dashed steps, three gates in front of the door, one walker on the floor on his way to the button at the far left): cleared by the owner through the door (recording `l42_s2`, cut from `b12_l42_c01`)

Times are seconds of b12_l42_c01. Room on screen at about 103.6. **7 lives, 6 deaths, 1 clear**, in the door at **221.97** (door shuts 222.4–222.7, black from 224.5, advertisement from 225.1). Clearing life 204.53 → 221.97 = 17.4 s; first own movement 205.19.
Units: about 33 ms between samples; all numbers are **play px** (screen px of 1600 × 720 minus 160 in x), edges ± 1.5, Nib ± 3. Edges were read at 2.86 px per capture px and then set on the 24 / 48 grid they fit. "x" of Nib = middle of his black shape, "feet" = its lower edge standing. "x" of the walker = middle of its drawn body.
Recording holes > 0.15 s in play: 135.02, 150.51, 155.67, 166.18, 176.42, 197.16, 207.40, 212.58 (0.18–0.25 s each); after the clear 223.16–223.65. "Skip >>" on offer from life 5 (after the 4th death); not used.

**In one breath:** the walker is a slow clock. It walks left along the floor to a button beside the left wall; when it gets there the whole floor runs away from the left, a full-height wall sweeps in from the right through everything and throws Nib off into the hole. Nib climbs dashed steps at the right to a button on each ledge; each good button opens one of three gates before the door and gives him the steps to the next ledge, but also makes the walker faster (57 → 75 → 93 px/s) and heavier to push. So he has to come down in between and push the walker back to the right. The third ledge shows a third button exactly like the others: that one is the trap itself (floor gone, wall). While he jumps up to that ledge, the real third button silently comes out of the floor **down below, in the gateway he has already opened**. He has to notice it, go back down and press it: the walker stops for good, the last gate opens, and the way to the door is free.

### Geometry (play px)

| Element | x | y | Notes |
|---|---|---|---|
| Air of the room | 184–1096 | top of the picture – 528 | no ceiling in the picture; walls left of 184 and right of 1096 |
| Floor | 184–1096 | 528–576 | 48 thick, open air under it (seen to the lower edge of the picture) |
| **Ledge 1** (lowest) | 856–1096 | 336–384 | its left part 856–952 is thicker: down to **432**; the gates hang under it |
| **Ledge 2** | 856–1096 | 240–288 | |
| **Ledge 3** (top) | 856–1096 | 144–192 | |
| **Gate 1 / 2 / 3** | 856–880 / 892–916 / 928–952 | 432–528 | 24 wide, 12 apart, each fills the opening of 96 px |
| Steps 1–4, there from the start | 812–852 | tops **472, 432, 384, 336** | each is three dashes of 12 with gaps of 2–3, 6 thick, terrain colour; he passes them from below and stands on them |
| Steps 5–6, after button 1 | 812–852 | tops **284, 240** | |
| Steps 7–8, after button 2 | 812–852 | tops **186, 144** | |
| **Button 1 / 2** and the **false button** | middle 1072 (28 wide, 1058–1086) | on 336 / 240 / 144 | nub, 18 high, 28 wide at the foot, 17 at the top; pressed it sticks out 4–5 |
| **Hidden button** | middle 880 (866–894) | on the floor 528 | the same nub, under where gate 1 was |
| **Left button** | middle 208 (194–222) | on the floor 528 | the same nub, 10 px from the left wall |
| Door | 1000–1048 | 480–528 | real, never moves |
| Spawn Nib | 833 | feet 528 | between the walker and gate 1, under the steps |
| Spawn walker | drawn 714–754, middle 734 | 488–528 | |
| Sweeping wall at rest | 760–808 | whole height down to 528 | |

```
 184                                              760  808 812 852 856        1048 1096
  |                                                            ===  ########## [F]##|  144  ledge 3, F = FALSE button
  |                                                            ===                  |  186
  |                                                            ===  ########## [2]##|  240  ledge 2
  |                                                            ===                  |  284
  |                                                            ===  ########## [1]##|  336  ledge 1
  |                                                            ===  #########       |  384
  |                                                            ===  G1 G2 G3        |  432
  |                                                            ===  |  |  |         |  472
  |[L]                                  (walker) 734      Nib 833   |H |  |   [door]|  528
  ###################################################################################  576
   208                                                              880       1000-1048    H = hidden button (after gate 1 is open)
```

### The walker compared with stage 1

- Drawn body 40 × 40: box 40 wide and 34 high, two eyes, two short legs of 6 px. It **acts as if 48 wide** (24 to each side of its middle): stopped by gate 1 at 831–832 (856 − 24) and by gate 2 at 869 (892 − 24), presses the left button at 254 (232 + 24), and Nib pushing right stands 33 px from its middle (24 + his own half 9). It keeps its size through the stage.
- It stands still until Nib goes off (R42-2-1), then always walks **left**; never seen to turn; takes no notice of where Nib is. Speed here: 57 / 75 / 93 px/s, slower than the 105–115 of stage 1, and rising with every button.
- Touch never hurt Nib in 7 lives; he pushed it for up to 3 s, stood and ran on it, jumped from it.
- Without floor it falls slowly and evenly: **90 px/s** (four lives 89.1–90.1; 104 in life 3) and goes on walking left meanwhile if it was not at the left button (93–94 px/s).

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R42-2-1** | **The walker sets off** | Nib leaves his place to the left or upwards. Best fit: he leaves the cell 808–856 × 480–528 (start − 0.05 … + 0.07 s in 7 lives); against the moment of the first Left / Jump press it is + 0.07 … + 0.20 s | walks left at **57 px/s** (56.7–57.4, 7 lives) | 105.16, 116.43, 132.12, 152.25, 172.74, 192.03, 205.40. Pressing **Right** at the start (he moves 833 → 847 to the gate) does **not** set it off: lives 3, 5, 6, 7, waits of 0.4–0.9 s |
| **R42-2-2** | **Button 1** opens gate 1 | Nib on ledge 1, x ≈ **1039** going right (gate starts between 1033 and 1046, 7 lives), i.e. his right edge at 1048 = start of the last cell | nub down at once and for good. Gate 1 slides **up** into the ledge at **150 px/s** (148.8–151.1), 96 px = 0.64 s | 109.20, 121.63, 133.86, 154.72, 176.72, 196.25, 207.37 |
| **R42-2-3** | Button 1 gives steps 5–6 | time, **0.94 s** after the press (0.932–0.938 in 5 lives; the two longer ones, 1.09 and 1.15, lie on recording holes), wherever he is (x 921, 879, 904 …) | both steps there from one frame to the next | 110.17, 122.61, 134.82, 155.89, 177.68, 197.37, 208.33 |
| **R42-2-4** | **Every good button wakes the walker**: hop and more speed | buttons 1 and 2 | 0.1 s after the press a hop of **14 px**, down again at 0.35 s (13 of 13), walking on meanwhile. Speed **57 → 75** (74.8–75.4, 11 stretches) after button 1, **→ 93** (92.4–94.1, 6 stretches) after button 2 | all lives |
| **R42-2-5** | **It gets heavier** | Nib runs into it | before button 1: pushed right at **243** px/s, his full speed (3 lives: 242.7, 243.1, 243.1); pushed **left** 168–176 (2 lives, 0.25 s each). After button 1: pushed right at only **168** px/s, and Nib himself is held to 168 (4 lives: 167.5–168.1). After button 2: nobody pushed it. When he lets go it walks on at once | 118.45, 174.00, 193.20; 137.6, 158.6, 179.8, 211.1 |
| **R42-2-5a** | Gates stop it | – | cannot be pushed beyond 831 while gate 1 is shut, nor beyond **869** (body in the gateway of gate 1) while gate 2 is shut | 119.4, 174.7, 193.8; 140.6, 162.0, 182.0, 214.2 |
| **R42-2-6** | It is a step | Nib comes down on it | he stands with feet at 486–488 and can jump from it (169.2: feet to ≈ 430). An ordinary jump goes over it | ran over it 136.7, 157.6, 169.0–169.2, 179.1, 210.5 |
| **R42-2-7** | **Button 2** opens gate 2 | as R42-2-2, on ledge 2 (x 1036–1046) | the same: 150 px/s, 0.64 s. Steps 7–8 after **0.94 s** (0.935–0.969, 6 lives) | 126.15, 144.01, 165.73, 184.84, 199.08, 217.10 |
| **R42-2-8** | **The hidden button** comes out of the floor in the gateway | Nib jumps from step 7 (186) and his feet come above the top ledge: feet ≈ 126–131 (3 lives); at x 821, 841, 841 | rises 18 px at x 866–894 within 2–3 frames (0.07 s), 400 px below him, no other sign. Never came in the life in which he stayed below (life 4, up to 169.6, and life 6) | 146.56, 186.83, 218.94; in life 2 hidden by the wall, there when it had passed (128.35) |
| **R42-2-9** | **The button on ledge 3 is false** | x ≈ 1036–1044 going right on ledge 3 | the trap R42-2-11, in the same frame. Gate 3 stays shut | lives 3 and 5: 147.48, 187.63 (walker then at 337 and 397, nowhere near its button) |
| **R42-2-10** | **The left button** can be pressed by the walker **and by Nib** | walker: its middle at **254** (lives 1, 2, 6), 12 px before the drawn nub. Nib: comes down on it at x 216, pressed when his feet are at ≈ 470–486, still ≈ 25–40 px above the drawn nub (life 4). Both fit a live area = the whole cell 184–232 × 480–528 | the trap R42-2-11 in the same frame | 111.91, 127.57, 201.72; Nib 169.60 |
| **R42-2-11** | **The trap: the floor goes, the wall comes** | R42-2-9 or R42-2-10, both the same | **floor** vanishes from x 184 to the right at **600 px/s** (597.8–603.8), up to **760**: 0.96 s. At the same moment a **wall 48 wide**, from above the picture down to the floor, comes out of the right wall (left edge 1096) and goes left at **364 px/s** (358–368), over ledges, gates, door and steps, all of which stay; it stops with its left edge at **760** after 336 px = 0.92 s. Both end at the same line, so nothing is left to stand on | 6 of 6 |
| **R42-2-12** | The wall carries, it does not kill | touch | pushes him left in front of it, on a ledge, in the air or on the floor, also against Right; at 760 he goes over the edge and falls at 600 px/s. **Death = lower edge of the picture** (≈ 720) | 6 of 6: 113.67, 129.50, 149.42, 170.09, 189.59, 203.17 |
| **R42-2-13** | **The hidden button frees the way** | Nib on the floor going right, x between 839 and 847 (his right edge at 856) | gate 3 up at 150 px/s in 0.64 s; the **walker stops where it is for good** (280, 26 px = 0.28 s before its button), no hop, eyes stay open | 221.21, one life |
| **R42-2-14** | The last way is safe | – | nothing came between the hidden button and the door (0.76 s) | 221.21–221.97, one life |
| **R42-2-15** | Everything resets | death | Nib appears again 1.1–1.7 s after the burst (1.6, 1.6, 1.7, 1.45, 1.2, 1.3) | all |

Order of the buttons is forced by the steps: ledge 1 (336) is reached over steps 1–4, ledge 2 only over 5–6, ledge 3 only over 7–8. The first ledge is **not** reached from the walker's head: the steps begin 56 px above the floor, one ordinary jump each.

### The time budget (reckoned from the rules, checked against the lives)

- Way of the walker: 734 → 254 = 480 px. With nothing pressed 8.4 s, after button 1 6.4 s for the same way, after button 2 5.1 s.
- Floor → button 1 took at best 2.0–2.2 s after the walker set off; button 1 → button 2 without going down 2.82 s (life 6); button 2 → hidden button 4.1 s (life 7, in which he stood about 0.5 s on the top step and 0.3 s at the foot).
- Not pushed at all: walker at ≈ 610 at button 1, ≈ 400 at button 2, then only 1.6 s left. **Hopeless.** Pushed once before button 1 (at most to 831): ≈ 500 at button 2, 2.6 s left (life 6: caught at 201.72 still on the way down).
- Pushed after button 1 to the end of its way (869), then up to ledge 2: ≈ 640–660 at button 2, 4.1–4.4 s left: enough by a hair (life 7: 26 px left, lives 3 and 5 also had it: walker at 426 and 471 when the hidden button came out, but they went on to the false button).
- Pushing it once more after button 2 was tried only in life 4 (he pressed the left button himself).

### Nib's movement compared with the usual

| | measured | usual |
|---|---|---|
| walk | 241–245 px/s | 244 |
| jump | top of head 489 → 431 = 57–58, top at 0.24 s | 57 |
| fall | 600 px/s | 600 |
| pushing the walker | 243 before, 168 after button 1 | – |

Nothing odd in his own movement. From standing on the floor (528) to the first step (472): 56 px, so the jump only just reaches it.

### Attempts

| # | Appears | Trap | Dead | What set the trap off | How far |
|---|---|---|---|---|---|
| 1 | 103.62 | 111.91 | 113.67 | walker at the left button | button 1; on ledge 2, 40 px from button 2 |
| 2 | 115.29 | 127.57 | 129.50 | walker at the left button | pushed it before button 1; buttons 1, 2; on step 7 |
| 3 | 131.16 | 147.48 | 149.42 | **false button** | pushed after button 1 (366 → 869); hidden button came out at 146.56, not seen |
| 4 | 151.13 | 169.60 | 170.09 | **Nib himself on the left button** | buttons 1, 2, then down to push again: jumped over the walker at 306 and landed on the button |
| 5 | 171.54 | 187.63 | 189.59 | **false button** | pushed before and after button 1 |
| 6 | 190.81 | 201.72 | 203.17 | walker at the left button | pushed only before button 1; buttons 1, 2, went down without having been at the top, so no hidden button |
| **7** | 204.53 | – | – | **cleared 221.97** | below |

### Winning route (life 7)

| Time | Input | Nib | Walker | What happens |
|---|---|---|---|---|
| 205.19–206.60 | four jumps on the spot | 847, feet 528 → 336 | 734 → 666 | sets off at 205.40; up steps 1–4 |
| 206.60–207.60 | Right | 850 → 1081 | 666 → 606 | **button 1** 207.37: gate 1, hop |
| 207.60–210.77 | Left, off the ledge, down to the floor, Jump at 464 | 1081 → 310 | 606 → 366 | over the walker at 210.3–210.6 |
| 211.01–214.25 | Right | 304 → 836 | 349 → **869** | pushes it at 168 px/s up to gate 2 |
| 214.30–216.31 | six jumps on the spot | 839, feet 528 → 240 | 869 → 726 | |
| 216.31–217.24 | Right | 847 → 1073 | 726 → 651 | **button 2** 217.10: gate 2, hop |
| 217.37–218.34 | Left | 1084 → 850 | 640 → 551 | steps 7–8 at 218.08 |
| 218.34–218.91 | two jumps | 841, feet 240 → 144 | 551 → 497 | **hidden button out 218.94** |
| 218.94–219.68 | none | stands on step 8 | 494 → 426 | sees it |
| 219.68–220.68 | Left in taps, short Right | 839 → 764 → 804, feet 144 → 528 | 426 → 331 | falls down left of the steps |
| 220.68–221.12 | none | 816–824 | 331 → 291 | |
| 221.12–221.97 | Right | 824 → door | **280, stands** | **hidden button 221.21**, gate 3 up, through under it, door |

### Observation versus inference

- **Solid:** geometry; what each button does; the false button; the hidden button; floor and wall; walker speeds and hop; who set the trap off in each life; the clear through the door (frames 221.92 at the door's edge, 221.99 gone, 222.09–222.42 his shape behind the closing door, 222.59 door sinks, then black, then the advertisement at 225.1).
- **Checked by prediction:** walker's x from one starting point, the button times and the three speeds alone: 1988 samples in 11 stretches of all 7 lives, median error 0.8 px, max 3.8 px. Moment of the trap from the walker's place at the last button: 111.91 / 127.59 / 201.70 reckoned against 111.91 / 127.57 / 201.72 seen. Floor edge and wall set off together in all six cases (difference ≤ 0.015 s; straight lines fit within 5 px).
- **Inferred:** walker 48 wide for contacts; live area of buttons = the whole 48 cell; walker set off by Nib leaving his cell (rather than by the key); wall start exactly at 1096; dash widths (12 with gaps of 2–3) are at the limit of the picture.

### UNKNOWN

- Whether the walker can press the hidden button (it was in that place only before the button existed), or the buttons on ledges.
- How fast it can be pushed after button 2, and what the wall does to a walker in its way.
- Whether Nib standing still on the walker is carried along (he was always steering).
- Whether the hidden button depends on height alone (always at x 814–841) and exactly at which height between feet 131 and 126, and whether it comes without button 2 pressed.
- Whether the false button or the left button still work after the hidden button is pressed.
- Why a push to the left before button 1 gave 168–176 px/s but to the right 243.
- Whether Down or anything else lets him drop through the steps (he always walked off the side).
- What happens if gate 3 or the wall meets Nib from above or he stands under a rising nub.

---

## S3 (a row of walkers on a slab that slides away; the door is only reached from a walker's head): cleared by the owner through the door (`l42_s3a` + `l42_s3b`, cut from `b12_l42_c01` / `b12_l42_c02`)

Times are seconds of b12_l42_c02 (life 1 appears in c01 at 235.2; no key until 4.61 of c02). **6 lives, 5 deaths, 1 clear**, in the door at **60.80** (Nib gone from the room between 60.786 and 60.819; door shows him, shuts 61.36–61.55; picture runs on to 62.5; then an advertisement from 62.57). "Skip >>" on offer from life 5 (45.6), never used. Clearing life: first key 55.07 → 60.80 = 5.7 s.
Units: every frame (≈ 33 ms), screen px of 1600 × 720 (edges ± 1.5), play px = screen px − 160 (in brackets). Nib's "x" = centre of mass, 14 wide standing, 37 tall; his feet = head + 37. "Walker" = the block with a face; its x = left edge of the 42 px body. v = the walkers' speed at that moment.

**In one breath:** a line of walkers, all alike, 96 px apart, stands still below him. When he walks towards the edge of his ledge they all start to march left; when he gets past the middle they march twice as fast. They never kill: they are stepping stones and a treadmill. The first time he touches the floor they walk on, that floor starts to run away to the right 0.5 s later and everything it no longer carries falls. The door ledge is too high for a jump from the floor (needs 97, has 57) but not from a walker's head, and the line is finite (14 to 16 walkers): who comes too late, or lets the last one pass, stands under the door with nothing to climb on, and the floor goes.

### Geometry (screen px; play px in brackets)

| Element | x | y | Notes |
|---|---|---|---|
| Left wall | 160–248 (0–88) | 0–240 and 337–720 | between 240 and 289 a tunnel, open to the outside; the slab fills 289–337 |
| **Start ledge** | 160–392 (0–232) | 192–240 | |
| Spawn | 273 (113) | feet 191 | |
| **Door ledge** | **1208**–1440 (1048–1280) | 192–240 | 48 px of air between its underside and the slab |
| Right wall | 1352–1440 (1192–1280) | 0–192 and 337–720 | tunnel 240–289 as on the left |
| **Door** (frame) | 1208–1257 (1048–1097) | 143–191 | flush with the **left end** of the door ledge; real, never moves |
| **Slab** | whole width at rest | **289–337** (288–336) | its left end moves right, to **1303 (1143)**, see R42-3-5; 1303–1440 always stays |
| **Walker** | body 42 wide | top 246, soles 289 | 42 × 36 body and two legs 6 wide, 7 high; in all **42 × 43**. Two sky-coloured eyes 6 wide, 14 px under the top, shifted to the left. Terrain colour. Same size all the time |
| Walkers at rest | left edges **249 + 96·n** (89, 185, 281 … 1337), n = 0 … 13; one more at 153 (−7) | | 15 in place, the last just outside the picture |
| Pit | 392–1208 between the ledges; below 337 between the walls | | the only thing that kills: falling out at 720 |

```
 160 248      392                                              1208  1257   1352 1440
  |###|                                                        [door]        |####|
  |###| N                                                      [door]        |####|
192 =============                                               ======================
240 -------------                                               ----------------------   tunnel, 48 high
     [w]   [w]   [w]   [w]   [w]   [w]   [w]   [w]   [w]   [w]   [w]   [w]   [w]   [w] (w)   <- all walk left
289 ==================================================================================   slab: left end runs right -> stops 1303
337 |###|                                                                    |####|
  |###|                          pit                                         |####|
             ^ 337: they start            ^ 767: they double their speed
```

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R42-3-1** | **The row starts** | Nib's x ≈ **337** (177) going right, still on the start ledge, 55 px before its end (333–341 brackets the first moved frame; also in the air) | all together from standstill to **66 px/s** to the left (65.8–66.7), without run-up. Not a first-key or time trigger: 0.17–0.53 s after the first Right, and lives 1 and 5 paused before the line | 6 of 6: 4.86, 10.28, 19.63, 36.93, 46.26, 55.43 |
| **R42-3-2** | **The row doubles its speed** | Nib's x ≈ **767** (607) (764–769) going right, on a head or in the air | at once **126 px/s** (125.4–125.7), for the rest of the life | 5 of 5 lives that got there: 12.08, 21.64, 38.73, 48.19, 57.24. Life 1 (never beyond 482) stays at 66 for 3.5 s |
| **R42-3-3** | Where new ones come from | – | nobody turns or stops by himself; they leave through the left tunnel. From the right more follow on the same 96 px grid (n = 14, 15). **How many depends on the life:** last one n = 13 in lives 1, 3, 5; n = 14 in lives 2, 4; n = 15 in life 6. All six fit: a walker whose place in the grid was still right of ≈ **1454–1479** (≈ 1306 play, just outside the picture) at the moment he **first touched the slab** never comes | last walkers seen through to the end of the row in all lives |
| **R42-3-4** | **The slab waits for his feet** | his **first touch** of the slab, anywhere (at x 461, 910, 496, 792, 499, 1101), however short. Walkers' heads do not count: life 6 crossed 700 px without setting it off | see 3-5; once, cannot be stopped | 6 of 6: touch 6.12, 12.77, 20.33, 38.88, 46.97, 58.66 |
| **R42-3-5** | **The slab runs away to the right** | 0.49 s after 3-4 | its left end enters the picture at x 160 **0.49 s** after the touch (0.48–0.50) and runs right at **300 px/s** (299.5–300.1) without a stop to **1303**, 3.8 s later (4.3 s after the touch), and stays there. It does **not** carry anybody: Nib standing on it does not move by a pixel, the walkers keep their speed | all 6; reached 1303 in lives 2–5 |
| **R42-3-6** | Falling | slab end passes the **right edge** of the body (walkers: median −1 px, 50 of 52 falls within ± 9, one at −11; the one real exception, life 1 n = 3, went 0.06–0.1 s late while Nib was pressing against it; Nib + 3 and + 7) | walker: falls at ≈ 1870 px/s² (1790–1930), no limit seen up to 1250 px/s, keeps walking left at v in the air, sinks through nothing, does not come back. Nib: usual fall, 600 px/s | all lives |
| **R42-3-7** | **He can stand on a head** (feet at 246, 43 above the slab) | landing on it, a few px of overlap are enough | he is **carried** along at v (life 1: 404 → 401 at 66; life 5: 1127 → 1084 in 0.33 s = 126). Walking right on it he makes 244 − v. The jump from it is the ordinary one (57), the walker does not mind | 25 landings |
| **R42-3-8** | **He can push one walker, not two** | runs into its left side, on the slab or while falling beside it | the walker goes right at **244 − v**: 168–187 px/s in the slow phase, 118 in the fast one. As soon as it touches the next one **it is over**: the next one never gives way, both walk left at v and take him along backwards although Right is held (life 1: 482 → 401; life 4: 1035 → 964; life 6: 1215 → 1170) and also without a key (life 6: 1170 → 1136) | pushed in every life, 14 or more times; clearly carried back in lives 1, 4 (twice), 5, 6 |
| **R42-3-9** | **Pairs** | consequence of 3-8 | while he presses, the two bodies touch (42–44 apart); when he is gone they draw apart to 48–51 (6–9 px of air) and walk on so for ever. The gap behind the pushed one becomes 143 instead of 96. **Nothing else changes the spacing**: each pair seen is one walker he had pushed | lives 2–6, every pair traced back |
| **R42-3-10** | The **last** walker can be pushed to the end | none behind it | life 3: from 1169 to 1395 (right edge 1438) under the door ledge in 1.7 s. There he let go and stood 7.4 s (25.2–32.6) with the walker **standing still** against him; when he walked off to the left it followed at once at 126 px/s | once |
| **R42-3-11** | Nothing but the pit kills | – | walkers do not kill by side, by head, or while falling with him; no squeeze against a wall occurred | all 5 deaths at the lower edge |
| **R42-3-12** | **The way into the door** | from a head only | needed: feet from 246 to about the ledge top 191 (55 of his 57 px). From the slab 97 px: impossible. In life 6 he took off at x 1187 and was in the door 0.13–0.16 s later, still **rising**, feet ≈ 194, x ≈ 1202–1207: he touched the door's left side and never stood on the ledge | 60.65–60.80 |
| **R42-3-13** | Everything resets | death | full row, slab whole, Nib on the ledge | all |

The three things he sets off (start, double speed, slab) are independent: the slab went before the row doubled in lives 3 and 5, after it in 2, 4 and 6.

**Reckoned from the laws.**
- A full jump from head to head takes ≈ 0.44 s = 107 px; the row comes 29 px (slow) or 55 px (fast) towards him meanwhile, so along the row he gains 136 or 162 px = 1.4 or 1.7 places. Life 6 went on like that five times running without the slab, once landing on the very front edge of a head.
- After the slab is set off he has (x − 160) / 300 + 0.49 s at a place x: 4.0 s at the door ledge.
- Why an early touch is punished: at a run without a stop he needs 1.72 s from the line 767 to the take-off place 1187. The last walker of a row of 14 (n = 13) is then at 1161–1203, just still there; any delay and it is gone. With n = 14 he has 0.76 s to spare, with n = 15 1.5 s (life 6, delayed twice, caught n = 15).

### Nib's movement compared with the usual

| | measured | usual |
|---|---|---|
| walk, jump | 244 px/s (also in the air); head 154 → 97, 209 → 151, 249 → 189 = 57–60 | the same |
| on a head | carried at v, see 3-7; on a **falling** walker he stays on its head down to the bottom, faster than his own limit (life 5: 700–1200 px/s) | – |
| under the door ledge | 48 px of room, 11 above his head: only a tiny hop (life 3, 30.51) | – |

### Attempts

| # | Appears | Off the start ledge | First touch of the slab | Death (gone at) | How |
|---|---|---|---|---|---|
| 1 | c01 235.2 | 5.4 | 6.12, x 461 | 8.36 | stands on a head, walks off, pushes n = 3 against the next, is carried back 482 → 401 with Right held; the slab end overtakes him at 7.45 |
| 2 | 9.66 | 10.5 | 12.77, x 910 | 17.81 | over heads to the last walker (n = 14), lands on it at 14.64 but does not jump, runs against the end of the door ledge (x 1198), slides off behind it; nothing left to climb; stands at 1247 under the ledge until the slab goes (16.92) |
| 3 | 19.12 | 19.9 | 20.33, x 496 | 33.80 | touches the slab early; falls behind the last walker (n = 13) at 23.3, pushes it to the right end, stands safe on the rest of the slab (1303–1440) for 7.4 s with no way up, then walks off by himself |
| 4 | 35.14 | 37.1 | 38.88, x 792 | 43.99 | pushed back twice by pairs; crosses the last two (42.02) and comes down behind them; as life 2, at 1273 |
| 5 | 45.67 | 46.5 | 46.97, x 499 | 51.36 | reaches the head of the last walker (n = 13) at 1131, lets go, is carried away to the left and goes down with it |
| **6** | 54.94 | 55.55 | **58.66, x 1100** | – | **cleared 60.80** |

### Winning route (life 6)

| Time | Input | Nib's x | What happens |
|---|---|---|---|
| 55.07–55.54 | Right | 250 → 364 | row starts at 55.43 |
| 55.54–56.08 | Right + Jump at the edge | 364 → 496 | lands on a head (n = 3) |
| 56.08–58.55 | Right held, Jump again on every landing (56.25, 56.72, 57.18, 57.65, 58.12) | 496 → 1078 | from head to head, no touch of the slab; **row doubles 57.24** |
| 58.66 | misses a head | 1101 | **first touch**; pushes n = 12 against n = 13, is carried back |
| 58.89–59.25 | Right + Jump | 1107 → 1161 | over the pair onto the right one's head; slab end comes into the picture 59.16 |
| 59.38–59.68 | Right (Jump too late, already beside it) | 1187 → 1215 | on the slab again, pushes n = 14 against **n = 15, the last one** |
| 59.68–60.25 | Right, then nothing from 59.99 | 1215 → 1136 | the pair takes him back, out from under the ledge |
| 60.25–60.65 | Right + Jump (60.27) | 1136 → 1187 | up beside the pair, it passes under him, he comes down on the last one's head at its right edge |
| 60.65–60.80 | Right + Jump | 1187 → 1205 | **from the head up into the door**; slab end then at 655 |

### Observation versus inference

- **Solid:** geometry; both speeds; all four trigger places; the slab's start, speed and end; he is not carried by the slab but by the walkers; pairs come only from pushing; a chain of two cannot be pushed; how he got into the door.
- **Checked by prediction:** walkers' places from nothing but the moments Nib passes 337 and 767 (152.5 + 96·k − 66 t − 126 t′): 12 194 readings in 6 lives, 94 % within 8 px (the rest are the pushed ones), of these median error 0.5–1.1 px. Slab end from the moment of the first touch (0.49 s, 300 px/s, stop at 1303): 986 frames, median 0.1–0.9 px in lives 1–5, 3.3 in life 6 (touch time 0.02 s off), max 5.6. Speed of pushing = 244 − v: 178 / 118 predicted, 168–187 / 118 measured.
- **Inferred:** the cause of the changing number of walkers (R42-3-3: the rule fits all six lives, the mechanism, e.g. a source outside the picture that stops with the first touch, is a guess). The delay of the slab: a real pause of 0.49 s, or an end that starts 147 px outside the picture and leaves at once, cannot be told apart.
- Different from the walker of stage 1 as described in the brief: here 66, then 126 px/s, and 244 − v when pushed instead of Nib's own speed.

### UNKNOWN

- Whether a **single** walker pushes back a Nib who stands still on open floor: the only case (life 3) is at the right edge of the picture, where it stood still.
- Whether the slab slides or is shortened (no mark on it, right end never seen); for the player it is the same.
- Whether the lines 337 and 767 work from right to left, and which part of Nib counts (centre given).
- What happens if he is squeezed between a walker and a wall, or by the door ledge while on a head.
- How far the row goes on if he never touches the slab (16 seen, no end of the supply observed in that case).
- Whether the door can be entered standing on the ledge, or from further left than x 1187.

---

## S4 (a tower: one walker on the floor that grows with every nub and is the lift between the ledges; at the last nub Nib himself starts to grow): cleared by the owner through the door (recording `b12_l42_c02` 179.8 s to `b12_l42_c04` 41.1 s)

Times: `c02`/`c03`/`c04` + seconds inside that chunk (c03 starts 241.77 s after c02, c04 241.67 s after c03). **17 lives, 16 deaths, 1 clear**, in the door at **c04 41.08**. Clearing life c04 5.3 -> 41.08 = 35.8 s; whole stage about 345 s.
The clear is real: the last frame with Nib is c04 41.066 (right in front of the door), at 41.100 he is gone without a burst and the door shows him inside while it shuts, 41.97 the door has sunk away, about 43.0 the advertisement. "Skip >>" was on offer nearly all the time and was not used.
Units: about 33 ms between source samples, one capture px = 2.86 screen px, edges +- 1.5. **All x below are play px** (screen px - 160), y as on the screen. "feet" = lower edge of Nib; in the walking and jumping pictures his legs are drawn up, there the true feet are 6-9 lower.
Recording holes: c02 240.0 -> c03 0.09 (1.85 s, life 6 goes on over it); c03 239.97 -> c04 0.08 (1.78 s, life 15 dies in it); c03 207.12 -> 207.45.

**In one breath:** he jumps down to a small walker, uses it as a step to the first ledge on the right and treads on the nub there: the walker swells to more than twice its size, a dashed step slides out under the next ledge on the other side, and one second later the whole floor is teeth. From now on the walker, which goes to and fro between the walls, is the only ground: he rides on its head to the other side, jumps to the dashed step, from there to the ledge, treads on the next nub, the walker grows again by just one storey, and so on, six nubs, right and left in turn. The sixth nub plays by other rules: the ceiling goes up and shows teeth, and **Nib starts to grow without stopping**. He has 3.8 s to cross the whole tower and reach the door, then his own head is in the teeth.

### Geometry (play px)

| Element | x | y | Notes |
|---|---|---|---|
| Shaft | 424-856 (432 wide) | 49-577 | open sky; floor slab 577-625, open sky below it (never used) |
| Ceiling | 280-1240 | bottom edge 49, after the 6th nub about 1 | see R42-4-9 |
| Left pockets | 280-424 (144 deep) | floors 193, 289, 385, 529 | slabs 193-241, 289-337, 385-433 (48 thick), pockets 48 high (the lowest 96); 529 and below is solid |
| Right pockets | 856-1000 (144 deep) | floors 241, 337, 481 | slabs 145-193, 241-289, 337-385; pockets 48 high (the lowest 96); 481 and below is solid |
| Door corridor | 856-1240 | floor 145 | goes right to the wall at 1240 |
| Door | 1192-1240 | 97-145 | against the right wall |
| Spawn | centre 356 | feet 529 | lowest left pocket |
| **Nubs, left** | 336-368 (centre 352, middle of the pocket) | on floors 385, 289, 193 | knob 24 wide on a 32 wide foot, 16 high; pressed 6 high |
| **Nubs, right** | 912-944 (centre 928) | on floors 481, 337, 241 | the same |
| **Dashed steps, left** | 424-472 | tops 427, 331, 235 | three pieces about 12 wide with 4 gaps, 6 thick, the lower edge level with the lower edge of the slab they come out of |
| **Dashed steps, right** | 808-856 | tops 379, 283, 187 | the same |
| Floor teeth | 424-856, the whole shaft floor | 561-577 | 16 wide, 16 high |
| Ceiling teeth | 280-1240, the whole ceiling | about 1-16 | 16 wide |
| Walker at the start | 523-566 | feet 577 | |

```
 49 ==ceiling (goes up to 1, with teeth, at nub 6)=================================
        280     424                          808 856         1000      1192 1240
145      |                                       |=======================[door]   corridor floor 145
187      |                                  - - -|  step F
193      |==[6]==|                               |
235      |       |- - - step E                   |
241                                              |==[5]==|
283                                         - - -|  step D
289      |==[4]==|
331              |- - - step C
337                                              |==[3]==|
379                                         - - -|  step B
385      |==[2]==|
427              |- - - step A
481                                              |==[1]==|
529      |Nib    |
577      ========|    [W ->]                     |====      floor, teeth 1.0 s after nub 1
```

**The walker, by the number of nubs pressed** (width = mean over all frames of the size, true value about 1.4 less; top +- 1.4)

| Size | Width measured (rebuild with) | Top y | Height | Room left in the shaft | From wall to wall |
|---|---|---|---|---|---|
| W1 | 42-43 (40) | 534 walking, 531 before it starts | 43 | 392 | - |
| W2 | 107.4 (106) | 474 | 103 | 326 | 4.5 s |
| W3 | 146.6 (146) | 434 | 143 | 286 | 4.0 s |
| W4 | 188.6 (187) | 394 | 183 | 245 | 3.4 s |
| W5 | 241.2 (240) | 343 | 234 | 192 | 2.7 s |
| W6 | 293.7 (292) | 291 | 286 | 140 | 1.97 s |
| W7 | 345.9 (344) | 243 | 334 | 88 | 1.25 s |

It is the same picture at every size, only scaled (roughly 1 : 2.7 : 3.7 : 4.7 : 6 : 7.3 : 8.6): block, two flat eyes, short legs. At W7 the eyes are 50 x 26, at y 366-391, the body ends at y 540, the legs below it are set in by 23 on either side. The eyes lie off centre toward the side it is going to and jump over when it turns: this is the only sign of its direction.

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R42-4-1** | **The walker waits for him** | his first key | stands at 523-566 until the first key is held (0.1 to 1.4 s after he has appeared), then walks off to the **right**, always | all lives in which the start was recorded; e.g. c02 180.64/180.70, c02 218.40/218.46, c03 203.31/203.41 |
| **R42-4-2** | **It goes to and fro** (not only left as in stage 1) | the shaft walls 424 and 856 | **72 px/s at every size**, on the floor only; turns at once when its side touches a wall (about 0.03-0.04 s lost per turn). It never leaves the shaft (no edges), takes no notice of Nib, the nubs, the steps or the teeth | all lives, W1-W7 |
| **R42-4-3** | **He rides on it** | standing on its head | is carried along at 72 px/s with no key held; walking on it adds up (about 320 px/s with it); he can jump off it as usual. Its top is ground, its sides are walls, touching it never killed | c04 9.3-12.3, 28.9-29.3, all lives |
| **R42-4-4** | **He pushes it**, whatever its size | running or falling against its side with the key held | it goes at his speed, 230-250 px/s, when it was going that way anyway; about 172 (= 244 - 72) in the one case against its walk. Works in the air too, also with W3 and W6 | W1: c04 1.50-1.74, most lives; W3 c03 63.71-63.91; W6 c03 17.18-17.45 (against), 43.96-44.10 |
| **R42-4-5** | **A nub makes the walker grow** | Nib reaches the nub: left nubs when his left edge comes to 369-374, right nubs when his right edge comes to 909-911 (= he touches the 32 wide foot). **Only Nib** ever pressed one; the walker cannot get to them. Once, stays down till the death | one size bigger per nub, evenly in **0.5 s** from the moment of the press (0.03-0.07 -> 0.50-0.54), feet on the floor, about its middle; near a wall it stops at the wall and grows to the other side. It goes on walking meanwhile. Only 6 nubs, so 7 sizes | 25 presses with both ends seen at full frame rate, 61 presses in all |
| **R42-4-6** | **The step for the next ledge** | the same press | a dashed step slides out of the slab of the **next** ledge (opposite side), 48 px in 0.3 s, evenly, from the moment of the press; the step used for this ledge slides back in at the same time in the same way. It then stays out until the next press (12 s seen). He passes through it from below and stands on it | nub 1 -> A (left 427), 2 -> B (right 379), 3 -> C (left 331), 4 -> D (right 283), 5 -> E (left 235), 6 -> F (right 187); the same in every life |
| **R42-4-7** | **The floor becomes teeth** | nub 1 | **1.00-1.04 s** after the press, at once (between two samples), over the whole width 424-856, for the rest of the life. No sign before. The walker walks through them unharmed | 5 presses with full frames, 1.00, 1.00, 1.00, 1.04, 1.03; no contradiction in the others |
| **R42-4-8** | **Nib grows** | nub 6 | without stopping, evenly from the moment of the press: height **39 + 22.0 px per s** (40 -> 123 in 3.8 s), width in proportion (14 -> 43); he grows up from his feet. Walk, jump and fall do **not** change (see below) | 5 lives, 113 samples, greatest error 2.8 px |
| **R42-4-9** | **The ceiling goes up and has teeth** | nub 6 | starts 0.97 s after the press, 48 px up in 0.27 s (bottom edge 49 -> 1), and uncovers a row of teeth over the whole ceiling 280-1240, tips at y about 15 | 5 lives, all within one sample |
| **R42-4-10** | **His own head kills him** | head at y **20-23** or higher | on the corridor floor (145) this comes **3.82-3.85 s after nub 6**, standing or walking. In a jump earlier: 3.6 s when he jumped from step F | lives 12, 13, 14 on the corridor floor, 11 in the jump |
| **R42-4-11** | The door | his front edge at the door's left edge (1192): last seen centre 1170, 43 wide, 123 high | he is taken in although he is far taller than the door (48) | c04 41.07 |

Nothing else moves; no arrow, no second walker, no camera move.

### What the sizes are made for

| From | Up to the step | From the step to the ledge | Down from the ledge to the next size |
|---|---|---|---|
| W1 534 | - | 481: 53 | 481 -> W2 474: level, 7 up |
| W2 474 | A 427: 47 | 385: 42 | 385 -> W3 434: 49 |
| W3 434 | B 379: 55 | 337: 42 | 337 -> W4 394: 57 |
| W4 394 | C 331: **63** | 289: 42 | 289 -> W5 343: 54 |
| W5 343 | D 283: 60 | 241: 42 | 241 -> W6 291: 50 |
| W6 291 | E 235: 56 | 193: 42 | 193 -> W7 243: 50 |
| W7 243 | F 187: 56 | 145: 42 | |

A jump is 57-60, so the floor (577) can never reach ledge 481 without W1, and no size can reach its ledge without the step. **C needs 60-65**: it was reached in all 7 crossings checked frame by frame, he is about 6 px short at the top and is put onto it (the steps are forgiving). In a rebuild without that forgiveness, make W4 about 6 px higher (top 388).

### Nib's movement

| | here | usual |
|---|---|---|
| walk | 244 px/s, **the same when he is three times as big** (c04 40.37-41.03: 163 px in 0.67 s) | 244 |
| jump | 57-60 up; big (h 89) 58 after his growth is taken off | 57 |
| fall | 600 px/s, big too (c02 214.1-214.5) | 600 |

### Sequence (T = moment of the press)

1. Appears at 356, feet 529. First key: W1 walks right. He jumps down, follows it, jumps onto it or over it near the right wall and up to ledge 481 (needs W1 as a step or a jump from its head).
2. Nub 1: T+0.5 W2, T+0.3 step A left, T+1.0 teeth in the floor. He has to be on W2 or on a ledge.
3. Ride left on W2, A, ledge 385, nub 2: W3, step B right, A in.
4. Jump down to W3, ride right, B, ledge 337, nub 3: W4, step C left.
5. Ride left, C, ledge 289, nub 4: W5, step D right.
6. Ride right, D, ledge 241, nub 5: W6, step E left.
7. Ride left, E, ledge 193. Nub 6 may be left alone: he can stand beside it as long as he likes (c04 30.3-37.2) and wait for the walker.
8. Nub 6: T+0.3 step F right, T+0.5 W7, T+0.97 ceiling up, teeth; he grows. Down to W7, right over its head, F, corridor 145, door. In by T+3.8.

### All lives

| # | Appears | Death | Killed by | How far |
|---|---|---|---|---|
| 1 | c02 179.83 | 189.3 | floor teeth | nub 2; jumps off ledge 385 to the right, W3 is walking away, falls beside its left side |
| 2 | c02 191.19 | 214.56 | floor teeth | **nub 6**; jumps from W7 at T+2.2, misses F, falls between W7 and the right wall |
| 3 | c02 217.19 | 222.1 | floor teeth | nub 1; leaves ledge 481 to the left, W2 is about 10 px too far left |
| 4 | c02 223.41 | 227.9 | floor teeth | nub 1; walks off the left side of W2 |
| 5 | c02 228.96 | 233.2 | floor teeth | nub 1; the same |
| 6 | c02 234.44 | c03 17.45 | floor teeth | nub 5; back down in the spawn pocket, jumps from there against the side of W6, falls |
| 7 | c03 18.50 | 44.80 | floor teeth | nub 5; jumps left off ledge 241 against the right side of W6, falls beside it (see "odd" below) |
| 8 | c03 46.07 | 63.9 | floor teeth | nub 2; as life 1 |
| 9 | c03 64.98 | 69.3 | floor teeth | nub 1; as life 4 |
| 10 | c03 70.59 | 103.56 | floor teeth | nub 5; as life 7 |
| 11 | c03 106.23 | 135.6 | **ceiling teeth** | nub 6; stood 0.9 s on the ledge after the press, T+3.6 in the jump from F, head at 23, x 834 |
| 12 | c03 136.79 | 162.31 | **ceiling teeth** | nub 6; T+3.84 on the corridor floor, x 1004 (188 short); stood 0.27 s on W7 and waited for it |
| 13 | c03 166.57 | 195.1 | **ceiling teeth** | nub 6; T+3.83, x about 1145 (47 short) |
| 14 | c03 201.91 | 234.80 | **ceiling teeth** | nub 6; T+3.84, x about 1108 (84 short); left the ledge 0.2 s late |
| 15 | c03 236.06 | c03 240.0-240.7 | not recorded | nub 1; last seen c03 239.97 in the air above W2, teeth out; new life at c04 0.08 |
| 16 | c04 0.08 | 4.17 | floor teeth | nub 1; walks off the left side of W2 |
| **17** | c04 5.26 | - | **clear 41.08** | |

A new life appears 1.1-1.8 s after the death, always at the beginning: W1, no teeth, all nubs up. From nub 1 on a fall between walker and wall is the usual end; before nub 1 nothing was seen to kill.

### Winning route (life 17, c04)

| Time | Input | What happens |
|---|---|---|
| 5.7-8.0 | Right, Jump 7.2, 7.6 | follows W1, onto its head (7.45), from there up to ledge 481, **nub 1 at 8.00** |
| 8.4-9.3 | Left + Jump | onto W2 (9.17), teeth 9.04 |
| 9.3-12.3 | short taps left | stands at the left side of W2 and rides |
| 12.3-12.95 | Jump, Jump, Left | step A 12.55, ledge 385, **nub 2 at 12.95** |
| 13.28-13.85 | Right | runs off the ledge onto W3 |
| 13.9-16.84 | rides; Right + Jump twice | step B, ledge 337, **nub 3 at 16.84** |
| 17.3-20.45 | Left, rides; Jump twice | W4, step C, ledge 289, **nub 4 at 20.45** |
| 20.9-23.31 | Right, rides; Jump twice | W5, step D, ledge 241, **nub 5 at 23.31** |
| 23.7-30.3 | Left, rides W6 to and fro one and a half times; Jump 29.3, 29.95 | step E, ledge 193 at 401, **stops in front of the nub** |
| 30.3-37.2 | none | lets W6 go by twice |
| 37.28 | Left | **nub 6** while W6 is at 446-740, going left, close to the left wall |
| 37.5-38.1 | Right | back over the ledge, down onto W7 (426-771, just turning right) at T+0.8 |
| 38.1-38.7 | Right | over W7, which goes right with him (320 px/s) |
| 38.75-39.3 | Right + Jump | from x 700, onto step F at T+2.0 (x 828) |
| 39.6-39.95 | Right + Jump | onto the corridor floor at T+2.65 (x 890) |
| 39.95-41.07 | Right, no jump | 280 px straight on, in the door at **T+3.80**, 123 high: 0.03-0.05 s before the end |

**What the last run asks of him:** 811 px of way at 244 px/s = 3.3 s out of 3.83, and three moves he cannot hurry (down, up, up). He won because he turned back at once after the press (F reached at T+2.0; life 13 2.2, life 14 2.4, life 11 above 3, life 12 2.7) and because W7 went right while he was on it. W6 at the press (left side, direction): life 17 446 going left; life 14 485 going left; life 13 about 431, life 2 442, life 12 474, all three going right already. No waiting on the walker, no turning back, no jump on the last floor. Reckoned: a jump on the corridor floor is deadly from T+1.3 s on, one from step F from about T+3.1 s on.

### Observation versus inference

- **Solid:** geometry, seven sizes, 72 px/s, turning at the walls, one press = one size + one step in + one step out, order of the steps, teeth 1.0 s after nub 1, growth of Nib, ceiling, four deaths by the ceiling, the clear.
- **Checked by prediction:** walker position from one start point only, 72 px/s, 0.033 s per turn, over 5-13 s and up to 6 turns, 6 stretches with W2, W5, W6: median error 0.7-3.1 px, max 2-7 px. End of the last run from h = 39 + 22.0 t and the head line taken from life 12: foretells death at 3.82-3.85 s for lives 13 and 14: right within one sample; and that the winner was inside just before. Nib's height: max error 2.8 px in 5 lives. Steps: straight line 48 px in 0.3 s, 7 presses, error up to 3 px.
- **Inferred:** the ceiling teeth sit behind the ceiling from the start and are uncovered when it goes up; exact true widths (40, 106, 146, 187, 240, 292, 344); "forgiving" steps (from the 63 px rise); growth is by time, not by movement (he grew the same standing still for 0.9 s in life 11).
- **Odd, seen once:** life 7, c03 44.23-44.78: he pushed W6 about 11 px **into** the left wall with Left held, let go, and landed between its right side (709) and the teeth at centre 716: W6 stood still (stuck in the wall) and **he stood in the teeth for 0.55 s unharmed**, and burst the moment he pressed Right. In life 10 he landed in nearly the same place (centre 719) and died at once. Possibly a narrow gap between the killing boxes of two groups of three teeth. Do not rebuild.

### UNKNOWN

- What happens to Nib if he stands **on** the walker, or between it and a wall, while it grows: never happened (he is on the ledge at every press).
- Whether the walker can squeeze him against a wall when he is on the floor before nub 1 (W1), or later: never seen; the one jam (life 7) stopped the walker and did not kill.
- Whether the first key must be a direction (it was always Right).
- How far Nib would grow if nothing stopped him (123 high was the most seen), and whether he fits back into a 48 high pocket when big.
- How life 15 died (recording hole).
- The exact killing area of the teeth, apart from the head line 20-23.
- Whether the walker can press a nub: it can never reach one here.
- Whether nubs could be pressed out of order (they cannot be reached out of order).

---

## S5 (three floors in a zigzag, one walker on each, a fourth one out of the wall, a plank): cleared by the owner through the door (runs `l42_s5a` = b12_l42_c04 from 56 s, `l42_s5b` = b12_l42_c05 to 157.5 s)

Times are seconds of c04 (written a63.5) or c05 (written b130.6); c05 starts 241.33 s after c04. Room on screen at a59.3, first input a63.46. **37 lives, 36 deaths, 1 clear**, in the door at **b152.2** (Nib grey in the door b152.22, teeth close and the door sinks into the floor b152.75–152.95, empty room to b153.9, advertisement from about b155). Clearing life b118.21 → b152.2 = 34 s. "Skip >>" on offer from about a80; never used.
Units: screen px of the 1600 × 720 capture (edges ± 1.5, Nib ± 3), **play px = screen px − 160 (x only)**, y the same in both. c04 every 2nd frame (66 ms) with 20 windows re-read from the source at 33 ms; c05 every frame. "x" of Nib = centre of his black shape; walker "left / right" = edges of its body.
Four walkers: **W1** upper floor, **W2** middle floor, **W3** lowest floor beside the door, **W4** comes later out of the right wall of the lowest floor.

**In one breath:** he starts at the right end of a corridor so low that he can only hop. As soon as he walks left, W1 walks towards him, and in this stage the walkers KILL. The corridor has no way round it: but if he hops under the left part of the ceiling, his head knocks that part (720 px long) out upwards, and now he can jump over W1. One floor lower W2 comes at him and copies every jump of his, so both are always at the same height and every jump over it ends in its face, until W2 has come far enough to the left (its left edge at about 400–450, R42-5-6); from then on it no longer jumps and he can go over it with a running jump. On the lowest floor W3 leaves the door and walks slowly towards him, W4 comes out of the wall behind him, and a plank comes down from the slab above and stops just over his head, so that he can again only hop: caught between two walkers under a low lid. W4 turned round just before it reached him and ran away to the right; he ran after it, got out at the right end of the plank, jumped on top of the plank and walked over W3 to the door.

### Geometry (screen px; play x in brackets; y the same)

| Element | x | y | Notes |
|---|---|---|---|
| Strip above the room | 200–1352 (40–1192) | 0–49 | open background, seen from the start; the HUD lies over it |
| Ceiling, **movable part** | **200–920 (40–760)** | 49–97 | nothing shows the joint at 920. R42-5-3 |
| Ceiling, fixed part | 920–1352 (760–1192) | 49–97 | |
| Upper corridor | 200–1352 (40–1192) | 97–145 | **48 high** |
| Upper floor | 296–1400 (136–1240) and on into the wall | 145–193 | shaft down at the left: x 200–296 (40–136), 96 wide |
| Middle room | 200–1400 (40–1240) | 193–337 | 144 high |
| Middle floor | 200–1304 (40–1144) and on into the left wall | 337–385 | shaft down at the right: x 1304–1400 (1144–1240), 96 wide |
| Lowest room | 200–1400 (40–1240) | 385–529 | floor 529 to the bottom |
| Spawn | 1327 (1167) | feet 145 | in the corridor, 25 px from the wall |
| Door | frame 249–297 (89–137), centre 273 (113) | 480–529 | 48 wide; real, never moves |
| **W1** at rest | 297–338 (137–178) | 100–145 | on the left end of the upper floor |
| **W2** at rest | 1256–1298 (1096–1138) | 292–337 | on the right end of the middle floor |
| **W3** at rest | 344–386 (184–226) | 485–529 | 47 px to the right of the door |
| **W4** | comes out at 1400 (1240) | 485–529 | not seen before |
| **Plank** | 343–1303 (183–1143), 960 long | 12 thick, rests at 463–475 | hidden in the middle floor (its lower edge flush with 385) until R42-5-9 |
| **Pocket UR** (hidden way in the wall) | 1352–1440 (1192–1280) | 97–145 | open for Nib and W1; drawn over by the wall |
| **Pocket ML** | 160–200 (0–40) | about 289–337 (one tile high) | open for Nib and W2 only at floor level; higher up the wall is solid (Nib stops at x 213) |
| **Pocket LR** | 1400–1440 (1240–1280) | floor level | W4 comes out of it, W4 and W3 go into it; Nib never tried it |

```
       200   296                      920                       1352 1400
 0     |      .   .   .   . (open strip) .   .   .   .   .   .   |####
 49    =====(movable ceiling)==========#########################=#####
 97    |     [W1]->                                         <-Nib  :UR:
145    |shaft #######################################################
193    |      .                                                     |
       |                                                       <-[W2]
337 :ML:##########################################################     |
385    | - - - - (plank inside the slab 343-1303) - - - - - - - - shaft|
463    |      ============ plank after R42-5-9 ================         |
529    | [D] [W3]->                                              <-[W4]:LR:
       #################################################################
        249  344                                              1304  1400
```

Walker: body 41–42 wide, 37 high, two legs 6 px wide and 7 high, 44 high in all; two small eyes, sky coloured, which sit on the side it walks to (they jump over when it turns). All in the colour of the ground. Same size for all four, no growing.

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R42-5-1** | **Touching a walker kills**, from the side, in the air and from above | contact | he dies when its body edge is **15–16 px** from his centre (standing; about 9 px of air are still visible); from above when his feet reach its top. There is no pushing and no standing on it here (**different from stage 1**) | 27 of 36 deaths (W1 16, W2 11); the other 9 are R42-5-11 |
| **R42-5-2** | **W1 walks right** along the upper floor | Nib's x goes below ≈ **1314** (1312–1316) going left; hops and going right do not start it | **144 px/s** (143.5–144.4 in 32 lives, straight line within 5 px), starts in the same frame. Never turns, never jumps, never speeds up, does not care where Nib is. Walks into pocket UR and is gone (out of sight 7.35 s after its start) | 33 of 33 lives in which he went left; it stayed at rest in the 4 lives in which he only went right (3, 7, 12, 13) |
| **R42-5-3** | **The left part of the ceiling flies off** | he **hops with his head against the movable part**: jump at x ≤ 930 (opened from places between 751 and 930), not at ≥ 950 (950, 954, 959, 986, 1039 …) | in the frame of the hop the whole piece 200–920 goes up at **600 px/s** and is out of the picture after 0.17 s. Stays away for the rest of the life, is back in the next. Walking under it does nothing (lives 1, 5, 6, 8 walked to x 724–833 without a jump: it stayed shut) | 23 of 23 lives (15–37) that hopped there; 0 of 14 before |
| **R42-5-4** | Over W1 | open ceiling, W1 | passed with a jump **while walking left**, taken when W1's right edge is **44–90 px** left of his centre; lands about 125 px further, W1 60–110 px behind him | 15 of 15 lives that passed it (17, 19, 21, 23, 24, 27, 28, 30–37); failed: standing jump at 79, 87 (15, 18), too late 24, 47 (25, 22), too early 107 (29) |
| **R42-5-5** | **W2 walks left** on the middle floor | he **lands** on the middle floor (within ± 20 ms, x 204–336) | **144 px/s**, starts at once, never turns; walks into pocket ML | 14 of 14 lives that landed there |
| **R42-5-6** | **W2 copies his jumps** | every jump of his while W2's left edge is still at **≥ 449 (289)** | rises and falls in the same frame with exactly his height (top edge always 6 px above his, ± 0.3 px, about 700 samples in the air), also when his jump is cut off after one frame in the pocket; its walk goes on unchanged. **From some line between 449 and 403 (289–243) it does not jump any more** (jumps begun at W2 left 403, 371, 349, 329, 271, 269, 260 were not copied). A jump begun before the line is copied to its end (life 35: begun at 449, landed at 375). Place or time cannot be told apart (W2 walks evenly: 5.6–5.9 s after its start) | 62 copied jumps in 13 lives, no exception |
| **R42-5-7** | Over W2 | after R42-5-6 | worked once: from the left wall at a run, jump at x 254 with W2's left edge at 349 (**95 px** from his centre), landed at 380, W2's right edge then 317. Three lives jumped on the spot when W2 was 36–50 px away: dead while rising. A jump on the spot cannot work: he is more than 44 px up for only ≈ 0.35 s, in which W2 makes 51 px, but it needs about 41 + 2 × 15 | b130.60; b88.21, b101.9, b116.75 |
| **R42-5-8** | **W3 leaves the door** | he **lands** on the lowest floor (b135.37) | to the right at **72 px/s** (half speed), straight, never turns, does not copy jumps, does not mind the plank above it (12 px of air); into pocket LR at b150.0 | life 37 only |
| **R42-5-9** | **W4 and the plank** | UNKNOWN which; both within 0.1 s: W4's left edge passes 1400 at b136.90, the plank starts at b136.97–136.99. Nib then at x 1019–1007 going left, W3 left edge 452–460, 1.53 s after he landed there, 0.8 s after he jumped (b136.18, x 1093) | W4 comes left at **144 px/s**. The plank sinks out of the middle floor by 90 px at **160 px/s** (0.56 s), rests with its underside at 475 = 54 px above the floor, stays. It does not kill or squeeze; under it he can only hop 11 px; walkers fit under it. From above it is a normal floor (his feet at 463) | life 37 only |
| **R42-5-10** | **W4 turns round and runs away** | UNKNOWN, one case: at b140.11 its left edge was at 936, **26 px from his centre** (he stood at 910), 10 px short of killing him; its centre was 47 px from his. He had just hopped under the plank for the first time (b139.97–140.09) | turns in one frame and goes right at **239.5 px/s** (he: 243), into pocket LR at b142.04. Never comes back | life 37 only |
| **R42-5-11** | **Leaving the picture kills** | his centre at the room edge: x ≈ **1440 (1280)** in UR, ≈ **160 (0)** in ML | he bursts there, W1 and W2 still far away | 9 deaths; reckoned from the keys: 1437–1443 and 162–164 |
| **R42-5-12** | In the pockets he is as low as in the corridor | x > 1352 or < 200 | a jump is cut off after about 6 px; walkers go through them and kill him there (lives 8, 10) | lives 8, 10, 13, 37 |
| **R42-5-13** | Everything resets | death | room reset 1.0–1.5 s after the burst when he presses at once (up to 3.2 s), ceiling, walkers all back | all |

**Windows (reckoned from the laws).** W1 and he meet at about x 710–715 if he walks without a stop; the line of the movable ceiling (930) is 384 px = 1.6 s after W1's start, W1's right edge then at ≈ 565. So he has about 1 s after the hop to get ready for the jump. A hop at the start of the corridor cannot open anything. On the middle floor W2 reaches the line (449–403) 5.6–5.9 s after his landing and his place at the left wall (x 213–236) after 6.9–7.0 s: the jump has to be made in this last second, with a run-up of 40 px.

### Sequence of a clearing run
walk left → W1 comes → hop at x < 930: ceiling gone → walk on (or wait), running jump over W1 → drop down the left shaft → landing sets W2 off → go to the left wall and wait (jumps are pointless) until W2 is at about 350 → run right, jump over it → walk right 900 px → drop down the right shaft → landing sets W3 off → walk left; W4 and the plank come → W4 turns → follow it to the right, out from under the plank (x > 1303) → jump up on the right end of the plank → walk left over W3 → drop off its left end (343) between plank and door → door.

### Nib's movement compared with the usual

| | measured | usual |
|---|---|---|
| walk | 243 px/s, both ways | 244 |
| jump in the open | **rise 77 px** (74–77, 26 jumps, holding the button 100–200 ms makes no difference), up in 0.27 s, 0.54 s in all, about 130 px long at a run | 57 in the brief: here clearly more |
| hop in the 48 px corridor | 6–9 px, under the plank 11 px | |
| fall limit | 600 px/s | 600 |
| after letting go | slides on ≈ 15 px | the same |

### Attempts (death = first frame without HUD)

| # | Appears | Death | Killed by | How far / how |
|---|---|---|---|---|
| 1 | a59.36 | a65.98 | W1 | walks into it at x 714, ceiling shut |
| 2 | a67.47 | a71.13 | room edge right | goes back into pocket UR, walks out of the picture |
| 3 | a72.68 | a73.17 | room edge right | walks right at once |
| 4 | a75.82 | a81.57 | W1 | stands at 1173 and waits |
| 5 | a82.97 | a86.93 | W1 | stands at 833 |
| 6 | a88.27 | a90.88 | W1 | walks into it at 713 |
| 7 | a92.36 | a92.95 | room edge right | walks right at once |
| 8 | a94.40 | a101.70 | W1 | hides in pocket UR; W1 comes in |
| 9 | a103.51 | a111.46 | W1 | stands at 1324 |
| 10 | a112.81 | a120.85 | W1 | hides in pocket UR |
| 11 | a122.49 | a130.67 | room edge right (reckoned; W1's edge was still ≈ 35 px away) | hides deeper in UR, three taps right |
| 12 | a132.04 | a132.65 | room edge right | |
| 13 | a134.39 | a135.92 | room edge right | jumps in the pocket |
| 14 | a137.93 | a142.84 | W1 | stands at 1053 |
| 15 | a144.28 | a147.38 | W1, from above | **first life with the ceiling open**; jump from a standstill, comes down on it |
| 16 | a148.94 | a151.51 | W1 | lands from a jump right in front of it |
| 17 | a152.95 | a161.23 | W2, in the air | first time over W1 and on the middle floor; both jump |
| 18 | a162.57 | a166.15 | W1, from above | jump from a standstill |
| 19 | a167.65 | a178.94 | W2, in the air | after trying two earlier jumps |
| 20 | a182.42 | a185.03 | W1 | hop opens the ceiling too late, 24 px before W1 |
| 21 | a186.63 | a202.39 | room edge left | pushes left into pocket ML; W2's edge at 434 |
| 22 | a203.97 | a206.75 | W1 | jumps too late (47 px) |
| 23 | a208.12 | a213.82 | room edge left | falls along the wall holding left |
| 24 | a215.20 | a230.99 | W2 | retreats with 12 jumps, all copied; meets it at 333 |
| 25 | a232.36 | a236.43 | W1 | jumps too late (24 px) |
| 26 | a237.81 | between a240.0 and b0.0 | W1 | jumps over it too late (recording gap) |
| 27 | b1.21 | b11.33 | W2, in the air | x 640 |
| 28 | b12.75 | b22.07 | W2, in the air | x 880 |
| 29 | b24.82 | b28.82 | W1, from above | jumps too early (107 px) |
| 30 | b30.16 | b38.51 | W2, in the air | x 890 |
| 31 | b40.72 | b53.84 | room edge right | over W1, back to the right after it, into UR |
| 32 | b55.21 | b64.61 | W2, in the air | x 813 |
| 33 | b66.02 | b74.37 | W2, in the air | x 893 |
| 34 | b76.11 | b88.20 | W2 | waits at the left wall, W2 no longer copies, jumps on the spot too late (W2 at 260) |
| 35 | b89.48 | b101.90 | W2 | the same (271) |
| 36 | b103.31 | b116.74 | W2 | the same (269) |
| **37** | b118.21 | — | **cleared** b152.2 | |

By floor: 23 deaths on the upper floor (W1 16, room edge 7), 13 on the middle floor (W2 11, room edge 2), none on the lowest one: he saw it once and cleared it at the first go.

### The winning route (life 37)

| Time | Where | Keys | What |
|---|---|---|---|
| b118.70 | x 1327 | L | W1 starts b118.77 at x 1313 |
| b120.57 | x 875 | L + J | hop: ceiling flies off (b120.586–120.74); stops at 839 |
| b121.57 | x 839, W1 right edge 749 | L + J | over W1 (gap 81), lands at 704 (b122.13) |
| b123.85 | x 289 | none | falls down the left shaft, lands b124.30 at 287 → W2 starts |
| b124.4–127.4 | x 287 → 213 → 236 | taps L, 5 jumps | all copied, no use |
| b127.9 | x 204 | L | half in pocket ML, 3 cut-off jumps (copied, W2 left 683, 589, 474) |
| b130.38 | W2 left 380 | R | runs out |
| **b130.58** | **x 250, W2 left 351** | R + J | W2 does not jump: over it, lands b131.11 at 380 |
| b131.1–134.97 | 380 → 1324 | R | walks off the right end of the middle floor |
| b135.37 | x 1290, lowest floor | L | W3 starts |
| b136.18 | x 1093 | L + J | jump in the open (no visible reason) |
| b136.9–137.55 | x 1019 → 953 | taps L | W4 comes out behind him, the plank sinks over him |
| b137.5–139.9 | stands at 953, then 910 | | between W3 (right edge 717) and W4 |
| b139.97 | x 910 | J (hop) | W4 turns at b140.11 and runs off; he hops five times more |
| b141.41 | x 910 → 1324 | R | follows W4, 142.04 it is gone; stops at 1324 right of the plank |
| b143.18 | x 1324 | J, then L | up on the plank (feet 463 at b143.6) |
| b143.3–147.4 | 1321 → 334 | L | over W3 at about b144.6 |
| b147.6 | x 304 | | drops off the left end, stands right of the door, runs right to 461 and back (b149.4–150.9); W3 is out at b150.0. No reason visible: the door was open all the time, W3 was 900 px away |
| b152.1 | x 324 → 300 | L | in the door |

### Observation versus inference
- Seen directly: all speeds, the copying, both landings as triggers (W2 in 14 lives, W3 in one), the ceiling and the hop, the turn of W4, the plank.
- Inferred: that the head **touching** the movable piece sets it off and not a line at x ≈ 940 plus the jump button (both fit; his edge against 920 fits to a few px). That the pockets end at the room edge. That W2 stops copying because of a place (time fits as well). That he could jump over W3 instead of walking over the plank (nothing speaks against it, not tried).
- Tested by prediction: W1's arrival at a standing Nib from its start, 144 px/s and 16 px contact: life 4 81.58 (seen 81.57), life 5 86.94 (86.93), life 9 111.45 (111.44–111.48), life 14 142.85 (142.84): ≤ 0.02 s = 3 px. Room edge from the keys: lives 2, 3, 7, 11, 12, 13, 21, 23: ≤ 5 px. W2's height from Nib's: 0.3 px.

### UNKNOWN
1. What sets off W4 and the plank (candidates: Nib's x ≈ 1010–1030 going left; 1.5 s after his landing; W3's place; his jump at b136.2 + 0.8 s), and whether it is one trigger or two.
2. What makes W4 turn (candidates: 48 px between the centres; his first hop / head against the plank; its place 936; 3.2 s after it came out). Whether it would have killed him.
3. The exact line (or time) where W2 stops copying: between left edge 449 and 403 (play 289–243).
4. Whether W3 and W4 kill, whether W3 would turn at the plank's end or for Nib, whether they copy jumps higher up (W3 did not copy the jump at b136.18).
5. What happens to him in pocket ML when W2 comes through (expected: dead, as in UR with W1), and in pocket LR.
6. Whether the plank would push or kill somebody standing on or touching it while it sinks (his head was 14 px below its rest position).
7. The movable ceiling when somebody jumps between x 930 and 950.
