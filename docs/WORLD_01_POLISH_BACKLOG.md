# World 01 Polish Backlog

Open gameplay, design-sync and technical items found while building World 01. Created at the Phase 4.1 closeout (2026-12-11) from [PHASE_4_1_IMPLEMENTATION_REPORT.md](PHASE_4_1_IMPLEMENTATION_REPORT.md) §6 and [PHASE_4_1_PERFORMANCE_REPORT.md](PHASE_4_1_PERFORMANCE_REPORT.md).

**Phase 4.1.1 R1.1 (2026-12-14):** [WORLD_01_GAMEPLAY_SCALE_AND_PHYSICS_REPORT.md](WORLD_01_GAMEPLAY_SCALE_AND_PHYSICS_REPORT.md) proposes the fix route for W01-011 (HOLE-02): a collider synced to the visible body (24 × 36) and spike hazards synced to the art. It changes no code yet; the items below stay open until R1.2 and R1.3.

**Phase 4.1.1 R1.2 (2026-12-14):** [WORLD_01_PHYSICS_PROTOTYPE_REPORT.md](WORLD_01_PHYSICS_PROTOTYPE_REPORT.md). P-S is prototyped in the debug Physics Lab only. Measured: P-S support ends within 2 pt of the sprite edge (W01-011 / HOLE-02 fix route works in the lab). New finding for R1.3/R2: with the 24 pt collider a running Nib crosses 24 pt holes, so trap holes must be ≥ 48 pt (rule approved by the user 2026-12-14; collider unchanged). No item is closed: production stages still use the current physics.

**Phase 4.1.1 R1.2.1 (2026-12-14):** [WORLD_01_PHYSICS_FEEL_REFINEMENT_R121.md](WORLD_01_PHYSICS_FEEL_REFINEMENT_R121.md). Reference jump re-measured (head 58 px, ≈ 0.43 s, 104–106 px); arc variants P-S2–P-S4 added to the lab for the user's choice. No item is closed.

**Phase 4.1.1 R1.3 (2026-12-14):** [WORLD_01_ENGINE_REWORK_REPORT.md](WORLD_01_ENGINE_REWORK_REPORT.md). P-S2 approved as the official physics; engine fixes for HOLE-01, HOLE-02, HOLE-03, HINT-01 and W01-002 with one regression test each (suite 24). W01-010 and W01-013 are fixed in the engine. W01-002, W01-011 and W01-012 are fixed in the engine but stay *In progress* until the redesigned stages are verified in R2 / R3. **W01-001 and W01-003 stay open** until they are checked on the redesigned stages.

**Phase 4.1.1 (2026-12-14):** the difficulty audit ([WORLD_01_BATCH_01_DIFFICULTY_AUDIT.md](WORLD_01_BATCH_01_DIFFICULTY_AUDIT.md) §4):
- adds W01-010 … W01-013;
- proposes closing W01-001 (the narrow windows are now wanted) and W01-003 without changes.

Decisions wait for the user.

**Visual Polish Gate closed (2026-12-14):** G2 Sunset Mint approved for World 01 ([g2-final/README.md](research/r2-0/visual-polish/g2-final/README.md)). Added W01-014 (brick margin render performance) and W01-015 (7 traps not yet verified on P-S2). Both are R3 / R4 work and do not delay R2.1. R2.1 ([WORLD_01_BATCH_01_REDESIGN_REPORT.md](WORLD_01_BATCH_01_REDESIGN_REPORT.md)) redesigns the stages behind W01-001, W01-002, W01-003, W01-006 and W01-012; each stays open until its redesigned stage is built and checked in R3 / R4.

**R2.1 redesign done (2026-12-14, waiting at the Design Gate).** Pencil board 50 holds all 25 stages. How each item relates to the redesign:

| Item | Stage | Status after R2.1 |
|---|---|---|
| W01-001 | 003·4 | Redesigned. The dodge minimum is re-decided at **≥ 8 f at D4** (no longer 14 f). Re-time on P-S2 in R3 |
| W01-002 | 005·2, 005·5 | Both stages use the 8 f lock. Verify on the phone in R3 / R4 |
| W01-003 | 001·2 | The cracking ledge is gone. The new take-off on island L (≈ 10 f) is measured in R3 and played in R4 |
| W01-004 | 002·5 | **Superseded**: the sinking step is gone. The new shelter dip is checked for head clearance in R3 |
| W01-005 | 004·2 | **Superseded**: the decay now runs behind Nib at run speed; the blink and `keep_revealed` are gone |
| W01-006 | 005·2 | Designed out: no Nib spot sits under the 580 line. Check on the phone in R4 |
| W01-007 | 002·4, 002·5, 003·4, 004·4, 005·2, 005·4 | **Superseded**: the Phase 4.1 boards are replaced by board 50 (old boards marked SUPERSEDED). Close it when R3 builds from board 50 |
| W01-012 | 001·1, 001·5 | Both Dips are removed and no R2.1 stage uses `nervous_floor`. Close it in R3 once the legacy stages are retired |
| W01-014, W01-015 | all | Unchanged, R3 |

