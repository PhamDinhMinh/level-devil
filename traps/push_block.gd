class_name PushBlock
extends TrapBase
## A solid terrain piece that NIB moves (Batch 04 engine component; reference L18 and L20 S4,
## docs/research/batch04_l18_measured.md). MovingBlock pushes Nib; this one is the other way round.
##   push        Nib beside it and holding toward it moves it at his run speed (push_speed > 0 replaces it). It stops
##               against other solids. push_dir ±1 limits the side it can be pushed to.
##   slide_decel 0 = it stops with Nib. > 0 = low friction: it keeps its speed and loses slide_decel pt/s every s.
##   jump_kick   a jump off its top shoves it the other way at this speed (needs slide_decel > 0 to slide on).
##   gravity     a block with nothing under its whole width falls and settles on what it meets; landing on Nib kills
##               (cause crush). floats = true: no gravity (a piece hanging over a void).
##   fall_slide  > 0: it also keeps moving the way it was pushed at this speed while it falls, until a side stops it
##               (reference L18 S1: the pillar foot settles flush with the far side of a wider pit).
##   creep_back  after creep_delay s untouched it creeps back to its start at this speed (0 = off).
##   vanish_after > 0: it is gone this many s after it was first touched.
##   flee        it runs ahead of a Nib who walks toward it on its level and is nearer than flee_gap, at his speed.
##   slot_x      ≥ 0: when its left edge reaches slot_x it locks there, waits slot_wait s, then moves by slot_offset
##               in slot_time s (a pillar that drops into a gap and plugs it). No push after that.
## The first push (or flight) fires the trap, so others can chain to it; `settled` and `slotted` are chain signals too.

signal settled(block: PushBlock)
signal slotted(block: PushBlock)

const CONTACT := 2.0            ## Nib this near a side face touches it (pt).
const SKIN := 0.5               ## The query shape is this much smaller on every side.
const HEAD := 6.0               ## A falling block whose bottom was this near the top of Nib's head lands on him.
const STEP := 0.5               ## A slide is cut into steps this long, so it drops into a pit exactly its width.

@export var block_rect := Rect2(384, 240, 48, 48)
@export var trigger_rect := Rect2()
@export_range(-1, 1) var push_dir := 0
@export var push_speed := 0.0
@export var slide_decel := 0.0
@export var jump_kick := 0.0
@export var floats := false
@export var gravity := 1800.0
@export var max_fall := 600.0
@export var fall_slide := 0.0
@export var creep_back := 0.0
@export var creep_delay := 0.5
@export var vanish_after := 0.0
@export var flee := false
@export var flee_gap := 60.0
@export var slot_x := -1.0
@export var slot_wait := 0.3
@export var slot_offset := Vector2.ZERO
@export var slot_time := 0.33
@export var despawn_y := 900.0
@export var behind_terrain := false

var body: AnimatableBody2D
var shape: CollisionShape2D
var offset := Vector2.ZERO
var vel := Vector2.ZERO
var touched := false
var falling := false
var locked := false             ## In its slot.
var gone := false
var crushed_count := 0
var _vis: BlockVisual
var _idle := 0.0
var _life := 0.0
var _was_riding := false
var _pushing := false           ## Nib is the pusher now: he walks into it freely and it stays at his front.
var _dir := 1


func _build() -> void:
	def_id = &"push_block"
	process_physics_priority = 1       # after Nib's own move: the block follows his front in the same frame
	body = AnimatableBody2D.new()
	body.name = "Block"
	body.collision_layer = 1 << 0
	body.collision_mask = 0
	body.sync_to_physics = false
	add_child(body)
	shape = CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = block_rect.size
	shape.shape = s
	shape.position = block_rect.get_center()
	body.add_child(shape)
	_vis = BlockVisual.new()
	_vis.rect = block_rect
	_vis.bleed_bottom = 0.0
	body.add_child(_vis)
	if behind_terrain:
		_vis.z_index = 0
	if trigger_rect.size != Vector2.ZERO:
		_add_zone(trigger_rect)


func _restore() -> void:
	offset = Vector2.ZERO
	vel = Vector2.ZERO
	touched = false
	falling = false
	locked = false
	gone = false
	_idle = 0.0
	_life = 0.0
	_was_riding = false
	_set_pushing(stage_player(), false)
	body.position = Vector2.ZERO
	body.visible = true
	shape.set_deferred("disabled", false)


