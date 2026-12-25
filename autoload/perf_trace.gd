extends Node
## Startup / frame-time instrumentation (Phase 2.1 cold-start investigation). First autoload.
## Always records a few timestamps and the wall time of the first FRAME_CAP frames (cheap:
## one array append per frame), then stops. Prints one "PERF_TRACE {json}" line (logcat on
## Android, stdout on desktop) and writes user://perf_trace.json:
##   - when the autoplay run ends (flag file user://perf_autoplay exists, or --perf-autoplay):
##     boot (splash) → Main Menu → Level 001 Stage 1 → one stage transition → Stage 2, using its own
##     save file (user://perf_save.json) so real progress is never touched;
##   - otherwise REPORT_AFTER_S seconds after start, in debug builds only.
## Debug builds only (autoplay_request(): release builds never read the flag or the argument). If the flag file contains "complete", the autoplay instead starts
## Stage 5 and clears it, then stops on Level Complete: a device visual-QA shortcut to the
## end-of-level screens, still on the perf save. If it contains "r3", the autoplay plays every R3
## stage (World 01 Levels 001–005) through the LevelRunner with the SolutionBot, records per-stage
## frame times and memory, prints one "PERF_R3 {json}" line per stage and writes user://perf_r3.json
## (R3 device performance pass on the OPPO; still on the perf save). If it contains "vis", it shows
## every R3 stage at rest twice, with the trap pieces drawn as before and after the Visual Trap
## Consistency fix, and the fixed stages once more just after their trap fired; each shot is announced
## by a "VIS_SHOT <stage> <look>" line and held VIS_HOLD_S seconds for an adb screencap.
## Phase 4.2.1 M2: "play A[-B] [S[-T]]" is the state-based device replay (tools/android/qa_app.py play):
## the same LevelRunner + SolutionBot pass as r3, frame-synchronised with the game (the bot waits on
## physics frames and game state, never on wall time, so no time stretch is needed), for Levels A..B,
## starting at stage S of A and ending after stage T of B. Each event is one logcat line:
##   QA_EVENT {"ev":"start"|"death"|"clear"|"result", "stage":"009·2", "frame":…, …}  and  QA_DONE <n> <why>.
## Solutions come from res://qa/levels/lNNN.json (QaSpec), which only the QA app build carries, so the
## binary export no longer needs the old temporary project.godot edit. Debug builds only, like r3.
## All times are µs since engine start (Time.get_ticks_usec()).

const FRAME_CAP := 900
const MARK_CAP := 256            ## Marks are kept only until the report (bounded in long sessions).
const SLOW_FRAME_US := 33_334      ## > 2 frames at 60 FPS.
const REPORT_AFTER_S := 10.0
const AUTOPLAY_FLAG := "user://perf_autoplay"
const PERF_SAVE := "user://perf_save.json"

var autoplay := false
var autoplay_mode := "perf"
var marks: Array = []              ## [name, usec, frame]
var spans := {}                    ## name → usec
var frame_us: PackedInt64Array = []
var frame_at: PackedInt64Array = []
var _last := 0
var _reported := false
var _first_draw := false


func _init() -> void:
	var mode := autoplay_request(OS.is_debug_build(), AUTOPLAY_FLAG, OS.get_cmdline_user_args())
	autoplay = mode != ""
	autoplay_mode = mode if autoplay else "perf"
	if mode == "r3" and FileAccess.file_exists(AUTOPLAY_FLAG):
		r3_levels = parse_r3_levels(FileAccess.get_file_as_string(AUTOPLAY_FLAG))
	if (mode == "play" or mode == "open") and FileAccess.file_exists(AUTOPLAY_FLAG):
		play_range = parse_play(FileAccess.get_file_as_string(AUTOPLAY_FLAG))
		r3_levels = range(int(play_range.a), int(play_range.b) + 1)
	mark("perf_trace_init")


