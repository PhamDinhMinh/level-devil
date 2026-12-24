# Batch 09 handoff: Level 037 and 038 (drafts, built in one go)

## State 2026-12-24 (read this first)

- **Morning, office Mac: the flags of 038 are gone (owner: "too easy with them").** A death anywhere starts the level from the beginning. With it the false door of part E moved 12 pt (below). Full regression after it: 767 pass, 0 fail, 1 skip;
  specs of 001–038 clean; feasibility probe of 038: no way round a trap, no softlock (the one "stuck", `to 4144`, is the bot letting go of Right; it clears after any wait). The cards of 038 are redrawn.
  **On the OPPO since 2026-12-24, 18:29** (built on the home Mac, all levels up to 042): bot run of 038 without flags 1 / 1, 0 deaths, 59.0 fps. The numbers below this line are from the version with flags.
- **037 "Uphill From Here": 5 / 5 stages. 038 "All at Once": one long stage in five parts, 4512 wide.** The owner played the reference, Claude recorded, measured, designed and built without a stop at the design gate.
- **Regression: 766 pass, 0 fail, 1 skip** (the long session of suite 13, skipped by default), 767 tests in 85 separate runs, 28145 checks. Validator: 38 levels, 182 stages, 0 errors, 0 warnings. `build_batch01.py 1-38 --check` clean.
  The last edit (one bookkeeping line in `block_visual.gd` for polygon pieces, `shown`) came after the full run; the 23 runs it can touch were repeated after it.
- **On the OPPO (QA app, 2026-12-24, the committed code): bot run of 033–038, 26 / 26 stages with 0 deaths, 57.4–59.7 fps on average** (037: 59.2–59.6, 038: 59.5). The six save files were unchanged by the install.
  Pictures of 037 and 038 in motion: `~/qaplay-runs/batch09_bot_20261224/after_fix/` (home Mac only).
- **Nobody has played them by hand.** The numbers in the table below are bot play at fixed 60 fps.
- Branch `feat/world-02-batch-07`, pushed on the owner's word (2026-12-24). Merge to `main` on the owner's word. World 02 stays unreleased.

## What each level asks

| Level | Idea | Research |
|---|---|---|
| 037 Uphill From Here | Slopes. What rolls comes down them, and what fits a mountain fits over his head | [L37](research/batch09_l37_measured.md) |
| 038 All at Once | Everything of Levels 033–037 behind each other, in one go | [L38](research/batch09_l38_measured.md) |

The five parts of 038·1. **No flags since 2026-12-24 (owner: with them it was too easy): a death anywhere starts the whole way again, as in the reference.**

| Part | x | What is there |
|---|---|---|
| A | 0–960 | teeth from both sides, the 45° ramp, the ball, teeth on the slope |
| B | 960–1440 | the ring of saws whose gaps kill, stairs with harmless teeth and deadly bare tiles |
| C | 1440–2208 | real teeth after harmless ones, the lift under the toothed ceiling |
| D | 2208–3168 | three corridors with forbidden buttons, the pushing walls, the half saw, the ladder |
| E | 3168–4512 | the false door, the tunnel that shuts behind him, the last room |

R and A rules, solutions and wrong routes: [BATCH_09.md](BATCH_09.md).

## For the owner's hand play: the places to feel first

| Stage | What to judge | If it is wrong |
|---|---|---|
| 037·1 | the small ball: 10–12 frames for the jump, less for one who sets off too early | radius and start of `Small` |
| 037·2 | a leap off the sinking top to the left flies over teeth and hole, straight to the door, in about 1 s: a second way, left open on purpose | needs something above the door |
| 037·3 | the trembling (2 pt) is the only sign before the ceiling drops | `"tremble": 2.0` in `S3_warn` |
| 037·4 | a low jump over the door leaves 3–5 frames before the teeth behind it: seen only afterwards | A2 of the spec |
| 037·5 | the ceiling rests for one second, then comes twice as fast; reserve 0.25–0.5 s for one who hops | `S5_REST` |
| 038 A | the two answers to the ball and to the slope teeth: stand still, twice | `A_BALL`, `A_BITE` |
| 038 B | whether "the saw that turns on itself is the real one" can be seen on the phone; the stairs' take-offs are 6 frames (he may stop on the teeth and take his time) | `own_spin`, width of the bare pieces |
| 038 C | the first tile under the ceiling falls about 0.8 s after the teeth have gone in | `C_STAY` |
| 038 D | the jump over the half saw while the wall pushes: 9 frames (reference about 6) | height of `DSaw` |
| 038 E | 0.35 s between the two sets of teeth in the last room | `E_PAUSE`, `E_AGAIN` |

