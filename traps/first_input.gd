class_name FirstInput
extends TrapBase
## Phase 4.2 (reference L6 S2 / S4): fires on the player's first input in a life: the first press
## of Left, Right or Jump after the stage starts, a respawn or a Restart. Other traps chain to it
## with fire_with (a row that starts scrolling, a bridge that vanishes). Invisible; no zone.
## `actions` limits which inputs count (default: any of the three).

@export var actions: PackedStringArray = PackedStringArray(["move_left", "move_right", "jump"])

var fired_on := &""      ## The action that fired it (tests).


func _build() -> void:
	def_id = &"first_input"


func _restore() -> void:
	fired_on = &""


## A key still held when the player becomes active (after a respawn) counts as the first input too:
## the player is giving input. Restart releases every input first (Stage.restart).
func _physics_process(_d: float) -> void:
	if state != State.BEFORE or not enabled:
		return
	var p := stage_player()
	if p == null or not p.is_active() or not p.input_enabled:
		return
	for a in actions:
		if Input.is_action_pressed(a):
			fired_on = StringName(a)
			fire(p)
			return


func can_hurt() -> bool:
	return false
