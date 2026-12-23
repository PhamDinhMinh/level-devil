class_name HollowGround
extends TrapBase
## Batch 08 (reference L33 S3, docs/research/batch08_l33_measured.md R33-3-1…3): ground that is only an outline. It looks like every other
## terrain, he stands on its top as on any floor; but a press of Jump (with a ControlRule whose jump_mode is REMAP, so that he never
## jumps) lets him sink through what he stands on. He comes to rest on the lower edge of the slab, inside it, walks there between its two
## ends, and sinks on with the next press.
##
##   slabs   the pieces. One that reaches the bottom of the picture has no lower edge: who sinks into it is gone.
##   through blocks (MovingBlock) that let him through as well: a press on one drops him through it for the rest of the life (a plank
##           between two slabs: without this it would be the one floor on which Jump does nothing). None by default.
## Signal sunk(ground, feet) with every sinking.

signal sunk(ground: HollowGround, feet: Vector2)

const WALL := 8.0          ## Thickness of a slab's two ends, seen from inside.
const LINE := 6.0          ## Thickness of the lines he stands on.
const DROP := 8.0          ## So far he is put down by a press: just through the line, the rest is his fall.
const BOTTOM := 720.0

@export var slabs: Array[Rect2] = []
@export var through: Array[NodePath] = []

var sunk_count := 0
var _linked: Player
var _opened: Array[MovingBlock] = []     ## Blocks he has gone through in this life.


class Look extends Node2D:
	var rects: Array[Rect2] = []

	func _draw() -> void:
		var vis: Array[Rect2] = []
		for r in rects:
			vis.append(RectTerrain.bleed_rect(r, Vector2(1296, BOTTOM), 1200.0))
		for i in rects.size():
			SunsetMint.draw_body(self, vis[i], RectTerrain.body_min_y(rects[i]))
		for i in rects.size():
			for seg in RectTerrain.exposed(vis, i, true):
				SunsetMint.draw_top(self, seg.x, seg.y, rects[i].position.y)
			if rects[i].end.y < BOTTOM - 0.5:
				for seg in RectTerrain.exposed(vis, i, false):
					SunsetMint.draw_bottom_edge(self, seg.x, seg.y, rects[i].end.y)


func _build() -> void:
	def_id = &"hollow_ground"
	var look := Look.new()
	look.name = "Look"
	look.rects = slabs
	look.z_index = 1
	add_child(look)
	for r in slabs:
		_line(Rect2(r.position, Vector2(r.size.x, LINE)))
		if r.end.y < BOTTOM - 0.5:
			_line(Rect2(r.position.x, r.end.y, r.size.x, LINE))
		var top := r.position.y + LINE
		var h := minf(r.end.y, BOTTOM + 200.0) - top
		for x in [r.position.x, r.end.x - WALL]:
			_wall(Rect2(x, top, WALL, h))
	_link.call_deferred()


func _line(r: Rect2) -> void:
	_body(r, 1 << 5, true)


func _wall(r: Rect2) -> void:
	_body(r, 1 << 0, false)


func _body(r: Rect2, layer: int, one_way: bool) -> void:
	var b := StaticBody2D.new()
	b.collision_layer = layer
	b.collision_mask = 0
	var cs := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = r.size
	cs.shape = s
	cs.position = r.get_center()
	cs.one_way_collision = one_way
	cs.one_way_collision_margin = 4.0
	b.add_child(cs)
	add_child(b)


func _link() -> void:
	var p := stage_player()
	if p == null or p == _linked:
		return
	_linked = p
	p.jump_remapped.connect(_on_press)
	# the engine calls a wall he pushes against a floor as long as he was on one a frame ago: he would creep down the inside of a slab's end
	p.floor_block_on_wall = false


func _restore() -> void:
	sunk_count = 0
	for b in _opened:
		if is_instance_valid(b):
			b.solid = true
			b.shape.set_deferred("disabled", b._hidden)
			if is_instance_valid(_linked):
				_linked.remove_collision_exception_with(b.body)
	_opened.clear()
	if not is_inside_tree():
		return
	_link.call_deferred()


## The slab whose top or lower edge carries him now (−1: none, he stands on something else).
func slab_under(feet: Vector2) -> int:
	for i in slabs.size():
		var r := slabs[i]
		if feet.x < r.position.x - 12.0 or feet.x > r.end.x + 12.0:
			continue
		if absf(feet.y - r.position.y) < 2.0 or r.end.y < BOTTOM - 0.5 and absf(feet.y - r.end.y) < 2.0:
			return i
	return -1


## The block of `through` he stands on now (null = none).
func block_under(p: Player) -> MovingBlock:
	for path in through:
		var b := get_node_or_null(path) as MovingBlock
		if b == null or not b.solid or b._hidden:
			continue
		# 4 pt: a block on its way up is a frame ahead of him
		var r := b.current_rect()
		var f := p.feet_rect()
		if absf(f.end.y - r.position.y) <= 4.0 and f.end.x > r.position.x + 1.0 and f.position.x < r.end.x - 1.0:
			return b
	return null


func _on_press() -> void:
	var p := _linked
	if p == null or not p.is_active() or not p.is_on_floor():
		return
	var i := slab_under(p.global_position)
	if i < 0:
		var b := block_under(p)
		if b:
			# not solid any more: neither the engine nor the block's own push may lift him out of it
			b.solid = false
			p.add_collision_exception_with(b.body)
			_opened.append(b)
			_sink(p, p.global_position)
		return
	var r := slabs[i]
	var feet := p.global_position
	if absf(feet.y - r.position.y) < 2.0:
		# into the slab: never into one of its ends
		var half := p.feet_rect().size.x / 2.0 + 0.5
		feet.x = clampf(feet.x, r.position.x + WALL + half, r.end.x - WALL - half)
	_sink(p, feet)


func _sink(p: Player, feet: Vector2) -> void:
	feet.y += DROP
	p.global_position = feet
	p.velocity.y = 0.0
	sunk_count += 1
	if state == State.BEFORE:
		fire(p)
	Audio.play("jump")
	sunk.emit(self, feet)


func _on_trigger(_player: Player) -> void:
	_set_state(State.AFTER)


func floor_only_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for r in slabs:
		out.append(Rect2(r.position, Vector2(r.size.x, LINE)))
		if r.end.y < BOTTOM - 0.5:
			out.append(Rect2(r.position.x, r.end.y, r.size.x, LINE))
	return out


func can_hurt() -> bool:
	return false
