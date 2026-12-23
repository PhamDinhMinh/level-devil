# Batch 06 · Levels 026–030 (World 02)

One file per batch (Phase 4.2.1). Sections between `generated` markers are written by
`python3 tools/levels/batch_report.py 26-30 --doc docs/BATCH_06.md`: never edit them by hand. Edit the
spec (`tools/levels/batch*/lNNN.py`) or rerun the tests, then regenerate. `--check` fails when the
doc no longer matches the spec and the latest runs.

Rules live in one place and are linked, not repeated: [CLAUDE.md](../CLAUDE.md) (no cloud storage, git),
[LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md) (Reference-first, VTC, gates),
[templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

**Scope now: Level 026, 027 and 028 (G14 approved 2026-12-22) and Level 029 (5 / 5 stages, G14 approved for now 2026-12-22).**
Level 030 is a third draft (one long stage in five parts, our own design; G14 approved for now 2026-12-23, part 2 made harder the same day, accepted for now by the owner).

**Depends on Batch 05** (`feat/world-02-batch-05`): its engine parts, the World 02 set-up and the QA tools. Merge order: Batch 04, 05, 06.

## Research notes (hand-written)

| Level | Played (who cleared) | Deaths | Video | Measured notes | Spec | Engine | Tests |
|---|---|---|---|---|---|---|---|
| 026 | S1–S5 **owner**, recorded passively (2026-12-20) | 41 in 46 attempts | home Mac only | [batch06_l26_measured.md](research/batch06_l26_measured.md) | **draft, 5 / 5** | `Stage.view_flipped`, groups of teeth in `SpikeRunner`, small options | suites 18, 19, 21, 22, 27, 36 |
| 027 | S1–S5 **owner**, recorded passively (2026-12-20) | 84 in 89 attempts | home Mac only | [batch06_l27_measured.md](research/batch06_l27_measured.md) | **draft, 5 / 5** | `Beat`, `BeatSpikes`, `BeatBlock`, `ControlRule.beat_*`; bot command `tick` | suites 18, 19, 21, 22, 27, 37 |
| 028 | S1–S5 **owner**, recorded passively (2026-12-22) | see the measured notes | home Mac only | [batch06_l28_measured.md](research/batch06_l28_measured.md) | **draft, 5 / 5** | `ControlRule` thrust and slow, `Stage.room_top` (camera follows), `rides_on`, bot commands `fly` / `alt` / `hover` | suites 18, 19, 21, 22, 27, 38 |
| 029 | S1–S5 **owner**, recorded passively in two sittings (2026-12-22) | 50 in 55 lives | home Mac only | [batch06_l29_measured.md](research/batch06_l29_measured.md) | **5 / 5, G14 approved for now** | `SpikeWall`, `SpikeRunner.cut_with`, `HiddenPlatform` ON_HEAD, `MovingBlock` step `tremble` | suites 18, 19, 21, 22, 27, 39 |
| 030 | none: our own design (owner, 2026-12-22) | – | – | – | **third draft, 1 / 1** | `Checkpoint` (several, parts of a room, a false one), `MovingExit.runs_away`, `Beat.start_with`, `HiddenSpikes.harmless`, `Stage.room_width` (camera follows sideways), `ControlRule.fire_thrust`, `Beat.quick_with`; bot command `tick +N` | suites 18, 19, 27, 35, 40 |

Captures stay on the home Mac (`~/qaplay-runs/`), never in git or a cloud drive.

## Overview

<!-- generated:begin overview -->
| Level | Name | Reference | Goal |
|---|---|---|---|
| 026 | Invert | reference L26 | Down is up. The rooms know every trick you know, the other way round. |
| 027 | Rhythm | reference L27 | Something turns over 50 times a minute, and it never waits for him. |
| 028 | Jet Pack | reference L28 | He can fly now. Everything else has been waiting for that. |
| 029 | Small Spike | reference L29 | An empty room and one small spike. What could it do? |
| 030 | The Way Back | none (our own design) | What he has learned to trust lies to him: teeth, floors, flags, doors, his own hands, and at last the way he came. |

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
| 028·1 | Five Buttons | D5 | 26.0 | 4–12 | 24.60 | – | 5 | 2 | 5 |
| 028·2 | The Column | D6 | 18.0 | 6–20 | 15.25 | – | 8 | 2 | 6 |
| 028·3 | There and Back | D6 | 24.0 | 5–16 | 21.58 | – | 4 | 2 | 7 |
| 028·4 | One Too Many | D6 | 24.0 | 5–18 | 19.52 | – | 5 | 2 | 5 |
| 028·5 | The Shaft | D7 | 60.0 | 10–40 | 47.22 | – | 10 | 2 | 7 |
| 029·1 | Three Small Spikes | D6 | 14.0 | 10–30 | 8.88 | 6 | 8 | 2 | 8 |
| 029·2 | The Tip | D6 | 16.0 | 5–16 | 13.92 | 10 | 7 | 2 | 9 |
| 029·3 | It Comes Back | D6 | 10.0 | 6–20 | 9.52 | – | 5 | 2 | 8 |
| 029·4 | Five Floors | D6 | 20.0 | 6–18 | 15.27 | 16 | 8 | 2 | 10 |
| 029·5 | The Wall Turns | D6 | 20.0 | 8–26 | 14.70 | 12 | 7 | 2 | 11 |
| 030·1 | The Way Back | D7 | 130.0 | 50–180 | 107.85 | 6 | 0 | 45 | 43 |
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

#### 028·1 · Five Buttons

Why harder: In the reference the ceiling is safe all the way back and the place behind the door is where its owner landed; ours has teeth in both.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R28-1-1, -2: one button at a time, always in the same order; a touch in passing presses it | Jet, B1, B2, B3, B5 | RETAINED |
| R2 | R28-1-3, -4: the fourth is a fake: it turns into teeth when he comes near, at any height, and they stay | Fake, FakeTeeth | RETAINED |
| R3 | R28-1-5: the fifth comes by itself about a second after the fake has turned | B5 | RETAINED |
| R4 | R28-1-6, -7: the door slides in from the edge of the screen and takes him from the ledge, not from above | Door | RETAINED |
| R5 | R28-1-8: no floor between the ledges; a death starts everything again | @terrain | RETAINED |
| A1 | A28-1-1: the ceiling, a good friend so far, grows teeth in front of him on the way back from the last button | WayBack | ADDED |
| A2 | A28-1-2: whoever flies over the door and comes down behind it finds teeth there | BehindDoor | ADDED |

#### 028·2 · The Column

Why harder: In the reference every side of the column is safe and he may lean on it while he waits; ours takes its end after the second button and its side after the fourth.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R28-2-1, -2: nothing runs until his first move; then the block under him shrinks away and the column starts down | Jet, First, StartBlock | RETAINED |
| R2 | R28-2-3, -4: the column comes down at a steady 30 pt/s and closes the room but for a crack; its sides are harmless walls | Column | RETAINED |
| R3 | R28-2-5, -6: five buttons ride on it, one after the other, left and right in turn | B1, B2, B3, B4 | RETAINED |
| R4 | R28-2-7: every button opens one of the five bars in front of the door | Bar1, Bar2, Bar3, Bar4, Bar5 | RETAINED |
| R5 | R28-2-8: the last button comes out on the far side, waits a second and a half and comes out on his side instead | B5Left, B5 | RETAINED |
| R6 | R28-2-9: teeth come up on the whole roof of the door's box as soon as he lands on it | RoofTeeth | RETAINED |
| R7 | R28-2-10, -11: the open top kills, and so does the floor | @stage.kill_top_y, @terrain | RETAINED |
| R8 | R28-2-12: every life starts from nothing | @terrain | RETAINED |
| A1 | A28-2-1: with the second button the column's end grows teeth: the last two crossings have to go deeper | EndTeeth | ADDED |
| A2 | A28-2-2: with the fourth button its right side grows teeth too, right where he would lean and wait for the fifth | SideTeeth | ADDED |

#### 028·3 · There and Back

Why harder: The reference let him slide along the ceiling and round the last corner without looking; ours has teeth on both once the saw is out.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R28-3-1, -2: once he comes down on the far side, the door slides into the stem and out on the other side, where he started | Jet, Door | RETAINED |
| R2 | R28-3-3, -4, -5, -6: a second later a saw comes out of the stem, grows until it fills every passage and goes round the block after him | Saw | RETAINED |
| R3 | R28-3-7: the open edges kill | @stage.open_sides | RETAINED |
| R4 | R28-3-8: nothing is kept from one life to the next | @terrain | RETAINED |
| A1 | A28-3-1: on the way back the ceiling has teeth: no more sliding along it | Roof | ADDED |
| A2 | A28-3-2: the last corner has them under the slab, for whoever cuts it short | Under | ADDED |

#### 028·4 · One Too Many

Why harder: The reference let him stand on the right block until the shell was near and fly straight home; ours gives him less than a second there and a step in the way.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R28-4-1, -2: the buttons come one after another, but the fourth does not wait for the third | Jet, B1, B2, B4, B5 | RETAINED |
| R2 | R28-4-3: the third button makes him crawl at an eighth of his speed for the rest of the life | B3, Slow | RETAINED |
| R3 | R28-4-4, -5, -6, -7: a gun comes up where he started and fires one shell that flies straight at him, through everything, for ever | Gun, Shell | RETAINED |
| R4 | R28-4-8, -9: the door comes in at the far end, where he started, behind the shell | Door | RETAINED |
| R5 | nothing under the row but the fall | @terrain | RETAINED |
| A1 | A28-4-1: the block on the right, the place to stand and wait for the shell, has teeth after 0.9 s | Rest | ADDED |
| A2 | A28-4-2: on the way home the first block steps up into his way | Block1 | ADDED |

#### 028·5 · The Shaft

Why harder: The reference's walls are bare: hugging them is the safe way past every saw, and its owner rested there for five seconds. Ours has spikes there and wants him in the gap.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R28-5-1: teeth rise on the whole slab behind him as he comes out of the hole, or under him if he lands | Jet, OnSlab, SlabTeethL, SlabTeethR | RETAINED |
| R2 | R28-5-2: a row of saws that never moves: the way past is along the walls | Low1, Low2, Low3, Low4, Low5, Low6, Low7, Low8, Low9 | RETAINED |
| R3 | R28-5-3: the row above is open in the middle; once he flies there it closes and opens at the walls instead | Middle, HighL1, HighL2, HighL3, HighL4, HighR1, HighR2, HighR3, HighR4 | RETAINED |
| R4 | R28-5-4: the first button opens two slabs with teeth at opposite ends | B1, SlabBEnd, SlabCEnd, TeethBEnd, TeethCEnd | RETAINED |
| R5 | R28-5-5, -6: a second and a half later three barrels come out of the wall and fire over his head | Gun1a, Gun1b, Gun1c, Volley1 | RETAINED |
| R6 | R28-5-7, -8: in the corridor the barrels fill the whole height: the only way out is back | Inside, Gun2a, Gun2b, Gun2c, Volley2 | RETAINED |
| R7 | R28-5-9: the second button opens a hole in a ceiling that showed none | B2, Lid | RETAINED |
| R8 | R28-5-10: a saw grows out of the button's block and follows him up the chimney | Below | RETAINED |
| R9 | R28-5-11: the third ledge of the chimney changes sides in front of him | Ledge | RETAINED |
| R10 | R28-5-12, -13: saws, teeth and the open bottom kill; no place on the way is kept | @terrain | RETAINED |
| A1 | A28-5-1 (owner, 2026-12-22): spikes on the side walls beside both rows of saws: the way past is there, but not along the wall | WallLow1, WallLow2, WallHigh1, WallHigh2 | ADDED |
| A2 | A28-5-2: between the two rows the walls grow teeth 0.9 s after he has come to them to rest | RestL, RestR | ADDED |

#### 029·1 · Three Small Spikes

Why harder: In the reference nothing happens any more once the row has gone by; its owner took five seconds for the last stretch. Ours comes once more, and the doorstep bites.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R29-1-1: the first spike runs at him as soon as he comes near | SpikeA | RETAINED |
| R2 | R29-1-2: while he is over the second one, the third runs ahead to where he wants to land | SpikeC | RETAINED |
| R3 | R29-1-3: the one he has just jumped comes after him, faster than he can run | SpikeB | RETAINED |
| R4 | R29-1-4, -5: the other two follow on a clock, and the three stand together again further on | SpikeC, SpikeA | RETAINED |
| R5 | R29-1-6: a block is there from one moment to the next, right in front of him; it is the only safe place | Block | RETAINED |
| R6 | R29-1-7: a second later all three turn, whatever they are doing, and sweep the floor to the left | SpikeA, SpikeB, SpikeC | RETAINED |
| R7 | R29-1-8: and come back from the right, over the whole floor | Return | RETAINED |
| R8 | R29-1-10, -11, -12: the open edges kill; each line works once in a life; every life starts from nothing | @stage.open_sides | RETAINED |
| A1 | A29-1-1: one of them comes a third time, from behind, for whoever thinks it is over and takes his time | Straggler | ADDED |
| A2 | A29-1-2: the doorstep grows a tooth when he comes near | Doorstep | ADDED |

#### 029·2 · The Tip

Why harder: In the reference he may stand right beside the falling pyramid, and once he is down on the far side nothing follows him; its owner stopped there for half a second.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R29-2-1, -2: the spike is the tip of a pyramid eleven cells wide: it rises out of the floor when he comes near, the room trembling, and hangs in the air | Tip, Step1, Step2, Step3, Step4, Step5, Step6 | RETAINED |
| R2 | R29-2-3: every step has a spike of its own; the pyramid itself is solid and carries him | StepTooth1, StepTooth2, StepTooth3, StepTooth4, StepTooth5, StepTooth6, StepTooth7, StepTooth8, StepTooth9, StepTooth10 | RETAINED |
| R3 | R29-2-4: under it the whole underside grows teeth: no more jumping there | Under | RETAINED |
| R4 | R29-2-5: a second later it comes down, wherever he is, faster than he can run through | Step1 | RETAINED |
| R5 | R29-2-6: once it stands, the spikes on its steps go in and the way is over the top | StepTooth1, StepTooth2, StepTooth3, StepTooth4, StepTooth5, StepTooth6, StepTooth7, StepTooth8, StepTooth9, StepTooth10 | RETAINED |
| R6 | R29-2-7: they come back behind him, step by step, while he runs down the other side | Past, Wave1, Wave2, Wave3, Wave4, Wave5, Wave6, Wave7, Wave8, Wave9, Wave10, Wave11 | RETAINED |
| R7 | R29-2-8, -9: the open edges kill, and every life starts from nothing | @stage.open_sides | RETAINED |
| A1 | A29-2-1: where it comes down the floor beside it grows teeth for a second: standing at its edge is too close | FootRight, FootLeft | ADDED |
| A2 | A29-2-2: the wave does not end at the foot: it runs on along the floor to the door | WaveOn | ADDED |

#### 029·3 · It Comes Back

Why harder: The reference lets him rest in the corner and run the moment the spike has sunk; ours takes the corner away, and the spike looks out once more.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R29-3-1: the spike comes at him, always along the same way, whatever he does | Spike | RETAINED |
| R2 | R29-3-4, -5: from then on there is a ceiling over the whole way that shows itself only where his head has hit it: no jump gets over the spike | Lid1, Lid2, Lid3, Lid4, Lid5, Lid6, Lid7, Lid8, Lid9, Lid10, Lid11, Lid12, Lid13, Lid14, Lid15, Lid16, Lid17, Lid18, Lid19, Lid20, Lid21, Lid22, Lid23 | RETAINED |
| R3 | R29-3-2: it stops short of the end and sinks | Spike | RETAINED |
| R4 | R29-3-3: it comes back from behind, much faster than he runs, over the whole floor | Again | RETAINED |
| R5 | R29-3-7, -8: the open edges kill, and every life starts from nothing | @stage.open_sides | RETAINED |
| A1 | A29-3-1: the far corner, where he would wait for it to go, grows teeth when he rests there | Corner | ADDED |
| A2 | A29-3-2: a moment after it has sunk it puts its head out once more, in the same place: whoever runs at once meets it | Peek | ADDED |

#### 029·4 · Five Floors

Why harder: In the reference a player who keeps running never meets anything on the first three floors, and after the third block the way to the door is free.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R29-4-1, -6: he is on his way when a saw as high as a floor comes out of the wall behind him, more than twice as fast as he runs | Saw1 | RETAINED |
| R2 | R29-4-2, -3: every floor has its own saw; it comes a good two seconds after he has dropped in | Drop1, Saw2, Drop2, Saw3 | RETAINED |
| R3 | R29-4-7: the hole in the fourth floor is only drawn: he walks across it | FakeHole | RETAINED |
| R4 | R29-4-8, -9: the way on is at the other end: a button that comes out of the wall behind his back opens the floor | Drop3, Button, Trapdoor | RETAINED |
| R5 | R29-4-4: and the saw of that floor is the fastest: there is no time to see both ends | Saw4 | RETAINED |
| R6 | R29-4-10, -11: on the last floor blocks shoot up right in front of him | Block1, Block2 | RETAINED |
| R7 | R29-4-12: the third one does not stop, it sticks to the ceiling: whoever jumps it as the others hits it with his head | Block3 | RETAINED |
| R8 | R29-4-5: the last saw is slow and runs through everything | Saw5 | RETAINED |
| A1 | A29-4-1: on the second floor one small spike comes up in front of him for a moment: here he has to stop, with the saw on its way | Pause | ADDED |
| A2 | A29-4-2: under the last block he thinks he is through: one small spike comes at him from the door | Doorman | ADDED |

#### 029·5 · The Wall Turns

Why harder: The reference's first square stands still and its last line is whole.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R29-5-1, -3: a wall of spikes as high as the room starts with his first step to the right; nothing shelters from it | Wall | RETAINED |
| R2 | R29-5-4, -5: five squares, one after the other, take him to pieces and put him together over the next line | Square1, Square2, Square3, Square4, Square5 | RETAINED |
| R3 | R29-5-2: every square turns the wall round: he goes on, and it comes from the other side | Wall | RETAINED |
| R4 | R29-5-6: a piece of the third line is gone the moment he arrives | Gap | RETAINED |
| R5 | R29-5-7: the last square dodges when he drops down beside it, to where he would have been on the other side | Square5 | RETAINED |
| R6 | R29-5-8: on the last line Left is Right, and he is slow | Base, Slow | RETAINED |
| R7 | R29-5-9, -10: below there is nothing, the sides kill, and every life starts from nothing | @stage.open_sides | RETAINED |
| A1 | A29-5-1: the first square jumps up when he comes: whoever runs into it runs under it and out of the room | Square1 | ADDED |
| A2 | A29-5-2: the last line loses a piece too, in front of his feet: a jump with the buttons the wrong way round | LastGap | ADDED |

#### 030·1 · The Way Back

Why harder: Every rule he learned in twenty-nine levels is turned round once, and then turned back. The lies are those of the stage before, but now there is no time to test them. A floor that lies, hands that lie, and a gun that punishes the one habit that always helped: jumping. Flying was the easy way out of a trap. Here everything moves because he flies. Our own stage. Everything he learned on the way there is a habit that kills him on the way back.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| A1 | part 1: a hole he can walk over, and a floor right behind it that is not there | Bridge_1, Lid_1 | ADDED |
| A2 | part 1: teeth that do nothing; whoever jumps them comes down on teeth that do. The next row looks the same and is real | Paper_1, Landing_1, Real_1 | ADDED |
| A3 | part 1: whoever stops to look at the second hole is bitten | Edge_1 | ADDED |
| A4 | part 1: a flag that keeps nothing and bites, a door that is none | Flag_1, FlagTeeth_1, Door1_1, Door1Teeth_1 | ADDED |
| A5 | part 1: a piece of the ceiling comes down in front of him and is a step afterwards | Slab_1 | ADDED |
| A6 | part 1: the real door jumps back behind the step, right beside the wrong one; the floor behind him falls, the step grows teeth for a moment; when he is nearly there it leaps over him and is gone | Door_1, Hole_1, SlabTeeth_1 | ADDED |
| A7 | part 1 ends with a door that has run away and a wall that opens; behind it a real flag, and the wall shuts | Gate_1, F2, Shut_2 | ADDED |
| A8 | part 2: a saw comes out of the wall behind him and rolls after him to the far end, a little faster than he runs | Chaser_2 | ADDED |
| A9 | part 2: teeth and a step come out of the floor in front of him | First_2, StepUp_2 | ADDED |
| A10 | part 2: teeth under a low ceiling full of teeth: he cannot jump them, and he does not have to | Low_2, Paper_2 | ADDED |
| A11 | part 2: a door in the middle of the run that is none | Door1_2, Door1Teeth_2 | ADDED |
| A12 | part 2: two rows of teeth with one place to land between them | Twin1_2, Twin2_2 | ADDED |
| A13 | part 2: a wall shuts the way: he has to turn round and jump over the saw | Wall_2 | ADDED |
| A14 | part 2: a second saw a second behind the first: whoever rests after the jump is caught, he has to jump again at once | Second_2 | ADDED |
| A15 | part 2: the wall behind him sends more saws until he has reached the end: jumping back over the first two at the start does not end the chase | Later1_2, Later2_2, Later3_2, Later4_2, Later5_2 | ADDED |
| A16 | part 2: the wall is gone and nothing is behind him any more: teeth come up where he runs on, and right after them the last piece of floor is not there | After_2, Lid_2, Door_2 | ADDED |
| A17 | part 2 ends with a door that has run away and a wall that opens; behind it a real flag, and the wall shuts | Gate_2, F3, Shut_3 | ADDED |
| A18 | part 3: a ledge that goes as soon as he stands on it | Gone_3 | ADDED |
| A19 | part 3: a ledge that is not there; under it something holds him, but not for long | Air_3, Net_3 | ADDED |
| A20 | part 3: on the next ledge Left and Right change places, without a word | Swap_3 | ADDED |
| A21 | part 3: bullets at the height of his head: safe while he stands, deadly when he jumps at the wrong moment | Cannon_3, Gun_3 | ADDED |
| A22 | part 3: the last ledge moves away under his jump | Dodger_3 | ADDED |
| A23 | part 3: a flag that keeps nothing: it gives him his hands back, in the middle of a run | Flag_3, Back_3 | ADDED |
| A24 | part 3: the door jumps back to the edge of the hole, his hands change again, and teeth come up between them | Door_3, Again_3, Late_3 | ADDED |
| A25 | part 3 ends with a door that has run away and a wall that opens; behind it a real flag, and the wall shuts | Gate_3, F4, Shut_4 | ADDED |
| A26 | part 4: he flies from the first step; every opening has teeth on both lips | Jet_4 | ADDED |
| A27 | part 4: the first opening drops when he comes near, the second one rises, the third one only looks as if it would | G1Up_4, G1Low_4, G1UpTeeth_4, G1LowTeeth_4, G2Up_4, G2Low_4, G2UpTeeth_4, G2LowTeeth_4, G3Up_4, G3Low_4, G3UpTeeth_4, G3LowTeeth_4 | ADDED |
| A28 | part 4: a flag that keeps nothing and takes the smoke away; teeth right behind it | Flag_4, Out_4, Island_4 | ADDED |
| A29 | part 4: the smoke comes back over the next hole; the opening there closes to a slit | On_4, G4Up_4, G4Low_4, G4UpTeeth_4, G4LowTeeth_4 | ADDED |
| A30 | part 4: a saw goes up and down behind the slit | Saw_4 | ADDED |
| A31 | part 4: the door sinks and comes up on the other side of all that, as he has learned by now; whoever flies back to it is bitten: this time the way out is the wall, which opens a moment later | Door_4, DoorTeeth_4 | ADDED |
| A32 | part 4 ends with a door that has run away and a wall that opens; behind it a real flag, and the wall shuts | Gate_4, F5, Shut_5 | ADDED |
| A33 | part 5: one room of almost three screens, seen by a camera that goes with him; a flag where he turns round is the only place that is kept | @stage.room_width, Calm_5, Turn_5 | ADDED |
| A34 | part 5: first room: four fields of teeth change places with a clock | Clock_5, TeethA_5, TeethB_5, TeethC_5, TeethD_5 | ADDED |
| A35 | part 5: second room: a cannon shoots along the floor; on the way there he meets the bullets and jumps them at a run | Cannon_5, Gun_5 | ADDED |
| A36 | part 5: third room: small spikes run at him, the last two faster than the others | Marchers_5, March1_5, March2_5, March3_5 | ADDED |
| A37 | part 5: he is almost at the door when it leaps over his head, back to where he started | Door_5 | ADDED |
| A38 | part 5: the floor of the third room falls away and he has a jet pack until he is across | Floor_5, JetOn_5, JetOff_5 | ADDED |
| A39 | part 5: two saws cross his way up and down, and the pillar between them drops when he wants to pass under it | SawLow_5, SawHigh_5, Column_5, ColumnTeeth_5 | ADDED |
| A40 | part 5: the cannon has risen: where he had to jump the bullets he now has to stand, and a piece of the floor is gone | Base2_5, GunBack_5, Quiet_5, Bridge_5 | ADDED |
| A41 | part 5: the clock is a quarter faster on the way back | Clock_5 | ADDED |
| A42 | part 5: the harmless step he crossed first of all grows teeth under him | StepTeeth_5 | ADDED |
| A43 | part 5: a door in the second room that is none, in his way both times | Door1_5, Door1Teeth_5 | ADDED |
| A44 | part 5: at the last moment the real door leaps over him once more; the step sinks, one tooth comes up where he would run | Step_5, Last_5 | ADDED |
| A45 | every part starts with the ordinary controls | Base | ADDED |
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

#### 028·1 · Five Buttons

Solution: `fly 960 146 · fly 230 330 · fly 172 540 · hover 160 522 30 · fly 1060 330 · fly 1122 540 · hover 1130 522 30 · fly 470 260 · fly 330 146 · fly 430 260 · fly 1090 330 · fly 1160 396 · dir 0 · grounded · to 1176 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk off the ledge | – |
| slide along the ceiling into the fourth button | FakeTeeth |
| slide back along the ceiling | WayBack |
| come down behind the door | BehindDoor |
| leave by the side | – |

#### 028·2 · The Column

Solution: `dir r · fly 400 200 · fly 588 190 · hover 596 165 20 · fly 648 330 · fly 716 300 · hover 706 150 60 · fly 648 400 · hover 590 380 10 · hover 594 210 70 · fly 648 470 · hover 716 400 20 · hover 698 276 30 · hover 752 270 95 · hover 698 300 50 · fly 1010 226 · fly 1130 226 · dir r · grounded · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Right | StartBlock |
| hold on to Jump | – |
| wait for the column | Column |
| slide under the column's end | EndTeeth |
| lean on the column and wait | SideTeeth |
| land on the box | RoofTeeth |

#### 028·3 · There and Back

Solution: `fly 520 560 · fly 150 560 · hover 110 500 10 · hover 96 150 80 · fly 1130 160 · hover 1190 180 10 · hover 1200 460 60 · hover 1200 160 70 · fly 200 150 · hover 96 160 20 · hover 96 520 80 · fly 540 530 · dir 0 · grounded · to 552 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk off the ledge | – |
| fly out on the right | – |
| go on to the old door | Door, Saw |
| wait on the far side | Saw |
| slide back along the ceiling | Roof |
| cut the last corner | Under |
| take his time over the slab | Saw |

#### 028·4 · One Too Many

Solution: `fly 230 190 · hover 264 268 45 · fly 380 180 · fly 510 180 · hover 508 330 55 · hover 516 460 25 · fly 780 470 · hover 840 420 20 · hover 840 380 40 · fly 960 450 · hover 1096 430 30 · hover 1084 330 40 · hover 1150 480 185 · hover 1160 120 75 · fly 560 110 · fly 330 110 · fly 200 130 · hover 150 200 30 · fly 90 250 · dir 0 · grounded · to 72 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk off the block | – |
| press the third button too | Slow, Shell |
| wait for the shell on the right block | Rest |
| fly home into the shell | Shell |
| stay where he is | Shell |

#### 028·5 · The Shaft

Solution: `dir r · fly 100 520 · fly 610 480 · hover 648 470 30 · hover 648 200 65 · fly 1090 250 · hover 1158 240 40 · hover 1158 -100 90 · fly 930 -100 · fly 1090 -110 · hover 1150 -110 40 · hover 1150 -430 85 · fly 740 -600 · hover 648 -590 50 · hover 648 -548 40 · fly 720 -570 · fly 800 -420 · hover 830 -400 190 · fly 1160 -430 · hover 1200 -430 20 · hover 1200 -780 85 · fly 1040 -780 · fly 1160 -780 · hover 1200 -760 15 · hover 1200 -560 170 · hover 1200 -780 65 · fly 150 -780 · hover 96 -780 20 · hover 96 -990 60 · fly 560 -1140 · hover 648 -1130 40 · hover 648 -1076 40 · fly 690 -1130 · hover 696 -1160 15 · hover 696 -1420 65 · fly 612 -1430 · hover 600 -1430 10 · hover 600 -1562 40 · fly 650 -1562 · fly 612 -1562 · hover 600 -1562 10 · hover 600 -1850 75 · fly 545 -1850 · dir l · grounded · to 528 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| fly past the hole and let go | – |
| land on the slab | SlabTeethL |
| pass the saws along the wall | – |
| rest at the wall between the rows | RestR |
| up through the middle | Middle |
| into the corridor and on | Volley2 |
| rest in the chimney | Below |

#### 029·1 · Three Small Spikes

Solution: `dir r · to 176 · jump 2 · grounded · to 316 · jump 2 · grounded · to 440 · jump 2 · grounded · to 600 · jump 2 · grounded · dir 0 · wait 236 · dir r · to 1096 · jump 2 · grounded · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Right | SpikeA |
| leave on the left | – |
| land and run on | SpikeC |
| stop after the third | SpikeB |
| stay on the floor beside the block | SpikeC, Block |
| go on before they are back | Return |
| take his time on the last stretch | Straggler |
| walk into the door | Doorstep |

#### 029·2 · The Tip

Solution: `dir l · to 826 · dir r · to 980 · dir 0 · wait 130 · dir l · to 772 · dir 0 · wait 6 · dir r · to 1010 · dir 0 · wait 170 · dir l · to 930 · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · dir l · clear 300`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Left | Step1 |
| jump on as it rises | Step1 |
| leave on the right | – |
| jump under it | Under |
| run through under it | Under, Step1 |
| wait at its edge | FootRight |
| climb at once | Step1 |
| rest on the last steps | Past |
| rest at the foot | WaveOn |

#### 029·3 · It Comes Back

Solution: `dir r · to 500 · dir l · to 120 · dir r · to 150 · dir 0 · wait 84 · dir r · clear 300`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Right | Spike |
| jump over it | Spike, Lid1 |
| stand and wait | Spike |
| leave on the left | – |
| wait in the corner | Corner |
| take his time | Again |
| run as soon as it is gone | Peek |
| stop on the way | Again |

#### 029·4 · Five Floors

Solution: `dir r · to 930 · wait 8 · dir l · to 700 · dir 0 · wait 34 · dir l · to 366 · wait 8 · dir r · to 930 · wait 8 · dir r · to 1222 · wait 30 · grounded · dir l · to 922 · jump 2 · grounded · to 682 · jump 2 · grounded · to 262 · jump 2 · grounded · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Right | Saw2 |
| stop on the first floor | Saw1 |
| run through the second floor | Pause |
| wait too long for the small spike | Saw2 |
| rest on the third floor | Saw3 |
| go for the hole he can see | Saw4 |
| go back to the button | Saw4 |
| stop in front of the blocks | Block1, Saw5 |
| jump the third block too | Block3, Saw5 |
| walk to the door | Doorman |

#### 029·5 · The Wall Turns

Solution: `dir r · to 1118 · jump 2 · wait 20 · dir 0 · wait 30 · grounded · dir l · to 170 · wait 14 · dir r · wait 40 · to 970 · wait 58 · to 228 · jump 2 · grounded · wait 24 · dir 0 · wait 40 · grounded · wait 30 · dir r · to 1069 · dir 0 · wait 18 · dir l · wait 26 · dir r · wait 45 · to 228 · jump 2 · grounded · wait 24 · dir 0 · wait 40 · grounded · dir l · to 994 · dir 0 · wait 60 · grounded · dir l · to 285 · jump 2 · grounded · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Right | Square1 |
| leave on the left | – |
| think about it on the first line | Wall |
| stand where the first square puts him | Wall |
| keep running to the right | Square1 |
| stand where the second square puts him | Square2, Wall |
| run on along the third line | Gap |
| wait for the last square to come back | Square5, Wall |
| rest on the small line | Wall |
| press Left on the last line | Slow |
| walk to the door without a jump | LastGap |

#### 030·1 · The Way Back

Solution: `dir r · to 400 · jump 2 · dir r · grounded · to 690 · to 885 · jump 2 · dir r · grounded · to 1118 · jump 2 · dir r · grounded · to 1352 · jump 2 · dir r · grounded · to 1616 · jump 2 · dir r · grounded · to 1925 · dir l · wait 24 · dir 0 · wait 30 · to 1862 · jump 2 · dir r · grounded · to 2350 · dir 0 · wait 20 · to 2222 · jump 2 · dir l · grounded · to 2040 · dir 0 · wait 60 · to 2025 · jump 2 · dir l · grounded · dir 0 · wait 20 · to 2095 · to 2100 · jump 2 · dir r · grounded · dir r · flag F2 · dir 0 · wait 8 · to 3007 · jump 2 · dir r · grounded · to 3142 · jump 2 · dir r · grounded · to 3497 · jump 2 · dir r · grounded · to 3700 · jump 2 · dir r · grounded · to 4212 · jump 2 · dir r · grounded · to 4400 · jump 2 · dir r · grounded · to 4526 · jump 2 · dir r · grounded · to 4712 · dir 0 · wait 6 · jump 2 · dir l · grounded · dir 0 · wait 5 · jump 2 · dir l · grounded · dir 0 · wait 80 · to 4537 · jump 2 · dir r · grounded · to 4838 · jump 2 · dir r · grounded · to 4980 · jump 2 · dir r · grounded · dir r · flag F3 · dir 0 · wait 8 · to 5654 · jump 2 · dir r · grounded · to 5830 · jump 2 · dir r · grounded · to 5999 · jump 2 · dir r · grounded · to 6184 · jump 2 · dir r · grounded · to 6274 · dir 0 · wait 42 · to 6342 · jump 2 · dir r · grounded · dir 0 · wait 48 · to 6518 · jump 2 · dir r · grounded · dir 0 · wait 18 · to 6700 · jump 2 · dir r · grounded · dir 0 · wait 12 · to 6884 · jump 2 · dir r · grounded · dir 0 · to 7314 · dir 0 · wait 66 · to 7340 · jump 2 · dir r · grounded · to 7484 · dir 0 · to 7546 · dir 0 · wait 60 · to 7492 · jump 2 · dir l · grounded · to 7304 · dir 0 · wait 18 · to 7240 · jump 2 · dir l · grounded · to 7114 · dir 0 · wait 30 · to 7146 · jump 2 · dir r · grounded · dir 0 · wait 20 · to 7340 · jump 2 · dir r · grounded · dir r · flag F4 · dir 0 · wait 8 · to 8076 · fly 8196 330 · fly 8336 480 · fly 8476 480 · fly 8636 300 · fly 8776 350 · fly 8936 350 · fly 9076 420 · dir r · grounded · to 9234 · jump 2 · dir r · grounded · to 9350 · jump 2 · dir r · grounded · to 9511 · dir 0 · wait 200 · to 9566 · fly 9726 390 · fly 9906 390 · fly 10106 420 · dir r · grounded · to 10186 · dir 0 · wait 70 · dir r · flag F5 · dir 0 · wait 8 · to 10573 · jump 2 · dir r · grounded · to 10718 · dir 0 · tick 1 · to 10848 · dir 0 · wait 28 · jump 2 · dir r · grounded · to 10992 · dir 0 · wait 28 · jump 2 · dir r · grounded · to 11136 · dir 0 · wait 45 · jump 2 · dir r · grounded · to 11434 · jump 2 · dir r · grounded · to 11728 · jump 2 · dir r · grounded · to 11960 · jump 2 · dir r · grounded · to 12195 · jump 2 · dir r · grounded · to 12440 · jump 2 · dir r · grounded · to 12938 · jump 2 · dir r · grounded · to 13073 · jump 2 · dir r · grounded · to 13198 · jump 2 · dir r · grounded · to 13558 · dir 0 · flag Turn_5 · wait 60 · fly 13428 420 · fly 13268 560 · fly 13068 630 · fly 12598 500 · dir l · grounded · jump 2 · dir l · grounded · to 12268 · dir 0 · to 12058 · dir 0 · wait 25 · to 12030 · jump 2 · dir l · grounded · dir 0 · to 11888 · dir 0 · wait 55 · to 11830 · jump 2 · dir l · grounded · dir 0 · to 11578 · dir 0 · wait 50 · to 11554 · jump 2 · dir l · grounded · to 11358 · dir 0 · tick +19 · wait 40 · jump 2 · dir l · grounded · to 11214 · dir 0 · wait 16 · jump 2 · dir l · grounded · to 11070 · dir 0 · wait 20 · jump 2 · dir l · grounded · to 10926 · dir 0 · wait 20 · jump 2 · dir l · grounded · to 10688 · jump 2 · dir l · grounded · to 10538 · dir 0 · wait 60 · to 10626 · jump 2 · dir r · grounded · dir r · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| part 1: jump over the hole | Lid_1 |
| part 1: jump over the first teeth | Landing_1 |
| part 1: walk through the second teeth too | – |
| part 1: stop at the edge | Edge_1 |
| part 1: take the flag | Flag_1 |
| part 1: take the first door | Door1_1 |
| part 1: run on under the ceiling | Slab_1 |
| part 1: run after the door | Hole_1 |
| part 1: climb the block at once | SlabTeeth_1 |
| part 2: stop and look | Chaser_2 |
| part 2: run on into the first teeth | First_2 |
| part 2: stop at the hole | Chaser_2 |
| part 2: jump the teeth under the ceiling | – |
| part 2: run into the door | Door1_2 |
| part 2: run on after the first of the two rows | Twin2_2 |
| part 2: wait at the wall | Chaser_2, Wall_2 |
| part 2: jump back over the saws at the start | Later1_2 |
| part 2: rest after the jump over the saw | Second_2 |
| part 2: run on when the wall is gone | After_2 |
| part 2: run to the door | Lid_2 |
| part 3: rest on the second ledge | Gone_3 |
| part 3: rest where he was caught | Air_3, Net_3 |
| part 3: press right, as always | Swap_3 |
| part 3: jump on at once | Gun_3 |
| part 3: run back to the door | Late_3 |
| part 4: fly straight at the first opening | G1Up_4 |
| part 4: stay at the height that worked | G2Up_4 |
| part 4: run on past the flag | Island_4 |
| part 4: fly on without looking at the saw | G4Up_4 |
| part 4: fly back after the door | Door_4, DoorTeeth_4 |
| part 5: run on over the step | – |
| part 5: stand still in a field | TeethA_5 |
| part 5: run into the bullets | Gun_5 |
| part 5: jump the first spike and run on | March2_5 |
| part 5: take the last spikes for one more | March3_5 |
| part 5: walk after the door | Floor_5 |
| part 5: fly off at once | SawLow_5 |
| part 5: squeeze through under the pillar | Column_5 |
| part 5: jump the bullets as before | GunBack_5 |
| part 5: walk where the floor was | Bridge_5 |
| part 5: take the door of the second room | Door1_5 |
| part 5: rest on the step | StepTeeth_5 |
| part 5: run back to the door | Last_5 |
<!-- generated:end routes -->

## Evidence (tests, device, validator)

<!-- generated:begin evidence -->
Test run: `tests/output/scope_batch.json` · 2026-12-23T13:24:28 · Godot 4.7.2-stable (official) · 649 tests · 22537 checks · 0 failed · 1 skipped · 218.7 s · scope batch

Device replay (state-based, `qa_app.py play`): 1/1 stages cleared first try, 0 time stretch, avg FPS 59.3–59.3 (device_play_30.json)

Validator: 0 errors · 0 warnings · 7 info (report-only)

| Stage | Code | Severity | Message |
|---|---|---|---|
| l028_s01 | EXIT_UNREACHABLE | info | no static jump path to exit (1176.0, 432.0); dynamic: bot-verified (Jet: suite 19 plays the solution) |
| l028_s02 | EXIT_UNREACHABLE | info | no static jump path to exit (1224.0, 240.0); dynamic: bot-verified (Jet: suite 19 plays the solution) |
| l028_s03 | EXIT_TOO_CLOSE | info | exit within 2 tiles of spawn (a moving door ends there) |
| l028_s04 | EXIT_TOO_CLOSE | info | exit within 2 tiles of spawn (a moving door ends there) |
| l028_s05 | EXIT_UNREACHABLE | info | no static jump path to exit (528.0, -1824.0); dynamic: bot-verified (Jet, Volley1, Volley2: suite 19 plays the solution) |
|  | SCHEMA_STAGE_COUNT | info | 1 stages (guideline is 5) |
| l030_s01 | EXIT_UNREACHABLE | info | no static jump path to exit (10710.0, 576.0); dynamic: bot-verified (Gun_3, Jet_4, Out_4, On_4, Calm_5, Gun_5, GunBack_5, JetOn_5, JetOff_5: suite 19 plays the solution) |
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
| 028·1 | 1 | 1 / 0 / 0 | 1 / 0 / 0 | – |
| 028·2 | 1 | 1 / 0 / 0 | 1 / 0 / 0 | – |
| 028·3 | 1 | 1 / 0 / 0 | 0 / 1 / 0 | – |
| 028·4 | 1 | 1 / 0 / 0 | 1 / 0 / 0 | – |
| 028·5 | 1 | 1 / 0 / 0 | 1 / 0 / 0 | – |
| 029·1 | 10 | 4 / 6 / 0 | 10 / 0 / 0 | – |
| 029·2 | 11 | 4 / 1 / 6 | 5 / 6 / 0 | pause-stuck after step 15 'to 930', 17 'grounded', 19 'grounded', 21 'grounded', 23 'grounded', 25 'grounded' |
| 029·3 | 4 | 1 / 3 / 0 | 4 / 0 / 0 | – |
| 029·4 | 12 | 5 / 7 / 0 | 11 / 1 / 0 | – |
| 029·5 | 15 | 1 / 14 / 0 | 15 / 0 / 0 | – |
| 030·1 | 139 | 50 / 89 / 0 | 115 / 22 / 2 | – |
<!-- generated:end feasibility -->

## Decisions (hand-written)

- 2026-12-21: owner: finish the design and the code of Level 021–027 without asking after every step; do not start Level 028; do not
  approve G14 for the owner; do not merge to `main`.
- 2026-12-22: owner: Level 028 and 029 released; for 028·5 spikes close to the side walls may be added (built as A1); build 028 now, record 029 later.
- 2026-12-22: owner: Level 030 is one level with one stage; improve on the original, with more traps and harder. Built as our own design.
- 2026-12-22: owner, after the hand play of that draft: too easy, not surprising enough; add stages and false traps. Level 030 now has five stages, the first draft is
  the last of them, made harder.
- 2026-12-22: owner: join the five stages to one long stage, with a real flag at every join. The second draft is commit `6bff3ac`.
- 2026-12-23: owner: Level 030 approved for now; part 2 is too easy and will be changed at the office (report §7.3).
- 2026-12-23: part 2 made harder: saws keep coming, a second saw at the wall, teeth after it (report §7.4).
- Design Gate report with the choices to review: [BATCH_06_DESIGN_GATE_REPORT.md](BATCH_06_DESIGN_GATE_REPORT.md).

## Handoff (hand-written)

See [HANDOFF_BATCH_06.md](HANDOFF_BATCH_06.md).
