# L12 (flight) — measured from `owner_rec2`

Source: recording `owner_rec2` (owner played on the phone, passive capture, no input injected). 15 448 frames, about 30 fps
(33.4 ms per frame), capture 560x252 for a 1600x720 screen. This file measures and corrects the qualitative notes in
`batch03_field_notes.md` § L12. Nothing here is a guess; anything the video cannot settle is marked **UNKNOWN**.

## 0. Method and units

- **cap px** is a capture pixel. **play px** is a play-area screen pixel: `play_x = cap_x*2.857 - 160`,
  `play_y = cap_y*2.857`. The play area is cap x 56..503 (play 0..1280) and cap y 0..252 (play 0..720). The top bar
  (cap y 0..16, play 0..48) is the ceiling or HUD.
- Masks: the HUD boxes (cap y < 32 at x < 118 and x > 425) and the buttons (cap y >= 210, play >= 600). Nib is hidden
  while he is inside a mask.
- **Input was read from the on-screen buttons.** A pressed button is drawn filled (L at cap (105,228), R at (185,228),
  Jump at (452,233)). This gives a real press log: 573 jump presses in L12. The owner almost never touched L or R
  while flying.
- Nib was tracked as the bounding box of near-black pixels, frame by frame. Stage geometry comes from connected
  brown components and column or row profiles. Tools (throwaway) are in the session scratchpad (`l12/`).
- Time is ms from `t0`. Times below are in seconds of the recording.
- Death count: "TAP TO RETRY" screens. Clears: Nib vanishing on the door with no debris.

## A. Flight model

### A1. Nib size

| pose | cap px (w x h) | play px | note |
|---|---|---|---|
| standing | 5 x 14 | 14 x 40 | for example 152.0 s, x93-97 y154-167 |
| flying (wings pose) | 9 x 10-11 | 26 x 29-31 | used in every flight frame |

Reference scale: **1 Nib height (standing) = 14 cap px = 40 play px.** Our collider is 24x36 units, so the scale is
about 0.9 unit per ref play px (36/40).

### A2. Horizontal motion: automatic, constant, reversible

| quantity | cap px/s | play px/s | Nib heights/s | frames used |
|---|---|---|---|---|
| ground walk (R held) | 68-70 | 194-200 | 4.9 | 24.73-25.13 s |
| flight, any stage before the S3 trap | **68** (median of 263 flap segments, 10-90 % 62-69) | **194** | 4.9 | fit.py over all clean flaps |

- **No input is needed to move in the air.** The first flap from standing starts the run in the facing direction:
  right in S1, S2, S4 and S5, left in S3. Example: 166.11 s, the jump press only, then x +2.3 cap px per frame.
- The speed stays the same after the jump button is released and holds no L or R. In 5 075 tracked air-frame pairs of
  S2 to S5, only 57 had L or R pressed.
- On the ground, holding L or R walks. Releasing in the air keeps the speed (25.16 s).
  **UNKNOWN:** whether Nib stops on the ground when the button is released. Every ground walk in the recording ended
  by falling off the ledge.
- **UNKNOWN:** whether L or R can change direction in the air. The few L presses in flight (189.55, 366.85, 371.09,
  373.99 s) were all made while Nib already moved or pushed left.
- Both L and R held while standing gives no movement (122-125 s).
- Direction reversal ("turnaround") is covered in A5.

### A3. Flap (jump button)

- **The impulse is on the press, not the hold.** Holding Jump for 28 frames (147.02 s) or 19 frames (228.57 s) gives
  one flap, then a normal fall. There is no hover.
- The flap **sets** the vertical speed; it does not add to it. The apex rise is the same whatever the speed before:
  19-21 cap px for falls up to 30 cap px per frame (apex.py).
- Flaps are **unlimited**: 85 flaps in the S5 clear life, 43 in the S2 clear life, 17 in the S1 clear life.
- No cooldown is visible down to the shortest press gap in the data, 4 frames (133 ms). Presses 4-5 frames apart
  still give a fresh upward impulse. **UNKNOWN:** a cooldown under 133 ms, because the owner's taps last 3 frames.
- A ground jump (feet 167 → apex 143, 24 cap px = 69 play px, apex about 0.23 s) is close to an air flap
  (18-21 cap px). **UNKNOWN:** whether the 3 px are a separate value or a pose offset.

