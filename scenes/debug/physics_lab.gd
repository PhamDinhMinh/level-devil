class_name PhysicsLab
extends Node
## Phase 4.1.1 R1.2 Physics Test Playground (debug builds only; Nav refuses it in release, and it
## is opened from the Debug Launcher). Plays the 14 fixture zones of LabZones with the production
## Player, Stage, traps, HUD and touch controls, and switches live between:
##   physics      Current (player_tuning.tres, production) / P-S / P-S2 / P-S3 / P-S4
##                (player_tuning_ps*.tres; R1.2.1 arc variants: same run, collider, hurtbox and
##                geometry, only gravity / jump velocity / spring change)
##   camera       K zoom 1.0 / M zoom 0.8 / R zoom 0.54 / RB = R with the R1.3 control band
##                (view only; world, physics and colliders are unchanged). RB keeps the bottom
##                CONTROL_BAND pt of the view under the main floor top, so the touch buttons
##                (screen y ≈ 550–680 of 720) sit over the ground fill, not over Nib or the floor;
##                the camera follows x and only rises for high jumps.
##   jump buffer  0 / 2 frames (P-S variants only; Current keeps its 0.10 s)
##   spikes       12 / 15 pt (zone 4 always shows both)
## Every change rebuilds the zone from scratch, so no velocity, collision or trap state survives.
## Nothing here touches the 25 production stages, saves or settings.

const CURRENT := preload("res://player/player_tuning.tres")
const PS := preload("res://player/player_tuning_ps.tres")
## R1.2.1 arc variants (apex pt / air s): P-S 64/0.45, P-S2 60/0.433, P-S3 56/0.40, P-S4 52/0.383.
const VARIANTS := {
	"ps": preload("res://player/player_tuning_ps.tres"),
	"ps2": preload("res://player/player_tuning_ps2.tres"),
	"ps3": preload("res://player/player_tuning_ps3.tres"),
	"ps4": preload("res://player/player_tuning_ps4.tres"),
}
const ZOOMS := {"K": 1.0, "M": 0.8, "R": 0.54, "RB": 0.54, "REF": 0.54}
## R2.0 reference camera (REF): the reference never scrolls. In a reference room (zones 15+) the
## stage shows its fixed ROOM_VIEW (Stage.view_rect: fit to the screen, centred, flat bars
## outside). Zones 1–14 are wider than one room, so there REF shows the full 720 pt zone height
## and follows x only (a lab fallback, not a reference behaviour).
const REF_H := 720.0
## R1.3 camera band: in RB the main floor top is pinned at FLOOR_FRAC of the view height
## (≈ 504 of 720 px), so the bottom 30 % (≈ 216 pt at zoom 0.54, the touch buttons' band) shows
## only the ground fill under the floor. The camera rises above that only to keep Nib in view.
const FLOOR_FRAC := 0.70
const SPRITE_HALF := 15.0      ## Nib's visible body is 30 pt wide (10 art px incl. outline).

## R2.0 Visual Polish Gate: zones shown in the Sunset Mint art style (G2 final) with the REF camera.
## Visual and HUD only; geometry, physics, colliders and traps are the same as in any other style.
const SUNSET_ZONES := [16, 19]

## Options survive leaving and re-opening the lab (session only, never saved).
static var cfg := {"physics": "ps2", "camera": "REF", "buffer": 0, "spike": 15, "zone": 19}

var world_root: Node2D
var stage: Stage
var hud: Hud
var info: Label
var info_box: PanelContainer
var panel_layer: CanvasLayer
var panel: Control
var toast: Label
var zones: LabZones
var tuning: PlayerTuning
var builds := 0                ## Zone builds (tests).
## Live measurements (shown in the info chip; tests read them too).
var m := {}
var _was_on := true
var _air_f := 0
var _y0 := 0.0
var _x0 := 0.0
var _min_y := 0.0
var _jumped_this_air := false
var deaths := 0
var _slide_x := NAN
var _prev_x := 0.0           ## Player x after the previous step (last supported position).


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_physics_priority = 100        # after the player moved this frame
	world_root = Node2D.new()
	world_root.name = "World"
	world_root.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(world_root)
	hud = Hud.new()
	hud.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(hud)
	hud.pause_pressed.connect(open_panel)
	hud.restart_pressed.connect(load_zone)
	hud.level_label.text = "PHYSICS LAB"
	hud.progress_box.visible = false
	var il := CanvasLayer.new()
	il.layer = 11
	add_child(il)
	info_box = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(UiTheme.C.ui_surface, 0.88)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 10; sb.content_margin_right = 10
	sb.content_margin_top = 4; sb.content_margin_bottom = 4
	info_box.add_theme_stylebox_override("panel", sb)
	info_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_box.set_anchors_preset(Control.PRESET_CENTER_TOP)
	info_box.grow_horizontal = Control.GROW_DIRECTION_BOTH     # stays centred between the HUD chips
	info_box.offset_top = 8
	il.add_child(info_box)
	info = Label.new()
	info.add_theme_font_size_override("font_size", 10)
	info.add_theme_color_override("font_color", UiTheme.C.ui_text)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info_box.add_child(info)
	toast = Kit.label("", "HeroLabel", HORIZONTAL_ALIGNMENT_CENTER)
	toast.add_theme_color_override("font_color", UiTheme.C.green)
	toast.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	toast.visible = false
	il.add_child(toast)
	panel_layer = CanvasLayer.new()
	panel_layer.layer = 20
	add_child(panel_layer)
	Game.focus_lost.connect(_on_focus_lost)
	load_zone()


