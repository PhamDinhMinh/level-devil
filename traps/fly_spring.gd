extends TrapBase
## Batch 16 (Level 050 (built as 046) stage 3; reference L46 S3, docs/research/batch16_l46_measured.md R46-3-1…4): one spring of a tower of springs. It throws
## like the Spring interactable (landing on it, not cut by letting go of Jump). A stage uses many of them; they know each other as siblings.
##   top          the middle of its upper edge (stage coords), where his feet land
##   seat         what it sits on: FLOOR nothing of its own; BLOCK a 48 × 48 piece of terrain; PLATE a thin plate in the air, open from below
##   launch       upward speed (pt/s, negative = up); 0 = tuning.spring_velocity
##   look_speed   > 0: it also throws him the way he is looking (Player.facing), at that speed for look_frames; then he steers again
##   once         after a throw it stays down until he has touched something else: another spring or any ground beside it. Down it is a step, no spring
##   turn_to      ±1 (BLOCK only): after a throw the block turns a quarter to that side in TURN s. Its top is bare then, and the spring throws
##                whoever touches it sideways (`side_throw`: x away from the block, y up; side_frames without steering). Then it turns back
##   drift        pt/s sideways from the moment Nib has control; past the ends of `span` it comes in at the other one
##   row          springs of one row turn round together whenever he bounces on one of them ("" = never)
##   opens_with   not there until one of these traps triggers; then it comes out of the ground in OPEN s
## Fires on every throw (`triggered`), as often as he likes. Harmless.

const Self := preload("res://traps/fly_spring.gd")

enum Seat { FLOOR, BLOCK, PLATE }

const SIZE := Vector2(24, 18)
const LOW := 12.0               ## Its height when it is down.
const CELL := 48.0
const TURN := 0.25
const OPEN := 0.2
const REST := 0.15              ## No second throw within this time.

@export var top := Vector2(400, 300)
@export var seat: Seat = Seat.BLOCK
@export var launch := 0.0
@export var look_speed := 0.0
@export var look_frames := 14
@export var once := false
@export_range(-1, 1) var turn_to := 0
@export var side_throw := Vector2(640, -950)
@export var side_frames := 26
@export var drift := 0.0
@export var span := Vector2.ZERO
@export var row := &""
@export var opens_with: Array[NodePath] = []

var body: AnimatableBody2D
var pad: CollisionShape2D
var sprite: Sprite2D
var down := false               ## `once`: it has thrown him and waits for him to touch something else.
var sideways := false
var here := true                ## opens_with: it has come out.
var at := Vector2.ZERO          ## `top` now.
var way := 1
var _vis: BlockVisual
var _going := false             ## drift: he has had control in this life, so every life begins the same.
var _cool := 0.0
var _pop := 0.0
var _angle := 0.0               ## Degrees.


func _build() -> void:
	def_id = &"fly_spring"
	body = AnimatableBody2D.new()
	body.name = "Body"
	body.collision_layer = 1 << 5 if seat == Seat.PLATE else 1 << 0
	body.collision_mask = 0
	body.sync_to_physics = false
	add_child(body)
	pad = _shape(SIZE, seat == Seat.PLATE)
	if seat != Seat.FLOOR:
		var under := _shape(Vector2(CELL, CELL if seat == Seat.BLOCK else 6.0), seat == Seat.PLATE)
		under.position = Vector2(0, 0 if seat == Seat.BLOCK else SIZE.y - _pivot().y + 3.0)
		_vis = BlockVisual.new()
		_vis.rect = _seat_rect()
		_vis.bleed_bottom = 0.0
		_vis.bleed_moving = false
		if seat == Seat.PLATE:
			_vis.look = BlockVisual.Look.LINE
		add_child(_vis)
		if seat == Seat.PLATE:
			_vis.z_index = 0        # after add_child: BlockVisual._ready sets z 1
	sprite = Sprite2D.new()
	sprite.centered = false
	sprite.scale = Vector2(3, 3)
	body.add_child(sprite)


func _shape(size: Vector2, open_below: bool) -> CollisionShape2D:
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = size
	cs.shape = r
	cs.one_way_collision = open_below
	cs.one_way_collision_margin = 4.0
	body.add_child(cs)
	return cs


## From the middle of the body to `top`, downwards: a block turns about its own middle.
func _pivot() -> Vector2:
	return Vector2(0, SIZE.y + CELL / 2.0) if seat == Seat.BLOCK else Vector2.ZERO


func _seat_rect() -> Rect2:
	return Rect2(top + Vector2(-CELL / 2.0, SIZE.y), Vector2(CELL, CELL if seat == Seat.BLOCK else 6.0))


func _restore() -> void:
	at = top
	way = 1
	_going = false
	down = false
	sideways = false
	_cool = 0.0
	_pop = 0.0
	_angle = 0.0
	here = opens_with.is_empty()
	body.visible = here
	pad.set_deferred("disabled", not here)
	_fit()
	_place()


func _connect_chain() -> void:
	super()
	for p in opens_with:
		var t := get_node_or_null(p) as TrapBase
		if t and not t.triggered.is_connected(_open):
			t.triggered.connect(_open)


