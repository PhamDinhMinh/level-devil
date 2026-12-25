# Batch 19 · Level 048 "Seeing Things" (our own design, Batch 17 proposals)

One file per batch (Phase 4.2.1). Sections between `generated` markers are written by
`python3 tools/levels/batch_report.py 48 --doc docs/BATCH_19.md`: never edit them by hand. Edit the
spec (`tools/levels/batch19/l048.py`) or rerun the tests, then regenerate. `--check` fails when the
doc no longer matches the spec and the latest runs.

Rules live in one place and are linked, not repeated: [CLAUDE.md](../CLAUDE.md) (no cloud storage, git),
[LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md) (Reference-first, VTC, gates),
[templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

## Research notes (hand-written)

There is no reference: the reference game ends with its Level 46. The first version of this level (pieces that are there or not by distance,
[batch17_l048_design.md](research/batch17_l048_design.md)) was played by the owner on 2026-12-25 and not accepted. This is the rework:
[proposal](BATCH_17_20_REWORK_PROPOSAL.md), [build brief](BATCH_17_20_REWORK_BUILD.md). 048·1 is the trial stage the owner approved.

| Level | Design | Spec | Tests |
|---|---|---|---|
| 048 | [BATCH_17_20_REWORK_BUILD.md](BATCH_17_20_REWORK_BUILD.md) §2, §3 | `tools/levels/batch19/l048.py` | suites 18, 19, 27, 60 |

The idea: not a piece of the room is a lie, the game itself is: a clear that is none, a reflection that is him, water that tells the truth, a door that is
only behind his back, an end that falls down on him.

## Overview

<!-- generated:begin overview -->
| Level | Name | Reference | Goal |
|---|---|---|---|
| 048 | Seeing Things | our own design (no reference) | Do not believe the clear, the door, the picture or the end. |

| Stage | Name | Tier | Par (s) | Deaths exp. | Bot clear (s) | Narrowest window (f) | R | A / O | Wrong routes |
|---|---|---|---|---|---|---|---|---|---|
| 048·1 | Stage Clear! | D6 | 20.0 | 6–12 | – | – | 0 | 3 | 1 |
| 048·2 | The One Below | D6 | 15.0 | 6–12 | – | – | 0 | 1 | 3 |
| 048·3 | Still Waters | D6 | 20.0 | 6–12 | – | – | 0 | 1 | 3 |
| 048·4 | Pick a Door | D6 | 25.0 | 8–12 | – | – | 0 | 1 | 4 |
| 048·5 | The End | D5 | 40.0 | 12–20 | – | – | 0 | 1 | 1 |
<!-- generated:end overview -->

## Reference → ours (R/A mapping)

<!-- generated:begin mapping -->
#### 048·1 · Stage Clear!

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | the first clear is a lie: the next stage falls apart under him and he comes out of the ceiling of this one | Clear, @exit | OWN |
| O2 | a tile of the floor goes in front of him | Tile | OWN |
| O3 | before the real door the screen goes dark by itself, and teeth come up in the dark | DarkTeeth | OWN |

#### 048·2 · The One Below

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | the one in the water is real, the one on the bank is his picture; a gap in both halves changes the two over instead of killing; before the door they change over by themselves, so he has to come there as the wrong one | Halves, @exit | OWN |

#### 048·3 · Still Waters

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | a stone without a picture in the water holds nothing, a picture without a stone holds; what he has used is a lie from then on; the door leaps into the pool, and where it stands there is no water | Waters, @exit | OWN |

#### 048·4 · Pick a Door

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | each door turns into another danger as he comes to it, and the answer to one is wrong for the next; the real one comes up behind his back, is gone when he turns to it and walks up to him while he stands with his back to it | Doors, @exit | OWN |

#### 048·5 · The End

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | the first door ends the game; the letters of THE END come down into the room: a step, a stamp, a roller, a tooth, and the H with the door under its bar, which he has to let fall round him; then THE END? once more | Letters, @exit | OWN |
<!-- generated:end mapping -->

## Solutions and wrong routes

<!-- generated:begin routes -->
#### 048·1 · Stage Clear!

Solution: `dir r · to 324 · jump 22 · grounded · to 584 · jump 22 · grounded · to 1130 · wait 70 · to 1500 · wait 60 · grounded · dir r · to 935 · dir 0 · wait 40 · dir r · to 1014 · jump 22 · clear 400`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | – |

#### 048·2 · The One Below

Solution: `dir r · to 176 · jump 2 · grounded · to 326 · jump 2 · grounded · to 470 · jump 2 · grounded · to 738 · jump 2 · grounded · to 872 · jump 2 · grounded · to 1190 · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right: teeth that stand only in the water | – |
| hop the teeth of the bank: into the hole of the water | – |
| come to the line as the real one | Halves |

#### 048·3 · Still Waters

Solution: `dir r · to 284 · jump 2 · grounded · to 420 · jump 2 · grounded · to 564 · jump 2 · grounded · to 708 · jump 2 · grounded · to 852 · jump 2 · grounded · to 990 · jump 2 · grounded · wait 2 · jump 2 · grounded · wait 2 · jump 2 · grounded · to 1160 · to 1138 · jump 2 · grounded · to 996 · jump 2 · grounded · to 856 · jump 2 · grounded · to 622 · dir 0 · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | – |
| back over the stones he has used | Waters |
| into the water beside the door | Waters |

#### 048·4 · Pick a Door

Solution: `dir r · to 236 · jump 2 · grounded · to 372 · dir 0 · wait 55 · to 520 · jump 2 · grounded · to 848 · jump 2 · grounded · to 1000 · dir l · to 952 · jump 2 · grounded · to 600 · dir 0 · clear 600`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | Doors |
| jump at the second as at the first | Doors |
| stop at the third as at the second | Doors |
| run after the fourth | Doors |

#### 048·5 · The End

Solution: `dir r · to 425 · dir 0 · wait 60 · to 462 · to 330 · dir 0 · wait 19 · to 410 · dir 0 · wait 35 · to 486 · dir 0 · wait 560 · to 400 · dir 0 · wait 60 · to 310 · dir 0 · wait 60 · to 400 · dir 0 · wait 60 · wait 70 · to 320 · dir 0 · wait 40 · dir r · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | Letters |
<!-- generated:end routes -->

## Evidence (tests, device, validator)

<!-- generated:begin evidence -->
Test run: none found (run `python3 tools/qa_scope.py batch`).

Device replay: none found (`python3 tools/android/qa_app.py play A-B`).

Validator: 0 errors · 0 warnings · 1 info (report-only)

| Stage | Code | Severity | Message |
|---|---|---|---|
| l048_s02 | EXIT_UNREACHABLE | info | no static jump path to exit (1200.0, 312.0); dynamic: bot-verified (Halves: suite 19 plays the solution) |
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
