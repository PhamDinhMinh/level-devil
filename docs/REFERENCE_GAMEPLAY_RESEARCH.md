# Reference Gameplay Research

Phase 4.0 (M1) pilot, and the per-batch research strategy from Phase 4.1 onward (§0).

The reference is the published mobile game *Level Devil* (package `com.unept.leveldevil`, v1.5.1), played on the QA phone (OPPO CPH1933, Android 11).

This document records **game-design patterns**: what a trap does, when it fires, and what it teaches.

It deliberately does **not** record:
- stage layouts, tile coordinates or measured positions from the reference;
- artwork, audio, characters or level data.

Every stage we build is an original layout, built with our own trap engine (see [TRAP_CATALOG.md](TRAP_CATALOG.md)), that **retains all of the reference stage's trap logic** and adds to it ([GAMEPLAY_DESIGN_RULES.md](GAMEPLAY_DESIGN_RULES.md), §6 below).

## 0. Research strategy from Phase 4.1 (decided by the user, 2026-12-10)

Phase 4.0 researched a few stages and then planned the whole world from them. That approach is **replaced**. From Phase 4.1, content is produced in **batches of 5 levels**, and every batch starts with full research of the matching reference levels.

### 0.1 Batch workflow

| Step | Work | Gate |
|---|---|---|
| 1 Research | Play **every** stage of the matching 5 reference levels on the phone. If each level has 5 stages, that is 25 stages. Record the real stage count if it differs | Every stage cleared, or escalated to the user (§0.4). No stage skipped, no gameplay assumed |
| 2 Analysis | Per stage: gameplay, trap mechanics, how it is beaten, difficulty, surprise (template §0.2) | Analysis table complete for all stages of the batch |
| 3 Trap mapping | For each reference stage, the full trap inventory (R-IDs) mapped as RETAINED, plus ADDED traps (§0.3, [stage mapping template](templates/STAGE_TRAP_MAPPING_TEMPLATE.md)) | Research Gate ([checklist](templates/GATE_CHECKLISTS.md)): every trap recorded, UNKNOWN items listed |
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

### 0.3 Upgrade rules (for steps 3–4): Reference-first, Additive Difficulty Upgrade

**Replaced on 2026-12-15.** The old rule ("the reference contributes mechanics and lessons only; our stage has its own solution and trap chain", with a one-tier curve limit) is void. The mandatory rules for Level 006–200 are in [GAMEPLAY_DESIGN_RULES.md](GAMEPLAY_DESIGN_RULES.md):

- Reference Level N / Stage k is our Level N / Stage k. Themes are not changed.
- **Retain 100 %** of the stage's researched trap logic:
  - type, number and order;
  - trigger, behaviour after the trigger, direction and relative speed;
  - equivalent timing and reaction time;
  - deception, interactions, special controls and the challenge sequence.
- **Then add** traps and difficulty. Never remove, reduce, simplify, slow down or reorder so that the surprise is lost; never add safe spots, shortcuts or hints.
- **Research completeness.** A stage's record must list **every** trap with its trigger, behaviour, timing and order, even when the stage was cleared fast. What is not understood is marked UNKNOWN and verified before the Design Gate. It is never filled in by guessing.
- **Never copied:** layout, coordinates, artwork, audio, characters or level data (§6).

### 0.4 When control or observation is hard

- **Improve the tools first**, before giving up on a stage. Planned improvements over the M1 tooling:
  - run the whole key script **on the device** (one shell process with on-device timing) instead of timing each step through adb, to cut the ±50 ms jitter;
  - timestamp every captured frame, and capture at a reduced size so the rate rises above 4 fps;
  - keep a per-attempt log (script, outcome, frame sheet) so timing can be tuned from evidence;
  - fine timing steps (for example 10 ms) and scripted retries for frame-tight jumps.
- **No skipping, no assuming.** A stage that has not been played is recorded as "not yet researched", never described from guesswork.
- **After 10 failed tries on a stage**, stop automated attempts and ask the user to play (rule set 2026-12-11). Record passively with no injected input. Credit their clear when there is enough evidence to analyse it. Keep any replay separate.
- **Ask the user for help.** If a stage still cannot be cleared with the improved tools, the user is told which stage it is, what was tried and how many attempts it took, so that they can play it by hand. Their observations are recorded as "played by the user".
- The rules from M1 stay in force: no root, no APK extraction, no progress reset, ads closed with their own close button, nothing bought, and no rewarded skip.

### 0.5 Batch 1 status (reference L1–L5)

| Reference level | Stages researched | Status |
|---|---|---|
| L1 | S1–S5 | Cleared in M1 (§2) |
| L2 | S1 (M1); S2–S5 cleared in Phase 4.1 | Complete |
| L3 | S1–S5 cleared in Phase 4.1 | Complete |
| L4 | S1–S5 cleared in Phase 4.1 | Complete |
| L5 | S1–S5 cleared in Phase 4.1 | Complete |

All **25 stages** of batch 1 have been played and cleared (every reference level has 5 stages). The 19 stages that were missing before Phase 4.1 (L2 S2–S5 and all of L3–L5) were cleared with the QaPlay tooling in §1. No stage was skipped, no ad was used to skip, and no stage needed the user's help. The Research Gate summary and the upgrade directions for our 25 stages are in [BATCH_01_RESEARCH_REPORT.md](BATCH_01_RESEARCH_REPORT.md).

### 0.6 Batch 2 status (reference L6–L10)

As of 2026-12-13 all **25/25** stages have a documented clear and analysis. Evidence credit goes to Claude for L6–L8, L9 S1 and L10 S1 (17), and the user for L9 S2–S5 and L10 S2–S5 (8). L6 S3 was cleared on replay after an unexplained advance. L9 S5 and L10 S1 rely on recorded replays. [Research Gate report](BATCH_02_RESEARCH_REPORT.md) §§1, 4–7 covers the audit, analysis, proposals and seven pending decisions. M2 awaits approval.

