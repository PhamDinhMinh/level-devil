class_name GameplayPolicy
extends RefCounted
## Phase 4.1.1 R1.3 (HINT-01). One place for the engine-wide rules on hints and helper signals.
## Every flag defaults to the harder setting the user approved: the game shows what the player
## needs to read the state of the world, never the answer to a trap.
##
##   memory_marks      a fired trap leaves a trace (cracks, groove…) after a death. OFF: a stage's
##                     `memory_mark = true` is ignored, so the player remembers the trap, not the
##                     screen. Kept as a flag for a possible future assist option (not in Settings).
##   keep_revealed     a found hidden platform stays visible after a death. OFF: it hides again,
##                     so a secret path costs a little memory on every life.
##   touch_arrow_swap  the touch arrows swap their icons while controls are reversed. OFF: that
##                     swap cancelled the reversed-control mechanic on touch (the keyboard has no
##                     such help). The arrows always point where the button used to go.
##   pre_motion_tells  between a trap's trigger and its motion (collapsing / falling / nervous floor
##                     shake, a platform's blink before it vanishes, a moving block's `shake` step,
##                     a sliding row's twitch) the trap warns: cracks, wobble, blink, and its sound
##                     and Nib's surprise play at the trigger. OFF (VTC, 2026-12-15): the same delay,
##                     nothing shown or heard; the sound and Nib's reaction come when it moves.
##
## ControlRule's own cue and lines are per stage (cue_after_deaths, lines_after_deaths): a rule
## stage hides both until the player has died there at least once, unless the stage says 0.
## Tests may flip these flags; they are reset to the defaults by reset_defaults().

static var memory_marks := false
static var keep_revealed := false
static var touch_arrow_swap := false
static var pre_motion_tells := false


static func reset_defaults() -> void:
	memory_marks = false
	keep_revealed = false
	touch_arrow_swap = false
	pre_motion_tells = false
