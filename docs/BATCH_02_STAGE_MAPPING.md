# Batch 02 stage trap mapping (Level 006–010) · Design Gate

Phase 4.2, branch `feat/world-01-batch-02`. One table per stage, following
[templates/STAGE_TRAP_MAPPING_TEMPLATE.md](templates/STAGE_TRAP_MAPPING_TEMPLATE.md) and the mandatory strategy
in [GAMEPLAY_DESIGN_RULES.md](GAMEPLAY_DESIGN_RULES.md) §1. The boards are in `design/level-devil.pen`,
board **60 — Batch 02 Design Gate** (60.0 overview, 60.6–60.10 one frame per level); PNG exports (one per
stage plus `00_overview.png`) are in [screenshots/phase-4-2/design_gate/](screenshots/phase-4-2/design_gate/).

Sources:
- reference inventory (R-IDs): [BATCH_02_STRATEGY_REVIEW.md](BATCH_02_STRATEGY_REVIEW.md) §3;
- verified mechanics and timings: [BATCH_02_UNKNOWN_VERIFICATION.md](BATCH_02_UNKNOWN_VERIFICATION.md) (U1–U10);
- raw numbers: [research/batch02_field_notes.md](research/batch02_field_notes.md).

Conventions:
- **Room coordinates.** The room is 1296 × 720 pt with walls 48 pt wide (x 0–48 and 1248–1296). The main floor top is
  at y 576, and the HUD and controls sit in the band below it. The module is 48 pt. All geometry is our own; no
  reference coordinates are used (rules §2).
- **P-S2 reach** (for the timing columns):
  - run 244 pt/s;
  - jump apex ≈ 60 pt, air time ≈ 0.43 s, a running jump reaches ≈ 105 pt;
  - spring apex ≈ 181 pt.

  The reference's jump (≈ 64 pt) and spring (≈ 190 pt) are within 6 % of ours, so reference speeds in px/s are
  used as pt/s.
- **Visual Trap Consistency.**
  - Hidden pieces (collapsing floor, falling ceiling block, hidden spikes, a wall that moves) look like plain
    Sunset Mint terrain at rest.
  - Movers that the reference shows as objects (ferry blocks, rows, stepping blocks, risers) are honest ink stone
    blocks, as in batch 1.
  - Every spike row is the official 15 pt (up) or 12 pt (ceiling) art.
- **Status:** RETAINED (same logic under P-S2), ADDED (ours), UNKNOWN (not fully verified; needs the user's
  approval to pass).

---

## Level 006 · Moving Platforms (reference L6 "platforms with a schedule")

Tiers (each ≥ the reference stage, inside the World 01 D4–D6 target):

| Stage | 006·1 | 006·2 | 006·3 | 006·4 | 006·5 |
|---|---|---|---|---|---|
| Reference | D2 | D4 | D5 | D5 | D4 |
| Ours | D4 | D5 | D6 | D6 | D5 |

### 006·1 · Three Ferries

**Reference sources:**
- reference L6 S1;
- verification U5 (run `v_l6s1`);
- research status: COMPLETE. The ferry's start cause (the first input + 0.5 s, or stepping onto the middle
  block) is not isolated, but both give the same moment on our layout.

**Reference order:** R1 → R2 → R3 → R4 → Door
**Our order:** R1 → R2 → R3 → R4 → A1 → A2 → Door

| ID | Reference trap | Our trap (component) | Logic & trigger | Status |
|---|---|---|---|---|
| R1 | Three side-by-side blocks ferry Nib toward the door ledge; the choice is blind | 3 × `moving_block` "FerryL/M/R" (96 × 24, joined, start ledge edge x 192) | All three start together 0.5 s after the first input (`first_input` + `chain_delay` 0.5). They move right at 120 pt/s over a spike pit (y 432 deck, spikes on the pit floor) | RETAINED |
| R2 | The left block drops ≈ 2.1 s after the start | FerryL step 2 | At 2.1 s after the ferry start it falls (`to` +y 400, 0.35 s) | RETAINED |
| R3 | The right block drops ≈ 4.2 s after the start | FerryR step 2 | At 4.2 s, same fall | RETAINED |
| R4 | The middle block docks at the door ledge ≈ 6.1 s after the start | FerryM | Stops with its right edge at the ledge (x 1056) after 5.6 s of travel (672 pt) | RETAINED |
| A1 | — | `collapsing_floor` "Lip" (ledge module x 1056–1104, terrain look) | `zone_require` LANDED: drops 0.15 s after Nib lands on it. Stepping off the docked ferry kills; a jump from the ferry to x ≥ 1104 is safe | ADDED |
| A2 | — | `falling_block` "Lintel" (ceiling look, x 1152–1200) | Fires when Nib is at x ≥ 1104 on the ledge (GROUNDED) and falls in 0.35 s. Running on means crushing; wait, then hop the landed block to the door at x 1212 | ADDED |

**Timing equivalence:** R1–R4 as measured (0.5 / 2.1 / 4.2 / 6.1 s, 120 pt/s).
- A1 window: 9 f from landing.
- A2: the block lands 21 f after the trigger. Nib reaches the crush column in 12 f at full run, so the only
  answer is to stop.

**Why ours is harder:** the reference ends when the middle ferry docks. Ours punishes the natural "walk off the
ferry", then the natural "run to the door". The two beats use opposite answers (jump at once, then wait).

**Intended solution:**
1. Walk onto the middle block (or stand on any block and move to the middle before 2.1 s).
2. Ride it.
3. At the dock, make a running jump to x ≈ 1120.
4. Stop.
5. Let the lintel land, hop over it, and walk into the door.

**Skip check:**
- Jumping from the start ledge across the pit is impossible: it is 864 pt.
- Riding the left or right block dies by its drop.
- A jump from the middle block before the dock falls short.
- Waiting at the start: the ferries leave and nothing returns, so Nib must restart. This is a fail state, not a
  softlock: Restart is always available.

**Visual Trap Consistency:** the Lip and the Lintel are drawn as joined terrain; the ferries are honest stone.
**Engine needs:** `first_input`, `moving_block`, `collapsing_floor`, `falling_block` (all existing).

### 006·2 · Turnstile Row

**Reference sources:**
- reference L6 S2;
- U1 (the reversal is a position line crossed by the riding Nib, permanent);
- U2 (no platform speed in the air);
- U6 (row speed 147 pt/s);
- research status: COMPLETE.

**Reference order:** R1 → R2 → R3 → R4 → Door
**Our order:** R1 → R2 → R3 → A1 → A2 → R4 → Door

| ID | Reference trap | Our trap (component) | Logic & trigger | Status |
|---|---|---|---|---|
| R1 | The first input starts a row of floating blocks scrolling toward a wall, where they wrap into it | 5 × `moving_block` "Row1–5" (96 × 24, pitch 192, deck y 432), `first_input` | They scroll left at 147 pt/s. A block that enters the left wall is hidden, snaps to the right wall and comes back (`loop`, `snap`). A rider is scraped off by the wall into the spike pit | RETAINED |
| R2 | Nib keeps no platform speed in the air | Stage `air_keeps_platform_speed = false` | A jump from a moving block keeps Nib's x fixed (U2) | RETAINED |
| R3 | Riding past a position line reverses the row for good, and the blocks widen | `switch_rect` on Row1 (line x 560–600, GROUNDED), `switch_with` on Row2–5 | All blocks reverse on the same frame and widen 96 → 144 (`size` step, 0.4 s); the new direction is right, at 147 pt/s | RETAINED |
| A1 | — | `hidden_spikes` "Turn" (ceiling, 3 modules over the line, flush 12 pt) | Fires 0.2 s after the reversal and stays down to 1 module above the deck, so a jump at the turn kills | ADDED |
| A2 | — | `moving_block` transient step on the docking block | When a block reaches the ledge (x 1104), it sinks 48 pt 0.4 s later (`transient`); the jump up to the ledge must come in that window | ADDED |
| R4 | The door ledge is reached by jumping from a block edge | Ledge x 1104–1248, top y 384 (48 above the deck) | A jump from the block's leading edge | RETAINED |

**Timing equivalence:** 147 pt/s both ways (U6); the turn is on the frame Nib crosses the line (U1).
- A1: 12 f after the turn.
- A2: a 24 f window (D5 floor 6 f).

**Why ours is harder:**
- The relief jump at the turn is now deadly.
- The reference lets Nib wait on the block at the ledge; ours does not.

**Intended solution:**
1. Spawn on Row4 (x 768).
2. Press any direction to start, then stand still and ride left.
3. Cross the line; the row turns.
4. Do not jump.
5. Ride right; as the block meets the ledge, jump up onto it at once.
6. Walk to the door.

**Skip check:**
- Jumping block to block toward the ledge before the turn fails: the row moves away, and there is no air carry.
- Standing right of the line never turns the row; the wall scrapes Nib off.
- Jumping over the line avoids GROUNDED and delays the turn (allowed, but A1 still waits at the turn).

**Visual Trap Consistency:** the ceiling spikes are hidden flush in the ceiling (terrain look); the row is honest
stone.
**Engine needs:**
- `first_input`;
- `moving_block` switch, `size` and `snap`;
- a new step key `show` (unhide after a wrap). This is a small extension, made in implementation;
- `air_keeps_platform_speed`;
- `hidden_spikes`.

### 006·3 · Stacker

**Reference sources:**
- reference L6 S3, M1 research;
- research status: COMPLETE (≈ 1.25 s layer rhythm, from 60 fps captures).

**Reference order:** R1 → R2 (×5, with R3 on each layer) → R4 → Door
**Our order:** R1 → R2/R3 layers 1–2 → A1 (layer 3) → R2/R3 layers 4–5 → R4 → A2 → Door

| ID | Reference trap | Our trap (component) | Logic & trigger | Status |
|---|---|---|---|---|
| R1 | Landing on a floating block in a shaft is the trigger | `moving_block` "Seed" (96 × 48 in the shaft x 528–768), zone LANDED | Starts the stack sequence | RETAINED |
| R2 | Wall blocks slide in at Nib's feet from alternating sides, ≈ 1.25 s apart, building a 5-layer pillar | 5 × `moving_block` "Layer1–5" (144 × 48, `start_hidden` inside the walls) | Layer k slides out of the left (k odd) or right (k even) wall in 0.25 s, its top 48 k above the seed, at 1.25 s intervals | RETAINED |
| R3 | A block that arrives while Nib is in its path shoves Nib off | `moving_block` push (crush off) | Nib must be in the air above each layer's top as it arrives | RETAINED |
| A1 | — | `hidden_spikes` "Thorn" on Layer3's top | A pulse: up 0.45 s after Layer3 arrives, down at 0.70 s (review fix: a single 0.43 s jump cannot bridge "up for good at 0.6 s" to Layer4 at 1.25 s). Nib must be in the air across the pulse (take-off 0.27–0.45 s, 11 f), land on layer 3 again, then make the normal jump for Layer4: two jumps per beat on layer 3 | ADDED |
| R4 | From the top of the pillar, walk to its edge and jump to the ledge | Layer5 (left) top y 288; ledge x 768–1248, top 288, gap 96 | A running jump from the edge | RETAINED |
| A2 | — | `hidden_spikes` "Doorstep" (ledge x 816–864) | LANDED on the ledge + 0.25 s: Nib must keep moving to the door at x 1176 | ADDED |

**Timing equivalence:** 1.25 s rhythm (75 f), slide 15 f. A1: 36 f on layer 3 then a 39 f hang; the narrowest
window is 9 f (≥ D6 5 f).

**Why ours is harder:** the reference's rhythm is one jump per layer. Layer 3 now forces an off-beat double
jump, and the landing on the ledge cannot be a rest.

**Intended solution:**
1. Drop onto the seed.
2. Jump on each layer's arrival (hop up 48 pt as it slides under).
3. On layer 3, jump twice: off at ≈ 0.5 s, then again as layer 4 slides in.
4. Walk to the pillar's right edge and jump to the ledge.
5. Run straight to the door.

**Skip check:**
- The shaft walls are too high to climb.
- Waiting on the seed: layer 1 shoves Nib into the spike floor.
- The ledge cannot be reached from layer 4 (it is 48 lower and 144 away).

**Visual Trap Consistency:** the layers are hidden inside the shaft walls, joined to them (they look like the wall
until they slide); the spikes are hidden flush; the seed is honest stone.
**Engine needs:** `moving_block` (`start_hidden`, push with crush off), `hidden_spikes`.

### 006·4 · Vanishing Bridge

**Reference sources:**
- reference L6 S4, M1 research;
- research status: COMPLETE.

**Reference order:** R1 → R2 → R3 → R4 → Door
**Our order:** R1 → R2 → R3 → A1 (during R4) → R4 → A2 → Door

| ID | Reference trap | Our trap (component) | Logic & trigger | Status |
|---|---|---|---|---|
| R1 | The first input makes a bridge of 5 small blocks vanish | 5 × `disappearing_platform` "Stone1–5" (72 × 24, pitch 132, deck y 432), `first_input` | All vanish on the first input | RETAINED |
| R2 | Block 1 returns when Nib nears the edge | Stone1 zone (start ledge x 240–288) | Reappears at once | RETAINED |
| R3 | The rest rebuild one at a time while the first ones vanish behind Nib | Chains: Stone k+1 appears 0.8 s after Stone k; Stone k vanishes 1.2 s after it appeared | Walking is too slow; hop from stone to stone | RETAINED |
| R4 | Hop, never walk; wait on block 4 for block 5 | Stone5 appears 1.6 s after Stone4 (not 0.8); Stone4 lives 1.8 s, not 1.2 (review fix: with 1.2 s it vanished 0.4 s before Stone5 came) | The wait on Stone4 | RETAINED |
| A1 | — | `hidden_spikes` "Hush" (ceiling over Stone4, lowers to 1 module above it) | Fires when Nib lands on Stone4; any jump during the wait kills, so only a timed jump at Stone5's arrival is safe (the spikes rise back 0.1 s after Stone5 appears) | ADDED |
| A2 | — | `moving_exit` "Door" (2 anchors on the ledge) | Landing on the ledge sends the door from x 1056 to 1200 (0.35 s hop): the walk is longer while the ledge's lip `collapsing_floor` (x 960–1008) drops 0.4 s after landing | ADDED |

**Timing equivalence:** the stone rhythm keeps the reference's ≈ 0.8 s rebuild and ≈ 1.2 s lifetime.
- A1 window: 6 f between the spikes rising back (Stone4 + 1.7 s) and Stone4 vanishing (Stone4 + 1.8 s).
- A2: 24 f to leave the lip.

**Why ours is harder:** the reference's wait on block 4 is a safe pause; ours is a frozen pause under spikes with
a 6 f exit. The ledge is not a finish line.

**Intended solution:**
1. Press right.
2. Walk to the edge; Stone1 returns.
3. Hop stone to stone on the rhythm.
4. On Stone4, stand still.
5. Jump the moment Stone5 appears.
6. Jump to the ledge.
7. Keep running past the lip to the door's new place.

**Skip check:**
- The pit is 660 pt, so it cannot be jumped.
- No input means no stones (nothing happens; Restart is available).
- Jumping from Stone3 to Stone5: the stones are 264 pt apart, which is impossible.

**Visual Trap Consistency:** the stones are honest stone; the ceiling spikes and the lip are hidden (terrain look).
**Engine needs:** `first_input`, `disappearing_platform`, `hidden_spikes`, `moving_exit`, `collapsing_floor`.

### 006·5 · Riser

**Reference sources:**
- reference L6 S5, M1 research;
- research status: COMPLETE.

**Reference order:** R1 → R2 → R3 → R4 → Door
**Our order:** R1 → R2 → R3 → R4 → A1 → A2 → Door

| ID | Reference trap | Our trap (component) | Logic & trigger | Status |
|---|---|---|---|---|
| R1 | Climbing the staircase starts a bottom-up collapse that cannot be outrun | `collapse_wave` "Stairs" (5 steps × 96, rise 48, from x 96) | Starts when Nib lands on step 2; collapses from step 1 upward faster than the climb | RETAINED |
| R2 | One middle step rises to ledge height when stood on, while the others drop | `moving_block` "Riser" (step 3, x 288–384, `stone = false`: terrain look) | GROUNDED: rises 240 pt to y 192 in 1.0 s; the wave skips it | RETAINED |
| R3 | The top step crumbles on touch | `collapsing_floor` "Top" (step 5) | Drops 0.1 s after contact | RETAINED |
| R4 | From the riser, walk to its edge and jump to the ledge | Ledge: a 48 pt shelf x 480–1248, top 192, above steps 4–5 (step 5 sits under it with 96 pt headroom) | A running jump from the riser's edge | RETAINED |
| A1 | — | `hidden_spikes` "Lip" (ledge x 480–576) | LANDED + 0.2 s | ADDED |
| A2 | — | `collapse_wave` "Chase" (ledge floor from x 480) | Starts 0.4 s after the ledge landing and runs at 200 pt/s toward the door (x 1176); slower than Nib, but any stop is death | ADDED |

