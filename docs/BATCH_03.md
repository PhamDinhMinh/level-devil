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

**One consolidated pass (PENDING, phone busy): [research/batch03_phone_checklist.md](research/batch03_phone_checklist.md)**
— 25 steps in level / stage order, class A only (gameplay; the video cannot answer them), ★ = L013 S1–S4 and 014·5.
Triage of every UNKNOWN (A phone / B video / C minor) and the evidence:
[batch03_unknowns_l11_l12.md](research/batch03_unknowns_l11_l12.md),
[batch03_unknowns_l13.md](research/batch03_unknowns_l13.md),
[batch03_unknowns_l14_l15.md](research/batch03_unknowns_l14_l15.md). The 16 points where the video contradicts the
draft are listed at the end of the checklist (owner decision at the Design Gate). Every open item is also an
"UNKNOWN (phone check)" line in the stage decisions.

## Overview

<!-- generated:begin overview -->
| Level | Name | Reference | Goal |
|---|---|---|---|
| 011 | Saw Blades | reference L11 | Every saw answers what you do: jump it, pass it, wait on it or ride it, and it changes. |
| 012 | Flight | reference L12 | Nib flies: every tap is a flap, the run never stops, and only the stubs turn him around. |
| 013 | Gravity Flip | reference L13 | Jump no longer jumps: it flips gravity. Ceilings are floors, and the sky is a pit. |
| 014 | Physics Swap | reference L14 | Same run and jump, different physics in every stage: floaty, slow, fast, sinking, heavy. |
| 015 | Wrap Room | reference L15 | The room has no edges: leave through one side to come in at the other, and fall to arrive from above. |

| Stage | Name | Tier | Par (s) | Deaths exp. | Bot clear (s) | Narrowest window (f) | R | A | Wrong routes |
|---|---|---|---|---|---|---|---|---|---|
| 011·1 | Turnabout | D4 | 7.0 | 3–7 | 4.00 | 8 | 3 | 1 | 4 |
| 011·2 | Turn Decision | D4 | 7.0 | 4–9 | 4.28 | 9 | 4 | 2 | 5 |
| 011·3 | Sunk Saw | D5 | 7.5 | 3–7 | 5.15 | 11 | 6 | 1 | 4 |
| 011·4 | S-Maze | D5 | 14.0 | 3–7 | 13.23 | 8 | 5 | 1 | 6 |
| 011·5 | Saw Riders | D5 | 14.0 | 4–9 | 12.53 | – | 6 | 2 | 7 |
| 012·1 | Rising Ledge | D3 | 7.0 | 3–8 | 5.67 | – | 3 | 2 | 6 |
| 012·2 | Pillar Drop | D4 | 21.0 | 3–7 | 19.77 | – | 6 | 1 | 7 |
| 012·3 | Closing Spikes | D5 | 16.0 | 2–5 | 14.83 | – | 6 | 2 | 5 |
| 012·4 | Pillar Slalom | D4 | 14.0 | 3–6 | 12.60 | – | 4 | 3 | 5 |
| 012·5 | Bumper Chain | D5 | 34.0 | 4–9 | 33.55 | – | 9 | 3 | 7 |
| 013·1 | Ceiling Hop | D5 | 11.0 | 4–9 | 6.93 | 11 | 4 | 3 | 7 |
| 013·2 | Sliding Sky | D5 | 14.0 | 4–9 | 5.95 | 11 | 4 | 2 | 3 |
| 013·3 | Elevator Door | D4 | 14.0 | 3–8 | 7.93 | 16 | 5 | 2 | 6 |
| 013·4 | Flip Block | D5 | 16.0 | 5–12 | 10.45 | 11 | 3 | 1 | 7 |
| 013·5 | Saw Chase | D5 | 18.0 | 4–9 | 9.48 | 9 | 6 | 2 | 6 |
| 014·1 | Spike Corridor | D4 | 12.0 | 3–6 | 10.42 | 7 | 8 | 2 | 6 |
| 014·2 | Rising Plates | D5 | 22.0 | 5–10 | 19.70 | 16 | 10 | 2 | 10 |
| 014·3 | Speed Buttons | D5 | 30.0 | 6–11 | 25.88 | 10 | 8 | 1 | 7 |
| 014·4 | Shrinking Saw | D5 | 12.0 | 1–4 | 9.73 | – | 7 | 1 | 3 |
| 014·5 | Plate Conveyor | D5 | 30.0 | 8–19 | 27.37 | 8 | 11 | 1 | 11 |
| 015·1 | Pillar Swap | D3 | 12.0 | 2–6 | 9.38 | – | 3 | 1 | 2 |
| 015·2 | Saw Row Shift | D5 | 14.0 | 5–10 | 6.17 | – | 4 | 1 | 3 |
| 015·3 | Closed Niche | D5 | 16.0 | 4–9 | 8.97 | – | 4 | 1 | 4 |
| 015·4 | Trunk Switches | D5 | 30.0 | 2–6 | 16.45 | – | 4 | 2 | 5 |
| 015·5 | Five Bands | D5 | 30.0 | 6–12 | 25.80 | 10 | 7 | 2 | 8 |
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

Why harder: The reference has one saw and a free run to the door (and, once crossed, a free pause); ours sends a second saw at Nib on that run and sends it at once when he pauses after the crossing.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | A floor half disc (r 24) patrols 138 pt at 210 pt/s (35 ms turns) from its spec point; restarts on death | Saw | RETAINED |
| R2 | Decided once: an airborne Nib 4 pt past the saw's right edge stops it where it is (mid-patrol), or at the first left turn with Nib's centre at or past the saw's centre, past its right edge (+4); then it waits 1.0 s and rushes right at 637 pt/s. Nib over it at that turn → it patrols on for the rest of the life | Saw | RETAINED |
| R3 | The rusher sinks to a 23 × 11 bump under an airborne Nib and stops 0.2 s later where it is; there it re-emerges and grows to a giant (r 137) in 1.5 s, holds 0.3 s, rolls left 388 pt at 390 pt/s and shrinks away in 0.5 s | Saw | RETAINED |
| R4 | After the giant, a saw pops up (70 ms) 48 pt before the door when Nib comes back; it stays | PopUp, @exit | RETAINED |
| A1 | Past the patrol saw, a hidden saw pops up 288 pt ahead and rolls at Nib (220 pt/s): a second jump on the run (fired at Nib x 572) | Roller | ADDED |
| A2 | The same roller also fires 0.55 s after Nib lands past the patrol saw's left end: a pause after the crossing gets it at once (the reference pause there is free since the chase is decided once) | Roller | ADDED |

#### 011·3 · Sunk Saw

Why harder: The reference lets Nib jump straight to the door ledge; ours turns that jump into a death, so the spring in the shaft, a fall the reference only offers, becomes the way.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | A big saw (r 83) sunk in the middle of a long platform | Saw | RETAINED |
| R2 | On entry it is big (r 83); after every respawn it starts at r 23 and regrows to r 83 in 1.0 s, whatever Nib does | Saw | RETAINED |
| R3 | The corridor under the platform is the bait: 35 pt before the saw's centre it stabs down (r 166 in 0.23 s) and shrinks back in 0.3 s | Stab, @terrain | RETAINED |
| R4 | On top, 170 pt before its centre, a timed shrink to a r 23 bump (0.48 s) starts; hop it | Saw | RETAINED |
| R5 | 2.25 s after that trigger it swells to r 174 in 0.25 s, holds 0.5 s and rolls left shrinking to r 106 in 1.1 s | Saw | RETAINED |
| R6 | A spring at the bottom of the right shaft launches Nib ≈ 3 jumps high | Spring, @terrain | RETAINED |
| A1 | A hidden saw (r 36) pops up on the door ledge's edge when Nib is in the air over the shaft: a direct jump lands on it, the spring's launch carries Nib over it | PopUp, @exit | ADDED |

#### 011·4 · S-Maze

Why harder: The reference lets Nib rest between the ladders; ours sends the chaser back out along the middle corridor, so the whole maze is one run.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | Two wall saws (r 38) in the start shaft swap walls in 0.1 s as Nib leaves the ledge (his feet 6 pt into the shaft, any x) | SawA, SawB | RETAINED |
| R2 | On a timer from the swap (landed or not): 0.95 s after it the upper saw runs down the wall to the corner (1200 pt/s); 1.44 s after it the lower one comes down to the floor and sinks | SawA, SawB | RETAINED |
| R3 | 106 pt before ladder 2 the corner saw rolls (600 pt/s) to the ladder foot, parks 0.8 s and climbs the column wall at 150 pt/s, then sinks into it | SawB, R2a, R2b, R2c, R2d | RETAINED |
| A1 | A saw comes back out of the ladder-2 wall along the middle corridor floor (600 pt/s) and parks at the foot of ladder 1: no stopping between the ladders | MidSaw, R1a, R1b, R1c, R1d | ADDED |
| R4 | A peek saw in the right shaft wall comes out, retracts as Nib nears and comes out again once he is below it | Peek | RETAINED |
| R5 | Landing in the room, a floor saw pops up (70 ms) 69 pt ahead and stays; jump it to the door | RoomPop, @exit | RETAINED |

#### 011·5 · Saw Riders

Why harder: The reference wait in the opening is free and the door ledge can be walked; ours sends a second saw through the opening, so the wait for saw 3 has a hop in it, and only the ride on saw 3 reaches the door.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | No floor between the ledges (a fall kills); a low ceiling over the start ledge: Nib can jump only at its end | @terrain | RETAINED |
| R2 | 0.35 s after Nib first moves, saw 1 (r 50) comes out of the left wall, flies right at 165 pt/s, bounces at the right block and flies back at 188 pt/s into the wall; its top carries Nib. Once back in the wall, while Nib stays on the start ledge it comes again 0.35 s later (ours, softlock guard) | Start, Saw1 | RETAINED |
| R3 | At Nib x ≈ 398 saw 2 (r 50) comes out of the right opening and flies left at 280 pt/s under the rider, into the left block | Saw2 | RETAINED |
| A1 | 1.2 s after Nib lands in the opening, a second saw on saw 2's line comes out of the right wall (280 pt/s): hop it under the 96 pt opening. Once it has gone, while Nib stays in the opening it comes again 1.2 s later (softlock guard) | Saw2b | ADDED |
| R4 | At Nib x ≈ 980 saw 3 (r 45) comes out of the bottom-left pocket and runs at 225 pt/s through the door ledge; drop onto it and ride or walk to the door | Saw3, @exit | RETAINED |
| R5 | A flying saw's sides do not kill (Nib slid down a side overlapping it): only the middle band (\|dx\| ≤ r/2) kills, the cap carries | Saw1, Saw2, Saw3 | RETAINED |
| R6 | Narrow footing (owner playtest): Nib slips off a ledge edge once his centre is 7 pt past it, as the reference Nib (a 14 px body) does | @terrain | RETAINED |
| A2 | Landing on the door ledge (walking off saw 3's front) a hidden saw (r 36) pops up (70 ms) under Nib: ride saw 3 into the door | DoorPop, @exit | ADDED |

#### 012·1 · Rising Ledge

Why harder: Same rising ledge and open edge, plus a height band (ceiling teeth) and a short landing (teeth).

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | No floor: the gap is far wider than a jump; walking or jumping off the start ledge falls out | @terrain, Flight | RETAINED |
| R2 | The door ledge and its door rise 144 pt in 0.17 s when Nib's left edge is 111 pt short of it | Ledge, Door | RETAINED |
| R3 | Open right side: flying over the raised ledge leaves the room (death) | @stage.open_sides | RETAINED |
| A1 | Teeth drop 132 pt out of the ceiling over x 768–1008 once Nib is under their left end: a ceiling flyer is cut; fly the band between them and the risen ledge | CeilTeeth | ADDED |
| A2 | Two teeth pop on the risen ledge's front half 0.2 s after it stops: land by the door | LandTeeth | ADDED |

#### 012·2 · Pillar Drop

Why harder: The same three-stub loop; the door is a landing (not an overlap) under a lid whose face grows teeth.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | Start on a pillar; the door is below, walled in by the pillar (and our lid) until it goes | @terrain, @spawn, Pillar, Flight | RETAINED |
| R2 | B2's stub, armed at spawn, turns a rightward flyer at B2's own height and retracts; after the turn the fall is capped harder (second regime, 600 pt/s) | B2Stub, B2Turn, Flight | RETAINED |
| R3 | The left-wall stub (under the ledge) turns him; the pillar retracts up (300 pt/s) and B3's stub arms | WallStub, WallTurn, Pillar, B3Stub | RETAINED |
| R4 | Heading right, B3 runs off the room (≈ 260 pt/s, 1.15 s) and B1's stub arms: a low flyer follows B3 out | B3, B3Stub, B3Turn, B1Stub | RETAINED |
| R5 | B1's stub turns him (at B1's height) and retracts | B1Turn, B1Stub | RETAINED |
| R6 | Back over the pillar's old place down to the door; flying over the door leaves the room | @exit, @stage.open_sides | RETAINED |
| A1 | Teeth pop out of the lid's right face 0.3 s after the B1 turn: land on the open ledge before the lid, then run in | LidTeeth | ADDED |

