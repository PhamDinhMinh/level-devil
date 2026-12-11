# Batch 2 Research Report — reference Level Devil L6–L10 (Research Gate)

Phase 4.2, batch 2, steps 1–3 of the workflow in [REFERENCE_GAMEPLAY_RESEARCH.md](REFERENCE_GAMEPLAY_RESEARCH.md) §0.1. Branch `feat/world-01-batch-02`, 2026-12-11.

This report is the input for the **Design Gate**. It contains upgrade *directions*, not designs:
- no Pencil board has been started;
- no Level 006–010 gameplay has been built.

The condensed stage records are in [REFERENCE_GAMEPLAY_RESEARCH.md](REFERENCE_GAMEPLAY_RESEARCH.md) §2 (Levels 6–10). The text-only attempt log is [research/batch02_attempts.jsonl](research/batch02_attempts.jsonl).

**Decisions needed from the user** before the Design Gate are in §7.

## 1. Outcome

| Item | Result |
|---|---|
| Stages | **25 of 25 cleared and analysed** (5 levels × 5 stages; every reference level again has 5 stages) |
| Who cleared | **Claude 17, user 8** (see §1.1). The user played under the rule set on 2026-12-11: after 10 failed tries Claude asks for help, records passively and sends no input while the user plays. A user clear counts when enough was recorded to analyse it |
| Skips | None. No rewarded "Skip" was used and no ad was used to pass a stage. One stage advanced by accident during a tooling fault and was **not counted**; it was replayed and cleared properly (§1.3) |
| Assumptions | None. Every mechanic below was seen in recorded frames. Where the frames could not settle a detail, the text says so |
| Tools | QaPlay as in batch 1, plus passive recording (wait-only scripts inject nothing) and a retry-screen counter for the user's runs. Fixes in §1.3 |
| Progress and ads | Played from the device's save; never reset. Ads were closed with their own X or Close button, or with Back where the user allows it; nothing was bought or installed |

| Level | Theme (our reading) | Claude attempts / deaths | User deaths (recorded) | Reference D by stage (S1–S5) |
|---|---|---|---|---|
| L6 | Platforms with a schedule | 33 / 24 | — | D2, D4, D5, D5, D4 |
| L7 | Springs lie | 35 / 21 | — | D3, D5, D3, D5, D5 |
| L8 | The tile sends you | 29 / 24 | — | D3, D5, D4, D5, D5 |
| L9 | Your body changes size | S1 3 / 2; S2 18 / 16 (not cleared); S3 replay 6 / 1 | S2 ≈ 20, S3 3, S4 1, S5 0 (first clears); full replay 9 | D3, D6, D4, D4, D3 |
| L10 | The door lies | S1 9 / 5 | S2 ≥ 5, S3 1, S4 4, S5 3 | D4, D4, D3, D4, D4 |

Attempt counts are a tool's, not a skilled human's. L7 and L8 were the hardest levels so far for the tool (S4 and S5 of both need frame-tight steering in the air). L9 S2 is the only stage of the batch where the tool failed outright.

### 1.1 Who cleared which stage

| Stage | Cleared by | Evidence |
|---|---|---|
| L6 S1–S5 | Claude | QaPlay runs |
| L7 S1–S5 | Claude | QaPlay runs |
| L8 S1–S5 | Claude | QaPlay runs |
| L9 S1 | Claude | QaPlay runs; also replayed twice (0 deaths) |
| L9 S2 | **User** | Claude: 18 attempts, about 16 deaths, not cleared. The user's clear was recorded (two recordings, about 20 retries in total); the solution is fully visible |
| L9 S3 | **User**, then Claude | The user's first clear recorded; Claude later replayed and cleared it from that analysis (6 runs, 1 death) |
| L9 S4 | **User** | Recorded twice (1 death on the first clear, 5 on the replay) |
| L9 S5 | **User** | The first clear was not recorded. The user replayed the whole of Level 9 on request with recording on; S5 was cleared with 0 deaths |
| L10 S1 | Claude | The user's first clear was not recorded, so Claude replayed it (9 runs, 5 deaths; 2 of the deaths were Claude's own timing slips) |
| L10 S2–S5 | **User** | One recording of all four stages. S2 already showed the rewarded Skip button at the start of the recording, so some S2 deaths happened before it |

