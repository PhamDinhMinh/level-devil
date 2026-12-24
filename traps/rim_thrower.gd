extends TrapBase
## Batch 14 (reference L44 S2, docs/research/batch14_l44_measured.md R44-2-4 … -8): what flies out of the middle of a RimRide at the Nib who
## runs round it. One node = one volley of one kind; it starts when it fires (fire_with the ride or another volley, chain_delay). Nothing
## is on a list: every throw asks where he is in that moment, and from then on it flies straight.
##   ride      the rim_ride.gd node
##   aim       &"at"    at the place he has now (the reference): whoever runs on is gone when it comes
##             &"lead"  at the place where he will be if he goes on as he did in the last 0.3 s: whoever runs on runs into it
##             &"fork"  two at once, `spread` degrees to both sides of him: whoever stands still is safe
##   count     throws (0 = for as long as he lives); gap = seconds between them
##   speed     pt/s; ball_radius; grow = seconds from nothing to its full size; look = &"saw", &"cog" or &"claws"
##   rim       distance at which it is gone (behind the terrain)
##   stay_at   > 0: it does not leave but stands still at that distance, for the rest of the life: a wheel in his way. Then:
##   roll_speed  deg/s: `roll_after` s after the last one has come to stand, all of them roll round together, against the way he ran last
## Signals thrown(thrower, n) with every throw, rolling(thrower) when the wheels start to roll.
## Death: what flies goes on, nothing new is thrown.

signal thrown(thrower: TrapBase, count: int)
signal rolling(thrower: TrapBase)

@export var ride: NodePath
@export var aim := &"at"
@export var count := 6
@export var gap := 0.3
@export var speed := 425.0
@export var ball_radius := 12.0
@export var grow := 0.25
@export var look := &"saw"
@export var spread := 54.0
@export var rim := 340.0
@export var stay_at := 0.0
@export var roll_speed := 0.0
@export var roll_after := 0.0

const SPIN := 5.0            ## rad/s, their own.

var discs: Array[SawDisc] = []
var throws := 0
var roll_way := 0            ## ±1 once they roll.
var _clock := 0.0
var _on := false
var _a: Array[float] = []    ## Per disc: its angle, its age (−1 = not out).
var _age: Array[float] = []
var _r: Node                 ## The ride.
var _stand := -1.0           ## The moment the last wheel stood.


func _build() -> void:
	def_id = &"rim_thrower"
	var per := 2 if aim == &"fork" else 1
	var n := (count if count > 0 else ceili(rim / speed / gap) + 1) * per
	for i in n:
		var d := SawDisc.new()
		d.name = "Disc%d" % i
		d.r = ball_radius
		d.live = false
		d.art.cog = look == &"cog"
		d.art.claws = look == &"claws"
		d.z_index = 0
		add_child(d)
		discs.append(d)
	_r = get_node_or_null(ride)


func _restore() -> void:
	throws = 0
	roll_way = 0
	_clock = 0.0
	_on = false
	_stand = -1.0
	_a.resize(discs.size())
	_age.resize(discs.size())
	_a.fill(0.0)
	_age.fill(-1.0)
	for i in discs.size():
		_park(i)


## In, and back to the middle at once: a disc that stayed where it went out would still touch him there in the frame it comes out again.
func _park(i: int) -> void:
	_age[i] = -1.0
	discs[i].set_live(false)
	if _r:
		discs[i].position = _r.position + _r.center


func _on_trigger(_p: Player) -> void:
	_on = true
	_clock = 0.0


func _physics_process(delta: float) -> void:
	if not _on or _r == null:
		return
	if (count == 0 or throws < count) and _clock >= throws * gap - 0.0001 and _r.alive():
		_throw()
	_clock += delta
	for i in discs.size():
		if _age[i] >= 0.0:
			_age[i] += delta
	if stay_at > 0.0:
		_roll(delta)
	for i in discs.size():
		if _age[i] >= 0.0:
			_place(i)


func _throw() -> void:
	throws += 1
	var a: float = _r.angle
	match aim:
		&"lead":
			_out(a + _r.heading() * _r.radius / speed)
		&"fork":
			_out(a - spread)
			_out(a + spread)
		_:
			_out(a)
	_cue("trap")
	thrown.emit(self, throws)
	if count > 0 and throws == count and stay_at <= 0.0:
		_set_state(State.AFTER)


func _out(a: float) -> void:
	var i := _age.find(-1.0)
	if i < 0:
		return
	_a[i] = a
	_age[i] = 0.0


func _place(i: int) -> void:
	var dist := speed * _age[i]
	if stay_at > 0.0:
		dist = minf(dist, stay_at)
	elif dist > rim:
		_park(i)
		return
	var size := maxf(2.0, ball_radius * minf(1.0, _age[i] / maxf(grow, 0.001)))
	if not is_equal_approx(discs[i].r, size):
		discs[i].set_radius(size)
	discs[i].position = _r.position + _r.point(_a[i], dist)
	discs[i].art.rotation = _age[i] * SPIN
	if not discs[i].live:
		discs[i].set_live(true)


func _roll(delta: float) -> void:
	if roll_way == 0:
		if throws < count or _age[discs.size() - 1] < stay_at / speed:
			return
		if _stand < 0.0:
			_stand = _clock
		if _clock < _stand + roll_after - 0.0001 or not _r.alive():
			return
		roll_way = -_r.last_way
		_set_state(State.AFTER)
		rolling.emit(self)
	for i in discs.size():
		_a[i] += roll_way * roll_speed * delta


## Where disc i is (stage coords) and whether it is out.
func disc_at(i: int) -> Vector2:
	return discs[i].position


func out(i: int) -> bool:
	return _age[i] >= 0.0


## Difficulty estimate: it answers the way he runs, not the place he is at.
func reads_him() -> bool:
	return aim != &"at" or stay_at > 0.0


func dynamic_reach() -> bool:
	return true