### A4. Gravity, flap speed, fall speed: two regimes

Parabola fits on the frames after each press. Only clean segments of 10 frames or more, with no other press, were
used.

| regime | g (cap px/s²) | g (play px/s²) | flap v0 (cap/s) | flap v0 (play/s) | apex | max fall |
|---|---|---|---|---|---|---|
| **fresh** (life start, until the first bumper turnaround) | **1044** (IQR 1029-1055, n=109) | **≈ 2980** | **-198** (IQR -212..-192) | **≈ -566** | 21 cap = 60 play (1.5 Nib) in ≈ 0.17-0.20 s | **not capped** within the data: 17-18 cap px per frame (≈ 520 cap/s ≈ 1 490 play/s) reached in long falls (177.7, 181.4, 336.9, 351.7 s). Real terminal speed **UNKNOWN** |
| **after the first bumper turnaround of the life** | **823** (IQR 811-843, n=133) | **≈ 2350** | **-173** (IQR -181..-166) | **≈ -494** | 19 cap = 54 play | **capped at 6-7 cap px per frame** (≈ 180-210 cap/s ≈ 515-600 play/s). Plateaus 7,7,7,7: 189.3, 219.8, 475.6, 513.4, 525.1 s. Plateaus 6,6,6,6 in S4: 369.3, 370.8, 374.9 s |

- The switch: in every S2, S4 and S5 life the falls are uncapped before the first turnaround at a bumper (A5) and
  capped after it. Same x, same direction, only the history differs: for example 500.5 s (uncapped, x≈271, going
  right) and 523.1 s (capped, x≈273, going right).
- In S1, the ground turnaround at the left wall (30.5 s) did **not** switch it: the fall that follows is uncapped.
- **UNKNOWN:** the true cause (a punch by a bumper? a mode change?) and whether the cap is 6 or 7 per stage.
  This is the most important item to verify (§C).

### A5. Turnaround (horizontal direction reversal)

Measured reversal lines (Nib's leading edge, cap px):

| where | x where Nib turns | nearest visible terrain | gap |
|---|---|---|---|
| S2 right, at the stubbed block | x1 = 390-391 (7 times) | block face 404-406, stub tip 400 | 9-10 px past the stub tip, 15 px past the face |
| S2 left, at the wall stub (below the ledge) | x0 = 85 (3 times) | wall face 69, stub tip 76 | 9 / 16 |
| S5 right | x1 = 474-475 (5 times) | blocks 484-490 (stub tip 484) | ≈ 9-10 / 15 |
| S5 left | x0 = 83-89 (2 times) | blocks 69-75 | ≈ 9-14 |
| S3 left stub | x0 = 75-84 (2 times) | stub tip 75 | 0-9 |
| S5 ceiling stub (from below) | Nib top 32, Nib x 390-399 | stub x392-402 y17-22 | 10 vertically |
| S1 left wall, walking on the ledge | x0 = 89 (5 times) | wall face 69 (no stub drawn) | 20 |
| S4 right, the door ledge | x1 = 474 | ledge face 473 | contact |

- **S4 pillars do not turn Nib.** He presses against them (x1 239 against face 238, x0 355 against 354) and slides
  up or down while flapping. When the gap clears, he continues in the same direction. There are 6-59 "stuck" frames
  per pillar (rev.py).
- A **retracted** stub does not turn Nib. At 227.1 s Nib passed x 391 at y138-148, 5 px under the spent B2 block.
- In S1, S2, S4 and S5 there is **no side wall**: leaving the room through the left or right edge (x 56 or x 503)
  kills. Deaths at 161.35, 193.9, 206.8, 228.7, 250.7, 341.6, 480.3 and 494.2 s.
- **UNKNOWN:** the turnaround's true shape. Hypothesis 1: armed stubs are bumpers whose punch (≈ 9-10 cap px reach
  from the tip, ≈ ±15 px vertical tolerance) happens between captured frames. Hypothesis 2: side terrain has a
  collision margin. The S1 left wall turns Nib at 20 px with no stub drawn, which fits neither cleanly.

## B. Stages

### S1 · single flight across, rising door ledge · 20 deaths · cleared 171.56 s

