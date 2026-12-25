class_name FiveDoors
extends TrapBase
## Level 048·4 "Pick a Door" (docs/BATCH_17_20_REWORK_BUILD.md §3): five doors, and each turns into something else as he comes to it. What saved him from one is wrong
## for the next: TEETH (jump), FALLS on him and jumps when he jumps (stop), SHOOTS (jump), RUNS and takes the floor along (jump late), HUNTS him (over it, or away over the pit: it falls in).
## Then the real one: it comes up behind his back, is gone as soon as he turns to it, and walks up to him while he stands with his back to it.
##   doors   x of the five, on `floor_y`
##   pit     the piece of floor the fourth takes along
##   door    the stage's ExitDoor, the real one: away until all five are spent

signal spent(i: int)

enum Is { DOOR, WAIT, ACT, SPENT }

const NEAR: Array[float] = [84.0, 116.0, 190.0, 92.0, 130.0]
const RUN := 176.0             ## the fifth, after him
const FALL_TIME := 18          ## frames the second needs to fall over
const CREEP := 84.0            ## the real one, behind his back
const BEHIND := 132.0
const SEEN := 12               ## frames until a new one stands behind him

@export var doors: Array = [288.0, 480.0, 696.0, 888.0, 1128.0]
@export var floor_y := 528.0
@export var pit := Rect2(852, 528, 96, 192)
@export var door: NodePath
@export var ends := Vector2(63, 1233)

var phase: Array[int] = []
var f: Array[int] = []
var pos: Array[Vector2] = []
var shot := Vector2.INF
var shot_dir := -1
var pit_open := false
var hunt_dir := 0.0
var real_x := INF              ## INF = not there
var real_wait := 0
var turned := 0                ## times he has turned to the real one
var _pics: Array[Sprite2D] = []
var _teeth: Node2D
var _hz: Hazard
var _tile: StaticBody2D
var _tile_vis: BlockVisual
var _tile_v := 0.0
var _ball: Node2D


func _build() -> void:
	def_id = &"five_doors"
	process_physics_priority = 60
	_teeth = Node2D.new()
	add_child(_teeth)
	var tx := float(doors[0]) - 24.0
	for i in 2:
		var s := Sprite2D.new()
		s.texture = Spikes.TEX_TALL
		s.centered = false
		s.scale = Vector2(3, 3)
		s.position = Vector2(tx + i * 24.0, floor_y - 15.0)
		_teeth.add_child(s)
	_hz = Hazard.new()
	var rs := Spikes.tooth_rects(2, true)
	for i in rs.size():
		rs[i].position += Vector2(tx, floor_y - 15.0)
	_hz.rect = rs[0]
	_hz.extra = rs.slice(1)
	add_child(_hz)
	_tile = StaticBody2D.new()
	_tile.collision_mask = 0
	var cs := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = pit.size
	cs.shape = sh
	cs.position = pit.get_center()
	_tile.add_child(cs)
	add_child(_tile)
	_tile_vis = BlockVisual.new()
	_tile_vis.rect = pit
	_tile.add_child(_tile_vis)
	for i in doors.size():
		var s := Sprite2D.new()
		s.texture = ExitDoor.TEX
		s.scale = Vector2(3, 3)
		s.offset = Vector2(0, -8)
		add_child(s)
		_pics.append(s)
		phase.append(Is.DOOR)
		f.append(0)
		pos.append(Vector2.ZERO)
	_ball = Node2D.new()
	_ball.z_index = 1
	_ball.draw.connect(func() -> void:
		_ball.draw_circle(Vector2.ZERO, 9.0, SunsetMint.BODY)
		_ball.draw_circle(Vector2(-2, -2), 5.0, SunsetMint.EDGE))
	add_child(_ball)


func _restore() -> void:
	for i in doors.size():
		phase[i] = Is.DOOR
		f[i] = 0
		pos[i] = Vector2(float(doors[i]), floor_y)
		_pics[i].visible = true
		_pics[i].rotation = 0.0
		_pics[i].texture = ExitDoor.TEX
		_pics[i].position = pos[i]
	_teeth.position = Vector2(0, 17)
	_teeth.visible = false
	_hz.active = false
	shot = Vector2.INF
	_ball.visible = false
	pit_open = false
	hunt_dir = 0.0
	_tile_v = 0.0
	_tile.position = Vector2.ZERO
	_tile.collision_layer = 1
	_tile_vis.position = Vector2.ZERO
	_tile.visible = true
	real_x = INF
	real_wait = 40
	turned = 0
	_show_real()


func _door() -> ExitDoor:
	return get_node_or_null(door) as ExitDoor


func _show_real() -> void:
	var d := _door()
	if d:
		d.enabled = real_x != INF
		d.visible = real_x != INF
		if real_x != INF:
			d.position = Vector2(real_x, floor_y)


func all_spent() -> bool:
	return phase.all(func(q: int) -> bool: return q == Is.SPENT)


