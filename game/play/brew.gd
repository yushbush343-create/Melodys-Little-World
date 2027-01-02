extends "res://play/hands.gd"
## The mixing table for the little bar, the cafe, the potion corner and the herb
## clinic. Tip three things into the pot, finish by hand, and see what you made.
## At the clinic one of the neighbours hops in first, and three clues on the
## patient say which herbs will help.
const Brew := preload("res://play/brew_data.gd")
const Atelier := preload("res://scene/atelier_actor.gd")
const HOLDS := {"bar":.048,"cafe":.046,"potion":.033,"remedy":.026} # how high one full pour stands
const LINE := .8
const POT := Vector3(0,0,.17)

var station:="bar"
var goal:="" # the recipe to follow, or "" to mix freely
var patient:="" # a neighbour's id, for the clinic
var result:="" # what came out, "" for an oopsie
var phase:="pour" # arrive, look, pour, work, show, cure
var since:=0.
var jars:Array[Dictionary]=[]
var poured:Array=[]
var held:=-1
var amount:=0.
var pot:Node3D
var layers:Array=[]
var stream:MeshInstance3D
var tool_:Node3D
var lid:Node3D
var finger:=Vector2.ZERO
var guest:Node3D
var clues:Array[Dictionary]=[]
var bubbles:Array[Dictionary]=[]
var froth_:Array=[]
var halo:MeshInstance3D
var cup:Node3D
var _kept:Resource
var _guest_request_path:="" # exactly one successful user load request owned by this board
var _way:=""
var _turns:=0.
var _angle:=INF
var _heading:=Vector3.ZERO
var _travel:=0.
var _count:=0
var _hits:=0.
var _foam:=0.
var _good:=0.
var _spill:=0.
var _blend:=0.
var _idle:=0.
var _clip:="wave"

func set_up()->void:
	super()
	if patient.is_empty():return look(Vector3(0,.86,1.08),Vector3(0,.17,-.13))
	var up:=table_height()
	play.main.room.perch(stage.global_position+Vector3(.46,-up,-.82),-.25,"work")
	look(Vector3(0,1.20,1.62),Vector3(0,.33,-.34))

func start()->void:
	pot=holder(POT,true)
	var bowl:=put("tool_brewpot_"+station,POT,.27 if station in ["potion","remedy"] else .22,0.,true)
	bowl.reparent(pot)
	var ids:Array=Brew.SHELF[station].keys()
	var back_:=ceili(ids.size()*.5)
	shape3(BoxMesh.new(),Color("#d99c76"),Vector3(0,.030,-.265),Vector3(.94,.055,.13))
	for i in 12:shape3(ball_mesh(),Color("#fff3ee"),Vector3(-.44+.08*i,.030,-.199),Vector3(.018,.018,.008))
	for i in ids.size():
		var back_row:=i<back_
		var many_:=back_ if back_row else ids.size()-back_
		var k:=(i if back_row else i-back_)-(many_-1)*.5
		var at:=Vector3(k*.103,.058 if back_row else .004,-.262 if back_row else -.130+.035*pow(absf(k)/4.,2.))
		jars.append(_jar(ids[i],at))
	stream=shape3(disc_mesh(),Color.WHITE,Vector3.ZERO,Vector3(.011,.1,.011))
	stream.hide()
	halo=shape3(TorusMesh.new(),Color("#ffd76a"),Vector3.ZERO,Vector3.ONE*.06,true)
	halo.mesh.inner_radius=.86
	halo.hide()
	if patient.is_empty():_go("pour")
	else:_go("arrive")
	_idle=0.

