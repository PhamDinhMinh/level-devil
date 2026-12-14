class_name LabZones
extends RefCounted
## Phase 4.1.1 R1.2 Physics Test Playground: the 14 fixture zones, built in code (debug builds only;
## nothing here is used by production stages). World units are pt, like every stage. Each zone is
## a wide single room (floor top FY, height ZH) so camera options K / M / R all have room to show.
##
## Trap speeds are multiples of the ACTIVE run speed (reference ratios from
## docs/WORLD_01_GAMEPLAY_SCALE_AND_PHYSICS_REPORT.md §2.4), so Current and P-S get the same ratio.

const FY := 600.0          ## Floor top.
const ZH := 720.0          ## Zone height (floor slab bottom).
const M := 48.0            ## Gameplay module (2 × 2 tiles).
const SPAWN_X := 96.0

const NAMES := [
	"Flat run", "Jumps", "Steps 24 / 48 / 72", "Spike height 12 vs 15", "Spike width 48 / 96",
	"Pits 48 / 96 / 120 / 144", "Consecutive obstacles", "Slots and ceilings", "Ledge and coyote",
	"Moving platform and spring", "Chase wave 1.5x run", "Moving spikes and blocks",
	"Surprise traps", "Combined (reference scale)",
	"Room: low hall, pit, spikes", "Room: two floors, spring", "Room: carrier, chase wave",
	"Room: shaft, deep pit", "Level 1 collapse (production look)",
]
## R2.0 reference rooms (zones ROOM_FIRST…): one fixed room per stage like the reference, 27 × 15
## modules (1296 × 720 pt); the camera shows the central 1280 × 720 (ROOM_VIEW), as the reference
## crops its 48 px grid by 8 px on each side. Outer walls and ceiling are terrain.
const ROOM_FIRST := 15
const ROOM_W := 1296.0
const ROOM_VIEW := Rect2(8, 0, 1280, 720)

var tall := true             ## Spike height option (15 pt) for spikes that follow the option.
var visual_hazard := true    ## Hazard follows the teeth (P-S, or any 15 pt spike).
var run := 244.0             ## Active run speed (trap speeds are ratios of it).

var width := 1680.0
var spawn := Vector2(SPAWN_X, FY)
var solids: Array[Rect2] = []
var nodes: Array[Node] = []
var marks: Array = []        ## [kind, ...] drawn by LabMarks.
var edges: Array[float] = [] ## Floor edges the ledge readout measures against.
var room := false            ## A reference room (fixed camera on ROOM_VIEW).
var floor_y := FY            ## Main floor top (rulers, readouts).
var clean := false           ## Production look: no lab rulers, labels or readout panel.


static func count() -> int:
	return NAMES.size()


## Builds zone i (1-based) into a Stage ready to add to the tree.
func build(i: int) -> Stage:
	solids.clear()
	nodes.clear()
	marks.clear()
	edges.clear()
	width = 1680.0
	spawn = Vector2(SPAWN_X, FY)
	room = false
	clean = false
	floor_y = FY
	call("_z%d" % i)
	var s := Stage.new()
	s.stage_id = StringName("lab_z%02d" % i)
	s.spawn_point = spawn
	s.kill_y = ZH + 60.0
	var t := RectTerrain.new()
	t.name = "Terrain"
	t.world_size = Vector2(width, ZH)
	t.solids = solids.duplicate()
	s.add_child(t)
	for n in nodes:
		s.add_child(n)
	var lm := LabMarks.new()
	lm.name = "Marks"
	lm.marks = marks.duplicate(true)
	lm.floor_y = floor_y
	lm.width = width
	lm.visible = not clean
	s.add_child(lm)
	return s


# ---- helpers -------------------------------------------------------------------------------

func _floor(x0: float, x1: float, top := FY) -> void:
	solids.append(Rect2(x0, top, x1 - x0, ZH - top))


func _block(x: float, w: float, h: float, base := FY) -> void:
	solids.append(Rect2(x, base - h, w, h))


func _ceiling(x: float, w: float, clearance: float) -> void:
	solids.append(Rect2(x, 0, w, FY - clearance))


func _spikes(x: float, n: int, base := FY, force_tall: Variant = null) -> Spikes:
	var s := Spikes.new()
	s.tall = tall if force_tall == null else bool(force_tall)
	s.visual_hazard = visual_hazard or s.tall
	s.count = n
	s.position = Vector2(x, base - (15.0 if s.tall else 12.0))
	nodes.append(s)
	return s


func _door(x: float, base := FY) -> void:
	var d := ExitDoor.new()
	d.position = Vector2(x, base)
	nodes.append(d)


