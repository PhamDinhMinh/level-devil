class_name Walker
extends TrapBase
## Batch 12 (reference L42, docs/research/batch12_l42_measured.md): a small block of ground with eyes and two legs that goes its own way. It does not
## hurt anybody (but see kills): it is a step, a wall, a clock, and it presses buttons.
##   rect          its place at the start of a life (stage coords), its feet on the ground
##   dir, speed    the way it goes and how fast (pt/s). It stands until it fires (trigger_rect, fire_with ...); awake = it walks from the start
##   turns         true = it turns round at a wall; false = it stands there. Over an edge it always walks on and falls (gravity, max_fall)
##   push_against  Nib runs into it from the front: it goes back with him at this speed. 0 = his own run speed, −1 = that less its own speed
##   push_along    the same from behind. Two of them one behind the other cannot be pushed: they walk on and take him along
##   carry         who stands on it goes along; false = it walks away under him
##   shove         a Nib who stands in its way: −1 = it walks on and takes him along, 0 = he stops it, > 0 = it gets on at this speed
##   pace_with     traps that set another speed when they fire (pace_speeds; negative = it turns round for good and goes the other way, 0 = it stands),
##                 the last one counts. pace_push: push_against from then on (empty = unchanged). pace_hop: it hops this high, startled
##   size_with     traps that make it bigger: from the i-th on it grows to sizes[i] in grow_time s, about its middle, its feet on the ground; a wall
##                 beside it moves it over
##   presses       traps it fires by walking into their trigger_rect, as Nib does
##   kills         stage 5: it looks the same and touching it kills. It is no longer solid, so there is no pushing and no standing on it
##   copies        it rises and falls with every jump of his as long as it has not passed copy_until (x, on its way); a jump under way it ends
##   hollow        it looks the same and he falls through it (our own, 042·3)
## Outside the room (x < 0 or > its width) it walks on nothing and through anything: it can come in and go out where the wall has a hole.
## Signals for others (fire_signal): `arrived` when a wall has stopped it, `fell` when it has walked over an edge, `landed` when it is down.

signal arrived(w: Walker)
signal fell(w: Walker)
signal landed(w: Walker)

const SKIN := 0.05              ## The query shape is this much smaller on every side.
const TOUCH := 2.0              ## Nib this near its side touches it (pt).
const LEVEL := 4.0              ## Their heights overlap by more than this: he is beside it, not on it.

@export var rect := Rect2(600, 534, 42, 42)
@export var trigger_rect := Rect2()
@export_range(-1, 1) var dir := -1
@export var speed := 96.0
@export var awake := false
@export var turns := false
@export var push_against := 0.0
@export var push_along := 0.0
@export var carry := true
@export var shove := -1.0
@export var gravity := 1870.0
@export var max_fall := 1300.0
@export var pace_with: Array[NodePath] = []
@export var pace_speeds: Array[float] = []
@export var pace_push: Array[float] = []
@export var pace_hop := 0.0
@export var size_with: Array[NodePath] = []
@export var sizes: Array[Vector2] = []
@export var grow_time := 0.5
@export var presses: Array[NodePath] = []
@export var kills := false
@export var copies := false
@export var copy_until := INF
@export var hollow := false
@export var despawn_y := 900.0

var body: StaticBody2D
var shape: CollisionShape2D
var art: WalkerArt
var hazard: Hazard              ## kills
var at := Vector2.ZERO          ## Its feet: middle of the lower edge (stage coords).
var size := Vector2.ZERO
var way := -1                   ## The way it goes now.
var pace := 0.0
var going := false
var falling := false
var gone := false
var pushed := 0                 ## The way Nib pushes it in this frame.
var vy := 0.0
var turn_count := 0
var _push_now := 0.0
var _hop := 0.0                 ## Speed of the hop under way (only the picture and its body, he does not leave his line).
var _lift := 0.0
var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _grow := -1.0
var _through := false           ## Nib is the pusher now: he walks into it freely, it stays at his front.
var _stood := false             ## `arrived` has been said.
var _mimic := false             ## copies: it is in the air with him.
var _mimic_y := 0.0             ## The height he took off from.


