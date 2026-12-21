# Reference L23 — measured notes (Batch 05, owner's play, passive recording)

Status: **5 / 5 stages measured** (recording `b05_l23_c01–c02`, 2026-12-20 19:02–19:10; the owner played and cleared all
five, Claude recorded passively). The lead checked key events of every stage on the frames ("Cross-check" below).
Captures: `~/qaplay-runs/batch05/b05_l23_cNN` on the home Mac only (not in git). **These notes are meant to be enough without
the video.** Scripts named in the stage sections sat in a session scratch folder and may be gone.

## Level summary: "Bullets" (the map's sign; reference Part 2, door 7)

One idea, five rules: a cannon fires flat bullets, and what sets it off changes in every stage.

| Stage | Idea | What fires | Attempts | Trap deaths | R-IDs |
|---|---|---|---|---|---|
| S1 | Steady fire, then a burst of three that only the platform beats; a button opens the wall and sends three bullets from behind | position, then a button | 8 | 7 (2 at open edges) | R23-1-1…7 |
| S2 | Nib fires the cannon himself; four bullets dig the tunnel to the door, a fifth comes when he walks in | a button, then the tunnel's mouth | 7 | 6 (1 at the open edge) | R23-2-1…7 |
| S3 | Five corridors, one-shot volleys set off by Nib's progress; the gap, then the door, change sides | position, and time after an event | 4 | 3 (1 at the open edge) | R23-3-1…10 |
| S4 | A gate opens by itself and a cannon comes up behind Nib; the button is a decoy; the missile is fast in the tunnel, then homes through terrain | position, then time (or the button) | 6 | 5 | R23-4-1…9 |
| S5 | A room of springs; three buttons raise the door's cage; one slow homing missile that never stops | a button | 1 | 0 | R23-5-1…11 |

Total: 26 attempts, 21 trap deaths, 5 clears, 44 R-IDs. The game's own death counter agrees: 762 on the map before, 783 after (21).

Common to the stages (each measured separately): bullet ≈ 46–49 × 34–37 px, terrain colour, rounded nose, flies level at constant
speed, only Nib or a closed block stops it. Speeds: S1 240 (burst and steady) and 234 px/s, S2 288, S3 432. Blast ≈ 100–130 px wide, gone
after ≈ 0.45–1 s, with screen shake. Cannons are scenery: Nib walks through them (S1, S2, S3). No walls at the sides: walking
off an open edge kills (S1 both edges, S2 and S3 the right one). **UNKNOWN in all stages:** the exact kill shape, and whether the blast
alone kills.

**Movement: Part 1's** (run pose 29 px wide, walk median 242–243 px/s in both chunks, 57-px ballistic jump with sideways carry). So
L21's cell movement stays the exception (owner's option A, 2026-12-20); Level 023 uses P-S2.

## Method and units

Same frame of reference as L20–L22: screen px of the 1600 × 720 landscape capture, capture scale 0.35 (one capture px =
2.86 screen px: positions ± 3 px), ≈ 33 ms between samples. Movement: `tools/research/nib_motion.py` on both chunks.

| Chunk | Time (s) | Screen |
|---|---|---|
| c01 | 0–10 | map "LEVEL DEVIL-er", cursor on door 7, death counter 762; purple transition |
| c01 | 12.06–108.2 | **S1** |
| c01 | 111.6–210.9 | **S2**, then an ad (≈ 213–221) |
| c01, c02 | c01 222.1 – c02 53.2 | **S3**, then an ad (≈ 55–102) |
| c02 | ≈ 105–151 | **S4** |
| c02 | 152.8–178.3 | **S5**, then an ad |
| c02 | 209–240 | map, death counter 783, door 8 open |

## Cross-check by the lead (frames read)

- S1: 49.2–50.6 (Nib at x 770, the burst of three leaves the cannon), 102.9–103.8 (button, then a bullet from the left), 106.2–107.7 (wall
  halves slide apart, Nib passes): confirmed.
- S2: 143.6–144.5 (bullet explodes, block 1 sinks), 179.5–180.2 and 205.7–206.4 (block 4 rises and the fifth bullet leaves the cannon in
  both attempts): confirmed.
- S3: c02 0.2–0.8 (gap and cannons change sides), 5.2–5.9 (volley 4, a2's death), 29.0–30.3 (door gone, cannon up, door back at the
  left, shot), 41.4–42.7 (no reaction at x 841, then the swap): confirmed.
