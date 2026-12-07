class_name OneWayPlatform
extends StaticBody2D
## Pass from below, solid from above (L6 OneWay). Art: GP/One-way 72×12 tiled horizontally.

const TEX := preload("res://art/sprites/props/one_way.png")

@export var rect := Rect2(0, 0, 72, 12)     ## World-space top-left + size.

func _ready() -> void:
	collision_layer = 1 << 5
	collision_mask = 0
	position = rect.position
	var cs := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = Vector2(rect.size.x, 6)
	cs.shape = s
	cs.position = Vector2(rect.size.x / 2.0, 3)
	cs.one_way_collision = true
	cs.one_way_collision_margin = 4.0
	add_child(cs)
	var n := int(ceil(rect.size.x / 72.0))
	for i in n:
		var sp := Sprite2D.new()
		sp.texture = TEX
		sp.centered = false
		sp.scale = Vector2(3, 3)
		sp.position = Vector2(i * 72, 0)
		add_child(sp)
