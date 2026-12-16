# Batch 03 · L14 / L15 UNKNOWN triage (before the owner's phone pass)

Date 2026-12-16. Research only: no spec, engine or gameplay was changed, and no UNKNOWN is turned into official
behaviour here. Sources: `tools/levels/batch03/l014.py`, `l015.py` (decisions, map rows, header comments),
`docs/research/batch03_l14_measured.md`, `batch03_l15_measured.md` (§E and every UNKNOWN), `docs/BATCH_03.md`
(phone checks). Evidence: the owner's passive recordings `~/qaplay-runs/batch03/L13b_c01` … `c08` (L14 = c01–c05,
L15 = c05–c08), read through the existing class maps / feature files in `_analysis/l14`, `_analysis/l15` and, for
015·4, the decompressed frames of `L13b_c07` (deleted after use; the `.gz` is untouched). Scratch scripts live in
the session scratchpad only (not committed).

Units: **cap** = capture px (560 × 252, ≈ 30 fps); **play** ≈ our pt: `play_x = cap_x × 2.857 − 160`,
`play_y = cap_y × 2.857`. "rel" = seconds after the 014·5 pillar-sink onset. Times are run seconds of the named
capture (c05 = c04 + 241.368 s for the life that crosses the chunk boundary).

Classes: **A** = must check on the phone (mechanics, kill / no kill, timing, solvability, difficulty);
**B** = answered from the video now (says whether it CONFIRMS or CONTRADICTS our placeholder);
**C** = minor (look / feel, or no effect on play).

## Summary

| level | A | B (confirms) | B (contradicts) | C | total |
|---|---|---|---|---|---|
| L14 | 4 | 5 | 4 | 2 | 15 |
| L15 | 3 | 7 | 4 | 3 | 17 |

**014·5 verdict (B, CONTRADICTS our placeholder):** the reference plates and lifts run on a **pure timer** from the
pillar sink. They never wait, pause or react to Nib; nothing loops or restarts during a life. See §1.

## 1. 014·5 "Plate Conveyor": how the reference plates and lifts behave

### 1.1 Measured timeline, per life (all six lives that started the sink)

Sink onset = first frame pillar A's top leaves y 84, extrapolated at its 46 cap/s. Plate times are when a fixed
point is crossed (linear interpolation between frames, ±0.03 s):

| life (capture, onset) | what Nib did | P1 left end at x 250 | P2 first in the right wall | stairs start to fall | E1 first seen (bottom) | E1 top at y 150 | E2 first seen | E2 top at y 150 | E2 stops (top 34) | P3 out of the left wall | P3 left end at x 250 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 · c04 163.56 | walked right off B3 toward the pillar at rel ≈ 1.7, fell (death text 167.01) | 3.79 | 3.75 | (reset) | – | – | – | – | – | – | – |
| 2 · c04 172.55 | dropped onto P1 at 4.05, E1 picked him up at ≈ 7.0, jumped to P2 at 11.14, stepped off P2 at ≈ 13.4, left E2 at 19.24 holding R, ran past P3's front end, fell (193.83) | 3.80 | 3.77 | 5.07 | 5.28 | 8.07 | 11.37 | ≈ 14.4 | ≈ 18.4 | 17.19 | (reset) |
| 3 · c04 196.83 | dropped off B3 at rel ≈ 0.75 (before P1 existed), fell (199.09) | P1 at x 318 at 2.29 (on the same line) | – | – | – | – | – | – | – | – | – |
| 4 · c04 209.89 | dropped off B3 at rel ≈ 0.8, fell (212.28) | P1 at x 322 at 2.22 (on the same line) | – | – | – | – | – | – | – | – | – |
| 5 · c04 236.18 → c05 | on P1 between 3.3 and 5.4 (chunk gap), E1 at ≈ 7.0, jumped to P2 at 10.61, stepped off P2 at 12.2, left E2 at 19.70 onto P3, jumped off P3 at 24.03 into the gap before pillar B, fell (c05 20.78) | 3.75 | 3.72 | 5.25\* | 5.30 | 8.04 | 11.35 | ≈ 14.3 | ≈ 18.3 | 17.17 | 22.06 |
| 6 · c05 25.81 (**win**) | dropped onto P1 at 4.19, pinned against B1 until the stairs fell, E1 at ≈ 7.0, jumped to P2 at 10.81, stepped off P2 at 13.2, left E2 at 19.48 onto P3, left P3 at 24.59, door ≈ 24.9 (c05 50.7) | 3.79 | 3.76 | 5.10 | 5.27 | 8.07 | 11.38 | ≈ 14.4 | ≈ 18.5 | 17.18 | 22.11 |

