class_name FallingSun
extends TrapBase
## Prototype (docs/BATCH_17_20_REWORK_PROPOSAL.md §4, 047·1 "Nice Weather"): the sun of the picture comes down. For 46 levels it was only painted.
## He runs under it: it drops where he is going to be, hops at him, and rolls after him; every time it has to turn round it hops (so he can run under it).
## The wooden bridge burns behind it. Where it cannot see him (in a hole of the floor, on the upper line) it rolls on, from wall to wall, until the
## burnt pit swallows it: night. When he walks to the door the sun comes up again, right in front of him, and goes back to its place in the sky.
##   planks      the bridge, one rect each (solid from above and from the sides); a plank goes burn_time s after the sun has rolled over it
##   pit         the hole under the bridge

enum Phase { SKY, DROP, HOP, ROLL, SINK, NIGHT, RISE, DAY }

const R := 48.0
const BITE := 42.0            ## its touch
const HOT := Color("#FFD45A")
const WOOD := Color("#B9774A")
const WOOD_DARK := Color("#7E4A33")
const DUSK := Color(0.17, 0.09, 0.32, 0.55)

@export var floor_y := 528.0
@export var sky := Vector2(453.6, 112.0)      ## Where the backdrop paints it (0.35 of the room).
@export var trigger_x := 300.0
@export var pit := Vector2(600, 792)
@export var planks: Array[Rect2] = []
@export var walls := Vector2(48, 1248)
@export var gravity := 2200.0
@export var roll_accel := 520.0
@export var roll_speed := 262.0
@export var blind_speed := 240.0
@export var hop_speed := 696.0
@export var burn_time := 0.2
@export var dawn_x := 985.0           ## Past this x (on the floor, by night) the sun comes up in front of him.
@export var night_time := 0.6

var phase := Phase.SKY
var c := Vector2.ZERO
var v := Vector2.ZERO
var f := 0
var spin := 0.0
var dark := 0.0
var burn: Array[float] = []        ## s until the plank is gone; INF = whole
var hops := 0
var _bodies: Array[StaticBody2D] = []
var _back: Node2D
var _sun: Node2D


func _build() -> void:
	def_id = &"falling_sun"
	process_physics_priority = 60
	_back = Node2D.new()           # over the painted sun and the hills, under everything else
	_back.z_index = -8
	_back.draw.connect(_draw_back)
	add_child(_back)
	_sun = Node2D.new()
	_sun.draw.connect(_draw_sun)
	add_child(_sun)
	for r in planks:
		var b := StaticBody2D.new()
		b.collision_layer = 1 << 0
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
	phase = Phase.SKY
	c = sky
	v = Vector2.ZERO
	f = 0
	spin = 0.0
	dark = 0.0
	hops = 0
	burn.clear()
	for i in planks.size():
		burn.append(INF)
		(_bodies[i].get_child(0) as CollisionShape2D).set_deferred("disabled", false)
	_show()


func _go(ph: Phase) -> void:
	phase = ph
	f = 0


func sees(p: Player) -> bool:
	return p.global_position.y > floor_y - 72.0 and p.global_position.y < floor_y + 8.0


func _held() -> bool:
	if c.x < pit.x + 6.0 or c.x > pit.y - 6.0:
		return true
	for i in planks.size():
		if burn[i] > 0.0 and c.x >= planks[i].position.x - 10.0 and c.x <= planks[i].end.x + 10.0:
			return true
	return false


func _hop(dir: float) -> void:
	hops += 1
	v = Vector2(dir * roll_speed, -hop_speed)
	_go(Phase.HOP)


