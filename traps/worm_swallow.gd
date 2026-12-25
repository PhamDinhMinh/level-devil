class_name WormSwallow
extends TrapBase
## Level 046·4 "Swallowed" (docs/BATCH_17_20_REWORK_PROPOSAL.md §3): the worm of 046·1 eats the door before his eyes. It still hears every landing on the sand and
## bites from below. But while he stands on one of the `perches` it waits beside him, its mouth wide open to the sky, and from above that is a way in: he is
## swallowed, and the second screen of the room (Stage.view_lock, room_width 2592) is its belly.
##   the belly has two chambers. Every landing in it makes it gulp, and so does its clock (`gulp_time`): with each gulp the wall behind him comes `gulp_step` nearer
##   the door stands at the end of the upper one, on a ring; when he comes near the ring opens and the door is swallowed deeper, to the other end of the lower one.
##   The ring shuts after `ring_open` s and opens again with every gulp; shutting, it bites
## Nothing shows before it moves: the sand is flat and the door on it is a door.

enum Phase { DOOR, EAT, WAIT, TURN, SWIM, BITE, GAPE, SWALLOW, BELLY }

const FIRST_SCREEN := Rect2(8, 0, 1280, 720)
const SECOND_SCREEN := Rect2(1304, 0, 1280, 720)
const HALF := 46.0
const REACH := 54.0
const THROAT := 36.0         ## half width of the way in
const INSIDE := Color("#5B2036")

@export var sand := Rect2(192, 528, 1056, 192)
@export var perches: Array[Rect2] = []       ## stones in the sand he can stand on
@export var gapes: Array[float] = []         ## where the mouth waits for each of them
@export var bait_x := 480.0
@export var eat_at := 130.0                  ## he is this near when it eats the door
@export var door: NodePath
@export var turn_time := 0.35
@export var swim_speed := 420.0
@export var belly_spawn := Vector2(1488, 150)
@export var meals: Array[Rect2] = []         ## stones it has eaten, in his way
@export var ring := Rect2(2304, 288, 96, 48)
@export var ring_at := 2200.0
@export var ring_open := 0.9
@export var low_floor := 576.0
@export var gulp_time := 1.5
@export var gulp_step := 120.0

var phase := Phase.DOOR
var wx := 0.0
var tgt := 0.0
var f := 0
var up := 0.0
var gap := 0.0
var hump := 0.0
var perch := -1
var gulps := 0
var fallen := false           ## the door is in the lower chamber
var ring_f := -1              ## frames since the ring opened; −1 = shut
var walls := Vector2.ZERO     ## face of the wall behind him in the upper (from the left) and in the lower chamber (from the right)
var wall_to := Vector2.ZERO
var _clock := 0
var _heard := -1
var _arrived := false
var _door_f := -1
var _bait: Sprite2D
var _front: Node2D
var _inside: Node2D
var _ring: CollisionShape2D


func _build() -> void:
	def_id = &"worm_swallow"
	process_physics_priority = 60
	z_index = 1
	WormArt.solid(self, sand)
	for r in perches + meals + belly():
		WormArt.solid(self, r)
	_ring = WormArt.solid(self, ring).get_child(0) as CollisionShape2D
	_bait = WormArt.door_sprite(self)
	_inside = Node2D.new()
	_inside.z_as_relative = false
	_inside.z_index = -1
	_inside.draw.connect(func() -> void: paint_inside(_inside))
	add_child(_inside)
	_front = Node2D.new()
	_front.z_index = 3
	_front.draw.connect(func() -> void: paint_front(_front))
	add_child(_front)
	_listen.call_deferred()


## The flesh around the two chambers.
func belly() -> Array[Rect2]:
	var x := 1296.0
	var bottom := ring.end.y
	return [Rect2(x, 0, 1296, 96), Rect2(x, 96, 48, 480), Rect2(x + 1248, 96, 48, 480), Rect2(x, ring.position.y, ring.position.x - x, ring.size.y),
		Rect2(ring.end.x, ring.position.y, x + 1296 - ring.end.x, bottom - ring.position.y), Rect2(x, low_floor, 1296, 720 - low_floor)]


func _listen() -> void:
	var p := stage_player()
	if p:
		p.landed.connect(func() -> void: hear(p))


func _door() -> ExitDoor:
	return get_node_or_null(door) as ExitDoor


func _home() -> Vector2:
	return Vector2(1416, low_floor)


func _look(r: Rect2) -> void:
	var st := stage_node()
	if st:
		st.view_lock = r


func _go(ph: Phase) -> void:
	phase = ph
	f = 0


func _restore() -> void:
	_go(Phase.DOOR)
	wx = bait_x
	tgt = bait_x
	up = 0.0
	gap = 0.0
	hump = 0.0
	perch = -1
	gulps = 0
	fallen = false
	ring_f = -1
	walls = Vector2(1344, 2544)
	wall_to = walls
	_clock = 0
	_heard = -1
	_arrived = false
	_door_f = -1
	_look(FIRST_SCREEN)
	var p := stage_player()
	if p:
		p.visible = true
	var d := _door()
	if d:
		d.enabled = false
		d.position = Vector2(ring.get_center().x, ring.position.y)
	_show()


