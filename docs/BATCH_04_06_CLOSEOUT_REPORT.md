# Batch 04, 05 and 06 (Level 016–030): closeout report

Written 2026-12-23 for the owner. Numbers are taken from the reports named in each row; nothing was measured again for this report except §4.

## 1. Result

| Batch | Levels | Design Gate G14 | On `main` | Closeout |
|---|---|---|---|---|
| 04 (Phase 4.4, completes World 01) | 016–020 | approved 2026-12-22 | since 2026-12-22 | **ready to close**, tag `phase-4.4-complete` on `c7f6d06` |
| 05 | 021–025 | approved 2026-12-22, with the Research Gate | since 2026-12-22 | **ready to close**, tag `batch-05-complete` on `34af4d7` |
| 06 | 026–030 | 026–028 approved 2026-12-22; 029 and 030 approved **for now** | 026–029 since 2026-12-22; **030 not merged** | **open**, see §3; no tag yet |

The merge was a fast-forward to `7e73189`; before it the full regression had 634 pass, 0 fail, 1 skip, and the specs of 001–029 were clean.
Batch 05 has no phase number: Phase 4.5 is the World 01 QA in the [roadmap](DEVELOPMENT_ROADMAP.md) (the picture folder `phase-4-5` is only a folder name).

## 2. Evidence

| Item | Batch 04 | Batch 05 | Batch 06 |
|---|---|---|---|
| Stages | 25 | 25 | 21 (030 is one long stage in five parts) |
| Bot on the OPPO | 25 / 25, 0 deaths, 59.4 fps on average, lowest 58.1 | 25 / 25, 0 deaths (in the round of 021–027: 59.4 on average, lowest 58.5) | 026–027 10 / 10, 028 5 / 5, 029 5 / 5, 030 twice the whole way; 0 deaths, 58–60 fps |
| Owner's hand play | done 2026-12-22 | done 2026-12-22 | 026–029 done (028·3 skipped at the owner's request); 026·3–027·5 accepted by word, no clear recorded; 030 accepted for now |
| Last full regression in the batch | 523 tests, 0 failed | 586 tests, 0 failed | 648 pass, 0 failed, 1 skip |
| Cards in Pencil | board 71 | board 72 | board 73 (026–029); **030 owed** |
| Reports | [design gate](BATCH_04_DESIGN_GATE_REPORT.md), [OPPO](BATCH_04_OPPO_QA_REPORT.md) | [design gate](BATCH_05_DESIGN_GATE_REPORT.md) §8, [OPPO](BATCH_05_OPPO_QA_REPORT.md) | [design gate](BATCH_06_DESIGN_GATE_REPORT.md) |

Not repeated: the automated OPPO round of 016–027 after the fixes of 2026-12-22 (020·4, 024·5, 027·4–5). The owner waived it that day.

## 3. What keeps Batch 06 open

1. The final word of the owner on 029 and 030 (both "for now").
2. The merge of 030 to `main`.
3. The cards of 030 in Pencil: board 74 still shows the first draft; the 11 new cards are in `design/review/batch06/l030/`.

## 4. State of the branch on the day of this report

Branch `feat/world-02-batch-07` (contains all of `main`), full regression: **660 pass, 0 fail, 1 skip** (661 tests, 155.9 s, 2026-12-23, home Mac, branch `feat/world-02-batch-07`); specs of 001–032 clean.
The skip is the soak, which only runs on request. The two tags are made on the home Mac and wait for the owner before they are pushed.

## 5. Carried forward

- Phase 4.5, the World 01 QA: [WORLD_01_QA_STATUS.md](WORLD_01_QA_STATUS.md).
- Store items W01-027 to W01-030: [WORLD_01_POLISH_BACKLOG.md](WORLD_01_POLISH_BACKLOG.md).