**Timing equivalence:** the reference's "cannot be outrun" means the wave speed is greater than the climb rate
(≈ 1 step per 0.35 s). The riser takes 1.0 s.
- A1: 12 f.
- A2: a 0.4 s margin at 244 vs 200 pt/s, gaining ≈ 0.6 s by the door.

**Why ours is harder:** the reference ends at the riser's jump. Ours turns the ledge into a second escape, so the
player cannot rest after the "aha" of the riser.

**Intended solution:**
1. Climb to step 3 and stand on it.
2. Ride it up while the stairs fall.
3. Do not touch step 5.
4. At the top, run to the riser's edge and jump.
5. Keep running to the door.

**Skip check:**
- Climbing to step 5 crumbles it.
- Jumping from step 4 to the ledge is impossible (192 up).
- Waiting on the floor: the wave takes the first steps, and step 3 is then unreachable (Restart).

**Visual Trap Consistency:** every step, the riser included, and the ledge floor look like plain terrain until
they move. The riser has no mark: the reference shows it as an ordinary step, and a distinct look would give the
answer away.
**Engine needs:** `collapse_wave`, `moving_block`, `collapsing_floor`, `hidden_spikes`.

---

## Level 007 · Springs (reference L7 "springs lie")

The reference rule in every stage: every spring does something besides bouncing. It spawns a hazard, moves,
dodges, detaches or shifts, and its cause shows on the first contact. All springs below are `spring_trap` pads with
the official 24 × 18 spring art; a spring that appears later rises from a flush slot (`start_hidden`, `show`).

Tiers (each ≥ the reference stage, inside the World 01 D4–D6 target):

| Stage | 007·1 | 007·2 | 007·3 | 007·4 | 007·5 |
|---|---|---|---|---|---|
| Reference | D3 | D5 | D3 | D5 | D5 |
| Ours | D4 | D6 | D5 | D6 | D6 |

Every required steer or linked input meets the stage's tier window floor (D4 7 f, D5 6 f, D6 5 f;
[DIFFICULTY_SYSTEM.md](DIFFICULTY_SYSTEM.md)). The old 14 f minimum is void. Every low ceiling leaves clearance for
each required jump.

### 007·1 · Spawners

**Reference sources:**
- reference L7 S1 (field notes "L7 S1", 4 attempts / 1 death);
- research status: COMPLETE.

**Reference order:** R1 → R2 → R3 → R4 → Door
**Our order:** R1 → R2 → R3 → A1 → R4 → A2 → Door

| ID | Reference trap | Our trap (component) | Logic & trigger | Status |
|---|---|---|---|---|
| R1 | The shelf spring's bounce spawns shelf spikes; hold toward the gap and bounce over them | `spring_trap` "Shelf" (x 216, shelf top 288) + `hidden_spikes` "ShelfSp" (x 240–288), `fire_with` the spring's first bounce | Bounce height ≈ 181 clears the 96 pt parapet (x 288–336); a bounce without a steer lands on the spawned spikes; holding right lands in the gap (x 336–480) | RETAINED |
| R2 | Floor spring 1 spawns spikes behind Nib; the bounce clears them | `spring_trap` "F1" (x 528) + `hidden_spikes` (x 480–528), `fire_with` F1 | The spikes rise under the take-off point; the held-right bounce carries Nib over them and over spike strip A (x 576–696) | RETAINED |
| R3 | Floor spring 2 does the same | `spring_trap` "F2" (x 792) + `hidden_spikes` (x 744–792); strip B (x 840–960) | Same as R2 | RETAINED |
| A1 | — | `hidden_spikes` "Landing" (x 960–1008) | LANDED + 0.25 s: the landing from F2 is not a resting place | ADDED |
| R4 | The third spring spawns ceiling spikes, so jump over it | `spring_trap` "S3" (x 1056) under the "Hood" (terrain, x 1008–1200, bottom y 420) + `hidden_spikes` on the hood's underside, `fire_with` S3 | A bounce on S3 kills (head apex y ≈ 341); a normal jump clears the hood by 60 pt | RETAINED |
| A2 | — | S3 step `{on: approach, to: (+120, 0), time: 0.6}` | When Nib lands past S3 (x ≥ 1080, LANDED), S3 slides after him at 200 pt/s toward the door (x 1212). Stopping under the hood means a bounce into its spikes | ADDED |

**Timing equivalence:** spawn-on-bounce as observed (the spikes appear on the bounce frame). A1: 15 f. A2: Nib
reaches the door 0.25 s before the spring reaches him at full run.

**Why ours is harder:** the reference lets Nib rest between the springs. Ours removes every resting point after F2
and adds one moving spring at the end.

**Intended solution:**
1. Walk onto the shelf spring holding right.
2. Bounce F1 and F2 holding right.
3. Keep going and jump over S3 at once.
4. Run into the door.

**Skip check:**
- The parapet is 96 pt: a jump (≈ 60) cannot clear it.
- The strips are 120 pt: a running jump (≈ 105) cannot clear one without its spring.
- Walking under the hood without jumping S3 is impossible: S3 is in the path.

**Visual Trap Consistency:** all springs use the official art; every spawned spike is hidden flush (terrain look);
the hood is plain terrain.
**Engine needs:** `spring_trap` (steps `on: approach`, `to`), `hidden_spikes`, `fire_with`.

### 007·2 · Bait Pit

**Reference sources:**
- reference L7 S2 (field notes "L7 S2", 14 attempts / 7 deaths);
- research status: COMPLETE.

**Reference order:** R1 → R2 → R3 → R4 → R5 → Door
**Our order:** R1 → R2 + A1 → R3 → R4 → R5 (inside A2) → Door

Room note: the floor top is y 480 (pits to y 576), so the pit bottoms stay above the controls band.

| ID | Reference trap | Our trap (component) | Logic & trigger | Status |
|---|---|---|---|---|
| R1 | Three pits; pits 1 and 3 have springs | Pit 1 (x 240–384), pit 2 (x 528–624), pit 3 (x 768–864), all 96 deep with floor spikes; `spring_trap` in pits 1 and 3 | Pit 1's bounce (apex ≈ 181 above the pit floor) lifts Nib onto the middle floor | RETAINED |
| R2 | Pit 2 has no spring; its spikes retract (bait) | `hidden_spikes` "P2" (inverse: up at start), zone LANDED on the middle floor | They retract when Nib lands on the middle floor. Pit 2 is too deep to leave by a jump | RETAINED |
| A1 | — | `spring_trap` "Bait" in pit 2 (`start_hidden`, `show` with R2, `launch` ≈ −456: a 40 pt bounce) | Same art as every spring, but it cannot lift Nib out of the 96 pt pit; the spikes come back 1.0 s after Nib enters | ADDED |
| R3 | Flying over pit 3 extends its spikes | `hidden_spikes` "P3ext" (x 792–840), zone over pit 3 (AIRBORNE) | A jump at the ledge face (x 864) falls back into pit 3 onto the extended spikes | RETAINED |
| R4 | Bouncing in pit 3 and leaving it raises a block with a spring at its edge | `moving_block` "Raised" (48 × 48 at x 720–768, terrain look) + `spring_trap` riding it (x 744), fired by pit 3's bounce then the exit zone (x 624–768, LANDED) | The block rises 48 pt in 0.3 s | RETAINED |
| R5 | Jump up beside the block and land on its far end for a high bounce | Raised spring at the block's right end | A jump from x ≈ 690, landing on the spring, bounces to the ledge (top 288) | RETAINED |
| A2 | — | `moving_block` "Raised" step: `wait` 1.2 s, sink back | R5 must follow at once (72 f). Bouncing in pit 3 again re-arms R4 (no softlock) | ADDED |

**Timing equivalence:** the reference's spike extension and raise are event-driven (no timer measured); ours keep
the same events. A2 is ours.

**Why ours is harder:** the bait now carries a spring, the strongest invitation in this level. The raised route
does not wait.

**Intended solution:**
1. Bounce in pit 1 holding right.
2. From the middle floor, jump pit 2 (do not enter it).
3. Drop into pit 3, bounce, and steer back left onto the floor.
4. When the block rises, jump at once from beside it and land on its spring.
5. Hold right to the ledge.

**Skip check:**
- The ledge face is 192 pt high: only the raised spring reaches it.
- Pit 3's own bounce reaches y ≈ 395, below the ledge top.
- Pit 2 can be jumped: it is 96 wide and a running jump needs 72.

**Visual Trap Consistency:** the bait spring and the raised spring are the official art; the raised block is
terrain; all spike changes are flush.
**Engine needs:** `spring_trap` (`start_hidden`, `show`, `launch`, `ride`), `hidden_spikes`, `moving_block`.

### 007·3 · Runaway Spring

**Reference sources:**
- reference L7 S3 (field notes "L7 S3": the pillar slides right ≈ 139 pt/s, ride ≈ 37 % duty, ≈ 3 s detach);
- research status: COMPLETE.

**Reference order:** R1 → R2 → R3 → Door
**Our order:** R1 → R2 + A1 → R3 → A2 → Door

| ID | Reference trap | Our trap (component) | Logic & trigger | Status |
|---|---|---|---|---|
| R1 | A spring on a pillar slides away after the first contact | `moving_block` "Pillar" (48 × 144 in a spike pit, x 288) + `spring_trap` (steps on the first bounce) | Both move right at 139 pt/s from the first bounce | RETAINED |
| R2 | After ≈ 3 s the spring detaches and floats on | The pillar's steps end at 3.0 s (≈ 417 pt); the spring's next step keeps going alone | The pillar stops; the spring floats on at the same height | RETAINED |
| A1 | — | The spring's step after the detach: 180 pt/s | Nib must re-sync the steering rhythm at the detach; every window stays within the D5 floor (≥ 6 f) | ADDED |
| R3 | Ride it with steering taps and bounce to the far ledge | Far ledge x 1008–1248, top 336 | The last bounce, held right, lands on the ledge | RETAINED |
| A2 | — | `spring_trap` "Pop" (x 1128, `start_hidden`, `show` on approach) under "Lintel" (terrain, bottom y 228) + `hidden_spikes` on the lintel, `fire_with` Pop | 0.3 s after Nib lands on the ledge, a spring rises between Nib and the door. A normal jump over it clears the lintel by 12 pt; a bounce hits the spikes | ADDED |

**Timing equivalence:** the reference speed (139 pt/s) and detach time (≈ 3 s) are kept. Ride duty ≈ 43 % before the
detach and ≈ 57 % after.

**Why ours is harder:** the detach changes the rhythm, and the landing is not the end.

**Intended solution:**
1. Jump onto the spring.
2. Bounce in place with short right taps.
3. Shorten the gaps between taps at the detach.
4. Hold right on the last bounce.
5. Jump over the pop-up spring and walk in.

**Skip check:**
- The pit is 768 pt: no jump crosses it.
- The far ledge is above the start height, so only the spring reaches it.

**Visual Trap Consistency:** the pillar is honest stone; the pop-up spring rises from a flush slot; the lintel is
terrain.
**Engine needs:** `moving_block`, `spring_trap` (`on: bounce`, `to`, `start_hidden`, `show`), `hidden_spikes`. The
detach is two step lists ending at the same time, so `ride` is not needed.

### 007·4 · Shaft

**Reference sources:**
- reference L7 S4 (field notes "L7 S4", 10 attempts / 5 deaths: dodge ≈ 50 pt, contacts 1.82 / 2.64 / 3.45 s);
- research status: COMPLETE.

**Reference order:** R1 → R2 → R3 → R4 → R5 → Door
**Our order:** R1 → R2 → A1 → R3 → R4 → R5 → A2 → Door

| ID | Reference trap | Our trap (component) | Logic & trigger | Status |
|---|---|---|---|---|
| R1 | The shaft spring dodges sideways while Nib falls | `moving_block` "Pedestal" (48 × 48) + `spring_trap` riding it, approach zone (falling Nib, y 300–480 of the shaft x 240–336) | It moves 48 left in 0.2 s; the shaft floor is spikes | RETAINED |
| R2 | Chained bounces under an overhang onto platform 1 | "Overhang" (terrain x 336–576, bottom y 288), "P1" (x 432–672, top 480) | Each bounce's head apex stays 5 pt under the overhang; steer right between contacts | RETAINED |
| A1 | — | `spring_trap` "S2" on P1 (x 576), step `{on: approach, to: (+48, 0)}` | Spring 2 runs right, the opposite way to R1; Nib follows it to x 636, clear of the overhang | ADDED |
| R3 | Ceiling spikes appear over the tall block | "Tall" (x 864–960, top 240) under "Ceil" (bottom y 96) + `hidden_spikes`, zone LANDED on Tall | Spring 3 (on P2, x 780) lifts Nib onto Tall; the spikes appear on the landing | RETAINED |
| R4 | A spring pops up past the tall block, so jump over it | `spring_trap` "Pop" (x 990 on the slab, `start_hidden`, `show` with R3) | A bounce on it reaches the ceiling spikes; a jump from Tall clears them by 33 pt | RETAINED |
| R5 | Drop down the far shaft and walk back to the door | Right shaft x 1152–1248; door at x 1008 on the corridor floor (y 576) | Walk back left under the slab | RETAINED |
| A2 | — | Spike carpet: 6 × `hidden_spikes` (48 pt each) chained by `chain_delay` 0.3 s from the right wall, zone LANDED at the shaft bottom | Starts 0.5 s after the landing at 160 pt/s (the L9 S4 carpet rhythm, U8c); the door is 192 pt away | ADDED |

**Timing equivalence:** the dodge (≈ 50 → 48 pt) and the contact rhythm (≈ 0.8 s) are kept.

**Why ours is harder:** spring 2 inverts the dodge just learned, and the walk back is no longer a free walk.

**Intended solution:**
1. Drop into the shaft and steer left into the dodging spring.
2. Bounce right under the overhang onto P1.
3. Follow spring 2 as it runs and bounce to P2.
4. Bounce spring 3 onto the tall block.
5. Jump over the pop-up spring onto the slab.
6. Drop down the right shaft and walk left to the door.

**Skip check:**
- The tall block is 336 pt above the pit: only spring 3 reaches it.
- A bounce on the pop-up kills.
- Walking off the slab without jumping lands on the pop-up.

**Visual Trap Consistency:** the pedestal is honest stone; the ceiling spikes, the pop-up slot and the carpet are
flush until they fire.
**Engine needs:** `moving_block`, `spring_trap` (`ride`, `on: approach`, `start_hidden`, `show`), `hidden_spikes`
with `chain_delay`.

### 007·5 · Shifting Row

**Reference sources:**
- reference L7 S5 (field notes "L7 S5": four springs 144 apart; shifts +46 / back / +46 / +46 at ≈ 0.86 / 1.67 /
  2.57 / 3.2 s);
- research status: COMPLETE.

**Reference order:** R1 → R2 → R3 → Door
**Our order:** R1 → R2 → R3 → A1 → A2 → Door

| ID | Reference trap | Our trap (component) | Logic & trigger | Status |
|---|---|---|---|---|
| R1 | Four springs over an open pit | 4 × `spring_trap` "Row1–4" (x 264 / 408 / 552 / 696, pad top y 432, floating) over a spike pit | Pitch 144 | RETAINED |
| R2 | The row shifts just before each contact, in a fixed pattern, ending with spring 4 beside the ledge | One shared step list (each pad, `fire_with` Row1): +48 at 0.86 s, back at 1.67 s, +48 at 2.57 s, +48 at 3.2 s | Each shift takes 0.12 s; spring 4 ends at x 792, beside the lip (x 840) | RETAINED |
| R3 | After the third contact, hold toward the ledge | Ledge top 336 | The bounce from spring 4, held right, lands past x 888 | RETAINED |
| A1 | — | `collapsing_floor` "Lip" (x 840–888, terrain look) | Drops 0.15 s after landing: a short last bounce dies | ADDED |
| A2 | — | `hidden_spikes` "Landing" (x 936–1032) | LANDED + 0.25 s: keep running to the door (x 1200) | ADDED |

**Timing equivalence:** the reference's +46 px shifts become +48 (one module); the shift times are kept.

**Why ours is harder:** the reference ends at the ledge; ours requires a full-length last bounce and then a
non-stop run.

**Intended solution:**
1. Hop the row in rhythm, following each shift.
2. After the third contact, hold right.
3. Land past the lip.
4. Keep running into the door.

**Skip check:**
- The pit is 648 pt.
- Skipping a spring needs 288 pt; a bounce reaches ≈ 183, so it falls into the pit.

