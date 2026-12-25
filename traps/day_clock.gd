class_name DayClock
extends TrapBase
## Level 047·3 "Sundown" (docs/BATCH_17_20_REWORK_BUILD.md): the time of day is his. Every step to the right makes it later, every step to the left earlier,
## at his own running speed; pushing against a wall does the same while he stands. The sun of the picture shows it.
##   bridge     there by day only (planks); stars: two steps of light, there by night only, each falls star_time s after he has landed on it
##   teeth      rows (left end, floor, width) asleep by day, up teeth_time s after nightfall
##   late_teeth the same, but only once the sun has cheated him
##   door       there by night only. When he comes within door_near of it the sun jumps up again, and from then on it goes the other way: left is later
## The day begins at 0 and ends at day_len; a night of night_len follows, then the next day: a way back to the night before is always open.

const HOT := Color("#FFD45A")
const WOOD := Color("#B9774A")
const WOOD_DARK := Color("#7E4A33")
const DUSK := Color(0.17, 0.09, 0.32, 0.6)
const SKY_X := 453.6
const SKY_Y := 112.0

@export var start := 460.0          ## time at the start of a life
@export var day_len := 1000.0
@export var night_len := 480.0
@export var pace := 244.0
@export var bridge := Rect2()
@export var stars: Array[Rect2] = []
@export var star_time := 0.45
@export var teeth: Array[Rect2] = []
@export var late_teeth: Array[Rect2] = []
@export var teeth_time := 0.25
@export var door: NodePath
@export var door_near := 64.0
@export var cheat_to := 800.0

var t := 460.0
var turn := 1.0                     ## -1 once it goes the other way
var night := false
var cheated := false
var shown := 460.0                  ## the picture follows the time (it jumps up in a moment, not at once)
var up := 0.0                       ## s of this night (teeth)
var star_t: Array[float] = []       ## s since he landed on it (-1 = not yet)
var _bridge: StaticBody2D
var _stars: Array[StaticBody2D] = []
var _door: ExitDoor
var _back: Node2D
var _front: Node2D
var _veil: Node2D


func _build() -> void:
	def_id = &"day_clock"
	process_physics_priority = -20
	_back = Node2D.new()
	_back.z_index = -8
	_back.draw.connect(func() -> void: paint_sky(_back))
	add_child(_back)
	var ridges := Node2D.new()      # over the sun: it goes down behind the hills. Drawn once.
	ridges.z_index = -7
	ridges.draw.connect(func() -> void: paint_ridges(ridges))
	add_child(ridges)
	_veil = Node2D.new()            # the dusk lies over the hills too
	_veil.z_index = -6
	_veil.draw.connect(func() -> void: paint_veil(_veil))
	add_child(_veil)
	_front = Node2D.new()
	_front.z_index = 0
	_front.draw.connect(func() -> void: paint_front(_front))
	add_child(_front)
	_bridge = _slab(bridge, false)
	for r in stars:
		_stars.append(_slab(Rect2(r.position, Vector2(r.size.x, 8)), true))


func _slab(r: Rect2, one_way: bool) -> StaticBody2D:
	var b := StaticBody2D.new()
	b.collision_mask = 0
	var cs := CollisionShape2D.new()
	var q := RectangleShape2D.new()
	q.size = r.size
	cs.shape = q
	cs.position = r.get_center()
	cs.one_way_collision = one_way
	b.add_child(cs)
	add_child(b)
	return b


func _restore() -> void:
	t = start
	shown = start
	turn = 1.0
	cheated = false
	night = false
	up = 0.0
	star_t.clear()
	for r in stars:
		star_t.append(-1.0)
	_door = get_node_or_null(door) as ExitDoor
	_set_things()


func _set_things() -> void:
	_bridge.collision_layer = 0 if night else 1
	for i in _stars.size():
		_stars[i].collision_layer = (1 << 5) if night and star_t[i] < star_time else 0
	if _door and _door.sprite:
		_door.enabled = night
		_door.visible = night


func all_teeth() -> Array[Rect2]:
	return teeth + late_teeth if cheated else teeth


