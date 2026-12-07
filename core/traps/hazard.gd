class_name Hazard
extends Area2D
## Damage area on L3 Hazard. Always monitorable; the player kills itself only when `active`.

@export var active := true
@export var rect := Rect2(0, 0, 24, 12)     ## Local rect.

func _ready() -> void:
	collision_layer = 1 << 2
	collision_mask = 0
	monitoring = false
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = rect.size
	cs.shape = r
	cs.position = rect.position + rect.size / 2.0
	add_child(cs)
