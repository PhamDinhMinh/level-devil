# Batch 18 handoff: Level 047 "Nice Weather" (rework, our own design)

## State 2026-12-25, 17:20 (read this first)

- The first version ("Dust Devil", wind) was not accepted by the owner. This is the rework after [BATCH_17_20_REWORK_PROPOSAL.md](BATCH_17_20_REWORK_PROPOSAL.md) §4 and
  [BATCH_17_20_REWORK_BUILD.md](BATCH_17_20_REWORK_BUILD.md) §3.
- **All five stages are built and play from start to door** with a watching driver (suite 59, one file per stage), each by two ways. 047·1 is the trial stage the owner approved, unchanged in play.
- **Not played by hand yet (047·2–5), not on the OPPO.** Rest pictures and some of the changes were painted headless and looked at. The reversals below are the design; whether they surprise is for the owner's hand.
- Checks for Level 047 (this worktree, 17:25): suite 59 (five files, 14 tests) and suites 18, 19, 22, 27, 35 (autojump) green; spec check clean. The full regression has not been run on this state.

| Stage | Trap | What turns over | The two ways |
|---|---|---|---|
| 047·1 Nice Weather | `falling_sun` | the sun falls, hops, rolls after him, burns the bridge, rises before the door | the hole / the line above |
| 047·2 Cloud Nine | `cloud_ride` | painted clouds hold him; they rain away under him; the one he left hunts him; it is the key to the wall; the one that does not drift is only paint; the door flies off on a cloud | low way and the struck wall / high way over the wall |
| 047·3 Sundown | `day_clock` | right is later: the bridge goes under him; a wall or the stone holds back or drives on the evening, with teeth at its foot by night; teeth and door only by night; at the door the sun jumps up and goes the other way | after the cheat: push the stone (quick, teeth) / the right wall (slow, safe); the pit by day over the bridge / by night over the stars |
| 047·4 Change of Scenery | `scene_change` | the floor turns to paint, the hills to ground and they run; his first jump turns it back, with a hole; every jump changes it again; the door turns to paint and rides away | over the hole / change before it and ride the hills across |
| 047·5 Catch the Sun | `sun_door`, `cloud_ride` | it goes along with him, burns the bridge, falls when he turns or stops; the door is in it; it sets as he comes near; night teeth, it rises in front of him; clouds come | lead it into the pit a second time / climb the clouds to it |

## Next

1. The full regression after the merge (`python3 -I tools/qa_scope.py batch`).
2. The OPPO (frame rate of 047·4: the hills are painted anew every frame) and the owner's hand.
3. Tune by hand play: `rain_time` 0.8, `storm_speed` 190 (047·2); `door_near` 64, `teeth_time` 0.25 (047·3); `SPEED` 96, `AMP` 60 (047·4); `stuck_time` 2.4, `hang_y` 200 (047·5).
4. Pencil cards from `design/specs/l047.*` (exported); the review pictures in `design/review/batch10/l047` still show the old version.
5. The coordinator takes out what no level uses any more: `wind`, `sand_front`, `bouncing_ball.wind_push`.

Fixed bot routes of 047·2–5 were recorded from the drivers (`tape()` in `tests/fixtures/weather_suite.gd`; the metric `l047_sN_*_tape` of each suite prints them): after a change of numbers, record again.
