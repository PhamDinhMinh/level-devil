# World 01 — Gameplay Scale and Physics Report (Phase 4.1.1 · R1.1)

Status: **research only, waiting for the user's review.** No production physics, gameplay, stage data or Pencil board was changed in R1.1. Phase 4.2 stays paused.

Branch `feat/world-01-difficulty-rework` · date 2026-12-14 · follows [WORLD_01_BATCH_01_DIFFICULTY_AUDIT.md](WORLD_01_BATCH_01_DIFFICULTY_AUDIT.md) §3.1 and §7.1.

---

## 0. Summary

1. **The character is the right unit, and it lines up exactly.** The reference character is 39 device px tall on the phone. Nib is 39 pt tall. Every reference value in px can therefore be read directly as a target in our pt. Measuring in character heights (H) gives the same numbers as measuring in our pt.
2. **Reference tile = 48 px = 1.23 H = two of our 24 pt tiles.** We do not need to change the 24 pt tile. Gameplay geometry (pits, steps, blocks, spike sets) should be built from a 48 pt module of 2 × 2 tiles. Most of our existing pits and steps already happen to be 48 pt.
3. **Our movement does not match the reference in H.**

   | | Reference | Ours |
   |---|---|---|
   | Apex | 1.64 H | 2.00 H (1.22×) |
   | Air time | 0.45 s | 0.74 s (1.65×) |
   | Run speed | 6.26 H/s | 4.23 H/s (0.68×) |
   | Gravity | — | 0.45× the reference |
   | Turnaround | instant | 0.1 s slide |
   | Variable jump | no, height is fixed | jump cut |
   | Coyote time | 1–2 frames | 5 frames |
   | Jump buffer | none | 6 frames |

   Result: over a one-tile spike set our input window is **≈ 23 frames against ≈ 8**. Over a one-tile pit it is **≈ 38 frames against ≈ 20**.
4. **Collision does not match the sprite.**
   - The reference character falls when its visible trailing edge leaves the floor, within ±2 px.
   - Nib's collider is 18 pt wide inside a 30 pt sprite, so Nib visibly stands on air (HOLE-02).
   - Our spike hazard is only 8 pt tall inside a 12 pt visual.
5. **Traps are slower than the run in our game and faster in the reference.**
   - Reference: chase waves, the sliding pit and spike creep run at **1.35–1.7× run speed**.
   - Ours: the chase wave runs at 0.8× run, the closing wall at 0.36×, and blocks mostly below run speed.
6. **Proposal P-S** (§5) matches the reference in H on every quantity that can be measured:
   - run 244 pt/s, near-instant acceleration and turnaround, a 0.08 s release slide;
   - a fixed 64 pt / 0.45 s jump;
   - coyote time and jump buffer of 2 frames;
   - collider and hazards synced to the visuals;
   - geometry on a 48 pt module;
   - trap speeds in multiples of run speed;
   - a camera decision.

   Nib's art, colours, animation and display size stay unchanged.
7. **P-A** (apex 62, air 0.46 s, run 230–245) **is confirmed in its core numbers** (−3 % apex, +2 % air time). As a package it is incomplete:
   - it kept coyote time and buffer at 0.08 / 0.10 s;
   - it had no rules for acceleration, deceleration, turnaround or jump cut;
   - it left the collider/visual mismatch;
   - it had no geometry, camera or trap-speed rules.

   P-S supersedes it. §6 compares them.

---

## 1. Method

- **Device:** OPPO CPH1933, screen 1600 × 720. Reference package `com.unept.leveldevil`. Capture with the QaPlay tool (`tools/android/qaplay.py`): timed key input plus about 60 fps screen capture on one clock, scale 0.5, so 1 capture px = 2 device px.
- **Tracking:**
  - `qaplay.py track` gives the player's bounding-box centre and feet.
  - A scratch bounding-box script gives the left, right, top and feet edges per frame.
  - `qaplay.py profile` gives floor and spike spans along one screen row.
