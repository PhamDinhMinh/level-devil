# Batch 05 Design Gate report: Level 021–025 (drafts, 2026-12-21)

> **2026-12-22: G14 and the Batch 05 Research Gate are approved by the owner** after the hand play. The owner waived a repeat of the automated OPPO round after that day's fixes. Merged to
> `main` the same day ([closeout](BATCH_04_06_CLOSEOUT_REPORT.md)). Older "open" notes below are history.

For the owner. Branch `feat/world-02-batch-05`. **Nothing here is approved.** Batch 04 G14 and the Batch 05 Research
Gate are still open; nothing is merged to `main`; World 02 stays unreleased (the game shows Coming Soon for Level 021
on, so these levels can only be played through the QA tools until the owner releases them).
Generated tables (mapping, routes, evidence): [BATCH_05.md](BATCH_05.md). Hand-play list:
[BATCH_05_OPPO_CHECKLIST.md](BATCH_05_OPPO_CHECKLIST.md). Research: `research/batch05_l21…l25_measured.md`.

§1–§7 are Level 021 (2026-12-20). **§8 is Level 022–025 (2026-12-21)**, with the checks of the whole batch and what is
still owed.

The owner asked (2026-12-19, late) to finish the analysis and then do the whole design while the phone was away;
"level 20 21" was read as **Level 021** (Level 020 already has its design and is waiting at G14).

## 1. Summary

- All five stages of Level 021 "The Room Moves" are specified in `tools/levels/batch05/l021.py`, generated, and cleared
  by the bot. Every researched reference trap (R) is kept in its order; each stage has two added traps (A).
- Engine: one new component, `PuppetBlocks` (the controls drive a group of blocks), plus small options on existing
  pieces. Every option is off by default; Level 001–020 are unchanged (`build_batch01.py 1-20 --check` clean).
- Cards: generated from the spec (`design/specs/l021.json`, `l021.pencil.js`). Pencil board **72** (frame `IoiJx`,
  level frame `TCX58`) holds the five cards; PNGs `docs/screenshots/phase-4-5/design_gate/021-1_…` to `021-5_…`
  (local renders without Pencil: `design/review/batch05/l021/`).

| Stage | Name | Reference idea | Added (A) | Bot clear | Par | Deaths expected |
|---|---|---|---|---|---|---|
| 021·1 | The Stairs Nobody Drew | invisible stairs up a toothed shaft; a spiked block rises after Nib; teeth before the door | the block follows Nib along the corridor, past the teeth; the last-but-one step gives way 0.45 s after landing | 13.2 s | 20 s | 5–12 |
| 021·2 | Dug Out | the solid room digs tunnels as Nib moves; saws run along them; a closing tunnel | the parked saw climbs the connector after Nib; a saw comes out of the wall behind Nib in the loop | 14.4 s | 24 s | 5–12 |
| 021·3 | The Cog Maze | a shifting 48 pt maze over a wall of cogs that rises from the first input; seals speed the cogs up; the near door shaft closes | the near door shaft is a seal too (cogs ×2 for the last run); the pocket's outer column blinks shut for 1 s | 16.4 s | 20 s | 10–20 |
| 021·4 | Stamp Chain | a chain of teleport stamps; a deadly stamp into a spiked room; the door slides toward a spiked end; a growing gear | stamp A dodges once; a gear rolls through the bottom corridor 1.1 s after Nib arrives | 22.0 s | 28 s | 4–10 |
| 021·5 | Strings Attached | the buttons move the blocks, not Nib; a pusher pops in at the 6th lift; drop into the door | the door steps one cell right when Nib arrives over it; a block drops into the lane for 1.5 s | 7.9 s | 12 s | 3–8 |

