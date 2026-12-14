# World 01 · Batch 01 Redesign Report (R2.1, Level 001–005)

> **Status: R2.1 done, waiting at the Design Gate (2026-12-14).** Design and docs only: no Godot stage, save schema or physics change. The 25 stages exist as Pencil boards (board 50). Whether they are **harder than the reference is not settled here**. The Pencil numbers show more trap layers and tighter windows, but the verdict comes from R3 gameplay (bot windows on P-S2) and the user's R4 play of all 25 stages on the OPPO.

## 1. Scope and sources

- **Goal (user, 2026-12-14).** Every stage of Level 001–005 is harder, more surprising and has more trap layers than the reference stage it answers. Each keeps the reference's mechanic, challenge and trap order, but uses our own layout. No simplification, and no reference asset or exact layout is copied.
- **Inputs.**
  - The audit: [WORLD_01_BATCH_01_DIFFICULTY_AUDIT.md](WORLD_01_BATCH_01_DIFFICULTY_AUDIT.md) §6 (per-stage record and proposal).
  - The camera standard: [WORLD_01_CAMERA_REFERENCE_REPORT.md](WORLD_01_CAMERA_REFERENCE_REPORT.md).
  - The physics: P-S2 ([PHYSICS_TUNING.md](PHYSICS_TUNING.md)).
  - The visual kit: Sunset Mint, Pencil board 49.
- **Standards applied on every board.**
  - Room 1296 × 720 seen through a 1280 × 720 view, with a fixed camera per stage.
  - P-S2: run 244 pt/s, apex 60 pt, air time 0.433 s, running jump ≈ 105 pt, coyote 2 f, no jump buffer.
  - 48 pt module, 24 pt tile, 15 pt spike teeth; trap holes ≥ 48 pt.
  - Nib at the official size.
  - Lowest floor at y ≤ 576, with the buttons under the 580 line.
  - The HUD (Pause, 5 pips, Restart) never covers a door, a spawn or a decision spot.
  - Brick margin walls.