func _physics_process(delta: float) -> void:
	var p := stage_player()
	if p == null:
		return
	var at := p.global_position
	for i in doors.size():
		if phase[i] == Is.DOOR and p.is_active() and absf(at.x - pos[i].x) < NEAR[i]:
			phase[i] = Is.ACT
			f[i] = 0
			_cue("trap")
			if state == State.BEFORE:
				fire(p)
		elif phase[i] == Is.ACT:
			f[i] += 1
			_act(i, p, delta)
			_pics[i].position = pos[i]
	if shot != Vector2.INF:
		shot.x += shot_dir * 380.0 * delta
		_ball.position = shot
		_kill(p, Rect2(shot - Vector2(8, 8), Vector2(16, 16)), &"bullet")
		if shot.x < ends.x or shot.x > ends.y:
			shot = Vector2.INF
			_ball.visible = false
			_spend(2)
	if pit_open and _tile.visible:
		_tile_v += 1500.0 * delta
		_tile.position.y += _tile_v * delta
		if _tile.position.y > 400.0:
			_tile.visible = false
	if all_spent() and p.is_active():
		_real(p, delta)


func _kill(p: Player, r: Rect2, cause: StringName) -> void:
	if p.is_active() and p.feet_rect().grow(-3.0).intersects(r):
		p.die(cause)


func _spend(i: int) -> void:
	phase[i] = Is.SPENT
	_pics[i].visible = false
	spent.emit(i)


func _act(i: int, p: Player, delta: float) -> void:
	var k := f[i]
	match i:
		0:                                      # its foot is a row of teeth
			_teeth.visible = true
			_pics[0].visible = false
			_teeth.position.y = 17.0 * maxf(0.0, 1.0 - k / 5.0)
			_hz.active = k >= 3
			if k >= 5:
				_spend(0)
		1:                                      # it falls over, onto him
			var side := -1.0 if p.global_position.x < pos[1].x and k == 1 or _pics[1].rotation < 0.0 else 1.0
			_pics[1].rotation = side * PI / 2.0 * pow(minf(1.0, float(k) / FALL_TIME), 2.0)
			if k < FALL_TIME:
				if k > 2 and not p.is_on_floor():
					pos[1].y = maxf(pos[1].y - 9.0, floor_y - 54.0)          # he jumps: it jumps too
				if k > 5:
					var tip := pos[1] + Vector2(0, -44).rotated(_pics[1].rotation)
					_kill(p, Rect2(minf(tip.x, pos[1].x) - 6.0, tip.y - 6.0, absf(tip.x - pos[1].x) + 12.0, pos[1].y - tip.y + 6.0), &"crush")
			elif k == FALL_TIME:
				pos[1].y = floor_y
				var st := stage_node()
				if st:
					st.shake(3.0, 0.15)
				_cue("land")
			elif k > FALL_TIME + 24:
				pos[1].y += 4.0                 # and sinks into the floor
				if pos[1].y > floor_y + 24.0:
					_spend(1)
		2:                                      # it opens and shoots
			if k == 1:
				_pics[2].texture = ExitDoor.TEX_OPEN
				shot_dir = -1 if p.global_position.x < pos[2].x else 1
				shot = pos[2] + Vector2(shot_dir * 12.0, -16.0)
				_ball.position = shot
				_ball.visible = true
			if k > 40:
				_pics[2].visible = false
		3:                                      # it goes further off and takes the floor along
			if k == 1:
				pit_open = true
				_tile.collision_layer = 0
			var q := minf(1.0, k / 24.0)
			pos[3] = Vector2(lerpf(float(doors[3]), 1008.0, q), floor_y - sin(q * PI) * 60.0)
			if k > 60:
				var back := minf(1.0, (k - 60) / 30.0)          # and back again, into its own pit
				pos[3] = Vector2(lerpf(1008.0, pit.get_center().x, back), floor_y - sin(back * PI) * 90.0 + maxf(0.0, back - 0.7) * 700.0)
				if back >= 1.0:
					_spend(3)
		4:                                      # it comes after him
			if k > 12:
				if hunt_dir == 0.0:                 # it cannot turn: whoever jumps over it sees it run on into the pit
					hunt_dir = signf(p.global_position.x - pos[4].x)
				pos[4].x += hunt_dir * RUN * delta if pos[4].y <= floor_y else 0.0
				var over := pit_open and pos[4].x > pit.position.x + 10.0 and pos[4].x < pit.end.x - 10.0
				if over or pos[4].y > floor_y:
					pos[4].y += 5.0 + (pos[4].y - floor_y) * 0.08
				_pics[4].offset.y = -8.0 - (2.0 if k % 16 < 8 else 0.0)
				_kill(p, Rect2(pos[4] + Vector2(-13, -44), Vector2(26, 44)), &"crush")
				if pos[4].y > floor_y + 240.0:
					_pics[4].offset.y = -8.0
					_spend(4)


## The real one: only behind his back.
func _real(p: Player, delta: float) -> void:
	var at := p.global_position
	var back := -float(p.facing)
	var left := ends.x if at.x < pit.get_center().x else pit.end.x + 15.0
	var right := pit.position.x - 15.0 if at.x < pit.get_center().x else ends.y
	if real_x != INF and signf(real_x - at.x) == signf(p.facing) and absf(real_x - at.x) > ExitDoor.HALF_W:
		real_x = INF
		real_wait = SEEN
		turned += 1
	elif real_x == INF:
		real_wait -= 1
		var want := at.x + back * BEHIND
		if real_wait <= 0 and want > left and want < right and p.is_on_floor():
			real_x = want
	elif absf(real_x - at.x) > 1.0:
		real_x = clampf(move_toward(real_x, at.x, CREEP * delta), left, right)
	_show_real()


func dynamic_reach() -> bool:
	return true


func reads_him() -> bool:
	return true
