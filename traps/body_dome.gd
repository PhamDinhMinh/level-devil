class_name BodyDome
extends TrapBase
## Phase 4.2 Body Rule (reference L9 Size Domes): entering the dome changes Nib's body form.
## After `delay` the body grows or shrinks over `grow_time` (gradual, around the
## feet, never into a solid: Player.set_body_scale stops growing instead). `revert_after` > 0
## turns the form back to normal that many seconds after it is complete (reference L9 S2: ≈ 1.3 s,
## no cue; L9 S4 ≈ 2 s held, then a 1.2 s shrink). Our stages add the cue (design rule), not the
## engine. Death or Restart always resets the form.
## Forms (scale ×, run ×, jump ×, gravity ×, fall cap ×), ratios from the reference (batch 2 U8):
##   TALL       ×(1, 2)       hits low ceilings (L9 S1)
##   TINY       ×(0.5, 0.25)  ≈ 8 pt; fits narrow holes, low jump (L9 S2, S5)
##   THIN       ×(0.5, 1)     drops down narrow shafts, falls into cracks (L9 S3)
##   WIDE       ×(9, 1)       walks over pits narrower than itself, normal jump (L9 S3)
##   WIDE_FLAT  ×(14, 0.4)    very wide and flat (L9 S5 chamber peak)
##   VERY_WIDE  ×(40, 1)      grows until the walls stop it (Player clamps at solids; L9 S4)
##   NORMAL     back to ×1 (a dome that undoes another one)
## `custom_scale` (non-zero) replaces the preset scale; the multipliers stay the preset's.
## Growth is steady over `grow_time` (reference: 0.9 s wide, ≈ 2.5–2.8 s very wide); `delay` before it
## (reference 0.1–0.6 s). No form slows the fall unless `fall_k` < 1 is set (none was measured).
## The dome re-arms when Nib leaves it (rearm_on_exit) so it can be used again in one life.

enum Form { TALL, TINY, THIN, WIDE, WIDE_FLAT, VERY_WIDE, NORMAL }

const FORMS := {
	Form.TALL: [Vector2(1, 2), 1.0, 1.0, 1.0, 1.0],
	Form.TINY: [Vector2(0.5, 0.25), 1.0, 0.75, 1.0, 1.0],
	Form.THIN: [Vector2(0.5, 1), 1.0, 1.0, 1.0, 1.0],
	Form.WIDE: [Vector2(9, 1), 1.0, 1.0, 1.0, 1.0],
	Form.WIDE_FLAT: [Vector2(14, 0.4), 1.0, 1.0, 1.0, 1.0],
	Form.VERY_WIDE: [Vector2(40, 1), 1.0, 1.0, 1.0, 1.0],
	Form.NORMAL: [Vector2(1, 1), 1.0, 1.0, 1.0, 1.0],
}

@export var dome_rect := Rect2(100, 240, 96, 48)
@export var form: Form = Form.TALL
@export var delay := 0.6
@export var grow_time := 0.3
@export var revert_after := 0.0
@export var rearm_on_exit := true
@export var custom_scale := Vector2.ZERO
@export var fall_k := 1.0                  ## × max fall speed while the form lasts (1 = normal).
## Growth that a solid stops kills Nib (squashed against a spiked block, reference L9 S1 R4). Off by
## default: a body that meets a wall simply stops growing (L9 S4).
@export var crush := false
## Duration of the revert to normal (0 = grow_time). Reference L9 S4: held ≈ 2 s, shrink ≈ 1.2 s.
@export var revert_time := 0.0
## Validator only (never collision): floors the changed body makes usable, e.g. a gap a wide body
## bridges or the stems only a wide body reaches. Stage-local.
@export var reach_rects: Array[Rect2] = []

signal form_applied(trap: BodyDome, form: Form)
signal form_reverted(trap: BodyDome)

var applied_count := 0
var reverted_count := 0
var _zone: TriggerZone
var _inside := false


func _build() -> void:
	def_id = &"body_dome"
	_zone = _add_zone(dome_rect, "Dome")
	_zone.one_shot = true
	_zone.body_exited.connect(func(b: Node2D) -> void:
		if b is Player:
			_inside = false)
	var v := _DomeVisual.new()
	v.name = "Look"
	v.rect = dome_rect
	add_child(v)


func _restore() -> void:
	applied_count = 0
	reverted_count = 0
	_inside = false


func _on_trigger(p: Player) -> void:
	_cue("trap")
	_inside = true
	var pl := p if p else stage_player()
	if pl == null:
		return
	var f: Array = FORMS[form]
	var from := pl.body_scale
	var to: Vector2 = custom_scale if custom_scale != Vector2.ZERO else f[0]
	var t := _tween()
	t.tween_interval(maxf(0.0, delay))
	var g := _gen
	t.tween_callback(func() -> void:
		if g == _gen and pl.is_active():
			pl.set_form(from, f[1], f[2], f[3], f[4] * fall_k))
	t.tween_method(func(k: float) -> void:
		if g == _gen and pl.is_active():
			var want := from.lerp(to, k)
			var got := pl.set_body_scale(want)
			if crush and (got.x < want.x - 0.01 or got.y < want.y - 0.01):
				pl.die(&"crushed"), 0.0, 1.0, maxf(0.01, grow_time))
	t.tween_callback(func() -> void:
		if g != _gen or not pl.is_active():
			return
		applied_count += 1
		form_applied.emit(self, form)
		if revert_after > 0.0:
			_after(revert_after, func() -> void: _revert(pl))
		else:
			_done())


func _revert(pl: Player) -> void:
	if not pl.is_active():
		return
	var from := pl.body_scale
	var t := _tween()
	var g := _gen
	t.tween_method(func(k: float) -> void:
		if g == _gen and pl.is_active():
			pl.set_body_scale(from.lerp(Vector2.ONE, k)), 0.0, 1.0,
		maxf(0.01, revert_time if revert_time > 0.0 else grow_time))
	t.tween_callback(func() -> void:
		if g != _gen or not pl.is_active():
			return
		pl.set_form(pl.body_scale)       # multipliers back to ×1 (scale stays where it got to)
		reverted_count += 1
		form_reverted.emit(self)
		_done())


## Ready for another use in the same life once Nib has left the dome.
func _done() -> void:
	if not rearm_on_exit:
		_set_state(State.AFTER)
		return
	_set_state(State.BEFORE)
	if not _inside:
		_zone.rearm()
	else:
		_zone.body_exited.connect(func(_b: Node2D) -> void:
			if state == State.BEFORE:
				_zone.rearm(), CONNECT_ONE_SHOT)


func can_hurt() -> bool:
	return false


func floor_only_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for r in reach_rects:
		out.append(Rect2(r.position + position, r.size))
	return out


func trigger_rects() -> Array[Rect2]:
	return [Rect2(dome_rect.position + position, dome_rect.size)]


## Dome look: a translucent half-capsule over the rect (one look for every form: the form is not
## shown — Visual Trap Consistency, no answer-revealing hint).
class _DomeVisual extends Node2D:
	var rect := Rect2()

	func _draw() -> void:
		var c := Color(UiTheme.C.blue, 0.22)
		var r := minf(rect.size.x / 2.0, rect.size.y)
		draw_rect(Rect2(rect.position + Vector2(0, r), Vector2(rect.size.x, rect.size.y - r)), c)
		draw_circle(Vector2(rect.get_center().x, rect.position.y + r), r, c)
		draw_arc(Vector2(rect.get_center().x, rect.position.y + r), r, PI, TAU, 24, UiTheme.C.gp_hazard, 2.0)
