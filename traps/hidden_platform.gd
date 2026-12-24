class_name HiddenPlatform
extends TrapBase
## Hidden Platform (batch 1 engine foundation). An invisible solid (or one-way) platform.
##   reveal        NEVER      stays invisible
##                 ON_CONTACT shows itself the first time the player stands on it (our fairness
##                            upgrade over invisible stones: the player sees what held them)
##                 ALWAYS     visible from the start (a normal platform that can still act)
##                 ON_HEAD    Batch 06 (reference L29 S3): shows itself when his head hits it from below
##   keep_revealed a revealed platform stays visible after a death (like fake_floor's outline);
##                 an active Restart Stage hides it again, the same clean slate as memory marks.
##                 R1.3 HINT-01: only while GameplayPolicy.keep_revealed is on (off by default),
##                 so a found secret path hides again on every new life
##   on fire (trigger_rect, chains):
##                 VANISH     blinks blink_count × blink_time, then is gone (not solid) for the life
##                 MOVE       slides by move_offset in move_time (a dodging stepping stone)
##   wobble_time   telegraph before the action (0 = none)
##   flash_time    after a MOVE, a still-hidden platform shows itself this long at its new place
##                 (the tell that it moved; 0 = none)

enum Reveal { NEVER, ON_CONTACT, ALWAYS, ON_HEAD }
enum Action { NONE, VANISH, MOVE, APPEAR }

@export var platform_rect := Rect2(384, 264, 48, 24)
@export var one_way := false
@export var reveal: Reveal = Reveal.ON_CONTACT
@export var keep_revealed := false
@export var trigger_rect := Rect2()
@export var action: Action = Action.NONE
@export var move_offset := Vector2(24, 0)
@export var move_time := 0.2
@export var wobble_time := 0.0
@export var flash_time := 0.0
@export var blink_count := 2
@export var blink_time := 0.1
## Phase 4.4 (reference L16 S3): the cell is drawn as a pickup ember at its centre, always, also once Nib stands on
## it: the same look as a real pickup (the trap is which is which). The solid cell itself stays invisible.
@export var dot_look := false
## Batch 05 (L023·4): drawn as an ordinary dashed one-way line (OneWayPlatform), so one that gives way looks like the rest.
@export var line_look := false
## Batch 05 (reference L24 S4): false = a MOVE slides the platform under Nib, it does not take him along.
@export var carry := true
## Batch 05 (reference L25), all off by default:
##   fake         drawn like every other line, but Nib falls through it (it never collides)
##   linear       a MOVE runs at constant speed instead of easing out
##   behind       drawn behind the terrain (a step that slides out of a ledge)
##   APPEAR       action: the platform is not there (not drawn, not solid) until it fires; stay_time > 0 = it goes again
##                that many seconds later, for the rest of the life
## Batch 08 (reference L33 S4: a ladder that comes with the slab below), off by default:
##   appear_with  not there (not drawn, not solid) until that trap has triggered; then an ordinary platform with its own action
@export var appear_with: NodePath
## Batch 12 (reference L42 S4: a step slides back when the next one comes out), off by default:
##   back_with    after a MOVE it slides back to its first place, in the same time, when that trap has triggered
@export var back_with: NodePath
@export var fake := false
@export var linear := false
@export var behind := false
@export var stay_time := 0.0
@export var dot_radius := 7.0
@export var dot_color := Color("#F2A516")

var body: StaticBody2D               ## An AnimatableBody2D, or a plain StaticBody2D with carry off.
var shape: CollisionShape2D
var revealed := false
var contact_count := 0
var _vis: BlockVisual
var _ever_revealed := false
var _was_on := false


func _build() -> void:
	def_id = &"hidden_platform"
	if carry:
		var ab := AnimatableBody2D.new()
		ab.sync_to_physics = true
		body = ab
	else:
		body = StaticBody2D.new()
	body.name = "Platform"
	body.collision_layer = (1 << 5) if one_way else (1 << 0)
	body.collision_mask = 0
	add_child(body)
	shape = CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = platform_rect.size
	shape.shape = s
	shape.position = platform_rect.position + platform_rect.size / 2.0
	shape.one_way_collision = one_way
	shape.one_way_collision_margin = 4.0
	body.add_child(shape)
	_vis = BlockVisual.new()
	_vis.rect = platform_rect
	_vis.bleed_bottom = 0.0
	if line_look:
		_vis.look = BlockVisual.Look.LINE
	body.add_child(_vis)
	if behind:
		_vis.z_index = 0        # after add_child: BlockVisual._ready sets z 1
	if dot_look:
		var dot := Node2D.new()
		dot.name = "Dot"
		dot.z_index = 1
		dot.position = platform_rect.get_center()
		dot.draw.connect(func() -> void: Pickup.paint_ember(dot, Vector2.ZERO, dot_radius, dot_color))
		body.add_child(dot)
	if trigger_rect.size != Vector2.ZERO:
		_add_zone(trigger_rect)
	if not appear_with.is_empty():
		_connect_appear.call_deferred()
	if not back_with.is_empty():
		_connect_back.call_deferred()


func _connect_appear() -> void:
	var src := get_node_or_null(appear_with) as TrapBase
	if src:
		src.triggered.connect(func(_t: TrapBase) -> void: _set_present(true))


