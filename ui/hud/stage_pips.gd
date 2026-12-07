class_name StagePips
extends Control
## 5 stage pips: done = green, current = gold, todo = dim (board 27 HUD/Pip components).

var total := 5
var current := 1      ## 1-based current stage.
var done := 0         ## Stages completed this level.

func _init() -> void:
	custom_minimum_size = Vector2(5 * 26 + 4 * 6, 10)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func setup(t: int, cur: int, d: int) -> void:
	total = t
	current = cur
	done = d
	custom_minimum_size = Vector2(total * 26 + (total - 1) * 6, 10)
	queue_redraw()

func _draw() -> void:
	for i in total:
		var r := Rect2(i * 32, 0, 26, 10)
		var c := Color(1, 1, 1, 0.18)
		if i + 1 == current:
			c = UiTheme.C.gold
		elif i < done:
			c = UiTheme.C.green
		draw_rect(r, c)
		draw_rect(Rect2(r.position + Vector2(0, 7), Vector2(26, 3)), Color(0, 0, 0, 0.25))
