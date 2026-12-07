extends Node
## Local progress in user://save.json (schema-versioned, validated, atomic write + .bak recovery).
## Writes happen on stage/level completion, pause, focus loss and quit — never per frame.

signal progress_changed

const SCHEMA_VERSION := 1
const DEFAULT_PATH := "user://save.json"
const MAX_STAGES := 5

var path: String = DEFAULT_PATH
var data: Dictionary = {}
var last_load_source: String = ""   ## "main" | "backup" | "default" (for tests/diagnostics)
var write_count := 0
var _dirty := false


func _ready() -> void:
	load_save()


func default_data() -> Dictionary:
	return {"version": SCHEMA_VERSION, "current_level": 1, "levels": {}, "chests": [], "total_deaths": 0}


func load_save(p: String = "") -> void:
	if p != "":
		path = p
	var d: Variant = _read(path)
	last_load_source = "main"
	if d == null:
		d = _read(path + ".bak")
		last_load_source = "backup"
		if d != null:
			push_warning("SaveService: main save unreadable, recovered from backup")
	if d == null:
		d = default_data()
		last_load_source = "default"
	data = _migrate(_validate(d))
	_dirty = false
	progress_changed.emit()


func _read(p: String) -> Variant:
	if not FileAccess.file_exists(p):
		return null
	var f := FileAccess.open(p, FileAccess.READ)
	if f == null:
		return null
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if not parsed is Dictionary or not parsed.has("version"):
		return null
	return parsed


## Keep only well-formed entries; never crash on a hand-edited or truncated file.
func _validate(d: Dictionary) -> Dictionary:
	var out := default_data()
	out["version"] = int(d.get("version", SCHEMA_VERSION)) if typeof(d.get("version")) in [TYPE_INT, TYPE_FLOAT] else 0
	var cl: Variant = d.get("current_level", 1)
	out["current_level"] = maxi(1, int(cl)) if typeof(cl) in [TYPE_INT, TYPE_FLOAT] else 1
	var td: Variant = d.get("total_deaths", 0)
	out["total_deaths"] = maxi(0, int(td)) if typeof(td) in [TYPE_INT, TYPE_FLOAT] else 0
	var levels: Variant = d.get("levels", {})
	if levels is Dictionary:
		for k in levels:
			if not str(k).is_valid_int() or int(k) < 1 or not levels[k] is Dictionary:
				continue
			var e: Dictionary = levels[k]
			out["levels"][str(int(k))] = {
				"stages_done": clampi(_num(e.get("stages_done"), 0), 0, MAX_STAGES),
				"completed": typeof(e.get("completed")) == TYPE_BOOL and e.get("completed"),
				"deaths": maxi(0, _num(e.get("deaths"), 0)),
				"best_time_ms": maxi(0, _num(e.get("best_time_ms"), 0)),
			}
	var chests: Variant = d.get("chests", [])
	if chests is Array:
		for c in chests:
			if typeof(c) in [TYPE_INT, TYPE_FLOAT]:
				out["chests"].append(int(c))
	return out


func _num(v: Variant, def: int) -> int:
	return int(v) if typeof(v) in [TYPE_INT, TYPE_FLOAT] else def


## Migrations run in order; adding worlds/levels needs none (levels are keyed by global number).
func _migrate(d: Dictionary) -> Dictionary:
	if d["version"] < 1:
		d["version"] = 1   # v0 (pre-release) had the same shape.
	d["version"] = SCHEMA_VERSION
	return d


func save_now() -> bool:
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_error("SaveService: cannot open temp file")
		return false
	f.store_string(JSON.stringify(data, "\t"))
	f.flush()
	f.close()
	var abs_main := ProjectSettings.globalize_path(path)
	var abs_tmp := ProjectSettings.globalize_path(tmp)
	if FileAccess.file_exists(path) and _read(path) != null:
		DirAccess.copy_absolute(abs_main, abs_main + ".bak")
	var err := DirAccess.rename_absolute(abs_tmp, abs_main)
	if err != OK:
		DirAccess.remove_absolute(abs_main)
		err = DirAccess.rename_absolute(abs_tmp, abs_main)
	if err != OK:
		push_error("SaveService: rename failed (%d)" % err)
		return false
	_dirty = false
	write_count += 1
	return true


func flush() -> void:
	if _dirty:
		save_now()


func _entry(n: int) -> Dictionary:
	var k := str(n)
	if not data["levels"].has(k):
		data["levels"][k] = {"stages_done": 0, "completed": false, "deaths": 0, "best_time_ms": 0}
	return data["levels"][k]


func stages_done(n: int) -> int:
	return int(data["levels"].get(str(n), {}).get("stages_done", 0))


func is_completed(n: int) -> bool:
	var v: Variant = data["levels"].get(str(n), {}).get("completed", false)
	return typeof(v) == TYPE_BOOL and v


func deaths(n: int) -> int:
	return int(data["levels"].get(str(n), {}).get("deaths", 0))


## Progress-only unlock rule; content/release availability is WorldRegistry's job.
func is_unlocked(n: int) -> bool:
	return n == 1 or is_completed(n - 1)


## Stage to resume: next unfinished stage, or 1 when replaying a completed level.
func resume_stage(n: int, stage_count: int = MAX_STAGES) -> int:
	if is_completed(n):
		return 1
	return clampi(stages_done(n) + 1, 1, stage_count)


## Deaths are counted in memory and persisted at the next checkpoint (no write per death).
func record_death(n: int) -> void:
	_entry(n)["deaths"] += 1
	data["total_deaths"] += 1
	_dirty = true


func complete_stage(n: int, stage_index: int, stage_count: int) -> void:
	var e := _entry(n)
	if not e["completed"]:
		e["stages_done"] = maxi(int(e["stages_done"]), stage_index)
	if stage_index >= stage_count:
		e["completed"] = true
		e["stages_done"] = stage_count
		data["current_level"] = maxi(int(data["current_level"]), n + 1)
	save_now()
	progress_changed.emit()


func record_time(n: int, ms: int) -> void:
	var e := _entry(n)
	if e["best_time_ms"] == 0 or ms < e["best_time_ms"]:
		e["best_time_ms"] = ms
		_dirty = true


func reset_progress() -> void:
	data = default_data()
	save_now()
	progress_changed.emit()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		flush()
