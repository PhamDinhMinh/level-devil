extends Node
## Local progress in user://save.json (schema-versioned, validated, crash-safe).
## Writes happen on stage/level completion, pause, focus loss and quit — never per frame.
##
## Write path (save_now): serialize → write <path>.tmp → read it back and parse → copy the
## current valid main to <path>.bak (via .bak.tmp, checked) → atomic rename .tmp → main.
## The main file is never deleted: if any step fails the previous main stays as it was, the
## data stays dirty and the next flush retries. Load order: main → .tmp (a complete write that
## crashed before the rename) → .bak → defaults.
## A save written by a NEWER schema is loaded read-only and never overwritten (no silent
## downgrade). A migrated save keeps a one-time copy of the original (<path>.v<N>).

signal progress_changed
signal save_failed(reason: String)

const SCHEMA_VERSION := 3
const DEFAULT_PATH := "user://save.json"
const MAX_STAGES := 5
const MAX_LEVELS_FALLBACK := 200

var path: String = DEFAULT_PATH
var data: Dictionary = {}
var last_load_source: String = ""   ## "main" | "tmp" | "backup" | "default" (tests/diagnostics)
var last_error: String = ""         ## "" after a successful save, else the failing step.
var last_backup_ok := true
var validation_fixes: Array[String] = []   ## What _validate() had to repair on the last load.
var read_only := false              ## Future schema (or failed migration): never written.
var loaded_version := SCHEMA_VERSION
var write_count := 0
var fault := ""                     ## Test-only fault injection: tmp_open | tmp_write | backup | rename.
var _dirty := false
var _premigration_copy_pending := false


func _init() -> void:
	PerfTrace.mark("save_init")


func _ready() -> void:
	var _pt0 := Time.get_ticks_usec()
	_ready_body()
	PerfTrace.span("save_ready", Time.get_ticks_usec() - _pt0)
	PerfTrace.mark("save_ready")


func _ready_body() -> void:
	if PerfTrace.autoplay:   # perf runs never touch the real save
		path = PerfTrace.PERF_SAVE
		for sfx in ["", ".bak", ".tmp"]:
			_remove(path + sfx)
	load_save()


func default_data() -> Dictionary:
	return {"version": SCHEMA_VERSION, "current_level": 1, "levels": {}, "chests": [], "total_deaths": 0}


func default_entry() -> Dictionary:
	return {"stages_done": 0, "completed": false, "deaths": 0, "best_time_ms": 0, "run_ms": 0, "run_valid": false}


func is_dirty() -> bool:
	return _dirty


func load_save(p: String = "") -> void:
	if p != "":
		path = p
	read_only = false
	_premigration_copy_pending = false
	var d: Variant = _read(path)
	last_load_source = "main"
	if d == null:
		d = _read(path + ".tmp")
		last_load_source = "tmp"
	if d == null:
		d = _read(path + ".bak")
		last_load_source = "backup"
	if d == null:
		d = default_data()
		last_load_source = "default"
	if last_load_source in ["tmp", "backup"]:
		push_warning("SaveService: main save unreadable, recovered from %s" % last_load_source)
	_remove(path + ".tmp")
	_remove(path + ".bak.tmp")
	loaded_version = _version_of(d)
	var v := _validate(d)
	if loaded_version > SCHEMA_VERSION:
		read_only = true
		push_warning("SaveService: save schema v%d is newer than v%d; loaded read-only" % [loaded_version, SCHEMA_VERSION])
		data = v
	else:
		var m: Variant = _migrate(v.duplicate(true), loaded_version)
		if m == null:
			read_only = true
			push_error("SaveService: migration from v%d failed; progress kept read-only" % loaded_version)
			data = v
		else:
			data = m
			_premigration_copy_pending = loaded_version < SCHEMA_VERSION and last_load_source != "default"
	data["version"] = SCHEMA_VERSION if not read_only else loaded_version
	_dirty = false
	progress_changed.emit()


