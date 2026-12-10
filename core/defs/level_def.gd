class_name LevelDef
extends Resource
## A level = 5 stages. Only levels with a LevelDef resource AND all stage scenes are playable.
## Schema v2 (Phase 4.0): id, teaching goal, tags. Files live at data/levels/lNNN.tres and are
## loaded one at a time by WorldRegistry.level_def(n) — never all levels at once.

const SCHEMA_VERSION := 2

@export var number: int = 1
@export var world: int = 1
@export var is_boss: bool = false
@export var has_chest: bool = false
@export var stages: Array[StageDef] = []

@export_group("Design (v2)")
@export var schema_version: int = 1                 ## 1 = pre-4.0 resource.
@export var title_key: String = ""
@export var teaching_goal: String = ""              ## What the whole level teaches (5 framings).
@export var tags: PackedStringArray = []

func stage_count() -> int:
	return stages.size()

func has_content() -> bool:
	if stages.is_empty():
		return false
	for s in stages:
		if s == null or not s.has_content():
			return false
	return true

## Highest stage difficulty (0 when unrated).
func difficulty() -> int:
	var d := 0
	for s in stages:
		if s:
			d = maxi(d, s.difficulty)
	return d