func _physics_process(delta: float) -> void:
	var p := stage_player()
	if p == null:
		return
	if p.is_active() and absf(p.move_axis) > 0.01:
		t = fposmod(t + signf(p.move_axis) * turn * pace * delta, day_len + night_len)
	var was := night
	night = t >= day_len
	if night != was:
		fire(p)
		_cue("creak" if night else "trap")
		up = 0.0
		for i in star_t.size():
			star_t[i] = -1.0
	if night:
		up += delta
		for i in stars.size():
			if star_t[i] < 0.0 and p.is_active() and p.is_on_floor() and absf(p.global_position.y - stars[i].position.y) < 4.0 \
					and absf(p.global_position.x - stars[i].get_center().x) < stars[i].size.x / 2.0 + 12.0:
				star_t[i] = 0.0
			elif star_t[i] >= 0.0:
				star_t[i] += delta
		if p.is_active() and not cheated and _door and p.is_on_floor() and absf(p.global_position.y - _door.position.y) < 8.0 and absf(p.global_position.x - _door.position.x) < door_near:
			cheated = true
			turn = -1.0
			t = cheat_to
			night = false
			_cue("trap")
			p.play_surprise()
		elif p.is_active() and up >= teeth_time:
			var b := p.feet_rect().grow_individual(-3, 0, -3, -1)
			for r in all_teeth():
				if b.intersects(Rect2(r.position.x + 5, r.position.y - 13, r.size.x - 10, 13)):
					p.die(&"hazard")
	var gap := fposmod(t - shown + (day_len + night_len) / 2.0, day_len + night_len) - (day_len + night_len) / 2.0
	shown = fposmod(shown + clampf(gap, -1500.0 * delta, 1500.0 * delta), day_len + night_len)
	_set_things()
	_back.queue_redraw()
	_front.queue_redraw()
	_veil.queue_redraw()


## 0 by day, 1 by night; it gets dark a little before the sun is gone, so he can see it coming.
func dark() -> float:
	if shown >= day_len:
		return clampf(minf(0.7 + (shown - day_len) / 60.0, 0.7 + (day_len + night_len - shown) / 60.0), 0.0, 1.0)
	return 0.7 * clampf(maxf((shown - day_len + 160.0) / 160.0, (100.0 - shown) / 100.0), 0.0, 1.0)


func sun() -> Vector2:
	var u := shown / day_len
	var u0 := start / day_len
	var top := (430.0 - SKY_Y) / sin(PI * u0)
	return Vector2(SKY_X + (u - u0) * 900.0, 430.0 - top * sin(PI * clampf(u, -0.2, 1.2)))


func paint_sky(ci: Object) -> void:
	ci.draw_rect(Rect2(SKY_X - 48.0, SKY_Y - 48.0, 96, 96), SunsetMint.SKY)
	if shown < day_len:
		FallingSun.paint_disc(ci, sun())


func paint_veil(ci: Object) -> void:
	var k := dark()
	if k > 0.0:
		var col := DUSK
		col.a *= k
		ci.draw_rect(Rect2(-640, -640, 2600, 2100), col)
	if shown >= day_len:
		for i in 14:
			ci.draw_rect(Rect2(70 + (i * 211) % 1150, 84 + (i * 97) % 230, 6, 6), HOT if i % 3 else SunsetMint.SUN)


func paint_ridges(ci: Object) -> void:
	for layer: Array in SunsetMint.RIDGES:
		for q: Vector2 in SunsetMint.ridge_steps(-640.0, 1936.0, 528.0, layer):
			ci.draw_rect(Rect2(q.x, q.y, SunsetMint.RIDGE_STEP, 1160.0 - q.y), layer[2])


func paint_front(ci: Object) -> void:
	if not night:
		var n := int(round(bridge.size.x / 48.0))
		for i in n:
			var r := Rect2(bridge.position + Vector2(48 * i, 0), Vector2(48, bridge.size.y))
			ci.draw_rect(r, WOOD)
			ci.draw_rect(Rect2(r.position + Vector2(0, r.size.y - 3), Vector2(48, 3)), WOOD_DARK)
			ci.draw_rect(Rect2(r.position + Vector2(45, 0), Vector2(3, r.size.y)), WOOD_DARK)
		return
	for i in stars.size():
		var y := stars[i].position.y
		if star_t[i] >= star_time:
			y += 700.0 * pow(star_t[i] - star_time, 2.0) * 2.0
		if y > 700.0:
			continue
		var c := Vector2(stars[i].get_center().x, y)
		ci.draw_rect(Rect2(stars[i].position.x, y, stars[i].size.x, 6), HOT)
		ci.draw_rect(Rect2(c.x - 9, y + 6, 18, 6), HOT)
		ci.draw_rect(Rect2(c.x - 3, y + 12, 6, 6), HOT)
	var k := clampf(up / teeth_time, 0.0, 1.0)
	for r in all_teeth():
		for i in int(round(r.size.x / 24.0)):
			for row in 5:
				var w: float = Spikes.ROWS_TALL[row] * 3.0
				var y := r.position.y - roundf(15.0 * k / 3.0) * 3.0 + row * 3.0
				if y < r.position.y:
					ci.draw_rect(Rect2(r.position.x + 24.0 * i + 12.0 - w / 2.0, y, w, 3), SunsetMint.INK)


func reads_him() -> bool:
	return true


func solid_rects() -> Array[Rect2]:
	return [bridge]


func dynamic_reach() -> bool:
	return true
