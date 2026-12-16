extends Node
## Test runner. Usage:
##   godot --headless --path . res://tests/test_main.tscn --fixed-fps 60 [-- options]
## Without --fixed-fps the run is real time and wall-clock timings (respawn, stress) are meaningful.
##
## Options (all optional; with none of them the run is the full suite, as before):
##   --suite=physics,traps        only these suites (exact names without "test_")
##   --test=apex                  only test methods whose name contains this text
##   --scope=stage|level|batch    Phase 4.2.1 QA scopes (tests/qa_filter.gd); stage/level need --level,
##                                --stage=2,3 narrows to stages; --shared=0 skips shared suites (passed by
##                                tools/qa_scope.py only when git shows no shared file changed); batch = full
##   --world=01 --level=006-010 --batch=2 --trap=moving_block   content filters (tests/qa_filter.gd):
##                                they narrow stage loops and trap-named tests; every other suite
##                                and every shared-engine test still runs in full
##   --list=1                     print the plan (suites, tests, filter) and exit without running
##   --time-limit=SECONDS         stop cleanly after this wall time: the running test is TIMEOUT,
##                                the rest NOT RUN, and the report is still written
##   --out=NAME                   report name (default "report")
##
## Report: tests/output/<out>.json. Every planned test has one status:
##   pass · fail · skip (TestSuite.skip(), or a content filter excluded it) · timeout · not_run
## plus per-test and per-suite wall time, and SLOW / LONG warnings against the last full run of the
## same mode (tests/output/timing_<mode>.json, updated by complete, unfiltered, green runs only).
## While running, tests/output/<out>.progress.json names the test in progress.
## Exit code = fail + timeout (capped at 100), +1 if any test was not run.

const SUITES_DIR := "res://tests/suites"
const OUT_DIR := "res://tests/output"
const TEST_TIMEOUT_FRAMES := 60 * 120
## Slow-test warnings (docs/DEVELOPMENT_ROADMAP.md § QA strategy).
const SLOW_RATIO := 1.5
const SLOW_TEST_MIN_EXTRA_MS := 2000.0
const SLOW_SUITE_MIN_EXTRA_MS := 5000.0
const LONG_TEST_FIXED_MS := 120000.0
const LONG_SUITE_FIXED_MS := 600000.0
const FILTER_ARGS := ["suite", "test", "world", "level", "batch", "trap", "soak", "stage", "shared"]

var world: Node
var filter: QaFilter
var report := {"tests": [], "metrics": {}, "summary": {}, "suites": {}, "warnings": []}
var timeout_frames := TEST_TIMEOUT_FRAMES   ## A long test (stress) may raise it for itself.
var _frames_in_test := 0
var _current := ""
var _current_suite := ""
var _plan: Array = []          ## [{suite, test, file}] in run order
var _done: Dictionary = {}     ## "suite.test" → true once it has a status
var _t_start := 0
var _time_limit_ms := 0
var _finished := false
var _out := "report"
var _realtime := false
var _test_t0 := 0
var _suite_start := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	world = Node2D.new()
	world.name = "World"
	add_child(world)
	_run.call_deferred()


func _physics_process(_d: float) -> void:
	_frames_in_test += 1
	if _current == "" or _finished:
		return
	if _frames_in_test > timeout_frames:
		_timeout("per-test limit of %d frames" % timeout_frames)
	elif _time_limit_ms > 0 and Time.get_ticks_msec() - _t_start > _time_limit_ms:
		_timeout("run time limit of %d s" % (_time_limit_ms / 1000))


