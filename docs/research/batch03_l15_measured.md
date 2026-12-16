# L15 (wrap-around rooms) — measured from `L13b_c05` … `L13b_c08`

Source: passive recordings of the **owner** playing reference Level 15 on the phone (QaPlay wait-only capture, **no
input injected**). All five stages were **cleared by play** (no skip). Nothing here is a guess; anything the video
cannot settle is marked **UNKNOWN**. Research only: the layouts below are not a design.

| run | content |
|---|---|
| `L13b_c05` | 146.5–148.4 devil transition, **S1** 148.5–175.3, **S2** 177.2–240 |
| `L13b_c06` | S2 0–58.4 (door), ad 61–178, AD-FREE offer, devil 189–191, **S3** 191–240 |
| `L13b_c07` | S3 0–41.3 (door), ad 43–62, devil 62.6–64.4, **S4** 64.4–156.0 (door), ad 158–190, devil 193.5–195.3, **S5** 195.4–240 |
| `L13b_c08` | S5 0–84.9 (door), ad 86.7–96, devil, map from ≈ 100.6 |

## 0. Method and units

- Landscape capture 560 × 252, scale 0.35, ≈ 30 fps (33.4 ms; some dropped frames). **cap px** = capture pixel;
  **play px**: `play_x = cap_x × 2.857 − 160`, `play_y = cap_y × 2.857` (play ≈ our pt). The room is cap x 56–503
  (play 0–1277), y 0–251 (play 0–717).
- Colours differ from L13: background (171, 112, 80) in S1, (166, 114, 82) from S2; terrain **and** all hazards (saws,
  spikes, balls) dark brown (61, 30, 15); door light grey (200, 200, 200) with a dark outline; Nib black (R, G < 25),
  standing 5 × 14 cap. HUD, button positions (L 105,228 / R 185,228 / Jump 452,233, filled = yellow) and the
  "TAP TO RETRY" box (cap x 238–322, y 39–47) are as in the L13 notes. The text often flashed for 1 frame only
  (the owner tapped at once), so **deaths are counted by the death burst** (Nib bbox ≥ 20 cap wide, < 45 px) and
  checked against respawns and retry onsets.
- Scratch tools (not committed): `~/qaplay-runs/batch03/_analysis/l15/` (`scan.py`, `btn.py`, `geo.py`,
  `rowscan.py`, `colscan.py`, `diffbox.py`, `grey.py`, `jp.py`, `explode.py`, `s2ev.py` … `s5ev.py`).

## A. Stage timeline

| stage | run @ s | deaths (death burst, run @ s) | result |
|---|---|---|---|
| S1 | c05 148.5–175.3 | 0 | **cleared** c05 173.83 (falls into the door), devil 175.3 |
| S2 | c05 177.2 → c06 58.4 | 9: c05 201.2, 208.5, 219.4, 231.8; c06 12.1, 29.5, 36.8, 41.7, 46.9 | **cleared** c06 58.44 (door, in the air) |
| S3 | c06 191.0 → c07 41.3 | 7: c06 213.8, 222.2, 228.8, 235.3; c07 1.5, 15.3, 23.3 | **cleared** c07 ≈ 41.3 (walks into the door) |
| S4 | c07 64.4–156.0 | 2: 94.1, 138.1 (+ one life reset at 121.58 with no death burst, see S4) | **cleared** c07 ≈ 156.0 (falls into the door) |
| S5 | c07 195.4 → c08 84.9 | 9: c07 203.5, 207.9, 216.7, 224.7, 227.4; c08 4.8, 21.5, 24.3, 54.9 | **cleared** c08 84.88 (walks into the door) |

Total **27 deaths**, 5/5 stages cleared by the owner. A "Skip >>" button showed in S2, S3 and S5 after several
deaths; it was never used.

## B. Movement: normal run and jump in a **wrap-around room** (the level's verb)

- **The room wraps.** Leaving through the bottom brings Nib in at the top with the same x and speed (S1 158.19 →
  158.32: y 251 → 17); leaving through a side brings him in on the other side (S1 164.60 → 164.67: x 503 → 56;
  171.0: x 56 → 491; S3 207.2 left → right through a tunnel; S5 199.86, 83.7). Wrapping is the only way to reach
  most doors in L15. Walls and full-width bands block wrapping where they stand. **UNKNOWN:** whether leaving
  through the top also wraps to the bottom (never seen: the jump is too low to leave through the top).
