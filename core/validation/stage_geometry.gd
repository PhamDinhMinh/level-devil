class_name StageGeometry
extends RefCounted
## Static picture of a stage scene in its BEFORE state, read from an instantiated scene that is
## NOT in the tree (no physics, no _ready). Used by LevelValidator for spawn/exit/bounds checks
## and the reachability estimate. Coordinates are stage-local (the 840×384 world).

const WORLD := Rect2(0, 0, 840, 384)

var stage: Stage
var solids: Array[Rect2] = []         ## Block the player (terrain, trap floors, springs).
var slopes: Array[PackedVector2Array] = []   ## Terrain with a sloping top (RectTerrain.slopes).
var slope_steps: Array[Rect2] = []    ## The slopes as steps SLOPE_STEP wide (middle height each): the route estimate's picture of them.
var block_polys: Array[PackedVector2Array] = []   ## Moving blocks made of polygons, before they fire. Their tops are floors, now and after a step.
var floor_only: Array[Rect2] = []     ## One-way platforms (stand on, pass through from below).
var leaving: Array[Rect2] = []        ## Subset of solids: start places of blocks whose steps end hidden (they go away).
var springs: Array[Rect2] = []        ## Spring tops (subset of solids) → spring launch.
var spring_launch := {}               ## Spring rect → its own launch speed (SpringTrap `launch`).
var hazards: Array[Rect2] = []        ## Always-live hazards (static Spikes).
var warps: Array = []                  ## [tile Rect2, exit feet Vector2] of every teleport tile position.
var exits: Array[Vector2] = []        ## Door feet points the player must reach (final anchors).
var air_exits: Array[Vector2] = []    ## Those of `exits` that take Nib from the air (ExitDoor.enter_airborne): they may hang.
var hung_exits: Array[Vector2] = []   ## Those of `exits` that hang upside down from an underside in the end (MovingExit.hop_flip, Batch 11).
var ridden_exits: Array[Vector2] = [] ## Those of `exits` that a block carries into the room from outside (041·1): the place where it is first in the room.
var puppet_exits: Array[Vector2] = []  ## PuppetDoor feet (the door comes to Nib; no route check).
var s_width := 1296.0
var traps: Array[TrapBase] = []
var triggers: Array[Rect2] = []
var jump_scale_max := 1.0          ## Strongest jump a ControlRule can grant here (L005 spring lines).
var carries: Array = []               ## [Rect2 from, Rect2 to]: a block carries its rider between tops.


static func from_stage(s: Stage) -> StageGeometry:
	var g := StageGeometry.new()
	g.s_width = s.width()
	g.stage = s
	g._walk(s, Vector2.ZERO)
	return g


