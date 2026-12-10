# Batch 1 Research Report — reference Level Devil L1–L5 (Research Gate)

Phase 4.1, batch 1, step 1–3 of the workflow in [REFERENCE_GAMEPLAY_RESEARCH.md](REFERENCE_GAMEPLAY_RESEARCH.md) §0.1. Branch `feat/world-01-batch-01`, 2026-12-10.

This report is the input for the **Design Gate**. It does not contain any design. No Pencil board and no Godot work have been started. Stage records, with every attempt and the reasoning behind each upgrade idea, are in [REFERENCE_GAMEPLAY_RESEARCH.md](REFERENCE_GAMEPLAY_RESEARCH.md) §2; the text-only attempt log is [research/batch01_attempts.jsonl](research/batch01_attempts.jsonl).

**Decisions needed from the user** before the Design Gate are in §5.

## 1. Outcome

| Item | Result |
|---|---|
| Stages | **25 of 25 played and cleared** (5 levels × 5 stages). 19 of them in Phase 4.1, 6 in M1 |
| Skips | None. No rewarded "Skip" was used, no ad was used to pass a stage, and no stage needed the user's help |
| Assumptions | None in the records. The two open points from the first report were re-checked on the phone after the Research Gate (§1.2) and are now resolved |
| Tools | QaPlay (on-device key timing about 0.1 ms late, 60 fps timestamped capture, attempt log, position tracker, row profiles). Committed in `tools/android/` |
| Progress and ads | Played from the device's save; never reset. Ads were closed with their own X or skip button, or with Back where the ad had no close control (user's permission); nothing was bought or installed |

| Level | Theme (our reading) | Attempts | Deaths | D by stage (S1–S5) |
|---|---|---|---|---|
| L1 | The floor lies | 16 | 11 | D2, D3, D3, D3, D4 |
| L2 | The hazard reacts | 28 | 18 | D3, D5, D4, D3, D4 |
| L3 | The block has a mind | 17 | 12 | D3, D4, D5, D3, D5 |
| L4 | One object, five meanings (the trail) | 15 | 11 | D2, D3, D2, D4, D6 |
| L5 | The controls lie | 20 | 13 | D2, D3, D5, D4, D6 |
| **Total** | | **96** | **65** | |

Attempt counts are a tool's, not a skilled human's. The early M1 stages were played with jittery input, and the later stages benefited from measuring arcs before risking a run (L5 S4 was cleared with no deaths for that reason).

### 1.1 Reconciling the totals (96 attempts, 65 deaths, 25 clears)

Every stage was cleared exactly once in the counted attempts, so 25 of the 96 attempts are clears. That leaves 71 attempts and 65 deaths. The difference of 6 is not a mistake; it comes from two kinds of attempt:

| Kind | Count | Attempts |
|---|---|---|
| Attempts that ended without a death or a clear (input tests, probes, an aborted start) | **8** | L2 S2 ×2 (an input test; a start during the respawn, aborted), L2 S4 ×1 (a probe that stood still in the valley), L2 S5 ×2 (a probe that stood still, a probe that stopped short of the trigger), L3 S3 ×1 (a probe that stopped short), L5 S3 ×2 (probes while looking for the jump input) |
| Attempts with two deaths (the run continued through a respawn) | **2** | L3 S3 a1, L4 S5 a1 |

So: 25 clears + 8 attempts without an outcome + 63 attempts with at least one death = 96 attempts, and 63 + 2 extra deaths = 65 deaths. 96 − 65 − 25 = 6 = 8 − 2.

The committed log ([research/batch01_attempts.jsonl](research/batch01_attempts.jsonl)) has one entry per run. Runs continued from where the player stood (names with b, c, d…) belong to their attempt. One run, `l4s2_a2`, is such a continuation of `l4s2_a1` but was named without a suffix; it is counted as part of attempt 1, which is why the log shows four L4 S2 names and the record says 3 attempts. The L1 stages, L2 S1 and the first 8 attempts on L2 S2 come from M1 and are not in the log.

### 1.2 Re-checks after the Research Gate

Requested by the user on 2026-12-10. Played by replaying the completed levels from the map, with no progress reset. These runs are logged with stage names `RC-…` and are **not** added to the 96 / 65 totals. Getting back to the two stages also meant replaying the stages before them: L4 S1–S2 (cleared, 0 deaths) and L5 S1–S4 (cleared, 0 deaths).

| Stage | Question | Runs / deaths | Answer (observed) |
|---|---|---|---|
| L4 S3 | What does the raised pickup do? | 2 / 2 | A jump **from under** the raised pickup drops the whole floor between start and door. It fires when jump is pressed in that zone, before any touch; a jump far before it fires nothing. The hint is the trap. D1 → D2 |
| L5 S5 | Why did the direction sometimes not flip? | 1 attempt in 4 segments / 0 | The flips are **position triggers**, one a short way past each of shafts 1–3, each firing once per life whether the player walks or lands across it. None exists after shaft 4. A normal jump lands past the trigger, so it looked like "each jump flips"; the run that did not flip had landed a few pixels short of it |

