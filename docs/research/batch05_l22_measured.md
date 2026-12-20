# Reference L22 — measured notes (Batch 05, owner's play, passive recording)

Status: **5 / 5 stages measured** (recording `b05_l22_c01–c03`, 2026-12-20 17:42–17:54; the owner played and cleared all
five, Claude recorded passively). The lead checked the key events of every stage on the frames ("Cross-check" notes).
Captures: `~/qaplay-runs/batch05/b05_l22_cNN` (local only, not in git). Slices and scripts named in the stage sections sit in
a session scratch folder and may be gone: cut them again from the chunks with `slice.py`.

## Level summary: "Bombs" (reference Part 2, door 6)

One idea, five rules: teal bombs fall from above, and the safe place changes meaning in every stage.

| Stage | Idea | Safe place | Attempts | Trap deaths | R-IDs |
|---|---|---|---|---|---|
| S1 | One full row, no gap; a shelter that splits over Nib | far-left strip, beside a deadly open edge | 11 | 10 | R22-1-1…6 |
| S2 | Pairs that look alike: one bomb, one step; 96-px steps, 57-px jump | between the two | 9 (1 ended by Restart) | 7 | R22-2-1…10 |
| S3 | Four rows with a gap; row 2's gap moves, row 3's does not; the last bomb becomes a rocket | the real gap, then one jump | 6 | 5 | R22-3-1…8 |
| S4 | Rows on a clock; button 1 reverses and slows the controls, button 2 makes them normal and fast; gapless diagonal wave | each row's gap, then the door | 7 | 6 | R22-4-1…8 |
| S5 | Five corridors, one homing bomb in each; the ceiling's remnant is the shelter and shrinks, slides or moves | under the final plank | 6 | 5 | R22-5-1…9 |

Total: 39 attempts, 33 trap deaths, 1 manual restart, 5 clears, 41 R-IDs.

Common to all stages (each measured separately): bomb ≈ 34–37 × 46–49 px in the terrain's colour; it explodes on terrain or on
Nib; the drawn blast is ≈ 90–135 px wide, gone after ≈ 0.4–0.6 s, with screen shake. Fall speed differs per stage. The exact kill
shape is **UNKNOWN**: S3 killed at 54 px from the centre and spared at 69; S4 killed at 48 and spared at 58. S3's 54
(killed) and S4's 58 (spared) bound one common reach at ≈ 54–58 px, if the stages share one rule.

**Owner's decisions for Level 022 (2026-12-20):**
- **S2's cage (R22-2-3) stays as in the reference**: a Nib caught inside the safe bomb is not pushed out; the player
  restarts and learns to avoid the corner. (The reference sometimes lets Nib out, reason UNKNOWN.)
- **S5 keeps its difficulty**: the ≈ 0.3 s margin in the last corridor and the restart from the first corridor are not
  eased. The aim is to be **harder than the reference**.

## Method and units

Same frame of reference as L20 and L21: screen px of the 1600 × 720 landscape capture, capture scale 0.35 (one
capture px = 2.86 screen px: positions ± 3 px), recorder `--every 2` (≈ 33 ms between samples: times ± 33 ms).
Nib's movement: `tools/research/nib_motion.py RUN --from MS --to MS` (classes: walk, bump, cell-hop, step-jump,
jump, jump-down, rise, fall; see the script's header). Checked on L20 (`l20s1_a1`: 242–246 px/s, run pose 29 px wide)
and L21 (`l21s1_a10/a17`, `l21s2_a7/a9`: 137–139 px/s held walk, walk pose 16–17 px; cell hops 48 px, 200 ms, dx 0).

## Chunk c01 (0–240 s)

| Time (s) | Screen |
|---|---|
| 0–125 | map ("LEVEL DEVIL", death counter 726 → 729) and an orange / dark-brown level with a pause menu (55.6 s, 111.4 s): **which level is UNKNOWN** (ask the owner) |
| 135.6–137.7 | map "LEVEL DEVIL-er" (Part 2), cursor on door 6, sign "Bombs", death counter 729: **L22 confirmed**; then the devil transition, **purple** |
| 137.8–225.2 | **S1** (HUD square 1), sand (198, 189, 121) / teal (36, 113, 126); cleared at 225.2. "Skip >>" button from ≈ 163 s (not used) |
| 227.4 – ≈ 236 | ad (the owner closes it) |
| 239 | HUD square 2 = stage 2 |

## Nib's movement per stage

| Stage | Window | Walk (steady, ≥ 1 s) | Pose width | Jump (flat ground) | Cell hops | Bumps | Falls | Evidence |
|---|---|---|---|---|---|---|---|---|
| S1 | c01 140–233 s | **median 242 px/s** (n 11; 300-ms windows: median 243, p90 247); first-to-last mean median 236 | 29 px (run pose) | **ballistic**: head rise 57 px (n 13, all 57.1), apex +200–235 ms, back to the start level +468–503 ms, dx up to 123 px (sideways carry) | **none** | 3 (5.7–8.6 px) | 6 (54–57 px drops) | c01 181.1, 181.8, 186.9, 199.2, 216.2 s (jumps) |
| S2 | c01 238 s – end, c02 0–114 s | median 241, p90 243, max 246 (n 23, any length; only 4 walks ≥ 1 s, median 190, include slower stretches: cause UNKNOWN) | 29 px | ballistic: 57 px (n 11 flat jumps, median), apex +200 ms, back at +534 ms (median) | none of the L21 kind (4 tagged, but with dx 49–99 px: jumps onto a step) | 28 (5.7–8.6 px; at least some are jumps inside the cage, R22-2-3) | 11 | c02 19.3 s (jump) |
| S3 | c02 165–228 s | 232–248 in 11 of 17 walks; the other 6 at 70–162 (cause UNKNOWN) | 29 px | **ballistic**: 57 px (n 3, plus 1 of 54 px), apex +198–202 ms, down again ≈ 0.45 s after take-off (c02 207.40–207.85, read on the frames); the floor is flat, so none of these lands on a step: the tool stopped at the apex and tagged them rise / cell-hop | none of the L21 kind | 1 | 0 | c02 207.4, 208.7, 209.8, 211.6 s |
| S4 | c02 216 s – end, c03 0–34.2 s (measured from c02 222 s) | **three speeds, set by two floor buttons** (S4 section): normal ≈ 245 (n 4), reversed and slow ≈ 90 (82–94, n 16), fast ≈ 356 (323–360, n 3) | 29 px | ballistic: 54–57 px, apex +198–234 ms, back at +469–532 ms | none of the L21 kind | 1 | 0 | c03 3.8, 8.5, 11.2, 12.8 s |
| S5 | c03 60–163 s | **median 242**, p90 245, max 246 (n 46; 26 walks ≥ 1 s: median 242) | 29 px | one 57-px jump from the flat floor into the door (c03 156.8 s, apex +232 ms, dx 80 px), no full landing seen; the 4 others are low (11–20 px), as expected in 48-px corridors (Nib is 40 tall) | none | 2 | 2 | c03 156.8 s |

Reading so far: all five L22 stages use the Part 1 movement (run pose, walk ≈ 242 px/s, jumps with sideways carry),
not L21's 137 px/s walk and straight 48-px hops. S4 changes speed and direction with two floor buttons. The full jump arc is
seen in S1–S4; in S5 one rise fits it (height, apex time) but ends in the door. Tool caveat: a jump
whose apex is held for 3 samples can be tagged rise or cell-hop, so those tags alone do not prove a step.
The low "jumps" (11–20 px) come from the low corridors in S5; in S3 and S4 (no ceiling) they are unexplained, maybe a
tracking artefact. No conclusion for World 02 yet
(L23–L25 not measured).

---

## S1 (a flat room; eleven bombs fall when Nib passes the middle-left; the shelter opens over whoever hides under it) — cleared by the owner (recording `b05_l22_c01`)

Owner's play, recorded passively. Times are c01 ms or s. Window: map until 135.7 s, devil transition 135.9–137.7,
Nib standing at the spawn from 137.8, door entered at **225.2**, then an ad (227.4 to ≈ 236), and stage 2 on
screen at 239.4. **11 attempts, 10 deaths, clear.** Spawn to clear: 87.4 s; the clearing attempt 214.2 → 225.2 = 11.0 s.
Sampling: whole window every ≈ 67 ms; the key events every ≈ 33 ms (positions ± 3 px).

**Level identity:** the map at 135.7 s is "LEVEL DEVIL-er" (Part 2). The cursor is on the 6th door, doors 1–5 are
coloured, the sign reads **"Bombs"** and the death counter 729. L21 was door 5, so this is L22.

**Layout at rest** (138.4 s, pixel rows / columns read):
- Play area x 160–1440. One flat floor, top at y 480, over the whole width. No ceiling, wall, step or gap is drawn.
- Nib spawns at x 263–280, feet 480 (14–17 × 40).
- Door: outer box x 1303–1351, y 431–480 (grey, terrain-coloured frame), on the floor.
- The room looks **empty**: no bombs and no platform at rest. (The "row under the ceiling" in the overview is the bomb
  row already falling.)
- Colours: air (198, 189, 121), terrain, bombs, platform and blasts all the same (36, 113, 126), side bands
  (158, 151, 97), door (200, 200, 200), Nib black.

```
y 0    . . . . B1  B2  B3  B4  B5  B6  B7  B8  B9  B10 B11 . . .    (bombs enter from above, after the trigger)
y 349              [PLATFORM 466-560]                                (rises out of the floor, after the trigger)
y 480  ===N=======================T==========================D===   N spawn 271, T trigger ~590, D door 1303
x      160 271    466-560         590                        1303  1440
```

