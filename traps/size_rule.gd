extends TrapBase
## Batch 15 (Level 045·4, our own rule on reference L45 S4, docs/research/batch15_l45_measured.md): the way he goes is the shape he has. From the
## moment it fires, every step to the left draws him out tall and thin, every step to the right presses him flat and wide; standing still he keeps
## the shape of his last step. What counts is where the held button takes him, on the ground and in the air, also when a wall stops him.
##   left_scale / right_scale   his size when he goes left / right (× 24 × 36, around his feet)
##   grow_time                  s from one shape to the other. What gets smaller does so first and what gets larger follows as far as there is room
##                              (Player.set_body_scale never grows into a solid); it goes on growing as soon as there is.
## Collider, hurtbox and picture are always the same shape (Player._fit_shapes). Speed and jump stay as they are.
## Nothing to see. A death or a Restart gives him his own size back (Player.reset_form) and the rule waits to be fired again.

signal turned(trap: TrapBase, dir: int)

@export var left_scale := Vector2(0.5, 3.0)
@export var right_scale := Vector2(4.0, 1.0 / 3.0)
@export var grow_time := 0.15

var dir := 0          ## The way he went last since the rule began: −1 tall, +1 flat, 0 = not a step yet.


func _build() -> void:
	def_id = &"size_rule"


func _restore() -> void:
	dir = 0


func _on_trigger(_p: Player) -> void:
	_set_state(State.AFTER)


func _physics_process(delta: float) -> void:
	var p := stage_player()
	if state != State.AFTER or p == null or not p.is_active():
		return
	var axis := Input.get_axis("move_left", "move_right") if p.input_enabled else 0.0
	if absf(axis) > 0.01:
		var way := 1 if (axis > 0.0) != p.reverse_x else -1
		if way != dir:
			dir = way
			turned.emit(self, dir)
	if dir == 0:
		return
	var want := right_scale if dir > 0 else left_scale
	var now := p.body_scale
	if now.is_equal_approx(want):
		return
	var step := (left_scale - right_scale).abs() * delta / maxf(0.01, grow_time)
	var next := Vector2(move_toward(now.x, want.x, step.x), move_toward(now.y, want.y, step.y))
	p.set_body_scale(Vector2(minf(now.x, next.x), minf(now.y, next.y)))
	var got := p.body_scale
	p.set_body_scale(Vector2(next.x, got.y))
	p.set_body_scale(Vector2(p.body_scale.x, next.y))


func can_hurt() -> bool:
	return false
