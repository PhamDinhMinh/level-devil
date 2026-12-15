class_name Spikes
extends Node2D
## Always-visible static spikes (GP/Spike 24×12 each). Position = top-left of the row.
## Hazard is inset (3 pt sides, 4 pt from the base) so near-misses are forgiving.
## direction: UP (floor, default), DOWN (ceiling), LEFT / RIGHT (walls: a column of `count`
## spikes 12 wide × 24 each, tips pointing that way).

const TEX := preload("res://art/sprites/props/spike.png")
const TEX_TALL := preload("res://art/sprites/props/spike_tall.png")   ## R1.2 prototype, 15 pt.
## Art rows of one tooth (art px wide, centred in 8 px; 1 art px = 3 pt), tip first.
const ROWS := [2, 4, 6, 8]
const ROWS_TALL := [2, 2, 4, 6, 8]
const TIP_INSET := 1.0      ## Visual hazard: the top 1 pt of each tip does not hurt.

enum Dir { UP, DOWN, LEFT, RIGHT }

@export var count := 1
@export var direction: Dir = Dir.UP
## Phase 4.1.1 R1.2 (physics lab only so far; defaults keep production):
@export var tall := false             ## 15 pt teeth (5 art px) instead of 12 pt; UP only.
@export var visual_hazard := false    ## Hazard = the stepped tooth shape itself (never outside the art).


func _ready() -> void:
	for i in count:
		var s := Sprite2D.new()
		s.texture = TEX_TALL if tall and direction == Dir.UP else TEX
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
	if visual_hazard and direction == Dir.UP:
		var rs := tooth_rects(count, tall)
		h.rect = rs[0]
		h.extra = rs.slice(1)
	else:
		h.rect = hazard_rect()
	add_child(h)


## Height of one tooth in pt (12, or 15 when tall).
func tooth_height() -> float:
	return (ROWS_TALL.size() if tall and direction == Dir.UP else ROWS.size()) * 3.0


## Stepped hazard rects that follow the teeth exactly (local, top-left of the row = origin), one
## rect per art row per tooth; the tip row loses TIP_INSET at the top.
static func tooth_rects(n: int, is_tall: bool) -> Array[Rect2]:
	var rows: Array = ROWS_TALL if is_tall else ROWS
	var out: Array[Rect2] = []
	for i in n:
		for r in rows.size():
			var w: float = rows[r] * 3.0
			var y := r * 3.0
			var top := TIP_INSET if r == 0 else 0.0
			out.append(Rect2(i * 24.0 + (24.0 - w) / 2.0, y + top, w, 3.0 - top))
	return out


## Local hazard rect (validators read it through position + hazard_rect()). With visual_hazard
## this is the bounding box of the stepped shape.
func hazard_rect() -> Rect2:
	if visual_hazard and direction == Dir.UP:
		return Rect2(0, TIP_INSET, count * 24.0, tooth_height() - TIP_INSET)
	match direction:
		Dir.DOWN:
			return Rect2(3, 0, count * 24 - 6, 8)
		Dir.LEFT:
			return Rect2(0, 3, 8, count * 24 - 6)
		Dir.RIGHT:
			return Rect2(4, 3, 8, count * 24 - 6)
	return Rect2(3, 4, count * 24 - 6, 8)


func size() -> Vector2:
	return Vector2(12, count * 24) if direction in [Dir.LEFT, Dir.RIGHT] else Vector2(count * 24, tooth_height())