func _jar(id:String,at:Vector3)->Dictionary:
	var d:Array=Brew.SHELF[station][id]
	var n:=holder(at,true)
	n.add_child(_loose("tool_brewjar_"+station,.118))
	var tone:=Color(d[1])
	match station:
		"bar":bit(n,disc_mesh(),tone,Vector3(0,.031,0),Vector3(.066,.056,.066))
		"cafe":bit(n,disc_mesh(),tone,Vector3(0,.038,0),Vector3(.070,.068,.070))
		"potion":bit(n,ball_mesh(),tone,Vector3(0,.032,0),Vector3(.076,.050,.076),true)
	var sign_:=_loose("tool_charm_"+d[2],.064)
	n.add_child(sign_)
	sign_.position=Vector3(0,{"bar":.098,"cafe":.086,"potion":.094,"remedy":.088}[station],.004)
	return {"id":id,"node":n,"home":at,"wiggle":0.}

## A baked piece of this size that is not on the table yet.
func _loose(name_:String,size:float)->Node3D:
	var n:=put(name_,Vector3.ZERO,size,0.,true)
	stage.remove_child(n)
	return n

func _go(next:String)->void:
	phase=next
	since=0.
	match next:
		"arrive":hint="Somebody is hopping up the path"
		"look":hint="Look, listen and feel: tap all three"
		"pour":
			_ask()
			if not patient.is_empty():_glide(Vector3(0,1.0,1.24),Vector3(0,.24,-.24))
		"work":_begin_work()
		"show":_show()
		"cure":_cure()

func _ask()->void:
	var next:=_wanted()
	if not patient.is_empty():hint="Which herb is %s?"%_open_clue()
	elif goal.is_empty():hint="Anything you like: %d more"%(3-poured.size()) if poured.size() else "Hold any jar to tip it in. Pick three"
	else:hint="Hold the %s, let go at the heart"%Brew.SHELF[station][next][0].to_lower()

func _wanted()->String:
	if goal.is_empty():return ""
	for i in Brew.LIST[goal].mix:
		if i not in poured:return i
	return ""
func _open_clue()->String:
	var id:=_wanted()
	return Brew.SHELF.remedy[id][3] if id!="" else ""

func jar_of(id:String)->Dictionary:
	for j in jars:
		if j.id==id:return j
	return {}

# --- fingers ------------------------------------------------------------------------
func feel(where:Vector2)->void:finger=fit().affine_inverse()*where

func _under()->int:
	var best:=-1
	var reach:=34.
	for i in jars.size():
		if jars[i].id in poured:continue
		var far:=screen(jars[i].node.global_position+Vector3(0,.05,0)).distance_to(finger)
		if far<reach:
			reach=far
			best=i
	return best

func touch(p:Vector3)->void:
	_idle=0.
	match phase:
		"look":
			for c in clues:
				if not c.open and screen(c.node.global_position).distance_to(finger)<44.:return _reveal(c)
		"pour":
			if held>=0:return
			var i:=_under()
			if i<0:return
			var id:String=jars[i].id
			var d:Array=Brew.SHELF[station][id]
			if not goal.is_empty() and id not in Brew.LIST[goal].mix:
				jars[i].wiggle=1.
				if patient.is_empty():pop("%s? Not in this one"%d[0],screen(jars[i].node.global_position+Vector3(0,.15,0)),MUTED)
				else:
					pop("%s is %s"%[d[0],d[3]],screen(jars[i].node.global_position+Vector3(0,.15,0)),MUTED)
					marks.append(.55)
					_react("surprised")
				ring_out("select",.7)
				return
			if not patient.is_empty():pop("%s, %s!"%[d[0],d[3]],screen(jars[i].node.global_position+Vector3(0,.15,0)))
			held=i
			amount=0.
			_layer(Brew.tone(station,id))
			ring_out("select",1.2)
		"work":_work_touch(p)

func slide(p:Vector3,by:Vector3)->void:
	_idle=0.
	if phase=="work":_work_slide(p,by)

