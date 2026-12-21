class_name SlidingHazard
extends TrapBase
## Trap #04 variant "Sliding Spikes" (docs/REFERENCE_GAMEPLAY_RESEARCH.md §3.3): a VISIBLE spike
## row that slides to a FIXED offset when triggered, so a learned answer always works.
## Use zone_require = JUMP for a jump-reactive slide, ANY for an approach-reactive one.
## return_after > 0 slides it back after that time and re-arms (cyclic); < 0 stays moved.

@export var spikes_pos := Vector2(384, 276)   ## Top-left of the row in its BEFORE position.
@export var count := 2
@export var offset := Vector2(-24, 0)
@export var move_time := 0.18
@export var trigger_rect := Rect2()
@export var return_after := -1.0
@export var twitch_time := 0.0      ## Tell: the row wobbles this long before it slides (L002 s02 row A).
@export var linear := false         ## Constant speed (a tide); default eases out.
## Phase 4.1.1 R1.2 (physics lab only so far; defaults keep production), as in Spikes:
@export var tall := false             ## 15 pt teeth; spikes_pos is still the row's top-left.
@export var visual_hazard := false    ## Stepped hazard that follows the teeth.
## R3 (World 01 redesign; defaults keep every older stage unchanged):
##   start_hidden  the row waits lowered behind the terrain, harmless, and rises in rise_time when
##                 fired, then slides (a crawler that comes out of the floor, the 002·5 tide)
##   hide_at_end   after the slide the row sinks away and is harmless (the tide at the far wall)
##   stage2_*      a second, separate trigger moves the row to stage2_offset (from its BEFORE place)
##                 in stage2_time, whether or not the first slide happened; then the row is done
##                 (002·2 row B: creeps away on approach, pounces onto the landing on a jump press)
@export var start_hidden := false
@export var rise_time := 0.1
@export var hide_at_end := false
@export var stage2_offset := Vector2.ZERO
@export var stage2_trigger := Rect2()
@export var stage2_require: TriggerZone.Require = TriggerZone.Require.ANY
@export var stage2_time := 0.12
##   sink                the offset sinks the row into the floor: while down it is harmless and drawn
##                       behind the terrain; it is dangerous again from the start of the return
##   emerge_after_fires  with start_hidden: the row stays down through this many fires and rises when
##                       the last one's cycle ends (trigger_delay + move_time + return_after); later
##                       fires sink it like any other row (005·3 R4: up after the third press)
@export var sink := false
@export var emerge_after_fires := 0
## Phase 4.2 (006·2 / 006·4): ceiling = a downward 12 pt row hanging under a ceiling (start_hidden
## keeps it up inside the ceiling, behind the terrain); return_with = a trap whose signal starts the
## return (return_with_delay later) instead of return_after: a MovingBlock with return_with_step >= 0
## waits for that step of its sequence to start (step_started), any other trap for `triggered`.
@export var ceiling := false
@export var return_with: NodePath
@export var return_with_step := -1
@export var return_with_delay := 0.0
## Batch 05 (reference L24 S3, R24-3-8): a trap that takes the row away at once, wherever it is, for the rest of the life.
@export var remove_with: NodePath

var holder: Node2D
var hazard: Hazard
var _stage2_zone: TriggerZone
var _stage2_done := false
var _fires_seen := 0
var _emerged := false


func _build() -> void:
	def_id = &"sliding_hazard"
	holder = Node2D.new()
	holder.name = "Row"
	holder.z_index = 1
	add_child(holder)
	for i in count:
		var s := Sprite2D.new()
		s.texture = Spikes.TEX_TALL if tall and not ceiling else Spikes.TEX
		s.centered = false
		s.flip_v = ceiling
		s.scale = Vector2(3, 3)
		s.position = spikes_pos + Vector2(i * 24, 0)
		holder.add_child(s)
	hazard = Hazard.new()
	if visual_hazard:
		var rs := Spikes.tooth_rects(count, tall and not ceiling)
		for i in rs.size():
			if ceiling:      # mirror the stepped teeth inside the 12 pt row
				rs[i].position.y = 12.0 - rs[i].end.y
			rs[i].position += spikes_pos
		hazard.rect = rs[0]
		hazard.extra = rs.slice(1)
	else:
		hazard.rect = Rect2(spikes_pos + Vector2(3, 0 if ceiling else 4), Vector2(count * 24 - 6, 8))
	holder.add_child(hazard)      # moves with the row
	if trigger_rect.size != Vector2.ZERO:
		_add_zone(trigger_rect)
	if stage2_trigger.size != Vector2.ZERO:
		_stage2_zone = TriggerZone.new()
		_stage2_zone.name = "Trigger2"
		_stage2_zone.rect = stage2_trigger
		_stage2_zone.require = stage2_require
		add_child(_stage2_zone)
		_stage2_zone.player_entered.connect(func(_p: Player) -> void: _stage2())


func fire(player: Player = null) -> void:
	if emerge_after_fires > 0 and not _emerged:
		if not enabled or state != State.BEFORE:
			return
		_fires_seen += 1
		if _fires_seen == emerge_after_fires:
			var g := _gen
			_after(trigger_delay + move_time + return_after, func() -> void:
				if g == _gen:
					_emerge())
		return
	super(player)


func _connect_chain() -> void:
	super()
	var src := get_node_or_null(return_with) if not return_with.is_empty() else null
	if src is MovingBlock and return_with_step >= 0:
		if not src.step_started.is_connected(_on_return_step):
			src.step_started.connect(_on_return_step)
	elif src is TrapBase and not src.triggered.is_connected(_on_return_source):
		src.triggered.connect(_on_return_source)
	var gone := get_node_or_null(remove_with) as TrapBase if not remove_with.is_empty() else null
	if gone and not gone.triggered.is_connected(_on_remove_source):
		gone.triggered.connect(_on_remove_source)


