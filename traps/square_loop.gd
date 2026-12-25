extends TrapBase
## Batch 16 (Level 050 (built as 046) stage 4; reference L46 S4, docs/research/batch16_l46_measured.md R46-4-2…6): the teleport squares of the game (one look, Teleporter.block_look)
## that go round a tower: up along one side of it, behind it, down along the other side, and so on, all at one speed. Touching one dissolves Nib
## as every teleport square does; where he comes out depends on which way the square was going:
##   up_x, down_x     middle of the lane in which they rise, and of the one in which they sink (stage coords)
##   high             the height (y of their middle) at which they go behind the tower, and come out again on the other side
##   up_low, down_low where they come out to rise, and where they go in after they have sunk
##   count, speed     how many, evenly spread, and how fast (pt/s); `start` = how far the first one has come along the lane when a life starts
##   up_exit, down_exit   where his feet come out (stage coords), `travel_time` later, without speed
## Behind the tower a square is neither seen nor felt. They stand still until Nib has control, so every life begins the same.
## Fires on every use (`triggered`); `used(trap, up)`.

signal used(trap: Node, up: bool)

const SIZE := 40.0

@export var up_x := 456.0
@export var down_x := 840.0
@export var high := 0.0
@export var up_low := 250.0
@export var down_low := 480.0
@export var count := 4
@export var speed := 130.0
@export var start := 0.0
@export var up_exit := Vector2(912, -200)
@export var down_exit := Vector2(372, 400)
@export var travel_time := 0.65

var tiles: Array[Node2D] = []
var gone := 0.0                 ## How far they have come (pt along the loop).
var travelling := false
var _cool := 0.0


class Tile extends Node2D:
	func _draw() -> void:
		var r := Rect2(-SIZE / 2.0, -SIZE / 2.0, SIZE, SIZE)
		draw_rect(r, UiTheme.C.gp_hazard)
		for i in 3:
			draw_rect(r.grow(-SIZE / 8.0 * (i + 0.5)), UiTheme.C.blue if i % 2 == 0 else UiTheme.C.gp_hazard)


func _build() -> void:
	def_id = &"square_loop"
	for i in count:
		var t := Tile.new()
		t.name = "Square%d" % (i + 1)
		add_child(t)
		tiles.append(t)


func _restore() -> void:
	gone = 0.0
	travelling = false
	_cool = 0.0
	_place()


func across() -> float:
	return absf(down_x - up_x)


func way() -> float:
	return up_low + down_low - 2.0 * high + 2.0 * across()


## Where square i is now: x, y and +1 rising, −1 sinking, 0 behind the tower.
func where(i: int) -> Vector3:
	var s := fposmod(start + gone + way() * i / count, way())
	if s < up_low - high:
		return Vector3(up_x, up_low - s, 1)
	s -= up_low - high + across()
	if s < 0.0:
		return Vector3((up_x + down_x) / 2.0, high, 0)
	if s < down_low - high:
		return Vector3(down_x, high + s, -1)
	return Vector3((up_x + down_x) / 2.0, down_low, 0)


func _place() -> void:
	for i in count:
		var w := where(i)
		tiles[i].position = Vector2(w.x, w.y)
		tiles[i].visible = w.z != 0.0


func _physics_process(delta: float) -> void:
	var p := stage_player()
	if p == null or not enabled:
		return
	if p.is_active() or travelling:
		gone += speed * delta
		_place()
	_cool -= delta
	if travelling or _cool > 0.0 or not p.is_active():
		return
	var f := p.feet_rect()
	f.position = to_local(f.position)
	for i in count:
		var w := where(i)
		if w.z != 0.0 and Rect2(w.x - SIZE / 2.0, w.y - SIZE / 2.0, SIZE, SIZE).intersects(f):
			_use(p, w.z > 0.0)
			return


func _use(p: Player, up: bool) -> void:
	travelling = true
	_cue("trap")
	p.teleport_out()
	var g := _gen
	var t := _tween()
	t.tween_interval(travel_time)
	t.tween_callback(func() -> void:
		if g != _gen:
			return
		travelling = false
		_cool = 0.2
		p.teleport_in(p.free_feet_near(to_global(up_exit if up else down_exit))))
	used.emit(self, up)
	fire(p)


func _on_trigger(_p: Player) -> void:
	_set_state(State.BEFORE)


func can_hurt() -> bool:
	return false


func dynamic_reach() -> bool:
	return true


func trigger_rects() -> Array[Rect2]:
	return []
