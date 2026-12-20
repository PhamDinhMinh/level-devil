# Reference L24 — measured notes (Batch 05, owner's play, passive recording)

Status: **5 / 5 stages measured** (recording 2026-12-20 19:10–19:21; the owner played and cleared all five, Claude recorded
passively). The lead checked key events of every stage on the frames ("Cross-check" below).
Captures: `~/qaplay-runs/batch05/b05_l23_c03–c05` on the home Mac only (not in git). **The chunk names say `l23` because the
recorder ran on from L23; their content is L24.** "c03", "c04", "c05" below mean these chunks. These notes are meant to be
enough without the video. Scripts named in the stage sections sat in a session scratch folder and may be gone.

## Level summary: "Jumping" (the map's sign; reference Part 2, door 8)

One idea, five rules: **the jump is out of the player's hands.** In S1–S4 Nib jumps by himself (the Jump button did nothing wherever it was pressed) and the
stage changes how high or how often; in S5 the button works, but there is only one huge jump.

| Stage | Idea | Nib's jump | Attempts | Deaths | R-IDs |
|---|---|---|---|---|---|
| S1 | Caps under hanging columns turn into spikes; the fourth cap is a head button that closes the pit before the door | 209 px, period 1.00 s | 8 | 7 | R24-1-1…8 |
| S2 | Five ceiling buttons, each makes the next bounce higher; the last one drops the floor | 48 → 534 px, period 0.50 → 1.64 s | 2 | 1 | R24-2-1…8 |
| S3 | Floor buttons make the bounce lower, to fit under a spiked stair ceiling; button 6 stops it and two spikes come; a new button brings it back | 468 → 225 px, none, then growing | 8 | 7 | R24-3-1…12 |
| S4 | A shaft of platforms, a spiked ceiling coming down, a row that slides its gap away | normal walk; a 57-px jump every 1.25 s | 5 | 4 | R24-4-1…8 |
| S5 | Jump works again but flies out of the top unless a ceiling block stops the head; one block slides in to help, one is a ghost, one floor opens, one shrinks | on the button only, ≈ 12 cells (≈ 390 px up to the blocks) | 18 | 17 | R24-5-1…9 |

Total: 41 attempts, 36 deaths, 5 clears, 45 R-IDs. The game's own death counter agrees: 783 on the map before, 819 after (36).

**The owner's remark** (after playing, 2026-12-20): "Ở S2 L24 tôi nhận ra là gần như nút nhảy (nhảy bị vô hiệu hóa, click cũng ko có tác dụng thì phải,
tương tự S1, tương tự S3)" (the Jump button seems disabled in S2, and the same in S1 and S3). Checked press by press (the on-screen button lights up while held):

| Stage | Jump presses seen | Effect |
|---|---|---|
| S1 | 0 | UNKNOWN (never pressed); Nib bounces without input |
| S2 | 13 (with 1 or 2 buttons pressed) | none |
| S3 | 8 (6 while walking after button 6) | none |
| S4 | 13 (8 began on a platform) | none |
| S5 | 56 on the floor, 10 in the air or while dead | **works**: 56 of 56 floor presses jump in the same frame; never a jump without a press |

**Movement:** Left / Right and gravity are Part 1's (≈ 242–245 px/s on the floor and in the air, gravity ≈ 2350 px/s², fall speed
capped at 600 px/s; S5's take-off is ≈ 1650–1700 px/s). This is a stage rule on top of normal movement, not L21's cell movement, so owner's option A (cell
movement in Level 021 only) is unaffected. **For our Level 024:** P-S2 for walking, plus a new "auto-jump" control rule for S1–S4 (Jump disabled; height and
period set by the stage or by buttons) and a stage jump height for S5. Engine work, not designed yet.

## Method and units

Same frame of reference as L20–L23: screen px of the 1600 × 720 landscape capture, capture scale 0.35 (one capture px =
2.86 screen px: positions ± 3 px), ≈ 33 ms between samples.

| Chunk | Time (s) | Screen |
|---|---|---|
| c03 | 0–25 | maps, transitions |
| c03 | 26.0–79.3 | **S1**, then an ad (81–126) |
| c03 | 128.4–181.4 | **S2** |
| c03, c04 | c03 184.8 – c04 18.2 | **S3**, then an ad (≈ 19–76) |
| c04 | 77.8–159.8 | **S4**, then an ad (≈ 161–217) |
| c04, c05 | c04 ≈ 225 – c05 ≈ 118 | **S5**, then an ad |
| c05 | 179–240 | map, death counter 819, next door open |

## Cross-check by the lead (frames read)

- S1: 34.2–34.6 (cap turns to spikes), 40.1–40.7 (pit opens), 57.9–58.9 (bounce with no button held), 77.8–78.4 (cap 4 hit, pit closes): confirmed.
- S2: 154.3–155.4 and 175.8–176.1 (last button, floor falls, posts stay), 162.5–163.4 (Jump held through a landing, same bounce): confirmed.
- S3: c03 236.1–236.6 (Jump lit, Nib stays on the floor), c03 207.7–208.1 (spike kills), c04 12.7–15.0 (button 6, spikes, new button, spikes gone): confirmed.
- S4: 80.8–81.5 (Jump lit twice, Nib stays until the clock), 94.3–95.2 and 151.8–152.5 (row 7 slides), 112.2–112.5 (jump into the spikes),
  145.2–145.6 (ceiling appears), 159.3–159.9 (door): confirmed.
- S5: 34.5–34.6 (Nib inside the ghost block), 40.3–40.8 (jump from x 573, no slide, out of the top), 107.0–107.4 (block slides in), 109.7–111.5 (floor opens
  and shuts), 115.2–115.7 (floor piece shrinks), 118.2–118.5 (door): confirmed.

---

## S1 (Nib bounces by himself under four hanging columns; three of them grow spikes as he comes near, the cap of the fourth is a head button that closes the pit before the door) — cleared by the owner (recording `b05_l23_c03`)

Owner's play, recorded passively. The chunk is named l23 but this is **L24**. Times are c03 s or ms. Window: purple transition until
≈ 25.82–25.86, Nib first seen at the spawn **25.96**, Nib gone into the door at **79.325**, door gone by 80.02, ad from 81.02.
**8 attempts, 7 deaths, clear.** First spawn to clear 53.4 s; clearing attempt 71.72 → 79.33 = 7.6 s.
Sampling: every recorded frame (≈ 33 ms), boxes from pixel classes, ± 3 px. Frames missing: 37.40–37.60 (a3, in the air, harmless);
53.91–54.23 and 70.57–70.88 (both while Nib was dead).
Nib: 14 × 40 standing, 26–29 × 31–34 in the air. "centre" = middle of his box. Screen px, 1600 × 720.

**Layout at rest** (every life starts like this)

| Element | x | y | Notes |
|---|---|---|---|
| Play area | 160–1440 | | no side walls; the left edge is open and deadly (R24-1-8), the right edge was not tested |
| Floor | 160–1440 | top 480, solid to the bottom | flat; the pit opens at 1063–1257 (R24-1-5) |
| Column 1 / 2 / 3 / 4 | 440–489 / 680–729 / 920–969 / 1160–1209 | 0–240 | 49 wide, 240 apart, solid from below and from the side |
| Cap under each column | 451–477 / 691–717 / 931–957 / 1171–1197 | 240–257 | flat block, 26 wide, small steps at both sides (33 wide at the root). All four look the same |
| Spikes (after the change) | whole column width, three teeth | 240–254 | teeth centred ≈ 447, 463, 480 under column 1; same under 2 and 3 |
| Door | 1303–1351 | 431–480 | on the floor |
| Spawn | centre 273 | feet 480 | |

Colours: air (228, 171, 72), terrain / columns / caps / spikes all (40, 75, 140), side bands (182, 137, 58), door inside (200, 200, 200),
Nib black. A held button fills with (254, 184, 84).

```
y 0        ||        ||        ||        ||
y 240      ||        ||        ||        ||          columns 440-489, 680-729, 920-969, 1160-1209
y 257      cap       cap       cap      BUTTON       caps 1-3 become spikes; cap 4 is pressed by the head
y 231  - - - - - top of Nib's head at the apex: 9 px ABOVE the column bottoms - - - -
y 431                                           [DOOR]
y 480  ==N==================================|....pit....|=======     pit 1063-1257, opens left to right
x     273  440-489   680-729   920-969   1063 1160 1257 1303-1351
```

### Rules

