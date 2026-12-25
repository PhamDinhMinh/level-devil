class_name GhostBody
extends AnimatableBody2D
## Batch 20 (Level 049): the body of a Ghost (traps/ghost.gd) on the player layer, so a TriggerZone can take a pressing ghost for a Nib.
## It collides with nothing (mask 0) and is on the player layer only while the ghost presses.

var ghost: Node2D


func is_pressing() -> bool:
	return ghost != null and ghost.has_method(&"is_pressing") and ghost.is_pressing()


## The zone's condition, read from the recording: the ghost stands where Nib stood, so GROUNDED is his old footing.
func meets(require: int) -> bool:
	var grounded: bool = ghost.grounded if ghost else false
	match require:
		TriggerZone.Require.ANY:
			return true
		TriggerZone.Require.GROUNDED, TriggerZone.Require.FLOOR:
			return grounded
		TriggerZone.Require.AIRBORNE:
			return not grounded
	return false


## Rework of Level 049: a zone that asks for a direction asks the ghost for it, too.
func goes(dir: int) -> bool:
	return ghost != null and int(ghost.get(&"going")) == dir
