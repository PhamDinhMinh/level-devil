# Batch 11 handoff: Level 041 (draft, built in one go)

## State 2026-12-24 (read this first)

- **041 "No Brakes": 5 / 5 stages.** The owner played the reference, Claude recorded, measured, designed and built without a stop at the design gate.
- **It is the first level of World 03** (levels 41–60 in `data/worlds/`). World 03 is unreleased, like World 02.
- **Regression: 798 pass, 0 fail, 1 skip** (the long session of suite 13, skipped by default). Validator: 41 levels, 197 stages, 0 errors, 0 warnings. `build_batch01.py 1-41 --check` clean. Details: section "Evidence" of [BATCH_11.md](BATCH_11.md).
- **On the OPPO (QA app, 2026-12-24): bot run of 041, 5 / 5 stages with 0 deaths, 58.3–59.7 fps on average.** The six save files were unchanged by the install. Pictures: `~/qaplay-runs/batch11_bot_20261224/` (office Mac only).
- **Nobody has played it by hand.** All numbers are bot play at fixed 60 fps.
- Branch `feat/world-02-batch-07`. Push and merge to `main` only on the owner's word.

## What the level asks

Nib runs by himself and one button is left: Jump. He stands still until the first button of a life ([measured](research/batch11_l41_measured.md)).

| Stage | What Jump does | What is ours (harder) |
|---|---|---|
| 041·1 Here Comes the Road | jumps; the world comes to him, claws wait behind him | a false door 2 s before the real one; the claws come 40 pt nearer half-way |
| 041·2 Upside, Downside | turns gravity over, once a second | a 14th block that stays down; teeth on the ceiling just before the door |
| 041·3 Turn! Turn! | turns him round | teeth in the middle, the only safe place until then; teeth before the door with the saw behind him |
| 041·4 Both Sides of It | puts him on the other side of the slab | teeth behind the saws; the door changes sides too |
| 041·5 Seven Runs | jumps; every run between the walls brings another trap | the first tooth comes after him; a tooth where the board throws him down |

R and A rules, solutions and wrong routes: [BATCH_11.md](BATCH_11.md).

## For the owner's hand play: the places to feel first

| Stage | What to judge | If it is wrong |
|---|---|---|
| 041·1 | the jump over the false door: 9 frames | the door kills 40 of its 48 pt (`FalseDoor`) |
| 041·2 | two turns more between the ghost and the door, the wheel right behind | time of `Hanging` and `Wheel` |
| 041·3 | three turns in the last run: 9 frames at the narrowest | `Line3`, `Last` |
| 041·4 | the door changes sides 1.5 s after it rises | `hop_times` of `Exit` |
| 041·5 | the third saw is the narrowest press of the level, 7 to 8 frames; the three blocks need one press each, 9 to 10 frames | place of `Saw3`, width of the blocks |
| all | a death starts the stage again: 18 to 25 s for a clean run | – |

## Choices made without asking

- Difficulty D7, the top of our scale; the expected deaths (up to 45 in 041·5) come from the owner's own play of the reference (37 lives in S5).
- The claws, the wheel of claws and the saws are drawn in our ink, not copied. The switches of 041·3 are the shared switch.
- Not copied: two faults of the reference (its button stops working after two turns in some lives; a turn made twice when it falls into a change of side).
- 041·3: the ceiling comes down 8 pt with its teeth, because a tooth of 12 pt does not reach his head in a corridor of 48.
- 041·4: who misses the door gets a saw on each side, so that a life never hangs.
- The rest is in the "decisions" of each stage.

## Engine added (all off by default, [catalogue](TRAP_CATALOG.md))

- `control_rule.runner` / `Player.runner` (jump, turn, swap; on the spot; ends; first hop). New traps `lap_line` and `claw_wall`. `moving_exit.hop_flip` (a door that hangs), `launch_pad.rise_with` / `sink_with`, `saw_blade.claws` / `idle_spin`. Suite 52.
- Fixed on the way, for every level: a restart made in the very frame of a death could kill him once more at the start (the physics server still had the trap at its old place). `Player._hurts_now` now asks for the true place; test in suite 52.
- Validator: knows a door that hangs from an underside and a door that a block carries into the room. New tag `auto_run`.
- Cards: claws and hanging doors, on the review pictures and in Pencil.

## Still to do

1. The owner's hand play (table above), together with 031·3–5, 032 and 033–040.
2. Merge to `main` on the owner's word.
3. Next: reference Level 42 (nothing recorded yet).

Cards: Pencil board 79 (`nViZ5`, level frame `jfi5h`) in `design/level-devil-030-060.pen`, and as pictures in `design/review/batch09/l041` (the folder number comes from the level number).
Captures of the reference: `~/qaplay-runs/batch11/`, office Mac only, never in git.
