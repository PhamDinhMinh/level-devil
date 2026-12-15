# Trap Catalog — implemented traps (Phase 4.0, extended in Phase 4.1)

This is the **production** list: traps a level designer can place today. The design list of all 32 ideas is [TRAP_LIBRARY.md](TRAP_LIBRARY.md); the engine contract is [TRAP_ENGINE_ARCHITECTURE.md](TRAP_ENGINE_ARCHITECTURE.md).

The machine-readable twin of this page is `core/traps/trap_catalog.gd` (`TrapCatalog.TRAPS`). Validators and the similarity checker read it. A test fails if a catalogued script is missing or its `def_id` does not match its key.

## Common parameters (every trap, from `TrapBase`)

| Param | Type | Default | Meaning |
|---|---|---|---|
| `trap_id` | StringName | — | Unique within the stage, e.g. `l002_s03_slide`. Required. |
| `enabled` | bool | true | A disabled trap ignores triggers without consuming them. |
| `trigger_delay` | float s | 0 | Gap between the trigger and the effect (Delayed Trap #24). The trap goes TRIGGERED at once, so it cannot double-fire. |
| `audio_cue` | StringName | "" | Override for the default SFX. `none` makes it silent. Must name an `Audio.SFX` key. |
| `fire_with` | NodePath | — | When that trap triggers, this one fires after `chain_delay` (Chain Reaction #25). |
| `chain_delay` | float s | 0 | — |
| `armed_by` | NodePath | — | This trap's zones stay disarmed until that trap triggers. Closed again on reset. |
| `zone_require` | ANY / GROUNDED / AIRBORNE / JUMP | ANY | Condition on the player for the trap's own zones. JUMP means the jump button was pressed inside the zone. |
| `zone_dir` | −1 / 0 / +1 | 0 | Direction the player must be moving in. Use −1 on a zone already passed for a return-triggered trap. |

States: every trap goes **BEFORE → TRIGGERED → AFTER**, and cyclic traps return to BEFORE. Every trap fully restores itself on reset (death or Restart). See the reset guarantees in [TRAP_ENGINE_ARCHITECTURE.md](TRAP_ENGINE_ARCHITECTURE.md).

## Implemented traps

| id | Library # | Script | Trigger | States (Triggered → After) | Collision | Audio (default) | Min tier | Tags |
|---|---|---|---|---|---|---|---|---|
| `nervous_floor` | variant of 05 | `traps/nervous_floor.gd` | zone in front of the tile | wobble 0.15 s → tile 12 pt lower (tile and collision move together); R1.3 `drop`: after the wobble the support goes at once and the tile falls (a real hole) | AnimatableBody2D, stays solid (`drop`: off at drop start) | creak | D1 | floor, fake_danger, tutorial |
| `collapsing_floor` | 05 | `traps/collapsing_floor.gd` | band on the surface, **or a look-ahead zone** (proximity drop) | shake `shake_time` → falls; **R1.3 HOLE-01: support collision off on the frame the drop starts** (the falling segment is visual only) | AnimatableBody2D | trap | D1 | floor, drop, proximity |
| `hidden_spikes` | 01 | `traps/hidden_spikes.gd` | zone, or fired by another trap | pop in 0.08 s → up `up_time`, then retract and re-arm; `up_time < 0` stays up | Hazard live from 50 % of the pop | trap | D2 | spikes, hidden, proximity |
| `moving_exit` | 15 | `traps/moving_exit.gd` | one zone per hop, in order | 0.35 s arc to the next anchor (door disabled while moving) → last anchor | door only | trap | D2 | exit, relocate |
| `fake_exit` | 14 | `traps/fake_exit.gd` | doorway zone | door fades in 0.2 s and fires linked spikes → gone | none | — | D3 | exit, fake, chain |
| `sliding_hazard` | 04 (variant) | `traps/sliding_hazard.gd` | zone. **`zone_require = JUMP`** makes it jump-reactive; ANY makes it approach-reactive. | visible spike row slides to a **fixed** `offset` in `move_time` → stays, or returns after `return_after` and re-arms | Hazard moves with the row | trap | D2 | spikes, relocate, reactive |
| `shifting_gap` | new (05/06 family) | `traps/shifting_gap.gd` | zone | visible gap slides from `gap_from` to `gap_to`; the old gap becomes floor | two StaticBody2D shapes re-fitted every frame | trap | D2 | floor, pit, relocate, proximity |
| `collapse_wave` | 23 (variant) | `traps/collapse_wave.gd` | zone | tile *i* drops at `first_delay + i·interval` in `direction` → all gone | one shape per tile, disabled on drop | trap | D3 (D2 only as a tagged conditional exception, see batch 1 use) | floor, drop, chase, pressure |
| `fake_floor` | 06 | `traps/fake_floor.gd` | contact band (records the fall) | none; the player drops through. Optional dashed outline after the first fall, kept across resets. | none | — | D2 | floor, fake, hidden |
| `falling_block` | 09 | `traps/falling_block.gd` (style BLOCK) | zone (usually the column below) | shake → falls; underside deadly while falling → becomes a solid step | AnimatableBody2D + Hazard while falling | trap, land | D2 | ceiling, drop, bait |
| `falling_spikes` | 03 | `traps/falling_block.gd` (style SPIKES) | zone (place it before the column to allow baiting) | shake → falls → embeds and disappears | Hazard while falling | trap, land | D3 | ceiling, spikes, drop, bait |
| `disappearing_platform` | 11 | `traps/disappearing_platform.gd` | surface band (default) or zone | blinks `blink_count`×`blink_time` (≥ 0.1 s each) → gone; back after `gone_time` and re-arms (< 0 stays gone) | StaticBody2D, disabled while gone | creak | D2 | platform, timed, tell |

### Batch 1 engine foundation (Phase 4.1)

Added before the batch 1 Pencil design, from the reference research ([BATCH_01_RESEARCH_REPORT.md](BATCH_01_RESEARCH_REPORT.md)). They are shared engine pieces with test fixtures (`tests/suites/test_20_engine_foundation.gd`); no official stage uses them yet. They find their player through their own Stage (`TrapBase.stage_player()`), never the first player in the tree.

| id | Library # | Script | Trigger | States (Triggered → After) | Collision | Audio (default) | Min tier | Tags |
|---|---|---|---|---|---|---|---|---|
| `moving_block` | new (L3 research) | `traps/moving_block.gd` | zone, chains, plus `hold_triggers` that pause the sequence until entered (`hold_require` GROUNDED = a rider) | runs `steps` in order (`to`, `time`, `wait`, `shake`, `hold`, `hide`) → AFTER; `loop` repeats forever and re-arms its hold zones each lap (a lift that runs only while ridden). `start_hidden` = a pillar inside the floor until its first step | solid AnimatableBody2D. **Push**: a player in its way moves with it. **Carry**: riders move with it (engine platform velocity), a wall scrapes them off. **Crush**: pushed or lifted into another solid → death `crush` (`crush = false`: it just stops pushing) | trap | D2 | block, push, carry, crush, sequence |
| `hidden_platform` | new (L4 research) | `traps/hidden_platform.gd` | zone or chains (for its action); contact is tracked separately | `reveal` NEVER / ON_CONTACT / ALWAYS (`keep_revealed` across deaths only when `GameplayPolicy.keep_revealed` is on, off by default since R1.3; an active Restart Stage hides it again); action VANISH (blinks `blink_count` × `blink_time`, then not solid) or MOVE (`move_offset` in `move_time`); optional `wobble_time` tell; `flash_time` shows a moved, unrevealed stone where it lands; the validator walks the moved rect (`after_rects`) | solid or `one_way` (L6) | creak (vanish), trap (move) | D2 | platform, hidden, reveal |
| `pickup` | new (L4 research) | `traps/pickup.gd` | touch (collect / hazard); zone or chains for `on_fire` | kind COLLECT (hidden, `collected` signal, `Stage.pickups_collected()`) or HAZARD (kills, red with a dark cross); `on_fire` VANISH, BECOME_HAZARD, BECOME_COLLECT, DRIFT (`drift_velocity`, wraps in `wrap_rect`), MOVE. Collected pickups come back after a death unless `keep_collected`. `fire_on_collect` makes collecting fire its chain (switch); `drift_hazard` turns DRIFT pickups into hazards; `cure_with` turns them back into calm pickups when that pickup fires. The HUD ember chip counts pickups per life (`set_embers`). No currency | Hazard area only in HAZARD | ui_tap (collect) | D1 | pickup, bait, meaning |
| `control_rule` | new (L5 research) | `traps/control_rule.gd` | always on for its stage; zone or chains for its `fire_*` change; `toggle_triggers` lines | base rule each life: `reverse_x`, `jump_mode` NORMAL / DISABLED / REMAP (jump fires `remap_targets`), `jump_scale`. `toggle_on_landing`; one-shot `toggle_triggers`; optional `flip_velocity` (R1.3 W01-002: the reversed speed is held for `flip_lock_frames`, default 8, whatever the player holds). `show_cue`: a flat badge above Nib, never shown by default (`cue_after_deaths` −1; N ≥ 0 = after N deaths); the touch arrows never swap (R1.3 HINT-01). `apply_base` false for extra trigger-only rules in the same stage (one base rule owns the cue); `line_color` draws each trigger / toggle line as a fixed band, never by default (`lines_after_deaths` −1); `line_style` SOLID / DASHED / BEADS gives it an abstract pattern with a 1 pt ink edge, so colour is never the only cue (Level 005: blue dashed, green solid, gold beads; no arrows, so a line never says what it does). The validator's reachability uses the strongest `jump_scale` in the stage | none | — | D3 | controls, reverse, remap, jump_strength |

Rules for the new pieces:
- **Global physics is never changed.** `control_rule` only sets per-stage modifiers on the player (`Player.set_controls`); `PlayerTuning` stays as it is (tested).
- **No state signals by default (R1.3 HINT-01, R2.0 decision).** `control_rule` never shows its badge or lines, not even after a death; the touch arrows never swap. A stage that needs one sets `cue_after_deaths` / `lines_after_deaths` ≥ 0 and says why on its board.
- **Telegraph movement.** A `moving_block` step that can kill (push into a pit, crush) should have a `shake` of at least 0.2 s, and `hidden_platform` actions a `wobble_time`, unless the stage is designed around the surprise and the first death is readable.
- **Remap targets** should be cyclic (`sliding_hazard` with `return_after`) so every press can fire them again.

Engine features that implement library entries without a script of their own:
- **#24 Delayed Trap**: `trigger_delay` on any trap.
- **#25 Chain Reaction**: `fire_with` and `armed_by`.

Library coverage: entries **01, 03, 04, 05, 06, 09, 11, 14, 15, 23, 24, 25**. That is 12 of 32, plus 2 research-driven variants (`shifting_gap`, `nervous_floor`) and the 4 batch 1 foundation pieces above.

### Batch 1 use (Pencil design, waiting for the Design Gate)

| Trap | Stages (level · stage) |
|---|---|
| `nervous_floor` | 001·1, 001·5 |
| `collapsing_floor` | 001·1, 001·2 (×2, one look-ahead), 001·5, 004·1 |
| `shifting_gap` (+ `trigger_delay`) | 001·3 |
| `collapse_wave` | 001·4 (×2) |
| `moving_exit` | 001·5; 002·5 (real door hops in from off-screen) |
| `sliding_hazard` | 002·1 (JUMP), 002·2 (×2, approach), 002·3 (×2, AIRBORNE), 002·5 (long tide), 005·3 (×3, remap targets, `return_after`) |
| `fake_exit` | 002·3, 002·5 |
| `hidden_spikes` | 002·3, 002·4 (×4, `fire_with` chain), 002·5 |
| `falling_block` (solid after) | 002·4, 004·3 (`zone_require` JUMP) |
| `falling_spikes` | 003·4 (×2) |
| `moving_block` | 003·1 to 003·5 (rise, slide, push, carry, crush, hold triggers, `fire_with`) |
| `hidden_platform` | 004·2 (×5, VANISH chain), 004·4 (×4, one MOVE with wobble) |
| `pickup` | 004·1 to 004·5 (COLLECT; 004·2 VANISH chained to the stones; 004·5 switch + cure via `fire_on_collect`, drifting hazards with `cure_with`) |
| `control_rule` | 005·1 (reverse), 005·2 (reverse → normal), 005·3 (REMAP → normal), 005·4 (jump scale 1.5 / 1.0 / 1.5), 005·5 (toggle lines, `flip_velocity`) |

> **From 2026-12-15:** disguised traps follow Visual Trap Consistency ([GAMEPLAY_DESIGN_RULES.md](GAMEPLAY_DESIGN_RULES.md) §3). A terrain-look piece (`BlockVisual`) is drawn as part of the terrain while at rest, via `BlockVisual.link_stage`, and suite 27 checks every produced stage. New components reuse this renderer. The warning rule below is history.

Warning rule adopted on 2026-12-10, after the user asked to keep the troll ("troll first, fair second", board 45, [WORLD_01_CONTENT_PLAN.md](WORLD_01_CONTENT_PLAN.md)). Visible marks before the trigger are removed again, as TRAP_LIBRARY rule 1 requires:
- A trap's BEFORE state looks ordinary.
- The tell comes as the trap fires.
- A memory mark stays after the first time. **Superseded in R1.3:** memory marks are off by default (below).

Decisions at the Final Design Gate (user, 2026-12-10):
- **`collapse_wave` at D2 is a conditional exception, not a new default.** The trap's default min tier stays **D3**. Only a stage tagged `tier_exception` may use it at D2 (catalog `exception_tier` 2), and only when the wave is slower than the run (validator rule `WAVE_SPEED`) and the stage has an honest rest tile. Used once: 001·4.
- **Validation of movers** (Phase 4.1, M3): every block stop counts as a solid for the reachability estimate (`after_rects`), and a block carries its rider from each stop to the next (`carry_stops`, one-way edges). `support_only` marks a helper that is never a threat by itself, so the difficulty estimate skips it.
- **`memory_mark`** (shared engine piece, built in Phase 4.1; `memory_mark` on `TrapBase`, drawn by `core/stage/memory_mark.gd`). **R1.3 HINT-01: off by engine policy** (`GameplayPolicy.memory_marks = false`); the stage data flag is ignored, and the mechanism below is kept behind the flag only:
  - A trap with `memory_mark` on leaves a mark after it fires: cracks (`collapsing_floor`), a rail (`shifting_gap`, `moving_block`), a travel groove (`sliding_hazard`) or a dashed outline (`falling_block`).
  - It appears only after that trap has fired, never for a trap that has not fired.
  - It stays across death and respawn.
  - It is cleared by an active Restart Stage, by a stage change and by leaving the level.
  - It is never saved.
  - Visual only: no collision, timing or physics change (test `test_memory_mark_changes_no_collision_or_timing`).
  - Used by 10 of the 25 batch 1 stages.
- **`moving_exit` with an off-screen first anchor** (002·5). The validator must allow it.

None of the 25 stages needs a new trap script beyond the batch 1 foundation.

Interactables (not traps, no state machine): `Spikes` (static), `Spring`, `ExitDoor`, `OneWayPlatform`.

## Inventory of the 32 library traps (audit, Phase 4.0)

| # | Trap | Status | Notes / reuse |
|---|---|---|---|
| 01 | Hidden Spikes | ✅ implemented (L001) | Cyclic retract tested over 1,000 cycles |
| 02 | Rising Spikes | ⏳ not implemented | Can reuse the `SlidingHazard` row with a vertical offset and a slow `move_time`. A thin wrapper is planned for World 02. |
| 03 | Falling Spikes | ✅ Phase 4.0 | `FallingBlock` style SPIKES |
| 04 | Moving Spikes | ✅ variant | `SlidingHazard` (one-shot or `return_after` cycle). A continuous patrol is not needed in World 01. |
| 05 | Collapsing Floor | ✅ implemented (L001) | Proximity drop = a look-ahead `trigger_rect` with `shake_time` ≈ 0 |
| 06 | Fake Floor | ✅ Phase 4.0 | — |
| 07 | Falling Ceiling | ⏳ | `FallingBlock` with a wide rect plus `solid_after` covers most uses. Crush rules need a design pass. |
| 08 | Crushing Wall | ⏳ | Needs a horizontal-mover base. World 02+. |
| 09 | Falling Block | ✅ Phase 4.0 | — |
| 10 | Moving Block | ⏳ | Same horizontal-mover base as #08 |
| 11 | Disappearing Platform | ✅ Phase 4.0 | — |
| 12 | Reversed Controls | ⏳ | Needs a player input modifier stack (also #13, #18–20). World 03+. |
| 13 | Disabled Jump | ⏳ | Player modifier stack |
| 14 | Fake Exit | ✅ implemented (L001) | — |
| 15 | Moving Exit | ✅ implemented (L001) | — |
| 16 | Teleport Trap | ⏳ | Easy (zone plus `Player.reset_to`); held back to keep World 01 readable |
| 17 | Gravity Flip | ⏳ | Needs a player gravity sign plus a sprite flip. World 05+. |
| 18 | Low Gravity | ⏳ | Player modifier stack |
| 19 | High Gravity | ⏳ | Player modifier stack |
| 20 | Sudden Speed Change | ⏳ | Player modifier stack |
| 21 | Fake Safe Zone | ⏳ | `HiddenSpikes` plus an idle timer on the zone. Small; candidate for Phase 4.1. |
| 22 | Invisible Platform | ⏳ | The inverse of `FakeFloor` (collision without visual). Small; candidate for Phase 4.1. |
| 23 | Chasing Hazard | ✅ variant | `CollapseWave`. A moving spike wall is World 02+. |
| 24 | Delayed Trap | ✅ engine | `trigger_delay` |
| 25 | Chain Reaction | ✅ engine | `fire_with` / `armed_by` |
| 26 | Camera Trick | ⏳ | Stages are single-screen; low value until scrolling stages exist |
| 27 | Screen Flip | ⏳ | Accessibility-sensitive; finale only |
| 28 | Fake Victory | ⏳ | Needs a HUD banner hook; finale only |
| 29 | Expanding Obstacle | ⏳ | `ShiftingGap`'s re-fitted shape technique applies |
| 30 | Shrinking Platform | ⏳ | Same technique |
| 31 | Fake Checkpoint | ⏳ | No checkpoints in single-screen stages yet |
| 32 | Runaway Key | ⏳ | Reuses `MovingExit` anchors with a key pickup; needs a lock door |

## Placement rules

1. **Tier gate.** Do not use a trap below its `min_tier` (validator rule `TRAP_TIER`).
2. **One new behaviour per screen** in D1–D3 (research §3.4).
3. **Fixed end states.** Relocating traps (`sliding_hazard`, `shifting_gap`, `moving_exit`) move to fixed targets and never track the player.
4. **Readable tells.** A `disappearing_platform` blinks for at least 0.2 s. A `collapse_wave` must be slower than run speed (validator rule `WAVE_SPEED`).
5. **Timing windows.** The intended solution must leave a window of at least 6 frames at 60 fps (bot check, [GAMEPLAY_VALIDATION_GUIDE.md](GAMEPLAY_VALIDATION_GUIDE.md)).