| R-ID | What | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| R24-1-1 | **Automatic bounce** (movement rule) | always, from 0.10 s after the spawn; no input | Full bounce: feet rise **209–210 px** in **0.42 s**, fall back in 0.48 s, **0.90 s** in the air, then ≈ 0.10 s on the floor. Period **1.00 s**. Full numbers below | 42 lift-offs in 8 lives, none skipped |
| R24-1-2 | **Air control** | Left / Right held | **≈ 243 px/s** (234–251) both ways, the same on the floor and in the air. Reaches speed within ≈ 1 frame; after release he slides 14–20 px (≈ 0.1 s). A bounce with Right held covers ≈ 243 px, about one column spacing (240) | all lives |
| R24-1-3 | **Cap turns into spikes** (columns 1, 2, 3; kills) | Nib's centre passes **58 px left of the column's left edge**: x ≈ **382 / 622 / 862** (± 4). Position only: it fires at any height, rising, falling or on the floor. No measurable delay (≤ 1 frame) | The cap slides up into the column (flush at + 0.07 s), three teeth come out (first seen + 0.10 s), full length (y 254) at **+ 0.17 s**. Stays for the rest of the life, resets at the respawn. Each column on its own | column 1: 7 of 7 passes (27.96, 34.26, 43.12, 49.87, 55.33, 64.09, 72.22); column 2: 6 of 6 (35.90, 44.49, 51.14, 57.54, 65.76, 73.78); column 3: 4 of 4 (38.17, 46.79, 67.79, 76.08) |
| R24-1-4 | **Columns are solid** | Nib's body against a column | From the side: he stops against it (a6 60.41–60.44 and a7 69.06–69.10, his upper body above y 240), then slips under the edge into the spikes as he falls. From below: see R24-1-7 | 2 side contacts (a6, a7) |
| R24-1-5 | **Pit before the door** (kills) | Nib's centre passes x ≈ **1124** (± 4), in the air both times | A hole opens at once at x 1063 and its right edge runs right at **600 px/s**; full width 1063–1257 (194 px) after ≈ 0.32 s. The left edge does not move. It goes through the whole floor; Nib falls out of the bottom and dies | 2 of 2: 40.13 (a3), 77.81 (a8) |
| R24-1-6 | **Cap 4 is a button** (closes the pit) | Nib's head reaches cap 4 from below. It does **not** turn into spikes when he passes x 1102 (= the R24-1-3 distance) in a3 and a8 | The cap is pushed in from y 257 to 246 and stays in. ≈ **0.14 s** later the pit's right edge runs back left at **600 px/s** until the floor is whole again | 1 of 1: pressed 77.92, pit turns ≈ 78.06 at width ≈ 155 px, closed 78.32 (a8) |
| R24-1-7 | **Head bump shortens the bounce** | Nib's head hits a column bottom or the pressed cap | He is stopped at head y 243 (12 px below the normal apex), falls at once: 0.78 s in the air, next lift-off **0.80 s** after the last one instead of 1.00 | a8: 74.15 (corner of column 2), 77.95 (cap 4) |
| R24-1-8 | **Open left edge** (kills) | Nib pushed past x 160 | He bursts at the edge. Standing in the air with his box exactly at 160 was still safe | a2 31.92 |

**Bounce numbers.** Lift-off speed ≈ **990 px/s** up, gravity ≈ **2350 px/s²** (2300–2400, rise and fall the same within the error), fall speed
capped at **600 px/s** (20 px per frame; reached ≈ 0.25 s after the apex). Feet 480 → 271 at the apex, head 440 → 231. Head above y 257
(the height where a column can be touched) for ≈ 0.30 s of every 1.00 s; the other 0.70 s he fits under the columns.
The height is the same in every full bounce: standing still or moving, first bounce or later, after a full fall or after a shortened one
(apex 229.9–230.5 in the fits). Only one floor level exists, so dependence on fall height or on floor type is UNKNOWN.

**Lift-off clock (inference).** Intervals between lift-offs: 1.00 s normally (30 of 34 intervals, 0.98–1.01), **0.90** twice (46.76 → 47.66,
66.71 → 67.61: that fall ended ≈ 0.02 s earlier), **0.80** twice (after the head bumps). Always a multiple of 0.10 s. This fits "a jump is fired every
0.10 s and works only if he is on the floor"; a fixed contact time does not fit (contact ≈ 0.10 s normally, ≈ 0.02 s in those four cases).

### The Jump button

**Jump was never pressed in S1.** The Jump triangle is never filled in any frame from 25.9 to 81.0 s (three points inside it checked on every frame);
Right is seen filled 46 times and Left 4 times with the same test. Left and Right work.
So S1 shows that Nib bounces **without** Jump, but it cannot show whether a press would do anything: **UNKNOWN, 0 presses**.
The owner's remark must be tested on S2 / S3. (A tap shorter than one frame, or one beside the drawn triangle, would not be seen.)
Screen positions: Left ≈ 310, Right ≈ 540, Jump ≈ 1293, all y ≈ 655.

### Attempts (death time = first frame in which Nib is gone)

| Attempt | Nib at spawn | Death | Cause | Last box |
|---|---|---|---|---|
| a1 | 25.96 | **28.36** | Rose into the spikes of column 1 (R24-1-3) | 426–451, y 260–291, rising |
| a2 | 29.88 | **31.92** | Drifted left and went off the left edge (R24-1-8); the spikes never fired | 160–186, y ≈ 440 |
| a3 | 33.83 | **41.24** | Passed columns 1–3, pit opened, turned back left at 40.34 and fell in (R24-1-5); cap 4 not touched | 1063–1089, y 691–720 |
| a4 | 42.65 | **47.96** | Rose into the spikes of column 3 | 931–957, y 260–291, rising |
| a5 | 49.40 | **52.81** | Rose into the spikes of column 2 | 711–737, y 260–291, rising |
| a6 | 54.83 | **60.48** | Waited three bounces at x 624, then came at column 2 near the apex: stopped by its side, slid into the spikes | 660–689, y 243–274, falling |
| a7 | 63.62 | **69.16** | The same at column 3 | 900–929, y 243–274, falling |
| a8 | 71.72 | **cleared 79.33** | | 1320–1346, y 411–443, above the door |

By cause: spikes 5 (column 1: a1; column 2: a5, a6; column 3: a4, a7), pit 1 (a3), open edge 1 (a2). Nib is back ≈ 1.4–3.1 s after a death with everything reset.
"Skip >>" is shown from 49.10, after the 4th death; not used.

### Solution (owner, a8)

Cross each column on the low part of a bounce: fall in front of it, touch the floor, pass under it while rising or falling low.

1. 71.79–72.43 Right through the first bounce; column 1 fires at 72.22 (centre 385). Falls just inside its left edge (centre 441).
2. 72.67–73.31 Right: passes under column 1 around the floor contact (lift-off 72.82). Stops at centre 607.
3. 73.71–73.94 Right: column 2 fires at 73.78, stops at centre 673. His head touches the left corner of column 2 (74.15) and he survives.
4. 74.65–75.21 Right: passes under column 2 just after lift-off (74.63), stops at centre 827. Waits one floor contact there (75.55–75.63).
5. 75.95–76.28 Right at the apex: column 3 fires at 76.08; comes down at centre 918, its left edge.
6. 76.55–77.15 Right: under column 3 just after lift-off (76.64), lands at centre 1076 (77.53).
7. **77.62–78.62 Right held.** Lift-off 77.64; pit opens 77.81 behind and below him; head presses cap 4 at **77.92**; the pit closes by 78.32;
   lands at **78.42**, centre 1275.
8. Lift-off 78.44, stops at centre 1333 above the door and drops into it: gone at **79.325**.

**Tightest margins.**
- 74.15–74.18 (step 3): head against the column's corner, box 660–686 overlapping column 2 by 6 px, the first tooth right beside his head. Not killed.
- 72.43 (step 1): head 6 px below the teeth of column 1 (260 against 254) with 6 px of overlap in x, already falling.
- Landing after the pit: floor whole again at 78.32, landing at 78.42 = **0.10 s**. He landed at box 1260–1289, 3 px right of the pit's full
  width (1257), so he might also have cleared an open pit on this path.

### Observation versus inference

- **Solid** (all passes, no counter-example): bounce height, speeds and period; spike triggers by position for columns 1–3 and their timing.
- **Two attempts:** the pit trigger and its speed (a3, a8, same within a frame).
- **One attempt only (a8):** cap 4 closes the pit. Supported by a3, where cap 4 was not touched and the pit stayed open until the respawn (> 1 s).
- **Inference:** the lift-off clock of 0.10 s; "cap 4 looks like the three traps, so the player avoids the one that must be hit".

**UNKNOWN**
- Does Jump do anything in S1? Never pressed.
- What cap 4 tests exactly. At 77.92 it was already pushed in with Nib's box at 1140–1166, y 254–286: 5 px left of the drawn cap. In a3 he came to box 1126–1151 at the apex: no press.
- Whether hitting a cap 1–3 before it changes would press it (impossible to see: the trigger always comes first).
- Whether the pit can be crossed without cap 4, and whether cap 4 pressed before the pit opens would stop it from opening.
- Does the pit trigger also fire with Nib on the floor? Both times he was in the air.
- Exact kill shape of the spikes. Last boxes before the five kills overlap the column by 9 px or more in x (9, 9, 11, 26, 26) with the head at 243–260. Survived with 6 px and the head at 243–260: a4 46.06 (right side of column 2), a5 50.07 and a8 72.43 (column 1), a8 74.15 (column 2).
- Do the spikes fire if Nib comes from the right? He never did. Right edge of the play area: not tested.

---

## S2 (Nib bounces by himself; five ceiling buttons each raise the bounce; the fifth drops the floor, leaving two posts) — cleared by the owner (recording `b05_l23_c03`, the chunk name says l23, it is L24)

Owner's play, recorded passively. Times are c03 s. Window: purple devil transition until ≈ 128.2 (no frames 127.79–128.22),
spawn dots 128.39, Nib standing from **128.43**, Nib gone into the door at **181.36**, purple again from ≈ 182.8.
**2 attempts, 1 death, clear.** Spawn to clear 52.9 s; clearing attempt 157.64 → 181.36 = 23.7 s.
Sampling: every recorded frame (≈ 33 ms) from pixel classes, ± 3 px. Missing frames that matter: **176.50–176.81** (Nib's first
landing on post B), 144.98–145.24, 145.27–145.44, 156.97–157.20.
"feet" = bottom of Nib's airborne sprite (26 × 31–34). It reads 617 at floor level; standing (14 wide × 37) it reads 623 = the floor top.
Rises below are measured from 617.