- **Endless fall.** With no floor below, Nib falls through the screen again and again (one screen = 1.2 s at the
  cap): no "fall out of the room" death exists in L15.
- **Fall cap 7 cap px / frame = 210 cap/s ≈ 600 play/s**, reached ≈ 0.25 s after leaving the ground (frame deltas 1,
  2, 4, 4, 5, 6, 6, 7, 7 …; S1 157.3–157.6, S3 13.6–14.0).
- **Ground jump** (S1 157.02, S3 12.39, 13.26): feet rise **22 cap ≈ 63 play** (167 → 145), apex ≈ 0.2 s, back on
  the ground ≈ 0.47 s after the press; first 3 frames −5 cap/frame (≈ 430 play/s), then ≈ +1 cap/frame² (≈ 2 600
  play/s²). Close to L12 (24 cap). Horizontal speed in the air = walk speed; a running jump covers ≈ 35–40 cap
  (≈ 100–115 play), less than the 50 cap gaps of S3.
- **No air jump:** presses while falling did nothing (S3 c06 208.13, c07 14.96–15.13). Jump presses in the
  level per stage: S1 1, S2 0, S3 ≈ 17, S4 10, S5 53 (mostly up through the S5 one-way lines).
- **Walk 85 cap/s ≈ 243 play/s** (S1 172.36–173.36 x 382 → 296 with wraps; S5 197.6–199.8), same as L13.
- Ours: the player physics match (walk, jump, fall cap). **Engine gap 1: room wrap** (see §D).

## C. Stages

### S1 · the pillar and the swapping door · 0 deaths · cleared 173.83 s

| object | cap | play |
|---|---|---|
| pillar (full height, no walls, no floor anywhere) | x272–287 y0–251 | x617–660 y0–717 |
| ledge across the pillar | x255–304 y101–117 | x569–709 y289–334 |
| door (life start: left side of the ledge) | x255–269 y84–100 | x569–609 y240–286 |
| spawn (right side of the ledge) | Nib x294–298, feet 100 | x680–691, feet 286 |

The pillar is full height, so the left half is reached only by wrapping through a side edge.

| # | trap | trigger | timing / speed | size |
|---|---|---|---|---|
| R | **door swaps sides** | Nib in the left half at x≈214–222, y 17–19 (just wrapped in at the top, 167.48 s, seen once). Earlier passes at x 143–199 (166.3–167.3 s) did **not** fire it. **UNKNOWN:** x line (≈ play 450) or distance to the door | first move 167.51, the door slides **right behind the pillar** at ≈ 3.5 cap/frame (≈ 108 cap/s ≈ 310 play/s) and stops at x291–302 (play 671–703) at 167.81 (0.30 s) | door 15 × 17 cap (43 × 49 play) |
| R | **spikes in the old door place** | the same event, 0.10 s after the door starts | appear in 1 frame (167.58 → 167.61) | 3 teeth x256–269 y96–100 (play 571–609, 14 tall) on the left ledge |

Owner: idle 148.5–157.0. Jump at 157.02 fell back onto the ledge after one wrap (158.72); at 160.4 walked off right,
fell and wrapped vertically while holding R, wrapped through the right edge (164.6) into the left half, fired the
swap at 167.5 while falling toward the door, missed the spiked ledge (x247–255), turned left (168.7), wrapped
through the left edge (171.0) into the right half and fell straight into the moved door at x288–296 (**entered in the
air**, 173.83 s). No death; the spikes were never touched.

### S2 · the shelter, the saw row and the shift · 9 deaths · cleared 58.44 s

| object | cap | play |
|---|---|---|
| right wall | x490–503 full height | x1240–1277 |
| shelter (C shape): roof / left arm | x423–503 y50–66 / x423–439 y67–117 | x1049–1277 y143–189 / x1049–1094 y191–334 |
| spawn shelf | x456–489 y101–117 | x1143–1237 y289–334 |
| spawn | Nib x479–483, feet 100 | x1209–1220, feet 286 |
| door ledge (left edge) / door | x56–86 y168–184 / x70–86 y151–167 | x0–86 y480–526 / x40–86 y431–477 |
| no floor, no ceiling, no left wall | — | — |

