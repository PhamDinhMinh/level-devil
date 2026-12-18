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

Method (owner 2026-12-18, changed the same day): the plan was the Batch 03 method (the **owner plays**, Claude records
**passively**). The owner then asked **Claude to drive the bot itself** on the OPPO: Claude played and cleared
**L16–L19** (QaPlay runs `lNNsN_aM`, retries and route changes, never Skip Stage). After Claude's L20 S1 incident the
**owner played L20** and Claude recorded passively (`tools/research/recorder.py`, wait-only QaPlay: no tap, key or ADB
input), then analysed the recording. Claude does not re-research what Batch 01–03
already verified (physics P-S2, camera REF, HUD, the Batch 03 mechanics: saws, bumpers / stubs, flight, gravity flip,
physics rooms, wrap rooms); it only measures what is new or different in L16–L20. UNKNOWN stays UNKNOWN: no guessing.

Captures: `~/qaplay-runs/batch04/` (outside the repo, never in git or a cloud drive); inventory
[research/batch04_captures.md](research/batch04_captures.md); field log
[research/batch04_field_notes.md](research/batch04_field_notes.md); measured notes `research/batch04_lNN_measured.md`
(one per level, written during the session).

**Research status (2026-12-18): all 25 stages cleared and measured; Research Gate report ready for the owner:
[BATCH_04_RESEARCH_REPORT.md](BATCH_04_RESEARCH_REPORT.md).**

| Level | Played (who cleared) | Deaths | Video | Measured notes | Spec | Engine | Tests |
|---|---|---|---|---|---|---|---|
| 016 | S1–S5, Claude | 37 | `l16s*` | [batch04_l16_measured.md](research/batch04_l16_measured.md) | – | – | – |
| 017 | S1–S5, Claude | 18 | `l17s*` | [batch04_l17_measured.md](research/batch04_l17_measured.md) | – | `BallBody` new | – |
| 018 | S1–S5, Claude (S3 replayed after an incident) | 24 | `l18s*`, `l18r_*` | [batch04_l18_measured.md](research/batch04_l18_measured.md) | – | `PushBlock` new | – |
| 019 | S1–S5, Claude | 17 | `l19s*` | [batch04_l19_measured.md](research/batch04_l19_measured.md) | – | reuse | – |
| 020 | S1–S5, **owner** (S1 last, after an incident) | 21 | `l20_owner_c01…c03` | [batch04_l20_measured.md](research/batch04_l20_measured.md) | – | `RotatingBody` new | – |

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
- 2026-12-18: owner: Claude drives the bot and plays the reference itself (no Skip Stage), works on without asking
  after each stage; video stays local; no gameplay before the gates; no merge to `main`.
- 2026-12-18: owner played reference L20 (offered after Claude's S1 incident); Claude recorded passively.
- 2026-12-18: Research Gate report submitted ([BATCH_04_RESEARCH_REPORT.md](BATCH_04_RESEARCH_REPORT.md)); decisions
  D1–D7 (§9) wait for the owner.

## Handoff (hand-written)

<!-- Branch, last commit, what is next, what waits for the owner (Cmd+S, gates). -->

See [HANDOFF_BATCH_04.md](HANDOFF_BATCH_04.md).
