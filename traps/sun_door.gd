class_name SunDoor
extends TrapBase
## Level 047·5 "Catch the Sun" (docs/BATCH_17_20_REWORK_BUILD.md): there is no door in the room, it is in the sun.
##   FOLLOW   it goes along over him in the sky and burns the planks he walks on; it comes down when he stops or turns round, where he is going to be
##   DROP, HOP, ROLL   after him, as in 047·1; the pit is as wide as the sun: there it sticks
##   STUCK    its eyes shut, the door in it. The first time it winks and sets as he comes near (NIGHT); from the second time on it stays stuck_time s
##   NIGHT    teeth where he does not stand; it comes up again out of the ground in front of him (RISE)
##   HANG     asleep, not so high as before; the clouds come (signal clouds_come). It falls when he stands under it on the ground, or a moment after he has
##            come onto the highest cloud. The door is open in it whenever it hangs or is stuck.

signal clouds_come(t: TrapBase)

enum Phase { SKY, FOLLOW, DROP, HOP, ROLL, STUCK, SINK, NIGHT, RISE, HANG }

const R := 48.0
const BITE := 42.0
const HOT := Color("#FFD45A")
const TIRED := Color("#F6B98A")
const WOOD := Color("#B9774A")
const WOOD_DARK := Color("#7E4A33")
const GRAVITY := 2200.0
const ROLL_ACCEL := 520.0
const ROLL_SPEED := 262.0
const HOP_SPEED := 696.0

@export var floor_y := 528.0
@export var sky := Vector2(453.6, 112.0)
@export var hang_y := 200.0
@export var trigger_x := 200.0
@export var pit := Vector2(600, 696)
@export var planks: Array[Rect2] = []
@export var walls := Vector2(48, 1248)
@export var door: NodePath
@export var night_teeth: Array[Rect2] = []
@export var stuck_time := 2.4
@export var high_y := 300.0          ## on a cloud whose top is above this he wakes it

var phase := Phase.SKY
var c := Vector2.ZERO
var v := Vector2.ZERO
var f := 0
var spin := 0.0
var dark := 0.0
var calm := 0.0
var fooled := false
var falls := 0
var night_x := 0.0
var up: Array[Rect2] = []            ## the teeth of this night
var up_t := 0.0
var burn: Array[float] = []
var _bodies: Array[StaticBody2D] = []
var _door: ExitDoor
var _back: Node2D
var _sun: Node2D


func _build() -> void:
	def_id = &"sun_door"
	process_physics_priority = 60
	_back = Node2D.new()
	_back.z_index = -8
	_back.draw.connect(func() -> void: paint_back(_back))
	add_child(_back)
	_sun = Node2D.new()
	_sun.draw.connect(func() -> void: paint_sun(_sun))
	add_child(_sun)
	for r in planks:
		var b := StaticBody2D.new()
		b.collision_mask = 0
		var cs := CollisionShape2D.new()
		var s := RectangleShape2D.new()
		s.size = r.size
		cs.shape = s
		cs.position = r.get_center()
		b.add_child(cs)
		add_child(b)
		_bodies.append(b)


func _restore() -> void:
	c = sky
	v = Vector2.ZERO
	spin = 0.0
	dark = 0.0
	calm = 0.0
	fooled = false
	falls = 0
	up.clear()
	up_t = 0.0
	burn.clear()
	for i in planks.size():
		burn.append(INF)
		_bodies[i].collision_layer = 1
	_door = get_node_or_null(door) as ExitDoor
	_go(Phase.SKY)
	_show()


func _go(ph: Phase) -> void:
	phase = ph
	f = 0
	calm = 0.0


func _held() -> bool:
	if c.x < pit.x + 6.0 or c.x > pit.y - 6.0:
		return true
	return range(planks.size()).any(func(i: int) -> bool: return burn[i] > 0.0 and c.x >= planks[i].position.x - 6.0 and c.x <= planks[i].end.x + 6.0)


func _hop(dir: float) -> void:
	v = Vector2(dir * ROLL_SPEED, -HOP_SPEED)
	_go(Phase.HOP)


func _drop(at: float) -> void:
	falls += 1
	v = Vector2(clampf((at - c.x) / 0.58, -420.0, 420.0), 0.0)
	_go(Phase.DROP)
	_cue("trap")


func on_ground(p: Player) -> bool:
	return p.is_on_floor() and absf(p.global_position.y - floor_y) < 8.0


