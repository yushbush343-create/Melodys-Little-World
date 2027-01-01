extends "res://play/arcade.gd"
## A dream: Melody herself in a world of her own, with the finger as her only
## guide. Nobody can lose one. Units are her own height, so every size plays alike.
const Story := preload("res://play/story_data.gd")
const DOME := preload("res://play/town.gd").SKY
const FAR := Vector3(240,0,0) # away from the room, so nothing of it is seen
const OUCH := {"clock":"Not yet!","sock":"Somebody's sock","rock":"Bonk! Space","grump":"Grumble","fork":"Nom!","zap":"Bzzt","kite":"Tangled!","pot":"Pardon me","boba":"Boing","jelly":"Wobble","hedgehog":"Prickles!"}

static func dream(id_:String)->Control:
	var b:Control={"fly":Fly,"hop":Hop,"swim":Swim,"catch":Catch,"lead":Lead,"herd":Herd}[Story.DREAMS[id_][3]].new()
	b.id=id_
	return b

var opt:={}
var u:=1. # one dream step in metres
var me:=Vector3.ZERO
var want:=Vector3.ZERO # where the finger asks her to be
var clip:="ride"
var ride_:Node3D
var course:Array=[]
var next_:=0
var went:=0.
var streak:=0
var hurt:=0.
var landed:=false
var _light:OmniLight3D
var _veil:Node3D
var _turn:=0.

func start()->void:
	opt=Story.DREAMS[id][6]
	hint=Story.DREAMS[id][2]
	hint_y=275.
	rng.seed=hash(id)
	turns=1
	open()
	_begin_turn()

func set_up()->void:
	u=play.tall()
	opt=Story.DREAMS[id][6]
	stage.position=play.main.room.global_position+Vector3(0,play.main.room.FLOOR_Y,0)+FAR
	var dome:=MeshInstance3D.new()
	dome.mesh=SphereMesh.new()
	dome.mesh.radius=60.
	dome.mesh.height=120.
	var m:=ShaderMaterial.new()
	m.shader=Shader.new()
	m.shader.code=DOME
	m.set_shader_parameter("high",Color(Story.DREAMS[id][4]))
	m.set_shader_parameter("low",Color(Story.DREAMS[id][5]))
	dome.material_override=m
	dome.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(dome)
	# A dream has its own light, whatever the hour at home.
	_light=OmniLight3D.new()
	_light.light_color=Color("#FFF0DC")
	_light.omni_range=14.*u
	_light.light_energy=.0 if play.hour_name()=="day" else 1.5
	stage.add_child(_light)
	play.main.room.perch(stage.global_position,_facing(),clip)
	_turn=_facing()

func _facing()->float:return 0.
func step_of(p:Vector3)->Vector3:return stage.global_position+p*u
func see(from:Vector3,at:Vector3)->void:look(from*u,at*u)

## A piece of the dream, `size` of her heights across.
func thing(name_:String,at:Vector3,size:float,turn_:=0.)->Node3D:
	return put(name_ if name_.contains("_") and not Story.PIECES.has(name_) else "dream_"+name_,at*u,size*u,turn_,true)

func pick_name()->String:return opt.pick[rng.randi_range(0,opt.pick.size()-1)]

func good(n:int,at:Vector3,words:="")->void:
	streak+=1
	gain(n,at*u,words)
	if play:play.main.sound.note(pow(2.,[0,2,4,7,9,12,14,16][mini(streak,8)-1]/12.))
func bad(name_:String,at:Vector3)->void:
	streak=0
	hurt=1.1
	miss(at*u,OUCH.get(name_.trim_prefix("tool_").trim_suffix("_0").trim_suffix("_1"),"Oops"))
	if play:play.burst(step_of(at),"star",9)

## A pop, and the thing is gone.
func away(e:Dictionary)->void:
	e.gone=true
	if not is_instance_valid(e.get("node")):return
	var n:Node3D=e.node
	e.node=null
	var t:=n.create_tween()
	t.tween_property(n,"scale",n.scale*1.5,.08)
	t.tween_property(n,"scale",n.scale*.01,.14)
	t.tween_callback(n.queue_free)

func stand(dt:float)->void:
	var room:Node3D=play.main.room
	room.perch_to(step_of(me))
	room._perch.clip=clip
	room.get_character().rotation.y=lerp_angle(room.get_character().rotation.y,_turn,1.-exp(-dt*9.))
	_light.position=(me+Vector3(0,1.6,1.4))*u

