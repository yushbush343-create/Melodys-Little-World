extends Node3D
## A visit to one of the 20 islands. The home stays loaded and saved as it is,
## only hidden, so nothing done out here can touch a room.
const Town := preload("res://play/town_data.gd")
const Atelier := preload("res://scene/atelier_actor.gd")
const Moves := preload("res://scene/atelier_moves.gd")
const Things := preload("res://play/things.gd")
const Party := preload("res://play/party.gd")
const Fest := preload("res://play/festival_data.gd")
const DAILY := 6 # finds hidden on an island each day
const HOMES := [[2.4,-.6],[-2.9,.6],[3.3,1.6]]
const LASTS := {"squash":1.9,"pop":3.2,"spin":2.8,"tip":2.8,"launch":3.6,"ring":2.8}
# How far each lid or door opens: a turn in degrees, or a jump up.
const OPENS := {"out":Vector3(0,-105,0),"letterattic_trunk":Vector3(-70,0,0),"cafe_dome":Vector3(-72,0,0),"bakery_oven":Vector3(82,0,0),"station_booth":Vector3(0,-95,0),"post_parcels":Vector3(-80,0,0),"forest_door":Vector3(0,-105,0)}
const STORIES := ["Once a cloud came down to borrow a cup of rain. It still owes us","There was a bun who planted a button. It grew a coat","The moon lost a slipper. If you find it, it is size enormous","A snail set off to see the sea. He sends a card from every leaf",
	"Two socks fell in love and were never lonely in the wash again","A star tried to be a lamp for one night. The moths wrote it poems","The littlest boat was too shy to float, so the sea came up to say hello","Somebody taught an echo to say thank you first"]
const SKY := "shader_type spatial;render_mode unshaded,cull_front,fog_disabled;uniform vec3 high:source_color;uniform vec3 low:source_color;varying float up;void vertex(){up=normalize(VERTEX).y;}void fragment(){ALBEDO=mix(low,high,smoothstep(-.35,.55,up));}"

var play # playground
var here := ""
var folk:Array[Dictionary]=[] # neighbors out and about
var spots:Array[Dictionary]=[]
var treasure:Array[Dictionary]=[]
var riding := {}
var _home := {} # what to put back when the visit ends
var _waiting:Array = [] # neighbors still to load
var _asked := ""
var _kept:Array[Resource]=[]
var _bubble:Array = [] # [panel, name, words]
var _speaker := {}
var _said := 0.
var _chat := 6.
var _clouds:Node3D
var _sky:ShaderMaterial
var _sails:Node3D
var sign_post:Node3D # tap it to work here
var _post_at := Vector2.ZERO
var _clock := 0.
var _about := {}
var _rows:Array=[] # the spots, and the festival's big thing

func on()->bool:return not here.is_empty()
func secret()->bool:return Town.Magic.ROOMS.has(here) or play.story.here()
## The door back, on the side of the room with the most space.
func _way_out()->Array:
	var p:Vector2=play.life._clearing(Vector2(3.4,-3.3),.7,about().spots)
	return [["out","Tiny door","Go back out","pop",p.x,p.y,-28.,1.1,.5,"star","ta_da",{}]]
func about()->Dictionary:return _about if on() else {}
func _room()->Node3D:return play.main.room
func _flat(v:Vector3)->Vector2:return Vector2(v.x,v.z)

# --- coming and going ------------------------------------------------------
## A festival can be asked for on any day. On its own day it is simply there.
func visit(id:String,fest:="")->bool:
	if Town.about(id).is_empty() or play.main.editing or play.main.house_view:return false
	if on():_clear()
	else:_pack()
	here=id
	var today:String=Fest.today()
	if fest.is_empty() and today!="" and Fest.DAYS[today][2]==id:fest=today
	play.life.fest=fest
	_about={"weather":"clear"}.merged(Town.about(id),true) if secret() else Town.about(id).duplicate()
	if play.story.here() and play.story.now()=="":_about.weather="petals"
	if fest!="":_about.merge({"weather":Fest.DAYS[fest][8],"hour":Fest.DAYS[fest][9]},true)
	var room:=_room()
	room.unperch()
	room._cancel_performance()
	var none:Array[Rect2]=[]
	room.set_dynamic_blocks(none)
	room._static_blocks.clear()
	room.set_room_margin(Town.SIZE)
	room.place(Vector2(1.,3.),PI)
	room.set_dynamic_blocks(Town.blocks(id))
	_rows=about().spots+(_way_out() if secret() else play.life.extra_spots())
	_post_at=Vector2.INF if secret() else play.life.sign_spot(_rows)
	play.magic.plan(_rows if secret() else _rows+[["sign","","","",_post_at.x,_post_at.y,0.,.6,.6,"","",{}]])
	fence()
	play.main.placement.footprint=Rect2(-3.4,-2.48,6.8,4.96).grow(Town.SIZE)
	var rig:Camera3D=play.main.rig
	rig.open_air=true
	rig.room_margin=Town.SIZE
	_build()
	play.main._set_view("third")
	var ahead:=PI
	for r in _rows:
		if r[0]=="fair":ahead=atan2(r[4]-1.,r[5]-3.)+.34 # the festival is the first thing seen, beside her
	play.hero().rotation.y=ahead
	rig.look_along(ahead)
	play.main._refresh_world_ui()
	play.refresh()
	if secret():pass
	elif id not in play.store.data.places:
		play.store.data.places.append(id)
		play.earn(3,"travel")
	else:play.earn(0,"travel")
	play.store.dirty=true
	if not secret():play.life.note("visit",id)
	play.say(about().words if fest=="" else "%s. %s"%[Fest.DAYS[fest][0],Fest.DAYS[fest][3]])
	play.changed.emit()
	return true

