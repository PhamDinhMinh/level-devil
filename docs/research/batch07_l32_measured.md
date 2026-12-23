# Reference L32 — measured notes (Batch 07, owner's play, passive recording)

Status: **5 / 5 stages measured.** Recorded 2026-12-23, the owner played, Claude recorded passively; all five stages cleared through the door, none with Skip.
Five agents measured one stage each; the lead read frames of every stage ("Cross-check").
Captures: `~/qaplay-runs/batch07/b07_l32_c01` … `c03` (c03 cut at 115 s, after the clear), slices `l32s1`, `l32s2`, `l32s3`, `l32s4`, `l32s4b`, `l32s5a`, `l32s5b`, on the
office Mac only (not in git). These notes are meant to be enough without the video.

## Level summary: the ground opens and falls away (reference Part 3, door 2)

One idea: **the ground is never what it was a moment ago.** Pieces of one tile open, hop, sink, rise or wear away, nearly always at 300 px/s and set off by Nib's place, once per life;
what helps him (a door, a block overhead, a pit) is as often a lie. Nib moves as always, 244 px/s and 57 px of jump, except in S4.

| Stage | Task | Tricks | Lives | Deaths | R-IDs |
|---|---|---|---|---|---|
| S1 | A door in a low flat room | Shafts open in front of him; the door is false and kills; a second door behind him too; a third one in the middle is real | 7 | 6 | R32-1-1…12 |
| S2 | A flat floor to the door | A pit hops under his jump; the floor sinks; the last piece is a ferry that wears away; a last pit at the door | 17 | 16 | R32-2-1…10 |
| S3 | A flat floor to the door | A block stops him on the very tile that opens; a block flies up and falls back; the door goes up on a block with side spikes | 7 | 6 | R32-3-1…12 |
| S4 | Four shafts, and a jump that throws him out of the picture | One hanging block is solid, one is a picture, one ceiling cannot be seen; a crate; a pillar pushes him; the last shaft is the lift | 17 | 16 | R32-4-1…9 |
| S5 | A staircase to the door | It wears away; a button behind him brings back half; one pillar jumps up, the last one drops, a block lifts him | 7 | 6 | R32-5-1…9 |

50 deaths in 55 lives (counted in the recordings).

## Method and units

As in [batch07_l31_measured.md](batch07_l31_measured.md): screen px of the 1600 × 720 capture (± 3 px), ≈ 33 ms between samples, play px = screen px − 160. Every law was compared with the
frames (mean errors ≈ 0.3–3 px).

## Cross-check by the lead (frames read)

- S1, c01 70.6–80.6: the two shafts on the right, door L at the far left, the two shafts on the left, door M in the middle, Nib walking to it: confirmed.
- S2, c01 200.2–211.1: pit behind him, second pit, the slab going down, the ferry carrying him and getting thinner, the last pit under his jump into the door: confirmed.
- S3, c02 43.9–54.7: shaft, block and shaft, the hanging block down again as a step, the plain shaft, the door on its block with side spikes: confirmed.
- S4, c02 185.6–195.5: shaft 1 closed, the jump under block A, the crate pushed, the ceiling seen only after the touch, the pillar behind and then pushing him, the lift in shaft 4: confirmed.
- S5, c03 70.6–91.7: narrowing, button, half width, pillar 5 one step up, last pillar gone, the block lifting him, Nib in the door: confirmed.

---

## S1 (the visible door is false: every walk towards a door opens a 48 px shaft in front of it, a second false door comes up on the other side, and only a third door in the middle is real) — cleared by the owner (recording `b07_l32_c01`, slice `l32s1`)

Owner's play, recorded passively. Times are seconds of c01. Positions are screen px (capture px / 0.35; Nib ± 3 px, terrain edges ± 1 px by anti-aliasing); play px = screen px − 160. Samples ≈ 33 ms apart. "Nib x" = centre of his black box.
Room visible from **7.02**, first input **22.39**. **7 lives, 6 deaths, 1 clear**: in the real door at **80.79**. Clearing life 70.70 → 80.79 = **10.1 s**. The stage was left through the door, **not** with Skip.
Pause menu ≈ 24.33–30.36: everything is frozen, no part of the stage. Recording holes over 0.1 s before the clear: 50.20 (0.12), 66.05 (0.33); neither covers a trigger. An advertisement hides 82.4–118.2.

**In one breath:** a flat low room with one door at the right. Walking to it opens shaft S1 far in front of it and shaft S2 right at its foot. 1.49 s after S2 a second door L rises at the far left. The right door **kills**. Walking back left to L opens S3 on the way and S4 right at its foot; L **kills** too. 2.0 s after S4 a third door M rises in the middle of the floor; it is the real one and nothing guards it.

### Geometry (px)

| Element | x | y | Notes |
|---|---|---|---|
| Room | 296–1304 | ceiling 288, floor 480 | flat; closed at both sides; terrain all round |
| Spawn | centre 512 | feet 480 | Nib ≈ 14–20 wide walking or standing, ≈ 27 wide in the jump picture |
| Door **R** (false, there from the start) | outer 1160–1208, centre **1184** | 431–480 | normal door look, never moves |
| Door **L** (false, comes later) | outer 392–440, centre **416** | 431–480 | same look |
| Door **M** (**real**, comes last) | outer 776–824, centre **800** | 431–480 | same look; the exact middle between R and L |
| Shaft **S1** | **968–1016** | 480 to the bottom of the picture | 48 wide |
| Shaft **S2** | **1112–1160** | same | 48 wide; its right edge is the left edge of door R |
| Shaft **S3** | **584–632** | same | 48 wide |
| Shaft **S4** | **440–488** | same | 48 wide; its left edge is the right edge of door L |

Mirror image about x 800: S1/S3 and S2/S4 lie symmetrically, as do R and L. Floor left between S1 and S2: 1016–1112 (96 px); between S4 and S3: 488–584 (96 px); middle floor 632–968 (336 px).

```
y 288  ______________________________________________________________________________________________
      |                                                                                              |
y 431 |      [L]                                      [M]                                   [R]      |
y 480 |      [L]         N                            [M]                                   [R]      |
       ==========|  S4 |=====| S3  |==================================| S1  |=====| S2  |=============
x    296   392  440  488   584  632            776  824             968 1016   1112 1160  1208    1304
             N spawns at 512
 triggers (Nib x):   552 (going left)   696 (going left)        863 (right)     1053 (right)
                     -> S4              -> S3                   -> S1           -> S2
```

**Nib in this stage:** walks 244–249 px/s both ways; jump rises ≈ 57 px (the usual), whatever the hold; ≈ 0.44 s in the air, ≈ 105–110 px far at full walk, so one jump clears a 48 px shaft easily. Falls at up to 600 px/s. Controls normal. No difference from the usual Nib.

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R32-1-1** | **S1 opens in front of him** | Nib x ≥ **863** going right (861.5–863 in 7 of 7 lives; always on the floor) | no delay seen. The hole starts as nothing at its **left** edge 968; that edge stands still, the **right** edge runs right to 1016 at **300 px/s** (fits 297–311), **0.16 s**. The whole depth opens at the same time (same width at y 486, 531, 703). Then it stays open for the rest of the life. Does not follow or wait for him | starts 23.814, 34.490, 40.613, 46.427, 51.191, 60.010, 72.208 |
| **R32-1-2** | **S2 opens at the foot of door R** | Nib x ≥ **1053** going right (1051–1053, 6 of 6; twice just as he touched down, four times still in the jump over S1) | same: left edge fixed at 1112, right edge 1112 → 1160 at 300 px/s (291–309), 0.16 s, stays | 36.129, 41.394, 47.186, 51.968, 60.789, 72.989 |
| **R32-1-3** | **Door L rises at the far left** | **time: 1.49 s after S2 starts** (1.48–1.51 in the 5 lives with a clean fit; the 6th, 48.73, agrees within one sample while the picture shakes) | comes straight up out of the floor at x 392–440, ≈ 300 px/s, 49 px in **0.16 s**, then stands. Same time whether Nib is dead (lives 2, 4), at 1098, 1044, 827 or 949 | first seen 37.684, 42.915, 48.731, 53.490, 62.311, 74.510 |
| **R32-1-4** | **Door R kills** | Nib well inside the door | bursts at once (black dots, the room shakes ± 3–6 px). Last living sample x 1178, feet 442 (door top 431) | 43.216 alive → 43.249 burst |
| **R32-1-4b** | … but touching its **edge** does nothing | Nib x 1161, on the floor, black box overlaps the door frame by ≈ 10 px for 3 samples (0.1 s) | no kill, no entry; he walked off again. So the active part of the door is narrower than the picture: 23 px from the centre is harmless | 47.69–47.76 |
| **R32-1-5** | **S3 opens on the way to L** | Nib x ≤ **696** going **left** after L has come (695, 695, 699; 3 of 3; on the floor) | left edge fixed at 584, the **right** edge runs 584 → 632 **towards him** at 300 px/s (293–297), 0.16 s, stays | 54.874, 65.050, 75.527 |
| **R32-1-6** | **S4 opens at the foot of door L** | Nib x ≤ **552** going left (550–553, 3 of 3; twice in the jump over S3, once touching down) | left edge fixed at 440, right edge 440 → 488 towards him, 300 px/s (295–298), 0.16 s, stays | 56.297, 66.555, 76.998 |
| **R32-1-7** | **Door L kills** | Nib inside it | bursts at once, like door R. Last living sample x 432, feet 437 (16 px right of the door centre, 6 px below its top) | 67.827 alive → 67.860 burst |
| **R32-1-8** | **Door M, the real one, rises in the middle** | **time: 2.0 s after S4 starts** (clean fit 1.995, life 7; life 6 1.94–2.04 while the room shakes) | comes up out of the floor at x 776–824 like L (≈ 300 px/s, 0.16 s). Nib dead (life 6) or standing at 533 (life 7) makes no difference | first seen 68.594, 79.021 |
| **R32-1-9** | **M lets him out** | Nib walks into it from the left (last seen x 776, next sample inside, i.e. at ≈ 780) | his grey shadow stands in the door, teeth close from above 81.33–81.46 and the door sinks into the floor; the false doors and all four shafts stay | 80.76 → 80.79 |
| **R32-1-10** | **Shafts kill at the bottom** | feet at the bottom of the picture (y ≈ 720) | bursts there | 31.23, 36.95, 48.33, ≈ 57.10 |
| **R32-1-11** | **Everything resets** | death | respawn at 512, seen 1.3–2.8 s later: floor whole, only door R | all lives |
| **R32-1-12** | **The left triggers are not armed at the start** | — | he spawns at 512, already left of 552, and crosses 552 and 696 to the right in every life: nothing opens | 7 of 7 lives |

