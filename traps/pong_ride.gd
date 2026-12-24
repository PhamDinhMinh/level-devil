extends TrapBase
## Batch 14 (reference L44 S1, docs/research/batch14_l44_measured.md R44-1-…): Nib is the ball of a two-paddle game (Player.ride). He hangs in the
## middle of the field until Left or Right is pressed; from then on he flies in straight lines, floor and ceiling throw him back, and so do the
## two paddles (pong_paddle), from their fronts only. Left and Right move BOTH paddles, against each other: the button's own side goes down.
## Jump does nothing.
##   paddle_l / paddle_r   the two paddles
##   saw                   pong_saw ("" = none); from hit `saw_from` on it goes to the height at which he last came through the middle
##   door                  pong_door; it is hung on the paddle of hit `door_hit`, on the spot where he touched it
##   field                 what is open to him (floor, ceiling; the side walls are the stage's own teeth)
##   speeds                his speed across after 0, 1, 2 … hits (the last one stays)
##   serve_slope           down per pt across of the serve (negative = up); it goes to the side of the button
##   turn, fine            the spot on the paddle decides his way: its upper third sends him up at `turn` (down per pt across), its lower third
##                         down, its middle third straight on; ± fine from one end of a third to the other
##   sinks                 the paddles go this far into ceiling and floor, so that two thirds of theirs can be brought to every height
##   shrink_at             on the way to the second hit, this far from the paddle, both paddles lose a quarter of their length
## Everything is stepped from ride_step (saw and door by their step), in one order: paddles, Nib, then what answers him. No random numbers.

signal hit(count: int, side: int)

const BODY := Vector2(12, 18)       ## Half of him (P-S2 collider 24 × 36).
const EDGE := 12.0                  ## He is still thrown back this far beyond the end of a paddle.
const AWAY := 150.0                 ## What answers a hit or a passage waits until he is this far off.
const REACT := 0.25                 ## s: the door only moves to a place that a player this slow can still bring to him.

@export var paddle_l: NodePath
@export var paddle_r: NodePath
@export var saw: NodePath
@export var door: NodePath
@export var field := Rect2(48, 72, 1200, 504)
@export var speeds: Array[float] = [220.0, 240.0, 260.0, 280.0, 300.0, 320.0]
@export var serve_slope := -1.2
@export var turn := 0.75
@export var fine := 0.15
@export var sinks := 48.0
@export var paddle_speed := 200.0
@export var shrink_at := 230.0
@export var saw_from := 2
@export var door_hit := 4

var started := false
var at := Vector2.ZERO              ## His middle.
var way := 1                        ## −1 / +1 across.
var slope := 0.0
var hits := 0
var shift := 0.0                    ## The right paddle is this far below the middle, the left one as far above it.
var _due_bite := []                 ## [paddle, cell, x of the hit]
var _due_saw := NAN                 ## Height of the last passage, not answered yet.
var _pl: Node2D
var _pr: Node2D
var _saw: Node2D
var _door: Node2D


func _build() -> void:
	def_id = &"pong_ride"
	_pl = _node(paddle_l)
	_pr = _node(paddle_r)
	_saw = _node(saw)
	_door = _node(door)
	_attach.call_deferred()


func _node(p: NodePath) -> Node2D:
	return get_node_or_null(p) as Node2D if not p.is_empty() else null


func _attach() -> void:
	var p := stage_player()
	if p and enabled and _pl and _pr:
		p.ride = self
		p.velocity = Vector2.ZERO
		p.global_position = stage_node().to_global(stage_node().start_point())      # a frame of falling may already lie behind him
		ride_reset(p)


func _restore() -> void:
	started = false
	at = field.get_center()
	way = 1
	slope = 0.0
	hits = 0
	shift = 0.0
	_due_bite = []
	_due_saw = NAN


func ride_reset(nib: Player) -> void:
	nib.sprite.rotation = 0.0


func speed() -> float:
	return speeds[mini(hits, speeds.size() - 1)]


func paddle(side: int) -> Node2D:
	return _pr if side > 0 else _pl


func slope_from(pad: Node2D, off: float) -> float:
	var c: int = pad.cell_at(off)
	return (c - 1) * turn + clampf((off - pad.offset_of(c)) / 24.0, -1.0, 1.0) * fine


## How far the middle of a paddle may be from the middle of the field.
func reach() -> float:
	return (field.size.y - _pr.length) / 2.0 + sinks


## Where his middle is when he touches the front of the paddle on that side.
func front(side: int) -> float:
	return paddle(side).face() - side * BODY.x


func ride_step(nib: Player, delta: float) -> void:
	if not nib.input_enabled:
		return
	var dir := int(Input.is_action_pressed("move_right")) - int(Input.is_action_pressed("move_left"))
	if not started:
		if dir == 0:
			return
		started = true
		way = dir
		slope = serve_slope
		fire(nib)
	_move_paddles(dir, delta)
	_fly(nib, delta)
	if nib.is_active():
		_answer(delta)


