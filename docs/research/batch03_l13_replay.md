# L13 (gravity flip) — replay measured from `B03P_c02`, `B03P_c03`, `B03P_c04`

Written 2026-12-17 from a passive landscape recording of the owner replaying reference Level 13 on the phone (no
input injected, no adb or Godot used during the analysis). It completes [batch03_l13_measured.md](batch03_l13_measured.md)
(old portrait capture: right halves of S1–S4 missing, S2 and S4 skipped) and answers the U list of
[batch03_unknowns_l13.md](batch03_unknowns_l13.md). Anything the video does not show is **UNKNOWN**. Nothing in the
spec (`tools/levels/batch03/l013.py`) was changed.

| run | content (seconds of the run) |
|---|---|
| `B03P_c02` | S1 155.2–199.6 (cleared by play), S2 202.0–240.0 |
| `B03P_c03` | S2 0.0–22.5 (cleared by play), ad, S3 44.0–73.8 (cleared), S4 76.8–180.3 (cleared by play; "Skip >>" shown from ≈ 123 s, **not** pressed), S5 197.0–240.0 |
| `B03P_c04` | S5 0.0–10.2 (cleared), level end |

Chunk gaps (frames not recorded): `c02` 239.98 → `c03` 0.04 ≈ 1.2 s; `c03` 239.98 → `c04` 0.06 ≈ 1.3 s.

## 0. Method and units

- Same units as the measured notes: **cap** = capture px (560 × 252, scale 0.35); **play** `x = cap_x × 2.857 − 160`,
  `y = cap_y × 2.857`. Times are `run@s` (seconds of that run, ≈ 30 fps, ±1 frame = ±0.033 s).
- Terrain = (74, 59, 52) ± 12, Nib = near black, background (234, 120, 81). Geometry from row / column runs and
  connected components on single frames; Nib boxes and held buttons (L / R / J filled yellow) from
  `_analysis/B03P/*.feats.jsonl`; deaths = "TAP TO RETRY" onsets plus the burst frames (the owner sometimes tapped
  before the text, `c03@13.8`).
- Scratch scripts (not committed) in the session scratchpad `l13r/` (`comps.py`, `rows.py`, `tr.py`, `s4sig.py`,
  `s3obj.py`, `deaths.py`); contact sheets in `~/qaplay-runs/batch03/_analysis/B03P/s_B03P_*.png`.

## A. Movement: when a Jump press flips

| case | run@s | Nib state at the press | result |
|---|---|---|---|
| 4 presses while rising after a flip from the floor | c02@167.55, 167.72, 167.85, 167.99 | in flight, 0.10–0.54 s after leaving the start ledge | **ignored**: y steps keep growing 1 → 9 cap/frame, Nib leaves the top (death 1 of S1) |
| 3 presses while rising, 2 while falling after a flip | c02@185.40, 185.53, 185.66; 186.03, 186.10 | in flight | **ignored** (no reversal) |
| press after walking off L1's right edge | c02@186.93 | falling, ≈ 0.18 s after leaving the edge (edge left ≈ 186.75) | **ignored**: Nib falls out of the bottom (death 2 of S1). The J button is lit in the frame (sheet `s_B03P_c02_186800_187150.png`) |
| press just after walking off an island end (upside down) | c02@227.485 (left I1 ≈ 227.45), c03@16.524 (left I1 ≈ 16.45) | ≈ 0.03–0.07 s after leaving | **flips**: the upward fall turns into an arc (c03@16.5–17.6 the arc carries Nib over pillar P2) |
| press at the start ledge's edge | c03@45.863 | ≈ 0.03 s past the edge | **flips** |
| press on a ledge that is falling away (S1 L2) | c02@194.19 | Nib 1–8 cap above the falling ledge | **flips** |
| every press on a floor or an underside | all stages | grounded | flips (no normal jump anywhere: U4 CONFIRMED) |