| object | cap | play |
|---|---|---|
| left wall | x56-69 full height | x0-40 |
| start ledge (spawn x93-97, feet 167) | x56-102 y168-184 | x0-134 y480-529 |
| door ledge, start | x440-489 y168-184 | x1097-1240 y480-529 |
| door, start | x458-470 y151-167 | x1149-1186 y431-480 |
| door ledge, raised | x440-489 y118-134 | x1097-1240 y337-386 |

No floor and no right wall (gap x490-503 right of the ledge, then the room edge).

| trap | trigger | timing / speed | size |
|---|---|---|---|
| **Door ledge rises** (ledge and door together) | Nib's left edge reaches **x0 = 401 cap** (right edge 409, ≈ play 986-1009), 31 cap px before the ledge. Same both times (159.93 s with Nib at y131-141; 170.66 s at y112-122). **UNKNOWN:** whether a low approach (below y 150) triggers it too | 5 frames, 11/11/11/11/6 px per frame (≈ 330 cap/s ≈ 940 play/s), done in 0.17 s. Stays up | **50 cap = 143 play px up** (field notes said "≈ 50 px": that is cap px) |
| left wall turnaround | walking left on the ledge (L held) | Nib turns at x0 89 and walks right off the ledge | — |

- Deaths: 0-24.7 s idle. Then 10 deaths at 25.3-53.5 s: walk or jump off the ledge, fall out of the bottom. Several
  came after pressing L: Nib turns at the wall and walks right off the ledge.
- A non-game screen (ad) runs from 56.8 to 105.8 s.
- 9 more falls at 109.1-153.2 s.
- 161.35 s: flew over the raised ledge and died at the **right room edge** at y115-125. It was not a fall.
- Clear: 166.11 s takeoff, 17 flaps, the ledge rises at 170.66 s, Nib overlaps the door in the air at 171.56 s
  (x462-471 y93-103 vs the door y101-117). **The door is entered on overlap while flying.**

### S2 · drop to the door below the pillar · 7 deaths · cleared 270.52 s

| object | cap | play |
|---|---|---|
| pillar (spawn on top, x94-98 feet 49) | x87-102 y50-117 | x89-134 y143-337 |
| door ledge | x56-102 y118-133 | x0-134 y337-383 |
| door (left of the pillar, open to the left edge) | x72-84 y102-117 | x46-83 y291-337 |
| left wall below the ledge | x56-69 y134-184 | x0-40 y383-529 |
| left wall stub | x70-76 y159-165 | x40-60 y454-474 |
| B1 / B2 / B3 (right) | x406-422 y67-83 / y118-133 / y168-184 | x1000-1049 y191-240 / 337-383 / 480-529 |
| stub, as drawn when armed | 4-6 px out of the face (tip 400) | ≈ 17 play px |

Nothing above the ledge on the left (room edge). No floor.

**What blocks the straight drop:** the pillar itself, which stands right of the door from y50 to the ledge. The door
can only be reached from above and right once the pillar is gone. To the left of the door there is the room edge
(death).

Trap chain. The same in each of the 3 long lives (214.4, 233.2, 253.3 s):

| # | trigger | effect | timing |
|---|---|---|---|
| 1 | spawn | **B2 stub armed** | — |
| 2 | Nib flying right reaches x1 ≈ 390 (any height seen: y73-143) | **Nib turns left**; B2 stub retracts (spent) | 189.05, 201.9, 218.4, 237.2, 257.3 s |
| 3 | Nib flying left, below the ledge, reaches x0 ≈ 85 (y138-169) | **Nib turns right**. **Pillar retracts upward**: 3-4 px per frame, ≈ 105 cap/s ≈ 300 play/s, gone in 0.82 s. **B3 stub armed** | 222.70, 241.54, 261.60 s |
| 4 | Nib flying right reaches **x1 ≈ 373-374** (3/3, any height y79-137) | **B3 slides right off screen**: ≈ 89-95 cap/s ≈ 255-270 play/s, gone in 1.1 s. **B1 stub armed** at the same frame | 226.80, 245.64, 265.79 s |
| 5 | Nib at B1's level reaches x1 ≈ 391 | Nib turns left; B1 stub retracts | 245.9, 266.1 s |
| 6 | fly left above the ledge, over the pillar's old place, and descend onto the door | door entered on overlap | 270.52 s |

