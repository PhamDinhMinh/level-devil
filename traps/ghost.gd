class_name Ghost
extends TrapBase
## Batch 20 (Level 049 "Déjà Vu", docs/research/batch17_l049_design.md R49-0): the ghost of one of his last lives. After his first death
## in a stage a transparent Nib (the official sprite, `alpha`, no tint) appears at the spawn `lag` s after control returns and replays that
## life frame by frame, from the Stage's LifeRecorder. It is a replay, not a body with physics: it ignores terrain and traps.
##   life       1 = the last life, 2 = the one before it (049·5 has both)
##   lag        s after control returns before it appears (the recording's frame 0 is Nib at the spawn)
##   speed      replay speed (2.0: "the dead know the way")
##   reverse    it appears where he died and runs the life backwards to the spawn (a fall is a rise)
##   touch      NONE (it passes through him) · KILLS (its 20 × 32 hurt box kills him on touch) · SOLID (a 24 × 36 body he can stand on)
##   presses    every TriggerZone takes it for a Nib (GhostBody on the player layer)
##   hunted     a HuntingSlab with `hunts` = this goes for it while it is in the room
##   end        VANISH (gone after the fade) · STAY (keeps standing where the recording ends; does nothing)
##   max_time   s of the recording that are replayed at most (a longer life gives a ghost that ends there)
##   fade       s of fading at the end; during the fade it does nothing (no kill, no press, not hunted)
## Its trap state stays BEFORE for ever (suite 19's trap-state check after a death holds); a life with no recording has no ghost.
## Restart (Stage.restart → LifeRecorder.forget) forgets every ghost; a death does not. Deterministic: the recorded positions, nothing else.

signal appeared(g: Ghost)
signal ended(g: Ghost)

enum Touch { NONE, KILLS, SOLID }
enum End { VANISH, STAY }
enum Phase { WAIT, SHOW, FADE, DONE }

const HURT := Vector2(20, 32)        ## 2 pt inside Nib's 24 × 36
const SPAWN_FRAMES := 4              ## frames per spawn picture before the replay

@export var life := 1
@export var lag := 0.5
@export var speed := 1.0
@export var reverse := false
@export var touch: Touch = Touch.NONE
@export var presses := false
@export var hunted := false
@export var end: End = End.VANISH
@export var max_time := 60.0
@export var fade := 0.2
@export var alpha := 0.45

var art: Sprite2D
var body: GhostBody
var solid: AnimatableBody2D
var solid_shape: CollisionShape2D
var feet := Vector2.ZERO             ## Where it stands now (stage coords), the recording's point
var grounded := false
var moved := false                   ## Its feet moved in this frame
var phase: Phase = Phase.DONE
var rec: Dictionary = {}
var kills := 0                       ## Nibs it has killed in this stage visit (tests)
var _t := 0                          ## Frames since control came back in this life
var _fade_left := 0.0
static var _frames: Array[AtlasTexture] = []


func _build() -> void:
	def_id = &"ghost"
	process_physics_priority = LifeRecorder.PRIORITY - 1      # after Nib, before the recorder
	if _frames.is_empty():
		for f in Player.FRAMES:
			_frames.append(Player.frame_texture(f))
	art = Sprite2D.new()
	art.name = "Art"
	art.texture = _frames[0]
	art.centered = false
	art.offset = -Player.FEET
	art.scale = Vector2.ONE * Player.ART_SCALE
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.z_index = 1
	art.visible = false
	add_child(art)
	body = GhostBody.new()
	body.name = "Body"
	body.ghost = self
	body.collision_layer = 0
	body.collision_mask = 0
	body.sync_to_physics = false
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(24, 36)
	cs.shape = r
	cs.position = Vector2(0, -18)
	body.add_child(cs)
	add_child(body)
	solid = AnimatableBody2D.new()
	solid.name = "Solid"
	solid.collision_layer = 1 << 0
	solid.collision_mask = 0
	solid.sync_to_physics = false
	solid_shape = CollisionShape2D.new()
	var r2 := RectangleShape2D.new()
	r2.size = Vector2(24, 36)
	solid_shape.shape = r2
	solid_shape.position = Vector2(0, -18)
	solid_shape.disabled = true
	solid.add_child(solid_shape)
	add_child(solid)


func _restore() -> void:
	phase = Phase.WAIT
	rec = {}
	_t = 0
	_fade_left = 0.0
	moved = false
	grounded = false
	art.visible = false
	art.modulate = Color(1, 1, 1, alpha)
	body.collision_layer = 0
	solid_shape.set_deferred("disabled", true)