func _open(_t: TrapBase) -> void:
	if here:
		return
	here = true
	_cue("trap")
	body.visible = true
	body.z_index = -1               # out of the ground, behind it
	var t := _tween()
	t.tween_method(func(k: float) -> void:
		at = top + Vector2(0, SIZE.y * (1.0 - k))
		_place(), 0.0, 1.0, OPEN)
	t.tween_callback(func() -> void:
		body.z_index = 0
		pad.set_deferred("disabled", false))


## The spring at its height now, up or down.
func _fit() -> void:
	var h := LOW if down else SIZE.y
	(pad.shape as RectangleShape2D).size = Vector2(SIZE.x, h)
	pad.position = Vector2(0, SIZE.y - h / 2.0) - _pivot()
	sprite.texture = Spring.TEX_PRESSED if down or _pop > 0.0 else Spring.TEX
	sprite.position = Vector2(-SIZE.x / 2.0, 0) - _pivot()


func _place() -> void:
	body.position = at + _pivot()
	body.rotation = deg_to_rad(_angle)
	if _vis:
		var mid := top + _pivot()
		_vis.transform = Transform2D(body.rotation, body.position - mid.rotated(body.rotation))


## The spring itself, stage coords.
func pad_rect() -> Rect2:
	if sideways:
		var mid := at + _pivot()
		return Rect2(mid + Vector2(CELL / 2.0 if turn_to > 0 else -CELL / 2.0 - SIZE.y, -SIZE.x / 2.0), Vector2(SIZE.y, SIZE.x))
	var h := LOW if down else SIZE.y
	return Rect2(at + Vector2(-SIZE.x / 2.0, SIZE.y - h), Vector2(SIZE.x, h))


func is_standing_on(p: Player) -> bool:
	var feet := to_local(p.global_position)
	var r := pad_rect()
	return p.is_on_floor() and absf(feet.y - r.position.y) <= 2.0 and absf(feet.x - r.get_center().x) < SIZE.x / 2.0 + p.tuning.collider_size.x / 2.0 + 1.5


func _physics_process(delta: float) -> void:
	var p := stage_player()
	if not _going and p and p.is_active() and p.input_enabled:
		_going = true
	if drift != 0.0 and _going:
		at.x += drift * way * delta
		var wide := span.y - span.x
		if wide > 0.0:
			at.x = span.x + fposmod(at.x - span.x, wide)
		_place()
	_cool -= delta
	if _pop > 0.0:
		_pop -= delta
		if _pop <= 0.0:
			_fit()
	if not here or not enabled or pad.disabled or p == null or not p.is_active() or _cool > 0.0:
		return
	if sideways:
		if _angle == 90.0 * turn_to:
			var b := p.feet_rect()
			b.position = to_local(b.position)
			if pad_rect().grow(2.0).intersects(b):
				_throw_aside(p)
		return
	if _angle != 0.0:
		return
	var on := is_standing_on(p)
	if down:
		if p.is_on_floor() and not on:
			get_up()
		return
	if on:
		_throw(p)


func _throw(p: Player) -> void:
	p.launch(launch if launch != 0.0 else p.tuning.spring_velocity)
	if look_speed > 0.0:
		p.push_x(look_speed * p.facing, look_frames)
	down = once
	_thrown(p)
	if row != &"":
		for s in _others():
			if s.row == row:
				s.way = -s.way
		way = -way
	if turn_to != 0:
		_turn(90.0 * turn_to)


func _throw_aside(p: Player) -> void:
	var deep := maxf(0.0, to_local(p.global_position).y - pad_rect().position.y)       # to the same height, wherever he touches it
	p.launch(-sqrt(side_throw.y * side_throw.y + 2.0 * p.tuning.gravity * deep))
	p.push_x(side_throw.x * turn_to, side_frames)
	p.facing = turn_to
	_thrown(p)
	_turn(0.0)


func _thrown(p: Player) -> void:
	_cool = REST
	_pop = 0.1
	_fit()
	Audio.play("spring")
	for s in _others():
		s.get_up()
	fire(p)


func _turn(to: float) -> void:
	sideways = to != 0.0
	var t := _tween()
	t.tween_method(func(a: float) -> void:
		_angle = a
		_place(), _angle, to, TURN)


func get_up() -> void:
	if down:
		down = false
		_fit()


func _others() -> Array:
	return get_parent().get_children().filter(func(n: Node) -> bool: return n != self and n is Self)


func _on_trigger(_p: Player) -> void:
	_set_state(State.BEFORE)


func can_hurt() -> bool:
	return false


## A tower of springs that move, turn and throw sideways is beyond the static route estimate: suite 19 plays it.
func dynamic_reach() -> bool:
	return true


func solid_rects() -> Array[Rect2]:
	if not opens_with.is_empty() or seat == Seat.PLATE:
		return []
	var out: Array[Rect2] = [Rect2(top - Vector2(SIZE.x / 2.0, 0), SIZE)]
	if seat == Seat.BLOCK:
		out.append(_seat_rect())
	return out


func floor_only_rects() -> Array[Rect2]:
	return [_seat_rect()] if seat == Seat.PLATE else ([] as Array[Rect2])


func spring_rects() -> Array[Rect2]:
	return [Rect2(top - Vector2(SIZE.x / 2.0, 0), SIZE)] if opens_with.is_empty() and seat != Seat.PLATE else ([] as Array[Rect2])


func trigger_rects() -> Array[Rect2]:
	return []
