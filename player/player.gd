class_name Player
extends CharacterBody2D
## Nib — CharacterBody2D controller. Origin = feet (bottom-centre). All constants in PlayerTuning.
## Input is read from InputMap actions only, so keyboard, gamepad, touch buttons and the test bot
## all go through exactly the same code path.

signal died(cause: StringName)
signal control_returned
signal entered_door
signal jumped
signal landed
signal jump_remapped        ## Jump pressed while a ControlRule remaps it (no jump happens).
signal move_remapped(dir: int)   ## Batch 05: Left (−1) / Right (+1) pressed while a ControlRule remaps them (no walk).
signal controls_changed     ## A ControlRule changed reverse_x / jump_mode / jump_scale.
signal flapped              ## Flight mode: a jump press in the air gave a flap.
signal gravity_flipped(sign: int)   ## Gravity-flip mode: a jump press flipped gravity (sign −1 = up).

enum State { ACTIVE, DEAD, RESPAWNING, DOOR, FROZEN }
enum JumpMode { NORMAL, DISABLED, REMAP }

const SHEET := preload("res://art/sprites/player_sheet.png")
const FRAMES := ["idle1", "idle2", "run1", "run2", "jump", "fall", "land", "flash", "spawn1", "spawn2", "victory", "door", "surprise"]
const CELL := Vector2i(12, 16)
const FEET := Vector2(6, 14)          ## Feet point inside a sheet cell (art px).
const ART_SCALE := 3.0
const RESPAWN_FRAME_TIME := 0.06
const NO_PRESS := 1 << 20

@export var tuning: PlayerTuning = preload("res://player/player_tuning.tres")
@export var kill_y: float = 420.0

