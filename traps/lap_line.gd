class_name LapLine
extends TrapBase
## Batch 11 (reference L41 S3–S5, docs/research/batch11_l41_measured.md: "every crossing brings another trap"): an invisible line that fires when Nib
## runs over it on a certain run of a life. Nothing to see and harmless; other traps follow it with fire_with.
##   line    x of his feet point (stage coords)
##   dir     the way he passes it (±1; 0 = either way)
##   lap     only on his run number `lap` (0 = the first, Player.runner_turns); −1 = on any
##   band    Batch 12: only while his feet are between these two heights (y from, y to); ZERO = at any height
## With armed_by it counts only once that trap has triggered. Fires once a life. Fired by a chain it is a relay: many traps can follow one
## emission of a signal through its `triggered`.

@export var line := 648.0
@export_range(-1, 1) var dir := 0
@export var lap := -1
@export var band := Vector2.ZERO

var _last := NAN


func _build() -> void:
	def_id = &"lap_line"


func _restore() -> void:
	_last = NAN


func _physics_process(_d: float) -> void:
	if state != State.BEFORE or not enabled:
		return
	var p := stage_player()
	if p == null or not p.is_active():
		return
	var x := to_local(p.global_position).x
	var was := _last
	_last = x
	if is_nan(was) or not _chain_armed or (lap >= 0 and p.runner_turns != lap):
		return
	var way := 1 if x > was else (-1 if x < was else 0)
	if way == 0 or (dir != 0 and way != dir):
		return
	if band != Vector2.ZERO and (to_local(p.global_position).y < band.x or to_local(p.global_position).y > band.y):
		return
	if (was - line) * way < 0.0 and (x - line) * way >= 0.0:
		fire(p)


func _on_trigger(_p: Player) -> void:
	_set_state(State.AFTER)


func can_hurt() -> bool:
	return false


func _draw() -> void:
	super()
	if Game.debug_overlay:
		draw_line(Vector2(line, 0), Vector2(line, 720), UiTheme.C.gold, 1.5)