func hear(p: Player) -> void:
	if not p.is_active():
		return
	if phase == Phase.BELLY:
		if _arrived:
			_heard = 6
		_arrived = true           # it does not feel him come down the throat
	elif absf(p.global_position.y - sand.position.y) < 6.0 and phase in [Phase.WAIT, Phase.GAPE, Phase.TURN, Phase.SWIM] and p.global_position.x > sand.position.x:
		tgt = _free(p.global_position.x)
		if phase in [Phase.WAIT, Phase.GAPE]:
			_go(Phase.TURN)


## The nearest place where the mouth has room beside the stones.
func _free(x: float) -> float:
	x = clampf(x, sand.position.x + HALF, sand.end.x - HALF)
	for r in perches:
		if x > r.position.x - HALF and x < r.end.x + HALF:
			x = r.position.x - HALF - 2.0 if x < r.get_center().x else r.end.x + HALF + 2.0
	return x


## The stone he stands on (−1 = none).
func _on_perch(p: Player) -> int:
	if p.is_on_floor():
		for i in perches.size():
			var r := perches[i]
			if absf(p.global_position.y - r.position.y) < 4.0 and p.global_position.x > r.position.x - 12.0 and p.global_position.x < r.end.x + 12.0:
				return i
	return -1


func _physics_process(delta: float) -> void:
	var p := stage_player()
	if p == null or not enabled:
		return
	f += 1
	if p.is_active() and phase in [Phase.WAIT, Phase.TURN, Phase.SWIM, Phase.GAPE]:
		var on := _on_perch(p)
		if on >= 0 and (on != perch or phase == Phase.WAIT):
			perch = on
			tgt = gapes[on]
			_go(Phase.SWIM)
	match phase:
		Phase.DOOR:
			if p.is_active() and absf(p.global_position.x - bait_x) < eat_at:
				fire(p)
				_cue("trap")
				_go(Phase.EAT)
		Phase.EAT:
			up = minf(1.0, f / 6.0) if f < 40 else maxf(0.0, 1.0 - (f - 40) / 8.0)
			gap = 1.0 if f < 12 else maxf(0.0, 1.0 - (f - 12) / 4.0)
			if f >= 3 and f <= 40:
				_bite(p)
			if f > 50:
				_go(Phase.WAIT)
		Phase.WAIT:
			perch = -1
			hump = move_toward(hump, 0.0, 6.0 * delta)
		Phase.TURN:
			up = maxf(0.0, up - 0.12)
			perch = -1
			if f >= int(turn_time * 60.0):
				_go(Phase.SWIM)
				_cue("creak")
		Phase.SWIM:
			if up > 0.0:                    # it has to go down first
				up = maxf(0.0, up - 0.12)
			else:
				hump = move_toward(hump, 1.0, 8.0 * delta)
				wx = move_toward(wx, tgt, swim_speed * delta)
				if absf(wx - tgt) < 1.0:
					_go(Phase.GAPE if perch >= 0 else Phase.BITE)
		Phase.BITE:
			hump = 0.0
			if f == 1:
				_cue("trap")
			up = minf(1.0, f / 5.0) if f < 30 else maxf(0.0, 1.0 - (f - 30) / 8.0)
			gap = 1.0 if f < 7 else maxf(0.0, 1.0 - (f - 7) / 4.0)
			if f >= 2 and f <= 30:
				_bite(p)
			if f > 40:
				_go(Phase.WAIT)
		Phase.GAPE:
			hump = 0.0
			gap = 1.0
			up = minf(1.0, f / 14.0)
			_mouth_open(p)
		Phase.SWALLOW:
			gap = maxf(0.0, 1.0 - f / 6.0)
			up = 1.0 if f < 14 else maxf(0.0, 1.0 - (f - 14) / 12.0)
			if f >= 34:
				_arrive(p)
		Phase.BELLY:
			_belly(p, delta)
	_show()


func _rim() -> float:
	return sand.position.y - WormArt.TALL * up


func _bite(p: Player) -> void:
	if p.is_active() and absf(p.global_position.x - wx) <= REACH and p.global_position.y > _rim() and p.global_position.x < 1296.0:
		p.die(&"worm")


## From above he falls in, from the side it kills.
func _mouth_open(p: Player) -> void:
	if not p.is_active():
		return
	var dx := absf(p.global_position.x - wx)
	var deep := p.global_position.y - _rim()
	if dx <= THROAT and p.velocity.y > 0.0 and deep > 0.0 and deep < 48.0 and up >= 1.0:
		_cue("door")
		p.freeze()
		p.visible = false
		_go(Phase.SWALLOW)
	elif dx <= REACH and deep > 6.0 and dx > THROAT:
		p.die(&"worm")


func _arrive(p: Player) -> void:
	_go(Phase.BELLY)
	_look(SECOND_SCREEN)
	p.visible = true
	p.reset_to(belly_spawn)
	p.play_surprise()


