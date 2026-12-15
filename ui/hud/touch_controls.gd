class_name TouchControls
extends Control
## Multi-touch on-screen buttons (Move Left, Move Right, Jump). Each touch index is tracked
## separately, so holding a move button while tapping Jump works. Buttons press/release the same
## InputMap actions as keyboard/gamepad. Handedness, size and opacity come from Settings.

## A touch starts on any control (also used for "tap to retry").
signal touch_started

const MOVE_SIZE := 72.0
const JUMP_SIZE := 88.0

var insets := Rect2()            ## left, top, right, bottom safe insets (as position/size fields).
var buttons := {}                ## action -> Rect2 (viewport coords)
var _touch_action := {}          ## touch index -> action
var _pressed := {}               ## action -> true
var interactive := true          ## false = display only (Settings layout preview).
## R2.0 reference camera: canvas y the buttons must stay under (the screen line of the stage's
## lowest floor, Stage.control_top). -1 = no limit. Buttons shrink to fit, never move up.
var max_top := -1.0
## Sunset Mint (Visual Polish Gate): flat outline rectangles inside the play area, sized in play pt
## (1 pt = 1 px on a 1600 × 720 phone). No fill, shadow, gradient or focus ring.
## Phase 4.1.1 Touch Controls Review (2026-12-15): placement and touch zones measured on the
## reference game on the OPPO (docs/WORLD_01_TOUCH_CONTROLS_REVIEW.md). All three buttons are
## 174 × 72, 60 pt in from the play edges, Left–Right gap 60, bottoms 30 pt above the play bottom
## (tops at y 618, under the 580 control line).
const SM_MOVE := Vector2(174, 72)
const SM_JUMP := Vector2(174, 72)
const SM_BOTTOM := 30.0          ## play pt from the play bottom to the buttons' bottom edge
const SM_MIN_TOP := 580.0        ## buttons never rise above the control line (Stage.CONTROL_LINE + 4)
const SM_INSET := 60.0
const SM_GAP := 60.0
## Touch zones (reference): each button owns a full-height band of the screen. Left / Right split
## in the middle of their gap; the Right / Jump split lies 208 pt past the Right button (measured
## 675 ± 5 pt on the reference). Left runs to the screen's left edge and Jump to its right edge.
const SM_ZONE_RJ := 208.0
## Responsive: never further from the screen's side edge than on the reference phone (219 px of a
## 720 px tall screen), so the brick margins of very wide screens do not push the buttons inwards.
const SM_EDGE_MAX := 219.0 / 720.0   ## × screen height
var sunset := false
var play := Rect2()              ## Play area (the stage view) in canvas coords.
var play_k := 1.0                ## Canvas units per play pt.
var zones := {}                  ## action -> Rect2 (canvas): the touch band of each button (Sunset Mint).
## Device safe-area insets (cutout, rounded corners) in canvas units, as position/size fields.
## Buttons are kept inside them.
var safe := Rect2()
## Controls that keep their own touches (HUD pause and restart): never part of a zone.
var blockers: Array[Control] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Settings.changed.connect(_on_setting_changed)   # method callable: auto-disconnected when freed
	resized.connect(layout_buttons)
	Game.controls_reversed_changed.connect(_on_controls_reversed)
	layout_buttons()


func _on_controls_reversed(_on: bool) -> void:
	queue_redraw()


func _on_setting_changed(k: String, _v: Variant) -> void:
	if k.begins_with("controls/"):
		layout_buttons()


## Switch the Sunset Mint look on/off. `area` = the stage view on screen, `k` = canvas units per pt.
func set_sunset(on: bool, area := Rect2(), k := 1.0) -> void:
	sunset = on and area.has_area()
	play = area
	play_k = k
	layout_buttons()


