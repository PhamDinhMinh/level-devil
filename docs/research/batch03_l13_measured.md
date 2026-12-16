# L13 (gravity flip) — measured from `L13_c01`, `L13_c02`, `L13b_c01`

Source: three passive recordings of the owner playing reference Level 13 on the phone (no input injected).
Nothing here is a guess; anything the video cannot settle is marked **UNKNOWN**.

| run | wall clock | capture | content |
|---|---|---|---|
| `L13_c01` | 17:04:36–17:08:37 | **portrait 252 × 560, wrong size**: only the top 252 rows hold the picture, and only the **left 720 screen px** of the landscape screen (play x 0–560 of 1280) | S1, S2, S3, S4 (start) |
| `L13_c02` | 17:08:38–17:10:15 | same wrong size | S4 (continued), then a rewarded ad |
| `L13b_c01` | 17:10:17–17:14:20 | landscape 560 × 252 (correct) | S4 skip screen, S5, level end |

Two frames of `L13_c01` (125.15–126.09 s and 157.99–158.14 s) were drawn while the screen rotated for an ad: the
whole landscape screen appears rotated 90° CCW at scale 1 (`cap_x = 560 − img_y`, `cap_y = img_x`). They give the
**full S2 room** (at 125.15 s, mid-life state).

## 0. Method and units

- **cap px** = capture pixel (both capture sizes use scale 0.35). **play px**: `play_x = cap_x × 2.857 − 160`,
  `play_y = cap_y × 2.857`; play ≈ our pt 1:1 (room 1296). In the portrait runs only cap x ≤ 251 (play x ≤ 557) is
  visible: everything right of that is **UNKNOWN (off frame)**.
- Nib = near-black pixels (R, G < 25); terrain = dark brown (74, 59, 52); background (234, 120, 81). Nib tracked per
  frame (≈ 30 fps, 33.4 ms). Buttons read from the filled (yellow) state: L cap (105, 228), R (185, 228), Jump
  (452, 233); in the portrait runs Jump is off frame.
- Deaths = onsets of the yellow "TAP TO RETRY" text (cap x 238–322, y 39–47; in the portrait runs only its first
  letters "TA" are inside the frame, enough to detect it).
- Scratch tools (not committed): session scratchpad `l13/` (`scan.py`, `btn.py`, `geo.py`, `rowscan.py`,
  `colscan.py`, `diffbox.py`, `rotgeo.py`).

## A. Stage timeline

| stage | recording, seconds | deaths (TAP TO RETRY onsets) | result |
|---|---|---|---|
| S1 | c01 24.8–39.7 | 0 | **cleared** (off frame, ≈ 39.6 s; devil transition 39.7) |
| S2 | c01 41.5–126.1 | 8: 53.7, 66.9, 73.9, 79.0, 92.5, 99.9, 105.1, 110.4 | **skipped** with the Skip button after a rewarded ad (ad 126.1–158.0; 158.0–159.7 game without Nib, the Skip button is visible in the rotated frame at 159.6; devil 159.9) |
| S3 | c01 161.4–194.0 | 2: 178.1, 180.9 | **cleared** (off frame, ≈ 193.8 s) |
| S4 | c01 195.8–240 + c02 0–69.0 | 12: c01 201.6, 204.7, 215.1, 224.6, 233.4, 239.6; c02 1.4, 5.8, 12.8, 31.6, 47.2, 51.4 | **skipped**: rewarded ad (c02 69–97, L13b 0–39.7), the S4 screen with "Skip >>" at L13b 39.7, an "AD-FREE" offer, devil 42.5 |
| S5 | L13b 44.4–104.4 | 1: 91.3 | **cleared** at 102.77 s (door), interstitial ad 104.4–159.0, devil 159.6, map |

Total: 23 "TAP TO RETRY" screens; 3 stages cleared by play, **2 skipped** (S2, S4): their door and solution were
never seen.

## B. Movement: gravity flip (the level's verb)

Measured on S5 (landscape, Jump visible) and S1:

- **A Jump press flips gravity.** Nib falls "up" to the ceiling (drawn upside down, 12–13 cap tall) and walks on the
  underside of any solid; the next press flips him back. 15 presses in S5 attempt 1, 14 in attempt 2: every press is
  one flip, the motion starts 1 frame after the press (85.51 press → 85.54 first move).
- **No normal jump** was seen in L13 (every press flipped).
- **Flip in the air: possible.** S1 26.77–26.84 s: Nib walked off the start ledge, was falling (feet 167 → 178), and
  the flip sent him up to the ceiling. **UNKNOWN:** whether repeated presses in the air flip every time (no example).
