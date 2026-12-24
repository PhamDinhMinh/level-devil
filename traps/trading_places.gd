extends TrapBase
## Batch 15 (Level 045·2; reference L45 S2, docs/research/batch15_l45_measured.md: he and the door change places): in this room places are not kept,
## they are traded. The rule itself; nothing to see and harmless. Its dangers are PlacedDanger nodes (traps/placed_danger.gd). No class_name: preload it.
##   door        the ExitDoor of the stage
##   dangers     the PlacedDanger nodes that take part
##   HIS trade   Jump on the ground: he and the next thing in front of him, danger or door, change places at once. He keeps his speed and does his
##               jump there. In front is where he presses, or looks. Nothing in front: a jump as always
##   ITS trade   the door does not let him in while a danger is behind his back (on the other side of him than the door). As soon as he faces it and
##               is within `reach` of it, it changes places with the nearest danger behind him, and that stands before his feet, `reach` in front
##   So he gets in only when nothing is left behind him: the door has to be the last thing on its side
##   the LAST trade  once all dangers are out and the way is free, the door trades one more time, when he faces it within `last` of it: with the
##               farthest danger. All of them then stand between him and the door. After that a free door is free
##   dangers go towards him on their own (PlacedDanger.speed), never through another thing: they stop `gap` before it. After a trade all wait `hold` s
##   room        x from, x to: places are never outside. If a trade leaves too little room between two things, they are moved apart (_settle)
##   cool        s after a trade before the door trades

signal traded(kind: StringName)      ## &"jump" = he did it, &"door" = the door did, &"last" = the door's last one

const Danger := preload("res://traps/placed_danger.gd")
const MARK_TIME := 0.25

@export var door: NodePath
@export var dangers: Array[NodePath] = []
@export var reach := 108.0
@export var gap := 112.0
@export var last := 130.0
@export var clear_behind := 60.0     ## After a trade nothing is nearer to him than this.
@export var clear_door := 160.0      ## After its trade: at least so far behind him is the door.
@export var hold := 0.4
@export var cool := 0.2
@export var room := Vector2(72, 1224)

var his_trades := 0
var door_trades := 0
var last_done := false
var _exit: ExitDoor
var _home := Vector2.ZERO
var _all: Array[Node2D] = []
var _hold := 0.0
var _cool := 0.0
var _mark := 0.0
var _from := 0.0
var _to := 0.0
var _heard: Player


func _build() -> void:
	def_id = &"trading_places"


func _find() -> void:
	if _exit:
		return
	_exit = get_node_or_null(door) as ExitDoor
	if _exit == null:
		return
	_home = _exit.position
	for d in dangers:
		_all.append(get_node(d) as Node2D)


func _restore() -> void:
	his_trades = 0
	door_trades = 0
	last_done = false
	_hold = 0.0
	_cool = 0.0
	_mark = 0.0
	if _exit:
		_exit.position = _home
		_exit.enabled = _all.is_empty()


## The dangers that are out.
func out() -> Array[Node2D]:
	return _all.filter(func(d: Node2D) -> bool: return d.out)


## The nearest thing on side `dir` of x (null = none).
func next_to(x: float, dir: int, with_door := true) -> Node2D:
	var best: Node2D = null
	var things := out()
	if with_door:
		things.append(_exit)
	for t in things:
		var far := (t.position.x - x) * dir
		if far > 0.0 and (best == null or far < (best.position.x - x) * dir):
			best = t
	return best


## Is a danger behind his back when he looks at the door?
func door_shut(x: float) -> bool:
	return next_to(x, -1 if _exit.position.x >= x else 1, false) != null


func _physics_process(delta: float) -> void:
	if _mark > 0.0:
		_mark = maxf(0.0, _mark - delta)
		queue_redraw()
	_find()
	var p := stage_player()
	if _exit == null or p == null or not enabled:
		return
	if _heard != p:
		_heard = p
		p.jumped.connect(_on_jumped)
	if not p.is_active():
		return
	_hold = maxf(0.0, _hold - delta)
	_cool = maxf(0.0, _cool - delta)
	_new_near(p)
	if _hold <= 0.0:
		for d in out():
			_walk(d, p.global_position.x, delta)
	var x := p.global_position.x
	var side := 1 if _exit.position.x >= x else -1
	var free := not door_shut(x)
	_exit.enabled = free and (last_done or _all.is_empty())
	if _exit.enabled or _cool > 0.0 or p.facing != side or next_to(x, side) != _exit:
		return
	var other: Node2D = null
	if not free and absf(_exit.position.x - x) <= reach:
		other = next_to(x, -side, false)
	elif free and absf(_exit.position.x - x) <= last and _all.all(func(d: Node2D) -> bool: return d.out):
		last_done = true
		other = _all[0]
		for d in _all:
			if absf(d.position.x - x) > absf(other.position.x - x):
				other = d
	if other == null:
		return
	var was := _exit.position.x
	_exit.position.x = other.position.x
	other.position.x = was
	door_trades += 1
	_settle(p, {other: last} if free else {other: reach, _exit: clear_door})
	_after_trade(was, _exit.position.x, &"last" if free else &"door", p)


