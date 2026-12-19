# Batch 05 Research Gate report: reference L21–L25 → our Level 021–025 (IN PROGRESS)

Status 2026-12-19 evening: **research started, not complete. 1 of 25 stages cleared (L21 S1); L21 S2 in progress
(not cleared); L21 S3–S5 and L22–L25 not yet researched.** Nothing here is a spec, and no Batch 05 gameplay has been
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

Cost measured this session: L21 S1 took 17 attempts (≈ 1 h of play and analysis); L21 S2 10 attempts without a clear.
At that rate the 25 stages need several sessions. The owner's play with passive recording (Batch 04 L20 method:
`tools/research/recorder.py`, 240 s chunks) was much faster per stage and is recommended for the hard stages.

## 4. Levels and stages so far

| Stage | Status | Summary (details in the measured notes) |
|---|---|---|
| L21 S1 | **cleared** (a17), 6 deaths | Invisible ledge and invisible 48-px stairs up a toothed shaft; a spiked block rises through the terrain after Nib once he reaches the left column's top step, surfaces in the top corridor and stops; teeth pop up before the door |
| L21 S2 | **not cleared**, 7 deaths | The room is solid; walking digs tunnels (right: tunnel + shaft); reaching the shaft's 2nd step opens two branches; a saw drops down the shaft and chases along the lower branch; a second saw comes from the left end; the drawn connector to the upper branch behaves as solid (UNKNOWN) |
| L21 S3–S5, L22–L25 | not yet researched | – |

## 5. Mechanics seen so far → engine (first read, to be confirmed)

| Mechanic | Our engine today | Gap |
|---|---|---|
| Invisible floors / stairs (L21 S1, S2) | `HiddenPlatform` (invisible pieces) | likely reuse (stage data) |
| Spiked block that rises through terrain after Nib and stops (S1) | `MovingBlock` / hazard block with steps | check "passes through terrain" draw order and a spiked look on all sides |
| Pop-up teeth before the door (S1) | `HiddenSpikes` | reuse |
| Terrain that "digs" itself open as Nib moves (S2) | terrain pieces that hide (`BlockVisual` hide steps) | likely reuse; many pieces, check performance and VTC |
| Saw that follows a tunnel path (down a shaft, then along a branch) (S2) | `SawBlade` patrol paths | check multi-leg path with a trigger per leg |

## 6. Next steps

1. Finish L21 S2 (route between the branches), then S3–S5; then L22–L25. One measured-notes file per level.
2. When all 25 are cleared: reference trap inventory (R-IDs), engine gaps, additive proposal per stage, UNKNOWN
   triage, decisions for the owner, as in [BATCH_04_RESEARCH_REPORT.md](BATCH_04_RESEARCH_REPORT.md).
3. Research Gate by the owner. No Batch 05 gameplay before that (and before Batch 04's G14).
