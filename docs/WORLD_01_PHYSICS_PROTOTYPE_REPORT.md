# World 01 · R1.2 Physics Prototype Report

Phase 4.1.1, step R1.2. Branch `feat/world-01-difficulty-rework`. Date 2026-12-14.

**Status: test APK ready for the user's own play and judgement.** P-S runs only in the Physics Lab. The 25 production stages still use the current physics, unchanged. Production physics is **not** finalised: the user decides after playing.

Principle (user, R1.2): *physics like the reference, gameplay harder than the reference.* Extra difficulty must never come from imprecise input or wrong collision.

**Update R1.2.1 (2026-12-14):** the reference jump was re-measured frame by frame. Its body (head) rises **58 px** in ≈ 0.43 s, not 64 / 0.45 s: R1.1 tracked the tucked feet of the leap pose. Four arc variants (P-S, P-S2, P-S3, P-S4) are now in the lab; P-S2 (60 / 0.43 s) matches best. See [WORLD_01_PHYSICS_FEEL_REFINEMENT_R121.md](WORLD_01_PHYSICS_FEEL_REFINEMENT_R121.md). The reference values in §3 below are kept as measured in R1.1 and are superseded for the jump arc.

Related: [R1.1 scale and physics report](WORLD_01_GAMEPLAY_SCALE_AND_PHYSICS_REPORT.md) · [Batch 01 difficulty audit](WORLD_01_BATCH_01_DIFFICULTY_AUDIT.md) · [backlog](WORLD_01_POLISH_BACKLOG.md) · [roadmap](DEVELOPMENT_ROADMAP.md).

## Contents