func _label(x: float, y: float, text: String) -> void:
	marks.append(["text", Vector2(x, y), text])


func _hline(x0: float, x1: float, y: float, text := "") -> void:
	marks.append(["hline", x0, x1, y, text])


func _vline(x: float, y0: float, y1: float) -> void:
	marks.append(["vline", x, y0, y1])


## A single-tile floor drop that opens `lead` seconds before a running player arrives (no tell).
func _drop(x: float, lead: float, base := FY) -> void:
	var w := CollapseWave.new()
	w.strip_rect = Rect2(x, base, M, ZH - base)
	w.tile_width = M
	w.interval = 0.0
	w.first_delay = 0.0
	var tx := x - lead * run - 12.0     # collider front reaches tx → tile opens
	w.trigger_rect = Rect2(tx, base - 48.0, 8.0, 48.0)
	nodes.append(w)


## Spike row that creeps one module toward an approaching player at 1.5× run.
func _creep(x: float, n: int, base := FY) -> void:
	var h := SlidingHazard.new()
	h.tall = tall
	h.visual_hazard = visual_hazard or tall
	h.count = n
	h.spikes_pos = Vector2(x, base - (15.0 if tall else 12.0))
	h.offset = Vector2(-M, 0)
	h.move_time = M / (1.5 * run)
	h.linear = true
	h.trigger_rect = Rect2(x - 2.0 * M, base - 48.0, 8.0, 48.0)
	nodes.append(h)


# ---- zones ---------------------------------------------------------------------------------

func _z1() -> void:   # Flat run: speed, acceleration, stop, turnaround.
	width = 2016.0
	_floor(0, width)
	for k in range(1, int(width / 240.0) + 1):
		_label(k * 240.0, FY + 24.0, "%d" % (k * 240))
	_label(240, FY - 120, "Run, stop and turn: read speed and slide at the top")
	_door(width - 96.0)


func _z2() -> void:   # Standing and running jumps, height ruler.
	width = 1680.0
	_floor(0, width)
	for h in [24, 48, 64, 72, 96]:
		_hline(40, 420, FY - h, "%d" % h)
	_label(480, FY - 140, "Jump in place under the ruler; run and jump: distance is in the readout")
	for k in range(1, 8):
		_label(SPAWN_X + 330.0 + k * M * 2.0, FY + 24.0, "+%d" % (k * 96))
	_door(width - 96.0)


func _z3() -> void:   # Steps.
	width = 1800.0
	_floor(0, width)
	for st in [[480.0, 24.0], [864.0, 48.0], [1248.0, 72.0]]:
		_block(st[0], 144.0, st[1])
		_label(st[0] + 72.0, FY - st[1] - 18.0, "step %d" % int(st[1]))
	_label(1248 + 72, FY - 130, "72 = wall under P-S")
	_door(width - 96.0)


func _z4() -> void:   # Spike height comparison: fixed 12 pt and 15 pt sets side by side.
	width = 2016.0
	_floor(0, width)
	var xs := [480.0, 864.0, 1248.0, 1632.0]
	for k in xs.size():
		var t := k % 2 == 1
		_spikes(xs[k], 2, FY, t)
		_label(xs[k] + 24.0, FY - 40.0, "15 pt" if t else "12 pt")
	_door(width - 96.0)


func _z5() -> void:   # Spike width.
	width = 1800.0
	_floor(0, width)
	_spikes(528, 2)
	_label(552, FY - 44, "48 wide")
	_spikes(1008, 4)
	_label(1056, FY - 44, "96 wide")
	_door(width - 96.0)


func _z6() -> void:   # Pits.
	width = 1968.0
	var x := 0.0
	var seg := 336.0
	for pw in [48.0, 96.0, 120.0, 144.0]:
		_floor(x, x + seg)
		edges.append(x + seg)
		_label(x + seg + pw / 2.0, FY + 36.0, "pit %d" % int(pw))
		x += seg + pw
		edges.append(x)
	_floor(x, width)
	_door(width - 96.0)


func _z7() -> void:   # Consecutive obstacles (reference L5 S2 spacing: a set every 4 modules).
	width = 2400.0
	_floor(0, 1104)
	for k in 4:
		_spikes(336.0 + k * 4.0 * M, 2)
	var x := 1104.0
	for k in 3:
		edges.append(x)
		x += M
		edges.append(x)
		_floor(x, x + 3.0 * M)
		x += 3.0 * M
	_floor(x, width)
	_block(x + 96.0, 432.0, 48.0)
	_spikes(x + 96.0 + 192.0, 2, FY - 48.0)
	_label(700, FY - 100, "a set every 4 modules, then pits every 4 modules, then a step with spikes")
	_door(width - 96.0)


