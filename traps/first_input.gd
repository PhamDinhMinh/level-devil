class_name FirstInput
extends TrapBase
## Phase 4.2 (reference L6 S2 / S4): fires on the player's first input in a life: the first press
## of Left, Right or Jump after the stage starts, a respawn or a Restart. Other traps chain to it
## with fire_with (a row that starts scrolling, a bridge that vanishes). Invisible; no zone.
## `actions` limits which inputs count (default: any of the three).
## Batch 08 (reference L33 S1, S2, S4: "the way back is forbidden"), off by default:
##   kills   the press itself kills him, on the floor, in the air, at any place; being pushed or carried the same way does nothing.
##           It counts from the first moment of a life, and a button still held from the life before counts too, as measured.
##   free_presses   with kills: so many presses (all `actions` together) are free in a life, the next one kills (L33 S5: one jump).
##   start_with     with kills: off until that trap has triggered (L33 S4: every button of the room changes what is forbidden)
##   stop_with      with kills: off again for the life once that trap triggers
##   start_signal, start_count, stop_signal, stop_count   which signal of that trap, and its n-th emission in a life (default: triggered, the
##                  first), as in MovingBlock.switch_signal: a switch that comes out (step 1) and is pressed (step 2) turns with the press
##   grace          with start_with: a button that is already held then kills only after so many seconds; a new press kills at once
##   fresh_only     (kills or not) a button still held when the life begins does not count until it has been let go and pressed again:
##                  Nib does not jump from a held Jump either (L33 S5: the tap that hurries the new life must not use up his one jump)

@export var actions: PackedStringArray = PackedStringArray(["move_left", "move_right", "jump"])

@export var kills := false
@export var free_presses := 0
@export var start_with: NodePath
@export var stop_with: NodePath
@export var grace := 0.5
@export var start_signal := &"triggered"
@export var start_count := 1
@export var stop_signal := &"triggered"
@export var stop_count := 1
@export var fresh_only := false

var fired_on := &""      ## The action that fired it (tests).
var presses := 0         ## kills: presses counted in this life.
var on := true           ## kills: the buttons are forbidden now.
var _start_hits := 0
var _stop_hits := 0
var _down := {}
var _stale := {}         ## fresh_only: buttons held since before this life.
var _looked := false     ## fresh_only: the held buttons of this life have been noted.
var _spare := {}         ## Buttons held since the change → seconds they are still spared.


func _build() -> void:
	def_id = &"first_input"
	if kills:
		_connect_turns.call_deferred()


func _connect_turns() -> void:
	_listen(start_with, start_signal, func() -> void:
		_start_hits += 1
		if _start_hits == start_count:
			_turn_on())
	_listen(stop_with, stop_signal, func() -> void:
		_stop_hits += 1
		if _stop_hits == stop_count:
			on = false)


func _listen(path: NodePath, sig: StringName, what: Callable) -> void:
	var src := get_node_or_null(path) if not path.is_empty() else null
	if src == null or not src.has_signal(sig):
		return
	for e in src.get_signal_list():
		if e.name == sig:
			src.connect(sig, what.unbind((e.args as Array).size()))
			return


func _turn_on() -> void:
	on = true
	for a in actions:
		if Input.is_action_pressed(a):
			_down[a] = true
			_spare[a] = grace


func _restore() -> void:
	fired_on = &""
	presses = 0
	_start_hits = 0
	_stop_hits = 0
	on = start_with.is_empty()
	_down.clear()
	_spare.clear()
	_stale.clear()
	_looked = false


## A key still held when the player becomes active (after a respawn) counts as the first input too:
## the player is giving input. Restart releases every input first (Stage.restart).
func _physics_process(d: float) -> void:
	if state != State.BEFORE or not enabled:
		return
	var p := stage_player()
	if p == null or not p.is_active() or not p.input_enabled:
		return
	if fresh_only and not _looked:
		_looked = true
		for a in actions:
			if Input.is_action_pressed(a) and not Input.is_action_just_pressed(a):
				_stale[a] = true
	if kills and not on:
		return
	for a in actions:
		if _stale.has(a):
			if Input.is_action_pressed(a):
				continue
			_stale.erase(a)
		if kills:
			var now := Input.is_action_pressed(a)
			if _spare.has(a):
				_spare[a] = float(_spare[a]) - d
				if not now:
					_spare.erase(a)
				elif float(_spare[a]) <= 0.0:
					fired_on = StringName(a)
					fire(p)
					return
			var fresh: bool = now and not _down.get(a, false)
			_down[a] = now
			if not fresh:
				continue
			presses += 1
			if presses <= free_presses:
				continue
		if Input.is_action_pressed(a):
			fired_on = StringName(a)
			fire(p)
			return


func _on_trigger(player: Player) -> void:
	if not kills:
		super(player)
		return
	var p := player if player else stage_player()
	if p and p.is_active():
		p.die(&"hazard")
	_set_state(State.AFTER)


func can_hurt() -> bool:
	return kills
