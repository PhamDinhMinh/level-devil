class_name StillWaters
extends TrapBase
## Level 048·3 "Still Waters" (docs/BATCH_17_20_REWORK_BUILD.md §3): the pool shows what really holds him. A stone without a picture in the water holds nothing, a
## picture without a stone over it does, and a stone he has used is a lie from then on (its picture goes as he leaves it). When he comes to the door it leaps over
## him into the pool and stands on its ground, the right way up: it is no picture, and where it stands there is no water.
##   pool        the water; its top is the surface
##   stones      what stands over it; `unseen` / `lies` = indices that are not drawn / that hold nothing
##   door        the stage's ExitDoor; it leaves when he is past `door_x`, standing at `door_y` or higher
##   sinks_to    where it stands then (feet)

signal used(i: int)
signal door_left

const WATER := Color("#6FCBE4")
const PICTURE := Color(0.1176, 0.4353, 0.5412, 0.5)
const DEEP := 24.0            ## this far under he drowns
const HOLE := 40.0            ## half of the place without water
const LEAP := 54              ## frames
const LEAP_UP := 190.0

@export var pool := Rect2()
@export var stones: Array[Rect2] = []
@export var unseen: Array = []
@export var lies: Array = []
@export var door: NodePath
@export var door_x := 0.0
@export var door_y := 0.0
@export var sinks_to := Vector2.ZERO

var holds: Array[bool] = []
var gone := false             ## the door has left
var f := 0
var _on := -1                 ## the stone he stands on
var _in := false              ## he is in the hole
var _bodies: Array[StaticBody2D] = []
var _water: Node2D
var _home := Vector2.INF


func _build() -> void:
	def_id = &"still_waters"
	process_physics_priority = 60
	_water = Node2D.new()
	_water.z_index = -1
	_water.draw.connect(func() -> void: paint_card(_water))
	add_child(_water)
	var seen := RectTerrain.new()
	for i in stones.size():
		if not unseen.has(i):
			seen.solids.append(stones[i])
		var b := StaticBody2D.new()
		b.collision_mask = 0
		var cs := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = stones[i].size
		cs.shape = sh
		cs.position = stones[i].get_center()
		b.add_child(cs)
		add_child(b)
		_bodies.append(b)
		holds.append(true)
	seen.world_size = Stage.ROOM
	seen.side_walls = false
	add_child(seen)
	(seen.get_node("Body") as StaticBody2D).collision_layer = 0


func _restore() -> void:
	gone = false
	f = 0
	_on = -1
	_in = false
	for i in stones.size():
		_hold(i, not lies.has(i))
	var d := _door()
	if d:
		if _home == Vector2.INF:
			_home = d.position
		d.position = _home
		d.enabled = true
	_water.queue_redraw()


func _door() -> ExitDoor:
	return get_node_or_null(door) as ExitDoor


func _hold(i: int, on: bool) -> void:
	holds[i] = on
	_bodies[i].collision_layer = 1 if on else 0


func _physics_process(_d: float) -> void:
	var p := stage_player()
	if p == null:
		return
	if gone and f < LEAP:
		_leap()
	if not p.is_active():
		return
	var at := p.global_position
	var now := -1
	if p.is_on_floor():
		for i in stones.size():
			if holds[i] and absf(at.y - stones[i].position.y) < 2.0 and at.x > stones[i].position.x - 12.0 and at.x < stones[i].end.x + 12.0:
				now = i
	if _on >= 0 and now != _on:             # he has left it: from now on it holds nothing
		_hold(_on, false)
		_water.queue_redraw()
		used.emit(_on)
	_on = now
	var d := _door()
	if d and not gone and at.x > door_x and at.y <= door_y + 2.0 and p.is_on_floor():
		gone = true
		f = 0
		d.enabled = false
		_cue("trap")
		p.play_surprise()
		fire(p)
		door_left.emit()
	if at.y > pool.position.y + 2.0 and at.x > pool.position.x and at.x < pool.end.x:
		if f >= LEAP and (_in or absf(at.x - sinks_to.x) < HOLE):
			_in = true
			p.global_position.x = clampf(at.x, sinks_to.x - HOLE + 6.0, sinks_to.x + HOLE - 6.0)
		elif at.y > pool.position.y + DEEP:
			p.die(&"fall")


func _leap() -> void:
	f += 1
	var d := _door()
	var k := float(f) / LEAP
	d.position = _home.lerp(sinks_to, k) - Vector2(0, sin(k * PI) * LEAP_UP)
	if f >= LEAP:
		d.position = sinks_to
		d.enabled = true
		_cue("land")


func paint_card(ci: Object) -> void:
	ci.draw_rect(pool, WATER)
	for i in stones.size():
		if holds[i]:
			var r := stones[i]
			var m := Rect2(r.position.x, 2.0 * pool.position.y - r.end.y, r.size.x, r.size.y).intersection(pool)
			if m.has_area():
				ci.draw_rect(m, WATER.lerp(Color(PICTURE, 1.0), PICTURE.a))


func solid_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for i in stones.size():
		if not lies.has(i):
			out.append(stones[i])
	return out


func dynamic_reach() -> bool:
	return true


## Which stones are left for the way back is what he has made of them.
func reads_him() -> bool:
	return true
