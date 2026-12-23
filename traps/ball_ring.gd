class_name BallRing
extends TrapBase
## Batch 07 (reference L31, docs/research/batch07_l31_measured.md): spiked balls on a circle nobody sees. The motion is one plain formula,
## the same in every life: ball k = centre + radius · (cos a, sin a), a = slots[k] + the angle turned so far. Angles in degrees, 0 = right,
## growing = clockwise on the screen. The clock starts when Nib has control. A ball passes through floors and walls; there it cannot be
## seen (it is drawn behind the terrain). Every ball is the cog in the terrain colour that every lethal peg is (L020), and kills by touch.
##
##   changes   what turns a number of the formula into another one, each once per life. What starts a change:
##     "zone": int      Nib enters change_zones[i] (change_require, change_dir)
##     "with": int      the trap change_with[i] triggers
##     "after": [i, s]  s seconds after change i has started
##     none of them     the trap itself fires (trigger_rect, fire_with, …)
##     "needs": int     (optional) not before change i has started: until then its zone is not armed
##     "wait": float    (optional) seconds between the start condition and the change
##   what it does (any of):
##     "spin": float    deg/s from now on
##     "turn": true     the same speed the other way round
##     "balls": [int]   the balls that "radius", "fall" and "roll" are about (default all)
##     "radius": float  their distance from the centre, linear in "time" s
##     "center": Vector2  the whole ring moves there, linear in "time" s
##     "fall": float    they let go and fall straight down with this gravity (pt/s²), on the first of `floors` under them, or out of the room
##     "roll": float    the ones that lie roll along the floor (pt/s, + = right), over its end and down
##   Death: what has started goes on to its end, nothing new starts (as in the reference).
##
##   floors    tops the falling balls land on (rects, stage coords). A ball lands only with its middle on the rect.
##   slope     [low end, high end] of a slanted top (031·4, a SlantRoof): a ball that comes down on it rolls down it and on along the floor
##   slope_with  the trap that puts it there; it counts slope_delay s after that trap has triggered
##   carries   a MovingExit whose door rides on ball 0 (the ball is neither seen nor felt): the door's middle is where the ball would be.
## Batch 09 (reference L38, second part: a ring of saws that do nothing, with two gaps that kill), all off by default:
##   saws        the balls look like the ordinary saws, not like cogs
##   harmless_balls   these do nothing to him; they are drawn like the others but do not turn on themselves
##   own_spin    rad/s: every deadly ball turns on itself, so a real saw can be told from a harmless one by looking
##   ghosts      balls that are not drawn and kill, ghost_radius big and ghost_distance from the centre. The one that has killed him shows
##               itself in that moment: it is seen until the next life's first change, then it is gone again. A Restart forgets it.
## Signal change_started(ring, i): a chain for other traps (fire_signal, fire_count = the n-th change that starts).

signal change_started(ring: BallRing, index: int)

enum { ON, FALL, LIE, ROLL, SLIDE, GONE }

const DOOR_HALF := 24.0

@export var center := Vector2(648, 360)
@export var radius := 192.0
@export var ball_radius := 24.0
@export var hazard_inset := 2.0
@export var slots: Array[float] = [0.0, 45.0, 90.0, 135.0, 180.0, 225.0, 270.0, 315.0]
@export var spin := 30.0
@export var changes: Array[Dictionary] = []
@export var change_zones: Array[Rect2] = []
@export var change_require: TriggerZone.Require = TriggerZone.Require.ANY
@export_range(-1, 1) var change_dir := 0
@export var change_with: Array[NodePath] = []
@export var trigger_rect := Rect2()
@export var floors: Array[Rect2] = []
@export var slope: Array[Vector2] = []
@export var slope_with: NodePath
@export var slope_delay := 0.0
@export var roll_gravity := 1300.0       ## pt/s² along the slope.
@export var carries: NodePath
@export var gone_y := 800.0
@export var saws := false
@export var harmless_balls: Array[int] = []
@export var own_spin := 0.0
@export var ghosts: Array[int] = []
@export var ghost_radius := 28.0
@export var ghost_distance := 88.0

const TELL_SLOP := 6.0           ## A ghost this near to his hurtbox is the one that has killed him (the ring has moved on a frame).