The redesign adds no new backlog item. Its R3 risks are listed per stage in the report (§4–§8), and the engine needs in §9.

**R3 Godot done (2026-12-14, waiting at the Gameplay Review Gate).** All 25 stages built from board 50; report [WORLD_01_BATCH_01_R3_TEST_REPORT.md](WORLD_01_BATCH_01_R3_TEST_REPORT.md). No item is closed without the user's play; proposals:

| Item | R3 result | Proposal |
|---|---|---|
| W01-001 | 003·4 walk-back band 11 f (≥ 8 f rule met), dodge starts 28 / 30 f | Keep open until the dodge is played on the OPPO (user decision R2.1) |
| W01-002 | 005·2 and 005·5 use the 8 f lock on grounded flip lines (a mid-air flip never throws Nib back); letting go survives, holding the old key dies (suite 21) | Keep open until played on touch (R4) |
| W01-003 | 001·2 take-offs 11 / 8 f | Keep open until R4 |
| W01-004 | 002·5 shipped without a sinking step | Close after R4 |
| W01-005 | 004·2 decay at run speed, no blink | Readability in R4 |
| W01-006 | 005·2 spawn and every Nib spot on the 576 floor, buttons under it | Check on the phone in R4 |
| W01-007 | R3 built from board 50; the R3 deviations (report §4) are not drawn back on the board | Close the old item; draw the §4 deviations on board 50 after the gate |
| W01-012 | No R3 stage uses `nervous_floor`; the legacy Level 001 scenes are replaced (tests keep a fixture copy) | Close |
| W01-014 | Not measured on the OPPO yet (the perf pass waits until the user has played) | Keep open |
| W01-015 | `pickup`, `hidden_spikes`, `moving_exit`, `hidden_platform` now ship on P-S2, covered by suites 19 / 21 / 22 per stage; no dedicated per-trap test yet | Keep open |
| W01-016 (new) | Difficulty estimator off by 2 tiers on 9 of 25 R3 stages (layered designs over-counted, control stages under-counted) | P3, recalibrate when Batch 02 adds data |
| W01-017 (new) | 004·5: a non-stop climb drops free; the drifting embers block the drop only after ≈ 1.4 s on T4 (card: a timed drop) | P2, decide after R4 |

**R4 play and Visual Trap Consistency Review (2026-12-15).** The user played all 25 stages on the OPPO: the gameplay is good; the
one finding is that disguised trap pieces looked different from terrain before they fired. Fixed in the renderer only (no
gameplay, timing or physics change); report [WORLD_01_VISUAL_TRAP_CONSISTENCY_REPORT.md](WORLD_01_VISUAL_TRAP_CONSISTENCY_REPORT.md).

| Item | Result | Proposal |
|---|---|---|
| W01-014 | OPPO `r3` pass with the brick margins on: 25 / 25 stages at 57.6–59.4 FPS, p95 ≤ 20.3 ms, PSS 184–190 MB flat | Close at the Gameplay Review Gate |
| W01-018 (new) | Godot 4.7.2 export with text→binary conversion empties `StageDef.solution` and `tags` (`PackedStringArray`); gameplay does not read them, the on-device bot does. Debug perf builds use `editor/export/convert_text_resources_to_binary=false` (not committed) | P3: store the two fields in a form that survives conversion, or keep the debug-build switch; re-check on the next Godot update |
| W01-019 (new, fixed) | Trap pieces readable before they fire: 002·4 roof block (mint top under the roof), 003·4 clusters 12 pt under their stubs, 003·5 wall foot, 004·3 slab, 001·4 pillar | Fixed (`BlockVisual` drawn as joined terrain at rest, cluster stub piece); suite 27 guards it. Close after the user's re-check |

**Final Touch Controls Review (2026-12-15).** The user accepted the Level 001–005 gameplay; the controls were re-measured against the reference on the OPPO with real touch and matched (W01-020, [WORLD_01_TOUCH_CONTROLS_REVIEW.md](WORLD_01_TOUCH_CONTROLS_REVIEW.md)). Touch zones are verified with W01-002's flip stages 005·2 and 005·5 (suite 28).

**Decisions on 2026-12-15:**
- The user approved Visual Trap Consistency as mandatory for all 200 levels.
- W01-018 is recorded here with no separate phase.
- The Level 001–005 gameplay items stay **Open** until the user accepts them on the phone. Passing tests do not close them.

**Phase 4.1.1 closeout (2026-12-15).** The user played the latest release APK on the OPPO, confirmed the touch
controls and formally accepted Level 001–005: the 25 stages, P-S2, camera REF, G2 Sunset Mint, the brick margins,
the character / object scale, the minimal HUD, the touch controls, Visual Trap Consistency and the current Trap
Engine. Level 001–005 is no longer redesigned or made harder. Backlog review against that acceptance:

