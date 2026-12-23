# Batch 07 · Levels 031–032 (World 02)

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
| 031 | S1–S5 **owner**, recorded passively (2026-12-23) | 31 | office Mac only | [batch07_l31_measured.md](research/batch07_l31_measured.md) | **5 / 5, G14 approved for now** | `BallRing`, `OrbitRing`, `RotatingBody.tilt` | suites 18, 19, 22, 27, 41 |
| 032 | S1–S5 **owner**, recorded passively (2026-12-23) | 50 in 55 lives | office Mac only | [batch07_l32_measured.md](research/batch07_l32_measured.md) | **5 / 5, G14 approved for now** | `FakeExit.kills` / `rise_with`, `MovingBlock.switch_signal` | suites 18, 19, 22, 27, 42 |

Design and choices: [BATCH_07_DESIGN_GATE_REPORT.md](BATCH_07_DESIGN_GATE_REPORT.md). State: [HANDOFF_BATCH_07.md](HANDOFF_BATCH_07.md).
Captures stay on the office Mac (`~/qaplay-runs/batch07/`), never in git or a cloud drive.

## Overview

<!-- generated:begin overview -->
| Level | Name | Reference | Goal |
|---|---|---|---|
| 031 | Round and Round | reference L31 | Balls that go round, always the same way, always at the same speed. Until he takes one step too many. |
| 032 | Solid Ground | reference L32 | Flat floors, short ways, a door at the end of each. Nothing here can go wrong but the floor. |

| Stage | Name | Tier | Par (s) | Deaths exp. | Bot clear (s) | Narrowest window (f) | R | A | Wrong routes |
|---|---|---|---|---|---|---|---|---|---|
| 031·1 | Three Storeys | D6 | 16.0 | 10–30 | 14.83 | 6 | 5 | 2 | 3 |
| 031·2 | Inside | D6 | 17.0 | 8–25 | 14.57 | 17 | 6 | 2 | 4 |
| 031·3 | The Door Goes Too | D6 | 14.0 | 6–20 | 10.40 | 15 | 6 | 2 | 3 |
| 031·4 | Let Them Fall | D6 | 14.0 | 6–20 | 11.90 | 10 | 6 | 2 | 3 |
| 031·5 | Moon | D6 | 16.0 | 8–25 | 12.55 | – | 6 | 2 | 3 |
| 032·1 | Three Doors | D6 | 12.0 | 6–20 | 8.43 | 8 | 6 | 2 | 5 |
| 032·2 | The Ferry | D6 | 14.0 | 10–30 | 7.68 | 14 | 7 | 2 | 5 |
| 032·3 | Stepping Up | D6 | 12.0 | 6–20 | 7.08 | 9 | 6 | 2 | 6 |
| 032·4 | Too Strong | D6 | 14.0 | 10–30 | 11.60 | 14 | 9 | 2 | 6 |
| 032·5 | Worn Down | D6 | 22.0 | 8–25 | 15.27 | 7 | 5 | 2 | 5 |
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

#### 032·1 · Three Doors

Why harder: In the reference the two shafts of a side lie 96 apart and everything is over once the third door is there; ours leave him one tile to land on, take that tile away, and open once more at the door.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R32-1-1, -2: on the way to the door a shaft opens in front of him, then a second one right at the door's foot | Shaft1, Shaft2 | RETAINED |
| R2 | R32-1-4: that door kills | DoorLeft | RETAINED |
| R3 | R32-1-3, -7: a second door comes up behind him, at the other end; it kills too | DoorRight | RETAINED |
| R4 | R32-1-5, -6: on the way to it two more shafts open, in the same places seen from there | Shaft3, Shaft4 | RETAINED |
| R5 | R32-1-8, -9: two seconds later a third door comes up in the middle of the room; it is the real one | Exit | RETAINED |
| R6 | R32-1-10, -11, -12: the shafts kill at the bottom; the ones behind him wait for the second door; every life starts from nothing | Shaft3, Shaft4 | RETAINED |
| A1 | A32-1-1: the piece of floor between the two far shafts, where he sees the third door come, goes down shortly after it | Strip | ADDED |
| A2 | A32-1-2: one more shaft at the foot of the real door; the reference leaves the last walk to him | Shaft5 | ADDED |

#### 032·2 · The Ferry

Why harder: In the reference the ferry is a rest: whoever has found it stands still until its end, and stands still again on the ledge. Ours sends a bullet over it, and the ledge does not wait.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R32-2-1, -2: a pit opens towards him, and while he jumps over it, it hops one tile on, to where he comes down | Pit1, Hop | RETAINED |
| R2 | R32-2-3: a second pit opens away from him | Pit2 | RETAINED |
| R3 | R32-2-4: a second and a half later the whole middle of the floor goes down in one piece, wherever he is | Slab | RETAINED |
| R4 | R32-2-5: the piece between the pits is all that is left, and it sets off with him | Ferry | RETAINED |
| R5 | R32-2-6: half-way it begins to wear away from both sides | Ferry | RETAINED |
| R6 | R32-2-7: at the door the last pit opens towards him | Pit3 | RETAINED |
| R7 | R32-2-8, -9, -10: only the fall kills; each place works once in a life; every life has the whole floor back | Pit1, Pit2, Pit3 | RETAINED |
| A1 | A32-2-1: a bullet comes over the ferry on its way: he has to jump on a piece of ground that moves on under him | Bullet | ADDED |
| A2 | A32-2-2: the ledge before the last pit gives way soon after he has landed on it | Ledge | ADDED |