- **Input-to-display latency:** about 45–60 ms. In every run the first visible motion came 2–3 frames after the key event, so timings below are measured from the first visible response.
- **What was re-played (only what was missing after the audit, 22 runs, logged in [research/r1-1/attempts.jsonl](research/r1-1/attempts.jsonl)):**
  - Flat-floor physics: a later, not-yet-cleared reference level with a long flat floor (stage key `RC-SAW`). Tested: acceleration, deceleration, turnaround, air control, jump-height variation, ledge support, coyote time, jump buffer and fall speed.
  - L5 S1 → L5 S2: door, spike sets, spike spacing, a run of consecutive spike sets, and a spike-creep speed.
  - Jump, run, tile, door and L1 trap timings come from the audit runs of the same day (L1 S1–S5, `RC-JUMP`).
- **Our values:** taken from `player/player_tuning.gd`, `player/player.gd`, `interactables/spikes.gd`, `interactables/exit_door.gd`, `traps/*.gd` and the stage data in `tools/levels/batch01/l00N.py`. They are exact by construction.
  - Not re-measured on the phone in R1.1, so no Godot run would interrupt ADB.
  - R1.2 re-measures them on the device after the change.
- **What was not done:**
  - No reference internals were read or guessed.
  - "Effective" values, such as gravity, are fits to the measured arc, not claims about the reference code.
  - Collider and hurtbox for the reference are given only where the motion shows them.
- **Labels used below:** **M** = measured on the phone; **E** = estimated (derived from measured values, or from the research notes with tile-grid rounding); **N** = not determinable from what can be observed safely.

---

## 2. Measured table — reference (device px; 1 px = 1 pt for us)

### 2.1 Character

| Quantity | Value | | Note |
|---|---|---|---|
| Height (H) | **39 px** | M | Standing, feet to head, several stages |
| Width | **15–16 px** | M | 0.40 H; widens to 26–28 px in the fall pose |
| Display size on screen | 39 / 720 = **5.4 % of screen height** | M | Nib today: 39 pt × 1.85 = 72 px = 10 % |
| Ledge support (collider width) | Falls when the **visible trailing edge passes the floor edge (±2 px)** | M | Collider width ≈ sprite width; no visible overhang |
| Feet to surface gap | 0 px (feet on the floor line) | M | |
| Hurtbox | — | N | Spike deaths cannot separate the hurtbox from the sprite without many fatal probes. Assumed equal to the visual for the window math (§3) |
| Character size vs play area | Play area 1280 × 720 px = **32.8 H × 18.5 H** | M | The camera is fixed: one room per screen, no scrolling |

### 2.2 Terrain and objects

| Quantity | Value | | Note |
|---|---|---|---|
| Tile | **48 px = 1.23 H** | M | Dropped tile in L1 S2; pillar 240 px = 5 tiles in L5 S1 |
| Spike set | **48 × 15 px** (three 12 px teeth) = 1.23 H × 0.38 H | M | L5 S2, pixel-exact |
| Spike set spacing | 192 px (4 tiles), so a 144 px floor between sets | M | L5 S2 |
| Pit / shaft width | **48 px** (1 tile) | M | L1 S1, S2, S4 |
| Pit depth | Bottomless (kill below the room) | M | |
| Step height | 1 tile (48 px) | E | L2 S1 "upper ledge"; not measured in px today |
| Stone block / pillar | 1 tile wide, **2 tiles tall** (96 px = 2.46 H) | E | L3 S1 research notes; taller than the apex, so it cannot be jumped |
| Door | **48 × 48 px** (1.23 H square) | M | L5 S1 and S2 |
| Moving platform size | — | N | L1–L5 have none; Batch 2 (L6) not measured for size |
| Gap between platforms | — | N | Same |
| Ceiling height | Low corridor **3 tiles = 144 px = 3.7 H** (L2 S2); rooms 144–240 px in L1 | E / M | L1 rooms measured in the audit |
| Narrow slot | **1 tile (48 px)** over a 39 px character: 9 px spare, no jump possible | E | L2 S3 and S4 research notes |
| Obstacle spacing | Spike sets every 4 tiles (L5 S2); proximity drops 1 tile ahead | M | |

### 2.3 Physics

