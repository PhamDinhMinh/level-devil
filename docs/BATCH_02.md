# Batch 02 · Levels 006–010

One file per batch (Phase 4.2.1). Sections between `generated` markers are written by
`python3 tools/levels/batch_report.py <A-B> --doc docs/BATCH_02.md`: never edit them by hand. Edit the
spec (`tools/levels/batch*/l02N.py`) or rerun the tests, then regenerate. `--check` fails when the
doc no longer matches the spec and the latest runs.

Rules live in one place and are linked, not repeated: [CLAUDE.md](../CLAUDE.md) (no cloud storage, git),
[LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md) (Reference-first, VTC, gates),
[templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

## Research notes (hand-written)

Batch 02 was produced before this format (Phase 4.2); its hand-written record stays where it is and is linked here,
not copied: [BATCH_02_RESEARCH_REPORT.md](BATCH_02_RESEARCH_REPORT.md), [research/batch02_field_notes.md](research/batch02_field_notes.md),
[BATCH_02_STAGE_MAPPING.md](BATCH_02_STAGE_MAPPING.md) (Design Gate text; where its coordinates differ from the spec, the spec wins).

## Overview

<!-- generated:begin overview -->
| Level | Name | Reference | Goal |
|---|---|---|---|
| 006 | Moving Platforms | reference L6 | Platforms keep a schedule: read when each block moves, then ride the one that keeps its promise. |
| 007 | Springs | reference L7 | Every spring does something besides bouncing: read what each one spawns, moves or hides. |
| 008 | Teleport Tiles | reference L8 | Every tile sends you somewhere: learn where, and what waits when you reform. |
| 009 | Size Domes | reference L9 | Every dome changes your body: learn what each size can reach, and how long it lasts. |
| 010 | Door Games | reference L10 | The door lies: it runs, it hides, it fakes itself, and at last it follows you. |

| Stage | Name | Tier | Par (s) | Deaths exp. | Bot clear (s) | Narrowest window (f) | R | A | Wrong routes |
|---|---|---|---|---|---|---|---|---|---|
| 006·1 | Three Ferries | D4 | 9.5 | 1–3 | 8.05 | 8 | 4 | 2 | 5 |
| 006·2 | Turnstile Row | D5 | 6.0 | 1–3 | 4.85 | – | 4 | 2 | 3 |
| 006·3 | Stacker | D6 | 13.0 | 2–4 | 11.35 | 8 | 4 | 2 | 2 |
| 006·4 | Vanishing Bridge | D6 | 8.0 | 2–4 | 6.70 | 11 | 4 | 2 | 6 |
| 006·5 | Riser | D5 | 7.0 | 1–3 | 6.10 | 7 | 4 | 2 | 4 |
| 007·1 | Spawners | D4 | 6.0 | 1–3 | 5.23 | 11 | 4 | 2 | 5 |
| 007·2 | Bait Pit | D6 | 9.0 | 2–4 | 7.03 | 6 | 5 | 2 | 4 |
| 007·3 | Runaway Spring | D5 | 8.0 | 1–3 | 6.33 | 8 | 3 | 2 | 4 |
| 007·4 | Shaft | D6 | 9.0 | 2–4 | 6.98 | 9 | 5 | 2 | 3 |
| 007·5 | Shifting Row | D6 | 7.0 | 2–4 | 6.02 | 8 | 3 | 2 | 5 |
| 008·1 | First Jumps | D4 | 6.0 | 1–3 | 3.90 | – | 4 | 2 | 4 |
| 008·2 | Drifter | D6 | 11.0 | 3–6 | 8.58 | – | 6 | 2 | 4 |
| 008·3 | Compartments | D5 | 13.5 | 2–4 | 12.13 | 8 | 5 | 2 | 4 |
| 008·4 | Push-back | D6 | 11.5 | 2–4 | 9.82 | – | 4 | 2 | 3 |
| 008·5 | Hunter | D6 | 12.0 | 2–5 | 8.50 | – | 4 | 2 | 3 |
| 009·1 | Grow, Shrink | D4 | 7.0 | 1–3 | 4.68 | 8 | 4 | 2 | 5 |
| 009·2 | Strand | D6 | 12.0 | 3–6 | 9.98 | 9 | 5 | 2 | 8 |
| 009·3 | Thin, then Wide | D5 | 11.0 | 2–4 | 9.37 | 18 | 4 | 2 | 4 |
| 009·4 | Wide Climb | D5 | 9.0 | 2–4 | 7.13 | 16 | 4 | 2 | 4 |
| 009·5 | Size Chamber | D5 | 11.0 | 2–4 | 10.13 | 11 | 4 | 2 | 4 |
| 010·1 | Retreat | D5 | 9.0 | 2–4 | 7.72 | 8 | 5 | 2 | 4 |
| 010·2 | Stepping Pads | D5 | 10.0 | 2–4 | 8.05 | 8 | 4 | 2 | 5 |
| 010·3 | Zigzag | D5 | 15.0 | 2–4 | 13.02 | 9 | 3 | 3 | 5 |
| 010·4 | Decoy | D6 | 9.0 | 3–6 | 7.00 | 9 | 3 | 2 | 3 |
| 010·5 | Puppet Door | D6 | 6.0 | 3–6 | 5.20 | – | 4 | 2 | 5 |
<!-- generated:end overview -->

## Reference → ours (R/A mapping)

<!-- generated:begin mapping -->
#### 006·1 · Three Ferries

Why harder: The reference ends when the middle ferry docks; ours punishes the natural walk off the ferry, then the natural run to the door, with opposite answers (jump at once, then wait).

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | Three joined ferries leave 0.5 s after the first input (120 pt/s); the choice is blind | Start, FerryL, FerryM, FerryR, Pit | RETAINED |
| R2 | The left ferry drops ≈ 2.1 s after the start | FerryL | RETAINED |
| R3 | The right ferry drops ≈ 4.2 s after the start | FerryR | RETAINED |
| R4 | The middle ferry docks at the door ledge ≈ 6.1 s after the start | FerryM, @terrain | RETAINED |
| A1 | Ours: the ledge lip collapses 0.15 s after Nib lands on it; jump off the ferry at once | Lip | ADDED |
| A2 | Ours: the lintel falls on a Nib on the ledge; stop, let it land, hop it to the door | Lintel, Exit | ADDED |

#### 006·2 · Turnstile Row

Why harder: The relief jump at the turn is now deadly, and the reference lets Nib wait on the block at the ledge; ours sinks it.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | The first input scrolls a row of blocks toward a wall, where they wrap into it (147 pt/s) | Start, Row1, Row2, Row3, Row4, Row5, Pit | RETAINED |
| R2 | Nib keeps no platform speed in the air | @stage.air_keeps_platform_speed | RETAINED |
| R3 | Riding past a line reverses the row for good, and the blocks widen 96 → 144 | Row1, Row2, Row3, Row4, Row5 | RETAINED |
| A1 | Ours: hidden ceiling spikes pop 0.2 s after the turn, so a jump at the turn kills | Turn | ADDED |
| A2 | Ours: a block that meets the ledge sinks 48 pt 0.4 s later, then drops away | Row1, Row2, Row3, Row4, Row5 | ADDED |
| R4 | The door ledge is reached by a jump from the block's edge | @terrain, Exit | RETAINED |

#### 006·3 · Stacker

Why harder: The reference's rhythm is one jump per layer; layer 3 now forces an off-beat double jump, and the landing on the ledge cannot be a rest.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | Landing on a floating block in a shaft starts the build | Seed | RETAINED |
| R2 | Wall blocks slide in at Nib's feet from alternating sides, ≈ 1.25 s apart, 5 layers | Layer1, Layer2, Layer3, Layer4, Layer5 | RETAINED |
| R3 | A block that arrives while Nib is in its path shoves Nib off | Layer1, Layer2, Layer3, Layer4, Layer5 | RETAINED |
| A1 | Ours: a spike pulse on layer 3 (+0.45 to +0.70 s): two jumps on that beat | Thorn, Layer3 | ADDED |
| R4 | From the pillar top, walk to its edge and jump to the ledge | Layer5, @terrain | RETAINED |
| A2 | Ours: the ledge landing module pops spikes 0.25 s after the landing; keep running | Doorstep, Exit | ADDED |

#### 006·4 · Vanishing Bridge

Why harder: The reference's wait on block 4 is a safe pause; ours is a frozen pause under spikes with a short exit window, and the ledge is not a finish line.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | The first input makes a bridge of 5 small blocks vanish | Start, Stone1, Stone2, Stone3, Stone4, Stone5, Pit | RETAINED |
| R2 | Block 1 returns when Nib nears the edge | Stone1 | RETAINED |
| R3 | The rest rebuild one at a time (0.8 s) and vanish behind Nib (1.2 s) | Stone2, Stone3, Stone4, Stone5 | RETAINED |
| R4 | Hop, never walk; wait on block 4 for block 5 (Stone5 +1.6 s, Stone4 lives 1.8 s) | Stone4, Stone5 | RETAINED |
| A1 | Ours: ceiling spikes come down over stone 4 during the wait; rise back 0.1 s after Stone5 appears | Hush | ADDED |
| A2 | Ours: the door hops 1056 → 1200 on the ledge landing; the ledge lip drops 0.4 s after a step | Door, Lip | ADDED |

#### 006·5 · Riser

Why harder: The reference ends at the riser's jump; ours turns the shelf into a second escape, so the player cannot rest after the riser's aha.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | Climbing the stairs starts a bottom-up collapse that cannot be outrun | Stairs1, Stairs2, Stairs4, Pit | RETAINED |
| R2 | A middle step rises to ledge height when stood on (240 pt in 1.0 s), the others drop | Riser | RETAINED |
| R3 | The top step crumbles on touch | Top | RETAINED |
| R4 | From the riser, walk to its edge and jump to the ledge | Riser, @terrain | RETAINED |
| A1 | Ours: the shelf's landing module pops spikes 0.2 s after the landing | Lip | ADDED |
| A2 | Ours: the shelf collapses behind Nib 0.4 s after the landing, at the run speed; never stop | Chase, Exit | ADDED |

#### 007·1 · Spawners

Why harder: The reference lets Nib rest between the springs; ours removes every resting point after F2 and adds one moving spring at the end.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | The shelf spring's bounce spawns shelf spikes; hold toward the gap and bounce over them | Shelf, ShelfSp, @terrain | RETAINED |
| R2 | Floor spring 1 spawns spikes behind Nib; the bounce clears them and strip A | F1, Trail1, StripA | RETAINED |
| R3 | Floor spring 2 does the same (strip B) | F2, Trail2, StripB | RETAINED |
| R4 | The third spring spawns ceiling spikes, so jump over it | S3, Hood | RETAINED |
| A1 | Landing spikes x 960-1056 after F2, LANDED + 0.25 s: no resting place | Landing | ADDED |
| A2 | S3 slides +120 after Nib lands past it and scoops a stopped Nib into the hood spikes | S3, Hood, @exit | ADDED |

#### 007·2 · Bait Pit

Why harder: The bait now carries a spring, the strongest invitation in this level, and the raised route does not wait.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | Three pits; pits 1 and 3 have springs | Pit1, Pit3, Pit1L, Pit1R, Pit3L, Pit3R, @terrain | RETAINED |
| R2 | Pit 2 has no spring; its spikes retract when Nib lands on the middle floor (bait) | P2 | RETAINED |
| A1 | A weak bait spring rises in pit 2 with R2 (40 pt bounce); the spikes return 1.0 s after Nib enters | Bait, P2Back | ADDED |
| R3 | Flying over pit 3 extends its spikes | P3Ext | RETAINED |
| R4 | Bouncing in pit 3 and leaving it raises a block with a spring at its edge | Raised, RaisedSp, Pit3 | RETAINED |
| R5 | Jump up beside the block and land on its far end for a high bounce to the ledge | RaisedSp, @exit | RETAINED |
| A2 | The raised block sinks 1.2 s after it rises; the next pit-3 bounce re-arms it | Raised, RaisedSp | ADDED |

#### 007·3 · Runaway Spring

Why harder: The detach changes the rhythm, and the landing is not the end.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | A spring on a pillar slides away (139 pt/s) after the first contact | Pillar, Runaway, Pit | RETAINED |
| R2 | After ~3 s the spring detaches and floats on (pillar stops after 417 pt) | Pillar, Runaway | RETAINED |
| A1 | Alone after the detach the spring speeds up to 180 pt/s: re-time the taps | Runaway | ADDED |
| R3 | Ride it with steering taps; the last bounce held right lands on the far ledge | Runaway, @terrain | RETAINED |
| A2 | 0.3 s after the ledge landing a spring pops up under the lintel: a jump clears, a bounce meets the spikes | Pop, Lintel, @exit | ADDED |

#### 007·4 · Shaft

Why harder: Spring 2 inverts the dodge just learned, and the walk back is no longer a free walk.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | The shaft spring dodges 48 pt sideways while Nib falls; the shaft floor is spikes | Pedestal, S1, Shaft | RETAINED |
| R2 | Chained bounces under the overhang onto platform 1 | S1, @terrain | RETAINED |
| A1 | Spring 2 on P1 runs 48 pt right on approach, the opposite way to R1 | S2 | ADDED |
| R3 | Ceiling spikes appear over the tall block (spring 3 lifts Nib onto it) | Ceil, S3, @terrain | RETAINED |
| R4 | A spring pops up past the tall block, so jump over it | Pop | RETAINED |
| R5 | Drop down the far shaft and walk back to the door | @terrain, Exit | RETAINED |
| A2 | A spike carpet runs left from the right wall 0.5 s after the shaft landing (160 pt/s) | Carpet1, Carpet2, Carpet3, Carpet4, Carpet5, Carpet6 | ADDED |

#### 007·5 · Shifting Row

Why harder: The reference ends at the ledge; ours requires a full-length last bounce and then a non-stop run.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | Four springs, 144 apart, float over an open spike pit | Row1, Row2, Row3, Row4, Pit | RETAINED |
| R2 | The row shifts +48 / back / +48 / +48 at 0.86 / 1.67 / 2.57 / 3.2 s from the first contact | Row1, Row2, Row3, Row4 | RETAINED |
| R3 | After the third contact hold toward the ledge | Row4, @terrain | RETAINED |
| A1 | The lip drops 0.15 s after landing: a short last bounce dies | Lip | ADDED |
| A2 | Landing spikes pop at +0.25 s (zone x 840-936): keep running to the door | Landing, @exit | ADDED |

#### 008·1 · First Jumps

Why harder: Each reform is followed by a beat that kills a pause.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | Two pits too wide to jump (288 pt each, spiked) | @terrain, Pit1, Pit2a, Pit2b | RETAINED |
| R2 | Tile 1 drops Nib past pit 1, onto the pillar's near edge | T1 | RETAINED |
| A1 | The pillar's lip (terrain look) drops 0.25 s after the landing: walk on to tile 2 at once | PillarLip | ADDED |
| R3 | Tile 2 drops Nib over pit 2; a shaft holding tile 3 opens during the fall (lid + its spikes slide) | T2, Lid, LidSp | RETAINED |
| R4 | Steer into the shaft; tile 3 drops Nib past the door, on its far side | T3, @exit | RETAINED |
| A2 | Flush spikes rise under tile 3's landing 0.25 s after it: turn back into the door at once | Landing | ADDED |

#### 008·2 · Drifter

Why harder: The natural waiting spot is a trap, and the final dodge has a second step.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | No floor: a fall kills (spike floor x 48–912) | Floor | RETAINED |
| R2 | A low ceiling blocks jumps; the slot (x 528–576) cannot be jumped through | @terrain | RETAINED |
| R3 | Tile 1 drifts on a raft (67 pt/s), and its exit drifts with it | Raft1, T1 | RETAINED |
| R4 | Tile 2 under the slot falls away with its ledge (exit off the room) | T2, Ledge | RETAINED |
| A1 | The 48 pt beside the slot (terrain look) drops 0.4 s after Nib stands on it | P2Edge | ADDED |
| R5 | Wait, then drop through the slot as tile 1 passes under (≈ 4.3 s) | T1, Raft1 | RETAINED |
| R6 | Tile 3 dodges to the door column when approached (+96); meet it there | Raft3, T3 | RETAINED |
| A2 | Raft 3 steps back 48 while Nib falls toward it: re-steer | Raft3, T3 | ADDED |

#### 008·3 · Compartments

Why harder: The climb is timed, and the top floor repeats the trapdoor with a deadly landing.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | The tile next to spawn is bait: it drops Nib into the sealed spiked column | A, Column | RETAINED |
| R2 | Walking on opens the corridor ceiling (hatch); climb to the upper corridor | Hatch, Start | RETAINED |
| A1 | The hatch closes 1.5 s after it opens (crushes); walking back past the zone opens it again | Hatch | ADDED |
| R3 | A pit opens above the bait tile when Nib walks left; jump it (96 pt gap) | Trap | RETAINED |
| R4 | One tile retreats to the wall (−144); its exit is the notch | B | RETAINED |
| A2 | Trapdoor 2 on the top floor opens over hidden spikes on the upper floor | Trap2, Trap2Sp | ADDED |
| R5 | One tile dodges to the door column (+48) on its raft; drop and meet it | RaftC, C, @exit | RETAINED |

#### 008·4 · Push-back

Why harder: No safe space behind, and the last chunk is not a resting place.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | A body-height wall tile that cannot be jumped (6 × 96, full corridor height) | V | RETAINED |
| R2 | Each touch sends Nib back, steps the tile on (+96) and drops one floor chunk | V, K1, K2, K3, K4, K5 | RETAINED |
| A1 | The chunks fall from the start side (K1 → K5): no backing off | K1, K2, K3, K4, K5 | ADDED |
| R3 | Sixth touch: the tile hides, the far floor collapses, a chunk rests low, a tile appears beside it | V, FarA, FarB, Rest, N | RETAINED |
| R4 | Steer back onto the chunk and walk into the new tile (exit on the door floor) | N, Rest, Pit, @exit | RETAINED |
| A2 | The rest chunk sinks into the spikes 1.1 s after its drop (48 pt/s) | Rest | ADDED |

#### 008·5 · Hunter

Why harder: No waiting on block 2, and the hunter makes one last move at the door.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | An open spike pit (x 144–1104) | Pit | RETAINED |
| R2 | Two blocks just under the ceiling, so no jumping (B1 terrain, B2) | @terrain, B2 | RETAINED |
| R3 | A floating bait tile (same look) moves over the tile Nib heads for, on a fixed script | Hunter | RETAINED |
| R4 | A fixed order T1, T3, T2, T4 (falling onto T5) avoids it | T1, T3, T2, T4, T5 | RETAINED |
| A1 | Block 2 (terrain look) crumbles 1.0 s after Nib arrives | B2 | ADDED |
| A2 | After the last transfer the hunter becomes a 42 pt wall tile in front of the door: jump it | HunterDoor, @exit | ADDED |

#### 009·1 · Grow, Shrink

Why harder: The tiny phase is timed twice: the pit spikes come back and the column comes down.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | A floor dome makes Nib grow tall, starting late (≈ 0.6 s, ≈ 45 pt/s) | Grow | RETAINED |
| R2 | Tall Nib dies on the spiked low ceiling, so run while still short | LowSp, @terrain, Grow | RETAINED |
| R3 | A ceiling dome only a tall jump reaches shrinks Nib tiny: the pit spikes sink, he fits the column slit | Shrink, PitSp, Column | RETAINED |
| A1 | The pit spikes rise again 1.5 s after the shrink: drop past the step-down at once | PitSp | ADDED |
| A2 | The column (terrain look) comes down 12 pt 0.6 s after tiny Nib enters | Column | ADDED |
| R4 | The last floor dome (×(1, 8)) grows Nib into a spiked block: hop it | Last, BlockSp | RETAINED |

#### 009·2 · Strand

Why harder: The reference already sits at D6; the additions take away the safe wait on the platform and the stop before the last gap, with no window under the D6 floor.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | Grow, then the tall head hits a ceiling dome and shrinks Nib tiny | Grow, Shrink | RETAINED |
| R2 | The shrink opens a hole by the start and raises a platform across the pit (gaps at both ends) | Hole, Platform, PitSp | RETAINED |
| R3 | Tiny Nib jumps very low, and the far dome cannot be avoided | R | RETAINED |
| R4 | The far dome makes Nib large; cross back over the platform while large | R, HoodSp | RETAINED |
| R5 | An uncued timed revert to normal at ≈ 1.3 s; a normal jump clears the last gap | R, GapSp, @terrain | RETAINED |
| A1 | The platform collapses from its left end on R's revert: no safe wait far left | Platform | ADDED |
| A2 | The take-off edge rises with the revert and drops 0.3 s after Nib stands on it | Takeoff | ADDED |

#### 009·3 · Thin, then Wide

Why harder: Both forms now come with a time limit: the shaft closes and the pit keeps widening.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | An upper dome makes Nib thin, so he can drop down a narrow 18 pt shaft | Thin, @terrain | RETAINED |
| A2 | A lid closes the shaft 1.5 s after the thin form: the drop is a 90 f window | Lid | ADDED |
| R2 | On the lower floor a crack opens ahead and widens; jump it early | Crack, Widen | RETAINED |
| R3 | A lower dome makes Nib wide; the wide body walks back over the pit | Wide | RETAINED |
| A1 | The pit widens on to 240 pt 2.5 s after it reached 192: wide must cross at once | Edge | ADDED |
| R4 | T-shaped springs on stems bounce only a wide body up to the door ledge | T1, T2, @exit | RETAINED |

#### 009·4 · Wide Climb

Why harder: The carpet reaches higher (stair 2), and the top block does not wait.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | One floor dome starts a slow growth to wall-to-wall width | Grow | RETAINED |
| R2 | Static blocks form stairs | @terrain, B4 | RETAINED |
| R3 | The very wide body rests on the top block and the shelf; held ≈ 2 s, then shrinks over 1.2 s (timed: DESIGN ASSUMPTION) | Grow, @terrain | RETAINED |
| R4 | A spike carpet creeps along the floor (one 48 pt spike per 0.30 s), then onto stair 1 | Carpet1, Carpet2, Carpet3, Carpet4, Carpet5, Carpet6, Carpet7, Carpet8 | RETAINED |
| A1 | Two more carpet modules on stair 2: no rest there | Carpet9, Carpet10 | ADDED |
| A2 | The top block (terrain look) sinks 0.5 s after the wide body rests on it | B4 | ADDED |

#### 009·5 · Size Chamber

Why harder: The reference is a calm D3 finale; ours makes the growth a positioning task and ends with a hop under spikes.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | A floor dome makes Nib tiny; a hole opens at the gate (only tiny fits) into a sealed chamber | Tiny, HoleP, @terrain | RETAINED |
| R2 | A ceiling dome, reached by tiny's jump, puts spikes on both chamber walls and grows Nib very wide and flat | Flat, WallL, WallR | RETAINED |
| A1 | Floor spikes under the dome 0.5 s after the touch: leave the centre while growing | Under | ADDED |
| R3 | At the peak a shaft opens and a spring appears under it; Nib reverts to normal | Lid, Shaft, Flat | RETAINED |
| R4 | The spring launches normal Nib up the shaft; a missed steer drops back in | Shaft | RETAINED |
| A2 | A ×(1, 4) dome under a spiked lintel before the door: hop it | Lintel, LintelSp | ADDED |

#### 010·1 · Retreat

Why harder: One more retreat than the reference, and the way back is timed by a creeper faster than Nib.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | On approach the door slides away; spikes pop where it stood | Door, SetA | RETAINED |
| R2 | The same happens a second time | Door, SetB | RETAINED |
| R3 | Jumping toward the door pops spikes where Nib lands (land, jump) | LandA, LandB | RETAINED |
| R4 | The door sinks and comes up by the spawn | Door | RETAINED |
| R5 | A spike pair creeps after Nib on the way back | Creeper | RETAINED |
| A1 | The returned door retreats once more to the wall (x 96) over new spikes SetW | Door, SetW | ADDED |
| A2 | The creeper runs 260 pt/s after 0.6 s: any hesitation is caught | Creeper | ADDED |

#### 010·2 · Stepping Pads

Why harder: The outward trip allows no pause (a 1.0 s stand sinks the pad), and the landing back is not safe.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | A spike field with one pad | Field, P1 | RETAINED |
| R2 | Each landing shows the next pad further from the door (pitch 168, gaps 96) | P2, P3, P4, P5 | RETAINED |
| A1 | A pad stood on for 1.0 s without a break sinks (stand_time); leaving resets it | P1, P2, P3, P4, P5 | ADDED |
| R3 | At the end the far door goes and the real door appears back on the safe floor | Door | RETAINED |
| R4 | The pads sink into the spikes in order (P5 → P1); hop back quickly | P1, P2, P3, P4, P5 | RETAINED |
| A2 | Spikes pop at the safe floor's edge 0.25 s after the landing back (Edge) | Edge | ADDED |

#### 010·3 · Zigzag

Why harder: The reference (D3) had the most room: three added beats (chunk, crumbling landing, second bump), no new mechanic.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | A descending zigzag corridor (floors y 192 / 384 / 576, drops right then left) | @terrain | RETAINED |
| A1 | A terrain chunk of floor 1 falls 0.35 s after Nib passes under it | Chunk | ADDED |
| A2 | The landing at the bottom crumbles 0.3 s after the landing (terrain lip keeps the drop on it) | Land, @terrain | ADDED |
| R2 | At the bottom the door slides toward a spike bed as Nib approaches (open while it slides) | Door, Bed | RETAINED |
| R3 | A spike bump pops up in front of Nib; jump it and catch the door | Bump | RETAINED |
| A3 | A second bump at x 720, 0.3 s after the landing past the first | Bump2 | ADDED |

#### 010·4 · Decoy

Why harder: The bounce rhythm breaks once at the pause, and the landing must be deep (the lip crumbles).

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | A room with no floor (spike pit x 192–1056) | Pit | RETAINED |
| R2 | A door on a floating stem is a decoy: contact bounces Nib and starts it sliding to the ledge | Decoy, Stem | RETAINED |
| R3 | At the end of the slide the real door appears on the ledge and the decoy falls | Door, Stem, Decoy | RETAINED |
| A1 | A 0.4 s pause half-way splits the slide: re-time the bounce rhythm once | Stem | ADDED |
| A2 | The lip (terrain look) crumbles 0.2 s after the landing: keep running | Lip | ADDED |

#### 010·5 · Puppet Door

Why harder: A faster door (1.25×) and one more hazard on the same idea, with no second phase.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | Nib is walled in at one end of the platform (pocket x 48–168, 96 deep) | @terrain, @spawn | RETAINED |
| R2 | The door copies Nib's input (left, right, jump) | Door | RETAINED |
| R3 | Door hazards: a gap at the far edge, a spike bump mid-way and a pit that opens near Nib | @terrain, Bump, PitLid | RETAINED |
| A1 | The door moves at 1.25× Nib's speed (speed_k): every door jump comes a fifth sooner | Door | ADDED |
| A2 | Two spikes pop at x 456, 0.3 s after the door clears the bump: a third door jump | Late | ADDED |
| R4 | Steer the door to Nib: it drops 96 pt into the pocket | Door, @exit | RETAINED |
<!-- generated:end mapping -->

## Solutions and wrong routes

<!-- generated:begin routes -->
#### 006·1 · Three Ferries

Solution: `to 380 · dir 0 · wait 310 · to 1036 · jump 20 · dir 0 · grounded · wait 30 · dir r · jump 30 · grounded · to 1224`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| ride the left ferry | FerryL |
| ride the right ferry | FerryR |
| jump off the middle ferry before the dock | – |
| walk off the docked ferry onto the lip | Lip |
| run on for the door | Lintel |

#### 006·2 · Turnstile Row

Solution: `to 760 · dir 0 · wait 234 · dir r · jump 30 · grounded · to 1176`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| jump toward the ledge before the turn | – |
| jump at the turn | Turn |
| wait on the docked block | Turn |

#### 006·3 · Stacker

Solution: `to 600 · dir 0 · grounded 120 · dir r · to 646 · dir 0 · wait 49 · jump 30 · grounded · wait 48 · jump 30 · grounded · wait 41 · jump 30 · grounded · wait 4 · jump 30 · grounded · wait 11 · jump 30 · grounded · wait 45 · jump 30 · grounded · to 676 · jump 30 · grounded · to 1176`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| one jump on layer 3 | Thorn |
| stop on the ledge landing | Doorstep |

#### 006·4 · Vanishing Bridge

Solution: `to 250 · jump 17 · dir 0 · grounded · wait 12 · dir r · to 376 · jump 17 · dir 0 · grounded · wait 12 · dir r · to 508 · jump 17 · dir 0 · grounded · wait 12 · dir r · to 640 · jump 17 · dir 0 · grounded · dir r · to 760 · dir 0 · wait 53 · dir r · jump 22 · dir 0 · grounded · dir r · to 900 · hop · to 1200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk the bridge | – |
| wait on stone 3 | – |
| jump during the wait on stone 4 | Hush |
| wait too long on stone 4 | Hush |
| short hop onto the lip and stop | Lip |
| step back onto the Lip from the ledge: the hole kills | Lip |

#### 006·5 · Riser

Solution: `dir r · hop · hop · hop · dir 0 · wait 60 · dir r · to 390 · hop · to 1176`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| stand on the stairs | Stairs1, Stairs2 |
| climb past the riser onto step 5 | Top |
| stop on the shelf landing | Lip |
| stop on the shelf | Chase |

#### 007·1 · Spawners

Solution: `dir r · to 165 · jump 10 · wait 2 · dir 0 · launched · dir r · grounded · launched · grounded · to 764 · jump 10 · wait 2 · dir 0 · launched · dir r · grounded · hop · to 1212`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| jump strip A without F1 | – |
| stop after the F2 landing (A1) | Landing |
| walk into S3 without jumping | Landing |
| bounce on S3 (R4) | S3, Hood |
| stop under the hood past S3 (A2) | S3, Hood |

#### 007·2 · Bait Pit

Solution: `dir r · launched · grounded · to 525 · jump 30 · grounded · to 765 · jump 8 · dir 0 · launched · dir l · grounded · dir r · to 680 · jump 30 · grounded · jump 6 · wait 4 · dir 0 · launched · dir r · grounded · to 1200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right into pit 2 (bait) | P2, P2Back |
| jump at the ledge face over pit 3 (R3) | P3Ext |
| pit-3 bounce held right toward the ledge | Pit3 |
| arrive late at the raised spring (A2) | Raised |

#### 007·3 · Runaway Spring

Solution: `dir r · to 230 · jump 14 · wait 2 · dir 0 · launched · dir r · wait 26 · dir 0 · launched · dir r · wait 26 · dir 0 · launched · dir r · wait 24 · dir 0 · launched · dir r · wait 26 · dir 0 · launched · dir r · wait 32 · dir 0 · launched · dir r · grounded · to 1100 · hop · to 1212`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk off the start ledge | – |
| hold right on the first bounce (no steering taps) | Runaway |
| jump the pit from the start ledge | – |
| walk into the pop-up spring (A2) | Pop, Lintel |

#### 007·4 · Shaft

Solution: `dir r · to 245 · dir 0 · wait 6 · dir l · launched · dir r · grounded · to 593 · jump 6 · wait 2 · dir 0 · launched · dir r · wait 20 · launched · wait 10 · grounded · jump 30 · grounded · to 1170 · grounded · dir l · to 1008`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right into the shaft | Pedestal |
| walk off the tall block onto the pop-up (R4) | Ceil, Pop |
| wait at the shaft bottom (A2) | Carpet1 |

#### 007·5 · Shifting Row

Solution: `dir r · to 192 · jump 14 · wait 2 · dir 0 · launched · aim 420 · aim 612 · aim 708 · aim 756 · dir r · grounded · to 1200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right into the pit | – |
| skip a spring | Row1 |
| short last bounce onto the lip (A1) | Lip |
| short last bounce onto the lip, then run (A2) | Landing |
| stop after the ledge landing (A2) | Landing |

#### 008·1 · First Jumps

Solution: `dir r · to 700 · aim 840 · dir l · to 1104`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| jump over tile 1 and pit 1 | – |
| stop on the pillar lip | T1, PillarLip |
| no steer: fall past the shaft | T2, Lid, LidSp |
| stop after tile 3 | T3, Landing |

#### 008·2 · Drifter

Solution: `dir r · to 252 · dir 0 · wait 248 · dir r · to 548 · dir 0 · wait 70 · dir r · to 790 · aim 840 · wait 70 · dir r · to 1200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| wait on the slot edge | T1, P2Edge |
| early drop onto the bait tile | T2, Ledge |
| no steer after P3 | Raft3 |
| no re-steer as raft 3 steps back | Raft3 |

#### 008·3 · Compartments

Solution: `dir r · to 978 · jump 6 · aim 1024 · dir l · jump 30 · grounded · to 628 · jump 30 · grounded · dir l · wait 120 · dir r · to 618 · jump 30 · grounded · to 1024 · dir 0 · aim 1080 · wait 60 · dir r · to 1212`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk into the bait tile | A |
| late climb under the closing hatch | Hatch |
| walk into the opened pit | Trap, A |
| run over trapdoor 2 | B, Trap2, Trap2Sp |

#### 008·4 · Push-back

Solution: `dir r · to 950 · wait 10 · dir l · wait 90 · dir r · to 1212`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| back off after touch 3 | V, K3 |
| held run after touch 6 | V, FarA, Rest |
| stand on the rest chunk | Rest |

#### 008·5 · Hunter

Solution: `dir r · to 150 · dir 0 · wait 80 · dir l · to 325 · dir 0 · wait 80 · dir r · to 440 · dir 0 · wait 80 · dir r · to 830 · dir 0 · wait 160 · dir l · wait 5 · dir r · jump 30 · grounded · to 1212`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| near tile first | T1, Hunter |
| wait on block 2 | T2, B2 |
| walk into the door tile | T5, HunterDoor |

#### 009·1 · Grow, Shrink

Solution: `dir r · to 500 · jump 30 · grounded · to 990 · jump 10 · grounded · to 1176`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| skip the tall dome: the high dome is out of reach, dies on the pit spikes | – |
| late run under the low ceiling (11 f pause) is crushed (R2) | Grow |
| wait 70 f after the shrink: the risen pit spikes kill (A1) | Shrink, PitSp |
| stop under the column: crushed (A2) | Shrink, Column |
| walk into the last dome: crushed into the spiked block (R4) | Last |

#### 009·2 · Strand

Solution: `dir r · to 140 · dir 0 · wait 50 · dir r · to 230 · dir 0 · wait 20 · dir r · to 262 · jump 30 · grounded · to 848 · jump 30 · grounded · to 940 · dir l · jump 30 · grounded · to 820 · dir 0 · wait 150 · dir r · to 850 · jump 30 · grounded · to 1060 · jump 30 · grounded · to 1200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| skip the first dome: no shrink, no platform, dies in the pit | – |
| wait at the hole: falls (R2) | Shrink, Hole |
| stay under the hood: dies growing tall (R4) | R |
| leave before the revert: the tall jump fails, dies in the pit (R5) | R |
| wait far left on the platform: caught by the wave (A1) | R, Platform |
| stop on the take-off edge: it drops (A2) | Takeoff |
| run on after touching R: no take-off edge, dies in the last gap | R |
| tiny hop over R: no take-off edge, dies in the last gap | Shrink |

#### 009·3 · Thin, then Wide

Solution: `dir l · to 526 · dir 0 · wait 40 · dir r · to 580 · jump 30 · grounded · to 900 · dir 0 · wait 70 · dir l · to 150`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| thin walks over the crack: falls (R2) | Thin, Crack |
| thin walks left to the stems: falls short (R4) | Thin |
| thin walks back over the pit without the wide dome: falls (R3) | Thin, Crack |
| wait 180 f after the wide form: falls through the widened pit (A1) | Wide, Edge |

#### 009·4 · Wide Climb

Solution: `dir r · to 290 · jump 30 · grounded · jump 30 · grounded · jump 30 · grounded · jump 30 · grounded · to 1176`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| skip the dome: cannot bridge the 192 pt gap, falls | – |
| held start (40 f pause after the dome): caught by the carpet (R4) | Grow, Carpet1 |
| 40 f pause on stair 1: B4 sinks before the body bridges, falls (A2) | Grow, B4 |
| stop on the top block: the sinking block and the carpet kill (A1 / A2) | Grow, B4, Carpet9 |

#### 009·5 · Size Chamber

Solution: `dir r · to 354 · dir 0 · wait 80 · dir r · to 410 · jump 30 · grounded · to 545 · dir 0 · wait 200 · dir r · to 652 · dir 0 · launched · wait 20 · dir r · grounded · to 1040 · jump 30 · grounded · to 1200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| stay at the centre: the floor spikes kill (A1) | Flat, Under |
| move to the left wall while growing: wall spikes (R2) | Flat, WallL |
| hold right into the right wall: wall spikes (R2) | Flat, WallR |
| walk into the last dome: crushed into the lintel spikes (A2) | Lintel |

#### 010·1 · Retreat

Solution: `dir r · to 543 · jump 20 · aim 648 · dir r · to 664 · jump 20 · aim 766 · dir r · to 784 · jump 20 · aim 880 · dir r · to 900 · jump 20 · aim 1030 · dir r · to 1040 · dir l · to 1016 · jump 20 · aim 912 · dir l · to 894 · jump 20 · aim 792 · dir l · to 772 · jump 20 · aim 672 · dir l · to 652 · jump 20 · aim 540 · dir l · to 262 · jump 20 · aim 140 · dir l · to 96`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| held run right | SetA |
| walk on after the first landing | LandA |
| 30 f pause before the way back | Creeper |
| walk straight into the returned door | SetW |

#### 010·2 · Stepping Pads

Solution: `dir r · to 296 · jump 20 · aim 410 · dir r · to 450 · jump 20 · aim 578 · dir r · to 618 · jump 20 · aim 746 · dir r · to 786 · jump 20 · aim 914 · dir r · to 954 · jump 20 · aim 1080 · dir l · to 1064 · jump 20 · aim 920 · dir l · to 896 · jump 20 · aim 752 · dir l · to 728 · jump 20 · aim 584 · dir l · to 560 · jump 20 · aim 416 · dir l · to 392 · jump 20 · aim 250 · dir l · to 96`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| 1.0 s stand on P1 | P1 |
| 50 f pause on P2, then the way back | P2 |
| 12 f pause on P5 | P5, Door |
| stop on the safe floor after the return | Edge |
| run on past P5 | P5 |

#### 010·3 · Zigzag

Solution: `dir r · to 1200 · dir l · to 128 · dir r · to 436 · jump 20 · grounded · to 700 · jump 20 · grounded · to 1060`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| 20 f pause under the chunk | Chunk |
| 24 f pause on the landing | Land |
| held run into the first bump | Bump |
| no jump at the second bump | Bump2 |
| 40 f pause before the bumps loses the door | Door, Bump |

#### 010·4 · Decoy

Solution: `dir r · to 186 · jump 20 · aim 288 · aim 361 · aim 470 · aim 578 · aim 629 · aim 743 · aim 890 · dir r · to 1176`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| walk off the start ledge | – |
| pause on the lip | Lip |
| wait for a 7th bounce | Decoy, Stem |

#### 010·5 · Puppet Door

Solution: `dir l · wait 82 · jump 20 · wait 24 · jump 20 · wait 26 · jump 20 · wait 120 · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right: the door walks into the gap | Door |
| no jump at the bump | Door |
| no jump at the late spikes | Late |
| jump before the late spikes pop | Late |
| no jump at the pit | PitLid |
<!-- generated:end routes -->

## Evidence (tests, device, validator)

<!-- generated:begin evidence -->
Test run: `tests/output/scope_batch.json` · 2026-12-16T14:05:17 · Godot 4.7.2-stable (official) · 403 tests · 10755 checks · 0 failed · 1 skipped · 114.0 s · scope batch

Device replay (state-based, `qa_app.py play`): 25/25 stages cleared first try, 0 time stretch, avg FPS 58.0–59.7 (device_play_6-10.json, device_play_9_s2-3.json)

Validator: 0 errors · 0 warnings · 1 info (report-only)

| Stage | Code | Severity | Message |
|---|---|---|---|
| l008_s03 | CEILING_REACH | info | with ceilings no jump path reaches exit (1212.0, 384.0) (head bonk; dynamic pieces ignored) → bot / Design Gate check |
<!-- generated:end evidence -->

## Feasibility probes (report only)

<!-- generated:begin feasibility -->
Report only (`tools/levels/feasibility_probe.gd`): after each step where Nib stands, *pause* = stop 2 s and finish the script, *run* = hold toward the exit. stuck = the scripted rest no longer clears (a timed-script desync or a softlock: a human checks which); blocked = alive at a wall (informational); bypass = a run-on clears while the skipped steps still held a jump / wait / aim.

| Stage | Probes | Pause: cleared / died / stuck | Run: died / blocked / cleared | Findings |
|---|---|---|---|---|
| 006·1 | 4 | 3 / 1 / 0 | 4 / 0 / 0 | – |
| 006·2 | 2 | 1 / 1 / 0 | 2 / 0 / 0 | – |
| 006·3 | 11 | 2 / 1 / 8 | 5 / 6 / 0 | pause-stuck after step 0 'to 600', 2 'grounded 120', 4 'to 646', 8 'grounded', 11 'grounded', 17 'grounded', 20 'grounded', 24 'to 676' |
| 006·4 | 12 | 1 / 11 / 0 | 12 / 0 / 0 | – |
| 006·5 | 5 | 2 / 2 / 1 | 3 / 2 / 0 | pause-stuck after step 1 'hop' |
| 007·1 | 6 | 3 / 1 / 2 | 1 / 5 / 0 | pause-stuck after step 1 'to 165', 10 'to 764' |
| 007·2 | 8 | 3 / 2 / 3 | 8 / 0 / 0 | pause-stuck after step 6 'to 765', 13 'to 680', 15 'grounded' |
| 007·3 | 4 | 2 / 0 / 2 | 4 / 0 / 0 | pause-stuck after step 1 'to 230', 28 'to 1100' |
| 007·4 | 5 | 3 / 1 / 1 | 3 / 2 / 0 | pause-stuck after step 8 'to 593' |
| 007·5 | 2 | 1 / 0 / 1 | 2 / 0 / 0 | pause-stuck after step 1 'to 192' |
| 008·1 | 2 | 1 / 1 / 0 | 2 / 0 / 0 | – |
| 008·2 | 4 | 2 / 2 / 0 | 4 / 0 / 0 | – |
| 008·3 | 8 | 4 / 3 / 1 | 2 / 6 / 0 | pause-stuck after step 16 'to 1024' |
| 008·4 | 2 | 2 / 0 / 0 | 1 / 1 / 0 | – |
| 008·5 | 5 | 4 / 1 / 0 | 5 / 0 / 0 | – |
| 009·1 | 4 | 1 / 3 / 0 | 4 / 0 / 0 | – |
| 009·2 | 13 | 4 / 9 / 0 | 13 / 0 / 0 | – |
| 009·3 | 5 | 2 / 3 / 0 | 4 / 0 / 1 | BYPASS run-on after step 8 'to 900' clears; skipped: wait 70 |
| 009·4 | 5 | 1 / 3 / 1 | 4 / 1 / 0 | pause-stuck after step 7 'grounded' |
| 009·5 | 8 | 6 / 2 / 0 | 5 / 3 / 0 | – |
| 010·1 | 2 | 1 / 1 / 0 | 2 / 0 / 0 | – |
| 010·2 | 2 | 1 / 1 / 0 | 0 / 2 / 0 | – |
| 010·3 | 6 | 2 / 4 / 0 | 5 / 1 / 0 | – |
| 010·4 | 2 | 1 / 1 / 0 | 2 / 0 / 0 | – |
| 010·5 | 1 | 1 / 0 / 0 | 1 / 0 / 0 | – |
<!-- generated:end feasibility -->

## Decisions (hand-written)

Per-stage decisions are in the spec (`decisions`) and in the Pencil card notes (`design/specs/`). Owner reviews:
[BATCH_02_STRATEGY_REVIEW.md](BATCH_02_STRATEGY_REVIEW.md), [BATCH_02_VTC_REVIEW.md](BATCH_02_VTC_REVIEW.md), [BATCH_02_QA_REPORT.md](BATCH_02_QA_REPORT.md) (accepted, tag `phase-4.2-complete`).

## Handoff (hand-written)

Batch 02 is closed. This file is the Phase 4.2.1 pilot of the generated format: regenerate with
`python3 tools/levels/batch_report.py 6-10 --doc docs/BATCH_02.md`. Handoff: [HANDOFF_BATCH_02.md](HANDOFF_BATCH_02.md), [SESSION_CONTINUITY_NOTES.md](SESSION_CONTINUITY_NOTES.md).