| Check | Result |
|---|---|
| Full regression, all levels and suites, `qa_scope.py batch` (2026-12-20) | 548 tests, 0 fail, 1 skip (with the cell movement); `build_batch01.py 1-21 --check` clean |
| Level 021 content suites (18 validation, 19 bot, 27 look, 34 components) | 0 fail |
| Level 001–020 specs against generated files | clean |
| Bot solutions | 5 / 5 clear |
| Written wrong routes | 30, none clears (each dies and fires its traps) |
| Feasibility probe (pause after each step, run on) | stuck 0, bypass 0 on all five stages |
| Validator | no error or warning on Level 021 (021·5: info "dynamic: bot-verified") |
| Input tolerance (one press 2 f late / early) | no strict press on any stage (before the cell movement 021·3 had 4) |

## 2. What the owner decides

### 2.1 Movement and timing (changed 2026-12-20, owner's option A)

021·1–4 now use reference L21's own movement: walk 137 pt/s, and Jump climbs exactly one 48 pt cell straight up in
≈ 0.18 s (no sideways carry, no overshoot), or bumps 4 pt when there is no step one cell above. Nib stays upright, as in
the reference. 021·5 is unchanged (there the buttons move the blocks). Every other level keeps P-S2. With the
reference's movement the clocks are back near the reference's own values:

| Stage | Reference | Ours | Margin on the bot's route (extra stop) |
|---|---|---|---|
| 021·1 | block surfaces ≈ 4.5 s after the trigger, 140 px/s | the same | 0.5 s on the left column clears, 1 s dies |
| 021·2 | saw chases at ≈ Nib's speed | 136 pt/s (Nib 137) | ≈ 2 s on top of the connector, ≈ 0.3 s under the left vertical |
| 021·3 | cogs 30 px/s, 60–65 after a seal | 32 and 64 pt/s | left route: 1 s clears, 2 s dies; right route: 2 s clears, 2.5 s dies |
| 021·4 | door ≈ 15 px/s | 17.6 pt/s (24.6 s for the whole slide) | 2 s clears, 3 s loses the door |
| 021·5 | one cell per press, no buffer | the same (0.2 s step, 0.1 s lockout) | – |

### 2.2 UNKNOWN items resolved by a design choice

Each is written in its stage's `decisions` and on its card. The main ones:

- 021·1: the pop-up teeth come up when Nib walks past x 584 in the corridor and go back down after 1.5 s: a cell hop
  cannot clear them, so Nib stops short and waits with the block behind him (before: they stayed up and he jumped them).
- 021·2: the connector is always open from its foot (the bump beside it stays); the saws do not park there for long.
- 021·3: the seal speed-up does not stack; decoy holes cannot be used; the blink happens once per life.
- 021·4: the D stamps share one use count (the first use of either loops back); stamp E is real but cannot be reached;
  a door that slides into the teeth is lost for that life (no new engine behaviour).
- 021·5: Left / Right before the pusher exists slide the block from under Nib (death); Nib's own controls are off;
  presses during the death screen do nothing (the reference quirk is not kept); a push past the last column crushes.

### 2.3 Places that differ from the reference layout

- 021·3: the door pocket sits right of the centre: the validator's HUD rule (`EXIT_UNDER_HUD`) forbids a door under
  the stage pips. Both routes still need the same walk (816 pt).
- 021·4: the third proposed trap (pop-up teeth before the door) was dropped: corridor B is 48 pt tall, so they could
  not be jumped.
- 021·5: the proposed "fake seventh step" was dropped: it adds no real challenge.

### 2.4 Stages to judge by hand first

1. **021·1** (the only stage whose solution changed: stop before the teeth, wait, run; the block is close behind).
2. **021·3** (the longest maze) and **021·4** (a long chain; a player who pauses after every teleport is close to the
   margin).
3. **021·5** (a new control rule: check that the touch buttons feel like one press = one cell).

## 3. Design Gate checklist

