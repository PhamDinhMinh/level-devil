# Reference L40 — measured notes (Batch 10, owner's play, passive recording)

Status: **5 / 5 stages measured** (one agent per stage). Recorded 2026-12-24 on the office Mac, the owner played, Claude recorded passively; **all five stages cleared through the door, none with Skip.**
Captures: `~/qaplay-runs/batch10/` (`b10_play2_r01_c01` … `_c04`), on the office Mac only, not in git.
Units: about 33 ms between samples, screen px of the 1600 × 720 capture, play px = screen px − 160.

**The level's idea: several Nibs on one set of buttons.** One of them dies and all are gone; one of them in the door is enough.

| Stage | Nibs | Lives / deaths | Cleared |
|---|---|---|---|
| S1 | 4, one in each of four corridors | 10 / 9 | c01 116.49 |
| S2 | 4 in a row, 96 apart | 8 / 7 | c02 20.24 |
| S3 | 2, the left one walks the other way round | 9 / 8 | c02 133.22 |
| S4 | 6 on one point, each with its own speed, jump and fall | 32 / 30 (one end not recorded) | c04 126.2 |
| S5 | 5, one in each of five shafts | 7 / 6 | c04 224.31 |

---

## S1 (four corridors one above the other, four copies of Nib on the same buttons, one door in the third corridor): cleared by the owner through the door (recording `l40_s1`, cut from `b10_play2_r01_c01`)

Times are seconds of b10_play2_r01_c01. Room on screen at 28.17, first input 29.74. **10 lives, 9 deaths, 1 clear**, in the door at **116.49** (door shuts 117.1–117.3, black at 118.23, then an advertisement from 118.5). Clearing life 94.92 → 116.49 = 21.6 s.
Units: about 33 ms between samples, screen px of the 1600 × 720 capture (edges ± 1.5, Nib ± 3), play px = screen px − 160. "x" of a Nib = centre of mass of his black shape, "feet" = its lower edge. **C1–C4** = corridors from top to bottom, **N1–N4** = the Nib in each.
Recording holes > 0.09 s: 32.38–32.66 (reset) and 44.09–44.19 (plain running) during play; 117.81–118.01 and later after the clear. "Skip >>" on offer from 56.39 (after the 4th death); never used.

**In one breath:** he starts alone in the third corridor, in a pocket at the left; as soon as he walks out of it, three more Nibs come out of the wall in the other corridors and do exactly what he does. Only the one in the third corridor (N3) has to reach the door, but if any of the four dies all four are gone. Each trap sits in another corridor, so he has to watch the copy that is in danger, not himself: a row of teeth in front of N3 that hops 288 px further when he has jumped it; a row hanging in the **second** corridor for 1 s, just where he wants to jump the first one; four big saws that come from the right in the slabs, drive everybody back 280 px, wait, and go home; a block that meanwhile rises in the **fourth** corridor behind N4, holds him back and so puts him out of step with the others (N4 has to be jumped over it both ways); and a last row in the fourth corridor that N4 sets off himself.

### Geometry (screen px; play px in brackets)

| Element | x | y | Notes |
|---|---|---|---|
| C1 | 296–1352 (136–1192) | (1)–97 | ceiling just above the picture (seen when it shakes) |
| C2 | 296–1352 | 145–241 | |
| **C3** | **248**–1352 (88–1192) | 289–385 | 48 px longer at the left: the pocket he starts in |
| C4 | 296–1352 | 433–529 | |
| Slabs | whole width | 97–145, 241–289, 385–433, 529–577 | 48 thick, corridors 96 high, one storey = 144; no way between the corridors. Under the lowest slab open background, never used |
| Spawn N3 | 271 (111) | feet 385 | N1, N2, N4 have the same x, **hidden inside the wall** (248–296) |
| Door | 1304–1352 (1144–1192), centre 1328 | 334–385 | C3, against the right wall; real, never moves |
| **Teeth A** (floor C3) | **632–680** (472–520) | 369–385 | 3 teeth, 16 wide, 16 high, terrain colour (all rows) |
| **Teeth B** (floor C3) | **920–968** (760–808) | 369–385 | |
| **Teeth C** (ceiling C2) | **920–968** (760–808) | 145–161 | straight above B, one corridor higher |
| **Teeth D** (floor C4) | **1200–1248** (1040–1088) | 513–529 | |
| **Block** (C4) | **776–824** (616–664) | 481–529 | 48 × 48, terrain |
| **Saws**, four | centre 1400 → **896** (1240 → 736) | centres 121, 265, 409, 553 | round, about 100 across with its small teeth (71–171 …), terrain colour, in the middle of each slab: 26 px stick out into the corridor above **and** below. Between two saws ≈ 43 px are free |

```
        248 296                 632 680   776 824   896  920 968          1200 1248  1304 1352
C1       ##| N1 ->                                  (S)                                  |
 97     ===================================================================================
C2       ##| N2 ->                                  (S)  vCCv                            |
241     ===================================================================================
C3       |N3 ->     | 530       ^AA^    | 766       (S)  ^BB^        | 1120          [door]
385     ===================================================================================
C4       ##| N4 ->                       [block]    (S)              | 1178 (N4) ^DD^    |
529     ===================================================================================
                                               881 = line for CC     (S) = where the saws rest, one in every slab
```

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R40-1-1** | **Four Nibs, one set of buttons** | always | all walk, jump and slide the same in the same frame, x equal to within 1 px (N2: 1831 samples, median 0.0, max 1.0; N1 the same, larger figures only where the HUD covers him). Each is a body of its own: what stops one (the block) does not stop the others, and the difference then **stays** | all lives |
| **R40-1-1a** | The copies come out of the wall | N3 leaves the pocket, x > 296 | they are there from the start at the same x, but the wall 248–296 of C1, C2, C4 is drawn over them. They walk in it freely both ways (back in: 60.34). **In there they cannot jump:** N3 jumped in the pocket at 94.95 and came out at x 304 still 51 px up, N1, N2, N4 came out on the ground | 10 of 10 lives; no jump: life 10 only |
| **R40-1-2** | **One dies, all die** | death of any copy | he bursts; at once the other three freeze where they are (also in the air), the picture shakes, and **0.3–0.5 s** later they burst too, 0.03–0.15 s apart, in changing order | 9 of 9 deaths; first to die: N3 5×, N2 2×, N4 2× |
| **R40-1-3** | **Teeth A** come up in front of N3 | x ≈ **530** (528.2–532.4) going right | out within 1–2 frames (≤ 0.07 s), 100 px ahead of him; stay until R40-1-4 | 10 of 10 lives |
| **R40-1-4** | **A goes, B comes** | x ≈ **766** (764.6–766.8) going right, that is after he has jumped A | A sinks and B rises in the same 1–2 frames, 150 px ahead of him. B stays to the end of the life | 6 of 6 (35.01, 40.35, 45.80, 67.99, 92.95, 97.14) |
| **R40-1-5** | **Teeth C** hang down in C2 | x ≈ **881** (880.6–882) going right, on the ground or in a jump | out within 1–2 frames, stay **1.0 s** (0.97–1.00 between first and last frame, 6 times), then gone for good. Whoever jumps B at the usual place meanwhile hits them with N2's head | 35.51, 40.82, 47.37, 70.09, 93.42, 98.58. **Once**: later passes over 881 (49.71, 72.43, 100.62): nothing |
| **R40-1-6** | **Four saws come, wait, go back** | x ≈ **1120** (1116–1124) going right (jumping in lives 4 and 10, walking in life 7) | all four together from centre 1400 (inside the right wall; first seen 0.1 s after the line) to the left at **225 px/s** (224.5, 225.6, 226.3), stop at **896** after 504 px = 2.24 s, stand **1.15 s** (1.142, 1.147, 1.153), go back right at **450 px/s** (449.8, 448.9, 450.2) and are gone in the wall 1.12 s later (4.5 s in all). They pass over teeth B without effect | from 51.08, 74.35, 101.65. **Once**: later passes over 1120 (82.19, 113.7): nothing |
| **R40-1-7** | **The block rises in C4** | **1.4 s after the saws set off** (1.417, 1.395, 1.409), wherever he is (x 973, 907, 848). At that moment the saws are at 1085 | out of the floor to its full 48 px in ≈ 0.1 s, stays to the end of the life. Solid: N4 is held at x **836** when he comes from the right and at **767** from the left, the other three walk on. N4 gets over it with an ordinary jump (57 > 48), also from a standstill beside it, and can stand on it (48 px of headroom are enough) | 52.50, 75.74, 103.06 |
| **R40-1-8** | **Teeth D** come up in front of N4 | **N4's own** x ≈ **1178** (1175.7–1181.4) going right | out within 1–2 frames, 22 px ahead; stay | 82.56 (N4 1175→1184, N3 1207→1215) and 115.16 (N4 1176→1181, N3 1184→1189): only N4's x fits both |
| **R40-1-9** | All teeth and saws kill | touch | teeth: when his centre is about at the row's near edge (0–6 px beyond), on the floor or, for C, with the head at the ceiling | A 4×, B 1×, C 2×, saw 1×, D 1× |
| **R40-1-10** | **Only N3 has to reach the door** | N3 at x ≈ 1303 (1299–1307), on the ground | he is in the door, the others stop where they are (N1, N2 at 1307, N4 at 1301) and simply stand there until the picture changes | 116.49 |
| **R40-1-11** | Everything resets | death | room reset 1.0–3.0 s after the first burst (1.0, 1.5, 1.8, 3.0, 1.3, 1.2, 2.5, 1.2, 1.0), Nib 0.3 s later; the retry button is the player's, so the long ones are probably his | all |

Lines are places of N3 except R40-1-8 (before the block N1–N4 have the same x, so for A, B, C and the saws it cannot be told which of them counts). No trap gives a sign beforehand. C1 has no trap of its own.

**Windows (reckoned from the laws, except where a life is named).**
- B can be jumped only when C is gone: go over 881, come back (or stand still before 920), wait 1.0 s, jump. All three lives that got past B did so.
- Saws: from the line at 1120 he has 2.24 s to be left of them. N3 needs 1120 → 836 = 284 px = 1.2 s, with a jump over B on the way back (taken at 990–1005, landing 888–907). Slack ≈ 1 s.
- N4 cannot slip past the place of the block in time: 1120 → 764 takes 1.46 s, the block is up after 1.4 s. So he always ends at 836 with the saw coming; its edge at rest is 848 at the widest. Lives 7 and 10 jumped him over to the left (saw centre then 950 and 1030).
- Standing at 836 on the floor he should be just clear of the resting saw (≈ 4 px); nobody tried it.

### N4 out of step (N4 minus N3, px)

