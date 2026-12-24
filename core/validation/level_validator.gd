class_name LevelValidator
extends RefCounted
## Static validation of level data + stage scenes (docs/LEVEL_PRODUCTION_GUIDE.md §Validate).
## Runs without physics on scenes that are instantiated but never added to the tree, so it can
## sweep hundreds of levels offline. Each finding: {level, stage, code, severity, message}.
## severity "error" blocks a level; "warning" needs a human look. Codes are listed in
## docs/LEVEL_SCHEMA.md §Validation codes.
##
## Usage: var v := LevelValidator.new(); v.validate_level_file(path); v.finish(); v.issues

const ERROR := "error"
const WARNING := "warning"
## Report-only finding (not counted as a warning): the accepted levels 001–010 are frozen, so a
## new stricter check reports on them as INFO and becomes a WARNING from REPORT_ONLY_MAX + 1 on.
const INFO := "info"
const REPORT_ONLY_MAX := 10
const STAGES_PER_LEVEL := 5
const ONE_STAGE_LEVELS: Array[int] = [30, 38]     ## One long stage instead of five (030: owner, 2026-12-22; 038 like its reference): reported, no warning.
const SIMILARITY_WARN := 0.8
## Gameplay HUD footprint in world pt (pause + level chip, stage pips, deaths + restart), measured
## on the 20:9 phone with a small margin. A door or the spawned player under it is unreadable.
const HUD_RECTS: Array[Rect2] = [Rect2(40, 10, 170, 52), Rect2(332, 8, 176, 44), Rect2(690, 10, 115, 52)]
const HUD_EMBERS := Rect2(100, 48, 90, 34)   ## Ember chip under the level chip (stages with embers).
## R3: the reference-room HUD (Sunset Mint, Pencil board 49) in room coords: pause box, stage pips,
## restart box (board x − 152), each with a 6 pt margin. No ember chip in this HUD.
const REF_HUD_RECTS: Array[Rect2] = [Rect2(26, 18, 56, 56), Rect2(550, 24, 196, 44), Rect2(1214, 18, 56, 56)]
## R1.3 (approved 2026-12-14): a trap hole on a baseline (P-S2) stage is at least 2 modules wide.
## The 24 pt collider runs over a 24 pt hole at full speed (suite 24), so a narrower hole would
## read as a hole that does not drop Nib.
const MIN_TRAP_HOLE := 48.0
const MAX_SLOPE := 1.0          ## Rise per pt of a walkable slope: 45° (Player.SLOPE_ANGLE leaves room above it).

var issues: Array[Dictionary] = []
var tuning: PlayerTuning = preload("res://player/player_tuning.tres")
var worlds: Array[WorldDef] = []
var levels_checked := 0
var _hud_flipped := false     ## The stage being checked is shown upside down (Stage.view_flipped): so is its HUD, seen from the room.
var _scrolling: Stage         ## The stage being checked is taller than the screen: its HUD is seen from where the camera stands.
var _ref_hud := false         ## The stage being checked uses the reference-room HUD.
var stages_checked := 0
var _stage_ids := {}          ## id → "lNNN"
var _layouts := {}            ## layout hash → stage id
var _features := {}           ## stage id → PackedStringArray (similarity)


func _init() -> void:
	for f in DirAccess.get_files_at("res://data/worlds"):
		var n := f.trim_suffix(".remap")
		if n.ends_with(".tres"):
			var w := load("res://data/worlds/" + n) as WorldDef
			if w:
				worlds.append(w)


func _add(level: int, stage: String, code: String, severity: String, msg: String) -> void:
	issues.append({"level": level, "stage": stage, "code": code, "severity": severity, "message": msg})


func error_count() -> int:
	return issues.filter(func(i: Dictionary) -> bool: return i.severity == ERROR).size()


func warning_count() -> int:
	return issues.filter(func(i: Dictionary) -> bool: return i.severity == WARNING).size()


func codes() -> PackedStringArray:
	var out := PackedStringArray()
	for i in issues:
		out.append(i.code)
	return out


## ---- entry points ------------------------------------------------------------------------

func validate_dir(dir: String) -> void:
	var files := PackedStringArray()
	for f in DirAccess.get_files_at(dir):
		var n := f.trim_suffix(".remap")
		if n.ends_with(".tres") and n not in files:
			files.append(n)
	files.sort()
	for f in files:
		validate_level_file(dir.path_join(f))


