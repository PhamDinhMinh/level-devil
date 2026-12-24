extends TrapBase
## Batch 13 (reference L43 S2, R43-2-3: what happens there hangs on how far down he is, not on where he is sideways): an invisible height that
## fires when Nib's feet sink past it. Nothing to see and harmless; other traps follow it with fire_with.
##   line    height of his feet (stage coords)
##   loop    the RoomLoop of the stage (needed for from_lap / to_lap)
##   from_lap, to_lap   only on these laps through the room (1 = the first; to_lap 0 = on every later one too)
## Fires once a life; with rearm_with = the loop, once a lap.

const Loop := preload("res://traps/room_loop.gd")

@export var line := 360.0
@export var loop: NodePath
@export var from_lap := 1
@export var to_lap := 0

var _last := NAN


func _build() -> void:
	def_id = &"fall_line"


func _restore() -> void:
	_last = NAN


func _physics_process(_d: float) -> void:
	if state != State.BEFORE or not enabled:
		return
	var p := stage_player()
	if p == null or not p.is_active():
		return
	var y := to_local(p.global_position).y
	var was := _last
	_last = y
	if is_nan(was) or was >= line or y < line:
		return
	var l := get_node_or_null(loop) as Loop if not loop.is_empty() else null
	var lap := l.lap if l else 1
	if lap >= from_lap and (to_lap <= 0 or lap <= to_lap):
		fire(p)


func _on_trigger(_p: Player) -> void:
	_set_state(State.AFTER)


func can_hurt() -> bool:
	return false


func _draw() -> void:
	super()
	if Game.debug_overlay:
		draw_line(Vector2(0, line), Vector2(1296, line), UiTheme.C.gold, 1.5)
