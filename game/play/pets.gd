extends Node3D
## The pet that is out: it follows Melody, plays by itself, asks for small
## things and answers to fingers. Nothing here ever punishes: a pet left alone
## for a month is simply happy to see her again.
const Pet := preload("res://play/pet.gd")
const Trail := preload("res://play/trail.gd")
const Pets := preload("res://play/pets_data.gd")
const Things := preload("res://play/things.gd")
const Board := preload("res://play/board.gd")
const TRIES := 3 # goes before a trick is learned
const BEDS := ["petbasket","pethouse","pettree","pettunnel","petbowls","petbath"]
## What bursts out during a special move, and how often a second.
const SHOWS := {"pounce":["crumb",2.],"zoom":["steam",7.],"stuff":["crumb",4.],"spring":["petal",3.],"binky":["heart",4.],"dive":["feather",6.],"arms_up":["star",4.],"roll":["leaves",4.],"bury":["crumb",9.],"juggle":["sparkle",4.],
	"splash":["drop",10.],"flutter":["feather",5.],"head_spin":["note",2.],"slide":["sparkle",7.],"sing":["note",6.],"mud":["crumb",7.],"lick":["heart",5.],"rear":["star",4.],"big_hop":["leaf",6.],"hide":["note",1.],
	"sparkle_breath":["sparkle",14.],"rainbow":["star",8.],"rain":["drop",16.],"star_dash":["star",14.],"moonlight":["sparkle",6.],"split":["bubble",8.],"spores":["sparkle",12.],"bloom":["petal",16.],"candy":["heart",12.],"peek":["steam",5.]}
const WANTS := {"feed":["a treat","Yum time!"],"wash":["a bath","Bubbles!"],"brush":["a brush","Soft and shiny!"],"fetch":["to play fetch","Throw a toy!"],"cuddle":["a cuddle","So warm!"]}

signal tapped

var play
var pet:Pet
var trail:Trail
var job:="" # wash, brush, or nothing
var step:="" # soap, rinse
var done:=0. # how far the job is, 0 to 1
var want:=""
var _state:="stay" # stay, follow, go, come, eat, seat, fetch, carry, trick
var _then:=Callable()
var _path:=PackedVector2Array()
var _where:="" # world and room it stands in
var _speed:=1.
var _bored:=0.
var _next:=6.
var _want_in:=40.
var _bubble:Node3D
var _toy:RigidBody3D
var _toy_time:=0.
var _bowl:Node3D
var _bites:=0.
var _seat:={}
var _air:Array=[] # a jump: from, to, how far along, what follows
var _finger:=-9
var _moved:=0.
var _stroke:=0.
var _quiet:=0. # seconds since the last touch during a job
var _tools:Array=[]
var _frame:Array=[]
var _fx:=0.
var _extras:Node3D
var _hand:=1. # the side it likes to walk on

func setup_pet()->void:
	if play.store.data.pet!="":_bring(play.store.data.pet)

func mine(id:="")->Dictionary:
	return play.store.data.pets.get(id if id!="" else play.store.data.pet,{})
func called()->String:return mine().get("name","")
func size_()->float:return play.tall()/1.3*1.5

# --- coming and going ----------------------------------------------------------
func adopt(id:String)->void:
	var d:Dictionary=play.store.data
	if not d.pets.has(id):
		d.pets[id]={"name":Pets.LIST[id].call,"bond":0,"dyes":["","",""],"wear":{},"colours":{},"tricks":{},"fav":false}
		play.earn(3,"adopt")
	bring(id)

func bring(id:String)->void:
	play.store.data.pet=id
	play.store.dirty=true
	_bring(id)
	if pet:
		play.burst(pet.global_position+Vector3(0,.2,0),"star",14)
		pet.act("jump",1.4)
		pet.joy()
		sound("hello")

func send_home()->void:
	play.store.data.pet=""
	play.store.dirty=true
	_bring("")

func _bring(id:String)->void:
	_finish_job(false)
	_clear()
	if pet:pet.free()
	pet=null
	if trail:trail.queue_free()
	trail=null
	if id=="":return
	pet=Pet.new(id)
	add_child(pet)
	pet.scale=Vector3.ONE*size_()
	redress()
	set_trail(play.store.data.trail)
	_where=""
	_state="stay"
	_want_in=randf_range(25.,45.)

## The little things that follow its paws.
func set_trail(id:String)->void:
	play.store.data.trail=id
	play.store.dirty=true
	if trail:trail.queue_free()
	trail=null
	if id!="" and pet:
		trail=Trail.new(id,play.still())
		add_child(trail)

