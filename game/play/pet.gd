extends Node3D
## One living pet. Every part is a spring that chases a pose, so nothing snaps
## and the ears and tail always arrive a moment late. play/pets.gd decides what
## the pet does; this file decides how it looks doing it.
const Pets := preload("res://play/pets_data.gd")
const DIR := "res://assets/play/"
const BIRDS := ["duckling","chick","owl","penguin","parrot"]
const UPRIGHT := ["duckling","chick","owl","penguin","parrot","mushroom","fairy"]
const BLOBS := ["slime","ghost","cloud_bunny"]
# channel: [stiffness, damping]. Low damping means follow-through.
const LOOSE := {"ex":[120.,7.],"ez":[120.,8.],"tx":[70.,6.],"ty":[80.,6.],"tz":[70.,6.],"sq":[260.,13.],"wl":[190.,13.],"mo":[300.,28.],"hx":[130.,16.],"hy":[110.,16.],"hz":[110.,14.]}
const STIFF := [260.,25.]
const CHANNELS := ["y","sq","bx","by","bz","hx","hy","hz","ex","ez","tx","ty","tz","l0","l1","l2","l3","u0","u1","u2","u3","wl","mo","z","lx"]
const LEGS := ["LegFL","LegFR","LegBL","LegBR"]

var id:=""
var acting:="" # the trick or act being shown
var act_time:=0.
var act_long:=0.
var mood:=0. # 0 calm, 1 overjoyed; fades by itself
var sleepy:=0.
var foam:=0.
var pace:=0. # metres a second over the floor
var calm:=false # reduced motion
var look:=Vector2.ZERO # where the head wants to turn, in radians
var munch:=false
var rest:="" # "", sit, down, sleep: the pose it keeps while standing still
var seen:=1.
var hop:=0. # extra height while jumping onto things
var _spin:=0. # whole turns, not a spring
var _tip:=0.
var _t:=0.
var _phase:=0.
var _x:={}
var _v:={}
var _goal:={}
var _joints:={}
var _home:={}
var _rig:=Node3D.new()
var _coat:ShaderMaterial
var _blink:=2.
var _wink:=0.
var _idle_in:=3.
var _idle:=""
var _idle_t:=0.
var _idle_long:=1.
var _idle_side:=1.
var _worn:={}
var _dice:=RandomNumberGenerator.new()

func _init(which:String)->void:
	id=which
	_dice.randomize()
	add_child(_rig)
	var body:Node3D=load(DIR+"pet_"+id+".scn").instantiate()
	_rig.add_child(body)
	for n in body.find_children("*","Node3D",true,false):
		if n is MeshInstance3D:
			var m:Material=n.mesh.surface_get_material(0)
			if m is ShaderMaterial:
				if _coat==null:_coat=m.duplicate()
				n.set_surface_override_material(0,_coat)
			continue
		_joints[String(n.name)]=n
		_home[String(n.name)]=n.transform
	for c in CHANNELS:
		_x[c]=0.
		_v[c]=0.

func joint(name_:String)->Node3D:return _joints.get(name_)
func height()->float:
	var h:Node3D=_joints.Hat
	return (global_transform.affine_inverse()*h.global_position).y
func head_at()->Vector3:return _joints.Face.global_position

# --- looks -------------------------------------------------------------------
func dye(colours:Array)->void:
	for i in 3:_coat.set_shader_parameter(["fur","belly","mark"][i],Color(colours[i] if i<colours.size() and not str(colours[i]).is_empty() else Pets.LIST[id].colours[i]))

func wear(things:Dictionary,colours:={})->void:
	for slot in _worn:_worn[slot].free()
	_worn.clear()
	for slot in things:
		var kind:String=things[slot]
		var made:Node3D=load(DIR+"petwear_"+kind+".scn").instantiate()
		_joints[Pets.SLOTS[slot][1]].add_child(made)
		_worn[slot]=made
		var hex:String=colours.get(kind,"")
		if hex.is_empty():continue
		var own:=Color(Pets.WEAR[kind][2])
		for m:MeshInstance3D in made.find_children("*","MeshInstance3D",true,false):
			for i in m.mesh.get_surface_count():
				var mat:=m.mesh.surface_get_material(i)
				if not mat is StandardMaterial3D or not Color(mat.albedo_color,1.).is_equal_approx(own):continue
				mat=mat.duplicate()
				mat.albedo_color=Color(Color(hex),mat.albedo_color.a)
				if mat.emission_enabled:mat.emission=Color(hex)
				m.set_surface_override_material(i,mat)