\* stairs read from the B5 block, which Nib had just left in that life (± 0.15 s).

- P1's left end at the moment it comes out of pillar A (rel 2.22–2.39, x 314–322) lies on the same line
  x = 250 − 46.3 × (rel − 3.79) within ±1 cap in **all six lives**, including lives 1, 3 and 4 where Nib was already
  falling to his death. P2 enters at rel 3.72–3.77 in lives 1, 2, 5 and 6, whether Nib is alive or not.
- In lives 2, 5 and 6 Nib boarded each plate at a different time: P1 4.05 / 4.19, P2 take-off 10.61 / 10.81 /
  11.14, P2 step-off 12.2 / 13.2 / 13.4, P3 take-off 19.24 / 19.48 / 19.70. Every plate and lift still crosses its
  reference point at the same rel time within ±0.05 s. A plate that waited for Nib would shift by these 0.2–1.2 s.
- **No pause, no reaction:** each plate moves at a constant speed from entry to exit. P1 ≈ 46 cap/s (132 play/s),
  P2 ≈ 46.5 (133), P3 ≈ 46 (131), E1 ≈ 31 (89), E2 ≈ 30 (86). Nib standing on a plate, pinned against B1 (life 6,
  c05 30.61–31.0) or off it makes no difference.
- **Ends, no loop:** P1 and P2 go into the left wall (gone ≈ rel 8.5 / ≈ 13.6). E1 leaves through the ceiling
  opening (top 18 at rel 12.25–12.28). E2 stops at top 34 (rel ≈ 18.3–18.5) and **stays there** (still in place at
  rel 25.6 in the win). P3 passes over the door and into the right wall (x 462–489 at rel 26.6, life 5). In the
  longest life (rel 26) no second P1, P2, E1 or P3 ever appeared.
- **Chain trigger:** the sink starts while Nib is still in the air, hopping down from B4 to B3, as his body crosses
  B3's right edge: Nib x 288–296 cap (play 663–686), feet 10–20 cap above B3. This held in 6/6 lives, 0.1–0.2 s before
  he lands. Ours uses `zone_require = "grounded"` on B3 (see §4, additional finding).

**Verdict:** this is a pure timer chain started by the B3 line. It CONTRADICTS our placeholder, where P1, E1, P2 and
P3 hold at a stop until Nib stands on them. No phone test is needed for "timer or wait".

### 1.2 What the pure timer leaves for a human (reference geometry)

These windows are derived from the measured trajectories (Nib 5 cap wide, S5 fall ≈ 0.2–0.3 s per transfer). Each
is checked against what the owner actually did.