var balls: Array[SawDisc] = []
var angle := 0.0                 ## Degrees turned since the life started.
var center_now := Vector2.ZERO
var spin_now := 0.0
var clock := 0.0                 ## Seconds since the life's clock started.
var started: Array[float] = []   ## When each change started (−1 = not yet).
var _due: Array[float] = []      ## When a change with a "wait" is due (−1 = none).
var _r: Array[float] = []
var _r_move: Array[Dictionary] = []    ## Per ball: {from, to, t, T} or {}.
var _c_move := {}
var _mode: Array[int] = []
var _pos: Array[Vector2] = []
var _vel: Array[Vector2] = []
var _floor: Array[int] = []            ## The floor a ball lies or rolls on.
var _zone_of: Array[TriggerZone] = []  ## Zone of each change (null = none).
var _slope_at := -1.0
var _wait_control := true
var told := -1                   ## The ghost that killed him last and is still seen (-1 = none).


func _build() -> void:
	def_id = &"ball_ring"
	for k in slots.size():
		var d := SawDisc.new()
		d.name = "Ball%d" % k
		d.r = ball_radius
		d.inset = hazard_inset
		d.art.cog = not saws
		if k in ghosts:
			d.r = ghost_radius
		d.harmless = k in harmless_balls
		d.z_index = 0
		d.live = carries.is_empty()
		add_child(d)
		balls.append(d)
	if trigger_rect.size != Vector2.ZERO:
		_add_zone(trigger_rect)
	for i in changes.size():
		var c := changes[i]
		if not c.has("zone"):
			_zone_of.append(null)
			continue
		var z := TriggerZone.new()
		z.name = "Change%d" % i
		z.rect = change_zones[int(c["zone"])]
		z.require = change_require
		z.require_dir = int(c.get("dir", change_dir))
		add_child(z)
		_zone_of.append(z)
		z.player_entered.connect(func(_p: Player) -> void: _ask(i))
	_connect_sources.call_deferred()
	if not ghosts.is_empty():
		_watch.call_deferred()


## ghosts: the Stage creates its player after its children are ready.
func _watch() -> void:
	var p := stage_player()
	if p:
		p.died.connect(_on_died)


func _on_died(cause: StringName) -> void:
	if cause != &"hazard":
		return
	var hs := stage_player().hurt_shape
	var size := (hs.shape as RectangleShape2D).size
	var box := Rect2(to_local(hs.global_position) - size / 2.0, size)
	var best := ghost_radius + TELL_SLOP
	for k in ghosts:
		var gap := _pos[k].distance_to(_pos[k].clamp(box.position, box.end))
		if gap < best:
			best = gap
			told = k
	_show_ghosts()


func _show_ghosts() -> void:
	for k in ghosts:
		balls[k].visible = k == told


func forget_memory() -> void:
	super()
	told = -1
	_show_ghosts()


func _connect_sources() -> void:
	for i in changes.size():
		if changes[i].has("with"):
			var src := get_node_or_null(change_with[int(changes[i]["with"])]) as TrapBase
			if src:
				src.triggered.connect(func(_t: TrapBase) -> void: _ask(i))
	var roof := get_node_or_null(slope_with) as TrapBase if not slope_with.is_empty() else null
	if roof:
		roof.triggered.connect(func(_t: TrapBase) -> void: _slope_at = clock + slope_delay)


func _restore() -> void:
	angle = 0.0
	center_now = center
	spin_now = spin
	clock = 0.0
	started.resize(changes.size())
	started.fill(-1.0)
	_due.resize(changes.size())
	_due.fill(-1.0)
	_c_move = {}
	_slope_at = -1.0
	_wait_control = true
	_r.clear()
	_r_move.clear()
	_mode.clear()
	_pos.clear()
	_vel.clear()
	_floor.clear()
	for k in slots.size():
		_r.append(ghost_distance if k in ghosts else radius)
		_r_move.append({})
		_mode.append(ON)
		_pos.append(Vector2.ZERO)
		_vel.append(Vector2.ZERO)
		_floor.append(-1)
		balls[k].set_live(carries.is_empty())
		balls[k].art.rotation = 0.0
	_show_ghosts()
	_place()
	_sync_zones()


