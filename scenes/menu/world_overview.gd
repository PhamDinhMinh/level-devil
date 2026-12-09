class_name WorldOverview
extends Screen
## World Overview (board 10): horizontal carousel of WorldDef cards from WorldRegistry, plus
## exactly one generic "World N+ · Coming soon" card after the last world. Progress comes from
## the save. Thumbnails (art/maps/thumbs, 320 × 144) load on a background thread only for cards
## near the visible area; full-resolution map art is never loaded here.
## Card tap: open the map (completed / current / unlocked); locked → toast with the unlock rule
## (board 10: no navigation); unreleased → "coming soon" toast.

const CARD := Vector2(176, 236)
const GAP := 16.0
const THUMB_DIR := "res://art/maps/thumbs/"

var scroll: ScrollContainer
var row: HBoxContainer
var cards: Array[Control] = []
var dots: HBoxContainer
var total_chip: PanelContainer
var cta: Button
var back_btn: Button
var _header: HBoxContainer
var _thumbs := {}          ## card index → thumbnail path requested


func _ready() -> void:
	_build()
	get_viewport().size_changed.connect(_layout)
	Locale.locale_changed.connect(_on_locale)   # method callable: auto-disconnected when freed
	_layout()
	_center_on_current.call_deferred()
	focus_default.call_deferred()


## Card state for a world, from the save + WorldDef only.
static func world_state(w: WorldDef) -> String:
	var done := SaveService.completed_count(w.first_level, w.last_level())
	if done >= w.level_count:
		return "completed"
	var unlocked := w.first_level == 1 or SaveService.is_completed(w.first_level - 1)
	if not unlocked:
		return "locked"
	if not w.released:
		return "coming_soon"
	if w.contains_level(SaveService.current_level()):
		return "current"
	return "unlocked"


func _exit_tree() -> void:
	_release_thumbs()


## Thumbnails requested but not assigned yet: release their loader requests.
func _release_thumbs() -> void:
	for i in _thumbs:
		Assets.release(_thumbs[i])


## Live language switch: rebuild in place (no navigation, scroll position re-centred).
func _on_locale(_code: String) -> void:
	_release_thumbs()
	for c in get_children():
		remove_child(c)
		c.queue_free()
	cards.clear()
	_thumbs.clear()
	_build()
	_layout()
	_center_on_current.call_deferred()
	focus_default.call_deferred()


static func can_open(state: String) -> bool:
	return state in ["completed", "current", "unlocked"]


func _build() -> void:
	var bg := ColorRect.new()
	bg.color = UiTheme.C.ui_bg
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	_header = Kit.hbox(12)
	back_btn = Kit.icon_only("back", on_back)
	_header.add_child(back_btn)
	var t := Kit.label(tr("worlds.title"), "TitleLabel")
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_header.add_child(t)
	add_child(_header)
	var done := SaveService.completed_count(1, WorldRegistry.total_levels())
	total_chip = Kit.chip("%d / %d" % [done, WorldRegistry.total_levels()], UiTheme.C.gold)
	add_child(total_chip)
	scroll = ScrollContainer.new()
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.follow_focus = true
	add_child(scroll)
	row = Kit.hbox(int(GAP))
	scroll.add_child(row)
	var i := 0
	for w in WorldRegistry.worlds:
		var c := _card(w, i)
		row.add_child(c)
		cards.append(c)
		i += 1
	var extra := _coming_soon_card(WorldRegistry.worlds.size() + 1)
	row.add_child(extra)
	cards.append(extra)
	dots = Kit.hbox(6)
	add_child(dots)
	for k in cards.size():
		var d := ColorRect.new()
		d.custom_minimum_size = Vector2(8, 8)
		dots.add_child(d)
	scroll.get_h_scroll_bar().value_changed.connect(func(_v: float) -> void: _on_scrolled())
	var cur_w := WorldRegistry.world_of_level(SaveService.current_level())
	cta = Kit.icon_button(tr("worlds.continue") % SaveService.current_level(), "play", "PrimaryButton",
		func() -> void: Nav.open_map(cur_w.order if cur_w else 1, SaveService.current_level()))
	add_child(cta)