func _walk(n: Node, origin: Vector2) -> void:
	for c in n.get_children():
		var o := origin
		if c is RectTerrain:
			var rt := c as RectTerrain
			for r in rt.solids:
				solids.append(Rect2(r.position + o + rt.position, r.size))
			for poly in rt.slopes:
				slopes.append(Transform2D(0.0, o + rt.position) * poly)
				slope_steps.append_array(_steps_of(slopes[-1]))
		elif c is OneWayPlatform:
			floor_only.append((c as OneWayPlatform).rect)
		elif c is Spring:
			var p: Vector2 = (c as Node2D).position + o
			var r := Rect2(p - Vector2(Spring.SIZE.x / 2.0, Spring.SIZE.y), Spring.SIZE)
			solids.append(r)
			springs.append(r)
		elif c is Spikes:
			var sp := c as Spikes
			hazards.append(Rect2(sp.position + o, sp.size()))
		elif c is TrapBase:
			var t := c as TrapBase
			traps.append(t)
			if t is ControlRule:
				jump_scale_max = maxf(jump_scale_max, maxf((t as ControlRule).jump_scale, (t as ControlRule).fire_jump_scale))
			var mb := t as MovingBlock
			var goes: bool = mb != null and not mb.steps.is_empty() and bool(mb.steps[-1].get("hide", false))
			goes = goes or t is RotatingBody       # 020·1: a wall that turns away from the door
			if mb and not mb.polys.is_empty():
				for poly in mb.solid_polys():
					block_polys.append(Transform2D(0.0, o) * poly)
					floor_only.append_array(_steps_of(block_polys[-1]))
				for poly in mb.after_polys():
					floor_only.append_array(_steps_of(Transform2D(0.0, o) * poly))
			for r in t.solid_rects():
				solids.append(Rect2(r.position + o, r.size))
				if goes:
					leaving.append(solids[-1])
			for r in t.after_rects():
				solids.append(Rect2(r.position + o, r.size))
			for r in t.spring_rects():
				var sr := Rect2(r.position + o, r.size)
				if not sr in solids:
					solids.append(sr)
				springs.append(sr)
				var lv = t.get("launch")
				if lv != null and absf(float(lv)) > 0.0:
					spring_launch[sr] = absf(float(lv))
			for r in t.floor_only_rects():
				floor_only.append(Rect2(r.position + o, r.size))
			for r in t.trigger_rects() if t.rides_on.is_empty() else []:      # a rider's zones come into the room with its carrier
				triggers.append(Rect2(r.position + o, r.size))
			if t.has_method("warp_pairs"):
				for w in t.call("warp_pairs"):
					warps.append([Rect2(w[0].position + o, w[0].size), w[1] + o])
			var stops := t.carry_stops()
			for st in stops:   # every stop's top can be stood on, even one the trap leaves again
				var fr := Rect2(st.position + o, st.size)
				if not fr in solids and not fr in floor_only:
					floor_only.append(fr)
			for k in range(1, stops.size()):
				carries.append([Rect2(stops[k - 1].position + o, stops[k - 1].size), Rect2(stops[k].position + o, stops[k].size)])
			if t is MovingExit and not (t as MovingExit).runs_away:
				var me := t as MovingExit
				var last := me.anchors.size() - 1
				# 010·3: a last hop that stays open (hop_open) can be caught as it starts.
				# 017·1: not when that hop starts outside the room (a door that slides in).
				if last >= 1 and last - 1 < me.hop_open.size() and me.hop_open[last - 1] and me.anchors[last - 1].x >= 0.0:
					last -= 1
				exits.append(me.anchors[last] + me.position + o)
				if me.turned != (me.hop_flip.slice(0, last).count(true) % 2 == 1):
					hung_exits.append(exits[-1])
				var under := me.get_node_or_null(me.rides_on) as MovingBlock if not me.rides_on.is_empty() else null
				if under and (exits[-1].x < 0.0 or exits[-1].x >= s_width):
					for st: Dictionary in under.steps:
						var to: float = exits[-1].x + (st.to as Vector2).x if st.has("to") else exits[-1].x
						if (exits[-1].x < 0.0) == (to >= 0.0):      # its way goes through the room
							exits[-1].x = 24.0 if exits[-1].x < 0.0 else s_width - 24.0
							ridden_exits.append(exits[-1])
							break
				if me.door_enter_airborne:
					air_exits.append(exits[-1])
				if me.pedestal != Vector2.ZERO:      # 019·4: the door brings its own floor
					solids.append(Rect2(exits[-1] - Vector2(me.pedestal.x / 2.0, 0.0), me.pedestal))
				continue          # its ExitDoor child is created in _build (not present here)
			if t is PuppetDoor:
				# 010·5: the door copies Nib's input and is steered to him; it is an exit that is not
				# reached by a jump path (the validator checks its place, not a route).
				puppet_exits.append((t as PuppetDoor).door_feet + t.position + o)
				continue
		elif c is ExitDoor:
			exits.append((c as Node2D).position + o)
			if (c as ExitDoor).enter_airborne:
				air_exits.append(exits[-1])
			continue
		if c is Node2D and not (c is TrapBase):
			o = origin + (c as Node2D).position
		_walk(c, o)


