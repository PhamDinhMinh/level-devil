class_name TheEnd
extends TrapBase
## Level 048·5 "The End" (docs/BATCH_17_20_REWORK_BUILD.md §3): the first door ends the game: THE END. Then the light comes back and the letters come down into the
## room, one by one, each in its own way. An E falls where he walks and is a step from then on; the T drops on whoever stands; the D rolls through the room and
## leaps over the step, so the step is the shelter; the N stabs at him, the second time at where he is running to; and the H has a door under its bar: he has to
## stand still and let it come down round him. Then once more: THE END? and the question mark falls on whoever is still standing still.
##   door    the stage's ExitDoor: the first door at the start of the visit, then away until the last one
## `fooled` (he has seen THE END) is kept over deaths, Restart forgets it: the next life starts with the letters hanging there.

signal letter_down(which: String)

enum Act { DOOR, DARK, E, T, D, N, H, LAST, DARK2, MARK, OUT }

const CELL := 24.0
const TALL := 120.0
const FLOOR := 528.0
const HANG := 216.0
const GLYPHS := {
	"T": ["#####", "..#..", "..#..", "..#..", "..#.."], "H": ["#...#", "#...#", "#####", "#...#", "#...#"], "E": ["####", "#...", "###.", "#...", "####"],
	"N": ["#...#", "##..#", "#.#.#", "#..##", "#...#"], "D": ["####.", "#...#", "#...#", "#...#", "####."], "?": ["####", "...#", ".##.", "....", ".#.."]}
const PLACES := [["T", 228.0], ["H", 372.0], ["E", 516.0], ["E", 684.0], ["N", 804.0], ["D", 948.0], ["?", 1092.0]]
const T := 0
const H := 1
const E1 := 2
const E2 := 3
const N := 4
const D := 5
const MARK := 6
const PULL := 3000.0
const OVER := 26              ## frames a letter needs to come over him
const HOLD := 8               ## and hangs there
const ROLL := 250.0

@export var door: NodePath
@export var door_at := Vector2(432, 528)

var act := Act.DOOR
var f := 0
var fooled := false
var at: Array[Vector2] = []        ## top left of each letter
var there: Array[bool] = []
var vy := 0.0
var aim := 0.0
var from := Vector2.ZERO
var stabs := 0
var roll_dir := -1
var turn := 0.0
var e2_f := -1
var e2_v := 0.0
var _steps: Array[StaticBody2D] = []      ## E1, E2
var _legs: StaticBody2D
var _world: Node2D
var _big: Node2D
var _fade: ColorRect


func _build() -> void:
	def_id = &"the_end"
	process_physics_priority = 60
	for q in PLACES:
		at.append(Vector2(q[1], HANG))
		there.append(true)
	_world = Node2D.new()
	_world.z_index = 3
	_world.draw.connect(func() -> void: _paint(_world, SunsetMint.BODY, SunsetMint.EDGE))
	add_child(_world)
	var back := CanvasLayer.new()
	back.layer = 30
	add_child(back)
	_fade = ColorRect.new()
	_fade.color = Color(UiTheme.C.ui_bg, 0.0)
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.add_child(_fade)
	var front := CanvasLayer.new()
	front.layer = 31
	front.follow_viewport_enabled = true
	add_child(front)
	_big = Node2D.new()
	_big.draw.connect(func() -> void: _paint(_big, UiTheme.C.white if UiTheme.C.has("white") else Color.WHITE, Color.TRANSPARENT))
	front.add_child(_big)
	for x in [516.0, 684.0]:
		_steps.append(_solid([Rect2(x, FLOOR - 48.0, 96, 48)]))
	_legs = _solid([Rect2(-60, -TALL, 24, TALL), Rect2(36, -TALL, 24, TALL), Rect2(-36, -72, 72, 24)])


func _solid(rs: Array) -> StaticBody2D:
	var b := StaticBody2D.new()
	b.collision_mask = 0
	b.collision_layer = 0
	for r: Rect2 in rs:
		var cs := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = r.size
		cs.shape = sh
		cs.position = r.get_center()
		b.add_child(cs)
	add_child(b)
	return b


func _door() -> ExitDoor:
	return get_node_or_null(door) as ExitDoor


func _put_door(on: bool, x := 0.0) -> void:
	var d := _door()
	if d:
		d.enabled = on
		d.visible = on
		d.position = Vector2(x, FLOOR)


func _restore() -> void:
	f = 0
	vy = 0.0
	stabs = 0
	roll_dir = -1
	turn = 0.0
	e2_f = -1
	e2_v = 0.0
	for i in PLACES.size():
		at[i] = Vector2(PLACES[i][1], HANG)
		there[i] = i != MARK
	for b in _steps:
		b.collision_layer = 0
	_legs.collision_layer = 0
	if _fade:
		_fade.color.a = 0.0
		_big.visible = false
	act = Act.E if fooled else Act.DOOR
	_world.visible = fooled
	_put_door(not fooled, door_at.x)
	var d := _door()
	if d:
		d.enabled = false             # only this trap takes him in, the first time
	_redraw()


