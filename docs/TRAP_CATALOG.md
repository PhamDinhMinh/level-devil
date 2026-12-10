# Trap Catalog — implemented traps (Phase 4.0)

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
| `nervous_floor` | variant of 05 | `traps/nervous_floor.gd` | zone in front of the tile | wobble 0.15 s → tile 12 pt lower | AnimatableBody2D, stays solid | creak | D1 | floor, fake_danger, tutorial |
| `collapsing_floor` | 05 | `traps/collapsing_floor.gd` | band on the surface, **or a look-ahead zone** (proximity drop) | shake `shake_time` → falls; collision off past +520 pt | AnimatableBody2D | trap | D1 | floor, drop, proximity |
| `hidden_spikes` | 01 | `traps/hidden_spikes.gd` | zone, or fired by another trap | pop in 0.08 s → up `up_time`, then retract and re-arm; `up_time < 0` stays up | Hazard live from 50 % of the pop | trap | D2 | spikes, hidden, proximity |
| `moving_exit` | 15 | `traps/moving_exit.gd` | one zone per hop, in order | 0.35 s arc to the next anchor (door disabled while moving) → last anchor | door only | trap | D2 | exit, relocate |
| `fake_exit` | 14 | `traps/fake_exit.gd` | doorway zone | door fades in 0.2 s and fires linked spikes → gone | none | — | D3 | exit, fake, chain |
| `sliding_hazard` | 04 (variant) | `traps/sliding_hazard.gd` | zone. **`zone_require = JUMP`** makes it jump-reactive; ANY makes it approach-reactive. | visible spike row slides to a **fixed** `offset` in `move_time` → stays, or returns after `return_after` and re-arms | Hazard moves with the row | trap | D2 | spikes, relocate, reactive |
| `shifting_gap` | new (05/06 family) | `traps/shifting_gap.gd` | zone | visible gap slides from `gap_from` to `gap_to`; the old gap becomes floor | two StaticBody2D shapes re-fitted every frame | trap | D2 | floor, pit, relocate, proximity |
| `collapse_wave` | 23 (variant) | `traps/collapse_wave.gd` | zone | tile *i* drops at `first_delay + i·interval` in `direction` → all gone | one shape per tile, disabled on drop | trap | D3 | floor, drop, chase, pressure |
| `fake_floor` | 06 | `traps/fake_floor.gd` | contact band (records the fall) | none; the player drops through. Optional dashed outline after the first fall, kept across resets. | none | — | D2 | floor, fake, hidden |
| `falling_block` | 09 | `traps/falling_block.gd` (style BLOCK) | zone (usually the column below) | shake → falls; underside deadly while falling → becomes a solid step | AnimatableBody2D + Hazard while falling | trap, land | D2 | ceiling, drop, bait |
| `falling_spikes` | 03 | `traps/falling_block.gd` (style SPIKES) | zone (place it before the column to allow baiting) | shake → falls → embeds and disappears | Hazard while falling | trap, land | D3 | ceiling, spikes, drop, bait |
| `disappearing_platform` | 11 | `traps/disappearing_platform.gd` | surface band (default) or zone | blinks `blink_count`×`blink_time` (≥ 0.1 s each) → gone; back after `gone_time` and re-arms (< 0 stays gone) | StaticBody2D, disabled while gone | creak | D2 | platform, timed, tell |

Engine features that implement library entries without a script of their own:
- **#24 Delayed Trap**: `trigger_delay` on any trap.
- **#25 Chain Reaction**: `fire_with` and `armed_by`.

Library coverage: entries **01, 03, 04, 05, 06, 09, 11, 14, 15, 23, 24, 25**. That is 12 of 32, plus 2 research-driven variants (`shifting_gap`, `nervous_floor`).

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