### 0.7 Batch 4 status (reference L16–L20)

As of 2026-12-18 all **25/25** stages have a genuine clear (Nib enters the door) and measured notes. Claude played and cleared L16–L19 (20 stages) by driving the bot itself (owner's instruction); the owner played L20 (5 stages) while Claude recorded passively. No Skip Stage, rewarded ad or purchase. Reference L16 is the last door of Part 1; L17–L20 are doors 1–4 of the Part 2 map. Notes: `research/batch04_l16…l20_measured.md`; [Research Gate report](BATCH_04_RESEARCH_REPORT.md) (inventory, engine gaps, additive proposal, UNKNOWN, decisions).

### 0.8 Batch 5 status (reference L21–L25)

As of 2026-12-19 (evening) **1/25** stages cleared: L21 S1 (Claude, 17 attempts, 6 deaths). L21 S2 is in progress
(10 attempts, not cleared); L21 S3–S5 and L22–L25 are **not yet researched**. Reference app v1.6.0 (was 1.5.1).
Reference L21 is door 5 of the Part 2 map. Notes: `research/batch05_l21_measured.md`; status and next steps:
[BATCH_05_RESEARCH_REPORT.md](BATCH_05_RESEARCH_REPORT.md). No Skip, rewarded ad or purchase.

## 1. Method

| Item | How |
|---|---|
| Device | OPPO CPH1933 over ADB, serial-attached; no root, no emulator, no APK extraction |
| Input | A virtual USB keyboard created through `/dev/uhid` ([tools/android/hid_keys.py](../tools/android/hid_keys.py)). The reference accepts arrow keys and space, so run and jump can be held **at the same time**, as a player does with two thumbs. `adb shell input tap` cannot do simultaneous presses, and SELinux blocks writing to `/dev/input/event*` from the shell user. |
| Observation | A raw `screencap` loop on the device (≈ 4 frames/s, 236 ms/frame; the phone has no `screenrecord`) is pulled and tiled into contact sheets. Each attempt is a short key script played while frames are captured. |
| Progress | Played from the device's existing save. Progress was never reset. The terms dialog was accepted with the user's explicit permission. Ads were closed with their own close button after the countdown. Purchase pop-ups were closed with **X**. Nothing was bought, and no rewarded "skip" ad was used. |
| Honesty rule | Every stage below was **actually played**. Batch 2 distinguishes scripts, recorded deaths and estimates (§0.6). "Observed" means seen in captured frames. "Inferred" means my reading of the rule behind what was seen. |

### Phase 4.1 tooling (QaPlay)

From Phase 4.1 the M1 tools are replaced by **QaPlay** ([tools/android/qaplay/](../tools/android/qaplay/) and [tools/android/qaplay.py](../tools/android/qaplay.py)). It is reusable for every later batch and for our own game.

- **On-device player.** A small Java program runs as the shell user via `app_process`. It injects key DOWN and UP events separately, so run and jump can be held together. Steps are scheduled on absolute monotonic time with a final spin. Measured lateness is typically about 0.1 ms and at most a few ms, against ±50 ms with the M1 adb timing.
- **Capture.** A hidden virtual display mirrors the screen into an image reader at about 60 frames/s, at reduced scale (M1: about 4 frames/s). Every frame carries a monotonic timestamp on the same clock as the key log, so a death can be placed against the exact input.
- **Attempt log.** Each run records its key script, timings, frames and a contact sheet. `note` adds the result (cleared, died, partial or aborted), the death count and the cause to an `attempts.jsonl` log. `track` prints the player's position over time. `sheet` makes zoomed contact sheets of any time window.
- **Clean starts.** `--ready` waits until the player has respawned and stands still in a given box. `--retry-tap` taps through the retry screen. A reset can still overlap input when the guard is absent (Batch 2 L10 S1).
- **Build.** `tools/android/qaplay/build.sh` (javac plus d8 from the Android SDK). The jar is pushed to the phone automatically.

Captures of the reference game stay in the session folder and are never committed. The text-only attempt log for batch 1 (key scripts, timing, result, cause; no images) is committed as [research/batch01_attempts.jsonl](research/batch01_attempts.jsonl). The M1 tool `hid_keys.py` stays in the repository but is superseded.

### Phase 4.2 passive capture

Use a wait-only QaPlay script during user play. Disable retry taps and send no keys. Frames arrive on screen changes, so verify coverage before attributing a result. Count visible retries separately from estimates and recording gaps. Automated retry taps require both the foreground game and visible retry caption. Frames are stored compressed outside Git.

The [Batch 2 log](research/batch02_attempts.jsonl) mixes scripts, probes, continuations and summaries. Use stage IDs and the counting rules in the report §1.2. A script can span several lives. A missing count remains unknown.

### Limits of the original Phase 4.0 method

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

#### Level 2 — Phase 4.1 records (QaPlay tool, 60 fps, on-device timing)

Each record uses the fields the user asked for in Phase 4.1. **Our upgrade** is a direction for the Design Gate, not a design: no layout, coordinates or data are taken from the reference. An **attempt** is one run from the stage start; a run continued from where the previous one stopped (the player still alive) counts as part of that attempt.

**L2 S2 — "three spikes, three rules"** (continued from M1; cleared)
- **Mechanic / trap type:** reactive spike sets in a low corridor (3 tiles high, so the jump arc is short).
- **Trigger (observed, correcting M1):**
  - Set 1 is *not* static. It slides about one tile toward the player when the walking player almost touches it. A takeoff well before it means it never fires.
  - Set 2 slides one tile toward the player when the player is about a tile away, also while airborne. Taking off inside its range makes it slide *under* the jump.
  - Set 3 creeps away from the approaching player, up to about one tile. It also slides toward the landing spot once the player passes over it. A jump taken while it creeps lands past its limit.
- **Surprise:** three identical sprites, each moving differently. A takeoff that beats one set feeds the next set's rule.
- **Solution:** three jumps with three different takeoff distances (early, inside set 2's range, late).
- **Attempts / deaths:** M1 had 8 attempts and 8 deaths. Phase 4.1 added 7 attempts: 1 partial (an input test), 1 aborted (started during respawn), 4 deaths, and the clear on the 7th. Total 15 attempts, 12 deaths. **D5.**
- **Strengths:** the strongest reading lesson so far ("the same sprite is not the same rule"). Every death shows the trap's motion, so the rule can be learned.
- **Weaknesses:** a low ceiling plus pixel-exact takeoffs makes it tight early in the game. Set 1's trigger is so close that a human rarely sees it fire, so the lesson is mostly invisible. Big difficulty jump from L2 S1.
- **Our upgrade:** keep "same look, different rule", but make each rule readable after one death, and give the third hazard a rule that inverts the first one (it retreats instead of advancing). Use a ceiling height that leaves a few frames of slack. Place it at D4, not D5, within our curve.

**L2 S3 — "the spikes follow your choice"** (cleared)
- **Mechanic / trap type:** choice of two drops, sliding floor spikes, then a crawling spike set.
- **Trigger (observed):**
  - Dropping down the left shaft makes the floor spikes slide about two tiles under the falling player, roughly mid-fall.
  - Dropping down the right shaft gives a safe landing. Then a new spike set rises near the door and crawls toward the player at a steady pace while the player is under a one-tile ceiling.
- **Surprise:** a double bluff. The visible spikes under the right shaft say "go left"; left is the trap. Right is safe, then a timed crawler punishes stopping where you can't jump.
- **Solution:** drop right, already holding run before landing, reach the taller door room and jump the crawler. The door catches the player mid-air.
- **Attempts / deaths:** 3 attempts, 2 deaths. **D4.**
- **Strengths:** a real choice with a readable bluff. The second beat changes the verb (from choosing to hurrying). Short.
- **Weaknesses:** the left-shaft death is unavoidable on a blind first try (spikes move under a falling player with no counterplay), so it is a pure gotcha. The crawler is only dangerous because of the one-tile ceiling.
- **Our upgrade:** keep the bluff but give the "wrong" choice a late escape (for example a wall the player can steer to while falling), so knowledge *and* reaction both count. Make the second beat a choice too (two exits, one of which closes).

**L2 S4 — "the valley fills behind you"** (cleared)
- **Mechanic / trap type:** a chase. Spikes sprout surface by surface as a wave across the whole room.
- **Layout (in words):** a symmetric stepped valley between two ledges; the door stands on the far ledge.
- **Trigger (observed / *inferred*):**
  - Nothing happens on the way down. Standing on the valley floor for more than 3 s fired nothing.
  - The wave began when the player reached the first step of the climb out. *Inferred: a position trigger, not a timer.*
  - It starts at the far side of the start ledge and spreads step by step down, across the floor and up after the player, slower than a steady climb.
- **Surprise:** the easy descent is the bait. The danger arrives from behind and from the ground itself, with no enemy to look at.
- **Solution:** climb with continuous jumps and no pause. About 4.4 s from start to door.
- **Attempts / deaths:** 3 attempts (1 probe, 1 death on the last step when the script stopped jumping, 1 clear), 1 death. **D3.**
- **Strengths:** a clear telegraph (spikes visibly sprouting), a fair chase, and a natural rhythm (one jump per step).
- **Weaknesses:** once you know it there is little pressure (the wave is slow), and the descent half of the stage adds nothing. Lower tension than S2 and S3, so the curve dips.
- **Our upgrade:** a two-way chase. The wave starts when the player commits to the climb, and something on the climb also forces a short stop (a step that drops a tile or a moving block), so the safe rhythm is broken once. Or the wave starts on the way *down*, so the descent stops being dead time.

**L2 S5 — "hide behind you, then race"** (cleared)
- **Mechanic / trap type:** a sliding spike strip in a corridor too low to jump, then a spreading spike chase.
- **Layout (in words):** one long, low corridor. The door is at the far end in a slightly taller nook. The player starts at the other end, beside a one-tile pit that looks like harmless decoration.
- **Trigger (observed / *inferred*):**
  - Standing still fires nothing. Walking toward the door also fires nothing until the player passes roughly the first third of the corridor.
  - Then a spike strip appears beside the door and slides toward the player along the floor, faster than walking. In a corridor this low it can't be jumped.
  - The strip sinks away at the pit's edge. A player standing in the pit is below floor level and survives.
  - After the player climbs out and heads for the door, a second wave of spikes spreads across the floor from the pit side, chasing the player to the door. *Inferred: it is triggered by leaving the pit.*
- **Surprise:** the danger comes from the goal itself, and the only shelter is behind the player, in the thing that looked like part of the scenery. Survival means walking *away* from the door first.
- **Solution:** step toward the door just far enough to launch the strip, turn back and drop into the pit, let the strip pass, then jump out and run for the door without stopping.
- **Attempts / deaths:** 4 attempts (1 death; 2 probes, standing still and stopping short of the trigger; 1 shelter run continued into the clear), 1 death. **D4.**
- **Strengths:** a real "aha". The scenery is the solution, and the order of actions inverts the goal direction. The second wave stops the player from relaxing after the aha.
- **Weaknesses:**
  - The first death is unavoidable and gives only a faint hint (the pit is visible, but nothing suggests it is a shelter).
  - The second wave is barely a threat at normal running speed.
- **Our upgrade:**
  - Keep "the shelter is behind you", but telegraph it: something visibly survives in the dip before the first death.
  - Make the second beat demand one decision on the way back, for example a choice between two dips where only one stays open, instead of a straight run.

**Level 2 summary (observed):** 28 attempts, 18 deaths across S1–S5. By stage (attempts / deaths):

| Stage | Attempts | Deaths |
|---|---|---|
| S1 | 3 | 2 |
| S2 | 15 | 12 |
| S3 | 3 | 2 |
| S4 | 3 | 1 |
| S5 | 4 | 1 |

Level 1 removed floor. Level 2's theme is **hazards that move toward or with the player**:
- spikes slide, creep and retreat (S1, S2);
- spikes follow the player's choice (S3);
- spikes sprout as a chase across the room (S4, S5).

The S2 → S3 → S4 → S5 order alternates two lessons: "read each hazard" (S2, S3) and "don't hesitate" (S4). S5 combines them with a direction reversal: the shelter is behind the player.

Curve observation: S2 is the hardest stage of the level by far (D5, between a D3 and a D4). We should smooth that spike in our curve.

### Level 3 — "the block has a mind" (Phase 4.1 records)

New palette. Every stage uses the same room family and one new object: a **solid block that rises out of the floor or wall and moves**. It changes role across the level: blocker, pusher, step, lift, wall, landing-spot blocker.

**L3 S1 — "the pillar that pushes back"** (cleared)
- **Mechanic / trap type:** a pillar rises from the floor and becomes a pusher.
- **Layout (in words):** wide room, one 1-tile shaft mid-floor, door on the far side. The shaft is the only visible hazard.
- **Trigger (observed):**
  - As the player lands after jumping the shaft, a pillar rises about one tile ahead: two tiles tall in about 0.2 s, too tall to jump.
  - About a second later it slides back toward the shaft, pushing the player in.
  - It then sinks into the floor at the shaft's edge and does not return.
- **Surprise:** the honest hazard is cleared, and the floor beyond it attacks.
- **Solution:** after landing, jump straight back over the shaft and wait for the pillar to slide and sink, then cross again.
- **Attempts / deaths:** 2 attempts, 1 death. **D3.**
- **Strengths:** teaches "retreat to advance" in one clean beat; the pillar's motion is readable.
- **Weaknesses:** the reaction window after landing is short, so the first death is near-certain. Once seen, it is trivial.
- **Our upgrade:** keep the retreat, but make the safe spot to retreat to non-obvious (for example a ledge that only appears once the pusher starts moving), so the second try still needs thought.

**L3 S2 — "the floor opens and the wall follows"** (cleared)
- **Mechanic / trap type:** a pit opens ahead plus a block that rises behind and pushes.
- **Layout (in words):** the same room as S1 with the shaft gone: a flat floor, seemingly a reward.
- **Trigger (observed):**
  - When the player reaches about two-thirds of the way to the door, a pit opens one tile ahead and grows to two tiles within about 0.15 s.
  - At the same moment a block rises behind the player (where S1's shaft was) and later slides toward the pit, pushing anyone who waits at the edge.
- **Surprise:** after S1, the flat floor looks safe. The pit's growth makes an early jump land in its far half.
- **Solution:** keep running and take off at the very edge of the two-tile pit (a window of about 60 ms at full speed).
- **Attempts / deaths:**
  - a1: walked in;
  - a2: jumped early, before the pit finished growing;
  - a3: stopped at the edge and was pushed in;
  - a4: cleared.

  4 attempts, 3 deaths. **D4.**
- **Strengths:** callback to S1 (the shaft position becomes the pusher's origin). Two threats force a single answer: go late, but don't stop.
- **Weaknesses:** the late-takeoff window is very tight for touch controls. The pusher behind is barely visible because the player looks forward.
- **Our upgrade:** widen the takeoff window, and make the growing pit itself the readable cue (it grows at a visible speed). Have the pusher make a sound or shake so it is noticed.

**L3 S3 — "one block, three jobs"** (cleared)
- **Mechanic / trap type:** a single block that pushes back, then charges forward, then serves as a step.
- **Layout (in words):** a shaft right behind spawn and a visible two-tile pit before the door.
- **Trigger (observed / *inferred*):**
  - As the player starts walking, a one-tile block rises just ahead and slides toward spawn, shoving the player into the shaft behind.
  - The block parks at the shaft's edge. When the player passes about the middle of the room, it charges forward at about three times walking speed, shoves the player toward the pit and parks against the pit's edge. *Inferred: a position trigger; standing short of it, the block waits.*
- **Surprise:** the threat comes from behind twice, from the same object, in opposite directions.
- **Solution:**
  1. Jump the block at once.
  2. Jump again as it charges (it is one tile tall, so it passes under).
  3. Climb onto it where it parks.
  4. Jump the two-tile pit from its top; the extra height makes the jump comfortable.
- **Attempts / deaths:** 5 attempts, 4 deaths (the first run continued through a respawn and died twice; one probe stopped short of the trigger). **D5.**
- **Strengths:** the best design of the batch so far. One object teaches three verbs, and the threat itself becomes the solution (the step).
- **Weaknesses:** the charge is fast and from behind (off-attention), so the first two deaths feel cheap. Some timing tightness.
- **Our upgrade:** keep "the hazard becomes the tool", but announce the charge (a wind-up shake). Let the step be used in more than one way (for example it also blocks something).

**L3 S4 — "ride the trap"** (cleared)
- **Mechanic / trap type:** a pusher block that becomes a moving platform across an impossible gap.
- **Layout (in words):** a low ledge, a gap about ten tiles wide with no visible way across, and the door on a higher ledge.
- **Trigger (observed):**
  - Near the edge, a two-tile-wide, one-tile-tall block rises behind the player and pushes them off.
  - It then floats across the gap at slower than walking speed, low enough to pass *under* the door ledge, which would scrape a rider off.
- **Surprise:** the "impossible" gap is solved by the thing that tried to kill you.
- **Solution:** hop straight up as it arrives, ride it, and jump up to the door ledge before it slides under.
- **Attempts / deaths:** 2 attempts, 1 death. **D3.**
- **Strengths:** a great reveal. It builds directly on S3's lesson (blocks are tools), and the ride ends with a timed exit.
- **Weaknesses:** once understood, the ride is passive (several seconds of waiting).
- **Our upgrade:** make the ride active, for example a short obstacle to duck or jump on the way, or a second platform to switch to, and keep the timed exit.

**L3 S5 — "the wall behind, the pillar ahead"** (cleared)
- **Mechanic / trap type:** a closing wall, plus a pillar that blocks the landing spot.
- **Layout (in words):** a mirrored room. The player starts far from the door, and a two-tile shaft guards the door.
- **Trigger (observed):**
  - A full-height wall advances from behind the player at a little faster than walking speed and stops just past the shaft, leaving a strip about one tile wide.
  - When the player reaches the shaft edge, a pillar shoots up on the *far* side of the shaft, exactly where a jump would land. It sinks about 0.7 s later and does not return.
- **Surprise:** the run-and-jump the wall demands is exactly what the pillar punishes.
- **Solution:** walk to the edge and stop, let the pillar rise and sink while the wall closes, then use the small strip for a run-up and jump.
- **Attempts / deaths:**
  - a1: a plain early takeoff;
  - a2 and a3: hit the pillar;
  - a4: stopped at the edge, waited, and cleared.

  4 attempts, 3 deaths. **D5.**
- **Strengths:** a good finale. It combines "keep moving" (the wall) with "stop and wait" (the pillar), and the wall's stopping point is exactly the safe spot.
- **Weaknesses:** the pillar is invisible in the moment of the jump (the player is mid-air when it appears), so the first encounter is a gotcha. The strip run-up is tight.
- **Our upgrade:** telegraph the landing-blocker one beat earlier (a crack or dust), and give the closing wall a second purpose (for example it pushes a block that becomes the bridge).

**Level 3 summary (observed):** 17 attempts, 12 deaths. By stage (attempts / deaths):

| Stage | Attempts | Deaths |
|---|---|---|
| S1 | 2 | 1 |
| S2 | 4 | 3 |
| S3 | 5 | 4 |
| S4 | 2 | 1 |
| S5 | 4 | 3 |

Level 3's theme is **moving solid blocks**. The arc runs:
1. a blocker that pushes back (S1);
2. a pusher plus a pit (S2);
3. a pusher that becomes a step (S3);
4. a pusher that becomes a lift (S4);
5. a closing wall plus a landing blocker (S5).

The best idea of the level is **"the trap is the tool"** (S3, S4). Its weakest point is threats from behind with no warning.

Curve: D3, D4, D5, D3, D5. S4 is a deliberate breather after S3.

### Level 4 — "the trail" (Phase 4.1 records)

New palette. Every stage features a **trail of small dots**. Its meaning changes from stage to stage, and that change *is* the level's lesson:
1. bait;
2. bridge;
3. a hint (not tested);
4. stepping stones;
5. mines.

**L4 S1 — "follow the reward"** (cleared)
- **Mechanic / trap type:** pickups as bait, with a shaft that opens under them.
- **Layout (in words):** a long flat floor with a trail of small pickups leading toward the door. The pickups disappear on touch.
- **Trigger (observed):** about two-thirds of the way along, a one-tile shaft opens under the trail just ahead of the player. The pickups above it fall in, and so does a walking player. The last pickup sits beyond the shaft.
- **Surprise:** the player's attention is on collecting, not on the floor.
- **Solution:** jump the shaft when it opens.
- **Attempts / deaths:** 2 attempts, 1 death. **D2.**
- **Strengths:** a gentle introduction to a new theme. It uses a reward as the lure, a new psychological lever.
- **Weaknesses:** mechanically the same as L1 S1 (a floor drop ahead). The pickups have no purpose beyond luring.
- **Our upgrade:** give collectibles a real value (an optional count, or a reward on the map), so the lure is a genuine risk-reward choice and not just a decoy.

**L4 S2 — "the trail is the floor"** (cleared)
- **Mechanic / trap type:** an invisible bridge marked by the trail, with an invisible wall and a vanishing end.
- **Layout (in words):** a gap many tiles wide, with the trail floating across it at walking height.
- **Trigger (observed):**
  - Walking stops at an invisible wall on the edge, which is safe.
  - A jump lands on an invisible bridge along the trail.
  - Near the far end the last pickups vanish as the player approaches, dropping a walker into the gap. A jump off too early falls short.
- **Surprise:** a reversal of S1. The trail that was a lure is now the only safe floor. The wall tells the player to jump.
- **Solution:** jump onto the bridge, walk, then jump off a little before its end.
- **Attempts / deaths:** 3 attempts, 2 deaths. **D3.**
- **Strengths:** a strong reversal, and the invisible wall is a clever "you must jump" signal.
- **Weaknesses:** the vanishing end gives no warning. The safe jump-off window is narrow.
- **Our upgrade:** let the bridge visibly decay pickup by pickup, so the player races the decay rather than guessing where the end is.

**L4 S3 — "the raised pickup"** (cleared; trap confirmed in a re-check)
- **Mechanic / trap type:** a trail with one pickup raised to jump height, read as a hint to jump there. The hint is the trap.
- **Trigger (observed):**
  - Walking straight to the door fires nothing (the original clear).
  - *Re-check, after the Research Gate:* a jump taken well before the raised pickup fires nothing. A jump taken from just under it makes **the whole floor between the start and the door slide down out of the room** as the player leaves the ground, before the head reaches the pickup. The pickup vanishes with it, and the player falls.
  - So the trigger is **pressing jump inside a zone under the raised pickup**, not touching it.
- **Surprise / solution:** the stage tempts the player to collect the raised pickup after two stages of trail lessons. Walking under it is the solution.
- **Attempts / deaths:** 1 attempt, 0 deaths (original). Re-check: 2 attempts, 2 deaths (counted separately, see the batch report). **D2** for a first-time player who takes the hint; D1 for one who walks.
- **Strengths:** a breather that plants doubt and punishes greed; after S1 and S2 the player no longer trusts the trail either way.
- **Weaknesses:** a player who never jumps sees nothing, so the lesson can be missed entirely.
- **Our upgrade:** a breather should still teach. For example, the obvious jump-hint is the trap and walking is safe, and the next stage reverses that.

**L4 S4 — "stones under the dots"** (cleared)
- **Mechanic / trap type:** invisible one-tile stepping stones under spaced pickups; the last stone dodges.
- **Layout (in words):** a gap of several tiles with three spaced pickups across it at floor height.
- **Trigger (observed):**
  - Each pickup marks an invisible one-tile stone at floor height. The pickup is eaten on landing; the stone stays.
  - The third stone slides about one tile further away as the player jumps toward it.
- **Surprise:** controlled short hops are needed for the first time. The last stone inverts the Level 2 rule: it moves *away* from the landing spot.
- **Solution:** measured short hops onto stones one and two, then a longer hop to where stone three ends up.
- **Attempts / deaths:**
  - walked off stone one;
  - overshot stone one;
  - landed where stone three had been;
  - cleared.

  4 attempts, 3 deaths. **D4.**
- **Strengths:** a new skill (jump-length control) and an elegant inversion of an earlier rule.
- **Weaknesses:** with invisible stones, landing-width errors read as cheap. A hop length that suits the tool may differ from a thumb.
- **Our upgrade:** keep the dodging last stone, but make the stones visible on contact (they flash when stood on), and give the dodge a tell (the pickup wobbles before moving).

**L4 S5 — "the pickups bite"** (cleared)
- **Mechanic / trap type:** pickups as mines, then a drifting minefield triggered by progress.
- **Layout (in words):**
  - three short staircases and one tall one, ending in a drop to the door;
  - pickups float at jump height over each valley and sit on the ground in the valleys.
- **Trigger (observed):**
  - In this stage pickups **kill on touch**, both floating and on the ground. A jump off a staircase top passes through a floating one.
  - Reaching the top of the third staircase starts **all** pickups drifting forward slowly and wrapping around the screen. They pass through terrain, so they cross landing spots, the door area and anyone who waits.
- **Surprise:** the level's friendly object becomes the killer, and then the minefield starts moving.
- **Solution:**
  1. Never jump off a staircase top; walk off and drop under the floating pickup.
  2. After the trigger, keep moving: release over the last valley to miss its pickup, climb the tall staircase without pause, and steer the final drop to land in the door before a drifting pickup arrives.
- **Attempts / deaths:**
  - a1: jumped into a floating pickup and died, then died again after the respawn;
  - a2: segmented play, then landed on a drifting ground pickup;
  - a3: overshot the door;
  - a4: stopped one step short and was swept later;
  - a5: cleared.

  5 attempts, 5 deaths. **D6.**
- **Strengths:** a strong finale reversal of the whole level's object, then a progress-triggered timer that turns a careful route into a race.
- **Weaknesses:**
  - the first death is unavoidable because nothing says pickups now kill;
  - the drift is slow and hard to read against static terrain;
  - the precision demanded at the end is high for a fifth level.
- **Our upgrade:** keep the reversal, but show the change, for example pickups that change colour or shape in this stage. Make the drift readable (trails or pulses), and keep the finale one tier lower in our curve.

**Level 4 summary (observed):** 15 attempts, 11 deaths. By stage (attempts / deaths):

| Stage | Attempts | Deaths |
|---|---|---|
| S1 | 2 | 1 |
| S2 | 3 | 2 |
| S3 | 1 | 0 |
| S4 | 4 | 3 |
| S5 | 5 | 5 |

The level's single idea is that **the same object means something different in every stage**: bait, bridge, hint, stone, mine. It is a strong framework for us, because players learn to read one object and then distrust their reading.

Curve: D2, D3, D2, D4, D6 (S3 raised from D1 after the re-check showed its trap). S5 jumps two tiers.

### Level 5 — "the controls lie" (Phase 4.1 records)

New palette. In every stage the **rules of input change**. The room never does anything until the player presses a button, and then the button does something unexpected:
1. reversed;
2. reversed again, with a rhythm;
3. the jump moves the world, not the player;
4. the jump is a super jump;
5. crossing a hidden line flips the controls.

**L5 S1 — "left is right"** (cleared)
- **Mechanic / trap type:** reversed horizontal controls.
- **Layout (in words):** a closed room. The player stands on a central pillar, and the door is a few tiles away on the same pillar.
- **Trigger (observed):** none. From the first frame, the right key moves the player left.
- **Surprise:** the first input walks the player off the far side of the pillar.
- **Solution:** hold the opposite key to the door.
- **Attempts / deaths:** 2 attempts, 1 death. **D2.**
- **Strengths:** a one-beat introduction of the level theme. It is obvious after one death, and the short distance keeps that death cheap.
- **Weaknesses:** the only lesson is learned by dying. Nothing on screen hints that input has changed.
- **Our upgrade:** introduce the rule with no death possible (a safe first step that shows the reversal), then make the second step of the same stage the test.

**L5 S2 — "reversed rhythm"** (cleared)
- **Mechanic / trap type:** reversed controls plus four evenly spaced spike sets. The door is on the other side this time.
- **Trigger (observed):** still reversed. A tiny tap in the wrong direction is enough to slide off the start ledge.
- **Surprise:** the door's side has changed, so the key that S1 taught is now wrong again.
- **Solution:** hold the key that travels toward the door and jump each set on a steady beat.
- **Attempts / deaths:** 2 attempts, 1 death. **D3.**
- **Strengths:** practice under the new rule. The steady rhythm lets the player focus on the reversal.
- **Weaknesses:** no new idea after S1; plain repetition.
- **Our upgrade:** make the repetition carry a small twist, for example one gap in the rhythm that is a beat later, so the player has to read under the remapped controls.

**L5 S3 — "the button moves the spikes"** (cleared)
- **Mechanic / trap type:** jump disabled for the player; the jump button makes **every** spike set leap instead. A hidden extra spike set appears late.
- **Layout (in words):** a long flat floor with three visible spike sets and the door at the end. Directions are still reversed.
- **Trigger (observed):**
  - The player cannot jump. Every jump input was tried (keys and the on-screen button); none lifts the player.
  - The jump button makes all spike sets leap a short moment after the press. They stay above head height for about half a second and land where they started.
  - When the spikes land after the third press, a **fourth set** appears just before the door. It was not visible at the start.
- **Surprise:** the player's verb is still useful but moves the world, not the player. The late set punishes relaxing at the end.
- **Solution:** stop a short distance before each set, press jump while walking forward, and walk under the airborne spikes. Press once more before the door set.
- **Attempts / deaths:**
  - a1–a3: probes and one walk into real spikes before the rule was found;
  - a4, a5: pressed too late at set 2;
  - a6: stopped too close to set 3; the spikes lift a moment after the press;
  - a7: died to the new set before the door;
  - a8: cleared.

  8 attempts, 5 deaths. **D5.**
- **Strengths:** the best idea of the level, and of the batch for us: **a familiar verb with a new target**. The fourth set is a fair second beat once the rule is known.
- **Weaknesses:**
  - The rule is found only by trial and error, and the player may first think the game is broken.
  - The lift delay plus reversed controls makes the spacing tight.
  - The late set appears only after the third landing, so the first full run always dies to it.
- **Our upgrade:** keep "the jump button moves the hazards", but show the link (the spikes twitch on every jump press from the start of the stage). Give the late set a tell, such as a crack in the floor, and drop the reversal so the stage asks one thing at a time.

**L5 S4 — "super jump"** (cleared first try)
- **Mechanic / trap type:** a fixed super jump with ceiling spikes. Controls are normal again.
- **Layout (in words):**
  - the player starts in a low tunnel;
  - a tall hall follows, with spikes on the floor and rows of spikes on the ceiling;
  - a pit about three normal jumps wide lies before the door.
- **Trigger (observed):**
  - The jump always rises to the ceiling, bumps, and falls, with about one second of airtime. Tapping or holding makes no difference.
  - Inside the low tunnel the jump has no visible effect.
- **Surprise:** the floor spikes are the obvious threat, but the ceiling rows are the real one: every jump hits the ceiling.
- **Solution:** at the tunnel exit, jump straight up and drift forward once past the ceiling. Then place each jump so the head hits the gap between the ceiling rows, and release forward to stop before the pit. The wide pit is only passable because of the super jump.
- **Attempts / deaths:** 1 attempt (several continued segments), 0 deaths. **D4** for a first-time human. Reading the ceiling is the skill; the tool made it easier by measuring the arc first.
- **Strengths:** the change flips which spikes matter. The tunnel exit gives a safe test jump before any danger.
- **Weaknesses:** with tool timing it was easy. The safe test jump makes the surprise mild.
- **Our upgrade:** pair the changed jump with one place where it is **needed** and one where it is **dangerous**, and make the player choose which jump goes where.

**L5 S5 — "the flip lines"** (cleared; rule confirmed in a re-check)
- **Mechanic / trap type:** reversed controls that flip at invisible one-shot triggers just past shafts 1–3, over a floor cut by four narrow shafts.
- **Layout (in words):** a flat floor broken by four one-tile shafts, the door at the end.
- **Trigger (observed):**
  - At the start the controls are reversed. A normal jump.
  - After a jump, the direction usually flips around the landing. The held key now walks the player back into the shaft just crossed.
  - The flip happened after jumps 1, 2 and 3 in the probing run, but **not** after jump 4, in two runs, and once not after jump 1.
  - *Re-check, after the Research Gate (resolves the exception):*
    - A short jump that landed just past shaft 1's edge did **not** flip.
    - A small walk forward on the ground, with no jump, then flipped it. A small back-slide marks the moment: the current horizontal speed is reversed too.
    - Walking back across the same spot and forward again flipped nothing more.
  - **Rule (observed):** each of shafts 1–3 has an invisible trigger a short way past its far edge. It flips the controls once, the first time the player crosses it, whether walking or landing. There is **no trigger after shaft 4**. A normal jump lands past the trigger, which is why it looked like "every jump flips"; the earlier run that did not flip had landed a few pixels short of it.
  - No on-screen cue shows the current direction.
- **Surprise:** the key that just worked is suddenly wrong, right next to a shaft.
- **Solution:** after each landing, stop and test the direction with a tiny tap from the middle of the segment, then jump the next shaft with the correct key. After the last shaft, the direction stayed normal.
- **Attempts / deaths:**
  - a1: probes, then died when the flipped key walked back into shaft 1;
  - a2: started a jump late (timing error);
  - a3: died after a flip at shaft 2;
  - a4: a full scripted run cleared shafts 1–4, then the missing flip after jump 4 walked back into shaft 4;
  - a5: no flip after jump 1;
  - a6: a probe tap too near an edge;
  - a7: cleared by probing every segment.

  7 attempts, 6 deaths. **D6.**
- **Strengths:** a strong finale for the theme. It turns the level's one lesson into a state the player must track.
- **Weaknesses:**
  - No cue for the current state. Because the trigger sits near the landing spot, a slightly short landing skips the flip, so the stage *feels* random although it is deterministic, and a memorised route can fail.
  - The rewarded skip appeared during these deaths (not used).
- **Our upgrade:** keep the toggling direction, but make the trigger **unmistakable and visible**: the hero turns a different colour or the arrows on the touch buttons swap. The challenge then is reaction, not guessing.

**Level 5 summary (observed):** 20 attempts, 13 deaths. By stage (attempts / deaths):

| Stage | Attempts | Deaths |
|---|---|---|
| S1 | 2 | 1 |
| S2 | 2 | 1 |
| S3 | 8 | 5 |
| S4 | 1 | 0 |
| S5 | 7 | 6 |

Level 5 changes **the player, not the room**. The rooms are simple (spike sets, shafts, one pit). Each stage changes what an input does: reversed, remapped onto the hazards, amplified, toggled by position. It is the first level where the trap is in the control scheme.

Curve: D2, D3, D5, D4, D6. S3 jumps two tiers. S4 is a breather, and S5 is the hardest stage of the batch.

**Transitions (observed):** between S4 and S5, and after S5, a full-screen devil face closes over the level as the stage-change wipe. It is decoration, not a trap; idling 7.5 s on S5 fired nothing.

### Batch 2 records (Phase 4.2)

Counts below use tool runs / deaths through L9 S1, then user deaths unless labelled. L7 uses field tallies. See [report](BATCH_02_RESEARCH_REPORT.md) §§1 and 4 for evidence, caveats, surprise and counterplay. D is a reference estimate.

| Stage | Trigger, surprise and observed solution | Evidence count | D |
|---|---|---|---|
| L6 S1 | Boarding starts the ferry. Stay on the surviving support instead of rushing ahead. | 3 / 2 | D2 |
| L6 S2 | Input starts scrolling. Ride through the reversal and jump from the changed support. | 8 / 5 | D4 |
| L6 S3 | Landing in the active area starts a stack. Jump before each shove to gain height. | 7 / 6 (+ incident, report §1.3) | D5 |
| L6 S4 | The bridge vanishes on input. Approach to rebuild, hop and wait for the last support. | 8 / ≥5 (notes 6) | D5 |
| L6 S5 | Climbing starts collapse. Stop on the rising support and jump from its edge. | 7 / ≥4 (notes 5) | D4 |
| L7 S1 | Bounces spawn hazards. Ride the safe arcs and skip the ceiling trap. | 4 / 1 | D3 |
| L7 S2 | Retracting spikes suggest false safety. Use the real bounce to raise a stronger pad. | 14 / 7 | D5 |
| L7 S3 | Contact moves the support. Match its drift and bounce after separation. | 3 / 3 | D3 |
| L7 S4 | The pad dodges on descent. Follow it, chain the ascent and avoid the final forced bounce. | 10 / 5 | D5 |
| L7 S5 | The row shifts before contact. Anticipate the next landing and commit on the last arc. | 4 scripts / 5 (report §1.2) | D5 |
| L8 S1 | Touch triggers transfer. Steer into the opening that appears during the drop. | 2 / 1 | D3 |
| L8 S2 | The exit drifts with its tile. Wait for alignment and meet the dodging tile at its stop. | 9 / 8 | D5 |
| L8 S3 | The nearest tile traps the player. Backtrack after the reveal and jump the new gap. | 4 / 3 | D4 |
| L8 S4 | Repeated transfers cost floor sections. Land on the settled piece to reach the next tile. | 8 / 7 | D5 |
| L8 S5 | Bait moves through a sequence. Choose transfers that avoid its next position. | 6 / 5 | D5 |
| L9 S1 | Growth threatens clearance. Shrink before passing and avoid the last growth. | Claude · 3 att / 2 | D3 |
| L9 S2 | Tiny cannot finish. Trigger growth, retreat and use the timed return to normal. | User · ≈19 (Claude 18 runs / 14 explicit, ≈16 in notes, no clear) | D6 |
| L9 S3 | Thin fits the descent. Clear the widening crack, then use width and spring launches. | User (3) · Claude replay (6 att / 1) | D4 |
| L9 S4 | Wide enables the climb. Drift in the wider form and finish after reverting. | User · 1 (replay 5) | D4 |
| L9 S5 | The size cycle coincides with an opening. Take the spring after normal size returns. | User · 0 on rec6 only | D3 |
| L10 S1 | Approach moves the door and exposes spikes. Clear them and return after relocation. | Claude replay · 9 att / 5 | D4 |
| L10 S2 | Landings extend the route away from the goal. Reverse before the pads sink. | User · ≥ 5 | D4 |
| L10 S3 | Approach sends the exit toward danger. Jump the new hazard and intercept it. | User · 1 | D3 |
| L10 S4 | The decoy reveals the exit. Jump before it falls. Landing versus proximity is unresolved. | User · 4 | D4 |
| L10 S5 | The door mirrors movement and jump. Guide it across hazards to the immobilised player. | User · 3 | D4 |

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

## 6. Rules for our own levels (own expression, retained logic)

Rewritten on 2026-12-15 for the Reference-first, Additive Difficulty Upgrade strategy. The old rule 1 ("change at least two of … number and order of traps …") is void: trap number and order are now retained.

1. **Keep the logic, never copy the expression.**
   - Retained from the reference stage: trap types, number, order, triggers, behaviour, timing equivalence and the challenge sequence ([GAMEPLAY_DESIGN_RULES.md](GAMEPLAY_DESIGN_RULES.md) §1).
   - Our own: room shape and layout on the 48 pt module, spawn and door placement, terrain design, art, audio and code.
   - Measured reference positions in the field notes are research input only; they never become stage geometry.
   - Measured timings are kept as **equivalent behaviour under P-S2**, not copied as scripts.
2. **Our traps carry our own names and tuning**, from [TRAP_CATALOG.md](TRAP_CATALOG.md).
3. **Use only our own art direction:** Nib, flat pixel UI and the world's approved style (World 01: G2 Sunset Mint).
4. **Every stage states its mapping**: R-IDs retained, A-IDs added, and why it is harder ([stage mapping template](templates/STAGE_TRAP_MAPPING_TEMPLATE.md)). It is a design brief built on the reference stage's logic, not a copy of its room.