func forget_memory() -> void:
	super()
	fooled = false


func _redraw() -> void:
	_world.queue_redraw()
	_big.queue_redraw()


func _wide(i: int) -> float:
	return String(GLYPHS[PLACES[i][0]][0]).length() * CELL


func cells(i: int) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var g: Array = GLYPHS[PLACES[i][0]]
	for y in g.size():
		for x in String(g[y]).length():
			if g[y][x] == "#":
				out.append(Rect2(at[i] + Vector2(x, y) * CELL, Vector2(CELL, CELL)))
	return out


func paint_card(ci: Object) -> void:
	if _world.visible:
		_paint(ci, SunsetMint.BODY, SunsetMint.EDGE)


func _paint(ci: Object, body: Color, line: Color) -> void:
	for i in PLACES.size():
		if not there[i]:
			continue
		var mid := at[i] + Vector2(_wide(i), TALL) / 2.0
		for r in cells(i):
			if i == D and turn != 0.0:
				var q := PackedVector2Array()
				for c: Vector2 in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
					q.append(mid + (c - mid).rotated(turn))
				ci.draw_colored_polygon(q, body)
			elif r.position.y < FLOOR:
				ci.draw_rect(Rect2(r.position, Vector2(CELL, minf(CELL, FLOOR - r.position.y))), body)
				if line.a > 0.0 and r.position.y < FLOOR - 3.0 and not cells(i).has(Rect2(r.position - Vector2(0, CELL), r.size)):
					ci.draw_rect(Rect2(r.position, Vector2(CELL, 3)), line)
		if i == H and act <= Act.H and ci is CanvasItem:
			ci.draw_texture_rect(ExitDoor.TEX, Rect2(at[i] + Vector2(45, 72), Vector2(30, 48)), false)


func _physics_process(delta: float) -> void:
	var p := stage_player()
	if p == null:
		return
	f += 1
	if act == Act.DOOR:
		if p.is_active() and p.is_on_floor() and absf(p.global_position.x - door_at.x) <= ExitDoor.HALF_W:
			fire(p)
			fooled = true
			_end(p, Act.DARK, Act.E, door_at)
		return
	if act == Act.DARK or act == Act.DARK2 or not p.is_active():
		return
	match act:
		Act.E:                                # it falls where he goes
			if vy == 0.0 and (p.global_position.x > 456.0 and p.global_position.x < 640.0 or f > 150):
				vy = 1.0
				_cue("trap")
			if vy > 0.0 and _drop(E1, p, FLOOR - 48.0, delta):
				_steps[0].collision_layer = 1
				_next(Act.T)
		Act.T:
			if _stab(T, p, delta, 0.0):
				_next(Act.D)
		Act.D:
			_roll(p, delta)
		Act.N:
			if _stab(N, p, delta, 0.0 if stabs == 0 else 34.0 * 244.0 / 60.0):
				stabs += 1
				if stabs < 3:
					there[N] = true
					_next(Act.N)
				else:
					_next(Act.H)
		Act.H:
			_house(p, delta)
		Act.MARK:                             # it falls on whoever has learnt to stand still
			if f > 14 and _drop(MARK, p, FLOOR - TALL, delta):
				_next(Act.OUT)
				_put_door(true, aim)
		Act.OUT:
			_sink(MARK)
	if act > Act.E:
		_second_e(p, delta)
	_redraw()


func _next(a: Act) -> void:
	act = a
	f = 0
	vy = 0.0


## Down until its top is at `rest`; true when it is there. Whoever is under one of its cells is crushed.
func _drop(i: int, p: Player, rest: float, delta: float) -> bool:
	vy += PULL * delta
	at[i].y += vy * delta
	var body := p.feet_rect().grow(-3.0)
	for r in cells(i):
		if p.is_active() and r.position.y < FLOOR and r.intersects(body):
			p.die(&"crush")
	if at[i].y < rest:
		return false
	at[i].y = rest
	_land(PLACES[i][0])
	return true


func _land(which: String) -> void:
	_cue("land")
	var st := stage_node()
	if st:
		st.shake(4.0, 0.2)
	letter_down.emit(which)


func _sink(i: int) -> void:
	if there[i]:
		at[i].y += 5.0
		if at[i].y > FLOOR:
			there[i] = false


