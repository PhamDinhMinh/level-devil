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

### Batch 2 engine components (Phase 4.2)

Approved by the user's brief of 2026-12-15 (§5). They are shared engine pieces with fixture tests
(`tests/suites/test_30_batch02_components.gd`), measured against the reference in
[BATCH_02_UNKNOWN_VERIFICATION.md](BATCH_02_UNKNOWN_VERIFICATION.md). No Level 006–010 stage uses them
before the Design Gate. Move-while-moving is **not** built (brief: no real need).

| id | Script | Trigger | States (Triggered → After) | Collision | Min tier | Tags |
|---|---|---|---|---|---|---|
| `first_input` | `traps/first_input.gd` | the first press of Left / Right / Jump in a life (`actions` limits them; a key still held when control returns counts) | fires once per life; others chain to it with `fire_with` (a row that starts on the first input, L6 S1 / S4) | none | D2 | chain, start, timed |
| `moving_block` (extended) | `traps/moving_block.gd` | as before, plus `switch_rect` (`switch_require`, default GROUNDED = riding) | **switch**: the running sequence stops where it is and `switch_steps` run for good (the L6 S2 reversal line, U1); `switch_with` turns another block on the same frame. New step keys: `snap` (jump to `to` with no push or carry, for a hidden block that wraps) and `size` (tween the size, top edge and centre fixed) | as before | D2 | block, sequence |
| Stage `air_keeps_platform_speed` | `core/stage/stage.gd` | per stage | `false` = no platform speed in the air, exactly as the reference (U2). Default `true` keeps Level 001–005 unchanged; measured: the default already loses the platform speed within ≈ 2 frames (drift ≈ 3 pt) because of the player's ground deceleration | — | — | physics (per stage) |
| `spring_trap` | `traps/spring_trap.gd` | the first bounce or `approach_rect`, whichever comes first | bounce = `tuning.spring_velocity` (or `launch` / `launch_x`); `steps` move, hide or show the pad and change its launch, each waiting for `on`: now / bounce / approach; `ride` = sits on a MovingBlock; `form_filter` ANY / NORMAL / CHANGED (Body Rule); `look` DOOR = a decoy door that bounces (L10 S4, U9) | solid pad (L1) | D2 | spring, launch, relocate, sequence, fake |
| `teleporter` | `traps/teleporter.gd` | touching the tile; `approach_rect` | Nib dissolves (`Player.teleport_out`), reforms at the exit `travel_time` later (default 0.65 s, U3) with no speed; an exit in the air drops straight down. `exit_follows` = the exit moves with a drifting tile; `steps` move the tile, each waiting for `on`: now / approach / use; `uses_to_fire` (0 = approach or use); `one_shot` hides the tile after its use | none (the tile is not solid) | D2 | teleport, relocate, sequence |
| `body_dome` | `traps/body_dome.gd` | entering the dome (re-arms when Nib leaves it) | after `delay` the body changes steadily over `grow_time` (`Player.set_form` / `set_body_scale`, around the feet, never into a solid). Forms TALL, TINY, THIN, WIDE (×9), WIDE_FLAT, VERY_WIDE (to the walls), NORMAL, or `custom_scale`; `revert_after` > 0 = a timed revert; `fall_k` optional. Death and Restart reset the form. Look: the reference L9 stepped mound in terrain colours, fixed 30 × 18 pt (`SM/Size dome`; a ceiling dome is the exact flip), centred on `dome_rect` with its foot on the floor or ceiling side, never stretched; one look for every form. Batch 02 domes use trigger = the mound (30 × 18) | none | D3 | body, size, timed |
| `puppet_door` | `traps/puppet_door.gd` | always (`start_active`) or once fired (`trigger_rect`, chains) | the exit door copies Left / Right / Jump with the player's speed, jump and gravity (`mirror_x` = an ADDED variant); spikes or a fall break it and kill Nib (cause `door`); Nib enters it like any exit | door body collides with L1 only, never blocks Nib | D3 | exit, controls, puppet |

Rules for the batch 2 pieces:
- **Global physics is never changed.** Body forms and teleports are per-life player state, reset on death and
  Restart; `PlayerTuning` stays as it is (tested).
- **No answer-revealing look.** Every teleport tile and every dome looks the same whatever it does; a decoy
  door looks like a door. A stage that adds a cue (for example before a timed revert) says so on its board.

### Batch 3 engine components (Phase 4.3)

Generic pieces for reference L11–L12 (saw blades, flight), built to the measured L11 behaviour
([research/batch03_l11_measured.md](research/batch03_l11_measured.md)); fixture tests in
`tests/suites/test_31_batch03_components.gd`. Every number is a spec parameter with a placeholder default; the
reference values come from the batch research. No stage uses them before the Design Gate. Full parameter list:
the header of each script.

