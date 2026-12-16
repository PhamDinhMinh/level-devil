# Batch 03 · Levels 011–015

One file per batch (Phase 4.2.1). Sections between `generated` markers are written by
`python3 tools/levels/batch_report.py <A-B> --doc docs/BATCH_03.md`: never edit them by hand. Edit the
spec (`tools/levels/batch*/lNNN.py`) or rerun the tests, then regenerate. `--check` fails when the
doc no longer matches the spec and the latest runs.

Rules live in one place and are linked, not repeated: [CLAUDE.md](../CLAUDE.md) (no cloud storage, git),
[LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md) (Reference-first, VTC, gates),
[templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

## Research notes (hand-written)

Not started: reference L11–L15 are played on the OPPO (`com.unept.leveldevil`, save at L11). Attempt log:
`docs/research/batch03_attempts.jsonl`; field notes: `docs/research/batch03_field_notes.md`.

## Overview

<!-- generated:begin overview -->
<!-- generated:end overview -->

## Reference → ours (R/A mapping)

<!-- generated:begin mapping -->
<!-- generated:end mapping -->

## Solutions and wrong routes

<!-- generated:begin routes -->
<!-- generated:end routes -->

## Evidence (tests, device, validator)

<!-- generated:begin evidence -->
<!-- generated:end evidence -->

## Feasibility probes (report only)

<!-- generated:begin feasibility -->
<!-- generated:end feasibility -->

## Decisions (hand-written)

<!-- Owner decisions and their dates; design reasoning the spec "decisions" lines do not carry. -->

## Handoff (hand-written)

Branch `feat/world-01-batch-03` from `main` `bd5fd33` (tag `phase-4.2.1-complete`). Phase 4.3 started 2026-12-16 14:08.

Order: Research (device) → engine gaps (fixtures + tests) → 25 specs with `map` / `wrong` / `why` → generator checks,
bot, wrong routes, feasibility probes, `CEILING_REACH` → generated Pencil cards (new frame) → this doc →
**Design Gate (owner)**. Draft stages are not merged into a production build before approval.

**2026-12-16 14:09 — blocked:** the OPPO is at 1 % battery and not charging; research cannot start until it is charged.

## Production timing (Phase 4.3, measured)

| Step | Start | End | Wall time | Notes |
|---|---|---|---|---|
| Phase 4.2.1 closeout (fix 006·4, QA, merge, tag) | 13:5x | 14:08 | — | before Batch 03 |
| Research L11–L15 (device) | 14:09 | — | — | blocked 14:09–14:18: phone battery 1 % |
| L11 S1–S2 played by Claude (scripted, QaPlay + sync) | 14:18 | 14:35 | 17 min | S1 cleared in 7 tries; S2 10 tries failed → owner |
| L11 S2–S5 + L12 played by the owner, recorded passively | 14:40 | 15:07 | 27 min | owner clears; Claude sends no input |
| Pull + first analysis L11 + L12 | 14:57 | 15:20 | 23 min | 10 min of capture ≈ 9 GB raw; pull via on-phone gzip (≈ 6 min) |
| Owner decision: research by owner play + passive recording | 15:22 | — | — | faster than scripted play |
| Offline: measured research L11 + L12 (frame tracking, 2 agents in parallel) | 15:24 | 15:50 | ≈ 26 min | L11 ≈ 16 min, L12 ≈ 21 min |
| Engine: saw blade, bumper, flight rule + suite 31 (in parallel) | 15:25 | 15:56 | ≈ 31 min | full regression 421 tests green |
| Draft specs L011 + L012 (2 agents in parallel) | 15:56 | 16:44 | ≈ 48 min | L011 ≈ 36 min, L012 ≈ 48 min; bots clear all 10 stages |
| Engine fixes found by the drafts (restart, airborne door, patrol phase, validator) | 16:45 | — | — | |