func validate_level_file(path: String) -> void:
	var def := load(path) as LevelDef
	var fname := path.get_file().get_basename()
	if def == null:
		_add(0, "", "SCHEMA_NOT_LEVEL", ERROR, "%s is not a LevelDef" % path)
		return
	if fname != "l%03d" % def.number:
		_add(def.number, "", "SCHEMA_FILENAME", ERROR, "%s holds level %d (expected l%03d.tres)" % [path, def.number, def.number])
	validate_level(def)


func validate_level(def: LevelDef) -> void:
	levels_checked += 1
	var n := def.number
	var v2 := def.schema_version >= 2
	var w := _world_of(n)
	if w == null:
		_add(n, "", "SCHEMA_NO_WORLD", ERROR, "level %d is outside every WorldDef" % n)
	elif w.order != def.world:
		_add(n, "", "SCHEMA_WORLD", ERROR, "level %d says world %d, WorldDefs say %d" % [n, def.world, w.order])
	if def.stages.size() != STAGES_PER_LEVEL:
		_add(n, "", "SCHEMA_STAGE_COUNT", INFO if n in ONE_STAGE_LEVELS and def.stages.size() == 1 else WARNING, "%d stages (guideline is %d)" % [def.stages.size(), STAGES_PER_LEVEL])
	if v2 and def.teaching_goal.strip_edges() == "":
		_add(n, "", "DESIGN_NO_GOAL", ERROR, "schema v2 level needs a teaching_goal")
	for t in def.tags:
		if not GameplayTags.is_known(t):
			_add(n, "", "TAG_UNKNOWN", WARNING, "unknown level tag '%s'" % t)
	for i in def.stages.size():
		var sd := def.stages[i]
		if sd == null:
			_add(n, "s%02d" % (i + 1), "SCHEMA_NULL_STAGE", ERROR, "stage slot %d is empty" % (i + 1))
			continue
		_validate_stage(def, sd, i + 1, v2)


func _world_of(n: int) -> WorldDef:
	for w in worlds:
		if w.contains_level(n):
			return w
	return null


## ---- stage -------------------------------------------------------------------------------

func _validate_stage(def: LevelDef, sd: StageDef, slot: int, v2: bool) -> void:
	stages_checked += 1
	var n := def.number
	var sid := String(sd.id)
	var want_id := "l%03d_s%02d" % [n, slot]
	if sd.index != slot:
		_add(n, sid, "SCHEMA_INDEX", ERROR, "index %d in slot %d" % [sd.index, slot])
	if sid != want_id:
		_add(n, sid, "ID_FORMAT", ERROR, "stage id '%s' (expected %s)" % [sid, want_id])
	if _stage_ids.has(sid):
		_add(n, sid, "ID_DUPLICATE", ERROR, "stage id also used in %s" % _stage_ids[sid])
	_stage_ids[sid] = "l%03d" % n
	if sd.name_key == "":
		_add(n, sid, "SCHEMA_NO_NAME", WARNING, "name_key empty")
	if v2:
		if sd.difficulty < 1 or sd.difficulty > 7:
			_add(n, sid, "DESIGN_DIFFICULTY", ERROR, "difficulty %d (D1..D7 required in v2)" % sd.difficulty)
		if sd.teaching_goal.strip_edges() == "":
			_add(n, sid, "DESIGN_NO_GOAL", ERROR, "teaching_goal empty")
		if sd.solution.is_empty():
			_add(n, sid, "BOT_NO_SOLUTION", ERROR, "no bot solution script")
		if sd.mechanic != &"" and not TrapCatalog.has(sd.mechanic):
			_add(n, sid, "DESIGN_MECHANIC", WARNING, "mechanic '%s' is not a catalogued trap" % sd.mechanic)
	for t in sd.tags:
		if not GameplayTags.is_known(t):
			_add(n, sid, "TAG_UNKNOWN", WARNING, "unknown tag '%s'" % t)
	if sd.scene == "" or not ResourceLoader.exists(sd.scene):
		_add(n, sid, "ASSET_SCENE_MISSING", ERROR, "scene '%s' not found" % sd.scene)
		return
	for dep in ResourceLoader.get_dependencies(sd.scene):
		var dpath := dep.get_slice("::", 2) if dep.contains("::") else dep
		if dpath != "" and not ResourceLoader.exists(dpath):
			_add(n, sid, "ASSET_DEPENDENCY", ERROR, "missing dependency %s" % dpath)
	var packed := load(sd.scene) as PackedScene
	var root := packed.instantiate() if packed else null
	if not (root is Stage):
		_add(n, sid, "SCHEMA_NOT_STAGE", ERROR, "scene root is not a Stage")
		if root:
			root.free()
		return
	var st := root as Stage
	_validate_scene(n, sid, sd, st)
	root.free()