So: **no second flip in the air** (U3). A flip works from a surface and within a short grace after losing it
(honoured at ≤ 0.07 s, refused at 0.18 s; exact window UNKNOWN). Presses during a flip's flight are ignored.

## B. Stages

### S1 · c02@155.2–199.6 · 3 lives, 2 deaths · cleared

Full room at the life start (c02@160.0; the room never changes except L2):

| object | cap | play |
|---|---|---|
| left wall / right wall | x56–69 / x490–503 | 0–40 / 1240–1280 |
| top above the start ledge | open (only the HUD buttons, x64–115) | 40–186 open: **a flip there leaves the room** |
| ceiling C1 / C2 / C3 / C4 (y0–16) | 121–170 / 188–270 / 289–371 / 389–489 | 186–329 / 377–614 / 666–903 / 951–1240 (y 0–49) |
| ceiling gaps | 171–187, 271–288, 372–388 | 329–377, 617–663, 903–951 |
| stub under C4 (static, solid underside) | x440–455 y17–32 | 1097–1143 × 49–94 |
| start ledge L0 (spawn Nib x76–80, feet 167) | x56–119 y168–184 | 0–183 × 480–529 (spawn ≈ 63, feet 480) |
| ledges L1 / L2 / L3 (y168–184) | 154–203 / 255–304 / 356–405 | 280–423 / 569–711 / 857–1000 (top 480) |
| door ledge L4 (joins the right wall) | 440–503 y168–184 | 1097–1280 (top 480) |
| door (static, present from the start) | x456–472 y153–167 | ≈ 1143–1191 × 437–480 (centre ≈ 1167) |

No floor: open bottom under every gap.

| trap | trigger | timing | seen |
|---|---|---|---|
| **L2 falls** | Nib lands on L2 (c02@194.02) | starts 0.07–0.10 s after the landing (first move 194.118), then ≈ 5.6 cap/frame ≈ 168 cap/s ≈ **480 pt/s** linear, out of the room at 194.65 | once (only life that reached L2). L1 (stood 0.8 s, c02@191.6–192.4) and L3 (0.24 s, 196.02–196.26) did not move |

Owner's clear route (life 3, c02@188.84–198.23): L0 → flip up at x 102–111 (189.64) to C1 → flip down (190.91) to L1 →
flip up from L1's right end (192.38) drifting right to C2 → flip down (193.32) drifting right to L2 → L2 starts to fall,
flip up from it (194.19) to C3 → flip down (195.39) to L3 → flip up (196.26) to the C4 stub's underside (196.93) →
flip down (197.06) drifting right to L4 right of the door (197.73) → walk left into the door (entered 198.2).

| # | death (burst) | retry text | place | cause |
|---|---|---|---|---|
| 1 | 168.02 | 169.16 | x 75–83 cap (play ≈ 54–77), top | flipped up from the start ledge where there is no ceiling (under the HUD): left the room through the top. 4 extra presses in flight changed nothing |
| 2 | 187.0 | 188.20 | x 218–226 (play ≈ 470–490), bottom | walked off L1's right end, late press (0.18 s) did not flip, fell out of the bottom |

### S2 · c02@202.0 → c03@22.5 · 4 lives, 3 deaths · cleared (no Skip)

Room (c02@205.0): identical to the measured notes §C S2 (walls, floor y168, left ledge, pillars P1–P5, islands
I1–I4, the sky ceiling y0–16 from x113 to the right wall). **New:**

| object | cap | play |
|---|---|---|
| **door** (static, in every frame from c02@202.0) | x467–481 y153–167 | ≈ 1174–1217 × 437–480, on the floor **between P5 (1097–1140) and the right wall** |
| above P5 | no island; only the sliding sky | 951–1240: once the sky has passed, open top |

