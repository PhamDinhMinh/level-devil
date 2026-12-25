class_name CloudRide
extends TrapBase
## Level 047·2 "Cloud Nine" and 047·5 (docs/BATCH_17_20_REWORK_BUILD.md): the clouds of the picture hold him.
##   clouds     they drift from his first step on (so at rest they are the painted ones); one he lands on rains itself away in rain_time s, back after gone_time s
##   painted    only paint: it does not drift and holds nobody
##   storm      the first cloud he leaves goes dark, follows him under the ceiling and strikes where he stands still: a bolt kills him and breaks `wall`
##   door       at door_x a cloud under it takes it up, past him, to swing for ever between roam.x and roam.y (middle of the cloud, top at roam_y)
## With fire_with set the clouds are not there until the trap is fired: then they come in from the left and the right (047·5).

enum Storm { NONE, RISE, FOLLOW, CHARGE, BOLT }
enum Door { REST, LIFT, FLY, ROAM }

const DARK := Color("#8A6F95")
const RAIN := Color("#BFE3F0")
const HOT := Color("#FFD45A")
const STONE := Color("#8E97AB")
const H := 18.0
const STORM_Y := 96.0

@export var clouds: Array[Rect2] = []
@export var painted: Array[Rect2] = []
@export var drift := 20.0
@export var period := 3.2
@export var rain_time := 0.8
@export var gone_time := 2.0
@export var storm := false
@export var storm_speed := 190.0
@export var wall := Rect2()
@export var door: NodePath
@export var door_x := 1090.0
@export var roam := Vector2(740, 900)
@export var roam_y := 480.0
@export var floor_y := 528.0
@export var pit_y := 684.0

var t := 0.0                        ## s since his first step
var going := false
var here := 1.0                     ## 0 = still outside the room (fire_with), 1 = all there
var x: Array[float] = []            ## left ends now
var wet: Array[float] = []          ## s it has been raining (-1 = dry)
var gone: Array[float] = []         ## s until it forms again (0 = there)
var act := Storm.NONE
var s := Vector2.ZERO               ## the dark cloud: middle of its top
var f := 0
var calm := 0.0
var strikes := 0
var broken := false
var bits: Array[Dictionary] = []
var dstate := Door.REST
var dc := Vector2.ZERO              ## the door's cloud: middle of its top
var _way := -1.0
var _on := -1
var _bodies: Array[AnimatableBody2D] = []
var _dbody: AnimatableBody2D
var _wall_body: StaticBody2D
var _wall_vis: BlockVisual
var _door: ExitDoor
var _home := Vector2.ZERO
var _sky: Node2D
var _bolt: Node2D


func _build() -> void:
	def_id = &"cloud_ride"
	process_physics_priority = -20
	_sky = Node2D.new()
	_sky.z_index = -7
	_sky.draw.connect(func() -> void: paint_sky(_sky))
	add_child(_sky)
	_bolt = Node2D.new()
	_bolt.z_index = 3
	_bolt.draw.connect(func() -> void: paint_storm(_bolt))
	add_child(_bolt)
	for r in clouds:
		_bodies.append(_body(r.size.x))
	if not door.is_empty():
		_dbody = _body(96.0)
	if wall.has_area():
		_wall_body = StaticBody2D.new()
		_wall_body.collision_layer = 1 << 0
		_wall_body.collision_mask = 0
		var cs := CollisionShape2D.new()
		var q := RectangleShape2D.new()
		q.size = wall.size
		cs.shape = q
		cs.position = wall.get_center()
		_wall_body.add_child(cs)
		add_child(_wall_body)
		_wall_vis = BlockVisual.new()
		_wall_vis.stone = true
		_wall_vis.rect = wall
		_wall_body.add_child(_wall_vis)


func _body(w: float) -> AnimatableBody2D:
	var b := AnimatableBody2D.new()
	b.sync_to_physics = false
	b.collision_layer = 1 << 5
	b.collision_mask = 0
	var cs := CollisionShape2D.new()
	var q := RectangleShape2D.new()
	q.size = Vector2(w - 12.0, 8)
	cs.shape = q
	cs.position = Vector2(0, 4)
	cs.one_way_collision = true
	cs.one_way_collision_margin = 4.0
	b.add_child(cs)
	add_child(b)
	return b


