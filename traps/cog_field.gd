extends TrapBase
## Batch 14 (reference L44 S3, docs/research/batch14_l44_measured.md): the field of cogs round a ship (traps/ship_ride.gd). One node moves them all,
## and the door. No class_name (that would need an import). Everything starts with his first button (fire_with = the ship) and is the same for
## the same buttons.
##   field        the ship's own field; cogs that leave it on one side come in on the other, half in and half out for a moment
##   cogs         [{"at": place, "vel": pt/s, "r": radius}]: they drift straight on
##   ears         how many small cogs hear a push: that many, the nearest to him (straight across the picture, they do not look over an edge), turn
##                towards the place where he is at that moment, at hunt_speed (or their own, if that is more); 0 = none hears. After `silence` s
##                without a push they come and look all the same, and again every `silence` s
##   big          index of the cog that grows, grow_after s after the start, in grow_time s, to big_r. From then on it follows him: it turns towards him
##                at big_turn deg/s and goes big_speed pt/s. −1 = none
## A small cog that meets the grown one breaks it: both are gone, `pieces` small ones, which hear nothing, fly off at piece_speed, `spread` deg to
## either side of the way to him;
## and the door that was inside is out.
##   door         the stage's ExitDoor (enter_airborne): not to be seen before that. It shoots door_out pt away from him, turns as it flies, and runs from him while he is nearer than
##                door_fear, at door_speed; it does not cross an edge, slides along it and can be driven into a corner; it does not look
##                over an edge either. The first door_hops times he comes within hop_near it dashes out over the nearest edge and in on the other side
##                (nobody gets in while it dashes).
## Signals: shut_sides / shut_ends when the ship has gone over a left or right / an upper or lower edge and is `shut_clear` pt away from it again, or
## shut_after s later wherever he is (each once a life: for the teeth that close it); broke, hopped.

signal shut_sides(trap: TrapBase)
signal shut_ends(trap: TrapBase)
signal broke(trap: TrapBase)
signal hopped(trap: TrapBase)

const ShipRide := preload("res://traps/ship_ride.gd")
const DOOR_MID := Vector2(0, -24)        ## Middle of the door, from its foot.
const DASH := 560.0
const DASH_IN := 120.0                   ## How far in it stops after the dash.

@export var ship: NodePath
@export var door: NodePath
@export var field := Rect2()
@export var cogs: Array[Dictionary] = []
@export var ears := 1
@export var hunt_speed := 70.0
@export var silence := 3.0
@export var big := -1
@export var big_r := 50.0
@export var grow_after := 3.0
@export var grow_time := 1.0
@export var big_speed := 48.0
@export var big_turn := 60.0
@export var pieces := 2
@export var piece_r := 18.0
@export var piece_speed := 85.0
@export var spread := 90.0
@export var door_speed := 62.0
@export var door_fear := 190.0
@export var door_out := 180.0
@export var door_hops := 1
@export var hop_near := 80.0
@export var shut_clear := 60.0
@export var shut_after := 1.5

var set_off := false
var clock := 0.0
var quiet := 0.0             ## s since his last push (or since they last came to look).
var broken := false
var items: Array[Dictionary] = []        ## {p, v, r, on, disc, twin}: the cogs, then the pieces.
var door_at := Vector2.ZERO
var door_v := Vector2.ZERO
var hops := 0
var _dash := Vector2.ZERO
var _dash_left := 0.0
var _spin := 0.0
var _shut := [false, false]
var _crossed := [-1.0, -1.0]        ## `clock` when he went over it (−1 = not yet).
var _ride: ShipRide
var _exit: ExitDoor


func _build() -> void:
	def_id = &"cog_field"
	for i in cogs.size() + pieces:
		var it := {}
		for k in ["disc", "twin"]:
			var d := SawDisc.new()
			d.name = "%s%d" % ["Cog" if k == "disc" else "Twin", i + 1]
			d.r = float(cogs[i].get("r", 18.0)) if i < cogs.size() else piece_r
			d.art.cog = true
			d.live = false
			add_child(d)
			it[k] = d
		items.append(it)
	_meet.call_deferred()


