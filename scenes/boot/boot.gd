extends Node
## Splash (board 28 "Splash screen"): the first scene. Services are autoloads and are already
## initialised when this runs; the splash only stays up while the Main Menu scene (and the
## current world's map art it uses as background) finish loading on a background thread.
## No fixed delay, no ads. Leaves as soon as the menu is ready and one splash frame was shown.
##
## Debug builds: `--launcher` opens the debug launcher instead (QA entry point). Release builds
## always open the Main Menu.

const MENU := &"main_menu"

var _shown_frames := 0
var _requested := false
var _bg_path := ""


func _init() -> void:
	PerfTrace.mark("boot_scene_init")


func _ready() -> void:
	PerfTrace.mark("boot_scene_ready")
	DisplayServer.window_set_title(Game.app_name())
	_build()
	Assets.warm(Nav.path_of(MENU), "PackedScene")
	var w := WorldRegistry.world_of_level(SaveService.current_level())
	if w and ResourceLoader.exists(w.background):
		_bg_path = w.background
		Assets.warm(_bg_path, "Texture2D")


func _build() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var bg := ColorRect.new()
	bg.color = UiTheme.C.ui_bg
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(center)
	var v := Kit.vbox(14)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(v)
	var nib := NibMascot.new()
	nib.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	nib.animate = false
	v.add_child(nib)
	var title := Kit.label(Game.app_name(), "HeroLabel", HORIZONTAL_ALIGNMENT_CENTER)
	title.add_theme_color_override("font_color", UiTheme.C.gold)
	v.add_child(title)
	var pips := HBoxContainer.new()
	pips.alignment = BoxContainer.ALIGNMENT_CENTER
	pips.add_theme_constant_override("separation", 6)
	for i in 5:
		var p := ColorRect.new()
		p.custom_minimum_size = Vector2(9, 9)
		p.color = UiTheme.C.gold if i < 3 else UiTheme.C.ui_surface_2
		pips.add_child(p)
	v.add_child(pips)


func _ready_to_leave() -> bool:
	return not Assets.is_pending(Nav.path_of(MENU)) and not Assets.is_pending(_bg_path)


func _process(_delta: float) -> void:
	_shown_frames += 1
	if _requested or _shown_frames < 2 or not _ready_to_leave():
		return
	_requested = true
	if Game.debug_features() and "--launcher" in OS.get_cmdline_user_args():
		Nav.goto(&"launcher")
	else:
		Nav.goto(MENU)
