# Batch 2 Research Report — reference Level Devil L6–L10 (Research Gate)

Phase 4.2, batch 2, steps 1–3 of the workflow in [REFERENCE_GAMEPLAY_RESEARCH.md](REFERENCE_GAMEPLAY_RESEARCH.md) §0.1. Branch `feat/world-01-batch-02`, 2026-12-11. Reviewed 2026-12-13. **Research Gate pending user approval. M2 has not started.**

> **Superseded in part (2026-12-15).** Under the new mandatory strategy ([GAMEPLAY_DESIGN_RULES.md](GAMEPLAY_DESIGN_RULES.md)):
> - §1, §2 and §4 (the research and the per-stage analysis) stay valid and are reused.
> - §3 (our rules), §5 (upgrade directions and fixture scope) and §6 (the curve) are **void**.
> - In §7, decisions 2, 4 and 5 are void, and decision 1 is fixed.
> - See [BATCH_02_STRATEGY_REVIEW.md](BATCH_02_STRATEGY_REVIEW.md) for the corrections.

This report is for **Research Gate review**. It contains upgrade *directions*, not designs:
- no Pencil board has been started;
- no Level 006–010 gameplay has been built.

The condensed stage records are in [REFERENCE_GAMEPLAY_RESEARCH.md](REFERENCE_GAMEPLAY_RESEARCH.md) §2 (Levels 6–10). The text-only attempt log is [research/batch02_attempts.jsonl](research/batch02_attempts.jsonl).

**Decisions needed from the user** before the Design Gate are in §7.

## 1. Outcome

| Item | Result |
|---|---|
| Stages | **25 of 25 cleared and analysed** (5 levels × 5 stages; every reference level again has 5 stages) |
| Evidence credit | **Claude 17, user 8**. Credit identifies the clear used for analysis. First clears and replays differ (§1.1) |
| Coverage | No intentional skip. L6 S3 required a clean replay after an unexplained advance. No purchase, install or save reset |
| Method | Existing QaPlay logs, passive recordings summarised in text and [field notes](research/batch02_field_notes.md). This review uses repository evidence only. D ratings and causal interpretations are estimates |
| Escalation | After 10 failed tries, ask the user and record without input. This rule was set during research. L9 S2 records 18 attempts before handoff. Script count alone cannot establish failed lives |

| Level | Theme | Tool runs / deaths (§1.2) | User deaths | Reference D by stage |
|---|---|---|---|---|
| L6 | Scheduled platforms | 33 / ≥22 (notes 24) | — | D2, D4, D5, D5, D4 |
| L7 | Springs | 35 / ≥21 (notes 21) | — | D3, D5, D3, D5, D5 |
| L8 | Teleport tiles | 29 / 24 | — | D3, D5, D4, D5, D5 |
| L9 | Body size | S1 3 / 2, S2 18 / 14 explicit (notes ≈16), S3 replay 6 / 1 | S2 ≈19, S3 3, S4 1, S5 unknown on first clear. Full replay 9 | D3, D6, D4, D4, D3 |
| L10 | Doors | S1 replay 9 / 5 | S1 unknown, S2 ≥5, S3 1, S4 4, S5 3 | D4, D4, D3, D4, D4 |

### 1.1 Who cleared which stage

| Stage | Credit | Evidence in the 220-line JSONL (1-based) |
|---|---|---|
| L6–L8 S1–S5 | Claude (15) | 17–145, including L6 S3 clean clear at 52. Exclusions below |
| L9 S1 | Claude | 146–152. Later pending scripts have no confirmed outcome |
| L9 S2 | User | 186, rec1 + rec3. Tool never cleared the initial challenge |
| L9 S3 | User | 187, rec3. Claude replay at 219 clarifies the thin form and springs. No extra stage credit |
| L9 S4 | User | 188, rec3. Line 220 describes the same replay as 218 |
| L9 S5 | User | First clear unrecorded. Line 218, rec6, supplies the recorded clear |
| L10 S1 | Claude | First cleared by user off recording. Replay summary at 203 supplies the evidence |
| L10 S2–S5 | User | 189–192, rec4. S2 recording starts late |

### 1.2 Totals and reconciliation

**Count scripts separately from lives.** For L6–L8 and L9 S1, group by `stage`, count resolved runs (including partial observations, continuations and restarts). Sum numeric `deaths` as written. A `died` result with null count establishes at least one death. Never convert a pending row into a death or a clear. Use summaries once where individual results are incomplete.

| Scope | Runs | Death evidence |
|---|---:|---|
| L6–L8 + L9 S1 (16 credited stages) | 100 | ≥69 from outcomes (L6 3 numeric + 19 null died, L7 6 + 15, L8 24, L9 S1 2). Field tally 71 |
| Add L10 S1 credited replay | +9 = **109** | +5 = **≥74** (field tally 76), including 2 tooling deaths |
| Add L9 S3 verification replay | +6 = **115** | +1 = **≥75** (field tally 77) |
| Add unsuccessful L9 S2 | +18 = **133** | +14 explicit = **≥89**. With field estimates the same scope gives ≈93. Exact total unknown |