# --- asking for things ---------------------------------------------------------
func act(name_:String,seconds:float)->void:
	acting=name_
	act_time=0.
	act_long=seconds
	_idle=""
func stop()->void:acting=""
func joy(amount:=1.)->void:mood=maxf(mood,amount)
## A soft bump: it squashes and springs back.
func squish(much:=1.)->void:_v.sq-=2.6*much
func fidget(kind:String)->void:
	_idle=kind
	_idle_t=0.
	_idle_side=1. if _dice.randf()<.5 else -1.
	_idle_long={"look":1.8,"ear":.7,"scratch":1.8,"yawn":2.2,"stretch":2.2,"sniff":1.9,"wag":1.8,"tilt":1.7,"groom":2.6,"bounce":1.1,"shake":1.2,"shiver":.8,"flap":1.2,"turn":1.6}.get(kind,1.6)*_dice.randf_range(.85,1.2)

# --- every frame ---------------------------------------------------------------
func _process(dt:float)->void:
	if dt<=0.:return
	dt=minf(dt,.05)
	_t+=dt
	mood=move_toward(mood,0.,dt*.16)
	for c in CHANNELS:_goal[c]=0.
	_goal.wl=.0
	_spin=0.
	_tip=0.
	seen=1.
	if not acting.is_empty():
		act_time+=dt
		if act_time>=act_long:acting=""
	_breathe()
	if pace>.04:_walk(dt)
	elif acting.is_empty():
		_settle_down()
		_fidgets(dt)
	if not acting.is_empty():_perform(clampf(act_time/act_long,0.,1.))
	if munch:
		_goal.hx+=.42+sin(_t*13.)*.10
		_goal.mo=.5+.5*sin(_t*13.)
		_goal.tz+=sin(_t*9.)*.4
	if mood>.05 and acting.is_empty() and rest!="sleep": # a happy pet cannot hold still
		_goal.tz+=sin(_t*(11. if not calm else 5.))*.55*mood
		_goal.y+=absf(sin(_t*7.))*.022*maxf(0.,mood-.45)*(0. if calm or pace>.04 else 1.)
		_goal.mo=maxf(_goal.mo,.85*smoothstep(.35,.7,mood))
		_goal.wl+=absf(sin(_t*9.))*.5*mood
		_goal.hz+=sin(_t*3.5)*.10*mood
	_goal.hy+=clampf(look.x,-.85,.85)
	_goal.hx+=clampf(look.y,-.5,.4)
	_step(dt)
	_eyes(dt)
	_apply()

func _breathe()->void:
	var slow:=1.4 if rest=="sleep" else 2.3
	_goal.sq=sin(_t*slow)*(.030 if rest=="sleep" else .016)*(.5 if calm else 1.)
	_goal.ex=sin(_t*slow-.6)*.04
	_goal.tz=sin(_t*1.7)*.16
	_goal.ty=sin(_t*1.1)*.10
	if Pets.LIST[id].gait=="float":_goal.y=.055+sin(_t*1.9)*.016*(.4 if calm else 1.)
	if id=="fairy":_goal.wl=.35+sin(_t*(26. if not calm else 6.))*.35
	if id=="dragon" or id=="ghost":_goal.wl=.12+sin(_t*2.1)*.12

