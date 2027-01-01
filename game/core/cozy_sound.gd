extends Node
## Quiet, wholly original sound made in code: touches, a window breeze, rain,
## birds, crickets, a small music box, and recorded songs by a tiny band.
signal song_over
const Songs := preload("res://core/songs.gd")
const CLIPS := {
	"pet": preload("res://assets/audio/pet.wav"),
	"place": preload("res://assets/audio/place.wav"),
	"select": preload("res://assets/audio/select.wav"),
	"invalid": preload("res://assets/audio/invalid.wav")
}
const BREEZE = preload("res://assets/audio/breeze.wav")
var _one := AudioStreamPlayer.new()
var _keys: Array[AudioStreamPlayer] = []
var _next_key := 0
var _tap:AudioStreamPlayer
var _running:=false
var _ambient := AudioStreamPlayer.new()
var _enabled := true
var _haptics := false
var _volume := .7
var _paused := false
var _last := -1000
# Music box tunes, written for this game. chords: one root per bar (semitones
# from C) with "m" for minor. tune: [semitones or null for a rest, beats].
const TUNES := {
	"morning":{"name":"Strawberry morning","beat":.40,"bar":4,"chords":["0","9m","5","7","0","9m","5","0"],
		"tune":[[7,1],[4,1],[7,1],[12,1],[9,2],[7,1],[4,1],[5,1],[9,1],[12,1],[9,1],[7,3],[null,1],[7,1],[4,1],[7,1],[12,1],[14,2],[12,1],[9,1],[9,1],[7,1],[5,1],[2,1],[0,3],[null,1]]},
	"moon":{"name":"Little moon waltz","beat":.46,"bar":3,"chords":["0","4m","5","0","9m","2m","7","0"],
		"tune":[[4,2],[7,1],[11,2],[7,1],[9,1],[7,1],[5,1],[4,3],[0,1],[4,1],[9,1],[5,2],[9,1],[7,1],[5,1],[2,1],[0,3]]},
	"rain":{"name":"Tip tap window","beat":.44,"bar":4,"chords":["9m","5","0","7","9m","5","7","0"],
		"tune":[[12,1],[null,1],[9,1],[4,1],[9,1.5],[7,.5],[5,2],[7,1],[null,1],[4,1],[7,1],[2,3],[null,1],[12,1],[null,1],[9,1],[4,1],[9,1],[12,1],[14,2],[11,1],[7,1],[2,1],[5,1],[4,3],[null,1]]},
	"garden":{"name":"Garden steps","beat":.34,"bar":4,"chords":["5","0","7","0","5","0","7","0"],
		"tune":[[9,1],[9,.5],[12,.5],[9,1],[5,1],[7,1],[4,1],[0,2],[2,1],[2,.5],[4,.5],[5,1],[7,1],[4,2],[7,1],[null,1],[9,1],[12,1],[14,1],[12,1],[7,1],[9,1],[7,2],[5,1],[4,1],[2,1],[7,1],[0,3],[null,1]]},
	"tea":{"name":"Two cups, one biscuit","beat":.42,"bar":3,"chords":["5","2m","7","0","5","7","9m","0"],
		"tune":[[9,1],[12,1],[9,1],[14,2],[9,1],[11,1],[7,1],[2,1],[4,3],[9,1],[12,1],[17,1],[14,1],[11,1],[7,1],[12,2],[9,1],[7,2],[null,1]]},
	"glimmer":{"name":"Little glimmers","beat":.40,"bar":4,"chords":["0","9m","5","7","0","9m","5","0"],
		"tune":[[12,1],[16,.5],[19,.5],[16,2],[12,1],[9,.5],[12,.5],[16,2],[17,1],[16,.5],[14,.5],[12,1],[9,1],[11,1],[14,1],[19,2],[16,.5],[19,.5],[24,1],[19,1],[16,1],[12,1],[16,1],[14,.5],[12,.5],[9,1],[17,1],[14,1],[11,.5],[14,.5],[17,1],[12,3],[null,1]]},
	"doorway":{"name":"A very small door","beat":.34,"bar":3,"chords":["0","5","0","7","9m","5","7","0"],
		"tune":[[7,.5],[9,.5],[7,1],[4,1],[9,.5],[12,.5],[9,1],[5,1],[7,.5],[12,.5],[16,1],[12,1],[14,2],[11,1],[12,1],[9,.5],[12,.5],[16,1],[17,1],[14,1],[12,1],[11,.5],[14,.5],[11,1],[7,1],[12,2],[null,1]]},
	"stitch":{"name":"One stitch at a time","beat":.36,"bar":4,"chords":["0","5","0","7","9m","5","7","0"],
		"tune":[[4,.5],[7,.5],[4,.5],[7,.5],[12,1],[7,1],[9,.5],[12,.5],[9,.5],[5,.5],[9,2],[4,.5],[7,.5],[4,.5],[7,.5],[12,1],[14,1],[11,2],[7,1],[null,1],[12,1],[9,1],[16,1],[12,1],[14,.5],[12,.5],[9,1],[5,2],[7,1],[11,1],[14,1],[11,1],[12,3],[null,1]]},
	"market":{"name":"Market morning","beat":.32,"bar":4,"chords":["0","7","9m","5","0","7","5","0"],
		"tune":[[12,1],[7,.5],[7,.5],[9,1],[7,1],[11,1],[14,1],[11,1],[7,1],[12,.5],[14,.5],[16,1],[12,1],[9,1],[9,1.5],[7,.5],[5,2],[12,1],[7,.5],[7,.5],[9,1],[12,1],[14,1],[11,1],[7,2],[9,1],[12,1],[14,1],[17,1],[12,3],[null,1]]}
}
const REST := 7. # quiet seconds between two rounds
var _score: Array = []
var _band := AudioStreamPlayer.new()
var _solo := 0. # seconds the band stays quiet because somebody plays along
var _song := ""
var _song_at := 0.
var _song_i := 0
var _scene := ""
var _rain: AudioStreamPlayer
var _calls: AudioStreamPlayer
var _call_in := 3.
func _ready() -> void:
	add_child(_one)
	_one.max_polyphony = 2
	add_child(_ambient)
	add_child(_band)
	_band.finished.connect(func():
		_song_at=-REST*.5
		song_over.emit())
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
	_play_rain()
	_band.stream_paused=_paused or not is_enabled()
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
		_tap.stream=_hiss()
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

