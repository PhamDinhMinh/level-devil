class_name RotatingBody
extends TrapBase
## A terrain piece that turns (Batch 04 engine component; reference L20, docs/research/batch04_l20_measured.md): a
## wall that swings over the room, planks that turn about their centres, a hinged plank, a rocking square, 180° flip
## panels, a bar that carries Nib along a path. One box (`rect`, stage coords at rest) turns about `pivot` (anywhere,
## also off the box) and may move as well. Its collision follows the angle, it passes through static terrain, carries
## a standing Nib (engine platform velocity, the turn included) and kills him (cause crush) when it drives him into
## another solid. At rest it is drawn as plain terrain (VTC).
##
## Firing runs `steps` in order (loop = true repeats them). Angles are degrees, clockwise positive, 0 = at rest.
##   "omega": float     turn at this speed (deg/s) for "time" s; without "time" it never stops
##   "angle": float     turn to this absolute angle in "time" s at constant speed
##   "to": Vector2      in the same step, move to this offset from rest, in "time" s, or at "speed" pt/s
##   "wait": float      pause before the step
##   "hold": int        wait until hold zone N (hold_triggers[N], hold_require) has been entered
##   "within": float    with "hold": only an entry in the first "within" s after the step's turn comes counts (Nib already
##                      inside counts too); without one the sequence ends there (L20 S4: the lower panel flips only
##                      under a Nib who is on it while the plug falls)
##   "until": int       the step ends as soon as hold zone N is entered (L20 S2: the plank turns back at its middle)
##   "solid": false     no collision during this step (a panel Nib falls through while it flips)
##   "hide": true       gone at the end of the step
##   "snap": true       the angle is set back to 0 at the end (after a 180° flip of a centre-pivot panel: the box lies
##                      on its rest place again, so it is drawn and stands as plain terrain)
## Every step emits step_started(body, i) once its wait is over (chains: fire_signal = "step_started").

signal step_started(body: RotatingBody, index: int)

const DEEP := 1.5               ## Overlap (pt) beyond which Nib is pushed out; less is ordinary standing contact.
const MAX_SHOVE := 16.0         ## Longest sideways shove in one frame (pt); needing more = caught under the box.

@export var rect := Rect2(300, 480, 336, 48)
@export var pivot := Vector2(468, 504)
@export var trigger_rect := Rect2()
@export var steps: Array[Dictionary] = []
@export var loop := false
@export var hold_triggers: Array[Rect2] = []
@export var hold_require: TriggerZone.Require = TriggerZone.Require.ANY
@export var crush := true
## Batch 07 (reference L31 S4, the slanted roof), off by default: the angle (deg) the box has at rest; the steps' angles are counted from it.
## behind_terrain draws it behind the terrain (it slides out of a wall).
@export var tilt := 0.0
@export var behind_terrain := false

var body: AnimatableBody2D
var shape: CollisionShape2D
var angle := 0.0                ## Degrees now.
var offset := Vector2.ZERO
var step_index := -1
var crushed_count := 0
var _vis: BlockVisual
var _phase := 0                 ## 0 hold, 1 wait, 2 act.
var _t := 0.0
var _dur := 0.0
var _from_a := 0.0
var _from_o := Vector2.ZERO
var _hold_hit: Array[bool] = []
var _hold_zones: Array[TriggerZone] = []


func _build() -> void:
	def_id = &"rotating_body"
	body = AnimatableBody2D.new()
	body.name = "Body"
	body.collision_layer = 1 << 0
	body.collision_mask = 0
	body.sync_to_physics = false
	body.position = pivot
	add_child(body)
	shape = CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = rect.size
	shape.shape = s
	shape.position = rect.get_center() - pivot
	body.add_child(shape)
	_vis = BlockVisual.new()
	_vis.rect = rect
	_vis.bleed_bottom = 0.0
	_vis.bleed_moving = false
	add_child(_vis)          # not under the body: see _place
	if behind_terrain:
		_vis.z_index = 0     # after add_child: BlockVisual._ready sets z 1
	if trigger_rect.size != Vector2.ZERO:
		_add_zone(trigger_rect)
	for i in hold_triggers.size():
		var z := TriggerZone.new()
		z.name = "Hold%d" % i
		z.rect = hold_triggers[i]
		z.require = hold_require
		add_child(z)
		_hold_zones.append(z)
		z.player_entered.connect(func(_p: Player) -> void: _hold_hit[i] = true)


