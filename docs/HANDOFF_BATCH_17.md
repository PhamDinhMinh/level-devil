# Batch 17 handoff: Level 046 "Sinking Feeling" (our own design, draft, built in one go)

## State 2026-12-25 (read this first)

- **046 "Sinking Feeling": 5 / 5 stages, our own design** (the reference game ends with its Level 46, which is now our Level 050). The owner
  approved the proposal [batch17_l046_design.md](research/batch17_l046_design.md) on 2026-12-25 and the level was built the same day without a
  stop at the design gate (owner's rule from Level 033). Design gate report of the four Batch 17 levels: [BATCH_17_DESIGN_GATE_REPORT.md](BATCH_17_DESIGN_GATE_REPORT.md).
- Spec `tools/levels/batch17/l046.py` (map rows **O1…On, status OWN**: there is no reference to keep); scenes `scenes/stages/l046/`; QA data
  `qa/levels/l046.json`; cards `design/specs/l046.*`, pictures `design/review/batch10/l046/`; tests suite 58; this document and [BATCH_17.md](BATCH_17.md).
- **Nobody has played it by hand.** Every number is bot play at fixed 60 fps on the Mac; nothing has been on the OPPO yet (the coordinator
  installs and runs the device).
- Built in a git worktree branch off `feat/world-02-batch-07` (commit 0581f0f); merged by the coordinator.

## What the level asks

Sand is a new material of the ground. Whatever stands still in it goes under (36 pt/s), walking slows it (12 pt/s), a jump gets him out as long
as he is no deeper than 24, and what the sand hides (its depth, a bottom, teeth, a hole, a door, a post) is never shown until the sand is gone.
Every piece of sand has one look. Goal text: "Whatever stands still here goes under. Doors included."

| Stage | The room | The lesson, and what is mean about it |
|---|---|---|
| 046·1 Don't Just Stand There | three beds of sand and a sand shelf, a tooth ceiling at the end | the first bed has a bottom (stuck, alive), the second is too long to walk, the shelf over it lets a stander through, the third has teeth at the depth of a stand and a ceiling that kills the hopper |
| 046·2 Go With the Flow | two rivers of sand, a shelf, a door on a post | the river that carries him toward the door turns against him 0.25 s after his first landing; the second runs against him under a ceiling; the door stands on a post the sand hides and sinks once he walks out of the ceiling |
| 046·3 Hourglass | a basin that drains on its clock, a post and a door in it, a spout, a high road of sand blocks | the door comes out of the sand at 3 s, the teeth at the bottom at 5.4 s; the right rim is a lie by a second; the second way is up the left and across a sand ledge |
| 046·4 Lie Low | a sand layer as the floor of a low corridor, teeth above, a broom of saws, the lower room in plain sight | sinking is the shelter: the only cover from the broom is to go through the floor over one of three safe landings |
| 046·5 Hourglass, Turned | a trough that drains through a neck under a spout into the chamber below, which fills and lifts him | everything is on the clock: the stream buries a stander in a third of a second, the sand shuts the door at 7.0 s; the dry way is a second hole, and a hopper under the plain part of the roof can ride the sand up to the ledge |

Rules, solutions, wrong routes and the evidence: [BATCH_17.md](BATCH_17.md).

## For the owner's hand play: the places to feel first

| Stage | What to judge | If it is wrong |
|---|---|---|
| 046·1 | whether "walk, do not stand" is learnt in the first bed and "hop" under the shelf (six bump hops in the solution, each within half a second of the landing); whether the notch in the tooth ceiling invites a hop (it is bait: a hop there is too short to leave the bed) | `BedA` cap, the shelf's thickness, `sink_still` |
| 046·2 | whether the river's turn is read from the grain; the bump hops against the flows (each nets 63–66 pt); the door: walk out of the ceiling and jump at once (it is 24 out for 1.35 s) | `flow_delay`, `door_sink`, the position of `Line` |
| 046·3 | whether the sand is seen to drain and the post to come up; whether the high road (a rung, two blocks, a ledge) is found; the first basin hop under the first block bumps | `level_rate`, `start_delay` of the spout, the blocks' places |
| 046·4 | whether "stand still to sink" is found while the broom comes (200 pt/s from the far end); whether the lower room reads as three safe landings and the rest teeth | `patrol_speed`, the islands' places |
| 046·5 | whether the neck is taken (fast, into the stream) or the far hole (hops across the trough); whether the ledge at 480 is read as the way out; whether the time is enough (the door shuts at 7.0 s, the bot clears at about 6 s) | `level_rate` of both beds, `out_min` of `Ledge`, the ledge's height |
| all | whether the sand look reads as sand on the phone (ochre on the mint terrain, the peach sky); whether the grain drift of a flow is seen; whether Nib sinking 36 pt in a second is seen and the sand closing over him is read as "buried" | `SAND` / `GRAIN` colours in `traps/sand_bed.gd`, the mask |

## Choices made without asking (the proposal's open questions, and what the build changed)

- The proposal's own answers were taken: one honest sand look flush with the stone; burial after 1.0 s of standing; the right rim of 046·3 stays
  impossible; no turning switch in 046·5; sand drawn with its own two colours (ochre and a darker grain) until the World 03 art pass.
- **The sand's rule of the edge** (new): pushing against a face whose top is at the surface lifts him out; a face that stands higher than the surface
  holds him and he sinks (R46-0-6). A bed's stone bottom stays where it is while the surface drains. Stone under a risen surface carries him at its
  own height and he is buried there at 36.
- **046·1:** the two steps up to the shelf are a dashed rung (96 wide) and the shelf's own edge, so the naive runner is not stopped by a step; the
  notch in the tooth ceiling is bait (a 48 notch cannot be hopped through with any travel).
- **046·2:** the start floor stands 48 above the river and the shelf begins 48 beyond its edge (the naive runner must be able to run into the river);
  the second river runs at 150; the post drops 12 and the door (at 1140) sinks 10 pt/s on a still last river (24 out for 1.35 s after the line, a
  9-frame window; the proposal's 36 / 24 / 60 / 180 left no door to land on, and a drifting door made the landing a 4-frame window).
- **046·3:** the second way is a rung over the rim's end, two sand-topped blocks (30 thick, bottom at 30, 24 pt gaps) and a sand ledge at 288 over
  the basin, not blocks hanging 48 over the rim (those stood in the way of every hop in the basin). The post is 72 wide and the door is entered from
  the post only (its picture is 30 wide): until 4.0 s the post is under the surface and he wades onto it. The teeth tips stand 15 above the bottom.
- **046·4:** the broom runs at 200 pt/s from 1080 the moment he has control (300 with a head start left no time to sink); the islands stand at
  384–432 and 720–768 so that no stretch between resets is longer than the 366 pt a walker holds; the tooth row before the door is 48 wide (a
  96 row cannot be jumped: the whole body must clear it). The third landing (the stone by the door) is in the room but the broom's return makes
  it a race nobody wins.
- **046·5:** the trough drains at 16 pt/s (empty at 3 s; 24 emptied it before anyone could reach the neck with sand in it); both holes are 96 wide
  (Nib runs over 48); the ledge stands at 480 in a niche under the floor (at 528 the sand reached it at 4.8 s and the naive runner waded onto it and
  into the door); the sand rises on to the roof and shuts the door at 7.0 s, so the stage cannot be waited out (with the sand stopping at 474 it
  could: found and closed on 2026-12-25). Under the plain right part of the roof there is a slow third way, onto the ledge at about 6.5 s.
- Tiers: 046·1 and ·2 D6, 046·3–·5 D7, as proposed. The estimator (suite 19) lands at D5–D6 for all five (the sand reads what he does, the spout is
  a threat of its own, 046·1 and ·4 carry `low_ceiling`).

## Engine added (all off by default, [catalogue](TRAP_CATALOG.md))

- New traps `sand_bed`, `spout`, `sand_door` (`traps/`). Player hooks `set_sand`, `sand_depth`, `sand_run`, `sand_jump`, `sand_falls`
  (`player/player.gd`, one block before `die`; the run speed line multiplies by `sand_run`, the jump gate reads `sand_jump`). Nothing changes in a
  stage without a bed.
- Bot words `sunk N`, `level NAME Y`, `through` (`core/validation/solution_bot.gd`, `tools/levels/build_batch01.py` `_syntax`).
- Catalogue entries at the end of `TrapCatalog.TRAPS`; `sand_bed.reads_him()` for the estimator; `spout.can_hurt()` true.
- `tools/levels/trace_solution.gd`: `--sand=1` prints every bed (surface, is he in it, how deep, floor on) per line.
- Suite 58: `test_58_batch17_sand.gd` (14 tests on fixtures: every rule of R46-0) and `test_58_batch17_stages.gd` (14 tests on the stages: the second
  ways, determinism, the lies, the clocks, no softlock).

## Known risks

- The look on the phone (ochre sand on the Sunset Mint kit) has not been seen by anybody yet: a World 03 art pass may change the colours; the
  rule R46-0-1 (one look, flush, no edge line) must survive it.
- Performance: a bed redraws only while its surface moves, its flow runs or Nib is in it; the spout's column every frame while it pours. To be
  measured on the OPPO as always.
- Suite 19 measures the narrowest take-off windows at `to X | hop/jump` only; the hop chains inside the beds (land, hop within 0.5 s) are not
  windows in its sense. The real reaction windows of this level are the 0.5 s after each landing (30 frames) and the 11 frames of a landing in a stream.

## Still to do

1. The coordinator: merge, full regression on the main branch, bot run on the OPPO (QA app), Pencil cards into a new frame of
   `design/level-devil-030-060.pen` from `design/specs/l046.pencil.js`.
2. The owner's hand play (table above), and his word on the sand look.

## After the merge (2026-12-25, the coordinator)

- Level 046 to 049 and 050 were merged together; the full regression over 50 levels was green (1065 pass, 0 fail, 1 skip) before the fix below.
- **Fixed, picture only:** in 046·1 the first bed was painted 30 deep, the last 45 and the middle one 240, so the eye could tell which had a bottom. That broke
  R46-0-1. All three are now painted down to the edge of the room (`look_to` of `sand_bed`). In 046·3 the floor line under the basin showed a break where the post stands; the sand now covers it.
  The cards drew the teeth over the sand; the game never did.
- **For the hand play:** in 046·5 the second hole can be seen from the lower chamber from the first frame. That follows from the approved geometry and was left as it is.
