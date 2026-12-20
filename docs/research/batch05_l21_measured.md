# L21 measured mechanics (reference), 2026-12-19

Claude plays the reference game (`com.unept.leveldevil`, v1.6.0 on the OPPO) itself: owner's instruction of
2026-12-19 (the owner is away). Every attempt is a QaPlay run `l21sN_aM` in `~/qaplay-runs/batch05/` (not in git);
the attempt log is `~/qaplay-runs/batch05/attempts.jsonl`. No Skip Stage, no rewarded ad, nothing bought. It is not a
spec.

Reference L21 = Part 2 map ("LEVEL DEVIL-er"), **door 5** (the yellow door after doors 1–4). Map death counter
before L21: 694.

## Method and units

- Coordinates are **screen px** of the 1600 × 720 landscape screen (the game's play area is x ≈ 440–1160 in L21 S1;
  the side bands are frame). Times are run ms of the named run (± 1 capture frame, 100–150 ms at `--every 3`).
- Nib in L21: ≈ 14 × 40 px (same size as in L16–L20). Movement: see "Nib movement in L21" below (re-measured
  2026-12-20: walk ≈ 137 px/s, jump = a straight 48-px rise; the earlier note "slower-looking because the room is
  drawn smaller" was wrong: Nib's size and the screen scale are the same as in L20).
- Death: burst, the HUD disappears, **no caption**; a tap restarts (or it restarts by itself). After a few deaths a
  **"Skip >>" button** shows at the top right: never used. The reference restart button is at screen (293, 48)
  (our game's is elsewhere).
- Colours L21: air (200, 218, 145) light green, terrain (47, 130, 115) teal, side bands (158, 175, 115).

---

## Nib movement in L21 (re-measured 2026-12-20, after the owner's hand play of our Level 021)

The owner played our Level 021 on the OPPO: traps fine, but walking and climbing "feel different". Measured again
from the captures with one method for L21 and L20 (scripts in the session scratchpad: dark-pixel component tracking,
HUD band excluded; screen px of the 1600 × 720 landscape screen, ± 3 px at the 0.35 capture scale).

| | Reference L20 (Part 1) | Reference L21 (Part 2) | Ours (P-S2, all stages incl. Level 021) |
|---|---|---|---|
| Nib size | 14 × 40 (26 wide in the run pose) | 14 × 40, **no run pose** (stays 14 wide while walking) | collider 24 × 36 pt |
| Walk, key held | **≈ 242–246 px/s** (l20s1_a1: 479 → 1213 in 3.0 s) | **≈ 137 px/s** steady (133–139 in l21s1_a10/13/15/16/17, l21s2_a7/a9; 126–132 when the start is counted) | 244 pt/s |
| Jump | ballistic arc (earlier batches: ≈ 58–63 px head rise, ≈ 0.43–0.47 s, running jump ≈ 105 px) | **straight rise of one 48-px cell**: 0 → 6 → 17 → 26 → 37 → 46 → 48 px at 33 ms steps, done in **0.165–0.205 s**, then stands; no overshoot, no fall-back, **dx 0** (62 jumps in the owner's c01/c02, all 48.5 ± 3 px; scripted l21s1_a10/a17 the same) | ballistic: 16 → 30 → 41 → 48 → 53 → 55 → 55 → 51 → lands on +48 at ≈ 283 ms (apex 60 pt) |
| Jump with no cell above | — | a 4-px bump (≈ 0.15–0.2 s) | full 60-pt jump |
| Fall | as ours (P-S2 was fitted to it) | ≈ 600 px/s after ≈ 0.2 s (c02 165.9 s: 574 px in 1.04 s, 20 px per 33 ms) | 2596 pt/s², cap 600 |

Per stage, same tool (`nib_motion.py`; owner's chunks: S2 c01 18–84 s, S3 c01 84–241 s, S4 c02 84–150 s, S5 c02
160–185 s; S1 = the scripted runs), so the movement is **the whole level's**, not one stage's:

| L21 stage | Walk p90 / max (px/s) | Cell hops (n, rise, time, dx) | Ballistic jumps |
|---|---|---|---|
| S1 (scripted a10–a17) | 133–141 | 21, 48.0–48.6 px, 199–201 ms, dx 0 | 0 |
| S2 (owner) | 139 / 140 | 15, 48.6 px, 168 ms, dx 0 | 0 |
| S3 (owner) | 132 / 137 | 62, 48.6 px, 168 ms, dx 0 | 0 |
| S4 (owner) | 141 / 142 | 22, 48.6 px, 170 ms, dx 0 | 0 |
| S5 (owner) | – (few walks) | 10, 48.6 px, 234 ms, dx 0 | 0 |

(The owner's walks have lower medians, 114–129 px/s, because he taps; p90 / max is the top speed.)

Reading: L21's Nib walks at ≈ 0.56 × the Part 1 speed and climbs in cell-sized straight hops instead of jumping;
falling is the same. Not one horizontal jump (a jump that carries Nib sideways) was seen in L21. Whether this is the
whole of Part 2 or only L21 is **UNKNOWN**: measure it in L22–L25 (every stage: one held walk, one jump on open
ground, one jump under a cell).

## S1 (invisible stairs up a toothed shaft; a spiked block that rises after Nib)

Layout (rest, `l21s1_rest.png`): lower room x 440–1160, y 480–720 (floor invisible at the start block's top);
Nib spawns on a 48 × 48 terrain block at x ≈ 584–632 (feet y 576). A **spiked block** (≈ 218 × 64, teeth on all
four sides) floats at x ≈ 862–1080, y ≈ 560–624. Above the lower room's ceiling (y 480) a **shaft** x ≈ 880–1064
leads up to a top corridor (y 0–144); the door stands on the upper-left block (x ≈ 490–530, floor y 144). In the shaft:
lower-left block y 432–480 with teeth pointing right (tips x ≈ 998); a middle tooth from the right wall y 288–336
(tips x ≈ 938); upper-left block bottom y 192 with teeth at y 144–192 (tips x ≈ 998).

| R-ID | Trap | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R21-1-1 | **Invisible ledge** | – | A jump from the start block lands on an invisible floor at y ≈ 528 just under the lower room's ceiling, x ≈ 600–1150. Walking there does not rise into the shaft | a4, a5, a7 |
| R21-1-2 | **Invisible stairs** in the shaft | – | Invisible 48-px steps: (x ≈ 1032, y 480) → (1032, 432) → walk left onto the lower-left block top (943, 432) → (943, 384) → step left → (894, 336) → (894, 288) → walk right onto the middle tooth's top (1032, 288) → (1032, 240) → (1032, 192) → (1032, 144) = top corridor | a10–a16 |
| R21-1-3 | Teeth in the shaft | contact | Lower-left teeth (tips x ≈ 998, y 432–480) kill a jump from the ledge at x ≈ 990 (a6) or a step left at y 480 (a15); the middle tooth (tip x 938, y 288–336) kills a straight jump from (943, 384) (a12) | a6, a12, a15 |
| R21-1-4 | **Rising spiked block** (chaser) | Nib reaching the y 288 step on the left column (x ≈ 894); in a13 at ≈ 10.6 s, in a16 ≈ 8.3 s: position, not a clock | Rises from the lower room **through the terrain** up the shaft at ≈ 140 px/s, surfaces in the top corridor ≈ 4.5 s after the trigger and stops there at x ≈ 868–1066 (the corridor's right end). Kills a Nib still waiting in the shaft (a13) or walking left near the shaft top (a16, x ≈ 810 when it surfaced) | a13, a16, a17 |
| R21-1-5 | **Pop-up teeth** before the door | ≈ 0.3 s after the block surfaces (a17 ≈ 12.8 s) | A short row of teeth appears on the corridor floor just right of the door; Nib walking left at that moment was not hit (still to its right) and entered the door after it | a17 (UNKNOWN: exact trigger, size, whether they retract) |

Deaths: a3 (walked into the spiked block), a6, a12, a13 (block), a15 (teeth), a16 (block). 6 deaths, 17 attempts
(several were probes or aborted restarts). Death counter: UNKNOWN (not read this session).

**Solution (Claude, a17, cleared 2026-12-19):** jump onto the invisible ledge; walk right and stop at x ≈ 1020; jump
(480), jump (432); jump-left onto the block (943); jump (384); step left (894); jump (336), jump (288: the block starts
rising); walk right to x ≈ 1032; three jumps (240, 192, 144) with ≈ 0.62 s per jump; as soon as Nib lands in the
corridor walk left to the door (≈ 3.5 s). Rhythm matters: after the trigger the climb must take ≲ 3 s.

Wrong routes seen: walk right on the floor (spiked block); jump into the shaft from the left (teeth); press the next
jump before landing (the following walk takes Nib into teeth); stop on the left column (the block catches you).

UNKNOWN (S1): the exact trigger height of the block; the pop-up teeth's trigger, size and whether they can be
avoided; whether the ledge continues left of x ≈ 600.

---
## S2 (tunnels dug as Nib moves; saws in the tunnels) — cleared by the owner (2026-12-19, recording `b05_owner_c01`)

Claude's bot runs `l21s2_a1…a10` (7 deaths, not cleared) first, then the owner played (recorded passively, slice
`s21_2` = c01 18–84 s): 2 deaths, clear at c01 ≈ 79 s.

Layout at rest (`l21s2_rest.png`): the whole room is terrain except a 48-px pocket around Nib (x ≈ 730–918, feet
y ≈ 624) and a small pocket with the door at the top (x ≈ 774–918, y ≈ 96–144).

| R-ID | Trap / mechanic | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R21-2-1 | **Tunnel that opens** | walking right (≈ 0.4 s after the press) | The floor pocket extends right to x ≈ 1010 and a vertical shaft opens at its right end (x ≈ 975–1010) up to the top; a saw waits at the shaft's top | a3 |
| R21-2-2 | Invisible steps in the shaft | – | Each jump climbs 48 px (track: feet 620 → 572 → 524 → 476); a further jump from 476 does not rise (invisible ceiling) | a4, a5, a6 |
| R21-2-3 | **Two branches** open left of the shaft | Nib reaching the 2nd step (≈ 3.0 s in a4) | Lower branch y ≈ 483–531 runs left to the room's left edge; a drawn S-connector (x ≈ 587–635, y 433–483) joins an upper branch y ≈ 387–433 that runs back right to x ≈ 920 | a3, a4, a7 |
| R21-2-4 | **Saw down the shaft, then along the lower branch** | ≈ 1.7 s after the branches open | Drops down the shaft, kills a Nib waiting there (a3–a5), then turns left into the lower branch after Nib (≈ 150 px/s, as fast as Nib) | a4, a5, a7 |
| R21-2-5 | **Saw from the left end** | Nib near the left end of a tunnel | A second saw comes in from the left wall (a1 on the floor tunnel, a7 in the lower branch) | a1, a7, a8 |
| R21-2-6 | **Fake connector?** | – | Standing under the drawn connector at x ≈ 600 and jumping only bumps the head (4 px) twice (a10); at x 558 the same (a9). Either the connector is drawn but solid, or it needs another input (UNKNOWN) | a9, a10 |

Walking left from the start extends the floor tunnel left and the left saw kills (a1). Jumping in the start pocket
does nothing.

Owner's play (c01):

| R-ID | Trap / mechanic | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R21-2-7 | **Connector climb** | – | At x ≈ 557 (left of the connector) a jump bumps (as in a9); at x ≈ 606 the owner's jump climbs two invisible steps (feet 477, then 429) into the upper branch (c01 44.3–45.1 s). The bot's jump at x ≈ 606 in a10 bumped: UNKNOWN whether the connector opens only after the saws have parked under it (they park at the connector's foot, ≈ x 590–640) or whether a10 stood 1–2 px off | s21_2 42.7–45.9 s |
| R21-2-8 | **Third tunnel** (Y and loop) | Nib reaching the upper branch's right end | A shaft opens up from the upper branch's right end; above it a loop: a lower horizontal going left, a right vertical, an upper horizontal (≈ 80 px higher in the crop) going left, a left vertical up to the top row, and the top row right to the door pocket | s21_2 52.9–56 s, 66.8–79 s |
| R21-2-9 | **Closing tunnel** (crush) | Nib walking left in the loop's lower horizontal | ≈ 0.8 s after Nib enters it, the corridor re-forms around Nib (terrain moves in) and crushes him (c01 55.6 s) | s21_2 53.0–56.1 s |

Deaths (owner): c01 ≈ 41 s area (first try: the lower branch / saws, death screen at ≈ 37.6 s) and 55.6 s (closing
tunnel). Clear at ≈ 79 s (≈ 60 s after entering the stage).

**Solution (owner):** walk right (tunnel and shaft open), two jumps up the shaft (branches open, the saw drops), walk
left along the lower branch past the connector, come back right to x ≈ 606 once the saws have parked at the
connector's foot (they stop there), jump twice into the upper branch, walk right to its end, climb the new shaft,
take the **upper** loop horizontal left (not the lower one), climb the left vertical to the top row, walk right into
the door.

Wrong routes: walk left from the start (saw from the left); wait in the shaft (saw from above); run to the lower
branch's left end (second saw); jump into the connector from its left side (bump; the saws arrive); take the loop's
lower horizontal (closing tunnel crush).

---

## S3 (shifting maze over a rising cog wall; the near door shaft closes) — cleared by the owner (recording b05_owner_c01/c02)

Slices: `s21_3` = c01 84.0–240.0 s (every 2nd frame, times are c01 ms), `s21_3b` = c02 0–5 s. c02's clock starts
241.9 s after c01's (t0 difference), so c02 t = c01 t − 241.9 s; c01 240.0–241.9 s was **not recorded** (chunk gap).
Measured with `qaplay.py track` (Nib), per-frame 48-px cell maps and column segments (`colseg.py`, teal), and the
on-screen buttons' orange fill (the owner's presses: left x ≈ 228–400, right x ≈ 457–628, jump x ≈ 1214–1385, y ≈ 617–690).

**The S3 room is wider than S1:** play area **x ≈ 200–1400** (teal frame x ≈ 163–200 and 1400–1440, side bands
beyond). The maze is a grid of **48-px cells** (x = 200 + 48·i, i = 0…24; y = 146 + 48·j). HUD ■■■□□ (stage 3 of 5);
"Skip >>" shown at the top right (never used).

Layout at rest (`s21_3` 99.99 s; `.` air, `#` terrain, D door):

```
y   2  ###########...###########   top opening x 728–872 (to the screen top)
y  50  ##########..D..##########   door pocket x 680–920; door x ≈ 774–826 standing on the block top (y 94)
y  98  ##########.###.##########   door block x 729–871; two door shafts x 680–728 and 872–920 (y 98–146)
y 146  .........................   top corridor x 200–1400, floor y 191
y 194  .###.#.###########.#.###.   shafts x 200–248, 392–440, 488–536, 1064–1112, 1160–1208, 1352–1400
y 242  .....#.###########.#.....   side pockets x 200–440 / 1160–1400, floor y 289
y 290  ##.#.#.............#.#.##   row C x 489–1111 (floor 334); outer shafts x 297–343 / 1257–1303 start here
y 338  ##.#.###.#######.###.#.##   row C → row D shafts x 584–632, 968–1016
y 386  ##.#.................#.##   row D x 391–1209 (floor 431)
y 434  ##.#.#######.#######.#.##   shafts x 392–440, 776–824, 1160–1208 (and the outer ones)
y 482  .........#.....#.........   row E x 200–631 / 680–920 (middle box) / 969–1400, floor 529
y 530  .###.###.#.###.#.###.###.   shafts x 200–248, 392–440, 584–632, 680–728, 872–920, 968–1016, 1160–1208, 1352–1400
y 578  .........................   bottom band y 577–720: invisible floor y ≈ 626
```

Nib spawns on a 52 × 48 terrain block x ≈ 774–826, y 623–671 (feet 620). Walk: ≈ 110 px/s measured (A9: x 1374 →
750 in 5.64 s with Left shown pressed throughout). Respawn ≈ 1.1–1.5 s after the burst.

| R-ID | Trap / mechanic | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R21-3-1 | **Invisible floor and invisible shaft steps** | – | The bottom band has an invisible floor at y ≈ 626 (Nib walks at feet 620 over x 414–1183; the cogs rise through it). In every vertical shaft each jump climbs **one 48-px cell**: Nib stands at feet 574, 526, 477, 429, 380, 334, 286, 237, 189, 143, 94 (cell edges − 4…6), even where both sides are walls (e.g. x 990: 620 → 574 → 526, pause 0.7 s at 574 in A5). A row (96 px) takes 2 jumps | s21_3 102.0–102.5, 126.6–127.6, 148.2–150.0 |
| R21-3-2 | **Rising cog wall** | first input of the life (cogs show at the bottom edge 0.4–0.6 s after the first press: A6 141.80 → 142.26, A9 192.47 → 193.07, A10 214.70 → 215.30) | A row of ≈ 8 large spiked cogs, **Ø ≈ 210 px** (chord 480–691 at x 414, 107.7 s), hubs every ≈ 143 px at two staggered heights ≈ 45–60 px apart (upper ≈ x 437, 722, 1012, 1302; lower ≈ x 297, 586, 874, 1160; ± 15 px), spanning x 200–1400. Rises straight up at **≈ 30 px/s** (A3: y 717 → 560 in 5.35 s; A6: 717 → 191 in 17.3 s), drawn in the terrain colour and **passes through terrain**; contact kills. Reaches the top corridor floor (y 191) **≈ 16–17.5 s** after it shows (A6 +17.3, A8 +16.6, A9 +15.8, A11 +16.0…16.85). Gone on respawn, restarts with the next first input | s21_3 all attempts |
| R21-3-3 | **Middle box seals** | Nib in row E's middle box (x 680–920) reaching x ≈ 786 (under the shaft x 776–824), 87.09 s | In one frame (≤ 70 ms) the shaft up (x 776–824, y 434–482) and both shafts down (x 680–728 and 872–920, y 530–578) turn to terrain: Nib is shut in the box; triggers R21-3-4. Resets on death | s21_3 87.09 (A1) |
| R21-3-4 | **Cog wall doubles its speed** | R21-3-3, R21-3-6 or R21-3-8 firing | Rise ≈ 30 → **≈ 60–65 px/s** for the rest of the life (A1 from ≈ 87.3: 608 → 505 in 1.57 s; A3 from ≈ 106.9: 514 → 320 in 3.2 s; A5 from ≈ 136.7: 400 → 154 in ≈ 4.5 s; A7 from ≈ 168.0; A10 from ≈ 220.6). Never seen in a life without one of those traps | s21_3 col x 414 / 1183 |
| R21-3-5 | **Blinking shafts above row E** | Nib entering the column x 392–440 or 1160–1208 at row-E height (walking along row E, or coming up from the bottom band) | **Both** cells x 392–440 and 1160–1208, y 434–482 turn to terrain for **≈ 1.5 s** (1.46–1.54 s), then reopen. Times: 94.11–95.65 (Nib x ≈ 431), 104.14–105.67 (x 1163), 115.83–117.34, 129.17–130.70, 145.89–147.43, 165.94–167.48 (Nib still in the shaft below, y 543), 176.43–177.90, 196.35–197.89, 218.44–219.91, 229.94–231.40. Not lethal: it costs 1.5 s | s21_3 |
| R21-3-6 | **Outer shafts seal at the top** | Nib climbing the outer shaft x 297–343 or 1257–1303 to feet ≈ 380–400 | Both outer shafts' top cells (y 290–338) turn to terrain and, at the same x, the cells y 194–242 above the side pockets turn to air (decoy openings, never used). Nib is stuck at feet 380 under the new cap; triggers R21-3-4. Times 106.88 (A3, x 1277), 167.94–168.01 (A7, x 1277), 220.64 (A10, x 317) | s21_3 105.7–110.4, 167.1–171.0, 219.7–224.4 |
| R21-3-7 | **Shaft swap row C → top corridor (lure)** | Nib reaching row D and going on: walking left past x ≈ 1090 on row D (A4 120.14, A5 133.04) or climbing past feet ≈ 380 in the x 392–440 / 1160–1208 shafts (A6 149.10, A8 180.18, A9 199.63, A11 233.34) | The two shafts x 488–536 and 1064–1112 (y 194–290, row C to the top corridor) close and a **middle shaft x 776–824, y 194–290** opens, straight under the door. Not lethal by itself | s21_3 (exact trigger UNKNOWN) |
| R21-3-8 | **Checkered column** | Nib jumping from row C (x 797) into the middle shaft (136.65) | Within ≈ 0.1 s the column x 776–824 turns into alternating cells: y 290–338 (the corridor cell under Nib) and y 146–194 (top corridor, over him) become terrain, y 98–146 (middle of the door block) and y 338–386 become air: Nib is shut in y 194–290 (feet 237, 7 jumps in 2 s do nothing); triggers R21-3-4. Death 139.2 | s21_3 136.25–139.4 (A5) |
| R21-3-9 | **Cap over the side pocket** | Nib arriving in the side pocket (feet ≈ 290) by the shaft x 392–440 or 1160–1208 | Both cells x 392–440 and 1160–1208, y 194–242 turn to terrain and stay: no straight climb to the top corridor; the way on is the outer column x 200–248 or 1352–1400 (2 jumps). Times 149.90 (Nib feet 289 at 149.90), 180.98, 200.49, 234.21. Not lethal | s21_3 |
| R21-3-10 | **The near door shaft closes** | Nib on the top corridor coming within ≈ 25–35 px of a door shaft: from the left at x ≈ 646 (159.32), from the right at x ≈ 943–950 (188.00, 206.94) | That shaft's cell (x 680–728 or 872–920, y 98–146) turns to terrain; the **far** shaft stays open. A11: the left shaft was already closed at c02 0.08 s (closed during the unrecorded gap, Nib came from the left) and Nib climbed the right one. Costs the walk to the far shaft (≈ 190 px, ≈ 1.7 s) | s21_3 159.3, 188.0, 206.9; s21_3b 0.08 |

Every maze change happens within one capture frame (no animation, no telegraph seen) and every change resets at the
respawn (cell maps back to rest at 89.75, 99.66, 110.75, 123.42, 140.19, 161.26, 172.16, 190.87, 211.96, 225.59 s).

Deaths: **10 deaths, 11 attempts** (A1 began ≈ 82.9 s in the c01 overview, before the slice). Burst times and causes:

| # | Death (c01 s) | Route / cause |
|---|---|---|
| A1 | 88.6 | Up the x 703 shaft into row E's middle box, walked right → box sealed (R21-3-3), cogs ×2 reached y ≈ 529 |
| A2 | 98.3 | Row E left, stood 3.1 s at x 317 (no press 94.9–98.26) → cog crown reached feet 526 (normal speed, ≈ 7.6 s after it showed) |
| A3 | 109.4 | Row E right → outer shaft x 1277, sealed at 380 (R21-3-6), cogs ×2 |
| A4 | 121.8 | Row D left to x 943–959, jump at x ≈ 960 just left of the shaft x 968–1016 → cogs reached row D (≈ 10.2 s) |
| A5 | 139.2 | Row D → shaft x 990 → row C left → middle shaft at x 797 → checkered column (R21-3-8), cogs ×2 |
| A6 | 159.8 | Left route to the top corridor, walked right; left door shaft closed at 159.32 (R21-3-10); cogs reached y 191 at x ≈ 703 |
| A7 | 170.9 | Bottom band right → x 1183 → outer shaft x 1277, sealed (R21-3-6), cogs ×2 |
| A8 | 189.8 | Right route to the top corridor, walked left; right door shaft closed at 188.00; cogs caught Nib at x ≈ 811 (80 px short of the left shaft) |
| A9 | 208.9 | Same as A8, faster; jumped at x ≈ 736 (just right of the left shaft x 680–728) → cogs at y 191 |
| A10 | 224.4 | Bottom band left → x 414 → row E → outer shaft x 317, sealed (R21-3-6), cogs ×2 |
| A11 | – | **cleared**: door entered at c02 1.76 s (= c01 ≈ 243.65 s) |

Time from first entry (spawn seen at ≈ 82.9 s in `b05_owner_c01_ov`) to the clear: **≈ 161 s**. A11 itself: first move
≈ 226.2 s → door 243.65 s = **≈ 17.4 s**, with the cogs reaching the top corridor at x 680–728 at 242.85, x 776–824 at
243.28 and x 872–920 at 243.65 (the cell Nib had just climbed out of): **margin < 1 s**.

**Solution (owner, A11; mirror route on the right also reaches the top corridor, A8/A9):** walk left from the spawn
to x ≈ 606 (≈ 1.4 s), 2 jumps up the shaft x 584–632 onto row E (feet 526); walk left — at x ≈ 431 the shafts above
row E blink shut (R21-3-5): walk on to x ≈ 317 and come back to x 414 once it reopens (1.5 s; 229.9 → 232.1 s); 5
jumps up the x 392–440 shaft through row D (shaft swap R21-3-7 fires, ignore it) to the left pocket (feet 286, 234.3 s;
the cap R21-3-9 closes above); walk left to x ≈ 223, 2 jumps up the outer column to the top corridor (feet 189,
236.7 s); walk right along the whole corridor **past** the left door shaft (it closes as Nib nears it, R21-3-10) to x
≈ 894 (≈ 242.0 s); 2 jumps (feet 143, 94) up the right door shaft, walk left onto the door block, door at x ≈ 817
(c02 1.76 s). Rhythm: no pause anywhere except the 1.5-s blink; the whole climb has ≈ 16.5 s before the cogs fill
the top corridor.

Wrong routes seen: into row E's middle box (sealed, A1); waiting anywhere (A2); the outer shafts x 297–343 / 1257–1303
(sealed, A3, A7, A10); row D → row C and the middle shaft under the door (lure, checkered column, A5); missing the
shaft x 968–1016 on row D (A4); taking the near door shaft — it closes, and the walk to the far one plus the climb has
to fit before the cogs arrive (A6, A8, A9).

UNKNOWN (S3):
- The exact trigger zones of R21-3-3 (x ≈ 786 or the whole box?), R21-3-7 (row D past x ≈ 1090 vs. a height
  line at feet ≈ 380) and R21-3-10 (distance ≈ 25–35 px from the shaft edge, from 3 samples).
- Whether the speed-up stacks if two sealing traps fire in one life (never seen), and whether it is tied to the seals
  or to entering their shafts.
- Whether the cogs turn (low resolution: not measurable), their exact hub positions (± 15 px) and count (8 seen).
- Whether the decoy openings of R21-3-6 (y 194–242 at x 297–343 / 1257–1303) and the hole in the door block
  (R21-3-8, y 98–146) are usable, and whether the shafts x 488–536 / 1064–1112 can be reached before the swap.
- Whether the invisible bottom floor spans x 200–391 and 1209–1400 (Nib only seen at x 414–1183).
- The first input of A1 (before the slice; cogs showed at ≈ 83.6 s) and the 240.0–241.9 s chunk gap of A11 (the left
  door shaft's closing time and Nib's walk x 606 → 871 are not recorded).
- Whether Left was held or tapped (the button fill flickers every 0.2–0.27 s); hence the walk speed (≈ 110 px/s) may
  be below the real top speed.
- Death counter: not read.

### Design notes for our Level 021·3

(a) **Reusable parts.** `SawBlade` already has `steps` with "to" at a "speed", `fire_with` a `FirstInput` (L16 S4: saws
start on the first input), `behind_terrain`, and `boost_with` / `boost_speed` (L18 S5: the saw wall speeds up): 8
large saws moving up at 30 px/s are the cog wall, boosted to 60–65 px/s. The cell changes are `MovingBlock` with
`start_hidden` + "snap"/"show"/"hide" steps and `trigger_rect` (blinking shafts = show, wait 1.5, hide; seals, caps and
the near door shaft = show for good), drawn by `BlockVisual` in the terrain look so they read as real walls. Cells
that open (the middle shaft, the checkered column, the decoy holes) = `MovingBlock`s that start shown and hide.
Invisible 48-px steps and the invisible bottom floor = `HiddenPlatform` (one-way, `reveal` NEVER as in S1/S2).

(b) **New engine work.** `boost_with` follows **one** NodePath; the cog wall needs several sources (box seal, two
outer-shaft seals, checkered column): an array of boost sources (or a small relay node). The near-door-shaft rule
("whichever of two shafts Nib approaches first closes") needs either a direction-aware trigger or two mutually
exclusive `MovingBlock`s (the first fired disarms the other). Saws drawn **in the terrain colour, over the terrain**
(the reference cogs merge with the walls) is a new SawBlade look if we want it; otherwise our normal saw art is
clearer and fairer.

(c) **Proposed ADDED traps** (Reference-first, Additive Difficulty Upgrade: all ten reference traps stay as measured):
1. **Fake wall in the top corridor.** When the near door shaft closes (R21-3-10), a terrain-look block appears
   across the corridor halfway to the far shaft; it has no collision (walk through). Deception only, no timing:
   after one death the player knows to keep walking. Keep the cog budget so that a run that does not stop still
   has ≈ 1 s margin (the reference margin was < 1 s).
2. **Second blink on the outer column.** When Nib reaches the side pocket's outer end (x 200–248 / 1352–1400), the
   cell above blinks shut for 1.0 s like R21-3-5, then reopens. Same rule the player has already learned on row E;
   compensate by slowing the cog wall by the same 1.0 s over the whole rise (≈ 30 → 28 px/s).
3. **Teeth under a blinking cell.** While a row-E cell is shut (R21-3-5, 1.5 s), a short visible tooth row shows on
   its underside: walking under is safe, jumping into it kills. Readable at a glance (visible teeth), punishes only
   jump-spamming into a closed shaft, no pixel precision.

---

## S4 (teleport stamps chain; the door slides toward a spiked end; spiked room and growing gear as wrong routes) — cleared by the owner (recording `b05_owner_c02`)

Owner's play, recorded passively, slice `s21_4` = c02 84–150 s (every 2nd frame, ≈ 67 ms; times below are c02 ms).
An ad is closed before ≈ 86 s and another starts after ≈ 149 s. 3 attempts, 2 deaths, clear at c02 147.9 s.
Inputs are read from the on-screen buttons (they fill orange while held): Left x ≈ 224–396, Right ≈ 457–629,
Jump ≈ 1209–1381, all at y ≈ 621–693. The owner moves in short taps, so walking averages ≈ 128 px/s.

**The room is wider than in S1:** the S4 play area is x ≈ 160–1440 (side bands outside), not 440–1160.

Layout at rest (c02 87.0 s; coordinates are screen px, ± 6 px; "stamp" = the concentric-squares teleport block):
- **Corridor A (top):** x 440–1063, y 143–191. Stamp **A** at its right end, x ≈ 1020–1063, y ≈ 146–188.
- **Corridor B:** y 240–289. Left part x 440–777 = the **start pocket**: Nib spawns at x 743–760, feet 289.
  Stamp **B** at its left end, x ≈ 446–486. A terrain wall x 777–826. The **door** (grey, ≈ 40 × 43) at x 829–871,
  right of the wall. Right part of B: x 871–1217 open, then a **spiked end** x ≈ 1217–1354: rows of teeth on the
  ceiling (y ≈ 240–251) and the floor (y ≈ 274–289), ≈ 23 px left free (Nib is 40 tall), wall at x ≈ 1354.
- A and B are **not connected at the start**: terrain y 191–240 everywhere.
- **Spiked room S** (empty, closed): x 489–631, y 337–480.
- **C-shape** (closed, left): lower arm x 297–440, y 480–531; vertical x 394–440, y 431–480; upper arm x 297–440,
  y 383–431 with stamp **C** at its left end, x ≈ 300–343, y ≈ 389–426.
- **Corridor D:** x 680–1160, y 337–383. Stamps **D-left** x ≈ 686–726 and **D-right** x ≈ 1117–1160.
  A dead-end **shaft** x 966–1011 hangs from D down to y 531.
- **Lower maze:** corridor **E** x 731–920, y 434–480 with stamp **E** at its left end, x ≈ 737–771; a left vertical
  x 874–920 from E down to the **bottom corridor** x 874–1114, y 577–623; a right vertical x 1067–1114 up to the
  **lower-right arm** x 1067–1257, y 480–531; a **far-right shaft** x 1209–1257 from that arm up to y 337, with
  stamp **F** at its top, x ≈ 1214–1254, y ≈ 343–380. A wall x 1160–1209 separates F from D-right.
- Every vertical passage is climbed with 48-px jumps that stop on invisible steps (as in S1 / S2): the A–B
  connector (step at feet 237), the C vertical (477), the shaft (477, 429), both maze verticals (574 / 477, 526 /
  429), the far-right shaft (477, 429).

| R-ID | Trap / mechanic | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R21-4-1 | **Connector A–B opens** | Nib walking left in the start pocket, left edge ≲ 511–515 (≈ 25 px before stamp B) | Terrain at x 583–631, y 191–240 opens in ≈ 0.13 s, sliding open from x 611 to 583: c02 89.67 (att 1), 95.09 (att 2), 121.30 (att 3), each at the frame Nib's left edge reaches 500–511. Closed again at every restart (92.75, 119.03). Climb at x ≈ 606: jump to an invisible step (feet 237), jump to A (feet 189) | 89.4–89.8, 95.0–97.1, 121.2–122.9 |
| R21-4-2 | **Stamp B → spiked room** (death trap) | touching stamp B (Nib's left edge ≈ 490) | Teleport (dots fly to the room, 89.74–90.41); Nib reforms at the room's centre, box x 551–566, feet **431** (room floor 480), and does not fall for 0.5 s (invisible floor or no gravity: UNKNOWN). 0.06–0.13 s later (90.54–90.61) **teeth grow on all four walls**, ≈ 14 px inward: free space x 503–617, y 351–466, no exit. The owner walked right and died when Nib's right edge reached ≈ 610 (91.01) | 89.6–91.1 (att 1) |
| R21-4-3 | **Teleport stamps** (common rule) | contact (Nib's edge within ≈ 0–4 px of the stamp) | Nib dissolves into dots that fly to the exit; he reforms **0.62–0.75 s** after the touch (6 uses measured), standing, with no speed. A stamp is not solid. Stopping ≈ 20 px before stamp B (att 2 and 3, left edge 506) does not teleport | all teleports |
| R21-4-4 | **Sliding door** (timer) | Nib walking right in corridor A, at x ≈ 750 (98.3–98.5 in att 2, ≈ 124.3 in att 3): above the spawn point | The door slides right along B's right part at a constant **≈ 15 px/s** (829 → 1120 in 19.5 s; 831 → 1191 in 24.0 s) toward the spiked end. Its right edge reaches the teeth (x ≈ 1217) ≈ 22.6 s after the trigger. It keeps sliding after Nib enters (left edge 1191 at 148.45). Reset to x 829 at every restart. The owner entered it at 147.9 (door left edge ≈ 1174), 23.6 s after the trigger | 98.3–118, 124.3–148.5 |
| R21-4-5 | **Stamp A → C-shape** | contact | Nib reforms at the C's lower arm, left end: box x 311–326, feet 529 (101.59; 127.2 in att 3) | 100.85–101.6, 126.4–127.2 |
| R21-4-6 | **Stamp C → shaft bottom** | contact (after climbing the C vertical, 2 jumps) | Nib reforms at the bottom of the shaft under D: box x 983–1000, feet 529 (104.39; 131.9–132.0 in att 3). Three jumps (477, 429, 380) bring him into D | 103.66–104.4, 131.3–132.0 |
| R21-4-7 | **D stamps: the first use loops back** | contact | The **first** D stamp used, whichever side, sends Nib back to the shaft bottom (990, 529): att 2 D-right (107.55 → 108.22); att 3 D-left (136.3 → 136.96). The **second** D use sends him to the **bottom corridor** (box x 983–1000, feet 623): att 2 D-left (113.05 → 113.67); att 3 D-right (139.63 → 140.43). Rule (shared use count, or per-stamp toggle) not separable from 2 runs: UNKNOWN | 107.5–108.3, 113.0–113.8, 136.3–137.0, 139.6–140.5 |
| R21-4-8 | **Corridor E: blocked stamp** | – | Walking left in E with Left held 116.6–117.9, Nib stops at left edge **789** (x 789–806): an invisible wall ≈ 15–18 px right of stamp E (its right edge ≈ 771–774). Stamp E is never touched; whether it works at all: UNKNOWN | 116.0–117.9 (att 2) |
| R21-4-9 | **Growing spiked gear** (E's chaser) | Nib walking left in E: it appears ≈ 0.6 s after Nib passes x ≈ 900 (at 116.6, Nib at x 791–806) | A terrain-coloured spiked disc with a small light square at its centre, centre fixed at ≈ (897, 457) = the E / left-vertical junction, i.e. behind Nib. It rotates and its radius grows ≈ 11 → 88 px in 1.3 s (**≈ 60 px/s**), drawn over the terrain (it eats into D's floor from 117.6 s). It reaches Nib at the invisible wall at 117.9: death. Not present in att 1 / att 3 (Nib never entered E) | 116.6–118.1 (att 2) |
| R21-4-10 | **Stamp F → B's right part** (the way to the door) | jump into stamp F from the far-right shaft's 2nd step (feet 429) | Nib reforms right of the wall in corridor B: box x 840–854, feet 289 (144.71 → 145.38). From there only a walk right to the sliding door | 142.7–145.4 (att 3) |
| R21-4-11 | Spiked end of B | contact | Static teeth on the ceiling and floor of B from x ≈ 1217; the door slides into them. What happens to a door that has fully entered the teeth (stops? is destroyed? can still be entered?): UNKNOWN | rest, 147.9–148.5 |

Deaths: **2 deaths in 3 attempts.**
1. c02 91.01 — att 1: walked into stamp B, teleported into the spiked room, walked right into its teeth (R21-4-2).
2. c02 117.9 — att 2: bottom corridor → left → up into corridor E; blocked by the invisible wall before stamp E
   (R21-4-8), caught by the growing gear behind him (R21-4-9).

Each death: dots burst, the screen shakes ≈ 0.6 s (91.0–91.6, 118.0–118.5); the HUD squares (■■■■□) stay on
screen; Nib reforms at the spawn 1.1–1.8 s later (92.82, 119.03). Whether the owner tapped Restart: UNKNOWN.
First entry (Nib appears 86.48) to clear (door entered 147.9): **61.4 s**; the clearing attempt 119.03 → 147.9 =
28.9 s.

**Solution (owner, att 3):**
1. Spawn (751, 289). Walk left and **stop short of stamp B** (left edge 511, ≈ 25 px before it): the A–B connector
   opens (121.30).
2. Walk right to x ≈ 606; jump (feet 237), jump (feet 189, corridor A) (122.3–122.9).
3. Walk right along A. At x ≈ 750 the door starts sliding (≈ 124.3): from here **≈ 22–23 s** to reach it.
4. Touch stamp A (126.4) → C's lower arm (127.2). Walk right to x ≈ 414, two jumps (477, 429), walk left to
   stamp C (131.3) → shaft bottom (132.0). (The owner hesitated ≈ 2.5 s in the C.)
5. Three jumps into D (134.2). Use one D stamp (left, 136.3) → back at the shaft bottom (136.96). Climb again
   (138.7) and use the other D stamp (right, 139.6) → bottom corridor (140.43).
6. Walk **right** to x ≈ 1086, two jumps (574, 526) into the lower-right arm (142.6), walk right to x ≈ 1230, two
   jumps in the far-right shaft (477, 429, 144.44), a third jump into stamp F (144.71) → B's right part (145.38).
7. Walk right after the door (it is at x ≈ 1149 then, moving away at 15 px/s) and enter it at 147.9
   (door left edge ≈ 1174, ≈ 40 px before the spiked end).

**Wrong routes seen:** touching stamp B (spiked room, death 1); from the bottom corridor going **left** up into E
(blocked stamp + growing gear, death 2); the first D stamp is a loop back to the shaft bottom (costs ≈ 3 s of
the door's budget, no death). Not seen but implied: too slow a chain loses the door to the spiked end (UNKNOWN
what then).

UNKNOWN (S4):
- R21-4-7 rule: shared use count of the two D stamps vs per-stamp toggle vs fixed order.
- Whether stamp E teleports at all (invisible wall before it); what would happen in E if Nib waited at the junction.
- The gear's maximum size and whether it moves; whether it can be outrun back down the left vertical.
- The spiked room: whether Nib standing still survives (teeth stable 90.61–91.0, no shrink seen); invisible floor
  at feet 431 or hover.
- The door at the spiked end: hard deadline or not; what happens when it is fully inside the teeth.
- The exact door-trigger x in A (measured 750 ± 30) and the connector trigger x (left edge 500–515).
- Whether stamps A, C, F also change exits on a second use (each used once per attempt).
- Restart tap vs automatic restart.

### Design notes for our Level 021·4

(a) **Reusable parts:** `Teleporter` (`traps/teleporter.gd`: `block_look` concentric-squares stamp, `travel_time`
0.65, `exit_points` per use for a stamp that changes its exit); `MovingExit` (`traps/moving_exit.gd`: one hop with
`hop_linear`, `hop_open` = enterable while it slides, hop_time ≈ 22.6 s for the 15 px/s slide toward the spiked end;
one trigger zone in corridor A at x ≈ 750); `HiddenSpikes` (wall columns ±1, `ceiling`, floor row: four rows for the
spiked room, fired by the stamp B teleport via signal chain); `SawBlade` (`start_hidden`, a `"radius"` step for the
growing gear, `regrow_*` not needed; trigger zone in E); `HiddenPlatform` (`reveal` NEVER) for the invisible steps,
the spiked-room standing floor and the invisible wall in E; `MovingBlock` (`stone = false`, terrain look) or
`ShiftingGap` for the A–B connector that opens; static spike rows (`Spikes`, `interactables/spikes.gd`) for B's spiked end.

(b) **New engine work:** a shared use counter across two `Teleporter`s (D-left / D-right: first use of either →
shaft, second → bottom corridor); `exit_points` is per stamp today. Small: e.g. a `use_group` id. The gear's look
(terrain-coloured spiked disc with a light core, drawn over the terrain) is a new `SawBlade` skin; its kill shape
can stay the disc. Checking whether the door in the teeth must die/vanish (R21-4-11) needs a `MovingExit` end
behaviour if we want one (UNKNOWN in the reference; we can choose "the door sinks into the teeth and the stage
restarts" only with a clear tell).

(c) **Proposed ADDED traps** (Reference-first, Additive Difficulty Upgrade; every reference trap R21-4-1 … 11 kept):
1. **Stamp A dodges once** (Teleporter `steps`, on "approach"): when Nib comes within ≈ 100 px, stamp A slides
   96 px right along corridor A (to x ≈ 1120–1160, the corridor lengthened to match) and stays there. Deception
   without precision: just keep walking; costs ≈ 0.7 s of the door's budget, so the door hop_time grows by 1 s.
2. **A second, slower gear on the right route** (SawBlade, `start_hidden`, `"radius"` step at ≈ 40 px/s, max
   r ≈ 60): it grows at the bottom corridor's left junction (x ≈ 897, y ≈ 600) 0.5 s after Nib reforms there. It
   punishes hesitation and makes "left = gear" readable on the first visit (the same gear as E's); a Nib that
   walks right at once is ≥ 1.5 s clear of it. No pixel precision.
3. **Pop-up floor teeth on the final run** (HiddenSpikes, floor row x ≈ 960–1010 in B's right part, 0.3 s
   wobble tell, fired when stamp F is used): one plain jump on the way to the door. The door's budget grows by
   ≈ 1 s (hop_time + 1 s, i.e. ≈ 14.4 px/s) so the jump never decides the race; after one death the player knows
   to jump there.

---

## S5 (the buttons drive the blocks, not Nib; carried up, pushed right, dropped into the door) — cleared by the owner (recording `b05_owner_c02`)

Owner's play, recorded passively, slice `s21_5` = c02 160–185 s (every frame, ≈ 30 fps; times below are c02 ms).
Before ≈ 160.6 s the devil transition, after ≈ 183.6 s the clear transition. The on-screen buttons light orange
(254, 184, 84) while pressed, so every press is read from the frames (L = left arrow, R = right arrow, J = jump chevron).

Layout at rest (c02 162.4 s, `sheet_162400_165500_3000.png`): one light room, interior x ≈ 537–1063, ceiling y ≈ 97–100,
**no floor** (air down to the screen's bottom edge, y 720). Everything sits on a ≈ 48-px grid (the room is 11 cells
wide; col k = 537 + 47.8 k, row r = 97 + 47.8 r; blocks are drawn ≈ 45–49 px):

- Nib's block (col 4, row 7): x 729–774, y 431–480, floating. Nib on it: x 746–760, y 394–431 (14 × 37).
- Door (col 9): grey panel x 969–1014, y 480–529, on a block y 529–574 (col 9, row 9), also floating.
- Two **nubs** (small teal semicircles): on the left wall x 537–554, y 397–420 (= Nib's row 6) and on the ceiling
  x 740–763, y 100–114 (= Nib's column 4). Nothing else in the room.

| R-ID | Trap / mechanic | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R21-5-1 | **The controls move the blocks, not Nib** (control swap) | every press of L / R / J | Nib never walks or jumps in this stage. **J lifts Nib's block one cell** (48 px up in ≈ 0.2 s, ≈ 240 px/s); Nib rides up on it (162.61–162.81: block top 431 → 383, Nib feet 431 → 383). **L / R slide the block(s) one cell** (48 px in ≈ 0.17–0.2 s). One press = one cell whatever its length (presses held 0.1–0.2 s). Inputs keep moving the blocks during the death screen (167.87, 168.57 R; 172.35 R; 173.58 J) | 162.61–165.23, 165.76, 177.29–181.32 |
| R21-5-2 | Dropped presses | a press while a step runs or ≲ 0.1 s after it ends | No input buffer: J at 163.38 (step still ending, block 340 → 337), 176.26 (0.07 s after the step ended) and 171.78 (during R21-5-3's pop-in) did nothing. Exact lockout length UNKNOWN | 163.38, 171.78, 176.26 |
| R21-5-3 | **Pusher block pops in** beside Nib | the 6th lift (Nib's block leaving row 2 for row 1); ≈ 0.07–0.1 s after the 6th J press | A 49 × 40 block grows from its centre (first seen 700–709 × 117–123) to x 680–729, y 103–143 in ≈ 0.27 s: **col 3, row 0, directly left of Nib**, flush with the ceiling. Same place every attempt (165.06, 171.61, 176.66): position, not a clock. From then on L / R / J move **both** blocks together | 165.06–165.36, 171.61–171.91, 176.66–176.92 |
| R21-5-4 | **Ceiling crush** | a 7th J (Nib in row 0, head at y 106) | Both blocks move up one more cell; Nib is pressed into the ceiling and bursts (172.01 press → Nib gone 172.11). The pusher slides up out of sight into the ceiling | 172.01–172.18 |
| R21-5-5 | **Push right, no carry left** | R / L with the pusher in place | **R:** the pusher (left of Nib) moves right and Nib moves right with his block, one cell per press (177.29–177.46: block 729 → 777, Nib 746 → 791). **L:** both blocks move left one cell, **Nib stays where he is** (x 746–760 unchanged, 165.76–165.96) and drops as his block slides out from under him. So Nib is pushed by the pusher, not carried by his block (the gap between the drawn Nib and the pusher is 11–17 px: Nib's collider is wider than his drawing, UNKNOWN by how much) | 165.76–165.96, 177.29–180.32, 181.19–181.32 |
| R21-5-6 | **Bottomless room** | Nib dropped anywhere but over the door | Free fall: speeds up for ≈ 0.25 s, then ≈ 600 px/s (20 px per frame) to the bottom edge; dies on leaving the screen (y 720), no floor anywhere. Falling pose 29 × 31 px | 165.93–167.07 |
| R21-5-7 | Door entered from above | Nib dropped in the door's column | Nib released at col 9 falls ≈ 340 px (feet 143 → 480) and enters the door in mid-fall (box 474–506 at 182.05, inside at 182.09); the door closes and sinks into its block (top 480 → 529, 182.6–182.8), the standard door animation | 181.35–182.79 |
| R21-5-8 | Left-wall nub retracts | the first J of each life | The left-wall nub slides into the wall in ≈ 0.1 s (162.61–162.71, 169.61–169.64, 174.32–174.35) and is back after a restart. The ceiling nub stays all the time. Whether the nubs mean anything (they mark Nib's start row and column) is UNKNOWN | 162.57–162.71 |

Resets: on every restart the start block is back at col 4 row 7, the pusher is gone, the left nub is back (168.71, 173.68).

Deaths: **2 deaths, 3 attempts.**
1. ≈ 167.07 s: after 6 lifts the owner pressed **L** (165.76): both blocks slid one cell left, Nib stayed in col 4 and fell
   out of the bottomless room (R21-5-5, R21-5-6).
2. ≈ 172.11 s: a **7th J** (172.01) lifted Nib into the ceiling (R21-5-4).
Restart ≈ 1.6 s after each death (168.71, 173.68). Room first seen ≈ 160.6 s, first input 162.61, door entered ≈ 182.09:
**≈ 21.5 s from entry to clear** (the winning attempt: Nib visible 173.99 → door 182.09 = 8.1 s).

**Solution (owner, attempt 3):** press **J six times** (174.29, 174.69, 175.09, 175.46, 175.99, 176.59; ≈ 0.4–0.6 s apart,
each after the previous step has finished): the block carries Nib from row 6 up to row 0 (feet 431 → 143) and the pusher
pops in on his left. **Stop lifting.** Press **R five times** (177.29, 177.74, 178.41, 179.25, 180.12): the pusher shoves
Nib and his block from col 4 to col 9 (Nib x 746 → 983), straight above the door. Press **L once** (181.19): both blocks
step left, Nib stays in col 9, falls and drops into the door (≈ 0.75 s after the press).

Wrong routes seen: **L** before Nib is above the door (falls into the void, death 1); a **7th J** (ceiling crush, death 2).
Not seen but follows from the rules: an R from col 9 pushes Nib past the door (col 10; an L there drops him beside it).

UNKNOWN (S5):
- What L / R do before the pusher exists (lifts 1–5): never pressed in the recording (slide the block from under Nib?
  do nothing?).
- Whether Nib's own controls are fully off or only the blocks respond (Nib never moved by himself).
- The exact input lockout after a step (R21-5-2) and whether a held key repeats (presses were all ≤ 0.2 s).
- Nib's collider width (the pusher pushes him across a visible 11–17 px gap).
- Whether R past col 10 crushes Nib against the right wall, and whether the door can be entered from beside it.
- Meaning of the nubs (R21-5-8); whether the ceiling nub would block the pusher.
- Death counter: not read.

### Design notes for our Level 021·5

(a) **Reusable in our engine** (from `traps/*.gd`, `core/stage/*.gd`):
- `MovingBlock` (traps/moving_block.gd): grid moves as sequence steps, `push` (a block shoves Nib frame by frame),
  `carry` (rider moves with it), `crush` when lifted into a ceiling (= R21-5-4), `start_hidden` and the step `"size"`
  tween (for the pusher's pop-in, R21-5-3), `step_started` chains.
- `BlockVisual` (core/stage/block_visual.gd), terrain look (`stone = false`): the reference blocks look like terrain.
- `ControlRule` (traps/control_rule.gd): `jump_mode = REMAP` already routes Jump to `remap_targets` (`pulse()` or
  `fire()`); no trap implements `pulse()` yet.
- `PuppetDoor` (traps/puppet_door.gd): the existing pattern of a body that reads Left / Right / Jump instead of Nib
  (reference L10 S5); the closest model for "the buttons drive something else".
- `FirstInput` (traps/first_input.gd) for the retracting nub (R21-5-8); `MovingExit` / `HiddenSpikes` for added traps.
- Door entry in mid-air: `MovingExit.door_enter_airborne` exists (Phase 4.3); R21-5-7 needs the same for a fixed door.
- The bottomless room is our usual kill line under the room.

(b) **New engine work:**
- An **input-driven grid group** ("puppet blocks"): each press of Left / Right / Jump moves every block of the group one
  cell (48 pt, ≈ 0.2 s), no buffer (presses during a step are dropped), Nib's own movement and jump off
  (`ControlRule` only has `reverse_x` and jump DISABLED / REMAP; Left / Right cannot be remapped or disabled today).
  The group must keep moving during the death screen only if we want the reference quirk (not recommended).
- **Vertical carry without horizontal carry**: `MovingBlock.carry` uses platform velocity and would carry Nib left too;
  the reference leaves Nib behind on L (R21-5-5). Needs a `carry_x = false` option, so the only horizontal mover is the
  pusher's `push`.
- A **counter trigger** (the 6th lift adds the pusher to the group, with the centre pop-in).
- A fixed exit that accepts an airborne Nib (R21-5-7).

(c) **Proposed ADDED traps** (Reference-first, Additive Difficulty Upgrade: all of R21-5-1…8 stay):
1. **Door sidestep.** When the group arrives in the door's column, the door (MovingExit, telegraph wobble 0.3 s, then a
   0.35 s hop) steps one cell right onto a second floating block. A reflex L drops Nib beside it (death); the hop
   happens before the player needs to press anything, so it is readable on the first try and certain after one death.
   Solution: one more R, then L.
2. **Tooth in the lane.** When the group reaches col 6, a short row of teeth (HiddenSpikes) drops from the ceiling in
   col 8, row 0, stays out 1.5 s, then retracts. Tapping R on rhythm pushes Nib into it; waiting one beat is
   enough. The window is in whole cells and a long pause, never pixel precision.
3. **Fake seventh step (deception, no new death).** After the 6th lift the ceiling nub above Nib slides 1 cell
   right as if inviting another J (a 7th J still crushes, as in the reference); the R presses are what clears it. Only a
   visual lie: it does not change the solution. Alternative if a gentler stage is needed: after Nib is released the
   door block sinks one cell while he falls (he still lands in it): a scare, never a death.

---

## Level summary (reference L21)

| Stage | Attempts / deaths to clear | Who | Main idea |
|---|---|---|---|
| S1 | 17 / 6 | Claude (bot) | invisible stairs up a toothed shaft; a spiked block rises through the terrain after Nib |
| S2 | bot 10 / 7 (no clear), owner 3 / 2 | owner | the solid room digs itself open as Nib moves; saws run along the tunnels; a closing tunnel |
| S3 | 11 / 10 | owner | maze on a 48-px grid over a rising cog wall that starts on the first input; traps that seal and speed the cogs up; the near door shaft closes |
| S4 | 3 / 2 | owner | chain of four teleport stamps; the door slides toward a spiked end; a deadly stamp into a spiked room; a growing gear behind |
| S5 | 3 / 2 | owner | the buttons drive the blocks, not Nib; a second block pops in; drop into the door |

Recording: `b05_owner_c01` (22:49:29–22:53:30) and `b05_owner_c02` (22:53:30–22:57:31) in `~/qaplay-runs/batch05/`
(local only). Chunks c03–c06 recorded the owner playing **our own game** afterwards (the recorder was still running):
not research material, not analysed.
