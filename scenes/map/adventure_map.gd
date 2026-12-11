class_name AdventureMap
extends Screen
## Adventure Map runtime (boards 11–21, docs/ADVENTURE_MAP_RUNTIME.md).
## Built entirely from data: node positions / path from data/adventure_map_nodes.json (Pencil
## export), markers from data/map_markers.json, art from WorldDef.background, states from the save
## (NodeState). One map = one world; Prev / Next switch worlds through Nav.
##
## Camera: manual (the map Node2D is offset by -cam), so the HUD Controls are never transformed.
## cam = top-left of the view in map space, clamped to the map canvas plus an overscroll of up to
## 64 pt that never exceeds the art's own cover-crop bleed (no empty background).
## Input: one-finger / mouse drag pans (with inertia), wheel pans, a tap selects (hit test by
## distance to node centres; nodes are ≥ 64 pt apart so hit areas never overlap). Keyboard /
## gamepad: left / right walk the nodes, accept plays, Back closes the card then goes to
## World Overview. Nothing loops forever: the pulse and Nib idle are time-based in _process and
## stop with Reduced Motion / Map Animation OFF; one-shot tweens are killed before reuse.

signal node_selected(level: int)

const MAP_SIZE := Vector2(1688, 780)
const TAP_SLOP := 10.0
const HUD_TOP := 64.0        ## Clear area starts this far below the safe top (title chip band).
const HUD_BOTTOM := 56.0     ## …and ends this far above the safe bottom (WORLDS / PLAY band).
const ARROW_GUTTER := 56.0   ## Prev / Next arrows occupy this much of each side (centre band).
const FRICTION := 6.0        ## Inertia decay per second (exponential).
const FOCUS_SPEED := 9.0     ## Camera ease towards a target (exponential), no tween.
const MAX_FLING := 3000.0    ## pt/s cap on release velocity.

var world_order := 1
var world_def: WorldDef
var data := {}
var cam := Vector2.ZERO
var cam_target := Vector2.ZERO
var has_target := false
var overscroll := Vector2.ZERO
var art_rect := Rect2()
var velocity := Vector2.ZERO
var nodes: Array[MapNode] = []
var selected: MapNode
var card: LevelCard
var focus_level := 0
var just_completed := 0
var world_state := ""        ## WorldOverview.world_state() of this map's world.

var map_root: Node2D
var art: Sprite2D
var markers: MapMarkers
var player_marker: Node2D
var hud_layer: CanvasLayer
var hud: Control
var home_btn: Button
var settings_btn: Button
var prev_btn: Button
var next_btn: Button
var worlds_btn: Button
var play_btn: Button
var recenter_btn: Button
var title_chip: PanelContainer
var progress_chip: PanelContainer
var lock_panel: PanelContainer

var _press_pos := Vector2.ZERO
var _press_cam := Vector2.ZERO
var _touch_index := -1
var _dragging := false
var _view_center := Vector2.ZERO   ## Map point at the centre of the view (kept across resizes).
var _clock := 0.0            ## Process time (s): drag samples use it, not wall-clock time.
var _drag_samples: Array = []


func _ready() -> void:
	var p: Dictionary = Nav.params if Nav.current == &"adventure_map" else {}
	world_order = clampi(int(p.get("world", 0)), 0, WorldRegistry.world_count())
	if world_order == 0:
		var w0 := WorldRegistry.world_of_level(SaveService.current_level())
		world_order = w0.order if w0 else 1
	focus_level = int(p.get("focus_level", 0))
	just_completed = int(p.get("just_completed", 0))
	build(world_order)
	get_viewport().size_changed.connect(_on_resized)
	Locale.locale_changed.connect(_on_locale)
	PerfTrace.mark("map_ready")


## Builds (or rebuilds) the map for one world. Tests call this directly.
func build(order: int) -> void:
	world_order = order
	world_def = WorldRegistry.world_by_order(order)
	data = WorldRegistry.map_world(order)
	world_state = WorldOverview.world_state(world_def) if world_def else "locked"
	if map_root:
		remove_child(map_root)
		map_root.queue_free()
	nodes.clear()
	selected = null
	map_root = Node2D.new()
	map_root.name = "Map"
	add_child(map_root)
	_build_art()
	_build_path()
	markers = MapMarkers.new().setup(data)
	map_root.add_child(markers)
	for n in data.get("nodes", []):
		var mn := MapNode.new().setup(n)
		map_root.add_child(mn)
		nodes.append(mn)
	_build_player_marker()
	_build_hud()
	_layout_hud()
	_focus_initial()