| | after the block, going left | after jumping it to the left | going right, held at 767 | after jumping it to the right, to the end |
|---|---|---|---|---|
| life 7 | 0 → +46 | +48 | +48 → −31 | **−31** |
| life 10 | 0 → +65 | +65 | +65 → −6 | **−6** |

The further N3 has walked on while N4 stands at the block, the further N4 is behind at the end, and the later D comes for N3.

### Nib's movement compared with the usual

| | measured | usual |
|---|---|---|
| walk | 242–246 px/s, both ways, all four | 244 |
| jump | head 346 → 291 = 55–57; ≈ 0.42 s, ≈ 105 px long at a run | 57 |
| after letting go | slides on ≈ 15 px in ≈ 0.12 s | the same as in L39 |
| corridor | 96 high: at the top of a jump his head is at the ceiling | |

Nothing odd in his own movement.

### Attempts

| # | Appears | First burst | Who, by what | How |
|---|---|---|---|---|
| 1 | 28.20 | 31.21 | N3, teeth A | runs into them |
| 2 | 32.6 | 35.67 | N3, teeth B | jumps A, runs into B |
| 3 | 37.48 | 40.99 | **N2, teeth C** | jumps B at 867; N2's head hits C at ≈ 920 |
| 4 | 43.09 | 53.43 | **N4, saw** | stops at 864, jumps short and turns back, waits for C to go, over B; saws; back over B; N4 held at 836; jumps there, but then presses **Right**: into the lower saw's edge at ≈ 858, 58 px up |
| 5 | 56.69 | 58.26 | N3, teeth A | jumps too early (471), runs into them |
| 6 | 59.8 | 63.44 | N3, teeth A | lets go at 631 and slides in |
| 7 | 64.91 | 82.69 | **N4, teeth D** | everything right up to the end, then N4 (31 behind) runs into D while N3 is at 1238, 65 px from the door |
| 8 | 85.50 | 89.24 | N3, teeth A | runs into them |
| 9 | 90.78 | 93.58 | **N2, teeth C** | as life 3 |
| **10** | 94.92 | — | **cleared 116.49** | below |

### Winning route (life 10)

| Time | Input | N3 x | What happens |
|---|---|---|---|
| 94.95–96.49 | a jump on the spot, then Right | 271 → 606 | A comes at 532 (96.16) |
| 96.49–96.88 | Right + Jump | 612 → 707 | over A |
| 96.88–97.50 | Right | 707 → 852 | A goes, B comes (97.14) |
| 97.48–97.95 | Jump, then Left | 852 → 872 → 804 | short jump and back: too early, C not set off |
| 98.25–99.18 | Right, Jump at 890, Left | 804 → **908** → 811 | **C comes at 98.58**, he turns back in the air |
| 99.18–100.32 | none | 811 | C goes at 99.55 |
| 100.35–101.12 | Right, Jump at 902 | 811 → 1002 | over B |
| 101.12–101.76 | Right, Jump at 1130 | 1002 → 1141 | **saws set off (101.65)** |
| 101.86–102.89 | Left, Jump at 988 | 1141 → 888 | back over B; block rises 103.06 |
| 102.89–104.03 | Left, Jump at 792 | 888 → 606 | N4 held at 836 from 103.10, jumps the block at 103.36, comes down left of it → 671 |
| 104.03–105.0 | none | 606 | saws at rest 103.88–105.03 |
| 105.00–106.60 | Right in short goes | 606 → 749 | saws go home (gone 106.13); N4 held at 767 from 105.95 |
| 107.60–108.15 | Right + Jump | 749 → 844 | N4 onto the block and down on its right (839) |
| 108.8–111.0 | Right in taps | 844 → 901 | up to B |
| 111.05–111.60 | Jump + Right | 901 → 1030 | over B, no C any more |
| 112.0–115.2 | Right in taps | 1039 → 1194 | past 1120: no saws; **D comes at 115.16**, N4 stands at 1187 |
| 116.06–116.49 | Right + Jump | 1194 → 1299 | N4 over D, N3 lands at the door and is in |

### Observation versus inference

- **Solid:** geometry; the copies move alike; one death ends all; all trap places, lines and times above; D belongs to N4's x; only N3 needs the door.
- **Checked by prediction:** N4's x from N3's steps alone, with a solid block 776–824 × 48: 653 samples in lives 7 and 10, median error 0.1–0.4 px, max 2.8 px. Saw centre from the moment N3 passes 1120, with 225 px/s, 1.15 s, 450 px/s: 339 samples in 3 lives, median 1.0–1.7 px, max 8 px. N2 against N3: max 1.0 px.
- **Inferred:** saw start at centre 1400 (it is in the wall; if it started nearer, the line would lie a little further right); the block's trigger is the time since the saws set off **or** the saws reaching 1085, the two cannot be told apart; the retry pauses; the windows.
- Reckoned, not tried: if N4 were left more than ≈ 125 px behind, N3 would be in the door before N4 reaches the line of D.

### UNKNOWN

- Which of the four copies sets off A, B, C, the saws (all had the same x then), and whether the lines work from right to left (A, B, C were always first passed going right).
- Whether the saws can be passed instead of run from (jumping between floor and ceiling saw: ≈ 43 px free, Nib 37 tall): nobody tried.
- Whether N4 survives beside the block at 836 while the saw stands at 896.
- What happens if N4 is on the block's place (764–836) when it rises, or on the block when the saw comes.
- Whether a short press gives a lower jump: all jumps seen reached full height.
- The exact killing area of saws and teeth (one saw death only).
- Whether C could be waited out standing under it in C2 without a jump (life 2 walked under it from 888 to 921 and N2 lived, but died with N3 at B).

---

## S2 (four Nibs in a row, 96 px apart, on the same buttons; three of them stand hidden inside the wall at the start) — cleared by the owner through the door (runs `l40_s2a` = c01 154.0–240.0, `l40_s2b` = c02 0.09–27.4)

Times: a = seconds of c01, b = seconds of c02; **b 0 = a 241.66** (t0 of the two meta.json). **8 lives, 7 deaths, 1 clear**: first copy in the door at **b 20.24**, not at 26 s: from b 22.1 the screen is black and then a TikTok advertisement up to the end of the run.
Clearing life b 0.14 → 20.24 = 20.1 s. Stage on screen from a 156.1; he stood still until a 166.2.
Units: screen px (play px = x − 160). "x" = centre of the black box, "feet" = its lower edge (standing: 97 / 240 / 383 on floors 97 / 241 / 385; in the running and jumping pictures it ends 6–11 px higher). Edges ± 3, x ± 3, times ± 0.03. After a death the whole picture shakes by ± 3.
Recording holes > 0.15 s: a 155.47–155.88 (before the stage), **a 240.00 – b 0.09 (1.75 s)**, b 21.69–21.91 and 22.43–23.13 (after the door). The big hole lies between the burst of life 7 (a 238.8) and the next spawn (b 0.14 = a 241.80); the dots of the same burst are still in the air at a 240.0, so no life is hidden in it (inference: spawn to death inside 1.75 s, plus two respawn pauses of ≥ 1.35 s, does not fit).
Copies are numbered from the left: **1 = the visible one at the start, 2, 3, 4** behind him at + 96, + 192, + 288.

**In one breath:** Nib stands alone at the upper right in front of a wall. The wall is not solid: three more Nibs stand in it, and as he walks left they come out of it behind him, one every 0.4 s, until four walk in a row, exactly 96 px (two tiles) apart. All four obey the same buttons, and when **any one of them dies, the life is over**. The room is built on their distance: three blocks and three holes with a period of 96, so all four are always over the same thing, one tile of floor or one tile of teeth. They have to come down to the middle corridor all together, hop right over the rows of teeth in step, and run to the far right, where a switch, reached by copy 4 first, tears the floor away under them. In the bottom corridor a tile of the floor sinks and becomes a pit with teeth in front of copy 1, and two seconds after the switch a big spiked wheel comes rolling out of the right wall behind them. The pit has to be jumped four times, once for each of them. **The first one in the door wins for all.**

### Geometry (screen px; everything sits on a 48 px grid, x = 8 + 48·k)

| Element | x | y | Notes |
|---|---|---|---|
| Room | 200 → 1400 (40 → 1240) | 0 → 385 | open at the top: heads leave the picture in a jump; below 385 all solid |
| **Upper floor** | **584 → 1400** | 97–145 | one tile thick |
| **Block 1 / 2 / 3** | **296–344 / 392–440 / 488–536** | 97–145 | 48 × 48, never move; holes of 48 between them, at both ends too (248–296 is free floor below, 200–248 has teeth below) |
| **Wall over the upper floor, right** | from **1064** (904) to 1400 | 0–97 | **not solid**: only drawn over the Nibs. Right of 1400 there is a green notch 1400–1440, decoration |
| Upper teeth, hidden | 968–1016 | 81–97 | 3 teeth; not there at the start (R40-2-3) |
| Middle corridor | 200–1400 | 145 → 241 (96 high) | floor 241–289 |
| **Middle teeth** | **200–248, 296–344, 392–440, 488–536** | 225–241 | 3 teeth each, 16 high, there from the start: one row under each block and one at the left wall |
| Free floor between them | 248–296, 344–392, 440–488, then from 536 | 241 | each one exactly under a hole |
| **Switch** | 1364–1388 (1204–1228), foot 1363–1389 | 223–241 | terrain colour, no other colour; 17 high |
| Bottom corridor | 200–1400 | 289 → 385 (96 high) | |
| **Pit, hidden** | **584–632** (424–472) | 385 → 433 | teeth 417–433 on its bottom (R40-2-6) |
| Door | 248–296 (88–136), centre 272 | 336–385 | real, never moves |
| Spawn | copy 1 at **1039** (879); 2, 3, 4 at **1136, 1231, 1327** | feet 97 | on the spot, out of the dots |