| Item | Decision | Evidence |
|---|---|---|
| W01-001 | **Closed** (decision) | 003·4 rebuilt (walk-back band 11 f ≥ the 8 f rule set in R2.1), played on the OPPO in R4 and accepted |
| W01-002 | **Fixed** `28b26b0` · closed | Flip lock 8 f (suite 24), 005·2 / 005·5 on touch (suite 28), played on the OPPO and accepted |
| W01-003 | **Closed** (decision) | 001·2 rebuilt (take-offs 11 / 8 f), played and accepted. The 3-player outside playtest is not done; it stays a Phase 4.5 world-level check, not a Level 001 change |
| W01-004, W01-005 | **Closed** (superseded) | 002·5 has no sinking step; 004·2 decays at run speed with no blink; both played and accepted |
| W01-006 | **Closed** | Every Nib spot on the 576 floor, buttons under it (suite 25, suite 28 OPPO layout), checked on the phone |
| W01-007 | **Closed** (superseded) | The Phase 4.1 boards are replaced by board 50. The R3 build deviations that board 50 does not draw are carried as W01-022 |
| W01-010 | **Fixed** `28b26b0` · closed | Suites 22 and 24 |
| W01-011 | **Fixed** · closed | All 25 production stages set `baseline_physics` (P-S2 collider 24 × 36); suite 24 edge tests; played |
| W01-012 | **Closed** | No production scene uses `nervous_floor` (only the legacy test fixtures do) |
| W01-013 | **Fixed** `28b26b0` · closed | Suite 24; no hint, badge or line in any R3 stage (suite 21) |
| W01-014 | **Closed** | OPPO pass 25 / 25 at 57.6–59.4 FPS, PSS flat 184–190 MB |
| W01-017 | **Closed** (decision) | 004·5 accepted as played; Level 001–005 gameplay is frozen |
| W01-019 | **Fixed** `5e6c9ac` · closed | Suite 27; re-checked by the user on the OPPO |
| W01-020 | **Fixed** `8854514` · closed | Suite 28; buttons confirmed by the user on the OPPO |
| W01-008, W01-009, W01-016, W01-018 | **Open** | Not fixed; unchanged deadlines |
| W01-015 | **Open** (not verified) | The traps ship inside R3 stages and pass suites 19 / 21 / 27, but there is still no dedicated P-S2 test per trap. Deadline moved to "before a Phase 4.2+ stage uses one" |
| W01-021 (new) | **Open**, moved to Phase 6 | Multi-device QA: touch controls and camera REF on aspects other than 20:9 are checked by math and layout tests only (suites 25, 28); one phone only |
| W01-022 (new) | **Open**, Phase 4.5 | R3 build deviations ([R3 report](WORLD_01_BATCH_01_R3_TEST_REPORT.md) §4) not yet drawn back on board 50 (no evidence that they are) |

**Only the R1.3 engine fixes above are implemented** (W01-010, W01-013 fixed; W01-002, W01-011, W01-012 in progress). The closeout only records the other items. Gameplay changes are made in Phase 4.5 (Full World 01 QA and polish), unless an item has an earlier deadline. Batches 4.2–4.4 add their own items here.

**Priority**

| Priority | Meaning |
|---|---|
| **P1** | Breaks an approved rule, or blocks reuse of a mechanic. It must be fixed by its deadline. |
| **P2** | Readability or fairness risk. Confirm with a human playtest, then fix or close. |
| **P3** | Cosmetic, a missing feature, or a technical watch item. |

**Status values:** Open · In progress · Fixed (commit) · Closed (decision recorded).

## Summary

