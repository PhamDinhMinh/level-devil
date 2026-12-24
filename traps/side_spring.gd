extends LaunchPad
## Batch 16 (reference L46 S4, R46-4-9): a spring in the air that is kept in a tower. When Nib bounces on the pad `waits_for` it comes out to its place in
## `out_time` s, waits there `stay` s and goes back in. It throws like every launch pad, but not on its way back.
##   pads      its place outside, one pad
##   home      from there to its place in the tower

@export var waits_for: NodePath
@export var home := Vector2(-150, 0)
@export var out_time := 0.25
@export var stay := 1.6

var t := -1.0                  ## Seconds since it was called (−1 = it is in).


func _build() -> void:
	super()
	def_id = &"side_spring"
	for a in plates:
		a.z_index = 0          # behind the tower


func _restore() -> void:
	super()
	t = -1.0
	_put(0.0)


func _connect_chain() -> void:
	super()
	var src := get_node_or_null(waits_for) as LaunchPad
	if src and not src.bounced.is_connected(_call):
		src.bounced.connect(_call)


func _call(_trap: LaunchPad, _i: int) -> void:
	if t < 0.0:
		_cue("trap")
		t = 0.0
	elif t >= out_time:
		t = out_time           # it is out: it waits for him once more


func _put(k: float) -> void:
	position = home * (1.0 - k)
	visible = k > 0.0


func is_out() -> bool:
	return t >= out_time and t < out_time + stay


func _physics_process(delta: float) -> void:
	if t >= 0.0:
		t += delta
		var k := clampf(t / out_time, 0.0, 1.0)
		if t > out_time + stay:
			k = 1.0 - (t - out_time - stay) / out_time
			if k <= 0.0:
				t = -1.0
				k = 0.0
		_put(k)
	present = is_out()
	super(delta)


func dynamic_reach() -> bool:
	return true
