class_name WormFloor
extends TrapBase
## Level 046·5 "The Floor Wakes" (docs/BATCH_17_20_REWORK_PROPOSAL.md §3): no sand anywhere, plain stone; and the whole floor is its back. `count` blocks of the ground,
## each a piece of the worm once it is awake, and each follows what the four stages before have taught:
##   one of them is a mouth: it opens when he comes near, shuts again after `mouth_open` s and stays shut for `mouth_shut` s
##   the one he stands still on for `still_time` rises, up to the teeth of the ceiling
##   the one he lands on dives `dive_wait` later; whoever stays on it goes under
##   past `tilt_x` it tilts: the last three are stairs to the door on its head
##   he is on the head: it throws him off, turns round and comes up at the other end, door and all, `head_up` high: only a block that lifts him gets him there
## At rest every block is ground (BlockVisual): nothing shows before he has come near the mouth.

enum Act { ASLEEP, AWAKE, TILT, AWAY, HOME }

class Seg:
	var x := 0.0
	var h := 0.0             ## how far it stands over the floor
	var base := 0.0
	var dive := -1           ## frames since he landed on it
	var puff := -1           ## frames of the wave that runs through it
	var body: AnimatableBody2D
	var vis: BlockVisual

const WIDE := 144.0
const DEEP := 640.0

@export var left := 96.0
@export var top := 528.0
@export var count := 8
@export var door: NodePath
@export var mouth_first := 3
@export var mouth_back := 4
@export var near_by := 100.0
@export var mouth_open := 0.8
@export var mouth_shut := 0.95
@export var still_time := 0.6
@export var rise_speed := 130.0
@export var rise_to := 440.0
@export var dive_wait := 0.55
@export var dive_speed := 260.0
@export var tilt_x := 700.0
@export var head_up := 144.0

var act := Act.ASLEEP
var f := 0
var segs: Array[Seg] = []
var mouth := 3
var mouth_f := -1            ## frames since it opened; −1 = shut and ready
var still := 0.0
var lifts := 0
var dives := 0


func _build() -> void:
	def_id = &"worm_floor"
	z_index = 1
	for i in count:
		var s := Seg.new()
		s.x = left + i * WIDE
		s.body = AnimatableBody2D.new()
		s.body.sync_to_physics = false
		s.body.collision_layer = 1 << 0
		s.body.collision_mask = 0
		add_child(s.body)
		WormArt.box(s.body, Rect2(s.x, top, WIDE, DEEP))
		s.vis = BlockVisual.new()
		s.vis.rect = Rect2(s.x, top, WIDE, 720.0 - top)
		s.body.add_child(s.vis)
		segs.append(s)
	_listen.call_deferred()


func _listen() -> void:
	var p := stage_player()
	if p:
		p.landed.connect(func() -> void: hear(p))


func _door() -> ExitDoor:
	return get_node_or_null(door) as ExitDoor


func _go(a: Act) -> void:
	act = a
	f = 0


func _restore() -> void:
	_go(Act.ASLEEP)
	mouth = mouth_first
	mouth_f = -1
	still = 0.0
	lifts = 0
	dives = 0
	for s in segs:
		s.h = 0.0
		s.base = 0.0
		s.dive = -1
		s.puff = -1
	_place()


## The block under his feet (−1 = none).
func under(p: Player) -> int:
	if not p.is_active() or not p.is_on_floor():
		return -1
	var i := int(floorf((p.global_position.x - left) / WIDE))
	for k: int in [i, i - 1, i + 1]:
		if k >= 0 and k < count and absf(p.global_position.y - top + segs[k].h) < 8.0 and p.global_position.x > segs[k].x - 12.0 and p.global_position.x < segs[k].x + WIDE + 12.0:
			return k
	return -1


func hear(p: Player) -> void:
	if act == Act.ASLEEP or act == Act.AWAY:
		return
	var i := under(p)
	if i >= 0 and segs[i].dive < 0:
		segs[i].dive = 0
		dives += 1


func _physics_process(delta: float) -> void:
	var p := stage_player()
	if p == null or not enabled:
		return
	f += 1
	var on := under(p)
	still = still + delta if on >= 0 and absf(p.velocity.x) < 20.0 else 0.0
	_mouth(p, on)
	match act:
		Act.AWAKE:
			if on >= 0 and p.global_position.x > tilt_x:
				_cue("creak")
				_go(Act.TILT)
				for k in 3:
					segs[count - 3 + k].base = 48.0 * (k + 1)
		Act.TILT:
			if on == count - 1 and p.global_position.x > segs[on].x + 14.0:
				_go(Act.AWAY)
				_cue("trap")
				p.launch(-520.0)
				for s in segs:
					s.base = 0.0
					s.dive = -1
				var st := stage_node()
				if st:
					st.shake(5.0, 0.4)
				var d := _door()
				if d:
					d.enabled = false
		Act.AWAY:
			var k := count - 1 - f / 6
			if f % 6 == 0 and k >= 0 and k != on:
				segs[k].puff = 0
			if f == 6 * count:
				_go(Act.HOME)
				mouth = mouth_back
				mouth_f = -1
				segs[0].base = head_up
				segs[0].h = -200.0
				_cue("creak")
				var d := _door()
				if d:
					d.enabled = true
	for i in count:
		_move(i, on, p, delta)
	_place()