## Where she cannot walk: the island's things, the festival, the sign and the cafe corners.
func fence()->void:
	var all:Array[Rect2]=[]
	all.append_array(Town.blocks(here))
	for r in _rows:
		if r[0]=="fair":all.append(Rect2(r[4]-r[7]*.5,r[5]-r[8]*.5,r[7],r[8]))
	for p in [_post_at,play.magic.door_at]:
		if p!=Vector2.INF:all.append(Rect2(p-Vector2(.28,.1),Vector2(.56,.2)))
	all.append_array(play.life.decor_blocks())
	_room().set_dynamic_blocks(all)

func _pack()->void:
	var main:Node=play.main
	var room:=_room()
	room.unperch()
	_home={"static":room._static_blocks.duplicate(),"dynamic":room._dynamic.duplicate(),"foot":main.placement.footprint,"margin":main.rig.room_margin,"view":main.rig.view_name,"pose":room.get_character().transform,"hidden":[]}
	for c in room.get_children():
		if c is Node3D and c!=room.get_character() and not c is Light3D and c.visible:
			c.hide()
			_home.hidden.append(c)

func leave()->void:
	if not on():return
	_clear()
	here=""
	play.life.fest=""
	var main:Node=play.main
	var room:=_room()
	room.unperch()
	room._cancel_performance()
	room._clear_route()
	room.get_character().transform=_home.pose
	room._static_blocks.assign(_home.static)
	room._dynamic.assign(_home.dynamic)
	room.set_room_margin(_home.margin)
	main.placement.footprint=_home.foot
	for c in _home.hidden:
		if is_instance_valid(c):c.show()
	main.rig.open_air=false
	main.rig.room_margin=_home.margin
	main._refresh_camera_obstacles()
	main._set_view(_home.view if _home.view!="free" else "dollhouse")
	_home={}
	main._refresh_world_ui()
	play.refresh()
	play.changed.emit()

func _clear()->void:
	if play.main.hud.play_pad:play.main.hud.play_pad.dismiss()
	play.magic.stop()
	play.magic.glimmers.clear()
	play.story.stop()
	riding={}
	if not _asked.is_empty():ResourceLoader.load_threaded_get(_asked) # a load that was started must be collected
	_asked=""
	_waiting=[]
	for c in get_children():
		remove_child(c)
		c.queue_free()
	folk.clear()
	spots.clear()
	treasure.clear()
	play.life.bits.clear()
	sign_post=null
	_kept.clear()
	_speaker={}
	_sails=null
	if not _bubble.is_empty():_bubble[0].queue_free()
	_bubble=[]

func _exit_tree()->void:
	if not _asked.is_empty():ResourceLoader.load_threaded_get(_asked)

