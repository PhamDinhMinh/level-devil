extends Node
## Boot: services are autoloaded; go to the debug launcher (Main Menu arrives in Phase 3).
## `--qa-capture` / `--run-tests` style flags are handled by the tests/ and tools/ scenes instead.

func _init() -> void:
	PerfTrace.mark("boot_scene_init")


func _ready() -> void:
	PerfTrace.mark("boot_scene_ready")
	DisplayServer.window_set_title(Game.app_name())
	Game.goto_launcher.call_deferred()