| id | Script | Trigger | States (Triggered → After) | Collision | Min tier | Tags |
|---|---|---|---|---|---|---|
| `saw_blade` | `traps/saw_blade.gd` (+ `core/traps/saw_disc.gd`) | `trigger_rect` zone (an x line), chains (`fire_with`; after a `first_input` + `chain_delay` = "first move + delay"; `fire_signal = "step_started"` = after one step of another saw), `jump_over` (its leading edge reaches an airborne Nib's centre x; `jump_over_dir`), `turn_end` (decision at a patrol turn: Nib beyond `turn_x`) | base: rest or straight patrol (`patrol_a` / `patrol_b`, starts at `center` with `patrol_dir`, `patrol_speed`, `patrol_pause`), `regrow_from` → `radius` in `regrow_time` after every (re)start, `start_hidden`. On fire the patrol stops on that frame and `steps` run: `hold`, `wait`, `to` (+`speed`/`time`; time 0 = snap), `roll` (±1, `speed`, `until_x`, falls into pits, removed below `despawn_y`), `radius` (+`radius_time`, in parallel; ≤ 0.5 removes it), `rise` (pop-up), `z`, `hide`; each step emits `step_started`. Everything resets on respawn | kill circle (radius − `hazard_inset`); `rideable`: a one-way cap (chord of `ride_arc`°) that carries Nib | D2 | saw, chase, relocate, size, hidden, carry, reactive |
| `control_rule` `flight` | `traps/control_rule.gd` → `Player.set_flight` | per stage (base rule) or `fire_flight` on fire | measured L12 auto-run flapper: each jump PRESS sets vy = `flap_velocity` (−566), `flight_gravity` (2980) and `flight_max_fall` (0 = the normal cap) replace gravity / fall cap; `flight_speed` (194) > 0 = the first jump / flap starts a constant run (`flight_start_dir`, 0 = facing); `flight_air_steer` (off); `flap_max`, `flap_cooldown` (off = unlimited). Off by default | — | D3 | controls |
| `bumper` | `traps/bumper.gd` | Nib's flight auto-run reaches `margin` pt before its face (`rect`, `side`, `v_margin`; `attach_to` a MovingBlock stub: hidden = retracted, no turn) | reverses the run (`Player.turn_around`); first turn = `triggered`, every turn = `bumped(n)`: chain stubs, blocks, doors, spikes with `fire_with` (+ `fire_signal = "bumped"`, `fire_count = n`) | none (the stub / block is terrain or a MovingBlock) | D2 | bumper, controls, chain, harmless |
| Stage `open_sides` | `core/stage/stage.gd` | per stage | no invisible side walls; Nib dies (cause fall) leaving the room through the left or right edge (L12). Default false | — | — | layout |

Phase 4.3 engine options (defaults keep every older stage unchanged): `saw_blade.start_on_control` (patrol and
regrow start when Nib has control, the same moment in every life), `ExitDoor.enter_airborne` /
`moving_exit.door_enter_airborne` (door entered on overlap in the air, L12 flight, L11 S5 ride), bumper `margin` 0 =
on contact. A Restart puts every moved kinematic body home in the physics server at once and ignores the hurtbox's
stale overlaps (no push or second death on the spawn). The validator reports `EXIT_UNREACHABLE` as info
("dynamic: bot-verified") only on a stage with flight or a rideable saw (`TrapBase.dynamic_reach`) and a bot solution.

Batch 03 engine options (2026-12-16, from the video evidence; every default keeps older stages unchanged; tests in
suite 31):
- `saw_blade.turn_once` (false): the chase is decided once per life, at the first left turn with Nib at or past the
  saw (L11 S2, 011-2a). `timer_trigger_rect` / `timer_require` / `timer_delay`: a second trigger that fires the saw
  a fixed time after Nib enters the zone. `kill_band` (1.0 = whole disc): only the middle |dx| ≤ band × r kills, the
  sides are safe (L11 S5 flying saws, 011-5a). Step key `"duck"` (+ `duck_time` 0.05): during a move the saw sinks to
  that radius under an airborne Nib (011-2b). `again_rect` / `again_delay`: softlock guard, the finished saw runs its
  steps again while Nib stays in the rect.
- `control_rule.flight_ground_start` (false) → `Player.set_flight(..., ground_start)`: in flight, the first L / R
  press on the ground starts the auto-run (in `flight_start_dir` or the facing), a ground hold walks, a release never
  stops the run, no wall turn (L12, 012-1 / 012-9).
- Owner decisions 2026-12-17 (defaults off): `saw_blade.cross_chase` (false) + `cross_margin` (4): with `turn_once`,
  the chase is also decided mid-patrol once an airborne Nib is `cross_margin` past the saw's leading edge; the saw
  stops where it is and runs its steps (L11 S2, D13). Step key `"duck_stop"` (s): with `"duck"`, the move ends once
  the saw has been ducked that long (the chaser stops where it sank under Nib; D13).
  `control_rule.flight_press_step` (−1 = off; 0 = no step): with `flight_ground_start`, a ground L / R press gives one
  step of that many pt in the pressed direction, then the run goes on in the stage direction even while held (D16).
  `control_rule.flight_turn_gravity` / `flight_turn_flap` / `flight_turn_max_fall` (0 = off): from the first bumper
  turnaround of a life the flight uses this second regime (L12 §A4, 012·2; D16).
- `moving_block.gravity_accel` (0 = linear) / `gravity_speed`: a `follow_gravity` block speeds up toward its rest and
  a flip slows, stops and reverses it (L13 flip block, U13). `rest_fall` (empty = `rest_bottom`): the deeper rest after
  a fall from the dock.

Batch 03 D12 engine options (2026-12-17, reference L13 replay [research/batch03_l13_replay.md](research/batch03_l13_replay.md);
every default keeps older stages unchanged; tests in suite 31, "D12" block):
- `control_rule.flip_grace_frames` (−1 = the coyote rule) → `Player.flip_grace_frames`: with `flip_in_air` off, a
  gravity flip only from a surface or at most N physics frames after leaving one; presses in flight are ignored
  (L13 §A: honoured 0.03–0.07 s, refused 0.18 s; L013 uses 5 f).
- `moving_block.side_gravity_dir` (0 = off): a Jump press by a gravity-flip Nib standing on the block's underside
  turns his gravity sideways (±1) instead of flipping (`Player.turn_sideways`, `side_dir`): he falls that way at the
  flip gravity / cap at a fixed height, L / R and Jump do nothing, the sprite is turned 90°; a death, respawn or
  Restart turns it off. Kill lines, hazards and airborne doors work as usual (013·3 I4).
- `moving_block.spiked_sides` (false; needs `spiked`): teeth on the left and right faces too (Spikes art turned
  outward, stepped hazard rects): the whole block kills and every lethal face looks lethal (VTC; 013·4, U11).
- `moving_block.spiked_silhouette` (false; needs `spiked`): the reference L13 block look: body and teeth drawn as one
  silhouette in the spike ink, 16 pt stepped teeth (12 pt tall) on the top and under the bottom, straight sides, no
  stone face; with `spiked_sides` the sides kill on contact (a 4 pt strip outside each face) instead of side teeth
  (013·4 owner playtest 2026-12-17).
- `moving_exit.hop_linear` (false): every hop moves the door in a straight line at constant speed (a door that
  rises on a pedestal, 013·3).

Spec helpers (`build_batch01.py`): `saw(name, center, radius, steps=[...], ...)` and
`flight_rule(name, flap_velocity=..., ...)`, `bumper(name, rect, margin=..., ...)`; `fire_flight` takes `"keep"` / `"off"` /
`"on"`. Pillars are plain terrain (they block, never turn). A rising ledge on an x line is a `moving_block` with a
`trigger_rect`.

Engine features that implement library entries without a script of their own:
- **#24 Delayed Trap**: `trigger_delay` on any trap.
- **#25 Chain Reaction**: `fire_with` and `armed_by`.

Library coverage: entries **01, 03, 04, 05, 06, 09, 11, 14, 15, 23, 24, 25**. That is 12 of 32, plus 2 research-driven variants (`shifting_gap`, `nervous_floor`) and the 4 batch 1 foundation pieces above.

### Batch 4 engine components (Phase 4.4)

Reference L16–L20 ([research/](research/), report §6). Tests: suite 32 (`tests/suites/test_32_batch04_components.gd`)
and the trap-look suite 27. Every option is off by default, so Level 001–015 scenes and behaviour are unchanged.

| def_id | What it is | Main parameters | Notes |
|---|---|---|---|
| `ball_body` | Solid disc in the terrain material; Nib stands on it and is carried; it kills (`crush`) when it comes down on him | `mode` STILL / FOLLOW (tracks Nib's x, once fired drops on a still Nib, goes back up) / PISTON (gravity clock: `floor_y`, `apex_y`, `period`, `phase`) / BOUNCE (PISTON + `vx`, `range_x` walls, `peer_group` collisions) / DROP (waits above, falls, then bounces in place) | `start_on_control` keeps the phase the same in every life; `landed_on_floor` signal; `exit_path` + `solid = false` = a door that bounces like a ball (L17 S4); `enter_from` (a hidden follower comes in from above); a rider's jump press counts while the ball rises (`Player.hold_footing`) |
| `push_block` | Terrain piece that Nib pushes (MovingBlock is the other way round) | `push_dir`, `push_speed`, `slide_decel` (low friction), `jump_kick`, `floats`, `fall_slide`, `creep_back` + `creep_delay`, `vanish_after`, `flee` + `flee_gap`, `slot_x` + `slot_offset` | Falls into a pit exactly its width (moves in 0.5 pt steps); `slot_release` (shoved back once, then free), `size_with` + `size_rate` (shrinks away or widens into an island), `sink_speed`; kills only a Nib it lands on from above, never by pushing; signals `settled`, `slotted` |
| `rotating_body` | One terrain box that turns about any `pivot` and may move; carries and crushes; passes through static terrain | `steps` with `omega` / `angle` / `to` / `time` / `speed` / `wait` / `hold` / `within` (a hold that expires) / `until` (a step that ends at a zone) / `solid` / `hide` / `snap`, `loop`, `hold_triggers` | Catches Nib under it = `crush`; with ≤ 16 pt of free room it shoves him aside. `carried(point)` gives a rest point's place now. No cue before the first motion (VTC) |

Options added to existing components:

| Component | Option | Reference |
|---|---|---|
| `saw_blade` | `ride` (sits on a `rotating_body`), `boost_with` / `boost_speed` / `boost_radius`, `vanish_with` / `vanish_count`, `patrol_on_fire` (patrol and growth start when fired), `cog` look | L20 S5, L18 S5, L16 S1, S4 |
| `hidden_spikes` | `ceiling`, `sweep_speed` / `sweep_dir` / `sweep_fill`, `retract_with` + `retract_count`, `up_at_start` (teeth that are out until a button takes them away), `reach` (tooth length of a wall column) | L16 S1, L19 S4 |
| `moving_exit` | `hop_wrap` + `wrap_x` (leaves at one side, comes in at the other), `zones_in_turn`, `zones_any_order` (each button is worth one hop), `pedestal` (a column that moves with the door), signal `hop_started` | L16 S1, S5, L18 S4, L19 S4 |
| `teleporter` | `block_look` (concentric squares), `exit_points` (one exit further at each use) | L16 S1, S3, L18 S5 |
| `moving_block` | `hold_in_turn` (a hold zone counts only once its step waits for it) | L16 S4 |
| `spring_trap` | `stand_slop` (a pad that rises under Nib needs more than 2 pt) | L16 S3 |
| `hidden_platform` | `dot_look` (drawn with the same code as a pickup) | L16 S3 |
| `control_rule` | `fire_run_scale` (× the current run speed) | L16 S5 |
| `BlockVisual` | `bleed_moving` (a turned piece does not bleed past the room) | L20 S1 |

Not needed after a check of the code: saws that grow while they patrol (`regrow_from` / `regrow_time`) and held saw
steps (`hold`) already exist.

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
| 31 | Fake Checkpoint | ✅ | `checkpoint` with `fake = true` (Level 030, parts 1, 3, 4) |
| 32 | Runaway Key | ⏳ | Reuses `MovingExit` anchors with a key pickup; needs a lock door |

### Batch 5 / 6 engine components (Phase 4.5)

Reference L21–L27 ([research/](research/)). Every option is off by default; Level 001–020 scenes are unchanged. Tests: suites 34–37.

| def_id | What it is | Main parameters | Notes |
|---|---|---|---|
| `shells` | A row or volley of bombs / bullets that start out of sight, fly and go off on the first solid or on Nib; the blast kills for 0.2 s and a solid shields him | `origins`, `delays` / `stagger`, `dir`, `speed` / `accel` / `max_speed`, `drift*` (a sideways step in flight), `home_x` / `home_range` (starts over Nib, copies his x), `duds` (land and stay as a solid step; `cage`), `fuse` + `fuse_shells`, `rocket*` (lies down, then flies along the floor), `blast`, `blast_kill`, `shake`, `look` (bomb / bullet), `dirs` (one per shell), `loop_time` + `stop_with` (a steady clock until a signal), `chase_*` (homing: flies `chase_dist`, waits, then straight at Nib through terrain; `chase_hits` = the solids that set it off, `chase_accel` / `boost_with` = faster) | Signals `launched` / `landed` / `burst`. A shell that lands with its middle past an edge also blasts down beside it (R22-5-3). Measured numbers: [batch05_l22_measured.md](research/batch05_l22_measured.md), [batch05_l23_measured.md](research/batch05_l23_measured.md) |
| `launch_pad` | Thin plates that throw Nib up when his feet touch them from any side; a second plate met on the way up starts the throw again. `spring_trap` stays the solid pad that only works from its top | `pads`, `width`, `launch`, `stem`, `bases` (hanging pads; the base's outer end is a place to stand), `jump_cancels`, `single_use` | Signal `bounced(trap, i)`. Reference L23 S4 / S5 |
| `control_rule` (options) | The automatic jump of reference L24: Nib jumps by himself on a clock, the Jump button is dead | `auto_jump` (period), `auto_rises` (heights in pt), `auto_step_with` (each trap: next height), `auto_stop_with`, `auto_grow_with` + `auto_grow` (height curve over time), `cell_hop` (Level 021 only) | A tick in the air is lost. Measured: [batch05_l24_measured.md](research/batch05_l24_measured.md) |
| `control_rule` (options) | A bump under a low ceiling takes the speed out of the fall: one jump, one floor (owner, 2026-12-21) | `bump_run_scale` (1.0 = off): from the bump of the head until the landing Nib steers at this share of the run speed | L24 S5 |
| `sliding_hazard.remove_with`, `hidden_platform.carry` | A signal that takes a running row away for the life; a line that slides under Nib without taking him along | – | Reference L24 S3 / S4 |
| `spike_runner` | One floor spike, seen from the start, that travels: along the floor, then lying down as an arrow through a corridor and up a ladder; tooth and hazard turn together | `start`, `trigger_rect`, `steps` (`hold` a zone, `wait`, `to` + `speed` / `time`, `angle`), `hold_triggers` | Reference L25 S2. Signal `step_started` |
| `shifting_gap.follow` | The pit is exactly under Nib in every frame, without lag or limit: the room's floor, no trigger | `follow` | Reference L25 S3: the only pit that follows Nib; every other gap keeps its fixed end place |
| `hidden_platform` (options) | `fake`: a dashed line that is only drawn; `linear`: it leaves at a constant speed; `behind`: it slides out of a ledge; action APPEAR: it is not there until it fires, `stay_time` later it is gone again | – | Reference L25 S1, S3, S5 |
| `spike_runner` (groups) | A group of teeth that hides in its floor, comes out, moves and hides again | `count`, `start_hidden`, `behind_terrain`, step `out` | Reference L26 S2. Suite 36 |
| `stage.view_flipped` | The room is built and played as usual and only shown upside down; HUD and buttons stay | – | Reference L26: gravity points up and the movement is the ordinary one mirrored |
| `beat` | The level's clock: a tick 1.28 s after Nib has control, then every 1.20 s; it restarts with every life and nothing he does moves it. The things in the room tremble with each tick (a sign of the game: Screen Shake and Reduced Motion do not turn it off), never before it except in 027·4 (`shake_windows`, as the reference; owner 2026-12-21) | `first`, `period`, `shake`, `shake_time`, `shake_delay` | Signal `tick(beat, n)`; any trap can follow it (`fire_signal = "tick"`). Follows the Screen Shake and Reduced Motion settings. Reference L27, suite 37 |
| `beat_spikes` | A `hidden_spikes` row that goes up and down with a clock | `beat`, `phase` (0 = up at the start), `gap`, `from_with` + `from_rises` (joins later), `until_with` (never again), `until_gone` (its floor opens) | Reference L27 S1, S4 |
| `beat_block` | A cell of floor that slides under its neighbour at one tick and back at the next; it does not carry Nib with `carry_x = false` | `beat`, `beat_to`, `beat_time`, `phase`, `from_with` | Reference L27 S3 |
| `control_rule` (beat) | A tick changes the controls, at once, for a held button and in the air | `beat_with`, `beat_reverse` (Left / Right swap), `beat_speeds` and `beat_stops` (run speed and stopping time after odd / even ticks) | Reference L27 S2, S5 |
| `saw_blade` step `by`, `teleporter.uses_max` | A move relative to where the saw is; a square that stops working after n uses | – | Reference L26 S3, S5 |
| `control_rule` (thrust) | The jet pack of reference L28: Nib is pushed up while Jump is held and falls when it is let go; dark flakes under him show it | `thrust` (acceleration, 0 = off), `thrust_rise` (top speed), `thrust_glide` (sideways stop), `fire_slow` (share of his speed for the rest of the life), `fire_shake` | Measured: [batch06_l28_measured.md](research/batch06_l28_measured.md). Suite 38 |
| any trap: `rides_on` | The whole trap, zone included, goes along with a `moving_block` (buttons and teeth on the column of 028·2) | `rides_on` = path of the block | The validator skips the zones of such traps: they move |
| `moving_block` step `center` | A size change keeps the middle of the block | `center` | Reference L28 S2 |
| `spike_runner` (called off) | Whatever the spike is doing, it drops it where it is and runs other steps instead, for the rest of the life | `cut_with` (another trap), `cut_delay`, `cut_steps` | Reference L29 S1: three spikes turn together. Suite 39 |
| `spike_runner` (by the clock) | A group that comes again and again by one clock, lap after lap, whatever he does | `cycle`, step keys `at` (seconds after the firing or the cut, plus the laps) and `quiet` | Reference L34 S3 (Batch 08). Suite 44 |
| `hidden_platform` reveal ON_HEAD (3) | An invisible solid cell that shows itself when his head hits it from below; with action APPEAR it is not there before it fires | `reveal`, `action` | Reference L29 S3. Suite 39 |
| `moving_block` step `tremble` | The room trembles by that many pt while the step moves, never before it | `tremble` | Reference L29 S2 |
| `spike_wall` | A column as high as the room with teeth on both sides: stands still until it fires, then moves at one speed over everything and turns round every time one of its traps gives the sign | `center_x`, `speed`, `dir`, `trigger_rect`, `turn_with` (teleporters), `turn_signal`, `half_body` | Reference L29 S5. Suite 39 |
| `stage.room_top` | A room taller than the screen: it goes on above y = 0 up to `room_top` (negative); the camera follows Nib and stops at both ends | `room_top` (0 = one screen) | Reference L28 S5. Needs `view_rect` |
| `checkpoint` | A place where the next life starts, for a stage longer than one screen: a small flag that goes up when Nib reaches it. Other traps can follow it (`fire_with`, `armed_by`); after every later death it fires again at once, so the second half starts from its own beginning. The pause menu's Restart forgets it; it is never saved. `fake`: a flag that goes up in the same way and keeps nothing (its followers still fire) A stage may have several: the last one reached counts. `part_left`: a new part of a long room begins there; the screen glides to it and shows nothing of the old part, the HUD lights the next mark | `trigger_rect`, `feet`, `fake`, `part_left` | Our own (Level 030). Suite 40 |
| `moving_exit` (runs away) | A door that looks like every other and is never the exit: it hops from stop to stop and is gone after the last one | `runs_away` | Our own (Level 030, parts 1–4). Suite 40 |
| `beat` (waits) | The clock of a later part stands still until a trap fires | `start_with` | Our own (Level 030, part 5). Suite 40 |
| `hidden_spikes` (harmless) | Teeth that look like all the others and do nothing: he can walk through them | `harmless` (with `up_at_start`) | Our own (Level 030, parts 1 and 2). Suite 40 |
| `stage.room_width` | A room wider than the screen: the camera follows Nib sideways and stops at both ends | `room_width` (0 = one screen) | Our own (Level 030). Cards: one per part of 1296 pt (spec `views.parts`) |
| `control_rule` (thrust on a sign) | The jet pack is given or taken away while he plays | `fire_thrust` (−1 = unchanged, 0 = off, 1 = on) | Our own (Level 030, parts 4 and 5) |
| `beat` (quicker) | The clock changes its period when another trap fires | `quick_with`, `quick_period`; bot command `tick +N` = the N-th tick after that | Our own (Level 030, part 5) |
| `ball_ring` | Spiked balls on a circle nobody sees; the motion is one formula, the same in every life. One step of Nib (or another trap, or the clock) changes a number in it: radius, speed, way round, centre; or the balls let go and fall, lie, roll, or slide down a slanted roof | `center`, `radius`, `slots`, `spin`, `changes` (`zone` / `with` / `after`, `needs`, `wait`; `spin`, `turn`, `balls`, `radius`, `center`, `fall`, `roll`), `floors`, `slope` | Reference L31 S1–S4. `carries` = a `moving_exit` that rides on the circle. Signal `change_started`. After a death what has begun goes on, nothing new begins. Suite 41. Batch 09 (L38, part B), off by default: `saws` (the look of the ordinary saws), `harmless_balls` (do nothing and do not turn on themselves), `own_spin` (the deadly ones do), `ghosts` with `ghost_radius` / `ghost_distance` (not drawn, kill; the one that has killed him is seen until the next life's first change). Suite 49 |
| `orbit_ring` | Nib without a floor: his first press binds him to a ring, he circles round it at one speed, Left / Right slide the ring, Jump does nothing | `center`, `radius`, `spin`, `slide_speed`, `turn_lines` (the circling turns round, each once per life) | Reference L31 S5. Counts as control changes in the difficulty estimate. Suite 41 |
| `rotating_body` (options) | A box that rests at an angle, or slides out of a wall | `tilt`, `behind_terrain` | Reference L31 S4, the slanted roof. Suite 41 |
| `fake_exit` (options) | A false door that kills him who goes in (its edge does nothing) and stays as it is; or one that is not there at first and comes up out of the floor on a sign | `kills`, `rise_with`, `rise_delay`, `rise_time` | Reference L32 S1. Signal `risen`. Suite 42 |
| `moving_block.switch_signal` | A block that is switched by the n-th emission of any signal of another trap: the pillars that wear away and that a button brings back to half | `switch_with`, `switch_signal`, `switch_signal_count` | Reference L32 S5. A ferry or pillar that wears away is a step with `size` (its middle and top stay). Suite 42 |
| `saw_blade` (options) | A saw that looks like every other and does nothing; or one that takes him along in front of it and lets go when it backs off | `harmless`, `push_at` | Reference L33 S5. Suite 43 (s5) |
| `moving_exit.hop_after` | A door that makes its next hop by itself, so many seconds after the last one | `hop_after` (one value per hop) | Our own (033·5): the door that stops a step short of him. Suite 43 (s5) |
| `moving_exit.hop_vanish` | A door that shrinks away where it stands and grows again at its next anchor, without travelling; nobody gets in before it stands there in full | `hop_vanish`: per hop `Vector3(out, gap, in)` in seconds (`hop_times`, arcs and wrap do not count for that hop) | Reference L37 S5 (037·5: 0.2, 0.2, 0.2). Suite 48 (s5) |
| `first_input.kills` | A button that is forbidden: pressing it kills at once, being moved the same way does nothing | `kills`, `actions`, `free_presses` (so many presses are free), `start_with` / `stop_with` (with `start_signal`, `start_count`, `stop_signal`, `stop_count`: a switch changes what is forbidden), `grace` (a button already held is spared so long) | Reference L33 S1, S2, S4, S5. Suite 43 (one_way, s4) |
| `hollow_ground` | Ground of which only the outline is solid: Jump sinks him through its top into it, and again through its lower edge. Needs a `control_rule` with `jump_mode` REMAP | `slabs`, `through` (blocks that let him through as well). A slab that reaches the bottom of the picture has no lower edge. Signal `sunk` | Reference L33 S3. Suite 43 (one_way, s3) |
| `spike_runner` (called off by another signal) | As above, but at a signal of `cut_with` other than its trigger: teeth that come back once he has stood on a block (`switched` of a MovingBlock) | `cut_signal` (default `triggered`), with `cut_with`, `cut_delay`, `cut_steps` | Level 035·5 A2. Suite 45 (s5) |
| `spike_runner.loop_from` | Teeth that walk to and fro for ever | `loop_from` (the step it goes on with after the last) | 033·3. Suite 43 (s3) |
| `hidden_platform.appear_with` | A plank that is not there until another trap fires, then acts as usual | `appear_with` | Reference L33 S4, the ladder. Suite 43 (s4) |
| `moving_block` (`loop_until`, `push_gap`) | A block on a loop whose clock ends with its lap once another trap has triggered (035·2: from then on others go the other way); and a push that leaves a little space, so that he falls at the end of a floor instead of hanging on its edge | `loop_until`, `push_gap` (default 0.1) | Reference L35 S2. Suite 45 (s2) |
| `moving_block.pace_with` | A block that switches set to another speed while it moves (the ceiling of 035·4); the last switch counts | `pace_with`, `pace_speeds` (pt/s, one per switch), `pace_signal`, `pace_count` (default: the switch's press) | Reference L35 S4. Suite 45 (s4) |
| `moving_block` step `by` | A step that goes so far from wherever the block is when it begins, instead of to a fixed place (`to`): the tail of a plank that is stopped on its way and falls there | `steps`: `{"by": Vector2, "speed": …}` | Our own (036·1). Suite 46 (s1) |
| `moving_block.carrier` | Solid blocks that travel with another block and still run their own steps, carry and push: a plank that loses its tiles one by one. Steps are relative to the carrier | `carrier`; step keys `leave` (it no longer goes along), `quiver` (s of visible tremble before the move, also where tells are off: only for a stage whose question is which warning is real) | Reference L36 S3. Suite 46 (s3) |
| `moving_block`: `solid_inset` | The solid box is that much narrower than the picture at the left and at the right: nobody stands on the rim of a toothed pillar beside its teeth | `solid_inset` (pt, default 0 = off) | Level 036·5. Suite 46 (s5) |
| `first_input.fresh_only` | A button still held from the life before does not count until it is let go and pressed again | `fresh_only` | 033·5. Suite 43 (s5) |
| `cursed_ground` | Bare ground that kills on touch of the feet, while the thorns beside it (`hidden_spikes`, `harmless`) carry him; not drawn. `late`: safe until it fires, then the thorns on it go in and it kills `warn` s later | `strips`, `trigger_rect`, `late`, `warn`; signal `turning` | Reference L34 S1. Suite 44 |
| `bouncing_ball` | A lethal ball under gravity that bounces on slopes, floors and walls without losing anything, the same way in every life; or rolls down them; or flies straight on | `start`, `velocity`, `radius`, `gravity` (480; 0 = straight on), `max_speed` per axis (360), `bounce` (1 = mirror, 0 = rolls), `surface` (points of the line it bounces on; may run on outside the picture), `trigger_rect` | Reference L37 S1. Balls do not touch each other. The look is the cog of every lethal ball. Suite 48 (s1) |
| `hidden_spikes.overhang` | A row of thorns that bites a little past both ends of its shelf, so that he cannot stand unhurt on the outermost edge; the picture is unchanged | `overhang` (pt) | Our own (034·2). Suite 44 (s2) |
| `moving_block.polys` | A block whose shape is one or several convex polygons that move as one body: a hill, half a mountain, a zigzag ceiling. It is painted as one mass with the ground, at rest and on its way. He walks on it, is carried, lifted by a rising face (x unchanged; `carry_x` false: a hill that slides by takes him only up and down) and crushed by slanted faces | `polys` (instead of `block_rect`; `trigger_rect` as usual); step key `polys` = the same number of polygons and points elsewhere, with `time` or `speed` (of the fastest point). Not together with `size`, `pop_in`, `spiked`, `follow_gravity`, `solid_inset`, `behind_terrain`. A ceiling must reach further above the room than it drops | Reference L37 S2-S5. Suite 47 (moving_slopes) |
| `hidden_spikes.slant` | A row of teeth along a slanted face, square to it, as many as fit, centred; with `ceiling` it hangs from the face | `slant`: [from, to] left to right, `ceiling`, `rides_on` = `Path("../Roof")` | Reference L37 S3. Suite 47 (moving_slopes) |
| `control_rule` (pull) | Gravity itself turns over by the level's clock: from every odd tick of a `beat` to the next even one Nib is pulled up, weakly and without a speed limit, also off the floor; under a ceiling he hangs and walks at his usual speed. Jump does nothing meanwhile. A turn stops a fall, a jump that is under way keeps its speed. Nothing shows it beforehand; the picture trembles with the turn | `beat_with`, `beat_pull` (pt/s²; reference 210–275), `beat_pull_air` (share of his run speed in the air after a turn). With an open top set `Stage.kill_top_y` | Reference L39. Code: `Player.set_pull`. Suite 50 |
| `echo_nib` | One more Nib on the same buttons (`traps/echo_nib.gd`), any number per stage. One dies = all die (the others stop at once, burst 0.25 s later one after the other); one in the door is enough. Not solid for one another; every zone, tooth, saw and block takes each of them for a Nib. Camera, clocks and most control rules mean the first one | `feet`, `mirror` (Left and Right swapped against the first), `run_speed`, `jump_velocity`, `max_fall`, `gravity`, `stop_time` (0 = as the first). Bot: `who NAME` makes `to` / `grounded` look at that one, `who 0` at the first again | Reference L40. Suite 51 |
| `moving_block.in_front` | A wall that is only painted, drawn over the Nibs who stand in it (with `solid` = false). A block that is not solid is so from its first frame | `in_front` | Reference L40 S1–S3. Suite 51 |
| `control_rule` (runner) | Nib runs by himself and one button is left. He stands until the first button of a life; from then on Left and Right do nothing. Jump jumps (`jump`; with `gravity_flip` it turns gravity over), turns him round (`turn`), or puts him on the other side of the slab he runs on, in 8 frames (`swap`) | `runner`, `runner_start` (±1), `runner_spot` (he runs on the spot, the world comes to him; what shoves him leaves him there), `runner_ends` (he turns round there), `runner_slab` (its top and underside), `runner_hop` (a first Jump is only a hop) | Reference L41. Signal `Player.runner_turned`. Suite 52 |
| `lap_line` | An invisible line that fires when he runs over it on a certain run of his life; harmless. Fired by a chain it is a relay | `line` (x), `dir` (±1, 0 = either way), `lap` (his turns so far, −1 = any) | Reference L41 S3–S5. Suite 52 |
| `claw_wall` | Claws that wave at one side of the room and kill who is shoved into them; fired, they come nearer once | `rect` (what kills), `dir`, `tips` (so much further the picture reaches), `count`, `step_in`, `step_time` | Reference L41 S1, S2. Suite 52 |
| `saw_blade` (`claws`, `idle_spin`) | A wheel of claws instead of a saw; and one that turns while it stands | `claws`, `idle_spin` (rad/s) | Reference L41 S2, S5. Suite 52 |
| `moving_exit.hop_flip` | A door that turns over on its way and hangs upside down from an underside; only who hangs there too can go in | `hop_flip` (per hop), `turned` (from the start) | Reference L41 S2; changing sides (041·4) is ours. Suite 52 |
| `launch_pad` (`rise_with`, `sink_with`) | Boards that are there only from one trap to the next | `rise_with`, `sink_with` | Reference L41 S5. Suite 52 |
| `walker` | A small block with two eyes that walks through the room (`traps/walker.gd`). He can stand on it, push it, be carried or be held up by it; it can walk against him, press other things' buttons, copy his jumps, grow. Harmless unless `kills`. It stands with its eyes shut until it fires, walks off edges and falls, and may come from outside the room or leave it | `rect`, `dir`, `speed`, `awake`, `turns` (to and fro between walls), `carry`, `push_along` / `push_against` / `shove` (what happens when they meet), `pace_with` + `pace_speeds` + `pace_push` (another speed from another trap on; negative = it turns round, 0 = it stands), `pace_hop`, `size_with` + `sizes` + `grow_time`, `presses` (fires those traps by walking into their `trigger_rect`), `copies` + `copy_until`, `hollow` (he falls through it), `kills` | Reference L42. Signals `arrived`, `fell`, `landed`. Suite 53 |
| `lap_line.band` | The line only counts while his feet are between two heights (rooms with several floors) | `band`: (y from, y to) | Reference L42 S1. Suite 53 |
| `hidden_platform.back_with` | A step that has slid out goes back when that trap fires | `back_with` | Reference L42 S4. Suite 53 |
| `body_dome` without a dome | `dome_rect` of size 0: nothing to be seen or entered, he grows because another trap fires it | `dome_rect`, `fire_with` | Reference L42 S4. Suite 53 |

Looks (no gameplay): `moving_block.cannon` ±1 = the cannon of reference L23, facing right / left (with `solid = false`); `hidden_platform.line_look` = drawn exactly like a real dashed one-way line (suite 35 compares the two).

## Placement rules

1. **Tier gate.** Do not use a trap below its `min_tier` (validator rule `TRAP_TIER`).
2. **One new behaviour per screen** in D1–D3 (research §3.4).
3. **Fixed end states.** Relocating traps (`sliding_hazard`, `shifting_gap`, `moving_exit`) move to fixed targets and never track the player.
4. **Readable tells.** A `disappearing_platform` blinks for at least 0.2 s. A `collapse_wave` must be slower than run speed (validator rule `WAVE_SPEED`).
5. **Timing windows.** The intended solution must leave a window of at least 6 frames at 60 fps (bot check, [GAMEPLAY_VALIDATION_GUIDE.md](GAMEPLAY_VALIDATION_GUIDE.md)).
