# Batch 17 · Level 046 "Sinking Feeling" (our own design)

One file per batch (Phase 4.2.1). Sections between `generated` markers are written by
`python3 tools/levels/batch_report.py 46 --doc docs/BATCH_17.md`: never edit them by hand. Edit the
spec (`tools/levels/batch17/l046.py`) or rerun the tests, then regenerate. `--check` fails when the
doc no longer matches the spec and the latest runs.

Rules live in one place and are linked, not repeated: [CLAUDE.md](../CLAUDE.md) (no cloud storage, git),
[LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md) (Reference-first, VTC, gates),
[templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

## Research notes (hand-written)

There is no reference: the reference game ends with its Level 46 (our Level 050). Level 046 is the first of four levels of our own design
(owner, 2026-12-25: "no original game for these: think of them yourself"), designed as a written proposal and approved by the owner the same day;
built in one go, no stop at the design gate (owner's rule from Level 033). The `map` rows are **O1…On, status OWN** (`LEVEL["own_design"]`).

| Level | Design | Spec | Tests |
|---|---|---|---|
| 046 | [batch17_l046_design.md](research/batch17_l046_design.md) (§6: what the build changed) | **5 / 5, draft** | suites 18, 19, 22, 27, 58 |

Design gate of the four levels: [BATCH_17_DESIGN_GATE_REPORT.md](BATCH_17_DESIGN_GATE_REPORT.md). Engine: [TRAP_CATALOG.md](TRAP_CATALOG.md) (Batch 17).

## Overview

<!-- generated:begin overview -->
| Level | Name | Reference | Goal |
|---|---|---|---|
| 046 | Sinking Feeling | none (our own design, Batch 17) | Whatever stands still here goes under. Doors included. |

| Stage | Name | Tier | Par (s) | Deaths exp. | Bot clear (s) | Narrowest window (f) | R | A / O | Wrong routes |
|---|---|---|---|---|---|---|---|---|---|
| 046·1 | Don't Just Stand There | D6 | 14.0 | 8–15 | 5.65 | 18 | 0 | 4 | 6 |
| 046·2 | Go With the Flow | D6 | 12.0 | 10–20 | 5.97 | 9 | 0 | 4 | 5 |
| 046·3 | Hourglass | D7 | 10.0 | 10–20 | 3.70 | 18 | 0 | 5 | 6 |
| 046·4 | Lie Low | D7 | 12.0 | 12–25 | 5.88 | 9 | 0 | 5 | 6 |
| 046·5 | Hourglass, Turned | D7 | 10.0 | 15–35 | 6.02 | 18 | 0 | 5 | 8 |
<!-- generated:end overview -->

## Reference → ours (R/A mapping)

<!-- generated:begin mapping -->
#### 046·1 · Don't Just Stand There

Why harder: Nothing is hidden by a trick: every bed is sand and looks like sand. What he cannot see is how deep it is, and each bed answers the lesson of the one before with its opposite: the first forgives a stand, the second is too long to walk, the third kills the hop that saved him.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | R46-1-1: a bed of sand: he sinks, walking slows it, a jump gets him out; this one has a stone bottom at the chin, so nothing here kills | BedA | OWN |
| O2 | R46-1-2: the same look, no bottom: too long to walk through, it buries the walker about 65 pt short of its end | BedB | OWN |
| O3 | R46-1-3: the shelf over it is sand too, 24 thick: it lets a stander through onto the bed below, alive; under it only bump hops | Shelf, Rung | OWN |
| O4 | R46-1-4: a bed with teeth at the depth of a stand, under a tooth ceiling with a notch: the stander and the hopper die, the walker lives | BedC, CeilingTeethL, CeilingTeethR | OWN |

#### 046·2 · Go With the Flow

Why harder: Every flow is honest and can be read from its grain. What cannot be read is that the friendly one answers him, and that the door is standing on the same stuff.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | R46-2-1: a river that carries him toward the door, and turns against him 0.25 s after his first landing on it (a 0.2 s ramp, the grain turns with it) | R1 | OWN |
| O2 | R46-2-2: the shelf over it, with a tooth ceiling: a walker is let down at its end onto the untouched river, which carries him out | Shelf, ShelfTeeth | OWN |
| O3 | R46-2-3: a river against him (150 pt/s) under a ceiling: bump hops only, no rest | R2 | OWN |
| O4 | R46-2-4, -5: the door stands on sand; it sinks once he has walked out from under the ceiling (24 out for 1.35 s); whoever leaves the ceiling in the air never wakes it | Line, Post, R3, @exit | OWN |

#### 046·3 · Hourglass

Why harder: It reads as 'get out before the sand is gone' and both rims are a lie, one unreachable and one empty: the way is down with the sand, and then the sand on the door's side is where the spout hits.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | R46-3-1: the basin drains on its clock from the moment he has control; the grain runs to the middle, where the hole is | Basin | OWN |
| O2 | R46-3-2: the door comes up out of the sand on a post: it opens at 3 s, the teeth at the bottom bite from 5.4 s | Post, @exit, Basin | OWN |
| O3 | R46-3-3: a spout from 2.5 s on the sand before the post: whoever stands in its stream sinks twice as fast | Spout | OWN |
| O4 | R46-3-4: the right rim is a lie by a second: a jump from the surface reaches a rim only in the first 2.25 s (calculated), crossing the basin takes longer | @terrain | OWN |
| O5 | R46-3-5: the second way: a rung over the rim's end, two sand-topped blocks and a sand ledge over the basin: 0.5 s per landing, stuck at the chin for whoever stands; the ledge ends over the sand beside the post | Rung, B1, B2, Ledge | OWN |

#### 046·4 · Lie Low

Why harder: Three stages of 'never stand still', and now standing still is the move; and it must be done over one of three places while a clock runs that he can see but not stop.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | R46-4-1: a sand layer as the floor of a low corridor, teeth above: no hop; walked, it holds; a stand lets him through in 0.67 s | Layer, CeilingTeeth | OWN |
| O2 | R46-4-3: the broom, by the clock from control, 200 pt/s from the far end: it kills whoever is not through the floor; a walker in sand slows down and is caught | Broom1, Broom2, Broom3 | OWN |
| O3 | R46-4-2: two stone islands in the layer reset his depth and give no cover | @terrain | OWN |
| O4 | R46-4-4: the lower room is in plain sight: three places where falling is safe (a stone, a river that carries him on, the stone by the door), the rest teeth | @terrain | OWN |
| O5 | R46-4-5: the lower way: two hops in the river with its flow, a stone, a running jump over 48 of teeth, the door | LowerR, @exit | OWN |

#### 046·5 · Hourglass, Turned

Why harder: Everything from the level is on the clock at once: the trough sinks under him, the lower sand lifts him, the stream buries him, the flows pull, the roof's teeth come down to meet him, and all of it is honest and visible except the hole and the depth over the teeth.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | R46-5-1: the trough drains under him while he stands on it (16 pt/s, empty at 3 s), through the neck under the spout; the stream goes down with it | Trough, Spout, Neck | OWN |
| O2 | R46-5-3: the lower chamber fills at 30 pt/s and lifts him; its teeth are safe once the sand stands over them | Lower, UnderTeethL, UnderTeethM | OWN |
| O3 | R46-5-4: the stream buries a stander in a third of a second; the flows carry him away from it | Neck, Lower | OWN |
| O4 | R46-5-5: the ledge with the door in a niche under the floor, teeth under it: a jump from the surface reaches it from about 4.6 s, the sand shuts the door at 7.0 s and reaches the roof at 8.0 s; the roof over the left half and the middle carries teeth, the right part is plain | Ledge, LedgeTeeth, @exit | OWN |
| O5 | R46-5-2: the second hole, under the sand until the trough is empty at 3.0 s: the dry way down, far from the stream, for whoever hops on across the trough | Trough, @terrain | OWN |
<!-- generated:end mapping -->

## Solutions and wrong routes

<!-- generated:begin routes -->
#### 046·1 · Don't Just Stand There

Solution: `dir r · to 585 · dir r · hop 3 · hop 3 · hop 3 · hop 3 · hop 3 · hop 3 · dir 0 · grounded · dir r · to 1340 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | BedB |
| stand in the first bed to look | BedA, BedB |
| stand on the shelf, then stand where it drops him | Shelf, BedB |
| hop through the last bed | BedC |
| stop in the last bed to look at the door | BedC |
| a late hop under the shelf | BedB |

#### 046·2 · Go With the Flow

Solution: `dir r · to 330 · dir 0 · wait 20 · dir r · hop 3 · hop 3 · hop 3 · hop 3 · hop 3 · hop 3 · hop 3 · dir 0 · grounded · dir r · to 760 · to 830 · dir r · hop 3 · hop 3 · hop 3 · dir 0 · grounded · dir r · to 1036 · dir r · jump 8 · grounded · dir 0 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | R1 |
| ride the river and stand to see it turn | R1 |
| walk the river after the turn | R1 |
| stop under the second ceiling | R2 |
| walk out and run to the door | Line, Post |

#### 046·3 · Hourglass

Solution: `dir r · to 370 · dir r · hop 20 · hop 20 · hop 20 · hop 20 · hop 20 · dir 0 · grounded · dir r · to 936 · clear 300`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | Basin |
| stand in the basin | Basin |
| look first, hop late | Basin |
| stand in the stream | Basin, Spout |
| stand on a block | B1, Basin |
| wait on the left rim for a door | Basin |

#### 046·4 · Lie Low

Solution: `dir r · to 500 · dir 0 · through · grounded · dir r · to 566 · dir r · hop 20 · hop 20 · dir 0 · grounded · dir r · to 880 · dir r · jump 8 · grounded · to 1180 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | Layer |
| hop in the corridor | Layer |
| stop over the teeth to think | Layer |
| stop on an island when the broom comes | Layer |
| walk on with the broom behind | Layer |
| jump short of the lower teeth | Layer, LowerR |

#### 046·5 · Hourglass, Turned

Solution: `dir r · to 250 · dir r · hop 20 · hop 20 · dir 0 · grounded · dir r · to 600 · dir r · through · dir r · to 650 · dir 0 · grounded · dir r · hop 20 · hop 20 · dir 0 · grounded · dir 0 · hop 20 · hop 20 · dir r · to 1080 · dir r · jump 8 · grounded · to 1198 · clear 300`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | Trough, Lower |
| stand in the trough, then walk on | Trough, Lower |
| through the neck at once | Trough, Lower |
| stand in the stream below | Trough, Lower |
| ride up under the ledge | Trough, Lower |
| too slow: hop about under the roof | Trough, Lower |
| wait until the trough is empty, then run | Lower |
| wait until the trough is empty, run and jump at the ledge | Lower |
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

Not probed yet: 046
<!-- generated:end feasibility -->

## Decisions (hand-written)

No design gate from Level 033 on (owner, 2026-12-23). The owner approved the proposal and answered no single question: the proposal's own answers
were taken. What the build changed against the proposal, and why, is in [HANDOFF_BATCH_17.md](HANDOFF_BATCH_17.md) ("Choices made without asking"),
in the "decisions" of each stage and in §6 of the design proposal.

## Handoff (hand-written)

[HANDOFF_BATCH_17.md](HANDOFF_BATCH_17.md).
