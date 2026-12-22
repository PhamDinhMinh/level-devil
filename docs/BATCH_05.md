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
| 022 | S1–S5 **owner**, recorded passively (2026-12-20) | S1 10, S2 7 (+1 restart), S3 5, S4 6, S5 5 | `b05_l22_c01–c03` | [batch05_l22_measured.md](research/batch05_l22_measured.md) | **draft, 5 / 5** | `Shells` (bombs) | suites 18, 19, 21, 22, 27, 35 |
| 023 | S1–S5 **owner**, recorded passively (2026-12-20) | S1 7, S2 6, S3 3, S4 5, S5 0 | `b05_l23_c01–c02` | [batch05_l23_measured.md](research/batch05_l23_measured.md) | **draft, 5 / 5** | `Shells` (bullets, homing missiles), `LaunchPad`, cannon and dashed-line looks | suites 18, 19, 21, 22, 27, 35 |
| 024 | S1–S5 **owner**, recorded passively (2026-12-20) | S1 7, S2 1, S3 7, S4 4, S5 17 | `b05_l23_c03–c05` | [batch05_l24_measured.md](research/batch05_l24_measured.md) | **draft, 5 / 5** | `ControlRule.auto_jump` (Nib jumps by himself) + small options | suites 18, 19, 21, 22, 27, 35 |
| 025 | S1–S5 **owner**, recorded passively (2026-12-20) | S1 3, S2 3, S3 10, S4 1, S5 9 | `b05_l23_c06–c07` | [batch05_l25_measured.md](research/batch05_l25_measured.md) | **draft, 5 / 5** | `SpikeRunner`, `ShiftingGap.follow`, `HiddenPlatform` options | suites 18, 19, 21, 22, 27, 35 |

Captures stay in `~/qaplay-runs/batch05/` (local only, never in git or a cloud drive). Chunks `b05_owner_c03…c06`
recorded the owner playing **our own game** after L21: not research material.

## Overview

<!-- generated:begin overview -->
| Level | Name | Reference | Goal |
|---|---|---|---|
| 021 | The Room Moves | reference L21 | Rooms that change as you move: invisible steps, tunnels that open and close, and a door that runs. |
| 022 | Bombs Away | reference L22 | Bombs fall, and the safe place means something else in every room. |
| 023 | Line of Fire | reference L23 | A cannon fires flat bullets, and what sets it off changes in every room. |
| 024 | Out of Your Hands | reference L24 | Nib jumps by himself. You only choose where he comes down. |
| 025 | Updown | reference L25 | Up one side, down the other. Some of the steps are only drawn. |

| Stage | Name | Tier | Par (s) | Deaths exp. | Bot clear (s) | Narrowest window (f) | R | A | Wrong routes |
|---|---|---|---|---|---|---|---|---|---|
| 021·1 | The Stairs Nobody Drew | D5 | 20.0 | 5–12 | 13.17 | – | 5 | 2 | 7 |
| 021·2 | Dug Out | D5 | 24.0 | 5–12 | 14.38 | – | 8 | 2 | 6 |
| 021·3 | The Cog Maze | D5 | 20.0 | 10–20 | 16.43 | – | 10 | 2 | 6 |
| 021·4 | Stamp Chain | D5 | 28.0 | 4–10 | 22.03 | – | 11 | 2 | 5 |
| 021·5 | Strings Attached | D5 | 12.0 | 3–8 | 7.88 | – | 8 | 2 | 6 |
| 022·1 | One Full Row | D5 | 16.0 | 5–14 | 10.13 | – | 6 | 2 | 6 |
| 022·2 | The Wrong One | D5 | 26.0 | 6–14 | 16.25 | 8 | 10 | 2 | 6 |
| 022·3 | Mind the Gap | D5 | 20.0 | 6–14 | 11.43 | – | 8 | 2 | 6 |
| 022·4 | Left Is Right | D6 | 20.0 | 6–16 | 13.93 | 16 | 8 | 2 | 6 |
| 022·5 | Under the Plank | D6 | 36.0 | 6–18 | 35.98 | – | 9 | 2 | 6 |
| 023·1 | Steady, Steady, Burst | D5 | 26.0 | 6–14 | 17.83 | 10 | 7 | 2 | 7 |
| 023·2 | Dig It Yourself | D5 | 32.0 | 5–14 | 26.80 | – | 7 | 2 | 7 |
| 023·3 | Wrong Way Round | D5 | 22.0 | 5–14 | 17.62 | – | 10 | 2 | 7 |
| 023·4 | The Decoy | D6 | 20.0 | 6–18 | 10.60 | 11 | 9 | 2 | 5 |
| 023·5 | Three Buttons Up | D6 | 36.0 | 3–12 | 9.22 | 11 | 11 | 2 | 4 |
| 024·1 | Heads Down | D5 | 16.0 | 6–16 | 7.32 | – | 8 | 2 | 6 |
| 024·2 | Five Higher | D5 | 32.0 | 4–14 | 21.93 | – | 8 | 2 | 5 |
| 024·3 | Lower, Lower | D6 | 26.0 | 6–18 | 16.98 | – | 12 | 2 | 8 |
| 024·4 | Every Second and a Quarter | D6 | 30.0 | 5–16 | 11.98 | – | 8 | 2 | 5 |
| 024·5 | Twelve Cells | D6 | 30.0 | 10–24 | 11.22 | 14 | 9 | 2 | 10 |
| 025·1 | Mirror Image | D5 | 22.0 | 4–12 | 9.52 | 14 | 6 | 2 | 8 |
| 025·2 | Four Towers | D6 | 34.0 | 5–16 | 17.43 | 6 | 9 | 2 | 7 |
| 025·3 | The Pit Below | D6 | 26.0 | 8–22 | 9.23 | 8 | 7 | 2 | 6 |
| 025·4 | The Door Comes to You | D6 | 34.0 | 5–16 | 16.32 | 10 | 6 | 2 | 6 |
| 025·5 | No Floor | D6 | 34.0 | 9–24 | 7.62 | 10 | 7 | 3 | 6 |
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

#### 022·1 · One Full Row

Why harder: The reference's strip is safe for good and the walk to the door is free; ours drops the strip as soon as the blasts are gone and drops two more bombs in front of the door.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R22-1-1: eleven bombs in one level row fall when Nib passes the middle-left going right; no gap | Row | RETAINED |
| R2 | R22-1-2: each bomb goes off on the floor; neighbouring blasts join, nowhere between two bombs is safe | Row | RETAINED |
| R3 | R22-1-3: a platform rises out of the floor under the third bomb and stops it | ShelterL, ShelterR | RETAINED |
| R4 | R22-1-4: from 2.0 s on the platform splits in two over whoever is under it, and the bomb falls through | ShelterL, ShelterR | RETAINED |
| R5 | R22-1-5: a falling bomb goes off on Nib | Row | RETAINED |
| R6 | R22-1-6: the left edge of the room is open and deadly | @stage.open_sides | RETAINED |
| A1 | A22-1-1: the only safe strip does not last: its floor drops 1.05 s after the bombs land | StripFloor | ADDED |
| A2 | A22-1-2: two late bombs land right before the door as Nib runs up to it | DoorBombs | ADDED |

