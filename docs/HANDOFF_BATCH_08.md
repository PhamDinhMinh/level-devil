# Batch 08 handoff: Level 033, 034, 035, 036 (drafts, built in one go)

## State 2026-12-23, night (read this first)

- **All four levels are built, 5 / 5 stages each, as drafts.** The owner played the reference (L33 to L36), Claude recorded, measured, designed and built without a stop at the design gate (owner's order of 2026-12-23).
- **Full regression with all four: 715 pass, 0 fail, 1 skip** (one process per suite, suite 19 in level groups). Validator over 36 levels: 0 errors, 0 warnings. Specs of 001–036 clean (`build_batch01.py 1-36 --check`).
- **On the OPPO (QA app, 2026-12-23, 23:50): bot run 20 / 20 stages with 0 deaths, 57.8–59.7 fps on average, no errors.** A second run with pictures was stopped by the owner after a few stages.
- **Switches (owner, same night):** the bumps of 033·2 (32 × 20, solid) and 033·5 (48 × 18, solid) did not have the shared look; both are now the one switch, 24 × 12, named `Switch`. All other switches of 033–036 were right already.
  After it: suites 18, 19 (Level 033), 27, 35 and 43 pass, validator 0 errors; the full regression above is from before this change. On the OPPO the bot has cleared the fixed 033–036 (2026-12-24, 20 / 20, 0 deaths).
- **Nobody has played them by hand.** The numbers in the table below are bot play at fixed 60 fps.
- Branch `feat/world-02-batch-07`, local commit only. Push and merge on the owner's word. World 02 stays unreleased.
- Work of the evening ran under two Claude accounts on the home Mac: the first hit its usage limit at 23:00 with eleven agents running, the second finished their work. Nothing is left open in the first session; do not let it go on.

## What each level asks

| Level | Idea | Research |
|---|---|---|
| 033 No Way Back | A button is forbidden and kills when pressed; being pushed the same way does nothing | [L33](research/batch08_l33_measured.md) |
| 034 Bed of Thorns | Which thorns carry him and which kill, and thorns that move | [L34](research/batch08_l34_measured.md) |
| 035 Pushing Luck | Blocks do not kill, they push him to what does | [L35](research/batch08_l35_measured.md) |
| 036 Carried Away | What carries him does not wait for him | [L36](research/batch08_l36_measured.md) |

R and A rules, solutions and wrong routes per stage: [BATCH_08.md](BATCH_08.md).

## For the owner's hand play: the places to feel first

| Stage | What to judge | If it is wrong |
|---|---|---|
| 033·4 | the last jump over the teeth while the block pushes him | spec, 033·4 |
| 033·5 | after the one jump he stands still for about 16 s (reference 12.6) | shorten the second saw (A2) or the door's pause (A1) |
| 034·1 | nothing marks the deadly floor, as in the reference; the hopping block can be beaten with one jump | spec, 034·1 |
| 034·2 | the hole that opens twice: 11 frames right behind the closing edge let a quick player through | A2 of the spec |
| 034·3 | teeth in the tunnel come 0.8 s after he has landed | `trigger_delay` of `TunnelTeeth` |
| 034·5 | the first jump is 6 frames wide, the project's minimum | place of `Front` |
| 035·1 | leaving the near ledge too early kills in the returning ground | spec, 035·1 |
| 035·2 | the turn of the blocks in the jump over gap 2, and the retreat at the door | spec, 035·2 |
| 035·3 | speed of the wall after the button, 100 pt/s (owner's hand play, 2026-12-24: 110 too fast, 90 a bit easy) | `S3_FAST` |
| 035·4 | reserve against the ceiling, about 1.2 s | `S4_LAST` |
| 035·5 | the jump over the first teeth, 6.9 frames | place of the parked block |
| 036·1 | whoever leaves the last block a few frames early is squeezed at the door's floor | spec, 036·1 |
| 036·3 | whether the dip of the last tile reads as "wait" and the end can be judged by the distance to the door | the 5 pt dip, `S3_WARN` |
| 036·4 | a death at the ledge costs about 21 s; the progress strip lies over the pillars | speed of the lift |
| 036·5 | the middle pillar comes up under a walker in 0.15 s: read only afterwards; long stage (25 s) | A1 of the spec |

## Choices made without asking

- Rooms are mirrored and have their own distances; two additions per stage as a rule.
- 034·4: rows of two teeth (48 pt, the width of the reference rows); three of ours would leave 4 frames for a jump.
- 035·2: the turn comes in the jump over gap 2 and the door block stands 0.5 s (measured 0.1): both closed a way round a trap.
- 035·5: the running block comes after 1.0 s instead of 1.49: with the reference's value whoever simply ran on had passed the trap.
- 036·3: nothing shows that a tile is about to fall (the tremble was taken out on 2026-12-24, see the hand play below); only the last tile dips once for nothing.
- 036·5: pillars wait 15 pt deep (12 showed as a missing speck in the floor), and the floor teeth are 12 pt like those of the pillars. Both found by suite 27 while merging.

## Engine added (all off by default, [catalogue](TRAP_CATALOG.md))

New traps `hollow_ground`, `cursed_ground`. Options: `first_input` (`kills`, `free_presses`, `start_with` / `stop_with`, `fresh_only`), `saw_blade` (`harmless`, `push_at`), `moving_exit.hop_after`,
`hidden_platform.appear_with`, `hidden_spikes.overhang`, `spike_runner` (`loop_from`, `cycle`, `at`, `quiet`, `cut_signal`), `moving_block` (`pace_with`, `loop_until`, `push_gap`, `by`, `solid_inset`, `carrier`, `leave`, `quiver`).
Suites 43 to 46. Suite 27 now knows teeth on hollow ground, on a block, on the door, and rows that only show their tips.

## Still to do

1. OPPO: look at the stages in motion; the run with pictures was stopped (a few in `~/qaplay-runs/batch08_bot_20261223/`).
2. The owner's hand play (table above).
3. Feasibility probe: run, no softlock. Its two "stuck" points (034·2 after `to 388`, 036·4 after `to 264`) are the bot jumping straight up after the pause; with the direction held both clear, after any wait.
4. Cards: done 2026-12-24. Pencil board 76 (`sGQT5`; level frames 033 `zTjIW`, 034 `mdNxP`, 035 `Ha5Oe`, 036 `L96Ycz`) in `design/level-devil-030-060.pen`, and as pictures in `design/review/`.
   A whole level goes in with one `execute`: `var DEST_ID='<level frame>';eval(ReadAsset('specs/lNNN.pencil.js'));` ("duplicate node id": run it again).
5. Push, and merge to `main`, on the owner's word.

Captures of the reference: `~/qaplay-runs/batch08/`, home Mac only, never in git.

## Owner's hand play (2026-12-24, evening, OPPO, home Mac)

- 033·1 to 034·2: played on in order up to 034·3; no remarks so far.
- 034·3: "oke", but they asked for the bot to clear it for them: the design stays, it may be too hard for the hand.
- 034·4 to 035·2: played on; no remarks.
- 035·3: "a little slower at the end, I cannot get through": the wall after the button 110 → 90 pt/s. Cleared by hand at 90, then "a bit easy now" (taken to mean this stage): 100 pt/s.
- 035·4 to 036·2: played on; no remarks.
- 036·3: "when it is about to fall it shows a white line between the blocks and gives the falling part away": the tremble (`quiver`, ±2 pt) is out of the stage, times unchanged. No other stage used it; the step key is still in `moving_block.gd`.
- 036·4, 036·5: played on; no remarks. 037 too; at 038 they asked for the bot, then stopped (22:01). Level 038 was not cleared on the phone in that session.
- **Not on the phone yet:** 035·3 at 100 pt/s and 036·3 without the tremble. `adb install` over Wi-Fi hung at 21:59; the phone still has the build of 21:43 (035·3 at 90 pt/s, 036·3 with the tremble). To do: `qa_app.py build`, `install`, compare the md5 of the APK, `play 35 3`, `play 36 3`, then `open 38 1`.
