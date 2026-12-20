extends Node
## Worlds and levels from data resources. No hard cap: totals come from the WorldDefs present.
## A level is PLAYABLE only if: its world exists and is released, a LevelDef exists, every stage
## scene exists, and progress has unlocked it. Unplayable levels never load a scene.

const WORLDS_DIR := "res://data/worlds"
const LEVELS_DIR := "res://data/levels"

var worlds: Array[WorldDef] = []
var _level_cache := {}
var _map := {}             ## MapData.load_all() result, parsed on first use.
## Batch 05: true only in the QA app's device replay (PerfTrace "play" autoplay): a level of a world that is not
## released yet (a Design Gate draft such as Level 021) can then be played by the SolutionBot. Never set by the game.
var allow_unreleased := false


func _init() -> void:
	PerfTrace.mark("world_registry_init")


func _ready() -> void:
	var _pt0 := Time.get_ticks_usec()
	_ready_body()
	PerfTrace.span("world_registry_ready", Time.get_ticks_usec() - _pt0)
	PerfTrace.mark("world_registry_ready")


func _ready_body() -> void:
	reload()


func reload() -> void:
	worlds.clear()
	_level_cache.clear()
	for file in _list(WORLDS_DIR):
		var w := load(WORLDS_DIR + "/" + file) as WorldDef
		if w:
			worlds.append(w)
	worlds.sort_custom(func(a: WorldDef, b: WorldDef) -> bool: return a.order < b.order)


func _list(dir: String) -> PackedStringArray:
	var out := PackedStringArray()
	for f in DirAccess.get_files_at(dir):
		var name := f.trim_suffix(".remap")   # exported builds list converted resources as *.remap
		if name.ends_with(".tres") or name.ends_with(".res"):
			if name not in out:
				out.append(name)
	out.sort()
	return out


func total_levels() -> int:
	# SaveService (an earlier autoload) validates the save before this node's _ready runs.
	# Load on demand so the count is never 0 just because of autoload order.
	if worlds.is_empty():
		reload()
	var n := 0
	for w in worlds:
		n += w.level_count
	return n


func world_of_level(n: int) -> WorldDef:
	for w in worlds:
		if w.contains_level(n):
			return w
	return null


func level_def(n: int) -> LevelDef:
	if _level_cache.has(n):
		return _level_cache[n]
	var p := "%s/l%03d.tres" % [LEVELS_DIR, n]
	var def: LevelDef = null
	if ResourceLoader.exists(p):
		def = load(p) as LevelDef
	_level_cache[n] = def
	return def


func has_content(n: int) -> bool:
	var def := level_def(n)
	return def != null and def.has_content()


func is_released(n: int) -> bool:
	var w := world_of_level(n)
	return w != null and (w.released or allow_unreleased)


func status(n: int) -> Dictionary:
	return {
		"exists": world_of_level(n) != null,
		"released": is_released(n),
		"has_content": has_content(n),
		"unlocked": SaveService.is_unlocked(n),
		"completed": SaveService.is_completed(n),
		"playable": is_playable(n),
	}


func is_playable(n: int) -> bool:
	return is_released(n) and has_content(n) and SaveService.is_unlocked(n)


## ---- Adventure Map data ------------------------------------------------------------------

func map_data() -> Dictionary:
	if _map.is_empty():
		_map = MapData.load_all()
	return _map


func map_world(order: int) -> Dictionary:
	return map_data().get("worlds", {}).get(order, {})


func world_by_order(order: int) -> WorldDef:
	for w in worlds:
		if w.order == order:
			return w
	return null


func world_count() -> int:
	return worlds.size()
