# Reference Gameplay Research

Phase 4.0 (M1) pilot, and the per-batch research strategy from Phase 4.1 onward (§0).

The reference is the published mobile game *Level Devil* (package `com.unept.leveldevil`, v1.5.1), played on the QA phone (OPPO CPH1933, Android 11).

This document records **game-design patterns**: what a trap does, when it fires, and what it teaches.

It deliberately does **not** record:
- stage layouts, tile coordinates or measured positions from the reference;
- artwork, audio, characters or level data.

Every stage we build must be an original layout that uses our own trap engine (see [TRAP_CATALOG.md](TRAP_CATALOG.md)). Rule 4 below is the guard against cloning.

## 0. Research strategy from Phase 4.1 (decided by the user, 2026-12-10)

Phase 4.0 researched a few stages and then planned the whole world from them. That approach is **replaced**. From Phase 4.1, content is produced in **batches of 5 levels**, and every batch starts with full research of the matching reference levels.

### 0.1 Batch workflow

| Step | Work | Gate |
|---|---|---|
| 1 Research | Play **every** stage of the matching 5 reference levels on the phone. If each level has 5 stages, that is 25 stages. Record the real stage count if it differs | Every stage cleared, or escalated to the user (§0.4). No stage skipped, no gameplay assumed |
| 2 Analysis | Per stage: gameplay, trap mechanics, how it is beaten, difficulty, surprise (template §0.2) | Analysis table complete for all stages of the batch |
| 3 Upgrade proposal | For each reference stage, an upgraded design idea for our game (§0.3) | — |
| 4 Pencil design | 25 new stage boards (initial state, triggered state, trap sequence, intended route, difficulty, notes), from the board 36 templates | **User approval required** |
| 5 Godot | Build the approved stages only (schema v2 data, templates, traps) | Starts only after step 4 is approved |
| 6 QA | `validate_levels` 0 errors, solution bot, test suites, device playtest on the phone | All green; playtest notes recorded |
| 7 Polish | Fixes from QA, docs, commit and push | — |
| 8 Next batch | Same workflow for the next 5 levels | — |

Batches: Phase 4.1 = reference L1–L5 → our Level 001–005; Phase 4.2 = L6–L10 → 006–010; Phase 4.3 = L11–L15 → 011–015; Phase 4.4 = L16–L20 → 016–020. Later worlds follow the same pattern.

### 0.2 Per-stage research record

Every reference stage gets one row with these fields. Positions are described in words (for example "one tile before the door"), never as measured coordinates.

| Field | Content |
|---|---|
| Stage | Reference level and stage (e.g. L3 S2) |
| Goal and conceptual layout | What the player must do; the room in words |
| Traps (observed) | What happens, in order |
| Trigger and timing | What fires each trap (proximity, jump, landing, direction, time), and roughly when; *inferred* rules marked as such |
| Solution (observed) | The route and timing that cleared it |
| Attempts / deaths | Real counts from the session |
| Difficulty | Our D1–D7 estimate |
| Surprise | What the first attempt gets wrong and why it feels fair or unfair |
| Evidence | Contact-sheet file names in the session folder (not committed if they show reference art) |

### 0.3 Upgrade rules (for steps 3–4)

- Each of our stages must be **more creative, more surprising and more challenging** than its reference stage, while still fitting the difficulty curve in [DIFFICULTY_SYSTEM.md](DIFFICULTY_SYSTEM.md) (no jump of more than one tier between neighbouring stages; onboarding stays gentle).
- The reference contributes **mechanics and lessons only**. Our stage has its own layout, solution and trap chain. Typical upgrades:
  - a second beat after the expected one;
  - a verb condition (`zone_require`) or direction rule;
  - a delay or chain the reference does not use;
  - a reversal of the lesson the previous stage taught.
- **Never copied:** layout, coordinates, artwork, audio, characters or level data. The anti-clone rules in §6 apply to every stage, and the validator's similarity check runs across our own stages.

