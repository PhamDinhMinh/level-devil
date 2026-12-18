class_name UiTheme
extends RefCounted
## Builds the Godot Theme from the Phase 1 design tokens (board 02).
## Fonts per locale: pixel display/HUD fonts for locales they fully cover, Noto Sans otherwise.

const C := {
	# Gameplay: World 01 Palette C · Bright Hills (Design Gate 2026-12-10, board 46).
	"gp_bg": Color("#CFEAF2"), "gp_bg_alt": Color("#B4DE9A"), "gp_terrain": Color("#7A4A2A"),
	"gp_terrain_edge": Color("#4E9E3A"), "gp_terrain_light": Color("#9BD66E"),
	"gp_hazard": Color("#2B2233"), "gp_player": Color("#16121C"), "gp_scarf": Color("#E8483B"),
	"gp_door_glow": Color("#FFC83D"), "gp_pickup": Color("#F2A516"), "gp_pickup_edge": Color("#2B2233"),
	"gp_block": Color("#8E97AB"), "gp_block_edge": Color("#2B2233"),
	"gp_mark": Color("#2B2233", 0.42),   ## Memory marks (cracks, grooves, rails): visual only.
	"ui_bg": Color("#15122A"), "ui_surface": Color("#251F45"), "ui_surface_2": Color("#342C5C"),
	"ui_border": Color("#4A4080"), "ui_text": Color("#FFF6E5"), "ui_text_muted": Color("#B9B0D6"),
	"ui_text_dark": Color("#1B1630"), "state_locked": Color("#6B6488"),
	"gold": Color("#FFC83D"), "gold_dark": Color("#C98A12"), "red": Color("#FF5A4E"), "red_dark": Color("#B8322A"),
	"green": Color("#5DD39E"), "green_dark": Color("#2E9466"), "blue": Color("#4FA3FF"), "blue_dark": Color("#2A66B8"),
	"tech_collision": Color("#00E5FF"), "tech_trigger": Color("#FF3DF5"), "tech_camera": Color("#FFE500"),
	"tech_safe": Color("#39FF14"), "tech_spawn": Color("#4FA3FF"),
}

const BUTTON_RADIUS := 10
## Controls whose default-theme focus outline is replaced by StyleBoxEmpty (no visible focus
## ring anywhere; focus itself still works for keyboard / gamepad / modal stack).
const FOCUS_FREE_TYPES := ["CheckButton", "CheckBox", "HSlider", "VSlider", "OptionButton",
	"LineEdit", "ItemList", "Tree", "TabBar", "ScrollContainer", "MenuButton", "LinkButton"]
const BUTTON_VARIATIONS := ["Button", "PrimaryButton", "SecondaryButton", "DangerButton", "SuccessButton"]
const BUTTON_STATES := ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]
## Touch screens have no hover, but touch-to-mouse emulation leaves the last tapped button
## "hovered" (seen on the Android device). On mobile, hover looks like normal. No static var
## here: a script with static state stays referenced at exit (leak warnings).
static func touch_ui() -> bool:
	return OS.has_feature("mobile")



static func font(role: String, code: String = "en") -> Font:
	var pixel := _catalog_pixel(code)
	var key := role + ("_px" if pixel else "_noto")
	var cache := _cache()
	if cache.has(key):
		return cache[key]
	var t0 := Time.get_ticks_usec()
	var noto: FontFile = load("res://art/fonts/NotoSans.ttf")
	var f: Font
	if pixel:
		match role:
			"display":
				# Pixelify Sans at wght 700 with a flat-topped 5 (its own 5 read as "S": map "15", "PLAY 015";
				# owner 2026-12-18). Same glyphs and metrics otherwise: tools/fonts/make_pixelify_ld.py.
				var px: FontFile = load("res://art/fonts/PixelifySansLD-Bold.ttf")
				px.fallbacks = [noto]
				f = px
			"pixel":
				var sk: FontFile = load("res://art/fonts/Silkscreen-Regular.ttf")
				sk.fallbacks = [noto]
				f = sk
			_:
				f = noto
	else:
		var v2 := FontVariation.new()
		v2.base_font = noto
		var wght := 800 if role == "display" else (700 if role == "pixel" else 400)
		v2.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): wght}
		f = v2
	cache[key] = f
	var pt: Node = (Engine.get_main_loop() as SceneTree).root.get_node_or_null("PerfTrace") if Engine.get_main_loop() else null
	if pt:
		pt.span("font_init", Time.get_ticks_usec() - t0)
	return f


## Font cache lives on the Game autoload (an instance, freed in order at exit). A static var
## kept this script and its fonts alive past engine shutdown ("resources still in use").
static func _cache() -> Dictionary:
	var ml := Engine.get_main_loop() as SceneTree
	if ml and ml.root.has_node("Game"):
		return ml.root.get_node("Game").font_cache
	return {}


static func clear_cache() -> void:
	_cache().clear()