### 1.2 Totals

- **Claude:** 136 counted attempts and 98 deaths across the 17 stages Claude cleared (L6 33 / 24, L7 35 / 21, L8 29 / 24, L9 S1 3 / 2 plus the S3 replay 6 / 1, L10 S1 9 / 5), plus 18 attempts and about 16 deaths on L9 S2 without a clear.
- **User:** about 37 recorded deaths on first clears (L9 S2–S4 ≈ 24, L10 S2–S5 ≥ 13) and 9 on the full Level 9 replay.
- The game's own death counter went from 77 (before L6) to 257 (after the Level 9 replay).
  - It counts every death, including tooling slips, replays and deaths outside the recordings.
  - So it is higher than the sum above, and the two numbers are not expected to match.
  - The per-stage counts above come from the logs and the recordings.

### 1.3 Incidents and tool fixes

- **L6 S3 accidental advance (not counted).**
  - On the first pass, after 2 deaths, the stage advanced to S4 during blind retry taps over a full-screen ad.
  - No app was installed and the Play Store was not opened.
  - The cause is not verified, so it is **not counted as a clear**.
  - Level 6 was replayed (S1 and S2 first try) and S3 was cleared properly: 5 attempts, 4 deaths.
  - Total for S3: 7 attempts, 6 deaths.
- **Fix: `--retry-tap`** now taps only when the game is in front **and** the yellow "TAP TO RETRY" caption is visible ([tools/android/qaplay.py](../tools/android/qaplay.py)).
- **Fix: frame storage.** Frames are compressed after each run (gzip) and read back transparently, so long sessions fit on disk.
- **Passive recording for the user's play.**
  - A wait-only QaPlay script records the screen and injects no key events (only `press`, `release` and `hold` steps inject).
  - A retry-screen counter places each user death on the timeline.
  - Limit found: the capture only produces frames when the screen changes. One recording therefore ended on a static screen before the user reached L9 S5. The user replayed Level 9 to fill that gap.
- **Two tooling slips by Claude**, counted as deaths on L10 S1:
  - one key script was written in milliseconds instead of seconds;
  - one run sent keys during the stage reset.

## 2. What the reference does well in L6–L10

1. **Each level owns one object or rule, and every stage makes it lie in a new way.** Platforms with a schedule (L6), springs (L7), teleport tiles (L8), the hero's own body size (L9), and the door (L10). As in batch 1, every level follows introduce → repeat → disguise → invert → combine.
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
5. **Strong finales built on control transfer.** In L10 S5 the door copies the player's input, so the player steers the exit to themselves. In L9 S2 the player has to use the size timer.
6. **Readable motion.** Moving platforms, drifting tiles and sinking pads move at a steady, visible speed. Waiting and watching is rewarded.

## 3. What we should do better

| Weakness seen | Where | Our rule for batch 2 |
|---|---|---|
| Frame-tight steering in the air (springs, chained teleports) | L7 S4, L7 S5, L8 S2, L9 S2 | Windows never below the tier floor; any stage that needs steering in the air gets a wide landing (≥ 14 f at D4) |
| Long setup before the risky part, so every death replays 5–10 s | L8 S4 (about 9 s), L8 S5 (4 chained teleports), L6 S4, L9 S2 | The risky beat comes within about 4 s of spawn, or the setup is skippable once learned (a shortcut the stage itself reveals) |
| Invisible destinations | L8 (every teleport exit) | Exit markers appear after the first use (`memory_mark`), so only the first visit is blind |
| Hidden timers | L9 S2 (the revert to normal size comes after about 1.3 s, with no cue) | Any timed state shows a cue on Nib (pulse or blink) before it ends |
| Ceiling bonks that feel like a control bug | L8 S2, L8 S5, L7 S4 | Low ceilings are allowed as a constraint, but never 8 px above a block the player must jump from |
| Repetition as difficulty | L8 S4 (6 identical touches), L6 S4 (slow rebuild) | At most 3 repeats of the same beat, then a change |
| Two-tier jump inside a level | L9 S1 D3 → S2 D6, L6 S1 D2 → S2 D4 | At most one tier between neighbouring stages (DIFFICULTY_SYSTEM) |
| A level that is mostly learned by dying blind | L8 S5 (a bait tile that hunts the target), L10 S1 | Troll first, fair second: the first death leaves a visible cause and a memory mark |