func _move_paddles(dir: int, delta: float) -> void:
	_pl.grow_step(delta)
	_pr.grow_step(delta)
	shift = clampf(shift + dir * paddle_speed * delta, -reach(), reach())
	_pl.move_to(field.get_center().y - shift)
	_pr.move_to(field.get_center().y + shift)


func _fly(nib: Player, delta: float) -> void:
	var was := at
	at.x += way * speed() * delta
	at.y += slope * speed() * delta
	var top := field.position.y + BODY.y
	var low := field.end.y - BODY.y
	if at.y < top or at.y > low:
		at.y = 2.0 * (top if at.y < top else low) - at.y
		slope = -slope
		_cue("land")
	var pad := paddle(way)
	var f := front(way)
	var off: float = at.y - pad.middle
	var end: float = pad.length / 2.0 + EDGE
	if _door and _door.on == pad and (was.x - _door.mouth()) * way < 0.0 and (at.x - _door.mouth()) * way >= 0.0 and absf(off) <= end and pad.cell_at(off) == _door.cell:
		at.y = _door.height()
		_place(nib)
		_door.enter(nib)
		return
	if (was.x - f) * way < 0.0 and (at.x - f) * way >= 0.0 and absf(off) <= end:
		if pad.bitten == pad.cell_at(off):
			_place(nib)
			nib.die(&"hazard")
			return
		at.x = 2.0 * f - at.x
		slope = slope_from(pad, off)
		hits += 1
		_due_bite = [pad, pad.cell_at(off), at.x]
		way = -way
		_cue("spring")
		hit.emit(hits, -way)
	elif (at.x - f) * way > 0.0 and absf(off) < pad.length / 2.0 + BODY.y and (at.x - f) * way < 48.0 + 2.0 * BODY.x:
		# behind the front, over or under the paddle: its end throws him up or down (R44-1-5), and it cannot be moved into him
		var s := 1.0 if off > 0.0 else -1.0
		at.y = clampf(pad.middle + s * (pad.length / 2.0 + BODY.y), top, low)
		slope = s * absf(slope)
	_middle(was.x)
	_place(nib)


func _middle(from: float) -> void:
	var mid := field.get_center().x
	if (from - mid) * way >= 0.0 or (at.x - mid) * way < 0.0:
		return
	if hits >= saw_from:
		_due_saw = at.y
	if _door and _door.on == paddle(way) and not _door.moved:
		var there := arrival()
		var pad := paddle(way)
		var to := 2 if there <= pad.middle else 0
		var need: float = there - pad.offset_of(to)            # where the paddle's middle has to be then
		var time := absf(front(way) - at.x) / speed() - REACT
		if absf(need - field.get_center().y) <= reach() and absf(need - pad.middle) <= paddle_speed * time:
			_door.slip(to)


## The height at which he comes to the paddle he flies to.
func arrival() -> float:
	return height_at(front(way))


func height_at(x: float) -> float:
	var top := field.position.y + BODY.y
	var span := field.size.y - 2.0 * BODY.y
	var y := fposmod(at.y - top + slope * absf(x - at.x), 2.0 * span)
	return top + (y if y <= span else 2.0 * span - y)


## What answers him: teeth where he touched a paddle, the saw where he came through, the door, the shorter paddles.
func _answer(delta: float) -> void:
	if not _due_bite.is_empty() and absf(at.x - float(_due_bite[2])) >= AWAY:
		if hits == door_hit and _door:
			_due_bite[0].bite(-1)
			_door.hang(_due_bite[0], _due_bite[1])
		else:
			_due_bite[0].bite(_due_bite[1])
		_due_bite = []
	if not is_nan(_due_saw) and (at.x - field.get_center().x) * way >= AWAY:
		if _saw:
			_saw.go(_due_saw)
		_due_saw = NAN
	if hits == 1 and (front(way) - at.x) * way <= shrink_at:
		_pl.shorten()
		_pr.shorten()
	if _saw:
		_saw.step(delta)
	if _door:
		_door.step(delta)


func _place(nib: Player) -> void:
	nib.global_position = to_global(at + Vector2(0, BODY.y))
	nib.velocity = Vector2(way, slope) * speed()
	nib.facing = way
	nib.sprite.flip_h = way < 0
	nib.sprite.play("jump" if slope < 0.0 else "fall")


## For the bot (`meet`): the button (−1, 0, 1) that brings the paddle he flies to to where he meets it `off` pt under its middle.
func meet_dir(off: float) -> int:
	if not started:
		return 0
	var pad := paddle(way)
	var far: float = arrival() - off - pad.middle
	return 0 if absf(far) <= 2.0 else signi(int(signf(far))) * way


func dynamic_reach() -> bool:
	return true


func can_hurt() -> bool:
	return false


func _draw() -> void:
	super()
	if Game.debug_overlay:
		draw_rect(field, UiTheme.C.gold, false, 1.0)
