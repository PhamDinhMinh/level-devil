# L15 (Wrap Room) — phone check measured from `B03Q_c07` … `B03Q_c09`

Written 2026-12-17 from a passive landscape recording of the owner playing reference Level 15 on the phone (no
input injected; no adb or Godot used during the analysis). It answers the L15 items of
[batch03_phone_checklist.md](batch03_phone_checklist.md) steps 23–25 and N4 (L15-4, L15-13, L15-15, L15-16) and
checks them against the draft `tools/levels/batch03/l015.py` (read only; nothing in the spec was changed).
Background: [batch03_l15_measured.md](batch03_l15_measured.md),
[batch03_unknowns_l14_l15.md](batch03_unknowns_l14_l15.md) (P5–P7),
[batch03_contradictions_review.md](batch03_contradictions_review.md). Anything the video does not show is
**UNKNOWN**.

| run | content (seconds of the run) |
|---|---|
| `B03Q_c07` | map 0–33; **S1** 34.2–94.5 (5 lives, **cleared by play** 94.45: falls into the moved door in the air); ad 97–164; **S2** from 167.8 (lives 1–2 die on the roof teeth; life 3 respawns 180.8 and stands idle on the spawn shelf to the chunk end) |
| `B03Q_c08` | S2 0–17.6 (life 3 dies on the saw row 6.99; life 4 **cleared by play** 17.61, falls into the door in the air); ad 20–47; **S3** 49.6–90.9 (3 lives, **cleared by play** 90.94, walks into the door); **S4** 93.0–111.8 (1 life, **cleared by play** 111.76); ad 113–167; **S5** from 181.6 |
| `B03Q_c09` | S5 0–29.6 (lives 5–6); "TAP TO RETRY" on screen from 29.65 to the end of the recording (240.0). **S5 not cleared in this capture** ("Skip >>" shown, not used) |

Chunk gap ≈ 1.2 s (c07 → c08, c08 → c09). Deaths: S1 4 (c07 60.08, 67.33, 74.45, 80.87, all on the left ledge
x 249–270 where the spikes replace the door), S2 3 (c07 175.10 and 179.25 roof teeth; c08 6.99 saw row), S3 2
(c08 65.07, 77.6), S4 0, S5 6 (c08 193.2 C4 teeth, 209.7 C3, 212.9 C4 teeth, 221.4 C3; c09 23.4 giant saw,
27.68 C4 teeth).

## 0. Method and units

- Units as in the measured notes: cap px (560 × 252); **play** `x = cap_x × 2.857 − 160`, `y = cap_y × 2.857`
  (± 3 px). In 015·5 our pt ≈ play px (H3 ours 288–432, reference play 280–420). Times are `c07@s` etc.
  (≈ 30 fps, ± 0.033 s). Death time = first frame of the burst (Nib bbox ≥ 20 cap wide).
- Per-frame Nib box (R, G, B < 25), held L / R / J (button fill), retry text, HUD squares; brown runs
  (61, 30, 15 ± 22) on fixed rows: C2 y 103 / 108 / 112 / 116 / 117, C4 teeth y 181 / 183, C0 y 20–47; zoomed
  contact sheets.
- Scratch tools (not committed): session scratchpad `l15q/` (`trk.c`, `rows.c`, `ev.py`, `deaths.py`). Tracks
  and sheets: `~/qaplay-runs/batch03/_analysis/B03Q/l15/` (`c07.trk`, `c08.trk`, `c09.trk`, `L13b_c08.trk`,
  `s5_c0*_ev.txt`, `L13b_c08_c2*.txt`, `s_B03Q_*.png`). The three `B03Q_c07–c09` `frames.bin` were decompressed
  one at a time and deleted; the `.gz` were not touched. To place the earlier C2 samples, the already
  decompressed `L13b_c07` / `L13b_c08` `frames.bin` left by an earlier session were read (not created or deleted
  here).

## 1. Answers to the phone-check items