#### 032·3 · Stepping Up

Why harder: In the reference the fourth shaft is a rest for him who knows the first one, and before the raised door he may stand as long as he likes. Ours moves under his jump, and the floor before the door leaves him 0.7 s.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R32-3-1: a plain shaft opens in front of him | Shaft1 | RETAINED |
| R2 | R32-3-2, -3: a block jumps up and stops him, on the very tile that opens a quarter of a second later | Block2, Shaft2 | RETAINED |
| R3 | R32-3-4, -5, -6: the next block flies up twice as high, too high for him; the tile in front of it opens; then the block comes down again, half-way, and is a step | Block3, Shaft3 | RETAINED |
| R4 | R32-3-8: a plain shaft again | Shaft4 | RETAINED |
| R5 | R32-3-9, -10: the door goes up on a block with teeth on the side he comes from; it works up there | Exit, DoorBlock, Teeth | RETAINED |
| R6 | R32-3-7, -11, -12: the blocks carry him and do not hurt; the shafts and the teeth kill; everything once in a life | Block2, Block3 | RETAINED |
| A1 | A32-3-1: the plain shaft hops one tile on under his jump | Hop | ADDED |
| A2 | A32-3-2: the floor in front of the teeth goes down a moment after the door has gone up | Porch | ADDED |

#### 032·4 · Too Strong

Why harder: In the reference the way is open once he has let himself be lifted; ours asks for the patience of the first shaft a second time, and the one solid thing overhead comes down on him who stays under it.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R32-4-1, -2: his jump throws him out of the picture, and out there he dies; he can only jump where something is over his head | Rule, @stage.kill_top_y | RETAINED |
| R2 | R32-4-3: the first shaft closes by itself, if he comes near and waits | Shaft1 | RETAINED |
| R3 | the hanging block over the second shaft is solid: under it his jump is an ordinary one | RoofA | RETAINED |
| R4 | R32-4-4: the next one looks the same and is only a picture | RoofB | RETAINED |
| R5 | R32-4-5: the crate is not to be jumped on; he pushes it into the third shaft | Crate | RETAINED |
| R6 | R32-4-6: over the third shaft there is something, but nobody sees it before his head is there | RoofC | RETAINED |
| R7 | R32-4-7: a pillar shoots up behind him and pushes him on | Pillar | RETAINED |
| R8 | R32-4-8: the fourth shaft has a floor deep down; it waits a moment and lifts him out | Lift | RETAINED |
| R9 | R32-4-9: the edges of the picture kill | @stage.open_sides | RETAINED |
| A1 | A32-4-1: the solid block does not stay up: his head has loosened it, and it comes down a moment later | RoofA | ADDED |
| A2 | A32-4-2: one more shaft between him and the door, with nothing overhead: the first lesson again, when the door is in reach | Shaft5 | ADDED |

#### 032·5 · Worn Down

Why harder: In the reference there is no clock any more after the button: one jump, one rest, on every pillar, and the lift stops at the door. Ours sinks under him from half-way on, and the lift goes on.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R32-5-1, -2: past the first step the whole staircase comes apart into eight pillars that wear away, faster than he can climb | P1, P2, P3, P4, P5, P6, P7, P8 | RETAINED |
| R2 | R32-5-3, -4, -5: a button comes out of the wall behind him; pressed with a jump it brings back half of every pillar, also when all are gone | Button | RETAINED |
| R3 | R32-5-6: one pillar jumps up one step in his face when he jumps at it, once | P5 | RETAINED |
| R4 | R32-5-7: the last pillar drops away under his jump | P1 | RETAINED |
| R5 | R32-5-8, -9: down there a block slides out of the wall for him who has kept to the pillar's side, and goes up with him | Lift | RETAINED |
| A1 | A32-5-1: the steps after the one that jumped begin to sink once he stands on them; a step that has sunk a little is too low for the next | P4, P3, P2 | ADDED |
| A2 | A32-5-2: the lift does not stop at the door: he has to jump off on the way | Lift | ADDED |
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

#### 032·1 · Three Doors