func _z8() -> void:   # Slots and ceilings.
	width = 2064.0
	_floor(0, width)
	var specs := [[384.0, 144.0], [768.0, 96.0], [1152.0, 72.0], [1536.0, 48.0]]
	for c in specs:
		_ceiling(c[0], 288.0, c[1])
		_label(c[0] + 144.0, FY - c[1] + 16.0, "clearance %d" % int(c[1]))
	_door(width - 96.0)


func _z9() -> void:   # Ledge support and coyote time.
	width = 1800.0
	spawn = Vector2(SPAWN_X, FY - 96.0)
	_block(0, 720.0, 96.0 + (ZH - FY), ZH)
	edges.append(720.0)
	_vline(720.0, FY - 200.0, FY - 96.0)
	_label(720, FY - 214, "ledge edge")
	_floor(720, 1200)
	edges.append(1200.0)
	_vline(1200.0, FY - 120.0, FY)
	_label(1260, FY + 36, "pit 120")
	_floor(1320, width)
	edges.append(1320.0)
	_door(width - 96.0)


func _z10() -> void:  # Moving platform and spring (new gravity).
	width = 1860.0
	_floor(0, 480)
	_floor(960, width)
	var b := MovingBlock.new()
	b.block_rect = Rect2(480, FY - 24.0, 96.0, 24.0)
	b.trigger_rect = Rect2(0, 0, 480, FY)
	b.loop = true
	b.crush = false
	b.steps = [{"wait": 0.4, "to": Vector2(384, 0), "time": 384.0 / 120.0},
		{"wait": 0.4, "to": Vector2.ZERO, "time": 384.0 / 120.0}]
	nodes.append(b)
	_label(720, FY - 80, "carrier 120 pt/s")
	var sp := Spring.new()
	sp.position = Vector2(1200, FY)
	nodes.append(sp)
	_block(1344, 288, 168)
	_label(1488, FY - 186, "ledge 168 (spring only)")
	_door(1488, FY - 168.0)


func _z11() -> void:  # Chase wave at 1.5× run; it catches anyone who slows down.
	width = 1680.0
	var x0 := 288.0
	var length := 20.0 * M
	_floor(0, x0)
	var w := CollapseWave.new()
	w.strip_rect = Rect2(x0, FY, length, ZH - FY)
	w.tile_width = M
	w.interval = M / (1.5 * run)
	w.first_delay = length / (3.0 * run) + 0.12
	w.trigger_rect = Rect2(x0, FY - 48.0, 8.0, 48.0)
	nodes.append(w)
	_floor(x0 + length, width)
	_label(x0 + length / 2.0, FY - 120, "wave 1.5x run: do not stop")
	_door(x0 + length + 96.0)


func _z12() -> void:  # Moving spikes (creep 1.5× run), pusher (1× run), rising pillar (2× run).
	width = 2208.0
	_floor(0, width)
	_creep(720, 2)
	_label(744, FY - 60, "creep 1.5x")
	var p := MovingBlock.new()
	p.block_rect = Rect2(1488, FY - 48.0, 48, 48)
	p.trigger_rect = Rect2(1152, FY - 48.0, 8, 48)
	p.steps = [{"to": Vector2(-240, 0), "time": 240.0 / run}]
	nodes.append(p)
	_label(1512, FY - 70, "pusher 1x")
	var r := MovingBlock.new()
	r.block_rect = Rect2(1872, FY, 48, 96)
	r.start_hidden = true
	r.trigger_rect = Rect2(1872 - 1.5 * M - 12.0, FY - 48.0, 8, 48)
	r.steps = [{"to": Vector2(0, -96), "time": 96.0 / (2.0 * run)}, {"wait": 0.7, "to": Vector2.ZERO, "time": 0.3, "hide": true}]
	nodes.append(r)
	_label(1896, FY - 120, "pillar 2x")
	_door(width - 96.0)


func _z13() -> void:  # Surprise traps: proximity drops (no tell) and pop-up spikes.
	width = 1800.0
	_floor(0, 480)
	_drop(480, 0.30)
	_floor(528, 1440)
	var hs := HiddenSpikes.new()
	hs.spikes_pos = Vector2(960, FY - 12.0)
	hs.count = 2
	hs.pop_time = 0.08
	hs.up_time = 1.0
	hs.trigger_rect = Rect2(960 - M - 12.0, FY - 48.0, 8, 48)
	nodes.append(hs)
	_drop(1440, 0.27)
	_floor(1488, width)
	_door(1584)