func _connect_back() -> void:
	var src := get_node_or_null(back_with) as TrapBase
	if src:
		src.triggered.connect(func(_t: TrapBase) -> void:
			if state != State.BEFORE:
				_tween().tween_property(body, "position", Vector2.ZERO, maxf(0.01, move_time)))


func _restore() -> void:
	body.position = Vector2.ZERO
	_vis.position = Vector2.ZERO
	_set_present(action != Action.APPEAR and appear_with.is_empty())
	_was_on = false
	_set_revealed(reveal == Reveal.ALWAYS or (keep_revealed and GameplayPolicy.keep_revealed and _ever_revealed))


## There (drawn and solid) or gone. A fake platform is only ever drawn.
func _set_present(on: bool) -> void:
	body.visible = on
	shape.set_deferred("disabled", not on or fake)


## Active Restart Stage: what the player found is forgotten with the memory marks, so a
## keep_revealed platform is hidden again (a death still keeps it).
func forget_memory() -> void:
	super()
	_ever_revealed = false
	_set_revealed(reveal == Reveal.ALWAYS)


func _set_revealed(on: bool) -> void:
	revealed = on
	_vis.visible = on
	if on:
		_ever_revealed = true


func _physics_process(_d: float) -> void:
	var p := stage_player()
	if p == null or not p.is_active() or shape.disabled:
		_was_on = false
		return
	var on := is_standing(p)
	if on and not _was_on:
		contact_count += 1
		if reveal == Reveal.ON_CONTACT and not revealed:
			_set_revealed(true)
	_was_on = on
	if reveal == Reveal.ON_HEAD and not revealed and is_bumped(p):
		_set_revealed(true)


## His head is against the underside (a jump that ends there).
func is_bumped(p: Player) -> bool:
	var r := current_rect()
	var f := p.feet_rect()
	var head := f.end.y - p.tuning.collider_size.y
	return p.is_on_ceiling() and absf(head - r.end.y) <= 2.0 and f.end.x > r.position.x and f.position.x < r.end.x


func is_standing(p: Player) -> bool:
	var r := current_rect()
	var f := p.feet_rect()
	return p.is_on_floor() and absf(f.end.y - r.position.y) <= 2.0 and f.end.x > r.position.x and f.position.x < r.end.x


func current_rect() -> Rect2:
	return Rect2(global_position + platform_rect.position + body.position, platform_rect.size)


func _on_trigger(player: Player) -> void:
	var cue := "creak" if action == Action.VANISH else "trap"
	var t := _tween()
	_announce_before(cue, player)
	_wobble_or_wait(t, _vis, wobble_time)   # VTC: tells off → the same wait, no wobble
	match action:
		Action.VANISH:
			if tells():
				for k in blink_count:
					t.tween_callback(func() -> void: body.visible = false)
					t.tween_interval(maxf(0.1, blink_time) / 2.0)
					t.tween_callback(func() -> void: body.visible = true)
					t.tween_interval(maxf(0.1, blink_time) / 2.0)
			elif blink_count > 0:
				t.tween_interval(blink_count * maxf(0.1, blink_time))   # VTC: the blink's time, no blink
			_announce_after(t, cue, player)
			t.tween_callback(func() -> void:
				_set_present(false)
				_set_state(State.AFTER))
		Action.APPEAR:
			_announce_after(t, cue, player)
			t.tween_callback(func() -> void: _set_present(true))
			if stay_time > 0.0:
				t.tween_interval(stay_time)
				t.tween_callback(func() -> void: _set_present(false))
			t.tween_callback(func() -> void: _set_state(State.AFTER))
		Action.MOVE:
			_announce_after(t, cue, player)
			var mv := t.tween_property(body, "position", move_offset, maxf(0.01, move_time))
			if not linear:
				mv.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			if flash_time > 0.0:
				t.tween_callback(func() -> void:
					if not revealed:
						_vis.visible = true)
				t.tween_interval(flash_time)
				t.tween_callback(func() -> void: _vis.visible = revealed)
			t.tween_callback(func() -> void: _set_state(State.AFTER))
		_:
			_announce_after(t, cue, player)
			t.tween_callback(func() -> void: _set_state(State.AFTER))


func solid_rects() -> Array[Rect2]:
	return [] if one_way or fake else [Rect2(platform_rect.position + position, platform_rect.size)]


func after_rects() -> Array[Rect2]:
	if action == Action.MOVE and not one_way:
		return [Rect2(platform_rect.position + move_offset + position, platform_rect.size)]
	return []


func floor_only_rects() -> Array[Rect2]:
	return [Rect2(platform_rect.position + position, platform_rect.size)] if one_way and not fake else [] as Array[Rect2]


## Batch 05: a line that slides away or comes later changes the way itself; the bot's solution proves the stage.
func dynamic_reach() -> bool:
	return one_way and (action in [Action.MOVE, Action.APPEAR] or not appear_with.is_empty())


func _draw() -> void:
	super()
	if Game.debug_overlay:
		draw_rect(platform_rect, UiTheme.C.tech_collision, false, 1.0)


## VTC: the wait between the trigger and the motion (shown as nothing while tells are off).
func pre_motion_time() -> float:
	return maxf(wobble_time, 0.0) + (blink_count * maxf(0.1, blink_time) if action == Action.VANISH else 0.0)
