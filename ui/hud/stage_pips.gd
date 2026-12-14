class_name StagePips
extends Control
## 5 stage pips: done = green, current = gold, todo = dim (board 27 HUD/Pip components).

var total := 5
var current := 1      ## 1-based current stage.
var done := 0         ## Stages completed this level.
## Sunset Mint HUD (Visual Polish Gate): flat bars sized in play pt × k (canvas units per pt):
## done ink, current yellow (wider), todo ink 20 %.
var sunset := false
var k := 1.0

func _init() -> void:
	custom_minimum_size = Vector2(5 * 26 + 4 * 6, 10)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func setup(t: int, cur: int, d: int) -> void:
	total = t
	current = cur
	done = d
	_size()
	queue_redraw()


func set_sunset(on: bool, scale_k := 1.0) -> void:
	sunset = on
	k = scale_k
	_size()
	queue_redraw()


func _size() -> void:
	if sunset:
		custom_minimum_size = Vector2((total * 24 + 12 + (total - 1) * 8) * k, 9 * k)
	else:
		custom_minimum_size = Vector2(total * 26 + (total - 1) * 6, 10)

func _draw() -> void:
	if sunset:
		var x := 0.0
		for i in total:
			var w := (36.0 if i + 1 == current else 24.0) * k
			var c := SunsetMint.PIP_TODO
			if i + 1 == current:
				c = SunsetMint.ACCENT
			elif i < done:
				c = SunsetMint.INK
			draw_rect(Rect2(x, 0, w, 9.0 * k), c)
			x += w + 8.0 * k
		return
	for i in total:
		var r := Rect2(i * 32, 0, 26, 10)
		var c := Color(1, 1, 1, 0.18)
		if i + 1 == current:
			c = UiTheme.C.gold
		elif i < done:
			c = UiTheme.C.green
		draw_rect(r, c)   # flat: no dark base strip
