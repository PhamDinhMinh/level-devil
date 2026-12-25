# Handoff: the rework of Level 046–049 (2026-12-25, office Mac to home Mac)

Read this first, then [BATCH_17_20_REWORK_BUILD.md](BATCH_17_20_REWORK_BUILD.md) (the brief) and the four handoffs [17](HANDOFF_BATCH_17.md), [18](HANDOFF_BATCH_18.md), [19](HANDOFF_BATCH_19.md),
[20](HANDOFF_BATCH_20.md).

## Where things are

| Branch | What is in it |
|---|---|
| `proto/surprise-046-049` | **go on here.** All four reworked levels merged, 5 / 5 stages each, in the game as Level 046–049 |
| `feat/world-02-batch-07` | the last state with the old 046–049 (not accepted) and 050; regression green (f0e0021) |

## State (2026-12-25, about 17:50)

- Approved by the owner's hand: 046·1, 047·1, 048·1, 049·2 (the four trial stages). After that, in 048·1, the false next stage was redrawn (it copies 048·2 now, its ground breaks a little earlier) and the
  teeth in the dark are 15 high instead of 12; in 046·1 only the bot's route changed.
- The other 16 stages are built and cleared by drivers and bots. **Nobody has played them by hand, none has been on the phone.** Deaths in the specs are aims, not measurements.
- The trial Level 051 and everything of the rejected versions is out: seven traps, their bot commands, the wind and sand in `player.gd`, `ExitDoor.shut_while`. It is all in f0e0021.
- Full regression on this state (2026-12-25, 17:53): 1022 pass, 0 fail, 1 skip, GREEN; spec check 50 levels clean.

## Next, in this order

1. OPPO: install, bot run 046–049, frame rate (047·4 first: it paints its hills every frame), look at every stage, then the owner's hand play.
2. What the builders think may be weak: 046·2 may be too short (3.6 s for the fastest driver); 049·4 can be cleared in the first life, so a careful player may never meet the ghost part; 048·5 is only D5 for a finale.
3. Tune after the hand play. The fixed routes of 047·2–5 are recorded frame by frame: record them again after a change of numbers ([HANDOFF_BATCH_18.md](HANDOFF_BATCH_18.md)).
4. Pencil cards of 046–049 and 050 (board 84 still says 046) from `design/specs/l0NN.pencil.js`; the owner saves; separate commit.
5. Merge into `feat/world-02-batch-07` when the owner has accepted the levels.

## The phone at home

The QA app on the OPPO carries the **office** Mac's debug key. An install from the home Mac is refused (INSTALL_FAILED_UPDATE_INCOMPATIBLE) until the app is uninstalled. Back up the QA save first
(`adb exec-out run-as dev.internal.leveldevil2.qa cat files/perf_save.json`), only in the QA app `dev.internal.leveldevil2.qa`, never the main one. `export_presets.cfg` and `build/` are not in git.
