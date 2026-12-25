class_name WormArt
extends RefCounted
## The worm of Level 046 and its sand, drawn in flat rects only (`ci`: a CanvasItem or a DrawRecorder), one look for every stage: sand_worm (·1), worm_ferry
## (·2), worm_pair (·3), and the ones to come.

const SAND := Color("#D9A441")
const SAND_DARK := Color("#B98530")
const FLESH := Color("#C2506E")
const FLESH_DARK := Color("#8E3350")
const FLESH_LIGHT := Color("#D9718A")
const TOOTH := Color("#FFF1C4")
const TALL := 96.0            ## the mouth, all out


## A bed of sand; it goes on under the screen.
static func sand(ci, bed: Rect2) -> void:
	var r := bed
	if r.end.y > 719.0:
		r.size.y += 60.0
	ci.draw_rect(r, SAND)
	for cy in int(ceilf(bed.size.y / 48.0)):
		for cx in int(r.size.x / 48.0):
			var h := SunsetMint.hash2(cx * 7 + 3, cy * 13 + 5)
			ci.draw_rect(Rect2(r.position.x + cx * 48.0 + 4.0 + h % 40, r.position.y + cy * 48.0 + 6.0 + (h / 40) % 38, 3, 3), SAND_DARK)


## The hump over a worm that swims under the sand. k = 0..1.
static func hump(ci, x: float, y: float, k: float) -> void:
	for s: Array in [[90.0, 4.0], [66.0, 9.0], [42.0, 13.0], [18.0, 16.0]]:
		var h := roundf(float(s[1]) * k)
		ci.draw_rect(Rect2(x - float(s[0]) / 2.0, y - h, s[0], h), SAND)
		ci.draw_rect(Rect2(x - float(s[0]) / 2.0, y - h, s[0], 3.0), SAND_DARK)


## The mouth out of the ground at (x, y0): up 0..1 how far, gap 0..1 how wide open. asleep: eyes shut, teeth missing.
static func mouth(ci, x: float, y0: float, up: float, gap: float, asleep := false) -> void:
	var rows := int(ceil(TALL * up / 12.0))
	for i in rows:                       # from the ground up; each jaw a leaning horn of 12 pt rows
		var y := y0 - (i + 1) * 12.0
		var k := (i + (8 - rows)) / 8.0        # 0 at its root, 1 at the tip when it is all out
		var inner := roundf((8.0 + 34.0 * sin(minf(k * 1.5, 1.0) * PI * 0.5)) * gap / 3.0) * 3.0
		var thick := roundf(lerpf(36.0, 12.0, k) / 3.0) * 3.0
		for side: float in [-1.0, 1.0]:
			var jx := x + inner if side > 0.0 else x - inner - thick
			ci.draw_rect(Rect2(jx, y, thick, 12.0), FLESH)
			ci.draw_rect(Rect2(jx + thick - 6.0 if side > 0.0 else jx, y, 6.0, 12.0), FLESH_DARK)
			if i % 2 == 0 and not (asleep and i % 4 == 0):
				tooth(ci, jx if side > 0.0 else jx + thick, y, -side)
			if i == rows - 3 and rows >= 5:            # an eye on each jaw
				eye(ci, jx + thick / 2.0, y + 6.0, 0, asleep)


## A tooth on an upright face at x, pointing `way`.
static func tooth(ci, x: float, y: float, way: float) -> void:
	if way < 0.0:
		ci.draw_rect(Rect2(x - 6.0, y, 6.0, 9.0), TOOTH)
		ci.draw_rect(Rect2(x - 9.0, y + 3.0, 3.0, 3.0), TOOTH)
	else:
		ci.draw_rect(Rect2(x, y, 6.0, 9.0), TOOTH)
		ci.draw_rect(Rect2(x + 6.0, y + 3.0, 3.0, 3.0), TOOTH)


static func eye(ci, x: float, y: float, look := 0, shut := false) -> void:
	ci.draw_rect(Rect2(x - 6.0, y - 6.0, 12.0, 12.0), TOOTH)
	if shut:
		ci.draw_rect(Rect2(x - 6.0, y, 12.0, 3.0), SunsetMint.INK)
	else:
		ci.draw_rect(Rect2(x - 3.0 + look * 3.0, y - 3.0, 6.0, 6.0), SunsetMint.INK)


## Its body out of the ground, r.position.y = the back he can stand on. way ±1: the end with the head (eye, teeth); 0 = only a middle piece.
static func body(ci, r: Rect2, way := 0, shut := false) -> void:
	if r.size.y <= 0.0:
		return
	var step := minf(6.0, r.size.y)
	ci.draw_rect(Rect2(r.position.x, r.position.y + step, r.size.x, r.size.y - step), FLESH)
	ci.draw_rect(Rect2(r.position.x + 6.0, r.position.y, r.size.x - 12.0, step), FLESH_LIGHT)
	var x := r.position.x + 24.0
	while x < r.end.x - 12.0:                # its rings
		ci.draw_rect(Rect2(x, r.position.y + step, 6.0, r.size.y - step), FLESH_DARK)
		x += 24.0
	if way != 0 and r.size.y > 24.0:
		var hx := r.end.x - 36.0 if way > 0 else r.position.x
		ci.draw_rect(Rect2(hx, r.position.y + step, 36.0, r.size.y - step), FLESH)
		eye(ci, hx + 18.0, r.position.y + 18.0, way, shut)
		if r.size.y > 48.0:
			for i in 3:
				tooth(ci, r.end.x if way > 0 else r.position.x, r.position.y + 30.0 + i * 12.0, float(way))


## A solid rect on the ground's layer (L1).
static func box(b: CollisionObject2D, r: Rect2) -> CollisionShape2D:
	var cs := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = r.size
	cs.shape = s
	cs.position = r.get_center()
	b.add_child(cs)
	return cs


static func solid(owner: Node, r: Rect2) -> StaticBody2D:
	var b := StaticBody2D.new()
	b.collision_layer = 1 << 0
	b.collision_mask = 0
	box(b, r)
	owner.add_child(b)
	return b


static func door_sprite(owner: Node) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = ExitDoor.TEX
	s.centered = false
	s.scale = Vector2(3, 3)
	owner.add_child(s)
	return s