#### 022·2 · The Wrong One

Why harder: The reference's steps are safe once they have landed and the place between a pair is always safe; ours puts a fuse on the step in the spikes and a third bomb between the third pair.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R22-2-1: pair A falls on Nib's first steps left; the right one is a bomb | PairA | RETAINED |
| R2 | R22-2-2: the left one of pair A does not go off: it lands and is the step out of the start pit | PairA | RETAINED |
| R3 | R22-2-3: standing in the corner under the step, Nib is shut in it (owner 2026-12-20: kept as it is) | PairA | RETAINED |
| R4 | R22-2-4: pair B's bomb falls behind Nib, slides left in the air and lands on the block's edge | BombB | RETAINED |
| R5 | R22-2-5: pair B's step lands in the middle of the spikes | StepB | RETAINED |
| R6 | R22-2-6: a pit of spikes, always visible | Pit | RETAINED |
| R7 | R22-2-7: pair C's right one is a bomb, behind Nib | PairC | RETAINED |
| R8 | R22-2-8: pair C's left one is the step | PairC | RETAINED |
| R9 | R22-2-9: two in one column: the first is the bomb, the second, 1.1 s later, the step | BombD, StepD | RETAINED |
| R10 | R22-2-10: a single bomb before the door: whoever stops is hit | DoorBomb | RETAINED |
| A1 | A22-2-1: the step in the spikes has a slow fuse: it goes off 0.8 s after Nib stands on it | StepB | ADDED |
| A2 | A22-2-2: at pair C a third bomb falls between the two, where the first pair taught Nib to stand | BetweenC | ADDED |

#### 022·3 · Mind the Gap

Why harder: The reference gives the first gap to rest in and one rocket; ours drops a straggler into that gap and sends a second rocket from behind right after the first.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R22-3-1: the first row of bombs starts when Nib walks right; it has one gap | Row1 | RETAINED |
| R2 | R22-3-2: the left edge of the room is open and deadly | @stage.open_sides | RETAINED |
| R3 | R22-3-3: a bomb still in the air goes off on Nib, alone | Row1, Row2, Row3, Row4 | RETAINED |
| R4 | R22-3-4: every bomb of a row goes off on the floor; only the 240 pt gap is safe | Row1, Row2, Row3, Row4 | RETAINED |
| R5 | R22-3-5: row 2 shows a gap, then two bombs slide and the real gap is elsewhere | Row2 | RETAINED |
| R6 | R22-3-6: row 3 looks the same and does not slide | Row3 | RETAINED |
| R7 | R22-3-7: row 4 comes 0.25 s before row 3 has landed | Row4, Row4Left | RETAINED |
| R8 | R22-3-8: the last bomb of row 4 does not go off: it lies down, waits 0.5 s and flies along the floor | Row4 | RETAINED |
| A1 | A22-3-1: a straggler falls into the left half of the first gap before row 2 has shown its real one | Straggler | ADDED |
| A2 | A22-3-2: the first bomb of row 4 is a rocket too: a second one comes from behind | Row4Left | ADDED |

#### 022·4 · Left Is Right

Why harder: The reference's second button waits for Nib and the last run needs one jump; ours ducks away once, and the floor opens on the fast run, with the same wave behind.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R22-4-1: four rows of bombs with one gap each, on a clock started by Nib's first walk left | Row1, Row2, Row3, Row4 | RETAINED |
| R2 | R22-4-2: a bomb goes off on the floor or on Nib | Row1, Row2, Row3, Row4, Wave | RETAINED |
| R3 | R22-4-3: button 1 swaps Left and Right and slows Nib to 90; jumping over it does not help | Base, Button1, Slow | RETAINED |
| R4 | R22-4-4: on the clock button 1 sinks and button 2 comes up in row 4's gap, behind Nib | Button1, Button2 | RETAINED |
| R5 | R22-4-5: button 2 puts Left and Right back and makes Nib fast (356) | Button2, Fast | RETAINED |
| R6 | R22-4-6: a diagonal wave of twelve bombs without a gap sweeps left behind Nib: the door is the only way out | Wave | RETAINED |
| R7 | R22-4-7: a block comes up before the door; a jump clears it | Wall | RETAINED |
| R8 | R22-4-8: the right edge is open and deadly | @stage.open_sides | RETAINED |
| A1 | A22-4-1: button 2 ducks as Nib reaches it and comes up 84 pt behind him, still in the gap: he has to turn back once more with his legs swapped | Button2, Button2Out, Fast | ADDED |
| A2 | A22-4-2: on the fast run a piece of the floor drops: one jump at full speed | Hole | ADDED |

#### 022·5 · Under the Plank

Why harder: All five shelters keep the reference's timing (owner 2026-12-20: not eased); ours sends a second bomb into the corridor with the sliding plank and one down the last hole.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R22-5-1: the ceiling of each corridor runs in from both ends and leaves one plank: the shelter | FirstMove, SlabA, SlabB, SlabC, SlabD, SlabE | RETAINED |
| R2 | R22-5-2: one bomb per corridor falls at a constant speed (107 … 206) and copies Nib's x all the way | Bomb1, Bomb2, Bomb3, Bomb4, Bomb5 | RETAINED |
| R3 | R22-5-3: it goes off on the plank or on Nib; beside the plank's end the blast reaches him | Bomb1, Bomb2, Bomb3, Bomb4, Bomb5 | RETAINED |
| R4 | R22-5-4: corridor 2's plank shrinks to 72 just before its bomb arrives | SlabB | RETAINED |
| R5 | R22-5-5: corridor 3's plank slides 94 left: follow it | SlabC | RETAINED |
| R6 | R22-5-6: corridor 4's plank closes to nothing and a new one grows 190 to the left; corridor 5 shows a decoy first | SlabD, PlankD, SlabE, Decoy, PlankE | RETAINED |
| R7 | R22-5-7: the hole down opens at the far end on the corridor's clock | HoleB, HoleC, HoleD, HoleE | RETAINED |
| R8 | R22-5-8: in corridor 5 the left wall gives way and the door slides 96 on | LeftWall, Door | RETAINED |
| R9 | R22-5-9: the last plank vanishes in the end | PlankE | RETAINED |
| A1 | A22-5-1: in corridor 3 a second homing bomb comes 0.94 s behind the first: do not leave the plank after one blast | Bomb3b | ADDED |
| A2 | A22-5-2: a plain bomb drops through corridor 4's hole just after it has opened: the first one through meets it | HoleBomb | ADDED |

#### 023·1 · Steady, Steady, Burst