## The picture, in its own size of 42 × 42 and scaled with it: the ground's own colours, a mint head to stand on, two eyes that look where it goes.
class WalkerArt extends Node2D:
	const W := 42.0
	const STEP := 9.0           ## pt of way per step of its legs.
	var box := Vector2(W, W)
	var look := -1
	var walked := 0.0
	var asleep := false

	func set_to(b: Vector2, l: int, way_done: float, sleeps: bool) -> void:
		var leg := int(walked / STEP) % 2
		walked = way_done
		if b == box and l == look and sleeps == asleep and leg == int(walked / STEP) % 2:
			return
		box = b
		look = l
		asleep = sleeps
		queue_redraw()

	func _draw() -> void:
		paint(self)

	## `ci`: a CanvasItem or a DrawRecorder (cards). Origin = middle of its lower edge.
	func paint(ci) -> void:
		var k := box / W
		var q := func(x: float, y: float, w: float, h: float, c: Color) -> void:
			ci.draw_rect(Rect2((x - W / 2.0) * k.x, (y - W) * k.y, w * k.x, h * k.y), c)
		var step := int(walked / STEP) % 2
		q.call(6, 36, 9, 6 if step == 0 else 3, SunsetMint.EDGE)
		q.call(27, 36, 9, 3 if step == 0 else 6, SunsetMint.EDGE)
		q.call(3, 0, 36, 36, SunsetMint.BODY)
		q.call(0, 3, 42, 30, SunsetMint.BODY)
		q.call(3, 0, 36, 3, SunsetMint.SURFACE)
		q.call(0, 3, 42, 3, SunsetMint.EDGE)
		q.call(3, 33, 36, 3, SunsetMint.EDGE)
		for x: float in [9.0, 24.0]:
			if asleep:
				q.call(x, 18, 9, 3, SunsetMint.SURFACE)
			else:
				q.call(x, 12, 9, 12, SunsetMint.SURFACE)
				q.call(x + (0.0 if look < 0 else 6.0), 15, 3, 6, SunsetMint.INK)


func _build() -> void:
	def_id = &"walker"
	process_physics_priority = 1       # after Nib's own move: it follows his front in the same frame
	if carry:
		var ab := AnimatableBody2D.new()
		ab.sync_to_physics = false
		body = ab
	else:
		body = StaticBody2D.new()
	body.name = "Block"
	body.collision_layer = 1 << 0
	body.collision_mask = 0
	add_child(body)
	shape = CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	body.add_child(shape)
	if kills:
		hazard = Hazard.new()
		hazard.rect = Rect2(-rect.size.x / 2.0 + 6.0, -rect.size.y + 6.0, rect.size.x - 12.0, rect.size.y - 6.0)
		body.add_child(hazard)
	art = WalkerArt.new()
	art.name = "Look"
	art.z_index = 1
	body.add_child(art)
	if trigger_rect.size != Vector2.ZERO:
		_add_zone(trigger_rect)
	_listen.call_deferred()


func _solid() -> bool:
	return not kills and not hollow


func _listen() -> void:
	for i in pace_with.size():
		var src := get_node_or_null(pace_with[i]) as TrapBase
		if src:
			src.triggered.connect(_on_pace.bind(i).unbind(1))
	for i in size_with.size():
		var src := get_node_or_null(size_with[i]) as TrapBase
		if src:
			src.triggered.connect(_on_size.bind(i).unbind(1))