# ---- configuration -------------------------------------------------------------------------

func make_tuning() -> PlayerTuning:
	if not VARIANTS.has(cfg.physics):
		return CURRENT
	var base: PlayerTuning = VARIANTS[cfg.physics]
	var t: PlayerTuning = base.duplicate()
	t.buffer_frames = int(cfg.buffer)
	t.label = "%s buf%d" % [base.label, int(cfg.buffer)]
	return t


func physics_name() -> String:
	return (VARIANTS[cfg.physics] as PlayerTuning).label if VARIANTS.has(cfg.physics) else "Current"


## Change one option and rebuild the zone (safe reset: fresh stage, player at spawn, motion cleared).
func set_option(key: String, value: Variant) -> void:
	cfg[key] = value
	if key == "zone":
		cfg.zone = wrapi(int(value), 1, LabZones.count() + 1)
	load_zone()
	if panel:
		_build_panel()


func load_zone() -> void:
	Game.release_all_inputs()
	hud.touch.release_all()
	toast.visible = false
	if stage:
		world_root.remove_child(stage)
		stage.queue_free()
		stage = null
	tuning = make_tuning()
	Game.art_style = &"sunset_mint" if sunset_zone() else &"bright_hills"
	zones = LabZones.new()
	zones.tall = int(cfg.spike) == 15
	zones.visual_hazard = VARIANTS.has(cfg.physics)
	zones.run = tuning.run_speed
	stage = zones.build(int(cfg.zone))
	if sunset_zone():
		zones.clean = true   # production look: no lab rulers, labels or readout over the new art
		var lm := stage.get_node_or_null("Marks") as CanvasItem
		if lm:
			lm.visible = false
	world_root.add_child(stage)
	stage.player.apply_tuning(tuning)
	stage.player.reset_to(stage.spawn_point)
	stage.player.jumped.connect(_on_jumped)
	stage.cleared.connect(_on_cleared)
	deaths = 0   # the HUD death chip counts deaths in this zone since its last (re)build
	hud.set_deaths(0)
	stage.player_died.connect(func(_s: Stage, _c: StringName) -> void:
		deaths += 1
		hud.set_deaths(deaths))
	var cam := stage.camera
	hud.touch.max_top = -1.0
	hud.set_sunset(false)
	hud.progress_box.visible = false
	if cfg.camera == "REF" and zones.room:
		stage.set_view(LabZones.ROOM_VIEW)
		var hills := stage.get_node_or_null("Hills") as BackgroundHills
		if hills:   # spread over the room and set on its floor (production stages: 840 pt, floor 288)
			hills.setup(String(stage.stage_id), LabZones.ROOM_W, zones.floor_y - 288.0)
		hud.touch.max_top = Stage.control_top(LabZones.ROOM_VIEW, hud.touch.size)
		hud.touch.layout_buttons()
		if sunset_zone():
			var f := Stage.fit_view(LabZones.ROOM_VIEW, hud.root.size)
			hud.set_sunset(true, f.screen, float(f.zoom))
			hud.set_stage(2, 5, 1)   # preview of the three pip states (a lab zone is one stage)
			hud.progress_box.visible = true
		cam.reset_smoothing()
		_reset_measure()
		return
	cam.zoom = Vector2.ONE * float(ZOOMS[cfg.camera])
	if cfg.camera == "REF":
		cam.zoom = Vector2.ONE * (cam.get_viewport_rect().size.y / REF_H)
	hud.touch.layout_buttons()
	cam.limit_left = 0
	cam.limit_top = -100000 if cfg.camera == "RB" else 0
	cam.limit_right = int(zones.width)
	cam.limit_bottom = 100000 if cfg.camera == "RB" else int(LabZones.ZH)
	_follow()
	cam.reset_smoothing()
	_reset_measure()