- **L6** excludes the unrelated L2 replay (1–16), pending line 20 and transit clears at 46–47 (two extra runs, no deaths reported). S3 includes the clean replay. S4 has five died rows vs six deaths in notes (line 35 mentions a death/retry after capture). S5 has four vs five. No assignment of missing deaths.
- **L7** excludes TEST rows 58–59. S3 line 74 records two lives lost. **S5 lines 86–89** show four scripts, three failed and one clear. The first fell (null count), the next two each lost two lives because input continued after auto-retry. The field tally of **5** agrees with 1 + 2 + 2. Two are follow-on deaths. Keep them separate from steering difficulty.
- **L8** has 29 resolved scripts and 27 pending rows. The numeric total is 24, while the map changed 129 → 152 (+23). Difference unresolved.
- **L9 S2** uses the 18 attempts reported at 186. Of a1–a18, 14 record one death each, a11/a12/a16 say died with explicit zero (probes), a18 is pending. Preserve all discrepancies. Lines 193–217 are pending, including replay fragments. Do not add them to summaries.
- **User, initial recordings** — L9 S2 ≈19 (≈15 + ≈4, gaps possible), S3–S4 4, L10 S2–S5 13 recorded (5 + 1 + 4 + 3). That gives 17 counted plus ≈19 estimated. No exact first-clear total. L9 S5 and L10 S1 first-clear deaths are unknown.
- **User replays** — rec5 mentions ≈10 on L9 S2 in notes only. Rec6 records **9** across L9 (2 + 1 + 1 + 5 + 0). S5 zero applies only to rec6.
- **Map counter** — 77 → 257 (+180), a wider session measure including retries and replays. Its difference from these scoped counts cannot be allocated to stages.

### 1.3 Incidents and tool fixes

- **L6 S3 accidental advance (not counted).**
  - On the first pass, after 2 deaths, the stage advanced to S4 during blind retry taps over a full-screen ad.
  - No app was installed and the Play Store was not opened.
  - The cause is not verified, so it is **not counted as a clear**.
  - Level 6 was replayed (S1 and S2 first try) and S3 was cleared properly: 5 attempts, 4 deaths.
  - Total for S3: 7 runs, 6 deaths in the notes.
- **Fix: `--retry-tap`** now taps only when the game is in front **and** the yellow "TAP TO RETRY" caption is visible ([tools/android/qaplay.py](../tools/android/qaplay.py)).
- **Fix: frame storage.** Frames are compressed after each run (gzip) and read back transparently, so long sessions fit on disk.
- **Passive recording for the user's play.**
  - A wait-only QaPlay script records the screen and injects no key events (only `press`, `release` and `hold` steps inject).
  - Retry captions identify visible deaths within the recorded intervals.
  - Limit found: the capture only produces frames when the screen changes. A static screen ended one capture timeline before the L9 S5 clear could be verified. The user replayed Level 9 to fill that gap.
- **L9 S2 tooling failure** — line 157 (a3) records a mistimed restart. Its death is included in the 14 explicit counts. L7 S3 and S5 also include three follow-on deaths from scripts continuing into a new life (§1.2).
- **Two tooling slips by Claude**, counted as deaths on L10 S1:
  - one key script was written in milliseconds instead of seconds;
  - one run sent keys during the stage reset.

## 2. What the reference does well in L6–L10

1. **Each level owns one object or rule, and every stage makes it lie in a new way.** Platforms with a schedule (L6), springs (L7), teleport tiles (L8), the hero's own body size (L9), and the door (L10). As in batch 1, the five framings can be read as introduce → repeat → disguise → invert → combine.
2. **The trap becomes the tool, more often than in L1–L5.** Examples:
   - the rising step that is the only way up (L6 S5);
   - the block and spring that appear after you use the bait pit (L7 S2);
   - a teleport tile that pushes you back until the floor it destroys gives you a landing (L8 S4);
   - the shrink that strands you, until a second growth followed by a timed revert gets you across (L9 S2);
   - the fake door you stand on to reveal the real one (L10 S4).
3. **The rule is shown on first contact.** A spring bounce, a teleport dissolve and a size change all show their cause at once. L7 and L8 rarely kill before the player has seen the rule.
4. **Puzzle beats replace pure reflex.** L8 and L9 are the most "thinking" levels so far:
   - which tile to touch, in what order;
   - which size you need where.
5. **Control transfer and timers change the objective.** In L10 S5 the door copies the player's input, so the player steers the exit to themselves. In L9 S2 the player has to use the size timer.
6. **Readable motion.** Moving platforms, drifting tiles and sinking pads move at a steady, visible speed. Waiting and watching is rewarded.

## 3. What we should do better

