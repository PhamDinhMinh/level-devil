class_name TrapBase
extends Node2D
## Base for every trap: id, params, BEFORE → TRIGGERED → AFTER states, reset, enable/disable,
## debug drawing and signals. All delayed work goes through _after()/_tween() so reset() can
## cancel it: tweens are killed and a generation counter invalidates any pending callback.
##
## Phase 4.0 additions (all optional, defaults keep Level 001 behaviour):
##   trigger_delay   seconds between the trigger and the effect (Delayed Trap #24). The trap is
##                   TRIGGERED immediately, so it cannot fire twice while waiting.
##   audio_cue       overrides the trap's default SFX ("none" = silent).
##   fire_with       another trap; when it triggers, this one fires after chain_delay (#25).
##   fire_signal     the fire_with signal to follow (default triggered; SpringTrap: bounced;
##                   Teleporter: used).
##   fire_count      fire on the Nth emission of that signal since the last reset (default 1st;
##                   008·4: each floor chunk follows its own touch of the tile).
##   armed_by        another trap; this trap's zones stay disarmed until that one triggers.
##   rearm_with      another trap; its rearm_signal puts this trap, once done (AFTER), back to BEFORE
##                   without a stage reset (007·2: bouncing in pit 3 again re-arms the raised block).
##   zone_require / zone_dir   conditions copied onto zones made with _add_zone (TriggerZone).
##   apply_params()  sets exported params from a TrapRef dictionary and reports bad keys/types.
##
## Phase 4.1 — memory mark (Troll First, Fair Second):
##   memory_mark     once the trap has fired, it leaves a visual trace (cracks, groove, rail,
##                   outline) that stays across death and respawn. Cleared by an active Restart
##                   Stage (forget_memory), and by a stage change or leaving the level (a new
##                   Stage instance). Never saved; visual only; never shown before the first fire.
##                   Subclasses give the shapes (memory_shapes) or override _apply_memory.

## Batch 05 (reference L21 S3, docs/research/batch05_l21_measured.md R21-3-10), off by default:
##   cancel_with     another trap; when that one triggers first, this trap is disarmed for the rest of the life
##                   (its zones and chains no longer fire it; a reset arms it again). Two traps that name each
##                   other give "the first of the two wins": the door shaft Nib comes to first closes, the far one
##                   stays open.

## Batch 06 (reference L28 S2: buttons and teeth on a column that grows down; S5: teeth on a slab that slides away), off by default:
##   rides_on        a MovingBlock this trap sits on: the whole trap (picture, zones, teeth) is moved by the block's offset, so its own
##                   numbers stay those of the block's BEFORE place. For pieces that do not carry or push Nib (solid = false).

signal triggered(trap: TrapBase)
signal state_changed(trap: TrapBase, new_state: State)
signal was_reset(trap: TrapBase)

enum State { BEFORE, TRIGGERED, AFTER }

@export var trap_id: StringName = &""
@export var def_id: StringName = &""          ## TrapDef id (docs/TRAP_CATALOG.md).
@export var enabled := true
@export var trigger_delay := 0.0
@export var audio_cue: StringName = &""
@export var fire_with: NodePath
@export var chain_delay := 0.0
@export var fire_signal := &"triggered"   ## Signal of fire_with to follow (e.g. a SpringTrap's "bounced").
@export var fire_count := 1               ## Fire on this emission of fire_signal (1 = the first).
@export var armed_by: NodePath
@export var rearm_with: NodePath
@export var rearm_signal := &"triggered"   ## Signal of rearm_with that re-arms (SpringTrap: "bounced").
@export var cancel_with: NodePath          ## Batch 05: disarmed for the life once that trap triggers first.
@export var rides_on: NodePath             ## Batch 06: moves with that MovingBlock (see above).
@export var zone_require: TriggerZone.Require = TriggerZone.Require.ANY
@export_range(-1, 1) var zone_dir := 0
@export var zone_max_speed := -1.0     ## R3: copied onto zones (TriggerZone.max_speed).
@export var zone_on_exit := false      ## R3: zones fire when the player leaves them (first move).
@export var memory_mark := false