```
y 0     |                                                       :::::::::::::::::::|    ::: = drawn wall, not solid
        |                                              (vvv)  N1: N2   N3   N4     |    (vvv) = teeth that come up at 968-1016
y 97    |      [##]  [##]  [##]  ######################################################
        200  296  392   488   584                                                 1400
y 241   |vvv    vvv   vvv   vvv                                               [s]|    s = switch 1364-1388
y 241-289 ###########################|969 ------ runs away to the right ------> 1400
y 385   |  [door]          (pit)                                        <--- (wheel)|
        200 248-296        584-632                                         radius 70
 lines:   teeth: copy 1 at 640      switch: copy 4 at 1344      pit: copy 1 at 743      wheel: 2.0 s after the switch
```

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R40-2-1** | **There are four Nibs from the start, three of them hidden in the wall** | none, they are there at the spawn | At each spawn the dots of all four gather, and for **one frame** (≤ 0.03 s) copies 2–4 are drawn in front of the wall at 1139, 1236, 1331; then the wall covers them. Walking left they come out at 1064: copy 2 is seen when copy 1 is at 966–973, copy 3 at 864–873, copy 4 at 770–776 | frame seen in lives 2, 3, 4, 7 (a 170.44, 184.78, 203.84, 233.12); lives 1, 5, 6, 8: not caught, copies come out at the same places |
| **R40-2-2** | **All copies move alike, 96 px apart** | same buttons | same step in the same frame, on whatever each of them stands. The distance is **not** corrected by anything: it only changes when one is held by something solid. Seen: copy 4 at the right wall (x 1390) while the others ran on: 96 → **71**, and it stayed 71 for the rest of the life (life 3); 96 → 99 for copy 4 when it fell past the edge of block 3 (life 2) | 10 468 pairs of 8 lives: median error 1 px, max 6 |
| **R40-2-3** | **Teeth come up on the upper floor behind them** | copy 1 at x ≤ **640** (636–641 when first seen, 643–649 in the frame before), 8 of 8 lives. Equally possible: copy 4 at x ≤ 928 (the distance was always 288) | 968–1016, up in ≤ 0.05 s (half height in one frame, full in the next); they stay. They stand 40 px behind copy 4 and shut the way back. Nobody ever touched them | a 167.84, 172.41, 186.75, 206.32, 220.45, 228.27, 234.79; b 1.81 |
| **R40-2-4** | **The switch** | **copy 4** touches it from the left, x ≥ **1344** (1341 not yet, 1344 pressed), feet on the floor; 2 of 2 | it is flush with the floor in the next frame and stays down | a 198.91, b 13.42 |
| **R40-2-5** | **The floor of the middle corridor tears open** | the switch, at once | a hole starts at 969, its left edge stays, its right edge runs **969 → 1400 at 1200 px/s, 0.36 s**. So copy 1 loses the ground first, copy 4 last, ≈ 0.07 s apart (96 / 1200 = 0.08). They drop 144 px in ≈ 0.33 s. Everything right of 969 stays open for good, nobody can stay up | a 198.91–199.30, b 13.42–13.79 |
| **R40-2-6** | **A tile of the floor sinks in front of copy 1: pit with teeth** | bottom corridor, copy 1 at x ≤ **743** (742 and 745 worked out; first seen at 739 and 741); 2 of 2. Not copy 4: that one was at 1005 and 1031 | 584–632 sinks 48 px at ≈ 300 px/s, 0.16 s. Teeth on its bottom. Stays open | a 201.72, b 15.95 |
| **R40-2-7** | **The wheel** | **time: the switch + 2.0 s** (not a place: copy 1 was at 931 in one life and at 803 in the other when the first spike showed) | half a spiked wheel, radius ≈ 70 (67–73), its centre on the floor line, turning, rolls out of the right wall to the left at **150 px/s** without a stop. Centre = 1772 − 150 · (time since the switch); that is 1472, just hidden behind the wall, at + 2.0 s; the first spike shows at + 2.05. It **stops with its centre at 705** (+ 7.1 s), its left spikes at the right edge of the pit (632), and goes on turning there. It keeps rolling while the Nibs burst | a 200.97, b 15.49; stop b 20.53 |
| **R40-2-8** | **One dead = all dead** | any copy touches teeth | in that frame the others **freeze** where they are, also in the air, the picture shakes, and 0.2–0.5 s later they burst too, one after the other in no fixed order. Never did the others play on | 7 of 7 deaths |
| **R40-2-9** | **What kills** | teeth: touching them from the side, on foot, is enough | killed at the side: right edge of the body on the left edge of a row (copy at ≈ 493 → row 488–536; copies at 296 + 8, 393 + 8, 489 + 8 → three at once), or from the right (≈ 536). From above: into a row, feet ≈ 220–226. In the pit: feet > 414 | see the attempts |
| **R40-2-10** | **One in the door is enough** | copy 1 overlaps the door in the air, falling, at ≈ 258, feet ≈ 351 (last seen 266, feet 343) | he is gone, the door shuts at once with teeth and sinks into the floor (b 20.77–20.97). **The other three freeze in mid-air** (353, 450, 546, feet 351) and hang there until the change of screen. No other copy entered | b 20.24 |
| **R40-2-11** | A death resets everything | — | wall, teeth, switch, floor, pit, wheel; spawn 1.35–3.0 s after the death | all |

**Why 96 matters.** Blocks, holes and rows of teeth repeat every 96 px, the same as the copies. So on the blocks all four stand on something together or fall together, and in the middle corridor a hop of 96 puts each one where the one before him was. A free tile is 48 wide, the body about 20: standing centres from ≈ 256 to 296 (+ 96 · k) were survived. In the hop the row (48) and the body (20) have to be cleared: ≥ 68 px.

### Nibs' movement compared with the usual

| | measured | usual |
|---|---|---|
| walk | 246 px/s (604 → 1056 in 1.837 s) | 244 |
| jump, free above | picture rises 97 → 31, fitted apex 0.21–0.22 s after take-off, gravity 2320–2430, ≈ 0.45 s in the air | 57 px, 0.23 s, 2400 |
| jump in the two corridors (96 high) | 240 → 180 and 383 → 323: ≈ 6 px less, **the head touches the ceiling**; ≈ 0.42 s in the air | |
| jump length with the key held | 96–115 px | ≈ 113 |
| fall | 20 px per frame = 600 px/s limit | 600 |
| letting go of the key | glides on 10–15 px | |
| stop at the right wall | x 1390 | half width 10 |

Nobody is thrown, wraps round, or stands on another copy (they never met).

### Attempts

| # | Spawn | Death | Killed by | How |
|---|---|---|---|---|
| 1 | a 156.14 | 169.09 | middle row 4 (488–536) from the right | copy 1 walks off the upper floor into the hole 536–584 and lands; the others are still on the upper floor. He goes on left: copy 1 runs into the teeth |
| 2 | a 170.44 | 183.14 | middle row 4 from the left | hops left with copies on two levels (1 below, 4 above: that works, a 175–180) until all are down at 259 … 549; then right; at 487 presses Right and Jump in the same frame: copy 1 touches the row before he is off the ground |
| 3 | a 184.78 | 202.40 | **pit** | first time down all together, first time on the switch. Runs to the wall (distance of copy 4 becomes 71), then holds Left for 2.2 s: the pit opens at 201.72, copy 1 falls in at 202.27 |
| 4 | a 203.84 | 215.17 | middle row 4 from the left | goes **right into the wall** at the start and comes out again; later like life 2: at 481, Right + Jump in one frame |
| 5 | a 217.37 | 225.09 | rows 2, 3 and 4 at once | lands at 261 and walks on to 296: too near; Right + Jump: copies 1, 2, 3 all touch their row in the same frame, only copy 4 is left frozen |
| 6 | a 226.56 | 231.53 | middle row 1 (200–248) | goes over the left edge of block 1 too far: copy 1 comes down at 243, on the row at the wall; the others stand on the three blocks |
| 7 | a 233.12 | 238.82 | rows 2, 3 and 4 at once | lets go of Right too early in the hop: copies 1–3 come down at 338, 434, 530, on the last tooth of their rows |
| **8** | b 0.14 | — | **cleared b 20.24** | below |

"Skip >>" is on offer from life 5 on (after the 4th death). **Not used**: the frames show copy 1 going into the door and the door shutting.

### Winning route (life 8; x of copy 1, the others + 96, + 192, + 288)

| Time (b) | Input | x of copy 1 | What happens |
|---|---|---|---|
| 0.11–2.30 | Left (Jump at 1.94) | 1039 → 507 | the others come out of the wall at 0.47, 0.87, 1.27; teeth behind them at 1.81; copy 1 on block 3 |
| 2.64–3.00 | Jump, then Left | 507 → 429 | copy 1 on block 2, copy 2 on block 3 |
| 3.41–3.78 | Jump, then Left | 429 → 330 | all four on the three blocks and the edge of the floor |
| 5.02–5.29 | Jump, then Left | 333 → 256 | copy 1 falls into the free hole 248–296 and stands at 256 on the middle floor (5.72); **the other three stand on the right rims of the blocks**, with only a pixel or two of the body still on them, at 353, 449, 544 |
| 7.49–7.54 | **a tap Right** (0.07 s) | 259 → 284 | the other three step off the blocks and fall into the three holes: 381, 476, 573. All down, all on free tiles |
| 8.69–8.97 | Right + Jump | 284 → 369 | hop 1 over a row |
| 9.66–10.00 | Jump, then Right | 369 → 469 | hop 2 |
| 10.60–11.06 | Jump, then Right | 469 → 593 | hop 3: copy 1 is over the last row too |
| 11.55–13.53 | Right | 593 → 1096 | copy 4 on the switch at 13.42; he lets go, so copy 4 stops at 1384, before the wall, and the distance stays 96 |
| 13.62–14.19 | — then Left from 13.98 | 1096 | the floor opens, they fall one after another, land 13.92–14.19 |
| 13.98–15.07 | Left | 1096 → 816 | |
| 15.46–15.60, 15.90–15.97 | Left, short | 816 → 724 | wheel shows at 15.49; pit opens at 15.95 |
| 16.50–16.60, 17.03–17.14 | Left, short | 724 → 639 | up to the pit, stands 0.3 s |
| 17.53–17.87 | **Left + Jump** | 639 → 530 | **copy 1 over the pit**; copy 2 lands at 627, on its right rim |
| 18.50–18.84 | Jump, then Left | 530 → 444 | **copy 2 over**; copy 3 at 636 |
| 19.27–19.61 | Left, Jump 0.03 s later | 444 → 339 | **copy 3 over**; copy 4 at 627. In this hop copy 3 (627) had already lost the rim when Jump came, and still jumped, one frame after the others |
| 19.90–20.24 | Jump, then Left | 339 → 258 | **copy 4 over** and copy 1 **into the door** in the same hop |

Wheel's left spikes to copy 4: 293 px at 15.5, 156 at 17.5, 111 at 18.5, **101 at 20.0** (worked out from the fit).

### Checked by prediction

One set of numbers for all lives against every frame:

| | frames or pairs | median error | 90 % | max |
|---|---|---|---|---|
| distance of the copies = 96 · k (8 lives, up to the wall) | 10 468 pairs | 1.0 px | 2.0 | 6 (life 2, copy 4) |
| right edge of the opening floor, 969 + 1200 · t (2 lives) | 20 | 1.0 | 3.2 | 3.2 |
| centre of the wheel, 1772 − 150 · t, stop at 705 (life 3) | 46 | 1.6 | 5.8 | 7.3 |
| the same (life 8, one clock from the switch for both) | 155 | 1.3 | 3.0 | 3.4 |

