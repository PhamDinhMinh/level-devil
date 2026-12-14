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

var holder: Node2D
var hazard: Hazard


func _build() -> void:
	def_id = &"sliding_hazard"
	holder = Node2D.new()
	holder.name = "Row"
	holder.z_index = 1
	add_child(holder)
	for i in count:
		var s := Sprite2D.new()
		s.texture = Spikes.TEX_TALL if tall else Spikes.TEX
		s.centered = false
		s.scale = Vector2(3, 3)
		s.position = spikes_pos + Vector2(i * 24, 0)
		holder.add_child(s)
	hazard = Hazard.new()
	if visual_hazard:
		var rs := Spikes.tooth_rects(count, tall)
		for i in rs.size():
			rs[i].position += spikes_pos
		hazard.rect = rs[0]
		hazard.extra = rs.slice(1)
	else:
		hazard.rect = Rect2(spikes_pos + Vector2(3, 4), Vector2(count * 24 - 6, 8))
	holder.add_child(hazard)      # moves with the row
	if trigger_rect.size != Vector2.ZERO:
		_add_zone(trigger_rect)


func _restore() -> void:
	holder.position = Vector2.ZERO


func _on_trigger(_player: Player) -> void:
	_cue("trap")
	var t := _tween()
	if twitch_time > 0.0:
		for i in 4:
			t.tween_property(holder, "position:x", 2.0 if i % 2 == 0 else -2.0, twitch_time / 4.0)
		t.tween_property(holder, "position:x", 0.0, 0.0)
	var mv := t.tween_property(holder, "position", offset, move_time)
	if not linear:
		mv.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if return_after > 0.0:
		t.tween_interval(return_after)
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
	return Rect2(global_position + spikes_pos + holder.position, Vector2(count * 24, 15 if tall else 12))


func _draw() -> void:
	super()
	if Game.debug_overlay:
		draw_rect(Rect2(spikes_pos + offset, Vector2(count * 24, 12)), UiTheme.C.red, false, 1.0)
