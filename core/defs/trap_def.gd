class_name TrapDef
extends Resource
## Catalogue entry for a trap type (32 designed; only Level 001 types implemented in Phase 2).

enum TriggerKind { ZONE, CONTACT, TIMER, SIGNAL, PROXIMITY }

@export var id: StringName                  ## e.g. &"hidden_spikes" (matches docs/TRAP_LIBRARY.md).
@export var library_number: int = 0         ## 1..32 in the trap library; 0 = variant.
@export var scene: String = ""              ## res://traps/<id>.tscn, empty if not implemented yet.
@export var trigger_kind: TriggerKind = TriggerKind.ZONE
@export var default_params: Dictionary = {}

func is_implemented() -> bool:
	return scene != "" and ResourceLoader.exists(scene)