func _layout_sunset(scale_k: float) -> void:
	var k := play_k * scale_k
	var m := SM_MOVE * k
	var j := SM_JUMP * k
	# Anchored to the screen bottom (the play bottom on 16:9 and wider; in the bar under the room on
	# taller screens). A bigger size setting grows upwards but never above the control line.
	var bottom := size.y - safe.size.y
	var y := maxf(bottom - SM_BOTTOM * play_k - m.y, play.position.y + SM_MIN_TOP * play_k)
	var inset := SM_INSET * play_k
	var gap := SM_GAP * k
	var lefty: bool = Settings.get_value("controls/handedness") == "left"
	var edge := SM_EDGE_MAX * size.y
	var lo := maxf(minf(play.position.x + inset, edge), safe.position.x)              # left limit (cutout)
	var hi := minf(maxf(play.end.x - inset, size.x - edge), size.x - safe.size.x)     # right limit
	var move_x0 := lo
	var jump_x := hi - j.x
	if lefty:
		jump_x = lo
		move_x0 = hi - (m.x * 2.0 + gap)
	buttons = {
		"move_left": Rect2(Vector2(move_x0, y), m),
		"move_right": Rect2(Vector2(move_x0 + m.x + gap, y), m),
		"jump": Rect2(Vector2(jump_x, y), Vector2(j.x, m.y)),
	}
	var l: Rect2 = buttons.move_left
	var r: Rect2 = buttons.move_right
	var jb: Rect2 = buttons.jump
	var split_lr := (l.end.x + r.position.x) / 2.0
	var h := size.y
	if not lefty:
		var split_rj := clampf(r.end.x + SM_ZONE_RJ * play_k, r.end.x, jb.position.x)
		zones = {
			"move_left": Rect2(0, 0, split_lr, h),
			"move_right": Rect2(split_lr, 0, split_rj - split_lr, h),
			"jump": Rect2(split_rj, 0, size.x - split_rj, h),
		}
	else:
		var split_jl := clampf(l.position.x - SM_ZONE_RJ * play_k, jb.end.x, l.position.x)
		zones = {
			"jump": Rect2(0, 0, split_jl, h),
			"move_left": Rect2(split_jl, 0, split_lr - split_jl, h),
			"move_right": Rect2(split_lr, 0, size.x - split_lr, h),
		}


func layout_buttons() -> void:
	var scale_k: float = Settings.get_value("controls/button_size") / 100.0
	zones = {}
	if sunset:
		_layout_sunset(scale_k)
		modulate.a = Settings.get_value("controls/button_opacity") / 100.0
		queue_redraw()
		return
	var m := MOVE_SIZE * scale_k
	var j := JUMP_SIZE * scale_k
	if max_top >= 0.0:
		var bottom0 := size.y - insets.size.y
		j = clampf(bottom0 - max_top, 40.0, j)
		m = clampf(bottom0 - 4.0 - max_top, 40.0, m)
	var left := insets.position.x
	var bottom := size.y - insets.size.y
	var right := size.x - insets.size.x
	var lefty: bool = Settings.get_value("controls/handedness") == "left"
	var move_x0 := left + 16.0
	var jump_x := right - 16.0 - j
	if lefty:
		jump_x = left + 16.0
		move_x0 = right - 16.0 - (m * 2.0 + 16.0)
	buttons = {
		"move_left": Rect2(move_x0, bottom - m - 4.0, m, m),
		"move_right": Rect2(move_x0 + m + 16.0, bottom - m - 4.0, m, m),
		"jump": Rect2(jump_x, bottom - j, j, j),
	}
	modulate.a = Settings.get_value("controls/button_opacity") / 100.0
	queue_redraw()


func _input(event: InputEvent) -> void:
	if not interactive or not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			var a := _action_at(event.position)
			if a != "":
				_touch_action[event.index] = a
				_refresh()
				get_viewport().set_input_as_handled()
				touch_started.emit()
		elif _touch_action.has(event.index):
			_touch_action.erase(event.index)
			_refresh()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and _touch_action.has(event.index):
		var held: String = _touch_action[event.index]
		if held == "jump":
			return   # a jump thumb stays a jump thumb, wherever it slides
		# Sliding a thumb between Left and Right switches direction without lifting. In the zone
		# layout (reference) a move thumb that slides into the Jump band stops moving and does not
		# jump; sliding back into a move band moves again.
		var a := _zone_at(event.position) if not zones.is_empty() else _action_at(event.position)
		if a == "jump":
			a = "" if not zones.is_empty() else held
		elif a == "":
			a = held
		if a != held:
			_touch_action[event.index] = a
			_refresh()


func _action_at(pos: Vector2) -> String:
	for b in blockers:
		if is_instance_valid(b) and b.is_visible_in_tree() and b.get_global_rect().grow(8.0 * play_k).has_point(pos):
			return ""
	if not zones.is_empty():
		return _zone_at(pos)
	for a in buttons:
		# Generous hit area: +8 pt around each button.
		if (buttons[a] as Rect2).grow(8.0).has_point(pos):
			return a
	return ""


func _zone_at(pos: Vector2) -> String:
	for a in zones:
		if (zones[a] as Rect2).has_point(pos):
			return a
	# Outside the canvas (a drag past the screen edge): the nearest band.
	var best := ""
	var d := INF
	for a in zones:
		var z: Rect2 = zones[a]
		var dd := absf(clampf(pos.x, z.position.x, z.end.x) - pos.x)
		if dd < d:
			d = dd
			best = a
	return best