func _build_art() -> void:
	art = Sprite2D.new()
	art.name = "Art"
	art.centered = true
	art.position = MAP_SIZE / 2.0
	var tex: Texture2D = Assets.fetch(world_def.background) as Texture2D if world_def else null
	if tex:
		art.texture = tex
		var cover := MapData.cover_size(tex.get_size(), MAP_SIZE)
		art.scale = cover / tex.get_size()
		art_rect = Rect2(MAP_SIZE / 2.0 - cover / 2.0, cover)
		overscroll = MapData.overscroll(tex.get_size(), MAP_SIZE)
	else:
		art_rect = Rect2(Vector2.ZERO, MAP_SIZE)
		overscroll = Vector2.ZERO
	map_root.add_child(art)
	if world_state in ["locked", "coming_soon"]:
		art.modulate = Color(0.62, 0.6, 0.72)


func _build_path() -> void:
	var pts: PackedVector2Array = data.get("path", PackedVector2Array())
	if pts.size() < 2:
		return
	var specs := [
		["PathShadow", 24.0, Color(0, 0, 0, 0.27), Vector2(0, 4)],
		["PathBorder", 22.0, data.path_border, Vector2.ZERO],
		["PathSurface", 14.0, data.path_surface, Vector2.ZERO],
	]
	for s in specs:
		var l := Line2D.new()
		l.name = s[0]
		l.points = pts
		l.width = s[1]
		l.default_color = s[2]
		l.position = s[3]
		l.joint_mode = Line2D.LINE_JOINT_ROUND
		l.begin_cap_mode = Line2D.LINE_CAP_ROUND
		l.end_cap_mode = Line2D.LINE_CAP_ROUND
		l.antialiased = true
		map_root.add_child(l)


## Nib in a speech-bubble marker above the current level (or the start flag).
func _build_player_marker() -> void:
	player_marker = Node2D.new()
	player_marker.name = "PlayerMarker"
	var bubble := Panel.new()
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = UiTheme.C.ui_text
	sb.border_color = MapNode.OUTLINE
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(12)
	bubble.add_theme_stylebox_override("panel", sb)
	bubble.size = Vector2(44, 48)
	bubble.position = Vector2(-22, -48)
	player_marker.add_child(bubble)
	var nib := NibMascot.new("idle1", 2)
	nib.name = "Nib"
	nib.position = Vector2(-22, -46)
	nib.size = Vector2(44, 44)
	player_marker.add_child(nib)
	map_root.add_child(player_marker)
	_place_player_marker()


func _place_player_marker() -> void:
	var cur := SaveService.current_level()
	var n := node_of(cur)
	if n and world_state not in ["locked", "coming_soon"]:
		player_marker.visible = true
		player_marker.position = n.position - Vector2(0, n.radius() + 12)
	elif world_state not in ["locked", "coming_soon"] and SaveService.completed_count(world_def.first_level, world_def.last_level()) == 0:
		player_marker.visible = true
		player_marker.position = data.start_flag - Vector2(0, 26)
	else:
		player_marker.visible = false


## ---- HUD (board 21 "Map HUD", 844 × 390 layout, all inside safe_rect()) ----------------------