| Weakness seen | Where | Our rule for batch 2 |
|---|---|---|
| Frame-tight steering in the air (springs, chained teleports) | L7 S4, L7 S5, L8 S2, L9 S2 | ≥14 f for every required input, including steering and linked actions |
| Long setup before the risky part, so every death replays 5–10 s | L8 S4 (about 9 s), L8 S5 (4 chained teleports), L6 S4, L9 S2 | The risky beat comes within about 4 s of spawn, or the setup is skippable once learned (a shortcut the stage itself reveals) |
| Invisible destinations | L8 (every teleport exit) | Exit markers appear after the first use (`memory_mark`), so only the first visit is blind |
| Hidden timers | L9 S2 (the revert to normal size comes after about 1.3 s, with no cue) | Any timed state shows a cue on Nib (pulse or blink) before it ends |
| Ceiling bonks that feel like a control bug | L8 S2, L8 S5, L7 S4 | Low ceilings are allowed as a constraint, but leave clearance for every required jump |
| Repetition as difficulty | L8 S4 (6 identical touches), L6 S4 (slow rebuild) | At most 3 repeats of the same beat, then a change |
| Two-tier jump inside a level | L9 S1 D3 → S2 D6, L6 S1 D2 → S2 D4 | At most one tier between neighbouring stages (DIFFICULTY_SYSTEM) |
| A level that is mostly learned by dying blind | L8 S5 (a bait tile that hunts the target), L10 S1 | Troll first, fair second: the first death leaves a visible cause and a memory mark |

## 4. Per-level and per-stage analysis

These are observation summaries. Counts follow §1.2, including field tallies where individual death counts are null. Timings are approximate. Trigger internals are inferred. No measured positions or assets carry into §5.

### L6 — "platforms with a schedule" · 33 runs / ≥22 deaths (notes 24) · Claude

Platforms move, vanish, rebuild or rise on their own schedule, and the player has to read it.

| Stage | Mechanic and trigger (observed) | Solution | Att / deaths | D | Strength | Weakness |
|---|---|---|---|---|---|---|
| S1 Ferry | A row of three moving blocks carries Nib toward the door ledge. The left block drops after about 2 s, the right after about 4 s; the middle block docks at the ledge | Stand on the middle block and ride | 3 / 2 | D2 | A quiet introduction: "the platform chooses" | The choice is a coin toss on the first try |
| S2 Scroll | The first input starts a row of floating blocks scrolling toward a wall. Nib keeps no platform speed in the air. Riding past the middle of the room reverses the row for good, and the blocks widen | Ride the start block, jump at the right moment, walk, then jump from a block edge to the door ledge | 8 / 5 | D4 | The reversal is a real twist, and it is learned in one death | The cause of the reversal (a position line) has no tell. No momentum makes jumps from moving blocks feel off |
| S3 Stack | A floating block in a shaft. Landing on it makes wall blocks slide in at Nib's feet from alternate sides, about 1.25 s apart, building a pillar. A block that arrives while Nib stands on its path shoves Nib off | Jump just before each arrival, 5 layers, then walk to the pillar edge and jump to the ledge | 7 / 6 (+ incident, §1.3) | D5 | The "trap builds your stairs" reversal | Five exact beats in a row; the arrival side has no tell |
| S4 Rebuild | A bridge of small blocks vanishes on the first input. The first block returns when Nib nears the edge; the rest rebuild one at a time behind it while the first ones vanish again | Hop (not walk) block to block, wait on block 4 for block 5, then the ledge | 8 / ≥5 (notes 6) | D5 | Rhythm and patience together | Slow rebuild means long waits and long replays |
| S5 Riser | A staircase to the door ledge. Climbing starts a bottom-up collapse that cannot be outrun. Standing on one middle step makes it rise to ledge height while the others drop; the top step crumbles on touch | Climb to the riser and stand still, then walk to its edge and jump | 7 / ≥4 (notes 5) | D4 | "Stop instead of run" inverts the chase habit | The riser looks like every other step until it moves |

### L7 — "springs lie" · 35 runs / ≥21 deaths (notes 21) · Claude

Every spring does something besides bouncing: it spawns a hazard, moves, dodges, shifts or detaches.