Clock: S2 = 0 → L starts up 1.49, stands 1.65. S4 = 0 → M starts up 2.0, stands 2.16.
Warning distance: S1 is fully open 0.27 s before a walking Nib gets to its edge (105 px away at the trigger), S2 0.08 s (59 px), S3 and S4 0.10 s (64 px). All four are open before he arrives; none opens under his feet.

### Attempts

| # | Spawn (seen) | Death | Killed by | How far and how |
|---|---|---|---|---|
| 1 | 7.2 (starts 22.39) | 31.23 | S1 | Jump pressed at the last moment at x 978 (already over the hole), then the pause menu; after it no direction held, drops straight into S1 at 998 |
| 2 | 33.00 | 36.95 | S2 | sees S1 open, turns back once, jumps it, walks on from 1081 straight into S2 at 1128 |
| 3 | 38.80 | 43.25 | **door R** | jumps S1, jumps up in front of S2 and comes back, jumps S2 into door R while L is coming up |
| 4 | 44.95 | 48.33 | S2 | over S1 and S2 in two jumps, comes down at 1161 on the edge of door R without entering, goes back left and falls into S2 |
| 5 | 49.76 | ≈ 57.10 | S4 | turns round at S2, sees L, back over S1, jumps S3 and lands on its very edge (581), jumps at S4 too early from 558, comes down in it at 452 |
| 6 | 58.44 | 67.86 | **door L** | same way, stops at 532, jumps S4 into door L. M comes up 0.7 s after he is dead: he sees it |
| **7** | 70.70 | **cleared 80.79** | — | same way, stops at 532, waits for M, goes back over S3 into it |

Totals: S1 1, S2 2, S4 1, door R 1, door L 1; S3 0.

### Winning route (life 7)

| Time | Input | Nib x | What happens |
|---|---|---|---|
| 70.80 | Right | 521 | an unneeded jump at 71.57 (707) |
| 72.21 | Right held | 863 | S1 opens |
| 72.639–72.77 | Jump + Right | 967 → lands ≈ 1075 at 73.07 | over S1; **S2 opens at 72.99** in mid-air |
| 73.205–73.31 | Jump, Right off; Left from 73.407 | 1106 → 1116 → 1064 | jumps up in front of S2 and comes back; lands ≈ 73.7 |
| 74.009 | Left | 1064 | |
| 74.109 | Jump + Left | 1039 → lands ≈ 926 | back over S1; **door L rises 74.48** |
| to 75.53 | Left held | 696 | S3 opens |
| 75.681 / 75.945 | Jump + Left / Right | 659 → 627 → 672 | first jump taken back in the air |
| 76.48 / 76.614 | Left / Jump + Left | 678 / 645 → lands 541 at 77.05 | over S3; **S4 opens at 77.00** |
| 77.05–79.79 | nothing (one hop on the spot 77.95) | **532** | waits between S4 and S3; **door M rises 78.99** |
| 79.787 / 79.856 | Right / Jump + Right | 538 / 554 → lands 661 at 80.29 | back over S3 |
| to 80.79 | Right held | → ≈ 780 | into door M |

After it: M closed and gone 81.46; room without M until an advertisement (first frame 82.48, room again 118.24); the game's own "AD-FREE" offer 119.0–120.2; teeth 120.57, eyes 120.7–122.3, stage 2 from 122.53. Skip was on offer since 49.5 and was not used: the last inputs lead into the door, his shadow is in it, the door closes **before** the advertisement.

### Check by prediction

