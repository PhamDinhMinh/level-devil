class_name TrapRef
extends Resource
## A placed trap inside a stage: which TrapDef and with which parameter overrides.

@export var trap_id: StringName             ## Unique instance id within the stage.
@export var def_id: StringName              ## TrapDef.id
@export var params: Dictionary = {}