## All of a course is laid out at once; pieces appear when they come near.
func lay_out(ahead:float,where:Callable,behind:float)->void:
	while next_<course.size() and course[next_].s<went+ahead:
		var e:Dictionary=course[next_]
		next_+=1
		e.node=thing(e.name,Vector3.ZERO,e.size,e.get("turn",0.))
		e.born=clock
		e.full=e.node.scale
	for i in next_:
		var e:Dictionary=course[i]
		if e.get("node")==null:continue
		if e.s<went-behind:
			e.node.queue_free()
			e.node=null
			continue
		e.node.position=where.call(e)*u
		e.node.scale=e.full*(1. if still else smoothstep(0.,.5,clock-e.born))
		if not still and e.kind in ["pick","gold"]:e.node.rotation.y+=get_process_delta_time()*2.2

func add(s:float,kind:String,name_:String,x:float,y:float,size:float,more:={})->Dictionary:
	var e:={"s":s,"kind":kind,"name":name_,"x":x,"y":y,"size":size,"gone":false,"node":null}.merged(more)
	course.append(e)
	return e
func sort_course()->void:course.sort_custom(func(a,b):return a.s<b.s)

func finish_line()->void:
	if landed:return
	landed=true
	puff("confetti",(me+Vector3(0,.8,0))*u,30)
	clip="boing"
	used(1.5)

func _exit_tree()->void:
	super()
	if play and is_instance_valid(play.hero()):play.hero().rotation.z=0.

func paint()->void:
	# The same board as at the fair, without levels.
	level=0
	note_=""
	super()

# --- flying into the picture ------------------------------------------------------
class Fly extends "res://play/dream.gd":
	const LONG := 128.
	var speed:=4.2
	var gust:=Vector2.ZERO
	func _facing()->float:return PI
	func line(s:float)->Vector2:return Vector2(sin(s*.21)*1.45,1.25+sin(s*.33+1.)*.62)
	func open()->void:
		ride_=thing(opt.ride,Vector3.ZERO,1.25,180)
		me=Vector3(0,1.2,0)
		want=me
		var all:=0
		var s:=9.
		var n:=0
		while s<LONG-6.:
			var p:=line(s)
			if n%4==3:
				if opt.has("mail"):p=Vector2(1.55 if n%8==3 else -1.55,1.1+.25*sin(s))
				add(s,"big",opt.big,p.x,p.y,1.0 if opt.has("mail") else 1.55,{"r":.78})
				all+=12
				s+=3.4
			else:
				for k in 4:
					var q:=line(s+k*1.1)
					add(s+k*1.1,"pick",pick_name(),q.x,q.y,.34,{"r":.55})
					all+=3
				if n>1:
					var q:=line(s+2.)
					add(s+2.,"bump",opt.bump[0],q.x+(1.25 if q.x<0. else -1.25),q.y+rng.randf_range(-.3,.3),.62,{"r":.48})
				s+=5.6
			n+=1
		for i in 44:
			var left:=-1. if i%2 else 1.
			var name_:String=opt.side[i%opt.side.size()]
			add(3.+i*3.1,"side",name_,left*rng.randf_range(3.3,6.4),rng.randf_range(-1.6,3.4),rng.randf_range(1.,2.3),{"turn":rng.randf_range(-40.,40.)})
		add(LONG,"end","gate",0,1.2,3.4)
		sort_course()
		goal=all*.74
	func _at_(e:Dictionary)->Vector3:
		var p:=Vector3(e.x,e.y,went-e.s)
		if opt.has("sway") and e.kind=="big" and not still:p+=Vector3(cos(clock*1.3+e.s),sin(clock*1.3+e.s),0)*.55
		if e.kind=="bump" and not still:p.y+=sin(clock*2.+e.s)*.12
		return p
	func down(_p:Vector3)->void:want=Vector3(clampf(aim(0.).x/u*1.15,-2.2,2.2),clampf(aim(0.).y/u,.3,2.5),0)
	func move(_p:Vector3,_by:Vector3)->void:down(_p)
	func go(dt:float)->void:
		hurt=maxf(0.,hurt-dt)
		went+=dt*speed*(.55 if hurt>0. else 1.)*(1. if not landed else .6)
		if opt.has("wind"):
			gust=Vector2(sin(clock*.55)+.5*sin(clock*1.3),.4*sin(clock*.8))*.85
			if not still and int(clock*3.)!=int((clock-dt)*3.):puff("sky",(me+Vector3(-signf(gust.x)*1.2,.4,0))*u,2)
		var to:=want+Vector3(gust.x,gust.y,0)*.6
		me=me.lerp(to,1.-exp(-dt*5.))
		var lean_:=clampf((to.x-me.x)*.5,-.45,.45)*(0. if still else 1.)
		_turn=PI-lean_*.7
		ride_.position=me*u
		ride_.rotation=Vector3(clampf((to.y-me.y)*.3,-.3,.3),PI-lean_*.7,-lean_)
		stand(dt)
		lay_out(34.,_at_,3.)
		for i in next_:
			var e:Dictionary=course[i]
			if e.gone or e.node==null or e.kind=="side":continue
			var p:=_at_(e)
			if p.z<-.35:continue
			if e.kind=="end":
				e.gone=true
				finish_line()
				continue
			var d:=Vector2(p.x-me.x,p.y-me.y-.25).length()
			if d>e.r:
				if p.z>.5:
					e.gone=true
					if e.kind=="big":streak=0
				continue
			if e.kind=="bump":
				bad(e.name,me+Vector3(0,.8,0))
				away(e)
			elif e.kind=="big":
				e.gone=true
				good(12,me+Vector3(0,1.,0),"Delivered!" if opt.has("mail") else "Wheee!")
				puff("heart" if opt.has("mail") else "confetti",p*u,16)
				if opt.has("mail"):squash(e.node,-.2)
			else:
				good(3,me+Vector3(0,.9,0))
				away(e)
		see(Vector3(me.x*.55,me.y*.5+1.35,3.5),Vector3(me.x*.75,me.y*.6+.55,-3.))
	func bot()->void:
		for e in course:
			if not e.gone and e.kind in ["pick","big"] and went-e.s<-.2:
				var p:Vector3=_at_(e)
				want=Vector3(p.x,p.y-.25,0)-Vector3(gust.x,gust.y,0)*.6
				return