func _version_of(d: Dictionary) -> int:
	var v: Variant = d.get("version", 0)
	return int(v) if typeof(v) in [TYPE_INT, TYPE_FLOAT] else 0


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


func _max_levels() -> int:
	var reg := get_node_or_null("/root/WorldRegistry")
	var n: int = reg.total_levels() if reg and reg.has_method("total_levels") else 0
	# Unknown count (registry missing or empty) must never drop saved levels.
	return n if n > 0 else MAX_LEVELS_FALLBACK


## Keep only well-formed entries and make them consistent; never crash on a hand-edited or
## truncated file. Every repair is listed in validation_fixes.
func _validate(d: Dictionary) -> Dictionary:
	validation_fixes = []
	var out := default_data()
	var max_levels := _max_levels()
	var td: Variant = d.get("total_deaths", 0)
	out["total_deaths"] = maxi(0, int(td)) if typeof(td) in [TYPE_INT, TYPE_FLOAT] else 0
	var levels: Variant = d.get("levels", {})
	if levels is Dictionary:
		for k in levels:
			if not str(k).is_valid_int() or int(k) < 1 or int(k) > max_levels or not levels[k] is Dictionary:
				validation_fixes.append("dropped level key %s" % str(k))
				continue
			var e: Dictionary = levels[k]
			var done := clampi(_num(e.get("stages_done"), 0), 0, MAX_STAGES)
			var completed: bool = typeof(e.get("completed")) == TYPE_BOOL and e.get("completed")
			# completed ⇔ all stages done (complete_stage always sets both together).
			if completed and done < MAX_STAGES:
				validation_fixes.append("level %s: completed but stages_done %d → %d" % [k, done, MAX_STAGES])
				done = MAX_STAGES
			elif done >= MAX_STAGES and not completed:
				validation_fixes.append("level %s: %d stages done → completed" % [k, done])
				completed = true
			var rv: Variant = e.get("run_valid", false)
			out["levels"][str(int(k))] = {
				"stages_done": done,
				"completed": completed,
				"deaths": maxi(0, _num(e.get("deaths"), 0)),
				"best_time_ms": maxi(0, _num(e.get("best_time_ms"), 0)),
				"run_ms": maxi(0, _num(e.get("run_ms"), 0)),
				"run_valid": typeof(rv) == TYPE_BOOL and rv and not completed,
			}
	# current_level = first level not completed in the unbroken chain from 1 (the unlock rule).
	var chain := 0
	while out["levels"].has(str(chain + 1)) and out["levels"][str(chain + 1)]["completed"]:
		chain += 1
	var expect := clampi(chain + 1, 1, max_levels)
	var cl: Variant = d.get("current_level", 1)
	if not typeof(cl) in [TYPE_INT, TYPE_FLOAT] or int(cl) != expect:
		validation_fixes.append("current_level %s → %d" % [str(cl), expect])
	out["current_level"] = expect
	var chests: Variant = d.get("chests", [])
	if chests is Array:
		var seen := {}
		for c in chests:
			if typeof(c) in [TYPE_INT, TYPE_FLOAT] and int(c) >= 1 and not seen.has(int(c)):
				seen[int(c)] = true
				out["chests"].append(int(c))
			else:
				validation_fixes.append("dropped chest %s" % str(c))
	return out


func _num(v: Variant, def: int) -> int:
	return int(v) if typeof(v) in [TYPE_INT, TYPE_FLOAT] else def


