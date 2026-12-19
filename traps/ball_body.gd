class_name BallBody
extends TrapBase
## Ball body (Batch 04 engine component; reference L17, docs/research/batch04_l17_measured.md). A solid disc in the
## terrain material: its top and sides are solid, Nib can stand on it and is carried, and it kills (cause crush)
## when it comes down on him. Positions are trap-local = stage coords and always the disc CENTRE.
##
##   mode STILL    rests at `center`.
##        FOLLOW   tracks Nib's x (follow_speed, follow_lag, clamped to range_x) at `center`.y with a vertical bob.
##                 Once FIRED (its support is gone) it drops on a Nib who is slower than still_speed for
##                 still_time s, lands on floor_y, rests rest_time s and goes back up at rise_speed (L17 S1).
##        PISTON   a ball under gravity on a clock, independent of Nib: floor_y → apex_y → floor_y every `period` s.
##                 phase 0..1 = where in the bounce a life starts (0 = on the floor, 0.5 = at the apex) (L17 S3, S5).
##        BOUNCE   the PISTON height plus a sideways speed vx, reflected at range_x; balls that share a peer_group
##                 also bounce off each other: they swap vx when they meet (L17 S4).
##        DROP     rests at `center` (above the room) until fired, falls with `gravity` to floor_y, then bounces in
##                 place: apex_y, `period` (L17 S2).
##   start_on_control   the clock waits until Nib has control, so every life has the same phase relative to him.
##   start_on_fire      PISTON / BOUNCE: at rest until fired, then the clock starts at `phase` (L17 S4: the door's launch).
##   exit_path          a MovingExit whose door this ball carries once fired (its feet = the ball's bottom); with
##                      solid = false the ball itself is neither seen nor felt: a door that bounces like a ball.
##   enter_from         FOLLOW + start_hidden: where the ball appears when it fires; it then goes to its height at
##                      rise_speed (it comes in from above the room). Vector2.INF (default) = it appears at `center`.
##   behind_terrain     drawn behind the terrain (a ball that comes through a ceiling).
## floor_y / apex_y are heights of the ball's BOTTOM (the surface it lands on, the bottom at the top of a bounce).
## landed_on_floor is emitted at every floor hit (a chain: fire_signal = "landed_on_floor", fire_count = n).

signal landed_on_floor(ball: BallBody, count: int)

enum Mode { STILL, FOLLOW, PISTON, BOUNCE, DROP }

const TOUCH := 1.0              ## Overlap (pt) that counts as contact.

@export var mode: Mode = Mode.STILL
@export var center := Vector2(400, 200)
@export var radius := 48.0
@export var trigger_rect := Rect2()
@export var start_hidden := false
@export var start_on_control := true
@export var start_on_fire := false
@export var exit_path: NodePath
@export var solid := true
@export var floor_y := 576.0
@export var apex_y := 200.0
@export var period := 3.0
@export_range(0.0, 1.0) var phase := 0.0
@export var vx := 0.0
@export var range_x := Vector2(48, 1248)     ## The ball's edges stay inside this x range.
@export var peer_group: StringName = &""
@export var gravity := 1800.0
@export var follow_speed := 260.0
@export var follow_lag := 0.0
@export var bob_height := 0.0
@export var bob_period := 2.0
@export var still_speed := 20.0
@export var still_time := 0.5
@export var rest_time := 0.5
@export var rise_speed := 200.0
@export var enter_from := Vector2.INF
@export var behind_terrain := false

var body: AnimatableBody2D
var shape: CollisionShape2D
var art: BallArt
var pos := Vector2.ZERO
var velocity := Vector2.ZERO    ## Motion of the last frame (pt/s).
var hits := 0                   ## Floor hits this life.
var crushed_count := 0
var _t := 0.0
var _vx := 0.0
var _vy := 0.0
var _still := 0.0
var _rest := 0.0
var _phase_now := 0             ## FOLLOW: 0 follow, 1 fall, 2 rest, 3 rise. DROP: 0 wait, 1 fall, 2 bounce.
var _await_control := false
var _trail: Array[float] = []   ## FOLLOW: Nib's x of the last follow_lag s.
var _hidden := false
var _rider := false             ## Nib stood on it last frame.
var _missed := 0                ## Frames in a row its top came up into a falling Nib and the engine saw no landing.


## Flat disc in the terrain colours: body, a mint cap on the upper arc, a dark-teal edge (no texture, no tell).
class BallArt extends Node2D:
	var r := 48.0

	func _draw() -> void:
		# One body colour inside the terrain edge, as the reference's plain balls. No light cap on top (owner's
		# Manual QA 2026-12-19): the walkable-surface colour told the player at a glance that a ball can be stood on.
		draw_circle(Vector2.ZERO, r, SunsetMint.EDGE)
		draw_circle(Vector2.ZERO, r - 3.0, SunsetMint.BODY)


