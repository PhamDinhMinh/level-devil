class_name SpikeRunner
extends TrapBase
## Batch 05 (reference L25 S2, docs/research/batch05_l25_measured.md R25-2-3, -5, -8, -9): one floor spike that is seen from
## the start, moves from place to place along the floor, then turns into an arrow: it lifts off, flies along a corridor and
## shoots up a ladder. A single Spikes tooth that runs `steps` in order; the tooth and its hazard turn together.
## Firing (trigger_rect, chains) starts step 0. Step keys (all optional):
##   "hold": int      wait until hold zone N (hold_triggers[N]) has been entered; an earlier entry does not count
##   "wait": float    pause before the step, the tooth still
##   "to": Vector2    straight move of the tooth's CENTRE to this place, at "speed" (pt/s) or in "time" s
##   "angle": float   turned to this absolute angle at the end of the move (degrees, 0 = tip up, 90 = tip right)
## Batch 06 (reference L26 S2: groups of teeth that pop out, close, open, chase, hide and come back), all off by default:
##   count            that many teeth side by side (`start` is the centre of the row)
##   start_hidden     the row starts lowered inside its floor: out of sight and harmless
##   behind_terrain   drawn behind the terrain, so the row can hide in a floor or come out of a wall
##   step "out"       true = the row comes out of its floor, false = it sinks into it, in "time" s (before the step's move, if it has one)
## Batch 06 (reference L29 S1, docs/research/batch06_l29_measured.md R29-1-7: whatever the spikes are doing, they all turn and sweep
## out together), off by default:
##   cut_with         another trap: cut_delay s after it triggers, the running step is dropped where the row is and cut_steps run
##                    instead, for the rest of the life (a row that has not been fired yet starts with them)
##   cut_signal       Batch 08 (035·5 A2): the signal of cut_with to follow instead of `triggered` (MovingBlock: switched = he has
##                    stood on it), default as before
## Batch 08 (033·3: teeth that walk to the wall and back for ever), off by default:
##   loop_from        ≥ 0: after the last of `steps` it goes on with this one (never with cut_steps); such a row is never AFTER
## Batch 08 (reference L34 S3, docs/research/batch08_l34_measured.md R34-3-2: groups of teeth that come by the clock), off by default:
##   cycle            > 0: the row never finishes; after its last step it starts again with the first, for the next lap of `cycle` s
##   step "at"        the step waits until this many seconds after the firing (or after the cut) plus the laps so far. Counted in
##                    physics frames from that one moment, so several rows keep their distances however long he waits
##   step "quiet"     no sound with this step (the way back inside the floor)
## Every step emits step_started(runner, i) once its hold and wait are over.

signal step_started(runner: SpikeRunner, index: int)

@export var start := Vector2(168, 570)     ## The tooth's centre at rest (tip up).
@export var trigger_rect := Rect2()
@export var steps: Array[Dictionary] = []
@export var hold_triggers: Array[Rect2] = []

@export var count := 1
@export var start_hidden := false
@export var behind_terrain := false
@export var cut_with: NodePath
@export var cut_signal := &"triggered"
@export var cut_delay := 0.0
@export var cut_steps: Array[Dictionary] = []
@export var loop_from := -1
@export var cycle := 0.0

const SUNK := 16.0      ## How far a hidden row is lowered (pt).

var is_out := true
var _sunk := 0.0:       ## 0 = out, SUNK = hidden.
	set = _set_sunk
var _teeth: Node2D
var holder: Node2D
var hazard: Hazard
var step_index := -1
var _waiting := -1
var lap := 0            ## cycle: laps done since the firing or the cut.
var _clock := 0         ## Physics frame of the firing or the cut ("at" counts from here).
var is_cut := false     ## cut_with has taken over in this life.
var _seq: Array[Dictionary] = []
var _hold_zones: Array[TriggerZone] = []


func _build() -> void:
	def_id = &"spike_runner"
	holder = Node2D.new()
	holder.name = "Tooth"
	holder.z_index = 0 if behind_terrain else 1
	add_child(holder)
	_teeth = Node2D.new()
	holder.add_child(_teeth)
	for i in count:
		var s := Sprite2D.new()
		s.texture = Spikes.TEX
		s.scale = Vector2(3, 3)
		s.position.x = (i - (count - 1) / 2.0) * 24.0
		_teeth.add_child(s)
	hazard = Hazard.new()
	var rs := Spikes.tooth_rects(count, false)
	for i in rs.size():
		rs[i].position -= Vector2(12.0 * count, 6)
	hazard.rect = rs[0]
	hazard.extra = rs.slice(1)
	holder.add_child(hazard)
	if trigger_rect.size != Vector2.ZERO:
		_add_zone(trigger_rect)
	for i in hold_triggers.size():
		var z := TriggerZone.new()
		z.name = "Hold%d" % i
		z.rect = hold_triggers[i]
		add_child(z)
		_hold_zones.append(z)
		z.player_entered.connect(func(_p: Player) -> void: _on_hold(i))