func _validate_scene(n: int, sid: String, sd: StageDef, st: Stage) -> void:
	if String(st.stage_id) != sid:
		_add(n, sid, "ID_SCENE_MISMATCH", ERROR, "scene stage_id '%s'" % st.stage_id)
	if not st.spawn_point.is_equal_approx(sd.spawn):
		_add(n, sid, "SPAWN_MISMATCH", ERROR, "StageDef.spawn %s ≠ Stage.spawn_point %s" % [sd.spawn, st.spawn_point])
	var g := StageGeometry.from_stage(st)
	var world := st.world_rect()
	var tn := stage_tuning(st)
	_ref_hud = st.view_rect.has_area()
	_hud_flipped = st.view_flipped
	_scrolling = st if st.scrolls() else null
	# Spawn
	var sp := st.spawn_point
	if not world.has_point(sp - Vector2(0, 1)):
		_add(n, sid, "SPAWN_OUT_OF_BOUNDS", ERROR, "spawn %s outside the %s world" % [sp, world.size])
	if not g.supported(sp):
		# Batch 14: under a ride (Player.ride) Nib needs no ground
		var ride := g.traps.any(func(t: TrapBase) -> bool: return t.has_method(&"ride_step") and t.has_method(&"ride_reset"))
		_add(n, sid, "SPAWN_NO_GROUND", INFO if ride else ERROR, "nothing to stand on at spawn %s%s" % [sp, " (a ride holds him)" if ride else ""])
	if g.blocked(sp):
		_add(n, sid, "SPAWN_BLOCKED", ERROR, "player collider overlaps a solid at spawn")
	var embers := g.traps.any(func(t: TrapBase) -> bool: return t is Pickup)
	if _under_hud(Rect2(sp.x - 9, sp.y - 33, 18, 33), embers):
		_add(n, sid, "SPAWN_UNDER_HUD", ERROR, "the HUD covers the player at spawn %s" % sp)
	for h in g.hazards:
		if h.grow(6).has_point(sp - Vector2(0, 6)):
			_add(n, sid, "SPAWN_HAZARD", ERROR, "static spikes within 6 pt of spawn")
	# Exits
	if g.exits.is_empty() and g.puppet_exits.is_empty():
		_add(n, sid, "EXIT_MISSING", ERROR, "no ExitDoor / MovingExit / PuppetDoor")
	for e in g.puppet_exits:
		if not world.has_point(e - Vector2(0, 1)):
			_add(n, sid, "EXIT_OUT_OF_BOUNDS", ERROR, "puppet door %s outside the world" % e)
		elif not g.supported(e):
			_add(n, sid, "EXIT_NO_GROUND", ERROR, "puppet door %s is not standing on a surface" % e)
	for e in g.exits:
		if _under_hud(Rect2(e.x - 13, e.y - 40, 26, 40), embers):
			_add(n, sid, "EXIT_UNDER_HUD", ERROR, "the HUD covers the exit door at %s" % e)
		if not world.has_point(e - Vector2(0, 1)):
			_add(n, sid, "EXIT_OUT_OF_BOUNDS", ERROR, "exit %s outside the world" % e)
		elif e in g.hung_exits:           # Batch 11: he has to hang there too; the static model has no walking under a slab
			if not g.hangs_from(e):
				_add(n, sid, "EXIT_NO_GROUND", ERROR, "exit %s does not hang from an underside" % e)
			elif g.blocked(e + Vector2(0, 33), Vector2(18, 33), true):
				_add(n, sid, "EXIT_BLOCKED", ERROR, "exit %s is inside a solid" % e)
			else:
				_add(n, sid, "EXIT_UNREACHABLE", INFO if not sd.solution.is_empty() else ERROR, "exit %s hangs upside down; dynamic: bot-verified (suite 19 plays the solution)" % e)
		elif not g.supported(e) and not e in g.air_exits:
			_add(n, sid, "EXIT_NO_GROUND", ERROR, "exit %s is not standing on a surface" % e)
		elif g.blocked(e, Vector2(18, 33), true):
			_add(n, sid, "EXIT_BLOCKED", ERROR, "exit %s is inside a solid" % e)
		elif not g.reachable(sp, e, tn):
			# Phase 4.3: flight and rides on movers without carry stops are outside the static model; a stage
			# that uses them and has a bot solution (played by suite 19) is reported, not blocked
			var dyn := g.traps.filter(func(t: TrapBase) -> bool: return t.dynamic_reach())
			var names: Array = dyn.map(func(t: TrapBase) -> String: return String(t.name))
			if st is Stage and (st as Stage).wrap_room:
				names.append("wrap_room")     # Phase 4.3: the static model has no room wrap
			if not names.is_empty() and not sd.solution.is_empty():
				_add(n, sid, "EXIT_UNREACHABLE", INFO, "no static jump path to exit %s; dynamic: bot-verified (%s: suite 19 plays the solution)"
						% [e, ", ".join(names)])
			else:
				_add(n, sid, "EXIT_UNREACHABLE", ERROR, "no jump path from spawn to exit %s (static estimate)" % e)
		elif not g.reachable(sp, e, tn, true):
			# Batch 12 (042·1): the way up is a walker's head, which the static model does not know; the bot plays it
			var bot_way := not sd.solution.is_empty() and g.traps.any(func(t: TrapBase) -> bool: return t is Walker and t.dynamic_reach())
			_add(n, sid, "CEILING_REACH", INFO if n <= REPORT_ONLY_MAX or bot_way else WARNING,
					"with ceilings no jump path reaches exit %s (head bonk; dynamic pieces ignored) → bot / Design Gate check" % e)
	if sp.distance_to(g.exits[0] if g.exits.size() > 0 else sp + Vector2(999, 0)) < 48.0:
		# Batch 06 (reference L28 S3, S4): a door that only comes to the start at the end of the stage is meant to
		var comes := g.traps.any(func(t: TrapBase) -> bool: return t is MovingExit and sp.distance_to((t as MovingExit).anchors[0]) >= 48.0)
		_add(n, sid, "EXIT_TOO_CLOSE", INFO if comes else WARNING, "exit within 2 tiles of spawn%s" % (" (a moving door ends there)" if comes else ""))
	# Bounds
	for r in g.solids:
		if not r.intersects(world):
			_add(n, sid, "COLLISION_OUT_OF_BOUNDS", WARNING, "solid %s entirely outside the world" % r)
		if r.size.x <= 0.0 or r.size.y <= 0.0:
			_add(n, sid, "COLLISION_DEGENERATE", ERROR, "solid %s has no area" % r)
	for poly in g.slopes:
		if not RectTerrain.poly_box(poly).intersects(world):
			_add(n, sid, "COLLISION_OUT_OF_BOUNDS", WARNING, "slope %s entirely outside the world" % poly)
		if poly.size() < 3 or SunsetMint.area(poly) < 1.0 or Geometry2D.convex_hull(poly).size() - 1 != poly.size():
			_add(n, sid, "COLLISION_DEGENERATE", ERROR, "slope %s is not a convex polygon with an area" % poly)
			continue
		for e in RectTerrain.slope_edges(poly, true):
			if absf(e[1].y - e[0].y) > MAX_SLOPE * (e[1].x - e[0].x) + 0.01:
				_add(n, sid, "SLOPE_TOO_STEEP", ERROR, "slope top %s: steeper than %.2f, Nib slides off it" % [e, MAX_SLOPE])
	for r in g.triggers:
		if not r.intersects(world):
			_add(n, sid, "TRIGGER_OUT_OF_BOUNDS", ERROR, "trigger %s outside the world" % r)
	_validate_traps(n, sid, sd, st, g)
	# Similarity (§12)
	var h := g.layout_hash()
	if _layouts.has(h):
		_add(n, sid, "DUPLICATE_LAYOUT", ERROR, "same solids/spawn/exit as %s" % _layouts[h])
	else:
		_layouts[h] = sid
	_features[sid] = _feature_set(sd, g)