## Levels for the "r3" autoplay: "r3" alone → 001–005 (the R3 pass); "r3 A-B" → A..B (e.g. "r3 6-10" for
## Batch 02). Anything unreadable falls back to 001–005.
static func parse_r3_levels(want: String) -> Array:
	var parts := want.strip_edges().split(" ", false)
	if parts.size() >= 2:
		var ab := parts[1].split("-")
		if ab.size() == 2 and ab[0].is_valid_int() and ab[1].is_valid_int():
			var a := int(ab[0])
			var b := int(ab[1])
			if a >= 1 and b >= a:
				return range(a, b + 1)
	return [1, 2, 3, 4, 5]


## "play A[-B] [S[-T]]" → {a, b, first, last}: levels A..B, from stage S of A to stage T of B (1..5).
## Unreadable parts fall back to Level 1, stages 1–5.
static func parse_play(want: String) -> Dictionary:
	var out := {"a": 1, "b": 1, "first": 1, "last": 5}
	var parts := want.strip_edges().split(" ", false)
	if parts.size() >= 2:
		var ab := parts[1].split("-")
		if ab[0].is_valid_int() and int(ab[0]) >= 1:
			out.a = int(ab[0])
			out.b = int(ab[1]) if ab.size() == 2 and ab[1].is_valid_int() and int(ab[1]) >= out.a else out.a
	if parts.size() >= 3:
		var st := parts[2].split("-")
		if st[0].is_valid_int():
			out.first = clampi(int(st[0]), 1, 5)
			out.last = clampi(int(st[1]), out.first, 5) if st.size() == 2 and st[1].is_valid_int() else out.first
	return out


## Which autoplay (if any) is requested. Release builds (debug == false) return "" without even
## reading the flag file: no debug entry point exists in a release build.
static func autoplay_request(debug: bool, flag_path: String, args: PackedStringArray) -> String:
	if not debug:
		return ""
	if FileAccess.file_exists(flag_path):
		var want := FileAccess.get_file_as_string(flag_path).strip_edges()
		if want.begins_with("r3"):
			return "r3"
		if want.begins_with("play"):
			return "play"
		if want.begins_with("open"):
			return "open"   # Batch 05: open a level for a hand play in the QA app (no bot), "open L [S]"
		return want if want in ["complete", "vis"] else "perf"
	if "--perf-r3" in args:
		return "r3"
	return "perf" if "--perf-autoplay" in args else ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = -1000
	RenderingServer.frame_post_draw.connect(_on_post_draw)
	if not autoplay and OS.is_debug_build():
		get_tree().create_timer(REPORT_AFTER_S, true, false, true).timeout.connect(report.bind("timer"))


func mark(n: String) -> void:
	if _reported or marks.size() >= MARK_CAP:
		return
	marks.append([n, Time.get_ticks_usec(), Engine.get_process_frames()])


func span(n: String, usec: int) -> void:
	spans[n] = spans.get(n, 0) + usec


func _on_post_draw() -> void:
	if not _first_draw:
		_first_draw = true
		mark("first_frame_drawn")


func _process(_d: float) -> void:
	var now := Time.get_ticks_usec()
	if _last > 0 and frame_us.size() < FRAME_CAP:
		frame_us.append(now - _last)
		frame_at.append(now)
	if _last > 0 and _r3_on:
		_r3_frames.append(now - _last)
	_last = now


func _mark_before(t: int) -> String:
	var best := "start"
	for m in marks:
		if m[1] <= t:
			best = m[0]
	return best


func summary() -> Dictionary:
	var sorted := Array(frame_us)
	sorted.sort()
	var n := sorted.size()
	var pct := func(p: float) -> float: return sorted[clampi(int(ceil(p * n)) - 1, 0, n - 1)] / 1000.0 if n > 0 else 0.0
	var slow: Array = []
	for i in frame_us.size():
		if frame_us[i] > SLOW_FRAME_US:
			slow.append({"frame_index": i + 1, "ms": frame_us[i] / 1000.0, "at_ms": frame_at[i] / 1000.0,
				"after_mark": _mark_before(frame_at[i] - frame_us[i])})
	var total := 0
	for v in frame_us:
		total += v
	var m := {}
	for mk in marks:
		if not m.has(mk[0]):
			m[mk[0]] = {"ms": mk[1] / 1000.0, "frame": mk[2]}
	var sp := {}
	for k in spans:
		sp[k] = spans[k] / 1000.0
	return {
		"platform": OS.get_name(), "model": OS.get_model_name(), "renderer": RenderingServer.get_current_rendering_method(),
		"debug_build": OS.is_debug_build(), "autoplay": autoplay,
		"marks_ms": m, "spans_ms": sp,
		"frames": n, "avg_fps": (n * 1_000_000.0 / total) if total > 0 else 0.0,
		"p50_ms": pct.call(0.50), "p95_ms": pct.call(0.95), "p99_ms": pct.call(0.99),
		"max_ms": (sorted[-1] / 1000.0) if n > 0 else 0.0,
		"slow_frames": slow,
		"static_mem_mb": Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
		"video_mem_mb": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
		"objects": Performance.get_monitor(Performance.OBJECT_COUNT),
	}


