# Batch 07 handoff: Level 031, 032 (approved for now)

## State 2026-12-23 (read this first)

- **Designs of Level 031 and 032 approved by the owner on 2026-12-23**, with all proposals ([report](BATCH_07_DESIGN_GATE_REPORT.md)). Owner's order: follow the reference and make it harder.
- **Level 031 "Round and Round" is built, 5 / 5 stages, a draft.** Engine: `BallRing`, `OrbitRing`, `RotatingBody.tilt` ([catalogue](TRAP_CATALOG.md)); suite 41. As built: report §1.3.
- **Level 032 "Solid Ground" is built, 5 / 5 stages, a draft.** Engine: `FakeExit.kills` / `rise_with`, `MovingBlock.switch_signal`; suite 42. As built: report §2.3.
- **Full regression with both levels: 659 pass, 0 fail, 1 skip; specs of 001–032 clean.** Probe of 032: no way round a trap; the one "stuck" at the start of 032·5 is the bot letting go of Right
  (checked by hand: with Right held again the route clears).
- **G14 approved for now by the owner on 2026-12-23** ("Tạm chấp nhận duyệt đi"). Seen of the hand play: 031·1 and 031·2 were opened on the OPPO; no hand play of 031·3–5 or of 032 is known.
- **On the OPPO (QA app, 2026-12-23): bot run 10 / 10 stages with 0 deaths, twice, 58–60 fps on average.** The look of all ten stages was checked in captures of the bot's run: as designed.
- **Open remark, for the owner to decide:** in 031·5 the upper row of balls is drawn under the pause button, the restart button and the progress strip.
- **Cards of 030, 031 and 032: generated and looked at as pictures, not yet in Pencil** (Pencil did not answer on 2026-12-23). 11 cards of 030 (one per screen of the long room), 5 each of 031 and 032:
  `design/review/batch06/l030/`, `design/review/batch07/`. To do in Pencil: run `design/specs/l030.pencil.js`, `l031.pencil.js`, `l032.pencil.js` into new frames of `design/level-devil-030-060.pen`; the three cards
  of board 74 show the first draft of 030. Then the owner saves (Cmd+S) and the `.pen` is committed on its own.
- **Evening, home Mac:** licence screen in Settings, store export tool, closeout report of Batch 04–06, World 01 QA started; no level changed. The new QA APK is built there and **not
  installed**: the app on the phone carries the other Mac's key. The build of 16:35 on the phone has all levels up to 032; bot run again, 10 / 10, 0 deaths, 58.8–59.7 fps.
- **Night, home Mac:** one switch look for the whole game ([report](BATCH_07_DESIGN_GATE_REPORT.md), last section), installed on the OPPO and accepted by the owner. The owner then asked to go faster: from Level 033 on
  record, measure, design and build in one go, no stop at the design gate. Reference L33 is being recorded in `~/qaplay-runs/batch08/` (home Mac).
- Branch `feat/world-02-batch-07`, pushed on the owner's word (2026-12-23). Merge to `main` only on the owner's word. World 02 stays unreleased.

## Where things are

- Research: [batch07_l31_measured.md](research/batch07_l31_measured.md), [batch07_l32_measured.md](research/batch07_l32_measured.md). Captures: `~/qaplay-runs/batch07/` (reference), `~/qaplay-runs/batch07_draft/` (our bot run), on the office Mac only.
- The QA app on the OPPO carries the **home** Mac's debug key since 2026-12-23 21:54 (uninstalled, installed again, saves put back and compared: equal). An install from the office Mac is refused until both use one `debug.keystore`.
- Still owed from Batch 06: the cards of board 74 (Level 030), see above.
