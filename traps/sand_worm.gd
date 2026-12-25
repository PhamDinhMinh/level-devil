class_name SandWorm
extends TrapBase
## Prototype (docs/BATCH_17_20_REWORK_PROPOSAL.md §3, 046·1 "Bait"): something lives in the sand. The door he sees stands on its tongue. It is deaf to
## footsteps and hears every landing: it turns, swims there (the sand humps up over it) and bites. A landing on the boulder makes it bite the boulder: the
## real door flies out of its mouth. When he comes to that door the worm carries it off, back past him, and from then on it goes for the place he is going to be.
##   sand       the bed, solid to walk on; the worm lives in it and never leaves it
##   stone      the boulder standing in the bed (solid, drawn as terrain)
##   bait_x     where the false door stands; door = the real one (ExitDoor), away until it is spat out; door_to / door_back = where it lands / where it is carried
## Nothing shows before the worm moves: at rest the sand is flat and the door on it is a door like any other.

enum Phase { BAIT, SWALLOW, TURN, SWIM, BITE, WAIT, HOME, BANG, STUN, CARRY, AIM, REST }

const SAND := Color("#D9A441")
const SAND_DARK := Color("#B98530")
const FLESH := Color("#C2506E")
const FLESH_DARK := Color("#8E3350")
const TOOTH := Color("#FFF1C4")
const HALF := 46.0            ## half width of the open mouth (what bites)
const TALL := 96.0

@export var sand := Rect2(144, 528, 1104, 192)
@export var stone := Rect2(912, 480, 96, 48)
@export var bait_x := 720.0
@export var door: NodePath
@export var door_to := 1176.0
@export var door_back := 240.0
@export var turn_time := 0.35      ## s from the landing to the first move of the sand
@export var swim_speed := 420.0
@export var carry_speed := 330.0
@export var aim_time := 0.45       ## s the hump rushes ahead of him when it hunts
@export var look_ahead := 0.5      ## s of his run it reckons with

var phase := Phase.BAIT
var wx := 0.0                 ## the worm's middle
var tgt := 0.0
var from_x := 0.0
var f := 0                    ## frames in this phase
var up := 0.0                 ## the mouth: 0 under the sand, 1 all out
var gap := 0.0                ## 0 shut, 1 wide open
var hump := 0.0               ## height of the hump, 0..1
var bang := false             ## it is on its way to the boulder
var hunting := false          ## the last part: it goes for him, not for a noise
var spat := false
var again := false            ## he has landed once more while it was biting
var carried := false
var bites := 0
var jolt := 0.0
var _front: Node2D
var _bait: Sprite2D
var _lifted := false


func _build() -> void:
	def_id = &"sand_worm"
	process_physics_priority = 60
	z_index = 1
	for r: Rect2 in [sand, stone]:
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
	_bait = Sprite2D.new()
	_bait.texture = ExitDoor.TEX
	_bait.centered = false
	_bait.scale = Vector2(3, 3)
	add_child(_bait)
	_front = Node2D.new()          # jaws in front of Nib and of the door
	_front.z_index = 3
	_front.draw.connect(_draw_front)
	add_child(_front)
	_listen.call_deferred()


func _listen() -> void:
	var p := stage_player()
	if p:
		p.landed.connect(func() -> void: hear(p))


func _door() -> ExitDoor:
	return get_node_or_null(door) as ExitDoor


func _restore() -> void:
	wx = bait_x
	tgt = bait_x
	up = 0.0
	gap = 0.0
	hump = 0.0
	bang = false
	hunting = false
	spat = false
	again = false
	carried = false
	bites = 0
	jolt = 0.0
	_lifted = false
	_go(Phase.BAIT)
	f = 100                   # the door has always stood there; only one that comes back rises out of the sand
	var d := _door()
	if d:
		d.enabled = false
		d.visible = false
	_show()


func _go(ph: Phase) -> void:
	phase = ph
	f = 0


