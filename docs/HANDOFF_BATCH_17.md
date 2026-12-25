# Batch 17 handoff: Level 046 "Something Down There" (rework, in progress)

The first Level 046 ("Sinking Feeling", quicksand) was played by the owner on 2026-12-25 and not accepted. This is the rework after
[BATCH_17_20_REWORK_BUILD.md](BATCH_17_20_REWORK_BUILD.md) §3 and the [proposal](BATCH_17_20_REWORK_PROPOSAL.md). Spec: `tools/levels/batch17/l046.py`.

## State (read this first)

| Stage | State | Trap | What it does |
|---|---|---|---|
| 046·1 Bait | **done** (approved by the owner as a trial stage; the trap and the room unchanged) | `sand_worm` | the door stands on the worm's tongue; the boulder makes it spit out the real one; it carries that one off |
| 046·2 Free Ride | **done, not played by hand** | `worm_ferry` | the leap over the pit is caught by the worm's back; standing still: it dives; towards its head: faster; a landing: it bucks; it turns before the bank; the bank is its other end |
| 046·3 Two Mouths | **done, not played by hand** | `worm_pair` | two worms: the second goes where he runs to; called half-way they ram each other and their heads are the step; a trodden head wakes; every third time one hangs back; the door is bait while the second is at home |
| 046·4 | **still the old quicksand stage "Lie Low"** | | to be replaced by "Swallowed" |
| 046·5 | **still the old quicksand stage "Hourglass, Turned"** | | to be replaced by "The Floor Wakes" |

All five stages can be played in the game at every commit; ·4 and ·5 are only the old ones until they are replaced.

## Next

1. 046·4 "Swallowed" (`worm_swallow`), room 2592 wide with `Stage.view_lock`. It eats the door before his eyes. While he stands on something high it waits beside it with its mouth
   open upwards; from the side it kills, from above he is swallowed. The second screen is the belly, two chambers one over the other (lowest floor 576 at most, the buttons are below): every
   landing makes it gulp and the wall comes one step nearer, the clock does it too; before he reaches the door a ring in the floor opens and the door falls into the lower chamber.
2. 046·5 "The Floor Wakes" (`worm_floor`), eight blocks 144 wide drawn as plain ground (`BlockVisual`). One opens as a mouth when he comes near; the one he stands still on rises to the ceiling
   teeth; the one he lands on dives a moment later; they tilt to stairs; at the door the worm turns round and the door is at the other end, too high: the way up is to stand still.
3. Then: out with `test_58_batch17_sand.gd`, rewrite [BATCH_17.md](BATCH_17.md) (it still describes the quicksand level; its generated parts come from `batch_report.py 46 --doc`), cards.

## Tools

- `core/traps/worm_art.gd`: the one look of the worm and the sand, rects only (also for a `DrawRecorder`).
- `tests/worm_driver.gd`: base of the suites `58_worm_s1` to `s3`: a player who watches and answers; `hands()` writes his hands down as a bot route.
- Run: `tools/run_tests.sh -- --suite=58_worm_s1,58_worm_s2,58_worm_s3` and `--suite=18_level_validation,19_gameplay_bot,27_trap_look --level=46`.

## Measured, and not

- Measured (bot, 60 fps, Mac): holding right dies after 2.6 / 1.3 / 2.3 s in ·1 to ·3; ·2 clears both thrown over its head and by a jump from its front, ·3 both by the race and by the knock
  under the stone.
- Not measured: deaths of a human player, anything on the OPPO, the look on the screen of ·2 and ·3 (no picture has been looked at yet).
