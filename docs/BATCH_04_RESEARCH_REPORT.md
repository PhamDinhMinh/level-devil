# Batch 04 Research Gate report: reference L16–L20 → our Level 016–020

Phase 4.4 (World 01, Batch 04), 2026-12-18. Branch `feat/world-01-batch-04`. This report closes the **Research
Gate** for the owner's review. Nothing is built: gameplay starts only after the Research Gate and the Design Gate.
Rules: [CLAUDE.md](../CLAUDE.md), [LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md),
[GAMEPLAY_DESIGN_RULES.md](GAMEPLAY_DESIGN_RULES.md), [templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

## 1. Summary

- **All 25 reference stages played and genuinely cleared** (Nib enters the door in every clear; no Skip Stage, no
  rewarded ad, nothing bought or installed):
  - **L16–L19 (20 stages): Claude** drove the bot on the OPPO (owner's instruction 2026-12-18), with retries and
    route changes. 96 deaths in the docs (37 / 18 / 24 / 17).
  - **L20 (5 stages): the owner** played (offered after Claude's S1 incident); Claude recorded passively and
    analysed the recording afterwards. 21 deaths.
- **Measured notes**, one per level, with R-IDs, triggers, timings, speeds, solutions, wrong routes, UNKNOWN and
  engine notes: [L16](research/batch04_l16_measured.md), [L17](research/batch04_l17_measured.md),
  [L18](research/batch04_l18_measured.md), [L19](research/batch04_l19_measured.md),
  [L20](research/batch04_l20_measured.md). Field log [research/batch04_field_notes.md](research/batch04_field_notes.md);
  attempt log `research/batch04_attempts.jsonl`; captures [research/batch04_captures.md](research/batch04_captures.md).
- **Reference traps: 119 R-IDs** (L16 33, L17 11, L18 18, L19 25, L20 32), all kept in the proposal (§7).
- **Engine (§6)**: about 70 % of L16–L19 is reuse (stage data only). Three new components carry the batch:
  `BallBody` (L17, 5 stages, L), `PushBlock` (L18 + L20 S4, 6 stages, M + M) and `RotatingBody` (L20, 5 stages,
  L), plus small extensions.
- **Additive proposal (§7)**: one A-ID per stage (25); every one uses a component that exists or that the
  reference traps need anyway.
- **Open**: 69 UNKNOWN items (§8), none blocking the Design Gate; decisions for the owner in §9.

## 2. Map finding: which reference level is ours

Reference L16 is the **last door of Part 1** (the large devil door). Its outro opens the **Part 2 map "LEVEL
DEVIL-er"** (purple), whose doors 1–4 are what we call L17–L20 (screen (226, 478), (325, 420), (378, 335),
(448, 265)). Door 5 (612, 233) is reference L21, outside Batch 04. The mapping "reference Level N = our Level N"
therefore means: our 016 = Part 1 boss door, our 017–020 = Part 2 doors 1–4. The Part 2 doors have **no level
number on screen**; our numbering follows the map order. **The owner confirms this mapping** (§9).

## 3. Method

- **Recording**: QaPlay on the phone (`tools/android/qaplay.py`): Claude's runs are scripted (press / release /
  wait, closed-loop `sync` and `free` steps that wait on live pixels), each run recorded with its key log. The owner's
  L20 play was recorded with `tools/research/recorder.py` (wait-only, no input), 240 s chunks, gzip on the phone.
- **Analysis**: contact sheets, per-frame terrain segments and colour boxes (`tools/research/blobs.py`) in play
  px (screen x − 160), ± 3 px, ± 1 frame. L20 was analysed by five parallel passes, one per stage, on short slices
  of each chunk (no chunk decompressed whole), then cross-checked with the map death counter.
- **Device**: OPPO CPH1933, landscape for every capture; the main app was never touched; QA app not involved.
- **Resources**: video stays in `~/qaplay-runs/batch04/` (≈ 1.0 GB of gzip frames, 1.3 GB in all; never in git
  or a cloud); Mac disk ≥ 11 GB free throughout; Batch 03 data untouched.

## 4. Levels, themes and stages

| Level | Theme (from the reference, fixed) | Stage 1–5 summary |
|---|---|---|
| 016 | Part 1 map, **large devil door** (last node of Part 1). Dark theme: air orange (204, 117, 70), terrain and traps dark brown (46, 20, 8) | S1 corridor: chasing saw, door-guard saw, ceiling teeth wave, teleport block, door jumps to the start + pit · S2 slab over the void: drop piece, pushers, big shove, gap + pillar, door column splits · S3 dots (pickups, bomb, invisible stairs), heli bouncer, trapdoor, ceiling teleport square + moving teleport square chain · S4 jump = gravity flip with vertical wrap, two circling growing saws, five buttons open a door niche · S5 six tiring buttons, door runs to the start, the devil sweeps, door comes back |
| 017 | Part 2 map "LEVEL DEVIL-er", **door 1** (screen 226, 478). Terrain and balls green (114, 156, 34), air mint (151, 229, 215), grey door; no retry caption | S1 ball follows Nib above a bar, two buttons, door slides in · S2 giant ball drops and bounces in place · S3 seven clock-driven ball pistons (two phase groups) + pit tile · S4 three bouncing balls, pop-up spikes, door bounces away · S5 five bouncing balls as stepping stones over a spike floor |
| 018 | Part 2 **door 2** (325, 420). Terrain (87, 150, 117), air (153, 216, 187), grey door | S1 pillar feet pushed into spike pits + sinking floor · S2 pushable bump, stopper + push-back with a slot, chaser block · S3 low-friction pushable climb, bar that shrinks off its stub · S4 pushable nubs into gaps, spike floor with widening then sinking islands, runaway door, retracting ledge · S5 runaway block down a zig-zag, saw wall through terrain, low corridor, teleport stamp |
| 019 | Part 2 **door 3** (378, 335). Inverted green: terrain dark (64, 138, 69), air light (162, 222, 131), grey door | S1 pit fillers that lift, slide and sink · S2 floor pieces rise into ceiling shafts (stopper, self-opening shaft, floor slides back) · S3 one-shot baitable columns, pusher, falling edge · S4 five shafts: real / trapdoor / saw / big buttons, elevator that does not stop · S5 slow elevator with wall teeth and a saw, sinking block, saw from below, timed niches |
| 020 | Part 2 **door 4** (448, 265), last level of World 01. Terrain (58, 105, 85), air (176, 214, 99) | S1 the left wall swings over the room like a lid and crushes; the right door is fake, the real one is uncovered in the wall's foot · S2 the floor is three planks that turn about their centres (the last one teases, then flips fast); open left edge · S3 hinged plank tilts then slides away, square rocks faster and faster then spins, a stub creeps out of the right ledge · S4 pushable ceiling pillar plugs a gap, three 180° flip panels, a plug falls into the lower floor · S5 no floor, lethal cog pegs, one bar carries Nib round the room (slide, lift, steep hold, slide back), a peg slides along the bar, a peg grows into a big saw |

## 5. Reference trap inventory

Every R-ID with its section in the measured notes.

L16 ([measured](research/batch04_l16_measured.md))
- [S1](research/batch04_l16_measured.md#s1-corridor-between-two-stair-pockets-saws-ceiling-teeth-a-teleport-block-a-moving-door-a-pit): R16-1-1 saw A grows from the left wall and chases, parks · R16-1-2 saw B pops by the door, rolls left the whole corridor · R16-1-3 wall saw in the left pocket · R16-1-4 ceiling teeth wave (first pass only) · R16-1-5 concentric-square teleport block → back to the left pocket · R16-1-6 door jumps to the left pocket · R16-1-7 door slides left and a pit opens in its place
- [S2](research/batch04_l16_measured.md#s2-one-long-slab-over-the-void-drop-piece-pushers-a-shove-a-gap-with-a-pillar-a-door-column): R16-2-1 drop piece in front of spawn · R16-2-2 pusher 1 shoves back into the shaft · R16-2-3 big shove (95 px block carries Nib back over a gap) · R16-2-4 slab splits into a gap, lip drops · R16-2-5 pillar rises on the far side · R16-2-6 door column slides right leaving a gap
- [S3](research/batch04_l16_measured.md#s3-dots-pickups-a-bomb-and-invisible-stairs-heli-bouncer-trapdoor-teleport-squares): R16-3-1 dots 1–2 pickups · R16-3-2 dot 3 bomb · R16-3-3 heli bouncer rises to the ceiling spikes · R16-3-4 trapdoor in the platform · R16-3-5 invisible stairs drawn as dots · R16-3-6 ceiling teleport square on step 3 · R16-3-7 moving teleport square in the chasm (real route, 3 hops)
- [S4](research/batch04_l16_measured.md#s4-one-slab-across-the-room-jump--gravity-flip-with-vertical-wrap-two-circling-saws-five-buttons-door-niche): R16-4-1 jump = gravity flip (vertical wrap) · R16-4-2 saw 1 on top · R16-4-3 saw 2 under · R16-4-4 saws grow through the slab · R16-4-5…R16-4-9 buttons 1–5 open the door niche step by step (spikes by buttons 4–5)
- [S5](research/batch04_l16_measured.md#s5-flat-floor-six-buttons-that-tire-nib-a-door-that-runs-to-the-start-the-devil): R16-5-1 tiring buttons (permanent slowdown) · R16-5-2 door runs away and wraps to the start · R16-5-3 devil sweeps from the right · R16-5-4 door comes back to meet Nib

L17 ([measured](research/batch04_l17_measured.md))
- [S1](research/batch04_l17_measured.md#s1-one-room-a-bar-a-ball-that-follows-nib-two-buttons-a-door-that-slides-in): R17-1-1 ball follows Nib, drops on a still Nib · R17-1-2 button 1 removes the bar, spawns button 2 · R17-1-3 button 2 slides the door in
- [S2](research/batch04_l17_measured.md#s2-empty-room-a-giant-ball): R17-2-1 giant ball drops at x ≈ 380 and bounces in place
- [S3](research/batch04_l17_measured.md#s3-two-rows-of-ball-pistons-then-a-pit): R17-3-1 clock-driven ball pistons (3.005 s, two groups) · R17-3-2 pit tile slides open after the pistons
- [S4](research/batch04_l17_measured.md#s4-a-low-alcove-three-bouncing-balls-pop-up-spikes-a-door-that-bounces-away): R17-4-1 three free-bouncing balls (phase differs per attempt) · R17-4-2 two pop-up spikes · R17-4-3 door bounces away round the room · R17-4-4 spike under the door
- [S5](research/batch04_l17_measured.md#s5-two-ledges-over-a-spike-floor-five-bouncing-balls-as-stepping-stones): R17-5-1 five rideable bouncing balls over a spike floor (opposite phase groups)

L18 ([measured](research/batch04_l18_measured.md))
- [S1](research/batch04_l18_measured.md#s1-flat-floor-two-pillars-two-spike-pits): R18-1-1 pillar 1 foot is a pushable block that fills pit 1 · R18-1-2 same for pillar 2 / pit 2 · R18-1-3 sinking floor before pit 2
- [S2](research/batch04_l18_measured.md#s2-slab-with-a-bump-chasm-door-pillar): R18-2-1 stopper + push-back with a slot · R18-2-2 riding the merged block is safe · R18-2-3 chaser block on the second push
- [S3](research/batch04_l18_measured.md#s3-floating-pushable-pieces-over-a-void-a-climb-a-bar-that-slides-away): R18-3-1 low-friction pushable pieces · R18-3-2 pieces creep back / vanish after use · R18-3-3 bar shrinks and slides off its stub
- [S4](research/batch04_l18_measured.md#s4-four-platforms-with-nubs-a-door-that-runs-a-floor-that-turns-to-spikes): R18-4-1 pushable nubs fall into the gaps · R18-4-2 floor turns to spikes, stubs widen into islands · R18-4-3 runaway door to the right ledge · R18-4-4 left ledge retracts · R18-4-5 islands sink
- [S5](research/batch04_l18_measured.md#s5-zig-zag-maze-a-runaway-block-a-saw-wall-a-low-corridor-a-teleport-stamp): R18-5-1 runaway block drops shelf to shelf · R18-5-2 saw wall through terrain, speeds up after the teleport · R18-5-3 low corridor (no jump) with a pit · R18-5-4 teleport stamp back to the start shelf (one-shot)

L19 ([measured](research/batch04_l19_measured.md))
- [S1](research/batch04_l19_measured.md#s1-two-corridors-two-spike-pits-that-fill-and-empty): R19-1-1 pit filler rises · R19-1-2 filler becomes a step, lifts Nib and slides away · R19-1-3 mid-wall block drops into the lower pit · R19-1-4 lower filler sinks under a slow Nib
- [S2](research/batch04_l19_measured.md#s2-straight-corridor-floor-pieces-that-become-elevators): R19-2-1 floor piece rises into its shaft, leaves a hole · R19-2-2 piece 2 + faster stopper · R19-2-3 piece 3 (no stopper) · R19-2-4 piece 4 opens its own shaft · R19-2-5 floor block slides back to refill
- [S3](research/batch04_l19_measured.md#s3-five-platforms-baited-columns-a-pusher-a-falling-edge): R19-3-1 column at the gap's far edge · R19-3-2 one-shot (baitable) · R19-3-3 same at gap 3 · R19-3-4 gap 2 column + pusher · R19-3-5 gap 1: no column, the edge behind falls
- [S4](research/batch04_l19_measured.md#s4-corridor-over-five-shafts-buttons-that-raise-the-door): R19-4-1 real button + elevator · R19-4-2 trapdoor shaft · R19-4-3 saw shaft · R19-4-4 big button lifts the door · R19-4-5 elevator that does not stop
- [S5](research/batch04_l19_measured.md#s5-low-corridors-two-slow-elevators-wall-teeth-saws-niches): R19-5-1 slow elevator · R19-5-2 saw down the left wall · R19-5-3 wall teeth · R19-5-4 sinking block · R19-5-5 saw from below through the block · R19-5-6 timed niches

L20 ([measured](research/batch04_l20_measured.md))
- [S1](research/batch04_l20_measured.md#s1-one-room-the-left-wall-swings-over-like-a-lid-the-right-door-is-fake): R20-1-1 left wall turns clockwise ≈ 24.5 °/s from Nib x ≈ 380 · R20-1-2 fake right door · R20-1-3 real door uncovered in the wall's foot (T + 2.62 s) · R20-1-4 closing slab crushes
- [S2](research/batch04_l20_measured.md#s2-flat-floor-that-is-really-three-turning-planks): R20-2-1 open left edge kills · R20-2-2 P1 turns CCW ≈ 10.4 °/s · R20-2-3 P2 turns CW ≈ 11.9 °/s · R20-2-4 P3 tease then fast flip ≈ 49 °/s · R20-2-5 gaps to the void
- [S3](research/batch04_l20_measured.md#s3-hinged-plank-rocking-square-creeping-stub--cleared-by-the-owner): R20-3-1 hinged plank tilts up · R20-3-2 plank slides away left · R20-3-3 square starts when Nib crosses its centre · R20-3-4 rocking that speeds up · R20-3-5 continuous spin ≈ 55 °/s · R20-3-6 stub creeps out of the right ledge ≈ 16 px/s · R20-3-7 left edge kills · R20-3-8 fall
- [S4](research/batch04_l20_measured.md#s4-two-corridors-a-pushable-ceiling-pillar-three-flip-panels-a-plug-that-falls): R20-4-1 right segment flips into the pit · R20-4-2 pushable pillar plugs the gap · R20-4-3 left segment flips (the way down) · R20-4-4 hole opens, plug falls and settles · R20-4-5 lower segment flips under a Nib on it
- [S5](research/batch04_l20_measured.md#s5-no-floor-six-cog-pegs-one-bar-that-carries-nib-round-the-room--cleared-by-the-owner): R20-5-1 bar tilts and slides right · R20-5-2 a jump is left behind · R20-5-3 lethal cog pegs · R20-5-4 lift and steep hold at the right edge · R20-5-5 jumping off before the swing · R20-5-6 bar lowers and slides left, pegs stick out · R20-5-7 static top-right peg · R20-5-8 mid-top peg slides along the bar · R20-5-9 top-left peg grows into a big saw, vanishes · R20-5-10 door reached only from the bar

### Statistics

Deaths per stage are the counts written in each measured doc (they are the reference for the gate); the attempt log
is the run-level record. Where they differ it is noted.

| Level | S1 | S2 | S3 | S4 | S5 | Sum (docs) | Cleared by | Map counter before → after | Runs in the log |
|---|---|---|---|---|---|---|---|---|---|
| 016 | 4 (a1, a3, a5b teleport, a6c; field notes: 4 + 1 teleport) | 4 | 14 | 10 | 5 | 37 | Claude | UNKNOWN → 602 (Part 2 map after the outro) | S1 12, S2 9, S3 31, S4 12, S5 12 (incl. `l16s5_exit`, `l16_part2`) = 76 |
| 017 | 2 | 1 | 2 | 8 | 5 | 18 | Claude | 602 → 621 (19; one death UNKNOWN) | 3, 3, 4, 10, 8 = 28 |
| 018 | 3 | 2 | 2 + 3 (replay) | 7 | 7 (+ saw-wall deaths between runs) | 24 | Claude | 621 → 650 (first pass) → 653 (replay) | 4, 5, 12 + 4 replay, 14, 15, + `l18r_s1`, `l18r_s2` = 56 |
| 019 | 0 | 4 | 7 | 3 | 3 | 17 | Claude | 653 → 670 | 2, 12, 8, 6, 6 = 34 |
| 020 | 2 (owner) + 1 (Claude, before) | 5 | 7 | 3 | 4 | 21 (owner) | **Owner** (passive recording `l20_owner_c01…c03`) | 670 → 673 (Claude's S1 runs) → 676 → 692 after S5 → after S1 replay UNKNOWN (694 expected) | Claude S1: `l20s1_a1`, `a2` logged, `a3` ×2 and `r1` not ready; owner: 26 attempts in the recording |

Notes on the log:
- L19 S2: the doc counts 4 deaths (a1, a4, a9, a11); the log's `deaths` field sums to 0 because 11 rows stayed
  `pending` (never annotated). Doc value is authoritative.
- L18 S4 rows are split under stage keys `L18S4` (1) and `18.4` (13); L18 S5 under `18.5`; the replay under `18.1`,
  `18.2`, `18.3`.
- L18: 24 deaths in the docs vs 29 + 3 on the counter; the difference is the saw-wall deaths between runs (not
  counted) plus UNKNOWN.

Incidents:
- **L16 S2→S3** (12:48): a TikTok interstitial opened the Play Store; Back ×2 did not leave; relaunching resumed the
  same task (no reset).
- **L18 S3** (15:10–15:14): after `l18s3_a12`, a Paper.io playable ad + AD-FREE offer; two runs "player not ready";
  after closing the offer the game was on S4 without an S3 clear. Suspected: qaplay's caption-less retry tap
  (800, 450) landing on an ad inside the game's activity. No Skip / rewarded ad used knowingly. Fix: the tap needs
  the game's own control outlines at three spots and ≥ 3.5 s on the death screen. Remedy: **L18 replayed from the
  map** (S1, S2 by script, 0 deaths) and **S3 cleared for real** (`l18s3_a16`, 3 deaths).
- **L18 → map** (15:59–16:04): AppLovin playable ad without a close control for 7+ min; the game was force-stopped
  and relaunched from the launcher (no data reset); L18 saved as complete.
- **L20 S1** (before the owner's session): see [research/batch04_l20_measured.md](research/batch04_l20_measured.md) §"Deaths, counter and incidents". `l20s1_a2` left Nib idle at the left wall; two `l20s1_a3` runs "player not ready" (no input), a HUD restart tap, a TikTok ad; then the game was on **S2** with no recorded clear (counter 670 → 673; 2 counts unexplained, as a HUD restart does not count). Re-entering from the map resumes at the stage reached, which is why `l20s1_r1` was "not ready". The owner then played L20 (S2–S5, then S1 by entering L20 again): the research clear of S1 is the owner's. Cause of the pass UNKNOWN.
- **L20, owner's session**: ads after S2 (TikTok; the Play Store page opened several times from taps while closing it), after S3 (Paper.io + AD-FREE offer, closed with X) and after S5; door 5 (L21) entered once by mistake and left from the pause menu (no death). Nothing installed or bought; "Skip >>" was not used.

## 6. Engine: reuse and gaps

Checked against the code on `feat/world-01-batch-04`: `traps/*.gd`, `core/traps/*.gd`, `core/stage/stage.gd`,
`player/player.gd`. Verdicts: **reuse** (current parameters), **extend** (a new option), **new** (a new component).
Size: **S** ≤ 1 day, **M** 2–3 days, **L** ≥ 4 days, tests included.

What the code has today, and what it lacks:
- **Rotation:** no terrain piece or block can rotate. Only the saw art and the hidden-spike sprites set `rotation`.
- **Player-pushed bodies:** none. `MovingBlock` push means the block pushes Nib.
- **Rigid or ball bodies:** none.
- **Room wrap:** `Stage.wrap_room` wraps sides **and** top/bottom.
- **Run speed:** `ControlRule.fire_run_speed` sets an absolute run speed when the rule fires.
- **TriggerZone requirements:** `ANY / GROUNDED / AIRBORNE / JUMP / LANDED / FLOOR / CEILING`, plus `max_speed`,
  `require_dir` and `on_exit`.

### 6.1 Mechanic → component

| Mechanic | Reference stages (R-IDs) | Closest existing component (file) | Verdict | Proposed work | Size |
|---|---|---|---|---|---|
| Saw that grows out of a wall, rolls, parks, sinks into the floor | L16 S1 (R16-1-1, -2, -3) | `SawBlade` steps `rise` / `roll` / `to` / `radius` / `hide`, `behind_terrain` (traps/saw_blade.gd) | reuse | Step lists only | – |
| Ceiling teeth that **extend** along a row at ≈ 450 px/s, then fill the rest | L16 S1 (R16-1-4) | `HiddenSpikes` (pops the whole row at once) (traps/hidden_spikes.gd) | extend | `sweep_speed` / `sweep_dir`: reveal the row tooth by tooth; optional `snap_rest_after` | S |
| Teleport block (concentric squares) that rises or comes down, burst, reappear elsewhere | L16 S1 (R16-1-5), L16 S3 (R16-3-6, -7), L18 S5 (R18-5-4) | `Teleporter`: tile, `exit_feet`, `steps` with `approach` / `use` / `signal`, `travel_time`, `one_shot` (traps/teleporter.gd) | reuse + extend look | Teleporter mechanics fit. It is drawn as a flat rune slab (`_draw`, l. 230), so a **block-size look** (48 px concentric square, ± 3 px pulse) is needed; exit = spawn is just `exit_feet`. VTC: one look for every teleport block | S |
| Door that jumps to the start pocket; door slides and a pit opens | L16 S1 (R16-1-6, -7) | `MovingExit` hops (arc 0 = slide, negative arc = sink) + `CollapsingFloor` / `ShiftingGap` with `fire_with` | reuse | Data only | – |
| Drop piece, trapdoor, slide-open pit tile, edge that drops on a jump | L16 S2 (R16-2-1), L16 S3 (R16-3-4), L17 S3 (R17-3-2), L19 S3 (R19-3-5), L19 S4 (R19-4-2) | `CollapsingFloor` (traps/collapsing_floor.gd), `ShiftingGap`, `TriggerZone` `JUMP` / `AIRBORNE` | reuse | The jump-triggered edge (R19-3-5) is `zone_require = JUMP` on the lip; to verify in a probe | – |
| Pusher that rises and shoves Nib back; big shove; pillar that rises and sinks; chaser block; pusher column | L16 S2 (R16-2-2, -3, -5), L18 S2 (R18-2-1, -3), L19 S3 (R19-3-4) | `MovingBlock` sequence (`start_hidden`, `push`, `lethal`, `crush`, `hide`) (traps/moving_block.gd) | reuse | Data only. The "stopper merges with the bump" of R18-2-1 is two blocks with the same steps | – |
| Slab splits into a gap; door column slides right with the door | L16 S2 (R16-2-4, -6) | `ShiftingGap` / `MovingBlock` + `MovingExit` slide on the same `fire_with` | reuse | Door riding a block = two traps in step; to verify that the door stays aligned (same time and offset) | – |
| Pickups and a bomb with the same look | L16 S3 (R16-3-1, -2) | `Pickup` `COLLECT` / `HAZARD` with `hazard_look` (traps/pickup.gd) | reuse | Design decision: the reference bomb looks the same as the pickups. VTC asks for a lethal look, so Additive must keep a visible tell | – |
| Heli bouncer that rises and then stays | L16 S3 (R16-3-3) | `SpringTrap` steps `to` / `on: approach` (traps/spring_trap.gd) | reuse | Data only | – |
| Invisible stairs drawn as a dot | L16 S3 (R16-3-5) | `HiddenPlatform` `reveal NEVER` / `ON_CONTACT` (traps/hidden_platform.gd) | extend | A "dot" marker look on a hidden cell (reveal = the dot is always there) | S |
| Jump = gravity flip with vertical wrap | L16 S4 (R16-4-1) | `ControlRule.gravity_flip` (traps/control_rule.gd) + `Stage.wrap_room` (stage.gd l. 51–54: top ↔ bottom too) | reuse | To verify on device: flip with wrap through a 48 px slab room (Batch 03 used them separately) | – |
| Two saws bouncing end to end, through the door column, growing over ≈ 12 s | L16 S4 (R16-4-2, -3, -4) | `SawBlade` patrol (+ `start_on_control`, `chain_delay` after `FirstInput`), `radius` step, `behind_terrain` | reuse | A slow `radius` step in parallel with the patrol: to verify that radius steps run during a patrol (today a step stops the patrol) | S |
| Five buttons that open a door niche step by step | L16 S4 (R16-4-5 … -9) | `MovingBlock` `nub` buttons + `hold` steps, niche ceiling as a `MovingBlock` (Batch 03 014·3 / 015·4) | reuse | Data only. Buttons pressed upside down: `TriggerZone CEILING` | – |
| Tiring buttons (run speed steps down for good) | L16 S5 (R16-5-1) | `ControlRule.fire_run_speed` (absolute value on fire), one rule per button | reuse | Six chained rules, or extend with `fire_run_scale` (× per press) to keep it in one node | S |
| Door that runs off one edge and comes in at the other | L16 S5 (R16-5-2), L18 S4 (R18-4-3) | `MovingExit` hops (snap / hide between anchors) | extend | `wrap_hop`: the door leaves through a side and enters from the other while Nib does not wrap; today it can be two hops with a hidden snap | S |
| Devil wall that sweeps the room | L16 S5 (R16-5-3) | `SlidingHazard` / `MovingBlock lethal` | extend | A large jagged lethal shape (new art: VTC) that slides at ≈ 125 px/s with a slanted front; mechanics are a slide | M (art) |
| Door comes back to meet Nib | L16 S5 (R16-5-4) | `MovingExit` hop on a trigger | reuse | Trigger UNKNOWN (Nib x or the devil): pick one in the Design Gate | – |
| **Ball body**: solid disc, kills when it lands on Nib; follow-Nib-and-drop; giant drop; clock pistons with phase groups; free bounce with wall reflection and ball–ball collision; rideable vertical bouncer | L17 S1–S5 (R17-1-1, R17-2-1, R17-3-1, R17-4-1, R17-5-1) | none (`FallingBlock` is a box falling once; `SawBlade` has `rideable` caps and `fall` but no bounce) | **new** | `BallBody`: circle collider (solid top and sides, crush on fall), modes `follow_x` / `drop` / `piston(period, phase)` / `bounce(vx, apex, reflect, collide)` / `rider` | L |
| Bar that thins and vanishes; button appears and slides | L17 S1 (R17-1-2) | `MovingBlock` `size` step + `hide`; nub button | reuse | Data only | – |
| Door slides in from the wall | L17 S1 (R17-1-3) | `MovingExit` (slide, `constant speed`) | reuse | – | – |
| Pop-up spikes on a position trigger; spike under the door | L17 S4 (R17-4-2, -4) | `HiddenSpikes` | reuse | – | – |
| Door that bounces round the room like the balls | L17 S4 (R17-4-3) | `MovingExit` (arcs only between anchors) | extend | Mount the door on a `BallBody` (door rides the body) | M (after BallBody) |
| **Player-pushed block**: moves with Nib at run speed, falls into a gap, settles flush | L18 S1 (R18-1-1, -2), L18 S2 bump, L18 S4 nubs (R18-4-1) | none (`MovingBlock` pushes Nib, never the other way; `player.gd` has no push contact) | **new** | `PushBlock`: kinematic block that Nib's side contact moves; gravity when unsupported; settles on terrain; per-life reset | M |
| Low-friction pieces that slide on, stop against each other, creep back after use; erosion | L18 S3 (R18-3-1, -2) | none | **new** (on `PushBlock`) | `friction`, `jump_kick`, `creep_back_speed`, `erode_after`; block-to-block stop | M |
| Bar resting on a stub that shrinks and slides, falls when unsupported | L18 S3 (R18-3-3) | `MovingBlock` `size` + move | extend | Needs "falls when its end leaves the support": `PushBlock` gravity, or a scripted step with the measured time | S–M |
| Sinking floor when Nib stops | L18 S1 (R18-1-3) | `CollapsingFloor` / `MovingBlock` with `TriggerZone GROUNDED + max_speed` | reuse | Data only | – |
| Whole floor turns to spikes; stubs widen into islands; islands sink; ledge retracts into the wall | L18 S4 (R18-4-2, -4, -5) | `HiddenSpikes` (long row), `MovingBlock` `size` step, sink step, behind-terrain slide | reuse | Data only | – |
| **Runaway block** that flees ahead of Nib and drops shelf to shelf | L18 S5 (R18-5-1) | none | **new** (`PushBlock` mode) | `flee`: keeps a gap ahead of Nib at his speed, falls off shelf ends | M |
| Saw wall that moves through terrain and changes speed on an event | L18 S5 (R18-5-2) | N × `SawBlade` `to` steps at `speed`, behind terrain | reuse / extend | Many saws in step = one `fire_with` group; speed change on an event = a second step held on a signal, to verify (`SawBlade` has no `hold` key today) | S |
| Low corridor (no jump) | L18 S5 (R18-5-3) | geometry | reuse | – | – |
| Pit filler that rises, lifts Nib, slides; mid-wall block drops into a pit; filler that sinks under a rider | L19 S1 (R19-1-1 … -4) | `MovingBlock` sequence, `carry`, `switch_rect` (riding) | reuse | Data only | – |
| Floor piece rises into a shaft and out of the screen (hole left), faster stopper, ceiling opens, floor slides back | L19 S2 (R19-2-1 … -5) | `MovingBlock` (rise, carry) + `Stage.kill_top_y` | reuse | To verify: a block that carries Nib above the room is a death by `kill_top_y`, not a crush | – |
| One-shot baitable column at a gap's far edge | L19 S3 (R19-3-1, -2, -3) | `MovingBlock` with `trigger_rect` in the gap's airspace, `zone_require AIRBORNE`, one run per life | reuse | Data only (MovingBlock fires once per life) | – |
| Button + elevator that raises the door; elevator that does not stop; saw down a shaft on a timer | L19 S4 (R19-4-1 … -5) | `MovingBlock` hold/carry, `MovingExit` rise (constant speed), `SawBlade` `timer_trigger_rect`, `kill_top_y` | reuse | Data only | – |
| Slow elevator, wall teeth that pop out at a height, saw through a sinking block, timed niches | L19 S5 (R19-5-1 … -6) | `MovingBlock`, `HiddenSpikes` wall column (`wall_dir`), `SawBlade` behind terrain, `MovingBlock` niches with `wait` | reuse | Teeth fired by the elevator's step: `fire_with` + `step_started` | – |
| **Rotating terrain**: a slab that swings over the room and crushes (pivot off the body); planks turning about their centres at constant speed; a two-phase plank (tease, then fast flip); a hinged plank; a square on a rocking-then-spinning schedule; 180° flip panels that return flat; a bar on a path of tilts, lifts and slides that carries Nib | L20 S1 (R20-1-1, -3, -4), S2 (R20-2-2 … -4), S3 (R20-3-1 … -5), S4 (R20-4-1, -3, -5), S5 (R20-5-1, -4, -6) | none (no terrain piece rotates; `MovingBlock` only translates and resizes) | **new** | `RotatingBody`: rigid body with a pivot anywhere, an angular-velocity schedule (constant, piecewise with reversals, flip-and-return), optional translation legs and holds, collision that follows the angle, carries Nib, crushes against terrain, may pass through static terrain; started by `TriggerZone`; per-life reset; VTC: no seam or wobble before it moves | L |
| Pushable ceiling pillar that drops into a gap and sinks to plug it | L20 S4 (R20-4-2) | `PushBlock` (new for L18) | extend | "drop into slot and sink" state | S |
| Floor piece slides open, the object resting on it falls and settles flush | L20 S4 (R20-4-4) | `MovingBlock` / `ShiftingGap` + `MovingBlock` fall step | reuse | Two timed steps from one trigger | – |
| Hidden real door inside moving terrain; fake door | L20 S1 (R20-1-2, -3) | `FakeExit`, `MovingExit` (static), terrain covers it | reuse | Draw order: the door under the `RotatingBody` | – |
| Stub that grows out of a ledge on a timer | L20 S3 (R20-3-6) | `MovingBlock` `size` step | reuse | Start on a signal from the square's schedule | – |
| Cog pegs (lethal, terrain colour); peg that grows into a big saw and vanishes | L20 S5 (R20-5-3, -7, -9) | `SawBlade` (static, `radius`, `hide`) | reuse + art | Cog art in the terrain colour (VTC: one look for every lethal peg) | S (art) |
| Hazard that rides a moving platform and slides along it | L20 S5 (R20-5-8) | none (`SawBlade` patrols in world space) | **new** (small) | `SawBlade` option `ride: <body>`: steps in the body's frame | M |
| Open screen edge kills; fall out of the bottom kills | L20 S2, S3 (R20-2-1, R20-3-7), S4, S5 | `Stage.open_sides`, kill bounds | reuse | – | – |

### 6.2 New components, ranked by how many stages need them

1. **`PushBlock`** (player-pushed kinematic block; modes: plain, low friction + creep back, flee). Needs: L18 S1,
   S2, S3, S4, S5, i.e. **5 stages**. Size **M + M**.
2. **`BallBody`** (circle body: follow-drop, giant drop, clock piston, free bounce with reflection, rideable;
   the door can ride it). Needs: L17 S1–S5, i.e. **5 stages**. Size **L**.
3. **`RotatingBody`** (pivot anywhere; angular-velocity schedule: constant, reversals, flip-and-return; translation
   legs with holds; collision follows the angle; carries Nib, crushes). Needs: L20 S1, S2, S3, S4, S5, i.e. **all 5
   L20 stages**. There is no rotation support in the engine today. Size **L**. Plus a small `SawBlade` `ride`
   option (hazard that moves in a platform's frame) for L20 S5 (M).
4. **Extensions** (S each): `HiddenSpikes.sweep`, Teleporter block look, HiddenPlatform dot look,
   `MovingExit.wrap_hop`, `ControlRule.fire_run_scale`, `SawBlade` radius-during-patrol and held step, Devil
   sweep art (M, art).

Everything else in L16–L19 (≈ 70 % of the R-IDs) is **reuse**: data in the stage specs. In L20 the reuse is the
triggers, the stub, the saw pegs, the doors and the kill bounds; every stage still needs `RotatingBody`.

## 7. Reference-first, Additive Difficulty Upgrade proposal

Nothing here is built. Rules: [GAMEPLAY_DESIGN_RULES.md](GAMEPLAY_DESIGN_RULES.md) §1
(every R-ID kept 100 %, in order, same trigger, behaviour, direction, relative speed and timing; additions come
before, between or after them) and Visual Trap Consistency (no tell before an added trap moves: no `shake`, crack,
wobble or early cue; `pre_motion_tells` stays off; suite 27). Reference sources: `research/batch04_l16…l19_measured.md`.

- **R rows** = reference traps, status RETAINED. Every reference UNKNOWN stays UNKNOWN in the spec. An addition never
  settles a reference UNKNOWN by assumption.
- **A rows** = ours, status ADDED. Positions and times are first proposals; each one is tuned in the spec so that its
  window is ≥ the tier floor (suite 19 windows, `tolerance_probe`), it gives no bypass (feasibility probe) and no
  softlock (stop/hold-run probe).
- The **Component** column names the closest existing engine part (Batch 01–03), or says **new**.
- **Tier** is a proposal; the owner confirms it by play.

World 01 curve: L16 is the Part 1 boss door (the devil), so it gets the heaviest additions in Part 1. L17–L19 open
Part 2 with one new material per level: balls, pushable pieces, moving terrain. L20 is the World 01 finale and ends above L19.

---

### Level 016 (reference L16: boss door of Part 1, dark theme)

#### 016·1 · corridor chase, teleport block, door that jumps (tier D5)

Why harder: in the reference, the walk back to the door after the teleport is free; ours sends saw A out again, so
the second crossing is a race too.

| ID | Reference logic / addition | Component | Status |
|---|---|---|---|
| R16-1-1 | Saw A grows out of the left wall at Nib x ≈ 306–326, chases at ≈ 270 px/s, parks at 714–760, sinks when B rolls | SawBlade (grow, roll, park) | RETAINED |
| R16-1-2 | Saw B pops by the door at Nib x ≈ 840, stands ≈ 0.8 s, rolls left ≈ 214 px/s down the corridor, parks at 231–280 | SawBlade (pop-up, roll) | RETAINED |
| R16-1-3 | Wall saw grows out of the left wall when B parks; B and the wall saw vanish ≈ 0.85 s later | SawBlade | RETAINED |
| R16-1-4 | Ceiling teeth wave from x 234 rightward ≈ 450 px/s at Nib x ≈ 720 (first time only); kill UNKNOWN | HiddenSpikes (wave) / CollapseWave | RETAINED |
| R16-1-5 | Concentric-square block rises at 1052–1094 (Nib ≈ 940): touch = teleport to the left pocket mouth | Teleporter | RETAINED |
| R16-1-6 | Door jumps to the left pocket when Nib reaches ≈ 1117 | MovingExit | RETAINED |
| R16-1-7 | Running left (≈ 217–234), the door slides 49 px into the wall end and a pit opens at its old place | MovingExit + CollapsingFloor | RETAINED |
| A16-1-1 | 1.2 s after Nib reappears from the teleport, saw A grows again out of the left wall and chases at the same speed. It parks at 714–760 as in R16-1-1 and sinks when the door jumps (R16-1-6). Margin ≈ 1.3 s: a stop after the teleport kills | SawBlade (second life of A: grow, roll, park, sink on a signal) | ADDED |

Effect: the teleport surprise is followed at once by a chase, so the player has no time to think on the second
crossing. Risk: catch maths must hold for the slowest legal route. With A parked, the corridor is blocked until the
door jumps, so A must sink on R16-1-6, or the run back left is a softlock. Wrong route to add: stop after the
teleport.

#### 016·2 · slab over the void, pushers, shove, gap and pillar, door column (tier D5)

Why harder: the reference's second walk right, after the big shove, is free up to the gap; ours puts a second,
jumpable pusher in it.

| ID | Reference logic / addition | Component | Status |
|---|---|---|---|
| R16-2-1 | Drop piece in front of spawn falls when Nib starts walking | CollapsingFloor | RETAINED |
| R16-2-2 | Pusher 1 rises (49 px) right of the landing spot and slides left, shoving Nib into the shaft | MovingBlock (rise, slide, push) | RETAINED |
| R16-2-3 | Big shove (≈ 95 px, ≈ 430 px/s) carries Nib back; shaft closes, a gap opens under him and closes; once per life | MovingBlock + ShiftingGap | RETAINED |
| R16-2-4 | Gap 857–951 opens at Nib ≈ 740; the left lip drops ≈ 0.4 s later and returns ≈ 1.6 s later | ShiftingGap + CollapsingFloor | RETAINED |
| R16-2-5 | Pillar rises at the gap's far side 0.4 s after Nib reaches the lip; retracts by ≈ 1.08 s | MovingBlock (rise, sink) | RETAINED |
| R16-2-6 | Door column slides right ≈ 45 px at Nib ≈ 1097, opening a 46 px gap | MovingBlock (slide) | RETAINED |
| A16-2-1 | After the big shove has parked, a second pusher (49 px, as R16-2-2) rises at x ≈ 640 when Nib's right edge passes ≈ 590 on his second walk right, and slides left. A hop on sight clears it; walking on is shoved back to ≈ 140 | MovingBlock (start_hidden, rise, slide, push; no shake) | ADDED |

Effect: the "safe" walk after the shove becomes a second reaction test, and it lies just before the lip and pillar
timing. Risk: the shove must never drop Nib into the void. The slab is continuous there once R16-2-3's gap has
closed, so A16-2-1 must not fire while that gap is open. Wrong route to add: walk on into it.

#### 016·3 · dots and bomb, heli, trapdoor, invisible stairs, teleport chain (tier D5)

Why harder: the reference has one bomb disguised as a pickup; ours adds a second disguised bomb on the platform,
where the player has learned to trust the trapdoor timing.

| ID | Reference logic / addition | Component | Status |
|---|---|---|---|
| R16-3-1 | Dots 1 and 2 are pickups (no effect) | Pickup | RETAINED |
| R16-3-2 | Dot 3, same look, is a bomb | Pickup (`HAZARD`, pickup look: VTC decision) | RETAINED |
| R16-3-3 | Heli bouncer rises ≈ 100 px/s for ≈ 3.5 s then stays; bounces Nib ≈ 117 px; ceiling spikes while rising | SpringTrap + MovingBlock (rider) | RETAINED |
| R16-3-4 | Trapdoor 614–666 opens at Nib ≈ 580–600 | CollapsingFloor | RETAINED |
| R16-3-5 | Six dots on the platform are solid invisible stair cells | HiddenPlatform | RETAINED |
| R16-3-6 | Ceiling square drops onto step 3's only way on and stays; touch = teleport to under the platform | Teleporter | RETAINED |
| R16-3-7 | Moving teleport square crosses the chasm ≈ 158 px/s; each touch teleports Nib a hop ahead (exit rule UNKNOWN) | Teleporter (moving) | RETAINED |
| A16-3-1 | A fourth dot, the same look as dots 1–3, sits on the platform between the heli landing and the trapdoor trigger (x ≈ 520): a bomb. Placement is tuned so that one hop clears it and lands before the trapdoor's trigger, or one long hop clears both | Pickup `HAZARD` (as R16-3-2) | ADDED |

Effect: the bomb lesson comes back where the player feels safe, and the trapdoor jump becomes a two-decision run.
Risk: window between the bomb and the trapdoor; must not make the heli landing unsafe. Wrong route to add: walk
into the dot.

#### 016·4 · gravity flip with wrap, two growing saws, five buttons (tier D5)

Why harder: buttons 4 and 5 are guarded by spikes in the reference, button 3 is not; ours guards it too, so the
straight flip down from the column is no longer free.

| ID | Reference logic / addition | Component | Status |
|---|---|---|---|
| R16-4-1 | Jump = gravity flip with vertical wrap; air steering | ControlRule (gravity flip) + `wrap_room` | RETAINED |
| R16-4-2 | Saw 1 on top from ≈ 0.6 s after the first input, ≈ 224–235 px/s, bounces for the whole stage | SawBlade (patrol) | RETAINED |
| R16-4-3 | Saw 2 under the slab from ≈ 1.3 s, ≈ 228 px/s | SawBlade (patrol) | RETAINED |
| R16-4-4 | Both saws grow (≈ 60 → 95 px by ≈ 12 s) and then kill through the 48 px slab | SawBlade (grow) | RETAINED |
| R16-4-5 | Button 1 (bump under the slab): niche opens behind a column, button 2 rises | MovingBlock nub buttons + `hold` steps (as 014·3 / 015·4) | RETAINED |
| R16-4-6 | Button 2: niche ceiling 240 → 191, button 3 rises under the slab | as above | RETAINED |
| R16-4-7 | Button 3: ceiling 191 → 146, button 4 + three spikes on top | as above + HiddenSpikes | RETAINED |
| R16-4-8 | Button 4: ceiling 146 → 97, button 5 between two spike rows under the slab | as above + HiddenSpikes | RETAINED |
| R16-4-9 | Button 5 opens the niche to the top; fall through the wrap into the door | as above | RETAINED |
| A16-4-1 | When button 3 rises (R16-4-6), two spikes rise with it under the slab, just left of it (x ≈ 1218–1258): only a straight flip from the column lands on the button; a drifted flip dies | HiddenSpikes (fired by the button-2 signal, no tell) | ADDED |

Effect: all three later buttons now need an exact landing, which matches the reference's own escalation from button
3 to button 5. Risk: Nib must still be able to walk away from button 3 to the left under the slab, so the spikes
must leave a path, for example by being on the slab's underside only where Nib lands, not on the walk. Check against
the grown saw timing.

#### 016·5 · tiring buttons, door that runs, the devil, door that comes back (tier D5)

Why harder: in the reference, the door that comes back is the end; ours makes it hop once more, as a last
deception with the devil behind.

| ID | Reference logic / addition | Component | Status |
|---|---|---|---|
| R16-5-1 | Six floor bumps each slow Nib for good (245 → ≈ 47 px/s); a jump does not avoid them | ControlRule `fire_run_speed` (one rule per bump; extend `fire_run_scale`, S) | RETAINED |
| R16-5-2 | Door runs right ≈ 470 px/s at Nib ≈ 1150–1165, wraps to the left of spawn; bumps vanish | MovingExit (wrap) | RETAINED |
| R16-5-3 | Devil sweeps in from the right ≈ 6.8 s later at ≈ 125 px/s | SlidingHazard / MovingBlock `lethal` (extend: devil art, M) | RETAINED |
| R16-5-4 | Door slides back right ≈ 130 px/s to meet Nib (trigger UNKNOWN) | MovingExit | RETAINED |
| A16-5-1 | When Nib is ≈ 40 px from the door after R16-5-4, the door hops 48 px left once more (MovingExit extra anchor, no tell); Nib must walk on ≈ 0.8 s more | MovingExit (one extra hop) | ADDED |

Effect: a final "you thought it was safe" beat at the boss door. Risk: the devil's distance at the door is not
measured (a9 video), so it is **UNKNOWN**. Tune A16-5-1 only after measuring it, and keep the margin ≥ the tier
floor. If the margin is too small, drop the hop and propose another addition.

---

### Level 017 (reference L17, Part 2 door 1: green balls)

Shared need: a **ball body**, solid on top and sides, that kills when it lands on Nib, plus its motions. It is
**new** and the reference needs it anyway. Every A row below reuses it or an existing part.

#### 017·1 · bar, a ball that follows Nib, two buttons, door slides in (tier D4)

Why harder: the reference has one follower; ours adds a second, lagging one after button 2, so a reversal under the
balls is punished.

| ID | Reference logic / addition | Component | Status |
|---|---|---|---|
| R17-1-1 | Ball tracks Nib's x above the bar; once the bar is gone it drops on a still Nib | **new** (ball: follow + drop) | RETAINED |
| R17-1-2 | Button 1 (left): bar thins and vanishes over ≈ 6 s; button 2 slides in at the right | DisappearingPlatform + MovingBlock | RETAINED |
| R17-1-3 | Button 2: the door slides in from the left wall (≈ 270 px/s) to 377–423 | MovingExit | RETAINED |
| A17-1-1 | When button 2 is pressed, a second ball drops in from the ceiling at the right and follows Nib's x with a ≈ 0.5 s lag; it drops on a still Nib too | as R17-1-1 (second instance, lag parameter) | ADDED |

Effect: the run back to the door has two threats, out of step with each other. Risk: two balls must not trap Nib
between them at the left wall. Keep the door at least one ball width from the wall.

#### 017·2 · giant bouncing ball (tier D4)

Why harder: the reference run under the rising ball is flat; ours adds one jump inside it.

| ID | Reference logic / addition | Component | Status |
|---|---|---|---|
| R17-2-1 | Giant ball drops at Nib's right edge ≈ 380 (position only), lands 1.37 s later, then bounces in place every ≈ 2.14 s (apex bottom y ≈ 286) | **new** (giant ball: drop + fixed bounce) | RETAINED |
| A17-2-1 | A 12 px pop-up spike (as L17 S4) appears at x ≈ 900 when Nib's right edge passes ≈ 860 during the run under the ball | HiddenSpikes (pop, no tell) | ADDED |

Effect: the player has to jump while timing the bounce. A jump keeps air speed, so the run still fits the window.
Risk: the jump apex must stay below the ball's bottom at that moment (head ≈ 394 vs ball ≥ 286 at apex; check the
timing on the way down).

#### 017·3 · clock-driven ball pistons, pit tile (tier D5)

Why harder: the reference crossing has one stop decision and one pit; ours adds a tile that opens inside the piston
row, so a jump has to be fitted into the clock.

| ID | Reference logic / addition | Component | Status |
|---|---|---|---|
| R17-3-1 | Seven ball pistons, period 3.005 s, groups A/B half a period apart; deadly ≈ 0.15 s per period | **new** (ball piston, clock, phase groups) | RETAINED |
| R17-3-2 | Pit tile after the last column slides open at Nib's right edge ≈ 834 (also when airborne) | ShiftingGap / CollapsingFloor | RETAINED |
| A17-3-1 | A second sliding tile (49 px) under column B1 or B2 opens when Nib's right edge reaches ≈ 30 px before it. He must hop it between that column's hits | ShiftingGap (as R17-3-2) | ADDED |

Effect: the "walk + one stop" plan needs a hop at the right phase. Risk: a hop raises Nib's head into the ball lane
for longer, so recompute the safe phase from R17-3-1's measured hits and keep the window ≥ 8 f.

#### 017·4 · alcove, three bouncing balls, pop-up spikes, door that bounces away (tier D5)

Why harder: the reference dash has two spike jumps; ours adds a third, fired by the door's launch, inside the same
dash.

| ID | Reference logic / addition | Component | Status |
|---|---|---|---|
| R17-4-1 | Three balls bounce ≈ 107 px/s, reflect off walls and each other; phase differs per attempt | **new** (free bouncing balls) | RETAINED |
| R17-4-2 | Two pop-up spikes at Nib's right edge ≈ 386: x 203–214 (behind) and 586–597 (ahead) | HiddenSpikes | RETAINED |
| R17-4-3 | Door bounces away round the room like a ball at Nib ≈ 663–686 | MovingExit / **new** (bouncing door) | RETAINED |
| R17-4-4 | Spike under the door's place | HiddenSpikes (revealed) | RETAINED |
| A17-4-1 | A third 12 px pop-up spike at x ≈ 780, fired by the door's launch (R17-4-3) | HiddenSpikes (signal trigger) | ADDED |

Effect: three jumps in one dash while balls cross. Risk: random ball phase plus one more jump. Check with the
reactive bot that the success rate stays above the D5 floor. Spikes must not appear under a landing from the 586
jump.

#### 017·5 · spike floor, five bouncing stepping balls (tier D5)

Why harder: in the reference, the last hop from A3 lands on a whole ledge; ours drops the ledge's front edge, so the
last hop has to be a full one.

| ID | Reference logic / addition | Component | Status |
|---|---|---|---|
| R17-5-1 | Five balls bounce vertically (period ≈ 3.07 s, A/B opposite phase); tops and sides solid, rideable | **new** (rideable bouncing ball) | RETAINED |
| — | No hidden floor under the gap (spikes) | Hazard | RETAINED |
| A17-5-1 | When Nib leaves ball A3, the right ledge's front 48 px (951–999) drops away, so the last hop must land at x ≥ 1000 | CollapsingFloor (trigger: airborne over the gap past A3) | ADDED |

Effect: the last hop of the ride needs a full hop, at the end of a long ride. Risk: the A3 apex hop measured
≈ +120 px. Tune the drop width so a full hop from the apex lands with ≥ 8 f margin. It must never drop under a Nib
already standing on it.

---

### Level 018 (reference L18, Part 2 door 2: pushable pieces)

Shared need: a **Nib-pushable block** (MovingBlock today pushes Nib, not the reverse) with low friction, falling into
gaps and stopping against other pieces. It is **new** and the reference needs it anyway.

#### 018·1 · two pillar feet pushed into spike pits, sinking floor (tier D4)

Why harder: the reference's wait before pit 1 is free (0.9 s); ours makes the floor sink there too, so both waits are
timed.

| ID | Reference logic / addition | Component | Status |
|---|---|---|---|
| R18-1-1 | Pillar 1's foot slides with Nib, falls into pit 1 flush right, leaving a gap on the left | **new** (pushable block) | RETAINED |
| R18-1-2 | Same with pillar 2 / pit 2 | **new** (pushable block) | RETAINED |
| R18-1-3 | Floor left of pit 2 sinks ≈ 0.1 s after Nib stops (≈ 50 px/s), revealing spikes | CollapsingFloor (sink) + HiddenSpikes | RETAINED |
| A18-1-1 | The floor left of pit 1 also sinks after Nib stops, with a longer delay (≈ 0.6–0.7 s, tuned so block 1 has settled before the jump is needed) | as R18-1-3 (second instance) | ADDED |

Effect: the first push is no longer followed by a free wait. Risk: block 1 needs ≈ 0.9 s to settle, so the delay plus
the sink time must leave a window ≥ the tier floor; probe a "stop and wait" route.

#### 018·2 · bump with stopper and push-back, chaser block, chasm (tier D5)

Why harder: the reference jump from the bump to the door pillar is a plain jump; ours raises a stopper on the
pillar's edge as Nib rides the bump, echoing R18-2-1.

| ID | Reference logic / addition | Component | Status |
|---|---|---|---|
| R18-2-1 | First push: stopper pops at 711–760, bump and stopper slide back left, a slot opens behind Nib and closes ≈ 1 s later | **new** (pushable) + MovingBlock + ShiftingGap | RETAINED |
| R18-2-2 | Riding the merged block is safe; it stops at 423–563 | as above | RETAINED |
| R18-2-3 | Second push to the slab edge: a chaser block runs right ≈ 300 px/s | MovingBlock (rise, run) | RETAINED |
| — | Bump pushed past 952 falls into the chasm | **new** (pushable, fall) | RETAINED |
| A18-2-1 | When Nib stands on the bump overhanging the chasm, a 48 px stopper rises on the pillar's left edge (1096–1144) to 48 px above its top: the jump to the pillar must clear it | MovingBlock (start_hidden, rise; no tell) | ADDED |

Effect: the final jump needs height and length, from a sliding bump. Risk: jump 94 high / 126 long vs a 48 px rise;
check that the take-off spot range on the overhanging bump gives ≥ 8 f.

#### 018·3 · low-friction climb, bar that shrinks off its stub (tier D5)

Why harder: ours adds one more low-friction piece to the climb, as the rules' "add more sections".

| ID | Reference logic / addition | Component | Status |
|---|---|---|---|
| R18-3-1 | Low-friction pushable pieces slide and stop against the next piece | **new** (low-friction pushable) | RETAINED |
| R18-3-2 | Pushed pieces creep back; after the climb most pieces are gone (cause UNKNOWN) | **new** | RETAINED |
| R18-3-3 | Bar on a separate stub shrinks and slides right; falls off once its right end passes x 377; side contact shoves it | **new** (bar on stub) | RETAINED |
| A18-3-1 | One more low-friction piece between the step and the block (the first standing jump becomes push-then-jump twice) | as R18-3-1 | ADDED |

Effect: a longer climb under the creep-back pressure. Risk: the piece must not jam the step against the block in a
way that blocks the climb, which would be a softlock. Probe all push orders.

#### 018·4 · nubs, spike floor, widening and sinking islands, runaway door (tier D5)

Why harder: the reference retracts the left ledge only; ours mirrors it on the right ledge's front, so the last hop
to the runaway door is a real jump.

| ID | Reference logic / addition | Component | Status |
|---|---|---|---|
| R18-4-1 | Nubs are pushable; over a gap they fall to the floor as 48 px stubs | **new** (pushable) | RETAINED |
| R18-4-2 | Dropping below the platforms turns the floor to spikes; stubs widen into islands in ≈ 0.35 s | HiddenSpikes + MovingBlock (`size`) | RETAINED |
| R18-4-3 | Door runs to the right ledge when Nib comes near the left ledge from below | MovingExit | RETAINED |
| R18-4-4 | Left ledge retracts into the wall ≈ 1.5 s after Nib walks onto it | MovingBlock (slide) | RETAINED |
| R18-4-5 | Islands sink ≈ 13 px/s from ≈ 4 s after the drop | MovingBlock (sink) | RETAINED |
| A18-4-1 | When Nib lands on island 3, the right ledge's front 48 px slides into the right wall, so the gap to the door becomes ≈ 68 px | MovingBlock (slide, no tell) | ADDED |

Effect: the final hop under the sinking-island clock is a jump, not a step. Risk: low (68 < 126). It must not move
while Nib stands on it.

#### 018·5 · runaway block, saw wall, low corridor, teleport stamp (tier D5)

Why harder: the reference's second descent is a straight race with the fast saw wall; ours adds a patrolling saw on
shelf 3 to that descent.

| ID | Reference logic / addition | Component | Status |
|---|---|---|---|
| R18-5-1 | Runaway block flees ahead of Nib and drops shelf by shelf | **new** (runaway pushable) | RETAINED |
| R18-5-2 | Saw wall enters at ≈ 6 s, ≈ 29 px/s through terrain; ≈ 80 px/s after the teleport | SawBlade × N behind terrain (extend: held step for the speed change, S) | RETAINED |
| R18-5-3 | 48 px corridor: no jump; the pit can only be crossed when filled | terrain | RETAINED |
| R18-5-4 | Teleport stamp left of the door at Nib x ≈ 990; touch = teleport to the start shelf, one-shot | Teleporter | RETAINED |
| A18-5-1 | After the teleport only, a saw patrols shelf 3 (start_hidden, appears on the teleport signal), out of phase with the turn-on-landing rhythm | SawBlade (patrol, start_hidden) | ADDED |

Effect: the fast second descent needs one timed wait or jump. Risk: the saw wall's catch-up margin is small. The
patrol cost (worst case one period) must stay below that margin. Measure the reference margin first from a14
(**UNKNOWN** now).

---

### Level 019 (reference L19, Part 2 door 3: terrain that moves near Nib)

#### 019·1 · two corridors, fillers that lift, slide and sink (tier D4)

Why harder: the reference has no timed wait (0 deaths in our run); ours makes the wait for the mid-wall block a
"where to stand" decision.

| ID | Reference logic / addition | Component | Status |
|---|---|---|---|
| R19-1-1 | Upper pit filler rises flush within ≈ 1.1 s | MovingBlock (rise) | RETAINED |
| R19-1-2 | Filler rises into a 48 px step, lifts Nib, slides right along the upper corridor, uncovering the pit | MovingBlock (rise, slide, carry) | RETAINED |
| R19-1-3 | Mid-wall block drops through the lower corridor into the lower pit (≈ 3.6–5.3 s) | MovingBlock (sink) | RETAINED |
| R19-1-4 | Lower filler sinks at once under a Nib near its right side; full speed just gets across | CollapsingFloor (sink) | RETAINED |
| A19-1-1 | The lower corridor floor where the left shaft lands (x 184–280) sinks ≈ 0.8 s after Nib lands (revealing spikes), so he must walk on and wait for the mid-wall block further right | CollapsingFloor + HiddenSpikes | ADDED |

Effect: the free wait becomes a positioning decision before the full-speed run. Risk: the mid-wall block descends
through the lower corridor, so there must be a safe waiting spot between it and the shaft. Check that Nib is not
crushed there.

#### 019·2 · floor pieces that rise into ceiling shafts (tier D5)

Why harder: ours adds a second stopper piece between pieces 3 and 4, so the step-back trick is needed twice before
the door.

| ID | Reference logic / addition | Component | Status |
|---|---|---|---|
| R19-2-1 | Piece 1 rises ≈ 170 px/s out of the screen when Nib is over it; permanent hole | MovingBlock (rise, hide) | RETAINED |
| R19-2-2 | Piece 2 + a faster stopper: a rider is carried out | MovingBlock ×2 | RETAINED |
| R19-2-3 | Piece 3 rises (no stopper) | MovingBlock | RETAINED |
| R19-2-4 | Piece 4 opens its own ceiling shaft and rises ≈ 230 px/s; the door-side wall blocks Nib | MovingBlock (ceiling piece that slides open) + `kill_top_y` | RETAINED |
| R19-2-5 | ≈ 2.6 s after piece 4, a floor block slides left from under the door and refills 808–1098 | MovingBlock (slide) | RETAINED |
| A19-2-1 | A short piece with a stopper (as R19-2-2) in the floor strip 808–906, rising into a new ceiling shaft when Nib's right edge reaches ≈ 820 | MovingBlock ×2 + ceiling opening (as R19-2-4) | ADDED |

Effect: the player who learned "piece 3 can be run across" meets a stopper again. Risk: the refill (R19-2-5) covers
808–1098, so A19-2-1 must be gone before it, or must be part of what is refilled. Check that no hole is left that
cannot be crossed.

#### 019·3 · five platforms, baited columns, pusher, falling edge (tier D5)

Why harder: the reference column at gap 3 needs one bait; ours needs two, so the bait count changes from gap to gap
(4: one, 3: two, 2: bait then cross, 1: none).

| ID | Reference logic / addition | Component | Status |
|---|---|---|---|
| R19-3-1 | Column at gap 4's far edge rises when Nib jumps into the gap's airspace; sinks ≈ 0.5 s later | MovingBlock (rise, sink) + TriggerZone `AIRBORNE` in the gap (one run per life) | RETAINED |
| R19-3-2 | One-shot: a bait jump then a real jump crosses | as above | RETAINED |
| R19-3-3 | Same column at gap 3 | as above | RETAINED |
| R19-3-4 | Gap 2 column + pusher from platform 3 (≈ 240 px/s, ≈ 0.7 s after the bait) | MovingBlock (rise, slide, push) | RETAINED |
| R19-3-5 | Gap 1: no column, platform 2's left 48 px drops as Nib jumps | CollapsingFloor | RETAINED |
| A19-3-1 | At gap 3, a second one-shot column (ours) rises on the second jump into the gap's airspace, at the same edge | MovingBlock (one-shot, second instance) | ADDED |

Effect: the player cannot apply one rule to every gap. Risk: a bait landing on a 48 px edge twice. Check the column
heights and that the second bait cannot drop Nib into gap 3. No tell on the second column.

#### 019·4 · corridor over five shafts, buttons that raise the door (tier D5)

Why harder: the reference elevator ride from shaft 3 is free; ours sends a saw down shaft 3 after it, so Nib must step
off at once.

| ID | Reference logic / addition | Component | Status |
|---|---|---|---|
| R19-4-1 | Real buttons (shafts 1, 3): door rises 48 px; elevator returns Nib to the corridor (≈ 3 s) | MovingBlock (elevator) + MovingExit | RETAINED |
| R19-4-2 | Shaft 2 trapdoor: button and floor fall away ≈ 0.25 s after Nib drops in | CollapsingFloor | RETAINED |
| R19-4-3 | Shaft 4: a saw descends ≈ 2.2 s after Nib reaches the bottom | SawBlade | RETAINED |
| R19-4-4 | Shaft 5 big button: door jumps to the corridor, teeth vanish | MovingExit + HiddenSpikes | RETAINED |
| R19-4-5 | Shaft 5's elevator does not stop: the ceiling opens and it carries Nib out | MovingBlock (ceiling piece that slides open) + `kill_top_y` | RETAINED |
| A19-4-1 | When shaft 3's elevator reaches the corridor, a saw (terrain colour, as R19-4-3) drops through the corridor ceiling above shaft 3 ≈ 0.6 s later, then goes back up | SawBlade (drop, return; start_hidden) | ADDED |

Effect: the "safe" return ride becomes a reaction test right before the shaft 4 jump. Risk: the jump over shaft 4
starts right after. The saw must not cover the take-off run; tune its x and time.

#### 019·5 · slow elevator, wall teeth, sinking block, saw from below, niches (tier D5)

Why harder: the reference start is free until the elevator; ours rolls a saw along the low spawn corridor, so Nib has
to get onto the slow elevator without dawdling.

| ID | Reference logic / addition | Component | Status |
|---|---|---|---|
| R19-5-1 | Slow elevator (≈ 40 px/s) in the left shaft, reaches the top corridor ≈ 12.1 s | MovingBlock (elevator) | RETAINED |
| R19-5-2 | Saw down the left wall of the shaft (≈ 5.4 s) | SawBlade | RETAINED |
| R19-5-3 | Wall teeth pop out of both shaft walls at ≈ 8.4 s; mid-shaft is safe | HiddenSpikes (`wall_dir`) | RETAINED |
| R19-5-4 | Sinking block in the right shaft (≈ 44 px/s) | MovingBlock (sink) | RETAINED |
| R19-5-5 | Saw from below (≈ 230 px/s) passes through the block at ≈ 19 s | SawBlade (through terrain) | RETAINED |
| R19-5-6 | Timed niches beside the block (left 16.95–19.0 s, right 18.6–21.5 s) | MovingBlock (open / close) | RETAINED |
| A19-5-1 | A half saw grows out of the low corridor's left wall on Nib's first input and rolls right (≈ 200 px/s) along the 48 px corridor (no jump possible), passing under the rising elevator | SawBlade (grow, roll; behind-terrain) | ADDED |

Effect: the opening becomes a short race to mid-shaft. Risk: Nib must be lifted above the corridor top before the saw
reaches x 376–520. Compute it from spawn x ≈ 160, 245 px/s and the elevator's 40 px/s; keep the margin ≥ the tier
floor, and make sure the saw cannot reach a Nib standing mid-shaft on the elevator.

---

### Level 020 (reference L20, Part 2 door 4: World 01 finale)

Common idea: **rotating terrain** (all five stages need the new `RotatingBody`, see §6). As the finale, each addition
recombines an earlier Batch 04 material (L18 stop-sinking floor and retracting ledge, pop-up spikes, L19 timed niche,
L20 S5's riding peg) with the stage's own idea. Sources: [research/batch04_l20_measured.md](research/batch04_l20_measured.md).

#### 020·1 · the lid: left wall swings over the room, fake right door, hidden real door (tier D5)

Why harder: in the reference the safe wait is anywhere near the left wall; ours makes the floor in front of the door
sink under a Nib that stands still, so the wait must be on the move or further away, and the entry has to be timed.

| ID | Reference logic / addition | Component | Status |
|---|---|---|---|
| R20-1-1 | Left wall (x 0–183, full height) turns clockwise ≈ 24.5 °/s about ≈ (18, 266) when Nib's right edge reaches x ≈ 380; lies flat 50 px above the floor at T + 3.7 s, then closes like a book from the right towards the hinge, passing through the floor | **new** `RotatingBody` (constant spin, crush) | RETAINED |
| R20-1-2 | Right door x 1000–1049 is fake (walk through, jump over: nothing) | FakeExit | RETAINED |
| R20-1-3 | Real door x 17–63 inside the wall's foot, uncovered from T + 2.62 s, covered again by T + 5.0 s | MovingExit / door under a `RotatingBody` | RETAINED |
| R20-1-4 | Closing slab crushes Nib (head height reached at x 1040 / 640 / 240 at T + 3.72 / 3.76 / 3.8 s; near the door at T + 4.1–4.2 s) | `RotatingBody` crush | RETAINED |
| A20-1-1 | Floor x 63–111 in front of the real door sinks 48 px if Nib stands still on it ≥ 0.4 s (as R18-1-3) and comes back 1.5 s later. Waiting at x 111–163 or walking back and forth stays safe; the door is entered from a walk | CollapsingFloor / MovingBlock with TriggerZone `GROUNDED` + `max_speed` | ADDED |

Effect: the "wait at the door" reflex is punished; the entry becomes a timed walk in the T + 2.62…4.1 s window.
Risk: the sunk floor must not hide the door's threshold (Nib must still enter from x ≥ 63 when it is up); the window
from x 140 is ≈ 0.31 s of walk inside a ≈ 1.5 s window. Wrong route to add: wait next to the door.

#### 020·2 · three turning planks, open left edge (tier D5)

Why harder: the reference's late jump from P3 already fails; ours retracts the ledge lip under a jumping Nib, so only
the early, high take-off (the owner's a6) lands.

| ID | Reference logic / addition | Component | Status |
|---|---|---|---|
| R20-2-1 | Open left edge: crossing play x 0 kills | Stage bounds kill (`open_sides`) | RETAINED |
| R20-2-2 | P1 (141–476) turns CCW ≈ 10.4 °/s, never stops, from Nib x ≈ 140–155 | **new** `RotatingBody` (constant spin) | RETAINED |
| R20-2-3 | P2 (476–812) turns CW ≈ 11.9 °/s, never stops, from Nib x ≈ 497–523 (also airborne) | `RotatingBody` | RETAINED |
| R20-2-4 | P3 (812–1147) tilts CCW ≈ 20 °/s for ≈ 0.6 s, then flips CW ≈ 49 °/s | `RotatingBody` (two-phase schedule) | RETAINED |
| R20-2-5 | Gaps to the void: falling below the floor kills | kill bounds | RETAINED |
| A20-2-1 | When Nib leaves P3 in the air, the ledge's first 32 px (x 1147–1179) slide back into the right wall in 0.25 s (as R18-4-4), and return when Nib lands or dies | MovingBlock (slide behind terrain) + TriggerZone `AIRBORNE` on P3 | ADDED |

Effect: the landing spot shrinks by 32 px, so the take-off must come early on P3 (≈ x 1089–1111 at −8…−13°, as in
the owner's clear). Risk: the owner's winning jump must still land with margin ≥ the tier floor (probe with the
measured take-off). The door at 1197 stays reachable. Wrong route to add: a late or low jump onto the lip.

#### 020·3 · hinged plank, rocking then spinning square, creeping stub (tier D5)

Why harder: the reference's last walk along the stub is free; ours pops a spike row on the stub when Nib lands on it,
so the exit is a hop, not a walk, right after the hardest jump of the stage.

| ID | Reference logic / addition | Component | Status |
|---|---|---|---|
| R20-3-1 | Plank hinged at (134, 385) tilts up to ≈ 33° in ≈ 1.5 s when Nib steps on it | `RotatingBody` (hinge, tween) | RETAINED |
| R20-3-2 | ≈ 1.5 s later the plank slides left off the screen (≈ 148 px/s): no way back | MovingBlock (translate) on the `RotatingBody` | RETAINED |
| R20-3-3 | Square (335 px, centre (640, 406)) starts rotating when Nib on it crosses its centre; first swing CCW ≈ 20.7 °/s for 2.95 s | `RotatingBody` (schedule, carries Nib) | RETAINED |
| R20-3-4 | Rocking: reversals every ≈ 1.5 s, each swing faster and wider (20.7 → 40.2 °/s), 6th swing 2.0 s at ≈ 44 °/s | `RotatingBody` schedule | RETAINED |
| R20-3-5 | ≈ 10.9 s after the start: continuous CCW spin ≈ 54–55 °/s | `RotatingBody` schedule | RETAINED |
| R20-3-6 | Stub grows left out of the right ledge at ≈ 16 px/s from the first reversal | MovingBlock `size` step | RETAINED |
| R20-3-7 | Left screen edge kills | Stage bounds kill | RETAINED |
| R20-3-8 | Falling to y ≈ 600 kills | kill bounds | RETAINED |
| A20-3-1 | When Nib's feet first touch the stub, a 48 px spike row pops on the stub top 110 px to the right of the landing point (inside x 1000–1100) and stays; one hop clears it, then the door | HiddenSpikes (position trigger on the stub; no tell) | ADDED |

Effect: a second decision right after the square-to-stub jump. Risk: the spikes must never pop under the landing
point (place relative to the landing, or fix x ≥ 1000 and require landing ≤ 960 by the stub's length at the
earliest working time); VTC: nothing visible before they pop. Wrong route to add: walking straight to the door.

#### 020·4 · pushable pillar, three flip panels, falling plug (tier D5)

Why harder: the reference's final walk to the door is free once the plug has settled; ours closes the door niche on a
cycle, so the walk must be timed (recombines L19 S5's timed niches).

| ID | Reference logic / addition | Component | Status |
|---|---|---|---|
| R20-4-1 | Right floor segment (900–1240) flips 180° about its centre in ≈ 0.45 s at Nib's right edge ≈ 1195–1205 (also airborne) | `RotatingBody` (flip, returns flat) | RETAINED |
| R20-4-2 | Ceiling pillar pushed left only while Nib pushes; over the gap it stops, waits ≈ 0.3 s and sinks to plug it | PushBlock (new in L18) + "drop into slot" state | RETAINED |
| R20-4-3 | Left segment (37–374) flips at Nib's left edge ≈ 91–94: the way down | `RotatingBody` | RETAINED |
| R20-4-4 | Lower floor at Nib's right edge ≈ 228–240: the piece under the plug slides into the block (≈ 105 px/s), the plug falls ≈ 0.5 s later and settles flush | MovingBlock / ShiftingGap + falling MovingBlock | RETAINED |
| R20-4-5 | Lower segment (280–617) flips when Nib is on it as the plug starts to fall | `RotatingBody` (armed by R20-4-4) | RETAINED |
| A20-4-1 | From the moment the plug settles, the door niche's ceiling (x 665–705) comes down to the floor in 0.3 s, stays 1.0 s, goes back up in 0.3 s and stays open 1.6 s, on a 3.2 s cycle (as R19-5-6); closed it is solid, never lethal | MovingBlock (niche, `wait` steps, loop) | ADDED |

Effect: the walk from the left wall (≈ 2.5 s in the owner's clear) has to be paced to an open phase. Risk: no
softlock (the niche reopens); the open phase (1.6 s) must hold a walk-in from the plug (≈ 0.2 s) with margin; no
crush (the ceiling stops at Nib's head if he is inside: probe). Wrong route to add: walking in blind.

#### 020·5 · no floor, cog pegs, the bar that carries Nib round the room (tier D5, finale peak)

Why harder: the reference's first leg (the slide right) only punishes a jump; ours sends a peg along the bar towards
Nib on that leg too, the same behaviour as R20-5-8, so the player meets the stage's last trick early and must hop on
a moving bar.

| ID | Reference logic / addition | Component | Status |
|---|---|---|---|
| R20-5-1 | Bar tips ≈ 29° and slides right ≈ 235–240 px/s, carrying Nib, from Nib's right edge ≈ 130–160 | `RotatingBody` path (tilt + translate) | RETAINED |
| R20-5-2 | A jump in place is left behind by the sliding bar | (physics: the bar moves on) | RETAINED |
| R20-5-3 | Six cog pegs kill on contact | SawBlade variant (terrain colour, cog art) | RETAINED |
| R20-5-4 | At the right edge the bar stops ≈ 0.3–0.5 s, then rises and turns steep in ≈ 1.5 s, holds 0.8–1.3 s | `RotatingBody` path (lift + rotate, hold) | RETAINED |
| R20-5-5 | Jumping off before the swing falls into the pit | kill bounds | RETAINED |
| R20-5-6 | Bar lowers to the top row and slides left ≈ 80 px/s; pegs stick ≈ 11 px above it | `RotatingBody` path | RETAINED |
| R20-5-7 | Static top-right peg (975, 264) must be jumped to the left | SawBlade (static) | RETAINED |
| R20-5-8 | Mid-top peg slides right ≈ 80 px/s along the bar for ≈ 1.2 s, holds ≈ 2.5 s, then moves left ≈ 127 px/s | **new** hazard that rides / slides along a platform | RETAINED |
| R20-5-9 | Top-left peg grows to ≈ 197 px in ≈ 1.6 s, then vanishes; stops ≈ 28 px short of the bar | SawBlade `radius` + `hide` | RETAINED |
| R20-5-10 | Door (40–89, 191–288) reached only from the bar's stop (x ≈ 137–471) | MovingExit (static) | RETAINED |
| A20-5-1 | 2.0 s into the right slide, a cog peg rises out of the bar's left end and slides right along the bar at 80 px/s relative to it, stopping 40 px short of its right end; Nib hops it to the left (air steering keeps him on the moving bar) | as R20-5-8 (riding hazard) | ADDED |

Effect: the "do not jump on the sliding bar" lesson of R20-5-2 is turned around: one hop is now required, and it must
be steered with the bar. Risk: the hop must land on the bar at 235–240 px/s (probe the landing window with air
steering); the peg must stop before it can push Nib off the right end. Wrong route to add: standing still on the bar.

---

### Summary

| Level | Stages | R rows kept | A rows proposed | A rows on existing components | A rows needing a new component |
|---|---|---|---|---|---|
| 016 | 5 | 33 | 5 | 5 (SawBlade, MovingBlock, HiddenSpikes, MovingExit, Pickup `HAZARD`) | 0 |
| 017 | 5 | 11 + no-floor | 5 | 4 (HiddenSpikes, ShiftingGap, CollapsingFloor) | 1 (second follower ball, same component as R17-1-1) |
| 018 | 5 | 18 + chasm fall | 5 | 4 (MovingBlock, SawBlade) | 1 (extra pushable piece, same component as R18-3-1) |
| 019 | 5 | 25 | 5 | 5 (MovingBlock, SawBlade, CollapsingFloor, HiddenSpikes) | 0 |
| 020 | 5 | 32 | 5 | 4 (CollapsingFloor / MovingBlock, HiddenSpikes, MovingBlock niche) | 1 (riding peg, the same component as R20-5-8); every L20 stage also needs `RotatingBody` for its R rows |

- No addition needs an engine part that the reference itself does not already require. The new parts for Batch 04
  come from the R rows: ball bodies and motions, Nib-pushable low-friction blocks, the speed-down button, the devil
  sweep art, and, for L20, `RotatingBody` and the riding peg. (Ceilings that open, airspace one-shot triggers, the
  saw wall and the dot bomb are reuse or small extensions after the code check in §6.)
- Open before the Design Gate:
  - the devil margin (A16-5-1) and the saw-wall margin (A18-5-1) must be measured;
  - every A row needs a window, bypass and softlock probe in the spec;
  - the owner confirms the tiers by play.

## 8. UNKNOWN items

Owner column: "Claude" = verifiable by a probe on the reference in a later session; "Owner" = needs the owner's
decision or play. All rows below are open; none blocks the Design Gate unless marked.

| Stage | Item | What is missing | How to verify | Owner |
|---|---|---|---|---|
| L16 S1 | Ceiling teeth (R16-1-4) | Whether they kill; whether they reach a Nib that stops under them | Stop under the wave's path after it starts | Claude |
| L16 S1 | Teleport block (R16-1-5) | Whether the teleport counts on the map death counter | Read the counter before/after one teleport only | Claude |
| L16 S1 | Saw B roll start | 0.8 s after it pops, or when saw A parks (always simultaneous) | Delay A (reach x 840 before A parks) | Claude |
| L16 S1 | Left pocket with A out | What happens if Nib reaches the left pocket while A is still out | Turn back before A parks | Claude |
| L16 S2 | Pusher 1 / big shove triggers | Position or time (one value each) | Walk at a different time / stop before the trigger x | Claude |
| L16 S2 | Pillar (R16-2-5) | Whether it rises again on a second approach | Approach the lip twice | Claude |
| L16 S3 | Moving square exits (R16-3-7) | Fixed points or relative to the square; what a 5th hop gives | Enter with a different delay | Claude |
| L16 S3 | Moving square side contact | Kills or teleports when touched from the side | Meet it from the side | Claude |
| L16 S3 | Heli bouncer | Whether it ever comes back down (stayed up ≥ 6.5 s) | Wait longer on the left ledge | Claude |
| L16 S3 | Triangle lower cells | What the triangle's lower cells are (only tops stood on) | Touch them from below / side | Claude |
| L16 S4 | Column by the niche | Whether it ever opens | Watch after all buttons | Claude |
| L16 S4 | Saw growth | Whether the saws keep growing after ≈ 18 s | Survive longer under the slab | Claude |
| L16 S4 | Buttons from the other side | Whether buttons can be pressed through the slab | Stand opposite a button | Claude |
| L16 S4 | Saw start rule | First input or first frame | Idle from spawn, watch | Claude |
| L16 S5 | Door return (R16-5-4) | Nib's x or the devil's distance | Walk left faster / slower | Claude |
| L16 S5 | Slowdown (R16-5-1) | Per bump or per distance | Walk back and forth between two bumps | Claude |
| L17 S1 | Ball dodge | Whether the falling ball can be dodged sideways | Step aside as it falls | Claude |
| L17 S1 | Button 2 timing | Whether button 2 works before the bar is gone | Press it early | Claude |
| L17 S2 | Giant ball | Whether it stops bouncing (watched ≈ 7 s); whether it kills from the side while high | Watch longer; touch its side | Claude |
| L17 S3 | Pit tile | Whether it closes again; whether a ball kills from the side | Wait past the pit; stand next to a column | Claude |
| L17 S4 | Ball phase | Random or carried over from the previous attempt | Compare start frames over many restarts | Claude |
| L17 S4 | Ball–ball collisions | Exact rule | Frame-step collisions | Claude |
| L17 S4 | Bouncing door | Whether it can be caught at later landings | Chase it after the first landing | Claude |
| L17 S5 | Screen edges | Kill or wrap (no walls) | Walk off the ledge end | Claude |
| L17 S5 | Ball from below | Whether a ball top kills when it rises into Nib | Stand where a ball rises | Claude |
| L18 S1 | Sinking floor | How far it goes if Nib keeps standing | Stand on it | Claude |
| L18 S1 | Push direction | Whether a block can be pushed left | Push from the right side | Claude |
| L18 S2 | Chaser at the chasm | What the chaser does at the chasm | Watch it reach the slab end | Claude |
| L18 S2 | Jump over the bump | Whether jumping over the bump without pushing can reach the pillar | Jump it unpushed | Claude |
| L18 S3 | Piece removal (R18-3-2) | Timer or chain after the climb | Pause at each step and time the removal | Claude |
| L18 S3 | Bar creep start | Top-platform landing or top-tier touch (0.1 s apart) | Delay the top-tier step | Claude |
| L18 S4 | Runaway door back | Whether it also runs from the right ledge back to the left | Approach the right ledge from below | Claude |
| L18 S4 | Ledge retract | Whether the left ledge retracts without the door having run | Reach the ledge before triggering the door | Claude |
| L18 S4 | Under platform 4 | What is under platform 4 besides the right ledge | Drop from platform 4 | Claude |
| L18 S5 | Saw wall start | Timer from the stage start or triggered | Idle from spawn vs move at once | Claude |
| L18 S5 | Saw wall speed-up | Caused by the teleport or by the stamp | Trigger the stamp without touching it | Claude |
| L18 S5 | Teleport and counter | Whether the teleport counts on the map death counter | Counter before/after one teleport | Claude |
| L19 S1 | Sliding block (R19-1-2) | What it does to a Nib still in the upper corridor | Stay in the upper corridor | Claude |
| L19 S1 | Lower filler | Whether walking slowly over it always kills | Walk slowly across | Claude |
| L19 S2 | Piece 3 stopper | Whether piece 3 has a stopper that shows only when Nib stands on it | Stand on piece 3 | Claude |
| L19 S2 | Floor refill | Whether it happens without piece 4 having risen | Wait without triggering piece 4 | Claude |
| L19 S3 | Pusher (R19-3-4) | Whether it comes if Nib waits on platform 3 without baiting gap 2 | Wait on platform 3 | Claude |
| L19 S4 | Shaft 5 alone | Whether shaft 5 alone raises the door fully | Skip shafts 1 and 3 | Claude |
| L19 S4 | Zig-zag teeth | Whether the teeth kill on contact | Touch them | Claude |
| L19 S5 | a1 death | What killed Nib after a1's recording (probably the teeth) | Re-record from the start | Claude |
| L19 S5 | Saw timings | Absolute or relative to the block's trigger | Step on the block later | Claude |
| L19 S5 | Left niche | Whether it crushes or pushes out when it closes | Hide in it | Claude |
| L20 S1 | Partial door | Whether the door can be entered while partly uncovered (T + 1.82…2.62 s) | Walk in early | Claude |
| L20 S1 | Lid end | Whether the rotation stops or reverses | Survive past T + 5 s (not possible in the room?) / watch after a clear | Claude |
| L20 S1 | Airborne trigger | Whether a jump across x ≈ 380 starts the lid | Jump over the threshold | Claude |
| L20 S1 | Unrecorded pass (incident) | How S1 counted as passed with no recorded clear (idle Nib, "not ready" runs, a restart tap, a TikTok ad); 2 counts unexplained | 20 s idle at the left wall with a recording; compare the counter | Claude (owner informed) |
| L20 S1 | Counter after L20 | Map counter after the owner's S1 replay (694 expected) | Open the map | Claude |
| L20 S2 | P3 reversal | Timed (≈ 0.6 s) or set off by Nib crossing its pivot | Stop on P3 before the pivot | Claude |
| L20 S2 | Planks stop | Whether P1 / P2 ever stop or slow (watched to ≈ 16 s) | Watch longer | Claude |
| L20 S2 | Trigger order | Whether P2 / P3 can be triggered without P1 having turned | Jump onto P2 directly | Claude |
| L20 S3 | Square idle | Whether the square starts on its own if Nib stays on its left half (≤ 1.1 s observed) | Wait longer on the left half | Claude |
| L20 S3 | Stub length | Whether the stub stops; earliest length that works for the jump | Watch longer; jump earlier | Claude |
| L20 S3 | Slide on faces | Whether Nib slides on tilted faces by himself | Stand still on a tilted face | Claude |
| L20 S3 | Left edge | What kills at the left edge (hazard or bound) | Frame-step the death | Claude |
| L20 S3 | Plank with Nib | Plank behaviour if Nib is on it when it slides away | Stay on the plank | Claude |
| L20 S4 | Lower flip rule | "Nib on the segment when the plug starts to fall" or "past x ≈ 357 before it lands" | Stand on it after the plug lands | Claude |
| L20 S4 | Right flip, airborne | Whether a jump over the right-nub zone is still flipped | Jump over it | Claude |
| L20 S4 | Pillar back | Whether the pillar can be pushed back right | Push from the left | Claude |
| L20 S4 | Pillar length, lower nub height | Hidden part of the pillar; nub height | Frame measures | Claude |
| L20 S5 | Steep hold | Whether the bar waits for Nib at the steep hold (0.8–1.3 s varied) | Compare holds with Nib still / moving | Claude |
| L20 S5 | Saw trigger | Bar position or time; whether it can reach Nib at the bar's left end | Stand at the left end early | Claude |
| L20 S5 | Mid-top peg trigger | Bar position or Nib position | Stay at the bar's right end | Claude |
| L20 S5 | Bar at the door | What the bar does if Nib is not on it | Watch after a death | Claude |
| L20 S5 | Mid peg (640, 455) | Whether it kills (never touched) | Touch it | Claude |

## 9. Decisions for the owner (before or at the Design Gate)

| # | Decision | Why | Proposal |
|---|---|---|---|
| D1 | Mapping: our 016 = reference Part 1 boss door; our 017–020 = Part 2 doors 1–4 (§2) | The Part 2 doors show no number | Accept the map order |
| D2 | Approve the Research Gate on these notes, with the UNKNOWNs of §8 left open (to be probed by Claude on the reference when a spec needs them) | None of them blocks a mapping; each spec keeps a reference UNKNOWN as UNKNOWN | Approve |
| D3 | Engine work before the levels that need it: `BallBody` (L), `PushBlock` (M + M), `RotatingBody` (L), riding-hazard option (M), extensions (S each) | Without them L17, L18, L20 cannot keep 100 % of the reference logic | Build them first, behind feasibility probes, one component per checkpoint |
| D4 | R16-3-2: the reference bomb looks exactly like the pickups | Visual Trap Consistency asks a lethal thing to look lethal | Keep the reference look (it is the trap) and accept it as a recorded VTC exception, or give all three dots one shared "unknown dot" look; owner's choice |
| D5 | Open screen edges that kill with no wall drawn (L20 S2, S3) and bottomless pits (L20 S4, S5) | Reference behaviour; VTC has no rule for an invisible edge | Keep (reference-first) |
| D6 | Tiers: L16 and L20 S1–S5 at D5, L17–L19 at D4–D5 as in §7 | The owner confirms tiers by play | Confirm after the first playable build |
| D7 | Additive A-IDs (§7), one per stage | Reference-first: they only add | Approve the list as the Design Gate input; positions and times are tuned in the specs with window, bypass and softlock probes |

## 10. Incidents and how they were handled

Full detail in the measured notes and the field log.

- **L16 S2 → S3**: a TikTok interstitial opened the Play Store; Back did not leave it; the game was relaunched from
  the launcher (no data reset) and resumed.
- **L18 S3**: after an ad and the AD-FREE offer the game was on S4 without an S3 clear (suspected: QaPlay's retry tap
  landing on an in-game ad). QaPlay now taps a caption-less death screen only when the game's own controls are
  drawn. **L18 was replayed from the map and S3 cleared for real.**
- **L18 → map**: a playable ad with no close control for 7+ min; the game was force-stopped and relaunched (no data
  reset); L18 had been saved as complete.
- **L20 S1**: the game counted S1 as passed with no recorded clear (after "player not ready" runs, a restart tap and
  a TikTok ad). Cause UNKNOWN. The owner then played L20 and **cleared S1 for real**, last, by entering L20 again.
- **Ads during the owner's L20 session**: the Play Store page opened several times from taps on a TikTok ad while
  closing it; nothing was installed.

None of these used Skip Stage, a rewarded ad or a purchase.

## 11. Next steps (after the owner approves this gate)

1. Design Gate: per stage mapping tables (R + A) in `docs/BATCH_04.md` via the specs `tools/levels/batch04/l016.py …
   l020.py`, the Pencil board, exports; engine component plans for `BallBody`, `PushBlock`, `RotatingBody`.
2. Probe the reference UNKNOWNs a spec needs (Claude, on the OPPO, recorded).
3. Implementation only after the Design Gate. No merge to `main` before the closeout.

## Appendix: captures

Sizes from `~/qaplay-runs/batch04` on 2026-12-18 (`.gz` = compressed frames; total includes logs, sheets, PNGs).
The temporary raw slices made for the L20 analysis (`l20x*`) were deleted after use; the 1 s overview runs
(`l20_owner_c0N_ov`) are kept.

| Run | Start | Length | gz | Content | Analysed |
|---|---|---|---|---|---|
| `l16s1_a1…a7c` (12 runs) | 12:28 | 12:28–12:41 | 20.7 MB | L16 S1 attempts (Claude) | yes, `batch04_l16_measured.md` |
| `l16s2_a1…a5b` (9) | 12:42 | 12:42–12:48 | 18.3 MB | L16 S2 | yes |
| `l16s3_a1…a18`, `l16s3_jt` (32) | 12:50 | 12:50–13:31 | 92.0 MB | L16 S3 | yes |
| `l16s4_a1…a11`, `l16s4_jt` (12) | 13:33 | 13:33–13:51 | 54.1 MB | L16 S4 | yes |
| `l16s5_a1…a9`, `l16s5_exit` (11) + `l16_part2` (1) | 13:54 | 13:54–14:07 | 32.7 + 2.1 MB | L16 S5, outro, Part 2 map | yes |
| `l17s1_a1…a3` (3) | 14:09 | 14:09–14:13 | 8.6 MB | L17 S1 | yes, `batch04_l17_measured.md` |
| `l17s2_a1…a3` (3) | 14:14 | 14:14–14:18 | 9.7 MB | L17 S2 | yes |
| `l17s3_a1…a4` (4) | 14:19 | 14:19–14:24 | 20.3 MB | L17 S3 | yes |
| `l17s4_a1…a10` (10) | 14:25 | 14:25–14:40 | 48.1 MB | L17 S4 | yes |
| `l17s5_a1…a8` (8) | 14:41 | 14:41–14:48 | 36.5 MB | L17 S5 | yes |
| `l18s1_a1…a4` (4) | 14:52 | 14:52–14:56 | 17.9 MB | L18 S1 | yes, `batch04_l18_measured.md` |
| `l18s2_a1…a5` (5) | 14:57 | 14:57–15:01 | 15.9 MB | L18 S2 | yes |
| `l18s3_a1…a16` (16, incl. replay a13–a16) | 15:02 | 15:02–15:10, 16:05–16:15 | 38.5 MB | L18 S3 (first pass + replay) | yes |
| `l18s4_a1…a14` (14) | 15:14 | 15:14–15:33 | 39.1 MB | L18 S4 | yes |
| `l18s5_a1…a14`, `l18s5_t1` (15) | 15:35 | 15:35–15:59 | 93.2 MB | L18 S5 | yes |
| `l18r_s1`, `l18r_s2` (2) | 16:05 | 16:05–16:10 | 1.4 + 7.1 MB | L18 replay S1, S2 | yes |
| `l19s1_a1…a2` (2) | 16:25 | 16:25–16:27 | 5.1 MB | L19 S1 | yes, `batch04_l19_measured.md` |
| `l19s2_a1…a12` (12) | 16:27 | 16:27–16:37 | 26.2 MB | L19 S2 | yes |
| `l19s3_a1…a8` (8) | 16:37 | 16:37–16:44 | 17.6 MB | L19 S3 | yes |
| `l19s4_a1…a6` (6) | 16:45 | 16:45–16:50 | 24.7 MB | L19 S4 | yes |
| `l19s5_a1…a6` (6) | 16:50 | 16:50–16:58 | 33.2 MB | L19 S5 | yes |
| `l20s1_a1`, `a2`, `a3`, `r1` (4 dirs) | before 17:06 | short | 3.7 MB | L20 S1 probes by Claude (2 logged; `a3`/`r1` "not ready") | yes (S1 layout, bar, fake door) |
| `l20_owner_c01` | 17:06:47 | 240 s (6069 frames) | 147.9 MB | **Owner plays** L20: S2 (+ map exit, TikTok ad), S3 start | yes, `batch04_l20_measured.md` |
| `l20_owner_c02` | 17:10:48 | 240 s (6336 frames) | 209.0 MB | S3 end, Paper.io ad, S4, S5, map, door 5 by mistake, S1 start | yes |
| `l20_owner_c03` | 17:14:50 | ≈ 28.6 s (256 frames; capture slowed), chunk stopped 17:19:42 | 4.2 MB | S1 end (door), home screen | yes |
| `snaps/` | – | – | (21.2 MB PNG) | layout and ad screenshots | – |
