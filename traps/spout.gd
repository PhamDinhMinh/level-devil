class_name Spout
extends TrapBase
## Batch 17 (Level 046 "Sinking Feeling", R46-0-9, our own design): a stone pipe mouth with a visible column of falling sand under it, down to
## the surface of the bed it pours into. The column does not hurt; a Nib standing in it IN the sand sinks faster (the bed's stream_sink).
## Honest, like a cannon: the mouth is seen from the first frame, the column from the moment it pours.
##   mouth         rect of the pipe mouth (the column falls from its bottom edge, mouth.size.x − 6 wide, centred)
##   bed           the SandBed it pours into (its `stream` is set while the column falls)
##   start_delay   s after he has control before it pours (0 = from the first frame); with fire_with it pours when its chain fires it instead
##   stop_delay    s of pouring, then it stops (0 = for the life)
## It fires (TRIGGERED → AFTER) when it starts to pour, unless it pours from the first frame (start_delay 0, no chain): that is its rest
## state, no trap has acted. It draws per frame only while it pours.

signal poured(spout: Spout)

const GRAIN := Color("#B07D2A")
const COLUMN := Color("#EBD39A")       ## the falling column, lighter than the sand it falls on
const FALL_SPEED := 360.0

@export var mouth := Rect2(624, 48, 36, 18)
@export var bed: NodePath
@export var start_delay := 0.0
@export var stop_delay := 0.0
@export var show_mouth := true          ## false: the column falls out of a hole in a floor (046·5: the neck), no pipe is drawn

var pouring := false
var _clock := 0.0
var _started := false
var _t := 0.0                 ## s of pouring (the grains' phase)
var _bed: SandBed


func _build() -> void:
	def_id = &"spout"
	z_index = 1


func _restore() -> void:
	_bed = get_node_or_null(bed) as SandBed
	_set_pouring(false)
	_clock = 0.0
	_t = 0.0
	_started = false
	queue_redraw()


func _on_trigger(_p: Player) -> void:
	_clock = 0.0
	_set_pouring(true)
	_set_state(State.AFTER)


func _set_pouring(on: bool) -> void:
	if on == pouring:
		return
	pouring = on
	if _bed:
		_bed.stream = Vector2(column_x0(), column_x0() + column_w()) if on else Vector2.ZERO
	if on:
		poured.emit(self)
	queue_redraw()


func column_x0() -> float:
	return mouth.position.x + 3.0


func column_w() -> float:
	return maxf(6.0, mouth.size.x - 6.0)


func _physics_process(delta: float) -> void:
	if not enabled:
		return
	var p := stage_player()
	if p == null:
		return
	var active := p.is_active() and p.input_enabled
	if active:
		_started = true
	if not (_started and active):
		return
	_clock += delta
	if start_delay <= 0.0 and fire_with.is_empty():
		if not pouring and (stop_delay <= 0.0 or _clock < stop_delay):
			_set_pouring(true)                     # from the first frame: its rest state, nothing fires
	elif state == State.BEFORE and fire_with.is_empty() and _clock >= start_delay:
		fire(null)                                     # the clock: it pours start_delay s after he has control
	elif pouring and stop_delay > 0.0 and _clock >= stop_delay:
		_set_pouring(false)
	if pouring:
		_t += delta
		queue_redraw()


func _draw() -> void:
	super()
	paint(self)


## The mouth and, while it pours, the column, on `ci` (this node, or a DrawRecorder for the cards).
func paint(ci: Object) -> void:
	# the mouth: a terrain-coloured pipe with a dark opening, hanging from (or standing in) the ceiling above it
	if show_mouth:
		ci.draw_rect(mouth, SunsetMint.EDGE)
		ci.draw_rect(mouth.grow_individual(-3.0, 0.0, -3.0, -3.0), SunsetMint.BODY)
		ci.draw_rect(Rect2(mouth.position.x + 6.0, mouth.end.y - 9.0, mouth.size.x - 12.0, 6.0), SunsetMint.INK)
	if not pouring:
		return
	var bottom := (_bed.level if _bed else mouth.end.y + 400.0)
	var top := mouth.end.y
	if bottom <= top + 1.0:
		return
	var x0 := column_x0()
	var w := column_w()
	ci.draw_rect(Rect2(x0 + 3.0, top, w - 6.0, bottom - top), COLUMN)
	var shift := fposmod(_t * FALL_SPEED, 24.0)
	var y := top - 24.0 + shift
	var k := 0
	while y < bottom:
		var gx := x0 + float(SunsetMint.hash2(k, int(mouth.position.x)) % int(maxf(1.0, w - 3.0)))
		var g := Rect2(gx, y, 3.0, 6.0).intersection(Rect2(x0, top, w, bottom - top))
		if g.has_area():
			ci.draw_rect(g, GRAIN)
		y += 24.0
		k += 1


## The stream buries a stander three times as fast: a threat of its own for the estimator.
func can_hurt() -> bool:
	return true
