# Batch 12 handoff: Level 042 (draft, built in one go)

## State 2026-12-24 (read this first)

- **042 "Good Company": 5 / 5 stages.** The owner played the reference, Claude recorded, measured, designed and built without a stop at the design gate.
- **Regression: 815 pass, 0 fail, 1 skip** (the long session of suite 13, skipped by default). Validator: 42 levels, 202 stages, 0 errors, 0 warnings.** `build_batch01.py 1-42 --check` clean. Details: section "Evidence" of [BATCH_12.md](BATCH_12.md).
- **On the OPPO (QA app, 2026-12-24): bot run of 042, 5 / 5 stages with 0 deaths, 58.6–59.7 fps on average.** The six save files were unchanged by the install. Pictures of 042·1 and 042·5: `~/qaplay-runs/batch12_bot_20261224/` (office Mac only).**
- **Nobody has played it by hand.** All numbers are bot play at fixed 60 fps.
- Branch `feat/world-02-batch-07`, pushed on 2026-12-24 on the owner's word (accepted for now, hand play to come). Merge to `main` only on the owner's word.

## What the level asks

A small block with two eyes walks through the room ([measured](research/batch12_l42_measured.md)). For four stages it is harmless and he cannot do without it. In the fifth it looks the same and kills.

| Stage | What the small one is | What is ours (harder) |
|---|---|---|
| 042·1 After You | a step, and somebody who presses buttons | the pocket gets teeth after 1.3 s; teeth before the door when he jumps over the second one |
| 042·2 Slowly, Slowly | a clock: it walks to the button that ends everything | teeth at the foot of the steps; the last gate falls again and again |
| 042·3 Mind Your Head | a row of stepping stones on a slab that runs away | one of the row is hollow; the row turns round before the door |
| 042·4 They Grow Up So Fast | a lift that grows with every button; at the sixth it is Nib who grows | teeth on the ledge of the fifth button; a gap that only a big Nib can walk over |
| 042·5 Not That One | it kills; the second one copies his jumps | the second one turns round and hunts him; the plank rises while he is on it |

R and A rules, solutions and wrong routes: [BATCH_12.md](BATCH_12.md).

## For the owner's hand play: the places to feel first

| Stage | What to judge | If it is wrong |
|---|---|---|
| 042·1 | the jump off its head in the shaft (it clears the step by 6 pt, as in the reference); the wait before the door | `One`, `DoorTeeth` (`up_time` 1.1) |
| 042·2 | pushing the small one back once is enough; the bot has 0.7 s to spare at the end. The last gate: about 0.4 s to go through | `pace_speeds` of `Clock`, `wait` of `Gate3` |
| 042·3 | the jump over the hollow one: about 6 frames to take off | `S3_GRID`, `S3_HOLLOW` |
| 042·4 | the longest stage, 32 s for a clean run, and the race at its end has 0.5 s to spare | `grow_time` of `Growing` (7.03 for × 5.4) |
| 042·5 | the jump over the second one, only right of x 1001; the plank: 3.9 s of way, 4.9 s of time | `copy_until`, last step of `Plank` |
| all | the look of the small one: our own drawing, in the colours of the ground | `Walker.WalkerArt` |

## Choices made without asking

- Difficulty D7. The expected deaths come from the owner's own play of the reference (5, 6, 5, 16, 36 deaths).
- 042·3: the row stands 92 apart, not 96: on 96 the jump over the hollow one would be too narrow.
- 042·4: the door is at x 96 instead of 72, because he is up to 80 pt wide when he gets there. The teeth reach him 4.4 s after the last button (reference 3.85 s).
- 042·5: the plank stops 54 above the floor (reference 66), because our jump is 60.
- UNKNOWN in the reference, seen in one life only: why the second one in S1 starts to run (we use his place) and why the last one in S5 turns round (we use his first hop under the plank).
- The rest is in the "decisions" of each stage.

## Engine added (all off by default, [catalogue](TRAP_CATALOG.md))

- New trap `walker`. `lap_line.band`, `hidden_platform.back_with`, a `body_dome` without a dome. Suite 53.
- Bot command `see NAME X r|l`: wait until a walker comes past x. New tag `companion`.
- Validator: `CEILING_REACH` is only a note in a stage with a walker and a bot solution, because the static model does not know its head.
- Tools: `trace_solution --walkers=1`, `tools/research/rowseg.py`, walkers on the cards.

## Still to do

1. The owner's hand play (table above), together with 031·3–5, 032 and 033–041.
2. Merge to `main` on the owner's word.
3. Next was reference Level 43: done on 2026-12-24, see [HANDOFF_BATCH_13.md](HANDOFF_BATCH_13.md).

Cards: Pencil board 80 (`UM09G`, level frame `FSsz7`) in `design/level-devil-030-060.pen`, and as pictures in `design/review/batch09/l042` (the folder number comes from the level number).
Captures of the reference: `~/qaplay-runs/batch12/`, office Mac only, never in git.