# --- up and up -----------------------------------------------------------------------
class Hop extends "res://play/dream.gd":
	const STEPS := 30
	const RISE := .92
	const GRAV := 8.6
	var fall:=5.3
	var cam_y:=1.
	var pads:Array=[]
	var best:=0
	var floaty:=0. # a bubble brings her back
	var bubble_:Node3D
	func open()->void:
		clip="bounce"
		var x:=0.
		var all:=0
		for i in STEPS+1:
			if i:x=clampf(x+rng.randf_range(.6,1.5)*(1. if rng.randf()<.5 else -1.),-1.9,1.9)
			if i==STEPS:x=0.
			var e:=add(i*RISE,"pad",opt.pads[i%opt.pads.size()],x,i*RISE,1.25 if i<STEPS else 2.2,{"i":i,"v":0.,"hit":false})
			pads.append(e)
			all+=2
			if i and i<STEPS:
				add(i*RISE+.3,"pick",pick_name(),clampf(x+rng.randf_range(-.5,.5),-2.,2.),i*RISE+1.,.34,{"r":.55})
				all+=3
		for i in 30:add(i*.95-2.,"side",opt.side[i%opt.side.size()],(-1. if i%2 else 1.)*rng.randf_range(2.9,4.6),i*.95-1.5,rng.randf_range(.7,1.5),{"deep":-rng.randf_range(.5,2.5)})
		add(STEPS*RISE+.05,"gate","gate",0,STEPS*RISE+1.35,2.7,{"deep":-.45})
		sort_course()
		goal=all*.74
		me=Vector3(0,.05,0)
		bubble_=thing("bubble",Vector3.ZERO,1.7)
		bubble_.hide()
	func drift_of(e:Dictionary)->float:return sin(clock*.9+e.i*1.7)*.55 if opt.has("drift") and e.i not in [0,STEPS] else 0.
	func _at_(e:Dictionary)->Vector3:
		var p:=Vector3(e.x,e.y,e.get("deep",0.))
		if e.kind=="pad":p+=Vector3(drift_of(e),e.v-(0. if still or not e.hit else .07*sin(minf(1.,(clock-e.get("at",0.))*3.)*PI)),0)
		return p
	func down(_p:Vector3)->void:want.x=clampf(aim(0.).x/u,-2.3,2.3)
	func move(_p:Vector3,_by:Vector3)->void:down(_p)
	func jump()->void:fall=5.3
	func go(dt:float)->void:
		went=cam_y
		lay_out(5.2,_at_,4.6)
		var was:=me.y
		if floaty>0.:
			floaty-=dt
			var back_:Vector3=_at_(pads[best])+Vector3(0,.5,0)
			if opt.has("crumble"):pads[best].v=0.
			me=me.lerp(back_,1.-exp(-dt*4.))
			bubble_.position=(me+Vector3(0,.5,0))*u
			bubble_.visible=floaty>0.
			if floaty<=0.:fall=0.
		elif not landed:
			fall-=GRAV*dt
			me.y+=fall*dt
			me.x=lerpf(me.x,want.x,1.-exp(-dt*6.))
		_turn=clampf((want.x-me.x)*.8,-.7,.7)
		for e in pads:
			if e.v<0. or e.get("down",false):
				e["down"]=true
				e.v=maxf(-9.,e.v-dt*(2.5-e.v*2.))
				if e.i==best:e.v=maxf(e.v,-1.)
			if fall>0. or floaty>0. or landed or e.gone:continue
			var p:=_at_(e)
			if was>=p.y-.02 and me.y<=p.y+.02 and absf(p.x-me.x)<e.size*.56:
				me.y=p.y
				jump()
				if e.i>best or not e.hit:
					best=maxi(best,e.i)
					if not e.hit:
						e.hit=true
						if opt.has("notes"):
							gain(2,(me+Vector3(.5,.5,0))*u)
							play.main.sound.note(pow(2.,Story.SONG[e.i%Story.SONG.size()]/12.))
							puff("note",me*u,4)
						else:good(2,me+Vector3(.5,.5,0))
				e["at"]=clock
				e.hit=true
				if opt.has("crumble") and e.i not in [0,STEPS]:
					e.v=-.01
					puff("crumb",me*u,8)
				if e.i==STEPS:finish_line()
				break
		for i in next_:
			var e:Dictionary=course[i]
			if e.kind=="pick" and not e.gone and e.node!=null and Vector2(e.x-me.x,e.y-me.y-.45).length()<e.r:
				good(3,me+Vector3(0,1.1,0))
				away(e)
		if floaty<=0. and me.y<cam_y-3.1:
			streak=0
			miss((me+Vector3(0,1.,0))*u,"Floop! Up you go")
			floaty=1.3
			for e in pads:
				if e.i==best:
					e["down"]=false
					e.v=0.
					e.gone=false
		cam_y=lerpf(cam_y,maxf(1.,me.y+.55),1.-exp(-dt*2.6))
		stand(dt)
		see(Vector3(0,cam_y+.35,6.1),Vector3(0,cam_y+.15,0))
	func bot()->void:
		var to:=best
		for e in pads:
			if e.i==best+1 and me.y+maxf(0.,fall*fall/(2.*GRAV))*float(fall>0.)>e.y:to=e.i
		want.x=_at_(pads[to]).x

