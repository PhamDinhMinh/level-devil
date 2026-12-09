extends TestSuite
## Phase 2.1 save hardening: fault injection on every write step, corrupt files, crash during a
## save, future schema, inconsistent data, migration. Uses user://test_save.json only.

const SAVE := "user://test_save.json"


func _write(p: String, text: String) -> void:
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _disk() -> Dictionary:
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	return v if v is Dictionary else {}


func _rm(p: String) -> void:
	if FileAccess.file_exists(p):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


func before_each() -> void:
	SaveService.fault = ""
	for sfx in [".tmp", ".bak", ".bak.tmp", ".v1", ".v0"]:
		_rm(SAVE + sfx)
	await super()


func after_each() -> void:
	SaveService.fault = ""
	SaveService.read_only = false
	await super()


## Writes a good save with 2 stages done, then injects `fault` and tries to save stage 3.
func _good_then_fault(fault: String) -> bool:
	SaveService.complete_stage(1, 1, 5)
	SaveService.complete_stage(1, 2, 5)
	eq(int(_disk().levels["1"].stages_done), 2, "[%s] good save on disk" % fault)
	SaveService.fault = fault
	SaveService.complete_stage(1, 3, 5)
	var ok := SaveService.last_error == ""
	SaveService.fault = ""
	return ok


func _assert_last_good_kept(fault: String) -> void:
	check(SaveService.last_error != "", "[%s] failure reported" % fault, SaveService.last_error)
	check(SaveService.is_dirty(), "[%s] data stays dirty for retry" % fault)
	eq(int(_disk().levels["1"].stages_done), 2, "[%s] last valid save untouched on disk" % fault)
	check(not FileAccess.file_exists(SAVE + ".tmp"), "[%s] no temp file left" % fault)
	eq(SaveService.stages_done(1), 3, "[%s] progress kept in memory" % fault)
	check(SaveService.flush(), "[%s] retry succeeds once storage works" % fault)
	eq(int(_disk().levels["1"].stages_done), 3, "[%s] retry wrote the new progress" % fault)
	check(not SaveService.is_dirty(), "[%s] clean after retry" % fault)


func test_fault_temp_open() -> void:
	_good_then_fault("tmp_open")
	_assert_last_good_kept("tmp_open")


func test_fault_temp_short_write() -> void:
	_good_then_fault("tmp_write")
	_assert_last_good_kept("tmp_write")


func test_fault_rename() -> void:
	_good_then_fault("rename")
	_assert_last_good_kept("rename")


func test_fault_backup_copy() -> void:
	var ok := _good_then_fault("backup")
	check(ok, "backup failure does not block the save (main replaced by a verified temp file)")
	check(not SaveService.last_backup_ok, "backup failure reported")
	eq(int(_disk().levels["1"].stages_done), 3, "new progress on disk")
	var bak: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SAVE + ".bak"))
	eq(int(bak.levels["1"].stages_done), 1, "older backup generation kept intact")


func test_real_storage_failure_temp_is_directory() -> void:
	# Real (not injected) failure: the temp path is occupied by a directory.
	SaveService.complete_stage(1, 1, 5)
	DirAccess.make_dir_absolute(ProjectSettings.globalize_path(SAVE + ".tmp"))
	SaveService.complete_stage(1, 2, 5)
	check(SaveService.last_error != "", "write into a blocked path fails", SaveService.last_error)
	eq(int(_disk().levels["1"].stages_done), 1, "previous save intact")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE + ".tmp"))
	check(SaveService.flush(), "retry after the path is free")
	eq(int(_disk().levels["1"].stages_done), 2, "retry persisted")


func test_main_corrupt_backup_ok() -> void:
	SaveService.complete_stage(1, 1, 5)
	SaveService.complete_stage(1, 2, 5)
	_write(SAVE, "{ broken")
	SaveService.load_save(SAVE)
	eq(SaveService.last_load_source, "backup", "corrupt main → backup")
	eq(SaveService.stages_done(1), 1, "backup progress")


func test_backup_corrupt_main_ok() -> void:
	SaveService.complete_stage(1, 1, 5)
	SaveService.complete_stage(1, 2, 5)
	_write(SAVE + ".bak", "garbage")
	SaveService.load_save(SAVE)
	eq(SaveService.last_load_source, "main", "corrupt backup ignored when main is fine")
	eq(SaveService.stages_done(1), 2, "main progress")
	SaveService.complete_stage(1, 3, 5)
	var bak: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE + ".bak"))
	check(bak is Dictionary and int(bak.levels["1"].stages_done) == 2, "next save repairs the backup")


func test_crash_during_save_partial_temp() -> void:
	# App killed while writing the temp file: a truncated .tmp next to a good main.
	SaveService.complete_stage(1, 1, 5)
	SaveService.complete_stage(1, 2, 5)
	_write(SAVE + ".tmp", '{"version": 2, "levels": {"1": {"stag')
	SaveService.load_save(SAVE)
	eq(SaveService.last_load_source, "main", "partial temp ignored")
	eq(SaveService.stages_done(1), 2, "good main kept")
	check(not FileAccess.file_exists(SAVE + ".tmp"), "stale temp cleaned up on load")


func test_crash_after_temp_before_rename() -> void:
	# App killed after a complete temp write but before the rename, with the main file lost.
	SaveService.complete_stage(1, 1, 5)
	var newer := SaveService.data.duplicate(true)
	newer.levels["1"].stages_done = 3
	_write(SAVE + ".tmp", JSON.stringify(newer))
	_rm(SAVE)
	SaveService.load_save(SAVE)
	eq(SaveService.last_load_source, "tmp", "complete temp recovered")
	eq(SaveService.stages_done(1), 3, "newest progress recovered")


