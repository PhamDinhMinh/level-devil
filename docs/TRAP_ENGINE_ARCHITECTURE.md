# Trap Engine Architecture

Phase 2 implemented the engine plus the 5 traps Level 001 needs. **Phase 4.0** added zone conditions, trigger delay, chains, an audio-cue hook, params validation and six reusable World 01 traps (see [Phase 4.0 upgrade](#phase-40-upgrade) below). The production list of placeable traps is [TRAP_CATALOG.md](TRAP_CATALOG.md); the full design list of 32 ideas is [TRAP_LIBRARY.md](TRAP_LIBRARY.md).

## Pieces

| Class | File | Role |
|---|---|---|
| `TrapBase` | `core/traps/trap_base.gd` | Base for every trap: id, state machine, trigger counting, reset, enable/disable, tracked tweens, debug draw, signals |
| `TriggerZone` | `core/traps/trigger_zone.gd` | Area2D on L5 (mask L2) with a local `rect`. Fires `player_entered` once (`one_shot`) until `rearm()`. Also polls for a player already inside |
| `Hazard` | `core/traps/hazard.gd` | Area2D on L3 with an `active` flag. The player's hurtbox polls active hazards each physics frame |
| `Stage` | `core/stage/stage.gd` | Owns the player, camera and death/respawn sequence. `reset_stage()` calls `reset()` on every node in group `stage_resettable` inside it |
| `TrapDef` / `TrapRef` | `core/defs/` | Data side: library number, trigger kind, default params; a stage lists `TrapRef`s |

Implemented traps: `NervousFloor`, `CollapsingFloor`, `HiddenSpikes`, `MovingExit`, `FakeExit` (in `traps/`). Interactables: `Spring`, `ExitDoor`, `Spikes` (static), `OneWayPlatform`.

## TrapBase contract

```
signal triggered(trap)            # once per activation
signal state_changed(trap, state) # BEFORE → TRIGGERED → AFTER (or back to BEFORE for cyclic traps)
signal was_reset(trap)

@export trap_id, def_id, enabled
var state, trigger_count, reset_count

_build()          # create nodes once (in _ready)
_restore()        # put everything back to the Before state (called on _ready and every reset)
_on_trigger(p)    # start the effect
fire(p)           # guarded: only when enabled and in BEFORE
reset()           # see below
set_enabled(on)   # disabled traps ignore triggers without consuming them
_tween() / _after(sec, cb) / live_tween_count()
```

### Reset guarantees (tested on every Level 001 trap)

`reset()` does the following:

1. Increments `_gen`. Every `_after()` callback captured the old generation and becomes a no-op, so no stale callback can run.
2. Kills every tween created with `_tween()`. `live_tween_count()` is 0 right after.
3. Sets `state = BEFORE` and calls `_restore()`, which restores transforms, visibility and collision (for example the collapse segment's shape is re-enabled and the moving door goes back to anchor 0).
4. Re-arms every child `TriggerZone`. A 2-frame grace stops the zone from firing on stale overlap data from the player's pre-reset position.
5. Emits `was_reset`.

Signal connections are made once in `_build()`, never in `_restore()`. Eleven consecutive resets leave the connection counts unchanged (`_reset_contract` test).

The Stage's own async sequences (death, door entry) and the Player's (respawn, door fade) use a `_seq` counter in the same way. A restart in the middle of a death or door animation cannot complete the old sequence.

### Tween lifecycle (Phase 2.1)

- `_tween()` first drops finished tweens from the tracked list (`_prune_tweens()`). Before this, a cyclic trap that was never reset (Hidden Spikes left cycling) kept every finished Tween: 1,000 cycles retained 3,999 Tween refs, +3,793 objects and ≈ 2.3 KB per cycle. That memory was released on the next reset, so it was **unbounded retention, not a leak past reset**. After the fix, the tracked list stays ≤ 2 tweens.
- `reset()` sets each zone's `armed` to the trap's `enabled` flag after `rearm()`, so a disabled trap stays disarmed through a restart.
- The Player no longer awaits tween signals. `respawn_at()` / `enter_door()` run one tracked `_anim_tween` and take an `on_done` callback guarded by `_seq`. `reset_to()`, `die()` and `freeze()` call `_begin_sequence()` (kills the tween, bumps `_seq`) and `_clear_motion()` (alpha, white flash, facing, land timer, fall peak, animation lock). A restart during the door fade used to leave the player at alpha 0.2.
- `Stage.reset_stage()` also clears screen shake, camera offset and any `DeathBurst` still flying.

Stress evidence (`test_10_trap_stress.gd`, fixed-step, Phase 2.1 code):

| Check | Result |
|---|---|
| Hidden Spikes, 1,000 trigger/retract cycles, no reset | Tracked tweens ≤ 2; objects slope < 0.25 per cycle; static memory slope < 1 KB per cycle (least-squares over 10 samples); node count flat; signal connection counts unchanged |
| Reset at every phase of the cycle (before, popping, up, retracting) | State BEFORE, hazard off, 0 tweens, zone armed |
| Re-arm while the player stands in the zone | Fires again after the 2-frame grace, never on stale overlap |
| Disabled trap through reset | Stays disarmed |
| All Level 001 traps after many restarts | Tween and object counts bounded |

### Disable

`set_enabled(false)` disarms the trap's zones. `set_enabled(true)` re-arms them if the trap is still in BEFORE. If the player is already standing in the zone, it fires on the next frame.

## Per-trap behaviour

| Trap | Trigger | Triggered | After | Reset |
|---|---|---|---|---|
| Nervous Floor | Zone in front of the tile | Wobble 0.15 s (±2 pt), creak SFX, surprise face | Tile 12 pt lower (AnimatableBody2D) | Tile at rest height |
| Collapsing Floor | Thin band on the segment's top surface | Cracks + shake 0.25 s | Falls under gravity 1130. Past +520 pt it is hidden and collision is disabled | Back in place, collision on, no cracks |
| Hidden Spikes | Zone (or fired by Fake Exit) | Pop 12 pt in 0.08 s, hazard live from 50 % | `up_time` 1.2 s, then retract 0.2 s and re-arm (cyclic). `up_time < 0` stays up | Lowered behind terrain, hazard off |
| Moving Exit | One zone per hop index; out-of-order entries ignored | 0.35 s parabolic hop to the next anchor, door disabled while moving | After the last hop (`max_hops = anchors − 1`) | Door at anchor 0, enabled |
| Fake Exit | Doorway zone (30 × 48) | Door fades out in 0.2 s and fires the linked Hidden Spikes | Door gone, spikes stay up | Door visible, spikes lowered |

## Death and respawn flow

```
Player.die(cause)                    # single entry point, ignored unless ACTIVE (no double counting)
 └ Stage._on_player_died
     player_died → LevelRunner: SaveService.record_death (memory only), HUD counter
     flash 0.05 s (or red tint if Flash Effects OFF)
     DeathBurst (24 pixel particles) + screen shake 4 pt (if enabled; halved with Reduced Motion)
     0.32 s burst/scatter
     [Auto Retry OFF: awaiting_retry → wait for jump/tap]
     reset_stage()                   # every trap + interactable in place, no scene reload
     Player.respawn_at(spawn)        # 3 × 0.06 s materialise
     control_returned → respawn time recorded (frames + wall clock)
```

Measured (Phase 2): control returns 566.7 ms after the hit (34 physics frames). In real time over 100 deaths the median is 566.7 ms and the max 570.3 ms. Node and object counts do not grow. See [TEST_REPORT.md](TEST_REPORT.md).

## Debug view

F3 or the launcher toggle (`Game.set_debug_overlay`) draws:

- trigger zones (magenta) with a `trap_id [STATE]` label;
- hazards (red);
- nervous and collapse bodies (cyan);
- door anchors (gold);
- the camera rect (yellow) and the spawn box (blue).

## Adding a trap

1. Create `traps/<name>.gd` with `extends TrapBase` and a `class_name`.
2. Create nodes in `_build()`, including `_add_zone(rect)` for triggers. Write `_restore()` so that calling it at any moment returns the Before state. Start effects in `_on_trigger()` using only `_tween()` / `_after()`.
3. Add a `TrapDef` to the library data and place the node in a stage scene.
4. Add the trap to `test_03_traps.gd` with `_reset_contract(stage, "NodeName", mid_wait)`, plus a troll scenario.


## Phase 4.0 upgrade

The reference research ([REFERENCE_GAMEPLAY_RESEARCH.md](REFERENCE_GAMEPLAY_RESEARCH.md) §5) showed that good troll traps react to the player's **verb** (approach, jump, return), relocate hazards to **fixed** targets, chase, and chain. These were added without rewriting the Phase 2 contract. Every Level 001 trap and test is unchanged, apart from the audio call going through the new hook.

### Audit findings that drove the change

| Finding | Before | After |
|---|---|---|
| Triggers only knew "player is inside" | `TriggerZone` fired on overlap | `require` (ANY / GROUNDED / AIRBORNE / JUMP) and `require_dir` (−1 / 0 / +1), checked every frame while the player is inside. `Player.last_jump_frame` feeds JUMP. |
| No delayed effect | Each trap would need its own timer | `TrapBase.trigger_delay`. The trap goes TRIGGERED at once (no double trigger), and the effect runs through `_after()`, so reset cancels it. |
| Chains were hard-wired | `FakeExit.spikes_path` called `HiddenSpikes.fire()` directly | Generic `fire_with` + `chain_delay`, and `armed_by` (gate). Connected **once**, deferred, on the source's `triggered` signal; `reset()` closes gates again. Tests cover 11 resets with no extra connections. `FakeExit` keeps its own path for Level 001 compatibility. |
| Audio was hard-coded per trap | `Audio.play("trap")` | `_cue(default)` honours `audio_cue` (override, or `none` for silent). This is the single audio hook for every trap. |
| TrapRef params were never checked | `TrapRef.params` was unused | `param_schema()` (exported script vars, minus identity) and `apply_params()` (sets values, rejects unknown keys and wrong types, allows int→float). The level validator uses the schema. |
| No machine-readable catalogue | Only the `TrapDef` class | `TrapCatalog.TRAPS`: script, library number, minimum tier and tags for each implemented trap |

### New traps

Each new trap follows the base contract: `_build()` once, `_restore()` on every reset, effects only through `_tween()` / `_after()`, and state set by `_set_state()`.

| Trap | Technique | Why it is safe on reset |
|---|---|---|
| `SlidingHazard` | Spike sprites **and** the Hazard live under one `holder`; one tween moves the holder | `_restore()` zeroes the holder position. The tween is tracked, so it is killed on reset. |
| `ShiftingGap` | Two `RectangleShape2D`s on one StaticBody2D, re-fitted by `_set_gap(x)` from a `tween_method`. Visuals are re-fitted together with the shapes. | `_restore()` calls `_set_gap(gap_from)`. A zero-width side is disabled rather than given a zero-size shape. |
| `CollapseWave` | One shape plus one `BlockVisual` per tile; each drop is scheduled with `_after()` | Every pending drop is invalidated by the generation counter. `_restore()` re-enables all shapes (deferred, which is physics-safe). |
| `FakeFloor` | Visual only; the zone just records the trigger | `revealed` is deliberately **kept** across resets (learnability aid). Everything else is restored. |
| `FallingBlock` | AnimatableBody2D moved in `_physics_process`; the underside Hazard is active only while falling | `_restore()` resets velocity, position and visibility and turns the hazard off. A death mid-fall resets the block to the top (tested). |
| `DisappearingPlatform` | Blink tween, then the shape is disabled; an optional return re-arms | The return step lives in the same tracked tween, so a reset during the blink or the gone phase cancels it. |

### Rules for new traps (engine contract, Phase 4.0)

1. Never connect signals in `_restore()`; connect only in `_build()` or `_connect_chain()`.
2. No `await` in traps. Use `_after()` or `_tween()`.
3. Collision changes during physics go through `set_deferred("disabled", …)`, or through shape resizing as in `ShiftingGap`.
4. Every exported param is a valid `TrapRef` param. Keep the names stable, because levels depend on them.
5. Add the trap to `TrapCatalog.TRAPS`, then add a behaviour test plus `_contract()` plus `_bounded()` in `tests/suites/test_17_trap_engine_v2.gd`.

### Evidence (`test_17_trap_engine_v2.gd`, fixed step)

| Check | Result |
|---|---|
| Zone conditions: JUMP ignores walking; AIRBORNE / GROUNDED; return trigger (`require_dir = −1`) | pass |
| Delay: TRIGGERED immediately; a reset during the delay cancels the effect | pass |
| Chain: delayed follow-up fires; gate opens on the source and closes on reset; 11 resets add no connections | pass |
| Audio hook: default, override, `none` | pass |
| `apply_params`: valid values accepted; unknown key and wrong type rejected | pass |
| Six new traps: behaviour with a real-input player and the reset contract | pass |
| 200 fire→reset cycles per trap (100 for CollapseWave) | node count flat (±2); no live tween after reset; tracked tweens bounded |