| Stage | Mechanic and trigger (observed) | Solution | Att / deaths | D | Strength | Weakness |
|---|---|---|---|---|---|---|
| S1 Spawners | Each bounce spawns a hazard: a shelf spring spawns shelf spikes, two floor springs spawn trailing floor spikes (the bounce clears them), and the third spring spawns ceiling spikes | Bounce over the spawned spikes; jump **over** the third spring | 4 / 1 | D3 | One idea, three framings in one room | — |
| S2 Bait pit | Three pits; two have springs, the middle one has none and its spikes retract (bait). Flying over the third pit extends its spikes. Bouncing in the third pit and leaving it raises a block with a spring at its edge | Use pit 3 to raise the block, then jump up beside it and land on its far end for a high bounce | 14 / 7 | D5 | A route that is built by using the trap | The order is hard to discover; most deaths come from an unreadable spike extension |
| S3 Runaway spring | A spring on a pillar slides away after first contact, and after about 3 s the spring detaches and floats | Ride it with short steering taps, bounce to the far ledge | 3 / 3 | D3 | Funny and readable | — |
| S4 Shaft | A spring at the bottom of a shaft dodges sideways while Nib falls. Chained springs lead under an overhang; ceiling spikes appear over a tall block and a spring pops up past it | Steer into the dodge, time bounces under the overhang, jump over the pop-up, drop down the far shaft and walk back to the door | 10 / 5 | D5 | A full chain with four beats | Air steering with very small windows |
| S5 Shifting row | Four springs over an open pit. The row shifts just before each contact, in a fixed pattern that ends with the last spring next to the ledge | Short hops in rhythm, then hold toward the ledge after the third contact | 4 scripts / 5 (§1.2) | D5 | The pattern is learnable | Learned only by dying; tight timing |

### L8 — "the tile sends you" · 29 attempts / 24 deaths · Claude

A tile that, on touch, dissolves Nib (about 0.8 s) and drops it from an exit anchor that can move. Exits are never next to another tile, and used tiles often vanish. Tiles drift, dodge, act as bait or push the player back.

| Stage | Mechanic and trigger (observed) | Solution | Att / deaths | D | Strength | Weakness |
|---|---|---|---|---|---|---|
| S1 First jumps | Two pits too wide to jump. Tile 1 drops Nib past pit 1. Tile 2 drops Nib over pit 2's spikes, where a narrow shaft holding tile 3 opens as Nib falls | Steer into the shaft while falling; tile 3 drops Nib beside the door | 2 / 1 | D3 | A clean introduction with a second beat | — |
| S2 Drifter | No floor. A low ceiling blocks jumps, and a narrow slot cannot be jumped through. The first tile drifts and its exit drifts with it; a second tile falls away (trap); a third dodges to the wall when approached | Wait about 4.6 s for the drifting exit to reach the slot, then meet the dodging tile at the wall | 9 / 8 | D5 | "Wait and watch" is the key | Ceiling bonks feel like a control bug; exits are invisible |
| S3 Compartments | The tile next to spawn is bait (it drops Nib into a sealed column). Walking on retracts a ceiling; a pit opens above the bait tile; one tile retreats and one dodges to a wall | Ignore the bait, climb to the upper corridor, jump the new pit, meet the dodging tile | 4 / 3 | D4 | A tidy small puzzle | — |
| S4 Push-back | A tile at body height that cannot be jumped. Each touch sends Nib back, steps the tile on, and drops one floor chunk. On the sixth approach the floor collapses; one chunk comes to rest low, and a tile spawns beside it | Approach six times, then steer onto the resting chunk and walk into the new tile | 8 / 7 | D5 | The trap destroys the floor that becomes the answer | Six identical approaches; about 9 s of setup per try |
| S5 Hunter | Open pit, two floating blocks just under the ceiling (no jumping), and a floating bait tile that moves above the tile you head for (scripted order) and drops you to death | A fixed sequence of five tiles that avoids the hunter's next spot | 6 / 5 | D5 | The hunter is a real opponent | Learned only by dying; the scripted order is not readable |

### L9 — "your body changes size" · Claude S1 (+ S3 replay), user S2–S5

Rounded domes on floors, ceilings or walls change Nib's size on touch. The forms seen are:
- tall;
- tiny;
- tall and thin;
- wide and flat;
- very wide;
- back to normal.

Most changes are gradual (about 0.6 s, then a steady growth), and some are timed. Size changes reach, jump height and which gaps fit. Domes are one-shot.