Why harder: In the reference the way is free once the burst has passed, and an open wall means a safe door; ours fires once more and opens the floor behind the wall.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R23-1-1: the cannon starts on Nib's first step right and fires one bullet every 1.5 s | Steady, Cannon | RETAINED |
| R2 | R23-1-2: past the middle the steady fire stops and three bullets come together, too close to land between | Burst | RETAINED |
| R3 | R23-1-3: the dashed platform is the answer: every bullet passes below it | Rest | RETAINED |
| R4 | R23-1-4: the button on the lower floor sends three bullets from behind, 0.67 s later | Button, Behind | RETAINED |
| R5 | R23-1-5: the wall before the door slides open 3.25 s after the press, slowly | WallUp, WallDown | RETAINED |
| R6 | R23-1-6: the bullets follow through the open wall and past the door | Behind | RETAINED |
| R7 | R23-1-7: both edges of the room are open and deadly | @stage.open_sides | RETAINED |
| A1 | A23-1-1: the silence after the burst is a lie: one last bullet as Nib comes back from the platform | LastShot | ADDED |
| A2 | A23-1-2: the floor before the door drops as Nib gets through the wall, with the bullets half a second behind him | DoorHole | ADDED |

#### 023·2 · Dig It Yourself

Why harder: The reference's button never moves and its trap in the tunnel is one bullet; ours brings the last press close to the muzzle and sends two.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R23-2-1: the button fires the cannon and stays down until the bullet has gone off; it is good for four | Button1, Button2, Button3, Button4 | RETAINED |
| R2 | R23-2-2: one bullet, faster than Nib, straight at the wall | Cannon, Shot1, Shot2, Shot3, Shot4 | RETAINED |
| R3 | R23-2-3: each bullet sinks one block of the wall | Block1, Block2, Block3, Block4 | RETAINED |
| R4 | R23-2-4: the blast at the wall | Shot1, Shot2, Shot3, Shot4 | RETAINED |
| R5 | R23-2-5: Nib in the tunnel's mouth: the last block comes up again and a fifth bullet is fired without the button | Block4, Fifth | RETAINED |
| R6 | R23-2-6: a bullet goes off on Nib | Shot1, Shot2, Shot3, Shot4, Fifth | RETAINED |
| R7 | R23-2-7: the right edge of the ledge is open and deadly | @stage.open_sides | RETAINED |
| A1 | A23-2-1: a sixth bullet 0.9 s behind the fifth: whoever turns to follow the fifth has to jump again | Sixth | ADDED |
| A2 | A23-2-2: the fourth time the button comes up 96 pt nearer the cannon: half the time to turn round | Button4, Shot4 | ADDED |

#### 023·3 · Wrong Way Round

Why harder: The reference's gaps wait where they are but for one; ours has two more that step on in front of a Nib who already has a bullet behind him.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R23-3-1: flat bullets at 1.8 times Nib's speed; the corridors are too low to jump them | Volley1, Volley2, Volley3, Volley4, DoorShot, Cannon1, Cannon2 | RETAINED |
| R2 | R23-3-2: the first volley, one bullet in each of the four corridors, when Nib is past the middle of the first | Volley1 | RETAINED |
| R3 | R23-3-3: the second volley past the middle of the second corridor, now from behind | Volley2 | RETAINED |
| R4 | R23-3-4: near the middle of the third corridor the gap moves to the other end and both cannons change sides | Gap3, Cannon3R, Cannon3L, Cannon4L, Cannon4R | RETAINED |
| R5 | R23-3-5: the third volley 1.02 s later, behind a Nib who has turned | Volley3 | RETAINED |
| R6 | R23-3-6: the fourth volley 1.9 s after he lands in the fourth corridor | Volley4 | RETAINED |
| R7 | R23-3-7: the door runs out on the right and comes in on the left; a cannon takes its place | Exit, Cannon5 | RETAINED |
| R8 | R23-3-8: that cannon's shot 1.02 s later | DoorShot | RETAINED |
| R9 | R23-3-9: a bullet goes off on Nib | Volley1, Volley2, Volley3, Volley4, DoorShot | RETAINED |
| R10 | R23-3-10: both ends of every corridor are open and deadly | @stage.open_sides | RETAINED |
| A1 | A23-3-1: the second floor's gap steps on 48 pt as Nib comes to it: the bullet behind him gains 0.2 s | Gap2 | ADDED |
| A2 | A23-3-2: the fourth floor's gap steps on 96 pt just before Nib is there | Gap4 | ADDED |

#### 023·4 · The Decoy

Why harder: The reference's missile never gets faster and every platform holds; ours gains on a Nib who rests, and two resting places near the top do not hold.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R23-4-1: the gate sinks by itself when Nib walks to it | Gate | RETAINED |
| R2 | R23-4-2: 1.0 s later a cannon comes up at the far end of the tunnel | Cannon | RETAINED |
| R3 | R23-4-3: the button is a pure trap: it calls the cannon at once and opens nothing | Button, Cannon | RETAINED |
| R4 | R23-4-4: the missile fills the tunnel at 600 | Missile | RETAINED |
| R5 | R23-4-5: past the tunnel it stops for a moment, then follows Nib at 150 through terrain and platforms | Missile | RETAINED |
| R6 | R23-4-6: it goes off on Nib | Missile | RETAINED |
| R7 | R23-4-7: three springs, 180 pt | Springs | RETAINED |
| R8 | R23-4-8: a Jump press in the same frame cancels the spring | Springs | RETAINED |
| R9 | R23-4-9: the dashed platforms are one-way | L96, L144b, L192b, L192c, L192d, L240a, L240b, L240c, L288a, L288b, L336 | RETAINED |
| A1 | A23-4-1: two of the last dashed platforms give way after Nib has landed on them | L144a, L192a | ADDED |
| A2 | A23-4-2: the missile does not keep its speed: 150, then faster all the time up to 200 | Missile | ADDED |

#### 023·5 · Three Buttons Up

Why harder: The owner cleared the reference's room at the first try with one missile at one speed; ours has two of them for the second half, and they are faster on the way to the door.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R23-5-1: springs that throw Nib up from any touch | Springs | RETAINED |
| R2 | R23-5-2: a second spring met on the way up starts the throw again | Springs | RETAINED |
| R3 | R23-5-3: the outer end of a hanging spring's base is a place to stand | Springs | RETAINED |
| R4 | R23-5-4: button 1 lifts the cage one step | Button1, CageL, CageR | RETAINED |
| R5 | R23-5-5: the same press fires the homing missile | Cannon, Missile | RETAINED |
| R6 | R23-5-6: it flies at 89, always straight at Nib | Missile | RETAINED |
| R7 | R23-5-7: springs do not stop it | Missile | RETAINED |
| R8 | R23-5-8: the block under the door does | Missile | RETAINED |
| R9 | R23-5-9: button 2 comes up 1.76 s later where the floor looked empty: the second step | Button2, CageL, CageR | RETAINED |
| R10 | R23-5-10: button 3 comes up on the spawn: the cage is gone | Button3, CageL, CageR | RETAINED |
| R11 | R23-5-11: the door stands free in the air on its block | Exit | RETAINED |
| A1 | A23-5-1: button 2 fires a second missile | Missile2 | ADDED |
| A2 | A23-5-2: button 3 makes every missile a third faster, for the climb to the door | Pressed3, Missile, Missile2 | ADDED |

