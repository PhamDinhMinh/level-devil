# Batch 05 · Levels 021–025 (World 02 opening)

One file per batch (Phase 4.2.1). Sections between `generated` markers are written by
`python3 tools/levels/batch_report.py <A-B> --doc docs/BATCH_05.md`: never edit them by hand. Edit the
spec (`tools/levels/batch*/lNNN.py`) or rerun the tests, then regenerate. `--check` fails when the
doc no longer matches the spec and the latest runs.

Rules live in one place and are linked, not repeated: [CLAUDE.md](../CLAUDE.md) (no cloud storage, git),
[LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md) (Reference-first, VTC, gates),
[templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

## Research notes (hand-written)

Batch 05 = reference L21–L25 (Part 2 map, doors 5–9) → our Level 021–025, the first levels of World 02. Status and
method: [BATCH_05_RESEARCH_REPORT.md](BATCH_05_RESEARCH_REPORT.md).

| Level | Played (who cleared) | Deaths | Video | Measured notes | Spec | Engine | Tests |
|---|---|---|---|---|---|---|---|
| 021 | S1 Claude (bot); S2–S5 **owner**, recorded passively | S1 6, S2 2 (+7 bot), S3 10, S4 2, S5 2 | `l21s1_*`, `b05_owner_c01–c02` | [batch05_l21_measured.md](research/batch05_l21_measured.md) | **draft, 5 / 5** | `PuppetBlocks` + small options | suites 18, 19, 27, 34 |
| 022 | S1–S5 **owner**, recorded passively (2026-12-20) | S1 10, S2 7 (+1 restart), S3 5, S4 6, S5 5 | `b05_l22_c01–c03` | [batch05_l22_measured.md](research/batch05_l22_measured.md) | – | – | – |
| 023–025 | not researched | – | – | – | – | – | – |

Captures stay in `~/qaplay-runs/batch05/` (local only, never in git or a cloud drive). Chunks `b05_owner_c03…c06`
recorded the owner playing **our own game** after L21: not research material.

## Overview

<!-- generated:begin overview -->
| Level | Name | Reference | Goal |
|---|---|---|---|
| 021 | The Room Moves | reference L21 | Rooms that change as you move: invisible steps, tunnels that open and close, and a door that runs. |

| Stage | Name | Tier | Par (s) | Deaths exp. | Bot clear (s) | Narrowest window (f) | R | A | Wrong routes |
|---|---|---|---|---|---|---|---|---|---|
| 021·1 | The Stairs Nobody Drew | D5 | 20.0 | 5–12 | 13.17 | – | 5 | 2 | 7 |
| 021·2 | Dug Out | D5 | 24.0 | 5–12 | 14.38 | – | 8 | 2 | 6 |
| 021·3 | The Cog Maze | D5 | 20.0 | 10–20 | 16.43 | – | 10 | 2 | 6 |
| 021·4 | Stamp Chain | D5 | 28.0 | 4–10 | 22.03 | – | 11 | 2 | 5 |
| 021·5 | Strings Attached | D5 | 12.0 | 3–8 | 7.88 | – | 8 | 2 | 6 |
<!-- generated:end overview -->

## Reference → ours (R/A mapping)

<!-- generated:begin mapping -->
#### 021·1 · The Stairs Nobody Drew

Why harder: The reference's block stops where it surfaces; ours follows Nib along the corridor as fast as he walks, so the stop at the teeth must be short, and the last climb has no step to rest on.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R21-1-1: a jump from the start block lands on an invisible ledge under the lower room's ceiling | Floor, Ledge | RETAINED |
| R2 | R21-1-2: invisible 48 pt stairs zig-zag up the shaft | Rule, Step480, Step432, Step384, Step336, Step288, Step240, Step144 | RETAINED |
| R3 | R21-1-3: teeth on the shaft's blocks kill a straight jump and a step taken at the wrong height | TeethLow, TeethMid, TeethTop | RETAINED |
| R4 | R21-1-4: when Nib reaches the left column's top step a spiked block rises through the terrain after him | Chaser | RETAINED |
| R5 | R21-1-5: teeth pop up on the corridor floor before the door once the block has surfaced | DoorTeeth | RETAINED |
| A1 | A21-1-1: the surfaced block slides on along the corridor after Nib, past the teeth | Chaser | ADDED |
| A2 | A21-1-2: the step at 192 gives way 0.45 s after Nib lands on it: no pause on the last climb | Step192 | ADDED |

#### 021·2 · Dug Out

Why harder: In the reference the saws park and the climb waits for them; ours keeps a saw behind Nib in every tunnel he opens, so no tunnel is a place to stop.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R21-2-1: walking right digs the tunnel on and a shaft up to a waiting saw | Dig1, Dig2 | RETAINED |
| R2 | R21-2-2: invisible 48 pt steps up the shaft; an invisible lid stops a third jump | Rule, Shaft528, Shaft480, Shaft432, ShaftLid | RETAINED |
| R3 | R21-2-3: on the second step two branches and a connector open on the left | Branch1, Branch2, Branch3 | RETAINED |
| R4 | R21-2-4: 1.7 s later the saw drops down the shaft and runs along the lower branch after Nib | ShaftSaw | RETAINED |
| R5 | R21-2-5: a saw comes in from the left wall at the left end of a tunnel (the start tunnel and the lower branch) | DigLeft1, FloorSaw, LeftSaw | RETAINED |
| R6 | R21-2-6 / R21-2-7: the connector climbs on two invisible steps from its foot only; beside it the jump bumps | Conn432, Conn384 | RETAINED |
| R7 | R21-2-8: at the upper branch's end a third shaft opens with a loop above it | Loop1, Loop2, Loop3, Loop4, Loop5, Loop6, Third336, Third288, Third240, Third192, Left144, Left96 | RETAINED |
| R8 | R21-2-9: the loop's lower horizontal closes on a Nib walking in it (0.8 s) | Crush | RETAINED |
| A1 | A21-2-1: the parked saw does not stay parked: 0.5 s later it climbs the connector and runs along the upper branch | ShaftSaw | ADDED |
| A2 | A21-2-2: a saw comes out of the wall behind Nib in the loop's upper horizontal and runs to its left end | LoopSaw | ADDED |

#### 021·3 · The Cog Maze

Why harder: The reference gives the cogs one speed-up and the climb one blink; ours makes the near door shaft a seal too, so the last run is at double speed, and the pocket's outer column blinks as well, when the cogs are close.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R21-3-1: an invisible floor under the maze and an invisible step at every 48 pt of every shaft | Rule, Floor, St48_11, St48_16, St96_11, St96_16, St144_0, St144_4, St144_6, St144_18, St144_20, St144_24, St192_0, St192_4, St192_6, St192_18, St192_20, St192_24, St240_2, St240_4, St240_6, St240_18, St240_20, St240_22, St288_2, St288_4, St288_8, St288_16, St288_20, St288_22, St336_2, St336_4, St336_8, St336_16, St336_20, St336_22, St384_2, St384_4, St384_12, St384_20, St384_22, St432_2, St432_4, St432_12, St432_20, St432_22, St480_0, St480_4, St480_8, St480_10, St480_14, St480_16, St480_20, St480_24, St528_0, St528_4, St528_8, St528_10, St528_14, St528_16, St528_20, St528_24, St144_2, St144_15, St144_22, St240_15, St192_15 | RETAINED |
| R2 | R21-3-2: a wall of large cogs rises straight up through the maze from Nib's first input | FirstInput, Cog1, Cog2, Cog3, Cog4, Cog5, Cog6, Cog7, Cog8 | RETAINED |
| R3 | R21-3-3: walking under the middle box's shaft up shuts the box: the shaft up and both shafts down turn to terrain | BoxSeal, BoxSealL, BoxSealR | RETAINED |
| R4 | R21-3-4: the box seal, the outer-shaft seal and the checkered column double the cogs' speed for the life | Cog1, Cog2, Cog3, Cog4, Cog5, Cog6, Cog7, Cog8, BoxSeal, OuterL, CheckC | RETAINED |
| R5 | R21-3-5: entering a side shaft at row E shuts both cells above row E for 1.5 s | BlinkL, BlinkR | RETAINED |
| R6 | R21-3-6: climbing an outer shaft shuts both their top cells under Nib's head and opens decoy holes above the pockets | OuterL, OuterR, DecoyL, DecoyR | RETAINED |
| R7 | R21-3-7: reaching row D shuts both row-C shafts to the corridor and opens a middle shaft under the door (a lure) | SwapL, SwapR, Mid | RETAINED |
| R8 | R21-3-8: a jump into the middle shaft turns its column checkered and shuts Nib in | CheckC, CheckTop, CheckDoor, CheckLow | RETAINED |
| R9 | R21-3-9: arriving in a side pocket caps the shaft above it: the way on is the pocket's outer column | CapL, CapR | RETAINED |
| R10 | R21-3-10: the door shaft Nib comes to first closes; the far one stays open | DoorL, DoorR | RETAINED |
| A1 | A21-3-1: the near door shaft is a seal too: when it closes the cogs double their speed for the last run | DoorL, DoorR, Cog1, Cog2, Cog3, Cog4, Cog5, Cog6, Cog7, Cog8 | ADDED |
| A2 | A21-3-2: the pocket's outer column blinks shut for 1.0 s when Nib comes under it, with the cogs much closer | PBlinkL, PBlinkR | ADDED |

#### 021·4 · Stamp Chain

Why harder: The reference races the door through one loop-back; ours keeps a tighter race (≈ 2.5 s to spare), makes stamp A run from Nib once and sends a second gear after a Nib who pauses where the last D stamp puts him, so no reform is a place to stop.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R21-4-1: walking left in the start pocket, short of stamp B, slides the A–B connector open; two invisible 48 pt steps climb it to corridor A | Rule, Connector, Conn192, Conn144 | RETAINED |
| R2 | R21-4-2: stamp B puts Nib in the closed spiked room; teeth grow on its four walls and the hover floor gives way | StampB, Hover, RoomFloor, RoomCeiling, RoomLeft, RoomRight | RETAINED |
| R3 | R21-4-3: every stamp dissolves Nib and reforms him 0.65 s later at its exit (not solid, touch = use) | StampB, StampA, StampC, StampDL, StampDR, StampE, StampF | RETAINED |
| R4 | R21-4-4: walking right along corridor A starts the door sliding at constant speed toward the spiked end | Door | RETAINED |
| R5 | R21-4-5: stamp A → the C shape's lower arm; two invisible steps up its vertical | StampA, C432, C384 | RETAINED |
| R6 | R21-4-6: stamp C → the shaft bottom under D; three invisible steps up into D | StampC, Shaft432, Shaft384, Shaft336 | RETAINED |
| R7 | R21-4-7: the first use of either D stamp loops back to the shaft bottom, the second use of either goes to the bottom corridor | StampDL, StampDR | RETAINED |
| R8 | R21-4-8: an invisible wall in corridor E stops Nib short of stamp E; three invisible steps up to E | EWall, StampE, Left528, Left480, Left432 | RETAINED |
| R9 | R21-4-9: walking left in E grows a spiked gear behind Nib at the junction (60 pt/s to r 88) | GearE | RETAINED |
| R10 | R21-4-10: from the bottom corridor right, up the right vertical and the far-right shaft (invisible steps), stamp F → B's right part, behind the door | Right528, Right480, Far432, Far384, Far336, StampF | RETAINED |
| R11 | R21-4-11: static teeth on the floor and ceiling of B's right end; the door slides into them | EndFloor, EndCeiling, Door | RETAINED |
| A1 | A21-4-1: stamp A dodges once: as Nib comes near it slides 96 pt on along corridor A | StampA | ADDED |
| A2 | A21-4-2: a second gear grows at the bottom corridor's left end 1.1 s after Nib reforms there and rolls right under the right vertical | GearBottom | ADDED |

#### 021·5 · Strings Attached

Why harder: The reference door waits under the push lane; ours steps aside when Nib comes over it, and a block drops into the lane on the way, so neither a steady rhythm of pushes nor a quick drop gets through.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R21-5-1: the controls move the blocks, not Nib: Jump lifts Nib's block one cell, Left / Right slide the group one cell, one press = one cell; Nib never walks or jumps | Rule, Blocks, NibBlock | RETAINED |
| R2 | R21-5-2: a press during a step (or within 0.1 s after it) is dropped: no input buffer | Blocks | RETAINED |
| R3 | R21-5-3: on the 6th lift a second block pops in from its centre beside Nib (col 3, flush with the ceiling) and moves with the group from then on | Pusher | RETAINED |
| R4 | R21-5-4: a 7th lift presses Nib into the ceiling (crush); the pusher slides up into it | NibBlock, @terrain | RETAINED |
| R5 | R21-5-5: Right: the pusher shoves Nib along with his block; Left: the blocks slide from under him (no sideways carry) | Pusher, NibBlock | RETAINED |
| R6 | R21-5-6: no floor: a Nib dropped anywhere but over the door falls out of the room | @stage.kill_y | RETAINED |
| R7 | R21-5-7: the door on its floating block is entered from above in mid-fall | Door | RETAINED |
| R8 | R21-5-8: the left-wall nub at Nib's row slides into the wall on the first Jump of each life; the ceiling nub over his column stays | WallNub, CeilNub | RETAINED |
| A1 | A21-5-1: when Nib is pushed over the door, the door slides one cell right on its block: one more push, then the drop | Door | ADDED |
| A2 | A21-5-2: when Nib is pushed into col 6, a ceiling block drops into the lane at col 8 for 1.5 s: a push into it crushes him against it, so the pushes stop for a beat at col 7 | LaneBlock | ADDED |
<!-- generated:end mapping -->

## Solutions and wrong routes

<!-- generated:begin routes -->
#### 021·1 · The Stairs Nobody Drew

Solution: `dir r · to 470 · dir 0 · wait 4 · jump 4 · grounded · wait 8 · dir r · to 874 · dir 0 · wait 6 · jump 4 · grounded · wait 8 · jump 4 · grounded · wait 8 · dir l · to 804 · dir 0 · wait 4 · jump 4 · grounded · wait 8 · dir l · to 756 · dir 0 · wait 4 · jump 4 · grounded · wait 8 · jump 4 · grounded · wait 8 · dir r · to 868 · dir 0 · wait 4 · jump 4 · grounded · wait 8 · jump 4 · grounded · wait 8 · jump 4 · grounded · wait 8 · dir l · to 446 · dir 0 · wait 40 · dir l · clear 240`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk along the floor | – |
| walk left from the shaft's first step | – |
| climb again from the block's step | – |
| rest on the left column | Chaser |
| rest on the 192 step | Step192, Chaser |
| run straight on into the teeth | Chaser, DoorTeeth |
| wait too long at the teeth | Chaser, DoorTeeth |

#### 021·2 · Dug Out

Solution: `dir r · to 836 · dir 0 · wait 6 · jump 4 · grounded · wait 8 · jump 4 · grounded · wait 8 · dir l · to 460 · dir 0 · wait 4 · jump 4 · grounded · wait 8 · jump 4 · grounded · wait 8 · dir r · to 740 · dir 0 · wait 4 · jump 4 · grounded · wait 8 · jump 4 · grounded · wait 8 · jump 4 · grounded · wait 8 · jump 4 · grounded · wait 8 · dir l · to 508 · dir 0 · wait 4 · jump 4 · grounded · wait 8 · jump 4 · grounded · dir r · clear 400`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk left from the start | DigLeft1, FloorSaw |
| wait in the shaft | Branch1, ShaftSaw |
| run to the lower branch's left end | LeftSaw |
| rest on top of the connector | ShaftSaw |
| take the loop's lower horizontal | Crush |
| wait under the left vertical | LoopSaw |

#### 021·3 · The Cog Maze

Solution: `dir l · to 460 · dir 0 · wait 4 · jump 4 · grounded · wait 8 · jump 4 · grounded · wait 8 · dir l · to 268 · dir 0 · wait 84 · jump 4 · grounded · wait 8 · jump 4 · grounded · wait 8 · jump 4 · grounded · wait 8 · jump 4 · grounded · wait 8 · jump 4 · grounded · wait 8 · dir l · to 76 · dir 0 · wait 54 · jump 4 · grounded · wait 8 · jump 4 · grounded · wait 8 · dir r · to 836 · dir 0 · wait 4 · jump 4 · grounded · wait 8 · jump 4 · grounded · dir l · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| wait on row E | FirstInput |
| into the middle box | BoxSeal |
| up the outer shaft | BlinkL, OuterL |
| row D to row C and the middle shaft | SwapL, CheckC |
| the near door shaft | DoorL |
| one 2 s hesitation | FirstInput, DoorL |

#### 021·4 · Stamp Chain

Solution: `dir l · to 392 · dir 0 · wait 10 · dir r · to 452 · dir 0 · wait 6 · jump 4 · grounded · wait 8 · jump 4 · grounded · wait 8 · dir r · to 950 · dir 0 · wait 45 · grounded · dir r · to 260 · dir 0 · wait 4 · jump 4 · grounded · wait 8 · jump 4 · grounded · wait 8 · dir l · to 206 · dir 0 · wait 45 · grounded · jump 4 · grounded · wait 8 · jump 4 · grounded · wait 8 · jump 4 · grounded · wait 8 · dir r · to 950 · dir 0 · wait 45 · grounded · jump 4 · grounded · wait 8 · jump 4 · grounded · wait 8 · jump 4 · grounded · wait 8 · dir r · to 950 · dir 0 · wait 45 · grounded · dir r · to 932 · dir 0 · wait 4 · jump 4 · grounded · wait 8 · jump 4 · grounded · wait 8 · dir r · to 1076 · dir 0 · wait 4 · jump 4 · grounded · wait 8 · jump 4 · grounded · wait 8 · jump 4 · wait 55 · grounded · dir r · clear 600`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk left into stamp B | Connector, StampB, RoomLeft |
| stand still in the spiked room | StampB, Hover, RoomFloor |
| go left from the bottom corridor, up into E | GearE |
| stop 1.8 s where the last D stamp puts Nib | GearBottom |
| stop 3 s in D: the door slides into the teeth first | Door |

#### 021·5 · Strings Attached

Solution: `jump 4 · wait 22 · jump 4 · wait 22 · jump 4 · wait 22 · jump 4 · wait 22 · jump 4 · wait 22 · jump 4 · wait 22 · press r · wait 2 · press 0 · wait 22 · press r · wait 2 · press 0 · wait 22 · press r · wait 2 · press 0 · wait 22 · wait 100 · press r · wait 2 · press 0 · wait 22 · press r · wait 2 · press 0 · wait 22 · press r · wait 2 · press 0 · wait 22 · press l · wait 2 · press 0 · clear 120`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| slide before the pusher is there | Blocks |
| a seventh lift | Blocks, Pusher, WallNub |
| drop at once after the lifts | Blocks, Pusher |
| keep pushing into the lane | Pusher, LaneBlock |
| drop where the door was | Door |
| one push too many | Door |
<!-- generated:end routes -->

## Evidence (tests, device, validator)

<!-- generated:begin evidence -->
Test run: `tests/output/scope_batch.json` · 2026-12-20T18:37:25 · Godot 4.7.2-stable (official) · 548 tests · 17055 checks · 0 failed · 1 skipped · 542.6 s · scope batch

Device replay (state-based, `qa_app.py play`): 5/5 stages cleared first try, 0 time stretch, avg FPS 58.7–59.8 (device_play_21.json)

Validator: 0 errors · 0 warnings · 1 info (report-only)

| Stage | Code | Severity | Message |
|---|---|---|---|
| l021_s05 | EXIT_UNREACHABLE | info | no static jump path to exit (888.0, 528.0); dynamic: bot-verified (Rule, Blocks: suite 19 plays the solution) |
<!-- generated:end evidence -->

## Feasibility probes (report only)

<!-- generated:begin feasibility -->
Report only (`tools/levels/feasibility_probe.gd`): after each step where Nib stands, *pause* = stop 2 s and finish the script, *run* = hold toward the exit. stuck = the scripted rest no longer clears (a timed-script desync or a softlock: a human checks which); blocked = alive at a wall (informational); bypass = a run-on clears while the skipped steps still held a jump / wait / aim.

| Stage | Probes | Pause: cleared / died / stuck | Run: died / blocked / cleared | Findings |
|---|---|---|---|---|
| 021·1 | 16 | 10 / 6 / 0 | 7 / 9 / 0 | – |
| 021·2 | 14 | 13 / 1 / 0 | 4 / 10 / 0 | – |
| 021·3 | 15 | 1 / 14 / 0 | 8 / 7 / 0 | – |
| 021·4 | 28 | 25 / 3 / 0 | 4 / 24 / 0 | – |
| 021·5 | 1 | 1 / 0 / 0 | 1 / 0 / 0 | – |
<!-- generated:end feasibility -->

## Decisions (hand-written)

<!-- Owner decisions and their dates; design reasoning the spec "decisions" lines do not carry. -->

- 2026-12-19: owner: Batch 05 research = the owner plays the reference, Claude records and analyses passively (no ADB
  input while the owner plays); L21 S1 already cleared by Claude is not redone.
- 2026-12-19 (late): owner: "analyse, then do the whole design" for Level 021 while the phone is not available
  (message read as Level 021: Level 020 already has its design). Claude built the Level 021 Design Gate draft:
  spec, engine options, cards, tests. **Draft only**: Batch 04 G14 and the Batch 05 Research Gate are still open,
  nothing is merged to `main`, World 02 stays unreleased (the runner shows Coming Soon for Level 021).
- Design Gate report: [BATCH_05_DESIGN_GATE_REPORT.md](BATCH_05_DESIGN_GATE_REPORT.md).

## Handoff (hand-written)

See [HANDOFF_BATCH_05.md](HANDOFF_BATCH_05.md).
