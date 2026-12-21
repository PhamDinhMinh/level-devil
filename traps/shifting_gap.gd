class_name ShiftingGap
extends TrapBase
## "Shifting Pit" (research §3.3, variant of #05/#06): a floor strip with an honest, visible gap.
## When triggered the gap slides to gap_to over move_time; the old gap becomes floor. The end
## position is fixed, never tracking the player. Collision follows the visuals every frame.
## Batch 05 (reference L25 S3, docs/research/batch05_l25_measured.md R25-3-1): follow = true is the one exception, a pit
## that is always exactly under Nib: from the first frame of a life its middle is his x, without lag or limit (only the
## strip's ends hold it). It is the floor of that room, not a chase: no trigger, no motion of its own.

@export var strip_rect := Rect2(240, 288, 480, 96)   ## Whole strip incl. the gap (world rect).
@export var gap_width := 48.0
@export var gap_from := 504.0       ## World x of the gap's left edge in BEFORE.
@export var gap_to := 408.0         ## World x of the gap's left edge in AFTER.
@export var move_time := 0.2
@export var trigger_rect := Rect2()
@export var follow := false

var body: StaticBody2D
var _left: CollisionShape2D
var _right: CollisionShape2D
var _vis_l: BlockVisual
var _vis_r: BlockVisual
var gap_x := 0.0


func _build() -> void:
	def_id = &"shifting_gap"
	body = StaticBody2D.new()
	body.name = "Strip"
	body.collision_layer = 1 << 0
	body.collision_mask = 0
	add_child(body)
	_left = _shape()
	_right = _shape()
	_vis_l = BlockVisual.new()
	_vis_r = BlockVisual.new()
	add_child(_vis_l)
	add_child(_vis_r)
	if trigger_rect.size != Vector2.ZERO:
		_add_zone(trigger_rect)


func _shape() -> CollisionShape2D:
	var cs := CollisionShape2D.new()
	cs.shape = RectangleShape2D.new()
	body.add_child(cs)
	return cs


func _restore() -> void:
	_set_gap(gap_from)


func _physics_process(_d: float) -> void:
	if not follow or not enabled:
		return
	var p := stage_player()
	if p and p.is_active():
		var x := p.global_position.x - global_position.x - gap_width / 2.0
		if not is_equal_approx(clampf(x, strip_rect.position.x, strip_rect.end.x - gap_width), gap_x):
			_set_gap(x)


func _set_gap(x: float) -> void:
	gap_x = clampf(x, strip_rect.position.x, strip_rect.end.x - gap_width)
	var l := Rect2(strip_rect.position, Vector2(gap_x - strip_rect.position.x, strip_rect.size.y))
	var r := Rect2(Vector2(gap_x + gap_width, strip_rect.position.y), Vector2(strip_rect.end.x - gap_x - gap_width, strip_rect.size.y))
	_fit(_left, _vis_l, l)
	_fit(_right, _vis_r, r)


func _fit(cs: CollisionShape2D, vis: BlockVisual, r: Rect2) -> void:
	var empty := r.size.x < 0.5
	cs.disabled = empty
	(cs.shape as RectangleShape2D).size = Vector2(maxf(r.size.x, 0.5), r.size.y)
	cs.position = r.position + r.size / 2.0
	vis.visible = not empty
	vis.rect = r
	vis.queue_redraw()


func _on_trigger(_player: Player) -> void:
	_cue("trap")
	var t := _tween()
	t.tween_method(_set_gap, gap_from, gap_to, move_time)
	t.tween_callback(func() -> void: _set_state(State.AFTER))


## Memory: the rail the gap scratched while it slid, drawn on the floor it crossed.
func memory_shapes() -> Array[Dictionary]:
	var y := strip_rect.position.y + 4.0
	var a := minf(gap_from, gap_to)
	var b := maxf(gap_from, gap_to)
	if gap_to > gap_from:          # moved right: the scratched floor starts after the old gap
		a += gap_width
		b += gap_width
	return [{"groove": [Vector2(a, y), Vector2(b, y)]}]


func gap_rect() -> Rect2:
	return Rect2(gap_x, strip_rect.position.y, gap_width, strip_rect.size.y)


func _draw() -> void:
	super()
	if Game.debug_overlay:
		draw_rect(Rect2(gap_to, strip_rect.position.y, gap_width, 8), UiTheme.C.gold, false, 1.0)

func solid_rects() -> Array[Rect2]:
	var l := Rect2(strip_rect.position, Vector2(gap_from - strip_rect.position.x, strip_rect.size.y))
	var r := Rect2(Vector2(gap_from + gap_width, strip_rect.position.y), Vector2(strip_rect.end.x - gap_from - gap_width, strip_rect.size.y))
	var out: Array[Rect2] = []
	for x in [l, r]:
		if x.size.x > 0.5:
			out.append(Rect2(x.position + position, x.size))
	return out
