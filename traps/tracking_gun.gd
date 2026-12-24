extends TrapBase
## Batch 14 (Level 044, stage 4, our own design): a cannon on a wall that slides up and down it after Nib and fires where he is going to be. It is
## seen from the start and does nothing until he is in its corridor. No clock: everything it does answers him. No class_name (that would need an
## import): preload("res://traps/tracking_gun.gd").
##
##   wall_x, dir     the wall it stands on and the way it looks (+1 right, −1 left)
##   heights         the highest and the lowest height of its middle; rest_y = where it stands at the start of a life
##   follow          pt/s along the wall
##   zone            it works while his middle is in this rect; outside it stands still
##   min_range       it does not fire at one who is nearer than this
##   aim_time        so long its muzzle must have stood at the height it wants (within 5 pt) before it fires; with `patience` s without that it
##                   fires all the same (somebody who dances up and down in front of it)
##   reload          from one shot to the next
##   lead            it aims at the height he will have when the bullet gets there, if he goes on as he does now (false = where he is)
##   bullet_speed    pt/s, straight on; the bullet ends at the first solid
##   bullet_size     length and thickness, as in Level 023
## Signals: triggered = its first shot of a life; fired(gun, n) = every shot.

signal fired(gun: TrapBase, n: int)

const SIZE := 48.0

@export var wall_x := 48.0
@export_range(-1, 1) var dir := 1
@export var heights := Vector2(72, 168)
@export var rest_y := 120.0
@export var follow := 90.0
@export var zone := Rect2()
@export var min_range := 300.0
@export var aim_time := 0.35
@export var patience := 1.2
@export var reload := 2.4
@export var lead := true
@export var bullet_speed := 200.0
@export var bullet_size := Vector2(48, 34)

var y := 0.0                       ## Height of its middle.
var shots := 0
var bullets: Array[Node2D] = []
var _on_mark := 0.0
var _waiting := 0.0
var _load := 0.0
var _gun: BlockVisual
var _query: PhysicsShapeQueryParameters2D


func _build() -> void:
	def_id = &"tracking_gun"
	_gun = BlockVisual.new()
	_gun.name = "Gun"
	_gun.rect = Rect2(-SIZE / 2.0, -SIZE / 2.0, SIZE, SIZE)
	_gun.look = BlockVisual.Look.CANNON
	_gun.facing = dir
	_gun.bleed_bottom = 0.0
	add_child(_gun)
	_gun.z_index = 2
	_query = PhysicsShapeQueryParameters2D.new()
	_query.shape = RectangleShape2D.new()
	(_query.shape as RectangleShape2D).size = bullet_size - Vector2(4, 4)
	_query.collision_mask = 1 << 0


func _restore() -> void:
	y = rest_y
	shots = 0
	_on_mark = 0.0
	_waiting = 0.0
	_load = 0.0
	for b in bullets:
		b.queue_free()
	bullets.clear()
	_place()


func _place() -> void:
	_gun.position = Vector2(wall_x + dir * SIZE / 2.0, y)


func muzzle() -> Vector2:
	return Vector2(wall_x + dir * SIZE, y)


## The height it wants to stand at for somebody at `at` who moves at `v`.
func mark(at: Vector2, v: Vector2) -> float:
	var to := at.y
	if lead:
		var gap := maxf(0.0, (at.x - muzzle().x) * dir)
		to += v.y * clampf(gap / maxf(60.0, bullet_speed - v.x * dir), 0.0, 2.0)
	return clampf(to, heights.x, heights.y)


func _physics_process(delta: float) -> void:
	_fly(delta)
	var p := stage_player()
	if p == null or not p.is_active() or not enabled or not _chain_armed or cancelled:
		return
	_load = maxf(0.0, _load - delta)
	var at := p.global_position + Vector2(0, -18)
	if not zone.has_point(at):
		_on_mark = 0.0
		_waiting = 0.0
		return
	var want := mark(at, p.velocity)
	y = move_toward(y, want, follow * delta)
	_place()
	_on_mark = _on_mark + delta if absf(want - y) <= 5.0 else 0.0
	if _load > 0.0 or (at.x - muzzle().x) * dir < min_range:
		_waiting = 0.0
		return
	_waiting += delta
	if _on_mark >= aim_time or _waiting >= patience:
		_shoot(p)


func _shoot(p: Player) -> void:
	shots += 1
	_load = reload
	_on_mark = 0.0
	_waiting = 0.0
	var b := Node2D.new()
	b.name = "Bullet%d" % shots
	b.z_index = 1
	var art := Shells.ShellArt.new()
	art.size = Vector2(bullet_size.y, bullet_size.x)
	art.look = Shells.Look.BULLET
	art.rotation = -PI / 2.0 * dir
	b.add_child(art)
	var h := Hazard.new()
	h.rect = Rect2(-bullet_size / 2.0, bullet_size).grow(-3.0)
	b.add_child(h)
	b.position = Vector2(wall_x + dir * SIZE / 2.0, y)
	add_child(b)
	bullets.append(b)
	_cue("trap")
	fired.emit(self, shots)
	if state == State.BEFORE:
		fire(p)


func _fly(delta: float) -> void:
	for b: Node2D in bullets.duplicate():
		b.position.x += dir * bullet_speed * delta
		_query.transform = Transform2D(0.0, to_global(b.position))
		var out: bool = (b.position.x - muzzle().x) * dir > 0.0 and not get_world_2d().direct_space_state.intersect_shape(_query, 1).is_empty()
		if out or b.position.x < -60.0 or b.position.x > 1356.0:
			bullets.erase(b)
			b.queue_free()


func _on_trigger(_p: Player) -> void:
	_set_state(State.AFTER)


func dynamic_reach() -> bool:
	return true