| Stage | Mechanic and trigger (observed) | Solution | Cleared by · deaths | D | Strength | Weakness |
|---|---|---|---|---|---|---|
| S1 Grow, shrink | A floor dome makes Nib grow tall (it starts about 0.6 s after the touch). Tall Nib dies on ceiling spikes. A ceiling dome shrinks Nib very small, which removes a pit's spikes and lets it pass under a column. A last floor dome grows Nib from floor to ceiling into a spike block | Run while still short; jump into the ceiling dome; drop past the pit; slip under the column; hop the last dome | Claude · 3 att / 2 | D3 | Every size has a reason in one room | — |
| S2 Strand | Grow, hit a ceiling dome, shrink to tiny. The shrink opens a hole by the start and raises a platform across the pit, leaving gaps at both ends. Tiny Nib jumps very low, and the far dome cannot be avoided | Let tiny Nib touch the far dome. It grows large; move back over the platform while large. About 1.3 s later it reverts to **normal** size, and a normal jump clears the last gap | **User** · ≈19 (Claude 18 runs / 14 explicit, ≈16 in notes, no clear) | D6 | The best "aha" of the batch: use the timed revert | The revert timer has no cue; deaths are almost all blind |
| S3 Thin, then wide | An upper dome makes Nib tall and thin, so it can drop down a narrow shaft. On the lower floor a crack opens and widens. A lower dome makes Nib wide and flat; wide Nib bridges the gap. T-shaped springs on blocks bounce wide Nib up to the door ledge | Thin → shaft → jump the crack early → wide → bridge → springs → ledge | **User** (3) · Claude replay (6 att / 1) | D4 | Two sizes, each with one job | The crack gives very little warning |
| S4 Wide climb | Nib becomes wide on a pillar; small blocks form stairs; a dome on the top block makes Nib very wide and slow-falling; it drifts over to the door shelf and reverts to normal. **Corrected 2026-12-15 (U8c, 51 fps):** one floor dome starts a slow growth (≈ 2.5 s) while Nib climbs static stairs; no slow fall, the very wide body rests on the top block and the shelf; a spike carpet creeps along the floor behind Nib | Use the blocks as stairs, take the top dome, drift onto the shelf, walk to the door | **User** · 1 (replay 5) | D4 | A sense of flight | The left floor spikes punish the first instinct with no tell |
| S5 Size chamber | Walking toward the door opens a hole in the top floor; Nib drops into a sealed chamber. Ceiling domes cycle Nib through sizes (wide, then very wide, then normal); the very wide form coincides with the opening of a second shaft in the ceiling; a spring appears in the floor and launches Nib up the shaft to the door | Let the domes cycle you, then take the spring as normal Nib | **User** · 0 on rec6 only | D3 | A calm, playful finale | Little challenge after S2–S4 |

### L10 — "the door lies" (chest-like finale) · Claude S1, user S2–S5

| Stage | Mechanic and trigger (observed) | Solution | Cleared by · deaths | D | Strength | Weakness |
|---|---|---|---|---|---|---|
| S1 Retreat | When Nib gets close, the door slides away and floor spikes pop up where it stood; this happens twice. Jumping toward the door makes spikes pop where Nib lands. Then the door sinks into the floor and reappears by the spawn; on the way back one spike set creeps after Nib | Jump each spike set on landing, reach the far end, come back with two jumps, and walk in | Claude · 9 att / 5 | D4 | The door's "personality" in one room | The first approach kills with no tell |
| S2 Stepping pads | Spike field with one pad. Landing on a pad spawns the next pad further from the door, building stepping stones away from it. Reaching the end makes the real door appear back on the safe floor; the pads then sink into the spikes | Hop to the end, then hop back quickly before the pads sink | **User** · ≥ 5 | D4 | The bridge you build leads away from the goal | The sinking speed is only learned by dying |
| S3 Zigzag | A descending zigzag corridor. At the bottom, the door slides toward a spike bed as Nib approaches, and a small spike bump pops up in front of Nib | Jump the bump and catch the door before it reaches the spikes | **User** · 1 | D3 | Short and clear | Plain repetition of S1's idea |
| S4 Decoy | A room with no floor. A door stands on a floating stem in mid-air. Landing on it does not enter it: the real door appears on a small ledge, and the decoy drops away. **Corrected 2026-12-15 (U9, 51 fps):** the contact bounces Nib ≈ 190 pt and starts the decoy sliding toward the ledge (≈ 145 pt/s); the real door appears and the decoy falls only at the end of that slide (≈ 4.2 s), so Nib rides it by bouncing | Land on the decoy, then jump at once to the real door | **User** · 4 | D4 | The fake door is a platform | Whether the trigger is landing or proximity could not be settled at the recording resolution |
| S5 Puppet door | Nib is walled in at one end of a long platform; the door is at the other end. **The door copies Nib's input**: left moves it left, jump makes it jump. Hazards for the door are a gap at the far edge, a spike bump in the middle, and a pit that opens near Nib | Steer the door to Nib: hop it over the bump and over the pit | **User** · 3 | D4 | The best finale idea of the batch: control transfer | — |

## 5. Upgrade proposals for our 25 stages (Level 006–010)

These are **directions**, not designs. Each keeps the reference stage's core idea but follows these rules:
- uses our own layout, route and trap chain;
- aims for more surprise and more thinking, not faster traps;
- follows **Troll first, fair second**: an ordinary BEFORE state, the tell as the trap fires, and a memory mark afterwards;
- reuses existing traps first;
- does **not** use flip lines (W01-002 is still open).

The proposed 1:1 mapping applies to themes (§7, item 1). The D column follows the recommended curve in §6.

### Level 006 ← L6 "platforms with a schedule" · Moving Platforms

