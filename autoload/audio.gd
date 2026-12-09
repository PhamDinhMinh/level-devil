extends Node
## Audio service: Master / Music / SFX buses driven by Settings, pooled SFX players, one music player.

const SFX := {
	"jump": preload("res://audio/sfx/jump.wav"),
	"land": preload("res://audio/sfx/land.wav"),
	"death": preload("res://audio/sfx/death.wav"),
	"respawn": preload("res://audio/sfx/respawn.wav"),
	"door": preload("res://audio/sfx/door.wav"),
	"trap": preload("res://audio/sfx/trap.wav"),
	"spring": preload("res://audio/sfx/spring.wav"),
	"ui_tap": preload("res://audio/sfx/ui_tap.wav"),
	"creak": preload("res://audio/sfx/creak.wav"),
}
const MUSIC_PROTOTYPE := preload("res://audio/music/prototype_loop.wav")
const POOL_SIZE := 8

var _pool: Array[AudioStreamPlayer] = []
var _next := 0
var _music: AudioStreamPlayer
var played_count := {}   ## For tests / debugging.


func _init() -> void:
	PerfTrace.mark("audio_init")


func _ready() -> void:
	var _pt0 := Time.get_ticks_usec()
	_ready_body()
	PerfTrace.span("audio_ready", Time.get_ticks_usec() - _pt0)
	PerfTrace.mark("audio_ready")


func _ready_body() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_bus("Music")
	_ensure_bus("SFX")
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_pool.append(p)
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	add_child(_music)
	var m := MUSIC_PROTOTYPE.duplicate() as AudioStreamWAV
	m.loop_mode = AudioStreamWAV.LOOP_FORWARD
	m.loop_begin = 0
	m.loop_end = int(m.get_length() * m.mix_rate)
	_music.stream = m
	Settings.changed.connect(func(k: String, _v: Variant) -> void:
		if k.begins_with("audio/"):
			apply_settings())
	apply_settings()


func _ensure_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) == -1:
		AudioServer.add_bus()
		var idx := AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, bus_name)
		AudioServer.set_bus_send(idx, "Master")


func apply_settings() -> void:
	var mute_all: bool = Settings.get_value("audio/mute_all")
	_set_bus("Master", Settings.get_value("audio/master_volume"), mute_all)
	_set_bus("Music", Settings.get_value("audio/music_volume"), not Settings.get_value("audio/music"))
	_set_bus("SFX", Settings.get_value("audio/sfx_volume"), not Settings.get_value("audio/sfx"))


func _set_bus(bus_name: String, volume: int, muted: bool) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(volume, 0.001) / 100.0))
	AudioServer.set_bus_mute(idx, muted or volume <= 0)


func bus_state(bus_name: String) -> Dictionary:
	var idx := AudioServer.get_bus_index(bus_name)
	return {"db": AudioServer.get_bus_volume_db(idx), "muted": AudioServer.is_bus_mute(idx)}


func play(sfx_name: String) -> void:
	var s: AudioStream = SFX.get(sfx_name)
	if s == null:
		push_warning("Audio: unknown sfx " + sfx_name)
		return
	played_count[sfx_name] = played_count.get(sfx_name, 0) + 1
	var p := _pool[_next]
	_next = (_next + 1) % POOL_SIZE
	p.stream = s
	p.play()


func play_music() -> void:
	if not _music.playing:
		_music.play()


func stop_music() -> void:
	_music.stop()


## Exit: stop every player and drop its stream so no playback outlives the AudioServer.
func shutdown() -> void:
	for p in _pool + [_music]:
		if is_instance_valid(p):
			p.stop()
			p.stream = null


func _exit_tree() -> void:
	shutdown()
