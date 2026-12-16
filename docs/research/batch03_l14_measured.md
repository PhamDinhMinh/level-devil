# L14 (one physics change per stage) — measured from `L13b_c01` … `L13b_c05`

Source: passive recordings of the **owner** playing reference Level 14 on the phone (QaPlay wait-only capture, **no
input injected**). All five stages were **cleared by play** (door entry), none skipped. Nothing here is a guess;
anything the video cannot settle is marked **UNKNOWN**. Research only: the layouts below are not a design.

| run | content (seconds of the run) |
|---|---|
| `L13b_c01` | 160–167.7 devil transition; **S1** 167.7–225.2; interstitial ad from 227.5 |
| `L13b_c02` | ad to 39; **S2** 44.9–169.1; ad 170–191; **S3** from 195.2 |
| `L13b_c03` | **S3** (one 120 s life 0–106, then 7 deaths) |
| `L13b_c04` | **S3** end 46.1; ad 47–86, "AD-FREE" offer; **S4** 91.9–124.4; **S5** from 128.6 |
| `L13b_c05` | **S5** end 51.2; ad 52.8–≈145; map (then L15, not covered here) |

## 0. Method and units

- **cap px** = capture pixel (560 × 252, scale 0.35, ≈ 30 fps, 33.4 ms). **play px** (≈ our pt):
  `play_x = cap_x × 2.857 − 160`, `play_y = cap_y × 2.857`.
- The L13 §0 positions still hold: room walls cap x56–69 / x490–503, HUD top bar y0–16, buttons L (105, 228),
  R (185, 228), Jump (452, 233) read from their filled state (254, 184, 84); "TAP TO RETRY" in cap x238–322 y37–49.
  **Colours differ from L13:** background (205, 119, 72), terrain (64, 50, 43) (L13: 234, 120, 81 / 74, 59, 52);
  Nib still black (R, G < 25). Saws, spikes and moving blocks are drawn in the terrain colour.
- Deaths = onsets of "TAP TO RETRY". It appears ≈ 1.0 s after a hazard death and ≈ 1.2–1.9 s after Nib leaves the
  bottom of the screen; the room resets ≈ 0.4 s after the text. Every trap below is back in its start state at each
  respawn (all its trigger events repeat in every life).
- Physics fits: least-squares parabola on Nib's top edge, frame by frame. Speeds are linear fits over ≥ 0.3 s.
- Scratch tools (not committed): `~/qaplay-runs/batch03/_analysis/l14/` (`extract.py` features, `ev.py` / `w/evs.py`
  terrain-change events, `comp.py` / `w/btrk.py` block tracking, `w/nib.py` per-frame Nib + buttons, `w/pfit.py`
  parabola fit, `w/rg.py`, `w/rs.py`, `w/cs.py` region / row / column scans, `w/dd.py` deaths).

## A. Stage timeline

| stage | recording, seconds | deaths (TAP TO RETRY onsets) | result |
|---|---|---|---|
| S1 | c01 167.7–225.2 | 5: 175.48, 184.22, 192.69, 203.95, 214.83 | **cleared**, door entered in the air at 224.6–224.7 |
| S2 | c02 44.9–169.1 | 10: 49.88, 53.24, 62.93, 66.44, 72.72, 93.31, 97.72, 124.60, 144.03, 147.98 | **cleared**, door ≈ 168.1–168.4 |
| S3 | c02 195.2 → c04 46.1 | 11: c02 200.36, 209.26, 225.34; c03 106.37, 127.52, 145.82, 169.35, 189.91, 210.67, 234.09; c04 16.00 | **cleared**, door 45.49–45.52 |
| S4 | c04 91.9–124.4 | 2: 101.41, 113.01 | **cleared**, door entered falling ≈ 124.0 |
| S5 | c04 128.6 → c05 51.2 | 19: c04 130.37, 132.68, 137.94, 140.48, 146.43, 149.70, 152.44, 160.00, 167.01, 193.83, 199.09, 201.93, 212.27, 215.18, 219.41, 222.38, 226.29, 231.09; c05 20.78 | **cleared**, door ≈ 50.7–50.9 |

Total **47** "TAP TO RETRY" screens (the captures note estimated ≈ 50). S5 also has two restarts with no death
screen (c04 143.95, 206.64): probably the HUD restart button, **UNKNOWN**.

