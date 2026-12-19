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
- Nib in L21: ≈ 14 × 40 px, walk **≈ 150 px/s** (screen px; slower-looking than the Batch 04 figure of 245 play px/s
  because the L21 room is drawn smaller: the room is 720 px wide on screen). Jump: a press of 0.18–0.25 s rises
  ≈ 48 px onto the next step; a full cycle press → landing on a step 48 px higher ≈ 0.4–0.6 s.
- Death: burst, the HUD disappears, **no caption**; a tap restarts (or it restarts by itself). After a few deaths a
  **"Skip >>" button** shows at the top right: never used. The reference restart button is at screen (293, 48)
  (our game's is elsewhere).
- Colours L21: air (200, 218, 145) light green, terrain (47, 130, 115) teal, side bands (158, 175, 115).

---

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
## S2 (tunnels dug as Nib moves; saws in the tunnels) — NOT CLEARED (10 attempts, 7 deaths, 2026-12-19)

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

Open questions for the next session (UNKNOWN): how to get from the lower branch into the upper branch (or whether
the route is elsewhere, e.g. waiting in the shaft at step 1 until the saw has passed, or a step that only exists
after the saw has gone); what the upper branch leads to; where the door pocket connects.