func _restore() -> void:
	at = Vector2(rect.get_center().x, rect.end.y)
	size = rect.size
	way = dir
	pace = speed
	going = awake
	falling = false
	gone = false
	pushed = 0
	vy = 0.0
	turn_count = 0
	_push_now = push_against
	_hop = 0.0
	_lift = 0.0
	_grow = -1.0
	_stood = false
	_set_through(false)
	art.walked = 0.0
	_mimic = false
	shape.set_deferred("disabled", not _solid())
	if hazard:
		hazard.active = true
	body.visible = true
	_place()


func _on_trigger(_p: Player) -> void:
	going = true


func _on_pace(i: int) -> void:
	if gone:
		return
	var s := pace_speeds[i]
	if s < 0.0:
		way = -way
	pace = absf(s)
	_stood = false
	if i < pace_push.size():
		_push_now = pace_push[i]
	if pace_hop > 0.0 and s > 0.0 and not falling:
		_hop = -sqrt(2.0 * gravity * pace_hop)


func _on_size(i: int) -> void:
	_from = size
	_to = sizes[i]
	_grow = 0.0


func current_rect() -> Rect2:
	return Rect2(global_position + at - Vector2(size.x / 2.0, size.y), size)


func _place() -> void:
	(shape.shape as RectangleShape2D).size = size
	shape.position = Vector2(0, -size.y / 2.0)
	body.position = at + Vector2(0, _lift)
	art.set_to(size, way, art.walked, not going or pace == 0.0)


func _physics_process(delta: float) -> void:
	if body == null or not enabled or gone:
		return
	var p := stage_player()
	if p and not p.is_active():
		p = null
	pushed = 0
	if _grow >= 0.0:
		_growing(delta, p)
	if copies:
		_copy(p)
	elif _hop != 0.0 or _lift < 0.0:
		_hopping(delta, p)
	if not _solid():
		p = null                      # nothing to push, nothing to stand on
	var x := at.x
	var want := _push_axis(p, delta)
	if want != 0 and _next_walker(want) == null:
		pushed = want
		_set_through(true)
		_push(p, want, delta)
	else:
		_set_through(false)
		if going and pace > 0.0:
			_walk(delta, p, want != 0)
	art.walked += absf(at.x - x)
	if _outside():
		var w := _room()
		if going and (at.x + size.x < 0.0 and way < 0 or at.x - size.x > w and way > 0):
			_leave()
	elif falling or _free(Vector2(0, 2.0)) >= 1.0:
		_fall(delta, p)
	if gone:
		return
	_place()
	for path in presses:
		var t := get_node_or_null(path) as TrapBase
		if t and t.state == State.BEFORE:
			for r in t.trigger_rects():
				if r.intersects(Rect2(at - Vector2(size.x / 2.0, size.y), size)):
					t.fire(null)
					break


# ---- walking -------------------------------------------------------------------------------------------------------------------------------

func _walk(delta: float, p: Player, he_presses: bool) -> void:
	var d := pace * delta
	if p and _beside(p, way) and _gap(p, way) < d + 0.01:
		if shove == 0.0 and not he_presses:
			return
		if shove > 0.0 and not he_presses:
			d = shove * delta
		d = _take_along(p, d)
	var done := _shift(way * d)
	if done < d - 0.01 and _next_walker(way) == null and not (p and _beside(p, way) and _gap(p, way) < 1.0):
		if turns:
			way = -way
			turn_count += 1
		elif not _stood:
			_stood = true
			arrived.emit(self)


## He goes along in front of it as far as there is room; returns how far it gets.
func _take_along(p: Player, d: float) -> float:
	var over := d - _gap(p, way)
	if over <= 0.0:
		return d
	p.add_collision_exception_with(body)
	var col := p.move_and_collide(Vector2(way * over, 0))
	p.remove_collision_exception_with(body)
	return d if col == null else maxf(0.0, d - (over - absf(col.get_travel().x)))


