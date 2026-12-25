class_name MiragePool
extends TrapBase
## Batch 19 (Level 048 "Seeing Things", docs/research/batch17_l048_design.md 048·3, 048·5): the water of the oasis. It kills whoever goes under, and
## it shows the truth: mirrored about its surface, at half strength, every solid as he will find it when he is there: terrain, NEAR and SLIDE mirage
## pieces at their true places (a FAR piece has no reflection), an unseen platform (HiddenPlatform reveal NEVER) has one, a painted one (`fake`) has
## none, and the teeth that bite (HiddenSpikes up from the start, mirage TEETH). Not Nib, not a door, not a pickup. Nothing of it ever changes:
## it is drawn once per life (no per-frame work), an honest designed signal like a visible spike row.
##   rect            the water (stage coords); its top is the surface unless `surface_y` says otherwise
##   reflect_height  how far above the surface the reflection reaches (240)
##   kill_depth      feet this far under the surface = a death (`fall`), 24
##   tint / alpha    the reflection's colour and strength

@export var rect := Rect2()
@export var surface_y := 0.0           ## 0 = the top of `rect`.
@export var reflect_height := 240.0
@export var kill_depth := 24.0
@export var water := Color("#6FCBE4")
@export var tint := Color("#1E6F8A")
@export var alpha := 0.5

var _water: Node2D
var _mirror: Array = []          ## [[Rect2 (stage coords), Color], ...] the picture in the water, worked out once.
var _ready_once := false


func _build() -> void:
	def_id = &"mirage_pool"
	_water = Node2D.new()
	_water.name = "Water"
	_water.z_index = 0                 # under the terrain (z 1): quays and stones stand in front of the water
	_water.draw.connect(_paint)
	add_child(_water)
	_collect.call_deferred()           # the siblings must have built their pieces


func surface() -> float:
	return surface_y if surface_y != 0.0 else rect.position.y


func _restore() -> void:
	if _ready_once:
		_water.queue_redraw()


## Everything the water reflects, as it really is, mirrored about the surface and clipped to the water.
func _collect() -> void:
	_mirror = []
	var st := stage_node()
	if st == null:
		return
	var sy := surface()
	var band := Rect2(rect.position.x, sy - reflect_height, rect.size.x, reflect_height)
	var pool := Rect2(rect.position.x, sy, rect.size.x, minf(reflect_height, rect.end.y - sy))
	var col := Color(tint, alpha)
	var solids: Array = []           # [Rect2, teeth]
	var terrain := st.get_node_or_null("Terrain") as RectTerrain
	if terrain:
		for r in terrain.solids:
			solids.append([Rect2(r.position + terrain.position, r.size), false])
	for c in st.get_children():
		if c is OneWayPlatform:
			solids.append([Rect2((c as OneWayPlatform).rect.position, Vector2((c as OneWayPlatform).rect.size.x, 6)), false])
		elif c is Mirage:
			solids.append_array((c as Mirage).true_pieces())
		elif c is HiddenPlatform:
			var hp := c as HiddenPlatform
			if not hp.fake and hp.action != HiddenPlatform.Action.APPEAR and hp.appear_with.is_empty():
				solids.append([Rect2(hp.platform_rect.position + hp.position, hp.platform_rect.size), false])
		elif c is HiddenSpikes:
			var hs := c as HiddenSpikes
			if hs.up_at_start and not hs.harmless and hs.wall_dir == 0 and not hs.ceiling and hs.slant.is_empty():
				solids.append([Rect2(hs.spikes_pos + hs.position, Vector2(hs.count * 24.0, 15.0 if hs.tall else 12.0)), true])
	for s: Array in solids:
		var r: Rect2 = s[0]
		if not r.intersects(band):
			continue
		if s[1]:
			var n := maxi(1, int(round(r.size.x / 24.0)))
			for t in Spikes.tooth_rects(n, is_equal_approx(r.size.y, 15.0)):
				_add_mirrored(Rect2(t.position + r.position, t.size), sy, pool, col)
		else:
			_add_mirrored(r, sy, pool, col)
	_ready_once = true
	_water.queue_redraw()


func _add_mirrored(r: Rect2, sy: float, pool: Rect2, col: Color) -> void:
	var m := Rect2(r.position.x, 2.0 * sy - r.end.y, r.size.x, r.size.y).intersection(pool)
	if m.has_area():
		_mirror.append([m, col])


func _paint() -> void:
	_water.draw_rect(rect, water)
	for m: Array in _mirror:
		_water.draw_rect(m[0], m[1])


## Whoever is under the surface by `kill_depth` drowns (every Nib of the stage).
func _physics_process(_d: float) -> void:
	var st := stage_node()
	if st == null:
		return
	var sy := surface() + kill_depth
	for q: Player in st.nibs():
		if q.is_active() and q.global_position.y >= sy and q.global_position.x >= rect.position.x and q.global_position.x <= rect.end.x:
			q.die(&"fall")


## The review cards (tools/levels/stage_snapshot.gd): the water and its picture as flat rects; the reflection's colour is blended, the cards know no alpha.
func paint_card(ci: Object) -> void:
	ci.draw_rect(rect, water)
	for m: Array in _mirror:
		ci.draw_rect(m[0], water.lerp(Color(tint, 1.0), alpha))


## The picture in the water (tests): the reflected rects, stage coords.
func reflections() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for m: Array in _mirror:
		out.append(m[0])
	return out


func can_hurt() -> bool:
	return super()


func _draw() -> void:
	super()
	if Game.debug_overlay:
		draw_rect(rect, UiTheme.C.red, false, 1.0)