static func _catalog_pixel(code: String) -> bool:
	if Engine.get_main_loop() and Engine.get_main_loop().root.has_node("Locale"):
		return Engine.get_main_loop().root.get_node("Locale").uses_pixel_fonts(code)
	return code == "en"


## touch: 1 = touch theme, 0 = desktop theme, -1 = decide from the platform (touch_ui()).
static func build(code: String, touch: int = -1) -> Theme:
	var is_touch := touch_ui() if touch < 0 else touch == 1
	var t := Theme.new()
	t.default_font = font("body", code)
	t.default_font_size = 15
	# Labels
	t.set_color("font_color", "Label", C.ui_text)
	for v in [["TitleLabel", "display", 26], ["DisplayLabel", "display", 18], ["HeroLabel", "display", 44],
			["PixelLabel", "pixel", 12], ["MutedLabel", "body", 13], ["KeyLabel", "body", 11]]:
		t.set_type_variation(v[0], "Label")
		t.set_font("font", v[0], font(v[1], code))
		t.set_font_size("font_size", v[0], v[2])
	t.set_color("font_color", "MutedLabel", C.ui_text_muted)
	t.set_color("font_color", "KeyLabel", C.ui_text_muted)
	t.set_color("font_color", "PixelLabel", C.ui_text_muted)
	# Panels
	var panel := _box(C.ui_surface, C.ui_border, 3, 18)
	panel.content_margin_left = 22; panel.content_margin_right = 22
	panel.content_margin_top = 18; panel.content_margin_bottom = 18
	t.set_stylebox("panel", "PanelContainer", panel)
	t.set_stylebox("panel", "Panel", panel)
	# Buttons
	_button(t, "Button", C.ui_surface_2, C.ui_text, code, is_touch)
	_button(t, "PrimaryButton", C.gold, C.ui_text_dark, code, is_touch)
	_button(t, "SecondaryButton", C.ui_surface_2, C.ui_text, code, is_touch)
	_button(t, "DangerButton", C.red, Color.WHITE, code, is_touch)
	_button(t, "SuccessButton", C.green, C.ui_text_dark, code, is_touch)
	# Check / slider
	t.set_color("font_color", "CheckButton", C.ui_text)
	t.set_font("font", "CheckButton", font("body", code))
	t.set_font_size("font_size", "CheckButton", 15)
	t.set_stylebox("slider", "HSlider", _box(Color(1, 1, 1, 0.12), Color(0, 0, 0, 0), 0, 4, 6))
	var fill := _box(C.gold, Color(0, 0, 0, 0), 0, 4, 6)
	t.set_stylebox("grabber_area", "HSlider", fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", fill)
	# Scroll
	t.set_stylebox("panel", "ScrollContainer", StyleBoxEmpty.new())
	# No focus ring on any control (design decision, FLAT_UI_GUIDELINES.md).
	for ty in FOCUS_FREE_TYPES:
		t.set_stylebox("focus", ty, StyleBoxEmpty.new())
	return t


static func _box(bg: Color, border: Color, bw: int, radius: int, min_h: int = 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(radius)
	if min_h > 0:
		s.content_margin_top = min_h / 2.0
		s.content_margin_bottom = min_h / 2.0
	return s


## Flat buttons (docs/FLAT_UI_GUIDELINES.md): one filled rounded rect, no bottom base, no shadow,
## no bevel. Every state keeps the same margins, so the label never moves. Pressed = a slightly
## darker fill; focus = StyleBoxEmpty (no visible ring; focus logic unchanged); disabled = muted
## fill and label. Hover only on desktop.
static func _button(t: Theme, type: String, bg: Color, fg: Color, code: String, touch: bool) -> void:
	if type != "Button":
		t.set_type_variation(type, "Button")
	var normal := _box(bg, Color(0, 0, 0, 0), 0, BUTTON_RADIUS)
	normal.content_margin_left = 18; normal.content_margin_right = 18
	normal.content_margin_top = 11; normal.content_margin_bottom = 11
	normal.anti_aliasing = true
	var hover := normal.duplicate() as StyleBoxFlat
	if not touch:
		hover.bg_color = bg.lightened(0.08)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = bg.darkened(0.14)
	var focus := StyleBoxEmpty.new()
	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = bg.lerp(C.ui_surface, 0.65)
	t.set_stylebox("normal", type, normal)
	t.set_stylebox("hover", type, hover)
	t.set_stylebox("pressed", type, pressed)
	t.set_stylebox("hover_pressed", type, pressed)
	t.set_stylebox("focus", type, focus)
	t.set_stylebox("disabled", type, disabled)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		t.set_color(k, type, fg)
	t.set_color("font_disabled_color", type, Color(fg, 0.45))
	t.set_color("icon_disabled_color", type, Color(1, 1, 1, 0.45))
	t.set_font("font", type, font("display", code))
	t.set_font_size("font_size", type, 18)
