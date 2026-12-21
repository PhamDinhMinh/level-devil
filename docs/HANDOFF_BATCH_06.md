# Batch 06 handoff: Level 026–027

## State 2026-12-21 (read this first)

- Branch `feat/world-02-batch-06`, started from the tip of `feat/world-02-batch-05` (`7623de9`). **Level 026 and 027 are drafts, built and
  cleared by the bot (10 / 10).** Full regression 598 tests, 0 fail, 1 skip; `build_batch01.py 1-27 --check` clean.
- **Stop here: Level 028 must not be started** (not recorded, not analysed; owner, 2026-12-21).
- **G14 is open. No merge to `main`.** World 02 is unreleased.
- Report with the added traps, the choices to review and the checks: [BATCH_06_DESIGN_GATE_REPORT.md](BATCH_06_DESIGN_GATE_REPORT.md).
  Hand-play list: [BATCH_06_OPPO_CHECKLIST.md](BATCH_06_OPPO_CHECKLIST.md). Tables: [BATCH_06.md](BATCH_06.md).

## Dependency on Batch 05

Batch 06 needs Batch 05's engine parts (`Shells`, `SpikeRunner`, `ControlRule` options), the World 02 set-up and the QA tools. Merge
Batch 04 first, then 05, then 06. A fix to Level 021–025 goes on `feat/world-02-batch-05` and is then merged into this branch. The history of the
two batches is kept apart: this branch adds commits only for Level 026–027.

## Next

1. **Phone back on adb** (it rebooted on 2026-12-21; since then it answers a ping but not adb): USB cable, `adb tcpip 5555`,
   `adb connect 192.168.52.140:5555` (office network).
2. `qa_app.py build` (an APK built before Level 026 is out of date), `install`, `play 21-27`, `play 1-20`, memory, temperature, restart, Home and back.
   `install` copies the QA saves first and puts them back; that has not run on a phone yet, so check the first time. `svc power stayon true` before
   and `false` after. Run folder `~/qaplay-runs/batch05_oppo_2026-12-21/`. Write the result to `docs/BATCH_05_OPPO_QA_REPORT.md`.
3. Look at Level 026 on the phone first: the upside-down picture has not been seen on a real screen.
4. **Pencil**, once the allowance is back: board 72 refresh (021·1–4), boards for 022–027 from `design/specs/lNNN.pencil.js`, PNG export, Cmd+S by the
   owner, a commit of its own.
5. Owner: play by hand, then G14 for Batch 04, 05 and 06.
