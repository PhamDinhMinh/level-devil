class_name SpringTrap
extends TrapBase
## Phase 4.2 (reference L7 Springs): a bounce pad that is itself a trap. It launches like the
## Spring interactable (land on top → spring_velocity, not cut by releasing jump), but it can move,
## hide or change its launch through `steps`, each step waiting for an event first:
##   "on": "now"       run at once (default)
##         "bounce"    wait for the next bounce on this pad
##         "approach"  wait for the player to enter approach_rect (approach_require)
##   "to": Vector2     offset of the pad from pad_pos (tween over "time", default 0.3 s)
##   "wait": float     delay before the move
##   "hide": bool      the pad vanishes (no collision, no bounce) at the end of the step
##   "show": bool      the pad comes back at the end of the step
##   "launch": float   from this step on, launch with this vy (negative = up); 0 = tuning value
##   "launch_x": float from this step on, also set velocity.x (a sideways throw)
## The trap fires (state TRIGGERED, `triggered`, chains) on the first bounce or approach, whichever
## comes first; `steps` start then. A pad standing on a moving block rides it if `ride` names one.
## form_filter: which body forms bounce (Body Rule, L9): ANY, NORMAL (body_scale 1) or CHANGED.
## look DOOR (reference L10 S4, U9): the pad is a door that bounces instead of letting Nib in; with
## steps such as [{"on": "bounce", "wait": 0.25, "to": Vector2(600, 0), "time": 4.2},
## {"to": Vector2(600, 400), "time": 0.5, "hide": true}] it slides away under the bouncing player and
## falls; the real door is a MovingExit chained to it (fire_with + chain_delay) that hops in.
## scoop: while the pad is moving, touching the side of a Nib who stands on the pad's own floor
## launches him as a bounce (007·1 A2: a spring that slides after Nib throws him into the hood
## instead of shoving him along the floor).

enum FormFilter { ANY, NORMAL, CHANGED }
enum Look { SPRING, DOOR }

const SPRING_SIZE := Vector2(24, 18)
const DOOR_SIZE := Vector2(30, 48)
const EDGE_SLOP := 1.5

@export var pad_pos := Vector2(100, 300)          ## Bottom-centre, stage-local.
@export var launch := 0.0                         ## vy; 0 = player.tuning.spring_velocity.
@export var launch_x := 0.0
@export var approach_rect := Rect2()
@export var approach_require: TriggerZone.Require = TriggerZone.Require.ANY
@export var steps: Array[Dictionary] = []
@export var start_hidden := false
@export var form_filter: FormFilter = FormFilter.ANY
@export var ride: NodePath                        ## A MovingBlock the pad sits on (moves with it).
@export var look: Look = Look.SPRING
@export var scoop := false
## Phase 4.4 (reference L16 S3: a pad that bounces Nib while it rises): how far his feet may be from the pad's top and
## still count as on it. A rising pad is up to two frames ahead of him. Default 2 = as before.
@export var stand_slop := 2.0

var SIZE := SPRING_SIZE

signal bounced(trap: SpringTrap)

var pad: AnimatableBody2D
var sprite: Sprite2D
var bounce_count := 0
var offset := Vector2.ZERO
var is_hidden := false
var _launch := 0.0
var _launch_x := 0.0
var _cooldown := 0.0
var _step := -1
var _waiting := ""             ## Event the current step waits for ("" = none).
var _ride_block: MovingBlock
var _fired_by := ""            ## The event that fired the trap (step 0 may wait for another one).
var _prev_pad := Vector2.INF   ## Pad position last frame (scoop: is the pad moving?).


func _build() -> void:
	def_id = &"spring_trap"
	SIZE = DOOR_SIZE if look == Look.DOOR else SPRING_SIZE
	pad = AnimatableBody2D.new()
	pad.name = "Pad"
	pad.collision_layer = 1 << 0
	pad.collision_mask = 0
	pad.sync_to_physics = false
	add_child(pad)
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = SIZE
	cs.shape = r
	cs.position = Vector2(0, -SIZE.y / 2.0)
	pad.add_child(cs)
	sprite = Sprite2D.new()
	sprite.texture = _tex(false)
	sprite.centered = false
	sprite.scale = Vector2(3, 3)
	sprite.position = Vector2(-SIZE.x / 2.0, -SIZE.y)
	pad.add_child(sprite)
	if approach_rect.size != Vector2.ZERO:
		var z := TriggerZone.new()
		z.name = "Approach"
		z.rect = approach_rect
		z.require = approach_require
		add_child(z)
		z.player_entered.connect(func(p: Player) -> void: _event("approach", p))


func _restore() -> void:
	bounce_count = 0
	_cooldown = 0.0
	_step = -1
	_waiting = ""
	_fired_by = ""
	_launch = launch
	_launch_x = launch_x
	offset = Vector2.ZERO
	_place()
	_set_hidden(start_hidden)
	sprite.texture = _tex(false)
	_prev_pad = Vector2.INF


func _tex(pressed: bool) -> Texture2D:
	if look == Look.DOOR:
		return ExitDoor.TEX
	return Spring.TEX_PRESSED if pressed else Spring.TEX


func _connect_chain() -> void:
	super()
	_ride_block = get_node_or_null(ride) as MovingBlock if not ride.is_empty() else null


func _set_hidden(h: bool) -> void:
	is_hidden = h
	pad.visible = not h
	(pad.get_child(0) as CollisionShape2D).set_deferred("disabled", h)


func _place() -> void:
	var base := pad_pos + offset
	if _ride_block:
		base += _ride_block.offset
	pad.position = base


## Top of the pad (stage-local).
func top_y() -> float:
	return pad.position.y - SIZE.y


