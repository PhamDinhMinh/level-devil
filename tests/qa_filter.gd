class_name QaFilter
extends RefCounted
## Content filters for the test runner (docs/DEVELOPMENT_ROADMAP.md § QA strategy from Phase 4.2).
##
##   --world=01            levels of World 01 (WorldDef.first_level .. + level_count)
##   --level=006 | 006-010 | 3,7     level numbers or ranges
##   --batch=2             batch N = levels 5N-4 .. 5N
##   --trap=moving_block,control_rule   trap ids (res://traps/<id>.gd)
##
## Several filters narrow each other (AND). A level filter alone also selects the traps those
## levels use, so the trap tests for them run as well.
##
## What a filter may narrow, and nothing else:
##   - stage loops in content suites (validator levels, solution bot, batch stage suites) through
##     `stage_ok()` / `level_ok()`;
##   - trap-named tests in the trap suites (TRAP_SUITES) through `test_ok()`.
## Every other suite, and every trap-suite test that names no trap (reset contracts, zones,
## chains, memory marks, scene memory), always runs in full: a filtered run is the shared-engine
## regression plus the targeted content, never less. `--suite` / `--test` still narrow suites and
## test names exactly as before; with no filter at all the run is the full suite.

const TRAP_SUITES := ["03_traps", "10_trap_stress", "17_trap_engine_v2", "20_engine_foundation"]
const LEVELS_PER_BATCH := 5
## Test-name prefixes that name a trap without its id (matched at the start of the name only,
## so "test_falling_block_…" is not read as a moving block).
const TRAP_ALIASES := {
	"test_block_": &"moving_block",
	"test_rule_": &"control_rule",
	"test_falling_spikes": &"falling_block",
}

var levels: Dictionary = {}       ## level number → true; empty = any level
var traps: Dictionary = {}        ## trap id → true; empty = any trap
var explicit_traps := false
var errors: PackedStringArray = []
var _scene_traps_cache: Dictionary = {}
var _all_traps: PackedStringArray = []


static func from_args(args: Dictionary) -> QaFilter:
	var f := QaFilter.new()
	f._parse(args)
	return f


func active() -> bool:
	return not levels.is_empty() or not traps.is_empty()


func describe() -> String:
	if not active():
		return "none (full run)"
	var parts: PackedStringArray = []
	if not levels.is_empty():
		var ls: Array = levels.keys()
		ls.sort()
		parts.append("levels %s" % ",".join(ls.map(func(n: int) -> String: return "%03d" % n)))
	if not traps.is_empty():
		var ts: Array = traps.keys()
		ts.sort()
		parts.append("traps %s%s" % [",".join(ts), "" if explicit_traps else " (from the levels)"])
	return " · ".join(parts)


## ---- parsing ----------------------------------------------------------------------------

func _parse(args: Dictionary) -> void:
	var sets: Array[Dictionary] = []
	if args.has("world"):
		var s := {}
		for tok in String(args.world).split(",", false):
			var w := _world_by_order(int(tok))
			if w == null:
				errors.append("unknown world '%s'" % tok)
				continue
			for n in range(w.first_level, w.first_level + w.level_count):
				s[n] = true
		sets.append(s)
	if args.has("batch"):
		var s := {}
		for tok in String(args.batch).split(",", false):
			var b := int(tok)
			if b < 1:
				errors.append("bad batch '%s'" % tok)
				continue
			for n in range((b - 1) * LEVELS_PER_BATCH + 1, b * LEVELS_PER_BATCH + 1):
				s[n] = true
		sets.append(s)
	if args.has("level"):
		var s := {}
		for tok in String(args.level).split(",", false):
			if "-" in tok:
				var ab := tok.split("-")
				var a := int(ab[0])
				var b := int(ab[1])
				if a < 1 or b < a:
					errors.append("bad level range '%s'" % tok)
					continue
				for n in range(a, b + 1):
					s[n] = true
			elif int(tok) >= 1:
				s[int(tok)] = true
			else:
				errors.append("bad level '%s'" % tok)
		sets.append(s)
	if not sets.is_empty():
		levels = sets[0]
		for i in range(1, sets.size()):
			var keep := {}
			for n in levels:
				if sets[i].has(n):
					keep[n] = true
			levels = keep
		if levels.is_empty():
			levels = {-1: true}      # filters that intersect to nothing select nothing, not everything
	if args.has("trap"):
		explicit_traps = true
		var known := all_traps()
		for tok in String(args.trap).split(",", false):
			if not tok in known:
				errors.append("unknown trap '%s' (known: %s)" % [tok, ", ".join(known)])
				continue
			traps[StringName(tok)] = true
		if traps.is_empty():
			traps = {&"<none>": true}
	elif not levels.is_empty():
		for n in levels:
			var d: LevelDef = WorldRegistry.level_def(n) if n > 0 else null
			if d == null:
				continue
			for sd in d.stages:
				if sd:
					for t in scene_traps(sd):
						traps[t] = true
		if traps.is_empty():
			traps = {&"<none>": true}


func _world_by_order(order: int) -> WorldDef:
	for w in WorldRegistry.worlds:
		if w.order == order:
			return w
	return null


## ---- queries ----------------------------------------------------------------------------

func level_ok(n: int) -> bool:
	return levels.is_empty() or levels.has(n)


## A stage matches when its level matches and, with an explicit --trap, it uses one of the traps.
## (Traps derived from a level filter never narrow that level's own stages.)
func stage_ok(sd: StageDef) -> bool:
	if sd == null:
		return false
	if not level_ok(level_of(sd)):
		return false
	if not explicit_traps:
		return true
	for t in scene_traps(sd):
		if traps.has(t):
			return true
	return traps.has(sd.mechanic)


## Trap-suite tests: a test that names a trap runs only for selected traps; one that names no
## trap is shared engine and always runs.
func test_ok(suite: String, method: String) -> bool:
	if traps.is_empty() or not suite in TRAP_SUITES:
		return true
	var named := traps_named_by(method)
	if named.is_empty():
		return true
	for t in named:
		if traps.has(t):
			return true
	return false


func traps_named_by(method: String) -> Array[StringName]:
	var out: Array[StringName] = []
	for t in all_traps():
		if t in method:
			out.append(StringName(t))
	for tok in TRAP_ALIASES:
		if method.begins_with(tok) and not TRAP_ALIASES[tok] in out:
			out.append(TRAP_ALIASES[tok])
	return out


static func level_of(sd: StageDef) -> int:
	var id := String(sd.id)
	return int(id.substr(1, 3)) if id.begins_with("l") and id.length() >= 4 else 0


## Trap ids used by a stage scene: the trap scripts it references, plus spikes when present.
func scene_traps(sd: StageDef) -> Array[StringName]:
	if _scene_traps_cache.has(sd.scene):
		return _scene_traps_cache[sd.scene]
	var out: Array[StringName] = []
	var f := FileAccess.open(sd.scene, FileAccess.READ)
	if f:
		var text := f.get_as_text()
		for t in all_traps():
			if ("res://traps/%s.gd" % t) in text:
				out.append(StringName(t))
	_scene_traps_cache[sd.scene] = out
	return out


func all_traps() -> PackedStringArray:
	if _all_traps.is_empty():
		for f in DirAccess.get_files_at("res://traps"):
			if f.ends_with(".gd"):
				_all_traps.append(f.get_basename())
		_all_traps.sort()
	return _all_traps