func _walk(dt:float)->void:
	var gait:String=Pets.LIST[id].gait
	var rush:=clampf(pace/1.4,.35,1.6)
	var lively:=.45 if calm else 1.
	match gait:
		"trot":
			_phase+=dt*(8.+pace*7.5)
			var s:=sin(_phase)
			for i in 4:
				var k:=s if i in [0,3] else -s
				_goal["l%d"%i]=k*.62*rush
				_goal["u%d"%i]=maxf(0.,cos(_phase)*(1. if i in [0,3] else -1.))*.016*rush
			_goal.y+=absf(cos(_phase))*.016*rush*lively
			_goal.bz=s*.05*lively
			_goal.bx=-.04+cos(_phase*2.)*.035*rush*lively
			_goal.hz=-s*.07*lively
			_goal.hx=-.05-cos(_phase*2.)*.05*rush
			_goal.ex+=-.22*rush+cos(_phase*2.)*.20
			_goal.tx+=-.25+cos(_phase*2.)*.18
			_goal.tz+=s*.42
		"hop":
			_phase+=dt*(5.2+pace*3.4)
			var up:=absf(sin(_phase))
			var fall:=cos(_phase)*signf(sin(_phase)) # rising then falling
			_goal.y+=up*.075*rush*lively
			_goal.sq+=(up-.45)*.24*lively
			_goal.bx=-fall*.22*lively
			_goal.hx=fall*.14
			for i in 4:_goal["l%d"%i]=(fall*.9 if i<2 else -fall*1.0)*rush
			_goal.ex+=-fall*.5
			_goal.wl+=up*.8
			_goal.tx+=fall*.3
		"waddle":
			_phase+=dt*(8.+pace*7.)
			var s:=sin(_phase)
			_goal.bz=s*.17*lively
			_goal.hz=-s*.10*lively
			_goal.by=s*.10
			_goal.y+=absf(cos(_phase))*.012*lively
			_goal.l2=-s*.60*rush
			_goal.l3=s*.60*rush
			_goal.u2=maxf(0.,s)*.014
			_goal.u3=maxf(0.,-s)*.014
			_goal.l0=s*.4
			_goal.l1=-s*.4
			_goal.wl+=.30+absf(s)*.25
			_goal.tz+=s*.5
		"bounce":
			_phase+=dt*(5.+pace*3.2)
			var up:=absf(sin(_phase))
			_goal.y+=up*.095*rush*lively
			_goal.sq+=(up-.38)*.46*lively
			_goal.bx=-cos(_phase)*signf(sin(_phase))*.16
			for i in 4:_goal["l%d"%i]=(.5 if i<2 else -.5)*up*rush
			_goal.ez+=up*.3
		_:
			_phase+=dt*4.
			_goal.y+=.02+sin(_phase)*.018
			_goal.bx=.16*rush
			_goal.hx=-.14*rush
			_goal.bz=sin(_phase*.7)*.08
			_goal.ex+=-.35*rush
			_goal.tx+=-.3
			_goal.l2=.5
			_goal.l3=.35

func _settle_down()->void:
	match rest:
		"sit":_sit(1.)
		"down":_lie(1.)
		"sleep":
			_lie(1.)
			_goal.hx+=.20
			_goal.hz+=.16
			_goal.ty+=.75
			_goal.ex+=.25

func _sit(k:float)->void:
	if id in BLOBS:
		_goal.sq-=.14*k
		return
	if id in UPRIGHT:
		_goal.y-=.030*k
		_goal.l2=-1.35*k
		_goal.l3=-1.35*k
		return
	_goal.bx-=.46*k
	_goal.y-=.034*k
	_goal.hx+=.34*k
	_goal.l2-=1.15*k
	_goal.l3-=1.15*k
	_goal.tx+=.5*k

func _lie(k:float)->void:
	if id in BLOBS:
		_goal.sq-=.24*k
		return
	if id in UPRIGHT:
		_goal.y-=.036*k
		_goal.l2=-1.45*k
		_goal.l3=-1.45*k
		_goal.hx+=.12*k
		return
	_goal.y-=float(_home.LegFL.origin.y)*.62*k
	for i in 4:_goal["l%d"%i]+=(-1.42 if i<2 else -1.25)*k
	_goal.hx+=.10*k

