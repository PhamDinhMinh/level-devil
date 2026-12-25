# Batch 16 handoff: Level 050 "All the Way Up" (built as Level 046; draft, built in one go)

> **Renumbered 2026-12-25 (owner):** the game ends at Level 050 and this climb is its last level. Levels 046–049 are our own designs (Batch 17,
> [BATCH_17_DESIGN_GATE_REPORT.md](BATCH_17_DESIGN_GATE_REPORT.md)). Everything below was written while the level was numbered 046; the spec is now
> `tools/levels/batch16/l050.py`, the scenes `scenes/stages/l050/`, the tests suite 57 with `level_def(50)`, the pictures `design/review/batch10/l050`.
> The Pencil cards on board 84 still say 046 and are redrawn into a new frame with the Batch 17 cards. The rule ids R46-n-k name the reference's Level 46 and stay.

## State 2026-12-24 (read this first)

- **050 "All the Way Up" (then 046): 5 / 5 stages.** The owner played the reference, Claude recorded, measured, designed and built without a stop at the design gate (one agent per stage).
- **Reference Level 46 is the last one of the original game.** After its door comes a short ending (up a shaft into the open, the sides close in, "To Be Continued…"), then its map. There is no Level 47 to record.
- Design rule from the owner's remark on Level 44: nothing to learn by heart, at least two ways at an important place.
- Checks: full regression with Levels 1–46 (`python3 -I tools/qa_scope.py batch`, 2026-12-24, home Mac): PASS 951, FAIL 0, SKIP 1 (`13_soak`, left out by default). Validator: 46 levels, 222 stages, 0 errors, 0 warnings. `build_batch01.py 1-46 --check` is clean.
- On the OPPO (QA app, 2026-12-24): bot run of 046 (now 050), 5 / 5 stages with 0 deaths, 58.7–59.7 fps on average. The six save files were unchanged by the install. Pictures: `~/qaplay-runs/batch16_bot_20261224/` (home Mac only).
- **Nobody has played it by hand.** All numbers are bot play at fixed 60 fps.
- Branch `feat/world-02-batch-07`. Push and merge only on the owner's word.

## What the level asks

A climb in which nothing kills ([measured](research/batch16_l46_measured.md)). What goes wrong costs him height, and time. Restart is never needed: from everywhere the way up is open again.

| Stage | The climb | What is ours (harder) |
|---|---|---|
| 050·1 The Long Way Round | a zigzag of floors with holes | the gaps answer him: they slide to where his jump comes down; two ways up, each with its own risk; the door hops back over the last gap |
| 050·2 Do Not Stare | steps and pillars | the steps are gone while he looks at them; the pillar is tall while he looks at it and ducks behind his back |
| 050·3 Spring Cleaning | a tower of springs | a spring works once until he has touched something else; long springs throw him the way he looks; the door's niche turns away |
| 050·4 Round the Tower | outside round a tower | squares send him to the other side; the last rungs stand only where he is not; the door changes ends at every jump |
| 050·5 Round Trip | one mountain, four storeys | the mountain does everything twice, and the second time it means something else; two ways up; at the top the door falls down to where he began |

R and A rules, solutions and wrong routes: [BATCH_16.md](BATCH_16.md).

## For the owner's hand play: the places to feel first

| Stage | What to judge | If it is wrong |
|---|---|---|
| 050·1 | whether he finds that a jump from a stand calls the gap to his feet; the jump off the step has 6 frames | the numbers of the `answering_floor` pieces |
| 050·2 | whether "do not look" is found within a few falls; the wall ladder is seen first, many will try it first; the steps look like an ordinary dashed line | the marks of `Shy` |
| 050·3 | the three long springs look like the others: he learns them from one throw | give them their own look |
| 050·4 | whether "a hop on the spot brings the door" is found; the squares on the real screen | `lag` of the last rungs, `shy_slab` |
| 050·5 | whether the second slab is taken for a trap (it is the bridge); the door that falls to the start: funny or mean; after it, whoever only holds right stands on the upper wall rung and has to step to the left | `S5_` lines at the head of the stage |
| all | whether falling is funny or only long: after a fall the second climb is meant to be shorter (050·3: it is not) | the catch lines |

## Choices made without asking

- Difficulty D7. "Deaths" in the spec means expected falls here, and is an estimate.
- The ending of the reference (the open country, "To Be Continued…") is not copied. Whether our game gets an ending of its own after 050 (then 046) is for the owner to say.
- 050·5 is a third as high as the reference (the owner needed about 27 minutes there); the shelter in its last corridor (a tile that sinks while the pillar goes over him) is not used, it is noted in the stage's decisions.
- 050·3 and 050·4 both have a door that moves away from him; the trigger differs (his place, his jumps).
- What the recording does not show is marked UNKNOWN in the "decisions" of the stage.

## Engine added (all off by default, [catalogue](TRAP_CATALOG.md))

- New traps `answering_floor`, `rungs`, `pusher`, `fly_spring`, `turning_niche`, `square_loop`, `square_over`, `tower_side`, `side_rungs`, `side_spring`, `shy_slab`. Suite 57 (s1 to s5).
- Spec: a wrong route may end in `"falls"` (4th value): the bot must not die there, it must end at least 90 pt lower than it got, not cleared (suite 19).
- Suite 19: the difficulty estimate counts dangerous traps only. In a stage where nothing can hurt it is printed and not checked; the smallest window is still checked.

## Still to do

1. The owner's hand play (table above).
2. The owner's word on an ending after 050.
3. Merge to `main` on the owner's word.

Cards: Pencil board 84 (`Xz3oB`, level frame `gWbiN`) in `design/level-devil-030-060.pen`, and as pictures in `design/review/batch10/l050` (before 2026-12-25: `l046`) (the folder number comes from the level number).
Captures of the reference: `~/qaplay-runs/batch16/`, home Mac only (`MacBook-Pro-cua-MAC-2`), never in git.
