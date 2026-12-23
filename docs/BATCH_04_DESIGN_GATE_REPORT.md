# Batch 04 Design Gate report: Level 016–020 (2026-12-18)

> **2026-12-22: G14 is approved by the owner** after the hand play. The owner waived a repeat of the automated OPPO round after that day's fixes. Merged to
> `main` the same day ([closeout](BATCH_04_06_CLOSEOUT_REPORT.md)). Older "open" notes below are history.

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
- OPPO (2026-12-19): automated pass done, all pass ([BATCH_04_OPPO_QA_REPORT.md](BATCH_04_OPPO_QA_REPORT.md)); the play by hand is next.

| Check | Result |
|---|---|
| Full regression, one run, all levels and suites (commit `fdbe55f`) | 513 pass, 0 fail, 1 skip |
| Random and wrong play on the 25 stages, 80 episodes each (≈ 1.9 million frames, 4 301 restarts) | no violation (run before the visual fixes of §4; the full regression repeats it with 4 episodes per stage) |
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
| C1 | 016·5 | The devil comes in from outside the room; its centre is at x 1495 7.4 s after the door runs | **The same** since 2026-12-18 | Measured again: "6.8 s" was the first sight of its edge, and our devil popped up inside the room. Harder than the draft: a stop of 18 f is allowed, 24 f dies | Accept, then judge by hand. One value to relax: `S5_DEVIL_T` |
| C2 | 019·1 | The middle piece falls at 149 px/s as Nib drops into the shaft | **The same** since 2026-12-18 | Back to the reference; running on clears, turning back or resting on the landing dies | Closed |
| C3 | 019·2 | Piece 3 rises at 170 pt/s | 150 pt/s | Our wider Nib: at 170 the stage also clears, but a hesitation on the piece may last only 4 f instead of 10 f | Accept; 170 is possible if you want it harder |
| C4 | 018·4 | Nubs slide on about 11 px | 21 pt | At 11 pt the third nub must be released within 4 pt (1 f) of the planned place, with ours within 16 pt | Accept |
| C5 | 018·3 | Bar 192, stub 48 | Bar 182, stub 60 | A fall from the top could land on the bar and skip the stub. The shortcut at the end (walking off the bar) skips no challenge | Accept |
| C6 | 018·5 | Left ends of shelves 1–3 are open | Closed by a wall | The second descent could jump to the floor and skip the zigzag | Accept |
| C7 | 016·2 | Pushers 48 high, pillar 0.4 s after the lip | 36 high, 0.3 s | Pillar: at 0.4 s a Nib who never stops jumps past it, so 0.3 s keeps the trap. Pushers: 48 measures the same as 36 | Accept 0.3 s; pushers can go back to 48 |
| C8 | 020·4 | Small nubs stand at the places that flip the floor | Left out | They would show three hidden trigger points (VTC) | Accept |
| C9 | 020·5 | The door floats | It stands on a small ledge | A jump that is a little long still lands; without the ledge the known route ends in a fall, and no other route was searched | Accept, or remove the ledge for a harder end |
| C10 | 020·1 | Nothing happens at the fake door | It crumbles | Same rule as every fake door of this game | Accept |

### 2.2 Added traps that changed after D7

| A-ID | Was | Is now | Why |
|---|---|---|---|
| A16-5-1 | A second door hop in front of the devil | A half saw along the floor at the fourth bump | The video leaves only a few tenths of a second there |
| A17-2-1 | Spike at x 900 | Spike at x 948 | At 900 the jump meets the falling ball |
| A18-3-1 | One more loose piece | The stub gives way after **0.5 s** (was 0.9 s, owner P2 2026-12-19) and the bar falls with it | The piece left no room to jump; at 0.9 s the trap was hardly met |
| A18-5-1 | A saw across shelf 3 | A small saw in the dead end of shelf 3 | The reference leaves 6 px before the saw wall |
| A19-2-1 | A piece with a stopper after piece 3 | The strip behind piece 4 also lifts | Nib always landed on the first version |
| A20-4-1 | The niche closes in 0.3 s on a 3.2 s cycle, 40 pt deep, and only pushes | It slams in **0.1 s**, open 0.8 s of 2.2 s, 88 pt deep with the door at its far end, and crushes (owner P3 2026-12-19) | Kept at D5: before, no stop or arrival ever died |
| A20-1-1 | The floor sinks only under a Nib who stands still ≥ 0.4 s, back after 1.5 s | It sinks 0.4 s after the first step and stays down 2.6 s | Closes the shortcut of holding left |

Windows of these traps, measured: [BATCH_04_DIFFICULTY.md](BATCH_04_DIFFICULTY.md).

Proposals and the owner's answers (2026-12-19):

