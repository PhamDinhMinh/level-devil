class_name DifficultyEstimator
extends RefCounted
## Rough D1..D7 estimate from measurable features (docs/DIFFICULTY_SYSTEM.md §Estimator). It is a
## sanity check on the designer's rating, not a replacement: the bot suite warns when the declared
## difficulty and the estimate differ by 2 or more tiers.

const REACTIVE_TAGS := ["reactive", "relocate", "chase", "pressure", "chain"]
## Traps that cannot hurt (the tutorial dip) are a wink, not a threat: not counted as a trap type.
const HARMLESS_TAGS := ["harmless", "fake_danger"]


## window_frames: narrowest timing window of the solution (frames at 60 fps, -1 = unknown).
## chained: dangerous trap instances linked by fire_with (source or target), see chained_threats().
## controls: control-rule changes the player must track, see control_changes().
## reads: traps whose trigger reads what the player does (see reads_player()).
static func estimate(sd: StageDef, trap_ids: Array, window_frames: int, chained := 0, controls := 0, reads := 0) -> Dictionary:
	var score := 1
	var why: Array[String] = []
	var distinct := {}
	for id in trap_ids:
		if not TrapCatalog.tags_of(id).any(func(t: String) -> bool: return t in HARMLESS_TAGS):
			distinct[id] = true
	if distinct.size() >= 2:
		score += mini(distinct.size() - 1, 2)
		why.append("%d trap types" % distinct.size())
	var reactive := false
	for id in distinct:
		for t in TrapCatalog.tags_of(id):
			if t in REACTIVE_TAGS:
				reactive = true
	if reactive:
		score += 1
		why.append("reactive/relocating trap")
	var jumps := 0
	for line in sd.solution:
		var op := line.strip_edges().get_slice(" ", 0)
		if op == "hop" or op == "jump":
			jumps += 1
	if jumps >= 4:
		score += 1
		why.append("%d jumps" % jumps)
	if window_frames >= 0 and window_frames < 12:
		score += 1
		why.append("window %d f < 12" % window_frames)
	if window_frames >= 0 and window_frames < 8:
		score += 1
		why.append("window %d f < 8" % window_frames)
	# "combination" is already scored by the trap-type count; it adds a tier only when it combines
	# three or more dangerous trap types (Phase 4.1: L001 s05 was counted twice for two types).
	# Three or more threats firing each other (a wall, the block it rams, the pillar that answers).
	if chained >= 3:
		score += 1
		why.append("%d chained threats" % chained)
	# Control rules load thinking, not reflex: the hands must adapt at each change (L005).
	if controls >= 1:
		score += 1 if controls < 3 else 2
		why.append("%d control changes" % controls)
	# R3: a trap that answers the player's own choice (a landing, a jump press, a stop, a first
	# step) punishes the habit, not the reflex: the R2.1 tier table counts it as one tier.
	if reads >= 1:
		score += 1
		why.append("%d player-reading trigger%s" % [reads, "" if reads == 1 else "s"])
	if "low_ceiling" in sd.tags or ("combination" in sd.tags and distinct.size() >= 3):
		score += 1
		why.append("constraint/combination")
	return {"tier": clampi(score, 1, 7), "why": why}


## Dangerous traps (can_hurt) that take part in a fire_with link, as source or target.
static func chained_threats(traps: Array) -> int:
	var linked := {}
	for t in traps:
		var tb := t as TrapBase
		if tb.fire_with.is_empty():
			continue
		var src := tb.get_node_or_null(tb.fire_with) as TrapBase
		for x in [tb, src]:
			if x and x.can_hurt():
				linked[x] = true
	return linked.size()


## Control-rule changes in a stage: a non-normal base rule, each trigger line that changes
## something, each toggle line (toggle on landing counts as 2: it keeps changing).
static func control_changes(traps: Array) -> int:
	var n := 0
	for t in traps:
		var c := t as ControlRule
		if c == null:
			continue
		if c.apply_base and (c.reverse_x or c.jump_mode != Player.JumpMode.NORMAL or not is_equal_approx(c.jump_scale, 1.0)):
			n += 1
		if c.trigger_rect.size != Vector2.ZERO and (c.fire_reverse != ControlRule.FireReverse.KEEP or c.fire_jump_mode >= 0 or c.fire_jump_scale > 0.0):
			n += 1
		n += c.toggle_triggers.size()
		if c.toggle_on_landing:
			n += 2
	return n


## R3: traps whose trigger depends on the player's action rather than position alone: a landing,
## a press or airborne state, a speed limit (stopping), leaving a zone, or a second-stage trigger.
static func reads_player(traps: Array) -> int:
	var n := 0
	for t in traps:
		var tb := t as TrapBase
		var reads := tb.zone_require in [TriggerZone.Require.AIRBORNE, TriggerZone.Require.JUMP, TriggerZone.Require.LANDED] \
			or tb.zone_max_speed > 0.0 or tb.zone_on_exit
		if "stage2_trigger" in tb and (tb.get("stage2_trigger") as Rect2).has_area():
			reads = true
		if reads:
			n += 1
	return n
