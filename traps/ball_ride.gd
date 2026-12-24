extends TrapBase
## Batch 14 (reference L44 S5): Nib is the ball of a game with one paddle below and things to hit above (Player.ride). He waits in the middle
## of his start until Left or Right is pressed and flies off upwards, to the side of that button; walls, ceiling and every solid piece throw
## him back, from any side. The spot where he meets the paddle decides his way.
##   paddle       a pong_paddle with lies = true; Left / Right move it, at paddle_speed
##   field        what is open to him; its bottom is only the line under which nothing holds him (teeth or kill_y do the rest)
##   blocks       what he is thrown back from: nodes with ball_rect() -> Rect2 (stage coords; no area = not there now) and, if they like,
##                ball_hit(nib: Player, normal: Vector2), called at every hit (break, turn into teeth, kill him …);
##                a node with ball_parts() -> Array stands for all of these (brick_row)
##   speeds       his speed along his way after 0, 1, 2 … hits on the paddle (the last one stays)
##   serve_angle  degrees off straight up at the start
##   max_angle    degrees off straight up when he meets the very end of the paddle; straight up from its middle
## Stepped in one order: paddle, across, up or down. No random numbers.

signal hit(count: int, off: float)

const BODY := Vector2(12, 18)
const EDGE := 10.0                  ## He is still thrown back this far beyond the end of the paddle.
const CORNER := 4.0                 ## Going across he only meets a block that he overlaps by more than this up and down (blocks may move).
const LOOK_AHEAD := 900             ## Frames arrival() looks ahead.

@export var paddle: NodePath
@export var field := Rect2(48, 72, 1200, 648)
@export var blocks: Array[NodePath] = []
@export var speeds: Array[float] = [300.0]
@export var serve_angle := 30.0
@export var max_angle := 60.0
@export var paddle_speed := 360.0

var started := false
var at := Vector2.ZERO              ## His middle.
var dir := Vector2.ZERO             ## The way he flies, length 1.
var way := 1                        ## −1 / +1 across (0 = straight up or down).
var hits := 0
var _pad: Node2D
var _blocks: Array[Node] = []


func _build() -> void:
	def_id = &"ball_ride"
	_pad = get_node_or_null(paddle) as Node2D if not paddle.is_empty() else null
	for b in blocks:
		var n := get_node(b)
		_blocks.append_array(n.ball_parts() if n.has_method(&"ball_parts") else [n])
	_attach.call_deferred()


func _attach() -> void:
	var p := stage_player()
	if p and enabled and _pad:
		p.ride = self
		p.velocity = Vector2.ZERO
		p.global_position = stage_node().to_global(stage_node().start_point())      # a frame of falling may already lie behind him
		ride_reset(p)


func _restore() -> void:
	started = false
	hits = 0
	dir = Vector2.ZERO
	way = 1


func ride_reset(nib: Player) -> void:
	nib.sprite.rotation = 0.0


func speed() -> float:
	return speeds[mini(hits, speeds.size() - 1)]


func ride_step(nib: Player, delta: float) -> void:
	if not nib.input_enabled:
		return
	var b := int(Input.is_action_pressed("move_right")) - int(Input.is_action_pressed("move_left"))
	if not started:
		if b == 0:
			return
		started = true
		at = to_local(nib.global_position) - Vector2(0, BODY.y)
		dir = Vector2.UP.rotated(deg_to_rad(serve_angle) * b)
		fire(nib)
	_pad.grow_step(delta)
	var half: float = _pad.length / 2.0
	_pad.move_to(clampf(_pad.middle + b * paddle_speed * delta, field.position.x + half, field.end.x - half))
	var now := step(at, dir, speed() * delta)
	at = now.at
	dir = now.dir
	for h: Array in now.met:
		if h[0].has_method(&"ball_hit"):
			h[0].ball_hit(nib, h[1])
	if now.wall or not now.met.is_empty():
		_cue("land")
	var off: float = at.x - _pad.middle
	var line := front()
	if nib.is_active() and dir.y > 0.0 and at.y >= line and at.y - dir.y * speed() * delta < line and absf(off) <= half + EDGE:
		at.y = line
		_place(nib)
		if _pad.bitten >= 0 and _pad.bitten == _pad.cell_at(off):
			nib.die(&"hazard")
			return
		dir = Vector2.UP.rotated(deg_to_rad(max_angle) * clampf(off / half, -1.0, 1.0))
		hits += 1
		_cue("spring")
		hit.emit(hits, off)
	if nib.is_active():
		_place(nib)


## Where his middle is when he touches the top of the paddle.
func front() -> float:
	return _pad.face() - BODY.y


## One move of `far` pt from `p` along `d`: first across, then up or down. {at, dir, wall, met: [[block, normal], …]}
func step(p: Vector2, d: Vector2, far: float) -> Dictionary:
	var met := []
	var wall := false
	for axis in 2:
		p[axis] += d[axis] * far
		var lo: float = field.position[axis] + BODY[axis]
		var hi: float = field.end[axis] - BODY[axis] if axis == 0 else INF
		if p[axis] < lo or p[axis] > hi:
			p[axis] = 2.0 * (lo if p[axis] < lo else hi) - p[axis]
			d[axis] = -d[axis]
			wall = true
		var body := Rect2(p - BODY, BODY * 2.0).grow_individual(0, -CORNER if axis == 0 else 0.0, 0, -CORNER if axis == 0 else 0.0)
		var turned := false
		for b in _blocks:
			var r: Rect2 = b.ball_rect() if is_instance_valid(b) else Rect2()
			if not r.has_area() or not r.intersects(body):
				continue
			var n := Vector2.ZERO
			n[axis] = -signf(d[axis]) if not turned else signf(d[axis])
			if n == Vector2.ZERO:
				continue
			met.append([b, n])
			if not turned:
				p[axis] = r.position[axis] - BODY[axis] if d[axis] > 0.0 else r.end[axis] + BODY[axis]
				d[axis] = -d[axis]
				turned = true
	return {"at": p, "dir": d, "wall": wall, "met": met}


## The x at which he comes to the height of the paddle if nothing in the field changes on his way (NAN = not within LOOK_AHEAD frames).
func arrival() -> float:
	return landing().x


## The same with the time it takes him: (x, seconds).
func landing() -> Vector2:
	var p := at
	var d := dir
	for i in LOOK_AHEAD:
		var now := step(p, d, speed() / 60.0)
		p = now.at
		d = now.dir
		if d.y > 0.0 and p.y >= front():
			return Vector2(p.x, (i + 1) / 60.0)
	return Vector2(NAN, NAN)


func paddle_node() -> Node2D:
	return _pad


func _place(nib: Player) -> void:
	way = signi(int(signf(dir.x)))
	nib.global_position = to_global(at + Vector2(0, BODY.y))
	nib.velocity = dir * speed()
	if way != 0:
		nib.facing = way
		nib.sprite.flip_h = way < 0
	nib.sprite.play("jump" if dir.y < 0.0 else "fall")


## For the bot (`meet`): the button (−1, 0, 1) that brings the paddle to where he meets it `off` pt to the right of its middle.
func meet_dir(off: float) -> int:
	var x := arrival() if started else NAN
	if is_nan(x):
		return 0
	var far: float = x - off - _pad.middle
	return 0 if absf(far) <= paddle_speed / 60.0 / 2.0 + 0.5 else signi(int(signf(far)))


func dynamic_reach() -> bool:
	return true


func can_hurt() -> bool:
	return false


func _draw() -> void:
	super()
	if Game.debug_overlay:
		draw_rect(field, UiTheme.C.gold, false, 1.0)