1. [How to play the lab (APK)](#1-how-to-play-the-lab-apk)
2. [Implemented P-S parameters](#2-implemented-p-s-parameters)
3. [Three-way comparison: reference, current, P-S](#3-three-way-comparison-reference-current-p-s)
4. [Collision and HOLE-02](#4-collision-and-hole-02)
5. [Spikes and other objects](#5-spikes-and-other-objects)
6. [Cameras](#6-cameras)
7. [Results per zone](#7-results-per-zone)
8. [R1.1 review: corrections](#8-r11-review-corrections)
9. [Tests](#9-tests)
10. [Remaining differences](#10-remaining-differences)
11. [For the user to judge](#11-for-the-user-to-judge)
12. [Files and scope](#12-files-and-scope)

Evidence labels used in every table:
- **M-dev:** measured on the OPPO CPH1933 (the lab readout or QaPlay frames);
- **M-hl:** measured in the headless engine at a fixed 60 Hz step (test suite 23);
- **E:** estimated or computed;
- **U:** unverified.

---

## 1. How to play the lab (APK)

The debug APK is installed on the OPPO with `adb install -r`. Save, settings and progress are unchanged: the main menu still shows 5 / 200 and Continue LV 006, and Level 001 still shows 82 deaths. The APK is not committed.

**Open the lab:** Main Menu → **DEBUG** (bottom right) → **PHYSICS LAB (R1.2)**.

**In the lab:**
- The normal touch controls apply: ◀ ▶ and jump.
- The **pause** button (top left) opens the options panel. The phone's **Back** key also opens and closes it, and the game pauses while the panel is open.

| Panel row | Options | Default |
|---|---|---|
| PHYSICS | CURRENT · P-S | P-S |
| CAMERA | K 1.0 · M 0.8 · R 0.54 | M 0.8 |
| JUMP BUFFER | 0 FRAMES · 2 FRAMES (P-S only) | 0 |
| SPIKES | 12 PT · 15 PT | 15 |
| ZONE | ◀ n / 14 name ▶ | 1 |
| | RESUME · RESET ZONE · EXIT LAB | |

**What happens when you change something:**
- Every change rebuilds the zone from scratch: Nib is back at the start, the death count is 0 and trap state is reset. No app restart is needed.
- The **restart** button (top right) resets the zone quickly.
- The settings last until the app is closed; they are never saved and they never touch the production save.

**Readout** (top centre, measured live from the engine, in pt with 1 pt = 1 tile/24):
- `speed (top)`: current and highest horizontal speed;
- `slide`: distance from releasing the direction to standing still;
- `jump #n: apex · air · dist · Δy`: the last jump's height, air time, horizontal distance and height change, plus a jump counter. The counter shows whether a coyote or buffered press was accepted;
- `edge (last support)`: when Nib walks off a ledge, how far past the edge the sprite's back edge and the collider's back edge were on the last supported frame. Negative means still over the floor.

The lab is reachable only through the debug launcher, which needs the debug build (`Nav.allowed`). No lab controls appear in the production UI.

## 2. Implemented P-S parameters

File: `player/player_tuning_ps.tres`. Values that are new or changed from Current are in bold.

| Parameter | Current (production) | P-S (lab) | Source |
|---|---|---|---|
| Run speed | 165 pt/s | **244 pt/s** | D1, reference 240–245 px/s |
| Acceleration time | 0.06 s (≈ 4 frames) | **1 frame (0.0167 s)** | D1, reference ≤ 1 frame |
| Release deceleration | 0.04 s | **0.09 s** | D1, reference ≈ 0.10 s |
| Turnaround | move_toward (≈ 0.1 s) | **instant** (`instant_turn`) | D1 |
| Jump velocity | −420 pt/s | **−569 pt/s** | D2 starting value, kept: it hits the target at 60 Hz |
| Gravity | 1130 | **2530 pt/s²** | D2 starting value, kept |
| Max fall | 600 pt/s | 600 pt/s | D2 |
| Air control | full | full | D2 |
| Jump cut | 0.45 (variable height) | **off, 1.0 (fixed height)** | D2 |
| Coyote | 0.08 s (4 frames measured) | **2 frames, frame-exact** (`coyote_frames`) | D2 |
| Jump buffer | 0.10 s | **0 frames** (0/2 toggle, `buffer_frames`) | D2 |
| Auto re-jump while held | no | no | D2 |
| Collider | 18 × 33 | **24 × 36** | D3 |
| Hurtbox | 12 × 27 | **18 × 30** | D3 |
| Spring velocity | — | −957 pt/s (keeps the spring's height ratio) | E |
| Sprite | 30 × 39 pt | 30 × 39 pt, unchanged | D3 |

The new tuning fields (`instant_turn`, `coyote_frames`, `buffer_frames`, `label`) default to the old behaviour, so the production resource is unchanged. A test checks that the production tuning values are identical to the baseline.

The frame-exact coyote and buffer counters exist because a 0.033 s timer is not exactly 2 frames once the timer and physics steps interleave. Counting frames removes that ±1-frame error.

## 3. Three-way comparison: reference, current, P-S

Reference values are from R1.1 (device measurements of the reference game, 1 reference px = 1 pt). Device values use the lab readout or QaPlay (key DOWN and UP injected separately on the phone, ≈ 0.1–7 ms lateness, 60 fps capture).

### 3.1 Movement

| Quantity | Reference (R1.1) | Current | P-S M-hl | P-S M-dev | Match |
|---|---|---|---|---|---|
| Run speed | 240–245 px/s (M) | 165 (M-dev) | 244.0 | **244** | ✔ |
| Acceleration | ≤ 1 frame (M) | ≈ 4 frames (0.06 s) | 1 frame | U (readout shows top speed only) | ✔ hl |
| Release slide | 10–15 px, ≈ 0.10 s (M) | 2.1 pt (M-dev) | 9.0 pt, 6 frames | **9.0 pt** | ≈ (1–6 pt shorter) |
| Turnaround | instant (M) | ≈ 0.1 s | 1 frame | **instant mid-air** (net 4.1 pt, §3.3) | ✔ |
| Apex | 63–64 px (M) | 78.0 (M-dev) | 63.97 | **63.9 / 64.0** | ✔ |
| Air time | 0.45 s (M) | 0.75 s (M-dev) | 27 frames = 0.45 s | **0.45 s** | ✔ |
| Running jump distance | ≈ 110 px (M) | 123.8 (M-dev) | 109.8 | **109.8** | ✔ |
| Jump height variation | none (M) | variable | none | none (hold time does not matter) | ✔ |
| Max fall | ≈ 600 px/s (M) | 600 | 600 | U on device | ✔ hl |
| Coyote | 1–2 frames (M, ±1) | 4 frames (M-hl) | air frames 1–2 jump, 3+ do not | **≈ 2 frames** (§3.2) | ✔ |
| Jump buffer | none (M) | 0.10 s | 0 → only grounded presses; 2 → 2 extra frames | **0: lost ≥ 1 frame early; 2: +1–2 frames** (§3.2) | ✔ |
| Input → screen latency | U | — | — | **75–91 ms** key down → first changed frame (§3.4) | U vs reference |

### 3.2 Coyote and buffer on the device (zone 9 and zone 1)

**Coyote:** run off the zone 9 ledge with jump pressed at a fixed time after the start. Nib leaves the edge at ≈ 2.640–2.647 s (from the frames).

| Jump pressed at | Δ after leaving | Result (`jump #`) |
|---|---|---|
| 2.655 s | ≈ 1 frame | jump (#1, Δy 95) |
| 2.672 s | ≈ 2 frames | jump (#1, Δy 94) |
| 2.689 s | ≈ 3 frames | no jump |
| 2.706 s | ≈ 4 frames | no jump |

**Buffer:** a standing jump, then a second press shortly before landing. The time is from the first press; landing is at ≈ 0.43 s.

| Second press at | Buffer 0 | Buffer 2 |
|---|---|---|
| 0.39 s | lost | lost |
| 0.41 s | lost | lost |
| 0.425 s | lost | **jumps** |
| 0.44 s and later | jumps | — |

The device results agree with the headless frame-exact sweep within the ±1 frame phase uncertainty of injected input.

### 3.3 Mid-air turn (device)

Script: run right, jump, after 0.2 s release right and hold left. Net jump distance **4.1 pt**, against 109.8 pt with no turn. The reversal takes effect on the first frame, as in the reference (full air control, instant turn).

### 3.4 Touch response

What was measured (M-dev): **75–91 ms** from an injected key DOWN to the first captured frame that shows the change (run animation and camera shift). This includes Godot's one-step input delay, the render and the display pipeline. It is QaPlay key injection, not a finger on glass: the touch digitiser's own latency is **U**. adb cannot inject two touches at once, which is why the measurements use key events, and the touch buttons and the keys feed the same input actions. The reference was not measured this way in R1.1, so there is no comparison yet (U).

### 3.5 Input windows (frames at 60 Hz; M-hl sweep, one press per take-off frame)

| Obstacle | Reference (R1.1, E) | Current (M-hl) | P-S (M-hl) | P-S vs reference |
|---|---|---|---|---|
| Spike set 48 wide, 15 pt | ≈ 8 | — | **11** | +3 |
| Spike set 48 wide, 12 pt | — | 25 (production 8 pt hazard) | **11** | — |
| Spike set 96 wide | impossible | ≈ 6 (R1.1 E) | **0, impossible** | ✔ |
| Pit 48 | ≈ 20 | 38 | **24** | +4 |
| Pit 96 | ≈ 9 | ≈ 21 (R1.1 E) | **12** | +3 |
| Pit 120 | — | — | **6** | — |
| Pit 144 | impossible (≈ 131 max) | 4 | **0, impossible** | ✔ |

P-S cuts the current windows roughly in half but stays **3–4 frames more lenient** than the reference estimate (§10).

## 4. Collision and HOLE-02

### 4.1 Edge support (HOLE-02, reproduced and measured)

When walking off a ledge, how far past the edge is each back edge on the last frame Nib is still supported? Negative = still over the floor.

| | Sprite back edge | Collider back edge | First unsupported frame: sprite | Source |
|---|---|---|---|---|
| Reference | ± 2 px | — | — | R1.1 M |
| Current | **−5.92 pt** | +0.08 | −3.17 | M-hl |
| P-S | **−1.14 pt** | +1.86 | +2.93 | M-hl, both directions |
| P-S on the OPPO | **−0.5 pt** | +2.5 | — | M-dev readout, zone 9 |

- **Current (HOLE-02 reproduced, as in the audit):** the collider is only 18 pt wide inside the 30 pt sprite. Support follows the collider, so it ends when the collider's back edge reaches the edge (+0.08 pt). At that moment 5.9 pt of the sprite is still over the floor, and on the next frame Nib drops with 3.2 pt of his drawn body still overlapping the floor. Support is decided by an invisible 18 pt box, not by the body the player sees.
- **P-S:** the collider (24 pt) is the visible body minus the 1-art-px outline on each side. Support ends within 2 pt of the sprite's back edge (last supported −1.1 pt, first unsupported +2.9 pt), inside the reference's ±2 px. Like the reference, Nib stands while any of his body is over the floor and falls as soon as none is. The QaPlay frames ([ledge_support_frames.png](research/r1-2/ledge_support_frames.png), 16 ms apart) show Nib on the floor while the sprite's back edge is over the edge (2612–2629 ms), then falling at 2647 ms.
- **What this means visually:** on the last supported frame almost the whole P-S sprite overhangs the drop (as in the reference), but never all of it, so Nib never stands on air. With Current, Nib can fall while still visibly touching the floor.

### 4.1a Hole width vs collider (new finding, M-hl)

A running Nib (no jump) over a hole in the floor:

| Hole width | Current (18 pt collider) | P-S (24 pt collider) |
|---|---|---|
| 24 pt (one tile) | falls in | **runs over it** |
| 36 pt | falls in | falls in |
| 48 pt (one module) | falls in | falls in |

A collider as wide as the hole always has one side on the floor, so Nib never drops. The reference has no holes narrower than one 48 px tile. **Rule for R2/R3: trap holes and pits are at least one module (48 pt) wide.** **Approved by the user on 2026-12-14**: standard trap holes are ≥ 48 pt (the agreed gameplay module); the physics and the collider are not changed to make Nib fall into 24 pt holes. Some Batch 01 traps open single 24 pt tiles (for example collapse tiles), so this matters for R1.3/R2 before P-S can go to production. Test: `test_hole_width_vs_collider`.

### 4.2 Other collision checks (M-hl unless marked)

| Check | P-S result |
|---|---|
| Feet against the floor | Origin at the feet; floor snap 6 pt. Device screenshots show no gap or sink on flat floors (visual, M-dev) |
| Steps | Climbs 24 and 48 pt; cannot climb 72 (wall) — matches D6. Current climbs 72 |
| Ceiling 96 pt | Bonks: apex limited to 60 pt; jump-blocking corridor works |
| Ceiling 144 pt | Full jump, no contact |
| Slot 48 pt high | Walks through (36 pt collider, 12 pt spare); no snag at the lip |
| Walls | Stops at walls and the world sides in every zone played; a dedicated tunnelling test was not written (4.07 pt per step against 24 pt walls makes it unlikely) — U |
| Mid-air turn | Instant, no collision side effects (device: §3.3) |
| Sprite / collider / hurtbox | Centred on the same axis; collider 24 × 36 inside the 30 × 39 sprite; hurtbox 18 × 30 inside the collider; nothing extends beyond the art |
| Spike visual vs hazard | Hazard rects stepped to the art rows, tip row inset 1 pt; a test checks every hazard rect lies inside the drawn teeth (§5) |
| Invisible death zones | None in the lab: every hazard is drawn, and kill planes are 60 pt below the world |

HOLE-01, HOLE-03, HINT-01 and W01-002 remain for R1.3 (not touched here).

## 5. Spikes and other objects

| Item | Production | Lab (P-S) |
|---|---|---|
| Spike art | 8 × 4 art px → 12 pt teeth | 12 pt (`spike.png`) or **15 pt** (`spike_tall.png`, 8 × 5 art px, rows 2-2-4-6-8) |
| Spike hazard | Rect (3,4) 42 × 8 per set: an 8 pt band, smaller than the art | **Visual hazard**: one rect per art row per tooth; tip row 1 pt inset; always inside the art |
| Sliding spikes (creep) | 12 pt art, old hazard | Same art switch and visual hazard (`SlidingHazard.tall`, `visual_hazard`) |
| Production stages | unchanged | — |

`spike_tall.png` is a prototype asset made by `tools/gen_spike_tall.py`. It is not in Pencil yet: R2 should add it to the design file before production uses it.

Measured effect (M-hl): over a 48 pt set both heights give **11 frames** with P-S. The 3 pt difference does not move the take-off window, because the arc crosses the set's tip height well before the apex. 15 pt is still the D4 default, because it matches the reference art (5 px) and reads better on the phone.

Normalisation of other objects in the lab: door 48 × 48 (reference 48 × 48), blocks and steps in 24 pt multiples on a 48 pt module, moving platform 2–3 modules, spring ledge 168 pt. Trap speeds follow D7 (§7, zones 11–13).

## 6. Cameras

All three switch live from the panel; the switch rebuilds the zone and changes only `Camera2D.zoom` and the limits. The test suite checks that the physics values are identical under K, M and R.

| | Zoom | Visible width | Screenshot (zone 14, P-S) |
|---|---|---|---|
| K | 1.0 | 844 pt (17.6 modules) | [camera_K_zone14.png](research/r1-2/camera_K_zone14.png) |
| M | 0.8 | 1055 pt (22 modules) | [camera_M_zone14.png](research/r1-2/camera_M_zone14.png) |
| R | 0.54 | 1563 pt (32.6 modules) — about the reference's view | [camera_R_zone14.png](research/r1-2/camera_R_zone14.png) |

Device observations:
- **K:** Nib and spikes are largest; the next obstacle appears late (a surprise trap on screen ~1.6 s ahead at full run).
- **M:** balanced; the 15 pt spikes are still clearly readable.
- **R:** shows the most room, like the reference. But Nib is small (≈ 39 px tall on screen) and **the ◀ ▶ buttons cover Nib and the floor at the left edge of the world**. If R is chosen, R2/R3 must keep a clear floor band above the controls, or the camera needs a vertical offset.

## 7. Results per zone

Every zone is checked by the suite to build with Nib standing at the spawn, and zone 6 to kill once and respawn (M-hl). The measurements in zones 2–6 and 8 come from test stages with the same geometry as the lab zone, not from the lab zone itself. M-dev = played on the phone with QaPlay or touch. **U** = trap behaviour not verified by a test: for the user's play.

| # | Zone | Content | Result |
|---|---|---|---|
| 1 | Flat run | 1900 pt floor, module ticks | M-dev: 244 pt/s, slide 9.0, apex 63.9 / air 0.45, running jump 109.8, mid-air turn |
| 2 | Standing and running jumps | Marks at 64 apex and 110 distance | M-hl readout test: apex 64 ± 1, air 0.45, dist 110 ± 4 |
| 3 | Steps 24 / 48 / 72 | Three steps | M-hl (same geometry): 24 and 48 climb, 72 blocks |
| 4 | Spikes 12 / 15 | Fixed sets of each height side by side | M-hl windows 11 / 11; M-dev screenshot [zone4_spikes.png](research/r1-2/zone4_spikes.png) |
| 5 | Spike sets 48 / 96 | One- and two-module sets (height from the toggle) | M-hl (same geometry): 48 → 11 frames, 96 → impossible |
| 6 | Pits 48 / 96 / 120 / 144 | 336 pt floors between | M-hl (same geometry): 24 / 12 / 6 / 0 frames; lab zone: walking in kills once, respawn, HUD count |
| 7 | Consecutive obstacles | Pit, spikes and step in a rhythm | Builds (M-hl); rhythm U |
| 8 | Slots and low ceilings | 48 slot, 96 and 144 ceilings | M-hl (same geometry): slot walkable, 96 bonks, 144 free |
| 9 | Ledge and coyote | 96 pt ledge, then a 120 pit | M-dev: edge −0.5 / +2.5, coyote ≈ 2 frames |
| 10 | Moving platform and spring | Carrier at 120 pt/s, spring, 168 ledge | Builds (M-hl); ride and spring U |
| 11 | Chase wave | Collapse wave at 1.5× run (D7 1.3–1.7×) | Builds (M-hl); fairness U |
| 12 | Moving spikes and blocks | Creep 1.5× run, pusher 1× run, pillar 2× run | Builds (M-hl); fairness U |
| 13 | Surprise traps | Drops with 0.30 s and 0.27 s lead, hidden spikes; no warnings | Builds (M-hl); fairness U |
| 14 | Combined (reference scale) | Mixed run of the above | Builds (M-hl); M-dev camera screenshots; play by the user |

Zones 7 and 10–14 need the user's hands: whether they *feel* fair cannot be shown by a bot.

## 8. R1.1 review: corrections

| R1.1 statement | Finding | Correction |
|---|---|---|
| §5: "above 136 pt is impossible" | Contradicts R1.1's own table (≈ 142). Measured: 120 → 6 frames, 144 → 0; the measured windows extrapolate to a limit of ≈ 144 pt (4.07 pt per frame) | P-S widest pit ≈ **140–144 pt**. 144 pt (3 modules) is impossible but only by about one frame. For a guaranteed "wall" gap use **≥ 168 pt (3.5 modules)** |
| Current coyote "5 frames" | Measured: air frames 1–4 jump, 5 does not | Current coyote = **4 frames** |
| P-S windows 10 / 23 / 11 (spike 48 / pit 48 / pit 96) | Measured 11 / 24 / 12 | +1 frame each: the 24 pt collider plus 2 coyote frames. P-S is +3 to +4 frames vs the reference, not "1–3" |
| Current spike window ≈ 23 | Measured 25 (production 8 pt hazard) | 25 |
| D2 recommendation (a): buffer 2 | The user chose 0 by default with a 0/2 toggle | Implemented as chosen |
| Collider effect on windows | R1.1 attributed leniency to the collider and coyote | Confirmed: the collider is 24 pt against the reference's ≈ 15 px body. A narrower collider (≈ 18) would close ≈ 1.5 frames but brings back the edge-support mismatch of §4 — not changed without the user |

## 9. Tests

New suite `tests/suites/test_23_physics_lab.gd`: **16 tests, 103 checks**.

| Test | What it checks |
|---|---|
| production_tuning_unchanged | Every production tuning value equals the pre-R1.2 baseline |
| ps_run_accel_decel_turn | 244 pt/s; full speed ≤ 2 frames; slide 5–7 frames, 8–14 pt; 1-frame turnaround; full air control |
| ps_jump_arc | apex 64 ± 1, air 0.45 s, running jump 110 ± 2, from the `jumped` signal |
| ps_no_rejump_fall_cap | Holding jump never re-jumps; fall speed capped at 600 |
| coyote_frames | P-S: air frames 1–2 jump, 3+ do not; Current: 1–4 |
| buffer_0_and_2 | Buffer 0: no early press works; buffer 2: two extra frames |
| hole02_edge_support | Last supported frame within 3 pt of the sprite edge (P-S); Current baseline recorded |
| hole_width_vs_collider | Running over 24 / 36 / 48 pt holes, both sets; P-S runs over 24 (§4.1a) |
| steps | 24 / 48 climb, 72 blocks |
| spike_windows | 48 × 12, 48 × 15, 96 × 15 and the production set |
| pit_windows | 48 / 96 / 120 / 144 for P-S, 48 / 144 for Current |
| slots_ceilings | 48 slot walkable; 96 bonk; 144 free |
| visual_hazard_inside_art | Every spike hazard rect inside the drawn teeth, 12 and 15 pt, static and sliding |
| lab_switching_cleanup | Every option switch rebuilds safely: one stage, one player, unpaused, no leaked nodes, camera does not change physics |
| lab_zones_death_respawn | Every zone builds; a death kills once, counts on the HUD and respawns; the panel pauses and resumes; zone arrows keep their rect with a long name |
| lab_readout | Readout apex, air, distance, slide and jump count match the engine |

Runs on this commit:

| Run | Result | Time |
|---|---|---|
| Full suite, fixed step (all 23 suites) | **295 tests, 6131 checks, 0 failed** | 39 s |
| Real time: `01_physics` (production physics) | 9 tests, pass | 32 s |
| Real time: `07_input_edge` | 2 tests, pass | — |
| Real time: `23_physics_lab` (whole suite) | **16 tests, 103 checks, 0 failed** (§9.1) | ≈ 22 min |

Production baseline: no threshold in any existing suite was changed or relaxed. Suite 22 (`hole_audit`) still records HOLE-01 open, as expected before R1.3.

QA notes (per the Phase 4.2 strategy):
- A bot or QaPlay pass proves the numbers, not the feel. Zones 7 and 10–14 are for the user to judge.
- No test ran while the user was playing.
- Device runs used our package only, with guarded screenshots.

### 9.1 Real-time run of suite 23

Targeted real-time run of the new physics suite only (`TEST_TIMEOUT=3600 tools/run_tests.sh --realtime -- --suite=23_physics_lab`). The other suites ran fixed-step; production physics was also run in real time (`01_physics`, `07_input_edge`) earlier in R1.2.

| Test | Checks | Time |
|---|---|---|
| production_tuning_unchanged | 13 | 0 s |
| ps_run_accel_decel_turn | 7 | 1.9 s |
| ps_jump_arc | 5 | 3.3 s |
| ps_no_auto_rejump_and_fall_cap | 2 | 3.7 s |
| ps_coyote_frames | 2 | 35.3 s |
| ps_jump_buffer_0_and_2 | 4 | 10.5 s |
| hole02_edge_support_measured | 8 | 2.8 s |
| hole_width_vs_collider | 2 | 12.4 s |
| steps | 4 | 16.6 s |
| spike_windows | 4 | 263.7 s |
| pit_windows | 5 | 941.7 s |
| slots_and_ceilings | 3 | 4.5 s |
| visual_spike_hazard_inside_the_art | 4 | 0 s |
| lab_switching_and_cleanup | 13 | 2.2 s |
| lab_all_zones_build_and_death_respawn | 22 | 3.0 s |
| lab_readout_matches_measurement | 5 | 1.5 s |

The window sweeps take most of the time because each take-off frame is a separate wall-clock run. The runner's default 900 s overall cap stopped the first attempt partway (no failure); the run was repeated with a 1-hour cap, and no per-test threshold was changed.

### 9.2 Bugs found and fixed during the device pass

| Bug | Fix | Regression check |
|---|---|---|
| Info box covered the HUD's death and restart chips | Centred at the top, shorter lines | Visual (device) |
| Lab slide read 5.7 pt instead of 9.0: it started one step after release | Counts from the last pre-release position, as the reference does from key-up | `lab_readout` slide ≈ 9 |
| Long zone names shrank ◀, so taps on it missed | Arrows at a fixed width; label trimmed with "…" | `lab_zones_death_respawn` arrow rects |
| HUD death chip stayed 0 in the lab | Lab counts deaths per zone build | `lab_zones_death_respawn` |
| Header repeated the buffer ("P-S buf0 · buf 0 f") | Shows "P-S" only | — |

## 10. Remaining differences

0. **24 pt holes do not swallow a running P-S Nib** (§4.1a). Resolved by rule (user, 2026-12-14): trap holes ≥ 48 pt; no physics or collider change.
1. **Windows +3 to +4 frames vs the reference.** Causes: the 24 pt collider (the reference body ≈ 15 px wide), 2 coyote frames, and the unknown reference hurtbox (assumed equal to the art, the strict case). Difficulty must come from level design, not a tighter body (principle above).
2. **Release slide 9 pt vs 10–15 px.** Within one frame of the reference's lower end. It could go to 0.10–0.11 s if the user feels P-S stops too sharply.
3. **Touch latency** is measured only for injected keys on our game (75–91 ms). Finger-to-screen latency and the reference's latency are unverified.
4. **15 pt spike art** is a prototype PNG, not yet in Pencil.
5. **Camera R** collides with the touch controls (§6).
6. **Sprite vs collider width:** the collider is 6 pt narrower than the sprite. Support ends within 2 pt of the sprite edge (inside ±2 px). Side contacts with walls and hazards happen 3 pt inside the sprite's outline.

## 11. For the user to judge

Please play the lab on the OPPO and decide:

1. **Physics:** is P-S the feel you want for all 200 levels? Compare with CURRENT in zones 1, 2, 6 and 14.
2. **Jump buffer:** 0 (reference-exact) or 2 frames (a little touch tolerance)? Try zones 6 and 14 with both.
3. **Camera:** K, M or R? Zone 14 shows the most. Note the controls overlap under R.
4. **Spikes:** 15 pt (default) or 12 pt? Zones 4, 5 and 14.
5. **Fairness of fast traps:** zones 11, 12 and 13 use the D7 speeds (wave 1.5×, creep 1.5×, drops with 0.27–0.30 s lead, no warnings). Do they feel hard-but-fair or unfair?
6. **Edge feel:** zone 9 — does Nib leave the ledge where you expect?
7. **Release slide:** 0.09 s, or slightly longer (0.10–0.11 s)?
8. ~~Hole width rule~~ — decided 2026-12-14: trap holes ≥ 48 pt, collider unchanged.

After your decision: R1.3 (HOLE-01/02/03, HINT-01, W01-002), then R2 Pencil redesign. Production physics is not switched until you confirm.

## 12. Files and scope

Changed or added:
- Player: `player/player.gd` (`apply_tuning`, `_fit_shapes`, frame-exact coyote and buffer, instant turn), `player/player_tuning.gd` (opt-in fields), `player/player_tuning_ps.tres`.
- Hazards: `interactables/spikes.gd` (tall variant, visual hazard), `core/traps/hazard.gd` (extra rects), `traps/sliding_hazard.gd`.
- Art: `art/sprites/props/spike_tall.png` (prototype), `tools/gen_spike_tall.py`.
- Lab: `scenes/debug/physics_lab.gd` / `.tscn`, `lab_zones.gd`, `lab_marks.gd`; launcher button; `Nav` screen `physics_lab` (debug only); i18n `launcher.physics_lab` (en, vi).
- Tests: `tests/suites/test_23_physics_lab.gd`.
- Evidence: `docs/research/r1-2/` (screenshots of our game only, and a text log of 20 QaPlay runs on our game).

Not changed (out of scope): the 25 production stages and their physics, layouts, Pencil, the save and best-time format, backlog items (none closed), R1.3, R2 and Phase 4.2. The L006–L010 research and the Batch 02 checkpoint are kept. No APK, AAB, key or reference video is committed.