func current_rect() -> Rect2:
	return Rect2(global_position + block_rect.position + offset, block_rect.size)


func _physics_process(delta: float) -> void:
	if body == null or not enabled or gone:
		return
	var p := stage_player()
	if p and not p.is_active():
		p = null
	if touched:
		_life += delta
		if vanish_after > 0.0 and _life >= vanish_after:
			_remove()
			return
	if locked or falling or p == null:
		_set_pushing(stage_player(), false)
	if locked:
		return
	if falling:
		_fall(delta, p)
		return
	var want := _push_axis(p, delta)
	var by_hand := want != 0
	_set_pushing(p, by_hand)
	if want == 0 and flee:
		want = _flee_axis(p)
	var riding := p != null and _is_riding(p)
	if want != 0:
		vel.x = want * _speed(p)
		_idle = 0.0
		_touch(p)
	elif jump_kick > 0.0 and _was_riding and p and p.velocity.y < -100.0 and absf(p.velocity.x) > 1.0:
		vel.x = -signf(p.velocity.x) * jump_kick
		_touch(p)
	elif slide_decel > 0.0:
		vel.x = move_toward(vel.x, 0.0, slide_decel * delta)
	else:
		vel.x = 0.0
	_was_riding = riding
	if by_hand:
		_push_with(p, want, delta)
	elif vel.x != 0.0:
		_shift(vel.x * delta)
	elif creep_back > 0.0 and touched and not riding:
		_idle += delta
		if _idle >= creep_delay and offset.x != 0.0:
			_shift(clampf(-offset.x, -creep_back * delta, creep_back * delta))
	if not locked and not falling and _unsupported():
		_drop()


func _unsupported() -> bool:
	return not floats and _free(Vector2(0, 2.0)) >= 1.0


func _drop() -> void:
	falling = true
	vel = Vector2(_dir * fall_slide, 0.0)


## While he pushes, Nib's own move ignores the block; the block then goes to his front edge (or on at push_speed), and
## he is put back behind it when something stops it. So the pair moves at his speed with no gap and no jitter.
func _push_with(p: Player, want: int, delta: float) -> void:
	var dx := -_side_gap(p, want)
	if push_speed > 0.0:
		dx = push_speed * delta
	elif dx <= 0.0:
		p.velocity.x = vel.x        # first contact: the stop against its side must not brake him
		return
	_shift(want * dx)
	var over := -_side_gap(p, want)
	if over > 0.0:
		p.global_position.x -= want * over
		if push_speed <= 0.0:
			p.velocity.x = 0.0


func _side_gap(p: Player, dir: int) -> float:
	var r := current_rect()
	var f := p.feet_rect()
	return r.position.x - f.end.x if dir > 0 else f.position.x - r.end.x


func _set_pushing(p: Player, on: bool) -> void:
	if on == _pushing or p == null:
		return
	_pushing = on
	if on:
		p.add_collision_exception_with(body)
	else:
		p.remove_collision_exception_with(body)


func _speed(p: Player) -> float:
	if push_speed > 0.0:
		return push_speed
	return p.rule_run_speed if p.rule_run_speed > 0.0 else p.tuning.run_speed


## The side Nib holds (movement direction, control rules applied), 0 = none.
func _held(p: Player) -> int:
	if not p.input_enabled:
		return 0
	var a := Input.get_axis("move_left", "move_right") * (-1.0 if p.reverse_x else 1.0)
	return 0 if absf(a) < 0.01 else (1 if a > 0.0 else -1)


## Nib stands on the block's level (their heights overlap by more than a step).
func _level_with(p: Player) -> bool:
	var r := current_rect()
	var f := p.feet_rect()
	return f.end.y > r.position.y + 4.0 and f.position.y < r.end.y - 4.0


func _push_axis(p: Player, delta: float) -> int:
	if p == null or not p.is_on_floor() or not _level_with(p):
		return 0
	var h := _held(p)
	if h == 0 or (push_dir != 0 and h != push_dir):
		return 0
	var gap := _side_gap(p, h)
	return h if gap > -CONTACT - _speed(p) * delta and gap < CONTACT else 0


