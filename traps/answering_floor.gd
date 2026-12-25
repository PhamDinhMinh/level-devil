extends TrapBase
## Batch 16, Level 050·1 (built as 046) (reference L46 S1, docs/research/batch16_l46_measured.md): a floor with one gap in it, and the gap moves. Nothing here kills:
## he falls a storey or two. Floor, picture and gap are one thing in every frame. Two ways to use it, one per strip:
##   lands = true    the gap goes to where he is going to land. Each time Nib jumps (from this floor, or from up to `reach` above it) the place where
##                   he would come down if he kept his speed is worked out, and the gap slides there in `slide_time`; the old place is floor again.
##                   A jump from a stand calls it to his feet; one that ends on something else (a step) calls nothing. Walking, or falling off something, does not move it. `keeps`: stretches that stay
##                   floor (the foot of a pillar); the gap stops beside them.
##   steps           a small programme that runs when he comes into trigger_rect, or when a block that `follow` names begins its step `follow_step`:
##                   {"gap": Vector2(from, to), "time" or "speed", "wait"} one after the other (each gap edge goes in a straight line; "speed" is that of the
##                   faster edge). After the last step it is ready again, as often as he comes back: a level where nobody dies has no other reset.
## The floor never closes on him: while his body is in the gap at floor height a programme waits.

const REACH := 64.0

@export var strip_rect := Rect2(240, 480, 480, 48)
@export var gap := Vector2.ZERO                 ## x from, x to of the gap at the start of a life; equal = none.
@export var lands := false
@export var gap_width := 84.0                   ## lands: how wide the gap is.
@export var slide_time := 0.15
@export var keeps: Array[Vector2] = []
@export var trigger_rect := Rect2()
@export var steps: Array[Dictionary] = []
@export var follow: NodePath
@export var follow_step := 0

signal answered(trap: TrapBase, at: Vector2)     ## lands: the gap sets off for this place.

var body: StaticBody2D
var now := Vector2.ZERO                         ## The gap in this frame.
var moves := 0                                  ## lands: how often it has gone somewhere in this life.
var _shapes: Array[CollisionShape2D] = []
var _vis: Array[BlockVisual] = []
var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _t := 0.0
var _dur := 0.0
var _wait := 0.0
var _step := -1
var _jump := false


func _build() -> void:
	def_id = &"answering_floor"
	body = StaticBody2D.new()
	body.name = "Strip"
	body.collision_layer = 1 << 0
	body.collision_mask = 0
	add_child(body)
	for i in 2:
		var cs := CollisionShape2D.new()
		cs.shape = RectangleShape2D.new()
		body.add_child(cs)
		_shapes.append(cs)
		var vis := BlockVisual.new()
		vis.bleed_bottom = 0.0
		add_child(vis)
		_vis.append(vis)
	if trigger_rect.size != Vector2.ZERO:
		_add_zone(trigger_rect)


func _connect_chain() -> void:
	super()
	var b := get_node_or_null(follow) as MovingBlock if not follow.is_empty() else null
	if b and not b.step_started.is_connected(_on_block_step):
		b.step_started.connect(_on_block_step)
	var p := stage_player()
	if lands and p and not p.jumped.is_connected(_on_jumped):
		p.jumped.connect(_on_jumped)


func _restore() -> void:
	moves = 0
	_step = -1
	_dur = 0.0
	_wait = 0.0
	_jump = false
	_set_gap(gap)


func _on_block_step(_b: MovingBlock, i: int) -> void:
	if i == follow_step:
		fire(null)


func _on_jumped() -> void:
	_jump = true


func _on_trigger(_p: Player) -> void:
	if not steps.is_empty():
		_begin(0)


func _physics_process(delta: float) -> void:
	if not enabled:
		return
	if _jump:
		_jump = false
		_answer()
	if lands:
		_slide(delta)
	elif _step >= 0:
		_run(delta)


## ---- where he will land -------------------------------------------------------------------------------------------------------

## The place of his feet on this floor if he goes on as he does now; NAN = not here.
func landing(p: Player) -> float:
	var at := to_local(p.global_position)
	var drop := strip_rect.position.y - at.y
	if drop < -4.0 or drop > REACH + 60.0 or p.velocity.y >= 0.0:
		return NAN
	var g := p.tuning.gravity
	var t := (-p.velocity.y + sqrt(maxf(0.0, p.velocity.y * p.velocity.y + 2.0 * g * drop))) / g
	var x := at.x + p.velocity.x * t
	if x <= strip_rect.position.x or x >= strip_rect.end.x or _held_before(p, t):
		return NAN
	return x


## True if something else holds him on the way down (a step he jumps onto): then he does not land here.
func _held_before(p: Player, t_land: float) -> bool:
	var q := PhysicsShapeQueryParameters2D.new()
	var foot := RectangleShape2D.new()
	foot.size = Vector2(22.0, 4.0)
	q.shape = foot
	q.collision_mask = 1 << 0
	q.exclude = [body.get_rid(), p.get_rid()]
	var space := get_world_2d().direct_space_state
	var t := -p.velocity.y / p.tuning.gravity
	while t < t_land - 0.02:
		q.transform = Transform2D(0.0, p.global_position + p.velocity * t + Vector2(0.0, 0.5 * p.tuning.gravity * t * t - 2.0))
		if not space.intersect_shape(q, 1).is_empty():
			return true
		t += 1.0 / 60.0
	return false