func _restore() -> void:
	t = 0.0
	going = false
	here = 1.0 if fire_with.is_empty() else 0.0
	x.clear()
	wet.clear()
	gone.clear()
	for r in clouds:
		x.append(r.position.x)
		wet.append(-1.0)
		gone.append(0.0)
	act = Storm.NONE
	f = 0
	calm = 0.0
	strikes = 0
	broken = false
	bits.clear()
	_on = -1
	dstate = Door.REST
	_way = -1.0
	if _wall_body:
		_wall_body.collision_layer = 1 << 0
		_wall_vis.visible = true
	_door = get_node_or_null(door) as ExitDoor if not door.is_empty() else null
	if _door:
		if _home == Vector2.ZERO:
			_home = _door.position
		_door.position = _home
		dc = _home
	_place()


func _on_trigger(_p: Player) -> void:
	_cue("creak")


func offset(i: int) -> float:
	return drift * (sin(TAU * t / period + i * 0.8) - sin(i * 0.8) * exp(-t))


## The cloud he stands on, or -1.
func under(p: Player) -> int:
	if not p.is_on_floor():
		return -1
	for i in clouds.size():
		if gone[i] <= 0.0 and here >= 1.0 and absf(p.global_position.y - clouds[i].position.y) < 4.0 \
				and p.global_position.x > x[i] - 8.0 and p.global_position.x < x[i] + clouds[i].size.x + 8.0:
			return i
	return -1


func _physics_process(delta: float) -> void:
	var p := stage_player()
	if p == null:
		return
	f += 1
	if p.is_active() and absf(p.move_axis) > 0.01:
		going = true
	if state == State.TRIGGERED or fire_with.is_empty():
		here = move_toward(here, 1.0, delta / 0.9)
	if going and here >= 1.0:
		t += delta
	for i in clouds.size():
		x[i] = clouds[i].position.x + offset(i) + (1.0 - here) * (-900.0 if i % 2 == 0 else 1300.0)
		if gone[i] > 0.0:
			gone[i] = maxf(0.0, gone[i] - delta)
		elif wet[i] >= 0.0:
			wet[i] += delta
			if wet[i] >= rain_time:
				wet[i] = -1.0
				gone[i] = gone_time
	if p.is_active():
		var on := under(p)
		if on >= 0 and wet[on] < 0.0:
			wet[on] = 0.0
			fire(p)
		if storm and act == Storm.NONE and _on >= 0 and on != _on:
			act = Storm.RISE
			s = Vector2(x[_on] + clouds[_on].size.x / 2.0, clouds[_on].position.y)
			gone[_on] = gone_time
			wet[_on] = -1.0
			_cue("trap")
		_on = on
	_storm_step(p, delta)
	_door_step(p, delta)
	for b in bits:
		b.v.y += 1500.0 * delta
		b.p += b.v * delta
	_place()


func _storm_step(p: Player, delta: float) -> void:
	match act:
		Storm.RISE:
			s.y = move_toward(s.y, STORM_Y, 520.0 * delta)
			if s.y <= STORM_Y:
				act = Storm.FOLLOW
		Storm.FOLLOW:
			s.x = move_toward(s.x, p.global_position.x, storm_speed * delta)
			calm = calm + delta if p.is_active() and absf(s.x - p.global_position.x) < 14.0 else 0.0
			if calm > 0.2:
				act = Storm.CHARGE
				f = 0
		Storm.CHARGE:
			if f >= 24:
				act = Storm.BOLT
				f = 0
				strikes += 1
				_cue("trap")
				var st := stage_node()
				if st:
					st.shake(5.0, 0.2)
				if wall.has_area() and not broken and s.x > wall.position.x - 16.0 and s.x < wall.end.x + 16.0:
					_break()
		Storm.BOLT:
			if p.is_active() and absf(p.global_position.x - s.x) < 20.0 and f <= 6:
				p.die(&"bolt")
			if f > 12:
				act = Storm.FOLLOW
				calm = -0.5


func _break() -> void:
	broken = true
	_wall_body.collision_layer = 0
	_wall_vis.visible = false
	for i in 8:
		bits.append({"p": wall.position + Vector2(12 + 24 * (i % 2), 12 + 48 * (i / 2)), "v": Vector2(-150 + 300 * (i % 2), -260 - 30 * i)})


