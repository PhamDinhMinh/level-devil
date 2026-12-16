# Batch 03 · Card quality review, L011–L015 (25 draft stages)

Date 2026-12-16. Read-only audit, before the Design Gate. Nothing was changed in specs, generated files or tests.

**Sources**
- Stage specs: `tools/levels/batch03/l011.py` … `l015.py`.
- Card data: `design/specs/l011.json` … `l015.json`. The `.pen` board was not opened.
- Generated sections of `docs/BATCH_03.md`: overview, mapping, routes, evidence and feasibility.
- Last full regression: `tests/output/scope_batch.json` (440 tests, 0 failed, 2026-12-16 22:43). The suite 19 windows, the tier estimates and the suite 27 look checks come from this run.
- Video triage: `docs/research/batch03_unknowns_*.md`.
- Rules: `docs/LEVEL_PRODUCTION_GUIDE.md` §0 and §11.

**How each check was made**
- **Reveal at frame 0.** I listed every saw, spike row and stone block that the card's Player view (`base`) shows inside the 1296 × 720 room, then compared that list with the R/A text.
- **Bypasses and softlocks.** I worked through each spec's trap timeline and terrain by hand. Anything that needs a Godot run to confirm is marked **needs verification**.

**Severity**
- **blocker:** must be fixed before the Design Gate. None was found.
- **should-fix:** fix it, or get an explicit owner decision.
- **note:** record it; no change needed.

**Terms**
- **Soft dead-end:** Nib is alive, cannot reach the door any more, and nothing will kill him. Only a deliberate death or Restart ends the life. The 014·5 E2 guard (approved by the owner on 2026-12-16) treats this case as a softlock, so this review applies the same rule.

## Summary table

Tier = declared / estimated by suite 19. Window = narrowest take-off window measured by suite 19. The floor is 7 f for D4 and 6 f for D5. "–" means no window was measured (flight stages, rides, sinks, wraps).