const SLOPE_STEP := 12.0

func _steps_of(poly: PackedVector2Array) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var b := RectTerrain.poly_box(poly)
	var n := maxi(1, ceili(b.size.x / SLOPE_STEP))
	for i in n:
		var x := b.position.x + b.size.x * (i + 0.5) / n
		var y := RectTerrain.slope_y(poly, x)
		out.append(Rect2(b.position.x + b.size.x * i / n, y, b.size.x / n, RectTerrain.slope_y(poly, x, false) - y))
	return out


## Where Nib's feet rest over x on a slope: his box stands with its uphill corner on it, so its middle is a little higher than the
## ground there. NAN = no slope at x.
func slope_feet(x: float, half := 12.0) -> float:
	var best := NAN
	for poly in slopes + block_polys:
		for e in RectTerrain.slope_edges(poly, true):
			if x < e[0].x or x > e[1].x:
				continue
			for q: float in [maxf(x - half, e[0].x), minf(x + half, e[1].x)]:
				var y := RectTerrain.edge_y(e[0], e[1], q)
				best = y if is_nan(best) else minf(best, y)
	return best


## Does a solid or one-way top support feet at `p` (player collider half-width 9)?
func supported(p: Vector2) -> bool:
	for r in solids + floor_only:
		if absf(r.position.y - p.y) <= 2.0 and p.x + 8.0 > r.position.x and p.x - 8.0 < r.end.x:
			return true
	for poly in slopes + block_polys:       # anywhere between the ground under his middle and the height his box rests at
		var y := RectTerrain.slope_y(poly, p.x)
		if not is_nan(y) and p.y <= y + 2.0 and p.y >= slope_feet(p.x) - 2.0:
			return true
	return false


## A solid's underside over point p (a door that hangs there).
func hangs_from(p: Vector2) -> bool:
	return solids.any(func(r: Rect2) -> bool: return absf(r.end.y - p.y) <= 2.0 and p.x + 8.0 > r.position.x and p.x - 8.0 < r.end.x)


## Player collider at feet p overlaps a solid (blocked spawn / stuck exit).
## for_good: ignore blocks that go away in play (a door walled in until its block leaves, reference L16 S4).
func blocked(p: Vector2, size := Vector2(18, 33), for_good := false) -> bool:
	var box := Rect2(p.x - size.x / 2.0 + 1, p.y - size.y + 1, size.x - 2, size.y - 2.5)
	for r in solids:
		if box.intersects(r) and not (for_good and r in leaving):
			return true
	if not (slopes.is_empty() and block_polys.is_empty()):
		var lift := slope_feet(p.x, size.x / 2.0)      # a door or a start on the slope: only what is above the ground he rests on counts
		if not is_nan(lift) and p.y > lift and p.y <= lift + size.x:
			box.size.y = maxf(1.0, box.size.y - (p.y - lift))
		for poly in slopes + (block_polys if not for_good else ([] as Array[PackedVector2Array])):
			if not Geometry2D.intersect_polygons(poly, RectTerrain.rect_poly(box)).is_empty():
				return true
	return false


## ---- reachability (necessary condition) ------------------------------------------------
## Surfaces = solid / one-way tops not covered from above and not covered by static spikes.
## Edges use the player's real jump physics (PlayerTuning). By default ceilings are ignored, so a
## stage flagged unreachable is definitely broken; one flagged reachable still needs the bot.
## ceilings = true (Phase 4.2.1 M4) also caps each jump by the best headroom on its take-off
## surface: a stricter estimate, reported by the validator as CEILING_REACH, never an error.

class Surface:
	var y: float
	var x0: float
	var x1: float
	var spring := false
	var launch := 0.0     ## > 0: this spring's own launch speed
	func _init(py: float, a: float, b: float, s := false, l := 0.0) -> void:
		y = py; x0 = a; x1 = b; spring = s; launch = l