## Migrations run in order on a copy; null = failed (caller keeps the original read-only).
## Adding worlds/levels needs none (levels are keyed by global number).
func _migrate(d: Dictionary, from: int) -> Variant:
	if fault == "migrate":
		return null
	var v := from
	if v < 1:
		v = 1   # v0 (pre-release) had the same shape as v1.
	if v < 2:
		# v2 adds run_ms / run_valid (active-time run tracking). A v1 run in progress has no
		# recorded time, so it cannot produce a valid best time; the next fresh run can.
		# §17: v1 best times were wall-clock (pauses counted; a resumed run timed only its last
		# stages), so none of them is a valid active-time record and a too-low one would block
		# real records forever. Clear only best_time_ms; stages, completion and deaths stay.
		# The original file is kept as <path>.v1, so this is reversible.
		for k in d["levels"]:
			var e: Dictionary = d["levels"][k]
			e["run_ms"] = 0
			e["run_valid"] = false
			e["best_time_ms"] = 0
		v = 2
	if v < 3:
		# v3 (Phase 4.1, 2026-12-10): Level 001's five prototype stages were replaced by the
		# approved batch 1 design ("The Floor Lies"). A best time or a timed run from the old
		# layout cannot be compared with the new one, so for level 1 only: clear best_time_ms and
		# invalidate a run in progress. Completion, stages done, deaths, unlocks, chests and every
		# other level stay as they are; the pre-migration file is kept as <path>.v2.
		if d["levels"].has("1"):
			var e1: Dictionary = d["levels"]["1"]
			e1["best_time_ms"] = 0
			e1["run_ms"] = 0
			e1["run_valid"] = false
		v = 3
	d["version"] = v
	# Sanity: migration must not lose levels or progress.
	return d if v == SCHEMA_VERSION else null


func save_now() -> bool:
	if read_only:
		return _fail("read_only")
	var text := JSON.stringify(data, "\t")
	var tmp := path + ".tmp"
	# 1. Write the temp file and check every step.
	var f := FileAccess.open(tmp, FileAccess.WRITE) if fault != "tmp_open" else null
	if f == null:
		return _fail("tmp_open")
	var ok := f.store_string(text if fault != "tmp_write" else text.substr(0, text.length() / 2))
	f.flush()
	var werr := f.get_error()
	f.close()
	# 2. Read it back: a short write (disk full) must never replace a good save.
	if not ok or werr != OK or _read(tmp) == null or FileAccess.get_file_as_string(tmp) != text:
		_remove(tmp)
		return _fail("tmp_write")
	# 3. One-time copy of a pre-migration save, then the rolling backup of the current main.
	if _premigration_copy_pending and FileAccess.file_exists(path):
		var pre := "%s.v%d" % [path, loaded_version]
		if not FileAccess.file_exists(pre):
			DirAccess.copy_absolute(_abs(path), _abs(pre))
		_premigration_copy_pending = false
	last_backup_ok = true
	if FileAccess.file_exists(path) and _read(path) != null:
		last_backup_ok = _backup()
		if not last_backup_ok:
			# The main is replaced only by the verified temp file below, so the last valid save
			# is never lost; only the older .bak generation is kept instead of a fresh one.
			push_warning("SaveService: backup copy failed; continuing with verified temp file")
	# 4. Atomic replace. rename() overwrites the destination on Android/macOS/Linux and
	# MoveFileEx(REPLACE_EXISTING) on Windows; the main file is never deleted first.
	var err := DirAccess.rename_absolute(_abs(tmp), _abs(path)) if fault != "rename" else ERR_CANT_CREATE
	if err != OK:
		_remove(tmp)
		return _fail("rename (%d)" % err)
	_dirty = false
	last_error = ""
	write_count += 1
	return true


func _backup() -> bool:
	var bak_tmp := path + ".bak.tmp"
	if fault == "backup":
		return false
	if DirAccess.copy_absolute(_abs(path), _abs(bak_tmp)) != OK or _read(bak_tmp) == null:
		_remove(bak_tmp)
		return false
	if DirAccess.rename_absolute(_abs(bak_tmp), _abs(path + ".bak")) != OK:
		_remove(bak_tmp)
		return false
	return true


func _fail(reason: String) -> bool:
	last_error = reason
	_dirty = true   # keep the change so the next flush retries
	if reason != "read_only":
		push_error("SaveService: save failed at %s" % reason)
	save_failed.emit(reason)
	return false


func _abs(p: String) -> String:
	return ProjectSettings.globalize_path(p)


