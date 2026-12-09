class_name MapNode
extends Node2D
## One level node on the Adventure Map, drawn to the board 21 spec (Pencil components
## Node/Locked … Node/Boss Locked): badge 48 pt (boss 60) with a 3 pt dark outline, number in the
## display font, 5 stage pips in a dark pill under it. Origin = badge centre = JSON `pos`.
## The current node's ring pulses (time-based in _process, no looping tween); off with Reduced
## Motion or Map Animation OFF.

const BADGE := 48.0
const BOSS_BADGE := 60.0
const OUTLINE := Color("#1B1630")
const PIP_TODO := Color(1, 1, 1, 0.2)
const PULSE_PERIOD := 1.2

var level := 1
var index := 1
var is_boss := false
var state := "locked"
var selected := false
var stages_done := 0
var _t := 0.0
var _pop := 1.0           ## Selection / unlock scale (tweened by the map, killed on reuse).
var pop_tween: Tween
var shake := 0.0          ## Locked tap shake offset (pt), set by the map's tween.


func setup(n: Dictionary) -> MapNode:
	level = n.level
	index = n.index
	is_boss = n.type == "boss"
	position = n.pos
	name = "Node_%03d" % level
	refresh()
	return self


func refresh() -> void:
	state = NodeState.of(level, is_boss)
	stages_done = SaveService.stages_done(level)
	queue_redraw()


func radius() -> float:
	return (BOSS_BADGE if is_boss else BADGE) / 2.0


## Touch target: badge + 4 pt (≥ 48 pt diameter, board 21).
func hit_radius() -> float:
	return radius() + 4.0


func hit(p_map: Vector2) -> bool:
	return p_map.distance_to(position) <= hit_radius()


## Rect of the whole component (badge + pips + rings) in map space; used for overlap checks.
func bounds() -> Rect2:
	var w := 76.0 if is_boss else 64.0
	var h := (BOSS_BADGE if is_boss else BADGE) + 18.0
	return Rect2(position - Vector2(w / 2.0, radius() + 6.0), Vector2(w, h + 6.0))


func set_pop(v: float) -> void:
	_pop = v
	queue_redraw()


func _process(delta: float) -> void:
	if (state == "current" or state == "in_progress" or selected) and NibMascot.motion_allowed():
		_t += delta
		queue_redraw()