## The gap for a landing at x: whole, within the strip, beside the stretches that stay.
func gap_for(x: float) -> Vector2:
	var a := clampf(x - gap_width / 2.0, strip_rect.position.x, strip_rect.end.x - gap_width)
	for k in keeps:
		if a < k.y and a + gap_width > k.x:
			a = k.y if x >= (k.x + k.y) / 2.0 else k.x - gap_width
			if a + gap_width > strip_rect.end.x:
				a = k.x - gap_width
			elif a < strip_rect.position.x:
				a = k.y
	return Vector2(a, a + gap_width)


func _answer() -> void:
	var p := stage_player()
	if not lands or p == null or not p.is_active():
		return
	var x := landing(p)
	if is_nan(x):
		return
	var g := gap_for(x)
	if g.is_equal_approx(_to if _dur > 0.0 else now):
		return
	fire(p)             # the first time only: from then on it is TRIGGERED
	moves += 1
	_cue("trap")
	_from = now if now.y > now.x else Vector2(x, x)
	_to = g
	_t = 0.0
	_dur = maxf(0.01, slide_time)
	answered.emit(self, g)


func _slide(delta: float) -> void:
	if _dur <= 0.0:
		return
	_t += delta
	var k := minf(1.0, _t / _dur)
	_set_gap(_from.lerp(_to, k))
	if k >= 1.0:
		_dur = 0.0


## ---- the programme -----------------------------------------------------------------------------------------------------------

func _begin(i: int) -> void:
	_step = i
	if i >= steps.size():
		_step = -1
		_set_state(State.BEFORE)        # ready again
		for z in _zones():
			z.rearm()
		_sync_zones()
		return
	var st: Dictionary = steps[i]
	_from = now
	_to = st.get("gap", now)
	if _from.y - _from.x < 0.5:         # it opens inside the next gap, not where it was shut last
		_from = Vector2(clampf(_from.x, _to.x, _to.y), clampf(_from.x, _to.x, _to.y)) if not st.has("at") else Vector2(st["at"], st["at"])
	_wait = float(st.get("wait", 0.0))
	_t = 0.0
	var far := maxf(absf(_to.x - _from.x), absf(_to.y - _from.y))
	_dur = far / float(st["speed"]) if st.has("speed") else float(st.get("time", 0.0))


func _run(delta: float) -> void:
	if _wait > 0.0:
		_wait -= delta
		if _wait > 0.0:
			return
	if _t == 0.0 and _to.y - _to.x > _from.y - _from.x:
		_cue("trap")
	if _to.y - _to.x < _from.y - _from.x and _in_gap():
		return
	_t += delta
	var k := 1.0 if _dur <= 0.0 else minf(1.0, _t / _dur)
	_set_gap(_from.lerp(_to, k))
	if k >= 1.0:
		_begin(_step + 1)


func _in_gap() -> bool:
	var p := stage_player()
	if p == null or not p.is_active():
		return false
	var f := p.feet_rect()
	f.position = to_local(f.position)
	return f.intersects(strip_rect) and f.end.x > now.x and f.position.x < now.y


## ---- floor and picture -------------------------------------------------------------------------------------------------------

func _set_gap(g: Vector2) -> void:
	now = g
	var s := strip_rect
	_fit(0, Rect2(s.position, Vector2(maxf(0.0, g.x - s.position.x) if g.y > g.x else s.size.x, s.size.y)))
	_fit(1, Rect2(Vector2(g.y, s.position.y), Vector2(maxf(0.0, s.end.x - g.y) if g.y > g.x else 0.0, s.size.y)))


func _fit(i: int, r: Rect2) -> void:
	var empty := r.size.x < 0.5
	var cs := _shapes[i]
	cs.disabled = empty
	(cs.shape as RectangleShape2D).size = Vector2(maxf(r.size.x, 0.5), r.size.y)
	cs.position = r.get_center()
	_vis[i].visible = not empty
	if not _vis[i].rect.is_equal_approx(r):
		_vis[i].rect = r
		_vis[i].queue_redraw()


func gap_rect() -> Rect2:
	return Rect2(now.x, strip_rect.position.y, now.y - now.x, strip_rect.size.y)


func pre_motion_time() -> float:
	return float(steps[0].get("wait", 0.0)) if not steps.is_empty() else 0.0


## Where it holds and where not changes as he goes: the static model cannot know the way.
func dynamic_reach() -> bool:
	return true


func can_hurt() -> bool:
	return false


func solid_rects() -> Array[Rect2]:
	var s := Rect2(strip_rect.position + position, strip_rect.size)
	if gap.y - gap.x < 0.5:
		return [s]
	return [Rect2(s.position, Vector2(gap.x - strip_rect.position.x, s.size.y)),
		Rect2(Vector2(gap.y + position.x, s.position.y), Vector2(strip_rect.end.x - gap.y, s.size.y))].filter(func(r: Rect2) -> bool: return r.size.x > 0.5)


func _draw() -> void:
	super()
	if Game.debug_overlay:
		draw_rect(gap_rect(), UiTheme.C.gold, false, 1.0)