#### 024·1 · Heads Down

Why harder: In the reference every column asks for the same thing and the closed floor is safe; ours changes the third column and lets the closed floor hold only once.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R24-1-1: Nib jumps by himself, 210 pt high, once a second | Rule | RETAINED |
| R2 | R24-1-2: Left and Right work in the air at full speed; Jump does nothing | Rule | RETAINED |
| R3 | R24-1-3: the caps under columns 1–3 turn into teeth when Nib comes near | Cap1, Teeth1, Cap2, Teeth2, Cap3, Teeth3 | RETAINED |
| R4 | R24-1-4: the columns are solid | @terrain | RETAINED |
| R5 | R24-1-5: the floor before the door opens from left to right as Nib flies over it | Pit | RETAINED |
| R6 | R24-1-6: the fourth cap looks the same but is a button: hit it with the head and the floor closes | Cap4, Pit | RETAINED |
| R7 | R24-1-7: a head bump makes the bounce shorter | @terrain | RETAINED |
| R8 | R24-1-8: the left edge is open and deadly | @stage.open_sides | RETAINED |
| A1 | A24-1-1: the third column comes down one cell with its teeth: less room below it than under the others | Column3, Teeth3 | ADDED |
| A2 | A24-1-2: the floor before the door drops after one landing: the next bounce has to end in the door | LastFloor | ADDED |

#### 024·2 · Five Higher

Why harder: The reference takes the floor away once, at the end; ours also takes the landing place of the third height and gives the right post only once.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R24-2-1: Nib bounces by himself; the height depends only on the number of buttons pressed | Rule | RETAINED |
| R2 | R24-2-2: the Jump button does nothing | Rule | RETAINED |
| R3 | R24-2-3: five ceiling buttons, each makes the next bounce higher | Button1, Button2, Button3, Button4, Button5 | RETAINED |
| R4 | R24-2-4: their order is forced by the height | Button1, Button2, Button3, Button4, Button5 | RETAINED |
| R5 | R24-2-5: the fifth button drops the whole floor but two posts | FloorL, FloorM, Hole, FloorR | RETAINED |
| R6 | R24-2-6: the pit kills | @terrain | RETAINED |
| R7 | R24-2-7: ceilings and walls only block | @terrain | RETAINED |
| R8 | R24-2-8: the door hangs in a shaft; Nib has to rise into it | Exit | RETAINED |
| A1 | A24-2-1: on the way back from the third button a piece of the floor falls just where the bounce wants to land | Hole | ADDED |
| A2 | A24-2-2: the right post sinks after one landing: no bounce to spare on it | PostB | ADDED |

#### 024·3 · Lower, Lower

Why harder: In the reference every button is where it looks and the way back is one held button; ours moves one button and opens the floor under the way back while the bounce grows.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R24-3-1: Nib bounces by himself, first 470 pt high | Rule | RETAINED |
| R2 | R24-3-2: the Jump button does nothing, not even while he walks | Rule | RETAINED |
| R3 | R24-3-3: floor buttons 1–5 make the next bounce one cell lower | Button1, Button2, Button3, Button4, Button5, Pressed4 | RETAINED |
| R4 | R24-3-4: button 6 ends the bounce and clears all buttons | Button6, Button7 | RETAINED |
| R5 | R24-3-5: a spike grows beside the door, waits, then runs right at 300 | SpikeL | RETAINED |
| R6 | R24-3-6: a second one comes in from the right edge | SpikeR | RETAINED |
| R7 | R24-3-7: a new button comes up 1.1 s later | ButtonN | RETAINED |
| R8 | R24-3-8: it takes both spikes away | ButtonN, Pressed, SpikeL, SpikeR | RETAINED |
| R9 | R24-3-9: the bounce comes back and grows without end | Rule, Pressed | RETAINED |
| R10 | R24-3-10: the right edge beside the spawn is open and deadly | @stage.open_sides | RETAINED |
| R11 | R24-3-11: the stair of teeth kills | Stair1, Stair2, Stair3, Stair4, Stair5, Stair6, Stair7, Stair8 | RETAINED |
| R12 | R24-3-12: the door takes him from the air | Exit | RETAINED |
| A1 | A24-3-1: the fourth button slips one cell to the right as Nib comes down on it | Button4, Pressed4 | ADDED |
| A2 | A24-3-2: two cells of floor drop on the way to the door: the growing bounce has to carry him over, and he may not wait long | Hole | ADDED |

#### 024·4 · Every Second and a Quarter

Why harder: The owner cleared the reference with four seconds to spare and could wait on the last row; ours has a faster ceiling at the end and a last row that does not wait.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R24-4-1: Nib walks, and jumps by himself every 1.25 s | Rule | RETAINED |
| R2 | R24-4-2: a tick in the air is lost | Rule | RETAINED |
| R3 | R24-4-3: the Jump button does nothing | Rule | RETAINED |
| R4 | R24-4-4: the first landing on the third row sends a ceiling of teeth down the shaft at 24 pt/s | Ceiling | RETAINED |
| R5 | R24-4-5: the seventh row slides one cell 1.8 s after he lands on it: its gap changes sides | Row7 | RETAINED |
| R6 | R24-4-6: the dashed rows are one-way | Row1a, Row1b, Row1c, Row2a, Row2b, Row3, Row4a, Row4b, Row4c, Row4d, Row4e, Row4f, Row4g, Row5, Row6a, Row6b, Row6c, Row6d, Row8a, Row8b, Row8c | RETAINED |
| R7 | R24-4-7: the gaps of the last row kill | @terrain | RETAINED |
| R8 | R24-4-8: the door on its post, one cell below the last row | Exit | RETAINED |
| A1 | A24-4-1: from the seventh row on the ceiling comes down faster (42 pt/s) | Ceiling | ADDED |
| A2 | A24-4-2: the left end of the last row holds for 3.4 s only: two ticks, then it is gone | Row8End | ADDED |

#### 024·5 · Twelve Cells

Why harder: This was the hardest room of the reference (17 deaths) and it leaves time to think on every floor; ours takes that time away once and makes the last landing exact.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R24-5-1: Jump works again, but there is only one huge jump; after the bump of his head he steers at 50 % until he lands (ours) | Rule | RETAINED |
| R2 | R24-5-2: out of the top of the screen = death | @stage.kill_top_y | RETAINED |
| R3 | R24-5-3: a jump from the third floor makes the small block slide in over it: it saves him, and opens the sky beside it | Slider | RETAINED |
| R4 | R24-5-4: the block over the long floor is a ghost | Ghost | RETAINED |
| R5 | R24-5-5: the long floor opens under the ghost for 1.8 s, once | Hole | RETAINED |
| R6 | R24-5-6: the sixth floor shrinks to one cell while he flies to it | Shrink | RETAINED |
| R7 | R24-5-7: the gaps kill | @terrain | RETAINED |
| R8 | R24-5-8: the blocks only stop his head | @terrain | RETAINED |
| R9 | R24-5-9: the door takes him from the air | Exit | RETAINED |
| A1 | A24-5-1: the second floor drops half a second after the landing: no time to think there | Second | ADDED |
| A2 | A24-5-2: teeth come up at the near end of the last floor during the last jump: only the door itself is safe | DoorTeeth | ADDED |