# --- building the island ---------------------------------------------------
func _build()->void:
	position=_room().global_position+Vector3(0,_room().FLOOR_Y,0)
	var island:Node3D=play.piece(("secret_" if secret() else "place_")+here)
	add_child(island)
	_sails=island.find_child("Move",true,false)
	var dome:=MeshInstance3D.new()
	var ball:=SphereMesh.new()
	ball.radius=36.
	ball.height=72.
	dome.mesh=ball
	_sky=ShaderMaterial.new()
	_sky.shader=Shader.new()
	_sky.shader.code=SKY
	dome.material_override=_sky
	dome.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(dome)
	_clouds=Node3D.new()
	add_child(_clouds)
	for i in 11:
		var c:Node3D=play.piece("thing_cloud")
		var a:=TAU*i/11.
		c.position=Vector3(sin(a)*(12.+2.*(i%3)),-2.6+.9*(i%4),cos(a)*(12.+2.*(i%3)))
		c.scale=Vector3.ONE*(2.6+.7*(i%3))
		_clouds.add_child(c)
	var boxes:Array[AABB]=[]
	for r in Town.blocks(here).slice(0,1):boxes.append(AABB(global_position+Vector3(r.position.x,0,r.position.y),Vector3(r.size.x,3.2,r.size.y)))
	for row in _rows:
		var node:Node3D=play.piece("spot_fair_"+play.life.fest if row[0]=="fair" else ("nook_out" if row[0]=="out" else ("nook_%s_%s" if secret() else "spot_%s_%s")%[here,row[0]]))
		node.position=Vector3(row[4],0,row[5])
		node.rotation.y=deg_to_rad(row[6])
		add_child(node)
		var s:={"row":row,"node":node,"home":node.transform,"seat":node.find_child("Seat",true,false),"t":-1.,"go":0.,"phase":0.,"parts":{}}
		for part:Node3D in node.find_children("*","Node3D",true,false):
			if part.name=="Move" or str(part.name).left(1) in ["N","C"] and str(part.name).substr(1).is_valid_int():s.parts[str(part.name)]=[part,part.transform]
		spots.append(s)
		if row[7]>0.:boxes.append(_bounds(node))
	play.main.rig.set_obstacle_boxes(boxes)
	if not secret():
		sign_post=play.piece("tool_jobsign")
		sign_post.position=Vector3(_post_at.x,0,_post_at.y)
		sign_post.rotation.y=.25
		add_child(sign_post)
	play.life.decorate()
	if not secret():_hide_treasure()
	play.life.scatter()
	play.magic.build()
	play.story.build()
	var me:=str(_room().get_character_design().get("model",""))
	_waiting=Town.neighbors(here).filter(func(id):return id!=me)
	_bubble=Party.make_bubble(play)
	_chat=6.
	shine()

static func _bounds(node:Node3D)->AABB:
	var box:=AABB()
	for m:MeshInstance3D in node.find_children("*","MeshInstance3D",true,false):
		var b:=m.global_transform*m.get_aabb()
		box=b if box.size==Vector3.ZERO else box.merge(b)
	return box

## Colours the sky for the hour. Called with every change of light.
func shine()->void:
	if _sky==null or not on():return
	var hour:String=play.hour_name()
	for i in 2:
		var c:=Color(about().sky[i])
		if hour!=about().get("hour","day"):c=c.lerp({"day":Color("#cfeafc"),"sunset":Color("#ff9f80"),"night":Color("#1d2350")}[hour],.72 if hour=="night" else .35)
		_sky.set_shader_parameter(["high","low"][i],c)

func _hide_treasure()->void:
	var rng:=RandomNumberGenerator.new()
	rng.seed=hash("%s%d"%[here,play.store.data.day])
	var data:Dictionary=play.store.data
	var fresh:=[]
	var known:=[]
	for id in Town.finds(here):(known if data.finds.has(id) else fresh).append(id)
	# The same six all day long: chosen by the day, new ones first.
	if data.hidden.get("day",-1)!=data.day:data.hidden={"day":data.day}
	if not data.hidden.has(here):
		data.hidden[here]=[]
		for bag in [fresh,known]:
			while data.hidden[here].size()<DAILY and not bag.is_empty():
				data.hidden[here].append(bag.pop_at(rng.randi()%bag.size()))
		play.store.dirty=true
	var taken:Array[Vector2]=[]
	for id in data.hidden[here]:
		for tries in 60:
			var p:=Vector2(rng.randf_range(-5.6,5.6),rng.randf_range(-3.6,4.4))
			if not _open(p) or taken.any(func(q):return q.distance_to(p)<1.5) or p.distance_to(Vector2(1.,3.))<1.:continue
			taken.append(p)
			var n:Node3D=play.piece("find_"+id)
			n.position=Vector3(p.x,0,p.y)
			n.rotation.y=rng.randf_range(-.5,.5)
			n.scale=Vector3.ONE*1.5
			add_child(n)
			treasure.append({"id":id,"node":n,"at":p})
			break

func _open(p:Vector2)->bool:
	var room:=_room()
	return Rect2(room.walk_origin,Vector2(room.walk_size-Vector2i.ONE)*room.STEP).has_point(p) and room._free(p,true) and not room._grid.is_point_solid(room._map_cell(p))

# --- touching --------------------------------------------------------------
func _things()->Array:
	var out:=[]
	for f in folk:out.append(["folk",f,f.node.global_position+Vector3(0,.62*play.tall(),0),.42*play.tall(),nick(f.id)])
	for t in treasure:out.append(["find",t,t.node.global_position+Vector3(0,.15,0),.34,Town.find(t.id)[0]])
	for s in spots:out.append(["spot",s,s.node.global_position+Vector3(0,.55,0),maxf(.55,.55*maxf(s.row[7],s.row[8])),s.row[1]])
	if is_instance_valid(sign_post) and sign_post.visible:out.append(["sign",{},sign_post.global_position+Vector3(0,.55,0),.42,"Work here"])
	return out+play.magic.things()+play.story.things()

