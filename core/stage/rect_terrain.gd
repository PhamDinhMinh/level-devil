class_name RectTerrain
extends Node2D
## Static solid terrain from world-space rects (top-left, size). Collision on L1 World.
## Visual: flat gp-terrain with a 3 pt lighter top edge; rects touching the world edges/bottom
## bleed outward so wider/taller screens never show a cut-off world (board 34).
## (TileMapLayer is planned once tile art exists; rects match the Level 001 design 1:1.)

@export var solids: Array[Rect2] = []
@export var world_size := Vector2(840, 384)
@export var bleed := 1200.0

func _ready() -> void:
	z_index = 1
	var body := StaticBody2D.new()
	body.name = "Body"
	body.collision_layer = 1 << 0
	body.collision_mask = 0
	add_child(body)
	for r in solids:
		var cs := CollisionShape2D.new()
		var s := RectangleShape2D.new()
		s.size = r.size
		cs.shape = s
		cs.position = r.position + r.size / 2.0
		body.add_child(cs)
	# World side walls (invisible) so the player cannot leave the 840 pt stage.
	for x in [-24.0, world_size.x]:
		var w := CollisionShape2D.new()
		var ws := RectangleShape2D.new()
		ws.size = Vector2(24, 2000)
		w.shape = ws
		w.position = Vector2(x + 12, world_size.y - 1000)
		body.add_child(w)


func visual_rect(r: Rect2) -> Rect2:
	var v := r
	if is_equal_approx(r.position.x, 0.0):
		v.position.x -= bleed
		v.size.x += bleed
	if is_equal_approx(r.end.x, world_size.x):
		v.size.x += bleed
	if r.end.y >= world_size.y - 0.5:
		v.size.y += bleed
	return v


func _draw() -> void:
	for r in solids:
		draw_terrain(self, visual_rect(r))


static func draw_terrain(ci: CanvasItem, v: Rect2) -> void:
	ci.draw_rect(v, UiTheme.C.gp_terrain)
	ci.draw_rect(Rect2(v.position, Vector2(v.size.x, 3)), UiTheme.C.gp_terrain_edge)
