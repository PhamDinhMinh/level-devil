extends TrapBase
## Batch 13 (reference L43 S2, docs/research/batch13_l43_measured.md R43-2-5): the room is a loop. A Nib who sinks past `bottom` comes in again
## at `top`, with the same place sideways and the same speed; everything in the room goes on as it was. Nothing to see and harmless.
##   bottom, top   heights of his feet (stage coords)
##   lap           which time he is flying through the room (1 = the first)
## Fires every time he comes round (`triggered`), as often as he likes: other traps follow it with fire_with, FallLines count its laps.

@export var bottom := 780.0
@export var top := -700.0

var lap := 1


func _build() -> void:
	def_id = &"room_loop"


func _restore() -> void:
	lap = 1


func _physics_process(_d: float) -> void:
	var p := stage_player()
	if not enabled or p == null or not p.is_active() or to_local(p.global_position).y < bottom:
		return
	p.global_position.y += top - bottom
	p.reset_physics_interpolation()
	lap += 1
	fire(p)


func _on_trigger(_p: Player) -> void:
	_set_state(State.BEFORE)


func can_hurt() -> bool:
	return false


func _draw() -> void:
	super()
	if Game.debug_overlay:
		draw_line(Vector2(0, bottom), Vector2(1296, bottom), UiTheme.C.gold, 1.5)
		draw_line(Vector2(0, top), Vector2(1296, top), UiTheme.C.gold, 1.5)