| Quantity | Value | | Note |
|---|---|---|---|
| Max run speed | **240–245 px/s** (6.2–6.3 H/s) | M | 4 px per frame on several runs |
| Acceleration | Full speed on the **first moving frame** (≤ 1 frame) | M | |
| Deceleration | Release → stop in **≈ 0.10 s**, sliding **≈ 10–15 px** (0.3 H) | M | Frames show 4, 4, 3, 4, 2, 2, 2, 0 px |
| Turnaround | **Instant**: full speed the other way within 1 frame, no slide | M | |
| Standing jump apex | **63–64 px = 1.64 H** | M | |
| Time to apex | **≈ 0.22 s** | M | Flat top ≈ 3 frames |
| Air time | **0.45–0.46 s** | M | Symmetric arc |
| Running jump distance (flat) | **≈ 110 px = 2.8 H = 2.3 tiles** | M | |
| Variable jump height | **None**: a 30 ms tap gives the full 64 px | M | Taps of 0.03, 0.07 and 0.12 s, and holds of 0.5 s, all gave the same apex |
| Holding jump | No automatic re-jump on landing | M | |
| Effective gravity / take-off speed | ≈ 2530 px/s² / ≈ 570 px/s | E | Fitted to apex 64 and t_apex 0.225 |
| Fall speed | Speeds up at the same rate; **caps at ≈ 600 px/s** (10 px per frame for ≥ 10 frames) | M | Ledge walk-off |
| Air control | **Full**: run speed reached in the air in 1 frame; release drifts ≈ 10–14 px | M | |
| Coyote time | **≈ 1–2 frames (≈ 20–35 ms)** | M | Jump 26 ms after leaving the ledge: worked. 39, 45 and 77 ms: no jump. ±1 frame uncertainty |
| Jump buffer | **None** | M | Presses 20, 50 and 100 ms before landing are ignored; a press held through the landing is ignored |
| Jump from right at a pit edge | Works up to ≈ 1–2 frames after the visible trailing edge leaves; there is no ledge forgiveness | M | |
| Consecutive obstacles | Spike sets every 192 px: running-jump rhythm ≈ 0.79 s per set; ≈ 0.34 s on the ground between jumps | M / E | The fourth set crept toward the player; see traps |

### 2.4 Traps

| Quantity | Value | | Note |
|---|---|---|---|
| Chase wave (L1 S4, S5) | **360–420 px/s = 1.47–1.72× run** | M | Starts ≈ 0.95 s late (S4) |
| Sliding pit (L1 S3) | **≈ 330 px/s = 1.35× run**; starts ≈ 2 tiles before the pit | M | |
| Spike creep (L5 S2, set 4) | **≈ 48 px in ≈ 0.13 s ≈ 370 px/s ≈ 1.5× run**; starts when the player is ≈ 80 px (1.7 tiles) away | M | New today; the research notes recorded L5 S2 as static |
| Proximity floor drop (L1 S1) | Opens **≈ 0.38 s** before a running player arrives; no warning | M | |
| Final drop (L1 S5) | Opens **≈ 0.27 s** before arrival | M | |
| Pillar rise (L3 S1) | 2 tiles in ≈ 0.2 s ≈ 480 px/s | E | Research notes |
| Late-takeoff window (L3 S2) | ≈ 60 ms (≈ 4 frames) | E | Audit, from attempt timing |
| Warning time | **None** observed on secret traps (no shake or flash before the drops, creep or wave) | M | |
| Collapse speed | Tile falls at gravity speed: fall frames 486 → 597 in 0.27 s | M | |
| Stone-block (pusher) speed | — | N | Not re-measured; the audit only says "a little faster than walking" (L3 S5 wall) |

---

## 3. Normalised comparison (H = character height = 39)

Ours = current Level 001–005 configuration. P-S = the proposal in §5.

