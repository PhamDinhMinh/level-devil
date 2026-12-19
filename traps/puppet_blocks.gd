class_name PuppetBlocks
extends TrapBase
## Batch 05 (reference L21 S5 "the buttons drive the blocks, not Nib", docs/research/batch05_l21_measured.md
## R21-5-1 … R21-5-5): a group of MovingBlocks driven by the player's buttons on a grid. Nib never walks or jumps:
## a ControlRule with jump_mode = REMAP and move_mode = REMAP names this node in its remap_targets, so every Jump
## press calls pulse() and every Left / Right press calls pulse_move(dir). It is the same input path as every other
## control rule (keyboard, gamepad, touch buttons and the SolutionBot all press the real actions).
##   blocks        the MovingBlocks of the group at the start of a life (in move order)
##   cell          one press = one cell (pt) whatever the press's length; step_time s per cell (linear)
##   lockout       a press during a step or within lockout s after it is dropped (no input buffer, R21-5-2)
##   bounds        a step that would put any block of the group outside this rect (stage coords) is dropped
##   join_block    a hidden MovingBlock (start_hidden) that pops in from its centre (pop_time s, MovingBlock.pop_in)
##                 join_delay s after the join_after-th lift of a life and moves with the group from then on
##                 (R21-5-3). The group takes no press until it has grown. 0 / empty = none.
## Each member moves through MovingBlock.slide_to, so a member's own options decide what Nib feels: carry_x = false
## lifts a rider but never carries him sideways (R21-5-5: Left slides the block from under him), push shoves him
## (the pusher, Right) and crush kills him against a ceiling or a wall (R21-5-4).
## Signals: lifted(trap, n) on the n-th accepted lift of a life, slid(trap, n) on the n-th accepted Left / Right (its
## direction in last_dir),
## joined(trap) when join_block starts to pop in. Other traps follow them with fire_with + fire_signal (+ fire_count).
## The first accepted press of a life fires the trap (TRIGGERED). Presses come only from a live Nib (the ControlRule
## path), so nothing moves during the death screen. The blocks reset themselves (stage reset); this node clears its
## counters and the group.

@export var blocks: Array[NodePath] = []
@export var cell := 48.0
@export var step_time := 0.2
@export var lockout := 0.1
@export var bounds := Rect2()
@export var join_block: NodePath
@export var join_after := 0
@export var join_delay := 0.08
@export var pop_time := 0.27

signal lifted(trap: PuppetBlocks, n: int)
signal slid(trap: PuppetBlocks, n: int)
signal joined(trap: PuppetBlocks)

var lifts := 0          ## Accepted lifts this life.
var slides := 0         ## Accepted Left / Right steps this life.
var dropped := 0        ## Presses dropped this life (busy or out of bounds; tests).
var busy := false
var last_dir := 0       ## Direction of the last accepted Left / Right step (−1 / +1).
var members: Array[MovingBlock] = []
var _cells: Dictionary = {}     ## MovingBlock → its offset target (the grid place it is moving to / stands on).


func _build() -> void:
	def_id = &"puppet_blocks"


func _restore() -> void:
	lifts = 0
	slides = 0
	dropped = 0
	busy = false
	last_dir = 0
	members.clear()
	_cells.clear()
	if not is_inside_tree():
		return
	for np in blocks:
		var b := get_node_or_null(np) as MovingBlock
		if b and not b in members:
			members.append(b)
			_cells[b] = Vector2.ZERO


## Jump: lift the group one cell.
func pulse() -> void:
	if _step(Vector2(0.0, -cell)):
		lifts += 1
		lifted.emit(self, lifts)
		if join_after > 0 and lifts == join_after:
			_join()


## Left (−1) / Right (+1): slide the group one cell.
func pulse_move(dir: int) -> void:
	if dir == 0:
		return
	if _step(Vector2(signf(dir) * cell, 0.0)):
		slides += 1
		last_dir = signi(dir)
		slid.emit(self, slides)


func _step(d: Vector2) -> bool:
	if not enabled or members.is_empty():
		return false
	var p := stage_player()
	if busy or p == null or not p.is_active():
		dropped += 1
		return false
	if bounds.has_area():
		for b in members:
			var r := _rect_at_cell(b, _cells[b] + d)
			if not bounds.grow(0.5).encloses(r):
				dropped += 1
				return false
	if state == State.BEFORE:
		trigger_count += 1
		_set_state(State.TRIGGERED)
		triggered.emit(self)
	busy = true
	for b in members:
		_cells[b] = _cells[b] + d
		b.slide_to(_cells[b], step_time)
	_after(step_time + lockout, func() -> void: busy = false)
	return true


func _rect_at_cell(b: MovingBlock, off: Vector2) -> Rect2:
	return Rect2(b.block_rect.position + b.position + off, b.block_rect.size)


func _join() -> void:
	var b := get_node_or_null(join_block) as MovingBlock if not join_block.is_empty() else null
	if b == null or b in members:
		return
	busy = true
	_after(join_delay, func() -> void:
		b.pop_in(pop_time)
		members.append(b)
		_cells[b] = b.offset
		joined.emit(self))
	# the group waits for the pop-in: a press before it has grown is dropped (R21-5-2, 171.78)
	_after(maxf(step_time + lockout, join_delay + pop_time), func() -> void: busy = false)


## The group is moved by the buttons: the static reachability estimate has no model of it.
func dynamic_reach() -> bool:
	return true


func can_hurt() -> bool:
	return true      # its blocks drop Nib into the void and crush him