## He has landed. Landings while the last bite is on count too: it goes on to the newest one.
func hear(p: Player) -> void:
	if not p.is_active() or spat or phase in [Phase.SWALLOW, Phase.BANG, Phase.STUN]:
		return
	var x := p.global_position.x
	if absf(p.global_position.y - stone.position.y) < 6.0 and x > stone.position.x - 12.0 and x < stone.end.x + 12.0:
		tgt = stone.get_center().x
		bang = true
	else:
		tgt = _free(x)
		bang = false
	if phase in [Phase.BAIT, Phase.WAIT, Phase.HOME]:
		_go(Phase.TURN)
	elif phase == Phase.BITE:
		again = true


## The nearest place to x where the mouth has room: inside the bed, beside the boulder.
func _free(x: float) -> float:
	x = clampf(x, sand.position.x + HALF, sand.end.x - HALF)
	if x > stone.position.x - HALF and x < stone.end.x + HALF:
		x = stone.position.x - HALF - 2.0 if x < stone.get_center().x else stone.end.x + HALF + 2.0
	return x


func _physics_process(delta: float) -> void:
	var p := stage_player()
	if p == null:
		return
	f += 1
	jolt = move_toward(jolt, 0.0, 90.0 * delta)
	match phase:
		Phase.BAIT:
			hump = move_toward(hump, 0.0, 6.0 * delta)
			var rise := p.global_position.y > sand.position.y - 42.0
			if p.is_active() and absf(p.global_position.x - bait_x) <= 16.0 and rise:
				fire(p)
				_go(Phase.SWALLOW)
				_cue("trap")
		Phase.SWALLOW:
			up = minf(1.0, f / 6.0)
			gap = 1.0 if f < 8 else maxf(0.0, 1.0 - (f - 8) / 4.0)
			if f >= 7 and f < 12:
				_bite(p)
			if f > 26:
				up = maxf(0.0, 1.0 - (f - 26) / 8.0)
		Phase.TURN:
			if state == State.BEFORE:
				fire(p)
			if f >= int(turn_time * 60.0):
				_go(Phase.SWIM)
				_cue("creak")
		Phase.SWIM:
			hump = move_toward(hump, 1.0, 8.0 * delta)
			wx = move_toward(wx, tgt, swim_speed * delta)
			if absf(wx - tgt) < 1.0:
				_go(Phase.BANG if bang else Phase.BITE)
		Phase.BITE:
			_mouth(p, 30)
			if f > 38:
				if again:
					again = false
					_go(Phase.TURN)
					f = int(turn_time * 60.0) - 8
				else:
					_go(Phase.REST if hunting else Phase.WAIT)
		Phase.WAIT:
			hump = move_toward(hump, 0.0, 6.0 * delta)
			if f > 120:
				tgt = bait_x
				_go(Phase.HOME)
		Phase.HOME:
			hump = move_toward(hump, 1.0, 8.0 * delta)
			wx = move_toward(wx, bait_x, 260.0 * delta)
			if absf(wx - bait_x) < 1.0 and absf(p.global_position.x - bait_x) > 80.0:
				_go(Phase.BAIT)
		Phase.BANG:
			hump = move_toward(hump, 0.0, 10.0 * delta)
			if f == 1:
				_bang(p)
			if f >= 20:
				_go(Phase.STUN)
		Phase.STUN:            # its head lies beside the boulder, teeth out
			up = minf(0.75, f / 10.0) if f < 80 else maxf(0.0, 0.75 - (f - 80) / 20.0)
			gap = 0.6
			var d := _door()
			if d and d.enabled and p.is_active() and p.is_on_floor() and p.global_position.x > door_to - 118.0:
				d.enabled = false
				wx = door_to
				up = 0.0
				gap = 0.0
				carried = true
				_cue("creak")
				_go(Phase.CARRY)
		Phase.CARRY:
			hump = move_toward(hump, 1.0, 10.0 * delta)
			if f > 8:
				wx = move_toward(wx, door_back, carry_speed * delta)
			_seat_door()
			if not _lifted and p.is_active() and absf(p.global_position.x - wx) < 34.0 and p.is_on_floor():
				_lifted = true
				p.launch(-560.0)
			if absf(wx - door_back) < 1.0:
				hunting = true
				var d := _door()
				if d:
					d.position = Vector2(door_back, sand.position.y)
					d.enabled = true
				_go(Phase.REST)
		Phase.AIM:
			hump = 1.0
			var k := minf(1.0, f / (aim_time * 60.0))
			wx = lerpf(from_x, tgt, k * (2.0 - k))
			if k >= 1.0:
				_go(Phase.BITE)
		Phase.REST:
			hump = move_toward(hump, 0.0, 6.0 * delta)
			if f >= 22 and p.is_active():
				from_x = wx
				tgt = maxf(_free(p.global_position.x + p.velocity.x * look_ahead), door_back + HALF + 34.0)
				_go(Phase.AIM)
	_fly(delta)
	_show()