#### 012·3 · Closing Spikes

Why harder: Same closing room, slide and slowdown; the way back dips under a ceiling spur and the moved pedestal is thinner.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | Spike rows above and below; Nib starts on a block by the door facing left, the run starts to the left | CeilRow, FloorRow, Flight | RETAINED |
| R2 | The block shrinks to a pedestal under the door on Nib's first move (a ground walk or the take-off; 1.45 s), not while he stands | Block | RETAINED |
| R3 | The stub on the small wall block at the left edge turns him (open sides: under or over it leaves the room) | Stub, StubTurn, @stage.open_sides | RETAINED |
| R4 | That turn starts both rows closing at 18.6 pt/s each (full close ≈ 14 s); the rows are the edges of terrain slabs that grow with them | CeilRow, FloorRow, CeilSlab, FloorSlab | RETAINED |
| R5 | 6.9 s after the turn the door and its pedestal slide 48 pt right in 1.47 s | Door, Block | RETAINED |
| R6 | After the turn the run slows to ≈ 71 pt/s within ≈ 4 s (approximated in two steps) | Slow1, Slow2 | RETAINED |
| A1 | On the way back two teeth drop 240 pt out of the ceiling over x 600–648 once Nib passes x 456: dip under them (head below y 332), then climb back to the door | CeilSpur | ADDED |
| A2 | The pedestal thins from 48 to 36 pt as it slides: a shorter landing | Block | ADDED |

#### 012·4 · Pillar Slalom

Why harder: Same slalom, door wrap and teeth, and the reference's softer flight after the turn; the way back has two moved gaps (P4, P1 with teeth where it was) and P7 bites on the way out.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | A comb of 7 pillars (ceiling to floor), one 96 pt gap each; pillars never turn Nib: he slides along a face | @terrain, P4Top, P4Foot, Flight | RETAINED |
| R2 | Reaching P6 the door leaves the right ledge and comes up on the start ledge (0.34 s) | Door | RETAINED |
| R3 | The right ledge's face turns him (contact); over or under it leaves the room; after that turn the flight runs in the second regime (softer fall, 600 pt/s cap) | RightLedge, RightTurn, @stage.open_sides, Flight | RETAINED |
| R4 | 0.1 s after that turn 7 teeth (48 pt) come out of the pillars' right faces (P1 ×2, P2, P3, P5, P6 ×2) | T1Up, T1Down, T2Down, T3Up, T5Up, T6Up, T6Down | RETAINED |
| A1 | The same turn shifts P4's gap up 48 pt: the way back is not the way out | P4Top, P4Foot | ADDED |
| A2 | Two teeth come out of P7's left face beside its gap 0.1 s after the door goes | P7Up, P7Down | ADDED |
| A3 | On the way back, as he leaves P3, P1's gap rises 48 pt (0.25 s) and two teeth come out of P1's right face where the gap was: climb to the new gap | P1Top, P1Foot, T1Mid | ADDED |

#### 012·5 · Bumper Chain

Why harder: The full measured chain and the reference's softer flight after the first turn, with two more blocks that move away from the height Nib aims at and ceiling teeth on the way home.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | No floor; Nib starts on L3 (bottom left); the door is enclosed (shelf, cover, ceiling, edge) | @terrain, @spawn, @exit, Cover, Flight | RETAINED |
| R2 | R3's stub (armed at spawn) turns him and retracts; L2's stub arms; after that turn the flight runs in the second regime (softer fall, 600 pt/s cap) | R3Stub, R3Turn, L2Stub, Flight | RETAINED |
| R3 | Heading left, L2 jumps up 48 pt (any height) as his left edge passes x 237: at the old height he flies under it and out | L2, L2Stub | RETAINED |
| R4 | L2's stub turns him and retracts; R1's stub arms | L2Turn, L2Stub, R1Stub | RETAINED |
| R5 | Heading right high, R1 slides up 48 pt (0.33 s) and R2's stub arms; R1's stub retracts two frames into the slide (a bare face: R1 turns nobody) | R1, R1Stub, R2Stub | RETAINED |
| R6 | R2's stub turns him and retracts; L1's stub arms | R2Turn, R2Stub, L1Stub | RETAINED |
| R7 | L1's stub turns him and retracts; R1's stub comes back out with that turn (a lure) | L1Turn, L1Stub, R1Stub, R1Turn | RETAINED |
| R8 | 3.4 s after the L1 turn R1 runs out of the room (0.17 s) and a stub appears under the ceiling | R1, R1Stub, CeilStub | RETAINED |
| R9 | Rising under the ceiling stub turns him; it retracts and the door's cover retracts up (137 pt/s); fly left onto the door shelf | CeilTurn, CeilStub, Cover | RETAINED |
| A1 | R2 drops 48 pt as he heads for it (its stub with it) | R2, R2Stub | ADDED |
| A2 | L1 jumps up 48 pt as he heads for it, like L2 (its stub with it) | L1, L1Stub | ADDED |
| A3 | On the way back to the door, teeth drop 132 pt out of the ceiling over x 192–432 once Nib is under their right end: a ceiling flyer is cut; dive under them, then climb to the door | BackTeeth | ADDED |

#### 013·1 · Ceiling Hop

Why harder: The reference room and its falling ledge; a second ledge gives way too and the second ceiling ends under your feet.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | Jump flips gravity (no jump; no flip in the air, only on a surface or just after leaving it); no floor under the ledges: falling out of the bottom kills | Flip, @terrain | RETAINED |
| R2 | Open top over the start ledge and at the ceiling gaps: a flip there leaves the room | @stage.kill_top_y | RETAINED |
| R3 | Ledge L2 falls 0.08 s after Nib lands on it, at 480 pt/s: flip up at once | L2 | RETAINED |
| R4 | A stub under the last ceiling; the door on the last ledge, there from the start | @terrain, @exit | RETAINED |
| A1 | Ledge L3 falls too, 0.3 s after a landing | L3 | ADDED |
| A2 | C2's last 96 pt retract as Nib walks under them upside down: he falls up out of the room | C2End | ADDED |
| A3 | Teeth come down under C3 0.25 s after Nib lands on it upside down: flip down to L3 at once | C3Teeth | ADDED |

#### 013·2 · Sliding Sky

Why harder: The reference sky race over the last pillar, with a second island that shrinks and teeth under the last one.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | Floor with five pillars; hanging islands: flip up to an island to pass a pillar, flip down after it | Flip, @terrain | RETAINED |
| R2 | The first flip under I1 starts the sky ceiling sliding right (171 pt/s) until it is gone: the top is open | Sky, @stage.kill_top_y | RETAINED |
| R3 | Rising under I2's left part shrinks it to a 48 pt piece at its right end in 0.23 s: miss it and leave through the top | I2 | RETAINED |
| R4 | The door is on the floor between P5 and the right wall from the start: pass P5 on the sky's underside before the sky has gone, flip down beyond it | @exit, Sky | RETAINED |
| A1 | I3 shrinks the same way when Nib rises under it | I3 | ADDED |
| A2 | Teeth come down under I4 0.3 s after Nib stands on it: flip down at once | I4Teeth | ADDED |

#### 013·3 · Elevator Door

Why harder: The reference elevator and sideways fall into the rising door, after a platform that gives way and an island that moves.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | No floor, no ceiling: platforms and islands alternate, each reached by a flip; a flip under the open sky leaves the room | Flip, @terrain, @stage.kill_top_y | RETAINED |
| R2 | Walking off the start ledge without a flip falls out of the bottom | @terrain | RETAINED |
| R3 | The right side is open: leaving it kills | @stage.open_sides | RETAINED |
| R4 | Reaching I4's underside makes I4 sink (121 pt/s) and the door rise on its pedestal (83 pt/s) | I4, Pedestal, Door | RETAINED |
| R5 | Jump under I4 turns gravity sideways: Nib falls right at his height and enters the door in that fall once it has risen to him; too early he flies over it and out of the right side | I4, Door, @stage.open_sides | RETAINED |
| A1 | Platform P2 falls 0.35 s after Nib lands on it: flip up at once | P2 | ADDED |
| A2 | Island I3 slides 96 pt right as Nib rises toward it | I3 | ADDED |

#### 013·4 · Flip Block

Why harder: The reference flip block (now deadly on every face), the nub that brings the ceilings, and teeth that shorten the last flip point.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | Only C1 at the start, open top elsewhere; ledges and bars over an open bottom; spawn in the tunnel between the bars; the door on the right ledge from the start | Flip, @terrain, @stage.kill_top_y, @spawn, @exit | RETAINED |
| R2 | A block in a lane under C1 falls with the gravity like a body (accelerates to ≈ 900 pt/s, a flip slows and reverses it): out of the bottom after a flip down, up to its dock after a flip up; in the room 0.5 s after the life's first flip up, 0.8 s after a later one; it kills on every face | FlipBlock | RETAINED |
| R3 | The wall nub retracts when Nib comes within ≈ 29 pt and three ceiling pieces slide in (they last the life): the right piece is the only way to the door | Nub, PieceL, PieceC, PieceBump, PieceR | RETAINED |
| A1 | Teeth pop on the upper bar's right end 0.25 s after Nib walks onto it: flip up to the right piece before them | BarTeeth | ADDED |

#### 013·5 · Saw Chase