**Layout at rest** (pixel rows read, 131.25 and 161.0 s; one cell ≈ 48.6 px)

| Element | x | y | Notes |
|---|---|---|---|
| Floor | 343–1400 | top 623 | flat, no gap until R24-2-5. The on-screen buttons are drawn over it |
| Left wall / right wall | 343 / 1400 | | solid, harmless. Nib's centre stops at 356 and 1390 |
| Ceiling step 1 (left, low) | 343–489 | 431 | with button B1 |
| Ceiling step 2 (left, high) | 489–729 | 240 | with button B2 |
| Door shaft | 729–871 | 49 | just under the HUD squares |
| Ceiling step 3 (right, high) | 871–1111 | 146 | with button B3 |
| Ceiling step 4 (right, middle) | 1111–1351 | 337 | with button B4 |
| Ceiling step 5 (right, lowest) | 1351–1400 | 529 | with button B5 |
| Door | 774–826 | 49–97 | hangs from the top of the shaft |
| Post A (seen only after the floor falls) | 774–826 | top 623, down to the screen edge | exactly under the door |
| Post B (same) | 1063–1111 | top 623, down to the screen edge | under the right end of step 3 |
| Spawn | centre 799 | floor | exactly under the door |

Buttons (small trapezoids under the ceiling, same blue as the terrain, ≈ 20 px high, ≈ 31 px wide at the top):
B1 x 400–431, bottom 451 · B2 x 594–623, bottom 257 · B3 x 977–1006, bottom 163 · B4 x 1217–1249, bottom 354 · B5 x 1360–1391, bottom 546.

```
y  49            +==[DOOR]==+                                door 774-826
y 146            |          +=====B3=====+                   B3 991
y 240  +====B2===+                       |                   B2 609
y 337  |                                 +=====B4=====+      B4 1233
y 431 B1                                              |      B1 416
y 529                                                 +B5+   B5 1376
y 623 ===========[post A]=======[post B]=================    posts 774-826 and 1063-1111
x    343  489   729        871         1111         1351 1400
```
Colours: air (228, 171, 72), terrain and buttons (40, 75, 140), door inside (200, 200, 200), Nib black, held button fill (254, 184, 84).

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| R24-2-1 | **Nib bounces by himself** | always, from ≈ 0.15 s after he stands | Every landing starts the next bounce; he never walks or rests. Left / Right only steer. Height depends only on the number of buttons pressed in this life (table below) | all ≈ 54 bounces of both attempts, no exception |
| R24-2-2 | **Jump button does nothing** | — | See "Jump button" below | 13 presses, a2 |
| R24-2-3 | **Ceiling button: next bounce is higher** | Nib comes close below it: his centre within ≈ 35 px of the button's centre **and** feet no more than ≈ 57–69 px below the button's bottom edge. The drawn shapes need not touch (B2: ≈ 23 px of air between them) | The button shrinks to ≈ 6–9 px within one frame and stays in for the life. No bump: the running bounce is unchanged; the **next take-off** has the new height. Passing it again does nothing | B5 136.30 / 159.91 · B1 140.64 / 164.07 · B4 146.24 / 170.58 · B2 150.65 / 174.29 · B3 154.36 / 175.86 |
| R24-2-4 | **The order is forced by height: B5 → B1 → B4 → B2 → B3 → door** | — | Each level just reaches the next button and not the one after it (e.g. level 1 apex 474 reaches B1, B4 needs feet ≤ ≈ 420) | same order in both attempts; no other order is reachable with these heights |
| R24-2-5 | **The floor falls (kills)** | button **B3**, the fifth and last | Visible in the next frame (≈ 33 ms). The floor splits into three slabs, x 343–774, 826–1063 and 1111–1351. Each falls at ≈ 380 px/s, constant, while shrinking evenly about its centre (≈ 54 % of its width after 0.2 s). All are out of view after **0.27 s**. Left: **post A** (52 wide), **post B** (49 wide), and the floor under step 5 (x 1351–1400). It does not come back in this life; restored at the respawn | 154.39 (a1), 175.90 (a2), identical frame by frame |
| R24-2-6 | **Pit** (kills) | Nib falls below the screen, y 720 | Burst of black squares at the bottom edge, next life standing ≈ 2.1 s later with everything reset | a1 155.50 |
| R24-2-7 | **Ceilings and walls only block** | contact | Head against a ceiling: upward speed lost, Nib falls at once, so the bounce is lower and shorter. Nothing in the room has spikes | 136.63, 141.18, 147.07, 153.29, 177.05, 178.35; left wall 131.6; step-2 wall x 489 149.6 |
| R24-2-8 | **Door** | Nib rises into it | He vanished at centre x 790 with feet ≈ 105–123. At centre x 830 he rose past it to feet 83 and was **not** taken (179.79–180.05): the centre must be closer than 30 px to the door's centre 800; 10 px is enough | a2 181.36; counter-example 179.86 |

**Bounce table** (feet rise from 617; apex values with no ceiling in the way)

| Buttons pressed | Apex feet | Rise | ≈ cells | Take-off speed | Rise time | Landing to landing |
|---|---|---|---|---|---|---|
| 0 | 569 | **48** | 1 | 460 px/s | 0.20 s | **0.50 s** |
| 1 (B5) | 474 | **143** | 3 | 810 | 0.35 | **0.80** |
| 2 (+ B1) | 380 | **237** | 5 | 1065 | 0.45 | **1.00** |
| 3 (+ B4) | 277 | **340** | 7 | 1270 | 0.54 | **1.30** |
| 4 (+ B2) | 191 | **426** | 9 | 1412 | 0.60 | **1.50** (one clean sample) |
| 5 (+ B3) | 83 | **534** | 11 | ≈ 1590 | ≈ 0.68 | ≈ 1.64 (one clean sample) |

- The steps look like 1, 3, 5, 7, 9, 11 cells, two more per button (inference; 48.6 px cells give 49, 146, 243, 340, 437, 535).
- Gravity ≈ **2350 px/s²** up and down (parabola fits, residual mostly ≤ 2 px). **Fall speed is capped at 600 px/s** (20 px per frame,
  reached 0.26 s after the apex). No cap on the way up.
- Ground contact between bounces: ≈ 0.03–0.10 s (one to three frames). The best fit for level 0 is 0.10 s.
- Lower apexes under a ceiling: level 1 under step 5 → 563, level 2 under step 1 → 469, level 3 under step 4 → 371,
  level 5 under step 3 → 180 (landing to landing 1.30 s).
- **Air control is full:** 245 px/s (8.2 px per frame) within one frame after Left / Right is pressed, in the air or on the floor. After release
  he slides ≈ 12–20 px in ≈ 0.1 s, then drops straight down. Turning works in mid-air. Distance in one full bounce: 122 / 196 / 246 / 320 / 370 px for levels 0–4.

### Jump button

**Pressing Jump changes nothing. Proven for levels 1 and 2 (the fill shows 13 presses); the owner's remark is confirmed there.**
All presses are in a2, between 161.93 and 167.51. There is none in a1 and none later.

| Presses (fill visible) | Where in the bounce | Effect |
|---|---|---|
| 161.93–162.03 | level 1, falling | none, landed on time |
| **162.13–162.26** | level 1, **on the floor and at take-off** | next apex 474, same as without Jump |
| **162.36–163.47** | level 1, held over apex, landing 162.86, **floor contact**, take-off and next apex | apex 474, 0.80 s landing to landing, same as a1 |
| 163.90, 164.10 | level 1, near the apex | none |
| 164.67, 165.14, 165.40 | level 2 under step 1: apex, rising, falling | apex 469 every time, 0.60 s, same as a1 142.15 → 142.75 |
| 166.40, 166.67, 166.94, 167.21, 167.41 | level 2 in the open: rising, apex, falling, just before landing, rising | apex 380, 1.00 s, same as without Jump |

Two presses cover floor contact, so "he was only in the air" does not explain it. Levels 0, 3, 4 and 5 have **no** Jump press: UNKNOWN there, though nothing suggests a difference.

### Attempts

| Attempt | Standing | B5 | B1 | B4 | B2 | B3 + floor | End | Cause and position |
|---|---|---|---|---|---|---|---|---|
| a1 | 128.43 | 136.30 | 140.64 | 146.24 | 150.65 | 154.36 | **died 155.50** | After B3 he steered left for post A but let go of Left 154.63–154.99. He passed floor level at centre x 861 (155.29), ≈ 22 px right of the post, and fell along its side (x 836) |
| a2 | 157.64 | 159.91 | 164.07 | 170.58 | 174.29 | 175.86 | **cleared 181.36** | door |

### Solution (owner, a2)

1. 157.64 hold Right from the spawn; small bounces to the right wall. **159.91 B5.**
2. Left across the room in 0.8-s bounces. **164.07 B1**, at the left end.
3. 165.64 Right, stop under x 589 (two idle bounces while testing Jump), 167.81 Right again. **170.58 B4.**
4. 170.75 Left. Land at 171.29, 172.56 and 173.86 (x ≈ 629), drift to x 601. **174.29 B2**, rising straight below it.
5. 174.39 Right, land 175.16 (x ≈ 793), take off with level 4. **175.86 B3** at centre x 964; the floor falls while he is near the apex.
6. Keep steering right, not back: release 176.07, short Right ≈ 176.50. Lands on **post B** in the recording gap (≈ 176.66) and stands at x 1084.
7. One straight bounce on post B (apex 180, capped by step 3), landing 177.92. 178.05 Left towards post A: release 178.62–178.82, then Left until 179.19.
8. 179.22 lands on **post A** at its right edge (centre x 834). The bounce goes up beside the door (x 830, apex 83) and misses it.
9. 180.49–180.59 a short Left on the way down: x 790. Lands 180.86 and rises straight into the door, gone **181.36**.

