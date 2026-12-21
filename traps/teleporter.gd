class_name Teleporter
extends TrapBase
## Phase 4.2 (reference L8 Teleport Tiles, verified 2026-12-15, docs/BATCH_02_UNKNOWN_VERIFICATION.md):
## a tile; touching it dissolves Nib, who reforms at the tile's exit point `travel_time` later
## (reference 0.65–0.70 s) with no speed. An exit in mid-air drops Nib straight down (U3).
##   tile_rect      the tile (stage-local; a thin rect on a floor or wall)
##   exit_feet      where Nib's feet reform (stage-local)
##   exit_follows   the exit is an offset of the tile: when the tile drifts, the exit moves too
##   steps          moves of the tile, MovingBlock style ("to", "time", "wait", "hide", "show"),
##                  each waiting for its "on" event first: "now" (default), "approach" (enter
##                  approach_rect), "use" (the next use of this tile), "signal" (another trap's
##                  signal: "source" NodePath, "signal" name, default "used"; 008·5 hunter)
##   uses_to_fire   the trap fires (chains, `triggered`) on this use (1 = the first). 0 = fire
##                  on the first approach or use, whichever comes first.
##   one_shot       the tile stops working (and is hidden) after its first use
## Fired state starts `steps`. The exit is never shown (no answer-revealing hint).

const ROOM_FLOOR_Y := 720.0

@export var tile_rect := Rect2(0, 288, 48, 6)
@export var exit_feet := Vector2(200, 288)
@export var exit_follows := false
@export var travel_time := 0.65
@export var approach_rect := Rect2()
@export var approach_require: TriggerZone.Require = TriggerZone.Require.ANY
@export var steps: Array[Dictionary] = []
@export var uses_to_fire := 1
@export var one_shot := false
@export var start_hidden := false
## Phase 4.4 (reference L16 S1 / S3, L18 S5): drawn as a solid block of concentric squares instead of the flat slab.
## One look for every teleport block; it is not solid, touching it is a use like any tile.
@export var block_look := false
## Phase 4.4 (reference L16 S3: the moving stamp puts Nib out at fixed places, one further on at each touch): the exit
## of use 1, 2, … of a life; the last one is kept. Empty (default) = exit_feet.
@export var exit_points: Array[Vector2] = []
## Batch 05 (reference L21 S4: the first use of either D stamp loops back, the second use of either goes on): tiles
## of one stage with the same use_group share one use count, and exit_points is indexed by that shared count (the
## n-th use of any tile of the group takes exit n). Each tile keeps its own exits. Empty (default) = own count.
@export var use_group: StringName = &""

## Batch 06 (reference L26 S5: the square that has been the way on twice is a fake the third time): after this many uses in a
## life the tile stays as it is, but touching it does nothing. 0 (default) = no limit.
@export var uses_max := 0

signal used(trap: Teleporter, count: int)

var tile: Node2D
var offset := Vector2.ZERO
var use_count := 0
var group_uses := 0        ## use_group: uses of any tile of the group this life (own use_count otherwise).
var is_hidden := false
var travelling := false
var _step := -1
var _waiting := ""
var _fired_by := ""
var _cooldown := 0.0


func _build() -> void:
	def_id = &"teleporter"
	tile = _TileVisual.new()
	tile.name = "Tile"
	(tile as _TileVisual).rect = tile_rect
	(tile as _TileVisual).block = block_look
	add_child(tile)
	if approach_rect.size != Vector2.ZERO:
		var z := TriggerZone.new()
		z.name = "Approach"
		z.rect = approach_rect
		z.require = approach_require
		add_child(z)
		z.player_entered.connect(func(p: Player) -> void: _event("approach", p))


func _restore() -> void:
	offset = Vector2.ZERO
	tile.position = Vector2.ZERO
	use_count = 0
	group_uses = 0
	travelling = false
	_step = -1
	_waiting = ""
	_fired_by = ""
	_cooldown = 0.0
	_set_hidden(start_hidden)


func _set_hidden(h: bool) -> void:
	is_hidden = h
	tile.visible = not h


## Tile rect now (stage-local).
func current_tile() -> Rect2:
	return Rect2(position + tile_rect.position + offset, tile_rect.size)


## Exit point now (stage-local feet).
func current_exit() -> Vector2:
	var n := group_uses if use_group != &"" else use_count
	var e := exit_feet if exit_points.is_empty() else exit_points[clampi(n - 1, 0, exit_points.size() - 1)]
	return position + e + (offset if exit_follows else Vector2.ZERO)


func _physics_process(delta: float) -> void:
	_cooldown -= delta
	if is_hidden or travelling or not enabled or _cooldown > 0.0 or (uses_max > 0 and use_count >= uses_max):
		return
	var p := stage_player()
	if p == null or not p.is_active():
		return
	var st := stage_node()
	var feet := p.feet_rect()
	feet.position -= st.global_position if st else Vector2.ZERO
	if feet.grow(0.5).intersects(current_tile()):
		_use(p)