func _build() -> void:
	def_id = &"ball_body"
	body = AnimatableBody2D.new()
	body.name = "Ball"
	body.collision_layer = 1 << 0
	body.collision_mask = 0
	body.sync_to_physics = false       # moved here; the engine carries a rider
	body.position = _start()           # before it enters the tree: from (0, 0) a giant ball would push Nib as the stage loads
	add_child(body)
	shape = CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = radius
	shape.shape = c
	body.add_child(shape)
	art = BallArt.new()
	art.name = "Art"
	art.r = radius
	art.z_index = 0 if behind_terrain else 1
	art.visible = solid
	body.add_child(art)
	if not solid:
		body.collision_layer = 0
	if peer_group != &"":
		add_to_group(peer_group)
	if trigger_rect.size != Vector2.ZERO:
		_add_zone(trigger_rect)


func _restore() -> void:
	_t = 0.0
	_vx = vx
	_vy = 0.0
	_still = 0.0
	_rest = 0.0
	_phase_now = 0
	_trail.clear()
	_rider = false
	_missed = 0
	hits = 0
	velocity = Vector2.ZERO
	_await_control = start_on_control
	pos = _start()
	body.position = pos
	_set_hidden(start_hidden)


func _start() -> Vector2:
	return Vector2(center.x, _clock_y(phase)) if mode == Mode.PISTON or mode == Mode.BOUNCE else center


func _set_hidden(h: bool) -> void:
	_hidden = h
	body.visible = not h
	shape.set_deferred("disabled", h)


func _on_trigger(_player: Player) -> void:
	_cue("trap")
	if _hidden:
		_set_hidden(false)
	if mode == Mode.FOLLOW and enter_from.is_finite():
		pos = enter_from
		body.position = pos
		_phase_now = 3
	if mode == Mode.DROP:
		_phase_now = 1
	elif mode != Mode.FOLLOW:
		_await_control = false
		_set_state(State.AFTER)


## Centre height at bounce progress u (0 = floor hit, 0.5 = apex): a ball under constant gravity.
func _clock_y(u: float) -> float:
	var k := fposmod(u, 1.0)
	return floor_y - radius - (floor_y - apex_y) * 4.0 * k * (1.0 - k)


func _physics_process(delta: float) -> void:
	if body == null or not enabled:
		return
	var p := _player()
	if _await_control:
		if p == null or not p.input_enabled:
			return
		_await_control = false
	if _hidden or (start_on_fire and state == State.BEFORE):
		return
	var was := pos
	match mode:
		Mode.FOLLOW: _follow(delta, p)
		Mode.PISTON: _clock(delta)
		Mode.BOUNCE:
			_clock(delta)
			_sideways(delta)
		Mode.DROP: _drop(delta)
	velocity = (pos - was) / delta
	body.position = pos
	if p and solid:
		_keep_rider(p)
	if not exit_path.is_empty():
		var ex := get_node_or_null(exit_path) as MovingExit
		if ex:
			ex.door.position = ex.to_local(to_global(pos + Vector2(0, radius)))
	if p and solid and pos != was:
		_touch(p, pos - was)


func _clock(delta: float) -> void:
	var a := _t / period + phase
	_t += delta
	var b := _t / period + phase
	pos.y = _clock_y(b)
	if floorf(b) > floorf(a):
		_hit()


func _hit() -> void:
	hits += 1
	landed_on_floor.emit(self, hits)


func _sideways(delta: float) -> void:
	pos.x += _vx * delta
	if pos.x - radius < range_x.x:
		pos.x = range_x.x + radius
		_vx = absf(_vx)
	elif pos.x + radius > range_x.y:
		pos.x = range_x.y - radius
		_vx = -absf(_vx)
	if peer_group == &"":
		return
	for n in get_tree().get_nodes_in_group(peer_group):
		var o := n as BallBody
		# each pair is solved once per frame, by its first ball, and only while the two approach each other
		if o == null or o == self or o.get_index() < get_index() or o.stage_node() != stage_node():
			continue
		var d := o.pos - pos
		if d.length() < radius + o.radius and (o._vx - _vx) * d.x < 0.0:
			var v := _vx
			_vx = o._vx
			o._vx = v


func _drop(delta: float) -> void:
	if _phase_now == 1:
		_vy += gravity * delta
		pos.y += _vy * delta
		if pos.y >= floor_y - radius:
			pos.y = floor_y - radius
			_phase_now = 2
			_t = 0.0
			_hit()
			_set_state(State.AFTER)
	elif _phase_now == 2:
		var a := _t / period
		_t += delta
		pos.y = _clock_y(_t / period)
		if floorf(_t / period) > floorf(a):
			_hit()


