# Batch 18 · Level 047 "Dust Devil" (our own design)

One file per batch (Phase 4.2.1). Sections between `generated` markers are written by
`python3 tools/levels/batch_report.py 47 --doc docs/BATCH_18.md`: never edit them by hand. Edit the
spec (`tools/levels/batch*/lNNN.py`) or rerun the tests, then regenerate. `--check` fails when the
doc no longer matches the spec and the latest runs.

Rules live in one place and are linked, not repeated: [CLAUDE.md](../CLAUDE.md) (no cloud storage, git),
[LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md) (Reference-first, VTC, gates),
[templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

## Research notes (hand-written)

There is no reference: the original game ends with its Level 46. Level 047 is our own design (owner, 2026-12-25: "no original game for these: think of
them yourself"), proposed in [research/batch17_l047_design.md](research/batch17_l047_design.md), approved with the other three of Batch 17 in
[BATCH_17_DESIGN_GATE_REPORT.md](BATCH_17_DESIGN_GATE_REPORT.md), and built the same day without a stop at the design gate (owner's rule from Level 033).
The spec's map rows are **O** rows (OWN): our rules, no RETAINED column. What was changed while building, and every measurement: the proposal's §6.

| Level | Design | Spec | Tests |
|---|---|---|---|
| 047 | [batch17_l047_design.md](research/batch17_l047_design.md) | **5 / 5, draft** (`tools/levels/batch18/l047.py`) | suites 18, 19, 22, 27, 59 |

The level's idea: air is the only thing here that moves by itself. It is never seen before it blows; once it blows it is shown exactly (grains). Nib's jumps
are no longer his own length, the places where he can stand still are decided by the walls (lees), and what he does with his feet decides where the wind
goes next. New engine pieces: `wind` (drift, lift, ramp, lees, turns, a breathing cycle, grains), `sand_front` (a wall of dust that crosses the room and hides
the picture), `bouncing_ball.wind_push` + `shown_at_start`, `Player.set_wind` / `set_wind_band` / `move_axis`, bot word `still N`.

## Overview

<!-- generated:begin overview -->
| Level | Name | Reference | Goal |
|---|---|---|---|
| 047 | Dust Devil | our own design (Batch 17/18) | You will not see the wind coming. You will see it going. |

| Stage | Name | Tier | Par (s) | Deaths exp. | Bot clear (s) | Narrowest window (f) | R | A / O | Wrong routes |
|---|---|---|---|---|---|---|---|---|---|
| 047·1 | Tailwind | D6 | 7.0 | 8–16 | 4.70 | 8 | 0 | 3 | 4 |
| 047·2 | Hold On | D6 | 7.0 | 10–20 | 4.53 | 11 | 0 | 3 | 4 |
| 047·3 | Hot Air | D7 | 12.0 | 12–24 | 8.23 | 10 | 0 | 4 | 4 |
| 047·4 | Don't Stop | D7 | 6.0 | 12–28 | 3.65 | 14 | 0 | 3 | 3 |
| 047·5 | Dust to Dust | D7 | 24.0 | 20–40 | 17.38 | 18 | 0 | 5 | 6 |
<!-- generated:end overview -->

## Reference → ours (R/A mapping)

<!-- generated:begin mapping -->
#### 047·1 · Tailwind

Why harder: Nothing is hidden and nothing starts; the whole stage is three jump lengths that are not his, one of them while he does nothing at all. Every death shows a jump that went where the grains were going.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | R47-1-1, -2: one wind over the whole room from the first frame, to the right, with its grains from the first frame; in the air it is added whole to his speed (a run carries 145, a stand 39), on the ground a Nib who holds nothing slides at 36 pt/s | Wind | OWN |
| O2 | R47-1-3: the wall casts a lee of twice its height: no grains, no slide, plain jumps; the grains begin again where it ends | Wind, @terrain | OWN |
| O3 | R47-1-4: two pits of one module, a tooth row of two and a slit at the right wall; the wind decides which jump fits which | Teeth, @terrain | OWN |

#### 047·2 · Hold On

Why harder: Three identical edges, three gusts of one second, and the correct answer is wait, either, never wait. The low way looks like the coward's way and has the only hazard that moves.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | R47-2-1: the last module of each ledge starts a gust of one second over the whole room, once a life: against him on the first ledge, with him on the second, with him and only half a second on the third; nothing is drawn or heard before it blows | Gust1, Gust2, Gust3 | OWN |
| O2 | R47-2-3, -4: gaps of 96, 96 and 144 with a tooth strip of 48 under each of the first two; in still air a plain jump crosses 96 and never 144 | Teeth1, Teeth2, @terrain | OWN |
| O3 | R47-2-2: the low way: down the shaft, two tooth strips in still air; whoever lands on the clean ground east of the teeth starts a gust against him that rolls the ball at him; a stone in the way stops the ball and casts the one lee of the gust; two stairs lead back up to the door's ledge | Gust4, Ball, @terrain | OWN |

#### 047·3 · Hot Air

Why harder: Three columns of the same grains, one honest, one that falls, one that changes its mind on a clock he started himself. The bait ledge is the first thing the honest column hands him.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | R47-3-1: a column of rising grains lifts him at 1800 pt/s² to 300 pt/s; he steers out sideways at any height and bobs at its top | ColA | OWN |
| O2 | R47-3-2: the column over the bait gap presses down: a jump in it is 30 high and 52 long and the fall is a slam (cap 2000) onto the two teeth where it comes down; under its foot the air is still and the teeth are jumped from the right place | ColD, TeethD | OWN |
| O3 | R47-3-3: the last column does nothing until he is inside it for the first time; then it breathes, 1.5 s up and 1.0 s down, for ever in that life, over its own teeth: it is entered by a jump, a walker meets the teeth | ColB, TeethB | OWN |
| O4 | R47-3-5: the door at the top is entered on the ground only, from the step the column puts him on | @exit, @terrain | OWN |

#### 047·4 · Don't Stop

Why harder: Every lesson of the two stages before was 'stand and wait'. Here standing is the lever that moves the whole weather, and the first time it is pulled by accident. The grains show the turn as it happens, and both ways are open in every life.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | R47-4-1: whenever Nib is on the ground with neither Left nor Right pressed for 0.3 s, the wind turns round; every time, not once; a jump on the spot is standing too | Wind | OWN |
| O2 | R47-4-2: the lee of the one wall is on its downwind side and moves with every turn; the ball rolls with the wind where there is wind and rests in the lee or against the wall | Wind, Ball | OWN |
| O3 | R47-4-3, -4: a pit of 96 that a stand does not cross, a pit of 144 that needs the tailwind, a wall of 72 passed from the step, a niche over the door | @terrain | OWN |

#### 047·5 · Dust to Dust

Why harder: It is the first stage again with two clocks he started himself and cannot see: each front is released by his own place and meets him where his own speed takes him, and for 1.2 s takes away both his jump length and his eyes. The lee is the one honest shelter, and most players have stopped trusting shelters after the stage before.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | part A: R47-5-1: a steady tailwind over a room half as wide again: the 144 of the dip is jumped with it, or the dip is taken by its steps | Wind, DipTeeth, @terrain | OWN |
| O2 | part A: R47-5-2, -4: a wall of dust released by his place at 480 comes in at the far wall and crosses the room at 150 pt/s, 180 wide: inside it the wind is against him and the picture is hidden, only he is drawn; the lee of the wall holds against it too | Front1, Wind, @terrain | OWN |
| O3 | part B: R47-5-3: a second front, released at 1200, the same again | Front2 | OWN |
| O4 | part B: R47-5-5: a column lifts him to the door's ledge; inside a front he is pushed out of it unless he holds against the push, blind | ColC, Teeth, @exit | OWN |
| O5 | part B: R47-5-6: a death inside a band shows the room | Front1, Front2 | OWN |
<!-- generated:end mapping -->

## Solutions and wrong routes

<!-- generated:begin routes -->
#### 047·1 · Tailwind

Solution: `dir r · to 338 · jump 2 · dir 0 · grounded · dir r · to 452 · jump 8 · grounded · to 650 · jump 8 · grounded · to 706 · dir 0 · wait 3 · jump 10 · dir r · grounded · to 1040 · jump 2 · dir 0 · grounded · dir r · to 1130 · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| a running jump at the first pit | – |
| stands at the edge of the first pit and holds nothing | – |
| a running jump at the last pit, as at the teeth | – |
| a stand at the edge of the last pit | – |

#### 047·2 · Hold On

Solution: `dir r · to 318 · dir 0 · wait 72 · dir r · to 326 · jump 8 · grounded · to 566 · jump 8 · grounded · to 800 · jump 8 · grounded · to 1050 · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| jumps at the first edge into the gust | Gust1 |
| holds right while the first gust presses him back | Gust1 |
| holds his place through the third gust and jumps the 144 in still air: the ground, and the ball | Gust3, Gust4 |
| the low way, and on past the stone onto the resting ball | Gust4 |

#### 047·3 · Hot Air

Solution: `dir r · to 620 · jump 8 · grounded · to 812 · jump 8 · wait 13 · dir 0 · up 336 · dir l · to 820 · dir 0 · grounded · wait 64 · dir r · to 870 · dir 0 · up 90 · dir r · to 984 · dir 0 · grounded · to 1000 · jump 4 · grounded · dir r · to 1190 · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| the bait ledge, and a jump to the next one through the downdraft | – |
| walks into the last column | ColB |
| a jump into the last column, and no steering | ColB |
| into the last column too late in its breath | ColB |

#### 047·4 · Don't Stop

Solution: `dir r · to 270 · jump 8 · grounded · to 500 · jump 8 · grounded · dir 0 · wait 2 · jump 8 · dir r · grounded · to 900 · jump 8 · grounded · to 1190 · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| a standing jump at the first pit | – |
| stops in the lee behind the ball and holds nothing | – |
| stops before the last pit and jumps it against the turned wind | – |

#### 047·5 · Dust to Dust

Solution: `dir r · to 492 · grounded · dir 0 · wait 2 · jump 8 · dir r · grounded · to 850 · dir 0 · wait 440 · to 850 · dir r · wait 1 · jump 8 · grounded · dir 0 · wait 2 · jump 8 · dir r · grounded · dir r · to 1270 · jump 8 · grounded · to 1590 · stay 1590 160 · dir r · to 1656 · stay 1656 46 · dir r · to 1720 · grounded · to 1840 · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| stands at the dip's edge and holds nothing | – |
| lets go of the buttons over the dip | – |
| runs on and jumps the pit as the first front arrives | Front1 |
| over the dip and the pit before the dust, then stands blind and holds nothing | Front1 |
| rides the column into the second front without holding (falls back) | Front2 |
| leaves the column too low, onto the teeth | – |
<!-- generated:end routes -->

## Evidence (tests, device, validator)

<!-- generated:begin evidence -->
Test run: `tests/output/scope_batch.json` · 2026-12-25T15:18:45 · Godot 4.7.2-stable (official) · 1068 tests · 36250 checks · 0 failed · 1 skipped · 337.4 s · scope batch

Device replay: none found (`python3 tools/android/qa_app.py play A-B`).

Validator: 0 errors · 0 warnings · 3 info (report-only)

| Stage | Code | Severity | Message |
|---|---|---|---|
| l047_s03 | EXIT_UNREACHABLE | info | no static jump path to exit (1200.0, 48.0); dynamic: bot-verified (ColA, ColD, ColB: suite 19 plays the solution) |
| l047_s04 | EXIT_UNREACHABLE | info | no static jump path to exit (1200.0, 576.0); dynamic: bot-verified (Wind: suite 19 plays the solution) |
| l047_s05 | EXIT_UNREACHABLE | info | no static jump path to exit (1848.0, 384.0); dynamic: bot-verified (Wind, ColC, Front1, Front2: suite 19 plays the solution) |
<!-- generated:end evidence -->

## Feasibility probes (report only)

<!-- generated:begin feasibility -->
Report only (`tools/levels/feasibility_probe.gd`): after each step where Nib stands, *pause* = stop 2 s and finish the script, *run* = hold toward the exit. stuck = the scripted rest no longer clears (a timed-script desync or a softlock: a human checks which); blocked = alive at a wall (informational); bypass = a run-on clears while the skipped steps still held a jump / wait / aim.

| Stage | Probes | Pause: cleared / died / stuck | Run: died / blocked / cleared | Findings |
|---|---|---|---|---|

Not probed yet: 047
<!-- generated:end feasibility -->

## Decisions (hand-written)

<!-- Owner decisions and their dates; design reasoning the spec "decisions" lines do not carry. -->

## Handoff (hand-written)

<!-- Branch, last commit, what is next, what waits for the owner (Cmd+S, gates). -->

## Decisions (hand-written)

No design gate (owner, 2026-12-23). The owner approved the proposal as written on 2026-12-25; every open question was taken as the designer proposed
(grains drawn only while the wind blows; the turn on 0.3 s of still hands in 047·4; the blind band kept in 047·5; ground share 0.4; stage 1 at D6; the name
Dust Devil). The choices made while building are in each stage's "decisions" in the spec and in the proposal's §6 table (the stone of 047·2, the slam and
the teeth of 047·3, the ball against the wall in 047·4, the slower and narrower fronts and the still air over the column in 047·5, the dip's step).

## Handoff (hand-written)

[HANDOFF_BATCH_18.md](HANDOFF_BATCH_18.md).
