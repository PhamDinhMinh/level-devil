class_name BouncingBall
extends TrapBase
## Batch 09 (reference L37 S1, docs/research/batch09_l37_measured.md): a lethal ball under gravity that bounces on slanted ground, floors and
## walls. It waits unseen at `start` until the trap fires, then flies off with `velocity`. The model is the measured one:
##   gravity     pt/s² (reference 480; 0 = it flies straight on)
##   max_speed   limit on each axis by itself (reference 360), after every hit too
##   bounce      1 = a perfect mirror at the surface, nothing lost (reference); 0 = it does not hop, it rolls
##   surface     the line it bounces on: points in stage coords, joined by straight pieces, any slant, walls too. It may run on outside the
##               picture, where the terrain ends. Empty = it touches nothing.
## Balls pass through each other. It stays until it leaves the picture for good (gone_rect). The motion is worked out in steps of 1/240 s
## and depends on nothing but these numbers: the same way in every life. After a death it goes on until the stage is reset (reference).
## The look is the cog in the terrain colour that every lethal ball has (SawDisc, as in L020 and L031), and the disc is what kills.
## Batch 18 (Level 047, our own design: a ball the wind rolls), off by default:
##   shown_at_start  it is in the room from frame 0, at `start` with `velocity`, live; no trigger (it rests when bounce is 0 and the surface holds it)
##   wind_push       its vx goes toward the drift of the Wind (traps/wind.gd) it stands in, at wind_accel pt/s²; in still air or a lee it rolls out at
##                   roll_friction pt/s² (0 = it rolls on). It stops against a wall of its surface, as every surface stops it

const STEP := 1.0 / 240.0

@export var start := Vector2(200, -48)
@export var velocity := Vector2(0, 360)
@export var radius := 48.0
@export var hazard_inset := 2.0
@export var gravity := 480.0
@export var max_speed := 360.0
@export_range(0.0, 1.0) var bounce := 1.0
@export var surface: Array[Vector2] = []
@export var trigger_rect := Rect2()
@export var gone_rect := Rect2(-240, -480, 1776, 1320)
@export var shown_at_start := false
@export var wind_push := false
@export var wind_accel := 600.0
@export var roll_friction := 300.0

var disc: SawDisc
var pos := Vector2.ZERO
var vel := Vector2.ZERO
var hits := 0            ## Touches of the surface this life.
var clock := 0.0         ## Seconds since it set off.
var _winds: Array[Wind] = []
var rolled := 0.0        ## pt it has rolled with the wind this life (tests).


func _build() -> void:
	def_id = &"bouncing_ball"
	disc = SawDisc.new()
	disc.name = "Ball"
	disc.r = radius
	disc.inset = hazard_inset
	disc.art.cog = true
	disc.z_index = 1
	disc.live = false
	add_child(disc)
	if trigger_rect.size != Vector2.ZERO:
		_add_zone(trigger_rect)
	if wind_push:
		_link_winds.call_deferred()


func _link_winds() -> void:
	_winds.clear()
	var st := stage_node()
	if st:
		for t in st.traps():
			if t is Wind:
				_winds.append(t as Wind)


func _restore() -> void:
	pos = start
	vel = velocity
	hits = 0
	clock = 0.0
	rolled = 0.0
	disc.art.rotation = 0.0
	_show(shown_at_start)


func _show(on: bool) -> void:
	disc.position = pos
	disc.set_live(on)


func _on_trigger(_player: Player) -> void:
	_cue("trap")
	_show(true)


func _physics_process(delta: float) -> void:
	if not disc.live:
		return
	var was := pos.x
	for i in maxi(1, roundi(delta / STEP)):
		_step()
	clock += delta
	disc.position = pos
	disc.art.rotation += (pos.x - was) / radius
	if not gone_rect.has_point(pos):
		_show(false)
		_set_state(State.AFTER)


func _step() -> void:
	if wind_push:
		var w := 0.0
		for wd in _winds:
			w += wd.drift_at(pos)
		vel.x = move_toward(vel.x, w, (wind_accel if w != 0.0 else roll_friction) * STEP)
		rolled += absf(vel.x) * STEP
	pos += vel * STEP + Vector2(0, 0.5 * gravity * STEP * STEP)
	vel.y += gravity * STEP
	_limit()
	for i in range(1, surface.size()):
		var near := Geometry2D.get_closest_point_to_segment(pos, surface[i - 1], surface[i])
		var gap := near.distance_to(pos)
		if gap >= radius or gap < 0.001:
			continue
		var n := (pos - near) / gap
		var lifted := pos.y - (near + n * radius).y
		pos = near + n * radius
		var into := vel.dot(n)
		if into < 0.0:
			# setting it back on the surface lifts it a hair: that much speed is taken off, or it would climb higher with every bounce
			vel += (bounce * sqrt(maxf(0.0, into * into - 2.0 * gravity * maxf(0.0, lifted))) - into) * n
			_limit()
			hits += 1


func _limit() -> void:
	vel = vel.clamp(Vector2(-max_speed, -max_speed), Vector2(max_speed, max_speed))
