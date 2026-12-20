# Reference L25 — measured notes (Batch 05, owner's play, passive recording)

Status: **5 / 5 stages measured** (recording 2026-12-20 19:22–19:30; the owner played and cleared all five, Claude recorded
passively). The lead checked key events of every stage on the frames ("Cross-check" below).
Captures: `~/qaplay-runs/batch05/b05_l23_c06–c07` on the home Mac only (not in git). **The chunk names say `l23` because the
recorder ran on from L23; their content is L25.** "c06" and "c07" below mean these chunks. These notes are meant to be enough
without the video. Scripts named in the stage sections sat in a session scratch folder and may be gone.

## Level summary: "Updown" (the map's sign; reference Part 2, door 9)

One idea, five rules: climb up one side on dashed platforms, get down the other, and distrust the platforms: some are drawn but not there, some leave.

| Stage | Idea | Attempts | Deaths | R-IDs |
|---|---|---|---|---|
| S1 | Up the right ladder, over a beam that splits, down the left ladder: spikes on the block's face, one fake platform | 4 | 3 | R25-1-1…6 |
| S2 | Four towers with ladders and open shafts; a floor spike waits under the next shaft, then becomes an arrow that chases up the last ladder; a block shuts the corridor | 4 | 3 | R25-2-1…9 |
| S3 | A pit that is always exactly under Nib; false tiles, a platform that slides away, a tile that drops, a step that helps at the end | 11 | 10 | R25-3-1…7 |
| S4 | Two spiked walls close in, the door runs to the middle, a step blocks the way back, the floor splits beside the door | 2 | 1 (own slip) | R25-4-1…6 |
| S5 | No floor: a ring of platforms around a block up to the door; fake platforms, a platform that slides off, a box, a saw, a bridge that helps | 10 | 9 | R25-5-1…7 |

Total: 31 attempts, 26 deaths, 5 clears, 35 R-IDs. By count the game's death counter should read 845 on the next map (819 before): not read yet.

Common to the stages (each measured separately):
- **No level-wide rule was seen:** no platform reacts to being stood on or jumped on. Every change is a trap with its own trigger, mostly Nib's x position.
- Dashed platforms are **one-way**: up through them, land on top. Nib never dropped down through a real one; he goes down by walking off an end or by an
  open shaft.
- **Fake platforms** look the same as real ones and have no collision: S1 (1), S3 (2 single tiles), S5 (2). They caused 6 of the 10 deaths in S3 alone.
- Helpers look like traps too: the last step in S3, the bridge in S5.

**Movement: Part 1's** (walk ≈ 242–245 px/s, 57-px ballistic jump, Jump button normal). **So of L21–L25 only L21 has the cell movement**: the owner's
option A (2026-12-20) holds for the whole batch. Level 025 uses P-S2.

**Evidence limits:** S4 was cleared on the second attempt, so each of its traps was seen once: positions and speeds are measured, triggers are inference. The exact kill
shapes are UNKNOWN in all stages.

## Method and units

Same frame of reference as L20–L24: screen px of the 1600 × 720 landscape capture, capture scale 0.35 (one capture px =
2.86 screen px: positions ± 3 px), ≈ 33 ms between samples. Movement: `tools/research/nib_motion.py` on both chunks.

| Chunk | Time (s) | Screen |
|---|---|---|
| c06 | 0–1 | map, sign "Updown", death counter 819 |
| c06 | 2.3–61.4 | **S1**, then an ad (≈ 63–116) |
| c06 | 117.7–198.7 | **S2**, then an ad |
| c07 | 1.1–85.8 | **S3**, then an ad (≈ 87–112) |
| c07 | 114.5–146.2 | **S4** |
| c07 | 149.6–234.0 | **S5** |

## Cross-check by the lead (frames read)