## Sunset Mint trial zone (needs the REF camera: the look is drawn for the fixed reference room).
func sunset_zone() -> bool:
	return cfg.camera == "REF" and int(cfg.zone) in SUNSET_ZONES


func _reset_measure() -> void:
	m = {"speed": 0.0, "top": 0.0, "slide": NAN, "apex": NAN, "air": NAN, "dist": NAN, "dy": NAN,
		"edge_sprite": NAN, "edge_collider": NAN, "jumps": 0}
	_was_on = true
	_slide_x = NAN
	builds += 1
	_update_info()


func _follow() -> void:
	if not (stage and stage.player):
		return
	var cam := stage.camera
	if stage.view_rect.has_area():
		return                      # fixed reference room: the camera never moves
	cam.position = stage.player.global_position + Vector2(0, -48)
	if cfg.camera == "REF":
		cam.position.y = REF_H / 2.0
	if cfg.camera == "RB":
		var vh := cam.get_viewport_rect().size.y / cam.zoom.y
		var pinned := LabZones.FY - FLOOR_FRAC * vh + vh / 2.0
		# Follow x; hold y on the floor pin unless Nib climbs into the top 15 % of the view.
		var high := stage.player.global_position.y - 48.0 - 0.15 * vh + vh / 2.0
		cam.position.y = minf(pinned, high)


# ---- measurements ----------------------------------------------------------------------------

func _on_jumped() -> void:
	var p := stage.player
	m.jumps += 1   # jumps since the zone was (re)built: shows coyote / buffer presses that took
	_jumped_this_air = true
	_y0 = p.global_position.y
	_x0 = p.global_position.x
	_min_y = _y0
	_air_f = 0


func _physics_process(_delta: float) -> void:
	if stage == null or get_tree().paused:
		return
	var p := stage.player
	_follow()
	if not p.is_active():
		_was_on = true
		_jumped_this_air = false
		return
	var on := p.is_on_floor()
	var vx := absf(p.velocity.x)
	m.speed = vx
	m.top = maxf(m.top, vx)
	var axis := Input.get_axis("move_left", "move_right")
	if on and absf(axis) < 0.01 and vx > 1.0 and is_nan(_slide_x):
		_slide_x = _prev_x   # position before the release step, as in the reference (from key-up)
	if on and absf(axis) < 0.01 and vx < 0.01 and not is_nan(_slide_x):
		m.slide = absf(p.global_position.x - _slide_x)
		_slide_x = NAN
	if absf(axis) > 0.01:
		_slide_x = NAN
	if _was_on and not on and not _jumped_this_air:
		_ledge_metric(_prev_x, p)
		_y0 = p.global_position.y
		_x0 = p.global_position.x
		_min_y = _y0
		_air_f = 0
	if not on:
		_air_f += 1
		_min_y = minf(_min_y, p.global_position.y)
	elif not _was_on:
		if _jumped_this_air:
			m.apex = _y0 - _min_y
			m.air = (_air_f + 1) / float(Engine.physics_ticks_per_second)   # takeoff step … landing step
			m.dist = absf(p.global_position.x - _x0)
			m.dy = p.global_position.y - _y0
		_jumped_this_air = false
	_was_on = on
	_prev_x = p.global_position.x
	if Engine.get_physics_frames() % 6 == 0:
		_update_info()


## Walked off a floor edge: how far was the visible sprite (and the collider) past the edge at the
## LAST step that still had floor support? Negative = still over the floor by that much.
func _ledge_metric(x: float, p: Player) -> void:
	if zones.edges.is_empty():
		return
	var best := zones.edges[0]
	for e in zones.edges:
		if absf(e - x) < absf(best - x):
			best = e
	var dir := 1.0 if x > best else -1.0      # walked off toward +x when the player is right of the edge
	var half_c := p.tuning.collider_size.x / 2.0
	m.edge_sprite = (x - dir * SPRITE_HALF - best) * dir
	m.edge_collider = (x - dir * half_c - best) * dir


func _fmt(v: float, d := 1) -> String:
	return "–" if is_nan(v) else String.num(v, d)


func _update_info() -> void:
	if info == null:
		return
	if info_box:
		info_box.visible = not (zones != null and zones.clean)   # production-look zone: no readout
	var buf := ("%d f" % int(cfg.buffer)) if VARIANTS.has(cfg.physics) else "0.10 s"
	info.text = "Z%d %s · %s · cam %s · buf %s · spikes %d\n" % [
		int(cfg.zone), LabZones.NAMES[int(cfg.zone) - 1], physics_name(),
		cfg.camera, buf, int(cfg.spike)]
	info.text += "speed %s (top %s) · slide %s\n" % [_fmt(m.speed, 0), _fmt(m.top, 0), _fmt(m.slide)]
	info.text += "jump #%d: apex %s · air %s s · dist %s · Δy %s\n" % [int(m.jumps), _fmt(m.apex), _fmt(m.air, 3), _fmt(m.dist), _fmt(m.dy, 0)]
	info.text += "edge (last support): sprite %s · collider %s" % [_fmt(m.edge_sprite), _fmt(m.edge_collider)]