Both answers have been written into the stage records in [REFERENCE_GAMEPLAY_RESEARCH.md](REFERENCE_GAMEPLAY_RESEARCH.md).

## 2. What the reference does well

1. **One idea per level, five framings.** Every level follows introduce → repeat → disguise → invert → combine, even when the idea itself changes completely between levels (floor, spikes, blocks, an object, the controls). This is the reference's main strength and it matches our five-role structure in [DIFFICULTY_SYSTEM.md](DIFFICULTY_SYSTEM.md).
2. **The theme widens level by level.** L1 changes the floor, L2 the hazards, L3 the solid world, L4 the meaning of an object, L5 the player's own controls. The player's distrust grows in scope, not only in difficulty.
3. **Triggers read the player.** Proximity (L1, L2), the jump itself (L2 S1, S2), commitment to a climb (L2 S4), leaving a shelter (L2 S5), progress through the room (L3 S3, L4 S5), and each press of a button (L5 S3).
4. **The trap becomes the tool.** The pusher block that becomes a step (L3 S3) or a lift (L3 S4), the pit that becomes a shelter (L2 S5), the jump button that clears the path by moving the spikes (L5 S3). These were the strongest "aha" moments of the batch.
5. **A second beat after the expected one.** L1 S2, L3 S5, L4 S2 (vanishing end), L5 S3 (a hidden fourth spike set). The player who solved the first trick dies to the second one, and learns it at once.
6. **Death is cheap.** Respawn is well under a second in every stage, so even 6 deaths on L5 S5 felt like play.

## 3. What we should do better

| Weakness seen | Where | Our rule for batch 1 |
|---|---|---|
| The first death is unavoidable and gives no tell | L2 S5, L4 S5, L5 S1, L5 S3, L5 S5 | Every first death must leave a cause that is readable on the retry (already the D2 rule in [DIFFICULTY_SYSTEM.md](DIFFICULTY_SYSTEM.md)); a change of rule is shown, not only felt |
| Hidden state with no cue | L5 S5 (direction flips with no indicator, and not always) | Rules are deterministic, and any state the player must track is visible (colour of the hero, swapped arrows) |
| Difficulty spikes of two tiers | L2 S2 (D3 → D5), L4 S5 (D4 → D6), L5 S3 (D3 → D5) | No jump of more than one tier between neighbouring stages (§0.3) |
| Frame-tight windows | L2 S2 (a pixel of takeoff), L3 S2 (about 60 ms), L4 S5 (final drop) | Validator windows per tier: never under the D-tier minimum |
| Breathers that teach nothing | L4 S3 | A breather still plants a lesson the next stage uses |
| Threats from behind with no warning | L3 S2, L3 S3, L3 S5 | Moving blocks shake or make a sound before they move |

## 4. Upgrade directions for our 25 stages

These are **directions**, not designs. Each upgrades one reference stage in the way §0.3 asks (a second beat, a verb or direction condition, a delay or chain, or a reversal of the previous lesson). The layout, spawn and door, route and trap chain will be our own and follow the anti-clone rules (§6 of the research document).

The table maps reference level *n* to our Level 00*n*, which is the recommendation in §5.2. The D column is the target on **our current curve** (§5.1, option A).

### Level 001 ← L1 "the floor lies" · D1–D2 · onboarding

| Our stage | Upgrades | Direction | D | Engine |
|---|---|---|---|---|
| s01 | L1 S1 (a tile drops just short of the door) | The first floor reaction is a harmless sink that shows "the floor reacts to you"; the real drop comes later on the same path, with a visible crack, so the first death cannot happen before the lesson | D1 | `nervous_floor`, look-ahead `collapsing_floor` |
| s02 | L1 S2 (the second drop sits on the landing spot) | The second drop targets the natural landing spot, but the player can see it marked before the jump; second beat: the safe landing is *shorter* than the habit from s01 | D1 | 2 × `collapsing_floor` |
| s03 | L1 S3 (a visible pit slides toward the player) | The pit moves to a fixed new place; the old spot becomes the only floor, and a short pause (`trigger_delay`) means a player who stops to watch learns the rule without dying | D2 | `shifting_gap` |
| s04 | L1 S4 (first drop, then a chase behind) | Inverts "stop and look": the floor falls behind, with one honest safe tile mid-run so the player chooses when to commit to the last stretch | D2 | `collapse_wave` |
| s05 | L1 S5 (chase plus a final drop) | Finale: a gentler chase, then the door hops once (`moving_exit`) as the second beat, so the level ends on a laugh, not a frame-tight jump | D2 | `collapse_wave`, `moving_exit` |