func report(reason: String = "") -> Dictionary:
	if _reported:
		return {}
	mark("report_" + reason)
	_reported = true
	var s := summary()
	var text := JSON.stringify(s)
	print("PERF_TRACE " + text)
	var f := FileAccess.open("user://perf_trace.json", FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(s, "  "))
		f.close()
	return s


## Autoplay driver, called by the Main Menu (or the debug launcher) once it is ready.
func run_autoplay() -> void:
	if not autoplay:
		return
	await get_tree().create_timer(1.0, true, false, true).timeout
	if autoplay_mode == "complete":
		await _autoplay_complete()
		return
	if autoplay_mode == "r3" or autoplay_mode == "play":
		await _autoplay_r3()
		return
	if autoplay_mode == "vis":
		await _autoplay_vis()
		return
	if autoplay_mode == "open":
		_autoplay_open()
		return
	mark("autoplay_play_level")
	Game.play_level(1, 1)
	# Wait for the stage, let it run, then clear it to measure one transition.
	while not get_tree().current_scene is LevelRunner or (get_tree().current_scene as LevelRunner).stage == null:
		await get_tree().process_frame
	var r := get_tree().current_scene as LevelRunner
	await get_tree().create_timer(2.0, true, false, true).timeout
	mark("autoplay_clear_stage1")
	r.stage.cleared.emit(r.stage)
	while r.transitioning or r.stage_index != 2:
		await get_tree().process_frame
	await get_tree().create_timer(2.0, true, false, true).timeout
	report("autoplay")
	if "--perf-quit" in OS.get_cmdline_user_args():
		Game.quit_game()


func _autoplay_complete() -> void:
	Game.play_level(1, 5)
	while not get_tree().current_scene is LevelRunner or (get_tree().current_scene as LevelRunner).stage == null:
		await get_tree().process_frame
	var r := get_tree().current_scene as LevelRunner
	await get_tree().create_timer(1.5, true, false, true).timeout
	r.stage.cleared.emit(r.stage)


## R3 device pass: every stage of Levels 001–005 (or the flag's "r3 A-B" range) played by its solution, frame times per stage.
var _r3_frames: PackedInt64Array = []
var _r3_on := false
var r3_levels: Array = [1, 2, 3, 4, 5]
var play_range := {}   ## "play" mode: {a, b, first, last} (parse_play)


func _qa_event(ev: Dictionary) -> void:
	if autoplay_mode == "play":
		print("QA_EVENT " + JSON.stringify(ev))


