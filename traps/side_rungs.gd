extends TrapBase
## Batch 16 (Level 046 stage 4): the rungs on the two sides of a tower. One-way lines: he jumps up through them. None of them hurts.
##   mode FIXED     always there
##   mode CRUMBLE   a rung goes `still` s after he has come to stand on it, and is back `back` s later
##   mode ACROSS    they are only out on the side of `mid` on which he is not. When he has come over to the other side they follow him `lag` s later (`first`
##                  s the first time); before he has come they are out on both sides.
##                  He counts in the passage (his feet between the two heights of `band`), and beside the tower (`beside` from the middle) above it, up to `higher`
## Fires whenever rungs go.

enum Mode { FIXED, CRUMBLE, ACROSS }

const THICK := 6.0
const CLEAR := 5.0

@export var mode: Mode = Mode.FIXED
@export var lines: Array[Rect2] = []       ## x, y, width (the height is always 6).
@export var still := 0.5
@export var back := 1.5
@export var mid := 648.0
@export var band := Vector2.ZERO
@export var beside := 160.0
@export var higher := -INF
@export var first := 0.3
@export var lag := 3.0

var side := 0                   ## ACROSS: the side he is on (0 = he has not been here).
var _shapes: Array[CollisionShape2D] = []
var _bodies: Array[StaticBody2D] = []
var _there: Array[bool] = []
var _t: Array[float] = []       ## CRUMBLE: > 0 = he has stood on it so long; < 0 = so long until it is back.
var _over := 0.0


func _build() -> void:
	def_id = &"side_rungs"
	for r in lines:
		var b := StaticBody2D.new()
		b.collision_layer = 1 << 5
		b.collision_mask = 0
		var cs := CollisionShape2D.new()
		var s := RectangleShape2D.new()
		s.size = Vector2(r.size.x, THICK)
		cs.shape = s
		cs.position = r.position + s.size / 2.0
		cs.one_way_collision = true
		cs.one_way_collision_margin = 4.0
		b.add_child(cs)
		var v := BlockVisual.new()
		v.rect = Rect2(r.position, s.size)
		v.bleed_bottom = 0.0
		v.look = BlockVisual.Look.LINE
		b.add_child(v)
		add_child(b)
		_bodies.append(b)
		_shapes.append(cs)
		_there.append(true)
		_t.append(0.0)


func _restore() -> void:
	side = 0
	_over = 0.0
	for i in lines.size():
		_t[i] = 0.0
		_show(i, true)


func is_there(i: int) -> bool:
	return _there[i]


func _show(i: int, yes: bool) -> void:
	if _there[i] == yes:
		return
	if not yes:
		_let_go(i)
	_there[i] = yes
	_bodies[i].visible = yes
	_shapes[i].set_deferred("disabled", not yes)


## A rung goes from under him: if he leans on the tower he comes clear of it, by more than one frame of his walk. Otherwise the floor snap would take the
## wall for a floor and he would slide down it "standing" (see MovingBlock.push_gap).
func _let_go(i: int) -> void:
	var p := stage_player()
	if p == null or not p.is_active() or not _under(i, p):
		return
	var way := signf(lines[i].get_center().x - mid)
	var wall := to_global(Vector2(lines[i].position.x if way > 0.0 else lines[i].end.x, 0)).x
	if absf(p.global_position.x - wall) < 12.0 + CLEAR:
		p.global_position.x = wall + way * (12.0 + CLEAR)


func _under(i: int, p: Player) -> bool:
	var at := to_local(p.global_position)
	return _there[i] and p.is_on_floor() and absf(at.y - lines[i].position.y) <= 2.0 and at.x + 12.0 > lines[i].position.x and at.x - 12.0 < lines[i].end.x


func _physics_process(delta: float) -> void:
	var p := stage_player()
	if mode == Mode.FIXED or p == null or not p.is_active():
		return
	var at := to_local(p.global_position)
	if mode == Mode.CRUMBLE:
		for i in lines.size():
			var on := _under(i, p)
			if _t[i] < 0.0:
				_t[i] += delta
				if _t[i] >= 0.0:
					_t[i] = 0.0
					_show(i, true)
			elif on or _t[i] > 0.0:            # once he has been on it, it goes
				_t[i] += delta
				if _t[i] >= still:
					_t[i] = -back
					_show(i, false)
					_did(p)
		return
	if (at.y < band.x or at.y > band.y) and absf(at.x - mid) < beside:
		_over = 0.0
		return
	if at.y > band.y or at.y < higher:
		return
	var s := 1 if at.x > mid else -1
	if s == side:
		_over = 0.0
		return
	_over += delta
	if _over >= (first if side == 0 else lag):
		side = s
		_over = 0.0
		for i in lines.size():
			_show(i, (lines[i].get_center().x > mid) == (side < 0))
		_did(p)


func _did(p: Player) -> void:
	_cue("creak")
	fire(p)


func _on_trigger(_p: Player) -> void:
	_set_state(State.BEFORE)


func can_hurt() -> bool:
	return false


func dynamic_reach() -> bool:
	return true


func floor_only_rects() -> Array[Rect2]:
	return lines