# ---- flow ------------------------------------------------------------------------------------

func _on_cleared(_s: Stage) -> void:
	toast.text = "CLEAR"
	toast.visible = true
	await get_tree().create_timer(0.8).timeout
	if is_inside_tree():
		load_zone()


func _on_focus_lost() -> void:
	open_panel()


func open_panel() -> void:
	if panel:
		return
	Game.release_all_inputs()
	hud.touch.release_all()
	get_tree().paused = true
	_build_panel()


func close_panel() -> void:
	if panel:
		panel.queue_free()
		panel = null
	Game.release_all_inputs()
	get_tree().paused = false


func exit_lab() -> void:
	close_panel()
	Nav.goto(&"launcher")


func _build_panel() -> void:
	if panel:
		panel.queue_free()
	panel = Control.new()
	panel.name = "LabPanel"
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.add_child(Kit.scrim(0.55))
	panel_layer.add_child(panel)
	var v := Kit.center_panel(panel, 560)
	v.add_theme_constant_override("separation", 6)
	v.add_child(Kit.label("PHYSICS LAB · R2.0", "PixelLabel", HORIZONTAL_ALIGNMENT_CENTER))
	_row(v, "PHYSICS", "physics", [["CURRENT", "current"], ["P-S", "ps"], ["P-S2", "ps2"], ["P-S3", "ps3"], ["P-S4", "ps4"]])
	_row(v, "CAMERA", "camera", [["REF", "REF"], ["K 1.0", "K"], ["M 0.8", "M"], ["R 0.54", "R"], ["R+BAND", "RB"]])
	var b := _row(v, "JUMP BUFFER", "buffer", [["0 FRAMES", 0], ["2 FRAMES", 2]])
	for c in b.get_children():
		if c is Button:
			c.disabled = not VARIANTS.has(cfg.physics)
	_row(v, "SPIKES", "spike", [["12 PT", 12], ["15 PT", 15]])
	var zr := Kit.hbox(6)
	zr.add_child(_cap("ZONE"))
	# Fixed-width arrows: a long zone name must not shrink or move them (it is trimmed instead).
	var prev := _btn("◀", false, func() -> void: set_option("zone", int(cfg.zone) - 1))
	prev.size_flags_horizontal = Control.SIZE_FILL
	prev.custom_minimum_size.x = 120
	zr.add_child(prev)
	var zl := Kit.label("%d / %d  %s" % [int(cfg.zone), LabZones.count(), LabZones.NAMES[int(cfg.zone) - 1]], "PixelLabel", HORIZONTAL_ALIGNMENT_CENTER)
	zl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	zl.clip_text = true
	zl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	zl.custom_minimum_size.x = 1
	zr.add_child(zl)
	var next := _btn("▶", false, func() -> void: set_option("zone", int(cfg.zone) + 1))
	next.size_flags_horizontal = Control.SIZE_FILL
	next.custom_minimum_size.x = 120
	zr.add_child(next)
	v.add_child(zr)
	var act := Kit.hbox(6)
	act.add_child(_btn("RESUME", true, close_panel))
	act.add_child(_btn("RESET ZONE", false, func() -> void:
		load_zone()
		close_panel()))
	act.add_child(_btn("EXIT LAB", false, exit_lab))
	v.add_child(act)


func _cap(t: String) -> Label:
	var l := Kit.label(t, "MutedLabel")
	l.custom_minimum_size = Vector2(110, 0)
	return l


func _btn(t: String, primary: bool, cb: Callable) -> Button:
	var b := Kit.button(t, "PrimaryButton" if primary else "SecondaryButton", cb)
	b.custom_minimum_size = Vector2(0, 36)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 13)
	return b


func _row(parent: Control, caption: String, key: String, opts: Array) -> HBoxContainer:
	var r := Kit.hbox(6)
	r.name = "Row_" + key
	r.add_child(_cap(caption))
	for o in opts:
		var val: Variant = o[1]
		var b := _btn(o[0], str(cfg[key]) == str(val), func() -> void: set_option(key, val))
		b.name = "Opt_%s" % str(val)
		r.add_child(b)
	parent.add_child(r)
	return r


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if panel:
			close_panel()
		else:
			open_panel()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if panel:
			close_panel()
		else:
			open_panel()
		get_viewport().set_input_as_handled()


func _exit_tree() -> void:
	get_tree().paused = false
	Game.art_style = &"bright_hills"   # production stages keep Bright Hills