func _z14() -> void:  # A reference-scale run: pit, spikes, step with spikes, creep, drop, door.
	width = 2400.0
	_floor(0, 384)
	edges.append(384.0)
	_floor(432, 1920)
	edges.append(432.0)
	_spikes(672, 2)
	_block(912, 384, 48)
	_spikes(1080, 2, FY - 48.0)
	_creep(1584, 2)
	_drop(1920, 0.30)
	_floor(1968, width)
	_door(2208)


# ---- R2.0 reference rooms ------------------------------------------------------------------
## Walls (1 module, 40 pt visible after the crop) and a ceiling down to `ceil_y`.
func _room(ceil_y: float, main_floor: float) -> void:
	room = true
	width = ROOM_W
	floor_y = main_floor
	solids.append(Rect2(0, 0, M, ZH))
	solids.append(Rect2(ROOM_W - M, 0, M, ZH))
	solids.append(Rect2(M, 0, ROOM_W - 2.0 * M, ceil_y))


func _z15() -> void:  # Low hall (ceiling 3 modules over the floor), a 48 pt pit, spikes, a drop.
	_room(336.0, 480.0)
	_floor(M, 576, 480)
	_floor(624, 960, 480)
	_floor(1008, ROOM_W - M, 480)   # the drop tile 960–1008 is the only floor there
	_spikes(816, 2, 480.0)
	_drop(960, 0.30, 480.0)
	_door(1152, 480.0)
	spawn = Vector2(120, 480)


func _z16() -> void:  # Two floors: the lowest floor at 576 (12 modules, the lowest the reference uses), a shelf, a spring.
	_room(M, 576.0)
	_floor(M, ROOM_W - M, 576)
	solids.append(Rect2(M, 432, 576, M))
	_spikes(912, 2, 576.0)
	var sp := Spring.new()
	sp.position = Vector2(720, 576)
	nodes.append(sp)
	_door(144, 432.0)
	spawn = Vector2(1152, 576)


func _z17() -> void:  # A carrier over a bottomless pit, then a chase wave at run speed.
	_room(192.0, 528.0)
	_floor(M, 336, 528)
	var b := MovingBlock.new()
	b.block_rect = Rect2(336, 528, 96, 24)
	b.loop = true
	b.crush = false
	b.trigger_rect = Rect2(M, 192, 288, 336)
	b.steps = [{"wait": 0.3, "to": Vector2(288, 0), "time": 288.0 / 120.0},
		{"wait": 0.3, "to": Vector2.ZERO, "time": 288.0 / 120.0}]
	nodes.append(b)
	var w := CollapseWave.new()
	w.strip_rect = Rect2(720, 528, 384, ZH - 528)
	w.tile_width = M
	w.interval = M / run
	w.first_delay = 0.25
	w.trigger_rect = Rect2(720, 480, 8, 48)
	nodes.append(w)
	_floor(1104, ROOM_W - M, 528)
	_door(1176, 528.0)
	spawn = Vector2(120, 528)


func _z18() -> void:  # A high shelf, a 288 pt drop to the floor, a 96 pt bottomless pit.
	_room(M, 576.0)
	solids.append(Rect2(M, 288, 480, M))
	_floor(M, 816, 576)
	_floor(912, ROOM_W - M, 576)
	_door(1152, 576.0)
	spawn = Vector2(96, 288)


## Level 1-style collapse in the production look (Bright Hills terrain, hills, official Nib and door).
## One seamless floor at 480 pt; two segments are CollapsingFloor pieces drawn exactly like the
## terrain, with no tell (no cracks, no shake, no marks). Each drops the moment Nib comes close
## (proximity zone), leaving a real 96 pt hole: support collision goes on the drop frame and there is
## no solid under it, so a player who keeps running falls and dies off the bottom. Open sky, no walls
## on screen (the room edges are 8 pt outside the view; RectTerrain adds invisible side walls).
func _z19() -> void:
	room = true
	clean = true
	width = ROOM_W
	floor_y = 480.0
	var holes := [Vector2(432, 0.26), Vector2(864, 0.22)]   # x, lead time (s) before a running Nib arrives
	var x0 := 0.0
	for h: Vector2 in holes:
		_floor(x0, h.x, 480)
		x0 = h.x + 2.0 * M
	_floor(x0, ROOM_W, 480)
	for h: Vector2 in holes:
		var c := CollapsingFloor.new()
		c.segment_rect = Rect2(h.x, 480, 2.0 * M, ZH - 480)
		var tx := h.x - h.y * run - 12.0          # Nib's collider front reaches tx → the floor goes
		c.trigger_rect = Rect2(tx, 480 - 96, 8, 96)
		c.shake_time = 0.0
		c.memory_mark = false
		nodes.append(c)
	_door(1176, 480.0)
	spawn = Vector2(120, 480)
