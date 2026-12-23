class_name HiddenSpikes
extends TrapBase
## Trap #01: spikes hidden under the floor pop up in pop_time when the trigger is entered.
## up_time > 0 → retract after up_time and re-arm; up_time < 0 → stay up (e.g. Fake Exit).
## Without a trigger_rect the trap is fired by another trap (signal chain).

@export var spikes_pos := Vector2(384, 276)   ## Top-left of the raised spike row.
@export var count := 3
@export var trigger_rect := Rect2()
@export var pop_time := 0.08
@export var up_time := 1.2
@export var retract_time := 0.2
## R3: 15 pt teeth and a hazard that follows the teeth (World 01 redesign, P-S2 stages).
@export var tall := false
@export var visual_hazard := false
## R3: the row is invisible until fired (teeth that grow out of a block that lands later, 002·4).
@export var reveal_on_fire := false
## Phase 4.2 (009·5): a wall column instead of a floor row. 1 = on a left wall, teeth point right;
## -1 = on a right wall, teeth point left. spikes_pos is the top-left of the raised 12 × count·24
## column; lowered, it hides inside the wall.
@export_range(-1, 1) var wall_dir := 0
## Phase 4.4 (reference L16 S1), all off by default:
##   ceiling       a 12 pt row hanging under a ceiling (spikes_pos = its top-left, on the ceiling's underside).
##   sweep_speed   > 0: the teeth come out one after the other along the row at this speed (pt/s), from the left
##                 (sweep_dir +1) or the right (−1); each kills from the moment it is out. After sweep_fill s (0 = off)
##                 the rest comes out at once.
##   retract_with  a trap whose retract_signal takes the row away for the rest of the life (it does not re-arm).
@export var ceiling := false
@export var sweep_speed := 0.0
@export_range(-1, 1) var sweep_dir := 1
@export var sweep_fill := 0.0
@export var retract_with: NodePath
@export var retract_signal := &"triggered"
##   retract_count the emission of retract_signal that takes the row away (default the first).
##   up_at_start   the row is out from the start of every life (teeth that a button takes away, L19 S4).
##   reach         length of the teeth of a wall column (default 12 pt).
@export var retract_count := 1
@export var up_at_start := false
@export var reach := 12.0
## Batch 06 (Level 030, our own design), off by default:
##   harmless      teeth that look like all the others and do nothing: he can walk through them
@export var harmless := false
## Batch 08 (Level 034·2, our own design), off by default:
##   overhang      a floor or ceiling row bites this many pt further at both ends, so that he cannot stand unhurt with half of him over the
##                 edge of a shelf whose whole surface is thorns (Nib's feet hold until his middle is 10 pt out). Picture unchanged.
@export var overhang := 0.0

## Batch 09 (reference L37 stage 3: teeth along the slanted faces of a ceiling), off by default:
##   slant         the two ends of a slanted face, [from, to] left to right: the row stands along it (with `ceiling`: hangs from it), square to it, as
##                 many teeth as fit, centred. spikes_pos and count are not used. Everything else works as for a level row, also rides_on.
@export var slant := PackedVector2Array()

var frame: Node2D                    ## slant: carries the row; in it the row is a level floor row.
var holder: Node2D
var hazard: Hazard
var _retract_hits := 0
var _teeth: Array[Hazard] = []       ## sweep_speed > 0: one hazard per tooth (the row's own hazard stays off).


func _build() -> void:
	def_id = &"hidden_spikes"
	var root: Node2D = self
	if slant.size() == 2:
		var a := slant[1] if ceiling else slant[0]        # seen from outside the face the row runs left to right
		var b := slant[0] if ceiling else slant[1]
		frame = Node2D.new()
		frame.name = "Slant"
		frame.transform = Transform2D((b - a).angle(), a)
		add_child(frame)
		root = frame
		ceiling = false
		wall_dir = 0
		count = maxi(1, int(a.distance_to(b) / 24.0))
		spikes_pos = Vector2((a.distance_to(b) - count * 24.0) / 2.0, -_depth())
	holder = Node2D.new()
	holder.name = "Spikes"
	holder.z_index = 0          # Behind terrain (z 1) → fully hidden when lowered.
	root.add_child(holder)
	for i in count:
		var s := Sprite2D.new()
		s.texture = Spikes.TEX_TALL if tall and wall_dir == 0 and not ceiling else preload("res://art/sprites/props/spike.png")
		s.scale = Vector2(3, 3)
		if wall_dir != 0:
			s.centered = true
			s.rotation_degrees = 90.0 if wall_dir > 0 else -90.0
			s.scale.y = 3.0 * reach / 12.0
			s.position = spikes_pos + Vector2(reach / 2.0, i * 24 + 12)
		else:
			s.centered = false
			s.flip_v = ceiling
			s.position = spikes_pos + Vector2(i * 24, 0)
		holder.add_child(s)
		if sweep_speed > 0.0:
			var hz := Hazard.new()
			hz.rect = Rect2(spikes_pos + Vector2(i * 24 + 3, 0 if ceiling else 4), Vector2(18, 8))
			hz.active = false
			root.add_child(hz)
			_teeth.append(hz)
	hazard = Hazard.new()
	if wall_dir != 0:
		hazard.rect = Rect2(spikes_pos + Vector2(2, 3), Vector2(reach - 4.0, count * 24 - 6))
	elif visual_hazard:
		var rs := Spikes.tooth_rects(count, tall)
		for i in rs.size():
			rs[i].position += spikes_pos
		hazard.rect = rs[0]
		hazard.extra = rs.slice(1)
	else:
		hazard.rect = Rect2(spikes_pos + Vector2(3, 0 if ceiling else 4), Vector2(count * 24 - 6, 8))
	if overhang > 0.0 and wall_dir == 0 and not visual_hazard:
		hazard.rect = hazard.rect.grow_individual(overhang, 0, overhang, 0)
	hazard.active = false
	root.add_child(hazard)
	if trigger_rect.size != Vector2.ZERO:
		var z := _add_zone(trigger_rect)
		z.one_shot = true
	if not retract_with.is_empty():
		_connect_retract.call_deferred()