func _autoplay_r3() -> void:
	var out: Array = []
	# The perf save starts empty (SaveService wipes it on autoplay): unlock the range on it.
	for prev in range(1, int(r3_levels[0])):
		var pdef := WorldRegistry.level_def(prev)
		SaveService.complete_stage(prev, pdef.stage_count(), pdef.stage_count())
	var play := autoplay_mode == "play"
	if play:
		WorldRegistry.allow_unreleased = true   # Batch 05: the QA replay may play a draft world (Level 021)
	for lv in r3_levels:
		var def := WorldRegistry.level_def(lv)
		var first: int = play_range.first if play and lv == r3_levels[0] else 1
		var last: int = mini(play_range.last, def.stage_count()) if play and lv == r3_levels[-1] else def.stage_count()   # Level 030 has one stage
		if play and first > 1:
			SaveService.complete_stage(lv, first - 1, def.stage_count())   # resume at stage `first`
		Nav.play_level(lv, first)
		for i in range(first, last + 1):
			var tag := "%03d·%d" % [lv, i]
			if not await _r3_wait(func() -> bool:
					var rr := get_tree().current_scene as LevelRunner
					return rr != null and rr.stage != null and rr.stage_index == i, 20.0, tag + " stage load"):
				_r3_finish(out, "timeout " + tag + " stage load")
				return
			var r := get_tree().current_scene as LevelRunner
			if not await _r3_wait(func() -> bool:
					return is_instance_valid(r) and not r.transitioning and r.stage.player.is_active() \
						and r.stage.player.input_enabled, 20.0, tag + " control"):
				_r3_finish(out, "timeout " + tag + " control")
				return
			_r3_frames = PackedInt64Array()
			_r3_on = true
			var f0 := Engine.get_physics_frames()
			var on_death := func(_s: Stage, cause: StringName) -> void:
				_qa_event({"ev": "death", "stage": tag, "cause": String(cause), "frame": Engine.get_physics_frames() - f0,
					"x": snappedf(r.stage.player.global_position.x, 0.1), "y": snappedf(r.stage.player.global_position.y, 0.1)})
			var on_clear := func(_s: Stage) -> void:
				_qa_event({"ev": "clear", "stage": tag, "frame": Engine.get_physics_frames() - f0})
			var st := r.stage
			st.player_died.connect(on_death)
			st.cleared.connect(on_clear)
			var sol := QaSpec.solution(def.stages[i - 1])   # the .tres copy is empty in a binary export
			_qa_event({"ev": "start", "stage": tag, "frame": 0, "lines": sol.size()})
			var bot := SolutionBot.new(get_tree(), r.stage)
			var res := {"cleared": false, "reason": "no solution (qa/levels missing)"}
			if not sol.is_empty():
				res = await bot.run(sol)
			res["deaths"] = bot.deaths      # the ones that were not meant (a stage of several lives: bot.spent, Batch 20)
			_r3_on = false
			if is_instance_valid(st):         # the next stage may already stand here
				st.player_died.disconnect(on_death)
				st.cleared.disconnect(on_clear)
			var row := _r3_row(lv, i, res)
			out.append(row)
			print("PERF_R3 " + JSON.stringify(row))
			_qa_event({"ev": "result", "stage": tag, "cleared": res.get("cleared", false), "deaths": res.get("deaths", 0), "spent": bot.spent,
				"frames": res.get("frames", 0), "reason": res.get("reason", ""), "failed_at": res.get("failed_at", -1),
				"avg_fps": snappedf(row.avg_fps, 0.1)})
			if not res.get("cleared", false):
				r.stage.cleared.emit(r.stage)    # keep the pass going; the row records the failure
		if play and lv == r3_levels[-1] and last < def.stage_count():
			break
		await get_tree().create_timer(3.0, true, false, true).timeout    # Level Complete screen
	_r3_finish(out, "done")


## Waits until cond() is true, at most max_s seconds (real time); false and a PERF_R3_TIMEOUT line on
## timeout, so a stuck autoplay ends with a report instead of waiting forever.
func _r3_wait(cond: Callable, max_s: float, what: String) -> bool:
	var t0 := Time.get_ticks_msec()
	while not cond.call():
		if Time.get_ticks_msec() - t0 > int(max_s * 1000.0):
			var sc := get_tree().current_scene
			print("PERF_R3_TIMEOUT %s scene=%s" % [what, sc.name if sc else "none"])
			return false
		await get_tree().process_frame
	return true


func _r3_finish(out: Array, why: String) -> void:
	var f := FileAccess.open("user://perf_r3.json", FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(out, "  "))
		f.close()
	print("PERF_R3_DONE %d %s" % [out.size(), why])
	if autoplay_mode == "play":
		print("QA_DONE %d %s" % [out.size(), why])
	if "--perf-quit" in OS.get_cmdline_user_args():
		Game.quit_game()


