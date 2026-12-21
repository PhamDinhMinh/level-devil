# Batch 06 handoff: Level 026–027

## State 2026-12-21 (read this first)

- Branch `feat/world-02-batch-06`, started from the tip of `feat/world-02-batch-05` (`7623de9`). **Level 026 and 027 are drafts, built and
  cleared by the bot (10 / 10).** Full regression 599 tests, 0 fail, 1 skip; `build_batch01.py 1-27 --check` clean.
- **Stop here: Level 028 must not be started** (not recorded, not analysed; owner, 2026-12-21).
- **G14 is open. No merge to `main`.** World 02 is unreleased.
- Report with the added traps, the choices to review and the checks: [BATCH_06_DESIGN_GATE_REPORT.md](BATCH_06_DESIGN_GATE_REPORT.md).
  Hand-play list for 021–027, in Vietnamese: [MANUAL_QA_L021_L027.md](MANUAL_QA_L021_L027.md). Tables: [BATCH_06.md](BATCH_06.md).

## Dependency on Batch 05

Batch 06 needs Batch 05's engine parts (`Shells`, `SpikeRunner`, `ControlRule` options), the World 02 set-up and the QA tools. Merge
Batch 04 first, then 05, then 06. A fix to Level 021–025 goes on `feat/world-02-batch-05` and is then merged into this branch. The history of the
two batches is kept apart: this branch adds commits only for Level 026–027.

## Next

1. **Done 2026-12-21:** the main app on the phone is repaired (Batch 05 handoff), the QA app holds the build with 026–027, and the OPPO round of
   021–027 and 001–020 is clean: 135 / 135, 0 deaths ([BATCH_05_OPPO_QA_REPORT.md](BATCH_05_OPPO_QA_REPORT.md)). Level 026 is right on the real screen;
   the trembling of 027·4 and 027·5 is 1–4 px, room only.
2. A Godot run on the Mac drops the adb connection: `adb connect 192.168.52.140:5555` again. After a code change to a level: `qa_app.py build`,
   `selftest-save`, `install`, and the round for that level (guide §2–3).
3. For the hand play open the first level with `qa_app.py open 21 1`: finishing a level leads on to the next one. After the app was closed, `open` is needed
   again, because World 02 is unreleased.
4. **Pencil: done (2026-12-21).** Board 73 (`YQdHN`; level frames 026 `D4Cr2`, 027 `xapKZ`) holds the ten cards; board 72 is on the Batch 05 branch.
   A card with a room shown upside down needs the exporter's `R21_FLIP` (first drawn upright by mistake, found by eye, fixed in `pencil_export.py`).
5. Owner: play by hand with [MANUAL_QA_L021_L027.md](MANUAL_QA_L021_L027.md) (024, 026, 027·4, 027·5 first; their four decisions were made on 2026-12-21), then G14 for Batch 04, 05 and 06.
