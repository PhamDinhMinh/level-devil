# Batch 04 Design Gate report: Level 016–020 (2026-12-18)

For the owner. Branch `feat/world-01-batch-04`. **Gate G14 is open: nothing here is approved, nothing is merged to
`main`, Level 021 is not started.** Generated tables (mapping, routes, evidence): [BATCH_04.md](BATCH_04.md).

## 1. Summary

- All 25 stages are designed, playable in the game and cleared by the bot: one added trap (A) on each, every researched
  reference trap (R) kept in its order.
- Three new engine components: `BallBody`, `PushBlock`, `RotatingBody`, plus small options on existing traps. All are
  off by default; Level 001–015 gameplay is unchanged.
- Pencil board **71** (frame `OVLc8`) holds 25 cards generated from the specs. PNGs:
  `docs/screenshots/phase-4-2/design_gate/016-1_…` to `020-5_…`, overview `00_overview_batch04.png`.
- Difficulty data: [BATCH_04_DIFFICULTY.md](BATCH_04_DIFFICULTY.md). The bot knows the solution, so it proves that a stage
  can be cleared, not how hard it is.
- **Not done**: no play on the OPPO (adb never saw the phone), so feel, frame rate and touch are untested.

| Check | Result |
|---|---|
| Full regression, one run, all levels and suites | 505 pass, 0 fail, 1 skip |
| Level 001–020 specs against generated files (`build_batch01.py 1-20 --check`) | clean |
| Bot solutions | 25 / 25 clear |
| Written wrong routes | none clears |
| Narrowest take-off window | 6 f (016·2, 016·4); D5 floor 6 f, D4 floor 7 f |
| Bypass | none, except 018·3's last jump (accepted, every trap is met first) |
| Softlock | none; each probe finding is explained |

## 2. What the owner decides

### 2.1 Places easier or different from the reference

The gate asks that no window is longer than the reference and that every CHANGED item has the owner's approval.

| # | Stage | Reference | Ours | Why | Proposal |
|---|---|---|---|---|---|
| C1 | 016·5 | The devil comes 6.8 s after the door runs | 8.0 s | With our walk a perfect route lost by 5 frames | Accept |
| C2 | 019·1 | The middle piece moves ≈ 0.1 s after Nib drops into the shaft | 2.6 s | At the reference time a Nib who runs straight on needs no wait at all: the later time is harder | Accept |
| C3 | 019·2 | Piece 3 rises at 170 pt/s | 150 pt/s | Our Nib is 24 pt wide (reference 14) and would hit the ceiling edge | Accept |
| C4 | 018·4 | Nubs slide on about 11 px | 21 pt | Without it a release 2 frames late was a fall | Accept |
| C5 | 018·3 | Bar 192, stub 48 | Bar 182, stub 60 | A fall from the top could land on the bar and skip the stub | Accept |
| C6 | 018·5 | Left ends of shelves 1–3 are open | Closed by a wall | The second descent could jump to the floor and skip the zigzag | Accept |
| C7 | 016·2 | Pushers 48 high, pillar 0.4 s after the lip | 36 high, 0.3 s | Our jump is 60 (reference 63); the shorter time keeps the trap working | Accept |
| C8 | 020·4 | Small nubs stand at the places that flip the floor | Left out | They would show three hidden trigger points (VTC) | Accept |
| C9 | 020·5 | The door floats | It stands on a small ledge | A jump that is a little long still lands | Accept, or remove the ledge for a harder end |
| C10 | 020·1 | Nothing happens at the fake door | It crumbles | Same rule as every fake door of this game | Accept |

### 2.2 Added traps that changed after D7

