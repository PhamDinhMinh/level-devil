class_name Checkpoint
extends TrapBase
## Batch 06 (Level 030, our own design): a place where the next life starts, for a stage that is longer than one screen. A small flag
## stands at `feet`; it goes up once Nib has entered trigger_rect.
## Reaching it counts as firing, so other traps can follow it (fire_with, armed_by): what a second half of a room changes hangs on this
## trap. After every later death the stage resets as always, Nib comes back at `feet`, and the checkpoint fires again at once, so the
## second half starts from its own beginning. The pause menu's Restart forgets it: the stage starts at its spawn point.
## Never saved: leaving the level forgets it too.
## A stage may have several: the last one reached in the order of the scene tree counts (Stage.checkpoint).

@export var trigger_rect := Rect2()
@export var feet := Vector2.ZERO
## A flag that lies: it looks and goes up like a real one, but keeps nothing. What follows it (fire_with) is the trap.
@export var fake := false
## 0 or more: a new part of a long room begins at this x. Once the flag is reached the screen no longer shows what lies to the left of
## it, and the HUD lights the next of its marks (Stage.parts).
@export var part_left := -1.0

const POLE := 42.0

var reached := false
var up := false          ## The flag as it is drawn.


func _build() -> void:
	def_id = &"checkpoint"
	z_index = 0
	if trigger_rect.size != Vector2.ZERO:
		_add_zone(trigger_rect)


func _on_trigger(_player: Player) -> void:
	reached = not fake
	up = true
	queue_redraw()
	if part_left >= 0.0 and not fake and stage_player():
		stage_node().set_part_edge(true)
	_set_state(State.AFTER)


## Stage.reset_stage calls this once everything has been put back.
func resume() -> void:
	fire(null)


func forget_memory() -> void:
	super()
	reached = false
	up = false
	queue_redraw()


func _restore() -> void:
	up = reached
	queue_redraw()


func can_hurt() -> bool:
	return false


func _draw() -> void:
	super()
	draw_flag(self, feet, up)


static func draw_flag(ci: Object, at: Vector2, up: bool) -> void:
	var x := at.x - 1.0
	var y := at.y - POLE
	ci.draw_rect(Rect2(x, y, 3, POLE), SunsetMint.EDGE)
	var fy := y if up else at.y - 18.0
	ci.draw_rect(Rect2(x + 3, fy, 18, 12), SunsetMint.EDGE)
	ci.draw_rect(Rect2(x + 3, fy + 2, 16, 8), SunsetMint.SUN if up else SunsetMint.BODY)