| # | Item | Status | Evidence |
|---|---|---|---|
| G1 | Mapping table per stage | met | BATCH_05.md, 5 / 5 |
| G2 | 100 % of the researched traps RETAINED, in order | met | builder mapping check (`build_batch01.py 21`) |
| G3 | No retained trap UNKNOWN, or a written choice | met | `decisions` per stage, §2.2 |
| G4 | CHANGED items approved | **owner** | §2.1, §2.3 |
| G5 | Added traps on every stage | met | 10 A (2 per stage) |
| G6 | Windows ≥ tier floor | met | 021·1–4 have no running take-off (Nib stops before each hop); tolerance probe: every press survives 2 f late or early |
| G7 | Tier ≥ reference | **owner**, after play | all five stages D5 (provisional) |
| G8 | Skip check | met | feasibility probe: bypass 0 |
| G9 | Solution feasible under the stage's movement (021·1–4 cell movement, 021·5 P-S2) | met | suite 19; full regression 548 tests / 0 fail |
| G10 | "Why harder" per stage | met | specs, cards |
| G11 | Production tooling | met | wrong routes die (suite 19) |
| G12 | No hints, VTC | met | suite 27 |
| G13 | Board drawn and exported | **met** (2026-12-21) | board 72 redrawn with the cell movement; PNGs in `docs/screenshots/phase-4-5/design_gate/` |
| G14 | Owner's approval | **approved by the owner 2026-12-22** | after the hand play of the whole batch |

## 4. Engine changes (all default off)

| File | Change | For |
|---|---|---|
| `player/player.gd`, `traps/control_rule.gd` | `cell_hop`: Jump climbs one 48 pt cell straight up or bumps; upright walk pose (existing frames) | 021·1–4 |
| `traps/puppet_blocks.gd` (new) | `PuppetBlocks`: Jump lifts the group one cell, Left / Right slide it one cell; no buffer; a block joins after the n-th lift with a pop-in | 021·5 |
| `player/player.gd`, `traps/control_rule.gd` | `move_mode` (NORMAL / DISABLED / REMAP) beside `jump_mode`: under REMAP a Left / Right press calls `pulse_move` on the remap targets | 021·5 |
| `traps/moving_block.gd` | `carry_x` (a block that lifts but never carries sideways), `pop_in`, `slide_to`; `extra_triggers` (more zones, any fires) | 021·5, 021·3 |
| `core/traps/trap_base.gd` | `cancel_with`: the trap is disarmed for the life when that one triggers first (two shafts, the first approached closes) | 021·3 |
| `traps/saw_blade.gd` | `boost_with_any`: several sources can speed the saw up (no stacking) | 021·3 |
| `traps/teleporter.gd` | `use_group`: stamps of one group share one use count for their exits | 021·4 |
| `core/validation/stage_geometry.gd` | a block that goes away in play no longer covers a floor or caps a jump in the reach estimate (older levels lose three report-only INFO lines; no error or warning changes) | 021·2 |
| `core/validation/level_validator.gd` | a `cancel_with` that points to nothing is `DEP_MISSING` | 021·3 |
| `core/traps/trap_catalog.gd` | entry `puppet_blocks` (min tier 4) | 021·5 |
| `tools/levels/build_batch01.py` | `LEVEL["world"]` (default 1) | Level 021 = World 02 |
| `tests/suites/test_19_gameplay_bot.gd` | the runner test skips levels of an unreleased world | Level 021 |

New tests: `tests/suites/test_34_batch05_hop.gd` (cell movement), `…_s3.gd`, `…_s4.gd`, `…_s5.gd` (component contracts, resets, the stages' own
timing and wiring, random input on 021·5).

## 5. Open issues

1. **Pencil.** The app stopped answering for a while on 2026-12-20; board 72 was drawn once it answered again
   (only a small first call worked: build a board in small steps). Board 72 is in the committed `.pen`.