func surfaces() -> Array[Surface]:
	var out: Array[Surface] = []
	var tops: Array = []
	for r in solids:
		tops.append([r, r in springs, spring_launch.get(r, 0.0)])
	for r in slope_steps + floor_only:
		tops.append([r, false, 0.0])
	for pair in tops:
		var r: Rect2 = pair[0]
		var pieces: Array = [[r.position.x, r.end.x]]
		for o in solids + slope_steps:   # covered from above by another solid touching this top
			# Batch 05 (021·2): a block that goes away in play (a tunnel that digs itself open) covers the top only
			# until it leaves, so the floor under it is a surface of the route
			if o != r and not (o in leaving) and o.position.y < r.position.y - 0.5 and o.end.y >= r.position.y - 0.5:
				pieces = _cut(pieces, o.position.x, o.end.x)
		for h in hazards:  # static spikes standing on this top
			if absf(h.end.y - r.position.y) <= 1.0:
				pieces = _cut(pieces, h.position.x, h.end.x)
		for p in pieces:
			if p[1] - p[0] >= 4.0:
				out.append(Surface.new(r.position.y, p[0], p[1], pair[1], pair[2]))
	return out


static func _cut(pieces: Array, a: float, b: float) -> Array:
	var out: Array = []
	for p in pieces:
		if b <= p[0] or a >= p[1]:
			out.append(p)
			continue
		if a > p[0]:
			out.append([p[0], a])
		if b < p[1]:
			out.append([b, p[1]])
	return out


## Horizontal reach (pt) of a running jump with launch speed v that lands dy lower (dy < 0 = higher).
static func jump_reach(t: PlayerTuning, v: float, dy: float) -> float:
	var disc := v * v + 2.0 * t.gravity * dy
	if disc < 0.0:
		return -1.0
	return t.run_speed * (v + sqrt(disc)) / t.gravity


## Most free height above any point of surface a (feet to the lowest solid overhead), INF if open.
func headroom(a: Surface) -> float:
	var best := 0.0
	var x := a.x0
	while x <= a.x1 + 0.1:
		var room := INF
		for o in solids + slope_steps:
			if o in leaving:
				continue       # Batch 05 (021·2): a block that goes away is no ceiling for the route
			if o.end.y <= a.y - 1.0 and x + 8.0 > o.position.x and x - 8.0 < o.end.x:
				room = minf(room, a.y - o.end.y)
		best = maxf(best, room)
		if best == INF:
			return INF
		x += 8.0
	return best


func reachable(from: Vector2, to: Vector2, tuning: PlayerTuning, ceilings := false) -> bool:
	var surf := surfaces()
	var start := _start_on(surf, from)
	var goal := _start_on(surf, to)
	if start < 0 or goal < 0:
		return false
	var carried := {}     # surface index → surfaces a block carries its rider to
	for c in carries:
		for i in _tops_of(surf, c[0]):
			for j in _tops_of(surf, c[1]):
				if not carried.has(i):
					carried[i] = []
				carried[i].append(j)
	var seen := {start: true}
	var queue: Array[int] = [start]
	while not queue.is_empty():
		var i: int = queue.pop_front()
		if i == goal:
			return true
		for j in carried.get(i, []) + _warped(surf, i):
			if not seen.has(j):
				seen[j] = true
				queue.append(j)
		var a := surf[i]
		var sv := a.launch if a.launch > 0.0 else -tuning.spring_velocity   # upward speed (> 0)
		var v := sv if a.spring else -tuning.jump_velocity * jump_scale_max
		var v_jump := -tuning.jump_velocity * jump_scale_max
		if ceilings:   # the head (33 pt) bonks: the rise is capped by the headroom
			var rise := headroom(a) - 33.0
			var cap := sqrt(2.0 * tuning.gravity * maxf(rise, 0.0)) if rise < INF else INF
			v = minf(v, cap)
			v_jump = minf(v_jump, cap)
		for j in surf.size():
			if seen.has(j):
				continue
			var b := surf[j]
			var gap := maxf(0.0, maxf(b.x0 - a.x1, a.x0 - b.x1) - 16.0)   # feet may overhang 8 pt
			var dy := b.y - a.y                                              # > 0: b is lower
			var reach := jump_reach(tuning, v, dy - 4.0)                     # 4 pt clearance
			if a.spring:
				reach = maxf(reach, jump_reach(tuning, v_jump, dy - 4.0))
			if reach >= 0.0 and gap <= reach:
				seen[j] = true
				queue.append(j)
	return false