- S4: 111.6–113.5 (gate, cannon, missile with no button), 118.6–120.2 (button calls the cannon, gate stays shut, blast), 124.0–124.9
  (small hop, then the full spring), 126.4–127.2 (missile turns and comes up at the slab's end), 147.4–148.0 (the closest pass). Confirmed.
- S5: 158.2–158.7 (button, cage step, missile), 164.6–164.9 (button 3 comes up), 167.6–167.9 (pass over the missile), 170.7–171.5 (cage
  gone), 177.9–178.8 (door, missile hits the block): confirmed.

---

## S1 (two floors; a cannon fires along the upper one; a floor button opens the wall before the door and sends three bullets from behind) — cleared by the owner (recording `b05_l23_c01`)

Owner's play, recorded passively. Times are c01 s or ms. Window: purple transition until 11.8–11.96 s, spawn dots 11.96, Nib
standing from **12.06**, Nib gone into the door at **108.23**, purple transition from 109.77. **8 attempts, 7 deaths, clear.**
Spawn to clear 96.2 s; clearing attempt 89.89 → 108.23 = 18.3 s.
Sampling: every recorded frame (≈ 33 ms), boxes from pixel classes, ± 3 px. A few frames are missing from the recording
(longest: 52.11–52.41, 82.75–83.04, 21.67–21.92, 16.50–16.74).
Nib: walk 242 px/s, 57-px ballistic jump (nib_motion), 14 × 37–40 standing, up to 29 wide running.

**Layout at rest** (12.86 s, pixel rows read):

| Element | x | y | Notes |
|---|---|---|---|
| Play area | 160–1440 | | no wall on the left or right edge: both are open and deadly (R23-1-7) |
| Upper floor, left part | 160–1111 | top 337, bottom 386 | |
| **Gap** | 1111–1160 (49 wide) | | the only way down |
| Upper floor, right part | 1160–1440 | top 337, bottom 386 | leads nowhere, only to the open right edge |
| Dashed platform | 394–486 | 289–294 | four dashes: 394–423, 426–437, 443–454, 457–486. One-way: Nib jumps up through it, stands with feet at 289 |
| Cannon | 1303–1351 (body), foot 1320–1337 | 289–331, foot to 337 | stands on the right part. Scenery: Nib walked through it (a4, 59.6–59.9) |
| Lower floor | 160–1440 | top 480, bottom 529 | flat, no gap |
| **Wall** (two halves) | 1209–1257 | upper half 386–429, lower half 434–480 | a 5-px slit between the halves; solid when closed (Nib stopped at box 1191–1206, a7 80.42–80.9) |
| **Button** | 689–720 (cap 691–717) | 463–480 | on the lower floor; pressed cap top ≈ 474 |
| Door | 1351–1400 outer, 1357–1394 inside | 431–480 | on the lower floor, behind the wall |
| Spawn | box 217–231 | feet 334–337 | on the upper floor |

Colours: air (219, 195, 108), terrain / cannon / bullets / button all the same blue (17, 87, 144), side bands (175, 156, 86),
door inside (200, 200, 200), Nib black (read from a raw frame).

```
y 289         [- - -]                                              [CANNON]   platform 394-486, cannon 1303-1351
y 294-329                                        <==bullets 240 px/s==
y 337  ==N=======================T==================   ==================     N 224, T 766, gap 1111-1160
y 386                                                        |UP|             wall 1209-1257, opens up and down
y 437-474  ==three bullets 234 px/s==>                       |DN|   [DOOR]    door 1351-1400
y 480  =======================[BUTTON]================================        button 689-720
x      160 224                 689 720  766        1111 1160 1209 1257 1351 1440
```

### Rules

| R-ID | Trap | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| R23-1-1 | **Cannon, steady fire** (kills) | Nib's **first step right**: centre x passes ≈ 240 (≈ 16 px from the spawn centre 224). Not time: in a1 he stood still for 1.1 s and nothing came; not movement as such: a5 walked **left** and no bullet ever came | First bullet's nose is out of the cannon within one frame (≈ 0–35 ms). Then one bullet every **1.50 s** (measured 1.48–1.51, 19 intervals), i.e. 360 px apart. The clock does not depend on Nib: it kept running for 5 s while he stood on the platform (a4). Bullet 48 × 35, y 294–329 (8 px above the floor), rounded nose, constant **240 px/s** left, passes everything and leaves at x 160 (crossing ≈ 4.8 s) | all 7 attempts that went right: 13.16, 25.88, 32.13, 40.50, 65.34, 68.99, 89.96 |
| R23-1-2 | **Burst of three, then silence** (kills) | Nib's centre x passes **≈ 766** on the upper floor, on the ground or in the air (best fit over 5 attempts, delay spread 17 ms; ± 10 px) | The steady clock stops at once (the next regular bullet is cancelled, even one due only 0.16 s later, a7). **0.5 s** after the trigger the nose of the first burst bullet appears (0.61 s until the bullet is fully out), then two more at **+0.35 and +0.69 s**: ≈ 83 px apart, gaps of ≈ 35 px, narrower than safe landing room. Same size and speed. After the third the cannon is **silent until the next life** (11 s in a4, 15 s in a7 and in a8). Crossing x 766 again does nothing (a4 55.1, a7 77.4, a8 99.1) | first visible 29.02 (a2), 36.87 (a3), 49.74 (a4), 72.39 (a7), 94.13 (a8) |
| R23-1-3 | **Safe platform** (nothing moves) | — | Standing on it (feet 289) lets every bullet pass 5 px below (tops at 294). It never dropped or moved: seven attempts touched it, longest stay 5.3 s (a4). A burst also passes below (a4, a7, a8); all three times the owner left by jumping right over the last bullet(s) of the burst | 16.4–20.9, 41.5–46.8, 52.7–53.8, 75.3–76.0, 96.3–97.9 |
| R23-1-4 | **Button: three bullets from behind** (kill) | Nib touches the button (box overlap; he came from the right, pressed with his left edge at ≈ 726–731) | The cap goes down and stays down for the life; crossing it again does nothing (a7 83.5, a8 105.2). **0.67 s** after the press a bullet nose enters at the **left screen edge** (x 160), then two more at +0.41 and +0.82 s (96 px apart, gaps ≈ 48 px). 48 × 37, y 437–474, flying **right** at **234 px/s**; once only, no fourth. No cannon is drawn there | press ≈ 82.77 (a7, inside a recording hole, from extrapolation) → 83.51; press 103.01 (a8) → 103.75 |
| R23-1-5 | **Wall opens** (way to the door) | the same press, on a timer | **3.25 s** after the press both halves start to slide apart, the upper one up into the ceiling, the lower one down into the floor, each at **≈ 30 px/s**; flush with ceiling and floor **≈ 4.75 s** after the press. The lower half's remaining step stops Nib until it is ≈ 3–6 px high (he walked on at press + 4.6 s); it stays open (a7, until the death 0.9 s later; a8, until the end) | starts 86.02 (a7) / 106.28 (a8), flush 87.55 / 107.77 |
| R23-1-6 | **The bullets follow through the open wall and past the door** (kill) | — (continuation of R23-1-4) | When the wall is open the bullets fly through it, over the door, and leave at x 1440. They arrive at the wall (nose at 1209) ≈ 5.15 s after the press, so the opening and the first bullet are only ≈ 0.5 s apart (wall passable at + 4.6 s) | a7 87.8–89.6, a8 108.2–109.7 |
| R23-1-7 | **Open edges** (kill) | Nib leaves the play area at x 160 or x 1440 | No wall: he is cut off at the side band and bursts. No bullet was near | left a5 63.27; right a4 61.47 |

Contact: a bullet that hits Nib explodes into a cluster of terrain-coloured squares ≈ 110–130 px wide, gone after ≈ 0.6–1 s,
with screen shake; the other bullets fly on. Drawn boxes may overlap a little without a kill: a8, 92.90, 6 px in x and 12 px
in y at the bullet's tail and Nib's trailing leg. The exact kill shape is UNKNOWN.

**Jumping a bullet:** the bullet top is 43 px above the floor and the jump 57 px, so a bullet must be met near the top of the jump.
Clean examples: a3 34.70–35.17, a4 47.67–48.10, a8 92.50–92.96. Bullet and Nib walking toward each other close at ≈ 480 px/s.

### Attempts (death time = first frame in which Nib is gone)

| Attempt | Nib at spawn | First bullet | Death | Cause | Last box |
|---|---|---|---|---|---|
| a1 | 12.06 | 13.16 | **24.37** | Walked right into the next steady bullet, no jump (R23-1-1) | 746–766, on the floor |
| a2 | 25.81 | 25.88 | **30.59** | Burst: jumped the first burst bullet too late, hit it while rising (R23-1-2) | 880–909, y 280–314 |
| a3 | 32.06 | 32.13 | **38.63** | Burst: cleared the first, came down on the second burst bullet (R23-1-2) | 969–994, y 271–306 |
| a4 | 40.23 | 40.50 | **61.47** | Waited the burst out on the platform, jumped over the gap, walked through the cannon and off the right edge (R23-1-7) | right edge, x 1437 |
| a5 | 63.00 | none | **63.27** | Walked left off the left edge (R23-1-7) | left edge, x 163 |
| a6 | 65.28 | 65.34 | **67.55** | Jumped, came down on the first steady bullet (R23-1-1) | 746–771, y 294–326 |
| a7 | 68.89 | 68.99 | **88.45** | Pressed the button, passed the wall, jumped the lead bullet on the door side (88.02–88.38), drifted back left into the wall opening and met the second bullet (R23-1-6) | 1206–1226, on the floor |
| a8 | 89.89 | 89.96 | **cleared 108.23** | | door |

By cause: steady bullet 2 (a1, a6), burst 2 (a2, a3), bullets from behind 1 (a7), open edge 2 (a4 right, a5 left).
Nib is back ≈ 1.3–2.0 s after a death with everything reset (cannon off, button up, wall closed). The HUD square is drawn
empty at the respawn and filled ≈ 1.1 s later. "Skip >>" appears from 62.7 s, after the 4th death; not used.

### Solution (owner, a8)

1. 89.92 walk right (cannon starts). 90.92 jump onto the platform, 91.29 walk off it again and stop at x ≈ 544 (a detour, no bullet had arrived yet).
2. 92.50 jump the first steady bullet at x ≈ 610, 93.46 jump the second at x ≈ 770. The trigger x 766 is passed at ≈ 93.6 in the air.
3. Do not meet the burst: stand at 820–834 until 94.67, then run back **left**, ≈ 20 px ahead of the third steady bullet with the
   burst behind it, and jump onto the platform (95.90 → 96.24).
4. Wait on the platform while the third steady bullet and the first burst bullet pass below. 97.91 jump off to the right **over the
   last two burst bullets** (landed 98.44, x ≈ 587) and run right: the cannon is now silent.
5. Down the gap (100.25 jump, 100.95 on the lower floor), run **left** to the button: pressed **103.01**.
6. He went on left to x ≈ 510 (first bullet enters 103.75), turned at 104.42 and ran right ahead of the bullets.
7. Stopped by the closing step of the wall from 107.23; walked on at **107.60** (press + 4.6 s) and into the door: gone at **108.23**.

**Tightest margins.** Final run: lead bullet's nose 117 px (≈ **0.5 s**) behind Nib's back when the wall let him through
(107.60: nose 1074, Nib 1191), and about the same at the door. Because the wall, not Nib, sets this moment, an earlier arrival
does not increase it: the window between "wall passable" and "first bullet at Nib's back" is ≈ 0.5 s for everybody who waits there.
Upper floor: 3 px of air over the first steady bullet at 92.86, 20 px lead at 94.73–95.2 (step 3).

### Observation versus inference

- **Solid** (every relevant attempt, counter-examples checked): bullet speeds, sizes and spacing; the steady period; the burst
  trigger by position; silence after the burst; the start trigger by position and not by time.
- **Two attempts only** (a7, a8): everything after the button. Both agree within ≈ 30 ms.
- **Inference:** the wall runs on a timer from the press. The lead bullet is at the same place (nose ≈ 790) when it starts in both
  attempts, so "started by the bullet" gives the same times and cannot be excluded.
- **Inference:** the idea of the stage is "the cannon trains you to jump bullets, the platform is the only answer to the triple;
  then the door's wall opens just ahead of the bullets that chase you".

**UNKNOWN**
- Does the button react if Nib jumps over it (position) or only when touched? Nobody jumped over it.
- Does the burst trigger at x 766 also fire on the lower floor, or if the burst has not fired yet when Nib falls? Never tested.
- Can the burst be beaten by jumping instead of waiting on the platform? Two tried (a2, a3), both died; not proven impossible.
- Can the lower bullets all be jumped in the open corridor? One jump over the lead bullet worked (a7, 88.02–88.38).
- Does the wall crush or only block Nib while it moves? Nib touched it only from the side.
- Exact kill shape of bullets; whether the blast itself kills (Nib was always the one hit).

---

## S2 (a cannon that only Nib can fire; four bullets dig the tunnel to the door, and the fifth comes when he walks in) — cleared by the owner (recording `b05_l23_c01`)

Owner's play, recorded passively. Times are c01 s. Window: devil transition from ≈ 109.8, Nib standing at the spawn from
**111.6**, door entered at **210.9** (last frame with Nib 210.855), door shuts 211.4–211.7, black from ≈ 212.8, then an ad.
**7 attempts, 6 deaths, clear.** Spawn to clear 99.3 s; the clearing attempt 183.3 → 210.9 = 27.6 s.
Sampling: every captured frame (≈ 33 ms); positions ± 3 px. Nib moves as in Part 1 (walk 242 px/s, 57-px ballistic jump).

**Layout at rest** (117.0 s, pixel rows and columns read; screen px):
- Play area x 160–1440. Floor top y 431 over the whole width (solid below).
- High ledge, solid: x 871–1440, top **y 289**, underside **y 383**. Open air right of x 1440 (deadly, R23-2-7).
- Pocket under the ledge: x 871–1063, y 383–431. **Only 48 px high: Nib (40 tall) cannot jump over anything there.**
- Wall between pocket and door room: x 1063–1257, y 383–431, looks solid. It is really **four blocks of ≈ 48.6 px**:
  B1 1063–1111, B2 1111–1160, B3 1160–1209, B4 1209–1257. No seam is visible at rest.
- Door room: x 1257–1400, y 337–431, closed on every side. Door: box x 1303–1351, y 383–431, on the floor.
- Cannon: x 200–249, body y 383–426 on a small foot, on the floor, muzzle to the right. Scenery only: Nib walks through
  it (a6, 163.6–163.9).
- Button: x 500–523, top y 414 (17 px high), on the floor, terrain-coloured.
- Spawn: on the ledge, box 1177–1191, feet 289.
- Air yellow (218, 196, 107); terrain, cannon, button, blocks, bullets and blasts all blue (17, 88, 145); Nib black.

```
y 289                                        ############N################|  <- open edge x 1440 kills
y 337                                        ##################+---------+#
y 383  [CANNON]                              ---pocket---|B1|B2|B3|B4|   |#
y 431  =200-249========[BTN 500-523]=========871=========1063=====1257=D==1400
```

| R-ID | Trap | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| R23-2-1 | **Button** (fires the cannon) | Nib's centre within ≈ 36 px of the button's centre (x 512), from either side: from the right at centre ≈ 544–552 (14 shots), from the left at ≈ 476 (1 shot, 164.77). In the air too (a2, 121.43, feet 42 px above the floor). Every entry with the button up fired | Goes down (17 → 6 px) in one frame and **stays down until the bullet has exploded**; crossing it then does nothing (≈ 29 crossings of x 512 with a bullet alive, e.g. 142.52, 143.35, 146.93, 147.60). Comes up again ≈ 0.35–0.5 s after the impact. Never more than one bullet alive. It allows **4 wall shots**; ≈ 0.57 s after the 4th impact it sinks flush and stays away (176.52, 204.46) | 15 presses in a2–a7 |
| R23-2-2 | **Bullet** (kills) | the button; the tunnel trigger (R23-2-5) | Starts in the cannon at the press: nose out of the muzzle after 33 ms, clearly visible after 67 ms. 49 × 34 px, y 391–426, flies right, level and straight at a **constant 288 px/s** (17 shots: 287.0–289.2), faster than Nib (242). **It never turns or homes.** It passes over the button. It is not a step: coming down on it killed (a5). Stops only at Nib or at the first closed block | 17 shots, fit residual ≤ 6 px |
| R23-2-3 | **Wall blocks open one per bullet** (the way to the door) | a bullet reaching the first closed block; it flies through the gaps of the blocks already gone | Explodes when its nose is ≈ 20–33 px inside the block. The block **sinks into the floor** at ≈ 85 px/s: 0.57 s for 48 px. Order B1, B2, B3, B4. Sinking starts at the impact for B1, ≈ 0.1 s later for B2, 0.17 s for B3, 0.24 s for B4 (reason UNKNOWN). Press → impact: **2.94 / 3.07–3.13 / 3.24–3.27 / 3.44 s** for B1 / B2 / B3 / B4 | B1 143.85, 161.20, 188.90; B2 148.27, 167.87, 193.40; B3 152.08, 171.77, 197.51; B4 175.95, 203.89 |
| R23-2-4 | **Blast** (look only, as far as seen) | a bullet hitting a block or Nib | Blue cluster ≈ 105–117 px wide and ≈ 108 high above the floor where there is room, shrinking, gone after ≈ 0.45 s; at B1 its left end is x ≈ 994. Screen shake up to ± 17 px for ≈ 0.45–0.55 s. Nib was never near a wall blast: **whether it kills is UNKNOWN** | 122.84–123.3, 143.85–144.36 |
| R23-2-5 | **The tunnel trap: B4 comes back and a fifth bullet is fired, without the button** | Nib's centre reaching x ≈ **1061** (mouth of the tunnel, x 1063) when all four blocks are gone: box 1049–1074 in both attempts that got there. Not a timer: 2.9 s after B4 had opened in a6, 1.1 s in a7. Once per life: entering again at 209.89 fired nothing (1 case) | In the same frame **B4 starts to rise out of the floor** at ≈ 85 px/s, closed after **0.50 s** (B1–B3 stay open); the bullet shows at the muzzle one frame later (R23-2-2, 288 px/s). Nib is then in a dead end 48 px high, x 871–1209, with the bullet coming. **That bullet opens B4 again** (impact at trigger + 3.43 s, open at + 4.26 s) and nothing closes it after that | a6 179.63–180.13; a7 205.79–206.29, 209.22, 210.05 |
| R23-2-6 | **Bullet against Nib** | contact | Both explode. Nib vanishes 1–3 frames after the drawn boxes meet, at 13–27 px of overlap. With feet at y 403 (a4) or 400 (a5), just below the bullet's top (391), he dies; with 5 px of air he lives (146.46, 150.00). If it happens against B1 (a3), **B1 still opens** (130.94): by the blast or by the bullet is UNKNOWN | a2, a3, a4, a5, a6 |
| R23-2-7 | **Open right edge of the ledge** (kills) | Nib walking right past x 1440 on the ledge | No wall; he is cut off by the side band and bursts with ≈ 9 px of him still visible | a1 114.45–114.48 (1 case) |

**Left edge, observed only:** in a6 Nib stood on the floor with just 11 px visible (160–171) for 1.1 s (162.4–163.5) and
lived. Whether going further kills is UNKNOWN.

**Attempts** (death = first frame without Nib; boxes are his last position)

| Attempt | Nib at spawn | Death | Shots → blocks opened | Cause |
|---|---|---|---|---|
| a1 | 111.6 | **114.48** | 0 | Walked right along the ledge and out at x 1440 (R23-2-7) |
| a2 | 116.35 | **122.84** | 1 → 0 | Looked at the wall (119.2), pressed at 121.43, walked away to the right and stopped; the bullet hit him at 626–646 |
| a3 | 124.46 | **130.84** | 1 → B1 | Ran from the bullet into the pocket; caught against the wall at 1040–1069 (no room to jump) |
| a4 | 132.24 | **136.56** | 1 → 0 | Jumped left over it too late (23 px in front of the nose); hit while rising, 597–623, feet 403 |
| a5 | 138.29 | **154.18** | 4 → B1, B2, B3 | 4th bullet: jumped right, away from it, too early (nose 80 px behind); came down on it at 534–560, feet 400 |
| a6 | 155.65 | **181.73** | 4 → all four; then the 5th bullet | Entered the tunnel, ran on to 1169–1183, turned only 0.7 s after the trigger; met the bullet at 834–860, just as he left the ledge's cover |
| a7 | 183.3 | **cleared 210.9** | 4 → all four; then the 5th bullet | — |

By cause: bullet 5 (one of them the tunnel bullet), open edge 1. After a death everything resets (button up, all four blocks
closed); Nib is back after ≈ 1.4–1.9 s. "Skip >>" is on screen at 142.05 but not at 138.0 (after the 4th death); not used.

**Solution (owner, a7):**
1. Drop off the left end of the ledge (184.6) and run left to the button.
2. Press and jump, four times: press at **185.96, 190.27, 194.27, 200.45**; turn right, stop near x 600–640, jump **left over the
   bullet** (take-off 186.83, 191.27, 195.23, 201.31 with the nose 90–101 px away); wait for the impact (188.90, 193.40,
   197.51, 203.89) and go back to the button when it is up.
3. B4 is down at 204.69. Wait, then walk right. At **205.79** (centre ≈ 1061) B4 rises and the fifth bullet is fired.
4. **Turn back at once** (leaves 1077–1091 at 206.23), walk out from under the ledge, stop at 857–871 (207.13), take off after 207.53
   from 837–863 with the nose 83 px away: over the bullet (207.70–207.83).
5. Follow the bullet. It opens B4 again: impact 209.22, fully open 210.05; Nib walks through (past x 1257 at 210.7) to the door: **210.9**.

**Margins**
- *Jump over a bullet running towards it* (closing speed ≈ 530 px/s): take-offs that worked had the nose 39–101 px from Nib
  (12 jumps); 23 px failed (a4). The tightest success is a5, 142.05: 39 px, boxes 1 px apart while his feet were still 12 px too low.
- *The tunnel* (inference from the measured speeds): the jump has to start left of x 871, with the nose ≥ ≈ 39 px away, so by
  ≈ **1.9 s after the fifth bullet appears**. Nib needs 0.84 s from x 1061 back to there. Turning 0.45 s after the trigger (a7) left
  ≈ 0.2 s at the take-off, after a wait of 0.4 s; turning after 0.7 s at x 1176 (a6) needs ≈ 2.0 s and fails, as seen.
- Running through before B4 closes cannot work: 0.50 s to close, ≈ 0.8 s to run from x 1061 past 1257 (inference, not tried).

**UNKNOWN**
- Whether a wall blast kills; whether B4 hurts or pushes a Nib standing in x 1209–1257 when it rises.
- Whether the spent button would still react: after the 4th impact nobody came within 36 px of it (nearest: centre 550, 177.5).
- Whether the exit trigger is x ≈ 1061 exactly or the mouth of the tunnel: with B1 closed Nib's centre cannot get past ≈ 1057. Not seen:
  entering with only 1–3 blocks open, so "only after B4 is gone" is **not proven**.
- The exact kill shape of the bullet (bounds above), and the left edge of the floor.

Method: every frame reduced to air / blue / black and compared with the rest frame; scripts in the session scratch folder
`l23/s2/` (`pack.py` rebuilds the frame file from the chunk in seconds, then `ev.py`, `fit.py`, `btn.py`, `jumps.py`).

---

## S3 (five stacked corridors; one shot per cannon, set off by Nib's own progress; the third floor's gap and then the door move to the other side) — cleared by the owner (recordings `b05_l23_c01` → `b05_l23_c02`)

Owner's play, recorded passively. Times are `c01` or `c02` seconds (two separate clocks, ≈ 1 s recording gap between them).
Window: devil transition until ≈ c01 221.9, stage on screen from **c01 222.07**, chunk end c01 ≈ 240.0, then c02 0.0 until the door is
entered at **c02 ≈ 53.15**; the stage picture stays until ≈ 54.5, an ad is on screen by 55.0. **4 attempts, 3 deaths, clear.**
The clearing attempt: 33.1 → 53.15 = **20 s**. Every frame was measured (≈ 33 ms apart; ± 3 px).
HUD progress: the three filled squares confirm stage 3 (they fill one by one in the first second).

**Layout at rest** (c01 222.5, pixel rows and columns read). Play area x 160–1440. All floors are 48–49 px thick; gaps are 49 px wide.

| Corridor | Inside y (ceiling – floor top) | Cannon (box 49 wide) | Fires | Way down |
|---|---|---|---|---|
| C1 | open sky – 97 | right, x 1351–1400, y 49–97 | left | gap x 440–489 in floor 1 (y 97–143) |
| C2 | 143 – 191 | left, x 200–249, y 143–191 | right | gap x 1111–1160 in floor 2 (y 191–240) |
| C3 | 240 – 289 | right, x 1351–1400 | left | gap x **440–489** in floor 3 (y 289–334); **moves to 1111–1160** |
| C4 | 334 – 386 | left, x 200–249 | right | gap x **1111–1160** in floor 4 (y 386–431); does not move |
| C5 | 431 – 480 | none at rest | – | **door** x 1351–1400, y 431–480; floor y 480–529, no gap |

- Nib spawns in C1 at x 1129–1143, feet 97. He is 40 tall, the covered corridors 48: no room to jump over a 34-px bullet in C2–C5.
- Cannons are terrain-coloured blocks on a small foot. **Not solid, not deadly**: Nib walked straight through C1's cannon (c01 224.8–225.1)
  and through C2's (box 200–223, c01 232.6–233.1).
- No wall on either side. Door grey (200, 200, 200) in a terrain-coloured frame.
- Colours: air (219, 195, 108), terrain, cannons, bullets and blasts (17, 87, 144), side bands (175, 156, 86), Nib black.

```
x     160 200-249     440-489                1111-1160   1351-1400 1440
C1                                             N 1136     <[CAN]
y  97 =================     ======================================
C2        [CAN]>
y 191 ======================================         =============
C3                                                        <[CAN]      after T3: cannon at the LEFT, fires right
y 289 =================  A  ======================================    after T3: gap A closes, gap opens at 1111-1160
C4        [CAN]>                                                      after T3: cannon at the RIGHT, fires left
y 386 ======================================         =============
C5                                                        [DOOR]      after T5: door at 200-249, cannon at the right, fires left
y 480 ============================================================
```

**Correction (2026-12-21, while building Level 023):** the table and the map above put floor 4's gap at x 1111–1160. That contradicts
this section's own solution (step 4: he lands in C4 through the moved gap at 1111–1160 and walks **left** to gap 4), the C4 margin of
532 px and a2 (1.9 s standing at 1109–1160 in C4 without falling). Gap 4 is therefore read as **x 440–489**, like gap 3 before it moves
(inference from the text; the video is on the home Mac and was not checked again). Level 023·3 is built that way.

**The main finding: there is no repeating clock.** C1–C4 fire *together, one bullet each*, once per event; each event is set off by
Nib's progress. The "one clock" impression comes from all four being in step. Proof that nothing repeats: 4.0 s in C1 without
a shot (a1, 222.07–226.1), 6.5 s between the first and second volley when Nib dawdled in C2 (a2, c01 228.75 → 235.27), and no shot
while he stood in C5 for 3.5 s (a3, 23.1–26.6).

| R-ID | Trap | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| R23-3-1 | **Bullet** (kills) | any volley below | Bullet-shaped, flat at the back, round in front, ≈ 46–49 × 34, centred ≈ 25 px above the floor (C1: y 54–89). Constant **≈ 432 px/s** (12 clean volleys: 431–434), 1.8 × Nib's walk. Comes out of the cannon's middle (first seen when it sticks out). Flies straight over gaps, stops at nothing, leaves at the far edge (C2–C4 end at x 160 / 1440; C1's goes on under the HUD buttons). No wrap, no return. Only Nib stops it | all volleys |
| R23-3-2 | **Volley 1** (C1–C4, right / left / right / left) | Nib walking left in C1, centre x ≈ **835** (833, 836, 836) | All four corridors at once, no delay visible (≤ 1–2 frames). In C1 it comes from behind and chases him to gap 1. In C2 it runs ahead of him: at x ≈ 900–1000 when he lands | c01 228.75; c02 10.59, 35.43 |
| R23-3-3 | **Volley 2** (same four) | Nib walking right in C2, centre x ≈ **769** (770, 767, 768) | As volley 1. Now C2's bullet comes from behind. Position, not time: it came 4.8 s after landing in a2, 1.3 s in a3 and a4 | c01 235.27; c02 13.63, 38.52 |
| R23-3-4 | **The gap moves** (and C3 / C4 cannons change sides) | Nib walking left in C3, centre x ≈ **840**. In a4 he stood still at box 834–849 (centre 841.5, c02 41.59–41.65) and nothing happened; it fired on the next approach | Middle slab of floor 3 slides left 49 px in ≈ 0.08–0.1 s (≈ 600 px/s): left gap closes, 1111–1160 opens. Meanwhile C3's and C4's cannons sink into the floor (≈ 0.1 s, 600 px/s) and rise on the opposite side (complete at +0.15 s). Moves only; stays until death | c02 0.40–0.57, 16.69–16.86, 42.50–42.65 |
| R23-3-5 | **Volley 3** (C1 left, C2 right, **C3 right, C4 left**) | time: **≈ 1.02 s after R23-3-4** (1.02, 1.03, 1.03), wherever Nib is (centre 733, 872, 912) | C3's bullet now comes from the left, behind a Nib who has turned back to the new gap | c02 1.42, 17.72, 43.53 |
| R23-3-6 | **Volley 4** (same sides as volley 3) | time: **≈ 1.9 s after Nib lands in C4** (1.89 in all three), wherever he is (centre 1144, 710, 655) | C4's bullet comes from the right. Punishes waiting below the gap; a Nib who walks left at once is far ahead | c02 5.22, 20.94, 46.58 |
| R23-3-7 | **The door runs away and a cannon takes its place** | Nib walking right in C5, centre x ≈ **760** (759, 761) | Door slides right and is out of the screen within ≈ 0.07–0.1 s (40 px per frame, ≈ 1200 px/s). A cannon rises from the floor at 1351–1400 in ≈ 0.1–0.15 s. **≈ 0.7 s** after the start the door comes in from the left edge (≈ 600 px/s) and stops at **x 200–249** at ≈ +0.82 s. Moves only | c02 29.12–29.96, 50.12–50.93 |
| R23-3-8 | **C5's shot** (kills) | time: **≈ 1.02 s after R23-3-7** (1.02, 1.02) | One bullet from the right, going left, behind a Nib running back to the door. C1–C4 do not fire with it. It also crosses the door without effect once he is inside | c02 30.14, 51.14 |
| R23-3-9 | **Blast** | bullet touching Nib | Terrain-coloured cluster ≈ 100 px wide, full corridor height (it overlaps the floors), shrinking, gone after ≈ 0.45 s; screen shakes. Nib bursts. Other bullets keep flying | c02 5.85–6.3, 31.17–31.6 |
| R23-3-10 | **Open right edge** (kills) | Nib walking out of C1 past x 1440 | He stood safely at box 1417–1431, then stepped right and burst when about half of him was outside. No bullet existed | c01 226.14 (a1 death; 1 case) |

How the trigger points were read: each volley's line was fitted and traced back to the cannon's centre (1375 / 224), and Nib's centre taken at
that moment; the moving-terrain triggers are the last still frame. Error ≈ ± 8 px, ± 30 ms. If the game starts bullets
elsewhere than the cannon's centre, all volley times move by the same small amount.

**Attempts**

| Attempt | Start | End | Cause and position |
|---|---|---|---|
| a1 | c01 222.07 | **c01 226.14** death | Walked left to x 1013, turned, walked right through the C1 cannon, waited behind it, stepped off the right edge (R23-3-10). No volley fired |
| a2 | c01 227.5 | **c02 5.83** death | C1, C2, C3 passed (stood under gap 1 for 1.1 s, walked to C2's left end and back). In C4 he stayed around the gap, 1109–1160, for 1.9 s: volley 4 from the right hit him at box 1109–1123 (R23-3-6) |
| a3 | c02 8.4 | **c02 31.17** death | First four corridors passed; waited in C5. Door ran at 29.12; he kept walking right to centre 1070 (30.39) and turned too late: C5's bullet caught him from behind at box 914–929 (R23-3-8) |
| a4 | c02 33.1 | **cleared c02 ≈ 53.15** | see below |

Respawn ≈ 1.4–2.6 s after a death, at the start of C1, with gap 3, cannons and door back at rest. No checkpoint.

**Solution (owner, a4, c02):**
1. C1: walk left without stopping. 35.43 volley 1. Off the edge of gap 1 at ≈ 36.8, landed in C2 at 37.17.
2. C2: walk right at once, behind volley 1's bullet. 38.52 volley 2, from behind. Through gap 2, landed in C3 at ≈ 40.25.
3. C3: walk left toward the visible gap. (He stopped once at 841 and stepped back, harmless.) **42.50** the gap moves. He turned at box 754–769 (42.84) and
   walked right; volley 3 at 43.53 behind him. Through the new gap, landed in C4 at 44.70.
4. C4: walk left at once. 46.58 volley 4 from behind. Through gap 4, landed in C5 at ≈ 47.6.
5. C5: waited at 391–406 (not needed), walked right. **50.12** the door runs; stopped at box 846–860 (50.49), turned.
   Shot at 51.14 behind him. Into the door at the left at ≈ 53.15.

**Margins** (clear space between Nib's box and the bullet's when he left the corridor; px ÷ 432 = s)

| Corridor | a1–a4 measured | Note |
|---|---|---|
| C1 | 209 (a2), 217 (a3), 220 (a4) px ≈ **0.5 s** | same every time: he walks without stopping |
| C2 | 208, 223, 220 px ≈ **0.5 s** | same |
| C3 | 155 (a2), 398 (a3), 466 (a4) px ≈ **0.36–1.1 s** | depends on how soon he turns after the gap moves |
| C4 | hit (a2), 163 (a3, after a 0.5 s detour), 532 (a4) px | 1.2 s to spare if he never stops |
| C5 | hit (a3), **240 px ≈ 0.56 s** (a4) | depends on the turning point |

The tightest pass of the clearing run is C1 / C2 (220 px, ≈ 0.5 s); the tightest pass seen at all is C3 in a2 (155 px, ≈ 0.36 s).
*Inference (from the speeds, not seen):* in C5 the latest turning point that still reaches the door is centre ≈ **930–940**, that is
≈ 170–180 px or 0.7 s past the trigger. a4 turned at 853 (safe), a3 at 1070 (dead): consistent.

**Wrong routes seen:** behind the C1 cannon and off the right edge (a1); waiting under the gap in C4 (a2); following the
door too long in C5 (a3).

UNKNOWN (S3):
- The left edge (x 160) in any corridor and the right edge in C2–C5: never crossed (only C1's right edge is shown to kill).
- Whether volley 4 is timed from landing in C4, from entering it or from leaving C3: landing (+1.89 s) and dropping
  through floor 3 (≈ +2.04 s) are equally constant.
- Whether R23-3-2, -3, -4 and -7 are zones (firing also from the other direction or in the air) or lines: each was only ever first crossed one way, on foot.
- Whether bullets hurt from behind or above, and whether C1's can be jumped (open sky, 57-px jump, bullet top 35–43 px above the floor): the owner never jumped in this stage.
- Whether a cannon rising under Nib, or the sliding slab of floor 3 closing on him, hurts or pushes him: nobody was there.
- Whether the door can be entered while it slides, or be caught by someone already near it: not seen.
- How the door travels from right to left (off screen for ≈ 0.6 s): a wrap or two separate doors look the same.
- Exact kill shapes: a2 and a3 died at 0 px distance or a slight overlap with the drawn bullet; whether the blast itself kills is not shown.
- Restart by tap or automatic: not separable.

### Design notes for our Level 023·3

1. The stage needs **four one-shot volleys from Nib's progress, not a timer**: two on position, two on time after an event.
   A periodic cannon would play differently (waiting would be safe or deadly at random; here C1 and C2 never punish waiting before the line).
2. The rhythm is one idea repeated: in C1 and C2 the bullet always starts behind Nib at mid-corridor and an unbroken walk wins by ≈ 0.5 s.
   Keep 432 : 242 px/s and the trigger lines (835 / 769), or re-derive the 0.5 s.
3. C3 and C5 break the idea in the same way: the goal (gap, then door) jumps to the other end near the middle (840, 760) and the shot
   follows 1.02 s later from the side he was running to, so he must turn and is chased again.
4. Terrain, cannon and bullet share one colour; the cannon must not be solid or deadly. C1's right edge must kill.
5. All of it resets on death (floor 3, the cannon sides, the door).

---

## S4 (a gate opens by itself and a cannon appears behind Nib; one missile, fast in the tunnel, then a slow homing chase up springs and dashed platforms to the door) — cleared by the owner (recording `b05_l23_c02`)

Owner's play, recorded passively. Times are c02 s. Window: devil transition until 105.2, Nib standing from **105.33**,
door entered at **149.54**, curtain closing from 150.86, full devil transition from 151.02. **6 attempts, 5 deaths, clear.**
The clearing attempt: 138.61 → 149.54 = 10.9 s. Every death is the same missile's. HUD: 4 squares. The "Skip >>" button
is on screen in a5 and a6 (not used).
Sampling: all frames, ≈ 33 ms apart (± 33 ms); positions ± 3 px. Boxes are x left–right, y top–bottom. Nib's box is 14 × 40
standing, 26–29 wide running; "centre" = middle of the box. Held buttons (L / R / J) are read from the lit on-screen buttons.

**Layout at rest** (112.11 s, pixel rows read; the gate from 105.4 s)

| Part | x | y | Notes |
|---|---|---|---|
| Tunnel floor | 160–1440 | top 529 | one flat floor, under the slab and the right shaft |
| Left wall | 160–249 (160–200 inside the tunnel) | 0–529 | |
| Right wall | 1351–1440 | 0–529 | |
| Slab (tunnel ceiling) | 249–1160 | 431–480 | tunnel 49 high: Nib (40) can only hop ≈ 6–9 px in it |
| **Gate** | 1111–1160 | 480–529 | looks like terrain; closes the tunnel's right end at rest |
| Right shaft | 1160–1351 | above 529 | open to the top |
| Right ledge (solid block) | 1306–1351 | 386–431 | open space below it (431–529) |
| Spring A (floor) | plate 1209–1254 | plate 520–523, stem 1226–1237 to 529 | |
| Spring B (slab top) | plate 1066–1111 | plate 423–426, stem to 431 | |
| Spring C (right ledge) | plate 1306–1351 | plate 374–377, stem to 386 | |
| Button (tunnel floor) | 500–523 | 511–529; pressed: top ≈ 523 | left of the spawn |
| Door ledge | 249–391 | 143–191 | solid |
| Door | 294–346 | 94–143 | light grey, terrain-coloured frame |
| Spawn | 600–614 (606–620 in a2, a5) | feet 529 | inside the tunnel |

Dashed platforms (thin, ≈ 5 px; 48-px row pitch; Nib's feet rest at the y given):

| y | x ranges |
|---|---|
| 97 | 586–726 |
| 143 | 731–820; 971–1206 |
| 191 | 394–486; 683–774; 923–966; 1020–1300 |
| 240 | 443–531; 634–726; 1114–1254 |
| 289 | 634–726; 1020–1157 |
| 337 | 683–869 |

```
y  97                    [586-726]                                         |
   143 DOOR[249-391]              [731-820]        [971----1206]           |
   191          [394-486]    [683-774]      [923]  [1020--------1300]      |
   240            [443-531] [634-726]                   [1114-1254]        |
   289                      [634-726]              [1020-1157]             |
   337                       [683----869]                             C____| 374 / 386
   431 ==================== slab ====================B(1066)====1160  [ledge 1306]
   480  [cannon]                                        |GATE|             |
   529  200-249   button 511   N 607                   1111-1160  A(1209)  |
```

**Rules**

| R-ID | Trap | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| R23-4-1 | **The gate sinks** (bait: the way out opens) | Nib walking right, centre x ≈ **1050 (± 8)**. No button needed | Block 49 × 49 sinks into the floor at ≈ **290–300 px/s**: open in 0.17 s. Stays open until the reset, also when Nib walks back (a2) | starts at 111.74 (a2), 123.40 (a4), 130.47 (a5), 140.51 (a6): 4 / 4. Never opens in a1 and a3 (Nib never past centre ≈ 780) |
| R23-4-2 | **The cannon rises at the far left** of the tunnel | (a) **1.00 s after R23-4-1 starts** (1.01, 1.01, 0.98, 1.01), wherever Nib is: in the tunnel (a2), in the air above spring A (a4, a5, a6); or (b) **at once when the button is pressed** (R23-4-3) | Block x 200–249, y 480–529, rises out of the floor at ≈ 600 px/s (0.08 s). Stays until the reset | (a) 112.75, 124.41, 131.46, 141.52; (b) 106.85 (a1), 118.68 (a3) |
| R23-4-3 | **The button** (a pure trap) | Nib stepping on it: from the right, pressed at centre 541–547 (not at 550–556) | Goes down and stays down until the reset; the cannon rises within one frame. **It does not open the gate** (closed 1.0 s later in a1, 1.4 s later in a3) | 106.87 (a1), 118.68 (a3) |
| R23-4-4 | **The missile, straight phase** (kills) | **0.50 s after the cannon starts to rise** (0.48–0.51, 6 / 6) | ≈ 49 × 37 (y 486–523, centre y 504), flies right at **600 px/s** (20 px per frame). Fills the tunnel: no jump over it. With the gate open it always flies on to centre x ≈ **1184** (box 1160–1209), just past the slab's end, ≈ 1.5 s after launch, wherever Nib is | leaves the muzzle at 107.35, 113.25, 119.17, 124.89, 131.96, 142.01; at 1184: 126.49 (a4), 133.56 (a5), 143.61 (a6) |
| R23-4-5 | **The missile, homing phase** (kills) | arrival at centre (1184, 504) | Stops ≈ **0.12 s**, then chases Nib at a constant **150 px/s** (median; about 0.6 of his walk). **Pure pursuit**: its heading equals the direction to Nib within ≈ 5° almost all the time, with no visible lag; it turned by up to ≈ 160°/s because Nib moved, so any turn limit is higher. It **flies through terrain and platforms** without exploding: through the slab (a4, a5) and the dashed platforms (a6). It never gave up: alive ≈ 7.4 s of chase in a6 | a4 126.63–127.13, a5 133.70–137.10, a6 143.76–150.96 |
| R23-4-6 | **Contact and blast** | the missile touching Nib | Nib dies on contact; the missile turns into a cluster of terrain-coloured squares ≈ 90–137 wide, ≈ 90–120 high, full size at once, shrinking, gone after ≈ **0.4–0.45 s**; screen shake up to ± 17 px, ≈ 0.5–0.6 s. The blast is drawn over the slab and changes nothing. (The "ceiling block that crushes down" at 108 and 120 s in the overview **is this blast**, in the tunnel) | 107.87 (x 426–563), 114.78, 120.11 (x 706–811), 127.20 (1100–1191 × 363–457), 137.17 (674–786 × 300–420) |
| R23-4-7 | **Springs A, B, C** (help) | Nib's box overlapping the plate, walking on or falling on | The plate jumps up ≈ 26 px for ≈ 0.2 s. Nib is thrown **≈ 180 px** up (head 489 → 309), apex after ≈ **0.37–0.40 s** (≈ 940 px/s at the start, same gravity ≈ 2450 px/s² as his 57-px jump). Full left / right control in the air. Reusable | A: 124.46 (a4), 131.11, 132.83 (a5), 141.15, 142.50 (a6); B: 133.48 (a5); C: 143.07 (a6) |
| R23-4-8 | **Jumping on a spring cancels it** (one case) | J pressed in the same frame as the contact | The plate jumps, but Nib makes only his normal 57-px jump (head 489 → 431) and falls back; the next landing, without J, gives the full 180 px. J pressed one frame later (a5, 132.86) or released before (a5, 131.08) does no harm | 124.03 (a4), one attempt |
| R23-4-9 | **Dashed platforms are one-way** (help) | – | Nib passes up through them and lands on top. They do not fall, move or disappear under him | up through: y 240 at 146.40, y 191 at 146.80 (a6), y 289 at 133.63 (a5). Landed on: 191, 337, 289, 240, 191, 143, 97, 191 (a6) |

One missile per life: no second one in 1.0–9.0 s after the first (a6: launched 142.01, stage ended 151). No trap in the dashed
platforms, the ledges or at the door.

**Attempts** (death = first frame without Nib; box = Nib's last position)

| Attempt | Nib standing | Gate | Cannon | Missile out | End | Cause |
|---|---|---|---|---|---|---|
| a1 | 105.33 | – | 106.85 (button) | 107.35 | **107.87** | Walked left onto the button, dawdled around it; missile from the left, Nib at 511–540, feet 529 |
| a2 | 109.57 | 111.74 | 112.75 | 113.25 | **114.75** | Passed the open gate to 1157–1171, then walked **back left** into the tunnel (to 880–894, 113.72); met the missile, turned, caught at 1109–1134, ≈ 50 px before the exit |
| a3 | 116.67 | – | 118.68 (button) | 119.17 | **120.08** | Turned at 757–771, walked left onto the button, ran right; caught at 771–786 with the gate still closed |
| a4 | 121.42 | 123.40 | 124.41 | 124.89 | **127.17** | Spring A, landed on the slab, **stood still** at 1117–1131 from 125.2. The missile came up through the slab's end at his feet (127.07) |
| a5 | 128.67 | 130.47 | 131.46 | 131.96 | **137.14** | Spring A, back into the tunnel, A again, spring B (133.48), walked left along the slab to 554–569 with the missile skimming the slab behind him; turned back at 136.37 and tried to **jump over it** (57 px): hit at 734–760, feet 369 |
| a6 | 138.61 | 140.51 | 141.52 | 142.01 | **cleared 149.54** | A, C and the dashed platforms |

After a death: dots gather at the spawn, Nib stands again ≈ 1.3–1.9 s later and gate, button, cannon and missile are reset.
The owner was tapping the buttons meanwhile, so restart by tap or automatic is not separable.

**Solution (owner, a6)**
1. 138.6: run right (do not go left: the button). The gate opens at centre ≈ 1050 (140.51); run through it, 140.7–141.0.
2. 141.15: spring A. The first bounce came down 9 px short of the right ledge, at 1271–1297, onto the floor (141.99).
   Walk back left onto A (142.50, **from its right side**), steer right, land on **spring C** (143.07).
3. C throws him up; steer left, land on the long platform y 191 at 1254–1269 (143.49). Wait until 143.69: meanwhile the
   missile arrives at (1184, 504) and starts homing at 143.73.
4. Run left; jump at 1014–1043 (144.63), over the gap and down onto y 337 at 849–869 (145.33).
5. Run left, jump at 714–740 (145.87) → y 289 at 646–660 (146.20); jump (146.30) → y 240 at 706–720 (146.60); straight up
   (146.73) → y 191 at 709–723 (147.07); jump right (147.23) → y 143 at 780–794 (147.57).
6. **Wait there until 147.73**, then jump left → y 97 at 683–703 (148.10).
7. Run left, jump near the end at 620–646 (148.34), drop to y 191 at 474–494 (148.94); jump (149.10) → door ledge, into
   the door (149.54). The chase then runs on into the empty door ledge.

**Margins**
- **Tightest: step 6.** At 147.70 Nib stands at y 106–143 and the missile's top is at y 149, directly below him: a **6-px gap**,
  ≈ **0.04 s** at 150 px/s. Centres 53 px apart at 147.77. The detour to the right (147.23) costs it, not the trap's timing.
- Tunnel: the missile passes the slab's end ≈ **3.0 s** after the gate starts; from the gate trigger to spring A takes Nib ≈ 0.65 s. So
  ≈ 2.3 s spare: room for one failed bounce (a6 used it; the missile was ≈ 720 px, ≈ 1.2 s, behind when he bounced again).
- At the door the missile's nose is ≈ 180 px (≈ 1.2 s) behind.

**UNKNOWN (S4)**
- What the missile does at a **closed** gate (it always met Nib first), and whether the gate still opens after the button.
- Whether its straight phase ends at a fixed point or when it is clear of the slab: same place, 3 / 3.
- Whether the straight-phase missile would turn if Nib were next to it outside the tunnel: never tested in 3 / 3.
- Homing turn limit (> ≈ 160°/s), life time (> 7.4 s), and whether the right wall or left wall stops it.
- Kill shape: boxes touch in all five deaths; the blast's own reach was not tested.
- Gate trigger: centre, front edge or a zone, and whether the cannon's 1.00 s counts from the trigger or the gate.
- R23-4-8: one case; the held J seen on screen is the only evidence for the cause.
- Other routes: spring B reaches y ≈ 251 (feet), enough for the y 289 platform above it (1020–1157): possible, never completed.

### Design notes for our Level 023·4

Inference, not measured:
1. The lesson order is: the button is a decoy (a1, a3); the open gate arms the cannon behind you (a2); outside, standing
   still kills (a4); the missile cannot be jumped (a5); keep climbing left (a6).
2. Numbers that matter: gate 1050 px → 1.00 s → cannon → 0.50 s → 600 px/s → stop at 1184 for 0.12 s → 150 px/s pure pursuit,
   ignoring terrain. Nib's walk (242) must stay clearly faster than the chase.
3. Springs 180 px against jump 57 px: A to C, and C to the y 191 row, both need the spring. C's apex is at that row's height:
   check the landing at our tile size.
4. The platforms only have to be one-way; none of them is a trap.

---

## S5 (a room of springs; three buttons raise the door's cage one step at a time; the first one also fires a homing missile) — cleared by the owner (recording `b05_l23_c02`, 152.8–179.8 s)

Owner's play, recorded passively. Every captured frame (≈ 33 ms apart; one gap of 265 ms at 162.99–163.25) of c02 152.5–179.9 s was
measured. Times are c02 ms or s; positions screen px ± 3, times ± 33 ms. **1 attempt, 0 deaths, cleared at 178.25 s.**
So every rule rests on one life: nothing here was ever seen to kill. Repeats inside the attempt are counted in "Evidence".

**Boundaries.** Purple devil transition until ≈ 152.75; room and Nib on screen from ≈ 152.8 (five HUD squares, filled by ≈ 154.2); first input 153.98;
Nib vanishes into the door 178.25; door sinks ≈ 178.75–178.96; ad from ≈ 179.87.

### Attempts

| Attempt | Start | End | Cause |
|---|---|---|---|
| 1 | on screen ≈ 152.88, first move 153.98 | **cleared 178.25** at the door (x ≈ 820) | — |

First move to clear: 24.3 s. First button to clear: 19.9 s.

### Layout at rest

Sand air (219, 195, 108), terrain / springs / missile / cannon all one blue (17, 87, 144), side bands (175, 156, 86), door (200, 200, 200), Nib black.
Play area x 160–1440. No ceiling, no side wall.

```
y   0–240   CAGE: two walls x 763–777 and 823–837, from the top edge of the screen down to y 240 (first stage)
y  97–146   DOOR box x 777–823 (grey inside 783–817, y 103–142), between the walls
y 146–191   solid block under the door, x 777–823 (always there)
y 146–191   cannon, box ≈ x 200–249, facing right, on the ledge
y 191–240   ledge x 160–249 (left edge of the room)
y 231       springs  705, 895
y 329       springs  271, 511, 1089, 1329
y 423       springs  655, 945
y 471       springs  415, 1185
y 568       springs  271, 511, 800, 1089, 1329   (on the floor)
y 577       floor, x 200–1400 (down to y 606). Gaps x 160–200 and 1400–1440 at both ends, never entered
```
- The y above is the spring **plate's** top; x is its centre. The layout is mirror-symmetric about x 800, except cannon and buttons.
- Spring at rest: thin plate ≈ 48 wide, 12-px stem. Floating base: two small side blocks (12 × 6, top 9 px below the plate) left and right of
  the stem, 14 px high in all. Floor springs: plate 9 px above the floor.
- 15 springs: 5 on the floor, 10 floating. The bases never move.
- **Nib spawns** at x 649–663, feet 577, i.e. exactly where button 3 will come up.
- **Buttons** (mounds on the floor): B1 x 402–428, up from the start (top y 557); B2 x 1171–1197 and B3 x 642–668, **not drawn at the
  start** (flat floor). Up: 20 px high. Pressed: a 6-px bump (top y 571) that stays for good.

### Rules

| R-ID | Trap / device | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| R23-5-1 | **Springs** (moves Nib) | Nib touching the plate: from above, by walking on from the floor (157.42, 158.76), or **while rising past it** (167.77). No Jump press needed | Same launch from every spring: feet rise **≈ 180 px** (172–182) above the plate, apex after **≈ 0.40–0.44 s** (so ≈ 860 px/s upward, gravity ≈ 2050 px/s², the same gravity as the 57-px jump; inferred from height and time). Fall speed is capped at ≈ 600 px/s. The plate jumps up 26 px in one frame, stays up ≈ 0.2 s, then is at rest again; reusable at once (spring 1089 on the floor fired at 164.46 and 165.29). Full air control, ≈ 242 px/s sideways | 22 launches, 12 different springs |
| R23-5-2 | **Spring chains** | a second plate met while still going up | The launch restarts from there, it does not add up: 1185 (y 471) at 167.56, then 1089 (y 329) at 167.77 → feet at y ≈ 154, i.e. ≈ 180 above the second plate | 1 case |
| R23-5-3 | **Base corner is a resting place** | feet on a base's side block with ≈ 6 px or less under the plate | Nib stood still at x 383–397, feet y 480, beside plate 415 (391–440) from 156.92 to 157.09 and the spring did not fire. The smallest overlap that did fire was ≈ 4–9 px (157.42–157.46), so the two limits nearly touch | 1 case |
| R23-5-4 | **Button 1 → cage step 1** | Nib reaching B1 on foot from the left (box 371–397, mound from 402) at **158.326** | Button drops to 6 px in one frame. Both wall ends retract upward together, y **240 → 191**, at ≈ **150 px/s**, done in 0.33 s. The door is still walled in | 158.33–158.66 |
| R23-5-5 | **Button 1 → homing missile** (assumed killer) | same press | The cannon fires once: nose out of the muzzle ≤ 0.07 s after the press, flies right at ≈ 500 px/s, **stops at x 318, y 169** (0.17 s after the press), hangs ≈ 0.1 s, then starts homing at ≈ 158.61 (press + 0.28 s). The cannon never fires again, not at B2 or B3 | 158.39–158.63 |
| R23-5-6 | **Missile flight** | always on after R23-5-5 | ≈ 49 × 37 px, flat tail, round nose, drawn turned to its course. **Constant 89 px/s** (87.5–89.9 in every 2-s window for 19.6 s; no speeding up) = 37 % of Nib's walk. **Pure pursuit**: its course is the line to Nib's centre within 5° most of the time, 12° at worst. **No turn limit seen**: it turned at up to ≈ 300°/s when Nib passed over it (167.8) without falling behind | 560+ samples, 158.9–178.2 |
| R23-5-7 | **Missile goes through springs** | — | It overlaps spring bases without exploding and without pushing or firing them: base 655 (173.15–173.28), base 705 (≈ 177.5–177.8), and touching base 511 at 161.4 | 3 passes |
| R23-5-8 | **Missile explodes on the door block** | nose reaching the block's left side, x 777, at ≈ 178.41 | Sinks in a few px for ≈ 0.1 s, is gone at 178.526, then a solid blue square ≈ 115 × 115 px (x 691–≈ 806, y 89–203) from 178.56, shrinking to nothing by ≈ 178.99. Nib was already inside the door. **Life so far: 20.1 s**, with no time-out | 1 case |
| R23-5-9 | **Button 2 → cage step 2** | B2 rises (0.07–0.1 s) **1.76 s after B1 was pressed** (160.08). Pressed at ≈ **163.01** (capture gap: from the walls' position; Nib falling on it from the right, last seen x 1209–1234, feet 523 at 162.989) | Wall ends go y **191 → 142** at ≈ 150 px/s, ends ≈ 163.34. The walls still cover the door's sides | 163.01–163.32 |
| R23-5-10 | **Button 3 → cage gone** | B3 rises **≈ 1.75 s after B2 was pressed** (164.76), at the spawn. Pressed at **170.806**, on foot from the left (box 620–634, mound from 642) | Walls go from y 142 up **out of the screen** at ≈ 150 px/s: past the door's top (97) at 171.08, gone at 171.51 (0.7 s). Door and block stay, free on both sides. No fourth button in the next 8 s | 170.81–171.51 |
| R23-5-11 | **The door needs more than a touch** | — | Nib stood on the block's right edge, x 820–834, feet 143, overlapping the door box by 3 px, from 176.96 to 178.23 and did not enter. A tap on Left (178.26) took him in within a frame | 1 case |

Order is forced: B2 and B3 do not exist until the previous button is pressed.

**Counter-checks on the triggers**
- Missile by position or time? Nib had already been above B1 (x 377–403, 156.65–157.06, also standing at feet 480) and had moved about for 4.3 s: no shot. It
  came with the first press, so "button 1" is the supported reading (1 shot).
- B2 / B3 by Nib's position? He was at x ≈ 684 on the floor when B2 rose, at x ≈ 1101 in the air when B3 rose. The delay was 1.76 and ≈ 1.75 s: a timer
  started by the press fits both. (Since a cage step always follows a press, "after the cage step" cannot be told apart.)
- Cage opened by the missile? No: at the three steps the missile was at the cannon, at x ≈ 647 y 302, and at x ≈ 844 y 335, never touching it.

### Solution (owner, attempt 1)

| Time | Move |
|---|---|
| 153.98–157.4 | left from the spawn, learning the springs: jump, spring 511 (floor) twice, base 415, rest on its corner, left to spring 271 |
| 157.96–**158.33** | right, down to the floor, into **B1**; walls up one step, missile out |
| 158.73–160.18 | spring 511 (floor), down, run right along the floor; B2 rises at 160.08; jump at 160.18 |
| 160.61, 161.19, 161.85 | springs 800 (floor) → 945 (y 423) → 1089 (y 329), up to feet ≈ 151 |
| 162.4–**163.01** | free fall at x ≈ 1250, left at the end, onto **B2** |
| 163.39–165.9 | left, waits at x ≈ 1153 (163.7–163.96) while the missile comes; spring 1089 (floor) twice, then base 1185 |
| 166.50, 167.56, 167.77 | springs 1089 (y 329), 1185 (y 471), 1089 again: up and over the missile, which is drawn to the right side |
| 167.8–170.8 | left across the room over it (springs 800 floor, 655), lands at x ≈ 587, right into **B3** at **170.81** |
| 171.1–174.2 | left: spring 511 (floor), down to the floor at x ≈ 390, 511 again, base 415 |
| 174.21, 174.78, 175.45 | the climb: **415 (y 471) → 511 (y 329) → 705 (y 231)**, over the door, spring 895 (y 231) at 176.29 |
| 176.96–**178.25** | lands on the block's right edge, stands 1.3 s, taps Left: in |

**The climb that works by the numbers** (≈ 180 px per spring): floor 568 → 471 or 423 → 329 → 231 → door (feet 143). No row can be skipped from the floor
(apex feet ≈ 386, above the 423 row but not the 329 row); 423 → 231 does not reach either (apex ≈ 243). The mirror route on the right should work the same way (inference).

**Why it is hard (inference):** the buttons force left → right → middle → top, so the player must cross the missile's side of the room. It is slow but never stops and cannot be
shaken off; the danger is waiting, or a spring landing on it. Going round or over it worked every time.

**Tightest margins**
- The end: the missile's nose touched the block ≈ **0.15 s** after Nib entered (178.25 → ≈ 178.41) and it blew up 0.27 s after. This was the owner's own 1.3-s wait on the
  edge, not a forced margin; entering on landing (176.96) would have left ≈ 1.5 s.
- In flight: ≈ **39 px** between the two boxes at 167.80 (centres 86 px apart), passing up and over it; next ≈ 43 px at 168.43.

### UNKNOWN

- **What kills.** No death was recorded. That the missile kills on contact, its kill shape, and whether its blast kills at a distance are assumptions (the other stages of L23 may settle the missile).
- Whether the missile explodes on the floor, the ledge or the cage walls: it never touched them. It ignores springs and blows up on the door block.
- Whether it has a time-out beyond 20.1 s, and whether a new one would be fired after it explodes mid-stage.
- Whether the cage walls are solid or deadly: Nib never touched them. Whether the door can be entered from above inside the cage (the walls reach the top of the screen): not tried.
- Exact button zones. Two presses came with Nib's box 5–8 px short of the drawn mound, the third inside the capture gap. Whether a press from the air counts is likely (B2) but not proven.
- The two 40-px gaps at the ends of the floor: never entered, presumably deadly.
- Springs never used: 271 and 1329 (y 329), 1329 (floor). They look like the others.
- Restart behaviour (what resets, checkpoint or not): no death, so never seen.
- Whether holding Jump changes a spring's height: presses were short and no difference was seen.

### Design notes

- A faithful copy needs: one spring type (fixed 180-px launch, trigger from any side, 0.2-s plate pop); one button type with an ordered chain (1.75-s delay to the next); one
  cage with three stops (240 → 191 → 142 → off screen, 150 px/s); one pure-pursuit missile (89 px/s, no turn limit, passes springs, explodes on the door block); a door without walls in mid-air.
- The first two cage steps change nothing useful for the player (the door stays closed at the sides): they are progress feedback.
- The stage's fake-outs are light: B2 and B3 come up where the floor looked empty, the last one on the spawn. The owner cleared it at the first try, so it may be easier than S4 (compare the attempts).