| id | performed? | answer | evidence | effect on l015.py |
|---|---|---|---|---|
| **L15-4** (015·2, P5: walk left off the spawn shelf, press nothing, wrap onto the roof) | **Yes** (life 2), plus once by accident (life 1) | **The roof teeth kill.** 2/2 landings on the teeth died at once | Life 2: L held c07 177.81–178.34 only (Nib leaves the shelf, x 439–448), then **no button**: falls straight through the slot at x 437–445, out of the bottom 178.98, in at the top 179.01, teeth already up on the roof, death burst 179.25 on the roof (y 35–51) (sheet `s_B03Q_c07_178900_179600.png`). Life 1: left off the shelf, fell left of the shelter, wrapped twice, drifted right (R) onto the roof at x 475–488, death 175.10 | Confirms `RoofTeeth` (kill). Remove the decision line "UNKNOWN … do the roof teeth kill (never touched); ours kill" |
| **L15-16** (015·5, P6: on reaching C2 through H3 stand still ≈ 5 s) | **No** as asked. The owner stood still **12.4 s on H3's bottom line** (inside B3, feet 133 cap), then jumped up into C2 and stood there only 0.22 s | Standing in the hole fires **nothing**: no pop, no ball in 12.4 s. The pop comes in the frame Nib's feet pass B3's top (enters C2). What sends the left-edge ball while Nib stands still in C2: **UNKNOWN** | Stand on H3 bottom line c08 234.27 → c09 6.71 (x 196–200, no input); C2 rows empty all that time. J c09 6.710; Nib feet 121 (6.775) → 115 (6.809); **pop first visible 6.809** at x 241–253, gone ≈ 7.13. Lands 6.907, stands to 7.126, then walks right | Confirms the draft's entry zone "inside the corridor, above the hole's top line" (`C2Ball` `trigger_rect r(288, 288, 144, 32)`): a stop on a bottom line does not fire the next corridor |
| **N4 / L15-13** (two more lives through H3: one walks right at once, one jumps straight up into H2) | **Partly**: one life walked right after 0.22 s (c09); the "jump straight up into H2" life was not played | **Not a fixed timer.** New delay pop → left-edge ball **1.12 s** (c09 6.809 → 7.927). With the earlier samples re-measured: **0.63 / ≈ 1.0 / 1.12 / 2.07 s** | see §2 | Draft's 0.6 s stays at or below every sample (hardest bound). See §2 for the trigger |
| **L15-15** (015·5, P7: arrive in C4 from the right, walk left under H4 past the teeth spot) | **No** | UNKNOWN. All 3 arrivals from the right jumped up into H4 with Nib's left edge ≥ 385 cap; nobody walked left past x 356 (the teeth sit at 340–354) | c08 198.71 (Nib 385–393), 218.03 (394–402), 227.35 (391–399): J into H4 each time. Walking right from the spawn: teeth again (4th sample): first teeth pixels c09 27.542 with Nib's right edge at 331 cap (play ≈ 786), death 27.68 | none (`C4Teeth` `zone_dir 1` stays an assumption) |

## 2. C2 left-edge ball: all four samples (L15-13 / L15-16)

Pop = first frame of the half ball at x 239–253 (it sinks back ≈ 0.3–0.37 s later in every sample). Ball = first
frame with brown at the left edge (x 56) on the C2 rows; it then rolls right at ≈ 130–135 cap/s.

| sample | pop | ball at the left edge | delay | Nib between pop and ball | Nib at the ball's first frame |
|---|---|---|---|---|---|
| A `L13b_c08` | 19.547 | 20.180 | **0.63 s** | entered jumping **left**, walked left to x 125–129, **stood still** from 19.91 | standing at x 125–129 (play ≈ 197–209) |
| D `L13b_c07/c08` | c07 239.609 | in the chunk gap (gap measured 1.61 s); c08 0.075 the ball is already at x 187–195 | **≈ 1.0 s** (back-extrapolated at 135 cap/s; the speed over the next 0.22 s reads ≈ 190 cap/s, so ± 0.3 s) | walking right (x 196 → 232 by c07 239.98) | UNKNOWN (gap; at c08 0.075 Nib is at x 221–229, so he turned back inside the gap) |
| C `B03Q_c09` | 6.809 | 7.927 | **1.12 s** | landed x 196–200, stood 0.22 s, walked **right** | walking right, x 262–270, **right edge 270** (play ≈ 611) |
| B `L13b_c08` | 68.871 | 70.942 | **2.07 s** | walked right to 219–223, stood 0.27 s, walked left to 188–192, stood, walked right from 70.0 | jumping into H2 (J 70.81), x 268–276, **right edge 276** (play ≈ 629) |

