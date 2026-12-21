# Batch 06 handoff: Level 026–027

## State 2026-12-21 (read this first)

- Branch `feat/world-02-batch-06`, started from the tip of `feat/world-02-batch-05` (`7623de9`). **Level 026 and 027 are drafts, built and
  cleared by the bot (10 / 10).** Full regression 598 tests, 0 fail, 1 skip; `build_batch01.py 1-27 --check` clean.
- **Stop here: Level 028 must not be started** (not recorded, not analysed; owner, 2026-12-21).
- **G14 is open. No merge to `main`.** World 02 is unreleased.
- Report with the added traps, the choices to review and the checks: [BATCH_06_DESIGN_GATE_REPORT.md](BATCH_06_DESIGN_GATE_REPORT.md).
  Hand-play list for 021–027, in Vietnamese: [MANUAL_QA_L021_L027.md](MANUAL_QA_L021_L027.md). Tables: [BATCH_06.md](BATCH_06.md).

## Dependency on Batch 05

Batch 06 needs Batch 05's engine parts (`Shells`, `SpikeRunner`, `ControlRule` options), the World 02 set-up and the QA tools. Merge
Batch 04 first, then 05, then 06. A fix to Level 021–025 goes on `feat/world-02-batch-05` and is then merged into this branch. The history of the
two batches is kept apart: this branch adds commits only for Level 026–027.

## Next

1. **Phone back on adb** (it rebooted on 2026-12-21; since then it answers a ping but not adb). USB cable, then `qa_app.py wifi`:
   [OPPO_ROUND_GUIDE.md](OPPO_ROUND_GUIDE.md) §1.
2. **Save safety on the real phone:** `qa_app.py selftest-save` must say PASS before `qa_app.py install` (guide §2).
3. **The round:** `qa_app.py build` (an APK built before the last code change is out of date), then `device_qa.py all batch05_06 21-27 1-20` (guide §3).
   Look at Level 026 first: the upside-down picture has not been seen on a real screen. Write the result to `docs/BATCH_05_OPPO_QA_REPORT.md`.
4. **Pencil: done (2026-12-21).** Board 73 (`YQdHN`; level frames 026 `D4Cr2`, 027 `xapKZ`) holds the ten cards; board 72 is on the Batch 05 branch.
   A card with a room shown upside down needs the exporter's `R21_FLIP` (first drawn upright by mistake, found by eye, fixed in `pencil_export.py`).
5. Owner: play by hand with [MANUAL_QA_L021_L027.md](MANUAL_QA_L021_L027.md) (four decisions first: 024, 026, 027·4, 027·5), then G14 for Batch 04, 05 and 06.