**Tightest margin:** step 8, the landing on post A. Nib's centre was at x 834, already 8 px past the post's right edge (826); only the
trailing ≈ 5–9 px of the sprite were over it. ≈ 10 px (≈ **0.04 s** of steering) further right would probably have been a miss; a1 missed with 861.
B3 itself is also limited: he has ≈ 0.90 s (a1, measured) or ≈ 0.76 s (a2, extrapolated) from the floor falling to passing floor level, ≈ 185–220 px of steering.

### Observation versus inference

- **Solid** (both attempts, every bounce checked): the bounce heights and times of levels 0–3, gravity, fall cap, steering, button positions, the order,
  the floor fall with its timing and shape, Jump without effect at levels 1 and 2.
- **Few samples:** level 4 landing-to-landing (1), level 5 clean bounce (1), door entry (1), door miss (1), post A landing (2 in a2).
- **Inference:** the button trigger box. The ≈ 35 px and ≈ 57–69 px limits come from the first frame in which each button is in and the frame before it
  (10 presses; the sideways limit from B5, B1, B4 and B3, the height limit from B2 and B4).
- **Inference:** the idea of the stage is "collect height, button by button; the last button gives the height for the door but takes the floor away, and the
  post to land on is exactly below the door".

**UNKNOWN**
- Does each button add two cells, or does each have its own fixed height? The order is always the same, so the two cannot be told apart.
- Does the floor fall because of B3 or because all five are pressed? Same reason.
- Are the falling slabs solid? Nib was in the air both times.
- Exact collision width of Nib on a post edge (landed at centre + 8 px, missed at + 35 px) and the exact door box.
- Is the floor piece x 1351–1400 under step 5 safe after the fall? It stays drawn; nobody went there.
- Exact landing time and x on post B in a2 (frames missing).
- Jump at levels 0, 3, 4 and 5.

---

## S3 (Nib bounces by himself under a spiked staircase ceiling; each floor button lowers the bounce by about one cell; the sixth stops it and starts two ground spikes; a new button removes the spikes and the bounce grows back) — cleared by the owner (recordings `b05_l23_c03` end, `b05_l23_c04` start; the names say l23, it is L24)

Owner's play, recorded passively. "c03 s" and "c04 s" are the two chunk clocks; same phone clock, **c04 0.000 = c03 241.832**.
Window: purple transition c03 182.85–184.65, Nib standing from **c03 184.785**, Nib gone into the door at **c04 18.206**, door folds away
c04 ≈ 18.77–18.91, next screen from c04 19.72. **8 attempts, 7 deaths, clear.** First spawn to clear 75.3 s; clearing attempt c04 4.959 → 18.206 = **13.2 s**.
Sampling: every recorded frame (≈ 33 ms), boxes from pixel classes, ± 3 px, times ± 1 frame. Frames missing: **c03 239.99 → c04 0.102 (1.94 s, chunk change, in a6)**;
c04 8.464–8.782 (a8, harmless, in the air); c03 208.19–208.51 and 223.98–224.22 (Nib dead); c03 236.464–236.565.
The "Skip >>" plate (x ≥ 1229, y 30–83) is drawn over Nib from c03 225.07 on and hides the tops of some level-0 bounces.
Nib: 14 × 40 standing (feet 529), 26–29 × 31–34 in the air (feet read 523 at floor level). "centre" = middle of his box. Screen px, 1600 × 720.
Between some frames the whole picture moves by 1 capture px (≈ 3 px); probably a small screen shake, not measured.

**Layout at rest** (every life starts like this; one cell ≈ 48.6 px)

| Element | x | y | Notes |
|---|---|---|---|
| Play area | 160–1440 | | no side walls; the **right edge is open and deadly** (R24-3-10), left edge not tested |
| Floor | 160–1440 | top 529 | flat, never opens |
| Door | 200–249 | 480–529 | on the floor, far left |
| Spawn | centre 1424 | feet 529 | 16 px from the open right edge |

Spiked ceiling, eight steps. Solid above, a row of small teeth (≈ 14 px pitch) hangs from each step; "tip" = lowest point of the teeth, "root" ≈ 11–14 px higher.

| Step | C8 | C7 | C6 | C5 | C4 | C3 | C2 | C1 (over the door) |
|---|---|---|---|---|---|---|---|---|
| x | 1254–1440 | 1111–1254 | 969–1111 | 823–969 | 680–823 | 534–680 | 391–534 | 160–391 |
| tip y | 14 | 63 | 111 | 160 | 206 | 254 | 303 | 351 |

Floor buttons, seven identical trapezoids, 29–31 wide at the base, 18 high (y 511–529), one under each step C8–C2, about one cell from the step's left end:

| Button | B1 | B2 | B3 | B4 | B5 | B6 | B7 |
|---|---|---|---|---|---|---|---|
| x | 1266–1294 | 1120–1151 | 977–1006 | 834–863 | 689–720 | 546–574 | 400–431 |
| centre | 1280 | 1136 | 992 | 848 | 704 | 560 | 416 |
| under step | C8 | C7 | C6 | C5 | C4 | C3 | C2 |

Not there at rest: **button N**, x 929–960 (centre 945), y 511–529 (R24-3-7); **spikes SL / SR**, one tooth each, 17 wide, 15–18 high (top ≈ 511–514), on the floor (R24-3-6).

```
y  14                                                         C8 ^^^^^^^^
y  63                                                 C7 ^^^^
y 111                                         C6 ^^^^
y 160                                 C5 ^^^^
y 206                         C4 ^^^^
y 254                 C3 ^^^^
y 303         C2 ^^^^
y 351 ^^^^ C1
y 480 [DOOR]
y 529 ===========B7======B6======B5======B4==(N)=B3======B2======B1=====N=|  open edge 1440
x    200-249    416     560     704     848  945  992   1136    1280  1424
```
Colours: air (228, 171, 72), terrain / teeth / buttons / spikes all (40, 75, 140), door inside (200, 200, 200), Nib black, held on-screen button (255, 183, 86).

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| R24-3-1 | **Nib bounces by himself** (phase 1) | always, from ≈ 0.10 s after he stands, until B6 | Every landing starts the next bounce. Left / Right only steer. The height depends on the number of buttons pressed in this life (table below), not on the place: in a1 he bounced back from x 887 to 1428 with the same height (274) | all bounces of a1, a2, a4, a6, a8 |
| R24-3-2 | **Jump button does nothing**, also while he walks normally | — | See "Jump button" | 8 presses in play: a4 (1), a5 (1), a6 (6) |
| R24-3-3 | **Floor button B1–B5: the next bounce is lower by about one cell** | Nib comes down near it: his centre within ≈ 36 px of the button's centre and his feet lower than ≈ 475–483, i.e. ≈ 30–35 px above the button top. He need not touch the drawn shape | Pressed in one frame: height 18 → 6 px (top y 523), stays in for the life. The landing is not changed; the **next take-off** is lower. Landing on it again does nothing | B1–B4: 5 presses each, B5: 4 presses |
| R24-3-4 | **B6 ends the bounce and clears the floor** | same kind of trigger at B6 (x 560). In a2 he passed it just after a take-off (centre ≈ 591–598, feet ≈ 471–506), so rising counts too | Within ≈ 1 frame **all seven** buttons disappear, also B7, which was never pressed. The bounce in progress finishes; then Nib stands and **walks normally** (245 px/s), no more bounce | 4 of 4: c03 ≈ 206.22 (a2), 220.843 (a4), 235.161 (a6), c04 12.826 (a8) |
| R24-3-5 | **Spike SL grows beside the door** | B6 | First seen + 0.13 s, full size + 0.20 s, at x **263–280**, 14 px right of the door. It waits there, then at **+ 1.00 s** runs **right at 300 px/s** along the floor | 4 of 4, same times |
| R24-3-6 | **Spike SR comes from the right edge** | B6 | Enters at x 1440 at **+ 1.55 s** and runs **left at 300 px/s**. Both spikes pass through each other and through button N. **Contact kills** | 4 of 4 entries; kills 2 (both by SL: a2, a4) |
| R24-3-7 | **Button N appears** | B6 | Rises from the floor at x 929–960, first seen **+ 1.10–1.13 s**, full one frame later. The time does not depend on Nib: he was at x 513, 778, 713 and 693 | 4 of 4: c03 207.357, 221.946, 236.264, c04 13.961 |
| R24-3-8 | **Button N removes both spikes** | Nib walks onto it: pressed at centre 910 and 913 (32–35 px from its centre), not yet at 901 | N goes down to 6 px and stays in. SL and SR are gone in the next frame, wherever they are | 2 of 2: c03 237.300 (a6), c04 14.866 (a8) |
| R24-3-9 | **The bounce comes back and grows** (phase 3) | button N | First take-off + 0.15 s, only 17 px high; then higher and higher (table below). No button lowers it any more. Too slow = he is thrown into the ceiling spikes | a6, a8 |
| R24-3-10 | **Open right edge** (kills) | Nib's centre reaches ≈ 1438–1440 | He bursts at the edge. Spawn is only 16 px from it: Right held at the respawn kills within ≈ 0.1–0.3 s | 4 deaths: a1, a3, a5, a7 |
| R24-3-11 | **Ceiling teeth kill** | his head reaches the tip line | a6 rising at x 455 under C2, head ≈ 303–311, tip 303 | 1 of 1. Closest harmless pass: 6 px |
| R24-3-12 | **Door** | Nib moves into it, also from the air | Last seen centre 228, feet 486, falling; gone in the next frame | 1 of 1 (a8) |