- S1: 18.4–18.7 (top spikes, a2 dies), 30.6–30.9 (beam splits), 41.9–42.2 and 60.1–60.7 (falls through the fake platform), 55.4–55.7 (face spikes): confirmed.
- S2: 139.2–140.2 (tower 3's spikes vanish, floor spike slides under shaft 2), 165.5–168.5 (block and arrow), 169.6–170.4 (launch up ladder 4), 186.4–187.0 (bait),
  194.4–194.8 (a4 off the ladder in time): confirmed.
- S3: 9.8–10.3 (false tile, pit under Nib), 35.0–35.4 (false top-left tile), 59.6–60.3 (platform slides away), 82.0–82.4 (tile drops), 85.2–85.9 (helper step, door): confirmed.
- S4: 122.2–122.7 and 128.6–129.0 (left wall starts, stops), 141.6–143.3 (door runs, step rises), 143.4 (right wall), 145.8–146.3 (floor splits, door): confirmed.
- S5: 153.4–154.1 (half slides off, low block shrinks), 156.6–156.8 (falls through the fake row), 213.3–214.2 (box), 217.0–217.5 (saw), 218.5–219.1 (bridge), 233.7–234.7 (door): confirmed.

---

## S1 ("Updown": climb the right ladder, cross a beam that opens, go down the left ladder past a fake platform) — cleared by the owner (recording `b05_l23_c06`)

Owner's play, recorded passively. The chunk name says l23, but this is **L25**; the map sign (0.09 s) reads **"Updown"**.
Times are c06 s or ms. Window: map until ≈ 1 s, purple transition, spawn shown from ≈ 2.1, Nib standing from **2.25**; Nib gone into the
door at **61.35**; ad from 62.9. **4 attempts, 3 deaths, clear.** Spawn to clear 59.1 s; clearing attempt 44.03 → 61.35 = 17.3 s.
Sampling: every recorded frame (≈ 33 ms), boxes from the blue channel, ± 3 px. No recording hole longer than 85 ms during play.
Nib: walk 242 px/s, 57-px ballistic jump, box 14–17 × 40 standing, up to 29 wide running or jumping. Controls and gravity stay normal.

**Layout at rest** (4.14 s, pixel rows read; screen px)

| Element | x | y | Notes |
|---|---|---|---|
| Play area | 160–1440 | | open edges; the right edge kills (R25-1-1) |
| Right block | 1257–1440 | 97–383 | solid; top reachable from the ladder (R25-1-2) |
| Left block | 160–343 | 97–383 | solid; top never visited |
| Beam | 489–1111 | 97–143 | one piece at first; opens at 777–823 (R25-1-3) |
| Right floor | 1160–1440 | 480–577 | spawn |
| Left floor | 160–423 | 480–577 | door |
| Pit | 423–1160 | no floor | deadly (R25-1-6) |
| Door | 249–297 outer, 254–291 inside | 431–480 | on the left floor |
| Spawn | box 1320–1337 | feet 480 | |

Dashed platforms: 6 px thick, six dashes of ≈ 12 px, 88 px wide, zigzag in two columns per side, ≈ 48 px (47–49) between rows:

| Top y | Left outer, x 349–437 | Left inner, x 443–531 | Right inner, x 1069–1157 | Right outer, x 1163–1251 |
|---|---|---|---|---|
| 97 | | 443–486 (3 dashes, then the beam) | 1114–1157 (3 dashes, beside the beam) | |
| 143 | yes | | | yes |
| 191 | | yes | yes | |
| 240 | yes | | | yes |
| 289 | | yes | yes | |
| 337 | yes | | | yes |
| 383 | | **yes, FAKE (R25-1-5)** | yes, solid | |
| 431 | | **none** | | yes |

The picture is a mirror image except for the bottom: the right side has a 431 step, the left side does not.

Colours (RGB): air (200, 131, 93), terrain, platforms and spikes (34, 50, 159), door inside (200, 200, 200), Nib black.

```
y 97   [LEFT ]      ---[========= beam 489-1111 =========]---      [RIGHT]   gap opens 777-823
y 143  [block]>---                                            ---  [block]
y 191  [     ]>     ---                                  ---       [     ]   > = spikes, left block's
y 240  [     ]>---                                            ---  [     ]       inner face
y 289  [     ]>     ---                                  ---       [     ]
y 337  [     ]>---                                            ---  [     ]
y 383               ---FAKE                              ---
y 431    [DOOR]                                               ---      N
y 480  [=========]                pit                       [=============]
x      160   343 349-437 443-531                 1069-1157 1163-1251 1257 1440     floor ends 423 / begins 1160
```

### Rules

| R-ID | Trap | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| R25-1-1 | **Open right edge** (kills) | Nib leaves the play area at x 1440, floor level | He is cut off at the side band and bursts. Nothing else was near | a1, last box 6.78, burst 6.83 |
| R25-1-2 | **Spikes on top of both side blocks** (kill) | Nib on top of the right block: centre x passes ≈ **1365** (1361 no, 1370 yes). One attempt | Spikes come out of the whole right top (1257–1440) **and at the same moment** of the left top, there only x 160–294 (297–343 stays bare). Tips ≈ 8 px out in the first frame, full ≈ 14–17 px one frame later; one spike per ≈ 15 px. Nib bursts within ≈ 33 ms: no time to react | a2, first spikes 18.579, burst 18.612. He had stood still at centre 1313 for 0.44 s (17.94–18.38) and nothing came |
| R25-1-3 | **The beam opens** (drops Nib into the pit) | Nib's centre x passes ≈ **860** walking left on the beam (a3: 864 no, 856 yes; a4: 864 no, 856 yes). Not time: a4 stood at centre 868 for 0.33 s first | The gap starts at its right end x 823 and grows **left**: left edge 814, 802, 794, 782, 777 in successive frames: ≈ **46 px in ≈ 0.14–0.17 s** (≈ 270–350 px/s). Final gap **777–823**, the full beam thickness. Right part stays 823–1111, left part 489–777. Stays open for the life | 30.743 (a3), 53.236 (a4), frame for frame the same |
| R25-1-4 | **Spikes on the left block's inner face** (contact not tested) | Nib drops off the left end of the top platform (x < 443). First visible when his feet are at 103, i.e. just below 97, ≈ 0.07 s after his box has left the platform. Exact condition UNKNOWN (see below) | Spikes along the whole face, y 97–383: tips at x 345, 345, 351, **360** in successive frames: ≈ 17 px long, full in ≈ 0.1 s. They cover the first dash (349–360) of the outer platforms, so 363–437 is left to stand on. They stay out for the life | 34.939 (a3), 55.604 (a4) |
| R25-1-5 | **Fake platform**, left inner, y 383 | — | Drawn like all the others, stays drawn, but Nib **falls straight through**: feet 374 → 389 → 409 → 429 without a pause. Its mirror image on the right (y 383) is solid (three landings: a2 10.04, a3 21.35, a4 45.77) | a3 42.05–42.15, his whole box (443–471) over it; a4 60.27–60.33, box 437–466 |
| R25-1-6 | **Pit** (kills) | Nib falls below the screen between the floors | He is drawn over the buttons, reaches the screen bottom (y 720) and bursts there | a3, below the floor top from ≈ 42.24, burst ≈ 42.69 |

**Platform rules (all attempts).** One-way: Nib jumps up through a platform and lands on it. He never passed *down* through a solid one; there
was no drop-through input. He goes **down by walking off the open end and steering back** to the other column. No platform moved,
dropped or vanished: a frame-by-frame terrain comparison shows only the changes in the table. Each row is ≈ 48 px, so
the 57-px jump clears it by ≈ 9 px. A few px of overlap with the end dash is enough to stand (box 1151–1166 on 1163–1251, 14.4–14.9 s).

### Attempts (death time = first frame of the burst)

| Attempt | Nib at spawn | Death | Cause | Last box |
|---|---|---|---|---|
| a1 | 2.25 | **6.83** | Jumped once, then walked right off the open edge (R25-1-1) | 1429–1440, on the floor |
| a2 | 8.40 | **18.61** | Climbed the right ladder to the top, went **right** onto the block: spikes (R25-1-2) | 1360–1380, feet 97 |
| a3 | 19.95 | **42.69** | Climbed, crossed the opened beam, went down the left ladder, through the fake platform into the pit (R25-1-5, R25-1-6) | 374–391, at the screen bottom |
| a4 | 44.03 | **cleared 61.35** | | door |

Nib is back ≈ 1.3–1.6 s after a death with everything reset (beam closed, spikes in).

### Solution (owner, a4)

1. 44.66 walk left, then one jump per row (take-off → landing): 44.90 → 431 (45.20), 45.46 → 383 (45.77), 45.97 → 337 (46.23),
   46.40 missed, back on 337, 47.07 → 289 (47.38), 47.52 → 240 (47.82), 48.02 missed 191, touched 240's left end and slipped to 289 (48.69),
   48.72 and 49.29 straight jumps beside 240, back on 289, 49.89 → 240 (50.19), 50.36 → 191 (50.66), 50.96 → 143 (51.26), 51.43 → 97 (51.73).
2. 51.73 run left on the beam, stop at 863–877 (52.80), go on at 53.20: the beam opens at **53.24**. He lets go and stops at the edge (823–837).
3. **53.87** jump left over the 46-px gap, land at 54.31 (714–734). Run on to the left end.
4. 55.54 off the end at x 443, the spikes come out at **55.60**; land on 143 at 55.71 (389–403).
5. Down the zigzag: right end → 191 (56.21), left end → 240 (56.74), right → 289 (57.24), left → 337 (57.78). Waits there until 60.03.
6. 60.03 walk off the **right** end of 337, then hold **Left** in the air from **60.23** (feet 360). He passes the fake platform at 60.30 and lands
   on the left floor at **60.43** (box 406–426).
7. Walk left into the door: gone **61.35**.

**Tightest margins.** Step 6: when he lands, his centre is **≈ 7 px** inside the floor edge (416 against 423). Pressing Left at feet 360
was enough; a3 pressed Left at feet 509, already below the floor top (480), and died. Step 2: the gap is fully open ≈ 0.14 s after the trigger, in which a running
Nib covers ≈ 33 px, so his centre reaches the edge (823) just as it is open. Spikes: smallest distance from box to tips 23 px (left edge 383, a3 on 240).

### Observation versus inference

- **Solid:** layout; the beam's trigger and motion (two attempts, same frames, with a standing-still counter-example); the fake platform (two attempts).
- **One attempt only:** spikes on the block tops. Position is the best reading; a timer of ≈ 0.74 s from landing on the block would fit too.
- **R25-1-4 trigger:** centre x was 421 no / 417 yes in a3 and 414 no / 407 yes in a4, so one x line fits only within the ± 3 px error; "feet
  below the platform top" fits both. Not a timer from the beam (4.20 s and 2.37 s later), and standing at 451–466 for 0.47 s (a3) gave nothing.
- **Inference:** the idea of the stage is "up one side, down the mirrored side": the left ladder looks like the right one, but its last
  step is fake and the 431 step is missing.

**UNKNOWN**
- Do the left-face spikes kill? Nobody touched them (by analogy with the top spikes: yes).
- Does the left block's top have its own trigger? Nobody went there. Is the bare strip 297–343 on it safe?
- Can Nib survive the top spikes by jumping at the trigger?
- Does the beam also open when Nib crosses x 860 in the air, or from the left?
- Is the left edge (x 160) deadly? Not tried in S1.
- What if Nib misses the beam gap: he would fall into the pit (inference, nobody fell there).
- Is there a faster way down, jumping from a higher left platform directly to the floor? Not tried.

---

## S2 (four towers with ladders; tower tops grow spikes; the floor spike follows below, then becomes an arrow that chases Nib up the last ladder) — cleared by the owner (recording `b05_l23_c06`)

Owner's play, recorded passively. Times are c06 s or ms. Window: iris opens 117.44–117.64, Nib standing from **117.68**, Nib gone into
the door at **198.70**, next transition from ≈ 200.3. **4 attempts, 3 deaths, clear.** Spawn to clear 81.0 s; clearing attempt 171.94 → 198.70 = 26.8 s.
Sampling: every recorded frame (≈ 33 ms), boxes from pixel classes, ± 3 px. Recording holes: 149.94–150.22, 160.18–160.41, 175.45–175.70,
192.19–192.48, 199.90–200.14 (s); 133.40–133.57.
Nib: walk 242 px/s, 57-px jump, 14 × 37–40 standing, falls at up to ≈ 600 px/s in the shafts. Standing "box" below = left–right x, centre = middle.

**Layout at rest** (124.6 s, pixel rows read). All towers top **143**, bottom **529**; floor **577**; corridor 529–577 (48 high, Nib 40).

| Element | x | y | Notes |
|---|---|---|---|
| Left wall | 160–249 above y 529; 160–200 in the corridor | | corridor has a 49-px pocket 200–249 left of ladder 1 |
| Ladder 1 | 251–294 | rungs, see below | touches the left wall; spawn is under it |
| Tower 1 (one block) | 297–391 | 143–529 | |
| **Shaft 1** | 391–440 | open, 49 wide | |
| Tower 2 left / ladder 2 / right | 440–537 / 540–580 / 583–680 | 143–529 | |
| **Shaft 2** | 680–729 | open | |
| Tower 3 left / ladder 3 / right | 729–823 / 826–869 / 871–969 | 143–529 | |
| **Shaft 3** | 969–1017 | open | |
| Tower 4 left / ladder 4 / right | 1017–1111 / 1114–1157 / 1160–1257 | 143–529 | |
| **Shaft 4** | 1257–1303 | open | |
| Right wall | 1303–1440 above y 480; from 1400 in the door room | | door room 1303–1400, y 480–577 |
| Door | 1303–1351 outer, 1309–1346 inside | 529–577 | on the floor |
| Floor spike | 311–329, tip 320 | 560–577 | under tower 1. One spike, 18 × 17, terrain colour, kills |
| Spawn | box 266–280 | feet 577 | on the floor under ladder 1 |

**Ladder rungs** (all four ladders alike): 9 one-way dashed platforms, 6 px thick, tops at **143, 191, 240, 289, 337, 383, 431, 480, 529** (≈ 48 apart).
Each rung is 4 dashes filling the slot, e.g. ladder 1: 251–263, 266–277, 280–294 and tower edge 297. The top rung is flush with the tower tops, the lowest with the corridor ceiling.
Rungs never moved, in any attempt.

Colours: air (200, 131, 93), terrain / spikes / block all the same blue (34, 50, 159), door inside light grey, Nib black.

```
y 143   |1#####|  |^^^|2|####|  |^^^|3|####|  |^^^|4|####|  |wall     ^^^ = tops that can grow spikes (2L, 3L, 4L)
        |1#####|  |###|2|####|  |###|3|####|  |###|4|####|  |wall     1..4 = ladders, 9 rungs each
y 529 __|1#####|s1|###|2|####|s2|###|3|####|s3|###|4|####|s4|_____
y 577 ===N==^===============================================[DOOR]==  floor, spike at 320
x     200 270 320 391 440 540 583 680 729 826 871 969 1017 1114 1160 1257 1303 1400
```

### Rules

Triggers are Nib's centre x. "T" = trigger moment.

| R-ID | Trap | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| R25-2-1 | **Corridor too low to jump** (level geometry) | — | Under a tower the ceiling is 529 and Nib is 40 tall: a jump rises only 6–8 px. The 17-px floor spike and the 20-px block (R25-2-7) therefore cannot be jumped there; full jumps work only under a ladder or a shaft | bumps 167.23, 167.77, 178.11, 197.13; a2 died on the spike under tower 1 |
| R25-2-2 | **Ladders go up only** (as seen) | Jump | One jump per rung: rise 57, land 48 higher. ≈ 0.40 s per rung, 9 jumps ≈ 3.6 s. Going down was done only through the open shafts | 4 ladders climbed fully (a1 ladder 1 and 2, a3 1 and 2, a4 1, 2 and 4). Nobody ever dropped through a rung |
| R25-2-3 | **Top of tower 2 left grows spikes** (kills presumably) and the **floor spike starts to follow** | centre passes **≈ 398** stepping off tower 1 into shaft 1 (edge 391) | (a) at T the floor spike slides right from 320 to **609** (box 600–617) at **300 px/s**, 0.96 s, and stops under tower 2 right. (b) T + **0.15 s** a row of six spikes rises over the whole top 440–537, y 129–143 (14 high), within 1–2 frames; stays until the next life | 3 of 3: T = 125.01, ≈ 150.10 (recording hole, extrapolated), 176.86; spikes first visible 125.162, 150.256, 177.007 |
| R25-2-4 | **Top of tower 3 left grows spikes: a bluff** | centre passes **≈ 655** on tower 2 right, i.e. ≈ 25 px before its edge | within ≤ 0.07 s six spikes rise over 729–823, y 129–143. They stay as long as Nib stands there (1.6, 2.3 and 3.8 s) | 137.843 (centre 656), 155.971 (656), 182.704 (673, running) |
| R25-2-5 | **They vanish, and the floor spike moves under shaft 2** | centre passes **≈ 682** (tower edge 680), on the ground or in the air | at T the spikes of R25-2-4 sink again in 1–2 frames and never return. T + **0.18 s** the floor spike slides from 609 to **704** (box 694–714) at 300 px/s, 0.32 s: exactly under shaft 2. Anybody who drops down the shaft because of the spikes lands on it | T = 139.43 (a1, fell, died), 158.33 (a3, stood at the edge), 186.53 (a4, jumped out and back). Counter-example: standing at centre 676 for 1.7 s (a4) kept the spikes up |
| R25-2-6 | **Top of tower 4 left grows spikes** | a3: stepping off tower 3 right into shaft 3, centre ≈ 984–987 at y 120–163. **Not in a4**, which fell at centre 978 and passed 984 only below y 300 | six spikes over 1017–1111, y 129–143, stay until the next life. Harmless for anybody falling down shaft 3 | one attempt only (163.459); exact zone UNKNOWN |
| R25-2-7 | **Block closes the corridor** | centre passes **≈ 1055** on the floor under tower 4 left (a3 stood at 1053 for ≈ 0.1 s: nothing) | at T the floor under shaft 4 rises: block 1257–1303, top 557 (20 high), up in ≈ 0.12 s. T + **1.0 s** it slides left at **≈ 78 px/s**, T + 2.25 s it stops at **1160–1209**, just right of ladder 4, for good. Solid: Nib walking left from the door side was stopped at box 1214 with Left held. With R25-2-1 the floor way to the door is shut; the only way on is up ladder 4, over tower 4 right and down shaft 4 | T = 165.55 (a3), 190.345 (a4); stop 167.80, 192.58 |
| R25-2-8 | **Floor spike becomes an arrow along the corridor** (kills presumably) | the same T | T + 0.05 s: the spike lifts off from 704, drifts ≈ 17 px left and turns counter-clockwise (tip up → left → down → right), ending as an arrow pointing right at x 680–694, y **543–560**. T + **1.08 s** it flies right at **215 px/s**, height constant, and stops at **1111–1126** (under ladder 4) at T + **3.08 s** | flight 166.64 → 168.64, 191.41 → 193.41 |
| R25-2-9 | **Then it shoots up ladder 4** (kills) | timer from the same T (Nib's place differs: y 346 in a3, already at the top in a4) | waits ≈ 0.55 s, sinks to the floor turning clockwise (right → down → left → up) at 1126–1146, launches at T + **4.17 s** straight up at **≈ 390 px/s** through the rungs; stops on the top rung (y 129–146) at T + 5.25 s and stays there as a spike | launch 169.75 / 194.50; killed Nib 170.47 (a3); at the top 195.60 (a4) |

Everything resets at a death. The spikes of R25-2-3 stay up, so tower 2 left cannot be landed on; the way is shaft 1 → corridor → ladder 2.

### Attempts (death time = first frame in which Nib is gone)

| Attempt | Nib at spawn | Death | Cause | Last box |
|---|---|---|---|---|
| a1 | 117.68 | **140.28** | Saw the spikes on tower 3 left, stepped into shaft 2 and fell on the floor spike that had just moved there (R25-2-5) | 691–717, feet 546, spike 694–714 |
| a2 | 142.09 | **142.29** | Walked right from the spawn into the resting floor spike | 300–314, on the floor, spike 311–329 |
| a3 | 143.59 | **170.50** | Hit from below on ladder 4 by the rising spike (R25-2-9) | 1134–1160, y 240–274 |
| a4 | 171.94 | **cleared 198.70** | | door |

After a death the stage is reset after ≈ 1.0–1.5 s and Nib stands ≈ 0.3 s later (142.09, 143.59, 171.94).
a3 lost its time on the floor: at T + 1.2 s it walked on to 1154–1169, bumped the corridor ceiling twice, walked back and started climbing only at T + 2.5 s.

### Solution (owner, a4)

1. 171.98 jump to the first rung, short rest, 173.21–176.24 climb the rest of ladder 1, run right over tower 1 from 176.37.
2. 176.86 step into shaft 1 (R25-2-3); land 177.70 and run right behind the moving spike. Stop under ladder 2 (he was there at 178.34; spike at rest at 609).
3. 178.34–181.90 climb ladder 2. Walk right on tower 2 right: 182.70 tower 3 spikes up (bluff). Wait at centre 676 until 186.48.
4. **Bait:** 186.48 jump right to centre ≈ 702 in the air over shaft 2 and steer back left; landed ≈ 186.95 on tower 2. Spikes gone 186.58, floor spike moves to 704.
5. 187.38 jump over shaft 2 (from 620–634), land on tower 3 left ≈ 187.90, run on to its right edge.
6. 189.36 drop down shaft 3 close to the left side, land ≈ 190.15, keep running right.
7. 190.345 trigger at 1055 (block + arrow). 190.66 first jump under ladder 4, nine jumps, top rung ≈ 194.32.
8. 194.38 run right, box clear of the ladder column (1157) at **194.52**; drop down shaft 4 (194.95), land ≈ 195.75.
9. 196.49 a detour left to the block; 197.59 run right to the door, stands at 1294–1309 from 197.96 (not yet in), tap Right at 198.70: gone at **198.70**. The door then sinks into the floor (199.23–199.43).

**Tightest margin:** ladder 4. From the trigger at x 1055 Nib has **4.17 s** until the launch and **≈ 5.2 s** until the spike is at the top rung. a4 left the column at
T + 4.17 s, level with the launch (spike at y 554), so ≈ **1.05 s** before it reached the top. a4 began to climb 0.3 s after T and needed ≈ 3.7 s; a3 began 2.2 s later and was caught at T + 4.9 s.
Other margin: shaft 2 after the trigger. The spike is under it 0.50 s after T and a fall from the top takes ≈ 0.85 s (a1): falling there at that moment is always fatal.

### Observation versus inference

- **Solid** (3 attempts, agreeing within ≈ 10 px or 1 frame): R25-2-3, -4, -5: places, delays, speeds.
- **Two attempts** (a3, a4), agreeing within ≈ 30 ms: R25-2-7, -8, -9. The arrow and block phases run on timers from one trigger.
- **One attempt:** R25-2-6.
- **Inference:** triggers are positions. Standing still for seconds on either side changed nothing, and holding or tapping a button did nothing by itself.
- **Inference:** idea of the stage: the spikes on tower 3 are a lie that sends you down shaft 2 onto the spike; the harmless floor spike from the start becomes the real enemy at the end.
- No other level-wide rule seen: no platform moved, dropped or rose when Nib stood or jumped; walk, jump and buttons are the usual ones.

**UNKNOWN**
- Do the triggers ≈ 398, 655 and 682 also fire in the corridor below? 398 and 655 were passed there only after they had fired or not at all; a1 walked 206–580 on the floor with the spike already at 609 and nothing more happened.
- Do the tower-top spikes kill? Nobody touched them. The same for the arrow in horizontal flight and the risen block touching Nib while it slides (crush or push).
- Exact zone of R25-2-6 and whether it has a purpose (it would stop a jump from tower 3 to tower 4 left; nobody tried that).
- Can Nib drop through a rung on purpose? Never tried (there is no Down button).
- Can shaft 2 be fallen through safely later, while the spike rests at 704 (by steering past it: shaft 680–729, spike 694–714)? Never tried.
- Does the spike resting on the top rung of ladder 4 kill? Not touched.
- Is ladder 3 of any use? Nobody used it.

---

## S3 (a pit under Nib wherever he goes; false dashes on the climb; a platform that slides away, a tile that drops, and a helper step that slides out at the door) — cleared by the owner (recording `b05_l23_c07`)

Owner's play, recorded passively. Times are c07 s or ms. Window: purple transition until 0.91, room drawn from 0.95, Nib standing from
**1.08**, Nib gone into the door at **85.81**, room still drawn until 87.31, then the ad. **11 attempts, 10 deaths, clear.**
Spawn to clear 84.7 s; clearing attempt 71.42 → 85.81 = 14.4 s.
Sampling: every recorded frame (≈ 33 ms), boxes from pixel classes, ± 3 px (shake frames after a death ± 6). Recording hole that matters: 83.54–83.80.
Nib: walk 242 px/s, 57-px jump, 14 × 37 standing, 26–29 wide running or in the air. "c" = centre x of his box.

**Layout at rest** (1.52 s, pixel rows read). Building grid ≈ 48.6 px; one dashed tile = 3 dashes, ≈ 43 px drawn, platforms ≈ 6 px thick.

| Element | x | y (top) | Notes |
|---|---|---|---|
| Play area | 160–1440 | | left edge open and deadly above the ledge (R25-3-7); right edge never reached |
| Left ledge | 160–249 | 383–431 | solid; below it only a wall 160–200 goes down to the bottom |
| Right ledge | 1351–1440 | 383–431 | solid; wall 1400–1440 goes down to the bottom |
| Lower floor | 200–1400 | 480, down to the screen bottom | solid-looking, no hole except the pit; nobody ever stood on it |
| **Pit** | 49 wide, centred on Nib | 480–720 | see R25-3-1. At spawn 200–249 |
| P0, first platform | 249–389: tiles 251–294, 300–340, 346–389 | 383 | continues the ledge at the same height; first tile **false** (R25-3-2) |
| L1 | 346–437 (2 tiles) | 337 | |
| L2 | 346–437 (2 tiles) | 289 | |
| L3 | 300–389 (2 tiles) | 240 | |
| L4 | 346–437 (2 tiles) | 191 | |
| **P1** | 394–534: tiles 394–437, 443–486, 491–534 | 143 | first tile **false** (R25-3-3) |
| **P2** | 586–677 (2 tiles) | 143 | slides to 780–869 (R25-3-4) |
| M1 | 634–771 (3 tiles) | 240 | the catcher under the empty place of P2 |
| M2 | 731–771 (1 tile) | 191 | step from M1 up to the new place of P2 |
| **P3** | 923–1060: tiles 923–966, 971–1014, 1020–1060 | 143 | middle tile drops (R25-3-5) |
| R1 | 1066–1157 (2 tiles) | 191 | last platform before the door |
| **Helper step** | hidden; ends at 1306–1349 | 383 | slides out of the right ledge (R25-3-6) |
| Door | 1351–1400 outer, 1357–1394 inside | 337–383 | on the right ledge |
| Spawn | box 217–231 | feet 383 | on the left ledge |

Colours (R, G read): air (200, 131), terrain and dashes (34, 50), side bands (160, 105), door inside grey 200, Nib black. Every dash has the same
colour: false, sliding and dropping tiles look exactly like the good ones.

```
y 143          [xxx][---][---]    [--- ---]>>>>>>>>[ slid P2 ]     [---][drop][---]
y 191      [--- ---]                          [---]                                [--- ---]
y 240   [--- ---]                     [--- --- ---]
y 289      [--- ---]                                                                              xxx = false tile
y 337      [--- ---]                                                                                        [DOOR]
y 383 ==N===[xxx][ ? ][---]                                                             helper <<<[---]=======
y 480 |  |PIT, always under Nib|==================================================================|
x     160  249    389 394  534    586   677  731 771 780  869      923          1060 1066  1157  1306   1351
```

### Rules

| R-ID | Trap | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| R25-3-1 | **The pit follows Nib** (level rule of this stage; every fall is deadly) | always, from the first frame of every life | A hole 49 px wide through the whole lower floor (y 480 to the screen bottom). Its centre is Nib's centre x in the **same frame**: offset −1 px standing (880 samples), −2 px running right (189), −3.5 px running left (40), all inside the measuring error. **No lag and no speed limit** seen up to 242 px/s, on the ground and in the air; Nib's height and state do not matter. It is hidden by the walls: visible only between x 200 and 1400, so with c < ≈ 176 no pit is visible (29.42–29.86). After a death it stays where Nib died, until the respawn | all 11 attempts; nobody ever landed on the lower floor (9 falls, 9 times into the pit) |
| R25-3-2 | **False first tile of P0** (walk-on trap) | none, a fixed property | Nib falls through the dashes at 251–294 as if they were air: no delay, nothing moves, the dashes stay drawn. He is still held by the ledge while his standing box starts at ≤ 243 (standing at 240–254 is safe, 51.8–52.1, 71.6–72.0) and drops as soon as he walks off it | walked on and fell: a1 7.78, a2 10.0, a3 13.76, a5 18.61, a7 38.43, a9 49.25. Counter-examples on the third tile (346–389), landed and stood: a6 22.04 and 31.49, a8 41.40, a10 52.56. Middle tile 300–340: UNKNOWN |
| R25-3-3 | **False first tile of P1** | none, a fixed property | Jumping up from L4 at box ≈ 397–411 Nib rises above 143 and comes **down through** the tile 394–437, back to L4. Not deadly by itself. From box left edge ≥ 446 he lands normally | through: a6 35.13, a8 44.44 (box 417–443), a10 55.45. Landed: 46.05 (494), 56.46 (457), 75.04 (446), 58.78, 60.15, 77.68. Edge between 443 and 457 |
| R25-3-4 | **P2 slides away** (kills by a missed jump) | Nib's **centre x passes ≈ 545** (± 5), i.e. he has just left P1's right end | Within one frame P2 moves right at **300 px/s** (constant) from 586–677 to **780–869** (194 px, ≈ 0.64 s) and stays there for the life. The jump P1 → P2 therefore ends in empty air. Gap P1–P2 grows from 52 to 246 px | starts at 46.21 (a8, c 544), 59.70 (a10, c ≈ 545), 77.36 (a11, c ≈ 545). **Not time, not landing, not jumping:** a10 stood on P1 at c 533 for ≈ 1.7 s and jumped straight up there (58.31), nothing moved; a11 stood at c 510 until 77.21. Turning back after the trigger does not stop it (a10, a11) |
| R25-3-5 | **Middle tile of P3 drops** | Nib standing on P3 starts right: centre between 981.5 and 990 (one attempt) | The tile 971–1014 leaves its row at once and falls at a constant **≈ 910 px/s**, unlit and unannounced, through the floor line y 480 in ≈ 0.37 s; the hole 966–1020 (54 px) stays open. Nib does not fall with it | a11 only: still in place 82.185, at y 177 at 82.218, y 466 at 82.536. He had stood at c 981.5 from 81.95 to 82.185 |
| R25-3-6 | **Helper step at the door** (helps, harmless) | Nib in the air on the way to the door, centre ≈ 1262, feet ≈ y 210 | A dashed tile (3 dashes, same look as the platforms) slides left out of the right ledge at **300 px/s**, top at 383, from behind 1351 to 1306–1349 in ≈ 0.15 s, and stays. Nib lands on it | a11 only: starts ≈ 85.43, complete 85.58, Nib lands 85.74 |
| R25-3-7 | **Open left edge** (kills) | Nib's box leaves the play area at x 160 | He bursts at the edge at ledge height; no pit involved. At that moment the visible pit jumps to the far **right** end of the floor (sliver 1386–1400), as if its x wrapped round by 1280 | a4 16.97. Standing at box 169–183 is safe (29.52–29.75) |

**Dashed platforms in general.** One-way: Nib jumps up through them and stands on top. Walking off an end is the only way down that was seen;
no drop-through. Each level is 48.6 px higher than the last one, 8–9 px below the top of his jump. No platform reacted to being stood on
or landed on: L1–L4, M1, M2 and R1 never moved in any attempt (longest stays: L2 0.9 s, L4 1.1 s, M1 ≈ 0.9 s, P2 after its slide 2.1 s).

### Attempts (death time = Nib reaches the screen bottom, first frame gone or bursting)

| Attempt | Nib at spawn | Death | Cause | Last box |
|---|---|---|---|---|
| a1 | 1.08 | **8.45** | Stood 6.5 s, walked right onto the false tile, fell into the pit (R25-3-2) | 371–397 |
| a2 | 9.77 | **10.67** | same | 246–271 |
| a3 | 12.60 | **14.43** | Jumped on the spot, then the same | 246–271 |
| a4 | 15.97–16.20 | **16.97** | Jumped left off the left edge (R25-3-7) | edge, x 160 |
| a5 | 18.37 | **19.28** | False tile (R25-3-2) | 291–317 |
| a6 | 21.12 | **36.59** | Climbed to L4, fell through the false tile of P1 back to L4 (35.13), walked off L4's right end (35.5), missed everything on the way back left | 391–417 |
| a7 | 38.23 | **39.09** | False tile (R25-3-2) | 283–309 |
| a8 | 40.60 | **47.32** | Reached P1, jumped for P2, P2 slid away in front of him (R25-3-4) | 554–580 |
| a9 | 48.95 | **49.94** | False tile (R25-3-2) | 309–334 |
| a10 | 51.46 | **69.87** | Baited P2, took the low way, reached P3 (68.62), turned back left at once and came down past P2's right end ≈ 20–30 px too low | 823–849 |
| a11 | 71.42 | **cleared 85.81** | | door |

By cause: false tile 6 (a1, a2, a3, a5, a7, a9), sliding platform 1 (a8), own missed jump or step 2 (a6, a10), left edge 1 (a4).
All nine falls were finished by the pit. Nib is back ≈ 1.0–1.6 s after a death with everything reset (P2 back at 586, pit at 200–249).
"Skip >>" is shown from 18.1 s, after the 4th death; not used.

### Solution (owner, a11)

1. 71.5 walk to the end of the left ledge, stop at box 240–254. **72.06** jump right over the false tile, up to **L1** (landed 72.46, box 340).
2. Jump straight up: L2 73.23, L3 73.73, L4 74.23. Walk right to box 397–411.
3. **74.73** jump, steer right while rising, land on P1's second tile 75.04 (box 446). Walk to box 503–517 and wait.
4. **Bait P2:** 77.21 jump right, past c 545 (77.36, P2 starts to slide), steer back **left** in the air and land on P1 again at 77.68.
5. **78.11** jump right through the empty place, land on **M1** 78.74 (box 631). 79.28 jump to **M2** 79.61. 80.00 jump to **P2 at its new place** 80.31 (box 800).
6. Walk to box 843–857. **81.32** jump to **P3**, landed 81.82, stopped at box 974–989.
7. **82.18** walk right: the middle tile drops, he runs on across the 54-px hole, sinks ≈ 10 px and is caught by the last tile at 82.34. Stops at box 1057–1071.
8. Step down to **R1** (83.87), walk to box 1129–1143. **84.94** jump right and keep Right held; the helper step slides out from 85.43, he lands on it 85.74 (box 1329–1349) and runs into the door: gone **85.81**.

The bait in step 4 is comfort, not proven necessary: M1 also catches a player who falls at x ≥ 634.

**Tightest margins.** (a) Step 7: 54 px of hole at walk speed, ≈ 10 px sunk when the last tile caught him. (b) Step 8: the helper was complete
0.17 s before he landed, and without it his box (right edge 1349) would have ended 2 px short of the ledge (1351). (c) Step 3: 12 px from the false tile's
boundary (box left 446 against the last known fall-through at box 417–443).

### Observation versus inference

- **Solid** (several attempts, counter-examples checked): the pit rule; both false tiles; the slide of P2, its speed, distance and position trigger.
- **One attempt only** (a11): R25-3-5 and R25-3-6; the wrap of the pit at the left edge is also one attempt (a4).
- R25-3-5 is **not** a timer from landing on P3: a10 landed on P3 at 68.62, left it at 68.78, and the tile was in place for the rest of that life (to ≈ 71.1).
  A timer from **touching the middle tile** (a11 first touched it ≈ 81.82, 0.36 s before the drop) cannot be excluded, because a10 never touched that tile.
  The drop starting in the very frame of his first step right makes the position trigger more likely.
- **Inference:** the idea of the stage is "the pit makes every floor useless, so the only ground is dashes, and the dashes cannot be trusted":
  two false tiles, one that runs, one that drops; the last surprise (the helper) is on the player's side.

**UNKNOWN**
- Is the middle tile of P0 (300–340) solid? Nobody came down on it.
- Why the first tile of P1 and of P0 are false: fixed tiles is the simplest reading (same result every time), the mechanism is not visible.
- Trigger of the dropping tile (position c ≈ 982–990, or ≈ 0.36 s after touching it), and whether jumping over it also drops it.
- Trigger of the helper: x ≈ 1262, height, or distance to the door. Would it come for a player walking or falling lower?
- Does P2 also slide if Nib passes x 545 on another level (below P1)? Nobody crossed that x low down first.
- Does the pit kill, or only let Nib fall out of the screen? Deaths appear at the bottom edge (y ≈ 720). Whether the pit can ever be outrun: never tested faster than 242 px/s.
- Right edge x 1440: never reached.

---

## S4 (climb, over the top, down a shaft, climb again: two spiked walls close in from the sides, the door slides away from Nib to the middle, and the floor beside it splits) — cleared by the owner (recording `b05_l23_c07`)

Owner's play, recorded passively. Times are c07 s. Window: purple transition until ≈ 114.25, Nib standing from **114.48**, gone into the door
at **146.21**, dissolve from 147.70, purple from 148.03. **2 attempts, 1 death, clear.** Clearing attempt 118.79 → 146.21 = 27.4 s.
Sampling: every recorded frame (≈ 33 ms), boxes from pixel classes, ± 3 px. Recording holes > 60 ms inside the stage: 121.18–121.32,
131.59–131.84, 142.59–142.77, 147.32–147.43.
Nib: walk ≈ 242 px/s, jump 57 px, fall capped at ≈ 600 px/s, 14 × 37–40 standing, 25–29 wide running or in the air.

**Evidence warning:** every trap was seen **once** (attempt a2); a1 never left the spawn block. Motion (start, speed, stop) is measured;
every **trigger is inference from one run**.

**Layout at rest** (120.01 s; the same in a1 and a2)

| Element | x | y | Notes |
|---|---|---|---|
| Play area | 160–1440 | terrain down to 577 | no floor between the blocks: falling out of the bottom kills |
| Spawn block | 200–249 | 529–577 | spawn box 217–231, feet 529 |
| Left ladder | 300–389 | 8 dashed rows, tops **143, 191, 240, 289, 337, 383, 431, 480** | ≈ 48 px apart (one 57-px jump each), row ≈ 6 px thick, 6 dashes of ≈ 11 px |
| Left beam | 440–729 | 143–191 | solid, top level with the top row |
| Column | 777–823 | 0–437 | solid, hangs from the screen top; 92 px free below it |
| **Shaft** | 729–777 | | 48 px wide, between left beam and column: the way down |
| Middle floor piece | 729–871 | 529–577 | looks like one block; its last 48 px (823–871) are separate (R25-4-5) |
| Right ladder | 923–1011 | same 8 rows | 52 px from the floor piece |
| Right beam | 1063–1351 | 143–191 | solid; 48 px of it (1160–1209) can rise (R25-4-3) |
| Door | 1351–1400 outer, 1357–1394 inside | 480–529 | on its own block 1351–1400, y 529–577 |

Colours: air (200, 131, 93), terrain / walls / door frame all (34, 50, 159), side bands (160, 105, 74), door inside (200, 200, 200), Nib black.

```
y 0                                |COL|
y 143       [rows] [== L BEAM ==]  |   |  [rows] [====== R BEAM ======]
y 191-431   [rows]        shaft -> |   |  [rows]        ^ 1160-1209 rises
y 480       [rows]                 437    [rows]                        [DOOR]
y 529  [SP]                    [=MIDDLE==]                              [BLK ]
x     200  300-389  440    729  777 823 871 923-1011 1063         1351  1351-1400
```

### Rules

| R-ID | Trap | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| R25-4-1 | **Left spiked wall** (assumed deadly) | Tips leave x 160 at **122.34**. Nib was in the jump from row 337 to row 289, just rising past row 289 (box 337–363, y 246–280). Height, or a delay from an earlier event: UNKNOWN | Full height (y 0–577), solid terrain colour, saw teeth ≈ 12 px deep on the right side, ≈ 17 px pitch. Moves right at a constant **90 px/s** (max residual 1.9 px over 6.1 s), drawn over spawn block, ladder and left beam. **Stops at 128.80 with the tips at x 743** (body ≈ 731, the right end of the left beam) and stays. The shaft is left 34 px wide | a2, 122.39–128.82 |
| R25-4-2 | **Door runs to the middle** (the goal moves) | Starts **141.75**. Nib was at the right part of the right beam, box 1286–1300 (centre ≈ 1293), coasting right. Best reading: position, centre ≈ **1290** | Door and its block slide together **left at 240 px/s** (constant), 1351 → **777**, stop **144.16** (2.40 s). It ends on the middle floor, directly under the column. It stays there | a2. Counter-examples: no move while he stood on the same beam at centre ≈ 1127 (140.4–140.8) or 1193 (141.05–141.31) |
| R25-4-3 | **Step rises out of the right beam** (blocks the way back) | Starts **142.79**, when Nib, running back **left**, was at centre ≈ **1272**. Not "passing 1272" in itself: he had passed it rightwards at ≈ 141.65 and nothing rose for 1.1 s | Beam part 1160–1209 rises **46 px** (top 143 → 97) at ≈ 290 px/s, done by **142.95**; stays up. Solid-looking, jumpable (46 < 57) | a2, 142.80–142.97. Also fits "door start + 1.03 s" |
| R25-4-4 | **Right spiked wall** (assumed deadly) | Tips leave x 1440 at **143.30** = step start + **0.51 s** = door start + 1.54 s; Nib at centre ≈ 1287, coasting right. UNKNOWN which counts | Mirror of R25-4-1 but faster: left at a constant **120 px/s** (three fits: 119.6, 120.5, 119.4). Still moving at 147.66 (tips 917), after Nib was in the door; its stop was not seen | a2, 143.34–147.66 |
| R25-4-5 | **Floor splits beside the door** | Starts **145.91**, while Nib falls over it: box 840–869, y 291–326, feet passing ≈ 325. Not standing on it, not jumping off it, not falling at that height as such (see below) | The right 48 px of the middle floor (823–871) slide **right 48 px** at ≈ **295 px/s**, to **871–920**, done by **146.07**. That leaves a hole 823–871 exactly under Nib; the door side (to 823) stays | a2, 145.945–146.078 |
| R25-4-6 | **Dashed rows are static and one-way upwards** (no trap) | — | Nib jumps up through a row and stands on it. No row moved, dropped or rose when he stood, landed or jumped, on either ladder. There is **no** level-wide platform rule visible here | 8 rows left and 8 right climbed in a2; right-ladder rows checked in every frame 114.5–147.6 (only screen shake, the passing door and the passing wall change them) |

Counter-examples for R25-4-5: he landed on the middle piece at 126.48 (falling at x 754–780, past the same height), stood on the moving
part at 849–863 for 2.5 s (127.45–129.99) and jumped off it at 134.38; nothing moved. So the split needs either the door to be there
already (it had arrived 1.75 s before) or a fall on the right side of the column, or both. Which one is UNKNOWN.

**Down through dashes:** never done. He goes down only beside things: 125.7 off the right end of the left beam into the shaft, and
144.98 off the left end of the right beam, landing on the 2nd row (191), then 145.54 off the left end of that row. Dropping through a row: UNKNOWN.

### Attempts

| Attempt | Nib at spawn | End | Cause | Position |
|---|---|---|---|---|
| a1 | 114.48 | **dead 117.42** | Tapped Right, coasted over the right edge of the spawn block without a jump (fall from 116.95), burst at the bottom of the screen. No trap had moved | box 246–271, last y 691–717 |
| a2 | 118.79 | **cleared 146.21** | | door in the middle, last box 811–840, y 454–486 |

Respawn 1.37 s after the death, with screen shake 117.49 to ≈ 118.1. No "Skip >>" seen. In a2 he made the same Right tap and stopped with his box at
249–263 (drawn just past the edge, 249) without falling: the same capture-pixel position from which a1 slipped off.

### Solution (owner, a2)

1. 119.98 jump from the block edge onto the lowest left row (landed 120.28). Climb one row per jump; the left wall appears at 122.34; top row at ≈ 123.82.
2. 124.02 jump to the left beam (landed ≈ 124.48), run right, off its end at ≈ 125.74, slide down the shaft along the column, on the middle floor **126.48**.
3. Go to the right end and wait. The wall stops at 128.80, so the middle is a rest place (he stayed until 134.38, once with his box 6 px from the tips, 749 against 743, at 131.19–131.23).
4. 134.38 jump to the lowest right row, climb the right ladder (top row ≈ 138.78), 139.85 jump to the right beam (landed 140.31).
5. Walk right. 141.75 the door leaves; he went on to the beam's end (box 1331–1346, 142.22–142.49), then turned back left.
6. 142.79 the step rises in front of him; he stopped at 1234–1249, went back right, and turned left again as the right wall came in.
7. **143.74 jump over the step** (feet at 80 above its top at 97), landed 144.34 at 1114–1129, paused 0.4 s.
8. 144.74 run left off the beam → 2nd right row (145.18) → off its left end (145.54), fall between column and ladder at x 840–869.
9. 145.91 the floor splits under him. **146.08 press Left**: he drifts over the remaining floor and enters the door from the upper right in the air, gone **146.21**.

**Tightest margins**
- **The split floor (tightest): ≈ 0.1 s.** Falling straight (box from 840) he would miss the floor edge at 823 by 17 px. He pressed Left at 146.08;
  extrapolated, his feet pass floor level 529 at ≈ 146.25 and he needs ≈ 0.06 s to get over the edge, so the last useful press was ≈ 146.19.
- Left wall: smallest lead while it moved ≈ **40 px (0.44 s)** at 123.96–123.99, on the top left row (tips ≈ 306–309, box from 346–349).
- Right wall: smallest lead ≈ **108 px (0.9 s)** at 143.54. At 120 px/s its tips would be at the door's right edge (823) at ≈ 148.44 if it does not
  stop: ≈ 5.1 s after it appears; he needed 2.9 s.

### Observation versus inference

- **Solid** (measured on many frames, one attempt): start times, speeds, sizes, paths and stops in the table; the layout (two attempts); static rows.
- **Good inference:** the door's trigger is a position near the right end of the beam (long stops further left did nothing).
- **Weak inference:** for a rebuild, use R25-4-3 = Nib turns back left past ≈ 1272 after the door has left; R25-4-4 = 0.5 s after R25-4-3;
  R25-4-5 = Nib drops below y ≈ 325 right of the column after the door has arrived; R25-4-1 = Nib reaches row 289. All four fit the one run; none is proven.
- **Idea of the stage (inference):** the left wall pushes Nib over the top and then leaves him in peace; the door lures him to the far right and runs back to the place he
  came from; the way back is closed by a step while a faster wall comes, and the last safe-looking landing opens.

**UNKNOWN**
- Triggers of R25-4-1, -3, -4 and -5 in detail (above). For R25-4-1 a pure timer is not excluded: it came 3.54 s after the a2 spawn and 2.98 s after his first step, and a1 lived only 2.9 s.
- Do the walls kill? They have teeth, but Nib never touched one. The same for the flat top or bottom of the teeth when standing still next to them.
- Where the right wall stops, or if it does.
- Does the moving door take Nib if he touches it on the way? Does the rising step carry, push or crush him? Not touched.
- Does the split come again or close? It stayed open until the end of the stage (1.6 s).
- Dropping down through a dashed row; hitting the column's underside.

---

## S5 (a ring of one-way platforms around a solid block; door at the top centre; two platforms are fake, one slides away, a box rises behind Nib, a saw comes out from under the door, a bridge appears) — cleared by the owner (recording `b05_l23_c07`, which is L25)

Owner's play, recorded passively. Times are c07 s. Window: first play frame ≈ **149.55** (end of the transition), Nib standing **149.62**, Nib
gone into the door **233.98**, door sunk away 234.35–234.7, transition from ≈ 235.2. **10 attempts, 9 deaths, clear.**
Spawn to clear 84.4 s; clearing attempt 209.55 → 233.98 = 24.4 s.
Sampling: every recorded frame (≈ 33 ms), 1 capture px = 2.86 screen px, so ± 3 px. Recording holes > 0.15 s inside the stage:
164.76–165.01, 185.12–185.27, 191.15–191.36, 206.58–206.74 (and 235.2–235.7 after the clear).
Nib: normal jump (57 px up, apex after 0.20 s, steerable in the air), 14 × 40 standing, up to 29 wide running. Platform rows are 46–49 px apart, so one jump = one row.
In this stage the Jump button works normally.

**Layout at rest** (158.44 s, all 10 attempts start like this):

| Element | x | y (top–bottom) | Notes |
|---|---|---|---|
| Play area | 160–1440 | | no floor, no walls: every fall leaves at y 720 and kills |
| Door | 777–823 outer | 97–146 | opening ≈ 786–814 × 103–143, grey (Nib can enter from the side) |
| Door block | 777–823 | 146–191 | solid-looking; the saw comes out from behind it |
| Row 191, four small dashed | **634–677**, 731–771, **829–869**, **923–966** | 191–197 | |
| Row 240, outer dashed | **540–629**, **971–1060** | 240–246 | the middle (683–966) is empty at first: R25-5-6 |
| Row 289, outer dashed | 540–629 (**FAKE**), **971–1060** | 289–294 | R25-5-3 |
| Row 337, dashed | **589–677**, **923–1011** | 337–343 | |
| Centre block | **729–871** | 337–383 | solid, flush with row 337 |
| Row 386, dashed | **589–677**, 923–1011 | 386–389 | |
| Row 431, dashed | **589–677** (two halves: 589–629 stays, 637–677 slides away), 923–1011 | 431–437 | R25-5-1 |
| Left low block | 631–680 | 480–529 | vanishes: R25-5-2; nobody ever stood on it |
| Low dashed, left | **731–771** | 480–486 | |
| Low dashed, right | 829–969 (**FAKE**) | 480–486 | R25-5-3 |
| Right low block | 920–969 | 486–529 | nobody ever stood on it |
| Spawn block | **777–823** | 529–574 | spawn: Nib box 791–806, feet 529 |

Bold = Nib really stood there. Not bold = never stood on (real or fake UNKNOWN unless a rule says so).
Geometry is mirror-symmetrical around x 800 except the low rows (left: 731–771 and a separate block; right: one long row up to the block).

Colours: air (200, 131, 93), side bands (160, 105, 74), everything solid / dashed / saw (34, 50, 159), Nib (0, 0, 0).

```
y  97                              [DOOR]
y 146                              [####](saw)==> 450 px/s along row 191
y 191              [- -]     [- -] [####] [- -]     [- -]        634-677  731-771  829-869  923-966
y 240       [- - - -]   [. . . . . . bridge . . . . . .][- - - -] 540-629  (683-966 appears)  971-1060
y 289       [f a k e]             [box]                 [- - - -] 540-629 FAKE               971-1060 real
y 337           [- - - -]     [#############]      [- - - -]     589-677  729-871 solid       923-1011
y 386           [- - - -]                          [- - - -]     589-677                      923-1011
y 431           [- -]<=slides                      [- - - -]     589-629 + 637-677            923-1011
y 480               {block}   [- -]        [f a k e - - - -]     block 631-680  731-771       829-969 FAKE
y 529                               [SPAWN]            [##]      777-823                      920-969
```

### Rules

| R-ID | Trap | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| R25-5-1 | **Half a platform slides away from under Nib** (drops him) | Position: Nib's centre x goes left past **≈ 660 (655–661)** at the height of the first left platform (feet 423–431). Not the landing: in a6 and a9 it moved while he was still 8 px above it; in a10 he stood on it from 211.36 and it moved only at 211.42, when his centre reached 658 | Only the inner half (637–677, 40 wide) moves: **left at ≈ 150 px/s**, through the half that stays, off the screen at x 160 ≈ 3.4 s after the start. It does not carry Nib. A Nib who stops at box 637–651 loses the floor **≈ 0.3 s** after the start (a1). The outer half 589–629 never moves. Once per life | all 6 attempts that got there: 153.53 (a1), 166.95 (a5), 176.17 (a6), 184.86 (a8), 196.95 (a9), 211.42 (a10). Never in a2, a3, a4, a7 (not reached) |
| R25-5-2 | **The safety block below vanishes** | Same trigger; its first visible change is in the same frame or one later | Left low block 631–680 × 480–529 shrinks evenly to its centre (≈ 655, 505) and is gone after **≈ 0.45 s**. It stays away for the life. So the fall from R25-5-1 ends in the pit (a1 passed y 480 at 154.06, 0.1 s after the block was gone) | the same 6 attempts |
| R25-5-3 | **Two fake platforms**: drawn like the others, no collision; they do not move, fade or react | — | (a) **Low right 829–969 @ 480**: falling Nib goes straight through. (b) **Left 540–629 @ 289**: Nib jumps up through it and falls back through it to row 337. The mirror platforms (731–771 @ 480, 971–1060 @ 289) are real. So the left side is a dead end at row 337 and the way up is on the right | (a) 156.77 (a2, kills), 160.61 (a3, kills), 179.51 (a6, already falling). (b) five falls through it with 23–26 px of overlap: 192.06 and 193.06 (a8), 199.70 and 200.38 (a9), 228.90 (a10). Tested only at x 831–906 for (a) and 580–634 for (b) |
| R25-5-4 | **Box rises from the centre block behind Nib and shoves right** | Position: Nib's centre x goes right past **≈ 842 (838–847)** near row 337 (feet 314–337), on the ground or in the air. Not lower down: a2, a3 and a7 passed or reached x 844 at feet 469–500 and more, and no box came | A box 46 × 45 (x 777–823) **rises** out of the centre block, top 337 → 289 in ≈ 0.3 s (≈ 150 px/s), stands ≈ 0.2 s, **slides right** 49 px to 826–871 (the block's right edge) in ≈ 0.15 s (≈ 310 px/s) starting **0.47–0.50 s** after it first shows, stands ≈ 0.1 s, **sinks** back in ≈ 0.15 s. All over after **0.85 s**. Once per life (a10 crossed again at 230.64: nothing) | 178.98 (a6), 187.78 (a8), 201.80 (a9), 213.36 (a10); the four runs agree within 1–2 frames. Nib was never touched: the push itself is an inference |
| R25-5-5 | **Saw from under the door** (kills) | Position: Nib's centre x goes left past **≈ 900 (893–901)** at the top right (feet 129 in a9, 189 in a10). Not a timer from the row-191 landing (0.92 s after it in a9, 0.11 s in a10) | A disc, ≈ 46 in diameter (y 146–189), with a small hole in the middle, comes out from behind the door block's right side at x 826 and flies **right** at **≈ 450 px/s**, level, just above the row-191 platforms, off the screen at x 1440 after ≈ 1.4 s. Once per life (a10 went to x 890 again at 223.9 and crossed 900 from the right at 232.7 on row 240: nothing). Lower down x 900 does not start it: a8 crossed it leftward at 189.7 (feet ≈ 274), long before any saw had fired | 206.88 (a9, kills at 207.01), 217.14 (a10, missed him) |
| R25-5-6 | **Bridge appears** (helps) | Nib reaches the inner right platform 923–966 @ 191, then **1.3 s** (a9: 205.94 → 207.21 = 1.27; a10: 217.01–217.04 → 218.34 = 1.31–1.34). Landing or position (centre left of ≈ 922) cannot be told apart. It also came after Nib had died (a9) and while he stood on row 337 (a10) | Row 240 fills from right to left with six dashed pieces ≈ 43 wide, pitch 48: 923–966, 874–917, 829–869, 780–, 731–, 683–, one every **≈ 0.15 s**, complete after **0.75 s**. It joins the right platform 971–1060 without a gap; a 54-px gap to the left platform 540–629 remains. Solid from above, Nib jumps up through it. It stays until the clear | 207.21–207.95 (a9), 218.34–219.11 (a10) |
| R25-5-7 | **No floor** (kills) | Nib leaves the screen at y 720 | Burst at the bottom edge. A fall from row 337 takes ≈ 0.8 s | 8 of the 9 deaths |

**No level-wide rule found here.** No platform moves, drops or rises because Nib stands on it or jumps: he stood up to 1.7 s and jumped straight up on several
(row 337, 191, 240 in a8–a10) and only the rules above changed anything. Dashed platforms are **one-way**: Nib jumps up through them and lands on top.
He never went **down** through a real one: every descent was off an edge (190.45, 221.9–224.0, 227.6) or into a gap.

### Attempts (death = last frame with Nib before the burst)

| Attempt | Nib first seen | Death | Cause | Last box |
|---|---|---|---|---|
| a1 | 149.58 | **154.50** | R25-5-1: stopped at 637–651, the half platform slid off, block below gone (R25-5-2) | 631–660, off the bottom |
| a2 | 155.90 | **157.20** | R25-5-3a: jumped right from the spawn onto the fake row | 854–880 |
| a3 | 159.25 | **161.01** | R25-5-3a: 731–771 first, then jumped right over the spawn onto the fake row | 831–857 |
| a4 | 162.52 | **164.2** | Walked left off 731–771 without a jump, into the gap 680–731 | 671–700 |
| a5 | 165.65 | **172.39** | Ran right off row 337 (edge 677) without a jump, into the gap before the centre block | 680–706 |
| a6 | 174.83 | **179.94** | Ran right off the centre block (edge 871) without a jump, with the box rising behind him (not touched) | 880–906 |
| a7 | 181.25 | **181.88** | Ran right off the spawn block, no jump | 831–857 |
| a8 | 183.60 | **194.03** | Went back from 923–1011 to the left, tried the fake platform twice (R25-5-3b), then walked left off row 337 (edge 589) | 566–591 |
| a9 | 195.60 | **206.98** | R25-5-5: jumped left from 923–966, met the saw in the air | 857–883, y 109–140 |
| a10 | 209.55 | **cleared 233.98** | | door |

By cause: own fall into a gap 4 (a4, a5, a7, a8) + 1 with the box behind him (a6); fake row 2; sliding half 1; saw 1.
No death at the door. Nib is back ≈ 1.4–2.6 s after a death; everything is reset (checked: all platforms and the block back).
"Skip >>" appears at 165.37, after the 4th death; not used.

### Solution (owner, a10)

1. 210.22 jump left from the spawn onto 731–771 @ 480. 210.99 jump left onto 637–677 @ 431 (landed 211.32). Do not stop: 211.49 jump (R25-5-1 running since 211.42) onto 589–677 @ 386 (211.82).
2. 212.12 jump onto row 337 (landed 212.46), run right, 212.63 jump the 52-px gap onto the centre block (213.2).
3. The box starts at 213.36 when he stops at 843–857. 213.70 jump right, before the box slides (213.83), onto 923–1011 @ 337 (214.17).
4. Right side up: 214.53 → 971–1060 @ 289 (214.87), 215.53 → @ 240 (215.87), 216.54 → jump left onto 923–966 @ 191 (217.0).
5. He **kept walking left and fell off the edge** instead of jumping: the saw (217.14) passed above him, he landed on the centre block (217.47).
6. The bridge filled in above (218.34–219.11). Up the right side again (219.11 → 219.44 @ 289 → 220.1 onto the bridge), along the bridge to 829–843, 222.05 jump onto 829–869 @ 191 (222.35).
7. Detour, not needed: 222.75 a straight jump beside the door (box 834–860, ≥ 11 px right of the door: no entry); back down, along the bridge to the left, up to
   634–677 @ 191 (226.36), down the left side to row 337, another try at the fake platform (228.73), then over the centre (230.6: no box this time) and up the right side again (231.2 → 231.7 → 232.3).
8. 233.24 jump from the bridge onto 829–869 @ 191 (233.54), **233.81 jump, then Left**: at 233.95 box 814–843, y 106–137, at the door's side; gone at **233.98**.

**How the clear is known:** Nib disappears at the door without a burst (every death shows flying squares); his dark shape stands in the door 234.0–234.5; the door then sinks
into its block (234.4–234.65); no respawn; next is the end-of-level transition.

**Tightest margins.** Saw in a10, 217.24: Nib's box corner was ≈ 2–3 px **inside** the disc's circle (boxes overlap ≈ 8 × 8 px) and he lived; one frame earlier and one later 5–11 px of air. So ≈ 0.
Otherwise: ≈ 0.13 s between his jump and the box's slide (213.70 / 213.83); ≈ 0.3 s on the sliding half if he stops at 637–651.

### Observation versus inference

- **Solid:** layout; R25-5-1 and -2 (6 runs); R25-5-3 (3 and 5 falls); R25-5-4 timing (4 runs); counter-examples checked as noted.
- **Two attempts only** (a9, a10): the saw and the bridge. Speeds and intervals agree; for the saw's trigger the x is good to ≈ ± 10 px.
- **Inference:** the box is meant to push a Nib who waits at the right end of the centre block into the gap (he never waited there long enough).
- **Inference:** the stage's idea: the near right platform is fake and sends Nib left, the left side ends at a fake platform and sends him right, the saw stops the first run at the door, the bridge gives the second run.

**UNKNOWN**
- Whether the box pushes, crushes or kills on contact.
- Whether the saw can be beaten by a jump, and whether it would start for a Nib coming from the left or from below on the bridge (it was already used up in every such pass).
- Whether the door can be reached without the bridge (923–966 to 829–869 @ 191 is a 54-px gap, within Nib's jump; nobody has done it after the saw).
- Whether 731–771 @ 191, 923–1011 @ 386 and @ 431, the left low block and the right low block are real; the fake low row right of x 906; the fake left platform left of x 580.
- The y limits of the position triggers (only the heights given above were tested).
- Whether the bridge's trigger is the landing on 923–966 or the position.
- Saw spin: the disc looks round and its teeth, if any, are below the capture's resolution.
