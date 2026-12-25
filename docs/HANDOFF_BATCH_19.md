# Batch 19 handoff: Level 048 "Seeing Things" (draft, our own design, built in one go)

## State 2026-12-25 (read this first)

- **048 "Seeing Things": 5 / 5 stages.** Our own design (the reference game ends at its Level 46): proposed in
  [batch17_l048_design.md](research/batch17_l048_design.md), approved by the owner on 2026-12-25 with the other three Batch 17 levels
  ([BATCH_17_DESIGN_GATE_REPORT.md](BATCH_17_DESIGN_GATE_REPORT.md)), built the same day without a further stop.
- Design rule from the owner's remark on Level 44: nothing to learn by heart, at least two ways at an important place. Here every lie follows one of three public
  rules (FAR 48, NEAR 96, SLIDE 288 → 96) and the water of the oasis shows the truth of every piece.
- Checks: see the evidence section of [BATCH_19.md](BATCH_19.md) (suites 18, 19, 27 for the level; suite 60; the full regression at the end of this handoff).
- **Not on the OPPO yet**, nobody has played it by hand. All numbers are bot play at fixed 60 fps.
- Built in a worktree of `feat/world-02-batch-07`; merged by the coordinator with Batch 17, 18 and 20. Push and merge to `main` only on the owner's word.

## What the level asks

What he sees depends on how far away he is. Goal text: "Everything here is real. As long as you keep your distance."

| Stage | Tier | What is there, and when | The two ways |
|---|---|---|---|
| 048·1 Keep Your Distance | D5 | FAR pieces: a wall he walks into (it goes), a floor lie on his own side of a pit (goes 48 before the edge, harmless), the same lie across the next pit (goes as he leaves the floor) | over each pit: the long jump from the real edge, or two rungs up and along a slab (the second slab's far half is a lie too: jump down from its real edge) |
| 048·2 Look Closer | D6 | NEAR pieces: teeth that show 96 ahead, stones over an impossible-looking gap seen from the edge, one FAR piece at the natural landing after three NEAR stones, NEAR teeth at the landing | the stones, or the slab from two rungs at the floor's start (its FAR part leaves a 48 hole) |
| 048·3 Still Waters | D6 | the oasis: the pool reflects every solid as it really is; a painted slab, a painted shore lip, an unseen stone; the water kills 24 pt under | the stones (the water's account), or the slabs over the first half, down onto the third stone |
| 048·4 Door to Door | D7 | the pit is drawn 96 pt left of where it is (SLIDE); the door in plain view goes within 48 and never kills; the real door is on the shelf, seen only within 96; a FAR tooth row beside a real one; NEAR teeth where the pit seemed to be | up the rungs and over the two tooth rows, or the trip to the false door and back |
| 048·5 The Far Shore | D7 | every kind at once over the water: FAR slab, stone, teeth and door; NEAR stone, teeth and door; a SLIDE stone; painted and unseen pieces; the pool tells the truth of each | the stones (read the water) or the slabs (two joins down onto the stones) |

O rules, solutions and wrong routes: [BATCH_19.md](BATCH_19.md).

## For the owner's hand play: the places to feel first

| Stage | What to judge | If it is wrong |
|---|---|---|
| 048·1 | whether the one-frame vanish of the far floor across pit 2 reads as "it was never there" and not as a glitch; the first lie (the wall) as the harmless lesson | `hysteresis`, the FAR `radius` (48) in `traps/mirage.gd`; a 0.1 s fade is the owner's question 2 |
| 048·2 | whether a walker sees the stone over the gap in time (it shows 24 pt before the edge) and whether the teeth at the far landing (16 frames after it) are fair on touch | the NEAR `radius` (96) or the place of `T2` (1152) |
| 048·3 | whether the reflection is read as the truth, and seen at all on the phone (half-strength teal in the water); the first gap: nobody sees the unseen stone, everybody lands on it from the stair | `alpha`, `tint`, `water` of `mirage_pool`; `U1` |
| 048·4 | whether "the door goes when you come" is funny or mean, and whether the pit's sliding picture is seen as a lie (it slides over 192 pt of his walk) | `far` / `near` of the SLIDE; the owner's question 3 (a door that kills instead) |
| 048·5 | 20–40 deaths meant as the spike: whether a runner dies seven times before he reads the water; the FAR stone's jump that the unseen stone catches (a discovery) | widths of the stones in the spec; `S2` |
| all | the look: a FAR piece is the terrain itself until it goes; a NEAR piece appears joined to the terrain; the SLIDE picture is its own block while it slides (a seam against the floor is possible) | the owner's look check on the OPPO before play, as with the switches |

## Choices made without asking

- The proposal's own answers to its five questions (the owner approved the proposal without answering them).
- 048·1 is D5 (the proposal said D6): one trap kind and three jumps; the estimator and the 6-frame floor agree.
- Slabs hang at y 432 (one-screen rooms) or 312 (the oasis, 120 over the stones) and are reached by two one-way rungs or a two-step stair, not by solid steps and
  slabs 48 over the floor: a slab 48 over a floor is exactly where a jumping Nib's head goes, and a solid step closes the floor.
- The stones of the oasis that are both a landing and a take-off are 72 pt wide; the design's ninth stone of 048·5 is left out and the eighth meets the quay.
  With 48 pt stones every landing fell on the next stone's far edge and the bot's take-off window closed below 5 frames.
- 048·4 has one ladder of rungs (at the shelf's left end); the design's second ladder at the right end would have put a rung over the hop at the teeth.
- The rooms keep the wall columns 0–48 and 1248–1296 of every World 03 room; doors moved inward where the design put them in the wall.
- The pool draws itself once per life (nothing in a stage changes what it reflects); its water is `#6FCBE4`, the reflection `#1E6F8A` at 50 %.

## Engine added (all off by default, [catalogue](TRAP_CATALOG.md))

- New traps `mirage` (FAR / NEAR / SLIDE, looks TERRAIN / SLAB / TEETH, `door`), `mirage_pool`.
- `ExitDoor.set_mirage_hidden(on)`: a door that is not there (not drawn, takes nobody) while a mirage says so.
- Bot commands `shown NAME`, `gone NAME` (also in `build_batch01.py`). Suite 60 (s1 to s5): the three kinds on a fixture (radii, hysteresis, one frame, no piece
  ever solid inside Nib, the door, the reset), and on every stage the second way, the joins, and that the door is reached from every standing place.
- Nothing in `player/player.gd`, `core/stage/stage.gd` or the validator changed: the pieces give the static estimate their true rects (`solid_rects`) and
  `dynamic_reach()`.

## Still to do

1. The coordinator: merge, the full regression, the OPPO bot run (the look of the three kinds and of the pool on the phone), the Pencil cards.
2. The owner's hand play (table above).
3. Merge to `main` on the owner's word.

Cards: `design/review/batch10/l048` (pictures, the folder number comes from the level number); the Pencil cards of Batch 17 go to a new board of
`design/level-devil-030-060.pen` with the other three levels (the coordinator).

## Regression (2026-12-25, on the final files, in the worktree of Level 048 alone)

`python3 -I tools/qa_scope.py batch`: **982 pass, 0 fail, 1 skip** (`13_soak`), 0 timeout, 0 not run; the spec check is clean for 47 levels. Suite 60: 31 pass, 0 fail.
The merge with Level 046, 047 and 049 needs its own full regression.
