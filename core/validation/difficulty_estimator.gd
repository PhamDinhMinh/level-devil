class_name DifficultyEstimator
extends RefCounted
## Rough D1..D7 estimate from measurable features (docs/DIFFICULTY_SYSTEM.md §Estimator). It is a
## sanity check on the designer's rating, not a replacement: the bot suite warns when the declared
## difficulty and the estimate differ by 2 or more tiers.

const REACTIVE_TAGS := ["reactive", "relocate", "chase", "pressure", "chain"]
## Traps that cannot hurt (the tutorial dip) are a wink, not a threat: not counted as a trap type.
const HARMLESS_TAGS := ["harmless", "fake_danger"]


## window_frames: narrowest timing window of the solution (frames at 60 fps, -1 = unknown).
static func estimate(sd: StageDef, trap_ids: Array, window_frames: int) -> Dictionary:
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
	if "low_ceiling" in sd.tags or ("combination" in sd.tags and distinct.size() >= 3):
		score += 1
		why.append("constraint/combination")
	return {"tier": clampi(score, 1, 7), "why": why}
