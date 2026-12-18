# Batch 04 · Levels 016–020

One file per batch (Phase 4.2.1). Sections between `generated` markers are written by
`python3 tools/levels/batch_report.py <A-B> --doc docs/BATCH_04.md`: never edit them by hand. Edit the
spec (`tools/levels/batch*/lNNN.py`) or rerun the tests, then regenerate. `--check` fails when the
doc no longer matches the spec and the latest runs.

Rules live in one place and are linked, not repeated: [CLAUDE.md](../CLAUDE.md) (no cloud storage, git),
[LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md) (Reference-first, VTC, gates),
[templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

## Research notes (hand-written)

Phase 4.4 (owner, 2026-12-18): reference L16–L20 → our Level 016–020, 25 stages; **completes World 01**.
Reference-first, Additive Difficulty Upgrade; VTC; no shortcut past a required trap; no softlock; Level 001–015
gameplay frozen. Nothing is built before the Research Gate and the Design Gate (owner).

Method (as Batch 03, owner 2026-12-18): the **owner plays** the reference game (`com.unept.leveldevil`) on the
OPPO; Claude records **passively** (`tools/research/recorder.py`, wait-only QaPlay: no tap, key or ADB input) and
analyses each level **as soon as the owner moves on to the next one**. Claude does not re-research what Batch 01–03
already verified (physics P-S2, camera REF, HUD, the Batch 03 mechanics: saws, bumpers / stubs, flight, gravity flip,
physics rooms, wrap rooms); it only measures what is new or different in L16–L20. UNKNOWN stays UNKNOWN: no guessing.

Captures: `~/qaplay-runs/batch04/` (outside the repo, never in git or a cloud drive); inventory
[research/batch04_captures.md](research/batch04_captures.md); field log
[research/batch04_field_notes.md](research/batch04_field_notes.md); measured notes `research/batch04_lNN_measured.md`
(one per level, written during the session).

**Research status (2026-12-18, prepared, not started)**

| Level | Played (who cleared) | Video | Measured notes | Spec | Engine | Tests |
|---|---|---|---|---|---|---|
| 016 | – | – | – | – | – | – |
| 017 | – | – | – | – | – | – |
| 018 | – | – | – | – | – | – |
| 019 | – | – | – | – | – | – |
| 020 | – | – | – | – | – | – |

Session rules from Batch 03 (do not relearn): start each capture with the game already in **landscape** (L13 S1–S4
were lost to a portrait capture); 240 s chunks; no Godot run while recording (it restarts adb and drops the Wi-Fi
link); keep only `.gz` on the Mac and decompress one chunk at a time (Mac disk ≈ 17 GB free on 2026-12-18).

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

- 2026-12-18: Phase 4.4 opened by the owner on `feat/world-01-batch-04` from `main` `db75614` (tag `phase-4.3-complete`).

## Handoff (hand-written)

<!-- Branch, last commit, what is next, what waits for the owner (Cmd+S, gates). -->

See [HANDOFF_BATCH_04.md](HANDOFF_BATCH_04.md).
