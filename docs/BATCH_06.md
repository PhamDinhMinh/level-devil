# Batch 06 · Levels 026–027 (World 02)

One file per batch (Phase 4.2.1). Sections between `generated` markers are written by
`python3 tools/levels/batch_report.py 26-27 --doc docs/BATCH_06.md`: never edit them by hand. Edit the
spec (`tools/levels/batch*/lNNN.py`) or rerun the tests, then regenerate. `--check` fails when the
doc no longer matches the spec and the latest runs.

Rules live in one place and are linked, not repeated: [CLAUDE.md](../CLAUDE.md) (no cloud storage, git),
[LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md) (Reference-first, VTC, gates),
[templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

**Scope: only the first two levels of the batch.** Reference L28–L30 has not been recorded or analysed, and Level 028 must not be
started before the owner says so.

**Depends on Batch 05** (`feat/world-02-batch-05`): its engine parts, the World 02 set-up and the QA tools. Merge order: Batch 04, 05, 06.

## Research notes (hand-written)

| Level | Played (who cleared) | Deaths | Video | Measured notes | Spec | Engine | Tests |
|---|---|---|---|---|---|---|---|
| 026 | S1–S5 **owner**, recorded passively (2026-12-20) | 41 in 46 attempts | home Mac only | [batch06_l26_measured.md](research/batch06_l26_measured.md) | **draft, 5 / 5** | `Stage.view_flipped`, groups of teeth in `SpikeRunner`, small options | suites 18, 19, 21, 22, 27, 36 |
| 027 | S1–S5 **owner**, recorded passively (2026-12-20) | 84 in 89 attempts | home Mac only | [batch06_l27_measured.md](research/batch06_l27_measured.md) | **draft, 5 / 5** | `Beat`, `BeatSpikes`, `BeatBlock`, `ControlRule.beat_*`; bot command `tick` | suites 18, 19, 21, 22, 27, 37 |

Captures stay on the home Mac (`~/qaplay-runs/`), never in git or a cloud drive.

## Overview

<!-- generated:begin overview -->
| Level | Name | Reference | Goal |
|---|---|---|---|
| 026 | Invert | reference L26 | Down is up. The rooms know every trick you know, the other way round. |
| 027 | Rhythm | reference L27 | Something turns over 50 times a minute, and it never waits for him. |

| Stage | Name | Tier | Par (s) | Deaths exp. | Bot clear (s) | Narrowest window (f) | R | A | Wrong routes |
|---|---|---|---|---|---|---|---|---|---|
| 026·1 | The Ceiling Has Holes | D5 | 22.0 | 5–14 | 9.03 | 10 | 7 | 2 | 9 |
| 026·2 | The Closed Row Is Open | D5 | 24.0 | 6–16 | 8.33 | 9 | 6 | 2 | 6 |
| 026·3 | Upstairs, Downstairs | D6 | 16.0 | 7–18 | 7.35 | 6 | 6 | 2 | 7 |
| 026·4 | In No Hurry | D6 | 34.0 | 6–16 | 16.23 | – | 8 | 2 | 6 |
| 026·5 | Stepping Stones | D5 | 34.0 | 10–26 | 15.02 | 18 | 7 | 2 | 8 |
| 027·1 | Two Sets of Teeth | D5 | 10.0 | 6–18 | 9.92 | 6 | 3 | 2 | 7 |
| 027·2 | Fast, Slow | D6 | 26.0 | 6–18 | 21.45 | 7 | 7 | 2 | 8 |
| 027·3 | Every Other Floor | D5 | 30.0 | 5–14 | 17.03 | 8 | 5 | 2 | 7 |
| 027·4 | Pits and Pillars | D6 | 32.0 | 7–18 | 23.22 | 8 | 5 | 2 | 6 |
| 027·5 | Left Is Right | D7 | 14.0 | 10–30 | 8.58 | 16 | 5 | 2 | 6 |
<!-- generated:end overview -->

## Reference → ours (R/A mapping)

<!-- generated:begin mapping -->
#### 026·1 · The Ceiling Has Holes

Why harder: In the reference he may rest anywhere on the way back and the last steps to the door are safe; ours hurries him off the island and opens the floor he was born on.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R26-1-1: a shaft opens in front of him; it leads up and out of the screen | Shaft1 | RETAINED |
| R2 | R26-1-2: a second shaft opens | Shaft2 | RETAINED |
| R3 | R26-1-3: the second shaft gets twice as wide under the jump | Shaft2Wide | RETAINED |
| R4 | R26-1-4, -5, -9: the door runs off to the right, cannot be caught, and comes back in from the left, behind the spawn | Door | RETAINED |
| R5 | R26-1-6: the slab goes on to the screen's edge, and the edge kills | @stage.open_sides | RETAINED |
| R6 | R26-1-7: on the way back a third shaft opens | Shaft3 | RETAINED |
| R7 | R26-1-8: the first shaft steps over to where he wants to land | Shaft1Back | RETAINED |
| A1 | A26-1-1: the island between the two shafts does not wait: it goes 0.6 s after he has landed on it | Island | ADDED |
| A2 | A26-1-2: the place where he was born opens just before he reaches the door beside it | Birthplace | ADDED |

#### 026·2 · The Closed Row Is Open

Why harder: In the reference he may wait before the closed row and after the second fall for as long as he likes; ours drives him on from both places.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R26-2-1: four groups of teeth pop out at once, one of them right in front of him | Row1, Row2, Row2Wall, Row3 | RETAINED |
| R2 | R26-2-2, -3: two groups close over the landing place; they open again for whoever goes up to them | Row2, Row2Wall | RETAINED |
| R3 | R26-2-4: the group he has jumped over comes after him along the second lane | Row2 | RETAINED |
| R4 | R26-2-5, -6: a group hides as he comes and is back behind him, with two more in front | Row3, Row3b, Row3c | RETAINED |
| R5 | R26-2-7: only the pockets between the groups are safe | @terrain | RETAINED |
| R6 | R26-2-8: 1.95 s later a group sweeps the whole lane from the door's side | Sweep | RETAINED |
| A1 | A26-2-1: the very first group follows too, to the end of its lane: no waiting in front of the closed row | Row1 | ADDED |
| A2 | A26-2-2: the first landing place of the last lane grows teeth 0.6 s after he has come down on it | Landing | ADDED |

#### 026·3 · Upstairs, Downstairs

Why harder: The reference lets him breathe at the top of the stairs and run the last stretch without a jump; ours does neither.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R26-3-2: a saw comes out of every step, one each half second from his first jump | Stair1, Stair2, Stair3, Stair4 | RETAINED |
| R2 | R26-3-3, -4: a saw patrols the long floor and stops dead when he jumps over it | Patrol | RETAINED |
| R3 | R26-3-5, -6: half a second later it grows to three times its size and rolls after him | Patrol | RETAINED |
| R4 | R26-3-7: a small saw comes out right in front of the runner | Bump | RETAINED |
| R5 | R26-3-8, -9: a big saw comes in slowly on a pole, looks harmless, and is thrown at the door 1.4 s after he has reached the last floor | Thrown, Pole | RETAINED |
| R6 | R26-3-1: the pit and the edges kill | @terrain, @stage.open_sides | RETAINED |
| A1 | A26-3-1: the row of stair saws goes on: a fifth one on the long floor itself | Stair5 | ADDED |
| A2 | A26-3-2: a tooth comes up on the last run to the door, with the thrown saw behind him | Tooth | ADDED |

#### 026·4 · In No Hurry

Why harder: One jump answered every saw in the reference; ours sends the first one twice and the last one back again, both times when he thinks it is over.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R26-4-1: he walks at a quarter of his speed; his jump is the usual one | Slow | RETAINED |
| R2 | R26-4-4: the door runs on whenever he is almost there, four times | Door | RETAINED |
| R3 | R26-4-5: the first flight sends a saw from the front | Saw1 | RETAINED |
| R4 | R26-4-6: the second one sends it from behind | Saw2 | RETAINED |
| R5 | R26-4-7: the third saw stops in front of him, waits, and comes | Saw3 | RETAINED |
| R6 | R26-4-8: the fourth comes from behind again | Saw4 | RETAINED |
| R7 | R26-4-9: over the last piece of the way a jump hits a block that was not there: he has to step back first | Lid | RETAINED |
| R8 | R26-4-10: the edges behind the end walls kill | @stage.open_sides | RETAINED |
| A1 | A26-4-1: a second saw follows the first one 0.85 s later | Saw1b | ADDED |
| A2 | A26-4-2: the last saw turns round at the wall and comes back | Saw4 | ADDED |

#### 026·5 · Stepping Stones

Why harder: Our third pillar uses the bluff against him, and the free waiting of the reference ends there.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R26-5-1: the first pillar slips away to the left as soon as he has jumped | Pillar1 | RETAINED |
| R2 | R26-5-2, -3, -4: a square comes out of the wall; it takes him apart and puts him together on the next block | Square | RETAINED |
| R3 | R26-5-5: the second pillar dodges and comes back: a bluff | Pillar2 | RETAINED |
| R4 | R26-5-6: the same square travels on to the second pillar | Square | RETAINED |
| R5 | R26-5-7: it moves on to the third one and does nothing there | Square | RETAINED |
| R6 | R26-5-8: the real one comes in late, on the other side | SquareUp | RETAINED |
| R7 | R26-5-9: the door and its pillar run away to the left under him | Door | RETAINED |
| A1 | A26-5-1: the third pillar moves too, and it does not come back: the bluff was the second one | Pillar3 | ADDED |
| A2 | A26-5-2: the third pillar does not wait for ever: it leaves about a second after the real square has come | Pillar3 | ADDED |

#### 027·1 · Two Sets of Teeth

Why harder: The reference has a quiet place under the alcove and another one before the door; ours puts both of them on the clock.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R27-1-1, -2: two sets of teeth change places every 1.20 s; a life always starts with the same set up | Clock, UpperB1, UpperB2, LowerB1, LowerB2, UpperA1, UpperA2, LowerA1, LowerA2, LowerA3 | RETAINED |
| R2 | R27-1-3, -4: one set sinks, the floor is bare for a tenth of a second, the other one rises; the picture trembles with it | Clock | RETAINED |
| R3 | R27-1-7, -8: 6 s after he has left the upper corridor a saw comes out of the wall and grows until nothing gets past it | Saw | RETAINED |
| A1 | A27-1-1: the place where he comes down from the alcove belongs to a set too: no waiting there | Landing | ADDED |
| A2 | A27-1-2: so does the doorstep: the last run needs its moment as well | Doorstep | ADDED |

#### 027·2 · Fast, Slow

Why harder: The reference let the owner wait at the right edge for as many beats as needed and run home from the pit; ours takes the pier away and asks for one more stop.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R27-2-1, -2: after the first tick he runs two and a half times as fast, after the next one at less than half his speed, and so on, in the air too | Clock, Pace | RETAINED |
| R2 | R27-2-3, -4: he slides far when he lets go of the fast one; the height of the jump never changes | Pace | RETAINED |
| R3 | R27-2-5: a row of teeth that a slow jump cannot clear | Teeth | RETAINED |
| R4 | R27-2-6: a saw comes out of the second floor as he falls to it, and patrols | Patrol | RETAINED |
| R5 | R27-2-7: a hole opens in the third floor, right over the pit | HoleL, HoleR | RETAINED |
| R6 | R27-2-8: a pit that only a fast jump clears | @terrain | RETAINED |
| R7 | R27-2-9: both edges of the screen kill | @stage.open_sides | RETAINED |
| A1 | A27-2-1: teeth come up on the last stretch, right where the fast jump over the pit runs out | Step | ADDED |
| A2 | A27-2-2: the pier at the right edge, where he would wait for the fast beat, goes down 2 s after he has landed on it | Pier | ADDED |

#### 027·3 · Every Other Floor

Why harder: In the reference every cell that stays is safe for ever and the last step is a place to breathe; ours takes one of the cells back and hurries him over the end.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R27-3-1, -2: every second cell of all three floors slides away for 1.2 s and comes back for 1.2 s; a life starts with whole floors | Clock, F1a, F1b, F1c, F2a, F2b, F2c, F3a, F3b, F3c | RETAINED |
| R2 | R27-3-3: the second step was safe until he has nearly reached it; from then on it goes with the floors | Stone, Trust | RETAINED |
| R3 | R27-3-4: a piece of the roof drops as a wall in front of him while the piece beside it opens: the way on is over it | RoofDrops, RoofSlides | RETAINED |
| R4 | R27-3-5: whoever stands on a hole falls out of the room | @terrain | RETAINED |
| R5 | R27-3-6: the picture trembles with every change | Clock | RETAINED |
| A1 | A27-3-1: one of the safe cells grows teeth when he has rested there for more than one breath | Rest | ADDED |
| A2 | A27-3-2: the last two resting places, the end of the roof and the last step, give way about half a second after he has landed on them | RoofEnd, LastStep | ADDED |

#### 027·4 · Pits and Pillars

Why harder: The reference changes the roles once and warns him with nothing else; ours lets two more pillars run out while he counts.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R27-4-1, -2: every pit grows teeth for one beat and is bare for the next; the picture trembles with it | Clock, PitA, PitB, PitC, PitD, PitE, PitF, PitG, PitH, HoleTeeth | RETAINED |
| R2 | R27-4-3: the third pillar slides away from under the jump | PillarC | RETAINED |
| R3 | R27-4-4: a pit and the pillar behind it change roles once he is on his way: the pit is safe, the pillar has the teeth | PillarF, PitF, Past | RETAINED |
| R4 | R27-4-5: half a second later a pillar rises in the widest pit | PillarG | RETAINED |
| R5 | R27-4-6: the end of the last pit opens in front of the door | Hole | RETAINED |
| A1 | A27-4-1: the second pillar is safe for one beat only: the next time the teeth come up, they come up there too | PillarB, OnB | ADDED |
| A2 | A27-4-2: the pillar that came to help goes down again 2.2 s after he has landed on it | PillarG | ADDED |

#### 027·5 · Left Is Right

Why harder: The reference let him stand on the first four blocks for as long as he liked, and its last jump could slide into the door; ours keeps the clock in his neck from the third block on and asks for one more run at the end, with the right button.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R27-5-1, -3: Left and Right swap on every tick, at once, for a held button and in the air too; the jump is never touched | Clock, Swap | RETAINED |
| R2 | R27-5-2: the only sign: the things in the room tremble a little, the buttons do not | Clock | RETAINED |
| R3 | R27-5-5: the edge of the screen kills | @stage.open_sides | RETAINED |
| R4 | R27-5-6: seven gaps, each good for one jump that no tick may cut in two | @terrain | RETAINED |
| R5 | R27-5-7, -8, -9, -10: his landing on the fifth block starts thirteen bombs that sweep the way from left to right | Bombs | RETAINED |
| A1 | A27-5-1: the third block goes down 2.5 s after he has landed on it: two ticks to understand, not more | Third | ADDED |
| A2 | A27-5-2: the door steps aside, toward the deadly edge, when he lands on the last block | Door | ADDED |
<!-- generated:end mapping -->

## Solutions and wrong routes

<!-- generated:begin routes -->
#### 026·1 · The Ceiling Has Holes

Solution: `dir r · to 262 · jump 2 · grounded · to 640 · dir 0 · wait 12 · to 662 · jump 2 · dir r · grounded · to 1060 · dir l · to 940 · dir 0 · wait 12 · to 916 · jump 2 · dir l · to 826 · dir 0 · grounded · to 774 · jump 2 · dir l · grounded · to 330 · dir 0 · wait 12 · to 294 · jump 2 · to 196 · dir 0 · grounded · wait 6 · to 156 · jump 2 · to 72 · dir 0 · clear 300`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Right | Shaft1 |
| go left at the start | – |
| run on after the first shaft | Shaft2 |
| jump the second shaft too early | Shaft2Wide |
| follow the door | Door |
| run back | Shaft3 |
| rest on the island | Island |
| run on after the wide shaft | Shaft1Back |
| run into the door | Birthplace |

#### 026·2 · The Closed Row Is Open

Solution: `dir r · jump 2 · grounded · to 806 · dir 0 · wait 12 · to 834 · to 862 · dir 0 · grounded · dir l · to 838 · jump 2 · to 744 · dir 0 · grounded · dir l · to 530 · dir 0 · jump 2 · dir l · to 460 · dir 0 · grounded · dir r · to 540 · dir 0 · wait 10 · jump 2 · to 644 · dir 0 · grounded · to 650 · dir 0 · wait 6 · jump 2 · to 736 · dir 0 · grounded · aim 744 · wait 92 · jump 2 · wait 2 · dir r · to 888 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Right | Row1 |
| wait for the row to open | Row1 |
| stop in the second lane | Row2 |
| rest after the second fall | Landing |
| jump on to the door | Row3b |
| stay in the pocket | Sweep |

#### 026·3 · Upstairs, Downstairs

Solution: `jump 2 · to 110 · dir 0 · grounded · jump 2 · to 158 · dir 0 · grounded · jump 2 · to 206 · dir 0 · grounded · jump 2 · to 256 · dir r · grounded · to 505 · jump 2 · dir r · grounded · dir r · to 1016 · dir 0 · wait 14 · to 1036 · jump 2 · dir r · to 1230 · dir 0 · grounded · dir l · to 1062 · jump 2 · dir l · to 888 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Right | Stair1 |
| rest on the stairs | Stair2 |
| rest at the top of the stairs | Stair5 |
| run into the patrol | – |
| keep running | Bump |
| rest on the last floor | Thrown |
| run to the door | Tooth |

#### 026·4 · In No Hurry

Solution: `dir l · to 973 · wait 72 · jump 2 · grounded · wait 24 · jump 2 · to 829 · wait 44 · jump 2 · to 685 · wait 86 · jump 2 · grounded · to 493 · dir r · wait 58 · jump 2 · grounded · dir 0 · wait 106 · jump 2 · grounded · dir l · clear 400`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Left | Saw1 |
| one jump for two saws | Saw1b |
| look only ahead | Saw2 |
| jump while the saw stands | Saw3 |
| jump where he stands | Saw4, Lid |
| walk on after the last saw | Saw4 |

#### 026·5 · Stepping Stones

Solution: `dir r · to 128 · jump 2 · to 282 · dir 0 · grounded · to 308 · dir 0 · wait 45 · jump 2 · to 216 · dir 0 · wait 40 · grounded · wait 10 · to 474 · jump 2 · to 640 · dir 0 · grounded · to 644 · dir 0 · wait 120 · jump 2 · to 552 · dir 0 · wait 40 · grounded · wait 10 · to 810 · jump 2 · dir r · to 976 · dir 0 · grounded · to 984 · dir 0 · wait 190 · jump 2 · to 1078 · dir 0 · wait 40 · grounded · wait 10 · to 1142 · jump 2 · to 1194 · dir 0 · wait 16 · dir l · to 1130 · dir 0 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Right | Pillar1 |
| jump for the first pillar where it is | Pillar1 |
| jump for the square too early | – |
| follow the second pillar | Pillar2 |
| trust the third pillar | Pillar3 |
| take the left square again | – |
| wait on the third pillar | Pillar3 |
| jump for the door where it is | Door |

#### 027·1 · Two Sets of Teeth

Solution: `tick 2 · dir l · to 268 · dir 0 · grounded · to 690 · jump 2 · dir r · grounded · to 880 · jump 2 · dir r · grounded · to 1024 · dir 0 · grounded · to 902 · jump 2 · dir l · grounded · to 795 · jump 2 · dir l · grounded · to 610 · jump 2 · dir l · grounded · jump 2 · to 408 · dir 0 · grounded · dir l · clear 120`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Right | – |
| wait where he lands | Landing |
| run through the upper corridor | UpperA2 |
| stand on a bare place | UpperA2 |
| run through the lower corridor | LowerA3 |
| take his time below | Saw |
| run on to the door | – |

#### 027·2 · Fast, Slow

Solution: `dir r · to 742 · jump 2 · dir r · grounded · dir 0 · tick 4 · to 1100 · dir 0 · tick 6 · to 1120 · dir 0 · grounded · dir l · to 742 · jump 2 · dir l · grounded · to 260 · dir 0 · tick 10 · to 172 · dir 0 · grounded · dir r · to 650 · jump 2 · dir r · grounded · dir 0 · tick 13 · to 1000 · dir 0 · tick 14 · to 1118 · dir 0 · grounded · tick 15 · to 870 · jump 2 · dir l · grounded · dir 0 · tick 17 · to 446 · jump 2 · dir l · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Right | – |
| jump the teeth in the slow beat | – |
| hold on to the right edge | – |
| run back on the second floor | Patrol |
| run along the third floor | HoleL |
| jump the pit in the slow beat | – |
| wait for the next fast beat at the edge | Pier |
| run home from the pit | Step |

#### 027·3 · Every Other Floor

Solution: `to 258 · dir 0 · tick 2 · wait 12 · to 352 · jump 2 · to 404 · dir 0 · grounded · jump 2 · to 450 · dir 0 · grounded · tick 4 · wait 12 · to 642 · dir 0 · tick 6 · wait 12 · to 738 · dir 0 · tick 8 · wait 12 · jump 2 · to 786 · dir 0 · grounded · jump 2 · to 834 · dir 0 · grounded · tick 10 · wait 12 · to 930 · dir 0 · tick 12 · wait 8 · to 950 · wait 20 · jump 2 · to 1026 · dir 0 · grounded · jump 2 · to 1074 · dir 0 · grounded · to 1122 · dir 0 · grounded · jump 2 · to 1170 · dir 0 · grounded · jump 2 · to 1218 · dir 0 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| rest on the wrong cell | F1b |
| walk on without the beat | – |
| rest on the good cell | Rest |
| trust the second step | Stone |
| stop at the wall | RoofDrops |
| rest on the roof | RoofEnd |
| rest on the last step | LastStep |

#### 027·4 · Pits and Pillars

Solution: `tick 2 · wait 8 · to 1040 · jump 2 · to 936 · dir 0 · grounded · tick 4 · wait 8 · to 840 · jump 2 · to 748 · dir 0 · grounded · tick 6 · wait 8 · to 600 · jump 2 · to 510 · dir 0 · grounded · tick 8 · wait 8 · to 480 · jump 2 · dir l · grounded · to 128 · dir 0 · grounded · to 210 · dir 0 · tick 10 · wait 8 · to 372 · jump 2 · to 446 · dir 0 · grounded · tick 12 · wait 8 · to 576 · dir 0 · tick 14 · wait 8 · to 625 · jump 2 · dir r · to 745 · grounded · jump 2 · to 808 · dir 0 · grounded · tick 16 · wait 8 · to 830 · jump 2 · to 930 · dir 0 · grounded · tick 18 · wait 8 · dir r · to 1040 · jump 2 · dir r · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Left | PitA |
| rest on the second pillar | PillarB |
| jump for the third pillar where it is | PillarC |
| rest on the pillar after the pit | PillarF |
| rest on the pillar that came to help | PillarG |
| run to the door | Hole |

#### 027·5 · Left Is Right

Solution: `to 176 · jump 2 · to 270 · dir 0 · grounded · tick 1 · wait 4 · to 320 · jump 2 · to 416 · dir 0 · grounded · tick 2 · wait 4 · to 464 · jump 2 · to 560 · dir 0 · grounded · tick 3 · wait 4 · to 608 · jump 2 · to 704 · dir 0 · grounded · tick 4 · wait 4 · to 752 · jump 2 · to 848 · dir 0 · grounded · tick 5 · wait 4 · to 896 · jump 2 · to 992 · dir 0 · grounded · tick 6 · wait 4 · to 1040 · jump 2 · dir r · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Right | – |
| hold Right over the first tick | – |
| jump just before a tick | – |
| rest on the third block | Third |
| rest on the fifth block | Bombs |
| the right button one tick too late | Door |
<!-- generated:end routes -->

## Evidence (tests, device, validator)

<!-- generated:begin evidence -->
Test run: `tests/output/scope_batch.json` · 2026-12-22T14:20:20 · Godot 4.7.2-stable (official) · 609 tests · 20310 checks · 0 failed · 1 skipped · 117.1 s · scope batch

Device replay (state-based, `qa_app.py play`): 10/10 stages cleared first try, 0 time stretch, avg FPS 58.9–59.7 (device_play_21-27.json)

Validator: 0 errors · 0 warnings · 0 info (report-only)
<!-- generated:end evidence -->

## Feasibility probes (report only)

<!-- generated:begin feasibility -->
Report only (`tools/levels/feasibility_probe.gd`): after each step where Nib stands, *pause* = stop 2 s and finish the script, *run* = hold toward the exit. stuck = the scripted rest no longer clears (a timed-script desync or a softlock: a human checks which); blocked = alive at a wall (informational); bypass = a run-on clears while the skipped steps still held a jump / wait / aim.

| Stage | Probes | Pause: cleared / died / stuck | Run: died / blocked / cleared | Findings |
|---|---|---|---|---|
| 026·1 | 16 | 13 / 3 / 0 | 16 / 0 / 0 | – |
| 026·2 | 14 | 9 / 5 / 0 | 14 / 0 / 0 | – |
| 026·3 | 11 | 2 / 9 / 0 | 10 / 1 / 0 | – |
| 026·4 | 6 | 2 / 4 / 0 | 6 / 0 / 0 | – |
| 026·5 | 14 | 12 / 2 / 0 | 14 / 0 / 0 | – |
| 027·1 | 15 | 13 / 2 / 0 | 14 / 1 / 0 | – |
| 027·2 | 19 | 14 / 5 / 0 | 19 / 0 / 0 | – |
| 027·3 | 16 | 8 / 8 / 0 | 10 / 6 / 0 | – |
| 027·4 | 21 | 10 / 11 / 0 | 19 / 2 / 0 | – |
| 027·5 | 14 | 13 / 1 / 0 | 14 / 0 / 0 | – |
<!-- generated:end feasibility -->

## Decisions (hand-written)

- 2026-12-21: owner: finish the design and the code of Level 021–027 without asking after every step; do not start Level 028; do not
  approve G14 for the owner; do not merge to `main`.
- Design Gate report with the choices to review: [BATCH_06_DESIGN_GATE_REPORT.md](BATCH_06_DESIGN_GATE_REPORT.md).

## Handoff (hand-written)

See [HANDOFF_BATCH_06.md](HANDOFF_BATCH_06.md).
