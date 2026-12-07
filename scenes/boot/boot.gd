extends Node
## Boot: services are autoloaded; go to the debug launcher (Main Menu arrives in Phase 3).
## `--qa-capture` / `--run-tests` style flags are handled by the tests/ and tools/ scenes instead.

func _ready() -> void:
	DisplayServer.window_set_title(Game.app_name())
	Game.goto_launcher.call_deferred()
