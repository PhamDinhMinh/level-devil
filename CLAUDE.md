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

## Switches (công tắc): one design for every level (owner, 2026-12-23; do not ask again)

- Model: the small nub under the ceiling of 021·5. A plain piece of the terrain with one narrower dark row on the side away from it, **no mint cap**; the same on a floor,
  a ceiling and a wall. `SunsetMint.draw_switch` draws it for every nub that is not solid.
- **24 × 12, on a wall 12 × 24** (Level 022 on; earlier levels keep their approved sizes). `nub=True`, `solid=False`, `crush=False`, `nub_base` toward its terrain; pressed it sinks 6,
  half stays out. A hidden one slides out of the terrain. It stands at least 24 pt from the end of its floor and does not go down long before Nib is there.
- Never take size or look from the reference game. Before a new level is shown, compare with [button_standard.png](docs/screenshots/button_standard.png) (top: out, bottom: pressed). Suite 35 checks every level.
- Other shared pieces likewise: cannons and bullets as in Level 023, teleport squares 40 × 40 (only 026·5 keeps 36 × 36).

## Current state (update at each checkpoint)

- **On `main` (2026-12-22): Level 001–029.** 001–015 frozen. G14 approved for 016–028, 029 approved for now. World 02 and 03 stay unreleased (Coming Soon).
- **On `feat/world-02-batch-07` only:** Level 030 (one long stage in five parts), 031 and 032, all approved for now (owner, 2026-12-23). Merge on the owner's word.
  Read [HANDOFF_BATCH_07.md](docs/HANDOFF_BATCH_07.md) first; for 030 [HANDOFF_BATCH_06.md](docs/HANDOFF_BATCH_06.md).
- **From Level 033 (owner, 2026-12-23): no stop at the design gate.** The owner plays the reference, Claude records, measures, designs and builds in one go, then reports once.
- **Level 033–036 (Batch 08) are built as drafts, 5 / 5 stages each** (2026-12-23), on the same branch: read [HANDOFF_BATCH_08.md](docs/HANDOFF_BATCH_08.md). OPPO bot run 20 / 20. Open: the owner's hand play.
- **Level 037 (5 / 5 stages) and 038 (one long stage in five parts, no flags: the owner took them out on 2026-12-24, a death starts it from the beginning; Batch 09) are built as drafts** (2026-12-24), same branch, pushed: read [HANDOFF_BATCH_09.md](docs/HANDOFF_BATCH_09.md). New: slopes in the terrain. OPPO bot run 033–038 26 / 26. Open: the owner's hand play.
- **Level 039 (gravity by the clock) and 040 (several Nibs on one set of buttons; Batch 10) are built as drafts, 5 / 5 stages each** (2026-12-24), same branch: read [HANDOFF_BATCH_10.md](docs/HANDOFF_BATCH_10.md). Open: the owner's hand play.
- **Level 041 (Nib runs by himself, one button; Batch 11, the first level of World 03) is built as a draft, 5 / 5 stages** (2026-12-24), same branch: read [HANDOFF_BATCH_11.md](docs/HANDOFF_BATCH_11.md). OPPO bot run 5 / 5. Open: the owner's hand play.
- **Level 042 (a small block that walks through the room: step, clock, lift, and in the last stage it kills; Batch 12) is built as a draft, 5 / 5 stages** (2026-12-24), same branch, pushed: read [HANDOFF_BATCH_12.md](docs/HANDOFF_BATCH_12.md). OPPO bot run 5 / 5. Open: the owner's hand play.
- **Level 043 (Nib hardly weighs anything), 044 (old arcade games), 045 (the game itself is broken) and 046 (a climb, nothing kills) are built as drafts, 5 / 5 stages each** (2026-12-24, Batch 13–16), same branch: read the handoffs [13](docs/HANDOFF_BATCH_13.md), [14](docs/HANDOFF_BATCH_14.md), [15](docs/HANDOFF_BATCH_15.md), [16](docs/HANDOFF_BATCH_16.md). OPPO bot run 043–046 20 / 20. Pushed. Open: the owner's hand play.
- **046 is the last level of the reference** ("To Be Continued…"): there is nothing more to record. Owner's rule from Level 44 (2026-12-24): no stage that is only learnt by heart; leave at least two ways.
- **Closeout** of Batch 04, 05, 06: [BATCH_04_06_CLOSEOUT_REPORT.md](docs/BATCH_04_06_CLOSEOUT_REPORT.md). 04 and 05 can be closed; 06 waits for 030.
- **Pencil is up to date (2026-12-24):** 030–046 on boards 74 to 84 of `design/level-devil-030-060.pen`; the 25 cards with the new switch look redrawn in `design/level-devil.pen`.
- **Hand play of 2026-12-24** went from 033 to 037 and stopped at 038; changed on the owner's word: 035·3, 036·3, 043·1. 035·3 and 036·3 are not on the phone yet: end of [HANDOFF_BATCH_08.md](docs/HANDOFF_BATCH_08.md).
- **Owed:** the owner's hand play of 031·3–5, 032 and 038–046;
  the owner's decision on 031·5 (upper balls under the pause and restart buttons).
- **World 01 QA (Phase 4.5)** started 2026-12-23: [WORLD_01_QA_STATUS.md](docs/WORLD_01_QA_STATUS.md).
- **Store (Phase 6):** `python3 -I tools/android/store_export.py build` makes and checks the clean APK (W01-027 … W01-029); licence screen in Settings (W01-030). AAB and signing open
  ([backlog](docs/WORLD_01_POLISH_BACKLOG.md)).
- Owner's rules: the squares of 026·5 stay 36 × 36 (2026-12-22); L21's cell movement is a rule of 021·1–4 only (2026-12-20). Cards: 001–029 in `design/level-devil.pen`, 030–060 in the second file.
- The two Macs have different debug keys; the QA app on the OPPO carries the home Mac's (`MacBook-Pro-cua-MAC-2`) since 2026-12-24 18:29. `batch_report.py` rewrites device results from local files: run it on the Mac that holds them.
- History: `docs/HANDOFF_BATCH_04.md`, `docs/HANDOFF_BATCH_05.md`, `docs/SESSION_CONTINUITY_NOTES.md`. Captures: `~/qaplay-runs/` (local only). Reply to the owner in Vietnamese.
