# Batch 16 · Level 050 "All the Way Up" (built as Level 046, renumbered 2026-12-25)

One file per batch (Phase 4.2.1). Sections between `generated` markers are written by
`python3 tools/levels/batch_report.py <A-B> --doc docs/BATCH_16.md`: never edit them by hand. Edit the
spec (`tools/levels/batch*/lNNN.py`) or rerun the tests, then regenerate. `--check` fails when the
doc no longer matches the spec and the latest runs.

Rules live in one place and are linked, not repeated: [CLAUDE.md](../CLAUDE.md) (no cloud storage, git),
[LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md) (Reference-first, VTC, gates),
[templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

## Research notes (hand-written)

The reference was played by the **owner** on 2026-12-24 and recorded passively; cleared through the door, no stage with Skip.

| Level | Measured notes | Spec | Tests |
|---|---|---|---|
| 050 (built as 046) | [batch16_l46_measured.md](research/batch16_l46_measured.md) | **5 / 5, draft** | suites 18, 19, 27, 35, 57 |

Captures stay on the home Mac (`~/qaplay-runs/batch16/`), never in git or a cloud drive.

## Overview

<!-- generated:begin overview -->
| Level | Name | Reference | Goal |
|---|---|---|---|
| 050 | All the Way Up | reference L46 | Nothing up here will kill you. That would be quicker. |

| Stage | Name | Tier | Par (s) | Deaths exp. | Bot clear (s) | Narrowest window (f) | R | A | Wrong routes |
|---|---|---|---|---|---|---|---|---|---|
| 050·1 | The Long Way Round | D7 | 21.0 | 6–14 | 16.23 | 11 | 5 | 4 | 8 |
| 050·2 | Do Not Stare | D7 | 31.0 | 8–20 | 23.15 | 7 | 4 | 7 | 7 |
| 050·3 | Spring Cleaning | D7 | 12.0 | 5–15 | 8.92 | 17 | 4 | 6 | 6 |
| 050·4 | Round the Tower | D7 | 29.0 | 8–20 | 22.32 | 15 | 7 | 6 | 7 |
| 050·5 | Round Trip | D7 | 36.0 | 5–15 | 24.50 | 6 | 7 | 7 | 7 |
<!-- generated:end overview -->

## Reference → ours (R/A mapping)

<!-- generated:begin mapping -->
#### 050·1 · The Long Way Round

Why harder: In the reference every trap sits at its place and does the same each time: ten falls, then it is known by heart. Here the holes answer the jump he makes, so the place is never the point: he has to see where he will land.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R46-1-1: the first corridor has a place without a floor, and under it a way back to the beginning (in the reference it cannot be seen, here it can: see A1) | Ground | RETAINED |
| R2 | R46-1-2: on the block by the shaft the inner half rises and shoves him off: he has to jump onto it | Pillar | RETAINED |
| R3 | R46-1-3: the top floor goes behind him and leaves only a piece, he has to keep going | Behind | RETAINED |
| R4 | R46-1-4: a hole ahead of him, a small one first, a wider one after it | Ahead | RETAINED |
| R5 | R46-1-5: the door at the end has no floor in front of it and is not where he saw it | Door, Last | RETAINED |
| A1 | A46-1-1: the hole goes to where he is going to land; a jump from a stand calls it to his feet and leaves the way free | Ground, Middle, Last | ADDED |
| A2 | A46-1-2: a second way up, the step in the middle: quicker, but its rise takes the floor beside it and the edge above it away | Step, StepFloor, Tip | ADDED |
| A3 | A46-1-3: after the first fall a lift from the bottom to the second floor; it does not wait up there, and lets him off on the wrong side of the pillar | Fell, Lift | ADDED |
| A4 | A46-1-4: the door goes once more, over the gap that his last jump has called | Door, Last | ADDED |

#### 050·2 · Do Not Stare

Why harder: In the reference the steps are invisible and learnt by falling, and the pillar can be jumped at one spot that nothing shows. Ours answers what he does: everything helps him as soon as he looks away, and the same pillar is what throws him out of one corridor and what lifts him out of the next.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R46-2-1, -8: the ladder shows itself when he is near, and all of it jumps aside when he jumps off the top rung: towards the shelf he lands on it, straight up he falls through | Ladder | RETAINED |
| R2 | R46-2-3, -4: the wide space is crossed on steps he does not see from the shelf; next to them it goes down to the floor | Shy, @terrain | RETAINED |
| R3 | R46-2-5: a pillar runs at him along the corridor and pushes him out of it | PusherA | RETAINED |
| R4 | R46-2-9: another one comes up in front of the door when he thinks he is there | PusherC, @exit | RETAINED |
| A1 | A46-2-1: the steps are gone only while he looks at them: he turns round before he comes down, or jumps past their middle; the one he stands on stays | Shy | ADDED |
| A2 | A46-2-2: a second way up from the floor: rungs in a zigzag on the right wall that go from under anybody who stands still on them; it ends on the last two steps | Restless | ADDED |
| A3 | A46-2-3: the pillar is as high as the corridor as long as he looks at it. With his back turned it ducks, and he jumps over it | PusherA | ADDED |
| A4 | A46-2-4: in the next corridor the same pillar comes from behind and pushes him over the edge, and it is the only lift: he lands on it, stands still, and it carries him up | PusherB | ADDED |
| A5 | A46-2-5: at the door a second pillar comes right behind the first: whoever turns back to the door after one jump is pushed off the roof | PusherD | ADDED |
| A6 | A46-2-6: a switch where the corridor begins: from then on the steps stay, whatever he looks at. The second climb is short | SwitchStay | ADDED |
| A7 | A46-2-7: a line under the edge of the second corridor catches whoever drops straight off it: one corridor lost, not the whole climb | Landing | ADDED |

#### 050·3 · Spring Cleaning

Why harder: In the reference every spring waits for him and throws straight up; he bounces until things are in line, and the eight minutes are misses. Ours lets him down on the second bounce, throws where he looks, turns its block, and the door leaves him half the time. A fall costs seconds: ledges, the row and a spring in the floor bring him back.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R46-3-1, -2: a narrow tower climbed from spring to spring, each on a block or in the air, each a jump of the same height; nothing kills | ShortFloor, Short1, Short2, Short3, LedgeL, LedgeR, @terrain | RETAINED |
| R2 | R46-3-3: a row of small springs that slides sideways through the tower, out at one wall and in at the other | Row1, Row2, Row3, Row4 | RETAINED |
| R3 | R46-3-4: under the door springs in the air, one in the middle and one on each side | Middle, Right, Left | RETAINED |
| R4 | R46-3-6: the door stands in a niche with one open side; it turns away when he comes in front of it | Niche, @exit | RETAINED |
| A1 | A46-3-1: a spring throws him once; it stays down until he has touched something else. Bouncing on one spot until the next one is in line, the habit of the reference, ends on a flat spring | ShortFloor, Short1, Short2, Short3, LongFloor, LongBlock, Middle, Right, Left | ADDED |
| A2 | A46-3-2: a second way up, on the left: springs that throw twice as high, and the way he is looking when he lands | LongFloor, LongBlock, Long | ADDED |
| A3 | A46-3-3: the block turns a quarter after its throw: straight up from it there is nothing, but beside it the spring now points across the tower | Turner | ADDED |
| A4 | A46-3-4: the row turns round every time he bounces on it | Row1, Row2, Row3, Row4 | ADDED |
| A5 | A46-3-5: the niche turns away on both sides, and gives him 3 s to come round (the reference: 6 s, and only on one side) | Niche | ADDED |
| A6 | A46-3-6: once he has been on a ledge half way, a spring comes out of the floor that throws him straight back up to the ledges | Quick | ADDED |

#### 050·4 · Round the Tower

Why harder: In the reference the squares hang still and there is one way up, learned by falling off it. Ours says what it wants: squares that go up take him up, those that come down take him down, the last rungs are where he is not, and the door runs from a jump. A fall costs him the storey, not the tower.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R46-4-1: he starts under the door, at the very top, and the only way out is the shaft: down to the floor | @terrain, Exit | RETAINED |
| R2 | R46-4-2, -3: hatched squares send him round the tower, out into the free air on the right: he has to steer back at once | Squares | RETAINED |
| R3 | The springs on the floor throw him to the first rungs | FloorSprings, Rungs | RETAINED |
| R4 | R46-4-7, -8: on the left the wall comes out below him rung by rung, and a piece four spaces high shoots out just above him | Side, LeftRungs | RETAINED |
| R5 | R46-4-6, -9: on the right a spring under a square that puts him into the shaft, and a second spring that comes out of the tower beside it | Spring, Over, Outside | RETAINED |
| R6 | R46-4-11: passages through the tower that open when he comes to them | Low1, Low2, High1, High2 | RETAINED |
| R7 | R46-4-12: the slab with the door slides away from him and leaves a hole over the shaft | Slab | RETAINED |
| A1 | A46-4-1: the squares go round. Up on the left: a lift. Down on the right: they throw him back to the floor | Squares | ADDED |
| A2 | A46-4-2: from the first passage two ways lead on: the left side pushes (count four rungs, wait under the block, but not for long, the wall comes up behind him), the right side has rungs that go from under him and the two springs | Side, RightRungs, Outside | ADDED |
| A3 | A46-4-3: the square over the spring comes after him sideways: whoever does not go back over it with the first throw of the outer spring (the reference's owner bounced twice) has it between himself and the rungs, or over his head | Over | ADDED |
| A4 | A46-4-4: the last rungs are only out on the side where he is not, and follow him 3.6 s later: through the second passage and up at once | TopRungs | ADDED |
| A5 | A46-4-5: the door changes ends whenever he jumps. The jump that clears the reference ends in the hole; a hop on the spot brings the door to him | Slab | ADDED |
| A6 | A46-4-6: a passage that has opened stays open: whoever falls down the shaft with a hand on its wall falls no farther than that | Low1, Low2, High1, High2 | ADDED |

#### 050·5 · Round Trip

Why harder: The reference took the owner 27 minutes, because the mistakes near the top send him all the way back. Ours is a third as high, and what threw him down once carries him up the next time. What is hard is that the mountain does everything twice, and the second time means something else.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R46-5-1: one very tall room; a staircase of blocks, and above it a row of small ones the other way | @terrain, Step | RETAINED |
| R2 | R46-5-3: a hill of steps, a small place beside it with a ladder over it, and as he stands there a slab comes out over his head's height | Shove | RETAINED |
| R3 | R46-5-4: tall pillars, each higher than the last; each has a foot that carries him up along it | Foot1, Foot2, Foot3 | RETAINED |
| R4 | R46-5-5: springs on blocks in the air, and one slides away when he comes | Spring1, Runner, Spring2, Spring3 | RETAINED |
| R5 | R46-5-6: a long slab; a pillar comes up behind him and walks after him, a piece of the slab goes down, and the ladder can only be reached from the top of the pillar | ChaserL, ChaserR, Tile | RETAINED |
| R6 | R46-5-7: over the ladder a row of slabs that slide against him | Slide1, Slide2 | RETAINED |
| R7 | R46-5-11: at the very top stands the door, and from there it goes all the way down to where he began | Exit, @exit | RETAINED |
| A1 | A46-5-1: a step sinks under him down to the ground: who stays on it is carried up twice as high, who jumps at once gets up the wall, who jumps late walks back to it. From then on it waits at the bottom, a lift for every later fall | Step, Foot2 | ADDED |
| A2 | A46-5-2: the slab that throws him down stays out and is a stair the next time. The second one, higher up, looks the same and must not be fled from: it is the bridge | Shove, Bridge | ADDED |
| A3 | A46-5-3: two ways from the second storey: over the pillars (short, and a fall costs a storey) or over the springs (longer, and a fall costs nothing) | Foot1, Foot2, Foot3, Spring1, Spring2, Spring3 | ADDED |
| A4 | A46-5-4: the third foot sinks like the two things before it, and does not come up again | Foot3 | ADDED |
| A5 | A46-5-5: the first spring runs away from him, the next one comes towards him: who runs after it as he has just learned jumps over it. Both stay where they went | Runner, Comer | ADDED |
| A6 | A46-5-6: whichever way he came, the pillar comes up behind his back; it pushes him over the piece that sinks, or he turns round and rides it | ChaserL, ChaserR, Tile | ADDED |
| A7 | A46-5-7: the door falls through every floor down to the place he started from, and he goes after it: along the wall, past the lift that helps him up again | Exit, Trapdoor, Hatch | ADDED |
<!-- generated:end mapping -->

## Solutions and wrong routes

<!-- generated:begin routes -->
#### 050·1 · The Long Way Round

Solution: `dir r · to 226 · jump 2 · grounded · jump 2 · grounded · to 440 · dir 0 · wait 8 · jump 2 · dir r · to 888 · dir 0 · wait 8 · jump 2 · dir r · grounded · to 1126 · jump 2 · grounded · jump 2 · grounded · dir l · to 1214 · jump 2 · grounded · to 716 · jump 2 · to 262 · jump 2 · grounded · to 178 · dir 0 · wait 14 · jump 2 · grounded · dir r · to 184 · jump 2 · grounded · to 614 · jump 2 · grounded · to 846 · jump 2 · grounded · to 1080 · dir 0 · wait 6 · jump 2 · dir r · grounded · dir 0 · wait 30 · dir l · wait 6 · dir 0 · wait 8 · jump 2 · dir l · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| the reference's way: a running jump over the bad place | Ground |
| a running jump on the second floor too | Ground, Middle |
| a rest on the pillar | Pillar |
| a look round on the top floor | Behind |
| run on along the top | Behind, Ahead |
| a running jump to the door | Last, Door |
| run after the door and jump | Door, Last |
| wait too long on the step | Step, StepFloor, Tip |

#### 050·2 · Do Not Stare

Solution: `dir l · to 104 · dir 0 · wait 8 · jump 6 · grounded · jump 6 · grounded · jump 6 · grounded · wait 4 · dir r · jump 6 · grounded · to 222 · jump 6 · grounded · to 632 · jump 6 · grounded · to 732 · jump 6 · grounded · wait 1 · jump 6 · grounded · jump 6 · wait 8 · dir l · wait 1 · dir 0 · grounded · wait 6 · jump 6 · grounded · dir l · jump 6 · grounded · to 600 · dir r · wait 2 · dir 0 · wait 26 · jump 6 · grounded · dir l · to 172 · jump 6 · grounded · wait 4 · jump 6 · grounded · dir r · to 84 · jump 6 · grounded · to 800 · jump 6 · wait 14 · dir 0 · grounded · wait 100 · dir l · wait 6 · jump 6 · grounded · to 560 · dir r · wait 2 · dir 0 · wait 18 · jump 6 · grounded · wait 8 · jump 6 · grounded · dir l · clear 300`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk on from the shelf | Ladder |
| straight up from the top rung | Ladder |
| rest on the wall ladder | Restless |
| jump at the pillar, as in the reference | PusherA |
| run away from it | PusherA |
| run on in front of the lift | PusherB |
| one jump at the door, then back | PusherC, PusherD |

#### 050·3 · Spring Cleaning

Solution: `to 490 · jump 10 · to 430 · dir r · wait 2 · dir 0 · launched · wait 8 · to 606 · dir l · wait 2 · dir 0 · launched · wait 6 · aim 446 · grounded · to 452 · dir 0 · wait 20 · jump 8 · aim 410 · launched · to 502 · aim 516 · launched · to 506 · dir 0 · up -275 · aim 458 · launched · to 500 · dir 0 · up -420 · down -230 · dir l · launched · dir r · to 800 · dir l · wait 2 · dir 0 · launched · wait 8 · aim 652 · launched · to 768 · wait 4 · dir 0 · up -850 · aim 660 · launched · to 530 · aim 514 · launched · dir 0 · wait 4 · dir r · clear 60`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| the long spring, looking at the wall | LongFloor |
| bounce on the same spring again | Short2 |
| up and down on the block that turns, then off to the left | Turner |
| thrown across without steering | Turner |
| the last long spring, looking right | Long |
| straight to the open side of the door | Niche |

#### 050·4 · Round the Tower

Solution: `wait 5 · to 392 · launched · dir r · to 452 · dir 0 · grounded · hop 3 · hop 3 · hop 3 · hop 3 · hop 3 · wait 58 · dir l · to 852 · dir 0 · grounded · dir l · to 690 · jump 3 · to 460 · dir 0 · grounded · hop 3 · hop 3 · hop 3 · hop 3 · wait 130 · hop 3 · hop 3 · hop 3 · hop 3 · wait 125 · hop 3 · hop 3 · wait 20 · dir r · to 616 · jump 3 · to 836 · dir 0 · grounded · hop 3 · hop 3 · hop 3 · hop 3 · hop 3 · dir l · jump 3 · to 800 · dir 0 · grounded · wait 20 · hop 3 · wait 15 · dir l · clear 100`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| up the right side from the floor, against the squares | Squares |
| out of the lift and wait to see where he is | Squares |
| up the left side without a stop | Side |
| wait too long under the block | Side |
| straight up from the spring | Spring, Over |
| the reference's way: bounce outside until it suits him | Outside, Over |
| the reference's way: jump to the door | Slab |

#### 050·5 · Round Trip

Solution: `dir l · to 1090 · jump 16 · to 995 · jump 16 · to 876 · jump 16 · to 756 · jump 16 · to 660 · dir r · to 696 · jump 16 · to 838 · jump 16 · to 1019 · jump 16 · to 1130 · grounded · jump 16 · to 1220 · dir 0 · grounded · jump 16 · grounded · dir l · to 1206 · jump 16 · to 1100 · jump 16 · to 991 · jump 16 · to 895 · jump 16 · to 796 · jump 16 · to 655 · dir 0 · grounded · jump 16 · grounded · jump 16 · grounded · jump 16 · grounded · wait 70 · dir r · to 905 · jump 16 · grounded · jump 16 · to 1010 · grounded · dir l · to 990 · jump 16 · to 866 · dir 0 · grounded · wait 45 · dir l · to 798 · jump 16 · to 680 · dir 0 · grounded · up -425 · wait 6 · dir l · to 598 · jump 16 · to 474 · dir 0 · grounded · jump 16 · grounded · jump 16 · grounded · dir r · jump 16 · to 560 · grounded · to 610 · dir 0 · wait 22 · jump 16 · grounded · wait 45 · jump 16 · dir 0 · grounded · jump 16 · grounded · jump 16 · grounded · dir r · to 780 · jump 16 · to 884 · grounded · jump 16 · to 1019 · jump 16 · to 1120 · grounded · to 1224 · grounded · dir l · to 1172 · dir 0 · grounded · dir r · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| off the step when it is already sinking | Step |
| look at the ladder first | Shove |
| jump from the second slab as from the first | Bridge |
| reference: trust every foot of every pillar | Foot3 |
| run after the third spring as after the second | Comer |
| wait under the ladder | Tile |
| take a breath on the row | Slide1 |
<!-- generated:end routes -->

## Evidence (tests, device, validator)

<!-- generated:begin evidence -->
Test run: `tests/output/scope_batch.json` · 2026-12-24T20:44:28 · Godot 4.7.2-stable (official) · 952 tests · 34335 checks · 0 failed · 1 skipped · 270.3 s · scope batch

Device replay (state-based, `qa_app.py play`): 5/5 stages cleared first try, 0 time stretch, avg FPS 58.7–59.7 (device_play_46.json (the level was 046 then))

Validator: 0 errors · 0 warnings · 4 info (report-only)

| Stage | Code | Severity | Message |
|---|---|---|---|
| l050_s01 | EXIT_UNREACHABLE | info | no static jump path to exit (1030.0, 192.0); dynamic: bot-verified (Ground, Middle, StepFloor, Tip, Behind, Ahead, Last: suite 19 plays the solution) |
| l050_s02 | EXIT_UNREACHABLE | info | no static jump path to exit (132.0, -240.0); dynamic: bot-verified (Ladder, Shy, Restless, PusherA, PusherB, PusherC, PusherD: suite 19 plays the solution) |
| l050_s03 | EXIT_UNREACHABLE | info | no static jump path to exit (672.0, -870.0); dynamic: bot-verified (LongFloor, LongBlock, ShortFloor, Short1, Short2, Short3, LedgeL, LedgeR, Quick, Row1, Row2, Row3, Row4, Turner, Long, Middle, Right, Left, Niche: suite 19 plays the solution) |
| l050_s05 | EXIT_TOO_CLOSE | info | exit within 2 tiles of spawn (a moving door ends there) |
<!-- generated:end evidence -->

## Feasibility probes (report only)

<!-- generated:begin feasibility -->
Report only (`tools/levels/feasibility_probe.gd`): after each step where Nib stands, *pause* = stop 2 s and finish the script, *run* = hold toward the exit. stuck = the scripted rest no longer clears (a timed-script desync or a softlock: a human checks which); blocked = alive at a wall (informational); bypass = a run-on clears while the skipped steps still held a jump / wait / aim.

| Stage | Probes | Pause: cleared / died / stuck | Run: died / blocked / cleared | Findings |
|---|---|---|---|---|

Not probed yet: 050
<!-- generated:end feasibility -->

## Decisions (hand-written)

No design gate from Level 033 on (owner, 2026-12-23). The choices made without asking are in [HANDOFF_BATCH_16.md](HANDOFF_BATCH_16.md) and in the "decisions" of each stage.

## Handoff (hand-written)

[HANDOFF_BATCH_16.md](HANDOFF_BATCH_16.md).
