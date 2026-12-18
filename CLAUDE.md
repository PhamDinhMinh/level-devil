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

- Phase 4.3 Batch 03 (Level 011–015) on `feat/world-01-batch-03`: DRAFT, **Design Gate not passed**, no merge to
  `main`, no Level 016. 2026-12-18: owner decisions applied (011·4 low tunnel, 012·3 pedestal tests), device replay
  25/25, difficulty probe (`docs/BATCH_03_DIFFICULTY.md`: 16 BALANCED, 9 manual review incl. 011·2), 013·4 HUD chip
  fix, Pencil board 70 synced and saved; owner manual QA 9 / 9 OK (no gameplay change). Open: owner approval of
  Design Gate G14 and the "5 looks like S" font decision (top card of `docs/HANDOFF_BATCH_03.md`; read it first, then
  `docs/SESSION_CONTINUITY_NOTES.md`, `docs/BATCH_03.md`). Reply to the owner in Vietnamese.