### 0.4 When control or observation is hard

- **Improve the tools first**, before giving up on a stage. Planned improvements over the M1 tooling:
  - run the whole key script **on the device** (one shell process with on-device timing) instead of timing each step through adb, to cut the ±50 ms jitter;
  - timestamp every captured frame, and capture at a reduced size so the rate rises above 4 fps;
  - keep a per-attempt log (script, outcome, frame sheet) so timing can be tuned from evidence;
  - fine timing steps (for example 10 ms) and scripted retries for frame-tight jumps.
- **No skipping, no assuming.** A stage that has not been played is recorded as "not yet researched", never described from guesswork.
- **Ask the user for help.** If a stage still cannot be cleared with the improved tools, the user is told which stage it is, what was tried and how many attempts it took, so that they can play it by hand. Their observations are recorded as "played by the user".
- The rules from M1 stay in force: no root, no APK extraction, no progress reset, ads closed with their own close button, nothing bought, and no rewarded skip.

### 0.5 Batch 1 status (reference L1–L5, before Phase 4.1)

| Reference level | Stages researched | Status |
|---|---|---|
| L1 | S1–S5 | Cleared in M1 (§2) |
| L2 | S1 cleared; S2 attempted (8 deaths); S3–S5 not played | Incomplete |
| L3–L5 | none | Not yet researched |

So batch 1 still needs **19 stages**: L2 S2–S5 and all of L3–L5 (assuming 5 stages per level). Phase 4.1 starts with the tooling improvements in §0.4, then this research.

## 1. Method

| Item | How |
|---|---|
| Device | OPPO CPH1933 over ADB, serial-attached; no root, no emulator, no APK extraction |
| Input | A virtual USB keyboard created through `/dev/uhid` ([tools/android/hid_keys.py](../tools/android/hid_keys.py)). The reference accepts arrow keys and space, so run and jump can be held **at the same time**, as a player does with two thumbs. `adb shell input tap` cannot do simultaneous presses, and SELinux blocks writing to `/dev/input/event*` from the shell user. |
| Observation | A raw `screencap` loop on the device (≈ 4 frames/s, 236 ms/frame; the phone has no `screenrecord`) is pulled and tiled into contact sheets. Each attempt is a short key script played while frames are captured. |
| Progress | Played from the device's existing save. Progress was never reset. The terms dialog was accepted with the user's explicit permission. Ads were closed with their own close button after the countdown. Purchase pop-ups were closed with **X**. Nothing was bought, and no rewarded "skip" ad was used. |
| Honesty rule | Every stage below was **actually played**. Attempt counts are real. "Observed" means seen in captured frames. "Inferred" means my reading of the rule behind what was seen. |

### Limits of the method

- **Input timing jitter.** Key timing goes through `sleep` in an adb shell, which gives roughly ±50 ms of jitter. Real thumbs would do better on frame-tight jumps, so the attempt counts are **higher than a skilled human's**, especially on L2 S2.
- **Coarse capture.** 4 fps is enough to see what a trap does, but not its exact timing in frames. Durations below are estimates.
- **Scope reached in M1: 7 stages cleared, 1 stage attempted (8 deaths, not cleared).** *(Superseded: from Phase 4.1, stopping early is not allowed; see §0.4.)* The spec asked for at least 20 stages "if device and progress conditions allow". Progress stalled on L2 S2, and continuing would have cost several more hours of jittery input. I stopped there and moved on to the engine work instead of pretending to have covered more. The patterns below are already enough to drive the World 01 trap set. A further session can extend the table; the tooling is committed.

## 2. Per-stage analysis

Legend:
- **Attempts**: total tries, including the clearing one.
- **D**: our difficulty estimate (D1–D7, see [DIFFICULTY_SYSTEM.md](DIFFICULTY_SYSTEM.md)).
- **Library #**: the closest entry in [TRAP_LIBRARY.md](TRAP_LIBRARY.md).