### Level 002 ← L2 "the hazard reacts" · D1–D2

| Our stage | Upgrades | Direction | D | Engine |
|---|---|---|---|---|
| s01 | L2 S1 (spikes slide to the landing point) | A spike row slides toward the landing only when the player jumps; a groove in the ground shows how far it can go, so the fix (land past the groove) is readable after one try | D1 | jump-reactive `sliding_hazard` |
| s02 | L2 S2 (same sprite, three rules) | Two identical rows, two rules: one advances, the second *retreats* (the inverse of the first); a roomy ceiling so the challenge is reading, not timing | D2 | `sliding_hazard` (approach; one with its offset pointing away from the player) |
| s03 | L2 S3 (two drops; the spikes follow your choice) | Two ways down; the wrong one gets a late escape (steer to a ledge while falling), so knowledge and reaction both count; the second beat is a choice of two exits, one of which closes | D2 | `sliding_hazard`, `fake_exit` or `moving_exit` |
| s04 | L2 S4 (spikes sprout behind as the player climbs) | The spike chase starts when the player commits to the climb; one step on the way forces a single short stop, which breaks the safe rhythm once | D2 | chained `hidden_spikes` (`fire_with` + `chain_delay`); a dedicated `spike_wave` if the chain gets long |
| s05 | L2 S5 (hide behind you, then race) | The shelter behind the start is telegraphed (something visibly survives in it); the race back offers two dips, and only one stays open | D2 | `sliding_hazard`, chained `hidden_spikes`, `zone_dir` return trigger |

### Level 003 ← L3 "the block has a mind" · D2

| Our stage | Upgrades | Direction | D | Engine |
|---|---|---|---|---|
| s01 | L3 S1 (a pillar rises and pushes back) | The pillar shakes before it rises; the safe retreat is not the obvious one (a ledge that only appears once the pusher moves) | D2 | **new: moving block** (rise / slide / sink, solid, can push) |
| s02 | L3 S2 (the pit grows; a block pushes from behind) | The pit grows at a visible speed, which is the cue; the pusher makes a sound; a wider takeoff window than the reference | D2 | new moving block + `shifting_gap` |
| s03 | L3 S3 (one block: push, charge, step) | Keep "the hazard becomes the tool"; the charge has a wind-up shake; the parked block is used twice (a step, then a shield) | D2 | new moving block (sequence of moves) |
| s04 | L3 S4 (ride the trap across a gap) | The ride is active: one obstacle to hop on the way, and a timed exit before the block passes under a ledge | D2 | new moving block (carries the player) |
| s05 | L3 S5 (a closing wall, a pillar on the landing) | The landing blocker is telegraphed one beat earlier (dust); the closing wall pushes a block into place as the bridge, so the threat is also the answer | D2 | new moving block × 2 |

### Level 004 ← L4 "one object, five meanings" · D2

The level's object is our own (for example a coin, a seed or a lantern; to be chosen in the Pencil design). Its meaning changes per stage, which is the reference's strongest framework.

| Our stage | Upgrades | Direction | D | Engine |
|---|---|---|---|---|
| s01 | L4 S1 (the trail is bait over a shaft) | The objects have a real value (an optional count shown on the map), so the lure is a genuine risk-reward choice | D1 | **new: pickup** (collectible with optional count); `collapsing_floor` |
| s02 | L4 S2 (the trail is an invisible bridge) | The bridge is marked by the objects and visibly decays object by object, so the player races the decay instead of guessing where the end is | D2 | **new: hidden platform** (solid, invisible, revealed on contact); `disappearing_platform` timing |
| s03 | L4 S3 (a raised object hints "jump here") | A breather that teaches: the obvious jump-hint is the trap and walking is safe; s04 then reverses that | D2 | pickup + `sliding_hazard` or `falling_block` |
| s04 | L4 S4 (invisible stones under the objects; the last one dodges) | Stones flash when stood on; the dodging last stone wobbles before it moves | D2 | hidden platform + a move-on-approach option |
| s05 | L4 S5 (the objects kill, then drift) | The change is shown (the objects change colour or shape in this stage); the drift is readable (trails or pulses); one tier lower than the reference finale | D2–D3 | pickup with a hazard mode and a drift path |

### Level 005 ← L5 "the controls lie" · D2–D3 · chest node