- Lure: in step 4, Nib flying low follows B3 to the right edge and dies (228.74 s).
- Other deaths: 178.3 and 182.0 s, falls from the pillar. 193.9 and 206.8 s, flew left above the ledge, out of the
  left edge, before the pillar was gone. 212.0 s, fall. 250.7 s, flew over the door, out of the left edge (y61-71;
  the door top is 102).
- **Note (2026-12-17, C4 / D16, owner-approved):** the step-2 height range "y73-143" mixed B1 and B2 turns (B1's
  turn at step 5 was counted with B2's). B2's stub turns only a flyer at B2's own height; the draft (012·2) now uses
  that narrow band (feet y 330-396 play) and a flyer between B1 and B2 leaves the room.
- **Correction:** the blocks do not visibly "punch out". Only the stub nub (4-6 px) changes. Nib turns 9-10 px
  before the stub tip. The bottom block **runs away** instead of punching.

### S3 · closing spikes · 3 deaths · cleared 328.43 s

| object | cap | play |
|---|---|---|
| ceiling spikes, tips at start | y ≤ 36 | ≤ 103 |
| floor spikes, tips at start | y ≥ 215 | ≥ 614 |
| start block (spawn x409-417, feet 133) | x406-455 y134-150 | x1000-1143 y383-431 |
| door, on the block | x425-436 y118-133 | x1054-1089 y337-383 |
| left wall stub (the only thing on the left) | x56-75 y118-133 | x0-57 y337-383 |

No side walls; the left edge kills (289.5 s, y137-147, under the stub).

| trap | trigger | timing / speed | result |
|---|---|---|---|
| **start block shrinks** | Nib leaves it at takeoff: 284.39, 291.14, 311.76, 314.22 s. It does not shrink while Nib stands (282.3-284.3 s) | 1 px per side every 2 frames (≈ 15 cap/s ≈ 43 play/s per side), 1.45 s | x406-455 → **pedestal x423-438** under the door (play 1049-1094). It does not drop |
| **ceiling and floor close** | Nib turned at the left stub (296.12 s, Nib y109-126; 319.06 s, y120-130) | **≈ 6.5 cap px/s each** (≈ 18.6 play px/s): 64 px in 9.93 s. Linear, no acceleration | gap 177 → 49 cap at 306.0 s. At the door entry (328.4 s): ceiling 97 / floor 154 = **57 cap = 163 play px**. Extrapolated full close ≈ 13.6 s after the trigger (not observed) |
| **door and pedestal slide right** | **6.9 s after the stub turnaround** (303.00 and 325.96 s; Nib x differed: 382 vs 392) | 17 cap px in 1.47 s (≈ 11.6 cap/s ≈ 33 play/s) | door x442-453 (play 1103-1137), pedestal x440-455 |
| **Nib slows** after the stub turnaround | the same trigger | flight speed 68 → ≈ 25 cap/s within ≈ 3-4 s (both lives); flaps look weaker (median rise 4-11 cap) | **UNKNOWN** mechanism |

- Deaths: 289.5 s, flew under the stub, out of the left edge. 306.11 s, at the pedestal's left face (x432-440
  y131-142) with the floor tips at 150, probably the floor spikes (not certain). 312.23 s, no flap after leaving the
  block, fell onto the floor spikes (y212).
- Clear: 328.43 s, Nib overlapped the moved door from the left in the air.
- **UNKNOWN:** whether the door is enterable **before** the stub is touched. Nib never overlapped the door before
  the trigger. The stub is proven to be the trigger for the closing and for the door slide. That it is a door switch
  is not proven.
- **Correction:** the closing started at 296.1 s, not about 300 s, and is triggered, not timed from spawn. The block
  does not drop; it shrinks to a pedestal.

### S4 · pillar slalom, wrapping door, teeth · 2 deaths · cleared 375.94 s

| object | cap | play |
|---|---|---|
| left wall (above the start ledge) | x56-69 y17-116 | x0-40 y49-334 |
| start ledge (spawn x74-80, feet 133) | x56-86, top 134 | x0-89, top 383 |
| right ledge | x473-503 y134-150 | x1191-1280 y383-431 |
| door, start | x475-487 y120-133 | x1197-1234 y343-383 |
| door after the jump | x72-84 y120-133 (on the start ledge) | x46-83 y343-383 |