func _physics_process(delta: float) -> void:
	var p := stage_player()
	if p == null:
		return
	f += 1
	var ground := floor_y - R
	match phase:
		Phase.SKY:
			if p.is_active() and p.global_position.x >= trigger_x:
				fire(p)
				_go(Phase.DROP)
				_cue("trap")
		Phase.DROP, Phase.HOP:
			v.y += gravity * delta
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
						_hop(signf(p.global_position.x - c.x) if absf(p.global_position.x - c.x) > 1.0 else -1.0)
					else:
						v.y = 0.0
						_go(Phase.ROLL)
				else:
					_go(Phase.SINK)
		Phase.ROLL:
			var d := p.global_position.x - c.x
			if p.is_active() and sees(p):
				if signf(d) != signf(v.x) and absf(d) > 30.0:      # it has to turn round: it brakes, then hops at him
					v.x = move_toward(v.x, 0.0, roll_accel * 2.0 * delta)
					if absf(v.x) < 8.0:
						_hop(signf(d))
				else:
					v.x = move_toward(v.x, signf(v.x if v.x != 0.0 else d) * roll_speed, roll_accel * delta)
			else:
				v.x = move_toward(v.x, (signf(v.x) if v.x != 0.0 else 1.0) * blind_speed, roll_accel * delta)
			c.x += v.x * delta
			_side_walls()
			for i in planks.size():
				if burn[i] == INF and c.x > planks[i].position.x and c.x < planks[i].end.x:
					burn[i] = burn_time
			if not _held():
				_go(Phase.SINK)
		Phase.SINK:
			v.y += gravity * delta
			c += v * delta
			c.x = clampf(c.x, pit.x + R, pit.y - R)
			if c.y > floor_y + 260.0:
				_go(Phase.NIGHT)
				_cue("creak")
		Phase.NIGHT:
			if f > night_time * 60.0 and p.is_active() and p.is_on_floor() and absf(p.global_position.y - floor_y) < 8.0 and p.global_position.x >= dawn_x:
				c = Vector2(clampf(p.global_position.x + 116.0, dawn_x + 115.0, walls.y - R), floor_y + R)
				v = Vector2.ZERO
				_go(Phase.RISE)
				_cue("creak")
		Phase.RISE:
			var fast := c.y < floor_y - 120.0
			v.y = move_toward(v.y, -420.0 if fast else -150.0, 900.0 * delta)
			c.y += v.y * delta
			if c.y <= sky.y:
				c.y = sky.y
				_go(Phase.DAY)
	spin += v.x * delta / R
	var night := phase == Phase.NIGHT or (phase == Phase.SINK and c.y > floor_y)
	dark = move_toward(dark, 1.0 if night else 0.0, (2.0 if night else 0.8) * delta)
	for i in burn.size():
		if burn[i] != INF and burn[i] > 0.0:
			burn[i] -= delta
			if burn[i] <= 0.0:
				(_bodies[i].get_child(0) as CollisionShape2D).set_deferred("disabled", true)
				_cue("creak")
	if phase in [Phase.DROP, Phase.HOP, Phase.ROLL, Phase.SINK, Phase.RISE]:
		touch(p)
	_show()


func _side_walls() -> void:
	if c.x < walls.x + R or c.x > walls.y - R:
		c.x = clampf(c.x, walls.x + R, walls.y - R)
		v.x = -v.x


func touch(p: Player) -> void:
	if not p.is_active():
		return
	var body := p.feet_rect()
	var near := Vector2(clampf(c.x, body.position.x, body.end.x), clampf(c.y, body.position.y, body.end.y))
	if near.distance_to(c) < BITE:
		p.die(&"sun")


func _show() -> void:
	if _sun == null:
		return
	_sun.z_index = -7 if phase in [Phase.SKY, Phase.DAY] or (phase == Phase.RISE and c.y < floor_y - 130.0) else (0 if phase in [Phase.RISE, Phase.SINK] else 3)
	_sun.visible = phase != Phase.SKY and phase != Phase.NIGHT
	_sun.queue_redraw()
	_back.queue_redraw()
	queue_redraw()


func _draw_back() -> void:
	if phase != Phase.SKY:
		_back.draw_rect(Rect2(sky - Vector2(R, R), Vector2(R, R) * 2.0), SunsetMint.SKY)
	if dark > 0.0:
		var col := DUSK
		col.a *= dark
		_back.draw_rect(Rect2(-640, -640, 2600, 2100), col)


## The sun as the backdrop paints it (SunsetMint.draw_background), its middle at `at`.
static func paint_disc(ci: Object, at: Vector2, col := SunsetMint.SUN) -> void:
	for row in range(-6, 6):
		var yc := row * 8.0 + 4.0
		var w := roundf(sqrt(maxf(0.0, R * R - yc * yc)) / 8.0) * 8.0
		if w > 0.0:
			ci.draw_rect(Rect2(at.x - w, at.y + row * 8.0, w * 2.0, 8.0), col)


func _draw_sun() -> void:
	paint_disc(_sun, c)
	if phase in [Phase.SKY, Phase.DAY]:
		return
	for i in 3:                                 # awake: three flecks that turn with it, and two eyes
		var a := spin + i * TAU / 3.0
		_sun.draw_rect(Rect2((c + Vector2.from_angle(a) * 32.0 - Vector2(6, 6)).snappedf(3.0), Vector2(12, 12)), HOT)
	var p := stage_player()
	var look := signf(p.global_position.x - c.x) * 6.0 if p else 0.0
	for x: float in [-15.0, 9.0]:
		_sun.draw_rect(Rect2((c + Vector2(x + look, -9)).snappedf(3.0), Vector2(6, 15)), SunsetMint.INK)


func _draw() -> void:
	super()
	for i in planks.size():
		if burn.size() > i and burn[i] > 0.0:
			var r := planks[i]
			var lit := burn[i] != INF
			draw_rect(r, HOT if lit else WOOD)
			draw_rect(Rect2(r.position + Vector2(0, r.size.y - 3.0), Vector2(r.size.x, 3.0)), WOOD_DARK)
			draw_rect(Rect2(r.position + Vector2(r.size.x - 3.0, 0), Vector2(3.0, r.size.y)), WOOD_DARK)


## It drops, hops and turns by where he stands (difficulty estimate).
func reads_him() -> bool:
	return true


func solid_rects() -> Array[Rect2]:
	return planks


func dynamic_reach() -> bool:
	return true
