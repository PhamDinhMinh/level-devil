class_name SceneChange
extends TrapBase
## Level 047·4 "Change of Scenery" (docs/BATCH_17_20_REWORK_BUILD.md): the ground and the painted hills change places.
##   ground     (left end, right end) of the floor that is his only until he has come past trigger_x: then it is paint, and the near hills are ground.
##              They run to the left like waves; in their troughs stand teeth.
##   gap        where the floor has a hole once it is ground again. It becomes ground with his first jump, and from then on every jump changes the two over.
##              What is not ground is always seen in the picture behind: the waves go on there, and so does the hole.
##   door       past door_x it turns to paint; the real one rides away on a crest, and the hills are ground until he has caught it
## The ground is not a body: it is worked out under his feet after every step (support()), as a wave has no straight top.

enum Act { REST, HILLS, FLOOR, RIDE }

const WAVE := 336.0
const SPEED := 96.0
const AMP := 60.0
const MID := 534.0
const TIP := 579.0                  ## the teeth in the troughs: tips at this y, base 15 lower
const COL := 12.0

@export var ground := Vector2(264, 984)
@export var floor_y := 528.0
@export var trigger_x := 400.0
@export var gap := Vector2(744, 840)
@export var door: NodePath
@export var door_x := 1080.0

var act := Act.REST
var crest := 0.0                    ## x of one crest
var rise := 0.0                     ## 0 = flat, 1 = whole waves
var changes := 0
var _jump := -1000
var _stood := false
var _blocks: Array[StaticBody2D] = []
var _door: ExitDoor
var _home := Vector2.ZERO
var _back: Node2D
var _paint: Node2D


func _build() -> void:
	def_id = &"scene_change"
	process_physics_priority = 60       # after his own step
	_back = Node2D.new()                # the far hills again, without the near ones: these are the trap's from now on. Drawn once.
	_back.z_index = -8
	_back.visible = false
	_back.draw.connect(func() -> void: paint_back(_back))
	add_child(_back)
	_paint = Node2D.new()
	_paint.z_index = -7
	_paint.draw.connect(func() -> void: paint_picture(_paint))
	add_child(_paint)
	for q: Vector2 in [Vector2(ground.x, gap.x), gap, Vector2(gap.y, ground.y)]:
		var r := Rect2(q.x, floor_y, q.y - q.x, 720.0 - floor_y)
		var b := StaticBody2D.new()
		b.collision_mask = 0
		var cs := CollisionShape2D.new()
		var s := RectangleShape2D.new()
		s.size = r.size
		cs.shape = s
		cs.position = r.get_center()
		b.add_child(cs)
		var v := BlockVisual.new()
		v.rect = r
		b.add_child(v)
		add_child(b)
		_blocks.append(b)


func _restore() -> void:
	act = Act.REST
	crest = 0.0
	rise = 0.0
	changes = 0
	_jump = -1000
	_stood = false
	_door = get_node_or_null(door) as ExitDoor
	if _door:
		if _home == Vector2.ZERO:
			_home = _door.position
		_door.position = _home
	_look()


func _look() -> void:
	for i in _blocks.size():
		_blocks[i].collision_layer = 1 if act == Act.REST else 0
		_blocks[i].visible = act == Act.REST or (act == Act.FLOOR and i != 1)
	if _back:
		_back.visible = act != Act.REST
		_paint.queue_redraw()
	queue_redraw()


func hills() -> bool:
	return act == Act.HILLS or act == Act.RIDE


func wave(x: float) -> float:
	return lerpf(floor_y, MID - AMP * cos(TAU * (x - crest) / WAVE), rise)


## The ground under x now; INF = none.
func support(x: float) -> float:
	if x < ground.x - 12.0 or x > ground.y + 12.0:
		return INF
	if hills():
		return wave(clampf(x, ground.x, ground.y))
	return INF if x > gap.x + 6.0 and x < gap.y - 6.0 else floor_y


func _go(a: Act) -> void:
	act = a
	changes += 1
	_cue("creak")