var state: State = State.ACTIVE
var facing := 1
var input_enabled := true
var sprite: AnimatedSprite2D
var hurtbox: Area2D
var shape: CollisionShape2D
var hurt_shape: CollisionShape2D
var _coyote := 0.0
var _buffer := 0.0
var _air_frames := 0          ## Physics frames since leaving the floor (frame-exact coyote).
var _press_age := NO_PRESS    ## Physics frames since the last unused jump press (frame-exact buffer).
var _jumping := false
var _cut_done := false
var _was_on_floor := true
var _held_frame := -10         ## Physics frame of the last hold_footing().
var _land_timer := 0.0
var _anim_lock := ""          ## Forced animation (surprise / victory) until it ends.
var _anim_lock_t := 0.0
var _seq := 0                 ## Invalidates async sequences (respawn / door) on reset.
var _anim_tween: Tween        ## The one running sequence tween (respawn / door); killed on reset.
var _fall_peak_y := 0.0
var last_jump_frame := -1000  ## Physics frame of the last player jump (jump-reactive traps).
var last_jump_press_frame := -1000  ## Frame of the last jump *press*, also when disabled/remapped.
var last_land_frame := -1000  ## R3: physics frame Nib last landed (airborne → on floor; landing traps).
## Per-stage control modifiers, set only by a ControlRule (traps/control_rule.gd). Defaults are
## neutral; PlayerTuning (global physics) is never changed.
var reverse_x := false
var x_lock_frames := 0        ## W01-002: frames left in which held input cannot change velocity.x.
var jump_mode: JumpMode = JumpMode.NORMAL
var jump_scale := 1.0
## Batch 05 (reference L21 S5, docs/research/batch05_l21_measured.md R21-5-1): what Left / Right do, set only by a
## ControlRule (move_mode). NORMAL = walk (default, every older stage); DISABLED = Nib never walks; REMAP = Nib never
## walks and each PRESS (not a hold) of Left / Right emits move_remapped(dir) (−1 / +1, after reverse_x) instead.
var move_mode: JumpMode = JumpMode.NORMAL
## Phase 4.2 Body Rule (traps/body_dome.gd): per-stage body form. Defaults are neutral, so the
## global PlayerTuning (P-S2) is unchanged; a death, respawn or Restart puts the form back to normal.
var body_scale := Vector2.ONE   ## Collider, hurtbox and sprite scale around the feet.
var form_run := 1.0             ## × run_speed
var form_jump := 1.0            ## × jump_velocity
var form_gravity := 1.0         ## × gravity
var form_fall := 1.0            ## × max_fall_speed (slow fall < 1)
var form_changes := 0           ## Number of form changes this life (tests, validators).
## Batch 03 flight mode (ControlRule.flight; reference L12, docs/research/batch03_l12_measured.md §A).
## Off by default, so the global PlayerTuning (P-S2) and every stage without the rule are unchanged. While on:
##   each jump PRESS with no ground / coyote jump available is a flap: it SETS vy = flap_velocity (holding
##   does nothing more; not cut by releasing; it counts as a jump press for JUMP zones);
##   flight_gravity > 0 replaces the gravity and flight_max_fall > 0 the max fall speed (ground and air);
##   flight_speed > 0 = auto-run: the first flap starts a constant run at that speed in the facing
##   direction (flight_dir); before it Nib walks normally. flight_air_steer: L / R in the air turn the
##   run (default off: no air steering); on the ground L / R always steer it. A Bumper (traps/bumper.gd)
##   reverses it (turn_around);
##   flap_max > 0 caps the flaps per airtime (a landing gives them back), flap_cooldown is the least
##   time between two flaps (both off by default: unlimited, no cooldown, as measured).
##   flight_ground_start (default off = the behaviour above): the first L / R press on the ground also
##   starts the auto-run, in the start direction (flight_start, else the facing before that press), not
##   in the pressed one; while L / R is held on the ground Nib moves that way at flight_speed, and on the
##   release the run goes on in flight_dir (a release never stops it; a ground hold never turns the run).
##   Reference L12 012-1 / 012-9 (docs/research/batch03_unknowns_l11_l12.md). A long hold into a wall is
##   unmeasured (phone step N2): Nib just walks into it (no stop / turn rule).
##   Before the run has started (flight_dir 0) L / R never walk Nib or turn him in this mode: only a press on
##   the ground counts, and it starts the run (owner playtest 2026-12-17, 012·1: a held L at the respawn walked
##   him left in the first, still airborne frame, so the run then started left from that facing). With a
##   forced start direction Nib stands facing it.
var flight := false
var flap_velocity := -566.0
var flight_gravity := 0.0
var flight_max_fall := 0.0
var flight_speed := 0.0
var flight_air_steer := false
var flap_max := 0
var flap_cooldown := 0.0
var flight_dir := 0             ## Auto-run direction (0 = not started this life).
var flight_start := 0           ## Direction the first flap starts the run in (0 = Nib's facing).
var flight_ground_start := false   ## A ground L / R press starts the run; a ground hold is temporary.
## Phase 4.3 D16 (reference L12 phone check 2026-12-17, docs/research/batch03_l12_phonecheck.md), set by
## set_flight_extra (ControlRule); all off by default, so every existing flight stage is unchanged:
##   flight_press_step ≥ 0: a ground L / R press gives one step of this many pt in the pressed direction (at
##     flight_speed), then the auto-run goes on in flight_dir while the button is still held (no "move while
##     held"; −1 = off: the flight_ground_start hold-walk above). With flight_ground_start the first ground
##     press still starts the run in the start direction.
##   flight_turn_gravity / flight_turn_flap / flight_turn_max_fall > 0: the second flight regime: from the first
##     bumper turn of a life (turn_around) they replace flight_gravity / flap_velocity / flight_max_fall until
##     the life ends (reference §A4: g ≈ 2350, flap ≈ −494, falls capped at 7 cap px per frame ≈ 600 pt/s).
var flight_press_step := -1.0
var flight_turn_gravity := 0.0
var flight_turn_flap := 0.0
var flight_turn_max_fall := 0.0
var flight_regime2 := false        ## The second regime is on (after the first bumper turn of this life).
var _press_axis := 0               ## flight_press_step: the ground L / R direction held last frame.
var _step_left := 0.0              ## flight_press_step: pt of the step still to walk.
var _step_dir := 0
var turnarounds := 0            ## Bumper turnarounds this life.
var flaps_used := 0             ## Flaps since the last landing.
var flap_count := 0             ## Flaps this life (tests).
var last_flap_frame := -1000
var _flap_cd := 0.0
## Phase 4.3 Stage.open_sides: x bounds (feet) outside which Nib dies (cause fall). ZERO = off.
var kill_x := Vector2.ZERO
## Phase 4.3 Stage.wrap_room (reference L15, docs/research/batch03_l15_measured.md §B): leaving this rect through
## a side brings Nib in on the other side, through the bottom (or top) in at the other end, speed kept. No area = off.
var wrap_rect := Rect2()
signal wrapped(axis: int, dir: int)     ## axis 0 = x, 1 = y; dir = the edge he left through (+1 right / bottom).
var wrap_count := 0
## Phase 4.3 per-stage physics (ControlRule phys_*; reference L14 §B): absolute overrides of the P-S2 values,
## 0 = the tuning's own value. The global PlayerTuning is never changed.
var rule_run_speed := 0.0
var rule_gravity := 0.0
var rule_max_fall := 0.0
var rule_jump_velocity := 0.0
var rule_stop_time := 0.0          ## Batch 06: replaces tuning.decel_time (s) when > 0 (set_stop_time).
## Phase 4.3 (ControlRule phys_auto_run; reference L14 S1, docs/research/batch03_l14_measured.md §B): once L or R
## has been pressed in a life, Nib keeps running that way at the full run speed with no button held, in the air too;
## a wall stops him but does not turn him; only the other button turns him. A life starts standing. Off by default.
var rule_auto_run := false
## Batch 05 (ControlRule.bump_run_scale; 024·5, owner 2026-12-21: "holding a direction while falling he flies two floors far"): after his head
## has hit a ceiling Nib steers at this share of the run speed until he lands. 1 = off, the default.
var rule_bump_run := 1.0
var head_bumped := false
## Batch 05 automatic jump (ControlRule.auto_jump; reference L24, docs/research/batch05_l24_measured.md). Off by default.
##   auto_period  > 0: a clock that starts with the life ticks every auto_period s; at a tick Nib jumps if he stands (a tick in the
##                air is lost, the clock does not shift). 0.1 = he bounces on every landing, 1.25 = a jump now and then.
##   auto_rise    height of that jump (pt); never cut by the button. 0 = no jump: he walks.
var auto_period := 0.0
var auto_rise := 0.0
var auto_count := 0             ## Automatic jumps this life (tests).
var _auto_clock := 0            ## Physics frames since the life started.
## Batch 05 cell movement (ControlRule.cell_hop; reference L21, docs/research/batch05_l21_measured.md "Nib movement in
## L21", owner's decision 2026-12-20: Level 021 only). Off by default, so P-S2 and every other level are unchanged.
## While on, a Jump press on the ground does not jump:
##   a one-way step exactly one cell (CELL_H) above the feet, with free space up to it → a straight rise onto it at HOP_SPEED
##     (≈ 0.18 s), no sideways motion and no overshoot; holding or releasing Jump changes nothing;
##   no such step → a BUMP_H bump on the spot (≈ 0.17 s).
## Walking speed is the rule's phys_run_speed; falling is P-S2. Nib stays upright (no run or jump pose), as measured.
const CELL_H := 48.0
const HOP_SPEED := 270.0
const BUMP_H := 4.0
const BUMP_FRAMES := 10
var cell_hop := false
var hop_count := 0              ## Cell hops this life (tests).
var bump_count := 0             ## Bumps this life (tests).
var _hop_left := 0.0            ## pt still to rise (0 = not hopping).
var _hop_y := INF               ## Where the hop left Nib last frame: anything else has moved him, so the hop ends.
var _bump_f := 0                ## Frames of the bump left.
var _auto_dir := 0
## Batch 06 thrust (ControlRule.thrust; reference L28, docs/research/batch06_l28_measured.md "Movement of the level"): the Jump button is a
## jet pack. Off by default, so P-S2 and every other level are unchanged. While on there is no jump at all:
##   Jump held      thrust_accel (pt/s²) upwards, from the floor too, up to thrust_rise (pt/s); a ceiling stops him and he slides along it;
##   Jump released  the rule's own gravity and fall cap (phys_gravity, phys_max_fall);
##   thrust_glide   seconds a full run needs to stop once Left / Right is let go in the AIR (on the floor he stops as always).
## rule_slow (ControlRule.fire_slow, L28 S4 button 3): every speed and acceleration of Nib × this, 1 = off.
var thrust_accel := 0.0
var thrust_rise := 0.0
var thrust_glide := 0.0
var thrusting := false          ## Jump pushes him up in this frame.
var rule_slow := 1.0
var _puffs: ThrustPuffs
## Batch 10 the pull (ControlRule.beat_pull; reference L39, docs/research/batch10_l39_measured.md): gravity itself turns over, by the level's
## clock and not by Nib. Off by default, so P-S2 and every other level are unchanged. While pull_accel > 0:
##   he is pulled up at that many pt/s², from the floor too and without a speed limit, until something is over his head; there he hangs and
##   walks along at his usual speed. He stays upright, Jump does nothing;
##   the turn takes the speed out of a fall, but a jump under way keeps its speed and goes on up with it (L39 S3);
##   the turn back takes the speed out of the rise and he drops as always.
## pull_air: share of his run speed in the air from the first turn until he stands or hangs again.
const PULL_TOUCH := 20.0        ## pt/s he presses against what he hangs from: enough to feel it in every frame.
var pull_accel := 0.0
var pull_air := 1.0
var pull_count := 0             ## Turns this life, both ways (tests).
var _pull_drift := false        ## In the air since a turn.
signal pull_turned(up: bool)
## Batch 13 rising (ControlRule.phys_rise / fire_rise; reference L43 S5): he is so light that he goes up instead of down. Off by default, so P-S2
## and every other level are unchanged. It is the pull above with three differences:
##   rise_accel      > 0 = on: pt/s² upwards
##   rise_max        > 0: his top speed on the way up, pt/s (the pull has none)
##   rise_holds      true: standing he stays and walks as always, until he leaves the ground: by Jump (which only lets go, it is no jump) or over
##                   an edge. false: he is lifted off the floor at once
## The turn does not touch his speed: a sinking Nib slows down first and then goes up, and the other way round.
var rise_accel := 0.0
var rise_max := 0.0
var rise_holds := true
var _rise_stood := false        ## He has stood since the life or the turn began.
## Batch 11 the runner (ControlRule.runner; reference L41, docs/research/batch11_l41_measured.md): Nib runs by himself and the player has one
## button left. Off ("") by default, so P-S2 and every other level are unchanged. While on he stands, looking along runner_start, until the
## first button of a life; from then on Left and Right do nothing.
##   runner          what Jump does while he runs: "jump" = jumps as always (or the gravity flip, with gravity_flip), "turn" = he turns
##                   round on the spot, no jump, "swap" = he goes over to the other side of the slab he runs on, in SWAP_FRAMES
##   runner_start    the way he sets off (±1)
##   runner_spot     he runs on the spot: the world comes to him. What shoves him away leaves him where it let go
##   runner_ends     (left, right) he turns round by himself there. ZERO = he does not: at a wall he runs on the spot
##   runner_slab     "swap": (top, underside) of the slab, stage y
##   runner_hop      > 0: a first button that is Jump is only a hop of that many pt (L41 S2), no turn of gravity
## The first button may be Jump too, except with "swap" (measured). A press during a swap counts right after it.
const SWAP_FRAMES := 8
var runner := &""
var runner_start := 1
var runner_spot := false
var runner_ends := Vector2.ZERO
var runner_slab := Vector2.ZERO
var runner_hop := 0.0
var runner_dir := 0             ## The way he runs (0 = he still stands).
var runner_turns := 0           ## Turns at an end this life (the number of his run, 0 = the first).
var swap_count := 0             ## Changes of side this life (tests).
var _swap_f := 0
var _swap_next := false
var runner_hop_done := false    ## The first button of the life is behind him.
signal runner_turned(turns: int)
## Phase 4.3 Stage.kill_top_y (open top): Nib dies (cause fall) once his whole body is above this y. -INF = off.
var kill_top_y := -INF
## Batch 03 gravity-flip mode (ControlRule.gravity_flip; reference L13, docs/research/batch03_l13_measured.md §B).
## Off by default, so the global PlayerTuning and every stage without the rule are unchanged. While on:
##   each jump PRESS flips the gravity sign (grav_sign −1 = Nib falls up), with no jump (flip_jump = true keeps
##   a normal jump from the ground, away from the current gravity side, and flips only in the air); in the air
##   too when flip_in_air (else only while grounded / in coyote time, with the jump buffer);
##   the flip zeroes the vertical speed; flip_gravity > 0 replaces the gravity and flip_max_fall > 0 the max
##   fall speed (both directions); the horizontal speed and steering are untouched.
## Flipped, up_direction points down: is_on_floor() = standing on an underside (a ceiling), the feet point
## (origin) is the top of the body and the official sprite is drawn flipped vertically. A death, respawn or
## Restart puts gravity back to normal.
var gravity_flip := false
var flip_gravity := 0.0
var flip_max_fall := 0.0
var flip_in_air := true
var flip_jump := false
var grav_sign := 1              ## +1 normal (down), −1 flipped (up).
var flip_count := 0             ## Flips this life (tests, triggers).
var last_flip_frame := -1000
## Batch 03 D12 (reference L13 replay, docs/research/batch03_l13_replay.md §A): flip_grace_frames ≥ 0 = with
## flip_in_air off, a flip is allowed from a surface or at most this many physics frames after leaving one
## (the reference honours 0.03–0.07 s, refuses 0.18 s). −1 (default) = the coyote rule, as before.
var flip_grace_frames := -1
## Batch 03 D12 (reference L13 S3): sideways gravity. side_dir ±1 = gravity points right / left: Nib falls that
## way (flip gravity and cap, at a fixed height), L / R and Jump do nothing, the sprite is turned 90°. Set by
## turn_sideways() when a Jump press finds a node of group "side_gravity" whose side_turn_dir(player) is ≠ 0
## (MovingBlock.side_gravity_dir: a press while standing on its underside). 0 (default) = off; a death,
## respawn or Restart turns it off.
var side_dir := 0
signal turned_sideways(dir: int)
## Batch 07 (reference L31 S5): the OrbitRing that carries Nib in place of his own movement (null = none, the default). Set by that trap.
var orbit: OrbitRing
## Phase 4.3 (restart during a hazard death): the hurtbox's overlap list is refreshed by the physics step,
## so for the frames right after an instant teleport (reset_to) it still holds what Nib touched before.
## While this counts down, a reported overlap kills only if the hazard really overlaps him now.
const STALE_HURT_FRAMES := 2
var _hurt_stale := 0


