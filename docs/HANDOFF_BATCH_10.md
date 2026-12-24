# Batch 10 handoff: Level 039 and 040 (drafts, built in one go)

## State 2026-12-24 (read this first)

- **039 "Every Two Seconds": 5 / 5 stages. 040 "All Together Now": 5 / 5 stages.** The owner played the reference, Claude recorded, measured, designed and built without a stop at the design gate.
- **Regression: 784 pass, 0 fail, 1 skip** (the long session of suite 13, skipped by default). Validator: 40 levels, 192 stages, 0 errors, 0 warnings. `build_batch01.py 1-40 --check` clean. Details: section "Evidence" of [BATCH_10.md](BATCH_10.md).
- **On the OPPO (QA app, 2026-12-24): bot run of 039 and 040, 10 / 10 stages with 0 deaths, 58.6–59.7 fps on average.** The six save files were unchanged by the install. Pictures: `~/qaplay-runs/batch10_bot_20261224/` (office Mac only).
- **Nobody has played them by hand.** All numbers are bot play at fixed 60 fps.
- Branch `feat/world-02-batch-07`. Push and merge to `main` only on the owner's word. World 02 stays unreleased.

## What each level asks

| Level | Idea | Research |
|---|---|---|
| 039 Every Two Seconds | Gravity turns over by the clock, whatever he does | [L39](research/batch10_l39_measured.md) |
| 040 All Together Now | Several Nibs on one set of buttons: one dies = all die, one in the door is enough | [L40](research/batch10_l40_measured.md) |

R and A rules, solutions and wrong routes: [BATCH_10.md](BATCH_10.md).

## For the owner's hand play: the places to feel first

| Stage | What to judge | If it is wrong |
|---|---|---|
| 039·4 | the clock gets quicker (1.7 s) once the door has run: from the floor he only just comes up to the platform | `Gear` of the spec |
| 039·5 | the far steps give way half a second after he has landed | the steps `L288` to `L432` |
| 040·1 | one jump for two: the first Nib over the teeth, the fourth over the block; 8 frames | place of `TeethE` |
| 040·2 | the wheel after the pit has got wider: about a sixth of a second in reserve at one hop a second | `boost_speed` of `Wheel` |
| 040·3 | the one to be seen walks against the buttons, from the first step | nothing: it is the reference |
| 040·4 | the jump onto the first pillar with all six at once: 8 frames (on a pillar as narrow as the reference's: 3) | width of the first pillar |
| 040·4 | the narrowest jump of the level is here, 6 frames; about 31 s for a clean run, and a death starts all of it again | – |
| 040·5 | 4.0 s from the switch to the teeth in the third shaft | delay of `Late` |

## Choices made without asking

- 040·2: the door stands 36 pt further than in the reference, at the wall. From its old place a run after the third hop reached the door before the fourth Nib had fallen: a way round the last hop.
- 040·3: the two blocks beside the door are flush with it at rest (the reference shows a gap of 3 to 5 pt). The three "stuck" lines of the feasibility probe are the clock of these blocks: who rests 2 s is locked out, as in the reference, and then dies by the slow saws.
- 040·4: the slow saw looks out of the wall by a quarter from the start, as measured. Who falls into the shaft dies at y 620.
- 040·1: the block rises 1.3 s after the saws (reference 1.4).
- The rest is in the "decisions" of each stage.

## Engine added (all off by default, [catalogue](TRAP_CATALOG.md))

- `control_rule` pull (`beat_pull`): gravity by the clock. Suite 50.
- New trap `echo_nib`; `Stage.nibs()`; `ExitDoor.visitor`; `Player.halt()`; `moving_block` pushes and carries every Nib; `moving_block.in_front` (a painted wall over the Nibs). Suite 51. Bot command `who NAME`.
- Found on the cards and fixed: a block with `solid = false` was still solid in the very first frame of a stage and pushed the Nibs hidden in it out of their place (17 pt sideways in 040·1, 9 pt down in 040·2). It is now open from the start; the test failed with the old code.

## Still to do

1. The owner's hand play (table above), together with 031·3–5, 032 and 033–038.
2. Merge to `main` on the owner's word.

Cards: Pencil board 78 (`LbWxq`; level frames 039 `TTXfc`, 040 `m9MwY`) in `design/level-devil-030-060.pen`, and as pictures in `design/review/batch08/l039`, `l040` (the folder number comes from the level number).
The Pencil card of 039·4 shows a short mint line inside the platform (view 2): an invisible helper block, on the card only, not in the game.
Captures of the reference: `~/qaplay-runs/batch10/`, office Mac only, never in git. The last piece holds only the map: **nothing of Level 41 has been recorded yet.**