func _under_hud(r: Rect2, embers := false) -> bool:
	if _scrolling:
		var v := _scrolling.view_at(r.end.y, r.get_center().x)
		r.position -= Vector2(v.position.x - _scrolling.view_rect.position.x, v.position.y)
	if _hud_flipped:
		r.position.y = Stage.ROOM.y - r.end.y
	if _ref_hud:
		return REF_HUD_RECTS.any(func(h: Rect2) -> bool: return h.intersects(r))
	if embers and HUD_EMBERS.intersects(r):
		return true
	return HUD_RECTS.any(func(h: Rect2) -> bool: return h.intersects(r))


## The physics a stage is played with: the official P-S2 baseline once it is normalised, else the
## legacy production tuning (R1.3: no mass application to old layouts).
func stage_tuning(st: Stage) -> PlayerTuning:
	return Stage.BASELINE_TUNING if st.baseline_physics else tuning


## Width of the floor a trap removes (pt), or -1 if it removes none.
static func hole_width(t: TrapBase) -> float:
	if t is CollapsingFloor:
		return (t as CollapsingFloor).segment_rect.size.x
	if t is CollapseWave:
		return (t as CollapseWave).strip_rect.size.x
	if t is ShiftingGap:
		return (t as ShiftingGap).gap_width
	if t is FakeFloor:
		return (t as FakeFloor).tile_rect.size.x
	if t is NervousFloor and (t as NervousFloor).drop:
		return (t as NervousFloor).tile_rect.size.x
	if t is HiddenPlatform and (t as HiddenPlatform).action == HiddenPlatform.Action.VANISH and not (t as HiddenPlatform).one_way:
		return (t as HiddenPlatform).platform_rect.size.x
	return -1.0


