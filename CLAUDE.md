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

- Phase 4.3 Batch 03 (Level 011–015) **closed 2026-12-18**: owner approved G14 and the closeout, `main` `db75614`,
  tag `phase-4.3-complete` ([PHASE_4_3_CLOSEOUT_REPORT.md](docs/PHASE_4_3_CLOSEOUT_REPORT.md)). Level 001–015 frozen.
- Phase 4.4 Batch 04 (Level 016–020, completes World 01) on `feat/world-01-batch-04`: Design Gate ready, **G14 waits for
  the owner**. 2026-12-19: owner's P1–P3 applied (018·3 stub 0.5 s, 020·4 crushing niche, 016·5 unchanged); full
  regression 514 / 0; **automated OPPO pass done**: 25 / 25 and 100 / 100 with 0 deaths, ≥ 56.9 fps, PSS flat
  ([BATCH_04_OPPO_QA_REPORT.md](docs/BATCH_04_OPPO_QA_REPORT.md)). Next: owner's Manual QA (10 stages, report §6), then
  G14. Board 71 cards 018·3 / 020·4 and their PNGs still to redraw in Pencil. Not merged to `main`; Level 021 not
  started. Phase 6 store debt: W01-027 … W01-030. Read `docs/HANDOFF_BATCH_04.md` first, then
  `docs/SESSION_CONTINUITY_NOTES.md`, `docs/BATCH_04.md`. Captures: `~/qaplay-runs/` (local only). Reply to the owner in Vietnamese.
