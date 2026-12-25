class_name LifeRecorder
extends Node
## Batch 20 (Level 049 "Déjà Vu", docs/research/batch17_l049_design.md R49-0): the room remembers his last lives. One entry per physics
## frame while Nib is active (from the frame control comes back to the frame he dies): feet, facing, sprite frame, grounded, gravity sign.
## A life that ends in the door is dropped (there is no next life). At most MAX_FRAMES frames (60 s); `keep` lives are held, the newest first.
## Made by the Stage only when a `ghost` trap is in it; dropped by the pause menu's Restart (forget, like a memory mark) and with the Stage
## instance (a stage change). Nothing of it is ever saved or shown anywhere but in the room, by the ghost.
## Runs after Nib (process_physics_priority), so frame k of a life is where he stood at the end of frame k.

const MAX_FRAMES := 3600
const PRIORITY := 50
const F_FRAME := 0x0F        ## bits 0–3: Player.FRAMES index
const F_LEFT := 0x10         ## facing left
const F_GROUND := 0x20       ## on the floor
const F_FLIP := 0x40         ## gravity flipped

var stage: Stage
var keep := 1
var lives: Array[Dictionary] = []   ## newest first: {"x": PackedFloat32Array, "y": PackedFloat32Array, "f": PackedByteArray, "n": int}
var _x := PackedFloat32Array()
var _y := PackedFloat32Array()
var _f := PackedByteArray()
var _on := false
var _died := false


func _ready() -> void:
	process_physics_priority = PRIORITY
	if stage and stage.player:
		stage.player.died.connect(func(_c: StringName) -> void: _died = true)


func _physics_process(_d: float) -> void:
	var p := stage.player if stage else null
	if p == null:
		return
	if p.is_active():
		if not _on:
			_on = true
			_died = false
			_x.clear()
			_y.clear()
			_f.clear()
		if _x.size() < MAX_FRAMES:
			_x.append(p.global_position.x)
			_y.append(p.global_position.y)
			_f.append(_flags(p))
	elif _on:
		_close()


func _flags(p: Player) -> int:
	var f := 0
	var sf := p.sprite.sprite_frames
	if sf and sf.has_animation(p.sprite.animation):
		var tex := sf.get_frame_texture(p.sprite.animation, p.sprite.frame) as AtlasTexture
		if tex:
			f = clampi(int(tex.region.position.x / Player.CELL.x), 0, 15)
	if p.facing < 0:
		f |= F_LEFT
	if p.is_on_floor():
		f |= F_GROUND
	if p.is_flipped():
		f |= F_FLIP
	return f


## The life has ended: a death is kept, anything else (the door, a halt) is dropped.
func _close() -> void:
	_on = false
	if _died and _x.size() > 0:
		lives.push_front({"x": _x.duplicate(), "y": _y.duplicate(), "f": _f.duplicate(), "n": _x.size()})
		while lives.size() > maxi(keep, 1):
			lives.pop_back()
	_died = false


## The i-th last life (1 = the last one), or {} when there is none.
func life(i: int) -> Dictionary:
	return lives[i - 1] if i >= 1 and i <= lives.size() else {}


## Restart: a clean slate, as for the memory marks.
func forget() -> void:
	lives.clear()
	_on = false
	_died = false
	_x.clear()
	_y.clear()
	_f.clear()


## Bytes held (tests: the ceiling of the proposal is 72 KB for two lives).
func bytes() -> int:
	var n := 0
	for l in lives:
		n += int(l.n) * 9
	return n + _x.size() * 9
