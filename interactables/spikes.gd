class_name Spikes
extends Node2D
## Always-visible static spikes (GP/Spike 24×12 each). Position = top-left of the row.
## Hazard is inset (3 pt sides, 4 pt from the base) so near-misses are forgiving.
## direction: UP (floor, default), DOWN (ceiling), LEFT / RIGHT (walls: a column of `count`
## spikes 12 wide × 24 each, tips pointing that way).

const TEX := preload("res://art/sprites/props/spike.png")

enum Dir { UP, DOWN, LEFT, RIGHT }

@export var count := 1
@export var direction: Dir = Dir.UP


func _ready() -> void:
	for i in count:
		var s := Sprite2D.new()
		s.texture = TEX
		s.scale = Vector2(3, 3)
		match direction:
			Dir.UP:
				s.centered = false
				s.position = Vector2(i * 24, 0)
			Dir.DOWN:
				s.centered = false
				s.flip_v = true
				s.position = Vector2(i * 24, 0)
			Dir.LEFT, Dir.RIGHT:
				s.centered = true
				s.rotation_degrees = -90.0 if direction == Dir.LEFT else 90.0
				s.position = Vector2(6, i * 24 + 12)
		add_child(s)
	var h := Hazard.new()
	h.rect = hazard_rect()
	add_child(h)


## Local hazard rect (validators read it through position + hazard_rect()).
func hazard_rect() -> Rect2:
	match direction:
		Dir.DOWN:
			return Rect2(3, 0, count * 24 - 6, 8)
		Dir.LEFT:
			return Rect2(0, 3, 8, count * 24 - 6)
		Dir.RIGHT:
			return Rect2(4, 3, 8, count * 24 - 6)
	return Rect2(3, 4, count * 24 - 6, 8)


func size() -> Vector2:
	return Vector2(12, count * 24) if direction in [Dir.LEFT, Dir.RIGHT] else Vector2(count * 24, 12)
