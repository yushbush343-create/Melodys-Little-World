extends Node3D
## The sleepy garden: who is awake, what the sleeping one needs next, the lost
## pieces in the grass, and the moment when two eyes open.
const Story := preload("res://play/story_data.gd")
const Things := preload("res://play/things.gd")
const SPARKLE := """shader_type spatial;
render_mode unshaded,blend_add,cull_back,depth_draw_never;
uniform float line;
varying float high;
void vertex(){high=(MODEL_MATRIX*vec4(VERTEX,1.)).y;}
void fragment(){
	float d=abs(high-line);
	ALBEDO=mix(vec3(1.,.72,.85),vec3(1.,.95,.7),smoothstep(.25,.0,d));
	ALPHA=smoothstep(.34,.0,d)*.75;
}"""
var play:Node3D
var bits:Array=[] # {n,node,at}
var waking:={} # {spot,t}
var late:="" # awake in the book, still to open its eyes in the garden
var _zs:={}
var _clock:=0.
var _song:=-1.
var _sung:=0
var _hop:={} # friend: seconds left of a little hop
var _dreamy:=0.

func data()->Dictionary:return play.store.data.story
func here()->bool:return play.town.here==Story.HERE
func woken()->int:return data().woken
func now()->String:return Story.friends()[woken()] if woken()<Story.friends().size() else ""
func awake(id:String)->bool:return Story.friends().find(id)<woken() and id!=late
func dreams()->Array:return Story.friends().slice(0,woken()+1).map(func(id):return Story.CHAPTERS[id][3])
func stars()->int:
	var n:=0
	for id in play.store.data.dreams:n+=play.store.data.dreams[id]
	return n

# --- this chapter's two things to do ------------------------------------------------
func tasks()->Array:return Story.CHAPTERS[now()][2] if now()!="" else []
func got(i:int)->int:
	if i>=tasks().size():return 0
	if tasks()[i][0]!="bits":return int(data().done[i])
	var n:=0
	for k in int(tasks()[i][2]):n+=(int(data().bits)>>k)&1
	return n
func done(i:int)->bool:return got(i)>=int(tasks()[i][2])
func all_done()->bool:return now()!="" and range(tasks().size()).all(func(i):return done(i))

func note(kind:String,what:String)->void:
	for i in tasks().size():
		var t:Array=tasks()[i]
		if t[0]!=kind or t[1]!=what or done(i):continue
		data().done[i]=1
		_ticked(t)
func _ticked(t:Array)->void:
	play.store.dirty=true
	play.main.sound.feedback("pet",true,1.5)
	play.earn(1,"story")
	play.say("%s is ready to dream along"%Story.row(now())[1] if all_done() else "Done: "+t[3].to_lower())

## Everything but the lost pieces can be done from the friend's own page.
func help(i:int,dish:="")->void:
	if done(i):return
	var t:Array=tasks()[i]
	match t[0]:
		"emote":
			if not play.main.room.play_emote(t[1]):play.main.room.play_emote("clap") # not every model knows every move
			note("emote",t[1])
		"spell":
			var s:=spot(now())
			if not s.is_empty():
				play.magic.cast(t[1],{"node":s.node,"parts":play.magic._parts(s.node),"high":0.,"wide":0.,"who":"thing","spot":s})
		"visit":play.town.visit(t[1])
		"snack":
			if not play.store.data.pantry.has(dish):return
			play.store.add(play.store.data.pantry,dish,-1)
			play.main.room.play_emote("give_gift")
			note("snack","")

# --- the garden itself ----------------------------------------------------------------
func spot(id:String)->Dictionary:
	for s in play.town.spots:
		if here() and s.row[0]==id:return s
	return {}
func visit()->bool:return play.town.visit(Story.HERE)

func stop()->void:
	bits.clear()
	_zs.clear()
	_hop.clear()
	waking={}
	_song=-1.

func build()->void:
	stop()
	if not here():return
	for s in play.town.spots:
		if s.row[0]=="out":continue
		_eyes(s,awake(s.row[0]))
	_hide()

func _eyes(s:Dictionary,open:bool)->void:
	for part in ["Asleep","Awake"]:
		var n:Node3D=s.node.get_node_or_null(part)
		if n:n.visible=(part=="Awake")==open
	if open:
		if _zs.has(s.row[0]):_zs[s.row[0]].queue_free()
		_zs.erase(s.row[0])
	elif not _zs.has(s.row[0]):
		var z:=Label3D.new()
		z.text="z"
		z.font_size=96
		z.pixel_size=.0030
		z.outline_size=22
		z.modulate=Color("#8F8AD8")
		z.outline_modulate=Color.WHITE
		z.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		play.town.add_child(z)
		_zs[s.row[0]]=z