### Observation versus inference

- **Solid:** four copies from the start, 96 apart, same input; one death ends the life; one in the door clears; places of all teeth, blocks, pit, switch; speeds of the floor and the wheel.
- **Two lives only:** switch, floor, pit, wheel (lives 3 and 8). The clock of the wheel is safe all the same: the two curves lie on each other with one start time, while the Nibs were in different places.
- **The wall at the spawn is not solid:** copies 2–4 walk out of it in all lives, and in life 4 he walked copy 1 into it (Right a 204.11–204.24, gone at x > 1064, back at 204.58) with the distances unchanged. Nothing was seen to happen in there.
- **Inference:** design values 96 px = 2 tiles; lines as "front edge reaches a grid line" (632 for the teeth, about 728 for the pit); wheel "starts hidden at 1472, 2.0 s after the switch" and not "starts at 1772 at once"; it stops because of the pit and not because of the door (door 0.29 s before the stop; in life 3 it did not stop when the Nibs froze).
- **Inference, not tried:** from 339 he cannot simply walk to the door: at 306 the body of copy 1 would touch it, but copy 4 would be at 594, in the pit. So the last hop has to be a jump. Four hops of ≈ 96 are needed, one for each copy.
- **Useful for the player:** Jump one frame before Right (lives 3 and 8) is safe even at 481; Right and Jump in the same frame at 481–487 kills (lives 2 and 4).

**UNKNOWN**
- Whether the wheel kills (nobody ever touched it; it was never nearer than ≈ 100 px), and whether it crosses or stops at the pit for another reason.
- Whether the upper teeth 968–1016 kill (never touched).
- Whether the line of the upper teeth belongs to copy 1 (640) or copy 4 (928), and the line of the pit to copy 1 (743), copy 2 (839) or copy 3 (935): these distances were the same each time.
- Whether another copy than 4 can press the switch, and whether another copy than 1 can enter the door.
- Whether the copies are solid for each other (they never touched).
- How far the wall can be walked into, and whether copy 4 is stopped at 1390 there as in the corridors.
- What happens when somebody is on the tile 584–632 while it sinks.
- Why the pause before the spawn differs (1.35–3.0 s).

---

## S3 (two copies steered in opposite directions down a mirrored zigzag; two walking blocks come home and lock the door) — cleared by the owner (recording `b10_play2_r01_c02`, slice `l40_s3`)

Times are seconds of the chunk. Screen px (play px = screen px − 160). "x" of a copy = centre of its black box (standing 14–17 wide, 40 high); "feet" = lower edge of the box (standing on a floor it reads the floor line or up to 3 less; the running and jumping pose is drawn 6–9 higher). Positions ± 2, copies ± 3, sample step 33 ms.
On screen from 41.19. **9 lives, 8 deaths, 1 clear**, in the door at **133.22** (last frame outside 133.204, silhouette in the door 133.237). Clearing life 120.66 → 133.22 = 12.6 s. Advertisement from ≈ 134.9.
Recording holes in play: 98.12–98.28 (second death of life 6), 108.41–108.89 and 124.20–124.68 (falling down the first shaft); nothing else depends on them.

**In one breath:** a room that is mirrored about a middle column, with one copy of Nib on each side. The right copy obeys the buttons, the left copy walks the **opposite** way; both jump together. So "right" = both outwards, "left" = both inwards. The traps are not mirrored at first: teeth come out in front of the **left** copy on the first ledge and in front of the **right** copy on the second, so one jumps for a danger only one side has. On the third ledge a saw rolls at each copy from outside, stops 80 px before the column and sinks: wait at the column. Meanwhile two square blocks, started by the first steps, walk along the lowest corridor to the outer walls and back, and park for good right in front of the door niche. One has to drop into the corridor **before they are back (≈ 9.7 s after the start)**, run inwards ahead of them and jump into the door from the niche. Landing in the corridor also shuts the shaft behind and sends a slow saw from each outer wall: whoever is locked out is killed by it. If one copy dies the other one freezes and bursts 0.3–0.5 s later.

### Geometry (screen px; play px in brackets; tile 48)

Mirror axis of the terrain x = 800 (640). Left side given, the right side is 1600 − x, except the start.

| Element | x | y | Notes |
|---|---|---|---|
| Room | 249–1351 (89–1191) = 23 tiles | 0–529 | open at the top; walls solid |
| Column | 728–872 (568–712) | 0–433 | 681–919 wide between y 337 and 433 |
| Start niche (left) | 632–776 (472–616) | floor 145 | goes one tile **into** the column (728–776, ceiling 97) |
| Start niche (right) | seen: 872–968 | floor 145 | the mirrored tile 824–872 exists but is **covered by a terrain-coloured front**: the right copy stands and walks behind it |
| Ledge 1 | 344–632 (184–472) | top 97, bottom 145 (193 for 584–728) | step of 48 up from the niche: needs a jump at x 645 |
| Shaft 1 | 249–344, along the outer wall | 97 → 241 | |
| Ledge 2 | 249–632 | top 241, bottom 289 | |
| Shaft 2 | 632–728, along the column | 241 → 337 | |
| Ledge 3 | 296–728 | top 337, bottom 385 | |
| Shaft 3 | 249–296, along the outer wall | 337 → 433 | |
| Ledge 4 | 249–632 | top 433, bottom 481 | |
| Shaft 4 | 632–680 | 433 → 529 | 48 wide; gets shut (R40-3-9) |
| Corridor | 249–776 | 481–529 | 48 high, only room to stand |
| Door niche | 728–776 (568–616) | 433–529 | |
| Door pillar | 776–824 (616–664) | 481–529 | |
| Door | 776–824, leaf ≈ 783–817, centre 800 (640) | 433–481 | real, never moves; entered from either niche |
| Spawn | left 751–756 (591–596), right 847–852 (687–692) | feet 145 | mirror sum of the two copies: **1603** ± 1.5 |

```
        249   344      584 632   728 776|824 872   968       1256  1351
y  97    |     ^^^################  .....|cover....  ################     |     ledge 1   ^^^ teeth 1 (left only)
y 145    |     ######################################################     |
y 241    |##################                          ######^^^###########|     ledge 2   ^^^ teeth 2 (right only)
y 337    |  O->################################################<-O  |     |     ledge 3   O saws 1
y 433    |##################  |####|     DOOR     |####|  ################|     ledge 4   | | shaft 4
y 529    |O->  [B]            shaft 4  niche|pillar|niche           [B] <-O|    corridor  B blocks, O saws 2
```

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R40-3-1** | **Two copies, sideways input reversed for the left one** | always, from the start | button right: left copy goes left, right copy goes right; button left: the other way round. Same speed (243–248 px/s), same jump, same frame | 9 of 9 lives. x_left + x_right = 1602–1605 in 1 730 of 1 970 samples with both at the same height |
| **R40-3-2** | They are **two separate bodies**, not a picture and its mirror | contact of one of them | each is stopped, carried and pushed by itself and the mirror sum then changes for good | sum 1574 after the left one was pushed 25 px (74.4, 95.4); 1597 when both lean on blocks (76.1–77.0, 116.4–118.5); one on a block, the other on the floor (95.2) |
| **R40-3-3** | The right copy is hidden at the start | – | behind the column front until its x passes ≈ 872 (left copy 731); only one Nib seems to be there. It is drawn on top for **one frame** at the spawn, 0.27 s after the reset | one-frame view in 7 of 9 lives: 46.52, 51.60, 57.25, 78.72, 84.33, 106.34, 120.92; not caught in lives 1 and 7 (life 1 has a missing frame there) |
| **R40-3-4** | **The blocks start** | left copy at x ≤ **742** (740–743), i.e. right copy ≥ 861. Not the first key: moving inwards first (lives 1, 5, 7, 9, 0.3–1.1 s) starts nothing | from rest (left block centre 749, right 845) outwards at **83.9 px/s**; turn at once at the outer walls (centres 274 and 1320, 5.67 s after the start); come back at the same speed; stop **for good** at centre **698** and **896**, 10.7 s after the start (no further step in 9 s) | starts 43.18, 46.76, 51.77, 57.47, 81.06, 84.38, 103.25, 106.59, 122.55 |
| **R40-3-5** | **The blocks are solid and harmless** | touch from the side or from above | drawn 43 × 43, effective 48 × 48 (top 481). A copy in front of them stops the block (no pushing); it walks on as soon as he leaves. A copy on top is carried along. At home they fill the corridor between shaft 4 and the niche completely | stopped at 623 / 973 by copies at 659 / 939 from 116.38 to 118.57; leaned on at home 76.1–76.6; stood on 74.2, 94.3–95.2 and carried 661 → 671 |
| **R40-3-6** | **Teeth 1, left ledge only** | left copy at x ≤ **≈ 497** (last frame without them 498–504, first frame with them 490–495), 105 px before them; at any height, so also in a jump | three teeth on x **344–392**, y 80–97, fully out within 0.07 s; stay out for the rest of the life. Kill. Nothing on the right ledge | 9 of 9 lives; killed life 1, 5, 7 |
| **R40-3-7** | **Teeth 2, right ledge only** | right copy at x ≤ **≈ 1214** (not at 1216–1219; out at 1212–1208), 102 px before them, walking inwards on ledge 2 | three teeth on x **1064–1112**, y 224–241; same as teeth 1 | 6 of 6 lives; killed life 2, 3 |
| **R40-3-8** | **Saws 1, one on each side** | the copies fall off ledge 2: first seen with feet at 263–269, not yet at 251–257 (x 671–684) | come up out of the outer end of ledge 3 at centre **320 / 1280**, half a disc, 60 wide, 31 high (radius ≈ 30, centre on the floor line 337), out in 0.07 s; stand **0.61 s**; roll inwards at **300 px/s** for 0.80 s; stop at **560 / 1040**; stay 0.24 s; sink in ≈ 0.05 s, gone **1.67 s** after the trigger. **Once** per life | 61.94, 88.42, 110.46, 126.15. Nobody touched one: that it kills is an inference |
| **R40-3-9** | **Shaft 4 shuts** | the **first** copy whose feet pass ≈ **510–514** in the corridor (seen with feet 514–529, not at 494–511); a copy standing on a block (feet 480) does not count | a slab 48 high (y 433–481) slides outwards from the column side, 680 → 632 (right: 920 → 968), ≈ **300 px/s**, shut in 0.16 s, stays. On both sides, even if the other copy is still inside: it is pushed out sideways (671 → 641) unharmed and falls into the corridor | 74.26, 95.26, 115.87, 131.59; pushes at 74.27 and 95.28 |
| **R40-3-10** | **Saws 2, one from each outer wall** | together with the slab | roll inwards along the corridor floor at **150 px/s** as if starting from centre **212–217 / 1386–1391** (inside the wall) at the moment the slab starts; first visible at the wall after 0.07–0.1 s, whole after 0.45 s. 60 wide, 31 high. Pass **through** the blocks, end at the door pillar (outline 757–846) and stay | four lives; killed life 4, 6, 8 |
| **R40-3-11** | **What a saw kills** | distance of the centres | alive at 31–33, dead at 26–28 (once still alive at 24–27) | 77.08, 77.11, 97.92, 119.12, 119.19 |
| **R40-3-12** | **One dies, both die** | death of one copy by teeth | the other loses the controls at once, keeps standing (or finishes its fall), and bursts by itself **0.30–0.47 s** later (0.37, 0.43, 0.30, 0.30, 0.47) | lives 1, 2, 3, 5, 7. In the saw deaths each copy is hit by its own saw, 0.03–0.07 s apart (life 4, 8) |
| **R40-3-13** | The door is real; **one copy in it is enough** | left copy at x ≥ ≈ 772 with feet above 481 | the left one turned into the silhouette, the right one froze in the air beside the door at x 825 and was never taken in; door shuts 133.25, sinks ≈ 133.75–133.95 | 133.22 |
| **R40-3-14** | Everything resets | death | blocks at 749 / 845, no teeth, no saws, shaft open, one visible Nib | every life |