Pillars hang from the ceiling (y17) and stand on the bottom. Each is 15-16 cap wide.

| pillar | cap x | play x | free gap cap y | play y |
|---|---|---|---|---|
| P1 | 137-153 | 231-280 | 101-134 | 289-386 |
| P2 | 188-203 | 377-423 | 117-150 | 334-431 |
| P3 | 238-254 | 520-569 | 67-100 | 191-289 |
| P4 | 289-304 | 666-711 | 168-201 | 480-577 |
| P5 | 339-354 | 809-854 | 101-134 | 289-386 |
| P6 | 389-405 | 951-1000 | 117-150 | 334-431 |
| P7 | 440-455 | 1097-1143 | 117-150 | 334-431 |

| trap | trigger | timing / speed | size |
|---|---|---|---|
| **door wraps to the start** | Nib at **x381-390, pushing on P6's left face** (3/3 lives: 339.83, 354.64, 365.31 s). **UNKNOWN:** an x line or touching P6 | the door slides right ≈ 10 cap px per frame (≈ 300 cap/s ≈ 860 play/s), leaves the right edge, re-enters from the left edge and stops at x72-84. 0.34 s in all | — |
| **teeth on pillar right faces** | about 0.1 s after Nib turns at the right ledge (356.30 s after the turn at 356.2; 366.75 after 366.7). Life 1 never turned (flew out above the ledge) and got no teeth | appear within 1-2 frames; no growth animation seen at 30 fps | 7 teeth, each 5 x 16-17 cap (14 x 46-49 play), **all on right faces**: P1 y67-83 and y151-167; P2 y168-184; P3 y34-49; P5 y67-83; P6 y84-100 and y168-184 |

- Deaths: 341.63 s, went on right after the door left, flew above the right ledge, out of the right edge.
  357.04 s, flying left at x412-420 y162-172, into the P6 bottom tooth (x406-410 y168-184).
- Clear: back left through the gaps, pushing on the toothless faces. Door overlap at 375.94 s.

### S5 · bumper chain opens the door · 2 deaths · cleared 529.67 s

| object | cap | play |
|---|---|---|
| door (enclosed) | x56-67 y36-49 | x0-34 y103-143 |
| door block | x56-86 y17-66 | x0-89 y49-191 |
| cover (part of that block, right of the door) | x70-86 y17-66 | x40-89 y49-191 |
| L1 | x56-69 y101-116 | x0-40 y289-334 |
| L2 | x56-69 y151-167 | x0-40 y431-480 |
| L3, spawn (Nib x59-63, feet 201) | x56-69 y202+ | x0-40 y577+ |
| R1 | x490-503 y67-83 | x1240-1280 y191-240 |
| R2 | x490-503 y118-133 | x1240-1280 y337-383 |
| R3, stub armed at spawn | x484(488)-503 y168-184 | x1234-1280 y480-529 |
| ceiling stub (appears late) | x392-402 y17-22 | x960-991 y49-66 |

No floor. The left and right edges kill (gaps between the blocks).

**Door opening condition: established.** The door is fully enclosed by brown until the cover retracts. The cover
starts retracting in the **same frame (524.79 s) as the ceiling-stub turnaround**. No timer fits: the clear life had
been flying for 27.6 s. The chain of the clear life (497.2-529.7 s), with every visual change listed:

| t (s) | Nib (cap) | change |
|---|---|---|
| 503.39 | x467-475 y177-188, going right | turns at R3; R3 stub retracts (484→488); **L2 stub armed** (69→75) |
| 508.27-508.40 | x136-144 y136-146, going left | **L2 slides up 16 cap** (y151-167 → 135-150) in 0.13 s |
| 509.00 | x84-93 y137-147 | turns at L2; L2 stub retracts; **R1 stub armed** (490→484) |
| 513.38-513.71 | x382-391 y40-50, going right, high | **R1 slides up 16 cap** (y67-83 → 51-66); **R2 stub armed** (y118-133) |
| 514.62 | x467-475 y125-136 | turns at R2; R2 stub retracts; **L1 stub armed** (y101-116) |
| 520.23-520.28 | x83-94 y108-123 | turns at L1; L1 stub retracts; **R1 stub armed** (y51-66) |
| 523.65-523.82 | x314-322 y86-96, going right | **R1 slides out of the right edge** (0.17 s) and **a ceiling stub appears** at x392-402 y17-22 |
| 524.76-524.79 | x389-399 y32-44, rising under the stub | turns at the ceiling stub; the stub retracts (to y17-18); **the door cover x70-86 y17-66 starts retracting upward** |
| 524.79-525.82 | — | the cover retracts at ≈ 48 cap/s (≈ 137 play/s), 50 px in 1.03 s. The door is open on its right side (remaining block x56-69 y34-66) |
| 529.67 | x68-76 y36-47 | door entered on overlap, flying left |

