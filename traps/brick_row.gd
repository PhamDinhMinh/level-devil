extends TrapBase
## Batch 14 (Level 044 S5; reference L44 S5, docs/research/batch14_l44_measured.md R44-5-…): one row of the wall of bricks over a ball_ride. The row is as
## wide as `area`, cut into `count` equal bricks; name the row in the ride's `blocks` (it has to stand before the ride in the stage).
## A brick is out of the wall as soon as Nib touches it from below or from the side; he is thrown back. From above it holds him,
## but only HOLDS times: a fast way along over the wall gets there, a slow one falls through (and never ends up there for good).
## What a brick was hiding is the same for the whole row (`gives`), WHERE it comes to is his own doing:
##   ITSELF   the brick comes down, slowly and straight. Touched again on its way it is gone for good (and throws him back once more); what it
##            finds of the paddle down there it breaks off
##   SAW      a saw comes out of the hole after him, straight to the spot where he is going to come down, and is there `trail` s after him:
##            whoever goes back up the way he came flies into it, a paddle that stays there loses a piece
##   DOOR     nothing comes out, but the door hears of the hole (brick_door, signal opened)
## shrinks = true: with the first brick of this row the paddle gets short (reference R44-5-6).
## No random numbers; everything is stepped in physics frames.

signal opened(x: float)             ## The middle of a brick that has just gone out of the wall.

enum Gives { ITSELF, SAW, DOOR }

const GAP := 3.0
const FALL := 500.0                 ## pt/s²: how it gets to fall_speed.
const HOLDS := 8                    ## Touches from above that a brick stands.
const LOOSE := 0.1                  ## s: it only starts when he is off it.

@export var ride: NodePath
@export var area := Rect2(240, 132, 816, 40)
@export var count := 6
@export var gives: Gives = Gives.DOOR
@export var fall_speed := 100.0
@export var saw_radius := 18.0
@export var trail := 0.7
@export var break_off := 36.0
@export var shrinks := false

var bricks: Array[Brick] = []
var _saws: Array[SawDisc] = []
var _way: Array[Vector2] = []       ## Speed of each saw (zero = not on its way).
var _bitten: Array[bool] = []       ## Each saw breaks off one piece only.
var _last := -1                     ## Frame of the last saw: two bricks hit at their joint give one.


## One brick. The ride asks it where it is and tells it that it was hit.
class Brick extends Node2D:
	enum { WHOLE, FALLS, GONE }
	var row: TrapBase
	var rect := Rect2()             ## Where it sits in the wall, stage coords.
	var now := WHOLE
	var speed := 0.0
	var knocks := 0                 ## Touches from above.
	var age := 0.0                  ## s since it left the wall.
	var visual: BlockVisual

	func _init(r: TrapBase, at: Rect2) -> void:
		row = r
		rect = at
		visual = BlockVisual.new()
		visual.name = "Block"
		visual.rect = Rect2(-at.size / 2.0, at.size)
		visual.bleed_bottom = 0.0
		visual.bleed_moving = false
		add_child(visual)

	func back() -> void:
		now = WHOLE
		speed = 0.0
		age = 0.0
		knocks = 0
		position = rect.get_center()
		visual.z_index = 1
		visible = true

	func ball_rect() -> Rect2:
		return Rect2() if now == GONE else Rect2(position - rect.size / 2.0, rect.size)

	func ball_hit(_nib: Player, normal: Vector2) -> void:
		if now == FALLS:
			go()
			return
		if normal.y < 0.0:
			knocks += 1
		if normal.y >= 0.0 or knocks > HOLDS:
			row.out(self)

	func go() -> void:
		now = GONE
		visible = false


func _build() -> void:
	def_id = &"brick_row"
	var w := area.size.x / count
	for i in count:
		var b := Brick.new(self, Rect2(area.position + Vector2(w * i, 0), Vector2(w, area.size.y)).grow(-GAP / 2.0))
		b.name = "Brick%d" % (i + 1)
		add_child(b)
		bricks.append(b)
	if gives == Gives.SAW:
		for i in count:
			var s := SawDisc.new()
			s.name = "Saw%d" % (i + 1)
			s.r = saw_radius
			s.live = false
			s.z_index = 2
			add_child(s)
			_saws.append(s)
			_way.append(Vector2.ZERO)
			_bitten.append(false)


func _restore() -> void:
	for b in bricks:
		b.back()
	for i in _saws.size():
		_saws[i].set_live(false)
		_way[i] = Vector2.ZERO
		_bitten[i] = false
	_last = -1


## The ride takes its blocks one by one.
func ball_parts() -> Array:
	return bricks


func left() -> int:
	return bricks.filter(func(b: Brick) -> bool: return b.now == Brick.WHOLE).size()


func out(b: Brick) -> void:
	if b.now != Brick.WHOLE:
		return
	b.now = Brick.FALLS if gives == Gives.ITSELF else Brick.GONE
	b.visible = gives == Gives.ITSELF
	if state == State.BEFORE and shrinks:
		_ball().paddle_node().shorten()
	fire(null)
	_cue("trap")
	if gives == Gives.SAW and _last != Engine.get_physics_frames():
		_last = Engine.get_physics_frames()
		_send(bricks.find(b))
	opened.emit(b.rect.get_center().x)


func _ball() -> Node:
	return get_node(ride)


func _send(i: int) -> void:
	var ball := _ball()
	var there: Vector2 = ball.landing()          # x, seconds
	if is_nan(there.x):
		return
	var from := bricks[i].rect.get_center()
	from.x = clampf(ball.at.x, bricks[i].rect.position.x + saw_radius, bricks[i].rect.end.x - saw_radius)
	_saws[i].position = from
	_saws[i].set_live(true)
	_way[i] = (Vector2(there.x, ball.paddle_node().face()) - from) / (there.y + trail)


func _physics_process(delta: float) -> void:
	if state == State.BEFORE:
		return
	var pad: Node = _ball().paddle_node()
	var floor_y: float = _ball().field.end.y
	var low := floor_y + 60.0
	for b in bricks:
		if b.now != Brick.FALLS:
			continue
		b.age += delta
		if b.age < LOOSE:
			continue
		b.speed = minf(fall_speed, b.speed + FALL * delta)
		b.position.y += b.speed * delta
		if b.ball_rect().intersects(pad.rect_now()):
			pad.break_off(break_off, b.position.x)
			b.go()
		elif b.position.y > low:
			b.go()
		elif b.ball_rect().end.y > floor_y:
			b.visual.z_index = 0          # it goes down behind the floor, not in front of it
	for i in _saws.size():
		if _way[i] == Vector2.ZERO:
			continue
		var s := _saws[i]
		s.position += _way[i] * delta
		s.art.rotation += 9.0 * delta
		var r: Rect2 = pad.rect_now()
		if not _bitten[i] and s.position.distance_to(s.position.clamp(r.position, r.end)) < saw_radius - 2.0:
			_bitten[i] = true
			pad.break_off(break_off, s.position.x)
		s.z_index = 0 if s.position.y + saw_radius > floor_y else 2
		if s.position.y > low:
			s.set_live(false)
			_way[i] = Vector2.ZERO


func dynamic_reach() -> bool:
	return true


## The saw goes to where his own touch of the paddle sends him.
func reads_him() -> bool:
	return gives == Gives.SAW