## Comes over him, hangs there a moment, drops, and goes into the ground. `lead`: it goes for where he will be.
func _stab(i: int, p: Player, delta: float, lead: float) -> bool:
	if f == 1:
		from = Vector2(PLACES[i][1], HANG)
		at[i] = from
	if f <= OVER:
		aim = clampf(p.global_position.x + signf(p.velocity.x) * lead, 48.0 + _wide(i) / 2.0, 1248.0 - _wide(i) / 2.0)
		at[i] = from.lerp(Vector2(aim - _wide(i) / 2.0, HANG - 24.0), smoothstep(0.0, 1.0, float(f) / OVER))
	elif f > OVER + HOLD:
		if vy >= 0.0 and at[i].y < FLOOR - TALL:
			if _drop(i, p, FLOOR - TALL, delta):
				vy = -1.0
		else:
			_sink(i)
			return not there[i]
	return false


## The D: down at the right wall, through the room and back, over the step in one leap.
func _roll(p: Player, delta: float) -> void:
	var mid := at[D] + Vector2(60, 60)
	if f == 1:
		_cue("trap")
	if f <= 30:
		var k := f / 30.0
		at[D] = Vector2(PLACES[D][1], HANG).lerp(Vector2(1128, FLOOR - TALL), k * k)
	else:
		mid.x += roll_dir * ROLL * delta
		turn += roll_dir * ROLL * delta / 60.0
		var lift := 0.0
		if mid.x > 400.0 and mid.x < 728.0:
			var k := (mid.x - 400.0) / 328.0
			lift = 4.0 * 130.0 * k * (1.0 - k)
		mid.y = FLOOR - 60.0 - lift
		at[D] = mid - Vector2(60, 60)
		if mid.x < 108.0:
			roll_dir = 1
		elif mid.x > 1188.0 and roll_dir > 0:
			there[D] = false
			_next(Act.N)
			return
	var b := p.feet_rect().grow(-3.0)
	if mid.distance_to(mid.clamp(b.position, b.end)) < 56.0:
		p.die(&"crush")


## The second E, whenever he is under it long enough.
func _second_e(p: Player, delta: float) -> void:
	if e2_f < 0:
		if absf(p.global_position.x - 732.0) < 48.0 and (act == Act.N or act == Act.H):
			e2_f = 0
		return
	e2_f += 1
	if e2_f > 6 and at[E2].y < FLOOR - 48.0:
		var keep := vy
		vy = e2_v
		if _drop(E2, p, FLOOR - 48.0, delta):
			_steps[1].collision_layer = 1
		e2_v = vy
		vy = keep


## The H comes for him too. Under its bar there is room for one, and the door.
func _house(p: Player, delta: float) -> void:
	if f == 1:
		from = at[H]
		_legs.collision_layer = 0
	if f <= OVER:
		aim = clampf(p.global_position.x, 108.0, 1188.0)
		if aim > 444.0 and aim < 684.0:                    # not on the step
			aim = 444.0 if aim < 564.0 else 684.0
		at[H] = from.lerp(Vector2(aim - 60.0, HANG - 24.0), smoothstep(0.0, 1.0, float(f) / OVER))
	elif f > OVER + HOLD and at[H].y < FLOOR - TALL:
		if _drop(H, p, FLOOR - TALL, delta):
			_legs.position = Vector2(aim, FLOOR)
			_legs.collision_layer = 1
			vy = 0.0
			f = 1000
	elif f >= 1000:
		if absf(p.global_position.x - aim) < 24.0 and p.is_on_floor():
			_legs.collision_layer = 0
			there[H] = false
			there[MARK] = true
			at[MARK] = Vector2(aim - 48.0, HANG)
			_end(p, Act.DARK2, Act.MARK, Vector2(aim, FLOOR))
		elif f > 1050:                                     # he is not in it: up again
			_legs.collision_layer = 0
			at[H].y -= 6.0
			if at[H].y <= HANG:
				_next(Act.H)


## The screen goes dark and says it. Then he stands at `where` again.
func _end(p: Player, now: Act, then: Act, where: Vector2) -> void:
	act = now
	var run := get_tree().current_scene as LevelRunner if is_inside_tree() else null
	Audio.play("door")
	p.enter_door(where, func() -> void: pass)
	if run:
		run.hud.set_controls_visible(false)
		run.hud.touch.release_all()
	var t := _tween()
	t.tween_property(_fade, "color:a", 1.0, 0.2)
	t.tween_callback(func() -> void:
		_big.visible = true
		_redraw())
	t.tween_interval(0.55)
	t.tween_callback(func() -> void:
		_big.visible = false
		_world.visible = true
		_put_door(false)
		p.reset_to(where)
		p.input_enabled = true
		if run:
			run.hud.set_controls_visible(true)
		_next(then))
	t.tween_property(_fade, "color:a", 0.0, 0.15)


func dynamic_reach() -> bool:
	return true


func reads_him() -> bool:
	return true
