class_name NodeState
extends RefCounted
## Level node state from the save + WorldRegistry only (board 21). Selected is a UI overlay on
## top of these, not a stored state.
##
##   not in any world                      → unavailable
##   progress has not unlocked it          → locked / boss_locked
##   unlocked, but unreleased or no content→ coming_soon   (Level 002–200 today)
##   completed                             → completed
##   the current level, stages started     → in_progress
##   the current level                     → current
##   boss (Lv 20 of a world), playable     → boss
##   otherwise                             → unlocked

const ALL := ["unavailable", "locked", "boss_locked", "coming_soon", "completed", "in_progress",
	"current", "boss", "unlocked"]

static func of(level: int, is_boss: bool = false) -> String:
	if WorldRegistry.world_of_level(level) == null:
		return "unavailable"
	if not SaveService.is_unlocked(level):
		return "boss_locked" if is_boss else "locked"
	if not WorldRegistry.is_released(level) or not WorldRegistry.has_content(level):
		return "coming_soon"
	if SaveService.is_completed(level):
		return "completed"
	if level == SaveService.current_level():
		return "in_progress" if SaveService.stages_done(level) > 0 else "current"
	if is_boss:
		return "boss"
	return "unlocked"


## Can this node start gameplay? (Only Level 001 today.)
static func playable(state: String) -> bool:
	return state in ["completed", "in_progress", "current", "boss", "unlocked"]


## Does tapping it open the Level Card? Locked nodes only shake + toast (board 21).
static func opens_card(state: String) -> bool:
	return playable(state) or state == "coming_soon"