## Batch 18 (Level 047 "Dust Devil", docs/research/batch17_l047_design.md §1.1): wind. The winds that hold him (traps/wind.gd, traps/sand_front.gd)
## set these every physics frame before his step (process_physics_priority < 0); his step uses them once and clears them. No wind = as everywhere.
##   wind_drift     pt/s added to his horizontal motion this frame (the trap gives the ground share itself); several winds add up
##   wind_lift      > 0: an updraft of this pt/s² in place of gravity, towards a rise of wind_rise_max pt/s (a jump that is faster keeps its speed
##                  and comes back down to the rise); < 0: this much more gravity, and wind_fall_max is the fall cap (a downdraft)
##   wind_band      a sand front holds him: its drift stands in place of every other wind's this frame (set_wind_band)
##   move_axis      his Left / Right axis of this frame after the rules (0 while input is off): what a wind that turns on his standing reads
##   wind_frames    frames with a wind on him this life (tests)
var wind_drift := 0.0
var wind_lift := 0.0
var wind_rise_max := 300.0
var wind_fall_max := 900.0
var wind_band := false
var move_axis := 0.0
var wind_frames := 0


## A wind holds him this frame: drift pt/s (already shared for the ground), lift pt/s² (0 = none, see wind_lift).
func set_wind(drift := 0.0, lift := 0.0, rise_max := 300.0, fall_max := 900.0) -> void:
	if not wind_band:
		wind_drift += drift
	if lift != 0.0:
		wind_lift = lift
		wind_rise_max = rise_max
		wind_fall_max = fall_max


## A sand front holds him this frame: its drift alone counts (the room's wind is cut off inside the band).
func set_wind_band(drift: float) -> void:
	wind_drift = drift
	wind_band = true


func _clear_wind() -> void:
	wind_drift = 0.0
	wind_lift = 0.0
	wind_band = false


## Batch 14 (reference L44, docs/research/batch14_l44_measured.md) a ride: something else moves Nib, the buttons mean what the ride says, and
## none of the usual movement runs. null (default) = off. The trap that is the ride sets it once when the stage is ready; a death or a
## Restart does not take it away but calls ride_reset. It has to have
##   ride_step(nib: Player, delta: float)   moves him (global_position, sprite) and reads the buttons (only while nib.input_enabled)
##   ride_reset(nib: Player)                everything as at the start of a life, his picture upright
var ride: Object = null


func _ready() -> void:
	collision_layer = 1 << 1                    # L2 Player
	collision_mask = (1 << 0) | (1 << 5)        # L1 World + L6 OneWay
	floor_snap_length = FLOOR_SNAP
	floor_constant_speed = true
	shape = CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	add_child(shape)
	hurtbox = Area2D.new()
	hurtbox.name = "Hurtbox"
	hurtbox.collision_layer = 0
	hurtbox.collision_mask = 1 << 2             # L3 Hazard
	hurtbox.monitorable = false
	hurt_shape = CollisionShape2D.new()
	hurt_shape.shape = RectangleShape2D.new()
	hurtbox.add_child(hurt_shape)
	_fit_shapes()
	add_child(hurtbox)
	sprite = AnimatedSprite2D.new()
	sprite.name = "Sprite"
	sprite.sprite_frames = _build_frames()
	sprite.centered = false
	sprite.offset = -FEET
	sprite.scale = Vector2.ONE * ART_SCALE
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
	sprite.play("idle")


## Collider and hurtbox from the tuning (feet at the origin; the hurtbox sits 1.5 pt above the feet).
func _fit_shapes() -> void:
	var cs := tuning.collider_size * body_scale
	var hs := tuning.hurtbox_size * body_scale
	(shape.shape as RectangleShape2D).size = cs
	shape.position = Vector2(0, -cs.y / 2.0 * grav_sign)
	(hurt_shape.shape as RectangleShape2D).size = hs
	hurt_shape.position = Vector2(0, (-hs.y / 2.0 - 1.5 * body_scale.y) * grav_sign)
	if sprite:
		sprite.scale = ART_SCALE * body_scale
		_orient_sprite()


## Gravity flip: the official sprite drawn upside down with its feet line on the origin (feet row FEET.y of
## the CELL.y cell; flipped, the cell spans CELL.y − FEET.y art px above the origin).
func _orient_sprite() -> void:
	sprite.flip_v = grav_sign < 0
	sprite.offset = -FEET if grav_sign > 0 else Vector2(-FEET.x, -(CELL.y - FEET.y))


## Physics lab (debug only): swap the whole movement set at runtime. Clears motion and grace state;
## the caller puts the player back at a safe spot (the collider size may change).
func apply_tuning(t: PlayerTuning) -> void:
	tuning = t
	_fit_shapes()
	_clear_motion()


static func frame_texture(frame_name: String) -> AtlasTexture:
	var a := AtlasTexture.new()
	a.atlas = SHEET
	a.region = Rect2(FRAMES.find(frame_name) * CELL.x, 0, CELL.x, CELL.y)
	return a


func _build_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	var anims := {
		"idle": [["idle1", "idle2"], 2.0, true],
		"run": [["run1", "run2"], 10.0, true],
		"walk": [["idle1", "idle2"], 6.0, true],      # cell movement (cell_hop): upright, never the run pose
		"jump": [["jump"], 1.0, true],
		"fall": [["fall"], 1.0, true],
		"land": [["land"], 1.0, true],
		"flash": [["flash"], 1.0, true],
		"respawn": [["spawn1", "spawn2", "idle1"], 1.0 / RESPAWN_FRAME_TIME, false],
		"victory": [["victory", "idle1"], 1.0 / 0.3, false],
		"door": [["door", "door", "door"], 10.0, false],
		"surprise": [["surprise"], 1.0, true],
	}
	for a in anims:
		sf.add_animation(a)
		sf.set_animation_speed(a, anims[a][1])
		sf.set_animation_loop(a, anims[a][2])
		for f in anims[a][0]:
			sf.add_frame(a, frame_texture(f))
	return sf


func is_active() -> bool:
	return state == State.ACTIVE


func feet_rect() -> Rect2:
	var s := tuning.collider_size * body_scale
	var top := global_position.y - s.y if grav_sign > 0 else global_position.y
	return Rect2(global_position.x - s.x / 2.0, top, s.x, s.y)


func is_flipped() -> bool:
	return grav_sign < 0


## Standing on an underside (gravity flipped and on the floor in the current gravity direction).
func on_ceiling() -> bool:
	return grav_sign < 0 and is_on_floor()


## Phase 4.4 (reference L17 S5): a carrier that moves up faster than the floor snap follows (a ball under Nib) says that
## he still stands on it, so a jump press counts. Called by the carrier every frame, before Nib's own frame.
func hold_footing() -> void:
	_held_frame = Engine.get_physics_frames()
	_coyote = tuning.coyote_time
	_air_frames = 0


## Standing on a floor, or held by a carrier this frame or the last one (the stand / run pose, no landing on each frame).
func has_footing() -> bool:
	return is_on_floor() or Engine.get_physics_frames() - _held_frame <= 1