## Moves it by dx, or as far as the next solid lets it; returns the way it made.
func _shift(dx: float) -> float:
	if dx == 0.0:
		return 0.0
	if _outside():
		at.x += dx
		return absf(dx)
	var s := signf(dx)
	var room := _free(Vector2(dx + s * SKIN, 0))
	var go := absf(dx) if room >= 1.0 else maxf(0.0, (absf(dx) + SKIN) * room - SKIN)
	at.x += s * go
	return go


func _free(motion: Vector2) -> float:
	var q := PhysicsShapeQueryParameters2D.new()
	var s := RectangleShape2D.new()
	s.size = size - Vector2(SKIN, SKIN) * 2.0
	q.shape = s
	q.transform = Transform2D(0.0, current_rect().get_center())
	q.motion = motion
	q.collision_mask = 1 << 0
	q.exclude = [body.get_rid()]
	return get_world_2d().direct_space_state.cast_motion(q)[0]


## The walker it touches on that side.
func _next_walker(side: int) -> Walker:
	var q := PhysicsShapeQueryParameters2D.new()
	var s := RectangleShape2D.new()
	s.size = Vector2(4.0, size.y - 8.0)
	q.shape = s
	q.transform = Transform2D(0.0, current_rect().get_center() + Vector2(side * (size.x / 2.0 + 2.0), 0))
	q.collision_mask = 1 << 0
	q.exclude = [body.get_rid()]
	for hit in get_world_2d().direct_space_state.intersect_shape(q, 4):
		var w := (hit.collider as Node).get_parent() as Walker
		if w and w.going and w.way == -side:
			return w
	return null


func _fall(delta: float, p: Player) -> void:
	if not falling:
		falling = true
		fell.emit(self)
	vy = minf(vy + gravity * delta, max_fall)
	var d := vy * delta
	var k := _free(Vector2(0, d + SKIN))
	at.y += d if k >= 1.0 else maxf(0.0, (d + SKIN) * k - SKIN)
	if p and current_rect().grow(-1.0).intersects(p.feet_rect()):        # past him: he stays beside it
		var side := 1 if p.global_position.x < current_rect().get_center().x else -1
		p.global_position.x += side * minf(0.0, _gap(p, -side))
	if k < 1.0:
		at.y = roundf(at.y)
		falling = false
		vy = 0.0
		landed.emit(self)
	elif at.y - size.y > despawn_y:
		_leave()


func _leave() -> void:
	gone = true
	body.visible = false
	shape.set_deferred("disabled", true)
	if hazard:
		hazard.active = false


func _room() -> float:
	var st := stage_node()
	return st.width() if st else 1296.0


func _outside() -> bool:
	return at.x - size.x / 2.0 < 0.0 or at.x + size.x / 2.0 > _room()


## Up and down with him: the same height over its ground as he has over the place he jumped from.
func _copy(p: Player) -> void:
	if p == null:
		return
	var free := (copy_until - at.x) * way > 0.0 or is_inf(copy_until)
	if not _mimic and free and Engine.get_physics_frames() - p.last_jump_frame <= 1 and p.velocity.y < 0.0:
		_mimic = true
		_mimic_y = p.global_position.y - p.velocity.y * get_physics_process_delta_time()
	if _mimic:
		_lift = minf(0.0, p.global_position.y - _mimic_y)
		if p.is_on_floor() or p.global_position.y >= _mimic_y:
			_mimic = false
			_lift = 0.0


## The startled hop: straight up and down again while it walks on.
func _hopping(delta: float, p: Player) -> void:
	var was := _lift
	_lift = minf(0.0, _lift + (_hop + gravity * delta * 0.5) * delta)
	_hop += gravity * delta
	if _lift == 0.0:
		_hop = 0.0
	if p and _on_top(p, was) and _lift < was:
		p.global_position.y += _lift - was