func _timeout(why: String) -> void:
	printerr("TIMEOUT in %s (%s)" % [_current, why])
	_record(_current_suite, _current, "timeout", [{"ok": false, "what": "timeout", "detail": why}], {},
		float(Time.get_ticks_msec() - _test_t0), why)
	_suite_time(_current_suite, Time.get_ticks_msec() - _suite_start)
	_current = ""      # report the timeout once; the stuck coroutine is abandoned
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
	_t_start = Time.get_ticks_msec()
	_out = args.get("out", "report")
	_realtime = args.get("mode", "realtime") != "fixed"
	_time_limit_ms = int(float(args.get("time-limit", "0")) * 1000.0)
	filter = QaFilter.from_args(args)
	if not filter.errors.is_empty():
		for e in filter.errors:
			printerr("filter: " + e)
		Game.quit_game(2)
		return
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
		"realtime": _realtime,
		"os": OS.get_name(),
		"date": Time.get_datetime_string_from_system(),
		"args": OS.get_cmdline_user_args(),
		"filter": filter.describe(),
	}
	var scripts := _build_plan(args)
	if args.has("list"):
		_print_plan()
		Game.quit_game(0)
		return
	print("filter: %s · %d tests planned" % [filter.describe(), _plan.size()])
	var i := 0
	while i < _plan.size() and not _finished:
		var sname: String = _plan[i].suite
		var why_out := filter.scope_skip_reason(sname)
		if why_out != "":
			print("● %s  [%s]" % [sname, why_out])
			while i < _plan.size() and _plan[i].suite == sname:
				_record(sname, "%s.%s" % [sname, _plan[i].test], "skip", [], {}, 0.0, why_out)
				i += 1
			_suite_time(sname, 0)
			continue
		var scr: GDScript = scripts[sname]
		var suite: TestSuite = scr.new()
		suite.name = sname
		suite.runner = self
		suite.world = world
		add_child(suite)
		print("● %s" % sname)
		_suite_start = Time.get_ticks_msec()
		while i < _plan.size() and _plan[i].suite == sname and not _finished:
			var mname: String = _plan[i].test
			i += 1
			if not filter.test_ok(sname, mname):
				_record(sname, "%s.%s" % [sname, mname], "skip", [], {}, 0.0, "filter: trap not selected")
				print("  - %s (skipped by filter)" % mname)
				continue
			_current = "%s.%s" % [sname, mname]
			_current_suite = sname
			_write_progress(_current)
			_frames_in_test = 0
			timeout_frames = TEST_TIMEOUT_FRAMES
			suite._checks = []
			suite._metrics = {}
			suite._skip_reason = ""
			_test_t0 = Time.get_ticks_msec()
			var t0 := Time.get_ticks_usec()
			await suite.before_each()
			await suite.call(mname)
			await suite.after_each()
			if _finished:
				break
			var ms := (Time.get_ticks_usec() - t0) / 1000.0
			var checks: Array = suite._checks
			var all_ok := checks.all(func(c: Dictionary) -> bool: return c.ok)
			var status := "pass"
			var reason := ""
			if not all_ok:
				status = "fail"
			elif suite._skip_reason != "":
				status = "skip"
				reason = suite._skip_reason
			elif checks.is_empty():
				if filter.active():
					status = "skip"
					reason = "filter: nothing matched"
				else:
					status = "fail"
					reason = "no checks recorded"
			_record(sname, _current, status, checks, suite._metrics, ms, reason)
			for k in suite._metrics:
				report.metrics["%s.%s" % [sname, k]] = suite._metrics[k]
			var mark: String = {"pass": "✓", "fail": "✗", "skip": "-"}[status]
			print("  %s %s (%d checks, %.0f ms)%s" % [mark, mname, checks.size(), ms, "" if reason == "" else "  [%s]" % reason])
		_current = ""
		if not _finished:
			_suite_time(sname, Time.get_ticks_msec() - _suite_start)
		suite.queue_free()
	if not _finished:
		_finish()


## Loads every selected suite once and lists its test methods in declaration order.
func _build_plan(args: Dictionary) -> Dictionary:
	var scripts := {}
	var files := Array(DirAccess.get_files_at(SUITES_DIR)).filter(func(f: String) -> bool: return f.ends_with(".gd"))
	files.sort()
	for f in files:
		var sname: String = f.get_basename().trim_prefix("test_")
		if args.has("suite") and not sname in args.suite.split(","):
			continue
		var scr: GDScript = load(SUITES_DIR + "/" + f)
		if scr == null or not scr.can_instantiate():
			printerr("✗ suite %s failed to compile" % sname)
			_record(sname, sname + ".<compile>", "fail", [{"ok": false, "what": "suite compiles", "detail": f}], {}, 0.0, "compile error")
			continue
		scripts[sname] = scr
		for m in scr.get_script_method_list():
			var mname: String = m.name
			if not mname.begins_with("test_"):
				continue
			if args.has("test") and not args.test in mname:
				continue
			if _plan.any(func(p: Dictionary) -> bool: return p.suite == sname and p.test == mname):
				continue
			_plan.append({"suite": sname, "test": mname})
	return scripts


