class_name AppInfo
extends Resource
## Central app identity. The game name is NEVER hardcoded elsewhere or baked into art.

@export var app_name: String = "Level Devil 2"   ## Working title (not final).
@export var internal_name: String = "game-project"
@export var version: String = "0.2.0-prototype"
## Placeholder IDs for internal/debug builds only. Official IDs are undecided.
@export var debug_package_id: String = "dev.internal.leveldevil2.debug"