### Nib's movement

| | measured | usual |
|---|---|---|
| walk, both copies | 243–248 px/s | 244 |
| sideways in the air, jump and fall | 241–251 px/s | – |
| jump | rise 54–57, top after ≈ 0.2 s, level again after ≈ 0.45 s, ≈ 115 px far | rise 57 |
| fall | limit 600 px/s | same |
| jump on ledge 1 | top of the head reaches y ≈ 0, nothing happens there | – |

### All attempts

| Life | Reset | First death | Killed by | Other copy | How far |
|---|---|---|---|---|---|
| 1 | 41.19 | **45.00**, left, x ≈ 391 | teeth 1, walked in | right, 45.37 | ledge 1 |
| 2 | 46.25 | **50.25**, right, x ≈ 1110 | teeth 2, walked in | left, 50.68 | ledge 2 |
| 3 | 51.33 | **55.93**, right, x ≈ 1076 | teeth 2, jumped too early (from x 1167) and came down on them | left, 56.23 | ledge 2 |
| 4 | 56.98 | **77.06**, left, x 664 | saw 2; blocks were home since 68.2 (he stood ≈ 7 s in pauses) | right by its own saw, 77.10 | corridor, 16.8 s after the start of the blocks |
| 5 | 78.45 | **82.64**, left, x ≈ 388 | teeth 1, jumped too early (from ≈ 520), landed at 401 and walked on | right, 82.95 | ledge 1 |
| 6 | 84.07 | **97.90**, left, x 641 | saw 2; came down on top of the blocks at 94.30, 9.92 s after their start, and was locked out | right between 98.12 and 98.28 (own saw 28 px away at 98.12) | corridor |
| 7 | 101.29 | **104.78**, left, x ≈ 391 | teeth 1, jumped too early (from ≈ 524) | right, 105.25 | ledge 1 |
| 8 | 106.07 | **119.10**, left, x 729 | saw 2; landed 9.3 s after the start, blocks still 60 px outside, but he stood still, walked **outwards** against them and waited there; ran inwards 118.6, stopped below the door without jumping | right by its own saw, 119.17 | door niche |
| 9 | 120.66 | – | **cleared 133.22** | – | |

### Winning route (life 9; x of left / right copy)

| Time | Input | What |
|---|---|---|
| 121.76 | left to 122.29 | presses the left copy against the niche end; no effect |
| 122.46 | right, held to 124.48 | outwards; blocks start 122.55 |
| 122.92 | jump (0.1 s) at 652 / 951 | up the step onto ledge 1 |
| 123.62 | (right) | teeth 1 come out (left copy at 494) |
| 123.85 | jump at 442 / 1161 | over them, straight into shaft 1 |
| ≈ 124.55 | – | lands on ledge 2 |
| 124.68 | left, held to 126.28 | inwards; teeth 2 at 124.94 (right copy at 1212) |
| 125.24 | jump at 460 / 1143 | over them |
| 126.05 | (left) | off ledge 2; saws 1 at 126.15; lands on ledge 3 at 126.28, x 716 / 887 |
| 126.42 | right to 126.95 | walks out to 581 / 1021 (into the reach of the saw) |
| 127.16 | left to 127.39 | back to 653 / 950; saws stop 127.56, gone 127.81 |
| 128.13 | right, held to 129.62 | outwards along ledge 3, down shaft 3 |
| 129.73 | left, held to 132.12 | ledge 4 (landing ≈ 129.88), inwards, down shaft 4 |
| 131.60 | (left) | in the corridor at 678 / 925, **9.05 s after the start of the blocks**, their inner edges ≈ 83 px behind him; slab and saws 2 start; niche end at 131.96 (767 / 836) |
| 132.09, 132.36 | jump without a direction | straight up (head to the ceiling, 433) and down in the niche |
| 132.60 | right for 0.07 s | back to 741 / 861 |
| 133.07 | left, jump 133.09 | jumps **towards** the door while moving, in at 133.22, 1.63 s after landing, blocks ≈ 35 px behind him |

A direct jump in the niche with "left" held does it; the two jumps at 132 failed only because the direction was let go.

### Time budget (from the model)

- Blocks pass under shaft 4 outwards 1.2–1.7 s after their start; from then until **≈ 9.7–10.0 s** a copy lands in front of (inside) them. Seen: 9.05 s and 9.3 s clear, 9.92 s on top of them.
- At 10.7 s the corridor is locked for good. Nobody reached the door later.
- After landing, a copy in the niche (x 767) has ≈ 3.5 s before saw 2 reaches it.
- Life 9 lost ≈ 0.85 s waiting on ledge 3 (127.3–128.13).

### Model checked against the frames

- **Blocks**, all 9 lives, one speed 83.85, fixed turning and stopping points, only the start time per life: 4 278 values, median error **0.7 px**, 90 % **2.7**, 99 % **4.0**, max 5.6 (in the shake of a death). Life 8 only up to 116.2 (then stopped by the copies).
- **Saws 1**, four lives, both sides: straight line, max error **2.8 px**, speed 297.6–302.6.
- **Saws 2**, four lives, both sides: straight line, max error **2.2 px**, speed 149.6–150.3.
- **Mirror rule** between the copies (sum 1603): − 1 / + 2 px in 88 % of the samples; nearly all the rest are the contacts of R40-3-2.

### Observation versus inference