#### 025·1 · Mirror Image

Why harder: In the reference every step but the fake one waits for ever; ours opens the beam twice and has one real step that does not wait.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R25-1-1: the right edge beside the spawn is open and deadly | @stage.open_sides | RETAINED |
| R2 | R25-1-2: teeth cover the tops of both side blocks as soon as he walks out on the right one | BlockR, BlockL | RETAINED |
| R3 | R25-1-3: the beam opens one cell, from right to left, just before he gets there | Gap | RETAINED |
| R4 | R25-1-4: teeth grow out of the whole inner face of the left block as he drops off the top | Face | RETAINED |
| R5 | R25-1-5: the last inner step on the left is only drawn; its mirror image on the right is real | Fake | RETAINED |
| R6 | R25-1-6: the pit kills | @terrain | RETAINED |
| A1 | A25-1-1: the beam opens a second time, right after the landing | Gap2 | ADDED |
| A2 | A25-1-2: the last real inner step on the left gives way half a second after he lands | LastInner | ADDED |

#### 025·2 · Four Towers

Why harder: The reference leaves about a second on the last ladder and all the time in the world before it; ours starts the race the moment he lands and has one rung that does not wait.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R25-2-1: the corridor is too low to jump in | @terrain | RETAINED |
| R2 | R25-2-2: four ladders of nine one-way rungs | Rung, L1_1, L1_2, L1_3, L1_4, L1_5, L1_6, L1_7, L1_8, L1_9, L2_1, L2_2, L2_3, L2_4, L2_5, L2_6, L2_7, L2_8, L2_9, L3_1, L3_2, L3_3, L3_4, L3_5, L3_6, L3_7, L3_8, L3_9, L4_1, L4_2, L4_3, L4_4, L4_6, L4_7, L4_8, L4_9 | RETAINED |
| R3 | R25-2-3: the top of the second tower grows teeth as he steps into the first shaft, and the floor spike runs ahead of him | Teeth2, Runner | RETAINED |
| R4 | R25-2-4: teeth on the third tower as he comes near: a bluff | Teeth3 | RETAINED |
| R5 | R25-2-5: they sink when he leaves the edge, and the floor spike moves right under that shaft | Teeth3, Edge, Runner | RETAINED |
| R6 | R25-2-6: the fourth tower grows teeth as he steps into the third shaft | Teeth4 | RETAINED |
| R7 | R25-2-7: a block closes the corridor to the door | Lid | RETAINED |
| R8 | R25-2-8: the floor spike turns into an arrow and flies along the corridor | Runner | RETAINED |
| R9 | R25-2-9: then it shoots up the last ladder | Runner | RETAINED |
| A1 | A25-2-1: teeth come up at the bottom of the third shaft a moment after the landing: no stop there | Teeth | ADDED |
| A2 | A25-2-2: the fifth rung of the last ladder holds for a third of a second: a missed jump there costs the climb | Rung | ADDED |

#### 025·3 · The Pit Below

Why harder: The reference's catcher is honest and its last platform waits for ever; ours has a third false tile and no time before the last jump.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R25-3-1: the lower floor has one pit, and it is always exactly under Nib | Pit | RETAINED |
| R2 | R25-3-2: the first tile of the first platform is only drawn | False0 | RETAINED |
| R3 | R25-3-3: so is the first tile at the top of the climb | False1 | RETAINED |
| R4 | R25-3-4: the next platform slides away as soon as he jumps for it | P2 | RETAINED |
| R5 | R25-3-5: the middle tile drops when he walks over it | Drop | RETAINED |
| R6 | R25-3-6: a step slides out of the door's ledge to catch him: it helps | Helper | RETAINED |
| R7 | R25-3-7: the left edge is open and deadly | @stage.open_sides | RETAINED |
| A1 | A25-3-1: the first tile of the platform that catches him is only drawn too | FalseM | ADDED |
| A2 | A25-3-2: the last platform before the door gives way after 0.6 s: the jump to a door that looks too far has to come at once | R1 | ADDED |

#### 025·4 · The Door Comes to You

Why harder: The owner cleared the reference on the second try; ours also punishes the first fall and the way back, with the same two moves the end needs.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R25-4-1: a spiked wall comes in from the left at 90 pt/s and stops at the shaft | WallL | RETAINED |
| R2 | R25-4-2: the door and its block run to the middle as he comes near | Exit | RETAINED |
| R3 | R25-4-3: a step rises out of the beam when he turns back | Step | RETAINED |
| R4 | R25-4-4: half a second later a faster wall comes in from the right | WallR | RETAINED |
| R5 | R25-4-5: the floor beside the door splits while he falls towards it | Split | RETAINED |
| R6 | R25-4-6: the dashed rows are one-way and never move | Left1, Left2, Left3, Left4, Left5, Left6, Left7, Left8, Right1, Right2, Right3, Right4, Right5, Right6, Right7, Right8 | RETAINED |
| A1 | A25-4-1: teeth come up under the first shaft as he falls: only a fall along the column is safe, the same move the end asks for | Shaft | ADDED |
| A2 | A25-4-2: on the way back the near end of the beam grows teeth: the run has to end in a jump | BeamEnd | ADDED |

#### 025·5 · No Floor

Why harder: The reference's bridge stays for ever and every step near the door is safe; ours gives him one timed run, two saws and one quick last jump.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R25-5-1: the inner half of the first left platform slides away as he walks onto it | Half | RETAINED |
| R2 | R25-5-2: the block below it shrinks away at the same moment | LowBlock | RETAINED |
| R3 | R25-5-3: two platforms are only drawn: low on the right and high on the left | FakeLow, Fake288, GhostR | RETAINED |
| R4 | R25-5-4: a box rises behind him on the centre block and sweeps to its right edge | Box | RETAINED |
| R5 | R25-5-5: a saw flies out from under the door along the last row | Saw | RETAINED |
| R6 | R25-5-6: a bridge fills in from the right 1.3 s after he reached the last row: it helps | Landing, Bridge1, Bridge2, Bridge3, Bridge4, Bridge5, Bridge6 | RETAINED |
| R7 | R25-5-7: there is no floor | @terrain | RETAINED |
| A1 | A25-5-1: the bridge does not stay: five seconds, then it leaves the way it came | Bridge1, Bridge2, Bridge3, Bridge4, Bridge5, Bridge6 | ADDED |
| A2 | A25-5-2: the last step beside the door gives way after 0.4 s | DoorR | ADDED |
| A3 | A25-5-3: a second saw follows a quarter of a second behind the first: whoever jumps over that one comes down on this one | Saw2 | ADDED |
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