| trap | trigger | timing | seen |
|---|---|---|---|
| sky slides right | first flip up (c02@212.35 → starts ≈ 212.68; c03@15.72 → ≈ 16.2) | 60 cap/s ≈ 171 pt/s linear, reaches the right wall ≈ 6.1 s after it starts (c02@219.0): U8 confirmed for the whole room | 4/4 lives |
| I2 shrinks to x188–203 | Nib airborne under I2's left part, **either direction** (c02@219.03 rising; c03@16.9–17.1 falling through the zone after an arc) | 0.2–0.3 s (c02@219.23 → 219.43) | 3/3 lives that reached it |
| I3, I4 | Nib rose under I3's left part (c02@239.45 at x 265–273; c03@18.03 at x 264–272) and under I4's left part (c03@1.42, x 349–357); stood on I4's underside 1.5 s (c03@2.0–3.5) and three more times | **nothing moved**, no teeth (full width 255–304 / 339–388 in every frame) | |

Owner's clear route (life 4, c03@14.82–22.54): floor → flip up under I1 → walk off I1's right end upside down and flip at
once (16.52): the arc carries Nib over P2 (lands on P2's top 17.19) → floor → flip up under I3 (18.03) drifting right onto
the **sliding sky's underside** between I3 and I4 (18.93) → flip down (19.36) → floor between P4 and P5 (20.40) → flip
up (20.43) drifting right onto the sky's underside **right of P5** (21.07; sky edge then at x 407 cap) → walk right to
x 482–490 → flip down (21.24, sky edge at x 417) → floor right of the door (21.90) → walk left into the door (22.54).
The sky reaches x 482 at ≈ 22.3: **P5 is passed by riding the sky before it leaves** (a race of ≈ 1 s here).

| # | death | retry text | place | cause |
|---|---|---|---|---|
| 1 | c02@219.6 | 220.64 | x 208–216 cap, top | rose under I2's left part, drifted onto its right part, I2 had shrunk: out of the top |
| 2 | c02@230.7 | 231.70 | x 181–189, top | rose straight up under I2's left part (229.96): shrunk, out of the top |
| 3 | c03@13.8 | (tapped before the text) | x 402–411, top | walking upside down on I4 to the right, walked off its right end (≈ 13.6): fell up into the open top; a press at 13.68 (≈ 0.1 s late) did not flip |

Life 3 (c02@233.6 → c03@13.8) explored: landed on the shrunk I2 piece (237.78), then I3, I4; flipped between I4 and
the floor left of P5 three times (c03@3.5–12.4) without finding a way over P5.

### S3 · c03@44.0–73.8 · 3 lives, 2 deaths · cleared

Room (c03@46.0; left part static in every frame, only I4 and the door move):

| object | cap | play |
|---|---|---|
| left wall | x56–69 | 0–40 |
| **right side** | no wall, no terrain at x ≥ 473 | **open**: leaving at the right kills |
| start ledge (spawn Nib x76–80, feet 184) | x56–86 y185–200 | 0–89 × 529–574 |
| platforms P1 / P2 / P3 (y202–217) | 137–186 / 238–287 / 339–388 | 231–374 / 520–663 / 809–951 (top 577) |
| islands I1 / I2 / I3 (y17–32) | 87–136 / 188–237 / 289–338 | 89–231 / 377–520 / 666–809 (y 49–94) |
| **island I4** (y17–32, the elevator) | 389–438 | 951–1094 |
| **door on a pedestal** (one moving unit) | frame x457–472 y168–200, door x458–470 y170–184 | ≈ 1146–1191 × 480–574, door 1149–1186 × 486–529 |

No floor and no ceiling outside these pieces.

| # | trap | trigger | timing / speed |
|---|---|---|---|
| R | **I4 descends** | Nib reaches I4's underside (c03@57.6; c03@≈70.4) | linear ≈ 42 cap/s ≈ **121 pt/s** down (70.725 y32 → 72.731 y117); still moving at 59.83 (y111–127) after the death; reset at the respawn. End point UNKNOWN |
| R | **door rises** | same moment as I4 | linear ≈ 29 cap/s ≈ **83 pt/s** up (door top 170 → 100 at 72.73) |
| R | **sideways gravity** | Jump pressed while Nib stands under I4 (2/2: c03@58.03, 72.16) | Nib is drawn turned 90° and **falls to the right**, accelerating like a flip (x steps 1, 2, 3, 4, 6, 6, 10, 9, 10, 11, 13 cap/frame), at nearly constant height. With the door raised to his height he enters it in the air (72.43); too early, he passes over the low door and leaves the room at the right (58.43) |

Owner's clear route (life 3, c03@62.07–72.46): ledge → I1 → P1 → I2 → P2 → I3 → P3 (flips up and down, 62.3–69.6) →
flip up from P3's right end (69.69) drifting right onto I4's underside (≈ 70.4) → ride I4 down ≈ 1.7 s while the door
rises → Jump (72.16): fall sideways right into the door (entered 72.46).

| # | death | retry text | place | cause |
|---|---|---|---|---|
| 1 | c03@58.43 | 59.46 | x ≈ 500 cap, y 60–66 (right edge) | Jump on I4 after 0.4 s (door still low, top y 152): fell right over the door and out of the open right side |
| 2 | c03@≈60.6 | 61.77 | x 89–97, bottom | walked off the start ledge right after the respawn, no flip, fell out of the bottom |

### S4 · c03@76.8–180.3 · 10 lives, 9 deaths · cleared by play (Skip not used)

Room at the life start (c03@78.0; the owner stood still at the spawn 76.8–83.7):

| object | cap | play |
|---|---|---|
| left / right wall | x56–69 / x490–503 | 0–40 / 1240–1280 |
| ceiling at the start | **only C1** x121–170 y0–16 | 186–329 × 0–49; everything else open |
| left ledge / right ledge (y185–200) | 56–136 / 423–503 | 0–231 / 1049–1280 (top 529) |
| upper bar / lower bar | x205–338 y202–217 / y235–251 | 426–809 × 577–623 / 671–720 |
| **spawn** | Nib x277–281, feet 234, between the two bars | **≈ 631–646 (centre ≈ 640), feet 671**, in the tunnel between the bars |
| wall nub | x70–75 y88–95 | 40–57 × 251–274 |
| **door** (static, present from the start, every life) | x456–470 y170–184 | ≈ 1143–1186 × 486–529, on the right ledge |
| flip block (lane, docks under C1) | x154–170, docked y17–35 | 280–329 × 49–103 |

| # | trap | trigger | effect |
|---|---|---|---|
| R | **wall nub = trigger** | Nib comes near it (4/4: c03@98.34, 135.97 rising along the wall, body x 70–78 at y 92–102; 159.76 at y 105–116; 111.44 **falling** at x 85–93, ≈ 10 cap from it): never touched, it retracts first | the nub goes flush into the wall in 1 frame and **three ceiling pieces slide in from above** in ≈ 0.13 s (98.51 → 98.65): top-left x56–86 (play 0–89), centre piece x272–287 with a rounded bump x275–284 y17–22 (play 617–663 × 0–49, bump 626–654 × 49–66), right block x373–422 (play 906–1049). They stay for the rest of the life (160.07–180.3) and reset at a death (107.40) |
| R | flip block | as U12 / U13 (below) | enters from the bottom after a flip up; in the clear life 0.80 s after the flip (170.89 → 171.69, block had just fallen); a flip down while it rises slows, stops and reverses it (172.10 → stop at y66 ≈ 172.45 → down) |
| R | open top / open bottom | | see deaths |

The centre piece (the "hanging piece" of U15) did not move while seen (c03@160.1–180.3); Nib never touched it.

Owner's clear route (life 10, c03@155.35–180.31): spawn → walk left in the tunnel, flip up (156.69) through the lane to
C1 → flip down (158.33) to the left ledge → flip up along the left wall (159.36): **nub retracts, ceilings appear** →
down to the ledge → up to C1 (162.27) → several flips C1 ↔ ledge timing the block (165.2–170.9) → flip down from C1's
right part over the lane (172.10) while the block is still below, drifting right onto the upper bar (172.93) → walk to
its right end → flip up (177.74) drifting right onto the **new right ceiling block** (178.54) → walk right, flip down
(179.41) drifting right onto the right ledge → into the door (180.3). Without the right block that last flip up exits
the top (cf. death 7 for the centre).

| # | death (burst) | retry text | place (cap) | cause |
|---|---|---|---|---|
| 1 | ≈ 86.5 | 87.48 | x 157–161 at the dock under C1 | flipped up the lane and stood upside down at the dock spot: the rising block hit him from below |
| 2 | 105.80 | 106.80 | x 144–152, y 39–49 | flipped down from C1 with the docked block falling beside him, drifted right into the block's **left side at mid-height** (block x154–170 y34–59) |
| 3 | ≈ 113.7 | 114.79 | x 191–199, top | ran right off the left ledge and flipped up: open top right of C1 |
| 4 | ≈ 117.6 | 118.56 | x ≈ 205, bottom | walked left in the tunnel off the lower bar's left end, fell out of the bottom (Nib mostly behind the R button) |
| 5 | 126.98 | 127.99 | x 139–148 → burst at 144–152, y 20–30 | walking right **upside down on C1 into the docked block's side** (block x154–170 y17–35, not moving) = checklist N3 |
| 6 | ≈ 129.8 | 130.86 | x ≈ 205, bottom | same as 4 |
| 7 | 146.1 | 147.17 | x 260–268, top | flipped up from the upper bar left of the centre piece (x272): open top (nub had been triggered at 135.97) |
| 8 | ≈ 149.9 | 150.91 | x ≈ 170–200, bottom | upside down under the upper bar, walked off its left end, flipped down: fell out of the bottom |
| 9 | 154.1 | 155.22 | x 118, top | walking left upside down on C1, walked off its left end (x121): open top (nub not triggered in that life) |

### S5 · c03@197.0 → c04@10.2 · 2 lives, 1 death · cleared

Room re-checked at c03@200.0: identical to the measured notes §C S5 (inner wall, corridors, half saws at cap
x 229 / 330 / 431 on the inner wall's underside and 179 / 280 / 381 on the floor, ceiling and floor blocks, door x87–102
y67–83).

| trap | trigger | seen |
|---|---|---|
| ceiling half saw | Nib walking right upside down into C1 (x 215–223 at c03@218.01; saw x 223–235) | **kills**: burst at 218.04 (retry text 219.01) |
| shaft floor | Nib stood on it 6.8 s (c03@233.1–239.9, x 483–487) | nothing happened |
| shaft roof | Nib rising in the shaft (c04@2.43 flip, roof open by 2.9) | opens (as measured before); Nib steered left onto the upper corridor ceiling (3.23) |
| chasing saw | Nib stood upside down on the upper corridor ceiling at its right end **2.6 s** (c04@3.23–5.83, x 429–446): no saw. Flip down at 6.10 (x 422–431) with L held, **landed at x 414–420 at 6.368**: saw edge at the right wall **6.435** (+0.07 s) | started; Nib then flipped along the corridor leftwards ahead of it |
| pit by the door | Nib upside down heading left at x 137–143 (c04@9.74) | opens 9.777 → 10.011 (x 103 → 137, from the door side outward, 0.23 s); Nib flipped down at 9.88 and entered the door at 10.18 landing at x 102–108 |

Deaths: 1 (c03@218.04, ceiling half saw C1). Clear: life 2, door c04@10.18.

## C. Answers to U items

| id | answer | evidence | effect on l013.py |
|---|---|---|---|
| U1 | S1 right half: L2 (569–711) falls 0.07–0.10 s after a landing at ≈ 480 pt/s; ledges L3 857–1000 and L4 1097–1280 (door ledge); ceilings C3 666–903, C4 951–1240 with a static stub 1097–1143 × 49–94; door ≈ 1143–1191 on L4, static | c02@160.0 geometry; L2 194.02–194.65; route 188.84–198.23 | S1 is 5 ledges / 4 ceilings, not 3 / 2; our C2End and LandTeeth are not the reference (can stay as ADDED only on top of the real L2 drop). Ledge top is play 480, ours 528 |
| U2 | top-left above the start ledge is **open**: a flip there leaves the room | death c02@168.02 at x 75–83 | add the open top over x 40–186 (ours: wall + ceiling) |
| U3 | **No** second flip in the air; extra presses in flight are ignored; only a short grace after leaving a surface (≤ 0.07 s honoured, 0.18 s refused) | §A: c02@167.55–167.99, 185.40–186.10, 186.93; honoured c02@227.485, c03@16.524, 45.863 | `flip_in_air: True` (unlimited) contradicts: needs "grounded + coyote grace" only. Routes relying on air flips must be re-checked |
| U4 | CONFIRMED: no normal jump | every press in 5 stages | – |
| U5 | S2 door static on the floor between P5 and the right wall, play ≈ 1174–1217, present from the start; reached by riding the sliding sky over P5 and flipping down beyond it | c02@205.0 component x467–481; route c03@20.43–22.54 | contradicts ours (door 1056 between P4 and P5, "no flip clears P5"). The sky race to pass P5 is the reference solution |
| U6 | no trap in S2's right half besides the sky race; the right-half death seen: walking off I4's right end upside down into the open top | c03@13.6–13.8 | I4Teeth (A2) and I3 shrink (A1) stay ADDED only |
| U7 | I3 and I4 **do not** shrink or move, I4 has no teeth | c02@239.45, c03@18.03 (I3); c03@1.42, 2.0–3.5, 6.0–6.7, 8.6–10.2, 12.0–13.5 (I4) | ours A1 / A2 are additions, not the reference |
| U8 | CONFIRMED: the sky slides to the right wall and is gone ≈ 6.1 s after it starts | c02@213.0–219.0 | – |
| U9 | S3 right half: no right wall (open side); I4 951–1094 descends ≈ 121 pt/s when Nib reaches its underside while the door on its pedestal (1146–1191) rises ≈ 83 pt/s; **Jump under I4 turns gravity to the right**; the door is entered in that sideways fall once it has risen to Nib's height | c03@57.6–59.8, 70.4–72.46 | contradicts ours (P2 collapse, I3 slide, right platform + right wall). Needs an engine feature: sideways gravity on a flip from I4, plus a linked elevator / rising door |
| U10 | S4 door static on the right ledge (≈ 1143–1186 × 486–529), present from the life start; the right half has no trap of its own: the route needs the right ceiling block that the wall nub spawns | c03@78.0 component x456–470; clear 177.74–180.3 | contradicts ours (door on the lower right bar at y 672, second block FlipBlock2). The old "no door on the skip screen" reading is superseded |
| U11 | **CONTRADICTS**: the block kills on its side, docked and still (N3) and while falling | c03@126.92–126.98 (docked, Nib upside down walking into its left side); c03@105.76–105.80 (mid-height, both falling) | `spiked` teeth-only is wrong: the whole block must kill (VTC: show it as lethal on the sides too) |
| U12 | CONFIRMED: not in the room at a life start; nothing appears while Nib stands 7 s at the spawn | c03@76.8–83.7 | – |
| U13 | CONFIRMED (accelerating body that slows and reverses): c03@172.10 flip down while rising → stops at y 66 ≈ 172.45 → falls. Mid-life entry 0.80 s after a flip up when the block had only just fallen out (170.89 → 171.69): the delay depends on how far it has fallen, not on two fixed rests | c03@169.96–172.96 | our fixed `rest_fall` 1.0 s is an approximation; a falling body with a depth limit fits 0.80 s here and 1.0–1.3 s in the old run |
| U14 | the nub is a **proximity trigger**: it retracts when Nib comes within ≈ 10 cap (4/4, also passing 10 cap away while falling) and makes three ceiling pieces slide in (0–89, 617–663 with bump, 906–1049); they last the life and reset on death. Never touched (it retracts first) | c03@98.34, 111.44, 135.97, 159.76; pieces 98.51–98.65 | not built in ours; required by the reference route (right block 906–1049). New stage logic |
| U15 | the hanging piece is the nub's centre ceiling piece (617–663 × 0–49, bump to y 66); static while seen | c03@160.1–180.3 | build with U14; its contact behaviour UNKNOWN |
| U16 | spawn play x ≈ 631–646 (centre ≈ 640), feet 671, on the lower bar inside the tunnel between the bars | c03@77.0 (idle 76.8–83.7) | contradicts ours (x 96) |
| U17 | the **ceiling** half saw kills | c03@218.01–218.04 | ours (saw_blade, kills) confirmed for ceiling saws; floor saw see below |
| U18 | partial: standing upside down 2.6 s on the upper corridor ceiling at its right end (play ≈ 1071–1109) does **not** start the saw; a landing at cap 414–420 (play ≈ 1023–1040) started it (visible 0.07 s later) | c04@3.23–5.83, 6.368, 6.435 | consistent with our FLOOR trigger; landing vs an x line still not separable |
| U19 | not settled: the pit opened again for a ceiling walker (x 137–143, c04@9.74 → 9.777–10.011) | c04@9.74–10.18 | – |
| U20 | deaths this replay: S1 2, S2 3, S3 2, S4 9, S5 1 = 17 | retry onsets / bursts above | information |

## D. Contradictions with the draft (summary)

1. `FLIP_RULE.flip_in_air` unlimited vs the reference: no flip in flight, only a short grace after leaving a surface.
2. 013·1: the reference has 5 ledges, 4 ceilings, a falling L2 and an open top above the start; door on L4 at ≈ 1167,
   ledge top 480 (ours 528).
3. 013·2: door right of P5 (≈ 1195), reached by riding the sliding sky over P5; ours puts it at 1056. I3 / I4 static.
4. 013·3: right half = I4 elevator + rising door on a pedestal + sideways gravity + open right side; ours is our own.
5. 013·4: spawn ≈ 640 in the tunnel; door on the right ledge from the start; only C1 at the start, three more ceiling
   pieces after the nub trigger (needed for the route); the block kills on its sides; ours spawn 96, door on the lower
   right bar, two fixed ceilings, a second block.
6. 013·5: nothing contradicts; the reference shaft floor is safe (6.8 s), so `ShaftSaw` (A1) is ours only (already ADDED).

## E. Still UNKNOWN (needs the owner)

- **013·5 floor half saw**: not touched (the owner stood 10.7 s at x 131–135 left of it, c03@199.4–210.1, and touched
  the ceiling one instead). Phone: walk into the first floor half saw.
- **013·5 saw start (U18)**: flip down at once at the right end of the upper corridor (cap ≥ 430, play ≥ 1070) and
  stand still 2 s **without** moving left: saw or not.
- **013·5 pit for a floor walker (U19)**: walk to the door on the floor.
- **013·4 nub on contact (U14)**: it retracts before Nib reaches it; whether touching it kills cannot be tested if it
  always retracts (low priority).
- **013·4 centre piece contact (U15)**: never touched (flip up under x 272–287 after triggering the nub).
- **013·3**: whether Jump turns gravity sideways only under I4 or anywhere right of P3; where I4 / the door stop if
  Nib waits; what a Jump on I4 does once the door is above Nib.
- **013·1**: L2 seen falling once; whether L1 / L3 fall after a longer stand (L1 0.8 s, L3 0.24 s did not).
- **Flip grace window**: between 0.07 s (honoured) and 0.18 s (refused).
