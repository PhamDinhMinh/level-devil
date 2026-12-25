# Batch 18 · Level 047 "Nice Weather" (our own design, rework)

One file per batch (Phase 4.2.1). Sections between `generated` markers are written by
`python3 tools/levels/batch_report.py 47 --doc docs/BATCH_18.md`: never edit them by hand. Edit the
spec (`tools/levels/batch*/lNNN.py`) or rerun the tests, then regenerate. `--check` fails when the
doc no longer matches the spec and the latest runs.

Rules live in one place and are linked, not repeated: [CLAUDE.md](../CLAUDE.md) (no cloud storage, git),
[LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md) (Reference-first, VTC, gates),
[templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

## Research notes (hand-written)

There is no reference. The first version of this level ("Dust Devil": wind and a wall of dust, [research/batch17_l047_design.md](research/batch17_l047_design.md)) was built and played by the
owner on 2026-12-25 and not accepted: "no surprise at all, too easy". This is the rework: [BATCH_17_20_REWORK_PROPOSAL.md](BATCH_17_20_REWORK_PROPOSAL.md) §4 and
[BATCH_17_20_REWORK_BUILD.md](BATCH_17_20_REWORK_BUILD.md) §3. For 46 levels the sun, the clouds and the hills were only painted; here the picture wakes up and answers what he does.
047·1 is the trial stage the owner approved by hand; 047·2 to ·5 have not been played by hand.

Traps: `falling_sun`, `cloud_ride`, `day_clock`, `scene_change`, `sun_door` ([TRAP_CATALOG.md](TRAP_CATALOG.md)). Suites 18, 19, 22, 27, 59.

## Overview

<!-- generated:begin overview -->
| Level | Name | Reference | Goal |
|---|---|---|---|
| 047 | Nice Weather | our own design (Batch 18) | What a lovely picture. |

| Stage | Name | Tier | Par (s) | Deaths exp. | Bot clear (s) | Narrowest window (f) | R | A / O | Wrong routes |
|---|---|---|---|---|---|---|---|---|---|
| 047·1 | Nice Weather | D5 | 16.0 | 6–12 | – | – | 0 | 1 | 1 |
| 047·2 | Cloud Nine | D5 | 20.0 | 6–12 | – | – | 0 | 3 | 1 |
| 047·3 | Sundown | D6 | 20.0 | 6–12 | – | – | 0 | 3 | 1 |
| 047·4 | Change of Scenery | D6 | 20.0 | 8–14 | – | – | 0 | 3 | 1 |
| 047·5 | Catch the Sun | D7 | 35.0 | 12–20 | – | – | 0 | 3 | 1 |
<!-- generated:end overview -->

## Reference → ours (R/A mapping)

<!-- generated:begin mapping -->
#### 047·1 · Nice Weather

Why harder: The one thing in the picture nobody has ever looked at falls on him, and everything it does afterwards answers where he stands.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | the sun of the picture falls, hops at him, rolls after him, burns the bridge, sets in the pit and rises before the door | Sun | OWN |

#### 047·2 · Cloud Nine

Why harder: What saves him goes away, what he leaves behind hunts him, and what hunts him is the only key to the wall.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | the clouds of the picture hold him; each rains itself away 0.8 s after he has landed on it and forms again 2 s later; the one cloud that does not drift is only painted | Clouds, PitTeeth | OWN |
| O2 | the first cloud he leaves grows dark, comes after him and strikes where he stands still; its lightning breaks the wall before the door | Clouds | OWN |
| O3 | a cloud under the door takes it up as he comes near and carries it past him, back over the pit, where it swings to the bank and away | Clouds, @exit | OWN |

#### 047·3 · Sundown

Why harder: Every step he takes changes the room he is walking through, and at the door the rule he has just learnt turns round.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | right is later, left is earlier, and pushing against a wall counts too: the sun goes down under his feet on the bridge, which is there by day only | Day, PitTeeth | OWN |
| O2 | by night stars stand over the pit, teeth are awake (one row at the foot of the stone he waits at), and only then there is a door | Day, @exit | OWN |
| O3 | one step from the door the sun jumps up again and from now on goes the other way: left is later | Day, @terrain | OWN |

#### 047·4 · Change of Scenery

Why harder: Whatever he does to save himself, a jump, changes what he is going to land on.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | half-way the floor turns to paint and the painted hills are ground; they run at him like waves, with teeth in their troughs | Scene | OWN |
| O2 | his first jump makes the floor ground again, with a hole in it; from then on every jump of his changes the two over | Scene | OWN |
| O3 | the door turns to paint before him; the real one rides away on the hills | Scene, @exit | OWN |

#### 047·5 · Catch the Sun

Why harder: There is nothing to walk to. He has to be hunted by the door, and to know everything the four stages before have told him.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| O1 | the sun goes along over him, burns the bridge under him and comes down when he stops or turns round, the answer of the first stage | Sun, PitTeeth | OWN |
| O2 | the door is in the sun; in the pit it sticks and shows it, and sets as he comes near: night, teeth, and it comes up in front of him | Sun, @exit | OWN |
| O3 | the second time it is tired: called down and led into the pit it stays there a while, or the clouds carry him up to it | Sun, Clouds | OWN |
<!-- generated:end mapping -->

## Solutions and wrong routes

<!-- generated:begin routes -->
#### 047·1 · Nice Weather

Solution: `dir r · to 302 · dir l · to 296 · dir 0 · wait 28 · dir r · to 915 · dir 0 · grounded · wait 330 · dir r · jump 22 · grounded · to 996 · dir 0 · wait 90 · dir r · clear 400`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | Sun |

#### 047·2 · Cloud Nine

Solution: `dir r · wait 40 · jump 1 · wait 43 · jump 1 · wait 18 · dir 0 · wait 4 · dir r · wait 17 · dir 0 · wait 28 · dir r · jump 1 · wait 46 · jump 1 · dir 0 · wait 33 · dir r · wait 6 · jump 1 · wait 56 · dir 0 · wait 56 · dir l · wait 15 · dir 0 · wait 9 · dir r · wait 24 · dir l · wait 28 · dir 0 · wait 56 · dir r · wait 9 · dir l · wait 1 · dir r · wait 1 · dir l · wait 1 · dir r · wait 1 · dir l · wait 1 · dir r · wait 1 · dir l · wait 1 · dir r · wait 1 · dir l · wait 1 · dir r · wait 1 · dir l · wait 1 · dir r · wait 1 · dir l · wait 1 · dir r · wait 1 · dir l · wait 1 · dir r · wait 1 · dir l · wait 1 · dir r · wait 1 · dir l · wait 1 · dir r · wait 1 · dir l · wait 1 · dir r · wait 1 · dir l · wait 6 · dir 0 · wait 43 · dir r · wait 9 · dir l · wait 1 · dir r · wait 1 · dir l · wait 1 · dir r · wait 1 · dir l · wait 1 · dir r · wait 1 · dir l · wait 1 · dir r · wait 1 · dir l · wait 1 · dir r · wait 1 · dir l · wait 1 · dir r · wait 1 · dir l · wait 1 · dir r · wait 1 · dir l · wait 1 · dir r · wait 1 · dir l · wait 1 · dir r · wait 1 · dir l · wait 1 · dir r · wait 1 · dir l · wait 1 · dir r · wait 1 · dir l · wait 11 · jump 1 · wait 28 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | – |

#### 047·3 · Sundown

Solution: `dir l · wait 84 · dir r · wait 80 · jump 1 · wait 137 · jump 1 · wait 26 · jump 1 · wait 39 · dir l · wait 58 · jump 1 · wait 12 · dir r · wait 32 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | Day |

#### 047·4 · Change of Scenery

Solution: `dir r · wait 71 · jump 1 · wait 69 · jump 1 · wait 47 · jump 1 · wait 47 · dir l · jump 1 · wait 27 · dir 0 · jump 1 · wait 24 · dir l · wait 12 · dir 0 · jump 1 · wait 22 · dir l · wait 12 · dir 0 · jump 1 · wait 22 · dir l · wait 11 · dir 0 · jump 1 · wait 22 · dir l · wait 11 · dir 0 · jump 1 · wait 22 · dir l · wait 11 · dir 0 · jump 1 · wait 22 · dir l · wait 12 · dir 0 · jump 1 · wait 22 · dir l · wait 11 · dir 0 · jump 1 · wait 22 · dir l · wait 6 · dir r · wait 21 · dir 0 · jump 1 · wait 32 · dir r · jump 1 · wait 54 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | Scene |

#### 047·5 · Catch the Sun

Solution: `dir r · wait 113 · jump 1 · wait 78 · dir 0 · wait 18 · dir r · wait 35 · dir l · wait 3 · dir r · wait 1 · dir l · wait 80 · jump 1 · wait 51 · dir 0 · wait 10 · dir r · wait 8 · dir 0 · wait 173 · dir l · wait 6 · dir 0 · wait 73 · dir r · wait 4 · dir 0 · wait 152 · dir l · wait 18 · dir 0 · wait 90 · dir l · wait 55 · jump 1 · wait 11 · dir 0 · wait 8 · dir r · wait 8 · jump 1 · wait 19 · dir l · wait 7 · jump 1 · wait 19 · dir r · wait 5 · jump 1 · wait 24 · jump 1 · wait 22 · jump 1 · wait 27 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| hold right | Sun |
<!-- generated:end routes -->

## Evidence (tests, device, validator)

<!-- generated:begin evidence -->
Test run: none found (run `python3 tools/qa_scope.py batch`).

Device replay: none found (`python3 tools/android/qa_app.py play A-B`).

Validator: 0 errors · 0 warnings · 1 info (report-only)

| Stage | Code | Severity | Message |
|---|---|---|---|
| l047_s05 | EXIT_UNREACHABLE | info | no static jump path to exit (453.6, 136.0); dynamic: bot-verified (Clouds, Sun: suite 19 plays the solution) |
<!-- generated:end evidence -->

## Feasibility probes (report only)

<!-- generated:begin feasibility -->
Report only (`tools/levels/feasibility_probe.gd`): after each step where Nib stands, *pause* = stop 2 s and finish the script, *run* = hold toward the exit. stuck = the scripted rest no longer clears (a timed-script desync or a softlock: a human checks which); blocked = alive at a wall (informational); bypass = a run-on clears while the skipped steps still held a jump / wait / aim.

| Stage | Probes | Pause: cleared / died / stuck | Run: died / blocked / cleared | Findings |
|---|---|---|---|---|

Not probed yet: 047
<!-- generated:end feasibility -->

## Decisions (hand-written)

<!-- Owner decisions and their dates; design reasoning the spec "decisions" lines do not carry. -->

## Handoff (hand-written)

<!-- Branch, last commit, what is next, what waits for the owner (Cmd+S, gates). -->

The rework was approved on 2026-12-25 with the four trial stages ("à vậy oke tôi duyệt 4 màn này"). Choices made while building are in each stage's "decisions". Handoff: [HANDOFF_BATCH_18.md](HANDOFF_BATCH_18.md).