func let_go(_p:Vector3)->void:
	if phase=="work":_down=false
	if phase!="pour" or held<0:return
	var j:=jars[held]
	held=-1
	if amount<.18: # a change of mind, or only a peek
		layers.pop_back().node.queue_free()
		pop(Brew.SHELF[station][j.id][0],screen(j.node.global_position+Vector3(0,.15,0)),MUTED)
		return
	mark(clampf(1.2-absf(amount-LINE)*3.2,.15,1.),POT+Vector3(0,.30,0))
	poured.append(j.id)
	note([0,4,7][poured.size()-1])
	puff("drop" if station!="remedy" else "crumb",POT+Vector3(0,.22,0),10)
	if poured.size()==3:
		result=Brew.match_(station,poured)
		_go("work")
	else:_ask()

# --- the pot --------------------------------------------------------------------------
func _floor_y()->float:return {"bar":.012,"cafe":.014,"potion":.026,"remedy":.024}[station]
func _wide(y:float)->float:return {"bar":.168,"cafe":.176,"potion":.184,"remedy":.118+(y-.024)*1.05}[station]

func _layer(color:Color)->void:
	var n:=bit(pot,disc_mesh(),color,Vector3.ZERO,Vector3.ONE*.001)
	layers.append({"node":n,"color":color,"amount":0.})

func _fill()->void:
	var y:=_floor_y()
	for l in layers:
		var h:float=maxf(.0008,l.amount*HOLDS[station])
		l.node.position.y=y+h*.5
		l.node.scale=Vector3(_wide(y+h*.6),h,_wide(y+h*.6))
		y+=h
func top()->float:return _floor_y()+layers.reduce(func(a,l):return a+l.amount*HOLDS[station],0.)

func _mixed()->Color:
	if result!="":return Color(Brew.colours(result)[0])
	var c:Color=layers[0].color.lerp(layers[1].color,.5).lerp(layers[2].color,.33)
	return c.lerp(Color("#9a8f7a"),.25) # a proper oopsie is a little bit brown

func tip(j:Dictionary,dt:float)->void:
	var ready_:bool=j.node.position.distance_to(POT+Vector3(.115,.245,0))<.05
	j.node.position=j.node.position.lerp(POT+Vector3(.115,.245+.008*sin(clock*9.),0),1.-exp(-dt*13.))
	j.node.rotation.z=lerpf(j.node.rotation.z,1.9 if ready_ else .2,1.-exp(-dt*11.))
	stream.visible=ready_ and j.node.rotation.z>1.2 and station!="remedy"
	if not ready_ or j.node.rotation.z<=1.2:return
	amount+=dt*.62
	layers[-1].amount=amount
	if station=="remedy":
		_spill-=dt
		if _spill<=0.:
			_spill=.07
			_drop(j)
	else:
		var a:=POT+Vector3(.022,.262,0)
		var low:=top()
		stream.material_override.albedo_color=layers[-1].color
		stream.scale.y=maxf(.01,a.y-low)
		stream.position=Vector3(a.x,(a.y+low)*.5,a.z)
	if amount>=1.15:let_go(Vector3.ZERO)

