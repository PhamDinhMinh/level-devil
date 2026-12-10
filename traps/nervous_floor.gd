class_name NervousFloor
extends TrapBase
## Tutorial troll (Stage 01): a floor tile that wobbles 0.15 s and sinks 12 pt. Harmless.

@export var tile_rect := Rect2(696, 288, 48, 96)
@export var trigger_rect := Rect2(672, 192, 24, 96)
@export var sink := 12.0
@export var wobble_time := 0.15

var body: AnimatableBody2D
var _vis: Node2D


func _build() -> void:
	def_id = &"nervous_floor"
	body = AnimatableBody2D.new()
	body.name = "Tile"
	body.collision_layer = 1 << 0
	body.collision_mask = 0
	body.sync_to_physics = true
	add_child(body)
	var cs := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = tile_rect.size
	cs.shape = s
	cs.position = tile_rect.position + tile_rect.size / 2.0
	body.add_child(cs)
	_vis = BlockVisual.new()
	_vis.rect = tile_rect
	body.add_child(_vis)
	_add_zone(trigger_rect)


func _restore() -> void:
	body.position = Vector2.ZERO
	_vis.position = Vector2.ZERO


func _on_trigger(player: Player) -> void:
	_cue("creak")
	if player:
		player.play_surprise()
	var t := _tween()
	for i in 3:
		t.tween_property(_vis, "position:x", 2.0 if i % 2 == 0 else -2.0, wobble_time / 3.0)
	t.tween_property(_vis, "position:x", 0.0, 0.01)
	t.tween_property(body, "position:y", sink, 0.12)
	t.tween_callback(func() -> void: _set_state(State.AFTER))


func _draw() -> void:
	super()
	if Game.debug_overlay:
		draw_rect(tile_rect, UiTheme.C.tech_collision, false, 1.5)

func solid_rects() -> Array[Rect2]:
	return [Rect2(tile_rect.position + position, tile_rect.size)]