| # | trap | trigger | timing / speed | size |
|---|---|---|---|---|
| R | **spiked roof** | Nib falls below the shelter (Nib top ≈ 122–136, x≈437; 10/10 lives, e.g. 197.17) | teeth rise in ≈ 0.1 s (3 frames) | 12 teeth on the roof x424–488 y45–49 (play 1051–1234, 11 tall). A Nib wrapping down at x 423–489 would land on it. No death by it seen |
| R | **saw row rises** | Nib falling on the right side (x≈389–424) reaches y≈209–213 = the row's height (10/10 lives: 197.6, 203.7, 217.0, 227.0; c06 6.1, 23.5, 32.0, 39.3, 44.5, 50.3) | comes up from the bottom edge, y 251 → top 202 in ≈ 0.45 s (≈ 110 cap/s ≈ 310 play/s), then spins in place | 5 saws ⌀ 17 cap (≈ 49 play), centres x 62, 112, 162, 212, 262 (play 17, 160, 303, 446, 589), y 209.5 (play 599); the leftmost is cut by the left edge. Gaps 33 cap (94 play) |
| R | **saw row shifts** | Nib's first fall through a gap between saws: the shift starts when he leaves the bottom after passing (5 lives: c05 230.8; c06 10.0, 27.4, 35.9, 54.1) | all 5 saws slide **right +33 cap (+94 play)** in ≈ 0.7 s (≈ 47 cap/s ≈ 135 play/s), then stay | the gap he used is now a saw: falling straight again kills |

- Deaths (all saws): unshifted row c05 201.2 (x255–263), 208.5 (x203–211), 219.4 (x215–223), c06 41.7 (x207–215),
  46.9 (x264–272); after the shift c05 231.8 (x145–153), c06 12.1 (x140–148), 29.5 (x142–150), 36.8 (x187–195).
- Owner's win (c06 49.1–58.4): left off the shelf, fell through the gap x171–203 (53.8), the row shifted (54.1),
  fell again at x181–190 next to the shifted saw x187–203 (a 3 cap bbox overlap did **not** kill: the kill shape is
  smaller than the picture), drifted left to x166–175, fell through the new gap x104–136 (57.5), and steered left
  into the door **in the air** (gone at 58.44, Nib x88–96).
- **UNKNOWN:** whether the row shifts a second time (never two passes in one life); whether the roof spikes kill.

### S3 · the closed niche, spiking blocks and the rising bar · 7 deaths · cleared ≈ 41.3 s

| object | cap | play |
|---|---|---|
| left wall / right wall | x56–69 y0–133 and y185–251 / x490–503 y0–150 and y185–251 | x0–37 / x1240–1277 |
| side tunnel (wraps left ↔ right) | y151–167 (both walls open) | y431–477 |
| niche roof | x56–119 y134–150 | x0–180 y383–429 |
| niche plug (closes the niche on the right) | x104–119 y151–167 | x137–180 y431–477 |
| left floor | x56–153 y168–184 | x0–277 y480–526 |
| door (on the left floor, just right of the plug) | x137–153 y151–167 | x231–277 y431–477 |
| blocks 1–4 (y168–184) | x204–237, 288–321, 372–405, 456–503 (B4 to the right wall) | x423–517, 663–757, 903–997, 1143–1277 |
| gaps | x154–203, 238–287, 322–371, 406–455 (50 cap) | 140 play each |
| spawn (inside the niche) | Nib x76–80, feet 167 | x57–69, feet 477 |

The door is next to the spawn but the plug closes the niche: the only exit is left through the tunnel, which
wraps to the right edge.

| # | trap | trigger | timing / speed | size |
|---|---|---|---|---|
| R | **plug sinks** (the "help") | Nib moving left in the air above block 1 reaches x≈234–237 (play ≈ 510–517) (6/6 lives: 210.93, 220.88, 227.63, 234.19; c07 29.25 …) | sinks into the floor at 1 cap/frame (≈ 30 cap/s ≈ 86 play/s), 151 → 168 in ≈ 0.57 s | x104–119 (play 137–180): the niche is now open to the door |
| R | **spikes on blocks 2–4** | same event, ≈ 0.1 s later | appear in 1 frame | teeth y163–167 (5 cap, 14 play): full width of B2, B3 and only x456–472 of B4 (play 1143–1189); B1 and B4 x473–503 stay safe. Nib stood on B2 before the trigger (219.5) without harm |
| R | **spike bar rises** | Nib falling into gap 1 (x154–203) below the floor line (Nib top ≈ 212–216; 7/7 lives) | comes up from the bottom edge to y196–215 in ≈ 0.2 s (≈ 230 cap/s ≈ 660 play/s) | x137–220 y196–215 incl. 5 cap teeth (play 231–469 y560–614): under gap 1 and the floor ends. **All 7 deaths** |

