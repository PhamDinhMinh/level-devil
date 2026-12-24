extends TrapBase
## Batch 16 (Level 046 stage 4; reference L46 S4, R46-4-7, -8): the side of a tower with rungs on it that wants him off. It pushes, it never kills.
##   below   once he has landed on one of its rungs the wall comes out behind him, one space between two rungs after the other from that rung upwards:
##           each in three pushes to `out`, the first `first` s after he has come, then one every `pace` s
##   above   whenever he lands on every `every`-th rung (the one he came on counts as 1) a piece of the wall `tall` spaces high shoots out just above the
##           rung he stands on, `far` wide, stands `hold` s and goes back. On the rung he is safe under it; in the air in front of it he is pushed off.
##           While it is out the wall below him waits
## Everything goes back as soon as he has been away from this side for `away` s, and the count begins again: ready as often as he likes to come.
##   face_x, side   the wall and the way it pushes (−1 = to the left)
##   lowest, number   y of the lowest rung and how many there are, `cell` apart
##   ceiling        nothing comes out above this y
## Fires every time the piece above him comes out (`triggered`).

const PUSH_TIME := 0.06
const CLEAR := 5.0               ## Off the rungs he comes clear of the wall by this much, or he would slide down it "standing" (MovingBlock.push_gap).

@export var face_x := 480.0
@export_range(-1, 1, 2) var side := -1
@export var lowest := 0.0
@export var number := 9
@export var cell := 48.0
@export var ceiling := -INF
@export var out := 48.0
@export var first := 0.8
@export var pace := 0.5
@export var every := 4
@export var tall := 4
@export var far := 96.0
@export var delay := 0.1
@export var out_time := 0.2
@export var hold := 1.2
@export var back_time := 0.25
@export var away := 0.6

var rungs: Array[float] = []
var base := -1                  ## The rung he came on (−1 = he is not here).
var best := -1                  ## The highest rung he has stood on since.
var shoves := 0
var _clock := 0.0               ## Of the wall below him.
var _gone := 0.0
var _shove := -1.0              ## Seconds since he landed on that rung (−1 = none).
var _shove_y := 0.0
var _boxes: Array[Box] = []     ## One for each space; the last one is the piece above him.


## A piece of the wall that stands `wide` out of it.
class Box extends StaticBody2D:
	var shape := CollisionShape2D.new()
	var vis := BlockVisual.new()
	var wide := -1.0

	func _init() -> void:
		collision_layer = 1 << 0
		collision_mask = 0
		shape.shape = RectangleShape2D.new()
		add_child(shape)
		vis.bleed_bottom = 0.0
		vis.bleed_moving = false
		add_child(vis)

	func stand(r: Rect2) -> void:
		if is_equal_approx(wide, r.size.x) and vis.rect.position.y == r.position.y:
			return
		wide = r.size.x
		visible = wide > 0.5
		shape.disabled = not visible
		(shape.shape as RectangleShape2D).size = Vector2(maxf(1.0, wide), maxf(1.0, r.size.y))
		shape.position = r.get_center()
		vis.rect = r
		vis.queue_redraw()


func _build() -> void:
	def_id = &"tower_side"
	for i in number:
		rungs.append(lowest - cell * i)
	for i in number + 1:
		var b := Box.new()
		add_child(b)
		b.vis.z_index = 0        # out of the tower, behind its own edge
		_boxes.append(b)


func _restore() -> void:
	base = -1
	best = -1
	shoves = 0
	_clock = 0.0
	_gone = 0.0
	_shove = -1.0
	for i in _boxes.size():
		_boxes[i].stand(_rect(i, 0.0))


func _rect(i: int, w: float) -> Rect2:
	var y := _shove_y if i == number else rungs[i]
	var h := minf(cell * (tall if i == number else 1), y - ceiling)
	return Rect2(face_x - w if side < 0 else face_x, y - h, w, h)


func shove_out() -> float:
	return _boxes[number].wide


## The rung he stands on (−1 = none).
func rung_of(p: Player) -> int:
	if not p.is_on_floor():
		return -1
	var at := to_local(p.global_position)
	if (at.x - face_x) * side < 0.0 or absf(at.x - face_x) > cell + 12.0:
		return -1
	for i in number:
		if absf(at.y - rungs[i]) <= 2.0:
			return i
	return -1


func _near(p: Player) -> bool:
	var at := to_local(p.global_position)
	return (at.x - face_x) * side > -12.0 and absf(at.x - face_x) <= cell + 24.0 and at.y <= rungs[0] + 20.0 and at.y >= rungs[-1] - 80.0


func _physics_process(delta: float) -> void:
	var p := stage_player()
	if p == null or not p.is_active() or not enabled:
		return
	_gone = 0.0 if _near(p) else _gone + delta
	if _gone > away:
		if base >= 0:
			base = -1
			best = -1
			_clock = 0.0
	var on := rung_of(p)
	if on >= 0 and base < 0:
		base = on
		best = on - 1
	if on > best and base >= 0:
		if _shove < 0.0 and _nth(on) / every > _nth(best) / every:
			_shove = 0.0
			_shove_y = rungs[on] - cell
			shoves += 1
		best = on
	_run_shove(p, delta)
	if base >= 0 and _shove < 0.0:
		_clock += delta
	for i in number:
		var want := 0.0
		if base >= 0 and i >= base:
			var t := _clock - first - (i - base) * pace
			for k in 3:
				want += out / 3.0 * clampf((t - k * pace / 3.0) / PUSH_TIME, 0.0, 1.0)
		else:
			want = maxf(0.0, _boxes[i].wide - out / back_time * delta)
		_stand(i, want, p)


func _nth(i: int) -> int:
	return i - base + 1


func _run_shove(p: Player, delta: float) -> void:
	if _shove < 0.0:
		return
	var was := _shove
	_shove += delta
	if was < delay and _shove >= delay:
		_cue("trap")
		fire(p)
	var t := _shove - delay
	var w := clampf(t / out_time, 0.0, 1.0)
	if t > out_time + hold:
		w = clampf(1.0 - (t - out_time - hold) / back_time, 0.0, 1.0)
		if w <= 0.0:
			_shove = -1.0
	_stand(number, w * far, p)


## Piece i stands w out of the wall now; whoever is in its way goes along in front of it.
func _stand(i: int, w: float, p: Player) -> void:
	var grows := w > _boxes[i].wide
	_boxes[i].stand(_rect(i, w))
	if not grows:
		return
	var r := _rect(i, w)
	r.position = to_global(r.position)
	var f := p.feet_rect()
	if r.grow_individual(0.1, -0.5, 0.1, -0.5).intersects(f):
		var gap := CLEAR if w >= cell else 0.1
		p.global_position.x = r.position.x - f.size.x / 2.0 - gap if side < 0 else r.end.x + f.size.x / 2.0 + gap


func _on_trigger(_p: Player) -> void:
	_set_state(State.BEFORE)


func can_hurt() -> bool:
	return false


func dynamic_reach() -> bool:
	return true