# --- along, up and down ------------------------------------------------------------
class Swim extends "res://play/dream.gd":
	const LONG := 98.
	const X := -1.9
	var speed:=3.1
	var v:=0.
	var turned:=1. # -1 when the world hangs
	var lifting:=false
	func _facing()->float:return PI*.5
	func line(s:float)->float:return 1.75+sin(s*.30)*1.05+sin(s*.13+2.)*.35
	func open()->void:
		if opt.ride!="bubble":ride_=thing(opt.ride,Vector3.ZERO,1.15,90)
		else:
			clip="boing"
			ride_=thing(opt.ride,Vector3.ZERO,1.65)
		me=Vector3(X,1.7,0)
		var all:=0
		var n:=0
		var s:=6.
		while s<LONG-5.:
			if opt.has("flip"):
				# Flowers along the floor, then along the ceiling.
				var up_:bool=n%2==1
				for k in 4:
					add(s+k*.85,"pick",pick_name(),0,2.95 if up_ else .55,.36,{"r":.62})
					all+=3
				add(s+4.4,"bump",opt.bump[0],0,3.1 if up_ else .42,.85,{"r":.52,"over":up_})
				s+=6.0
			else:
				for k in 4:
					add(s+k*.85,"pick",pick_name(),0,line(s+k*.85),.34,{"r":.60})
					all+=3
				if n:
					var high:=line(s+4.2)
					var over:=high<1.75
					add(s+4.2,"bump",opt.bump[n%opt.bump.size()],0,high+(1.45 if over else -1.45),.9,{"r":.52,"over":over})
				s+=5.2
			n+=1
		for i in 46:
			var top:bool=opt.has("flip") and i%2
			add(i*2.3-3.,"side",opt.side[i%opt.side.size()],0,3.75 if top else -.15,rng.randf_range(.9,1.5),{"deep":-rng.randf_range(.9,2.6),"over":top})
		for i in 9:add(i*12.,"side","thing_cloud" if opt.has("roofs") or opt.has("flip") else opt.side[0],0,rng.randf_range(2.,3.8) if not opt.has("flip") else 1.8,1.2,{"deep":-5.5})
		add(LONG,"end","gate",0,1.5,3.4,{"turn":-60.})
		sort_course()
		goal=all*.74
	func _at_(e:Dictionary)->Vector3:
		var p:=Vector3(X+e.s-went,e.y,e.get("deep",0.))
		if not still and e.kind=="bump":
			if opt.has("bob"):p.y+=sin(clock*1.5+e.s)*.42
			elif opt.has("rise"):p.y+=fposmod(clock*.5+e.s,1.)*.6-.3
			else:p.y+=sin(clock*2.2+e.s)*.10
		return p
	func down(_p:Vector3)->void:
		lifting=true
		if opt.has("flip"):
			turned=-turned
			ring_out("select",1.6 if turned<0. else 1.)
			puff("petal",(me+Vector3(0,.5,0))*u,8)
	func up(_p:Vector3)->void:lifting=false
	func go(dt:float)->void:
		hurt=maxf(0.,hurt-dt)
		went+=dt*speed*(.5 if hurt>0. else 1.)
		if not _down and not botting:lifting=false
		if opt.has("flip"):v-=turned*9.*dt
		else:v+=(7.5 if lifting else -5.2)*dt
		v=clampf(v,-2.7,2.7)
		me.y+=v*dt
		var low:=.12
		var high:=2.55 if not opt.has("flip") else 2.6
		if me.y<low or me.y>high:
			me.y=clampf(me.y,low,high)
			v=0.
		stand(dt)
		var tilt:=clampf(v*.13,-.3,.3)*(0. if still else 1.)
		ride_.position=(me+Vector3(0,.5 if opt.ride=="bubble" else 0.,0))*u
		ride_.rotation=Vector3(0,PI*.5,tilt) if opt.ride!="bubble" else Vector3(0,clock*.3,tilt)
		lay_out(11.,_at_,4.5)
		for i in next_:
			var e:Dictionary=course[i]
			if e.node!=null and e.get("over",false) and (opt.has("flip") or opt.has("roofs")) and e.kind!="pick":e.node.rotation.z=PI if opt.has("flip") else 0.
			if e.gone or e.node==null or e.kind=="side":continue
			var p:=_at_(e)
			if e.kind=="end":
				if p.x<X+.3:
					e.gone=true
					finish_line()
				continue
			if Vector2(p.x-X,p.y-me.y-.45).length()>e.r:continue
			if e.kind=="bump":
				bad(e.name,me+Vector3(0,1.,0))
				v=-signf(p.y-me.y-.45)*1.6
				e.gone=true
				if not still:squash(e.node,.25)
			else:
				good(3,me+Vector3(0,1.1,0))
				away(e)
		see(Vector3(0,1.75,5.9),Vector3(0,1.6,0))
	var botting:=false
	func bot()->void:
		botting=true
		for e in course:
			if e.gone or e.kind!="pick" or X+e.s-went<X-.1:continue
			if opt.has("flip"):
				if (e.y>1.5)!=(turned<0.) and e.s-went<3.:down(Vector3.ZERO)
			else:lifting=e.y-.45>me.y+v*.22
			return