func _flee_axis(p: Player) -> int:
	if p == null or not p.is_on_floor() or not _level_with(p):
		return 0
	var h := _held(p)
	var gap := _side_gap(p, h)
	return h if h != 0 and gap > -CONTACT and gap < flee_gap else 0


func _is_riding(p: Player) -> bool:
	var r := current_rect()
	var f := p.feet_rect()
	return p.is_on_floor() and absf(f.end.y - r.position.y) <= 2.0 and f.end.x > r.position.x + 1.0 and f.position.x < r.end.x - 1.0


## Share (0..1) of `motion` the block can make before it meets another solid.
func _free(motion: Vector2) -> float:
	var q := PhysicsShapeQueryParameters2D.new()
	var s := RectangleShape2D.new()
	s.size = block_rect.size - Vector2(SKIN, SKIN) * 2.0
	q.shape = s
	q.transform = Transform2D(0.0, current_rect().get_center())
	q.motion = motion
	q.collision_mask = 1 << 0
	q.exclude = [body.get_rid()]
	return get_world_2d().direct_space_state.cast_motion(q)[0]


func _shift(dx: float) -> void:
	_dir = 1 if dx > 0.0 else -1
	var lead := dx + _dir * SKIN
	var k := _free(Vector2(lead, 0))
	if k < 1.0:
		dx = _dir * maxf(0.0, absf(lead) * k - SKIN)
		vel.x = 0.0
	var left := absf(dx)
	while left > 0.0:
		var step := minf(left, STEP)
		left -= step
		var before := block_rect.position.x + offset.x
		offset.x += _dir * step
		var after := before + _dir * step
		if slot_x >= 0.0 and minf(before, after) <= slot_x and maxf(before, after) >= slot_x:
			offset.x = slot_x - block_rect.position.x
			body.position = offset
			_lock()
			return
		if _unsupported():
			_drop()
			break
	body.position = offset


func _lock() -> void:
	locked = true
	vel = Vector2.ZERO
	var g := _gen
	var t := _tween()
	t.tween_interval(slot_wait)
	t.tween_method(func(v: Vector2) -> void:
		offset = v
		body.position = v, offset, offset + slot_offset, maxf(0.01, slot_time)).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(func() -> void:
		if g == _gen:
			slotted.emit(self)
			_set_state(State.AFTER))


func _fall(delta: float, p: Player) -> void:
	if vel.x != 0.0:
		var lead := vel.x * delta + signf(vel.x) * SKIN
		var kx := _free(Vector2(lead, 0))
		offset.x += signf(vel.x) * maxf(0.0, absf(lead) * kx - SKIN)
		if kx < 1.0:
			vel.x = 0.0
			offset.x = roundf(offset.x + block_rect.position.x) - block_rect.position.x
	var bottom := current_rect().end.y
	vel.y = minf(vel.y + gravity * delta, max_fall)
	var d := vel.y * delta
	var k := _free(Vector2(0, d + SKIN))
	if k < 1.0:
		d = maxf(0.0, (d + SKIN) * k - SKIN)
	offset.y += d
	body.position = offset
	if p and current_rect().grow(-1.0).intersects(p.feet_rect()):
		var f := p.feet_rect()
		if bottom <= f.position.y + HEAD:
			crushed_count += 1
			p.die(&"crush")                # it came down on his head
		else:                              # it falls past him: he stays beside it
			var side := 1 if f.get_center().x < current_rect().get_center().x else -1
			p.global_position.x -= side * maxf(0.0, -_side_gap(p, side))
	if k < 1.0:
		offset = (offset + block_rect.position).round() - block_rect.position   # flush with what it landed on
		body.position = offset
		falling = false
		vel = Vector2.ZERO
		settled.emit(self)
	elif current_rect().position.y > despawn_y:
		_remove()


func _remove() -> void:
	gone = true
	body.visible = false
	shape.set_deferred("disabled", true)
	if state != State.AFTER:
		_set_state(State.AFTER)


func _touch(p: Player) -> void:
	if touched:
		return
	touched = true
	fire(p)


func _on_trigger(_player: Player) -> void:
	_cue("trap")


func solid_rects() -> Array[Rect2]:
	return [Rect2(block_rect.position + position, block_rect.size)]


func dynamic_reach() -> bool:
	return true