## A danger goes towards him and stops before the next thing on its way.
func _walk(d: Node2D, x: float, delta: float) -> void:
	var dir := 1 if x > d.position.x else -1
	var step: float = minf(d.speed * delta, absf(x - d.position.x))
	var ahead := next_to(d.position.x, dir)
	if ahead and (x - ahead.position.x) * dir > 0.0:
		step = clampf((ahead.position.x - d.position.x) * dir - gap, 0.0, step)
	d.go(dir * step)


func _on_jumped() -> void:
	var p := _heard
	if _exit == null or not enabled or not p.is_active() or not is_inside_tree():
		return
	var axis := Input.get_axis("move_left", "move_right") if p.input_enabled else 0.0
	var dir := p.facing if absf(axis) < 0.01 else (1 if axis > 0.0 else -1)
	var x := p.global_position.x
	var other := next_to(x, dir)
	if other == null:
		return
	p.global_position.x = other.position.x
	other.position.x = x
	his_trades += 1
	var new := _new_at_wall(other == _exit, dir)
	var need := {other: clear_behind}
	if new:
		need[new] = new.clear
	_settle(p, need)
	_after_trade(x, p.global_position.x, &"jump", p)


func _after_trade(a: float, b: float, kind: StringName, p: Player) -> void:
	_hold = hold
	_cool = cool
	_from = a
	_to = b
	_mark = MARK_TIME
	_exit.enabled = false        # until the next frame has looked who is where
	p._hurt_stale = 2            # what touched him at the old place does not count at the new one
	_cue("spring")
	queue_redraw()
	if state == State.BEFORE:
		fire(p)
	traded.emit(kind)


func _on_trigger(_p: Player) -> void:
	_set_state(State.AFTER)


## The first danger comes out of the ground when he comes near the door.
func _new_near(p: Player) -> void:
	for d in _all:
		if d.out or d.comes != Danger.Comes.NEAR:
			continue
		var x := p.global_position.x
		if absf(_exit.position.x - x) <= d.near:
			var dir := 1 if _exit.position.x > x else -1
			d.come(x + dir * d.ahead, p)


## Dangers that come out on the side he is thrown towards: DOOR = at his first trade with the door once all before it are out,
## FREE = the first time a trade of his leaves nothing behind him that keeps the door shut.
func _new_at_wall(with_door: bool, dir: int) -> Node2D:
	if not with_door:
		return null
	for d in _all:
		if d.out:
			continue
		if d.comes == Danger.Comes.NEAR or (d.comes == Danger.Comes.FREE and door_shut(_heard.global_position.x)):
			return null
		var x := _heard.global_position.x
		var wall: float = room.y + d.wall_in if dir > 0 else room.x - d.wall_in
		d.come(wall if d.look == Danger.Look.SAW else clampf(x + dir * d.ahead, room.x, room.y), _heard)
		return d
	return null


## Moves things apart that stand too close, keeping their order. He stays where he is unless there is no room to the wall.
func _settle(p: Player, need: Dictionary) -> void:
	var x := p.global_position.x
	var row: Array[Node2D] = out()
	row.append(_exit)
	row.append(p)
	row.sort_custom(func(a: Node2D, b: Node2D) -> bool: return a.position.x < b.position.x)
	var me := row.find(p)
	var at: Array[float] = []
	for t in row:
		at.append(t.position.x)
	at[me] = x
	var gaps: Array[float] = []
	for i in row.size() - 1:
		var g := gap
		if i == me or i + 1 == me:
			g = need.get(row[i + 1] if i == me else row[i], clampf(absf(at[i + 1] - at[i]), clear_behind, gap))
		gaps.append(g)
	for i in range(me + 1, row.size()):
		at[i] = maxf(at[i], at[i - 1] + gaps[i - 1])
	for i in range(me - 1, -1, -1):
		at[i] = minf(at[i], at[i + 1] - gaps[i])
	at[-1] = minf(at[-1], maxf(room.y, row[-1].position.x))          # the saw comes out of the wall
	for i in range(row.size() - 2, -1, -1):
		at[i] = minf(at[i], at[i + 1] - gaps[i])
	at[0] = maxf(at[0], minf(room.x, row[0].position.x))
	for i in range(1, row.size()):
		at[i] = maxf(at[i], at[i - 1] + gaps[i - 1])
	for i in row.size():
		if i == me:
			if not is_equal_approx(at[i], x):
				p.global_position.x = at[i]
		else:
			row[i].position.x = at[i]


func can_hurt() -> bool:
	return false


## The trade for a moment: a bow from place to place, so that he sees who went where.
func _draw() -> void:
	super()
	if _mark <= 0.0:
		return
	var y := _home.y - 24.0
	var pts := PackedVector2Array()
	for i in 25:
		var k := i / 24.0
		pts.append(Vector2(lerpf(_from, _to, k), y - 56.0 * sin(PI * k)))
	draw_polyline(pts, Color(SunsetMint.EDGE, _mark / MARK_TIME), 3.0)
