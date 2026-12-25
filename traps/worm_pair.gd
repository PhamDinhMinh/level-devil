class_name WormPair
extends TrapBase
## Level 046·3 "Two Mouths" (docs/BATCH_17_20_REWORK_PROPOSAL.md §3): two worms of 046·1 in one bed, one lair at each end. Both hear every landing.
##   the first one there bites the place; the second, still on its way, goes for the place he is running to
##   called to a place about half-way between them they arrive together and ram each other: two heads lie still for `stun_time`, 48 high, a step to the ledge
##   the head he comes down on wakes `tread_time` later; a waking head bites
##   every third time one of them hangs back, lets the other bite, and strikes then
##   the door on the ledge stands on the second one's lair: while it is at home, the door is its bait. A hop on the stone of the ledge makes it come up under the
##   stone and knock itself out: the door is a door for as long as it lies there
## Nothing shows before they move: the sand is flat and the door is a door.

enum Phase { LAIR, TURN, SWIM, HOLD, BITE, BACK, STUN, SWALLOW }

const HALF := 46.0
const REACH := 54.0          ## half width of what a bite kills
const HEAD := Vector2(72, 48)

class Worm:
	var x := 0.0
	var lair := 0.0
	var phase := Phase.LAIR
	var f := 0
	var tgt := 0.0
	var up := 0.0
	var gap := 0.0
	var hump := 0.0
	var wake := 0            ## STUN: frames until it wakes
	var bumped := false      ## it lies under the ledge, not beside the other one

	func go(p: int) -> void:
		phase = p
		f = 0

@export var sand := Rect2(144, 528, 960, 192)
@export var perch := Rect2(1104, 432, 144, 288)      ## the sand the door stands on, the second one's lair under it
@export var ledge := Rect2(960, 432, 144, 48)        ## stone (terrain of the stage)
@export var lairs := Vector2(560, 1200)
@export var door: NodePath
@export var turn_time := 0.35
@export var swim_speed := 420.0
@export var ram_slack := 150.0       ## they ram each other when the later one is this near
@export var stun_time := 2.2
@export var tread_time := 0.6
@export var bump_time := 1.6
@export var look_ahead := 0.45

var a := Worm.new()
var b := Worm.new()
var rams := 0
var bumps := 0
var held := 0
var _heads: Array[CollisionShape2D] = []
var _from_ledge := false          ## his last jump began on the ledge
var _front: Node2D


func _build() -> void:
	def_id = &"worm_pair"
	process_physics_priority = 60
	z_index = 1
	WormArt.solid(self, sand)
	WormArt.solid(self, perch)
	for i in 2:
		var body := WormArt.solid(self, Rect2(-HEAD.x / 2.0, -HEAD.y, HEAD.x, HEAD.y))
		_heads.append(body.get_child(0) as CollisionShape2D)
	_front = Node2D.new()
	_front.z_index = 3
	_front.draw.connect(func() -> void: paint_front(_front))
	add_child(_front)
	_listen.call_deferred()


func _listen() -> void:
	var p := stage_player()
	if p:
		p.landed.connect(func() -> void: hear(p))
		p.jumped.connect(func() -> void: _from_ledge = _on_ledge(p))


func _door() -> ExitDoor:
	return get_node_or_null(door) as ExitDoor


func _on_ledge(p: Player) -> bool:
	return absf(p.global_position.y - ledge.position.y) < 6.0 and p.global_position.x < ledge.end.x


func _restore() -> void:
	for w: Worm in [a, b]:
		w.lair = lairs.x if w == a else lairs.y
		w.x = w.lair
		w.up = 0.0
		w.gap = 0.0
		w.hump = 0.0
		w.wake = 0
		w.bumped = false
		w.go(Phase.LAIR)
	rams = 0
	bumps = 0
	held = 0
	_from_ledge = false
	_place()


