class_name FakeExit
extends TrapBase
## Trap #14 (Stage 05): a door identical to the real exit. Entering it crumbles the door into
## pixels (0.2 s) and fires the linked HiddenSpikes underneath. Restored on reset.

@export var door_pos := Vector2(705, 288)
@export var trigger_rect := Rect2(690, 240, 30, 48)
@export var spikes_path: NodePath

var door: Sprite2D


func _build() -> void:
	def_id = &"fake_exit"
	door = Sprite2D.new()
	door.texture = preload("res://art/sprites/props/door.png")
	door.centered = false
	door.scale = Vector2(3, 3)
	door.position = door_pos + Vector2(-15, -48)
	add_child(door)
	_add_zone(trigger_rect)


func _restore() -> void:
	door.visible = true
	door.modulate = Color.WHITE


func _on_trigger(player: Player) -> void:
	if player:
		player.play_surprise()
	var t := _tween()
	t.tween_property(door, "modulate:a", 0.0, 0.2)
	t.tween_callback(func() -> void:
		door.visible = false
		_set_state(State.AFTER))
	var spikes := get_node_or_null(spikes_path) as HiddenSpikes
	if spikes:
		spikes.fire(player)


func can_hurt() -> bool:
	return not support_only and not spikes_path.is_empty()
