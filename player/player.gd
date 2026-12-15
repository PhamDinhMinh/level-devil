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
signal controls_changed     ## A ControlRule changed reverse_x / jump_mode / jump_scale.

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
## Phase 4.2 Body Rule (traps/body_dome.gd): per-stage body form. Defaults are neutral, so the
## global PlayerTuning (P-S2) is unchanged; a death, respawn or Restart puts the form back to normal.
var body_scale := Vector2.ONE   ## Collider, hurtbox and sprite scale around the feet.
var form_run := 1.0             ## × run_speed
var form_jump := 1.0            ## × jump_velocity
var form_gravity := 1.0         ## × gravity
var form_fall := 1.0            ## × max_fall_speed (slow fall < 1)
var form_changes := 0           ## Number of form changes this life (tests, validators).


func _ready() -> void:
	collision_layer = 1 << 1                    # L2 Player
	collision_mask = (1 << 0) | (1 << 5)        # L1 World + L6 OneWay
	floor_snap_length = 6.0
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
	shape.position = Vector2(0, -cs.y / 2.0)
	(hurt_shape.shape as RectangleShape2D).size = hs
	hurt_shape.position = Vector2(0, -hs.y / 2.0 - 1.5 * body_scale.y)
	if sprite:
		sprite.scale = ART_SCALE * body_scale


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
	return Rect2(global_position.x - s.x / 2.0, global_position.y - s.y, s.x, s.y)


func _physics_process(delta: float) -> void:
	if state != State.ACTIVE:
		return
	var axis := Input.get_axis("move_left", "move_right") if input_enabled else 0.0
	if reverse_x:
		axis = -axis
	if x_lock_frames > 0:
		# W01-002: a ControlRule flip impulse owns velocity.x for a few frames (push_x).
		x_lock_frames -= 1
		axis = 0.0
	else:
		# Horizontal: accelerate toward target, decelerate faster (spec accel 0.06 s / decel 0.04 s).
		var run := tuning.run_speed * form_run
		var target := axis * run
		var accelerating := absf(target) > 0.01 and (signf(target) == signf(velocity.x) or is_zero_approx(velocity.x))
		var reversing := absf(target) > 0.01 and not accelerating
		if reversing and tuning.instant_turn:
			velocity.x = target
		else:
			var rate := run / (tuning.accel_time if accelerating else tuning.decel_time)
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
	if press_ok and grounded_ok:
		_do_jump(tuning.jump_velocity * jump_scale * form_jump, true)
	# Variable jump height: releasing while rising multiplies vy once.
	if _jumping and not _cut_done and velocity.y < 0.0 and not (input_enabled and Input.is_action_pressed("jump")):
		velocity.y *= tuning.jump_cut
		_cut_done = true
	# Gravity split around the move (exact for constant acceleration → apex = v²/2g).
	var g := tuning.gravity * form_gravity
	var fall_cap := tuning.max_fall_speed * form_fall
	velocity.y = minf(velocity.y + g * delta * 0.5, fall_cap)
	move_and_slide()
	velocity.y = minf(velocity.y + g * delta * 0.5, fall_cap)
	if is_on_floor() and velocity.y > 0.0:
		velocity.y = 0.0
	if is_on_ceiling() and velocity.y < 0.0:
		velocity.y = 0.0
	on_floor = is_on_floor()
	if not on_floor:
		_fall_peak_y = minf(_fall_peak_y, global_position.y) if not _was_on_floor else global_position.y
	if on_floor and not _was_on_floor:
		_land_timer = tuning.land_anim_time
		if global_position.y - _fall_peak_y > 20.0:
			Audio.play("land")
		last_land_frame = Engine.get_physics_frames()
		landed.emit()
	_was_on_floor = on_floor
	if absf(axis) > 0.01:
		facing = 1 if axis > 0.0 else -1
	if global_position.y > kill_y:
		die(&"fall")
		return
	_check_hazards()
	if state != State.ACTIVE:
		return
	_update_anim(delta)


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


## ControlRule entry point. Emits controls_changed only when something actually changed.
func set_controls(rev: bool, mode: JumpMode, scale: float) -> void:
	if rev == reverse_x and mode == jump_mode and is_equal_approx(scale, jump_scale):
		return
	reverse_x = rev
	jump_mode = mode
	jump_scale = scale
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
	for a in hurtbox.get_overlapping_areas():
		if a is Hazard and a.active:
			die(&"hazard")
			return


func _update_anim(delta: float) -> void:
	sprite.flip_h = facing < 0
	if _anim_lock != "":
		_anim_lock_t -= delta
		if _anim_lock_t > 0.0:
			return
		_anim_lock = ""
	_land_timer -= delta
	var a := "idle"
	if not is_on_floor():
		a = "jump" if velocity.y < 0.0 else "fall"
	elif _land_timer > 0.0:
		a = "land"
	elif absf(velocity.x) > 8.0:
		a = "run"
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


## Single entry point for death. Re-entrant calls are ignored (no double counting).
func die(cause: StringName) -> void:
	if state != State.ACTIVE:
		return
	_begin_sequence()
	state = State.DEAD
	velocity = Vector2.ZERO
	_anim_lock = ""
	died.emit(cause)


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
	reset_form()