## The zones of the changes are armed for as long as their change is still to come, not only while the trap waits for its first one.
func _sync_zones() -> void:
	for z in _zones():
		z.armed = enabled and _chain_armed and not cancelled and state == State.BEFORE
	_arm_changes()


func _arm_changes() -> void:
	for i in _zone_of.size():
		if _zone_of[i]:
			_zone_of[i].armed = enabled and not cancelled and started[i] < 0.0 and _due[i] < 0.0 and _may(i)


func _zones() -> Array[TriggerZone]:
	return super().filter(func(z: TriggerZone) -> bool: return not String(z.name).begins_with("Change"))


func reset() -> void:
	super()
	for z in _zone_of:
		if z:
			z.rearm()
	_arm_changes()


func _on_trigger(_p: Player) -> void:
	for i in changes.size():
		var c := changes[i]
		if not (c.has("zone") or c.has("with") or c.has("after")):
			_ask(i)


func _may(i: int) -> bool:
	var need := int(changes[i].get("needs", -1))
	return need < 0 or started[need] >= 0.0


## The start condition of change i has come true.
func _ask(i: int) -> void:
	if not enabled or cancelled or started[i] >= 0.0 or _due[i] >= 0.0 or not _may(i) or not _alive():
		return
	var w := float(changes[i].get("wait", 0.0))
	if w > 0.0:
		_due[i] = clock + w
	else:
		_begin(i)


func _begin(i: int) -> void:
	started[i] = clock
	_due[i] = -1.0
	if told >= 0:
		told = -1
		_show_ghosts()
	var c := changes[i]
	if state == State.BEFORE:
		trigger_count += 1
		_set_state(State.TRIGGERED)
		triggered.emit(self)
	_cue("trap")
	if c.has("spin"):
		spin_now = float(c["spin"])
	if c.get("turn", false):
		spin_now = -spin_now
	var time := float(c.get("time", 0.0))
	if c.has("center"):
		_c_move = {"from": center_now, "to": c["center"], "t": 0.0, "T": time}
	for k: int in c.get("balls", range(slots.size())):
		if c.has("radius"):
			_r_move[k] = {"from": _r[k], "to": float(c["radius"]), "t": 0.0, "T": time}
		if c.has("fall") and _mode[k] == ON:
			_mode[k] = FALL
			_vel[k] = Vector2.ZERO
		if c.has("roll") and _mode[k] == LIE:
			_mode[k] = ROLL
			_vel[k] = Vector2(float(c["roll"]), 0.0)
	change_started.emit(self, i)
	_arm_changes()
	if started.all(func(t: float) -> bool: return t >= 0.0):
		_set_state(State.AFTER)


func _alive() -> bool:
	var p := stage_player()
	return p != null and p.is_active()


func _physics_process(delta: float) -> void:
	if balls.is_empty() or not enabled:
		return
	if _wait_control:
		var p := stage_player()
		if p == null or not p.is_active() or not p.input_enabled:
			return
		_wait_control = false
	clock += delta
	if _alive():
		for i in changes.size():
			if started[i] >= 0.0:
				continue
			if _due[i] >= 0.0:
				if clock >= _due[i] - 0.0001:
					_begin(i)
			elif changes[i].has("after"):
				var a: Array = changes[i]["after"]
				if started[int(a[0])] >= 0.0 and clock >= started[int(a[0])] + float(a[1]) - 0.0001:
					_begin(i)
	angle += spin_now * delta
	if not _c_move.is_empty():
		_c_move.t += delta
		var k := _share(_c_move)
		center_now = (_c_move.from as Vector2).lerp(_c_move.to, k)
		if k >= 1.0:
			_c_move = {}
	for b in balls.size():
		if not _r_move[b].is_empty():
			_r_move[b].t += delta
			var k := _share(_r_move[b])
			_r[b] = lerpf(_r_move[b].from, _r_move[b].to, k)
			if k >= 1.0:
				_r_move[b] = {}
		if _mode[b] != ON:
			_loose(b, delta)
	_place()


static func _share(m: Dictionary) -> float:
	return 1.0 if m.T <= 0.0 else clampf(m.t / m.T, 0.0, 1.0)


