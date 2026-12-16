# Batch 03 · Levels 011–015

One file per batch (Phase 4.2.1). Sections between `generated` markers are written by
`python3 tools/levels/batch_report.py <A-B> --doc docs/BATCH_03.md`: never edit them by hand. Edit the
spec (`tools/levels/batch*/lNNN.py`) or rerun the tests, then regenerate. `--check` fails when the
doc no longer matches the spec and the latest runs.

Rules live in one place and are linked, not repeated: [CLAUDE.md](../CLAUDE.md) (no cloud storage, git),
[LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md) (Reference-first, VTC, gates),
[templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

## Research notes (hand-written)

Method (owner, 2026-12-16): the owner plays the reference game on the OPPO, Claude records passively (no input)
and analyses the video. L11 S1 cleared by Claude; L11 S2–S5, all of L12, L13 S1/S3/S5, all of L14 and all of
L15 cleared by the owner. Capture inventory, L14/L15 stage timeline and how to move the video between machines:
[research/batch03_captures.md](research/batch03_captures.md); tools: [tools/research/](../tools/research/README.md).
- Measured notes (authoritative): [research/batch03_l11_measured.md](research/batch03_l11_measured.md),
  [research/batch03_l12_measured.md](research/batch03_l12_measured.md),
  [research/batch03_l13_measured.md](research/batch03_l13_measured.md),
  [research/batch03_l14_measured.md](research/batch03_l14_measured.md),
  [research/batch03_l15_measured.md](research/batch03_l15_measured.md); field log
  [research/batch03_field_notes.md](research/batch03_field_notes.md); attempts `docs/research/batch03_attempts.jsonl`.

**Research status (2026-12-16, home session)**

| Level | Played | Video | Measured notes | Spec | Engine | Tests |
|---|---|---|---|---|---|---|
| 011 Saw Blades | S1 Claude, S2–S5 owner, all cleared | analysed | done | DRAFT `l011.py`, generated | saw_blade, bumper, start_on_control (suite 31) | bots clear 5/5, wrong routes die; full regression green |
| 012 Flight | owner, all cleared | analysed | done | DRAFT `l012.py`, generated | flight ControlRule, open_sides, airborne door | bots clear 5/5; full regression green |
| 013 Gravity Flip | owner; **S2, S4 skipped** with a rewarded ad | analysed | done (with gaps) | DRAFT `l013.py`, generated | gravity flip wired: ControlRule `gravity_flip`, Stage `kill_top_y`, `moving_block` `follow_gravity` + `spiked`, zones FLOOR / CEILING (suite 31) | bots clear 5/5, wrong routes die; full regression green (433 PASS) |
| 014 Physics Rooms | owner, **all 5 cleared** (47 deaths) | analysed | done | DRAFT `l014.py` (in progress) | per-stage physics `ControlRule phys_*`, button `fire_run_speed`, `moving_block solid` (suite 31) | — |
| 015 Wrap Rooms | owner, **all 5 cleared** (27 deaths) | analysed | done | DRAFT `l015.py` (in progress) | Stage `wrap_room`, saw `roll: 0` (toward Nib), conveyor `wrap_x` (suite 31) | — |

L13 gaps: the S1–S4 captures were portrait, so the **right half of S1–S4 is UNKNOWN**; **S2 and S4 were never cleared
by play** (door, solution and right-half traps UNKNOWN). Our S1–S4 right halves and the S2/S4 doors are our own
placeholders, marked UNKNOWN in the spec decisions. Owner replay list: §"Phone checks" below.

L13 engine (2026-12-16 home): done. Found and fixed on the way: a flipped Nib pressed into a wall at an inner corner
stuck to the wall (Godot's `floor_block_on_wall` read the wall as his floor); the draft's `WALK_K = 165/243` was wrong
(our P-S2 run is 244 pt/s, the reference 243), which had slowed the S2 sky and the S5 saw: both now run at the
measured speeds. S2's right part and S4 were rebuilt (the first drafts were not solvable); S5's saw now ends in the
pit by the door, as measured.

### Phone checks before the Design Gate (owner plays, Claude records)

From the UNKNOWN lists (details in the measured notes; every one is also an "UNKNOWN (phone check)" line in the
stage decisions):
- L11: S1 jump the saw while it moves away; S2 early vs late crossing (chase rule), the no-chase walk to the door,
  the post-giant pop-up; S3 does the small bump kill, does the giant come if Nib stands still, spring from the corridor;
  S4 a full replay (the second recording was paused), hitbox vs sprite, chaser climb trigger, pop-up trigger;
  S5 does saw side / bottom contact kill, does saw 1 come again, saw 3 trigger; a jump held > 350 ms.
- L12: the second flight regime (fall cap, lower gravity) and its cause; bumper shape (margin vs punch); L / R in the
  air; S1 low approach; S3 the door before the stub and the slow-down; S4 the wrap trigger; S5 R1 run-away and ceiling
  stub (x vs time); the L12 death counter.
- L13 (details: [batch03_l13_measured.md §E](research/batch03_l13_measured.md)): **replay S1–S4 in landscape**
  (right halves); **clear S2 and S4 by play** (door + solution); flip again in the air (two presses)? any normal jump?
  S5 do the small half saws kill, does the chasing saw start on landing or at an x line, does the pit by the door
  open for a floor walker; S4 does the flip block kill on its sides, where it rests at a life start, the wall nub;
  S2 do I3 / I4 shrink, how far the ceiling slides.
- L14 (details: [batch03_l14_measured.md §E](research/batch03_l14_measured.md)): S3 do the floor buttons toggle or set
  the speed, the gap at the right end of shelf 1, what drops saw 2 into corridor 3; S4 any jump at all, does Nib run on
  with no button held; S2 is plate D never solid, does lift E stop after it shrinks; S5 are the plates timed or
  waiting for Nib, does riding lift E1 out through the ceiling kill, where P3 ends; the two restarts with no death
  screen (c04 143.95 / 206.64 s); is each stage's physics fixed from the spawn.
- L15 (details: [batch03_l15_measured.md §E](research/batch03_l15_measured.md)): does leaving through the top wrap, do
  saws / balls wrap; S1 what moves the door (x line or distance); S2 a second row shift, do the roof spikes kill;
  S3 does the bar rise under gaps 2–4, the plug trigger; S4 what starts the belt, the c07 121.58 reset; S5 can Nib drop
  through a dashed line, do the C4 spikes fire from the right, is the left-edge C2 ball the popped one.

## Overview

<!-- generated:begin overview -->
| Level | Name | Reference | Goal |
|---|---|---|---|
| 011 | Saw Blades | reference L11 | Every saw answers what you do: jump it, pass it, wait on it or ride it, and it changes. |
| 012 | Flight | reference L12 | Nib flies: every tap is a flap, the run never stops, and only the stubs turn him around. |

| Stage | Name | Tier | Par (s) | Deaths exp. | Bot clear (s) | Narrowest window (f) | R | A | Wrong routes |
|---|---|---|---|---|---|---|---|---|---|
| 011·1 | Turnabout | D4 | 7.0 | 3–7 | 4.00 | 8 | 3 | 1 | 3 |
| 011·2 | Turn Decision | D4 | 7.0 | 4–9 | 4.28 | 9 | 4 | 1 | 4 |
| 011·3 | Sunk Saw | D5 | 7.5 | 3–7 | 5.15 | 11 | 6 | 1 | 4 |
| 011·4 | S-Maze | D5 | 14.0 | 3–7 | 13.23 | 8 | 5 | 1 | 5 |
| 011·5 | Saw Riders | D5 | 14.0 | 4–9 | 12.55 | – | 4 | 1 | 5 |
| 012·1 | Rising Ledge | D3 | 7.0 | 3–8 | 5.67 | – | 4 | 2 | 4 |
| 012·2 | Pillar Drop | D4 | 21.0 | 3–7 | 19.05 | – | 6 | 1 | 5 |
| 012·3 | Closing Spikes | D5 | 16.0 | 2–5 | 14.72 | – | 6 | 2 | 4 |
| 012·4 | Pillar Slalom | D4 | 14.0 | 3–6 | 13.08 | – | 4 | 2 | 4 |
| 012·5 | Bumper Chain | D5 | 34.0 | 4–9 | 32.22 | – | 9 | 2 | 5 |
<!-- generated:end overview -->

## Reference → ours (R/A mapping)

<!-- generated:begin mapping -->
#### 011·1 · Turnabout

Why harder: The reference race to the door is a straight run; ours puts a pop-up jump inside it.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | A floor half disc (r 25) patrols 520 pt at 220 pt/s from 59 % along, moving right; restarts on death | Saw | RETAINED |
| R2 | Jumped while it moves toward Nib, it stops under him; 0.5 s later it grows to r 50 in 0.4 s and 1.0 s after the stop rolls right at 410 pt/s whatever Nib does | Saw | RETAINED |
| R3 | The big saw rolls on and falls into the pit; outrun it to the door or jump back over it | Saw, @terrain | RETAINED |
| A1 | A hidden saw pops up (70 ms) 54 pt ahead of a running Nib, 50 pt before the door, inside the race with the big saw | PopUp, @exit | ADDED |

#### 011·2 · Turn Decision

Why harder: The reference has one saw and a free run to the door; ours sends a second saw at Nib on that run, and any pause there lets the first saw's next left turn start the chase.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | A floor half disc (r 24) patrols 138 pt at 210 pt/s (35 ms turns) from its spec point; restarts on death | Saw | RETAINED |
| R2 | At its left turn: Nib's centre past its right edge (+4) → it waits 1.0 s, then rushes right at 637 pt/s and parks 172 pt before the door; Nib over it → it keeps patrolling | Saw | RETAINED |
| R3 | Parked, it grows to a giant (r 137) in 1.5 s, holds 0.3 s, rolls left at 390 pt/s and shrinks away in 0.5 s | Saw | RETAINED |
| R4 | After the giant, a saw pops up (70 ms) 48 pt before the door when Nib comes back; it stays | PopUp, @exit | RETAINED |
| A1 | Past the patrol saw, a hidden saw pops up 288 pt ahead and rolls at Nib (220 pt/s): a second jump on the run, inside the window before the first saw's next left turn | Roller | ADDED |

#### 011·3 · Sunk Saw

Why harder: The reference lets Nib jump straight to the door ledge; ours turns that jump into a death, so the spring in the shaft, a fall the reference only offers, becomes the way.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | A big saw (r 83) sunk in the middle of a long platform | Saw | RETAINED |
| R2 | After every respawn it starts at r 23 and regrows to r 83 in 1.0 s, whatever Nib does | Saw | RETAINED |
| R3 | The corridor under the platform is the bait: 35 pt before the saw's centre it stabs down (r 166 in 0.23 s) and shrinks back in 0.3 s | Stab, @terrain | RETAINED |
| R4 | On top, 170 pt before its centre, a timed shrink to a r 23 bump (0.48 s) starts; hop it | Saw | RETAINED |
| R5 | 2.25 s after that trigger it swells to r 174 in 0.25 s, holds 0.5 s and rolls left shrinking to r 106 in 1.1 s | Saw | RETAINED |
| R6 | A spring at the bottom of the right shaft launches Nib ≈ 3 jumps high | Spring, @terrain | RETAINED |
| A1 | A hidden saw (r 36) pops up on the door ledge's edge when Nib is in the air over the shaft: a direct jump lands on it, the spring's launch carries Nib over it | PopUp, @exit | ADDED |

#### 011·4 · S-Maze

Why harder: The reference lets Nib rest between the ladders; ours sends the chaser back out along the middle corridor, so the whole maze is one run.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | Two wall saws (r 38) in the start shaft swap walls in 0.1 s as Nib leaves the ledge | SawA, SawB | RETAINED |
| R2 | When Nib lands at the bottom the upper saw runs down the wall to the corner (1200 pt/s); the lower one comes down to the floor 0.54 s later and sinks | SawA, SawB | RETAINED |
| R3 | 106 pt before ladder 2 the corner saw rolls (600 pt/s) to the ladder foot, parks 0.8 s and climbs the column wall at 150 pt/s, then sinks into it | SawB, R2a, R2b, R2c, R2d | RETAINED |
| A1 | A saw comes back out of the ladder-2 wall along the middle corridor floor (600 pt/s) and parks at the foot of ladder 1: no stopping between the ladders | MidSaw, R1a, R1b, R1c, R1d | ADDED |
| R4 | A peek saw in the right shaft wall comes out, retracts as Nib nears and comes out again once he is below it | Peek | RETAINED |
| R5 | Landing in the room, a floor saw pops up (70 ms) 69 pt ahead and stays; jump it to the door | RoomPop, @exit | RETAINED |

#### 011·5 · Saw Riders

Why harder: The reference wait in the opening is free; ours sends a second saw through it, so the wait for saw 3 has a hop in it.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | No floor between the ledges (a fall kills); a low ceiling over the start ledge: Nib can jump only at its end | @terrain | RETAINED |
| R2 | 0.35 s after Nib first moves, saw 1 (r 50) comes out of the left wall, flies right at 165 pt/s, bounces at the right block and flies back at 188 pt/s into the wall; its top carries Nib | Start, Saw1 | RETAINED |
| R3 | At Nib x ≈ 398 saw 2 (r 50) comes out of the right opening and flies left at 280 pt/s under the rider, into the left block | Saw2 | RETAINED |
| A1 | 1.2 s after Nib lands in the opening, a second saw on saw 2's line comes out of the right wall (280 pt/s): hop it under the 96 pt opening | Saw2b | ADDED |
| R4 | At Nib x ≈ 980 saw 3 (r 45) comes out of the bottom-left pocket and runs at 225 pt/s through the door ledge; drop onto it and ride or walk to the door | Saw3, @exit | RETAINED |

#### 012·1 · Rising Ledge

Why harder: Same rising ledge and open edge, plus a height band (ceiling teeth) and a short landing (teeth).

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | No floor: the gap is far wider than a jump; walking or jumping off the start ledge falls out | @terrain, Flight | RETAINED |
| R2 | The door ledge and its door rise 144 pt in 0.17 s when Nib's left edge is 111 pt short of it | Ledge, Door | RETAINED |
| R3 | Open right side: flying over the raised ledge leaves the room (death) | @stage.open_sides | RETAINED |
| R4 | A started run turns 57 pt before the left wall (no stub drawn) | WallTurn | RETAINED |
| A1 | Teeth drop 132 pt out of the ceiling over x 768–1008 as Nib passes x 600: fly the band between them and the risen ledge | CeilTeeth | ADDED |
| A2 | Two teeth pop on the risen ledge's front half 0.2 s after it stops: land by the door | LandTeeth | ADDED |

#### 012·2 · Pillar Drop

Why harder: The same three-stub loop; the door is a landing (not an overlap) under a lid whose face grows teeth.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | Start on a pillar; the door is below, walled in by the pillar (and our lid) until it goes | @terrain, @spawn, Pillar, Flight | RETAINED |
| R2 | B2's stub, armed at spawn, turns a rightward run (any height from B1's foot to B2's foot) and retracts | B2Stub, B2Turn | RETAINED |
| R3 | The left-wall stub (under the ledge) turns him; the pillar retracts up (300 pt/s) and B3's stub arms | WallTurn, Pillar, B3Stub | RETAINED |
| R4 | Heading right, B3 runs off the room (≈ 260 pt/s, 1.15 s) and B1's stub arms: a low flyer follows B3 out | B3, B3Stub, B3Turn, B1Stub | RETAINED |
| R5 | B1's stub turns him (at B1's height) and retracts | B1Turn, B1Stub | RETAINED |
| R6 | Back over the pillar's old place down to the door; flying over the door leaves the room | @exit, @stage.open_sides | RETAINED |
| A1 | Teeth pop out of the lid's right face 0.3 s after the B1 turn: land on the open ledge before the lid, then run in | LidTeeth | ADDED |

#### 012·3 · Closing Spikes

Why harder: Same closing room, slide and slowdown; the early walk-in kills and the moved pedestal is thinner.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | Spike rows above and below; Nib starts on a block by the door, the run starts to the left | CeilRow, FloorRow, Flight | RETAINED |
| R2 | The block shrinks to a pedestal under the door once Nib takes off (1.45 s, not while he stands) | Block | RETAINED |
| R3 | The stub at the left edge turns him (open sides: under or over it leaves the room) | StubTurn, @stage.open_sides | RETAINED |
| R4 | That turn starts both rows closing at 18.6 pt/s each (full close ≈ 14 s) | CeilRow, FloorRow | RETAINED |
| R5 | 6.9 s after the turn the door and its pedestal slide 48 pt right in 1.47 s | Door, Block | RETAINED |
| R6 | After the turn the run slows to ≈ 71 pt/s within ≈ 4 s (approximated in two steps) | Slow1, Slow2 | RETAINED |
| A1 | Walking toward the door before take-off pops a tooth between Nib and the door | WalkTeeth | ADDED |
| A2 | The pedestal thins from 48 to 36 pt as it slides: a shorter landing | Block | ADDED |

#### 012·4 · Pillar Slalom

Why harder: Same slalom, door wrap and teeth; the way back has a moved gap and P7 bites on the way out.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | A comb of 7 pillars (ceiling to floor), one 96 pt gap each; pillars never turn Nib: he slides along a face | @terrain, P4Top, P4Foot, Flight | RETAINED |
| R2 | Reaching P6 the door leaves the right ledge and comes up on the start ledge (0.34 s) | Door | RETAINED |
| R3 | The right ledge's face turns him (contact); over or under it leaves the room | RightTurn, @stage.open_sides | RETAINED |
| R4 | 0.1 s after that turn 7 teeth (48 pt) come out of the pillars' right faces (P1 ×2, P2, P3, P5, P6 ×2) | T1Up, T1Down, T2Down, T3Up, T5Up, T6Up, T6Down | RETAINED |
| A1 | The same turn shifts P4's gap up 48 pt: the way back is not the way out | P4Top, P4Foot | ADDED |
| A2 | Two teeth come out of P7's left face beside its gap 0.1 s after the door goes | P7Up, P7Down | ADDED |

#### 012·5 · Bumper Chain

Why harder: The full measured chain, with two more blocks that move away from the height Nib aims at.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | No floor; Nib starts on L3 (bottom left); the door is enclosed (shelf, cover, ceiling, edge) | @terrain, @spawn, @exit, Cover, Flight | RETAINED |
| R2 | R3's stub (armed at spawn) turns him and retracts; L2's stub arms | R3Stub, R3Turn, L2Stub | RETAINED |
| R3 | Heading left, L2 jumps up 48 pt (any height) as his left edge passes x 237: at the old height he flies under it and out | L2, L2Stub | RETAINED |
| R4 | L2's stub turns him and retracts; R1's stub arms | L2Turn, L2Stub, R1Stub | RETAINED |
| R5 | Heading right high, R1 slides up 48 pt (0.33 s) and R2's stub arms | R1, R1Stub, R2Stub | RETAINED |
| R6 | R2's stub turns him and retracts; L1's stub arms | R2Turn, R2Stub, L1Stub | RETAINED |
| R7 | L1's stub turns him and retracts; R1's stub is armed (a lure) | L1Turn, L1Stub, R1Turn | RETAINED |
| R8 | 3.4 s after the L1 turn R1 runs out of the room (0.17 s) and a stub appears under the ceiling | R1, R1Stub, CeilStub | RETAINED |
| R9 | Rising under the ceiling stub turns him; it retracts and the door's cover retracts up (137 pt/s); fly left onto the door shelf | CeilTurn, CeilStub, Cover | RETAINED |
| A1 | R2 drops 48 pt as he heads for it (its stub with it) | R2, R2Stub | ADDED |
| A2 | L1 jumps up 48 pt as he heads for it, like L2 (its stub with it) | L1, L1Stub | ADDED |
<!-- generated:end mapping -->

## Solutions and wrong routes

<!-- generated:begin routes -->
#### 011·1 · Turnabout

Solution: `dir r · to 640 · jump 30 · grounded · to 960 · jump 30 · grounded · to 1104`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk into the patrol saw | – |
| jump it, then stand | Saw |
| run to the door on the ground | Saw, PopUp |

#### 011·2 · Turn Decision

Solution: `wait 14 · dir r · to 352 · jump 30 · grounded · to 640 · jump 30 · grounded · to 1080`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk into the patrol saw | – |
| cross it, then wait | Saw |
| walk into the roller | Roller |
| cross late, jump back, then walk to the door after the giant | Saw, Roller, PopUp |

#### 011·3 · Sunk Saw

Solution: `dir r · to 175 · jump 30 · grounded · to 590 · jump 30 · grounded · to 1210`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk into the corridor (bait) | Stab |
| walk into the bump | Saw |
| stop on the platform | Saw |
| jump the shaft to the ledge | PopUp |

#### 011·4 · S-Maze

Solution: `dir r · to 270 · wait 6 · dir l · wait 9 · dir 0 · grounded · dir r · to 750 · jump 30 · grounded · jump 30 · grounded · jump 30 · grounded · jump 30 · grounded · dir l · to 362 · jump 30 · grounded · jump 30 · grounded · jump 30 · grounded · jump 30 · grounded · dir r · to 860 · grounded · jump 30 · grounded · to 1176`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right down the shaft | SawA, SawB |
| stand at the shaft bottom | SawA, SawB |
| wait at the foot of ladder 2 | SawB |
| stop in the middle corridor | MidSaw |
| walk on after landing in the room | Peek, RoomPop |

#### 011·5 · Saw Riders

Solution: `dir r · to 262 · dir 0 · wait 72 · jump 30 · grounded · wait 270 · dir r · to 1070 · grounded · dir 0 · wait 92 · dir r · jump 30 · grounded · dir 0 · wait 28 · dir l · to 1040 · dir 0 · grounded · wait 100 · dir l · to 1176`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk off the ledge | Saw1 |
| wait on the ledge for saw 1 | Saw1 |
| stand in the opening | Saw2b |
| drop early | Saw3 |
| walk off saw 3's front onto the ledge | Saw3 |

#### 012·1 · Rising Ledge

Solution: `grounded · jump 2 · wait 10 · jump 2 · wait 10 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · clear 120`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk off the start ledge | – |
| one ground jump, no flap | – |
| fly at the ceiling over the teeth and the door | CeilTeeth |
| fly low at the ledge's old height | Ledge |

#### 012·2 · Pillar Drop

Solution: `grounded · jump 2 · wait 34 · jump 2 · wait 20 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 32 · jump 2 · wait 19 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 10 · jump 2 · wait 10 · jump 2 · wait 10 · jump 2 · wait 10 · jump 2 · wait 17 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 27 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · clear 120`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk off the pillar | – |
| fly left over the pillar before it goes | B2Turn |
| stay low after the wall turn: follow B3 out | B3, B3Stub |
| fly over the lid and the door | B1Turn |
| come in high: the lid's teeth | LidTeeth |

#### 012·3 · Closing Spikes

Solution: `grounded · jump 2 · wait 18 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · clear 120`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk right into the door | WalkTeeth |
| fly under the stub | – |
| come back low | StubTurn, FloorRow |
| come back high | StubTurn, CeilRow |

#### 012·4 · Pillar Slalom

Solution: `grounded · jump 2 · wait 1 · jump 2 · wait 1 · jump 2 · wait 1 · jump 2 · wait 1 · jump 2 · wait 19 · jump 2 · wait 21 · jump 2 · wait 43 · jump 2 · wait 21 · jump 2 · wait 10 · jump 2 · wait 10 · jump 2 · wait 10 · jump 2 · wait 71 · jump 2 · wait 10 · jump 2 · wait 10 · jump 2 · wait 10 · jump 2 · wait 16 · jump 2 · wait 25 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 32 · jump 2 · wait 16 · jump 2 · wait 21 · jump 2 · wait 31 · jump 2 · wait 10 · jump 2 · wait 21 · jump 2 · wait 52 · jump 2 · wait 10 · jump 2 · wait 10 · jump 2 · wait 10 · jump 2 · wait 10 · jump 2 · wait 17 · jump 2 · wait 54 · jump 2 · wait 10 · jump 2 · wait 13 · jump 2 · wait 22 · jump 2 · clear 120`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| fly on over the right ledge | Door |
| push P7's left face after the door goes | Door, P7Down |
| push P6's toothed face on the way back | RightTurn, T6Down |
| one ground jump, no flap | – |

#### 012·5 · Bumper Chain

Solution: `grounded · jump 2 · wait 16 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 10 · jump 2 · wait 10 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 10 · jump 2 · wait 15 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 28 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 10 · jump 2 · wait 10 · jump 2 · wait 15 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 10 · jump 2 · wait 10 · jump 2 · wait 10 · jump 2 · wait 17 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · wait 13 · jump 2 · clear 120`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| one ground jump, no flap | – |
| stay at L2's old height | R3Turn, L2 |
| stay at R2's old height | R1, R2 |
| stay at L1's old height | R2Turn, L1 |
| follow R1's lure at the end | L1Turn, R1, CeilStub |
<!-- generated:end routes -->

## Evidence (tests, device, validator)

<!-- generated:begin evidence -->
Test run: `tests/output/scope_batch.json` · 2026-12-16T18:09:05 · Godot 4.7.2-stable (official) · 427 tests · 11611 checks · 0 failed · 1 skipped · 128.9 s · scope batch

Device replay: none found (`python3 tools/android/qa_app.py play A-B`).

Validator: 0 errors · 0 warnings · 3 info (report-only)

| Stage | Code | Severity | Message |
|---|---|---|---|
| l011_s05 | EXIT_UNREACHABLE | info | no static jump path to exit (1176.0, 576.0); dynamic: bot-verified (Saw1, Saw3: suite 19 plays the solution) |
| l012_s01 | EXIT_UNREACHABLE | info | no static jump path to exit (1152.0, 336.0); dynamic: bot-verified (Flight: suite 19 plays the solution) |
| l012_s05 | EXIT_UNREACHABLE | info | no static jump path to exit (24.0, 144.0); dynamic: bot-verified (Flight: suite 19 plays the solution) |
<!-- generated:end evidence -->

## Feasibility probes (report only)

<!-- generated:begin feasibility -->
Report only (`tools/levels/feasibility_probe.gd`): after each step where Nib stands, *pause* = stop 2 s and finish the script, *run* = hold toward the exit. stuck = the scripted rest no longer clears (a timed-script desync or a softlock: a human checks which); blocked = alive at a wall (informational); bypass = a run-on clears while the skipped steps still held a jump / wait / aim.

| Stage | Probes | Pause: cleared / died / stuck | Run: died / blocked / cleared | Findings |
|---|---|---|---|---|
| 011·1 | 4 | 0 / 4 / 0 | 4 / 0 / 0 | – |
| 011·2 | 4 | 0 / 4 / 0 | 4 / 0 / 0 | – |
| 011·3 | 4 | 2 / 2 / 0 | 4 / 0 / 0 | – |
| 011·4 | 15 | 5 / 10 / 0 | 12 / 3 / 0 | – |
| 011·5 | 8 | 3 / 5 / 0 | 7 / 1 / 0 | – |
| 012·1 | 2 | 2 / 0 / 0 | 2 / 0 / 0 | – |
| 012·2 | 2 | 2 / 0 / 0 | 2 / 0 / 0 | – |
| 012·3 | 2 | 2 / 0 / 0 | 2 / 0 / 0 | – |
| 012·4 | 2 | 2 / 0 / 0 | 2 / 0 / 0 | – |
| 012·5 | 2 | 2 / 0 / 0 | 2 / 0 / 0 | – |
<!-- generated:end feasibility -->

## Decisions (hand-written)

<!-- Owner decisions and their dates; design reasoning the spec "decisions" lines do not carry. -->

- 2026-12-16 (owner): research = owner plays, Claude records passively and analyses; offline work while the phone
  charges; L13–L15 are not researched by guessing.
- Open for the Design Gate: **012·1 ceiling band.** A flyer who keeps to the ceiling passes over the added ceiling
  teeth (A1, they finish dropping to y ≈ 180 first) and drops into the door: A1 can be neutralised. Options: trigger
  A1 later so it drops onto a ceiling flyer, or extend it to the top band. Not changed in the draft.
- 2026-12-16 18:15 (owner): stop at this checkpoint and continue on the home machine; captures stay local and are
  carried by hand (no cloud); no merge to `main`.
- Open: engine gaps kept as approximations: the L12 S5 ceiling stub turning Nib from below (`v_margin`), the L12 S4
  door wrap path drawn as a dip, no bot "hold altitude" command (flight routes are fixed tap schedules), the
  feasibility probe and the static validator do not model flight / saw rides (bot-verified instead, info only).

## Handoff (hand-written)

Branch `feat/world-01-batch-03` from `main` `bd5fd33` (tag `phase-4.2.1-complete`). Phase 4.3 started 2026-12-16 14:08.

Order: Research (device) → engine gaps (fixtures + tests) → 25 specs with `map` / `wrong` / `why` → generator checks,
bot, wrong routes, feasibility probes, `CEILING_REACH` → generated Pencil cards (new frame) → this doc →
**Design Gate (owner)**. Draft stages are not merged into a production build before approval.

**2026-12-16 14:09 — blocked:** the OPPO is at 1 % battery and not charging; research cannot start until it is charged.

**2026-12-16 18:15 — checkpoint (office → home).** Done: research play of L11–L15 (all owner clears except L13 S2/S4),
measured notes L11/L12/L13, engine for L11/L12 (suite 31), DRAFT specs L011/L012 (generated, bots green) and L013
(generated, bots red: engine gap), L13 gravity flip in `player.gd`, generated doc sections for L011–L012.

Next, in order:
1. Copy `~/qaplay-runs/batch03_transfer.tar` to the home machine and unpack it
   ([research/batch03_captures.md](research/batch03_captures.md) §6). Needs no phone.
2. Measured notes **L14** (`L13b_c01` @ 160 s → `L13b_c05` @ 53 s) and **L15** (`L13b_c05` @ 145 s → `L13b_c08`
   @ 101 s): `docs/research/batch03_l14_measured.md`, `batch03_l15_measured.md`, same layout as L13 (timeline, movement,
   per-stage R rows with times, engine mapping, §E phone checks). No phone needed.
3. Finish the L13 gravity-flip engine (ControlRule fields, `kill_top_y` prop, `follow_gravity` block, trigger
   conditions, fixtures + suite) until `qa_scope.py level 13` is green; then the full `qa_scope.py batch`.
4. Engine gaps + DRAFT specs L014, L015 from their measured notes; generator, bots, wrong routes, feasibility.
5. With the phone and the owner: the phone checks above (L11, L12, **L13 replay S1–S4 in landscape, clear S2/S4**,
   then L14/L15 checks), passive capture with `tools/research/recorder.py`; then update the L13 spec right halves.
6. `batch_report.py 11-15 --doc docs/BATCH_03.md`, Pencil cards (new frame), Design Gate (owner).

## Production timing (Phase 4.3, measured)

| Step | Start | End | Wall time | Notes |
|---|---|---|---|---|
| Phase 4.2.1 closeout (fix 006·4, QA, merge, tag) | 13:5x | 14:08 | — | before Batch 03 |
| Research L11–L15 (device) | 14:09 | — | — | blocked 14:09–14:18: phone battery 1 % |
| L11 S1–S2 played by Claude (scripted, QaPlay + sync) | 14:18 | 14:35 | 17 min | S1 cleared in 7 tries; S2 10 tries failed → owner |
| L11 S2–S5 + L12 played by the owner, recorded passively | 14:40 | 15:07 | 27 min | owner clears; Claude sends no input |
| Pull + first analysis L11 + L12 | 14:57 | 15:20 | 23 min | 10 min of capture ≈ 9 GB raw; pull via on-phone gzip (≈ 6 min) |
| Owner decision: research by owner play + passive recording | 15:22 | — | — | faster than scripted play |
| Offline: measured research L11 + L12 (frame tracking, 2 agents in parallel) | 15:24 | 15:50 | ≈ 26 min | L11 ≈ 16 min, L12 ≈ 21 min |
| Engine: saw blade, bumper, flight rule + suite 31 (in parallel) | 15:25 | 15:56 | ≈ 31 min | full regression 421 tests green |
| Draft specs L011 + L012 (2 agents in parallel) | 15:56 | 16:44 | ≈ 48 min | L011 ≈ 36 min, L012 ≈ 48 min; bots clear all 10 stages |
| Engine fixes found by the drafts (restart, airborne door, patrol phase, validator) | 16:45 | 16:57 | ≈ 12 min | full regression 427 tests green, 1-12 --check clean |
| Batch doc generated sections (L011–L012) | 16:58 | 17:00 | 2 min | `batch_report.py 11-12 --doc` |
| Owner plays L13 (passive capture, portrait by mistake until 17:10) | 17:04 | 17:13 | 9 min | S2, S4 skipped by the owner with a rewarded ad |
| Offline: measured research L13; L013 draft spec; gravity flip in `player.gd` | 17:13 | 17:40 | ≈ 27 min | in parallel with the owner's play |
| Owner plays L14 + L15 (passive capture `L13b_c01`–`c08`) | 17:13 | 17:40 | 27 min | all 10 stages cleared by play |
| Capture stop, inventory, checkpoint (handoff, transfer archive) | 17:58 | 18:20 | ≈ 22 min | recorder stopped via STOP file |