| Ratio | Reference | Ours now | P-S |
|---|---|---|---|
| Width / H (visual) | 0.40 | 0.77 (sprite 30) | 0.77 (unchanged art) |
| Collider / sprite (width) | ≈ 1.0 (support ends at the visible edge) | 0.60 (18 / 30) | 0.80 (24 / 30): only the 1 art px outline overhangs |
| Collider / sprite (height) | — (N) | 0.85 (33 / 39) | 0.92 (36 / 39) |
| Tile / H | 1.23 | 0.62 (24 pt tile) | 0.62 tile, **1.23 for the 48 pt module** |
| Spike height / H | 0.38 (visual) | 0.31 visual, **0.21 hazard** | 0.31 visual, 0.26 hazard |
| Typical obstacle height / H (step) | 1.23 | 1.23 (48 pt steps); 1.85 for the five 72 pt steps | 1.23 |
| Jump height / H | **1.64** | 2.00 | **1.64** |
| Jump height / step | 1.33 (spare 16 px = 0.41 H) | 1.63 (spare 30 pt = 0.77 H) | 1.33 (spare 0.41 H) |
| Jump height / spike height | 4.3 (spare above the tips 49 px = 1.26 H) | 9.8 vs hazard (spare 1.87 H) | 6.4 vs hazard (spare 1.46 H) |
| Running jump / H | 2.82 | 3.14 | 2.82 |
| Running jump / pit width (one module) | **2.29** | 2.56 | **2.29** |
| Running jump / platform gap | — (N) | — | rule: gaps ≤ 2 modules |
| Air time | **0.45 s** | 0.74 s | **0.45 s** |
| Run speed / H | **6.26 H/s** | 4.23 H/s | **6.26 H/s** |
| Gravity / H | ≈ 65 H/s² | 29 H/s² | 65 H/s² |
| Max fall / H | 15.4 H/s | 15.4 H/s | 15.4 H/s |
| Turnaround | ≤ 1 frame | 0.10 s (decel + accel) | ≤ 1 frame |
| Coyote time / jump buffer | 1–2 f / none | 5 f / 6 f | 2 f / 2 f |
| Chase-wave speed / run | **1.47–1.72** | 0.81 | 1.3–1.7 |
| Sliding pit / run | 1.35 | 1.45 after a 0.35 s grind (0.98 once run is 244) | 1.35, no grind |
| Play area / H | 32.8 × 18.5 (fixed room) | 21.5 × 9.8 (840 × 384 pt) | depends on the camera decision (§5.6) |

### 3.1 Spare height and spare distance

These are the critical ones. They are computed from the arcs above and the body and hazard sizes.

| Situation | Reference | Ours now | P-S |
|---|---|---|---|
| Spare height over a one-tile step (48) | 16 px (0.41 H) | 30 pt (0.77 H) | 16 pt (0.41 H) |
| Running-jump input window over a one-module spike set (48 wide) | **≈ 8 frames (135 ms)** (assuming the hurtbox equals the visual) | **≈ 23 frames (392 ms)** | ≈ 10 frames (170 ms) |
| Same, over a two-module spike set (96) | impossible | ≈ 6 frames | impossible |
| Take-off window over a one-module pit (48) | ≈ 20 frames (340 ms) | ≈ 38 frames (642 ms) | ≈ 23 frames (384 ms) |
| Take-off window over a two-module pit (96) | ≈ 9 frames (143 ms) | ≈ 21 frames (351 ms) | ≈ 11 frames (188 ms) |
| Widest pit that can be jumped | ≈ 131 px (3.4 H) | ≈ 154 pt (3.9 H) | ≈ 142 pt (3.6 H) |
| Thinking time in the air | 0.45 s | 0.74 s | 0.45 s |

P-S stays **1–3 frames more lenient** than the reference in two places:
- the 24 pt collider (vs a 15 px body);
- the 2-frame coyote time and buffer (vs 1–2 frames and none).

This is deliberate: touch input is less exact than the reference's own keyboard-style capture. The remaining difficulty must come from level design (§6 of the user's brief), not from a smaller window.

---

## 4. Problems with the current scale

1. **Floaty, slow movement in H units.**
   - Air time is 1.65× the reference.
   - Gravity is 0.45× the reference.
   - Run speed is 0.68× the reference.

   This is the "stand in the air and think" the user reported. Every proximity trap gets 1.5–2× more reaction time.
