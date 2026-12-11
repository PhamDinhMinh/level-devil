class_name RectTerrain
extends Node2D
## Static solid terrain from world-space rects (top-left, size). Collision on L1 World.
## Visual: flat gp-terrain with a grass top (draw_terrain); rects touching the world edges/bottom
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
	if r.position.y <= 0.5:
		# Hangs from the top of the world (ceiling slab): extend upward so its grass top stays
		# off-screen on tall screens instead of showing a grass line along the top edge.
		v.position.y -= bleed
		v.size.y += bleed
	return v


func _draw() -> void:
	for r in solids:
		draw_terrain(self, visual_rect(r))


## Bright Hills: flat earth, a 6 pt grass top and a 2 pt light grass line on every walkable top.
## Flat colour only (no gradient, shadow or bevel). Thin rects (< 8 pt) are all grass.
const GRASS := 6.0
const GRASS_LINE := 2.0

static func draw_terrain(ci: CanvasItem, v: Rect2) -> void:
	ci.draw_rect(v, UiTheme.C.gp_terrain)
	var g := minf(GRASS, v.size.y)
	ci.draw_rect(Rect2(v.position, Vector2(v.size.x, g)), UiTheme.C.gp_terrain_edge)
	ci.draw_rect(Rect2(v.position, Vector2(v.size.x, minf(GRASS_LINE, g))), UiTheme.C.gp_terrain_light)