- A fixed timer is ruled out: in B Nib stayed in x 188–223 cap (play ≈ 377–477, over and just right of H3) for
  ≈ 1.9 s with no ball.
- In both lives where Nib walked right far enough (B, C) the ball's first frame came as his right edge reached
  **≈ 270–276 cap (play ≈ 611–629)**: a position line on the right fits 2/2.
- Sample A does not fit that line: Nib never went right of x 165 and the ball came 0.63 s after the pop, 0.33 s
  after he had stopped at x 125–133. A second line on the left (play ≈ 220) would need a 0.3 s lag that B and C
  do not show. **The rule is still UNKNOWN**; the evidence leans to position (Nib's x), not a timer.
- Effect on `l015.py`: none required. Ours (`C2Ball`: pop, `wait 0.5`, left edge at 0.6 s regardless of Nib) is
  never later than any sample, so it is the hardest bound, as the contradictions review decided. Note: the wrong
  route "wait on H3 in C2" dies at 0.6 s in ours; in the reference a Nib staying around H3 had no ball for ≥ 1.9 s
  (B), so ours is harder there.

## 3. Other contradictions with the draft

| id | stage | finding | evidence | effect on l015.py |
|---|---|---|---|---|
| L15-18 (new) | 015·5 | **The giant saw also comes when Nib walks right toward the right edge** of B1, without ever crossing the R6 line. No teeth at the edge were seen | c09: Nib in C0 via H1 (J 19.556, on B1 at 19.99), walked left only to x 377–381 (play ≈ 917–929; the measured R6 line is 297–315 cap / play 690–740; ours `trigger_rect` 696–744), stood there 20.83–21.93 (no saw), walked right; **saw's first pixels at the left edge c09 23.165** with Nib's right edge at 490 cap (play ≈ 1240); Nib wrapped out of the right edge 23.40 and came in at the left into the saw; retry 25.10 (sheet `s_B03Q_c09_20500_24300.png`) | The draft's A1 "walking right to the right edge … also sends the giant saw" matches the reference for the saw (the edge teeth stay ADDED). The `why` text "the right-hand way to the door, untouched in the reference" is contradicted: the reference already punishes it with the saw. The trigger (a line near the right edge, or a time after reaching C0: 3.6 s here) is **UNKNOWN**; the 1.1 s stand at play ≈ 920 did not fire it |
| — | 015·5 C4 | 4th sample of the walking-right teeth: first pixels with Nib's right edge 331 cap (play ≈ 786) | c09 27.542 | none (matches the measured 331–335) |
| — | 015·2 | The roof teeth were already up when Nib came in at the top (they rose while he fell below the shelter) | c07 178.4–179.0 sheets | matches `RoofTeeth` trigger (airborne below the shelter) |

## 4. Still UNKNOWN

- **L15-15**: do the C4 teeth fire when Nib walks left under H4 past x 340–354 (coming from the right)? Not
  performed (3/3 arrivals from the right jumped into H4).
- **L15-16 / L15-13**: what sends the C2 left-edge ball. Not a timer; 2/2 walking-right lives fit a line at play
  ≈ 611–629, the standing-left life (0.63 s) does not. Still to see: Nib standing still in C2 right after the pop
  (≥ 5 s), and the jump straight up from the H3 landing toward H2 (N4 second life).
- **L15-18** (new): what sends the giant saw on the right-hand way (an x line near the right edge vs a time
  after reaching C0).
- S5 was not cleared in this capture (cleared earlier in `L13b_c08`).