func _hide()->void:
	for t in tasks():
		if t[0]!="bits":continue
		var rng:=RandomNumberGenerator.new()
		rng.seed=hash(now())
		var taken:Array[Vector2]=[]
		for n in int(t[2]):
			var p:=Vector2.ZERO
			for tries in 300:
				p=Vector2(rng.randf_range(-5.2,5.2),rng.randf_range(-2.6,4.5))
				if play.town._open(p) and p.distance_to(Vector2(1.,3.))>1.2 and not taken.any(func(q):return q.distance_to(p)<1.4):break
			taken.append(p)
			if (int(data().bits)>>n)&1:continue
			var b:Node3D=play.piece("bit_"+t[1])
			b.position=Vector3(p.x,.04,p.y)
			b.scale=Vector3.ONE*1.25
			b.rotation.y=rng.randf()*TAU
			play.town.add_child(b)
			bits.append({"n":n,"node":b,"at":p})

func things()->Array:return bits.map(func(b):return ["bit",b,b.node.global_position+Vector3(0,.16,0),.32,"Pick it up"])
func touch(b:Dictionary)->void:
	if not play.main.room.set_character_target(Vector3(b.node.global_position.x,play.town.global_position.y,b.node.global_position.z)):pick(b)
func near(me:Vector3)->void:
	for b in bits.duplicate():
		if Vector2(b.node.global_position.x-me.x,b.node.global_position.z-me.z).length()<.5:pick(b)
func pick(b:Dictionary)->void:
	if b not in bits:return
	bits.erase(b)
	data().bits=int(data().bits)|(1<<b.n)
	play.store.dirty=true
	play.burst(b.node.global_position+Vector3(0,.2,0),"sparkle",12)
	b.node.queue_free()
	for i in tasks().size():
		if tasks()[i][0]!="bits":continue
		play.main.sound.note(pow(2.,Story.SONG[got(i)]/12.))
		if done(i):_ticked(tasks()[i])
		else:play.say("%d of %d"%[got(i),tasks()[i][2]])

## Somebody was tapped. True when the friend answers here instead of the usual way.
func meet(s:Dictionary)->bool:
	var id:String=s.row[0]
	if not here() or id=="out":return false
	if awake(id):
		if s.t<0. and s.go<=0.:
			play.say("%s: %s"%[s.row[1],Story.CHAPTERS[id][5].pick_random()])
			if id=="yawn":sing()
		return false
	var open:=func():
		if not here():return
		play.main.room.face_point(s.node.global_position)
		if id==late:rouse(id)
		elif id==now():play.main.hud.play_pad.sheet.open("chapter:"+id)
		else:
			play.main.room.play_emote("tiptoe_peek")
			play.say("%s is fast asleep. %s comes first"%[s.row[1],Story.row(now())[1]])
	if not play.main.room.approach(play.town.to_global(s.home.origin),Vector2(s.row[7],s.row[8])*.5,s.row[6],open):open.call()
	return true

# --- dreams ----------------------------------------------------------------------------------
## A dream is over. Returns the friend it woke, or "".
func dreamed(id:String,got_:int)->String:
	var all:Dictionary=play.store.data.dreams
	var best:int=all.get(id,0)
	all[id]=maxi(best,got_)
	play.store.dirty=true
	play.earn(got_+maxi(0,got_-best),"dream")
	if not all_done() or Story.CHAPTERS[now()][3]!=id:return ""
	late=now()
	play.store.data.story={"woken":woken()+1,"done":[0,0],"bits":0}
	play.earn(10,"story")
	return late

## Two eyes open. In the garden, wherever she was before.
func rouse(id:String)->void:
	if not here() and not visit():return
	var s:=spot(id)
	if s.is_empty() or not waking.is_empty():return
	var begin:=func():
		if not here() or not waking.is_empty() or late!=id:return
		play.main.room.face_point(s.node.global_position)
		play.main.room.play_emote("offer_flower" if id!="yawn" else "group_hug")
		var m:=ShaderMaterial.new()
		m.shader=Shader.new()
		m.shader.code=SPARKLE
		waking={"spot":s,"t":0.,"mat":m,"note":0,"open":false}
		for v:MeshInstance3D in s.node.find_children("*","MeshInstance3D",true,false):v.material_overlay=m
	if not play.main.room.approach(play.town.to_global(s.home.origin),Vector2(s.row[7],s.row[8])*.5,s.row[6],begin):begin.call()

