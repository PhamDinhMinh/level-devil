class_name Pickup
extends TrapBase
## Pickup (batch 1 engine foundation). One small object whose MEANING is data, so a level can
## teach "the same object, different rule" (docs/BATCH_01_RESEARCH_REPORT.md, Level 004).
##   kind COLLECT  touching it collects it (hidden, `collected` emitted). No currency yet:
##                 Stage.pickups_collected() counts them for the HUD / validators.
##   kind HAZARD   touching it kills (a Hazard area). `hazard_look` changes its colour so the
##                 rule change is visible (our fairness upgrade over the reference).
##   on fire (trigger_rect or chains) — `on_fire`:
##     VANISH          disappears
##     BECOME_HAZARD   switches to HAZARD (look changes at once)
##     BECOME_COLLECT  switches to COLLECT
##     DRIFT           starts moving at drift_velocity, wrapping inside wrap_rect (if set)
##     MOVE            slides by move_offset in move_time
##   keep_collected  collected pickups stay gone after a death (default: they come back).
##   fire_on_collect collecting it fires the trap, so chains (fire_with) follow (a switch ember).
##   drift_hazard    DRIFT also turns it into a HAZARD (one chain: "they bite and move").
##   cure_with       when that trap fires: back to COLLECT and still, where it is (a cure ember).

enum Kind { COLLECT, HAZARD }
enum OnFire { NONE, VANISH, BECOME_HAZARD, BECOME_COLLECT, DRIFT, MOVE }

signal collected(pickup: Pickup)

@export var pos := Vector2(384, 264)          ## Centre (stage coords).
@export var radius := 7.0
@export var kind: Kind = Kind.COLLECT
@export var trigger_rect := Rect2()
@export var on_fire: OnFire = OnFire.NONE
@export var drift_velocity := Vector2(40, 0)
@export var wrap_rect := Rect2()
@export var move_offset := Vector2(0, -24)
@export var move_time := 0.25
@export var keep_collected := false
@export var fire_on_collect := false
@export var drift_hazard := false
@export var cure_with: NodePath
@export var color := Color("#F2A516")   ## gp-pickup (Bright Hills ember).
@export var hazard_color := Color("#FF5A4E")
## R3 (004·5): a hazard ember keeps the collect look (no colour change, no cross); the danger is
## learned, not shown.
@export var disguise := false

var current_kind: Kind = Kind.COLLECT
var is_collected := false
var collect_count := 0
var hazard: Hazard
var _dot: Node2D
var _drifting := false
var _gone := false


func _build() -> void:
	def_id = &"pickup"
	_dot = Node2D.new()
	_dot.name = "Dot"
	_dot.z_index = 1
	_dot.draw.connect(_draw_dot)
	add_child(_dot)
	hazard = Hazard.new()
	hazard.rect = Rect2(-radius + 1.0, -radius + 1.0, radius * 2.0 - 2.0, radius * 2.0 - 2.0)
	_dot.add_child(hazard)
	if trigger_rect.size != Vector2.ZERO:
		_add_zone(trigger_rect)
	_connect_cure.call_deferred()


## Connected once (never in _restore), like the fire_with chain.
func _connect_cure() -> void:
	var src := get_node_or_null(cure_with) as TrapBase if not cure_with.is_empty() else null
	if src and not src.triggered.is_connected(_on_cure):
		src.triggered.connect(_on_cure)


func _on_cure(_t: TrapBase) -> void:
	if state == State.BEFORE:
		return            # never set off: already gold and still
	_drifting = false
	current_kind = Kind.COLLECT
	_sync_look()
	_set_state(State.AFTER)


func _restore() -> void:
	_drifting = false
	_dot.position = pos
	current_kind = kind
	var stays_gone := keep_collected and is_collected
	if not stays_gone:
		is_collected = false
	_gone = stays_gone
	_sync_look()


func _sync_look() -> void:
	_dot.visible = not _gone
	hazard.active = current_kind == Kind.HAZARD and not _gone
	_dot.queue_redraw()


## The ember look, shared with HiddenPlatform.dot_look (they must not be told apart).
static func paint_ember(ci: CanvasItem, at: Vector2, r: float, c: Color) -> void:
	ci.draw_circle(at, r, c)
	# Ink edge: the ember alone is only 1.6 : 1 on the sky (board 46).
	ci.draw_arc(at, r - 1.0, 0.0, TAU, 20, UiTheme.C.gp_pickup_edge, 2.0)


func _draw_dot() -> void:
	var shown_hazard := current_kind == Kind.HAZARD and not disguise
	var c := hazard_color if shown_hazard else color
	paint_ember(_dot, Vector2.ZERO, radius, c)
	if shown_hazard:
		# Flat "danger" mark: a dark cross, readable at a glance and without colour.
		var k := radius * 0.5
		_dot.draw_line(Vector2(-k, -k), Vector2(k, k), UiTheme.C.gp_hazard, 2.0)
		_dot.draw_line(Vector2(-k, k), Vector2(k, -k), UiTheme.C.gp_hazard, 2.0)


func _physics_process(delta: float) -> void:
	if _drifting:
		_dot.position += drift_velocity * delta
		if wrap_rect.size != Vector2.ZERO:
			var q := _dot.position - wrap_rect.position
			_dot.position = wrap_rect.position + Vector2(fposmod(q.x, wrap_rect.size.x), fposmod(q.y, wrap_rect.size.y))
	if _gone or current_kind != Kind.COLLECT:
		return
	var p := stage_player()
	if p and p.is_active() and _touches(p):
		_gone = true
		is_collected = true
		collect_count += 1
		_sync_look()
		Audio.play("ui_tap")
		collected.emit(self)
		if fire_on_collect and state == State.BEFORE:
			fire(p)


func _touches(p: Player) -> bool:
	var c := global_position + _dot.position
	var f := p.feet_rect()
	var nx := clampf(c.x, f.position.x, f.end.x)
	var ny := clampf(c.y, f.position.y, f.end.y)
	return Vector2(nx, ny).distance_to(c) <= radius


func current_pos() -> Vector2:
	return global_position + _dot.position


func _on_trigger(_player: Player) -> void:
	match on_fire:
		OnFire.VANISH:
			_gone = true
			_sync_look()
			_set_state(State.AFTER)
		OnFire.BECOME_HAZARD:
			current_kind = Kind.HAZARD
			_sync_look()
			_set_state(State.AFTER)
		OnFire.BECOME_COLLECT:
			current_kind = Kind.COLLECT
			_sync_look()
			_set_state(State.AFTER)
		OnFire.DRIFT:
			_drifting = true          # stays TRIGGERED while drifting
			if drift_hazard:
				current_kind = Kind.HAZARD
				_sync_look()
		OnFire.MOVE:
			var t := _tween()
			t.tween_property(_dot, "position", pos + move_offset, maxf(0.01, move_time))
			t.tween_callback(func() -> void: _set_state(State.AFTER))
		_:
			_set_state(State.AFTER)