| ID | Stage / area | Issue | Priority | Deadline | Status |
|---|---|---|---|---|---|
| W01-001 | L003 S4 Ride and Dodge | Dodge windows ≈ 10 f and 12 f, below the approved 14 f minimum | **P1** | Phase 4.5 | Closed 2026-12-15 (decision: 003·4 rebuilt, band 11 f ≥ 8 f, played and accepted on the OPPO) |
| W01-002 | L005 S5 Flip Lines | Holding a direction overrides the flip's velocity reversal | **P1** | Before any stage reuses flip lines; Phase 4.5 at the latest | Fixed `28b26b0`, closed 2026-12-15 (suites 24 / 28, played on touch) |
| W01-003 | L001 S2 Landing Lies | Tight take-off from the cracking ledge B | P2 | Phase 4.5 (human playtest) | Closed 2026-12-15 (decision: 001·2 rebuilt, played and accepted; outside playtest is a Phase 4.5 check) |
| W01-004 | L002 S5 Tide | Is the sinking step readable? | P2 | Phase 4.5 (human playtest) | Closed 2026-12-15 (superseded by 002·5, played) |
| W01-005 | L004 S2 Ember Bridge | Is the decay rhythm readable? | P2 | Phase 4.5 (human playtest) | Closed 2026-12-15 (superseded by 004·2, played) |
| W01-006 | L005 S2 Off-beat | Jump button covers Nib's feet at the spawn | P2 | Phase 4.5 | Closed 2026-12-15 (floor ≤ 576, buttons under it; suites 25 / 28; checked on the phone) |
| W01-007 | Pencil ↔ Godot | 6 stages with build deviations not drawn back into Pencil | P2 | Phase 4.5 | Closed 2026-12-15 (superseded by board 50); remaining R3 deviations tracked as W01-022 |
| W01-008 | Compact Level Card | No stage list | P3 | Phase 4.5 (design decision) | Open |
| W01-009 | Startup / engine | 100 ms startup frame; engine memory warnings | P3 | Watch every batch; decide in Phase 4.5 | Open |
| W01-010 | Every `collapsing_floor` (001·1, ·2, ·5, 004·1) | **HOLE-01**: the falling segment carries Nib, who can jump out of the opened hole | **P1** | Phase 4.1.2 | Fixed `28b26b0`, closed 2026-12-15 (suites 22, 24) |
| W01-011 | Hole edges | **HOLE-02**: Nib stands with 80 % of the sprite over a hole (collider half-width 9 pt) | P2 | Phase 4.1.2 (with the physics decision) | Fixed, closed 2026-12-15 (all 25 production stages on P-S2; suite 24) |
| W01-012 | 001·1, 001·5 `nervous_floor` | **HOLE-03**: a visible 12 pt dip that never drops Nib reads as a broken hole | P2 | Phase 4.1.2 | Closed 2026-12-15 (no production scene uses `nervous_floor`) |
| W01-013 | Touch controls, every reversed rule | **HINT-01**: the arrows swap while reversed, which neutralises the mechanic on touch | **P1** | Phase 4.1.2 | Fixed `28b26b0`, closed 2026-12-15 (suites 21, 24) |
| W01-014 | Sunset Mint margin walls (`view_mask.gd`, `SunsetMint.draw_margins`) | Brick margins drawn out to `MARGIN_REACH` 640 pt (and `REACH` 6000) though the OPPO shows ≈ 160 pt per side; render cost not measured | P3 | R3 (with the first Sunset Mint stages) | Closed 2026-12-15 (OPPO 25 / 25 at 57.6–59.4 FPS, PSS flat) |
| W01-015 | Traps `fake_floor`, `shifting_gap`, `disappearing_platform`, `moving_exit`, `pickup`, `fake_exit`, `hidden_spikes` | Not fully verified on P-S2 (R1.3 checked them on legacy physics only) | P2 | R3, before a redesigned stage uses one | Open: no dedicated P-S2 test per trap yet; deadline is now before a Phase 4.2+ stage uses one |
| W01-016 | Difficulty estimator | Off by 2 tiers on 9 of 25 R3 stages | P3 | Recalibrate with Batch 02 data | Open |
| W01-017 | 004·5 | A non-stop climb drops free before the embers block the drop | P2 | Decide after R4 | Closed 2026-12-15 (decision: accepted as played; Level 001–005 frozen) |
| W01-018 | Android export (Godot 4.7.2) | Text→binary conversion empties `StageDef.solution` / `tags`; the on-device bot needs them | P3 | Tracked here, no separate phase (user, 2026-12-15); re-check on the next Godot update | Open |
| W01-019 | 001·4, 002·4, 002·5, 003·4, 003·5, 004·3 | Disguised trap pieces looked different from terrain before firing | P1 | R4 | Fixed `5e6c9ac`, closed 2026-12-15 (suite 27, re-checked by the user) |
| W01-020 | Touch controls (`ui/hud/touch_controls.gd`) | Left / Right / Jump felt off-hand: 16 pt gap, Right 70 px left of the reference, small hit areas; held move lost on Restart; control touches did not confirm retry | P1 | Phase 4.1.1 | Fixed `8854514`, closed 2026-12-15 (suite 28, confirmed by the user on the OPPO) |
| W01-021 | Touch controls, camera REF (other screens) | Aspects other than 20:9 (16:9, 21:9, 4:3, cutouts) verified by math and layout tests only (suites 25, 28); one phone (OPPO 20:9) used | P2 | Phase 6 (mandatory multi-device QA); a smoke check in Phase 4.5 if a second device is available | Open |
| W01-022 | Pencil board 50 ↔ Godot | R3 build deviations (R3 report §4: 002·2 pounce, 003·1 delay, 003·4 band, 003·5 hold, 004·1 zone, 004·5 E3, 005·2 / 005·5 grounded strips, 005·3 rows) not confirmed as drawn on board 50 | P3 | Phase 4.5 (Pencil ↔ Godot sync of World 01) | Open |
| W01-023 | 006·4 Vanishing Bridge | Stepping back onto the dropped Lip left Nib alive on the pit floor's corner (970, 576): Restart-only softlock | **P1** | Phase 4.2.1 (owner, 2026-12-16) | Fixed in Phase 4.2.1, closed 2026-12-16 (pit floor and spikes run on under the Lip; spec wrong route + suite 19) |
| W01-024 | 006·3, 006·5, 007·1–007·5, 008·3, 009·4 | Feasibility probe "pause-stuck": after a 2 s pause the scripted rest no longer clears (script desync or softlock, not confirmed) | P3 | Check by hand before Phase 4.5; no gameplay change until confirmed | Open (owner, 2026-12-16) |
| W01-025 | 008·3 Compartments | Validator `CEILING_REACH` (info): the static estimate ignores the hatch that opens the way up | P3 | None: recorded false positive | Closed 2026-12-16 (owner: false positive, no change) |
| W01-026 | Test runner / engine (technical) | Flaky `14_navigation.test_settings_open_close_100_cycles_no_growth` (object samples −32 … +33 against a ±20 limit); exit leak warnings (2 RIDs, 5 ObjectDB); "Unicode parsing error" printed in `00_project` compile | P3 | Technical backlog; no refactor round now (owner, 2026-12-16) | Open |
| W01-027 | Release export (Phase 6, store) | Bot / validator code ships in the release (`core/validation/*`: SolutionBot, level validator, difficulty estimator, QaSpec; `perf_trace` autoplay): only locked (`OS.is_debug_build()`), not removed | **P1 before store** | Phase 6, before the first store build | Built 2026-12-23 (`tools/android/store_export.py`); close with the first signed store build |
| W01-028 | Release export (Phase 6, store) | Design metadata and internal data ship in level data (`goal`, `mechanic`, `tags`, … in `data/levels/*.res`), never shown | **P1 before store** | Phase 6, before the first store build | Built 2026-12-23 (same tool); close with the first signed store build |
| W01-029 | Release export (Phase 6, store) | Check the real APK / AAB contents after each store export (file list, strings), not only `check-release` | **P1 before store** | Phase 6, every store build | APK check built and clean 2026-12-23; **open: AAB**, and to be run on every store build |
| W01-030 | Fonts (Phase 6, store) | Pixelify Sans LD (modified Pixelify Sans, OFL 1.1): keep the copyright and licence notices with the app (OFL text shipped / in the credits), check the renamed family and the font's name table | **P1 before store** | Phase 6, before the first store build | Built 2026-12-23 (Settings → General → Licences); open: owner's look on the phone |