func _wake(dt:float)->void:
	var s:Dictionary=waking.spot
	waking.t+=dt
	var t:float=waking.t
	var high:=4.6 if s.row[0]=="yawn" else 1.5
	waking.mat.set_shader_parameter("line",play.town.global_position.y+lerpf(-.3,high+.4,clampf(t/1.5,0.,1.)))
	if t>.28*waking.note and waking.note<6:
		play.main.sound.note(pow(2.,Story.SONG[waking.note]/12.))
		waking.note+=1
	if t>1.15 and not waking.open:
		waking.open=true
		late=""
		_eyes(s,true)
		_hop[s.row[0]]=1.
		play.burst(s.node.global_position+Vector3(0,high*.6,0),s.row[9],34)
		play.burst(s.node.global_position+Vector3(0,high*.5,0),"heart",14)
		play.say("%s is awake! %d of %d"%[s.row[1],woken(),Story.friends().size()])
		play.main.sound.feedback("pet",true,1.2)
	if t>2.2:
		for v:MeshInstance3D in s.node.find_children("*","MeshInstance3D",true,false):v.material_overlay=null
		waking={}
		play.main.room.play_emote("cheer")
		_clear_bits()
		if woken()>=Story.friends().size():sing()
func _clear_bits()->void:
	for b in bits:b.node.queue_free()
	bits.clear()
	_hide()

## Everyone who is awake, one note each.
func sing()->void:
	_song=0.
	_sung=0

func nap()->void:_dreamy=1.6

func _process(dt:float)->void:
	dt=minf(dt,.1)
	if _dreamy>0.:
		_dreamy-=dt
		if _dreamy<=0. and play.main.room.perched()!="" and not play.main.hud.is_menu_open():play.main.hud.play_pad.show_dream()
	if not here():return
	_clock+=dt
	near(play.hero().global_position)
	for b in bits:
		b.node.position.y=.04 if play.still() else .07+sin(_clock*2.6+b.n)*.035
		if not play.still():b.node.rotation.y+=dt*.9
	if _song>=0.:
		_song+=dt
		if _song>.30*_sung:
			var up:=Story.friends().filter(awake)
			if _sung>=Story.SONG.size() or up.is_empty():_song=-1.
			else:
				play.main.sound.note(pow(2.,Story.SONG[_sung]/12.))
				var id:String=up[_sung%up.size()]
				_hop[id]=1.
				play.burst(spot(id).node.global_position+Vector3(0,1.1,0),"note",3)
				_sung+=1
	if not waking.is_empty():_wake(dt)
	for s in play.town.spots:
		var id:String=s.row[0]
		if id=="out" or s.t>=0. or s.go>0.:continue
		_hop[id]=maxf(0.,_hop.get(id,0.)-dt*1.6)
		if play.still():
			s.node.transform=s.home
			if _zs.has(id):_zs[id].position=s.home.origin+Vector3(.28,1.25 if id!="yawn" else 2.6,.2)
			continue
		var k:float=s.home.origin.x*1.7+s.home.origin.z
		if _zs.has(id):
			# Slow, deep breaths, and the letter that goes with them.
			var b_:=sin(_clock*1.3+k)
			s.node.transform=s.home*Transform3D(Basis.from_scale(Vector3(1.-.010*b_,1.+.022*b_,1.-.010*b_)),Vector3.ZERO)
			var up_:=fposmod(_clock*.38+k,1.)
			var z:Label3D=_zs[id]
			z.position=s.home.origin+Vector3(.22+.14*sin(up_*5.),(1.05 if id!="yawn" else 2.3)+up_*.55,.25 if id!="yawn" else 1.1)
			z.scale=Vector3.ONE*(.5+up_*.8)
			z.modulate.a=minf(up_*5.,(1.-up_)*2.5)
			z.outline_modulate.a=z.modulate.a
		else:
			# Awake: a bob, a lean, and now and then a hop for no reason.
			if randf()<dt*.05:_hop[id]=1.
			var h:float=_hop[id]
			var jump:float=absf(sin(h*PI*2.))*.16*h*(.35 if id=="yawn" else 1.)
			var bob:=sin(_clock*3.1+k)
			var sq:float=.020*bob-.35*jump*sign(sin(h*PI*4.))
			s.node.transform=s.home*Transform3D(Basis.from_euler(Vector3(0,.07*sin(_clock*.9+k),.035*sin(_clock*1.55+k)))*Basis.from_scale(Vector3(1.-sq*.5,1.+sq,1.-sq*.5)),Vector3(0,jump,0))
