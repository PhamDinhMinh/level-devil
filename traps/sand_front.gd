class_name SandFront
extends TrapBase
## Batch 18 (Level 047·5 "Dust to Dust", our own design, docs/research/batch17_l047_design.md): a wall of dust that crosses the room at a fixed
## speed once it is released. Inside the band the air goes its way (`drift`, in place of the room's wind: Player.set_wind_band) and the picture is
## hidden: terrain, teeth, grains, ball and door are under the dust, only Nib is drawn, the HUD stays. The room goes on underneath unchanged;
## before and behind the band everything is as before. Nib's death in the band shows the room (as dark_room does), so every blind death reads.
##   trigger_rect   where its release line is (ANY): the band is released by his place, far outside the view, and comes in at its speed. Or
##                  fire_with
##   enter_x        where its leading edge enters the room (the far wall)
##   dir            the way it crosses (−1 = leftward)
##   speed, width   pt/s and pt of the band
##   drift          pt/s inside the band (whole in the air, ground_share on the ground)
##   ground_share   as Wind
##   blind          hide the picture inside the band (false = a push alone)
##   lee_from       a Wind whose shadow walls hold against the front too: in a lee the drift is 0 and the dust is thinner (he and the floor show)
##   exit_x         the band is gone (AFTER) once it has wholly passed this x
## No tell: the release has none; the band itself is the motion, seen from far.

const DUST := Color("#D9B072")         ## Desert dust, the band's fill.
const DUST_LEE := Color("#D9B072", 0.55)
const GRAIN_INK := Color("#5A4A2E")
const GRAINS := 120

@export var trigger_rect := Rect2()
@export var enter_x := 1944.0
@export_range(-1, 1) var dir := -1
@export var speed := 200.0
@export var width := 240.0
@export var drift := -150.0
@export var ground_share := 0.4
@export var blind := true
@export var lee_from: NodePath
@export var exit_x := 0.0

var front := NAN          ## x of the leading edge; NAN = not released.
var moving := false
var covered := 0          ## Frames Nib has been in the band this life (tests).
var _dust: Dust
var _wind: Wind
var _stage: Stage
var _shown := true        ## The room is shown (death, door): the dust is not drawn.
var _pts: PackedVector2Array = []


class Dust extends Node2D:
	var sf: SandFront

	func _draw() -> void:
		if sf == null or not sf.blind or not sf.moving or not sf._shown or is_nan(sf.front):
			return
		var b := sf.band()
		var thick: Array[Rect2] = [b]
		for l in sf.lees():
			var cut := l.intersection(b)
			if not cut.has_area():
				continue
			var rest: Array[Rect2] = []
			for r in thick:
				rest.append_array(SandFront.minus(r, cut))
			thick = rest
			draw_rect(cut, SandFront.DUST_LEE)        # thinner over the lee: its floor and he show through
		for r in thick:
			draw_rect(r, SandFront.DUST)
		for i in sf._pts.size():
			var p := sf._pts[i]
			var q := Vector2(b.position.x + fposmod(p.x + sf.front * 0.5, b.size.x), b.position.y + p.y)
			draw_rect(Rect2(q.x, q.y, 3.0, 1.5), SandFront.GRAIN_INK)


func _build() -> void:
	def_id = &"sand_front"
	process_physics_priority = -4          # after the room's wind, before Nib: the band's drift stands
	_dust = Dust.new()
	_dust.name = "Dust"
	_dust.sf = self
	_dust.z_index = 2                      # over the terrain, the teeth and every trap; Nib (z 2, added later) stays on top
	add_child(_dust)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(String(name) + String(trap_id))
	for i in GRAINS:
		_pts.append(Vector2(rng.randf() * width, rng.randf() * 720.0))
	if trigger_rect.size != Vector2.ZERO:
		_add_zone(trigger_rect)
	_link.call_deferred()


func _link() -> void:
	_stage = stage_node()
	_wind = get_node_or_null(lee_from) as Wind if not lee_from.is_empty() else null
	if _stage and not _stage.player_died.is_connected(_on_died):
		_stage.player_died.connect(_on_died)
	_dust.queue_redraw()


func _restore() -> void:
	front = NAN
	moving = false
	covered = 0
	_shown = true
	if _dust:
		_dust.queue_redraw()


func _on_trigger(_p: Player) -> void:
	moving = true
	front = enter_x
	_dust.queue_redraw()


func _on_died(_s: Stage, _cause: StringName) -> void:
	_shown = false
	_dust.queue_redraw()


## The band now (stage coords, the whole height of the room).
func band() -> Rect2:
	var room := Stage.room_of(self)
	var x0 := front if dir < 0 else front - width
	return Rect2(x0, room.position.y, width, room.size.y)


## The lees of the wind it respects, for the band's own way.
func lees() -> Array[Rect2]:
	if _wind == null:
		return []
	return _wind.lees(1 if drift > 0.0 else -1)


func _physics_process(delta: float) -> void:
	if not enabled or not moving:
		return
	front += dir * speed * delta
	var b := band()
	if (dir < 0 and b.end.x < exit_x) or (dir > 0 and b.position.x > exit_x):
		moving = false
		_set_state(State.AFTER)
		_dust.queue_redraw()
		return
	var p := stage_player()
	if p and p.is_active():
		var m := Wind.middle(p)
		if b.has_point(m):
			var in_lee := false
			for l in lees():
				if l.has_point(m):
					in_lee = true
			var d := 0.0 if in_lee else drift * (ground_share if p.is_on_floor() else 1.0)
			p.set_wind_band(d)
			if covered == 0:
				_cue("trap")
			covered += 1
	elif p and p.state == Player.State.DOOR:
		_shown = false
	_dust.queue_redraw()


## `a` without `b`: up to four rects (left, right, above, below the cut).
static func minus(a: Rect2, b: Rect2) -> Array[Rect2]:
	var c := a.intersection(b)
	if not c.has_area():
		return [a]
	var out: Array[Rect2] = []
	if c.position.x > a.position.x:
		out.append(Rect2(a.position.x, a.position.y, c.position.x - a.position.x, a.size.y))
	if c.end.x < a.end.x:
		out.append(Rect2(c.end.x, a.position.y, a.end.x - c.end.x, a.size.y))
	if c.position.y > a.position.y:
		out.append(Rect2(c.position.x, a.position.y, c.size.x, c.position.y - a.position.y))
	if c.end.y < a.end.y:
		out.append(Rect2(c.position.x, c.end.y, c.size.x, a.end.y - c.end.y))
	return out


func can_hurt() -> bool:
	return not support_only


func dynamic_reach() -> bool:
	return true


func _draw() -> void:
	super()
	if Game.debug_overlay and moving:
		draw_rect(band(), Color(1.0, 0.6, 0.2, 0.15))