| Our stage | Upgrades | Direction (troll → tell → memory) | D | Engine |
|---|---|---|---|---|
| s01 Ferry | L6 S1 | The express ferry sinks. Board the empty returning shuttle to raise a transfer stop, then leave the shuttle before it carries you back. Its rail records the turn. | D4 | moving_block, hold_triggers |
| s02 Turnaround | L6 S2 | The obvious ride passes the goal. Stay aboard to trip a switch, then use the return leg. Rail arrows turn at the switch and leave a notch. | D3 | moving_block, grounded hold |
| s03 Bricklayer | L6 S3 | Two builders compete for one socket. Trigger the short block first to stop the long one sealing the way. Shake and a socket outline explain the order. | D4 | moving_block, shake |
| s04 Still Bridge | L6 S4 | Running spends the bridge. At a marked rest point a grounded landing releases a replacement stone. Jump back to that stone as the original path folds. Keep its outline. | D4 | hidden_platform, moving_block, collapse_wave |
| s05 Counterweight | L6 S5 | The retreating ferry seems lost. Board a sinking weight to raise its dock, then transfer back as the departure floor collapses. Paired rail marks expose the trade. | D4 | moving_block, collapse_wave |

### Level 007 ← L7 "springs lie" · Springs

| Our stage | Upgrades | Direction | D | Engine |
|---|---|---|---|---|
| s01 Echo | L7 S1 | A bounce wakes spikes at the obvious landing. Use the same bounce to sail past them to a quiet landing. The spring compresses and the spike scar stays. | D3 | Spring trigger, hidden_spikes |
| s02 Relay | L7 S2 | The high spring is out of reach. Bounce away from it to call it down, then walk back underneath the spent pad. A puff and rail show the new stop. | D3 | Spring trigger, moving_block |
| s03 Runaway | L7 S3 | The spring leaves its carrier at a fork. Follow the pad for a high route or let it go and ride the now unobstructed carrier. A split trail records both paths. | D4 | Spring path, detach, moving_block |
| s04 Dodger | L7 S4 | Approaching head-on sends the pad under a hazard. Feint from the opposite approach so its fixed dodge parks it safely. A groove records the chosen endpoint. | D4 | Spring path, sliding_hazard |
| s05 Chorus | L7 S5 | A lead bounce moves two answering pads apart. Take a neutral bounce to line them up again, then commit to the transfer. Paired ticks show alignment. | D4 | Spring trigger, shared moving_block |

### Level 008 ← L8 "the tile sends you" · Teleport Tiles

| Our stage | Upgrades | Direction | D | Engine |
|---|---|---|---|---|
| s01 Return Ticket | L8 S1 | The first transfer seems to undo progress. Its arrival reveals a foothold at departure. Take the return tile to use it. A flash links the new stone and exit mark. | D3 | teleporter, hidden_platform |
| s02 Drifter | L8 S2 | The convenient exit drifts away. Board its carrier first to park the destination, then take the tile before the counterweight falls. Mark the moving destination. | D4 | teleporter, moving_block, falling_block |
| s03 Backtrack | L8 S3 | A tempting shortcut loops safely. A deliberate return across its approach shifts a gap, exposing a second destination. Leave a groove across the old route. | D4 | teleporter, shifting_gap, zone_dir |
| s04 Push-back | L8 S4 | A rejection dislodges a weight. On the next approach ignore the tile and step onto the settled weight to an alternate exit. Its impact outline stays visible. | D4 | teleporter, falling_block (solid_after) |
| s05 Hunter | L8 S5 | Lure the intercepting tile onto a spare track. It blocks the obvious transfer but becomes the return ticket after the destination shifts. A rail marks its fixed stop. | D4 | teleporter, moving_block |

### Level 009 ← L9 "your body changes size" · Size Domes

Needs the new `body_rule` (§7, item 3). Without it, this level needs a replacement theme.

| Our stage | Upgrades | Direction | D | Engine |
|---|---|---|---|---|
| s01 Clearance | L9 S1 | Growing too soon closes the easy passage. Stay small until a height test, then deliberately grow to reach its high contact. The outline left by each dome shows the change. | D3 | body_rule |
| s02 Borrowed Time | L9 S2 | Grow to touch a high switch, then choose where to wait for normal size. The rising carrier becomes an obstruction if boarded too early. Pulse and rail explain why. | D4 | body_rule timer, moving_block |
| s03 Selective Spring | L9 S3 | Thin reaches the switch but cannot fire the pad. Shift the gap from that side, then return wide to power the spring. Its compression records a valid hit. | D4 | body_rule, Spring trigger, shifting_gap |
| s04 Glide | L9 S4 | Gliding past the first safe stop looks useful until the long glide ends in spikes. Touch a reset dome early to fall onto a broad landing. Pulse and dome imprint signal the choice. | D4 | body_rule slow fall, hidden_spikes |
| s05 Size Lock | L9 S5 | Choose the order of two one-shot domes. Wide reaches the release, thin fits the exit. Spending thin first moves the door out of reach. Spent outlines reveal the order. | D4 | body_rule, moving_exit |

### Level 010 ← L10 "the door lies" · Door Games (chest node)

Keeps the draft theme name "Door Games" with new content from the research.

