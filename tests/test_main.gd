extends Node
## Test runner. Usage:
##   godot --headless --path . res://tests/test_main.tscn --fixed-fps 60 [-- --suite=physics --test=apex]
## Without --fixed-fps the run is real time and wall-clock timings (respawn, stress) are meaningful.
## Writes tests/output/report.json (+ prints a summary). Exit code = number of failed tests (capped).

const SUITES_DIR := "res://tests/suites"
const TEST_TIMEOUT_FRAMES := 60 * 120

var world: Node
var report := {"tests": [], "metrics": {}, "summary": {}}
var _frames_in_test := 0
var _current := ""
var timeout_frames := TEST_TIMEOUT_FRAMES   ## A long test (stress) may raise it for itself.


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	world = Node2D.new()
	world.name = "World"
	add_child(world)
	_run.call_deferred()


func _physics_process(_d: float) -> void:
	_frames_in_test += 1
	if _current != "" and _frames_in_test > timeout_frames:
		printerr("TIMEOUT in %s" % _current)
		report.tests.append({"name": _current, "ok": false, "checks": [{"ok": false, "what": "timeout", "detail": ""}]})
		_current = ""      # report the timeout once (it used to re-run _finish every frame until quit)
		_finish()


func _args() -> Dictionary:
	var out := {}
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--") and "=" in a:
			var kv := a.substr(2).split("=", true, 1)
			out[kv[0]] = kv[1]
	return out


func _run() -> void:
	var args := _args()
	var t_start := Time.get_ticks_msec()
	# Isolated files: never touch the player's real save/settings.
	for f in ["user://test_save.json", "user://test_save.json.bak", "user://test_save.json.tmp", "user://test_settings.cfg"]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)
	Settings.load_settings("user://test_settings.cfg")
	Settings.set_value("language/use_device", false, false)
	Settings.set_value("language/locale", "en", false)
	SaveService.load_save("user://test_save.json")
	report.environment = {
		"engine": Engine.get_version_info().string,
		"renderer": RenderingServer.get_current_rendering_method(),
		"headless": DisplayServer.get_name() == "headless",
		"fixed_fps": Engine.physics_ticks_per_second,
		"realtime": args.get("mode", "realtime") != "fixed",
		"os": OS.get_name(),
		"date": Time.get_datetime_string_from_system(),
	}
	var files := Array(DirAccess.get_files_at(SUITES_DIR)).filter(func(f: String) -> bool: return f.ends_with(".gd"))
	files.sort()
	for f in files:
		var sname: String = f.get_basename().trim_prefix("test_")
		if args.has("suite") and not sname in args.suite.split(","):
			continue
		var scr: GDScript = load(SUITES_DIR + "/" + f)
		if scr == null or not scr.can_instantiate():
			printerr("✗ suite %s failed to compile" % sname)
			report.tests.append({"name": sname + ".<compile>", "ok": false, "checks": [{"ok": false, "what": "suite compiles", "detail": f}]})
			continue
		var suite: TestSuite = scr.new()
		suite.name = sname
		suite.runner = self
		suite.world = world
		add_child(suite)
		print("● %s" % sname)
		for m in suite.get_script().get_script_method_list():
			var mname: String = m.name
			if not mname.begins_with("test_"):
				continue
			if args.has("test") and not args.test in mname:
				continue
			_current = "%s.%s" % [sname, mname]
			_frames_in_test = 0
			timeout_frames = TEST_TIMEOUT_FRAMES
			suite._checks = []
			suite._metrics = {}
			var t0 := Time.get_ticks_usec()
			await suite.before_each()
			await suite.call(mname)
			await suite.after_each()
			var ok := suite._checks.size() > 0 and suite._checks.all(func(c: Dictionary) -> bool: return c.ok)
			var entry := {"name": _current, "ok": ok, "ms": (Time.get_ticks_usec() - t0) / 1000.0,
				"checks": suite._checks, "metrics": suite._metrics}
			report.tests.append(entry)
			for k in suite._metrics:
				report.metrics["%s.%s" % [sname, k]] = suite._metrics[k]
			print("  %s %s (%d checks, %.0f ms)" % ["✓" if ok else "✗", mname, suite._checks.size(), entry.ms])
		suite.queue_free()
	_current = ""
	report.summary.wall_ms = Time.get_ticks_msec() - t_start
	_finish()


func _finish() -> void:
	var failed: Array = report.tests.filter(func(t: Dictionary) -> bool: return not t.ok)
	var n_checks := 0
	for t in report.tests:
		n_checks += t.checks.size()
	report.summary.tests = report.tests.size()
	report.summary.failed = failed.size()
	report.summary.checks = n_checks
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tests/output"))
	var out_name: String = _args().get("out", "report")
	var f := FileAccess.open("res://tests/output/%s.json" % out_name, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(report, "  "))
		f.close()
	print("\n%d tests, %d checks, %d failed" % [report.tests.size(), n_checks, failed.size()])
	for t in failed:
		print("  FAILED " + t.name)
	SaveService.path = "user://test_save.json"
	Game.quit_game(mini(failed.size(), 100))
