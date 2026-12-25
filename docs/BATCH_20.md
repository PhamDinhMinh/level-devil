# Batch 20 · Level 049 "Déjà Vu" (our own design)

One file per batch (Phase 4.2.1). Sections between `generated` markers are written by
`python3 tools/levels/batch_report.py <A-B> --doc docs/BATCH_20.md`: never edit them by hand. Edit the
spec (`tools/levels/batch*/lNNN.py`) or rerun the tests, then regenerate. `--check` fails when the
doc no longer matches the spec and the latest runs.

Rules live in one place and are linked, not repeated: [CLAUDE.md](../CLAUDE.md) (no cloud storage, git),
[LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md) (Reference-first, VTC, gates),
[templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

## Research notes (hand-written)

No reference: the reference game ends at its Level 46 (Level 050, [BATCH_16.md](BATCH_16.md)). The level is our own design. Its first version
([batch17_l049_design.md](research/batch17_l049_design.md)) was not accepted by the owner after the hand play of 2026-12-25; this is the rework:
[BATCH_17_20_REWORK_PROPOSAL.md](BATCH_17_20_REWORK_PROPOSAL.md), [BATCH_17_20_REWORK_BUILD.md](BATCH_17_20_REWORK_BUILD.md). The map rows are O rows (OWN).

| Level | Design | Spec | Tests |
|---|---|---|---|
| 049 | [rework, §3](BATCH_17_20_REWORK_BUILD.md) | **5 / 5, draft** | suites 18, 19, 27, 35, 61 |

## Overview

<!-- generated:begin overview -->
| Level | Name | Reference | Goal |
|---|---|---|---|
| 049 | Déjà Vu | own design (Batch 17–20, no reference) | The room forgets nothing. Least of all him. |

| Stage | Name | Tier | Par (s) | Deaths exp. | Bot clear (s) | Narrowest window (f) | R | A / O | Wrong routes |
|---|---|---|---|---|---|---|---|---|---|
| 049·1 | Right Behind You | D6 | 16.0 | 6–12 | 9.37 | 9 | 0 | 3 | 3 |
| 049·2 | Stepping Stones | D6 | 30.0 | 5–20 | 11.75 | 11 | 0 | 2 | 1 |
| 049·3 | Burnt Bridges | D5 | 16.0 | 6–12 | 13.18 | 16 | 0 | 4 | 2 |
| 049·4 | Not You | D6 | 16.0 | 6–12 | 13.57 | 12 | 0 | 4 | 2 |
| 049·5 | Family Reunion | D7 | 22.0 | 12–20 | 9.50 | 10 | 0 | 5 | 2 |
<!-- generated:end overview -->

## Our rules (O mapping)

<!-- generated:begin mapping -->
#### 049·1 · Right Behind You

Why harder: A ghost that goes ahead and springs the traps is a gift, until it turns round. Then the thing he runs from is the only one who can open the gate.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | his last life runs ahead of him and sets off what killed him; where he died it turns round and comes back at him, deadly; from the spawn it follows his own steps and gets nearer whenever he stops | Ghost | OWN |
| O2 | a tile of the floor goes under his feet, teeth come up in front of him: what the ghost has set off is over when he comes | Tile, Teeth | OWN |
| O3 | the gate before the door is open only while somebody stands on the switch before it: it shuts in front of whoever runs on from the switch; the one behind him opens it | Gate | OWN |

#### 049·2 · Stepping Stones

Why harder: The wall is too high and the pit too wide for anybody who will not die. When he has understood that, what he has built gets up and comes after him.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | every death leaves a stone Nib: a step up the wall, a stone in the pit; past the pit they wake and leap after him, and one of them is the step to the door | Stones | OWN |
| O2 | teeth at the foot of the wall for whoever stands there | FootTeeth | OWN |

#### 049·3 · Burnt Bridges

Why harder: Everything he learns about the ghost is right until he is across: it stays where he stood, it holds what he held. Then it does the one thing he never did.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | he is born on the switch that holds the floor over the pit: the floor goes when he leaves it | Bridge | OWN |
| O2 | the ghost of the life in which he stood there longest stands there again and holds the floor, as long as he did | Ghost | OWN |
| O3 | once he is across, it leaves its place (the floor behind him goes), leaps after him and waits beside the second switch; when he is on the last piece of floor it steps on it | Ghost, Plank | OWN |
| O4 | the second switch takes the last piece of floor away for whoever runs over it, too | Plank | OWN |

#### 049·4 · Not You

Why harder: The ghost is his shield for as long as it is somewhere else. It has nowhere else to go.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | a slab under the ceiling goes along with its target and falls once it stands still: it is the end of whoever is under it and a step up the wall afterwards; the target is the ghost when there is one, else he | SlabA, SlabB | OWN |
| O2 | when his old life is over the ghost gets up, comes after him and stands beside him: now the slab that wants it wants his place too, and he has to lead it to the wall | Ghost | OWN |
| O3 | the slab before the door does not want the ghost and does not wait for a stop: it falls where a runner is about to be | SlabC | OWN |
| O4 | teeth in the corner: the way out of a life in which a slab lies in the wrong place | @terrain | OWN |

#### 049·5 · Family Reunion

Why harder: Everything he has made in this stage is glad to see him. The more often he died, the more of them there are.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | the door is shut as long as nobody he knows stands beside it; his last five lives run ahead, spring what they sprang, and line up there: it opens | Family, Ghost1, Ghost2, Ghost3, Ghost4, Ghost5 | OWN |
| O2 | when he comes near, the first of them goes in and the door is gone with it, to the wall behind the place he started from; the others run at him | Family | OWN |
| O3 | before he is there, the one in the door comes out at him | Family | OWN |
| O4 | a life that ended on the switch goes on standing on it: the door is held and nobody takes it | Family, SwitchTeeth | OWN |
| O5 | a tile that goes, and teeth on the way back only | Tile, BackTeeth | OWN |
<!-- generated:end mapping -->

## Solutions and wrong routes

<!-- generated:begin routes -->
#### 049·1 · Right Behind You

Solution: `dir r · to 2000 · life · dir r · to 244 · jump 8 · grounded · dir 0 · wait 150 · dir r · to 348 · jump 22 · grounded · to 648 · jump 22 · grounded · to 1190 · clear 600`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | Tile |
| the teeth behind the gap | Teeth |
| follow the ghost (in the life after a death) | – |

#### 049·2 · Stepping Stones

Solution: `dir r · to 2000 · life · dir r · to 325 · jump 22 · grounded · jump 22 · grounded · to 586 · jump 22 · to 2000 · life · dir r · to 325 · jump 22 · grounded · jump 22 · grounded · to 586 · jump 22 · grounded · jump 22 · grounded · to 1030 · dir 0 · wait 36 · dir l · to 975 · dir 0 · wait 18 · dir r · jump 22 · grounded · jump 22 · grounded · to 1188 · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | FootTeeth |

#### 049·3 · Burnt Bridges

Solution: `wait 180 · dir r · to 2000 · life · dir r · to 832 · jump 8 · grounded · dir l · to 936 · dir 0 · wait 50 · dir r · jump 12 · to 996 · dir l · grounded · dir 0 · wait 110 · dir r · to 1190 · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | Bridge |
| the next life, not long enough (in the life after a death) | Bridge |

#### 049·4 · Not You

Solution: `dir r · to 2000 · life · to 430 · dir 0 · wait 160 · dir r · to 492 · jump 22 · grounded · jump 22 · grounded · to 940 · dir 0 · wait 26 · dir l · to 815 · dir 0 · wait 70 · dir r · to 850 · jump 22 · grounded · jump 22 · grounded · dir l · to 1002 · dir 0 · wait 40 · dir r · to 1015 · jump 22 · grounded · to 1212 · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | SlabA |
| run for the door | SlabC |

#### 049·5 · Family Reunion

Solution: `dir r · to 2000 · life · dir r · to 456 · jump 22 · grounded · to 1030 · dir l · to 742 · jump 22 · grounded · to 588 · jump 22 · grounded · to 254 · jump 22 · grounded · to 84 · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | Tile |
| stand on the switch | SwitchTeeth |
<!-- generated:end routes -->

## Evidence (tests, device, validator)

<!-- generated:begin evidence -->
Test run: `tests/output/m9_fb.json` · 2026-12-25T17:30:35 · Godot 4.7.2-stable (official) · 13 tests · 204 checks · 0 failed · 1 skipped · 40.8 s · scope filtered

Device replay: none found (`python3 tools/android/qa_app.py play A-B`).

Validator: 0 errors · 0 warnings · 2 info (report-only)

| Stage | Code | Severity | Message |
|---|---|---|---|
| l049_s02 | EXIT_UNREACHABLE | info | no static jump path to exit (1188.0, 432.0); dynamic: bot-verified (Stones: suite 19 plays the solution) |
| l049_s04 | EXIT_UNREACHABLE | info | no static jump path to exit (1212.0, 384.0); dynamic: bot-verified (Ghost, SlabA, SlabB, SlabC: suite 19 plays the solution) |
<!-- generated:end evidence -->

## Feasibility probes (report only)

<!-- generated:begin feasibility -->
Report only (`tools/levels/feasibility_probe.gd`): after each step where Nib stands, *pause* = stop 2 s and finish the script, *run* = hold toward the exit. stuck = the scripted rest no longer clears (a timed-script desync or a softlock: a human checks which); blocked = alive at a wall (informational); bypass = a run-on clears while the skipped steps still held a jump / wait / aim.

| Stage | Probes | Pause: cleared / died / stuck | Run: died / blocked / cleared | Findings |
|---|---|---|---|---|

Not probed yet: 049
<!-- generated:end feasibility -->

## Decisions (hand-written)

The owner approved the trial stages on 2026-12-25; 049·2 is one of them, the other four are built after the brief and not played by hand yet. The test run named above covers
suite 19 for Level 049 only: the full regression is still to be run. The choices made while building are in the "decisions" of each stage and in the handoff.

## Handoff (hand-written)

[HANDOFF_BATCH_20.md](HANDOFF_BATCH_20.md).