func _physics_process(delta: float) -> void:
	if state != State.ACTIVE:
		return
	if ride != null:
		ride.ride_step(self, delta)
		_after_ride()
		return
	if side_dir != 0:
		_side_step(delta)
		return
	if orbit != null:
		_orbit_step(delta)
		return
	if _hop_left > 0.0 or _bump_f > 0:
		_hop_step(delta)
		return
	var axis := Input.get_axis("move_left", "move_right") if input_enabled else 0.0
	if reverse_x:
		axis = -axis
	if move_mode != JumpMode.NORMAL:
		if move_mode == JumpMode.REMAP and input_enabled:
			var d := _move_press_dir()
			if d != 0:
				move_remapped.emit(d)
		axis = 0.0            # Batch 05: Left / Right never walk Nib under this rule
	if rule_auto_run and input_enabled:
		if absf(axis) > 0.01:
			_auto_dir = 1 if axis > 0.0 else -1
		elif _auto_dir != 0:
			axis = float(_auto_dir)
	if runner != &"":
		axis = _runner_axis()
	move_axis = axis          # Batch 18: what a wind reads of his hands this frame
	if x_lock_frames > 0:
		# W01-002: a ControlRule flip impulse owns velocity.x for a few frames (push_x).
		x_lock_frames -= 1
		axis = 0.0
	else:
		# Horizontal: accelerate toward target, decelerate faster (spec accel 0.06 s / decel 0.04 s).
		var run := (rule_run_speed if rule_run_speed > 0.0 else tuning.run_speed) * form_run * rule_slow * (rule_bump_run if head_bumped else 1.0) * (pull_air if _pull_drift and not is_hanging() else 1.0)
		run *= sand_run                 # Batch 17 (Level 046): wading in sand
		var target := axis * run
		if flight and flight_ground_start and flight_dir == 0:
			if absf(axis) > 0.01 and is_on_floor():
				_start_run()      # L12 012-1: the first ground L / R press starts the run (start direction)
			else:
				target = 0.0      # no walk before the run (an airborne press neither moves nor turns him)
		if flight and flight_dir != 0:
			# auto-run: constant speed; L / R steer it on the ground (and in the air with air steer)
			if flight_press_step >= 0.0:
				target = _flight_press_target(axis, delta)
			elif flight_ground_start and absf(axis) > 0.01 and is_on_floor():
				target = (1.0 if axis > 0.0 else -1.0) * flight_speed   # held: that way, run kept
			else:
				if absf(axis) > 0.01 and (is_on_floor() or flight_air_steer):
					flight_dir = 1 if axis > 0.0 else -1
				target = flight_dir * flight_speed
			velocity.x = target
		var accelerating := absf(target) > 0.01 and (signf(target) == signf(velocity.x) or is_zero_approx(velocity.x))
		var reversing := absf(target) > 0.01 and not accelerating
		if reversing and tuning.instant_turn:
			velocity.x = target
		else:
			var stop_time := rule_stop_time if rule_stop_time > 0.0 else tuning.decel_time
			if thrust_accel > 0.0 and thrust_glide > 0.0 and not is_on_floor():
				stop_time = thrust_glide
			var rate := run / (tuning.accel_time if accelerating else stop_time)
			velocity.x = move_toward(velocity.x, target, rate * delta)
	# Coyote + buffer.
	var on_floor := is_on_floor()
	if on_floor:
		_coyote = tuning.coyote_time
		_jumping = false
		_air_frames = 0
	else:
		_coyote -= delta
		_air_frames += 1
	var jump_pressed := input_enabled and Input.is_action_just_pressed("jump")
	if jump_pressed:
		last_jump_press_frame = Engine.get_physics_frames()
	if jump_pressed and jump_mode == JumpMode.NORMAL:
		_buffer = tuning.jump_buffer
		_press_age = 0
	else:
		_buffer -= delta
		_press_age += 1
	if jump_pressed and jump_mode == JumpMode.REMAP:
		jump_remapped.emit()
	var grounded_ok := _coyote > 0.0 if tuning.coyote_frames < 0 else _air_frames <= tuning.coyote_frames
	var press_ok := _buffer > 0.0 if tuning.buffer_frames < 0 else _press_age <= tuning.buffer_frames
	if not sand_jump:
		press_ok = false                # Batch 17 (Level 046): chest-deep in sand the button does nothing
	if rise_accel > 0.0 and pull_accel <= 0.0:
		_rise_check(press_ok and grounded_ok)
	if runner != &"" and press_ok and _runner_press(jump_pressed):
		_buffer = 0.0
		_press_age = NO_PRESS
		press_ok = false
	thrusting = thrust_accel > 0.0 and input_enabled and jump_mode == JumpMode.NORMAL and Input.is_action_pressed("jump")
	if thrust_accel > 0.0:
		if jump_pressed and jump_mode == JumpMode.NORMAL:
			last_jump_frame = Engine.get_physics_frames()      # a jump press for JUMP zones
			if on_floor:
				Audio.play("jump")
				jumped.emit()
	elif pull_accel > 0.0:
		_buffer = 0.0              # nothing to jump from, and no jump saved up for the turn back
		_press_age = NO_PRESS
	elif gravity_flip and press_ok:
		var flip_ok := grounded_ok if flip_grace_frames < 0 else _air_frames <= flip_grace_frames
		if flip_jump and grounded_ok:
			_do_jump(_jump_v() * jump_scale * form_jump * grav_sign, true)
		elif flip_ok and _side_turn_dir() != 0:
			turn_sideways(_side_turn_dir())
			return
		elif flip_ok or flip_in_air:
			_flip_gravity()
	elif cell_hop:
		if press_ok and is_on_floor():
			_start_hop(delta)
			return
	elif press_ok and grounded_ok:
		_do_jump(_jump_v() * jump_scale * form_jump, true)
		if flight:
			_start_run()      # L12: the first jump press from standing starts the auto-run too
	if flight:
		_flight_step(delta, on_floor, jump_pressed and jump_mode == JumpMode.NORMAL and not grounded_ok)
	if auto_period > 0.0 and input_enabled:
		_auto_clock += 1
		if _auto_clock % maxi(1, roundi(auto_period / delta)) == 0 and auto_rise > 0.0 and is_on_floor():
			_auto_jump()
	# Variable jump height: releasing while rising multiplies vy once.
	if _jumping and not _cut_done and pull_accel <= 0.0 and velocity.y * grav_sign < 0.0 and not (input_enabled and Input.is_action_pressed("jump")):
		velocity.y *= tuning.jump_cut
		_cut_done = true
	# Gravity split around the move (exact for constant acceleration → apex = v²/2g).
	var g := (rule_gravity if rule_gravity > 0.0 else tuning.gravity) * form_gravity
	var fall_cap := (rule_max_fall if rule_max_fall > 0.0 else tuning.max_fall_speed) * form_fall
	if flight:
		if flight_gravity > 0.0:
			g = flight_gravity
		if flight_max_fall > 0.0:
			fall_cap = flight_max_fall
		if flight_regime2:
			if flight_turn_gravity > 0.0:
				g = flight_turn_gravity
			if flight_turn_max_fall > 0.0:
				fall_cap = flight_turn_max_fall
	if gravity_flip:
		if flip_gravity > 0.0:
			g = flip_gravity
		if flip_max_fall > 0.0:
			fall_cap = flip_max_fall
	if thrust_accel > 0.0:
		var a := (-thrust_accel if thrusting else g) * rule_slow
		velocity.y = clampf(velocity.y + a * delta * 0.5, -thrust_rise * rule_slow, fall_cap * rule_slow)
		move_and_slide()
		velocity.y = clampf(velocity.y + a * delta * 0.5, -thrust_rise * rule_slow, fall_cap * rule_slow)
	elif pull_accel > 0.0:
		var top := -rise_max if rise_accel > 0.0 and rise_max > 0.0 else -INF
		velocity.y = maxf(velocity.y - pull_accel * delta * 0.5, top)
		if is_on_ceiling():
			velocity.y = minf(velocity.y, -PULL_TOUCH)
		move_and_slide()
		velocity.y = maxf(velocity.y - pull_accel * delta * 0.5, top)
	elif grav_sign > 0:
		if wind_lift < 0.0:                        # Batch 18: a downdraft is more gravity and a higher fall cap
			g -= wind_lift
			fall_cap = wind_fall_max
		velocity.y = _wind_fall(velocity.y, g, fall_cap, delta)
		var k := _slope_run()
		var own := velocity.x
		velocity.x = (own + wind_drift) * k
		move_and_slide()
		if wind_drift != 0.0:
			# his own speed is his: the wind only carried him this frame (into a wall it carried him nowhere)
			velocity.x = 0.0 if is_on_wall() and signf(own + wind_drift) != signf(velocity.x) else own
			wind_frames += 1
		else:
			velocity.x /= k
		velocity.y = _wind_fall(velocity.y, g, fall_cap, delta)
		if wind_lift != 0.0:
			wind_frames += 1
	else:
		velocity.y = maxf(velocity.y - g * delta * 0.5, -fall_cap)
		move_and_slide()
		velocity.y = maxf(velocity.y - g * delta * 0.5, -fall_cap)
	_clear_wind()             # Batch 18: the winds set it again before the next step
	if is_on_floor() and velocity.y * grav_sign > 0.0:
		velocity.y = 0.0
	if is_on_ceiling() and velocity.y * grav_sign < 0.0:
		velocity.y = 0.0
	if is_on_floor():
		head_bumped = false
		_pull_drift = _pull_drift and pull_accel > 0.0
	elif is_on_ceiling():
		head_bumped = true
	on_floor = has_footing()
	if not on_floor:
		if _was_on_floor:
			_fall_peak_y = global_position.y
		else:
			_fall_peak_y = minf(_fall_peak_y, global_position.y) if grav_sign > 0 else maxf(_fall_peak_y, global_position.y)
	if on_floor and not _was_on_floor:
		_land_timer = tuning.land_anim_time
		if (global_position.y - _fall_peak_y) * grav_sign > 20.0:
			Audio.play("land")
		last_land_frame = Engine.get_physics_frames()
		landed.emit()
	_was_on_floor = on_floor
	if absf(axis) > 0.01 and not (flight and flight_ground_start and flight_dir == 0):
		facing = 1 if axis > 0.0 else -1
	if flight and flight_ground_start and flight_dir == 0 and flight_start != 0:
		facing = signi(flight_start)
	if flight and flight_dir != 0 and flight_press_step >= 0.0:
		facing = _step_dir if _step_left > 0.0 else flight_dir
	elif flight and flight_dir != 0 and not (flight_ground_start and absf(axis) > 0.01 and on_floor):
		facing = flight_dir
	if runner != &"":
		_runner_after()
	if wrap_rect.has_area():
		_wrap()
	if global_position.y > kill_y:
		die(&"fall")
		return
	if kill_x != Vector2.ZERO and (global_position.x < kill_x.x or global_position.x > kill_x.y):
		die(&"fall")
		return
	if feet_rect().end.y < kill_top_y:
		die(&"fall")
		return
	_check_hazards()
	if state != State.ACTIVE:
		return
	_update_anim(delta)


## Batch 18: half a step of gravity (g, cap) or, in an updraft (wind_lift > 0), of the lift: towards −wind_rise_max; a rise faster than that (his
## own jump) falls back to it under g. Exact for a constant acceleration, as the plain fall is.
func _wind_fall(vy: float, g: float, cap: float, delta: float) -> float:
	if wind_lift <= 0.0:
		return minf(vy + g * delta * 0.5, cap)
	if vy > -wind_rise_max:
		return maxf(vy - wind_lift * delta * 0.5, -wind_rise_max)
	return minf(vy + g * delta * 0.5, -wind_rise_max)