#### 022·1 · One Full Row

Solution: `dir r · to 540 · dir l · to 60 · dir 0 · wait 30 · dir r · to 950 · dir 0 · wait 65 · dir r · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| run for the door | Row |
| wait between two bombs | Row |
| hide under the platform | Row, ShelterL, ShelterR |
| run out on the left | Row |
| stay on the safe strip | Row, StripFloor |
| run on to the door after the wave | DoorBombs |

#### 022·2 · The Wrong One

Solution: `dir l · to 1108 · dir 0 · wait 158 · dir l · to 1078 · jump 20 · to 1036 · dir 0 · grounded · wait 8 · dir l · jump 20 · to 975 · grounded · dir l · to 960 · dir r · to 990 · dir 0 · wait 150 · dir l · to 838 · jump 20 · to 748 · dir 0 · grounded · wait 6 · dir l · jump 20 · to 655 · grounded · dir l · to 600 · dir r · to 545 · dir 0 · wait 100 · dir l · to 494 · jump 20 · to 458 · dir 0 · grounded · wait 8 · dir l · jump 20 · to 420 · grounded · dir r · to 400 · dir 0 · wait 150 · dir l · to 302 · jump 20 · to 266 · dir 0 · grounded · wait 8 · dir l · jump 20 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| stay under the right one | PairA |
| wait at the block's edge | BombB |
| jump into the spikes | PairA |
| rest on the step in the spikes | StepB |
| stay between pair C | PairC, BetweenC |
| stop before the door | DoorBomb |

#### 022·3 · Mind the Gap

Solution: `dir r · to 505 · dir 0 · wait 192 · dir r · to 710 · dir 0 · wait 66 · dir r · to 900 · dir 0 · wait 72 · hop 20 · wait 10 · hop 20 · dir r · clear 300`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk out on the left | – |
| stay in the first gap | Row1, Straggler |
| trust the gap row 2 shows | Row2 |
| expect row 3 to slide too | Row3 |
| stand still after row 4 | Row4 |
| jump only the first rocket | Row4, Row4Left |

#### 022·4 · Left Is Right

Solution: `dir l · to 960 · wait 14 · to 756 · dir 0 · wait 45 · to 580 · dir 0 · wait 20 · to 722 · dir 0 · wait 36 · to 852 · dir l · to 826 · dir 0 · wait 80 · dir l · to 556 · jump 20 · to 236 · jump 20 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk right off the floor | – |
| keep Left held | Button1, Slow |
| stand still after button 1 | Row1, Button1 |
| stay in the first gap | Row2 |
| rest after the last row | Wave |
| run on without a jump | Fast, Hole |

#### 022·5 · Under the Plank

Solution: `dir r · to 660 · dir l · to 648 · dir 0 · wait 170 · dir l · to 218 · wait 20 · grounded · dir r · to 696 · dir 0 · wait 200 · to 1082 · wait 20 · grounded · dir l · to 640 · dir r · to 670 · dir 0 · wait 42 · to 506 · dir 0 · wait 100 · dir l · to 218 · wait 20 · grounded · dir r · to 700 · dir l · to 506 · dir 0 · wait 190 · dir r · to 1000 · dir 0 · wait 20 · to 1082 · wait 20 · grounded · dir l · to 700 · dir r · to 793 · dir 0 · wait 190 · dir l · clear 400`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| run away from the bomb | Bomb1 |
| stand beside the plank | Bomb1 |
| stay under corridor 3's old place | SlabC, Bomb3 |
| leave the plank after the first blast | Bomb3, Bomb3b |
| take the hole as soon as it opens | HoleBomb |
| trust the decoy | SlabE, Bomb5 |

#### 023·1 · Steady, Steady, Burst

Solution: `dir r · to 588 · jump 22 · grounded · dir l · to 372 · jump 22 · to 300 · dir 0 · grounded · wait 175 · dir r · to 800 · jump 22 · grounded · to 975 · dir 0 · grounded · dir l · to 574 · dir r · to 1100 · jump 16 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| run on into the first bullet | Steady |
| walk out on the left | – |
| go on against the burst | Burst |
| jump the burst's first bullet | Burst |
| walk on after the platform | LastShot |
| walk back to meet the bullets | Behind |
| walk straight to the door | DoorHole |

#### 023·2 · Dig It Yourself

Solution: `dir l · to 700 · dir l · to 392 · dir r · to 470 · dir l · to 452 · dir 0 · wait 22 · dir l · jump 20 · grounded · dir r · to 440 · dir 0 · wait 105 · dir l · to 392 · dir r · to 470 · dir l · to 452 · dir 0 · wait 22 · dir l · jump 20 · grounded · dir r · to 440 · dir 0 · wait 115 · dir l · to 392 · dir r · to 470 · dir l · to 452 · dir 0 · wait 22 · dir l · jump 20 · grounded · dir r · to 440 · dir 0 · wait 125 · dir l · to 300 · dir 0 · wait 16 · dir l · jump 20 · grounded · dir r · to 440 · dir 0 · wait 170 · dir r · to 909 · dir l · to 700 · dir 0 · wait 46 · dir l · jump 20 · grounded · wait 2 · jump 20 · grounded · dir r · to 1176 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk off the ledge on the right | – |
| press and walk away | Button1, Shot1 |
| hide under the ledge | Button1, Shot1 |
| turn at the last button as at the others | Button4, Shot4 |
| run on through the tunnel | Block4, Fifth |
| run right behind the fourth bullet | Block4, Fifth |
| follow the fifth bullet at once | Fifth, Sixth |

#### 023·3 · Wrong Way Round

Solution: `dir l · to 312 · dir 0 · grounded · dir r · to 1034 · dir 0 · grounded · dir l · to 610 · dir r · to 984 · dir 0 · grounded · dir l · to 216 · dir 0 · grounded · dir r · to 640 · dir l · clear 300`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk out on the right | – |
| stop in the first corridor | Volley1 |
| stop at the old gap of the second | Volley2, Gap2 |
| go on to the third corridor's old gap | Gap3, Volley3 |
| rest below the third gap | Volley4 |
| stop at the fourth corridor's old gap | Gap4, Volley4 |
| run after the door | Exit, DoorShot |

#### 023·4 · The Decoy

Solution: `dir r · to 1070 · launched · aim 1176 · launched · aim 1100 · grounded · dir l · to 870 · jump 22 · aim 690 · grounded · dir l · to 592 · jump 22 · to 562 · dir 0 · grounded · jump 22 · grounded · jump 22 · grounded · dir r · jump 22 · to 590 · dir 0 · grounded · dir l · jump 22 · to 562 · dir 0 · grounded · dir l · to 446 · jump 22 · to 316 · dir 0 · grounded · dir l · to 262 · jump 22 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| press the button | Button, Cannon, Missile |
| turn back into the tunnel | Gate, Cannon, Missile |
| stand still on the slab | Gate, Missile |
| rest on the first row | Missile |
| rest below the top | Missile |

