# Batch 05 Research Gate report: reference L21–L25 → our Level 021–025 (IN PROGRESS)

> **2026-12-22: G14 and this Research Gate are approved by the owner** after the hand play. The owner waived a repeat of the automated OPPO round after that day's fixes. Not merged to
> `main` yet: that needs the owner's word. Older "open" notes below are history.

Status 2026-12-19 (late evening): **Level 21 researched, 5 / 5 stages cleared** (S1 by Claude's bot; S2–S5 by the
owner, recorded passively and analysed in parallel). **Level 22 researched 2026-12-20, 5 / 5** (owner, same method).
**L23–L25 (15 stages) not yet researched**; the method is fixed (owner plays, Claude records passively and analyses). Nothing here is a spec, and no Batch 05 gameplay has been
implemented (owner's rule).

## 1. Dependency on Batch 04

Branch `feat/world-02-batch-05` starts from `feat/world-01-batch-04` at `2253caa` (Batch 04 after the owner's Manual QA
round 2), not from `main`: Batch 04 is not merged and G14 is open. Batch 05 implementation must not start before
the owner approves Batch 04 (G14) and the Batch 05 Research Gate. If Batch 04 changes again, rebase this branch on it.

## 2. Map finding

Reference L21 = Part 2 map ("LEVEL DEVIL-er"), **door 5**: after doors 1–4 (our 017–020). Our World 01 ends with
Level 020, so Level 021 opens **World 02** (branch name). Theme of L21: light green air (200, 218, 145), teal terrain
(47, 130, 115). Map death counter 694 before L21.

## 3. Method

As in Batch 04 for L16–L19: Claude plays the reference on the OPPO with QaPlay scripts (press / release / wait,
closed-loop `sync` on Nib's pixels), every attempt recorded and logged; no Skip, no rewarded ad, nothing bought; the
"Skip >>" button that appears after a few deaths is never touched. Notes per level:
[research/batch05_l21_measured.md](research/batch05_l21_measured.md).

Cost measured: Claude's bot needed ≈ 1 h for L21 S1 and failed S2 after 10 attempts. With the owner playing and
Claude recording passively (`tools/research/recorder.py`, 240 s chunks), L21 S2–S5 took ≈ 8 min of play; the
analysis ran as three parallel agents (one per stage, ≈ 8–13 min each) while the next chunk was still being pulled.
This is the method for L22–L25. Pull speed over Wi-Fi is the bottleneck: a busy 240 s chunk is up to ≈ 420 MB gzip
and took ≈ 14 min with three pulls running at once.

## 4. Levels and stages so far

| Stage | Status | Summary (details in the measured notes) |
|---|---|---|
| L21 S1 | **cleared** (a17), 6 deaths | Invisible ledge and invisible 48-px stairs up a toothed shaft; a spiked block rises through the terrain after Nib once he reaches the left column's top step, surfaces in the top corridor and stops; teeth pop up before the door |
| L21 S2 | **cleared (owner)**, bot 7 deaths + owner 2 | The room is solid; walking digs tunnels; reaching the shaft's 2nd step opens two branches; a saw drops down the shaft and runs along the lower branch; a second saw from the left end; climb the connector once the saws park; a closing tunnel crushes on the loop's lower branch |
| L21 S3 | **cleared (owner)**, 10 deaths in 11 attempts | Maze on a 48-px grid with invisible steps; ≈ 8 cogs rise as a wall from the first input (≈ 30 px/s, through terrain); sealing traps double their speed; the near door shaft closes; < 1 s margin on the clear |
| L21 S4 | **cleared (owner)**, 2 deaths | Chain of four teleport stamps; the door slides toward a spiked dead end (≈ 15 px/s timer); a deadly stamp into a closed room that grows teeth; a growing spiked gear behind on the wrong route |
| L21 S5 | **cleared (owner)**, 2 deaths | The buttons drive the blocks, not Nib (jump lifts Nib's block one cell, left / right slide it); a second block pops in after the 6th lift; no floor; drop into the door from above |
| L22 S1 | **cleared (owner)**, 10 deaths | 11 bombs fall at once, no gap; the rising shelter splits over Nib; safe strip beside the deadly left edge |
| L22 S2 | **cleared (owner)**, 7 deaths + 1 restart | Look-alike bombs: one explodes, the other is the only step up; a sliding one, two in one column, a lone one at the door |
| L22 S3 | **cleared (owner)**, 5 deaths | Four rows with a gap: row 2's gap moves, row 3's does not; the last bomb turns into a rocket |
| L22 S4 | **cleared (owner)**, 6 deaths | Floor button 1 reverses and slows the controls, button 2 makes them normal and fast; a gapless diagonal wave |
| L22 S5 | **cleared (owner)**, 5 deaths | Five corridors, a homing bomb in each; the ceiling's remnant shelters Nib but shrinks, slides or moves ([batch05_l22_measured.md](research/batch05_l22_measured.md)) |
| L23–L25 | not yet researched | – |

## 5. Mechanics seen so far → engine (first read, to be confirmed)

| Mechanic | Our engine today | Gap |
|---|---|---|
| Invisible floors / stairs (L21 S1, S2) | `HiddenPlatform` (invisible pieces) | likely reuse (stage data) |
| Spiked block that rises through terrain after Nib and stops (S1) | `MovingBlock` / hazard block with steps | check "passes through terrain" draw order and a spiked look on all sides |
| Pop-up teeth before the door (S1) | `HiddenSpikes` | reuse |
| Terrain that "digs" itself open as Nib moves (S2) | terrain pieces that hide (`BlockVisual` hide steps) | likely reuse; many pieces, check performance and VTC |
| Saw that follows a tunnel path (down a shaft, then along a branch) (S2) | `SawBlade` patrol paths | check multi-leg path with a trigger per leg |

## 6. Next steps

1. L21 and L22 are done; next L23–L25. One measured-notes file per level.
2. When all 25 are cleared: reference trap inventory (R-IDs), engine gaps, additive proposal per stage, UNKNOWN
   triage, decisions for the owner, as in [BATCH_04_RESEARCH_REPORT.md](BATCH_04_RESEARCH_REPORT.md).
3. Research Gate by the owner. No Batch 05 gameplay before that (and before Batch 04's G14).

2026-12-20: on the owner's request the Level 021 Design Gate draft was built from the L21 research (not approved): [BATCH_05_DESIGN_GATE_REPORT.md](BATCH_05_DESIGN_GATE_REPORT.md).