| transfer | when it is possible (rel s) | window | observed (✓ alive, ✗ died) |
|---|---|---|---|
| B3 → P1 (step off B3's left end, land on P1, top 186 cap / 531 play) | landing between P1's left end reaching Nib (3.79) and its right end passing (≈ 4.75); must be off B3 before the stairs fall (5.07) | **≈ 0.95 s (≈ 28 f)** | 3.67 ✓, 3.79 ✓; 0.75 ✗, 0.8 ✗ (too early: P1 not out yet) |
| P1 → E1 | automatic, no input. B1 (bottom 184) pins a rider at x ≈ 221 while P1 slides under, which puts him ≈ 30 cap in from P1's left end. E1 then rises under exactly that spot when P1 is level with E1's column (rel ≈ 6.9) | no input needed | ≈ 7.0 in 3/3 lives, no button held |
| E1 → P2 (walk or jump right off E1 onto P2, top 118 cap / 337 play) | E1 above P2 from 9.1; P2 under E1's right side between ≈ 10.5 and ≈ 11.6; E1 leaves the room at ≈ 12.3 | **≈ 1.0 s (≈ 30 f)** | 10.61 ✓, 10.81 ✓, 11.14 ✓ |
| P2 → E2 (step right off P2 over the lift column, x 104–153 cap) | E2 is in the room from 11.35. P2 reaches the left wall at ≈ 12.7 and is gone by ≈ 13.6 (a passive rider is scraped off at x 70–90, left of E2, and falls) | **≈ 2 s (≈ 60 f)** | 12.2 ✓, 13.2 ✓, 13.4 ✓ |
| E2 → P3 (walk off E2's right edge, drop 18 cap onto P3, top 52 cap / 149 play) | P3's left end must be ≤ the landing x ≈ 160 and ≥ ≈ 116: landing 19.2–20.1 | **≈ 0.9 s (≈ 27 f)** if Nib stops once on P3 | 19.48 ✓, 19.70 ✓; 19.24 ✗ (kept R held and ran off P3's front end) |
| P3 → door (leave P3 over pillar B's top x 423–472, door x 440–455) | ≈ 1 s while P3 carries Nib over pillar B (before P3 reaches the right wall at ≈ rel 26) | **≈ 1 s** | 24.59 ✓ (door); 24.03 ✗ (fell into the 17 cap gap before pillar B) |

The tightest reference window is ≈ 0.9 s (27 f). Our "all-timer draft left a 1 f window" came from **our** layout:
P1 at top 624 under the stairs, boarded by riding B3 down after the stairs fall. It does not come from the reference
timer.

### 1.3 What the phone still has to settle on 014·5 (A items, see §5)

Riding E1 out through the ceiling opening (kill or not); what happens to a Nib who misses P3 (does P3 or anything
come again, or is he stuck on E2); optionally, a rider who stays on P3 into the right wall.

## 2. L14 table

| id | stage | question | our placeholder | class | evidence / reason | phone action (A) |
|---|---|---|---|---|---|---|
| L14-1 | 014·2 | Is plate D ever solid? | `solid = false` | **B · CONFIRMS** | Only life 6 reached D. Nib came down onto D's top (c02 90.54–91.04, D top 184 → 168 rising under him) and went through it at constant fall speed, out of the bottom (death 91.40). No other life touched D (scan of all S2 frames). One sample, but unambiguous. | – |
| L14-2 | 014·2 | What does plate E do at its end (stop or keep rising)? | rises to y 264, shrink from y 304, gone 0.84 s after the shrink starts | **B · CONTRADICTS (minor)** | 2/2 lives (c02 119.79–120.62, 167.17–168.05): E **never stops while visible**. It rises at ≈ 30 cap/s (86 play/s) all through the shrink. The shrink starts at top ≈ 102–104 cap (play ≈ 291–297) and E is gone at top ≈ 76 cap (**play ≈ 217**) after ≈ 0.85 s. Ours stops at 264, ≈ 47 pt lower than where the reference E vanishes. That gives a slightly worse last jump to the door ledge. | – |
| L14-3 | 014·3 | Do the floor buttons toggle the walk speed or set it? | set (89 / 500 / 91) | **B · CONFIRMS** | Walking back over a pressed button never changed the speed. Button 2 crossed leftward at fast speed 5 times (c03 167.34, 187.88, 231.99; c04 13.90, 36.29): −172…−175 cap/s before and after. Button 1 crossed leftward while slow 3 times (c02 204.44, 212.40; c03 110.52): −31 / −32 before and after. A toggle would have flipped each time. | – |
| L14-4 | 014·3 | What is the gap at the right end of shelf 1 for (shortcut or trap)? | kept as terrain; reaching it means passing saw 1 | **C** | Unreachable in the reference. From button 1 (x ≈ 270, slowed to 31 cap/s) it is ≈ 200 cap, about 6.5 s. Saw 1 (Ø 26 cap, faster than Nib) comes from the right wall 0.4 s after the button and cannot be jumped (jump rise 18–19 cap). From corridor 2 a jump reaches only y 101, under the 17 cap shelf. No effect on play. | – |
| L14-5 | 014·3 | What drops saw 2 from the left hole into corridor 3? | 2.2 s after the corridor-3 button | **A** | Seen once (win: saw at the hole c04 37.46, corridor-3 button 39.19–39.36, drop 42.27, i.e. 4.8 s after arrival, 2.97 s after the button). In the 4 lives where saw 2 killed Nib at the hole, the retry screen froze the room ≤ 1.3 s after the arrival. | P1 below |
| L14-6 | 014·4 | Is there a jump at all? | P-S2 jump from the spawn block | **A** | Jump was pressed only in the air (no effect) and against the walls (no wall jump: c04 94.57–94.73, 99.28–99.34). It was never pressed on the spawn block: every life started with L or R at once (91.92, 101.92, 113.41). | P2 below |
| L14-7 | 014·4 | Does Nib run on with no button (auto-run)? | no auto-run (P-S2 stop 0.09 s) | **B · CONFIRMS** (no auto-run) | c04 92.19–92.42, no button: Nib's per-frame dx 6, 6, 6, 5, 3, 4, 2, 3 cap, slowing down from the 7 cap/frame walk. That is a glide, not an auto-run. Releases in S1 and S2 show the same kind of ≈ 0.2–0.3 s glide, so it is the reference's general air inertia, not an S4 rule (note only; not an L14 item). | – |
| L14-8 | 014·5 | Are the plates and lifts timed, or do they wait for Nib? | each moves on time to a stop and **waits** until Nib stands on it | **B · CONTRADICTS** | §1. Pure timer from the sink, identical in all six lives (±0.05 s) whatever Nib does, including lives where he was dead. | – |
| L14-9 | 014·5 | Does riding lift E1 out through the ceiling opening kill? | kills (`kill_top_y`) | **A** | Never seen: in 3/3 long lives Nib left E1 before it reached the top. | P3 below |
| L14-10 | 014·5 | Where does P3 end? | in the right wall | **B · CONFIRMS** | c05 20.04–21.45 (life 5): P3 passes over the door (merges with the door / pillar-B top at x 404–483) and goes on into the right wall (x 462–489, still moving). Same in the win after the door (c05 51.41). | – |
| L14-11 | 014·5 | Our layout: P1 path / E1 stop at top 624 (ref P1 531); Nib boards P1 by riding B3 down after the stairs fall | ours | **B · CONTRADICTS** | Reference P1 runs at top 186 cap (play 531). Nib boards from B3 **before** the stairs fall (rel 4.05 / 4.19). B1 then pins him on the sliding P1 until the stairs fall at 5.07–5.10, and E1 lifts him off P1 with no input at ≈ 7.0 (3/3). | – |
| L14-12 | 014·5 | Our layout: P2 / P3 hold zones start 36 pt in from the plates' left ends | ours | **B · CONTRADICTS** (moot) | The reference has no hold zones (L14-8). The E1 → P2 and E2 → P3 transfers are timed walk-offs (§1.2). | – |
| L14-13 | 014·5 | What were the two restarts with no death screen (c04 143.95, 206.64)? | no design effect | **C** | Both are falls out of the bottom (Nib last seen x 345–351 y 205–209 at 143.55; x 283 y 209 at 206.34). The spawn re-assembly follows ≈ 0.4 s later with no "TAP TO RETRY" frame. What skipped the screen (HUD restart, quick tap) is invisible. They are deaths, so S5 cost 21 deaths, not 19. | – |
| L14-14 | all | Is each stage's physics fixed from the spawn? | fixed per stage (ControlRule) | **B · CONFIRMS** | S2's low-gravity fit agrees in life 1 (c02 46.09–47.75) and life 10 (151.62–152.65). S5's heavy fall is the same in the first (c04 131.2) and last life (c05 23.69). S4's constant fall holds from the first frame off the block in 3/3 lives. Nothing switches mid-stage except the S3 buttons. | – |
| L14-15 | 014·5 (new, from §1) | If Nib misses P3, does it (or anything) come again, or is Nib stuck on E2? | n/a (ours waits) | **A** | Nothing reappeared up to rel 26 s. E2 stays at the top, so a Nib who lets P3 pass appears to be stuck with no death. Matters for a pure-timer build (softlock vs second chance). | P4 below |

## 3. L15 table

| id | stage | question | our placeholder | class | evidence / reason | phone action (A) |
|---|---|---|---|---|---|---|
| L15-1 | all | Does leaving through the top wrap to the bottom? | yes (engine), never needed | **C** | Unreachable in every L15 stage: jump ≈ 63 play. In S5, C0 is 140 play tall under the top edge. | – |
| L15-2 | 015·1 | What moves the door: an x line or distance to the door? | x line at play 432, any height | **B · CONFIRMS** | Distance is ruled out. At c05 166.71 Nib was at door height (y 100–110, right edge 189–195), centre distance to the door ≈ 78 cap, and nothing fired. It fired at 167.48 with Nib at the top edge (x 214–222, y 17–26), centre distance ≈ 83 cap, i.e. farther away. Earlier passes reached right edge ≤ 200 cap (play 411) without firing; the fire came by right edge ≈ 222 (play 474). Our 432 lies between. | – |
| L15-3 | 015·2 | Does the saw row shift a second time? | once | **B · CONFIRMS** | Win life: the row shifted after the first pass (c06 54.16). Nib then left the bottom three more times (≈ 55.3, 56.5, 57.7) and the row stayed put (second saw's edge 86 / 87 cap steady to 59.4). | – |
| L15-4 | 015·2 | Do the roof teeth kill? | kill | **A** | Never touched (10/10 lives raised them; none landed on them). | P5 below |
| L15-5 | 015·3 | Does the spike bar rise under gaps 2–4 too? | gap 1 only | **B · CONFIRMS** | Win life: Nib fell below the floor line and out of the bottom in gap 2 (c07 29.1, 30.8, 32.0, 33.2, 36.6), gap 3 (37.8) and gap 4 (39.0), wrapping each time. No bar rose and he did not die (bar column empty throughout). | – |
| L15-6 | 015·3 | What fires the plug: an x line or a zone over block 1? | 24 pt line x 504–528, moving left, **y 48–480 (above the blocks)** | **B · CONTRADICTS (height)** | An x line at any height: 8/8 fires came 0.03–0.1 s after Nib, moving left, crossed x ≈ 234–236 cap (play ≈ 510–515). In 7/8 he was **at the bottom edge**, falling out of gap 2 (y 233–251 cap, play 666–717): c06 210.93, 227.63, 234.19; c07 0.33, 9.69, 22.15, 29.25. Once he was high in the air (c06 220.88, y 79–89). Ours stops at y 480, so it would miss the fires at the bottom edge. | – |
| L15-7 | 015·4 | What starts the saw belt? | Nib leaving the bottom in column 3; the belt rises everywhere in 0.3 s | **B · CONTRADICTS** | **Bump B.** 3/3 lives: the belt's first saw appears at the **left edge** (from behind the left wall) 0.22–0.24 s after B opens T2 (c07 76.75 → 76.99; 127.50 → 127.73; 145.42 → 145.64). That is before any bottom exit after B. The train then **rolls in from the left** at ≈ 42.7 cap/s (≈ 122 play/s): front x 70 → ≈ 454 in ≈ 9 s. Behind the front the bottom is closed; ahead of it the bottom is open. The note's "rise at the T2–T3 exit" was the front passing the sampled columns. | – |
| L15-8 | 015·4 | How did the owner reach C after the belt closed the bottom? | C's branch one jump up from the T3 stub | **B · CONTRADICTS** | It was not closed there yet. After D (c07 150.0–150.3) Nib walked off T2's y 84 branch, fell through the T3 opening into column 4 and out of the bottom at x 397–406 (151.74). At that moment the belt front was at x ≈ 334, so the bottom under column 4 was still open. He wrapped to the top (152.41, x 448–456), landed on T4's y 50 branch, walked left onto C (152.9) and won by racing the belt front. | – |
| L15-9 | 015·4 | Do the belt saws wrap? | a conveyor (`wrap_x` 48 → 1200, under the walls) | **B · CONFIRMS** (as seen) | Saws keep coming out from behind the left wall for the rest of the life. The left part stays filled (c07 149.0, 151.7, 155.3: full x 56–485 at the end). Whether they are the same saws wrapping or new ones is invisible, and makes no visible difference. The roll-in start is covered by L15-7. | – |
| L15-10 | 015·4 | Do the bumps kill? | plain switches, never kill | **B · CONFIRMS** | Nib stood on each bump to press it (A 72.85 / 124.32 / 142.5, B, D, C 135.15 / 152.9) with no death. All 3 deaths are the belt. | – |
| L15-11 | 015·4 | What was the life reset at c07 121.58 with no death burst? | not counted as a death | **C** | Falling at x 135–143, Nib was put back on the spawn with no burst and no retry text. The cause (HUD restart) is invisible. No design effect. | – |
| L15-12 | 015·5 | Do the half saw and the balls wrap at the sides? | no (they leave the room) | **B · CONFIRMS** | The C3 half saw left through the right edge and never came back while Nib lived: 2.9 s (c08 18.65 → death), 18 s (36.59 → 54.9), 16 s (68.8 → door 84.9). The C2 ball left the right edge at c08 74.25 and did not re-enter for ≥ 5.8 s. C1 ball A left at ≈ 78.9, ball B at ≈ 79.9, with nothing back by 80.1. The giant saw left at 84.5. | – |
| L15-13 | 015·5 | Is the C2 left-edge ball the popped one? | one ball: pops, then re-enters at the left edge **0.6 s** after the pop | **B · CONTRADICTS (timing)** | Seen 3 times. The pop is a short peek in place: it rises at x 239–252 and sinks back, gone ≈ 0.3 s after appearing. A ball then rolls in from the left edge **0.64 s** (c08 19.58 → 20.215), **≈ 0.94 s** (c07 239.64 → ≈ 240.58, extrapolated over the chunk gap) and **2.07 s** (c08 68.94 → 71.0) after the pop. Whether it is "the same ball" cannot be seen and does not matter. The delay is not fixed, so what sends it is open (L15-16). | – |
| L15-14 | 015·5 | Can Nib drop down through a dashed line? | no (one-way up) | **B · CONFIRMS** | The lines are solid from above: Nib stood on H2's bottom line (feet 100, c08 71.0–73.2), H2's top line (74.4) and H1's bottom line (79.1). The controls have no down input, so there is no way to request a drop. | – |
| L15-15 | 015·5 | Do the C4 teeth fire when Nib comes from the right? | fire only walking right (`zone_dir +1`) | **A** | Never tested. Both arrivals from the right (c07 199.9–201.1, c08 60.35–61.6) jumped up into H4 with Nib's left edge ≥ 382 cap. The teeth sit at x 340–354; the walking-right trigger is 6 cap before them. | P7 below |
| L15-16 | 015·5 (new, from L15-13) | What sends the C2 left-edge ball (timer after the pop, or Nib's position)? | 0.6 s after the pop | **A** | 3 different delays (0.64 / 0.94 / 2.07 s), with Nib walking left, right, or jumping into H2. | P6 below |
| L15-17 | 015·5 | What does C0's top edge do? | not modelled (giant saw centre above the room) | **C** | Unreachable (see L15-1). | – |

## 4. Additional finding (not listed as UNKNOWN)

- **014·5 sink trigger height:** the reference starts the sink while Nib is still in the air, crossing B3's right
  edge (x 288–296 cap), 0.1–0.2 s before he lands (6/6 lives: c04 163.56, 172.55, 196.83, 209.89, 236.18;
  c05 25.81). Ours requires `grounded` on B3. This is a small CONTRADICTION (≈ 0.1–0.2 s later in ours); no phone
  check is needed.

## 5. L14–L15 phone pass (one pass, in play order; the owner plays, Claude records passively, landscape)

Only the A items. Every other open question above is already answered. Expect a few extra deaths; each test is one
life unless noted.

**L14**
- S1, S2: nothing to test. Clear them normally.
- **P1 · 014·3 saw-2 drop (L14-5).** Play the normal route to button 3, then drop through the left hole into
  corridor 3 ahead of saw 2. Then **stop left of the corridor-3 button and do not press it**; wait ≈ 8 s. Watch: does
  saw 2 drop out of the hole anyway (a timer, ≈ 4.8 s after it reached the hole), or only after you press the
  button (≈ 3 s after the button)? If it never drops, press the button and note the delay. Then clear the stage.
- **P2 · 014·4 jump (L14-6).** At the start of a life, on the spawn block, **press Jump once before moving**. Watch:
  does Nib leave the block upward (a jump exists), or nothing happens? Then clear the stage.
- **P3 · 014·5 riding E1 out (L14-9).** Normal route to E1 (step off B3 onto P1 when its left end is under you, stand
  still and E1 lifts you). Then **stay on E1** and do not jump to P2. Watch at the ceiling opening: does Nib die,
  or ride out and come back / respawn?
- **P4 · 014·5 missing P3 (L14-15).** Normal route up to E2 at the top. **Let P3 pass under E2 without stepping on**
  and wait ≈ 15 s on E2. Watch: does P3 (or any plate) come again? Does anything kill or reset Nib? If nothing
  happens, restart. *(Optional, same stage: on a later life ride P3 without jumping off and watch what happens to a
  rider when P3 reaches the right wall.)* Then clear the stage.

**L15**
- S1: nothing to test. Clear it.
- **P5 · 015·2 roof teeth (L15-4).** From the spawn shelf, walk left off the shelf and then **press nothing**: Nib
  falls below the shelter (the roof teeth come up), out of the bottom, back in at the top in the same column, and
  lands on the shelter roof. Watch: does the landing on the teeth kill? Then clear the stage.
- S3, S4: nothing to test. Clear them.
- **P6 · 015·5 C2 left ball (L15-16).** On reaching C2 through H3, **stand still at the landing spot** (≈ 5 s). Watch:
  how long after the pop does the ball come in from the left edge (≈ 0.6 s every time, a timer, or only when Nib
  moves)? A death here is fine.
- **P7 · 015·5 C4 teeth from the right (L15-15).** In C4, arrive from the right (go out through the left side edge
  from the spawn area, as in the win). **Walk left under H4 and keep going left past the teeth's spot** (just left
  of H4, play x ≈ 811–851) instead of jumping into H4. Watch: do the teeth pop (kill) or stay down? Then clear the
  stage.