- **Seen:** reversed steering, hidden right copy, independent contacts, all openings and speeds, blocks stopped / leaned on / ridden without harm, slab pushing without harm, saws 2 killing, one copy finishing the stage.
- **Inferred:** which copy pulls the triggers of the blocks and saws 1 (both are always at mirrored places; an equal rule for either would look the same); that teeth 1 belong to the left and teeth 2 to the right copy (they stand on that copy's way); that saws 1 kill; that saws 2 start inside the wall and not later with an already visible edge; the 48 px body of the blocks (contact distance 34–37 between the centres, top 481).
- **Slab:** one copy alone is enough (lives 4 and 6: the left one was still on the block). It was the right copy both times; the left alone was never seen.

### UNKNOWN

1. Whether the stage would also end if the second copy were far from the door (it was 22 px beside it when the first went in).
2. Whether saws 1 kill, and whether they can be jumped.
3. Whether a moving block hurts or crushes a copy against a wall or the closed slab.
4. Whether the slab can crush (both copies pushed by it had room).
5. Whether the delay of the second burst (0.30–0.47 s) follows a rule.
6. Whether the blocks would start again after more than 9 s at home.
7. What ends the death screen: a new life came ≈ 0.1 s after a key press in most lives (3.4 s after the death in life 6, when he did not press), but presses less than 0.5 s after the second burst did nothing, and one held press in life 5 took 0.6 s.

---

## S4 (six Nibs on one spot, one set of buttons, each with his own speed and his own jump; a slow saw behind them, a parked saw at the second pillar, a fast saw on the floor, a shaft before the door) — cleared by the owner through the door (recording `b10_play2_r01_c04`)

Runs: `c` = `l40_s4c` (chunk c04, full rate), `a` = `l40_s4a` (c02, every 3rd frame), `b` = `l40_s4b` (c03, every 4th frame). Times in seconds of the chunk. **32 lives: 30 deaths on screen (a 10, b 16, c 4), 1 clear, 1 life whose end is not recorded** (from a 219.1; cut by the 1.6 s between the chunks c02 and c03, at b 0.09 a new life has just begun). Clearing life c 96.09 → in the door between 126.167 and 126.204 = **30.1 s**. The door shuts, black at ≈ 128, then an advertisement: the stage was left through the door, not with Skip (the Skip button was on screen the whole time, not used).
Holes ≥ 0.12 s in c: 20.90–21.10, 34.05–34.19, 51.96–52.23, 57.28–57.59, 62.54–62.92, 67.79–68.04, 72.95–73.15, 91.05–91.35, 96.29–96.48, 101.15–101.40, 109.29–109.52, 117.41–117.66, 127.50–127.75, and 128.2 on (after the clear). None hides an event used below.

**In one breath:** at the left end of the upper ledge stands what looks like one Nib. He is six, exactly on top of one another. All obey the same buttons, but one runs twice as fast as usual, one one-and-a-half times, two at the usual speed, two slower; and three of them jump higher, one of these falling like a feather. So they spread out as soon as they walk. A slow saw comes out of the left wall behind them and rolls along the ledge, through the pillars, for eleven seconds; a second saw sits in the foot of the second pillar from the start. One Nib touched by a saw = all six dead. They have to be brought over both pillars, down the right end, back to the left along the floor, and over a block. The jump at the block brings a fast saw out of the floor in front of the door, which runs to the block and is gone; and before the door a one-cell shaft opens under the first one who comes. **The first Nib who touches the door clears the stage; the other five freeze where they are.**

### Geometry (screen px; play x = screen x − 160)

Grid of 48 px, lines at x = 9 + 48k. Read to ± 1.5 px (one capture px = 2.86).

| Element | x | y | Notes |
|---|---|---|---|
| Side walls | inner faces **201** and **1401** (41, 1241) | whole height | solid on both sides |
| Ledge | 201–**1305** (41–1145) | top **191**, underside **240** | 23 cells; opening 1305–1401 (2 cells) at the right end |
| Pillar 1 | **489–537** (329–377) | **146**–289 | 45 above the ledge, 49 below it |
| Pillar 2 | **969–1017** (809–857) | **146**–289 | the same |
| Ceiling slabs | **441–585** (281–425) and **921–1065** (761–905) | down to **49** | 3 cells each, centred over the pillars. **Never move**; no teeth; only a head bump. Room between pillar top and slab: 97 |
| Floor | 201–1401 | **431** | solid down to the bottom of the picture |
| Block on the floor | **729–777** (569–617) | top **386** | 45 high |
| Door | frame **249–297** (89–137) | 386–431 | on the floor, real, never moves |
| Shaft (opens) | **345–393** (185–233) | from 431 down out of the picture | 1 cell, one cell to the right of the door |
| Spawn | centre **271** (111) | feet 191 | all six on this one point |
| Parked saw 1 | centre **969** (809) = left edge of pillar 2 | centre at 191, r ≈ 24: x 946–993, top 167 | half in the ledge; only the left quarter is seen, the pillar is drawn in front |
| Rolling saw 2, start | centre **201** = wall face | same size | its right quarter (to x 224) shows from the start |
| Rolling saw 2, end | centre **1017** = right edge of pillar 2 | | stays there for good: danger zone then 946–1040 |
| Floor saw 3 | comes up at centre **416** (256), runs to **729** = left edge of the block | centre at 431, r ≈ 24, top 407 | |

```
y 0        ____[441 slab 585]_______________________[921 slab 1065]_______________
y 49            ------------                         ------------
y 146            [489 P1 537]                         [969 P2 1017]
     |NNNNNN 271 |         |                       (s1|          |s2 stops)
y 191|s2=========|=========|==========================|==========|=========1305     |
y 240|===========|=========|==========================|==========|=========         |
y 289            |_________|                          |__________|                  |
     |                                                                              |
y 386|  [door]                         [block 729-777]                              |
y 431|__249-297__|345-393 shaft|__(s3 416)____|________|____________________________|
    201                                                                           1401
```

### The six Nibs

Same start point, same picture, same body (centre stops 10.5 px from a wall). Numbers fitted, then rounded; "×" against the usual.

| | Walk px/s | Jump speed | Rise | Fall limit px/s | In words |
|---|---|---|---|---|---|
| **A** | **488** (× 2) | 530 (usual) | 59 | **450** (× 0.75) | sprinter |
| **B** | **366** (× 1.5) | 530 | 59 | **360** (× 0.6) | fast |
| **C** | **244** (× 1) | 530 | 59 | **600** (× 1) | the usual Nib |
| **F** | **244** (× 1) | **665** | **94** | **120** (× 0.2) | feather: hangs ≈ 1 s in the air |
| **D** | **183** (× 0.75) | **870** | **164** | **530** (≈ × 0.9) | slow, jumps very high |
| **E** | **152** (× 0.625) | **775** | **129** | **268** (× 0.45) | slowest, high and soft |

- Gravity is the same for all: **≈ 2350 px/s²** (single fits 2300–2390).
- **Start of a walk:** full speed within ≈ 0.05 s. **After letting go they slide**: all brake with the same **≈ 2100 px/s²**, so the slide grows with the square of the speed: A ≈ 57 px in 0.23 s, B ≈ 32, C and F ≈ 14, D ≈ 8, E ≈ 5.5. On the ground and in the air alike (air fit 2200).
- In the air sideways: same speed as on the ground (fit factor 0.99).
- Jump: only on a new press (holding it does not jump again on landing); a press of 0.1 s gives the full height.
- **A wall does not take the speed away.** Whoever pushes against a pillar or the block and lets go keeps his walk speed inside, braking at the same 2100 px/s², and if a jump lifts him over the edge while some is left, he moves on over it. That is why a jump of 0.1 s beside pillar 1 with Right already released still puts all six on top, spread by speed (centres 536 A, ≈ 507 B, ≈ 487 C …), and why a jump *without* Left at the block puts the fast ones onto it. With the speed set to 0 at the wall the model leaves A, B, C at the foot of pillar 1 (mean error 32 px), with the speed kept 3.8 px.
- **Not solid for one another:** they walk through each other, all six stand in one body's width against a wall or pillar, nobody stands on another's head.
- They spread by distance only (each second of walking: A–E 336 px apart). A wall, pillar or the block gathers them again: whoever is blocked waits for the others.
- C and F walk alike, so on flat ground they stay together (a few px apart after a jump, because F stays in the air longer).

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R40-4-1** | **Six at once** | from the start | see the table above | one body wide at each spawn (c 2.49, 25.67–25.73, 67.19, 96.09), six separate ones e.g. c 18.23, 126.13 |
| **R40-4-2** | **One dies, all die** | any one touched by a saw | he bursts; the others **freeze in place, also in the air, for 0.30 s**, then burst one after the other, about one per 0.033 s (all gone 0.40–0.44 s after the first) | c 0.870, 23.076, 62.975, 92.868; the same in all of a and b |
| **R40-4-3** | **Parked saw 1** | always there | does not move. Kills whoever walks up to pillar 2 from the left: on the ledge at centre ≈ 939 still alive for one frame, dead beyond. He has to jump before it | **19 of 30 deaths** |
| **R40-4-4** | **Slow saw 2 rolls along the ledge** | the **first** Nib (A) goes right and his front edge reaches the line **x = 441** (centre ≈ 430; c 430, 429, 431; a, b 426–432), 0.33 s after the start of the walk | **71 px/s** (70.8, 70.7, 70.9, 71.0), steady, never waits; **behind** pillar 1 (drawn in front of it), 816 px in **11.5 s**, stops for good at centre 1017. Slower than all six. Kills on the ledge; those on top of a pillar (feet 146, saw's top 167) are safe while it passes under them | starts c 2.82, 26.06, 67.50, 96.41 + 28 starts in a, b; 6 deaths by it rolling, 3 by it parked at 1017 (falling on it behind the pillar) |
| **R40-4-5** | **Fast saw 3 out of the floor** | a Nib **leaves the ground at the right side of the block** (centre 789, feet between 5 and 28 px up). Standing or pushing against the block for many seconds does nothing (c 55.6–61.8) | up at centre 416 within ≈ 0.05–0.07 s, waits **0.43–0.45 s**, then **≈ 910–950 px/s** to the right, 313 px in ≈ 0.34 s, stops at the left edge of the block (centre 729), stands there ≈ 0.15 s, sinks. **Total ≈ 1.0 s from the jump.** Once per life | seen 61.872 / runs 62.289; 92.098 / 92.532; 123.126 / 123.565, arrives 123.895, sinking 124.061, gone 124.094. Jumps after that brought no second one (124.09, 125.73). Not set off by a jump on the same floor at x 1230–1390 (b 137.7, c many) |
| **R40-4-6** | It kills whoever has already come over the block | on the floor left of the block | both who jumped with Left held and landed at centre ≈ 710 before it was gone. On the block (feet 386, saw's top 407) and to the right of it: safe | 2 deaths, c 62.97, 92.87 |
| **R40-4-7** | **The shaft opens** | the first Nib, going left, front edge at ≈ **441–448** (centre 451–458), also in the air (he was 37 px up) | opens from its **right edge (393) to the left at ≈ 300 px/s**, 48 px in **0.16 s**; bottomless, stays open to the end | c 125.84–126.00; **one life only** |
| **R40-4-8** | **One in the door is enough** | first Nib touches it (A: centre ≈ 297, feet ≈ 423, falling) | the room stops at once, the five others stay hanging as they are, the door shuts on him | c 126.167–126.204 |
| **R40-4-9** | The top of the picture is not deadly | D jumps over the top edge between the slabs | comes back down; seen in many lives | c 15.1–15.3, 16.3, 49.8 |
| **R40-4-10** | Everything resets | death | the room waits empty until a button is pressed, then the pieces of Nib fly together in ≈ 0.6–0.7 s. The button may stay held, they walk off at once | c 25.23 → 25.67; 66.79 → 67.15; 95.37 → 96.07 |

**What follows from the numbers.**
- Whoever holds Right after pillar 1 loses A or B at the parked saw (19 of the 30 deaths).
- Each of the six gets over a pillar (45) or the block (45) with one jump: the lowest rise is 59.
- At pillar 1 nobody passes on foot, so all six gather there: one jump puts them on top of it, from ≈ 487 to ≈ 536.
- On top of pillar 1 the wait for saw 2 costs: it is under the pillar from ≈ 3.7 to ≈ 5.1 s after its start.
- At the block: jump **without** Left (or tap it), let the saw run and sink (1.0 s), then go.
- The shaft needs a running jump. A at 488 px/s covers ≈ 220 px in one, far more than its 48; he jumped at centre ≈ 510 and came down in the door.

### Nib's motion against the usual

C is the usual Nib in everything (244, 59 rise fitted — our usual 57 —, 600, 2350). The other five differ only in walk speed, jump speed and fall limit. Slide after letting go: as above. Nothing else is odd: no wrapping, no sticking, no pushing.

### Attempts

| Killer | Number | Which lives (time of the burst) |
|---|---|---|
| Parked saw 1, from the left | 19 | a 164.2, 171.6, 180.5, 184.2, 187.2, 191.9, 205.4, 210.3; b 21.3, 40.7, 64.5, 78.4, 94.0, 138.4, 153.9, 175.4, 199.3, 214.6; c 0.87 |
| Saw 2, rolling | 6 | a 198.5, 217.4; b 26.9, 48.5, 116.0, 184.6 |
| Saw 2, parked behind pillar 2 | 3 | b 109.3, 227.9; c 23.08 |
| Floor saw 3 | 2 | c 62.97, 92.87 |
| Shaft, falling, top of the picture | 0 | |
| **Cleared** | 1 | c 126.2 |

Lives in c: (1) runs on from b, † 0.87; (2) 2.49 † 23.08; (3) 25.67 † 62.97, first on the lower floor with all six; (4) 67.15 † 92.87; (5) 96.09 cleared.

### Winning route (life c 5)

| Time | Input | What happens |
|---|---|---|
| 96.09–97.95 | Right (held since before) | all six against pillar 1; saw 2 starts 96.41 |
| 97.85–97.94 | + Jump | all six on top of pillar 1: A at 536, the others 487–507 |
| 97.95–103.5 | nothing | saw 2 passes under them (it comes out on the right at ≈ 101) |
| 103.51, 104.81, 105.78 | Right, three short taps (0.07–0.14 s) | they drop off the pillar **behind** the saw: first A and B, then C, D, F; E is still on it at 541 |
| 107.25–107.69 | Right + Jump | A over pillar 2 in one jump, to 1099 (saw 2 is almost at its end); B to 887, just before it; E off pillar 1 |
| 108.36–108.82 | Right + Jump | B over pillar 2 to 1091; A off the right end of the ledge |
| 109.62, 110.53 | Right, short taps | bring C and F to ≈ 913, a jump away from pillar 2 |
| 111.10–111.46 | Right + Jump | C and F onto the top of pillar 2; B off the right end |
| 112.27–112.67 | Right + Jump | C and F down on the far side (≈ 1125); D at 910 |
| 113.80–114.20 | Right + Jump | D onto pillar 2 (979), C and F at 1221 |
| 115.04–115.47 | Right + Jump | E onto pillar 2 (981), D down behind it, C and F off the right end |
| 116.14–118.7 | Right + Jump, then Right held | D and E off the right end; those below wait at the right wall |
| 118.72–123.04 | Left held | all to the left along the floor, all six gather at the right side of the block (centre 789) by ≈ 122.4 |
| **123.06–123.13** | **Jump alone** | saw 3 comes up 123.13; the fastest (A, B) land on the edge of the block, others come down beside it; it runs 123.57, sinks 124.06 |
| 124.09–124.20 | Jump, then Left | A and B over the block, land at centre 661 and 713 (saw 3 has just gone); C, D, E now on the block, F beside it |
| 124.2–125.4 | nothing | waits |
| 125.43–126.2 | Left held | A runs from 661 |
| **125.73–125.85** | + Jump | **A jumps at centre ≈ 510**, shaft opens under him 125.84, over it, **into the door 126.17–126.20** |

### Observation versus inference

- **Solid:** geometry; six (counted apart at c 18.23 and 126.13); the table of the six; the speeds and end points of saws 1–3; one dies = all die; one in the door = cleared.
- **Checked by predicting positions and comparing with the frames.** One model for all six (table above, gravity 2350, braking 2100, body 21 wide and 40 high, the solids above), start positions given, button times free within ± 0.02 s:
  - fitting windows (c 14.6–17.7, 18.3–19.9, 44.7–46.4, 54.2–57.2): 2.4 px r.m.s.;
  - windows **not** used for fitting, rounded numbers: c 108.3–109.6 (150 boxes) mean error 2.4 px in x, 1.7 in y, 90 % within 4.8 / 4.4; c 110.45–112.2 (224 boxes) 2.3 / 1.3, 90 % within 4.5 / 3.1. Clearing run c 125.35–126.2: A 1.0 / 1.0 (worst 3.1), B 0.7 / 0.9, C 4.7 / 1.4, F 2.0 / 1.1.
  - the clearing life as one chain c 96.06–118.7 (each piece starts where the model ended, corrected only to the boxes at rest): the model names all six at every halt; mean of |x| + |y| error 2–8 px per piece, 11–19 px in two pieces (107.2–109.6, positions of D and F there not separable from their neighbours) D falls off the block 0.05 s too early in the model there (his start on the block is not known to better than ≈ 6 px), so D and E do not count as checked in that window.
  - Saw 2: straight line at 71 px/s, worst error 6.7 px over 700 px (4 lives at full rate; a and b the same). Saw 3: worst 3.0 px. Shaft: 300 px/s, five frames.
- **Inferred:** the trigger lines at 441 are read as "front edge of the first one at a cell line" (saw 2: four lives at full rate within ± 2 px and the coarser lives of a, b I worked out within ≈ ± 5; shaft: one life). In every life the first one was A, so "any Nib" and "Nib A" cannot be told apart.
- **Inferred:** trigger of saw 3 = being off the ground beside the block. By numbers "Jump pressed while one is at the block" fits as well, 3 of 3.
- **Inferred:** the multipliers (2, 1.5, 0.75, 0.625; 0.75, 0.6, 0.45, 0.2) are rounded from the fits (walk 488, 366, 181–183, 148–152; fall 448, 359–363, 266–273, 120). D's fall limit fits 522–534, a round 0.9 × 600 = 540 is possible.
- **Inferred:** the shaft kills. Nobody fell into it.
- **Correction of the first impression:** they do **not** start side by side but on one point; the pillars do not separate them, they gather them; nothing hangs down or falls from the ceiling, the two slabs are fixed.

### UNKNOWN

- How far from the block a jump still sets off saw 3 (789 does; 1230 and more does not; nothing between was tried alone).
- Whether saw 3 comes up a second time in one life after longer than ≈ 2 s, or when somebody comes from the left.
- Whether the shaft also opens for a slower one alone, and what falling into it does.
- What happens to saw 2 if nobody ever reaches x 441 (nobody waited at the start).
- Exact size of the killing circle of the saws (contact of the drawn body by ≈ 0–7 px kills; no finer).
- Whether a Nib other than A may enter the door (nothing speaks against it; not seen).
- Whether the clear waits for anything else, e.g. somebody dying in the 0.03 s in which the first one touches the door.

---

## S5 (five shafts side by side, five Nibs on one set of buttons, everybody floats down slowly and jumps very high; each trap sits in one shaft only, but one death kills all; a hidden button under the start block of shaft 5 takes away the teeth in shaft 1) — cleared by the owner through the door (recording `b10_play2_r01_c04`)

Times are seconds of the chunk (slice `l40_s5`, 175–229). HUD five squares. **7 lives, 6 deaths, 1 clear**: copy 5 is in the door at **224.31** (life 7, on screen from 213.13 = 11.2 s).
"Skip >>" is on offer from ≈ 203.4, never used. Teeth close the door 224.31, the door sinks away 224.85–225.0, advertisement from 226.5 (the picture standing on its head at 225.9–226.4 is the phone turning for the advertisement, not the game).
Recording: one hole inside a life, 197.49–197.83. Positions are screen px (play x = x − 160), ± 3.
**Shaft coordinates:** the five shafts are identical and 240 px apart, so x is given as **rx = distance from the shaft's own left wall**. Left walls at x 249, 489, 729, 969, 1209 (play **89, 329, 569, 809, 1049**).
"Head" = top of Nib's picture, feet = head + 40. "Centre" = middle of the picture.

**In one breath:** five shafts, a Nib on a block at the top of each. He steps off the block: on the right side there is a ledge with teeth, on the left it looks free. As soon as he drops, the ledge changes sides, so the left is death and the toothed right is the way. Everybody then sinks slowly, like with a parachute. Halfway a saw comes out of the right wall in shaft 2 only, and in shaft 5 only a small button grows out of the underside of the start block, behind his back. Near the bottom a block comes out of the right wall in all shafts, and 0.8 s later teeth cover the whole floor of shaft 1. The only door is in the floor of shaft 5, but if the Nib in shaft 1 touches the teeth, all five die. So: land on the block, jump from it (the jump is three times as high as usual) up to the left until the Nib in shaft 5 hits the button with his head: the teeth in shaft 1 go. Sink again, this time on the right: the block slides away to the middle and grows a spike; pass it on the right, land, walk left into the door.

### Geometry (one shaft; all five the same except where named)

| Element | rx | y | Notes |
|---|---|---|---|
| Shaft | 0–143 (3 tiles) | 49–480 (9 tiles) | solid walls, ceiling and floor. His centre stops 10 from a wall (133 on the right) |
| Start block | 48–95 | 97–143 | solid. Only 8–9 px free above his head |
| Ledge with teeth, at the start | 95–143 (right) | teeth 129–137, body 137–191 | solid body, three teeth |
| the same after R40-5-2 | 0–48 (left) | same | his centre stops at 59 on its right side |
| Lower block, after R40-5-5 | 95–143 (right) | 384–431 | solid, he stands on it (centre 121–133, head 346) |
| the same after R40-5-8 | **48–95** (middle) | same | a gap of 48 on either side |
| Spike on it, after R40-5-9 | 63–77 (one tooth, in the middle) | 369–384 | |
| **Shaft 1**: floor teeth | 0–143, the whole floor | 466–480 | only shaft 1 |
| **Shaft 2**: saw | 117–143 (half of a disc of 48, the other half in the right wall) | 240–289 | only shaft 2 |
| **Shaft 5**: button | 57–86 | 143–163 (20 out), pressed 143–149 (6 out) | only shaft 5; in the middle of the start block's underside; terrain colour, no cap |
| **Shaft 5**: pit with the door | 48–95 | 480–529 (one tile deep) | door 34 wide (rx 52–87), top 486; its frame closes the pit in the picture, he sinks through it |
| Spawn | centre 70 | feet 97 | forms on the spot |

```
rx     0    48    95   143            0    48    95   143            0    48    95   143
y  49  +--------------+               +--------------+               +--------------+
y  97  |    [start]    |  N on it     |    [start]    |              |    [start]    |
y 129  |    [     ]/\/\|              |/\/\[     ]    |              |/\/\[     ]    |
y 143  |          [LEDG|  swap ->     [LEDG]==btn==   |  (btn: S5)   [LEDG]          |
y 191  |               |              |               |              |               |
y 240  |               |              |            (saw  (S2)        |               |
y 289  |               |              |            (  |              |      /\       | 369
y 384  |               |              |          [BLOC|  slide ->    |    [BLOC]     |
y 431  |               |              |               |              |               |
y 466  |               |              |/\/\/\/\/\/\/\/|  (S1)        |               |
y 480  +----[door]-----+ (S5)         +---------------+              +---------------+
         at the start                   on the way down                after the button
```

### How the five Nibs move

- **One Nib five times.** Same buttons, same place in the shaft, same picture. In every one of the 765 frames in which all five can be seen they stand in the same capture pixel (1 capture px = 2.9 px); in the other frames of living Nibs (start and jump top: hidden by the pause button or "Skip") the ones to be seen agree too. Nothing ever sets them apart until copy 5 sinks into the pit.
- The geometry is the same for all of them all the time (the ledge and the block move in all shafts in the same frame), so they cannot get apart. Whether they would, if one alone were stopped by something: UNKNOWN.
- **If one dies, all die.** The first bursts; the others **freeze in the air at once** (they do not fall and do not obey), the picture trembles, and they burst one after the other **0.3–0.5 s later in changing order**: life 2: 1 (189.33), 2 + 3 (.66), 4 (.74), 5 (.78); life 3: 1 (198.85), 4 + 5 (199.28), 3 (.32), 2 (.36); life 5: 2 (205.52), 5 (.82), 1 (.89), 4 (.92), 3 (.99); life 6: 1 (211.38), 5 (.69), 2 (.75), 3 + 4 (.82).
- **Only copy 5 has a door, and it is enough:** the others stood on their floors (centre 90) and nothing was asked of them.

### Rules

| R-ID | Rule | Trigger | Behaviour | Evidence |
|---|---|---|---|---|
| **R40-5-1** | **Slow fall** | always, from the first step | falls with **90 px/s** at most (usual 600), reached at once | straight-line fits over 1–4 s in 6 lives: 89.8, 89.8, 89.8, 89.8, 89.9, 90.1; never more than 1.8 px off the line |
| **R40-5-2** | **The ledge changes sides** (all shafts) | he has left the start block, on **either** side, and his **head passes 64–65** (feet 105, 8 under the block's top) | right ledge with its teeth goes into the right wall, the same ledge comes out of the left wall, **48 px in 0.10 s**, both at the same time; stays | 7 of 7 lives: 178.53, 184.09, 194.79, 201.97, 203.90, 207.29, 213.52. Left 2 ×, right 5 × |
| **R40-5-3** | Button comes out (shaft 5) | his **head passes 200** (feet 240) going down, at any x (seen at 59, 61, 104, 134) | 20 px out, down from the block, in 0.05 s | 5 of 5: 185.60, 196.28, 205.42, 208.81, 215.04 |
| **R40-5-4** | **Saw from the right wall (shaft 2)** | the same line, first seen one frame (0.03 s) later (head 203) | out **26 px in 0.10 s**, stays **0.35–0.40 s**, back in 0.10 s; from first to last sight 0.55 s. **Once per life** (he came past again at 218.2 and 221.4: nothing) | 5 of 5: 185.65–186.20, 196.32–196.88, 208.86–209.38, 215.09–215.64; killed in life 5 (205.52) |
| **R40-5-5** | **Block from the right wall (all shafts)** | his **head passes 313–315** (feet 354) going down, at any x (54–61, 134) | 48 px in **0.10 s**, stays; does not hurt from above: he lands on it | 4 of 4: 186.87, ≈ 197.58 (in the hole of the recording), 210.07, 216.27 |
| **R40-5-6** | **Teeth on the whole floor of shaft 1** | **a clock: 0.77 s after the block** (0.78, ≈ 0.74, 0.78, 0.76) | up in 0.04–0.06 s, stay | 4 of 4: 187.64, 198.32, 210.85, 217.02. No line: twice he was standing still on the block (head 346), twice sinking (head 383, 386) |
| **R40-5-7** | **Button: takes the teeth away** | copy 5 comes up from below under the start block with his **head between 191 and 180**, centre 84 → 76. That is 17–28 px **under** the drawn button | button in to 6 px within one frame, stays in; teeth of shaft 1 down in the same moment, gone in 0.07 s, for good | life 7, 220.52–220.54 (teeth gone 220.60) |
| **R40-5-8** | **The block slides to the middle (all shafts)** | after the button, **1.50 s later**, his head at 279 (feet 319) at the right wall. Clock or line: see UNKNOWN | **48 px to the left in 0.10 s** (≈ 500 px/s), stays | life 7, 222.03 |
| **R40-5-9** | **A spike on top of the block (all shafts)** | **0.50 s after the slide**, his head at 324 (feet 364) | 15 px up in 0.05 s, stays | life 7, 222.53 |
| **R40-5-10** | What kills | feet **≈ 8 px deep** in the teeth of the ledge (feet 137, teeth from 129), feet 474 in the floor teeth (from 466), body 11 px deep in the box of the saw while it comes out | burst | ledge teeth lives 1, 4 (all five at once, each on his own teeth), floor teeth 2, 3, 6, saw 5 |
| **R40-5-11** | Door | copy 5 sinks into the pit with 90 px/s and is taken when his feet are at **≈ 503** (17 below its upper edge) | teeth close, all over | 224.31 |

Not triggered again in life 7 although he crossed their lines a second and third time: ledge, saw, button coming out, block. After the first landing he jumped once straight up at the right wall (217.23) and sank past 279 and 324 again: the block did **not** move. So R40-5-8 and R40-5-9 need the button first.

**What follows from the numbers.**
- The teeth of shaft 1 cannot be beaten by speed: from the block's line to the floor he needs 126 px = 1.4 s, the teeth need 0.77 s.
- The button can only be reached from the lower block: jump top there is head 160; from the floor it would be ≈ 254.
- At the saw's line he must not be at the right wall: dead at centre 134, alive at 104 (then moving left), 61, 59.
- On the last way down he must be on the right (or left) of the middle: the block slides under the middle and has a spike.
- Left and right gap beside the middle block are both 48 wide. Only the right one was used.

### Nib's movement compared with the usual

| | here | usual |
|---|---|---|
| walk, on the ground and in the air | 244 (fits 233–256 over 3–9 frames) | 244 |
| glide after letting go | 12–14 px (about 2300 px/s² braking), in the air too | ≈ 10–20 |
| **jump** | **rises 186 px in 0.37–0.40 s** (346 → 160), start speed **940–960 px/s**. 2 of 2 | 57 px in 0.23 s |
| button held 0.13 s or 0.47 s | the same height | |
| gravity on the way up | 2300–2400 | 2400 |
| **fall limit** | **90 px/s** | 600 |
| jump in the air | nothing (pressed at 205.06 and 205.40 while sinking) | |
| jump from the start block | bumps the ceiling after 8 px | |
| support beyond an edge | feet still carry with the centre 4–7 px past the edge | ≈ 4 |

### Attempts

| # | Appears | First burst | Killed by | How far |
|---|---|---|---|---|
| 1 | 176.38 | 178.88 | ledge teeth, all five | steps off to the left |
| 2 | 180.37 | 189.33 | floor teeth, **shaft 1** | right; to the left past saw and block; stands on the block 187.19–188.2; off it to the left |
| 3 | 192.51 | 198.85 | floor teeth, shaft 1 | right, then down the left side, past the block |
| 4 | ≈ 201.2 | 202.31 | ledge teeth, all five | steps off to the left |
| 5 | 203.63 | 205.52 | **saw, shaft 2** | right, stays at the right wall |
| 6 | 206.95 | 211.38 | floor teeth, shaft 1 | as 3 |
| **7** | 213.13 | — | **cleared 224.31** | below |

A new life came only after a press of any button (last press 0.07–0.13 s before the bits fly together, new Nib ≈ 0.3 s after that). Presses in the first ≈ 0.8 s after the death did nothing.

### Winning route (life 7)

| Time | Input | Nib (centre rx, head y) | What happens |
|---|---|---|---|
| 213.30–213.63 | Right | 70 → 133, 57 → 74 | off the start block to the right; ledge swaps 213.52 |
| 213.63–214.07 | none | 133, 74 → 114 | sinks at the right wall |
| 214.07–214.43 | Left | 133 → 107 → 81, 117 → 160 | goes to the middle (held at 107 by the side of the start block until his head is under it, 143) |
| 214.74–214.80 | Left | 81 → 59, 179 → 189 | further left |
| 215.04 / 215.09 | none | 59, 200 / 203 | **button out (5), saw out (2)** far from him |
| 215.51–215.67 | Right | 59 → 110, 249 → 269 | back to the right |
| 215.88–216.04 | Right | 110 → 133, 280 → 294 | above the place of the block |
| 216.27 | none | 133, 314 | **block comes out** under him |
| 216.55 | none | 133, 346 | lands on it; waits; **teeth in shaft 1 at 217.02** |
| 217.22–217.34 | Jump | 133, 346 → 160 → 346 | straight up, no use; lands again 219.69 |
| 220.25–220.72 | **Jump**, 0.04 s later **Left** | 133 → 59, 346 → 160 | up to the left; at 220.53 (rx 84 → 76, head 191 → 180) **button pressed, teeth of shaft 1 gone** |
| 220.95–221.96 | Right | 59 → 133, 183 → 274 | back to the right wall, sinks along it |
| 222.03 | none | 133, 279 | **block slides to the middle** |
| 222.53 | none | 133, 324 | **spike on the block** |
| 223.80 | none | 133, 440 | past the block on the right, lands on the floor in all shafts |
| 223.83–223.96 | Left | 130 → 97, 440 | walks left, glides to 90 |
| 224.06–224.31 | none | 90 → 87, 440 → 463 | copy 5 loses the floor at rx 90 and sinks into the pit: **door**. Copies 1–4 stand at 90 |

### Check of the model

A small simulation with the table's geometry, the lines and clocks above, 244 / 90 / 960 / 2400 and support 7 px past an edge:
- **His measured x and the jump presses given, height predicted for the whole life:** all 7 lives, 1066 frames: median error **0.6 px, 90 % ≤ 2.7, 95 % ≤ 3.4**, largest 36 (one frame at the start of a jump = 0.04 s). With a fall limit of 88 or 92: 90 % ≤ 6.9 / 6.5; 86 or 94: 11.7 / 11.9. Support 4 px: he falls off the start block a second too early in life 2.
- **Only the buttons given, nothing measured:** 6 of 7 lives come out right (x median ≤ 2.4 px, 90 % ≤ 6.4; all landings and the button press included). Life 2 fails: he teeters on the very edge of the start block at 183.0, where 3 px decide.
- Predicted moments of the ledge swap (line 67) are within 0.05 s of the seen ones in all lives, of the block (line 316) within 0.04 s.
(Fall limit, jump and support were tuned on these same lives; there is no second recording.)

### Observation versus inference

- **Solid (4–7 lives):** copies move as one, one death kills all, freeze and delay, slow fall, ledge swap, button coming out, saw, block, teeth of shaft 1 and their clock, geometry.
- **One life only:** the button and what it does, the slide, the spike, the way past the block, the door, the height of the jump (2 jumps, same life).
- **Inference:**
  - The small piece in shaft 5 is a **button**: it goes in when he comes up under it and the teeth of shaft 1 go in the same frame. That he presses it 17–28 px before his picture touches it suggests a trigger field larger than the drawing; one tile under the start block (rx 48–95, y 143–191) would fit both the press (head 191 → 180) and the first jump at the right wall that did nothing (centre 133).
  - The lines count for the common Nib; which of the five the game asks cannot be told, they are all in the same place.
  - The ledge that goes and the one that comes may be two pieces or one; it looks like two.

**UNKNOWN**
- R40-5-8: **clock (1.50 s after the button) or line (feet ≈ 319 after the button)**; R40-5-9: clock (0.50 s after the slide) or line (feet ≈ 364). One life, both fit. The round numbers speak for clocks.
- How wide the button's field is, and whether it can be pressed from the side or while sinking.
- What happens if he sinks on the left after the button (whether the block slides the same way), and whether the spike kills (nobody touched it; the ledge and floor teeth do).
- Whether the block hurts or pushes when it comes out or slides into him.
- Whether the saw's other half in the wall and its back movement kill; where exactly its edge is (one death).
- Whether the ledge teeth on the right would have killed before the swap (never touched, they are always gone in time).
- What happens if copies get apart; whether copies 1–4 could still die while copy 5 is in the pit.
- Whether the door also takes copy 5 from the left side of the pit.
