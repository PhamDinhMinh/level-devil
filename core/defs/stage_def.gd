class_name StageDef
extends Resource
## One stage (single screen). Geometry lives in the stage scene; this is the metadata contract.

@export var id: StringName
@export var index: int = 1                  ## 1..5 within its level.
@export var name_key: String = ""
@export var scene: String = ""              ## res://scenes/stages/lNNN/sNN.tscn
@export var spawn: Vector2 = Vector2(48, 288)   ## Feet position.
@export var camera_limits: Rect2i = Rect2i(0, 0, 840, 384)
@export var traps: Array[TrapRef] = []

func has_content() -> bool:
	return scene != "" and ResourceLoader.exists(scene)
