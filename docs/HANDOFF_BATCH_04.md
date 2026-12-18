# Batch 04 handoff: Level 016–020 (Phase 4.4, completes World 01)

**Strategy:**
- Reference-first, Additive Difficulty Upgrade ([GAMEPLAY_DESIGN_RULES.md](../GAMEPLAY_DESIGN_RULES.md));
- Visual Trap Consistency;
- mapping: reference Level N is our Level N, and reference Stage k is our Stage k.

## 1. Scope and themes

| Level | Theme (from the reference, fixed) | Stage 1–5 summary |
|---|---|---|
| 016 | to record (reference L16) | – |
| 017 | to record (reference L17) | – |
| 018 | to record (reference L18) | – |
| 019 | to record (reference L19) | – |
| 020 | to record (reference L20, last level of World 01) | – |

## 2. Gate status

| Gate | Status | Evidence |
|---|---|---|
| Research | **open**: environment ready 2026-12-18, waiting for the owner to play reference L16 | field notes, captures inventory |
| Design | not started (after the Research Gate) | mapping tables, Pencil board, exports |
| Implementation | not started (after the Design Gate) | commits, suite 27 |
| Gameplay Review | – | OPPO session, perf, comparison |
| Closeout | – | report, push |

Checklists: [GATE_CHECKLISTS.md](GATE_CHECKLISTS.md).

## 3. Reference trap inventory

One section per stage, with trap IDs R1…Rn: trigger, behaviour, timing and order. Link to the field notes.

## 4. UNKNOWN items

| Stage | Item | What is missing | How to verify | Owner |
|---|---|---|---|---|

## 5. Engine gaps

| Mechanic | Stages | Existing component that is closest | Proposed work |
|---|---|---|---|

Reuse first. Components already in the engine (Batch 01–03): `TriggerZone`, `TrapBase`, `Hazard`, `SawDisc` /
`SawBlade` (patrol, chase, grow / shrink, roll, pop-up, behind-terrain), `Bumper` (stubs / turn points),
`ControlRule` (flight, gravity flip, per-stage physics `phys_*`, reversal, first input), `MovingBlock` (solid,
spiked, follow-gravity, nub look), `MovingExit`, `FakeExit`, `PuppetDoor`, `Teleporter`, `SpringTrap`,
`FallingBlock`, `CollapsingFloor`, `CollapseWave`, `DisappearingPlatform`, `HiddenPlatform`, `HiddenSpikes`,
`FakeFloor`, `NervousFloor`, `ShiftingGap`, `SlidingHazard`, `BodyDome`, `Pickup`; Stage options `wrap_room`,
`open_sides`, `kill_top_y`, `hud_solid_progress`; one-way platforms.

## 6. Changes requiring approval

Every reference mechanic that cannot be retained, with the reason and the user's decision.

## 7. Foundations in force (do not change)

- P-S2 physics, the REF camera, the approved scale and the 48 pt module;
- the approved art style for the world;
- the minimal HUD and touch controls;
- the Trap Engine, lazy loading and the save system;
- Visual Trap Consistency, enforced by suite 27.

## 8. Open issues carried over

Backlog items still OPEN from earlier batches, which only the user can accept: W01-001, W01-003, W01-021, W01-022,
W01-024, W01-026 and the Phase 6 store items W01-027 … W01-030 ([WORLD_01_POLISH_BACKLOG.md](WORLD_01_POLISH_BACKLOG.md));
Batch 03 deferred UNKNOWNs ([BATCH_03.md](BATCH_03.md) D-table).

## 9. State (update at each checkpoint)

**2026-12-18 (home Mac).** Phase 4.3 closed (`main` `db75614`, tag `phase-4.3-complete`). Branch
`feat/world-01-batch-04` created from it. Research environment ready:

- Phone OPPO CPH1933 on Wi-Fi adb `192.168.52.140:5555`; reference game `com.unept.leveldevil` installed; QaPlay
  (`/data/local/tmp/qaplay.jar`) in place; phone storage 87 GB free.
- Captures go to `~/qaplay-runs/batch04/` (created). Mac disk ≈ 17 GB free: keep `.gz` only, decompress one chunk at
  a time, delete its `frames.bin` after analysis. Batch 03 keeps 46 GB in `~/qaplay-runs/` (incl. a 3.4 GB transfer
  tar that duplicates `batch03/`); nothing deleted without the owner.
- Next: the owner opens reference L16 **in landscape** and says "bắt đầu"; Claude starts
  `QAPLAY_DIR=~/qaplay-runs/batch04 python3 -I tools/research/recorder.py L16 240 30`; the owner plays L16 → L20,
  telling Claude when a level is done; Claude analyses that level meanwhile and writes `research/batch04_l16_measured.md`
  …; no Godot run while recording.