2. **Device replay done (2026-12-20).** OPPO, QA app, `qa_app.py play 21`: **5 / 5 stages cleared, 0 deaths**;
   average fps 021·1 58.7, ·2 59.7, ·3 59.8, ·4 59.8, ·5 59.2, with the cell movement (`tests/output/device_play_21.json`,
   local). World 02 stays unreleased: the QA app's autoplay sets `WorldRegistry.allow_unreleased` (QA hook, never
   set by the game). For the owner's hand play: `qa_app.py open 21 [S]` opens the stage in the QA app (separate
   perf save; the owner's QA save is untouched).
3. **Tuned on the bot only.** The margins in §2.1 are the bot's. The owner then played the new movement and found Level 021 fine (§6, F3).
4. Level 022–025: see §8.

## 6. Owner's hand play (2026-12-20, OPPO, QA app)

The owner played Level 021 on the OPPO (`qa_app.py open 21`; no ADB input while playing).

| # | Owner's words | Class | Finding | Status |
|---|---|---|---|---|
| F1 | "bẫy thì oke" (the traps are fine) | Traps | No trap change asked | Noted |
| F2 | "kiểm tra cách di chuyển ở bên bản gốc đi, từ hình ảnh khi đi ngang lên, cảm giác hơi khác" (check the reference's movement: walking across and going up feel a bit different) | Control feel / reference fidelity | **Confirmed by measurement** ([batch05_l21_measured.md](research/batch05_l21_measured.md), "Nib movement in L21"). Reference L21: walk **≈ 137 px/s** in all 5 stages (L20: 245), no run pose; a jump is a **straight 48-px rise in ≈ 0.17–0.2 s** that stops dead on the next cell, no arc, no sideways carry; falls as in Part 1. Ours (P-S2): walk 244, a ballistic jump that rises past the step to ≈ 55–60 pt and drops back onto it at ≈ 0.28 s | **Closed**: A implemented (2026-12-20, §2.1); F3 |
| F3 | "L21 ổn rồi" (L21 is fine now) | Replay with the cell movement | Said after the QA app build with the cell movement was opened for the owner; no change asked | **Accepted** 2026-12-20 (hand play; G14 is a separate approval) |

F2 was not a bug: the traps had been re-timed for "our Nib walks ≈ 2× faster", which made the stages fair but kept the
Part 1 feel. It was a physics decision (P-S2 is fixed for all levels). The options were:

- **A. Level 021 movement rule** (a stage `ControlRule`, like L16 S5's speed change): walk ≈ 137 pt/s and a
  "cell hop" jump (straight 48-pt rise in ≈ 0.18 s; a 4-pt bump where no cell is above). The invisible steps become
  the hop's landing cells. The §2.1 re-timing goes back to the reference's own timings (most get simpler).
- **B. A World 02 physics baseline**, if L22–L25 show the same movement (then A is that baseline, not a per-level
  rule). **Ruled out by L22** (2026-12-20): all five L22 stages walk ≈ 242 px/s and jump ballistically, like Part 1; the
  only exception is S4's two floor buttons, a trap.
- **C. Keep P-S2** for one feel across the game; Level 021 stays as it is.

Recommendation (updated 2026-12-20): **A**, because in the reference the cell movement belongs to L21 alone as far as
measured (L21–L25); C only if the owner prefers one feel for the whole game.

**Owner's decision (2026-12-20): only L21 is different, as far as known today** ("chỉ mình L21 khác tính tới thời điểm
hiện tại"). Read as option **A**: the cell movement is a rule of Level 021 only, P-S2 stays for every other level; look at
it again if L23–L25 show the same movement (they do not: measured 2026-12-20, L21 is the only one). Implemented the same day (§2.1, §4). F1 ("the traps are fine") was said
about the old movement; the owner accepted the re-timed stages the same day (F3).

## 7. After approval

The owner's Manual QA (`qa_app.py open 21 [S]`), then G14 for the batch.

## 8. Level 022–025 (2026-12-21)

Designed and built from the research documents only; no new recording. Every measured trap (R) is kept in its order;
each stage has two added traps (025·5 has three). Movement is P-S2 everywhere, except where the reference itself
has a rule (024: Nib jumps by himself, with the reference's own bounce).

### 8.1 Stages

| Stage | Name | Tier | Added (A) |
|---|---|---|---|
| 022·1 | One Full Row | D5 | the safe strip drops 1.05 s after the bombs; two late bombs before the door |
| 022·2 | The Wrong One | D5 | the step in the spikes has a slow fuse; a third bomb between the pair |
| 022·3 | Mind the Gap | D5 | a straggler before row 2 shows its gap; a second rocket from behind in row 4 |
| 022·4 | Left Is Right | D6 | button 2 ducks and comes up behind Nib; a hole on the fast run |
| 022·5 | Under the Plank | D6 | a second homing bomb 0.94 s behind the first; a bomb through the new hole |
| 023·1 | Steady, Steady, Burst | D5 | one last bullet after the silence; the floor before the door drops |
| 023·2 | Dig It Yourself | D5 | a sixth bullet behind the fifth; the fourth button nearer to the cannon |
| 023·3 | Wrong Way Round | D5 | two gaps step on as Nib comes to them |
| 023·4 | The Decoy | D6 | two dashed platforms give way after the landing; the missile gets faster (150 → 200) |
| 023·5 | Three Buttons Up | D6 | a second missile; button 3 makes both a third faster |
| 024·1 | Heads Down | D5 | the third column comes down one cell; the last floor holds for one bounce |
| 024·2 | Five Higher | D5 | a hole where the bounce lands; the right post holds for one bounce |
| 024·3 | Lower, Lower | D6 | the fourth button slips one cell; two cells of floor drop before the door |
| 024·4 | Every Second and a Quarter | D6 | the ceiling gets faster from row 7; the end of the last row holds for 3.4 s |
| 024·5 | Twelve Cells | D6 | the second floor drops 0.5 s after the landing; teeth beside the door on the last jump |
| 025·1 | Mirror Image | D5 | the beam opens a second time; the last real step on the left gives way |
| 025·2 | Four Towers | D6 | teeth at the bottom of the third shaft; a rung that holds 0.33 s |
| 025·3 | The Pit Below | D6 | one more tile that is only drawn; the last platform gives way after 0.6 s |
| 025·4 | The Door Comes to You | D6 | teeth under the first shaft; teeth at the near end of the beam |
| 025·5 | No Floor | D6 | the bridge leaves after 5 s; the last step gives way after 0.4 s; a second saw behind the first |

### 8.2 Choices the owner may want to change

- **Level 024 uses gravity 2350 instead of 2596**, as a rule of that level only: the reference's height, air time and its
  1.00 s period only fit together with its own value. The common World 02 physics is unchanged.
- **022·2** keeps the cage from which there is no way out but Restart, and **022·5** keeps the 0.3 s margin (the
  owner's decisions of 2026-12-20).
- **023·3**: the research table and its own winning run disagree about the side of floor 4's gap; ours follows the run (left).
- **024·2** is one cell lower than the reference and its last bounce is 470 instead of 534 pt, to keep the door clear of the HUD.
- **025·5**: the door's block can be reached by a direct jump from the last right platform, as in the reference, but only
  within two or three frames.
- Every other UNKNOWN has a written choice in its stage's `decisions` (`tools/levels/batch05/lNNN.py`).

### 8.3 Checks

| Check | Result |
|---|---|
| Full regression, all levels and suites (`qa_scope.py batch`, 2026-12-21) | 580 tests: 579 pass, 0 fail, 1 skip |
| `build_batch01.py 1-25 --check` | clean; Level 001–020 unchanged |
| Bot solutions 021–025 | 25 / 25 clear; Level 025 also with other start times (7, 23, 61 frames later) |
| Written wrong routes | none clears |
| Feasibility probe | no softlock. Two "stuck" lines (022·2, 024·4) are the probe losing its direction or clock. 024·4 and 025·4: the last leg clears when Nib simply keeps going toward the door, as in the reference |
| A real bypass found and closed | 023·2: running right behind the fourth bullet skipped the rest; now it does not, with its own wrong route |
| Tolerance (one press 2 f late) | holds for nearly every action; weakest: 024·3 (24 of 28; pressing 2 f early 0 of 9) |
| VTC (suite 27) | pass |

### 8.4 The owner's hand play and the two fixes (2026-12-21)

The owner played Level 021–025 on the OPPO (QA app) and asked for two changes; both are in the specs.

| Request | Cause | Change | Checked |
|---|---|---|---|
| **024·5:** holding a direction while falling carries Nib two floors on, past the trap | after the bump under the ceiling he still steered at full run speed, and the next floor but one was within reach | `control_rule.bump_run_scale` 0.4, in 024·5 only: from the bump until the landing he steers at 40 % of the run speed. The door stands 24 pt nearer (x 1152), so the last jump still works | 432 jumps from each of the floors 1, 2, 4 and 5, standing and running, every time of the press: before, skips from each; now 0. Suite 35 keeps 16 per floor and fails when the scale is put back to 1.0. The bot's presses may come 2 frames late in 40 of 40 cases |
| **Buttons of Level 022–027** as in the earlier levels | 022–024 had the reference's sizes (30 × 18, 30 × 20, 26 × 17) | 32 × 12, half stays out when pressed, the shared terrain look, as in 014·3: 022·4, 023·1, 023·2, 023·4, 023·5, 024·1, 024·2, 024·3. The places and the zones that press them did not change. Level 025, 026 and 027 have no buttons | suite 35 measures every button of 022–027; the bot clears and the wrong routes still fail |

Verdicts: 021 OK; 022·4 "hay oke", 022·5 OK; 023·1–4 cleared, 023·5 OK; 024·1, 024·2 and 024·4 cleared, 024·3 OK, 024·5 fixed as above
and played again on 2026-12-22 (below); 025·1, 025·2 and 025·5 cleared, 025·3 and 025·4 OK. Deaths read from the QA save: 21 in 023·1–4, 16 in 024·1–2, 16 in 025·1–2.

Full regression after both fixes (`qa_scope.py batch --force`, 2026-12-21 16:36): 586 tests, 585 pass, 0 fail, 1 skip; `build_batch01.py 1-25 --check` clean.

**2026-12-22, 024·5 played again:** the owner is satisfied and asked for 50 % steering instead of 40 % ("40 hơi ít"). At 50 % a jump taken from the
last points of floor 2 or 5 (or on coyote time) caught the edge of the floor after the next one by ≈ 2 pt: 18 of 414 jumps from each. So the near
edges of floors 4 and 7 stand 16 pt further right (x 544 and 1120; the door's teeth go with them) and `bump_run_scale` is 0.5. Measured with 1098 jumps from each
of the floors 1, 2, 4 and 5 (every point from 30 before to 30 past the edge, 18 press times): no skip. The bot's presses may still come 2 frames late
in 40 of 40 cases; probe: no softlock, no bypass. The owner played the 50 % build the same day: OK. 022·1, 022·2 (the cage stays) and 022·3 were called OK too.

### 8.5 Still owed

1. **Pencil: done (2026-12-21).** Board 72 holds all 25 cards (base, player, triggered, late, DEV), redrawn from the spec, looked at
   and exported to `docs/screenshots/phase-4-5/design_gate/`. G13 is **met**.
2. **OPPO.** Round done 2026-12-21 ([report](BATCH_05_OPPO_QA_REPORT.md)).
3. **By hand:** the owner has played (§8.4); 024·5 was accepted on 2026-12-22, in its 50 % build. Nothing left.
4. **G14: approved by the owner 2026-12-22.**