## Items

### W01-001 · L003 S4 Ride and Dodge — dodge windows below the minimum · P1

- **Issue.**
  - The two ceiling clusters drop as Nib passes under them on the moving block.
  - The player dodges by walking against the ride. The windows are about **10 f and 12 f** (positions-only model, then bot-verified).
  - The approved minimum for World 01 is **14 f** ([WORLD_01_CONTENT_PLAN.md](WORLD_01_CONTENT_PLAN.md), board 39.4).
  - The windows came from build tuning: the drop zones moved ahead of the clusters so the spikes would hit a still rider (see the comment in `tools/levels/batch01/l003.py`).
- **Fix direction.** Widen both windows to at least 14 f, without making a still rider safe. Options, in this order:
  1. Lengthen the shake (0.35 s now) or slow the fall, so a walking rider gets more frames.
  2. Move each drop zone half a tile, keeping it ahead of its cluster.
  3. Slow the block's ride.
  - Keep the read of board 39.4 (walk against the ride). Keep D4.
- **Acceptance criteria.**
  - [ ] Both dodge windows are ≥ 14 f, measured with the bot's window search in fixed step and recorded in the stage comment.
  - [ ] Standing still on the block still dies (declared wrong move in suite 21).
  - [ ] The intended solution clears (suite 19); the D-estimate stays within one tier of D4.
  - [ ] The validator shows 0 errors; the spikes still start below the HUD band.
  - [ ] Played by hand on the phone: the dodge reads as fair after one death.
  - [ ] [DIFFICULTY_SYSTEM.md](DIFFICULTY_SYSTEM.md) and board 39.4 match the final numbers.

### W01-002 · L005 S5 Flip Lines — held input cancels the flip · P1

- **Issue.**
  - A flip line swaps left / right and reverses the current speed (a short back-slide).
  - If the player holds a direction through the line, the held input sets the velocity again on the next frame, so the back-slide does not happen.
  - The stage is still fair and clears, and it is not used as a wrong move. But for players who hold, the trap is softer than the board shows.
  - Any later stage that reuses flip lines would inherit this.
- **R1.3 (2026-12-14).** Measured: the defect shows when the thumb *changes* button at the line (the new button points the other way, and with instant turn it cancelled the back-slide on the next frame: 0 back-slide frames, keyboard and touch). Holding the same button already slid back. Fixed with `Player.push_x` and `ControlRule.flip_lock_frames` (8): 8 back-slide frames in every case, control returns on the 9th frame with no lag. Tests: suite 24 `test_w01002_*` (the suite-20 test the criteria name lives there). Open until 005·5 is redesigned and played on the phone.
- **Fix direction.**
  - In `control_rule`, make the reversal win over held input for a short, fixed time after the flip (for example 6–10 frames), or apply it as an impulse that input cannot cancel at once.
  - Keep it per stage. **Do not change global player physics** (`PlayerTuning`).
  - Then decide whether "hold through the line" becomes a declared wrong move.
