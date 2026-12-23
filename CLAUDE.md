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

- **2026-12-22: Batch 04, 05 and 06 (Level 016-029) merged to `main` on the owner's word** (fast-forward, full regression 634 pass / 0 fail / 1 skip,
  specs of 001-029 clean). G14 approved for 016-028; Level 029 approved for now ("tạm duyệt"). World 02 stays unreleased (Coming Soon).
  Not done: closeout reports and phase tags for these batches. The squares of 026·5 stay 36 × 36 (owner, 2026-12-22).
- **Level 030 is a third draft on `feat/world-02-batch-06`** (2026-12-22; the last level of Batch 06): one long stage in five parts (106 s) with a real flag at every
  join, our own design, no reference layout. The owner asked to join the five stages of the second draft (`6bff3ac`). Cards go in
  `design/level-devil-030-060.pen` (Level 030–060; 001–029 stay in `level-devil.pen`); board 74 still shows the first draft.
  **G14 approved for now (owner, 2026-12-23). Part 2 made harder the same day (owner: too easy;
  [report](docs/BATCH_06_DESIGN_GATE_REPORT.md) §7.4), regression 648 / 0. On the OPPO, bot run 2 / 2. Accepted for now by the owner. Owed: the cards of board 74.**
- **Batch 07 (Level 031, 032) on `feat/world-02-batch-07`** (2026-12-23): both designs approved by the owner; both built (regression 659 / 0), bot run on the OPPO 10 / 10, **G14 approved for now (owner, 2026-12-23)**. Owed: the cards of 031, 032. Read [HANDOFF_BATCH_07.md](docs/HANDOFF_BATCH_07.md) first.
- For 030 read [HANDOFF_BATCH_06.md](docs/HANDOFF_BATCH_06.md) first.
- Phase 4.3 Batch 03 (Level 011–015) closed 2026-12-18, tag `phase-4.3-complete`
  ([PHASE_4_3_CLOSEOUT_REPORT.md](docs/PHASE_4_3_CLOSEOUT_REPORT.md)). Level 001–015 frozen.
- L21's cell movement is a rule of 021·1–4 only (owner, 2026-12-20).
- Phase 6 store debt: W01-027 … W01-030 ([backlog](docs/WORLD_01_POLISH_BACKLOG.md)). History: `docs/HANDOFF_BATCH_04.md`,
  `docs/HANDOFF_BATCH_05.md`, `docs/SESSION_CONTINUITY_NOTES.md`. Captures: `~/qaplay-runs/` (local only). Reply to the owner in Vietnamese.
