# Batch 17 handoff: Level 046 "Something Down There" (rework, 5 / 5 stages)

The first Level 046 ("Sinking Feeling", quicksand) was played by the owner on 2026-12-25 and not accepted. This is the rework after
[BATCH_17_20_REWORK_BUILD.md](BATCH_17_20_REWORK_BUILD.md) §3 and the [proposal](BATCH_17_20_REWORK_PROPOSAL.md). Spec: `tools/levels/batch17/l046.py`.

## State (read this first)

| Stage | State | Trap | What it does |
|---|---|---|---|
| 046·1 Bait | **done** (approved by the owner as a trial stage; the trap and the room unchanged) | `sand_worm` | the door stands on the worm's tongue; the boulder makes it spit out the real one; it carries that one off |
| 046·2 Free Ride | **done, not played by hand** | `worm_ferry` | the leap over the pit is caught by the worm's back; standing still: it dives; towards its head: faster; a landing: it bucks; it turns before the bank; the bank is its other end |
| 046·3 Two Mouths | **done, not played by hand** | `worm_pair` | two worms: the second goes where he runs to; called half-way they ram each other and their heads are the step; a trodden head wakes; every third time one hangs back; the door is bait while the second is at home |
| 046·4 Swallowed | **done, not played by hand** | `worm_swallow` | the worm eats the door; on a stone he is waited for by a mouth open to the sky: from the side it kills, from above it is the way in; in the belly every landing is a gulp and the wall comes nearer; the door falls through a ring into the lower chamber before he has it |
| 046·5 The Floor Wakes | **done, not played by hand** | `worm_floor` | plain stone, no sand: one block opens as a mouth when he comes near; the one he stands on rises to the teeth; the one he lands on dives; it tilts to stairs; at the door it throws him off and turns round: the door is at the other end, too high, and only standing still lifts him there |

All five are drafts for the owner's hand (·1 is approved).

## Next

1. On the OPPO: the bot run, then the owner's hand play. What to look at first: 046·2 (does the ride last long enough? the shortest bot run takes 3.9 s); 046·3 (is it found that the two can be made to
   ram each other?); 046·4 (does he jump into the mouth by himself?); 046·5 (is standing still found as the way up?).
2. The Pencil cards from `design/specs/l046.pencil.js` (review pictures: `design/review/batch10/l046/`).
3. The old traps `sand_bed`, `sand_door`, `spout`, `Player.set_sand` and their bot commands have no level and no suite any more: the coordinator takes them out.

## Tools

- `core/traps/worm_art.gd`: the one look of the worm and the sand, rects only (also for a `DrawRecorder`).
- `tests/worm_driver.gd`: base of the suites `58_worm_s1` to `s5`: a player who watches and answers; `hands()` writes his hands down as a bot route.
- Run: `tools/run_tests.sh -- --suite=58_worm_s1,58_worm_s2,58_worm_s3,58_worm_s4,58_worm_s5` and `--suite=18_level_validation,19_gameplay_bot,27_trap_look --level=46`.

## Measured, and not

- Measured (bot, 60 fps, Mac): holding right dies after 2.6 / 1.3 / 2.3 / 1.4 / 1.9 s in ·1 to ·5; ·2 clears both thrown over its head and by a jump from its front, ·3 both by the race and by the knock
  under the stone, ·4 from both stones into the mouth. Whoever stands still in the belly is digested after 3 s.
- Looked at in pictures painted headless from the game's own drawing calls: rest and key moments of ·2 to ·5. No renderer, no HUD, no motion.
- Not measured: deaths of a human player, anything on the OPPO (speed, look, touch).
