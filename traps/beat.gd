class_name Beat
extends TrapBase
## Batch 06 (reference L27 "Rhythm", docs/research/batch06_l27_measured.md): the level's clock. The first tick comes `first` s after
## Nib has control, then one every `period` s for as long as the life lasts; nothing he does moves it, and every life starts it
## again. What a tick does is up to the pieces that listen to it: BeatSpikes, BeatBlock, ControlRule.beat_with, or any trap
## with fire_with = this and fire_signal = "tick" (fire_count = the n-th tick).
## The only sign is the reference's own: the picture trembles by a few points while the change happens (shake, shake_time).
## It comes with the change, never before it (VTC), and follows the player's Screen Shake and Reduced Motion settings.

signal tick(beat: Beat, n: int)

@export var first := 1.28
@export var period := 1.2
@export var shake := 2.5
@export var shake_time := 0.15
@export var shake_delay := 0.0       ## The trembling waits this long, for pieces that start to move that much after the tick.

var count := 0              ## Ticks so far in this life.
var clock := 0.0            ## Seconds since Nib got control.
var running := false


func _build() -> void:
	def_id = &"beat"


func _restore() -> void:
	count = 0
	clock = 0.0
	running = false


func _physics_process(delta: float) -> void:
	if not running:
		var p := stage_player()
		if p == null or not p.is_active() or not p.input_enabled:
			return
		running = true
	clock += delta
	if clock + 0.0001 < first + count * period:
		return
	count += 1
	if shake_delay > 0.0:
		_after(shake_delay, _tremble)
	else:
		_tremble()
	if state == State.BEFORE:
		fire(null)
	tick.emit(self, count)


func _tremble() -> void:
	var st := stage_node()
	if st and not st.is_shaking():      # a death's or a blast's own shake is stronger and goes on
		st.shake(shake, shake_time)


func _on_trigger(_player: Player) -> void:
	_set_state(State.AFTER)


func can_hurt() -> bool:
	return false