func _door_step(p: Player, delta: float) -> void:
	if _door == null:
		return
	match dstate:
		Door.REST:
			if p.is_active() and p.global_position.x > door_x and going:
				dstate = Door.LIFT
				_way = minf(p.global_position.y, floor_y) - 48.0
				_cue("creak")
			return
		Door.LIFT:
			dc.y = move_toward(dc.y, _way, 260.0 * delta)
			if dc.y == _way:
				dstate = Door.FLY
		Door.FLY:
			dc.x -= 205.0 * delta
			if dc.x < roam.y:
				dc.y = move_toward(dc.y, roam_y, 160.0 * delta)
			if dc.x <= roam.x:
				dstate = Door.ROAM
				_way = 1.0
		Door.ROAM:
			dc.y = move_toward(dc.y, roam_y, 160.0 * delta)
			dc.x += _way * 110.0 * delta
			if dc.x > roam.y:
				_way = -1.0
			elif dc.x < roam.x:
				_way = 1.0
	_door.position = dc


func _place() -> void:
	for i in _bodies.size():
		_bodies[i].position = Vector2(x[i] + clouds[i].size.x / 2.0, clouds[i].position.y)
		_bodies[i].collision_layer = (1 << 5) if gone[i] <= 0.0 and here >= 1.0 else 0
	if _dbody:
		_dbody.position = dc
		_dbody.collision_layer = (1 << 5) if dstate != Door.REST else 0
	_sky.queue_redraw()
	_bolt.queue_redraw()


## A cloud as SunsetMint.draw_background paints it, its top at `y`, `k` of its width there.
static func paint_cloud(ci: Object, left: float, y: float, w: float, col := SunsetMint.CLOUD, k := 1.0) -> void:
	var c := left + w / 2.0
	var h := roundf(w * k / 6.0) * 3.0
	ci.draw_rect(Rect2(c - maxf(h - 15.0, 0.0), y, maxf(h - 15.0, 0.0) * 2.0, 9), col)
	ci.draw_rect(Rect2(c - h, y + 9, h * 2.0, 9), col)


func paint_sky(ci: Object) -> void:
	for r in painted:
		paint_cloud(ci, r.position.x, r.position.y, r.size.x)
	for i in clouds.size():
		if gone[i] > 0.3:
			continue
		var k := 1.0 - gone[i] / 0.3
		var c := clouds[i]
		if wet[i] >= 0.0:
			var u := wet[i] / rain_time
			k = 1.0 - 0.55 * u
			for d in 6:
				var dx := c.size.x * (0.2 + 0.12 * d)
				ci.draw_rect(Rect2(roundf(x[i] + dx), c.position.y + 21.0 + fposmod(d * 23.0 + wet[i] * 240.0, 60.0), 3, 9), RAIN)
		paint_cloud(ci, roundf(x[i]), c.position.y, c.size.x, SunsetMint.CLOUD.lerp(DARK, 0.35 * maxf(wet[i], 0.0) / rain_time), k)
	if dstate != Door.REST:
		paint_cloud(ci, roundf(dc.x - 48.0), dc.y, 96.0)


func paint_storm(ci: Object) -> void:
	for b in bits:
		if b.p.y < 780.0:
			ci.draw_rect(Rect2((b.p as Vector2).round() - Vector2(9, 9), Vector2(18, 18)), STONE)
	if act == Storm.NONE:
		return
	var col := DARK if act != Storm.CHARGE or f % 8 < 4 else HOT
	paint_cloud(ci, roundf(s.x - 56.0), roundf(s.y), 112.0, col)
	if act == Storm.BOLT:
		var to := wall.position.y if wall.has_area() and s.x > wall.position.x - 16.0 and s.x < wall.end.x + 16.0 and strikes == 1 else (floor_y if s.x < clouds[0].position.x - 48.0 or s.x > 960.0 else pit_y)
		var y := s.y + H
		var i := 0
		while y < to:
			ci.draw_rect(Rect2(roundf(s.x) - 9.0 + (6.0 if i % 2 else -3.0), y, 12, minf(24.0, to - y)), HOT if f < 6 else SunsetMint.SUN)
			y += 24.0
			i += 1


func reads_him() -> bool:
	return true


func pursues() -> bool:
	return storm


func can_hurt() -> bool:
	return true


func floor_only_rects() -> Array[Rect2]:
	return clouds


func dynamic_reach() -> bool:
	return true