## 4. Per-level and per-stage analysis

Positions are in words; no layout, coordinate or art is taken from the reference.

### L6 — "platforms with a schedule" · 33 attempts / 24 deaths · Claude

Platforms move, vanish, rebuild or rise on their own schedule, and the player has to read it.

| Stage | Mechanic and trigger (observed) | Solution | Att / deaths | D | Strength | Weakness |
|---|---|---|---|---|---|---|
| S1 Ferry | A row of three moving blocks carries Nib toward the door ledge. The left block drops after about 2 s, the right after about 4 s; the middle block docks at the ledge | Stand on the middle block and ride | 3 / 2 | D2 | A quiet introduction: "the platform chooses" | The choice is a coin toss on the first try |
| S2 Scroll | The first input starts a row of floating blocks scrolling toward a wall. Nib keeps no platform speed in the air. Riding past the middle of the room reverses the row for good, and the blocks widen | Ride the start block, jump at the right moment, walk, then jump from a block edge to the door ledge | 8 / 5 | D4 | The reversal is a real twist, and it is learned in one death | The cause of the reversal (a position line) has no tell. No momentum makes jumps from moving blocks feel off |
| S3 Stack | A floating block in a shaft. Landing on it makes wall blocks slide in at Nib's feet from alternate sides, about 1.25 s apart, building a pillar. A block that arrives while Nib stands on its path shoves Nib off | Jump just before each arrival, 5 layers, then walk to the pillar edge and jump to the ledge | 7 / 6 (+ incident, §1.3) | D5 | The "trap builds your stairs" reversal | Five exact beats in a row; the arrival side has no tell |
| S4 Rebuild | A bridge of small blocks vanishes on the first input. The first block returns when Nib nears the edge; the rest rebuild one at a time behind it while the first ones vanish again | Hop (not walk) block to block, wait on block 4 for block 5, then the ledge | 8 / 6 | D5 | Rhythm and patience together | Slow rebuild means long waits and long replays |
| S5 Riser | A staircase to the door ledge. Climbing starts a bottom-up collapse that cannot be outrun. Standing on one middle step makes it rise to ledge height while the others drop; the top step crumbles on touch | Climb to the riser and stand still, then walk to its edge and jump | 7 / 5 | D4 | "Stop instead of run" inverts the chase habit | The riser looks like every other step until it moves |

### L7 — "springs lie" · 35 attempts / 21 deaths · Claude

Every spring does something besides bouncing: it spawns a hazard, moves, dodges, shifts or detaches.

