# L13 (gravity flip): triage of every UNKNOWN before the phone pass

Written 2026-12-16 from the existing recordings only (`L13_c01`, `L13_c02`, `L13b_c01` in `~/qaplay-runs/batch03`).
Nothing was sent to the phone. No spec, engine or gameplay was changed. This report does not make any UNKNOWN
official: the B items below are what the video shows, for the owner to decide on.

Sources: `tools/levels/batch03/l013.py` (decisions, map rows, header comments),
[batch03_l13_measured.md](batch03_l13_measured.md) (§C UNKNOWNs and §E), [batch03_captures.md](batch03_captures.md),
[../BATCH_03.md](../BATCH_03.md) (owner checklist).

Classes: **A** = must be checked on the phone (mechanics, kill / no kill, timing, solvability, difficulty).
**B** = answered from the video now (CONFIRMS or CONTRADICTS our placeholder). **C** = minor (look and feel only),
can stay as it is.

Units: cap px = capture pixel; play pt = `cap_x × 2.857 − 160`, `cap_y × 2.857` (≈ our pt). Times are seconds of the
named run. The portrait runs (`L13_c01`, `L13_c02`) only show cap x ≤ 251 (play x ≤ 557) and do not show the Jump
button. Method: frames were read from the `.gz` files (streamed, only the needed frames kept in the session
scratchpad, which was deleted afterwards); the per-frame Nib boxes are from `_analysis/l13/*.csv`; the flip block was
tracked in its lane column (cap x 163); the buttons were read from their filled (yellow) state.

## 1. Table

