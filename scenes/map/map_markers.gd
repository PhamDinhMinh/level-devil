class_name MapMarkers
extends Node2D
## Start flag, chests and world gate of one map (board 21 components Chest/*, Gate/*, Start Flag).
## Visual states only — chests have no reward and cannot be claimed yet (rewards/economy are out
## of scope; see ADVENTURE_MAP_RUNTIME.md "Chests"), the gate has no boss gameplay behind it.
## Map props may keep a soft drop shadow (allowed for map artwork, not for UI).

const OUTLINE := Color("#1B1630")
const SHADOW := Color(0, 0, 0, 0.27)
const CHEST := 44.0

var world := 1
var start_flag := Vector2.ZERO
var chests := {}          ## level -> Vector2 (centre)
var chest_states := {}    ## level -> "locked" | "claimable" | "opened"
var gate := Vector2.ZERO
var gate_state := "locked"   ## "locked" | "open" | "coming_soon" | "none"
var gate_label := ""


func setup(w: Dictionary) -> MapMarkers:
	world = w.world
	start_flag = w.start_flag
	chests = w.chests
	gate = w.gate
	name = "Markers"
	refresh()
	return self


func refresh() -> void:
	for lv in chests:
		chest_states[lv] = chest_state(lv)
	gate_state = gate_state_for(world)
	gate_label = TranslationServer.translate("world.number") % (world + 1) if world < WorldRegistry.world_count() else ""
	queue_redraw()


static func chest_state(lv: int) -> String:
	if SaveService.is_chest_claimed(lv):
		return "opened"
	if SaveService.is_completed(lv):
		return "claimable"
	return "locked"


## Gate to the next world: open once the next world is unlocked and released; Coming Soon when
## unlocked but not released; locked otherwise; "none" after the last world.
static func gate_state_for(w: int) -> String:
	var next := WorldRegistry.world_by_order(w + 1)
	if next == null:
		return "none"
	var unlocked := SaveService.is_unlocked(next.first_level)
	if not unlocked:
		return "locked"
	return "open" if next.released else "coming_soon"


func chest_at(p: Vector2) -> int:
	for lv in chests:
		if p.distance_to(chests[lv]) <= CHEST / 2.0 + 4.0:
			return lv
	return 0


func gate_hit(p: Vector2) -> bool:
	return gate_state != "none" and gate != Vector2.ZERO and gate_rect().grow(4.0).has_point(p)


func gate_rect() -> Rect2:
	return Rect2(gate - Vector2(28, 36), Vector2(56, 72))


func chest_rect(lv: int) -> Rect2:
	return Rect2(chests[lv] - Vector2(CHEST, CHEST) / 2.0, Vector2(CHEST, CHEST))


func _draw() -> void:
	_draw_flag()
	for lv in chests:
		_draw_chest(chests[lv], chest_states.get(lv, "locked"))
	if gate_state != "none" and gate != Vector2.ZERO:
		_draw_gate()


func _draw_flag() -> void:
	var c := start_flag
	draw_circle(c + Vector2(0, 3), 20, SHADOW)
	draw_circle(c, 20, UiTheme.C.green)
	draw_arc(c, 18.5, 0, TAU, 32, OUTLINE, 3.0, true)
	draw_rect(Rect2(c + Vector2(-6, -10), Vector2(2.5, 20)), OUTLINE)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-4, -10), c + Vector2(9, -5), c + Vector2(-4, 0)]), UiTheme.C.ui_text)


func _draw_chest(c: Vector2, st: String) -> void:
	var r := Rect2(c - Vector2(CHEST, CHEST) / 2.0, Vector2(CHEST, CHEST))
	var body: Color = {"locked": Color("#4A4566"), "claimable": UiTheme.C.gold, "opened": Color("#6B4A2A")}[st]
	draw_rect(Rect2(r.position + Vector2(0, 4), r.size), SHADOW)
	var lid := Rect2(r.position + Vector2(4, 6), Vector2(CHEST - 8, 12))
	var box := Rect2(r.position + Vector2(4, 18), Vector2(CHEST - 8, 20))
	if st == "opened":
		lid.position.y -= 6
	draw_rect(box, body)
	draw_rect(box, OUTLINE, false, 3.0)
	draw_rect(lid, body.lightened(0.12))
	draw_rect(lid, OUTLINE, false, 3.0)
	if st == "opened":
		draw_rect(Rect2(box.position + Vector2(3, 0), Vector2(box.size.x - 6, 5)), OUTLINE)
	else:
		draw_rect(Rect2(c + Vector2(-4, -2), Vector2(8, 8)), OUTLINE if st == "locked" else Color("#7A4A12"))
	if st == "claimable":
		var b := r.position + Vector2(CHEST - 4, 4)
		draw_circle(b, 8, UiTheme.C.red)
		draw_arc(b, 7.5, 0, TAU, 16, OUTLINE, 2.0, true)
		draw_rect(Rect2(b + Vector2(-1.25, -5), Vector2(2.5, 6)), Color.WHITE)
		draw_rect(Rect2(b + Vector2(-1.25, 2.5), Vector2(2.5, 2.5)), Color.WHITE)


func _draw_gate() -> void:
	var r := Rect2(gate - Vector2(28, 32), Vector2(56, 64))
	var stroke: Color = UiTheme.C.gold if gate_state == "open" else (Color("#8A82A8") if gate_state == "coming_soon" else UiTheme.C.gold_dark)
	draw_rect(Rect2(r.position + Vector2(0, 4), r.size), SHADOW)
	var arch := PackedVector2Array()
	arch.append(r.position + Vector2(0, r.size.y))
	for i in range(0, 17):
		var a := PI + PI * i / 16.0
		arch.append(Vector2(gate.x, r.position.y + 28) + Vector2(cos(a), sin(a)) * 28)
	arch.append(r.end)
	draw_colored_polygon(arch, Color("#2B2233"))
	arch.append(arch[0])
	draw_polyline(arch, stroke, 3.0, true)
	var door := Rect2(gate - Vector2(18, 10), Vector2(36, 42))
	var door_col := UiTheme.C.gold if gate_state == "open" else Color("#15122A")
	draw_rect(door, door_col)
	var ic := gate + Vector2(0, 11)
	match gate_state:
		"locked":
			draw_arc(ic + Vector2(0, -3), 5, PI, TAU, 10, UiTheme.C.gold, 2.5)
			draw_rect(Rect2(ic + Vector2(-7, -3), Vector2(14, 10)), UiTheme.C.gold)
		"open":
			draw_colored_polygon(PackedVector2Array([ic + Vector2(-7, -6), ic + Vector2(7, 0), ic + Vector2(-7, 6)]), OUTLINE)
		"coming_soon":
			draw_colored_polygon(PackedVector2Array([ic + Vector2(-6, -8), ic + Vector2(6, -8), ic]), Color("#B9B0D6"))
			draw_colored_polygon(PackedVector2Array([ic, ic + Vector2(6, 8), ic + Vector2(-6, 8)]), Color("#B9B0D6"))
	if gate_label != "":
		var font := UiTheme.font("pixel", Locale.current)
		var sz := 10
		var w := font.get_string_size(gate_label, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
		var lp := Rect2(Vector2(gate.x - w / 2.0 - 6, r.end.y + 4), Vector2(w + 12, 16))
		draw_rect(lp, Color(OUTLINE, 0.85))
		draw_string(font, Vector2(lp.position.x + 6, lp.position.y + 12), gate_label, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, UiTheme.C.gold)