# --- under a generous sky -------------------------------------------------------------
class Catch extends "res://play/dream.gd":
	const TIME := 45.
	var held:Node3D
	var rain:Array=[]
	var stack:Array=[]
	var order_:=0
	var sign_:Node3D
	var again:=0.
	var drop_in:=.8
	var step_:=0
	func open()->void:
		clip="work"
		held=thing(opt.hold,Vector3.ZERO,1.15 if opt.hold!="blanket" else 1.5)
		var ground:=shape3(disc_mesh(),Color(Story.DREAMS[id][5]).darkened(.2),Vector3(0,-.03,0)*u,Vector3(8.4,.04,4.)*u)
		ground.layers=1
		for i in 12:
			var far_:=i%2==0
			thing(opt.side[i%opt.side.size()],Vector3((i-5.5)*.95,rng.randf_range(2.4,3.9) if opt.side[i%opt.side.size()]=="thing_cloud" else -.02,-1.3-.7*float(far_)),rng.randf_range(.8,1.35),rng.randf_range(-30.,30.))
		limit=TIME
		left_=TIME
		turns=999
		goal=58. if not opt.has("stack") else 80.
		if opt.has("order"):_ask()
		see(Vector3(0,1.9,5.9),Vector3(0,1.62,0))
	func _ask()->void:
		order_=(order_+rng.randi_range(1,2))%3
		again=7.
		if sign_:sign_.queue_free()
		sign_=thing(opt.pick[order_],Vector3.ZERO,.42)
	func down(_p:Vector3)->void:want.x=clampf(aim(0.).x/u,-2.9,2.9)
	func move(_p:Vector3,_by:Vector3)->void:down(_p)
	func _spawn()->void:
		step_+=1
		var bad_:bool=not opt.bump.is_empty() and step_%5==4
		var gold:bool=opt.has("gold") and step_%9==8
		var k:int=step_%opt.pick.size() if opt.has("song") else rng.randi_range(0,opt.pick.size()-1)
		var name_:String=opt.bump[0] if bad_ else opt.pick[k]
		var x:=clampf(want.x+rng.randf_range(-2.,2.),-2.6,2.6)
		rain.append({"name":name_,"k":k,"bad":bad_,"gold":gold,"x":x,"y":4.5,"swing":rng.randf()*TAU,"fast":rng.randf_range(1.35,1.8)*(1.+.3*(1.-left_/TIME)),"node":thing(name_,Vector3(x,4.5,0),.62 if gold else (.66 if bad_ else .46))})
	func go(dt:float)->void:
		hurt=maxf(0.,hurt-dt)
		drop_in-=dt
		if drop_in<=0. and left_>2.2:
			drop_in=lerpf(.56,.86,left_/TIME)
			_spawn()
		me.x=lerpf(me.x,want.x,1.-exp(-dt*9.))
		_turn=clampf((want.x-me.x)*.9,-.8,.8)
		stand(dt)
		var high:=1.28 if opt.hold=="brolly" else .78
		held.position=(me+Vector3(0,high,.0 if opt.hold=="brolly" else .42))*u
		held.rotation=Vector3(0,0,clampf((me.x-want.x)*.25,-.3,.3))
		for i in stack.size():stack[i].position=held.position+Vector3(sin(clock*2.+i*.5)*.012*i*float(not still),.07+.085*i,0)*u
		if opt.has("order"):
			again-=dt
			if again<=0.:_ask()
			sign_.position=(me+Vector3(0,1.75+.05*sin(clock*4.)*float(not still),0))*u
		for r in rain.duplicate():
			r.y-=r.fast*dt
			var x:float=r.x+(0. if still else sin(clock*1.6+r.swing)*.22)
			r.node.position=Vector3(x,r.y,.3)*u
			if not still:r.node.rotation=Vector3(sin(clock*2.+r.swing)*.3,clock*1.4+r.swing,0)
			var top:float=high+.09+.085*stack.size()
			if r.y<top and r.y>top-.45 and absf(x-me.x)<(.70 if opt.hold in ["blanket","brolly"] else .58):_got(r)
			elif r.y<.0:
				rain.erase(r)
				if not r.bad and not opt.has("order"):streak=0
				puff("sparkle",r.node.position,4)
				r.node.queue_free()
	func _got(r:Dictionary)->void:
		rain.erase(r)
		var over_:=me+Vector3(0,1.5,0)
		if r.bad:
			bad(r.name,over_)
			for s in stack:
				puff("crumb",s.position,3)
				s.queue_free()
			stack.clear()
		elif opt.has("stack"):
			good(1,over_)
			stack.append(r.node)
			r.node.rotation=Vector3.ZERO
			if stack.size()>=opt.stack:
				good(20,over_,"Breakfast!")
				puff("confetti",held.position,20)
				for s in stack:s.queue_free()
				stack.clear()
			return
		elif opt.has("order"):
			if r.k==order_:good(5,over_,"Yes!")
			else:miss(over_*u,"Not that one")
		elif opt.has("song"):
			streak+=1
			gain(2 if streak<8 else 3,over_*u)
			play.main.sound.note(pow(2.,Story.SONG[(streak-1)%Story.SONG.size()]/12.))
			puff("note",held.position,3)
		else:good(8 if r.gold else 2,over_,"Golden!" if r.gold else "")
		r.node.queue_free()
	func bot()->void:
		var low:=INF
		for r in rain:
			if r.bad or opt.has("order") and r.k!=order_:continue
			if r.y<low and r.y>.8:
				low=r.y
				want.x=r.x