func _remove(p: String) -> void:
	if FileAccess.file_exists(p):
		DirAccess.remove_absolute(_abs(p))


func flush() -> bool:
	if _dirty:
		return save_now()
	return true


func _entry(n: int) -> Dictionary:
	var k := str(n)
	if not data["levels"].has(k):
		data["levels"][k] = default_entry()
	return data["levels"][k]


func stages_done(n: int) -> int:
	return int(data["levels"].get(str(n), {}).get("stages_done", 0))


func is_completed(n: int) -> bool:
	var v: Variant = data["levels"].get(str(n), {}).get("completed", false)
	return typeof(v) == TYPE_BOOL and v


func deaths(n: int) -> int:
	return int(data["levels"].get(str(n), {}).get("deaths", 0))


func best_time_ms(n: int) -> int:
	return int(data["levels"].get(str(n), {}).get("best_time_ms", 0))


func current_level() -> int:
	return int(data.get("current_level", 1))


## Completed levels in [first, last] (World Overview / map progress chips).
func completed_count(first: int, last: int) -> int:
	var n := 0
	for k in data["levels"]:
		var lv := int(k)
		if lv >= first and lv <= last and is_completed(lv):
			n += 1
	return n


func is_chest_claimed(level: int) -> bool:
	return level in data.get("chests", [])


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


## ---- run time (active gameplay ms; see docs/PHASE_2_1_REVIEW_REPORT.md "Playtime") --------

## Called when a level starts. fresh = the run starts at stage 1 (new or replay): time 0, valid.
## Resuming the saved stage continues the stored time. Any other start (debug stage jump)
## makes the run invalid for Best Time. Returns the run time to continue from.
func begin_run(n: int, first_stage: int) -> int:
	var e := _entry(n)
	if first_stage == 1 and (e["completed"] or int(e["stages_done"]) == 0):
		e["run_ms"] = 0
		e["run_valid"] = true
	elif e["completed"] or first_stage != resume_stage(n):
		e["run_ms"] = 0
		e["run_valid"] = false
	_dirty = true
	return int(e["run_ms"])


## Stores the accumulated run time (in memory; written at the next checkpoint / flush).
func set_run_ms(n: int, ms: int) -> void:
	var e := _entry(n)
	if int(e["run_ms"]) != ms:
		e["run_ms"] = maxi(0, ms)
		_dirty = true


func run_ms(n: int) -> int:
	return int(data["levels"].get(str(n), {}).get("run_ms", 0))


func run_valid(n: int) -> bool:
	return bool(data["levels"].get(str(n), {}).get("run_valid", false))


## Saves a cleared stage exactly once per call. On the last stage the level is completed and,
## if the run is valid, its time is offered as Best Time. Returns true if this call changed
## progress (a duplicate clear of an already-recorded stage returns false).
func complete_stage(n: int, stage_index: int, stage_count: int, time_ms: int = -1) -> bool:
	var e := _entry(n)
	var changed := false
	if time_ms >= 0:
		e["run_ms"] = time_ms
	if not e["completed"] and stage_index > int(e["stages_done"]):
		e["stages_done"] = stage_index
		changed = true
	if stage_index >= stage_count:
		if not e["completed"]:
			changed = true
		e["completed"] = true
		e["stages_done"] = stage_count
		data["current_level"] = clampi(maxi(int(data["current_level"]), n + 1), 1, _max_levels())
		if e["run_valid"] and time_ms > 0:
			record_time(n, time_ms)
		e["run_ms"] = 0
		e["run_valid"] = false
	_dirty = true
	save_now()
	progress_changed.emit()
	return changed


func record_time(n: int, ms: int) -> void:
	var e := _entry(n)
	if ms > 0 and (e["best_time_ms"] == 0 or ms < e["best_time_ms"]):
		e["best_time_ms"] = ms
		_dirty = true


func reset_progress() -> void:
	data = default_data()
	read_only = false
	save_now()
	progress_changed.emit()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		flush()
