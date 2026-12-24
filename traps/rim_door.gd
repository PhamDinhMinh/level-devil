extends TrapBase
## Batch 14 (reference L44 S2, docs/research/batch14_l44_measured.md R44-2-9, -10): the door of a RimRide. When it fires, holders grow out of the rim
## at every angle of `places`, and the stage's MovingExit (`exit`) comes out of the middle, small at first, and flies to one of them: to the
## one he is farther away from. There it stands on his ring and takes him as soon as he runs into it (also in the last moment of its flight).
##   ride, exit   the rim_ride.gd node, the MovingExit (it is only the door; this trap moves it)
##   places       angles of the holders (0 = the top, + = clockwise)
##   fly_speed    pt/s out of the middle
##   flees        so many times it does not wait for him: when he is nearer than flee_within degrees it goes back through the middle to
##                the holder that is now the farthest from him, with flee_speed
##   rim          distance of the rim from the middle
## Signal fled(door, n).

signal fled(trap: TrapBase, count: int)

enum { AWAY, FLY, STAND, FLEE }

const DOOR_H := 48.0
const HOLDER_W := 48.0
const HOLDER_TIME := 0.25
const CATCH := 17.0            ## pt along the ring, from middle to middle.
const EARLY := 20.0            ## It takes him so many pt before it stands.

@export var ride: NodePath
@export var exit: NodePath
@export var places: Array[float] = [315.0, 135.0]
@export var fly_speed := 200.0
@export var flees := 1
@export var flee_within := 40.0
@export var flee_speed := 260.0
@export var rim := 300.0

var phase := AWAY
var place := -1
var dist := 0.0
var flights := 0
var holders: Array[BlockVisual] = []
var _from := 0.0
var _r: Node
var _exit: MovingExit


func _build() -> void:
	def_id = &"rim_door"
	_r = get_node_or_null(ride)
	_exit = get_node_or_null(exit) as MovingExit
	for a in places:
		var h := BlockVisual.new()
		h.rect = Rect2(-HOLDER_W / 2.0, 0.0, HOLDER_W, rim - _foot() - DOOR_H + 40.0)
		h.bleed_bottom = 0.0
		h.rotation = deg_to_rad(a + 180.0)
		h.top = false
		add_child(h)
		h.z_index = 0          # after add_child: BlockVisual._ready sets z 1
		holders.append(h)
	_park.call_deferred()


## Distance of his feet (and of the door's) from the middle.
func _foot() -> float:
	return (_r.radius if _r else 228.0) - 18.0


func _restore() -> void:
	phase = AWAY
	place = -1
	dist = 0.0
	flights = 0
	_hold(0.0)
	_park()


func _park() -> void:
	if _exit and _exit.door and phase == AWAY:
		_exit.door.enabled = false
		_exit.door.rotation = 0.0
		_exit.door.show_at(0.0, false)


func _hold(k: float) -> void:
	for i in holders.size() if _r else 0:
		holders[i].position = _r.point(places[i], lerpf(rim + 4.0, _foot() + DOOR_H - 2.0, k))
		holders[i].visible = k > 0.0


func _on_trigger(_p: Player) -> void:
	if _r == null or _exit == null:
		return
	_tween().tween_method(_hold, 0.0, 1.0, HOLDER_TIME)
	place = _farthest()
	dist = 0.0
	phase = FLY
	_cue("door")


func _farthest() -> int:
	var best := 0
	for i in places.size():
		if absf(_r.gap_to(places[i])) > absf(_r.gap_to(places[best])) + 0.01:
			best = i
	return best


func _physics_process(delta: float) -> void:
	if phase == AWAY:
		_park()
		return
	match phase:
		FLY:
			dist = move_toward(dist, _foot(), fly_speed * delta)
			if dist >= _foot():
				phase = STAND
		FLEE:
			dist = move_toward(dist, 0.0, flee_speed * delta)
			if dist <= 0.0:
				phase = FLY
	if (phase == STAND or phase == FLY) and dist >= _foot() - EARLY:
		if flights < flees:
			if _r.alive() and absf(_r.gap_to(places[place])) <= flee_within:
				_flee()
		else:
			_take()
	_show()


func _flee() -> void:
	flights += 1
	_from = places[place]
	place = _farthest()
	phase = FLEE
	_cue("trap")
	fled.emit(self, flights)


func _show() -> void:
	var a := _from if phase == FLEE else places[place]
	var d := _exit.door
	d.enabled = false
	d.position = _r.position + _r.point(a, dist) - position - _exit.position
	d.rotation = deg_to_rad(a)
	d.show_at(clampf(dist / _foot(), 0.05, 1.0), false)


func _take() -> void:
	var p := stage_player()
	if p == null or not p.is_active() or absf(_r.gap_to(places[place])) > rad_to_deg(CATCH / _r.radius):
		return
	var d := _exit.door
	d.visitor = p
	d.reached.emit(d)
	p.global_position = to_global(_r.position + _r.point(places[place], _r.radius) - _r.BODY - position)      # his middle to the middle of the door
	phase = STAND


func dynamic_reach() -> bool:
	return true


func can_hurt() -> bool:
	return false