func _meet() -> void:
	_ride = get_node_or_null(ship) as ShipRide
	_exit = get_node_or_null(door) as ExitDoor
	if _ride:
		_ride.triggered.connect(func(_t: TrapBase) -> void: fire(_ride.nib))
		_ride.thrusted.connect(_on_push)
		_ride.wrapped.connect(func(_t: TrapBase, side: Vector2) -> void:
			for a in 2:
				if side[a] != 0.0 and _crossed[a] < 0.0:
					_crossed[a] = clock)
	_restore()


func _restore() -> void:
	set_off = false
	clock = 0.0
	quiet = 0.0
	broken = false
	hops = 0
	_dash_left = 0.0
	_spin = 0.0
	_shut = [false, false]
	_crossed = [-1.0, -1.0]
	for i in items.size():
		var it := items[i]
		it.on = i < cogs.size()
		it.p = cogs[i]["at"] if it.on else Vector2.ZERO
		it.v = cogs[i].get("vel", Vector2.ZERO) if it.on else Vector2.ZERO
		it.r = float(cogs[i].get("r", 18.0)) if it.on else piece_r
		(it.disc as SawDisc).art.rotation = 0.0
		(it.twin as SawDisc).art.rotation = 0.0
		_place(it)
	if _exit:
		_exit.visible = false
		_exit.enabled = true


func _on_trigger(_p: Player) -> void:
	set_off = true


func small(i: int) -> bool:
	return items[i].on and i != big


func _aim(speed: float) -> void:
	var to := _ride.middle()
	var near := range(cogs.size()).filter(small)       # the pieces are deaf
	near.sort_custom(func(a: int, b: int) -> bool: return to.distance_squared_to(items[a].p) < to.distance_squared_to(items[b].p))
	for i: int in near.slice(0, ears):
		var it := items[i]
		var way: Vector2 = to - it.p
		if way.length() > 1.0:
			it.v = way.normalized() * maxf(speed, (it.v as Vector2).length())


func _on_push(_t: TrapBase) -> void:
	quiet = 0.0
	if set_off:
		_aim(hunt_speed)


func _physics_process(delta: float) -> void:
	if not set_off or _ride == null or _ride.nib == null:
		return
	clock += delta
	var alive := _ride.nib.is_active()
	quiet += delta
	if alive and not _ride.pushing and quiet >= silence:
		quiet = 0.0
		_aim(hunt_speed)
	if big >= 0 and items[big].on:
		_lead_big(delta, alive)
	for it in items:
		if it.on:
			it.p = _inside(it.p + it.v * delta)
			for k in ["disc", "twin"]:
				(it[k] as SawDisc).art.rotation += delta * 60.0 / maxf(it.r, 12.0) * (1.0 if it.v.x >= 0.0 else -1.0)
			_place(it)
	if big >= 0 and items[big].on and grown():
		for i in items.size():
			if small(i) and (items[i].p as Vector2).distance_to(items[big].p) < items[i].r + items[big].r - 8.0:
				_break(i)
				break
	if alive:
		_watch_edges()
	if broken and _exit and alive:
		_run_door(delta)


func grown() -> bool:
	return clock >= grow_after + grow_time


func _lead_big(delta: float, alive: bool) -> void:
	var it := items[big]
	var k := clampf((clock - grow_after) / maxf(grow_time, 0.01), 0.0, 1.0)
	if k <= 0.0:
		return
	it.r = lerpf(float(cogs[big].get("r", 18.0)), big_r, k)
	if not alive:
		return
	var way: Vector2 = _ride.middle() - it.p
	var a := (it.v as Vector2).angle()
	it.v = Vector2.from_angle(rotate_toward(a, way.angle(), deg_to_rad(big_turn) * delta)) * big_speed


func _break(i: int) -> void:
	broken = true
	var at: Vector2 = items[big].p
	var to_nib := (_ride.middle() - at).normalized()
	for q: Dictionary in [items[i], items[big]]:
		q.on = false
		_place(q)
	for n in pieces:
		var it := items[cogs.size() + n]
		var a := 0.0 if pieces < 2 else lerpf(-spread, spread, float(n) / (pieces - 1))
		it.on = true
		it.r = piece_r
		it.p = at
		it.v = to_nib.rotated(deg_to_rad(a)) * piece_speed
		_place(it)
	door_at = at
	door_v = Vector2.ZERO
	_dash = -to_nib
	_dash_left = door_out
	_exit.enabled = door_out <= 0.0
	_place_door()
	_exit.visible = true
	_cue("trap")
	broke.emit(self)


