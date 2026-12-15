# Batch 02 stage trap mapping (Level 006–010) · Design Gate

Phase 4.2, branch `feat/world-01-batch-02`. One table per stage, following
[templates/STAGE_TRAP_MAPPING_TEMPLATE.md](templates/STAGE_TRAP_MAPPING_TEMPLATE.md) and the mandatory strategy
in [GAMEPLAY_DESIGN_RULES.md](GAMEPLAY_DESIGN_RULES.md) §1. The boards are in `design/level-devil.pen`,
board **60 — Batch 02 Design Gate**; PNG exports are in `design/exports/batch02/`.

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
| A1 | — | `hidden_spikes` "Thorn" on Layer3's top | Rises 0.6 s after Layer3 arrives. Nib must leave it with a jump before 0.6 s and come down on Layer4 (arriving at 1.25 s), so two jumps per beat on layer 3 | ADDED |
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
| R4 | Hop, never walk; wait on block 4 for block 5 | Stone5 appears 1.6 s after Stone4 (not 0.8) | The wait on Stone4 | RETAINED |
| A1 | — | `hidden_spikes` "Hush" (ceiling over Stone4, lowers to 1 module above it) | Fires when Nib lands on Stone4; any jump during the wait kills, so only a timed jump at Stone5's arrival is safe (the spikes rise back 0.1 s after Stone5 appears) | ADDED |
| A2 | — | `moving_exit` "Door" (2 anchors on the ledge) | Landing on the ledge sends the door from x 1056 to 1200 (0.35 s hop): the walk is longer while the ledge's lip `collapsing_floor` (x 960–1008) drops 0.4 s after landing | ADDED |

**Timing equivalence:** the stone rhythm keeps the reference's ≈ 0.8 s rebuild and ≈ 1.2 s lifetime.
- A1 window: 6 f between the spikes rising back and Stone4 vanishing.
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
