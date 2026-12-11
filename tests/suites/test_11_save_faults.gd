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
	for sfx in [".tmp", ".bak", ".bak.tmp", ".v3", ".v2", ".v1", ".v0"]:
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
	eq(int(SaveService.data.version), SaveService.SCHEMA_VERSION, "migrated to current")
	eq(SaveService.best_time_ms(1), 0, "v1 wall-clock best time cleared (§17)")
	check(SaveService.is_completed(1), "completion preserved")
	eq(SaveService.stages_done(2), 2, "in-progress level preserved")
	check(not SaveService.run_valid(2), "v1 run in progress cannot give a Best Time (no recorded time)")
	SaveService.record_death(2)
	check(SaveService.flush(), "first v2 save")
	eq(FileAccess.get_file_as_string(SAVE + ".v1"), v1, "original v1 file kept as .v1")
	eq(int(_disk().version), SaveService.SCHEMA_VERSION, "main now current")


## §17 regression: migration v1 → v2 clears every v1 best time and changes nothing else.
func test_migration_v1_clears_only_best_times() -> void:
	var v1 := '{"version": 1, "current_level": 3, "levels": {"1": {"stages_done": 5, "completed": true, "deaths": 12, "best_time_ms": 900}, "2": {"stages_done": 5, "completed": true, "deaths": 30, "best_time_ms": 245000}, "3": {"stages_done": 3, "completed": false, "deaths": 4, "best_time_ms": 0}}, "chests": [1, 2], "total_deaths": 46}'
	_write(SAVE, v1)
	SaveService.load_save(SAVE)
	eq(SaveService.loaded_version, 1, "loaded v1")
	check(not SaveService.read_only, "migration succeeded")
	var want := {
		"1": {"stages_done": 5, "completed": true, "deaths": 12},
		"2": {"stages_done": 5, "completed": true, "deaths": 30},
		"3": {"stages_done": 3, "completed": false, "deaths": 4},
	}
	for k in want:
		var n := int(k)
		eq(SaveService.stages_done(n), want[k].stages_done, "level %s stages kept" % k)
		eq(SaveService.is_completed(n), want[k].completed, "level %s completion kept" % k)
		eq(SaveService.deaths(n), want[k].deaths, "level %s deaths kept" % k)
		eq(SaveService.best_time_ms(n), 0, "level %s best time cleared" % k)
	eq(int(SaveService.data.total_deaths), 46, "total deaths kept")
	eq(int(SaveService.data.current_level), 3, "current level kept")
	eq(SaveService.data.chests, [1, 2], "chests kept")
	eq(SaveService.data.levels.size(), 3, "no level added or dropped")
	# The too-low v1 value (900 ms) no longer blocks a real record.
	SaveService.record_time(1, 52000)
	eq(SaveService.best_time_ms(1), 52000, "first real run becomes the Best Time")
	check(SaveService.flush(), "first v2 save")
	var disk := _disk()
	eq(int(disk.levels["1"].best_time_ms), 52000, "new record on disk")
	eq(int(disk.levels["2"].best_time_ms), 0, "cleared v1 time stays cleared on disk")
	eq(int(disk.levels["2"].deaths), 30, "deaths on disk")
	eq(FileAccess.get_file_as_string(SAVE + ".v1"), v1, "original v1 times kept in .v1 (reversible)")


## v0 (pre-release) migrates through the same v1 step.
func test_migration_v0_clears_best_times() -> void:
	_write(SAVE, '{"version": 0, "levels": {"1": {"stages_done": 5, "completed": true, "deaths": 3, "best_time_ms": 1200}}}')
	SaveService.load_save(SAVE)
	eq(int(SaveService.data.version), SaveService.SCHEMA_VERSION, "migrated to current")
	eq(SaveService.best_time_ms(1), 0, "v0 best time cleared")
	check(SaveService.is_completed(1), "completion kept")
	eq(SaveService.deaths(1), 3, "deaths kept")


