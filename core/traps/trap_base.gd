class_name TrapBase
extends Node2D
## Base for every trap: id, params, BEFORE → TRIGGERED → AFTER states, reset, enable/disable,
## debug drawing and signals. All delayed work goes through _after()/_tween() so reset() can
## cancel it: tweens are killed and a generation counter invalidates any pending callback.

signal triggered(trap: TrapBase)
signal state_changed(trap: TrapBase, new_state: State)
signal was_reset(trap: TrapBase)

enum State { BEFORE, TRIGGERED, AFTER }

@export var trap_id: StringName = &""
@export var def_id: StringName = &""          ## TrapDef id (docs/TRAP_LIBRARY.md).
@export var enabled := true

var state: State = State.BEFORE
var trigger_count := 0
var reset_count := 0
var _gen := 0
var _tweens: Array[Tween] = []


func _ready() -> void:
	add_to_group(&"stage_resettable")
	Game.debug_overlay_changed.connect(_on_debug_changed)
	_build()
	_restore()


## Subclasses create child nodes here (called once).
func _build() -> void:
	pass


## Subclasses put every node back into the BEFORE state here (called on ready and on reset).
func _restore() -> void:
	pass


## Subclasses implement the trap behaviour here.
func _on_trigger(_player: Player) -> void:
	pass


func fire(player: Player = null) -> void:
	if not enabled or state != State.BEFORE:
		return
	trigger_count += 1
	_set_state(State.TRIGGERED)
	triggered.emit(self)
	_on_trigger(player)


func reset() -> void:
	_gen += 1
	for t in _tweens:
		if t and t.is_valid():
			t.kill()
	_tweens.clear()
	reset_count += 1
	state = State.BEFORE
	_restore()
	for z in _zones():
		z.rearm()
		z.armed = enabled   # a disabled trap stays disarmed after reset (set_enabled re-arms)
	was_reset.emit(self)
	queue_redraw()


func set_enabled(on: bool) -> void:
	enabled = on
	# A disabled trap must not consume its one-shot triggers; re-enabling re-arms them.
	for z in _zones():
		z.armed = on and state == State.BEFORE


func _set_state(s: State) -> void:
	state = s
	state_changed.emit(self, s)
	queue_redraw()


## Tracked tween. Finished/killed tweens are dropped first, so a cyclic trap that never resets
## (Hidden Spikes re-arming forever) keeps only the tweens still in flight — and reset() can
## still kill every one of those.
func _tween() -> Tween:
	_prune_tweens()
	var t := create_tween()
	t.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_tweens.append(t)
	return t


func _prune_tweens() -> void:
	_tweens = _tweens.filter(func(t: Tween) -> bool: return t != null and t.is_valid())


## Run cb after `sec` unless the trap is reset first.
func _after(sec: float, cb: Callable) -> void:
	var g := _gen
	var t := _tween()
	t.tween_interval(sec)
	t.tween_callback(func() -> void:
		if g == _gen:
			cb.call())


func live_tween_count() -> int:
	var n := 0
	for t in _tweens:
		if t and t.is_valid() and t.is_running():
			n += 1
	return n


func _zones() -> Array[TriggerZone]:
	var out: Array[TriggerZone] = []
	for c in get_children():
		if c is TriggerZone:
			out.append(c)
	return out


## Helper: make a trigger zone child wired to fire().
func _add_zone(r: Rect2, zone_name: String = "Trigger") -> TriggerZone:
	var z := TriggerZone.new()
	z.name = zone_name
	z.rect = r
	add_child(z)
	z.player_entered.connect(func(p: Player) -> void: fire(p))
	return z


func _on_debug_changed(_on: bool) -> void:
	queue_redraw()


func _draw() -> void:
	if Game.debug_overlay:
		var label := "%s [%s]" % [trap_id, State.keys()[state]]
		var zones := _zones()
		var at := zones[0].rect.position + Vector2(0, -4) if zones.size() > 0 else Vector2(8, 16)
		draw_string(UiTheme.font("body"), at, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, UiTheme.C.tech_trigger)
