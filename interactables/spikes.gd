class_name Spikes
extends Node2D
## Always-visible static spikes (GP/Spike 24×12 each). Position = top-left of the row.
## Hazard is inset (3 pt sides, 4 pt top) so near-misses are forgiving.

const TEX := preload("res://art/sprites/props/spike.png")

@export var count := 1


func _ready() -> void:
	for i in count:
		var s := Sprite2D.new()
		s.texture = TEX
		s.centered = false
		s.scale = Vector2(3, 3)
		s.position = Vector2(i * 24, 0)
		add_child(s)
	var h := Hazard.new()
	h.rect = Rect2(3, 4, count * 24 - 6, 8)
	add_child(h)