func redress()->void:
	if pet==null:return
	var m:=mine()
	pet.dye(m.dyes)
	pet.wear(m.wear,m.colours)
	play.store.dirty=true

func _clear()->void: # drops whatever it was busy with
	if is_instance_valid(_toy):
		_toy.freeze=not play.toys.on()
		_toy=null
	if is_instance_valid(_bowl):_bowl.queue_free()
	_bowl=null
	if is_instance_valid(_extras):_extras.queue_free()
	_hide_want()
	_path=PackedVector2Array()
	_then=Callable()
	_seat={}
	_air=[]
	if pet:
		pet.munch=false
		pet.rest=""
		pet.hop=0.
		pet.stop()

func sound(kind:String)->void:
	if pet:play.main.sound.voice(pet.id,Pets.LIST[pet.id].voice,{"hello":1.,"happy":1.12,"ask":1.25,"sleepy":.8,"oops":.9}.get(kind,1.))

## Friendship grows with everything they do together and never shrinks.
func grow(points:int)->void:
	var m:=mine()
	if m.is_empty():return
	var was:=Pets.bond(m.bond)
	m.bond+=points
	play.store.dirty=true
	if Pets.bond(m.bond)>was:
		play.say("%s: %s!"%[m.name,Pets.BONDS[Pets.bond(m.bond)]])
		play.burst(pet.global_position+Vector3(0,.35,0),"heart",20)
		play.earn(3,"bond")

func granted(kind:String)->void: # it got what it was thinking of
	if want!=kind:return
	_hide_want()
	play.earn(2,"wish_pet")
	grow(2)
	play.say(WANTS[kind][1])

# --- things to ask of it ---------------------------------------------------------
func call_pet()->void:
	if pet==null:return
	_finish_job(false)
	_wake()
	_clear()
	play.main.sound.feedback("pet",true,1.8)
	if play.main.room.perched().is_empty():play.main.room.play_emote("wave")
	_state="come"
	_speed=1.9
	_go(_flat(_side()),func():
		_face(play.hero().global_position)
		pet.joy()
		pet.act("jump",1.2)
		sound("hello")
		play.burst(pet.head_at(),"heart",6)
		_state="stay")

func cuddle()->void:
	if pet==null:return
	_wake()
	_clear()
	_state="come"
	_go(_flat(_side()),func():
		_face(play.hero().global_position)
		if play.main.room.perched().is_empty():
			play.main.room.face_point(pet.global_position)
			play.main.room.play_emote("group_hug") if play.main.room.get_atelier() else play.main.room.play_emote("cuddle")
		pet.act("hug",3.2)
		pet.joy()
		sound("happy")
		play.burst(pet.head_at()+Vector3(0,.1,0),"heart",16)
		play.earn(1,"pet_cuddle")
		grow(2)
		granted("cuddle")
		_state="trick")