2. **The jump is oversized for the obstacles.**
   - Steps: spare height is 0.77 H against 0.41 H.
   - Spikes: our hazard is only 8 pt, so the spare above the hazard is 1.87 H. The input window over a spike set is about 3× the reference.
3. **Turnaround and grace are too forgiving.**
   - The 0.10 s turnaround slide: reversal uses the deceleration rate first.
   - The jump cut lets the player choose a low hop that the reference does not allow.
   - 5 frames of coyote time and 6 frames of buffer.

   The reference allows almost no grace, so its timing traps (late take-off, 0.27 s drops) stay sharp.
4. **Collision does not show what the art shows.**
   - The 18 pt collider in a 30 pt sprite holds Nib up until 8.9 pt past an edge (HOLE-02). That reads as "the hole appeared but Nib did not fall."
   - The spike hazard (8 of 12 pt) lets Nib's feet pass through the tips.
   - Both make traps look broken rather than hard.
5. **Mixed geometry grain.**
   - Gaps and steps use 1-tile (24 pt = 0.62 H) increments, which the reference never uses.
   - Five 72 pt steps (001·3, 003·3, 003·5, 004·4, 004·5) are climbable now (6 pt spare) but would be walls with a reference-scale jump.
   - Gaps of 72–120 pt (001·1, 001·5, 005·4, 005·5) change meaning under any new physics.

   These are listed for R2. Some may be walls by design.
6. **Trap speeds sit below the run speed.**
   - The wave at 0.8× run, the closing wall at 0.36× and blocks at 0.3–0.97× can all be beaten by "hold right".
   - The reference chases at 1.35–1.7× and expects a jump or a choice, not outrunning.
7. **Less world per screen.** The stage is 21.5 × 9.8 H against a 32.8 H wide reference room. At reference run speed our room is crossed in about 3.4 s against 5.2 s, so there are fewer beats per stage unless the camera changes or stages are denser.

---

## 5. Proposal P-S — one consistent parameter set

Principle: equal running, jumping and obstacle clearing in H. Difficulty is then added by level design. No control is made worse than the reference's.

### 5.1 Character, sprite and collision

| Item | Now | P-S | Reason |
|---|---|---|---|
| Sprite | 30 × 39 pt (ART_SCALE 3) | **unchanged** | Identity, colours, animation, pixel style; no stretch |
| Collider (support) | 18 × 33 | **24 × 36** | Support ends at the visible body (only the 1 art px outline overhangs), like the reference. This fixes HOLE-02 at the source, with no global shrink trick. The head stays one art px inside the sprite for ceilings |
| Hurtbox | 12 × 27 | **18 × 30** | Hazards hit what the player sees, with 6 pt of forgiveness per side (one art px plus a touch margin) |
| Floor snap | 6 pt | 6 pt | Unchanged |

### 5.2 Terrain and tiles

- **Keep the 24 pt tile** (art, collision grid, Pencil grid).
- **Gameplay module = 48 pt (2 × 2 tiles) = 1.23 H** = one reference tile. Pits, steps, blocks, spike sets and slots are planned in modules. A single 24 pt offset is allowed only for deliberate fine detail (for example a ledge lip).
- **Steps:**
  - 48 pt: climbable, 16 pt spare;
  - 72 pt and above: walls, never needed to climb.
- **Pits:**
  - 48 pt is the standard;
  - 96 pt is tight (≈ 11-frame window);
  - above 136 pt is impossible and may be used as a true wall-gap.
- **Ceilings:**
  - a 144 pt corridor (3 modules) allows a full jump;
  - 96 pt bonks the head on a jump (jump-blocking corridor);
  - a 48 pt slot is walk-only (12 pt spare over the 36 pt collider).

### 5.3 Objects and obstacles

| Object | P-S | Reference |
|---|---|---|
| Spike unit | 24 × 12 visual (art unchanged). **Hazard 2 pt inset per side horizontally, top 2 pt below the tips** (count × 24 − 4 wide, 10 tall) | 48 × 15 per set |
| Spike set | default **2 units = 48 pt** (one module); 4 units = 96 is unjumpable from flat ground | 1 tile |
| Optional taller spike | 15 pt (5 art px) art, if the user wants the exact 0.38 H look (§9, D3) | 0.38 H |
| Stone / moving block | ≥ 48 × 48; pillars 96 tall (cannot be jumped) | 1 × 2 tiles |
| Door | 30 × 48 (art unchanged) | 48 × 48 |
| Moving platform | 2–3 modules wide (96–144 pt); speeds set per stage | N |

