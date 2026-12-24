# Batch 12 · Level 042

One file per batch (Phase 4.2.1). Sections between `generated` markers are written by
`python3 tools/levels/batch_report.py <A-B> --doc docs/BATCH_12.md`: never edit them by hand. Edit the
spec (`tools/levels/batch*/lNNN.py`) or rerun the tests, then regenerate. `--check` fails when the
doc no longer matches the spec and the latest runs.

Rules live in one place and are linked, not repeated: [CLAUDE.md](../CLAUDE.md) (no cloud storage, git),
[LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md) (Reference-first, VTC, gates),
[templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

## Research notes (hand-written)

The reference was played by the **owner** on 2026-12-24 and recorded passively; cleared through the door, no stage with Skip.

| Level | Measured notes | Spec | Tests |
|---|---|---|---|
| 042 | [batch12_l42_measured.md](research/batch12_l42_measured.md) | **5 / 5, draft** | suites 18, 19, 27, 35, 53 |

Captures stay on the home Mac (`~/qaplay-runs/batch12/`), never in git or a cloud drive.

## Overview

<!-- generated:begin overview -->
| Level | Name | Reference | Goal |
|---|---|---|---|
| 042 | Good Company | reference L42 | Somebody small is coming along. He means no harm. |

| Stage | Name | Tier | Par (s) | Deaths exp. | Bot clear (s) | Narrowest window (f) | R | A | Wrong routes |
|---|---|---|---|---|---|---|---|---|---|
| 042·1 | After You | D7 | 22.0 | 8–20 | 15.30 | 8 | 6 | 2 | 5 |
| 042·2 | Slowly, Slowly | D7 | 20.0 | 8–20 | 15.88 | 8 | 6 | 2 | 4 |
| 042·3 | Mind Your Head | D7 | 8.0 | 8–25 | 6.17 | 7 | 4 | 2 | 4 |
| 042·4 | They Grow Up So Fast | D7 | 40.0 | 15–35 | 31.87 | 8 | 6 | 2 | 5 |
| 042·5 | Not That One | D7 | 35.0 | 20–45 | 23.88 | 9 | 7 | 2 | 7 |
<!-- generated:end overview -->

## Reference → ours (R/A mapping)

<!-- generated:begin mapping -->
#### 042·1 · After You

Why harder: In the reference the pocket is a safe place and nothing happens any more once the second one is past. Ours gives him a second in the pocket and one more thing to wait for before the door.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R42-1-1, -2: the small one sets off with his first step. The step up is 96, a jump is 60: only from its head, and only in the shaft | Go, One | RETAINED |
| R2 | R42-1-3: it begins to run when he has got past the middle of the corridor above it | Run1 | RETAINED |
| R3 | R42-1-4, -5: whoever presses the lower button, both floors grow teeth for good. Now he has to be in the pocket | Low, MidTeeth, LowTeeth | RETAINED |
| R4 | R42-1-6, -7: a second one drops out of its niche and starts to run as soon as he comes near | Hatch, Two, Run2 | RETAINED |
| R5 | R42-1-8, -9: it wants the upper button, and that takes the floor away from both ends | High, SlabL, SlabMid, SlabR | RETAINED |
| R6 | R42-1-10: the door | Exit | RETAINED |
| A1 | A42-1-1: the pocket saves him for a second only, then it has teeth too | PocketTeeth | ADDED |
| A2 | A42-1-2: who jumps over the second one near the door finds teeth before the door for a second: wait, then go | DoorTeeth | ADDED |

#### 042·2 · Slowly, Slowly

Why harder: In the reference the way from the hidden button to the door is safe. Ours puts teeth where he would land and gives the last gate a will of its own.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R42-2-1, -5, -6: the small one sets off when he leaves his place. It can be pushed back and jumped over | Clock | RETAINED |
| R2 | R42-2-2, -3, -4, -7: a button opens a gate, brings two more steps after 0.94 s, and makes the small one quicker | First, Second, Gate1, Gate2, Step5, Step6, Step7, Step8 | RETAINED |
| R3 | R42-2-9: the third button is false | Third | RETAINED |
| R4 | R42-2-10, -11, -12: the button at the end, his foot or the small one's: the floor goes and a wall comes | End, Floor, Wall | RETAINED |
| R5 | R42-2-8, -13: the real third button comes out down in the gateway when he looks over the top ledge; it opens the last gate and stops the small one | Real, Stop, Gate3 | RETAINED |
| R6 | The door behind the gates | Exit | RETAINED |
| A1 | A42-2-1: with the real button teeth come out at the foot of the steps: he has to land beyond them and jump back in | FootTeeth | ADDED |
| A2 | A42-2-2: the last gate falls again a quarter of a second after it is up, and goes on so: under it only when it has just opened | Gate3 | ADDED |

#### 042·3 · Mind Your Head

Why harder: In the reference every head carries and the row never changes its mind. Ours has one that does not, and turns round when he counts on it.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R42-3-1, -3: a whole row of small ones, 92 apart, sets off when he leaves the ledge | Start, W1, W2, W3, W4, W5, W6, W7, W8, W9, W11, W12, W13, W14, W15, W16, W17 | RETAINED |
| R2 | R42-3-2: half-way they are twice as quick | Fast | RETAINED |
| R3 | R42-3-4, -5, -6: his first step on the slab, and half a second later it runs away under him | Slab | RETAINED |
| R4 | R42-3-12: the door ledge is only reached from a head | Exit | RETAINED |
| A1 | A42-3-1: one of the row is hollow: he falls through it | W10 | ADDED |
| A2 | A42-3-2: before the door the whole row turns round while he is in the air: the next head is not where it was going to be | Home | ADDED |

#### 042·4 · They Grow Up So Fast

Why harder: In the reference every ledge is a place to wait and the last corridor is only a matter of time. Ours takes one of the ledges away and tempts him to jump where he must not.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R42-4-1, -2, -3, -4: the small one goes to and fro and carries him | Go, Lift | RETAINED |
| R2 | R42-4-5, -6: every button makes it one size bigger and brings the step to the next ledge out; the last step goes back | Nub1, Nub2, Nub3, Nub4, Nub5, Nub6, Out1, Out2, Out3, Out4, Out5, Out6 | RETAINED |
| R3 | R42-4-7: a second after the first button the floor is all teeth | FloorTeeth | RETAINED |
| R4 | R42-4-8, -10: at the last button it is he who grows, and does not stop | Growing | RETAINED |
| R5 | R42-4-9: the ceiling goes up and shows its teeth | Ceiling, CeilingTeeth, Bar | RETAINED |
| R6 | R42-4-11: the door takes him in, big as he is | Exit | RETAINED |
| A1 | A42-4-1: a second after the fifth button that ledge has teeth: press it only when the big one is near | LedgeTeeth | ADDED |
| A2 | A42-4-2: a gap opens before him in the last corridor. He is so big that he can walk over it; who jumps meets the ceiling | Edge, Gap | ADDED |

#### 042·5 · Not That One

Why harder: In the reference the second one is done with once he is over it, and the plank is a safe road. Ours follows him down, and gives the road a clock.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R42-5-1, -2, -4: the small one comes towards him, and here it kills | Start1, Upper | RETAINED |
| R2 | R42-5-3: no room to jump, until he knocks the ceiling away with his head | Lid | RETAINED |
| R3 | R42-5-5, -6, -7: the second one copies every jump of his, up to a line near the end of the floor | Middle | RETAINED |
| R4 | R42-5-8, -9: on the lowest floor one walks away from the door, one comes from behind, and a plank sinks out of the ceiling | Lower, Late, Plank | RETAINED |
| R5 | R42-5-10: a hop under the plank, and the one behind him turns and runs | Knock | RETAINED |
| R6 | R42-5-11, -12: the walls they come out of are only painted, and outside he is lost | CoverA, CoverB, CoverC | RETAINED |
| R7 | the door on the lowest floor | Exit | RETAINED |
| A1 | A42-5-1: the second one turns round behind him and hunts him down the shaft | Past | ADDED |
| A2 | A42-5-2: the plank rises again as soon as he stands on it: no waiting up there | Plank | ADDED |
<!-- generated:end mapping -->

## Solutions and wrong routes

<!-- generated:begin routes -->
#### 042·1 · After You

Solution: `to 118 · dir 0 · wait 10 · jump 12 · grounded · dir r · jump 14 · to 1128 · jump 14 · to 1180 · dir l · wait 4 · jump 14 · to 355 · dir 0 · jump 14 · grounded · wait 60 · dir l · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| run to the right and press the button himself | LowTeeth |
| wait in the middle corridor | MidTeeth |
| rest in the pocket | PocketTeeth |
| jump over the second one and run for the door | DoorTeeth |
| let the second one go by too early | SlabL |

#### 042·2 · Slowly, Slowly

Solution: `wait 5 · jump 14 · grounded · jump 14 · grounded · jump 14 · grounded · jump 14 · grounded · to 230 · to 500 · grounded · to 835 · jump 14 · to 975 · dir l · wait 2 · grounded · to 463 · dir 0 · jump 14 · grounded · jump 14 · grounded · jump 14 · grounded · jump 14 · grounded · jump 14 · grounded · jump 14 · grounded · to 230 · to 463 · dir 0 · wait 20 · jump 14 · grounded · jump 14 · grounded · to 500 · dir 0 · grounded · dir l · jump 14 · to 408 · dir 0 · wait 25 · dir l · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| up and up, never mind the small one | Floor, Wall |
| the third button | Third |
| down and straight back to the gates | FootTeeth |
| too long under the last gate | Gate3 |

#### 042·3 · Mind Your Head

Solution: `to 1060 · jump 14 · aim 956 · dir l · jump 14 · aim 890 · dir l · jump 14 · aim 832 · dir l · jump 14 · aim 775 · dir l · jump 14 · aim 715 · dir l · jump 14 · grounded · wait 4 · jump 14 · grounded · to 469 · dir 0 · wait 85 · dir l · jump 14 · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| down onto the slab and run | Slab |
| jump on as if the row went on | Home, Slab |
| onto the hollow one | W10 |
| rest on a head | Slab |

#### 042·4 · They Grow Up So Fast

Solution: `to 720 · jump 14 · grounded · dir 0 · see Lift 470 l · dir l · jump 14 · grounded · to 372 · to 418 · dir 0 · see Lift 500 r · dir r · jump 14 · aim 540 · dir 0 · see Lift 765 r · to 828 · dir 0 · jump 14 · grounded · jump 14 · dir r · grounded · to 922 · to 880 · dir 0 · see Lift 745 l · to 780 · grounded · dir 0 · see Lift 535 l · to 462 · dir 0 · jump 14 · grounded · dir l · jump 14 · to 374 · to 420 · dir 0 · see Lift 550 r · to 460 · grounded · dir 0 · see Lift 740 r · to 836 · dir 0 · jump 14 · grounded · jump 14 · dir r · grounded · to 922 · to 880 · dir 0 · see Lift 640 r · see Lift 730 l · dir l · wait 25 · grounded · dir 0 · see Lift 620 l · to 462 · dir 0 · jump 14 · grounded · dir l · jump 14 · to 374 · to 500 · grounded · dir 0 · see Lift 640 r · to 834 · dir 0 · jump 14 · grounded · dir r · jump 14 · grounded · to 922 · to 470 · jump 14 · grounded · jump 14 · dir l · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| down to the floor after the first button | FloorTeeth |
| rest beside the fifth button | LedgeTeeth |
| jump over the gap | Gap |
| too late off the last ledge | Growing |
| stop in the last corridor | Growing |

#### 042·5 · Not That One

Solution: `to 540 · jump 6 · to 690 · jump 14 · grounded · to 1165 · dir 0 · grounded · dir r · wait 6 · dir 0 · wait 326 · to 1125 · jump 14 · grounded · to 125 · dir 0 · grounded · to 420 · dir 0 · wait 70 · jump 4 · to 124 · dir 0 · wait 3 · jump 4 · dir r · wait 14 · grounded · to 1118 · dir 0 · grounded · dir r · clear`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| run into the first one | Upper |
| jump when the first one is there | Upper |
| jump over the second one too early | Middle |
| out through the painted wall | Middle |
| take a rest at the foot of the shaft | Past |
| wait for the one from behind | Late |
| wait on the plank | Plank |
<!-- generated:end routes -->

## Evidence (tests, device, validator)

<!-- generated:begin evidence -->
Test run: `tests/output/scope_batch.json` · 2026-12-24T15:49:15 · Godot 4.7.2-stable (official) · 816 tests · 30599 checks · 0 failed · 1 skipped · 269.1 s · scope batch

Device replay (state-based, `qa_app.py play`): 5/5 stages cleared first try, 0 time stretch, avg FPS 58.6–59.8 (device_play_42.json)

Validator: 0 errors · 0 warnings · 2 info (report-only)

| Stage | Code | Severity | Message |
|---|---|---|---|
| l042_s01 | CEILING_REACH | info | with ceilings no jump path reaches exit (264.0, 288.0) (head bonk; dynamic pieces ignored) → bot / Design Gate check |
| l042_s04 | EXIT_UNREACHABLE | info | no static jump path to exit (96.0, 144.0); dynamic: bot-verified (Lift, Out1, Out2, Out3, Out4, Out5, Out6: suite 19 plays the solution) |
<!-- generated:end evidence -->

## Feasibility probes (report only)

<!-- generated:begin feasibility -->
Report only (`tools/levels/feasibility_probe.gd`): after each step where Nib stands, *pause* = stop 2 s and finish the script, *run* = hold toward the exit. stuck = the scripted rest no longer clears (a timed-script desync or a softlock: a human checks which); blocked = alive at a wall (informational); bypass = a run-on clears while the skipped steps still held a jump / wait / aim.

| Stage | Probes | Pause: cleared / died / stuck | Run: died / blocked / cleared | Findings |
|---|---|---|---|---|
| 042·1 | 4 | 3 / 1 / 0 | 3 / 1 / 0 | – |
| 042·2 | 23 | 1 / 22 / 0 | 11 / 12 / 0 | – |
| 042·3 | 5 | 1 / 4 / 0 | 5 / 0 / 0 | – |
| 042·4 | 30 | 11 / 16 / 3 | 13 / 17 / 0 | pause-stuck after step 0 'to 720', 80 'grounded', 81 'to 922' |
| 042·5 | 10 | 4 / 6 / 0 | 10 / 0 / 0 | – |
<!-- generated:end feasibility -->

## Decisions (hand-written)

No design gate from Level 033 on (owner, 2026-12-23). The choices made without asking are in [HANDOFF_BATCH_12.md](HANDOFF_BATCH_12.md) and in the "decisions" of each stage.

## Handoff (hand-written)

[HANDOFF_BATCH_12.md](HANDOFF_BATCH_12.md).
