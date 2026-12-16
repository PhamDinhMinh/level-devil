class_name QaSpec
extends RefCounted
## QA data generated from the stage specs (Phase 4.2.1 M1): res://qa/levels/lNNN.json, written by
## tools/levels/build_batch01.py next to the .tscn / .tres. It holds each stage's solution, its wrong
## routes (each must die) and its R/A mapping. qa/ is debug/QA data: the Android preset excludes it and
## only the QA app build (tools/android/qa_app.py) ships it. Release builds never read it.

const DIR := "res://qa/levels"

static var _cache := {}


## The whole file of level n, or {} when there is none.
static func level(n: int) -> Dictionary:
	if _cache.has(n):
		return _cache[n]
	var path := "%s/l%03d.json" % [DIR, n]
	var out := {}
	if FileAccess.file_exists(path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Dictionary:
			out = parsed
	_cache[n] = out
	return out


## The entry of one stage ("l009_s02"), or {}.
static func stage(id: String) -> Dictionary:
	if not id.begins_with("l") or id.length() < 8:
		return {}
	for st in level(int(id.substr(1, 3))).get("stages", []):
		if st.get("id", "") == id:
			return st
	return {}


static func wrong_routes(id: String) -> Array:
	return stage(id).get("wrong", [])


## The stage's solution: StageDef.solution when the resource still has it, else the QA file (the
## binary export empties PackedStringArrays in .tres files, W01-018).
static func solution(sd: StageDef) -> PackedStringArray:
	if sd and not sd.solution.is_empty():
		return sd.solution
	return PackedStringArray(stage(String(sd.id)).get("solution", [])) if sd else PackedStringArray()
