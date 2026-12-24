extends TrapBase
## Batch 15 (Level 045 stage 3, docs/research/batch15_l45_measured.md): a room that can only be seen while Nib stands still.
## The first step puts the picture of the room out: the terrain, spikes and every other trap of the stage; Nib and the real door stay. Once he
## has stood on the ground without moving for `still` s it comes back, and it is always true then. Only the picture goes: what is solid stays
## solid, what kills still kills.
##
##   dark_movers    traps that live only while the room cannot be seen: in the light they stand (tweens, waits, steps and all)
##   light_movers   traps that live only while it can be seen, but not during the first look of a life (that one is free)
##   belts          MovingBlocks with carry_x = false that take him along all the same: when his middle is over the block and over no terrain.
##                  (The engine's own carry takes whichever body it finds first where a block slides out of the rock flush with its top: he
##                  would be moved while he stands on the rock, and not in every run.)
##   lie_x          from this x on (his feet; INF = off) a plain picture (`lie`: ground that is not there) takes the place of the dark while he
##                  moves. It comes without his standing still: that is how he can tell it from the real one
##   triggered      with his first step of a life: what is to start then has fire_with = this trap
## At his death, and when he is in the door, the room is shown and everything stands. A reset (death, Restart) begins again with the light on.
## No class_name on purpose (nothing needs it). Off unless a stage has one.

signal lit(room: TrapBase)          ## The room can be seen again (not at the start of a life).
signal went_dark(room: TrapBase)

enum Show { ROOM, NOTHING, LIE }

@export var still := 0.2
@export var dark_movers: Array[NodePath] = []
@export var light_movers: Array[NodePath] = []
@export var belts: Array[NodePath] = []
@export var lie_x := INF
@export var lie: Array[Rect2] = []

var shows: Show = Show.ROOM
var looks := 0              ## How often the room has come back in this life.
var dark_frames := 0        ## Physics frames the dark movers have had in this life.
var _stood := 0
var _stage: Stage
var _lie: Look
var _solids: Array[Rect2] = []


class Look extends Node2D:
	var rects: Array[Rect2] = []

	func _draw() -> void:
		var vis: Array[Rect2] = []
		for r in rects:
			vis.append(RectTerrain.bleed_rect(r, Stage.ROOM, 1200.0))
		for i in rects.size():
			SunsetMint.draw_body(self, vis[i], RectTerrain.body_min_y(rects[i]))
			for seg in RectTerrain.exposed(vis, i, true):
				SunsetMint.draw_top(self, seg.x, seg.y, rects[i].position.y)


func _build() -> void:
	def_id = &"dark_room"
	support_only = true
	process_physics_priority = -5       # before Nib and before everything that moves
	_lie = Look.new()
	_lie.name = "Lie"
	_lie.rects = lie
	_lie.z_index = 1
	_lie.visible = false
	add_child(_lie)
	_link.call_deferred()


func _link() -> void:
	_stage = stage_node()
	if _stage == null or _stage.player_died.is_connected(_on_died):
		return
	_stage.player_died.connect(_on_died)
	for c in _stage.get_children():
		if c is RectTerrain:
			_solids.append_array((c as RectTerrain).solids)
	for t in _movers(belts):
		t.connect(&"moved", _on_belt.bind(t, [Vector2.ZERO]))
	# a mover that stands still must keep its body, its zones and its teeth: only its own clock is stopped
	for t in _movers(dark_movers) + _movers(light_movers):
		for c in t.get_children():
			c.process_mode = Node.PROCESS_MODE_PAUSABLE
	_apply()


func _restore() -> void:
	shows = Show.ROOM
	looks = 0
	dark_frames = 0
	_stood = 0
	_apply()


func _on_trigger(_player: Player) -> void:
	_set_state(State.AFTER)


func _on_died(_s: Stage, _cause: StringName) -> void:
	_show(Show.ROOM)
	_run(dark_movers, false)
	_run(light_movers, false)


func _physics_process(_delta: float) -> void:
	var p := stage_player()
	if p == null or not enabled:
		return
	if not p.is_active():
		if p.state == Player.State.DOOR and shows != Show.ROOM:
			_on_died(_stage, &"")
		return
	var moves := absf(p.velocity.x) > 1.0 or not p.is_on_floor()
	if state == State.BEFORE:
		if absf(p.velocity.x) <= 1.0 and p.velocity.y >= -1.0:
			return                       # the first look lasts as long as he likes
		fire(p)
	_stood = 0 if moves else _stood + 1
	var want := Show.ROOM if _stood >= roundi(still * Engine.physics_ticks_per_second) else Show.NOTHING
	if want == Show.NOTHING and p.global_position.x >= lie_x:
		want = Show.LIE
	if want != shows:
		var was := shows
		_show(want)
		if want == Show.ROOM:
			looks += 1
			lit.emit(self)
		elif was == Show.ROOM:
			went_dark.emit(self)
	if shows != Show.ROOM:
		dark_frames += 1


const JUMP := 24.0      ## A block that goes further than this in one frame has been put somewhere else: it takes nobody along.

## A belt has moved: he goes along, if it is what he stands on. `was` holds its last offset.
func _on_belt(off: Vector2, b: MovingBlock, was: Array) -> void:
	var d: float = off.x - (was[0] as Vector2).x
	was[0] = off
	var p := stage_player()
	if p == null or not p.is_active() or not p.is_on_floor() or b.state == State.BEFORE or b._hidden or d == 0.0 or absf(d) > JUMP:
		return
	var feet := to_local(p.global_position)
	var r := b.current_rect()
	if feet.x < r.position.x or feet.x >= r.end.x or absf(feet.y - r.position.y) > 2.0:
		return
	for q in _solids:
		if feet.x >= q.position.x and feet.x < q.end.x and absf(feet.y - q.position.y) <= 2.0:
			return
	p.move_and_collide(Vector2(d, 0.0))


func _show(what: Show) -> void:
	shows = what
	_apply()


func _apply() -> void:
	if _lie:
		_lie.visible = shows == Show.LIE
	if _stage == null:
		return
	for c in _stage.get_children():
		if c != self and (c is RectTerrain or c is Spikes or c is OneWayPlatform or c is TrapBase):
			(c as CanvasItem).modulate.a = 1.0 if shows == Show.ROOM else 0.0
	_run(dark_movers, shows != Show.ROOM)
	_run(light_movers, shows == Show.ROOM and state != State.BEFORE)


func _run(paths: Array[NodePath], on: bool) -> void:
	for t in _movers(paths):
		t.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED


func _movers(paths: Array[NodePath]) -> Array[TrapBase]:
	var out: Array[TrapBase] = []
	for path in paths:
		var t := get_node_or_null(path) as TrapBase
		if t:
			out.append(t)
	return out


func can_hurt() -> bool:
	return false


func dynamic_reach() -> bool:
	return true
