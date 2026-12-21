class_name BeatBlock
extends MovingBlock
## Batch 06 (reference L27 S3): a piece of floor that goes away and comes back with a Beat: a cell that slides under its neighbour at
## one tick and out again at the next. A MovingBlock (block_rect, look, behind_terrain); its trigger and steps are not used.
##   beat         the Beat it listens to
##   beat_to      where it goes (offset from its place)
##   beat_time    seconds for either way
##   phase        1 = away after every odd tick (default), 0 = away after every even one
##   from_with    it stays where it is until that trap has triggered; from the next tick on it moves with the others (the step
##                that was safe, R27-3-3)
## It counts as fired at its first move in a life.

@export var beat: NodePath
@export var beat_to := Vector2(-48, 0)
@export var beat_time := 0.16
@export_range(0, 1) var phase := 1
@export var from_with: NodePath

var is_away := false
var _live := true


func _build() -> void:
	super()
	def_id = &"beat_block"


func _connect_chain() -> void:
	super()
	var b := get_node_or_null(beat) as Beat
	if b and not b.tick.is_connected(_on_tick):
		b.tick.connect(_on_tick)
	var f := get_node_or_null(from_with) as TrapBase if not from_with.is_empty() else null
	if f and not f.triggered.is_connected(_on_from):
		f.triggered.connect(_on_from)


func _restore() -> void:
	super()
	is_away = false
	_live = from_with.is_empty()


func _on_from(_t: TrapBase) -> void:
	_live = true


func _on_tick(_b: Beat, n: int) -> void:
	if not enabled:
		return
	var away := n % 2 == phase
	if away == is_away or (away and not _live):
		return
	is_away = away
	if state == State.BEFORE:
		fire(null)
	_tween().tween_property(self, "offset", beat_to if away else Vector2.ZERO, beat_time)


func _on_trigger(_player: Player) -> void:
	_set_state(State.AFTER)