| A-ID | Was | Is now | Why |
|---|---|---|---|
| A16-5-1 | A second door hop in front of the devil | A half saw along the floor at the fourth bump | The video leaves only a few tenths of a second there |
| A17-2-1 | Spike at x 900 | Spike at x 948 | At 900 the jump meets the falling ball |
| A18-3-1 | One more loose piece | The stub gives way after 0.9 s | The piece left no room to jump |
| A18-5-1 | A saw across shelf 3 | A small saw in the dead end of shelf 3 | The reference leaves 6 px before the saw wall |
| A19-2-1 | A piece with a stopper after piece 3 | The strip behind piece 4 also lifts | Nib always landed on the first version |
| A20-1-1 | The floor sinks only under a Nib who stands still ≥ 0.4 s, back after 1.5 s | It sinks 0.4 s after the first step and stays down 2.6 s | Closes the shortcut of holding left |

019·4 also differs from the UNKNOWN triage: the door needs all three real buttons, in any order. "Shaft 5 alone is
enough" would let Nib skip shafts 1 and 3.

### 2.3 Stages to judge by hand first

| Stage | Question |
|---|---|
| 016·3 | Strictest timing on data: 10 of 18 actions survive a press 5 frames late. Too strict? |
| 016·5 | Is the tired walk back, with the devil behind, tense or only slow? |
| 018·5 | The saw wall is close by design: fair on the second descent? |
| 019·2 | Does the player understand the rising floor without a hint? |
| 020·3 | Waiting on the rocking square: readable, and is Nib's footing fine? |
| 020·4 | Loosest D5 on data: every action survives a 300 ms reaction. Too easy for the last level? |
| 020·5 | Longest rule set of the batch (10 R + 1 A): is one clear worth the retries? |

## 3. Design Gate checklist

| # | Item | Status | Evidence |
|---|---|---|---|
| G1 | Mapping table per stage | met | BATCH_04.md, 25 / 25 |
| G2 | 100 % of the researched traps RETAINED, in order | met | `build_batch01.py 16-20 --check` |
| G3 | No retained trap UNKNOWN, or a written deferral | met with the owner's D2 | [triage](research/batch04_unknown_triage.md): 69 rows; each open one has a written choice in its spec and on its card |
| G4 | CHANGED items approved | **owner** | §2.1, §2.2 |
| G5 | Added traps on every stage | met | 25 A |
| G6 | Windows ≤ reference, ≥ tier floor | **owner** for C1–C4 | No window under its floor; two stages sit on it (016·2, 016·4: 6 f, D5) |
| G7 | Tier ≥ reference | **owner**, after play | D6: provisional until the Manual QA |
| G8 | Skip check | met | Feasibility probe, [BATCH_04_DIFFICULTY.md](BATCH_04_DIFFICULTY.md) |
| G9 | Solution feasible under P-S2 | met | Suite 19 |
| G10 | "Why harder" per stage | met | Specs, cards |
| G11 | Production tooling | met | Wrong routes die (suite 19); cards in a new frame |
| G12 | No hints, VTC | met | Suite 27 |
| G13 | Board drawn and exported | met, **needs Cmd+S** | Board 71; the `.pen` is committed after the owner saves |
| G14 | Owner's approval | **open** | |

## 4. Found and fixed while drawing the board

- **017·2 start position.** The giant ball entered the scene at (0, 0) and pushed Nib 60 pt aside when the stage first
  loaded; a respawn was correct. The bot cleared the stage from the wrong place, so no test saw it. Fixed in
  `BallBody`; suite 27 now checks the start position at the first load on all 100 stages.
- **Suite 27 on the full set.** One test passed the per-test frame limit once there were 100 stages. Its limit now
  grows with the number of stages.

## 5. Open issues

- OPPO: not connected, no device replay, no performance numbers.
- A piece that has moved into other terrain shows its thin lower edge inside it (for example 019·1 after the filler
  rises). This is the approved rule for a triggered piece and is never visible before the trigger.
- `test_settings_open_close_100_cycles_no_growth` sometimes fails by a small margin and passes when run again. It looks
  like threshold noise; this is not proven.
- UNKNOWNs that only the reference app can settle stay open in the triage.

## 6. After approval

1. Owner: Cmd+S in Pencil, answers to §2, G14.
2. Manual QA on the OPPO with the QA app; final tiers (D6).
3. Closeout as in Batch 03, then the merge to `main` on the owner's word.