Why harder: The full measured chase room; the shaft floor bites and an upper block moves under the flip.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | S of corridors (lower → shaft → upper, door upper left); half saws alternate floor / ceiling below, blocks alternate above: flip before each | Flip, @terrain, LowF1, LowC1, LowF2, LowC2, LowF3, LowC3 | RETAINED |
| R2 | The shaft roof opens as Nib rises in the shaft: a straight flip leaves the room; steer left onto the corridor ceiling | Roof, @stage.kill_top_y | RETAINED |
| R3 | Landing on the upper corridor floor starts a saw (Ø 144, fills the corridor) through the right wall at 1.15 x Nib's walk (281 pt/s; measured 280 vs 243); a Nib who comes down under the first ceiling block without landing starts it there, at the x a lander does (any state) | Chase, ChaseLine | RETAINED |
| R4 | Passing x 264 heading left opens the floor right of the door into a pit; the saw ends its run in it (measured: it rolled into the pit 103–104 s) | Pit, Chase | RETAINED |
| R5 | The door is entered in the air (during the last flip down) | @exit | RETAINED |
| R6 | A floor half saw grows and kills when Nib walks into it (owner statement 2026-12-17) | LowF1, LowF2, LowF3 | RETAINED |
| A1 | A half saw pops out of the shaft floor 0.3 s after Nib lands there: flip at once | ShaftSaw | ADDED |
| A2 | The second upper floor block slides 48 pt right as Nib flips over it | B2 | ADDED |

#### 014·1 · Spike Corridor

Why harder: Same two floors and four pop-up surprises; a second floor strip and a biting landing spot add two jumps.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | Physics: the normal run and jump (measured walk 246, jump 57–66 pt, gravity 2 350–2 700 = P-S2), with auto-run: after the first L / R press Nib keeps running that way with no button held (a wall stops him, only the other button turns him; every life starts standing) | @stage.baseline_physics, Phys | RETAINED |
| R2 | Two floors: the floor and a shelf over it, the door at the shelf's left end, a gap right of it | @terrain, @exit | RETAINED |
| R3 | Floor spikes (2 teeth) pop in 2 frames when Nib on the floor is 117 pt before them | FloorSpikes | RETAINED |
| R4 | A spring at the floor's right end throws Nib up through the gap to shelf height | Spring | RETAINED |
| R5 | Shelf spikes pop when Nib walking left on the shelf is 112 pt before them | ShelfSpikes | RETAINED |
| R6 | Just past the shelf spikes the shelf erodes into a 48 pt hole over the floor spikes (≤ 0.13 s) | Hole | RETAINED |
| R7 | Spikes pop right in front of the door when Nib walking left is 80 pt before them | DoorSpikes | RETAINED |
| R8 | The door is entered in the air (the jump over the door spikes) | @exit | RETAINED |
| A1 | A second floor strip pops before the spring when Nib lands past the first strip | FloorSpikes2 | ADDED |
| A2 | The shelf's right end, where the spring throw lands, grows teeth 0.25 s after the landing | LandTeeth | ADDED |

#### 014·2 · Rising Plates

Why harder: The same timed chain of rising plates in floaty gravity; the door ledge bites a slow landing and a short jump that scrapes up its face.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | Low gravity: 400 pt/s², fall cap 150, jump rise 206 (measured 390–410, 150, 206) | Phys | RETAINED |
| R2 | No floor (open bottom); start ledge left, door ledge high on the right wall; once plate E is gone (no way left to the door) the start ledge sinks like the pillars (ours, softlock guard) | @terrain, @exit, StartLedge | RETAINED |
| R3 | A spike block stands out of the bottom edge; its teeth pop in 2 frames when Nib in the air passes x 448 | Teeth, @terrain | RETAINED |
| R4 | Pillar A rises 0.5 s after the teeth at 285 pt/s: a real landing | PillarA | RETAINED |
| R5 | Pillar B rises 1.0 s after A at 285 pt/s, right of the spike block (looks like the bridge) | PillarB | RETAINED |
| R6 | A and B sink at 77 pt/s when Nib passes x 560–600 | PillarA, PillarB | RETAINED |
| R7 | Lift C rises 1.8 s after the sink starts at 92 pt/s to y 192 and carries Nib up | LiftC | RETAINED |
| R8 | Three saws (Ø 44) appear under the ceiling when C's top passes y 251 and drop onto C at 151 pt/s | Saw1, Saw2, Saw3 | RETAINED |
| R9 | Plate D rises 1.45 s after the saws at 91 pt/s to the ceiling: not solid | PlateD | RETAINED |
| R10 | Plate E rises 2.0 s after D at 86 pt/s and never stops while visible: from top 294 it shrinks from both ends while rising on, gone at top 220 in 0.85 s | PlateE | RETAINED |
| A1 | The door ledge's front module drops 0.2 s after a landing on it | LedgeFront | ADDED |
| A2 | Teeth pop on the door ledge's left face 0.4 s after Nib in the air comes up beside it: a short jump that scrapes up the face is cut | FaceTeeth | ADDED |

#### 014·3 · Speed Buttons