func _mouth(p: Player, hold: int) -> void:
	hump = 0.0
	if f == 1:
		bites += 1
		_cue("trap")
		var st := stage_node()
		if st:
			st.tremble(3.0, 0.15)
	up = minf(1.0, f / 5.0) if f < hold else maxf(0.0, 1.0 - (f - hold) / 8.0)
	gap = 1.0 if f < 7 else (maxf(0.0, 1.0 - (f - 7) / 4.0) if f < hold else 0.0)
	if f >= 2 and f <= hold:
		_bite(p)


func _bite(p: Player) -> void:
	if p.is_active() and absf(p.global_position.x - wx) <= HALF + 8.0 and p.global_position.y > sand.position.y - TALL * up:
		p.die(&"worm")


var _fly_t := -1.0
var _fly_from := Vector2.ZERO

func _bang(p: Player) -> void:
	jolt = 15.0
	spat = true
	_cue("land")
	var st := stage_node()
	if st:
		st.shake(5.0, 0.3)
	if p.is_active() and p.is_on_floor() and absf(p.global_position.x - stone.get_center().x) < stone.size.x / 2.0 + 14.0:
		p.launch(-420.0)
	wx = stone.position.x - HALF - 4.0
	_fly_t = 0.0
	_fly_from = Vector2(stone.end.x + 6.0, stone.position.y + 20.0)
	var d := _door()
	if d:
		d.visible = true


## The door on its way through the air: 0.6 s, a high arc, then it stands.
func _fly(delta: float) -> void:
	if not spat or _fly_t < 0.0:
		return
	var d := _door()
	if d == null:
		return
	_fly_t = minf(_fly_t + delta / 0.6, 1.0)
	var to := Vector2(door_to, sand.position.y)
	d.position = _fly_from.lerp(to, _fly_t) + Vector2(0, -150.0 * 4.0 * _fly_t * (1.0 - _fly_t))
	if _fly_t >= 1.0:
		_fly_t = -1.0
		d.enabled = true
		Audio.play("land")


func _seat_door() -> void:
	var d := _door()
	if d == null:
		return
	var y := sand.position.y
	var over := maxf(stone.position.x - wx, wx - stone.end.x)      # up the boulder and down again, within 40 pt of its sides
	if over < 40.0:
		y = lerpf(stone.position.y, sand.position.y, clampf(over / 40.0, 0.0, 1.0))
	d.position = Vector2(wx, y - 14.0 * hump)


func _show() -> void:
	if phase != Phase.CARRY and phase != Phase.BANG and not spat:
		var on_tongue := up > 0.0
		_bait.visible = on_tongue
		var sunk := 0.0
		if phase == Phase.TURN:
			sunk = clampf((f - (turn_time * 60.0 - 8.0)) / 8.0, 0.0, 1.0)
		elif phase == Phase.BAIT:
			sunk = clampf(1.0 - f / 8.0, 0.0, 1.0)
		if phase in [Phase.BAIT, Phase.TURN]:
			_bait.visible = absf(wx - bait_x) < 1.0
		_bait.position = Vector2(wx - 15.0, sand.position.y - 48.0 + 48.0 * sunk)
	else:
		_bait.visible = false
	queue_redraw()
	if _front:
		_front.queue_redraw()