Shaft edge predicted as 300 px/s × (time since Nib's interpolated x crosses 863 / 1053 / 696 / 552), compared with the measured right edge in every frame from 0.1 s before to 0.3 s after, all 19 openings: **largest error 3.2 px**, mean error per opening −0.8 … +1.2 px. Door height predicted as 300 px/s from S2 + 1.485 s (L) or S4 + 1.985 s (M): largest error 2.4 px (L, lives 3, 5, 6, 7) and 2.9 px (M, life 7); 5.7–7.4 px in the lives where the room shakes after a death. The constants come from the same lives, so this proves they hold in every life; it is not a blind test.

### Observation versus inference

- **Solid:** all places, widths, edges, speeds. S1–S4 by **place**: x agrees within ± 2 px while the time differs (S1 → S2 0.76–1.64 s; S2 → S3 2.54–4.26 s).
- **Solid:** L by **time** after S2 (same delay with Nib dead or alive and anywhere).
- **Solid:** R and L kill when he is well inside, M is the exit. The three look the same.
- **S4 by place, not by time after S3:** S3 → S4 is 1.42–1.51 s, close together by chance; but in between he once stood 0.8 s at 581 and once went back to 681 and stood 0.4 s there, and x is 550–553 each time.
- **Inference:** the triggers look at x only (S2 fires at touch-down and at 26–49 px height alike).
- **Inference:** M hangs on S4 by time. Two lives only (6 and 7); life 5 fits (room reset at 58.17, 0.1 s before M was due).
- **Inference:** L could also hang on "S2 fully open" + 1.33 s; M on "S4 fully open" + 1.8 s: same thing in time. Likely design values 1.5 s and 2 s.
- **Inference:** the harmless edge touch of life 4 is a matter of the narrow active box, not of the door being "asleep" before L comes. L was not there yet in life 4 and was there in life 3, so the other reading is not excluded.
- **Inference:** if the trigger uses Nib's front edge instead of his centre, move the place by ≈ 7–10 px in his direction.

**UNKNOWN**
- What arms S3 and S4: S2, door L, or an earlier S3 for S4. Nobody went left past 696 before L had come.
- Whether door R kills when L has not come yet (see above), and whether the false doors still kill after M has come.
- Whether L comes at all if he never passes 1053, and M if he never passes 552. Not one life says that either came without its shaft.
- Exact active boxes of the doors (R: harmless at 23 px from the centre, deadly at ≈ 6 px; L: deadly at ≈ 16 px; M: entry at ≈ 20 px).
- Whether anything happens on the floor right of door R (1208–1304) or left of door L (296–392), or if he comes to M from the right. Nobody was there.
- Whether a shaft can catch him while opening (nobody was above one during its 0.16 s).
- Sound cues: the recording has no sound.

---

## S2 (a pit opens towards him, then hops one tile on under his jump; a second pit opens; the whole middle of the floor sinks; the last piece left is a ferry that carries him right and melts away; a last pit opens in front of the door) — cleared by the owner (recording `b07_l32_c01`, slice `l32s2`)

Owner's play, recorded passively. Times are seconds of c01. Positions are screen px (capture px / 0.35, ± 2–3 px); play px = screen px − 160. Samples ≈ 33 ms apart. "Nib x" = centre of his box, "feet" = lower edge.
Stage visible from c01 **≈ 121.5–122.6**, first input **123.13**, in the door **≈ 211.10**. **17 lives, 16 deaths, 1 clear.** Clearing life 196.03 → 211.10 = **15.1 s** (of which ≈ 7 s are free waiting).
Recording holes ≥ 0.09 s: 121.911 (0.38), 130.113 (0.23, Nib stands), 162.911 (0.25) and 163.196 (0.20) (between lives), 168.845 (0.15, life 9 in the air over pit 1), 185.569 (0.10), 212.167 and 212.421 (after the clear).
Starts and speeds of all moves come from straight-line fits per life (start ± 0.02 s).

**The law in one sentence:** everything up to the second pit is set off by Nib's x, once per life; from the second pit on **one clock** runs (sinking floor at +1.50 s, ferry from +2.00 s to +5.93 s) that does not care where he is or whether he lives; the last pit is set off by his x again. Nothing follows him or waits for him.

### Geometry (px)

Everything sits on a 48 px grid that starts at the room's left wall (x 296): room = 21 tiles, tile n = 296 + 48 n.

| Element | x | y | Notes |
|---|---|---|---|
| Room | 296–1304 | ceiling 240, floor **480** | flat, closed left and right; terrain below the floor goes down to the picture's lower edge (720), every pit is bottomless |
| Spawn | centre **415** | feet 480 | Nib 14–20 wide standing (≈ 26 running), 40 high |
| Pit 1, first place **P1** | **440–488** (tile 3) | 480 → bottom | closed at first |
| Pit 1, second place **P1'** | **488–536** (tile 4) | 480 → bottom | where P1 hops to |
| Ferry block **F** | **536–632** (tiles 5, 6; 96 wide) | top 480, solid to the bottom | part of the floor until it moves |
| Pit 2 **P2** | **632–680** (tile 7) | 480 → bottom | closed at first |
| Slab **S** | **680–1064** (tiles 8–15; 384 wide) | top 480 | part of the floor until it sinks |
| Ledge | 1064–1112 (tile 16) | top 480 | never moves; the only safe waiting place on the right |
| Pit 3 **P3** | **1112–1160** (tile 17) | 480 → bottom | closed at first |
| Door | frame 1160–1208, inside 1166–1203 | 431–480 | stands on tile 18, directly behind P3; never moves before the clear |

```
y 240  +-----------------------------------------------------------------------------------------+
       |                                                                                         |
       |   N                                                                         [door]      |
y 480  +======|P1 |P1'|== F ==|P2 |============ S (sinks) ============|=ledge=|P3 |============+==
x     296  415 440 488 536     632 680                                1064    1112 1160  1208  1304
Nib x:        T1 431  T2 490  T3 600                                       T4 1101
```

### Rules

"Range" = Nib's x in the last sample without the move / the first sample with it, over all lives.

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence (start of the move) |
|---|---|---|---|---|
| **R32-2-1** | **Pit 1 opens towards him** | Nib x ≥ **≈ 431** (429 / 433; 17 of 17; on the floor or in a jump) | the right edge stays at 488, the **left edge runs left** 488 → 440 at **300 px/s**, 0.16 s. A Nib who runs on is over nothing at once and drops at x 479 (against the pit's right wall) | 123.146, 125.618, 128.927, 139.333, 151.800, 154.187, 163.492, 166.554, 168.690, 173.834, 176.328, 179.551, 182.241, 185.717, 188.572, 192.367, 196.358 |
| **R32-2-2** | **Pit 1 hops one tile to the right, under his jump** | Nib x ≥ **≈ 490** (490 / 490; 11 of 11; always in the air, feet 417–443). A place, not a time: 0.25 s after R32-2-1 in nine lives, but 1.94 s (life 16) and 2.33 s (life 17) when he waited | the 48 px piece of floor 488–536 **slides left** to 440–488 at **300 px/s**, 0.16 s: the old hole closes from the right while the new one opens from the right edge (536) to the left. Hole afterwards **488–536** for the rest of the life. A jump that would just have cleared the first pit comes down in it | 125.865, 129.174, 139.586, 154.439, 163.745, 168.936, 174.088, 179.802, 188.824, 194.310, 198.684 |
| **R32-2-3** | **Pit 2 opens away from him** | Nib x ≥ **≈ 600** (599 / 599; 7 of 7; floor and air) | the left edge stays at 632, the **right edge runs right** 632 → 680 at **300 px/s**, 0.16 s. Starts the clock **T** of the next rules | T = 126.298, 131.030, 142.191, 155.555, 164.181, 169.377, 202.506 |
| **R32-2-4** | **The middle of the floor sinks** | **time: T + 1.50 s** (1.49–1.51, 6 of 6 fits; life 7 fits too). Same with Nib dead (lives 2, 7), at 410, on F at 596–607, and at 958 on the slab itself | the slab 680–1064 goes **straight down in one piece** at a constant **300 px/s**, top edge 480 → 720 in 0.80 s, does not come back. Only P2 (632–680) + slab = one hole 632–1064. Nib can stand and walk on it while it sinks, and sinks with it | 127.810, 132.519, 143.682, 157.066, (≈ 165.67), 170.865, 203.998 |
| **R32-2-5** | **The ferry leaves** | **time: T + 2.00 s** (= 0.49–0.51 s after the slab starts; 5 of 5) | F slides **right** at a constant **120 px/s** as a 96 px wide pillar. The hole behind it grows from 488 on. **It carries Nib**: standing still he moves at 119.3–120.1 px/s; walking adds to it | 133.027, 144.18, 157.555, 171.376, 204.503 |
| **R32-2-6** | **The ferry melts away under him** | **time: T + 4.00 s** (2.0 s after it left; its left edge is then at 776, its right edge at 872; 4 of 4) | the middle keeps going at 120 px/s, but both edges close in on it: **left edge 145 px/s, right edge 94.5 px/s**, so its width falls 96 → 0 in **1.93 s**; zero at **T + 5.93 s at x ≈ 1055**, 9 px before the ledge. Last seen 2–3 px wide at 1046–1051. After that the hole is **488–1064** for good | last seen 136.898, 148.042, 161.412, 208.360 |
| **R32-2-7** | **Pit 3 opens towards him in front of the door** | Nib x ≥ **≈ 1101** (1101 / 1101; 3 of 3; floor and air). A place: he stood 2.3 s at 1101 in life 17 and nothing happened until he moved | the right edge stays at 1160, the **left edge runs left** 1160 → 1112 at **300 px/s**, 0.16 s | 136.613, 161.293, 210.698 |
| **R32-2-8** | **Only falling kills** | feet below the picture's lower edge | burst ≈ 0.50 s after he starts to drop below 480 (0.43–0.57; life 9, which went down with the slab, 1.0), room shakes ≈ 0.6–0.7 s, new life 1.0–2.1 s after the burst. Side walls of the pits stop him and do not kill | all 16 deaths |
| **R32-2-9** | **Everything resets with a death, but not at once** | the new life | the clock goes on until the new life begins: slab and ferry still move after his death (lives 2, 7, 9). The new life has the whole floor back | all lives |
| **R32-2-10** | **Each trigger works once per life** | — | going back left over 490 and jumping it again changes nothing (life 4: 484 → 330 → 604; pit 1 stays at 488–536) | 139.7–142.4 |

Clock from T: slab 1.50 → 2.30 (out of the picture); ferry 2.00 → 5.93, melting from 4.00.
Formula for the ferry (u = time after T): u 2.00–4.00: left = 536 + 120 (u − 2), right = left + 96. u 4.00–5.93: left = 776 + 145 (u − 4), right = 872 + 94.5 (u − 4).

### Nib in this stage

Usual Nib: walk ≈ 244 px/s, jump rise 57 px in every one of the jumps measured, floor to floor ≈ 0.44–0.47 s, ≈ 104–106 px far at full walk. Controls normal. Jumping off the ferry gives no extra speed (≈ 250 px/s in the air).
He can still jump a moment after the floor has gone: life 7 jumped at 163.70, 0.21 s after the pit began to open, x ≈ 473, and got over; life 8 pressed at 0.29 s and did not.

### The safe way and its windows

1. **Pit 1:** take off after it opens, Right held to the landing. With a full jump the take-off place decides: taken off at ≈ 414 he comes down at 526 and falls (life 16); taken off at ≈ 426–473 he gets over (lives 2, 3, 6, 7, 9, 17). Jumping early, or letting go of Right in the air (lives 10, 12, 15), ends in the pit's second place.
2. **Stay on F (536–632).** Go to x ≥ 600 once to start the clock, then stand still on F: the first slab sinks at +1.5 s, F leaves at +2.0 s.
3. **Ride, and jump to the ledge before F is gone.** Seen from x 966, 986, 1004 at T + 5.0, 5.25, 5.35 s: landings at 1073, 1090, 1121. After the melting starts he drifts towards the right edge of F (he goes 120, the edge 94.5).
4. **Stop on the ledge at x ≤ 1101.** Life 3 landed at 1073 but kept Right held and ran over 1101; life 6 jumped so far that he crossed 1101 in the air and landed at 1121 with pit 3 opening. Both dead there. On the ledge he has 1064–1101 to stand on.
5. **Jump pit 3 from the standing place:** Jump + Right from 1101; he comes down in the door.

### Attempts

| # | New life | Dead (burst) | Killed by | How far (Nib x) and how |
|---|---|---|---|---|
| 1 | ≈ 121.5 | 123.90 | pit 1 | 479, runs into it, no jump |
| 2 | 125.03 | 127.11 | pit 2 | 670, over pit 1, runs into pit 2 |
| 3 | 128.28 | 137.37 | pit 3 | 1150; waits on F, rides the ferry, jumps from 966, lands at 1073 with Right still held, runs into pit 3 |
| 4 | 138.87 | 150.48 | the big hole | sets T by jumping, runs back left and waits at 370 until ferry and all are gone (hole 488–1064); jumps in at 573 |
| 5 | 151.49 | 152.63 | pit 1 | 467, lets go of Right |
| 6 | 153.66 | 162.04 | pit 3 | 1150; ferry again (walks a little on it), jumps from 1004, lands ≈ 1121 with pit 3 already opening |
| 7 | 163.16 | 165.00 | pit 2 | 667, late jump over pit 1, runs into pit 2 |
| 8 | 166.10 | 167.34 | pit 1 | 479, jump pressed too late |
| 9 | 168.37 | 171.97 | the sinking slab | jumps pit 2 as well and runs on; at 958 when the slab starts, sinks with it, jumps from it at 1039 (feet 563), reaches only feet 506 at the ledge's wall, 1054 |
| 10 | 173.04 | 174.84 | pit 1, second place | 524, lets go of Right in the air |
| 11 | 175.88 | 177.08 | pit 1 | 479, jump too late |
| 12 | 179.22 | 180.46 | pit 1, second place | 516, takes off at ≈ 421, lets go of Right |
| 13 | 181.49 | 183.16 | pit 1 | 459, stops in the air, comes straight down |
| 14 | 185.20 | 186.47 | pit 1 | 479, jump too late |
| 15 | 188.11 | 189.48 | pit 1, second place | 516, takes off at ≈ 421, lets go of Right |
| 16 | 190.98 | 194.93 | pit 1, second place | first jump turned back to look; second one from ≈ 414 with Right held, comes down at 526 |
| **17** | 196.03 | **cleared 211.10** | — | below |

Totals: pit 1 first place 6 (1, 5, 8, 11, 13, 14), second place 4 (10, 12, 15, 16), pit 2 2 (2, 7), pit 3 2 (3, 6), slab 1 (9), big hole 1 (4) = 16.
The game's "Skip >>" button is on screen from ≈ 152 s on; it was never used here.

### Winning route (life 17)

| Time | Input | Nib x | What happens |
|---|---|---|---|
| 196.23–196.40 | Right | 415 → 441 | pit 1 opens (196.358); he stops exactly on its left edge |
| 196.5–198.4 | nothing (one jump on the spot 197.67) | 441 | nothing moves: pit 1 waits for his x |
| 198.47–198.97 | Jump, Right from 198.53 to 198.97 | 443 → 556 | pit 1 hops at 198.684; he lands behind it, on F |
| 200.84–200.91 | Right | 576 → 596 | stops just before 600 |
| 201.34 | Jump on the spot | 597 | nothing |
| 202.51–202.65 | Jump + Right, then Left 202.75–202.88 | 599 → 636 → 596 | touches T3 in the air (T = **202.506**) and comes back down on F |
| 202.9–207.75 | nothing | 596 → 986 | slab sinks from 203.998; ferry carries him from 204.503 |
| 207.76 | Jump, Right 207.82–208.2 | 986 → 1090 | T + 5.25 s; F is 33 px wide; lands ≈ 208.23 on the ledge, slides to **1101**, stands |
| 208.33–210.67 | nothing (one jump on the spot 209.09) | 1101 | F gone at 208.39; pit 3 stays shut |
| 210.70 / 210.73–211.07 | Jump / + Right | 1101 → 1190 | pit 3 opens under the jump (210.698); comes down into the door at 211.07–211.10 |

**How the stage ended:** he really went through the door. 211.10: door closes with teeth marks over the grey Nib; 211.65–211.80 the door sinks into the floor (that is why it is "gone" at 211.8); the empty room stays to 212.54; an advertisement slides in at 212.66. No Skip.

### Prediction check

The rules were run with the round numbers above; per life only T was taken from the life. Compared with every steady sample (shaking after a death left out):

| | lives | samples | mean error | worst |
|---|---|---|---|---|
| Slab top y | 2, 3, 4, 6, 9, 17 | 67 | −3.9 … +2.1 px per life | 4.3 px |
| Ferry left edge | 3, 4, 6, 9, 17 (+ 3 samples of 2) | 522 | −0.3 … +0.8 px | 3.1 px |
| Ferry right edge | same | 522 | +0.3 … +2.1 px | 4.8 px |

(Run with the right edge at 631; with the tile edge 632 its mean error is 1 px smaller.) One capture pixel is 2.9 px. Life 4 is the strong test: Nib stood at 370 the whole time and the ferry ran exactly the same.

### Observation versus inference

- **Observed:** all edges, speeds, times; that T1, T2, T4 are places (he waited in front of each of them); that slab and ferry run on the clock T with Nib dead, far left, on F or on the slab.
- **Observed:** the overview's "narrow pillar whose place differs between lives" is one and the same ferry at different moments.
- **Inference:** T3 is a place: x is 599–600 in all seven lives, the time since the pit 1 trigger runs from 0.68 to 6.15 s, and in life 17 he stood 1.6 s at 596–597, jump included, without setting it off.
- **Inference:** slab and ferry both hang on T; "ferry 0.50 s after the slab" fits just as well. "Melting at T + 4.00" could also be "when the ferry has gone 240 px (5 tiles)": the same moment.
- **Inference:** the ferry reads as a block of 96 px that shrinks around its middle while the middle goes on at 120 px/s to x 1055.
- **Inference (arithmetic, nobody did it):** running without a stop he is at ≈ 963 when the slab starts to sink (life 9: 958). A jump in that moment is ≈ 105 px far and would just reach the ledge at 1064. So a perfect run past the ferry may be possible by a few hundredths of a second.

### UNKNOWN

1. What pit 1 does to a Nib who stands on the sliding piece (488–536) while it moves: never happened.
2. Whether Nib x 490 on the floor would set off the hop: he was always in the air there.
3. Whether each trigger looks at Nib's centre or his front edge (then add ≈ 7–13 px).
4. What happens to a Nib who stays on the ferry to the very end; whether he can walk or drop from it to the ledge without a jump (latest jump: T + 5.35 s, 28 px wide).
5. Whether the ferry can be left and caught again, or jumped onto from the left while it is under way: never tried.
6. How early the jump from the ferry can be made (earliest seen: x 966, T + 5.0 s).
7. Exact width of Nib's feet (comes down at 526 and falls, at ≈ 533 and stands, edge at 536).
8. What the slab does below the picture. Sound cues: the recording has no sound.

---

## S3 (every 48 px tile he is about to step on goes away; from the second one on a block jumps out of the floor and stops him exactly on that tile; at the end the door goes up on a block with side spikes) — cleared by the owner (recording `b07_l32_c02`, slice `l32s3`)

Owner's play, recorded passively. Times are seconds of c02. Positions are screen px (capture px / 0.35, ± 3 px), samples ≈ 33 ms apart. **7 lives, 6 deaths, 1 clear.**
Room visible from ≈ 5.9 s (teeth transition 4.0–5.9), first input 6.755. Nib in the door **54.22**. Clearing life 43.88 → 54.22 = **10.3 s**.
Recording holes over 0.1 s: 5.32 (0.40), 33.25 (0.17, Nib dead), 49.13 (0.17, Nib stands), 55.38 (0.10), 57.03 (0.49): none touches an event.

**Summary.** A bare, low, flat room; Nib starts at the right, the door is at the left. The whole stage hangs on ONE rule: *when Nib's centre comes to ≈ 62 px (60–63) from the right side of the next trap tile, that trap starts, once per life.*
Five trap places: a plain shaft; a block + shaft; a block that flies twice as high + shaft; a plain shaft again; the door. All moving things run at **300 px/s**. The blocks come up AHEAD of the tile that opens, so a walking Nib is stopped by the block on the very tile that opens 0.25 s later.

### Geometry (px)

The room is a grid of 48 px tiles: tile k = x 296 + 48k … 344 + 48k (all measured edges fit within 1.5 px).

| Element | x | y | Notes |
|---|---|---|---|
| Room | 296–1304 (21 tiles) | ceiling 191, floor 480 | closed on all sides, terrain round it; 289 px high |
| Spawn | centre 1231 on the first arrival, 1236 after each respawn | feet 480 | Nib 14–29 wide with the pose, 40 high |
| Shaft 1 | 1064–1112 (tile 16) | 480 → below the picture | closed at first, invisible |
| Shaft 2 | 872–920 (tile 12) | same | |
| Block 2 | 824–872 (tile 11) | hidden in the floor; ends 432–480 | touches shaft 2 |
| Shaft 3 | 680–728 (tile 8) | same | |
| Block 3 | 632–680 (tile 7) | hidden; goes up to 384–432, comes down to 432–480 | touches shaft 3 |
| Shaft 4 | 488–536 (tile 4) | same | |
| Door (with frame) | 344–392 (tile 1) | 432–480; later 384–432 | grey part 351–386 |
| Door block | 344–392 (tile 1) | hidden; ends 432–480 under the door | 4 spikes on its right face, tips at x ≈ 408 (16 px long, 12 px pitch); no spikes on top or left |

```
y 191  ____________________________________________________________________________ ceiling
y 384   [door up]          [b3 high]
y 432   [spike blk>        [b3 low ]          [b2]
y 480 ==[ t1 ]====|  4 |===[ t7   ]|  8 |=====[t11]| 12 |============|  16 |======N====
x      344-392    488-536  632-680 680-728  824-872 872-920         1064-1112     1231
trigger (Nib centre):  454    597          743            935              1174
```
Between the traps: 48 px of block (t7), 96 px of floor t9–t10 (728–824), 144 px t13–t15 (920–1064), 96 px t5–t6 (536–632), 96 px t2–t3 (392–488).

**Nib in this stage:** the usual one. Walk 244–246 px/s, jump rise 57 px (every jump), apex 0.20 s, 0.47–0.52 s from take-off to landing on the same height. A block of 48 px can be jumped on (57), one of 96 px cannot. In a shaft he falls up to 600 px/s. Controls normal.

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R32-3-1** | **Shaft 1 opens** | Nib centre x ≤ **1174** (1174–1175 in 6 lives, 1180 in one with a sprite-pose error); floor (6) or jump (1). = 62 px before the tile's right side | no delay seen. Left edge **fixed** at 1064, right edge runs **right, towards Nib**, 1064 → 1112, constant **≈ 300 px/s** (fits 290–303), **0.16 s**. Stays open all life. All depths open together. Nib walking reaches the edge after the opening is complete, so it can be seen: he simply has to jump | starts 6.986, 11.365, 19.403, 30.177, 34.372, 38.382, 44.612 |
| **R32-3-2** | **Block 2 jumps up** | Nib centre x ≤ **935** (934–937, 7 of 7); floor or jump. Standing still at 936 for 0.4 s (13.04–13.44) did **not** start it | no delay. 48 × 48 block rises out of tile 11, top 480 → **432** (**48 px**), 300 px/s (295–302), **0.16 s**; stays for the rest of the life. Solid: stops a walking Nib at x ≈ 884, i.e. ON tile 12 | starts 8.576, 13.455, 20.673, 31.517, 35.477, 39.638, 45.602 |
| **R32-3-3** | **Shaft 2 opens under him** | **time: 0.25 s after block 2 starts** (0.227–0.249, 7 of 7; mean 0.242; = 0.09 s after the block has stopped). NOT his x: he was anywhere from 880 to 970, standing, walking back or in the air | as R32-3-1: left edge fixed at 872, right edge 872 → 920 to the right, ≈ 300 px/s, 0.16 s, stays. So from the trigger to a complete hole: **0.41 s** | starts 8.825, 13.688, 20.921, 31.744, 35.724, 39.887, 45.846 |
| **R32-3-4** | **Block 3 flies up twice as high** | Nib centre x ≤ **743** (741–746, 4 of 4) | no delay. Block rises out of tile 7: top 480 → **384** (**96 px**), 300 px/s, **0.32 s**. From half way it hangs free (48 px thick; the floor below it is whole at 480). Too high for a jump from the floor: hitting its side he drops down beside it into shaft 3 (life 6) | starts 16.077, 23.479, 41.422, 47.673 |
| **R32-3-5** | **Shaft 3 opens** | **time: 0.25 s after block 3 starts** (0.237–0.252, 4 of 4), Nib at 681–741 | left edge fixed at 680, right edge 680 → 728, 300 px/s, 0.16 s, stays. Block 3 is still rising then (0.07 s to go) | starts 16.328, 23.730, 41.659, 47.925 |
| **R32-3-6** | **Block 3 comes down again** | **time: 0.75 s after block 3 starts** (0.738, 0.752, 0.752, 0.752) = held 0.43 s at the top; also when Nib is dead | falls 48 px (half way), constant 300 px/s, **0.16 s**, rests on tile 7, top 432, and stays: now a normal step like block 2. From trigger to rest **0.91 s** | starts 16.828, 24.230, 42.160, 48.425 |
| **R32-3-7** | **Block 3 carries Nib** | he lands on it while it rises (1 of 1) | lifts him with it, no harm. Feet 417 → 403 → 394 → 386 with the top at 414 → 406 → 394 → 386; as it stopped he went ≈ 10 px higher (feet 374) without a Jump press while leaving to the right | 47.89–48.09 |
| **R32-3-8** | **Shaft 4 opens** | Nib centre x ≤ **597** (597, 597; standing at 599 for 0.5 s did not start it, 25.95–26.40); once from the floor, once still in the air coming down from block 3 | no block, no delay. Left edge fixed at 488, right edge 488 → 536, 300 px/s (298, 311), 0.16 s, stays | starts 26.423, 50.117 |
| **R32-3-9** | **The door goes up on a spiked block** | Nib centre x ≤ **454** (452, 455; 2 of 2), floor or landing | no delay. The door and the 48 px block under it rise **48 px** together, 300 px/s (295, 309), **0.16 s**, stay up. The block's right face has four spikes, tips 16 px in front (x 408); they come up with it (nothing seen before) | starts 28.197, 52.977 |
| **R32-3-10** | **The door still works up there** | touch | Nib jumps over the spikes into the grey (feet 417 at x 399) and is taken in. Then the usual closing of the door (54.77–54.98), only the spiked block is left; transition 55.70 | 54.01–55.7 |
| **R32-3-11** | **What kills** | the shafts: at the lower edge of the picture; the spikes: touch | shaft: burst when he leaves the picture at y 720, 0.45–0.6 s after losing the ground. Spikes: burst with his centre at 411–419 (body side at the tips 408) | shafts 9.53, 17.05, 32.49, 36.38, 42.40; spikes 28.36 |
| **R32-3-12** | **Everything once per life; reset on death** | — | walking over 935, 743, 597 a second time starts nothing. After a death all shafts closed, blocks away, door down; Nib back 1.35–1.7 s after the burst | second passes 21.3 / 46.87 (935), 25.25 / 49.5 (743), 27.6 / 52.0 (597); resets 10.58, 18.48, 29.65, ≤ 33.69, ≤ 37.73, ≤ 43.61 |

Losing the ground: he still stands when the shaft's right edge is 10–14 px right of his centre and falls when it is 16–19 px past it (4 lives); so his foot half-width is ≈ 14–15 px. The opening does not carry him along.

Clock of place 2 (block 2 starts = 0): top reached 0.16, shaft starts 0.25, shaft complete 0.41.
Clock of place 3 (block 3 starts = 0): passes 48 px at 0.16, shaft starts 0.25, block at 96 px 0.32, shaft complete 0.41, block falls 0.75, rests 0.91.

### Attempts

| # | Nib back | Death | Killed by | How far (Nib x) and how |
|---|---|---|---|---|
| 1 | start ≈ 5.9 | 9.53 | shaft 2 | jumps shaft 1, lands in front of block 2 and stands at 893 on tile 12; it opens under him |
| 2 | 10.88 | 17.05 | shaft 3 | jumps on block 2 while it rises (13.77), goes back, over it again (15.1); stands at 713 on tile 8 before block 3 |
| 3 | 18.75 | 28.36 | door spikes | stops short at 918, takes block 2; at 743 jumps and turns back to 767–816, waits until block 3 is down, over it; tests shaft 4 and goes back; over it, lands at 450 and walks on into the spikes |
| 4 | 29.95 | 32.49 | shaft 2 | lands at 901 on tile 12 |
| 5 | 33.99 | 36.38 | shaft 2 | lands at 884 against block 2; presses Jump only when already falling |
| 6 | 38.00 | 42.40 | shaft 3 | turns back in the air from 930 to 979 (good); at 743 jumps with Left held against the side of block 3 (x 693), slides down into shaft 3 |
| 7 | 43.88 | **clear 54.22** | — | see below |

Deaths by place: shaft 1: 0, shaft 2: 3, shaft 3: 2, shaft 4: 0, door spikes: 1.

### Winning route (life 7; button lights ± 0.03 s)

1. Left from 44.25. Jump **44.82** (x ≈ 1128, the shaft already complete) over shaft 1, lands at ≈ 1020 (45.27).
2. Jump **45.45** (x ≈ 975), crosses 935 in the air (block 2 starts 45.60), lets Left go and holds **Right 45.82–46.15**: lands at 927 while shaft 2 is opening (starts 45.846), walks to 999 and waits.
3. Left from 46.62, jump **46.89** (x ≈ 933) over shaft 2 on to block 2 (feet 432 at 47.19), walks off its left side, lands at ≈ 770 (47.57).
4. Left still held, crosses 743 (block 3 starts 47.673), jump **47.72**: comes down on the rising block at 47.89 and is lifted. **Right 48.03–48.56**: off it to the right over shaft 3 (now open), lands at ≈ 765 (48.38), stands at 816 against block 2 until the block is down (rest 48.59).
5. Left from 49.29, jump **49.60** (x ≈ 723) over shaft 3 and on over block 3, crosses 597 in the air at 50.12 (shaft 4 opens), lands at 579 (50.20), stands at 570.
6. One trial jump at 51.00 with Right to come back (stands at 596), then Left 51.94, jump **52.07** (x ≈ 558) over shaft 4, lands at 479 (52.5), stops.
7. A short tap Left 52.90–52.97: crosses 454, the door goes up (52.977); he stands at 444, 36 px from the spike tips, waits 0.9 s.
8. Jump **54.01** + Left 54.04 over the spikes into the raised door, gone at 54.22–54.24.

Shortest safe idea: at places 2 and 3 cross the trigger, go back at once (0.25 s to the opening, 0.41 s to the full hole), wait (place 3: 0.91 s for the block to come down), then jump shaft + block. At place 2 jumping straight on to the rising block also works (life 2: jump at 13.44 from x 936, on the block at 13.77).

### Check by prediction

Model: triggers 1174 / 935 (934.5 used) / 743 / 597 / 454, 300 px/s, delays 0 / 0.25 / 0.75 s, lengths 48 / 96 px; the trigger moment taken only from Nib's track. Predicted against measured edge in EVERY steady frame of all 7 lives (≈ 1390 frames for each of the 7 edges).

| Edge | moving frames | median error px | largest error px |
|---|---|---|---|
| shaft 1 / 2 / 3 / 4 (right edge) | 33 / 31 / 18 / 10 | 1.1 / 1.9 / 2.2 / 0.4 | 5.6 / 8.1 / 8.3 / 1.1 |
| block 2 / block 3 (top) | 30 / 53 | 1.3 / 1.4 | 4.1 / 8.0 |
| door | 8 | 2.5 | 3.4 |

At rest: 0–0.6 px median. 8 px = 27 ms, less than one sample. The only larger differences are frames where Nib's black body covers the measuring row or column (9.21, 15.18, 16.75, 29.1–29.4, 32.15, 36.06–36.10, 42.08–42.11). No terrain movement without a rule was found.

### Observation versus inference

- Observed: every number in the tables; the delays of shafts 2 and 3 are fixed times (Nib's x at the start spread over 880–970 and 681–741).
- Inference: "one common trigger distance of ≈ 62 px" (62, 63, 63, 61, 62 for the five places; for places 2 and 3 measured to the right side of the BLOCK, not of the shaft). The true design value may be a trigger zone on his body side instead of the centre.
- Inference: the exact design delays 0.25 and 0.75 s (means 0.242 / 0.248 and 0.749).
- The shaft looks as if the 48 px tile were pushed right under the next tile; the material shows no texture, so "slides" and "is wiped away from left to right" cannot be told apart.

### UNKNOWN

- Whether block 3 (falling or rising) or block 2 hurts or squeezes a Nib who is under it or in its way: never seen. It never came down on him.
- What happens if he stays standing on block 3 while it hangs and comes down.
- Whether a run at full speed could pass place 3 to the left before the block is up (nobody tried; block 3 is at 48 px after 0.16 s, he needs 0.2 s to reach it).
- Whether the spikes of the door block kill from above, and what its left side does (never reached; 48 px of floor, tile 0, are behind it).
- Exact kill boxes. Sound cues: the recording has no sound.

---

## S4 (four shafts in the ground and a jump that throws Nib out of the picture: he may jump only under something solid) — cleared by the owner (recording `b07_l32_c02`)

Owner's play, recorded passively. Times are seconds of c02 (run `l32s4`, end `l32s4b`). Stage visible 57.70 (devil's teeth open 57.5–57.7), first input 59.80, in the door **195.89**.
**17 lives, 16 deaths, 1 clear.** Clearing life 185.37 → 195.89 = **10.5 s** (from the first input 10.0 s). The Skip button was offered from 73.6 on and not used.
Positions are screen px (± 3 px); play px = screen px − 160. Samples ≈ 33 ms apart. Recording holes ≥ 0.1 s: 60.606 (0.20), 75.73 (0.10), 91.53 (0.30), 123.43 (0.30), 139.33 (0.12), 155.08 (0.12), 170.80 (0.17), 186.57 (0.13), 197.0 (0.47).

**Summary.** An open room without a ceiling, a flat ground cut by four shafts, two hanging blocks, a square crate, the door at the far right. **Nib's jump is not the usual one: it starts at ≈ 1780 px/s
(usual ≈ 500) and carries him out through the top of the picture, which kills him (10 of 16 deaths).** He can jump only where something solid is above his head. So every shaft has its own way:
shaft 1 closes by itself if he waits; shaft 2 is jumped under the first hanging block; the second hanging block is only a picture (he flies through it) and the crate must be **pushed** into shaft 3;
shaft 3 is jumped trusting a ceiling nobody can see until his head reaches it; then a pillar shoots up behind him and pushes him to shaft 4, where he must not jump: he lets himself fall,
an unseen floor catches him, waits and lifts him to the door.

### Geometry (px)

Everything sits on a 48 px grid with its first line at x ≈ 152 (column n starts at 152 + 48 n) and y = 0.

| Element | x | y | Notes |
|---|---|---|---|
| Ground top | 160–1440 | **480** | solid to the bottom of the picture, no walls at the picture edges, no ceiling |
| **Shaft 1** | **391–440** (48) | open to the bottom | closes (R32-4-3) |
| **Shaft 2** | **583–631** (48) | open | never changes |
| **Shaft 3** | **920–1017** (97) | open | never changes |
| **Shaft 4** | **1209–1257** (48) | looks open; unseen floor in it, top **577** (97 below the ground), 577–625 | R32-4-8 |
| Hanging block A | 537–631 | 289–334 (≈ 288–336) | solid, visible from the start, never moves; reaches over shaft 2 |
| Hanging block B | 777–871 | 289–334 | looks the same as A, **not solid** (R32-4-4) |
| Crate | 826–871 | 431–480 | 48 × 48, can be pushed |
| Hidden ceiling C | **871–1014** (3 columns) | **191–240** | unseen until his head comes near (R32-4-6) |
| Pillar (hidden in the ground) | 1017–1063 | rises from 480 to top **337** (143 high) | R32-4-7 |
| Door | 1357–1394 (grey part) | 437–480 | normal door, never moves |
| Spawn | centre 224 | feet 480 | Nib 14–29 wide, 40 high standing, 31–34 in the air |

```
y 191                                                          (hidden C   )
y 240                                                          (  871-1014 )
y 289            [  A solid  ]          [ B fake   ]
y 334            [ 537 - 631 ]          [777 - 871 ]                   337 (pillar)
y 431                                      [crate]                         (      )
y 480  N                                   [ 826 ]                         (1017- )                    [door]
     =========|   |==========|   |==================|          |===========( 1063 )==========|   |================
     160    391   440      583   631               920        1017                         1209  1257           1440
              shaft 1        shaft 2                  shaft 3                                 shaft 4: hidden floor, top 577
x of the triggers:  336 (timer of shaft 1)                                        1100 (pillar)
```

### Rules

| Id | Rule | Trigger | Behaviour | Evidence |
|---|---|---|---|---|
| R32-4-1 | **Super jump** in the whole stage | Jump on the ground | Start speed ≈ 1780 px/s up, gravity ≈ 2360 px/s², so ≈ 670 px rise if nothing stops him. Hold time does not matter (0.07 s in life 8: same flight). From 480 his feet pass 446 / 389 / 334 / 283 / 234 / 186 / 143 / 103 / 66 at 33 ms steps. Sideways he moves ≈ 240 px/s as usual | 10 free flights (lives 1, 4, 6, 8–12, 14, 16) and 15 stopped by a block (A 11, C 4); one set of constants fits 9 free flights (70 samples), mean 3 px, max 10 px |
| R32-4-2 | **The top of the picture kills** | Nib completely above y 0, ≈ 0.31–0.33 s after the jump | scattering dots, new life usually ≈ 1.4–2.5 s later (3.8 s and 7 s once each; UNKNOWN why it differs) | 60.6, 72.2, 93.05, 110.43, 114.04, 120.12, 140.46, 143.76, 162.6, 178.42 |
| R32-4-3 | **Shaft 1 closes by itself** | Nib's centre passes **x ≈ 335** (between 330 and 336); then a clock of **1.47 s** (1.455–1.483 s counted from x 336, 14 lives) | the left bank's edge slides from 391 to 440 at **292 px/s** (283–303), 0.17 s; flush at 480, full depth, stays closed. Runs on wherever he is, also when he is already dead | life 11: stood at 330 for 2.4 s (123.7–126.1), nothing; then 335 at 126.09 → 127.55. Life 7: stood at 336, it closed. Dead or fallen Nib: lives 2, 3, 9, 12. Life 1 is 0.11 s late, after a 0.2 s hole in the recording |
| R32-4-4 | **Hanging block B is only a picture** | — | he goes straight through it, drawn in front of it; it does not change | 3 of 3: 92.80 (life 6), 110.20 (life 8), 119.89 (life 10) |
| R32-4-5 | **The crate is pushed** | Nib touches it on the ground (his centre ≈ 816) | moves with him at walking speed (≈ 240 px/s, no slowing), its left edge 10–16 px ahead of his centre; stops when he stops. When its left edge passes ≈ 920 it falls: gravity ≈ 1970 px/s², keeps some speed to the right until the far wall of shaft 3 (its left edge ≤ 966), and falls out at the bottom. It never fills the shaft | 7 crate falls (lives 6, 7, 11, 14–17: 90.35, 102.80, 138.00, 156.51, 169.91, 176.94, 191.00) |
| R32-4-6 | **Hidden ceiling C** | Nib's head comes within ≈ 25 px of its underside (y 240) while he is at x 947–964; not his x, not a time | from one frame to the next a solid block 871–1014 × 191–240; stops his jump (feet 274 = head at 240), he falls from there; stays visible for the rest of the life | 138.166, 156.697, 177.147, 191.146. Last frame before it: feet 309–343, first frame with it: 274–294 |
| R32-4-7a | **Pillar comes up behind him** | centre passes **x ≈ 1100** on the ground (at once, ± 0.02 s) | 1017–1063 rises 480 → 337 at **598 px/s**, 0.24 s | 138.77, 161.11, 177.70, 191.78 (4 lives). Life 14 walked about between 1027 and 1099 for 4 s before: nothing |
| R32-4-7b | **Pillar pushes to the right** | clock: **0.49 s** after the start of the rise (0.480–0.506) | the pillar slides 143 px to 1160–1209 at **146 px/s** (0.98 s) and stops flush with shaft 4. It does not hurt: Nib is pushed along (his centre 7–14 px in front), also against held Left. Slower than he walks. Runs on after his death | 139.27, 161.60, 178.21, 192.26 |
| R32-4-8 | **Hidden floor in shaft 4, a lift** | he falls on it: feet at 577 (193.55). Then a clock of **1.46 s** | a 48 × 48 block 1209–1257 × 577–625 is seen from the moment he stands on it; at 195.00 it rises 97 px at **302 px/s** (0.32 s) with him to 480, closes shaft 4 and stays | 1 life only (17): 193.556–195.326 |
| R32-4-9 | The left picture edge kills | walking off it (last seen centre 167) | dots at the left edge | 1 life: 69.78 |

R32-4-3 and R32-4-8 use the same numbers (≈ 1.46 s wait, ≈ 300 px/s); probably one kind of moving block.

**Nib in this stage:** walk 239–244 px/s as usual, a short glide of 5–20 px after Right is released; controls normal. Falling speeds up like the usual jump and is capped at ≈ **600 px/s**.
Jump under A (feet stop at 371): in the air ≈ 0.37 s, **≈ 88 px** far at full walk. Jump under C (feet stop at 274): ≈ 0.60 s, **≈ 145 px** far. A usual jump (57 px high, ≈ 105 px far) does not exist here.

### Safe places

- 336–384 before shaft 1 (waited there in 11 lives). Between the shafts everything is safe while he does not jump. Nothing ever hunts him left of 1100 (life 11 pushed the crate to the edge of shaft 3, walked back to 659 and stood about for 7 s).
- Jump over shaft 2: take-offs at x **551–585** landed on the far side (9 of 9 lives, at 641–679); 532 was too early (life 13: rim missed by a few px). Between 532 and 551 and beyond 585: UNKNOWN (by distance the limit should be ≈ 540).
- Jump over shaft 3: take-offs at x **≈ 914 / 921 / 926 / 934** landed at 1059–1079 (4 of 4). The bank ends at 920; Nib walks on until his centre is ≈ 10–14 px past an edge before he drops, so 934 still counted as ground. Jump pressed ≈ 0.1 s later (956, life 15) did nothing.
- Shaft 4 is safe to fall into (1 of 1).

### All attempts

| Life | First seen | Death | Killed by | How far |
|---|---|---|---|---|
| 1 | 57.75 | ≈ 60.65 | top: jumps at the edge of shaft 1 (x 382) | 427 |
| 2 | 62.16 | 64.75 | walks into shaft 1 | 430 |
| 3 | 66.87 | 69.78 | walks back and off the left picture edge | 379 |
| 4 | 71.25 | 72.2 | top: jumps at 298 | 361 |
| 5 | 73.89 | 78.72 | waits, shaft 1 closes; short jump under A on the spot (x 574–581), then walks into shaft 2 | 626 |
| 6 | 80.34 | 93.05 | over shaft 2; pushes the crate into shaft 3 in short steps; goes back, jumps at 805 under B: through it, top | 913 |
| 7 | 96.81 | 103.35 | pushes the crate on and falls into shaft 3 behind it | 986 |
| 8 | 104.73 | 110.43 | jumps on the spot at 814 (crate) under B: through it, top | 816 |
| 9 | 112.90 | 114.04 | top: jumps at 380, shaft 1 | 447 |
| 10 | 115.55 | 120.12 | jumps at 802 (to get over the crate, under B): top | 821 |
| 11 | 122.03 | 140.46 | first to find ceiling C and the pillar; pushed to 1206, jumps: top | 1259 |
| 12 | 142.36 | 143.76 | top: jumps at 386, shaft 1 | 451 |
| 13 | 145.30 | 149.46 | jumps shaft 2 too early (533), hits the far wall, falls | 624 |
| 14 | 150.98 | 162.60 | over shaft 3, waits, pillar; jumps left at 1178 to get over the pillar: top | 1184 |
| 15 | 164.75 | 170.45 | falls into shaft 3 behind the crate (Jump pressed in the air does nothing) | 994 |
| 16 | 171.80 | 178.42 | walks on without stopping, jumps at 1209 over shaft 4: top | 1266 |
| **17** | 185.37 | **cleared 195.89** | — | door |

Totals: top of the picture 10 (shaft 1: 4, B / crate: 3, pillar / shaft 4: 3), shaft 1: 1, shaft 2: 2, shaft 3: 2, left edge 1.

### Winning route (life 17)

| Time | Input | Nib x | What happens |
|---|---|---|---|
| 185.90–186.14, 186.57–186.70 | Right | 224 → 341 | past 335 at 186.72; stands at 341 |
| 186.70–188.68 | nothing | 341 | shaft 1 closes 188.20–188.37 |
| 188.676 | Right held | 347 → 559 | walks over shaft 1 |
| 189.53 | Jump (Right held) | 557 | head on A at 189.61, over shaft 2, lands 189.91 at 647 |
| – 191.0 | Right held | 647 → 914 | pushes the crate from 190.61; it drops at ≈ 191.00 |
| 191.00–191.25 | Jump (Right held) | 914 | hidden ceiling C at 191.146, lands 191.617 at 1061 |
| 191.784 | Right released | 1101 | pillar rises at once |
| 192.12–192.22 | Left | 1104 → 1076 | meets the pillar |
| 192.26–193.24 | (Left held 192.69–193.19) | 1076 → 1219 | pushed along by the pillar |
| 193.32–193.52 | Right | 1221 → 1247 | walks into shaft 4, caught at 577 (193.55) |
| 193.55–195.00 | nothing | 1247 | waits; lift 195.00–195.33 |
| 195.06–195.50, 195.66–195.89 | Right | 1247 → 1347 | into the door 195.89 |

### How it ended

He **entered the door**, the stage was not left with Skip: at 195.894 Nib is gone from the ground, the door shows his grey shape behind closing teeth, the picture shakes to ≈ 196.3, the door sinks into the ground
196.43–196.60, the empty room stands to 197.80, then black and the advertisement (to 217.2). Then the same empty room without a door (217.2–218.4), the game's "AD-FREE!" window (218.7–220.4), the devil transition 220.8, S5 at 222.8.

### Check by prediction

One set of constants for all lives (start = the trigger place crossed by Nib's centre), compared with every frame:

| Claim | Samples | Mean error | Max error |
|---|---|---|---|
| Shaft 1: x 335 + 1.467 s, 292 px/s (lives 2–17) | 191 | 1.0 px | 8 px (15 px in one frame at the reset of life 4) |
| Pillar rise: x 1100 + 0 s, 598 px/s | 53 | 2.4 px | 8 px (= 0.013 s) |
| Pillar slide: + 0.494 s, 146.5 px/s | 447 | 0.3 px | 3.5 px |
| Free jump: 1780 px/s, 2360 px/s² | 70 | 3.0 px | 10.5 px |
| Lift: constants from the same life, so only a fit | 74 | 0.1 px | 0.9 px |

### Observation versus inference

- **Solid:** shaft 1 as "place, then clock": he stood at 336–384 for different times or was already dead, the delay stayed 1.455–1.483 s; standing at 330 for 2.4 s did not start it.
- **Solid:** B lets him through, A stops him (11 of 11). Both look the same.
- **Solid:** the pillar pushes and does not kill.
- **Inference:** the triggers use Nib's centre. If they use his front edge, add ≈ 7–10 px. That 335 and 1100 are zones on the ground and not whole columns: he always was on the ground there.
- **Inference:** C and the floor in shaft 4 are solid from the start and only drawn at the touch. "Made at the touch" looks the same. In life 6 he rose past C's left end (body right edge ≈ 860 at y 240) without touching it.
- **Inference:** the pillar's 0.49 s could also be "0.25 s after it is up".
- **Inference:** the lift's 1.46 s starts at his landing (only one life).
- **Inference:** the jump is changed for the whole stage and not a jump pad: it was the same at eight different places, x 298–1209.

**UNKNOWN**

- Whether shaft 1 can be crossed before it closes (no solid block above it, nobody did).
- Whether crate falls or pillar slides hurt a Nib under / inside them; whether he can stand on the crate, or push it to the left (never tried).
- Whether C exists while the crate is still on the ground, and whether shaft 3 can be jumped without pushing the crate in.
- Whether falling into shaft 4 before the pillar has come (he would have to walk there ahead of it, possible by speed) finds the same floor; whether the lift waits the same time then.
- Whether a jump from the hidden floor in shaft 4 throws him out too.
- What the right picture edge does (never reached). Why the time from death to the new life differs (it may be his tap).
- Exact kill line at the top and at the left edge. Sound cues: the recording has no sound.

---

## S5 (a solid staircase comes apart into eight pillars that wear away to nothing; a button in the wall behind him brings back only half of them; one pillar jumps up in his face, the last one drops and a block becomes a lift) — cleared by the owner (recording `b07_l32_c02`, `b07_l32_c03`)

Nib starts at the bottom right of a solid staircase that climbs to the door at the top left. As he passes the first step, all eight steps come apart at the same moment into pillars that get narrower at a constant
rate and are gone 2.5 s later, faster than he can climb. **The narrowing is a pure clock: it does not depend on where he stands or what he holds.** 2.2 s after the start a button comes out of the right wall, behind
him at the start. He has to turn round and press it with a jump; the pillars then grow, but only to half width (48 px pillars, 48 px gaps), and stay so. On the way up pillar 5 jumps one step up in his face
the first time he jumps at it, and the last pillar before the door drops away when he jumps at it. He must let himself fall back to the right, down the shaft: a block slides out of the wall under him and lifts him to the door.

Owner's play, recorded passively. Times are seconds of the source chunk. c03 time = c02 time − 241.255; **1.37 s are not recorded** between the chunks (c02 239.969 → c03 0.081). Stage visible from c02 ≈ 223.0, first input
c02 **228.49**. In the door c03 **91.55**. **7 lives, 6 deaths, 1 clear.** Clearing life c03 70.70 → 91.55 = **20.9 s**.
Positions are screen px (± 3 px); play px = screen px − 160. Samples ≈ 33 ms apart. "t0" = moment the steps come apart. Recording holes over 0.1 s: c02 229.96 (0.25); c03 42.78 (0.15), 92.93 (0.35).

### Geometry (px)

| Element | x | y | Notes |
|---|---|---|---|
| Ground | 1111–1351 | top 529 | never changes; its left edge is the end of the last gap |
| Right wall | from 1351 | whole height | holds the button |
| Left wall | to 343 | top 143 at x 303–343 | never changes; the door stands on this ledge |
| Door | grey 317–351 with frame, on the ledge | 103–143 | opening ends at the ledge's edge; normal door, never moves |
| Spawn | centre 1327 (drops in at 1331) | feet 529 | Nib ≈ 14–20 wide, 40 high in the capture |
| Step / pillar **P1 … P8** (left to right) | full: 343 + 96·(n−1) … + 96; centres **391, 487, 583, 679, 775, 871, 967, 1063** | tops **143, 191, 240, 289, 336, 383, 431, 480** (48 px per step) | reach down out of the picture; he climbs P8 → P1 |
| Pillars at half width | centre ± 24: P1 367–415, P2 463–511, … P8 1039–1087 | same tops | 48 px pillar, 48 px gap |
| Button | 1334–1351 when out (17 px), 1346–1351 when pressed (5 px) | 443–467, centre 455 | terrain colour; not to be seen before t0 + 2.24 s |
| Lift block | rests at 415–463 | 529–577 below, 143–191 on top | 48 × 48, terrain colour; hidden in the left wall before |

```
y 143 [door]__P1__                                                      full staircase; P1..P8 each 96 wide
y 191  343  |    |__P2__
y 240       |    |      |__P3__
y 289                          |__P4__
y 336                                 |__P5__        <- jumps up to 288 once
y 383                                        |__P6__
y 431                                               |__P7__
y 455                                                      |              (button) |1351
y 480                                                      |__P8__                 |
y 529                                                             |__ground______N_|
x      343  439    535    631    727    823    919   1015   1111           1327

half width:  wall|343  367[P1]415   463[P2]511   559[P3]607 ...  1039[P8]1087  1111|ground
after P1:    wall|343   <- 72 ->  415[lift]463[P2]511
```

**Nib in this stage:** walks 244 px/s; the jump rises 57–58 px (head 489 → 431), ≈ 0.47 s in the air on the flat; falls at most 600 px/s. Controls normal. No difference from the usual Nib. Step height 48 leaves only
≈ 9 px of spare height in every jump.

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R32-5-1** | **The staircase comes apart** | Nib centre x ≤ ≈ **1028** (1023–1029 at t0, 6 of 6 recorded starts and c02 229.73 too = 7 of 7; still solid at 1031–1036 and higher). Always in the air, on the jump from P8 to P7. Not a time: he stood 5 s at the spawn in life 1 and was on P8 (x 1073) and back on the ground in life 4 with nothing happening | no delay seen. **All eight pillars narrow together, from both sides, towards their own centres.** Gap = **38.1 px/s × (t − t0)** (each edge 19 px/s), constant; 96 px = **gone after 2.5 s**. Tops do not move. Walls and ground stay | t0 = c02 229.730, 236.611; c03 4.948, 20.602, 34.042, 61.656, 72.286. Slopes 38.06–38.43 |
| **R32-5-2** | **Nothing he does changes the narrowing** | — | same slope while he runs left (life 1), runs right (lives 3–7), or stands (c02 238.2–239.1) | errors in "Predictions" |
| **R32-5-3** | **The button comes out of the right wall** | time: first pixel at t0 + **2.24 s** (2.234–2.259, 5 of 5 where it is not hidden by Nib) | 17 px out within ≈ 0.07 s, y 443–467. Stays out; also when all pillars are gone | c02 231.983, 238.870; c03 7.186, 36.276, 74.538 |
| **R32-5-4** | **Pressing it brings back half** | Nib touches the button; it works from t0 + ≈ **2.18 s** (lives 4 and 6: he hung in the air at the wall already). It takes a **jump**: he stood under it at x 1316 for 0.7 s with it out and nothing happened (life 3), and it went off as he left the ground. It also went off with his centre at 1299 in the air (life 7), so its touch area is larger than the 17 px seen | the narrowing stops at once and the gap goes back to **48 px in 1.5 s** (1.46–1.51, 5 of 5) from whatever it was (≈ 82–96), constant speed, so 23–32 px/s. Button goes back to 5 px. The pillars stay **48 px wide for the rest of the life**; no second narrowing (up to 21 s seen) | c03 7.949, 22.787, 36.294, 63.836, 74.604; end of growth c03 0.3, 9.456, 24.245, 37.805, 65.305, 76.118 |
| **R32-5-4b** | **A second press does nothing** | he jumped again at the same place: during the growth (life 4 c03 23.3, life 5 c03 36.6 and 37.1) and 2 s after it had ended (life 3 c03 11.5, x 1316, where the first press worked) | no change of the pillars | as left |
| **R32-5-5** | **Also when all is gone** | pressed at t0 + 3.0 s (life 3); life 2 after ≈ t0 + 3.4 s (press in the recording hole) | same growth from nothing: thin sticks first | c03 7.95–9.46; 0.08–0.3 |
| **R32-5-6** | **P5 jumps up in his face** | half-width state; Nib centre x ≤ ≈ **861** (833–861) **and feet above y ≈ 363** (361–363, 3 of 3) = ≈ 0.04 s after he jumps off P6, to the left or straight up. Not when he stands on P6 (x 844–870) nor when he comes down on it at x 870–904, feet 369–374 | top 336 → **288 (48 px) at 300 px/s, 0.16 s**; holds ≈ **0.19 s**; back down at 300 px/s, 0.16 s; ≈ 0.51 s in all. Its right side (x 799) is then a wall: he hangs at x 813 and drops into the gap P5 / P6. **Once per life** (next jump: no move, 2 of 2). Did not happen in life 1, where he crossed during the narrowing | c03 29.911 (kills), 43.308, 81.823; no move at c03 44.41, 82.99; c02 230.41 |
| **R32-5-7** | **P1 drops** | half-width state; Nib centre x ≤ ≈ **434** in the air (started at 430 and 433; not yet at 436, 436; a jump that turned round at 437, c03 87.24, set off nothing) | no delay seen; the whole pillar falls at constant **600 px/s**, the same as Nib's own fastest fall, out of the picture. He can never land on it | c03 54.286, 88.806 (2 of 2) |
| **R32-5-8** | **The lift block slides in** | time: ≈ **0.5 s** after P1 starts (seen from 0.54 s on) | a 48 × 48 block comes out of the left wall at y 529–577, moves right at **≈ 450 px/s**, stops at x **415–463** against P2, 0.77 s after P1 started. Passes in front of the falling P1 | c03 54.90–55.07; 89.34–89.57 |
| **R32-5-9** | **The lift goes up** | time: **1.00 s** after P1 starts (1.00, 0.996); with or without Nib on it | up at **300 px/s**, 386 px in **1.29 s**, to top **143** (height of the door's ledge); stays there (≥ 2.8 s seen). Solid, carries him. Leaves a 72 px gap to the ledge | c03 55.287–56.57 (Nib dead); 89.802–91.09 |

Trap logic of the end: the jump P2 → P1 is the same as the seven before. When P1 drops, holding Left takes him to the left wall (x 356), where the shaft stays open to the bottom: death (life 5). Steering **right**, against
P2 (x 454), puts him over the block's place; it arrives in the very moment he gets there (feet at 529 at c03 89.56, block at rest 89.57).

### Predictions checked against the frames

| Claim | Samples | Mean error | Largest |
|---|---|---|---|
| Gap = 38.0 px/s × time since he crossed x 1030 (7 lives) | 511 | 0.8 px | 2.9 px |
| Growth to 48 px in 1.5 s from the press (5 lives) | 373 | 0.9 px | 3.8 px |
| P5: up 0.16 s, top until 0.35 s, down 0.16 s (3 times) | 53 | 1.0 px | 5.1 px |
| P1: 143 + 600 px/s × time (2 times) | 27 | 0.8 px | 2.2 px |
| Block's left edge: 295 + 450 px/s from 0.5 s, stop at 415 (2 times) | 16 | 2.1 px | 3.8 px |
| Block's top: 529 − 300 px/s from 0.998 s, stop at 143 (2 times) | 95 | 1.1 px | 4.9 px |

### All attempts

| # | Spawn | End | Killed by | How far, what he did |
|---|---|---|---|---|
| 1 | c02 223.0 | falls from 232.3, dead ≈ 233.4 | the narrowing (R32-5-1) | runs all the way without stopping; last jump from P2 at 232.05; at 232.2, x 420, the pillars are gone; reaches the left wall at x 356 with his feet at 209, 66 px too low |
| 2 | c02 235.06 | c03 1.64 | gap P7 / P8 | turned round at P7, waited for the narrowing to end, pressed the button in the recording hole; let go of Left too early in the jump to P7, falls at x 1030 |
| 3 | c03 3.38 | 15.77 | gap P6 / P7 | button pressed 7.95; on P7 a tap Left too long, walks off its left edge, x 936 |
| 4 | c03 17.28 | 30.9 | **P5 jumping up** (R32-5-6) | button 22.79; at P6 jumps, stopped at x 813 by P5, falls |
| 5 | c03 32.34 | 55.44 | **P1 dropping** (R32-5-7) | button 36.29; baits P5 at 43.31 and goes back to P6, passes at 44.4; P1 drops 54.286, holds Left, falls along the left wall, the block goes up without him |
| 6 | c03 59.75 | 69.46 | gap P6 / P7 | button 63.84; jumps straight up from P7 and presses Left only near the top: too short, x 909 |
| **7** | c03 71.00 | **cleared 91.55** | — | below |

Totals: own jump or step too short / too long 3, narrowing 1, P5 1, P1 1.

### Winning route (life 7, c03)

| Time | Input | Nib x | What happens |
|---|---|---|---|
| 70.70–72.33 | Left, jumps | 1327 → 1019 | up on P8, jump towards P7; 72.286 the staircase comes apart |
| 72.50–73.84 | Right | 1013 → 1343 | turns round in the air, back to the ground and to the wall |
| 73.77, 74.00, 74.40 | Jump, Jump, Jump | 1321, 1343, 1301 | the first two jumps at the wall come too early (t0 + 1.5 and 1.7 s: no button yet); in the third, 74.604, x 1299, the button goes off (gap 88) |
| 74.9–77.1 | Right, then small steps Left | → 1179 | waits; 76.118 the pillars have their 48 px |
| 77.15 | Left + Jump | 1164 → 1076 | on P8 (landed 77.5) |
| 78.58 | Jump + Left | 1053 → 964 | on P7 |
| 80.09 | Left + Jump | 949 → 844 | on P6 |
| 81.79–81.99 | Left + Jump, then **Right** 82.06–82.22 | 841 → 813 → 864 | **bait:** P5 jumps up, he hangs at its side, goes back to P6 |
| 82.99 | Left + Jump | 856 → 764 | on P5, which stays down now |
| 83.76, 84.50, 85.40 | Jump + Left | → 679, → 576, → 484 | on P4, P3, P2 |
| 87.04–87.40 | Left + Jump, then Right | 476 → 437 → 484 | turns round 3 px before the trigger of P1; back on P2; nothing happens |
| 88.54–88.77 | Jump, Left | 481 → 436 | 88.806 P1 drops |
| 88.94–89.04, 89.38–89.58 | **Right** | 426 → 454 | falls along the side of P2, 89.57 lands on the block that has just arrived |
| 89.80–91.05 | nothing | 454 | rides up |
| 91.05 | Left | 450 → 416 | walks on the block (its rise ends 91.09) |
| 91.18–91.6 | Left + Jump | 416 → 336 | over the 72 px gap to the ledge; **in the door 91.55** |
| 91.65–92.3 | — | — | his shape in the door, the door closes; 93.4 the picture turns, then an advertisement (TikTok). He **entered the door; Skip was not used**, although it was on offer from life 5 on |

Safe rhythm: go left just past x 1028, turn round at once, be at the right wall 2.2 s after the start (needs ≈ 1.3 s), jump; wait 1.5 s; from then on there is no clock. One jump per pillar, one bait at P5, fall back to the right at P1.

### Observation versus inference

- **Observed:** all positions, speeds and times above; the independence from place and direction; both states of P5; the block going up without Nib; the button reached by a jump only.
- **Inferred:** the block starts at x 295–343 inside the wall (first seen when it is already partly out; the straight line back gives 0.50 s); "2.5 s" and "1.5 s" as the intended durations (fits: 2.50–2.52 and 1.46–1.51).
- **Inferred:** P5's condition as "x and height". "A jump off P6" fits the three cases just as well. Same for P1: "x ≤ 434" is the simplest rule for 2 starts and 3 non-starts.
- **Computed, not seen:** without the button the stage cannot be run through: from x 1028 to the ledge he needs ≈ 2.8 s, the pillars last 2.5 s (life 1, without a stop: 66 px too low).
- **Judged:** the button is meant to be found by looking back after the first death; it is outside of where he looks.

### UNKNOWN

- The button's exact touch area (reached from x 1299 in the air and at x 1316 / 1343 at the start of a jump; not by standing at 1316).
- Life 2: moment and way of the press (in the 1.37 s hole; the growth line puts it at ≈ c02 240.05).
- Whether P5 and P1 can move before the button is pressed: in life 1 he crossed P5's place during the narrowing without a move; at P1 the pillars vanished in the same 0.1 s.
- What stands on a pillar when it narrows (whether he slides off or falls at once): never seen; the pillars were gone while he was in the air.
- Whether P5 moves up again if he waits longer, or carries him when he stands on it; whether it kills by squeezing.
- Whether the button can come out at all before the first crossing of x 1028 (never seen).