### Level 1 — "the floor lies"

| Stage | Goal | Conceptual layout | Trap (observed) | Trigger and timing (observed / *inferred*) | Attempts | D |
|---|---|---|---|---|---|---|
| L1 S1 | Walk to the door | One flat corridor, door at the far end, nothing visible | One floor tile just short of the door drops away, leaving a one-tile shaft | Fires when the player is about one tile from it. An early jump lands **before** the tile, and it still opens after the landing. *Proximity trigger on the grounded player, not a fixed pit.* | 4 (3 deaths) | D2 |
| L1 S2 | Same | Same-looking corridor | The S1 drop happens again further out; after you jump it, a **second** tile in front of the door drops as you land | Each tile has its own proximity zone. The second zone sits exactly on the natural landing spot. | 4 (3 deaths) | D3 |
| L1 S3 | Same | Smaller room with an honest, **visible** two-tile pit before the door | The pit **slides back toward the player** by about 2.5 tiles. The old pit area becomes floor. | Fires when the player comes within about 2 tiles; the slide takes a fraction of a second. Standing still mid-room triggers nothing. *The end position is fixed (it does not track the player), so the trick is learnable.* | 4 (3 deaths) | D3 |
| L1 S4 | Same | Tall empty room | First step: the tile right in front of spawn drops. If you jump it, the floor then **collapses behind you in a wave** chasing toward the door. | The first drop fires on movement or proximity. The wave starts once the player is past it and advances slightly slower than full run speed. | 2 (1 death) | D3 |
| L1 S5 | Same | Wide room | The S4 chase wave **plus** a one-tile drop just before the door | The wave forces you to keep holding run; the last drop forces a timed jump while doing so | 2 (1 death) | D4 |

**Level 1 summary (observed):** 16 attempts, 11 deaths.

The whole level uses **one mechanic, floor removal**, in five framings:
1. ahead of you;
2. twice in a row;
3. a visible pit that moves;
4. behind you as a chase;
5. both combined.

S1–S3 teach "stop and look". S4 deliberately punishes that lesson ("keep moving"), and S5 asks for both at once.

### Level 2 — "the hazard reacts" (partial)

| Stage | Goal | Conceptual layout | Trap (observed) | Trigger and timing | Attempts | D |
|---|---|---|---|---|---|---|
| L2 S1 | Reach a door that is now on the **left** | Spawn on an upper ledge; drop into a lower corridor and walk back left past two small visible spike sets | Set 1 is static. Set 2 **slides about one tile toward the landing point while the player is in the air**. | Jump-reactive: fires on the jump, aims at the projected landing. Counter: a longer run-up and holding direction longer, so you land past where it ends up. | 3 (2 deaths) | D3 |
| L2 S2 | Door on the right | Low corridor, only 3 tiles high, so jumps are short. Three identical spike sets. | **Same sprite, three rules.** Set 1 is static. Set 2 **creeps toward the approaching player** (≈1 tile, also while airborne). Set 3 **slides toward the landing point in the travel direction**. | Set 2 is approach-reactive within about 1.7 tiles. Set 3 is jump-reactive. The low ceiling removes the "jump high and early" escape. | 8 (8 deaths), **not cleared** | D5 |

L2 S2 deaths, by cause:
- set 1: 2 (took off too early under the low ceiling);
- set 2: 5 (walked into the creep 3 times, landed on it twice);
- set 3: 1.

The best run passed sets 1 and 2 with a delayed second takeoff, then died on set 3's slide.

### Meta observations (observed)

- **HUD.** Five squares show stage progress in the level. There are pause and restart buttons and three large touch buttons (left, right, jump). Death shows "TAP TO RETRY" with a near-instant respawn (well under a second), and the stage fully resets.
- **Rewarded skip.** After about five deaths on the same stage, a rewarded "Skip ▶" button appears.
- **Ads and offers.** An interstitial ad (about a 5 s countdown) appeared after a stage clear. After clearing Level 1, an "Ad-free" purchase offer appeared, then a "Rate us" prompt.
- **Map.** A single island with numbered doors linked by paths, a large boss door, and a locked side island.
- **Transitions.** Short full-screen wipes between levels.