func _draw() -> void:
	var r := radius()
	var off := Vector2(shake, 0)
	draw_set_transform(off, 0.0, Vector2(_pop, _pop))
	var fill: Color
	var num_col := OUTLINE
	var outline := OUTLINE
	var alpha := 1.0
	match state:
		"locked", "boss_locked":
			fill = Color("#6B6488")
			num_col = Color("#2A2547")
			alpha = 0.95
		"coming_soon":
			fill = Color("#3A3555")
			outline = Color("#6B6488")
		"unavailable":
			fill = Color("#24203A")
			outline = Color(1, 1, 1, 0.13)
			alpha = 0.75
		"current", "completed":
			fill = UiTheme.C.gold
		"boss":
			fill = UiTheme.C.red
			num_col = Color.WHITE
		_:
			fill = UiTheme.C.ui_text
	if selected and NodeState.opens_card(state):
		fill = UiTheme.C.blue
		num_col = Color.WHITE
	var a := Color(1, 1, 1, alpha)
	# Rings behind the badge
	if state == "current" and not selected:
		var pulse := 1.0 + (0.06 * sin(_t * TAU / PULSE_PERIOD) if NibMascot.motion_allowed() else 0.0)
		draw_arc(Vector2.ZERO, (r + 7.5) * pulse, 0, TAU, 40, Color(1, 1, 1, 0.35), 2.0, true)
		draw_arc(Vector2.ZERO, r + 4.5, 0, TAU, 40, Color.WHITE, 3.0, true)
	if selected and NodeState.opens_card(state):
		draw_arc(Vector2.ZERO, r + 4.5, 0, TAU, 40, Color("#BFE0FF"), 3.0, true)
	if is_boss and state in ["boss", "completed"]:
		draw_arc(Vector2.ZERO, r + 4.5, 0, TAU, 44, UiTheme.C.gold, 3.0, true)
	if is_boss:
		_horns(r, outline * a if state != "boss" else OUTLINE)
	# Badge
	draw_circle(Vector2.ZERO, r, fill * a)
	draw_arc(Vector2.ZERO, r - 1.5, 0, TAU, 40, outline * a, 3.0, true)
	if state == "in_progress":
		var sweep := TAU * float(stages_done) / 5.0
		draw_arc(Vector2.ZERO, r + 4.5, -PI / 2.0, -PI / 2.0 + sweep, 40, UiTheme.C.gold, 4.0, true)
	# Content
	var font := UiTheme.font("display", Locale.current)
	var txt := str(level)
	match state:
		"locked", "boss_locked", "unavailable":
			_icon("lock" if state != "unavailable" else "close", Vector2(0, -6), 14.0, num_col * a)
			_text(font, txt, Vector2(0, 13), 12, num_col * a)
		"coming_soon":
			_icon("hourglass", Vector2.ZERO, 20.0, UiTheme.C.ui_text_muted)
		_:
			_text(font, txt, Vector2(0, 7.5), 24 if is_boss else (20 if level < 100 else 16), num_col)
	if state == "completed":
		var cpos := Vector2(r - 2, -r + 4)
		draw_circle(cpos, 11, UiTheme.C.green)
		draw_arc(cpos, 10, 0, TAU, 24, OUTLINE, 2.0, true)
		_icon("check", cpos, 13.0, OUTLINE)
	# Pips (not on coming soon / unavailable)
	if state not in ["coming_soon", "unavailable"]:
		_pips(Vector2(0, r + 10), a)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _pips(c: Vector2, a: Color) -> void:
	var w := 5 * 7 + 4 * 2 + 6
	var pill := Rect2(c - Vector2(w / 2.0, 4.5), Vector2(w, 9))
	draw_rect(pill, Color(OUTLINE, 0.8) * a)
	for i in 5:
		var col := PIP_TODO
		if state == "completed" or i < stages_done:
			col = UiTheme.C.green
		elif i == stages_done and state in ["current", "in_progress"]:
			col = UiTheme.C.gold
		draw_rect(Rect2(pill.position + Vector2(3 + i * 9, 2), Vector2(7, 5)), col * a)


func _text(font: Font, t: String, base: Vector2, sz: int, col: Color) -> void:
	var w := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
	draw_string(font, base - Vector2(w / 2.0, 0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, col)


## Small vector icons (same shapes as PixelIcon, drawn inline).
func _icon(kind: String, c: Vector2, s: float, col: Color) -> void:
	var u := s / 24.0
	var p := func(x: float, y: float) -> Vector2: return c + (Vector2(x, y) - Vector2(12, 12)) * u
	match kind:
		"lock":
			draw_arc(p.call(12, 10), 5 * u, PI, TAU, 12, col, maxf(1.5, 2.6 * u))
			draw_rect(Rect2(p.call(5, 10), Vector2(14, 10) * u), col)
		"hourglass":
			draw_colored_polygon(PackedVector2Array([p.call(6, 3), p.call(18, 3), p.call(12, 12)]), col)
			draw_colored_polygon(PackedVector2Array([p.call(12, 12), p.call(18, 21), p.call(6, 21)]), col)
		"check":
			draw_polyline(PackedVector2Array([p.call(5, 12), p.call(10, 17), p.call(19, 7)]), col, maxf(2.0, 3.0 * u))
		"close":
			draw_line(p.call(6, 6), p.call(18, 18), col, 2.0)
			draw_line(p.call(18, 6), p.call(6, 18), col, 2.0)


func _horns(r: float, col: Color) -> void:
	for sx in [-1.0, 1.0]:
		var base := Vector2(sx * r * 0.55, -r * 0.8)
		draw_colored_polygon(PackedVector2Array([base + Vector2(-5 * sx, 0), base + Vector2(6 * sx, 2),
			base + Vector2(sx * 7, -12)]), col if col.a > 0 else OUTLINE)