var state: State = State.BEFORE
var trigger_count := 0
var reset_count := 0
var _gen := 0
var _tweens: Array[Tween] = []
var _chain_armed := true       ## false while waiting for armed_by.
var _chain_hits := 0           ## Emissions of fire_with's fire_signal since the last reset.
var cancelled := false         ## cancel_with fired first this life: disarmed until the next reset.
var remembered := false        ## Fired at least once in this stage visit (memory_mark only).
var _memory: MemoryMark
var memory_z := 1              ## Draw order of the mark (0 = behind blocks, 1 = over terrain).


func _ready() -> void:
	add_to_group(&"stage_resettable")
	Game.debug_overlay_changed.connect(_on_debug_changed)
	_build()
	_restore()
	if memory_mark:
		_memory = MemoryMark.new()
		_memory.name = "MemoryMark"
		_memory.shapes = memory_shapes()
		_memory.z_index = memory_z
		add_child(_memory)
	_apply_memory(false)
	_connect_chain.call_deferred()   # siblings may not be ready yet
	if not rides_on.is_empty():
		_board.call_deferred()


## rides_on: follow every move of the carrier (its tweens, its reset).
func _board() -> void:
	var b := get_node_or_null(rides_on)
	if b == null or not b.has_signal(&"moved"):
		return
	var home := position
	b.connect(&"moved", func(off: Vector2) -> void: position = home + off)


## Connected once (never in _restore), so resets cannot multiply chain connections.
func _connect_chain() -> void:
	var src := get_node_or_null(fire_with) as TrapBase if not fire_with.is_empty() else null
	if src and src.has_signal(fire_signal) and not src.is_connected(fire_signal, _on_chain_source):
		src.connect(fire_signal, _on_chain_source)
	var re := get_node_or_null(rearm_with) as TrapBase if not rearm_with.is_empty() else null
	if re and re.has_signal(rearm_signal) and not re.is_connected(rearm_signal, _on_rearm_source):
		re.connect(rearm_signal, _on_rearm_source)
	var gate := get_node_or_null(armed_by) as TrapBase if not armed_by.is_empty() else null
	if gate:
		if not gate.triggered.is_connected(_on_gate_source):
			gate.triggered.connect(_on_gate_source)
		_chain_armed = false
		_sync_zones()
	var rival := get_node_or_null(cancel_with) as TrapBase if not cancel_with.is_empty() else null
	if rival and not rival.triggered.is_connected(_on_cancel_source):
		rival.triggered.connect(_on_cancel_source)


## cancel_with: the other trap fired while this one still waits (BEFORE): disarmed for the life.
func _on_cancel_source(_t: TrapBase) -> void:
	if state != State.BEFORE:
		return
	cancelled = true
	_sync_zones()


func _on_chain_source(_t = null, _n = null) -> void:   # _n: signals with two args (Teleporter.used)
	_chain_hits += 1
	# Default (1): follow every emission, as before 008 (005·3 R4 counts R1's fires). Only an
	# explicit n > 1 picks the n-th emission alone.
	if fire_count > 1 and _chain_hits != fire_count:
		return
	if chain_delay > 0.0:
		_after(chain_delay, func() -> void: fire(null))
	else:
		fire(null)


## rearm_with: a finished trap goes back to its BEFORE state (picture, collision, zones) and can
## fire again. A trap still running (TRIGGERED) is left alone. Gates stay open, marks stay.
func _on_rearm_source(_t: TrapBase) -> void:
	if state != State.AFTER:
		return
	_gen += 1
	for t in _tweens:
		if t and t.is_valid():
			t.kill()
	_tweens.clear()
	state = State.BEFORE
	_restore()
	for z in _zones():
		z.rearm()
	_sync_zones()
	queue_redraw()


func _on_gate_source(_t: TrapBase) -> void:
	_chain_armed = true
	_sync_zones()


func _sync_zones() -> void:
	for z in _zones():
		z.armed = enabled and _chain_armed and not cancelled and state == State.BEFORE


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
	if not enabled or not _chain_armed or cancelled or state != State.BEFORE:
		return
	trigger_count += 1
	if memory_mark and GameplayPolicy.memory_marks:   # HINT-01: marks are off by policy
		remembered = true
	_set_state(State.TRIGGERED)
	triggered.emit(self)
	if trigger_delay > 0.0:
		_after(trigger_delay, func() -> void: _on_trigger(player))
	else:
		_on_trigger(player)


