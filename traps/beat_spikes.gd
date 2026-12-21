class_name BeatSpikes
extends HiddenSpikes
## Batch 06 (reference L27 S1, S4): a row of teeth that goes up and down with a Beat. The row is a HiddenSpikes row (spikes_pos,
## count); its own trigger and up_time are not used.
##   beat         the Beat it listens to
##   phase        0 = up when a life starts and after every even tick, 1 = up after every odd tick
##   gap          the floor is bare this long between the rows that sink and the rows that rise (S1: 0.07–0.10 s)
##   from_with    the row stays down until that trap has triggered; it then joins at its from_rises-th rise (a pillar that turns
##                deadly, S4)
##   until_with   once that trap has triggered the row never rises again in this life (the pit that turns safe, S4); a row that is
##                up stays up until its tick
##   until_gone     with until_with: the row is gone on that frame, teeth and all (its floor opens, S4), and does not wait for its tick
## It counts as fired (signal `triggered`) at its first rise in a life.

@export var beat: NodePath
@export_range(0, 1) var phase := 1
@export var gap := 0.1
@export var from_with: NodePath
@export var from_rises := 1
@export var until_with: NodePath
@export var until_gone := false

const SINK := 0.04

var is_up := false
var ended := false
var _wait_rises := 0        ## Rises still to skip (−1 = from_with has not triggered yet).


func _build() -> void:
	super()
	def_id = &"beat_spikes"


func _connect_chain() -> void:
	super()
	var b := get_node_or_null(beat) as Beat
	if b and not b.tick.is_connected(_on_tick):
		b.tick.connect(_on_tick)
	var f := get_node_or_null(from_with) as TrapBase if not from_with.is_empty() else null
	if f and not f.triggered.is_connected(_on_from):
		f.triggered.connect(_on_from)
	var u := get_node_or_null(until_with) as TrapBase if not until_with.is_empty() else null
	if u and not u.triggered.is_connected(_on_until):
		u.triggered.connect(_on_until)


func _restore() -> void:
	up_at_start = phase == 0 and from_with.is_empty()
	super()
	is_up = up_at_start
	ended = false
	_wait_rises = 0 if from_with.is_empty() else -1


func _on_from(_t: TrapBase) -> void:
	if _wait_rises < 0:
		_wait_rises = maxi(from_rises, 1) - 1


func _on_until(_t: TrapBase) -> void:
	ended = true
	if until_gone:
		is_up = false
		hazard.active = false
		holder.visible = false


func _on_tick(_b: Beat, n: int) -> void:
	if not enabled:
		return
	if n % 2 != phase:
		if is_up:
			_sink()
		return
	if ended:
		return
	if _wait_rises != 0:
		if _wait_rises > 0:
			_wait_rises -= 1
		return
	is_up = true
	if state == State.BEFORE:
		fire(null)
	_after(gap, func() -> void:
		if not is_up:
			return
		_cue("trap")
		_tween().tween_property(holder, "position", Vector2.ZERO, pop_time)
		_after(pop_time * 0.5, func() -> void: hazard.active = is_up))


func _sink() -> void:
	is_up = false
	hazard.active = false
	_tween().tween_property(holder, "position", _lowered(), SINK)


func _on_trigger(_player: Player) -> void:
	_set_state(State.AFTER)
