class_name MapData
extends RefCounted
## Adventure Map data (docs/ADVENTURE_MAP_RUNTIME.md):
## - data/adventure_map_nodes.json — 10 worlds × 20 nodes, positions in map space 1688 × 780,
##   path_svg (absolute M / C cubic béziers). Identical to design/data (the Pencil export).
## - data/map_markers.json — start flag, chests and gate centres + path colours, read from the
##   Pencil boards 11–20.
## Parsed once and cached on WorldRegistry (an instance, so nothing static outlives exit).

const NODES_PATH := "res://data/adventure_map_nodes.json"
const MARKERS_PATH := "res://data/map_markers.json"
const SCHEMA := "adventure_map_nodes/v1"

## Parses the JSON pair into { "map_size", "viewport", "worlds": { order: world_dict } }.
## world_dict: world, id, first_level, nodes[{level,index,pos:Vector2,type}], path:PackedVector2Array,
## start_flag, gate, chests{level:Vector2}, path_border, path_surface.
static func load_all(nodes_path: String = NODES_PATH, markers_path: String = MARKERS_PATH) -> Dictionary:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(nodes_path))
	var mk: Variant = JSON.parse_string(FileAccess.get_file_as_string(markers_path))
	var out := {"ok": false, "errors": [], "worlds": {}}
	if not raw is Dictionary or raw.get("schema") != SCHEMA:
		out.errors.append("bad nodes schema")
		return out
	var markers := {}
	if mk is Dictionary:
		for m in mk.get("worlds", []):
			markers[int(m.world)] = m
	out["map_size"] = Vector2(raw.map_size[0], raw.map_size[1])
	out["viewport"] = Vector2(raw.viewport[0], raw.viewport[1])
	for w in raw.worlds:
		var order := int(w.world)
		var nodes: Array = []
		for n in w.nodes:
			nodes.append({"level": int(n.level), "index": int(n.index),
				"pos": Vector2(n.pos[0], n.pos[1]), "type": str(n.type)})
		var m: Dictionary = markers.get(order, {})
		var chests := {}
		for k in m.get("chests", {}):
			var c: Array = m.chests[k]
			chests[int(k)] = Vector2(c[0], c[1])
		var g: Array = m.get("gate", [])
		var s: Array = m.get("start_flag", [])
		out.worlds[order] = {
			"world": order, "id": str(w.id), "first_level": int(w.first_level),
			"nodes": nodes, "path": parse_svg_path(str(w.path_svg)),
			"start": Vector2(w.start[0], w.start[1]),
			"start_flag": Vector2(s[0], s[1]) if s.size() == 2 else Vector2(w.start[0], w.start[1]),
			"gate": Vector2(g[0], g[1]) if g.size() == 2 else Vector2.ZERO,
			"chests": chests,
			"path_border": Color(str(m.get("path_border", "#5A3A1E"))),
			"path_surface": Color(str(m.get("path_surface", "#E8C98A"))),
		}
	out.ok = true
	return out


## "M x y C x1 y1 x2 y2 x y C …" (absolute only, as exported) → sampled polyline.
static func parse_svg_path(d: String, steps: int = 14) -> PackedVector2Array:
	var tokens := d.replace(",", " ").replace("M", " M ").replace("C", " C ").split(" ", false)
	var pts := PackedVector2Array()
	var i := 0
	var cur := Vector2.ZERO
	var cmd := ""
	while i < tokens.size():
		var t := tokens[i]
		if t == "M" or t == "C":
			cmd = t
			i += 1
			continue
		if cmd == "M":
			cur = Vector2(float(tokens[i]), float(tokens[i + 1]))
			pts.append(cur)
			i += 2
		elif cmd == "C":
			if i + 5 >= tokens.size():
				break
			var c1 := Vector2(float(tokens[i]), float(tokens[i + 1]))
			var c2 := Vector2(float(tokens[i + 2]), float(tokens[i + 3]))
			var e := Vector2(float(tokens[i + 4]), float(tokens[i + 5]))
			for k in range(1, steps + 1):
				pts.append(cur.bezier_interpolate(c1, c2, e, float(k) / steps))
			cur = e
			i += 6
		else:
			i += 1
	return pts


## Size the art is drawn at to cover the map canvas (Pencil image fill "fill" mode, centred).
static func cover_size(tex_size: Vector2, map_size: Vector2) -> Vector2:
	var k := maxf(map_size.x / tex_size.x, map_size.y / tex_size.y)
	return tex_size * k


## Camera may scroll past the map canvas by up to 64 pt per axis, but only as far as the art
## really extends (its cover-crop bleed), so no empty background is ever revealed.
static func overscroll(tex_size: Vector2, map_size: Vector2, max_over: float = 64.0) -> Vector2:
	var bleed := (cover_size(tex_size, map_size) - map_size) / 2.0
	return Vector2(minf(max_over, floorf(bleed.x)), minf(max_over, floorf(bleed.y)))