| Our stage | Upgrades | Direction | D | Engine |
|---|---|---|---|---|
| s01 Shy Door | L10 S1 | Pursuit wakes spikes at the next stop. Trigger its next hop from a safe detour and intercept it. A hop trace shows which approach worked. | D3 | moving_exit, hidden_spikes |
| s02 Wrong Bridge | L10 S2 | Each wrong-way landing sends a pad toward the goal. Stop building early and use the displaced pads as a shortcut because the next landing sinks the first. Wobble and outlines show the cost. | D4 | hidden_platform, moving_block, moving_exit |
| s03 Patient Door | L10 S3 | Running drives the exit past the meeting point. Stop to park it while a spike retracts, then resume to meet it. Motion ticks freeze and leave a track. | D4 | moving_exit, Move-while-moving, hidden_spikes |
| s04 Decoy | L10 S4 | The fake entrance releases its support. Jump off immediately and miss the transfer, or stay on the weight until the real door hops to the transfer stop. A fading stamp marks the decoy. | D4 | fake_exit, moving_block, moving_exit |
| s05 Puppet Door | L10 S5 | First steer the door onto a release plate. Now both bodies move. Park one against a stop to offset their shared jumps, then reunite as the gap shifts. Paired footprints show the offset. | D5 | Puppet Door, shifting_gap, hidden_spikes |

### Reuse and fixture scope for M2 (pending approval)