## Choices made without asking

- **038 has no flags** (owner, 2026-12-24). The first draft had one where two parts meet, as Level 030 still has; the reference has none, every one of its 44 deaths started from the beginning. One clean run takes about 41 s.
  Every wrong route of a later part is now played from the start of the level; the HUD shows one mark instead of five.
- 038·1 is one stage instead of five, like its reference; the validator knows it (`ONE_STAGE_LEVELS`).
- 038 A: the teeth behind him start after 1.3 s instead of 1.05, and a jerk of the front teeth was dropped: both together left 4–7 frames for the first jump of a long stage; now 11–14.
- 038 B: in the reference the killer in the gaps of the ring is never drawn. Ours shows itself as a saw when it kills, and is still there in the next life until the ring starts.
- 038 D: one more switch at the foot of the ladder makes Right free again; a plank of the ladder takes the two below it along, otherwise he could never climb past the gap.
- 038 E: the false door moved from 3240 to 3252 (2026-12-24): running straight off the pillar had flown over it in 14 of 24 tries; now it kills every time, and the jump over it is as easy as before.
- 038 E: the tunnel shuts behind him instead of a chasing saw or wall; the second door does not hop, over the hole nobody could answer it.
- 037·1: the balls wear our cog look, not the plain disc of the reference.
- Rooms of 037 are mirrored with their own distances; 038 goes to the right like the reference.

## Engine added (all off by default, [catalogue](TRAP_CATALOG.md))

- **Slopes** up to 45° in the terrain (`"slopes"` beside `"solids"`, [guide](LEVEL_PRODUCTION_GUIDE.md)): walking up is slower, at 45° 0.64 of the flat speed, down 0.71; up to 17.5° nothing changes. The flat ground of all earlier levels is untouched.
- `moving_block.polys` (hills, half mountains, zigzag ceilings that move and change shape, `carry_x`), `hidden_spikes.slant` (teeth along a slanted face).
- New trap `bouncing_ball`. Options: `moving_exit.hop_vanish`, `ball_ring` (`saws`, `harmless_balls`, `own_spin`, `ghosts`, `ghost_radius`, `ghost_distance`).
- `rides_on` needs `Path("../Name")`; a plain name fails without a message.
- Suites 47 (slopes), 48 (037), 49 (038). Found while building and fixed: Nib thrown to (nan, nan) when only his soles touched a moving hill.
- **Camera of a stage in parts** (`Stage.set_part_edge`): a flag whose part begins left of what the screen already shows made the picture run away to the right for good, and Nib was off the screen from FB on.
  The bot does not look at the screen, so all its runs passed; found in the phone pictures. Fixed; test `49_batch09_l38_view` puts the four flags of the first draft back into the room and follows him through them (it failed with the old code). Level 030 was never affected (its parts begin ahead of him).
- **Moving hills and ceilings are drawn in two layers** (`block_visual.gd`): only the part that touches other terrain is painted anew each frame. Before, 037·5 ran at 38 fps on the OPPO and 037·3 at 52. Suite `48_batch09_layers` compares the picture with the whole repaint.
- 037·2: the tiles before the door lie behind the mountain, and the sunken mountain leaves the picture together with its teeth (before: a stray mint line inside the mountain, teeth in the open hole).
- `pencil_export.py`: a card of one part shows only the decisions of that part.

## Still to do

1. The owner's hand play (table above).
2. Merge to `main` on the owner's word.

Cards: Pencil board 77 (`q4oD2P`; level frames 037 `vuzPK`, 038 `l7paJg`) in `design/level-devil-030-060.pen`, and as pictures in `design/review/batch08/l037`, `l038` (the folder number comes from the level number).
Captures of the reference: `~/qaplay-runs/batch09/`, home Mac only, never in git.