**Visual Trap Consistency:** the springs float on hidden rails (the shift is the reference's surprise); the lip
and landing spikes are flush.
**Engine needs:** `spring_trap` (`to` steps, `fire_with`), `collapsing_floor`, `hidden_spikes`.

---

## Level 008 · Teleport Tiles (reference L8 "the tile sends you")

The reference rule in every stage (U3):
- touching a tile dissolves Nib; Nib reforms at the tile's exit 0.65 s later with no speed;
- an exit in mid-air drops Nib straight down (then normal air control);
- exits are fixed points, except a drifting tile's exit, which moves with it;
- exits are never next to another tile.

All tiles are `teleporter` with the same look (`_TileVisual`); exits are never drawn. The DEV overlays show them as
ghost Nibs.

Tiers (each ≥ the reference stage, inside the World 01 D4–D6 target):

| Stage | 008·1 | 008·2 | 008·3 | 008·4 | 008·5 |
|---|---|---|---|---|---|
| Reference | D3 | D5 | D4 | D5 | D5 |
| Ours | D4 | D6 | D5 | D6 | D6 |

### 008·1 · First Jumps

**Reference sources:**
- reference L8 S1 (field notes "L8 S1");
- U3 exits for S1;
- research status: COMPLETE.

**Reference order:** R1 → R2 → R3 → R4 → Door
**Our order:** R1 → R2 → A1 → R3 → R4 → A2 → Door

| ID | Reference trap | Our trap (component) | Logic & trigger | Status |
|---|---|---|---|---|
| R1 | Two pits too wide to jump | Pit 1 (x 288–576) and pit 2 (x 720–1008), 288 pt each, spiked | — | RETAINED |
| R2 | Tile 1 drops Nib past pit 1 | `teleporter` T1 (start floor, x 192), exit (600, 240) | Nib falls onto the pillar's near edge | RETAINED |
| A1 | — | `collapsing_floor` "PillarLip" (x 576–624, terrain look) | LANDED + 0.25 s: walk on toward tile 2 at once | ADDED |
| R3 | Tile 2 drops Nib over pit 2's spikes, and a narrow shaft holding tile 3 opens during the fall | T2 (pillar, x 648), exit (864, 240); `moving_block` "Lid" (48 pt of the pit floor, x 816–864, terrain look) `fire_with` T2 | The lid slides away on T2's use, opening a 48 pt shaft with T3 at its floor | RETAINED |
| R4 | Steer into the shaft; tile 3 drops Nib beside the door, on its far side | T3 (shaft floor), exit (1176, 288); door at x 1104 | Steer ≈ 48 pt left during a ≈ 0.5 s fall; walk back left into the door | RETAINED |
| A2 | — | `hidden_spikes` "Landing" (x 1152–1200) | LANDED + 0.25 s: turn back into the door at once | ADDED |

**Timing equivalence:** 0.65 s dissolve (U3); the reference's ≈ 0.4 s steer into the shaft becomes ≈ 0.2 s of
held input inside a 0.5 s fall.
**Why ours is harder:** each reform is followed by a beat that kills a pause.
**Intended solution:**
1. Walk into tile 1.
2. Walk right off the lip.
3. Walk into tile 2.
4. Steer left into the shaft.
5. Turn and walk left into the door.

**Skip check:** both pits are 288 pt (jump ≈ 105); the shaft is closed until T2 is used.
**Visual Trap Consistency:** the lid and the pillar lip are terrain; the landing spikes are flush; the tiles are
identical.
**Engine needs:** `teleporter`, `moving_block`, `collapsing_floor`, `hidden_spikes`.

### 008·2 · Drifter

**Reference sources:**
- reference L8 S2 (field notes "L8 S2", 9 attempts / 8 deaths);
- U3 (the drifting exit moves with its tile);
- U7 (drift ≈ 67 pt/s);
- research status: COMPLETE.

**Reference order:** R1 → R2 → R3 → R4 → R5 → R6 → Door
**Our order:** R1 → R2 → R3 → R4 + A1 → R5 → R6 → A2 → Door

| ID | Reference trap | Our trap (component) | Logic & trigger | Status |
|---|---|---|---|---|
| R1 | No floor: a fall kills | Spike floor at the bottom (x 48–912) | — | RETAINED |
| R2 | A low ceiling blocks jumps; a narrow slot cannot be jumped through | Ceilings 48 pt over P1, P2 and P3 (12 pt over Nib); slot x 528–576 between P2 and a column | No jump anywhere on the top tier | RETAINED |
| R3 | Tile 1 drifts, and its exit drifts with it | `teleporter` T1 on a `moving_block` raft (x 240, y 336), `exit_follows`, exit offset (+168, −96) (review fix: +144 could reform Nib inside the column) | The raft drifts right at 67 pt/s from the first use. Use 1 puts Nib on P2 (x 408); any use under the slot puts Nib on P3 (x 660–756) | RETAINED |
| R4 | Tile 2 under the slot falls away (a trap) | T2 on a `falling_block` ledge (x 528, y 432) | Dropping early lands on T2; the ledge falls with Nib (death) | RETAINED |
| A1 | — | `collapsing_floor` "P2Edge" (x 480–528, terrain look) | Drops 0.4 s after Nib stands on it: waiting at the slot's edge kills; wait further back and walk in on time | ADDED |
| R5 | Wait ≈ 4.6 s, then drop through the slot as tile 1 passes under | The raft is under the slot ≈ 4.3 s after its start | — | RETAINED |
| R6 | Tile 3 dodges to the wall when approached; meet it there | T3 on raft 3 (x 768, y 480), step `on: approach` (Nib on P3) `to` (+48), against the door column; exit (1104, 144) above the shelf | Walk off P3 and steer right | RETAINED |
| A2 | — | Raft 3 second step: `on: approach` (falling Nib below y 400), `to` (−48) | It steps back as Nib falls: re-steer left (≈ 0.2 s; D6 floor 5 f) | ADDED |

**Timing equivalence:** drift 67 pt/s (U7); the slot passage ≈ 4.3 s (reference ≈ 4.6 s).
**Why ours is harder:** the natural waiting spot is a trap, and the final dodge has a second step.
**Intended solution:**
1. Drop onto tile 1.
2. On P2, wait away from the slot edge.
3. Walk off into the slot as the raft passes under it.
4. On P3, walk off the end and steer right to tile 3, then left as it steps back.
5. Walk to the door.

**Skip check:** the slot cannot be crossed (low ceiling); the door column is full height; nothing else reaches the
shelf.
**Visual Trap Consistency:** the rafts and the bait ledge are honest stone; P2Edge is terrain; all tiles are
identical.
**Engine needs:** `teleporter` (`exit_follows`, steps `on: approach`), `moving_block`, `falling_block`,
`collapsing_floor`. The tile riding a raft uses the same step list as the raft (no `ride` needed).

### 008·3 · Compartments

**Reference sources:**
- reference L8 S3 (field notes "L8 S3");
- U3 exits for S3;
- research status: COMPLETE.

**Reference order:** R1 → R2 → R3 → R4 → R5 → Door
**Our order:** R1 (bait) → R2 + A1 → R3 → R4 → A2 → R5 → Door

| ID | Reference trap | Our trap (component) | Logic & trigger | Status |
|---|---|---|---|---|
| R1 | The tile next to spawn is bait: it drops Nib into a sealed column | `teleporter` A (x 552, next to the spawn at x 660), exit (96, 96) above the sealed spiked column (x 48–144) | Death | RETAINED |
| R2 | Walking on retracts the corridor ceiling; climb to the upper corridor | `moving_block` "Hatch" (lower ceiling x 1008–1104, terrain look, closing flush over the end block x 1056–1104), zone x 768–864 (review fix: before, a closed hatch let Nib climb without R2) | When it opens, jump onto the end block (48), then up and a little left onto the upper floor (48) | RETAINED |
| A1 | — | Hatch step `wait` 1.5 s, close | A 90 f window (closing on Nib crushes); walking back past the zone opens it again | ADDED |
| R3 | A pit opens above the bait tile; jump it | `moving_block` "Trap" (upper floor x 528–624, terrain look), zone walking left on the upper floor | A 96 pt gap; a running jump needs 72 | RETAINED |
| R4 | One tile retreats | `teleporter` B (x 336), step `on: approach` `to` (−144), against the column pillar; exit (240, 264) on the notch | Nib walks after it to the wall | RETAINED |
| A2 | — | `moving_block` "Trap2" (top floor x 624–720) + `hidden_spikes` on the upper floor below it, zone walking right on the top floor | R3 again one floor up, now over spikes | ADDED |
| R5 | One tile dodges to a wall; meet it there | `teleporter` C on raft C (x 1008, top y 396, so the climb's jump clears it by 12 pt), step `on: approach` `to` (+48) against the door column; exit (1176, 144) | Drop off the top floor's end and steer right | RETAINED |

**Timing equivalence:** event-driven, as in the reference.
**Why ours is harder:** the climb is timed, and the top floor repeats the trapdoor with a deadly landing.
**Intended solution:**
1. Ignore tile A and walk right.
2. Climb through the hatch at once.
3. Walk left on the upper floor and jump the new pit.
4. Follow tile B to the wall.
5. From the notch, walk right and jump trapdoor 2.
6. Drop and steer onto tile C.
7. Walk into the door.

**Skip check:** each floor is sealed except through the hatch, tile B and tile C; the door room is behind a
full-height column.
**Visual Trap Consistency:** hatch, trapdoors and the notch are terrain; raft C is stone; all tiles are identical.
**Engine needs:** `teleporter` (steps `on: approach`), `moving_block`, `hidden_spikes`.

### 008·4 · Push-back

**Reference sources:**
- reference L8 S4 (field notes "L8 S4", 8 attempts / 7 deaths);
- U3 (reform standing ≈ 2 modules behind the contact);
- U7 (one approach cycle ≈ 1.33 s);
- research status: COMPLETE.

**Reference order:** R1 → R2 (× 6) → R3 → R4 → Door
**Our order:** R1 → R2 (× 6, with A1) → R3 → R4 + A2 → Door

| ID | Reference trap | Our trap (component) | Logic & trigger | Status |
|---|---|---|---|---|
| R1 | A tile at body height that cannot be jumped | `teleporter` V (wall tile, 6 × 96, the full corridor height), corridor 96 pt tall | — | RETAINED |
| R2 | Each touch sends Nib back, steps the tile on and drops one floor chunk | V: `exit_follows`, exit offset (−96, 0) standing; steps `on: use` `to` (+96); 5 × `collapsing_floor` chunks K1–K5 chained to the uses (1.4 s each) | Six approaches, all kept | RETAINED |
| A1 | — | The chunk order is K1 → K5, from the start side | The space behind Nib disappears; there is no backing off | ADDED |
| R3 | On the sixth approach the floor collapses, one chunk comes to rest low, and a tile spawns beside it | Use 6: V hides; `collapsing_floor` "Far" (x 768–1104) drops; `moving_block` "Rest chunk" ends at y 528 (x 816–912); `teleporter` N (`start_hidden`) beside it | Nib falls with the floor | RETAINED |
| R4 | Steer onto the chunk and walk into the new tile | N's exit (1176, 432) on the door floor | — | RETAINED |
| A2 | — | Rest chunk step `wait` 0.5 s, sink 48 pt/s into the spikes | 30 f to walk into N | ADDED |

**Timing equivalence:** an approach cycle ≈ 1.33 s (U7) → about 8 s of setup per try (the research weakness is
kept, not lengthened).
**Why ours is harder:** no safe space behind, and the last chunk is not a resting place.
**Intended solution:**
1. Walk into the tile six times.
2. Fall with the collapse and steer onto the low chunk.
3. Walk into the new tile at once.

**Skip check:** the tile fills the corridor height; the door floor is behind a column.
**Visual Trap Consistency:** the chunks are terrain; all tiles are identical.
**Engine needs:** `teleporter` (`exit_follows`, steps `on: use`, `start_hidden`, `hide`), `collapsing_floor`,
`moving_block`, chains.

### 008·5 · Hunter

**Reference sources:**
- reference L8 S5 (field notes "L8 S5", 6 attempts / 5 deaths);
- U4 (the hunter is scripted, not reactive);
- U3 exits for S5;
- research status: COMPLETE.

**Reference order:** R1 → R2 → R3 → R4 → Door
**Our order:** R1 → R2 → R3 + R4 (with A1) → A2 → Door

| ID | Reference trap | Our trap (component) | Logic & trigger | Status |
|---|---|---|---|---|
| R1 | An open pit | Spike floor x 144–1104 | — | RETAINED |
| R2 | Two floating blocks just under the ceiling, so no jumping | B1 (x 336–432) and B2 (x 720–816), 48 pt under the ceiling | — | RETAINED |
| R3 | A floating bait tile moves over the tile Nib heads for, in a scripted order, and drops Nib to death | `teleporter` H (same look), exit off the room (death); steps advanced by Nib's progress | Script: over T2 at the start → over T3 after transfer 2 → over T5 after transfer 3 → over T4 (spent) at transfer 4 → in front of the door at transfer 5 | RETAINED |
| R4 | A fixed sequence of five tiles avoids the hunter | Row T1 (x 168) → B1; T3 (x 288, under B1's left edge) → B1; T2 (x 432, under its right edge) → B2; T4 (x 816) → exit (1056, 96), falling onto T5 (x 1032) → door ledge at x 1128 (left of the hunter's last spot) | The far tile first (T3), which moves the hunter off the near one | RETAINED |
| A1 | — | `collapsing_floor` "B2" (terrain look) | 1.0 s after Nib arrives (60 f to step off its right edge) | ADDED |
| A2 | — | H's last step: a wall tile (6 × 48) in front of the door at x 1164 | Nib reforms at x 1128; jump over it (no ceiling on the ledge) | ADDED |

**Timing equivalence:** the script advances on events, as in the reference (U4); no timer.
**Why ours is harder:** no waiting on block 2, and the hunter makes one last move at the door.
**Intended solution:** T1, T3, T2, T4 (falling onto T5), then jump over the hunter into the door.
**Skip check:** jumping is blocked under the ceiling; the pit is 960 pt; the door ledge is reached only by T5's exit.
**Visual Trap Consistency:** the hunter is the same art as every tile (the reference's lie); blocks are terrain.
**Engine needs:** `teleporter`, `collapsing_floor`. **Small extension at implementation:** a step event that
waits for another trap's signal (`on: "signal"` with a source path), so H can advance on the other tiles' `used`
signals. Today `on` covers only `now`, `approach` and this tile's own `use`.

---

## Level 009 · Size Domes (reference L9 "your body changes size")

The reference rule (corrected by U8a–U8d and U10): domes on floors and ceilings change Nib's body on touch. Most
changes are gradual: they start after a short delay, then grow steadily. Some changes are timed, and none slows
the fall. Every dome is a `body_dome` with the same look (since 2026-12-16 the reference stepped mound, see the QA report's "Dome look"). Death or Restart always resets the form.

Forms used (Player collider 24 × 36 pt):

| Form | Body | Used in |
|---|---|---|
| TALL | 24 × 72 | 009·1, 009·2 |
| TINY | 12 × 9 (jump ≈ 34) | 009·1, 009·2, 009·5 |
| THIN | 12 × 36 | 009·3 |
| WIDE | 216 × 36 | 009·3 |
| VERY_WIDE | up to wall to wall | 009·4 |
| WIDE_FLAT | ≈ 340 × 14 | 009·5 |

Tiers (each ≥ the reference stage, inside the World 01 D4–D6 target):

| Stage | 009·1 | 009·2 | 009·3 | 009·4 | 009·5 |
|---|---|---|---|---|---|
| Reference | D3 | D6 | D4 | D4 | D3 |
| Ours | D4 | D6 | D5 | D5 | D5 |

### 009·1 · Grow, Shrink

**Reference sources:**
- reference L9 S1 (Claude, 3 attempts / 2 deaths);
- research status: COMPLETE (growth starts ≈ 0.6 s after the touch, ≈ 45 pt/s).

**Reference order:** R1 → R2 → R3 → R4 → Door
**Our order:** R1 → R2 → R3 → A1 → A2 → R4 → Door

Room note: the floor top is y 528, stepping down to 576 after the pit.

| ID | Reference trap | Our trap (component) | Logic & trigger | Status |
|---|---|---|---|---|
| R1 | A floor dome makes Nib grow tall, starting late | `body_dome` TALL (x 144, `delay` 0.6, `grow_time` 0.8) | Nib grows from 36 to 72 at 45 pt/s | RETAINED |
| R2 | Tall Nib dies on ceiling spikes, so run while still short | "Low" ceiling (x 240–432) with spikes, clearance 66 | At full run Nib leaves it at 1.13 s with a height of 60 (≈ 8 f of margin) | RETAINED |
| R3 | A ceiling dome shrinks Nib very small: a pit's spikes go away and Nib fits under a column | `body_dome` TINY (ceiling, x 528, reached by tall Nib's jump only); `hidden_spikes` "PitSp" (inverse, retract) `fire_with` the dome; "Column" (x 816–912) with a 12 pt slit | — | RETAINED |
| A1 | — | PitSp `wait` 1.5 s, rise again | Drop past the step-down at once | ADDED |
| A2 | — | `moving_block` "Column" (terrain look), zone under it | Comes down 12 pt 0.6 s after tiny Nib enters (96 pt at 244 pt/s = 0.4 s; review fix: 0.5 s left 3.6 f, under the 5 f hard floor; 0.6 s leaves 9.6 f, the D4 floor is 7 f) | ADDED |
| R4 | A last floor dome would grow Nib from floor to ceiling into a spike block, so hop it | `body_dome` (`custom_scale` ×(1, 8)) under the spiked "Block" | Tiny's hop (≈ 34) clears the dome. Since 2026-12-16 the 30 × 18 dome sits in a 30 × 12 floor notch (6 pt above the floor), so the take-off window stays x 972–1002, as before | RETAINED |

**Timing equivalence:** delay 0.6 s and ≈ 45 pt/s as measured.
**Why ours is harder:** the tiny phase is timed twice.
**Intended solution:**
1. Walk right over the dome and keep running.
2. Jump into the ceiling dome.
3. Drop down the step and slip under the column without stopping.
4. Hop the last dome.

**Skip check:** normal Nib cannot reach the ceiling dome (its jump stops 12 pt short) and does not fit under the
column; tall Nib cannot pass the column either.
**Visual Trap Consistency:** all domes alike; the column and the ceilings are terrain; the spikes are the official
art.
**Engine needs:** `body_dome` (`custom_scale`), `hidden_spikes`, `moving_block`.

### 009·2 · Strand

**Reference sources:**
- reference L9 S2 (user clear; Claude 18 runs, no clear);
- U10 (big ≈ 0.9 s, tiny ≈ 1.2 s, hole ≈ 1.5 s, the platform rises);
- research status: COMPLETE.

**Reference order:** R1 → R2 → R3 → R4 → R5 → Door
**Our order:** R1 → R2 → R3 → R4 → R5 + A1 → A2 → Door

| ID | Reference trap | Our trap (component) | Logic & trigger | Status |
|---|---|---|---|---|
| R1 | Grow, then hit a ceiling dome and shrink to tiny | `body_dome` TALL (floor, x 120) → tall head meets `body_dome` TINY (ceiling, x 216, bottom 468) | Tall at ≈ 0.9 s, tiny at ≈ 1.2 s | RETAINED |
| R2 | The shrink opens a hole by the start (death if waiting) and raises a platform across the pit, with gaps at both ends | `collapsing_floor` "Hole" (x 192–288, under the ceiling dome) + `moving_block` "Platform" (x 336–864, stone, rises 48 pt in 0.3 s), both `fire_with` the tiny form, the hole `chain_delay` 0.3 (review fix: the hole began at x 168 and the platform had no rise time, so tiny Nib could not escape) | Gaps of 48 pt at both ends. Tiny walks right and jumps at the hole's edge onto the rising platform (take-off window ≈ 6–8 f, D6) | RETAINED |
| R3 | Tiny Nib jumps very low, and the far dome cannot be avoided | `body_dome` "R" (x 957–987, 30 × 18 since 2026-12-16; was 48 × 48) | Was: tiny's hop (≈ 34) cannot clear 48 pt. Now a tiny hop from x ≈ 924–932 (≈ 2 f) clears it; see "Dome trigger 30 × 18" below | RETAINED |
| R4 | The far dome makes Nib large; cross back over the platform while large | R = TALL, under the "Hood" (x 912–1032) with spikes, clearance 60 | Tall Nib under the hood dies: retreat left onto the platform during the 0.6 s delay | RETAINED |
| R5 | An uncued timed revert to normal at ≈ 1.3 s; a normal jump clears the last gap | R `revert_after` 1.3; last gap x 1080–1176 (96 pt; was 72 until the 2026-12-16 fix) | No cue (as in the reference) | RETAINED |
| A1 | — | `collapse_wave` on the platform from its left end at 200 pt/s, `fire_with` R's `form_reverted` | Nib cannot wait far left; walk right as soon as the body is normal | ADDED |
| A2 | — | "Takeoff" (x 1032–1080, terrain look): since 2026-12-16 a one-tile `collapse_wave` that waits sunk below the room and rises in 0.3 s with R's `form_reverted` | 0.3 s after Nib stands on it, it drops: run and jump in one motion | ADDED |

**Timing equivalence:** U10 timings; revert 1.3 s.
**Why ours is harder:** the reference already sits at D6. The additions take away the safe wait on the platform
and the stop before the gap, but no window goes under the D6 floor (5 f); the smallest is 18 f.

**Decision for review:** R5 stays uncued, as in the reference. A 0.3 s body flicker before the revert would be a
state cue, not a route hint. The research flagged the blind deaths as this stage's weakness.

**Intended solution:**
1. Walk right: grow, shrink.
2. Hop onto the platform and cross it.
3. Touch the far dome and back off onto the platform at once.
4. When Nib is normal again, run right under the hood and jump the last gap from its end.

**Skip check:**
- Tiny Nib can hop the 30 × 18 far dome, but without R's revert there is no take-off edge: the gap from the hood's end to the far ledge is 144 pt (normal reach ≈ 117 with coyote), so a body that skipped R is stuck (bot: dies).
- Running on after touching R (the 370 f walk-through found 2026-12-16) fails the same way: the edge is still sunk, and waiting under the hood is death (bot: every wait and take-off dies).
- Tall Nib cannot stand under the hood.
- The last gap needs a normal jump: 96 pt since 2026-12-16 (tiny lands ≈ 5 pt short). The old 72 pt gap was not enough: tiny cleared it.

**Visual Trap Consistency:** all domes alike; the platform is honest stone (the reference shows it as an object);
the hole and the take-off edge are terrain.
**Engine needs:** `body_dome` (`revert_after`, `form_reverted`), `collapsing_floor`, `collapse_wave`,
`moving_block`.

### 009·3 · Thin, then Wide

**Reference sources:**
- reference L9 S3 (user clear, Claude replay);
- U8a (the crack);
- U8b (the wide form);
- research status: COMPLETE. The crack's trigger is a position (two runs agree on it, not on the time).

**Reference order:** R1 → R2 → R3 → R4 → Door
**Our order:** R1 (A2) → R2 → R3 (A1) → R4 → Door

| ID | Reference trap | Our trap (component) | Logic & trigger | Status |
|---|---|---|---|---|
| R1 | An upper dome makes Nib tall and thin, so Nib can drop down a narrow shaft | `body_dome` THIN (x 864 on the upper floor); shaft 18 pt (x 510–528) against the divider (x 492–510, down to y 240) | Normal Nib walks over the 18 pt shaft; thin (12 pt) falls in | RETAINED |
| A2 | — | `moving_block` "Lid" over the shaft, `wait` 1.5 s after the form completes | The drop is a 90 f window | ADDED |
| R2 | On the lower floor a crack opens and widens; jump it early | `collapsing_floor` "Crack" (20 pt at x 608–628), zone ≈ 50 pt ahead of Nib; "Widen" (x 628–800) `chain_delay` 0.98, drops over 0.55 s | Thin falls into a 20 pt crack if it keeps walking | RETAINED |
| R3 | A lower dome makes Nib wide and flat; wide Nib bridges the gap | `body_dome` WIDE (x 816, `delay` 0.1, `grow_time` 0.9) | Wide (216 pt) walks back over the 192 pt pit without dipping | RETAINED |
| A1 | — | The pit's right edge widens on (to 240 pt, never into the left floor) 2.5 s after it reached 192 | Wide must cross at once (150 f) | ADDED |
| R4 | T-shaped springs on blocks bounce wide Nib up to the door ledge | 2 × `spring_trap` on stems (x 192 and 264, pad top flush with the floor), custom launch (apex ≈ 260) | Only a wide body reaches the stems (they are 144 pt off the floor edge); hold left at once (clears the divider by 37 pt) and land on the 96 pt lip (x 48–144, door at x 96). Review fix: the first geometry made the wide body hit the divider and miss a 72 pt lip. To verify in the fixture: a walking wide body triggers a flush pad | RETAINED |

**Timing equivalence:** U8a and U8b numbers.
**Why ours is harder:** both forms now come with a time limit.
**Intended solution:**
1. Walk left over the dome.
2. Drop down the shaft at once.
3. Walk right and jump the crack as it opens.
4. Touch the wide dome.
5. Walk back left over the pit.
6. Bounce on the T-springs and steer left onto the lip.

**Skip check:**
- Normal Nib cannot enter the shaft.
- Thin Nib cannot reach the stems (144 pt; jump ≈ 105).
- The lip is 240 pt above the floor; only the custom springs reach it.

**Visual Trap Consistency:** all domes alike; the springs are the official art on honest stone stems; crack and lid
are terrain.
**Engine needs:** `body_dome`, `collapsing_floor`, `moving_block`, `spring_trap` (`launch`).

### 009·4 · Wide Climb

**Reference sources:**
- reference L9 S4 (user clear);
- U8c (one run, corrected: no stair trigger, slow growth, no slow fall, a spike carpet);
- research status: COMPLETE for the design. Whether the shrink is timed or position-based is not separable from one
  run. **DESIGN ASSUMPTION:** ours uses a timer (2 s hold, then a 1.2 s shrink). This is not verified behaviour of
  the reference.

**Reference order:** R1 → R2 (with R4 running) → R3 → Door
**Our order:** R1 → R2 (R4 + A1 running) → R3 + A2 → Door

| ID | Reference trap | Our trap (component) | Logic & trigger | Status |
|---|---|---|---|---|
| R1 | One floor dome starts a slow growth to wall-to-wall width | `body_dome` VERY_WIDE (x 192, `delay` 0.35, `grow_time` 2.5) | The body grows while Nib climbs; it never grows into a solid | RETAINED |
| R2 | Static blocks form stairs | B1–B4 (96 pt each, rise 48) | Ordinary hops | RETAINED |
| R3 | The very wide body rests on the top block and the shelf at once; held ≈ 2 s, then it shrinks over 1.2 s while Nib walks onto the shelf | 192 pt gap between B4 and the shelf; `revert_after` 2.0 with a 1.2 s shrink | A normal jump cannot cross 192 pt | RETAINED |
| R4 | A spike carpet creeps from the far wall along the floor (one 48 pt spike per 0.30 s), then onto stair 1 | 8 × `hidden_spikes` chained by `chain_delay` 0.30 from the left wall (behind Nib) along the floor to stair 1, `fire_with` the dome + 0.5 s (review fix: in our layout the stairs and the shelf fill the right side, so a carpet from the right wall could never reach stair 1; the logic, a carpet creeping along the floor then onto stair 1, is unchanged) | ≈ 160 pt/s | RETAINED |
| A1 | — | 2 more carpet modules on stair 2 | No rest on stair 2 | ADDED |
| A2 | — | `moving_block` "B4" (terrain look) | Sinks 0.5 s after the wide body rests on it; walk right during the shrink | ADDED |

**Timing equivalence:** U8c numbers (growth ≈ 2.5 s, hold ≈ 2 s, shrink ≈ 1.2 s, carpet 0.30 s per spike).
**Why ours is harder:** the carpet reaches higher, and the top block does not wait.
**Intended solution:**
1. Walk over the dome.
2. Hop up the stairs at once.
3. Stand on the top block while very wide.
4. Walk right as the body shrinks, onto the shelf.

**Skip check:** the shelf face is 192 pt high; the gap is 192 pt (jump ≈ 105).
**Visual Trap Consistency:** the dome is like every dome; the stairs and B4 are terrain; the carpet is flush.
**Engine needs:** `body_dome` (VERY_WIDE, `revert_after`). The shrink time is a parameter at implementation
(today the shrink uses `grow_time`). Also `hidden_spikes` chains and `moving_block`.

### 009·5 · Size Chamber

**Reference sources:**
- reference L9 S5 (user clear, 0 deaths);
- U8d (one run);
- research status: COMPLETE for the design.

**Reference order:** R1 → R2 → R3 → R4 → Door
**Our order:** R1 → R2 + A1 → R3 → R4 → A2 → Door

| ID | Reference trap | Our trap (component) | Logic & trigger | Status |
|---|---|---|---|---|
| R1 | A floor dome makes Nib tiny; a hole opens ahead in the top floor (only tiny fits) and drops Nib into a sealed chamber | `body_dome` TINY (x 192, `grow_time` 0.6); `moving_block` "HoleP" (20 pt, terrain look), `chain_delay` 0.3; a gate blocks the top floor | — | RETAINED |
| R2 | A ceiling dome, touched with a jump, puts spikes on both chamber walls and grows Nib through normal and wide to very wide and flat (≈ 2.8 s) | `body_dome` WIDE_FLAT (ceiling, x 408, bottom 492, `grow_time` 2.8) + 2 × `hidden_spikes` (walls) `fire_with` it | Tiny's jump reaches the dome | RETAINED |
| A1 | — | `hidden_spikes` under the dome (x 384–480), `chain_delay` 0.5 | Nib must leave the centre while growing, between the wall spikes | ADDED |
| R3 | At the peak a shaft opens in the chamber ceiling and a spring appears under it, in the same frames; Nib reverts to normal | `moving_block` "Lid" (44 pt) and `spring_trap` (`start_hidden`) `fire_with` the dome's `form_applied`; `revert_after` 0.0 + a NORMAL step (0.6 s) | — | RETAINED |
| R4 | The spring launches normal Nib up the shaft; a missed steer drops back in (no death); walk to the door | Spring with a custom launch (288 pt to the top floor) | — | RETAINED |
| A2 | — | `body_dome` `custom_scale` ×(1, 4) (x 1104) under a spiked lintel | Hop it (normal hop clears the lintel spikes by 4 pt) | ADDED |

**Timing equivalence:** U8d numbers (tiny 0.6 s, hole +0.3 s, growth ≈ 2.8 s, shaft 0.14 s, revert 0.6 s).
**Why ours is harder:** the reference is a calm finale (D3). Ours makes the growth a positioning task and ends with
a hop under spikes.
**Intended solution:**
1. Walk right over the dome; fall into the hole.
2. Jump into the ceiling dome.
3. Move away from the centre while growing.
4. Take the spring up the shaft and steer right.
5. Hop the last dome into the door.

**Skip check:** the gate blocks the top floor; the chamber is sealed until the shaft opens.
**Visual Trap Consistency:** all domes alike; the hole, the lid and the gate are terrain; the spring rises from a
flush slot.
**Engine needs:** `body_dome` (WIDE_FLAT, `custom_scale`, `form_applied`), `moving_block`, `spring_trap`,
`hidden_spikes`.

---

## Level 010 · Door Games (reference L10 "the door lies", chest node)

The reference rule: the door is the trap. It retreats, builds a bridge away from itself, runs for the spikes,
fakes itself, and finally obeys Nib's input. Every door, real or fake, uses the official door art.

Tiers (each ≥ the reference stage, inside the World 01 D4–D6 target):

| Stage | 010·1 | 010·2 | 010·3 | 010·4 | 010·5 |
|---|---|---|---|---|---|
| Reference | D4 | D4 | D3 | D4 | D4 |
| Ours | D5 | D5 | D5 | D6 | D6 |

### 010·1 · Retreat

**Reference sources:**
- reference L10 S1 (Claude, 9 attempts / 5 deaths);
- research status: COMPLETE.

**Reference order:** R1 → R2 → R3 → R4 → R5 → Door
**Our order:** R1 → R2 (R3 on each jump) → R4 → R5 + A2 → A1 → Door

| ID | Reference trap | Our trap (component) | Logic & trigger | Status |
|---|---|---|---|---|
| R1 | On approach the door slides away and floor spikes pop where it stood | `moving_exit` (anchors x 600 → 840 → 1080), zone 60 pt before the door; `hidden_spikes` (3 modules) at the old spot | ≈ 120 pt in the reference, 240 pt here (room for the return-path spacing of R3) | RETAINED |
| R2 | The same happens a second time | Second anchor and spike set | — | RETAINED |
| R3 | Jumping toward the door pops spikes where Nib lands | `hidden_spikes` (1 module, 48 pt) at the landing spot after each spike set, LANDED + 0.2 s (the reference's "land, jump") | Review fix: every strip on the way back is ≤ 72 pt with ≥ 48 pt of floor between strips; with the old spacing the strips merged into 120 pt, which no jump clears | RETAINED |
| R4 | The door sinks and reappears by the spawn | Third anchor (x 192), a sink and a rise (0.4 s) | — | RETAINED |
| R5 | On the way back a spike set creeps after Nib | `sliding_hazard` "Creeper" (2 spikes) from x 888 toward the door | — | RETAINED |
| A1 | — | Fourth anchor (x 96, at the wall) + `hidden_spikes` at x 168–216 | The returned door retreats once more as Nib comes near; jump the new spikes | ADDED |
| A2 | — | Creeper speed 260 pt/s, start `chain_delay` 0.6 s | Faster than Nib's run: any hesitation before the jumps is caught | ADDED |

**Timing equivalence:** event-driven as in the reference; the creeper is ours.
**Why ours is harder:** one more retreat, and the way back is timed.
**Intended solution:**
1. Walk right.
2. Jump each spike set as the door slides.
3. When the door sinks, turn back.
4. Jump the two spike sets.
5. Jump the last set by the wall and walk in.

**Skip check:** the door moves away from every direct approach; the anchors are fixed.
**Visual Trap Consistency:** the official door; spikes are flush until they pop.
**Engine needs:** `moving_exit`, `hidden_spikes`, `sliding_hazard`.

### 010·2 · Stepping Pads

**Reference sources:**
- reference L10 S2 (user, ≥ 5 deaths);
- research status: COMPLETE.

**Reference order:** R1 → R2 → R3 → R4 → Door
**Our order:** R1 → R2 + A1 → R3 → R4 → A2 → Door

| ID | Reference trap | Our trap (component) | Logic & trigger | Status |
|---|---|---|---|---|
| R1 | A spike field with one pad | Field x 288–1104; `moving_block` "P1" (72 × 24, stone) | — | RETAINED |
| R2 | Each landing spawns the next pad further from the door | P2–P5 (`start_hidden`, `show` on the previous pad's LANDED), pitch 168 | Gaps of 96 pt (a running jump needs 72) | RETAINED |
| A1 | — | Each pad sinks if Nib stands on it for 1.0 s without a break; leaving earlier resets it (small extension: a stand timer that cancels on exit) | No waiting on the way out. Review fix: "sink 1.0 s after the landing" removed the pads before the return, so the stage was impossible | ADDED |
| R3 | At the end the real door appears back on the safe floor | The far door hides on P5's landing; `moving_exit` appears at x 96 | — | RETAINED |
| R4 | The pads sink into the spikes within ≈ 2 s, in order; hop back quickly | Sink wave from P5 to P1: P5 at +0.3 s, then each pad 0.45 s later, each sinking in 0.4 s (`fire_with` P5's landing). Nib's hop back takes ≈ 0.45 s per pad, so each take-off window is ≈ 18 f | — | RETAINED |
| A2 | — | `hidden_spikes` at the safe floor's edge (x 240–288) | LANDED + 0.25 s: keep running to the door | ADDED |

**Timing equivalence:** the sink completes ≈ 2 s after the end landing, as observed.
**Why ours is harder:** the outward trip has no pauses, and the landing back is not safe.
**Intended solution:** hop out on each spawn without stopping, hop straight back, and run past the edge into the
door.
**Skip check:** the field is 816 pt; pads appear only on landings; the far ledge is a dead end.
**Visual Trap Consistency:** the pads are honest stone; the far door is the official art and simply goes.
**Engine needs:** `moving_block` (`start_hidden`, `show`), `moving_exit`, `hidden_spikes`.

### 010·3 · Zigzag

**Reference sources:**
- reference L10 S3 (user, 1 death);
- research status: COMPLETE.

**Reference order:** R1 → R2 → R3 → Door
**Our order:** R1 (A1, A2) → R2 → R3 → A3 → Door

| ID | Reference trap | Our trap (component) | Logic & trigger | Status |
|---|---|---|---|---|
| R1 | A descending zigzag corridor | Floors at y 192, 384 and 576 (144 pt clearance), drops at the right, then the left | — | RETAINED |
| A1 | — | `falling_block` "Chunk" (ceiling of floor 2, x 624–720, terrain look), zone GROUNDED under it | Falls 0.35 s after Nib passes: keep running | ADDED |
| A2 | — | `collapsing_floor` "Land" (x 48–144) | 0.3 s after the landing: run right at once | ADDED |
| R2 | At the bottom the door slides toward a spike bed as Nib approaches | `moving_exit` from x 600 to the bed (x 1104) at 150 pt/s, zone Nib at x ≥ 360 | — | RETAINED |
| R3 | A spike bump pops up in front of Nib; jump it and catch the door | `hidden_spikes` (2) at x 456 | — | RETAINED |
| A3 | — | `hidden_spikes` (2) at x 720, LANDED after R3 + 0.3 s (review fix: at x 648 it popped ≈ 35 pt ahead of Nib, a 5 f reaction; at x 720 it is ≈ 24 f) | A second jump | ADDED |

**Timing equivalence:** the door needs 3.4 s to reach the bed; Nib catches it in ≈ 2.6 s with both jumps.
**Why ours is harder:** the reference (D3) had the most room. Three added beats, none of them a new mechanic (the
old "move-while-moving" idea is not used).
**Intended solution:**
1. Run the corridor without stopping.
2. Run right off the landing.
3. Jump both bumps.
4. Catch the door.

**Skip check:** the floors are sealed except at the drops; the door is reachable only on the bottom floor.
**Visual Trap Consistency:** the chunk and the landing are terrain; the spikes are flush.
**Engine needs:** `falling_block`, `collapsing_floor`, `moving_exit`, `hidden_spikes`.

### 010·4 · Decoy

**Reference sources:**
- reference L10 S4 (user, 2 deaths, clear on the 3rd life);
- U9 (VERIFIED contact trigger);
- research status: COMPLETE. Open: a side fly-past was not recorded. The contact trigger is retained; a proximity
  variant would need a new recording.

**Reference order:** R1 → R2 → R3 → Door
**Our order:** R1 → R2 → R3 (with A1) → A2 → Door

| ID | Reference trap | Our trap (component) | Logic & trigger | Status |
|---|---|---|---|---|
| R1 | A room with no floor | Spike floor x 192–1056 | — | RETAINED |
| R2 | A door on a floating stem is a decoy: contact bounces Nib ≈ 190 pt and starts it sliding toward the ledge | `spring_trap` look DOOR (on a stone stem at x 288; review fix: at x 336 the jump from the start ledge needed exactly the full 105 pt) with steps `{on: bounce, wait: 0.25, to: (+600, 0), time: 4.2} (x 288 → 888)`, `{to: (+600, 400), time: 0.5, hide}` | Launch ≈ 190 pt (the spring value) | RETAINED |
| R3 | Ride it by bouncing; at the end of the slide the real door appears on the ledge and the decoy falls | `moving_exit` on the ledge, `fire_with` the decoy's last step | Nib must be over the ledge at that moment | RETAINED |
| A1 | — | A pause step at 2.1 s (0.4 s) splits the slide in two | Re-sync the bounce rhythm once (each steer ≥ the D6 floor) | ADDED |
| A2 | — | `collapsing_floor` "Lip" (x 1056–1104, terrain look) | 0.2 s after the landing: the last bounce lands on the lip (≈ x 1076), so keep running | ADDED |

**Timing equivalence:** U9 numbers (0.20–0.29 s delay, ≈ 145 pt/s, ≈ 4.2 s, ≈ 600 pt, ≈ 190 pt bounce).
**Why ours is harder:** the rhythm breaks once, and the landing must be deep.
**Intended solution:**
1. Jump onto the door.
2. Bounce on it as it slides, re-timing at the pause.
3. On the last bounce, hold right; land and keep running past the lip.
4. Walk into the real door.

**Skip check:** the gap is 864 pt; the ledge is empty until the slide ends.
**Visual Trap Consistency:** the decoy is the same art as every door (the reference's lie); the stem is stone.
**Engine needs:** `spring_trap` (look DOOR), `moving_exit`, `collapsing_floor`.

### 010·5 · Puppet Door

**Reference sources:**
- reference L10 S5 (user, 0 deaths seen);
- research status: COMPLETE.

**Reference order:** R1 → R2 → R3 → R4 → Door
**Our order:** R1 → R2 (A1) → R3 bump → A2 → R3 pit → R4 → Door

| ID | Reference trap | Our trap (component) | Logic & trigger | Status |
|---|---|---|---|---|
| R1 | Nib is walled in at one end of a platform | Pocket x 48–168, 96 pt deep (a jump is 60) | — | RETAINED |
| R2 | The door copies Nib's input (left, right, jump) | `puppet_door` at x 1176, `start_active` | — | RETAINED |
| R3 | Door hazards: a gap at the far edge, a spike bump in the middle, and a pit that opens near Nib | Gap x 1200–1248; bump (2 spikes) at x 672; `collapsing_floor` "PitLid" (x 216–312) with a zone for the door at x ≤ 528 | A broken door kills Nib (cause `door`) | RETAINED |
| A1 | — | `speed_k` 1.25 | Every door jump comes a fifth sooner | ADDED |
| A2 | — | `hidden_spikes` (2) at x 456, 0.3 s after the door clears the first bump | A third door jump | ADDED |
| R4 | Steer the door to Nib | The door drops 96 pt into the pocket onto Nib | — | RETAINED |

**Timing equivalence:** the reference's input copy at player tuning; ours adds only the speed factor.
**Why ours is harder:** a faster door and one more hazard, on the same idea (no second phase, unlike the old
proposal).
**Intended solution:**
1. Hold left (never right: the gap).
2. Jump at the bump, the second bump and the pit.
3. Let the door drop into the pocket.

**Skip check:** Nib cannot leave the pocket; only the door can come to Nib.
**Visual Trap Consistency:** the official door art; the pit lid is terrain; the spikes are flush until they pop.
**Engine needs:** `puppet_door` (`speed_k`), `collapsing_floor`, `hidden_spikes`.

---

## Summary for the Design Gate review

| Level | Stages | Reference tiers | Our tiers | RETAINED | ADDED |
|---|---|---|---|---|---|
| 006 Moving Platforms | 5 | 2 / 4 / 5 / 5 / 4 | 4 / 5 / 6 / 6 / 5 | 20 | 10 |
| 007 Springs | 5 | 3 / 5 / 3 / 5 / 5 | 4 / 6 / 5 / 6 / 6 | 20 | 10 |
| 008 Teleport Tiles | 5 | 3 / 5 / 4 / 5 / 5 | 4 / 6 / 5 / 6 / 6 | 23 | 10 |
| 009 Size Domes | 5 | 3 / 6 / 4 / 4 / 3 | 4 / 6 / 5 / 5 / 5 | 21 | 10 |
| 010 Door Games | 5 | 4 / 4 / 3 / 4 / 4 | 5 / 5 / 5 / 6 / 6 | 19 | 11 |
| **Total** | 25 | | | 103 | 51 |

- Every reference trap is RETAINED in its reference order. None is removed, simplified or replaced.
- No stage carries an answer-revealing hint. Exits, timers and triggers are invisible in the player views; they
  are drawn only in the DEV overlays.
- No UNKNOWN is left. Two OPEN observation notes do not block the design: the L9 S4 shrink cause (we use a timer)
  and the L10 S4 side fly-past (the contact trigger is kept).

**Decisions for the reviewer:**
1. 009·2 R5: keep the revert uncued (as in the reference), or allow a 0.3 s body flicker as a state cue.
2. The tiers: Level 007 and 008 each carry three D6 stages.

**Small engine extensions found while designing** (made at implementation, after approval; each comes with a
component test):
- MovingBlock step key `show` (006·2 wrap-around).
- Teleporter step event that waits for another trap's signal (008·5 hunter).
- BodyDome shrink time separate from `grow_time` (009·4).
- SpringTrap custom launch values are already supported (`launch`); 007·2, 009·3 and 009·5 use them.
- A stand timer that cancels when Nib leaves (010·2 A1).

## Pre-implementation review (2026-12-15, after the Design Gate approval)

**User decisions:**
- 009·2 R5 stays uncued: no flicker and no warning.
- The D6 stages of 007 and 008 stay.
- The engine extensions are approved.

**Rule for this review:** only what made a stage impossible or broke its logic was changed. No trap was removed, no
trap was made easier, and no hint was added. The RETAINED / ADDED counts are unchanged (103 / 51). Each stage was
re-walked with P-S2 reach (run 244 pt/s, jump ≈ 60 up and ≈ 105 across in ≈ 0.43 s, spring ≈ 181 up in ≈ 0.75 s)
against its tier window floor.

| Stage | Finding | Fix |
|---|---|---|
| 006·3 A1 | Spikes up for good at +0.6 s, but Layer4 comes at +1.25 s and a jump lasts 0.43 s: impossible | The Thorn becomes a pulse (+0.45 to +0.70 s); the double-jump beat stays, 11 f take-off window |
| 006·4 R4 | Stone4 lived 1.2 s but Stone5 came at +1.6 s: impossible, and against the reference ("wait on block 4") | Stone4 lives 1.8 s; the A1 exit window stays 6 f |
| 007, 008 text | Some rows cited a void "≥ 14 f" rule | Restated against the tier floors; no timing changed |
| 008·2 R3 | Exit offset +144 could reform Nib inside the column | Offset +168 (every exit lands on P2 or P3) |
| 008·3 R2 | A closed hatch still let Nib climb to the upper floor (R2 skippable) | The hatch sits flush over the end block and is the only way up |
| 008·5 A2 | T5's exit put Nib past the hunter's door spot (A2 void) | Exit at x 1128, hunter at x 1164; the hunter parks over spent T4 at transfer 4 |
| 009·1 A2 | 0.5 s left 3.6 f (under the 5 f hard floor) | 0.6 s (9.6 f; the D4 floor is 7 f) |
| 009·2 R2 | The hole ran into the pit edge and the platform had no rise time: tiny Nib could not escape | Hole x 192–288; the platform rises in 0.3 s; take-off ≈ 6–8 f (D6) |
| 009·3 R4 | The wide bounce hit the divider and could not reach a 72 pt lip | Shaft, divider and crack moved +48; divider down to y 240; lip 96 pt; one stem moved to x 192 |
| 009·4 R4 | In our layout a carpet from the right wall can never reach stair 1 | The carpet starts at the left wall (same logic: along the floor, then onto stair 1). The shrink timer is labelled a **design assumption** |
| 010·1 R3 | Back-path spike strips merged into 120 pt: no jump clears that | Door anchors 600 → 840 → 1080; 48 pt landing spikes (LANDED + 0.2 s); ≥ 48 pt floor between strips |
| 010·2 A1 | "Sink 1.0 s after landing" removed the pads before the return: impossible | A pad sinks after 1.0 s of standing; leaving resets it. Return wave timed at ≈ 18 f per pad |
| 010·3 A3 | The second bump popped ≈ 35 pt ahead (≈ 5 f reaction) | Bump at x 720 (≈ 24 f) |
| 010·4 R2 | The jump from the start ledge to the decoy needed exactly 105 pt | Decoy at x 288 (slide 288 → 888); the last bounce lands on the lip, so A2 means "keep running" |

**Checked and unchanged:**
- 006·1, 006·2, 006·5;
- 007·1 to 007·5 (clearances: 007·4 overhang 5 pt, ceiling 38 pt, jump over the pop-up 33 pt; 007·3 lintel 12 pt);
- 008·1, 008·4;
- 009·5 (the flat peak must sit at centre x 648–729, between the A1 spikes and the right wall spikes);
- 010·5 (second bump ≈ 8.6 f, ≥ the D6 floor).

The solution bot re-checks every window at implementation; any further change will be logged here and synced to
Pencil.

## Implementation log

### Level 006 (implemented 2026-12-15)

Same rule as the review: only a skip, an impossible timing or broken logic was changed. All 20 RETAINED and 10
ADDED items of Level 006 are in the game (4 R + 2 A per stage, as in the Design Gate); none was dropped, eased or
replaced, and no hint was added. The Pencil boards (60.6) carry the same changes.

> **Count correction (2026-12-15).** The first implementation note said "15 RETAINED"; that was a counting error,
> not a missing trap. The audit below matches every one of the 20 R-IDs to the node that implements it in
> `tools/levels/batch02/l006.py`.

**R-ID audit (20 / 20 present):**

| R-ID | Reference trap | Implemented as | Values in the spec |
|---|---|---|---|
| 006·1 R1 | Three joined ferries, blind choice | FerryL / FerryM / FerryR, `fire_with` Start, `chain_delay` 0.5 | 120 pt/s (252 pt / 2.1 s, 672 pt / 5.6 s) |
| 006·1 R2 | Left ferry drops ≈ 2.1 s | FerryL step 2 (fall + hide) | after 2.1 s of travel |
| 006·1 R3 | Right ferry drops ≈ 4.2 s | FerryR step 2 | after 4.2 s of travel |
| 006·1 R4 | Middle ferry docks ≈ 6.1 s | FerryM | 0.5 + 5.6 s; right edge at the ledge x 1056 |
| 006·2 R1 | First input scrolls the row, it wraps through the wall | Row1–5, `fire_with` Start, `loop` with `snap` | 147 pt/s; hidden behind the wall and the pillar while wrapping |
| 006·2 R2 | No platform speed in the air | stage `air_keeps_platform_speed = false` | — |
| 006·2 R3 | Riding past a line reverses the row for good and widens it | Row1 `switch_rect` x 560–600 GROUNDED, Row2–5 `switch_with` Row1 | 96 → 144 in 0.4 s, right at 147 pt/s, no way back |
| 006·2 R4 | Jump from the block edge to the door ledge | ledge x 1104–1248, top 384 | 48 above the deck |
| 006·3 R1 | Landing on the floating block starts the build | Seed, zone LANDED | — |
| 006·3 R2 | Wall blocks slide in at Nib's feet, alternating, 5 layers | Layer1–5, `fire_with` Seed, `behind_terrain` | 1.25 s apart, 0.25 s slide, 48 pt per layer |
| 006·3 R3 | An arriving block shoves Nib off its path | Layer push, `crush = false` | trace: Nib standing at x 658 is pushed to x 684 by Layer1 |
| 006·3 R4 | Edge jump from the pillar top to the ledge | Layer5 top 288 → ledge x 768–1248 | — |
| 006·4 R1 | First input makes the 5-block bridge vanish | Stone1–5 step 1 (`hide`), `fire_with` Start | — |
| 006·4 R2 | Block 1 returns when Nib nears the edge | step 2 `hold` on the edge zone x 240–288 | appears at once |
| 006·4 R3 | The rest rebuild one by one and vanish behind Nib | appear 0 / 0.8 / 1.6 / 2.4 s, life 1.2 s | — |
| 006·4 R4 | Wait on block 4 for block 5 | Stone5 at +1.6 s after Stone4; Stone4 lives 1.8 s | review fix kept |
| 006·5 R1 | Climbing starts a bottom-up collapse that cannot be outrun | Stairs1 (LANDED on step 2) → Stairs2 +0.5 s → Stairs4 +1.0 s | chained `collapsing_floor`s instead of one `collapse_wave` (the riser must be skipped by the wave) |
| 006·5 R2 | A middle step rises to ledge height when stood on | Riser (step 3), GROUNDED, `stone = false` | 240 pt in 1.0 s |
| 006·5 R3 | The top step crumbles on touch | Top (step 5), contact trigger | drops after a 0.1 s shake |
| 006·5 R4 | Edge jump from the riser to the shelf | shelf x 480–1248, top 192 | — |

**Component substitutions (same logic, different engine part):**
- 006·4 stones: `moving_block` hide / hold / wait steps instead of `disappearing_platform`, so the edge zone and
  each stone's own schedule live on one node;
- 006·2 A1 and 006·4 A1: ceiling `sliding_hazard` rows instead of `hidden_spikes`, because the spikes must hang
  down and (006·4) slide back when Stone5 appears;
- 006·5 R1: chained `collapsing_floor`s, as in the table.

**Correction to the Design Gate text (no rule change).** The 006·3 skip check says "Waiting on the seed: layer 1
shoves Nib into the spike floor". In the game the shove pushes a standing Nib onto the seed's right end, beside
Layer1. He can still hop onto Layer1 before Layer2 arrives. If he waits longer, Layer2 walls him in and he must
Restart. R3 works as the reference row describes ("shoves Nib off its path"). Only that skip-check sentence was
wrong: it is a lost beat, not a spike death.

| Stage | Finding at implementation | Change |
|---|---|---|
| 006·1 A2 | The lintel trigger only covered the ledge lip for a GROUNDED Nib: a long jump from the ferry skipped it | Trigger = the whole ledge column x 1104–1248, any contact |
| 006·2 R2 | A 192 pt pitch could not close an even loop from behind the left wall to behind the ledge pillar | Five blocks, pitch 230.4 pt, 147 pt/s, hidden behind the terrain while they wrap |
| 006·2 A1 | Popped spikes have to hang flush under the low ceiling with their tips 48 pt over the deck | Ceiling piece y 240–372; six hidden ceiling teeth x 504–648 pop 12 pt 0.2 s after the turn |
| 006·3 A2 | Doorstep spikes at x 816–864 were still under a running Nib at +0.25 s: no way to beat them | Doorstep on the landing module x 768–816 |
| 006·4 A1 | Measured exit window from stone 4 | ≈ 11 f (paper: 6 f); the stones are moving blocks with hold/wait steps, Hush is a ceiling row that slides 36 pt down |
| 006·5 A1 | Lip spikes x 480–576 were still under a running Nib at +0.2 s | Lip on the landing module x 480–528 |
| 006·5 A2 | The chase at 200 pt/s broke DIFFICULTY_SYSTEM §5 (a chase is never slower than the run) | 244 pt/s; a Nib who never stops wins by ≈ 0.49 s |

**Pars** (measured bot clears 8.05 / 5.02 / 11.35 / 6.7 / 6.1 s): 9.5 / 6.0 / 13.0 / 8.0 / 7.0 s.

**Narrowest bot windows:** 006·1 8 f, 006·2 27 f (dock), 006·3 8 f, 006·4 11 f, 006·5 7 f; every one is at or
above its tier floor.

**Engine extensions (reuse first):**
- moving_block: step keys `speed`, `show`, `size_time`; `behind_terrain`; signal `step_started`;
- sliding_hazard: `ceiling` rows; `return_with` another trap (or one of its steps) after a delay;
- collapsing_floor: a floor with no trigger zone falls only by chain.

Each extension has a targeted test in Suite 30; Suite 27 checks that ceiling rows hang flush.

**Checks:**
- validator: 6 levels, 30 stages, 0 errors, 0 warnings;
- `--level=006` regression: 376 tests, 6458 checks, 0 failed;
- OPPO: all five stages cleared by QaPlay replays of the bot routes.
  - This put 80 deaths and 9:01 on the device save's Level 006 record. Those are QA numbers, not a player's.
  - From Level 007 on, every automated device run uses the separate QA app (`tools/android/qa_app.py`,
    package `dev.internal.leveldevil2.qa`, its own save). The main app's save is never read or written.

**Visual Trap Consistency fix (2026-12-15, [BATCH_02_VTC_REVIEW.md](BATCH_02_VTC_REVIEW.md)).** Six collapsing
floors (006·1 Lip, 006·4 Lip, 006·5 Stairs1/2/4 and Top) drew zigzag cracks and wobbled during their 0.1–0.15 s
wait before the drop. They now wait the same time with no picture change: the timing and the logic are unchanged.
The engine enforces this (`GameplayPolicy.pre_motion_tells` off), and suite 27 checks the mid-wait picture.
The same rule now covers every trap kind's wait between trigger and motion (see the VTC review, §11).

**Skip check:**
- 006·1: the pit is too wide to jump, and two of the ferries drop.
- 006·3: no layer can be skipped.
- 006·5: the riser cannot be skipped.
- 006·4: a full jump from stone 5 clears the lip. This is accepted, because the door still hops and the lip is an
  ADDED trap that still catches a short hop.

### Level 007 (implemented 2026-12-15)

Same rule as Level 006: only a skip, an impossible timing or broken logic was changed. All 20 RETAINED and 10 ADDED
items of Level 007 are in the game (spec `tools/levels/batch02/l007.py`); none was dropped, eased or replaced, and
no hint was added. The Pencil board (60.7) carries the same changes.

> **Count note.** The handoff note and the spec header said "RETAINED 22". The Design Gate table says 20, and the
> audit below finds exactly 20 R-IDs (4 + 5 + 3 + 5 + 3). The spec header is corrected; nothing is missing.

**R-ID audit (20 / 20 present):**

| R-ID | Reference trap | Implemented as | Values in the spec |
|---|---|---|---|
| 007·1 R1 | Shelf spring's bounce spawns shelf spikes | `Shelf` spring (x 228, shelf top 288) + `ShelfSp` `fire_with` Shelf | 2 spikes x 240–288; 96 pt parapet x 288–336 |
| 007·1 R2 | Floor spring 1 spawns spikes behind Nib | `F1` (x 540) + `Trail1` (x 480–528) `fire_with` F1; strip A x 576–696 | — |
| 007·1 R3 | Floor spring 2 does the same | `F2` (x 804) + `Trail2` (x 744–792); strip B x 840–960 | — |
| 007·1 R4 | Third spring spawns ceiling spikes: jump over it | `S3` (x 1068) under the hood (bottom y 420) + `Hood` ceiling row `fire_with` S3 on `bounced` | a jump clears the hood by 60 pt |
| 007·2 R1 | Three pits, springs in pits 1 and 3 | pits x 240–384 / 528–624 / 768–864, 96 deep, spiked; `Pit1`, `Pit3` springs | — |
| 007·2 R2 | Pit 2's spikes retract (bait) | `P2` sliding row, up at rest, sinks on LANDED on the middle floor | 0.1 s |
| 007·2 R3 | Flying over pit 3 extends its spikes | `P3Ext`, zone over pit 3 (y 288–432, AIRBORNE) | — |
| 007·2 R4 | A pit-3 bounce, then leaving, raises a block with a spring | `Raised` block (armed by Pit3, LANDED on floor B) + `RaisedSp` riding it | rises 48 pt in 0.3 s |
| 007·2 R5 | Land on the block's far end for the high bounce | `RaisedSp` at the block's right end (x 756) | bounce reaches the ledge (top 288) |
| 007·3 R1 | Pillar spring slides away after the first contact | `Pillar` block + `Runaway` spring, step `on: bounce` | 139 pt/s |
| 007·3 R2 | It detaches after ≈ 3 s and floats on | pillar steps end at 3.0 s (417 pt); the spring's next step goes on alone | — |
| 007·3 R3 | Ride it and bounce to the far ledge | far ledge x 1008–1248, top 336 | — |
| 007·4 R1 | Shaft spring dodges while Nib falls | `Pedestal` block (zone AIRBORNE in the shaft) + `S1` riding it | 48 pt left in 0.2 s |
| 007·4 R2 | Chained bounces under the overhang onto P1 | overhang x 336–576 (bottom 288), P1 x 432–672 (top 480) | head apex 5 pt under the overhang |
| 007·4 R3 | Ceiling spikes appear over the tall block | `Ceil` row (bottom 96), zone LANDED on Tall (x 864–960, top 240) | — |
| 007·4 R4 | A spring pops up past the tall block | `Pop` (x 1002, `start_hidden`, `show` with Ceil) | a jump from Tall clears the spikes by 33 pt |
| 007·4 R5 | Drop down the far shaft, walk back to the door | right shaft x 1152–1248; door x 1008 on the corridor floor | — |
| 007·5 R1 | Four springs over an open pit | `Row1–4` (x 276 / 420 / 564 / 708, top 432) | pitch 144 |
| 007·5 R2 | The row shifts before each contact | shared step list, `fire_with` Row1 | +48 / back / +48 / +48 at 0.86 / 1.67 / 2.57 / 3.2 s, 0.12 s each |
| 007·5 R3 | After the third contact hold toward the ledge | ledge top 336 from x 840 | — |

**ADDED (10 / 10):** 007·1 A1 `Landing` spikes, A2 `S3` slide; 007·2 A1 `Bait` spring + `P2Back`, A2 `Raised`
sink after 1.2 s (re-armed by the next pit-3 bounce); 007·3 A1 solo speed 180 pt/s, A2 `Pop` + `Lintel`;
007·4 A1 `S2` runs right, A2 `Carpet1–6`; 007·5 A1 `Lip`, A2 `Landing`.

**Engine extensions (reuse first, each with a Suite 30 test):**
- TrapBase `fire_signal` (follow a spring's `bounced`, not its approach) and `rearm_with` / `rearm_signal` (a
  finished trap re-arms on another trap's signal, 007·2 A2);
- SpringTrap `EDGE_SLOP` 1.5 pt (a pad sliding away carried Nib on its corner without launching him, 007·3) and
  `_pad_path` / `carry_stops` for the validator;
- SpringTrap `scoop` (new, 007·1 A2): a moving pad that meets the side of a Nib standing on its floor launches
  him like a bounce;
- StageGeometry: carry-stop tops are floor only; SolutionBot `aim X` (steer onto a spring the player can see).

| Stage | Finding at implementation | Change |
|---|---|---|
| 007·1 | The hood is not a low ceiling (a jump clears it by 60 pt); a held run stops against the shelf spring | Tags without `low_ceiling`; `naive_dies` false |
| 007·1 A1 | The held-right F2 bounce lands at x ≈ 1024, past the paper spikes (x 960–1008): a Nib who stopped there was safe | Spikes and zone cover x 960–1056 (the whole landing up to S3); still LANDED + 0.25 s |
| 007·1 A2 | The sliding S3 shoved a stopped Nib along the floor into the door: A2 helped instead of killing | S3 `scoop`: the sliding pad launches him into the hood spikes, as the design says |
| 007·2 R3 | The zone has to see a jump or bounce over pit 3, not a walking drop | Zone y 288–432 |
| 007·2 R4 / A2 | A sunk block had no way back (softlock) | `rearm_with` Pit3 `bounced` |
| 007·2 A1 | On the bait spring Nib bounces 40 pt forever above the returned spikes | Kept: a dead end that needs Restart, as the bait is meant to be; no way out of the pit |
| 007·3 | The solo spring stops at x 984; corner ride without launch | `SOLO_END` 984; `EDGE_SLOP` |
| 007·4 A2 | A chain counts from the source's TRIGGERED, before its trigger delay | Carpet delays include the 0.5 s start |
| 007·5 R2 | The P-S2 bounce cycle is 0.8 s | Shift times kept; the shifts fall just after contacts 2–4 |
| 007·5 A2 | The held-right last bounce lands at x ≈ 897, between the lip and the paper spikes (x 936–1032): stopping there was safe, and a short bounce onto the lip that kept running also lived | Spikes on the landing module x 888–936 (the 006 rule: added spikes sit on the landing module); zone x 840–936 LANDED + 0.25 s, so a landing on the lip also counts. A Nib who never stops clears them |

**Pars** (measured bot clears 5.23 / 7.03 / 6.33 / 6.98 / 6.02 s): 6.0 / 9.0 / 8.0 / 9.0 / 7.0 s.

**Narrowest bot windows** (route take-offs centred in their windows for device replay): 007·1 10.8 f, 007·2
6.9 f, 007·3 8.9 f, 007·4 9.3 f, 007·5 7.9 f; every one is at or above its tier floor (D4 7 f, D5 6 f, D6 5 f).

**Checks:**
- validator: 7 levels, 35 stages, 0 errors, 0 warnings;
- `--level=002-007`: 383 tests, 8859 checks, 0 failed (before the 007·1 / 007·5 fixes);
- `--level=007` after the fixes: 353 pass, 0 real fails. One run flagged `14_navigation.test_settings_open_close_100_cycles_no_growth`
  (object count +33 over 100 cycles after the other suites); the suite alone passes 16 / 16 three times in a row,
  so it is a flaky count, logged for the final full regression;
- OPPO, QA app only (`dev.internal.leveldevil2.qa`): all five stages cleared by QaPlay replays of the bot routes,
  "LEVEL 007 CLEAR", 0 deaths. Frames around the lip and landing triggers show no change before the motion (VTC).
  The first replay of 007·2 fell into pit 2: its take-off sat 2 pt from the window's early edge, so the routes were
  centred (not the stage).

**Skip check (bot attempts, each must fail):**
- 007·1: jumping strip A without F1 dies; walking into S3 stops against it (no way past without a jump); stopping
  after the F2 landing dies (A1); stopping under the hood dies (A2);
- 007·2: a pit-3 bounce cannot reach the ledge (dies); entering pit 2 is a dead end; arriving late at the raised
  spring dies (A2);
- 007·3: walking into the pop-up spring dies (lintel spikes);
- 007·4: waiting at the shaft bottom dies (carpet); walking off the slab lands on the pop-up and dies;
- 007·5: skipping a spring falls into the pit; a short last bounce dies (lip / landing spikes).

### Level 008 (implemented 2026-12-15)

Same rule as Levels 006–007: only a skip, an impossible timing or broken logic was changed. All 23 RETAINED and 10
ADDED items of Level 008 are in the game (spec `tools/levels/batch02/l008.py`); none was dropped, eased or replaced,
and no hint was added. The Pencil board (60.8) carries the same changes.

**R-ID audit (23 / 23 present):**

| R-ID | Reference trap | Implemented as | Values in the spec |
|---|---|---|---|
| 008·1 R1 | Two pits too wide to jump | pit 1 x 288–576, pit 2 x 720–1008, spiked floors at y 528 | 288 pt each |
| 008·1 R2 | Tile 1 drops Nib past pit 1 | `T1` (x 192) → exit (600, 240) on the pillar's near edge | — |
| 008·1 R3 | Tile 2 drops Nib over pit 2; a shaft holding tile 3 opens during the fall | `T2` (x 648) → (864, 240); `Lid` (x 816–864, terrain look) + its 2 spikes `LidSp` slide +48 under pit 2b, both `fire_with` T2 | 0.15 s |
| 008·1 R4 | Steer into the shaft; tile 3 drops Nib past the door | `T3` (shaft floor y 576) → (1176, 288); door x 1104 | — |
| 008·2 R1 | No floor | spike floor x 48–912 (36 spikes) | — |
| 008·2 R2 | Low ceiling, a slot that cannot be jumped | ceilings 48 pt over P1 / P2 / P3; slot x 528–576 | — |
| 008·2 R3 | Tile 1 drifts, its exit drifts with it | `Raft1` + `T1` drift (+348, 0) in 5.194 s, `exit_follows`, exit (408, 240) | 67 pt/s |
| 008·2 R4 | Tile 2 under the slot falls away | `Ledge` falling block + `T2` (exit off the room) `fire_with` T2 | — |
| 008·2 R5 | Wait, then drop through the slot as tile 1 passes under | the raft is under the slot ≈ 4.3 s after the first use | drop wait 210–270 f all clear (≈ 60 f) |
| 008·2 R6 | Tile 3 dodges to the wall when approached | `Raft3` + `T3`: zone on P3 (x 672–768) → +96, against the door column; exit (1104, 144) | 0.3 s |
| 008·3 R1 | The tile next to spawn is bait | tile `A` (x 552) → (96, 96) over the sealed spiked column | — |
| 008·3 R2 | Walking on opens the corridor ceiling; climb up | `Hatch` (x 960–1008, terrain look), hold zone x 768–864, opens −48 | — |
| 008·3 R3 | A pit opens above the bait tile; jump it | `Trap` (upper floor x 528–624), zone x 672–768 walking left | 96 pt gap |
| 008·3 R4 | One tile retreats | tile `B` (x 336) `on: approach` −144 to the pillar; exit (240, 264) | — |
| 008·3 R5 | One tile dodges to a wall | `RaftC` + tile `C` (x 1008, top 396) dodge +48; exit (1176, 144) | — |
| 008·4 R1 | A body-height tile that cannot be jumped | `V` (6 × 96, full corridor height) | — |
| 008·4 R2 | Each touch sends Nib back, steps the tile on, drops a chunk | `V` `exit_follows`, steps `on: use` +96 × 5; `K1–K5` chained to the uses (`fire_count` k) | 1.4 s each |
| 008·4 R3 | Sixth touch: floor collapses, a chunk rests low, a tile spawns beside it | use 6: `V` hides; `FarA` (x 768–912) and `FarB` (x 912–1104) drop; `Rest` (x 672–768) drops 96; `N` shown at its near end (x 672) | `fire_count` 6 |
| 008·4 R4 | Steer onto the chunk and walk into the new tile | `N` → (1176, 432) on the door floor | — |
| 008·5 R1 | An open pit | spike floor x 144–1104 (40 spikes) | — |
| 008·5 R2 | Two blocks under the ceiling (no jumping) | `B1` (x 336–432), `B2` (x 720–816), 48 pt under the ceiling | — |
| 008·5 R3 | A bait tile moves over the tile Nib heads for, on a fixed script | `Hunter` (same look, exit off the room), `fire_with` T1; steps `on: signal` T3 → over T3, T2 → over T5, T4 → over T4, T5 → hide | — |
| 008·5 R4 | A fixed tile order avoids it | T1 → T3 → T2 → T4 (falling onto T5) → door ledge | — |

**ADDED (10 / 10):** 008·1 A1 `PillarLip` (LANDED + 0.25 s), A2 `Landing` spikes (LANDED + 0.25 s); 008·2 A1
`P2Edge` (0.4 s, grounded), A2 `Raft3` steps back 48 while Nib falls (hold zone AIRBORNE); 008·3 A1 `Hatch` closes
after 1.5 s (crushes), A2 `Trap2` + `Trap2Sp`; 008·4 A1 chunks fall from the start side, A2 `Rest` sinks after
1.1 s; 008·5 A1 `B2` crumbles 1.0 s after arrival, A2 `HunterDoor` wall tile in front of the door.

**Engine extensions (reuse first, each with a Suite 30 test):**
- Teleporter step `on: signal` (a step waits for another trap's signal: the hunter follows Nib's transfers, U4)
  and `warp_pairs()` for the validator;
- Teleporter reform uses Player `free_feet_near()`: a drifting or moving exit never reforms Nib inside terrain;
- Teleporter `can_hurt()` is true when one of its exits leaves the room (bait and hunter tiles count as traps
  for the difficulty estimate);
- TrapBase `fire_count` (a chain fires on the source's n-th signal: the push-back chunks);
- StageGeometry follows teleport tiles (warp edges, tiles below each exit) so the validator sees the route.

| Stage | Finding at implementation | Change |
|---|---|---|
| 008·1 R3 | The lid alone left its two spikes over the shaft | The spikes ride with the lid (`LidSp`, `sliding_hazard`) |
| 008·1 | The route waited a fixed 118 frames; after a restart the timing drifted | Route waits for the tile-2 transfer (`to 700`), not a frame count |
| 008·2 R6 / A2 | A +48 dodge left raft 3 short of the door column, so a straight fall still caught it | Dodge +96 against the column; A2 steps back +48 (toward Nib) while he falls, hold zone AIRBORNE |
| 008·2 R4 | Tile 2's exit sat in the slot | Exit off the room, falls with the ledge: a bait drop is a death, as in the reference |
| 008·2 R3 | The drifting exit could reform Nib inside the column | `free_feet_near()` (engine); `Raft1` stops at x 588 |
| 008·3 R2 | — (Design review fix) | Hatch loops: walking back past the zone opens it again (no softlock after A1) |
| 008·3 R5 | Raft C's top at 396 so the climb's jump clears it by 12 pt | Kept |
| 008·3 A2 | A running Nib fell past the 4 spikes (x 624–720) and lived | `Trap2Sp` 6 spikes (x 624–768) |
| 008·3 | A held run stops against the end block (no jump) | `naive_dies` false |
| 008·4 R3 / R4 | With the chunk past Nib's last reform (x 816–912) a held run fell onto it and walked into the tile: R4 needed no steering | `Rest` moved under the last reform (x 672–768), `N` at its near end (x 672), `Mid` x 528–672: a held run walks off the far end into the spikes; steering back onto the chunk clears |
| 008·4 A2 | The chunk lands 0.35 s after use 6, Nib ≈ 0.9 s | `Rest` waits 1.1 s after its drop: ≈ 0.55 s on the chunk before it sinks (the planned 0.5 s), 48 pt/s |
| 008·5 R3 | The hunter's script follows Nib's transfers | `on: signal` steps (engine), not timers |
| 008·5 A2 | The jump over a 48 pt door tile had a 3.9 f window (below the D6 floor) | Door tile 42 pt tall at x 1164: ≈ 6 f |
| 008·5 | Teleport tiles did not count as traps, so the estimate was D2 | `can_hurt()` for tiles whose exit leaves the room: estimate D4 (declared D6, within 2) |

**Pars** (measured bot clears 3.90 / 8.58 / 12.08 / 9.82 / 8.50 s): 6.0 / 11.0 / 13.5 / 11.5 / 12.0 s.

**Narrowest windows:** 008·3 take-offs 8 / 10 / 11 f (bot sweep); 008·2 slot drop ≈ 60 f; 008·5 door-tile jump
≈ 6 f (window probe); 008·1 and 008·4 have no timed take-off (steering decisions). Every one is at or above its
tier floor (D4 7 f, D5 6 f, D6 5 f). Estimates: D5 / D6 / D6 / D5 / D4 for declared D4 / D6 / D5 / D6 / D6.

**Checks:**
- validator: 8 levels, 40 stages, 0 errors, 0 warnings;
- `--level=008`: 387 tests, 6780 checks, 0 failed (359 pass, 28 filter skips), also in a clean worktree of the
  commit;
- OPPO, QA app only: 008·1 and 008·2 cleared by QaPlay replays. The 008·3 replay fell at trapdoor 2: its route
  took off 6 pt from the window's early edge (window 599–638), so the route take-offs were centred (to 628 /
  to 618; the stage is unchanged). The phone then dropped off adb (a USB dialog came up on it), so the 008·3–5
  replays are **pending** for the end-of-batch device QA;
- Pencil board 60.8: synced (008·2 / 008·3 / 008·5 notes, the 008·4 rest chunk and tile, the 42 pt door tile);
  **pending Cmd+S** by the owner, committed separately.

**Skip check (bot attempts, each must fail):**
- 008·1: stopping on the pillar lip dies (A1); no steer misses the shaft (R4); stopping after tile 3 dies (A2);
- 008·2: waiting on the slot edge dies (A1); an early drop takes the bait tile (R4); no re-steer misses raft 3 (A2);
- 008·3: the bait tile drops Nib into the column (R1); walking into the opened pit dies (R3); the trapdoor drops a
  running Nib onto the spikes (A2); a late climb is crushed by the hatch (A1);
- 008·4: backing off after touch 3 falls (A1); a held run after touch 6 walks off the chunk (R4); standing on
  the chunk sinks into the spikes (A2);
- 008·5: taking the near tile first meets the hunter (R3); waiting on B2 falls (A1); walking into the door tile
  leaves the room (A2).

### Level 009 (implemented 2026-12-15)

Same rule as Levels 006–008: only a skip, an impossible timing or broken logic was changed. All 21 RETAINED and 10
ADDED items of Level 009 are in the game (spec `tools/levels/batch02/l009.py`); none was dropped, eased or replaced,
and no hint was added. Every dome has the one dome look; the form is never shown.

> **Count note.** The spec header said "RETAINED 22"; the Design Gate table (§ Totals) says 21 and the audit below
> finds 21 (4 + 5 + 4 + 4 + 4). The header is corrected; nothing is missing.

**R-ID audit (21 / 21 present):**

| R-ID | Reference trap | Implemented as | Values in the spec |
|---|---|---|---|
| 009·1 R1 | A floor dome grows Nib tall, late | `Grow` TALL (x 144), delay 0.6, grow 0.8 | 45 pt/s |
| 009·1 R2 | Tall Nib dies under the spiked low ceiling | ceiling x 240–432, bottom 459 + `LowSp`; `Grow` `crush` | run margin ≈ 7 f (D4 floor 7) |
| 009·1 R3 | A ceiling dome only a tall jump reaches shrinks Nib tiny; the pit spikes sink; he fits the column slit | `Shrink` TINY (x 504–600, bottom 420); `PitSp` sinks `fire_with` Shrink; `Column` slit 12 pt | a normal jump stops 12 pt short |
| 009·1 R4 | The last dome grows Nib into a spiked block: hop it | `Last` ×(1, 8), 24 × 12 at x 1020, `crush`; block bottom 500 + `BlockSp` | hop window ≈ 7 f |
| 009·2 R1 | Grow, then the tall head meets a ceiling dome and shrinks | `Grow` TALL (x 108) → `Shrink` TINY (bottom 468) | tall ≈ 0.9 s, tiny ≈ 1.2 s |
| 009·2 R2 | The shrink opens a hole by the start and raises the platform | `Hole` (x 192–288, +0.3 s) + `Platform` rising `fire_with` Shrink `form_applied` | 48 pt gaps both ends; take-off ≈ 8 f |
| 009·2 R3 | Tiny cannot pass the far dome | `R` 30 × 18 (x 957) since 2026-12-16, was 48 pt tall (x 948) | tiny hop ≈ 34 clears 18 pt with a ≈ 2 f take-off |
| 009·2 R4 | The far dome makes Nib tall under the spiked hood: back off | `R` TALL, delay 0.6, `crush`; hood x 912–1032 bottom 468 + `HoodSp` | — |
| 009·2 R5 | An uncued revert 1.3 s later; a normal jump clears the last gap | `R` `revert_after` 1.3; gap x 1080–1152 | no cue |
| 009·3 R1 | An upper dome makes Nib thin for the 18 pt shaft | `Thin` (x 744), shaft x 510–528 beside the full-height divider | — |
| 009·3 R2 | A crack opens ahead and widens; jump it early | `Crack` (x 608–632), zone line x 552; `Widen` wave x 632–800 +0.98 s over 0.55 s | — |
| 009·3 R3 | A wide body walks back over the pit | `Wide` WIDE (x 872), 216 pt over a 192 pt pit | — |
| 009·3 R4 | T-springs on stems bounce only a wide body to the door lip | `T1` (x 216), `T2` (x 264, 144 pt off the floor edge), launch 1147 (apex ≈ 260) | lip x 48–168 at y 336 |
| 009·4 R1 | One dome starts a slow growth to wall-to-wall width | `Grow` VERY_WIDE (x 168), delay 0.35, grow 2.5 | — |
| 009·4 R2 | Static stairs | B1–B3 + B4, 96 pt, rise 48 | — |
| 009·4 R3 | The very wide body rests on B4 and the shelf; held 2 s; shrinks 1.2 s while Nib walks onto the shelf | `revert_after` 2.0, `revert_time` 1.2 (engine); gap x 768–960 | DESIGN ASSUMPTION (timer) kept |
| 009·4 R4 | A spike carpet creeps from the left wall onto stair 1 | `Carpet1–8` chained 0.30 s from `Grow` +0.5 s | ≈ 160 pt/s |
| 009·5 R1 | Tiny; a hole opens at the gate and drops Nib into a sealed chamber | `Tiny` (x 168); `HoleP` 20 pt at the gate, +0.3 s | normal Nib stays on the edge |
| 009·5 R2 | A ceiling dome reached by tiny's jump: wall spikes, growth to very wide and flat | `Flat` WIDE_FLAT (x 384–480, bottom 538), grow 2.8; `WallL` / `WallR` wall columns | — |
| 009·5 R3 | At the peak a shaft opens and a spring appears; Nib reverts | `Lid` `form_applied`; revert 0.6 s; `Shaft` spring in a flush slot | — |
| 009·5 R4 | The spring launches normal Nib up the shaft; a miss drops back | launch 1265 (apex ≈ 270) | — |

**ADDED (10 / 10):** 009·1 A1 `PitSp` back up after 1.5 s, A2 `Column` down 12 pt 0.6 s after tiny Nib enters;
009·2 A1 `Platform` wave from its left end on R's `form_reverted`, A2 `Takeoff` 0.3 s; 009·3 A1 `Edge` (pit to
240 pt, 2.5 s after it reached 192), A2 `Lid` over the shaft 1.5 s after the form; 009·4 A1 `Carpet9–10` on
stair 2, A2 `B4` sinks 0.5 s after Nib rests on it; 009·5 A1 `Under` floor spikes 0.5 s after the touch, A2
`Lintel` dome ×(1, 4) under spikes.

**Engine extensions (reuse first, each with a Suite 30 test):**
- BodyDome `crush` (growth a solid stops kills) and `revert_time` (the revert's own duration, 009·4);
  `reach_rects` (validator only: floors only the changed body can use);
- CollapseWave `rise_with` / `rise_from` / `rise_time` (a strip that rises into place on another trap's signal);
- HiddenSpikes `wall_dir` (a wall column hidden inside the wall; Suite 27 checks it sits flush on a wall face);
- StageGeometry uses each spring's own `launch`; the validator allows holes narrower than 48 pt in stages with a
  thin or tiny dome;
- trace tool prints the body scale;
- fix (found by the 001–009 regression): TrapBase `fire_count` from 008 made every chained trap follow only the
  first emission, so 005·3 R4 (`emerge_after_fires = 3`) never emerged and the "no fourth press" wrong move
  cleared. The default 1 again follows every emission; only n > 1 picks the n-th (008·4). Frozen 001–005 behave
  as before.

| Stage | Finding at implementation | Change |
|---|---|---|
| 009·1 R2 / R4 | The hurtbox is 4.5 pt × scale below the collider top: growth that a spiked ceiling stops never reached the teeth, so neither the low ceiling nor the spiked block killed | BodyDome `crush` on `Grow` and `Last` (the spikes stay; death by being pressed into them). Low ceiling bottom 459 so the run margin is ≈ 7 f |
| 009·1 R4 | Tiny's hop (≈ 34) stays above a 24 pt-tall dome for only ≈ 46 pt of travel, less than 48 pt + the body | Dome 24 × 12 (the hop clears it over ≈ 30 pt, ≈ 7 f) |
| 009·2 R2 | A platform 48 pt below the floor let a normal Nib drop onto it and jump to the far floor (skip) | It waits 96 pt down (out of reach) and rises 96 pt in 0.3 s; built as a rising `collapse_wave` so A1 can take it |
| 009·2 A1 | Validator R1.3: a chase is not slower than the player | Wave 0.19 s per 48 pt (253 pt/s, plan 200): harder, still beaten by walking at once |
| 009·3 | A 48 pt divider could be jumped from the upper floor straight onto the lip (skip) | Divider full height |
| 009·3 R4 | A wide body's feet centre cannot reach x 96 (wall + 108 pt half width) | Lip x 48–168, door at x 150; T1 moved to x 216 (T2 stays 144 pt off the floor edge) |
| 009·3 R2 | A Nib dropping from the shaft crossed the floor zone in the air and the crack never opened | Zone is a full-height line at x 552–564 |
| 009·3 A2 | The 90 f lid window counts from the form; the walk to the shaft uses most of it | Thin dome at x 744: ≈ 30–45 f to spare after the walk |
| 009·4 A2 | A block sunk out of the world is a validator warning | B4 sinks 300 pt (stays in bounds) |
| 009·5 R2 | Tiny's jump reaches y 533; a dome bottom at 492 was out of reach | Dome bottom 538 (a standing normal Nib clears it by 2 pt) |
| 009·5 R3 | A spring pad shown inside the flat body pinned it into the floor | The pad shows on the revert (`form_reverted`, 0.6 s after the peak) in a flush slot; the shaft still opens at the peak |
| 009·5 | Static slab rects covered the hole and the shaft | Slabs split around them |

**Pars** (bot clears 4.68 / 9.98 / 9.37 / 7.10 / 10.10 s): 7.0 / 12.0 / 11.0 / 9.0 / 11.0 s.

**Narrowest windows:** 009·1 8 f (last hop; R2 run margin ≈ 7 f), 009·2 8 f (tiny take-off), 009·3 18 f, 009·4
16 f, 009·5 16 f; every one meets its tier floor (D4 7 f, D5 6 f, D6 5 f). Estimates D5 / D6 / D5 / D4 / D4 for
declared D4 / D6 / D5 / D5 / D5.

**Checks:**
- validator: 9 levels, 45 stages, 0 errors, 0 warnings;
- `--level=009`: 391 tests, 6859 checks, 0 failed (362 pass, 29 filter skips); Suite 27 7 / 7; Suite 30 31 / 31;
- `--level=001-009`: 391 tests, 9715 checks, 0 failed (after the fire_count fix);
- OPPO: **pending** (the phone is off adb); replays run at the end-of-batch device QA;
- Pencil board 60.9: **pending** (sync after the device QA; the owner saves with Cmd+S).

**Skip check (bot attempts, each must fail):**
- 009·1: skipping the tall dome leaves the high dome out of reach (dies at the pit); waiting 70 f after the shrink
  dies on the risen pit spikes (A1; 20 f is fine); stopping under the column is crushed (A2); a late run under the
  low ceiling is crushed (R2, from an 8 f pause); walking into the last dome is crushed (R4);
- 009·2: waiting at the hole falls (R2); staying under the hood dies (R4); leaving before the revert falls into
  the gap (R5); waiting far left is caught by the wave (A1); stopping on the take-off edge falls (A2); skipping the
  first dome dies in the pit;
- 009·3: walking over the crack falls (R2); a thin body cannot reach the stems (falls); waiting 50 f on the upper
  floor lets the lid close (dead end, Restart); waiting 110 f after the wide form falls through the widened pit (A1);
- 009·4: the held run is caught by the carpet (R4); a 40 f pause on stair 1 falls (B4 sinks before the body
  bridges); stopping on the top block after the climb dies (the carpet and the sinking block); skipping the dome
  cannot cross;
- 009·5: staying near the centre dies on the floor spikes (A1); a skipped tiny dome cannot enter the hole; walking
  into the last dome is crushed (A2).

### Level 010 (implemented 2026-12-15)

Same rule as Levels 006–009: only a skip, an impossible timing or broken logic was changed. All 19 RETAINED and 11
ADDED items of Level 010 are in the game (spec `tools/levels/batch02/l010.py`); none was dropped or replaced, and
no hint was added. Every door, real or fake, is the official door art.

> **Count note.** The spec header said "RETAINED 20"; the stage tables give 19 (5 + 4 + 3 + 3 + 4) and the audit
> below finds 19. The Design Gate summary row also says 19 / 11. The header is corrected; nothing is missing.

**R-ID audit (19 / 19 present):**

| R-ID | Reference trap | Implemented as | Values in the spec |
|---|---|---|---|
| 010·1 R1 | On approach the door slides away; spikes pop where it stood | `Door` `moving_exit` 600 → 840 (zone x 528, slide 0.35 s); `SetA` at x 576–624 | event-driven |
| 010·1 R2 | The same a second time | 840 → 1080 (zone x 768); `SetB` at x 816–864 | — |
| 010·1 R3 | Jumping toward the door pops spikes where Nib lands | `LandA` (x 696–744) / `LandB` (x 936–984), LANDED + 0.2 s on the island in front | land, jump |
| 010·1 R4 | The door sinks and comes up by the spawn | 1080 → 192, arc −300 (under the floor, drawn behind the terrain), 0.4 s (zone x 1008) | — |
| 010·1 R5 | A spike pair creeps after Nib on the way back | `Creeper` 2 spikes from x 1128 to x 240 | — |
| 010·2 R1 | A spike field with one pad | `Field` x 324–1164; `P1` 72 × 24 stone at x 384 | — |
| 010·2 R2 | Each landing shows the next pad | `P2–P5` `start_hidden`, shown on the previous pad's landing; pitch 168, gaps 96 | — |
| 010·2 R3 | The far door goes; the real door appears on the safe floor | `Door` 1212 → 96 on the landing on P5 (under the floor, 0.6 s) | — |
| 010·2 R4 | The pads sink in order; hop back quickly | wave P5 → P1 from +0.3 s, 0.62 s apart, 0.4 s each | see finding |
| 010·3 R1 | A descending zigzag | floors y 192 / 384 / 576 (144 clear), drops right then left | — |
| 010·3 R2 | The door slides toward a spike bed as Nib comes | `Door` 600 → 1104 at 150 pt/s (zone x 360), open while it slides (`hop_open`); `Bed` x 1080–1248 | catchable to ≈ x 1083 |
| 010·3 R3 | A bump pops in front of Nib | `Bump` 2 spikes at x 456 (zone x 360) | — |
| 010·4 R1 | A room with no floor | `Pit` spikes x 192–1056 on a floor 48 pt lower | — |
| 010·4 R2 | A decoy door on a stem bounces Nib and slides to the ledge | `Decoy` `spring_trap` look DOOR riding the stone `Stem` (x 288 → 888), starts 0.25 s after the first bounce | bounce every 0.8 s |
| 010·4 R3 | At the end the real door appears on the ledge and the decoy falls | `Door` rises at x 1176 on the Stem's 3rd step (`fire_count` 3); Stem + Decoy sink | — |
| 010·5 R1 | Nib is walled in | pocket x 48–168, 96 deep | — |
| 010·5 R2 | The door copies Nib's input | `Door` `puppet_door` at x 1176, `start_active` | — |
| 010·5 R3 | A gap, a bump and a pit that opens near Nib | gap x 1200–1248; `Bump` x 672–720; `PitLid` x 216–312 on the door's mark x 528, +0.2 s | — |
| 010·5 R4 | Steer the door to Nib | the door drops 96 pt into the pocket | — |

**ADDED (11 / 11):** 010·1 A1 fourth anchor (x 96) + `SetW` x 168–216 (zone x 240), A2 `Creeper` 260 pt/s after
0.6 s; 010·2 A1 `stand_time` 1.0 s on every pad, A2 `Edge` x 240–288, LANDED + 0.25 s (armed by the door);
010·3 A1 `Chunk` (terrain, falls 0.35 s after Nib is under it), A2 `Land` x 48–144 (0.3 s), A3 `Bump2` x 720
(0.3 s after the landing past `Bump`); 010·4 A1 0.4 s pause half-way, A2 `Lip` x 1056–1104 (0.2 s); 010·5 A1
`speed_k` 1.25, A2 `Late` 2 spikes at x 456, 0.3 s after the door clears the bump.

**Engine extensions (reuse first, each with a Suite 30 test):**
- MovingExit `hop_arcs` / `hop_times` / `hop_open` (per hop: a dip under the floor, its own time, open while it
  slides);
- MovingBlock `stand_time` (stand on the block that long without a break → `switch_steps`; leaving resets);
- PuppetDoor `marks` + `passed` signal (traps chain on the door's place); `start_active` now stays BEFORE until
  the first input (the shared reset contract: every trap is BEFORE after a reset);
- validator: an open last slide counts as caught where it starts; a PuppetDoor is an exit with a place check and
  no route check; a decoy door (SpringTrap look DOOR) is a spring for the static estimate;
- trace tool prints the puppet door's place.

| Stage | Finding at implementation | Change |
|---|---|---|
| 010·1 R1–R3 | A 3-tooth (72 pt) set leaves ≈ 4 f per take-off (105 pt reach − 72 − the hurtbox), under the D5 floor (6 f) | Sets of 2 teeth (48 pt), still at the door's old spot; islands of 72 pt between strips (rule ≥ 48); narrowest take-off 7 f |
| 010·2 R4 | 0.45 s per pad needs 373 pt/s over a 168 pt pitch; Nib runs 244 pt/s (≥ 0.69 s a pad): impossible | 0.62 s per pad, the tightest wave that can be run (pitch and gaps kept); the take-off from P1 has ≈ 9 f; a 12 f pause on P5 is caught |
| 010·2 R1 | A pad 28 pt above the floor was out of reach across the 96 pt gap | The pads stand in the field (top 552, 24 tall) and sink behind the terrain; the field starts at x 324 so the first take-off has 8 f |
| 010·3 A2 | Steering right during the drop landed past `Land` (skip) | A terrain lip under floor 2's end (x 144–168, y 432–528): the drop lands on `Land` |
| 010·3 R2 | MovingExit closed the door during a hop, so a sliding door could not be caught | `hop_open` |
| 010·4 R2–R3 | The bounce rhythm is fixed (0.8 s); the 7th bounce (5.6 s) came after the slide ended | The decoy holds 0.15 s at x 888 and sinks: the leap is made from the 6th bounce (4.8 s, decoy at ≈ 881) and lands on `Lip` (≈ x 1050–1100); a 7th bounce finds no door |
| 010·4 R2 | A door top 48 pt above the start ledge was out of reach | Pit floor y 624, decoy top 540 (36 pt above the ledge) |
| 010·5 R3 / A2 | `PitLid` and `Late` follow the door, not Nib | PuppetDoor `marks` (x 656, x 528) |
| 010·5 | `start_active` left the door TRIGGERED after a reset | BEFORE until the first input (the door still copies from the start) |
| 008 regression | — | see Level 009 (fire_count fix) |

**Pars** (bot clears 7.72 / 8.05 / 13.02 / 7.00 / 5.20 s): 9.0 / 10.0 / 15.0 / 9.0 / 6.0 s.

**Narrowest windows:** 010·1 7 f (every take-off 7–11 f), 010·2 8 f, 010·3 9 f (the door is still caught after a
20 f pause, not after 40 f), 010·4 9 f (first jump; the leap from the 6th bounce works from decoy x 853 to 909),
010·5 bump ≈ 9 f, late spikes 12 f, pit ≈ 9 f (frame windows, the route is timed by the door). Every one meets
its tier floor (D5 6 f, D6 5 f). Estimates D6 / D6 / D5 / D5 / D4 for declared D5 / D5 / D5 / D6 / D6: the
estimator reads 010·4 and 010·5 low because their routes are timed by bounces and by the door, not by `to`
points.

**Checks:**
- validator: 10 levels, 50 stages, 0 errors, 0 warnings;
- `--level=010`: 391 tests, 6915 checks, 0 failed; Suite 30 35 / 35;
- `--level=001-010`: 395 tests, 9965 checks, 0 failed (frozen 001–005 unchanged);
- OPPO: **pending** (the phone is off adb); replays run at the end-of-batch device QA;
- Pencil board 60.10: **pending** (sync after the device QA; the owner saves with Cmd+S).

**Skip check (bot attempts, each must fail):**
- 010·1: a held run dies at `SetA`; walking on after a landing dies on `LandA`; a 30 f pause before the way back
  is caught by the creeper;
- 010·2: a 1.0 s stand (50 f pause + the walk) sinks the pad, and Nib falls on the way back; a 12 f pause on P5 is
  caught by the wave; stopping on the safe floor after the return dies on `Edge`; the far ledge is a dead end;
- 010·3: a 20 f pause under `Chunk` is crushed; a 24 f pause on `Land` falls; a 40 f pause before the bumps loses
  the door to the bed; the drop cannot be steered past `Land`;
- 010·4: a pause on the lip falls; a 7th bounce falls into the pit;
- 010·5: holding right walks the door into the gap; no jump at `Late` or at the pit breaks the door; jumping
  before `Late` pops lands the door on it.

### Dome trigger 30 × 18 (owner decision, 2026-12-16)

The owner rejected the stretched dome look (1d0f4c2: too big) and chose **trigger = the visible 30 × 18 mound** for every
dome. This is a gameplay change; the geometry moved so that each dome is reached exactly as before:

| Stage · dome | Trigger before → after | Geometry change | Kept |
|---|---|---|---|
| 009·1 Grow | (144, 504, 48, 24) → (153, 510, 30, 18) | — | centre x 168 |
| 009·1 Shrink (ceiling) | (504, 372, 96, 48) → (537, 402, 30, 18) | `Ceil2` bottom 372 → 402 | dome bottom 420: normal jump still 12 pt short |
| 009·1 Last | (1020, 564, 24, 12) → (1017, 570, 30, 18) | 30 × 12 notch in `Lower` (x 1017–1047, floor 588) | hop window x 972–1002 (bot sweep, same as before; on the floor it fell to 980–990) |
| 009·2 Grow | (108, 504, 48, 24) → (117, 510, 30, 18) | — | — |
| 009·2 Shrink (ceiling) | (192, 420, 48, 48) → (201, 450, 30, 18) | `CeilC` bottom 420 → 450 | dome bottom 468; tall Nib (72) fits under 450 |
| 009·2 R | (948, 480, 48, 48) → (957, 510, 30, 18) | — | see below |
| 009·3 Thin / Wide | (744, 264) / (872, 552) 48 × 24 → (753, 270) / (881, 558) 30 × 18 | — | — |
| 009·4 Grow | (168, 552, 48, 24) → (177, 558, 30, 18) | — | — |
| 009·5 Tiny | (168, 264, 48, 24) → (177, 270, 30, 18) | — | — |
| 009·5 Flat (ceiling) | (384, 490, 96, 48) → (417, 520, 30, 18) | `Stal` bottom 490 → 520 | dome bottom 538: tiny's jump reaches it, standing normal Nib clears it by 2 pt |
| 009·5 Lintel | (1092, 276, 24, 12) → (1089, 270, 30, 18) | — | hop window x 986–1058 (was 984–1072); still above the D5 floor |

**009·2 R:** with 18 pt height a tiny hop from x ≈ 924–932 (≈ 2 f) cleared R, and tiny could then clear the 72 pt
last gap, so R could be skipped. The bot also found a shortcut that already existed in the accepted version (370
frames): touch R, walk on, and jump the last gap once TALL's jump multiplier applies, skipping R4, R5 and A1.
**Fixed after the owner's review (2026-12-16):** the take-off edge waits sunk below the room and rises with R's
`form_reverted`, and the far ledge starts at x 1176 (last gap 96 pt; `GapSp` 4 spikes). A body that skipped R, or
ran on after touching it, has no edge: the gap from the hood's end is 144 pt, and a normal jump falls ≈ 9–12 pt
short. The dome, the hood, the platform and every timing are unchanged. Bot: the intended route clears (599 f).
Every skip attempt dies: walk-through with waits 0–40 f, edge jumps after the TALL multiplier, the tiny hop. The
last-jump window went from 16.7 f to 10.8 f; the stage's narrowest window is still 9.8 f, above the D6 floor.
Suite 30 `test_009_2_takeoff_rises_only_with_the_revert`.

Checks: bot clears 009·1–5 (frames 281 / 599 / 562 / 428 / 608, unchanged); validator 0 / 0; `--level=009`
399 tests, 0 failed (Suite 30 39 / 39, Suite 27 7 / 7).
