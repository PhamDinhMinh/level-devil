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

var holder: Node2D
var hazard: Hazard


func _build() -> void:
	def_id = &"hidden_spikes"
	holder = Node2D.new()
	holder.name = "Spikes"
	holder.z_index = 0          # Behind terrain (z 1) → fully hidden when lowered.
	add_child(holder)
	for i in count:
		var s := Sprite2D.new()
		s.texture = Spikes.TEX_TALL if tall and wall_dir == 0 else preload("res://art/sprites/props/spike.png")
		s.scale = Vector2(3, 3)
		if wall_dir != 0:
			s.centered = true
			s.rotation_degrees = 90.0 if wall_dir > 0 else -90.0
			s.position = spikes_pos + Vector2(6, i * 24 + 12)
		else:
			s.centered = false
			s.position = spikes_pos + Vector2(i * 24, 0)
		holder.add_child(s)
	hazard = Hazard.new()
	if wall_dir != 0:
		hazard.rect = Rect2(spikes_pos + Vector2(2, 3), Vector2(8, count * 24 - 6))
	elif visual_hazard:
		var rs := Spikes.tooth_rects(count, tall)
		for i in rs.size():
			rs[i].position += spikes_pos
		hazard.rect = rs[0]
		hazard.extra = rs.slice(1)
	else:
		hazard.rect = Rect2(spikes_pos + Vector2(3, 4), Vector2(count * 24 - 6, 8))
	hazard.active = false
	add_child(hazard)
	if trigger_rect.size != Vector2.ZERO:
		var z := _add_zone(trigger_rect)
		z.one_shot = true


func _restore() -> void:
	holder.visible = not reveal_on_fire
	holder.position = _lowered()
	hazard.active = false


func _on_trigger(player: Player) -> void:
	_cue("trap")
	if player:
		player.play_surprise()
	holder.visible = true
	var t := _tween()
	t.tween_property(holder, "position", Vector2.ZERO, pop_time)
	_after(pop_time * 0.5, func() -> void: hazard.active = true)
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


func _depth() -> float:
	return 15.0 if tall and wall_dir == 0 else 12.0


## Where the row hides: under the floor, or inside the wall for a wall column.
func _lowered() -> Vector2:
	return Vector2(-wall_dir * _depth(), 0.0) if wall_dir != 0 else Vector2(0.0, _depth())


func is_raised() -> bool:
	return hazard.active


func _draw() -> void:
	super()
	if Game.debug_overlay:
		draw_rect(Rect2(spikes_pos, Vector2(count * 24, 12)), UiTheme.C.red, false, 1.5)
