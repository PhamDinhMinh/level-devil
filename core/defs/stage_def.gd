class_name StageDef
extends Resource
## One stage (single screen). Geometry lives in the stage scene; this is the metadata contract.
## Schema v2 (Phase 4.0, docs/LEVEL_SCHEMA.md): design + validation metadata. Every v2 field is
## optional with a neutral default, so v1 resources (Level 001 before 4.0) load unchanged.

@export var id: StringName                  ## lNNN_sNN
@export var index: int = 1                  ## 1..5 within its level.
@export var name_key: String = ""
@export var scene: String = ""              ## res://scenes/stages/lNNN/sNN.tscn
@export var spawn: Vector2 = Vector2(48, 288)   ## Feet position (must equal Stage.spawn_point).
@export var camera_limits: Rect2i = Rect2i(0, 0, 840, 384)
@export var traps: Array[TrapRef] = []      ## Optional manifest: validated against the scene.

@export_group("Design (v2)")
@export_range(0, 7) var difficulty: int = 0         ## D1..D7, 0 = not rated (v1).
@export var teaching_goal: String = ""              ## One sentence: what the stage teaches.
@export var mechanic: StringName = &""              ## Main trap/mechanic id (TrapCatalog key).
@export var tags: PackedStringArray = []            ## docs/LEVEL_SCHEMA.md §Tags.
@export var par_time_s: float = 0.0                 ## Expected clear time for a player who knows it.
@export var expected_deaths: Vector2i = Vector2i.ZERO   ## First-play deaths (min, max) target.

@export_group("Validation (v2)")
## Intended solution for the gameplay bot (docs/GAMEPLAY_VALIDATION_GUIDE.md). One command/line.
@export var solution: PackedStringArray = []
## true = a player holding run toward the exit is expected to die (the stage has a troll).
@export var naive_dies: bool = true

func has_content() -> bool:
	return scene != "" and ResourceLoader.exists(scene)