### 5.4 Physics

| Parameter | Now | **P-S** | Reference basis |
|---|---|---|---|
| `run_speed` | 165 | **244 pt/s** | M 240–245 |
| `accel_time` | 0.06 | **0.016 s** (1 frame) | M ≤ 1 frame |
| `decel_time` (release) | 0.04 | **0.08 s** (slide ≈ 10 pt) | M ≈ 0.10 s, 10–15 px |
| Turnaround | decel then accel (0.10 s) | **use the accel rate when reversing** (≤ 1 frame) | M instant |
| Air control | same as ground | same as ground | M full |
| `jump_velocity` | −420 | **−569 pt/s** | E fit |
| `gravity` | 1130 | **2530 pt/s²** | E fit (apex 64.0, air 0.450 s) |
| `jump_cut` | 0.45 | **1.0 (off: fixed jump)** | M no variable height (§9, D2) |
| `max_fall_speed` | 600 | **600 pt/s** (unchanged) | M ≈ 600 |
| `coyote_time` | 0.08 | **0.033 s** (2 frames) | M 1–2 frames |
| `jump_buffer` | 0.10 | **0.033 s** (2 frames) | M none; 2 frames absorb the 60 Hz frame-edge on touch (§9, D2) |
| `spring_velocity` | −640 | **−957 pt/s** (same 181 pt apex) | Batch 2 only; keeps the spring height when gravity changes |
| Physics tick | 60 Hz | 60 Hz | |

### 5.5 Trap speeds and timing (as multiples of run speed, 244 pt/s)

| Trap | P-S target | Reference |
|---|---|---|
| Chase / collapse wave | 1.3–1.7× (320–420 pt/s); start delay per stage | 1.47–1.72× |
| Sliding pit (`shifting_gap`) | ≈ 1.35× (330 pt/s), no grind before it | 1.35× |
| Spike creep / slide toward the player | ≈ 1.5× (370 pt/s), trigger ≈ 1.5–2 modules ahead | 1.5×, 1.7 tiles |
| Proximity floor drop | opens 0.25–0.40 s before arrival, no shake for secret drops | 0.27–0.38 s |
| Pillar or block that rises to block | ≈ 480 pt/s | ≈ 480 px/s (E) |
| Closing wall | ≥ 1.0× run | "a little faster than walking" |
| Carrying blocks / lifts | stage-specific (they carry Nib); not tied to run speed | N |
| Warning | none for secret traps; ≤ 0.15 s where a tell is part of the design | none |

### 5.6 Camera and play area

The reference shows 32.8 × 18.5 H. Ours shows 21.5 × 9.8 H, and Nib is 72 device px tall against 39. The options below assume that P-S fixes everything above in pt, so the camera choice does not change any physics or ratio in §3:

| Option | World per screen | Nib on the phone | Effect |
|---|---|---|---|
| K · keep zoom 1.0 | 844 × 390 pt (21.5 × 10 H) | 72 px | Shorter stages in time (3.4 s across); difficulty must come from density. No board-size change |
| **M · zoom 0.8 (recommended)** | ≈ 1055 × 488 pt (27 × 12.5 H) | ≈ 58 px | Stage width close to the reference's in time (≈ 4.3 s across); Nib still large and readable on touch. Boards move to 44 × 20 tiles |
| R · zoom ≈ 0.54 | ≈ 1560 × 720 pt (40 × 18.5 H) | 39 px | Exact reference look; small on a phone, with the touch buttons covering more of the play area |

Pixel note: the current scale is already non-integer (1.85 device px per pt, 5.5 px per art px). Zoom 0.8 gives 4.4 px per art px, which is no worse in kind. R1.2 checks shimmer on the phone with nearest filtering.

---

## 6. Re-evaluating P-A