Solution: `to 468 · jump 2 · to 372 · dir 0 · grounded · wait 20 · to 366 · jump 2 · grounded · to 832 · jump 2 · to 922 · dir 0 · grounded · wait 110 · to 924 · jump 2 · grounded · to 756 · jump 2 · grounded · to 648 · dir 0 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Left | Shaft1 |
| into the first door | DoorLeft |
| into the second door | DoorRight |
| stay and look at the third door | Strip |
| run to the third door | Shaft5 |

#### 032·2 · The Ferry

Solution: `to 1062 · jump 2 · to 940 · dir 0 · grounded · to 895 · to 906 · dir 0 · wait 178 · jump 2 · dir l · wait 14 · dir 0 · grounded · wait 114 · dir l · jump 2 · to 372 · dir 0 · grounded · wait 4 · jump 2 · dir l · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Left | Pit1 |
| jump early | Hop |
| run on over the floor | Slab |
| stand still on the ferry | Bullet |
| rest on the ledge | Ledge |

#### 032·3 · Stepping Up

Solution: `to 284 · jump 2 · grounded · to 466 · to 410 · dir 0 · wait 40 · to 474 · jump 2 · grounded · to 706 · to 650 · dir 0 · wait 60 · to 714 · jump 2 · grounded · to 909 · jump 2 · to 1008 · dir 0 · grounded · wait 6 · to 1050 · jump 2 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Right | Shaft1 |
| stop at the block | Block2, Shaft2 |
| stop at the high block | Block3, Shaft3 |
| jump the plain shaft early | Hop |
| walk to the door | Teeth |
| look at the door | Porch |

#### 032·4 · Too Strong

Solution: `to 1108 · dir 0 · wait 110 · to 878 · jump 2 · grounded · to 534 · jump 2 · grounded · to 344 · dir 0 · wait 60 · to 216 · dir 0 · wait 130 · to 180 · dir 0 · wait 115 · to 60 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Left | – |
| jump the first shaft | – |
| trust the second block | – |
| stay under the first block | RoofA |
| jump the last shaft | Shaft5 |
| run to the door | Shaft5 |

#### 032·5 · Worn Down

Solution: `to 318 · jump 2 · grounded · to 404 · jump 2 · to 424 · to 150 · dir 0 · grounded · wait 66 · to 112 · jump 2 · wait 28 · grounded · wait 60 · to 290 · dir 0 · wait 60 · to 322 · jump 2 · to 372 · dir 0 · grounded · wait 6 · to 398 · jump 2 · to 470 · dir 0 · grounded · wait 6 · to 494 · jump 2 · to 566 · dir 0 · grounded · wait 6 · to 590 · jump 2 · wait 6 · to 575 · dir 0 · grounded · wait 50 · to 590 · jump 2 · to 662 · dir 0 · grounded · wait 6 · to 686 · jump 2 · to 758 · dir 0 · grounded · wait 6 · to 782 · jump 2 · to 854 · dir 0 · grounded · wait 6 · to 878 · jump 2 · to 950 · dir 0 · grounded · wait 6 · to 974 · jump 2 · to 1018 · dir 0 · grounded · wait 76 · dir r · jump 2 · to 1146 · dir 0 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| run up the stairs | P8 |
| jump at the fifth step | P5 |
| rest on a high step | P4, P3 |
| hold on for the last step | P1 |
| ride to the top | Lift |
<!-- generated:end routes -->

## Evidence (tests, device, validator)

<!-- generated:begin evidence -->
Test run: `tests/output/scope_batch.json` · 2026-12-23T16:18:23 · Godot 4.7.2-stable (official) · 660 tests · 23353 checks · 0 failed · 1 skipped · 346.5 s · scope batch

Device replay (state-based, `qa_app.py play`): 10/10 stages cleared first try, 0 time stretch, avg FPS 58.5–59.8 (device_play_31.json, device_play_32.json)

Validator: 0 errors · 0 warnings · 2 info (report-only)

| Stage | Code | Severity | Message |
|---|---|---|---|
| l031_s05 | EXIT_UNREACHABLE | info | no static jump path to exit (1176.0, 336.0); dynamic: bot-verified (Moon: suite 19 plays the solution) |
| l032_s04 | EXIT_UNREACHABLE | info | no static jump path to exit (60.0, 480.0); dynamic: bot-verified (Rule, Crate: suite 19 plays the solution) |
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
| 032·1 | 10 | 6 / 4 / 0 | 10 / 0 / 0 | – |
| 032·2 | 7 | 3 / 4 / 0 | 7 / 0 / 0 | – |
| 032·3 | 14 | 10 / 4 / 0 | 14 / 0 / 0 | – |
| 032·4 | 9 | 7 / 2 / 0 | 9 / 0 / 0 | – |
| 032·5 | 26 | 20 / 5 / 1 | 19 / 7 / 0 | pause-stuck after step 0 'to 318' |
<!-- generated:end feasibility -->

## Decisions (hand-written)

<!-- Owner decisions and their dates; design reasoning the spec "decisions" lines do not carry. -->

## Handoff (hand-written)

<!-- Branch, last commit, what is next, what waits for the owner (Cmd+S, gates). -->
