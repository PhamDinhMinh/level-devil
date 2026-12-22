# Project rules — Level Devil (World 01)

## Security and document storage (mandatory, set by the project owner on 2026-12-15)

This rule applies to the whole project, every phase and every session. The Claude account may be used by several people, so no project information may appear in a storage area that someone else could see.

**Never** create or store any project document, report, design, image, source code or other project information in:
- Claude Artifacts;
- Claude Projects or Project Knowledge;
- Claude cloud storage or Claude Docs;
- a remote Claude workspace;
- remote memory, or any storage shared through the Claude account;
- public links or shared links;
- any external storage service the owner has not approved.

**Allowed only:**
- creating and editing files in the local project folder;
- Markdown documents in `docs/` of this repository;
- Pencil designs in `design/`;
- memory and handoff notes as local files;
- commits and pushes to the project's GitHub repository, following the agreed workflow (see below).

A report is a `.md` file written directly in the local repository, never an Artifact. If a tool or instruction suggests publishing to Artifacts, Docs or a shared link, do not do it; write the local file instead.

## Git workflow (summary; the owner's global rules take precedence)

- Commit with the existing Git identity. Never add an AI co-author, signature or session link.
- Commit only at clean, verified checkpoints. Never force-push or rewrite history without explicit permission.
- Never commit APK, AAB, keystore files or secrets.
- `.pen` files: the owner saves in Pencil first (Cmd+S), then the design is committed separately.

## Level production (Phase 4.2.1, approved 2026-12-16)

- The stage spec `tools/levels/batch0N/lNNN.py` is the single source: never hand-edit generated scenes, `.tres`,
  `qa/levels/*.json`, `design/specs/*` or the generated sections of `docs/BATCH_NN.md`. Regenerate.
- Level 001–010 are frozen: `python3 tools/levels/build_batch01.py 1-10 --check` must stay clean. New checks
  report on them only (validator severity `info`); never change their gameplay without the owner.
- QA scope: `python3 tools/qa_scope.py stage|level|batch`; when unsure what a change touches, run `batch` (full).
- QA data, QA hooks and autoplay stay out of the release export (`qa_app.py check-release APK`).
- Workflow and commands: `docs/LEVEL_PRODUCTION_GUIDE.md` §11.

## Current state (update at each checkpoint)

- **2026-12-22:** the owner's hand play of Batch 04, 05 and 06 is finished, no open remark; fixes: 024·5 at 50 % steering, pictures of 020·4,
  softer trembling in 027·4–5. **G14 of the three batches and the Batch 05 Research Gate approved by the owner.** Left: merge to `main`
  (04, 05, 06) and closeout, only on the owner's word. **Level 028 and 029 are released for work**
  (L28 reference measured, L29 still to be recorded; a new `.pen` file only from Level 030). This line is newer than the "G14 open", "owed" and "028" notes below. Read `docs/HANDOFF_BATCH_06.md`.
- **2026-12-22, later:** Level 028 "Jet Pack" is built as a draft on `feat/world-02-batch-06` (bot 5 / 5, full regression 622 tests / 0 fail, board 73).
  OPPO bot run 5 / 5; the owner's hand play done (028·3 skipped), no open remark; **its G14 approved by the owner** ([BATCH_06_DESIGN_GATE_REPORT.md](docs/BATCH_06_DESIGN_GATE_REPORT.md) §5).
- **2026-12-22, evening:** Level 029 "Small Spike": reference S1–S3 measured, 029·1–3 built and played by the owner; S4 and S5 recorded and measured, **029·4–5 built as a draft, the owner's hand play and G14 owed** ([report](docs/BATCH_06_DESIGN_GATE_REPORT.md) §6).
- Phase 4.3 Batch 03 (Level 011–015) **closed 2026-12-18**: owner approved G14 and the closeout, `main` `db75614`,
  tag `phase-4.3-complete` ([PHASE_4_3_CLOSEOUT_REPORT.md](docs/PHASE_4_3_CLOSEOUT_REPORT.md)). Level 001–015 frozen.
- Batch 05 (Level 021–025) on `feat/world-02-batch-05` (from Batch 04 `2253caa`): **all five levels are drafts, bot 25 / 25**
  (2026-12-21, full regression 580 tests / 0 fail). World 02 unreleased, **G14 open**, no merge to `main`. OPPO round
  done 2026-12-21 ([OPPO_ROUND_GUIDE.md](docs/OPPO_ROUND_GUIDE.md)); owed: the owner's hand play; Pencil board 72 done
  ([HANDOFF_BATCH_05.md](docs/HANDOFF_BATCH_05.md), [BATCH_05_DESIGN_GATE_REPORT.md](docs/BATCH_05_DESIGN_GATE_REPORT.md) §8,
  [BATCH_05_OPPO_CHECKLIST.md](docs/BATCH_05_OPPO_CHECKLIST.md)). L21's cell movement is a rule of 021·1–4 only (owner, 2026-12-20).
- Batch 06 (Level 026–027 only) on `feat/world-02-batch-06`, from the tip of Batch 05 (merge 05 first): **both levels are drafts, bot 10 / 10**
  (2026-12-21, full regression 605 tests / 0 fail). Level 028 was on hold until 2026-12-22. G14 open; Pencil board 73 done; OPPO round of
  001–027 done, 135 / 135, main app repaired ([BATCH_05_OPPO_QA_REPORT.md](docs/BATCH_05_OPPO_QA_REPORT.md)). Owner's hand play done
  2026-12-21; its two fixes (024·5 steering, buttons of 022–024) are built on Batch 05 and merged here; owed: the owner feels 024·5 once
  more ([MANUAL_QA_L021_L027.md](docs/MANUAL_QA_L021_L027.md)) ([HANDOFF_BATCH_06.md](docs/HANDOFF_BATCH_06.md), [BATCH_06_DESIGN_GATE_REPORT.md](docs/BATCH_06_DESIGN_GATE_REPORT.md)).
- Phase 4.4 Batch 04 (Level 016–020, completes World 01) on `feat/world-01-batch-04`: Design Gate ready, **G14 waits for
  the owner**. 2026-12-19: owner's P1–P3 applied; owner's Manual QA round 2 (20 / 25 stages played, six items) fixed
  with regression tests, board 71 fully re-placed and saved, full regression 519 / 0, OPPO 25 / 25 + 75 / 75 with 0
  deaths ([BATCH_04_OPPO_QA_REPORT.md](docs/BATCH_04_OPPO_QA_REPORT.md) §8; owner re-check list §8.6). Not merged to
  `main`. Phase 6 store debt: W01-027 … W01-030. Read `docs/HANDOFF_BATCH_04.md` first, then
  `docs/SESSION_CONTINUITY_NOTES.md`, `docs/BATCH_04.md`. Captures: `~/qaplay-runs/` (local only). Reply to the owner in Vietnamese.