## VTC (2026-12-15, docs/GAMEPLAY_DESIGN_RULES.md §3.12): the wait between a trap's trigger and its
## motion. With GameplayPolicy.pre_motion_tells off (the default) the wait keeps its length but shows
## and plays nothing: no wobble, no blink, no cue. Every trap with such a wait goes through these.
static func tells() -> bool:
	return GameplayPolicy.pre_motion_tells


## Seconds between _on_trigger and the trap's first motion or physical change (its own shake,
## wobble or blink wait; trigger_delay comes before and is not included). Shared VTC regression
## (suite 27) looks half-way through trigger_delay + this and expects the rest picture.
func pre_motion_time() -> float:
	return 0.0


## A ±2 px x-wobble of `node` over `time` in `steps` (+ `settle` back to 0), or the same time idle.
func _wobble_or_wait(t: Tween, node: Node2D, time: float, steps := 4, settle := 0.0) -> void:
	if time <= 0.0 and settle <= 0.0:
		return
	if tells() and node:
		for i in steps:
			t.tween_property(node, "position:x", 2.0 if i % 2 == 0 else -2.0, time / steps)
		t.tween_property(node, "position:x", 0.0, settle)
	else:
		t.tween_interval(time + settle)


## The trap's sound and Nib's surprise: at the trigger when tells are on, else queued on `t` so they
## come with the motion. Call it before the wait (tells on) and after it (tells off) via _announce_*.
func _announce_before(cue: String, player: Player, surprise := false) -> void:
	if tells():
		_announce(cue, player, surprise)


func _announce_after(t: Tween, cue: String, player: Player, surprise := false) -> void:
	if not tells():
		t.tween_callback(func() -> void: _announce(cue, player, surprise))


func _announce(cue: String, player: Player, surprise: bool) -> void:
	_cue(cue)
	if surprise and player and is_instance_valid(player):
		player.play_surprise()


## Plays audio_cue if set ("none" = silent), else the trap's default cue. The audio hook every
## trap goes through, so a stage can retune or mute one trap without code.
func _cue(default_cue: String) -> void:
	if audio_cue == &"none":
		return
	Audio.play(String(audio_cue) if audio_cue != &"" else default_cue)


func reset() -> void:
	_chain_hits = 0
	cancelled = false
	_gen += 1
	for t in _tweens:
		if t and t.is_valid():
			t.kill()
	_tweens.clear()
	reset_count += 1
	state = State.BEFORE
	if not armed_by.is_empty():
		_chain_armed = false      # the gate trap is reset too, so it must trigger again
	_restore()
	_apply_memory(remembered)
	for z in _zones():
		z.rearm()
		z.armed = enabled and _chain_armed   # disabled / gated traps stay disarmed after reset
	was_reset.emit(self)
	queue_redraw()


## Active Restart Stage: the player chose a clean slate, so every memory mark goes away.
func forget_memory() -> void:
	remembered = false
	_apply_memory(false)


## Shows or hides the memory mark. Default: the MemoryMark node with memory_shapes(). Called with
## false on ready, and with `remembered` after every reset (after _restore).
func _apply_memory(on: bool) -> void:
	if _memory:
		_memory.show_mark(on and memory_mark)


## Stage-local shapes for the MemoryMark node (see MemoryMark). Empty = no node drawing.
func memory_shapes() -> Array[Dictionary]:
	return []


## True while the trap's memory mark is visible (tests, validators).
func memory_visible() -> bool:
	return memory_mark and remembered


func set_enabled(on: bool) -> void:
	enabled = on
	# A disabled trap must not consume its one-shot triggers; re-enabling re-arms them.
	_sync_zones()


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


## The player of the Stage this trap belongs to (null outside a stage or before it spawned).
## Never the first "player" in the tree: tests and transitions can hold two stages at once.
func stage_player() -> Player:
	var st := stage_node()
	return st.player if st else null


## The Stage this trap belongs to (null outside a stage).
func stage_node() -> Stage:
	var n := get_parent()
	while n and not (n is Stage):
		n = n.get_parent()
	return n as Stage


