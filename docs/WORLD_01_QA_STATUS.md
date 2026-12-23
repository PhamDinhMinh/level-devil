# World 01 QA (Phase 4.5): status

Started 2026-12-23. Scope: [roadmap](DEVELOPMENT_ROADMAP.md) row 4.5 and the "every world" row of the [QA strategy](DEVELOPMENT_ROADMAP.md#qa-strategy-from-phase-42).
**Not finished**: the phone part, the open polish items and the final artwork are missing.

## 1. Tests

| Required | State |
|---|---|
| Full regression, fixed step | **661 pass, 0 fail, 1 skip** (662 tests, 159.2 s, 2026-12-23, home Mac, branch `feat/world-02-batch-07`); specs of 001–032 clean |
| Full real-time suite, Level 001–020 | **partly done** (2026-12-23, home Mac, code of `dfb5b88`). Bot suite 19 for every level 001–020: 65 pass, 0 fail, 7 skip, in six parallel parts. The other suites: 287 pass, 0 fail, then the 89 min limit ended the part inside `23_physics_lab` (1 timeout, `test_variant_obstacles_ps2`; 360 tests not run, suites 23 (rest) to 42). Open: those suites in real time, in smaller parts |
| 20-minute soak | **pass** (2026-12-23, home Mac, 1216 s) |
| 100+ deaths on the phone | open, needs the OPPO |
| Performance and memory on the phone | per batch done (001–020: 100 / 100, 0 deaths, average per level 58.8–59.6 fps on 2026-12-19, and again 100 / 100 on 2026-12-21); the world-level run is open |
| World report | open, after the rows above |

## 2. Polish items still open

| ID | Priority | What | Who |
|---|---|---|---|
| W01-015 | P2 | a P-S2 test of its own for 7 early traps | Claude |
| W01-021 | P2 | other screen shapes and phones | needs devices |
| W01-008, 009, 016, 018, 022, 024, 026 | P3 | see the [backlog](WORLD_01_POLISH_BACKLOG.md) | to be sorted with the owner |

## 3. Not started

- Final World 01 map artwork (`art/maps/*` are placeholders, not for the store).
- Pencil against Godot for every World 01 stage.
- Hold-to-reset, Control Layout editor, Quick Settings (boards 26, 28), planned for this phase at the latest.
- The licence screen (2026-12-23) is not on Pencil board 25.