- **Acceptance criteria.**
  - [ ] A unit test in suite 20: holding a direction through a flip line produces the back-slide (velocity sign changes for the designed number of frames).
  - [ ] L005 S5's intended solution clears; its D-estimate stays D5.
  - [ ] Other control rules (reverse, jump remap, jump strength) and Levels 001–004 are unchanged: suites 19–21 pass.
  - [ ] Played by hand on the phone, with and without holding.
  - [ ] Done before a Phase 4.2–4.4 stage uses flip lines; such a stage's design must reference this item.

### W01-003 · L001 S2 Landing Lies — tight take-off · P2

- **Issue.** The hop from the cracking ledge B to the top needs the take-off after the landing. The open-loop phone replay missed it twice (about 45 pt early) before clearing. The real-time margin test `03_traps.test_margin_s02_platform_takeoff_window` passes, but this is a D1 stage early in the game.
- **Fix direction.** Human playtest first, with at least 3 players who have not seen the stage. If more than one player dies there more than twice, widen the window (ledge B height or crack timing) without changing the troll.
- **Acceptance criteria.**
  - [ ] Playtest notes recorded (players, deaths at this jump).
  - [ ] Either closed with a recorded decision, or fixed with the margin test updated and still passing.
  - [ ] The stage stays D1; suites 03, 19 and 21 pass.

### W01-004 · L002 S5 Tide — sinking step readability · P2

- **Issue.** A build deviation: the step next to the fake door sinks flush while the spike tide passes, then rises again for the way up. Without it, standing on the step would skip the designed shelter. New players may not notice the step sinking, or may read its return as a new trap.
- **Fix direction.** Human playtest. If it is misread, add a short tell (a shake or dust before sinking, a memory mark after) using existing trap features. Do not change the timing.
- **Acceptance criteria.**
  - [ ] Playtest: players understand the step after at most one death there.
  - [ ] Any tell follows Troll First, Fair Second (no warning before the first trigger).
  - [ ] Suites 19 and 21 pass; board 38.5 is updated (see W01-007).

### W01-005 · L004 S2 Ember Bridge — decay rhythm readability · P2

- **Issue.** Five hidden stones vanish in order: the first 1.2 s after the first landing, then one every 0.85 s. The embers mark the stones. The rhythm is the whole stage. First-time players may not read the embers as markers in time, and the stage could become memorisation.
- **Fix direction.** Human playtest. If needed, give the next stone's ember a short pulse before its stone becomes stable, or slow the first step. Keep D3.
- **Acceptance criteria.**
  - [ ] Playtest: most players clear within the declared 1–3 deaths.
  - [ ] Found stones are still kept through a death and hidden by Restart Stage (suite 20).
  - [ ] Suites 19–21 pass.

### W01-006 · L005 S2 Off-beat — jump button over Nib · P2

- **Issue.** Nib spawns at the right edge (x 768). For the first second, the jump button ring is drawn over Nib's feet. The validator's HUD rules only check doors and spawns against the top HUD, not the touch controls.
- **Fix direction.**
  - Move the spawn left, or mirror the stage start, keeping the beat distances.
  - Or extend the validator with a `SPAWN_UNDER_TOUCH_CONTROLS` rule using the touch control footprint measured on the phone, and fix every stage it reports.
- **Acceptance criteria.**
  - [ ] On the phone, Nib is fully visible at the spawn of 005 · 2.
  - [ ] If the validator rule is added: it runs over all levels and reports 0 errors.
  - [ ] Suites 18, 19 and 21 pass; the "old beat" wrong move still dies.

### W01-007 · Pencil ↔ Godot sync for 6 stages · P2

- **Issue.** Six stages were adjusted during the build and the Pencil boards still show the approved originals ([PHASE_4_1_IMPLEMENTATION_REPORT.md](PHASE_4_1_IMPLEMENTATION_REPORT.md) §5):

| Stage | Build deviation | Board |
|---|---|---|
| 002 · 4 Climb Chase | Top ledge and door beside the landing block (door x 240), clear of the HUD | 38.4 |
| 002 · 5 Tide | The step sinks while the tide passes, then rises again | 38.5 |
| 003 · 4 Ride and Dodge | Exit ledge and lift one tile lower; ceiling stubs 3 tiles; drop zones ahead of the clusters | 39.4 |
| 004 · 4 Stones Under Embers | Door moved; stones 1 and 3 moved apart (tiles 14 and 12) | 40.4 |
| 005 · 2 Off-beat | Beat hops of 14 frames | 41.2 |
| 005 · 4 Spring Legs | Second spring line half a tile left | 41.4 |

- **Fix direction.**
  - Redraw each board from the built stage: layout, states, zones and solution.
  - Add the HUD and touch-control footprint as a guide layer so door spots are not designed under the HUD again.
  - Do this after W01-001 and W01-006, so the boards show the final numbers.