## Batch 09, a stage with slopes (Stage._ready); everywhere else Nib is as he was. 45° ground is a floor with room to spare (Godot's own limit
## is 45°), and near a slope the floor snap is long enough to follow the edge where level ground goes over into a 45° descent.
const SLOPE_ANGLE := 50.0
const SLOPE_SNAP := 12.0
const FLOOR_SNAP := 6.0
var slope_stage := false


func allow_slopes() -> void:
	slope_stage = true
	floor_max_angle = deg_to_rad(SLOPE_ANGLE)


## × velocity.x for this frame's move: on a slope move_and_slide spends it along the ground (floor_constant_speed), the tuning says how much of
## it is left across the screen, up and down. 1 everywhere else: level ground, the air, turned traps (RotatingBody).
func _slope_run() -> float:
	if not slope_stage:
		return 1.0
	floor_snap_length = FLOOR_SNAP
	if velocity.y < 0.0 or not is_on_floor():
		return 1.0
	var n := get_floor_normal()
	var share := 1.0
	for t: Node in get_tree().get_nodes_in_group(RectTerrain.SLOPES):
		for m: Vector2 in t.call(&"slopes_under", feet_rect().grow(SLOPE_SNAP)):
			floor_snap_length = SLOPE_SNAP
			if m.dot(n) > 0.998 and absf(n.x) > 0.01:
				share = tuning.slope_share(rad_to_deg(acos(-m.y)), velocity.x * n.x < 0.0) / -m.y
	return share


## ControlRule entry point for cell_hop.
func set_cell_hop(on: bool) -> void:
	cell_hop = on
	if not on:
		_end_hop()


## A hop or a bump is running.
func is_hopping() -> bool:
	return _hop_left > 0.0 or _bump_f > 0


func _end_hop() -> void:
	_hop_left = 0.0
	_bump_f = 0
	collision_mask |= 1 << 5


## The cell above: a one-way step whose top is CELL_H above the feet, and no solid on the way up to it.
func _cell_above() -> bool:
	var half := tuning.collider_size * body_scale / 2.0
	var space := get_world_2d().direct_space_state
	var q := PhysicsShapeQueryParameters2D.new()
	var r := RectangleShape2D.new()
	q.shape = r
	q.exclude = [get_rid()]
	# the way up: solids only (a one-way step never stops a rise)
	r.size = Vector2(half.x * 2.0 - 1.0, half.y * 2.0 + CELL_H - 2.0)
	q.collision_mask = 1 << 0
	q.transform = Transform2D(0.0, global_position + Vector2(0, -half.y - CELL_H / 2.0))
	if not space.intersect_shape(q, 1).is_empty():
		return false
	# the landing: a one-way step with its top within 1.5 pt of one cell up (nothing solid is there, see above)
	r.size = Vector2(half.x * 2.0 - 1.0, 1.0)
	q.collision_mask = 1 << 5
	q.transform = Transform2D(0.0, global_position + Vector2(0, -CELL_H + 2.0))
	if space.intersect_shape(q, 1).is_empty():
		return false
	q.transform = Transform2D(0.0, global_position + Vector2(0, -CELL_H - 2.0))
	return space.intersect_shape(q, 1).is_empty()


func _start_hop(delta: float) -> void:
	_buffer = 0.0
	_coyote = 0.0
	_press_age = NO_PRESS
	velocity = Vector2.ZERO
	if _cell_above():
		_hop_left = CELL_H
		collision_mask &= ~(1 << 5)      # the step he rises through must not push him up (no overshoot)
		hop_count += 1
	else:
		_bump_f = BUMP_FRAMES
		bump_count += 1
	_hop_y = global_position.y
	_was_on_floor = false
	_fall_peak_y = global_position.y
	last_jump_frame = Engine.get_physics_frames()
	Audio.play("jump")
	jumped.emit()
	_hop_step(delta)


## One physics frame of a hop (straight up, then standing on the step) or of a bump (up and back).
func _hop_step(delta: float) -> void:
	if absf(global_position.y - _hop_y) > 1.0:
		_end_hop()                 # carried or teleported: normal physics from the next frame on
		return
	velocity.x = 0.0
	var want := 0.0
	if _hop_left > 0.0:
		want = -minf(HOP_SPEED * delta, _hop_left)
	else:
		want = -2.0 * BUMP_H / BUMP_FRAMES if _bump_f > BUMP_FRAMES / 2 else 2.0 * BUMP_H / BUMP_FRAMES
	var y0 := global_position.y
	velocity.y = want / delta
	move_and_slide()
	velocity = Vector2.ZERO
	_hop_y = global_position.y
	if _hop_left > 0.0:
		_hop_left = maxf(0.0, _hop_left + want)
		if _hop_left <= 0.0 or global_position.y > y0 + want + 0.5:
			_end_hop()             # on the step; or a solid has come in the way: fall back
	else:
		_bump_f -= 1
	_press_age += 1
	if kill_x != Vector2.ZERO and (global_position.x < kill_x.x or global_position.x > kill_x.y) or feet_rect().end.y < kill_top_y:
		die(&"fall")
		return
	_check_hazards()
	if state == State.ACTIVE:
		_update_anim(delta)


func _jump_v() -> float:
	return rule_jump_velocity if rule_jump_velocity < 0.0 else tuning.jump_velocity


## ControlRule per-stage physics (0 = the tuning's value; jump_velocity < 0 = up).
func set_physics_rule(run_speed := 0.0, gravity := 0.0, max_fall := 0.0, jump_velocity := 0.0) -> void:
	rule_run_speed = run_speed
	rule_gravity = gravity
	rule_max_fall = max_fall
	rule_jump_velocity = jump_velocity


## ControlRule.beat_stops (Batch 06, reference L27 S2): the time a full run needs to stop once the button is let go (s), 0 = the
## tuning's own. The slide is run speed × this / 2.
func set_stop_time(t: float) -> void:
	rule_stop_time = t


## ControlRule.thrust (see thrust_accel). accel 0 = off.
func set_thrust(accel := 0.0, rise := 0.0, glide := 0.0) -> void:
	thrust_accel = accel
	thrust_rise = rise
	thrust_glide = glide
	thrusting = false
	if accel > 0.0 and _puffs == null and is_inside_tree():
		_puffs = ThrustPuffs.new()
		_puffs.name = "ThrustPuffs"
		_puffs.player = self
		add_child(_puffs)


## ControlRule.beat_pull (see pull_accel): a turn of gravity. accel 0 = back to normal.
func set_pull(accel := 0.0, air := 1.0) -> void:
	var up := accel > 0.0
	if up == (pull_accel > 0.0):
		pull_accel = accel
		return
	pull_accel = accel
	pull_air = air
	_pull_drift = true
	pull_count += 1
	velocity.y = minf(velocity.y, 0.0) if up else maxf(velocity.y, 0.0)
	_coyote = 0.0
	_air_frames = NO_PRESS
	_buffer = 0.0
	_press_age = NO_PRESS
	pull_turned.emit(up)


## ControlRule.phys_rise / fire_rise (see rise_accel). accel 0 = he sinks (or falls) again.
func set_rise(accel := 0.0, top := 0.0, holds := true) -> void:
	var was := rise_accel > 0.0
	rise_accel = accel
	rise_max = top
	rise_holds = holds
	if accel <= 0.0:
		if was and pull_accel > 0.0:
			_turn_rise(false)
	elif pull_accel > 0.0:
		pull_accel = accel
	else:
		_rise_stood = has_footing()       # the turn itself comes with his next frame (_rise_check)


## Standing under the rule: has he left the ground, or let go of it with Jump?
func _rise_check(let_go: bool) -> void:
	if has_footing():
		_rise_stood = true
	elif _rise_stood or _air_frames > RISE_SPAWN_FRAMES:
		let_go = true                 # over an edge; or he never had ground under him in this life
	if let_go or (not rise_holds and (_rise_stood or _air_frames > RISE_SPAWN_FRAMES)):
		_turn_rise(true)


const RISE_SPAWN_FRAMES := 3        ## A life starts on the ground, but the first frames do not know it yet.


func _turn_rise(up: bool) -> void:
	pull_accel = rise_accel if up else 0.0
	pull_air = 1.0
	pull_count += 1
	_coyote = 0.0
	_air_frames = NO_PRESS
	_buffer = 0.0
	_press_age = NO_PRESS
	if up and is_on_floor():
		Audio.play("jump")
		_was_on_floor = false
	pull_turned.emit(up)


## A new life: gravity is normal and nothing is left of the turns before it.
func clear_pull() -> void:
	_rise_stood = false
	pull_accel = 0.0
	pull_air = 1.0
	pull_count = 0
	_pull_drift = false


## Pulled up against something over his head.
func is_hanging() -> bool:
	return pull_accel > 0.0 and is_on_ceiling()


## ControlRule.fire_slow: Nib moves at this share of every speed from now on, whatever speed he has.
func set_slow(k := 1.0) -> void:
	rule_slow = k
	if k < 1.0:
		var run := (rule_run_speed if rule_run_speed > 0.0 else tuning.run_speed) * k
		velocity = velocity.clamp(Vector2(-run, -INF), Vector2(run, INF)) * Vector2(1.0, k)