func _physics_process(delta: float) -> void:
	var p := stage_player()
	if p == null:
		return
	f += 1
	var ground := floor_y - R
	var x := p.global_position.x
	match phase:
		Phase.SKY:
			if p.is_active() and x >= trigger_x:
				fire(p)
				_go(Phase.FOLLOW)
		Phase.FOLLOW:
			v.x = move_toward(v.x, clampf((x - c.x) * 6.0, -300.0, 300.0), 1400.0 * delta)
			c.x += v.x * delta
			if p.is_active():
				if on_ground(p) and absf(c.x - x) < 200.0:
					_scorch(x)
				calm = calm + delta if p.is_on_floor() and p.velocity.x < 10.0 else 0.0
				if calm > 0.2:
					_drop(x + p.velocity.x * 0.5)
		Phase.DROP, Phase.HOP:
			v.y += GRAVITY * delta
			c += v * delta
			_side_walls()
			if c.y >= ground and v.y > 0.0:
				if _held():
					c.y = ground
					Audio.play("land")
					var st := stage_node()
					if st:
						st.shake(5.0, 0.2)
					if phase == Phase.DROP:
						_hop(signf(x - c.x) if absf(x - c.x) > 1.0 else -1.0)
					else:
						v.y = 0.0
						_go(Phase.ROLL)
				else:
					_stick()
		Phase.ROLL:
			var d := x - c.x
			if p.is_active() and p.global_position.y > floor_y - 72.0 and p.global_position.y < floor_y + 8.0:
				if signf(d) != signf(v.x) and absf(d) > 30.0:
					v.x = move_toward(v.x, 0.0, ROLL_ACCEL * 2.0 * delta)
					if absf(v.x) < 8.0:
						_hop(signf(d))
				else:
					v.x = move_toward(v.x, signf(v.x if v.x != 0.0 else d) * ROLL_SPEED, ROLL_ACCEL * delta)
			else:
				v.x = move_toward(v.x, (signf(v.x) if v.x != 0.0 else 1.0) * 240.0, ROLL_ACCEL * delta)
			c.x += v.x * delta
			_side_walls()
			_scorch(c.x)
			if not _held():
				_stick()
		Phase.STUCK:
			c.x = move_toward(c.x, (pit.x + pit.y) / 2.0, 400.0 * delta)
			c.y = move_toward(c.y, floor_y + 24.0, 500.0 * delta)
			if not fooled:
				if f > 24 and (absf(x - c.x) < 100.0 or f > 180):
					fooled = true
					_go(Phase.SINK)
					_cue("creak")
			elif f > stuck_time * 60.0:
				_hop(signf(x - c.x) if x != c.x else 1.0)
				_cue("trap")
		Phase.SINK:
			c.y += 420.0 * delta
			if c.y > floor_y + 260.0:
				_go(Phase.NIGHT)
				night_x = x
				up = night_teeth.filter(func(r: Rect2) -> bool: return absf(r.get_center().x - x) > 72.0)
		Phase.NIGHT:
			up_t = minf(up_t + delta, 0.25)
			if p.is_active() and on_ground(p) and ((f > 40 and absf(x - night_x) > 130.0) or f > 200):
				var way := signf(p.velocity.x) if absf(p.velocity.x) > 10.0 else (1.0 if x < 648.0 else -1.0)
				c.x = x + way * 116.0
				if c.x < walls.x + R or c.x > walls.y - R:
					c.x = x - way * 116.0
				if c.x > pit.x - R and c.x < pit.y + R:
					c.x = pit.x - R if x < c.x else pit.y + R
				c.y = floor_y + R
				v = Vector2.ZERO
				_go(Phase.RISE)
				_cue("creak")
		Phase.RISE:
			v.y = move_toward(v.y, -420.0 if c.y < floor_y - 120.0 else -150.0, 900.0 * delta)
			c.y = maxf(hang_y, c.y + v.y * delta)
			if c.y < floor_y - 160.0:
				c.x = move_toward(c.x, sky.x, 420.0 * delta)
			if c.y <= hang_y and c.x == sky.x:
				_go(Phase.HANG)
				clouds_come.emit(self)
		Phase.HANG:
			v = Vector2.ZERO
			if p.is_active():
				var under := on_ground(p) and absf(x - c.x) < 40.0
				var high := p.is_on_floor() and p.global_position.y < high_y
				calm = calm + delta if under or high else 0.0
				if calm > (0.35 if under else 0.6):
					_drop(x if under else c.x)
	if phase != Phase.NIGHT and phase != Phase.SINK:
		up_t = maxf(0.0, up_t - delta)
	spin += v.x * delta / R
	var night := phase == Phase.NIGHT or phase == Phase.SINK
	dark = move_toward(dark, 1.0 if night else 0.0, (2.0 if night else 0.8) * delta)
	for i in burn.size():
		if burn[i] != INF and burn[i] > 0.0:
			burn[i] -= delta
			if burn[i] <= 0.0:
				_bodies[i].collision_layer = 0
				_cue("creak")
	if p.is_active():
		if phase in [Phase.DROP, Phase.HOP, Phase.ROLL, Phase.RISE]:
			var body := p.feet_rect()
			if Vector2(clampf(c.x, body.position.x, body.end.x), clampf(c.y, body.position.y, body.end.y)).distance_to(c) < BITE:
				p.die(&"sun")
		if phase == Phase.NIGHT and up_t >= 0.25:
			var b := p.feet_rect().grow_individual(-3, 0, -3, -1)
			if up.any(func(r: Rect2) -> bool: return b.intersects(Rect2(r.position.x + 5, r.position.y - 13, r.size.x - 10, 13))):
				p.die(&"hazard")
	_show()


