# Batch 17 · Level 046 "Something Down There" (our own design, rework)

One file per batch (Phase 4.2.1). Sections between `generated` markers are written by
`python3 tools/levels/batch_report.py 46 --doc docs/BATCH_17.md`: never edit them by hand. Edit the
spec (`tools/levels/batch17/l046.py`) or rerun the tests, then regenerate. `--check` fails when the
doc no longer matches the spec and the latest runs.

Rules live in one place and are linked, not repeated: [CLAUDE.md](../CLAUDE.md) (no cloud storage, git),
[LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md) (Reference-first, VTC, gates),
[templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

## Research notes (hand-written)

There is no reference: the reference game ends with its Level 46 (our Level 050). The first version of Level 046 ("Sinking Feeling", quicksand,
[batch17_l046_design.md](research/batch17_l046_design.md)) was played by the owner on 2026-12-25 and not accepted: no surprise, too easy. This is the rework after
[BATCH_17_20_REWORK_PROPOSAL.md](BATCH_17_20_REWORK_PROPOSAL.md) §3 and [BATCH_17_20_REWORK_BUILD.md](BATCH_17_20_REWORK_BUILD.md): a worm in the ground that hears every
landing. Stage 1 is the trial stage the owner played and approved the same day. The `map` rows are **O1…On, status OWN** (`LEVEL["own_design"]`).

| Level | Design | Spec | Tests |
|---|---|---|---|
| 046 | [proposal](BATCH_17_20_REWORK_PROPOSAL.md) §3 | **5 / 5, draft** | suites 18, 19, 27, 58_worm_s1 to s5 |

Engine: [TRAP_CATALOG.md](TRAP_CATALOG.md) (rework of 046–049).

## Overview

<!-- generated:begin overview -->
| Level | Name | Reference | Goal |
|---|---|---|---|
| 046 | Something Down There | none (our own design, Batch 17) | It hears you land. |

| Stage | Name | Tier | Par (s) | Deaths exp. | Bot clear (s) | Narrowest window (f) | R | A / O | Wrong routes |
|---|---|---|---|---|---|---|---|---|---|
| 046·1 | Bait | D4 | 20.0 | 6–12 | 14.27 | 14 | 0 | 1 | 1 |
| 046·2 | Free Ride | D4 | 16.0 | 6–12 | 3.90 | 18 | 0 | 2 | 3 |
| 046·3 | Two Mouths | D4 | 20.0 | 6–12 | 11.87 | 18 | 0 | 2 | 2 |
| 046·4 | Swallowed | D4 | 24.0 | 6–12 | 13.58 | 11 | 0 | 2 | 2 |
| 046·5 | The Floor Wakes | D4 | 30.0 | 12–20 | 13.45 | 13 | 0 | 2 | 2 |
<!-- generated:end overview -->

## Reference → ours (R/A mapping)

<!-- generated:begin mapping -->
#### 046·1 · Bait

Why harder: The door is the trap, the boulder is the key, and the real door is taken away from him when he reaches for it.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | the door stands on the tongue of something in the sand; it hears landings; the boulder makes it spit the real door out | Worm, @exit | OWN |

#### 046·2 · Free Ride

Why harder: What catches him is alive: no place on its back is good for long, and the bank he has reached is part of it.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | the pit is far too wide; whoever leaps is caught by the back of the worm: a ferry that dives when he stands still, runs when he walks to its head, bucks when he lands on it and turns round before the bank | Ferry | OWN |
| O2 | the far bank is its other end and swims back over the pit with him | Ferry, @exit | OWN |

#### 046·3 · Two Mouths

Why harder: The lesson of stage 1 (call it, then go round it) kills: the second one goes for the way round.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | two worms hear every landing: the second one goes where he runs to; called half-way between them they ram each other and their heads are the step to the ledge, until one is trodden on; every third time one hangs back | Pair | OWN |
| O2 | the door stands on the lair of the second one: bait while it is at home, a door while it is away or knocked out under the stone | Pair, @exit | OWN |

#### 046·4 · Swallowed

Why harder: Three stages long its mouth is death; now it is the only way on, from one side only.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | it eats the door; while he stands on a stone it waits beside him with its mouth open to the sky: from the side it kills, from above it is the way | Worm | OWN |
| O2 | its belly: every landing makes it gulp and the wall behind him comes nearer; the door is swallowed deeper just before he has it | Worm, @exit | OWN |

#### 046·5 · The Floor Wakes

Why harder: There is no sand and no worm to be seen, and every rule of the four stages before is in the floor.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | the whole floor is its back: a mouth opens before him, the block he stands on rises to the teeth, the one he lands on dives, it tilts to stairs | Floor | OWN |
| O2 | at the door it throws him off and turns round: the door is at the other end, too high for a jump, and only standing still lifts him there | Floor, @exit | OWN |
<!-- generated:end mapping -->

## Solutions and wrong routes

<!-- generated:begin routes -->
#### 046·1 · Bait

Solution: `dir r · to 300 · jump 22 · grounded · dir l · to 200 · dir 0 · wait 60 · dir r · to 868 · jump 22 · dir r · to 950 · dir 0 · grounded · wait 6 · grounded · wait 40 · dir r · grounded · to 1060 · dir 0 · wait 40 · dir l · wait 45 · grounded · jump 22 · dir l · to 670 · dir 0 · wait 50 · dir l · wait 46 · dir 0 · wait 48 · dir l · clear 500`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | Worm |

#### 046·2 · Free Ride

Solution: `dir r · to 300 · jump 23 · wait 16 · dir l · wait 18 · dir r · wait 18 · dir l · wait 18 · dir r · wait 13 · dir 0 · wait 3 · dir l · wait 2 · dir r · wait 19 · jump 23 · clear 300`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | – |
| leap and stand still on its back | Ferry |
| leap and run on over its head | Ferry |

#### 046·3 · Two Mouths

Solution: `dir r · wait 90 · dir l · wait 50 · dir 0 · wait 200 · dir r · to 850 · dir 0 · jump 23 · wait 4 · dir l · wait 28 · dir 0 · wait 35 · dir r · wait 2 · jump 23 · wait 20 · jump 23 · clear 300`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | Pair |
| step down and stand still | Pair |

#### 046·4 · Swallowed

Solution: `dir r · to 353 · dir l · wait 3 · dir 0 · wait 56 · dir r · to 590 · jump 23 · grounded · dir r · to 676 · dir 0 · wait 20 · dir l · to 658 · jump 23 · dir 0 · wait 45 · dir r · to 1650 · jump 23 · grounded · to 1935 · jump 23 · grounded · to 2350 · dir 0 · grounded · dir l · to 2090 · jump 23 · grounded · to 1800 · jump 23 · clear 400`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | Worm |
| back off, then run into the open mouth | Worm |

#### 046·5 · The Floor Wakes

Solution: `dir r · to 408 · dir 0 · wait 42 · dir r · to 735 · jump 23 · grounded · to 880 · jump 23 · grounded · to 1024 · jump 23 · dir l · wait 72 · dir 0 · wait 40 · dir l · to 238 · dir 0 · wait 100 · dir l · to 196 · jump 23 · to 125 · dir 0 · clear 300`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | Floor |
| stand still before the mouth | Floor |
<!-- generated:end routes -->

## Evidence (tests, device, validator)

<!-- generated:begin evidence -->
Test run: `tests/output/v46.json` · 2026-12-25T17:35:02 · Godot 4.7.2-stable (official) · 33 tests · 342 checks · 0 failed · 3 skipped · 81.9 s · scope filtered

Device replay: none found (`python3 tools/android/qa_app.py play A-B`).

Validator: 0 errors · 0 warnings · 2 info (report-only)

| Stage | Code | Severity | Message |
|---|---|---|---|
| l046_s02 | EXIT_UNREACHABLE | info | no static jump path to exit (1200.0, 528.0); dynamic: bot-verified (Ferry: suite 19 plays the solution) |
| l046_s03 | EXIT_UNREACHABLE | info | no static jump path to exit (1200.0, 432.0); dynamic: bot-verified (Pair: suite 19 plays the solution) |
<!-- generated:end evidence -->

## Feasibility probes (report only)

<!-- generated:begin feasibility -->
Report only (`tools/levels/feasibility_probe.gd`): after each step where Nib stands, *pause* = stop 2 s and finish the script, *run* = hold toward the exit. stuck = the scripted rest no longer clears (a timed-script desync or a softlock: a human checks which); blocked = alive at a wall (informational); bypass = a run-on clears while the skipped steps still held a jump / wait / aim.

| Stage | Probes | Pause: cleared / died / stuck | Run: died / blocked / cleared | Findings |
|---|---|---|---|---|

Not probed yet: 046
<!-- generated:end feasibility -->

## Decisions (hand-written)

- Tier D4 for all five: what the estimator gives (one new trap a stage, few jumps). It does not know surprise; the deaths of a human player are not measured yet.
- 046·1: trap and room as approved; only the bot's route is new (it calls the worm from far off, wider take-off windows).
- 046·3: a hop on the ledge knocks the second worm out, but only a hop that began there; coming up from the heads does not, or the bait would never bite.
- 046·4: his coming down the throat is no landing (the first gulp would have caught him at once). A place he cannot get back from (the sand behind the high stone) is no dead end: a landing calls the worm.
- 046·5: standing still lifts, landing dives: so the last block has to be walked onto, not jumped onto.

## Handoff (hand-written)

[HANDOFF_BATCH_17.md](HANDOFF_BATCH_17.md).
