# Batch 08 · Levels 033–036 (World 02)

One file per batch (Phase 4.2.1). Sections between `generated` markers are written by
`python3 tools/levels/batch_report.py <A-B> --doc docs/BATCH_08.md`: never edit them by hand. Edit the
spec (`tools/levels/batch*/l0NN.py`) or rerun the tests, then regenerate. `--check` fails when the
doc no longer matches the spec and the latest runs.

Rules live in one place and are linked, not repeated: [CLAUDE.md](../CLAUDE.md) (no cloud storage, git),
[LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md) (Reference-first, VTC, gates),
[templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

## Research notes (hand-written)

All four references were played by the **owner** on 2026-12-23 and recorded passively; all twenty stages were cleared through the door, none with Skip.

| Level | Measured notes | Spec | Tests |
|---|---|---|---|
| 033 | [batch08_l33_measured.md](research/batch08_l33_measured.md) | **5 / 5, draft** | suites 18, 19, 27, 35, 43 |
| 034 | [batch08_l34_measured.md](research/batch08_l34_measured.md) | **5 / 5, draft** | suites 18, 19, 27, 35, 44 |
| 035 | [batch08_l35_measured.md](research/batch08_l35_measured.md) | **5 / 5, draft** | suites 18, 19, 27, 35, 45 |
| 036 | [batch08_l36_measured.md](research/batch08_l36_measured.md) | **5 / 5, draft** | suites 18, 19, 27, 35, 46 |

No design gate from Level 033 on (owner, 2026-12-23). Choices, engine and state: [HANDOFF_BATCH_08.md](HANDOFF_BATCH_08.md).
Captures stay on the home Mac (`~/qaplay-runs/batch08/`), never in git or a cloud drive.

## Overview

<!-- generated:begin overview -->
| Level | Name | Reference | Goal |
|---|---|---|---|
| 033 | No Way Back | reference L33 | Straight on to the door. What is there to go back for? |
| 034 | Bed of Thorns | reference L34 | Mind the thorns. Or do not. |
| 035 | Pushing Luck | reference L35 | Nothing here bites. It only pushes. |
| 036 | Carried Away | reference L36 | Stand still and enjoy the ride. |

| Stage | Name | Tier | Par (s) | Deaths exp. | Bot clear (s) | Narrowest window (f) | R | A | Wrong routes |
|---|---|---|---|---|---|---|---|---|---|
| 033·1 | Straight On | D6 | 11.0 | 8–25 | 8.65 | – | 5 | 2 | 7 |
| 033·2 | Do Not Look Back | D6 | 11.0 | 5–15 | 8.60 | – | 7 | 2 | 7 |
| 033·3 | Heavy Feet | D6 | 13.0 | 8–25 | 9.92 | 18 | 6 | 3 | 8 |
| 033·4 | Changed Your Mind | D6 | 20.0 | 8–25 | 15.87 | – | 8 | 2 | 8 |
| 033·5 | Hands Off | D6 | 23.0 | 3–10 | 16.75 | – | 9 | 2 | 6 |
| 034·1 | Soft Landing | D6 | 13.0 | 8–25 | 8.78 | 7 | 6 | 2 | 6 |
| 034·2 | High Water | D6 | 19.5 | 6–18 | 14.93 | 8 | 6 | 2 | 7 |
| 034·3 | Rolling Thorns | D6 | 20.0 | 8–20 | 15.12 | – | 6 | 2 | 8 |
| 034·4 | Restless Rows | D6 | 6.5 | 5–15 | 4.78 | 7 | 6 | 3 | 7 |
| 034·5 | Ground Floor | D6 | 12.5 | 8–25 | 9.68 | 6 | 7 | 2 | 6 |
| 035·1 | Side Step | D5 | 20.0 | 6–20 | 15.67 | 14 | 5 | 2 | 6 |
| 035·2 | Sweepers | D6 | 14.5 | 6–18 | 11.00 | 12 | 4 | 2 | 8 |
| 035·3 | The Wall Behind You | D6 | 17.0 | 5–15 | 12.68 | 8 | 6 | 2 | 7 |
| 035·4 | Low Ceiling | D6 | 13.0 | 6–20 | 11.45 | 11 | 7 | 2 | 7 |
| 035·5 | Pushed to the Door | D6 | 11.0 | 8–25 | 8.42 | 6 | 6 | 2 | 8 |
| 036·1 | No Stopping | D6 | 18.0 | 8–25 | 14.08 | 11 | 4 | 2 | 8 |
| 036·2 | Mind the Stairs | D6 | 24.0 | 6–20 | 18.70 | – | 6 | 3 | 6 |
| 036·3 | Losing Ground | D6 | 16.0 | 8–25 | 12.07 | – | 6 | 2 | 8 |
| 036·4 | Three Stops | D6 | 29.0 | 4–12 | 21.88 | 10 | 6 | 2 | 7 |
| 036·5 | Shrinking Welcome | D6 | 32.0 | 10–30 | 24.77 | 8 | 6 | 2 | 7 |
<!-- generated:end overview -->

## Reference → ours (R/A mapping)

<!-- generated:begin mapping -->
#### 033·1 · Straight On

Why harder: In the reference everything is over once he stands still in the corridor: one jump, and the pillar does the rest. Ours asks for a second one that he cannot take in the same breath, and whoever has missed the hole is not left standing with no way to go.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R33-1-1: the button for the way back kills the moment it goes down, on the floor, in the air, above and below; here it is Right | Curse | RETAINED |
| R2 | R33-1-2, -3, -4: past a line two saws, one above the other, rush out of the wall to a fixed place, wait there 0.79 s and go back; too high to jump, he has to stop short of them | SawTop, SawLow | RETAINED |
| R3 | R33-1-5: a hole opens 0.61 s after he has passed a line: under him who stops, behind him who walks on | Hole | RETAINED |
| R4 | R33-1-6, -7, -10: his fall calls the pillar; it pushes him to the door without a button, and without hurting him | Pillar | RETAINED |
| R5 | R33-1-8, -9: teeth rise in his way while he is pushed | Teeth1 | RETAINED |
| A1 | A33-1-1: a second row further on, up only when he has landed from the first jump; two jumps at once end in it | Teeth2 | ADDED |
| A2 | A33-1-2: behind the hole the ground gives way, above and below, a moment after he has stepped on it; in the reference he stands there and is lost | Slab, SlabLow | ADDED |

#### 033·2 · Do Not Look Back

Why harder: In the reference one jump is enough while he is pushed, and below he may stand before the saw as long as he likes. Ours asks for a second jump right after the first, and what comes from behind down there is slower than he is, but it does not stop.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R33-2-1, -2, -3: the button for the way back kills at once, at any place; being pushed that way does nothing | Curse | RETAINED |
| R2 | R33-2-4, -5: a switch comes up in front of him and goes down when he reaches it | Switch | RETAINED |
| R3 | R33-2-6: at that moment a toothed wall shoots out of the end of the corridor and stops short of him | Wall, Teeth | RETAINED |
| R4 | R33-2-7: its teeth go in, and it pushes him back all the way, unhurt | Wall | RETAINED |
| R5 | R33-2-8, -9, -10: spikes come up in his way; he can jump while he is pushed | Spikes1 | RETAINED |
| R6 | R33-2-11: the wall stops at the edge of the hole, he falls in, and the way up is shut | Wall, @terrain | RETAINED |
| R7 | R33-2-12, -13: a big saw rolls over the door; it is only a picture, he walks into the door in it | Saw, @exit | RETAINED |
| A1 | A33-2-1: a second row of spikes, which comes up only when he is over the first | Spikes2 | ADDED |
| A2 | A33-2-2: below, a toothed wall comes slowly after him: he cannot stand before the saw for as long as he likes | Hunter, HunterTeeth | ADDED |

#### 033·3 · Heavy Feet

Why harder: In the reference every line is a rest, and whoever knows the openings takes his time in them. Ours shuts an opening behind him who stands in it, and the last shelf is only free where the walking teeth are not.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R33-3-1, -2: Jump never lifts him; it sinks him through what he stands on, one line at a time, and inside a slab he can walk | Rule, Hollow | RETAINED |
| R2 | R33-3-3: the block at the start and the bottom floor have no lower edge: a press there is the end | Hollow | RETAINED |
| R3 | R33-3-4: a plank shoots out under him who walks off the edge into the pit, and lifts him over; it lets him through like every floor | Plank | RETAINED |
| R4 | R33-3-5, -6, -7: once he is below the corridor's floor, teeth come up on all three shelves, each row with its opening elsewhere; they do nothing to him who is inside a slab | Row1, Row1b, Row2, Row2b, Row3 | RETAINED |
| R5 | R33-3-8: the last three teeth of the lowest row leave it and walk to the wall | Walkers | RETAINED |
| R6 | R33-3-9, -10: teeth on the door and on its far side as he comes down beside it; he goes in from the near side | DoorTop, DoorSide | RETAINED |
| A1 | A33-3-1: an opening is no place to rest: 1.2 s after he has come to stand in it, its own teeth come up too | Shut1, Shut2 | ADDED |
| A2 | A33-3-2: the end of the corridor runs away from under him as he comes to look into the gap | Lip | ADDED |
| A3 | A33-3-3: the walking teeth set off while he is still inside the shelf above, and they come back: the last shelf has a rhythm | Walkers | ADDED |

#### 033·4 · Changed Your Mind

Why harder: In the reference the last third is a rest: a ladder without a clock, then a ride. Ours takes the planks away under him, and the ride needs one jump at the right moment, when he has just learnt to keep his fingers still.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R33-4-1: at the start the button towards the door kills, the moment it goes down | Not1 | RETAINED |
| R2 | R33-4-4, -5: a switch comes up in front of him at the other end; pressed, it opens a gap behind him, and now the way on kills, and Jump too | Switch1, Not2, Gap | RETAINED |
| R3 | R33-4-6: he falls through the gap, and only then there is a floor below, with a switch and a ladder | Lower, Switch2, Plank1, Plank2, Plank3, Plank4, Plank5 | RETAINED |
| R4 | R33-4-7, -8: the switch before the ladder sends him back: now Left kills | Switch3, Not3 | RETAINED |
| R5 | R33-4-2, -8: the switch at the far end turns it round for the last time: Right kills, Jump is free | Switch2, Not4 | RETAINED |
| R6 | R33-4-3: a finger that is down already is spared for half a second after a switch | Not2, Not3, Not4 | RETAINED |
| R7 | R33-4-9, -10, -11: on top he may not go to the door; a block comes out of the slab, rises beside him and pushes him there | Block | RETAINED |
| R8 | R33-4-12, -13: nothing beside the slabs and the ladder; every life starts from nothing | @stage.open_sides | RETAINED |
| A1 | A33-4-1: every plank but the top one gives way 0.7 s after he has landed on it; when the first is gone, the whole lower slab follows | Plank1, Plank2, Plank3, Plank4, Lower | ADDED |
| A2 | A33-4-2: teeth come up in the way he is pushed; Jump is free, and the block pushes him on in the air | Teeth | ADDED |

#### 033·5 · Hands Off

Why harder: The reference is over once the ride is; after the last lift nothing frightens him any more. Ours keeps two frights for the moment he believes he is through: a saw that stops at his side, and a door that stops one step away.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R33-5-1: Left and Right kill the moment they go down, from the first moment of a life, on the floor and in the air; being pushed does nothing | Curse | RETAINED |
| R2 | R33-5-2: the first press of Jump is free, the second kills | Once | RETAINED |
| R3 | R33-5-3, -5: nothing moves until he jumps; the jump starts one clock, and everything after it goes by that clock | Clock | RETAINED |
| R4 | R33-5-4: the switch over his head goes in as he jumps | Switch | RETAINED |
| R5 | R33-5-6: a toothed block comes up at one end of the platform and pushes him off the other; its teeth do nothing | Block, BlockTeeth | RETAINED |
| R6 | R33-5-6: he falls among short teeth on a piece that has just grown out of the lower platform: they do nothing | Piece, ShortTeeth | RETAINED |
| R7 | R33-5-6: a big saw takes him back over the whole lower platform, through a long row of teeth: neither does anything | Saw, LongTeeth | RETAINED |
| R8 | the ledge comes out of the wall just before he falls on it, the saw backs off, the ledge draws its teeth in and lifts him to the top | Ledge, LedgeTeeth | RETAINED |
| R9 | the door itself drives to him | Exit | RETAINED |
| A1 | A33-5-1: the door stops a step short of him and stands there for a second and a half: whoever walks in presses a button | Exit | ADDED |
| A2 | A33-5-2: before it, while he stands on top, a second saw rushes at him, stops a hair's breadth away and goes | Saw2 | ADDED |

#### 034·1 · Soft Landing

Why harder: In the reference he may rest on every row, and past the stairs one jump decides everything. Ours hurries him once in the middle, and asks twice whether he has noticed that the rule has ended.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R34-1-1, -2: up to the stairs the bare floor kills him who touches it, the piece behind the start as well; nothing shows it | Ground | RETAINED |
| R2 | R34-1-3: the thorns there carry him; they look exactly like all the others | Row1, Row2, Row3, Row4 | RETAINED |
| R3 | R34-1-5: the block hops one tile on the moment he jumps next to it, once a life; the tile it leaves is bare floor | Hopper, HopperTeeth | RETAINED |
| R4 | R34-1-4: the thorns on the block and on the three steps are harmless too | HopperTeeth, Step1, Step2, Step3 | RETAINED |
| R5 | R34-1-6, -7: past the stairs everything is as usual again: the floor is safe, the next row kills | Row6 | RETAINED |
| R6 | R34-1-8, -9: the door on its block is real; every life starts from nothing | @terrain | RETAINED |
| A1 | A34-1-1: the row behind the block carries him for 0.8 s only; then its thorns go in, he sees it for a quarter of a second, and it is bare floor | Row5, Turn | ADDED |
| A2 | A34-1-2: one more row comes up on the safe floor when he comes near the door; it kills, like the one before it | Row7 | ADDED |

#### 034·2 · High Water

Why harder: In the reference the hole is a matter of waiting once, and the flood leaves nearly three seconds at the door. Ours opens the hole again for him who trusts it, and the thorns get quicker just when he thinks he has outrun them.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R34-2-1: a switch on the first shelf; the ceiling is too low to jump over it | Switch | RETAINED |
| R2 | R34-2-2, -3, -4: it starts a flood of thorns: the whole ground floor at once, then one floor after another from the bottom, by the clock, also under his feet | Thorns0, Step0, Thorns1, Step1, Thorns2, Thorns2a, Thorns2b, Step2, Thorns3, Step3, BlockThorns, Thorns4, Thorns4b | RETAINED |
| R3 | R34-2-5, -6: a hole in the second shelf opens towards him and closes again, one second after it began | HoleA | RETAINED |
| R4 | R34-2-7: a wide hole opens in the top shelf, over his head | HoleB | RETAINED |
| R5 | R34-2-8, -9, -10: half a second later a block slides out of the step; it pushes him into a dead end without hurting him, and it is the step up through the hole | Block | RETAINED |
| R6 | R34-2-11: the sides of the tower are open; every life starts from nothing | @terrain | RETAINED |
| A1 | A34-2-1: the flood takes 1.6 s for a floor instead of 1.75, and 1.4 s for the last two | Thorns0, Step0, Thorns1, Step1, Thorns2, Step2, Thorns3, Step3, Thorns4 | ADDED |
| A2 | A34-2-2: the hole that has just closed opens a second time, for half a second | HoleA | ADDED |

#### 034·3 · Rolling Thorns

Why harder: In the reference he may stand in the tunnel as long as he likes, and while the gaps are shut one jump is enough. Ours hunts him out of the tunnel, and in the only gap that is left a group comes from the door and right after it one from behind: two jumps, one each way.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R34-3-1, -2, -3, -4: groups of three thorns roll towards him, the first when he sets off, the others by the clock from the same place; they can only be jumped between the hanging blocks | First, Group2, Group3, Group4 | RETAINED |
| R2 | R34-3-5, -7: a pit nobody has drawn; he sinks into the floor and stands unhurt in a tunnel, and the groups pass over him | Lid | RETAINED |
| R3 | R34-3-6: the way out at its far end, two jumps up; from above it is floor | Ledge, WayOut | RETAINED |
| R4 | R34-3-8: as he comes near the door the last two gaps shut, and the next group comes up in front of him | Shut1, Shut2, Ahead | RETAINED |
| R5 | R34-3-9: 2.5 s later they open again, the last one as far as the door, once per life | Shut1, Shut2 | RETAINED |
| R6 | R34-3-10: the floor ends behind the spawn | @terrain | RETAINED |
| A1 | A34-3-1: the tunnel is no place to wait: teeth come up in it, one after the other, from the end where he fell in | TunnelTeeth | ADDED |
| A2 | A34-3-2: while he waits in the earlier gap a group comes up behind him too: two jumps, one each way | Behind | ADDED |

#### 034·4 · Restless Rows

Why harder: In the reference he may stand as long as he likes between the rows; only the tile before row 2 punishes a stop. Ours lets him rest in one place only, between row 2 and row 3: behind row 1 the thorns come after him, behind row 3 the ground goes. Whoever keeps his rhythm never notices either.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R34-4-1: the bare floor is safe; row 1 stands still until he has jumped it | Row1 | RETAINED |
| R2 | R34-4-2, -7: as he comes near, row 2 hops into the place where he wants to land, and back; once a life | Row2 | RETAINED |
| R3 | R34-4-3, -9: half a second after that hop the tile in front of row 2 is gone, for the rest of the life | TileG | RETAINED |
| R4 | R34-4-4: row 3 lunges towards him and goes back, not quite all the way: who jumps late meets it | Row3 | RETAINED |
| R5 | R34-4-5, -8: row 4 creeps away, so that an early jump falls short, rushes back under him, then races to the door and stays there; always the same path | Row4 | RETAINED |
| R6 | R34-4-6, -11: the lines are places, at any height, each once a life; every life starts from nothing | Row2, Row3, Row4 | RETAINED |
| A1 | A34-4-1: a moment after he has landed behind it, row 1 starts to walk after him as far as the edge of the hole: no resting place before row 2 | Row1 | ADDED |
| A2 | A34-4-2: the ground where he lands behind row 3 goes too, half a second after he has touched it: no resting place before row 4 | TileL | ADDED |
| A3 | A34-4-3: what lies behind an open hole sinks a moment later, thorns and all: whoever turned back is not left standing without a way | Ground, Middle | ADDED |

#### 034·5 · Ground Floor

Why harder: In the reference everything is over once he stands in the right half: he waits, the lift goes down, and the corridor is only a corridor. Ours changes halves above his head, and keeps one tile for the last steps.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R34-5-1: a group of three teeth in the corridor, the door in sight behind it | Front, FrontLast | RETAINED |
| R2 | R34-5-2: in the jump over it the whole floor behind falls away, faster than he does | Floor | RETAINED |
| R3 | R34-5-3, -4, -5: teeth come up only when the floor is nearly down: a wide field first, so he has to hold the direction while he falls, then single groups with bare floor between them | Field, Group2, Group3, Group4, Group5, Group6 | RETAINED |
| R4 | R34-5-6: in the jump over the fourth group the bottom becomes a lift, all teeth go in, and it carries him past the corridor floor until he just fits under the ceiling | Floor, LidLeft, LidRight | RETAINED |
| R5 | R34-5-7, -8, -9: at the top the half of the ceiling on the door's side grows teeth | LeftTeeth, DoorTeeth | RETAINED |
| R6 | R34-5-10, -11: the lift goes down to the corridor floor and stays: the corridor is whole | Floor, LidLeft, LidRight | RETAINED |
| R7 | R34-5-12: the door is real | Exit | RETAINED |
| A1 | A34-5-1: the free half does not stay free: the first teeth go in, tips show over the other half, then its teeth come out; he has to cross back | Tips, RightTeeth | ADDED |
| A2 | A34-5-2: when the corridor is whole again, one tile before the door drops as he comes near | Tile, TileTeeth | ADDED |

#### 035·1 · Side Step

Why harder: In the reference five hops in an even rhythm are enough, and once the pillar has sunk the room is empty. Ours breaks the rhythm once, so that he has to look at the pillars and not count, and the pillar he has forgotten behind him takes part in the last walk.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R35-1-1: his jump over the gap makes two pillars rise, one behind each ledge, too tall to jump | Far, Near | RETAINED |
| R2 | R35-1-2, -3, -11: from then on a clock slides them to and fro, one step a second in 0.32 s, whatever he does; each step sweeps one of the two ledges | Far, Near | RETAINED |
| R3 | R35-1-7, -8, -9, -10: a pillar pushes and blocks, it does not kill; the gap does, and so does the edge of the picture | Far, Near, @terrain | RETAINED |
| R4 | R35-1-4, -5: the bait: at the last step only the far pillar goes aside, the way to the door seems free, and one second later that ledge falls away | Far, Ledge | RETAINED |
| R5 | R35-1-6: who stays on the near ledge sees the far pillar sink and the ground come back | Far, Ledge | RETAINED |
| A1 | A35-1-1: one beat, after the fourth step, is a feint: both pillars jerk 12 pt and go back; who hops by the rhythm meets the pillar that has stayed at the gap | Far, Near | ADDED |
| A2 | A35-1-2: the pillar that stayed behind sets off after him once he walks to the door, a little slower than he is, and the floor opens once more in front of the door | Near, DoorPit | ADDED |

#### 035·2 · Sweepers

Why harder: In the reference the turn costs him nothing, for he is pushed the way he wants to go, and behind a passed block he may rest. Ours turns the first piece's lesson against him: the end that was safe there is the wrong one on the next, whoever runs on without looking jumps into a block, and on the last middle piece the block comes home, so nobody rests behind it.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R35-2-1, -4, -5, -6, -7: every 2 s a block rises at one end of each middle piece, stands, slides to the other end and sinks; it lifts him, stands in his way and pushes him into the gap, and hurts nobody | Clock, Right1, Right2, Right3 | RETAINED |
| R2 | R35-2-2, -3: in his jump to the second piece the lap that runs becomes the last; 1 s later the blocks rise at the other end and go the other way, for the rest of the life | Left1, Left2, Left3 | RETAINED |
| R3 | R35-2-8, -9: over the last gap a higher block comes from behind the door and sweeps the door's piece once: back over the gap, and then come again | DoorBlock | RETAINED |
| R4 | R35-2-10, -11: the bottom and the sides of the picture kill, the door is real | @terrain, @exit | RETAINED |
| A1 | A35-2-1: on the third middle piece the block comes back the same way before it sinks | Right3, Left3 | ADDED |
| A2 | A35-2-2: on his second visit a small block comes up behind him and shoves him to the door: this one helps | Helper | ADDED |

#### 035·3 · The Wall Behind You

Why harder: In the reference the wall has one speed and the way under the stairs is free. Ours makes him stand still once with the wall coming, at a stone that opens. The next one looks the same and never will; and he who runs over the button instead of round it has half a second left.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R35-3-1, -2: as he leaves the start, a wall over the full height starts and follows at 72 pt/s through every block; it only pushes, and kills when it squeezes him against something | Wall | RETAINED |
| R2 | the way is a zigzag, three times: up the stair, over its top, down beside the pillar, back towards the wall under the stair, and on along the floor | @terrain | RETAINED |
| R3 | R35-3-3, -4: on stairs 2 and 3 one more step slides out of the top as he jumps for it, and rises: one jump more | Step2, Step3 | RETAINED |
| R4 | R35-3-5: the stone in the last way under the stair is only a picture; he walks through it | Stone | RETAINED |
| R5 | R35-3-7, -8: the door slides 96 pt back under him while he falls to it; he lands behind it and walks in | Exit | RETAINED |
| R6 | R35-3-9: the edge of the picture kills | @stage.open_sides | RETAINED |
| A1 | A35-3-1: the button that comes up at the foot of the last stair works: pressed, the wall goes on at 110 pt/s | Button, Wall | ADDED |
| A2 | A35-3-2: a real stone shuts the way under stair 2 for 0.8 s, with the wall coming; then it opens again. The one under stair 3 comes the same way, and does not open | Shutter, Stone | ADDED |

#### 035·4 · Low Ceiling

Why harder: In the reference he turns round once and has nearly eight seconds left for a walk of four. Ours asks for the same thought a second time, just when he believes it is done, and the pit shuts before his nose: a good run has a little over a second to spare. The rule never changes: a switch that comes up in his way after the first hurts, one behind him helps.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R35-4-1: a few steps in, a switch comes up in front of him, by place | First | RETAINED |
| R2 | R35-4-2, -10: 1.11 s later a ceiling as wide as the room comes down, pressed or not, and crushes him at the end | Ceiling | RETAINED |
| R3 | R35-4-3: the first switch slows it, 108 to 61 pt/s | First, Ceiling | RETAINED |
| R4 | R35-4-4, -5, -6: 0.62 s after that a second one comes up in his way; it makes the ceiling race (288 pt/s), and a jump over it does not help: it goes down by place | Second, Ceiling | RETAINED |
| R5 | R35-4-7, -8: one second later a third one comes up behind him; it slows the ceiling once more (43 pt/s). He has to turn round before the second | Third, Ceiling | RETAINED |
| R6 | R35-4-11: a block jumps up right before the pit; he jumps it | Block | RETAINED |
| R7 | R35-4-9: the door is in the pit; both sides of the picture kill | @stage.open_sides | RETAINED |
| A1 | A35-4-1: as he comes over the block a lid shuts the pit, for 1.2 s; who stays beside it or on it gets in, who hangs back has no time left | Lid | ADDED |
| A2 | A35-4-2: the third switch does only half of it. The second still stands in his way until a fourth, again behind him and one second later, takes it away (and slows the ceiling to 39 pt/s): he has to turn round twice | Fourth, Second | ADDED |

#### 035·5 · Pushed to the Door

Why harder: Nothing solid here hurts him, it only puts him where something else does. In the reference two of these places are safe once he has reached them: between the pillar and the second teeth, and on top of the last block. In ours both give way after a moment, and the running block comes half a second sooner, so that he who simply runs on meets it before the third teeth and not behind them.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R35-5-1, -2, -3: at his first steps a block comes up in front of him, slides back and shoves him off the open end; 1.75 s after it came up it runs the other way and parks before the first teeth | Shove | RETAINED |
| R2 | R35-5-4, -5: whoever is in the air near the first teeth brings a hanging block down just behind them; it goes up after 0.9 s and never comes back, so he baits it with a jump on the spot | Hang, Teeth1 | RETAINED |
| R3 | R35-5-6, -7: a pillar drops behind him and pushes him to the second teeth | Pillar, Teeth2 | RETAINED |
| R4 | R35-5-8, -9, -10: a block comes up behind the third teeth, slides through them and runs at him: it pushes whoever does not jump back into the second teeth | Runner | RETAINED |
| R5 | R35-5-11, -12: a block comes up right before the door, half a second later the third teeth run after him; he jumps onto the block | Step, Teeth3 | RETAINED |
| R6 | R35-5-13: the door is real; he goes in from the top of the block | Exit | RETAINED |
| A1 | A35-5-1: the pillar does not stay before the second teeth: 0.4 s after its push it goes on one more tile, so the place there is none to rest | Pillar | ADDED |
| A2 | A35-5-2: the block before the door goes down under his feet in one second, and the teeth he has just jumped come after him: the top is no place to look around | Step, Teeth3 | ADDED |

#### 036·1 · No Stopping

Why harder: In the reference the plank is long enough to wait on, in front of the last block too, until it has docked; only the teeth hurry him. Ours is too short for that and loses its last tile on the way: he has to spend the last second on top of the block that bit him a moment ago, and to stay there although the door is one step away.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R36-1-1, -2: with his first step the plank sets off for the door, 80 pt/s, and waits for nobody and nothing | Go, Plank | RETAINED |
| R2 | R36-1-4: single blocks stand on the line of its top; he has to go over them and wait there until the plank has come through below | Block1, Block3 | RETAINED |
| R3 | R36-1-5: once he is past x 707, the block behind him rushes 192 pt after him, 450 pt/s, and shoves him off the front end | Shover | RETAINED |
| R4 | R36-1-6, -7: his first jump beside the last block brings teeth out on its top, for 1 s, once a life | Teeth | RETAINED |
| A1 | A36-1-1: when the shover has run, the last tile of the plank stays behind, shakes for 0.5 s and falls | Tail | ADDED |
| A2 | A36-1-2: 0.2 s after he has gone past it, the last block comes after him, 144 pt to the edge of the door's floor; before the plank has docked there is nothing there to be pushed onto | Block4 | ADDED |

#### 036·2 · Mind the Stairs

Why harder: In the reference the gap behind him stays open for the rest of the life, and the last ride is a rest up to the door. Ours shuts again, and the plank stops once where he expects to get off.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R36-2-1, -2: a plank of three tiles sets off with his first step to the door, carries him, slow and constant, and waits for nobody | Go, Plank | RETAINED |
| R2 | two solid stairs hang in the way, flat below, level with the plank's top: they stop him, the plank slides on under them, he climbs over | StairA1, StairA2, StairA3, StairA4, StairA5, StairB1, StairB2, StairB3, StairB5 | RETAINED |
| R3 | R36-2-3, -4: in the shaft behind the first stair the plank shows its edge, jumps back under the stair and comes on again 1.3 s later, slower | Plank | RETAINED |
| R4 | R36-2-5, -6: when he comes onto the last column of the second stair, the column behind him opens, then the foot of the last one: the way is back | Gap, Foot | RETAINED |
| R5 | R36-2-7, -8: the shaft beyond it shuts below him and holds him until the plank has gone, then lets him fall | Lid | RETAINED |
| R6 | R36-2-10, -11, -12: only the fall kills, the door is real, every life starts from nothing | @terrain, @exit | RETAINED |
| A1 | A36-2-1: the gap does not stay open: after 1.8 s it begins to close from its far side, slowly at first, then it is shut and the plank goes without him | Gap | ADDED |
| A2 | A36-2-2: on the last ride the plank stops one tile short of the door for 1.3 s; who takes that for the end steps into the hole | Plank | ADDED |
| A3 | A36-2-3: a stair goes down with him who is still on it when the plank is out of reach | StairA1, StairA2, StairA3, StairA4, StairA5, StairB1, StairB2, StairB3, StairB5 | ADDED |

#### 036·3 · Losing Ground

Why harder: In the reference the front tile flies away for good, and nothing tells that a tile is about to fall. Ours comes back, so the first jump needs a second; and now every tile gives notice, but the one he must not leave gives it twice.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R36-3-1, -2: the plank sets off with his first step, goes at 81 pt/s and never waits; it carries him | Go, Way, @terrain | RETAINED |
| R2 | R36-3-3, -4: the front tile rises as he passes a first place, is seen for a second and shoots back along the plank; it pushes or carries, it does not kill | Tile6 | RETAINED |
| R3 | R36-3-5: at a second place the tile in the rear half drops out; two pairs with a hole between them are left | Tile3 | RETAINED |
| R4 | R36-3-6, -7: at a third place the rear tile rises and shoots forward a second later | Tile1 | RETAINED |
| R5 | R36-3-8, -9: the same place starts a clock that takes the rest one by one, at last the tile he rides on; it runs on whatever he does | Tile2, Tile4, Tile5 | RETAINED |
| R6 | R36-3-10, -11: the door is real, and only the fall kills | @exit, @terrain | RETAINED |
| A1 | A36-3-1: the front tile stops behind the plank, travels along for 0.7 s and comes back once, at the same height | Tile6 | ADDED |
| A2 | A36-3-2: every tile trembles before it falls; the last one does so once for nothing, sinks a little, catches itself and holds, while the tile behind it goes | Tile5, Tile4 | ADDED |

#### 036·4 · Three Stops

Why harder: In the reference each stop asks one question, and whoever has found the right place may stand still until the lift goes on; the last walk is free. Ours asks twice at the first stop, early, where a death costs six seconds, and once more at the ledge, where a look is enough.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R36-4-1: the floor of the pit is a lift; it leaves with his first step, left or right | Go, LiftA, LiftB, LiftC | RETAINED |
| R2 | R36-4-2, -3, -8: from then on it is a clock: down, along under three pillars with a stop at each, up to the ledge; it waits for nobody | LiftA, LiftB, LiftC | RETAINED |
| R3 | R36-4-4, -5: 0.75 s after the stop the lowest part of the first pillar comes down; the teeth are over the middle: stand at an end | Slab1, Teeth1 | RETAINED |
| R4 | R36-4-4, -5: under the second pillar the teeth are over both ends: stand in the middle | Slab2, Teeth2, Teeth3 | RETAINED |
| R5 | R36-4-6, -7: the third pillar is full of teeth and never moves; the middle of the lift opens instead | Row3, LiftB | RETAINED |
| R6 | R36-4-9: the door is real | Exit | RETAINED |
| A1 | A36-4-1: the first pillar comes down twice; in between its teeth change places, and he has to change his | Slab1, Turn1, Turn2 | ADDED |
| A2 | A36-4-2: the piece of the ledge that the lift would join slips away as he comes near: the last walk needs a jump | Sill | ADDED |

#### 036·5 · Shrinking Welcome

Why harder: The reference is the same all the way: walk along, jump every row of teeth, walk along. Ours takes one row away in front of him and puts it back under him who believes it, and just before the door the plank goes the wrong way for a moment.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R36-5-1, -2: the plank sets off with his first step towards the door, half as fast as he walks, and does not carry him: he has to walk to stay on it; only up it takes him along | Plank | RETAINED |
| R2 | R36-5-3: a toothed pillar comes up in its way; the plank runs through it, he has to jump the teeth | Pillar2, Teeth2 | RETAINED |
| R3 | R36-5-4, -5, -6: at the wall it waits for a switch, which sends up all three pillars, makes the plank a tile shorter from both ends and lifts it; then it goes back through three rows of teeth | Switch1, Plank, Pillar1, Pillar2, Pillar3, Teeth1, Teeth2, Teeth3 | RETAINED |
| R4 | R36-5-7, -8, -9: a second switch comes out of the other wall only when the plank is on its way; it takes another tile and lifts the plank slowly to the height of the door | Switch2, Plank | RETAINED |
| R5 | R36-5-10, -11, -12: on the last run it stops in the middle, loses a tile, goes on, loses another one while it runs, and stops at the foot of the door as a single tile | Plank | RETAINED |
| R6 | R36-5-13: the door is real; the teeth of the floor and of the pillars kill from every side | @exit | RETAINED |
| A1 | A36-5-1: on the way back the middle pillar draws in before him, as if the way were free, and comes up again: soon, or at once under him who walks over it | Pillar2, Teeth2 | ADDED |
| A2 | A36-5-2: after the stop in the middle the plank first goes a tile back, stops once more, and only then goes on to the door | Plank | ADDED |
<!-- generated:end mapping -->

## Solutions and wrong routes

<!-- generated:begin routes -->
#### 033·1 · Straight On

Solution: `to 896 · dir 0 · wait 125 · to 440 · dir 0 · wait 20 · grounded · wait 86 · jump 2 · grounded · wait 19 · jump 2 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| press the way back at once | Curse |
| hold Left | SawTop, SawLow |
| turn back before the saws | Curse |
| walk on over the hole | Hole, Slab |
| walk to the door | Curse |
| stand and be pushed | Pillar, Teeth1 |
| two jumps at once | Teeth2 |

#### 033·2 · Do Not Look Back

Solution: `to 940 · dir 0 · wait 118 · jump 2 · grounded · wait 6 · jump 2 · wait 30 · grounded · wait 20 · dir r · clear 400`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| press the way back | Curse |
| hold Right | Wall, Teeth |
| flee from the toothed wall | Curse, Wall |
| let the wall push | Spikes1 |
| one jump and rest | Spikes2 |
| flee from the saw | Saw, Curse |
| wait for the saw to go away | Saw, Hunter, HunterTeeth |

#### 033·3 · Heavy Feet

Solution: `to 900 · dir l · wait 60 · to 372 · dir 0 · wait 20 · jump 2 · grounded · wait 15 · jump 2 · grounded · wait 20 · jump 2 · grounded · to 516 · dir 0 · wait 20 · jump 2 · grounded · wait 20 · jump 2 · grounded · to 270 · jump 2 · grounded · wait 6 · jump 2 · grounded · to 222 · dir 0 · wait 20 · jump 2 · grounded · wait 20 · dir l · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| jump at the start | Hollow |
| jump on the plank | Plank |
| hold Left | Lip, Row1 |
| down beside the opening | Row1b |
| rest in the opening | Shut1 |
| down at the first free place | Walkers |
| down on the door | DoorTop |
| jump at the door | Hollow |

#### 033·4 · Changed Your Mind

Solution: `to 1090 · dir 0 · wait 12 · to 398 · dir 0 · wait 12 · to 970 · dir 0 · wait 12 · to 190 · dir 0 · wait 6 · jump 2 · grounded · wait 6 · jump 2 · grounded · wait 6 · jump 2 · grounded · wait 147 · jump 2 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| go to the door | Not1 |
| turn round for the door after the first switch | Not2 |
| jump the gap | Not2 |
| go on to the ladder | Not3 |
| stay on a plank | Plank2 |
| walk to the door from the top | Not4 |
| ride on the block | Block |
| let the block do it all | Teeth |

#### 033·5 · Hands Off

Solution: `wait 30 · jump 6 · clear 1200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk to the right at once | Curse |
| walk away from the block | Curse |
| jump over the block | Once |
| jump away from the big saw | Once |
| run from the second saw | Curse |
| walk into the waiting door | Curse |

#### 034·1 · Soft Landing

Solution: `to 1190 · dir 0 · grounded · wait 10 · to 1118 · jump 2 · to 1059 · dir 0 · grounded · wait 10 · to 1031 · jump 2 · to 963 · dir 0 · grounded · wait 10 · to 937 · jump 2 · dir l · grounded · to 806 · dir 0 · wait 12 · jump 2 · grounded · wait 8 · jump 2 · to 712 · dir 0 · grounded · wait 10 · to 656 · dir 0 · grounded · wait 8 · to 604 · jump 2 · to 512 · dir 0 · grounded · wait 10 · jump 2 · to 462 · dir 0 · grounded · wait 10 · jump 2 · to 412 · dir 0 · grounded · wait 10 · to 366 · dir 0 · grounded · wait 10 · to 274 · jump 2 · to 184 · dir 0 · grounded · wait 12 · to 154 · jump 2 · dir l · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Left | – |
| the other way | – |
| jump for the place where the block stood | Hopper |
| rest behind the block | Turn |
| from the stairs into the thorns | – |
| one row further, into the thorns | Row7 |

#### 034·2 · High Water

Solution: `to 388 · jump 20 · to 340 · dir 0 · grounded · dir r · jump 20 · grounded · to 908 · jump 20 · to 956 · dir 0 · grounded · dir l · jump 20 · grounded · to 518 · dir 0 · wait 118 · to 388 · jump 20 · to 340 · dir 0 · grounded · dir r · jump 20 · grounded · to 740 · dir 0 · wait 56 · jump 20 · grounded · dir l · jump 20 · grounded · clear 400`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Right | – |
| walk on over the second shelf | HoleA, Step0, Thorns1 |
| walk on as soon as the hole has closed | HoleA, Thorns1 |
| wait too long before the hole | Thorns2 |
| let the block push | Block, Thorns3 |
| rest on the block | BlockThorns |
| stop before the door | Thorns4 |

#### 034·3 · Rolling Thorns

Solution: `to 805 · dir l · grounded · wait 46 · jump 2 · grounded · jump 2 · grounded · dir 0 · wait 5 · to 490 · dir 0 · wait 46 · jump 2 · dir l · to 368 · to 690 · dir 0 · wait 80 · jump 2 · dir l · to 640 · dir 0 · grounded · wait 26 · jump 2 · dir r · to 676 · dir 0 · grounded · wait 5 · to 690 · dir 0 · wait 118 · jump 2 · dir l · grounded · to 490 · dir 0 · wait 60 · jump 2 · dir l · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk on and stop in the tunnel | TunnelTeeth |
| hold Left | TunnelTeeth |
| stand under a block at the start | First |
| walk off behind the spawn | – |
| on to the door while the gaps shut | Ahead |
| stand still when the gaps shut | Ahead |
| jump the one from the door and rest | Behind |
| run from the one behind | Group2 |

#### 034·4 · Restless Rows

Solution: `to 1008 · jump 20 · grounded · to 800 · jump 20 · grounded · to 627 · jump 20 · grounded · to 408 · jump 20 · grounded · dir l · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Left | – |
| rest behind row 1 | Row1 |
| stop in front of row 2 | Row2, TileG |
| jump row 3 late | Row3 |
| rest behind row 3 | TileL |
| jump row 4 early | Row4 |
| rest behind row 4 | Row4 |

#### 034·5 · Ground Floor

Solution: `to 1058 · jump 2 · dir l · grounded · dir 0 · wait 12 · to 726 · jump 2 · to 632 · dir 0 · grounded · wait 10 · to 612 · jump 2 · to 506 · dir 0 · grounded · wait 10 · to 492 · jump 2 · to 392 · dir 0 · grounded · wait 10 · to 588 · dir 0 · wait 84 · to 464 · dir 0 · wait 70 · to 222 · jump 2 · dir l · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Left (into the front teeth) | – |
| let go in the fall | Field |
| walk on in the pit | Group2 |
| ride up where he landed | LeftTeeth |
| stay in the free half | RightTeeth |
| walk to the door | Tile, TileTeeth |

#### 035·1 · Side Step

Solution: `to 752 · jump 2 · to 634 · dir 0 · grounded · wait 14 · to 686 · jump 2 · to 798 · dir 0 · grounded · wait 16 · to 754 · jump 2 · to 642 · dir 0 · grounded · wait 16 · to 686 · jump 2 · to 798 · dir 0 · grounded · wait 16 · to 754 · jump 2 · to 642 · dir 0 · grounded · wait 76 · to 686 · jump 2 · to 798 · dir 0 · grounded · wait 255 · to 268 · jump 2 · dir l · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| over the gap and stand | Far |
| one hop back and stand | Near |
| hop at the feint | Near |
| take the free ledge | Ledge |
| walk to the door without looking | DoorPit |
| stop in front of the last gap | Near, DoorPit |

#### 035·2 · Sweepers

Solution: `wait 84 · to 1112 · jump 3 · dir l · grounded · to 838 · dir 0 · wait 72 · to 832 · jump 3 · to 734 · dir 0 · grounded · wait 100 · to 512 · jump 3 · dir l · grounded · to 248 · jump 3 · dir l · grounded · dir r · to 150 · jump 3 · dir r · grounded · dir 0 · wait 24 · to 248 · jump 3 · dir l · grounded · dir 0 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Left | – |
| stand on the first piece | Right1 |
| run on over the second piece | Left3 |
| rest where the second piece begins to push | Left2 |
| stay behind the passed block of the third piece | Left3 |
| wait before the door | DoorBlock |
| jump against the high block | DoorBlock |
| walk to the door through the high block | DoorBlock |

#### 035·3 · The Wall Behind You

Solution: `to 104 · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · to 334 · dir l · to 284 · dir r · to 418 · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · to 692 · dir l · to 596 · dir r · wait 54 · to 706 · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · to 982 · dir l · to 855 · grounded · dir r · jump 2 · to 1018 · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · to 1190 · grounded · dir l · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Right | Wall |
| take the way down for the way on | Wall |
| four jumps on the second stair | Step2, Wall |
| turn back from the closed way | Shutter, Wall |
| wait for the last stone to open | Stone, Wall |
| step on the button and rest | Button, Wall |
| hold Right at the door | Exit |

#### 035·4 · Low Ceiling

Solution: `to 800 · dir 0 · wait 6 · to 978 · dir 0 · wait 72 · to 1122 · dir 0 · wait 60 · to 212 · jump 20 · to 124 · dir 0 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Left | Second, Ceiling |
| jump over the second switch | Second, Ceiling |
| stop on the first switch | Ceiling |
| go for the door after the third | Second, Ceiling |
| walk against the block | Block, Ceiling |
| wait on the block | Lid, Ceiling |
| fly on over the pit | – |

#### 035·5 · Pushed to the Door

Solution: `to 1186 · jump 2 · to 1084 · dir 0 · grounded · to 1062 · dir 0 · wait 10 · jump 2 · grounded · wait 75 · to 1036 · jump 2 · to 912 · dir 0 · grounded · to 730 · to 646 · jump 2 · to 540 · dir 0 · grounded · to 480 · dir 0 · wait 54 · jump 2 · dir l · wait 10 · dir 0 · grounded · to 356 · jump 2 · to 244 · dir 0 · grounded · to 200 · dir 0 · wait 22 · jump 2 · to 130 · dir 0 · grounded · dir l · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Left | Shove |
| jump the first teeth without a bait | Hang |
| jump again while the block still hangs | Hang |
| stand before the second teeth | Pillar |
| stand behind the second teeth | Runner |
| run on and jump the third teeth late | Runner |
| walk on to the door | Step, Teeth3 |
| stay on top of the last block | Step, Teeth3 |

#### 036·1 · No Stopping

Solution: `to 1174 · jump 2 · to 1085 · dir 0 · grounded · wait 122 · jump 2 · dir l · to 960 · dir 0 · grounded · wait 54 · jump 2 · dir l · to 818 · dir 0 · grounded · wait 42 · jump 2 · dir l · to 760 · dir 0 · grounded · to 706 · dir 0 · jump 2 · grounded · wait 15 · jump 2 · dir l · to 525 · dir 0 · grounded · wait 160 · jump 2 · dir l · to 420 · dir 0 · grounded · to 360 · dir 0 · jump 2 · grounded · wait 55 · jump 2 · dir l · to 310 · dir 0 · grounded · wait 60 · dir l · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| stand still and ride | Plank |
| over the first block without a stop | Plank |
| past the line and ride on | Shover |
| jump the shover and keep to the rear end | Shover, Tail |
| straight onto the last block | Teeth |
| wait in front of the last block until the plank is there | Tail, Teeth |
| over the last block and on, before the plank is there | Block4 |
| settle down on the second block | Block3, Shover |

#### 036·2 · Mind the Stairs

Solution: `dir r · wait 3 · dir 0 · wait 125 · dir r · jump 8 · grounded · jump 8 · grounded · jump 8 · grounded · jump 8 · grounded · jump 8 · to 482 · dir 0 · grounded · wait 130 · dir r · to 531 · dir 0 · grounded · wait 225 · dir r · jump 8 · grounded · jump 8 · grounded · jump 8 · grounded · jump 8 · grounded · jump 8 · to 1020 · dir 0 · grounded · wait 12 · to 990 · dir 0 · grounded · wait 330 · dir r · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Right | Plank |
| drop at the first sight | Plank |
| take the second shaft as the first | Lid |
| think too long over the gap | Gap, StairB5 |
| get off when the plank stops | Plank |
| stay on the first stair | StairA5 |

#### 036·3 · Losing Ground

Solution: `dir l · wait 6 · dir 0 · wait 150 · jump 20 · grounded · wait 78 · jump 20 · grounded · to 710 · dir 0 · wait 208 · jump 20 · grounded · wait 8 · dir l · wait 2 · dir 0 · wait 124 · dir l · jump 20 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| one step, then stand | Go, Tile6 |
| hold Left | Go, Way |
| one jump and rest | Tile6 |
| rest on the middle tile | Tile3 |
| do not look behind | Tile1 |
| step back from the first trembling | Tile1, Tile5, Tile4 |
| jump off at the first trembling | Tile1, Tile5 |
| stay on the last tile | Tile5 |

#### 036·4 · Three Stops

Solution: `to 1100 · dir 0 · wait 314 · to 938 · dir 0 · wait 380 · to 660 · dir 0 · wait 530 · to 264 · jump 20 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| one small step, then stand still | Slab1 |
| stay at the right end | Slab1, Turn2 |
| stay at the left end | Slab1, Turn1 |
| to the end again at the second stop | Slab2 |
| stay in the middle at the third stop | LiftB |
| walk to the door | Sill |
| hold Left | LiftA |

#### 036·5 · Shrinking Welcome

Solution: `to 905 · dir 0 · wait 45 · to 800 · dir 0 · wait 45 · to 728 · jump 2 · grounded · to 560 · dir 0 · wait 55 · to 440 · dir 0 · wait 8 · to 256 · to 425 · dir 0 · wait 122 · to 454 · jump 2 · grounded · to 600 · dir 0 · wait 54 · to 630 · jump 2 · grounded · to 735 · dir 0 · wait 42 · to 791 · jump 2 · grounded · to 900 · dir 0 · wait 26 · to 1037 · to 960 · dir 0 · wait 155 · to 880 · dir 0 · wait 20 · to 780 · dir 0 · wait 20 · to 690 · dir 0 · wait 218 · to 596 · dir 0 · wait 24 · to 490 · dir 0 · wait 22 · to 408 · dir 0 · wait 24 · to 325 · dir 0 · wait 24 · to 270 · dir 0 · wait 20 · dir l · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold Left | Plank, Pillar2 |
| take one step and enjoy the ride | Plank |
| lean on the first switch | Switch1 |
| walk back through the teeth | Switch1, Pillar3 |
| the way is free: walk on | Switch1, Pillar2 |
| walk on by habit after the stop | Switch2 |
| stand still on the last run | Switch2 |
<!-- generated:end routes -->

## Evidence (tests, device, validator)

<!-- generated:begin evidence -->
Test run: `tests/output/batch08_in_parts.json` · 2026-12-23T23:44:08 · Godot 4.7.2-stable (official) · 716 tests · 26448 checks · 0 failed · 1 skipped · 2980.2 s · scope batch (in parts)

Device replay (state-based, `qa_app.py play`): 20/20 stages cleared first try, 0 time stretch, avg FPS 57.8–59.7 (device_play_33-36.json)

Validator: 0 errors · 0 warnings · 0 info (report-only)
<!-- generated:end evidence -->

## Feasibility probes (report only)

<!-- generated:begin feasibility -->
Report only (`tools/levels/feasibility_probe.gd`): after each step where Nib stands, *pause* = stop 2 s and finish the script, *run* = hold toward the exit. stuck = the scripted rest no longer clears (a timed-script desync or a softlock: a human checks which); blocked = alive at a wall (informational); bypass = a run-on clears while the skipped steps still held a jump / wait / aim.

| Stage | Probes | Pause: cleared / died / stuck | Run: died / blocked / cleared | Findings |
|---|---|---|---|---|
| 033·1 | 5 | 2 / 3 / 0 | 5 / 0 / 0 | – |
| 033·2 | 4 | 2 / 2 / 0 | 3 / 0 / 1 | BYPASS run-on after step 8 'grounded' clears; skipped: wait 20 |
| 033·3 | 14 | 10 / 4 / 0 | 6 / 7 / 1 | BYPASS run-on after step 32 'grounded' clears; skipped: wait 20 |
| 033·4 | 8 | 4 / 4 / 0 | 8 / 0 / 0 | – |
| 033·5 | 1 | 1 / 0 / 0 | 1 / 0 / 0 | – |
| 034·1 | 23 | 19 / 4 / 0 | 19 / 4 / 0 | – |
| 034·2 | 13 | 4 / 8 / 1 | 11 / 2 / 0 | pause-stuck after step 0 'to 388' |
| 034·3 | 11 | 1 / 10 / 0 | 10 / 1 / 0 | – |
| 034·4 | 8 | 2 / 6 / 0 | 8 / 0 / 0 | – |
| 034·5 | 12 | 10 / 2 / 0 | 12 / 0 / 0 | – |
| 035·1 | 14 | 3 / 11 / 0 | 14 / 0 / 0 | – |
| 035·2 | 13 | 5 / 8 / 0 | 13 / 0 / 0 | – |
| 035·3 | 27 | 1 / 26 / 0 | 27 / 0 / 0 | – |
| 035·4 | 5 | 1 / 4 / 0 | 5 / 0 / 0 | – |
| 035·5 | 15 | 8 / 7 / 0 | 15 / 0 / 0 | – |
| 036·1 | 13 | 2 / 11 / 0 | 13 / 0 / 0 | – |
| 036·2 | 15 | 6 / 9 / 0 | 7 / 8 / 0 | – |
| 036·3 | 5 | 1 / 4 / 0 | 5 / 0 / 0 | – |
| 036·4 | 5 | 2 / 2 / 1 | 5 / 0 / 0 | pause-stuck after step 9 'to 264' |
| 036·5 | 28 | 5 / 23 / 0 | 27 / 0 / 1 | BYPASS run-on after step 62 'to 270' clears; skipped: wait 20 |
<!-- generated:end feasibility -->

## Decisions (hand-written)

2026-12-23 (owner): follow the reference and make it harder; no stop at the design gate from Level 033 on; one report at the end.

## Handoff (hand-written)

See [HANDOFF_BATCH_08.md](HANDOFF_BATCH_08.md).