func _refresh() -> void:
	var want := {}
	for idx in _touch_action:
		if _touch_action[idx] != "":
			want[_touch_action[idx]] = true
	for a in ["move_left", "move_right", "jump"]:
		var on := want.has(a)
		if on and not _pressed.has(a):
			Input.action_press(a)
			_pressed[a] = true
		elif not on and _pressed.has(a):
			Input.action_release(a)
			_pressed.erase(a)
	queue_redraw()


## Drop all touches (pause, focus loss, stage change).
func release_all() -> void:
	_touch_action.clear()
	_refresh()


## After something released the game actions while thumbs are still down (Restart Stage): press
## the held move buttons again so a held direction keeps working. Jump is not re-pressed (a held
## jump thumb must not fire a new jump at the spawn).
func resync() -> void:
	_pressed.clear()
	for idx in _touch_action.keys():
		if _touch_action[idx] == "jump":
			_touch_action[idx] = ""
	_refresh()


func _notification(what: int) -> void:
	# The release of a touch in progress never arrives once the app is in the background.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		release_all()


func pressed_actions() -> Array:
	return _pressed.keys()


func _draw() -> void:
	if sunset:
		_draw_sunset()
		return
	for a in buttons:
		var r: Rect2 = buttons[a]
		var c := r.get_center()
		var rad := r.size.x / 2.0
		var on := _pressed.has(a)
		draw_circle(c, rad, Color(UiTheme.C.ui_bg, 0.55 if not on else 0.8))
		draw_arc(c, rad - 1.5, 0, TAU, 48, UiTheme.C.gold if (a == "jump" or on) else Color(1, 1, 1, 0.75), 3.0)
		_draw_icon(icon_for(a), c, rad * 0.9, UiTheme.C.gold if a == "jump" else Color.WHITE)


## The icon drawn on a button. R1.3 HINT-01: the arrows never swap by default (the swap cancelled
## reversed controls on touch); only GameplayPolicy.touch_arrow_swap brings it back.
func icon_for(a: String) -> String:
	var icon_name: String = {"move_left": "left", "move_right": "right", "jump": "jump"}[a]
	if GameplayPolicy.touch_arrow_swap and Game.controls_reversed and a != "jump":
		icon_name = "right" if a == "move_left" else "left"
	return icon_name


func _draw_icon(icon_name: String, c: Vector2, s: float, col: Color) -> void:
	var u := s / 12.0
	var w := 3.0
	match icon_name:
		"left":
			draw_polyline(PackedVector2Array([c + Vector2(3, -6) * u, c + Vector2(-3, 0) * u, c + Vector2(3, 6) * u]), col, w)
		"right":
			draw_polyline(PackedVector2Array([c + Vector2(-3, -6) * u, c + Vector2(3, 0) * u, c + Vector2(-3, 6) * u]), col, w)
		"jump":
			draw_polyline(PackedVector2Array([c + Vector2(-6, 0) * u, c + Vector2(0, -6) * u, c + Vector2(6, 0) * u]), col, w)
			draw_polyline(PackedVector2Array([c + Vector2(-6, 6) * u, c + Vector2(0, 0) * u, c + Vector2(6, 6) * u]), col, w)


func _draw_sunset() -> void:
	for a in buttons:
		var r: Rect2 = buttons[a]
		var col: Color = SunsetMint.JUMP if a == "jump" else SunsetMint.BUTTON
		var on := _pressed.has(a)
		var sb := SunsetMint.outline_box(col, 3.0 * play_k, 9.0 * play_k, Color(col, 0.22) if on else Color(0, 0, 0, 0))
		sb.draw(get_canvas_item(), r)
		_draw_chevrons(icon_for(a), r.get_center(), play_k, col)


## Lucide-style chevrons (Pencil icons chevron-left / right / chevrons-up, 32 pt) in play pt × k.
func _draw_chevrons(icon_name: String, c: Vector2, k: float, col: Color) -> void:
	var w := maxf(1.5, 3.0 * k)
	var u := k
	match icon_name:
		"left":
			draw_polyline(PackedVector2Array([c + Vector2(4, -8) * u, c + Vector2(-4, 0) * u, c + Vector2(4, 8) * u]), col, w)
		"right":
			draw_polyline(PackedVector2Array([c + Vector2(-4, -8) * u, c + Vector2(4, 0) * u, c + Vector2(-4, 8) * u]), col, w)
		"jump":
			draw_polyline(PackedVector2Array([c + Vector2(-8, -1) * u, c + Vector2(0, -9) * u, c + Vector2(8, -1) * u]), col, w)
			draw_polyline(PackedVector2Array([c + Vector2(-8, 9) * u, c + Vector2(0, 1) * u, c + Vector2(8, 9) * u]), col, w)
