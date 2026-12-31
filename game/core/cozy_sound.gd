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
var _keys: AudioStreamPlayer
var _tap:AudioStreamPlayer
var _running:=false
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
	if _tap:water(0.,_running)
	var level := linear_to_db(maxf(_volume*_volume,.0001))
	_one.volume_db = level - 5.
	_ambient.volume_db = level - 13.
	if not is_enabled() or _paused or DisplayServer.get_name()=="headless":
		_one.stop()
		_ambient.stop()
	elif not _ambient.playing:
		_ambient.play()
# A soft music box pluck, made once: middle C with two quiet overtones.
static func _pluck()->AudioStreamWAV:
	var out:=AudioStreamWAV.new()
	out.format=AudioStreamWAV.FORMAT_16_BITS
	out.mix_rate=22050
	var bytes:=PackedByteArray()
	bytes.resize(22050*2)
	for i in 22050:
		var t:=i/22050.
		var wave:=(sin(TAU*523.25*t)+.35*sin(TAU*1569.75*t)*exp(-t*9.)+.18*sin(TAU*2616.*t)*exp(-t*16.))*exp(-t*4.2)*minf(1.,t*400.)
		bytes.encode_s16(i*2,int(clampf(wave*.5,-1.,1.)*32000.))
	out.data=bytes
	return out

# Running water: soft noise in a loop. A flush is the same water in a hurry.
func water(rush:float,running:=false)->void:
	if DisplayServer.get_name()=="headless":return
	if _tap==null:
		_tap=AudioStreamPlayer.new()
		var hiss:=AudioStreamWAV.new()
		hiss.format=AudioStreamWAV.FORMAT_16_BITS
		hiss.mix_rate=22050
		var raw:=PackedByteArray()
		raw.resize(44100*2)
		var low:=0.
		var slow:=0.
		for i in 44100:
			low=lerpf(low,randf_range(-1.,1.),.35)
			slow=lerpf(slow,low,.04)
			# The ends are quiet so the loop has no click.
			raw.encode_s16(i*2,int(clampf((low-slow)*.55*minf(1.,minf(i,44099-i)/900.+.35),-1.,1.)*30000.))
		hiss.data=raw
		hiss.loop_mode=AudioStreamWAV.LOOP_FORWARD
		hiss.loop_end=44100
		_tap.stream=hiss
		add_child(_tap)
	if rush<=0.:_running=running
	var want:=(rush>0. or _running) and not _paused and is_enabled()
	if want and not _tap.playing:_tap.play()
	if not want:_tap.stop()
	_tap.volume_db=_one.volume_db-(4. if rush>0. else 15.)
	if rush>0.:
		var fall:=create_tween()
		fall.tween_property(_tap,"volume_db",_one.volume_db-(15. if _running else 45.),2.6)
		fall.tween_callback(func():
			if not _running:_tap.stop())

func note(pitch:float)->void:
	if _paused or not is_enabled() or DisplayServer.get_name()=="headless":return
	if _keys==null:
		_keys=AudioStreamPlayer.new()
		_keys.stream=_pluck()
		_keys.max_polyphony=6
		add_child(_keys)
	_keys.volume_db=_one.volume_db+4.
	_keys.pitch_scale=clampf(pitch,.25,4.)
	_keys.play()

func feedback(kind: String, vibrate := false, pitch := 1.) -> void:
	if _paused or not CLIPS.has(kind):
		return
	var now := Time.get_ticks_msec()
	if now-_last < 75:
		return
	_last = now
	if is_enabled() and DisplayServer.get_name()!="headless":
		_one.stream = CLIPS[kind]
		_one.pitch_scale=clampf(pitch,.5,2.5)
		_one.play()
	if _haptics and vibrate and OS.get_name() == "Android":
		Input.vibrate_handheld(23,.22)

func _exit_tree() -> void:
	_one.stop()
	_ambient.stop()
	if _tap:_tap.stop()
	_one.stream = null
	_ambient.stream = null