The engine column names dependencies. Each proposal still needs an original route and artwork. At design review compare at least two independent differences per stage under [§6](REFERENCE_GAMEPLAY_RESEARCH.md#6-rules-for-our-own-levels-anti-clone), including trap order and travel or room constraints. No reference coordinates, art or timing scripts carry over.

Reuse `moving_block` for scripted carriers, `hidden_platform` for reveals, `collapse_wave` below run speed, fixed gap shifts, spike cycles, solid landings and ordinary exit hops. A grounded hold latches an entry, so it cannot detect continuous stillness. Test the proposed combinations in isolation, especially pad attachment, directional choice, moving destinations and marks. Simplify unsupported combinations before expanding scope.

| Fixture | Current boundary and proposed behaviour | Acceptance cases |
|---|---|---|
| Spring · 007, 009 s03 · medium | [Spring](../interactables/spring.gd) is static. Keep launch strength. Add a bounce event through a TrapBase adapter compatible with `triggered` / `fire_with`, moving support, fixed dodge and detach. Filter by active body form where needed | One event per launch, none on side contact or wrong form. Verify repeated bounces, landing during motion, shared row alignment, detach without duplicate collision and unchanged static springs |
| Teleporter · 008 · medium | New tile with fixed or moving exit anchor. Sample destination at activation, suspend input during transfer, restore control on emergence. Track discovery per tile, including moving marks | Single transfer per entry, no instant re-entry loop. Validate endpoints, clearance and directed reachability. Bot checks safe return, carrier motion and one-shot reset. Reject blocked arrivals |
| Body Rule · 009 · large | Stage-local normal, tall, tiny, thin, wide and slow-falling wide profiles. Keep feet anchored and visual, collision, hurtbox and Spring width in sync. Gradual or timed transitions pulse before expiry. Slow fall needs local motion logic. Keep shared `PlayerTuning` unchanged | Dedicated suite for growth against solids, safe blocked revert with retry, airborne expiry, one-shot order, spring eligibility and restoration. Check size-aware reachability and bot routes, including wrong orders. No trapped or invulnerable state |
| Puppet Door · 010 s05 · medium–large | Existing [MovingExit](../traps/moving_exit.gd) hops between anchors. Add an isolated door actor with local collision and shared left/right/jump input, then release Nib. No flip or global input remap | Test wall separation, door-only and joint movement, hazard on either body, one death per failure and one completion on reunion. Check bot synchronisation and ordinary exit regression |
| Move-while-moving · 010 s03 · small–medium | Sample horizontal self-motion each physics tick inside the zone. Exclude platform carry, passive fall and held input against a wall. Pause and resume door progress. A one-shot zone event cannot do this alone | Start, stop, reverse, leave and re-enter. No drift or skipped distance. Check a reachable catch while stopped and unchanged anchor hops elsewhere |

For each approved fixture, cover pause, death, respawn, active Restart Stage, stage change and deterministic replay. Clear transient state and pending callbacks. Retain discovered marks across death only within the visit, clear on active restart or exit. Check catalogue tiers, validator errors, bot success and declared wrong moves. Run deep tests for affected engine areas immediately under the existing [QA strategy](DEVELOPMENT_ROADMAP.md#qa-strategy-from-phase-42). These are acceptance criteria for later work. No fixtures or playable stages are part of M1.

## 6. Difficulty curve for Level 006–010

The batch 1 curve ends at **L005 s05 D5**, so L006 s01 may not be below D4 (one-tier rule). The reference L6–L10 run from D2 to D6, and they are harder than L1–L5 for the tool. The World 01 arc keeps D4–D5 for Level 016–019 and D5–D6 for the boss, so batch 2 should not use up the top of the scale.

**Recommended (A): batch 2 at D3–D4, one D5 at the Level 010 chest finale.**

| Level | s01 | s02 | s03 | s04 | s05 | Range |
|---|---|---|---|---|---|---|
| 006 Moving Platforms | D4 | D3 | D4 | D4 | D4 | D3–D4 |
| 007 Springs | D3 | D3 | D4 | D4 | D4 | D3–D4 |
| 008 Teleport Tiles | D3 | D4 | D4 | D4 | D4 | D3–D4 |
| 009 Size Domes | D3 | D4 | D4 | D4 | D4 | D3–D4 |
| 010 Door Games | D3 | D4 | D4 | D4 | D5 | D3–D5 |

- From 005 s05 D5 through all 25 proposals, every adjacent step is ≤1. Levels 006–009 end at D4. Total **6 D3, 18 D4, 1 D5**. Reference D values in §4 are independent estimates, including the L9 S2 D6 outlier.
- **World 01 minimum proposed for every required action is 14 consecutive frames at 60 Hz** (≈233 ms), including D5. Aim for 20+ where practical. Generic D3/D4/D5 floors (12/10/8) do not relax this target. W01-001 remains open. A shake or blink of ≥0.2 s alone cannot prove a playable window.
- Later, measure the narrowest contiguous success interval per action in fixed step. Suite 19 probes take-off positions. Separately vary release, steering, teleport exit, size expiry and shared jumps frame by frame with downstream success required. Widen landings or slow motion on failure. Verify on phone. **No Batch 2 windows measured yet.**
- Limit repeated beats to three, avoid D5-only chains below D5 and keep D3 to one new behaviour and ≤4 jumps. Budget at most two unavoidable surprise deaths per stage. Target first-play deaths D3 2–6, D4 3–8, D5 4–10. Check estimator within one tier after build. Add decisions or simplify interactions before changing ratings.

**Alternative B** raises the band to D4–D5 with the same window minimum. It leaves less room for later escalation.

## 7. Bảy quyết định chờ phê duyệt

| # | Đề xuất | Lợi ích | Đánh đổi và phương án khác | Ảnh hưởng tới engine |
|---|---|---|---|---|
| 1 | Giữ chủ đề 1:1 theo thứ tự Moving Platforms, Springs, Teleport Tiles, Size Domes, Door Games (rương 010) | Mỗi level dạy một quy luật qua năm tình huống mới | Giữ bản nháp cũ ít tốn công hơn nhưng lặp nhiều ý Batch 01 | Tái dùng bẫy cũ và bổ sung năm nhóm fixture ở §5 |
| 2 | Chọn A, D3–D4 và duy nhất 010 s05 D5, mọi thao tác ≥14 frame | Có nhịp nghỉ và còn dư địa cho boss | B (D4–D5) thử thách sớm hơn nhưng dễ gây mệt | Bổ sung phép đo theo frame cho thao tác ngoài cú nhảy, giữ vật lý chung |
| 3 | Làm Body Rule cho 009 | Kích thước thay đổi cách đọc đường đi | Chi phí cao nhất. Có thể thay bằng phòng tự sắp xếp với khối và khe dịch chuyển | Đồng bộ va chạm, vùng nhận sát thương và rơi chậm. Cần validator, bot và bộ test riêng |
| 4 | Hiện đích sau lần dùng đầu của từng ô | Giữ bất ngờ và cho phép học ở lần sau | Luôn hiện dễ đọc hơn. Luôn ẩn dễ buộc người chơi đoán | Lưu dấu qua lần chết, bám đích di động, xóa khi chủ động chơi lại hoặc rời màn |
| 5 | Duyệt cả Puppet Door hai nhịp và Move-while-moving | Hai bài toán khác nhau về dừng và phối hợp | Có thể bỏ nhịp điều khiển chung hoặc thay cửa dừng theo chuyển động bằng các lần nhảy cố định | Cần thân cửa riêng và cập nhật liên tục. Bỏ nhịp hai vẫn cần thân cửa |
| 6 | Không dùng flip lines, giữ W01-002 mở | Tránh lỗi giữ phím làm mất hiệu ứng đảo vận tốc | Ít biến thể điều khiển hơn. Nếu muốn dùng phải xử lý W01-002 trước | Không sửa điều khiển chung trong batch này |
| 7 | Công nhận 8 màn người dùng cung cấp lượt qua có bằng chứng (L9 S2–S5, L10 S2–S5) | Đủ dữ liệu phân tích 25 màn | Một số lần chết chưa biết, L9 S5 dựa vào replay. Có thể giữ quyết định này ở trạng thái chờ | Không thay đổi engine. Không dùng số ước tính để hiệu chỉnh vật lý |

**Trạng thái ngày 13/12/2026** — M1 hoàn tất và đang chờ duyệt. Chưa bắt đầu M2, Pencil hoặc gameplay 006–010.