var _noise: AudioStreamWAV
func _hiss()->AudioStreamWAV:
	if _noise:return _noise
	_noise=AudioStreamWAV.new()
	_noise.format=AudioStreamWAV.FORMAT_16_BITS
	_noise.mix_rate=22050
	var raw:=PackedByteArray()
	raw.resize(44100*2)
	var low:=0.
	var slow:=0.
	for i in 44100:
		low=lerpf(low,randf_range(-1.,1.),.35)
		slow=lerpf(slow,low,.04)
		# The ends are quiet so the loop has no click.
		raw.encode_s16(i*2,int(clampf((low-slow)*.55*minf(1.,minf(i,44099-i)/900.+.35),-1.,1.)*30000.))
	_noise.data=raw
	_noise.loop_mode=AudioStreamWAV.LOOP_FORWARD
	_noise.loop_end=44100
	return _noise

# --- outside the window ----------------------------------------------------
## "rain", "birds", "crickets" or "" for quiet.
func set_scene(id:String)->void:
	if id==_scene:return
	_scene=id
	_call_in=2.5
	_play_rain()

func _play_rain()->void:
	if DisplayServer.get_name()=="headless":return
	var want:=_scene=="rain" and is_enabled() and not _paused
	if want and _rain==null:
		_rain=AudioStreamPlayer.new()
		_rain.stream=_hiss()
		_rain.pitch_scale=1.55
		add_child(_rain)
	if _rain==null:return
	_rain.volume_db=_one.volume_db-19.
	if want and not _rain.playing:_rain.play()
	if not want:_rain.stop()

static func _chirp(cricket:bool)->AudioStreamWAV:
	var out:=AudioStreamWAV.new()
	out.format=AudioStreamWAV.FORMAT_16_BITS
	out.mix_rate=22050
	var bytes:=PackedByteArray()
	var length:=15000
	bytes.resize(length*2)
	var phase:=0.
	for i in length:
		var t:=i/22050.
		var wave:=0.
		if cricket: # three soft trills
			var k:=fposmod(t,.22)
			phase+=TAU*3900./22050.
			if t<.66:wave=sin(phase)*sin(PI*clampf(k/.15,0.,1.))*(.5+.5*sin(TAU*46.*t))*.30
		else: # three falling whistles
			var k:=fposmod(t,.19)/.13
			phase+=TAU*lerpf(3100.,2250.,clampf(k,0.,1.))*(1.+.12*floorf(t/.19))/22050.
			if t<.57 and k<1.:wave=sin(phase)*sin(PI*k)*.45
		bytes.encode_s16(i*2,int(wave*30000.))
	out.data=bytes
	return out

func _call_out()->void:
	if _calls==null:
		_calls=AudioStreamPlayer.new()
		add_child(_calls)
	if _calls.get_meta("kind","")!=_scene:
		_calls.set_meta("kind",_scene)
		_calls.stream=_chirp(_scene=="crickets")
	_calls.volume_db=_one.volume_db-(17. if _scene=="birds" else 24.)
	_calls.pitch_scale=randf_range(.88,1.16)
	_calls.play()

# --- music box -------------------------------------------------------------
## One round of a tune as [second, semitone, loudness], in playing order.
static func score(id:String)->Array:
	var t:Dictionary=TUNES[id]
	var out:=[]
	var at:=0.
	for n in t.tune:
		if n[0]!=null:out.append([at*t.beat,int(n[0]),0.])
		at+=n[1]
	for bar in t.chords.size():
		var root:=int(t.chords[bar].trim_suffix("m"))
		var third:=3 if t.chords[bar].ends_with("m") else 4
		if root>6:root-=12
		for b in t.bar:
			out.append([(bar*t.bar+b)*t.beat,root-12 if b==0 else root+([third-12,7-12][(b-1)%2]),-7. if b==0 else -11.])
	out.sort_custom(func(a,b):return a[0]<b[0])
	return out