Bomb centres: x = 320 + 96·k, k = 0…10: 320, 416, **512**, 608, 704, 800, 896, 992, 1088, 1184, 1280
(34 wide, ≈ 46–49 tall). B3 is the one above the platform.

| R-ID | Trap | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| R22-1-1 | **Bomb row** (kills) | Nib moving right, centre x ≈ 590 (at the first frame with bombs his box is 577–603 … 591–614 in all 11 attempts). On the ground (9 attempts) or in the air (a10, a11). Not fired at centre ≈ 571 (a8 196.9, a11 215.6, both in the air). Once per life: no second wave in 12.7 s of walking about in a7 | 11 bombs enter from the top edge together, in one level row, and speed up as they fall. Bottom edge after the first visible frame (t0): +0.49 s y 43, +1.02 s y 123, +1.49 s y 209, +1.96 s y 309; fit y ≈ 75 t + 44 t² (max residual 8 px), so ≈ 300 px/s at the floor. They reach platform height (y 349) at **+2.1 s** and the floor (y 480) at **+2.7 s** (2.69–2.72 s in a1, a3, a5, a6, a11) | 139.76–142.49 (a1) and every attempt |
| R22-1-2 | **Blasts** (kill) | a bomb touching the floor, the platform or Nib | Each bomb becomes a cluster of terrain-coloured squares, randomly placed, ≈ 90–130 px wide, ≈ 115 high above the floor; full size after ≈ 0.07–0.1 s, shrinking, gone after ≈ 0.45–0.5 s; the screen shakes (up to ± 14 px). On the floor neighbouring blasts join: **no gap between bombs** (Nib at 837–851, between B6 and B7, dies). Drawn limits: left end x ≈ 257–270; B2's right end ≈ 474–480, B4's left end ≈ 546–563 | 142.49–142.95 (a1), 148.24, 206.31 |
| R22-1-3 | **Rising platform** (moves only; the shelter) | same trigger as the bombs: it leaves the floor at t0 + 0.30–0.35 s | Terrain-coloured slab, x 466–560 (94 × 22), hidden in the floor; rises at a constant **≈ 150 px/s** from y 480 and stops with its top at **y 349** at t0 + 1.2 s. It stops bomb B3: that bomb explodes **on top of it** (t0 + ≈ 2.15 s) and does not hurt Nib standing below, box 451–466 (a9, 205.75) | a1 140.11–140.98; a2, a3, a5, a11 |
| R22-1-4 | **The platform splits open** over Nib (moves only, but lets B3 through: kills) | armed ≈ **2.0 s after t0**; then as soon as Nib is under it: centre x from ≈ 470–478 to at least 535, on the ground or in the air. Standing or jumping below it earlier does nothing (a8: at centre 497 from 199.26 to 200.08). Nib at centre 458 (a9, until 205.75) does not fire it | Splits at the middle (x 513); the two 47-px halves slide apart at ≈ **300 px/s** for ≈ 0.25 s to x 391–440 and 586–631 and stay: gap 440–586. **Before the bombs reach it** (t0 + 2.0 s): B3 falls through the gap on Nib, and the halves stop **B2 and B4** instead. After B3 has already exploded on it (a9, split ≈ 205.86): nothing falls through. After the wave (a7 181.82, a11 221.86): harmless | 161.14 (a4), 172.66 (a6), 200.08 (a8), 205.86 (a9), 211.34 (a10), 181.82 (a7), 221.86 (a11) |
| R22-1-5 | **Bomb contact** (kills) | a falling bomb touching Nib | The bomb explodes at once, above the floor, before the others land. Nib standing at box 1069–1083 under B9 (centre 1088) is hit 0.15 s before the rest land (a5) | a4 161.79, a5 167.43, a8 200.50, a10 211.86 |
| R22-1-6 | **Open left edge** (kills) | Nib going past the left edge of the play area, x ≈ 160 | There is no wall: Nib is cut off by the side band as he leaves and bursts when about half of him is outside, on the ground (a3) or in the air (a7). **Not a blast**: a7's death comes 12.4 s after the last bomb; in a3 the nearest blast begins ≈ 100 px away. Standing at 171–186 is safe (a11) | 155.80 (a3), 192.24 (a7) |

Nothing else was revealed: in a7 (179.8–192.2) and a11 (220.2–225.2) the owner crossed the room after the wave, jumping
often, and neither the floor nor the door changed (a7 turned back at x ≈ 1111, a11 went on to the door).

**Attempts** (death time = first frame in which Nib is gone; boxes are Nib's last position)

| Attempt | Nib at spawn | t0 (first bomb frame) | Death time | Cause |
|---|---|---|---|---|
| a1 | 137.8 | 139.76 | **142.49** | Waited in the open at 837–851, between B6 and B7: floor blasts (R22-1-2) |
| a2 | 144.06 | 145.53 | **148.24** | Ran for the door without stopping; blasts caught him in the air at 1234–1263, ≈ 40 px short of it |
| a3 | 149.94 | 153.03 | **155.80** | Ran back left, missed the safe strip and left the room at x 160 (R22-1-6), as the bombs landed |
| a4 | 157.17 | 159.18 | **161.79** | Walked under the platform; it split (161.14); B3 hit him at 477–491 (R22-1-4 / 5) |
| a5 | 163.5 | 164.86 | **167.43** | Ran right, stopped at 1069–1083: B9 fell on him (R22-1-5) |
| a6 | 169.40 | 170.67 | **173.41** | Split (172.66) while he walked left under it; jumped on left, B1's floor blast at 340–369 |
| a7 | 175.22 | 176.56 | **192.24** | **Survived the wave** at the left, box 183–211 (179.1–180.4); split the empty platform; walked to 1111, turned back, jumped out of the left edge (R22-1-6) |
| a8 | 193.85 | 198.13 | **200.50** | Jumped on the spot under the platform; it split (200.08); met B3 in the air, head at y 377 |
| a9 | 201.80 | 203.61 | **206.31** | Waited left of the platform (451–466), so B3 exploded on it; then stepped under it (split, harmless) and stood safe at 500–517; in the last 0.1 s walked left, 480–506, into B2's blast |
| a10 | 207.98 | 209.35 | **211.86** | Waited at 469–483; stepped right at 211.33, split 211.34; B3 hit him at 489–503 |
| a11 | 214.23 | 216.91 | **cleared 225.2** | Safe strip at the far left, then the door |

By cause: floor blast 4 (a1, a2, a6, a9), B3 through the split platform 3 (a4, a8, a10), other direct hit 1 (a5), left
edge 2 (a3, a7).

After a death the HUD row stays while the pause / restart / Skip buttons go; dots then gather at the spawn and Nib is
back ≈ 1.4–1.7 s after the death with everything reset. The "Skip >>" button appears from the reset after the 4th
death (163.05). Not used.

**Solution (owner, a11):**
1. Walk right past x ≈ 590 to fire the bombs (t0 = 216.91), turn at box 694–709 (217.44).
2. Walk left, under the rising platform (Nib's centre left of it by 218.45 = t0 + 1.5 s, before it is armed), on to
   the **far-left strip**: lands at 174–200 at 219.65, stops at 171–186. The blasts start at 219.63 and end ≈ 220.1.
3. Wait for the blasts to end (he left at 220.78).
4. Walk right. The platform splits at 221.86, harmless. Go on to the door (he jumped 4 times on the way, not needed): 225.2.

The strip: shown safe at boxes 171–217 (a7, a11). It lies between the deadly edge (x 160) and B1's blast (drawn from
x ≈ 257). From the trigger to x ≈ 240 is ≈ 350 px = 1.45 s at 242 px/s, against 2.7 s: **≈ 1.2 s to spare**.

**Wrong routes seen:** waiting between bombs (a1); outrunning the row (a2: running without a stop he was ≈ 40 px short,
and the trigger-to-door distance, ≈ 715 px, takes ≈ 2.95 s against 2.7 s); hiding under the platform (a4, a8, a10);
running left too far (a3, a7).
**A second solution, seen but not completed (a9):** stay just left of the platform (centre ≲ 465) until B3 explodes on it
(t0 + 2.15 s), then step under it and stand still at centre ≈ 500–520 until the blasts end. The drawn blasts of a9 leave
x ≈ 480–563 free. He moved out of it ≈ 0.1 s too early.

UNKNOWN (S1):
- Blast kill shape: whether it is the drawn squares (random per blast), a fixed box or a radius, and how long it kills.
  Settled by: a Nib standing at x 220–260, and one walking into a late, shrinking blast.
- R22-1-4 trigger: exact left edge (470–478) and right edge (≥ 535), and whether it is armed by time (≈ 2.0 s) or
  by the bombs' height (bottom ≈ y 310): the two always coincide in this recording.
- Whether the platform rises from the same trigger with a 0.3 s delay (as read here) or from its own zone nearby.
- Whether the platform is solid for Nib (stand on it, ride it up): never touched.
- After an early split the halves take B2 and B4. The drawn blasts of a6 leave ≈ 386–474 and ≈ 566–640 free: a possible
  third shelter under a half, never tried.
- The right edge (x 1440) and the space right of the door (1351–1440): never visited.
- A t0 trigger from standing exactly at the line, or from the right side: not seen.
- Restart by tap or automatic: not separable.

### Design notes for our Level 022·1

Reference mechanics against earlier notes (checked: a text search of the `batch0*_measured.md` files for "bomb", the
L21 S4 section, and the headers of `falling_block.gd`, `moving_block.gd` and `sliding_hazard.gd`):
- **New:** a full-width bomb row with joined blasts (the only earlier "bomb" found is L16 S3's pickup, R16-3-2, a
  different thing); a shelter that betrays whoever uses it at the last moment; a safe place next to a deadly open edge.
- **Like earlier levels:** the platform opening in two halves resembles connectors that open on Nib's position (R21-4-1).

What a faithful copy needs:
1. Empty-looking room; one trigger at x ≈ 590; row of 11 bombs, 96-px pitch, entering at the top, ≈ 2.7 s to the floor.
   The speed matters: the door must stay just out of reach (a2).
2. A bomb that explodes on floor, platform or player, with its own blast. `FallingBlock` falls and lands, but its header
   shows **no blast**: new engine work (small), plus the blast look and the shake.
3. The platform: `MovingBlock` with `start_hidden` can do the rise; the split needs two blocks side by side, each
   with a second step (± 75 px in 0.25 s) held until Nib is below **and** 2.0 s have passed. Whether hold zones can
   combine a delay and a position was not checked.
4. No side wall on the left: leaving the room kills. The safe strip (≈ 170–240) must stay wide enough to read.
5. The bombs stop at whatever they meet, so the split has to change which bombs reach the floor (B3 or B2 + B4).

Cross-check (lead, on the frames): the map (door 6, "Bombs"), the platform rising and splitting over Nib (198.66–200.33), a11's wait
at the far left with the late, harmless split (218.85–224.99) and the death at the left edge (191.51–192.38) all confirmed.

---

## S2 (falling vases: the right one is a bomb, the left one is your step) — cleared by the owner (recording `b05_l22_c01` end, `b05_l22_c02` 0–112 s)

Owner's play, recorded passively. Times are c02 ms / s unless marked c01 (c02 time = c01 time − 241.483 s; ≈ 1.5 s
between the chunks is not recorded). Slices: `s2b` = c02 0–114 s every 2nd frame (67 ms), and `s2/full` = every
frame (33 ms) around each trap event. Positions ± 3 px; during the blast shake ± 15 px. "x" of Nib = centre of his
box (14 wide standing, 26–29 wide running). 9 attempts: 7 killed by traps, 1 ended with the Restart button, 1 cleared.

