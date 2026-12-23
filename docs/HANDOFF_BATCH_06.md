# Batch 06 handoff: Level 026–029 (on main), 030 (draft)

## State 2026-12-23 (read this first)

- **Level 030: G14 approved for now by the owner. Next: make part 2 (the saw chase) harder; the owner found it too easy.** **Done the same day at the office**
  ([report](BATCH_06_DESIGN_GATE_REPORT.md) §7.4): the chase cannot be switched off any more, a second saw at the wall, teeth after it. Full regression 648 pass, 0 fail, 1 skip.
  Installed on the OPPO the same day, bot run on the phone 2 / 2 with 0 deaths. **Part 2 accepted for now by the owner the same day. Left: the cards of board 74. Next: Level 031, 032, …**
- **The QA app on the OPPO now carries the office Mac's debug key** (2026-12-23, with the owner's word: the old one was removed, its 6 files put back and compared; this is
  newer than the note of 2026-12-22 below). An install from the home Mac will fail the same way until both use one `debug.keystore`.
- Level 030 is not on `main`. For work at the office: branch `feat/world-02-batch-06`. `export_presets.cfg` (git-ignored) and this Mac's `debug.keystore` are needed there
  to build and install the QA app; carry them over by hand, never commit them.

## State 2026-12-22

- **Merged (2026-12-22, later than the notes below): Batch 04, 05 and 06 are on `main`, on the owner's word** (fast-forward). Before it, on this branch:
  full regression 634 pass, 0 fail, 1 skip; specs of 001-029 clean. Closeout reports and phase tags are not made yet.
- **Level 030 is built as a draft (2026-12-22): one long stage in five parts with a flag at every join, our own design** ([report](BATCH_06_DESIGN_GATE_REPORT.md) §7). It is the third draft: the first
  (three screens) was too easy for the owner, the second (five stages) was joined on the owner's word. **G14 approved for now on 2026-12-23, see above; the cards are open** (board 74 still shows the first draft).
  The owner played reference L30 while Claude recorded; only general ideas were used, nothing was measured for a rebuild.
- **The QA app on the OPPO now carries the home Mac's debug key** (2026-12-22, with the owner's word: the old one was removed, its 4 save files put back and
  compared). An install from the office Mac will fail the same way until both use one `debug.keystore`. The main app was not touched.
- **The owner's hand play of Batch 04, 05 and 06 is finished; no open remark. The owner approved G14 for Batch 04, 05 and 06 and the
  Batch 05 Research Gate on 2026-12-22. Left: the merge to `main` (04, 05, 06 in this order) and the closeout, on the owner's word.**
- Played and accepted today: 017·1–5, 018·1–2, 019·5, 020·2, 020·4, 020·5, 022·1–3, 024·5, 027·4–5.
- Changed today: 024·5 steers at 50 % (Batch 05 report §8.4); 020·4 lost its false column and its open joint (engine pictures, Batch 04 QA
  report §8.8); 027·4 and 027·5 tremble at 1.5 pt instead of 3 (this batch's report §2). 027·1–3 stay at 2.5 pt.
- The QA app on the phone holds this state (installed 2026-12-22, saves unchanged). The automated OPPO round was not repeated after today's changes: waived by the owner.
- Pencil: card 024·5 of board 72 redrawn in this branch's `.pen`.
- **Level 028 and 029 are released for work (owner, 2026-12-22); this lifts the stop of 2026-12-21.** Order: the owner plays the reference while Claude
  records, Claude analyses, then both levels are designed and built. Level 030 and later are not started.
  - **L28: recorded and measured, 5 / 5 stages** ([batch06_l28_measured.md](research/batch06_l28_measured.md)). **Built as a draft the same day, bot 5 / 5;
    OPPO bot run 5 / 5, owner's hand play done (028·3 skipped), no open remark; G14 approved by the owner 2026-12-22** ([report](BATCH_06_DESIGN_GATE_REPORT.md) §5). Cards on board 73, frame `fcTUA`.
  - New engine parts for L28, all off by default: thrust while Jump is held, a slow-down of Nib (S4), a room taller than the screen with a camera that follows (S5).
  - **Owner's order for 028·5: spikes close to the side walls may be added to make it harder.** Built (A1).
  - **L29: recorded and measured 5 / 5 ([batch06_l29_measured.md](research/batch06_l29_measured.md)), built as a draft the same day.** The owner's hand play is
    done; its one remark (size of the squares in 029·5) is fixed. **G14 approved for now** ("tạm duyệt", 2026-12-22). 026·5 keeps its 36 × 36 squares (owner, 2026-12-22). Report §6; cards on board 73, frame `o0wMQU`.
- **Pencil files (owner, 2026-12-22): two files, because GitHub refuses a file over 100 MB.** `design/level-devil.pen` (62 MB) holds the cards of Level 001-029 and
  stays the master of the components. **`design/level-devil-030-060.pen` (5.5 MB, made 2026-12-22) holds the cards of Level 030-060.** It is a copy without the old
  level boards; node ids are the same, so the card scripts and `Get("RAuQp")` / `P179g9` work in it unchanged (tried with 029·1 and 026·1). All 94 components and
  124 variables are there; the two "SM/Room" components sit in board `OEtoi`. Board 74 `p8pN8`, level frame 030 `n5hVJ` (`DEST_ID`): cards 030·1a–c (`Kw400`, `v6xkZe`, `yYVTd`).
  A change to a shared component has to be made in both files.

## State 2026-12-21 (history)

- **Hand play of 021–027 done (evening); two fixes built.** 024·5: no flight over two floors with a direction held; buttons of 022–024 as in 014·3
  (fixed on `feat/world-02-batch-05`, merged here; [Batch 05 report](BATCH_05_DESIGN_GATE_REPORT.md) §8.4). 026·1 and 026·2 were called OK stage by
  stage; 026·3–027·5 are accepted by the owner's word only ("Các màn còn lại có vẻ oke r"), the phone recorded no clear there. Level 026 and 027 have
  no buttons and did not change. **Left for the owner: feel 024·5 once more, then G14.**
- **Pencil:** the nine changed cards of board 72 (022·4, 023·1/2/4/5, 024·1/2/3/5) are redrawn in **this** branch's `.pen`; the file on the Batch 05
  branch still shows the old ones until this branch is merged. Its local renders (`design/review/batch05/`) are current on both.
- Branch `feat/world-02-batch-06`, started from the tip of `feat/world-02-batch-05` (`7623de9`). **Level 026 and 027 are drafts, built and
  cleared by the bot (10 / 10).** Full regression 605 tests, 0 fail, 1 skip (16:39, after the two fixes); `build_batch01.py 1-27 --check` clean.
- Level 028 was not to be started then (owner, 2026-12-21); lifted on 2026-12-22, see above.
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
5. Owner: play 024·5 again ([MANUAL_QA_L021_L027.md](MANUAL_QA_L021_L027.md) holds the verdicts of the other stages), then G14 for Batch 04, 05 and 06.