| Stage | VTC | Reveal before trigger | Bypass | Softlock | R kept | A added | Windows / tier | Verdict |
|---|---|---|---|---|---|---|---|---|
| 011·1 | ok | none | **jump at the saw's turn skips R2/R3 (needs verification)** | none | 3/3 | yes (pop-up in race) | 8 f · D4/D3 | ISSUE |
| 011·2 | ok | none | none found | none | 4/4; **R2 rule contradicted by video** | yes (roller) | 9 f · D4/D3 | ISSUE |
| 011·3 | ok | none (saw r 24 shows by design) | none (run-on = spring route) | corridor bait (any move kills): note | 6/6 | yes (ledge pop-up) | 11 f · D5/D4 | PASS |
| 011·4 | ok | none (shaft saws by design) | none | none (MidSaw sweeps the corridor) | 5/5 | yes (MidSaw) | 8 f · D5/D6 | PASS |
| 011·5 | ok | none | none | **2 soft dead-ends** | 4/4 | yes (Saw2b) | – · D5/D4 | ISSUE |
| 012·1 | ok | none | **ceiling flyer passes over A1 (open, documented)** | none | 4/4; **R4 has no reference support** | A1 can be neutralised, A2 yes | – · D3/D5 | ISSUE |
| 012·2 | ok | none (B2 stub by design) | none found | none | 6/6 | yes (lid teeth) | – · D4/D6 | PASS |
| 012·3 | ok | rows by design | none found | none (rows close) | 6/6 | yes (walk tooth, thin pedestal) | – · D5/D7 | PASS |
| 012·4 | ok (door wrap drawn as a dip) | none | none found | none | 4/4 | yes (P4 shift, P7 teeth) | – · D4/D6 | PASS |
| 012·5 | ok | none (R3 stub by design) | none found | none | 9/9; **R1 stub armed vs video retracted** | yes (R2 drop, L1 jump) | – · D5/D5 | ISSUE |
| 013·1 | ok | none | none found | none | 3/3 | yes (C2End weak, LandTeeth) | 11 f · D4/D6 | NEEDS PHONE (right half) |
| 013·2 | ok | none | none (islands block a sky walk) | bay left of P4 after I4 teeth: any flip kills (note) | 3/3 | yes (I3, I4 teeth) | 18 f · D5/D6 | NEEDS PHONE (door) |
| 013·3 | ok | none | none (I3 line cannot be avoided) | on I2 after P2 fell: any move kills (note) | 2/2 | yes (P2, I3) | 14 f · D4/D6 | NEEDS PHONE (right half) |
| 013·4 | ok | none (blocks rest below the room) | none found | none | 2/2; **block sides safe, video says they kill (softer)** | yes (2nd lane) | 14 f · D5/D4 | ISSUE |
| 013·5 | ok | none (low saws by design) | **chase may be skipped by air flips (needs verification)** | none | 5/5 | yes (shaft saw, B2) | 9 f · D5/D7 | ISSUE |
| 014·1 | ok | none | none (probe stuck=2 explained) | after LandTeeth via the floor: spring kills (note) | 8/8 | yes (2nd strip, land teeth) | **7 f = D4 floor** · D4/D6 | PASS |
| 014·2 | ok | none (plates below the room) | none found | **start-ledge dead-end after E is gone** | 10/10 | yes (ledge front, modest) | 16 f · D5/D7 | ISSUE |
| 014·3 | ok (buttons in terrain colour) | none | none (shelf-1 gap needs passing saw 1) | none | 8/8 | yes (Strip2) | 10 f · D5/D7 | PASS |
| 014·4 | ok | saw r 4.5 by design | none found | none (constant sink kills) | 7/7 | yes (wall teeth) | – · D5/D5 | PASS |
| 014·5 | ok | none | none | fixed (E2 guard at 23 s) | 11/11 | yes (door teeth, 14 f) | 8 f · D5/D6 | PASS |
| 015·1 | ok | none | none | none (steerable wrap fall) | 3/3 | yes but small (estimate D1) | – · D3/**D1** | PASS (note) |
| 015·2 | ok | none (row below the room) | none (one gap pass is forced) | none | 4/4 | yes (ledge teeth) | – · D5/D4 | PASS |
| 015·3 | **bar teeth show at frame 0** | **Bar tips y 708–720** | none (lip closes the top) | **dead-end after SafeTeeth** | 4/4; **plug trigger height contradicted** | yes (safe teeth) | – · D5/D5 | ISSUE |
| 015·4 | switch look differs from L14 | none (belt below the room) | 3 run-on clears explained (belt phase) | none | 3/3; **R3 belt contradicted by video** | yes (T3 stub) | – · D5/D5 | ISSUE |
| 015·5 | ok | none | **EdgeTeeth zone can be jumped: right-wrap skip (needs verification)** | none | 6/6 | yes, if the zone holds | 11 f · D5/D6 | ISSUE |

**Checks that pass for all 25 stages**
- Suite 27 is green for L011–L015:
  - disguised pieces are pixel-identical to terrain;
  - the rest look is exact after a reset;
  - hidden traps show and play nothing while they wait;
  - one tooth size per stage.
- Every R row is RETAINED with mapped nodes. No row is marked dropped or softened.
- Every stage has at least one ADDED row.
- Every declared tier is within 2 tiers of the estimate.
- Every measured window meets its floor.
- Every card has the Player, Triggered and Late views, the DEV overlay (zones and/or labels plus the solution path), R/A notes, wrong routes and decisions.

## Findings (level and stage order)

### 011·1 Turnabout
- **should-fix (needs verification): a jump at the saw's left turn may skip R2/R3.**
  - Evidence: the patrol saw stops and grows only when it is jumped while moving left (`jump_over_dir=-1`, l011.py:77). The decision at l011.py:109 says that direction is UNKNOWN.
  - Scenario: Nib waits near x 340 and is over the saw at its left turn (x 400). The saw then moves right, away from him, so it never stops, grows or rolls. Nib runs 244 pt/s against the saw's 220, so he stays ahead and reaches the pop-up and the door before the saw's next turn at 920. No wrong route covers this.
  - Proposal: add the wrong route "jump it at its left turn". If it clears, set `jump_over_dir 0` (both directions) until the phone check answers.

### 011·2 Turn Decision
- **should-fix: the R2 chase rule is contradicted by the video.**
  - Evidence: triage item 011-2a. In the reference, later left turns with Nib far past the saw (x 495 and 781) did not start a chase.
  - Our draft re-decides the chase at every left turn (`turn_end -1`), and the wrong route "cross it, then wait" (l011.py:158) depends on that.
  - The decision at l011.py:169 ("does not contradict it") is stale: the owner was at x 781 at that turn.
  - Proposal: either relabel the every-turn chase as an ADDED row (harder than the reference, so allowed), or switch to "decided once" and drop or change that wrong route. Fix the decision text either way.
- **note:** the decision at l011.py:173 calls the no-chase crossing "≈ 6 f". That would be below the D4 floor of 7 f, but suite 19 measures 13 f and 9 f for this stage. Re-word it, or re-measure that specific crossing.

### 011·4 S-Maze
- **note:** a straight fall between the swapped shaft saws fits a 6 pt band (decision, l011.py:344); the drift is the readable way.
- **note:** triage item 011-4d. In the reference the shaft saws run down about 0.13–0.2 s after Nib's first step, not on landing. Ours starts earlier, so it is harder. Record it, or align.

### 011·5 Saw Riders
- **should-fix: two soft dead-ends.**
  - (a) If Nib rides saw 1 all the way back, he is alive on the start ledge with no saw left, because there is one round trip per life. The spec already says "the pit or Restart is the way out" (l011.py:428).
  - (b) If Nib waits in the opening and misses saw 3, he is alive in the slot with nothing coming. Saw 3 makes one pass, fired by the x line at 992 (l011.py:370), and Saw2b fires once (l011.py:366).
  - Proposal: apply the 014·5 rule. Either repeat saw 3 (and saw 1) while Nib is still in that area, or add a guard hazard that ends the life after a set time. The phone check "does saw 1 come again" may decide (a).
- **note:** triage item 011-5a. In the reference, contact with a flying saw's side does not kill; ours kills. Ours is harder, and it leaves an 18 f step-off window at the bounce. This needs an owner decision: keep it as an ADDED difference, or make the sides safe.

### 012·1 Rising Ledge
- **should-fix (open, documented): a ceiling flyer passes over the A1 ceiling teeth.**
  - Evidence: l012.py:259 and BATCH_03 "Decisions".
  - Proposal: as the doc says, fire A1 later (so it drops onto a flyer at the ceiling) or extend it to the top band. The owner decides.
- **should-fix: R4 "a started run turns 57 pt before the left wall" has no reference support.**
  - Evidence: triage item 012-9. The measured "turns" were releases of an L tap; no wall turn was ever seen.
  - It is mapped as RETAINED (WallTurn, l012.py:212 and :240).
  - Proposal: drop R4, or reclassify WallTurn as an ADDED helper. Update the decision text at l012.py:256.

### 012·2 Pillar Drop
- **note:** the lid over the door was added because "the pre-flap walk is free" (l012.py:329). Triage item 012-1 shows that in the reference any L / R press on the ground starts the auto-run. The lid is still harmless and makes the stage harder. Update the decision text only.

### 012·5 Bumper Chain
- **should-fix: R1's stub stays armed after R1's slide; in the reference it retracts.**
  - Evidence: triage item 012-17. In the reference R1's stub is retracted from the slide-up until the L1 turn, about 6.8 s, so R1 is not a bumper during that time.
  - Ours keeps it armed (l012.py:517; decision l012.py:586–587), so R1Turn can turn Nib during that time. R7's "lure" should only exist from the L1 turn.
  - Proposal: retract R1Stub on the R1 slide and re-arm it on L1Turn. Re-run the "follow R1's lure" wrong route.

### 013·1 / 013·2 / 013·3 (phone needed)
- **NEEDS PHONE:**
  - The right halves of 013·1 and 013·3 are our own placeholders.
  - 013·2's door was never seen, and it is still open whether I3 and I4 shrink and how far the sky slides.
  - These decide the layout, so the stages cannot be approved as final before the landscape replay.
- **note (013·1):** A1 (C2End) only punishes riding to the end of the ceiling; the solution flips down before x 816. It is a real but weak addition.
- **note (013·2):** after the I4 teeth come down, a Nib who flipped down left of P4 is stuck in that bay, and any flip kills him. The same kind of note applies to 013·3: on I2 after P2 has fallen, any move kills. These are "the next input kills" states, not silent dead-ends.

### 013·4 Flip Block
- **should-fix: the flip block's sides are safe in ours, but they kill in the reference.**
  - Evidence: triage item U11, one clear side death at c02 46.13.
  - Ours is a solid block with teeth only on top and bottom (`spiked=True`, `crush=True`; l013.py:277–282).
  - This is softer than the reference and breaks the Additive rule.
  - Proposal: kill on side contact (spiked sides, or a hazard on each side face).
- **note:** triage item U16. The reference spawn is on the lower middle bar, and the opening is to walk left off the bar and flip up in the lane. Ours spawns at x 96 (l013.py:272). Item U13: ours re-enters mid-life sooner, so it is harder.
- **note:** the card's Late view shows "no new trap". The DEV overlay has no zones, which is expected because the blocks have no trigger rectangles.

### 013·5 Saw Chase
- **should-fix (needs verification): the chase may be skipped by flipping in the air.**
  - Evidence: the chase saw starts only from a FLOOR landing inside x 912–1104 (`zone_require="floor"`, l013.py:349), and flips are allowed in the air (`flip_in_air`, l013.py:31).
  - Scenario: Nib flips down from the corridor ceiling and back up in mid-air under the 1008 block. He reaches x < 912 without ever standing on the floor, so R3 never starts. The pit still opens and the door is reached on the ceiling.
  - Proposal: add a wrong route that attempts this. If it clears, add a fallback x-line trigger (any state, heading left, x ≈ 900). Phone check §E3 already asks "landing or x line ≈ 1026".

### 014·1 Spike Corridor
- **note:** the narrowest window, 7 f, sits exactly on the D4 floor (suite 19, take-off 13). The probe's stuck=2 results are explained as script desyncs (l014.py decisions).
- **note:** a Nib who drops back down the gap after LandTeeth pop can only use the spring again, and its arc lands on those teeth. This is a "next input kills" state.

### 014·2 Rising Plates
- **should-fix: soft dead-end on the start ledge.**
  - After the sink starts, C, D and E run on a timer (l014.py:179–190) and nothing comes back.
  - Scenario: Nib floats back from pillar A to the start ledge (l014.py:168) and waits until plate E is gone (about 15.7 s after the sink). He is then alive with no route to the door.
  - This is the same class as 014·5 before its guard.
  - Proposal: a guard such as the 014·5 one (the start ledge drops, or the ceiling saws fall on it, about 2 s after E is gone). Or confirm on the phone that the reference behaves the same way, and record that.

### 014·3 Speed Buttons
- **note:** the saw-2 drop delay (2.2 s here, 2.97 s measured) is an open owner decision; ours is harder.
- **note:** the floor buttons are terrain-coloured humps (gap 3, no new art). See 015·4 for the cross-stage switch look.

### 014·5 Plate Conveyor
- **note:** the E2 guard at 23 s closes the softlock (owner-approved). E1 rises 0.25 s early ("never slower") and is listed for the owner. Transfer windows: B3 → P1 62 f; P3 → door 14 f.

### 015·1 Pillar Swap
- **note:** the estimator reads D1 with no difficulty signals; D3 is declared. A1 (NewTeeth) only halves the landing area on the right part, from 144 pt to 72 pt. Consider a stronger addition at the Design Gate.

### 015·3 Closed Niche
- **should-fix (VTC): the spiked bar shows at frame 0.**
  - The bar's teeth poke 12 pt into the room at rest. The card's Player view shows a 12-tooth up row at y 708–720, x 240–528. The block itself sits at y 720 (l015.py:217).
  - In the reference the bar is unseen until it rises ("missed: ... the rising spike bar", `batch03_l15_measured.md` S3).
  - The spec decision ("hidden below the bottom edge") is not met.
  - Proposal: rest the block at y ≥ 732 (move −156 in the same 0.22 s), or hide its teeth until it moves.
- **should-fix: dead-end after SafeTeeth.**
  - Once SafeTeeth fire, B4's teeth cover x 1152–1248. The only untoothed part of B4 (x 1248–1296) lies under the right wall (bottom 432), so it can be entered only sideways through the 48 pt tunnel. There is 33 pt between the wall and the tooth tips, and Nib is 36 pt tall.
  - Scenario: a Nib who lands on B4's safe part after the plug and jumps away within 0.3 s, instead of walking right, can never reach the door again. He can stand on B1 or wrap-fall forever.
  - Proposal: let SafeTeeth retract after about 1 s (`up_time`); a stop still dies at 0.3 s. Or add a guard.
- **should-fix (fidelity): plug trigger height.**
  - Triage item L15-6: in the reference the plug fires on an x line at any height. In 7 of 8 fires Nib was at the bottom edge, falling out of gap 2.
  - Ours only fires in y 48–480 (l015.py:212).
  - Proposal: extend the line to the full height (y 0–720), then re-check that the "jump from block 1" wrong route still dies.

### 015·4 Trunk Switches
- **should-fix (fidelity): R3 saw belt.**
  - Triage items L15-7 and L15-8: in the reference the belt starts at bump B (0.22 s after T2 opens) and rolls in from the left edge as a front at about 122 pt/s. Ahead of the front the bottom is still open, and the owner won by racing the front.
  - Ours rises everywhere in 0.3 s on the first bottom exit in column 3 (l015.py:288–289).
  - The R row text claims the measured logic, so the row is RETAINED in name only.
  - Proposal: fire the belt from BumpB and bring the saws in from the left as a front, keeping the slit drop as the end. Re-derive A1 and the wrong routes.
- **note:** the bypass=3 finding is explained as belt-phase alignment (decision). With the slit clear about 2/3 of each 0.78 s period, a blind drop survives about 2/3 of the time, so the end is weak until R3 matches the reference.
- **note (cross-stage VTC): switch look.**
  - The 015·4 bumps are stone blocks (l015.py:275–278).
  - The 014·3 floor buttons and 014·4 wall buttons are terrain-coloured humps (l014.py:269, :356).
  - Both are honest switches that the player steps on or touches. Proposal: one switch look for both, an owner art decision.
- **note:** the header comment at l015.py:19 ("Engine finding (not fixed here)") is stale; the saw rise was fixed in commit a7e948b.

### 015·5 Five Bands
- **should-fix (needs verification): the right-wrap skip is still open.**
  - A1 is meant to close that skip, but its trigger is an 8 pt wide zone, 48 pt high (y 96–144) (l015.py:416).
  - A P-S2 jump (60 pt high) keeps Nib's 36 pt body above y 96 for about 0.19 s, or 47 pt of travel. Only 32 pt of travel is needed to clear the zone.
  - So a jump from about x 1130 should pass over the trigger, wrap, and reach the door at 304 without firing EdgeTeeth or the giant saw. That skips both R6 and A1. The take-off window is about 3–4 f.
  - Proposal: make EdgeTeeth's trigger full C0 height (y 0–144) and add this jump as a wrong route.

### General
- **note (cards):** the card data has no per-card DRAFT / NOT APPROVED flag.
  - UNKNOWN items are marked in the text ("Decision: UNKNOWN (phone check) …").
  - Commit d3190d2 says the Pencil board shows them in pink; that was not checked (`.pen` not read).
  - Several open owner decisions are prose, not "UNKNOWN" lines: 012·1 ceiling band, 014·3 2.2 s vs 2.97 s, 014·5 E1 0.25 s early. Give them an explicit "OWNER DECISION" prefix so the board highlights them.
- **note (windows):** 10 stages have no measured window: L012 (flight taps), 011·5, 014·4 and 015·1–015·4. Their floor check is not applied. Tap and ride timing is only covered by the bots and the wrong routes.
- **note (coverage):** the feasibility probe does not model flight, flips in the air or wrap jumps. Every bypass marked "needs verification" above falls in those gaps.

## Needs a Godot run (not done here)
1. 011·1 jump over the saw at its left turn (bypass of R2/R3).
2. 013·5 double flip in the air past the 1008 block without standing on the floor (chase skipped).
3. 015·5 jump over the EdgeTeeth zone from about x 1130, then wrap to the door (skips A1 and R6).
4. 015·3 jump off B4's safe part after the plug, confirming the door can no longer be reached.
5. 014·2 return to the start ledge after the sink and wait until E is gone (alive, no route).
6. 015·3 frame-0 screenshot of the bar tips at the bottom edge (touch-button overlay included).
