class_name WormFerry
extends TrapBase
## Level 046·2 "Free Ride" (docs/BATCH_17_20_REWORK_PROPOSAL.md §3): the pit is far too wide and full of teeth. A jump or a landing on the bank calls the worm of
## 046·1: its back comes up beside the bank, level with it, in time to catch whoever has leapt. It is a ferry with a will of its own:
##   he stands still on it for `still_time`: it dives (he walks on: it comes up again)
##   he walks towards its head: it goes faster; towards its tail: slower. Its head snaps at whoever goes over the front
##   he jumps and lands on it: it stops, bucks him off and goes on under him
##   `turn_gap` before the far bank it stops and goes back. Ridden fast, it throws him over its head and he lands on the bank; ridden slowly, there is
##   the moment it stands still, for a jump from its front
##   the bank he lands on (`tail`) is the other end of it: it swims back over the pit with him, and is the ferry from then on, up to the real bank
## Nothing shows before it comes: sand and teeth at the bottom, `tail` is a piece of the ground (BlockVisual).

enum Phase { ASLEEP, COME, SWIM, TURN, GONE }

const LONG := 144.0
const EDGE := 6.0            ## between its end and the near bank at the turn

@export var bed := Rect2(336, 624, 768, 96)       ## the sand at the bottom; left end = the near bank, right end = the real far bank
@export var top_y := 528.0
@export var tail := Rect2(960, 528, 144, 192)     ## the piece of the far bank that is the worm
@export var slow := 120.0
@export var fast := 340.0
@export var still_time := 0.6
@export var dive_speed := 110.0
@export var turn_gap := 100.0
@export var bucks := -700.0
@export var tail_wait := 0.1
@export var tail_speed := 260.0

var phase := Phase.ASLEEP
var wx := 0.0                 ## its middle
var way := 1
var pace := 0.0
var sunk := 0.0               ## how far its back is under top_y
var still := 0.0
var riding := false
var shaken := -1              ## frames since a landing on it that it answers
var caught := false           ## the first landing is free
var turned := 0
var thrown := 0
var bucked := 0
var on_tail := -1             ## frames since he came onto `tail`; −1 = it is still ground
var tail_awake := false
var body: AnimatableBody2D
var shape: CollisionShape2D
var tail_body: AnimatableBody2D
var _vis: BlockVisual
var _front: Node2D


func _build() -> void:
	def_id = &"worm_ferry"
	z_index = 1
	WormArt.solid(self, bed)
	body = AnimatableBody2D.new()
	body.sync_to_physics = false
	body.collision_layer = 1 << 0
	body.collision_mask = 0
	add_child(body)
	shape = WormArt.box(body, Rect2(-LONG / 2.0, 0, LONG, 90))
	tail_body = AnimatableBody2D.new()
	tail_body.sync_to_physics = false
	tail_body.collision_layer = 1 << 0
	tail_body.collision_mask = 0
	add_child(tail_body)
	WormArt.box(tail_body, tail)
	_vis = BlockVisual.new()
	_vis.rect = tail
	tail_body.add_child(_vis)
	_front = Node2D.new()
	_front.draw.connect(func() -> void: paint(_front))
	add_child(_front)
	_listen.call_deferred()


func _listen() -> void:
	var p := stage_player()
	if p:
		p.landed.connect(func() -> void: _hear(p, true))
		p.jumped.connect(func() -> void: _hear(p, false))


func _restore() -> void:
	phase = Phase.ASLEEP
	wx = bed.position.x + EDGE + LONG / 2.0
	way = 1
	pace = 0.0
	sunk = bed.position.y - top_y + 6.0
	still = 0.0
	riding = false
	shaken = -1
	caught = false
	turned = 0
	thrown = 0
	bucked = 0
	on_tail = -1
	tail_awake = false
	tail_body.position = Vector2.ZERO
	_vis.visible = true
	_place()


func _hear(p: Player, down: bool) -> void:
	if not p.is_active():
		return
	if phase == Phase.ASLEEP:
		if p.global_position.x < bed.position.x + 60.0:
			fire(p)
			phase = Phase.COME
			_cue("creak")
		return
	if down and _on_back(p) and phase == Phase.SWIM:
		if caught:
			shaken = 0
		caught = true


## His feet on its back.
func _on_back(p: Player) -> bool:
	return p.is_active() and p.is_on_floor() and absf(p.global_position.x - wx) <= LONG / 2.0 + 12.0 and absf(p.global_position.y - top_y - sunk) < 8.0


## Where its front has to stop on the far side now.
func far_end() -> float:
	return (bed.end.x if tail_awake else tail.position.x) - turn_gap