- **Vertical motion (both directions the same):** accelerates ≈ 1.3–1.4 k cap/s² (≈ 3 700–4 100 play/s²) to a cap of
  **≈ 261 cap/s ≈ 746 play/s** reached after ≈ 0.2 s (frame deltas 1, 2, 3, 5, 5, 7, 8, 8, 9, 9, 9, 8, 9, … cap px;
  85.51–86.15 s and 79.26–79.53 s). A 51 cap (146 play) corridor is crossed in ≈ 0.27 s; the full S1 height
  (feet 167 → ceiling 17) in ≈ 0.6 s.
- **Walk speed: 85 cap/s ≈ 243 play/s** (linear fits 77.66–78.66, 93.55–94.42, 95.68–97.89 s, R held; 83 cap/s
  leftward 98.5–102.7 s while flipping). The horizontal speed is kept through a flip. Steering in the air works
  (86.08 s: L pressed while rising in the S5 shaft, Nib moved left onto the corridor ceiling).
- **Open top and bottom kill.** Where there is no ceiling, a flip carries Nib out of the top (S2 ×5, S4 ×6); where
  there is no floor, he falls out of the bottom (S3 ×1, S4 ×4).
- Ours: `ControlRule` has no gravity flip (TRAP_CATALOG library #17 "Gravity Flip ⏳ needs a player gravity sign plus
  a sprite flip"). **Engine gap 1** (see §E).

## C. Stages

### S1 · ceiling hop · 0 deaths · cleared (left half only)

| object | cap | play |
|---|---|---|
| left wall | x56–69, full height | x0–37 |
| start ledge (spawn Nib x76–80, feet 167) | x56–119 y168–184 | x0–180 y480–526 |
| ledge B | x154–203 y168–184 | x280–420 y480–526 |
| ceiling block 1 | x121–170 y0–16 | x186–326 y0–46 |
| ceiling block 2 | x188–251+ y0–16 (continues off frame) | x377–557+ y0–46 |

No floor under the ledges (open to the bottom); the ceiling has a gap at cap x171–187 (play 329–375) and the top-
left part is under the HUD (**UNKNOWN**). No terrain changed in the visible half during the whole stage.

Owner's route: walk off the start ledge, flip in the air (26.84 s) up to ceiling block 1, walk on it, flip down onto
ledge B (28.24 s), flip up again at x≈205 (29.6 s) onto ceiling block 2, walk right on the ceiling out of the frame
(31.2 s). The clear came 8.5 s later, off frame. **UNKNOWN:** the right half (layout, traps, door).

### S2 · islands and a sliding ceiling · 8 deaths · skipped

Full room from the rotated frame (125.15 s, mid-life state) and the normal frames:

| object | cap | play |
|---|---|---|
| left / right wall | x56–69 / x490–503 | x0–37 / x1240–1277 |
| floor | y168+ full width | y480+ |
| left ledge | x56–86 y135–150 | x0–86 y386–429 |
| floor pillars P1–P5 (each 16 × 33 cap) | x104–119, 188–203, 272–287, 356–371, 440–455; y135–167 | x137–180, 377–420, 617–660, 857–900, 1097–1140; y386–477 |
| ceiling islands (hanging, y17–32) | I1 x87–136, I2 x171–220 (→ 188–203), I3 x255–304, I4 x339–388 | I1 89–229, I2 329–469 (→ 377–420), I3 569–709, I4 809–949; y49–91 |
| sliding ceiling (life start) | y0–16 from x113 to the right (off frame) | y0–46 from x163 |
| spawn | Nib x76–80, feet 167 | x57–69, feet 477 (floor, left of P1) |

Above the islands there is **no ceiling** once the sliding ceiling has gone: a flip that misses an island exits the
top. **No door is visible anywhere**, also not in the full-room frame (the Skip button covers cap x430–495 y8–28):
**UNKNOWN**.

| # | trap | trigger | timing / speed | result |
|---|---|---|---|---|
| R | **sliding ceiling** | Nib's first flip up under I1: it starts 0.17–0.43 s after he leaves the floor (9/9 lives: 43.11, 55.14, 70.62, 75.40, 80.61, 95.34, 101.13, 106.17, 111.73 s) | its left edge slides right at **2 cap px per frame ≈ 60 cap/s ≈ 171 play/s**, linear; out of the visible half 2.3 s later | the top is open above I2 (and further right: **UNKNOWN**) |
| R | **I2 shrinks** | Nib flipping up under I2's left part (Nib x180–188 cap, y97–125, 8/8 lives) | 49 → 16 cap wide (140 → 46 play), symmetric about its centre, in **0.23 s** | Nib, aimed at the old island, misses it and leaves through the open top. 5 deaths (73.15, 78.24, 98.99, 104.27, 109.36 s) |

Deaths: 5 at I2 (above); 3 off frame (lives 1, 2, 5: 53.7, 66.9, 92.5 s) after reaching the right half. Route seen:
floor → flip to I1 → walk its underside → drop between P1 and P2 → flip to I2 → drop → right (off frame).
**UNKNOWN:** the right half's traps, whether I3/I4 also shrink or move (the 125.15 s frame shows them 49 cap wide,
mid-life), how far the ceiling slides, the door.

