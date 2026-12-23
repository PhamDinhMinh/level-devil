class_name FakeExit
extends TrapBase
## Trap #14 (Stage 05): a door identical to the real exit. Entering it crumbles the door into
## pixels (0.2 s) and fires the linked HiddenSpikes underneath. Restored on reset.
## Batch 07 (reference L32 S1, docs/research/batch07_l32_measured.md R32-1-3, -4, -7), off by default:
##   kills       the door itself kills him who goes in; it stays as it is (no crumbling)
##   rise_with   the door is not there at first: rise_delay s after that trap has triggered it comes up out of the floor in rise_time s,
##               drawn behind the terrain. Until it is up nobody can go in.

@export var door_pos := Vector2(705, 288)
@export var trigger_rect := Rect2(690, 240, 30, 48)
@export var spikes_path: NodePath
@export var kills := false
@export var rise_with: NodePath
@export var rise_delay := 0.0
@export var rise_time := 0.16

const HEIGHT := 48.0

signal risen(trap: FakeExit)

var door: Sprite2D
var up := true                  ## The door is there (always, without rise_with).


func _build() -> void:
	def_id = &"fake_exit"
	door = Sprite2D.new()
	door.texture = preload("res://art/sprites/props/door.png")
	door.centered = false
	door.scale = Vector2(3, 3)
	door.position = door_pos + Vector2(-15, -48)
	add_child(door)
	_add_zone(trigger_rect)
	if not rise_with.is_empty():
		door.z_index = 0
		_connect_rise.call_deferred()


func _connect_rise() -> void:
	var src := get_node_or_null(rise_with) as TrapBase
	if src:
		src.triggered.connect(func(_t: TrapBase) -> void: _after(rise_delay, _rise))


func _rise() -> void:
	door.visible = true
	_cue("trap")
	var t := _tween()
	t.tween_property(door, "position:y", door_pos.y - HEIGHT, maxf(0.01, rise_time))
	t.tween_callback(func() -> void:
		up = true
		_sync_zones()
		risen.emit(self))


func _sync_zones() -> void:
	super()
	if not up:
		for z in _zones():
			z.armed = false


func _restore() -> void:
	up = rise_with.is_empty()
	door.visible = up
	door.position.y = door_pos.y - HEIGHT + (0.0 if up else HEIGHT)
	door.modulate = Color.WHITE


func _on_trigger(player: Player) -> void:
	if kills:
		var p := player if player else stage_player()
		if p and p.is_active():
			p.die(&"hazard")
		_set_state(State.AFTER)
		return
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
	return kills or not support_only and not spikes_path.is_empty()
