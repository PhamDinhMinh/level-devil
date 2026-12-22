class_name Beat
extends TrapBase
## Batch 06 (reference L27 "Rhythm", docs/research/batch06_l27_measured.md): the level's clock. The first tick comes `first` s after
## Nib has control, then one every `period` s for as long as the life lasts; nothing he does moves it, and every life starts it
## again. What a tick does is up to the pieces that listen to it: BeatSpikes, BeatBlock, ControlRule.beat_with, or any trap
## with fire_with = this and fire_signal = "tick" (fire_count = the n-th tick).
## The only sign is the reference's own: the things in the room tremble by a few points while the change happens (shake,
## shake_time); the HUD and the buttons stand still. It is a sign of the game, not the Screen Shake effect, so no setting turns it
## off (owner, 2026-12-21). It comes with the change, never before it (VTC); only 027·4 trembles a moment earlier, as the reference
## does (shake_windows; owner, 2026-12-21).

## Batch 06 (Level 030, our own design), off by default: once the trap quick_with has fired, a tick comes every quick_period s (the next one
## quick_period s after it).

signal tick(beat: Beat, n: int)

@export var first := 1.28
@export var period := 1.2
@export var quick_with: NodePath
## Off by default: the clock stands still until that trap fires (a clock in a later part of a long room). quick_with starts it too.
@export var start_with: NodePath
@export var quick_period := 0.9
@export var shake := 2.5
@export var shake_time := 0.15
@export var shake_delay := 0.0       ## The trembling waits this long, for pieces that start to move that much after the tick.
## (start in s from the tick, length in s) for the odd and for the even ticks; a start below 0 trembles before the tick. Used
## instead of shake_delay and shake_time when set.
@export var shake_windows: Array[Vector2] = []

var count := 0              ## Ticks so far in this life.
var clock := 0.0            ## Seconds since Nib got control.
var running := false
var _go := false            ## start_with has fired.
var _quick_at := -1.0       ## Clock time at which quick_with fired (-1 = not yet).
var _quick_n := 0           ## Ticks before that.
var _early := 0             ## The tick whose early trembling has started.


func _build() -> void:
	def_id = &"beat"


func _restore() -> void:
	count = 0
	clock = 0.0
	running = false
	_go = false
	_early = 0
	_quick_at = -1.0
	_quick_n = 0


func _physics_process(delta: float) -> void:
	if not running:
		if not start_with.is_empty() and not _go:
			return
		var p := stage_player()
		if p == null or not p.is_active() or not p.input_enabled:
			return
		running = true
	clock += delta
	var at := first + count * period if _quick_at < 0.0 else _quick_at + (count - _quick_n + 1) * quick_period
	var w := _window(count + 1)
	if w.x < 0.0 and _early <= count and clock + 0.0001 >= at + w.x:
		_early = count + 1
		_tremble(w.y)
	if clock + 0.0001 < at:
		return
	count += 1
	if w.x > 0.0:
		_after(w.x, _tremble.bind(w.y))
	elif w.x == 0.0:
		_tremble(w.y)
	if state == State.BEFORE:
		fire(null)
	tick.emit(self, count)


func _window(n: int) -> Vector2:
	return shake_windows[(n + 1) % 2] if shake_windows.size() == 2 else Vector2(shake_delay, shake_time)


func _tremble(time: float) -> void:
	var st := stage_node()
	if st:
		st.tremble(shake, time)


func _on_trigger(_player: Player) -> void:
	_set_state(State.AFTER)


func can_hurt() -> bool:
	return false


func _connect_chain() -> void:
	super()
	var q := get_node_or_null(quick_with) as TrapBase if not quick_with.is_empty() else null
	if q and not q.triggered.is_connected(_on_quick):
		q.triggered.connect(_on_quick)
	var s := get_node_or_null(start_with) as TrapBase if not start_with.is_empty() else null
	if s:
		s.triggered.connect(func(_t: TrapBase) -> void: _go = true)


func _on_quick(_t: TrapBase) -> void:
	_go = true
	_quick_at = clock
	_quick_n = count


## Ticks this life had before the clock got quicker (0 = it has not, or it was from the start).
func quick_from() -> int:
	return _quick_n