func _print_plan() -> void:
	print("filter: %s" % filter.describe())
	if filter.active():
		var ls: Array = filter.levels.keys()
		ls.sort()
		for n in ls:
			var d: LevelDef = WorldRegistry.level_def(n) if n > 0 else null
			if d == null:
				print("  level %03d: no content" % n)
				continue
			var ids: PackedStringArray = []
			for sd in d.stages:
				if filter.stage_ok(sd):
					ids.append(String(sd.id))
			print("  level %03d: %s" % [n, ", ".join(ids) if not ids.is_empty() else "no stage matches"])
	var cur := ""
	for p in _plan:
		if p.suite != cur:
			cur = p.suite
			print("● %s" % cur)
		print("  %s %s" % ["·" if filter.test_ok(p.suite, p.test) and filter.suite_in_scope(p.suite) else "- (skipped by filter/scope)", p.test])
	print("%d tests planned" % _plan.size())


func _record(sname: String, full: String, status: String, checks: Array, metrics: Dictionary, ms: float, reason: String) -> void:
	_done[full] = true
	var entry := {"name": full, "suite": sname, "status": status, "ok": status in ["pass", "skip"],
		"ms": ms, "checks": checks, "metrics": metrics}
	if reason != "":
		entry["reason"] = reason
	report.tests.append(entry)


func _suite_time(sname: String, ms: int) -> void:
	if not report.suites.has(sname):
		report.suites[sname] = {}
	report.suites[sname]["ms"] = ms


func _write_progress(running: String) -> void:
	var f := FileAccess.open("%s/%s.progress.json" % [OUT_DIR, _out], FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"running": running, "done": _done.size(), "planned": _plan.size(),
			"elapsed_ms": Time.get_ticks_msec() - _t_start}))
		f.close()


func _finish() -> void:
	if _finished:
		return
	_finished = true
	# Everything planned that never got a status was not run.
	for p in _plan:
		var full := "%s.%s" % [p.suite, p.test]
		if not _done.has(full):
			_record(p.suite, full, "not_run", [], {}, 0.0, "run stopped before this test")
	var counts := {"pass": 0, "fail": 0, "skip": 0, "timeout": 0, "not_run": 0}
	var n_checks := 0
	for t in report.tests:
		counts[t.status] += 1
		n_checks += t.checks.size()
		var s: String = t.suite
		if not report.suites.has(s):
			report.suites[s] = {}
		var row: Dictionary = report.suites[s]
		row[t.status] = int(row.get(t.status, 0)) + 1
		row["tests"] = int(row.get("tests", 0)) + 1
		row["checks"] = int(row.get("checks", 0)) + t.checks.size()
		if not row.has("ms"):
			row["ms"] = 0
	report.summary.tests = report.tests.size()
	report.summary.checks = n_checks
	report.summary.failed = counts.fail + counts.timeout
	for k in counts:
		report.summary[k] = counts[k]
	report.summary.complete = counts.not_run == 0 and counts.timeout == 0
	report.summary.wall_ms = Time.get_ticks_msec() - _t_start
	var scope: PackedStringArray = []
	var a := _args()
	if a.has("suite"):
		scope.append("suites " + String(a.suite))
	if a.has("test"):
		scope.append("tests *%s*" % a.test)
	if filter and filter.scope != "":
		scope.append("scope=%s%s" % [filter.scope, " shared=0" if filter.shared_off else ""])
	if filter and filter.active():
		scope.append(filter.describe())
	report.summary.filter = " · ".join(scope) if not scope.is_empty() else "none (full run)"
	report.summary.scope = filter.scope if filter and filter.scope != "" else ("batch" if scope.is_empty() else "filtered")
	_timing_warnings()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var f := FileAccess.open("%s/%s.json" % [OUT_DIR, _out], FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(report, "  "))
		f.close()
	if FileAccess.file_exists("%s/%s.progress.json" % [OUT_DIR, _out]):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("%s/%s.progress.json" % [OUT_DIR, _out]))
	_print_summary(counts, n_checks)
	SaveService.path = "user://test_save.json"
	Game.quit_game(mini(counts.fail + counts.timeout, 100) + (1 if counts.not_run > 0 else 0))


