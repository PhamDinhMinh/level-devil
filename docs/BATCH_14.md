# Batch 14 · Level 044

One file per batch (Phase 4.2.1). Sections between `generated` markers are written by
`python3 tools/levels/batch_report.py <A-B> --doc docs/BATCH_14.md`: never edit them by hand. Edit the
spec (`tools/levels/batch*/lNNN.py`) or rerun the tests, then regenerate. `--check` fails when the
doc no longer matches the spec and the latest runs.

Rules live in one place and are linked, not repeated: [CLAUDE.md](../CLAUDE.md) (no cloud storage, git),
[LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md) (Reference-first, VTC, gates),
[templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

## Research notes (hand-written)

The reference was played by the **owner** on 2026-12-24 and recorded passively; cleared through the door, no stage with Skip.

| Level | Measured notes | Spec | Tests |
|---|---|---|---|
| 044 | [batch14_l44_measured.md](research/batch14_l44_measured.md) | **5 / 5, draft** | suites 18, 19, 27, 35, 55 |

Captures stay on the home Mac (`~/qaplay-runs/batch13/`), never in git or a cloud drive.

## Overview

<!-- generated:begin overview -->
| Level | Name | Reference | Goal |
|---|---|---|---|
| 044 | Insert Coin | reference L44 | Three buttons. Find out what they do today. |

| Stage | Name | Tier | Par (s) | Deaths exp. | Bot clear (s) | Narrowest window (f) | R | A | Wrong routes |
|---|---|---|---|---|---|---|---|---|---|
| 044·1 | Two Paddles | D7 | 26.0 | 10–22 | 19.28 | – | 6 | 5 | 7 |
| 044·2 | Centre of Attention | D7 | 28.0 | 12–25 | 21.95 | – | 4 | 4 | 7 |
| 044·3 | Loud Engine | D7 | 29.0 | 12–30 | 22.17 | – | 3 | 4 | 6 |
| 044·4 | One Small Step | D7 | 40.0 | 20–40 | 31.55 | – | 5 | 5 | 7 |
| 044·5 | Break Out | D7 | 23.0 | 20–45 | 17.68 | – | 3 | 4 | 7 |
<!-- generated:end overview -->

## Reference → ours (R/A mapping)

<!-- generated:begin mapping -->
#### 044·1 · Two Paddles

Why harder: In the reference he flies the same path in every life, so six heights learnt by heart are enough. In ours he steers himself: every touch is a choice of three, less the one he took last there, and paddle, saw and door answer that choice.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R44-1-1: he hangs in the middle of the field until the first button, then he is the ball | Ball | RETAINED |
| R2 | R44-1-2: Left and Right move both paddles, one up and the other down, at 200 pt/s; Jump does nothing | PaddleL, PaddleR | RETAINED |
| R3 | R44-1-3, -9: straight lines, floor, ceiling and the fronts of the paddles throw him back; whoever gets past a paddle ends in the teeth of the wall | Ball, TeethL, TeethR, @terrain | RETAINED |
| R4 | R44-1-6: on his way to the second hit both paddles lose a quarter of their length | PaddleL, PaddleR | RETAINED |
| R5 | R44-1-7: a third of a paddle grows teeth | PaddleL, PaddleR | RETAINED |
| R6 | R44-1-8, -10: in the end the door lies sideways on the front of a paddle and goes up and down with it | LyingDoor, @exit | RETAINED |
| A1 | The spot decides the way: the upper third of a paddle sends him up, the lower third down, the middle straight on; the first button decides the side of the serve. In the reference every life flies the same path (R44-1-4) | Ball | ADDED |
| A2 | The teeth come out on both paddles, exactly where he touched them last: never the same third twice running | PaddleL, PaddleR | ADDED |
| A3 | From the second hit on a saw sits in the middle of the field at the height at which he last came through: over it or under it, but not the same way again | MidSaw | ADDED |
| A4 | The door hangs where he touched last, on whichever side that was. As he comes through the middle towards it, it slides to the end he is not aiming at, once, and his teeth are back where it hung. It only goes where it can still be met | LyingDoor | ADDED |
| A5 | Every hit makes him faster, 220 to 320 pt/s across | Ball | ADDED |

#### 044·2 · Centre of Attention

Why harder: In the reference one finger on Right is enough for everything that flies, and the one thing to know (stand at the top right when the wheels come) is learnt by dying there. Ours has no place and no direction that is right: each kind has one rule, and he has to read which kind it is.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R44-2-1, -2, -3: he runs round a ring nobody has explained, his feet to the middle, one round in 4 s; Left is anticlockwise everywhere, he stands at once, Jump does nothing, and nothing begins before he runs | Ring, @terrain, @spawn | RETAINED |
| R2 | R44-2-4, -5: small ones fly out of the middle to the place where he is at that moment: whoever runs on is gone when they come | Chasers | RETAINED |
| R3 | R44-2-6: big wheels come slowly and stay at the rim, in his way (there: at four fixed places; ours: see A3) | Wheels | RETAINED |
| R4 | R44-2-9: at the end the door comes out of the middle and stands on his ring | Exit, Door | RETAINED |
| A1 | the cogs think ahead: they fly to where he will be if he goes on as he does. Running round and round, which clears the whole reference up to the wheels, runs into the first one; standing still does not help either, then it flies to where he stands. Every time he has to change his mind | Leaders | ADDED |
| A2 | two cogs at once, to both sides of him: now standing still is right, and half a second later a small one comes for whoever still stands. Left or right, both are free | Forks, After | ADDED |
| A3 | the wheels fly to where he is, not to fixed places: he puts up his own walls. Always a step on in one direction and they stand in a heap; a round in between and he sits in a cell. Then they roll, against the way he ran last, and small ones fly at whoever waits | Wheels, Hurry | ADDED |
| A4 | two holders, and the door goes to the one he is farther away from; when he comes near it leaves once more, through the middle, to the other side | Door | ADDED |

#### 044·3 · Loud Engine

Why harder: In the reference the cogs run off a list and the door comes after 12.5 s to whoever hangs still. Here the cogs listen to him, the door has to be freed by leading one cog into another, and then it runs; and every edge he uses is gone.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R44-3-1…4: he is a ship: Left / Right turn him, Jump pushes him the way his head points, he brakes slowly by himself, the edges join | Ship | RETAINED |
| R2 | R44-3-5…7: four cogs near the corners drift off with his first button; after some seconds one of them grows large | Field | RETAINED |
| R3 | R44-3-8: a small door flies about in the field, turning, and takes him out of the air | Field, @exit | RETAINED |
| A1 | Every push is heard: the nearest small cog turns to the place he pushed at. Three seconds of silence, and it comes to look | Field | ADDED |
| A2 | The door does not come by itself: it is in the large cog, which follows him. He has to lead it into a small one, and that breaks both | Field | ADDED |
| A3 | An edge lets him through once: when he is through, teeth close it and the one opposite | TeethLeft, TeethRight, TeethTop, TeethBottom | ADDED |
| A4 | The door runs from him, along the edges into a corner; the first time he is on it, it dashes out over the nearest edge and in on the other side | Field, @exit | ADDED |

#### 044·4 · One Small Step

Why harder: The reference has one switch and one way, and whoever knows the chain once flies it. Ours has two switches, each opens the way the other one does not lead to, and nothing runs off a tape: the pass, the wall, the cannon and the door wait for what he does.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R44-4-1 to -4: he is a lander. Left / Right turn him, Jump pushes him towards his head, left alone he sinks slowly. Rock never hurts him, however he meets it; single teeth do | Ship, @terrain, ToothIsland, ToothSlab, ToothSlab2, ToothRoof, ToothPocket, ToothRock, ToothCeiling, ToothShaftLeft, ToothShaftRight | RETAINED |
| R2 | R44-4-5, -6: the switch on the floor of the chamber steps aside when he comes down to it; pressed, it opens the roof of the door's shaft | SwitchLow, Hatch | RETAINED |
| R3 | R44-4-7: a second later the way out of the chamber is only half as wide | Plug | RETAINED |
| R4 | R44-4-8: a wall crosses the chamber and shoves him into a column of teeth (reference: 3 s after the press; ours: as soon as he takes off) | Wall, GateTeeth | RETAINED |
| R5 | R44-4-9: high on the side of the start a slab lifts him out of the room (reference: whoever flies there; ours: the shelf with the second switch) | Shelf | RETAINED |
| A1 | A44-4-1: a second switch on the shelf over the start opens a gate at the foot of the shaft: over the top or through the chamber, both lead to the door | SwitchHigh, Gate | ADDED |
| A2 | A44-4-2: above and below the island there is a pass; the one he comes to first closes, the other one stays open | PassHigh, PassLow | ADDED |
| A3 | A44-4-3: a cannon on the far wall slides after him and fires at the height he is going to have. Under the edge of the roof it cannot see him | Gun | ADDED |
| A4 | A44-4-4: the door steps to the other side of its shaft just before he is there, and teeth come up where it stood, whichever way he came in | Exit, DoorTeeth | ADDED |
| A5 | A44-4-5: straight up from the start hang two teeth under the shelf | ShelfTeeth | ADDED |

#### 044·5 · Break Out

Why harder: The reference is a tape: one path, learnt by heart, and at the end a long wait until it crosses the last brick. Here he chooses with every touch where the next hole is, and what comes out of the wall comes at the place he chose.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R44-5-1, -2: he stands on a flat paddle over teeth; the first Left or Right sends him off, then the two buttons move the paddle | Ball, Pad, Teeth, @terrain | RETAINED |
| R2 | R44-5-5, -9: three rows of bricks, a brick he touches is out of the wall and throws him back; the door hangs upside down on the ceiling behind it | RowTop, RowMid, RowLow, @exit | RETAINED |
| R3 | R44-5-6: with the first brick of the middle row the paddle gets a quarter shorter | RowMid, Pad | RETAINED |
| A1 | He can aim: the spot on the paddle decides his way (straight up from its middle, 55 degrees from its ends), and the first button says to which side he starts. In the reference his path is the same in every life (R44-5-1, -4) | Ball, Pad | ADDED |
| A2 | Lowest row: a brick that is hit is not gone, it comes down slowly. Hit it again, or it breaks a piece off the paddle | RowLow, Pad | ADDED |
| A3 | Middle row: a saw comes out of the hole after him and goes to where he comes down, 0.7 s behind him. Who sends him back the way he came sends him into it; a paddle that stays loses a piece | RowMid | ADDED |
| A4 | Top row: the door runs from the hole. The first one sends it to the end of the other side, and teeth stay where it hung; a hole on that side too sends it back to the middle, where it stays | RowTop, Runaway | ADDED |
<!-- generated:end mapping -->

## Solutions and wrong routes

<!-- generated:begin routes -->
#### 044·1 · Two Paddles

Solution: `press r · wait 4 · press 0 · meet 6 · meet -48 · meet 48 · meet -10 · meet -38 · meet -48 641 · meet 48`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| serve and wait | Ball |
| hold one button | Ball |
| the way of the reference: any place on the paddle will do | PaddleR |
| the end of the paddle that is about to go | Ball |
| back through the middle the way he came | MidSaw |
| straight at the door | LyingDoor |
| late for the door, on the teeth | LyingDoor |

#### 044·2 · Centre of Attention

Solution: `press r · wait 235 · press 0 · wait 40 · press r · wait 38 · press 0 · wait 39 · press r · wait 39 · press 0 · wait 109 · press r · wait 40 · press 0 · wait 56 · press r · wait 40 · press 0 · wait 56 · press r · wait 38 · press 0 · wait 40 · press r · wait 20 · press 0 · wait 37 · press r · wait 20 · press 0 · wait 37 · press r · wait 20 · press 0 · wait 37 · press r · wait 30 · press 0 · wait 123 · press l · rim 30 · press 0 · wait 54 · press l · rim 353 · press r · rim 135 · press 0 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| one step, then he looks what happens | Chasers |
| round and round: the way that clears the reference | Leaders |
| he sets off as the two come | Forks |
| he stays where the two have spared him | After |
| a whole round while the wheels come | Wheels |
| he goes on into his own heap | Wheels, Door |
| he waits at a holder until the door comes to him | Door, Hurry |

#### 044·3 · Loud Engine

Solution: `ship 775 189 30 150 · hang 845 366 60 · ship -460 288 30 150 · ship 317 179 30 240 · hang 641 242 60 · ship 936 203 30 190 · ship 752 282 30 190 · clear 300`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hang still at the left and let the door come (this clears the reference) | Field |
| turn on the spot and look round | Field |
| straight up over the edge, and again | TeethTop |
| after the door over the right edge, and later out there again | TeethRight |
| rest in front of the large cog | Field |
| break it, then wait for the door on the other side | Field |

#### 044·4 · One Small Step

Solution: `wait 30 · ship 1060 330 40 120 · hang 1012 286 70 · ship 1030 140 40 100 · ship 780 120 40 · hang 570 250 90 · hang 570 440 150 · hang 680 470 80 · wait 80 · hang 560 440 50 · ship 545 320 40 130 · hang 450 250 60 · hang 392 226 70 · ship 330 120 30 120 · hang 170 120 60 · ship 168 260 30 80 · hang 220 440 100 · hang 250 470 60 · wait 100`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| straight up into the teeth under the shelf | – |
| stay on the shelf after the switch | Shelf |
| take off from the switch and hang there | Wall |
| fly steadily along the roof | Gun |
| the way that clears the reference: over the top, then straight down on the door | DoorTeeth |
| through the gate, but too late | Gate |
| through the gate and straight on to the door | DoorTeeth |

#### 044·5 · Break Out

Solution: `press r · wait 4 · press 0 · meet 45 · meet -50 · meet 45 · meet 20 · meet 40 · meet 40 · meet -35 · meet -35 · clear 300`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| the way of the reference: just be under him, with the middle of the paddle | RowMid |
| starts him and looks on | Ball |
| keeps the first button held | Ball |
| sends him back up the way he came, into the saw | RowLow, RowMid |
| the left half is open: over the wall straight to where the door hung | RowTop, Runaway |
| the right half is open, and back into the last saw | RowMid, Runaway |
| always to the same side | RowMid |
<!-- generated:end routes -->

## Evidence (tests, device, validator)

<!-- generated:begin evidence -->
Test run: `tests/output/scope_batch.json` · 2026-12-24T20:44:28 · Godot 4.7.2-stable (official) · 952 tests · 34335 checks · 0 failed · 1 skipped · 270.3 s · scope batch

Device replay (state-based, `qa_app.py play`): 5/5 stages cleared first try, 0 time stretch, avg FPS 56.3–59.6 (device_play_44.json)

Validator: 0 errors · 0 warnings · 7 info (report-only)

| Stage | Code | Severity | Message |
|---|---|---|---|
| l044_s01 | SPAWN_NO_GROUND | info | nothing to stand on at spawn (648.0, 342.0) (a ride holds him) |
| l044_s01 | EXIT_UNREACHABLE | info | no static jump path to exit (1104.0, 348.0); dynamic: bot-verified (Ball: suite 19 plays the solution) |
| l044_s02 | EXIT_UNREACHABLE | info | no static jump path to exit (648.0, 352.0); dynamic: bot-verified (Ring, Chasers, Leaders, Forks, After, Wheels, Hurry, Door: suite 19 plays the solution) |
| l044_s03 | SPAWN_NO_GROUND | info | nothing to stand on at spawn (648.0, 362.0) (a ride holds him) |
| l044_s03 | EXIT_UNREACHABLE | info | no static jump path to exit (960.0, 194.0); dynamic: bot-verified (Ship, Field: suite 19 plays the solution) |
| l044_s05 | SPAWN_NO_GROUND | info | nothing to stand on at spawn (648.0, 492.0) (a ride holds him) |
| l044_s05 | EXIT_UNREACHABLE | info | no static jump path to exit (648.0, 120.0); dynamic: bot-verified (RowTop, RowMid, RowLow, Runaway, Ball: suite 19 plays the solution) |
<!-- generated:end evidence -->

## Feasibility probes (report only)

<!-- generated:begin feasibility -->
Report only (`tools/levels/feasibility_probe.gd`): after each step where Nib stands, *pause* = stop 2 s and finish the script, *run* = hold toward the exit. stuck = the scripted rest no longer clears (a timed-script desync or a softlock: a human checks which); blocked = alive at a wall (informational); bypass = a run-on clears while the skipped steps still held a jump / wait / aim.

| Stage | Probes | Pause: cleared / died / stuck | Run: died / blocked / cleared | Findings |
|---|---|---|---|---|

Not probed yet: 044
<!-- generated:end feasibility -->

## Decisions (hand-written)

No design gate from Level 033 on (owner, 2026-12-23). The choices made without asking are in [HANDOFF_BATCH_14.md](HANDOFF_BATCH_14.md) and in the "decisions" of each stage.

## Handoff (hand-written)

[HANDOFF_BATCH_14.md](HANDOFF_BATCH_14.md).