- **Acceptance criteria.**
  - [ ] Each of the 6 boards matches the Godot stage (positions within 1 tile, same traps, timings and solution).
  - [ ] Exports in `design/screenshots/batch01/` are refreshed.
  - [ ] The .pen file is saved in the app (Cmd+S) before the commit.
  - [ ] §5 of the implementation report is marked as synced.

### W01-008 · Compact Level Card has no stage list · P3

- **Issue.** On short screens (all phones in landscape) the Compact Level Card shows the level, a status line, 5 stage pips and the play / restart tile. There is no way to see or pick a stage, and no tap-through to a stage list (there is no stage list screen).
- **Fix direction.** Design decision first: is stage select wanted at all (it changes the "play the level through" feel)? If yes, design it in Pencil (board 43 family) for approval, then build it. Options: tap-through to a stage sheet, or replay a completed stage from the pips.
- **Acceptance criteria.**
  - [ ] Decision recorded by the user.
  - [ ] If built: approved Pencil board; works at 844 × 390 and 1024 × 768; suite 15 covers it; locked stages cannot be opened.

### W01-009 · Startup frame and engine memory warnings · P3 (watch)

- **Issue.**
  - **Startup:** the final Phase 4.1 APK had one 100.5 ms frame in the first 10 s after a cold start, and boot p95 / p99 were 1–3 ms above the M6 sample. Warm starts had 51–77 ms. In-play frame time is unchanged.
  - **Engine memory warnings** (Godot 4.7.2, investigated in Phase 4.0, reproduced without project code in `tools/repro/`):
    - `ObjectDB instance(s) leaked at exit`: 1 in the Phase 4.1 soak, 4 in Phase 4.0;
    - Control growth of about 30–40 B per Control ever created;
    - headless-only messages.
- **Fix direction.**
  - Record a cold start (3 samples, first one truly cold) and the soak's exit warnings in every batch report.
  - If the startup spike grows past 120 ms, or appears in play, profile the boot (`PERF_TRACE` marks) and move work off the first frames.
  - Recheck the engine warnings on each Godot update.
- **Acceptance criteria.**
  - [ ] Every batch report (4.2–4.4) lists the startup max frame and the exit warnings.
  - [ ] By Phase 4.5: startup max frame ≤ 100 ms over 3 cold starts on the QA phone, or a recorded decision.
  - [ ] The ObjectDB leak count stays bounded (not per cycle) in the 20-minute soak.

### W01-014 · Sunset Mint brick margins — render performance · P3

- **Issue.** The approved design keeps decorative brick walls on both screen sides. The trial draws them in `ViewMask` with `SunsetMint.draw_margins` out to `MARGIN_REACH` 640 pt beside the room (and a 6000 pt mask reach), while the OPPO shows only about 160 pt per side. Nothing was measured on the device yet.
- **Rules (keep the approved look).**
  - No Node per brick; draw in one `CanvasItem` (or a cached texture / `MultiMesh` if needed).
  - No collision for the decor.
  - No `queue_redraw()` every frame: redraw only when the view or the room changes.
  - Limit draws to the visible margin (the screen rect from `Stage.fit_view`), plus a small pad.
- **Fix direction.** In R3, with the first production stages in Sunset Mint, measure on the OPPO: draw calls, FPS, frame time, CPU, GPU and RAM, with and without the margins. Optimise only if the cost is visible. **No separate optimisation phase; R2.1 is not delayed.**
- **Acceptance criteria.**
  - [ ] OPPO numbers recorded in the R3 report (draw calls, FPS, frame time p95, CPU, GPU, RAM) for a Sunset Mint stage.
  - [ ] The margins create no nodes per brick and no collision (suite 26 already checks decor-only).
  - [ ] No per-frame redraw; drawing outside the visible area is bounded.
  - [ ] The look matches Pencil board 49.

### W01-015 · Seven traps not verified on P-S2 · P2

- **Issue.** R1.3 moved the shared traps to P-S2, but these seven were only checked on the legacy physics ([WORLD_01_ENGINE_REWORK_REPORT.md](WORLD_01_ENGINE_REWORK_REPORT.md)): `fake_floor`, `shifting_gap`, `disappearing_platform`, `moving_exit`, `pickup`, `fake_exit`, `hidden_spikes`.
- **Fix direction.** In R3, before a redesigned stage ships with one of them, add a P-S2 test for it: support off together with the visual for the floor removers (HOLE-01/02 rules, holes ≥ 48 pt), correct reset on death and Restart, and the hurtbox matching the art for `hidden_spikes`.
- **Acceptance criteria.**
  - [ ] One P-S2 regression test per trap (suite 22 / 24 family).
  - [ ] Every R2.1 stage that uses one lists it in its R3 risk notes.
  - [ ] Played on the OPPO in R4.

### W01-023 · 006·4 Vanishing Bridge — Lip pocket softlock · P1 (closed)