func _draw() -> void:
	super()
	paint(self)


func paint(ci: CanvasItem) -> void:
	var r := sand
	r.size.y += 60.0
	ci.draw_rect(r, SAND)
	var n := int(r.size.x / 48.0)
	for cy in 4:
		for cx in n:
			var h := SunsetMint.hash2(cx * 7 + 3, cy * 13 + 5)
			ci.draw_rect(Rect2(r.position.x + cx * 48.0 + 4.0 + h % 40, r.position.y + cy * 48.0 + 6.0 + (h / 40) % 38, 3, 3), SAND_DARK)
	var s := Rect2(stone.position - Vector2(0, jolt), stone.size + Vector2(0, jolt))
	SunsetMint.draw_block(ci, s)


func _draw_front() -> void:
	var g := _front
	var y0 := sand.position.y
	if hump > 0.02 and up <= 0.0:
		var ry := y0
		if phase == Phase.CARRY:
			var d := _door()
			ry = d.position.y + 14.0 * hump if d else y0
		for s: Array in [[90.0, 4.0], [66.0, 9.0], [42.0, 13.0], [18.0, 16.0]]:
			var h := roundf(float(s[1]) * hump)
			g.draw_rect(Rect2(wx - float(s[0]) / 2.0, ry - h, s[0], h), SAND)
			g.draw_rect(Rect2(wx - float(s[0]) / 2.0, ry - h, s[0], 3.0), SAND_DARK)
	if up <= 0.0:
		return
	var tall := TALL * up
	var rows := int(ceil(tall / 12.0))
	for i in rows:                       # from the sand up; each jaw a leaning horn of 12 pt rows
		var y := y0 - (i + 1) * 12.0
		var h := 12.0
		var k := (i + (8 - rows)) / 8.0        # 0 at its root, 1 at the tip when it is all out
		var inner := roundf((8.0 + 34.0 * sin(minf(k * 1.5, 1.0) * PI * 0.5)) * gap / 3.0) * 3.0
		var thick := roundf(lerpf(36.0, 12.0, k) / 3.0) * 3.0
		for side: float in [-1.0, 1.0]:
			var x := wx + side * inner if side > 0.0 else wx - inner - thick
			g.draw_rect(Rect2(x, y, thick, h), FLESH)
			var outer := x + thick - 6.0 if side > 0.0 else x
			g.draw_rect(Rect2(outer, y, 6.0, h), FLESH_DARK)
			if i % 2 == 0 and not (phase == Phase.STUN and i % 4 == 0):
				var tx := x - 9.0 if side > 0.0 else x + thick
				g.draw_rect(Rect2(tx + (3.0 if side > 0.0 else 0.0), y, 6.0, 9.0), TOOTH)
				g.draw_rect(Rect2(tx + (0.0 if side > 0.0 else 6.0), y + 3.0, 3.0, 3.0), TOOTH)
			if i == rows - 3 and rows >= 5:            # an eye on each jaw
				g.draw_rect(Rect2(x + thick / 2.0 - 6.0, y, 12.0, 12.0), TOOTH)
				if phase == Phase.STUN:
					g.draw_rect(Rect2(x + thick / 2.0 - 6.0, y + 6.0, 12.0, 3.0), SunsetMint.INK)
				else:
					g.draw_rect(Rect2(x + thick / 2.0 - 3.0, y + 3.0, 6.0, 6.0), SunsetMint.INK)


func solid_rects() -> Array[Rect2]:
	return [sand, stone]


func dynamic_reach() -> bool:
	return true