**Bounce table, phase 1** (head at the apex; rise from floor level; gravity ≈ **2350 px/s²**, fall speed capped at **600 px/s**)

| Buttons pressed | Head at apex | Rise | Take-off speed | Take-off to take-off | Samples | Highest step he fits under (tip, gap) |
|---|---|---|---|---|---|---|
| 0 | 23 | **468** | ≈ 1483 px/s | ≈ 1.61 s | 3 clean | C8 (14, 9 px) |
| 1 (B1) | 73 | **418** | 1402 | 1.50 | 5 | C7 (63, 10) |
| 2 (B2) | 116 | **375** | 1328 | 1.40 | 5 | C6 (111, **5–6**) |
| 3 (B3) | 172.5 | **318** | 1223 | 1.25 (1.20 once) | 6 | C5 (160, 12) |
| 4 (B4) | 217.5 | **274** | 1135 | 1.08–1.15 | 7 | C4 (206, 11) |
| 5 (B5) | 265.5 | **225** | 1028 | 0.98–1.00 | 6 | C3 (254, 11) |
| 6 (B6) | — | none | — | — | 4 | walking |

Take-off speeds are computed from rise and gravity. Each button therefore lowers the bounce just enough for the next, lower step: B(n) stands under the step he is in, and only after it is pressed may he go left.

**Horizontal speed** 242–246 px/s in the air and 243–245 on the floor, reached within ≈ 1 frame; after release he slides ≈ 12–20 px. Full air control, as in S1 / S2.

**Phase 3, the growing bounce** (time after the press of N → rise)

| Bounce | 1 | 2 | 3 | 4 | 5 | 6 | 7 | later |
|---|---|---|---|---|---|---|---|---|
| a6 (N at c03 237.300) | 0.15 → 17 | 0.45 → 17 | 0.83 → 31 | 1.33 → 40 | 1.83 → 59 | ≈ 2.4 → not seen (+ 2.69 s: rising, head 420) | gap | **≈ 4.6 → ≈ 142–148 · 5.38 → 176 · 6.31 → 212** (killed on the way up) |
| a8 (N at c04 14.866) | 0.15 → 17 | 0.44 → 18 | 0.81 → 30 | 1.31 → 41 | 1.82 → 59 | 2.39 → 73 | 2.89 → **72** | door |

- Bounces 1–5 are the same in both attempts although Nib was at different places, so position does not set them.
- Bounce 5 (59 px) is about the size of a normal jump: the 57-px "jumps" noted before (c03 239.1, c04 16.7) are this, **not** a returned Jump button.
- What sets the growth (number of bounces or time) is UNKNOWN; a8's bounce 7 was not higher than bounce 6.
- The ceiling over the door (tip 351) allows a rise of ≈ 140 px. a6 had ≈ 145 at + 4.6 s, so the door must be reached within **≈ 4.5 s** of pressing N (inference).

### Jump button

**Pressing Jump changes nothing at level 0, nor while Nib walks normally. The owner's remark is confirmed here, with the limits below.**
The Jump triangle was filled 10 times, 8 of them while Nib was in play (none in a1, a2, a3, a7, a8):

| Phase / bounce level | Fills | Where | Effect |
|---|---|---|---|
| **Level 0** | c03 225.403–225.502 (a5) | on the floor, take-off, first 0.07 s of the rise | none: rise 489, 440, 394, 351, 311 frame by frame, the same as a1 without Jump. He died at the edge before the apex, so the full height was not seen |
| Levels 1, 2, 3, 4, 5 | **0** | | **UNKNOWN in S3** (S2 has 13 presses at its own levels 1 and 2, no effect) |
| **After B6, walking** (a4) | c03 223.549–223.683 | standing, then running left | none; feet stay on the floor; he ran into SL at 223.683 |
| **After B6, walking** (a6) | c03 235.629–235.695 (running right); 235.862–235.929; 236.097–236.163; 236.298–236.330; 236.565 (standing at x 713) | all on the floor | **none, five presses.** Box 489–529 in every standing frame, no rise |
| Phase 3, bounce 4 (a6) | c03 238.837–238.870 | just after the apex | none; bounce 40 px, same as a8 without Jump |
| Dead / not in play | c03 224.985, 225.169–225.236 | | no information |

So after B6 Nib has **no way to jump over the spikes**: that is why button N is needed. Too few presses to decide: levels 1–5 (0), phase 3 (1, in the air only), level 0 (1, but it covers floor contact and take-off).
(A tap shorter than one frame, or beside the drawn triangle, would not be seen.)

### Attempts

| Attempt | Standing | B1 | B2 | B3 | B4 | B5 | B6 | N | End | Cause and position |
|---|---|---|---|---|---|---|---|---|---|---|
| a1 | c03 184.785 | 187.960 | 189.463 | 190.867 | 193.342 | — | — | — | **died 196.75** | Turned right after B4 and bounced off the right edge, centre ≈ 1438, falling |
| a2 | 198.185 | 199.757 | 201.259 | 202.663 | 203.901 | 205.072 | ≈ 206.22 | — | **died 207.99** | Stood still at x 510; SL ran into him from the left |
| a3 | 209.782 | — | — | — | — | — | — | — | **died 209.85** | Right held at the spawn: off the right edge |
| a4 | 211.953 | 213.523 | 215.030 | 216.434 | 217.669 | 218.802 | 220.843 | — | **died 223.683** | Stood at x 867, then ran left (Jump held) into SL at x ≈ 838 |
| a5 | 225.337 | — | — | — | — | — | — | — | **died 225.64** | Right held while rising: off the right edge, centre 1434 |
| a6 | 227.274 | 228.845 | 230.348 | 231.754 | 232.989 | 234.125 | 235.161 | 237.300 | **died c04 2.066** | After N he stayed at x 730 and then at x 488; the 12th or so bounce took him into the teeth of C2 at x 455 |
| a7 | c04 3.386 | — | — | — | — | — | — | — | **died 3.486** | Right held at the spawn: off the right edge |
| a8 | 4.959 | 6.528 | 8.030 | 9.417 | 10.690 | 11.823 | 12.826 | 14.866 | **cleared 18.206** | door |

By cause: right edge 4 (a1, a3, a5, a7), spike SL 2 (a2, a4), ceiling teeth 1 (a6). He stands again 1.3–2.1 s after a death, everything reset.

### Solution (owner, a8, c04 s)

1. 4.959 stand, first bounce 5.06. Left from 5.225, drop on **B1 6.528** (x 1267).
2. One bounce per button, steering left while he falls or rises and stopping above the next one: **B2 8.030** (x 1161), **B3 9.417** (x 990), **B4 10.690** (x 858), **B5 11.823** (x 710), **B6 12.826** (x 596). He enters a lower step only with the bounce already lowered.
3. The floor is empty, he lands at 12.92 and walks; stops at x 538 (13.16–13.29). SL already stands at x 263–280.
4. 13.326 hold **Right** and run away from SL. SL starts at 13.83, N comes up at 13.96–13.99, SR enters at 14.40.
5. **14.866 N** at x 913. Both spikes vanish (SL was at 574–591, SR at 1297–1314). Right released 14.998, he slides to x 956.
6. 15.166 hold **Left** without stopping until 18.07: seven growing bounces, 17 to 73 px, all far below the teeth.
7. Last take-off 17.75 at x ≈ 320, comes down into the door: last seen 18.174 at x 228, gone **18.206**.

**Tightest margins**
- *Space:* the level-2 bounce under C6: head 116–117, tips 111, **5–6 px** (every attempt; fixed by the design, not by skill).
- *Time in the clear:* N pressed ≈ **1.05 s** before SL would have reached him there (315 px at 300 px/s) and ≈ 1.25 s before SR. N is usable only from ≈ B6 + 1.1 s to ≈ B6 + 3.1 s: both spikes get there at about the same time.
- *Phase 3:* a8 needed 3.34 s from N to the door; limit ≈ 4.5 s (inference above).

### Observation versus inference

- **Solid** (4–5 lives, frame by frame): button positions, order used, one step lower per button, heights, gravity, fall cap, speeds, B6 timing (+ 0.13 / + 1.00 / + 1.10 / + 1.55 s), both spike speeds.
- **Few samples:** N pressed (2), growing bounce beyond no. 6 (one life, with a 1.9-s gap), ceiling kill (1), door (1), kill by SL (2).
- **Inference:** the button trigger box. Height limit from the last frame "not pressed" (feet 461–477) and the first frame "pressed" (feet 480–497). Sideways: presses at up to 36 px from the centre (B4 a2, B4 was 884), no press at 48 px (a2 landed at x 608 beside B6, 206.17), 53 px (a4, x 613, 219.91) and 93 px (a1, x 941). The true limit is between 36 and 48 px.
- **Inference:** SR probably starts together with SL at + 1.00 s from about x 1607, outside the screen (300 px/s back from the edge).

**UNKNOWN**
- Does the height depend on *how many* buttons are pressed or on *which*? The order was always B1 → B6; nobody skipped one. The same for "B6" versus "sixth button".
- B7 was never pressed (it disappears with the others): decoy or a real button, unknown.
- Does SL kill while it still stands beside the door (first second)? Can he slip between SL and the door? Nobody tried.
- SR never killed anybody; same shape as SL, so lethal by inference only.
- What drives the growth in phase 3 (count or time), its exact values between bounce 6 and + 4.6 s, and whether it ever stops.
- Left edge (x 160), and the space left of the door.
- Jump at levels 1–5 and on the floor in phase 3.
- Exact contact width of Nib against spikes, teeth and edge (± 3 px, one frame).