func _use(p: Player) -> void:
	travelling = true
	use_count += 1
	if use_group != &"":
		for t in group_members():
			t.group_uses += 1
	_cue("trap")
	p.teleport_out()
	var g := _gen
	var dest := current_exit()
	var st := stage_node()
	var origin := st.global_position if st else Vector2.ZERO
	var t := _tween()
	t.tween_interval(travel_time)
	t.tween_callback(func() -> void:
		if g != _gen:
			return
		travelling = false
		_cooldown = 0.2
		if is_instance_valid(p):
			p.teleport_in(p.free_feet_near(origin + (current_exit() if exit_follows else dest)))
		if one_shot:
			_set_hidden(true))
	used.emit(self, use_count)
	if state == State.BEFORE and (uses_to_fire <= 1 or use_count >= uses_to_fire):
		_fired_by = "use"
		fire(p)
	elif _waiting == "use":
		_waiting = ""
		_continue(_step)


func _event(kind: String, p: Player) -> void:
	if state == State.BEFORE:
		if uses_to_fire == 0:
			_fired_by = kind
			fire(p)
		return
	if _waiting == kind:
		_waiting = ""
		_continue(_step)


func _on_trigger(_p: Player) -> void:
	_run(0)


func _run(i: int) -> void:
	if i >= steps.size():
		_set_state(State.AFTER)
		return
	_step = i
	var on: String = steps[i].get("on", "now")
	if on == "signal":
		_wait_signal(i)
		return
	if on != "now" and not (i == 0 and on == _fired_by):
		_waiting = on
		return
	_continue(i)


## "on": "signal": continue step i when the source trap emits the signal (once, this life only).
func _wait_signal(i: int) -> void:
	var src := get_node_or_null(steps[i].get("source", NodePath())) as Node
	var sig := StringName(steps[i].get("signal", "used"))
	if src == null or not src.has_signal(sig):
		push_warning("Teleporter %s: step %d waits for a missing signal %s" % [name, i, sig])
		return
	_waiting = "signal"
	var g := _gen
	var argc := 0
	for d in src.get_signal_list():
		if d.name == sig:
			argc = (d.args as Array).size()
	var go := func() -> void:
		if g != _gen or _step != i or _waiting != "signal":
			return
		_waiting = ""
		_continue(i)
	src.connect(sig, go.unbind(argc), CONNECT_ONE_SHOT)


func _continue(i: int) -> void:
	var st: Dictionary = steps[i]
	var t := _tween()
	var wait: float = float(st.get("wait", 0.0))
	if wait > 0.0:
		t.tween_interval(wait)
	if st.has("to"):
		t.tween_method(func(v: Vector2) -> void:
			offset = v
			tile.position = v, offset, st["to"], maxf(0.01, float(st.get("time", 0.4))))
	var g := _gen
	t.tween_callback(func() -> void:
		if g != _gen:
			return
		if st.get("hide", false):
			_set_hidden(true)
		if st.get("show", false):
			_set_hidden(false)
		_run(i + 1))


## use_group: every Teleporter of the same stage parent with this tile's use_group (this tile included).
func group_members() -> Array[Teleporter]:
	var out: Array[Teleporter] = []
	if use_group == &"" or get_parent() == null:
		out.append(self)
		return out
	for c in get_parent().get_children():
		if c is Teleporter and (c as Teleporter).use_group == use_group:
			out.append(c as Teleporter)
	return out


## A tile hurts when one of its exits drops Nib out of the room (a bait or hunter tile); a tile
## that only moves him is not a threat by itself.
func can_hurt() -> bool:
	for pair in warp_pairs():
		if (pair[1] as Vector2).y > ROOM_FLOOR_Y:
			return true
	return false


## Validator: every (tile, exit) the tile can have (home and each step position; stage-local).
func warp_pairs() -> Array:
	var out: Array = []
	var offs: Array[Vector2] = [Vector2.ZERO]
	for st in steps:
		if st.has("to"):
			offs.append(st["to"])
	var exits: Array[Vector2] = exit_points.duplicate()
	if exits.is_empty():
		exits.append(exit_feet)
	for o in offs:
		for e in exits:
			out.append([Rect2(position + tile_rect.position + o, tile_rect.size), position + e + (o if exit_follows else Vector2.ZERO)])
	return out


func trigger_rects() -> Array[Rect2]:
	var out: Array[Rect2] = [Rect2(tile_rect.position + position, tile_rect.size)]
	if approach_rect.size != Vector2.ZERO:
		out.append(Rect2(approach_rect.position + position, approach_rect.size))
	return out


## The tile look: a flat rune slab in the accent colour (Visual Trap Consistency: every teleport
## tile looks the same; drifting and one-shot tiles are not marked).
class _TileVisual extends Node2D:
	var rect := Rect2()
	var block := false

	func _draw() -> void:
		draw_rect(rect, UiTheme.C.gp_hazard)
		if block:
			var step := minf(rect.size.x, rect.size.y) / 8.0
			for i in 3:
				draw_rect(rect.grow(-step * (i + 0.5)), UiTheme.C.blue if i % 2 == 0 else UiTheme.C.gp_hazard)
			return
		draw_rect(rect.grow(-1.5), UiTheme.C.blue)