func _move(i: int, on: int, p: Player, delta: float) -> void:
	var s := segs[i]
	if act == Act.AWAY and i == count - 1 and f <= 24:          # the head goes under with the door, and the tail comes up in its place
		s.h = move_toward(s.h, -200.0 if f < 15 else 0.0, 1500.0 * delta)
		return
	if s.puff >= 0:
		s.puff += 1
		s.h = 30.0 * sin(PI * s.puff / 14.0)
		if s.puff >= 14:
			s.puff = -1
			s.h = 0.0
		return
	if i == mouth and mouth_f >= 0:
		s.dive = -1
		s.h = move_toward(s.h, -210.0 if mouth_f < int(mouth_open * 60.0) else s.base, 1300.0 * delta)
		if p.is_active() and p.global_position.x > s.x - 4.0 and p.global_position.x < s.x + WIDE + 4.0 and p.global_position.y > top + 60.0:
			p.die(&"worm")
		return
	if s.dive >= 0:
		s.dive += 1
		var w := int(dive_wait * 60.0)
		if s.dive > w:
			s.h = move_toward(s.h, -210.0 if s.dive < w + 75 else s.base, dive_speed * delta)
			if on == i and s.h < s.base - 90.0 and s.dive < w + 75:
				p.die(&"worm")
			if s.dive >= w + 75 and is_equal_approx(s.h, s.base):
				s.dive = -1
		return
	if act != Act.ASLEEP and on == i and still > still_time:
		if s.h <= s.base + 1.0:
			lifts += 1
		s.h = move_toward(s.h, rise_to, rise_speed * delta)
		return
	s.h = move_toward(s.h, s.base, 260.0 * delta)


func _mouth(p: Player, on: int) -> void:
	var m := segs[mouth]
	if mouth_f >= 0:
		mouth_f += 1
		if mouth_f == int(mouth_open * 60.0) + 8:
			_cue("land")
		if mouth_f > int((mouth_open + mouth_shut) * 60.0):
			mouth_f = -1
		return
	if act == Act.AWAY or on < 0 or not p.is_active():
		return
	if on != mouth and p.global_position.x > m.x - near_by and p.global_position.x < m.x + WIDE + near_by and absf(p.global_position.y - top) < 60.0:
		if act == Act.ASLEEP:
			fire(p)
			_go(Act.AWAKE)
		mouth_f = 0
		_cue("trap")


func _place() -> void:
	var awake := act != Act.ASLEEP
	for s in segs:
		s.body.position = Vector2(0, -s.h)
		s.vis.visible = not awake
	var d := _door()
	if d:
		var i := 0 if act == Act.HOME else count - 1
		d.position = Vector2(segs[i].x + WIDE / 2.0, top - segs[i].h)
	queue_redraw()


func _draw() -> void:
	super()
	paint(self)


func paint(ci) -> void:
	if act == Act.ASLEEP:
		return
	for i in count:
		var s := segs[i]
		var y := top - s.h
		if i == mouth and mouth_f >= 0:
			ci.draw_rect(Rect2(s.x, top + 6.0, WIDE, 760.0 - top), WormSwallow.INSIDE)
			for k in 4:
				WormArt.tooth(ci, s.x, top + 12.0 + k * 30.0, 1.0)
				WormArt.tooth(ci, s.x + WIDE, top + 12.0 + k * 30.0, -1.0)
		if y > 760.0:
			continue
		if y < 712.0:
			WormArt.body(ci, Rect2(s.x, y + 36.0, WIDE, 760.0 - y))
		SunsetMint.draw_block(ci, Rect2(s.x, y, WIDE, 48.0))
	var head := segs[0] if act == Act.HOME else segs[count - 1]
	if act != Act.AWAY:
		for x: float in [36.0, 108.0]:
			WormArt.eye(ci, head.x + x, top - head.h + 66.0, -1 if act != Act.HOME else 1)


## Everything it paints, in one go (the cards: tools/levels/stage_snapshot.gd).
func card_paint(ci) -> void:
	paint(ci)


func solid_rects() -> Array[Rect2]:
	return [Rect2(left, top, WIDE * count, 720.0 - top)]


func reads_him() -> bool:
	return true


func dynamic_reach() -> bool:
	return true