func tap(origin:Vector3,direction:Vector3)->bool:
	var best:=[]
	var near:=INF
	for t in _things():
		var along:float=(t[2]-origin).dot(direction)
		if along>0. and along-t[3]<near and (origin+direction*along).distance_to(t[2])<t[3]:
			near=along-t[3]
			best=t
	if best.is_empty():return false
	touch(best)
	return true

func touch(t:Array)->void:
	match t[0]:
		"glimmer","tinydoor":play.magic.touch(t)
		"folk":greet(t[1])
		"find":
			if not _room().set_character_target(t[1].node.global_position):pick(t[1])
		"bit":play.story.touch(t[1])
		"spot":
			if not play.story.meet(t[1]):use(t[1])
		"sign":
			var ask:=func():play.main.hud.play_pad.sheet.open("job:"+here)
			if not _room().approach(to_global(Vector3(_post_at.x,0,_post_at.y)),Vector2(.3,.12),0.,ask):ask.call()

## What the Use button would do from where she stands.
func in_reach()->Dictionary:
	var me:Vector3=play.hero().global_position
	var best:={}
	var near:float=play.TOUCH
	for t in _things():
		var away:float=_flat(t[2]-me).length()-(t[3] if t[0]=="spot" else 0.)
		if away<near:
			near=away
			best={"id":"town","thing":t}
	return best