# --- a line that grows ------------------------------------------------------------------
class Lead extends "res://play/dream.gd":
	const TIME := 90.
	const WIDE := Vector2(3.3,2.0)
	const HOME := Vector3(0,0,-1.75)
	var all:Array=[] # every friend: {node,p,state}
	var line_:Array=[]
	var trail:Array=[]
	var balls:Array=[]
	var left_home:=0
	var out_:=0
	func open()->void:
		clip="work"
		limit=TIME
		left_=TIME
		turns=999
		out_=opt.n
		ground_()
		thing(opt.nest,HOME,{"bigtree":2.9,"pen":2.1}.get(opt.nest,1.25))
		var cast:Array=opt.friend
		if cast.is_empty():cast=Story.friends().slice(0,19).map(func(f):return "nook_%s_%s"%[Story.HERE,f])
		for i in out_:
			var n:=thing(cast[i%cast.size()],Vector3.ZERO,.62 if opt.friend.is_empty() else .44)
			for part in ["Asleep"]:
				var shut:=n.find_child(part,true,false)
				if shut:shut.hide()
			n.hide()
			all.append({"node":n,"p":Vector3.ZERO,"state":"wait","i":i})
		for i in opt.bump.size()*3:
			balls.append({"node":thing(opt.bump[0],Vector3.ZERO,.5),"z":-.6+i*.95,"x":-4.-i*1.7,"v":1.15+.2*i})
		goal=(6.*out_+18.)*.86
		me=Vector3(0,0,1.2)
		want=me
		if opt.has("dark"):
			_light.light_energy=2.4
			_light.omni_range=1.7*u
		see(Vector3(0,4.9,5.1),Vector3(0,.05,.25))
	func ground_()->void:
		var g:=shape3(disc_mesh(),Color(opt.ground),Vector3(0,-.04,0)*u,Vector3(8.6,.06,6.)*u)
		g.layers=1
		var edge_:=shape3(disc_mesh(),Color(opt.ground).darkened(.16),Vector3(0,-.16,0)*u,Vector3(8.9,.16,6.3)*u)
		edge_.layers=1
		var rows:=[]
		for i in 90:
			var a:=i*2.39996
			var r:=sqrt(i/90.)
			rows.append([Vector3(sin(a)*r*4.1,-.005,cos(a)*r*2.85)*u,Vector3(.05,.02,.05)*u*(1.+.6*(i%3)),[Color(opt.ground).lightened(.28),Color(opt.ground).darkened(.10),Color("#FFE9A8")][i%3]])
		sprinkle(rows)
		for i in 10:
			var a:=PI*.62+i*PI*1.76/10.
			thing(opt.side[i%opt.side.size()],Vector3(sin(a)*4.0,0,cos(a)*2.75),rng.randf_range(.6,.95),rng.randf_range(-30.,30.))
	func _free_spot()->Vector3:
		for t in 60:
			var p:=Vector3(rng.randf_range(-WIDE.x,WIDE.x),0,rng.randf_range(-.9,WIDE.y))
			if p.distance_to(me)>1.1 and p.distance_to(HOME)>1.3 and not all.any(func(f):return f.state=="out" and f.p.distance_to(p)<.7):return p
		return Vector3(2.,0,1.)
	func at_once()->int:return 1 if opt.friend.is_empty() else (5 if opt.has("dark") else 3)
	func down(p:Vector3)->void:want=Vector3(clampf(p.x/u,-WIDE.x,WIDE.x),0,clampf(p.z/u,-1.9,WIDE.y))
	func move(p:Vector3,_by:Vector3)->void:down(p)
	func walk(dt:float)->void:
		var to:=want-me
		var pace_:=minf(2.5,to.length()*4.)
		clip="climb" if pace_>.35 else "work"
		if pace_>.05:
			me+=to.normalized()*minf(pace_*dt,to.length())
			if to.length()>.08:_turn=atan2(to.x,to.z)
		stand(dt)
		if trail.is_empty() or trail[0].distance_to(me)>.05:
			trail.push_front(me)
			if trail.size()>400:trail.pop_back()
	func bring_out()->void:
		while all.filter(func(f):return f.state=="out").size()<at_once():
			var some:=all.filter(func(f):return f.state=="wait")
			if some.is_empty():return
			var f:Dictionary=some[0]
			f.p=_free_spot()
			f.state="out"
			f.node.position=f.p*u
			f.node.show()
			puff("sparkle",f.p*u,6)
	func go(dt:float)->void:
		hurt=maxf(0.,hurt-dt)
		walk(dt)
		bring_out()
		for f in all:
			var n:Node3D=f.node
			match f.state:
				"out":
					var near_:bool=f.p.distance_to(me)<.60
					var hop_:=0. if still else absf(sin(clock*3.5+f.i))*.07
					n.position=(f.p+Vector3(0,hop_,0))*u
					if opt.has("dark"):
						# Only a wink now and then, until she is near.
						var seen:float=clampf((1.5+.17*line_.size()+.1*left_home-f.p.distance_to(me))*4.,0.,1.)
						n.visible=seen>.1 or fposmod(clock*.5+f.i*.37,1.)<.16
					if near_:
						f.state="line"
						n.show()
						line_.append(f)
						good(2,f.p+Vector3(0,.8,0))
						puff("heart",f.p*u,6)
				"line":
					var k:=line_.find(f)
					var back_:=int((k+1)*(.50 if opt.friend.is_empty() else .40)/.05)
					var to:Vector3=trail[mini(back_,trail.size()-1)]
					var was:Vector3=f.p
					f.p=f.p.lerp(to,1.-exp(-dt*12.))
					var step:Vector3=f.p-was
					n.position=(f.p+Vector3(0,0. if still else absf(sin(clock*9.+k*.8))*minf(.09,step.length()*4.),0))*u
					if step.length()>.002:n.rotation.y=lerp_angle(n.rotation.y,atan2(step.x,step.z),1.-exp(-dt*9.))
				"home":
					f.p=f.p.lerp(f.nest,1.-exp(-dt*6.))
					n.position=(f.p+Vector3(0,0. if still else absf(sin(clock*4.+f.i))*.06,0))*u
					n.rotation.y=lerp_angle(n.rotation.y,0.,1.-exp(-dt*5.))
		for b in balls:
			b.x+=b.v*dt
			if b.x>4.6:
				b.x=-4.6
				b.z=rng.randf_range(-.8,1.8)
			b.node.position=Vector3(b.x,.02,b.z)*u
			if not still:b.node.rotation.z=-b.x*3.
			for k in line_.size():
				if hurt<=0. and Vector2(line_[k].p.x-b.x,line_[k].p.z-b.z).length()<.36:
					bad(opt.bump[0],line_[k].p+Vector3(0,.8,0))
					for f in line_.slice(k):
						f.state="out"
						f.p=_free_spot()
					line_=line_.slice(0,k)
					break
		if opt.has("dark"):_light.omni_range=lerpf(_light.omni_range,(1.9+.22*line_.size()+.16*left_home)*u,1.-exp(-dt*2.))
		if not line_.is_empty() and me.distance_to(HOME)<1.0 and (not opt.friend.is_empty() or line_.size()==out_):deliver()
	func deliver()->void:
		var n:=line_.size()
		for f in line_:
			f.state="home"
			var a:=left_home*2.4
			f["nest"]=HOME+Vector3(sin(a)*.5*(1.+.06*left_home),.10,cos(a)*.30+.35) if not opt.friend.is_empty() else HOME+Vector3(-3.+left_home*.34,0,.75+.35*(left_home%2))
			left_home+=1
		line_.clear()
		good(4*n+mini(18,n*n/2),HOME+Vector3(0,1.3,0),"Home!")
		puff("confetti",(HOME+Vector3(0,.8,0))*u,18+n)
		if left_home>=out_:finish_line()
	func used(wait_:=.8)->void:
		turns=1 # the last one is home: no more rounds
		super(wait_)
	func bot()->void:
		var near_:=INF
		if line_.size()>=(out_ if opt.friend.is_empty() else 4) or all.all(func(f):return f.state in ["line","home"]):
			want=HOME+Vector3(0,0,.6)
			return
		for f in all:
			if f.state=="out" and f.p.distance_to(me)<near_:
				near_=f.p.distance_to(me)
				want=f.p

