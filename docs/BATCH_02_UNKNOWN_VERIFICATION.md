# Batch 02 · Research Gate completion: UNKNOWN verification (Level 006–010)

Phase 4.2, 2026-12-15. Branch `feat/world-01-batch-02`. This closes the UNKNOWN list of
[BATCH_02_STRATEGY_REVIEW.md](BATCH_02_STRATEGY_REVIEW.md) §5 and the items the user named on 2026-12-15.
Only the UNKNOWN items were re-checked; the rest of the 25-stage research is reused unchanged.

**Method.** The reference game on the OPPO CPH1933 (save: L1–L10 completed), QaPlay key scripts with a
60 fps capture on the same clock as the inputs, then `track` (Nib's position per frame) and `profile`
(open spans along one row per frame). Captures stay outside the repository. Raw numbers in reference pixels
are in [research/batch02_field_notes.md](research/batch02_field_notes.md) ("Verification 2026-12-15"); this
document states the **logic** and relative sizes only, as design input (anti-clone rule,
[GAMEPLAY_DESIGN_RULES.md](GAMEPLAY_DESIGN_RULES.md) §2). 1 reference px = 1 pt; module 48.

Status values: **VERIFIED** (an experiment separated the hypotheses), **MEASURED** (a 60 fps number replaces
an estimate), **OPEN** (still UNKNOWN, with the reason).

## 1. Results

| # | Item | Status | Finding | Evidence |
|---|---|---|---|---|
| U1 | L6 S2: what reverses the row | **VERIFIED** | A **position line crossed by the riding Nib**, not a timer and not the row's own position. Three starts at different places on the start block turned the row at 4.08 s, 4.34 s and 4.95 s, each time with Nib's centre at the same place (± 3 px), a little left of the room's middle third. The reversal is permanent | runs G, H, I |
| U2 | Inertia when jumping off a moving platform | **VERIFIED** | **None.** A straight-up jump from the row moving at ≈ 147 pt/s keeps Nib's x fixed for the whole air time (≈ 0.45 s), while the row moves ≈ 65 pt under it; carry resumes on the landing frame. Air steering is normal (L8: a held direction moves Nib while falling from an exit) | run J |
| U3 | L8: where each teleport exit is, and whether exits move | **VERIFIED** | Every exit is a **fixed point in space per tile**, except the drifting tile of S2, whose exit **moves with it**. Nib breaks into particles at the tile, the particles hang ≈ 0.55 s and fly to the exit in ≈ 0.1 s; Nib reforms there **0.65–0.70 s after the touch** with no horizontal speed. An exit in mid-air drops Nib straight down (then normal air control); an exit at floor height puts Nib down standing. Per-stage list in §2 | S1–S5 full routes |
| U4 | L8 S5: is the hunter scripted or reactive | **VERIFIED: scripted** | The bait tile moves to its **next fixed spot on each step of Nib's progress** (a transfer, or leaving a block), whatever direction Nib takes. Leaving block 1 to the left and to the right both sent it to the same spot (over the left row tile): the left step died, the right step was safe. It moves while Nib is still dissolving, so it never reads Nib's heading | runs K1, K2, K3 |
| U5 | L6 S1 timings | **MEASURED** | The ferry starts ≈ 0.5 s after the first input (when Nib steps onto its middle block; the cause was not isolated further), moves at ≈ 120 pt/s; the left block drops ≈ 2.1 s after the start, the right ≈ 4.2 s, the middle docks ≈ 6.1 s | v_l6s1 |
| U6 | L6 S2 timings | **MEASURED** | Row speed ≈ 147 pt/s both ways; the turn happens on the frame the line is crossed | runs G–J |
| U7 | L8 S2 / S4 timings | **MEASURED** | S2 drifting tile ≈ 67 pt/s. S4 push-back: each touch puts Nib down standing ≈ 2 modules behind the contact point (where the tile stood before it stepped on); one approach cycle ≈ 1.33 s with the direction held | v_l8s2_full, v_l8s4_full |
| U8a | L9 S3: the crack | **MEASURED** (trigger: position, 2 runs) | Thin Nib drops down the shaft to the lower floor and walks back toward the start side. A **crack ≈ 20 pt wide** opens in that floor ≈ 50 pt ahead of Nib, at the same place in both runs, with Nib's centre ≈ 545 px both times (≈ 0.25–0.32 s after the landing; the two runs agree on the position, not on the time). Thin Nib (≈ 8 pt wide) falls into the crack if it keeps walking. **0.98 s after the crack starts** (both runs, ± 0.01 s) the pit widens toward the door side to **≈ 192 pt in 0.55 s** (≈ 310 pt/s), whatever Nib does (it also widened after the death in run 1) | rec_user u_01, runs 1–2 |
| U8b | L9 S3: the wide form | **VERIFIED** | The lower dome makes Nib **wide and flat**: growth visible ≈ 0.1 s after the touch, steady over ≈ 0.9 s to ≈ 9× normal width (≈ 148 pt idle, height unchanged). Wide Nib walks over the 192 pt pit **without dipping** (feet stay at floor height) and its jump stays normal (apex ≈ 64 pt). No slow fall | u_01 run 2 |
| U8c | L9 S4: stair trigger and very-wide drift | **MEASURED** (one run) | **No stair trigger:** the stair blocks are there from the start and never move. The dome is a floor dome on the start side (consumed at the touch, ≈ 4.15 s). Growth starts ≈ 0.3–0.4 s later and is **slow and continuous for ≈ 2.5 s**, while Nib hops up the stairs, up to wall-to-wall width. Held ≈ 2 s, then it shrinks back to normal over ≈ 1.2 s while Nib walks onto the shelf (≈ 4.8 s after the touch; timer or position not separable in one run). **No slow fall measured:** the very wide body rests on the top block and the shelf at once and moves across by walking, with ordinary hops (≈ 52 pt). **Added fact:** ≈ 0.5 s after the touch, a **spike carpet creeps from the far wall along the floor**, one 48 pt spike every 0.30 s (≈ 160 pt/s, 14 spikes), then onto the first stair block (≈ 4.7 s after the touch). This is the "left floor spikes" weakness of M1 | u_02 3–12 s |
| U8d | L9 S5: dome cycle and shaft sync | **MEASURED** (one run) | A floor dome near the start shrinks Nib to **tiny** (≈ 8 pt, over ≈ 0.6 s). ≈ 0.3 s after that touch a **24 pt hole** opens in the top floor ahead (only tiny fits). Inside the chamber, the ceiling dome is touched with a jump. At that moment **spikes appear on both chamber walls**, and the body grows steadily through normal → wide → very wide (≈ 232 pt, flat) over **≈ 2.8 s**. At the peak, a **44 pt shaft opens in the chamber ceiling** (0.14 s) and **a spring appears on the floor right under it, in the same frames**. Nib then reverts to normal in ≈ 0.6 s. The spring launches normal Nib up the shaft past the top floor (a missed steer drops Nib back into the chamber, no death); then a walk to the door | u_02 15–26 s |
| U9 | L10 S4: does the decoy fire on landing or on approach | **VERIFIED: contact** | Three contacts, three identical results: Nib fell straight down onto the decoy from above (≈ 0.5 s inside 30–270 pt of it) and **nothing moved before the contact**. **0.20–0.29 s after each contact** the decoy **slides toward the door side at ≈ 145 pt/s**. **Landing on the decoy bounces Nib ≈ 190 pt** (spring height, about 3× a normal jump), so Nib can follow it as a moving trampoline. When the decoy reaches the end of its run (≈ 4.2 s, ≈ 600 pt), **the real door appears on the far ledge and the decoy falls away** in the same frames. Nib must be over the ledge then, or he falls (run 2 died there; run 1 fell straight back down after the first bounce because the decoy had left). A side fly-past was not recorded; the vertical approach is enough to rule out a proximity trigger from above. **Corrects M1** ("land, then jump at once to the real door", read at 5 fps) | u_10 runs 1–3 |
| U10 | L9 S2 observation (not on the list, recorded for the design) | **MEASURED** | Touching the left floor dome: Nib is big ≈ 0.9 s after the touch, the head reaches the ceiling dome and Nib is tiny at ≈ 1.2 s, and a hole opens in the start floor under tiny Nib at ≈ 1.5 s (death if Nib waits); the platform then rises across the pit | v_l9s2_o1 |

Timings of L6–L8 in the M1 research came from 60 fps QaPlay captures already and keep their values; the
estimates that matter are the user-recorded L9 / L10 stages (5 fps passive captures), which U8 and U9 cover.

## 2. L8 exits, per stage (logic, relative)

| Stage | Tile | Exit | Notes |
|---|---|---|---|
| S1 | 1 | in the air above the near edge of the middle pillar, ≈ 4 modules up | Nib falls onto the pillar; the tile stays |
| S1 | 2 | in the air above the second pit, ≈ 4 modules up | the shaft with tile 3 opens under the falling Nib; steering into it is needed |
| S1 | 3 | lower (≈ 2 modules up), on the far side of the door | Nib lands next to the door and walks back into it |
| S2 | 1 (drifting) | at platform height, standing, a fixed distance ahead of the tile on the next platform; the exit moves with the tile and ends at the far end of the third platform | first use: start of platform 2; second use (≈ 5 s later): end of platform 3 |
| S2 | 3 (dodging) | high in the door room, above the shelf | the tile dodges to the wall when Nib approaches; Nib must meet it there |
| S3 | A (bait) | the top of the sealed tall column | Nib falls the whole shaft: death |
| S3 | B (retreating) | standing on the small notch block at the top | the tile retreats as Nib approaches |
| S3 | C (dodging) | high in the door room, above the shelf | same pattern as S2 tile 3 |
| S4 | push-back tile | standing on the floor ≈ 2 modules behind the contact | 6 contacts, then the floor collapses; the new tile beside the resting chunk exits standing on the door-side floor |
| S5 | row tiles 1–2 | standing on block 1 | |
| S5 | row tile 3 | standing on block 2 | |
| S5 | row tile 4 | high on the right, falling onto the last row tile | a chained transfer |
| S5 | last row tile | the door ledge | |
| S5 | bait (hunter) | off the room: death | scripted spots: start → over row tile 2 (after the first transfer) → over row tile 3 (when Nib leaves block 1) → over row tile 4 → over the last row tile (when Nib leaves block 2) |

## 3. User play session 2026-12-15 (U8, U9)

The user played Level 9 S2 → S5, then Level 10 S1 → S5 on the OPPO, while QaPlay recorded passively at
≈ 51 fps (370 s, no input from Claude; ads in between were closed or played by the user). Requested beats were
all captured: the L9 S3 crack was left to open once (one death), and the L10 S4 decoy was touched three times.

| Stage | Cleared by | Deaths in this session |
|---|---|---|
| L9 S2 | **User** | not counted (1 fps overview only) |
| L9 S3 | **User** | 1 (the requested crack test), clear on the 2nd life |
| L9 S4 | **User** | 0 |
| L9 S5 | **User** | 0 |
| L10 S1 | **User** | ≥ 1 |
| L10 S2 | **User** | ≥ 2 |
| L10 S3 | **User** | ≥ 2 |
| L10 S4 | **User** | 2, clear on the 3rd life |
| L10 S5 | **User** | 0 seen |

**U8 and U9 are closed.** What stays open, and how the Design Gate treats it:
- L9 S3 crack trigger: position (agrees across 2 runs) vs a short delay after landing. The design keeps both
  readings safe: our crack fires from a line, which also falls ≈ 0.3 s after the shaft landing.
- L9 S4 revert: timer vs position (one run). The retained trap is "the very wide form ends without a cue";
  our version ends on a timer that the design states, so the cause does not change the retained logic.
- L10 S4: fly-past from the side not recorded. A contact trigger is retained; a proximity variant would be an
  ADDED trap, labelled as such.

Raw numbers: [research/batch02_field_notes.md](research/batch02_field_notes.md), "User session 2026-12-15".