## Small things it does of its own accord. Each one runs at its own length,
## side and strength, so no two look the same.
func _fidgets(dt:float)->void:
	if rest=="sleep":
		_idle=""
		if fmod(_t,7.)<.4:_goal.ex+=sin(_t*30.)*.3 # dreaming
		return
	if _idle.is_empty():
		_idle_in-=dt
		if _idle_in>0.:return
		_idle_in=_dice.randf_range(1.6,4.6)
		var bag:=["look","look","ear","tilt","tilt","sniff","wag","wag","bounce","stretch","yawn","groom","shake"]
		if id not in UPRIGHT and id not in BLOBS and rest!="down":bag.append_array(["scratch","turn"])
		if id in BIRDS or id in ["dragon","fairy"]:bag.append_array(["flap","flap"])
		if calm:bag=["look","tilt","ear"]
		if sleepy>.5:bag=["yawn","yawn","stretch","look"]
		fidget(bag[_dice.randi()%bag.size()])
	_idle_t+=dt
	var k:=_idle_t/_idle_long
	if k>=1.:
		_idle=""
		return
	var swell:=sin(PI*k)
	var ease_:=smoothstep(0.,.25,k)*(1.-smoothstep(.75,1.,k))
	match _idle:
		"look":
			_goal.hy+=_idle_side*.62*ease_*(1. if k<.5 else -.7)
			_goal.ez+=.16*ease_
			_goal.lx=_idle_side*(1. if k<.5 else -1.)
		"tilt":
			_goal.hz+=_idle_side*.36*ease_
			_goal.ex+=-.12*ease_
		"ear":_goal.ez+=sin(k*TAU*3.)*.42*(1.-k)
		"sniff":
			_goal.hx+=.42*ease_+sin(_t*21.)*.035
			_goal.hy+=sin(k*TAU)*.36
		"wag":
			_goal.tz+=sin(_t*17.)*.75*ease_
			_goal.bz+=sin(_t*17.)*.045*ease_
			_goal.mo=.7*ease_
		"bounce":
			_goal.y+=absf(sin(k*TAU))*.04
			_goal.sq+=sin(k*TAU*2.)*.10
			_goal.mo=.8*ease_
		"stretch":
			_goal.bx+=.34*ease_
			_goal.y-=.018*ease_
			_goal.l0-=.85*ease_
			_goal.l1-=.85*ease_
			_goal.hx-=.40*ease_
			_goal.tx-=.6*ease_
			_goal.wl+=1.1*ease_
			_goal.mo=.4*swell
		"yawn":
			_goal.hx-=.34*ease_
			_goal.mo=smoothstep(.2,.45,k)*(1.-smoothstep(.65,.85,k))*1.25
			_goal.sq+=.07*ease_
			_goal.ex+=.35*ease_
		"groom":
			_goal.hy+=_idle_side*.55*ease_
			_goal.hx+=.34*ease_+sin(_t*9.)*.09*ease_
			_goal["l%d"%(0 if _idle_side<0. else 1)]-=1.0*ease_
			_goal.wl+=.35*ease_
		"shake":
			_goal.by+=sin(_t*34.)*.22*swell
			_goal.hz+=sin(_t*34.+1.)*.24*swell
			_goal.ez+=sin(_t*34.)*.5*swell
		"scratch":
			_goal.hz+=_idle_side*.36*ease_
			_goal.bz-=_idle_side*.10*ease_
			_goal["l%d"%(2 if _idle_side>0. else 3)]-=(1.5+sin(_t*30.)*.35)*ease_
			_goal["u%d"%(2 if _idle_side>0. else 3)]+=.05*ease_
		"turn":
			_goal.hy+=_idle_side*.8*ease_
			_goal.by+=_idle_side*.30*ease_
			_goal.ty+=-_idle_side*.7*ease_
		"flap":
			_goal.wl+=absf(sin(_t*22.))*1.25*ease_
			_goal.y+=.012*ease_