func _gulp() -> void:
	gulps += 1
	_clock = 0
	_heard = -1
	_cue("creak")
	var st := stage_node()
	if st:
		st.tremble(3.0, 0.2)
	if fallen:
		if ring_f < 0:
			ring_f = 0
	if _low():
		wall_to.y -= gulp_step
	else:
		wall_to.x += gulp_step


func _low() -> bool:
	var p := stage_player()
	return p.global_position.y > ring.end.y + 36.0


func _belly(p: Player, delta: float) -> void:
	_clock += 1
	if _heard > 0:
		_heard -= 1
	if _heard == 0 or _clock >= int(gulp_time * 60.0):
		_gulp()
	walls.x = move_toward(walls.x, wall_to.x, 600.0 * delta)
	walls.y = move_toward(walls.y, wall_to.y, 600.0 * delta)
	var x := p.global_position.x
	var y := p.global_position.y
	if not fallen and p.is_active() and x > ring_at:
		fallen = true
		ring_f = 0
		_door_f = 0
		_cue("trap")
	if ring_f >= 0:
		ring_f += 1
		if ring_f > int(ring_open * 60.0):
			ring_f = -1
			if p.is_active() and x > ring.position.x - 8.0 and x < ring.end.x + 8.0 and y > ring.position.y + 6.0 and y - 36.0 < ring.end.y - 12.0:
				p.die(&"worm")
	if _door_f >= 0:
		_carry_door()
	if p.is_active() and ((not _low() and x - 12.0 < walls.x) or (_low() and x + 12.0 > walls.y)):
		p.die(&"worm")


## Through the ring, then along the lower chamber to its far end.
func _carry_door() -> void:
	var d := _door()
	if d == null:
		return
	_door_f += 1
	var t := _door_f / 60.0
	var from := Vector2(ring.get_center().x, ring.position.y)
	d.position = Vector2(from.x, minf(from.y + 1300.0 * t * t, low_floor))
	if t > 0.5:
		d.position.x = move_toward(from.x, _home().x, (t - 0.5) * 900.0)
	if is_equal_approx(d.position.x, _home().x):
		d.position = _home()
		d.enabled = true
		_door_f = -1


func _show() -> void:
	_ring.disabled = ring_f >= 0
	_bait.visible = phase == Phase.DOOR or (phase == Phase.EAT and f < 16)
	_bait.position = Vector2(bait_x - 15.0, sand.position.y - 48.0 + (0.0 if phase == Phase.DOOR else f * 3.0))
	queue_redraw()
	for n: Node2D in [_front, _inside]:
		if n:
			n.queue_redraw()


func _draw() -> void:
	super()
	paint(self)


func paint(ci) -> void:
	WormArt.sand(ci, sand)
	for r in perches:
		SunsetMint.draw_block(ci, r)


func paint_inside(ci) -> void:
	if phase != Phase.BELLY:
		return
	ci.draw_rect(Rect2(1296, 0, 1296, 760), INSIDE)
	var wall := func(r: Rect2) -> void:
		ci.draw_rect(r, WormArt.FLESH)
		var x := r.position.x
		while x < r.end.x:
			ci.draw_rect(Rect2(x, r.position.y, minf(6.0, r.end.x - x), r.size.y), WormArt.FLESH_DARK)
			x += 48.0
		ci.draw_rect(Rect2(r.position, Vector2(r.size.x, 6)), WormArt.FLESH_LIGHT)
		ci.draw_rect(Rect2(r.position.x, r.end.y - 6.0, r.size.x, 6), WormArt.FLESH_LIGHT)
	if walls.x > 1345.0:
		wall.call(Rect2(1344, 96, walls.x - 1344.0, ring.position.y - 96.0))
	if walls.y < 2543.0:
		wall.call(Rect2(walls.y, ring.end.y, 2544.0 - walls.y, low_floor - ring.end.y))
	for r in belly():
		wall.call(r)
	if ring_f < 0:
		wall.call(ring)
	else:
		for side: float in [-1.0, 1.0]:
			WormArt.tooth(ci, ring.position.x if side > 0.0 else ring.end.x, ring.position.y + 9.0, side)
			WormArt.tooth(ci, ring.position.x if side > 0.0 else ring.end.x, ring.position.y + 27.0, side)
	for r in meals:
		SunsetMint.draw_block(ci, r)


func paint_front(ci) -> void:
	if hump > 0.02 and up <= 0.0:
		WormArt.hump(ci, wx, sand.position.y, hump)
	if up > 0.0:
		WormArt.mouth(ci, wx, sand.position.y, up, gap)


## Everything it paints, in one go (the cards: tools/levels/stage_snapshot.gd).
func card_paint(ci) -> void:
	paint_inside(ci)
	if phase != Phase.BELLY:
		paint(ci)
		paint_front(ci)


func solid_rects() -> Array[Rect2]:
	return [sand, ring] + perches + meals + belly()


func reads_him() -> bool:
	return true


func dynamic_reach() -> bool:
	return true