func _build_hud() -> void:
	if hud_layer == null:
		hud_layer = CanvasLayer.new()
		hud_layer.name = "HudLayer"
		hud_layer.layer = 10
		add_child(hud_layer)
	for c in hud_layer.get_children():
		hud_layer.remove_child(c)
		c.queue_free()
	card = null
	hud = Control.new()
	hud.name = "Hud"
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(hud)
	hud.add_child(_vignette())
	home_btn = Kit.icon_only("home", func() -> void: Nav.goto(&"main_menu"))
	home_btn.name = "Home"
	settings_btn = Kit.icon_only("gear", func() -> void: open_modal(SettingsScreen.new().setup()))
	settings_btn.name = "Settings"
	prev_btn = Kit.icon_only("left", func() -> void: _switch_world(-1))
	prev_btn.name = "Prev"
	next_btn = Kit.icon_only("right", func() -> void: _switch_world(1))
	next_btn.name = "Next"
	worlds_btn = Kit.icon_button(tr("map.worlds"), "grid", "SecondaryButton", func() -> void: Nav.goto(&"world_overview"))
	worlds_btn.name = "Worlds"
	recenter_btn = Kit.icon_only("flag", recenter)
	recenter_btn.name = "Recenter"
	recenter_btn.tooltip_text = tr("map.recenter")
	play_btn = Kit.icon_button("", "play", "PrimaryButton", _on_play_current)
	play_btn.name = "PlayCurrent"
	for b in [home_btn, settings_btn, prev_btn, next_btn, worlds_btn, recenter_btn, play_btn]:
		b.custom_minimum_size.y = 44
		b.focus_mode = Control.FOCUS_NONE if b in [prev_btn, next_btn] else Control.FOCUS_ALL
		hud.add_child(b)
	# Title chip: WORLD 0N (gold, pixel 14) + name (display 22) + progress chip.
	title_chip = PanelContainer.new()
	title_chip.name = "TitleChip"
	title_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(UiTheme.C.ui_bg, 0.9)
	sb.border_color = UiTheme.C.ui_border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 14; sb.content_margin_right = 10
	sb.content_margin_top = 2; sb.content_margin_bottom = 2
	title_chip.add_theme_stylebox_override("panel", sb)
	title_chip.custom_minimum_size = Vector2(0, 48)
	var row := Kit.hbox(10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var wl := Kit.label(tr("world.number") % world_order, "PixelLabel")
	wl.add_theme_color_override("font_color", UiTheme.C.gold)
	wl.add_theme_font_size_override("font_size", 14)
	wl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(wl)
	var nm := Kit.label(tr(world_def.name_key) if world_def else "", "DisplayLabel")
	nm.name = "WorldName"
	nm.add_theme_font_size_override("font_size", 22)
	nm.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(nm)
	var done := SaveService.completed_count(world_def.first_level, world_def.last_level()) if world_def else 0
	progress_chip = Kit.chip("%d / %d" % [done, world_def.level_count if world_def else 20], UiTheme.C.ui_text)
	progress_chip.name = "Progress"
	progress_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	progress_chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(progress_chip)
	title_chip.add_child(row)
	hud.add_child(title_chip)
	lock_panel = null
	if world_state in ["locked", "coming_soon"]:
		lock_panel = _lock_panel()
		hud.add_child(lock_panel)
	_refresh_play_button()


func _vignette() -> TextureRect:
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 0))
	g.set_color(1, Color(0, 0, 0, 0.35))
	g.set_offset(0, 0.55)
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 1.0)
	gt.width = 128
	gt.height = 64
	var t := TextureRect.new()
	t.name = "Vignette"
	t.texture = gt
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## Locked / unreleased world: a compact banner in the bottom HUD band (where PLAY sits on an
## open world), so it never hides nodes; the map stays browsable as a preview.
func _lock_panel() -> PanelContainer:
	var p := PanelContainer.new()
	p.name = "LockPanel"
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(UiTheme.C.ui_bg, 0.92)
	sb.border_color = UiTheme.C.ui_border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 14; sb.content_margin_right = 16
	sb.content_margin_top = 4; sb.content_margin_bottom = 4
	p.add_theme_stylebox_override("panel", sb)
	p.custom_minimum_size = Vector2(0, 44)
	var h := Kit.hbox(10)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ic := PixelIcon.new("lock" if world_state == "locked" else "hourglass", UiTheme.C.gold)
	ic.custom_minimum_size = Vector2(22, 22)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(ic)
	var v := Kit.vbox(0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	var t := Kit.label(tr("map.locked.title") if world_state == "locked" else tr("worlds.coming_soon"), "PixelLabel")
	t.add_theme_color_override("font_color", UiTheme.C.gold)
	v.add_child(t)
	var body: String = tr("worlds.unlock_hint") % (world_order - 1) if world_state == "locked" else tr("map.coming_soon.body")
	var b := Kit.label(body, "KeyLabel")
	b.name = "Reason"
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	v.add_child(b)
	h.add_child(v)
	p.add_child(h)
	return p


func _layout_hud() -> void:
	var r := safe_rect()
	var vp := vp_size()
	home_btn.position = r.position + Vector2(12, 8)
	settings_btn.reset_size()
	settings_btn.position = Vector2(r.end.x - 12 - settings_btn.size.x, r.position.y + 8)
	title_chip.reset_size()
	var max_w := settings_btn.position.x - 16 - (home_btn.position.x + 60)
	title_chip.position = Vector2(home_btn.position.x + 60, r.position.y + 8)
	if title_chip.size.x > max_w:
		(title_chip.find_child("WorldName", true, false) as Label).text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		(title_chip.find_child("WorldName", true, false) as Label).custom_minimum_size.x = maxf(60, max_w - 200)
		title_chip.reset_size()
	prev_btn.position = Vector2(r.position.x + 12, vp.y / 2.0 - 22)
	next_btn.reset_size()
	next_btn.position = Vector2(r.end.x - 12 - next_btn.size.x, vp.y / 2.0 - 22)
	worlds_btn.reset_size()
	worlds_btn.position = Vector2(r.position.x + 12, r.end.y - 8 - worlds_btn.size.y)
	recenter_btn.position = Vector2(worlds_btn.position.x + worlds_btn.size.x + 10, worlds_btn.position.y)
	play_btn.reset_size()
	play_btn.position = Vector2(r.end.x - 12 - play_btn.size.x, r.end.y - 8 - play_btn.size.y)
	if lock_panel:
		var left := worlds_btn.position.x + worlds_btn.size.x + 12
		var right := r.end.x - 12
		var reason := lock_panel.find_child("Reason", true, false) as Label
		# A trimming label has no natural minimum width: size it from the text, capped by the room.
		var natural := reason.get_theme_font("font").get_string_size(reason.text, HORIZONTAL_ALIGNMENT_LEFT, -1,
			reason.get_theme_font_size("font_size")).x + 4.0
		reason.custom_minimum_size.x = minf(natural, maxf(80.0, right - left - 70.0))
		lock_panel.reset_size()
		lock_panel.position = Vector2(clampf((left + right) / 2.0 - lock_panel.size.x / 2.0, left, right - lock_panel.size.x),
			worlds_btn.position.y + worlds_btn.size.y - lock_panel.size.y)
	_update_arrows()
	if card:
		place_card()


func _refresh_play_button() -> void:
	var cur := SaveService.current_level()
	var in_world := world_def != null and world_def.contains_level(cur) and world_state not in ["locked", "coming_soon"]
	play_btn.visible = in_world
	recenter_btn.visible = in_world
	if in_world:
		var t := (tr("map.play") % cur) if WorldRegistry.is_playable(cur) else (tr("map.level") % cur)
		for l in play_btn.find_children("*", "Label", true, false):
			(l as Label).text = t
		play_btn.custom_minimum_size.x = maxf(120, play_btn.get_child(0).get_minimum_size().x + 40)


## Area of the screen where nodes are never under the HUD (between the top and bottom bands and
## clear of the side arrows). Focus and card placement aim inside it.
func clear_rect() -> Rect2:
	var r := safe_rect()
	return Rect2(r.position.x + ARROW_GUTTER, r.position.y + HUD_TOP,
		r.size.x - ARROW_GUTTER * 2.0, r.size.y - HUD_TOP - HUD_BOTTOM)


## Hide an arrow when there is no world on that side, or when it would sit over a node / the gate
## / the boss at the current camera position (it would steal their taps).
func _update_arrows() -> void:
	if prev_btn == null:
		return
	_place_arrow(prev_btn, world_order > 1)
	_place_arrow(next_btn, world_order < WorldRegistry.world_count())


## Arrow at the vertical centre of its edge, or slid up / down to the nearest free spot between
## the HUD bands; hidden only when every spot would cover a node, the gate or the boss.
func _place_arrow(b: Button, wanted: bool) -> void:
	if not wanted:
		b.visible = false
		return
	var r := safe_rect()
	var top := r.position.y + HUD_TOP
	var bottom := r.end.y - HUD_BOTTOM - b.size.y
	var mid := vp_size().y / 2.0 - b.size.y / 2.0
	for dy in [0.0, -56.0, 56.0, -112.0, 112.0, -168.0, 168.0]:
		var y: float = mid + dy
		if y < top or y > bottom:
			continue
		if not _covers_map_item(Rect2(Vector2(b.position.x, y), b.size)):
			b.position.y = y
			b.visible = true
			return
	b.visible = false


func _covers_map_item(screen_r: Rect2) -> bool:
	var r := screen_r.grow(6.0)
	for n in nodes:
		if r.intersects(map_to_screen_rect(n.bounds())):
			return true
	if markers and markers.gate_state != "none" and r.intersects(map_to_screen_rect(markers.gate_rect())):
		return true
	return false


## ---- camera ----------------------------------------------------------------------------------

func cam_limits() -> Rect2:
	var vp := vp_size()
	var lo := -overscroll
	var hi := MAP_SIZE + overscroll - vp
	# Viewport larger than the map on an axis: centre it.
	if hi.x < lo.x:
		lo.x = (MAP_SIZE.x - vp.x) / 2.0
		hi.x = lo.x
	if hi.y < lo.y:
		lo.y = (MAP_SIZE.y - vp.y) / 2.0
		hi.y = lo.y
	return Rect2(lo, hi - lo)


func clamp_cam(c: Vector2) -> Vector2:
	var l := cam_limits()
	return Vector2(clampf(c.x, l.position.x, l.end.x), clampf(c.y, l.position.y, l.end.y))


func set_cam(c: Vector2) -> void:
	cam = clamp_cam(c)
	_view_center = cam + vp_size() / 2.0
	if map_root:
		map_root.position = -cam.round()
	_update_arrows()
	if card and not _dragging:
		place_card()


## Camera position that puts a map point at the centre of the clear area (clamped).
func cam_for(p: Vector2) -> Vector2:
	return clamp_cam(p - clear_rect().get_center())


func map_to_screen(p: Vector2) -> Vector2:
	return p - cam.round()


func screen_to_map(p: Vector2) -> Vector2:
	return p + cam.round()


func map_to_screen_rect(r: Rect2) -> Rect2:
	return Rect2(map_to_screen(r.position), r.size)


func focus_on(p: Vector2, instant: bool = false) -> void:
	velocity = Vector2.ZERO
	if instant or not NibMascot.motion_allowed():
		has_target = false
		set_cam(cam_for(p))
	else:
		cam_target = cam_for(p)
		has_target = true


func _focus_initial() -> void:
	var lv := focus_level
	if just_completed > 0:
		var nxt := just_completed + 1
		lv = nxt if node_of(nxt) and SaveService.is_unlocked(nxt) else just_completed
	var at_start := false
	if lv == 0 or node_of(lv) == null:
		var cur := SaveService.current_level()
		at_start = node_of(cur) == null
		lv = cur if not at_start else (world_def.first_level if world_def else 1)
	var n := node_of(lv)
	if n and at_start:
		# Opening a world from its start: frame the start flag and the first node together, so the
		# flag never opens under the HUD (seen on W08, flag near the top-left corner).
		set_cam(cam_for((n.position + data.start_flag) / 2.0))
	else:
		set_cam(cam_for(n.position) if n else Vector2.ZERO)
	if just_completed > 0:
		if world_def and just_completed == world_def.last_level() and SaveService.is_completed(just_completed):
			show_world_complete.call_deferred()
		else:
			_play_unlock(just_completed + 1)
		just_completed = 0


## World Complete after the boss level; Continue moves to the next world's map when it is open.
func show_world_complete() -> WorldComplete:
	var wc := WorldComplete.new().setup(world_def)
	wc.continue_requested.connect(func() -> void:
		if markers.gate_state == "open":
			_switch_world(1))
	return open_modal(wc) as WorldComplete


## Back to the current level (button / after a long drag).
func recenter() -> void:
	var n := node_of(SaveService.current_level())
	if n:
		focus_on(n.position)


func _process(delta: float) -> void:
	_clock += delta
	if has_target:
		var k := 1.0 - exp(-FOCUS_SPEED * delta)
		var c := cam.lerp(cam_target, k)
		if c.distance_to(cam_target) < 0.5:
			c = cam_target
			has_target = false
		set_cam(c)
	elif not _dragging and velocity.length() > 5.0:
		set_cam(cam + velocity * delta)
		velocity *= exp(-FRICTION * delta)
		var l := cam_limits()
		if cam.x <= l.position.x or cam.x >= l.end.x:
			velocity.x = 0.0
		if cam.y <= l.position.y or cam.y >= l.end.y:
			velocity.y = 0.0
	elif velocity != Vector2.ZERO and not _dragging:
		velocity = Vector2.ZERO


## ---- input -----------------------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if top_modal() != null or Nav.busy:
		super(event)
		return
	if event is InputEventScreenTouch:
		_on_touch(event)
	elif event is InputEventScreenDrag:
		_on_drag(event)
	elif event is InputEventMouseButton and event.pressed and event.device != InputEvent.DEVICE_ID_EMULATION:
		var step := 60.0
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				_wheel(Vector2(0, -step) if not event.shift_pressed else Vector2(-step, 0))
			MOUSE_BUTTON_WHEEL_DOWN:
				_wheel(Vector2(0, step) if not event.shift_pressed else Vector2(step, 0))
			MOUSE_BUTTON_WHEEL_LEFT:
				_wheel(Vector2(-step, 0))
			MOUSE_BUTTON_WHEEL_RIGHT:
				_wheel(Vector2(step, 0))
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("move_right"):
		select_step(1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_left") or event.is_action_pressed("move_left"):
		select_step(-1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept") and card:
		if NodeState.playable(card.state):
			_play(card.level)
		get_viewport().set_input_as_handled()
	else:
		super(event)


func _wheel(d: Vector2) -> void:
	has_target = false
	velocity = Vector2.ZERO
	set_cam(cam + d)
	get_viewport().set_input_as_handled()


func _on_touch(e: InputEventScreenTouch) -> void:
	if e.pressed:
		if _touch_index != -1:
			return            # second finger: ignored (no pinch zoom on the map)
		_touch_index = e.index
		_press_pos = e.position
		_press_cam = cam
		_dragging = false
		has_target = false
		velocity = Vector2.ZERO
		_drag_samples.clear()
	elif e.index == _touch_index:
		_touch_index = -1
		if _dragging:
			_dragging = false
			velocity = _release_velocity() if NibMascot.motion_allowed() else Vector2.ZERO
			if card:
				place_card()
		else:
			tap(e.position)
	get_viewport().set_input_as_handled()


func _on_drag(e: InputEventScreenDrag) -> void:
	if e.index != _touch_index:
		return
	if not _dragging and e.position.distance_to(_press_pos) > TAP_SLOP:
		_dragging = true
	if _dragging:
		set_cam(_press_cam - (e.position - _press_pos))
		_drag_samples.append([_clock, e.position])
		while _drag_samples.size() > 1 and _clock - float(_drag_samples[0][0]) > 0.1:
			_drag_samples.pop_front()
	get_viewport().set_input_as_handled()


func _release_velocity() -> Vector2:
	if _drag_samples.size() < 2:
		return Vector2.ZERO
	var a: Array = _drag_samples[0]
	var b: Array = _drag_samples[-1]
	var dt := float(b[0]) - float(a[0])
	if dt <= 0.0 or _clock - float(b[0]) > 0.08:
		return Vector2.ZERO
	return (-((b[1] as Vector2) - (a[1] as Vector2)) / dt).limit_length(MAX_FLING)


## A tap at a screen position: node → select / shake; chest / gate → notice; empty → close card.
func tap(screen_pos: Vector2) -> void:
	var p := screen_to_map(screen_pos)
	var n := node_at(p)
	if n:
		select(n)
		return
	var chest := markers.chest_at(p)
	if chest > 0:
		_on_chest(chest)
		return
	if markers.gate_hit(p):
		_on_gate()
		return
	deselect()


func node_at(p: Vector2) -> MapNode:
	var best: MapNode
	var best_d := INF
	for n in nodes:
		var d := p.distance_to(n.position)
		if d <= n.hit_radius() and d < best_d:
			best = n
			best_d = d
	return best


func node_of(level: int) -> MapNode:
	for n in nodes:
		if n.level == level:
			return n
	return null


## ---- selection & card --------------------------------------------------------------------

func select(n: MapNode) -> void:
	if not NodeState.opens_card(n.state):
		_shake(n)
		Audio.play("ui_tap")
		toast(tr("map.locked_node") if n.state in ["locked", "boss_locked"] else tr("map.unavailable"))
		return
	if selected == n and card:
		return
	if selected and is_instance_valid(selected):
		selected.selected = false
		selected.queue_redraw()
	selected = n
	n.selected = true
	_pop(n)
	Audio.play("ui_tap")
	_open_card(n)
	node_selected.emit(n.level)


func deselect() -> void:
	if selected and is_instance_valid(selected):
		selected.selected = false
		selected.queue_redraw()
	selected = null
	if card:
		card.queue_free()
		card = null


## Keyboard / gamepad: move the selection to the previous / next node that opens a card.
func select_step(dir: int) -> void:
	var start := nodes.find(selected) if selected else -1
	if start == -1:
		var cur := node_of(SaveService.current_level())
		start = nodes.find(cur) - dir if cur else (-1 if dir > 0 else nodes.size())
	var i := start + dir
	while i >= 0 and i < nodes.size():
		if NodeState.opens_card(nodes[i].state):
			select(nodes[i])
			if card and card.visible:
				return
			focus_on(nodes[i].position)
			return
		i += dir


func _open_card(n: MapNode) -> void:
	if card:
		card.queue_free()
	card = LevelCard.new().setup(n.level, n.state, use_compact_card(), markers != null and markers.chests.has(n.level))
	card.play_requested.connect(_play)
	card.close_requested.connect(deselect)
	hud.add_child(card)
	card.reset_size()
	if not place_card():
		# No room beside the node where it is: ease the camera so the node sits at the centre of
		# the clear area (there the card always fits on one side), then place it again.
		var target := cam_for(n.position)
		if NibMascot.motion_allowed():
			_ease_then_place(target)
		else:
			set_cam(target)
			place_card()


func _ease_then_place(target: Vector2) -> void:
	cam_target = target
	has_target = true


## Puts the card beside the selected node, the first spot fully inside the safe area, clear of
## the HUD buttons and not overlapping the node. Pass 1 also keeps the neighbour nodes and the
## player marker visible (sides, then diagonals, then offset above / below); pass 2 (the Phase 3
## rule: right → left → above → below) accepts covering them when nothing else fits. Returns
## false (card hidden) when nothing fits at the current camera position.
func place_card() -> bool:
	if card == null or selected == null:
		return false
	card.reset_size()
	var sz := card.size
	var nb := map_to_screen_rect(selected.bounds()).grow(8.0)
	var c := nb.get_center()
	var right := nb.end.x + 4
	var left := nb.position.x - 4 - sz.x
	var above := nb.position.y - 4 - sz.y
	var below := nb.end.y + 4
	var sides := [
		Vector2(right, c.y - sz.y / 2.0), Vector2(left, c.y - sz.y / 2.0),
		Vector2(c.x - sz.x / 2.0, above), Vector2(c.x - sz.x / 2.0, below),
	]
	if card.compact:
		# Board 43: 12 pt above the node, else below; the side spots stay as fallbacks.
		var nb0 := map_to_screen_rect(selected.bounds())
		sides = [Vector2(c.x - sz.x / 2.0, nb0.position.y - 12 - sz.y), Vector2(c.x - sz.x / 2.0, nb0.end.y + 12)] + sides
	var extra := [
		Vector2(right, above + sz.y * 0.5), Vector2(right, below - sz.y * 0.5),
		Vector2(left, above + sz.y * 0.5), Vector2(left, below - sz.y * 0.5),
		Vector2(right, above), Vector2(right, below), Vector2(left, above), Vector2(left, below),
		Vector2(nb.position.x, above), Vector2(nb.end.x - sz.x, above),
		Vector2(nb.position.x, below), Vector2(nb.end.x - sz.x, below),
	]
	var soft := card_soft_obstacles(selected)
	var area := safe_rect().grow(-4.0)
	for pass_i in 2:
		for p in (sides + extra if pass_i == 0 else sides):
			var r := Rect2(p, sz)
			# Slide vertically / horizontally inside the area before giving up on a spot.
			r.position.y = clampf(r.position.y, area.position.y, area.end.y - sz.y)
			r.position.x = clampf(r.position.x, area.position.x, area.end.x - sz.x)
			if not area.encloses(r) or r.intersects(nb) or _hits_hud(r):
				continue
			if pass_i == 0 and soft.any(func(o: Rect2) -> bool: return r.intersects(o)):
				continue
			card.position = r.position
			card.visible = true
			return true
	card.visible = false
	return false


## Screen rects the card should rather not cover when the node is selected: the neighbour nodes
## on the path (previous / next) and the player marker (Nib bubble).
func card_soft_obstacles(n: MapNode) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var i := nodes.find(n)
	for j in [i - 1, i + 1]:
		if i >= 0 and j >= 0 and j < nodes.size():
			out.append(map_to_screen_rect(nodes[j].bounds()).grow(4.0))
	if player_marker and player_marker.visible:
		out.append(map_to_screen_rect(Rect2(player_marker.position + Vector2(-22, -48), Vector2(44, 48))).grow(4.0))
	if markers:
		for lv in markers.chests:    # chests with their badge (Phase 4.1: the compact card hid one)
			out.append(map_to_screen_rect(markers.chest_rect(lv)).grow(6.0))
	return out


## Compact Level Card on short screens (board 43): every landscape phone is under 400 pt tall.
func use_compact_card() -> bool:
	return vp_size().y < LevelCard.COMPACT_BELOW_H


func _hits_hud(r: Rect2) -> bool:
	for b in [home_btn, settings_btn, title_chip, worlds_btn, recenter_btn, play_btn, prev_btn, next_btn]:
		if b and b.visible and r.intersects(Rect2(b.position, b.size).grow(4.0)):
			return true
	return false


func card_rect() -> Rect2:
	return Rect2(card.position, card.size) if card and card.visible else Rect2()


## ---- actions ---------------------------------------------------------------------------------

func _play(level: int) -> void:
	if not WorldRegistry.is_playable(level):
		toast(tr("card.status.coming_soon"))
		return
	Nav.play_level(level)


func _on_play_current() -> void:
	var cur := SaveService.current_level()
	if WorldRegistry.is_playable(cur):
		_play(cur)
	else:
		var n := node_of(cur)
		if n:
			focus_on(n.position)
			select(n)


func _on_chest(lv: int) -> void:
	Audio.play("ui_tap")
	toast(tr("map.chest.locked") % lv if markers.chest_states.get(lv) == "locked" else tr("map.chest.soon"))


func _on_gate() -> void:
	Audio.play("ui_tap")
	match markers.gate_state:
		"open":
			_switch_world(1)
		"coming_soon":
			toast(tr("worlds.world_coming_soon") % (world_order + 1))
		_:
			toast(tr("map.gate.locked") % world_order)


func _switch_world(dir: int) -> void:
	var o := world_order + dir
	if o < 1 or o > WorldRegistry.world_count():
		return
	Nav.open_map(o, 0)


func on_back() -> void:
	if card:
		deselect()
		return
	Nav.goto(&"world_overview")


func focus_default() -> void:
	if top_modal() == null and get_viewport():
		var f := get_viewport().gui_get_focus_owner()
		if f:
			f.release_focus()


func modals_changed() -> void:
	refresh_states()


## Progress / settings may have changed (Reset Progress in Settings): re-read every state.
func refresh_states() -> void:
	if world_def == null:
		return
	world_state = WorldOverview.world_state(world_def)
	for n in nodes:
		n.refresh()
	markers.refresh()
	_place_player_marker()
	if card and selected:
		var lv := selected.level
		deselect()
		var n := node_of(lv)
		if n and NodeState.opens_card(n.state):
			select(n)
	var done := SaveService.completed_count(world_def.first_level, world_def.last_level())
	(progress_chip.get_node("Text") as Label).text = "%d / %d" % [done, world_def.level_count]
	_refresh_play_button()
	_layout_hud()


## ---- animation (one-shot tweens, killed before reuse; instant with Reduced Motion) ----------

func _pop(n: MapNode) -> void:
	if n.pop_tween and n.pop_tween.is_valid():
		n.pop_tween.kill()
	if not NibMascot.motion_allowed():
		n.set_pop(1.0)
		return
	n.pop_tween = create_tween()
	n.pop_tween.tween_method(n.set_pop, 1.0, 1.12, 0.08)
	n.pop_tween.tween_method(n.set_pop, 1.12, 1.0, 0.1)


func _shake(n: MapNode) -> void:
	if n.pop_tween and n.pop_tween.is_valid():
		n.pop_tween.kill()
	if not NibMascot.motion_allowed():
		return
	n.pop_tween = create_tween()
	for x in [6.0, -6.0, 4.0, -4.0, 0.0]:
		n.pop_tween.tween_property(n, "shake", x, 0.04)
	n.pop_tween.tween_callback(n.queue_redraw)


## Unlock after completing a level: the next node pops and a toast names it.
func _play_unlock(lv: int) -> void:
	var n := node_of(lv)
	if n == null or not SaveService.is_unlocked(lv):
		return
	toast(tr("map.unlocked") % lv)
	_pop(n)


## Size change (rotation glitch on resume, split screen): keep the same map point centred instead
## of clamping the old top-left corner to transient limits (seen on device after background →
## foreground).
func _on_resized() -> void:
	var center := _view_center
	_layout_hud()
	if center != Vector2.ZERO:
		set_cam(center - vp_size() / 2.0)
		_view_center = center


func _notification(what: int) -> void:
	super(what)
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		# The release of a touch in progress never arrives once the app is in the background.
		_touch_index = -1
		_dragging = false
		velocity = Vector2.ZERO


func _on_locale(_code: String) -> void:
	var keep := cam
	var sel := selected.level if selected else 0
	_build_hud()
	markers.refresh()
	_layout_hud()
	set_cam(keep)
	if sel:
		var n := node_of(sel)
		selected = null
		if n:
			select(n)