## Tricks and special moves. k runs from 0 to 1.
func _perform(k:float)->void:
	var hold:=smoothstep(0.,.18,k)*(1.-smoothstep(.82,1.,k))
	var t:=act_time
	var joyful:=true
	match acting:
		"sit":_sit(hold)
		"down":_lie(hold)
		"paw":
			_sit(hold)
			_raise(1,1.35*hold+sin(t*7.)*.10*hold)
			_goal.hz+=-.16*hold
		"wave":
			_sit(hold*.8)
			_raise(1,(1.75+sin(t*13.)*.38)*hold)
			_goal.wl=(1.25+sin(t*13.)*.4)*hold
			_goal.hz+=sin(t*6.)*.12*hold
		"five":
			_sit(hold*.7)
			_raise(1,(1.1+.9*sin(PI*smoothstep(.25,.75,k)))*hold)
			_goal.y+=.05*sin(PI*smoothstep(.35,.7,k))
		"spin":
			_spin=TAU*2.*smoothstep(0.,1.,k)
			_goal.y+=.045*sin(PI*k)
			_goal.wl+=.9*hold
			_goal.ez+=.4*hold
		"roll":
			_lie(hold)
			_tip=TAU*smoothstep(.14,.86,k)
		"boop":
			_lie(hold)
			_tip=PI*.5*smoothstep(.10,.24,k)*(1.-smoothstep(.80,.93,k))
			sleepy=1. if k>.2 and k<.78 else 0.
			_goal.l0+=.5*hold
			_goal.l2+=.5*hold
			joyful=k>.8
		"beg":
			_stand(hold)
			_goal.l0-=(.7+sin(t*9.)*.22)*hold
			_goal.l1-=(.7+sin(t*9.)*.22)*hold
		"dance":
			_goal.by+=sin(t*5.2)*.48*hold
			_goal.bz+=sin(t*10.4)*.13*hold
			_goal.y+=absf(sin(t*10.4))*.045*hold
			_goal.sq+=sin(t*20.8)*.07*hold
			_goal.hz+=sin(t*5.2+.7)*.26*hold
			_goal.wl+=absf(sin(t*10.4))*1.1*hold
			for i in 4:_goal["l%d"%i]+=sin(t*10.4+i*PI*.5)*.55*hold
			_goal.tz+=sin(t*10.4)*.7*hold
			if k>.76:_spin=TAU*smoothstep(.76,.97,k)
		"jump":
			_leap(k,.24)
			for i in 4:_goal["l%d"%i]+=(-1.1 if i<2 else 1.0)*sin(PI*clampf((k-.25)/.5,0.,1.))
			_goal.wl+=1.4*sin(PI*k)
		"bow":
			_goal.bx+=.46*hold
			_goal.y-=.022*hold
			_goal.l0-=.95*hold
			_goal.l1-=.95*hold
			_goal.hx+=.30*hold
		"nod":_goal.hx+=(.10+sin(t*11.)*.34)*hold
		"no":_goal.hy+=sin(t*10.)*.62*hold
		"wiggle":
			_goal.bx+=.22*hold
			_goal.by+=sin(t*17.)*.26*hold
			_goal.bz+=sin(t*17.+.6)*.10*hold
			_goal.tz+=sin(t*17.)*1.0*hold
		"flip":
			_leap(k,.30)
			_goal.z=0.
			_flip(-TAU*smoothstep(.24,.78,k))
		"glide":
			_goal.bx-=.10*hold
			for i in 4:_goal["l%d"%i]+=sin(t*8.+(0. if i in [0,3] else PI))*.55*hold
			_goal.z=-.26*sin(PI*k)
			_goal.hx+=sin(t*8.)*.10*hold
		"chase":
			_spin=TAU*3.*smoothstep(.0,.88,k)
			_goal.hy+=.8*hold
			_goal.by+=.3*hold
			_goal.ty-=.9*hold
			_goal.bz+=sin(t*14.)*.08*hold
			for i in 4:_goal["l%d"%i]+=sin(t*22.+(0. if i in [0,3] else PI))*.5*hold
			if k>.88:_goal.hz+=sin(t*7.)*.36 # dizzy
		"stretch":
			var first:=smoothstep(0.,.15,k)*(1.-smoothstep(.42,.55,k))
			var then:=smoothstep(.45,.6,k)*(1.-smoothstep(.85,1.,k))
			_goal.bx+=.44*first-.20*then
			_goal.l0-=1.0*first
			_goal.l1-=1.0*first
			_goal.l2+=.9*then
			_goal.l3+=.9*then
			_goal.hx-=.45*first+.35*then
			_goal.sq+=.10*(first+then)
			_goal.mo=.6*then
			joyful=false
		"yawn":
			_sit(hold)
			_goal.hx-=.42*hold
			_goal.mo=1.35*smoothstep(.2,.4,k)*(1.-smoothstep(.62,.8,k))
			joyful=false
		"sing":
			_sit(hold*.8)
			_goal.hx-=(.42+sin(t*3.)*.14)*hold
			_goal.hz+=sin(t*3.)*.22*hold
			_goal.mo=absf(sin(t*6.5))*1.2*hold
			_goal.sq+=sin(t*6.5)*.06*hold
			_goal.wl+=.6*hold
		"tiptoe":
			_goal.y+=.028*hold
			for i in 4:_goal["l%d"%i]+=sin(t*7.+(0. if i in [0,3] else PI))*.30*hold
			_goal.hy+=sin(t*2.6)*.5*hold
			_goal.sq+=.09*hold
			_goal.ez+=.25*hold
		"handstand":
			var up:=smoothstep(.08,.32,k)*(1.-smoothstep(.74,.94,k))
			_flip(PI*.94*up)
			_goal.bz+=sin(t*6.)*.10*up
			for i in range(2,4):_goal["l%d"%i]+=sin(t*8.+i*PI)*.6*up
		"peek":
			_sit(hold)
			var hide:=1.-absf(sin(PI*k*2.))
			_goal.hx+=.62*hide*hold
			_raise(0,1.8*hide*hold)
			_raise(1,1.8*hide*hold)
			_goal.wl+=1.5*hide*hold
			sleepy=1. if hide>.55 and hold>.6 else 0.
		"hug":
			_stand(hold)
			_goal.l0-=1.25*hold
			_goal.l1-=1.25*hold
			_goal.wl+=1.1*hold
			_goal.hz+=.26*hold
			_goal.sq+=sin(t*5.)*.05*hold
			sleepy=1. if hold>.8 else 0.
		# --- one of its own for each pet ---
		"pounce":
			var low:=smoothstep(0.,.2,k)*(1.-smoothstep(.46,.52,k))
			_goal.bx+=.20*low
			_goal.y-=.030*low
			_goal.by+=sin(t*20.)*.20*low
			_goal.tz+=sin(t*12.)*.8*low
			_leap(clampf((k-.46)/.42,0.,1.),.20)
			_goal.z=.34*smoothstep(.5,.72,k)*(1.-smoothstep(.86,1.,k))
		"zoom":
			var a:=TAU*3.*smoothstep(0.,1.,k)
			_spin=a
			_goal.z=.34*hold
			_goal.bz=-.22*hold
			_run(t,hold)
		"stuff":
			_goal.sq+=.10*hold
			_goal.hx+=.22*absf(sin(t*9.))*hold
			_goal.mo=absf(sin(t*9.))*hold
			_cheeks(1.+.34*smoothstep(.1,.8,k)*(1.-smoothstep(.9,1.,k)))
		"spring","binky","big_hop":
			var n:=1. if acting=="big_hop" else 3.
			var q:=fmod(k*n,.9999) if n==1. else fposmod(k*n,1.)
			_leap(q,.36 if acting=="big_hop" else .18)
			if acting=="binky":
				_goal.by+=sin(q*TAU)*.75
				_goal.hz+=sin(q*TAU+.5)*.4
				_goal.l2+=1.1*sin(PI*q)
				_goal.l3+=.4*sin(PI*q)
			elif acting=="spring":
				for i in 4:_goal["l%d"%i]+=sin(PI*q)*(.2 if i%2 else -.2)
			else:
				_goal.l0-=1.4*sin(PI*q)
				_goal.l1-=1.4*sin(PI*q)
				_goal.l2+=1.7*sin(PI*q)
				_goal.l3+=1.7*sin(PI*q)
				_goal.z=.4*sin(PI*q)
		"dive":
			_leap(clampf(k/.5,0.,1.),.26)
			_goal.bx+=(-.5 if k<.25 else 1.15)*smoothstep(.0,.2,k)*(1.-smoothstep(.72,.9,k))
			_goal.l2+=.8*hold
			_goal.l3+=.8*hold
			if k>.45 and k<.75:_goal.tz+=sin(t*18.)*1.0
		"arms_up":
			_stand(hold)
			_goal.l0-=(2.5+sin(t*4.)*.12)*hold
			_goal.l1-=(2.5+sin(t*4.)*.12)*hold
			_goal.mo=1.1*hold
			_goal.ez+=.4*hold
		"roll_":pass
		"bury":
			_goal.bx+=.34*hold
			_goal.hx+=.25*hold
			_goal.y-=.012*hold
			_goal.l0+=sin(t*24.)*.9*hold
			_goal.l1-=sin(t*24.)*.9*hold
			_goal.tz+=sin(t*8.)*.3
		"juggle":
			_flip(-PI*.47*hold)
			_goal.y+=.05*hold
			_goal.l0-=(.9+sin(t*9.)*.5)*hold
			_goal.l1-=(.9-sin(t*9.)*.5)*hold
			_goal.hx+=.5*hold
		"splash":
			_goal.sq+=sin(t*18.)*.14*hold
			_goal.y+=absf(sin(t*9.))*.05*hold
			_goal.wl+=absf(sin(t*18.))*1.4*hold
			_goal.bz+=sin(t*9.)*.14*hold
		"flutter":
			_goal.y+=(.16*sin(PI*k)+sin(t*20.)*.012)*hold
			_goal.wl+=(1.1+sin(t*46.)*.7)*hold
			_goal.l2+=sin(t*24.)*.7*hold
			_goal.l3-=sin(t*24.)*.7*hold
		"head_spin":
			_goal.wl+=.2*hold
			_turn_head(TAU*smoothstep(.12,.42,k)-TAU*smoothstep(.55,.9,k))
		"slide":
			_flip(PI*.44*hold)
			_goal.y+=.035*hold
			_goal.wl+=1.2*hold
			_goal.z=.5*sin(PI*smoothstep(.12,.95,k))
			_goal.l2+=sin(t*14.)*.5*hold
			_goal.l3-=sin(t*14.)*.5*hold
		"mud":
			_lie(hold)
			_tip=sin(t*4.4)*1.25*hold
			for i in 4:_goal["l%d"%i]+=sin(t*13.+i*1.6)*.6*hold
		"lick":
			_goal.hx+=(-.15+sin(t*7.)*.36)*hold
			_goal.z=.10*hold
			_goal.mo=1.1*hold
		"rear":
			_stand(hold*1.05)
			_goal.l0-=(1.1+sin(t*10.)*.6)*hold
			_goal.l1-=(1.1-sin(t*10.)*.6)*hold
			_goal.hx-=.1*hold
		"hide":
			var tuck:=smoothstep(.08,.22,k)*(1.-smoothstep(.70,.78,k))
			_goal.y-=.045*tuck
			_shrink(1.-.86*tuck)
			_goal.sq+=sin(t*24.)*.03*tuck
		"sparkle_breath":
			_goal.hx+=(-.45 if k<.35 else .10)*hold
			_goal.sq+=(.14 if k<.35 else -.05)*hold
			_goal.mo=1.25*smoothstep(.33,.4,k)*(1.-smoothstep(.85,.95,k))
			_goal.wl+=1.0*hold
		"rainbow","moonlight","rain","bloom","star_dash":
			_goal.y+=.13*sin(PI*k)
			_goal.sq+=.05*hold
			_goal.wl+=.8*hold
			_goal.hx-=.2*hold
			_goal.ex-=.3*hold
			if acting in ["bloom","star_dash"]:_spin=TAU*2.*smoothstep(.1,.9,k)
			_goal.l2+=.4*hold
			_goal.l3+=.4*hold
		"split":
			_goal.sq+=(-.46 if k<.35 else .5*sin((k-.35)*18.)*(1.-k))*smoothstep(0.,.1,k)
			_leap(clampf((k-.35)/.45,0.,1.),.24)
		"spores","candy":
			_goal.hz+=sin(t*16.)*.22*hold
			_goal.y+=absf(sin(t*8.))*.03*hold
			_goal.wl+=.9*hold
			_goal.l0-=1.6*hold
			_goal.l1-=1.6*hold
			if acting=="candy":_stand(hold)
	if acting=="roll" and id=="hedgehog":_shrink(1.-.55*sin(PI*k))
	if acting=="peek" and id=="ghost":seen=clampf(absf(cos(PI*k*2.)),.08,1.)
	if joyful:mood=maxf(mood,.62*hold)