func _r3_row(lv: int, i: int, res: Dictionary) -> Dictionary:
	var sorted := Array(_r3_frames)
	sorted.sort()
	var n := sorted.size()
	var pct := func(p: float) -> float: return sorted[clampi(int(ceil(p * n)) - 1, 0, n - 1)] / 1000.0 if n > 0 else 0.0
	var total := 0
	var slow := 0
	for v in _r3_frames:
		total += v
		if v > SLOW_FRAME_US:
			slow += 1
	return {"stage": "%03d·%d" % [lv, i], "cleared": res.get("cleared", false), "deaths": res.get("deaths", 0),
		"reason": res.get("reason", ""), "failed_at": res.get("failed_at", -1),
		"frames": n, "avg_fps": (n * 1_000_000.0 / total) if total > 0 else 0.0,
		"p50_ms": pct.call(0.5), "p95_ms": pct.call(0.95), "p99_ms": pct.call(0.99),
		"max_ms": (sorted[-1] / 1000.0) if n > 0 else 0.0, "slow_frames": slow,
		"static_mem_mb": Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
		"objects": Performance.get_monitor(Performance.OBJECT_COUNT),
		"nodes": Performance.get_monitor(Performance.OBJECT_NODE_COUNT)}


## Visual Trap Consistency captures ("vis"): Nib stands still at the spawn (no input), the tree is
## paused during each shot so nothing moves. Fired shots: [trap names, seconds after the fire].
const VIS_HOLD_S := 4.0
const VIS_FIRE := {
	"001·4": [["Pillar"], 0.62], "002·4": [["Block"], 0.5], "002·5": [["D1"], 0.3],
	"003·4": [["K1", "K2"], 0.3], "003·5": [["Wall"], 0.75], "004·3": [["Slab"], 0.1],
}


## Batch 05 ("open L [S]", tools/android/qa_app.py open): the QA app opens Level L at stage S for the owner's hand play,
## on the perf save (the QA save is not touched), with a draft world allowed (Level 021, World 02 unreleased). No bot,
## no report. The flag is one-shot: the next launch of the QA app is a normal one.
func _autoplay_open() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(AUTOPLAY_FLAG))
	WorldRegistry.allow_unreleased = true
	var lv := int(play_range.a)
	for prev in range(1, lv):
		var pdef := WorldRegistry.level_def(prev)
		if pdef:
			SaveService.complete_stage(prev, pdef.stage_count(), pdef.stage_count())
	var def := WorldRegistry.level_def(lv)
	var first := int(play_range.first)
	if def and first > 1:
		SaveService.complete_stage(lv, first - 1, def.stage_count())
	Nav.play_level(lv, first)


func _autoplay_vis() -> void:
	for lv in [1, 2, 3, 4, 5]:
		var def := WorldRegistry.level_def(lv)
		Nav.play_level(lv, 1)
		for i in range(1, def.stage_count() + 1):
			var tag := "%03d·%d" % [lv, i]
			if not await _r3_wait(func() -> bool:
					var rr := get_tree().current_scene as LevelRunner
					return rr != null and rr.stage != null and rr.stage_index == i and not rr.transitioning \
						and rr.stage.player.is_active(), 20.0, tag + " stage load"):
				print("VIS_DONE timeout")
				return
			var r := get_tree().current_scene as LevelRunner
			var st := r.stage
			st.player.input_enabled = false
			await get_tree().create_timer(1.0, true, false, true).timeout
			BlockVisual.unlink_stage(st)
			await _vis_shot(tag, "before")
			BlockVisual.relink_stage(st)
			await _vis_shot(tag, "after")
			if VIS_FIRE.has(tag):
				for n: String in VIS_FIRE[tag][0]:
					(st.get_node(n) as TrapBase).fire()
				await get_tree().create_timer(float(VIS_FIRE[tag][1]), true, false, true).timeout
				await _vis_shot(tag, "fired")
			st.cleared.emit(st)
		await get_tree().create_timer(3.0, true, false, true).timeout
	print("VIS_DONE ok")


func _vis_shot(tag: String, look: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().paused = true
	await RenderingServer.frame_post_draw
	print("VIS_SHOT %s %s" % [tag, look])
	await get_tree().create_timer(VIS_HOLD_S, true, false, true).timeout
	get_tree().paused = false