---

## S4 (Nib walks, but jumps by himself every 1.25 s; a spiked ceiling comes down a shaft of eight rows; the gap of row 7 changes sides) — cleared by the owner (recording `b05_l23_c04`, the chunk name says l23, it is L24)

Owner's play, recorded passively. Times are c04 s. Window: purple devil transition from ≈ 75.8, Nib visible from **77.80**,
gone into the door at **159.83**, stage picture still running until ≈ 161.4, then an ad.
**5 attempts, 4 deaths (2 spiked ceiling, 2 pit), clear.** First spawn to clear 82.0 s; clearing attempt 141.83 → 159.83 = 18.0 s.
Sampling: every recorded frame (≈ 33 ms) from pixel classes, ± 3 px. Missing frames that matter: 102.83–103.08, 108.33–108.66, 118.92–119.17, 124.35–124.74.
Nib's box is 14–15 × 37 standing, 25–29 × 32–34 walking or in the air. "centre" = middle of the box.

**Layout at rest** (one cell ≈ 48.2 px wide, rows ≈ 48.6 px apart)

| Element | x | y | Notes |
|---|---|---|---|
| Shaft | 489–1111 | 0–720 | 13 cells. Solid terrain on both sides; walls harmless. **No floor**: open at the bottom |
| Rows 1–8 | see map | top 146, 191, 240, 289, 337, 386, 431, 529 | 6 px thick. Each filled cell is three 12-px dashes with 3-px gaps (drawing only). There is **no row at y ≈ 480** |
| Door | 777–823 | 529–577 | in cell 7, its top level with row 8 |
| Post | 777–823 | 577 down to the screen edge | under the door |
| Spawn | centre 799 | on row 1 (feet 143) | cell 7, straight above the door |
| Spiked ceiling | 489–1111 | above the screen at rest | flat body + teeth ≈ 12 px high, full width |

```
cell          1234567890123     (# = platform, . = gap)
x left edge   491 540 589 634 683 731 780 829 874 923 971 1020 1069   (each filled cell 40-43 px wide + 6 px gap)
row 1 y 146   #..#######..#     gaps cells 2-3 (x 531-634) and 11-12 (x 966-1069)
row 2 y 191   ####.....####     gap cells 5-9  (x 677-923)
row 3 y 240   .########....     gaps cell 1, cells 10-13 (x 917-1111)
row 4 y 289   #.#.#.#.#.#.#     every second cell
row 5 y 337   .############     gap cell 1
row 6 y 386   ..#..#..#..#.     platforms only in cells 3, 6, 9, 12
row 7 y 431   ############.     gap cell 13 at first -> gap cell 1 after R24-4-5
(y 480 empty)
row 8 y 529   ##.##.D.##.##     gaps cell 3, 6, 8, 11; D = door top on the post
```
Colours: air (228, 171, 72), terrain, rows and spikes (40, 75, 140), door inside (200, 200, 200), Nib black, held button fill (254, 184, 84).

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| R24-4-1 | **Nib jumps by himself on a clock** | time: spawn + k × **1.25 s** (k = 1, 2, …) | At each tick, if he stands or walks on something, he jumps. Rise **57 px**, apex after 0.20–0.23 s, back on the same level after ≈ 0.47 s. The clock starts again only at a respawn | 59 ticks in 5 lives: 53 jumps (51 seen, 2 inside recording gaps), 6 skipped. No jump off the clock. Mean period 1.251 s (a1, 16 periods) and 1.251 s (a5, 13 periods) |
| R24-4-2 | **A tick in the air is lost** | tick while he is falling | No jump, not stored for the landing, clock not shifted. No coyote time seen: at 104.90, 115.56 and 127.00 his feet were only ≈ 3–6 px below the edge and he still fell | 6 of 6: 87.80, 100.30, 104.90, 115.56, 127.00, 139.50 |
| R24-4-3 | **Jump button does nothing** | — | See "Jump button" | 13 presses, 8 begin with him on a platform |
| R24-4-4 | **Spiked ceiling comes down (kills)** | Nib reaches **row 3 (y 240) for the first time in this life**, at any x | The tips enter the screen **1.20–1.24 s** after that and come down at a **constant 24.0 px/s**, not in steps. It never stops or turns back, also not after a death or the clear. It covers rows 1, 2, 3 … as it passes; they do not break. Kills when the tips touch his head, also in mid-jump | 5 / 5 attempts; speed 23.97–24.03 in each; kills a2, a3 |
| R24-4-5 | **Row 7 (y 431) slides one cell to the right** | most likely time: **≈ 1.8 s after his first landing on row 7** (inference, see below) | The whole row moves 48 px right at ≈ 86 px/s, in ≈ 0.56 s, and stays. The gap at the right end (cell 13) closes and a gap opens at the **left end (cell 1)**. Harmless itself: it only sends the player back across the shaft. It seems not to carry him (one short look, 135.33–135.40) | 3 / 3 attempts that reached row 7 (a1, a4, a5); never in a2, a3 |
| R24-4-6 | **Platforms are one-way** | — | He rises through them from below and lands on top. He cannot drop through | every step up one row, e.g. 82.82, 95.33, 119.31, 145.58 |
| R24-4-7 | **Pit** (kills) | he falls below the screen, y 720 | Through a gap of row 8 (cell 3 both times). Burst of black squares at the bottom edge | a1 100.69, a4 139.81 |
| R24-4-8 | **Door** | he comes onto it from above | Taken in the air at box 777–803, feet ≈ 537, just over the door's top | a5 159.79–159.83 |

**Movement.** Walk 242–246 px/s, full speed within one or two frames, the same in the air. After release he slides ≈ 12 px.
Fall: gravity ≈ 2350 px/s² (the value of S2 fits), capped at ≈ 600 px/s. A full jump with the button held carries him ≈ 113 px, a bit over two cells.
He falls when his centre is ≈ 5–10 px past the platform edge, also into a one-cell gap: walking over one is not possible, only a tick carries him across.
A jump (57 px) is just enough to climb one row (48.6 px).

**Triggers checked**

| Ceiling (R24-4-4) | a1 | a2 | a3 | a4 | a5 |
|---|---|---|---|---|---|
| Spawn | 77.80 | 102.40 | 114.31 | 123.25 | 141.83 |
| First feet on row 3 | 87.93 | 105.86 | 116.35 | 127.65 | 144.10 |
| centre x there | 744 | 741 | 859 | 859 | 739 |
| Tips at y 0 (line fit) | 89.13 | 107.08 | 117.55 | 128.85 | 145.34 |
| **after row 3** | **1.20** | **1.22** | **1.20** | **1.20** | **1.24** |
| after spawn (rejected) | 11.3 | 4.7 | 3.2 | 5.6 | 3.5 |
| after row 2 (rejected) | 8.95 | 2.06 | 1.87 | 3.51 | 1.71 |

Not a number of jumps either (8, 2, 1, 3 and 1 ticks had passed at that landing). Equivalent model: it starts at once, with the tips 29 px above the screen.

| Row 7 slide (R24-4-5) | a1 | a4 | a5 |
|---|---|---|---|
| First landing on row 7 | 92.69 | 133.08 | 150.05 |
| First frame shifted / done | 94.50 / 95.03 | 134.91 / 135.43 | 151.92 / 152.42 |
| **after landing** | **1.81** | **1.83** | **1.87** |
| Nib at that moment | centre 867, going right | 855, going right | 772, **going left**, in the air |
| after his centre passed x 800 (fits worse) | 0.27 | 0.18 | 0.43 |

a5 rules out "he is now at x" and the ceiling height (tips 129, 149, 157). "Passed x ≈ 800, then a delay" fits worse but is not fully excluded.

**When the ceiling kills.** Tips at y = 24 × (t − 1.22), t in s after the first landing on row 3. A tick is deadly when the tips are lower than the head at the apex
(row y − 94). Computed last safe time t: row 1 3.4 s · row 2 5.3 · row 3 7.3 · row 4 9.3 · row 5 11.3 · row 6 13.4 · row 7 15.3 · row 8 19.3.
Both ceiling deaths fit: a2 jumped from row 2 at t ≈ 6.5, a3 at t ≈ 5.5 (limit 5.3). A standing Nib would be safe 2.4 s longer (inference); **his own jump kills him**.

### Jump button

**Pressing Jump changes nothing in S4 either.** 13 presses: 12 in a1, one in a4; none in a2, a3, a5.

| Presses (fill visible) | Nib | Effect |
|---|---|---|
| 80.81–80.91, 81.08–81.21, 81.28–81.41 | standing on row 2 | none; next jump at the tick 81.55 |
| 82.28–82.38, 82.48–82.61 | standing on row 2 | none; next jump at the tick 82.80 |
| 84.72–84.89 | standing on row 2 | none; next jump 85.30 |
| 86.39–86.49 | standing on row 2 | none; next jump 86.55 |
| 81.71, 82.95, 85.32, 86.56, 86.79 | already in a clock jump | same 57-px apex, no second jump, no change by holding |
| **139.24–139.61** with Right | on row 8 when pressed, then walking into the gap of cell 3 | **no jump, he falls and dies** (a4). The next tick, 139.50, came in the air |