| | P-A (audit §7.1) | P-S | Verdict |
|---|---|---|---|
| Apex | 62 pt (1.59 H) | 64 pt (1.64 H) | P-A was 3 % low; the measured 63–64 is used |
| Air time | ≈ 0.46 s | 0.45 s | Equal within measurement |
| Gravity / jump velocity | 2340 / −540 | 2530 / −569 | P-S fits the measured time to apex (0.225 s) |
| Run | 230–245 | 244 | Within the range; P-S takes the measured value |
| Running jump | ≈ 110 pt | 110 pt | Same |
| Acceleration, deceleration, turnaround | unspecified (kept 0.06 / 0.04 with the decel-first reversal) | 1 frame / 0.08 s / instant | Missing from P-A; measured now |
| Jump cut | kept 0.45 | off | Missing from P-A; the reference has a fixed jump |
| Coyote time / buffer | kept 0.08 / 0.10 | 0.033 / 0.033 | P-A left 5–6 frames of grace, about 3× the reference |
| Collider / hurtbox | unchanged by rule | 24 × 36 / 18 × 30 | P-A left HOLE-02 and the spike mismatch; P-S changes only the collision, for a stated technical reason, and keeps the art |
| Geometry | "reference tile = 2 tiles" | 48 pt module plus step, pit and ceiling rules | P-S makes the rule concrete and lists the stages that break |
| Trap speeds, camera | not covered | §5.5, §5.6 | New |

**Conclusion:** P-A's arc was right because Nib's 39 pt equals the reference's 39 px. It should not be adopted on its own: with P-A alone, a 5-frame coyote time, a 6-frame buffer, a 0.1 s turnaround, a variable jump and the loose collider would keep windows well above the reference's. P-S replaces P-A, P-A2 and P-A3.

---

## 7. Illustration (same scale)

![Character, step, spike set, pit and jump arcs at the same scale: reference, ours now, P-S](research/r1-1/scale_comparison.svg)

[research/r1-1/scale_comparison.svg](research/r1-1/scale_comparison.svg). All shapes are original: boxes and triangles, no reference art. 1 pt = 1 reference px, drawn at 2×. Each panel shows:
- the character box (dashed = sprite, solid = collider);
- a 48 pt step;
- a 48 pt spike set (red outline = our hazard rect);
- a 48 pt pit;
- the standing apex line;
- running-jump arcs centred over the spikes and the pit.

---

## 8. Impact

### 8.1 Engine (R1.2 / R1.3)

- **`PlayerTuning`:** the new values in §5.4.
- **`player.gd`:**
  - the reversal rule (use the acceleration rate when the target is opposite to the velocity);
  - `jump_cut` 1.0;
  - collider and hurtbox from `PlayerTuning` in `player.tscn`.
- **Spikes:** `spikes.gd` `hazard_rect()` (2 pt horizontal inset, 10 pt tall from 2 pt below the tips). Same rule for `hidden_spikes` and sliding hazards.
- **Physics tests:** the physics suite thresholds (apex, air time, run, coyote time, buffer) and the HOLE-02 test (support must end within 3 pt of the visual edge).
- **Validators and bot:**
  - the stage solution scripts (`to x`, `hop`, `wait N` frames) all re-recorded;
  - the 14-frame window rule removed (§6 of the brief);
  - new P-S windows reported per stage.
- **Trap defaults:** `collapse_wave` default speed (the code comment "slower than run speed" goes), `shifting_gap` grind, `collapsing_floor` (HOLE-01), `nervous_floor` (HOLE-03).
- **Camera:** stage scene zoom, the stage bounds and kill plane (y 420 today), and screen-shake amplitude. The HUD and touch controls are on the UI layer and do not depend on the zoom.

### 8.2 Pencil (R2)

- Player components: unchanged.
- Boards: keep the 24 pt grid and add a 48 pt module overlay.
- Annotations: the jump-arc and window overlays are redrawn for apex 64 and distance 110.
- With camera M, board canvases become 1056 × 480 (44 × 20 tiles).
- The user saves with Cmd+S; Claude asks at that point.

### 8.3 The 25 stages (R2–R3)

