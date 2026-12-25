# Handoff · Batch 20 · Level 049 "Déjà Vu", the rework

Read first: [BATCH_17_20_REWORK_BUILD.md](BATCH_17_20_REWORK_BUILD.md) §2, §3 (049), §4. Spec: `tools/levels/batch20/l049.py`. Suites: `61_batch20_s1` … `s5`.
The first version of this level (the obedient ghost) was not accepted by the owner; all five stages are replaced (2026-12-25).

## State

| Stage | State |
|---|---|
| 049·1 Right Behind You | done as a design: driver both ways, lives, surprises, Restart tested; not played by hand, not on the phone |
| 049·2 Stepping Stones | done: the trial stage the owner played and approved (Level 051·4), three fixed lives, driver test; not on the phone as 049·2 |
| 049·3 Burnt Bridges | done as a design: driver both ways, lives, surprises, Restart tested; not played by hand, not on the phone |
| 049·4 Not You | done as a design: driver with the ghost as bait, one-life route, surprises tested; not played by hand, not on the phone |
| 049·5 Family Reunion | done as a design: driver with one and with three former lives, the life that holds the door, surprises tested; not played by hand, not on the phone |

## How the stages work

- **`traps/held_piece.gd`**: a bridge or a gate that is there or away as long as Nib or a pressing ghost stands on its switch.
- **1.** The ghost runs his last life and sets off what killed him. At the place of his death it stands 0.35 s, turns and runs his old way back, deadly, faster than he is; at the spawn it turns
  again and comes along the steps of his present life. The gate before the door is open only while somebody stands on the switch before it: he has to let the thing behind him step on it.
- **3.** He is born on a switch that holds the bridge: leaving it takes the bridge away. A life in which he stands there long enough gives the ghost that holds it for him (the ghost picks the
  life in which he stood longest). Once he is across, the ghost leaves its old life, leaps after him, waits beside the second switch until he is on the last bridge, and presses it.
- **4.** The slab falls on whoever stands still: on him in life 1, on the ghost from life 2 on, where it is a step up the wall. Then the ghost gets up and stands beside him, and the
  next slab comes for it there. The last slab does not want the ghost.
- **5.** The door is barred to a stranger. His former lives run ahead, line up beside it and open it. When he comes, the front one goes in and takes the door along to the other end of the room; the
  others turn on him; the one inside comes out again. A life that ended on the clamp switch holds the door where it is.

## Spec key `lives`

`def["lives"]` = a list of routes, each but the last ends in a death. The builder joins them with the bot line `life` into the stage's `solution`, so suite 19, the soak, the validator, the snapshot and the
device play need nothing else. `SolutionBot.spent` counts the deaths that were meant, `deaths` only the others.

## Checked, and not checked

- Green on this state: suites 18, 19 (Level 049), 27, 29, 35, 61 s1–s5, 62, and `build_batch01.py 49 --check`.
- **Not run:** the full regression (`python3 tools/qa_scope.py batch`), the OPPO bot run, frame rate on the phone, any hand play of 049·1, 3, 4, 5. Whether they are fun or surprising is therefore open.
- The narrowest take-off windows of the fixed lives: 9, 11, 16, 12, 10 frames.

## Known, on purpose or open

- 049·4 can also be cleared in the first life, without a ghost, by whoever steps out from under each slab in time (suite 61 s4 plays it).
- 049·3 is D5 between D6 stages: the estimator gives D4, more could not be claimed.
- Suite 35 checks the switch look of `MovingBlock` nubs only; the switches of `held_piece` and `family_door` follow the same numbers (24 × 12) but no test holds them to it.
- The card tool does not draw ghosts or stone Nibs: the cards in `design/review/batch10/l049/` show the rooms, not the former lives.

## Next

1. Full regression after the merge with the other three levels. 2. OPPO bot run. 3. The owner's hand play. 4. Pencil cards of 049 (none drawn yet).
