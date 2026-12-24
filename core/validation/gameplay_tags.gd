class_name GameplayTags
extends RefCounted
## Controlled vocabulary for StageDef.tags / LevelDef.tags (docs/LEVEL_SCHEMA.md §Tags).
## Trap tags come from TrapCatalog; skill and structure tags are listed here. The validator
## warns on unknown tags so the similarity checker compares like with like.

const SKILL := [
	"precision_jump", "timing", "patience", "reading", "speed", "momentum",
	"backtrack", "memory", "bait", "commit_late", "stop_and_look", "keep_moving",
]
const STRUCTURE := [
	"first_contact", "repeat", "disguise", "inversion", "combination", "finale",
	"direction_reversal", "low_ceiling", "vertical", "two_tier", "visible_hazard",
	"fake_exit", "multi_trap", "chain", "breather",
	"wrap",     # Phase 4.3 (reference L15): a wrap-around room (Stage.wrap_room)
	"switch",   # Phase 4.3 (reference L14 / L15): Nib presses a switch or button that changes the room
	"auto_run", # Batch 11 (reference L41): Nib runs by himself, one button is left
	"companion", # Batch 12 (reference L42): a small block that walks through the room; step, clock, presser of buttons
	"tier_exception",   # a trap used below its min tier under the catalog's exception_tier rule
]


static func all() -> PackedStringArray:
	var out := PackedStringArray()
	for t in SKILL + STRUCTURE:
		out.append(t)
	for id in TrapCatalog.TRAPS:
		for t in TrapCatalog.tags_of(id):
			if t not in out:
				out.append(t)
	return out


static func is_known(tag: String) -> bool:
	return tag in all()
