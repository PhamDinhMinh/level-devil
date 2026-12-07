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
		s.texture = preload("res://art/sprites/props/spike.png")
		s.centered = false
		s.scale = Vector2(3, 3)
		s.position = spikes_pos + Vector2(i * 24, 0)
		holder.add_child(s)
	hazard = Hazard.new()
	hazard.rect = Rect2(spikes_pos + Vector2(3, 4), Vector2(count * 24 - 6, 8))
	hazard.active = false
	add_child(hazard)
	if trigger_rect.size != Vector2.ZERO:
		var z := _add_zone(trigger_rect)
		z.one_shot = true


func _restore() -> void:
	holder.position = Vector2(0, 12)
	hazard.active = false


func _on_trigger(player: Player) -> void:
	Audio.play("trap")
	if player:
		player.play_surprise()
	var t := _tween()
	t.tween_property(holder, "position:y", 0.0, pop_time)
	_after(pop_time * 0.5, func() -> void: hazard.active = true)
	if up_time > 0.0:
		_after(pop_time + up_time, _retract)
	else:
		_after(pop_time, func() -> void: _set_state(State.AFTER))


func _retract() -> void:
	hazard.active = false
	var t := _tween()
	t.tween_property(holder, "position:y", 12.0, retract_time)
	t.tween_callback(func() -> void:
		_set_state(State.BEFORE)
		for z in _zones():
			z.rearm())


func is_raised() -> bool:
	return hazard.active


func _draw() -> void:
	super()
	if Game.debug_overlay:
		draw_rect(Rect2(spikes_pos, Vector2(count * 24, 12)), UiTheme.C.red, false, 1.5)