- **Rules applied** (audit §7.2, R1.3 and the user's R2.1 brief):
  - No hint that gives the answer away: no rule badge, no rule lines, no memory marks, no cracks or colour before a collapse, no arrow swap when the controls reverse, no `keep_revealed`.
  - No safe rest spot added only to lower the difficulty.
  - A collapse leaves a real hole (HOLE-01).
  - Every trap resets on death and on Restart.
  - Relocating traps move to fixed targets (no luck).
  - A stable solution exists once the mechanic is understood.
  - No fake difficulty and no impossible situation.

### Window budget (P-S2, 60 fps)

| Action | Window |
|---|---|
| Running jump over a 48 pt pit | 23 f |
| Running jump over a 96 pt pit | 11 f |
| Running jump over a 120 pt pit | 5 f |
| Running jump over a 144 pt pit | impossible without a super jump |
| Running jump over a 48 × 15 spike set | ≈ 10 f |
| Jump with 90 pt of clear height | ≈ 86 pt long, 0.35 s |
| Jump with 72 pt of clear height | the feet rise only 36 pt; spike strips cannot be jumped |

Tier floors ([DIFFICULTY_SYSTEM.md](DIFFICULTY_SYSTEM.md)): D3 ≥ 8 f, D4 ≥ 7 f, D5 ≥ 6 f, D6 ≥ 5 f (one action at most).

## 2. Where the designs are

- **Pencil.** `design/level-devil.pen`:
  - Board **50**, "R2.1 · World 01 Batch 01 redesign · Level 001–005" (id `b8qhEA`). It holds:
    - the stage kit (the room sky and the room overlay components);
    - one column per Level.
  - The 25-stage overview is the top-level frame **50.0**, left of board 50 (id `nJvJH`). It was moved out of the board because stages placed far inside the very large board exported as blank PNGs.
- **Each stage card holds:**
  - the reference line;
  - 2–4 player-facing states (start, trigger, intermediate, post-trigger), with the pressed button shown where an input matters;
  - one developer view (zones, triggers, distances, the solution path), marked "DEV OVERLAY · not player-facing";
  - DEV notes with the triggers, speeds, timing, sizes, tier, bypass analysis and R3 risks.
  - No design note sits on a player-facing view.
- **Old boards.** Boards 37.0–41.5 (Phase 4.1 designs) are kept and renamed "… · SUPERSEDED by 50.x (R2.1, 2026-12-14)".
- **PNG exports** (`design/screenshots/r2-1/`):
  - [00_overview_25_stages.png](../design/screenshots/r2-1/00_overview_25_stages.png): the start view of every stage.
  - `level_001_overview.png` … `level_005_overview.png`: each Level's full column of cards.
  - `001-1_early_floor.png` … `005-5_flip_lines.png`: one card per stage (names in each section below).

## 3. Summary

The "Ref" columns come from the audit. "Layers" counts distinct traps or deceptions a player must get past. The R3/R4 verdict is open for every stage.

| Stage | Ref tier | **Our tier** | Layers (ref → ours) | Narrowest designed window | Main R3 risk |
|---|---|---|---|---|---|
| 001·1 Early Floor | D2 | **D3** | 1 → 2 | 11 f | airborne Nib must not fire A |
| 001·2 Landing Lies | D3 | **D3** | 2 → 3 | ≈ 10 f | L's 15 f delay across all landing spots |
| 001·3 Moving Hole | D3 | **D3** | 1 → 2 | 7–8 f naive, ≥ 8 f learned | P2 refire while airborne |
| 001·4 Don't Stop | D3 | **D4** | 2 → 4 | wave margin 10 f | wave head start (bot) |
| 001·5 Last Laugh | D4 | **D4** | 2 → 4 | wave margin 8 f | door hop must not hit Nib |
| 002·1 Jump Bait | D3 | **D3** | 2 → 3 | ≈ 10 f | new speed-conditioned trigger |
| 002·2 Three Minds | D5 | **D5** (spike) | 3 → 4 | 6–8 f | windows at clear height 90 |
| 002·3 Pick a Shaft | D4 | **D4** | 2 → 5 | crawler 6–7 f | **crawler window vs the D4 floor (7 f)** |
| 002·4 Climb Chase | D3 | **D4** | 1 → 3 | wave margin 6 f | **6 f margin vs the D4 floor (7 f)** |
| 002·5 Tide | D4 | **D5** | 2 → 5 | 0.3 s spare, 6 f margin | head clearance in D1 |
| 003·1 Push Back | D3 | **D3** | 1 → 2 | ≈ 10 f | R's delay across landing spots |
| 003·2 Pit and Pusher | D4 | **D4** | 2 → 3 | ≈ 8 f | pusher spawn overlap |
| 003·3 One Block, Three Jobs | D5 | **D5** | 3 → 4 | ≈ 6 f | charge window, push vs crush at the ledge |
| 003·4 Ride and Dodge | D3 | **D4** | 2 → 5 | ≥ 8 f (to measure) | W01-001 re-timed on P-S2 |
| 003·5 Closing Wall | D5 | **D5** | 2 → 3 | 10 f under pressure | pillar landing coverage |
| 004·1 Ember Trail | D2 | **D3** | 1 → 2 | 11 f | pickup on P-S2 (W01-015) |
| 004·2 Ember Bridge | D3 | **D4** | 3 → 5 | decay margin ≥ 6 f | decay margin with the decoy hop |
| 004·3 Don't Jump Here | D2 | **D3** (breather) | 1 → 2 | 23 f | jump-press trigger on a slab |
| 004·4 Stones Under Embers | D4 | **D5** | 2 → 3 | 6–8 f (S1 hop) | hop length on touch |
| 004·5 Embers Bite | D6 | **D6** | 2 → 4 | ≥ 5 f (one) | drift gap at the final drop |
| 005·1 Mirror Start | D2 | **D4** | 1 → 3 | 10 f, reversed | reversed windows on the bot |
| 005·2 Off-beat | D3 | **D5** | 1 → 3 | ≈ 10 f | flip line vs landing spans |
| 005·3 Jump Switch | D5 | **D5** | 3 → 4 | ≈ 7 f | one sink per cycle |
| 005·4 Spring Legs | D4 | **D4** (breather) | 1 → 3 | ≥ 6 f (to tune) | super jump under the 360 roof |
| 005·5 Flip Lines | D6 | **D6** | 2 → 4 | 23 f (the danger is the direction) | W01-002 on the phone |

**Tier ranges against the approved curve:**

| Level | Targets met |
|---|---|
| L001 | D3–D4 ✓ |
| L002 | D3–D5 ✓ (002·2 is the spike stage) |
| L003 | D3–D5 ✓ |
| L004 | D3–D6 ✓ (004·3 is the breather) |
| L005 | D4–D6 ✓ (005·4 is the breather) |

**Tier compared with the reference.**
- **Eleven stages are one or two tiers above it:** 001·1, 001·4, 002·4, 002·5, 003·4, 004·1, 004·2, 004·3, 004·4, 005·1 and 005·2.
- **Fourteen stages keep its tier:** 001·2, 001·3, 001·5, 002·1, 002·2, 002·3, 003·1, 003·2, 003·3, 003·5, 004·5, 005·3, 005·4 and 005·5. For these, "harder" rests on more layers and tighter timing within the same tier. Each one is a stage to watch in R4.

**Old Phase 4.1 problems removed in every stage:**
- the shakes, cracks, creaks and dust before a collapse or a block;
- the grind and rail of the moving pit;
- the grooves left by spike rows;
- the arrow swap, rule badge, drawn lines and cues;
- `keep_revealed`, flashes, wobbles and memory marks;
- slow chases (0.67–0.8× run);
- the friendly lift;
- the avoidable switch ember.

**`nervous_floor` (W01-012).** The two Dips (001·1 and 001·5) are removed. No R2.1 stage uses `nervous_floor`. The two shallow dips in 002·5 are a different object: a static 24 pt floor notch, and one of them sinks for real.

## 4. Level 001 · Floor Lies (D3–D4)

Overview: [level_001_overview.png](../design/screenshots/r2-1/level_001_overview.png)

### 001·1 Early Floor · D3 · [001-1_early_floor.png](../design/screenshots/r2-1/001-1_early_floor.png)

1. **Reference mechanic.** L1 S1: one floor tile ahead of a grounded runner opens ≈ 0.38 s before he arrives.
2. **Old version's problems.** A harmless 12 pt dip (HOLE-03), then a strip that dropped only under a grounded Nib after a 0.9 s shake, with cracks remembered. A walker crossed in 0.44 s. D1, and naive play survived. The drop also carried Nib (HOLE-01).
3. **Upgraded design.** Travel is reversed (right → left), from spawn 1176 to the door at 120.
   - Floor A (600–648) drops when a grounded Nib's front is within 73 pt (0.30 s).
   - Floor B (552–600), just past A, drops when Nib lands on it from the air.
4. **Traps kept.** The look-ahead drop with no tell.
5. **Traps and layers added.**
   - B, which punishes the panic jump.
   - Reversed travel direction.
   - The dip is removed.
6. **Why it should be harder.** The reference answer (a jump as the hole opens) now dies unless the jump clears 96 pt. The player must take off in the last 11 f, or stop and jump from the edge.
7. **Tier.** D3.
8. **Timing and distances.**
   - A trigger 73 pt (0.30 s); reaction 7–18 f.
   - Hole A + B is 96 pt, an 11 f window.
   - A standing jump from the edge gives ≈ 105 pt (1-frame acceleration).
9. **Bypass analysis.**

   | Attempt | Result |
   |---|---|
   | Holding run | falls into A |
   | Spamming jump | lives only with a 96 pt jump (the intended answer) |
   | Jumping over the trigger zone | lands in the zone, on A or on B; all fire |
   | Waiting outside the zone | fires nothing |
   | Coyote | adds ≤ 2 f at A's edge |
10. **Risks for R3.**
    - A must not fire for an airborne Nib over the zone.
    - B's landing test needs `was_on_floor = false`.
    - Both reset.

### 001·2 Landing Lies · D3 · [001-2_landing_lies.png](../design/screenshots/r2-1/001-2_landing_lies.png)

1. **Reference mechanic.** L1 S2: a tile drops ahead, then the tile in front of the door drops as the player lands. Two jumps are needed back to back.
2. **Old version's problems.**
   - A 0.35 s shake with a creak, and cracks remembered.
   - A 48 pt hole against a 122 pt jump.
   - No back-to-back jump. D1.
   - W01-003 (a tight take-off from a cracking ledge).
3. **Upgraded design.**
   - Start on a ledge (48–240, y 480).
   - Hole A (432–528, 96) opens on a grounded Nib within 110 pt.
   - Landing on island L (528–600) opens hole C (600–696, 96) at once.
   - L itself drops 15 f (0.25 s) after the landing.
   - The door is at 1176.
4. **Traps kept.** The drop ahead; the drop triggered by the landing.
5. **Traps and layers added.**
   - L drops after a delay.
   - Holes are 96 pt instead of 48.
   - No shake and no cracks.
6. **Why it should be harder.** The second jump is forced into a ≈ 10 f window right after a landing. Stopping kills, and so does jumping at once.
7. **Tier.** D3.
8. **Timing and distances.**
   - Walking off the ledge lands near 318, so A opens ≈ 0.42 s ahead; a jump off the ledge lands nearer (≈ 0.22 s).
   - Jump A in its last 11 f.
   - Jump C in frames 5–14 after the landing on L.
9. **Bypass analysis.**

   | Attempt | Result |
   |---|---|
   | Stopping on L | L drops |
   | Bunny hop on the landing frame | lands in C |
   | Jumping from the ledge over A | lands on A or L; both fire |
   | Holding run | falls into A |
   | Coyote | ≤ 2 f at L's edge |
10. **Risks for R3.**
    - Measure L's 15 f from the landing frame.
    - Check the window for every landing spot on L (6–12 f).
    - W01-003 closes only after R4.

### 001·3 Moving Hole · D3 · [001-3_moving_hole.png](../design/screenshots/r2-1/001-3_moving_hole.png)

1. **Reference mechanic.** L1 S3: a visible 2-tile pit slides ≈ 2.5 tiles toward the player when he comes within ≈ 2 tiles, with no delay.
2. **Old version's problems.** A 0.35 s grind, a 0.6 s slide and a rail memory gave ≈ 1 s to react. D2.
3. **Upgraded design.**
   - Pit P1 (528–624) slides 96 toward a grounded Nib within 144 pt, taking 0.15 s (≈ 640 pt/s), to a fixed spot (432–528).
   - Pit P2 (1008–1104) slides 72 away, to 1080–1176, on a jump press inside 912–1008, so the natural jump lands in it.
   - The door is at 1212.
4. **Traps kept.** The pit that slides toward the player, with no delay.
5. **Traps and layers added.**
   - P2 with the opposite rule.
   - A slide four times faster.
   - No rail.
6. **Why it should be harder.** Two visible hazards with opposite rules. The lesson of P1 (jump early and wait) is wrong at P2.
7. **Tier.** D3.
8. **Timing and distances.**
   - Naive reaction window 7–8 f.
   - Learned answer: step into P1's zone and stop (a 9 pt slide), then a standing jump.
   - At P2: hop once in its zone, walk on, and jump from 1080.
9. **Bypass analysis.**

   | Attempt | Result |
   |---|---|
   | Jumping over P1's zone | lands on its edge or in P1's new spot (the end point is fixed) |
   | Standing still | fires nothing |
   | A long jump at P2 from outside its zone | cannot clear 96 + 96 |
10. **Risks for R3.**
    - P2 must ignore presses while Nib is airborne after it fires.
    - The door must not be under P2's new spot.
    - Both pits reset.

### 001·4 Don't Stop · D4 · [001-4_dont_stop.png](../design/screenshots/r2-1/001-4_dont_stop.png)

1. **Reference mechanic.** L1 S4: the tile in front of the spawn drops on the first step, then the floor collapses behind in a wave at ≈ 1.47× run with ≈ 0.95 s of head start.
2. **Old version's problems.** Two waves at 0.8× run, a stone rest pillar and a spiked slab. Holding right cleared it. D2.
3. **Upgraded design.**
   - S0 (120–168) drops on the first move (≥ 6 pt) or the first jump.
   - A wave at 317 pt/s (1.3× run) starts with a 1.03 s head start.
   - A pillar (576–672, top 528) must be climbed, and sinks 0.5 s after a stop.
   - A hanging block (720–912) has spike tips at 495: a jump hits them, walking passes under.
   - The door is at 1200.
4. **Traps kept.** The spawn drop; the collapse wave.
5. **Traps and layers added.**
   - The pillar that must be climbed, which sinks after a rest.
   - The spikes that punish a panic jump.
   - A fixed head start.
6. **Why it should be harder.** Four layers instead of two, and a chase at the reference's pace that leaves no rest spot.
7. **Tier.** D4.
8. **Timing and distances.**
   - Wave margin ≈ 10 f at the door for a runner who never stops.
   - Take-off range for the pillar climb ≈ 14 f.
9. **Bypass analysis.**

   | Attempt | Result |
   |---|---|
   | Jumping off the pillar | hits the spikes |
   | Waiting at the spawn | S0 fires only on movement, the wave only after S0 |
   | Holding run without the pillar jump | stops at its wall and the wave catches him |
10. **Risks for R3.**
    - The bot sets the head start (target margin 8–12 f).
    - Hurtbox clearance under the tips while walking must be ≥ 6 pt.

### 001·5 Last Laugh · D4 · [001-5_last_laugh.png](../design/screenshots/r2-1/001-5_last_laugh.png)

1. **Reference mechanic.** L1 S5: the S4 wave plus a final tile that opens ≈ 0.27 s before the door.
2. **Old version's problems.**
   - A walkway that cracked for 0.8 s.
   - A harmless dip (HOLE-03); HOLE-01 on the walkway.
   - D2, and naive play survived.
3. **Upgraded design.** Travel is to the left.
   - A wave at 342 pt/s (1.4× run) starts 1.2 s after the first move.
   - D1 (720–816, 96) opens 0.27 s ahead.
   - While Nib is airborne over D1, the door hops from 432 to 240 in a 0.35 s arc.
   - D2 (288–336, 48) opens 0.20 s ahead of the door's new spot. The jump over it lands in the door.
4. **Traps kept.** The wave; the final look-ahead drop; the door hop (from Phase 4.1).
5. **Traps and layers added.**
   - The door hops while Nib is in the air.
   - A second drop under pressure.
   - The dip is removed.
6. **Why it should be harder.** Three beats in about 4 s, each one under the wave.
7. **Tier.** D4.
8. **Timing and distances.**
   - D1: an 11 f window.
   - D2: ≈ 23 f, with only 0.20 s of warning.
   - Wave margin ≈ 8 f.
9. **Bypass analysis.**

   | Attempt | Result |
   |---|---|
   | Stopping at the old door spot | the wave catches him |
   | Jumping over D1 from outside its zone | lands on D1 |
   | Reading D2 slowly | not possible under the wave |
   | Waiting at the start | fires nothing |
10. **Risks for R3.**
    - The hopping door must not hit Nib.
    - The airborne trigger fires only on the D1 jump.
    - The wave and the door reset.

## 5. Level 002 · Reactive Spikes (D3–D5)

Overview: [level_002_overview.png](../design/screenshots/r2-1/level_002_overview.png)

### 002·1 Jump Bait · D3 · [002-1_jump_bait.png](../design/screenshots/r2-1/002-1_jump_bait.png)

1. **Reference mechanic.** L2 S1: drop from a ledge; a spike set slides one tile toward the landing point while the player is airborne.
2. **Old version's problems.**
   - A groove showed the full travel after one try.
   - A 12 pt spike against a 78 pt jump.
   - D2.
3. **Upgraded design.** Start on a ledge (48–240, y 432).
   - R0 (264) is static: a careful step off the ledge lands on it.
   - R1 (528) slides +72 in 0.12 s onto the running-jump landing, on a jump press within 120 pt.
   - R2 (840) slides −48 onto a standing hop's landing (a press with |vx| < 60 pt/s within 72 pt). A running jump does not trigger it.
4. **Traps kept.** A spike set that slides onto the landing.
5. **Traps and layers added.**
   - R0 punishes caution.
   - R2 punishes the bait hop learned on R1.
   - No groove.
6. **Why it should be harder.** Three identical sets with three rules. Each lesson is the wrong answer for the next set.
7. **Tier.** D3.
8. **Timing and distances.** ≈ 10 f over each set; R1's new spot is 600–648.
9. **Bypass analysis.**

   | Attempt | Result |
   |---|---|
   | A long jump over R1's zone | cannot clear zone + R1 |
   | Holding run | hits R1 |
   | Spamming jump at R1 | is the bait answer (valid) |
   | A standing hop at R2 | dies |
   | A run-jump at R2 | is the answer |
10. **Risks for R3.**
    - New engine need: a jump-press trigger with a speed condition (`max_speed`) on SlidingHazard.
    - R1 must fire only once.

### 002·2 Three Minds · D5 (spike stage) · [002-2_three_minds.png](../design/screenshots/r2-1/002-2_three_minds.png)

1. **Reference mechanic.** L2 S2: a 3-tile-high corridor and three identical sets with three rules: one advances on approach, one slides under the jump, one creeps away and then slides to the landing.
2. **Old version's problems.**
   - Open sky, two rows.
   - A 0.15 s twitch and grooves.
   - 21 f windows. D2.
3. **Upgraded design.** Travel is to the left, through a tunnel (roof 192–1056, clear height 90).
   - A (888, one tooth) slides 24 toward Nib within 40 pt, on the ground or in the air.
   - B (648) creeps −24 when Nib approaches on the ground within 72 pt. A jump press within 120 pt makes it pounce onto 552–576.
   - C (408) is static.
4. **Traps kept.** The low ceiling and the three behaviours on identical sets.
5. **Traps and layers added.**
   - B combines creep and pounce.
   - A moves in the air too.
   - C stays honest, which the player no longer trusts.
   - No twitch, no groove.
6. **Why it should be harder.** Every jump is a fixed ≈ 86 pt, so the player cannot fix a mistake with a higher arc. Each set needs a different take-off spot.
7. **Tier.** D5.
8. **Timing and distances.**
   - Jumps ≈ 86 pt long and 0.35 s.
   - Windows 6–8 f per set.
   - At B: a short hop from ≥ 681 makes it pounce early.
9. **Bypass analysis.**

   | Attempt | Result |
   |---|---|
   | A high jump | ruled out by the roof |
   | A long run-up | does not help (fixed jump length) |
   | Waiting | fires nothing |
   | Spamming jump | random hops die |
10. **Risks for R3.**
    - Every window ≥ 6 f at the final clear height (bot).
    - A must slide once to a fixed target, never track.

### 002·3 Pick a Shaft · D4 · [002-3_pick_a_shaft.png](../design/screenshots/r2-1/002-3_pick_a_shaft.png)

1. **Reference mechanic.** L2 S3: two shafts. The clean one hides spikes that slide under the falling player; the spiked one is safe. Then a crawler under a one-tile ceiling, and the door catches the player mid-air.
2. **Old version's problems.** An escape ledge beside each shaft made the troll a choice with no cost. The crawler pressure was gone. D3.
3. **Upgraded design.** Spawn on a thick deck (288–486) between the shafts.
   - SL (288–384) is clean. Hidden spikes rise at 288–336 once Nib falls below y 400; steering right into 336–384 saves him.
   - SR (864–960) is spiked. Its spikes slide +96 when Nib enters.
   - Lower corridor, clear height 90: a crawler rises at 144 and moves right at 160 pt/s.
   - The real door is at 96. A fake door at 1176 turns into spikes on touch.
4. **Traps kept.** The bluff between the shafts; the crawler under a low roof; the fake door.
5. **Traps and layers added.**
   - The clean shaft can be saved by reading the fall (a 48 pt steer).
   - The crawler comes from the real door's side.
   - The fake door is on the near side.
   - The escape ledges are removed.
6. **Why it should be harder.** Five layers instead of two. The low roof turns the crawler into a precise head-on jump.
7. **Tier.** D4.
8. **Timing and distances.**
   - Steer zone 48 pt.
   - Crawler closing speed 404 pt/s; jump window ≈ 6–7 f.
9. **Bypass analysis.**

   | Attempt | Result |
   |---|---|
   | Waiting on the deck | fires nothing |
   | Waiting below | the crawler arrives |
   | Running to the near door | dies (fake) |
   | Jumping the crawler early or late | dies (roof) |
10. **Risks for R3.**
    - **The crawler window (6–7 f) may fall below the D4 floor (7 f).** Either widen it to ≥ 7 f with the bot or re-tier the stage as D5.
    - The steer zone must stay ≥ 48 pt.
    - `hidden_spikes` and `fake_exit` are not yet verified on P-S2 (W01-015).

### 002·4 Climb Chase · D4 · [002-4_climb_chase.png](../design/screenshots/r2-1/002-4_climb_chase.png)

1. **Reference mechanic.** L2 S4: spikes sprout surface by surface behind a climber, slower than a steady climb.
2. **Old version's problems.** A slow chain (1.3 / 2.5 / 4.0 s). The falling block shook for 0.35 s first. D3.
3. **Upgraded design.**
   - Start on a high ledge (48–240, y 240); steps S1 and S2.
   - A valley at 576, then climb steps C1 528, C2 480, C3 432, C4 336.
   - A top ledge (1104–1248, y 288) holds the door at 1200.
   - The spike wave starts 0.6 s after Nib leaves the start ledge, so the descent is already chased.
   - A block hidden in the roof drops onto C3 (at 960) in 0.3 s when Nib lands on C2. C3 to C4 is 96 pt (too high); C3 plus the block is 48 pt.
4. **Traps kept.** The surface-by-surface wave.
5. **Traps and layers added.**
   - The chase starts on the way down.
   - The forced stop for the block.
   - The block can crush.
   - No shake.
6. **Why it should be harder.** The player must stop once with the wave closing in, and must not be under the block.
7. **Tier.** D4.
8. **Timing and distances.**
   - Block wait ≈ 0.3 s.
   - Wave margin ≈ 6 f.
   - Every hop is a 48 pt climb.
9. **Bypass analysis.**

   | Attempt | Result |
   |---|---|
   | C3 → C4 directly | 96 pt, impossible |
   | Waiting at the start | the wave starts only on leaving |
   | Going back down | dies |
   | Any extra pause | eats the margin |
10. **Risks for R3.**
    - **A 6 f margin is below the D4 floor (7 f).** Tune it to ≥ 7 f or re-tier the stage as D5.
    - Tune the sprout timing per surface with the bot.
    - The falling block on P-S2 must land only on a Nib who is standing under it.

### 002·5 Tide · D5 · [002-5_tide.png](../design/screenshots/r2-1/002-5_tide.png)

1. **Reference mechanic.** L2 S5: in a corridor too low to jump, a spike strip slides from the door toward the player. The only shelter is a dip behind the spawn. A second wave then chases him back to the door.
2. **Old version's problems.**
   - A tide at 110 pt/s (0.67× run) with 1.3 s to spare.
   - Both pits in plain view.
   - A sinking step that was hard to read (W01-004). D3.
3. **Upgraded design.**
   - A corridor with its floor at 504 and roof at 432 (clear height 72).
   - Two identical 24 pt dips: D1 (144–240) behind the spawn and D2 (480–576) ahead.
   - Past x 432, a 4-tooth strip rises at 800–896 and slides left at 360 pt/s (1.5× run).
   - D1's floor sinks to 552 when Nib enters, so the strip passes 9 pt over his head. D2 is a decoy.
   - Leaving D1 starts a second wave at 250 pt/s with a 0.4 s head start.
   - Within 144 pt, the door hops onto a 48 pt step (1152, y 456).
4. **Traps kept.** The low corridor; the strip from the door side; the shelter behind; the second wave; the hopping door.
5. **Traps and layers added.**
   - The identical decoy dip ahead.
   - The shelter that only becomes deep once entered.
   - A strip faster than the run.
   - The step under the door.
6. **Why it should be harder.** The natural shelter (ahead) kills. The real one gives 0.3 s of spare time, not 1.3 s.
7. **Tier.** D5.
8. **Timing and distances.**
   - Strip spare time 0.3 s (0.25 s reaction included).
   - Second wave margin ≥ 6 f.
   - Lowest floor 552 ≤ 576.
9. **Bypass analysis.**

   | Attempt | Result |
   |---|---|
   | Standing before x 432 | fires nothing |
   | Running for the door | impossible (no jump in a 72 pt tunnel) |
   | Waiting in D1 after the strip | safe until he leaves |
10. **Risks for R3.**
    - Head clearance in D1 must be ≥ 6 pt (hurtbox).
    - Spare time 0.3–0.4 s and margin ≥ 6 f, measured by the bot.
    - This design replaces W01-004.

## 6. Level 003 · Moving Blocks (D3–D5)

Overview: [level_003_overview.png](../design/screenshots/r2-1/level_003_overview.png)

### 003·1 Push Back · D3 · [003-1_push_back.png](../design/screenshots/r2-1/003-1_push_back.png)

1. **Reference mechanic.** L3 S1: after the player jumps a shaft, a pillar rises ahead and slides back, pushing him in. The answer is to retreat over the shaft.
2. **Old version's problems.** A friendly looping lift with a shake. A miss cost time, not a life. D2, and naive play survived.
3. **Upgraded design.**
   - An honest shaft at 480–576.
   - A pillar (48 × 96) rises at 672 in 0.15 s, with no shake. It waits 0.6 s, then slides left at 200 pt/s and sinks at the shaft edge.
   - The retreat spot R (384–480) drops 1.0 s after Nib lands on it.
4. **Traps kept.** The pillar that pushes back; the retreat answer.
5. **Traps and layers added.** The retreat spot drops, so the player must cross again in the short gap between the pillar sinking and R falling.
6. **Why it should be harder.** The reference answer is only half of the solution. A timed second crossing follows.
7. **Tier.** D3.
8. **Timing and distances.**
   - The pillar is flush at ≈ t + 1.33 s; R falls at ≈ t + 1.5 s. That leaves a ≈ 10 f window.
   - The shaft is 96 pt (11 f).
9. **Bypass analysis.**

   | Attempt | Result |
   |---|---|
   | Standing at the far edge | pushed in |
   | Jumping onto the pillar | 96 pt > apex 60 |
   | Staying on R | R drops |
10. **Risks for R3.**
    - Keep the window at 8–12 f for every landing spot on R.
    - The moving block's push against the P-S2 collider.

### 003·2 Pit and Pusher · D4 · [003-2_pit_and_pusher.png](../design/screenshots/r2-1/003-2_pit_and_pusher.png)

1. **Reference mechanic.** L3 S2: a pit grows ahead while a block rises behind and pushes. Only a late take-off works.
2. **Old version's problems.**
   - A block with a 0.4 s shake and a grind took ≥ 1.3 s.
   - A safe dip to wait in.
   - A 30 f window. D3.
3. **Upgraded design.** Travel is to the left; the trigger is at x 472.
   - The pit opens at 364–412 and grows to 316–412 in 0.15 s, toward the door.
   - A silent pusher rises 40 pt behind Nib and moves at 300 pt/s to the pit edge.
4. **Traps kept.** The growing pit; the pusher.
5. **Traps and layers added.**
   - The pusher is faster than the run.
   - No shelter dip.
   - The trigger also fires in the air.
6. **Why it should be harder.** Both threats force one answer: go late and never stop.
7. **Tier.** D4.
8. **Timing and distances.**
   - Take-off with the front edge at 389–421 (≈ 8 f).
   - The pusher reaches the edge 0.36 s after the trigger.
9. **Bypass analysis.**

   | Attempt | Result |
   |---|---|
   | Jumping before the trigger | lands before the pit; the same edge jump is still needed |
   | A long jump from far | cannot clear it |
   | Holding run | falls |
   | Turning back | meets the pusher |
10. **Risks for R3.**
    - Window ≥ 7 f, measured by the bot.
    - The pusher must never overlap Nib as it rises.

### 003·3 One Block, Three Jobs · D5 · [003-3_one_block_three_jobs.png](../design/screenshots/r2-1/003-3_one_block_three_jobs.png)

1. **Reference mechanic.** L3 S3: one block pushes the player back toward a shaft, then charges forward (it is one tile tall, so it can be jumped), then parks as the step for the last jump.
2. **Old version's problems.**
   - Four rail stones over spikes, each with a 0.3 s shake and a slow sink.
   - The threats from behind and the block's three jobs were gone. D3.
3. **Upgraded design.** A 48 × 24 block.
   - Job 1: it rises at 264 on the first move and slides back at 300 pt/s toward the shaft (48–144).
   - Job 2: once Nib passes x 600, it charges at 700 pt/s with no wind-up.
   - Job 3: it parks at 1008, against a 72 pt door ledge (1056–1248, y 504) that can only be climbed from the block.
4. **Traps kept.** All three jobs.
5. **Traps and layers added.**
   - A faster charge with no wind-up.
   - The ledge needs the parked block.
6. **Why it should be harder.** The same structure as the reference, but every threat is faster, and the step is mandatory.
7. **Tier.** D5.
8. **Timing and distances.**
   - Hop over job 1: the feet are above 24 pt for 0.33 s.
   - The charge closes at 456 pt/s: a ≈ 10 f window running away, ≈ 6 f facing it.
9. **Bypass analysis.**

   | Attempt | Result |
   |---|---|
   | Standing still | nothing rises |
   | Staying left of x 600 | the door cannot be reached |
   | Jumping the ledge from the floor | 72 > 60, impossible |
10. **Risks for R3.**
    - Charge window ≥ 6 f for a runner and for a standing jump.
    - The parked block must push, not crush, a Nib standing at the ledge wall.

### 003·4 Ride and Dodge · D4 · [003-4_ride_and_dodge.png](../design/screenshots/r2-1/003-4_ride_and_dodge.png)

1. **Reference mechanic.** L3 S4: a block pushes the player off a ledge, then becomes the only ride across a wide gap and slides under the door ledge, scraping a passive rider off.
2. **Old version's problems.** It was already harder than the reference (audit rating). Its faults were:
   - 0.35 s shakes before each cluster;
   - windows of 10 and 12 f, below the old 14 f rule (W01-001).
3. **Upgraded design.**
   - A ride block (96 × 24, top 432) rises behind Nib within 88 pt of the edge, pushes, and rides at 150 pt/s.
   - Roof clusters K1 and K2 (at 480 and 744) drop when the rider enters a zone 60 pt ahead of each. Their tell is ≤ 0.15 s.
   - The exit ledge sits at y 408–432; the ride passes under it and scrapes the rider off.
4. **Traps kept.** The push, the ride, the scrape, both clusters.
5. **Traps and layers added.** Shorter tells; a fixed exit timing before the scrape.
6. **Why it should be harder.** Five layers against the reference's passive ride.
7. **Tier.** D4.
8. **Timing and distances.**
   - Walking against the ride gives a net −94 pt/s.
   - Dodge windows ≥ 8 f (W01-001 re-decided: ≥ 8 f at D4, no longer 14 f).
   - The exit is a 24 pt climb with ≈ 0.4 s before the scrape.
9. **Bypass analysis.**

   | Attempt | Result |
   |---|---|
   | Jumping the 720 pt gap | impossible |
   | Riding the back edge | the zones cover the ride's width |
   | Jumping up into a cluster | dies |
   | Waiting | nothing moves before the edge zone |
10. **Risks for R3.**
    - W01-001: re-time on P-S2 and measure the windows.
    - The scrape must push, not trap.
    - The clusters reset.

### 003·5 Closing Wall · D5 · [003-5_closing_wall.png](../design/screenshots/r2-1/003-5_closing_wall.png)

1. **Reference mechanic.** L3 S5: a full-height wall advances a little faster than walking and stops past a shaft, leaving a one-tile strip. A pillar shoots up where the jump would land.
2. **Old version's problems.**
   - A wall at 60 pt/s (7.3 s to the pit) with a 0.5 s shake.
   - A pillar that puffed dust before rising. D4.
3. **Upgraded design.** Travel is to the left.
   - The wall starts 0.3 s after the first move and moves at 300 pt/s. It stops with its face at 432, leaving the strip 384–432.
   - Spikes at 720–768 are on the way.
   - Shaft 288–384.
   - A pillar (240–288) rises in 0.1 s on any jump press from the strip, and sinks for good 0.6 s later.
4. **Traps kept.** The wall; the strip; the pillar on the landing spot.
5. **Traps and layers added.**
   - The wall is faster than the run.
   - A spike set under pressure.
   - The pillar fires on the take-off, with no dust.
6. **Why it should be harder.** Keep moving, then stop and wait, then beat a bait. The wall's stop point is the only safe spot.
7. **Tier.** D5.
8. **Timing and distances.**
   - A pause of ≈ 0.5 s anywhere is crushing.
   - Spikes: 10 f.
   - Shaft: 96 pt, 11 f, from a standing jump.
9. **Bypass analysis.**

   | Attempt | Result |
   |---|---|
   | Jumping before the strip | lands short, or on the pillar |
   | Waiting before the strip | pushed into the shaft |
   | A late spike jump | costs the margin |
10. **Risks for R3.**
    - The strip must stay ≥ 48 pt.
    - The pillar must cover every valid landing.
    - The wall must push, not overlap.

## 7. Level 004 · One Object, Multiple Meanings (D3–D6)

Overview: [level_004_overview.png](../design/screenshots/r2-1/level_004_overview.png)

### 004·1 Ember Trail · D3 · [004-1_ember_trail.png](../design/screenshots/r2-1/004-1_ember_trail.png)

1. **Reference mechanic.** L4 S1: a trail of pickups as bait; a shaft opens under it.
2. **Old version's problems.**
   - An overhang that dropped a lander after a 0.2 s shake.
   - A crack memory; HOLE-01. D3, about equal to the reference.
3. **Upgraded design.**
   - Hole H1 (624–720) drops on a 73 pt look-ahead, and its embers fall with it.
   - Floating embers f1 (792) and f2 (840) hang at y 500.
   - L2 (864–960) drops on a landing from the air. Walking under the embers is safe; f1 can be taken safely.
4. **Traps kept.** The bait trail with a drop under it.
5. **Traps and layers added.** The greed trap (the jump for f2 lands on L2). No shake, no cracks.
6. **Why it should be harder.** Two drops; the second one punishes greed after a successful jump.
7. **Tier.** D3.
8. **Timing and distances.**
   - H1 is 96 pt: an 11 f window after a 7–18 f reaction.
   - Ember height 500 against a head reach of 480.
9. **Bypass analysis.**

   | Attempt | Result |
   |---|---|
   | Jumping over H1's zone | lands in it |
   | Jumping for f2 | lands on L2 |
   | Walking under both embers | the safe clear |
10. **Risks for R3.**
    - `pickup` on P-S2 (W01-015).
    - The L2 landing test.
    - The embers reset after a death.

### 004·2 Ember Bridge · D4 · [004-2_ember_bridge.png](../design/screenshots/r2-1/004-2_ember_bridge.png)

1. **Reference mechanic.** L4 S2: the trail marks an invisible bridge. An invisible wall at the edge says "jump", and the last pickups vanish as the player nears the end.
2. **Old version's problems.**
   - Every stone was marked, flashed on contact, blinked before vanishing and stayed revealed after a death (`keep_revealed`).
   - W01-005 (the decay rhythm). D3.
3. **Upgraded design.**
   - Ledges at 48–288 and 888–1248 (y 480); a 24 pt invisible wall at the start edge.
   - A hidden bridge: A 312–552, B 600–792, E 792–888.
   - A decoy ember sits over the 552–600 gap.
   - From 0.6 s after the first landing, the bridge vanishes behind Nib at 240 pt/s.
   - E vanishes when Nib is within 72 pt. The last jump is 96 pt.
4. **Traps kept.** The invisible wall; the invisible bridge; the vanishing end.
5. **Traps and layers added.**
   - The decoy ember.
   - Decay behind Nib at run speed.
   - No `keep_revealed`, no flash, no blink.
6. **Why it should be harder.** Five layers instead of three, and no rest anywhere.
7. **Tier.** D4.
8. **Timing and distances.**
   - Decoy hop: 48 pt.
   - Final jump: 96 pt, 11 f.
   - Decay margin ≥ 6 f.
9. **Bypass analysis.**

   | Attempt | Result |
   |---|---|
   | Walking off the start edge | blocked by the wall |
   | Jumping straight across | 600 pt, impossible |
   | Waiting on the bridge | the decay catches him |
10. **Risks for R3.**
    - The decay margin must include the decoy hop.
    - `hidden_platform` and `disappearing_platform` on P-S2 (W01-015).
    - This design replaces W01-005.

### 004·3 Don't Jump Here · D3 (breather) · [004-3_dont_jump_here.png](../design/screenshots/r2-1/004-3_dont_jump_here.png)

1. **Reference mechanic.** L4 S3: one pickup is raised to jump height, read as a hint. Jumping under it drops the floor; walking is safe.
2. **Old version's problems.** It was already harder than the reference. Its only fault was the slab outline memory.
3. **Upgraded design.**
   - An honest hole at 432–480.
   - Then a roof at 336 with a hidden slab over 672–864. Any jump press in that zone drops the slab in 0.12 s.
   - A raised ember at 768.
4. **Traps kept.** The jump-triggered trap under the raised pickup.
5. **Traps and layers added.**
   - The honest hole first, which teaches a jump just before the jump kills.
   - No outline memory.
6. **Why it should be harder.** It inverts both earlier lessons (004·1: walk, 004·2: jump), and it is still a single rule, as a breather should be.
7. **Tier.** D3.
8. **Timing and distances.**
   - The hole is 48 pt (23 f).
   - The slab falls in 0.12 s and rises back after 1.0 s.
9. **Bypass analysis.**

   | Attempt | Result |
   |---|---|
   | A long jump over the 192 pt zone | impossible |
   | A jump that ends inside the zone | fine (the trigger is the press) |
10. **Risks for R3.**
    - `falling_block` triggered by a jump press (a TriggerZone jump filter).
    - Reset after a death.

### 004·4 Stones Under Embers · D5 · [004-4_stones_under_embers.png](../design/screenshots/r2-1/004-4_stones_under_embers.png)

1. **Reference mechanic.** L4 S4: invisible one-tile stones under spaced pickups. The last stone slides away as the player jumps toward it.
2. **Old version's problems.**
   - A 0.4 s wobble and a 0.4 s flash before the dodge.
   - `keep_revealed`.
   - Build deviations (W01-007). D4.
3. **Upgraded design.**
   - Invisible stones S1 336, S2 456, S3 600, S4 696, with gaps of 48 / 72 / 96 / 48.
   - S3 sinks 0.4 s after a landing.
   - S4 dodges to 744 on a jump press from S3.
   - The far ledge is at 840.
4. **Traps kept.** The invisible stones under the embers; the dodging stone.
5. **Traps and layers added.**
   - Three hop lengths (a full jump overshoots S1).
   - The sinking S3.
   - The dodge fires on the press, with no wobble or flash.
6. **Why it should be harder.** Hop-length control, no time to aim on S3, and a 96 pt full jump where 48 pt was shown.
7. **Tier.** D5.
8. **Timing and distances.**
   - S3: 24 f.
   - The S4 jump: 96 pt, 11 f.
   - The S1 hop: 6–8 f of release timing.
9. **Bypass analysis.**

   | Attempt | Result |
   |---|---|
   | From the ledge to S2 | 168 pt, impossible |
   | S3 straight to the far ledge | 192 pt, impossible |
   | Waiting on S3 | it sinks |
   | An early press on S2 | does not fire the dodge |
10. **Risks for R3.**
    - Hop length on touch.
    - `hidden_platform` on P-S2 (W01-015).
    - The dodge fires once and resets.

### 004·5 Embers Bite · D6 · [004-5_embers_bite.png](../design/screenshots/r2-1/004-5_embers_bite.png)

1. **Reference mechanic.** L4 S5: pickups kill on touch with no sign. Reaching the top of the third staircase starts every pickup drifting and wrapping around the screen.
2. **Old version's problems.**
   - A switch ember turned the others red with a cross.
   - Hopping over the switch made the route harmless, and a cure was offered. D4.
3. **Upgraded design.**
   - Hills M1, M2 and M3a/b with valleys V1–V3, stairs T1–T4, and the door floor at 960.
   - Every ember kills from the first frame.
   - Floating embers sit at a hilltop jump's apex, and each valley also has an ember on the ground.
   - A progress line on M3b starts every ember drifting right at 70 pt/s, wrapping from 1248 back to 48. There is no cure.
4. **Traps kept.** The embers that bite; the progress-triggered drift.
5. **Traps and layers added.**
   - A ground ember under every floating one (a low hop threads between them).
   - The non-stop stair climb.
   - The timed drop into the door through the drift.
6. **Why it should be harder.** Identical-looking hazards, a memorised route and a moving field, with no way to make it safe.
7. **Tier.** D6.
8. **Timing and distances.**
   - Hop between the ground and floating embers ≈ 8 f.
   - The final drop is 192 pt, steered between two drifting embers.
   - Windows ≥ 5 f, at most one at 5 f.
9. **Bypass analysis.**

   | Attempt | Result |
   |---|---|
   | Jumping a whole valley | meets the floating ember |
   | Waiting before the line | safe, but no exit |
   | Waiting after the line | embers come round |
   | M3b straight to the stairs | too far |
10. **Risks for R3.**
    - The drift timing must always leave a 6–8 f gap at the drop.
    - Pickup DRIFT with wrap on P-S2 (W01-015).
    - Embers pass through terrain (decorative only).

## 8. Level 005 · Controls Lie (D4–D6)

Overview: [level_005_overview.png](../design/screenshots/r2-1/level_005_overview.png)

All five stages follow the R1.3 policy:
- no rule badge;
- no drawn line;
- no cue;
- the touch arrows never swap;
- flip lines use the 8 f flip lock (W01-002).

### 005·1 Mirror Start · D4 · [005-1_mirror_start.png](../design/screenshots/r2-1/005-1_mirror_start.png)

1. **Reference mechanic.** L5 S1: controls reversed from the first frame; the first input walks the player off his pillar.
2. **Old version's problems.** A drawn line, a cue, touch arrows that swapped (HINT-01) and 8 safe tiles. D3, and the trap did nothing on touch.
3. **Upgraded design.**
   - Controls reversed from the spawn, on a pillar 576–672 (y 480) with 36 pt of room on each side.
   - Then a 96 pt gap, spikes at 912, a step at 1104 (y 432) and the door at 1176.
4. **Traps kept.** The reversal from frame 1, on a pillar.
5. **Traps and layers added.** Three precise actions (gap, spikes, step) to play reversed.
6. **Why it should be harder.** The reference had one reversed action; this stage has three.
7. **Tier.** D4.
8. **Timing and distances.**
   - A wrong press longer than 0.15 s walks Nib off.
   - Gap: 11 f. Spikes: 10 f.
9. **Bypass analysis.**

   | Attempt | Result |
   |---|---|
   | Avoiding the reversal | not possible |
   | The left platform | a dead end |
   | Waiting | safe |
10. **Risks for R3.**
    - Verify W01-013 (no arrow swap) on touch.
    - Measure the windows with reversed input on the bot.

### 005·2 Off-beat · D5 · [005-2_off_beat.png](../design/screenshots/r2-1/005-2_off_beat.png)

1. **Reference mechanic.** L5 S2: still reversed, four spike sets on a steady beat, with the door on the other side.
2. **Old version's problems.**
   - The arrows swapped; a green line was drawn.
   - The jump button covered Nib at the spawn (W01-006). D3.
3. **Upgraded design.** Travel is to the left, with controls reversed.
   - Spike sets at 984, 792, 552 and 360.
   - An unmarked one-shot line at 744 restores normal controls, with the 8 f back-slide.
   - Spacing is 192, then 240 (one beat late), then 192.
4. **Traps kept.** The reversal and the beat.
5. **Traps and layers added.**
   - An unannounced flip back to normal.
   - An off-beat set.
6. **Why it should be harder.** Two beliefs break mid-rhythm: "still reversed" and "same beat".
7. **Tier.** D5.
8. **Timing and distances.**
   - ≈ 10 f per set.
   - The back-slide costs ≈ 33 pt.
9. **Bypass analysis.**

   | Attempt | Result |
   |---|---|
   | Walking slowly | still crosses the position line |
   | Waiting after the line | safe |
   | Spamming jump | cannot match two spacings |
10. **Risks for R3.**
    - Every valid landing must cross the line.
    - W01-002 on the phone.
    - W01-006 is designed out: no Nib spot sits under the 580 line.

### 005·3 Jump Switch · D5 · [005-3_jump_switch.png](../design/screenshots/r2-1/005-3_jump_switch.png)

1. **Reference mechanic.** L5 S3: the player cannot jump, and the button makes every spike set leap. Directions are reversed. A hidden fourth set appears after the third press.
2. **Old version's problems.**
   - A visible twitch and grooves.
   - The reversal was dropped.
   - A green line gave the jump back. D4.
3. **Upgraded design.** Controls reversed.
   - A press sinks every row 0.15 s later, for 0.5 s.
   - Rows R1 336, R2 576, R3 816; R4 rises at 1008 after the third press.
   - The jump silently works again past 1056, and is needed for the pit at 1104–1152.
4. **Traps kept.** The remapped jump; the reversal; the late fourth set.
5. **Traps and layers added.**
   - The 0.15 s delay.
   - The silent return of the jump.
   - One sink per 0.65 s cycle.
6. **Why it should be harder.** Four rules to track, with no cue for any of them.
7. **Tier.** D5.
8. **Timing and distances.**
   - Press 40–80 pt before each row (≈ 7 f).
   - The 0.5 s sink lasts ≈ 122 pt of walking.
9. **Bypass analysis.**

   | Attempt | Result |
   |---|---|
   | Walking under a raised row | dies |
   | Spamming | still needs timing (one sink per cycle) |
   | Waiting | safe |
10. **Risks for R3.**
    - The one-sink-per-cycle rule.
    - Windows ≥ 6 f with reversed input.
    - The jump must not come back while Nib is under a row.

### 005·4 Spring Legs · D4 (breather) · [005-4_spring_legs.png](../design/screenshots/r2-1/005-4_spring_legs.png)

1. **Reference mechanic.** L5 S4: a fixed super jump that bumps the ceiling, ceiling spike rows, and a wide pit that needs the super jump.
2. **Old version's problems.**
   - It was already harder than the reference. Its faults were the gold and green lines, the cue, and build deviations (W01-007).
3. **Upgraded design.**
   - Unmarked lines: super jump at 336, normal at 672, super again at 912.
   - A tunnel (48–336, roof 504), a hall roof at 360 with spike rows, and a high roof at 216 over 960–1248.
   - Floor spikes at 528 and 768.
   - A pit at 960–1104 (144).
4. **Traps kept.** The super jump; the spiked ceiling; the wide pit.
5. **Traps and layers added.** The jump switches between super and normal at unmarked lines, so the player must decide which jump goes where.
6. **Why it should be harder.** Each zone asks for a different jump, with no cue.
7. **Tier.** D4.
8. **Timing and distances.**
   - Super apex 181 pt.
   - The roof gap is 528–600.
   - The pit takes ≈ 182 pt with the super jump.
   - Windows ≥ 6 f (to tune).
9. **Bypass analysis.**

   | Attempt | Result |
   |---|---|
   | Walking under f1 | spikes |
   | A normal jump at the pit | too short |
   | A super jump into zone 2 | only through the roof gap |
10. **Risks for R3.**
    - Super-jump windows under the 360 roof.
    - Supersedes W01-007's board 41.4.

### 005·5 Flip Lines · D6 · [005-5_flip_lines.png](../design/screenshots/r2-1/005-5_flip_lines.png)

1. **Reference mechanic.** L5 S5: reversed controls that flip at invisible one-shot lines just past shafts 1–3, none after shaft 4, and no cue.
2. **Old version's problems.**
   - Drawn lines, a cue and the arrow swap.
   - W01-002 (held input cancelled the flip). D5.
3. **Upgraded design.**
   - Shafts at 336, 528, 720 and 912, each 48 pt.
   - Controls reversed at the start.
   - One-shot lines on the far edges of shafts 1, 2 and 4 (x 384, 576, 960). No line at shaft 3.
4. **Traps kept.** Invisible one-shot flips; one shaft without a flip.
5. **Traps and layers added.**
   - The broken pattern moves earlier (shaft 3).
   - The 8 f back-slide lock.
   - Lines on the far edges, so the stage is deterministic.
6. **Why it should be harder.** The player tracks a state (R → N → R → R → N) across four beats, and the pattern built on shafts 1–2 breaks at shaft 3.
7. **Tier.** D6.
8. **Timing and distances.** Each shaft is 23 f. The danger is the direction, not the jump.
9. **Bypass analysis.**

   | Attempt | Result |
   |---|---|
   | A tiny tap after each landing | tests the direction (the intended skill) |
   | Holding through a line | slides back |
   | Jumping two shafts at once | 192 pt, impossible |
10. **Risks for R3.**
    - W01-002 on the phone with touch.
    - One-shot lines reset on death.
    - A landing with 1 pt of support still crosses the line.

## 9. Engine needs for R3

The following behaviours are new or changed, and none exists yet as a verified P-S2 trap.

**Triggers**
- A jump-press trigger zone, with an optional speed condition (002·1, 001·3, 003·5, 004·3, 004·4).
- An airborne-over trigger (the door hop in 001·5).
- A landing-from-the-air trigger (001·1, 001·2, 004·1).
- A fall-below-y trigger (002·3).
- A first-move trigger (001·4, 003·3).
- A progress line (004·5).

**Floors, walls and doors**
- A delayed drop after a landing (001·2, 003·1, 004·4).
- A sink after a stop (the 001·4 pillar).
- A sinking dip floor (002·5).
- A growing pit (003·2).
- A collapse wave and a spike-sprout wave at set speeds (001·4, 001·5, 002·4, 002·5).
- A door hop onto a step or a far spot (001·5, 002·5).
- A falling block from the roof (002·4).
- A hidden bridge decaying behind the player, and an invisible wall (004·2).

**Moving objects**
- A crawler (002·3).
- A block with three jobs (003·3).
- A ride block that scrapes (003·4).
- A closing wall with a stop point (003·5).
- Embers that drift, wrap around and kill (004·5).

**Control rules**
- Reversed from the start.
- One-shot flip lines with the lock.
- The jump-switch remap with one sink per cycle.
- Super, normal and super lines.

These join W01-015, the seven traps not yet verified on P-S2. Every stage is tuned by the bot first (windows against the tier floors), then played by the user on the OPPO (R4).

## 10. Open points for the Design Gate

- **Two stages may need a tier change:** 002·3 (a crawler window of 6–7 f) and 002·4 (a wave margin of 6 f) sit below the D4 floor of 7 f. The proposal is to tune both to ≥ 7 f in R3, and to re-tier as D5 only if tuning breaks the design.
- **Engine need in 002·1:** R2 needs a speed-conditioned jump trigger.
- **"Harder than the reference"** is a target, not a result. R3 measures the windows; R4 is the user's verdict on the OPPO.