- **Issue.** After landing on the ledge, walking back onto the dropped Lip dropped Nib onto the pit floor's right corner (970, 576). The 24 pt P-S2 collider stood on 1.6 pt of floor past the last tooth's hazard (inset 3 pt), the 18 pt hurtbox missed it: alive, Restart only.
- **Fix (Phase 4.2.1, owner 2026-12-16).** The pit floor and the `Pit` spike row run on two modules under the Lip column (x 960–1008, 28 → 30 teeth). They sit inside the Lip until it drops (nothing new to see: VTC); after the drop the hole kills like the rest of the pit. No stage redesign, no trap removed, no easier route.
- **Acceptance criteria.**
  - [x] Spec wrong route "step back onto the Lip from the ledge: the hole kills" fails on the old scene and passes on the fix (suite 19 `spec_wrong_routes_die`).
  - [x] Stepping back to any x 962–1000 dies (cause = hazard) and respawns.
  - [x] Level 006 scope green; Level 001–010 otherwise byte-identical.

### W01-024 · Feasibility pause-stuck points · P3

- **Issue.** `tools/levels/feasibility_probe.gd` pauses 2 s after each standing step: in 006·3 (8 points), 006·5 (1), 007·1 (2), 007·2 (3), 007·3 (2), 007·4 (1), 007·5 (1), 008·3 (1), 009·4 (1) the scripted rest no longer clears and Nib stays alive. Most are moving-block / spring stages where a fixed script loses sync; a player may simply wait for the next cycle. Data: [BATCH_02.md](BATCH_02.md) §Feasibility.
- **Fix direction.** Play each point by hand (or a bot route that waits for the next cycle). Only a confirmed softlock becomes a fix item, decided by the owner.
- **Acceptance criteria.**
  - [ ] Each point marked "desync" or "softlock" with evidence.
  - [ ] No gameplay change without the owner's decision.

### W01-026 · Test-runner and engine noise · P3 (technical)

- **Issue.** (1) `14_navigation.test_settings_open_close_100_cycles_no_growth` fails now and then: the object-count samples moved between −32 and +33 from 2026-12-10 to 2026-12-16 against a +20 limit (fails 2026-12-15 +33, 2026-12-16 +24). (2) Exit warnings: 2 CanvasItem RIDs and 5 ObjectDB instances leaked. (3) A "Unicode parsing error … NUL character" line printed during `00_project.test_all_scripts_compile` (the test passes).
- **Fix direction.** No refactor round now. When the runner is next touched: measure the settings cycle after a warm-up cycle, find the file that prints the Unicode error, recheck the exit warnings on each Godot update (see W01-009).
- **Acceptance criteria.**
  - [ ] The settings cycle test is stable over 10 full runs.
  - [ ] The Unicode line is explained or gone.

### W01-027 … W01-030 · Release export clean-up before the store · P1 (Phase 6)

Owner, 2026-12-18 (Batch 03 closeout, [PHASE_4_3_CLOSEOUT_REPORT.md](PHASE_4_3_CLOSEOUT_REPORT.md) §5): mandatory
before any store release; not done now because level production does not need it.

- **W01-027 · bot and validator code.** Today the release carries `core/validation/*.gdc` (SolutionBot, level
  validator, difficulty estimator, QaSpec) and the `perf_trace` autoplay code, locked behind
  `OS.is_debug_build()`. Remove them from the production export entirely (export filter + no `class_name`
  references from shipped scripts), not just lock them.
- **W01-028 · design metadata.** `data/levels/*.res` carries design text (`goal`, `mechanic`, `tags`, …) that the
  game never shows. Strip it (or split it into dev-only data) for the production export; keep what the game reads.
- **W01-029 · real export contents.** After each store export (APK and AAB), list the files and search the strings
  (solutions, QA hooks, debug data, test tools); `qa_app.py check-release` alone is not enough.
- **W01-030 · font licence.** `art/fonts/PixelifySansLD-Bold.ttf` is a modified Pixelify Sans (SIL OFL 1.1, no
  Reserved Font Name, family renamed "Pixelify Sans LD"): ship the OFL text and copyright notices (credits /
  licences screen), keep the name table consistent, re-check before release.
- **2026-12-23.** `python3 -I tools/android/store_export.py build` makes the store APK from a stripped copy of the project: the repository, the
  debug and the QA builds keep everything. Before exporting, all 156 stages of 001–032 are loaded once and the game is booted. The check then
  lists the files and reads the strings, compiled scripts included: 868 files, 0 findings; the same check on the QA APK gives 500, so it does find
  what it looks for. The record (file list, SHA-256) is `build/store/store_export_record.json`, local only. The APK is unsigned and has not run on a phone.
  The AAB needs the Gradle build template, which this project does not use yet (Phase 6).
- **Acceptance criteria.**
  - [x] A store export has no `core/validation/`, no autoplay code, no solutions, no QA data, no design metadata.
  - [ ] The export's file list and strings are checked and recorded for APK and AAB.
  - [x] The OFL notices for every shipped font (Pixelify Sans LD included) are in the app and the repo. Suite 16 compares every font file with the screen.
