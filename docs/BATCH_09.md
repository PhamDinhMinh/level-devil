# Batch 09 · Levels 037–038 (World 02)

One file per batch (Phase 4.2.1). Sections between `generated` markers are written by
`python3 tools/levels/batch_report.py <A-B> --doc docs/BATCH_09.md`: never edit them by hand. Edit the
spec (`tools/levels/batch*/l0NN.py`) or rerun the tests, then regenerate. `--check` fails when the
doc no longer matches the spec and the latest runs.

Rules live in one place and are linked, not repeated: [CLAUDE.md](../CLAUDE.md) (no cloud storage, git),
[LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md) (Reference-first, VTC, gates),
[templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

## Research notes (hand-written)

Both references were played by the **owner** on 2026-12-24 and recorded passively; both cleared through the door, none with Skip. Level 38 is one long stage in the reference, and in ours.

| Level | Measured notes | Spec | Tests |
|---|---|---|---|
| 037 | [batch09_l37_measured.md](research/batch09_l37_measured.md) | **5 / 5, draft** | suites 18, 19, 27, 35, 47, 48 |
| 038 | [batch09_l38_measured.md](research/batch09_l38_measured.md) | **1 long stage in five parts, draft** | suites 18, 19, 27, 35, 49 |

No design gate from Level 033 on (owner, 2026-12-23). Choices, engine and state: [HANDOFF_BATCH_09.md](HANDOFF_BATCH_09.md).
Captures stay on the home Mac (`~/qaplay-runs/batch09/`), never in git or a cloud drive.

## Overview

<!-- generated:begin overview -->
| Level | Name | Reference | Goal |
|---|---|---|---|
| 037 | Uphill From Here | reference L37 | No steps, no gaps. Just a hill. |
| 038 | All at Once | reference L38 | Everything he knows by now, in one go. |

| Stage | Name | Tier | Par (s) | Deaths exp. | Bot clear (s) | Narrowest window (f) | R | A | Wrong routes |
|---|---|---|---|---|---|---|---|---|---|
| 037·1 | Roll Call | D6 | 12.0 | 4–14 | 8.98 | 11 | 5 | 2 | 7 |
| 037·2 | Drifting Apart | D6 | 10.5 | 4–12 | 7.97 | 11 | 5 | 2 | 7 |
| 037·3 | Mind Your Head | D6 | 17.0 | 5–15 | 13.10 | – | 4 | 2 | 7 |
| 037·4 | Rolling Hills | D6 | 8.5 | 4–15 | 6.48 | 13 | 6 | 2 | 7 |
| 037·5 | There Goes the Door | D6 | 15.5 | 3–8 | 11.87 | 14 | 5 | 2 | 7 |
| 038·1 | All at Once | D7 | 75.0 | 40–150 | 40.83 | 6 | 28 | 11 | 40 |
<!-- generated:end overview -->

## Reference → ours (R/A mapping)

<!-- generated:begin mapping -->
#### 037·1 · Roll Call

Why harder: In the reference the place under the arcs is safe for as long as he likes, and after ball 3 nothing more comes. Ours sends a small ball along the ground through that very place, and keeps one last thing for the step before the door.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R37-1-1: a quarter of the way up the ramp (x 900) a ball two and a half Nibs high drops on its top and comes down in long bounces | Ball1 | RETAINED |
| R2 | R37-1-2: 1.80 s after it a second one takes exactly the same way; who runs on without a stop meets it at the top | Ball2 | RETAINED |
| R3 | R37-1-3: just below the edge he crosses a line and a third ball shoots out from behind the door, flat, 750 pt/s, once a life; he has to go back down and let it pass over him | Ball3 | RETAINED |
| R4 | R37-1-4, -5, -7: every ball kills from any side; the big ones swing in the lower part of the ramp for good; every life starts from nothing | Ball1, Ball2, Ball3 | RETAINED |
| R5 | R37-1-6: the door is real, also from the air; one even ramp of 17.5 degrees leads up to it | @terrain, @exit | RETAINED |
| A1 | A37-1-1: 0.3 s after ball 2 a small ball sets off from behind the door; it does not bounce, it rolls all the way down: the safe place under the arcs is on its way, he has to jump it | Small | ADDED |
| A2 | A37-1-2: once ball 3 has been, teeth come up in front of the door one step before he is there, and stay: walking in is death, a jump from the edge of the plateau goes over them | Teeth | ADDED |

#### 037·2 · Drifting Apart

Why harder: In the reference he may stand anywhere on the far flank of the right mountain and is put down beside the door. Here both flanks bite when it sinks: after the hurry over the gap he has to go and stand on the point of the mountain, the place that has just come apart under him. The walk to the door afterwards looks like the reward and has a hole in it.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R37-2-1: half way up the mountain comes apart; two of the same size slide away from each other, 96 pt/s for 3 s, and carry whoever stands on them | Left, Right | RETAINED |
| R2 | R37-2-2, -5: in the gap that opens under him turns a saw as high as a house; it has been in the mountain all the time | Saw | RETAINED |
| R3 | R37-2-3: the left mountain comes to rest over the door and hides it; then both sink into the ground, 169 pt/s, and let him down | Left, Right | RETAINED |
| R4 | R37-2-4: 4 s after the split the saw rushes off to the right, 750 pt/s, over the sinking right mountain and the whole floor behind it; only the left one saves him | Saw | RETAINED |
| R5 | R37-2-6: the room is open on both sides; who keeps running over the top and down runs out of the picture, past the hidden door | @terrain | RETAINED |
| A1 | A37-2-1: the moment the left mountain begins to sink, teeth come out on both of its flanks; only the very top stays bare: about 100 pt to stand on | TeethOut, TeethIn | ADDED |
| A2 | A37-2-2: the mountain is gone, the door is free: 24 pt before the last two tiles in front of it they slide away; the hole stays | Tile | ADDED |

#### 037·3 · Mind Your Head

Why harder: In the reference two warnings are the whole stage, and behind the summit he walks to the door. Ours asks the same question three times and wants another answer each time: back, on, stand still. And the ceiling, once it has opened, is not done yet.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R37-3-1, -2, -4: past the foot of the climb the picture trembles, 0.94 s later the whole ceiling drops 96 at 300 pt/s and closes the tunnel, once a life; the summit is too far, he has to be back on the floor | Ceiling | RETAINED |
| R2 | R37-3-7: the teeth on both slanted faces kill at any time, him who jumps on the slope too; the ceiling crushes with its bare edge as well | FaceTeeth1, FaceTeeth2 | RETAINED |
| R3 | R37-3-5, -6: on the summit the same warning, then a block of its own drops 72 and grows teeth when it has landed; here he has to go on, over the edge | Block, BlockTeeth1 | RETAINED |
| R4 | R37-3-7, -8: the side of the picture he comes from is open and kills; the door is real | @terrain, @exit | RETAINED |
| A1 | A37-3-1: 120 down the far side the picture trembles a third time: teeth come out of the ground in front of him, down to the foot, and the block falls on the summit behind him again; he has to stand still, about 2 s | Third, SlopeTeeth, BlockTeeth2 | ADDED |
| A2 | A37-3-2: the ceiling goes up, the picture trembles again, only half as long, and it comes down a second time and lies 0.3 s; who follows it up at once is caught on the climb | Ceiling | ADDED |

#### 037·4 · Rolling Hills

Why harder: In the reference he may stand between the hills as long as he likes, and once the third hill has passed below him the stage is over but for a climb. Ours teaches the same calm (a hill never kills), and then the hill comes back with the teeth at its heel: he who waits for it to sink is caught, he who goes on is not. The last slope invites a big jump over the door; the way in is to walk down.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R37-4-1: near the top of the first hill the hill darts back from under him and bares three teeth at its far foot | HillA, TeethA | RETAINED |
| R2 | R37-4-2: with his first step onto the second hill the third one, far ahead, swells for a moment: a feint | HillC | RETAINED |
| R3 | R37-4-3: 0.49 s later it is the second hill that slides away under him, over a row of teeth | HillB, TeethB | RETAINED |
| R4 | R37-4-4, -6: once he is over the teeth the third hill runs at him, lifts him and passes below him; a hill never kills | HillC | RETAINED |
| R5 | R37-4-5: in front of the last hill it grows, from 80 to 320 high, lifts him and half covers the door | HillD | RETAINED |
| R6 | R37-4-7, -8, -9: only the teeth and the open sides kill, the door is real, every life starts from nothing | TeethA, TeethB, @terrain, @exit | RETAINED |
| A1 | A37-4-1: the third hill does not sink where it stops: it comes back once, and brings the teeth of the second hill along at its heel | HillC, Heel, TeethB | ADDED |
| A2 | A37-4-2: the ground behind the door is no landing place: over it a row of teeth comes up | TeethD | ADDED |

#### 037·5 · There Goes the Door

Why harder: In the reference the way back asks for one thing, speed, and whoever keeps tapping Jump has it. Ours asks once for a step instead of a hop, and stops the ceiling just when he starts to count on its pace.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R37-5-1: five peaks, four valleys, all 45°, under a ceiling of the same shape; on the way out nothing happens at all | @terrain | RETAINED |
| R2 | R37-5-2: ten points before the last peak the door shrinks away in 0.2 s, 130 pt from him | Exit | RETAINED |
| R3 | R37-5-3, -5: 0.2 s later it grows again exactly where he started, and that one is real | Exit | RETAINED |
| R4 | R37-5-4: once the door has moved, the whole ceiling comes down at 51 pt/s and shuts the corridor; whoever only walks is too slow, whoever hops is not | Ceiling | RETAINED |
| R5 | R37-5-6: both sides of the room are open, and leaving it kills | @terrain | RETAINED |
| A1 | A37-5-1: in the third valley, plain ground on the way out, two teeth come up on the way back: here he may not land, he has to walk down first and jump from the slope | Teeth | ADDED |
| A2 | A37-5-2: half way down the ceiling stops for a second, as if that were all; then it comes on twice as fast | Ceiling | ADDED |

#### 038·1 · All at Once

Why harder: In the reference the ramp is his once the ball has gone by. Ours takes back the relief behind the ball with one more thing to look out for. In the reference the saws are all alike and all harmless, so once he knows it only the gaps count, and the stair lets him rest on every row of teeth. Ours keeps one real saw among the false ones, which he can tell by looking, and takes the last step away from him who rests on it. Reference: from tile to tile over the bare ones, then back against the way he wants to go, and wait. Ours turns the lesson of the stairs round once, just where it has become a habit, and the safe place under the ceiling is only lent. In the reference the lower corridor asks for one jump and the ladder is a rest. Ours asks for a second jump, with its own rhythm, while the wall still pushes, and one of the planks is no place to stand. In the reference the way through the tunnel is a rest, and once the teeth are in, the door is his. Ours closes the tunnel behind him, so that he comes into the last room at a run and has to stop there at once, and the teeth come a second time for him who was only waiting for them to go.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | part A: R38-P1-1: with his first step to the right the teeth in front of him come towards him, 75 pt/s, and stop in his way | AFront | RETAINED |
| R2 | part A: R38-P1-2: 1.3 s later the teeth behind him shoot after him, 578 pt/s, along the floor to the foot of the ramp and into it | ABehind | RETAINED |
| R3 | part A: R38-P1-3: 50 pt in front of the ramp he crosses a line and a big ball drops through the hole in the ceiling, bounces off the ramp near its top and flies down close over it; who stands on the lower half of the ramp has it pass over his head | ABall | RETAINED |
| R4 | part A: R38-P1-5, -6: no wall on the left, out of the picture is death; one ramp of 45 degrees, its flat top is quiet | @terrain | RETAINED |
| A1 | part A: A38-2: once the ball has been, a step further up the slope brings three teeth out of it 70 pt in front of him, for one second, once a life | ATeeth | ADDED |
| R5 | part B: R38-P2-1, -2: with his first step after the flag a ring of six saws begins to turn, 30 degrees a second, from the same place in every life | BRing | RETAINED |
| R6 | part B: R38-P2-3, -4: the saws do nothing; the two gaps between them kill | BRing | RETAINED |
| R7 | part B: R38-P2-5: the switch low on the left wall is a trap: when he comes near it the floor opens towards it, 600 pt/s | Switch1B, BFloor | RETAINED |
| R8 | part B: R38-P2-6: the teeth on the pit's floor and on every step carry him | BTeeth0, BTeeth1, BTeeth2, BTeeth3 | RETAINED |
| R9 | part B: R38-P2-7: the bare piece right behind the teeth of a step kills | BBare, BBareLast | RETAINED |
| A2 | part B: A38-P2-1: the last step goes down half a second after he has landed on it | BLast | ADDED |
| A3 | part B: A38-P2-2: one of the six saws is a real one; it is the only one that turns on itself | BRing | ADDED |
| R10 | part C: R38-P3-1: on the top step the teeth carry him, and the bare tile behind them kills; nothing shows it | CRow1, CGround, CRow2 | RETAINED |
| R11 | part C: R38-P3-9: the pit in front of the block kills | @terrain | RETAINED |
| R12 | part C: R38-P3-3, -4, -5: once he is past the middle of the block, its top layer goes up with him, 150 pt/s for a second, then 300, and stays up | CSlab, CRest | RETAINED |
| R13 | part C: R38-P3-6, -7, -8: just after it gets faster, teeth come out of the whole ceiling for 0.9 s, except over the first tile: he has to go back at once | CTeeth | RETAINED |
| R14 | part C: R38-P3-10: the way under the slab leads nowhere; ours gives way under him | CCellar, CFoot, CStub, CTop | RETAINED |
| A4 | part C: A38-C-1: the last row before the pit is turned round: the bare tile in front of it is safe, the teeth are real | CRow3 | ADDED |
| A5 | part C: A38-C-2: 0.8 s after the teeth have gone in, the first tile falls, with him if he is still on it | CFirst | ADDED |
| R15 | part D: R38-P4-1: a switch in the floor opens the barrier right behind it | Switch1D, DBarrier | RETAINED |
| R16 | part D: R38-P4-2, -3, -4, -5: the piece of wall he has walked under gets teeth, drops behind him after 0.5 s and runs at 450 pt/s; its teeth do nothing, it pushes him, standing, to the end of the floor and into the shaft | DWall, DWallTeeth | RETAINED |
| R17 | part D: R38-P4-6, -7, R38-P5-8: from half a second after that switch Right kills, pressed or still held, in all three corridors | DNoRight | RETAINED |
| R18 | part D: R38-P4-9, -10: he falls past a switch in the shaft, and from then on Jump kills too; only Left is free | Switch2D, DNoJump | RETAINED |
| R19 | part D: R38-P4-11: the switch on the ceiling is bait: only the jump that kills could reach it | Switch3D | RETAINED |
| R20 | part D: R38-P4-12, R38-P5-1: the last tile of the middle floor is only a picture | DTile | RETAINED |
| R21 | part D: R38-P5-2, -3, -4, -9: he falls past a switch; Jump is free again, and a wall as high as the corridor pushes him right at 300 pt/s to the ladder and shuts the way back | Switch4D, DPush | RETAINED |
| R22 | part D: R38-P5-5, -6, -7: half a saw comes up in his way, 0.6 s after the switch; one jump clears it, neither early nor late | DSaw | RETAINED |
| R23 | part D: R38-P5-10, -11: a ladder of five thin planks up to the pillar | DPlank4, DPlank5 | RETAINED |
| A6 | part D: A38-D-1: teeth come up behind the saw while he is over it and the wall still pushes; two jumps at once end in them | DTeeth | ADDED |
| A7 | part D: A38-D-2: the third plank gives way half a second after he has landed on it, the two below go with it, and teeth wait at the foot | DPlank3, DPlank1, DPlank2, DFootTeeth | ADDED |
| A8 | part D: A38-D-3: a last switch at the foot of the ladder, which the wall pushes him onto, makes Right free again | Switch5D | ADDED |
| R24 | part E: R38-P6-2, -3: the door below the pillar looks like the end of the level and kills him who goes in; he has to go over it | EDoor | RETAINED |
| R25 | part E: R38-P6-1: while he comes down behind the pillar the foot of the wall sinks away over its whole length and leaves a tunnel one tile high | ETunnel | RETAINED |
| R26 | part E: R38-P6-5, -7: as he comes out of the tunnel the teeth rise in front of the second door, for 1.39 s | ETeeth | RETAINED |
| R27 | part E: R38-P6-6: 0.43 s after the teeth the floor in front of them slides away for good, wherever he is | EHole | RETAINED |
| R28 | part E: R38-P6-8: the second door is the real one | @exit | RETAINED |
| A9 | part E: A38-E-1: the tunnel shuts again behind him, piece by piece from the left, a little slower than he runs; the reference's run is quiet | EShut0, EShut1, EShut2, EShut3, EShut4, EShut5, EShut6, EShut7 | ADDED |
| A10 | part E: A38-E-2: the teeth go in, and after 0.35 s they come once more, for 0.5 s; then they are gone for good | ETeethAgain | ADDED |
| A11 | a flag where two parts meet; the reference has none | FB, FC, FD, FE | ADDED |
<!-- generated:end mapping -->

## Solutions and wrong routes

<!-- generated:begin routes -->
#### 037·1 · Roll Call

Solution: `to 470 · dir 0 · wait 124 · jump 20 · grounded · to 276 · wait 4 · to 360 · dir 0 · wait 45 · to 188 · jump 20 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Left | Ball1, Ball2 |
| stop where the big ball comes down again | Ball1 |
| stand safe under the arcs | Ball1, Ball2, Small |
| over the small ball and straight to the door | Ball3 |
| back down too far | Ball3, Ball1 |
| walk to the door after ball 3 | Teeth |
| jump for the door from below the edge | Teeth |

#### 037·2 · Drifting Apart

Solution: `to 675 · hop · hop · wait 14 · dir 0 · wait 190 · dir l · to 176 · hop · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk on over the split without a jump | Left, Right |
| stop where it comes apart | Saw, Right |
| back down to where he came from | Saw |
| over both tops and wait on the way down | TeethOut |
| across the gap and wait below the top | TeethIn |
| over the top and on, down the other side | Left |
| the mountain is gone, run for the door | Tile |

#### 037·3 · Mind Your Head

Solution: `dir l · to 1008 · dir 0 · wait 12 · dir r · to 1150 · dir 0 · wait 185 · dir l · to 456 · dir 0 · wait 125 · dir l · clear 400`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Left | Ceiling |
| stand still at the first warning | Ceiling |
| run back out of the picture | Ceiling |
| up again as soon as it opens | Ceiling |
| stand still on the summit | Block |
| run on at the third warning | Block, Third, SlopeTeeth |
| run back at the third warning | Block, Third |

#### 037·4 · Rolling Hills

Solution: `to 122 · jump 20 · grounded · to 366 · jump 20 · grounded · dir 0 · wait 20 · dir r · clear 500`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Right | HillA |
| onto the second hill, and rest on its top | HillC, HillB |
| jump off its foot at the feint | HillC, HillB |
| stay calm and wait until the third hill is gone | HillC, Heel |
| walk on a little and wait there | HillC, Heel |
| jump from the last slope over the door | HillD, TeethD |
| jump all the way | TeethD |

#### 037·5 · There Goes the Door

Solution: `dir l · to 175 · dir r · to 330 · hop 12 · to 560 · hop 12 · to 715 · hop 12 · wait 5 · hop 12 · wait 5 · hop 12 · wait 5 · hop 12 · clear 400`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| on through the open side after the door that has gone | Exit |
| only walk on the way back | Ceiling, Teeth |
| land in the third valley as in the others | Teeth |
| walk through the third valley | Teeth |
| take the rest of the ceiling for its end | Ceiling |
| run from the ceiling, back to the first end | Ceiling |
| hop on past the second door | Exit |

#### 038·1 · All at Once

Solution: `dir r · to 348 · jump 20 · to 620 · dir 0 · grounded · wait 65 · dir r · to 728 · dir 0 · wait 55 · to 870 · flag FB · to 930 · dir 0 · wait 225 · to 962 · dir r · to 1090 · dir 0 · grounded · wait 10 · to 1140 · jump 2 · dir r · to 1188 · dir 0 · grounded · wait 10 · to 1200 · jump 2 · dir r · to 1256 · dir 0 · grounded · wait 10 · to 1284 · jump 2 · dir r · to 1352 · dir 0 · grounded · wait 6 · jump 2 · dir r · flag FC · to 1512 · dir 0 · grounded · wait 10 · jump 2 · dir r · to 1594 · dir 0 · grounded · wait 10 · to 1652 · dir 0 · grounded · wait 10 · jump 2 · dir r · to 1738 · dir 0 · grounded · wait 10 · jump 2 · dir r · to 1844 · dir 0 · grounded · wait 10 · to 2002 · wait 15 · to 1856 · dir 0 · wait 75 · dir r · to 2200 · flag FD · dir r · to 2650 · dir 0 · wait 140 · grounded · wait 10 · to 2282 · dir 0 · grounded · wait 66 · jump 2 · grounded · wait 12 · jump 2 · grounded · wait 45 · jump 2 · wait 4 · grounded · wait 10 · jump 2 · wait 4 · grounded · wait 10 · jump 2 · wait 4 · grounded · wait 10 · jump 2 · wait 4 · grounded · wait 10 · jump 2 · wait 4 · grounded · wait 10 · dir r · to 3138 · flag FE · dir 0 · grounded · to 3158 · dir r · jump 20 · grounded · dir r · to 4102 · dir 0 · wait 125 · dir r · to 4144 · jump 20 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| part A: hold Right | AFront |
| part A: jump over the teeth much too early | AFront |
| part A: wait for the teeth in front to stop, then stand behind them | ABehind |
| part A: up the ramp without a stop | ABall |
| part A: stop too high on the ramp | ABall |
| part A: go on while the ball is still above him | ABall |
| part A: go on up as soon as the ball is gone | ATeeth |
| part A: hop up after the ball | ATeeth |
| part A: out of the picture on the left | – |
| part B: hold Right | BRing |
| part B: wait until a gap is on top and drop into it | BRing |
| part B: down the middle while the saw that turns is below | BRing |
| part B: to the switch | Switch1B, BFloor |
| part B: off the teeth of the first step | – |
| part B: rest on the last step | BLast |
| part C: hold Right | – |
| part C: over the first teeth, onto the bare tile | – |
| part C: from teeth to teeth once more | – |
| part C: ride up standing | CTeeth |
| part C: turn round only when the teeth are out | CTeeth |
| part C: turn round and run off the left end of the slab | CSlab |
| part C: walk on as soon as the slab has stopped | CTeeth |
| part C: off the left end and in under the slab | CCellar |
| part C: stay on the first tile | CFirst |
| part D: hold Right through the barrier | DNoRight |
| part D: walk on after the wall has dropped | DNoRight |
| part D: jump for the switch on the ceiling | DNoJump |
| part D: turn round in the middle corridor | DNoRight |
| part D: let the wall do it all | DSaw, DPush |
| part D: jump too early | DSaw, DPush |
| part D: two jumps at once | DTeeth, DPush |
| part D: one jump and rest | DTeeth, DPush |
| part D: rest on the third plank | DFootTeeth, DPlank3 |
| part E: off the pillar and into the door | EDoor |
| part E: have a look at the tunnel first | EShut4 |
| part E: turn round in the tunnel | EShut0 |
| part E: run on | ETeeth |
| part E: over the hole, never mind the teeth | ETeeth |
| part E: go when the teeth go in | ETeethAgain |
| part E: wait for the teeth and walk | EHole |
<!-- generated:end routes -->

## Evidence (tests, device, validator)

<!-- generated:begin evidence -->
Test run: `tests/output/batch09_in_parts.json` · 2026-12-24T02:02:44 · Godot 4.7.2-stable (official) · 767 tests · 28145 checks · 0 failed · 1 skipped · 3182.9 s · scope batch (in parts)

Device replay (state-based, `qa_app.py play`): 6/6 stages cleared first try, 0 time stretch, avg FPS 59.2–59.6 (device_play_33-38.json)

Validator: 0 errors · 0 warnings · 2 info (report-only)

| Stage | Code | Severity | Message |
|---|---|---|---|
| l037_s05 | EXIT_TOO_CLOSE | info | exit within 2 tiles of spawn (a moving door ends there) |
|  | SCHEMA_STAGE_COUNT | info | 1 stages (guideline is 5) |
<!-- generated:end evidence -->

## Feasibility probes (report only)

<!-- generated:begin feasibility -->
Report only (`tools/levels/feasibility_probe.gd`): after each step where Nib stands, *pause* = stop 2 s and finish the script, *run* = hold toward the exit. stuck = the scripted rest no longer clears (a timed-script desync or a softlock: a human checks which); blocked = alive at a wall (informational); bypass = a run-on clears while the skipped steps still held a jump / wait / aim.

| Stage | Probes | Pause: cleared / died / stuck | Run: died / blocked / cleared | Findings |
|---|---|---|---|---|
| 037·1 | 6 | 3 / 2 / 1 | 6 / 0 / 0 | pause-stuck after step 10 'to 188' |
| 037·2 | 5 | 2 / 2 / 1 | 5 / 0 / 0 | pause-stuck after step 7 'to 176' |
| 037·3 | 4 | 3 / 1 / 0 | 4 / 0 / 0 | – |
| 037·4 | 5 | 2 / 3 / 0 | 4 / 0 / 1 | BYPASS run-on after step 5 'grounded' clears; skipped: wait 20 |
| 037·5 | 10 | 4 / 6 / 0 | 7 / 0 / 3 | BYPASS run-on after step 8 'hop 12' clears; skipped: wait 5, hop 12, wait 5, hop 12, wait 5, hop 12<br>BYPASS run-on after step 10 'hop 12' clears; skipped: wait 5, hop 12, wait 5, hop 12<br>BYPASS run-on after step 12 'hop 12' clears; skipped: wait 5, hop 12 |
| 038·1 | 41 | 30 / 10 / 1 | 32 / 5 / 4 | pause-stuck after step 130 'to 4144'<br>BYPASS run-on after step 114 'grounded' clears; skipped: wait 10 |
<!-- generated:end feasibility -->

## Decisions (hand-written)

2026-12-23 (owner): follow the reference and make it harder; no stop at the design gate from Level 033 on; one report at the end.

## Handoff (hand-written)

See [HANDOFF_BATCH_09.md](HANDOFF_BATCH_09.md).