| # | Stage | Proposal | Owner | Done |
|---|---|---|---|---|
| P1 | 016·5 | Keep the reference clock; relax it only if your own play says so | Keep; adjust only if the Manual QA finds it too tight | Nothing changed |
| P2 | 018·3 | Let the stub give way after ≈ 0.4–0.5 s instead of 0.9 s | Try it; the player must really meet the added trap | **0.5 s**. The bar rests on the stub, so it falls with it: a hop onto the bar and straight on clears after a rest of 0–13 f on the stub (0.45 s left 0–11 f; walking along the bar first leaves 0–7 f). The bot's route changed to the hop |
| P3 | 020·4 | Rate it D4, or make the closing niche faster | Faster niche first, keep D5, with a fair window | **Applied**: closing alone changed nothing (a 40 pt niche is crossed in 4 f, it only pushed). Now 88 pt deep, slams in 0.1 s, open 0.8 s of 2.2 s, crushes. Walking in during the last ≈ 20 f of the open phase dies, so running straight in from the corridor dies; a Nib stopped by the closed niche walks in safely when it opens (≈ 33 f per cycle). New wrong route "run straight into the door" |

019·4 also differs from the UNKNOWN triage: the door needs all three real buttons, in any order. "Shaft 5 alone is
enough" would let Nib skip shafts 1 and 3.

### 2.3 Stages to judge by hand first

| Stage | Question |
|---|---|
| 016·3 | Not too strict on a closer look; is the price of a retry fair? |
| 016·5 | New timing (C1): is the tired walk back, with the devil behind, tense, too tight or only slow? |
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
| G13 | Board drawn and exported | met, **needs a new Cmd+S** | All 25 cards drawn again on 2026-12-18 (night); the `.pen` is committed after the owner saves |
| G14 | Owner's approval | **approved by the owner 2026-12-22** | after the hand play of the whole batch |

## 4. Found and fixed while drawing the board

- **017·2 start position.** The giant ball entered the scene at (0, 0) and pushed Nib 60 pt aside when the stage first
  loaded; a respawn was correct. The bot cleared the stage from the wrong place, so no test saw it. Fixed in
  `BallBody`; suite 27 now checks the start position at the first load on all 100 stages.
- **Suite 27 on the full set.** One test passed the per-test frame limit once there were 100 stages. Its limit now
  grows with the number of stages.

### Found and fixed in the deep check (2026-12-18, night)

| Where | Defect | Fix |
|---|---|---|
| 020·4, `RotatingBody` | A panel that closed on Nib could throw him out of the room (speeds up to 28 000 pt/s) | The closing step passes no speed on |
| 020·3, `RotatingBody` | Nib falling onto a rising corner of the square was never counted as landed and slid into it | Footing is given on contact |
| `RotatingBody` | A floor rising by 60 pt/s or more while turning swallowed jump presses | Same fix |
| `BallBody` | A landing off the ball's centre left Nib inside a fast ball | He is pushed onto the round top |
| 016·4 | At rest the door showed through the closed niche, and saw 2 stuck 6 pt out of the wall | Both hidden, as in the reference |
| 017·5 | At rest a slit under the far ledge showed which piece would fall | The piece reaches the bottom |
| 016·1, 016·2, 018·5, 020·5 | Saws, a floor piece and the riding peg appeared at full size in one frame | They come out of the wall, from below the room, or grow in 0.15 s |
| Cards | Nib facing left or upside down was drawn 30–39 pt off; the six stair dots of 016·3 were missing; a stamp was a plain square | Exporter corrected, 25 cards and PNGs made again |

Suite 33 (new) keeps these: random play with restarts, turned boxes at every angle, the closing panel, two boxes, balls
from every side, push blocks, and "nothing hidden shows at rest". The fixtures for the closing panel, the landing and
the rest view were run on the old code and fail there.

### Memory and CPU on the Mac

Headless, so no drawing: these numbers show leaks and logic cost, not the phone's frame rate.

| Measure | Result |
|---|---|
| All 100 stages loaded 6 times, 3 restarts each | 1 833 objects, 21 nodes, 0 orphans after every pass; 40.10 → 40.13 MB |
| 300 restarts each in 016·4, 017·4, 018·5, 020·3, 020·5 | No growth in objects, nodes or memory |
| Highest memory of a loaded stage | 42.6 MB; 678 nodes at most |
| Slowest stage load after the first pass | 3.9 ms |
| Logic time per frame | Median 0.10 ms; new stages up to 0.24 ms; 012·3 (old, frozen) 1.17 ms |

## 5. Open issues

- OPPO: automated pass done 2026-12-19 ([BATCH_04_OPPO_QA_REPORT.md](BATCH_04_OPPO_QA_REPORT.md)); Manual QA waits for the owner.
- Pencil board 71: cards 018·3 and 020·4 and their PNGs still show the 2026-12-18 version (P2, P3 not drawn yet).
- A piece that has moved into other terrain shows its thin lower edge inside it (for example 019·1 after the filler
  rises). This is the approved rule for a triggered piece and is never visible before the trigger.
- `test_settings_open_close_100_cycles_no_growth`: **cause found, closed**. Each tap sound leaves one playback object that
  the audio thread frees in real time; a headless run is much faster, so up to ≈ 36 pile up and drop at once. Not a
  leak. The test now waits until the count is steady; its flatness limit went from 20 **down** to 4.
- `CollapsingFloor` (old trap) goes home one physics step after a restart. Harmless, left alone.
- UNKNOWNs that only the reference app can settle stay open in the triage.

## 6. After approval

1. Owner: Cmd+S in Pencil, answers to §2, G14.
2. Manual QA on the OPPO with the QA app; final tiers (D6).
3. Closeout as in Batch 03, then the merge to `main` on the owner's word.