Why harder: The same three speed buttons and saw runs; a second strip makes both fast runs a double jump.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | Three corridors (spawn ledge top left, door bottom right), a post with a floor button under it in each; every life starts at the normal walk | Phys, @terrain, @exit | RETAINED |
| R2 | Button 1 sets the walk to 89 pt/s | Btn1, Slow1 | RETAINED |
| R3 | Saw 1 (Ø 72) comes out of the right wall 0.4 s after button 1, rolls left at 197 pt/s to the left end | Saw1 | RETAINED |
| R4 | 1.6 s after saw 1 appears a hole opens in shelf 1 by the left wall (0.3 s) | Hole1 | RETAINED |
| R5 | Button 2 sets the walk to 500 pt/s; spikes pop 0.1 s later 216 pt ahead | Btn2, Fast, Spikes2 | RETAINED |
| R6 | Button 3 at the right end: the spikes go down, a hole opens by the left wall 0.5 s later, saw 2 (Ø 88) appears at the right end 0.67 s later and rolls left at 585 pt/s | Btn3, Spikes2, Hole2, Saw2 | RETAINED |
| R7 | Saw 2 rests at the hole until the corridor-3 button (no timer); 1.0 s after the press it leaves the hole, is on the floor at 1.7 s and rolls right at 300 pt/s at 3.0 s; that button sets the walk to 91 pt/s | Saw2, Btn4, Slow2 | RETAINED |
| R8 | A 48 pt gap at the right end of shelf 1 (by saw 1's entry) | @terrain | RETAINED |
| A1 | A second strip pops before button 3 when Nib lands past the first one and stays up for the run back: two fast jumps each way | Strip2 | ADDED |

#### 014·4 · Shrinking Saw

Why harder: The same pulsing saw and wall-button run; the third button now has teeth above it, so the crossing is timed.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | Walk 594 pt/s, constant fall 54 pt/s (measured 594, 54) | Phys | RETAINED |
| R2 | Open room, no floor; spawn block top centre, a pole bottom centre | @terrain, @spawn | RETAINED |
| R3 | A saw on the pole grows to r 183 in 1.1 s at every life start | Saw | RETAINED |
| R4 | One wall button at a time (right, left, right, left, ≈ 95 pt apart): touching it removes it, shows the next and shrinks the saw 183 → 149 → 100 → 51; the wall elsewhere does nothing | Btn1, Btn2, Btn3, Saw | RETAINED |
| R5 | Button 4 shows on the left wall and moves to the right wall 0.87 s later | Btn4 | RETAINED |
| R6 | Touching button 4 retracts the saw and puts the door on the pole at once | Saw, Door | RETAINED |
| R7 | The door is entered in the air (Nib sinks onto it) | Door | RETAINED |
| A1 | Teeth pop on the right wall just above button 3 when button 2 is touched: cross too early and they cut | WallTeeth | ADDED |

#### 014·5 · Plate Conveyor

Why harder: The same heavy stairs and timed plate conveyor; the door pillar grows teeth, so the last drop is aimed.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | Heavy gravity 4 800 pt/s², fall cap 900, walk 234, jump rise ≈ 18 pt (measured) | Phys | RETAINED |
| R2 | No floor; spawn on pillar A, door on pillar B across a 96 pt gap no jump clears; ceiling opening top left | @terrain, @exit, @spawn | RETAINED |
| R3 | Five stair blocks go down to the left, away from the door; a walk-off falls between them | B1, B2, B3, B4, B5 | RETAINED |
| R4 | Crossing B3's right edge (in the air, hopping down from B4) sinks pillar A at 131 pt/s (the way back is gone) and starts a pure timer chain (measured, no waiting for Nib) | PillarA | RETAINED |
| R5 | Plate P1 (top 528) comes out of pillar A and moves left at 132 pt/s into the left wall; its left end is under the B2–B3 gap at 3.79 s; B1 pins a rider until the stairs fall | P1 | RETAINED |
| R6 | The five stairs fall together at 5.1 s (129 pt/s) | B1, B2, B3, B4, B5 | RETAINED |
| R7 | Lift E1 rises at 89 pt/s under the opening, lifts the rider off P1 at 6.7 s and stops in the opening (top 48, ≈ 12.1 s): a rider stays alive there. Once P2 is out of reach (14 s) it rises on through the opening and out (ours, softlock guard) | E1, @stage.kill_top_y | RETAINED |
| R8 | Plate P2 comes out of the right wall at 3.74 s (top 336), left at 132 pt/s through pillar B into the left wall | P2 | RETAINED |
| R9 | Lift E2 rises at 86 pt/s (top 429 at 14.35 s), stops under the opening (top 96) at ≈ 18.2 s; once P3 is out of reach (23 s) it rises on through the opening (ours, softlock guard, as E1's) | E2, @stage.kill_top_y | RETAINED |
| R10 | Plate P3 comes out of the left wall at 17.18 s (top 144) and moves right at 132 pt/s over the door into the right wall | P3 | RETAINED |
| R11 | The door is entered falling (from P3) | @exit | RETAINED |
| A1 | Teeth pop on pillar B's left half as Nib on P3 passes x 900: drop onto the door, not before it | DoorTeeth | ADDED |

#### 015·1 · Pillar Swap

Why harder: Same pillar, swapping door and teeth in its old place; the door's new side bites too, so only a fall straight into it is safe.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | Full-height pillar, a ledge across it, door on the left part, spawn on the right; no floor, no walls: the left half is reached only by wrapping through a side | @terrain, @stage.wrap_room | RETAINED |
| R2 | Nib in the left half past x 474 sends the door sliding right behind the pillar in 0.30 s (≈ 440 pt/s) to the right part | Door | RETAINED |
| R3 | 0.10 s after the door starts, teeth appear in 1 frame where the door was | OldTeeth | RETAINED |
| A1 | When the door arrives, teeth appear on the right part beyond it: land in the door, not beside it | NewTeeth | ADDED |

#### 015·2 · Saw Row Shift

Why harder: Same shelter, roof teeth, rising and shifting saw row; the door ledge bites beside the door.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | C shelter on the right wall (roof, arm, spawn shelf, a slot to drop through), door on a ledge at the left edge; no floor, no ceiling, no left wall | @terrain, @stage.wrap_room, @exit | RETAINED |
| R2 | Falling below the shelter raises teeth on its roof (≈ 0.1 s): a wrap down onto it lands on them | RoofTeeth | RETAINED |
| R3 | Falling on the right side to the row's height raises 5 saws (Ø 48, gaps 96) from the bottom edge in 0.45 s | Row1, Row2, Row3, Row4, Row5 | RETAINED |
| R4 | After the first pass through a gap, leaving the bottom slides the row right 96 pt at 135 pt/s: falling straight again hits a saw | Row1, Row2, Row3, Row4, Row5 | RETAINED |
| A1 | Teeth grow on the door ledge on both sides of the door as Nib comes down over it | LedgeTeethL, LedgeTeethR | ADDED |

#### 015·3 · Closed Niche

Why harder: Same niche, plug, spiking blocks and rising bar; block 4's safe end bites too if Nib stops there.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | Spawn in a niche, the door behind a plug; out through the side tunnel (wraps) onto block 4; blocks with 144 gaps (wider than a jump) over an open bottom | @terrain, @stage.wrap_room, @spawn | RETAINED |
| R2 | Moving left in the air across an x line at block 1's right end, at any height (also below the blocks, falling out of gap 2), sinks the plug (48 pt in 0.57 s): the niche opens | Plug | RETAINED |
| R3 | 0.1 s later teeth appear in 1 frame on blocks 2, 3 and the left third of block 4 | B2Teeth, B3Teeth, B4Teeth | RETAINED |
| R4 | Falling into gap 1 below the floor line raises a spiked bar from the bottom edge in 0.22 s under gap 1 and the floor ends | Bar | RETAINED |
| A1 | After the plug sank, a landing on block 4's safe part grows teeth there 0.3 s later (down again after 1 s) | SafeTeeth | ADDED |

#### 015·4 · Trunk Switches

Why harder: Same trunks and bumps; the saw belt now rolls in after B as a front to race, C sits high on T4's branch and its landing bites; the T3 stub still sinks under a resting Nib.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | Four full-height trunks make five columns; branches at three heights; the door on a ledge right of T4 over a slit; no floor, no ceiling: falls wrap | @terrain, @stage.wrap_room, @exit | RETAINED |
| R2 | Standing on a bump opens a trunk door (its lower segment retracts up in 0.47 s; the stub stays): A → T1, B → T2, D → T3, C → T4 | BumpA, BumpB, BumpD, BumpC, T1Door, T2Door, T3Door, T4Door | RETAINED |
| R3 | 0.22 s after B opens T2 a saw belt rolls in from behind the left wall as a front at 123 pt/s (pitch 96) and rolls right for good: behind the front wrapping down kills, ahead of it the bottom is open (the race to C); at the end only the slit between two saws | Belt01, Belt02, Belt03, Belt04, Belt05, Belt06, Belt07, Belt08, Belt09, Belt10, Belt11, Belt12 | RETAINED |
| R4 | C sits on T4's high branch: reached by falling through the T3 opening, out of column 4's bottom ahead of the belt front and wrapping onto the branches above | BumpC, @terrain | RETAINED |
| A1 | The T3 stub sinks 0.4 s after Nib lands on it: no rest between D and the column-4 fall | T3Stub | ADDED |
| A2 | A landing on C's branch grows teeth on its right part 0.3 s later (walk left onto C at once); they sink after 1 s | CTeeth | ADDED |

#### 015·5 · Five Bands

Why harder: The full measured climb, both giant-saw ways kept; the right-hand way to the door also bites at the edge, and the wrap back in lands before teeth that must be hopped to reach the door.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | Five full-width bands; holes with one-way lines at both edges (jump up through, stand on); sides wrap; climb C4 → C0 through H4, H3, H2, H1 | @terrain, @stage.wrap_room, H1Top, H1Bot, H2Top, H2Bot, H3Top, H3Bot, H4Top, H4Bot, H5Top | RETAINED |
| R2 | C3: within ≈ 270 of it a half saw pops out of B4 under H3, waits 0.4 s, rolls toward Nib at 215 pt/s | C3Saw | RETAINED |
| R3 | C4: walking right, teeth pop 20 pt ahead (not when coming from the right) | C4Teeth | RETAINED |
| R4 | C2: entering through H3 pops a ball between H3 and H2; 0.6 s later a ball rolls in through the left edge at 385 pt/s | C2Ball | RETAINED |
| R5 | C1: entering through H2 raises ball A at the right: left at 320, stops over H2 1.7 s, right again; ball B in through the left edge 2.5 s after A at 315 | C1BallA, C1BallB | RETAINED |
| R6 | C0: walking left on B1 past x 720 sends a giant saw (r 150, fills C0) in through the left edge at 430 pt/s | GiantSaw | RETAINED |
| R7 | C0: walking right toward the right edge also sends the giant saw in through the left edge (phone check L15-18; its trigger is UNKNOWN, ours the edge line x 1216, full height) | GiantSaw | RETAINED |
| A1 | C0: on the same edge line teeth pop at the right edge | EdgeTeeth | ADDED |
| A2 | C0: landing by the left edge (in from the right edge) pops teeth between Nib and the door: hop them on the way in | WrapTeeth, @exit | ADDED |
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
| jump it at its left turn (bypass check) | – |

#### 011·2 · Turn Decision

Solution: `wait 14 · dir r · to 352 · jump 30 · grounded · to 640 · jump 30 · grounded · to 1080`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk into the patrol saw | – |
| cross it, then wait | Roller |
| walk into the roller | Roller |
| cross late, jump back, then walk to the door after the giant | Saw, Roller, PopUp |
| jump back over the rusher, hop the roller, wait at x 250: the giant grows where the rusher stopped | Saw, Roller |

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
| drop straight off the ledge (the swap fires for any drop) | SawA, SawB |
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
| walk off saw 3's front onto the ledge | Saw3, DoorPop |
| ride saw 1 all the way back (softlock guard) | Saw1 |
| hop the second saw, then miss saw 3 (softlock guard) | Saw2b, Saw3 |

#### 012·1 · Rising Ledge

Solution: `grounded · jump 2 · wait 10 · jump 2 · wait 10 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · clear 120`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk off the start ledge | – |
| tap L once and let go: the run goes on right off the ledge | – |
| hold L from the spawn (playtest 2026-12-17): one step left, then the run goes right off the ledge while L is still held | – |
| one ground jump, no flap | – |
| fly along the ceiling: the teeth drop onto him | CeilTeeth |
| fly low at the ledge's old height | Ledge |

#### 012·2 · Pillar Drop

Solution: `grounded · jump 2 · wait 38 · jump 2 · wait 17 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 33 · jump 2 · wait 22 · jump 2 · wait 24 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 24 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 24 · jump 2 · wait 11 · jump 2 · wait 11 · jump 2 · wait 11 · jump 2 · wait 11 · jump 2 · wait 11 · jump 2 · wait 21 · jump 2 · wait 24 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 24 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 21 · jump 2 · wait 33 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 24 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 28 · jump 2 · clear 120`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk off the pillar | – |
| tap L on the pillar and let go: the run goes on right off it | – |
| fly in above B2 (between B1 and B2): the stub only turns at B2's height, out of the room | – |
| fly left over the pillar before it goes | B2Turn |
| stay low after the wall turn: follow B3 out | B3, B3Stub |
| fly over the lid and the door | B1Turn |
| come in high: the lid's teeth | LidTeeth |

#### 012·3 · Closing Spikes

Solution: `grounded · jump 2 · wait 22 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 13 · jump 2 · wait 19 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 13 · jump 2 · wait 22 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · clear 120`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| press R on the block: the run starts left (no step), the block shrinks, off its edge | Block |
| come back at the take-off height: the ceiling spur | StubTurn, CeilSpur |
| fly under the stub | – |
| come back low | StubTurn, FloorRow |
| come back high | StubTurn, CeilRow |

#### 012·4 · Pillar Slalom

Solution: `grounded · jump 2 · wait 1 · jump 2 · wait 1 · jump 2 · wait 1 · jump 2 · wait 1 · jump 2 · wait 19 · jump 2 · wait 21 · jump 2 · wait 43 · jump 2 · wait 21 · jump 2 · wait 10 · jump 2 · wait 10 · jump 2 · wait 10 · jump 2 · wait 71 · jump 2 · wait 10 · jump 2 · wait 10 · jump 2 · wait 10 · jump 2 · wait 16 · jump 2 · wait 25 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 32 · jump 2 · jump 2 · wait 18 · jump 2 · wait 18 · jump 2 · wait 22 · jump 2 · wait 2 · jump 2 · wait 20 · jump 2 · wait 45 · jump 2 · wait 5 · jump 2 · wait 9 · jump 2 · wait 1 · jump 2 · jump 2 · jump 2 · jump 2 · jump 2 · jump 2 · jump 2 · jump 2 · jump 2 · jump 2 · jump 2 · jump 2 · jump 2 · wait 1 · jump 2 · wait 43 · jump 2 · wait 17 · jump 2 · wait 3 · jump 2 · jump 2 · jump 2 · jump 2 · wait 1 · jump 2 · wait 18 · jump 2 · wait 2 · jump 2 · wait 24 · jump 2 · clear 120`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| fly on over the right ledge | Door |
| push P7's left face after the door goes | Door, P7Down |
| push P6's toothed face on the way back | RightTurn, T6Down |
| fly back into P1's old gap: the teeth where it was | RightTurn, P1Foot, T1Mid |
| one ground jump, no flap | – |

#### 012·5 · Bumper Chain

Solution: `grounded · jump 2 · wait 18 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 21 · jump 2 · wait 20 · jump 2 · wait 10 · jump 2 · wait 11 · jump 2 · wait 21 · jump 2 · wait 24 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 24 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 24 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 15 · jump 2 · wait 11 · jump 2 · wait 18 · jump 2 · wait 24 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 24 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 24 · jump 2 · wait 36 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 11 · jump 2 · wait 11 · jump 2 · wait 15 · jump 2 · wait 24 · jump 2 · wait 23 · jump 2 · wait 24 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 24 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 24 · jump 2 · wait 16 · jump 2 · wait 4 · jump 2 · jump 2 · jump 2 · wait 11 · jump 2 · wait 11 · jump 2 · wait 11 · jump 2 · wait 6 · jump 2 · wait 6 · jump 2 · wait 6 · jump 2 · wait 6 · jump 2 · wait 6 · jump 2 · wait 6 · jump 2 · wait 6 · jump 2 · wait 6 · jump 2 · wait 6 · jump 2 · wait 6 · jump 2 · wait 6 · jump 2 · wait 6 · jump 2 · wait 6 · jump 2 · wait 6 · jump 2 · wait 6 · jump 2 · wait 6 · jump 2 · wait 6 · jump 2 · wait 6 · jump 2 · wait 6 · jump 2 · wait 6 · jump 2 · wait 6 · jump 2 · wait 6 · jump 2 · wait 6 · jump 2 · wait 6 · jump 2 · wait 6 · jump 2 · wait 6 · jump 2 · wait 6 · jump 2 · wait 10 · jump 2 · wait 14 · jump 2 · wait 14 · jump 2 · wait 14 · jump 2 · wait 14 · jump 2 · wait 14 · jump 2 · wait 14 · jump 2 · wait 14 · jump 2 · wait 14 · jump 2 · wait 34 · jump 2 · wait 23 · jump 2 · wait 23 · jump 2 · wait 18 · jump 2 · wait 11 · jump 2 · wait 11 · jump 2 · clear 120`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| one ground jump, no flap | – |
| stay at L2's old height | R3Turn, L2 |
| stay at R2's old height | R1, R2 |
| stay at L1's old height | R2Turn, L1 |
| fly on at R1's height after its slide (its stub is in: no turn, out of the room) | R1 |
| follow R1's lure at the end | L1Turn, R1, CeilStub |
| hug the ceiling back to the door | CeilTurn, BackTeeth |

#### 013·1 · Ceiling Hop

Solution: `grounded · dir r · to 110 · jump 2 · wait 30 · dir 0 · grounded · dir r · to 320 · dir 0 · wait 4 · jump 2 · grounded · dir r · to 410 · dir 0 · wait 4 · jump 2 · grounded · dir r · to 480 · jump 2 · grounded · jump 2 · wait 30 · dir 0 · grounded · wait 4 · dir r · jump 2 · wait 25 · dir 0 · grounded · dir r · jump 2 · grounded · wait 4 · jump 2 · grounded · dir l · to 1170 · clear 240`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| flip up from the start ledge | – |
| walk off the start ledge | – |
| late flip after walking off L1 (no air flip) | – |
| land on C2's end | C2End |
| stand on L2 | L2 |
| stand on L3 | L3 |
| rest on C3 | L2, C3Teeth |

#### 013·2 · Sliding Sky

Solution: `grounded · dir r · to 80 · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · jump 2 · grounded · to 1212 · dir 0 · wait 4 · jump 2 · grounded · dir l · to 1212 · clear 240`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| flip under I2's left edge | Sky, I2 |
| stand on I4 | I4Teeth |
| too late for the sky over P5 | Sky |

#### 013·3 · Elevator Door

Solution: `grounded · dir r · to 100 · dir 0 · wait 4 · jump 2 · grounded · dir r · to 180 · dir 0 · wait 2 · jump 2 · wait 10 · dir r · wait 16 · dir 0 · grounded · dir r · jump 2 · wait 40 · dir 0 · grounded · dir r · jump 2 · grounded · jump 2 · wait 40 · dir 0 · grounded · dir r · jump 2 · wait 10 · dir 0 · grounded · dir r · to 900 · jump 2 · wait 40 · dir 0 · grounded · wait 100 · jump 2 · clear 240`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk off the start ledge | – |
| stand on platform P2 | P2 |
| rise straight under I3's old place | I3 |
| jump under I4 at once (door still low) | I4, Door |
| ride I4 down to the end | I4 |
| jump under I4 too late (under the door) | I4, Pedestal |

#### 013·4 · Flip Block

Solution: `grounded · dir l · to 445 · jump 2 · wait 40 · dir 0 · grounded · dir l · wait 8 · jump 2 · wait 12 · dir 0 · grounded · dir l · to 66 · dir 0 · wait 4 · jump 2 · grounded · wait 4 · jump 2 · grounded · dir r · to 200 · jump 2 · wait 20 · dir 0 · grounded · dir r · jump 2 · wait 30 · dir 0 · grounded · dir r · to 752 · jump 2 · wait 42 · dir 0 · grounded · dir r · to 1030 · jump 2 · wait 10 · dir 0 · grounded · dir r · to 1164 · clear 240`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk off the lower bar | – |
| walk on C1 into the docked block | FlipBlock |
| stand under the dock | FlipBlock |
| go for the door before the nub | FlipBlock |
| stop on the upper bar's end | Nub, BarTeeth |
| flip up too early for the right piece | Nub |
| flip up under the centre piece's place before the nub | FlipBlock |

#### 013·5 · Saw Chase

Solution: `grounded · dir r · to 280 · jump 2 · to 424 · jump 2 · to 568 · jump 2 · to 712 · jump 2 · to 856 · jump 2 · to 1000 · jump 2 · grounded · to 1116 · dir 0 · jump 2 · wait 27 · dir l · grounded · jump 2 · to 960 · jump 2 · to 815 · jump 2 · to 672 · jump 2 · to 527 · jump 2 · to 384 · jump 2 · to 180 · jump 2 · clear 240`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk into the first floor saw | LowF1 |
| wait in the shaft | ShaftSaw |
| flip straight up the shaft | Roof |
| stop in the upper corridor | Chase |
| dip under the first ceiling block without landing, stop on the ceiling | ChaseLine, Chase |
| walk to the door on the floor | Pit, Chase |

#### 014·1 · Spike Corridor

Solution: `grounded · dir r · to 538 · jump 30 · grounded · to 920 · jump 30 · grounded · to 1130 · jump 30 · aim 1212 · aim 1100 · dir l · to 800 · jump 30 · grounded · wait 2 · to 656 · jump 30 · grounded · to 222 · jump 30 · clear 240`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk the floor | FloorSpikes |
| walk on after the first strip | FloorSpikes2 |
| turn back where the spring lands | LandTeeth |
| walk the shelf | ShelfSpikes |
| fall through the hole and turn back | Hole, FloorSpikes2 |
| walk into the door | DoorSpikes |

#### 014·2 · Rising Plates

Solution: `grounded · dir r · to 128 · jump 30 · to 456 · dir 0 · grounded · wait 8 · dir r · jump 30 · wait 22 · dir l · to 330 · dir 0 · grounded · to 370 · dir 0 · wait 240 · dir r · jump 30 · to 1030 · dir 0 · grounded · wait 200 · dir r · jump 30 · to 1180 · clear 240`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk off the start ledge | – |
| drop into the pit where lift C waits, before it rises | – |
| float straight right | Teeth |
| jump to the bridge | PillarA, PillarB |
| ride C to the top | Saw2 |
| land on plate D | PlateD |
| wait on plate E | PlateE |
| stop on the door ledge's front | LedgeFront |
| jump short and scrape up the ledge face | FaceTeeth |
| float back to the start ledge and wait | PlateE, StartLedge |

#### 014·3 · Speed Buttons

Solution: `grounded · dir r · to 640 · to 120 · grounded · to 640 · to 836 · jump 8 · grounded · wait 3 · jump 8 · grounded · dir l · jump 8 · grounded · to 120 · grounded · to 640 · to 1224 · clear 300`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk on after button 1 | Saw1 |
| wait at button 1 | Saw1 |
| run on after button 2 | Spikes2 |
| run on after the first strip | Strip2 |
| wait at button 3 | Saw2 |
| walk back without a jump | Strip2 |
| rest in corridor 3 | Saw2 |

#### 014·4 · Shrinking Saw

Solution: `dir r · to 1230 · wait 70 · to 70 · dir 0 · wait 15 · to 1230 · dir 0 · wait 100 · to 676 · dir 0 · clear 300`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| sink by the first button | – |
| go to button 4's first place | Btn4 |
| cross to button 3 at once | WallTeeth |

#### 014·5 · Plate Conveyor

Solution: `grounded · dir l · to 904 · jump 6 · grounded · to 784 · jump 6 · grounded · to 664 · jump 6 · grounded · dir 0 · wait 198 · dir l · to 540 · dir 0 · grounded · wait 150 · grounded · wait 226 · dir r · to 360 · dir 0 · grounded · wait 64 · dir r · wait 30 · dir 0 · grounded · wait 441 · dir r · to 360 · dir 0 · grounded · dir r · wait 16 · dir 0 · wait 268 · dir r · wait 14 · dir 0 · clear 300`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk off pillar A | – |
| jump the pillar gap | – |
| walk down the stairs | – |
| drop off B3 before P1 comes | PillarA |
| step off B3 after P1 has passed | P1 |
| wait on B3 | PillarA, B3 |
| stay on E1 at the opening after P2 has gone (softlock guard) | E1 |
| ride P2 into the left wall | P2 |
| let P3 pass and stay on E2 | E2, P3 |
| drop off P3 onto the pillar's front | DoorTeeth |
| drop off P3 too early | – |

#### 015·1 · Pillar Swap

Solution: `dir r · to 1290 · wait 6 · to 470 · dir 0 · wait 20 · dir l · to 10 · wait 4 · to 708 · dir 0 · clear 300`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| fall onto the old door place | Door, OldTeeth |
| land beside the moved door | Door, NewTeeth |

#### 015·2 · Saw Row Shift

Solution: `dir l · to 380 · dir 0 · wait 40 · dir l · to 72 · dir 0 · clear 300`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| drop out of the shelter straight down | RoofTeeth |
| fall through the same gap twice | Row3 |
| land on the ledge beside the door | LedgeTeethL, LedgeTeethR |

#### 015·3 · Closed Niche

Solution: `dir l · to 10 · wait 4 · to 1160 · wait 60 · to 520 · grounded · dir 0 · wait 6 · dir r · to 600 · dir 0 · wait 18 · dir r · to 1230 · dir 0 · grounded · dir r · to 1290 · wait 8 · to 192 · dir 0 · clear 240`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| jump from block 1 toward the door | Plug, Bar |
| fall back onto block 2 | Plug, B2Teeth |
| stop on block 4 | Plug, SafeTeeth |
| jump off block 4, come back and stop | Plug, SafeTeeth |

#### 015·4 · Trunk Switches

Solution: `dir r · to 200 · wait 20 · dir l · to 110 · dir 0 · grounded · wait 30 · dir r · to 350 · wait 60 · grounded · dir l · to 498 · dir 0 · wait 30 · dir l · to 420 · dir 0 · grounded · dir r · to 700 · grounded · to 840 · wait 10 · grounded · dir l · to 660 · dir 0 · grounded · dir r · to 750 · dir 0 · wait 30 · dir r · to 1000 · dir 0 · grounded · dir r · to 1070 · dir 0 · grounded · dir l · to 1014 · dir 0 · grounded · wait 60 · dir r · to 1180 · dir 0 · grounded · wait 26 · dir r · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| wait on the T3 stub | BumpA, BumpB, BumpD, Belt01, T3Stub |
| dawdle after D: the belt closes column 4 | Belt01 |
| stand where you land on C's branch | CTeeth |
| walk right from C at once | BumpC, CTeeth |
| drop down the slit onto a saw | BumpC, Belt01 |

#### 015·5 · Five Bands

Solution: `hop · dir l · to 10 · wait 4 · to 936 · dir 0 · hop · hop · dir l · to 630 · dir r · to 1290 · wait 4 · to 360 · dir 0 · hop · hop · dir r · to 648 · dir 0 · hop · wait 20 · hop · dir l · to 540 · dir 0 · wait 145 · dir r · to 1030 · dir 0 · hop · hop · dir l · to 730 · dir r · to 1200 · jump 30 · grounded · to 138 · jump 30 · grounded · to 304 · dir 0 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk right in C4 | C4Teeth |
| walk straight to H3 in C3 | C3Saw |
| wait on H3 in C2 | C2Ball |
| stay on H2 in C1 | C1BallA |
| walk left to the door on B1 | GiantSaw |
| go right from H1 and wrap | EdgeTeeth, GiantSaw |
| jump over the edge line and wrap | EdgeTeeth, GiantSaw |
| walk to the door after the wrap | GiantSaw, WrapTeeth |
<!-- generated:end routes -->

## Evidence (tests, device, validator)

<!-- generated:begin evidence -->
Test run: `tests/output/scope_batch.json` · 2026-12-18T11:38:41 · Godot 4.7.2-stable (official) · 466 tests · 13284 checks · 0 failed · 1 skipped · 245.8 s · scope batch

Device replay (state-based, `qa_app.py play`): 25/25 stages cleared first try, 0 time stretch, avg FPS 57.6–59.7 (device_play_1-15.json)

Validator: 0 errors · 0 warnings · 10 info (report-only)

| Stage | Code | Severity | Message |
|---|---|---|---|
| l011_s05 | EXIT_UNREACHABLE | info | no static jump path to exit (1176.0, 576.0); dynamic: bot-verified (Saw1, Saw3: suite 19 plays the solution) |
| l012_s01 | EXIT_UNREACHABLE | info | no static jump path to exit (1152.0, 336.0); dynamic: bot-verified (Flight: suite 19 plays the solution) |
| l012_s05 | EXIT_UNREACHABLE | info | no static jump path to exit (24.0, 144.0); dynamic: bot-verified (Flight: suite 19 plays the solution) |
| l013_s01 | EXIT_UNREACHABLE | info | no static jump path to exit (1170.0, 480.0); dynamic: bot-verified (Flip: suite 19 plays the solution) |
| l013_s03 | EXIT_UNREACHABLE | info | no static jump path to exit (1176.0, 528.0); dynamic: bot-verified (Flip: suite 19 plays the solution) |
| l013_s04 | EXIT_UNREACHABLE | info | no static jump path to exit (1164.0, 528.0); dynamic: bot-verified (Flip: suite 19 plays the solution) |
| l013_s05 | EXIT_UNREACHABLE | info | no static jump path to exit (120.0, 240.0); dynamic: bot-verified (Flip: suite 19 plays the solution) |
| l014_s02 | EXIT_UNREACHABLE | info | no static jump path to exit (1224.0, 144.0); dynamic: bot-verified (Phys: suite 19 plays the solution) |
| l015_s02 | EXIT_UNREACHABLE | info | no static jump path to exit (72.0, 480.0); dynamic: bot-verified (wrap_room: suite 19 plays the solution) |
| l015_s04 | EXIT_UNREACHABLE | info | no static jump path to exit (1224.0, 384.0); dynamic: bot-verified (wrap_room: suite 19 plays the solution) |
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
| 011·5 | 8 | 3 / 5 / 0 | 8 / 0 / 0 | – |
| 012·1 | 2 | 2 / 0 / 0 | 2 / 0 / 0 | – |
| 012·2 | 2 | 2 / 0 / 0 | 2 / 0 / 0 | – |
| 012·3 | 2 | 2 / 0 / 0 | 2 / 0 / 0 | – |
| 012·4 | 2 | 2 / 0 / 0 | 2 / 0 / 0 | – |
| 012·5 | 2 | 2 / 0 / 0 | 2 / 0 / 0 | – |
| 013·1 | 13 | 7 / 6 / 0 | 12 / 1 / 0 | – |
| 013·2 | 11 | 2 / 9 / 0 | 5 / 6 / 0 | – |
| 013·3 | 12 | 9 / 2 / 1 | 12 / 0 / 0 | pause-stuck after step 35 'to 900' |
| 013·4 | 14 | 9 / 5 / 0 | 14 / 0 / 0 | – |
| 013·5 | 6 | 5 / 1 / 0 | 4 / 2 / 0 | – |
| 014·1 | 11 | 3 / 8 / 0 | 8 / 3 / 0 | – |
| 014·2 | 7 | 4 / 3 / 0 | 7 / 0 / 0 | – |
| 014·3 | 9 | 5 / 4 / 0 | 9 / 0 / 0 | – |
| 014·4 | 4 | 1 / 3 / 0 | 2 / 2 / 0 | – |
| 014·5 | 16 | 4 / 12 / 0 | 16 / 0 / 0 | – |
| 015·1 | 4 | 1 / 3 / 0 | 2 / 2 / 0 | – |
| 015·2 | 2 | 1 / 1 / 0 | 2 / 0 / 0 | – |
| 015·3 | 9 | 6 / 3 / 0 | 7 / 2 / 0 | – |
| 015·4 | 24 | 10 / 13 / 1 | 11 / 13 / 0 | pause-stuck after step 9 'to 350' |
| 015·5 | 22 | 12 / 10 / 0 | 14 / 8 / 0 | – |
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

**2026-12-16 home session (19:00–).** Transfer archive verified (SHA-256 OK) and unpacked to `~/qaplay-runs/batch03`
(the `.tar` and `.sha256` kept). Done: measured notes L14 + L15 (two agents in parallel); L13 gravity-flip engine and
the L013 routes (bots 5/5); engine for L14 (per-stage physics, speed buttons, non-solid blocks) and L15 (wrap room,
saw roll toward Nib, conveyor); DRAFT specs L014 + L015 (bots clear, wrong routes die); engine fixes found by the
drafts (non-solid blocks pushed Nib; a hidden saw's first `rise` frame killed at full height; blocks entering from
below counted as solids outside the room); feasibility probes 11–15. Pencil: the pen.dev plan's MCP usage limit is
reached for this billing period, so the cards are generated as data (`design/specs/lNNN.pencil.js`) but **not placed
in Pencil**; placing them needs the owner (plan upgrade or the next period).

**2026-12-16 evening (home).** Pencil reconnected: board **70 — Batch 03 Design Gate** holds the 25 cards of
L011–L015 generated from the spec (R21 renderer + saws, one-way lines, gravity flip; UNKNOWN / not-approved notes in
pink). 014·5 reworked to the measured pure timer (owner-approved: no plate waits for Nib) and its softlock closed
(owner-approved: once P3 is out of reach, E2 rises on through the opening at 23 s, the same death as riding E1 out;
new wrong route "let P3 pass and stay on E2"). Full regression green (see the test run line above).

**2026-12-17 00:05 — end of day checkpoint.** Offline Design Gate pass committed (`95c7ac2`): softlocks 011·5,
014·2, 015·3 closed by a natural death only once the level can no longer be cleared (no timing / difficulty change,
one wrong route each); bypasses 013·5 and 015·5 confirmed in Godot and closed, 011·1 none; clear video contradictions
applied reference-first with A rows; generic engine options (TRAP_CATALOG). Board 70: the 13 changed cards re-placed
from the spec, saved by the owner and committed (`46178c8`). Last full regression GREEN 451 pass / 0 fail / 1 skip
(suite 19 timing LONG, warning only); `1-10 --check` clean; probes bypass 0. Pending: phone checklist, contradictions
011-4d / U11 / U16 / L15-13, the owner decisions below. Resume card: [HANDOFF_BATCH_03.md](HANDOFF_BATCH_03.md).

### Owner checklist

1. **Phone pass** (pending, phone busy): [research/batch03_phone_checklist.md](research/batch03_phone_checklist.md).
2. **Design Gate**: review board 70 in `design/level-devil.pen`, the video contradictions (end of the checklist) and
   the open decisions (012·1 ceiling band, 014·3 saw-2 drop 2.2 s vs the measured 2.97 s, every UNKNOWN placeholder).
3. **Offline pass decisions** (2026-12-16 late): 011·5 unguarded bottom-left pocket (as the reference) and the kept
   creative route (ride saw 1 back, drop onto saw 3); 015·4 C branch 48 pt short of T4 and one switch art for 014/015;
   new A rows 014·2 FaceTeeth, 015·3 SafeTeeth sink + re-arm, 015·4 CTeeth.

## Design Gate status (hand-written, 2026-12-17)

Review of [templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md) § Design Gate against checkpoint `3d9d02c`.
**Not passed.** Three items block it: the L013 UNKNOWN right halves and doors (G3), the owner decisions (G4) and
the PNG export (G13). Everything else is met by the generated sections above.

| # | Gate item | Status | Evidence / what is missing |
|---|---|---|---|
| G1 | Mapping table per stage | met | R/A mapping above, 25/25 stages |
| G2 | 100 % researched reference traps RETAINED, in order | met for researched parts | `build_batch01.py 11-15 --check` clean; L013 S1–S4 right halves were never captured (see G3) |
| G3 | No retained trap UNKNOWN (or written deferral) | met after the L013 rework (deferral approved 2026-12-17) | UNKNOWN lines in the specs: L011 16, L012 11, L013 13, L014 8, L015 13. Gate-critical: L013 S1–S4 right halves and the S2 / S4 doors are our own placeholders. Settled by the phone pass ([research/batch03_phone_checklist.md](research/batch03_phone_checklist.md), ★ steps 14–17) |
| G4 | Every CHANGED item approved in writing | met (2026-12-17) | D1–D18 approved by the owner; implementation pending |
| G5 | ADDED traps on every stage | met | A ≥ 1 on all 25 stages (overview) |
| G6 | Windows ≤ reference, ≥ tier floor | met | Narrowest: 014·1 7 f (D4 floor 7 f); every D5 stage ≥ 8 f; flight / ride / wrap stages have no take-off window |
| G7 | Tier ≥ reference tier | owner check | Declared tiers D3–D5; the owner confirms by play (a passing bot is no proof) |
| G8 | Skip check | met, with D3 open | Probes: bypass 0 on 25 stages; 013·5 and 015·5 closed; 011·1 none; 012·1 ceiling flyer = D3 |
| G9 | Solution written, feasible under P-S2 | met | Bots clear 25/25 (suite 19) |
| G10 | "Why harder" per stage | met | `why` in every spec |
| G11 | Phase 4.2.1 tooling | met | Wrong routes die (suite 19); probe "stuck" 014·1 = 2 and 015·4 = 1 are bot-script desyncs (D10) |
| G12 | No hints, VTC | met | Suite 27 green on all produced stages; `pre_motion_tells` off |
| G13 | Pencil boards drawn and exported to PNG | met (2026-12-17) | Board 70 `GvLBc`: all 25 cards re-placed from the spec after D1–D18, saved by the owner (`33bb128`); PNGs `docs/screenshots/phase-4-2/design_gate/011-1_…` … `015-5_…` + `00_overview_batch03.png` |
| G14 | Owner approval | **approved (owner, 2026-12-18)** | "Tôi chính thức duyệt Design Gate G14 cho Batch 03, Level 011–015. Giữ nguyên toàn bộ gameplay đã nghiệm thu." After the home re-test, the difficulty probe and the 9-stage manual QA |

### Decisions for the owner (D1–D10)

Recommendation in the last column; the owner's answer is written here with the date.

| # | Stage | Question | Recommendation |
|---|---|---|---|
| D1 | 011·5 | Bottom-left pocket has no guard (the reference has none either) | Accept: a guard saw there could be ridden to the door (new bypass) |
| D2 | 011·5 | Creative route "ride saw 1 back, drop onto saw 3": faces R1–R4, skips the A1 hop, ≈ 9 f window | Accept: every reference challenge is still faced and the window is tight |
| D3 | 012·1 | A ceiling flyer passes over A1 (the teeth finish dropping at y ≈ 180) | Close it: trigger A1 later so it drops onto a ceiling flyer (no change at frame 0, VTC kept); confirm with a wrong route in suite 19. Alternative: extend A1 to the top band |
| D4 | 015·4 | C's branch stops 48 pt short of T4 (our Nib is wider); one switch art for 014 and 015 | Accept both |
| D5 | 014·2, 015·3, 015·4 | New A rows: 014·2 FaceTeeth, 015·3 SafeTeeth sink + re-arm, 015·4 CTeeth | Accept: each puts back the difficulty that a reference-first fix removed |
| D6 | 014·3 | Saw-2 drop 2.2 s (ours) vs 2.97 s measured | Decide after phone step 19: if the reference drops on a timer, keep 2.2 s as a written exception (earlier = harder); if it waits for the button, follow the reference |
| D7 | 011–015 | Ratify the video fixes applied in `95c7ac2`: 011-2a `turn_once` + A2 roller, 011-2b `duck`, 011-5a `kill_band 0.5` + A2 DoorPop, 012-1 `flight_ground_start` (012·1 R4 removed), 012-13 slabs, 012-17 stub retract, U13 accelerating block + A2 FlipBlock2, L14-2, L15-6, L15-7 / L15-8 | Approve: each follows the video (reference-first) and adds an A row where the reference was easier |
| D8 | 013·1–013·4 | Right halves and the S2 / S4 doors are UNKNOWN placeholders | No deferral: replay in the phone pass (landscape, no Skip), then rework the specs |
| D9 | 012·4, 012·5 | Engine approximations: 012·5 ceiling stub turns Nib from below (`v_margin`), 012·4 door wrap drawn as a dip, flight bots use fixed tap schedules, validator / probe do not model flight or rides (info only) | Accept as documented; revisit in a later engine pass |
| D10 | 014·1, 015·4 | Probe "stuck" after a 2 s pause = timed bot script desync, not a softlock | Accept as recorded |

### Phone pass 2026-12-17 (owner plays, passive capture `B03P` 09:08–09:25, `B03Q` 09:49–10:26)

Evidence per level (frame times, answers, effect on the spec):
[l13_replay](research/batch03_l13_replay.md), [l11_phonecheck](research/batch03_l11_phonecheck.md),
[l12_phonecheck](research/batch03_l12_phonecheck.md), [l14_phonecheck](research/batch03_l14_phonecheck.md),
[l15_phonecheck](research/batch03_l15_phonecheck.md). Played: L13 S1–S5 all cleared by play (S2 and S4 doors seen
for the first time); L11 S1–S4 cleared (S5 left); L12 S1–S3 cleared (S4 left after 5 lives, S5 not reached);
L14 S1–S3 cleared (S4 left, S5 not reached); L15 S1–S4 cleared (S5 6 deaths, not cleared). Skip never used.
Owner statements (2026-12-17, by play, not on this video): 013·5 walking into the floor half saw makes it grow and
kill; 014·5 a Nib who stays on E1 stops at the left ceiling opening, alive, and the stage can no longer be cleared;
012·5 the run cannot be slowed (012-15 not performable: x and time are equivalent).

New and updated decisions (gameplay changes; nothing applied before the owner answers):

| # | Stage | Reference (new evidence) | Recommendation |
|---|---|---|---|
| D6 (upd.) | 014·3 | Saw 2 waits for the corridor-3 button (no timer, 40 s wait); after the press it leaves the hole +1.0 s, floor +1.7 s, rolls +3.0 s ("2.97 s" was the roll) | Copy the reference timing (ours shows it 1.2 s later and rolls 0.5 s earlier) |
| D11 | 014·5 | E1 stops at the opening; a rider stays alive, stage unclearable | E1 stops like the reference; once the stage can no longer be cleared it rises on and kills (softlock rule, as E2). Rewrite the E2 guard reason (it cited "the same death as riding E1 out") |
| D12 | 013·1–013·5 | Contradicts the draft in S1–S4: no air flip (only from a surface or 0.03–0.07 s after leaving it); S1 5 ledges / 4 ceilings, open top over the start, ledge 3 falls 0.08 s after landing; S2 door on the floor at the right wall, I3/I4 static; S3 open right side, I4 sinks, door block rises, Jump under I4 turns gravity sideways; S4 spawn x ≈ 640, door on the right ledge, wall nub is a trigger that slides in 3 ceiling pieces, the flip block kills on its sides; S5 floor half saw grows and kills | Rebuild L013 S1–S4 from the replay (reference-first), engine: air-flip grace window, falling ledge, sideways gravity, nub trigger, lethal block sides, growing half saw; then A rows per stage |
| D13 | 011·2 | The chase stops once an airborne Nib passes the saw's right edge (not only at a left turn); the giant comes only after the chaser sank under Nib, where it stopped | Follow the reference |
| D14 | 011·4 | Shaft saws run on a timer from the wall swap (+0.95 / +1.44 s), not on the landing; ladder saw climbs ≈ 0.9 s after parking | Follow the timer trigger with the reference times; keep the ladder saw at 0.8 s (tighter, allowed) |
| D15 | 011·5 | Saw 1 shows ≈ 1.0 s after the first R (ours 0.35 s); saw 3 ≈ 0.5 s after x 980 (ours 0) | Keep ours (earlier = harder) until the old capture is re-read with the same method |
| D16 | 012·1–012·3 | A held L / R gives one step, then the auto-run (no "move while held"); B2 turns only a flyer at B2's own height; after the B2 turn the fall is capped (second flight regime) | Fix the flight rule and narrow `B2Turn` (harder); re-justify 012·2 lid and 012·3 A1 `WalkTeeth`; model the fall cap as in the reference |
| D17 | 014·4 | A spawn jump exists but hits the ceiling at once (≈ 48 pt headroom; ours 72) | Lower the spawn ceiling to 48 pt |
| D18 | 015·5 | The giant saw also comes on the right-hand way (ours calls it untouched) | Re-map the saw half of A1 as an R row and add a new A row; fix the `why` text |

Deferral requested for the UNKNOWN items the pass could not show (the draft keeps the hardest reading for each):
011-1a, 011-2a, 011-2c, 011-5a underside; 012-11 (door before the turn), 012-14, 012-16 (012·4 / 012·5 not
reached); 013·5 U18 / U19, 013·4 nub contact, 013·3 sideways gravity elsewhere, 013·1 longer stand on ledges 1 / 4,
exact air-flip grace; 014·5 L14-15; 015·5 L15-15, the C2 ball trigger (samples 0.63–2.07 s; ours 0.6 s), the giant
saw trigger on the right-hand way.

Still PENDING on the phone before this pass (now answered or in the deferral list above): 011-4d (step 5b / N1), U11 (013·4, N3), U16 with U10 (013·4 spawn and
door, step 17), L15-13 (015·5, step 24 / N4), and every other class-A step of the checklist.

**Owner decision 2026-12-17 (≈ 10:50):** D1–D18 approved as recommended (D3 option A: A1 triggers later; D6 copy
the reference timing; D15 keep ours until re-measured) and the deferral list above approved. Implementation follows
in the specs; the Design Gate itself (G14) is approved only after the reworked cards are reviewed.

**Implementation 2026-12-17 (11:00–14:05).** D1–D18 applied in the specs (L011 `0b45e80`, L012 `c530148`, L014
`b44086f`, L015 `00cc8d7`, L013 rebuild `a26072e` merged in `b4a025a`); full regression on the merged branch GREEN
(457 tests, 0 failed); `1-10 --check` clean; probes bypass 0 (013·3 pause-stuck after 'to 900' = timed-script desync:
a Nib who waits is carried out of the room by I4, the "waiting" wrong route dies, softlock rule kept). Follow-ups for
the owner: D16 second flight regime applied in 012·2 only (012·4 / 012·5 keep the harder first regime); suite 19
estimates the L013 stages ≈ 2 tiers above their declared tier (warning only); 012·3 A1 `WalkTeeth` replaced by
`CeilSpur` (no right walk any more under the reference flight rule); 014·3 door moved to x 1224 and Btn4 8 pt left to
keep the saw race with the reference timing. The owner should play the reworked stages (bots are no proof).

**D16 completed 2026-12-17 (owner-approved follow-up).** The second flight regime now also runs in 012·4 and 012·5
from the first bumper turn of the life (right-ledge turn / R3 turn; same values as 012·2; evidence
[batch03_l12_measured.md](research/batch03_l12_measured.md) §A4: every S2, S4 and S5 life is uncapped before its
first bumper turn and capped after it). New rows win back what the softer regime gives away: 012·4 A3 (P1's gap rises
48 pt as Nib leaves P3 on the way back, teeth where the gap was; wrong route "fly back into P1's old gap") and 012·5
A3 (ceiling teeth drop 132 pt over x 192–432 on the way home; wrong route "hug the ceiling back"). Bot taps re-planned;
re-planned tap windows at the A3 moves 10–15 f (012·4) and 14–19 f (012·5), above the D4 / D5 floors. Full regression
GREEN (457 tests, 0 failed), then `qa_scope level 12` GREEN after the last fix (T1Mid `reveal_on_fire`: it sits in
the open gap at rest, VTC); `1-10 --check` clean, L012 probe bypass 0. Still UNKNOWN: whether a non-bumper turn
switches the regime; the per-stage cap (6 or 7 cap px per frame).

### Order to close the gate

1. Phone pass with the owner (passive capture, landscape), all 25 steps + N1–N4; ★ first if time is short.
2. Analyse the video; update the specs only; `build_batch01.py 11-15`; `python3 tools/qa_scope.py batch`;
   `batch_report.py 11-15 --doc docs/BATCH_03.md`; `pencil_export.py N` for the changed levels.
3. Re-place only the changed cards on board 70; owner Cmd+S; commit the `.pen` alone.
4. Export the 25 cards + an overview to `docs/screenshots/phase-4-2/design_gate/`.
5. Owner answers D1–D10 and approves the gate here (date + "approved"). Only then: production and merge planning.

## Owner playtest (hand-written, 2026-12-17)

QA app `dev.internal.leveldevil2.qa` ("LD2 QA") built from `331f6be` at 14:28, installed with `install -r` (no
uninstall), QA save seeded to Level 011·1 (levels 001–010 marked done; the previous QA save backed up to
`~/qaplay-runs/qa_save_backup_*`). The main app and its save are untouched. The owner plays L011–L015 by hand;
feedback is logged here as given (no change is made without the owner's go).

| Stage | Deaths / time | Difficulty (owner) | Gameplay issue | Visual issue | Action |
|---|---|---|---|---|---|
| 011·1 | – | – | – | saw 2 shows its full disc; should show only half (sunk) | fix (14:45) |
| 011·2 | – | – | – | same as 011·1 (saw 2 full disc) | fix |
| 011·3 | – | – | saw 1 start size: check the reference measurements (big or small at the start) | saw 2 full disc | check notes + fix |
| 011·4 | – | – | saws 1 and 2 do not move and do not drop / slide as in the reference | corridor frame looks wider than the reference; last saw full disc | fix |
| 011·5 | – | – | Nib does not slip / slide as in the reference | the pocket ("ô") is too wide | fix |
| 012·1 | – | – | at the start a left press sends Nib left; in the reference L or R both send him up-right (and he dies) | – | fix |
| 012·2 | – | – | a bumper "turn point" fires when Nib is only near it; it must need real contact | the turn points (stubs) look ugly; use the clean look of the L001–010 buttons | fix |
| 012·3 | – | – | at the start Nib must face outward; the turn point works but is not drawn | turn point drawn; must be invisible | fix |
| 012·4 | – | quite good (owner) | turn point (the "go back" stub) works but must not be drawn | turn point drawn | fix |
| 012·5 | – | ok, no change needed (owner, 14:55) | – | – | none |
| 013·1 | – | easier than the reference (owner) | raise the difficulty (A rows), reference logic kept | – | fix (15:20) |
| 013·2 | – | seems easier than the reference (owner) | raise the difficulty (A rows) | – | fix |
| 013·3 | – | ok (owner) | – | – | none |
| 013·4 | – | – | walking back to the right, one spot where a flip up close to the ceiling does not kill but should | the flip block "icon" (look) is ugly: make it look like the reference | fix |
| 013·5 | – | – | – | saw shows its full disc (should be half, as 011 fix) | fix |
| 014·1 | – | – | once Nib starts moving he must keep moving on his own in the next direction with no button held (owner did this in the reference video) | – | check video + fix |
| 014·2 | – | – | same as 014·1 | – | check video + fix |
| 014·3 | – | – | jumping down into the hole right where the lift rises survives even before any lift has come up (must die) | – | fix |
| 014·4 | – | floor 2 too fast to react: make sure a human has enough time (not easier than the reference) | – | touch-point (button) look is ugly | fix |
| 014·5 | – | ok (owner, 15:30) | – | – | none |
| 015·1 | – | feels easier than the reference (owner, 15:50) | the opening ("cửa sổ") disappears too early, so Nib crosses to the other side too early | – | check reference timing + fix |
| 015·2 | – | ok (owner) | – | – | none |
| 015·3 | – | ok (owner) | – | – | none |
| 015·4 | – | ok (owner; corrected 15:55) | – | – | none |
| 015·5 | – | – | – | the black bar looks ugly (an earlier stage uses the same bar and it looks ugly there too) | restyle |

### Owner re-check (QA app, 2026-12-17 evening)

All fixes of the table above are applied (commits `05e0434`, `3187928`, `3172655`, `cd1a1ad`, `8d81fb1`). Re-check on
the phone with the new QA builds:

- 012·2: the stubs looked "one short, one long" (block 12 pt, wall 24 pt); the owner chose the reference ratio:
  block stubs 18 pt, wall stub 21 pt (`36342df`). **OK (owner).**
- 012·3: the left stub had been hidden (the playtest note "the turn point works but is not drawn" was read as
  "must be invisible", the 012·4 note); the owner reported it missing and asked for the reference look: a small
  wall block with a stub on its face (`6e97b3e`). The new 1 pt hold strip missed a turn on the stub's bottom
  edge, so the pedestal no longer slid with the door (the end was easier, noticed by the owner); fixed
  (`ed0b6b2`). **OK (owner, to re-test at home).**
- The rest of the stages: re-test list in [HANDOFF_BATCH_03.md](HANDOFF_BATCH_03.md).

### Home re-test (QA app, 2026-12-18)

Owner decisions at the start of the session: (a) 011·4 gets the reference's low tunnel over the start (roof x 48–288,
bottom y 96); (b) 012·3 gets a pedestal regression test (suite 31: the solution route and turns on the stub's top
edge, middle, bottom edge and fast grazes; door and pedestal start together, end 48 pt right, pedestal 36 wide).
Both in one commit, full scope batch GREEN 465. QA app rebuilt from that commit; main app and its save untouched.

Re-test order (HANDOFF list; consecutive stages are played straight through, Claude seeds only at the gaps).
Not replayed (accepted, nothing changed since): 012·2, 012·3 (the new test covers its end), 013·3, 015·2, 015·3.

The owner was busy and asked Claude to play (2026-12-18 ≈ 09:45). What Claude did, in the QA app only (perf save; the
QA save and the main app untouched): `qa_app.py play 11-15`, the frame-synchronised SolutionBot on the phone,
**25 / 25 stages cleared with 0 deaths** (`tests/output/device_play_11-15.json`, avg 57–60 fps), with screenshots every
≈ 0.65 s (session scratchpad, not kept) checked against each visual item; gameplay items checked against the wrong
routes of suite 19 and the suite 31 tests (full scope batch GREEN 465, same session). A bot is no proof of feel:
the items marked **owner** still need the owner's hands.

| # | Stage | What to check | Result | Action |
|---|---|---|---|---|
| 1 | 011·1, 011·2, 011·3 | saws show only a half disc; 011·3 saw big on entry | Claude (phone screenshots): half discs on all three; 011·3 starts at r 83, its bump is a half disc | owner: optional look |
| 2 | 011·4 | saws slide / drop as the reference; rungs in the terrain look; **new: low tunnel over the start** | Claude: tunnel drawn as the reference (roof over ledge + shaft mouth); saws swap walls on the walk-off; rungs light terrain lines, no black bar | owner: optional look |
| 3 | 011·5 | Nib slips at the edge as the reference | Claude: suite 31 edge-footing test + suite 19 routes pass; bot clears | **owner: feel** |
| 4 | 012·1 | at the start L or R both fly up-right | Claude: suite 19 "tap L once" / "hold L from the spawn" and the suite 31 held-L test pass (run goes right) | owner: optional |
| 5 | 012·4 | the turn ledge stays invisible and still turns Nib | Claude: no stub drawn at the right ledge; the bot turns there and clears | owner: optional look |
| 6 | 012·5 | stubs as long as 012·2's (18 pt); difficulty unchanged | Claude: block stubs short terrain nubs (18 pt); bot clears unchanged | **owner: difficulty** |
| 7 | 013·1, 013·2 | harder (added A rows), reference logic kept | Claude: bots clear, A-row wrong routes die | **owner: difficulty** |
| 8 | 013·4 | flip block looks like the reference; the flip close to the ceiling kills | Claude: one dark silhouette, 3 teeth top / bottom, straight sides (as the c03@170–172 note); suite 19 route "flip up under the centre piece's place before the nub" dies | **owner: look** |
| 9 | 013·5 | half-disc saws | Claude: half discs in the corridor | owner: optional look |
| 10 | 014·1 | once moving, Nib keeps running with no button held | Claude: suite 31 auto-run test passes; bot clears | **owner: feel** |
| 11 | 014·2, 014·5 | a drop into the lift pit before the lift comes up kills | Claude: suite 19 "drop into the pit where lift C waits, before it rises" dies | owner: optional |
| 12 | 014·3 | floor buttons in the new look, sink when pressed | Claude: small terrain-material nubs on the floors, no dark lumps | owner: optional look |
| 13 | 014·4 | wall buttons in the new look; floor 2 leaves enough time | Claude: wall buttons terrain nubs; the dark shape on the right wall is the A1 WallTeeth (hazard ink, by design) | **owner: reaction time** |
| 14 | 015·1 | the door no longer leaves for the other side too early | Claude: door fires at x 474 (spec); bot clears | **owner: timing feel** |
| 15 | 015·4 | switches in the new look | Claude: terrain-material bumps on the branches | owner: optional look |
| 16 | 015·5 | the bar in terrain colours (no black) | Claude: one-way lines as light terrain dashes, no black bar | owner: optional look |

Found by Claude (look): in 013·4 the ceiling piece that slides in at x ≈ 624 reaches
y 66 and touches the HUD stage bar (the HUD covers the top ≈ 60 pt); gameplay unaffected.
**Fixed (owner request, 2026-12-18 afternoon, look only):** 013·4 sets `Stage.hud_solid_progress`, so the HUD fills its
stage-progress chip with the same colour opaque (the translucent fill over the sky, pre-blended); the piece passes
behind the chip instead of showing through it. Geometry, collision, timing and every other stage unchanged (suite 31
`test_l013_s04_hud_progress_chip_is_opaque_and_only_there`). The Pencil card draws the same opaque chip (spec flag `hud_solid`).

### Difficulty probe (2026-12-18 afternoon)

Owner asked for a check of the real difficulty beyond "the bot clears": presses 2–5 f early / late, reactions
100–300 ms slow, first-time routes, stops in safe-looking spots, windows, recovery and surprise. Report with the
numbers and a class per stage: [BATCH_03_DIFFICULTY.md](BATCH_03_DIFFICULTY.md). Result: 16 BALANCED, 9 NEEDS MANUAL
REVIEW (the owner's 8-stage list + **011·2**: the crossing needs a 6 f phase of the 1.38 s saw cycle, and a player who
first stops before the saw rarely finishes), none TOO EASY / TOO STRICT on data. Leaning easy, to watch: 013·2,
013·4. Nothing was changed in the game. The feasibility probes re-run for L012–L015 on the current specs: bypass 0;
stuck 013·3 = 1, 015·4 = 1 (D10, as before); 014·1 now 0 (was 2 before the 17 Dec fixes).

### Manual QA (owner plays, QA app, 2026-12-18)

Nine stages, in this order (owner list + 011·2 from the difficulty probe). The owner plays blind: no solution and no
hint is given before the stage is played. Claude seeds each stage in the QA app only (`qa_app.py seed L S` +
launch; the main app and its save are untouched), sends no ADB input while the owner plays, and reads deaths and
active time from the QA save after each stage (`deaths` / `run_ms` of the level entry; attempts = deaths + 1).
Death causes and feedback are the owner's words. Nothing is changed until the owner decides.

| # | Stage | Focus | Attempts | Deaths | Clear time | Death causes | Owner feedback | Decision |
|---|---|---|---|---|---|---|---|---|
| 1 | 011·2 | too strict? (probe: 6 f saw phase, a stop before the saw rarely ends in a clear) | 6 | 5 | 30.6 s active (11:09–11:14) | not itemised | cleared; "I already know the answer, so fewer deaths than a new player": not a blind read | **OK as is (owner: "không, để vậy oke rồi")**: no blind re-test, no change |
| 2 | 011·5 | edge-slip feel vs the reference | – | – | – (the QA save shows no clear: the phone was back at the 011·5 spawn at 11:17) | – | "11·5 oke rồi" | **OK (owner)**: no change |
| 3 | 012·5 | difficulty after the stub change | – | – | – (no clear written to the QA save, 11:17–11:18) | – | "12·5 oke rồi" | **OK (owner)**: no change |
| 4 | 013·1 | difficulty / surprise vs the reference | 6 | 5 | 38.4 s active (11:18–11:19; spec: deaths 4–9, par 11 s) | not itemised | "13·1, ·2 oke đấy, không cần sửa gì" | **OK (owner)**: no change |
| 5 | 013·2 | too easy? difficulty / surprise vs the reference | 5 | 4 | 31.1 s active (11:20; spec: deaths 4–9, par 14 s) | not itemised | same: OK, not too easy | **OK (owner)**: no change |
| 6 | 013·4 | too easy? flip block look and behaviour (+ the new opaque HUD chip) | – | – | – (no clear written to the QA save, 11:20–11:22) | – | "13·4 oke đấy" | **OK (owner)**: look, behaviour and difficulty kept |
| 7 | 014·1 | auto-run feel | – | – | – (no clear written to the QA save, 11:22–11:24) | – | "14·1 tự chạy rồi, oke rồi" | **OK (owner)**: auto-run kept |
| 8 | 014·4 | floor-2 reaction time | – | – | – (no clear written to the QA save) | – | asked whether the reference flies or the jump works; answered from the spec (R1 slow constant fall 54 pt/s, not flight; the jump exists but the low ceiling stops it at once, phone check L14-6 8/8, D17): "nếu vậy oke rồi" | **OK (owner)**: no change |
| 9 | 015·1 | door timing | – | – | – (no clear written to the QA save) | – | "15·1 oke"; aside: "the 5 looks like an S" (the pixel font Silkscreen, used by every PixelLabel: map card numbers, HUD / pause labels; global UI, not this stage) | **OK (owner)**: no gameplay change; the font point goes to the owner (below) |

**Manual QA result (2026-12-18, 11:09–11:30):** 9 / 9 OK by the owner, no gameplay change asked. 011·2 kept as it
is (owner: no blind re-test needed); 013·2 and 013·4 not too easy. The QA save only records deaths and time when a
level's progress is written (011·2: 5 deaths, 30.6 s; 013·1: 5, 38.4 s; 013·2: 4, 31.1 s, all inside the spec's
expected deaths); the other stages were judged without a recorded clear. The owner played knowing the routes, so the
numbers are not a first-time read.

### What is left to close Batch 03 (2026-12-18)

| # | Item | Kind | Who |
|---|---|---|---|
| 1 | Design Gate G14: approve Batch 03 here (date + "approved") | gate | **done: approved 2026-12-18** |
| 2 | **done in the closeout, waiting for the owner's look** ([PHASE_4_3_CLOSEOUT_REPORT.md](PHASE_4_3_CLOSEOUT_REPORT.md) §3: the S-like 5 is Pixelify Sans's, redrawn in Pixelify Sans LD) "5 looks like S": the pixel font Silkscreen draws 5 and S almost alike. Global UI (every PixelLabel, also L001–010 screens; no gameplay). Options: keep; draw digits with PixelifySans (the HUD's other pixel font); or a custom 5 glyph. Not part of the Batch 03 levels | UI decision | owner |
| 3 | After G14: full `qa_scope.py batch` + `1-10 --check` on the final commit, release export check (`qa_app.py check-release`), then merge planning (no merge without the owner) | close-out | **done 2026-12-18**: GREEN 466, checks clean, release clean, OPPO 75 / 75; report [PHASE_4_3_CLOSEOUT_REPORT.md](PHASE_4_3_CLOSEOUT_REPORT.md) |
| 4 | Deferred, owner-approved earlier, kept open: UNKNOWNs listed in the D-table (e.g. 013·4 nub contact, 014·4 auto-run), probe "stuck" 013·3 / 015·4 = timed-script desync (D10) | record only | – |

Nothing in the game needs fixing from the manual QA. Level 016 is not started.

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