func _physics_process(delta: float) -> void:
	var p := stage_player()
	if p == null:
		return
	if act == Act.REST:
		if p.is_active() and p.global_position.x >= trigger_x and p.is_on_floor():
			fire(p)
			crest = p.global_position.x - 36.0
			_jump = p.last_jump_frame
			_stood = true
			_go(Act.HILLS)
			_cue("trap")
			_look()
		return
	crest -= SPEED * delta
	rise = move_toward(rise, 1.0, delta / 0.2)
	var at := p.global_position
	if p.is_active():
		if act != Act.RIDE and p.last_jump_frame != _jump:
			_jump = p.last_jump_frame
			if at.x > ground.x and at.x < ground.y:
				_go(Act.FLOOR if act == Act.HILLS else Act.HILLS)
		if act != Act.RIDE and at.x > door_x and p.is_on_floor():
			_go(Act.RIDE)
			_cue("trap")
			p.play_surprise()
		_carry(p)
		at = p.global_position
		if at.x > ground.x and at.x < ground.y and ((hills() and at.y > TIP + 4.0 and rise >= 1.0) or (act == Act.FLOOR and at.y > 606.0)):
			p.die(&"hazard")
	if act == Act.RIDE and _door:
		_door.position = Vector2(door_at(), wave(door_at()) + 3.0)
	_look()


func door_at() -> float:
	return ground.x + 24.0 + fposmod(crest - ground.x - 24.0, WAVE * 2.0)


## Puts him on the ground of this moment: he goes along with it up and down; one who is in it is lifted out quickly.
func _carry(p: Player) -> void:
	var y := support(p.global_position.x)
	if y == INF or p.velocity.y < 0.0:
		_stood = false
		return
	var deep := p.global_position.y - y
	if deep >= -0.5 or (_stood and deep > -14.0):
		p.global_position.y = y if absf(deep) < 14.0 else p.global_position.y - 14.0
		p.velocity.y = 0.0
		p.hold_footing()
		_stood = true
	else:
		_stood = false


static func _column(ci: Object, x: float, y: float, w: float) -> void:
	ci.draw_rect(Rect2(x, y, w, 760.0 - y), SunsetMint.BODY)
	ci.draw_rect(Rect2(x, y, w, SunsetMint.SURFACE_H), SunsetMint.SURFACE)
	ci.draw_rect(Rect2(x, y + SunsetMint.SURFACE_H, w, SunsetMint.EDGE_H), SunsetMint.EDGE)


func paint_back(ci: Object) -> void:
	ci.draw_rect(Rect2(-640, 330, 2600, 800), SunsetMint.SKY)
	for i in 2:
		for q: Vector2 in SunsetMint.ridge_steps(-640.0, 1936.0, floor_y, SunsetMint.RIDGES[i]):
			ci.draw_rect(Rect2(q.x, q.y, SunsetMint.RIDGE_STEP, 1160.0 - q.y), SunsetMint.RIDGES[i][2])


## What is only a picture now, in the colour of the near hills.
func paint_picture(ci: Object) -> void:
	if act == Act.REST:
		return
	var col: Color = SunsetMint.RIDGE_NEAR
	if act == Act.FLOOR:
		var x := ground.x
		while x < ground.y:
			var y := roundf(wave(x + COL / 2.0) / 3.0) * 3.0
			ci.draw_rect(Rect2(x, y, COL, 760.0 - y), col)
			x += COL
		ci.draw_rect(Rect2(gap.x, 624, gap.y - gap.x, 136), SunsetMint.BODY)
		ci.draw_rect(Rect2(gap.x, 624, gap.y - gap.x, SunsetMint.SURFACE_H), SunsetMint.SURFACE)
		ci.draw_rect(Rect2(gap.x, 624 + SunsetMint.SURFACE_H, gap.y - gap.x, SunsetMint.EDGE_H), SunsetMint.EDGE)
		_teeth(ci, gap.x, gap.y, 609.0)
	else:
		ci.draw_rect(Rect2(ground.x, floor_y, gap.x - ground.x, 240), col)
		ci.draw_rect(Rect2(gap.y, floor_y, ground.y - gap.y, 240), col)
	if act == Act.RIDE:
		ci.draw_rect(Rect2(_home.x - 15, _home.y - 48, 30, 48), col)


func _teeth(ci: Object, x0: float, x1: float, y: float) -> void:
	var x := x0
	while x < x1 - 1.0:
		for row in 5:
			var w: float = Spikes.ROWS_TALL[row] * 3.0
			ci.draw_rect(Rect2(x + 12.0 - w / 2.0, y + row * 3.0, w, 3), SunsetMint.INK)
		x += 24.0


func _draw() -> void:
	super()
	paint_ground(self)


func paint_ground(ci: Object) -> void:
	if not hills():
		return
	if rise >= 1.0:
		_teeth(ci, ground.x, ground.y, TIP)
	var x := ground.x
	while x < ground.y:
		var y := roundf(wave(x + COL / 2.0) / 3.0) * 3.0
		_column(ci, x, y, COL)
		x += COL


func reads_him() -> bool:
	return true


func solid_rects() -> Array[Rect2]:
	return [Rect2(ground.x, floor_y, ground.y - ground.x, 720.0 - floor_y)]


func dynamic_reach() -> bool:
	return true