**Window:** room opens c01 238.3 s (HUD squares finish filling at 239.36), first input c01 239.56. Nib enters the
door at **c02 110.6 s**. The door, its vase and the empty room stay until the ad (≈ 112.5 s). After the ad,
162.5–164.8 s shows the same **empty, finished** S2 room (no Nib, no door, four vases at rest) with the "AD-FREE"
offer on top of it 163.3–164.4: **no S2 play there**. Devil transition 164.9–166.7; **S3's room is first visible
≈ 166.8 s, Nib ≈ 167.1, first input ≈ 167.5**.

### Layout at rest (c02 13.0 s, before the first trigger; screen px)

```
 door
 |▯ |                                                       step 1: x 160–391,  top y 191 (door x 205–242, y 148–191)
 |██|D                                                      step 2: x 391–582,  top y 288
 |█████|C                                                   step 3: x 582–822,  top y 385
 |████████|^^B^^|██████|A       .N|██                       pit:    x 822–968,  spike tips y 465, base 477
                                                            block:  x 968–1160, top y 385
                                                            start pit: x 1160–1351, floor y 480; wall x 1351–1440, top 385
```
- Colours: air (198, 189, 121) sand, terrain (36, 113, 126) teal, door light grey with a teal frame. Vases are the
  **same teal as the terrain**, ≈ 37 wide × 46–48 high, flat lip and round belly. No vase is in the room at rest.
- Spawn: box x 1325–1340 (1320–1334 on the first entry), feet y 480, at the pit's right wall. The way is right → left.
- **Every step is ≈ 94–97 px high; a ground jump lifts Nib only 57 px.** No step can be climbed without a vase
  standing at its foot. The spike pit is 146 px wide.
- Final resting places of the vases: **A** x 1165–1202 (top 434), **B** x 877–914 in the spikes (top 434),
  **C** x 591–625 (top 337), **D** x 400–434 (top 240). Each sits against / near the foot of the next wall (B: in
  the middle of the spikes).

### Traps

**Common vase behaviour.** Vases fall straight in from above the screen, after Nib passes a trigger column, going
left. Assuming one delay for all triggers, a delay of **≈ 0.50 s** to the first visible pixel fits every column below
(spread 24–30 ms at A and B, 8 and 5 lives). Fall: ≈ 145 px/s at first, ≈ 210 after 1.4 s, ≈ 250 px/s at 2 s (not
free fall). There are two kinds **drawn exactly the same**:
- **bomb vase**: blows up on landing, or at once on touching Nib. Blast = a terrain-coloured **square ≈ 125–134 px**
  centred on the vase, full size within 2–3 frames (≤ 100 ms), breaking up after ≈ 0.45–0.5 s; the whole screen
  shakes meanwhile. It kills Nib and does no lasting damage to terrain, spikes or the other vases.
- **safe vase**: lands, stays, is solid, carries Nib. Never exploded in 9 attempts.