func _growing(delta: float, p: Player) -> void:
	_grow = minf(_grow + delta / maxf(grow_time, 0.01), 1.0)
	var riding := p != null and _on_top(p, _lift)
	size = _from.lerp(_to, _grow)
	for side: int in [-1, 1]:              # a wall beside it: it moves over
		var r := current_rect()
		var q := PhysicsRayQueryParameters2D.create(r.get_center(), r.get_center() + Vector2(side * r.size.x / 2.0, 0), 1 << 0, [body.get_rid()])
		var hit := get_world_2d().direct_space_state.intersect_ray(q)
		if hit:
			at.x -= side * (r.size.x / 2.0 - absf(hit.position.x - r.get_center().x))
	if riding:
		p.global_position.y = current_rect().position.y
	elif p and current_rect().intersects(p.feet_rect()):
		var side := 1 if p.global_position.x > current_rect().get_center().x else -1
		var over := -_gap(p, side)
		if over > 0.0 and _level_with(p):
			p.add_collision_exception_with(body)
			p.move_and_collide(Vector2(side * over, 0))
			p.remove_collision_exception_with(body)
	if _grow >= 1.0:
		_grow = -1.0


# ---- Nib -----------------------------------------------------------------------------------------------------------------------------------

func _level_with(p: Player) -> bool:
	var r := current_rect()
	var f := p.feet_rect()
	return f.end.y > r.position.y + LEVEL and f.position.y < r.end.y - LEVEL


func _on_top(p: Player, lift: float) -> bool:
	var r := current_rect()
	var f := p.feet_rect()
	return absf(f.end.y - r.position.y - lift) <= 3.0 and f.end.x > r.position.x and f.position.x < r.end.x and p.velocity.y >= 0.0


## Space between its side `side` and him (negative = he is in it).
func _gap(p: Player, side: int) -> float:
	var r := current_rect()
	var f := p.feet_rect()
	return f.position.x - r.end.x if side > 0 else r.position.x - f.end.x


func _beside(p: Player, side: int) -> bool:
	return _level_with(p) and (p.global_position.x - current_rect().get_center().x) * side > 0.0


func _run(p: Player) -> float:
	return p.rule_run_speed if p.rule_run_speed > 0.0 else p.tuning.run_speed


## The way he pushes it (0 = he does not): beside it, holding towards it.
func _push_axis(p: Player, delta: float) -> int:
	if p == null or not p.input_enabled:
		return 0
	var a := Input.get_axis("move_left", "move_right") * (-1.0 if p.reverse_x else 1.0)
	if absf(a) < 0.01:
		return 0
	var h := 1 if a > 0.0 else -1
	if not _beside(p, -h):
		return 0
	var gap := _gap(p, -h)
	return h if gap < TOUCH and gap > -TOUCH - _run(p) * delta else 0


func _push_speed(p: Player, side: int) -> float:
	var s := _push_now if side == -way else push_along
	if s > 0.0:
		return s
	return _run(p) - (pace if s < 0.0 and going else 0.0)


## While he pushes, his own move ignores it; it then goes on at the push speed and he is put back behind it. So the pair moves with no gap.
func _push(p: Player, side: int, delta: float) -> void:
	var front := -_gap(p, -side)                      # how far he has walked into it
	if front > -TOUCH:
		_shift(side * minf(_push_speed(p, side) * delta, maxf(front, 0.0) + (0.0 if front > 0.0 else _push_speed(p, side) * delta)))
	_stood = false
	var over := -_gap(p, -side)
	if over > 0.0:
		p.global_position.x -= side * over


func _set_through(on: bool) -> void:
	if on == _through:
		return
	var p := stage_player()
	if p == null:
		_through = false
		return
	_through = on
	if on:
		p.add_collision_exception_with(body)
	else:
		p.remove_collision_exception_with(body)


# ---- validators ----------------------------------------------------------------------------------------------------------------------------

func solid_rects() -> Array[Rect2]:
	return [Rect2(rect.position + position, rect.size)] if _solid() and rect.position.x >= 0.0 else [] as Array[Rect2]


func dynamic_reach() -> bool:
	return true


func can_hurt() -> bool:
	return kills