func _connect_retract() -> void:
	var src := get_node_or_null(retract_with)
	if src == null or not src.has_signal(retract_signal):
		return
	var argc := 0
	for d in src.get_signal_list():
		if d.name == retract_signal:
			argc = (d.args as Array).size()
	src.connect(retract_signal, _take_away.unbind(argc))


## retract_with: the row goes back into its surface and stays there for this life.
func _take_away() -> void:
	_retract_hits += 1
	if (state == State.BEFORE and not up_at_start) or _retract_hits != maxi(1, retract_count):
		return
	_gen += 1
	for t in _tweens:
		if t and t.is_valid():
			t.kill()
	hazard.active = false
	for h in _teeth:
		h.active = false
	for i in holder.get_child_count():
		_tooth_out(i, false)
	_set_state(State.AFTER)
	_tween().tween_property(holder, "position", _lowered(), retract_time)


func _tooth_out(i: int, on: bool) -> void:
	if sweep_speed > 0.0:
		(holder.get_child(i) as Node2D).visible = on
		_teeth[i].active = on


func _sweep() -> void:
	holder.position = Vector2.ZERO
	var n := holder.get_child_count()
	for k in n:
		var i := k if sweep_dir >= 0 else n - 1 - k
		var at := k * 24.0 / sweep_speed
		if sweep_fill > 0.0:
			at = minf(at, sweep_fill)
		_after(at, func() -> void: _tooth_out(i, true))


func _restore() -> void:
	for i in _teeth.size():
		_tooth_out(i, false)
	_retract_hits = 0
	holder.visible = not reveal_on_fire
	holder.position = Vector2.ZERO if up_at_start else _lowered()
	hazard.active = up_at_start and not harmless


func _on_trigger(player: Player) -> void:
	_cue("trap")
	if player:
		player.play_surprise()
	holder.visible = true
	if sweep_speed > 0.0:
		_sweep()
		return
	var t := _tween()
	t.tween_property(holder, "position", Vector2.ZERO, pop_time)
	_after(pop_time * 0.5, func() -> void: hazard.active = not harmless)
	if up_time > 0.0:
		_after(pop_time + up_time, _retract)
	else:
		_after(pop_time, func() -> void: _set_state(State.AFTER))


func _retract() -> void:
	hazard.active = false
	var t := _tween()
	t.tween_property(holder, "position", _lowered(), retract_time)
	t.tween_callback(func() -> void:
		_set_state(State.BEFORE)
		for z in _zones():
			z.rearm())


## A lowered wall column hides this much deeper than its teeth are long: a turned sprite rounds a pixel past the wall
## face (019·5, owner's Manual QA 2026-12-19: three 1 px tips showed where the teeth wait). Picture only: the teeth
## still bite on their timer (pop_time), so no window changes.
const WALL_HIDE_MARGIN := 2.0


func _depth() -> float:
	if wall_dir != 0:
		return reach + WALL_HIDE_MARGIN
	return 15.0 if tall else 12.0


## Where the row hides: under the floor, or inside the wall for a wall column.
func _lowered() -> Vector2:
	if frame:
		return Vector2(0.0, _depth() + WALL_HIDE_MARGIN)
	return Vector2(-wall_dir * _depth(), 0.0) if wall_dir != 0 else Vector2(0.0, -_depth() if ceiling else _depth())


func can_hurt() -> bool:
	return super() and not harmless


func is_raised() -> bool:
	return hazard.active or _teeth.any(func(h: Hazard) -> bool: return h.active)


func _draw() -> void:
	super()
	if Game.debug_overlay and frame == null:
		draw_rect(Rect2(spikes_pos, Vector2(count * 24, 12)), UiTheme.C.red, false, 1.5)
