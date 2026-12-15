class_name Hazard
extends Area2D
## Damage area on L3 Hazard. Always monitorable; the player kills itself only when `active`.

@export var active := true
@export var rect := Rect2(0, 0, 24, 12)     ## Local rect.
@export var extra: Array[Rect2] = []        ## More local rects (stepped shapes, e.g. visual spikes).

func _ready() -> void:
	collision_layer = 1 << 2
	collision_mask = 0
	monitoring = false
	for q in [rect] + extra:
		var cs := CollisionShape2D.new()
		var r := RectangleShape2D.new()
		r.size = q.size
		cs.shape = r
		cs.position = q.position + q.size / 2.0
		add_child(cs)
