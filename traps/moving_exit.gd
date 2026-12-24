class_name MovingExit
extends TrapBase
## Trap #15 (Stage 04): the exit door hops along anchors. Trigger i sends the door from anchor i
## to anchor i+1 in a hop_time arc; the door cannot be entered while hopping. Max hops = anchors-1.

@export var anchors: Array[Vector2] = [Vector2(615, 288), Vector2(805, 216), Vector2(69, 144)]
@export var triggers: Array[Rect2] = [Rect2(552, 192, 48, 96), Rect2(742, 120, 48, 96)]
@export var hop_time := 0.35
@export var arc_height := 60.0
## Phase 4.2 (010): per-hop overrides, index = hop number (missing or < 0 → the defaults above). A
## negative arc dips the door below the floor (it is drawn behind the terrain): "sinks and comes up
## somewhere else" (L10 S1 R4); a slide is an arc of 0.
@export var hop_arcs: Array[float] = []
@export var hop_times: Array[float] = []
## Per hop: true = the door stays open while it moves, so Nib can catch it (010·3 R2: the door runs for
## the spike bed); default false (the door cannot be entered mid-hop).
@export var hop_open: Array[bool] = []
## Phase 4.3: the door is also entered on overlap in the air (ExitDoor.enter_airborne; default off).
@export var door_enter_airborne := false
## Batch 03 D12 (reference L13 S3, the door that rises on its pedestal at a constant speed): true = every hop
## moves the door in a straight line at constant speed (no arc, no easing). Default false = the arcs above.
@export var hop_linear := false
## Phase 4.4 (reference L16 S5, L18 S4): per hop, true = the door runs the other way round: out of the room at one side
## and in at the other, at constant speed over hop_time. wrap_x = the x (feet) where it leaves and comes in. Nib does not wrap.
@export var hop_wrap: Array[bool] = []
@export var wrap_x := Vector2(-40, 1336)
## Phase 4.4 (reference L16 S1: Nib crosses the second line long before the door's first hop): true = only the zone of
## the next hop is armed, so a line crossed before its turn is not used up. Default false = as before.
@export var zones_in_turn := false
## Phase 4.4 (reference L19 S4: a door that rises one stop per button), both off by default:
##   zones_any_order  every zone makes the next hop once, whichever comes first (a zone entered mid-hop waits its turn).
##   pedestal         > (0, 0): a terrain column (width, height) under the door that moves with it.
@export var zones_any_order := false
@export var pedestal := Vector2.ZERO
## Batch 06 (Level 030, our own design), off by default: a door that only runs away. It looks like every other and cannot be entered at any
## of its stops; once it has made its last hop it is gone. (The exit of the stage is another MovingExit.)
@export var runs_away := false
## Batch 08 (Level 033, stage 5: the door stops a step short of him and then comes on), off by default: hop_after[i] >= 0 = that many seconds
## after hop i has ended the next hop starts by itself, without a zone. Missing or < 0 = it waits for its zone, as before.
@export var hop_after: Array[float] = []
## Batch 09 (reference L37 S5: the door shrinks away and grows again at the other end), off by default: hop_vanish[i] = (out, gap, in): in hop i
## the door does not travel. It shrinks to its middle in `out` s, is gone for `gap` s and grows at the next anchor in `in` s (hop_times, arcs
## and wrap do not count for that hop). It cannot be entered before it stands there in full. Missing or ZERO = it travels, as before.
@export var hop_vanish: Array[Vector3] = []

## Batch 11 (reference L41 S2, S4), off by default: hop_flip[i] = in hop i the door travels in a straight line, shrinks to nothing on the first half
## and grows on the second, upside down: it hangs from an underside then (or stands again, if it hung). It cannot be entered during that hop.
## With `turned` it hangs from the start.
@export var hop_flip: Array[bool] = []
@export var turned := false

## Batch 13 (Level 043, stage 3: the door throws him out), off by default: hop_throw[i] > 0 = in the moment hop i starts Nib is thrown up at
## that speed (pt/s), as by a spring.
@export var hop_throw: Array[float] = []

signal hop_started(exit: MovingExit, index: int)

var door: ExitDoor
var hop_index := 0
var hopping := false
var _waiting_hops := 0


func _build() -> void:
	def_id = &"moving_exit"
	door = ExitDoor.new()
	door.name = "Door"
	door.enter_airborne = door_enter_airborne
	add_child(door)
	if pedestal != Vector2.ZERO:
		_build_pedestal()
	for i in triggers.size():
		var z := TriggerZone.new()
		z.name = "Trigger%d" % (i + 1)
		z.rect = triggers[i]
		z.require = zone_require          # R3: e.g. AIRBORNE (the door hops while Nib is over a hole)
		z.require_dir = zone_dir
		z.max_speed = zone_max_speed
		add_child(z)
		var idx := i
		z.player_entered.connect(func(p: Player) -> void: _on_zone(idx, p))


func _restore() -> void:
	hop_index = 0
	hopping = false
	_waiting_hops = 0
	door.position = anchors[0]
	_scale_door(1.0)
	door.show_at(1.0, turned)
	door.enabled = not runs_away
	door.visible = true
	_arm_turn()


func _arm_turn() -> void:
	if not zones_in_turn:
		return
	for i in triggers.size():
		(get_node("Trigger%d" % (i + 1)) as TriggerZone).armed = enabled and i == hop_index


