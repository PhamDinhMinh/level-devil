# Batch 19 · Level 048 "Seeing Things" (our own design, Batch 17 proposals)

One file per batch (Phase 4.2.1). Sections between `generated` markers are written by
`python3 tools/levels/batch_report.py 48 --doc docs/BATCH_19.md`: never edit them by hand. Edit the
spec (`tools/levels/batch19/l048.py`) or rerun the tests, then regenerate. `--check` fails when the
doc no longer matches the spec and the latest runs.

Rules live in one place and are linked, not repeated: [CLAUDE.md](../CLAUDE.md) (no cloud storage, git),
[LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md) (Reference-first, VTC, gates),
[templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

## Research notes (hand-written)

There is no reference: the reference game ends with its Level 46. Level 048 is one of the four levels the owner asked for on 2026-12-25 ("no original
game for these: think of them yourself"), designed as a proposal ([batch17_l048_design.md](research/batch17_l048_design.md)), gathered with the other
three in [BATCH_17_DESIGN_GATE_REPORT.md](BATCH_17_DESIGN_GATE_REPORT.md), approved by the owner the same day and built without a further stop. The
spec's `map` rows are **O** rows (OWN, `LEVEL["own_design"]`): the level's own rules, R48-k-n in the proposal.

| Level | Design | Spec | Tests |
|---|---|---|---|
| 048 | [batch17_l048_design.md](research/batch17_l048_design.md) (§6: what the build changed) | `tools/levels/batch19/l048.py` | suites 18, 19, 27, 60 |

The idea: what he sees depends on how far away he is. FAR pieces are there until his middle comes within 48 pt, NEAR pieces only while he is within 96,
SLIDE pictures stand 96 pt from the truth until he is near; the water of the oasis shows every piece as he will find it. Three public rules, no clock,
nothing random, nothing to learn by heart.

## Overview

<!-- generated:begin overview -->
| Level | Name | Reference | Goal |
|---|---|---|---|
| 048 | Seeing Things | our own design (no reference) | Everything here is real. As long as you keep your distance. |

| Stage | Name | Tier | Par (s) | Deaths exp. | Bot clear (s) | Narrowest window (f) | R | A / O | Wrong routes |
|---|---|---|---|---|---|---|---|---|---|
| 048·1 | Keep Your Distance | D5 | 10.0 | 8–15 | 4.80 | 10 | 0 | 4 | 5 |
| 048·2 | Look Closer | D6 | 14.0 | 8–18 | 4.93 | 8 | 0 | 5 | 5 |
| 048·3 | Still Waters | D6 | 13.0 | 8–18 | 5.10 | 10 | 0 | 4 | 4 |
| 048·4 | Door to Door | D7 | 10.0 | 12–25 | 3.65 | 8 | 0 | 5 | 4 |
| 048·5 | The Far Shore | D7 | 16.0 | 20–40 | 5.23 | 7 | 0 | 4 | 5 |
<!-- generated:end overview -->

## Reference → ours (R/A mapping)

<!-- generated:begin mapping -->
#### 048·1 · Keep Your Distance

Why harder: Three pictures of the same kind, two of them harmless or on his own side, so he learns 'I will see it go in time'; the third goes exactly when he has left the floor. The honest answer, always the long jump, looks like over-caution.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | R48-1-1, -2: a FAR piece is there while his middle is more than 48 pt away and gone, in one frame, within it; the wall W1 goes as he walks at it | W1 | OWN |
| O2 | R48-1-3: a floor lie on his side of the first pit: it goes 48 before the real edge, harmless, and the pit is 96 where it looked 48 | F1 | OWN |
| O3 | R48-1-4: the same lie across the second pit: it goes the moment he leaves the edge, under his hop | F2 | OWN |
| O4 | R48-1-5: the second way over each pit is a slab, two rungs up; the second slab's far half is a FAR piece: it goes 48 before his feet, over the pit; whoever runs on drops into the pit, whoever jumps from its edge comes down on the far floor | U2, @terrain | OWN |

#### 048·2 · Look Closer

Why harder: Everything NEAR is honest to a walker and lethal to a runner; the one FAR piece sits at the landing spot that three NEAR stones have taught him to trust, and the stage repeats 'jump long' at the one place where the stones made him hop short three times in a row.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | R48-2-1, -2: a NEAR piece is there only while his middle is within 96 pt; the first teeth show themselves two steps from the spawn, 96 ahead | T1 | OWN |
| O2 | R48-2-3: the stone over the impossible gap shows itself 24 pt before the edge; the gaps are 72 and 72 | N1 | OWN |
| O3 | R48-2-4: two more stones, each seen from the one before; the natural landing after the last is a FAR piece that goes at take-off | N2, N3, F2 | OWN |
| O4 | R48-2-5: teeth at his landing on the far floor, seen as he lands | T2 | OWN |
| O5 | R48-2-6: the slab, two rungs up, is the second way; its FAR part leaves a 48 hole over the gap | U, @terrain | OWN |

#### 048·3 · Still Waters

Why harder: The lies are the honest-looking ones: a slab in a row of slabs, the first piece of the shore. The truth is drawn, but upside down, at half strength and 48 pt lower than where he is looking; the stage never says so.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | R48-3-1: the pool draws, mirrored about its surface at half strength, every solid as it really is: a painted piece has no reflection, an unseen one has | Pool | OWN |
| O2 | R48-3-2: the water kills whoever goes 24 pt under; the quays and the stones hold (the last stone is 72 wide: the jump to the shore keeps its frames) | Pool, @terrain | OWN |
| O3 | R48-3-3: a stone that is never drawn above the water holds, right where whoever walks off the stair comes down; its reflection stands in the pool | U1 | OWN |
| O4 | R48-3-4: a slab in a row of slabs and the first piece of the far shore are painted: they hold nothing, and the water under them shows water | L3, Lip | OWN |

#### 048·4 · Door to Door

Why harder: The stage turns the first three round: there, coming close showed the truth and the truth was better than the picture. Here the one thing he wants most, the door, goes when he comes near, and the real door is where the picture shows a dead end of teeth; the pit lies the other way round, 'the floor is further on than you see', so whoever learnt 'jump long' lands exactly in it.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | R48-4-1, -2: a SLIDE piece is solid at its true place and drawn 96 pt away while he is far; from the spawn the pit seems to lie at 960–1056, from 96 pt on it is at 1056–1152 | P | OWN |
| O2 | R48-4-3: the door in plain view is a FAR piece: a door in every respect until he comes within 48; then it is gone, and it never kills | FarDoor, D1 | OWN |
| O3 | R48-4-4: the real door stands on the shelf and exists only within 96 pt of his middle: from the floor it is never seen | NearDoor, D2 | OWN |
| O4 | R48-4-5: on the shelf a FAR tooth row beside a real one: from the floor one row of 96; the first half goes as he comes, the second stays | TeethA, TeethB | OWN |
| O5 | R48-4-6: NEAR teeth on the floor where the pit seemed to be: they show, with the true floor under them, 96 ahead of whoever runs right under the shelf; two one-way rungs lead up to the shelf | TeethC, @terrain | OWN |

#### 048·5 · The Far Shore

Why harder: Every picture a runner reads from the quay is wrong in a different way (a stone goes, one stands elsewhere, one holds nothing, two are not there yet, one is never shown) and the one true account is written upside down in the water. A runner can die seven times before he reads anything.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | R48-5-1: every rule of the level in one room: FAR (a slab, a stone, teeth, a door), NEAR (a stone, teeth, a door), one SLIDE stone, painted and unseen pieces | L2, S3, TeethL5, S4, TeethQ, S5, L4, S7, S2 | OWN |
| O2 | R48-3-1 again: the pool reflects FAR as absent, NEAR as present, SLIDE at its true place, the unseen stone, no painted piece | Pool | OWN |
| O3 | R48-5-2: the teeth on the quay, 72 pt in from its edge, show from the last stone and from the upper slab's end | TeethQ | OWN |
| O4 | R48-5-3: the door in plain view goes as he comes to it; the real one shows 32 pt further on | FarDoor, NearDoor, D1, D2 | OWN |
<!-- generated:end mapping -->

## Solutions and wrong routes

<!-- generated:begin routes -->
#### 048·1 · Keep Your Distance

Solution: `dir r · to 290 · jump 2 · grounded · to 658 · jump 2 · grounded · to 1018 · jump 2 · grounded · to 1196 · dir 0 · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| run and hop the 48 of pit 1 where it is drawn | F1 |
| stop in fright when F1 goes and jump from a stand | F1 |
| hop the 48 of pit 2 from where it is drawn | F2 |
| run along the second slab without looking | U2 |
| jump from the step on top of the wall (falls back) | W1 |

#### 048·2 · Look Closer

Solution: `dir r · to 200 · jump 2 · grounded · to 356 · jump 2 · grounded · to 490 · jump 2 · grounded · to 710 · jump 2 · grounded · to 840 · jump 2 · grounded · to 972 · jump 2 · grounded · to 1112 · jump 2 · grounded · to 1222 · dir 0 · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Right | T1 |
| run at the gap and jump before the stone has shown | – |
| from the last stone a hop onto the landing | F2 |
| the long jump, and keep holding Right | T2 |
| run along the slab | U |

#### 048·3 · Still Waters

Solution: `dir r · to 172 · jump 2 · grounded · jump 2 · grounded · to 370 · jump 2 · grounded · to 512 · jump 2 · grounded · to 656 · jump 2 · grounded · to 800 · jump 2 · grounded · to 946 · jump 2 · grounded · to 1196 · dir 0 · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| L2 → the painted slab | – |
| up the stair and straight on | – |
| 912 → the painted lip, a hop | – |
| 768 → a hop short of the last stone | – |

#### 048·4 · Door to Door

Solution: `dir r · to 484 · dir 0 · wait 3 · jump 2 · wait 20 · grounded · jump 2 · dir r · wait 12 · dir 0 · grounded · to 560 · jump 2 · grounded · to 676 · jump 2 · grounded · to 792 · dir 0 · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| run right and jump the pit where it is drawn from afar | TeethC, P |
| run right under the shelf, the teeth show, no hop | TeethC |
| from the shelf, both tooth rows in one jump | TeethA |
| walk onto the first row trusting nothing, then on into the second | TeethA |

#### 048·5 · The Far Shore

Solution: `dir r · to 124 · jump 2 · grounded · jump 2 · grounded · to 318 · jump 2 · grounded · to 464 · jump 2 · grounded · to 596 · jump 2 · grounded · to 724 · jump 2 · grounded · to 872 · jump 2 · grounded · to 1098 · jump 2 · grounded · to 1230 · dir 0 · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| up the stair and straight on | – |
| from the sixth stone a hop onto the painted seventh | – |
| on the slabs: hop the 48 at the FAR slab, and stop (falls back) | L2 |
| on the slabs: walk onto the painted one and stand | – |
| on the slabs: run on to the shore without looking | TeethL5, TeethQ |
<!-- generated:end routes -->

## Evidence (tests, device, validator)

<!-- generated:begin evidence -->
Test run: `tests/output/scope_batch.json` · 2026-12-25T15:18:45 · Godot 4.7.2-stable (official) · 1068 tests · 36250 checks · 0 failed · 1 skipped · 337.4 s · scope batch

Device replay: none found (`python3 tools/android/qa_app.py play A-B`).

Validator: 0 errors · 0 warnings · 0 info (report-only)
<!-- generated:end evidence -->

## Feasibility probes (report only)

<!-- generated:begin feasibility -->
Report only (`tools/levels/feasibility_probe.gd`): after each step where Nib stands, *pause* = stop 2 s and finish the script, *run* = hold toward the exit. stuck = the scripted rest no longer clears (a timed-script desync or a softlock: a human checks which); blocked = alive at a wall (informational); bypass = a run-on clears while the skipped steps still held a jump / wait / aim.

| Stage | Probes | Pause: cleared / died / stuck | Run: died / blocked / cleared | Findings |
|---|---|---|---|---|

Not probed yet: 048
<!-- generated:end feasibility -->

## Decisions (hand-written)

No design gate from Level 033 on (owner, 2026-12-23). The owner approved the proposal as written (2026-12-25) and answered none of its five questions:
the proposal's own choices stand (reflection always sharp; vanish and appear in one frame; the mirage door recedes and never kills; 048·5 one screen;
the water is a death). What the build changed against the proposal, and why, is in the "decisions" of each stage and in the proposal's §6; the
largest: slabs hang at y 432 (one-screen rooms) or 312 (the oasis) and are reached by one-way rungs or a two-step stair, because a slab 48 pt over a
floor is exactly where a jumping Nib's head goes; the stones of the oasis that are both a landing and a take-off are 72 pt wide; 048·1 is D5.

## Handoff (hand-written)

[HANDOFF_BATCH_19.md](HANDOFF_BATCH_19.md).
