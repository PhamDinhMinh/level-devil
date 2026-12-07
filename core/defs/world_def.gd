class_name WorldDef
extends Resource
## One world on the adventure map. New worlds = new resource; nothing is capped at 10 / 200.

@export var id: StringName
@export var order: int = 1
@export var name_key: String = ""          ## Localization key, e.g. "world.w01.name".
@export var first_level: int = 1           ## Global level number of the first level.
@export var level_count: int = 20
@export var background: String = ""        ## Map art path (Phase 3).
@export var map_scene: String = ""         ## Adventure map scene (Phase 3).
@export var theme_primary: Color = Color.WHITE
@export var theme_accent: Color = Color.WHITE
@export var released: bool = false         ## false = world renders as Coming Soon.

func last_level() -> int:
	return first_level + level_count - 1

func contains_level(n: int) -> bool:
	return n >= first_level and n <= last_level()