## 3. Patterns worth adopting (inferred)

1. **One mechanic per level, five framings.** Level 1 teaches floor removal like a lesson plan: introduce, repeat, disguise, invert, combine. This maps directly onto our 5-stage structure in [DIFFICULTY_SYSTEM.md](DIFFICULTY_SYSTEM.md).
2. **Proximity, not contact.** Most traps fire when the player is *near*, before any contact. This is what makes early jumps fail. Our Level 001 traps are mostly contact or stand-on triggers, so we need zone offsets and look-ahead zones.
3. **Hazards that relocate.** A pit or spike set that moves a fixed distance when triggered is readable once seen, and it punishes the "natural" timing. The end state must be **fixed**, not tracking, so a learned answer always works.
4. **Same sprite, different rule.** Identical-looking hazards with different behaviours create surprise without new art. To stay fair, give at most **one** behaviour change per screen in early worlds, and never make two identical-looking hazards behave randomly.
5. **Reacting to player verbs.** Approach-reactive (fires on getting near), jump-reactive (fires on the jump, aims at the landing) and return-triggered all reward reading the player's intent. They are cheap in data: a trigger kind plus a target offset.
6. **Inversion of the last lesson.** After teaching caution, punish hesitation with a chase. It is effective, but keep it to once per level.
7. **The environment constrains the answer.** A low ceiling shortens jumps, so the standard escape fails. This is a layout-level tool and needs no new trap.
8. **Fast respawn.** A death costs under a second, so retrying stays fun even at 8+ deaths. Our Stage death and respawn sequence is already in that range; keep it there.

## 4. Things to avoid or improve (inferred)

- **Timing windows tighter than about 100 ms** on touch buttons are frustrating. On L2 S2, a pixel or two of takeoff position decided between "land on the slid spike" and "clear". Our validator should flag any solution whose input window is shorter than 6 frames (see [GAMEPLAY_VALIDATION_GUIDE.md](GAMEPLAY_VALIDATION_GUIDE.md)).
- **Monetisation interruptions** (ad after a stage, purchase offer and rating prompt after the first level) break the flow right at the moment of satisfaction. Out of scope for Phase 4.0; noted for the monetisation phase.
- **The "skip" crutch** shows the designers expect walls. We prefer to tune walls away with validator data: deaths per stage from bot runs and timing windows.

## 5. What this changes in our engine (feeds M2)

| Need seen in research | Engine response (Phase 4.0) |
|---|---|
| Floor that drops when the player is *near* (look-ahead) | `DropTile` with a configurable trigger zone offset and size, independent of the tile's own rect |
| Pit or spikes that relocate a fixed distance on trigger | `SlidingHazard` / `SlidingPit`: moves to a fixed target offset over a duration, with an `approach` or `jump` trigger mode |
| Floor collapsing in a wave behind the player | `CollapseWave`: sequential tile drops, configurable per-tile interval, started by a zone |
| Chains (the second drop arms after the first) | `TrapEvents` coordination: a trap emits `fired`, others can `arm_on` it, all data-driven |
| Same sprite, different rule | Behaviour is data (TrapDef params); visuals are shared |

## 6. Rules for our own levels (anti-clone)

1. **Do not reproduce any reference stage's layout.** Change at least two of: room shape, spawn and door positions, number and order of traps, direction of travel, and environmental constraints.
2. **Our traps carry our own names and tuning**, from [TRAP_CATALOG.md](TRAP_CATALOG.md).
3. **Use only our own art direction:** Nib, flat pixel UI, the Phase 3 brand.
4. **Every level in the content plan states its own teaching goal.** It is a design brief, not "like reference L1".