| Stage | Mechanic and trigger (observed) | Solution | Att / deaths | D | Strength | Weakness |
|---|---|---|---|---|---|---|
| S1 Spawners | Each bounce spawns a hazard: a shelf spring spawns shelf spikes, two floor springs spawn trailing floor spikes (the bounce clears them), and the third spring spawns ceiling spikes | Bounce over the spawned spikes; jump **over** the third spring | 4 / 1 | D3 | One idea, three framings in one room | — |
| S2 Bait pit | Three pits; two have springs, the middle one has none and its spikes retract (bait). Flying over the third pit extends its spikes. Bouncing in the third pit and leaving it raises a block with a spring at its edge | Use pit 3 to raise the block, then jump up beside it and land on its far end for a high bounce | 14 / 7 | D5 | A route that is built by using the trap | The order is hard to discover; most deaths come from an unreadable spike extension |
| S3 Runaway spring | A spring on a pillar slides away after first contact, and after about 3 s the spring detaches and floats | Ride it with short steering taps, bounce to the far ledge | 3 / 3 | D3 | Funny and readable | — |
| S4 Shaft | A spring at the bottom of a shaft dodges sideways while Nib falls. Chained springs lead under an overhang; ceiling spikes appear over a tall block and a spring pops up past it | Steer into the dodge, time bounces under the overhang, jump over the pop-up, drop down the far shaft and walk back to the door | 10 / 5 | D5 | A full chain with four beats | Air steering with very small windows |
| S5 Shifting row | Four springs over an open pit. The row shifts just before each contact, in a fixed pattern that ends with the last spring next to the ledge | Short hops in rhythm, then hold toward the ledge after the third contact | 4 / 5 | D5 | The pattern is learnable | Learned only by dying; tight timing |

### L8 — "the tile sends you" · 29 attempts / 24 deaths · Claude

A tile that, on touch, dissolves Nib (about 0.8 s) and drops it from a fixed exit point. Exits are never next to another tile, and used tiles often vanish. Tiles drift, dodge, act as bait or push the player back.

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
| S2 Strand | Grow, hit a ceiling dome, shrink to tiny. The shrink opens a hole by the start and raises a platform across the pit, leaving gaps at both ends. Tiny Nib jumps very low, and the far dome cannot be avoided | Let tiny Nib touch the far dome. It grows large; move back over the platform while large. About 1.3 s later it reverts to **normal** size, and a normal jump clears the last gap | **User** · ≈ 20 (Claude 18 att / ≈ 16, not cleared) | D6 | The best "aha" of the batch: use the timed revert | The revert timer has no cue; deaths are almost all blind |
| S3 Thin, then wide | An upper dome makes Nib tall and thin, so it can drop down a narrow shaft. On the lower floor a crack opens and widens. A lower dome makes Nib wide and flat; wide Nib bridges the gap. T-shaped springs on blocks bounce wide Nib up to the door ledge | Thin → shaft → jump the crack early → wide → bridge → springs → ledge | **User** (3) · Claude replay (6 att / 1) | D4 | Two sizes, each with one job | The crack gives very little warning |
| S4 Wide climb | Nib becomes wide on a pillar; small blocks form stairs; a dome on the top block makes Nib very wide and slow-falling; it drifts over to the door shelf and reverts to normal | Use the blocks as stairs, take the top dome, drift onto the shelf, walk to the door | **User** · 1 (replay 5) | D4 | A sense of flight | The left floor spikes punish the first instinct with no tell |
| S5 Size chamber | Walking toward the door opens a hole in the top floor; Nib drops into a sealed chamber. Ceiling domes cycle Nib through sizes (wide, then very wide, then normal); the very wide form opens a second shaft in the ceiling; a spring appears in the floor and launches Nib up the shaft to the door | Let the domes cycle you, then take the spring as normal Nib | **User** · 0 | D3 | A calm, playful finale | Little challenge after S2–S4 |

### L10 — "the door lies" (chest-like finale) · Claude S1, user S2–S5

