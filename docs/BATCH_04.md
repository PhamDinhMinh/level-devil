# Batch 04 · Levels 016–020

One file per batch (Phase 4.2.1). Sections between `generated` markers are written by
`python3 tools/levels/batch_report.py <A-B> --doc docs/BATCH_04.md`: never edit them by hand. Edit the
spec (`tools/levels/batch*/lNNN.py`) or rerun the tests, then regenerate. `--check` fails when the
doc no longer matches the spec and the latest runs.

Rules live in one place and are linked, not repeated: [CLAUDE.md](../CLAUDE.md) (no cloud storage, git),
[LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md) (Reference-first, VTC, gates),
[templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

## Research notes (hand-written)

Phase 4.4 (owner, 2026-12-18): reference L16–L20 → our Level 016–020, 25 stages; **completes World 01**.
Reference-first, Additive Difficulty Upgrade; VTC; no shortcut past a required trap; no softlock; Level 001–015
gameplay frozen. The owner decided D1–D7 and allowed the whole Design Gate work in one go (2026-12-18): engine,
25 playable drafts, board 71 and tests exist; **Gate G14 waits for the owner**
([BATCH_04_DESIGN_GATE_REPORT.md](BATCH_04_DESIGN_GATE_REPORT.md), [BATCH_04_DIFFICULTY.md](BATCH_04_DIFFICULTY.md)).

Method (owner 2026-12-18, changed the same day): the plan was the Batch 03 method (the **owner plays**, Claude records
**passively**). The owner then asked **Claude to drive the bot itself** on the OPPO: Claude played and cleared
**L16–L19** (QaPlay runs `lNNsN_aM`, retries and route changes, never Skip Stage). After Claude's L20 S1 incident the
**owner played L20** and Claude recorded passively (`tools/research/recorder.py`, wait-only QaPlay: no tap, key or ADB
input), then analysed the recording. Claude does not re-research what Batch 01–03
already verified (physics P-S2, camera REF, HUD, the Batch 03 mechanics: saws, bumpers / stubs, flight, gravity flip,
physics rooms, wrap rooms); it only measures what is new or different in L16–L20. UNKNOWN stays UNKNOWN: no guessing.

Captures: `~/qaplay-runs/batch04/` (outside the repo, never in git or a cloud drive); inventory
[research/batch04_captures.md](research/batch04_captures.md); field log
[research/batch04_field_notes.md](research/batch04_field_notes.md); measured notes `research/batch04_lNN_measured.md`
(one per level, written during the session).

**Research status (2026-12-18): all 25 stages cleared and measured; Research Gate approved conditionally (D2):
[BATCH_04_RESEARCH_REPORT.md](BATCH_04_RESEARCH_REPORT.md).**

| Level | Played (who cleared) | Deaths | Video | Measured notes | Spec | Engine | Tests |
|---|---|---|---|---|---|---|---|
| 016 | S1–S5, Claude | 37 | `l16s*` | [batch04_l16_measured.md](research/batch04_l16_measured.md) | draft, 5 / 5 | reuse + small options | suites 18, 19, 21, 27, 32 |
| 017 | S1–S5, Claude | 18 | `l17s*` | [batch04_l17_measured.md](research/batch04_l17_measured.md) | draft, 5 / 5 | `BallBody` | suites 18, 19, 21, 27, 32 |
| 018 | S1–S5, Claude (S3 replayed after an incident) | 24 | `l18s*`, `l18r_*` | [batch04_l18_measured.md](research/batch04_l18_measured.md) | draft, 5 / 5 | `PushBlock` | suites 18, 19, 21, 27, 32 |
| 019 | S1–S5, Claude | 17 | `l19s*` | [batch04_l19_measured.md](research/batch04_l19_measured.md) | draft, 5 / 5 | reuse + small options | suites 18, 19, 21, 27, 32 |
| 020 | S1–S5, **owner** (S1 last, after an incident) | 21 | `l20_owner_c01…c03` | [batch04_l20_measured.md](research/batch04_l20_measured.md) | draft, 5 / 5 | `RotatingBody`, `PushBlock` | suites 18, 19, 21, 27, 32 |

Session rules from Batch 03 (do not relearn): start each capture with the game already in **landscape** (L13 S1–S4
were lost to a portrait capture); 240 s chunks; no Godot run while recording (it restarts adb and drops the Wi-Fi
link); keep only `.gz` on the Mac and decompress one chunk at a time (Mac disk ≈ 17 GB free on 2026-12-18).

## Overview

<!-- generated:begin overview -->
| Level | Name | Reference | Goal |
|---|---|---|---|
| 016 | The Devil's Door | reference L16 | The last door of Part 1 never stays where it was: survive what guards it, then go back for it. |
| 017 | Bouncers | reference L17 | Balls that follow, fall, stamp and bounce: learn their clock, then use them as steps. |
| 018 | Push Back | reference L18 | Everything here can be pushed, and most of it pushes back: move the terrain before it moves you. |
| 019 | Mind the Lift | reference L19 | Floors that lift, sink and slide: know which one to ride and when to get off. |
| 020 | Upside Down | reference L20 | Walls that fall over, floors that turn, a bar that carries you round the room: nothing stays level. |

| Stage | Name | Tier | Par (s) | Deaths exp. | Bot clear (s) | Narrowest window (f) | R | A | Wrong routes |
|---|---|---|---|---|---|---|---|---|---|
| 016·1 | Two Pockets | D5 | 24.0 | 6–14 | 23.55 | 14 | 7 | 1 | 4 |
| 016·2 | One Slab | D5 | 24.0 | 6–14 | 11.60 | 6 | 6 | 1 | 6 |
| 016·3 | Nine Dots | D5 | 24.0 | 8–18 | 13.00 | 7 | 7 | 1 | 6 |
| 016·4 | Both Sides | D5 | 32.0 | 8–18 | 26.20 | 6 | 9 | 1 | 6 |
| 016·5 | The Long Way Back | D5 | 28.0 | 5–12 | 25.28 | 11 | 4 | 1 | 5 |
| 017·1 | The Follower | D4 | 16.0 | 3–8 | 10.12 | – | 3 | 1 | 3 |
| 017·2 | Wrecking Ball | D4 | 10.0 | 3–8 | 5.95 | 8 | 1 | 1 | 3 |
| 017·3 | Pistons | D5 | 12.0 | 4–10 | 5.10 | 14 | 2 | 1 | 4 |
| 017·4 | Three Bouncers | D5 | 18.0 | 5–12 | 6.15 | 12 | 4 | 1 | 4 |
| 017·5 | Stepping Balls | D5 | 20.0 | 5–12 | 10.20 | – | 2 | 1 | 4 |
| 018·1 | Two Plugs | D5 | 10.0 | 3–8 | 5.37 | – | 3 | 3 | 5 |
| 018·2 | Push Back | D5 | 16.0 | 4–10 | 7.97 | 14 | 3 | 1 | 4 |
| 018·3 | Loose Stairs | D5 | 24.0 | 6–14 | 11.77 | 8 | 3 | 1 | 3 |
| 018·4 | Islands | D5 | 20.0 | 6–14 | 10.20 | 15 | 5 | 1 | 3 |
| 018·5 | Zigzag | D5 | 30.0 | 6–14 | 17.35 | – | 4 | 1 | 2 |
| 019·1 | Filler | D4 | 12.0 | 3–8 | 7.17 | – | 4 | 1 | 4 |
| 019·2 | Going Up | D5 | 14.0 | 5–12 | 9.80 | 11 | 5 | 1 | 3 |
| 019·3 | Bait | D5 | 22.0 | 6–14 | 9.87 | 11 | 5 | 1 | 4 |
| 019·4 | Five Shafts | D5 | 26.0 | 5–12 | 15.85 | 16 | 5 | 1 | 5 |
| 019·5 | The Slow Lift | D5 | 32.0 | 6–14 | 25.57 | – | 6 | 1 | 5 |
| 020·1 | The Lid | D5 | 12.0 | 4–10 | 4.00 | – | 4 | 1 | 4 |
| 020·2 | Three Planks | D5 | 8.0 | 5–12 | 5.03 | 14 | 5 | 1 | 4 |
| 020·3 | The Square | D5 | 30.0 | 7–16 | 23.23 | 9 | 8 | 1 | 5 |
| 020·4 | The Plug | D5 | 20.0 | 5–12 | 11.15 | – | 5 | 1 | 3 |
| 020·5 | The Bar | D5 | 32.0 | 8–18 | 19.93 | 8 | 10 | 1 | 5 |
<!-- generated:end overview -->

## Reference → ours (R/A mapping)

<!-- generated:begin mapping -->
#### 016·1 · Two Pockets

Why harder: In the reference the walk after the teleport is free; ours sends saw A out again, so the second crossing is a race too.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R16-1-1: saw A grows out of the left wall once Nib is a third of the way in, rolls after him at 270 pt/s, parks at x 745 and sinks the moment saw B rolls | SawA | RETAINED |
| R2 | R16-1-2: saw B pops up by the door, stands 0.8 s, rolls left at 214 pt/s down the whole corridor and parks by the left pocket | SawB | RETAINED |
| R3 | R16-1-3: a half saw grows out of the left wall when B parks; both vanish 0.85 s later | WallSaw | RETAINED |
| R4 | R16-1-4: ceiling teeth run along the corridor behind Nib at 450 pt/s; gone after the teleport | Teeth | RETAINED |
| R5 | R16-1-5: a block of concentric squares rises in front of the right pocket; touching it puts Nib back at the left pocket | Stamp | RETAINED |
| R6 | R16-1-6: the door jumps to the left pocket when Nib gets to it | Exit | RETAINED |
| R7 | R16-1-7: as Nib comes back the door slides 48 pt left and a pit opens where it stood | Exit, Pit | RETAINED |
| A1 | A16-1-1: 1.2 s after the teleport saw A comes again, parks, and sinks when the door jumps | SawA2 | ADDED |

#### 016·2 · One Slab

Why harder: In the reference the walk back after the shove is free; ours puts a second pusher in it, just before the gap that needs patience.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R16-2-1: the slab piece in front of the spawn falls away at Nib's first move; it comes back during the big shove | FirstMove, Drop, DropBack | RETAINED |
| R2 | R16-2-2: a block rises where Nib lands and shoves him back into that shaft; a second jump on landing clears it | Pusher | RETAINED |
| R3 | R16-2-3: a 96 pt block carries Nib back to the start at 430 pt/s while a gap opens and closes behind him; once per life | Shove, MidGap | RETAINED |
| R4 | R16-2-4: a 96 pt gap opens ahead; 0.4 s later its left lip drops and comes back 1.6 s after that | Gap, Lip | RETAINED |
| R5 | R16-2-5: 0.4 s after Nib reaches the lip a 96 pt pillar rises on the far side, then sinks | Pillar | RETAINED |
| R6 | R16-2-6: the end of the slab slides away with the door and leaves a 48 pt gap | DoorColumn, Exit | RETAINED |
| A1 | A16-2-1: on the walk back after the shove a second low pusher rises ahead of Nib | Pusher2 | ADDED |

#### 016·3 · Nine Dots

Why harder: The reference hides one bomb among the dots; ours puts a second one on the platform, where Nib already watches for the trapdoor.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R16-3-1: the first two dots are pickups and change nothing | Dot1, Dot2 | RETAINED |
| R2 | R16-3-2: the third dot looks the same and is a bomb | Dot3 | RETAINED |
| R3 | R16-3-3: the heli pad rises at 100 pt/s, bounces Nib all the way and stays at the top; a bounce while it nears the top reaches the ceiling spikes | HeliBlock, Heli | RETAINED |
| R4 | R16-3-4: a trapdoor opens in the platform as Nib reaches it | Trapdoor | RETAINED |
| R5 | R16-3-5: six more dots are solid, invisible stair cells | Stair1, Stair2, Stair2a, Stair3, Stair3a, Stair3b | RETAINED |
| R6 | R16-3-6: on the top step a stamp comes out of the ceiling and fills the only way on; touching it puts Nib under the platform | Stamp | RETAINED |
| R7 | R16-3-7: a second stamp then crosses the chasm at 158 pt/s; each touch puts Nib out one place further on, and the third one reaches the right ledge | Mover | RETAINED |
| A1 | A16-3-1: a fourth dot of the same look on the platform is a bomb too, just before the trapdoor | Dot4 | ADDED |

#### 016·4 · Both Sides

Why harder: The reference room and its five buttons; the spikes beside button 3 take away the walk back under the slab, so the way to button 4 needs two more flips.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R16-4-1: a jump flips gravity; Nib leaves through the top, comes in from the bottom and stands on the other side of the slab about 1 s later | Flip, @stage.wrap_room | RETAINED |
| R2 | R16-4-2: 0.55 s after the first input a half saw rolls out of the right block along the top at 230 pt/s and bounces end to end for good | FirstInput, Saw1 | RETAINED |
| R3 | R16-4-3: 1.1 s after the first input a second one does the same under the slab, from the left | Saw2 | RETAINED |
| R4 | R16-4-4: both saws grow for 17 s, until each one reaches through the slab | Saw1, Saw2 | RETAINED |
| R5 | R16-4-5: button 1, under the slab: the notch goes, the door niche opens behind the column and button 2 comes out on top | Btn1, Notch, Lid1, Btn2 | RETAINED |
| R6 | R16-4-6: button 2 raises the niche ceiling and brings button 3 under the far end | Lid2, Btn3 | RETAINED |
| R7 | R16-4-7: button 3 raises it again and brings button 4 on top, with spikes right of it | Lid3, Btn4, Spikes4 | RETAINED |
| R8 | R16-4-8: button 4 raises it again and brings button 5 under the slab, between two spike rows | Lid4, Btn5, Spikes5a, Spikes5b | RETAINED |
| R9 | R16-4-9: button 5 opens the niche to the sky: only a fall through the wrap reaches the door | Lid5 | RETAINED |
| A1 | A16-4-1: two spikes come out with button 3, just left of it: no walking on and off it under the slab | Spikes3 | ADDED |

#### 016·5 · The Long Way Back

Why harder: The reference finale with its six bumps and its devil; the saw gives the slow walk out a test of its own.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R16-5-1: each of six bumps slows Nib for good (244 → 180 → 115 → 90 → 62 → 61 → 47 pt/s); a jump does not avoid them | Bump1, Bump2, Bump3, Bump4, Bump5, Bump6, Tire1, Tire2, Tire3, Tire4, Tire5, Tire6, Phys | RETAINED |
| R2 | R16-5-2: 180 pt before the door it runs off the right edge, comes in at the left one and stops left of the spawn; the bumps vanish | Exit | RETAINED |
| R3 | R16-5-3: the devil, one giant turning toothed disc, then sweeps the room from the right at 116 pt/s | Devil | RETAINED |
| R4 | R16-5-4: when Nib is back near the start the door comes to meet him at 130 pt/s | Exit | RETAINED |
| A1 | A16-5-1 (changed): the fourth bump also sends a half saw along the floor from the right; a tired Nib must hop it | Roller | ADDED |

#### 017·1 · The Follower

Why harder: The reference has one follower; the second one, half a second late, waits where Nib has just been.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R17-1-1: a ball tracks Nib's x on a bar under the ceiling; once the bar is gone it drops on a Nib who stands still | Follower | RETAINED |
| R2 | R17-1-2: button 1 thins the bar out over 6 s; button 2 comes out of the right wall and slides 94 pt left | Btn1, Bar, Btn2 | RETAINED |
| R3 | R17-1-3: button 2 sends the door in from the left wall at 270 pt/s | Exit | RETAINED |
| A1 | A17-1-1: button 2 also brings a second ball down from above; it follows Nib 0.5 s late | Second | ADDED |

#### 017·2 · Wrecking Ball

Why harder: The reference run under the ball ends on an empty floor; ours ends with one spike to jump.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R17-2-1: a giant ball falls from above the room when Nib is a quarter of the way across, lands 1.37 s later and bounces there for ever, every 2.14 s | Giant | RETAINED |
| A1 | A17-2-1: a spike pops out of the floor just past the ball, 40 pt ahead of Nib | Pop | ADDED |

#### 017·3 · Pistons

Why harder: The reference crossing has one pit, after the balls; ours adds one between them, so a jump has to fit the clock.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R17-3-1: seven balls fall and bounce on a 3.005 s clock, in two groups half a period apart; each one is low enough to hit Nib for about 0.15 s | Piston1, Piston2, Piston3, Piston4, Piston5, Piston6, Piston7 | RETAINED |
| R2 | R17-3-2: a floor tile slides open right after the last column when Nib is 24 pt before it | Pit | RETAINED |
| A1 | A17-3-1: a second tile does the same under column 2, inside the row | TileB1 | ADDED |

#### 017·4 · Three Bouncers

Why harder: The reference dash has two spikes to jump; ours has three, in the same dash, between the same balls.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R17-4-1: three balls bounce across the room at 107 pt/s and off its walls, through each other; only the alcove at the spawn is too low for them | Ball1, Ball2, Ball3 | RETAINED |
| R2 | R17-4-2: two spikes pop as Nib gets a quarter of the way: one behind him, one ahead | PopBack, PopAhead | RETAINED |
| R3 | R17-4-3: half way the door jumps up and bounces round the room like the balls; it can be caught at any landing | DoorBall, Exit | RETAINED |
| R4 | R17-4-4: a spike stood under the door | PopDoor | RETAINED |
| A1 | A17-4-1: the door's launch also pops a third spike on the way | PopA | ADDED |

#### 017·5 · Stepping Balls

Why harder: In the reference the last hop may land anywhere on the far ledge; ours must be a full one.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R17-5-1: five balls bounce over the gap on a 3.07 s clock, neighbours in opposite phase; their tops and sides are solid and carry Nib | A1, B1, A2, B2, A3 | RETAINED |
| R2 | The gap has a floor of spikes; the open sides of the room kill | Floor, @stage.open_sides | RETAINED |
| A1 | A17-5-1: the front 48 pt of the far ledge fall away as soon as Nib lands on them | Lip | ADDED |

#### 018·1 · Two Plugs

Why harder: The reference lets Nib wait before the first pit and walk to the door; ours makes both stops short ones, crushes a half push under pillar 2 and opens the floor before the door.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R18-1-1: the foot of pillar 1 slides with Nib, falls into the first pit and settles against its far side: 48 pt stay open | Foot1, Pit1 | RETAINED |
| R2 | R18-1-2: pillar 2 and the second pit do the same | Foot2, Pit2 | RETAINED |
| R3 | R18-1-3: the floor before pit 2 sinks onto teeth 0.1 s after Nib stops on it | Sink2, Sink2Teeth | RETAINED |
| A1 | A18-1-1: the floor before pit 1 sinks too, a little later | Sink1, Sink1Teeth | ADDED |
| A2 | A18-1-2: the top of pillar 2 comes down 0.55 s after its foot is first pushed; a Nib who lets go under it is crushed | Top2 | ADDED |
| A3 | A18-1-3: the last floor tile before the door slides open when Nib's right edge is 40 pt before it | DoorPit | ADDED |

#### 018·2 · Push Back

Why harder: The reference ends with a plain hop onto the pillar; ours must clear a stopper from a sliding bump.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R18-2-1: pushed the first time, the bump meets a stopper that shoves it and Nib back, while a slot opens behind him for about a second | Bump, Stopper, Slot | RETAINED |
| R2 | R18-2-2: on top of the bump Nib rides the shove safely | Bump | RETAINED |
| R3 | R18-2-3: on the second push a block rises behind Nib and runs right at 300 pt/s | Chaser | RETAINED |
| A1 | A18-2-1: as Nib lands on the overhanging bump, a 36 pt stopper rises on the edge of the door pillar | PillarStop | ADDED |

#### 018·3 · Loose Stairs

Why harder: The reference gives time on the stub; ours lets it fall after 0.5 s and takes the bar with it, so the last two hops are one move.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R18-3-1: loose pieces slide on when pushed and stop against the next piece | Step, Tier, Slab, Crown | RETAINED |
| R2 | R18-3-2: 0.15 s after Nib reaches the top platform every loose piece shrinks from both ends, 15 pt/s each | Top, Step, Tier, Slab, Crown, Bar | RETAINED |
| R3 | R18-3-3: so does the bar over the last gap; it rests on a stub and falls once it no longer reaches it | Bar | RETAINED |
| A1 | A18-3-1 (changed): the stub gives way 0.5 s after Nib lands on it, and the bar that rests on it falls with it | Stub | ADDED |

#### 018·4 · Islands

Why harder: In the reference the last island nearly touches the ledge; ours pulls that edge back under a sinking island.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R18-4-1: the nubs slide with Nib and fall through the gaps to the floor | Nub1, Nub2, Nub3 | RETAINED |
| R2 | R18-4-2: when Nib drops below the platforms the whole floor turns to spikes and each stub widens into an island | Drop, Nub1, Nub2, Nub3 | RETAINED |
| R3 | R18-4-3: the door runs off to the right ledge when Nib comes near the left one | Exit | RETAINED |
| R4 | R18-4-4: 1.5 s later the left ledge slides into its wall | LedgeL | RETAINED |
| R5 | R18-4-5: the islands sink at 13 pt/s from 4 s after the drop | Nub1, Nub2, Nub3 | RETAINED |
| A1 | A18-4-1: as Nib lands on island 3 the front of the right ledge slides away: the last step is a jump | LedgeR | ADDED |

#### 018·5 · Zigzag

Why harder: The second descent of the reference is a race down a known path; ours puts a saw where a late turn ends.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R18-5-1: a block runs ahead of Nib and drops from shelf to shelf | Runner | RETAINED |
| R2 | R18-5-2: a wall of saws comes from the left through everything at 28 pt/s; at Nib's first move after the stamp it grows and speeds up to 83 pt/s | FirstInput, Again, Wall1, Wall2, Wall3, Wall4, Wall5 | RETAINED |
| R3 | R18-5-3: no room to jump in the corridor: the pit can only be crossed on the block | Pit, Runner | RETAINED |
| R4 | R18-5-4: a stamp rises in front of the door and puts Nib back at the start, once | Stamp | RETAINED |
| A1 | A18-5-1 (changed): after the stamp a small saw patrols the dead end of shelf 3: a late turn there kills | ShelfSaw | ADDED |

#### 019·1 · Filler

Why harder: The reference lets Nib watch the wall come down from the foot of the shaft; ours sends him on towards it.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R19-1-1: the upper pit fills from below within 1.1 s of the start | FirstInput, Filler, UpperPit | RETAINED |
| R2 | R19-1-2: as Nib reaches it the filler rises 48 pt with him, then slides right and leaves the pit open | Filler | RETAINED |
| R3 | R19-1-3: a piece of the wall between the corridors comes down through the lower one and fills its pit | Mid, LowerPit | RETAINED |
| R4 | R19-1-4: that filler sinks under Nib; only a full run gets across | Mid | RETAINED |
| A1 | A19-1-1: the floor under the left shaft sinks 0.8 s after Nib lands on it | Landing, ShaftPit | ADDED |

#### 019·2 · Going Up

Why harder: In the reference one step back from piece 4 is safe; ours makes the first place you step back to leave as well.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R19-2-1: piece 1 rises out of the screen once Nib is over it and leaves a hole | Piece1 | RETAINED |
| R2 | R19-2-2: piece 2 rises with a faster stopper beside it that keeps Nib on it | Piece2, Stopper | RETAINED |
| R3 | R19-2-3: piece 3 rises without a stopper and can be run across | Piece3 | RETAINED |
| R4 | R19-2-4: piece 4 opens its own shaft in the ceiling; the wall on the door's side holds Nib back | Piece4, Roof4 | RETAINED |
| R5 | R19-2-5: then a block slides in from under the door and refills the floor | Refill | RETAINED |
| A1 | A19-2-1 (changed): once piece 4 has gone off, the strip behind it also lifts whoever stands on it | Strip, RoofStrip | ADDED |

#### 019·3 · Bait

Why harder: One bait per gap is a rule the player can learn; ours asks for one, two, one and none.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R19-3-1: a column rises at the far edge when Nib is in the air over gap 4 | Col4 | RETAINED |
| R2 | R19-3-2: only once: jump, steer back, then jump for real | Col4 | RETAINED |
| R3 | R19-3-3: the same at gap 3 | Col3 | RETAINED |
| R4 | R19-3-4: the bait at gap 2 also sends a pusher along the platform behind Nib | Col2, Pusher | RETAINED |
| R5 | R19-3-5: no column at gap 1: the edge behind Nib drops as he jumps | Edge | RETAINED |
| A1 | A19-3-1: the column at gap 3 rises a second time, for the second jump | Col3 | ADDED |

#### 019·4 · Five Shafts

Why harder: In the reference both lifts are a rest; ours makes the second one a place to leave at once.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R19-4-1: buttons 1 and 3 raise the door 48 pt each, then their floor lifts Nib back up | Btn1, Lift1, Btn3, Lift3, Exit | RETAINED |
| R2 | R19-4-2: the floor of shaft 2 falls away while Nib falls | Trapdoor, Btn2 | RETAINED |
| R3 | R19-4-3: in shaft 4 nothing happens, then a saw comes down | Btn4, ShaftSaw | RETAINED |
| R4 | R19-4-4: the big button brings the door to the corridor and takes the teeth away | Btn5, Exit, TeethL, TeethR | RETAINED |
| R5 | R19-4-5: the last lift does not stop: the ceiling opens and it carries Nib out | Lift5, Roof5 | RETAINED |
| A1 | A19-4-1: 0.6 s after lift 3 arrives a saw drops through the corridor there and goes back up | DropSaw | ADDED |

#### 019·5 · The Slow Lift

Why harder: The reference starts with a free walk; ours starts with a saw that never lets Nib rest before the lift.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R19-5-1: the floor under the left shaft rises slowly (43 pt/s) to the top corridor | Lift | RETAINED |
| R2 | R19-5-2: 4.5 s later a saw comes down the left wall and is gone at the lift | WallSaw | RETAINED |
| R3 | R19-5-3: teeth pop out of both shaft walls as the lift gets near; mid-shaft is safe | TeethL, TeethR | RETAINED |
| R4 | R19-5-4: the block in the right shaft sinks (44 pt/s) once Nib steps on it | Sink | RETAINED |
| R5 | R19-5-5: a saw comes up the shaft, right through the block | RiserSaw | RETAINED |
| R6 | R19-5-6: a niche opens on the left and closes too early, one on the right opens in time | NicheL, NicheR | RETAINED |
| A1 | A19-5-1: at Nib's first input a half saw grows out of the left wall and rolls along the low corridor | FirstInput, Roller | ADDED |

#### 020·1 · The Lid

Why harder: In the reference any place near the left side is safe to wait; ours punishes the obvious one.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R20-1-1: the whole left wall falls over the room at 24.5 °/s once Nib is 388 pt across | Lid | RETAINED |
| R2 | R20-1-2: the door on the right is fake | FakeDoor | RETAINED |
| R3 | R20-1-3: the real door stands inside the wall's foot, free from 2.6 s after the start until the lid closes | @exit, Lid | RETAINED |
| R4 | R20-1-4: the closing wall crushes Nib, at the right side first, at the door last | Lid | RETAINED |
| A1 | A20-1-1: the floor in front of the real door sinks 48 pt 0.4 s after Nib steps on it: only a straight walk gets across | Step | ADDED |

#### 020·2 · Three Planks

Why harder: The reference ledge can just be reached from plank 3; ours pulls its edge back, so only a high, early jump lands.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R20-2-1: no wall on the left: walking out of the room kills | @stage.open_sides | RETAINED |
| R2 | R20-2-2: plank 1 turns left at 10.4 °/s and never stops | Plank1 | RETAINED |
| R3 | R20-2-3: plank 2 turns right at 11.9 °/s and never stops | Plank2 | RETAINED |
| R4 | R20-2-4: plank 3 lifts first, then flips the other way as soon as Nib is past its middle | Plank3 | RETAINED |
| R5 | R20-2-5: the gaps that open between the planks lead out of the room | @terrain | RETAINED |
| A1 | A20-2-1: as Nib jumps off plank 3 the first 32 pt of the ledge slide away | Lip | ADDED |

#### 020·3 · The Square

Why harder: After the long ride the reference lets Nib walk home; ours puts one more jump on the stub.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R20-3-1: the plank tilts up to 33° once Nib steps on it | Plank | RETAINED |
| R2 | R20-3-2: 1.5 s later it slides out of the room: no way back | Plank | RETAINED |
| R3 | R20-3-3: the square starts to turn when Nib crosses its middle | Square | RETAINED |
| R4 | R20-3-4: it rocks, every swing faster and wider | Square | RETAINED |
| R5 | R20-3-5: after 11 s it spins for good at 54.5 °/s | Square | RETAINED |
| R6 | R20-3-6: a stub grows out of the right ledge at 16 pt/s from the first swing back | Stub | RETAINED |
| R7 | R20-3-7: no wall on the left | @stage.open_sides | RETAINED |
| R8 | R20-3-8: nothing below | @terrain | RETAINED |
| A1 | A20-3-1: two spikes pop out of the stub as Nib lands on it | StubSpikes | ADDED |

#### 020·4 · The Plug

Why harder: The reference ends with a free walk; ours ends at a door whose niche slams shut on a Nib who walks in late.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R20-4-1: the right floor flips when Nib reaches its far end | PanelR | RETAINED |
| R2 | R20-4-2: the pillar can only be pushed left; over the gap it stops, then drops and plugs it | Pillar | RETAINED |
| R3 | R20-4-3: the left floor flips at its far end: the way down | PanelL | RETAINED |
| R4 | R20-4-4: in the lower corridor the floor under the plug slides away and the plug falls into the hole | Hatch, Pillar | RETAINED |
| R5 | R20-4-5: the lower floor flips too as the plug falls | PanelB | RETAINED |
| A1 | A20-4-1: once the plug sits, the door's niche slams shut in 0.1 s on a 2.2 s cycle (open 0.8 s) and crushes a Nib under it | Niche | ADDED |

#### 020·5 · The Bar

Why harder: The reference's first ride is a rest; ours sends its last trick along the bar at once.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R20-5-1: the bar tips 29° and slides right at 237 pt/s with Nib on it | Bar | RETAINED |
| R2 | R20-5-2: a jump keeps none of the bar's speed | @stage.air_keeps_platform_speed | RETAINED |
| R3 | R20-5-3: cog pegs kill | PegTR, PegMid, PegBL, PegBR, PegTop, PegTL | RETAINED |
| R4 | R20-5-4: at the right the bar stops, swings up, holds 1.4 s | Bar | RETAINED |
| R5 | R20-5-5: below there is nothing | @stage.open_sides | RETAINED |
| R6 | R20-5-6: it lowers to the top row and slides left at 80 pt/s | Bar | RETAINED |
| R7 | R20-5-7: the bar carries Nib into the top right peg | PegTR | RETAINED |
| R8 | R20-5-8: the top middle peg comes along the bar towards Nib, waits, then runs on to the left | PegTop | RETAINED |
| R9 | R20-5-9: the top left peg grows to a big saw and is gone | PegTL | RETAINED |
| R10 | R20-5-10: the door is reached only from the end of the bar's way | @exit | RETAINED |
| A1 | A20-5-1: 2 s into the slide a peg comes up at the bar's left end and runs along it at Nib | Rider | ADDED |
<!-- generated:end mapping -->

## Solutions and wrong routes

<!-- generated:begin routes -->
#### 016·1 · Two Pockets

Solution: `to 866 · dir 0 · wait 46 · dir l · to 166 · dir 0 · wait 210 · dir r · to 1000 · wait 70 · to 1138 · dir l · to 172 · jump 30 · to 76 · clear 60`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk straight to the door | SawA, SawB |
| wait in the corridor | SawB |
| stop after the teleport | Stamp, SawA2 |
| walk to the door's new place | Exit, Pit |

#### 016·2 · One Slab

Solution: `dir r · jump 30 · grounded · jump 30 · grounded · wait 220 · to 566 · jump 30 · grounded · to 757 · dir 0 · wait 125 · to 840 · dir 0 · wait 80 · to 858 · jump 30 · grounded · to 1114 · jump 30 · clear 120`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk on at the start | Drop |
| jump the hole and walk on | Pusher |
| walk into the gap | Gap |
| wait on the lip | Gap, Lip |
| jump as soon as you reach the lip | Gap, Pillar |
| walk into the door | DoorColumn |

#### 016·3 · Nine Dots

Solution: `to 262 · jump 19 · dir 0 · launched · wait 110 · launched · dir r · to 440 · dir 0 · grounded · to 468 · jump 30 · grounded · to 608 · jump 30 · grounded · wait 20 · jump 30 · grounded · wait 8 · jump 30 · grounded · wait 8 · jump 30 · grounded · wait 8 · dir r · wait 25 · dir 0 · wait 98 · dir r · wait 14 · dir 0 · wait 40 · dir r · wait 100 · clear 160`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk into the third dot | – |
| ride the pad to the top | HeliBlock, Heli |
| walk into the fourth dot | Heli |
| walk over the trapdoor | Trapdoor |
| fall without steering after the stamp | Stamp, Mover |
| hold right after the stamp | Stamp, Mover |

#### 016·4 · Both Sides

Solution: `jump 2 · grounded · dir r · to 543 · jump 2 · grounded · dir l · to 430 · dir r · to 1100 · wait 12 · dir 0 · jump 2 · grounded · dir l · jump 2 · grounded · to 620 · dir 0 · jump 2 · grounded · dir l · to 550 · jump 2 · to 311 · dir 0 · grounded · wait 4 · jump 2 · wait 8 · dir r · to 481 · dir 0 · grounded · jump 2 · dir r · grounded · dir l · to 615 · dir 0 · jump 2 · grounded · wait 4 · dir r · jump 2 · grounded · to 1100 · wait 12 · dir 0 · jump 2 · grounded · wait 18 · jump 2 · grounded · wait 4 · jump 2 · grounded · dir r · to 1222 · dir 0 · jump 2 · clear 160`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| wait on top | Saw1 |
| run right and jump the saw | Saw1 |
| wait under the slab | Saw2 |
| walk left from button 3 | Btn3, Spikes3 |
| flip right from button 4 at once | Btn4, Spikes5a |
| run for the door behind the top saw | Btn5, Lid5 |

#### 016·5 · The Long Way Back

Solution: `dir r · to 834 · jump 30 · to 994 · dir l · clear 1400`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk on without hopping the saw | Bump4, Roller |
| walk on after the door | Exit |
| stand and watch the door go | Exit, Devil |
| press the sixth bump before turning back | Bump6, Devil |
| walk off the left edge | – |

#### 017·1 · The Follower

Solution: `dir l · to 216 · dir r · to 1080 · dir l · clear 300`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| wait in the left corner | Btn1, Bar, Follower |
| rest on button 2 | Btn2, Second |
| stop on the way to the door | Btn2, Follower |

#### 017·2 · Wrecking Ball

Solution: `dir r · to 384 · dir 0 · wait 84 · dir r · to 912 · jump 30 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk straight to the door | Giant |
| run right after the fall, do not jump | Giant, Pop |
| start too late | Giant |

#### 017·3 · Pistons

Solution: `wait 38 · dir r · to 400 · jump 30 · to 640 · dir 0 · wait 18 · dir r · to 814 · jump 30 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk straight through | – |
| walk onto the first tile | TileB1 |
| walk onto the last tile | TileB1, Pit |
| run through without the stop | – |

#### 017·4 · Three Bouncers

Solution: `wait 56 · dir r · to 560 · jump 30 · to 755 · jump 30 · to 940 · jump 30 · to 1185 · dir 0 · clear 300`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| run from the start | PopAhead |
| jump the first spike and run on | DoorBall, PopA |
| run on to where the door stood | DoorBall, PopDoor |
| leave the alcove under a ball | – |

#### 017·5 · Stepping Balls

Solution: `dir r · to 316 · dir 0 · wait 20 · dir r · jump 20 · dir 0 · grounded · wait 80 · dir r · jump 27 · dir 0 · wait 65 · dir r · jump 27 · dir 0 · wait 65 · dir r · jump 27 · dir 0 · wait 65 · dir r · jump 27 · dir 0 · wait 65 · dir r · jump 30 · clear 160`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk off the ledge | – |
| jump off the ledge at once | – |
| a short last hop | Lip |
| stay on the first ball and walk off | – |

#### 018·1 · Two Plugs

Solution: `dir r · to 412 · dir 0 · wait 24 · dir r · jump 30 · grounded · to 843 · dir 0 · wait 18 · dir r · jump 30 · grounded · to 1010 · jump 30 · clear 120`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| keep pushing | Foot1 |
| rest before the first hop | Foot1, Sink1 |
| rest before the second hop | Foot2, Sink2 |
| let go of the second foot early | Foot2, Top2 |
| walk to the door | DoorPit |

#### 018·2 · Push Back

Solution: `dir r · to 424 · jump 30 · grounded · dir 0 · wait 50 · dir l · to 390 · dir 0 · wait 60 · dir r · to 875 · jump 30 · grounded · to 1022 · jump 30 · clear 120`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| keep pushing | Stopper, Slot |
| push the bump over the edge | Chaser |
| jump from the bump too early | PillarStop |
| leave the bump where it is | – |

#### 018·3 · Loose Stairs

Solution: `dir l · to 1125 · dir 0 · wait 30 · dir l · jump 20 · grounded · to 896 · dir 0 · wait 12 · dir l · jump 30 · grounded · dir 0 · wait 10 · dir r · to 852 · jump 30 · grounded · to 985 · dir 0 · wait 40 · dir r · jump 30 · grounded · to 1180 · jump 30 · grounded · dir 0 · wait 10 · dir l · jump 30 · grounded · to 1040 · dir 0 · wait 30 · dir l · jump 30 · grounded · wait 14 · jump 30 · grounded · jump 30 · grounded · to 660 · jump 30 · to 430 · dir 0 · grounded · wait 8 · jump 7 · dir l · grounded · jump 30 · clear 160`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| fall from the top straight at the door | Top |
| rest on the stub | Stub |
| run off the stub | Top |

#### 018·4 · Islands

Solution: `dir r · to 414 · dir 0 · wait 40 · dir r · jump 30 · grounded · to 654 · dir 0 · wait 40 · dir r · jump 30 · grounded · to 894 · dir 0 · wait 40 · dir l · to 702 · dir 0 · grounded · dir l · to 620 · jump 30 · grounded · to 432 · dir r · wait 1 · to 535 · jump 30 · grounded · to 775 · jump 30 · grounded · to 1020 · jump 30 · clear 120`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| drop without stubs | Drop, Exit, LedgeL |
| wait on an island | Drop |
| walk the last step | Drop, LedgeR |

#### 018·5 · Zigzag

Solution: `dir l · to 930 · dir r · to 1170 · dir l · to 930 · dir r · to 1230 · dir l · to 790 · dir r · to 1090 · wait 60 · dir l · to 930 · dir r · to 1170 · dir l · to 930 · dir r · to 1170 · dir l · to 790 · dir r · clear 260`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| stand still after the first step | FirstInput |
| turn late on shelf 3 the second time | Stamp, ShelfSaw |

#### 019·1 · Filler

Solution: `dir l · to 250 · dir r · clear 400`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| wait where the shaft ends | Filler, Landing |
| turn back for the corridor above | Filler |
| watch the wall come down from the landing | Landing |
| stop on the second filler | Mid |

#### 019·2 · Going Up

Solution: `dir r · to 262 · jump 30 · grounded · to 438 · dir l · to 380 · dir 0 · wait 84 · dir r · to 426 · jump 30 · to 940 · dir l · to 850 · dir 0 · wait 170 · dir r · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| keep running | Piece1, Piece2, Stopper |
| run onto piece 4 | Piece2, Piece3, Piece4 |
| step back only a little from piece 4 | Piece4, Strip |

#### 019·3 · Bait

Solution: `dir l · to 1024 · jump 8 · dir r · grounded · dir 0 · wait 45 · dir r · to 1060 · dir l · to 1020 · jump 30 · grounded · dir l · to 784 · jump 8 · dir r · grounded · dir 0 · wait 45 · dir r · to 820 · dir l · to 784 · jump 8 · dir r · grounded · dir 0 · wait 45 · dir r · to 820 · dir l · to 780 · jump 30 · grounded · dir l · to 544 · jump 8 · dir r · grounded · dir 0 · dir l · to 540 · jump 30 · grounded · to 300 · jump 30 · clear 160`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| jump straight | Col4 |
| bait gap 3 only once | Col4, Col3 |
| rest after the bait at gap 2 | Col2, Pusher |
| bait gap 1 as well | Edge |

#### 019·4 · Five Shafts

Solution: `dir r · to 264 · dir 0 · wait 240 · dir r · to 418 · jump 30 · to 648 · dir 0 · wait 235 · dir r · to 800 · jump 30 · to 1032 · dir 0 · wait 100 · dir r · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| drop into shaft 2 | Btn1, Lift1, Trapdoor |
| rest on lift 3 | Btn3, Lift3, DropSaw |
| drop into shaft 4 | Btn4, ShaftSaw |
| ride lift 5 to the top | Btn5, Lift5, Roof5 |
| jump over every shaft | – |

#### 019·5 · The Slow Lift

Solution: `dir r · to 470 · dir 0 · wait 662 · dir r · to 800 · dir 0 · wait 270 · dir r · jump 30 · wait 30 · dir 0 · wait 130 · dir l · to 850 · dir r · clear 360`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| dawdle in the corridor | FirstInput, Roller |
| ride against the left wall | Lift, WallSaw |
| ride against the right wall | Lift, TeethR |
| ride the block all the way | Sink, RiserSaw |
| hide in the left niche | Sink, NicheL, RiserSaw |

#### 020·1 · The Lid

Solution: `dir r · to 400 · dir l · to 160 · dir 0 · wait 105 · dir l · clear 120`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| go for the door on the right | Lid |
| stay in the middle | Lid |
| walk after the wall's foot | Lid, Step |
| wait right in front of the door | Lid, Step |

#### 020·2 · Three Planks

Solution: `dir r · to 440 · jump 30 · to 746 · jump 30 · grounded · to 1105 · jump 30 · clear 120`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk out on the left | – |
| rest on the first plank | Plank1 |
| never jump | Plank1 |
| jump off the last plank too late | Plank3 |

#### 020·3 · The Square

Solution: `dir r · to 420 · jump 30 · grounded · stay 648 1040 · dir r · to 780 · jump 30 · grounded · to 1002 · jump 30 · clear 120`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk out on the left | – |
| run on over the square | Plank, Square |
| stand still on the square | Plank, Square |
| jump before the stub is long enough | Plank, Square |
| walk along the stub | Plank, Square, StubSpikes |

#### 020·4 · The Plug

Solution: `dir l · wait 130 · dir l · to 100 · grounded · dir r · to 232 · dir 0 · wait 5 · dir l · to 90 · dir r · to 600 · dir 0 · wait 40 · dir r · clear 300`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| go to the right end | PanelR |
| run on in the lower corridor | PanelL, Hatch, PanelB |
| run straight into the door | Niche |

#### 020·5 · The Bar

Solution: `dir r · to 160 · dir 0 · wait 252 · jump 30 · grounded · wait 250 · dir l · jump 30 · grounded · dir r · to 900 · dir 0 · wait 80 · dir r · to 890 · dir 0 · wait 50 · dir l · to 800 · jump 30 · grounded · dir 0 · wait 60 · dir l · to 585 · dir 0 · wait 300 · dir l · to 190 · jump 30 · clear 90`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| stand still on the bar | Bar, Rider |
| jump in place early | Bar |
| run off the right end | Bar |
| do not jump the top right peg | Bar, Rider |
| walk into the top middle peg | Bar, PegTop |
<!-- generated:end routes -->

## Evidence (tests, device, validator)

<!-- generated:begin evidence -->
Test run: `tests/output/scope_batch.json` · 2026-12-19T13:39:47 · Godot 4.7.2-stable (official) · 515 tests · 15809 checks · 0 failed · 1 skipped · 501.9 s · scope batch

Device replay (state-based, `qa_app.py play`): 25/25 stages cleared first try, 0 time stretch, avg FPS 57.7–59.7 (device_play_1-20.json, device_play_16_s5-5.json, device_play_17_s2-2.json, device_play_18_s2-2.json, device_play_20_s4-4.json)

Validator: 0 errors · 0 warnings · 7 info (report-only)

| Stage | Code | Severity | Message |
|---|---|---|---|
| l016_s04 | EXIT_UNREACHABLE | info | no static jump path to exit (1224.0, 336.0); dynamic: bot-verified (Flip, wrap_room: suite 19 plays the solution) |
| l017_s05 | EXIT_UNREACHABLE | info | no static jump path to exit (1080.0, 240.0); dynamic: bot-verified (A1, B1, A2, B2, A3: suite 19 plays the solution) |
| l018_s01 | EXIT_UNREACHABLE | info | no static jump path to exit (1176.0, 336.0); dynamic: bot-verified (Foot1, Foot2: suite 19 plays the solution) |
| l018_s03 | EXIT_UNREACHABLE | info | no static jump path to exit (120.0, 528.0); dynamic: bot-verified (Step, Tier, Slab, Crown, Bar: suite 19 plays the solution) |
| l020_s01 | EXIT_UNREACHABLE | info | no static jump path to exit (48.0, 480.0); dynamic: bot-verified (Lid: suite 19 plays the solution) |
| l020_s03 | EXIT_UNREACHABLE | info | no static jump path to exit (1176.0, 385.0); dynamic: bot-verified (Plank, Square: suite 19 plays the solution) |
| l020_s05 | EXIT_UNREACHABLE | info | no static jump path to exit (72.0, 240.0); dynamic: bot-verified (Bar: suite 19 plays the solution) |
<!-- generated:end evidence -->

## Feasibility probes (report only)

<!-- generated:begin feasibility -->
Report only (`tools/levels/feasibility_probe.gd`): after each step where Nib stands, *pause* = stop 2 s and finish the script, *run* = hold toward the exit. stuck = the scripted rest no longer clears (a timed-script desync or a softlock: a human checks which); blocked = alive at a wall (informational); bypass = a run-on clears while the skipped steps still held a jump / wait / aim.

| Stage | Probes | Pause: cleared / died / stuck | Run: died / blocked / cleared | Findings |
|---|---|---|---|---|
| 016·1 | 6 | 4 / 2 / 0 | 4 / 2 / 0 | – |
| 016·2 | 10 | 7 / 2 / 1 | 9 / 1 / 0 | pause-stuck after step 18 'to 1114' |
| 016·3 | 10 | 3 / 3 / 4 | 7 / 3 / 0 | pause-stuck after step 0 'to 262', 15 'grounded', 18 'grounded', 21 'grounded' |
| 016·4 | 22 | 4 / 18 / 0 | 21 / 1 / 0 | – |
| 016·5 | 2 | 1 / 1 / 0 | 2 / 0 / 0 | – |
| 017·1 | 1 | 1 / 0 / 0 | 0 / 1 / 0 | – |
| 017·2 | 3 | 2 / 1 / 0 | 3 / 0 / 0 | – |
| 017·3 | 2 | 1 / 1 / 0 | 2 / 0 / 0 | – |
| 017·4 | 2 | 0 / 2 / 0 | 2 / 0 / 0 | – |
| 017·5 | 3 | 0 / 3 / 0 | 3 / 0 / 0 | – |
| 018·1 | 4 | 2 / 2 / 0 | 4 / 0 / 0 | – |
| 018·2 | 7 | 4 / 2 / 1 | 7 / 0 / 0 | pause-stuck after step 14 'to 1022' |
| 018·3 | 20 | 11 / 7 / 2 | 13 / 5 / 2 | pause-stuck after step 16 'to 852', 38 'grounded'<br>BYPASS run-on after step 52 'grounded' clears; skipped: jump 30<br>BYPASS run-on after step 53 'to 290' clears; skipped: jump 30 |
| 018·4 | 16 | 12 / 4 / 0 | 16 / 0 / 0 | – |
| 018·5 | 7 | 7 / 0 / 0 | 1 / 6 / 0 | – |
| 019·1 | 3 | 2 / 1 / 0 | 3 / 0 / 0 | – |
| 019·2 | 6 | 4 / 2 / 0 | 6 / 0 / 0 | – |
| 019·3 | 19 | 10 / 9 / 0 | 19 / 0 / 0 | – |
| 019·4 | 3 | 2 / 1 / 0 | 3 / 0 / 0 | – |
| 019·5 | 3 | 2 / 1 / 0 | 2 / 1 / 0 | – |
| 020·1 | 3 | 1 / 2 / 0 | 2 / 1 / 0 | – |
| 020·2 | 4 | 2 / 2 / 0 | 4 / 0 / 0 | – |
| 020·3 | 6 | 3 / 2 / 1 | 6 / 0 / 0 | pause-stuck after step 9 'to 1002' |
| 020·4 | 4 | 4 / 0 / 0 | 3 / 1 / 0 | – |
| 020·5 | 10 | 2 / 7 / 1 | 10 / 0 / 0 | pause-stuck after step 29 'to 190' |
<!-- generated:end feasibility -->

## Decisions (hand-written)

<!-- Owner decisions and their dates; design reasoning the spec "decisions" lines do not carry. -->

- 2026-12-18: Phase 4.4 opened by the owner on `feat/world-01-batch-04` from `main` `db75614` (tag `phase-4.3-complete`).
- 2026-12-18: owner: Claude drives the bot and plays the reference itself (no Skip Stage), works on without asking
  after each stage; video stays local; no gameplay before the gates; no merge to `main`.
- 2026-12-18: owner played reference L20 (offered after Claude's S1 incident); Claude recorded passively.
- 2026-12-18: Research Gate report submitted ([BATCH_04_RESEARCH_REPORT.md](BATCH_04_RESEARCH_REPORT.md)), decisions
  D1–D7 (§9).
- 2026-12-18: **owner's decisions on D1–D7**:
  - D1: Level 016 = the Part 1 boss door, 017–020 = Part 2 doors 1–4.
  - D2: Research Gate approved **conditionally**: classify the 69 UNKNOWNs, verify the important ones from the existing
    video, defer the rest with the reason written down ([research/batch04_unknown_triage.md](research/batch04_unknown_triage.md)).
    An UNKNOWN the video cannot settle is recorded and does not stop other work.
  - D3: build the three new engine components.
  - D4: the bomb keeps the look of the pickups, as in the reference.
  - D5: killing screen edges stay where the reference has them.
  - D6: provisional tiers L016 and L020 = D5, L017–L019 = D4–D5; final after the Manual QA.
  - D7: the list of added traps is approved as design input (the number may change if quality needs it).
- 2026-12-18: the owner allows the whole Design Gate work for L016–L020 without a stop per level. Gate G14 is **not**
  self-approved; no merge to `main`; Level 021 is not started.

- 2026-12-18: all 25 stages specced and playable; board 71 drawn; changes from the reference and from the approved
  A-list are waiting for the owner: report §2. Engine fix: a `BallBody` enters the scene at its own place (017·2 pushed
  Nib 60 pt aside at the first load).

## Handoff (hand-written)

<!-- Branch, last commit, what is next, what waits for the owner (Cmd+S, gates). -->

See [HANDOFF_BATCH_04.md](HANDOFF_BATCH_04.md).