func _recorder() -> LifeRecorder:
	var st := stage_node()
	return st.recorder if st else null


## True while it is replaying (it kills, presses, is hunted; the door of 049·5 counts it).
func is_showing() -> bool:
	return phase == Phase.SHOW


## What it is doing, for traces and tests.
func moment() -> String:
	return String(Phase.keys()[phase])


func is_pressing() -> bool:
	return presses and phase == Phase.SHOW


## True while there is (or will be) a ghost in the room this life: it has a recording and has not faded out yet.
func pending() -> bool:
	if phase == Phase.DONE:
		return false
	if phase == Phase.WAIT and rec.is_empty():
		var r := _recorder()
		return r != null and not r.life(life).is_empty()
	return true


func _frames_n() -> int:
	return mini(int(rec.n), int(max_time * 60.0))


func _physics_process(delta: float) -> void:
	moved = false
	if phase == Phase.DONE:
		return
	var p := stage_player()
	if p == null or not p.is_active():
		return
	if _t == 0:
		var r := _recorder()
		rec = r.life(life) if r else {}
		if rec.is_empty() or int(rec.n) <= 0:
			phase = Phase.DONE
			return
	_t += 1
	var lag_f := int(round(lag * 60.0))
	var n := _frames_n()
	match phase:
		Phase.WAIT:
			var pre := lag_f - _t
			if pre < 2 * SPAWN_FRAMES and pre >= 0:
				_place(n - 1 if reverse else 0, true)
				art.texture = _frames[Player.FRAMES.find("spawn1" if pre >= SPAWN_FRAMES else "spawn2")]
				art.visible = true
			if _t >= lag_f:
				phase = Phase.SHOW
				_set_body(true)
				appeared.emit(self)
				_step(p, n, 0)
		Phase.SHOW:
			var k := int(floor((_t - lag_f) * speed))
			if k >= n:
				_begin_fade()
			else:
				_step(p, n, k)
		Phase.FADE:
			_fade_left -= delta
			art.modulate.a = alpha * clampf(_fade_left / maxf(fade, 0.001), 0.0, 1.0)
			if _fade_left <= 0.0:
				_finish()


func _step(p: Player, n: int, k: int) -> void:
	_place(n - 1 - k if reverse else k, false)
	art.visible = true
	if touch == Touch.KILLS and p.is_active() and _hurt_rect().intersects(_nib_hurt(p)):
		kills += 1
		art.modulate.a = 0.9                         # the cause shows: a Nib forms on him
		p.die(&"ghost")


func _place(i: int, still: bool) -> void:
	var at := Vector2(rec.x[i], rec.y[i])
	moved = not still and at != feet
	feet = at
	var f: int = rec.f[i]
	grounded = (f & LifeRecorder.F_GROUND) != 0
	art.texture = _frames[f & LifeRecorder.F_FRAME]
	art.flip_h = (f & LifeRecorder.F_LEFT) != 0
	var flipped := (f & LifeRecorder.F_FLIP) != 0
	art.flip_v = flipped
	art.offset = -Player.FEET if not flipped else Vector2(-Player.FEET.x, -(Player.CELL.y - Player.FEET.y))
	art.position = feet
	body.position = feet
	solid.position = feet


func _set_body(on: bool) -> void:
	body.collision_layer = (1 << 1) if on and presses else 0
	solid_shape.set_deferred("disabled", not (on and touch == Touch.SOLID))


func _begin_fade() -> void:
	phase = Phase.FADE
	_set_body(false)
	_fade_left = maxf(fade, 0.0)
	if _fade_left <= 0.0:
		_finish()


func _finish() -> void:
	phase = Phase.DONE
	if end == End.VANISH:
		art.visible = false
	else:
		art.modulate.a = alpha
	ended.emit(self)


func _hurt_rect() -> Rect2:
	return Rect2(feet - Vector2(HURT.x / 2.0, HURT.y + 1.0), HURT)


func _nib_hurt(p: Player) -> Rect2:
	var hs := p.tuning.hurtbox_size * p.body_scale
	var top := p.global_position.y - hs.y - 1.5 if not p.is_flipped() else p.global_position.y + 1.5
	return Rect2(Vector2(p.global_position.x - hs.x / 2.0, top), hs)


func can_hurt() -> bool:
	return touch == Touch.KILLS


func dynamic_reach() -> bool:
	return touch == Touch.SOLID


func _draw() -> void:
	super()
	if Game.debug_overlay and phase == Phase.SHOW:
		draw_rect(_hurt_rect(), Color(0.6, 0.2, 1.0, 0.35))