func test_future_schema_not_downgraded() -> void:
	var future := '{"version": 99, "current_level": 3, "levels": {"1": {"stages_done": 5, "completed": true, "deaths": 4}, "2": {"stages_done": 5, "completed": true}}, "new_field": {"x": 1}}'
	_write(SAVE, future)
	SaveService.load_save(SAVE)
	check(SaveService.read_only, "newer schema → read-only")
	check(SaveService.is_completed(1) and SaveService.is_completed(2), "known fields still readable")
	SaveService.complete_stage(3, 1, 5)
	SaveService.record_death(3)
	check(not SaveService.flush(), "saving refused")
	eq(SaveService.last_error, "read_only", "reason = read_only")
	eq(FileAccess.get_file_as_string(SAVE), future, "file byte-identical (no silent downgrade)")


func test_migration_v1_to_v2_keeps_original() -> void:
	var v1 := '{"version": 1, "current_level": 2, "levels": {"1": {"stages_done": 5, "completed": true, "deaths": 7, "best_time_ms": 81000}, "2": {"stages_done": 2, "completed": false, "deaths": 1, "best_time_ms": 0}}, "chests": [], "total_deaths": 8}'
	_write(SAVE, v1)
	SaveService.load_save(SAVE)
	eq(SaveService.loaded_version, 1, "loaded v1")
	eq(int(SaveService.data.version), 2, "migrated to v2")
	eq(SaveService.best_time_ms(1), 81000, "best time preserved")
	eq(SaveService.stages_done(2), 2, "in-progress level preserved")
	check(not SaveService.run_valid(2), "v1 run in progress cannot give a Best Time (no recorded time)")
	SaveService.record_death(2)
	check(SaveService.flush(), "first v2 save")
	eq(FileAccess.get_file_as_string(SAVE + ".v1"), v1, "original v1 file kept as .v1")
	eq(int(_disk().version), 2, "main now v2")


func test_migration_failure_keeps_progress() -> void:
	var v1 := '{"version": 1, "current_level": 2, "levels": {"1": {"stages_done": 5, "completed": true}}}'
	_write(SAVE, v1)
	SaveService.fault = "migrate"
	SaveService.load_save(SAVE)
	SaveService.fault = ""
	check(SaveService.read_only, "failed migration → read-only")
	check(SaveService.is_completed(1), "progress still available in game")
	SaveService.record_death(1)
	SaveService.flush()
	eq(FileAccess.get_file_as_string(SAVE), v1, "original file untouched")


func test_inconsistent_data_repaired() -> void:
	_write(SAVE, '{"version": 2, "current_level": 9, "levels": {"1": {"stages_done": 2, "completed": true}, "2": {"stages_done": 5, "completed": false}, "4": {"stages_done": 5, "completed": true}, "999": {"stages_done": 1}}, "chests": [3, 3, 1, -2, 0, 3, 7.0, "x"]}')
	SaveService.load_save(SAVE)
	eq(SaveService.stages_done(1), 5, "completed ⇒ all stages done")
	check(SaveService.is_completed(2), "5 stages done ⇒ completed")
	eq(int(SaveService.data.current_level), 3, "current_level = first level after the completed chain 1–2")
	check(not SaveService.data.levels.has("999"), "level beyond the registry dropped")
	eq(SaveService.data.chests, [3, 1, 7], "chest ids deduplicated, invalid dropped, order kept")
	check(SaveService.validation_fixes.size() >= 5, "repairs listed", SaveService.validation_fixes)


func test_current_level_never_below_progress() -> void:
	_write(SAVE, '{"version": 2, "current_level": 1, "levels": {"1": {"stages_done": 5, "completed": true}}}')
	SaveService.load_save(SAVE)
	eq(int(SaveService.data.current_level), 2, "current_level raised to match completion")


func test_duplicate_stage_completion_saves_once() -> void:
	SaveService.write_count = 0
	check(SaveService.complete_stage(1, 1, 5), "first clear changes progress")
	check(not SaveService.complete_stage(1, 1, 5), "duplicate clear changes nothing")
	eq(SaveService.stages_done(1), 1, "stages_done 1")
	for i in range(2, 6):
		SaveService.complete_stage(1, i, 5)
	check(not SaveService.complete_stage(1, 5, 5), "duplicate level completion changes nothing")
	eq(int(SaveService.data.current_level), 2, "current level advanced once")


## Found on the Android device: SaveService is an earlier autoload than WorldRegistry, so at boot
## the save was validated against 0 known levels and every level entry was dropped (deaths 57 in
## the file, 0 on screen). Reproduce that boot state: registry not loaded yet.
func test_load_before_registry_ready_keeps_progress() -> void:
	_write(SAVE, '{"version": 2, "current_level": 2, "levels": {"1": {"stages_done": 5, "completed": true, "deaths": 57, "best_time_ms": 61000}, "2": {"stages_done": 3, "completed": false, "deaths": 4}}, "chests": [1], "total_deaths": 61}')
	WorldRegistry.worlds.clear()
	SaveService.load_save(SAVE)
	check(not WorldRegistry.worlds.is_empty(), "registry loaded on demand")
	var dropped := SaveService.validation_fixes.filter(func(f: String) -> bool: return f.begins_with("dropped level"))
	check(dropped.is_empty(), "no level entries dropped", SaveService.validation_fixes)
	eq(SaveService.deaths(1), 57, "level 1 deaths kept")
	check(SaveService.is_completed(1), "level 1 still completed")
	eq(SaveService.stages_done(2), 3, "level 2 progress kept")
	eq(int(SaveService.data.current_level), 2, "current level 2")
	eq(SaveService.best_time_ms(1), 61000, "best time kept")
	check(SaveService.flush(), "save after boot-order load")
	eq(int(_disk().levels["1"].deaths), 57, "file still holds the progress after the next save")

