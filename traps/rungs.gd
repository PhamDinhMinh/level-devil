extends TrapBase
## Batch 16 (reference L46 S2, docs/research/batch16_l46_measured.md R46-2-1, -3, -8): one-way lines that answer what he does. All of them can be
## jumped through from below; none of them hurts.
##   mode SHY       a line he looks at is not there (not drawn, not solid): it is there when its middle lies behind his back. The one he stands on
##                  stays under him. So: turn round before he comes down, or jump past its middle. `steady_with`: from then on they all stay
##   mode RESTLESS  a line on which he stands still for `still` s goes, and is back `back` s later
##   mode SIDE      the lines are there while he is within `near` of them (the reference's ladder); when he jumps from the topmost, all of them stand
##                  `shift` further on at once, and come back `back` s later, never from under his feet
## Counts as fired (triggered) when a line goes from under him, or the ladder jumps aside.

enum Mode { SHY, RESTLESS, SIDE }

const THICK := 6.0

@export var mode: Mode = Mode.SHY
@export var lines: Array[Rect2] = []       ## x, y, width of each line (the height is always 6).
@export var steady_with: NodePath
@export var still := 0.2
@export var back := 1.5
@export var near := 170.0
@export var shift := Vector2.ZERO

var steady := false
var on := -1                 ## The line he stands on (−1 = none).
var moved := false           ## SIDE: they stand aside.
var _bodies: Array[StaticBody2D] = []
var _shapes: Array[CollisionShape2D] = []
var _there: Array[bool] = []
var _gone_for: Array[float] = []       ## RESTLESS: seconds until the line is back.
var _stood := 0.0
var _aside := 0.0


func _build() -> void:
	def_id = &"rungs"
	for r in lines:
		var b := StaticBody2D.new()
		b.collision_layer = 1 << 5
		b.collision_mask = 0
		var cs := CollisionShape2D.new()
		var s := RectangleShape2D.new()
		s.size = Vector2(r.size.x, THICK)
		cs.shape = s
		cs.position = Vector2(r.get_center().x, r.position.y + THICK / 2.0)
		cs.one_way_collision = true
		cs.one_way_collision_margin = 4.0
		b.add_child(cs)
		var v := BlockVisual.new()
		v.rect = Rect2(r.position, Vector2(r.size.x, THICK))
		v.bleed_bottom = 0.0
		v.look = BlockVisual.Look.LINE
		b.add_child(v)
		add_child(b)
		_bodies.append(b)
		_shapes.append(cs)
		_there.append(true)
		_gone_for.append(0.0)
	if not steady_with.is_empty():
		_connect_steady.call_deferred()


func _connect_steady() -> void:
	var src := get_node_or_null(steady_with) as TrapBase
	if src:
		src.triggered.connect(func(_t: TrapBase) -> void: steady = true)


func _restore() -> void:
	steady = false
	on = -1
	_stood = 0.0
	_aside = 0.0
	_place(false)
	for i in lines.size():
		_gone_for[i] = 0.0
		_show(i, mode == Mode.RESTLESS)


func is_there(i: int) -> bool:
	return _there[i]


func _show(i: int, yes: bool) -> void:
	if _there[i] == yes:
		return
	_there[i] = yes
	_bodies[i].visible = yes
	_shapes[i].set_deferred("disabled", not yes)


func _place(aside: bool) -> void:
	moved = aside
	for b in _bodies:
		b.position = shift if aside else Vector2.ZERO


func _rect(i: int) -> Rect2:
	return Rect2(lines[i].position + (shift if moved else Vector2.ZERO), Vector2(lines[i].size.x, THICK))


func _under(p: Player) -> int:
	if not p.is_on_floor():
		return -1
	var f := p.feet_rect()
	for i in lines.size():
		var r := _rect(i)
		if _there[i] and absf(f.end.y - r.position.y) <= 2.0 and f.end.x > r.position.x and f.position.x < r.end.x:
			return i
	return -1


func _physics_process(delta: float) -> void:
	var p := stage_player()
	if p == null or not p.is_active():
		return
	var was := on
	on = _under(p)
	match mode:
		Mode.SHY:
			for i in lines.size():
				_show(i, steady or i == on or (_rect(i).get_center().x - p.global_position.x) * p.facing <= 0.0)
		Mode.RESTLESS:
			for i in lines.size():
				if not _there[i]:
					_gone_for[i] -= delta
					if _gone_for[i] <= 0.0:
						_show(i, true)
			_stood = _stood + delta if on >= 0 and on == was and absf(p.velocity.x) < 30.0 else 0.0
			if _stood >= still:
				_gone_for[on] = back
				_show(on, false)
				_stood = 0.0
				_did(p)
		Mode.SIDE:
			_side(p, was, delta)


func _side(p: Player, was: int, delta: float) -> void:
	var top := 0
	for i in lines.size():
		if lines[i].position.y < lines[top].position.y:
			top = i
	if moved:
		_aside -= delta
		if _aside <= 0.0 and on < 0:
			_place(false)
	elif was == top and on < 0 and p.velocity.y < -10.0:
		_place(true)
		_aside = back
		_did(p)
	var mid := lines[top].get_center().x + (shift.x / 2.0)
	for i in lines.size():
		_show(i, moved or absf(p.global_position.x - mid) <= near)


## Fired, as often as it happens (a life may see it many times).
func _did(p: Player) -> void:
	if state == State.BEFORE:
		fire(p)
	else:
		trigger_count += 1


func _on_trigger(_p: Player) -> void:
	_cue("creak")
	_set_state(State.AFTER)


func can_hurt() -> bool:
	return false


func dynamic_reach() -> bool:
	return true


func floor_only_rects() -> Array[Rect2]:
	return lines