func _follow(delta: float, p: Player) -> void:
	_t += delta
	if _phase_now == 1:
		_vy += gravity * delta
		pos.y += _vy * delta
		if pos.y >= floor_y - radius:
			pos.y = floor_y - radius
			_phase_now = 2
			_rest = 0.0
			_hit()
		return
	if _phase_now == 2:
		_rest += delta
		if _rest >= rest_time:
			_phase_now = 3
		return
	var home := center.y + bob_height * 0.5 * (1.0 - cos(TAU * _t / maxf(bob_period, 0.01)))
	if _phase_now == 3:
		pos.y = move_toward(pos.y, home, rise_speed * delta)
		if is_equal_approx(pos.y, home):
			_phase_now = 0
			_still = 0.0
		return
	pos.y = home
	if p == null:
		return
	_trail.append(to_local(p.global_position).x)
	var keep := int(round(follow_lag * 60.0))
	while _trail.size() > keep + 1:
		_trail.pop_front()
	var want := clampf(_trail[0], range_x.x + radius, range_x.y - radius)
	pos.x = move_toward(pos.x, want, follow_speed * delta)
	if state == State.BEFORE:
		return                              # still supported: it follows but cannot drop
	_still = _still + delta if absf(p.velocity.x) < still_speed and p.is_on_floor() else 0.0
	if _still >= still_time:
		_vy = 0.0
		_phase_now = 1


## A ball that turns from falling to rising would toss its rider a few pt up, so he could not jump there. He stays on
## it unless he jumps or leaves its top.
func _keep_rider(p: Player) -> void:
	if _on_top(p):
		_rider = true
	elif _rider:
		var c := to_global(pos)
		var gap := c.y - sqrt(maxf(0.0, radius * radius - pow(p.global_position.x - c.x, 2.0))) - p.global_position.y
		if Engine.get_physics_frames() - p.last_jump_frame <= 2 or absf(p.global_position.x - c.x) > radius or absf(gap) > 10.0 + absf(velocity.y) / 60.0:
			_rider = false
		else:
			p.hold_footing()
			p.velocity.y = 0.0      # neither tossed up at the bounce nor sinking into a ball that rises faster than he falls


## Contact after a move of d. Above the centre Nib rides (the engine carries him; here he is only lifted out of an
## overlap). Below it a ball that comes down kills; a ball that moves sideways pushes him, or crushes on a wall.
func _touch(p: Player, d: Vector2) -> void:
	var f := p.feet_rect()
	var c := to_global(pos)
	var near_pt := Vector2(clampf(c.x, f.position.x, f.end.x), clampf(c.y, f.position.y, f.end.y))
	var gap := near_pt.distance_to(c)
	if gap >= radius - TOUCH:
		_missed = 0
		return
	if f.get_center().y > c.y and d.y > 0.0:
		crushed_count += 1
		p.die(&"crush")
		return
	var push := Vector2.ZERO
	if f.end.y <= c.y:
		var off := near_pt.x - c.x
		if absf(off) < radius * 0.7:       # the part of the top he can stand on: straight up onto it
			push.y = c.y - sqrt(radius * radius - off * off) - f.end.y
			_missed = 0 if p.has_footing() or p.velocity.y < 0.0 else _missed + 1
			if _missed >= 2:               # a top that outruns the floor snap: he has landed, the engine missed it
				_rider = true
				p.hold_footing()
				p.velocity.y = 0.0
		else:                              # its flank: off it the short way
			push = (near_pt - c).normalized() * (radius - gap)
	else:
		push.x = (radius - gap) * (1.0 if f.get_center().x >= c.x else -1.0)
	p.add_collision_exception_with(body)
	var col := p.move_and_collide(push, true)
	p.remove_collision_exception_with(body)
	if col == null:
		p.global_position += push
	else:
		crushed_count += 1
		p.die(&"crush")


func _player() -> Player:
	var p := stage_player()
	return p if p and p.is_active() else null


func is_ridden_by(p: Player) -> bool:
	return _rider or _on_top(p)


func _on_top(p: Player) -> bool:
	var f := p.feet_rect()
	var c := to_global(pos)
	return p.is_on_floor() and absf(p.global_position.x - c.x) <= radius and f.end.y <= c.y and f.end.y >= c.y - radius - 5.0


## A ball's height changes all the time: the static reachability estimate has no model for it.
func dynamic_reach() -> bool:
	return true


func _draw() -> void:
	super()
	if Game.debug_overlay:
		draw_line(Vector2(center.x, apex_y), Vector2(center.x, floor_y), UiTheme.C.red, 1.0)
