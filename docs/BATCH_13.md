# Batch 13 · Level 043

One file per batch (Phase 4.2.1). Sections between `generated` markers are written by
`python3 tools/levels/batch_report.py <A-B> --doc docs/BATCH_13.md`: never edit them by hand. Edit the
spec (`tools/levels/batch*/lNNN.py`) or rerun the tests, then regenerate. `--check` fails when the
doc no longer matches the spec and the latest runs.

Rules live in one place and are linked, not repeated: [CLAUDE.md](../CLAUDE.md) (no cloud storage, git),
[LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md) (Reference-first, VTC, gates),
[templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

## Research notes (hand-written)

The reference was played by the **owner** on 2026-12-24 and recorded passively; cleared through the door, no stage with Skip.

| Level | Measured notes | Spec | Tests |
|---|---|---|---|
| 043 | [batch13_l43_measured.md](research/batch13_l43_measured.md) | **5 / 5, draft** | suites 18, 19, 27, 35, 54 |

Captures stay on the home Mac (`~/qaplay-runs/batch13/`), never in git or a cloud drive.

## Overview

<!-- generated:begin overview -->
| Level | Name | Reference | Goal |
|---|---|---|---|
| 043 | Soft Landing | reference L43 | Falling is easy. It only takes longer than you think. |

| Stage | Name | Tier | Par (s) | Deaths exp. | Bot clear (s) | Narrowest window (f) | R | A | Wrong routes |
|---|---|---|---|---|---|---|---|---|---|
| 043·1 | The Way Down | D7 | 23.0 | 12–25 | 17.02 | – | 7 | 4 | 7 |
| 043·2 | The Rhythm Section | D7 | 42.0 | 12–25 | 32.62 | – | 4 | 8 | 7 |
| 043·3 | The Hunter | D7 | 38.0 | 12–30 | 29.42 | – | 4 | 4 | 7 |
| 043·4 | The Zigzag | D7 | 22.0 | 15–30 | 16.73 | – | 5 | 6 | 8 |
| 043·5 | Second Thoughts | D7 | 36.0 | 20–45 | 27.67 | – | 8 | 8 | 8 |
<!-- generated:end overview -->

## Reference → ours (R/A mapping)

<!-- generated:begin mapping -->
#### 043·1 · The Way Down

Why harder: The reference lets every opening stand still once it has moved, and its springs only kill. Here an opening has to be called and caught, a ledge holds one landing, and the spring is the way to the door.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R43-1-1: a jump is 240 high; from the start block it ends at the top of the room (the reference: out of the picture, dead) | Top, Light | RETAINED |
| R2 | R43-1-2: below the neck the floor slides and the gap stands at the other end | Left, LeftTeeth | RETAINED |
| R3 | R43-1-3, -4: the floor is whole again above him, and 1.07 s later its underside has teeth | Lid, LidTeeth, Under, UnderLid | RETAINED |
| R4 | R43-1-5, -7: a spring under the gap throws him into those teeth, and then slides to the end where he goes down | SpringA | RETAINED |
| R5 | R43-1-6: a second one comes towards him over slab 3; the teeth of slab 2 hang over it | SpringB, TwoL, TwoR, Fringe | RETAINED |
| R6 | the shaft on the other side is a dead end | Claws | RETAINED |
| R7 | R43-1-9: the spring on the small block brings teeth out of the underside of slab 3, all but one place | Block, SpringC1, SpringC2, ThreeL, ThreeR | RETAINED |
| A1 | A43-1-1: the new gap wanders back as soon as he comes for it (Left, hold 0), and begins to shut for good 1.8 s later, slowly: he has to call it, not too early and not too late | @stage.solution | ADDED |
| A4 | A43-1-4: whatever he can stand on holds one landing: a step of the stairs has teeth after 0.5 s, slab 2 1.2 s after its ceiling, slab 3 after 2.8 s | TreadL1, TreadL2, TreadL3, TreadL4, TreadL5, TreadL6, TreadR1, TreadR2, TreadR3, TreadR4, TreadR5, TreadR6, TwoTeeth, TwoTeethL | ADDED |
| A2 | A43-1-2: slab 3 has no way down; the switch on the ledge opens one for 2.5 s, the ledge is good for one landing, and then all of slab 3 has teeth | Switch, OnlyOnce, Hatch, ThreeTeeth, ThreeTeethL, HatchTeeth | ADDED |
| A3 | A43-1-3: the door and its shelf leave when he comes, and stand 264 higher: only the spring that killed him in the reference brings him there, and its block holds once | Exit, Shelf, Shelf2 | ADDED |

#### 043·2 · The Rhythm Section

Why harder: In the reference the rows never change: who has seen one has seen them all, and the second lap is the first with bigger saws. Ours lets him learn the beat and breaks it once per row, each time in another way.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R43-2-1, -2: rows of saws that slide, every second one the other way; he sinks through them from a small block at the top | Row1, Row2, Row3, Row4, Light, Start, @terrain | RETAINED |
| R2 | R43-2-3: the door runs off to the other wall as he comes down to it, too fast to be caught | DoorLine, Exit | RETAINED |
| R3 | R43-2-4: in that moment all saws grow to twice their size | DoorLine, Row1, Row2, Row3 | RETAINED |
| R4 | R43-2-5: the room is a loop: out at the bottom, in at the top, the same life | Loop | RETAINED |
| A1 | A43-2-1: the second row turns round half a second before he is in it | Turn2, Row2 | ADDED |
| A2 | A43-2-2: two wide gaps in the third row, and a saw grows in each of them as he comes near | Fill3, Row3 | ADDED |
| A3 | A43-2-3: the fourth row does not wait for the door: it grows while he is between its saws | Grow4, Row4 | ADDED |
| A4 | A43-2-4: second lap: the first row stops for him and goes on, quicker, when he is in it | Stop1, Go1, Row1 | ADDED |
| A5 | A43-2-5: second lap: the second row keeps its direction this time until he is half through, and turns then | Turn2b, Row2 | ADDED |
| A6 | A43-2-6: second lap: the third row comes up to meet him and sinks along with him for a while | Rise3, Row3 | ADDED |
| A7 | A43-2-7: second lap: the fourth row, already passed, comes down after him and overtakes him | Chase4, Row4 | ADDED |
| A8 | A43-2-8: the door does not wait at the wall: it is one of a fifth row, saws on both sides, and turns round just before he is down | Turn5, Row5 | ADDED |

#### 043·3 · The Hunter

Why harder: In the reference the column is over in one go and its owner needed three lives. Ours lets the disc that stays behind go on: every shot asks for another distance, so no place in the room is good twice.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R43-3-0: he hardly weighs anything: he sinks slowly and steers in the air; the ledge he starts from is gone once the column comes | Light, Start, @terrain | RETAINED |
| R2 | R43-3-1, -2: at a certain height a column of discs comes out of the far wall, quicker than he is, and stops just in front of the near wall | Disc1, Disc2, Disc3, Disc4, Disc5 | RETAINED |
| R3 | R43-3-3, -4, -5: a ledge with a spring comes out of the wall under him, throws him over the column and goes back | Ledge, PadUp, Spring, PadDown | RETAINED |
| R4 | R43-3-6: the column follows him at his own speed as soon as he goes for the door, or after four seconds | Back | RETAINED |
| A1 | A43-3-1: another disc stays behind than the reference's: the hole is one lower, and he has to sink in front of the line until he is as low as it. Straight back is too high, waiting for the column too low | Back, Disc4 | ADDED |
| A2 | A43-3-2: the first door throws him out and goes: it stands again low at the other side, its block with it | Exit, Step1, Step2 | ADDED |
| A3 | A43-3-3: the disc that stayed behind becomes a hunter: at a wall it looks for his height, then it shoots straight across. In the time it takes he sinks out of its way, if he is far enough from it | Wake, Disc4 | ADDED |
| A4 | A43-3-4: from its second shot on there are two, one below the other: near them he is still too high, far from them already too low. The third shot is nearly three times as quick: now only far away is right | Twin | ADDED |

#### 043·4 · The Zigzag

Why harder: In the reference one held button per leg is enough: the bare side of the corridor carries him. Ours takes that side away, first with teeth, then by coming nearer, and asks for the way in the middle. The row of doors is a guess in the reference; here it is a question he can answer, because he sees the right door before the others are there and can follow it.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R43-4-1 and the measured fall: he falls at 429, steers at 450 and glides on for a quarter of a second; the corridor falls as fast as he does | Light, @terrain, @spawn | RETAINED |
| R2 | R43-4-2: every step that looks up carries teeth | StepL04, StepR04, StepL05, StepR05, StepL06, StepR06, StepL07, StepR07, StepL08, StepR08, StepL09, StepR09, StepL10, StepR10, StepL11, StepR11, StepL12, StepR12, StepR13, StepR14, StepR15, StepR16, StepR17, StepR18, StepR19, StepR20, StepR21, StepL25, StepL26, StepL27, StepL28, StepL29, StepL30, StepL31, StepL32, StepL33, StepL34, StepL35, StepL36, StepL37, StepL38, StepL39, StepL40, StepL41, StepL42, StepL43, StepL44, StepR48, StepR49, StepR50, StepR51, StepR52, StepR53, StepR54, StepR55, StepR56, StepR57, StepR58, StepR59, StepR60, StepR61, StepR62, StepR63, StepR64, StepR65, StepL74, StepR74, StepL76, StepL78, StepL80, StepL82, StepL84, StepL86, StepL88, StepL90 | RETAINED |
| R3 | R43-4-3: the island at the end of the third leg, a shaft on one side of it, a pocket with a toothed floor on the other | Island, Pocket, PocketTeeth | RETAINED |
| R4 | R43-4-4, -5, -7: one door stands there from the beginning, six more grow beside it; one is real, and it takes him in the air | Exit, Door1, Door2, Door3, Door4, Door5, Door6 | RETAINED |
| R5 | R43-4-6: the others are air, and so is the ground under the row | Ground | RETAINED |
| A1 | A43-4-1: the bare side of the corridor, the one to lean on, grows teeth on eight steps of the second leg | Bite1, Bite2, Bite3, Bite4, Bite5, Bite6, Bite7, Bite8 | ADDED |
| A2 | A43-4-2: at the island the two ways change parts in front of him: a toothed lid shuts the shaft, the floor of the pocket slides away | Lid, LidTeeth | ADDED |
| A3 | A43-4-3: the fourth leg falls twice as steep as the others, and while he is in it, it comes one cell nearer with teeth: neither side is left to lean on | Squeeze1, SqueezeTeeth1, Squeeze2, SqueezeTeeth2, Squeeze3, SqueezeTeeth3, Squeeze4, SqueezeTeeth4, Squeeze5, SqueezeTeeth5, Squeeze6, SqueezeTeeth6, Squeeze7, SqueezeTeeth7 | ADDED |
| A4 | A43-4-4: a floor at last, and the half he comes down on grows teeth | Welcome | ADDED |
| A5 | A43-4-5: the seven doors change places five times under his feet; then the floor opens and he has to know where the first one is | SlabL, SlabR | ADDED |
| A6 | A43-4-6: when he is nearly there the right door changes places once more, with its neighbour | Exit, Door6 | ADDED |

#### 043·5 · Second Thoughts

Why harder: In the reference he only ever goes up, the wall is always safe and the door at the top is the end. Here the wall bites, the door leaves, and he comes back through the same room with its teeth towards him and its holes in other places.

| ID | Reference logic / addition | Nodes | Status |
|---|---|---|---|
| R1 | R43-5-1: one button, or the edge of his block, and he rises, by himself and all the way | Light, Start, @spawn | RETAINED |
| R2 | R43-5-2: the picture goes on without him: whoever hangs under something for most of a second is left below it and dead | @stage.view_drive | RETAINED |
| R3 | R43-5-3: the straight way through the comb shuts when he is in it | LidL, LidR | RETAINED |
| R4 | R43-5-4: the shelves leave the middle open until he is near, then they change places: the sides are open | ShelfL, ShelfR | RETAINED |
| R5 | R43-5-6: the hole of the thick block steps aside, 72 pt (48 in the reference) | ThickL, ThickR | RETAINED |
| R6 | R43-5-7: the long slab grows after him and leaves only the far end open | Long | RETAINED |
| R7 | R43-5-8: the next slab shuts one end and opens a hole at the other | Swap | RETAINED |
| R8 | R43-5-9: a disc grows in front of the door that hangs at the top | Disc | RETAINED |
| A1 | A43-5-1: the walls beside the comb grow teeth: the reference's safe habit, hugging the wall, ends here; on the way back the wall beside the long slab does the same | BarbsL, BarbsR, BarbsE | ADDED |
| A2 | A43-5-2: a hand before the door gravity turns over, and the door lets go and falls past him to where he came from | Over, Exit | ADDED |
| A3 | A43-5-3: every slab has carried teeth on its back from the start; on the way up they were none of his business | CombTopL, CombTopR, ShelfTopL, ShelfTopR, ThickTopL, ThickTopR, LongTop, SwapTop, SwapEnd | ADDED |
| A4 | A43-5-4: on the way back every opening is somewhere else: the slabs move once more when he comes from above, the shelves back out of the middle, and the sides of the comb are shut | ShelvesBack, ThickBack, LongBack, SwapBack, SideL, SideR, SideTopL, SideTopR | ADDED |
| A5 | A43-5-5: a row of saws that never stops, to be passed upwards and once more downwards (a quotation of stage 2) | Belt1, Belt2, Belt3, Belt4, Belt5 | ADDED |
| A6 | A43-5-6: who has learned to keep still in the middle on the way down meets the disc again, over the mouth of the comb | Disc2 | ADDED |
| A7 | A43-5-7: over the door gravity changes its mind once more, the way back up is shut, and the way out is a pocket of the comb, the place of his very first death: there a switch has come out | Again, ShutL, ShutR, Switch, Down | ADDED |
| A8 | A43-5-8: the switch also brings teeth out of the floor and out of his old block: the door has to be sailed into, under the block | FloorL, FloorR, BlockL, BlockR | ADDED |
<!-- generated:end mapping -->

## Solutions and wrong routes

<!-- generated:begin routes -->
#### 043·1 · The Way Down

Solution: `glide 470 · down -579 · to 396 · glide 640 · down -379 · glide 1170 · down -109 · glide 660 · grounded 300 · glide 312 · down 336 · to 1050 · glide 846 · launched · dir r · wait 7 · dir 0 · wait 40 · glide 1222 · clear 600`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| run right | TreadR3 |
| the way of the reference: to the new gap and down | Left |
| call it back too early | Lid |
| straight on down | SpringA, Under |
| rest on the ledge | OnlyOnce |
| straight to the door | Exit |
| hold right from the spring | ThreeR |

#### 043·2 · The Rhythm Section

Solution: `wait 30 · glide 116 · down -738 · glide 236 · down -489 · glide 363 · down -243 · glide 543 · down -134 · glide 1076 · down 87 · glide 1016 · down 130 · glide 940 · up -1000 · down -752 · glide 1008 · down -715 · glide 1090 · down -642 · glide 753 · down -536 · glide 693 · down -485 · glide 753 · down -433 · glide 880 · down -321 · glide 956 · down -262 · glide 1030 · down -208 · glide 1106 · down 9 · glide 1030 · down 41 · glide 956 · down 88 · glide 896 · down 132 · glide 820 · down 264 · glide 588 · down 350 · glide 528 · clear 900`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| the reference's way: pick a gap, hang still, trust the row | Turn2 |
| through the wide gap | Fill3 |
| close beside a saw of the fourth row | Grow4 |
| under the first row while it stands | Go1 |
| along with the second row as before | Turn2b |
| wait for the third row where it was | Rise3 |
| through the last row and take a rest | Chase4 |

#### 043·3 · The Hunter

Solution: `glide 800 · down 144 · wait 12 · dir r · wait 140 · launched · up 8 · glide 900 · down 72 · dir l · wait 260 · dir 0 · wait 180 · glide 560 · down 320 · glide 300 · down 472 · dir r · clear 400`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| straight back over the column, as in the reference | Spring, Back |
| stay in the middle when the column comes | Disc4 |
| wait until the column moves by itself | Back |
| off to the new door at once | Exit, Wake |
| hug the left wall | Exit, Wake |
| wait for the two at the far wall | Twin |
| rest in the middle, where two shots went past | Twin |

#### 043·4 · The Zigzag

Solution: `to 617 · dir 0 · down -4000 · dir l · down -3450 · dir r · down -2420 · dir l · down -1110 · dir r · wait 12 · dir 0 · wait 20 · dir r · wait 6 · dir 0 · wait 20 · dir r · wait 6 · dir 0 · wait 20 · dir r · wait 6 · dir 0 · wait 20 · dir r · wait 6 · dir 0 · wait 20 · dir r · wait 6 · dir 0 · wait 20 · dir r · wait 6 · dir 0 · wait 20 · dir r · wait 6 · dir 0 · grounded 300 · down 372 · dir l · clear 300`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| the first direction, held | – |
| lean on the bare side | Bite1 |
| the shaft beside the island, the way of the reference | Lid |
| hold on through the fourth leg | Squeeze1 |
| straight down onto the floor | Welcome |
| the last door, the real one in the reference | SlabL |
| the place where the first door stood | SlabL |
| the right door, as it was before its last step | Exit |

#### 043·5 · Second Thoughts

Solution: `glide 1194 · up 70 · glide 1062 · up -290 · glide 588 · up -915 · glide 120 · up -1300 · glide 270 · up -1530 · glide 432 · up -1790 · glide 900 · down -1700 · glide 1100 · down -1215 · glide 624 · down -300 · glide 700 · down -10 · glide 680 · down 400 · glide 1032 · up 200 · wait 30 · glide 760 · down 565 · glide 648 · clear 200`

| Wrong route (must die, suite 19) | Traps that must fire |
|---|---|
| let go of the block and wait | LidL |
| hug the wall beside the comb | BarbsR |
| keep to the open middle | ShelfL |
| the way that clears the reference: round the disc and in at the door | Disc, Over |
| back through the hole he came by | SwapBack |
| straight down the middle | Disc2 |
| wait for it to turn again | Again |
| hold left to the door | Down, BlockR |
<!-- generated:end routes -->

## Evidence (tests, device, validator)

<!-- generated:begin evidence -->
Test run: `tests/output/scope_batch.json` · 2026-12-24T22:01:54 · Godot 4.7.2-stable (official) · 952 tests · 34335 checks · 0 failed · 1 skipped · 281.6 s · scope batch

Device replay (state-based, `qa_app.py play`): 5/5 stages cleared first try, 0 time stretch, avg FPS 58.5–59.8 (device_play_43-45.json, device_play_43_s1.json)

Validator: 0 errors · 0 warnings · 1 info (report-only)

| Stage | Code | Severity | Message |
|---|---|---|---|
| l043_s04 | EXIT_UNREACHABLE | info | no static jump path to exit (600.0, 576.0); dynamic: bot-verified (Light: suite 19 plays the solution) |
<!-- generated:end evidence -->

## Feasibility probes (report only)

<!-- generated:begin feasibility -->
Report only (`tools/levels/feasibility_probe.gd`): after each step where Nib stands, *pause* = stop 2 s and finish the script, *run* = hold toward the exit. stuck = the scripted rest no longer clears (a timed-script desync or a softlock: a human checks which); blocked = alive at a wall (informational); bypass = a run-on clears while the skipped steps still held a jump / wait / aim.

| Stage | Probes | Pause: cleared / died / stuck | Run: died / blocked / cleared | Findings |
|---|---|---|---|---|

Not probed yet: 043
<!-- generated:end feasibility -->

## Decisions (hand-written)

No design gate from Level 033 on (owner, 2026-12-23). The choices made without asking are in [HANDOFF_BATCH_13.md](HANDOFF_BATCH_13.md) and in the "decisions" of each stage.

## Handoff (hand-written)

[HANDOFF_BATCH_13.md](HANDOFF_BATCH_13.md).