| R-ID | Trap | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| R22-2-1 | **Pair A, right vase = bomb** (start pit) | Nib leaves the spawn going left: x ≈ 1320, i.e. practically his first step. First seen 0.51–0.53 s later. "First move" and "x ≈ 1320" cannot be told apart | Falls at x 1311–1345 (centre 1328), lands y 480 ≈ **2.3 s** after it shows (≈ 2.8 s after the trigger), explodes on landing. Blast covers x ≈ 1265–1351 (the rest is inside the wall). **Lethal edge between 1260 and 1274**: Nib standing with right edge 1260 survived (0.95 s, att 1); right edge 1274 in the air died (20.45, att 3). Touching it in the air also sets it off: 15.75, Nib's head y 385, vase bottom ≈ 385. The blast still kills who walks into it: 90.48–90.54 | 13.78, 18.10, 22.69, 34.00, 55.6, 69.78, 88.10, 92.9; blasts 0.95, 15.75, 20.45, 25.06, 36.37, 58.0, 72.1, 90.48, 95.29 |
| R22-2-2 | **Pair A, left vase = safe step** | same as R22-2-1, falls level with it | Falls at x 1165–1202, rests at y 434–480. Nib climbs: jump onto it (feet 431), second jump onto the block (385). Landing on Nib **does not kill**. Nib near its edge (box 1188–1202) was moved out to 1211–1225 in ≤ 67 ms with no button held (24.93 → 25.00) | all lives |
| R22-2-3 | **The safe vase as a cage** | standing in the corner under vase A: box 1165–1180 when it lands | Nib is not killed but ends up **inside** the vase, between its body and the wall. He can shift only ≈ ± 10–20 px (left as far as box 1140–1168, drawn inside the terrain wall) and most jumps are 3–6 px bumps. Att 6: free after 3.4 s (57.98 → 61.45, one jump came out normally, up to head y 374; why that one worked is UNKNOWN). Att 7: **14.8 s** with ≈ 28 separate presses (left, right and jump) (72.1 → 86.9), never out → owner pressed Restart. A soft-lock, not a death | 57.9–61.6, 72.0–86.9 |
| R22-2-4 | **Pair B, right vase = bomb, slides in sideways** (block's left edge) | x ≈ **1126** going left on the block (shown 0.49–0.52 s later, 5 lives) | Three-part path: shows at x 1117–1154 and falls straight for ≈ 0.55 s (to y ≈ 30–75), then **slides left while falling** (≈ 180 px/s, 8.95–9.7 s) to x 974–1008, then straight down. The path is the same whether Nib is at 972, 1138 or 1164: scripted, not aimed. Lands on the block's left edge (y 385) ≈ 1.95 s after it shows and explodes: x ≈ 928–1055, y ≈ 270–385. Waiting at that edge = death by contact (10.2, Nib 965–980). Survived at left edge ≥ 1117 | 8.41, 27.96, 38.41, 63.79, 97.36; blasts 10.2, 29.92, 40.35, 65.70, 99.33 |
| R22-2-5 | **Pair B, left vase = stepping stone in the spikes** | same as R22-2-4 | Falls at x 877–914, rests **in** the spikes, y 434–477. Nib can stand on it (feet ≈ 434–437, box from 868–882 to 905–920) and jump on to step 3. Spikes on both sides stay deadly | 43.06–43.6 (att 5), 101.1–101.9 (att 9) |
| R22-2-6 | **Spike pit** (static, always visible) | contact | Row of teeth x 822–968. Kills. Both deaths were jumps that came down in the **right gap** between vase B and the block (Nib left edge 948 and 922; the vase's right edge is 914): undershoot of the jump onto the vase | 31.93 (att 4), 67.45 (att 6) |
| R22-2-7 | **Pair C, right vase = bomb** (step 3) | x ≈ **792** going left, about 30 px after landing on step 3 (shown ≈ 0.51–0.54 s later, 2 lives) | Falls at x 782–817 (behind Nib), lands y 385 ≈ 2.0 s after it shows, explodes: x ≈ 733–866, y ≈ 270–400. Nib at 697–711 and 705–720 survived (≥ 13 px clear) | 44.50 → 46.50, 102.77 → 104.76 |
| R22-2-8 | **Pair C, left vase = safe step** | same | Falls at x 591–625, rests y 337–385 at the foot of step 2. Same two-jump climb (feet 337 → 288) | 46.5–49.2, 104.8–106.4 |
| R22-2-9 | **D: two vases one behind the other in the same column; the first is the bomb** (step 2) | x ≈ **598–600**, i.e. already while climbing from vase C (shown ≈ 0.50–0.52 s later, 2 lives) | D1 falls at x 397–434, lands y 288 ≈ 1.6 s after it shows, explodes: x ≈ 391–480 (left half inside step 1's wall). D2 shows **≈ 1.1 s after D1** in the same column, falls **through the blast unharmed**, rests y 240–288 ≈ 0.7–0.75 s after D1's blast and is the safe step (feet 240 → 191). Standing at D's landing place too early = blast (not seen). Survived at left edge 545 and 562 | 48.77 / 49.91 / 50.37 / 51.1; 106.42 / 107.52 / 108.04 / 108.7 |
| R22-2-10 | **Door vase = bomb, alone** (last trap, step 1) | x ≈ **436** going left, while climbing from vase D (shown ≈ 0.50 s later, 2 lives) | Falls at x 254–288, just right of the door (door right edge 242), lands y 191 ≈ 1.2 s after it shows. Waiting in front of the door = death by contact (53.80, Nib 280–294, vase bottom ≈ 154). A Nib who keeps running enters the door ≈ 0.6 s before it lands. It still falls after the clear and its blast (x ≈ 205–330) leaves no door on the screen: only drawn, Nib is already in | 52.84 → 53.80, 110.02 → 111.2 |

Not a trap: the door does not move and is real. On entry it fills with a grey Nib shape and teeth close it
(110.6–111.2).

### Attempts

| Attempt | Starts (Nib formed) | End | Cause |
|---|---|---|---|
| 1 | c01 238.5 | **10.2** | R22-2-4: stopped at the block's left edge (box 965–980) and waited; bomb vase B came down on him |
| 2 | 12.5 | **15.75** | R22-2-1: jumped right into the falling bomb vase A (contact in the air) |
| 3 | 17.1 | **20.45** | R22-2-1: hopping in place at x 1261; blast on landing (right edge 1274) |
| 4 | 22.0 | **31.93** | R22-2-6: passed A and B's blast, jumped from the block, fell short of vase B into the spikes |
| 5 | 33.5 | **53.80** | R22-2-10: climbed everything, stopped right of the door; the door vase hit him |
| 6 | 55.1 | **67.45** | caged in vase A 3.4 s (R22-2-3), got out, passed B, then spikes right of vase B (R22-2-6) |
| 7 | 69.1 | **86.9** | R22-2-3: caged in vase A; **Restart button** (icon darkens from 86.67, Nib bursts 87.0). Not killed by a trap |
| 8 | 87.3 | **90.54** | R22-2-1: stood safe at 1194–1208, then ran right into the blast just after the landing |
| 9 | 92.2 | **cleared 110.6** | clearing attempt 18.4 s |

Each trap death: dots burst, shake ≈ 0.5 s if a bomb is involved, the Pause / Restart icons disappear, the room is
reset with no vases after ≈ 1.0–1.4 s (≈ 1.9 s in att 1) and Nib reforms ≈ 1.3–2.3 s after the death. No caption.
The "Skip >>" button shows from attempt 5 on; not used. All triggers re-arm on every restart.

### Solution (owner, attempt 9)

1. From the spawn run left (92.4). The A pair shows at 92.9. **Stand at box 1211–1225**, between the two vases:
   right of vase A (edge 1202), left of the blast (≈ 1265). Vases land and the right one explodes at 95.29.
2. Jump onto vase A (96.0–96.4), jump onto the block (96.6–96.9). Walk left past x ≈ 1126 (arms B, shown 97.36).
   The owner walks on to the edge, jumps and turns back to box 1128–1142; blast at 99.33.
3. Run left, jump from x ≈ 995 (100.5) onto vase B (101.05). Reposition to its left half, jump (101.9) to step 3.
4. Keep going to the foot of step 2 (C pair shown 102.77), turn back and stand at box ≈ 668–720, clear of both
   C vases (625 and ≈ 733). Blast 104.76.
5. Jump onto vase C (105.6–106.0), jump onto step 2 (106.2–106.45). Go back right to box 545–560 and wait for
   D1's blast (108.04) **and D2's landing (≈ 108.7)**.
6. Run left, jump onto vase D (109.4–109.7), jump to step 1 (109.85–110.1) and **do not stop**: into the door at 110.6.

Wrong routes seen: waiting under any right-hand vase; waiting in the left corner of the start pit (cage); jumping
straight at the spikes without reaching vase B; stopping in front of the door.

### UNKNOWN

- Pair A's trigger: first leftward input, first movement, or x ≈ 1320. A life where Nib stands still at the spawn
  for > 3 s would settle it (the longest seen is ≈ 1.2 s on the first entry, with no vase).
- The fixed 0.50 s delay is an assumption that fits all five columns; trigger x and delay are not separable for C, D
  and the door (2 lives each). With another delay the columns shift by ≈ 2.4 px per 10 ms.
- Whether a **safe** vase B, C or D hurts when it lands on Nib (only A was tested: harmless).
- Why the cage opened at 61.45 and not in attempt 7.
- Whether the blast kills during its whole ≈ 0.45 s or only at first: the latest kill is ≈ 70–100 ms after landing.
- Blast of the first vase D or of C on Nib: never seen to kill (nobody stood there); taken as the same bomb.
- Whether the first pair A was armed in the same way in attempt 1 (its trigger lies in the chunk gap).
- Restart rule: in all 7 trap deaths the room reset comes 0.13–0.4 s after a press of Left or Right
  (11.85, 16.59, 21.39, 33.03, 54.62, 68.60, 91.54 s), while presses ≲ 0.8–0.9 s after the death did nothing. So a
  press restarts after a short lock. Whether it also restarts by itself with no press: UNKNOWN.

### Design notes

- **New mechanic:** paired identical falling objects, one a bomb and one the only way up. The room is impossible
  without the falling objects (steps ≈ 96 px, jump 57 px). L16–L21 notes have one bomb (R16-3-2, a pickup look-alike)
  but no landing blast, no blast square and no hazard that becomes a step.
- The rule the player learns is "**the right one explodes, stand between them**"; D breaks it (same column, first
  one explodes), and the door vase breaks it again (no safe partner: never stop). B breaks "they fall straight".
- A faithful copy needs: a falling object with constant-ish speed (≈ 145 → 250 px/s) and an optional sideways
  drift; a bomb flag (contact **or** landing), a 125–134 px square blast for ≈ 0.45 s plus shake; a safe flag (solid,
  carries Nib, pushes him out sideways, never kills); bodies that are not destroyed by another vase's blast; a landing
  place in the spikes that can be stood on; one-shot triggers re-armed per life with ≈ 0.5 s delay.
- The cage (R22-2-3) looks like a defect of the reference, not a designed trap. Proposal, for the owner to decide:
  push Nib out to the open side, so no life ends in a soft-lock.

Cross-check (lead, on the frames): the cage (72.0–86.1, with presses that do nothing), the whole clearing attempt (92.98–110.02)
and the door vase's kill (53.05–53.95) all confirmed. The "vases" here are the same drawing as the "bombs" of S1, S3 and S4.

---

## S3 (four falling bomb rows with moving safe gaps, then a bomb that turns into a rocket) — cleared by the owner (recording `b05_l22_c02`, 166.6–212.7 s)

Owner's play, recorded passively. Slice `l22/s3/full` in the session scratchpad = c02 165.5–229.0 s, every frame (≈ 33 ms).
All times are c02 ms or s. Coordinates are screen px (± 3 px). "Nib x a–b" is his box; the run pose is 26–29 px wide,
standing is 14 px. Bomb x = the bomb's centre. During blasts the whole picture shakes by up to ≈ ± 15 px, so positions
read in those frames are less exact.

Boundaries: the purple transition opens at 166.6, Nib stands at the spawn by 166.87, the HUD shows ■■■□□.
The clear is at 212.73 (Nib disappears into the door). The transition to S4 starts at ≈ 214.1 and S4 is on screen at 216.6.
The rest of the window given for S3 (to 228 s) is S4. **6 attempts, 5 deaths, then cleared.**

**Layout at rest**

```
x 160                                                                  1440
   (empty air: no ceiling, no platforms, no visible hazard)
   Nib                                                              door
   217-231                                                       1351-1400
 ===================== floor, top y 431 =============================
   (air again below y ≈ 480)
```
- Floor: one flat slab, x 160–1440, y 431–480. No hole or step was ever seen in it.
- Spawn: Nib x 217–231, head y 394, feet y 431. Door: x 1351–1400, y 386–431, right of everything.
- Left side: open, no wall; walking out at x 160 kills (R22-3-2). Right side: not tested beyond Nib x 1414.
- Colours: air (198, 189, 121), terrain / bombs / blasts (36, 113, 126), side bands (158, 151, 97), door inside
  (200, 200, 200). The bombs have the terrain's colour.
- Bomb: round body with a flat cap, ≈ 35 px wide, ≈ 46–49 px tall. Spacing in a row ≈ 96 px. Each row lacks bombs in
  one place, so two neighbours are 240 px apart: the **safe gap**.

| Row | Bomb x when it lands | Safe gap (bomb centres) |
|---|---|---|
| 1 | 224, 320, 416, 511, 751, 849, 944, 1040, 1136, 1231, 1329 | 511–751 |
| 2 | appears as 177, 271, 369, 464, 560, 656, 751, 991, 1089, 1184, 1280; lands with 656 → 800 and 751 → 896 | shown 751–991, **real 560–800** |
| 3 | 177, 271, 369, 464, 560, 656, 751, 991, 1089, 1184, 1280 (no slide) | 751–991 |
| 4 | 177, 271, 369, 464, 560, 656, 751, 849, 944, 1184, 1280 | 944–1184 |

| R-ID | Trap | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| R22-3-1 | **Bomb row 1** (starts the whole sequence) | Nib walking right. First seen with his left edge at 243–251 in 5 of 5 attempts; not yet there at 234–240. Not a timer: in att 1 Nib stood at the spawn ≥ 0.6 s with no row, and in att 3 (he went left) no row came | 11 bombs enter from the top edge together. Fall speed grows from ≈ 75 to ≈ 215 px/s over ≈ 1.2 s, then stays constant. Bottom reaches the floor 2.50–2.56 s after it appears | 167.60, 173.83, 180.25, 186.13, 197.69 |
| R22-3-2 | **Open left edge** | Nib walks out of the screen on the left | Death as his box reaches x 160 (last seen at x 160–180, gone one frame later). No object is visible there | 178.51–178.61 (att 3) |
| R22-3-3 | **Bomb contact** | Nib touches a bomb that is still in the air | That bomb alone explodes at once and kills; the rest of the row keeps falling and explodes on the floor | 176.34 (att 2, bomb 511), 184.69 (att 4, bomb 803) |
| R22-3-4 | **Floor blast** (every bomb of every row) | The row reaches the floor; blast visible ≈ 35–70 ms later | Each bomb becomes a solid-coloured square, at most ≈ 120 px wide (± 60 px from the bomb's centre) and ≈ 100–110 px high. It shrinks and breaks up, gone ≈ 0.5 s after landing. Neighbours 96 px apart overlap, so **only the 240-px gap is safe**. The screen shakes meanwhile. Killed Nib standing without contact at x 491–506 between bombs 464 and 560. He survived every time he stood ≥ 69 px from the nearest bomb centre (closest: x 717–731, bomb 800) | death 172.18–172.36; survived 170.2, 182.8, 188.7, 190.7, 192.7, 194.6, 200.2, 202.3, 204.3, 206.1 |
| R22-3-5 | **Row 2: the gap moves** | Timer / height, not Nib: the slide starts when the row's bottom is at y ≈ 200, ≈ 0.90 s after it appears. Identical in 5 of 5 rows, incl. the one in att 2 when Nib was already dead | Row 2 appears at the top in the frames where row 1 lands. Constant ≈ 215 px/s, floor after ≈ 2.0 s. It shows a gap at 751–991. Then bombs 656 and 751 slide right 144 px in ≈ 0.50 s (≈ 290 px/s) to 800 and 896 while falling: that gap closes and the real one opens at 560–800. After the slide ≈ 0.6 s are left before landing | slides 171.04–171.55, 177.28–177.74, 183.70–184.19, 189.57–190.08, 201.13–201.60 |
| R22-3-6 | **Row 3: same picture, no slide** (bluff) | Appears in the frames where row 2 lands | Same starting pattern and speed as row 2, but nothing moves: the gap stays at 751–991. A player who expects the slide and stays at 560–800 is under bombs 656 and 751 | 190.67–192.72 (att 5), 202.24–204.24 (att 6) |
| R22-3-7 | **Row 4 overlaps row 3** | Appears ≈ 0.25 s **before** row 3 lands (first seen 192.48 and ≈ 204.01; row 3 lands 192.70, 204.24) | Slightly slower, ≈ 200–205 px/s, floor after ≈ 2.1 s. Gap 944–1184. No slide. Its last bomb (1280) is the rocket | 192.48–194.59, 204.01–206.12 |
| R22-3-8 | **Rocket** (the bomb at x 1280 of row 4) | Row 4 landing; the other ten explode, this one does not | Within ≈ 65 ms it lies on its side, nose to the left (≈ 45 × 35 px, y 391–426, just above the floor). It waits until ≈ 0.5 s after landing, then flies left at a constant ≈ **430 px/s** across the whole floor and leaves at x 160 (≈ 2.5 s). On contact it explodes (≈ 100 px square) and kills. It starts between Nib and the door. One plain jump clears it | killed 195.57 (att 5, Nib standing at 1034–1049); jumped 207.40–207.85 (att 6) |

Not a trap: the **door** did not move or change in any attempt. After the rocket the owner walked and jumped all over
x 926–1414 for ≈ 3.5 s and nothing else happened.

| Attempt | Nib at spawn | Death time | Cause |
|---|---|---|---|
| 1 | 166.87 | between 172.18 and 172.36 (no frames in between) | Row 1 survived at x 583–597. Walked **left** to 491–506 while row 2 closed; stood between bombs 464 and 560: floor blast (R22-3-4) |
| 2 | ≈ 173.6 (no frames 173.52–173.83) | 176.34 | Waited at 617–631, then walked left into bomb 511 of row 1, still falling: contact (R22-3-3) |
| 3 | 178.11 | 178.55 | Walked left out of the screen (R22-3-2). No row had started |
| 4 | 180.12 | 184.69 | Row 1 survived at 629–643. Went right for the gap row 2 shows, stood at 846–860 between the slid bombs 803 and 897, turned left into bomb 803: contact (R22-3-3, caused by R22-3-5) |
| 5 | ≈ 186.0 | 195.57 | Rows 1–4 survived at 623–637, 674–689, 857–871, 1034–1049. Stood still in front of the rocket (R22-3-8) |
| 6 | ≈ 197.56 | **cleared 212.73** | 15.2 s from spawn to door |

Restart: after a death the bits fall for a while, then gather at the spawn; Nib stands there again 1.3–2.0 s after the
death. The "Skip >>" button is on screen from the restart after the 4th death (≈ 186.0); it was not used.

**Solution (owner, attempt 6)**
1. Walk right from the spawn (row 1 starts at left edge ≈ 245) and stop at x 611–626. Row 1 lands 200.20.
2. Row 2: do **not** run to the gap it shows. Wait for the slide, stop at x 717–731 (between 560 and 800). Lands 202.24.
   Attempt 5 did the same at 674–689, which is farther from the bombs.
3. Row 3: move right to x 894–909 (between 751 and 991). Lands 204.24.
4. Row 4 is already falling: move right to x 1066–1080 (between 944 and 1184). Lands 206.12.
5. The owner stepped back left, so the rocket caught up slowly, and jumped at 207.40 (Nib x ≈ 830, rocket ≈ 50 px away).
   The rocket passed under him; he landed at ≈ 207.85.
6. Walk right to the door. The owner tried many jumps on the way, jumped over the door and landed on its right part
   (x 1394–1409) at ≈ 212.5; he was taken in at 212.73.

Time budget: rows land ≈ 2.0 s apart and the next safe place is 60–180 px away (0.25–0.75 s of walking).

**Wrong routes seen:** going left from the gap of row 1 (att 1, 2); leaving on the left (att 3); trusting the gap that
row 2 shows (att 4); standing still after row 4 (att 5).

**UNKNOWN (S3)**
- Exact x line that starts row 1: the row is first visible at Nib's left edge 243–251, but it may be created a little
  earlier above the screen. A slow walk with stops around x 225–250 would settle it.
- Whether the rest of the sequence runs on one timer or each row is started by the one before. Both fit. It does run
  without Nib: row 2 came, slid and fell after the deaths of att 2.
- Exact kill box of a blast and how long it kills. Between 54 px (killed) and 69 px (survived) from a bomb's centre
  nothing was tested, nor was touching a shrinking blast.
- Whether a bomb's cap or top can be touched or stood on safely.
- Whether the rocket can be outrun, stood on, or jumped while walking toward it (only seen: jumped while walking left).
- Whether the door can be entered during the sequence: nobody reached it before the rocket had gone.
- Why Nib died at the left edge (leaving the room or something not drawn), and whether the right edge also kills.
- The exact door rule. He overlapped the door's top in the air at ≈ 212.1 without entering, and was taken in ≈ 0.2 s
  after landing.
- Whether Nib respawns by himself or by the owner's tap.

### Design notes
- **Movement:** normal Part 1 physics. Full jumps on flat ground are visible here (head y 394 → 337 = 57 px, about
  0.45 s: 207.40–207.85).
- **New compared with the L16–L21 notes** (searched by keyword, not read in full): rows of falling bombs with a safe
  gap, floor blasts, a gap that moves in mid-air, and a falling object that turns into a sideways rocket. The open left
  edge that kills was already seen in L20 S2 / S3.
- **The joke to keep:** rows 2 and 3 look identical at the top. Row 2 cheats and row 3 does not, then row 4 comes early,
  and the last bomb beside the door does not explode.
- **A faithful copy needs:** one start zone at x ≈ 245; a fixed schedule independent of Nib (rows at ≈ 0, 2.5, 4.5 and
  6.3 s after the start); a per-bomb sideways step for row 2; a blast that kills ≈ ± 60 px around each bomb; contact
  kill in the air; a rocket phase (0.5 s wait, 430 px/s, height that one jump clears); kill bounds on the left.
- **Our engine (file headers only read, nothing tested):** `FallingBlock` is the nearest part, but it is triggered per
  object, accelerates and has no blast. `SlidingHazard` with `linear` is the nearest for the rocket, but it is a spike
  row. A bomb-row trap with blast, slide step and rocket is probably new work.

Cross-check (lead, on the frames): row 2's slide 170.81–171.65, row 4 entering over row 3's blast 192.85, the bomb on its
side 194.85–195.29 and the jump over the rocket 207.38–207.85 all confirmed. The other rows rest on the stage analysis.

---

## S4 (bomb rows with one gap; floor button reverses and slows the controls; second button gives a fast run) — cleared by the owner (recordings `b05_l22_c02`, `b05_l22_c03`)

Owner's play, recorded passively. First S4 frame: c02 **216.02 s** (devil transition opens; Nib formed 216.12), earlier
than the 222 s planned. Nib enters the door at c03 **34.2 s**; the ad starts at 35.85 s. **7 attempts, 6 deaths, clear.**
Full-rate slices (≈ 33 ms): `/private/tmp/claude-501/s/940764249942/scratchpad/l22/s4/a` (c02 213–241 s) and `.../b`
(c03 0–38 s). Units: screen px (± 3), chunk ms. Nib = box left–right, feet y. Clock: c03 0 = c02 241 463 (from the two
`t0`), so **1.57 s are unrecorded** between c02 239 965 and c03 70 (inside attempt 5; same life, the rows continue).
Held buttons are read from the orange fill of the on-screen buttons.

### Layout at rest (c02 216.2 s)

```
 (9 + 11 + 11 + 10 + 12 bombs wait above the top edge)
                       open room, no ceiling, no walls
  door                                                     button 1        Nib
 [200-249]                                                [1074-1103]   1369-1383
 ############################ floor, top y 529 ##################################  | gap | side band
 200                                                                         1403   1440
```

- Floor: flat, x ≈ 200–1403, top y 529. Right of it an open strip x 1403–1440, then the side band.
- Door: x 200–249, y 480–529, left end. Spawn: x 1369–1383, feet 529, right end.
- Button 1: x 1074–1103, top y 511 (18 px high); pressed = top y 523 (6 px high).
- Colours: air (198, 189, 121), terrain / bombs / buttons / block (36, 113, 126), door inside (200, 200, 200), Nib black.
- Bomb: teal jar, ≈ 37 wide × 49 tall; columns 96 px apart.

### Nib's speed: the answer

The speed and the direction of the controls are a **state set by the two floor buttons**, not a place, a timer or a
direction effect:

| State | From → to | Hold Left | Hold Right | Evidence (regression over the held time) |
|---|---|---|---|---|
| Normal | spawn → button 1 | **left, 243–252 px/s** | right, ≈ 258 (short) | c02 217.19–217.46, 225.63–226.43, 233.22–234.19; same in both c03 lives |
| **Reversed + slow** | button 1 → button 2 | **RIGHT, 88–95 px/s** | **LEFT, 88–97 px/s** | Left: c02 226.86–228.74 (1098 → 1267), c03 9.53–11.20 (679 → 830), 26.61–28.11 (741 → 873). Right: c02 234.69–236.89 (1130 → 933), 237.59–239.13, c03 4.23–5.64, 20.97–23.56 |
| **Fast, normal direction** | button 2 → death / clear | **left, 351–361 px/s** | **right, ≈ 350 px/s** | Left: c03 14.94–16.78 (988 → 343), 32.09–32.35, 32.60–33.90. Right: 31.15–31.32 (881 → 941) |

- Switch moments (frame where the button drops): button 1 c02 219 298, 226 764, 234 285, c03 3 563, 20 638 (5 / 5 lives
  that reached it); button 2 c03 13 603, 30 547 (2 / 2). With Left held throughout, Nib turns round within ≈ 1–2 frames:
  c02 219 331 box 1109–1129 moving left, 219 498 box 1126–1140 moving right; c03 30 547 box 994–1020 moving right,
  30 680 box 957–971 moving left.
- **Not place:** in x ≈ 881–1000 Nib does 90 px/s before button 2 and 350–360 after it (c03 20.97–23.56 against
  32.09–32.35). **Not direction:** each state has the same speed both ways. **Not time:** the switch is on the press
  frame, at different times after spawn. It lasts through the whole state, also after button 1 has sunk away (c03 10.1).
- **Not a tracking artefact:** a second, independent tracker gives the same values (straight-line fit, usually ≤ 5 px off);
  bomb columns stand still in the same frames, and the contact sheets show it.
- In the air the same values hold: 85–95 px/s reversed (c02 239.16–239.50, c03 11.23–11.63); only the horizontal
  motion changes, jumps look normal (head rise ≈ 57–63 px).
- A death resets to Normal.
- Ratios: 90 / 245 ≈ 0.37, 356 / 245 ≈ 1.45.

### Traps

| R-ID | Trap | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| R22-4-1 | **Bomb rows 1–4** (kill) | Row 1: Nib's first walk left from spawn, first seen ≈ 0.10–0.13 s after he starts moving, box 1334–1363. Standing 1 s (att 1) or walking right (att 2, 4) does not start it. Rows 2–4: a **clock** from row 1; they come even after Nib is dead | Rows drop from above the top, ease in, then constant **144 px/s**, ≈ 4.0 s from first sight to the floor. Time between rows (at y 300): **2.33 s, 2.66 s, 2.66 s** (same in every life). Bomb centres: **row 1** 417–801 and 1041–1328; **row 2** 272–561 and 801–1377; **row 3** 272–752 and 992–1377; **row 4** 226–801 and 1137–1328 (96 px steps). Middle gap (clear air between bombs): **≈ 820–1023, 580–783, 771–974, 820–1120** | c02 217.29–, 225.73–, 233.35–; c03 2.63–, 19.70– |
| R22-4-2 | **Explosion** (kills) | a bomb reaches the floor, or touches Nib in the air | Square flash, ≈ ± 58 px round the bomb, up to y ≈ 400–420; the screen shakes (floor drawn up to ± 15 px off); bits gone after ≈ 0.6 s. Nib lived with his edge ≈ 58 px or more from the nearest bomb centre (c02 239.73) and died at ≈ 48 px (c03 0.99): the kill reach is **between 48 and 58 px**. Does not harm floor or buttons | c02 221.10, 237.36; c03 0.99, 26.17 |
| R22-4-3 | **Button 1: controls reversed and slow** | Nib over it: pressed at left edge 1114 walking (3 lives), 1106 just after take-off, 1086 near the end of a full jump. **Jumping does not avoid it** (att 3: feet ≈ 489, 22 px above the button) | Top 511 → 523, stays down. Left ↔ Right swap, speed 245 → **≈ 90 px/s**. Harmless itself; makes the bombs kill | table above |
| R22-4-4 | **Button 1 goes, button 2 appears** | clock: ≈ 0.03 s and ≈ 0.33 s after row 3 passes y 300 (both lives), Nib at different x (727 / 788) | Button 1 sinks (gone c03 10 095 and 27 170); button 2 rises from the floor at **x 1026–1054** in ≈ 70 ms (c03 10 396–10 463; 27 472–27 540). It stands **in row 4's gap**, behind Nib, so he must turn back | c03 10.06–10.46, 27.14–27.54 |
| R22-4-5 | **Button 2: fast, normal controls** | Nib's right edge ≈ 1020 (2 / 2) | Top 511 → 523. Left is left again, **≈ 356 px/s**. With the key still held he shoots left out of the gap: att 6 slid 1020 → 949 and walked back; att 7 ran to 863 and had to run back right to 969 with row 4 ≈ 0.4 s from the floor | c03 13.60–14.27, 30.55–31.45 |
| R22-4-6 | **Diagonal bomb wave, no gap** (kills) | clock: its first bomb passes y 300 **2.00 s** after row 4 (2 / 2); already falling before button 2 was pressed | 12 bombs, x 272 … 1328, 96 px apart, same 144 px/s. Rightmost first, each next one **167 ms** later: the explosions sweep left at **≈ 576 px/s**, faster than Nib. Lands at x 1328 at c03 16.3 / 33.4 and at x 272 ≈ 1.84 s later. The only way out is the door | c03 12.7–18.3, 29.7–35.6 |
| R22-4-7 | **Block before the door** (only blocks) | Nib running to the door, left edge ≈ 454 (att 6) / ≈ 430 (att 7); also ≈ 1.70 / 1.76 s after the first diagonal bomb passes y 300. Position or clock: not separable | Solid square **x 294–343, y 480–529** rises from the floor in ≈ 0.15–0.2 s. Nib stops at left edge ≈ 349; a normal jump clears it. Stays | c03 16.44, 33.57 |
| R22-4-8 | **Open right edge** (kills) | leaving the play area at x ≈ 1440 | No wall and no floor right of 1403. Nib dies when his whole body is past x 1440, at any height (att 2 feet ≈ 550; att 4 in mid-jump, feet ≈ 490–500) | c02 224.09–224.13, 231.51–231.54 |

Decoy effect: row 1 has no bomb over x ≈ 1346–1403 (spawn) or between the door and x ≈ 400; nobody tried to wait there.

### Attempts

| Attempt | Nib formed | Death time | Cause |
|---|---|---|---|
| 1 | c02 216.12 | c02 **221.10** | Pressed button 1 with Left held, was carried right, then stood still at 1131–1146, under row 1's bomb x 1137: it touched his head (R22-4-1 / -3) |
| 2 | c02 223.39 | c02 **224.11** | Walked right off the floor, left the area at x 1440 (R22-4-8) |
| 3 | c02 225.46 | c02 **229.56** | Jumped over button 1, still pressed it; kept Left held and drifted right to 1277; bomb x 1232 of row 1 (R22-4-1 / -3) |
| 4 | c02 231.04 | c02 **231.53** | Jumped right off the edge (R22-4-8) |
| 5 | c02 233.22 | c03 **0.99** | Passed rows 1 and 2 walking left with Right held; then held Left, moved right, and jumped when row 3 landed: 48 px from bomb x 752 (R22-4-2) |
| 6 | c03 2.53 | c03 **17.56** | Passed all 4 rows and button 2; stopped 0.65 s at the block (R22-4-7), then jumped into the diagonal wave's bomb x 368 (R22-4-6) |
| 7 | c03 19.60 | **cleared c03 34.2** | – |

Each death: black dots, shake; Nib forms again at spawn ≈ 1–2.3 s later and the whole room resets (button 1 back, bombs up,
block gone). A "Skip >>" button shows from attempt 5; not used. Whether the owner tapped Restart: UNKNOWN.
First frame to clear: ≈ 59.7 s. Clearing attempt: 14.6 s.

### Solution (attempt 7, c03 times)

1. 19.60: hold Left from spawn. Row 1 starts (19.70). Button 1 is pressed at 20.64; Nib starts to go back right.
2. 20.97–23.56: hold **Right** to walk left at 90 px/s, 1130 → 896. Stand at 889–903 in gap 1; row 1 lands 23.72.
3. 24.13–25.97: hold Right, 899 → 728, with a jump at 25.70 (not needed as far as seen). Stand at 720–734 in gap 2;
   row 2 lands 26.12.
4. 26.6–28.1: hold **Left** to walk right, 741 → 873. Button 2 rises at 27.47. Stand at 871–886 in gap 3; row 3 lands 28.76.
5. 29.1–30.55: hold Left, 884 → 1007, onto button 2 (30.55): fast, normal controls.
6. Stay inside gap 4 until row 4 lands at 31.37 (Nib at 954–969).
7. 32.09: hold **Left** and run, 976 → 354 at ≈ 356 px/s. The block rises at 33.57; jump at 33.80 from left edge 354, over it.
8. In the door at 34.2. The wave is then exploding at x ≈ 850, ≈ 1 s from the door.

Wrong routes seen: standing beside button 1; jumping over button 1; right of spawn; jumping at a landing row;
standing at the block.

### UNKNOWN

- Row 1's trigger: a line at x ≈ 1340–1363 or any walk left (same start and speed each time). Settle: tap Left once, stop at once.
- Block: position or clock (see R22-4-7). Settle: wait in gap 4 and start the run later or earlier.
- Whether staying left of x 400 or right of 1346 survives row 1, and whether the far left survives rows 2–3 (bomb at 272).
- Whether button 2 can be missed (jump over it) and what happens then; whether button 1 works a second time.
- Exact kill reach (48–58 px) and whether it has a height limit; contact reach of a falling bomb.
- What the 1.57 s between chunks contains (attempt 5: Right released, row 2's blast over, Left pressed).
- Whether the block kills when it rises under Nib.

### Design notes

- **Seen before:** Level 14 S3 also changes walk speed at floor buttons (`docs/research/batch03_l14_measured.md`: 86 → 89 → 500
  play px/s); the new part is **reversal and slowdown at once**, undone and replaced by a fast run at button 2.
- **New here:** full-width bomb rows with one shifting gap on a fixed clock; a gapless diagonal wave as a chase; a button
  that sinks and another that rises in the next safe gap; an open side that kills at the screen edge.
- **A faithful copy needs:** (1) one clock started by the first walk left: rows at +2.33 / +2.66 / +2.66 s, diagonal +2.00 s,
  button swap just after row 3 passes y 300, running on after death until restart; (2) 144 px/s fall, 96 px columns,
  exact gaps; (3) a button zone taller than a normal jump; (4) control state = direction × speed (+1 × 245, −1 × 90,
  +1 × 356), applied at once on the ground and in the air, reset on death; (5) blast half-width 48–58 px; (6) the block
  jumpable at 356 px/s.
- The slow state allows ≈ 210 px per 2.33 s and ≈ 240 px per 2.66 s; moves used were ≈ 170, 150 and 120 px, so the timing has slack.

Cross-check (lead, on the frames, with the on-screen buttons): button 1 pressed at c03 3.563, then Left carries Nib right and Right
carries him left; button 2 at 13.604, then Left runs left; row 4, the diagonal wave, the block and the door (30.0–34.3) all confirmed.

---

## S5 (five stacked corridors; a bomb homes on Nib in each, the ceiling's remnant is the only shelter) — cleared by the owner (recording `b05_l22_c03`, 64.4–157.2 s)

Owner's play, recorded passively. All numbers come from every captured frame (≈ 33 ms apart) of c03 61.5–159.5 s; times are c03
ms or s. Positions ± 3 px, times ± 33 ms. Speeds are straight-line fits. 6 attempts, 5 deaths, clear at **157.17 s**.

**Boundaries.** The TikTok ad closes at ≈ 61.9 s onto the end of S4 (4 squares filled); devil transition 62.4–64.5 s; first
S5 frame with Nib **64.48 s**. The level's last door is entered at 157.17 s (Nib's last black frame 157.161), the door sinks
into the floor 157.73–157.83 s, the empty room stays until ≈ 158.9 s, then an ad fills the rest of the chunk. So S5 was
cleared **before** the ad. The map / "level complete" screen is not in c03.

### Layout at rest

Room x **343–1257** (walls outside it). Sand air (198, 189, 121), teal terrain (36, 113, 126). Six 48-px slabs, each wall to wall,
separate five 48-px corridors (Nib is 40 tall: no room to jump over anything):

```
y   0–49    air above slab A (HUD squares are drawn here)
y  49–94    slab A   = ceiling of C1
y  94–146   C1       Nib spawns: x 791–811, feet 143
y 146–191   slab B   hole at the LEFT  x 343–391  (opens later)
y 191–240   C2
y 240–289   slab C   hole at the RIGHT x 1209–1257 (opens later)
y 289–337   C3
y 337–383   slab D   hole at the LEFT  x 343–391  (opens later)
y 383–431   C4
y 431–480   slab E   hole at the RIGHT x 1209–1257 (opens later)
y 480–528   C5       grey door at the left, x 397–434, y 485–528
y 528–574   slab F   floor of C5; never opens. Empty sand below it (not reachable in any attempt)
```
Nothing is open at the start: no hole, no bomb, all slabs complete. Route: C1 left → C2 right → C3 left → C4 right → C5 left.
Nib: ≈ 242 px/s walk, same physics as Part 1 (lead's measurement).

### How it works (one rule, five times)

In every corridor a trigger starts a **fixed clock** (t = 0 is when the ceiling slab starts to retract). The clock does not wait
for Nib or the bomb: every event below repeated within ≈ ± 50 ms in all attempts, also after a death.

| | C1 (slab A) | C2 (B) | C3 (C) | C4 (D) | C5 (E) |
|---|---|---|---|---|---|
| Trigger | Nib's **first move**, either direction (first frames after the press; waiting 0.9 s at spawn did nothing) | Nib centre x ≈ **670**, going right | centre x ≈ **934**, going left | centre x ≈ **669**, going right | centre x ≈ **1172**, going left |
| t = 0 seen at (s) | 65.43, 70.49, 74.30, 95.10, 98.90, 128.30 | 82.28, 104.60, 133.90 | 90.09, 110.88, 139.61 | 116.82, 145.48 | 123.06, 151.42 |
| Ceiling retracts from both ends | 370 px/s a side, 1.04 s | 370 px/s, 1.04 s | 370 px/s, 1.04 s | 230 px/s, 2.0 s | 230 px/s, 2.0 s |
| What is left | plank **729–871** (142 wide) | plank 777–920 | plank 680–823 | **nothing** (closes at x ≈ 848) | **nothing** (closes at x ≈ 752) |
| Second move of the shelter | none | +2.0 → +2.25 s: shrinks at both ends to **811–883** (72 wide) | +2.0 → +2.62 s: **slides left 94 px** at 148 px/s to **586–729** | +2.2 → +2.7 s: a **new** plank grows from x ≈ 656 to **586–729** | see R22-5-6 |
| Bomb enters (bottom at y 0) | +1.34 s | +1.15 s | +1.01 s | +0.90 s | +0.71 s |
| Bomb fall speed (constant) | **107 px/s** | **126** | **144** | **162** | **≈ 206** |
| Floor hole opens | **+3.0 s**, left | **+4.0 s**, right | **+4.0 s**, left | **+5.0 s**, right | no hole; the door moves instead (+2.5 s) |

### Traps

| R-ID | Trap | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| R22-5-1 | **Ceiling slab retracts to a plank** (the shelter) | per corridor, table above | Both ends run inward at equal speed, leaving one plank in place of the slab. The plank is solid to the bomb and survives the blast. It only vanishes when the hole opens (shrinks to nothing in ≈ 0.23–0.45 s, starting in the same frame or up to 0.17 s after it). Does not kill | A 65.4–66.5, B 82.3–83.3, C 90.1–91.1 |
| R22-5-2 | **Homing bomb** (the killer) | +1.34 / 1.15 / 1.01 / 0.90 / 0.71 s after the corridor's trigger | Teal round bomb with a flat cap, ≈ 34 × 48 px, comes in from above the screen, one per corridor. Falls at constant speed (no acceleration; faster each corridor) and **copies Nib's x all the way down**: centre within ≈ 6 px of his, also when he walks at full speed or turns. In C4 it entered ≈ 30 px behind Nib, caught up in ≈ 0.4 s, then led him by ≤ 18 px. Walking away never shook it off. It goes off on touching a plank or Nib | 72.0–72.9, 91.1–93.1, 117.7–119.9, 152.2–154.3 |
| R22-5-3 | **Blast** | bomb contact | On contact the bomb stops counting (it sinks ≤ 12 px into the plank for ≈ 0.07–0.1 s), vanishes for 1–2 frames, then a teal block cluster ≈ 100–130 px wide × 100–130 px high flashes and shrinks away in ≈ 0.4 s. The whole room shakes ± 10–14 px for ≈ 0.4–0.6 s, whether Nib dies or not. Nib dies 0–1 frames after the bomb vanishes, not at the first touch (in att 3, 4, 5 he is still whole in the frame where the bomb is already gone). In all 16 blasts the outcome fits "the drawn blast reaches Nib = death": on a plank's **top** the blast stays above him and he lives; level with the plank's side or on Nib himself he dies. Exact kill shape UNKNOWN | safe: 76.21, 84.70, 101.04, 106.99, 113.67, 119.89, 130.23, 136.31, 142.49, 148.54, 154.32; deadly: 67.35, 72.94, 93.09, 97.53, 126.24 |
| R22-5-4 | **Shelter shrinks** (C2) | +2.0 s | Plank 142 → 72 px in 0.25 s, ≈ 0.3 s before the bomb arrives (+2.31 s at plank height). Standing near the plank's old end is no longer covered | 84.28–84.53, 106.59–106.82, 135.91–136.14 |
| R22-5-5 | **Shelter slides away** (C3) | +2.0 s | Plank slides left 94 px at 148 px/s, done at +2.62 s; the bomb reaches plank height at +2.67 s. Nib must follow it. It slides toward this corridor's exit side. Killed the owner once (att 3) | 92.07–92.72, 112.87–113.50, 141.59–142.23 |
| R22-5-6 | **Shelter vanishes, reappears elsewhere** (C4), with a **decoy** (C5) | +2.0 s | C4: the retracting slab closes to nothing at +2.0 s (x ≈ 848); a new plank grows from x ≈ 656 at +2.2 s, full 586–729 at +2.7 s, i.e. ≈ 190 px left of where the old one closed. Bomb at plank height +2.98 s. C5: slab closes at +2.0 s (x ≈ 752); a **decoy** grows at x ≈ 560 at +2.13 s to at most 537–583 (+2.35 s) and is gone at +2.5 s; the **real** plank grows from x ≈ 945 from +2.73 s, full **849–1040** (192 wide) at +3.0 s. Bomb at plank height +2.80 s, at head height +3.08 s: the real plank is only ≈ 55–80 px wide when the bomb reaches it. Killed the owner once (att 5) | 118.8–119.5, 147.5–148.2; 125.05–126.05, 153.42–154.4 |
| R22-5-7 | **Floor hole** (the way down) | fixed clock: +3 / 4 / 4 / 5 s | A 48-px hole opens at the far end in ≈ 0.2 s, starting 48 px from the wall and widening toward it. Left (343–391) in C1 and C3, right (1209–1257) in C2 and C4. Opens whether or not Nib is alive (after deaths at 68.46, 73.53, 94.09, 98.13). Nib drops 97 px to the next corridor, unharmed. Not a trap: it is the exit | 77.31–77.5, 86.27–86.47, 114.9–115.1, 121.82–121.99 |
| R22-5-8 | **The door and the left wall run away** (C5) | +2.5 s, the frame after the decoy ends | Left wall recesses 343 → 249 at ≈ 155–165 px/s (0.6 s), opening an alcove x 249–343, y ≈ 383–528. The door slides with it: **397–434 → 302–337**. Then both stay. Harmless; the walk is 95 px longer. Happened in both attempts that reached C5 | 125.55–126.17, 153.90–154.5 |
| R22-5-9 | Last plank vanishes | +5.5 s in C5 | The real plank shrinks to nothing 156.88–157.13. No effect on Nib seen (he was at the door) | 156.88–157.13 |

Only drawn: the five HUD squares refill one by one after every restart (the stage number does not change). The "Skip >>" button
appears after the 4th death (98.6 s); never used.

### Attempts

| Attempt | Nib appears | Death / end | Cause |
|---|---|---|---|
| 1 | 64.48 | **67.35** (C1) | Walked right to x ≈ 1047, turned back, **jumped** beside the plank's right end (plank ends 871, Nib 871–897, head y 49). Bomb went off there, level with him (R22-5-2 / 3) |
| 2 | 70.2 | **72.94** (C1) | Ran right, to the wall; bomb followed him to the wall and back and hit him at x ≈ 1136 in the open |
| 3 | 74.2 | **93.10** (C3) | C1 and C2 passed. In C3 he stood at x ≈ 796 until 92.8 while the plank slid away left, turned back too late: bomb hit the plank's right **side** (bomb bottom ≈ y 285) with Nib at 723–743, plank ending at 729 |
| 4 | 95.05 | **97.55** (C1) | Ran left to x ≈ 430, came back; bomb hit him at x ≈ 599, ≈ 120 px short of the plank |
| 5 | 98.85 | **126.25** (C5) | C1–C4 passed. Under the real plank's first pixels he turned **left** at 125.9 and walked out past its left end (849); bomb fell beside it and hit him at x ≈ 800 |
| 6 | 127.9 | **cleared 157.17** | — |

5 deaths in 6 attempts: 3 in C1, 1 in C3, 1 in C5; none in C2 or C4. After a death the burst stays on screen until a button is
tapped: in all 5 cases the stage reset in the frame after a held button was **released** (69.89, 73.97, 94.76, 98.57, 127.62), i.e. 1.0–2.5 s
after the death, and Nib reforms ≈ 0.2–0.3 s later. Every restart goes back to **C1** (no checkpoint).
First appearance to clear: 92.7 s; clearing attempt 29.3 s.

### Solution (owner, attempt 6)

1. **C1.** Any move starts the clock (128.30). Went right to x ≈ 898, back left to x ≈ 704, then under the plank at x ≈ 807 (130.23, blast, safe).
   Walk left, drop through the left hole (open from 131.33; Nib at 132.2).
2. **C2.** Walk right; clock at 133.90. Went to x ≈ 944, came back and **stood at x ≈ 836** from 135.7, the middle of the shrunk plank 811–883;
   blast 136.31. Walk right, fall at the right hole at 138.1.
3. **C3.** Walk left; clock at 139.61. Waited at x ≈ 741 until 141.7, stepped right to x ≈ 824 (luring the bomb right), then ran left after the sliding plank;
   blast 142.49 with Nib at 726–740, just under the plank's right end (a narrow escape). Keep left, drop at 144.0.
4. **C4.** Walk right; clock at 145.48. Right to x ≈ 1024, turned at 147.1, back left under the new plank (586–729): blast 148.54 at x ≈ 690.
   Then right to the hole, fall at 151.1.
5. **C5.** Walk left; clock at 151.42. Left to x ≈ 776, turned right at 153.2 (ignoring the decoy at 560), stood at **x ≈ 907–947**, where the
   real plank grows (945); blast 154.32. Then left for 2 s to the moved door; jumped at 156.82 and came down into it at 157.17.
   Whether the jump was needed: no obstacle was seen there.

General recipe: be under the middle of the corridor's **final** plank when the bomb gets to plank height (+1.8 / 2.3 / 2.7 / 3.0 / 2.8 s), then
walk to the exit. Final plank centres: C1 800, C2 847, C3 658, C4 658, C5 945.

**Wrong routes seen:** running from the bomb (att 2, 4); jumping beside the plank (att 1); waiting under the plank's old place in C3 (att 3);
going left in C5 once the real plank appears (att 5).

### UNKNOWN

- Kill shape: the drawn blast, a radius, or direct contact. Closest pair: att 3 died at 93.10 (Nib 723–743, plank end 729, bomb bottom ≈ 285);
  att 6 lived at 142.5 (Nib 720–734, same plank end, bomb bottom ≈ 257). Settled by standing at varied distances from a bomb in the open.
- What the bomb does if it reaches the **floor** without Nib below it: never happened (it always follows him).
- Whether the slab's moving ends or a growing plank can push or crush Nib: no contact seen.
- Whether the C2–C5 triggers are crossing lines or zones, and whether crossing backwards counts: each was crossed once, in the route's direction.
  Positions agree within ≈ 10 px (2–3 samples each); the owner's varied waits before them exclude a timer.
- C1's trigger: first movement or first button press (same within 1–2 frames); a Jump press alone was not tried.
- Whether C5's decoy stops the bomb (the bomb was never above it).
- Whether the alcove opens at all if Nib is already at the door at +2.5 s; whether the door can be entered while it slides.
- Whether a run straight to the hole / door can beat the bomb: not tried. The timings speak against it in C1–C4 (hole opens ≈ 0.7–1.7 s after
  the bomb is at head height).
- The screen after the level (after the ad).

### Design notes

- **New, compared with L16–L21 notes:** a homing bomb that the *terrain* can stop; a ceiling that becomes a shelter; shelters that shrink, slide,
  or reappear elsewhere; a short-lived decoy shelter; a room that empties from the top down. Nearest earlier mechanic: L17 S1's ball that
  follows Nib (R17-1-1), but that one drops only when he stands still and has no shelter. The running door is the usual kind (L16, L18, L21 S4).
- **The lesson is the opposite of the instinct:** running never helps; the player must go *toward* the place under the falling bomb's shelter. Each corridor changes one thing
  (stable → shrinks → slides → reappears → decoy first), with bomb speed up ≈ 18–19 px/s per corridor and ≈ 44 in the last.
- **A faithful copy needs:** (1) a bomb with constant fall speed, near-exact x tracking (≤ 6 px; slight catch-up limit seen in C4), contact detonation, blast ≈ 100–130 px
  and a plank that absorbs it; (2) slabs that retract symmetrically, then run a timed script (shrink / slide / vanish / grow); (3) one clock per corridor started by position (C1: by first move), all events
  on fixed offsets; (4) 48-px holes on the same clock; (5) wall + door moving 95 px together; (6) full reset to C1 on death.
- **Our engine (headers read only, nothing tried):** `MovingBlock` steps have "size", "wait", "hide", "show" and "speed", which look sufficient for the planks; `BallBody` FOLLOW already tracks Nib's x
  but drops on a still Nib and crushes, so a constantly falling, detonating bomb looks like new work; `MovingExit` with `hop_linear` fits the door slide; `FirstInput` may fit C1's trigger. All to be verified.
- **Fairness:** the margins are tight in C5 (≈ 0.3 s between the real plank's first pixel and the bomb at head height) and a death there costs ≈ 25 s of replay. Worth a deliberate decision in our version.

Cross-check (lead, on the frames, with the on-screen buttons): attempt 3's death beside the sliding plank (90.08–93.42), attempt 5
in C5 with the decoy, the wall's recess and the death past the plank's left end (122.69–126.44), and the clear before the ad
(154.62–158.82) all confirmed.