- Every stage needs new solution timings. Most also need geometry and trap-speed changes, because the audit's upgrades (§6.2 there) are designed under P-S.
- Geometry that changes meaning under P-S:
  - 72 pt steps: 001·3, 003·3, 003·5, 004·4, 004·5;
  - gaps of 72–120 pt: 001·1, 001·5, 005·4, 005·5.

  Each is checked in R2: wall by design, or a needed climb or jump.
- Pits of one module (17 of 23 gaps) and 48 pt steps (14 of 22) already fit the module.
- **Save data:** progress keys are unchanged. Best times become faster under a 48 % higher run speed, so R3 must migrate or reset best times per stage (as planned).

---

## 9. Values that could not be verified

| Value | Why | Plan |
|---|---|---|
| Reference hurtbox | Separating it from the sprite needs many fatal edge probes | The window math assumes hurtbox = visual (the stricter case); P-S stays about 2 frames more lenient |
| Reference spike hazard shape | Same | Same |
| Moving-platform sizes and gaps | None in L1–L5; L6 is Batch 2 | Measure in the Phase 4.2 research, under the new standards |
| Step heights in px | Not re-measured; tile-grid estimate from the L2 S1 notes | R1.2 can measure one if needed |
| Stone-block and pusher speeds (L3) | Not re-measured; notes only | Measure in R1.2 if a stage design depends on it |
| Exact coyote time | ±1 frame of display-latency uncertainty | P-S uses 2 frames, a safe upper bound |
| Reference gravity and take-off speed | Fitted to the measured apex and time, not read | Fitted values reproduce the arc within 1–2 px |
| Our values on the device | Taken from the code (exact); not re-measured today to keep ADB stable | R1.2 re-measures on the OPPO after the change |

---

## 10. Decisions for the user

| # | Decision | Options | Recommendation |
|---|---|---|---|
| D1 | Adopt **P-S** as the physics and scale standard (replacing P-A) | P-S as listed / P-S with changes / keep P-A | **P-S** |
| D2 | Grace and jump control | (a) jump cut off, coyote time and buffer 2 frames each; (b) jump cut off, coyote time 2 frames, buffer 0 (exact reference); (c) keep a mild jump cut (0.6) | **(a)**: matches the reference's feel and leaves 2 frames for touch |
| D3 | Collision sync | (a) collider 24 × 36, hurtbox 18 × 30, spike hazard 10 pt; (b) keep 18 × 33 and fix HOLE-02 only at trap edges | **(a)**: one rule, visual = collision |
| D4 | Spike look | Keep the 12 pt art / new 15 pt art (5 art px, same style) | **Keep 12 pt**; vertical spare is already close (1.46 H vs 1.26 H) |
| D5 | Camera | K (1.0) / **M (0.8)** / R (0.54) | **M**; R1.2's test APK can switch K / M / R so you can choose on the phone |
| D6 | Geometry module | 48 pt module with the step, pit and ceiling rules in §5.2 | **Yes** |
| D7 | Trap speeds | Targets in §5.5 (waves 1.3–1.7× run, sliding pit and creep ≈ 1.35–1.5×, drops 0.25–0.4 s) | **Yes**, tuned per stage in R2 |

After approval, R1.2 builds a physics-only test APK for the OPPO:
- old vs new fixtures;
- test obstacles at reference scale;
- the camera options.

It does not touch the 25 stages until you approve the feel.

---

## 11. Evidence

- Run log: [research/r1-1/attempts.jsonl](research/r1-1/attempts.jsonl) (22 runs, text only). Frame captures stay outside the repo (scratch QaPlay folder); no reference video or images are committed.
- Audit runs used here: `RC-JUMP`, `RC2-L1S1` … `RC2-L1S5` (same day, [WORLD_01_BATCH_01_DIFFICULTY_AUDIT.md](WORLD_01_BATCH_01_DIFFICULTY_AUDIT.md) §10).
- Our values: `player/player_tuning.gd`, `player/player.gd:126-138`, `interactables/spikes.gd:38-48`, `interactables/exit_door.gd:10`, `tools/levels/batch01/l00N.py`.