| Stage | Mechanic and trigger (observed) | Solution | Cleared by · deaths | D | Strength | Weakness |
|---|---|---|---|---|---|---|
| S1 Retreat | When Nib gets close, the door slides away and floor spikes pop up where it stood; this happens twice. Jumping toward the door makes spikes pop where Nib lands. Then the door sinks into the floor and reappears by the spawn; on the way back one spike set creeps after Nib | Jump each spike set on landing, reach the far end, come back with two jumps, and walk in | Claude · 9 att / 5 | D4 | The door's "personality" in one room | The first approach kills with no tell |
| S2 Stepping pads | Spike field with one pad. Landing on a pad spawns the next pad further from the door, building stepping stones away from it. Reaching the end makes the real door appear back on the safe floor; the pads then sink into the spikes | Hop to the end, then hop back quickly before the pads sink | **User** · ≥ 5 | D4 | The bridge you build leads away from the goal | The sinking speed is only learned by dying |
| S3 Zigzag | A descending zigzag corridor. At the bottom, the door slides toward a spike bed as Nib approaches, and a small spike bump pops up in front of Nib | Jump the bump and catch the door before it reaches the spikes | **User** · 1 | D3 | Short and clear | Plain repetition of S1's idea |
| S4 Decoy | A room with no floor. A door stands on a floating stem in mid-air. Landing on it does not enter it: the real door appears on a small ledge, and the decoy drops away | Land on the decoy, then jump at once to the real door | **User** · 4 | D4 | The fake door is a platform | Whether the trigger is landing or proximity could not be settled at the recording resolution |
| S5 Puppet door | Nib is walled in at one end of a long platform; the door is at the other end. **The door copies Nib's input**: left moves it left, jump makes it jump. Hazards for the door are a gap at the far edge, a spike bump in the middle, and a pit that opens near Nib | Steer the door to Nib: hop it over the bump and over the pit | **User** · 3 | D4 | The best finale idea of the batch: control transfer | — |

## 5. Upgrade proposals for our 25 stages (Level 006–010)

These are **directions**, not designs. Each keeps the reference stage's core idea but follows these rules:
- uses our own layout, route and trap chain;
- aims for more surprise and more thinking, not faster traps;
- follows **Troll first, fair second**: an ordinary BEFORE state, the tell as the trap fires, and a memory mark afterwards;
- reuses existing traps first;
- does **not** use flip lines (W01-002 is still open).

The mapping is 1:1, reference L*n* → our Level 00*n* (decision 7.1). The D column follows the recommended curve in §6.

### Level 006 ← L6 "platforms with a schedule" · Moving Platforms

| Our stage | Upgrades | Direction (troll → tell → memory) | D | Engine |
|---|---|---|---|---|
| s01 Ferry | L6 S1 | Three ferries leave together. The ferry that heads straight for the door sinks halfway; the slow one that seems to go nowhere turns and docks. Second beat: it stops one hop short, and a step rises only while Nib stands on it (rider hold) | D4 | `moving_block` (carry, sink, `hold_triggers` GROUNDED), `memory_mark` rails |
| s02 Turnaround | L6 S2 | The first input starts a conveyor of blocks. Crossing a visible marker reverses it (the rail arrows flip). The upgrade: the reversal is a **tool**. The door ledge is only reachable on the return trip, so the player must ride past the marker on purpose | D3 | `moving_block` loop + hold trigger on a marker zone; rail `memory_mark` |
| s03 Bricklayer | L6 S3 | Blocks slide in from alternating walls and stack under Nib if it jumps each one. Each block shakes 0.2 s first on its own wall. Second beat: the last block comes from the door side and would shove Nib into a pit, so the player stands on the far edge for that one | D4 | `moving_block` × 5 with `shake`, `fire_with` chain |
| s04 Still Bridge | L6 S4 | Inverts the reference. The bridge vanishes on the first step and rebuilds **only while Nib stands still**; once Nib moves, the stones behind it start to fall. The player plans where to stop | D4 | `hidden_platform` / `disappearing_platform` chain, `moving_block` hold triggers, `collapse_wave` behind |
| s05 The Riser | L6 S5 | A staircase that collapses when climbed. One middle step is a lift if Nib stops on it. It wobbles only once the collapse starts (the tell); its rail stays as a memory mark. Second beat: the lift stops short, and a ferry from s01 arrives to finish the trip | D4 | `collapse_wave`, `moving_block` (rise + carry), `memory_mark` |

### Level 007 ← L7 "springs lie" · Springs