func _print_summary(counts: Dictionary, n_checks: int) -> void:
	print("\nSuite times:")
	var names: Array = report.suites.keys()
	names.sort()
	for s in names:
		var r: Dictionary = report.suites[s]
		var parts: PackedStringArray = []
		for k in ["pass", "fail", "skip", "timeout", "not_run"]:
			if int(r.get(k, 0)) > 0:
				parts.append("%d %s" % [r[k], k.to_upper().replace("_", " ")])
		print("  %-24s %8.1f s  %s" % [s, float(r.ms) / 1000.0, ", ".join(parts)])
	for w in report.warnings:
		print("  WARNING " + w)
	# The historic line first (tools and docs read it), then the status breakdown.
	print("\n%d tests, %d checks, %d failed" % [report.tests.size(), n_checks, counts.fail + counts.timeout])
	print("PASS %d · FAIL %d · SKIP %d · TIMEOUT %d · NOT RUN %d · %.1f s%s" % [counts.pass, counts.fail,
		counts.skip, counts.timeout, counts.not_run, float(report.summary.wall_ms) / 1000.0,
		"" if report.summary.complete else " · INCOMPLETE"])
	for t in report.tests:
		if t.status in ["fail", "timeout"]:
			print("  %s %s" % ["FAILED" if t.status == "fail" else "TIMEOUT", t.name])


## SLOW: much slower than the last full green run of the same mode. LONG: over the absolute
## fixed-step budget. The baseline is only replaced by complete, unfiltered, green runs.
func _timing_warnings() -> void:
	var path := "%s/timing_%s.json" % [OUT_DIR, "realtime" if _realtime else "fixed"]
	var base := {}
	if FileAccess.file_exists(path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Dictionary:
			base = parsed
	var bt: Dictionary = base.get("tests", {})
	var bs: Dictionary = base.get("suites", {})
	var args := _args()
	for t in report.tests:
		if t.status != "pass" and t.status != "fail":
			continue
		var ms: float = t.ms
		if bt.has(t.name):
			var b := float(bt[t.name])
			if ms > maxf(b * SLOW_RATIO, b + SLOW_TEST_MIN_EXTRA_MS):
				report.warnings.append("SLOW test %s: %.1f s (last full run %.1f s)" % [t.name, ms / 1000.0, b / 1000.0])
		if not _realtime and ms > LONG_TEST_FIXED_MS and not args.has("soak"):
			report.warnings.append("LONG test %s: %.1f s in fixed step (budget %.0f s)" % [t.name, ms / 1000.0, LONG_TEST_FIXED_MS / 1000.0])
	for s in report.suites:
		var ms := float(report.suites[s].get("ms", 0))
		if bs.has(s):
			var b := float(bs[s])
			if ms > maxf(b * SLOW_RATIO, b + SLOW_SUITE_MIN_EXTRA_MS):
				report.warnings.append("SLOW suite %s: %.1f s (last full run %.1f s)" % [s, ms / 1000.0, b / 1000.0])
		if not _realtime and ms > LONG_SUITE_FIXED_MS and not args.has("soak"):
			report.warnings.append("LONG suite %s: %.1f s in fixed step (budget %.0f s)" % [s, ms / 1000.0, LONG_SUITE_FIXED_MS / 1000.0])
	var full := FILTER_ARGS.all(func(k: String) -> bool: return not args.has(k))
	report.summary.timing_baseline_updated = false
	if full and report.summary.complete and report.summary.failed == 0:
		var nt := {}
		for t in report.tests:
			if t.status == "pass":
				nt[t.name] = t.ms
		var ns := {}
		for s in report.suites:
			ns[s] = report.suites[s].get("ms", 0)
		var f := FileAccess.open(path, FileAccess.WRITE)
		if f:
			f.store_string(JSON.stringify({"date": report.environment.date, "tests": nt, "suites": ns}, "  "))
			f.close()
			report.summary.timing_baseline_updated = true
