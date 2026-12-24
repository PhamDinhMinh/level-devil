class_name EchoNib
extends TrapBase
## Batch 10 (reference L40 "several Nibs on one set of buttons", docs/research/batch10_l40_measured.md): one more Nib in the room. He looks
## like every other Nib and hears the same buttons; each of them walks, jumps and dies in his own place.
##   One dies, all die: the others stop where they are at once, also in the air, and burst a moment later one after the other (Stage).
##   One in an ExitDoor is enough: the stage is cleared, the others stop where they are.
##   They are not solid for one another. Every trigger zone, tooth, saw and block (MovingBlock: push, carry, crush) takes each of them for a
##   Nib; what reads "the player" of a stage (Stage.player: camera, clocks, first input, most control rules) means the first one.
## Any number per stage; no node of this kind = one Nib, as everywhere else.
##
##   feet            where he starts every life (feet point)
##   mirror          Left and Right are swapped for him, against what they are for the first Nib
##   run_speed, jump_velocity (< 0 = up), max_fall, gravity, stop_time (s from a full run to a stop)
##                   his own numbers; 0 = the same as the first Nib's now (tuning or ControlRule)

@export var feet := Vector2.ZERO
@export var mirror := false
@export var run_speed := 0.0
@export var jump_velocity := 0.0
@export var max_fall := 0.0
@export var gravity := 0.0
@export var stop_time := 0.0

var nib: Player          ## Made by the Stage, right after the first Nib.


func _build() -> void:
	def_id = &"echo_nib"


## Before any Nib moves in this frame (the Nibs come last in the stage): the same buttons, the same rules.
func _physics_process(_d: float) -> void:
	follow()


func follow() -> void:
	var p := stage_player()
	if p == null or nib == null:
		return
	nib.input_enabled = p.input_enabled
	nib.reverse_x = p.reverse_x != mirror
	nib.jump_mode = p.jump_mode
	nib.jump_scale = p.jump_scale
	nib.move_mode = p.move_mode
	nib.rule_stop_time = stop_time if stop_time > 0.0 else p.rule_stop_time
	nib.set_physics_rule(run_speed if run_speed > 0.0 else p.rule_run_speed, gravity if gravity > 0.0 else p.rule_gravity,
		max_fall if max_fall > 0.0 else p.rule_max_fall, jump_velocity if jump_velocity < 0.0 else p.rule_jump_velocity)


func can_hurt() -> bool:
	return false