func hear(p: Player) -> void:
	if not p.is_active():
		return
	var at := p.global_position
	for w: Worm in [a, b]:                 # on a sleeping head
		if w.phase == Phase.STUN and not w.bumped and absf(at.y - sand.position.y + HEAD.y) < 6.0 and absf(at.x - w.x) <= HEAD.x / 2.0:
			w.wake = mini(w.wake, int(tread_time * 60.0))
			return
	if absf(at.y - ledge.position.y) < 6.0:
		if _from_ledge and at.x < ledge.end.x and b.phase == Phase.LAIR:
			b.tgt = minf(at.x, ledge.end.x - HALF - 4.0)
			b.bumped = true
			b.go(Phase.TURN)
		return
	if absf(at.y - sand.position.y) > 6.0:
		return
	if state == State.BEFORE:
		fire(p)
	var x := clampf(at.x, sand.position.x + HALF, ledge.position.x - HEAD.x + 12.0)
	for w: Worm in [a, b]:
		if w.phase in [Phase.LAIR, Phase.BACK]:
			w.tgt = x
			w.bumped = false
			w.go(Phase.TURN)
		elif w.phase == Phase.SWIM and not w.bumped:
			w.tgt = x


func _physics_process(delta: float) -> void:
	var p := stage_player()
	if p == null or not enabled:
		return
	_step(a, b, p, delta)
	_step(b, a, p, delta)
	var d := _door()
	if d:
		d.enabled = b.phase != Phase.LAIR and b.phase != Phase.SWALLOW
	_place()


func _step(w: Worm, o: Worm, p: Player, delta: float) -> void:
	w.f += 1
	match w.phase:
		Phase.LAIR:
			w.hump = move_toward(w.hump, 0.0, 6.0 * delta)
			if w == b and p.is_active() and absf(p.global_position.x - w.lair) <= 26.0 and absf(p.global_position.y - perch.position.y) < 42.0:
				_cue("trap")
				w.go(Phase.SWALLOW)
		Phase.SWALLOW:
			w.up = minf(1.0, w.f / 6.0) if w.f <= 26 else maxf(0.0, 1.0 - (w.f - 26) / 8.0)
			w.gap = 1.0 if w.f < 8 else maxf(0.0, 1.0 - (w.f - 8) / 4.0)
			if w.f >= 5 and w.f < 16:
				_bite(w, p, perch.position.y)
			if w.f > 40:
				w.go(Phase.LAIR)
		Phase.TURN:
			if w.f >= int(turn_time * 60.0):
				w.go(Phase.SWIM)
				if w == a:
					_cue("creak")
		Phase.SWIM:
			w.hump = move_toward(w.hump, 1.0, 8.0 * delta)
			w.x = move_toward(w.x, w.tgt, swim_speed * delta)
			if absf(w.x - w.tgt) >= 1.0:
				return
			if w.bumped:
				_knock(w)
			elif o.phase == Phase.SWIM and not o.bumped and absf(o.tgt - w.tgt) < 1.0 and absf(o.x - w.x) < ram_slack and (o.x - w.x) * (o.lair - w.x) >= 0.0:
				if rams % 3 == 2:
					rams += 1
					held += 1
					o.go(Phase.HOLD)
					w.go(Phase.BITE)
				else:
					_ram(p)
			else:
				w.go(Phase.BITE)
				if o.phase == Phase.SWIM and not o.bumped:      # the other one has seen where he runs
					o.tgt = _ahead(p)
		Phase.HOLD:
			w.hump = move_toward(w.hump, 0.0, 6.0 * delta)
			if w.f == 34:
				w.tgt = _ahead(p)
				w.go(Phase.SWIM)
		Phase.BITE:
			w.hump = 0.0
			if w.f == 1:
				_cue("trap")
				var st := stage_node()
				if st:
					st.tremble(3.0, 0.15)
			w.up = minf(1.0, w.f / 5.0) if w.f < 30 else maxf(0.0, 1.0 - (w.f - 30) / 8.0)
			w.gap = 1.0 if w.f < 7 else maxf(0.0, 1.0 - (w.f - 7) / 4.0)
			if w.f >= 2 and w.f <= 30:
				_bite(w, p, sand.position.y)
			if w.f > 40:
				w.go(Phase.BACK)
		Phase.BACK:
			w.hump = move_toward(w.hump, 1.0, 8.0 * delta)
			w.x = move_toward(w.x, w.lair, swim_speed * delta)
			if absf(w.x - w.lair) < 1.0:
				w.go(Phase.LAIR)
		Phase.STUN:
			w.wake -= 1
			if w.wake <= 0:
				w.up = 0.0
				if w.bumped:
					w.bumped = false
					w.go(Phase.BACK)
				else:
					w.go(Phase.BITE)


