class_name CollapseWave
extends TrapBase
## "Collapse Wave" (research §3.6, Chasing Hazard #23 family): a floor strip that drops one tile
## after another in `direction`, so a hesitating player is caught. Tile i drops at
## first_delay + i·interval after the trigger. Pick interval so the wave is slower than run speed
## (tile_width / interval < PlayerTuning.run_speed): beatable by never stopping.

@export var strip_rect := Rect2(96, 288, 480, 96)
@export var tile_width := 48.0
@export var interval := 0.32
@export var first_delay := 0.0
@export_range(-1, 1, 2) var direction := 1
@export var trigger_rect := Rect2()
## A strip that starts `rise_from` below strip_rect and rises into place in `rise_time` when
## `rise_with` emits `rise_signal` (009·2: the platform rises with the tiny form, then the wave
## takes it from the left). 0 = a strip that is always in place.
@export var rise_with: NodePath
@export var rise_signal := &"triggered"
@export var rise_from := 0.0
@export var rise_time := 0.3

var body: StaticBody2D
var _shapes: Array[CollisionShape2D] = []
var _vis: Array[BlockVisual] = []
var dropped := 0


func _build() -> void:
	def_id = &"collapse_wave"
	body = StaticBody2D.new()
	body.name = "Strip"
	body.collision_layer = 1 << 0
	body.collision_mask = 0
	add_child(body)
	for i in tile_count():
		var r := tile_rect(i)
		var cs := CollisionShape2D.new()
		var s := RectangleShape2D.new()
		s.size = r.size
		cs.shape = s
		cs.position = r.position + r.size / 2.0
		body.add_child(cs)
		_shapes.append(cs)
		var v := BlockVisual.new()
		v.rect = r
		add_child(v)
		_vis.append(v)
	if trigger_rect.size != Vector2.ZERO:
		_add_zone(trigger_rect)


func tile_count() -> int:
	return maxi(1, int(round(strip_rect.size.x / tile_width)))


func tile_rect(i: int) -> Rect2:
	return Rect2(strip_rect.position + Vector2(i * tile_width, 0), Vector2(tile_width, strip_rect.size.y))


func _ready() -> void:
	super._ready()
	_connect_rise.call_deferred()


func _connect_rise() -> void:
	var src := get_node_or_null(rise_with) if not rise_with.is_empty() else null
	if src and src.has_signal(rise_signal) and not src.is_connected(rise_signal, _on_rise_source):
		src.connect(rise_signal, _on_rise_source)


func _on_rise_source(_a = null, _b = null) -> void:
	if rise_from == 0.0 or body.position.y == 0.0:
		return
	var t := _tween()
	t.tween_property(body, "position:y", 0.0, maxf(0.01, rise_time))
	for v in _vis:
		t.parallel().tween_property(v, "position:y", 0.0, maxf(0.01, rise_time))


## Rects the route may stand on once the strip has risen (validator).
func after_rects() -> Array[Rect2]:
	if rise_from == 0.0:
		return []
	return [Rect2(strip_rect.position + position, strip_rect.size)]


func _restore() -> void:
	dropped = 0
	if body:
		body.position.y = rise_from
	for i in _shapes.size():
		_shapes[i].set_deferred("disabled", false)
		_vis[i].position = Vector2(0, rise_from)
		_vis[i].modulate.a = 1.0
		_vis[i].visible = true


func _on_trigger(_player: Player) -> void:
	_cue("trap")
	var n := tile_count()
	for k in n:
		var i := k if direction > 0 else n - 1 - k
		_after(first_delay + k * interval, _drop.bind(i))


func _drop(i: int) -> void:
	_shapes[i].set_deferred("disabled", true)
	var t := _tween()
	t.tween_property(_vis[i], "position:y", 140.0, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(_vis[i], "modulate:a", 0.0, 0.3)
	t.tween_callback(func() -> void: _vis[i].visible = false)
	dropped += 1
	if dropped >= tile_count():
		_set_state(State.AFTER)


## Wave speed in pt/s (validators compare it with the player's run speed).
func wave_speed() -> float:
	return tile_width / maxf(interval, 0.001)

func solid_rects() -> Array[Rect2]:
	return [Rect2(strip_rect.position + position, strip_rect.size)]
