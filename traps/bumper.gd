class_name Bumper
extends TrapBase
## Turnaround bumper (Batch 03; reference L12, docs/research/batch03_l12_measured.md §A5). An invisible
## piece laid over a stub or block face that is drawn by the terrain or a MovingBlock. When Nib, in the
## flight auto-run (Player.flight_dir ≠ 0), comes within `margin` pt of its face (his collider's leading
## edge; the reference turned Nib ≈ 9 px before a stub tip, ≈ 15 px before a block face), his run is
## reversed (Player.turn_around); margin 0 = on contact. Plain terrain (a pillar) never turns him: it just blocks.
##   rect        the stub / block (stage coords). Both side faces turn Nib unless `side` limits it:
##               +1 = only the left face (Nib running right), −1 = only the right face.
##   v_margin    extra vertical reach above and below the rect (0 = Nib's collider must overlap it).
##   attach_to   a MovingBlock that carries the stub: the rect moves with the block's offset, and a hidden
##               block turns nobody (a retracted stub does not turn Nib, §A5).
##   max_turns   turns per life (0 = unlimited).
## As a trigger: the first turn of a life fires the trap (signal triggered, so fire_with / armed_by chain
## to it), and every turn emits bumped(bumper, n): chain one turn with fire_signal = "bumped" and
## fire_count = n. It cannot hurt. Resets every life.

signal bumped(bumper: Bumper, count: int)

## margin 0 = contact: the collision stops Nib a hair short of the face (CharacterBody2D safe margin ≈ 0.08 pt),
## so a zero margin counts a gap up to this as touching. Nonzero margins are used as they are.
const CONTACT_GAP := 0.5

@export var rect := Rect2(600, 200, 24, 48)
@export var margin := 9.0
@export var v_margin := 0.0
@export_range(-1, 1) var side := 0
@export var attach_to: NodePath
@export var max_turns := 0

var turns := 0
var _block: MovingBlock


func _build() -> void:
	def_id = &"bumper"


func _restore() -> void:
	turns = 0


func _connect_chain() -> void:
	super()
	_block = get_node_or_null(attach_to) as MovingBlock if not attach_to.is_empty() else null


## The bumper rect now (global), or an empty rect when its block is hidden.
func current_rect() -> Rect2:
	var r := Rect2(rect.position + global_position, rect.size)
	if _block:
		if not _block.body.visible:
			return Rect2()
		r.position += _block.offset
	return r


func _physics_process(_d: float) -> void:
	if not enabled or (max_turns > 0 and turns >= max_turns):
		return
	var p := stage_player()
	if p == null or not p.is_active() or not p.flight or p.flight_dir == 0:
		return
	var dir := p.flight_dir
	if side != 0 and side != dir:
		return
	var r := current_rect()
	if not r.has_area():
		return
	var f := p.feet_rect()
	if f.end.y <= r.position.y - v_margin or f.position.y >= r.end.y + v_margin:
		return
	var lead := f.end.x if dir > 0 else f.position.x
	var face := r.position.x if dir > 0 else r.end.x
	var gap := (face - lead) * dir
	var reach := margin if margin > 0.0 else CONTACT_GAP
	if gap > reach or gap < -(r.size.x + f.size.x):
		return
	if not p.turn_around():
		return
	turns += 1
	if state == State.BEFORE:
		fire(p)
	bumped.emit(self, turns)


func _on_trigger(_player: Player) -> void:
	pass


func can_hurt() -> bool:
	return false


func _draw() -> void:
	super()
	if Game.debug_overlay:
		draw_rect(rect, UiTheme.C.tech_trigger, false, 1.0)