func _physics_process(delta: float) -> void:
	var p := stage_player()
	if p == null or not enabled:
		return
	riding = phase != Phase.ASLEEP and _on_back(p)
	match phase:
		Phase.COME:
			sunk = move_toward(sunk, 0.0, 300.0 * delta)
			if sunk <= 0.0:
				phase = Phase.SWIM
				pace = slow
		Phase.SWIM:
			_swim(p, delta)
		Phase.TURN:
			pace = move_toward(pace, 0.0, 1400.0 * delta)
			wx += way * pace * delta
			still += delta
			if still > 0.4:
				way = -way
				still = 0.0
				turned += 1
				pace = 0.0
				phase = Phase.SWIM
	_mind_tail(p)
	_place()


func _swim(p: Player, delta: float) -> void:
	var to := slow
	if riding:
		var rel := (p.global_position.x - wx) * way
		if absf(p.velocity.x) < 20.0:
			still += delta
		else:
			still = 0.0
			to = fast if p.velocity.x * way > 0.0 else slow * 0.5
		if rel < -30.0 and to == slow:
			to = slow * 0.5
	else:
		still = 0.0
		to = 200.0
	if shaken >= 0:                       # he has come down on it: it stops dead, then throws him up
		shaken += 1
		to = 0.0
		pace = move_toward(pace, 0.0, 2400.0 * delta)
		if shaken >= 14:
			shaken = -1
			if riding:
				bucked += 1
				_cue("spring")
				p.launch(bucks)
				caught = false
				pace = 200.0
	sunk = move_toward(sunk, 200.0 if still > still_time else 0.0, (dive_speed if still > still_time else 180.0) * delta)
	pace = move_toward(pace, to, (560.0 if to > pace else 380.0) * delta)
	wx += way * pace * delta
	var stop := far_end() - LONG / 2.0 if way > 0 else bed.position.x + EDGE + LONG / 2.0
	var brake := pace * pace / 2800.0
	if (stop - wx) * way <= brake:
		if way > 0 and riding and pace > 300.0:       # ridden at full speed: over its head he goes
			thrown += 1
			_cue("spring")
			p.launch(-520.0)
			p.push_x(430.0, 22)
			caught = false
		still = 0.0
		phase = Phase.TURN


## The far bank: he has landed on it, and it swims.
func _mind_tail(p: Player) -> void:
	if tail_awake or phase == Phase.ASLEEP:
		return
	if on_tail < 0:
		if p.is_active() and p.is_on_floor() and p.global_position.x > tail.position.x + 6.0 and p.global_position.x < tail.end.x and absf(p.global_position.y - top_y) < 4.0:
			on_tail = 0
		return
	on_tail += 1
	if on_tail < int(tail_wait * 60.0):
		return
	tail_awake = true
	_cue("trap")
	var st := stage_node()
	if st:
		st.tremble(4.0, 0.25)
	_vis.visible = false
	wx = tail.get_center().x
	sunk = 0.0
	way = -1
	pace = tail_speed
	shaken = -1
	caught = false
	still = 0.0
	phase = Phase.SWIM


func _place() -> void:
	body.position = Vector2(wx, top_y + sunk)
	shape.disabled = phase == Phase.ASLEEP
	tail_body.collision_layer = 0 if tail_awake else 1 << 0
	queue_redraw()
	if _front:
		_front.queue_redraw()


func _draw() -> void:
	super()
	WormArt.sand(self, bed)


func paint(ci) -> void:
	if phase == Phase.ASLEEP or sunk > bed.position.y - top_y:
		return
	var y := top_y + sunk
	WormArt.body(ci, Rect2(wx - LONG / 2.0, y, LONG, bed.position.y - y), way, still > still_time and phase == Phase.SWIM)
	if tail_awake:                       # a crust of the ground still on its back
		SunsetMint.draw_top(ci, wx - LONG / 2.0, wx + LONG / 2.0, y)
	WormArt.hump(ci, wx - LONG / 2.0, bed.position.y, 0.6)
	WormArt.hump(ci, wx + LONG / 2.0, bed.position.y, 0.6)


## Everything it paints, in one go (the cards: tools/levels/stage_snapshot.gd).
func card_paint(ci) -> void:
	WormArt.sand(ci, bed)
	paint(ci)


func solid_rects() -> Array[Rect2]:
	return [bed, tail]


## It answers how he goes, stands and lands on it (the difficulty estimate).
func reads_him() -> bool:
	return true


func dynamic_reach() -> bool:
	return true