| Our stage | Upgrades | Direction | D | Engine |
|---|---|---|---|---|
| s01 | L5 S1 (reversed controls) | The rule is shown before it can kill: the first step is safe and reveals the reversal; the second step of the same stage is the test | D2 | **new: control rule** (per stage or per zone: reverse horizontal), with a visible cue on the hero and the touch buttons |
| s02 | L5 S2 (reversed, with a rhythm) | The rhythm has one late beat, so the player must read under the remapped controls, not just repeat | D2 | control rule + static spikes |
| s03 | L5 S3 (the jump moves the spikes) | Keep "a familiar verb with a new target", the best idea of the batch: the hazards twitch on every jump press from the first second, so the link is seen; the late extra set has a tell; no reversal at the same time | D3 | control rule: jump fires linked traps instead of jumping |
| s04 | L5 S4 (a fixed super jump, ceiling spikes) | The changed jump is needed in one place and dangerous in another, and the player chooses which jump goes where | D3 | control rule: jump strength; `falling_spikes` or static ceiling spikes |
| s05 | L5 S5 (hidden lines flip the direction) | The flip is deterministic and visible (the hero changes colour, the arrows swap), so the challenge is reaction, not guessing | D3 | control rule: toggle on landing or on a trigger line, with a visible state |

### Engine work implied by this mapping

| Need | Levels | Exists today? | Notes |
|---|---|---|---|
| Floor removal, moving pits, chase waves | 001 | Yes | `collapsing_floor`, `shifting_gap`, `collapse_wave` |
| Reactive and retreating spikes; spike chases | 002 | Mostly | `sliding_hazard`, chained `hidden_spikes`; a `spike_wave` helper is optional |
| **Moving solid block** (rise, slide, sink, push, carry) | 003 | No | New trap; physics interaction with the player (pushing, carrying) needs tests. Physics constants are not changed |
| **Pickup** and **hidden platform** | 004 | No | New objects; the pickup's count may touch the save (per-level data only) |
| **Control rules** (reverse, jump remap, jump strength, toggle) | 005 | No | New stage or zone rule in the player input layer, plus a visible cue; must not change physics constants |

Per §0 of the content plan, any missing mechanic is added to the trap engine **before** the Pencil design is approved.

## 5. Decisions for the user (Design Gate inputs)

### 5.1 The difficulty curve

The reference reaches D5 by L2 and D6 by L4 and L5. Our curve puts Level 001–004 at D1–D2 and Level 005 at D2–D3. Rule §0.3 asks for stages that are "more challenging than the reference" **and** fit our curve, and for batch 1 these conflict.

- **A. Keep our curve (recommended).** "More challenging" is delivered as more decisions and a second beat per stage, not tighter timing. The D tiers stay as in §4, and onboarding stays gentle.
- **B. Raise the curve** to follow the reference (roughly D2–D5 across Level 001–005). This changes [DIFFICULTY_SYSTEM.md](DIFFICULTY_SYSTEM.md) and the World 01 arc, and makes L006–L020 start higher.

### 5.2 Level themes

The draft content plan has L002 Drop Zone, L003 Spike Sense, L004 Moving Pits, L005 Chase Me. Those are all floor-and-spike ideas from the 7-stage pilot. The full research shows each reference level has its own family.

- **1:1 mapping (recommended, used in §4).** Level 00*n* upgrades reference L*n*: floor (001), reacting hazards (002), moving blocks (003), one object with changing meanings (004), control rules (005). It follows the research and gives each level a distinct idea. It needs three new engine features (moving block, pickup and hidden platform, control rules) before the Pencil boards.
- **Keep the draft themes**, using the research only for twists. Less engine work, but levels 002–005 would all be floor and spike variations, and the strongest ideas of the batch (L3, L4, L5) would be left out.

### 5.3 The Level 001 onboarding rule

The current rule says Level 001 must not introduce the mechanics that L002–L005 teach (look-ahead collapse, shifting gap, collapse wave). With the 1:1 mapping, floor removal belongs to Level 001 alone, so this rule would be relaxed: Level 001 *teaches* floor removal gently, and no later level repeats it as its theme.

### 5.4 Re-checks

Done; see §1.2.

## 6. Decisions taken (user, 2026-12-10)

- **Themes:** 1:1 mapping, replacing the draft themes: Level 001 The Floor Lies, 002 Reactive Hazards, 003 Moving Blocks, 004 One Object, Multiple Meanings, 005 Control Rules.
- **Curve (target ranges, not quotas):** 001 D1–D2, 002 D2–D3, 003 D2–D4, 004 D3–D4, 005 D3–D5. Difficulty comes from thinking, observation, memory, choice and reflex, never from very tight windows or randomness. At most one tier between neighbouring stages. This supersedes option A/B in §5.1; the D column in §4 is replaced by the D ratings on the Pencil boards.
- **Level 001** may teach floor tricks through natural onboarding (§5.3 accepted).
- **Engine foundation** approved before the Pencil design: moving solid block (rise, slide, sink, push, carry, crush, sequence), pickup and hidden platform, control rules (reverse horizontal, jump remap, jump strength, toggle on landing), and other support features where a design proves the need. Shared engine and test fixtures only; no global player physics change; pickups without currency.