func _card(w: WorldDef, index: int) -> Button:
	var state := world_state(w)
	var b := Kit.button("", "SecondaryButton", func() -> void: _on_card(w))
	b.name = "Card_%02d" % w.order
	b.set_meta("world", w.order)
	b.set_meta("state", state)
	b.custom_minimum_size = CARD
	var border: Color = {"completed": UiTheme.C.green, "current": UiTheme.C.gold}.get(state, UiTheme.C.ui_border)
	for st in ["normal", "hover", "pressed", "hover_pressed"]:
		var sb := (b.get_theme_stylebox(st, "SecondaryButton") as StyleBoxFlat).duplicate() as StyleBoxFlat
		sb.bg_color = UiTheme.C.ui_surface if st == "normal" else sb.bg_color
		sb.border_color = border
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(14)
		b.add_theme_stylebox_override(st, sb)
	var v := Kit.vbox(4)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 8; v.offset_top = 8; v.offset_right = -8; v.offset_bottom = -10
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var art := TextureRect.new()
	art.name = "Art"
	art.custom_minimum_size = Vector2(CARD.x - 16, 100)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if state in ["locked", "coming_soon"]:
		art.modulate = Color(0.45, 0.42, 0.55)
	v.add_child(art)
	_thumbs[index] = THUMB_DIR + "w%02d_thumb.jpg" % w.order
	if state in ["locked", "coming_soon"]:
		var ic := PixelIcon.new("lock" if state == "locked" else "hourglass", UiTheme.C.ui_text)
		ic.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		ic.custom_minimum_size = Vector2(28, 28)
		ic.size = ic.custom_minimum_size
		ic.position = art.custom_minimum_size / 2.0 - ic.size / 2.0
		art.add_child(ic)
	if state == "completed":
		var chk := PixelIcon.new("check", UiTheme.C.ui_text_dark)
		chk.custom_minimum_size = Vector2(22, 22)
		chk.size = chk.custom_minimum_size
		chk.position = Vector2(art.custom_minimum_size.x - 26, 4)
		var dot := ColorRect.new()
		dot.color = UiTheme.C.green
		dot.size = Vector2(22, 22)
		dot.position = chk.position
		art.add_child(dot)
		art.add_child(chk)
	var no := Kit.label(tr("world.number") % w.order, "PixelLabel")
	no.add_theme_font_size_override("font_size", 10)
	v.add_child(no)
	var nm := Kit.label(tr(w.name_key), "DisplayLabel")
	nm.add_theme_font_size_override("font_size", 16)
	nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	nm.custom_minimum_size.x = CARD.x - 16
	v.add_child(nm)
	var done := SaveService.completed_count(w.first_level, w.last_level())
	if state in ["locked"]:
		v.add_child(_small(tr("worlds.unlock_hint") % (w.order - 1)))
	elif state == "coming_soon":
		v.add_child(_small(tr("worlds.coming_soon")))
	else:
		v.add_child(Kit.bar(float(done) / w.level_count, CARD.x - 16,
			UiTheme.C.green if state == "completed" else UiTheme.C.gold))
		v.add_child(_small(tr("worlds.levels_done") % [done, w.level_count]))
	return b


func _small(text: String) -> Label:
	var l := Kit.label(text, "KeyLabel")
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = CARD.x - 16
	return l


func _coming_soon_card(n: int) -> Button:
	var b := Kit.button("", "SecondaryButton", func() -> void: toast(tr("worlds.future")))
	b.name = "Card_ComingSoon"
	b.set_meta("state", "future")
	b.custom_minimum_size = CARD
	var v := Kit.vbox(8)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var ic := PixelIcon.new("hourglass", UiTheme.C.ui_text_muted)
	ic.custom_minimum_size = Vector2(32, 32)
	ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(ic)
	v.add_child(Kit.label(tr("worlds.number_plus") % n, "PixelLabel", HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(Kit.label(tr("worlds.coming_soon"), "DisplayLabel", HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(Kit.label(tr("worlds.future_short"), "KeyLabel", HORIZONTAL_ALIGNMENT_CENTER))
	return b


func _on_card(w: WorldDef) -> void:
	var state := world_state(w)
	if can_open(state):
		Nav.open_map(w.order, 0)
	elif state == "locked":
		toast(tr("worlds.unlock_hint") % (w.order - 1))
	else:
		toast(tr("worlds.world_coming_soon") % w.order)


func _layout() -> void:
	var r := safe_rect()
	_header.position = r.position + Vector2(0, 6)
	_header.size = Vector2(r.size.x * 0.6, 44)
	total_chip.reset_size()
	total_chip.position = Vector2(r.end.x - total_chip.size.x, r.position.y + 14)
	scroll.position = Vector2(r.position.x, r.position.y + 62)
	scroll.size = Vector2(r.size.x, CARD.y + 6)
	cta.reset_size()
	cta.position = Vector2(r.end.x - cta.size.x, r.end.y - cta.size.y)
	dots.reset_size()
	dots.position = Vector2(r.position.x + 6, cta.position.y + cta.size.y / 2.0 - 4)
	_on_scrolled()


func _center_on_current() -> void:
	var idx := 0
	for i in cards.size():
		if cards[i].get_meta("state", "") == "current":
			idx = i
	scroll.scroll_horizontal = int(maxf(0.0, idx * (CARD.x + GAP) - (scroll.size.x - CARD.x) / 2.0))
	_on_scrolled()


## Lazy thumbnails: request only cards within one card of the visible window.
func _on_scrolled() -> void:
	var x := float(scroll.scroll_horizontal)
	var first := int(floor(x / (CARD.x + GAP))) - 1
	var last := int(ceil((x + scroll.size.x) / (CARD.x + GAP))) + 1
	for i in range(maxi(first, 0), mini(last, cards.size())):
		if _thumbs.has(i):
			var art := cards[i].find_child("Art", true, false) as TextureRect
			if art and art.texture == null and not art.has_meta("loading"):
				art.set_meta("loading", true)
				Assets.warm(_thumbs[i], "Texture2D")
				_assign_when_loaded(art, _thumbs[i])
	var page := clampi(int(round(x / (CARD.x + GAP))), 0, cards.size() - 1)
	for k in dots.get_child_count():
		(dots.get_child(k) as ColorRect).color = UiTheme.C.gold if k == page else UiTheme.C.ui_surface_2


func _assign_when_loaded(art: TextureRect, path: String) -> void:
	while Assets.is_pending(path):
		await get_tree().process_frame
		if not is_instance_valid(art):
			return
	if is_instance_valid(art):
		art.texture = Assets.fetch(path) as Texture2D


func thumbnails_loaded() -> int:
	var n := 0
	for c in cards:
		var art := c.find_child("Art", true, false) as TextureRect
		if art and art.texture:
			n += 1
	return n


func focus_default() -> void:
	if top_modal() != null:
		return
	for c in cards:
		if c.get_meta("state", "") == "current":
			(c as Button).grab_focus()
			return
	cta.grab_focus()


func on_back() -> void:
	Nav.goto(&"main_menu")