## ControlRule phys_auto_run (see rule_auto_run). Switching it clears the kept direction.
func set_auto_run(on: bool) -> void:
	rule_auto_run = on
	_auto_dir = 0


## ControlRule.runner (see runner). what "" = off.
func set_runner(what: StringName, start := 1, spot := false, ends := Vector2.ZERO, slab := Vector2.ZERO, hop := 0.0) -> void:
	runner = what
	runner_start = start
	runner_spot = spot
	runner_ends = ends
	runner_slab = slab
	runner_hop = hop
	_stand_runner()


func _stand_runner() -> void:
	runner_dir = 0
	runner_turns = 0
	runner_hop_done = false
	swap_count = 0
	_swap_next = false
	if _swap_f > 0:
		_swap_f = 0
		_fit_shapes()
	if runner != &"":
		facing = runner_start


## Which way he runs in this frame. The first button of the life sets him off.
func _runner_axis() -> float:
	if not input_enabled:
		return 0.0
	if runner_dir == 0:
		var go := Input.is_action_pressed("move_left") or Input.is_action_pressed("move_right")
		if not go and (runner == &"swap" or not Input.is_action_pressed("jump")):
			return 0.0
		runner_dir = runner_start
		if go:
			runner_hop_done = true
	return 0.0 if runner_spot else float(runner_dir)


## Jump while he is a runner. True = the press has been used here.
func _runner_press(fresh: bool) -> bool:
	match runner:
		&"turn":
			if runner_hop_done:
				runner_dir = -runner_dir
				velocity.x = -velocity.x
				facing = runner_dir
				last_jump_frame = Engine.get_physics_frames()
				Audio.play("jump")
			runner_hop_done = true
			return true
		&"swap":
			if runner_dir == 0:
				return true
			if fresh and _swap_f > 0:
				_swap_next = true
			elif is_on_floor():
				_swap_f = SWAP_FRAMES
				Audio.play("jump")
				last_jump_frame = Engine.get_physics_frames()
			return true
	if runner_hop > 0.0 and not runner_hop_done:
		runner_hop_done = true
		_do_jump(-sqrt(2.0 * (flip_gravity if gravity_flip and flip_gravity > 0.0 else tuning.gravity) * runner_hop), false)
		return true
	return false


## The ends of his run, and the change of side: he shrinks into the slab and grows out of its other face, running on all the time.
func _runner_after() -> void:
	if runner_ends != Vector2.ZERO and runner_dir != 0:
		if (runner_dir < 0 and global_position.x <= runner_ends.x) or (runner_dir > 0 and global_position.x >= runner_ends.y):
			runner_dir = -runner_dir
			velocity.x = runner_dir * absf(velocity.x)
			runner_turns += 1
			runner_turned.emit(runner_turns)
	if runner_dir != 0:
		facing = runner_dir
	else:
		facing = runner_start
	if _swap_f <= 0:
		return
	_swap_f -= 1
	if _swap_f == SWAP_FRAMES / 2:
		_set_grav_sign(-grav_sign)
		global_position.y = runner_slab.x if grav_sign > 0 else runner_slab.y
		velocity.y = 0.0
		swap_count += 1
		_hurt_stale = STALE_HURT_FRAMES
	sprite.scale = ART_SCALE * body_scale * Vector2(1.0, maxf(0.05, absf(_swap_f - SWAP_FRAMES / 2.0) / (SWAP_FRAMES / 2.0)))
	if _swap_f == 0 and _swap_next:
		_swap_next = false
		_swap_f = SWAP_FRAMES
		Audio.play("jump")


## Room wrap: the feet point (x) and the body (y) past an edge come in at the other edge, speed kept.
func _wrap() -> void:
	var r := wrap_rect
	var gp := global_position
	if gp.x < r.position.x:
		global_position.x += r.size.x
		_wrapped(0, -1)
	elif gp.x >= r.end.x:
		global_position.x -= r.size.x
		_wrapped(0, 1)
	var f := feet_rect()
	if f.position.y >= r.end.y:
		global_position.y -= r.size.y + f.size.y
		_wrapped(1, 1)
	elif f.end.y <= r.position.y:
		global_position.y += r.size.y + f.size.y
		_wrapped(1, -1)


func _wrapped(axis: int, dir: int) -> void:
	wrap_count += 1
	_hurt_stale = maxi(_hurt_stale, 1)
	wrapped.emit(axis, dir)


func _do_jump(v: float, cuttable: bool) -> void:
	velocity.y = v
	_buffer = 0.0
	_coyote = 0.0
	_press_age = NO_PRESS
	_air_frames = NO_PRESS
	_jumping = cuttable
	_cut_done = false
	_was_on_floor = false
	_fall_peak_y = global_position.y
	if cuttable:
		last_jump_frame = Engine.get_physics_frames()
		Audio.play("jump")
		jumped.emit()


## Batch 05: the jump of the auto_period clock, exactly auto_rise high in this stage's gravity.
func _auto_jump() -> void:
	var g := (rule_gravity if rule_gravity > 0.0 else tuning.gravity) * form_gravity
	_do_jump(-sqrt(2.0 * g * auto_rise), false)
	auto_count += 1
	last_jump_frame = Engine.get_physics_frames()
	Audio.play("jump")
	jumped.emit()


## ControlRule.auto_jump: period 0 = off. The clock itself starts again only with a new life.
func set_auto_jump(period: float, rise: float) -> void:
	auto_period = period
	auto_rise = rise


## Gravity flip: reverse the gravity sign. The body keeps the space it occupies (the origin moves from the
## bottom of the body to its top or back), the vertical speed starts from 0 (measured: the motion builds up
## from the press, §B), coyote and buffer are spent. Counts as a jump press for JUMP zones.
func _flip_gravity() -> void:
	var h := tuning.collider_size.y * body_scale.y
	_set_grav_sign(-grav_sign)
	global_position.y += h * grav_sign
	velocity.y = 0.0
	_buffer = 0.0
	_coyote = 0.0
	_press_age = NO_PRESS
	_air_frames = NO_PRESS
	_jumping = false
	_was_on_floor = false
	_fall_peak_y = global_position.y
	flip_count += 1
	last_flip_frame = Engine.get_physics_frames()
	last_jump_frame = last_flip_frame
	Audio.play("jump")
	gravity_flipped.emit(grav_sign)


## Sets the sign, the up direction (is_on_floor follows it), the shapes and the sprite. No motion.
func _set_grav_sign(s: int) -> void:
	grav_sign = 1 if s >= 0 else -1
	up_direction = Vector2(0, -grav_sign)
	# Flipped, Godot's "wall as floor" corner rule (floor_block_on_wall) reads the stale on-floor state of the
	# side Nib just left and keeps a wall face as his floor (he sticks to an inner corner): off while flipped
	# (rect terrain has no slopes for it to serve).
	floor_block_on_wall = grav_sign > 0
	if shape:
		_fit_shapes()


## ControlRule gravity-flip entry point (traps/control_rule.gd). off = normal movement (and gravity down).
func set_gravity_flip(on: bool, gravity := 0.0, max_fall := 0.0, in_air := true, jump := false, grace_frames := -1) -> void:
	gravity_flip = on
	flip_grace_frames = grace_frames
	flip_gravity = gravity
	flip_max_fall = max_fall
	flip_in_air = in_air
	flip_jump = jump
	if not on and grav_sign < 0:
		_flip_back_in_place()


## Sideways gravity (D12, reference L13 S3): the first group "side_gravity" node that turns this press
## sideways (its side_turn_dir(self) ≠ 0), else 0.
func _side_turn_dir() -> int:
	if not is_inside_tree():
		return 0
	for n in get_tree().get_nodes_in_group(&"side_gravity"):
		if n.has_method("side_turn_dir"):
			var d: int = n.side_turn_dir(self)
			if d != 0:
				return d
	return 0


## Turns the gravity sideways (dir ±1): Nib keeps his height and falls that way from rest.
func turn_sideways(dir: int) -> void:
	if state != State.ACTIVE or dir == 0:
		return
	side_dir = 1 if dir > 0 else -1
	velocity = Vector2.ZERO
	x_lock_frames = 0
	_buffer = 0.0
	_coyote = 0.0
	_press_age = NO_PRESS
	_air_frames = NO_PRESS
	_was_on_floor = false
	flip_count += 1
	last_flip_frame = Engine.get_physics_frames()
	last_jump_frame = last_flip_frame
	_orient_side_sprite()
	Audio.play("jump")
	turned_sideways.emit(side_dir)


## The official sprite turned 90° with its feet toward the side gravity, centred on the collider.
func _orient_side_sprite() -> void:
	sprite.flip_v = false
	sprite.rotation = -PI / 2.0 * side_dir
	sprite.position = shape.position
	sprite.offset = -Vector2(CELL) / 2.0


func _clear_side() -> void:
	if side_dir == 0:
		return
	side_dir = 0
	sprite.rotation = 0.0
	sprite.position = Vector2.ZERO
	_orient_sprite()