## Teleport tiles Nib can touch from surface i (standing, stepping off an edge or a running jump
## away, any height below his head) → where he lands from each exit: the first surface straight below
## it, or the first tile below it, followed through that tile's own exit (chains of up to 6 tiles).
## Necessary condition only, like the rest of the estimate.
func _warped(surf: Array[Surface], i: int) -> Array[int]:
	var out: Array[int] = []
	var a := surf[i]
	var reach := 120.0
	for w in warps:
		var tile: Rect2 = w[0]
		if tile.end.y < a.y - 36.0 or tile.position.x > a.x1 + reach or tile.end.x < a.x0 - reach:
			continue
		for j in _land(surf, w[1], 0):
			if not j in out:
				out.append(j)
	return out


func _land(surf: Array[Surface], e: Vector2, depth: int) -> Array[int]:
	var r: Array[int] = []
	var best := -1
	for j in surf.size():
		var b := surf[j]
		if b.y >= e.y - 2.0 and e.x + 8.0 > b.x0 and e.x - 8.0 < b.x1 and (best < 0 or b.y < surf[best].y):
			best = j
	if best >= 0:
		r.append(best)
	if depth >= 6:
		return r
	var floor_y: float = surf[best].y if best >= 0 else INF
	for w in warps:   # every tile between the exit and that floor (a moving tile may be anywhere)
		var tile: Rect2 = w[0]
		if tile.position.y >= e.y - 2.0 and tile.position.y < floor_y and e.x + 12.0 > tile.position.x \
				and e.x - 12.0 < tile.end.x:
			for k in _land(surf, w[1], depth + 1):
				if not k in r:
					r.append(k)
	return r


## Surfaces lying on the top edge of r (a block stop).
static func _tops_of(surf: Array[Surface], r: Rect2) -> Array[int]:
	var out: Array[int] = []
	for i in surf.size():
		var s := surf[i]
		if absf(s.y - r.position.y) <= 1.0 and s.x1 > r.position.x and s.x0 < r.end.x:
			out.append(i)
	return out


static func _on(surf: Array[Surface], p: Vector2) -> int:
	for i in surf.size():
		var s := surf[i]
		if absf(s.y - p.y) <= 2.0 and p.x + 8.0 > s.x0 and p.x - 8.0 < s.x1:
			return i
	return -1


## The surface feet at p stand on: a level top, else the step of a slope under him.
func _start_on(surf: Array[Surface], p: Vector2) -> int:
	var i := _on(surf, p)
	if i >= 0 or (slopes.is_empty() and block_polys.is_empty()) or not supported(p):
		return i
	for j in surf.size():
		if p.x >= surf[j].x0 and p.x <= surf[j].x1 and absf(surf[j].y - p.y) <= SLOPE_STEP * 2.0:
			return j
	return -1


## Order-independent signature of the layout (duplicate detection).
func layout_hash() -> int:
	var parts: Array[String] = []
	for r in solids:
		parts.append("s%d,%d,%d,%d" % [r.position.x, r.position.y, r.size.x, r.size.y])
	for poly in slopes + block_polys:
		parts.append("g%s" % poly)
	for e in exits:
		parts.append("e%d,%d" % [e.x, e.y])
	parts.append("p%d,%d" % [stage.spawn_point.x, stage.spawn_point.y])
	parts.sort()
	return "|".join(parts).hash()
