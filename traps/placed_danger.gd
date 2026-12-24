extends TrapBase
## Batch 15 (Level 045·2): a danger that takes part in TradingPlaces (traps/trading_places.gd): tall teeth, or a saw that rolls. Position = its middle on
## the ground. Before it comes nothing is to be seen. The rule brings it and moves it; it only knows how it looks, bites and goes.
##   look     TEETH: `count` teeth 24 wide and `height` high, too high to jump; they come out of the ground. SAW: a disc of `radius`, out of the wall on that side,
##            `wall_in` deep in it at first
##   speed    pt/s towards him
##   comes    NEAR: when he is within `near` of the door, `ahead` in front of him · DOOR: at his first trade with the door, `ahead` in front of him again (once all before
##            it in the list are out) · FREE: at a trade with the door too, the first that would leave him the way into it free
##   clear    it comes at least so far from him; if the wall is nearer, he and all things are moved away from it
enum Look { TEETH, SAW }
enum Comes { NEAR, DOOR, FREE }

const POP := 0.08

@export var look := Look.TEETH
@export var comes := Comes.NEAR
@export var speed := 60.0
@export var near := 570.0
@export var ahead := 220.0
@export var clear := 140.0
@export var wall_in := 40.0
@export var count := 2
@export var height := 96.0
@export var radius := 20.0

var out := false
var _home := Vector2.ZERO
var _pop := 0.0
var _art: Art
var _saw: SawDisc
var _bite: Hazard


## The teeth of the game, drawn high: the same four steps, `k` of them out of the ground.
class Art extends Node2D:
	var count := 2
	var height := 96.0
	var k := 0.0

	func paint(ci) -> void:
		var h := height / Spikes.ROWS.size()
		for i in count:
			for r in Spikes.ROWS.size():
				var w: float = Spikes.ROWS[r] * 3.0
				var top := -height * k + r * h
				var low := minf(top + h, 0.0)
				if low > top:
					ci.draw_rect(Rect2((i - count / 2.0) * 24.0 + 12.0 - w / 2.0, top, w, low - top), UiTheme.C.gp_hazard)

	func _draw() -> void:
		paint(self)


func _build() -> void:
	def_id = &"placed_danger"
	_home = position
	if look == Look.SAW:
		_saw = SawDisc.new()
		_saw.name = "Disc"
		_saw.r = radius
		_saw.position = Vector2(0, -radius)
		add_child(_saw)
		return
	_art = Art.new()
	_art.name = "Teeth"
	_art.count = count
	_art.height = height
	add_child(_art)
	_bite = Hazard.new()
	_bite.name = "Bite"
	var rs: Array[Rect2] = []
	var h := height / Spikes.ROWS.size()
	for i in count:
		for r in Spikes.ROWS.size():
			var w: float = Spikes.ROWS[r] * 3.0
			rs.append(Rect2((i - count / 2.0) * 24.0 + 12.0 - w / 2.0, -height + r * h, w, h))
	_bite.rect = rs[0]
	_bite.extra = rs.slice(1)
	_bite.active = false
	add_child(_bite)


func _restore() -> void:
	out = false
	_pop = 0.0
	position = _home
	if _saw:
		_saw.set_live(false)
	else:
		_bite.active = false
		_show(0.0)


func _show(k: float) -> void:
	_art.k = k
	_art.visible = k > 0.0
	_art.queue_redraw()


func come(x: float, p: Player) -> void:
	position = Vector2(x, _home.y)
	out = true
	_pop = POP
	if _saw:
		_saw.set_live(true)
		_pop = 0.0
	fire(p)


func go(dx: float) -> void:
	position.x += dx
	if _saw:
		_saw.art.rotation += dx / radius


func _on_trigger(p: Player) -> void:
	_cue("trap")
	if p:
		p.play_surprise()
	_set_state(State.AFTER)


func _physics_process(delta: float) -> void:
	if _pop <= 0.0:
		return
	_pop = maxf(0.0, _pop - delta)
	_show(1.0 - _pop / POP)
	_bite.active = _pop <= POP * 0.5