func _validate_traps(n: int, sid: String, sd: StageDef, st: Stage, g: StageGeometry) -> void:
	var ids := {}
	var tn := stage_tuning(st)
	for t in g.traps:
		var cat_id := TrapCatalog.id_of(t)
		var label := "%s (%s)" % [t.trap_id, cat_id]
		if not TrapCatalog.has(cat_id):
			_add(n, sid, "TRAP_UNKNOWN", ERROR, "trap node %s is not in TrapCatalog" % t.name)
		if t.trap_id == &"":
			_add(n, sid, "TRAP_NO_ID", ERROR, "trap node %s has no trap_id" % t.name)
		elif ids.has(t.trap_id):
			_add(n, sid, "TRAP_ID_DUPLICATE", ERROR, "trap_id %s used twice" % t.trap_id)
		elif not String(t.trap_id).begins_with(sid):
			_add(n, sid, "TRAP_ID_PREFIX", WARNING, "trap_id %s should start with %s" % [t.trap_id, sid])
		ids[t.trap_id] = t
		var tier: int = TrapCatalog.entry(cat_id).get("min_tier", 1)
		# Conditional exception: an explicitly tagged stage may use the catalog's exception_tier
		# (collapse_wave D2 in L001 s04). The trap's default min tier is not changed.
		var exc: int = TrapCatalog.entry(cat_id).get("exception_tier", tier)
		if "tier_exception" in sd.tags and exc <= sd.difficulty:
			tier = exc
		if sd.difficulty > 0 and tier > sd.difficulty:
			_add(n, sid, "TRAP_TIER", WARNING, "%s is a D%d trap in a D%d stage" % [label, tier, sd.difficulty])
		if t.trigger_delay < 0.0 or t.chain_delay < 0.0:
			_add(n, sid, "TRAP_PARAM", ERROR, "%s negative delay" % label)
		if t.audio_cue != &"" and t.audio_cue != &"none" and not Audio.SFX.has(String(t.audio_cue)):
			_add(n, sid, "TRAP_AUDIO", ERROR, "%s audio_cue '%s' is not an SFX" % [label, t.audio_cue])
		if t is CollapseWave:
			var ws := (t as CollapseWave).wave_speed()
			if not st.baseline_physics and ws >= tn.run_speed:
				_add(n, sid, "WAVE_SPEED", ERROR, "%s wave %.0f pt/s ≥ run speed %.0f (unbeatable)" % [label, ws, tn.run_speed])
			elif st.baseline_physics and ws < tn.run_speed:
				# R1.3 rule: a chase is not slower than the player by default; the bot proves
				# a faster one clears (head start, route), so only a slow chase needs a look.
				_add(n, sid, "CHASE_SLOW", WARNING, "%s wave %.0f pt/s < run speed %.0f: slower than the player" % [label, ws, tn.run_speed])
		if st.baseline_physics:
			var hw := hole_width(t)
			# Body Rule: a stage that makes Nib thin or tiny may use holes only that body falls into.
			if hw > 0.0 and hw < MIN_TRAP_HOLE and not _has_small_body(st):
				_add(n, sid, "TRAP_HOLE_NARROW", ERROR, "%s opens a %.0f pt hole (< %.0f pt, Nib runs over it)" % [label, hw, MIN_TRAP_HOLE])
		if t is DisappearingPlatform and (t as DisappearingPlatform).blink_time < 0.1:
			_add(n, sid, "TELL_TOO_SHORT", ERROR, "%s blink_time < 0.1 s" % label)
		if t is ShiftingGap:
			var sg := t as ShiftingGap
			if sg.gap_to < sg.strip_rect.position.x or sg.gap_to + sg.gap_width > sg.strip_rect.end.x:
				_add(n, sid, "TRAP_PARAM", ERROR, "%s gap_to outside its strip" % label)
		if t is MovingExit and (t as MovingExit).triggers.size() < (t as MovingExit).max_hops() and t.fire_with.is_empty():
			_add(n, sid, "TRAP_PARAM", ERROR, "%s has fewer triggers than hops" % label)
		if t is FakeExit and not (t.get_node_or_null((t as FakeExit).spikes_path) is HiddenSpikes) and not (t as FakeExit).spikes_path.is_empty():
			_add(n, sid, "DEP_MISSING", ERROR, "%s spikes_path does not resolve to HiddenSpikes" % label)
		for pair in [["fire_with", t.fire_with], ["armed_by", t.armed_by], ["cancel_with", t.cancel_with]]:
			var path: NodePath = pair[1]
			if not path.is_empty() and not (t.get_node_or_null(path) is TrapBase):
				_add(n, sid, "DEP_MISSING", ERROR, "%s %s does not resolve to a trap" % [label, pair[0]])
	_check_chain_cycles(n, sid, g.traps)
	# TrapRef manifest (optional): every entry must exist in the scene with valid params.
	for ref in sd.traps:
		if ref == null:
			continue
		var node: TrapBase = ids.get(ref.trap_id)
		if node == null:
			_add(n, sid, "MANIFEST_MISSING", ERROR, "TrapRef %s has no node in the scene" % ref.trap_id)
			continue
		if ref.def_id != TrapCatalog.id_of(node):
			_add(n, sid, "MANIFEST_DEF", ERROR, "TrapRef %s says %s, node is %s" % [ref.trap_id, ref.def_id, TrapCatalog.id_of(node)])
		var probe: TrapBase = (node.get_script() as GDScript).new()
		probe.trap_id = ref.trap_id
		for e in probe.apply_params(ref.params):
			_add(n, sid, "TRAP_PARAM", ERROR, e)
		probe.free()