func _stick() -> void:
	v = Vector2.ZERO
	_go(Phase.STUCK)
	_cue("creak")


func _scorch(x: float) -> void:
	for i in planks.size():
		if burn[i] == INF and x > planks[i].position.x - 24.0 and x < planks[i].end.x + 24.0:
			burn[i] = 0.12


func _side_walls() -> void:
	if c.x < walls.x + R or c.x > walls.y - R:
		c.x = clampf(c.x, walls.x + R, walls.y - R)
		v.x = -v.x


func open() -> bool:
	return phase == Phase.HANG or (phase == Phase.STUCK and fooled)


func _show() -> void:
	if _door and _door.sprite:
		_door.position = c + Vector2(0, 24)
		_door.enabled = open()
		_door.visible = open() or phase == Phase.STUCK
		_door.z_index = 1 if phase == Phase.STUCK else 0
	_sun.z_index = -7 if phase in [Phase.SKY, Phase.FOLLOW, Phase.HANG] else (0 if phase in [Phase.RISE, Phase.SINK, Phase.STUCK] else 3)
	_sun.visible = phase != Phase.SKY and phase != Phase.NIGHT
	_sun.queue_redraw()
	_back.queue_redraw()
	queue_redraw()


func paint_back(ci: Object) -> void:
	if phase != Phase.SKY:
		ci.draw_rect(Rect2(sky - Vector2(R, R), Vector2(R, R) * 2.0), SunsetMint.SKY)
	if dark > 0.0:
		var col := Color(0.17, 0.09, 0.32, 0.55 * dark)
		ci.draw_rect(Rect2(-640, -640, 2600, 2100), col)


func paint_sun(ci: Object) -> void:
	var stuck := phase == Phase.STUCK or phase == Phase.SINK
	FallingSun.paint_disc(ci, c, TIRED if stuck else SunsetMint.SUN)
	if stuck or phase == Phase.HANG or phase == Phase.FOLLOW:
		if stuck or phase == Phase.HANG:                 # asleep: two shut eyes over the door
			for x: float in [-27.0, 18.0]:
				ci.draw_rect(Rect2((c + Vector2(x, -12)).snappedf(3.0), Vector2(12, 3)), SunsetMint.INK)
		return
	for i in 3:
		ci.draw_rect(Rect2((c + Vector2.from_angle(spin + i * TAU / 3.0) * 32.0 - Vector2(6, 6)).snappedf(3.0), Vector2(12, 12)), HOT)
	var p := stage_player()
	var look := signf(p.global_position.x - c.x) * 6.0 if p else 0.0
	for x: float in [-15.0, 9.0]:
		ci.draw_rect(Rect2((c + Vector2(x + look, -9)).snappedf(3.0), Vector2(6, 15)), SunsetMint.INK)


func _draw() -> void:
	super()
	paint_front(self)


func paint_front(ci: Object) -> void:
	for i in planks.size():
		if burn.size() > i and burn[i] > 0.0:
			var r := planks[i]
			ci.draw_rect(r, HOT if burn[i] != INF else WOOD)
			ci.draw_rect(Rect2(r.position + Vector2(0, r.size.y - 3.0), Vector2(r.size.x, 3.0)), WOOD_DARK)
			ci.draw_rect(Rect2(r.position + Vector2(r.size.x - 3.0, 0), Vector2(3.0, r.size.y)), WOOD_DARK)
	if up_t <= 0.0:
		return
	for r in up:
		for i in int(round(r.size.x / 24.0)):
			for row in 5:
				var w: float = Spikes.ROWS_TALL[row] * 3.0
				var y := r.position.y - roundf(5.0 * up_t / 0.25) * 3.0 + row * 3.0
				if y < r.position.y:
					ci.draw_rect(Rect2(r.position.x + 24.0 * i + 12.0 - w / 2.0, y, w, 3), Color("#C9C2D1") if row else SunsetMint.SURFACE)


func reads_him() -> bool:
	return true


func pursues() -> bool:
	return true


func solid_rects() -> Array[Rect2]:
	return planks


func dynamic_reach() -> bool:
	return true
