# Batch 15 · Level 045

One file per batch (Phase 4.2.1). Sections between `generated` markers are written by
`python3 tools/levels/batch_report.py <A-B> --doc docs/BATCH_15.md`: never edit them by hand. Edit the
spec (`tools/levels/batch*/lNNN.py`) or rerun the tests, then regenerate. `--check` fails when the
doc no longer matches the spec and the latest runs.

Rules live in one place and are linked, not repeated: [CLAUDE.md](../CLAUDE.md) (no cloud storage, git),
[LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md) (Reference-first, VTC, gates),
[templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

## Research notes (hand-written)

The reference was played by the **owner** on 2026-12-24 and recorded passively; cleared through the door, no stage with Skip.

| Level | Measured notes | Spec | Tests |
|---|---|---|---|
| 045 | [batch15_l45_measured.md](research/batch15_l45_measured.md) | **5 / 5, draft** | suites 18, 19, 27, 35, 56 |

Captures stay on the home Mac (`~/qaplay-runs/batch13/`), never in git or a cloud drive.

## Overview

<!-- generated:begin overview -->
| Level | Name | Reference | Goal |
|---|---|---|---|
| 045 | Out of Order | reference L45 | Something is broken here. It may be you. |

| Stage | Name | Tier | Par (s) | Deaths exp. | Bot clear (s) | Narrowest window (f) | R | A | Wrong routes |
|---|---|---|---|---|---|---|---|---|---|
| 045·1 | Stand-In | D7 | 26.0 | 12–25 | 19.80 | 9 | 4 | 4 | 7 |
| 045·2 | Change Places | D7 | 14.0 | 12–25 | 8.93 | 18 | 5 | 4 | 7 |
| 045·3 | Lights Out | D7 | 12.0 | 12–28 | 8.52 | 10 | 3 | 4 | 7 |
| 045·4 | Your Size | D7 | 23.0 | 15–30 | 17.60 | 9 | 4 | 5 | 7 |
| 045·5 | Dropped Frames | D7 | 20.0 | 20–45 | 15.45 | – | 4 | 5 | 7 |
<!-- generated:end overview -->

## Reference → ours (R/A mapping)

<!-- generated:begin mapping -->
#### 045·1 · Stand-In

Why harder: In the reference the relay is a walk: teeth and switch vanish when they are done, and the door only has to come back over one narrow pit. Here the teeth stay and pace, the pit grows, and at the end one pair of buttons moves two who run into each other's traps.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R45-1-1: the plain room; a pit opens in front of him and a row of teeth comes up behind it | Baton, Pit, @exit | RETAINED |
| R2 | R45-1-2: over the teeth he is thrown against the ceiling and hangs there; the buttons move the teeth | Baton | RETAINED |
| R3 | R45-1-3: a switch turns up where he began; what obeys hands the buttons to what it touches: teeth, switch, door | Baton | RETAINED |
| R4 | R45-1-5: the door on the switch brings him down, and it is still the door that obeys | Baton | RETAINED |
| A1 | A45-1-1: teeth that nobody leads go on by themselves, up and down between the wall and the pit (the reference takes them away): the switch has to get away from them, the door over them, twice | Baton | ADDED |
| A2 | A45-1-2: once he is down he obeys again as well, the other way round: the door and he run towards each other over the same pit, with one Jump for both | Baton | ADDED |
| A3 | A45-1-3: the edge of the pit breaks off behind whoever jumps from it: 48 wide for him, 72 for the teeth, 96 for all the others | EdgeL, EdgeR | ADDED |
| A4 | A45-1-4: teeth and door: the door breaks and that is the end (in the reference the teeth walk through it) | Baton | ADDED |

#### 045·2 · Change Places

Why harder: In the reference five lines in the floor change the places, always in the same order: it is learned by heart. Ours has no line. He does it himself with every jump and the door answers what stands behind him, so every life is another row of the same four things, and only who has understood the two rules can put it in order.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R45-2-7, -8: the plain room, Nib at the left, the door at the right; nothing can be seen before it comes, and every life begins like this | @terrain, @exit | RETAINED |
| R2 | R45-2-1, -2: he is suddenly where the door was and the door is where he came from. His speed goes on | Places | RETAINED |
| R3 | R45-2-1, -6: a danger stands where he arrives, in the direction he is running | MoreTeeth, Saw | RETAINED |
| R4 | R45-2-3, -4: teeth too high to jump over, and they come after him | Teeth, MoreTeeth | RETAINED |
| R5 | R45-2-5: right before the door places change once more, and the teeth stand where it stood | Places, Teeth | RETAINED |
| A1 | A45-2-1: no line in the floor does it, he does: Jump changes him with the next thing in front of him. It is the only way past the teeth, and it leaves them behind him | Places, Teeth | ADDED |
| A2 | A45-2-2: the door does not let him in with a danger behind his back, it changes places with that danger. The way out is to change places with the door, from the left or from the right | Places, MoreTeeth | ADDED |
| A3 | A45-2-3: when the way is free for the first time a saw rolls out of the wall behind him, twice as fast as the teeth | Saw | ADDED |
| A4 | A45-2-4: when it is free the second time the door changes with the farthest danger: all three stand between them, and he has to go through the row | Places | ADDED |

#### 045·3 · Lights Out

Why harder: In the reference the room is dark from the first step to the last and can only be learnt by heart, 16 deaths long; nothing in it moves. Ours can be looked at whenever he stands still, but the picture grows old as soon as he runs, every look brings the saws nearer, and the last picture is a lie that gives itself away.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R45-3-1: the plain room is shown until his first step, then only Nib and the door are left | Dark | RETAINED |
| R2 | R45-3-2: the flat floor of the picture is not there: a pit with teeth right of the start | @terrain, LongSlab | RETAINED |
| R3 | the way that leads to the left first, up over steps and along a roof with a gap in it | StepLow, StepHigh, RoadA, RoadB, TeethA, TeethB | RETAINED |
| A1 | whenever he stands still for 0.2 s the room can be seen again, and it is true; what moves in it moves only while he cannot see it: a belt that comes towards him | BeltA1, BeltA2, BeltA3 | ADDED |
| A2 | looking has a price: a wall of saws comes from the left, and only while it is light. The first look of a life is free | Saw1, Saw2, Saw3, Saw4, Saw5, Saw6 | ADDED |
| A3 | the second belt runs with him: his jumps are short on it | First1, First2, First3, First4, First5, BeltB1, BeltB2, BeltB3, BeltB4 | ADDED |
| A4 | before the door the light comes back although he runs, and it shows the plain floor of the beginning: the last pit is not in that picture | LastSlab | ADDED |

#### 045·4 · Your Size

Why harder: In the reference the shapes come at fixed places and he only has to know them. Here the shape is his own doing: every danger asks for one of the two, and the way he must go asks for the other.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R45-4-1, -2, -3: the plain room; the ceiling jumps up and has teeth, he is drawn out tall and needs the one gap in them | @terrain, First, Ceiling, TeethLeft, TeethRight | RETAINED |
| R2 | R45-4-4: flat and wide; the floor opens and only some of it is left | Second, Crack1, Crack2, Crack3, CrackTeeth1, CrackTeeth2, CrackTeeth3 | RETAINED |
| R3 | R45-4-5, -6: shut in between two walls, thin, and rows of discs with one gap come down | Curtain, Row1_1, Row1_2, Row1_3, Row1_4, Row1_5, Row1_6, Row1_7, Row1_8, Row1_9, Row1_10, Row1_11, Row1_12, Row1_13, Row1_14, Row1_15, Row1_16, Row1_17, Row1_18, Row1_19, Row2_1, Row2_2, Row2_3, Row2_4, Row2_5, Row2_6, Row2_7, Row2_8, Row2_9, Row2_10, Row2_11, Row2_12, Row2_13, Row2_14, Row2_15, Row2_16, Row2_17, Row2_18, Row2_19, Row3_1, Row3_2, Row3_3, Row3_4, Row3_5, Row3_6, Row3_7, Row3_8, Row3_9, Row3_10, Row3_11, Row3_12, Row3_13, Row3_14, Row3_15, Row3_16, Row3_17, Row3_18, Row3_19 | RETAINED |
| R4 | R45-4-7, -8: small, through a slit to the door, and claws grow out of the floor behind him | Slit, Claw1, Claw2, Claw3, Claw4, Claw5, Claw6, Claw7, Claw8, Claw9, Claw10, Claw11 | RETAINED |
| A1 | A45-4-1: nobody changes his shape for him: to the left he is tall and thin, to the right flat and wide, and he keeps the shape of his last step | Size | ADDED |
| A2 | A45-4-2: the ceiling comes down, and there are two ways out: tall under the gap over the corner he came from, or flat in the low place on the right | SlabLeft, SlabRight, PitLid, SlabGone | ADDED |
| A3 | A45-4-3: three rows, and the way between their gaps goes over holes: to the right he lies across them, to the left he is thin and has to jump | Row3_1, Row3_2, Row3_3, Row3_4, Row3_5, Row3_6, Row3_7, Row3_8, Row3_9, Row3_10, Row3_11, Row3_12, Row3_13, Row3_14, Row3_15, Row3_16, Row3_17, Row3_18, Row3_19 | ADDED |
| A4 | A45-4-4: the floor under the door goes up, and the door can only be reached from behind: under it flat, back over it tall | Step, Exit | ADDED |
| A5 | A45-4-5: a saw goes to and fro at the height of a tall man's chest, over the last few steps: lie down in front of the door, let it pass, get up behind it | Guard | ADDED |

#### 045·5 · Dropped Frames

Why harder: In the reference things jump by the clock and none of it was seen to kill: its owner cleared it in the second life. Ours makes the fault his own doing: every press is a step for him and a second for everything else, so steering has a price, and the button that does nothing in the air becomes the best one he has.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R45-5-1: a tall open room, a small ledge high up, the door low at the other side on a pillar; he hardly weighs anything, Jump does nothing in the air | Light, Exit, @terrain | RETAINED |
| R2 | R45-5-2, -3: a row of round things rises through the whole room and stands somewhere else all of a sudden | First | RETAINED |
| R3 | R45-5-4: a single one comes across, and it too stands somewhere else all of a sudden | FromRight | RETAINED |
| R4 | R45-5-5: the door and its pillar are suddenly somewhere else, and back again; who comes down beside it dies | Hop, @exit | RETAINED |
| A1 | A45-5-1: the game does not skip by the clock but whenever he presses a button: everything except him is a second further on, the door at its next place. The first row goes past through its gap, or a press takes it over him | First, Hop | ADDED |
| A2 | A45-5-2: a wall of two rows is thicker than one second: a press leaves him in it. It has two gaps, and every press on the way there brings it a second nearer | WallA, WallB | ADDED |
| A3 | A45-5-3: one from each side, always as high as he is, so there is no sinking out of their way: a press each, or one for both in the middle | FromLeft, FromRight | ADDED |
| A4 | A45-5-4, out of stage 4 for three seconds: he is twice his size, just as a row without a gap comes from above: the press has to be later than the others | Deep, Big, Fourth | ADDED |
| A5 | A45-5-5: the last wall has its gaps over two of the door's places, and while he waits in one two more come that ask for a press. The door goes on with every one of them: count, or put it right with quick presses | LastA, LastB, Late, Later | ADDED |
<!-- generated:end mapping -->

## Solutions and wrong routes

<!-- generated:begin routes -->
#### 045·1 · Stand-In

Solution: `dir r · to 512 · jump 6 · to 726 · jump 6 · wait 20 · press 0 · wait 40 · press l · led 620 · jump 6 · led 252 · jump 6 · led 168 · press 0 · wait 20 · press r · wait 6 · led 518 · jump 6 · led 990 · press 0 · wait 10 · press l · led 660 · press 0 · wait 190 · press l · led 612 · jump 6 · led 340 · jump 6 · led 144 · press 0 · grounded 200 · wait 55 · press r · to 610 · jump 6 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| run right | Pit |
| stop short of the teeth | Baton |
| the way of the reference: the teeth to the switch, then to the right | EdgeL |
| the teeth to the door, it is so near | Baton |
| the teeth into the pit | Baton |
| the door back to the switch without looking | EdgeR |
| fetch him with the door, as in the reference | EdgeR |

#### 045·2 · Change Places

Solution: `to 460 · jump 6 · to 680 · dir 0 · wait 12 · jump 6 · wait 20 · dir l · traded · wait 3 · dir 0 · wait 14 · dir r · jump 6 · dir 0 · wait 16 · dir l · traded · wait 3 · dir 0 · wait 14 · dir r · jump 6 · dir 0 · wait 16 · dir l · traded · wait 3 · dir 0 · wait 14 · jump 6 · grounded · wait 4 · jump 6 · grounded · wait 4 · jump 6 · grounded · wait 4 · jump 6 · grounded · wait 4 · dir r · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| run to the door | Teeth |
| past the teeth and on to the door | Teeth, Places |
| in the door's place he runs on | MoreTeeth, Places |
| the way that clears the reference: stop there, turn, walk back to the door | MoreTeeth, Places |
| free for the first time, and he stands and looks | Saw |
| the second time the door goes he runs on | Saw |
| the last time the door goes he runs on | Saw, Places |

#### 045·3 · Lights Out

Solution: `to 236 · dir 0 · wait 57 · dir r · wait 69 · jump 3 · grounded · dir 0 · wait 57 · dir r · wait 5 · jump 3 · grounded · dir 0 · wait 57 · dir r · wait 17 · jump 3 · grounded · wait 9 · jump 3 · grounded · dir 0 · wait 50 · dir r · to 1080 · jump 3 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| trust the first picture: hold right | LongSlab |
| look for as long as he likes | Saw5 |
| the way of the reference, blind: left, up the steps, then hold right | RoadA, TeethA |
| off the first belt too late | LongSlab |
| the second belt with the timing of the first: one jump and on | BeltB1 |
| trust the light that comes by itself | LastSlab |
| three long looks on the way | Saw5 |

#### 045·4 · Your Size

Solution: `dir r · wait 200 · to 842 · dir l · wait 5 · dir 0 · wait 96 · to 798 · jump 13 · to 716 · dir 0 · grounded · wait 82 · to 932 · wait 8 · dir l · wait 5 · dir 0 · wait 95 · dir r · to 1185 · wait 20 · dir l · wait 5 · dir 0 · wait 130 · dir l · jump 13 · to 1084 · dir r · wait 4 · dir 0 · wait 95 · dir l · clear 120`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| over the low place and on | SlabRight |
| tall in the open | SlabRight |
| lie flat under the first row | Second |
| reference: walk from one gap to the next | Second |
| stay where the first gap was | Second |
| rest after the third row | Claw10 |
| walk straight to the door | Guard |

#### 045·5 · Dropped Frames

Solution: `dir r · to 650 · dir 0 · close First -52 · dir r · to 938 · dir 0 · close FromRight 90 · jump 3 · close FromLeft 90 · jump 3 · close Fourth 80 · jump 3 · close Fourth -80 · dir l · to 888 · dir 0 · close Late 90 · jump 3 · close Later 90 · jump 3 · clear 400`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| straight to the far wall and down along it, as in the reference | First |
| a press for the wall, as for the first row | First, WallA |
| through the wall and then no press at all | WallA, FromRight |
| the big one presses as early as the small one | Big, Fourth |
| stay where the first wall was open | LastA |
| hang over the door and touch nothing | Late |
| a press too many in front of the door | Late, Later |
<!-- generated:end routes -->

## Evidence (tests, device, validator)

<!-- generated:begin evidence -->
Test run: `tests/output/scope_batch.json` · 2026-12-24T20:44:28 · Godot 4.7.2-stable (official) · 952 tests · 34335 checks · 0 failed · 1 skipped · 270.3 s · scope batch

Device replay (state-based, `qa_app.py play`): 5/5 stages cleared first try, 0 time stretch, avg FPS 58.9–59.5 (device_play_43-45.json)

Validator: 0 errors · 0 warnings · 1 info (report-only)

| Stage | Code | Severity | Message |
|---|---|---|---|
| l045_s05 | EXIT_UNREACHABLE | info | no static jump path to exit (864.0, 552.0); dynamic: bot-verified (Light, First, WallA, WallB, FromLeft, FromRight, Deep, Fourth, LastA, LastB, Late, Later, Hop: suite 19 plays the solution) |
<!-- generated:end evidence -->

## Feasibility probes (report only)

<!-- generated:begin feasibility -->
Report only (`tools/levels/feasibility_probe.gd`): after each step where Nib stands, *pause* = stop 2 s and finish the script, *run* = hold toward the exit. stuck = the scripted rest no longer clears (a timed-script desync or a softlock: a human checks which); blocked = alive at a wall (informational); bypass = a run-on clears while the skipped steps still held a jump / wait / aim.

| Stage | Probes | Pause: cleared / died / stuck | Run: died / blocked / cleared | Findings |
|---|---|---|---|---|

Not probed yet: 045
<!-- generated:end feasibility -->

## Decisions (hand-written)

No design gate from Level 033 on (owner, 2026-12-23). The choices made without asking are in [HANDOFF_BATCH_15.md](HANDOFF_BATCH_15.md) and in the "decisions" of each stage.

## Handoff (hand-written)

[HANDOFF_BATCH_15.md](HANDOFF_BATCH_15.md).
