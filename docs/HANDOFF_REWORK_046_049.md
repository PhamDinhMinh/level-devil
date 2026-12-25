# Handoff: the rework of Level 046–049 (2026-12-25, office Mac to home Mac)

Read this first, then [BATCH_17_20_REWORK_BUILD.md](BATCH_17_20_REWORK_BUILD.md) (the brief) and the four handoffs [17](HANDOFF_BATCH_17.md), [18](HANDOFF_BATCH_18.md), [19](HANDOFF_BATCH_19.md),
[20](HANDOFF_BATCH_20.md).

## Where things are

| Branch | What is in it |
|---|---|
| `proto/surprise-046-049` | **go on here.** All four reworked levels merged, 5 / 5 stages each, in the game as Level 046–049 |
| `feat/world-02-batch-07` | the last state with the old 046–049 (not accepted) and 050; regression green (f0e0021) |

## State

- Approved by the owner's hand: 046·1, 047·1, 048·1, 049·2 (the four trial stages). The false next stage of 048·1 was redrawn after that, it copies 048·2 now.
- The other 16 stages were built on 2026-12-25. **Nobody has played them by hand, none has been on the phone.** Bots and drivers clear them; that says nothing about fun.
- At the push 049·5 was in the game but its test suite still belonged to the old stage (red). The regression on the merged state: see the last section.

## Next, in this order

1. Bring the regression to green (`python3 -I tools/qa_scope.py batch`).
2. Take out: trial scenes `scenes/stages/l051`, `tools/levels/batch21`, suite 62, `test_58_batch17_sand.gd`; the traps no level uses any more (`sand_bed`, `spout`, `sand_door`, `wind`, `sand_front`,
   `bouncing_ball.wind_push`, `mirage`, `mirage_pool`, `hunting_slab` if unused: check each with `git grep` first) with their entries in the catalogue and suite 27.
3. `held_piece` and `family_door` (049) are not in `docs/TRAP_CATALOG.md` yet. `BATCH_17.md` and `BATCH_19.md` still describe the old levels.
4. OPPO: install, bot run 046–049, frame rate (047·4 first), look at every stage, then the owner's hand play.
5. Pencil cards of 046–049 and 050 (board 84 still says 046).

## The phone at home

The QA app on the OPPO carries the **office** Mac's debug key. An install from the home Mac is refused (INSTALL_FAILED_UPDATE_INCOMPATIBLE) until the app is uninstalled. Back up the QA save first
(`adb exec-out run-as dev.internal.leveldevil2.qa cat files/perf_save.json`), only in the QA app `dev.internal.leveldevil2.qa`, never the main one. `export_presets.cfg` and `build/` are not in git.