func _on_remove_source(_t: TrapBase) -> void:
	_gen += 1
	for old in _tweens:
		if old and old.is_valid():
			old.kill()
	_tweens.clear()
	hazard.active = false
	holder.visible = false
	_set_state(State.AFTER)


func _on_return_step(_b: MovingBlock, i: int) -> void:
	if i == return_with_step:
		_on_return_source(null)


## The return started by return_with: return_with_delay after the signal, a row that has fired by
## then comes back (the signal may come before the row's own trigger: 006·4's stone 5 schedule).
func _on_return_source(_t: TrapBase) -> void:
	var g := _gen
	_after(return_with_delay, func() -> void:
		if g != _gen or state == State.BEFORE:
			return
		for old in _tweens:          # a slide still in flight must not fight the return
			if old and old.is_valid():
				old.kill()
		_tweens.clear()
		var t := _tween()
		t.tween_callback(func() -> void:
			if start_hidden or sink:
				hazard.active = false
				holder.z_index = 0)
		var home := Vector2(0, _depth()) if start_hidden else Vector2.ZERO
		t.tween_property(holder, "position", home, move_time)
		t.tween_callback(func() -> void:
			if g == _gen:
				_set_state(State.AFTER)))


func _emerge() -> void:
	_emerged = true
	holder.z_index = 1
	hazard.active = true
	var t := _tween()
	t.tween_property(holder, "position:y", 0.0, rise_time)


func _restore() -> void:
	_stage2_done = false
	_fires_seen = 0
	_emerged = false
	holder.position = Vector2(0, _depth()) if start_hidden else Vector2.ZERO
	holder.visible = true
	holder.z_index = 0 if start_hidden else 1     # behind the terrain while lowered
	hazard.active = not start_hidden
	if _stage2_zone:
		_stage2_zone.rearm()


func _depth() -> float:
	if ceiling:
		return -12.0
	return 15.0 if tall else 12.0


func _stage2() -> void:
	if not enabled or _stage2_done:
		return
	_stage2_done = true
	for z in _zones():
		if z != _stage2_zone:
			z.armed = false
	if state == State.BEFORE:
		trigger_count += 1
		_set_state(State.TRIGGERED)
		triggered.emit(self)
	_cue("trap")
	for old in _tweens:          # a first slide still in flight must not fight the pounce
		if old and old.is_valid():
			old.kill()
	_tweens.clear()
	if start_hidden:
		holder.position.y = 0.0
		hazard.active = true
		holder.z_index = 1
	var g := _gen
	var t := _tween()
	t.tween_property(holder, "position", stage2_offset, stage2_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_callback(func() -> void:
		if g == _gen:
			_set_state(State.AFTER))


func _on_trigger(_player: Player) -> void:
	if _stage2_done:
		return
	var t := _tween()
	# VTC: a visible row that twitches first plays its sound when it slides (tells off)
	var late_cue := twitch_time > 0.0 and not (start_hidden and not _emerged) and not tells()
	if not late_cue:
		_cue("trap")
	if start_hidden and not _emerged:
		t.tween_property(holder, "position:y", 0.0, rise_time)
		t.tween_callback(func() -> void:
			hazard.active = true
			holder.z_index = 1)
	if twitch_time > 0.0:
		_wobble_or_wait(t, holder, twitch_time)   # VTC: tells off → the same wait, no twitch
	if late_cue:
		t.tween_callback(func() -> void: _cue("trap"))
	var mv := t.tween_property(holder, "position", offset, move_time)
	if not linear:
		mv.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if hide_at_end:
		t.tween_callback(func() -> void:
			hazard.active = false
			holder.z_index = 0)
		t.tween_property(holder, "position:y", offset.y + _depth(), rise_time)
	if sink:
		t.tween_callback(func() -> void:
			hazard.active = false
			holder.z_index = 0)
	if return_after > 0.0:
		t.tween_interval(return_after)
		if sink:
			t.tween_callback(func() -> void:
				hazard.active = true
				holder.z_index = 1)
		t.tween_property(holder, "position", Vector2.ZERO, move_time)
		t.tween_callback(func() -> void:
			_set_state(State.BEFORE)
			for z in _zones():
				z.rearm())
	else:
		t.tween_callback(func() -> void: _set_state(State.AFTER))


## Memory: a groove showing the row's full travel (start to end, both ends ticked).
func memory_shapes() -> Array[Dictionary]:
	var w := count * 24.0
	if is_zero_approx(offset.y):
		var y := spikes_pos.y + 15.0              # in the grass under the row
		var a := minf(spikes_pos.x, spikes_pos.x + offset.x)
		var b := maxf(spikes_pos.x + w, spikes_pos.x + offset.x + w)
		return [{"groove": [Vector2(a, y), Vector2(b, y)]}]
	var c := spikes_pos + Vector2(w / 2.0, 6.0)
	return [{"groove": [c, c + offset]}]


## World-space rect of the row now (validators, tests).
func row_rect() -> Rect2:
	return Rect2(global_position + spikes_pos + holder.position, Vector2(count * 24, 15 if tall and not ceiling else 12))


func _draw() -> void:
	super()
	if Game.debug_overlay:
		draw_rect(Rect2(spikes_pos + offset, Vector2(count * 24, 12)), UiTheme.C.red, false, 1.0)


## VTC: a visible row's twitch before it slides (shown as nothing while tells are off).
func pre_motion_time() -> float:
	return maxf(twitch_time, 0.0) if not start_hidden else 0.0