func _ahead(p: Player) -> float:
	return clampf(p.global_position.x + p.velocity.x * look_ahead, sand.position.x + HALF, sand.end.x - HALF)


func _bite(w: Worm, p: Player, y0: float) -> void:
	var y := p.global_position.y
	if p.is_active() and absf(p.global_position.x - w.x) <= REACH and y > y0 - WormArt.TALL * w.up and y < y0 + 6.0 and not (y0 > ledge.end.y and y <= ledge.position.y + 1.0 and p.global_position.x > ledge.position.x - 12.0):
		p.die(&"worm")


## Head against head: they lie side by side, a step of 144 × 48.
func _ram(p: Player) -> void:
	rams += 1
	var mid := a.tgt
	a.x = mid - HEAD.x / 2.0
	b.x = mid + HEAD.x / 2.0
	for w: Worm in [a, b]:
		w.hump = 0.0
		w.wake = int(stun_time * 60.0)
		w.go(Phase.STUN)
	_cue("land")
	var st := stage_node()
	if st:
		st.shake(5.0, 0.3)
	if p.is_active() and absf(p.global_position.x - mid) <= HEAD.x + 14.0 and p.global_position.y > sand.position.y - HEAD.y + 2.0:
		p.die(&"worm")


## The second one against the stone from below.
func _knock(w: Worm) -> void:
	bumps += 1
	w.hump = 0.0
	w.wake = int(bump_time * 60.0)
	w.go(Phase.STUN)
	_cue("land")
	var st := stage_node()
	if st:
		st.tremble(4.0, 0.25)


func _place() -> void:
	for i in 2:
		var w: Worm = [a, b][i]
		var lies := w.phase == Phase.STUN
		_heads[i].disabled = not lies
		(_heads[i].get_parent() as Node2D).position = Vector2(w.x, sand.position.y)
	queue_redraw()
	if _front:
		_front.queue_redraw()


func _draw() -> void:
	super()
	paint(self)


func paint(ci) -> void:
	WormArt.sand(ci, sand)
	WormArt.sand(ci, perch)


func paint_front(ci) -> void:
	for w: Worm in [a, b]:
		if w.phase == Phase.STUN:
			WormArt.body(ci, Rect2(w.x - HEAD.x / 2.0, sand.position.y - HEAD.y, HEAD.x, HEAD.y), 1 if w == a else -1, w.wake > 15)
		elif w.phase == Phase.SWALLOW:
			WormArt.mouth(ci, w.x, perch.position.y, w.up, w.gap)
		elif w.up > 0.0:
			WormArt.mouth(ci, w.x, sand.position.y, w.up, w.gap)
		elif w.hump > 0.02 and w.x < sand.end.x - 40.0:
			WormArt.hump(ci, w.x, sand.position.y, w.hump)


## Everything it paints, in one go (the cards: tools/levels/stage_snapshot.gd).
func card_paint(ci) -> void:
	paint(ci)
	paint_front(ci)


func solid_rects() -> Array[Rect2]:
	return [sand, perch]


func reads_him() -> bool:
	return true


func dynamic_reach() -> bool:
	return true