## Helper: make a trigger zone child wired to fire().
func _add_zone(r: Rect2, zone_name: String = "Trigger") -> TriggerZone:
	var z := TriggerZone.new()
	z.name = zone_name
	z.rect = r
	z.require = zone_require
	z.require_dir = zone_dir
	z.max_speed = zone_max_speed
	z.on_exit = zone_on_exit
	add_child(z)
	z.player_entered.connect(func(p: Player) -> void: fire(p))
	return z


## ---- Params (TrapRef.params / validators) -------------------------------------------------

const _BASE_PARAMS := ["trap_id", "def_id", "enabled"]


## Exported, script-defined properties a TrapRef may set: name → Variant.Type.
func param_schema() -> Dictionary:
	var out := {}
	for p in get_property_list():
		if p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and p.usage & PROPERTY_USAGE_EDITOR:
			if p.name not in _BASE_PARAMS:
				out[p.name] = p.type
	return out


## Applies params; returns one message per rejected key (unknown key or wrong type). Call before
## the trap enters the tree (params shape the nodes _build() creates).
func apply_params(params: Dictionary) -> PackedStringArray:
	var errors := PackedStringArray()
	var schema := param_schema()
	for k in params:
		var key := String(k)
		if not schema.has(key):
			errors.append("%s: unknown param '%s'" % [trap_id, key])
			continue
		var v: Variant = params[k]
		var want: int = schema[key]
		if typeof(v) != want and not (want == TYPE_FLOAT and typeof(v) == TYPE_INT):
			errors.append("%s: param '%s' expects %s, got %s" % [trap_id, key, type_string(want), type_string(typeof(v))])
			continue
		set(key, v)
	return errors


## ---- Static geometry for validators (stage-local coords, BEFORE state) -------------------
## Works on an instantiated scene that is NOT in the tree (exported values only).

## Rects that block or carry the player before the trap fires (floors, platforms, blocks).
func solid_rects() -> Array[Rect2]:
	return []


## Rects the player can stand on but not collide with from below/sides (one-way style).
func floor_only_rects() -> Array[Rect2]:
	return []


## Rects a rider is carried through, in order (a moving block's BEFORE rect, then each stop).
## Reachability adds a one-way "carried" edge from each top to the next. Stage-local coords.
func carry_stops() -> Array[Rect2]:
	return []


## A level-building helper that is never a threat by itself (e.g. a step that sinks flush while a
## tide passes). Excluded from the difficulty estimate.
@export var support_only := false


## False for an instance that cannot kill (a support-only helper, a fake door with no spikes, a
## hopping door). The difficulty estimate counts only traps that can hurt.
func can_hurt() -> bool:
	return not support_only


## Solids the trap leaves AFTER it fires that a route may use (a landed block, a block's last
## stop). Reachability estimates only; never collision. Stage-local coords.
func after_rects() -> Array[Rect2]:
	return []


## Launch pads (validator reachability): every rect from which this trap throws the player up like
## a spring, at any point of its life (SpringTrap: home and each step position).
func spring_rects() -> Array[Rect2]:
	return []


## Phase 4.3: true when the trap moves Nib in a way the static reachability estimate cannot model (flight
## mode, a rideable mover without carry_stops). The validator then reports an unreachable exit as info
## ("dynamic: bot-verified") on a stage whose bot solution suite 19 plays; never for other stages.
func dynamic_reach() -> bool:
	return false


## Every trigger rect the trap will create.
func trigger_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for p in get_property_list():
		if p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and p.type == TYPE_RECT2 and String(p.name).contains("trigger"):
			var r: Rect2 = get(p.name)
			if r.size != Vector2.ZERO:
				out.append(Rect2(r.position + position, r.size))
	return out


func _on_debug_changed(_on: bool) -> void:
	queue_redraw()


func _draw() -> void:
	if Game.debug_overlay:
		var label := "%s [%s]" % [trap_id, State.keys()[state]]
		var zones := _zones()
		var at := zones[0].rect.position + Vector2(0, -4) if zones.size() > 0 else Vector2(8, 16)
		draw_string(UiTheme.font("body"), at, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, UiTheme.C.tech_trigger)