func _run(t:float,hold:float)->void:
	for i in 4:_goal["l%d"%i]+=sin(t*26.+(0. if i<2 else PI))*.8*hold
	_goal.bx+=sin(t*26.)*.12*hold
	_goal.ex-=.5*hold
func _raise(leg:int,by:float)->void:
	_goal["l%d"%leg]-=by
	_goal.wl+=.35*by
func _stand(k:float)->void: # up on the hind legs
	if id in UPRIGHT or id in BLOBS:
		_goal.y+=.02*k
		_goal.sq+=.10*k
		return
	_goal.bx-=1.02*k
	_goal.hx+=.80*k
	_goal.y+=.022*k
	_goal.tx+=.7*k
func _leap(k:float,high:float)->void:
	var crouch:=smoothstep(0.,.16,k)*(1.-smoothstep(.16,.28,k))
	var air:=sin(PI*clampf((k-.22)/.56,0.,1.))
	var land:=smoothstep(.76,.82,k)*(1.-smoothstep(.82,1.,k))
	hop_goal(air*high*(.5 if calm else 1.))
	_goal.sq+=-.24*crouch+.16*air-.26*land
	_goal.ex+=.5*air
var _air:=0.
func hop_goal(h:float)->void:_air=h
var _pitch:=0.
func _flip(a:float)->void:_pitch=a if not calm else 0.
var _neck:=0.
func _turn_head(a:float)->void:_neck=a if not calm else 0.
var _small:=1.
func _shrink(s:float)->void:_small=s
var _puffed:=1.
func _cheeks(s:float)->void:_puffed=s