## v2 → v3 (Level 001 layout replaced): only level 1's timing is cleared. Completion, stages,
## deaths, unlocks, chests and every other level's Best Time stay; the v2 file is kept as .v2.
func test_migration_v2_to_v3_level1_layout() -> void:
	var v2 := '{"version": 2, "current_level": 3, "levels": {"1": {"stages_done": 5, "completed": true, "deaths": 9, "best_time_ms": 61000, "run_ms": 0, "run_valid": false}, "2": {"stages_done": 5, "completed": true, "deaths": 2, "best_time_ms": 1500, "run_ms": 0, "run_valid": false}}, "chests": [1], "total_deaths": 11}'
	_write(SAVE, v2)
	SaveService.load_save(SAVE)
	eq(SaveService.loaded_version, 2, "loaded v2")
	check(not SaveService.read_only, "migration succeeded")
	eq(SaveService.best_time_ms(1), 0, "old-layout level 1 Best Time cleared")
	check(SaveService.is_completed(1), "level 1 completion kept")
	eq(SaveService.stages_done(1), 5, "level 1 stages kept")
	eq(SaveService.deaths(1), 9, "level 1 deaths kept")
	eq(SaveService.best_time_ms(2), 1500, "level 2 Best Time kept, even a short one")
	check(SaveService.is_completed(2), "level 2 completion kept")
	eq(int(SaveService.data.current_level), 3, "current level (unlock) kept")
	eq(SaveService.data.chests, [1], "chests kept")
	eq(int(SaveService.data.total_deaths), 11, "total deaths kept")
	SaveService.record_death(3)
	check(SaveService.flush(), "save")
	var disk := _disk()
	eq(int(disk.version), 3, "main now v3")
	eq(int(disk.levels["1"].best_time_ms), 0, "level 1 Best Time cleared on disk")
	eq(int(disk.levels["2"].best_time_ms), 1500, "level 2 Best Time on disk")
	eq(FileAccess.get_file_as_string(SAVE + ".v2"), v2, "original v2 file kept as .v2 (reversible)")


## Regression, old player mid-way through the prototype Level 001 (3 of 5 stages, run timing):
## the player resumes at stage 4 of the new layout, the old run cannot give a Best Time, and the
## next fresh run can.
func test_migration_v2_mid_level1_run() -> void:
	var v2 := '{"version": 2, "current_level": 1, "levels": {"1": {"stages_done": 3, "completed": false, "deaths": 14, "best_time_ms": 0, "run_ms": 41000, "run_valid": true}}, "chests": [], "total_deaths": 14}'
	_write(SAVE, v2)
	SaveService.load_save(SAVE)
	eq(SaveService.stages_done(1), 3, "stages done kept")
	eq(SaveService.resume_stage(1, 5), 4, "resumes at stage 4 of the new layout")
	check(not SaveService.run_valid(1), "old-layout run invalidated")
	eq(SaveService.deaths(1), 14, "deaths kept")
	check(not SaveService.is_completed(1), "not completed")
	eq(SaveService.begin_run(1, 4), 0, "resuming drops the old-layout run time")
	SaveService.complete_stage(1, 4, 5, 9000)
	SaveService.complete_stage(1, 5, 5, 12000)
	check(SaveService.is_completed(1), "finishing the resumed run completes the level")
	eq(SaveService.best_time_ms(1), 0, "the resumed (invalid) run gives no Best Time")
	eq(int(SaveService.data.current_level), 2, "level 2 unlocked")
	SaveService.begin_run(1, 1)
	for i in range(1, 6):
		SaveService.complete_stage(1, i, 5, i * 10000)
	eq(SaveService.best_time_ms(1), 50000, "a fresh run on the new layout records a Best Time")


## A current v3 save is not migrated: its Best Times stay as they are.
func test_v3_save_best_times_untouched() -> void:
	var v3 := '{"version": 3, "current_level": 3, "levels": {"1": {"stages_done": 5, "completed": true, "deaths": 9, "best_time_ms": 61000, "run_ms": 0, "run_valid": false}}, "chests": [], "total_deaths": 9}'
	_write(SAVE, v3)
	SaveService.load_save(SAVE)
	eq(SaveService.best_time_ms(1), 61000, "level 1 Best Time kept")
	SaveService.record_death(2)
	check(SaveService.flush(), "save")
	eq(int(_disk().levels["1"].best_time_ms), 61000, "Best Time on disk")
	check(not FileAccess.file_exists(SAVE + ".v3"), "no pre-migration copy for a v3 save")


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
	_write(SAVE, '{"version": 3, "current_level": 2, "levels": {"1": {"stages_done": 5, "completed": true, "deaths": 57, "best_time_ms": 61000}, "2": {"stages_done": 3, "completed": false, "deaths": 4}}, "chests": [1], "total_deaths": 61}')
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

