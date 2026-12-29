extends Node
## Quiet, non-musical, wholly original tactile feedback and a window breeze.
const CLIPS := {
	"pet": preload("res://assets/audio/pet.wav"),
	"place": preload("res://assets/audio/place.wav"),
	"select": preload("res://assets/audio/select.wav"),
	"invalid": preload("res://assets/audio/invalid.wav")
}
const BREEZE = preload("res://assets/audio/breeze.wav")
var _one := AudioStreamPlayer.new()
var _ambient := AudioStreamPlayer.new()
var _enabled := true
var _haptics := false
var _volume := .7
var _paused := false
var _last := -1000
func _ready() -> void:
	add_child(_one)
	_one.max_polyphony = 2
	add_child(_ambient)
	var loop = BREEZE.duplicate()
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_begin = 0
	loop.loop_end = int(loop.get_length()*loop.mix_rate)
	_ambient.stream = loop
	_refresh()
func apply(options: Dictionary) -> void:
	_enabled = bool(options.get("audio",true))
	_haptics = bool(options.get("haptics",false))
	_volume = clampf(float(options.get("volume",.7)),0.,1.)
	if not is_finite(_volume):
		_volume = .7
	if is_inside_tree():
		_refresh()
func is_enabled() -> bool:
	return _enabled and _volume > 0.0
func set_paused(value: bool) -> void:
	_paused = value
	_refresh()
func _refresh() -> void:
	var level := linear_to_db(maxf(_volume*_volume,.0001))
	_one.volume_db = level - 5.
	_ambient.volume_db = level - 13.
	if not is_enabled() or _paused or DisplayServer.get_name()=="headless":
		_one.stop()
		_ambient.stop()
	elif not _ambient.playing:
		_ambient.play()
func feedback(kind: String, vibrate := false) -> void:
	if _paused or not CLIPS.has(kind):
		return
	var now := Time.get_ticks_msec()
	if now-_last < 75:
		return
	_last = now
	if is_enabled() and DisplayServer.get_name()!="headless":
		_one.stream = CLIPS[kind]
		_one.play()
	if _haptics and vibrate and OS.get_name() == "Android":
		Input.vibrate_handheld(23,.22)

func _exit_tree() -> void:
	_one.stop()
	_ambient.stop()
	_one.stream = null
	_ambient.stream = null