| Our stage | Upgrades | Direction | D | Engine |
|---|---|---|---|---|
| s01 Echo Springs | L7 S1 | Three springs. Each bounce fires an "echo" hazard one beat later where Nib will land; the third spring's echo is on the ceiling, so it must be skipped. Teaches "a spring's bounce is a trigger" | D3 | `Spring` + **spring trigger** (fire on bounce), `hidden_spikes` (`fire_with`, `chain_delay`) |
| s02 Bait Pit | L7 S2 | Three pits; the one without a spring looks safest and is the trap. Using a real spring makes a new spring appear at the next pit, so the route is built in the order of use. The tell: the new spring rises with a puff where it will be | D3 | spring trigger, `moving_block` carrying a spring (rise), `hidden_spikes` |
| s03 Runaway | L7 S3 | A spring rides a drifting block. Halfway, the spring detaches and floats toward a ceiling notch where it would be lost. The player bounces before it gets there, or follows it to a better ledge (choice) | D4 | `moving_block` carrying a spring; spring detach (**spring on a path**) |
| s04 Dodger | L7 S4 | A climb of springs that dodge sideways a fixed distance when Nib falls toward them. A groove shows the dodge after the first time. The last spring fires ceiling spikes, so the exit is a drop beside the climb and a walk back. Wide landings (≥ 14 f) | D4 | spring on a path (dodge on approach), `sliding_hazard`, `memory_mark` groove |
| s05 Chorus | L7 S5 | A row of springs over a pit shifts one slot toward where Nib is heading before each contact. A full-height bounce in place shifts it back, so the player "conducts" the row into place. A finale of reading, not of reflex | D4 | springs on a shared `moving_block` row (steps triggered by contacts) |

### Level 008 ← L8 "the tile sends you" · Teleport Tiles

