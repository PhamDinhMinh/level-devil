# Batch 07 · Levels 031–031

One file per batch (Phase 4.2.1). Sections between `generated` markers are written by
`python3 tools/levels/batch_report.py <A-B> --doc docs/BATCH_07.md`: never edit them by hand. Edit the
spec (`tools/levels/batch*/l07N.py`) or rerun the tests, then regenerate. `--check` fails when the
doc no longer matches the spec and the latest runs.

Rules live in one place and are linked, not repeated: [CLAUDE.md](../CLAUDE.md) (no cloud storage, git),
[LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md) (Reference-first, VTC, gates),
[templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

## Research notes (hand-written)

| Level | Played (who cleared) | Deaths | Video | Measured notes | Spec | Engine | Tests |
|---|---|---|---|---|---|---|---|
| 031 | S1–S5 **owner**, recorded passively (2026-12-23) | 31 | office Mac only | [batch07_l31_measured.md](research/batch07_l31_measured.md) | **draft, 5 / 5** | `BallRing`, `OrbitRing`, `RotatingBody.tilt` | suites 18, 19, 22, 27, 41 |

Design and choices: [BATCH_07_DESIGN_GATE_REPORT.md](BATCH_07_DESIGN_GATE_REPORT.md). State: [HANDOFF_BATCH_07.md](HANDOFF_BATCH_07.md).
Captures stay on the office Mac (`~/qaplay-runs/batch07/`), never in git or a cloud drive.

## Overview

<!-- generated:begin overview -->
| Level | Name | Reference | Goal |
|---|---|---|---|
| 031 | Round and Round | reference L31 | Balls that go round, always the same way, always at the same speed. Until he takes one step too many. |

| Stage | Name | Tier | Par (s) | Deaths exp. | Bot clear (s) | Narrowest window (f) | R | A | Wrong routes |
|---|---|---|---|---|---|---|---|---|---|
| 031·1 | Three Storeys | D6 | 16.0 | 10–30 | 14.83 | 6 | 5 | 2 | 3 |
| 031·2 | Inside | D6 | 17.0 | 8–25 | 14.57 | 17 | 6 | 2 | 4 |
| 031·3 | The Door Goes Too | D6 | 14.0 | 6–20 | 10.40 | 15 | 6 | 2 | 3 |
| 031·4 | Let Them Fall | D6 | 14.0 | 6–20 | 11.90 | 10 | 6 | 2 | 3 |
| 031·5 | Moon | D6 | 16.0 | 8–25 | 12.55 | – | 6 | 2 | 3 |
<!-- generated:end overview -->

## Reference → ours (R/A mapping)

<!-- generated:begin mapping -->
#### 031·1 · Three Storeys

Why harder: In the reference a plain run over the last stretch outruns the two balls at every moment of the wheel (24 of 24 tried); in ours it lives at 11 of 24, and there is a way at every one.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R31-1-1, -6, -8: eight balls on one circle, through all three storeys, always 30° a second; they kill by touch | Wheel | RETAINED |
| R2 | R31-1-2: on the middle floor two of them step inward, half-way to the centre | Wheel | RETAINED |
| R3 | R31-1-3: on the ground the wheel turns round: the balls come at him again | Wheel | RETAINED |
| R4 | R31-1-4: past the middle of the ground it races, more than twice as fast, and the two balls swing far out, as far as the door | Wheel | RETAINED |
| R5 | R31-1-5, -7: each change works once in a life, and every life starts from nothing | Wheel | RETAINED |
| A1 | A31-1-1: the place where he lands on the ground grows teeth: he cannot stand there and study the wheel | Landing | ADDED |
| A2 | A31-1-2: a moment after it has begun to race the wheel turns round once more, and two more balls swing out: the one he has just let by comes back | Wheel | ADDED |

#### 031·2 · Inside

Why harder: The reference makes him jump inside the moving ring once, near the end, and leaves him the same room all the way; ours asks for the jump at once, and the room gets smaller.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R31-2-1: a slow ring of eight balls bars the shelf; he has to walk in through a gap | Ring | RETAINED |
| R2 | R31-2-2: as soon as he is near its middle it shuts round him and spins nine times as fast | Ring | RETAINED |
| R3 | R31-2-3, -4, -5: then it travels, by the clock and not by him: along the shelf, a rest, down the shaft, along the ground to the door | Ring | RETAINED |
| R4 | R31-2-6: a block comes up out of the ground in the middle of the last leg | Block | RETAINED |
| R5 | R31-2-7, -8: the balls pass through shelf, walls, steps and block, and kill | Ring | RETAINED |
| R6 | R31-2-9, -10: after a death the leg that has begun runs on, no new one begins; every life starts from nothing | Ring | RETAINED |
| A1 | A31-2-1: a block comes up on the shelf too, on the ring's very first leg | ShelfBlock | ADDED |
| A2 | A31-2-2: after the block on the ground the ring shrinks once more: less room for the last stretch | Ring | ADDED |

#### 031·3 · The Door Goes Too

Why harder: In the reference the door comes round for ever and he may wait beside its way for as long as he likes; ours turns back over his head, and beside its way there are teeth.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R31-3-1, -5: an inner ring of eight balls turns through the floor, 30° a second, and never changes | Inner | RETAINED |
| R2 | R31-3-2: an outer ring of four turns the other way | Outer | RETAINED |
| R3 | R31-3-3: when he is past the middle the door leaves its place and rides on a circle of its own, over the top to the other side | Ride, Exit | RETAINED |
| R4 | R31-3-4: at the same moment the outer ring grows onto the door's circle and gets faster | Outer | RETAINED |
| R5 | R31-3-7, -8: he gets into the door only where it comes through the floor, standing there | Ride, Exit | RETAINED |
| R6 | R31-3-6, -9, -10: the balls kill; the line works once in a life; every life starts from nothing | Inner, Outer | RETAINED |
| A1 | A31-3-1: the first time the door comes down to him it stops over his head and turns round, and the outer ring with it: it goes back over the top to the side it came from | Ride, Outer | ADDED |
| A2 | A31-3-2: outside the rings, where the reference lets him wait in peace, teeth come up under a Nib who stands still | EdgeLeft, EdgeRight | ADDED |

#### 031·4 · Let Them Fall

Why harder: In the reference nothing on the islands is in a hurry: he may stand on the middle one and wait for a good moment for the second button. Ours sinks, and what lay still behind him rolls.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R31-4-1, -2: two wheels of six balls turn through the thin line, two groups of three with a hole between them, by the clock only | WheelNear, WheelFar | RETAINED |
| R2 | R31-4-3, -10: the way down is the slot at the far wall, and he must steer back in the air: under the islands there is nothing | @terrain | RETAINED |
| R3 | R31-4-4, -5: the first button lets the wheel over him go: all six fall straight down from where they are; those that meet floor lie there | Button1, WheelFar | RETAINED |
| R4 | R31-4-6: the second button does the same with the other wheel | Button2, WheelNear | RETAINED |
| R5 | R31-4-7: and closes the last gap in front of the door | Ledge | RETAINED |
| R6 | R31-4-8, -9: and pushes a slanted roof out of the wall: what falls on it rolls down behind him | Roof, WheelNear | RETAINED |
| A1 | A31-4-1: the balls that lie on the first island do not stay there: a second later they roll after him | WheelFar | ADDED |
| A2 | A31-4-2: the island in the middle goes down half a second after he has landed on it | Middle | ADDED |

#### 031·5 · Moon

Why harder: With the reference's spacing one press at the right moment, held to the end, gets him to the door (5 of 36 moments tried); in ours no single press does.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R31-5-1, -2: his first press binds him to a ring that was not there; from then on he circles round it, always at one speed | Moon | RETAINED |
| R2 | R31-5-3, -4: Left and Right slide the ring, and him with it; Jump does nothing | Moon | RETAINED |
| R3 | R31-5-5: half-way the circling turns round, once, without a sign | Moon | RETAINED |
| R4 | R31-5-6: balls on the ring's own line: he crosses it twice in every turn | Ball1, Ball2, Ball3, Ball4, Ball5 | RETAINED |
| R5 | R31-5-7: two more rows above and below, only a frame | Top1, Top2, Top3, Top4, Top5, Top6, Top7, Top8, Top9, Low1, Low2, Low3, Low4, Low5, Low6, Low7, Low8, Low9 | RETAINED |
| R6 | R31-5-8, -9: he gets into the door in flight; every life starts from nothing | @exit, Moon | RETAINED |
| A1 | A31-5-1: the circling turns round a second time, just before the door | Moon | ADDED |
| A2 | A31-5-2: one ball slides to and fro in its gap, so that crossing depends on the time as well as on the place | Ball4 | ADDED |
<!-- generated:end mapping -->

## Solutions and wrong routes

<!-- generated:begin routes -->
#### 031·1 · Three Storeys

Solution: `wait 6 · to 772 · jump 2 · grounded · to 620 · jump 2 · grounded · to 112 · dir r · to 410 · jump 2 · grounded · to 708 · dir 0 · wait 46 · to 936 · jump 2 · grounded · to 1184 · dir l · wait 20 · grounded · to 1012 · dir 0 · wait 50 · to 760 · jump 2 · grounded · to 624 · jump 2 · grounded · dir l · clear 300`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Left | – |
| stand where he lands | Landing |
| walk on along the ground | Wheel |

#### 031·2 · Inside

Solution: `dir l · wait 10 · to 128 · dir 0 · wait 19 · to 302 · dir 0 · wait 9 · to 374 · dir 0 · wait 29 · to 402 · dir 0 · wait 29 · to 698 · jump 2 · grounded · to 917 · dir 0 · wait 27 · to 1042 · dir 0 · wait 89 · to 1178 · to 1130 · to 1156 · dir 0 · wait 87 · to 1122 · to 1180 · to 968 · dir 0 · wait 5 · to 700 · jump 2 · grounded · dir l · clear 300`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Right | – |
| stand still inside | Ring |
| run on ahead of it | Ring |
| forget the block on the ground | Block |

#### 031·3 · The Door Goes Too

Solution: `dir 0 · wait 28 · to 1028 · jump 2 · grounded · to 904 · dir 0 · wait 26 · to 790 · jump 2 · grounded · to 636 · dir 0 · wait 34 · to 430 · jump 2 · grounded · to 356 · dir 0 · wait 278 · to 232 · dir 0 · clear 300`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Left | – |
| wait outside the rings | EdgeLeft |
| wait in the middle | – |

#### 031·4 · Let Them Fall

Solution: `wait 98 · to 238 · dir 0 · wait 12 · to 604 · dir 0 · wait 10 · to 1180 · dir l · wait 12 · grounded · to 870 · dir 0 · wait 44 · to 830 · jump 2 · grounded · to 646 · jump 2 · grounded · to 436 · dir 0 · wait 20 · dir l · clear 300`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Right | – |
| stay on the island in the middle | Middle |
| stay under the first wheel | Button1 |

#### 031·5 · Moon

Solution: `dir l · wait 18 · dir 0 · wait 6 · dir r · wait 72 · dir 0 · wait 36 · dir r · wait 144 · dir l · wait 12 · dir 0 · wait 78 · dir r · wait 228 · dir l · wait 102 · dir r · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Right | Moon |
| wait, then hold Right | Moon |
| hold Left | Moon |
<!-- generated:end routes -->

## Evidence (tests, device, validator)

<!-- generated:begin evidence -->
Test run: `tests/output/scope_batch.json` · 2026-12-23T16:04:53 · Godot 4.7.2-stable (official) · 657 tests · 22915 checks · 0 failed · 1 skipped · 443.7 s · scope batch

Device replay: none found (`python3 tools/android/qa_app.py play A-B`).

Validator: 0 errors · 0 warnings · 1 info (report-only)

| Stage | Code | Severity | Message |
|---|---|---|---|
| l031_s05 | EXIT_UNREACHABLE | info | no static jump path to exit (1176.0, 336.0); dynamic: bot-verified (Moon: suite 19 plays the solution) |
<!-- generated:end evidence -->

## Feasibility probes (report only)

<!-- generated:begin feasibility -->
Report only (`tools/levels/feasibility_probe.gd`): after each step where Nib stands, *pause* = stop 2 s and finish the script, *run* = hold toward the exit. stuck = the scripted rest no longer clears (a timed-script desync or a softlock: a human checks which); blocked = alive at a wall (informational); bypass = a run-on clears while the skipped steps still held a jump / wait / aim.

| Stage | Probes | Pause: cleared / died / stuck | Run: died / blocked / cleared | Findings |
|---|---|---|---|---|
| 031·1 | 17 | 0 / 17 / 0 | 14 / 3 / 0 | – |
| 031·2 | 16 | 1 / 15 / 0 | 16 / 0 / 0 | – |
| 031·3 | 10 | 0 / 10 / 0 | 10 / 0 / 0 | – |
| 031·4 | 11 | 2 / 9 / 0 | 8 / 1 / 2 | BYPASS run-on after step 19 'grounded' clears; skipped: wait 20<br>BYPASS run-on after step 20 'to 436' clears; skipped: wait 20 |
| 031·5 | 1 | 1 / 0 / 0 | 1 / 0 / 0 | – |
<!-- generated:end feasibility -->

## Decisions (hand-written)

<!-- Owner decisions and their dates; design reasoning the spec "decisions" lines do not carry. -->

## Handoff (hand-written)

<!-- Branch, last commit, what is next, what waits for the owner (Cmd+S, gates). -->
