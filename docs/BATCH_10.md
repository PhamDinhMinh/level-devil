# Batch 08 · Levels 039–040

One file per batch (Phase 4.2.1). Sections between `generated` markers are written by
`python3 tools/levels/batch_report.py <A-B> --doc docs/BATCH_08.md`: never edit them by hand. Edit the
spec (`tools/levels/batch*/l08N.py`) or rerun the tests, then regenerate. `--check` fails when the
doc no longer matches the spec and the latest runs.

Rules live in one place and are linked, not repeated: [CLAUDE.md](../CLAUDE.md) (no cloud storage, git),
[LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md) (Reference-first, VTC, gates),
[templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

## Research notes (hand-written)

Both references were played by the **owner** on 2026-12-24 and recorded passively; both cleared through the door, none with Skip.

| Level | Measured notes | Spec | Tests |
|---|---|---|---|
| 039 | [batch10_l39_measured.md](research/batch10_l39_measured.md) | **5 / 5, draft** | suites 18, 19, 27, 35, 50 |
| 040 | [batch10_l40_measured.md](research/batch10_l40_measured.md) | **5 / 5, draft** | suites 18, 19, 27, 35, 51 |

Captures stay on the home Mac (`~/qaplay-runs/batch10/`), never in git or a cloud drive.

## Overview

<!-- generated:begin overview -->
| Level | Name | Reference | Goal |
|---|---|---|---|
| 039 | Every Two Seconds | reference L39 | What goes up comes down. Two seconds later. |
| 040 | All Together Now | reference L40 | Look after yourself. All of yourself. |

| Stage | Name | Tier | Par (s) | Deaths exp. | Bot clear (s) | Narrowest window (f) | R | A | Wrong routes |
|---|---|---|---|---|---|---|---|---|---|
| 039·1 | Hang Time | D6 | 17.5 | 4–12 | 16.88 | – | 5 | 2 | 5 |
| 039·2 | A Roof Over Your Head | D6 | 14.0 | 5–14 | 14.10 | – | 5 | 2 | 6 |
| 039·3 | Going Down? | D6 | 19.0 | 5–14 | 17.13 | – | 5 | 2 | 4 |
| 039·4 | After You | D6 | 20.0 | 6–16 | 19.25 | – | 6 | 2 | 4 |
| 039·5 | Nothing Below | D6 | 20.0 | 8–22 | 19.73 | – | 5 | 2 | 5 |
| 040·1 | Four of a Kind | D7 | 13.5 | 8–20 | 11.22 | 8 | 7 | 2 | 8 |
| 040·2 | Single File | D7 | 17.0 | 8–20 | 15.38 | 18 | 7 | 2 | 8 |
| 040·3 | Mirror, Mirror | D7 | 10.5 | 8–20 | 9.72 | 8 | 7 | 2 | 7 |
| 040·4 | Six of One | D7 | 33.0 | 12–32 | 30.90 | 6 | 6 | 2 | 7 |
| 040·5 | Same Floor, Please | D7 | 9.5 | 6–18 | 8.42 | – | 9 | 2 | 6 |
<!-- generated:end overview -->

## Reference → ours (R/A mapping)

<!-- generated:begin mapping -->
#### 039·1 · Hang Time

Why harder: In the reference the ceiling is a safe road and the row downstairs moves only once. Here the ceiling ends where he feels safest, and the second go over the row has to be begun while he is still on his way up.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R39-1-1, -1a, -1b: 2.0 s after he appears gravity turns over, and every 2.0 s from then on; up is weak (219 pt/s²), down is as always | Clock, Pull | RETAINED |
| R2 | R39-1-2: the picture trembles for 0.2 s with every turn, never before it | Clock | RETAINED |
| R3 | two floors, a row of teeth of 240 on each: twice as wide as a jump, he has to hang under the ceiling and walk over it there | Upper, Lower | RETAINED |
| R4 | R39-1-3: downstairs the whole row runs along with him, 144 pt at 225 pt/s, once he passes the line 40 before its middle: he has to turn back and go again | Lower | RETAINED |
| R5 | R39-1-5, -6: the door is real, straight below the start, also from the air | @terrain, @exit | RETAINED |
| A1 | A39-1-1: upstairs teeth come out of the ceiling just behind the row, before him who goes on walking along it: he has to stop as soon as he is over | Barbs | ADDED |
| A2 | A39-1-2: on the second go the lower row runs once more, 96 pt: who only sets off when he hangs still falls into its end | Lower | ADDED |

#### 039·2 · A Roof Over Your Head

Why harder: In the reference the tile that stays over the passage would hold him in peace until it goes down again. Ours bites, so the open sky is the only way; and what holds him in the middle of the room has a bed of teeth under it.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R39-2-1, -2, -8: the clock again, stronger (285 pt/s²); the top is open wherever the ceiling is: who has nothing over his head is gone | Clock, Pull | RETAINED |
| R2 | R39-2-3, -4, -5: the ceiling opens in three parts, each when he comes near it, in 1.5 s; one tile of each stays, and only that can hold him | OpenA1, OpenA2, OpenB1, OpenB2, OpenC1, OpenC2 | RETAINED |
| R3 | R39-2-6: down in the passage, on the way to the door, its roof runs away before him, 300 pt/s, just when it goes up again | Roof | RETAINED |
| R4 | R39-2-7: a second after that the last tile slides into the corner over the gap; he has to go up after it (ours: the second tile goes with the roof) | Last, Second | RETAINED |
| R5 | R39-2-11: from the corner to the door in one single 'down', with 0.3 s to spare | @terrain, @exit | RETAINED |
| A1 | A39-2-1: while he hangs under the second tile, teeth come up on the floor below him: he has to drop to the side | Bed | ADDED |
| A2 | A39-2-2: the one piece of the passage's roof that stays grows teeth underneath once he has walked below it: waiting there, or fleeing back, is death | Barbs | ADDED |

#### 039·3 · Going Down?

Why harder: In the reference the platform is the same from the first switch to the last. Ours loses a third of its underside and then its patience.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R39-3-1, -2, -3: the clock, 262 pt/s²; no ceiling: who floats up from the floor is out of the top just before it turns back | Clock, Pull | RETAINED |
| R2 | R39-3-4, -5, -6: the only thing up there is a sliding platform, 240 wide, 121 pt/s from wall to wall, doubling back once a lap; it starts with his first step | First, Platform | RETAINED |
| R3 | R39-3-7, -8, -10: four switches, one after the other: wall, other wall, floor, floor; each comes out when the one before is pressed | Switch1, Switch2, Switch3, Switch4 | RETAINED |
| R4 | R39-3-9: each takes one bar off the door's shaft, the lowest first | Bar1, Bar2, Bar3, Bar4 | RETAINED |
| R5 | R39-3-11: the door at the bottom of the shaft is real | @terrain, @exit | RETAINED |
| A1 | A39-3-1: with the second switch teeth grow under the near end of the platform, for good | Barbs | ADDED |
| A2 | A39-3-2: with the third switch the platform gets faster, 200 pt/s | Platform | ADDED |

#### 039·4 · After You

Why harder: In the reference the second way up is the first one again, with the door standing still at the end of it. Here the clock has got quicker meanwhile, so that he reaches the edge with nothing left, and the door has not finished running.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R39-4-2, -3: the clock, 210 pt/s²; on top of the platform every 'up' ends out of the picture, from the floor below it does not | Clock, Pull | RETAINED |
| R2 | R39-4-1: the slab over the platform leaves with his first step | First, Slab | RETAINED |
| R3 | R39-4-4: a pillar comes up out of the platform one cell before him and goes down again 1.75 s later | Pillar | RETAINED |
| R4 | R39-4-5: teeth grow under the whole platform when he goes below it, all but one gap | TeethL, TeethR | RETAINED |
| R5 | R39-4-6, -7: the gap jumps from one end to the other and back, always to the end he is walking to | Shift, Back | RETAINED |
| R6 | R39-4-8, -9: when he comes up beside the door it runs to the other end, 300 pt/s, faster than he can | Exit | RETAINED |
| A1 | A39-4-1: once the door has run the clock gets quicker, 1.7 s: from the floor he only just comes up to the platform, a jump at the turn helps | Clock, Gear | ADDED |
| A2 | A39-4-2: when he comes up beside it again it takes five more steps, and teeth stand where it stood | Exit, Stubs | ADDED |

#### 039·5 · Nothing Below

Why harder: In the reference the far steps are where he gets his breath back, and once the shelf has moved the way up beside it is free. Ours does not let him stand there, and the shelf has one more move in it.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R39-5-1, -6: the clock, 210 pt/s²; no floor and no ceiling: out of the picture is out, at the top, the bottom and the sides | Clock, Pull | RETAINED |
| R2 | R39-5-2: the square in the middle is only painted | Square | RETAINED |
| R3 | R39-5-3: so is the stub beside the start | Stub | RETAINED |
| R4 | R39-5-7: thin steps, open from below: he rises through them and lands on them | Low, R480, R432, R384, R336, R288, L480, Porch | RETAINED |
| R5 | R39-5-4: when he rises to the door its shelf slides one place over, onto his head | Shelf, Exit | RETAINED |
| A1 | A39-5-1: the steps behind the middle give way half a second after he has landed: no resting there | L288, L336, L384, L432 | ADDED |
| A2 | A39-5-2: when he comes up on the free side of the shelf it slides back over him, once | Shelf, Exit | ADDED |

#### 040·1 · Four of a Kind

Why harder: In the reference the uppermost corridor is quiet and the way back from the saws is open. Ours gives each of the four a danger of his own, and the retreat an end.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R40-1-1: four Nibs on one set of buttons, one in each corridor; three of them stand in the wall at the start and come out of it with his first steps | Nib1, Nib2, Nib4, Wall1, Wall2, Wall4 | RETAINED |
| R2 | R40-1-2, -10: one dies, all die; only the one in the third corridor has a door, and he is enough | @exit | RETAINED |
| R3 | R40-1-3, -4: teeth come up in front of him; once he is over them they go and come up again 288 pt further | TeethA, TeethB | RETAINED |
| R4 | R40-1-5: just where he wants to jump those, teeth hang down in the corridor above for one second, once | TeethC | RETAINED |
| R5 | R40-1-6: near the end four saws come out of the wall in the slabs, 225 pt/s, drive everybody back 504 pt, stand 1.15 s and go home at 450 | Saw1, Saw2, Saw3, Saw4 | RETAINED |
| R6 | R40-1-7: 1.4 s after them a block rises in the lowest corridor behind the fourth Nib: he is held there and gets out of step | Block | RETAINED |
| R7 | R40-1-8: the last teeth are the fourth Nib's own | TeethD | RETAINED |
| A1 | A40-1-1: fleeing from the saws he may not go too far: teeth come up behind him in his own corridor | Behind | ADDED |
| A2 | A40-1-2: when the saws go home, teeth stand in the uppermost corridor right above the block: the first and the fourth Nib have to jump together | TeethE | ADDED |

#### 040·2 · Single File

Why harder: In the reference the pit is the same four times and the wheel stays a hundred pt behind. Ours changes both in the middle: the third hop is no longer the second one again.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R40-2-1, -2: four Nibs in a row, 96 pt apart; three of them stand in a wall that is only painted | Second, Third, Fourth, Wall | RETAINED |
| R2 | R40-2-3: teeth come up behind the last of them: no way back | Behind | RETAINED |
| R3 | R40-2-9: blocks, holes and rows of teeth repeat every 96 pt, so all four are always over the same thing | Row1, Row2, Row3, Row4, @terrain | RETAINED |
| R4 | R40-2-4, -5: the switch at the far end is reached by the fourth one first; it tears the floor away under all of them, 1200 pt/s | Switch, Floor | RETAINED |
| R5 | R40-2-6: a tile sinks in front of the first one: a pit with teeth, to be jumped once for each of the four | Pit, PitTeeth | RETAINED |
| R6 | R40-2-7: 2.0 s after the switch a big wheel comes out of the wall behind them, 150 pt/s | Wheel | RETAINED |
| R7 | R40-2-8, -10: one dies, all die; the first in the door wins for all | @exit | RETAINED |
| A1 | A40-2-1: with two of them over the pit it gets half as wide again | Wide, WideTooth | ADDED |
| A2 | A40-2-2: and the wheel gets quicker with it, 200 pt/s: it reaches the last one if he takes his time | Wheel | ADDED |

#### 040·3 · Mirror, Mirror

Why harder: In the reference he waits at the column until the saws are gone, and the first shaft may be fallen through anyhow. Ours has something in both places, each time on one side only.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R40-3-1, -2, -3: two Nibs, the one to be seen walks the opposite way of the buttons, the hidden one the right way | Steer, Other, Front | RETAINED |
| R2 | R40-3-4, -5: two blocks walk along the lowest corridor to the walls and back, 84 pt/s, and lock the door for good after 10.7 s | BlockL, BlockR | RETAINED |
| R3 | R40-3-6: teeth on the first ledge, on his side only | Teeth1 | RETAINED |
| R4 | R40-3-7: teeth on the second ledge, on the other one's side only | Teeth2 | RETAINED |
| R5 | R40-3-8: on the third ledge a saw comes at each of them from outside, 0.61 s after it has come up, and stops short of the column | SawL, SawR | RETAINED |
| R6 | R40-3-9, -10: whoever lands in the corridor shuts the shaft behind him, and a slow saw sets off from each wall | SlabL, SlabR, Late1, Late2 | RETAINED |
| R7 | R40-3-12, -13: one dies, both die; one in the door is enough | @exit | RETAINED |
| A1 | A40-3-1: at the foot of the first shaft, beside the wall, teeth wait for the other one | Foot | ADDED |
| A2 | A40-3-2: the corner at the column is not safe: teeth come up there on his side while the saws roll | Corner | ADDED |

#### 040·4 · Six of One

Why harder: The reference is the longest fight of the level and stays as it is. Ours takes away the rest on the block, and the late jump at the end.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R40-4-1: six Nibs on one spot, each with his own speed, jump and fall | Sprinter, Runner, Feather, Jumper, Walker | RETAINED |
| R2 | R40-4-3: a saw stands at the second pillar from the start: whoever walks up to it is gone | Parked | RETAINED |
| R3 | R40-4-4: a slow one comes out of the wall behind them, 71 pt/s, through the pillars, and stops at the second one | Slow | RETAINED |
| R4 | R40-4-5, -6: the jump at the block brings a fast saw out of the floor; it runs up to the block and is gone after a second, once | Fast | RETAINED |
| R5 | R40-4-7: the floor before the door opens under the first who comes | Shaft | RETAINED |
| R6 | R40-4-2, -8: one dies, all die; the first in the door is enough | @exit | RETAINED |
| A1 | A40-4-1: 2.5 s after that jump teeth come out of the block: nobody may rest on it | Crown | ADDED |
| A2 | A40-4-2: the tile before the shaft goes too, one cell earlier: two cells, and only the two fastest get over | Near | ADDED |

#### 040·5 · Same Floor, Please

Why harder: In the reference both sides of the last block are free once the switch is pressed, and there is all the time in the world. Ours leaves one side and about three quarters of a second.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R40-5-0: five Nibs, five equal shafts, all alike to the frame | Nib2, Nib3, Nib4, Nib5 | RETAINED |
| R2 | R40-5-1: they float down, 90 pt/s, and jump three times as high as usual | Air | RETAINED |
| R3 | R40-5-2: as soon as he has stepped off, the ledge with teeth changes sides | Ledge1, Ledge2, Ledge3, Ledge4, Ledge5, LedgeTeeth1, LedgeTeeth2, LedgeTeeth3, LedgeTeeth4, LedgeTeeth5, Swap1, Swap2, Swap3, Swap4, Swap5, SwapTeeth1, SwapTeeth2, SwapTeeth3, SwapTeeth4, SwapTeeth5 | RETAINED |
| R4 | R40-5-3, -7: under the start block of the door's shaft a switch grows out behind his back; his head presses it from below, and the teeth of the last shaft are gone | Button | RETAINED |
| R5 | R40-5-4: in one shaft only a saw looks out of the wall, once | Saw | RETAINED |
| R6 | R40-5-5, -8: a block comes out of the wall under him; 1.5 s after the switch it slides to the middle | Low1, Low2, Low3, Low4, Low5 | RETAINED |
| R7 | R40-5-9: half a second later it has a spike | Spike1, Spike2, Spike3, Spike4, Spike5 | RETAINED |
| R8 | R40-5-6: 0.77 s after the block teeth cover the whole floor of the last shaft | Bed | RETAINED |
| R9 | R40-5-11: only the first shaft has a door, in a pit in its floor, and it is enough | @exit, @terrain | RETAINED |
| A1 | A40-5-1: the side the block came from is shut in the second shaft: teeth on the floor there, when it slides | Side | ADDED |
| A2 | A40-5-2: 4.0 s after the switch teeth cover the floor of the third shaft: no second try | Late | ADDED |
<!-- generated:end mapping -->

## Solutions and wrong routes

<!-- generated:begin routes -->
#### 039·1 · Hang Time

Solution: `to 830 · dir 0 · tick 1 · wait 20 · dir l · to 510 · dir 0 · tick 2 · dir l · to 96 · dir 0 · tick 4 · grounded · dir r · to 592 · dir l · to 575 · dir 0 · tick 6 · grounded · to 615 · dir 0 · tick 7 · wait 24 · dir r · to 1015 · dir 0 · tick 8 · dir r · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| run on without a stop | – |
| jump over the teeth | – |
| walk on along the ceiling | Barbs |
| over the lower row in one go | Lower |
| hang first, then set off | Lower |

#### 039·2 · A Roof Over Your Head

Solution: `dir l · tick 1 · to 606 · dir 0 · tick 2 · dir l · to 318 · dir 0 · tick 3 · tick 4 · dir l · to 76 · dir 0 · grounded · dir r · to 160 · dir 0 · tick 5 · wait 50 · dir l · to 76 · dir 0 · tick 6 · wait 45 · dir r · clear 120`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| stand still in the open | OpenA1 |
| let go under the second tile | Bed |
| run for the door through the passage | Roof, Last |
| drop through the gap already running | Roof, Last |
| wait below the piece that stays | Barbs |
| the roof runs: back below the piece that stays | Barbs, Roof |

#### 039·3 · Going Down?

Solution: `wait 20 · dir l · to 258 · dir 0 · tick 1 · wait 58 · dir r · tick 2 · dir r · to 1036 · dir 0 · tick 3 · wait 52 · dir l · to 350 · dir 0 · tick 5 · wait 40 · dir r · to 370 · dir 0 · tick 6 · dir r · to 890 · dir 0 · tick 7 · wait 10 · dir l · to 720 · dir 0 · tick 8 · wait 4 · dir l · to 612 · dir 0 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| press the first switch and stay at the wall | Switch1 |
| run to the pit first | First |
| leave the second switch too late | Switch2, Barbs |
| after the third switch straight on to the fourth | Switch3 |

#### 039·4 · After You

Solution: `dir r · to 990 · dir 0 · wait 15 · dir l · to 504 · dir 0 · tick 2 · wait 12 · dir l · to 280 · dir 0 · tick 3 · wait 62 · dir r · tick 4 · grounded · dir l · to 290 · dir r · to 496 · dir 0 · tick 6 · wait 12 · dir r · to 928 · dir 0 · tick 8 · wait 12 · dir r · to 984 · dir 0 · wait 60 · jump 20 · tick +5 · wait 62 · dir l · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| straight to the door | Pillar |
| after the door along the platform | Exit, Gear |
| up under the teeth | TeethL |
| up beside the door without a jump | Stubs |

#### 039·5 · Nothing Below

Solution: `tick 1 · wait 52 · dir r · tick 2 · to 368 · wait 6 · dir 0 · tick 3 · wait 30 · dir r · tick 4 · to 984 · dir 0 · tick 5 · wait 8 · dir r · to 1190 · dir 0 · tick 6 · grounded · to 1230 · dir 0 · tick 8 · grounded · dir l · to 1178 · dir 0 · tick 9 · wait 75 · dir r · clear 100`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| run off | – |
| out before he has touched the roof | – |
| trust the square in the middle | – |
| rest on the far steps | L288 |
| past the shelf on its far side | Shelf, Exit |

#### 040·1 · Four of a Kind

Solution: `dir l · to 838 · jump 10 · to 563 · dir r · to 600 · dir 0 · wait 65 · dir l · to 546 · jump 10 · to 322 · dir r · to 455 · jump 10 · to 640 · jump 10 · to 720 · dir 0 · wait 110 · dir l · to 702 · jump 10 · to 546 · jump 10 · to 268 · jump 10 · clear 100`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Left | TeethA |
| over the first teeth and on | TeethB |
| jump the second row at once | TeethC |
| wait for the saws behind the second row | Saw1 |
| flee too far | Behind |
| stop short of the block | Saw1 |
| after the saws without a jump | TeethE |
| run for the door | TeethD |

#### 040·2 · Single File

Solution: `dir r · to 838 · jump 8 · to 924 · dir 0 · wait 25 · jump 2 · dir r · to 1018 · dir 0 · wait 25 · jump 2 · dir r · to 1114 · dir 0 · wait 25 · jump 2 · dir r · to 1180 · dir 0 · wait 40 · dir l · wait 4 · dir 0 · wait 30 · jump 2 · dir l · to 1080 · dir 0 · grounded · wait 12 · jump 2 · dir l · to 982 · dir 0 · grounded · wait 12 · jump 2 · dir l · to 385 · dir 0 · wait 40 · dir r · to 730 · dir 0 · wait 20 · to 795 · dir 0 · wait 12 · jump 2 · dir r · to 902 · dir 0 · grounded · wait 20 · jump 2 · dir r · to 994 · dir 0 · grounded · wait 20 · jump 2 · dir r · to 1090 · dir 0 · grounded · wait 20 · jump 2 · dir r · clear 60`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Right | Behind |
| a hop too short | Behind |
| run on along the lowest floor | Pit |
| one jump for all four | Pit |
| rest before the pit | Wheel |
| two over, then a hop as short as the pit was | Wide |
| three over, then run for the door | Pit |
| two over, then a rest | Wheel, Wide |

#### 040·3 · Mirror, Mirror

Solution: `dir r · to 790 · jump 2 · to 1010 · jump 2 · to 1121 · dir 0 · grounded · dir l · to 1002 · jump 2 · to 780 · dir r · to 804 · dir 0 · wait 100 · dir r · to 1172 · dir l · to 700 · jump 2 · dir l · clear 60`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| no jump for his own teeth | Teeth1 |
| far into the first shaft | Foot |
| no jump for the other one's teeth | Teeth2 |
| into the corner | Corner |
| out to meet the saws | SawL, SawR |
| a rest on the third ledge: the blocks are home first | Late1, Late2 |
| wait below the door | Late1, Late2 |

#### 040·4 · Six of One

Solution: `dir l · wait 120 · jump 13 · dir 0 · wait 430 · dir l · wait 25 · dir 0 · wait 110 · who Sprinter · dir l · to 560 · jump 8 · to 440 · dir 0 · wait 60 · who Runner · dir l · to 540 · jump 8 · to 420 · dir 0 · wait 60 · who 0 · dir l · to 552 · jump 8 · to 470 · dir 0 · wait 70 · dir l · jump 8 · wait 16 · dir 0 · wait 60 · who Jumper · dir l · to 540 · jump 8 · to 480 · dir 0 · wait 60 · dir l · jump 8 · wait 18 · dir 0 · wait 60 · dir l · jump 8 · wait 26 · dir 0 · wait 30 · who Walker · dir l · to 130 · wait 60 · dir r · to 658 · wait 10 · dir 0 · jump 8 · wait 62 · who Sprinter · dir r · jump 8 · to 950 · jump 8 · clear 60`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Left | Slow |
| over the first pillar without a stop | Slow |
| walk on after the saw | Slow |
| over the block at once | Fast |
| rest on the block | Crown |
| walk to the door | Shaft |
| jump as late as over one cell | Near |

#### 040·5 · Same Floor, Please

Solution: `dir l · to 112 · dir 0 · wait 20 · dir r · to 160 · dir 0 · wait 40 · to 200 · dir 0 · wait 45 · dir l · to 110 · dir 0 · grounded · wait 50 · jump 2 · dir r · to 160 · wait 8 · dir 0 · wait 60 · to 226 · dir 0 · wait 125 · dir l · to 200 · clear 100`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| step off on the free side | Ledge1 |
| down along the wall | Saw |
| past the block and down | Bed |
| after the switch down where the block was | Side |
| after the switch onto the block | Spike1 |
| down on the right side, then a rest | Late |
<!-- generated:end routes -->

## Evidence (tests, device, validator)

<!-- generated:begin evidence -->
Test run: `tests/output/scope_batch.json` · 2026-12-24T10:28:38 · Godot 4.7.2-stable (official) · 785 tests · 29105 checks · 0 failed · 1 skipped · 242.2 s · scope batch

Device replay (state-based, `qa_app.py play`): 10/10 stages cleared first try, 0 time stretch, avg FPS 58.6–59.7 (device_play_39-40.json)

Validator: 0 errors · 0 warnings · 1 info (report-only)

| Stage | Code | Severity | Message |
|---|---|---|---|
| l039_s05 | EXIT_UNREACHABLE | info | no static jump path to exit (1224.0, 144.0); dynamic: bot-verified (Pull: suite 19 plays the solution) |
<!-- generated:end evidence -->

## Feasibility probes (report only)

<!-- generated:begin feasibility -->
Report only (`tools/levels/feasibility_probe.gd`): after each step where Nib stands, *pause* = stop 2 s and finish the script, *run* = hold toward the exit. stuck = the scripted rest no longer clears (a timed-script desync or a softlock: a human checks which); blocked = alive at a wall (informational); bypass = a run-on clears while the skipped steps still held a jump / wait / aim.

| Stage | Probes | Pause: cleared / died / stuck | Run: died / blocked / cleared | Findings |
|---|---|---|---|---|
| 039·1 | 10 | 5 / 5 / 0 | 7 / 2 / 1 | BYPASS run-on after step 25 'to 1015' clears; skipped: tick 8 |
| 039·2 | 7 | 1 / 6 / 0 | 3 / 4 / 0 | – |
| 039·3 | 7 | 1 / 4 / 2 | 7 / 0 / 0 | pause-stuck after step 14 'to 350', 19 'to 370' |
| 039·4 | 9 | 3 / 6 / 0 | 9 / 0 / 0 | – |
| 039·5 | 8 | 4 / 4 / 0 | 8 / 0 / 0 | – |
| 040·1 | 2 | 2 / 0 / 0 | 2 / 0 / 0 | – |
| 040·2 | 7 | 4 / 3 / 0 | 7 / 0 / 0 | – |
| 040·3 | 4 | 1 / 0 / 3 | 2 / 2 / 0 | pause-stuck after step 1 'to 790', 7 'grounded', 9 'to 1002' |
| 040·4 | 1 | 1 / 0 / 0 | 1 / 0 / 0 | – |
| 040·5 | 6 | 3 / 3 / 0 | 5 / 1 / 0 | – |
<!-- generated:end feasibility -->

## Decisions (hand-written)

No design gate from Level 033 on (owner, 2026-12-23). The choices made without asking are in [HANDOFF_BATCH_10.md](HANDOFF_BATCH_10.md) and in the "decisions" of each stage.

## Handoff (hand-written)

[HANDOFF_BATCH_10.md](HANDOFF_BATCH_10.md).
