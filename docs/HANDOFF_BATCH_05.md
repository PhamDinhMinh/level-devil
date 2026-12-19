# Batch 05 handoff: Level 021–025

## State 2026-12-20 (night)

- Branch `feat/world-02-batch-05`, from `feat/world-01-batch-04` at `2253caa` (dependency: report §1). Not merged to
  `main`. Batch 04 G14 and the Batch 05 Research Gate are still open.
- **Research:** reference L21 done, 5 / 5 stages ([research/batch05_l21_measured.md](research/batch05_l21_measured.md),
  43 R-IDs): S1 cleared by Claude; S2–S5 played by the owner and recorded passively (`b05_owner_c01–c02`). L22–L25
  not researched: the phone was not available after L21. Chunks `b05_owner_c03…c06` recorded the owner playing our
  own game (Green Kingdom, Level 010): not research material, not analysed.
- **Design (owner's request 2026-12-19 late, read as Level 021):** Level 021 "The Room Moves" is a Design Gate
  **draft**: spec `tools/levels/batch05/l021.py`, 5 / 5 stages generated and cleared by the bot, engine options and
  `PuppetBlocks`, suites 34 (s3, s4, s5). Report: [BATCH_05_DESIGN_GATE_REPORT.md](BATCH_05_DESIGN_GATE_REPORT.md);
  tables: [BATCH_05.md](BATCH_05.md). World 02 stays unreleased (Coming Soon in the runner).
- Cards: `design/specs/l021.*` and local renders `design/review/batch05/l021/*.png`. **Pencil board 72 is not drawn**:
  the Pencil app stopped answering the local tool; a first "create board 72" call timed out and may have left an
  empty board 72 at x 26984 in the open document. Check it before drawing.
- Captures and attempt log: `~/qaplay-runs/batch05/` (local only, not in git). The recorder has stopped. The OPPO's
  `svc power stayon` was set to `true` for the recording: set it back to `false` when the phone is connected again.
  A part of chunk c06 may still sit on the phone in `/data/local/tmp/qp_b05_owner_c06`: do not delete without the owner.

## Next

1. Owner: Batch 04 G14; the Batch 05 Research Gate (L21 part); a look at the Level 021 draft (report §2).
2. Pencil: check the document for an empty board 72, then place the five cards (one per `execute`:
   `var DEST_ID="<level frame>";` + `design/specs/l021.pencil.js` filtered to one stage), export, owner Cmd+S, commit
   the `.pen` on its own.
3. Device: unlock Level 021 in the QA app and replay (`qa_app.py play 21`), then the owner's Manual QA.
4. Research L22–L25 when the phone is free (owner plays, Claude records passively, as for L21).

## Resume the research

1. `adb connect 192.168.1.2:5555`; `adb shell wm dismiss-keyguard` (swipe lock, no PIN); open the reference app, Part 2
   map (arrow bottom right; answer "NO" to the "New levels" pop-up), door 6 (L22).
2. Passive recording: `QAPLAY_DIR=~/qaplay-runs/batch05 ANDROID_SERIAL=192.168.1.2:5555 python3 -I
   tools/research/recorder.py b05_owner 240 45` (stop file `~/qaplay-runs/batch05/b05_owner.STOP`). No Godot run
   while recording (it restarts adb). Stop the recorder as soon as the owner leaves the reference game.
3. Analysis: `scan.py CHUNK 1000` → overview, `slice.py`, `qaplay.py track RUN --every 3 --crop …` (text is cheaper
   than sheets); one agent per stage worked well for L21 S3–S5.
