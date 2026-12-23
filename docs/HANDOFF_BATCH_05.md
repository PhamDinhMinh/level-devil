# Batch 05 handoff: Level 021–025

> **2026-12-22: G14 and the Batch 05 Research Gate are approved by the owner** after the hand play. The owner waived a repeat of the automated OPPO round after that day's fixes. Merged to
> `main` the same day ([closeout](BATCH_04_06_CLOSEOUT_REPORT.md)). Older "open" notes below are history.

## State 2026-12-21 (read this first)

- **Hand play done, two fixes built (2026-12-21, evening).** The owner played 021–027 and asked for (1) 024·5: no flight over two floors when a
  direction is held after the bump (`control_rule.bump_run_scale`), (2) the buttons of 022–024 in the size and look of 014·3. Details, checks
  and verdicts: [BATCH_05_DESIGN_GATE_REPORT.md](BATCH_05_DESIGN_GATE_REPORT.md) §8.4. 2026-12-22: the owner played 024·5
  again, fine, and asked for 50 % steering instead of 40 %: built, with the near edges of floors 4 and 7 moved 16 pt so that one jump is still one floor.
- **Level 021–025: all five are drafts, built and cleared by the bot (25 / 25).** Commits on this branch: `b9be418` (022), `8971d96`
  (023), `ba4a8ad` (024), `72eeb4d` (025 and the 023·2 bypass fix), `f0aa48b` (full regression in ≈ 100 s), `4320c01` (QA install keeps
  the saves). Full regression 580 tests, 0 fail, 1 skip; `build_batch01.py 1-25 --check` clean.
- Report with every added trap, the choices to review and the checks: [BATCH_05_DESIGN_GATE_REPORT.md](BATCH_05_DESIGN_GATE_REPORT.md) §8.
  Hand-play list: [BATCH_05_OPPO_CHECKLIST.md](BATCH_05_OPPO_CHECKLIST.md). **G14 is open. No merge to `main`.**
- **OPPO: automated round done 2026-12-21** ([BATCH_05_OPPO_QA_REPORT.md](BATCH_05_OPPO_QA_REPORT.md), covers 021–027 and 001–020): 135 / 135
  stages, 0 deaths, no blocker. Left: the owner's hand play, then G14. Two views near the Restart button (024·3, 023·3) are for the owner to judge.
- **The QA app's save on the phone was lost** on 2026-12-21: the installed QA app had the home Mac's debug key, and the install replaced it
  with its data before a copy had been made. It held QA progress only. `qa_app.py install`
  now copies saves and settings to `~/qaplay-runs/` first, checks every copy, compares after the install and puts back what changed; it
  stops when they cannot be read. Checked on a made-up phone (`tools/android/test_qa_app.py`, 7 / 7); on the OPPO
  `qa_app.py selftest-save` passed (2026-12-21 13:56, made-up data in a probe app of its own).