func _check_chain_cycles(n: int, sid: String, traps: Array[TrapBase]) -> void:
	for t in traps:
		var seen := {}
		var cur: TrapBase = t
		while cur and not cur.fire_with.is_empty():
			if seen.has(cur):
				_add(n, sid, "DEP_CYCLE", ERROR, "fire_with cycle through %s" % t.trap_id)
				return
			seen[cur] = true
			cur = cur.get_node_or_null(cur.fire_with) as TrapBase


## ---- similarity (§12) ---------------------------------------------------------------------

func _feature_set(sd: StageDef, g: StageGeometry) -> PackedStringArray:
	var f := PackedStringArray()
	for t in sd.tags:
		f.append("tag:" + t)
	if sd.mechanic != &"":
		f.append("mech:" + String(sd.mechanic))
	for t in g.traps:
		var k := "trap:" + String(TrapCatalog.id_of(t))
		if k not in f:
			f.append(k)
	return f


static func jaccard(a: PackedStringArray, b: PackedStringArray) -> float:
	if a.is_empty() and b.is_empty():
		return 0.0
	var inter := 0
	for x in a:
		if x in b:
			inter += 1
	return float(inter) / float(a.size() + b.size() - inter)


## Cross-stage checks. Call once after every level has been validated.
func finish() -> void:
	var ids := _features.keys()
	ids.sort()
	for i in ids.size():
		for j in range(i + 1, ids.size()):
			var a: PackedStringArray = _features[ids[i]]
			var b: PackedStringArray = _features[ids[j]]
			if a.size() < 3 or b.size() < 3:
				continue       # untagged v1 stages: too little data to compare
			var s := jaccard(a, b)
			if s >= SIMILARITY_WARN:
				_add(int(String(ids[j]).substr(1, 3)), ids[j], "SIMILAR_STAGE", WARNING,
					"%.0f %% feature overlap with %s" % [s * 100.0, ids[i]])


func report() -> Dictionary:
	return {
		"levels": levels_checked, "stages": stages_checked,
		"errors": error_count(), "warnings": warning_count(), "issues": issues,
	}


## A body_dome that shrinks Nib's width (THIN, TINY) is in the stage.
func _has_small_body(st: Node) -> bool:
	for t in st.find_children("*", "BodyDome", true, false):
		if (t as BodyDome).form in [BodyDome.Form.THIN, BodyDome.Form.TINY]:
			return true
	return false