func _restore() -> void:
	step_index = -1
	_waiting = -1
	is_cut = false
	lap = 0
	_seq = steps
	holder.position = start
	holder.rotation_degrees = 0.0
	is_out = not start_hidden
	_sunk = SUNK if start_hidden else 0.0
	hazard.active = is_out


func _set_sunk(d: float) -> void:
	_sunk = d
	_teeth.position.y = d
	_teeth.visible = d < SUNK


func _on_trigger(_player: Player) -> void:
	_start_clock()
	_run(0)


func _start_clock() -> void:
	lap = 0
	_clock = Engine.get_physics_frames()


## Seconds left until `at` on the row's own clock, in this lap.
func _until(at: float) -> float:
	var gone := float(Engine.get_physics_frames() - _clock) / Engine.physics_ticks_per_second
	return lap * cycle + at - gone


func _connect_chain() -> void:
	super()
	var src := get_node_or_null(cut_with) as TrapBase if not cut_with.is_empty() else null
	if src and src.has_signal(cut_signal) and not src.is_connected(cut_signal, _on_cut_source):
		src.connect(cut_signal, _on_cut_source)


## Deferred: the timer that calls it is one of the tweens it stops.
func _on_cut_source(_t = null, _n = null) -> void:
	var g := _gen
	_after(cut_delay, func() -> void: _cut.call_deferred(g))


func _cut(g: int) -> void:
	if g != _gen or is_cut or not enabled:
		return
	is_cut = true
	_gen += 1
	for t in _tweens:
		if t and t.is_valid():
			t.kill()
	_tweens.clear()
	_waiting = -1
	_seq = cut_steps
	if state == State.BEFORE:
		fire()
	else:
		_set_state(State.TRIGGERED)
		_start_clock()
		_run(0)


func _on_hold(i: int) -> void:
	if _waiting == i:
		_waiting = -1
		_act(step_index)


func _run(i: int) -> void:
	if i >= _seq.size() and cycle > 0.0 and not _seq.is_empty():
		lap += 1
		i = 0
	if i >= _seq.size():
		if loop_from >= 0 and loop_from < _seq.size() and not is_cut:
			_run(loop_from)
			return
		_set_state(State.AFTER)
		return
	step_index = i
	var h := int(_seq[i].get("hold", -1))
	if h >= 0 and h < _hold_zones.size():
		_waiting = h
		_hold_zones[h].rearm()
		return
	_act(i)


func _act(i: int) -> void:
	var st := _seq[i]
	var to: Vector2 = st.get("to", holder.position)
	var dur := maxf(0.01, float(st.get("time", 0.1)))
	if st.has("speed"):
		dur = maxf(0.01, holder.position.distance_to(to) / maxf(1.0, float(st["speed"])))
	var t := _tween()
	if float(st.get("wait", 0.0)) > 0.0:
		t.tween_interval(float(st["wait"]))
	if st.has("at") and _until(float(st["at"])) > 0.0:
		t.tween_interval(_until(float(st["at"])))
	t.tween_callback(func() -> void:
		if not st.get("quiet", false):
			_cue("trap")
		step_started.emit(self, i))
	if st.has("out"):
		var up: bool = st["out"]
		var pop := float(st.get("time", 0.07))
		t.tween_callback(func() -> void:
			is_out = up
			hazard.active = up)
		t.tween_property(self, "_sunk", 0.0 if up else SUNK, pop)
		if not st.has("to"):
			t.tween_callback(func() -> void: _run(i + 1))
			return
	t.tween_property(holder, "position", to, dur)
	if st.has("angle"):
		t.parallel().tween_property(holder, "rotation_degrees", float(st["angle"]), dur)
	t.tween_callback(func() -> void: _run(i + 1))


func _draw() -> void:
	super()
	if Game.debug_overlay:
		for st in steps + cut_steps:
			if st.has("to"):
				draw_circle(st["to"], 3.0, UiTheme.C.red)
