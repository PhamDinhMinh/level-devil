class_name SawDisc
extends Node2D
## One disc of a SawBlade (traps/saw_blade.gd): the kill circle (a Hazard), the optional one-way
## rideable cap and the look. Placed and sized by its SawBlade; the origin is the disc centre.
##   live   visible, deadly and (rideable) standable; not live = fully hidden and harmless.
## The art spins by rotating its node (no per-frame redraw); it is redrawn only when the radius changes.

var r := 24.0
var inset := 2.0
var rideable := false
var arc := 60.0
var live := true
var hazard: DiscHazard
var top: AnimatableBody2D
var art: DiscArt
var _top_cs: CollisionShape2D
var _top_rect: RectangleShape2D


## The kill area: a circle on L3 Hazard (Player._check_hazards reads any Hazard).
class DiscHazard extends Hazard:
	var circle := CircleShape2D.new()

	func _ready() -> void:
		collision_layer = 1 << 2
		collision_mask = 0
		monitoring = false
		var cs := CollisionShape2D.new()
		cs.shape = circle
		add_child(cs)


## Flat saw look: ink teeth, a metal ring, an ink hub (Phase 3 brand: flat colours, no shading).
class DiscArt extends Node2D:
	var r := 24.0

	func _draw() -> void:
		var ink: Color = UiTheme.C.gp_hazard
		if r < 3.0:
			draw_circle(Vector2.ZERO, maxf(r, 0.5), ink)
			return
		var tooth := minf(clampf(r * 0.22, 3.0, 9.0), r * 0.4)
		var n := maxi(8, int(round(TAU * r / 14.0)))
		var pts := PackedVector2Array()
		for i in n * 2:
			var a := TAU * i / (n * 2)
			pts.append(Vector2(cos(a), sin(a)) * (r if i % 2 == 0 else r - tooth))
		draw_colored_polygon(pts, ink)
		draw_circle(Vector2.ZERO, maxf(r - tooth - 2.0, 2.0), SawBlade.METAL)
		draw_circle(Vector2.ZERO, maxf(r * 0.2, 2.0), ink)


static func cap_width(radius: float, arc_deg: float) -> float:
	return 2.0 * radius * sin(deg_to_rad(clampf(arc_deg, 0.0, 180.0)) / 2.0)


func _init() -> void:
	hazard = DiscHazard.new()
	hazard.name = "Hazard"
	add_child(hazard)
	art = DiscArt.new()
	art.name = "Art"
	add_child(art)


func _ready() -> void:
	if rideable:
		top = AnimatableBody2D.new()
		top.name = "Top"
		top.collision_layer = 1 << 5          # L6 OneWay: Nib lands from above, passes from below
		top.collision_mask = 0
		top.sync_to_physics = false           # moved with the disc; the engine carries the rider
		_top_cs = CollisionShape2D.new()
		_top_rect = RectangleShape2D.new()
		_top_cs.shape = _top_rect
		_top_cs.one_way_collision = true
		_top_cs.one_way_collision_margin = 4.0
		top.add_child(_top_cs)
		add_child(top)
	set_radius(r)
	set_live(live)


func set_radius(v: float) -> void:
	r = maxf(v, 1.0)
	hazard.circle.radius = maxf(r - inset, 0.5)
	art.r = r
	art.queue_redraw()
	if _top_rect:
		_top_rect.size = Vector2(maxf(cap_width(r, arc), 2.0), SawBlade.CAP_H)
		_top_cs.position = Vector2(0, -r + SawBlade.CAP_H / 2.0)


func set_live(on: bool) -> void:
	live = on
	visible = on
	hazard.active = on
	if _top_cs:
		_top_cs.set_deferred("disabled", not on)