func _step(dt:float)->void:
	var n:=ceili(dt/.012)
	var h:=dt/n
	for c in CHANNELS:
		var spec:Array=LOOSE.get(c,STIFF)
		for i in n:
			_v[c]+=((_goal[c]-_x[c])*spec[0]-_v[c]*spec[1])*h
			_x[c]+=_v[c]*h

func _eyes(dt:float)->void:
	if not _joints.has("Eyes"):return
	_blink-=dt
	if _blink<=0.:
		_blink=_dice.randf_range(1.6,5.2) if _dice.randf()>.18 else .22 # sometimes twice
		_wink=.15
	_wink-=dt
	# Tight happy eyes while it is overjoyed or being petted, closed for sleep.
	var shut:=rest=="sleep" or sleepy>.8 or mood>.90 or _wink>.03 and _wink<.12
	_joints.Eyes.visible=not shut
	_joints.Lids.visible=shut
	_joints.Lids.scale=Vector3(1,-1 if rest=="sleep" or sleepy>.8 else 1,1)
	var wide:=1.+.07*sin(_t*3.)*mood
	_joints.Eyes.scale=Vector3(wide,wide*clampf(1.-_wink*0.,.2,1.)*(1.-.35*clampf(sleepy*1.2,0.,.9)),1.)
	_joints.Eyes.position=_home.Eyes.origin+Vector3(clampf(_x.lx+look.x*.8,-1.,1.)*.0026,0,0)
	if _joints.has("Open"):
		var open_:bool=_x.mo>.22
		_joints.Open.visible=open_
		_joints.Mouth.visible=not open_
		var s:=clampf(_x.mo,.3,1.35)
		_joints.Open.scale=Vector3(.75+.3*s,s,1.)
	if _joints.has("Jaw"):_joints.Jaw.rotation.x=clampf(_x.mo,0.,1.3)*.55
	_coat.set_shader_parameter("happy",mood)
	_coat.set_shader_parameter("foam",foam)
	if id in Pets.CLEAR:_coat.set_shader_parameter("seen",seen)