## One physics frame of sideways gravity: no input, the vertical speed held at 0, the side speed builds up
## at the flip gravity to the flip cap. Kill lines, hazards and doors work as usual.
func _side_step(delta: float) -> void:
	var g := flip_gravity if flip_gravity > 0.0 else tuning.gravity
	var cap := flip_max_fall if flip_max_fall > 0.0 else tuning.max_fall_speed
	velocity.y = 0.0
	velocity.x = clampf(velocity.x + g * delta * side_dir, -cap, cap)
	move_and_slide()
	velocity.y = 0.0
	if global_position.y > kill_y:
		die(&"fall")
		return
	if kill_x != Vector2.ZERO and (global_position.x < kill_x.x or global_position.x > kill_x.y):
		die(&"fall")
		return
	if feet_rect().end.y < kill_top_y:
		die(&"fall")
		return
	_check_hazards()


## One physics frame on an OrbitRing: it puts him on its circle; walls and floors do not count, hazards, kill lines and the door do.
## Batch 14 (reference L44): what every ride has in common after its step: out of the room he dies, and what touches him kills him.
func _after_ride() -> void:
	if state != State.ACTIVE:
		return
	if global_position.y > kill_y or feet_rect().end.y < kill_top_y:
		die(&"fall")
		return
	if kill_x != Vector2.ZERO and (global_position.x < kill_x.x or global_position.x > kill_x.y):
		die(&"fall")
		return
	_check_hazards()


func _orbit_step(delta: float) -> void:
	var axis := Input.get_axis("move_left", "move_right") if input_enabled else 0.0
	var dir := 0 if absf(axis) <= 0.01 else (1 if (axis > 0.0) != reverse_x else -1)
	var was := global_position
	orbit.carry(self, dir, delta)
	velocity = Vector2.ZERO
	if absf(global_position.x - was.x) > 0.5:
		facing = 1 if global_position.x > was.x else -1
	sprite.flip_h = facing < 0
	if sprite.animation != &"jump":
		sprite.play("jump")
	if global_position.y > kill_y or feet_rect().end.y < kill_top_y:
		die(&"fall")
		return
	if kill_x != Vector2.ZERO and (global_position.x < kill_x.x or global_position.x > kill_x.y):
		die(&"fall")
		return
	_check_hazards()


func _flip_back_in_place() -> void:
	var h := tuning.collider_size.y * body_scale.y
	_set_grav_sign(1)
	global_position.y += h


## Flight mode, once per physics frame while it is on: a press in the air with no ground jump
## available flaps (unless capped or cooling down); a floor gives the flaps back.
func _flight_step(delta: float, on_floor: bool, air_press: bool) -> void:
	_flap_cd -= delta
	if on_floor:
		flaps_used = 0
	if not air_press or _flap_cd > 0.0 or (flap_max > 0 and flaps_used >= flap_max):
		return
	velocity.y = flight_turn_flap if flight_regime2 and flight_turn_flap != 0.0 else flap_velocity
	_start_run()
	_buffer = 0.0
	_press_age = NO_PRESS
	_jumping = false               # a flap is not cut by releasing jump
	_was_on_floor = false
	_fall_peak_y = global_position.y
	flaps_used += 1
	flap_count += 1
	_flap_cd = flap_cooldown
	last_flap_frame = Engine.get_physics_frames()
	last_jump_frame = last_flap_frame   # a jump press for JUMP zones
	Audio.play("jump")
	flapped.emit()


## Flight auto-run: the first jump or flap of a life starts it (flight_speed > 0).
func _start_run() -> void:
	if flight_speed > 0.0 and flight_dir == 0:
		flight_dir = facing if flight_start == 0 else signi(flight_start)
		facing = flight_dir
		velocity.x = flight_dir * flight_speed


## ControlRule flight entry point (traps/control_rule.gd). off = the normal movement.
func set_flight(on: bool, vel := -566.0, gravity := 0.0, max_fall := 0.0, speed := 0.0, air_steer := false, max_flaps := 0, cooldown := 0.0, start_dir := 0, ground_start := false) -> void:
	flight = on
	flight_start = start_dir
	flight_ground_start = ground_start
	flap_velocity = vel
	flight_gravity = gravity
	flight_max_fall = max_fall
	flight_speed = speed
	flight_air_steer = air_steer
	flap_max = max_flaps
	flap_cooldown = cooldown
	flaps_used = 0
	_flap_cd = 0.0
	flight_regime2 = false
	_press_axis = 0
	_step_left = 0.0
	if not on:
		flight_dir = 0
	_face_start()


## Ground-start flight with a forced start direction: before the run Nib stands facing it.
func _face_start() -> void:
	if flight and flight_ground_start and flight_dir == 0 and flight_start != 0:
		facing = signi(flight_start)
		if sprite:
			sprite.flip_h = facing < 0


## D16 flight options (ControlRule): see the header of flight_press_step. Called after set_flight.
func set_flight_extra(press_step := -1.0, turn_gravity := 0.0, turn_flap := 0.0, turn_max_fall := 0.0) -> void:
	flight_press_step = press_step
	flight_turn_gravity = turn_gravity
	flight_turn_flap = turn_flap
	flight_turn_max_fall = turn_max_fall
	flight_regime2 = false


## flight_press_step: the run's target speed this frame (a ground press steps, then the run goes on).
func _flight_press_target(axis: float, delta: float) -> float:
	var ax := 0 if absf(axis) <= 0.01 else (1 if axis > 0.0 else -1)
	var floor_now := is_on_floor()
	if ax != 0 and ax != _press_axis and floor_now:
		_step_left = flight_press_step
		_step_dir = ax
	_press_axis = ax
	if _step_left > 0.0 and floor_now:
		_step_left -= flight_speed * delta
		return _step_dir * flight_speed
	_step_left = 0.0
	return flight_dir * flight_speed


## Bumper: reverse the auto-run (and the facing). Returns false when there is no run to reverse.
func turn_around() -> bool:
	if state != State.ACTIVE or not flight or flight_dir == 0:
		return false
	flight_dir = -flight_dir
	facing = flight_dir
	velocity.x = flight_dir * flight_speed
	if turnarounds == 0 and (flight_turn_gravity > 0.0 or flight_turn_flap != 0.0 or flight_turn_max_fall > 0.0):
		flight_regime2 = true
	turnarounds += 1
	return true


## ControlRule entry point. Emits controls_changed only when something actually changed.
func set_controls(rev: bool, mode: JumpMode, scale: float) -> void:
	if rev == reverse_x and mode == jump_mode and is_equal_approx(scale, jump_scale):
		return
	reverse_x = rev
	jump_mode = mode
	jump_scale = scale
	controls_changed.emit()


## Batch 05: the direction of a Left / Right press made this physics frame (0 = none, or both at once).
func _move_press_dir() -> int:
	var d := 0
	if Input.is_action_just_pressed("move_right"):
		d += 1
	if Input.is_action_just_pressed("move_left"):
		d -= 1
	return -d if reverse_x else d


## ControlRule entry point for move_mode (Batch 05). Emits controls_changed only when it changed.
func set_move_mode(mode: JumpMode) -> void:
	if mode == move_mode:
		return
	move_mode = mode
	controls_changed.emit()


## ControlRule flip (W01-002): sets velocity.x and holds it for `frames` physics frames, whatever
## the player holds. Jump and gravity are untouched. frames 0 = a plain velocity set.
func push_x(v: float, frames: int) -> void:
	if state != State.ACTIVE:
		return
	velocity.x = v
	x_lock_frames = maxi(0, frames)


## Spring / launch pad: not cut by releasing jump.
func launch(v: float) -> void:
	if state != State.ACTIVE:
		return
	_do_jump(v, false)


func _check_hazards() -> void:
	var stale := _hurt_stale > 0
	if stale:
		_hurt_stale -= 1
	for a in hurtbox.get_overlapping_areas():
		if a is Hazard and a.active and (not stale or _hurts_now(a)):
			die(&"hazard")
			return


## A direct query at the current transforms: does `a` overlap the hurtbox now?
func _hurts_now(a: Area2D) -> bool:
	a.force_update_transform()      # a trap put back in this very frame is still at its old place for the physics server
	var q := PhysicsShapeQueryParameters2D.new()
	q.shape = hurt_shape.shape
	q.transform = hurt_shape.global_transform
	q.collision_mask = hurtbox.collision_mask
	q.collide_with_areas = true
	q.collide_with_bodies = false
	for hit in get_world_2d().direct_space_state.intersect_shape(q, 32):
		if hit.collider == a:
			return true
	return false


func _update_anim(delta: float) -> void:
	sprite.flip_h = facing < 0
	if _anim_lock != "":
		_anim_lock_t -= delta
		if _anim_lock_t > 0.0:
			return
		_anim_lock = ""
	_land_timer -= delta
	var a := "idle"
	if is_hopping():
		pass                       # cell movement: Nib stays upright
	elif not has_footing() and not is_hanging():
		a = "jump" if velocity.y * grav_sign < 0.0 else "fall"
	elif _land_timer > 0.0:
		a = "land"
	elif absf(velocity.x) > 8.0 or runner_dir != 0:
		a = "walk" if cell_hop else "run"
	if sprite.animation != a:
		sprite.play(a)


## Body Rule: set the form. `scale` is applied around the feet; it is clamped so the body never
## grows into a solid (it stops growing instead). Returns the scale actually applied.
func set_form(scale: Vector2, run_k := 1.0, jump_k := 1.0, gravity_k := 1.0, fall_k := 1.0) -> Vector2:
	var applied := _fit_scale(scale)
	form_run = run_k
	form_jump = jump_k
	form_gravity = gravity_k
	form_fall = fall_k
	if not applied.is_equal_approx(body_scale):
		body_scale = applied
		_fit_shapes()
	form_changes += 1
	return applied