- Gap 1 (50 cap) is wider than a running jump (≈ 40 cap): the jump from block 1 to the door floor always ends in
  gap 1 (13.26 s jump, death 15.3).
- Owner's win (c07 28.8–41.3): fired the plug from block 1, walked right off block 1 into gap 2 (no bar there), fell
  and wrapped while holding R across gaps 2–4, landed on B4's safe part x482–490 (39.94), walked right through the
  tunnel (wrap at 40.15) into the open niche and walked into the door (≈ 41.3, on the floor).
- **UNKNOWN:** whether the bar also rises under gaps 2–4 (never fell there with it up); the plug trigger (x line or
  a zone over block 1).

### S4 · trunks, switch bumps and the saw belt · 2 deaths · cleared ≈ 156.0 s

| object | cap | play |
|---|---|---|
| left wall | x56–69 full height | x0–37 |
| trunks T1–T4 (full height at life start) | x154–170, 255–271, 356–371, 456–472 | x280–326, 569–614, 857–900, 1143–1189 |
| branches y17–33 | T1 x154–237, T2 x255–338, T3 x356–439 | x280–517, 569–806, 857–1094; y49–94 |
| branches y50–66 | wall x56–119, T2 x204–271, T3 x288–371, T4 x389–472 | x0–180, 423–614, 663–900, 951–1189; y143–189 |
| branches y84–100 | T1 x154–203, T2 x255–338 | x280–420, 569–806; y240–286 |
| spawn branch | wall x56–119 y101–117 | x0–180 y289–334 |
| door ledge / door | x456–503 y135–150 / x483–497 y118–134 | x1143–1277 y386–429 / x1220–1260 y337–383 |
| slit under the door ledge | x473–489 y151–251, right wall x490–503 y151–251 | x1191–1237 / x1240–1277 |
| switch bumps (half domes 7–11 × 6 cap, ≈ 25 × 17 play) | A x72–79 y44–49 (wall branch y50); B x225–233 y44–49 (T2 y50); C x410–418 y44–49 (T4 y50); D x309–317 y78–83 (T2 y84) | A 46–66, B 483–506, C 1011–1034, D 723–746 |
| spawn | Nib x76–80, feet 100 | x57–69, feet 286 |

No floor and no ceiling: falls wrap. The door is only reached by falling down the slit and wrapping onto the ledge.

