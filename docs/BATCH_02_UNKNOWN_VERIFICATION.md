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
| U8 | L9 S3–S5 details (crack timing, stair trigger, very-wide drift, dome cycle and shaft sync) | **OPEN** | Needs the reference L9 S2 cleared first (S2 took 18 tries without a clear in M1, and one observation death today). Waiting for the user's play with a 60 fps passive capture (§3) | — |
| U9 | L10 S4: does the decoy fire on landing or on approach | **OPEN** | Same: needs L10 S1–S3 cleared; S2–S5 were user clears. Waiting for the user's play (§3) | — |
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

## 3. Still needed from the user (U8, U9)

One play session on the OPPO, recorded passively (no input from Claude while the user plays): Level 9 from
Stage 2 to the end, then Level 10 Stages 1–4. Asked for:
- L9 S3: let the crack open once without jumping, to time its start and widening;
- L9 S4: play normally (stair trigger and drift timing);
- L9 S5: play normally (dome cycle and shaft timing);
- L10 S4: once, fly close past the decoy door without landing on it (to separate approach from landing), then clear it.

Until then U8 and U9 stay **UNKNOWN** in the mapping tables, and the Design Gate treats those retained traps
as UNKNOWN (GATE_CHECKLISTS: a retained trap that is UNKNOWN needs the user's written approval to pass).