func _apply()->void:
	var q:=clampf(_x.sq,-.55,.5)
	_rig.scale=Vector3(1.-q*.55,1.+q,1.-q*.55)*1.
	var up:=maxf(_x.y,-.12)
	_rig.position=Vector3(0,_air+hop,_x.z)
	_rig.rotation=Vector3(0,_spin,0)
	var body:Transform3D=_home.Body
	var mid:=body.origin+Vector3(0,.05,0) # rolls and flips turn about the tummy
	var all:=Transform3D(Basis.from_euler(Vector3(_pitch,0,0))*Basis(Vector3.BACK,_tip),Vector3.ZERO)
	var lift:=absf(sin(_tip*.5))*.05+absf(sin(_pitch*.5))*(.14 if _air<.02 else 0.)
	var whole:=Transform3D(Basis.IDENTITY,mid+Vector3(0,up+lift,0))*all*Transform3D(Basis.IDENTITY,-mid)
	var lean:=Transform3D(Basis.from_euler(Vector3(_x.bx,_x.by,_x.bz)),body.origin)
	_joints.Body.transform=whole*lean
	for i in 4:
		var name_:String=LEGS[i]
		if not _joints.has(name_):continue
		var h:Transform3D=_home[name_]
		# Legs hang from the leaning body but keep pointing down on their own.
		var at:Vector3=lean*(h.origin-body.origin)
		var len_:=1.
		if id not in BLOBS and _air<.01 and absf(_pitch)<.05 and absf(_tip)<.05: # feet stay on the floor
			var reach:float=(at.y+up)/maxf(h.origin.y,.01)
			var ask:=maxf(.32,absf(cos(_x["l%d"%i])))
			len_=clampf(reach/ask,.55,1.25) if absf(_x["l%d"%i])<.95 else 1.
		_joints[name_].transform=whole*Transform3D(Basis.from_euler(Vector3(_x["l%d"%i],0,0)).scaled_local(Vector3(_small,len_*_small,_small)),at+Vector3(0,_x["u%d"%i],0))
	var head:Transform3D=_home.Head
	_joints.Head.transform=Transform3D(Basis.from_euler(Vector3(_x.hx,_x.hy+_neck,_x.hz)).scaled(Vector3.ONE*(_small if id=="turtle" else 1.)*Vector3(_puffed,1.,1.)),head.origin-Vector3(0,0,(1.-_small)*.10 if id=="turtle" else 0.))
	for k in [-1.,1.]:
		var ear:="EarL" if k<0. else "EarR"
		if _joints.has(ear):_joints[ear].transform=Transform3D(Basis.from_euler(Vector3(-_x.ex,0,-k*_x.ez)),_home[ear].origin)
		var wing:="WingL" if k<0. else "WingR"
		if _joints.has(wing):
			var w:=clampf(_x.wl,-.2,1.9)
			_joints[wing].transform=Transform3D(Basis.from_euler(Vector3(0,(-k*w*.55 if id in ["dragon","fairy"] else 0.),k*w*(1. if id not in ["dragon","fairy"] else .25))),_home[wing].origin)
	if _joints.has("Prop"):_joints.Prop.position=_home.Prop.origin+Vector3(0,absf(sin(act_time*6.))*.14,.02) if acting in ["juggle","stuff"] else _home.Prop.origin
	if _joints.has("Tail"):_joints.Tail.transform=Transform3D(Basis.from_euler(Vector3(_x.tx,_x.tz*.8+_x.ty,_x.tz*.35)),_home.Tail.origin)
	_air=0.
	_pitch=0.
	_neck=0.
	_small=1.
	_puffed=1.
	if acting not in ["boop","peek","hug"]:sleepy=move_toward(sleepy,0.,.1)
