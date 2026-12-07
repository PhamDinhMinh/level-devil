class_name LevelDef
extends Resource
## A level = 5 stages. Only levels with a LevelDef resource AND all stage scenes are playable.

@export var number: int = 1
@export var world: int = 1
@export var is_boss: bool = false
@export var has_chest: bool = false
@export var stages: Array[StageDef] = []

func stage_count() -> int:
	return stages.size()

func has_content() -> bool:
	if stages.is_empty():
		return false
	for s in stages:
		if s == null or not s.has_content():
			return false
	return true