| Our stage | Upgrades | Direction | D | Engine |
|---|---|---|---|---|
| s01 Two Tiles | L8 S1 | The first tile is honest. The second drops Nib over spikes, but a shaft opens in the spikes as Nib falls (steer into it). After a tile is used, its exit shows a small marker | D3 | **`teleporter`** (new, library #16), `shifting_gap` or `hidden_platform`, exit `memory_mark` |
| s02 Drifter | L8 S2 | A tile drifts along a rail and its exit drifts with it (shown as a ghost marker after first use). The player waits until the exit hangs over the ledge. No ceiling-bonk constraint; the pressure is a second, falling tile | D4 | `teleporter` on a `moving_block` path, `falling_block` |
| s03 Bait Room | L8 S3 | Compartments. The tile next to spawn is bait and leads to a sealed nook with a visible way out that costs time. The route needs one backtrack, and a pit opens behind Nib on the way back (return trigger) | D4 | `teleporter`, `shifting_gap` with `zone_dir`, `hidden_spikes` |
| s04 Push-back | L8 S4 | Each touch sends Nib back, and the floor plank it loses falls into the pit below and fills it. **3 touches**, not 6, and the third plank is the bridge. The trap pays for itself | D4 | `teleporter` (exit behind), `falling_block` (`solid_after`) per touch |
| s05 Hunter | L8 S5 | A hunter tile moves toward the tile Nib heads for. The feint works: start toward one tile, then switch. The hunter always moves on the same visible rail, so it can be read after one death | D4 | `teleporter` (bait mode = exit into hazard) on a `moving_block` rail, triggered by zones per target |

### Level 009 ← L9 "your body changes size" · Size Domes

Needs the new `body_rule` (decision 7.3). Without it, this level is replaced (see 7.3).

| Our stage | Upgrades | Direction | D | Engine |
|---|---|---|---|---|
| s01 Grow / Shrink | L9 S1 | A grow dome and a shrink dome. The size you need is shown by the room (a low arch, then a high ledge), but the first dome is the wrong one for the next obstacle: the player must find the second dome before the arch | D3 | **`body_rule`** (new: size domes, per stage) |
| s02 The Timer | L9 S2 | Keep the best idea of the batch: a timed size that reverts. The upgrade is fairness. Nib pulses before it reverts, and the gap that needs normal size is visible from the start, so the player plans the revert instead of discovering it | D4 | `body_rule` timed size, `moving_block` (rising platform), `shifting_gap` |
| s03 Thin, Wide | L9 S3 | Thin to fit a shaft, wide to bridge a gap. The crack shows a hairline before it widens, and a spring answers only wide Nib (thin Nib falls past it) | D4 | `body_rule`, spring trigger, `shifting_gap` |
| s04 Glide | L9 S4 | A very wide form falls slowly. The player glides over a spike field to a shelf, and the glide ends at a fixed time (pulse cue). Second beat: the shelf is short, so the player must revert before landing by touching a ceiling dome on the way | D4 | `body_rule` (glide fall), `hidden_spikes` |
| s05 Size Lock | L9 S5 | A sealed room. Each exit fits only one size, and the domes cycle the size in a fixed order. The player chooses which dome to touch last. A memory-and-order finale | D4 | `body_rule` cycles, `moving_exit` or spring trigger |

### Level 010 ← L10 "the door lies" · Door Games (chest node)

Keeps the draft theme name "Door Games" with new content from the research.

| Our stage | Upgrades | Direction | D | Engine |
|---|---|---|---|---|
| s01 Shy Door | L10 S1 | The door backs away twice, leaving spikes where it stood. Then it sinks and reappears behind Nib at the spawn. Second beat: on the way back, the first spike set creeps toward the door; the player has to beat it there | D3 | `moving_exit` (anchors incl. behind spawn), `hidden_spikes`, `sliding_hazard` (approach) |
| s02 Wrong Bridge | L10 S2 | Landing on a pad builds the next pad **away** from the door. At the end the door appears back at the start, and the pads sink in the order they were made. Race back the same way. The sink order is the tell: the first pad sinks first | D4 | `hidden_platform` chain (ON_CONTACT reveal), `moving_block` sink, `moving_exit` |
| s03 Patient Door | L10 S3 | The door slides toward a spike bed **only while Nib moves**. Standing still stops it, and moving starts it again. The descent becomes stop-and-go reading, plus one pop-up bump | D4 | `moving_exit` + **move-while-moving** trigger (new zone condition) or `zone_require` per segment; `hidden_spikes` |
| s04 Decoy | L10 S4 | A door on a floating stem is a fake. Standing on it reveals the real door and starts the decoy's fall. The upgrade: the decoy falls **toward** the real door's ledge, so the player can ride it down and jump at the right height (a choice between a quick jump and a ride) | D4 | `fake_exit` (no spikes) on a `moving_block`, `moving_exit` reveal |
| s05 Puppet Door | L10 S5 | The door copies Nib's input; steer it home past a spike bump and an opening pit. Second beat for the chest finale: halfway, a wall drops and Nib is free too, so both must arrive together (one input, two bodies) | D5 | **`puppet` mode** (new, on `moving_exit` or a `control_rule` target), `hidden_spikes`, `shifting_gap` |

### Traps reused from batch 1

| Existing trap | Where in batch 2 |
|---|---|
| `moving_block` (carry, sink, rise, hold triggers, loops) | 006 all; 007·2–5; 008·2, 008·5; 009·2; 010·2, 010·4 |
| `collapse_wave` | 006·4, 006·5 |
| `hidden_platform`, `disappearing_platform` | 006·4, 008·1, 010·2 |
| `hidden_spikes` | 007·1–2, 008·3, 009·4, 010·1, 010·3, 010·5 |
| `sliding_hazard` | 007·4, 010·1 |
| `shifting_gap` | 008·1, 008·3, 009·2–3, 010·5 |
| `falling_block` (`solid_after`) | 008·2, 008·4 |
| `moving_exit`, `fake_exit` | 009·5, 010 all |
| `memory_mark` | rails, grooves, exit markers in every level |
| `control_rule` (flip lines) | **not used** (W01-002 open) |

### New mechanics needed

| Need | Levels | Exists? | Size | Notes |
|---|---|---|---|---|
| **Spring trigger and spring on a path** | 007, 009·3 | Partly (`Spring` is a static interactable) | Small–medium | A spring that emits `fired` on bounce (for `fire_with`), can ride a `moving_block`, detach, or dodge on approach. No physics change; the bounce strength stays the spring's |
| **`teleporter`** | 008 | No (library #16) | Medium | Touch → dissolve → drop-in at an exit anchor; the tile can move (path), dodge, vanish after use, or be bait (exit into a hazard). Exit marker via `memory_mark`. The validator and solution bot need teleport edges |
| **`body_rule`** (size domes) | 009 | No | **Large** | Per-stage change of Nib's collision size (tall, tiny, thin, wide, very wide with slow fall), gradual and timed, with a visible pulse before a timed revert. Touches the player's collision shape (not `PlayerTuning`), the HUD cue, the validator's reachability (size-aware gaps) and the bot. Needs its own test suite |
| **`puppet` exit** | 010·5 | No | Medium | The door body receives Nib's left / right / jump input (its own simple physics) while active. A new `moving_exit` mode or a `control_rule` redirect |
| **Move-while-moving trigger** | 010·3 | No | Small | A zone condition "only while the player is moving" (new `zone_require` value) |

Per §0 of the content plan, every missing mechanic is added to the engine, with test fixtures, **before** the Pencil design is approved.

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

- Steps: L005 s05 D5 → L006 s01 D4. Each level ends at D4 and the next starts at D3. Nothing jumps more than one tier.
- "More challenging than the reference" comes from more decisions per stage (an order to find, a choice of route, a second beat), not from tighter windows. Windows stay at or above the tier floor: ≥ 10 f at D4, ≥ 8 f at D5. Most windows are planned at 14 f or more.
- Expected deaths per stage follow DIFFICULTY_SYSTEM: D3 2–6, D4 3–8, D5 4–10.

**Alternative (B): raise batch 2 to D4–D5** (closer to the reference). This pushes Level 011–019 to D5 and leaves little headroom before the boss.

## 7. Decisions for the user (Design Gate inputs)

### 7.1 Level themes

- **1:1 mapping (recommended, used in §5).** 006 Moving Platforms, 007 Springs, 008 Teleport Tiles, 009 Size Domes, 010 Door Games (chest). This replaces the Phase 4.0 drafts Look Up, Blink, Not There and Jumpy Spikes. Most of their ideas (falling block, blink, fake floor, jump-reactive spikes) are already used in batch 1. Door Games keeps its name, with new content.
- **Keep the drafts** and use the research only for twists. Less engine work, but most of the strongest ideas of the batch would be lost (the timed size, the puppet door, the trap-built route).

### 7.2 The curve

Option A (recommended) or B from §6.

### 7.3 Size domes (`body_rule`)

This is the largest engine item of the batch, because it changes Nib's collision size per stage.
- **Build it (recommended):** collision only, no `PlayerTuning` change, with a dedicated suite, a size-aware validator and bot, and a visible pulse for timed states.
- **Or replace Level 009's theme** with a cheaper idea from the batch (for example "the room rearranges", built from `moving_block` and `shifting_gap`) and keep size domes for a later world.

### 7.4 Teleport exits

- **Exit markers appear after the first use (recommended)**, so only the first visit is blind (troll first, fair second).
- **Or always visible** (fairer, less troll).
- **Or never visible** (like the reference; not recommended).

### 7.5 Puppet door and move-while-moving trigger (Level 010)

- Approve the `puppet` exit mode and the new `zone_require` value.
- Or drop 010·5's second beat (Nib freed halfway) to keep the finale simpler.

### 7.6 Flip lines

Not used in batch 2. W01-002 stays open for Phase 4.5, or for the batch that first needs flip lines.

### 7.7 User-cleared stages

Accept the 8 stages cleared by the user (§1.1) as complete for the Research Gate, per the rule of 2026-12-11. Each has a recording and full analysis.