### S3 · platforms and islands · 2 deaths · cleared (left half only)

| object | cap | play |
|---|---|---|
| left wall | x56–69 full height | x0–37 |
| start ledge (spawn Nib x76–80, feet 184) | x56–86 y185–200 | x0–86 y529–571 |
| platform 1 | x137–186 y202–215 | x231–371 y577–614 |
| platform 2 | x238–251+ y202–215 (off frame) | x520+ y577–614 |
| islands (y17–32) | x87–136, x188–237 | x89–229, x377–517; y49–91 |

No floor and no ceiling outside these pieces. **No terrain changed in the visible half** (frame diff, 161.5–194 s).

- Death 1 (≈ 178 s): off frame, after leaving right at 170.0 s. Death 2 (180.2 s): walked off the start ledge without
  flipping and fell out of the bottom.
- Clear: ledge → flip to the left island → flip down onto platform 1 → flip to the right island → flip down onto
  platform 2 → right, off frame at 186.5 s; cleared ≈ 193.8 s (off frame).
- **UNKNOWN:** everything in the right half (traps, door).

### S4 · the flip block · 12 deaths · skipped

Full room from the Skip screen (L13b 39.8 s) plus the left half in c01/c02:

| object | cap | play |
|---|---|---|
| left / right wall | x56–69 / x490–503 | x0–37 / x1240–1277 |
| ceiling blocks (y0–16) | x56–86, x121–170, x373–422 (beyond x430 hidden by the Skip button) | x0–86, x186–326, x906–1046; y0–46 |
| left ledge | x56–136 y185–200 | x0–229 y529–571 |
| right ledge | x423–503 y185–200 | x1049–1280 y529–571 |
| middle bars | x205–338 y202–217 and y235–251 | x426–806 y577–620 and y671–717 |
| wall nub (rounded, 6 cap out) | x69–75 y87–97 | x37–54 y249–277 |
| spawn (feet ≈ 234, partly behind the R button) | Nib x≈186–198 | x≈371–406, feet ≈ 669 (**full room height used**) |

Open top between the ceiling blocks and open bottom outside the bars.

| trap | behaviour | measured |
|---|---|---|
| **flip block** (new) | a spiked block (16 × ≈20 cap incl. 3 teeth on top and 3 below; play ≈ 46 × 57) in a vertical lane at cap x155–171 (play 283–329). It moves with the gravity: after a flip down it drops out of the bottom of the screen; after a flip up it comes back up and docks under ceiling block 2 (y17–36) | speed ≈ 10.5 cap px per frame ≈ 315 cap/s ≈ **900 play/s** (17 → 250 in ≈ 0.7 s). Going down it starts with Nib's flip (0–0.4 s); going up it enters the screen **0.5–0.9 s after** the flip (it rests out of view below: depth **UNKNOWN**). 30+ moves in c01/c02 follow this rule |
| open top | flipping up under a gap (cap x87–120, x171–372) exits the room | 6 deaths |
| open bottom | falling between the pieces | 4 deaths (x151–198, under the lane) |

- Deaths: top c01 200.8 (x≈245), 213.9 (x214–222); c02 4.7 (x103–112), 11.6 (x96–104), 50.3 (x113–120); next to
  the docked block 46.1 (x145–153, y28–38: **UNKNOWN** whether the block killed him); bottom c01 203.6, 223.6;
  c02 0.3, 30.5; off frame c01 233.4, 239.6 (2).
- **UNKNOWN:** the door, the right half's traps, the wall nub (hazard?), whether the block kills on any side, and the
  block's state at a life start (mostly out of view below; docked at the top in some respawns).

### S5 · corridors, half saws, the chasing saw · 1 death · cleared 102.77 s

| object | cap | play |
|---|---|---|
| left / right wall | x56–69 / x490–503 | x0–37 / x1240–1277 |
| top (ceiling) | y0–32 | y0–91 |
| upper corridor | y33–83 between the top and the inner wall | y94–237 (146 tall) |
| ceiling teeth blocks (static) | x204–220, 305–321, 406–422; y33–49 | x423–469, 711–757, 1000–1046; y94–140 |
| floor blocks (static) | x154–170, 255–270, 356–371; y67–83 | x280–326, 569–611, 857–900; y191–237 |
| door (on the inner wall, left end) | x87–102 y67–83 | x89–131 y191–237 |
| inner wall | x56–438 y84–133 | x0–1091 y240–380 |
| shaft (right) | x439–489, y33–184 | x1094–1237 |
| lower corridor | y134–184 | y383–526 (146 tall) |
| half saws on the inner wall's underside | centres x229, 330, 431; r ≈ 8 cap | x494, 783, 1071; r ≈ 23 |
| half saws on the floor | centres x179, 280, 381 | x351, 640, 928 |
| floor | y185–215 | y529–614 |
| spawn | Nib x93–97 feet 184 | x106–117 feet 526 |

