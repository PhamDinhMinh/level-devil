# Batch 11 · Level 041

One file per batch (Phase 4.2.1). Sections between `generated` markers are written by
`python3 tools/levels/batch_report.py <A-B> --doc docs/BATCH_11.md`: never edit them by hand. Edit the
spec (`tools/levels/batch*/lNNN.py`) or rerun the tests, then regenerate. `--check` fails when the
doc no longer matches the spec and the latest runs.

Rules live in one place and are linked, not repeated: [CLAUDE.md](../CLAUDE.md) (no cloud storage, git),
[LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md) (Reference-first, VTC, gates),
[templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

## Research notes (hand-written)

The reference was played by the **owner** on 2026-12-24 and recorded passively; cleared through the door, no stage with Skip.

| Level | Measured notes | Spec | Tests |
|---|---|---|---|
| 041 | [batch11_l41_measured.md](research/batch11_l41_measured.md) | **5 / 5, draft** | suites 18, 19, 27, 35, 52 |

Captures stay on the home Mac (`~/qaplay-runs/batch11/`), never in git or a cloud drive.

## Overview

<!-- generated:begin overview -->
| Level | Name | Reference | Goal |
|---|---|---|---|
| 041 | No Brakes | reference L41 | He runs. You have one button. |

| Stage | Name | Tier | Par (s) | Deaths exp. | Bot clear (s) | Narrowest window (f) | R | A | Wrong routes |
|---|---|---|---|---|---|---|---|---|---|
| 041·1 | Here Comes the Road | D7 | 19.0 | 8–20 | 17.98 | – | 9 | 2 | 7 |
| 041·2 | Upside, Downside | D7 | 19.0 | 6–18 | 18.17 | – | 10 | 2 | 5 |
| 041·3 | Turn! Turn! | D7 | 22.0 | 10–25 | 17.77 | 9 | 8 | 2 | 9 |
| 041·4 | Both Sides of It | D7 | 17.0 | 8–20 | 15.88 | 13 | 8 | 2 | 9 |
| 041·5 | Seven Runs | D7 | 26.0 | 20–45 | 25.10 | 7 | 8 | 2 | 10 |
<!-- generated:end overview -->

## Reference → ours (R/A mapping)

<!-- generated:begin mapping -->
#### 041·1 · Here Comes the Road

Why harder: In the reference the last three seconds are quiet and the door may be believed. Ours sends a false one first and brings the claws nearer half-way.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R41-1-1, -2: nothing happens before the first button; then he runs on the spot, the world comes to him, and only Jump does anything | Runner, Start | RETAINED |
| R2 | R41-1-4, -11: an honest block, 450 pt/s. Blocks do not kill, they shove him back, and lost ground stays lost | Block1 | RETAINED |
| R3 | R41-1-5: the same block, but it lifts just before him: who jumps hits it | Block2 | RETAINED |
| R4 | R41-1-6: this one lifts early and comes down again before him: now he has to jump | Block3 | RETAINED |
| R5 | R41-1-7: the teeth suddenly go faster | Teeth | RETAINED |
| R6 | R41-1-8: the half saw stops in front of him for 0.58 s and then comes on | Saw | RETAINED |
| R7 | R41-1-9: the tooth goes by at double speed and comes back from behind | Tooth | RETAINED |
| R8 | R41-1-10: the door comes on the road, and a block grows under it at the last moment | DoorBlock, Exit | RETAINED |
| R9 | R41-1-12: claws wait behind him | Claws | RETAINED |
| A1 | A41-1-1: two seconds before the door another one comes that looks the same: it kills. Over it, and into the next | FalseDoor, FalseCart | ADDED |
| A2 | A41-1-2: half-way the claws take a step of 40 pt towards him: a mistake costs more from then on | Claws | ADDED |

#### 041·2 · Upside, Downside

Why harder: In the reference the three seconds after the twelfth block are a rest and the ceiling is safe to the end. Ours uses the rest to turn the lesson of the twelfth round, and takes the ceiling away for a moment.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R41-2-1, -2, -3: the first Jump is only a small hop and starts a film that never changes; he runs on the spot and everything comes at 750 pt/s, once a second | Runner, Start | RETAINED |
| R2 | R41-2-4: Jump turns gravity over | Runner | RETAINED |
| R3 | R41-2-5: blocks from the floor and from the ceiling in turn; they shove him back and do not kill | Block1, Block2, Block3, Block4, Block5 | RETAINED |
| R4 | R41-2-7: the sixth comes on the ceiling and slides down to the floor: stay where you are | Block6 | RETAINED |
| R5 | R41-2-6: claws behind him | Claws | RETAINED |
| R6 | the next ones are twice as high | Block7, Block8, Block9, Block10, Block11 | RETAINED |
| R7 | R41-2-8: the twelfth goes down to the floor and up again: turn as usual, do not believe it | Block12 | RETAINED |
| R8 | R41-2-9: the fifteenth grows a second block on the ceiling, a ghost: he goes through it | Block15, Ghost | RETAINED |
| R9 | R41-2-10, -12: the door comes on the floor and turns over to the ceiling half-way | Exit | RETAINED |
| R10 | R41-2-11: a claw wheel comes out from behind along the floor | Wheel | RETAINED |
| A1 | A41-2-1: in the pause a fourteenth: it does what the twelfth did, but it stays down | Block14 | ADDED |
| A2 | A41-2-2: between the ghost and the door teeth hang from the ceiling: down once more, and up again before the wheel is there | Hanging | ADDED |

#### 041·3 · Turn! Turn!

Why harder: In the reference nothing happens any more once the teeth have gone back, and the last run is a straight one. Ours takes the resting place away and asks for two turns with the saw behind him.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R41-3-1, -2, -3: he runs by himself and never stops except at a wall; Jump turns him round, there is no jumping | Runner | RETAINED |
| R2 | R41-3-4: just before the door teeth come up, and one more cell towards him every quarter of a second | Line1, Near1, Near2, Near3, Near4, Near5, Near6 | RETAINED |
| R3 | R41-3-5: at the other end a switch comes out: a trap. Who steps on it has teeth from the whole ceiling | BadSwitch, Ceiling, Slab, Over | RETAINED |
| R4 | R41-3-6: then teeth from both ends, one cell a second, until only two cells in the middle are free | Left1, Left2, Left3, Left4, Left5, Right1, Right2, Right3, Right4, Right5 | RETAINED |
| R5 | R41-3-8: the next time he gets near it the door slides into the wall and comes out at the other end | DoorLine, Exit | RETAINED |
| R6 | R41-3-9: on the way there teeth come out of that end and do not stop | Line2, Far1, Far2, Far3, Far4, Far5, Far6, Far7, Far8, Far9, Far10, Far11 | RETAINED |
| R7 | R41-3-10: this time the switch at the end is the way out: all teeth are gone | GoodSwitch, Pressed | RETAINED |
| R8 | R41-3-11: a half saw comes up behind him, a little faster than he is | Saw | RETAINED |
| A1 | A41-3-1: when the teeth have gone back, the middle, which was the only safe place, is the only dangerous one | Middle | ADDED |
| A2 | A41-3-2: on the last run teeth come up once more before the door and go again: turn away from them, towards the saw, and back | Line3, Last | ADDED |

#### 041·4 · Both Sides of It

Why harder: In the reference the fourth run is over once the saws are past, and the door stays on its side. Ours has one more pair of teeth and a door that has learnt his trick.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R41-4-1, -2: Left or Right sets him off; he runs to and fro by himself and turns near the walls | Runner | RETAINED |
| R2 | R41-4-3: Jump puts him on the other side of the slab | Runner, @terrain | RETAINED |
| R3 | R41-4-4: first run, one tooth on top | One | RETAINED |
| R4 | R41-4-5, -6: everything changes whenever he turns; second run, top, underneath, top | Turn1, Two1, Two2, Two3 | RETAINED |
| R5 | R41-4-7, -8: third run, the same places with more teeth, and the last ones change sides just before he is there | Turn2, Three1, Three2, Change, Three3, Three4 | RETAINED |
| R6 | R41-4-9, -10, -11: fourth run, two saws come towards him, one on top, one underneath 240 pt behind it, and suddenly speed up | Turn3, Saw1, Saw2 | RETAINED |
| R7 | R41-4-12, -13, -14: fifth run, the door rises and runs away from him, slower than he is | Turn4, Exit | RETAINED |
| R8 | R41-4-15: a third saw sweeps the slab at the end | Fetch1, Fetch2 | RETAINED |
| A1 | A41-4-1: past the saws the side that saved him has teeth: down once more | Late, Four | ADDED |
| A2 | A41-4-2: a tooth underneath keeps him on top while the door runs; then the door changes sides itself, and he has to follow it | Under, Exit | ADDED |

#### 041·5 · Seven Runs

Why harder: In the reference the first run is over with one jump and the flight over the wheel ends in peace. Ours has a tooth that bites after him and one more where he comes down.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R41-5-1, -2, -3: he runs by himself and the walls turn him round; Left and Right do nothing | Runner | RETAINED |
| R2 | R41-5-5, -6: one tooth; every set goes away just before the wall | Run1, Tooth1, End1 | RETAINED |
| R3 | R41-5-7, -8: two teeth, and the second slips 48 pt away just when he wants to jump it | Run2, Tooth2a, Tooth2b, End2 | RETAINED |
| R4 | R41-5-9, -10: two teeth, and the second rushes at him | Run3, Tooth3a, Tooth3b, End3 | RETAINED |
| R5 | R41-5-11, -12: three half saws, and the middle one leaps into the air: run under it, do not jump | Run4, Saw1, Saw2, Saw3, End4 | RETAINED |
| R6 | R41-5-4, -13: three blocks with teeth between them; a block stops him, he runs on the spot | Run5, Block1, Block2, Block3, Gap1, Gap2, End5 | RETAINED |
| R7 | R41-5-14, -15, -16: a spring board, and a claw wheel behind it, far too big for a jump: the board throws him over | Run6, Board1, Rise, Wheel, End6 | RETAINED |
| R8 | R41-5-17, -18, -19: at last the door, with a board in front and teeth behind: this board throws him too far, he has to jump over it | Run7, Exit, Near, Board2, Behind | RETAINED |
| A1 | A41-5-1: the first tooth does not stay behind: once he is over it, it comes after him, faster than he is | Tooth1 | ADDED |
| A2 | A41-5-2: where the board throws him down a tooth comes up while he is in the air | Fly, Landing | ADDED |
<!-- generated:end mapping -->

## Solutions and wrong routes

<!-- generated:begin routes -->
#### 041·1 · Here Comes the Road

Solution: `jump 3 · wait 137 · jump 3 · wait 247 · jump 3 · wait 85 · jump 3 · wait 162 · jump 3 · wait 83 · jump 3 · wait 100 · jump 3 · wait 97 · jump 3 · wait 106 · jump 3 · clear 100`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| jump at every block | Block2 |
| no button after the second block | Block3 |
| late for the teeth | Teeth |
| jump when the saw stops | Saw |
| forget the tooth | Tooth |
| wait for the door | FalseDoor |
| over the first door and wait for the second | DoorBlock |

#### 041·2 · Upside, Downside

Solution: `jump 3 · wait 73 · jump 3 · wait 55 · jump 3 · wait 57 · jump 3 · wait 57 · jump 3 · wait 57 · jump 3 · wait 177 · jump 3 · wait 57 · jump 3 · wait 57 · jump 3 · wait 57 · jump 3 · wait 57 · jump 3 · wait 105 · jump 3 · wait 115 · jump 3 · wait 49 · jump 3 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| keep the beat | Block6, Block7 |
| believe the twelfth | Block12 |
| the fourteenth goes up again too | Block14 |
| stay up for the door | Hanging |
| meet the door on the floor | Wheel |

#### 041·3 · Turn! Turn!

Solution: `jump 3 · to 528 · jump 3 · to 886 · jump 3 · to 655 · jump 3 · to 690 · jump 3 · to 655 · jump 3 · to 690 · jump 3 · to 655 · jump 3 · to 690 · jump 3 · to 655 · jump 3 · to 690 · jump 3 · to 655 · jump 3 · to 690 · jump 3 · to 655 · jump 3 · to 690 · jump 3 · to 655 · jump 3 · to 690 · jump 3 · to 655 · jump 3 · to 690 · jump 3 · to 655 · jump 3 · to 690 · jump 3 · to 655 · jump 3 · to 690 · jump 3 · to 655 · jump 3 · to 690 · jump 3 · to 655 · jump 3 · to 690 · jump 3 · to 655 · jump 3 · to 900 · jump 3 · to 430 · jump 3 · to 769 · jump 3 · to 378 · jump 3 · to 720 · jump 3 · to 670 · jump 3 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| run for the door | Near2 |
| back to the switch | Ceiling |
| round again too early | Near6 |
| stop turning in the middle | Left5, Right5 |
| stay in the middle | Middle |
| after the door | Far2 |
| away from the teeth and round again | Far5 |
| straight to the door | Last |
| wait for the last teeth too long | Saw |

#### 041·4 · Both Sides of It

Solution: `dir r · wait 2 · dir 0 · to 500 · jump 3 · to 1040 · wait 9 · to 780 · jump 3 · to 520 · jump 3 · to 256 · wait 9 · to 520 · jump 3 · to 1040 · wait 9 · jump 3 · to 560 · jump 3 · to 460 · jump 3 · to 256 · wait 9 · to 290 · jump 3 · to 700 · jump 3 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| no button | – |
| stay up on the second run | Two1 |
| stay underneath on the second run | Two2 |
| the same rhythm again | Three4 |
| on top for the saws | Saw1 |
| underneath for the saws | Saw2 |
| stay up after the saws | Four |
| stay underneath for the door | Under |
| stay on top for the door | Fetch1 |

#### 041·5 · Seven Runs

Solution: `dir l · wait 2 · dir 0 · to 700 · jump 3 · to 520 · jump 3 · to 215 · wait 9 · to 450 · jump 3 · to 785 · jump 3 · to 1080 · wait 9 · to 930 · jump 3 · to 670 · jump 3 · to 215 · wait 9 · to 405 · jump 3 · to 783 · jump 3 · to 1080 · wait 9 · to 846 · jump 3 · grounded · wait 3 · jump 3 · grounded · wait 2 · jump 3 · grounded · to 215 · wait 9 · to 910 · jump 3 · to 1080 · wait 9 · to 466 · jump 3 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| no button | Tooth1 |
| one jump on the first run | Tooth1 |
| jump where the second tooth was | Tooth2b |
| wait for the far tooth | Tooth3b |
| jump the middle saw | Saw2 |
| run into the block | Block1, Gap1 |
| rest on the block | Gap2 |
| jump over the board | Wheel |
| no button after the flight | Landing |
| trust the second board | Behind |
<!-- generated:end routes -->

## Evidence (tests, device, validator)

<!-- generated:begin evidence -->
Test run: `tests/output/scope_batch.json` · 2026-12-24T13:42:07 · Godot 4.7.2-stable (official) · 799 tests · 29907 checks · 0 failed · 1 skipped · 373.0 s · scope batch

Device replay (state-based, `qa_app.py play`): 5/5 stages cleared first try, 0 time stretch, avg FPS 58.3–59.7 (device_play_41.json)

Validator: 0 errors · 0 warnings · 3 info (report-only)

| Stage | Code | Severity | Message |
|---|---|---|---|
| l041_s02 | EXIT_UNREACHABLE | info | exit (519.0, 240.0) hangs upside down; dynamic: bot-verified (suite 19 plays the solution) |
| l041_s03 | EXIT_TOO_CLOSE | info | exit within 2 tiles of spawn (a moving door ends there) |
| l041_s04 | EXIT_UNREACHABLE | info | exit (726.0, 336.0) hangs upside down; dynamic: bot-verified (suite 19 plays the solution) |
<!-- generated:end evidence -->

## Feasibility probes (report only)

<!-- generated:begin feasibility -->
Report only (`tools/levels/feasibility_probe.gd`): after each step where Nib stands, *pause* = stop 2 s and finish the script, *run* = hold toward the exit. stuck = the scripted rest no longer clears (a timed-script desync or a softlock: a human checks which); blocked = alive at a wall (informational); bypass = a run-on clears while the skipped steps still held a jump / wait / aim.

| Stage | Probes | Pause: cleared / died / stuck | Run: died / blocked / cleared | Findings |
|---|---|---|---|---|
| 041·1 | 1 | 1 / 0 / 0 | 1 / 0 / 0 | – |
| 041·2 | 1 | 1 / 0 / 0 | 1 / 0 / 0 | – |
| 041·3 | 1 | 1 / 0 / 0 | 1 / 0 / 0 | – |
| 041·4 | 2 | 1 / 1 / 0 | 2 / 0 / 0 | – |
| 041·5 | 7 | 2 / 5 / 0 | 7 / 0 / 0 | – |
<!-- generated:end feasibility -->

## Decisions (hand-written)

No design gate from Level 033 on (owner, 2026-12-23). The choices made without asking are in [HANDOFF_BATCH_11.md](HANDOFF_BATCH_11.md) and in the "decisions" of each stage.

## Handoff (hand-written)

[HANDOFF_BATCH_11.md](HANDOFF_BATCH_11.md).