#### 023·5 · Three Buttons Up

Solution: `dir l · to 412 · jump 16 · to 283 · dir r · to 316 · jump 16 · to 604 · jump 16 · to 892 · jump 16 · to 1001 · dir l · to 980 · jump 16 · to 692 · jump 16 · to 535 · dir r · to 580 · jump 16 · aim 655 · launched · aim 792 · launched · aim 916 · launched · aim 744 · launched · aim 655 · grounded · dir l · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| rest after the first button | Button1, Missile |
| rest after the second button | Button2, Missile |
| rest after the third button | Pressed3, Missile |
| walk off the floor | – |

#### 024·1 · Heads Down

Solution: `dir r · to 236 · dir 0 · grounded · wait 38 · dir r · to 486 · dir 0 · wait 8 · dir r · to 726 · dir 0 · wait 8 · dir r · to 850 · dir 0 · grounded · grounded · wait 45 · dir r · wait 90 · to 1168 · dir 0 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Right | Cap1 |
| walk out on the left | – |
| rise under the first column | Teeth1 |
| rise under the third column | Column3, Teeth3 |
| fly past the fourth cap too low | Pit |
| rest before the door | LastFloor |

#### 024·2 · Five Higher

Solution: `to 1210 · dir l · to 280 · dir 0 · wait 20 · to 1072 · dir 0 · wait 70 · grounded · dir l · to 950 · dir 0 · grounded · dir l · to 470 · dir 0 · wait 130 · to 690 · dir 0 · wait 90 · dir r · to 836 · to 925 · dir 0 · grounded · dir l · to 660 · dir 0 · clear 300`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| leave the third button at once | Hole |
| stay under the fifth button | FloorM |
| rest on the right post | PostB |
| steer past the right post | FloorR |
| leave the post too late | PostB |

#### 024·3 · Lower, Lower

Solution: `wait 20 · to 1130 · dir 0 · wait 100 · dir l · to 990 · dir 0 · wait 80 · dir l · to 846 · dir 0 · wait 60 · dir l · to 700 · dir 0 · wait 40 · dir r · to 736 · dir 0 · wait 60 · dir l · to 560 · dir 0 · wait 60 · dir l · to 430 · dir 0 · wait 40 · dir r · to 780 · wait 1 · dir l · to 540 · dir 0 · wait 30 · dir l · to 82 · dir 0 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Right at the spawn | – |
| hold Left | – |
| miss the second button | – |
| go on without looking at the fourth button | Button4 |
| stand still after the sixth button | Button6, SpikeL |
| run to the door after the sixth button | Button6, SpikeL |
| run back without looking at the floor | Hole |
| wait after the new button | Pressed |

#### 024·4 · Every Second and a Quarter

Solution: `wait 36 · dir l · to 446 · dir 0 · wait 4 · grounded · dir r · to 910 · dir l · to 356 · dir 0 · wait 150 · grounded · dir r · to 414 · dir 0 · wait 74 · dir r · to 524 · dir 0 · grounded · dir r · to 552 · dir 0 · wait 44 · dir r · to 642 · dir 0 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| stay on the fifth row | Ceiling |
| stay on the seventh row | Ceiling, Row7 |
| walk on over the last row | Row8End |
| press Jump at the gap | Row8End |
| wait on the last row | Row8End |

#### 024·5 · Twelve Cells

Solution: `to 176 · dir 0 · jump 4 · wait 13 · dir r · to 282 · dir 0 · grounded · jump 4 · dir r · to 400 · wait 10 · to 446 · dir 0 · grounded · jump 4 · wait 60 · grounded · jump 4 · wait 14 · dir r · to 556 · dir 0 · grounded · dir r · to 566 · dir 0 · wait 112 · dir r · to 740 · dir 0 · jump 4 · dir r · to 850 · dir 0 · grounded · dir r · to 888 · dir 0 · jump 4 · dir r · to 984 · dir 0 · grounded · dir r · to 1008 · dir 0 · jump 4 · dir r · to 1150 · dir 0 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| jump at the start | – |
| walk on | – |
| jump on the run | – |
| hold Right all the way from the first floor | Second |
| rest on the second floor | Second |
| steer right at once from the third floor | Slider |
| jump over the hole, under the ghost | Hole |
| walk on over the long floor | Hole |
| land on all of the sixth floor | Shrink |
| come down short of the door | DoorTeeth |

#### 025·1 · Mirror Image

Solution: `to 1110 · dir 0 · wait 6 · jump 2 · to 1062 · dir 0 · grounded · jump 2 · to 988 · dir 0 · grounded · jump 2 · to 1030 · dir 0 · grounded · jump 2 · to 988 · dir 0 · grounded · jump 2 · to 1030 · dir 0 · grounded · jump 2 · to 988 · dir 0 · grounded · jump 2 · to 1030 · dir 0 · grounded · jump 2 · to 988 · dir 0 · grounded · to 706 · dir 0 · wait 20 · to 676 · jump 2 · to 580 · dir 0 · grounded · to 514 · dir 0 · wait 20 · to 484 · jump 2 · to 390 · dir 0 · grounded · dir l · to 262 · dir 0 · grounded · to 302 · dir 0 · grounded · to 274 · dir 0 · grounded · to 302 · dir 0 · grounded · to 274 · dir 0 · grounded · to 302 · wait 2 · to 240 · to 120 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Left | – |
| walk out on the right | – |
| go right at the top | BlockR |
| run over the beam | Gap |
| run on after the first gap | Gap2 |
| hold on to the face | Face |
| trust the last step | – |
| rest on the last inner step | LastInner |

#### 025·2 · Four Towers

Solution: `jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · dir r · to 252 · wait 20 · grounded · to 402 · dir 0 · wait 12 · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · to 506 · dir 0 · wait 20 · jump 2 · to 540 · to 506 · dir 0 · grounded · wait 40 · to 520 · jump 2 · to 612 · dir 0 · grounded · dir r · to 838 · dir 0 · grounded · to 978 · dir 0 · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · dir r · to 1176 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk right | – |
| jump to the second tower | Teeth2 |
| drop down the second shaft | Runner |
| jump to the fourth tower | Teeth4 |
| rest at the bottom of the third shaft | Teeth |
| try the corridor first | Runner |
| rest on the ladder | Runner |

#### 025·3 · The Pit Below

Solution: `to 92 · jump 2 · to 206 · dir 0 · grounded · jump 2 · to 212 · dir 0 · grounded · jump 2 · to 212 · dir 0 · grounded · jump 2 · to 212 · dir 0 · grounded · jump 2 · to 214 · dir 0 · grounded · to 262 · dir 0 · wait 8 · jump 2 · to 314 · dir 0 · grounded · to 368 · dir 0 · wait 20 · jump 2 · to 396 · to 366 · dir 0 · grounded · wait 45 · to 384 · jump 2 · to 556 · dir 0 · grounded · to 590 · dir 0 · jump 2 · to 600 · dir 0 · grounded · wait 4 · jump 2 · to 650 · dir 0 · grounded · to 706 · dir 0 · wait 10 · to 716 · jump 2 · to 800 · dir 0 · grounded · wait 30 · dir r · to 940 · grounded · to 1000 · jump 2 · dir r · to 1224 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Right | – |
| jump out on the left | – |
| jump to the running platform | P2 |
| fall straight after it left | – |
| stop on the last tile but one | Drop |
| wait for the door to come nearer | R1 |