func _drop(j:Dictionary)->void: # one leaf tumbles in
	var from:=POT+Vector3(.02+rng.randf_range(-.02,.02),.26,rng.randf_range(-.03,.03))
	var n:=shape3(ball_mesh(),Brew.tone(station,j.id).lerp(Color("#7db874"),rng.randf()*.5),from,Vector3(.026,.006,.016))
	n.rotation=Vector3(rng.randf()*3.,rng.randf()*3.,0)
	n.layers=1
	var t:=n.create_tween()
	t.tween_property(n,"position",Vector3(from.x+rng.randf_range(-.03,.03)-.02,top(),from.z),.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(n,"rotation:x",n.rotation.x+5.,.28)
	t.tween_callback(n.queue_free)

# --- by hand ----------------------------------------------------------------------------
func _begin_work()->void:
	_way=Brew.LIST[goal].way if goal!="" else (Brew.LIST[result].way if result!="" else {"bar":"shake","cafe":"froth","potion":"stir","remedy":"grind"}[station])
	stream.hide()
	_count=0
	match _way:
		"shake":
			hint="Shake it! Rub back and forth, fast"
			lid=_loose("tool_brewlid",.222)
			pot.add_child(lid)
			lid.position=Vector3(0,.72,0)
			lid.create_tween().tween_property(lid,"position:y",_rim(),.45).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		"stir":
			hint="Stir round and round"
			tool_=put("tool_spoon",POT+Vector3(.05,.10,0),.30)
		"froth":
			hint="Hold to whisk. Keep the foam at the hearts"
			tool_=put("tool_brewwhisk",POT+Vector3(0,.10,0),.30)
			for i in 14:froth_.append(bit(pot,ball_mesh(),Color("#fffdf8"),Vector3.ZERO,Vector3.ONE*.001))
			for i in 9:
				var a:=PI*(i/8.-.5)
				var h:=Props.sprite("heart",BERRY,.022)
				pot.add_child(h)
				h.position=Vector3(sin(a)*.118,.0,cos(a)*.118)
				h.rotation.y=a
				h.name="Mark%d"%i
		"boil":
			hint="Pop the bubbles before they get away"
			for i in 7:
				var f:=bit(pot,ball_mesh(),Color(["#ffb13d","#ff7d4d","#ffe08a"][i%3]),Vector3(sin(i*.9)*.07,-.004,cos(i*.9)*.07),Vector3(.034,.05,.034),true)
				f.name="Flame%d"%i
			pot.position.y+=.035
		"grind":
			hint="Tap when the ring closes"
			tool_=put("tool_brewpestle",POT+Vector3(0,.12,0),.26)
			halo.show()

func _rim()->float:return {"bar":.184,"cafe":.176,"potion":.144,"remedy":.118}[station]

func _work_touch(p:Vector3)->void:
	match _way:
		"stir":_angle=INF
		"grind":
			if _good<.12:return
			_hits=1.
			_count+=1
			mark(clampf(1.25-absf(_ring())*2.6,.1,1.),POT+Vector3(0,.26,0))
			note(_count*2)
			puff("crumb",POT+Vector3(0,.14,0),6)
			_good=0.
			if _count>=6:_go("show")
		"boil":
			for b in bubbles:
				if b.life>0. and screen(stage.to_global(b.node.position)).distance_to(finger)<30.:
					b.life=-1.
					b.node.hide()
					_hits+=1.
					note(int(_hits)*2)
					puff("star",b.node.position,4)
					return
	if _way=="stir":_work_slide(p,Vector3.ZERO)

func _work_slide(p:Vector3,by:Vector3)->void:
	match _way:
		"shake":
			if since<.5:return
			_travel+=by.length()
			if by.length()>.004:
				if _heading.dot(by)<0. and _travel>.045:
					_count+=1
					_travel=0.
					_blend=minf(1.,_count/13.)
					note([0,2,4,7,9,12][_count%6])
					if _count%3==0:puff("star",pot.position+Vector3(0,.24,0),4)
				_heading=by.normalized()
			pot.position=pot.position.lerp(POT+Vector3(clampf(p.x-POT.x,-.16,.16),.06,clampf(p.z-POT.z,-.12,.12)),.6)
			if _count>=13:
				mark(clampf(1.3-since*.085,.35,1.),POT+Vector3(0,.3,0))
				_go("show")
		"stir":
			var a:=atan2(p.x-POT.x,p.z-POT.z)
			if _angle!=INF:
				var d:=wrapf(a-_angle,-PI,PI)
				if absf(d)<1.6:_turns+=absf(d)
				if absf(d)>.9:_spill+=.08
				if int(_turns/2.1)>_count:
					_count=int(_turns/2.1)
					note([0,4,7,12,7,4][_count%6])
			_angle=a
			_blend=minf(1.,_turns/(TAU*4.))
			if _turns>=TAU*4.:
				mark(clampf(1.-_spill,.3,1.),POT+Vector3(0,.3,0))
				_go("show")

func _ring()->float: # 0 is the very moment to tap
	return 1.-fmod(_good,1.25)
func _work(dt:float)->void:
	match _way:
		"shake":
			if not _down or still:pot.position=pot.position.lerp(POT,1.-exp(-dt*9.))
			if not still:pot.rotation=Vector3(sin(clock*19.)*.14,0,sin(clock*23.)*.16)*(1. if _down and _travel>0. else 0.)
			if since>25.:_finish_kindly()
		"stir":
			var a:=_angle if _angle!=INF else clock
			tool_.position=tool_.position.lerp(POT+Vector3(sin(a)*.045,top()-.02,cos(a)*.045),1.-exp(-dt*16.))
			tool_.rotation=Vector3(cos(a)*.30,0,-sin(a)*.30)
			if since>40.:_finish_kindly()
		"froth":
			_foam=clampf(_foam+dt*(.50 if _down else -.34),0.,1.)
			var inside:=_foam>.55 and _foam<.85
			if inside:_good+=dt
			_blend=minf(1.,_good/2.4)
			if inside and int(_good*3.)>_count:
				_count=int(_good*3.)
				note([0,4,7,9,12,9,7][_count%7])
			var whirl:=.02 if _down and not still else 0.
			tool_.position=POT+Vector3(sin(clock*17.)*whirl,top()-.01,cos(clock*17.)*whirl)
			for i in froth_.size():
				var r:=.066*sqrt(i/14.)
				froth_[i].position=Vector3(sin(i*2.4)*r,top()+_foam*.055,cos(i*2.4)*r)
				froth_[i].scale=Vector3(.066,.010+.075*_foam,.066)*(1.+.05*sin(clock*5.+i))
			for i in 9:pot.get_node("Mark%d"%i).position.y=top()+.70*.055+.022
			if _good>=2.4 or since>22.:
				mark(clampf(1.45-since*.10,.35,1.),POT+Vector3(0,.3,0))
				_go("show")
		"boil":
			_boil(dt)
		"grind":
			_good+=dt
			_hits=maxf(0.,_hits-dt*4.)
			_blend=_count/6.
			var close:=clampf(_ring(),0.,1.)
			halo.position=POT+Vector3(0,_rim()+.012,0)
			halo.scale=Vector3.ONE*(.105+.11*close)
			halo.material_override.albedo_color=Color("#ffd76a") if absf(_ring())>.14 else Color("#ff7d9c")
			tool_.position=POT+Vector3(.015,top()+.085*(1.-sin(PI*minf(1.,_hits))*.95),0)
			tool_.rotation=Vector3(.12,clock*.3,.16)
			if since>30.:_finish_kindly()

func _finish_kindly()->void: # nobody is kept at the table for ever
	marks.append(.5)
	_go("show")

func _boil(dt:float)->void:
	for i in 7:
		var f:Node3D=pot.get_node("Flame%d"%i)
		f.scale=Vector3(.030,.045+.016*sin(clock*9.+i*2.)*(0. if still else 1.),.030)
	_good-=dt
	if _good<=0. and _count<10:
		_good=.62
		_count+=1
		var at:=POT+Vector3(rng.randf_range(-.10,.10),top()+.05,rng.randf_range(-.07,.07))
		var n:=shape3(ball_mesh(),Color(Brew.tone(station,poured[_count%3]).lightened(.35),.72),at,Vector3.ONE*.01)
		n.layers=1
		bubbles.append({"node":n,"life":1.9,"way":rng.randf_range(-.06,.06)})
	_blend=_count/10.
	var alive:=false
	for b in bubbles:
		if b.life<=0.:continue
		b.life-=dt
		alive=true
		var k:float=1.-b.life/1.9
		b.node.position+=Vector3(b.way*dt,dt*.15,0)
		b.node.scale=Vector3.ONE*(.030+.050*minf(1.,k*2.))*(1.+.06*sin(clock*12.))
		if b.life<=0.:b.node.hide()
	if _count>=10 and not alive:
		mark(clampf(.2+_hits/9.,0.,1.),POT+Vector3(0,.3,0))
		_go("show")

# --- and out it comes ------------------------------------------------------------------------
func _show()->void:
	hint=""
	_blend=1.
	halo.hide()
	stream.hide()
	if is_instance_valid(tool_):tool_.queue_free()
	for b in bubbles:b.node.hide()
	var at:=stage.global_position+POT+Vector3(0,.2,0)
	play.burst(at,"star",26)
	var gone:=pot.create_tween()
	gone.tween_property(pot,"scale",Vector3(1.15,.80,1.15),.12)
	gone.tween_property(pot,"scale",Vector3.ONE*.001,.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	gone.tween_callback(pot.hide)
	if result=="":
		# A harmless little cloud with a face, and a hiccup.
		cup=put("magic_cloud",POT+Vector3(0,.10,0),.20)
		play.burst(at,"steam",22)
		marks=[.3]
		ring_out("select",.6)
	else:
		cup=put("dish_"+result,POT+Vector3(0,.004,0),.26)
		ring_out("pet",1.3)
		if not still:play.main.room.perch(play.hero().global_position,play.hero().rotation.y,"boing")
		var fx:Dictionary=Brew.LIST[result].fx
		for i in 7: # a taste of what it will do
			var n:=put("tool_charm_"+fx.charm,POT+Vector3(0,.12,0),.05)
			var a:=TAU*i/7.
			hop(n,POT+Vector3(sin(a)*.30,.03,cos(a)*.20),.30,.75)
			var t:=n.create_tween()
			t.tween_interval(1.1)
			t.tween_property(n,"scale",Vector3.ONE*.001,.3)
	var full:Vector3=cup.scale
	cup.scale=Vector3.ONE*.001
	var t_:=cup.create_tween()
	t_.tween_interval(.28)
	t_.tween_property(cup,"scale",full,.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

# --- the clinic ---------------------------------------------------------------------------------
## The camera leans in over the herbs, and back to see the patient.
func _glide(from:Vector3,to:Vector3)->void:
	if still or not is_inside_tree():return look(from,to)
	var a:=cam.global_transform
	look(from,to)
	var b:=cam.global_transform
	cam.global_transform=a
	create_tween().tween_method(func(k:float):cam.global_transform=a.interpolate_with(b,k),0.,1.,.7).set_trans(Tween.TRANS_SINE)

func _load_guest()->void:
	if not play.main._loading_model.is_empty():return # one model at a time
	if _guest_request_path.is_empty():
		var path:=Atelier.path_for(patient)
		# A same-path request shares the actual load but has its own user token.
		if ResourceLoader.load_threaded_request(path)!=OK:_meet()
		else:_guest_request_path=path
		return
	var at:=ResourceLoader.load_threaded_get_status(_guest_request_path)
	if at==ResourceLoader.THREAD_LOAD_IN_PROGRESS:return
	var path:=_guest_request_path
	_guest_request_path=""
	if at==ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:return _meet()
	_kept=ResourceLoader.load_threaded_get(path)
	if _kept==null:return _meet()
	var stool:=prop("tool_brewstool",Vector3(-.42,-table_height(),-.80),1.)
	stool.scale=Vector3(1.,.55,1.)
	guest=Atelier.new()
	stage.add_child(guest)
	guest.setup(patient)
	guest.scale=Vector3.ONE*play.tall()
	guest.rotation.y=.25
	guest.position=Vector3(-1.5,-table_height(),-.80)
	guest.set_meta("seat",Vector3(-.42,-table_height()+.14,-.78))
	_near_layer(guest)
	hop(guest,Vector3(-.95,-table_height(),-.80),.18,.4,func():hop(guest,guest.get_meta("seat"),.30,.45,_meet))

## Retire only this board's token, not another caller's same-path request.
## Poll on the SceneTree rather than the departing Control or blocking Back.
func _release_guest_request()->void:
	if _guest_request_path.is_empty():return
	var path:=_guest_request_path
	_guest_request_path=""
	_drain_guest_request(get_tree(),path)

static func _drain_guest_request(tree:SceneTree,path:String)->void:
	if tree==null:return
	var status:=ResourceLoader.load_threaded_get_status(path)
	if status==ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		tree.process_frame.connect(func():_drain_guest_request(tree,path),CONNECT_ONE_SHOT)
	elif status!=ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		ResourceLoader.load_threaded_get(path)

func _meet()->void:
	_release_guest_request()
	var d:Dictionary=Brew.LIST[goal]
	if is_instance_valid(guest):
		play.magic.sip(_target(),d.sick,9999.)
		_clip="sniffle"
		play.burst(guest.global_position+Vector3(0,.6,0),"star",8)
	var words:=["Look","Listen","Feel"]
	for i in 3:
		var n:=holder(Vector3(-.42+[-.34,0.,.34][i],[.62,.84,.62][i],-.62),true)
		bit(n,ball_mesh(),Color(1,.96,.98,.30),Vector3.ZERO,Vector3.ONE*.17)
		var sign_:=_loose("tool_charm_"+["lantern","shell","heart"][i],.125)
		n.add_child(sign_)
		sign_.position=Vector3(0,-.045,.02)
		n.scale=Vector3.ONE*.001
		var t:=n.create_tween()
		t.tween_interval(.15*i)
		t.tween_property(n,"scale",Vector3.ONE,.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		clues.append({"node":n,"open":false,"how":words[i],"word":Brew.SHELF.remedy[d.mix[i]][3],"home":n.position})
	_go("look")

func _target()->Dictionary:return play.magic._body(guest,play.tall(),"folk")

func _reveal(c:Dictionary)->void:
	c.open=true
	c.node.hide()
	puff("star",c.node.position,10)
	note([0,4,7][clues.filter(func(x):return x.open).size()-1])
	pop("%s: needs something %s"%[c.how,c.word],screen(c.node.global_position))
	_react(["surprised","shy_blush","pout"][clues.find(c)])
	if clues.all(func(x):return x.open):_go("pour")

func _react(clip:String)->void:
	_clip=clip
	_idle=0.
	if is_instance_valid(guest):guest.set_meta("clip_t",0.)

func _cure()->void:
	hint=""
	_glide(Vector3(0,1.20,1.62),Vector3(0,.33,-.34))
	if not is_instance_valid(guest) or not is_instance_valid(cup):return
	hop(cup,guest.position+Vector3(.06,.46*play.tall(),.34),.35,.6,func():
		if not is_instance_valid(guest):return
		play.magic.settle(guest)
		play.magic.sip(_target(),Brew.LIST[goal].fx,60.)
		play.burst(guest.global_position+Vector3(0,.8,0),"heart",22)
		ring_out("pet",1.4)
		_react("cheer")
		var t:=cup.create_tween()
		t.tween_interval(.4)
		t.tween_property(cup,"scale",Vector3.ONE*.001,.3))

# --- every frame -----------------------------------------------------------------------------------
func work(dt:float)->void:
	if cam==null or stage==null:return
	since+=dt
	_idle+=dt
	if phase=="arrive":
		if guest==null and clues.is_empty():_load_guest()
	if is_instance_valid(guest):
		var t:float=float(guest.get_meta("clip_t",0.))+dt
		guest.set_meta("clip_t",t)
		if t>play.main.room._emote_duration(_clip) and phase in ["look","pour","work"]:
			_clip="sniffle" if _clip!="sniffle" else "pout"
			guest.set_meta("clip_t",0.)
		guest.animate("idle" if phase=="arrive" else _clip,dt,0.,0.,t,"happy" if phase in ["arrive","cure"] else "sad",still)
	for c in clues:
		if not c.open and not still:c.node.position=c.home+Vector3(0,.018*sin(clock*2.4+c.home.x*9.),0)
	var wanted:=_wanted() if patient.is_empty() or _idle>9. else ""
	for i in jars.size():
		var j:=jars[i]
		j.node.visible=phase in ["pour","arrive","look"] or j.node.position.distance_to(j.home)<.02
		if i==held and phase=="pour":
			tip(j,dt)
			continue
		var up:=0.
		if phase=="pour" and held<0 and j.id==wanted:up=.030*absf(sin(clock*4.)) if not still else .02
		j.wiggle=maxf(0.,j.wiggle-dt*2.2)
		j.node.position=j.node.position.lerp(j.home+Vector3(0,up,0),1.-exp(-dt*12.))
		j.node.rotation.z=lerpf(j.node.rotation.z,sin(j.wiggle*22.)*.22*j.wiggle,1.-exp(-dt*12.))
		j.node.scale=Vector3.ONE*(.8 if j.id in poured else 1.)
	if held<0:stream.hide()
	if phase=="pour":
		var w:=jar_of(wanted)
		halo.visible=not w.is_empty() and held<0
		if halo.visible:
			halo.position=w.home+Vector3(0,.004,0)
			halo.scale=Vector3.ONE*(.052+.004*sin(clock*5.))
	if phase=="work":_work(dt)
	for l in layers:l.node.material_override.albedo_color=l.color.lerp(_mixed(),_blend) if layers.size()==3 and poured.size()==3 else l.color
	_fill()
	if phase=="show":
		if is_instance_valid(cup) and not still:cup.rotation.y=sin(since*2.)*.5
		if since>(1.5 if not patient.is_empty() else 1.7):
			if patient.is_empty() and not over:finish_up()
			elif not patient.is_empty():_go("cure")
	elif phase=="cure" and since>3.6 and not over:finish_up()

func meter()->float:
	return -1. if held>=0 else {"shake":_count/13.,"stir":_turns/(TAU*4.),"froth":_good/2.4,"boil":_count/10.,"grind":_count/6.}.get(_way if phase=="work" else "",-1.)

func paint()->void:
	if hint!="":super.paint()
	if phase=="pour" and held>=0:
		bar(Rect2(180,16,240,15),amount/1.15,layers[-1].color)
		shape("heart",Vector2(180+240*LINE/1.15,23),20,BERRY)
		word(Brew.SHELF[station][jars[held].id][0],Vector2(300,46),15,INK)
	# What is in, and what is still to find.
	if phase in ["pour","look"] and held<0:
		var chips:=[]
		for i in 3:
			if not patient.is_empty():
				var c:=clues[i] if i<clues.size() else {}
				if c.is_empty():continue
				var done_:bool=Brew.LIST[goal].mix[i] in poured
				chips.append([c.word if c.open else "?",done_])
			elif goal!="":chips.append([Brew.SHELF[station][Brew.LIST[goal].mix[i]][0],Brew.LIST[goal].mix[i] in poured])
			elif i<poured.size():chips.append([Brew.SHELF[station][poured[i]][0],true])
		var wide:=0.
		for c in chips:
			c.append(FONT.get_string_size(c[0],HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+26.)
			wide+=c[2]+6.
		var x:=300.-wide*.5
		for c in chips:
			box(Rect2(x,8,c[2],26),Color("#ffe3ea") if c[1] else Color(PAPER,.94),13,BERRY if c[1] else PINK,2)
			word(c[0],Vector2(x+c[2]*.5,21),14,BERRY if c[1] else INK)
			x+=c[2]+6.
	if phase=="look" and not patient.is_empty():
		var says:String=Brew.LIST[goal].says
		var w_:=minf(560.,FONT.get_string_size(says,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+36.)
		box(Rect2(300-w_*.5,hint_y-50,w_,30),Color(PAPER,.96),15,PINK,2)
		word(says,Vector2(300,hint_y-35),16,BERRY)

func _exit_tree()->void:
	_release_guest_request()
	if is_instance_valid(guest) and play and is_instance_valid(play.magic):play.magic.settle(guest)
	super()