| # | trap | trigger | timing / speed | size |
|---|---|---|---|---|
| R | **bumps open trunk doors** (the "help") | Nib stands on a bump (it flattens 6 → 2 cap). A → T1 (72.85, 124.32), B → T2 (76.75, 127.53), D → T3 (90.07, 131.97), C → T4 (135.15) | the trunk segment y151–201 retracts up into the trunk in ≈ 0.47 s (≈ 100 cap/s ≈ 290 play/s); the lower stub y202–251 stays as a pillar top (Nib stood on T3's stub 92.5–93.3) | opening y151–201 (play 431–574) |
| R | **saw belt rises** | Nib falls out of the bottom in the T2–T3 column (x≈293–310, play ≈ 677–726): 79.69, 130.44, 148.35 (3/3 lives). Earlier bottom exits in other columns (75.45, x204) did not fire it | rises from below in ≈ 0.3 s (top 248 → 235), then rolls **right** continuously at ≈ 43 cap/s (≈ 123 play/s), pitch 33.6 cap | half saws ⌀ ≈ 33 cap (≈ 94 play), tops y≈234 (play 669), across x56–≈485 (they slide under the right wall). Closes the bottom: no more wrapping down |

- Deaths: 94.1 jumped from T3's stub into column 4 and fell onto the belt (x412–420); 138.1 fell down the slit with
  the belt's last saw under it (x483–490). 121.58: Nib, falling at x135–143 y44–54, was put back on the spawn with
  no death burst and no retry text: **UNKNOWN** (probably the HUD restart; not counted as a death).
- Owner's win (139.9–156.0): bumps A (142.5), B (145.6), D (150.1), C (152.9) in that order, reaching each
  level by falling and wrapping, through the T4 opening at 154.85, down the slit at 155.38 just after a saw had
  passed (the belt's right end was at x476, in the death life at x485), wrapped and fell onto the ledge into the
  door (entered in the air, ≈ 156.0).
- **UNKNOWN:** the belt trigger rule (that column, or the first bottom exit after B); whether the bumps kill or only
  switch (they never killed).

### S5 · five bands, one-way holes, balls and the giant saw · 9 deaths · cleared 84.88 s

| object | cap | play |
|---|---|---|
| bands B1–B5 (full width, no walls) | y50–66, 84–100, 118–133, 151–167, 185–201 | y143–189, 240–286, 337–380, 431–477, 529–574 |
| holes (dashed outline) | H1 x389–439, H2 x255–304, H3 x154–203, H4 x356–405, H5 x255–304 (in B1…B5) | 951–1094, 569–709, 280–420, 857–997, 569–709 |
| corridors C0 (top)…C4 | y0–49, 67–83, 101–117, 134–150, 168–184 (17 cap = 49 play tall) | y0–140, 191–237, 289–334, 383–429, 480–526 |
| spawn block (under H5) | x255–304 y202–234 | x569–709 y577–669 |
| door (on B1) | x154–170 y34–49 | x280–326 y97–140 |
| spawn | Nib x277–281, feet 201 | x631–643, feet 574 |

The dashed lines at a hole's top and bottom edge are **one-way platforms**: Nib jumps up through them and stands on
them (stood on H2's bottom line, feet 100, 71.0–73.2; on H2's top line, feet 83, 74.4; on H1's bottom line, feet 66,
79.1). Dropping down through one was **not seen**. Sides wrap (199.86, 83.7). The climb is C4 → C3 → C2 → C1 → C0
through H4, H3, H2, H1, each a jump.

| # | trap | trigger | timing / speed | size |
|---|---|---|---|---|
| R | **C3 rolling half saw** | Nib in C3 within ≈ 90–100 cap of it (play ≈ 260–285), either side (8/8: c07 202.65 Nib x273; 215.90 x80; 223.85 x272; 234.80 x256; c08 13.87, 31.81, 64.16 x270–278) | pops out of B4 at x172–186 (under H3) in ≈ 0.1 s, waits ≈ 0.4 s, then rolls **toward Nib** at ≈ 75 cap/s (≈ 215 play/s), slower than Nib; leaves through the side edge | dome ⌀ 14 cap (≈ 40 play), 7 tall. 3 deaths (203.5, 216.7, 224.7) |
| R | **C4 pop-up spikes** | Nib walking right in C4, right edge at x≈331–335 (play ≈ 786–797), 6 cap before them (227.16, c08 24.13) | appear in 1 frame; Nib cannot stop in time | 3 teeth x340–354 y179–184 on B5 (play 811–851, 14 tall). 3 deaths (207.9, 227.4, c08 24.3). Not fired when Nib arrived from the right after a side wrap (199.9–201.1, c08 57.6–61.4) |
| R | **C2 ball** | Nib enters C2 through H3 (c07 239.64, c08 19.58, 68.94) | a ball pops up at x239–252; a ball then enters through the **left edge** (c08 20.2, 71.0) and rolls right at ≈ 135 cap/s (≈ 385 play/s) out through the right edge. **UNKNOWN:** whether it is the same ball | ⌀ ≈ 13 cap (≈ 37 play). 1 death (c08 21.5, Nib walking right at x221) |
| R | **C1 balls** | Nib enters C1 through H2 (c08 1.67, 73.35) | ball A rises at x457–471 and rolls **left** ≈ 110–115 cap/s (≈ 320 play/s), stops over H2 (x275–284) for ≈ 1.6–1.8 s; ball B enters through the left edge ≈ 2.5 s after A (4.18, 75.89) and rolls right ≈ 110 cap/s; A rolls right again at 5.08 / 76.82 | ⌀ 14 cap (≈ 40 play). 1 death (c08 4.8, Nib walking left at x120, hit by B) |
| R | **giant saw on top** | Nib on B1 walking left toward the door reaches x≈297–315 (play ≈ 690–740) (c08 52.16, 81.30) | enters through the **left edge** and rolls right at ≈ 150 cap/s (≈ 430 play/s), faster than Nib; leaves through the right edge | radius ≈ 52 cap (≈ 150 play), centre just above the screen top: fills C0. 1 death (c08 54.9, Nib x464, caught from behind) |
| R | door | entered walking right on B1 at 84.88 (Nib right edge x≈154) | — | — |

- Owner's win (c08 55.8–84.9): jump through H5, left through the side edge into C4 (no spikes from that side), H4,
  outran the C3 saw to the right and wrapped, H3, jumped into H2 and **waited on its bottom line** while the C2 ball
  rolled under (71.0–74.2), jumped into C1, waited by ball A, ran right ahead of ball B and jumped through H1
  (78.76), walked left on B1, saw the giant saw come at x311 (81.3), **turned right**, wrapped through the right edge
  (83.7) and reached the door from the left 1.2 s ahead of the saw.
- **UNKNOWN:** whether the half saw and balls wrap at the sides (they left the screen and did not come back while
  watched); whether a dashed line can be dropped through; what C0's top edge does.

### First impressions in `batch03_captures.md` §4, checked

| stage | first impression | verdict |
|---|---|---|
| S1 | a tall wall with the door on its side | **confirmed**: a full-height pillar; the door also **swaps sides** and spikes take its place |
| S2 | a row of floor saws and a spiked overhang | **partly**: there is no floor; the 5 saws rise from the bottom edge and later shift; the "overhang" is the spawn shelter whose roof grows spikes |
| S3 | spaced blocks with spike tops | **partly**: the spikes appear only after a trigger (and not on block 1); missed: the sinking plug and the rising spike bar (the real killer) |
| S4 | a branching "tree" maze with saws along the floor | **confirmed**, with corrections: the saws are a rising, rolling belt at the bottom edge (no floor); missed: the switch bumps that open the trunks |
| S5 | five bands with dashed (fall-through) floor gaps and rolling balls | **bands confirmed; "fall-through" wrong**: the dashed lines are one-way platforms (jump up through, stand on); hazards are balls (C1, C2), a rolling half saw (C3), pop-up spikes (C4) and a giant saw (C0) |

## D. Engine mapping

| mechanic | component |
|---|---|
| walk 243, jump 63 play high, fall cap ≈ 600 | player as is (check the jump height against ours) |
| **room wrap** (sides and bottom → top, speed kept; endless fall) | **none: gap 1** — a Stage `wrap_x` / `wrap_y` mode (the player, and probably moving hazards, re-enter on the other side). `open_sides` and `kill_y` are the opposite (kill) |
| door that slides to the other side behind terrain (S1) | `moving_exit` (one hop, door disabled while moving); the slide passes behind the pillar (z order) |
| spikes appearing in place (S1, S2 roof, S3 blocks, S5 C4) | `hidden_spikes` (`up_time < 0`), fired by a zone or `fire_with` |
| rising saw row, rising saw belt (S2, S4) | `saw_blade` with `start_hidden` + `rise`; the S2 shift = step `to` on all five (chained); the S4 belt = `roll` with a loop/wrap: **gap 2** (a continuous conveyor of saws re-entering on the left) |
| trigger "Nib left the bottom / wrapped" (S1, S2 shift, S4 belt) | **gap 3**: a wrap event as a trigger; today only zones (a zone at the bottom edge can stand in) |
| sinking plug (S3), trunk openings (S4) | `moving_block` (`to`, `time`), fired by a zone or a switch |
| switch bumps (S4) | `moving_block` `switch_rect` or a `pickup` with `fire_on_collect`; the bump flattening is cosmetic |
| rising spike bar (S3) | `sliding_hazard` (vertical offset, fast) or `moving_block` + hazard top |
| rolling half saw toward Nib (S5 C3) | `saw_blade` `rise` + `roll` (±1 toward Nib: **gap 4**, `roll` direction is fixed per spec) |
| balls in C1/C2 that stop and restart (S5) | `saw_blade` `roll` with `until_x`, `hold`/`wait`, chained; entering through a side edge needs gap 1/2 |
| giant saw rolling along the top (S5 C0) | `saw_blade` radius ≈ 150 pt, centre above the room, `to` at speed 430, `trigger_rect` x line |
| one-way dashed lines (S5) | `core/stage/one_way_platform.gd` (with a dashed-outline look) |
| door entered in the air (S1, S2, S4) | `ExitDoor.enter_airborne` |

## E. To check with the owner on the phone (short)

1. Wrap: does leaving through the **top** wrap to the bottom? Do saws and balls wrap too (S4 belt, S5 C1/C2 balls)?
2. S1: what moves the door — an x line in the left half or getting near it?
3. S2: does the saw row shift a second time after a second pass? Do the roof spikes kill?
4. S3: does the spike bar rise under the other gaps too? Is the plug fired by an x line above block 1?
5. S4: does the saw belt rise for any bottom exit after a certain bump, or only in the T2–T3 column? Was the reset
   at c07 121.58 the HUD restart?
6. S5: can Nib drop down through a dashed line? Do the C4 spikes fire when coming from the right? Is the C2
   ball from the left edge the same ball that popped up?
7. Death counter: 27 deaths in L15 (S1 0, S2 9, S3 7, S4 2, S5 9), all stages cleared by the owner.