## B. Movement: the normal run-and-jump, with a different physics rule in each stage

There is no gravity flip or flight in L14: Jump is an ordinary ground jump (no air jump was seen: presses in the air
did nothing, S2 120.7 s, S4 93.7–94.6 s, S5 131.2 s). What changes is **gravity, fall speed and walk speed, per
stage** (and in S3 inside the stage). Nib's sprite: standing 5 × 14 cap, jump pose 9 × 11 cap, as L12/L13.

| stage | walk (cap/s → play/s) | gravity (cap/s² → play/s²) | jump v0 | jump rise (top edge) | fall | compare |
|---|---|---|---|---|---|---|
| S1 | **86 → 246** | **≈ 820–950 → 2 350–2 700** | ≈ 180 cap/s (≈ 515 play/s) | 20 cap (57 play; feet ≈ 22–23 cap = 63–66 play), apex 0.20–0.23 s, flat air time 0.40–0.43 s, length 34–38 cap (97–109 play) | not capped in the short falls seen | = L12 ground jump (24 cap, apex 0.23 s); walk = L13 (85) |
| S2 | 85 → 243 (also in the air) | **≈ 137–144 → 390–410** (fits 46.09–47.75, 151.62–152.65; residual ≤ 3.6 px) | ≈ 135–144 cap/s (≈ 385–410 play/s) | **≈ 72 cap (206 play)**, apex ≈ 1.0 s | **capped at 53 cap/s (150 play/s)**, constant 1.7 cap per frame (150.6–151.5, 60.0–61.0) | low gravity, ≈ 1/6 of S1 |
| S3 | **changes at floor buttons**: 86 at the start → **≈ 31 (89)** after button 1 → **≈ 175 (500)** after button 2 → **≈ 32 (91)** after the corridor-3 button | jump like S1 (rise 18–19 cap, air 0.43 s, c04 18.41) | — | — | — | "sudden speed change" (library #20) |
| S4 | **≈ 208 → 594** (fits 95.0–96.9, 93.6–94.6) | — | — | no jump seen (only ground = spawn block) | **constant 19 cap/s (54 play/s)** from the first frame off the block, also sliding down walls | very slow fall, very fast run |
| S5 | ≈ 82 → 234 | **≈ 1 700 → 4 800** (fit 23.69–23.89) | ≈ 104 cap/s (≈ 300 play/s) | **≈ 6–7 cap (17–20 play)**, apex 0.07 s | **capped ≈ 10.5 cap per frame ≈ 315 cap/s (≈ 900 play/s)**, reached in 2–3 frames | heavy gravity; a walk-off drops almost straight down |

- In S4 Nib kept running with no button held (92.06–92.32 s) and reversed only on L/R; whether this is an auto-run
  or momentum is **UNKNOWN**.
- In S5 Nib moved with the moving platforms he stood on (no button held, 30.0–32.7, 45.5–50.1 s).
- S1 spring: launch ≈ 10–11 cap per frame (≈ 300–320 cap/s ≈ 860–915 play/s), apex 63 cap (180 play) above the pad
  after 0.37 s (frame deltas 11, 9, 9, 7, 7, 6, 4, 4, 3, 3, 1, 0), consistent with S1 gravity.

## C. Stages

### S1 · two floors, pop-up spikes, a spring and a hole · 5 deaths · cleared

| object | cap | play |
|---|---|---|
| left / right wall | x56–69 / x490–503 | x0–37 / x1240–1280 |
| ceiling | y0–16 | y0–46 |
| shelf (upper floor) | x56–455 y118–133 | x0–1143 y337–383 |
| gap right of the shelf | x456–489 | x1143–1240 (97 wide) |
| floor | x56–503 y168–200 (no terrain below: button area) | x0–1280 y480–574 |
| spring pad (T shape, top bar 17 wide) | x473–489 y165–167, stem x480–483 | x1191–1240 y471–480 |
| door (on the shelf, left end) | x87–102 y101–117 | x89–134 y289–337 |
| spawn (floor) | Nib x90–94 feet 167 | x97–111 feet 480 |

| # | trap | trigger | timing / speed | size / result |
|---|---|---|---|---|
| R | **floor spikes pop up** | Nib on the floor reaches right edge **x ≈ 231–232 cap (play ≈ 500)**, 6/6 lives (169.27, 177.57, 186.63, 195.00, 206.21, 217.01) | up in 2 frames (0.07 s), stay up | 3 teeth x272–287 y163–167 (play 617–663 × 466–480, 46 × 14). Owner jumped them; they killed only after the hole (life 4) |
| R | **spring pad** (route, not a trap) | Nib lands on it | pad rises ≈ 9 cap, launch see §B | lifts Nib from the floor to shelf height through the right gap |
| R | **shelf spikes pop up** | Nib walking left on the shelf at **x ≈ 360–365 (play ≈ 870–880)**, ≈ 40 cap before them, 6/6 lives | up in 2 frames | 3 teeth x305–321 y112–117 (play 711–760 × 320–337). Killed lives 1 (landed on them), 2 (walked back into them), 3 (walked in) |
| R | **shelf hole** | Nib's left edge **≤ x ≈ 292–294 (play ≈ 676)**, i.e. just after landing past the shelf spikes, 4/4 lives that got there | erodes right → left, ≈ 4 cap per frame, open in 0.13 s | x256–270 (play 571–614, 43 wide), 15 cap left of the spikes; it opens over the floor spikes: life 4 fell through onto them (202.99) |
| R | **door spikes pop up** | Nib walking left at **x ≈ 146 (play ≈ 257)**, 28 cap before them, 2/2 lives (213.49, 224.16) | up in 2 frames | 3 teeth x104–119 y112–117 (play 137–183 × 320–337), right in front of the door. Killed life 5 |
| R | door | entered **in the air** at 224.59–224.72 (jump from x124–132 over the door spikes, overlap on the way down) | door closes and sinks into the shelf 225.2–225.5 | — |

Winning route (life 6): floor right, jump the floor spikes (217.57), spring at the right end (220.04), steer left onto
the shelf, jump the shelf spikes (222.12), jump the hole the moment it opens (222.79), jump the door spikes into the
door (224.39). **First impression "long corridor with spike strips": confirmed** (two floors, three pop-up strips,
plus a spring and a hole that were not noted).

### S2 · open pit, platforms from below · 10 deaths · cleared (low gravity)

| object | cap | play |
|---|---|---|
| left / right wall, ceiling | as S1 | |
| start ledge | x56–86 y185–200 | x0–89 y529–574 |
| door ledge (right wall) | x457–503 y51–66 | x1146–1280 y146–191 |
| door | x473–488 y34–50 | x1191–1237 y97–146 |
| spike block (static base, rises out of the bottom edge) | x256–287 from y202 down | x571–663 from y577 |
| spawn | Nib x76–80 feet 184 | x57–71 feet 529 |

**No floor:** the bottom is open (9 of the 10 deaths are falls out of the bottom). All moving pieces come up from
below the screen. Their sequence repeats exactly in every life (timer chain after the first trigger):

| # | trap | trigger | timing / speed | size / result |
|---|---|---|---|---|
| R | **spike teeth pop** | Nib (in the air) reaches **x ≈ 209–219 cap (play ≈ 440–470)** (4 lives timed; seen in every life that got there) | 2 frames | teeth on the block top y196–201 (6 cap). Life 1 landed on them (48.85) |
| R | **pillar A rises** | **0.47–0.51 s after the teeth** (4/4 timed) | from below to top y206 at **≈ 100 cap/s (285 play/s)** | x196–229 (play 400–497, 97 wide), top play 589. A real landing spot |
| R | **pillar B rises** | **0.90–1.14 s after A** (7/7) | same speed, to top y206 | x314–347 (play 737–834): looks like the way across the spike block |
| R | **A and B sink** | Nib (jumping right off A) passes **x ≈ 249–267 cap (play ≈ 550–600)**, 5/5 | back down at **≈ 27 cap/s (77 play/s)**, gone in 1.6 s | the "bridge" B drops away under the jump: life 2 fell where B had been (60.99) |
| R | **lift C** (real) | **1.77–1.81 s after the sink starts** (5/5) | rises from below at **≈ 32–33 cap/s (91–94 play/s)** to top y66 | x136–187, 16 tall (play 229–377, 143 × 46). Carries Nib up |
| R | **saw drop onto C** | C's top reaches **y ≈ 88** (2 timed: 86.98, 159.04; saws seen in all 4 lives that rode C) | 3 saws appear under the ceiling (y17–31) and drop at **≈ 53 cap/s (151 play/s)** until they rest on C (y65) | 3 discs Ø ≈ 15 cap (43 play), centres x≈145, 162, 179, the width of C. A rider who stays on C is cut; the owner jumped off at the top each time |
| R | **plate D** (fake) | **≈ 1.45 s after the saws appear** (2/2 timed) | rises from below at 32 cap/s all the way to the ceiling (y18) | x356–404, 16 tall (play 857–997). **Not solid**: Nib fell straight through it at constant fall speed (90.6–91.1 s, death 91.40) |
| R | **plate E** (real, shrinking) | **2.0 s after D** (4/4) | rises at 32–33 cap/s to top ≈ y92; from top ≈ 106 it **shrinks from both ends ≈ 1 cap per side per frame** (≈ 30 cap/s, 86 play/s per side), gone in ≈ 0.8 s | x404–452, 16 tall (play 994–1134). Life 7 stood at its left end and dropped when it shrank away (120.4 s) |
| R | door | entered after a jump from E (167.31) onto the door ledge, 168.1–168.4 | — | — |

- Deaths: spike teeth 1 (48.85); falls 9 — early drops left before any platform (lives 2, 4, 7, 10: x≈126–155),
  next to A (life 5), where B sank (life 3), through fake D (life 6), off shrinking E (life 7), off E's left edge
  while low (life 8, 141.9).
- Winning route: jump from the ledge, land on A (151.59), jump right (B sinks), fall left onto C as it comes up,
  ride C up and jump off before the saws, fall onto E (not D) at the bottom, ride E up, jump to the door ledge
  before E is gone.
- **First impression "floating blocks that move into place": partly confirmed** — the blocks rise from below, but
  two of them betray (B sinks, D is not solid), E shrinks and C brings a saw drop.

### S3 · three corridors, speed buttons, three saw runs · 11 deaths · cleared

| object | cap | play |
|---|---|---|
| left wall (thick below y67) / right wall | x56–87 y67–200 / x490–503 | x0–91 / x1240–1280 |
| ceiling | y0–32 | y0–91 |
| spawn ledge | x56–102 y51–66 (spawn Nib x90–94 feet 49) | x0–134 y146–191 (feet 140) |
| corridor 1 / 2 / 3 (inner height) | y33–83 / y101–134 / y151–184 | y94–240 / y289–386 / y431–529 |
| shelf 1 (corridor-1 floor) | x56–472 y84–100; gap x473–489 at the right wall | x0–1191 y240–289; gap 49 wide |
| shelf 2 | x56–503 y135–150 | x0–1280 y386–431 |
| floor | y185–200 | y529–574 |
| central posts (hang from each ceiling) | x272–287: y33–66, y101–116, y151–167 | x617–663 |
| **floor buttons** (rounded humps under each post) | x275–284, 6 tall, tops y78, y128, y179 | x626–654 |
| button 3 (right end of corridor 2) | x476–486 y128–134 | x1200–1231 y366–386 |
| door (corridor 3, right end, on the floor) | x457–472 y168–184 | x1146–1191 y480–529 |

Nib passes under each post (17 cap clear, Nib 14 tall) and steps on its button; a pressed button sinks 2 cap.

| # | trap | trigger | timing / speed | size / result |
|---|---|---|---|---|
| R | **button 1 → slow walk** | Nib on the corridor-1 button (x ≈ 265–273), every life | walk 86 → **≈ 31 cap/s (89 play/s)** from that moment | — |
| R | **saw 1** | **0.40 s after button 1** (every life; 5 timed) | enters from the right wall at corridor-1 height, rolls left at **≈ 69 cap/s (197 play/s)**, constant, to the left end (≈ 6 s), then rests at x88–98 | Ø ≈ 26 cap (74 play). Faster than the slowed Nib: killed lives 1 (jumped into it, 199.31) and 2 (caught going left, 208.2) |
| R | **hole in shelf 1** | **1.6 s after saw 1 appears** (2/2 timed) | opens from x102 to x88 in 9 frames (0.3 s) | x88–103 (play 91–137) by the left wall: the only way down to corridor 2 (owner dropped through ≈ 1 s ahead of the saw) |
| R | **button 2 → fast walk + spikes** | Nib on the corridor-2 button (x ≈ 264–273), every time | walk 31 → **≈ 175 cap/s (500 play/s)**; spikes pop **0.10 s** later | 3 teeth x358–372 y128–134 (play 863–906 × 366–386), 75 cap ahead: at the new speed Nib reaches them in ≈ 0.45 s. Killed 3 lives (225.34, 127.52, 145.82) |
| R | **button 3 → spikes off, hole, saw 2** | Nib reaches button 3 at the right end (x ≈ 466–474) | spikes retract at once; hole in shelf 2 at x88–102 opens **0.5 s** later (4–5 frames); **saw 2** appears at the right end **0.65–0.7 s** later and rolls left at **≈ 205 cap/s (585 play/s)** | saw Ø ≈ 31 cap (89 play), fills corridor 2. Kills a Nib still at the button (106.37, 210.67) and catches him at the far-left hole (169.35, 189.91, 234.09, c04 16.00): 6 deaths |
| R | **saw 2 follows into corridor 3** | after resting at the hole (37.5–42.0 in the winning life, 4.7 s) it drops to corridor 3 and rolls right at **≈ 105 cap/s (300 play/s)** from 42.27 | Nib, slowed by the corridor-3 button (39.3), reached the door ≈ 10 cap ahead of it | trigger of the drop **UNKNOWN** (seen once) |
| R | door | walked into at 45.49–45.52 (x452–460) | — | — |

- The slow / fast state carries from corridor to corridor (fast through corridor 3's left half until its button).
  Every respawn starts at 86 cap/s. Whether the speed buttons toggle or set fixed values is **UNKNOWN** (both fit:
  slow, fast, slow).
- The gap x473–489 at the right end of shelf 1 was never used (it would drop to button 3): **UNKNOWN** whether it is a
  shortcut or a trap.
- **First impression "three horizontal corridors with a saw": confirmed**, with three saw runs (one saw per
  corridor, the second follows into the third) and speed-changing floor buttons.

### S4 · open room, the pulsing saw and four wall buttons · 2 deaths · cleared

| object | cap | play |
|---|---|---|
| walls, ceiling | as S1 | |
| spawn block (top centre) | x272–287 y34–49 (spawn Nib x277–281 feet 33) | x617–663 y97–143 (feet 94) |
| pole (bottom centre) | x272–287 y235–251 | x617–663 y671–720 |
| saw on the pole | centre ≈ (280, 226) | ≈ (640, 646) |
| wall buttons (small bumps, ≈ 6 × 8) | 1: right x484–489 y72–79; 2: left x70–74 y105–112; 3: right y139–146; 4: left y172–179 | 1: x1223–1240 y206–229; 2: x40–54 y300–323; 3: y397–420; 4: y491–514 |

No floor: the bottom is open. Only one button is shown at a time; touching it (Nib against that wall at its height)
removes it, shows the next and shrinks the saw by one step.

| # | trap | trigger | timing / speed | size / result |
|---|---|---|---|---|
| R | **saw grows** | life start | from the bare pole to **r ≈ 64 cap (183 play)** in ≈ 1.1 s (92.1–93.2) | top of the saw at y ≈ 162 (play 463): half the room height |
| R | **button sequence shrinks the saw** | button touched (9 touches in 3 lives: 94.6, 96.9; 103.9, 106.1, 108.5; 115.6, 117.8, 120.0, 121.4) | each touch: next button appears within 0.1 s; saw shrinks over ≈ 0.6–0.8 s | radius **64 → 52 → 35 → 18 cap** (183 → 149 → 100 → 51 play). Touching the wall away from the button does nothing (life 1, 99.28 at y160–170: no change; the saw (r 35) then killed him at 100.4) |
| R | **button 4 jumps walls** | appears on the **left** wall, then **0.87 s later moves to the right** wall at the same height (2/2: 108.57 → 109.44; 120.06 → 120.93) | instant | life 2 went to the left wall where it had been (110.97) and fell out of the bottom (111.61) |
| R | **door replaces the saw** | button 4 touched on the right wall (121.40) | the saw retracts into the pole and the door appears on it at once (121.3–121.6) | door x272–287 y219–251 (play 617–663 × 626–720), on the pole at the bottom |
| R | door | Nib falls slowly onto it, entered ≈ 124.0 in the air | — | — |

- With S4's slow fall (54 play/s) and fast run (594 play/s) Nib zig-zags wall to wall while sinking; the saw is the
  floor. A button touched while the saw is still growing reduces its end size (life 2: max 52).
- **First impression "open room with a saw that grows and shrinks from the floor": confirmed**; the cause of the
  shrinking (wall-button sequence) and the door-on-the-pole are new.

### S5 · staircase, door on a pillar, conveyor of platforms · 19 deaths · cleared (heavy gravity)

| object | cap | play |
|---|---|---|
| walls | as S1 | |
| ceiling | y0–16 with an **opening x87–170** | opening x89–329 |
| stair blocks (16 × 16) | B1 x205–220 y168–184, B2 x238–254 y151–167, B3 x272–287 y135–150, B4 x305–321 y118–133, B5 x339–354 y101–116 | B1 426–471 × 480–529, B2 520–569 × 431–480, B3 617–663 × 386–431, B4 711–760 × 337–383, B5 809–854 × 289–334 |
| pillar A (spawn on top) | x373–405 y84–251 (spawn Nib x375–379 feet 83) | x906–1000 y240–720 (feet 237) |
| gap between the pillars | x406–422 (17 cap) | x1000–1049 (49 wide) |
| pillar B with the door on top | x423–472 y84–251; door x440–455 y67–83 | x1049–1191; door x1097–1143 y191–240 |

No floor. The stairs go **down to the left**, away from the door. Step pitch 33–34 cap across, 17 cap down; with the
heavy gravity a walk-off falls between two blocks, so every step needs a jump.

| # | trap | trigger | timing / speed | size / result |
|---|---|---|---|---|
| R | **pillar gap** (no motion) | — | — | the 49-play gap between the spawn pillar and the door pillar cannot be crossed with S5's 6-cap jump: 2 deaths (131.47, c05 19.61) |
| R | **pillar A sinks** | Nib reaches **B3 (x ≈ 280–293)**, 6/6 lives (26.19 win; c04 163.60, 172.59, 196.87, 209.93, 236.22) | down at **≈ 46 cap/s (131 play/s)**, gone in ≈ 3.3 s | the way back to the start is gone |
| R | **plate P1 out of pillar A** | **≈ 1.8 s after the sink starts** | leaves pillar A at y186 and moves **left ≈ 46 cap/s** to the left wall | 48–50 × 16 cap (play ≈ 137 × 46), top y186 (play 531). Nib drops from B3 onto it |
| R | **stairs fall** | **≈ 4.5–4.7 s after the sink starts** (≈ 1.1 s after Nib landed on P1; 2/2 long lives) | all five blocks fall together at **≈ 45 cap/s (129 play/s)** | — |
| R | **lift E1** | same moment as the stairs fall | rises from below at x104–153 at **≈ 32 cap/s (91 play/s)** and **leaves through the ceiling opening** (≈ 38.4 s) | 50 × 16 cap. It lifts Nib off P1 (P1 continues into the left wall); a rider who stays on goes out the top (not seen: **UNKNOWN** whether that kills) |
| R | **plate P2** | enters from the right wall ≈ 3.2–3.4 s after the sink starts, crosses pillar B, out of its left side at y118 | left at ≈ 46 cap/s into the left wall (≈ 39.4) | 50 × 16. Nib jumps from E1 to P2 near the top (36.8) |
| R | **lift E2** | ≈ 10.5 s after the sink starts | rises at the same x at ≈ 29–32 cap/s and **stops at top y34** under the opening | Nib drops from P2 onto it (39.9) |
| R | **plate P3** | ≈ 16.6–17.0 s after the sink starts | out of the left wall at y52–67, right at **≈ 47 cap/s (134 play/s)** toward the door pillar | Nib steps onto it from E2 (45.5); stepping off too early falls in front of it (life 193.83) |
| R | door | jump from P3 at 50.37 (x409–417) to the door, gone ≈ 50.9 | — | — |

- Deaths (all falls out of the bottom): stairs 14 (walk-offs and short jumps, x≈288–364), pillar gap 2, P1 region
  2 (x≈250–258), top 1. The whole platform chain is a timer from the pillar sink (same offsets in both long lives).
- **First impression "a staircase of blocks to a door on a pillar": half right** — the staircase and the door
  pillar exist, but the stairs lead away from the door and the stage is solved on a conveyor of moving plates and
  lifts that starts when Nib reaches B3.

## D. Engine mapping

| mechanic | component |
|---|---|
| S1 pop-up spike strips on x lines | `hidden_spikes` (`up_time < 0`, `trigger_rect`) |
| S1 spring pad | `spring_trap` (launch ≈ 860–915 play/s) |
| S1 shelf hole (eroding 0.13 s) | `collapsing_floor` look-ahead zone, or `shifting_gap` |
| S1 door entered in the air | `ExitDoor.enter_airborne` |
| **per-stage gravity / max fall / walk speed** (S2 low gravity 400 play/s² with fall cap 150; S4 fall 54 play/s constant with run 594; S5 4 800 play/s² with cap 900, jump v0 300) | **gap 1**: `control_rule` has `jump_scale` and flight / flip modes only; library #18 Low Gravity, #19 High Gravity ⏳ "player modifier stack". Needs per-stage `gravity`, `max_fall`, `jump_velocity`, `run_speed` on the rule (global `PlayerTuning` stays untouched) |
| **S3 speed change on a floor button** (86 → 89/500 play/s) | **gap 2**: library #20 Sudden Speed Change ⏳; a `control_rule` `fire_*` speed change fired by a zone would cover it |
| floor / wall **buttons** that sink when pressed (S3, S4) | trigger = `trigger_rect` / chains (exists); the pressed visual is **gap 3** (small: a button sprite that goes down) |
| S2 rising pillars / lifts / plates, sinking, timer chain | `moving_block` (`steps` with `to`/`time`/`wait`, `fire_with` + `trigger_delay`) |
| S2 fake rising plate D | `moving_block` without collision: **gap 4** if `moving_block` cannot be non-solid (else `fake_floor` that moves) |
| S2 shrinking lift E (both ends) | library #30 Shrinking Platform ⏳: **gap 5** (`shifting_gap` re-fit technique) |
| S2 saw row dropping onto the lift | `saw_blade` (step `to`, 151 play/s) or `falling_spikes` |
| S3 rolling saws (197, 585, 300 play/s), saw resting then following | `saw_blade` steps fired by a zone + `trigger_delay`; the "drop through the hole and roll on" is two steps |
| S3 pop-up / retracting corridor spikes | `hidden_spikes` (fired / cleared by chains) |
| S4 saw growing and shrinking in steps on a counter | `saw_blade` with radius steps (regrow exists) fired by the button chain; library #29 Expanding Obstacle ⏳ |
| S4 button that moves to the other wall | `moving_block` / `hidden_platform` hop with a timer |
| S4 saw → door on the pole | `moving_exit` / `fake_exit` style door reveal fired by the last button |
| S5 sinking pillar, falling stairs, conveyor plates, lifts | `moving_block` (and `falling_block` for the stairs); timer chain from a zone |
| S5 lift leaving through the ceiling opening | `moving_block` + an open top: L13 **gap 2** (`open_top` kill line) if riding out must kill (**UNKNOWN**) |
| open bottom (S2, S4, S5) | bottom pit / `kill_y` (exists) |
| riding a moving plate with no input | existing platform carry; `air_keeps_platform_speed` = false (U2) |

## E. To check with the owner on the phone (short)

1. S3: do the floor buttons **toggle** Nib's speed or set a fixed slow / fast value? What does the gap at the right
   end of shelf 1 (by the saw-1 entry) do — shortcut down to button 3, or a trap?
2. S3: what makes the second saw drop from the left hole into corridor 3 (a timer, or Nib passing the corridor-3
   button)? (Seen once.)
3. S4: is there any jump at all (Nib was never on the ground after the spawn)? Does Nib run on with no button held?
4. S2: is plate D never solid (one fall-through seen)? Does E stop or keep rising after it shrinks away?
5. S5: are the moving plates on a timer from the pillar sink, or do they wait for Nib (landing on P1)? Does riding lift
   E1 out through the ceiling opening kill? Where does P3 end (into the door pillar)?
6. S5: the two "other" screens without TAP TO RETRY (c04 143.95, 206.64): restart button or something else?
7. All stages: is the per-stage physics fixed from the spawn (as measured) or switched by something not visible?