func feed(treat:String)->void:
	if pet==null:return
	play.store.data.last.treat=treat
	_finish_job(false)
	_wake()
	_clear()
	_bowl=Node3D.new()
	add_child(_bowl)
	var food:Node3D=play.piece("treat_"+treat)
	food.name="Food"
	_bowl.add_child(food)
	var her:Node3D=play.hero()
	var at:=_side()
	_bowl.position=at
	_bowl.scale=Vector3.ONE*.01
	_bowl.create_tween().tween_property(_bowl,"scale",Vector3.ONE*size_()*1.25,.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_bowl.set_meta("treat",treat)
	play.main.sound.feedback("place",false,1.3)
	_speed=1.7
	_state="eat"
	_go_near(at,.17*size_(),func():
		_face(_bowl.global_position)
		pet.munch=true
		_bites=0.)

func _eat(dt:float)->void:
	if not pet.munch or not is_instance_valid(_bowl):return
	var was:=int(_bites*2.)
	_bites+=dt
	var food:Node3D=_bowl.get_node("Food")
	food.scale=Vector3.ONE*clampf(1.-ceilf(_bites*2.)/7.,.12,1.) # it goes in bites
	if int(_bites*2.)!=was:
		pet.squish(.5)
		play.burst(_bowl.global_position+Vector3(0,.05,0),"crumb",4)
		play.main.sound.feedback("pet",false,.8+randf()*.2)
	if _bites<3.:return
	var treat:String=_bowl.get_meta("treat")
	_bowl.queue_free()
	_bowl=null
	pet.munch=false
	pet.joy()
	_state="trick"
	var m:=mine()
	if Pets.LIST[pet.id].fav==treat:
		if not m.fav:
			m.fav=true
			play.say("%s found a favourite treat!"%m.name)
			play.earn(5,"pet_fav")
		pet.act(Pets.LIST[pet.id].move,2.8)
		play.burst(pet.head_at(),"heart",22)
		grow(4)
	else:
		pet.act("dance" if randf()<.5 else "wiggle",2.2)
		play.burst(pet.head_at(),"heart",9)
		grow(2)
	sound("happy")
	play.earn(1,"pet_feed")
	granted("feed")

## Three goes to learn a trick: two funny tries, then it has it for good.
func trick(id:String)->void:
	if pet==null:return
	_wake()
	_clear()
	_finish_job(false)
	_state="trick"
	_face(play.main.rig.global_position)
	var m:=mine()
	var had:int=TRIES if id==Pets.LIST[pet.id].move else m.tricks.get(id,0)
	var long:float=Pets.TRICKS[id][1] if Pets.TRICKS.has(id) else 2.8
	pet.act(id,long)
	sound("happy" if had>=TRIES-1 else "ask")
	if had>=TRIES:
		_show(id)
		play.earn(0,"pet_trick")
		grow(1)
		return
	m.tricks[id]=had+1
	play.store.dirty=true
	if had+1==TRIES:
		play.say("%s learned %s!"%[m.name,Pets.TRICKS[id][0].to_lower()])
		play.burst(pet.head_at(),"star",20)
		play.earn(2,"pet_learn")
		grow(4)
		return
	# Not quite yet: it stops halfway, plops down and tilts its head.
	var who:=pet
	get_tree().create_timer(long*(.34 if had==0 else .62)).timeout.connect(func():
		if not is_instance_valid(who) or who.acting!=id:return
		who.act("sit",1.7)
		who.squish(1.6)
		who.fidget("tilt")
		sound("oops")
		play.burst(who.global_position,"steam",5)
		play.say(["Almost! Try again.","So close! One more."][had]))

func special()->void:trick(Pets.LIST[pet.id].move)

## The part of a special move that is not the pet's own body.
func _show(id:String)->void:
	if is_instance_valid(_extras):_extras.free()
	_extras=Node3D.new()
	add_child(_extras)
	_extras.position=pet.position
	_extras.rotation=pet.rotation
	var s:=size_()
	match id:
		"rainbow":
			for i in 6:
				var ring:=MeshInstance3D.new()
				var t:=TorusMesh.new()
				t.inner_radius=(.34-i*.022)*s
				t.outer_radius=(.362-i*.022)*s
				t.rings=48
				var m:=StandardMaterial3D.new()
				m.albedo_color=Color(["#F9A3A8","#FCCB9A","#FFF0A6","#B5E6B0","#A9D8F5","#CDB4EE"][i],.8)
				m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
				m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
				t.material=m
				ring.mesh=t
				ring.rotation.x=PI*.5
				ring.position.z=-.12*s
				_extras.add_child(ring)
			_extras.scale=Vector3(1,.01,1)
		"moonlight":
			var glow:=OmniLight3D.new()
			glow.light_color=Color("#BFD0FF")
			glow.omni_range=1.6
			glow.light_energy=.9
			glow.position.y=.6
			_extras.add_child(glow)
		"split":
			for k in [-1.,1.]:
				var small:=Pet.new(pet.id)
				small.calm=play.still()
				small.scale=Vector3.ONE*s*.42
				small.position=Vector3(k*.26*s,0,.06)
				small.dye(mine().dyes)
				_extras.add_child(small)
				small.act("dance",2.6)
	var tween:=_extras.create_tween()
	tween.tween_property(_extras,"scale",Vector3.ONE,.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(2.)
	tween.tween_property(_extras,"scale",Vector3.ONE*.01,.4)
	tween.tween_callback(_extras.queue_free)

## Chases a thrown toy and brings it back.
func fetch(b:RigidBody3D)->void:
	if pet==null or job!="" or _state in ["eat","fetch","carry"] or not is_visible_in_tree():return
	_wake()
	_clear()
	_toy=b
	_toy_time=0.
	_state="fetch"
	sound("ask")

func _chase(dt:float)->void:
	if not is_instance_valid(_toy) or play.toys.held==_toy:
		_toy=null
		_state="stay"
		pet.pace=0.
		return
	_toy_time+=dt
	var at:Vector3=play.main.room.to_local(_toy.global_position)
	var flat:=Vector2(at.x,at.z)
	if _state=="fetch":
		if _toy_time>14.: # up on a shelf: it asks for help and lets it be
			play.say("%s can't reach that one."%called())
			_toy=null
			_state="stay"
			pet.pace=0.
			return
		if flat.distance_to(Vector2(pet.position.x,pet.position.z))<.20*size_() and at.y<.45:
			_toy.freeze=true
			_toy.set_meta("carried",true)
			pet.squish()
			pet.joy()
			sound("happy")
			_state="carry"
			_toy_time=0.
			_speed=1.35
			_go(_flat(_side()),_give_back)
			return
		_walk_to(_nearest(flat),2.1,dt)
	else:
		_toy.global_position=pet.head_at()+pet.global_basis.z.normalized()*.075*size_()-Vector3(0,.035,0)

func _give_back()->void:
	var b:=_toy
	_toy=null
	if is_instance_valid(b):
		b.freeze=not play.toys.on()
		b.linear_velocity=pet.global_basis.z.normalized()*.5+Vector3.UP*.7
	_face(play.hero().global_position)
	pet.joy()
	pet.act("beg",1.8)
	_state="trick"
	play.burst(pet.head_at(),"heart",8)
	play.earn(1,"pet_fetch")
	grow(2)
	granted("fetch")

# --- washing and brushing with a finger ---------------------------------------------
func wash()->void:_begin("wash")
func brush()->void:_begin("brush")

func _begin(kind:String)->void:
	if pet==null:return
	_finish_job(false)
	_wake()
	_clear()
	job=kind
	step="soap" if kind=="wash" else "brush"
	done=0.
	_quiet=0.
	var s:=size_()
	var to:=_side()
	_state="job"
	pet.pace=0.
	_face(play.main.rig.global_position)
	if kind=="wash":
		var tub:Node3D=play.piece("tool_petbath")
		add_child(tub)
		tub.position=to
		tub.scale=Vector3.ONE*.01
		tub.create_tween().tween_property(tub,"scale",Vector3.ONE*s,.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_tools=[tub,play.piece("tool_petsponge"),play.piece("tool_petshower")]
		_hop(to+Vector3(0,.035*s,0),func():
			play.burst(pet.global_position+Vector3(0,.15,0),"drop",14)
			pet.squish(1.4))
		play.say("Rub %s with the sponge"%called())
	else:
		_tools=[play.piece("tool_petbrush")]
		_hop(to)
		pet.rest="sit"
		play.say("Brush %s softly"%called())
	for i in range(1 if kind=="wash" else 0,_tools.size()):
		add_child(_tools[i])
		_tools[i].scale=Vector3.ONE*s
		_tools[i].hide()
	var rig:Camera3D=play.main.rig
	if rig.view_name in ["dollhouse","overhead"]:
		_frame=[rig.view_name,rig.size,rig.pan_offset]
		play.party._glide(1.12*s,play.main.room.to_global(to)+Vector3(0,.22*s,0)-rig.focus)

func _finish_job(well:bool)->void:
	if job=="":return
	var was:=job
	job=""
	step=""
	for n in _tools:
		if is_instance_valid(n):n.queue_free()
	_tools=[]
	if not _frame.is_empty() and is_inside_tree() and play.main.rig.view_name==_frame[0]:play.party._glide(_frame[1],_frame[2])
	_frame=[]
	if pet==null:return
	pet.foam=0.
	pet.rest=""
	pet.position.y=0.
	_state="stay"
	if not well:return
	_state="trick"
	pet.joy()
	pet.act("spin" if was=="brush" else "jump",1.6)
	sound("happy")
	play.burst(pet.head_at(),"sparkle",26)
	play.burst(pet.global_position+Vector3(0,.2,0),"heart",10)
	play.earn(2,"pet_"+was)
	grow(3)
	granted(was)
	_next=2.5 # and then it runs about, all clean
	_bored=0.

func _rub(at:Vector3,by:float,cam:Camera3D)->void:
	_quiet=0.
	var tool:Node3D=_tools[0] if job=="brush" else (_tools[1] if step=="soap" else _tools[2])
	tool.show()
	var toward:=(cam.global_position-at).normalized()
	tool.global_position=tool.global_position.lerp(at+toward*(.02 if step!="rinse" else .10)+Vector3(0,.13*size_() if step=="rinse" else 0.,0),.6) if done>0. else at
	tool.look_at(tool.global_position-toward,Vector3.UP)
	done+=by/(1500. if job=="brush" else 1100.)
	_stroke+=by
	pet.look=Vector2(clampf((at-pet.head_at()).dot(cam.global_basis.x)*5.,-.6,.6),0)
	pet.sleepy=1. if job=="brush" else 0.
	if _stroke>60.:
		_stroke=0.
		pet._v.bz+=randf_range(-1.4,1.4)
		play.burst(at,{"soap":"bubble","rinse":"drop","brush":"sparkle"}[step],5)
		play.main.sound.feedback("pet",false,randf_range(1.2,1.7))
	match step:
		"soap":pet.foam=clampf(done,0.,1.)
		"rinse":pet.foam=clampf(1.-done,0.,1.)
	if done<1.:return
	done=0.
	if step=="soap":
		step="rinse"
		_tools[1].hide()
		sound("happy")
		play.say("Now rinse the bubbles off")
	elif step=="rinse":
		step="shake"
		pet.foam=0.
		_tools[2].hide()
		pet.fidget("shake")
		play.burst(pet.global_position+Vector3(0,.2,0),"drop",30)
		get_tree().create_timer(1.2).timeout.connect(func():if job=="wash" and step=="shake":_finish_job(true))
	else:_finish_job(true)

# --- fingers -----------------------------------------------------------------------
func _under(cam:Camera3D,where:Vector2,room_:=1.)->Vector3: # the point on its fur, or INF
	if pet==null or not is_visible_in_tree():return Vector3.INF
	var tall_:=pet.height()*size_()
	var mid:=pet.global_position+Vector3(0,tall_*.5+pet.hop*size_(),0)
	var origin:=cam.project_ray_origin(where)
	var direction:=cam.project_ray_normal(where)
	var r:=maxf(tall_*.62,.17)*room_
	var along:=(mid-origin).dot(direction)
	var miss:=(origin+direction*along).distance_to(mid)
	if along<=.05 or miss>r:return Vector3.INF
	var skin:=r*.72
	return origin+direction*(along-sqrt(maxf(0.,skin*skin-miss*miss)))

func grab(cam:Camera3D,where:Vector2,finger:int)->bool:
	if _finger!=-9:return false
	var at:=_under(cam,where,1.5 if job!="" else 1.)
	if not at.is_finite():return false
	# Furniture in front of the pet keeps the touch.
	if job=="":
		var ray:=PhysicsRayQueryParameters3D.create(cam.project_ray_origin(where),at,1<<18)
		var wall:=get_world_3d().direct_space_state.intersect_ray(ray)
		if not wall.is_empty() and wall.position.distance_to(at)>.35:return false
	_finger=finger
	_moved=0.
	_stroke=0.
	return true

func drag(cam:Camera3D,where:Vector2,by:Vector2)->void:
	_moved+=by.length()
	var at:=_under(cam,where,1.6)
	if pet==null or not at.is_finite():return
	if job!="":
		if step!="shake":_rub(at,by.length(),cam)
		return
	if _state in ["eat","fetch","carry"]:return
	# Stroking: it leans into the hand, shuts its eyes and purrs.
	_wake()
	_path=PackedVector2Array()
	_state="stay"
	_bored=0.
	pet.pace=0.
	pet.joy(.98)
	pet._v.hz+=clampf(-by.x*.02,-.5,.5)
	pet._v.tz+=clampf(by.x*.03,-.7,.7)
	pet.look=Vector2(clampf((at-pet.head_at()).dot(cam.global_basis.x)*4.,-.5,.5),-.15)
	_stroke+=by.length()
	if _stroke>170.:
		_stroke=0.
		play.burst(at,"heart",4)
		sound("happy")
		play.earn(0,"pet_stroke")
		if randf()<.34:
			grow(1)
			granted("cuddle")

func drop()->void:
	_finger=-9
	for i in range(1 if job=="wash" else 0,_tools.size()):_tools[i].hide()
	if _moved>=12. or pet==null or job!="":return
	pet.squish()
	pet.joy(.5)
	sound("hello")
	play.burst(pet.head_at(),"heart",3)
	tapped.emit()

# --- where it can stand ------------------------------------------------------------
func _nearest(p:Vector2)->Vector2:
	var room:Node3D=play.main.room
	var c:Vector2i=room._map_cell(p)
	if not room._grid.is_point_solid(c):return room._grid.get_point_position(c)
	var best:=p
	var far:=INF
	for r in range(1,8):
		for y in range(-r,r+1):
			for x in range(-r,r+1):
				if maxi(absi(x),absi(y))!=r:continue
				var q:=c+Vector2i(x,y)
				if not room._grid.is_in_boundsv(q) or room._grid.is_point_solid(q):continue
				var at:Vector2=room._grid.get_point_position(q)
				if at.distance_to(p)<far:
					far=at.distance_to(p)
					best=at
		if far<INF:return best
	return Vector2(play.hero().position.x,play.hero().position.z)

func _flat(at:Vector3)->Vector2:return Vector2(at.x,at.z)

func _clear_near(at:Vector3)->Vector3:
	var p:=_nearest(Vector2(at.x,at.z))
	return Vector3(p.x,0,p.y)

## Beside her and a step nearer the eye, so neither hides the other.
func _side()->Vector3:
	var her:Node3D=play.hero()
	var rig:Camera3D=play.main.rig
	var way:=her.basis.z*1.05+her.basis.x*.38*_hand if rig.view_name=="first" else her.basis.z*.30+her.basis.x*.74*_hand
	if rig.view_name in ["dollhouse","overhead"]:way=Vector3(rig.global_basis.x.x,0,rig.global_basis.x.z).normalized()*.56*_hand+Vector3(rig.global_basis.z.x,0,rig.global_basis.z.z).normalized()*.34
	return _clear_near(her.position+way*play.tall()/1.3)

func _go_near(at:Vector3,gap:float,then:Callable)->void:
	var here:=Vector2(pet.position.x,pet.position.z)
	var there:=Vector2(at.x,at.z)
	var side:=(here-there).normalized() if here.distance_to(there)>.05 else Vector2.DOWN
	_go(_nearest(there+side*gap*(play.tall()/1.3)),then)

func _go(to:Vector2,then:=Callable())->void:
	var room:Node3D=play.main.room
	var from:=_nearest(Vector2(pet.position.x,pet.position.z))
	_path=room._grid.get_point_path(room._map_cell(from),room._map_cell(to))
	if _path.size()>1:_path.remove_at(0)
	if _path.is_empty():_path=PackedVector2Array([to])
	_then=then

func _walk_to(to:Vector2,speed:float,dt:float)->bool: # straight steps with a soft start
	var here:=Vector2(pet.position.x,pet.position.z)
	var gap:=to-here
	if gap.length()<.045:return true
	pet.pace=move_toward(pet.pace,speed*(.6 if Pets.LIST[pet.id].gait=="waddle" else 1.)*clampf(gap.length()/.25+.35,.35,1.),dt*4.)
	here+=gap.limit_length(pet.pace*dt)
	pet.position.x=here.x
	pet.position.z=here.y
	pet.rotation.y=lerp_angle(pet.rotation.y,atan2(gap.x,gap.y),1.-exp(-dt*11.))
	return false

func _face(world:Vector3)->void:
	var to:=world-pet.global_position
	if Vector2(to.x,to.z).length()<.02:return
	var goal:=pet.rotation.y+angle_difference(pet.rotation.y,atan2(to.x,to.z))
	pet.create_tween().tween_property(pet,"rotation:y",goal,.01 if play.still() else .28).set_trans(Tween.TRANS_SINE)

func _hop(to:Vector3,then:=Callable())->void:_air=[pet.position,to,0.,then]

# --- sitting on things ---------------------------------------------------------------
func _find_seat()->Dictionary:
	var beds:=[]
	var soft:=[]
	for row in play.rows():
		var def:Dictionary=play.Catalog.get_def(row.catalog)
		if def.get("mount","floor")!="floor":continue
		if BEDS.has(def.get("kind","")) and def.kind!="petbowls" and def.kind!="petbath":beds.append(row)
		elif play.actions(row).any(func(a):return a[2]=="pose" and a[3] in ["sit","lie","nap","sit_floor"]) and row.id!=play.main.room.perched():soft.append(row)
	var from:Array=beds if not beds.is_empty() else soft
	return from.pick_random() if not from.is_empty() else {}

## Climbs onto a bed, a cushion or the sofa and curls up.
func settle(row:={},sleep:=true)->void:
	if pet==null:return
	if row.is_empty():row=_find_seat()
	_wake()
	_clear()
	if row.is_empty(): # nothing soft here, so the floor will do
		pet.rest="sleep" if sleep else "down"
		_state="seat"
		return
	_state="go"
	_speed=1.
	var node:Node3D=play.node_of(row.id)
	if node==null:return
	var spot:Vector3=play.main.room.to_local(play.surface(row,Vector3.ZERO,2.2))
	_go(_nearest(Vector2(spot.x,spot.z)),func():
		if play.row_of(row.id).is_empty():return
		_face(play.main.room.to_global(spot))
		_seat=row.duplicate()
		_state="seat"
		pet.act("wiggle",.8)
		get_tree().create_timer(.7).timeout.connect(func():
			if pet and _state=="seat" and _seat.get("id")==row.id:_hop(spot,func():
				pet.act("stretch",1.6)
				_face(play.main.rig.global_position)
				pet.rest="sleep" if sleep else "sit")))

func _wake()->void:
	if pet==null:return
	pet.rest=""
	if pet.position.y>.03 and job=="":
		var down:=_clear_near(pet.position)
		_hop(down)
	_seat={}
	if _state=="seat":_state="stay"

## A tap on pet furniture sends the pet there.
func use(kind:String,row:Dictionary)->void:
	if pet==null:
		play.say("Choose a pet first")
		play.screen.emit("pets","",{})
		return
	match kind:
		"bed":settle(row)
		"perch":settle(row,false)
		"bowl":play.screen.emit("pet_food","",{})
		"bath":wash()
		"tunnel":
			_wake()
			_clear()
			_state="go"
			_speed=1.6
			var node:Node3D=play.node_of(row.id)
			var axis:=node.basis.x.normalized()*.75
			var a:=_nearest(Vector2(node.position.x-axis.x,node.position.z-axis.z))
			var b:=_nearest(Vector2(node.position.x+axis.x,node.position.z+axis.z))
			_go(a,func():
				_state="go"
				_path=PackedVector2Array([Vector2(node.position.x,node.position.z),b])
				_then=func():
					pet.joy()
					pet.act("spin",1.4)
					_state="trick"
					sound("happy")
					play.burst(pet.head_at(),"star",10)
					play.earn(0,"pet_play")
					grow(1))

# --- wishes in a thought bubble -------------------------------------------------------
func _show_want(kind:String)->void:
	_hide_want()
	want=kind
	_bubble=play.piece("tool_petbubble")
	var icon:=Sprite3D.new()
	icon.texture=Board.picture({"feed":"treat_"+Pets.LIST[pet.id].fav if mine().fav else "treat_seed_mix","wash":"tool_petbath","brush":"tool_petbrush","fetch":"toy_ball","cuddle":"icon_pets"}[kind])
	icon.pixel_size=.00075
	icon.position=Vector3(0,.10,.045)
	_bubble.add_child(icon)
	add_child(_bubble)
	_bubble.scale=Vector3.ONE*.01
	_bubble.create_tween().tween_property(_bubble,"scale",Vector3.ONE*size_(),.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_want_in=18. # how long it stays up
	sound("ask")

func _hide_want()->void:
	want=""
	_want_in=randf_range(55.,95.)
	if is_instance_valid(_bubble):_bubble.queue_free()
	_bubble=null

# --- every frame ------------------------------------------------------------------------
func _process(dt:float)->void:
	if pet==null or play==null or play.main.room==null:return
	dt=minf(dt,.05)
	var here:="%s/%d"%[play.main.world_save.get_active_id(),play.room_index()]
	if here!=_where: # a door or a new house: it comes along
		_where=here
		_finish_job(false)
		_clear()
		_state="stay"
		pet.position=_side()
		pet.rotation.y=play.hero().rotation.y
	visible=play.main.house_view==null and not play.main.editing
	if not visible:return
	pet.calm=play.still()
	pet.scale=Vector3.ONE*size_()
	pet.pace=move_toward(pet.pace,0.,dt*3.) if _path.is_empty() and _state!="fetch" else pet.pace
	if is_instance_valid(_bubble):
		_bubble.position=pet.position+Vector3(.16,pet.height()+.05,0)*size_()+Vector3(0,sin(Time.get_ticks_msec()*.002)*.012,0)
		var eye:Camera3D=play.main.rig
		_bubble.look_at(_bubble.global_position+eye.global_basis.z if eye.projection!=Camera3D.PROJECTION_PERSPECTIVE else eye.global_position,Vector3.UP,true)
	if not _air.is_empty():
		_air[2]+=dt/(.45 if not play.still() else .2)
		var k:float=minf(_air[2],1.)
		pet.position=_air[0].lerp(_air[1],smoothstep(0.,1.,k))
		pet.hop=sin(PI*k)*.16
		if k>=1.:
			var next:Callable=_air[3]
			_air=[]
			pet.hop=0.
			pet.squish(1.3)
			if next.is_valid():next.call()
		return
	_shine(dt)
	if trail:trail.step(dt,pet.global_position,size_(),pet.visible)
	if job!="":
		_quiet+=dt
		if _finger==-9:pet.look=pet.look.lerp(Vector2.ZERO,dt*3.)
		if _quiet>30.:_finish_job(false) # put away kindly when nobody rubs
		return
	if not _path.is_empty():
		if _walk_to(_path[0],_speed*(1.25 if _path.size()>3 else 1.),dt):
			_path.remove_at(0)
			if _path.is_empty():
				var next:=_then
				_then=Callable()
				if _state in ["go","come"]:_state="stay"
				if next.is_valid():next.call()
	match _state:
		"eat":_eat(dt)
		"fetch","carry":_chase(dt)
		"trick":
			if pet.acting.is_empty():
				_state="stay"
				_bored=0.
		"seat":
			if pet.rest=="sleep" and fmod(Time.get_ticks_msec()*.001,3.4)<dt:play.burst(pet.head_at()+Vector3(0,.1,0),"note",1)
			_bored+=dt
			var gap:float=play.hero().position.distance_to(pet.position)
			if _bored>70. or gap>3.4 or not _seat.is_empty() and play.row_of(_seat.id).is_empty():
				_bored=0.
				_wake()
		"stay":_stay(dt)
	_gaze(dt)

func _shine(dt:float)->void:
	if pet.acting.is_empty() or not SHOWS.has(pet.acting) or pet.act_time<.3 or play.still() and pet.acting!=Pets.LIST[pet.id].move:return
	_fx-=dt
	if _fx>0.:return
	var spec:Array=SHOWS[pet.acting]
	_fx=maxf(.12,2./spec[1])
	play.burst(pet.head_at()+pet.global_basis.z.normalized()*(.10 if pet.acting in ["sparkle_breath","lick"] else 0.),spec[0],2 if spec[1]<8. else 4)

func _gaze(dt:float)->void: # it looks at whoever it loves
	if _finger!=-9:return
	var goal:=Vector2.ZERO
	var her:Vector3=play.hero().global_position+Vector3(0,play.tall()*.8,0)
	var to:=pet.global_basis.orthonormalized().inverse()*(her-pet.head_at())
	if to.length()<2.6 and to.z>-.2 and pet.rest!="sleep" and _path.is_empty():goal=Vector2(clampf(atan2(to.x,to.z),-.75,.75),clampf(-atan2(to.y,Vector2(to.x,to.z).length()),-.45,.2))
	pet.look=pet.look.lerp(goal,1.-exp(-dt*4.))

func _stay(dt:float)->void:
	if not _path.is_empty():return
	var her:Node3D=play.hero()
	var gap:=Vector2(her.position.x-pet.position.x,her.position.z-pet.position.z).length()
	_bored+=dt
	_want_in-=dt
	if _want_in<=0.:
		if want!="":_hide_want()
		elif play.main.hud.is_menu_open():_want_in=5.
		else:_show_want(WANTS.keys().pick_random())
	if gap>1.15*play.tall()/1.3+.35: # she walked off, so it trots after her
		_speed=clampf(gap*.9,.8,2.2)
		_state="come"
		_hand=1. if randf()<.6 else -1.
		_go(_flat(_side()),func():
			_face(play.hero().global_position)
			if randf()<.4:pet.joy(.6))
		_bored=0.
		return
	if _bored<_next:return
	_bored=0.
	_next=randf_range(4.,9.)
	pet.rest=""
	match randi()%(9 if not play.still() else 4):
		0,1:pet.rest="sit"
		2:pet.rest="down"
		3:
			if randf()<.5:settle({},randf()<.7)
		4,5: # a little walk around
			var p:=Vector2(her.position.x,her.position.z)+Vector2.from_angle(randf()*TAU)*randf_range(.5,1.1)
			_speed=randf_range(.6,1.2)
			_state="go"
			_go(_nearest(p),func():pet.fidget(["sniff","look","bounce","shake"].pick_random()))
		6: # shows off something it knows
			var known:Array=mine().tricks.keys().filter(func(t):return mine().tricks[t]>=TRIES)
			var id:String=known.pick_random() if not known.is_empty() and randf()<.6 else (Pets.LIST[pet.id].move if randf()<.5 else ["chase","wiggle","bow","tiptoe"].pick_random())
			pet.act(id,Pets.TRICKS[id][1] if Pets.TRICKS.has(id) else 2.8)
			_state="trick"
			if id==Pets.LIST[pet.id].move:_show(id)
		7: # says hello
			_face(her.global_position)
			pet.joy(.8)
			sound("hello")
		8: # chases its favourite toy
			var toys:Array=play.toys.bodies.filter(func(b):return b.global_position.y<.5)
			if not toys.is_empty() and play.toys.held==null:
				var b:RigidBody3D=toys.pick_random()
				var at:Vector3=play.main.room.to_local(b.global_position)
				_speed=1.6
				_state="go"
				_go(_nearest(Vector2(at.x,at.z)),func():
					if is_instance_valid(b) and not b.freeze:
						b.sleeping=false
						b.apply_central_impulse((pet.global_basis.z.normalized()+Vector3.UP*.8)*b.mass*1.3)
					pet.act("pounce",1.6)
					_state="trick")
