class_name SawDisc
extends Node2D
## One disc of a SawBlade (traps/saw_blade.gd): the kill circle (a Hazard), the optional one-way
## rideable cap and the look. Placed and sized by its SawBlade; the origin is the disc centre.
##   live   visible, deadly and (rideable) standable; not live = fully hidden and harmless.
## The art spins by rotating its node (no per-frame redraw); it is redrawn only when the radius changes.
##   band   (default 1.0 = the whole disc) the kill shape is the disc's middle only: |x| ≤ band · r. The
##          sides are safe (reference L11 S5 flying saws: side overlaps did not kill); top (outside a
##          rideable cap) and bottom inside the band still kill.

var r := 24.0
var inset := 2.0
var rideable := false
var arc := 60.0
var band := 1.0
var harmless := false     ## Batch 08: the picture without the danger (SawBlade.harmless).
var live := true
var hazard: DiscHazard
var top: AnimatableBody2D
var art: DiscArt
var _top_cs: CollisionShape2D
var _top_rect: RectangleShape2D


## The kill area: a circle on L3 Hazard (Player._check_hazards reads any Hazard).
class DiscHazard extends Hazard:
	var circle := CircleShape2D.new()
	var clipped: ConvexPolygonShape2D       ## band < 1: the circle clipped to |x| ≤ half width.
	var cs: CollisionShape2D

	func _ready() -> void:
		collision_layer = 1 << 2
		collision_mask = 0
		monitoring = false
		cs = CollisionShape2D.new()
		cs.shape = clipped if clipped else circle
		add_child(cs)

	## Kill shape: the circle (half_w ≥ radius) or the circle clipped to the band |x| ≤ half_w.
	func shape_to(radius: float, half_w: float) -> void:
		circle.radius = radius
		if half_w >= radius:
			if clipped and cs:
				cs.shape = circle
			clipped = null
			return
		if clipped == null:
			clipped = ConvexPolygonShape2D.new()
		var pts := PackedVector2Array()
		var n := 32
		for i in n:
			var a := TAU * i / n
			pts.append(Vector2(clampf(cos(a) * radius, -half_w, half_w), sin(a) * radius))
		clipped.set_point_cloud(pts)
		if cs:
			cs.shape = clipped


## Flat saw look: ink teeth, a metal ring, an ink hub (Phase 3 brand: flat colours, no shading).
class DiscArt extends Node2D:
	var r := 24.0
	var claws := false            ## Batch 11: a hub with curved claws.
	var cog := false              ## Phase 4.4: a cog peg in the terrain colour (square teeth, no metal ring).

	## The wheel of claws; `ci`: a CanvasItem or a DrawRecorder (cards).
	func paint_claws(ci) -> void:
		var ink: Color = UiTheme.C.gp_hazard
		ci.draw_circle(Vector2.ZERO, r * 0.45, ink)
		for i in 8:
			ClawWall.draw_claw(ci, Vector2.from_angle(TAU * i / 8.0) * r * 0.36, TAU * i / 8.0, r * 0.62, r * 0.27, 0.9, ink)
		ci.draw_circle(Vector2.ZERO, r * 0.2, SawBlade.METAL)

	func _draw() -> void:
		var ink: Color = UiTheme.C.gp_hazard
		if cog and r >= 3.0:
			_draw_cog()
			return
		if r < 3.0:
			draw_circle(Vector2.ZERO, maxf(r, 0.5), ink)
			return
		if claws:
			paint_claws(self)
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

	func _draw_cog() -> void:
		var tooth := clampf(r * 0.25, 2.0, 12.0)
		var n := maxi(6, int(round(TAU * r / 22.0)))
		var pts := PackedVector2Array()
		for i in n:
			for k: Array in [[0.0, r - tooth], [0.22, r], [0.5, r], [0.72, r - tooth]]:
				var a: float = TAU * (i + k[0]) / n
				pts.append(Vector2(cos(a), sin(a)) * k[1])
		draw_colored_polygon(pts, SunsetMint.EDGE)
		draw_circle(Vector2.ZERO, maxf(r - tooth - 2.0, 1.0), SunsetMint.BODY)
		draw_circle(Vector2.ZERO, maxf(r * 0.2, 1.5), SunsetMint.EDGE)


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
	if band >= 1.0:
		hazard.circle.radius = maxf(r - inset, 0.5)
	elif hazard.clipped == null or not is_equal_approx(hazard.circle.radius, maxf(r - inset, 0.5)):
		hazard.shape_to(maxf(r - inset, 0.5), maxf(band * r, 0.5))
	art.r = r
	art.queue_redraw()
	if _top_rect:
		_top_rect.size = Vector2(maxf(cap_width(r, arc), 2.0), SawBlade.CAP_H)
		_top_cs.position = Vector2(0, -r + SawBlade.CAP_H / 2.0)


func set_live(on: bool) -> void:
	live = on
	visible = on
	hazard.active = on and not harmless
	if _top_cs:
		_top_cs.set_deferred("disabled", not on)