The clock is not shifted by presses (a1's ticks stay on 1.25 s through all twelve). So the difference from S1–S3 is only the movement: in S4 he walks and waits between the jumps.

### Attempts

| Attempt | Nib at spawn | Ceiling in | Row 7 slides | End | Cause and position |
|---|---|---|---|---|---|
| a1 | 77.80 | 89.13 | 94.46 | **died 100.69** | pit: walked right on row 8, off the edge of cell 2 at 100.16, through cell 3 (last box 691–717). The tick 100.30 came 0.14 s after he left the edge |
| a2 | 102.40 | 107.08 | — | **died 112.48** | ceiling: still on row 2, tick 112.40 threw him into the spikes (last box 583–609, head 137, tips 129) |
| a3 | 114.31 | 117.55 | — | **died 121.95** | ceiling: went back up to row 1, came down through cells 11–12 to row 2, tick 121.80 threw him into the spikes (last box 1011–1037, head 109, tips 106) |
| a4 | 123.25 | 128.85 | 134.87 | **died 139.81** | pit: Right + Jump on row 8, through cell 3 (left the edge 139.31, tick 139.50; last box 691–717) |
| a5 | 141.83 | 145.34 | 151.90 | **cleared 159.83** | door |

Nib is back 1.3–2.0 s after each death, with the ceiling away and row 7 back at its start. "Skip >>" is shown during a5, after the 4th death; not used.

### Solution (owner, a5)

1. 141.86 a step right, then 142.43 Left. Tick 143.08 on the way; he comes down through **the left gap of row 1 (cells 2–3)**, on row 2 at 143.63 (x 624).
2. 143.54 Right, off the end of cell 4. **Row 3 at 144.10: the ceiling starts.** Tick 144.33 in place.
3. 144.60 Right, off the right end of row 3: row 4, cell 11, at 145.41 (x 973).
4. 145.51 Left, tick 145.58 throws him back up to row 3 (145.71). 146.21 Right, row 4 again 146.64; the tick 146.83 throws him up once more (147.15). 147.54 Right: this time he drops through cell 10 of row 4 to **row 5 at 147.95** (x 950).
5. 148.15 Left. Tick 148.08 puts him on row 4 (148.38), he drops through cell 8 to row 5 (148.71); tick 149.33 puts him on cell 3 of row 4 (149.65); he goes on left and falls past row 5's gap in cell 1 to **row 7 at 150.05** (x 501).
6. 150.29 Right to x 813, stops 151.56, turns **Left 151.72, before the row slides** (he has seen it in a1 and a4). Row 7 slides 151.90–152.42.
7. Tick 151.83 and tick 153.08 put him briefly on row 6 (cells 6 and 3); a short Right 152.26–152.53 in between. Holds Left from 153.06 into the new gap in cell 1: **row 8 at 154.01** (x 501).
8. 154.14 Right to cell 2 (x 573). Waits there for ticks 154.33, 155.58, **156.83**; Right 157.12 in that jump carries him over cell 3: cell 4 at 157.29.
9. 157.52 stops at x 701 in cell 5. Tick 158.08 is let pass. **Tick 159.33**, Right pressed 159.46: over cell 6 onto the door, gone 159.83.

**Tightest margin of the clearing run:** step 9, the steering. Right came 0.13 s after take-off; he met the door with centre 790, box edge 777 = the door's left edge.
About 0.1 s later and he would have come down in the gap of cell 6 (calculated). Pressed at take-off he would come down near x 814, still on the door.
The ceiling was never close: 88 px or more above his head all the time (least at 159.52), and he left row 8 at t = 15.2 s of 19.3 s.
Tightest anywhere: a2 108.83–108.90 and a3 121.92, head 6 px and 3 px below the tips and alive.

### Observation versus inference

- **Solid** (every attempt, no counter-example): the 1.25-s clock, lost ticks in the air, Jump without effect, the ceiling's trigger row, delay and speed, all rows and gaps, the row 7 slide itself with its direction and speed.
- **All other rows** (1–6 and 8), the door and the post were compared with their rest position in every frame in which they were visible: nothing else moves, drops or vanishes. The small shifts after a death are screen shake (whole picture ± 6 px).
- **Inference:** the trigger of the row 7 slide (time after landing, three samples within 0.06 s); the deadlines per row; the steering margin at the door.
- **Inference:** the idea of the stage is "the player cannot jump when he wants: wait for the tick before a gap, and do not wait while the ceiling is close".

**UNKNOWN**
- Is the ceiling triggered by landing on row 3 or by passing a height between rows 2 and 3? Both happen within 0.1 s.
- The row 7 slide: time after landing, or a place passed plus a delay (see above). Would it slide under a Nib who waits at the left end?
- Does the ceiling stop at the bottom? Last seen with the tips at y 380, still moving (161.1).
- Does touching the ceiling while standing kill? Both deaths were upward jumps.
- Would the door take him from the side, or if he stands on its top? Seen once, from above in the air.
- What happens in the gaps of cells 6, 8 and 11 of row 8: they look like cell 3 (open pit), nobody fell there.

---

## S5 (Nib jumps on the Jump button again, but every jump is ≈ 12 cells high and only the ceiling blocks keep him on the screen; one block slides in to save him, one is a ghost, one floor opens, one floor shrinks) — cleared by the owner (recording `b05_l23_c04` + `b05_l23_c05`, the chunk name says l23, it is L24)

Owner's play, recorded passively. Times are written **c04 224.79** or **c05 2.90** (s of that chunk).
Window: purple devil until c04 ≈ 224.7, Nib standing from **c04 224.79**, gone into the door at **c05 118.44** (door sinks into the floor by 119.1, purple from 120.1).
**18 attempts, 17 deaths, clear.** Spawn to clear: 137.6 s on the phone's clock; clearing attempt c05 102.93 → 118.44 = 15.5 s.
Recording gap between the chunks: c04 ends 239.97, c05 starts 0.07, which is **4.0 s** by the capture clocks (not ≈ 1 s). a3 falls just before it; the spawn and first steps of a4 are inside it.
There is no time for a second hidden attempt (respawn takes ≥ 1.3 s, and he is already at x 456 in the first c05 frame).
Sampling: every recorded frame (≈ 33 ms) from pixel classes, ± 3 px. "x" = Nib's centre. "feet" = bottom of the sprite: it reads 577 on the floor; the floor top is 577.

**Layout at rest** (screen px, one cell ≈ 48.6 px)

| Element | x | y | Notes |
|---|---|---|---|
| Left / right wall | ≤ 200 / ≥ 1400 | full height | solid; he was stopped at x 213 (c04 231.4) |
| Floor F1 | 200–343 | top 577, down to the screen edge | spawn piece |
| F2 | 391–489 | 577 | |
| F3 | 537–631 | 577 | |
| F4 | 680–920 | 577 | opens, R24-5-5 |
| F5 | 969–1063 | 577 | |
| F6 | 1111–1209 | 577 | shrinks, R24-5-6 |
| F7 | 1257–1400 | 577 | door piece |
| Floor gaps | 343–391, 489–537, 631–680, 920–969, 1063–1111, 1209–1257 | | one cell each, all deadly |
| Ceiling C1 | 297–391 | 97–143 | over gap 1 |
| C2 | 488–583 | 97–143 | over gap 2 |
| C3 (small) | 631–680 | 97–143 | over gap 3; slides, R24-5-3 |
| C4 (small) | 777–823 | 97–143 | over the middle of F4; **ghost**, R24-5-4 |
| C5 | 920–1014 | 97–143 | over gap 4 |
| C6 | 1066–1160 | 97–143 | over gap 5 |
| C7 | 1209–1303 | 97–143 | over gap 6 |
| Open sky between the blocks | 200–297, 391–488, 583–631, 680–777, 823–920, 1014–1066, 1160–1209, 1303–1400 | | flying out kills, R24-5-2 |
| Door | 1303–1351 | 529–577 | stands on F7 |
| Spawn | centre 224 | floor | |

```
y   0  ------------------- top of the screen: flying out = death --------------------
y  97         [C1]    [C2]  [C3]   [C4]    [ C5 ]  [ C6 ]  [ C7 ]
y 143       297-391 488-583 631-680 777-823 920-1014 1066-1160 1209-1303
y 577 ==F1==   ==F2==  ==F3==  =====F4=====  ==F5==  ==F6==  ==F7=[D]
    200-343   391-489 537-631    680-920    969-1063 1111-1209 1257-1400
```
Colours as in S2 (terrain red channel 40, air 228, held button 254).

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| R24-5-1 | **Jump works, and there is only one huge jump** | Jump pressed while standing or walking | He leaves the floor in the same frame the button fills. No self-bounce: after landing he stands until the next press (0.10 to 3.4 s). Holding longer changes nothing; pressing in the air does nothing | 56 ground presses = 56 take-offs, no take-off without a press |
| R24-5-2 | **Above the screen = death** | Nib flies out through a gap in the ceiling (feet above y ≈ 0–30) | Black squares at the top edge 0.03–0.1 s after he is gone | 9 deaths, 9 of 9 flights |
| R24-5-3 | **C3 slides left and closes the gap over F3** (it saves him) | a **jump from F3**; seen for take-off x 593–633 | Starts ≈ 40 ms after take-off, ≈ 490 px/s, one cell (48.6 px) in ≈ 0.10 s, stops against C2. The ceiling is then solid 488–631 and **open 631–777**. Stays for the life | 9 of 9 first jumps from x 593–633 (c05 2.97, 12.49, 29.63, 48.41, 54.23, 66.54, 73.88, 85.97, 107.18). Counter-example: a9, take-off x 573, no slide |
| R24-5-4 | **C4 is a ghost** | — | Drawn, but Nib passes through it and dies at the top | a8 c05 34.55–34.61 (x 801–816, sprite drawn inside the block), a12 c05 58.52–58.56 (x 819–827, at its edge) |
| R24-5-5 | **F4 opens** | Nib low over F4: feet within ≈ 50–60 px of the floor **and** x ≥ ≈ 702–710. Walking or falling in both count | The right part's left edge runs 774 → 826 at ≈ 150 px/s (0.33 s): a hole one cell wide, directly under C4. Closes the same way, starting 1.5 s after the trigger, shut after 1.83 s. **Fires once per life** | 7 of 7 lives that reached it (table below) |
| R24-5-6 | **F6 shrinks** | Nib in the air from F5, x ≥ ≈ 1062–1081, 0.25–0.30 s after take-off | Both ends move in ≈ 49 px/s each, 1111–1209 → **1137–1183** (one cell) in ≈ 0.5 s. Finished long before he lands. Stays for the life | a16 c05 94.70, a18 c05 115.23 |
| R24-5-7 | **Pits** (kill) | feet below the screen, y 720 | Black squares at the bottom, everything reset at the respawn | 8 deaths |
| R24-5-8 | **Ceiling blocks only stop him** | head against C1, C2, C3 (after the slide), C5, C6, C7 | Head at y 145, upward speed lost, he falls at once. Harmless | 47 head bumps (56 jumps minus the 9 flights out) |
| R24-5-9 | **Door** | Nib falls onto it | Vanished at x 1309, feet ≈ 537–557; he does not have to stand first | a18 only |

**Jump** (two sampling phases of the same curve, merged)

| | Value |
|---|---|
| Take-off speed | ≈ **1650–1700 px/s** |
| Gravity | ≈ **2300–2600 px/s²** on the way up (fits differ; S2's 2350 fits). No release cut |
| Height without a ceiling | ≈ 580–590 px ≈ **12 cells** (extrapolated: he leaves the screen first) |
| Height under a block | 397–400 px, feet 177–180, reached **0.30–0.33 s** after the press |
| Fall after the bump | from rest with the same gravity, capped at **600 px/s** (20 px per frame) after ≈ 0.25 s |
| Press to landing | **1.05–1.07 s** |
| Walking and air speed | ≈ **250 px/s**, full control in the air; one jump covers up to ≈ 260 px |
| Support on an edge | stands with the centre up to ≈ 8 px past the edge; from ≈ 10 px he slides off |

So the "fast up, slow down" look is the head bump plus the fall cap. The 389–391 px rise is not the jump height, it is the distance to the blocks.

### Jump button

**Jump works normally in S5; this is different from S2.** 66 presses seen:
- 56 with Nib on the floor: all 56 start a jump in that frame. He never leaves the floor without a press, also after 3.4 s of standing.
- 2 while falling (c05 51.42, 79.47) and 1 while dropping into a pit (c05 19.51): no effect, no double jump.
- 7 while dead: no effect.
- Hold times 0.03 to 0.24 s give the same curve (shortest c05 108.45, longest c05 21.71).

The owner did not list S5 in the remark about the disabled button; that agrees.

### R24-5-5, every trigger

| Life | Last frame without | First frame open | How |
|---|---|---|---|
| a4 | x 787, feet 517 | c05 5.98, x 796, feet 537 | falling |
| a5 | x 796, feet 517 | c05 15.03, x 801, feet 537 | falling |
| a8 | x 701, floor | c05 32.64, x 710 | walking |
| a12 | x 741, feet 508 | c05 56.52, x 741, feet 528 | falling straight down |
| a14 | x 756, feet 508 | c05 76.27, x 761, feet 528 | falling |
| a16 | x 701, floor | c05 88.55, x 710 | walking |
| a18 | x 701, floor | c05 109.72, x 710 | walking |

- Not time and not landing: a8, a16 and a18 stood at x 701 for up to 0.6 s with nothing; a12 fired in the air with no sideways movement.
- Not x alone: a4 and a5 were already at x 787–796, but still high, without it.
- Once only: a16 and a18 walked over the closed place afterwards (744 → 890 and similar) and it stayed shut.

### Attempts

| Attempt | Standing | Ends | Cause | Position |
|---|---|---|---|---|
| a1 | c04 224.79 | died ≈ 227.1 | top | straight up from x 276, left of C1 |
| a2 | 228.51 | died 237.27 | pit | walked off F3's right end, x 641. Never jumped from F3 |
| a3 | 238.61 | fell 239.8, died in the gap | pit | walked into gap 1, x 379 |
| a4 | in the recording gap | died c05 7.01 | pit | F4 hole: stood on its right edge (x 819), stepped left |
| a5 | c05 8.65 | died 15.70 | pit | F4 hole opened under him, x 810 |
| a6 | 17.91 | died 19.61 | pit | jump from F1 too long, gap 2, x 507–527 |
| a7 | 21.31 | died 24.72 | pit | walked off F3, x 641 |
| a8 | 26.19 | died ≈ 34.7 | top | jumped from x 764 over the hole, **through C4** |
| a9 | 36.89 | died ≈ 40.9 | top | took off from x 573 on F3: C3 did not slide, out at x 616 |
| a10 | 42.95 | died ≈ 43.55 | top | x 267 → 287, left of C1 |
| a11 | 45.34 | died ≈ 48.9 | top | C3 slid, but he steered right past it, x 673 |
| a12 | 50.22 | died ≈ 58.7 | top | from x 753, through C4's right edge, x 850 |
| a13 | 62.57 | died ≈ 68.3 | top | second jump from F3, steered right too early, x 679 |
| a14 | 70.43 | died 76.83 | pit | landed at x 776 on the edge of the opening hole |
| a15 | 78.31 | died ≈ 80.95 | top | from x 476, between C1 and C2 |
| a16 | 82.42 | died 97.14 | pit | walked off the shrunken F6, x 1196 |
| a17 | 98.81 | died ≈ 101.05 | top | from x 441, steered too late for C2, x 479–487 |
| a18 | 102.93 | **cleared 118.44** | door | |

Pits 8 (a2–a7, a14, a16), top 9. Death to next standing: 1.3–2.2 s, once 3.75 s (a12).

### Solution (owner, a18, c05 s)

1. 103.13 Right, **103.47 Jump** at x 333. Bump under C1 at x 356, then Right. Lands F2 104.54, x 441.
2. **104.74 Jump**, Right from 104.84. Bump under C2 at x 496. Lands F3 105.81, x 559.
3. Walk to x 599. **107.11 Jump** straight up: C3 slides in and stops him. Lands 108.18 on the same spot.
4. **108.45 Jump** again, Right only from 108.71, at the moment of the bump (x 610). Falls past the slid block. Lands F4 109.52, x 701.
5. 109.72 Right: the hole opens at once. Stop at **x 741**, 33 px before it. Wait until it has closed (111.52).
6. 111.62 Right, walk over the closed place to x 901.
7. **112.86 Jump**, bump under C5 at x 947. Lands F5 113.93, x 993. Walk to x 1044.
8. **114.93 Jump**, bump under C6 at x 1081; F6 shrinks meanwhile. Right is released 115.33–115.73, then short Right. Lands 116.00, **x 1171**, on the one-cell rest of F6.
9. **117.40 Jump**, Right from 117.57 to 118.07. Bump under C7 at x 1213. Falls onto the door, gone **118.44**.

**Tightest margins**
- Step 9: the bump under C7 at x 1213, only 4 px inside the block's left edge (1209). Bumps down to 2 px outside an edge were still caught (a16, x 487 under C2); 8–10 px outside was not (a17, x 479). So ≈ 6–14 px, **0.03–0.06 s** of steering.
- Step 8: landing x 1171, 12 px inside F6's right end (1183), ≈ 20 px to the point where he slides off, ≈ 0.08 s.
- Step 2: bump 8 px inside C2.

The rule for every jump: 0.30 s after the press, Nib's centre must be under a solid block.

### Observation versus inference

- **Solid:** the Jump rule, the curve up to the bump, the fall cap, the layout, C3's slide, F4's opening, closing and trigger zone, both kinds of death.
- **Few samples:** C4 as a ghost (2; a8 is unambiguous, he is drawn inside the block), F6's shrink (2), door (1).
- **Inference, C3:** the trigger is the jump, not a place. Counter-examples: a2 and a7 walked on F3 at x 601–641, a7 fell through x 601–624 down to the floor, a9 crossed x 593–616 while rising high up, all without a slide. An "upward through a low zone" trigger would look the same. The limit lies between take-off x 573 (no) and 593 (yes).
- **Inference, F6:** position (≈ 1070) or time after the F5 jump (≈ 0.27 s) both fit; both jumps started at x 1044. Standing on F5 does not fire it.
- **Inference, purpose:** C3 saves the first jump from F3 but opens the sky over the left half of F4. Jumping over the F4 hole is the bait: the block above it is the ghost. The answer is to wait.

**UNKNOWN**
- Is C4 a ghost from the start, or only after C3 has slid or F4 has opened? Both passes came after both events.
- Is C3 solid at its rest place? Nobody reached it before it moved. At x 633 he was under its left edge, but it had already slid.
- What happens on top of the blocks? Nobody landed there; he always left the screen first.
- Exact height of the top kill line, and the true apex without a ceiling.
- F4 trigger: exact left limit (701.4 no, 710 yes), exact height, and whether crossing from the right side would fire it.
- Does the closing hole push or kill Nib? Nobody was in it.
- Would C3 slide for a jump from x < 593 or > 633 on F3?
- Exact door box.
