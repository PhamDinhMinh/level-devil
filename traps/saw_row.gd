extends TrapBase
## Batch 13 (reference L43 S2, docs/research/batch13_l43_measured.md): a row of ordinary saws that slides sideways as one piece, out at one side of
## the room and in at the other. One plain formula, the same in every life: saw k stands at first + k · pitch + the way gone so far, wrapped
## over count · pitch (the walls hide the seam). The clock starts when Nib has control.
##   y, first, pitch, count   the row at the start of a life (centres, stage coords); left = where the wrapped row begins (behind the left wall)
##   holes       places without a saw at the start
##   radius      of all saws; speed: pt/s, + = to the right
##   changes     what turns a number into another one, each time its source fires (change_with[i] triggers; "with": index of the source):
##     "after": float    so many seconds later
##     "speed": float    from now on (0 = the row stands)
##     "turn": true      the same speed the other way
##     "radius": float   all saws, linear in "time" s
##     "fill": int       a saw grows in that hole in "time" s
##     "y": float        the whole row goes to this height at "rate" pt/s (0 = at once)
##     "x": float        saw 0 stands at this x at once (only while nobody can see the row)
##     "show": bool      the row is there / is not there
##     "quiet": true     without the sound of a trap
##   start_hidden   not there at the start (see "show")
##   carries     a MovingExit whose door stands in the row in place of saw `door_at`, its foot DOOR_HALF under the middle of the row, as long
##               as the row is shown
## Death: the row goes on as it was, nothing new starts. Signal change_started(row, i).

signal change_started(row: Node, index: int)

const DOOR_HALF := 24.0

@export var y := 360.0
@export var first := 0.0
@export var pitch := 228.0
@export var count := 6
@export var left := -36.0
@export var holes: Array[int] = []
@export var radius := 24.0
@export var hazard_inset := 2.0
@export var speed := 150.0
@export var change_with: Array[NodePath] = []
@export var changes: Array[Dictionary] = []
@export var start_hidden := false
@export var carries: NodePath
@export var door_at := -1

var discs: Array[SawDisc] = []
var offset := 0.0
var speed_now := 0.0
var radius_now := 0.0
var y_now := 0.0
var shown := true
var _full: Array[float] = []        ## 0 = a hole … 1 = a whole saw, for each place.
var _fill: Array[float] = []        ## How fast a hole is filled (1/s); 0 = not.
var _r_to := 0.0
var _r_rate := 0.0
var _y_to := 0.0
var _y_rate := 0.0
var _wait_control := true


func _build() -> void:
	def_id = &"saw_row"
	for k in count:
		var s := SawDisc.new()
		s.name = "Saw%d" % k
		s.r = radius
		s.inset = hazard_inset
		s.z_index = 0
		add_child(s)
		discs.append(s)
	_connect_sources.call_deferred()


func _connect_sources() -> void:
	for i in changes.size():
		var src := get_node_or_null(change_with[int(changes[i]["with"])]) as TrapBase
		if src:
			src.triggered.connect(func(_t: TrapBase) -> void:
				var wait := float(changes[i].get("after", 0.0))
				if wait > 0.0:
					_after(wait, _change.bind(i))
				else:
					_change(i))


func _restore() -> void:
	offset = 0.0
	speed_now = speed
	radius_now = radius
	_r_to = radius
	_r_rate = 0.0
	y_now = y
	_y_to = y
	_y_rate = 0.0
	shown = not start_hidden
	_wait_control = true
	_full.resize(count)
	_fill.resize(count)
	_fill.fill(0.0)
	for k in count:
		_full[k] = 0.0 if k in holes else 1.0
	_place()


func _change(i: int) -> void:
	var p := stage_player()
	if not enabled or p == null or not p.is_active():
		return
	var c := changes[i]
	if state == State.BEFORE:
		trigger_count += 1
		_set_state(State.TRIGGERED)
		triggered.emit(self)
	var time := maxf(float(c.get("time", 0.0)), 0.001)
	if c.has("speed"):
		speed_now = float(c["speed"])
	if c.get("turn", false):
		speed_now = -speed_now
	if c.has("radius"):
		_r_to = float(c["radius"])
		_r_rate = absf(_r_to - radius_now) / time
	if c.has("fill"):
		_fill[int(c["fill"])] = 1.0 / time
	if c.has("x"):
		offset = float(c["x"]) - first
	if c.has("show"):
		shown = bool(c["show"])
	if c.has("y"):
		_y_to = float(c["y"])
		_y_rate = float(c.get("rate", 0.0))
		if _y_rate <= 0.0:
			y_now = _y_to
	if not c.get("quiet", false):
		_cue("trap")
	change_started.emit(self, i)


func _physics_process(delta: float) -> void:
	if discs.is_empty() or not enabled:
		return
	if _wait_control:
		var p := stage_player()
		if p == null or not p.is_active() or not p.input_enabled:
			return
		_wait_control = false
	offset += speed_now * delta
	radius_now = move_toward(radius_now, _r_to, _r_rate * delta)
	y_now = move_toward(y_now, _y_to, _y_rate * delta)
	for k in count:
		_full[k] = minf(_full[k] + _fill[k] * delta, 1.0)
		discs[k].art.rotation += (9.0 if speed_now >= 0.0 else -9.0) * delta
	_place()


func saw_x(k: int) -> float:
	return left + fposmod(first + k * pitch + offset - left, count * pitch)


func _place() -> void:
	for k in discs.size():
		var s := discs[k]
		s.position = Vector2(saw_x(k), y_now)
		var r := radius_now * _full[k]
		var there := shown and k != door_at and _full[k] > 0.0
		if there and not is_equal_approx(s.r, maxf(r, 1.0)):
			s.set_radius(r)
		if s.live != there:
			s.set_live(there)
	if shown and door_at >= 0 and not carries.is_empty():
		var ex := get_node_or_null(carries) as MovingExit
		if ex and ex.door:
			ex.door.position = ex.to_local(to_global(Vector2(saw_x(door_at), y_now + DOOR_HALF)))


func can_hurt() -> bool:
	return not support_only