## Only the size (gradual growth calls this every frame). Never into a solid.
func set_body_scale(scale: Vector2) -> Vector2:
	var applied := _fit_scale(scale)
	if not applied.is_equal_approx(body_scale):
		body_scale = applied
		_fit_shapes()
	return applied


func reset_form() -> void:
	form_run = 1.0
	form_jump = 1.0
	form_gravity = 1.0
	form_fall = 1.0
	form_changes = 0
	if body_scale != Vector2.ONE:
		body_scale = Vector2.ONE
		if shape:
			_fit_shapes()


## The largest scale between the current one and `want` (per axis) whose collider is free of solids.
func _fit_scale(want: Vector2) -> Vector2:
	if not is_inside_tree() or want.x <= body_scale.x and want.y <= body_scale.y:
		return want      # shrinking never blocks
	var lo := 0.0
	var hi := 1.0
	if _scale_free(want):
		return want
	for i in 8:
		var mid := (lo + hi) / 2.0
		if _scale_free(body_scale.lerp(want, mid)):
			lo = mid
		else:
			hi = mid
	return body_scale.lerp(want, lo)


func _scale_free(sc: Vector2) -> bool:
	var size := tuning.collider_size * sc
	var q := PhysicsShapeQueryParameters2D.new()
	var r := RectangleShape2D.new()
	r.size = size - Vector2(0.5, 0.5)
	q.shape = r
	q.transform = Transform2D(0.0, global_position + Vector2(0, -size.y / 2.0 - 0.3))
	q.collision_mask = 1 << 0
	q.exclude = [get_rid()]
	return get_world_2d().direct_space_state.intersect_shape(q, 1).is_empty()


## Teleporter safety: the nearest feet point (same height, at most max_dx away) where Nib's collider
## does not overlap terrain, so a drifting exit never reforms him inside a wall (008·2).
func free_feet_near(feet: Vector2, max_dx := 96.0) -> Vector2:
	var size := tuning.collider_size * body_scale
	var q := PhysicsShapeQueryParameters2D.new()
	var r := RectangleShape2D.new()
	r.size = size - Vector2(0.5, 0.5)
	q.shape = r
	q.collision_mask = 1 << 0
	q.exclude = [get_rid()]
	var space := get_world_2d().direct_space_state
	for k in int(max_dx) + 1:
		for sgn in ([1] if k == 0 else [1, -1]):
			var f := feet + Vector2(k * sgn, 0)
			q.transform = Transform2D(0.0, f + Vector2(0, -size.y / 2.0 - 0.3))
			if space.intersect_shape(q, 1).is_empty():
				return f
	return feet


## Teleporter: Nib dissolves (no control, no collision effect, invisible) until teleport_in.
func teleport_out() -> void:
	if state != State.ACTIVE:
		return
	_begin_sequence()
	state = State.FROZEN
	_end_hop()
	velocity = Vector2.ZERO
	sprite.visible = false


## Teleporter: Nib reforms at `feet` with no speed (the reference drops Nib straight down from an
## exit in the air); held input works again on the next physics frame.
func teleport_in(feet: Vector2) -> void:
	if state != State.FROZEN:
		return
	global_position = feet
	velocity = Vector2.ZERO
	x_lock_frames = 0
	_coyote = 0.0
	_air_frames = NO_PRESS
	_jumping = false
	_was_on_floor = false
	_fall_peak_y = feet.y
	sprite.visible = true
	state = State.ACTIVE


## Troll beat: big eyes for 0.4 s (cosmetic; control is not taken away).
func play_surprise() -> void:
	if state == State.ACTIVE:
		_anim_lock = "surprise"
		_anim_lock_t = 0.4
		sprite.play("surprise")


## Batch 17 (Level 046 "Sinking Feeling"): quicksand (traps/sand_bed.gd). The bed he stands in sets these every frame and clears them when he
## leaves; every other stage keeps the defaults (1.0 / true), so nothing changes there.
var sand_depth := 0.0            ## pt of his feet under the sand's surface (0 = not in sand)
var sand_run := 1.0              ## × run speed (R46-0-3: 1 − depth / 48)
var sand_jump := true            ## false: chest-deep, the jump button does nothing (R46-0-4)
var sand_falls := 0              ## times a sand shelf has let him through this life (tests, the bot's `through`)


func set_sand(depth: float, run_k: float, can_jump: bool) -> void:
	sand_depth = depth
	sand_run = run_k
	sand_jump = can_jump


## Single entry point for death. Re-entrant calls are ignored (no double counting).
func die(cause: StringName) -> void:
	if state != State.ACTIVE:
		return
	_begin_sequence()
	state = State.DEAD
	velocity = Vector2.ZERO
	_anim_lock = ""
	died.emit(cause)


## Batch 10: another Nib of the stage has died or is in the door: he stops where he is, also in the air, and obeys no more. No death of his own.
func halt() -> void:
	if state == State.DEAD:
		return
	_begin_sequence()
	state = State.DEAD
	velocity = Vector2.ZERO
	_anim_lock = ""
	sprite.pause()


func show_death_flash(flash_enabled: bool) -> void:
	sprite.visible = true
	if flash_enabled:
		sprite.play("flash")
		sprite.modulate = Color.WHITE
	else:
		sprite.modulate = Color(1.0, 0.35, 0.3)   # Flash Effects OFF → red tint, no white flash.


func hide_body() -> void:
	sprite.visible = false


## Teleport to spawn and play the 3-frame materialise; control returns when it ends (0.18 s).
## on_done runs only if the sequence was not cancelled (restart / death / freeze / free).
func respawn_at(feet: Vector2, on_done: Callable = Callable()) -> void:
	var my_seq := _begin_sequence()
	state = State.RESPAWNING
	global_position = feet
	_clear_motion()
	sprite.play("respawn")
	_anim_tween = create_tween()
	_anim_tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_anim_tween.tween_interval(RESPAWN_FRAME_TIME * 3.0)
	_anim_tween.tween_callback(func() -> void:
		if my_seq != _seq or state != State.RESPAWNING:
			return
		state = State.ACTIVE
		sprite.play("idle")
		control_returned.emit()
		if on_done.is_valid():
			on_done.call())


## Instant reset used by the Restart button (no death, no animation). Cancels any running
## respawn / door / death sequence and clears every leftover animation state.
func reset_to(feet: Vector2) -> void:
	_begin_sequence()
	state = State.ACTIVE
	global_position = feet
	_clear_motion()
	_hurt_stale = STALE_HURT_FRAMES
	sprite.play("idle")


## Enter Door: snap to door centre, back-view fade (3 × 0.1 s), then entered_door / on_done.
func enter_door(door_feet: Vector2, on_done: Callable = Callable()) -> void:
	if state != State.ACTIVE:
		return
	var my_seq := _begin_sequence()
	state = State.DOOR
	velocity = Vector2.ZERO
	global_position = Vector2(door_feet.x, global_position.y)
	sprite.flip_h = false
	sprite.play("door")
	_anim_tween = create_tween()
	_anim_tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_anim_tween.tween_property(sprite, "modulate:a", 0.55, 0.1).set_delay(0.1)
	_anim_tween.tween_property(sprite, "modulate:a", 0.2, 0.1)
	_anim_tween.tween_callback(func() -> void:
		if my_seq != _seq:
			return
		entered_door.emit()
		if on_done.is_valid():
			on_done.call())


func freeze() -> void:
	_begin_sequence()
	state = State.FROZEN
	velocity = Vector2.ZERO


## True while a respawn / door tween is still running (tests, diagnostics).
func has_running_sequence() -> bool:
	return _anim_tween != null and _anim_tween.is_valid() and _anim_tween.is_running()


## New sequence: invalidates pending callbacks AND kills the running tween, so nothing stale can
## touch the sprite afterwards.
func _begin_sequence() -> int:
	_seq += 1
	if _anim_tween and _anim_tween.is_valid():
		_anim_tween.kill()
	_anim_tween = null
	return _seq


func _clear_motion() -> void:
	velocity = Vector2.ZERO
	_clear_wind()
	wind_frames = 0
	move_axis = 0.0
	if ride != null:
		ride.ride_reset(self)
	clear_pull()
	thrusting = false
	if _puffs:
		_puffs.clear()
	head_bumped = false
	x_lock_frames = 0
	facing = 1
	_coyote = 0.0
	_buffer = 0.0
	_air_frames = 0
	_press_age = NO_PRESS
	_jumping = false
	_cut_done = false
	_was_on_floor = true
	_land_timer = 0.0
	_fall_peak_y = global_position.y
	_anim_lock = ""
	_anim_lock_t = 0.0
	sprite.visible = true
	sprite.modulate = Color.WHITE
	sprite.flip_h = false
	sprite.speed_scale = 1.0
	flaps_used = 0
	flap_count = 0
	flight_dir = 0
	_auto_dir = 0
	_stand_runner()
	_auto_clock = 0
	auto_count = 0
	_end_hop()
	hop_count = 0
	bump_count = 0
	turnarounds = 0
	flight_regime2 = false
	_press_axis = 0
	_step_left = 0.0
	_flap_cd = 0.0
	_face_start()
	flip_count = 0
	orbit = null
	_clear_side()
	if grav_sign != 1:
		_set_grav_sign(1)      # the caller has just put the feet at the spawn: no shift
	reset_form()