func pick(t:Dictionary)->void:
	if t not in treasure:return
	treasure.erase(t)
	var data:Dictionary=play.store.data
	var first:bool=not data.finds.has(t.id)
	play.store.add(data.finds,t.id)
	if data.hidden.has(here):data.hidden[here].erase(t.id)
	play.store.dirty=true
	var n:Node3D=t.node
	play.burst(n.global_position+Vector3(0,.2,0),"star" if first else "sparkle",18 if first else 8)
	var up:=n.create_tween()
	up.tween_property(n,"position:y",.9*play.tall(),.01 if play.still() else .45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	up.tween_property(n,"scale",Vector3.ONE*.01,.25)
	up.tween_callback(n.queue_free)
	play.main.sound.feedback("pet",true,1.5 if first else 1.2)
	if first:_room().play_emote("ta_da")
	play.say(("New find: %s! " if first else "%s. ")%Town.find(t.id)[0]+Town.find(t.id)[1])
	play.earn(2 if first else 1,"find")
	if first and Town.finds(here).all(func(id):return data.finds.has(id)):
		play.say("Every find in %s! The island is proud of you"%about().name)
		play.earn(20,"island")
	play.changed.emit()

# --- things to use ---------------------------------------------------------
func use(s:Dictionary)->void:
	play.main.sound.feedback("select",true)
	var half:=Vector2(maxf(s.row[7],.1),maxf(s.row[8],.1))*.5
	if s.row[3]=="orbit":half=Vector2.ONE*(float(s.row[11].r)+.35)
	var spot:Vector3=to_global(s.home.origin)
	var arrive:=func():
		if not on() or s not in spots:return
		_room().face_point(spot)
		_start(s)
	if not _room().approach(spot,half,s.row[6],arrive):arrive.call()

func _start(s:Dictionary)->void:
	play.magic.settle(s.node)
	var extra:Dictionary=s.row[11]
	s.t=0.
	if s.row[0]=="out":
		play.main.sound.feedback("pet",true,1.8)
		get_tree().create_timer(.5).timeout.connect(play.magic.go_out)
		return
	s["note"]=0
	if s.row[10].begins_with("seat_") and s.seat:
		riding=s
		_room().perch(s.seat.global_position,s.seat.global_rotation.y,s.row[10].trim_prefix("seat_"))
	elif not _room().play_emote(s.row[10]) and not _room().busy(s.row[10],3.6):_room().play_emote("clap")
	play.burst(s.node.global_position+Vector3(0,.9,0),s.row[9],14)
	play.main.sound.feedback("pet",false,1.2)
	play.earn(0,"use")
	play.life.note("spot",here+"_"+s.row[0])
	if s.row[0]=="fair":play.life.celebrate()
	var once:="treat:%s_%s"%[here,s.row[0]]
	if extra.has("dish") and not play.store.data.counts.has(once):
		play.store.data.counts[once]=1
		play.store.add(play.store.data.pantry,extra.dish)
		play.store.dirty=true
		play.say("Something for the pantry: %s"%Things.DISHES[extra.dish][0])
	elif extra.get("story",false):play.say(STORIES.pick_random())

func _lasts(s:Dictionary)->float:
	if s.row[3]=="notes":return .28*s.row[11].notes.size()+.5
	return 2.7 if s.row[3]=="slide" else LASTS.get(s.row[3],3.)

func _run(s:Dictionary,dt:float)->void:
	var seated:bool=s==riding
	if seated and _room().perched().is_empty(): # she stood up
		riding={}
		seated=false
		s.t=-1.
	if s.t>=0.:s.t+=dt
	var kind:String=s.row[3]
	if s.t>_lasts(s) and (not seated or kind=="slide"):
		s.t=-1.
		if seated:
			_room().unperch()
			riding={}
			play.burst(play.hero().global_position+Vector3(0,.3,0),s.row[9],16)
			_room().play_emote("cheer")
	s.go=move_toward(s.go,1. if s.t>=0. else 0.,dt*1.8)
	if s.go<=0. and s.t<0.:
		if s.get("moved",false): # back exactly as it was
			for p in s.parts.values():
				if kind!="twirl" and kind!="wheel":p[0].transform=p[1]
			if kind!="orbit":s.node.transform=s.home
			s["moved"]=false
		return
	s["moved"]=true
	var t:float=maxf(0.,s.t)
	var go:float=smoothstep(0.,1.,s.go)
	var calm:float=.35 if play.still() else 1.
	var k:float=clampf(t/_lasts(s),0.,1.)
	var swell:=sin(PI*k) # there and back once
	var extra:Dictionary=s.row[11]
	var m:Node3D=s.parts.Move[0] if s.parts.has("Move") else s.node
	var was:Transform3D=s.parts.Move[1] if s.parts.has("Move") else s.home
	var turn:=func(axis:Vector3,angle:float):m.transform=was*Transform3D(Basis(axis,angle),Vector3.ZERO)
	var squish:=func(node:Node3D,rest:Transform3D,by:float):node.transform=rest*Transform3D(Basis.from_scale(Vector3(1.-by*.5,1.+by,1.-by*.5)),Vector3.ZERO)
	match kind:
		"squash":squish.call(m,was,sin(t*11.)*.20*exp(-t*1.5)*calm)
		"boing":squish.call(m,was,-absf(sin(_clock*3.6))*.16*go*calm)
		"twirl":
			s.phase+=dt*1.5*go*calm
			turn.call(Vector3.UP,s.phase)
		"pop":
			var open:=smoothstep(0.,.18,k)*(1.-smoothstep(.8,1.,k))
			var by:Vector3=OPENS.get("out" if s.row[0]=="out" else here+"_"+s.row[0],Vector3.ZERO)*open
			if by!=Vector3.ZERO:m.transform=was*Transform3D(Basis.from_euler(by*PI/180.),Vector3.ZERO)
			else:m.transform=was*Transform3D(Basis.from_euler(Vector3(0,0,sin(t*8.)*.10*open*calm)),Vector3(0,open*(.34+.05*sin(t*9.)*calm),0))
		"swing":turn.call(Vector3.RIGHT,sin(_clock*1.9)*.30*go*calm)
		"spin":turn.call({"x":Vector3.RIGHT,"y":Vector3.UP}.get(extra.get("axis",""),Vector3.BACK),TAU*3.*(1.-pow(1.-k,3.))*(1. if calm==1. else .34))
		"tip":turn.call(Vector3.RIGHT,swell*.62+sin(t*9.)*.05*swell*calm)
		"rock":turn.call(Vector3.RIGHT,sin(_clock*3.4)*.17*go*calm)
		"ring":turn.call(Vector3.BACK,sin(t*8.)*.42*exp(-t*.9)*calm)
		"bob":m.transform=was*Transform3D(Basis.from_euler(Vector3(sin(_clock*1.7)*.07,0,sin(_clock*1.3)*.09)*go*calm),Vector3(0,sin(_clock*2.1)*.05*go*calm,0))
		"lift":m.transform=was.translated(Vector3(sin(_clock*.8)*.12*go*calm,(.5-.5*cos(t*.8))*1.1*go,0))
		"launch":
			m.transform=was.translated(Vector3(sin(k*TAU)*.5*calm,sin(PI*pow(k,.7))*2.3,0)).rotated_local(Vector3.UP,k*TAU*calm)
		"orbit":
			s.phase+=dt*.95*go*calm
			var r:float=extra.r
			s.node.transform=Transform3D(Basis(Vector3.UP,s.phase+PI*.5),s.home.origin+Vector3(sin(s.phase),0,cos(s.phase))*r)
		"shuttle":
			s.phase=t*.9*calm
			s.node.position=s.home.origin+s.home.basis.z*sin(s.phase)*float(extra.r)*go+Vector3(0,absf(sin(t*7.))*.015*calm,0)
		"wheel":
			s.phase+=dt*.42*go*calm
			turn.call(Vector3.BACK,s.phase)
			for i in 6:
				var c:Array=s.parts.get("C%d"%i,[])
				if not c.is_empty():c[0].position=Vector3(0,1.62,0)+(c[1].origin-Vector3(0,1.62,0)).rotated(Vector3.BACK,s.phase)
		"notes":
			var beat:=int(t/.28)
			while s.note<=beat and s.note<extra.notes.size():
				play.main.sound.note(pow(2.,extra.notes[s.note]/12.))
				s["hit"]=extra.notes[s.note]
				s.note+=1
				play.burst(s.node.global_position+Vector3(randf_range(-.4,.4),1.,0),"note",2)
			var bump:=maxf(0.,1.-fmod(t,.28)/.24)*(1. if beat<extra.notes.size() else 0.)*calm
			var bells:Array=s.parts.keys().filter(func(n):return n.begins_with("N"))
			if bells.is_empty():squish.call(m,was,-bump*.10)
			else:
				for n in bells:
					var hit:bool=int(n.substr(1))==posmod(int(s.get("hit",0)),bells.size())
					s.parts[n][0].transform=s.parts[n][1].translated(Vector3(0,(bump if hit else 0.)*.10,0))
		"slide":
			var from:=Vector3(extra.from[0],extra.from[1],extra.from[2])
			var to:=Vector3(extra.to[0],extra.to[1],extra.to[2])
			var down:=smoothstep(.22,.86,k)
			var at:=from.lerp(to,down*down*(2.-down))
			if s.parts.has("Move"):m.transform=was.translated(at-from)
			if seated:_room().perch_to(s.node.to_global(at))
	if kind=="ring" and extra.has("notes"):
		var beat:=int(t/.32)
		while s.note<=beat and s.note<extra.notes.size():
			play.main.sound.note(pow(2.,extra.notes[s.note]/12.))
			s.note+=1
	if seated and kind!="slide" and riding==s:
		_room().perch_to(s.seat.global_position)
		play.hero().rotation.y=s.seat.global_rotation.y

# --- neighbors -------------------------------------------------------------
static func nick(id:String)->String:return Town.NEIGHBORS[id][0]
func points(id:String)->int:return int(play.store.data.bond.get(id,0))
func birthday(id:String)->bool:
	var d:=Time.get_date_dict_from_system()
	return Town.NEIGHBORS[id][4]=="%02d-%02d"%[d.month,d.day]

## True the first time today.
func _today(what:String)->bool:
	if play.store.data.counts.has(what):return false
	play.store.data.counts[what]=1
	play.store.dirty=true
	return true

func grow_closer(id:String,by:int)->void:
	var was:=Town.level(points(id))
	play.store.add(play.store.data.bond,id,by)
	play.store.dirty=true
	var level:=Town.level(points(id))
	if level<=was:return
	play.say("%s: %s!%s"%[nick(id),Town.TITLES[level]," You have mail" if play.life.deliver()>0 else ""])
	if level%3==0:play.store.add(play.store.data.pantry,Town.NEIGHBORS[id][3])
	play.earn(2*level,"friend")

func find_folk(id:String)->Dictionary:
	for f in folk:
		if f.id==id:return f
	return {}

func _load()->void:
	if _waiting.is_empty() or not play.main._loading_model.is_empty() or play.party._state=="load":return
	var id:String=_waiting[0]
	var path:=Atelier.path_for(id)
	if _asked.is_empty():
		if ResourceLoader.load_threaded_request(path)==OK:_asked=path
		else:_waiting.pop_front()
		return
	if ResourceLoader.load_threaded_get_status(path)==ResourceLoader.THREAD_LOAD_IN_PROGRESS:return
	var scene:Resource=ResourceLoader.load_threaded_get(path)
	_asked=""
	_waiting.pop_front()
	if scene==null:return
	_kept.append(scene)
	var n:=Atelier.new()
	add_child(n)
	if not n.setup(id):
		n.queue_free()
		return
	var home:=Vector2(HOMES[folk.size()%3][0],HOMES[folk.size()%3][1])
	for i in 8:
		if _open(home) and home.distance_to(Vector2(1.,3.))>1.8:break
		home=_near(home,2.5)
	for m:MeshInstance3D in n.find_children("*","MeshInstance3D",true,false):
		if m.get_aabb().get_longest_axis_size()<.09:m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF # buttons and stitches
	n.position=Vector3(home.x,0,home.y)
	n.scale=Vector3.ONE*.01
	var f:={"id":id,"node":n,"home":home,"path":[],"clip":"wave","t":0.,"until":2.4,"grow":0.,"mood":Town.HEARTS[Town.NEIGHBORS[id][1]][0],"busy":0.}
	folk.append(f)
	_face(f,play.hero().global_position)
	play.burst(n.global_position+Vector3(0,.5,0),"confetti" if birthday(id) else "star",14)
	speak(f,"It's my birthday today! You came!" if birthday(id) else Town.HEARTS[Town.NEIGHBORS[id][1]][2].pick_random())

func _near(p:Vector2,reach:float)->Vector2:
	for i in 40:
		var q:=p+Vector2.from_angle(randf()*TAU)*randf()*reach
		if _open(q):return q
	return Vector2(1.,2.2)

func _face(f:Dictionary,world:Vector3)->void:
	var to:Vector3=world-f.node.global_position
	f["yaw"]=atan2(to.x,to.z)

func act(f:Dictionary,clip:String,seconds:=0.)->void:
	f.path=[]
	f.clip=clip
	f.t=0.
	f.until=seconds if seconds>0. else _room()._emote_duration(clip)

func speak(f:Dictionary,words:String)->void:
	if _bubble.is_empty():return
	_speaker=f
	_said=0.
	_bubble[1].text=nick(f.id)
	_bubble[2].text=words
	_bubble[0].modulate.a=0.
	_bubble[0].show()

## Standing between the camera and her, or right against the lens.
func _in_the_way(n:Node3D)->bool:
	var eye:=get_viewport().get_camera_3d()
	if eye==null:return false
	var a:=eye.global_position
	var b:Vector3=play.hero().global_position+Vector3(0,.55,0)
	var body:=n.global_position+Vector3(0,.5*play.tall(),0)
	var near:=Geometry3D.get_closest_point_to_segment(body,a,b)
	return near.distance_to(body)<.5*play.tall() and near.distance_to(b)>.75*play.tall()

func _live(f:Dictionary,dt:float)->void:
	var n:Node3D=f.node
	f.grow=clampf(f.grow+dt*(-5. if _in_the_way(n) else 2.2),0.,1.)
	n.scale=Vector3.ONE*play.tall()*maxf(.01,smoothstep(0.,1.,f.grow))
	f.busy=maxf(0.,f.busy-dt)
	f.t+=dt
	var speed:=0.
	if not f.path.is_empty():
		var at:=_flat(n.position)
		var to:Vector2=f.path[0]
		var next:=at.move_toward(to,dt*.62)
		var crowd:=[_flat(play.hero().position)]
		for other in folk:
			if other!=f:crowd.append(_flat(other.node.position))
		if crowd.any(func(c):return c.distance_to(next)<.62*play.tall() and c.distance_to(next)<c.distance_to(at)):f.path=[]
		else:
			f["yaw"]=atan2(to.x-at.x,to.y-at.y)
			n.position=Vector3(next.x,0,next.y)
			speed=.62/play.tall()
			if next.distance_to(to)<.02:f.path.remove_at(0)
		if f.path.is_empty():f.until=0.
	elif f.t>f.until:_next(f)
	n.rotation.y=lerp_angle(n.rotation.y,f.get("yaw",n.rotation.y),1.-exp(-dt*7.))
	n.animate("walk" if speed>0. else f.clip,dt,speed,0.,f.t,f.mood,play.still())

## Something new to do: a stroll, a small show, or their own way of standing.
func _next(f:Dictionary)->void:
	var gap:=_flat(play.hero().position-f.node.position).length()
	if gap<1.7*play.tall():_face(f,play.hero().global_position)
	var dice:=randf()
	if dice<.42 and f.busy<=0. and gap>1.1*play.tall():
		var to:=_near(f.home,2.1)
		if _room()._dynamic_line_free(_flat(f.node.position),to):
			f.path=[to]
			f.t=0.
			return
	var heart:Array=Town.HEARTS[Town.NEIGHBORS[f.id][1]]
	if dice>.72:act(f,Moves.EMOTES.keys().pick_random() if dice>.93 else ["ta_da","wave","giggle","twirl","stretch","hop","dance"].pick_random())
	else:act(f,"idle_"+heart[1].pick_random(),randf_range(3.5,6.5))

## She walks over, they say hello, and the card shows what to do together.
func greet(f:Dictionary)->void:
	f.path=[]
	f.busy=12.
	act(f,"idle_look_around",4.)
	var arrive:=func():
		if f not in folk:return
		_room().face_point(f.node.global_position)
		_face(f,play.hero().global_position)
		act(f,"wave")
		_room().play_emote("wave")
		if _today("met:"+f.id):
			grow_closer(f.id,1)
			play.earn(1,"talk")
		if not play.life.met(f.id):speak(f,_news(f.id))
		play.main.sound.feedback("pet",true,1.3)
		play.main.hud.play_pad.show_neighbor(f.id)
	var gap:=_flat(play.hero().position-f.node.position).length()
	if gap<1.25*play.tall() or not _room().approach(f.node.global_position,Vector2.ONE*.05,0.,arrive):arrive.call()

## What is on their mind: the festival first, then a warm hello.
func _news(id:String)->String:
	return Fest.DAYS[play.life.fest][12].pick_random() if play.life.fest!="" and randf()<.7 else Town.HEARTS[Town.NEIGHBORS[id][1]][2].pick_random()

func chat(id:String)->void:
	var f:=find_folk(id)
	if f.is_empty():return
	var who:Array=Town.NEIGHBORS[id]
	var lines:Array=who[5]+Town.HEARTS[who[1]][5]
	if Town.level(points(id))>=6 and randf()<.4:lines=[who[6]]
	f["line"]=(int(f.get("line",randi()%lines.size()))+1)%lines.size()
	_face(f,play.hero().global_position)
	act(f,["giggle","nod_yes","think","heart_hands","wink","curious"].pick_random())
	f.busy=10.
	speak(f,lines[f.line])
	_room().play_emote(["nod_yes","giggle","surprised","heart_hands"].pick_random())
	if _today("chat:"+id):grow_closer(id,1)
	play.main.hud.play_pad.show_neighbor(id)

## The same dance, side by side.
func together(id:String)->void:
	var f:=find_folk(id)
	if f.is_empty():return
	var move:String=["dance","twirl","jumping_jacks","disco","happy_feet","hop","clap","group_hug"].pick_random()
	_face(f,play.hero().global_position)
	act(f,move)
	f.busy=10.
	_room().play_emote(move)
	play.burst((f.node.global_position+play.hero().global_position)*.5+Vector3(0,.9*play.tall(),0),"note",16)
	speak(f,["Follow me!","One, two, wiggle!","We should be famous","Again! Again!"].pick_random())
	if _today("play:"+id):grow_closer(id,2)

## One gift a day: a favourite counts most, and twice on a birthday.
func gift(id:String,dish:String)->bool:
	var f:=find_folk(id)
	var made:Dictionary=play.shop.item(dish) # "made:3" is the fourth thing on the shelf
	if f.is_empty() or made.is_empty() and int(play.store.data.pantry.get(dish,0))<1:return false
	if not _today("gift:"+id):
		play.say("%s is still enjoying the last one"%nick(id))
		return false
	if made.is_empty():play.store.add(play.store.data.pantry,dish,-1)
	else:play.store.data.made.erase(made)
	var who:Array=Town.NEIGHBORS[id]
	var loved:bool=who[3]==dish or not made.is_empty() and play.shop.Craft.stars(made)==3
	_face(f,play.hero().global_position)
	act(f,"open_gift" if not loved else "group_hug")
	f.busy=10.
	_room().play_emote("give_gift")
	speak(f,Town.HEARTS[who[1]][3 if loved else 4].pick_random())
	play.burst(f.node.global_position+Vector3(0,play.tall(),0),"heart",24 if loved else 10)
	if who[3]==dish and id not in play.store.data.tastes:play.store.data.tastes.append(id)
	grow_closer(id,(5 if loved else 2)*(2 if birthday(id) else 1))
	play.earn(2 if loved else 1,"gift")
	return true

# --- every frame -----------------------------------------------------------
func _process(dt:float)->void:
	if not on():return
	dt=minf(dt,.1)
	_clock+=dt
	_load()
	if not play.still():
		_clouds.rotation.y+=dt*.008
		if _sails:_sails.rotation.z+=dt*.5
	for s in spots:_run(s,dt)
	for f in folk:_live(f,dt)
	var me:=_flat(play.hero().position)
	play.magic.near(play.hero().global_position)
	for t in treasure.duplicate():
		t.node.position.y=0. if play.still() else .04+sin(_clock*2.4+t.at.x)*.03
		if t.at.distance_to(me)<.5:pick(t)
	if _bubble.is_empty() or folk.is_empty():return
	_said+=dt
	_chat-=dt
	if _chat<=0.: # they talk among themselves too
		_chat=randf_range(9.,16.)
		var f:Dictionary=folk.pick_random()
		if not _bubble[0].visible and f.busy<=0.:speak(f,_news(f.id) if play.life.fest!="" else Town.HEARTS[Town.NEIGHBORS[f.id][1]][5].pick_random())
	if _said>4.6 or play.main.hud.is_menu_open():_bubble[0].hide()
	if _bubble[0].visible:
		_bubble[0].modulate.a=clampf(minf(_said*4.,(4.5-_said)*3.),0.,1.)
		Party.place_bubble(play,_bubble[0],_speaker.node.global_position+Vector3(0,1.36*play.tall(),0))