# --- a flock with its own ideas ------------------------------------------------------------
class Herd extends Lead:
	const GATE := .80 # half the way in
	func at_once()->int:return 99
	func go(dt:float)->void:
		walk(dt)
		bring_out()
		for f in all:
			if f.state=="home":
				f.p=f.p.lerp(f.nest,1.-exp(-dt*3.))
				f.node.position=(f.p+Vector3(0,0. if still else absf(sin(clock*3.+f.i))*.05,0))*u
				f.node.rotation.y=lerp_angle(f.node.rotation.y,0.,1.-exp(-dt*4.))
				continue
			var v:Vector3=f.get("v",Vector3.ZERO)
			var off_:Vector3=f.p-me
			var d:=off_.length()
			if d<1.25:v+=(off_.normalized()+(HOME-f.p).normalized()*.7)*(1.25-d)*9.*dt # away from her, and a little bit home
			for g in all:
				if g!=f and g.state=="out":
					var gap:Vector3=f.p-g.p
					if gap.length()<.55:v+=gap.normalized()*(.55-gap.length())*7.*dt
			var clover:float=f.p.distance_to(HOME) # they can smell it from here
			if clover<2.6:v+=(HOME-f.p).normalized()*(2.6-clover)*1.6*dt
			v*=exp(-dt*1.9)
			f.p+=v*dt
			if absf(f.p.x)>WIDE.x:
				f.p.x=signf(f.p.x)*WIDE.x
				v.x*=-.6
				v.z+=.25*signf(-f.p.z)
			if f.p.z>WIDE.y:
				f.p.z=WIDE.y
				v.z*=-.6
			if f.p.z<-1.5:
				f.p.z=-1.5
				v.z=absf(v.z)*.5
			f["v"]=v
			var bounce_:=0. if still else absf(sin(clock*(3.+v.length()*5.)+f.i))*minf(.16,.03+v.length()*.1)
			f.node.position=(f.p+Vector3(0,bounce_,0))*u
			if v.length()>.12:f.node.rotation.y=lerp_angle(f.node.rotation.y,atan2(v.x,v.z),1.-exp(-dt*7.))
			if Vector2(f.p.x-HOME.x,f.p.z-HOME.z).length()<GATE+.1:
				f.state="home"
				f["nest"]=HOME+Vector3(-.55+.37*(left_home%4),.04,-.18+.34*(left_home/4))
				left_home+=1
				good(8,f.p+Vector3(0,.9,0),"Baa!")
				puff("heart",f.p*u,9)
		if left_home>=out_:finish_line()
	func bot()->void:
		var near_:=INF
		for f in all:
			if f.state!="out":continue
			var d:float=f.p.distance_to(HOME)
			if d<near_:
				near_=d
				var behind_:Vector3=f.p+(f.p-HOME).normalized()*.75
				# Around it, not through it.
				if (me-f.p).normalized().dot((f.p-HOME).normalized())<.3:
					var side_:Vector3=(f.p-HOME).normalized().rotated(Vector3.UP,PI*.5)
					behind_=f.p+side_*1.5*(1. if side_.dot(me-f.p)>=0. else -1.)+(f.p-HOME).normalized()*.95
				want=Vector3(clampf(behind_.x,-WIDE.x-.3,WIDE.x+.3),0,clampf(behind_.z,-1.9,WIDE.y+.4))