| id | stage | question | our placeholder | class | evidence or reason | phone action (A) |
|---|---|---|---|---|---|---|
| U1 | 013·1 | Right half of S1: layout, traps, door (§E1) | our own continuation: ceiling end C2End retracts, door ledge 912–1200 with LandTeeth | **A** | Not captured (portrait, cap x ≤ 251). Nib walks off the frame on the ceiling at c01 31.2 s, and the clear comes at ≈ 39.6 s: the right half takes ≈ 8.4 s of play, so it is probably not just a walk to a door. 0 deaths in S1, so no death position helps | P1: play S1 to the door in landscape. Watch: what is under / over the second ceiling, where the door is, anything that moves |
| U2 | 013·1 | Top-left ceiling under the HUD (§C S1) | wall + ceiling as drawn | **C** | Covered by the pause / restart buttons in every frame; the spawn and the route never use it | – |
| U3 | all | Can Nib flip again in the air (two presses before landing)? (§E2) | `flip_in_air` true, unlimited | **A** | Not observed. The 25 Jump presses of S5 (L13b 78.09–102.50 s, Jump visible) were all made standing on a floor or ceiling. Every mid-air reversal in the c01 / c02 Nib traces (c01 26.81, 46.19, 164.15, 181.71, 213.09; c02 3.70, 7.55, 49.30, 53.24) is one flip after walking off an edge; no up → down → up sequence exists. Affects difficulty (hovering, recovery from a miss) | P1: at the start of S1, walk off the ledge and press Jump twice quickly while falling (2nd press before Nib reaches the ceiling). Watch: does Nib turn back a second time? |
| U4 | all | Is there a normal jump anywhere? (§E2) | no jump (every press flips) | **B, CONFIRMS** | S5: 25 / 25 presses flip (L13b 78.09–102.50). c01 / c02 (Jump off frame): no trajectory rises from a floor and comes back down to it; every vertical move ends on the opposite surface or out of the room | – |
| U5 | 013·2 | S2 door (§E1) | static door on the floor between P4 and P5 (x 1056) | **A** | Skipped by the owner. New: the full-room frames (c01 125.15 and 126.09 s, rotated while the ad loaded) show **no door anywhere**; the only hidden areas are the Skip button (cap x 430–495 y 8–28, play ≈ 1069–1254 × 23–80) and the HUD buttons. So the door is either behind the Skip button (top right, no ceiling there) or appears / arrives during play | P2: clear S2 by play to the door (no Skip). Watch: where the door is, and whether it is there from the start or appears |
| U6 | 013·2 | S2 right-half traps (3 deaths off frame, lives 1, 2, 5) | I3 shrink (A1), I4 teeth (A2), P5 plain pillar | **A** | Off frame (the right half = cap x > 251). Deaths 53.7, 66.9, 92.5 s happen there | P2: same pass; note every death place in the right half |
| U7 | 013·2 | Do I3 / I4 shrink too? (§E5) | I3 shrinks like I2 (ADDED A1), I4 drops teeth (ADDED A2) | **A** | I3 / I4 are at play 569–949 = off frame in every normal frame. Hint only: at 125.15 s (life 9, sky gone, I2 shrunk) I3 and I4 are full width (49 cap = 140 pt); Nib went right at 116.3 s with R taps until 123.2 s and did not die, but he is not visible in the frame, so it is not known whether he rose under I3 | P2: on the way, rise under the left part of I3 and of I4 (as at I2). Watch: does each shrink or move |
| U8 | 013·2 | How far does the sky ceiling slide? (§E5) | slides right at 171 pt/s until it leaves the room | **B, CONFIRMS** | c01 125.15 s, full room, 13.4 s after the slide started (111.73 s): no part of the sliding ceiling is left anywhere at the top (the only top pieces are the four islands); at 171 pt/s it needs ≈ 6.5 s to cross the room | – |
| U9 | 013·3 | Right half of S3: layout, traps, door (§E1) | our own: P2 falls 0.35 s after landing (A1), I3 slides 96 pt (A2), door on the right platform | **A** | Not captured. Death 1 (≈ 178 s) is off frame after Nib left at 170.0 s; on the clear Nib leaves at 186.5 s and the stage ends ≈ 193.8 s (≈ 7 s in the right half) | P3: play S3 to the door in landscape. Watch: the pieces right of platform 2, what killed at ≈ 178 s, the door |
| U10 | 013·4 | S4 door and right half (§E1) | static door on the lower right bar (x 1176, y 672) | **A** | Skipped by the owner. New: the S4 skip screen (L13b 39.88 s) shows the **whole room with no Skip button** (only the progress squares at the top centre): **no door anywhere** (no door-grey pixels in the frame) and no trap pieces in the right half. The door must appear or arrive during play | P4: clear S4 by play to the door (no Skip). Watch: when and where the door appears, what is on the right ledge (play 1049–1280 × 529) |
| U11 | 013·4 | Does the flip block kill on its sides? (§E4, death c02 46.1) | solid sides, teeth top and bottom only (`spiked`) | **B, CONTRADICTS** | c02 45.36–45.93: Nib stands upside down under ceiling block 2, left of the docked block. 46.03: he flips down; the block starts falling with him. 46.13: Nib's right edge (cap x 154) touches the block's **left side** at mid-height (block x 154–171, y 17–30 + teeth; Nib y 28–39), no teeth there. 46.16: Nib bursts. One clear example; the side killed | (optional confirmation in P4, not needed) |
| U12 | 013·4 | Where is the flip block at a life start? (§E4) | reset puts it at `rest_bottom` (below the room) | **B, CONFIRMS** | 11 / 11 life starts (c01 201.8, 207.0, 215.9, 226.2, 235.7; c02 2.0, 6.0, 13.8, 33.7, 47.7, 51.7): the block is not in view when the HUD comes back, even in the 7 cases where it was docked at the top during the TAP TO RETRY screen; it first enters from the bottom after Nib's first flip up | – |
| U13 | 013·4 | Rest depth below the room (header: "depth UNKNOWN") / how the block moves | linear 900 pt/s; rest 0.5 s × 900 below the room, so it enters 0.5 s after a flip up | **B, CONTRADICTS (in part)** | Re-measured at 33 ms (c02; time of the flip = first frame Nib's y turns, ±0.07 s). Entry after a flip up: **at a life start 0.45–0.74 s** (0.40 → 0.90, ≈ 3.8 → 4.27, ≈ 7.6 → 8.32); **mid-life, after the block has rested below, 1.0–1.3 s** (23.19 → 24.22, 28.28 → 29.35, 35.23 → 36.37, 41.15 → 42.45, 49.30 → 50.27); flip while it is still falling: 0.43 s (17.84 → 18.27). The block **accelerates** like Nib: from the dock 46.03 → 46.43 its step grows 0 → 6 → 7.5 → 9.5 → 10 → 10.5 cap per frame (cap ≈ 315 cap/s ≈ 900 pt/s); at 17.84–18.27 it **slows, stops and reverses** instead of turning at once. So the reference block behaves like a falling body, rests deeper after a fall from the dock than at a reset, and mid-life arrives ≈ 0.5–0.8 s later than ours (ours is harder there) | – |
| U14 | 013·4 | The wall nub (left wall, play y ≈ 249–277): hazard? (§E4) | not built | **A** | New: it is **active**. It sticks out 6 cap (≈ 17 pt) at every life start and shrinks to 2 cap (≈ 6 pt) when Nib passes at its height a few cap away (c02 11.36, 36.97, 55.45: Nib x 82–92, y ≈ 97–115 cap). Nib never touched it; no death near it. Its purpose (hazard, button, decoy) is unknown | P4: on the left ledge, flip up close to the left wall so that Nib's body touches the nub (before it shrinks if possible). Watch: death, or anything that moves / opens |
| U15 | 013·4 | **New**: a hanging piece at the top centre | not built | **A** | L13b 39.88 s (skip screen): a 16 × 17 cap block at cap x 272–287, y 0–16, with a rounded bump under it (y 17–18), play ≈ 617–660 × 0–51, mostly behind the HUD progress squares; same rounded look as the wall nub. Never visible in the portrait runs (x > 251) | P4: watch it during the clear (does it move, drop, open, kill?) |
| U16 | 013·4 | **New**: where Nib spawns | spawn x 96 on the lower left floor (feet 672); the notes said x ≈ 371–406 | **B, CONTRADICTS** | 11 / 11 life starts: Nib is not visible for 0.4–1.2 s after the HUD returns and then **enters the frame from the right edge** (cap x 244–250, feet ≈ 233 = on the lower middle bar) while L is held (c02: L from 2.60, Nib at x 244–250 at 2.97; L 6.41 → 6.78). So the spawn is on the lower middle bar right of play x ≈ 557 (bar: play 426–806, top ≈ 671), exact x unknown (≈ cap 255–300 ≈ play 570–700 from the walk time). The owner's opening: walk left off the bar's left end, fall, flip up in or near the lane (cap x 160–190). The earlier "x 186–198" was Nib walking past behind the R button | (optional in P4: stand still 1 s at the life start to read the exact spawn x) |
| U17 | 013·5 | Do the small half saws kill? (§E3) | they kill (`saw_blade`) | **A** | Never touched: the only S5 death (L13b 90.47) is the chasing saw | P5: in one life, walk into the first floor half saw of the lower corridor. Watch: death or not |
| U18 | 013·5 | Chasing saw start: landing in the upper corridor, or an x line ≈ 1026 pt? (§E3) | zone FLOOR on the upper corridor floor (play 912–1104) | **A** | Both attempts: Nib walked on the corridor ceiling from the shaft to cap x ≈ 424 (static ceiling teeth block next at 406–422), flipped down there (87.15, 98.76) and landed at 407–420; the saw started on that landing. A crossing on the ceiling at x > 424 did not start it, but "landing" and "x line in cap 412–424" cannot be told apart | P5: after the shaft, flip down **at once** at the right end of the upper corridor (play x ≈ 1050–1090, cap 430–438) and stand still 2 s. Saw comes → landing trigger; no saw → walk left slowly and note where it starts |
| U19 | 013·5 | Does the pit by the door open for a Nib walking on the floor (and where)? (§E3) | a column at play x 240–264 heading left opens it, floor or ceiling | **A** | Seen once only (102.27 s), with Nib on the ceiling at cap x ≈ 139–145 | P5: in one life (after outrunning the saw, or ignoring it), walk to the door **on the floor**. Watch: where the floor opens |
| U20 | – | Death counter (§E6) | – | **C** | Information only: 23 "TAP TO RETRY" screens (S1 0, S2 8, S3 2, S4 12, S5 1) | – |

Side observation (no action, class C): during the TAP TO RETRY screen the flip block keeps moving (it rose to
its dock in 7 death screens, e.g. c02 1.30–1.67); it is reset below the room when the life starts (U12).

## 2. Counts

| class | count | ids |
|---|---|---|
| A (phone) | 12 | U1, U3, U5, U6, U7, U9, U10, U14, U15, U17, U18, U19 |
| B (video) | 6 | CONFIRMS: U4, U8, U12. CONTRADICTS: U11, U13 (in part), U16 |
| C (minor) | 2 | U2, U20 |

B items that contradict the current draft (for the owner and the next spec pass; **not** changed here):
- **U11** the flip block kills on its side (ours: solid sides, only the teeth kill).
- **U13** the flip block accelerates and reverses like a falling body, and mid-life it re-enters 1.0–1.3 s after a
  flip up (ours: linear, 0.5 s always; 0.45–0.74 s matches only a fresh life).
- **U16** S4 spawn is on the lower middle bar right of play x ≈ 557, the owner walks left to the lane (ours: x 96,
  far left).

## 3. L13 phone pass (one pass, in play order)

Before: phone in **landscape**, then start `recorder.py` (passive). Deaths are fine; no Skip in S2 and S4.

1. **S1 (P1)**: at the start walk off the ledge and press Jump **twice quickly** in the air: does Nib turn back a
   second time? (U3). Then play S1 to the door; look at the right half and the door (U1).
2. **S2 (P2)**: play to the door, **no Skip** (U5). Rise under the left part of **I3** and of **I4**: do they shrink
   or move? (U7). Note every death place and trap in the right half (U6), and whether the door is there from the start
   or appears (U5).
3. **S3 (P3)**: play to the door; look at the right half and what killed at the old death place (U9).
4. **S4 (P4)**: (optional: stand still 1 s at a life start to see the spawn x, U16.) On the left ledge, flip up
   pressed against the left wall so Nib touches the **wall nub** (U14). Watch the **hanging piece at the top centre**
   (U15). Clear by play to the door, **no Skip**: when and where the door appears (U10).
5. **S5 (P5)**: one life: walk into the **first floor half saw** (U17). One life: after the shaft flip down **at
   once** at the right end of the upper corridor and stand still 2 s: does the saw come? (U18). One life: go to the
   door **on the floor**: where does the pit open? (U19). Then clear.