## Where a place outside the field comes in again.
func _inside(p: Vector2) -> Vector2:
	return field.position + Vector2(fposmod(p.x - field.position.x, field.size.x), fposmod(p.y - field.position.y, field.size.y))


func _place(it: Dictionary) -> void:
	var d := it.disc as SawDisc
	var t := it.twin as SawDisc
	d.position = it.p
	if not is_equal_approx(d.r, it.r):
		d.set_radius(it.r)
		t.set_radius(it.r)
	if d.live != it.on:
		d.set_live(it.on)
	# half over an edge: the other half is already on the other side
	var off := Vector2.ZERO
	for a in 2:
		if it.p[a] < field.position[a] + it.r:
			off[a] = field.size[a]
		elif it.p[a] > field.end[a] - it.r:
			off[a] = -field.size[a]
	var half: bool = it.on and off != Vector2.ZERO
	if half:
		if off.x != 0.0 and off.y != 0.0:       # over a corner: the nearer edge
			var gx := minf(it.p.x - field.position.x, field.end.x - it.p.x)
			var gy := minf(it.p.y - field.position.y, field.end.y - it.p.y)
			off = Vector2(off.x, 0) if gx < gy else Vector2(0, off.y)
		t.position = it.p + off
	if t.live != half:
		t.set_live(half)


func _watch_edges() -> void:
	var m := _ride.middle()
	for a in 2:
		if _crossed[a] < 0.0 or _shut[a]:
			continue
		if clock - _crossed[a] >= shut_after or minf(m[a] - field.position[a], field.end[a] - m[a]) >= shut_clear:
			_shut[a] = true
			(shut_sides if a == 0 else shut_ends).emit(self)


func _run_door(delta: float) -> void:
	var box := field.grow_individual(-26, -30, -26, -30)
	_spin += delta * 190.0
	if _dash_left > 0.0:
		var step := minf(DASH * delta, _dash_left)
		door_at += _dash * step
		door_at = _inside(door_at) if hops > 0 else door_at.clamp(box.position, box.end)
		_dash_left -= step
		_exit.enabled = _dash_left <= 0.0      # nobody gets in on the way
		_place_door()
		return
	var way := door_at - _ride.middle()
	var dist := way.length()
	if hops < door_hops and dist < hop_near:
		_hop()
		return
	if dist < door_fear and dist > 0.1:
		var v := way / dist
		for a in 2:
			if (door_at[a] <= box.position[a] and v[a] < 0.0) or (door_at[a] >= box.end[a] and v[a] > 0.0):
				v[a] = 0.0
		door_v = v.normalized() * door_speed if v.length() > 0.15 else Vector2.ZERO
	else:
		door_v = Vector2.ZERO
	door_at = (door_at + door_v * delta).clamp(box.position, box.end)
	_place_door()


func _hop() -> void:
	hops += 1
	var gaps := [door_at.x - field.position.x, field.end.x - door_at.x, door_at.y - field.position.y, field.end.y - door_at.y]
	var n := 0
	for i in 4:
		if gaps[i] < gaps[n]:
			n = i
	_dash = [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN][n]
	_dash_left = gaps[n] + DASH_IN
	_exit.enabled = false
	_cue("door")
	hopped.emit(self)


func _place_door() -> void:
	_exit.position = door_at - DOOR_MID
	var s := _exit.sprite
	s.rotation = deg_to_rad(_spin)
	s.position = DOOR_MID + Vector2(-15, -24).rotated(s.rotation)


func dynamic_reach() -> bool:
	return true


func _draw() -> void:
	super()
	if Game.debug_overlay and _exit and broken:
		draw_arc(door_at, door_fear, 0.0, TAU, 48, UiTheme.C.gold, 1.0)


## Difficulty estimate: the cogs answer his pushes, the door his nearness.
func reads_him() -> bool:
	return ears > 0