func _restore() -> void:
	angle = 0.0
	offset = Vector2.ZERO
	step_index = -1
	_phase = 0
	_t = 0.0
	_hold_hit.resize(hold_triggers.size())
	_hold_hit.fill(false)
	_place()
	body.visible = true
	_vis.visible = true
	shape.set_deferred("disabled", false)


func _place() -> void:
	body.position = pivot + offset
	body.rotation = deg_to_rad(angle + tilt)
	# The picture turns with the body but has its own node with the origin of the stage: the engine rounds every node's position to a
	# pixel, and a turning centre on half a pixel put the panels of 020·4 one pixel beside the floor they pretend to be (2026-12-22).
	_vis.transform = Transform2D(body.rotation, pivot + offset - pivot.rotated(body.rotation))


func _on_trigger(_player: Player) -> void:
	if tells():
		_cue("trap")
	_start(0)


## VTC: the first step's wait shows and plays nothing; the cue comes with the motion (_begin).
func pre_motion_time() -> float:
	return float(steps[0].get("wait", 0.0)) if not steps.is_empty() else 0.0


func _start(i: int) -> void:
	if i >= steps.size():
		if loop and not steps.is_empty():
			i = 0
		else:
			step_index = -1
			_set_state(State.AFTER)
			return
	step_index = i
	_phase = 0
	_t = 0.0
	if steps[i].has("within"):
		var h := int(steps[i].get("hold", -1))
		if h >= 0 and h < _hold_zones.size():
			_hold_hit[h] = false
			_hold_zones[h].rearm()      # an entry before this step did not count


func _physics_process(delta: float) -> void:
	if body == null or step_index < 0:
		return
	var st: Dictionary = steps[step_index]
	if _phase == 0:
		var h := int(st.get("hold", -1))
		if h >= 0 and h < _hold_hit.size() and not _hold_hit[h]:
			_t += delta
			if st.has("within") and _t >= float(st["within"]):
				step_index = -1
				_set_state(State.AFTER)
			return
		_phase = 1
		_t = 0.0
	if _phase == 1:
		_t += delta
		if _t < float(st.get("wait", 0.0)) - 0.0001:
			return
		_begin(st)
	_t += delta
	var k := 1.0 if _dur <= 0.0 else clampf(_t / _dur, 0.0, 1.0)
	if st.has("omega"):
		angle = _from_a + float(st["omega"]) * (_t if _dur == INF else minf(_t, _dur))
	elif st.has("angle"):
		angle = lerpf(_from_a, float(st["angle"]), k)
	if st.has("to"):
		offset = _from_o.lerp(st["to"], k)
	var before := body.global_transform
	_place()
	if not shape.disabled:
		_meet(before)
	var until := int(st.get("until", -1))
	if (_dur != INF and _t >= _dur - 0.0001) or (until >= 0 and until < _hold_hit.size() and _hold_hit[until]):
		_end(st)


func _begin(st: Dictionary) -> void:
	_phase = 2
	_t = 0.0
	_from_a = angle
	_from_o = offset
	if st.has("time"):
		_dur = float(st["time"])
	elif st.has("to") and st.has("speed"):
		_dur = offset.distance_to(st["to"]) / maxf(float(st["speed"]), 1.0)
	else:
		_dur = INF if st.has("omega") else 0.0
	if not st.get("solid", true):
		shape.disabled = true
	if step_index == 0 and not tells():
		_cue("trap")
	step_started.emit(self, step_index)


func _end(st: Dictionary) -> void:
	if not st.get("solid", true):
		shape.disabled = false
	if st.get("hide", false):
		body.visible = false
		_vis.visible = false
		shape.set_deferred("disabled", true)
	if st.get("snap", false):
		angle = 0.0
		_place()
	if not st.get("solid", true) and not st.get("hide", false):
		_settle()
		_meet(body.global_transform)     # it became solid around a Nib who is falling through: out, or crushed
	_start(step_index + 1)


## The turn without collision, and the jump back of a snap, are no motion a Nib who lands now may inherit (as platform
## velocity they threw him out of the room): the server takes the body at its place, with no speed.
func _settle() -> void:
	var rid := body.get_rid()
	PhysicsServer2D.body_set_mode(rid, PhysicsServer2D.BODY_MODE_STATIC)
	PhysicsServer2D.body_set_mode(rid, PhysicsServer2D.BODY_MODE_KINEMATIC)
	PhysicsServer2D.body_set_state(rid, PhysicsServer2D.BODY_STATE_TRANSFORM, body.global_transform)