- **The main app was damaged by that install and is repaired (2026-12-21).** Its APK was gone while its record and data folder stayed; probable
  cause: adb's *incremental* install keeps an app on a mount that is lost when the system process restarts. With the owner's word the same APK of
  2026-12-16 was installed over it at 14:19 ([OPPO_ROUND_GUIDE.md](OPPO_ROUND_GUIDE.md) §4): same signature, same data folder, best times of 001–005
  equal to the copy of 16 December, 001–009 complete, 010 at 1 / 5; the owner looked and said it seems right. Death counts and settings could not be
  compared (the phone's map does not show deaths). The QA tools no longer use incremental installs, and stop while the main app is broken.
- **Pencil: done (2026-12-21, afternoon).** Pencil answered again: board 72 (`IoiJx`) holds all 25 cards, 021 redrawn with the cell
  movement. Level frames: 021 `TCX58`, 022 `gPIol`, 023 `jjUjm`, 024 `SE6rK`, 025 `GuUZM`. Saved, read back from disk, all 25 cards looked
  at, PNGs in `docs/screenshots/phase-4-5/design_gate/`.
- **Batch 06 (Level 026, 027) continues on `feat/world-02-batch-06`, started from the tip of this branch**: it needs this branch's engine
  work and the World 02 set-up, so Batch 05 has to be merged first (`docs/HANDOFF_BATCH_06.md` on that branch). A fix to Level 021–025 goes on
  this branch and is then merged into the other one.

## State 2026-12-20 (night, history)

- Branch `feat/world-02-batch-05`, from `feat/world-01-batch-04` at `2253caa` (dependency: report §1). Not merged to
  `main`. Batch 04 G14 and the Batch 05 Research Gate are still open.
- **Research:** reference L21 done, 5 / 5 stages ([research/batch05_l21_measured.md](research/batch05_l21_measured.md),
  43 R-IDs): S1 cleared by Claude; S2–S5 played by the owner and recorded passively (`b05_owner_c01–c02`). **Reference L22
  ("Bombs") done 2026-12-20, 5 / 5 stages** ([batch05_l22_measured.md](research/batch05_l22_measured.md), 41 R-IDs; owner's play, `b05_l22_c01–c03`,
  39 attempts, 33 trap deaths). **Reference L23 ("Bullets") done 2026-12-20, 5 / 5 stages**
  ([batch05_l23_measured.md](research/batch05_l23_measured.md), 44 R-IDs; `b05_l23_c01–c02`, 26 attempts, 21 trap deaths; Part 1
  movement). **Reference L24 ("Jumping") done 2026-12-20, 5 / 5 stages** ([batch05_l24_measured.md](research/batch05_l24_measured.md), 45 R-IDs;
  chunks `b05_l23_c03–c05`, 41 attempts, 36 deaths): in S1–S4 Nib jumps by himself and the Jump button does nothing; in S5 it
  works again. **Reference L25 ("Updown") done 2026-12-20, 5 / 5 stages** ([batch05_l25_measured.md](research/batch05_l25_measured.md), 35 R-IDs;
  chunks `b05_l23_c06–c07`, 31 attempts, 26 deaths; Part 1 movement). **Batch 05 research is complete (L21–L25).** **Reference L27 ("Rhythm", Batch 06) done
  2026-12-20, 5 / 5 stages** ([batch06_l27_measured.md](research/batch06_l27_measured.md), 40 R-IDs, 89 attempts, 84 deaths): a 1.20 s
  clock flips something in every stage; S5 swaps Left and Right (owner's note, confirmed). **Reference L26 ("Invert", Batch 06) done 2026-12-20,
  5 / 5 stages** ([batch06_l26_measured.md](research/batch06_l26_measured.md), 46 R-IDs, 46 attempts, 41 deaths): gravity points up for the whole
  level; S4 walks at 61 px/s; S5 has portals. L28 is not recorded. Chunks `b05_owner_c03…c06` recorded the owner playing our
  own game (Green Kingdom, Level 010): not research material, not analysed.
- **Design (owner's request 2026-12-19 late, read as Level 021):** Level 021 "The Room Moves" is a Design Gate
  **draft**: spec `tools/levels/batch05/l021.py`, 5 / 5 stages generated and cleared by the bot, engine options and
  `PuppetBlocks`, suites 34 (s3, s4, s5). Report: [BATCH_05_DESIGN_GATE_REPORT.md](BATCH_05_DESIGN_GATE_REPORT.md);
  tables: [BATCH_05.md](BATCH_05.md). World 02 stays unreleased (Coming Soon in the runner).
- Cards: `design/specs/l021.*`; Pencil board 72 (`IoiJx`, level frame `TCX58`) drawn, exported
  (`docs/screenshots/phase-4-5/design_gate/`) and committed; local renders `design/review/batch05/l021/`.
- Captures and attempt log: `~/qaplay-runs/batch05/` (local only, not in git). The recorder has stopped (2026-12-20,
  20:04); all 15 chunks `b05_l23_c01–c15` are on the home Mac and pass `gzip -t`. The OPPO's `svc power stayon` is back to `false`,
  and no `qp_b05*` folder was left in its `/data/local/tmp`.

## Plan agreed with the owner (2026-12-20, evening)

- **That evening, on the home Mac:** **done** — the owner played reference L23–L27; each is analysed, written up in
  `docs/research/` and pushed. Research only, no design.
- **Next day, on the office Mac:** pull this branch, read this file, then design Level 022 onward from the research docs.
  The videos stay on the home Mac (`~/qaplay-runs/`, not in git), so the research docs must stand on their own. Needs
  Godot 4.7.2, Pencil, and the Android tools for device checks; the QA app there may need an uninstall first (other
  debug key).

## Next (written 2026-12-20; items 2–5 are replaced by the state above)

1. Owner: Batch 04 G14; the Batch 05 Research Gate (L21 part); a look at the Level 021 draft (report §2).
   Owner's hand play 2026-12-20 (report §6): traps fine; **movement differs from the reference** (F2, measured:
   reference L21 walks ≈ 137 px/s and climbs by straight 48-px cell hops; ours is P-S2). **Owner
   decided 2026-12-20: option A** (report §6): cell movement in Level 021 only, P-S2 everywhere else (L22 moves like
   Part 1). **Implemented** (`ControlRule.cell_hop`, 021·1–4; clocks re-timed, report §2.1); the owner
   played it again the same day: "L21 ổn rồi" (accepted; G14 still open).
   Level 022 decisions (same day): S2's cage stays as in the reference, S5 keeps its full difficulty; the aim is harder
   than the reference ([research/batch05_l22_measured.md](research/batch05_l22_measured.md), "Owner's decisions").
2. Pencil (done 2026-12-21): board 72 still showed 021·1–4 with the old movement; re-place the cards from `design/specs/l021.pencil.js`,
   re-export the PNGs, owner saves (Cmd+S), then commit. A changed card is re-placed in frame `TCX58` (Delete the old card, `R21.card`, Move to its index).
3. Device: replay done 2026-12-20 (OPPO, cell movement, 5 / 5, 0 deaths, fps 58.7–59.8, report §5). Owner's Manual QA:
   `ANDROID_SERIAL=192.168.1.2:5555 python3 -I tools/android/qa_app.py open 21 [S]` (QA app, World 02 override
   `WorldRegistry.allow_unreleased`, autoplay only; the owner's QA save is untouched).
4. Research L21–L25 is done: next is the design of Level 022, then 023–025, from the research docs (owner's decisions for Level 022 above).
   Level 024 needs a new control rule (auto-jump), see its research doc.
5. Batch 06 is researched for L26 and L27 only; its design does not start before Batch 05. Likely new rules (inference): gravity up and
   a portal (L26), a timed speed flip and a timed Left/Right swap (L27).
6. Open check: the reference game's map should show 970 deaths after L27 (886 before, 84 counted); the owner reads it before playing on.

## Resume the research

1. `adb connect 192.168.1.2:5555`; `adb shell wm dismiss-keyguard` (swipe lock, no PIN); open the reference app, Part 2
   map (arrow bottom right; answer "NO" to the "New levels" pop-up), the door with the arrow.
2. Passive recording: `QAPLAY_DIR=~/qaplay-runs/batch05 ANDROID_SERIAL=192.168.1.2:5555 python3 -I
   tools/research/recorder.py b05_owner 240 45` (stop file `~/qaplay-runs/batch05/b05_owner.STOP`). No Godot run
   while recording (it restarts adb). Stop the recorder as soon as the owner leaves the reference game.
3. Analysis: `scan.py CHUNK 1000` → overview, `slice.py`, `qaplay.py track RUN --every 3 --crop …` (text is cheaper
   than sheets); one agent per stage worked well for L21 S3–S5.