## Where ball k is now (stage coords).
func ball_at(k: int) -> Vector2:
	return _pos[k]


func _place() -> void:
	for k in balls.size():
		if _mode[k] == ON:
			_pos[k] = center_now + Vector2.from_angle(deg_to_rad(slots[k] + angle)) * _r[k]
		balls[k].position = _pos[k]
		if own_spin != 0.0 and not k in harmless_balls:
			balls[k].art.rotation = clock * own_spin
	if not carries.is_empty() and not slots.is_empty():
		var ex := get_node_or_null(carries) as MovingExit
		if ex and ex.door:
			ex.door.position = _pos[0] + Vector2(0, DOOR_HALF)


## ---- balls that have let go ---------------------------------------------------------------------

func _loose(k: int, delta: float) -> void:
	match _mode[k]:
		FALL: _fall(k, delta)
		ROLL:
			_pos[k] += _vel[k] * delta
			var f := floors[_floor[k]]
			if _pos[k].x < f.position.x or _pos[k].x > f.end.x:
				_mode[k] = FALL
		SLIDE:
			var down := (slope[0] - slope[1]).normalized()
			_vel[k] += down * roll_gravity * delta
			_pos[k] += _vel[k] * delta
			if _pos[k].y >= _slope_ball(slope[0]).y:      # off its low end: on, straight down with the speed it has to the side
				_mode[k] = FALL
				_vel[k] = Vector2(_vel[k].x, maxf(_vel[k].y, 0.0))


func _fall(k: int, delta: float) -> void:
	var was := _pos[k]
	_vel[k].y += _gravity_of(k) * delta
	_pos[k] += _vel[k] * delta
	if _slope_on() and was.y < _slope_y(was.x) and _pos[k].y >= _slope_y(_pos[k].x):
		_pos[k].y = _slope_y(_pos[k].x)
		var down := (slope[0] - slope[1]).normalized()
		_vel[k] = down * maxf(0.0, _vel[k].dot(down)) * 0.5      # half of what it had along the slope: it hits it, it does not run onto it
		_mode[k] = SLIDE
		return
	for i in floors.size():
		var f := floors[i]
		var y := f.position.y - ball_radius
		if was.y <= y + 0.01 and _pos[k].y >= y and _pos[k].x >= f.position.x and _pos[k].x <= f.end.x:
			_pos[k].y = y
			_floor[k] = i
			_vel[k].y = 0.0
			_mode[k] = LIE if is_zero_approx(_vel[k].x) else ROLL
			return
	if _pos[k].y > gone_y:
		_mode[k] = GONE
		balls[k].set_live(false)


func _gravity_of(k: int) -> float:
	for i in changes.size():
		if changes[i].has("fall") and started[i] >= 0.0 and k in changes[i].get("balls", range(slots.size())):
			return float(changes[i]["fall"])
	return 1900.0


func _slope_on() -> bool:
	return slope.size() == 2 and _slope_at >= 0.0 and clock >= _slope_at - 0.0001


## Height of the middle of a ball that touches the slope at x (INF beside it).
func _slope_y(x: float) -> float:
	var a := _slope_ball(slope[0])
	var b := _slope_ball(slope[1])
	if x < minf(a.x, b.x) or x > maxf(a.x, b.x):
		return INF
	return lerpf(a.y, b.y, (x - a.x) / (b.x - a.x))


## A point of the slope's top, moved out by the radius of a ball.
func _slope_ball(q: Vector2) -> Vector2:
	var n := (slope[1] - slope[0]).orthogonal().normalized()
	return q + (n if n.y < 0.0 else -n) * ball_radius


## ---- validators -----------------------------------------------------------------------------------

func trigger_rects() -> Array[Rect2]:
	var out := super()
	for r in change_zones:
		out.append(Rect2(r.position + position, r.size))
	return out


func can_hurt() -> bool:
	return carries.is_empty()


func dynamic_reach() -> bool:
	return true


func _draw() -> void:
	super()
	if Game.debug_overlay:
		draw_arc(center, radius, 0.0, TAU, 48, UiTheme.C.red, 1.0)
		for r in change_zones:
			draw_rect(r, UiTheme.C.gold, false, 1.0)