func _form_ok(p: Player) -> bool:
	match form_filter:
		FormFilter.NORMAL:
			return p.body_scale.is_equal_approx(Vector2.ONE)
		FormFilter.CHANGED:
			return not p.body_scale.is_equal_approx(Vector2.ONE)
	return true


func is_standing_on(p: Player) -> bool:
	var feet := p.global_position - global_position
	# + EDGE_SLOP: the physics margin lets feet rest up to ≈ 1 pt past the edge (a pad sliding away
	# carried a rider on its corner without launching him, 007·3).
	var half := SIZE.x / 2.0 + p.tuning.collider_size.x * p.body_scale.x / 2.0 + EDGE_SLOP
	return p.is_on_floor() and absf(feet.y - top_y()) <= stand_slop and absf(feet.x - pad.position.x) < half


## scoop: the moving pad meets the side of a Nib standing on the floor the pad stands on.
func is_scooping(p: Player, moving: bool) -> bool:
	if not scoop or not moving:
		return false
	var feet := p.global_position - global_position
	var half := SIZE.x / 2.0 + p.tuning.collider_size.x * p.body_scale.x / 2.0 + EDGE_SLOP
	return p.is_on_floor() and absf(feet.y - pad.position.y) <= 2.0 and absf(feet.x - pad.position.x) < half


func _physics_process(delta: float) -> void:
	if _ride_block:
		_place()
	var moving := _prev_pad != Vector2.INF and not pad.position.is_equal_approx(_prev_pad)
	_prev_pad = pad.position
	_cooldown -= delta
	if is_hidden or not enabled or _cooldown > 0.0:
		return
	var p := stage_player()
	if p == null or not p.is_active() or not _form_ok(p):
		return
	if not is_standing_on(p) and not is_scooping(p, moving):
		return
	p.launch(_launch if _launch != 0.0 else p.tuning.spring_velocity)
	if _launch_x != 0.0:
		p.push_x(_launch_x, 6)
	bounce_count += 1
	_cooldown = 0.15
	Audio.play("spring")
	sprite.texture = _tex(true)
	_after(0.1, func() -> void: sprite.texture = _tex(false))
	bounced.emit(self)
	_event("bounce", p)


func _event(kind: String, p: Player) -> void:
	if state == State.BEFORE:
		_fired_by = kind
		fire(p)          # → _on_trigger starts the steps (the event that fired does not count twice)
		return
	if _waiting == kind:
		_waiting = ""
		_continue(_step)


func _on_trigger(_p: Player) -> void:
	_cue("trap")
	_run(0)


func _run(i: int) -> void:
	if i >= steps.size():
		_set_state(State.AFTER)
		return
	_step = i
	var on: String = steps[i].get("on", "now")
	if on != "now" and not (i == 0 and on == _fired_by):
		_waiting = on
		return
	_continue(i)


func _continue(i: int) -> void:
	var st: Dictionary = steps[i]
	if st.has("launch"):
		_launch = float(st["launch"])
	if st.has("launch_x"):
		_launch_x = float(st["launch_x"])
	var t := _tween()
	var wait: float = float(st.get("wait", 0.0))
	if wait > 0.0:
		t.tween_interval(wait)
	if st.has("to"):
		t.tween_method(func(v: Vector2) -> void:
			offset = v
			_place(), offset, st["to"], maxf(0.01, float(st.get("time", 0.3))))
	var g := _gen
	t.tween_callback(func() -> void:
		if g != _gen:
			return
		if st.get("hide", false):
			_set_hidden(true)
		if st.get("show", false):
			_set_hidden(false)
		_run(i + 1))


func can_hurt() -> bool:
	return false


func solid_rects() -> Array[Rect2]:
	if start_hidden:
		return []
	var sz := DOOR_SIZE if look == Look.DOOR else SPRING_SIZE    # also before _build (validators)
	return [Rect2(pad_pos + position - Vector2(sz.x / 2.0, sz.y), sz)]


## Home and every step position where the pad is not hidden (validator: springs that move or rise
## from a slot still launch). A pad riding a MovingBlock (`ride`) is also given at each of the
## block's stops.
func spring_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for rr in _pad_path():
		if not rr in out:
			out.append(rr)
	return out


## A pad that moves through its steps carries a bouncing rider along (validator: 007·3 runaway).
func carry_stops() -> Array[Rect2]:
	var path := _pad_path()
	return path if path.size() >= 2 else ([] as Array[Rect2])


## Every place the pad shows, in order: home, then each step's end (hidden places skipped), then
## the same shifted by each stop of the block it rides.
func _pad_path() -> Array[Rect2]:
	var out: Array[Rect2] = []
	var sz := DOOR_SIZE if look == Look.DOOR else SPRING_SIZE   # 010·4: a decoy door bounces too
	var offs: Array[Vector2] = []
	var off := Vector2.ZERO
	var hidden := start_hidden
	if not hidden:
		offs.append(off)
	for st in steps:
		if st.has("to"):
			off = st["to"]
		if st.get("hide", false):
			hidden = true
		if st.get("show", false):
			hidden = false
		if not hidden:
			offs.append(off)
	var rides: Array[Vector2] = [Vector2.ZERO]
	var blk := get_node_or_null(ride) as MovingBlock if not ride.is_empty() else null
	if blk:
		var home := blk.block_rect.position + blk.position
		for stop in blk.carry_stops():
			var d := stop.position - home
			if not d in rides:
				rides.append(d)
	for d in rides:
		for o in offs:
			out.append(Rect2(pad_pos + o + d + position - Vector2(sz.x / 2.0, sz.y), sz))
	return out


func trigger_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	if approach_rect.size != Vector2.ZERO:
		out.append(Rect2(approach_rect.position + position, approach_rect.size))
	return out
