# Batch 20 · Level 049 "Déjà Vu" (our own design)

One file per batch (Phase 4.2.1). Sections between `generated` markers are written by
`python3 tools/levels/batch_report.py <A-B> --doc docs/BATCH_20.md`: never edit them by hand. Edit the
spec (`tools/levels/batch*/lNNN.py`) or rerun the tests, then regenerate. `--check` fails when the
doc no longer matches the spec and the latest runs.

Rules live in one place and are linked, not repeated: [CLAUDE.md](../CLAUDE.md) (no cloud storage, git),
[LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md) (Reference-first, VTC, gates),
[templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

## Research notes (hand-written)

No reference: the reference game ends at its Level 46 (Level 050, [BATCH_16.md](BATCH_16.md)). The level is our own design, proposed in
[batch17_l049_design.md](research/batch17_l049_design.md) (approved by the owner on 2026-12-25; its §6 lists what was changed while building) and
gathered with the three other Batch 17 levels in [BATCH_17_DESIGN_GATE_REPORT.md](BATCH_17_DESIGN_GATE_REPORT.md). The map rows are O rows (OWN):
there is nothing to retain.

| Level | Design | Spec | Tests |
|---|---|---|---|
| 049 | [batch17_l049_design.md](research/batch17_l049_design.md) | **5 / 5, draft** | suites 18, 19, 22, 27, 61 |

## Overview

<!-- generated:begin overview -->
| Level | Name | Reference | Goal |
|---|---|---|---|
| 049 | Déjà Vu | own design (Batch 17–20, no reference) | The room forgets nothing. Least of all him. |

| Stage | Name | Tier | Par (s) | Deaths exp. | Bot clear (s) | Narrowest window (f) | R | A / O | Wrong routes |
|---|---|---|---|---|---|---|---|---|---|
| 049·1 | Right Behind You | D6 | 9.0 | 8–15 | 5.00 | 11 | 0 | 5 | 5 |
| 049·2 | Rewind | D6 | 10.0 | 10–20 | 6.27 | 8 | 0 | 5 | 5 |
| 049·3 | Burnt Bridges | D6 | 9.0 | 10–20 | 4.92 | 13 | 0 | 4 | 3 |
| 049·4 | Not You | D6 | 9.0 | 12–25 | 5.18 | 11 | 0 | 3 | 4 |
| 049·5 | Family Reunion | D7 | 12.0 | 20–40 | 5.75 | 11 | 0 | 4 | 4 |
<!-- generated:end overview -->

## Our rules (O mapping)

<!-- generated:begin mapping -->
#### 049·1 · Right Behind You

Why harder: The ghost does not block and looks like decoration for one life; it kills whoever becomes careful after a death, which is everybody. The two timed pieces stand on the floor where the ghost also runs.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | R49-0: after his first death a transparent Nib runs his last life again, from the spawn, 0.5 s after control returns; Restart forgets it, a death does not | Ghost | OWN |
| O2 | R49-1-1: this ghost kills on touch: whoever waits where he waited, or is slower than he was on the old path, meets it | Ghost | OWN |
| O3 | R49-1-2: teeth on the floor by the level's clock, up 0.6 s, down 0.6 s: the place everybody waits | Beat, Teeth | OWN |
| O4 | R49-1-3: a strip of the floor before the door opens 0.2 s after a look-ahead zone or a step: a runner finds it gone and jumps the 96 from before it | Strip | OWN |
| O5 | R49-1-4, -5: the ledge is the second way; two pieces of it go 0.3 s after his feet touch them: over the teeth, and at its end over the strip | LedgeGap, LedgeEnd | OWN |

#### 049·2 · Rewind

Why harder: The ghost is the mirror image in time of his best attempt: the farther he got, the longer and the more exact the thing that comes back at him. He must alternate the lanes and keep the times in his head.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | R49-2-1: the ghost kills on touch and replays backwards: it appears where he died and runs his life back to the spawn, where it fades; a fall is a rise | Ghost | OWN |
| O2 | R49-2-2: beat teeth on the floor lane | Beat, Teeth | OWN |
| O3 | R49-2-3: a piece of the ledge goes 0.3 s after his feet touch it; under it the plain floor (a fall, then the lower lane) | LedgeGap | OWN |
| O4 | R49-2-4, -5: teeth under the ledge's end that pop under whoever lands: a drop off the end dies, a running jump lands past them at the door; a runner on the floor never lands and is safe | Landing | OWN |
| O5 | the hole in the ledge lets him change lane once on the way down; nobody comes up there | @terrain | OWN |

#### 049·3 · Burnt Bridges

Why harder: He expects the ghost to kill and runs from a thing that cannot hurt him; what it does he sees only at a shut gate, 2 s too late. The gates that bite are exactly the ones nearest his last death, so the farther he got, the more of his way is taken from him.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | R49-3-1: the ghost passes through him and presses every switch he pressed last life, at double speed: behind him for the first second, ahead of him from then on | Ghost | OWN |
| O2 | R49-3-2, -3: four gates, two on each lane, each opened for 2 s by the switch 120 pt before it, once per life; a gate the ghost opened 2 s before he arrives is shut for the rest of the life | SwL1, L1, SwL2, L2, SwU1, U1, SwU2, U2 | OWN |
| O3 | R49-3-4: teeth on the door platform that pop when he reaches the top step, up 0.5 s, then armed again: a stop or a hop | PlatformTeeth | OWN |
| O4 | R49-3-5: the hole in the ledge between the second upper switch and its gate lets him change lane: down onto the lower lane, or up a ladder of three one-way rungs out of a spent lower lane (then back to the second upper switch); the left stairs are the other way up | @terrain | OWN |

#### 049·4 · Not You

Why harder: He is safe while the ghost lives and unsafe the moment it dies, and he knows that moment only roughly. The better his last life, the more slabs it wastes now. 'Do not stand still' and 'stand still to get a step' are both true, at different times.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | R49-4-1, -4: the ghost passes through him; while it is in the room the slabs go for it, not for him; from the moment it is gone (and in life 1) they go for him | Ghost | OWN |
| O2 | R49-4-2, -3: three stone slabs under the ceiling follow their target's x at 220 pt/s within their range and fall (288 pt in 0.6 s) once it has stood still 0.25 s under them; a slab lies as a step, never rises again, shatters when it lands on the ghost, and waits while another lies under the spot | SlabA, SlabB, SlabC | OWN |
| O3 | R49-4-5: the wall before the door is 72 high: a lying slab beside it is the step he needs | @terrain | OWN |

#### 049·5 · Family Reunion

Why harder: His two best attempts are in the room with him and the door waits for the longer of them: every good attempt makes the next one longer. In life 2 he reaches the door and it does not open.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | R49-5-1: the ghost of the last life, forwards, kills on touch, 0.5 s behind him (the rule of 049·1) | GhostA | OWN |
| O2 | R49-5-2: the ghost of the life before last, backwards, kills on touch (the rule of 049·2); life 2 has only the first, life 3 on has both | GhostB | OWN |
| O3 | R49-5-3: the door is shut while a ghost is in the room or still to come, and opens 0.3 s after the last one has faded; life 1 open from the start | @exit | OWN |
| O4 | R49-5-5: three lanes 144 apart: the floor with the pit and the beat teeth; the middle lane with a piece that goes 0.3 s after his feet, ending over the beat teeth; the top lane, reached over two one-way rungs, with a strip that opens 0.2 s after its zone, ending over the plain floor by the door | Beat, Teeth, Ledge1Gap, Ledge2Strip | OWN |
<!-- generated:end mapping -->

## Solutions and wrong routes

<!-- generated:begin routes -->
#### 049·1 · Right Behind You

Solution: `dir r · to 665 · hop · to 800 · dir 0 · tick 4 · dir r · to 1100 · hop · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | – |
| walk onto the strip | Strip |
| stand on the ledge's end | LedgeEnd, Strip |
| wait at the spawn after a death (in the life after a death) | – |
| the same way as last life, with a look round (in the life after a death) | – |

#### 049·2 · Rewind

Solution: `dir l · to 350 · jump 4 · grounded · wait 3 · jump 4 · grounded · wait 3 · jump 4 · grounded · wait 3 · dir r · jump 4 · grounded · to 650 · hop · hop · to 1040 · hop · to 1215 · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | – |
| drop off the ledge's end | Landing |
| a hop on the floor before the door | Landing |
| wait at the spawn after a death (in the life after a death) | – |
| the floor again after the death on the floor (in the life after a death) | – |

#### 049·3 · Burnt Bridges

Solution: `dir r · to 930 · hop · jump 3 · grounded · jump 3 · grounded · dir 0 · wait 48 · dir r · jump 4 · grounded · to 1200 · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | – |
| run onto the door platform | PlatformTeeth |
| a jump from the ledge's end to the door platform: 144 pt, he comes down on the stairs (falls back) | SwU1, U1, SwU2, U2 |

#### 049·4 · Not You

Solution: `dir r · to 665 · hop · to 1020 · dir 0 · ghost_gone · fired SlabB,SlabC · wait 4 · dir l · to 900 · dir r · to 950 · hop · hop · to 1180 · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | – |
| a look at the pit | SlabA |
| stand at the wall and stay | SlabC |
| stand still while the ghost lives, and go on standing when it is gone (in the life after a death) | SlabA |

#### 049·5 · Family Reunion

Solution: `dir r · to 615 · hop · to 900 · dir 0 · tick 6 · dir r · to 1170 · dir 0 · ghost_gone · dir r · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | – |
| walk over the middle lane's piece (falls back) | Ledge1Gap |
| wait at the spawn after a death (in the life after a death) | – |
| the floor again, slower (in the life after a death) | – |
<!-- generated:end routes -->

## Evidence (tests, device, validator)

<!-- generated:begin evidence -->
Test run: `tests/output/scope_batch.json` · 2026-12-25T15:18:45 · Godot 4.7.2-stable (official) · 1068 tests · 36250 checks · 0 failed · 1 skipped · 337.4 s · scope batch

Device replay: none found (`python3 tools/android/qa_app.py play A-B`).

Validator: 0 errors · 0 warnings · 0 info (report-only)
<!-- generated:end evidence -->

## Feasibility probes (report only)

<!-- generated:begin feasibility -->
Report only (`tools/levels/feasibility_probe.gd`): after each step where Nib stands, *pause* = stop 2 s and finish the script, *run* = hold toward the exit. stuck = the scripted rest no longer clears (a timed-script desync or a softlock: a human checks which); blocked = alive at a wall (informational); bypass = a run-on clears while the skipped steps still held a jump / wait / aim.

| Stage | Probes | Pause: cleared / died / stuck | Run: died / blocked / cleared | Findings |
|---|---|---|---|---|

Not probed yet: 049
<!-- generated:end feasibility -->

## Decisions (hand-written)

No design gate from Level 033 on (owner, 2026-12-23); the owner approved the proposal on 2026-12-25 and left its open questions to the designers'
proposals. The choices made while building are in [HANDOFF_BATCH_20.md](HANDOFF_BATCH_20.md), in the "decisions" of each stage and in §6 of the
proposal (what differs from it, and why).

## Handoff (hand-written)

[HANDOFF_BATCH_20.md](HANDOFF_BATCH_20.md).

## Decisions (hand-written)

No design gate from Level 033 on (owner, 2026-12-23). The choices made without asking are in [HANDOFF_BATCH_20.md](HANDOFF_BATCH_20.md), in the
"decisions" of each stage and in §6 of the proposal.

## Handoff (hand-written)

[HANDOFF_BATCH_20.md](HANDOFF_BATCH_20.md).