## The box's corners now (global), clockwise from its top-left at rest.
func corners() -> PackedVector2Array:
	var r := Rect2(rect.position - pivot, rect.size)
	return body.global_transform * PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])


## The shortest push that frees the upright box `f` from the turned box, or ZERO (separating axes).
func overlap_push(f: Rect2) -> Vector2:
	var c := corners()
	var fc := PackedVector2Array([f.position, Vector2(f.end.x, f.position.y), f.end, Vector2(f.position.x, f.end.y)])
	var best := INF
	var out := Vector2.ZERO
	for ax: Vector2 in [Vector2.RIGHT, Vector2.DOWN, body.global_transform.x.normalized(), body.global_transform.y.normalized()]:
		var a := _span(c, ax)
		var b := _span(fc, ax)
		var fwd := a.y - b.x            # push Nib along +ax
		var back := b.y - a.x           # push Nib along −ax
		if fwd <= 0.0 or back <= 0.0:
			return Vector2.ZERO
		if minf(fwd, back) < best:
			best = minf(fwd, back)
			out = ax * fwd if fwd < back else -ax * back
	return out


static func _span(pts: PackedVector2Array, ax: Vector2) -> Vector2:
	var lo := INF
	var hi := -INF
	for q in pts:
		var d := q.dot(ax)
		lo = minf(lo, d)
		hi = maxf(hi, d)
	return Vector2(lo, hi)


## The shortest sideways push that frees `f`, as a signed x distance (INF = none).
func side_push(f: Rect2) -> float:
	var c := corners()
	var fc := PackedVector2Array([f.position, Vector2(f.end.x, f.position.y), f.end, Vector2(f.position.x, f.end.y)])
	var best := INF
	for ax: Vector2 in [Vector2.RIGHT, body.global_transform.x.normalized(), body.global_transform.y.normalized()]:
		if absf(ax.x) < 0.01:
			continue
		var a := _span(c, ax)
		var b := _span(fc, ax)
		for d: float in [(a.y - b.x) / ax.x, (a.x - b.y) / ax.x]:
			if absf(d) < absf(best):
				best = d
	return best


## Nib caught by the box after this frame's move: pushed out the short way; when a floor or ceiling stops that, shoved
## sideways if a small shove frees him; crushed when neither can.
## A standing Nib is moved by the engine after this, so what the box itself moved under his feet is no overlap: pushing
## him for it would walk him down a sliding slope.
func _meet(before: Transform2D) -> void:
	var p := stage_player()
	if p == null or not p.is_active():
		return
	var push := overlap_push(p.feet_rect())
	var slack := DEEP
	if p.is_on_floor() and push.y < 0.0:
		slack += (body.global_transform * (before.affine_inverse() * p.global_position) - p.global_position).length()
	if push != Vector2.ZERO and push.normalized().y <= -cos(p.floor_max_angle) and not p.is_on_floor() \
			and p.velocity.y >= 0.0 and Engine.get_physics_frames() - p.last_jump_frame > 2:
		# a top that comes up faster than the floor snap follows: he has landed and stands on it, so he does not fall
		# on through its corner and a jump press counts
		p.hold_footing()
		p.velocity.y = 0.0
	if push.length() <= slack:
		return
	if _try_push(p, push):
		return
	var dx := side_push(p.feet_rect())
	if absf(dx) <= MAX_SHOVE and _try_push(p, Vector2(dx, 0)):
		return
	if crush:
		crushed_count += 1
		p.die(&"crush")


func _try_push(p: Player, push: Vector2) -> bool:
	p.add_collision_exception_with(body)
	var col := p.move_and_collide(push, true)
	p.remove_collision_exception_with(body)
	if col != null:
		return false
	p.global_position += push
	return true


## A point given in rest coordinates, carried by the body (stage coords): hazards that ride on it.
func carried(rest_point: Vector2) -> Vector2:
	return pivot + offset + (rest_point - pivot).rotated(deg_to_rad(angle + tilt))


func solid_rects() -> Array[Rect2]:
	return [Rect2(rect.position + position, rect.size)]


func dynamic_reach() -> bool:
	return true


func trigger_rects() -> Array[Rect2]:
	var out := super()
	for r in hold_triggers:
		out.append(Rect2(r.position + position, r.size))
	return out