static func length(id:String)->float:return TUNES[id].chords.size()*TUNES[id].bar*TUNES[id].beat

## "" stops the music box.
func set_tune(id:String)->void:
	if id==_song:return
	_song=id
	_score=score(id) if TUNES.has(id) else []
	_song_at=-1.5
	_song_i=0
	_band.stop()
	_band.stream=null

func _play_song(dt:float)->void:
	_solo=maxf(0.,_solo-dt)
	_song_at=minf(_song_at+dt,0.)
	if _band.stream==null:_band.stream=load("res://assets/audio/songs/%s.ogg"%_song)
	if _band.stream and _song_at>=0. and not _band.playing:_band.play()
	_band.volume_db=move_toward(_band.volume_db,-70. if _solo>0. else _one.volume_db-4.,dt*70.)

func _process(dt:float)->void:
	if _paused or not is_enabled() or DisplayServer.get_name()=="headless":return
	if _scene in ["birds","crickets"]:
		_call_in-=dt
		if _call_in<=0.:
			_call_in=randf_range(5.,13.) if _scene=="birds" else randf_range(2.5,6.)
			_call_out()
	if not Songs.row(_song).is_empty():
		_play_song(dt)
		return
	if _score.is_empty():return
	_song_at+=dt
	while _song_i<_score.size() and _score[_song_i][0]<=_song_at:
		_strike(pow(2.,_score[_song_i][1]/12.),-15.+_score[_song_i][2])
		_song_i+=1
	if _song_at>length(_song)+REST:
		_song_at=0.
		_song_i=0

# Each note keeps its own player, so a new one never bends those still ringing.
func _strike(pitch:float,loud:float)->void:
	if _keys.is_empty():
		var pluck:=_pluck()
		for i in 8:
			_keys.append(AudioStreamPlayer.new())
			_keys[i].stream=pluck
			add_child(_keys[i])
	var key:=_keys[_next_key]
	_next_key=(_next_key+1)%_keys.size()
	key.volume_db=_one.volume_db+loud
	key.pitch_scale=clampf(pitch,.25,4.)
	key.play()

var _throat:AudioStreamPlayer
var _voices:={}

## A pet's own small voice, made from six numbers.
func voice(id:String,spec:Array,pitch:float)->void:
	if _paused or not is_enabled() or DisplayServer.get_name()=="headless":return
	if _throat==null:
		_throat=AudioStreamPlayer.new()
		add_child(_throat)
	if not _voices.has(id):_voices[id]=_pet_call(spec)
	_throat.stream=_voices[id]
	_throat.volume_db=_one.volume_db+3.
	_throat.pitch_scale=pitch*randf_range(.95,1.06)
	_throat.play()

# [start Hz, end Hz, seconds, wobble, buzz, repeats]
static func _pet_call(spec:Array)->AudioStreamWAV:
	var out:=AudioStreamWAV.new()
	out.format=AudioStreamWAV.FORMAT_16_BITS
	out.mix_rate=22050
	var one:=int(spec[2]*22050.)
	var gap:=int(.06*22050.)
	var bytes:=PackedByteArray()
	bytes.resize((one+gap)*int(spec[5])*2)
	var phase:=0.
	for i in one*int(spec[5])+gap*(int(spec[5])-1):
		var j:=i%(one+gap)
		if j>=one:continue
		var k:=j/float(one)
		phase+=TAU*lerpf(spec[0],spec[1],k*k)*(1.+spec[3]*.05*sin(TAU*7.*i/22050.))/22050.
		var soft:=sin(phase)+.30*sin(phase*2.)+.12*sin(phase*3.)
		var rough:=sin(phase)*(.6+.4*sin(phase*.5))+.5*sin(phase*2.+.6*sin(phase))
		bytes.encode_s16(i*2,int(lerpf(soft,rough,clampf(spec[4],0.,1.))*smoothstep(0.,.10,k)*(1.-smoothstep(.45,1.,k))*9500.))
	out.data=bytes
	return out

func note(pitch:float)->void:
	if _paused or not is_enabled() or DisplayServer.get_name()=="headless":return
	_solo=2.5
	_strike(pitch,4.)

## One plucked note of a tune, in half steps, for games that play along.
func strum(half_steps:int,loud:float)->void:
	if _paused or not is_enabled() or DisplayServer.get_name()=="headless":return
	_solo=2.5
	_strike(pow(2.,half_steps/12.),loud)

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
	_band.stream=null
	for p in [_tap,_rain,_calls]+_keys:
		if p:p.stop()
	_one.stream = null
	_ambient.stream = null