func _sync_zones() -> void:
	super()
	_arm_turn()


func _build_pedestal() -> void:
	var r := Rect2(Vector2(-pedestal.x / 2.0, 0.0), pedestal)
	door.position = anchors[0]
	var b := AnimatableBody2D.new()
	b.name = "Pedestal"
	b.collision_layer = 1 << 0
	b.collision_mask = 0
	b.sync_to_physics = false
	var cs := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = r.size
	cs.shape = shape
	cs.position = r.get_center()
	b.add_child(cs)
	var vis := BlockVisual.new()
	vis.rect = r
	vis.bleed_bottom = 0.0
	b.add_child(vis)
	door.add_child(b)
	vis.z_index = 0        # after add_child: BlockVisual._ready sets z 1


func max_hops() -> int:
	return anchors.size() - 1


func _on_zone(i: int, player: Player) -> void:
	if zones_any_order and hopping:
		_waiting_hops += 1
		return
	if not enabled or hopping or (i != hop_index and not zones_any_order) or hop_index >= max_hops():
		return
	if state == State.BEFORE:
		trigger_count += 1
		_set_state(State.TRIGGERED)
		triggered.emit(self)
		if player:
			player.play_surprise()
	_hop()


## Fired by a chain (fire_with / fire()): the door makes its next hop, like entering its zone.
## Used for a door that arrives from off-screen once a sequence ends (L002 s05).
func _on_trigger(player: Player) -> void:
	if player:
		player.play_surprise()
	if not hopping and hop_index < max_hops():
		_hop()


func _hop() -> void:
	hopping = true
	door.enabled = not runs_away and hop_index < hop_open.size() and hop_open[hop_index]
	_cue("trap")
	if hop_index < hop_throw.size() and hop_throw[hop_index] > 0.0 and stage_player():
		Audio.play("spring")
		stage_player().launch(-hop_throw[hop_index])
	hop_started.emit(self, hop_index)
	var from: Vector2 = anchors[hop_index]
	var to: Vector2 = anchors[hop_index + 1]
	var arc := hop_arcs[hop_index] if hop_index < hop_arcs.size() else arc_height
	var dur := hop_times[hop_index] if hop_index < hop_times.size() and hop_times[hop_index] >= 0.0 else hop_time
	var peak := (minf(from.y, to.y) - arc) if arc >= 0.0 else (maxf(from.y, to.y) - arc)
	var flip := hop_index < hop_flip.size() and hop_flip[hop_index]
	var hung := door.ceiling
	if flip:
		door.enabled = false
	if hop_linear or flip:
		peak = (from.y + to.y) / 2.0     # a quadratic Bézier with the mid control point is the straight line
	var wrap := hop_wrap.size() > hop_index and hop_wrap[hop_index]
	var out_x := wrap_x.y if to.x < from.x else wrap_x.x      # away from the target
	var in_x := wrap_x.x if to.x < from.x else wrap_x.y
	var t := _tween()
	var gone: Vector3 = hop_vanish[hop_index] if hop_index < hop_vanish.size() else Vector3.ZERO
	if gone != Vector3.ZERO:
		door.enabled = false
		t.tween_method(_scale_door, 1.0, 0.0, maxf(0.01, gone.x))
		t.tween_callback(func() -> void: door.position = to)
		t.tween_interval(gone.y)
		t.tween_method(_scale_door, 0.0, 1.0, maxf(0.01, gone.z))
		t.tween_callback(_hop_done)
		return
	t.tween_method(func(k: float) -> void:
		if wrap:
			var a := absf(out_x - from.x)
			var d := k * (a + absf(to.x - in_x))
			door.position = Vector2(move_toward(from.x, out_x, d), from.y) if d < a else Vector2(move_toward(in_x, to.x, d - a), to.y)
			return
		var x := lerpf(from.x, to.x, k)
		var y := (1.0 - k) * (1.0 - k) * from.y + 2.0 * (1.0 - k) * k * peak + k * k * to.y
		door.position = Vector2(x, y)
		if flip:
			door.show_at(absf(1.0 - 2.0 * k), hung != (k >= 0.5)), 0.0, 1.0, maxf(0.01, dur))
	t.tween_callback(_hop_done)


func _hop_done() -> void:
	hop_index += 1
	hopping = false
	door.enabled = not runs_away
	_arm_turn()
	if hop_index >= max_hops():
		door.visible = not runs_away
		_set_state(State.AFTER)
	elif _waiting_hops > 0:
		_waiting_hops -= 1
		_hop()
	elif hop_index - 1 < hop_after.size() and hop_after[hop_index - 1] >= 0.0:
		_after(hop_after[hop_index - 1], func() -> void:
			if not hopping:
				_hop())


## hop_vanish: the picture of the door at k of its size, around its middle.
func _scale_door(k: float) -> void:
	door.sprite.visible = k > 0.0
	door.sprite.scale = Vector2(3, 3) * k
	door.sprite.position = Vector2(-15.0 * k, -24.0 - 24.0 * k)


func _draw() -> void:
	super()
	if Game.debug_overlay:
		for a in anchors:
			draw_rect(Rect2(a - Vector2(15, 48), Vector2(30, 48)), UiTheme.C.gold, false, 1.5)

func trigger_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for r in triggers:
		out.append(Rect2(r.position + position, r.size))
	return out


func can_hurt() -> bool:
	return false