#### 025·4 · The Door Comes to You

Solution: `to 100 · jump 2 · to 190 · dir 0 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · to 230 · jump 2 · dir r · to 600 · wait 42 · dir 0 · grounded · to 690 · dir 0 · wait 200 · to 716 · jump 2 · to 800 · dir 0 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · to 852 · jump 2 · to 930 · dir 0 · grounded · dir r · to 1140 · dir 0 · wait 30 · to 1072 · jump 2 · to 1042 · dir 0 · grounded · to 1006 · jump 2 · to 846 · dir 0 · grounded · dir l · to 750 · wait 10 · to 706 · dir 0 · wait 12 · dir l · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Right | – |
| wait on the first ladder | WallL |
| fall straight down the shaft | Shaft |
| wait at the end of the beam | WallR |
| run back over the beam | BeamEnd |
| fall straight beside the column | Split |

#### 025·5 · No Floor

Solution: `to 634 · jump 2 · to 604 · dir 0 · grounded · to 588 · jump 2 · to 505 · grounded · jump 2 · wait 1 · to 480 · dir 0 · grounded · jump 2 · grounded · to 516 · jump 2 · to 600 · dir 0 · grounded · to 700 · jump 2 · to 790 · dir 0 · grounded · to 830 · jump 2 · to 850 · dir 0 · grounded · jump 2 · grounded · to 836 · jump 2 · to 796 · dir 0 · grounded · dir l · to 700 · dir 0 · grounded · to 708 · jump 2 · to 790 · dir 0 · grounded · to 830 · jump 2 · to 850 · dir 0 · grounded · jump 2 · grounded · to 696 · dir 0 · wait 6 · jump 2 · grounded · jump 2 · to 655 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| go right first | – |
| rest on the first left platform | Half, LowBlock |
| stay on the centre block | Box |
| climb the left side | – |
| jump straight for the door | Saw |
| rest beside the door | DoorR |
<!-- generated:end routes -->

## Evidence (tests, device, validator)

<!-- generated:begin evidence -->
Test run: `tests/output/scope_batch.json` · 2026-12-22T13:32:40 · Godot 4.7.2-stable (official) · 586 tests · 19019 checks · 0 failed · 1 skipped · 100.3 s · scope batch

Device replay (state-based, `qa_app.py play`): 25/25 stages cleared first try, 0 time stretch, avg FPS 58.3–59.8 (device_play_21-27.json, device_play_22-24.json)

Validator: 0 errors · 0 warnings · 6 info (report-only)

| Stage | Code | Severity | Message |
|---|---|---|---|
| l021_s05 | EXIT_UNREACHABLE | info | no static jump path to exit (888.0, 528.0); dynamic: bot-verified (Rule, Blocks: suite 19 plays the solution) |
| l022_s02 | EXIT_UNREACHABLE | info | no static jump path to exit (78.0, 192.0); dynamic: bot-verified (PairA, BombB, StepB, PairC, BetweenC, BombD, StepD, DoorBomb: suite 19 plays the solution) |
| l023_s04 | EXIT_UNREACHABLE | info | no static jump path to exit (168.0, 144.0); dynamic: bot-verified (Missile, Springs: suite 19 plays the solution) |
| l023_s05 | EXIT_UNREACHABLE | info | no static jump path to exit (648.0, 144.0); dynamic: bot-verified (Missile, Missile2, Springs: suite 19 plays the solution) |
| l024_s02 | EXIT_UNREACHABLE | info | no static jump path to exit (648.0, 112.0); dynamic: bot-verified (Rule: suite 19 plays the solution) |
| l025_s03 | EXIT_UNREACHABLE | info | no static jump path to exit (1224.0, 384.0); dynamic: bot-verified (P2, Drop, Helper: suite 19 plays the solution) |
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
| 022·1 | 4 | 2 / 2 / 0 | 4 / 0 / 0 | – |
| 022·2 | 18 | 11 / 5 / 2 | 7 / 11 / 0 | pause-stuck after step 5 'to 1078', 54 'to 302' |
| 022·3 | 5 | 1 / 4 / 0 | 5 / 0 / 0 | – |
| 022·4 | 8 | 1 / 7 / 0 | 8 / 0 / 0 | – |
| 022·5 | 20 | 16 / 4 / 0 | 15 / 5 / 0 | – |
| 023·1 | 11 | 6 / 5 / 0 | 8 / 3 / 0 | – |
| 023·2 | 23 | 9 / 14 / 0 | 16 / 7 / 0 | – |
| 023·3 | 1 | 1 / 0 / 0 | 1 / 0 / 0 | – |
| 023·4 | 14 | 1 / 13 / 0 | 13 / 1 / 0 | – |
| 023·5 | 2 | 1 / 1 / 0 | 2 / 0 / 0 | – |
| 024·1 | 8 | 8 / 0 / 0 | 8 / 0 / 0 | – |
| 024·2 | 9 | 7 / 2 / 0 | 3 / 6 / 0 | – |
| 024·3 | 10 | 7 / 3 / 0 | 10 / 0 / 0 | – |
| 024·4 | 10 | 3 / 6 / 1 | 0 / 5 / 5 | pause-stuck after step 5 'grounded'<br>BYPASS run-on after step 12 'grounded' clears; skipped: wait 74, wait 44<br>BYPASS run-on after step 14 'to 414' clears; skipped: wait 74, wait 44<br>BYPASS run-on after step 18 'to 524' clears; skipped: wait 44<br>BYPASS run-on after step 20 'grounded' clears; skipped: wait 44<br>BYPASS run-on after step 22 'to 552' clears; skipped: wait 44 |
| 024·5 | 12 | 11 / 1 / 0 | 12 / 0 / 0 | – |
| 025·1 | 27 | 24 / 3 / 0 | 27 / 0 / 0 | – |
| 025·2 | 37 | 26 / 11 / 0 | 21 / 16 / 0 | – |
| 025·3 | 22 | 19 / 3 / 0 | 22 / 0 / 0 | – |
| 025·4 | 31 | 23 / 8 / 0 | 28 / 0 / 3 | BYPASS run-on after step 66 'grounded' clears; skipped: wait 10, wait 12<br>BYPASS run-on after step 68 'to 750' clears; skipped: wait 10, wait 12<br>BYPASS run-on after step 70 'to 706' clears; skipped: wait 12 |
| 025·5 | 25 | 18 / 7 / 0 | 25 / 0 / 0 | – |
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