The half saws alternate floor / ceiling, so the lower corridor is crossed by flipping before each one; the upper
corridor's blocks alternate the same way (ceiling block, floor block, …). **UNKNOWN:** whether the half saws kill
(the owner never touched one; they look like L11's half discs).

| # | trap | trigger | timing / speed | size |
|---|---|---|---|---|
| R | **shaft roof opens** | Nib rising in the shaft (2/2: 85.8 s, 98.3 s; ≈ 0.25–0.3 s after the flip, Nib top ≈ cap 140–150 ≈ play 400–430) | opens in ≈ 1 frame | hole cap x457–490 through the whole top (play 1146–1240, y0–91). A straight flip up the shaft leaves the room; the owner steered left (L) onto the corridor ceiling both times |
| R | **chasing saw** | Nib lands on the upper corridor floor after his first flip down there (87.48 s, Nib x≈412–420; 99.10–99.23 s, x≈407–415). **UNKNOWN:** landing or an x line ≈ cap 415 (play ≈ 1026) | enters through the right wall, then **98 cap/s ≈ 280 play/s** to the left, constant (88.4–90.1 s and 100.0–102.7 s), centre y ≈ 57 cap (play ≈ 165), passes over the static blocks | **Ø ≈ 52 cap ≈ 149 play** (fills the 51 cap corridor) |
| R | **pit by the door** | Nib (on the ceiling, going left) at x≈139–145 cap (play ≈ 237–254), 102.27 s (seen once) | opens in 0.27 s (from the door side outward) | cap x103–137, y84–117 (play 134–231 × 240–334): a floor walker heading for the door drops into it |
| R | door | entered at 102.77 s **during a flip down** (Nib x≈97–105 falling past the door) | — | entered on overlap in the air (as L12) |

- Owner idle 44.4–77.4 s (nothing moved). Attempt 1: lower corridor 77.4–85.5 s (7 flips), shaft, upper corridor
  86.2–90.4 s; the saw caught him at cap x≈210–228 (death 90.47 s, "TAP TO RETRY" 91.3). Attempt 2: 93.3–102.8 s,
  same route, reached the door ≈ 0.1 s ahead of the saw; the saw then rolled into the pit (103.0–104.0 s).
- The saw is faster than Nib (280 vs 243 play/s): the chase is won only by starting the upper corridor early.

## D. Engine mapping

| mechanic | component |
|---|---|
| gravity flip on Jump (air flip, walk on ceilings, vertical accel ≈ 3 900, cap 746) | **none (engine gap 1)**: a ControlRule mode `gravity_flip` |
| open top / bottom kill | Stage `open_sides` covers the sides only: **gap 2** (an `open_top` kill line); a bottom pit already kills (`kill_y`) |
| sliding ceiling (S2), I2 shrink (S2) | `moving_block` (`steps` with `to` / `size`, trigger_rect / zone) |
| flip block (S4) | **gap 3**: a hazard block that falls with the current gravity sign; closest today: `moving_block` / `sliding_hazard` fired by flips, which do not exist as triggers |
| half saws (S5) | `saw_blade` (half disc behind terrain) |
| chasing saw (S5) | `saw_blade` step `to` at `speed` 280, fired by a zone |
| shaft roof (S5), pit by the door (S5) | `moving_block` (hide), `collapsing_floor` |
| door entered while flipping | `ExitDoor.enter_airborne` |
| triggers "after a flip" / "landing on the ceiling" | **gap 4**: `zone_require` has GROUNDED / AIRBORNE only, no "on the ceiling" / flip event |

## E. To check with the owner on the phone (short)

1. **S1, S2, S3, S4 right halves were not captured** (portrait capture). Please replay S1 and S3 once (both are quick)
   and, if possible, S2 and S4 to the door: we have **no door position** for S2 and S4 and no right-half traps for any
   of the four.
2. Gravity flip: can Nib flip again **in the air** (two presses before landing)? Is there a normal jump anywhere?
3. S5: does touching a **small half saw** kill? Does the chasing saw start on **landing** in the upper corridor or at
   an x line? Does the pit by the door open for a Nib walking on the **floor** too (and where)?
4. S4: does the block kill on its **sides** (death 46.1 s next to it)? Where does it rest at a life start? Does the
   wall nub (left wall, play y≈260) kill?
5. S2: do I3 / I4 shrink too? How far does the ceiling slide (all the way out)?
6. Death counter: 23 "TAP TO RETRY" screens in L13 (S1 0, S2 8, S3 2, S4 12, S5 1); S2 and S4 were skipped.
