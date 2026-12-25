# Batch 19 handoff: Level 048 "Seeing Things", the rework

## State 2026-12-25, 17:25 (read this first)

- The first version (pieces that are there or not by distance) was not accepted: "no surprise at all, too easy". This is the rework after
  [BATCH_17_20_REWORK_BUILD.md](BATCH_17_20_REWORK_BUILD.md) §2 and §3. Spec `tools/levels/batch19/l048.py`, suites `test_60_batch19_s1` to `s5`.
- **All five stages stand in the game** and can be cleared by a driver that watches. 048·1 is the trial stage the owner approved; 048·2 to 048·5 are new, **nobody has played them by
  hand and they have not been on the phone**. The number of deaths in the spec is an aim, not a measurement.

| Stage | Trap | What happens | State |
|---|---|---|---|
| 048·1 Stage Clear! | `false_clear` | the first clear is a lie, the next stage falls apart, he comes out of the ceiling of the old one; then the dark with teeth in it | as approved |
| 048·2 The One Below | `two_halves` | a bank and its picture in the water; he is the one in the water. Its teeth kill, the bank's do not. A gap in both halves does not kill, it changes the two over (the water goes up). Before the door they change over by themselves: he has to come there as the wrong one | green |
| 048·3 Still Waters | `still_waters` | the pool shows which stone holds; a stone he has used is a lie from then on; the door leaps over him into the pool; the way back over the stones he has not used up or over the slabs; where the door stands there is no water | green |
| 048·4 Pick a Door | `five_doors` | five doors, five dangers, the answer to one is wrong for the next: teeth, a door that falls over and jumps when he jumps, a shot, one that runs off with the floor, one that hunts him. Then the real one behind his back: gone when he turns to it, it comes when he stands with his back to it | green |
| 048·5 The End | `the_end` | a door, THE END, then the letters come down: an E (a step), the T (a stamp), the D (rolls and leaps over the step), the N (three stabs, from the second on where he runs to), the second E, the H with the door under its bar: stand still and let it down round him. THE END? and the question mark falls on whoever stands still | green |

Checked: suites 18, 19 and 27 for Level 048 and suite 60 (s1 to s5), 0 fail; all five stages in a row through the level runner with the HUD (a throw-away test); spec check clean. Not run: the full regression.

## Open

1. Difficulty: 048·5 is declared D5 (the estimate reads D3 from one trap and no jump), the others D6. The owner's hand decides.
2. The false next stage of 048·1 is now a copy of 048·2 (picture only; the water there has not been seen on the phone).
3. Pictures: single moments of ·2 to ·5 were painted without a renderer and looked right (no hills, no dark screen, no HUD in them). Still to be seen on the phone: the water half and the mirrored Nib of ·2, the picture in the water of ·3, the doors
   of ·4, the size of the letters and the white THE END on the dark screen of ·5 (is it over the HUD?).
4. `docs/BATCH_19.md` still has the generated sections of the old version: `python3 tools/levels/batch_report.py 48 --doc docs/BATCH_19.md`.
5. Traps `mirage`, `mirage_pool` are used by no level any more; their entries in the trap list and suite 27 go with them (the coordinator).
6. A new trap was not needed in the bot or the validator: nothing shared changed besides four entries in `core/traps/trap_catalog.gd`.
7. The owner's hand play, the OPPO bot run, the Pencil cards, the full regression after the merge.