- Deaths: 480.34 and 494.16 s. Both lives turned at R3 (474.3 / 487.9 s) and triggered L2's slide (479.11 / 492.91 s,
  Nib at x137-145). Then Nib flew left into the gap between L1 and the raised L2 (y111-133) and out of the left edge.
- The L2 slide happens at Nib x0 ≈ 136-137 going left (3/3). It is a fixed +16 up, whatever Nib's height (Nib was at
  y154-165 twice and y136-146 once).
- **UNKNOWN:** the exact triggers of the R1 slide-up (513.38 s) and of the R1 run-away with the ceiling stub
  (523.65 s): an x line (≈ x1 391 / ≈ x1 322), or the time since the previous turn (4.4 s / 3.4 s). Each was seen
  only once.
- **UNKNOWN:** whether the order matters (for example, the door opening if Nib reaches the ceiling stub some other
  way). The stub was only seen after the R1 run-away.

## C. To check with the owner on the phone (short)

1. **Fall cap and lower gravity after the first turnaround** (A4). Fly in S2 without touching B2 for 10 s and watch
   a long fall, then the same after a B2 turn. Is the switch on the first bumper turn, or something else?
2. **Turnaround shape** (A5). In S2, approach B2 at its level and at 10-15 px above and below it. In S4, push a
   pillar: confirm that pillars never turn Nib. In S1, walk left: confirm the turn 20 px from the wall.
3. L or R pressed **in the air**: does it change direction? On the ground, does releasing it stop Nib?
4. S1: does the ledge rise if Nib approaches **low** (below the ledge top)? Is the trigger x0 = 401 cap (play ≈ 986)?
5. S3: try to enter the door **before** touching the stub (fly right from the spawn into the door). Also measure the
   slow-down after the stub (is it the trap or the owner's tapping?).
6. S4: does the door wrap when Nib passes P6 through the gap without touching it?
7. S5: repeat the chain and see whether R1's run-away and the ceiling stub depend on Nib's x (≈ 322) or on time.
   Try to reach the ceiling-stub spot before the chain is done.
8. Death counter: the recording shows 34 "TAP TO RETRY" screens in L12 (S1 20, S2 7, S3 3, S4 2, S5 2). The
   map counter reading 348 → 372 (24) does not match; please re-read the counter.

## D. Corrections to `batch03_field_notes.md` § L12

- Verb: Nib does not "drift with left/right". He flies at a fixed 68 cap/s (194 play/s) in the facing direction and
  turns at bumpers. Only Jump is used in flight. Holding Jump does not hover; each press is one impulse that sets the
  vertical speed.
- S1: about 20 deaths, not about 9. The ad runs from 56.8 to 105.8 s. The ledge rise is 50 **cap** px (143 play px)
  in 0.17 s at Nib x0 401. The 161 s death was at the right room edge after flying over the ledge, not a fall off the
  far side.
- S2: the blocks do not visibly punch. The stub nubs turn Nib around, and the bottom block runs away to the right.
  The straight drop is blocked by the pillar, which retracts up after the left-wall turnaround.
- S3: the start block shrinks to a pedestal; it does not drop. The closing starts on the left-stub turnaround
  (296.1 / 319.1 s) at 6.5 cap/s each side, not about 300 s on a timer. The door and pedestal slide 17 cap right
  6.9 s later. "The door does not let you in" is UNKNOWN: it was never tried.
- S4: the door wraps at 339.8 s (not 342 s), triggered at P6. The teeth appear about 0.1 s after the turnaround at
  the right ledge, on 7 right faces.
- S5: 2 deaths, not about 4. The trigger is now identified: the ceiling-stub turnaround at the end of a bumper chain
  (table above).
