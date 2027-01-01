extends "res://play/arcade.gd"
## Five party games of the little fair, played with plush friends.
const Sound := preload("res://core/cozy_sound.gd")

static func game(id_:String)->Control:
	return {"dance":Dance,"snowfight":Snowfight,"angling":Angling,"chairs":Chairs,"digging":Digging}[id_].new()

## One tune, a note at a time: the melody loud enough to follow, chords below.
var _tune:Array=[]
var _tune_at:=0.
var _tune_i:=0
func tune(name_:String)->void:
	_tune=Sound.score(name_)
	_tune_at=-.2
	_tune_i=0
func play_on(dt:float,rate:float,loud:=0.,only_chords:=false)->void:
	if _tune.is_empty() or play==null:return
	_tune_at+=dt*rate
	while _tune_i<_tune.size() and _tune[_tune_i][0]<=_tune_at:
		if not only_chords or _tune[_tune_i][2]<0.:play.main.sound.strum(_tune[_tune_i][1],_tune[_tune_i][2]+loud)
		_tune_i+=1
	if _tune_i>=_tune.size() and _tune_at>_tune.back()[0]+.6:
		_tune_i=0
		_tune_at=0.

# --- flower stage ------------------------------------------------------------
class Dance extends "res://play/arcade_party.gd":
	const PAD_Z := .245
	const FAR := -.30
	const FALL := 1.5 # seconds from the curtain to the flower
	const HUES := ["#F28BA6","#F6C445","#7CC6A4","#8FB2F0"]
	var pads:Array=[]
	var petals:Array=[] # {t, lane, pitch, node}
	var crew:Array=[]
	var time_:=0.
	var rate:=1.
	var combo:=0
	var best:=0
	var last:=0.
	func px(i:int)->float:return (i-1.5)*.170
	func open()->void:
		turns=1
		board("tool_dancestage",Vector3(0,.002,0))
		for i in 4:
			strip([Vector2(px(i)*.62,FAR),Vector2(px(i),PAD_Z)],.066,Color(HUES[i]).lightened(.55),.0125,false)
			pads.append(put("tool_dancepad_%d"%i,Vector3(px(i),.012,PAD_Z),.132,0,true))
		for i in 4:crew.append(pal(i+1,Vector3([-.37,.37,-.33,.33][i],.012,[-.02,-.02,-.20,-.20][i]),.150,[35,-35,20,-20][i]))
		look(Vector3(0,.72,1.10),Vector3(0,.05,-.045))
	func fresh()->void:
		for p in petals:
			if is_instance_valid(p.node):p.node.queue_free()
		petals.clear()
		var name_:String=Sound.TUNES.keys()[(level-1)%Sound.TUNES.size()]
		tune(name_)
		rate=pace()*.92
		time_=-1.7
		combo=0
		best=0
		var tones:=[]
		for n in _tune:
			if n[2]==0. and n[1] not in tones:tones.append(n[1])
		tones.sort()
		var gap=lerpf(.95,.34,lv())*[1.25,1.,.85][hard]
		var before:=-9.
		var rounds:=2+int(level>7)
		for r in rounds:
			for n in _tune:
				var t:float=(n[0]+r*Sound.length(name_))/rate
				if n[2]<0. or t-before<gap:continue
				before=t
				petals.append({"t":t,"pitch":n[1],"lane":mini(3,tones.find(n[1])*4/tones.size()),"node":null,"done":false})
		last=petals.back().t+1.2
		goal=petals.size()*10*.72*[.75,1.,1.1][hard]
		pop("Ready...",Vector2(300,150),BERRY)
	func down(p:Vector3)->void:
		var lane:=clampi(roundi(p.x/.170+1.5),0,3)
		squash(pads[lane],.35)
		pads[lane].set_meta("up",1.)
		var hit=null
		for e in petals:
			if not e.done and e.lane==lane and absf(e.t-time_)<.20*ease_() and (hit==null or e.t<hit.t):hit=e
		if hit==null:return
		hit.done=true
		var good:=absf(hit.t-time_)<.085*ease_()
		combo+=1
		best=maxi(best,combo)
		play.main.sound.strum(hit.pitch,3.)
		gain((10 if good else 6)+(2 if combo>9 else 0),Vector3(px(lane),.14,PAD_Z),"Perfect!" if good else "")
		if is_instance_valid(hit.node):
			puff("petal",hit.node.position+Vector3(0,.04,0),5)
			hit.node.queue_free()
	func go(dt:float)->void:
		if not ready_:return
		time_+=dt
		if time_>0.:play_on(dt,rate,1.,true)
		for e in petals:
			if e.done:continue
			var k:float=1.-(e.t-time_)/FALL
			if k<0.:continue
			if e.node==null:e.node=put("tool_notepetal_%d"%e.lane,Vector3.ZERO,.060,0,true)
			var way:=smoothstep(0.,1.,k)*.35+k*.65
			e.node.position=Vector3(lerpf(px(e.lane)*.62,px(e.lane),way),.040+(0. if still else sin(k*PI)*.030),lerpf(FAR,PAD_Z,way))
			e.node.rotation=Vector3(0,0. if still else sin(k*7.)*.5,0. if still else sin(k*5.+e.t)*.25)
			if time_-e.t>.20*ease_():
				e.done=true
				if combo>4:miss(Vector3(px(e.lane),.12,PAD_Z),"Oh!")
				combo=0
				e.node.queue_free()
		# Everyone dances on the beat; the longer the streak, the higher.
		var beat:float=time_*rate/Sound.TUNES[Sound.TUNES.keys()[(level-1)%Sound.TUNES.size()]].beat*PI
		var glad:=clampf(.35+combo*.06,.35,1.)
		for i in crew.size():
			if still:continue
			var side:=-1. if i%2 else 1.
			crew[i].position.y=.012+absf(sin(beat*.5+i*.4))*.045*glad
			crew[i].rotation.z=sin(beat*.5)*.22*glad*side
			crew[i].rotation.y=deg_to_rad([35,-35,20,-20][i])+(sin(beat*.25)*.9*glad if combo<16 else beat*.5*side)
			squash(crew[i],.13*glad*cos(beat))
		for i in 4:
			var up_:float=maxf(0.,pads[i].get_meta("up",0.)-dt*4.)
			pads[i].set_meta("up",up_)
			squash(pads[i],up_*.35+(0. if still else .03*sin(beat+i)))
		note_="Streak %d"%combo
		if time_>last:
			joy()
			puff("confetti",Vector3(0,.3,0),24)
			used(1.2)

# --- snowball tea ------------------------------------------------------------
class Snowfight extends "res://play/arcade_party.gd":
	const SEATS := [Vector2(-.31,-.13),Vector2(-.155,-.25),Vector2(0,-.15),Vector2(.155,-.25),Vector2(.31,-.13)]
	var foes:Array=[]
	var me:Node3D
	var wall_:Node3D
	var hide_:=false
	var dizzy:=0.
	var balls:Array=[]
	var to_come:=0
	var next_:=1.2
	func open()->void:
		turns=1
		cloth("#86c1e8")
		for s in SEATS:put("tool_snowwall_0",Vector3(s.x,.004,s.y+.060),.135,0,true)
		for x in [-.41,.41]:put("tool_snowpine",Vector3(x,.004,.02),.17,0,true)
		wall_=put("tool_snowwall_1",Vector3(0,.004,.245),.23,0,true)
		me=pal(0,Vector3(0,.004,.315),.165,180)
		for i in 5:
			var n:=holder(Vector3(SEATS[i].x,-.2,SEATS[i].y),true)
			ride(pal(i+1,Vector3.ZERO,.150),n,Vector3.ZERO)
			var man:=ride(put("tool_snowman",Vector3.ZERO,.150,0,true),n,Vector3.ZERO)
			man.hide()
			foes.append({"node":n,"man":man,"state":"low","t":0.,"up":0.,"arm":null})
		look(Vector3(0,.74,1.08),Vector3(0,.02,-.045))
	func fresh()->void:
		to_come=18+level/2
		next_=1.1
		dizzy=0.
		hide_=false
		for b in balls:b.node.queue_free()
		balls.clear()
		for f in foes:
			f.state="low"
			f.up=0.
		goal=to_come*10*.62*[.75,1.,1.1][hard]
	func at(i:int)->Vector3:return Vector3(SEATS[i].x,.09,SEATS[i].y)
	func down(p:Vector3)->void:
		if dizzy>0.:return
		if p.z>.17:
			hide_=true
			return
		var best:=-1
		var near:=.13*ease_()
		for i in 5:
			var d:=off(at(i))
			if d<near:
				near=d
				best=i
		if best<0:return
		throw(Vector3(0,.16,.29),at(best),best)
		squash(me,.3)
	func up(_p:Vector3)->void:hide_=false
	func throw(from:Vector3,to:Vector3,who_:int)->void:
		ring_out("select",1.3 if who_>=0 else .8)
		balls.append({"node":put("tool_snowball",from,.042,0,true),"from":from,"to":to,"t":0.,"long":.34 if who_>=0 else .62,"who":who_})
	func go(dt:float)->void:
		dizzy=maxf(0.,dizzy-dt)
		if ready_:
			next_-=dt
			var low:=range(5).filter(func(i):return foes[i].state=="low")
			if next_<=0. and to_come>0 and not low.is_empty():
				var i:int=low[rng.randi()%low.size()]
				foes[i].state="peek"
				foes[i].t=lerpf(1.25,.72,lv())*[1.3,1.,.88][hard]
				foes[i].man.hide()
				foes[i].node.get_child(0).show()
				to_come-=1
				next_=lerpf(1.15,.52,lv())*rng.randf_range(.7,1.2)
		for i in 5:
			var f:Dictionary=foes[i]
			f.t-=dt
			match f.state:
				"peek":
					if f.t<=0.:
						f.state="aim"
						f.t=.55
						f.arm=ride(put("tool_snowball",Vector3.ZERO,.040,0,true),f.node,Vector3(.055,.145,.02))
				"aim":
					if f.t<=0.:
						_drop(f)
						throw(at(i)+Vector3(0,.06,0),Vector3(0,.13,.31),-1-i)
						f.state="low"
				"snow":
					if f.t<=0.:f.state="low"
			var want:=0. if f.state=="low" else 1.
			f.up=lerpf(f.up,want,1.-exp(-dt*(13. if want else 9.)))
			f.node.position.y=-.185+f.up*.189+(0. if still or f.state!="snow" else absf(sin(clock*15.))*.006)
			f.node.visible=f.up>.04
			f.node.rotation=Vector3(-.35 if f.state=="aim" else 0.,0. if still else sin(clock*3.+i)*.25,0. if still else sin(clock*(9. if f.state in ["aim","snow"] else 2.2)+i)*.10)
		for b in balls.duplicate():
			b.t+=dt/b.long
			b.node.position=b.from.lerp(b.to,b.t)+Vector3(0,sin(PI*minf(1.,b.t))*(.10 if b.who>=0 else .17),0)
			if b.t<1.:continue
			balls.erase(b)
			b.node.queue_free()
			puff("snow",b.to,9)
			if b.who>=0:
				var f:Dictionary=foes[b.who]
				if f.state in ["peek","aim"]:
					gain(15 if f.state=="aim" else 10,at(b.who)+Vector3(0,.08,0),"Just in time!" if f.state=="aim" else "Splat!")
					_drop(f)
					f.state="snow"
					f.t=1.15
					f.node.get_child(0).hide()
					f.man.show()
			elif hide_:
				pop("Safe!",screen(stage.global_position+Vector3(0,.16,.26)),MUTED)
				squash(wall_,.2)
			elif ready_:
				dizzy=.85
				if score[who]>0:score[who]=maxi(0,score[who]-5)
				miss(Vector3(0,.2,.28),"Brrr! Snow in the ears")
		me.position.y=lerpf(me.position.y,-.075 if hide_ else .004,1.-exp(-dt*16.))
		me.rotation.z=sin(clock*20.)*.25*dizzy if not still else 0.
		squash(me,(0. if still else sin(clock*2.6)*.03)+(.12 if hide_ else 0.))
		squash(wall_,0. if still else sin(clock*1.8)*.012)
		note_="%d friends still to come"%to_come
		if ready_ and to_come<=0 and balls.is_empty() and foes.all(func(f):return f.state=="low"):
			joy()
			used(1.)
	func _drop(f:Dictionary)->void:
		if f.arm!=null and is_instance_valid(f.arm):f.arm.queue_free()
		f.arm=null

# --- fishing contest -----------------------------------------------------------
class Angling extends "res://play/arcade_party.gd":
	const WIDE := Vector2(.385,.275)
	var fish:Array=[]
	var float_:Node3D
	var reel:Node3D
	var at_:=Vector2(0,.1)
	var state:="aim"
	var hook:Dictionary={}
	var wait_:=0.
	var pull:=0. # 0..1 the line is home
	var strain:=0.
	var dash:=0.
	var calm_in:=1.
	var turn_:=0.
	var before:=0.
	var hers:=0
	var her_next:=9.
	var line_:MeshInstance3D
	func open()->void:
		timed(70.,8)
		goal=80.+level*2.
		board("tool_fairpond",Vector3(0,-.006,.02))
		look(Vector3(0,.95,.90),Vector3(0,0,.0))
		for i in 6:_new_fish()
		float_=put("tool_bobber",Vector3.ZERO,.090,0,true)
		reel=put("tool_fishreel",Vector3(.36,.010,.31),.135,0,true)
		line_=shape3(disc_mesh(),Color("#ffffff"),Vector3.ZERO,Vector3.ONE*.001)
		line_.layers=1
		her_next=lerpf(12.,7.5,lv())
	func _new_fish()->void:
		var pick:Array=Things.FISH.keys().filter(func(f):return Things.FISH[f][4]<=1+int(rng.randf()<.45)+int(rng.randf()<.22))
		var kind:String=pick[rng.randi()%pick.size()]
		var big:float=[.075,.098,.125][clampi(Things.FISH[kind][4],1,3)-1]
		var n:=holder(Vector3.ZERO,true)
		bit(n,ball_mesh(),Color("#2f6f8c",.55),Vector3.ZERO,Vector3(.42,.03,1.)*big)
		bit(n,ball_mesh(),Color("#2f6f8c",.50),Vector3(0,0,-.55*big),Vector3(.40,.02,.30)*big)
		var a:=rng.randf()*TAU
		fish.append({"node":n,"kind":kind,"big":big,"p":Vector2.from_angle(a)*WIDE*.6,"a":rng.randf()*TAU,"to":Vector2.from_angle(a+2.)*WIDE*.5,"shy":0.})
	func fresh()->void:
		state="aim"
		hook={}
		pull=0.
		strain=0.
		hint=Data.GAMES[id][2]
	func down(p:Vector3)->void:
		if state=="aim":_steer(p)
		before=_angle(p)
	func _steer(p:Vector3)->void:at_=(Vector2(p.x,p.z-.02)/WIDE).limit_length(1.)*WIDE+Vector2(0,.02)
	func _angle(p:Vector3)->float:return Vector2(p.x,p.z-.05).angle()
	func move(p:Vector3,_by:Vector3)->void:
		if state=="aim":_steer(p)
		elif state=="reel":
			var now:=_angle(p)
			var by_:=absf(angle_difference(before,now))
			before=now
			if by_>1.2:return # the finger jumped
			turn_+=by_
			if dash>0.:strain+=by_*.16*[.7,1.,1.25][hard]
			else:
				pull+=by_*.036/(hook.big/.09)
				strain+=by_*.012
	func up(_p:Vector3)->void:
		if state!="aim":return
		state="wait"
		wait_=6.
		ring_out("place",.8)
		puff("bubble",Vector3(at_.x,.03,at_.y),6)
		for f in fish:
			if f.p.distance_to(at_)<.030:f.shy=1.4 # right on its nose
	func _swim(f:Dictionary,dt:float)->void:
		f.shy=maxf(0.,f.shy-dt)
		var to:Vector2=f.to
		var quick:=.075*pace()
		if state=="wait" and f.shy<=0. and f.p.distance_to(at_)<.13*ease_():
			to=at_
			quick*=.8
		elif f.p.distance_to(f.to)<.03 or f.shy>1.2:f.to=Vector2.from_angle(rng.randf()*TAU)*sqrt(rng.randf())*WIDE*.85+Vector2(0,.02)
		if f.shy>0.:quick*=2.2
		f.a=lerp_angle(f.a,(to-f.p).angle(),1.-exp(-dt*3.5))
		f.p+=Vector2.from_angle(f.a)*quick*dt*(1. if still else 1.+.35*sin(clock*6.+f.big*90.))
	func go(dt:float)->void:
		for f in fish:
			if is_same(f,hook):continue
			_swim(f,dt)
			if state=="wait" and ready_ and f.shy<=0. and f.p.distance_to(at_)<.024:
				state="reel"
				hook=f
				pull=0.
				strain=0.
				dash=0.
				calm_in=1.1
				hint="Draw circles! Rest when the float turns red"
				pop("A bite!",screen(stage.global_position+Vector3(at_.x,.09,at_.y)),BERRY)
				ring_out("pet",1.4)
				puff("bubble",Vector3(at_.x,.03,at_.y),12)
				break
		if state=="wait":
			wait_-=dt
			if wait_<=0. and ready_:fresh()
		if state=="reel" and ready_:
			calm_in-=dt
			dash=maxf(0.,dash-dt)
			if calm_in<=0. and dash<=0.:
				dash=lerpf(.55,1.0,lv())*rng.randf_range(.8,1.2)
				calm_in=dash+lerpf(1.7,1.0,lv())*rng.randf_range(.8,1.3)
				ring_out("select",.6)
			strain=maxf(0.,strain-dt*.42)
			pull=maxf(0.,pull-dt*(.08 if dash>0. else .015))
			var home:=Vector2(.24,.27)
			hook.p=at_.lerp(home,pull)+(Vector2.ZERO if still else Vector2(sin(clock*(23. if dash>0. else 7.)),cos(clock*9.))*(.012 if dash>0. else .005))
			hook.a=lerp_angle(hook.a,(at_-home).angle(),dt*6.)
			if strain>=1.:
				miss(Vector3(hook.p.x,.10,hook.p.y),"Snap! It waves goodbye")
				hook.shy=2.
				state="done"
				used(.7)
			elif pull>=1.:
				var worth:int=[10,18,30][clampi(Things.FISH[hook.kind][4],1,3)-1]
				gain(worth,Vector3(.2,.20,.2),Things.FISH[hook.kind][0]+"!")
				puff("bubble",Vector3(hook.p.x,.05,hook.p.y),16)
				var c_:=put("fish_"+hook.kind,Vector3(hook.p.x,.05,hook.p.y),.16)
				hop(c_,Vector3(0,.16,.18),.16,.55)
				fish.erase(hook)
				hook.node.queue_free()
				_new_fish()
				state="done"
				used(1.2)
		for c_ in loose:
			if is_instance_valid(c_) and not still:c_.rotation=Vector3(0,sin(clock*3.)*.7,sin(clock*14.)*.16)
		if not duo and not over and ready_:
			her_next-=dt
			if her_next<=0.:
				her_next=lerpf(12.,7.5,lv())*rng.randf_range(.8,1.2)
				hers+=[10,10,18][rng.randi()%3]
				pop("Melody has one! %d"%hers,Vector2(300,96),MUTED)
				play.main.room._perch.clip="boing"
				_joy=.8
		for f in fish:
			f.node.position=Vector3(f.p.x,.0085,f.p.y)
			f.node.rotation.y=PI*.5-f.a+(0. if still else sin(clock*7.+f.big*50.)*.16)
		var fp=at_ if state!="reel" else hook.p
		var dip:=0.
		if state=="wait" and fish.any(func(f):return f.p.distance_to(at_)<.06 and f.shy<=0.):dip=absf(sin(clock*9.))*.012
		float_.position=Vector3(fp.x,(.055 if state=="aim" else .012)-dip-(.012 if state=="reel" else 0.)+(0. if still else sin(clock*2.7)*.003),fp.y)
		float_.rotation.z=0. if still else sin(clock*(16. if dash>0. and state=="reel" else 2.))*.28
		squash(float_,-.35 if dash>0. and state=="reel" else 0.)
		reel.rotation.y=-turn_
		_thread(float_.position+Vector3(0,.045,0),reel.position+Vector3(0,.05,0))
	func _thread(a:Vector3,b:Vector3)->void:
		line_.position=(a+b)*.5
		line_.basis=Basis(Quaternion(Vector3.UP,(b-a).normalized()))*Basis.from_scale(Vector3(.0022,a.distance_to(b),.0022))
		var red:=clampf(strain,0.,1.)
		line_.material_override.albedo_color=Color("#ffffff").lerp(Color("#ee3f5c"),red)
	func ended()->void:
		if not duo:pop("Melody caught %d"%hers,Vector2(300,120),MUTED)
	func paint()->void:
		super()
		if state=="reel":
			box(Rect2(20,96,18,130),Color(PAPER,.94),9,PINK,2)
			draw_rect(Rect2(24,100+122*(1.-pull),10,122*pull),Color("#7cc6a4"))
			box(Rect2(44,96,18,130),Color(PAPER,.94),9,PINK,2)
			draw_rect(Rect2(48,100+122*(1.-minf(1.,strain)),10,122*minf(1.,strain)),Color("#ee5f7c"))
			word("Fish",Vector2(29,238),11,INK)
			word("Line",Vector2(54,238),11,INK)

# --- musical chairs -------------------------------------------------------------
class Chairs extends "res://play/arcade_party.gd":
	const RING := Vector2(.345,.265)
	const SEAT := Vector2(.180,.135)
	var gang:Array=[] # number 0 is the player
	var chairs:Array=[]
	var box_:Node3D
	var state:="walk"
	var wait_:=0.
	var away:=0.
	var stumble:=0.
	var trick:=0.
	var rounds:=3
	var round_:=0
	func open()->void:
		turns=1
		whole(100.)
		cloth("#c9b3ee")
		var spots:=[]
		for i in 44:
			var a:=TAU*i/44.
			spots.append([Vector3(cos(a)*.405,.009,sin(a)*.318+.02),Vector3(.015,.007,.015),Color(["#ffffff","#f6cf6b","#f28ba6"][i%3])])
		sprinkle(spots)
		box_=put("tool_partybox",Vector3(0,.004,.02),.125,0,true)
		look(Vector3(0,.92,.96),Vector3(0,.02,-.01))
		rounds=3+level/5
	func fresh()->void:
		for g in gang:g.node.queue_free()
		for c_ in chairs:c_.node.queue_free()
		gang.clear()
		chairs.clear()
		round_=0
		for i in rounds+1:
			var n:=holder(Vector3.ZERO,true)
			ride(pal(i,Vector3.ZERO,.115),n,Vector3.ZERO)
			gang.append({"node":n,"n":i,"a":TAU*i/(rounds+1)+PI*.5,"p":Vector2.ZERO,"to":-1,"late":0.,"out":false,"sat":false})
		for i in rounds:chairs.append({"node":put("tool_tinychair_%d"%(i%4),Vector3.ZERO,.090,0,true),"a":0.,"by":-1})
		tune(Sound.TUNES.keys()[level%Sound.TUNES.size()])
		_walk()
	func _walk()->void:
		state="walk"
		wait_=rng.randf_range(2.6,5.2)
		trick=rng.randf_range(1.,wait_-.8) if level>5 and rng.randf()<.35+.4*lv() else -1.
		stumble=0.
		for i in chairs.size():
			chairs[i].a=TAU*i/chairs.size()+.3
			chairs[i].by=-1
		for g in gang:
			g.to=-1
			g.sat=false
	func at(c_:Dictionary)->Vector2:return Vector2.from_angle(c_.a)*SEAT+Vector2(0,.02)
	func still_in()->Array:return gang.filter(func(g):return not g.out)
	func down(p:Vector3)->void:
		if state=="walk":
			if stumble<=0.:
				stumble=.75
				miss(gang[0].node.position+Vector3(0,.16,0),"The music still plays!")
			return
		if state!="grab" or gang[0].to>=0 or stumble>0.:return
		var best:=-1
		var near:=.16
		for i in chairs.size():
			var d:=at(chairs[i]).distance_to(Vector2(p.x,p.z))
			if chairs[i].by<0 and d<near:
				near=d
				best=i
		if best>=0:_claim(gang[0],best)
	func _claim(g:Dictionary,i:int)->void:
		g.to=i
		chairs[i].by=g.n
		ring_out("place" if g.n==0 else "select",1.3)
	func go(dt:float)->void:
		stumble=maxf(0.,stumble-dt)
		if not ready_:return
		wait_-=dt
		away+=dt
		match state:
			"walk":
				trick-=dt
				var hush:=trick<0. and trick>-.45
				if not hush:play_on(dt,pace(),2.)
				if hush and trick+dt>=0.:ring_out("select",.6)
				if wait_<=0.:
					state="grab"
					away=0.
					pop("Sit!",Vector2(300,140),BERRY)
					ring_out("pet",1.5)
					for g in still_in():g.late=lerpf(1.25,.50,lv())*[1.35,1.,.85][hard]*rng.randf_range(.85,1.35)
			"grab":
				for g in still_in():
					if g.n==0 or g.to>=0 or away<g.late:continue
					var best:=-1
					for i in chairs.size():
						if chairs[i].by<0 and (best<0 or at(chairs[i]).distance_to(g.p)<at(chairs[best]).distance_to(g.p)):best=i
					if best>=0:_claim(g,best)
				if chairs.all(func(c_):return c_.by>=0):
					state="sit"
					wait_=1.3
			"sit":
				if wait_<=0.:_next()
		for g in gang:
			var hop_:=0. if still else absf(sin(clock*8.+g.n*1.3))
			if g.out:
				g.p=g.p.lerp(Vector2(-.40+.10*g.get("place",0),-.33),1.-exp(-dt*3.))
				hop_*=.6
			elif g.to>=0:
				g.p=g.p.move_toward(at(chairs[g.to]),dt*.85)
				if g.p.distance_to(at(chairs[g.to]))<.004:
					if not g.sat:
						g.sat=true
						squash(chairs[g.to].node,.3)
						puff("heart",Vector3(g.p.x,.12,g.p.y),4)
					hop_*=.25
			elif state=="walk":
				g.a+=dt*.85*pace()*(.4 if g.n==0 and stumble>0. else 1.)
				g.p=g.p.lerp(Vector2.from_angle(g.a)*RING+Vector2(0,.02),1.-exp(-dt*9.)) if g.p!=Vector2.ZERO else Vector2.from_angle(g.a)*RING+Vector2(0,.02)
			g.node.position=Vector3(g.p.x,.006+hop_*.026+(.040 if g.sat else 0.),g.p.y)
			var face:float=(-g.a if state=="walk" and not g.out else 0.)+(PI if state=="walk" and not g.out else 0.)
			g.node.rotation=Vector3(0,lerp_angle(g.node.rotation.y,face,1.-exp(-dt*10.)),0. if still else sin(clock*8.+g.n)*.10+sin(clock*22.)*.3*(stumble if g.n==0 else 0.))
		for i in chairs.size():
			var q:=at(chairs[i])
			chairs[i].node.position=chairs[i].node.position.lerp(Vector3(q.x,.004,q.y),1.-exp(-dt*7.))
			squash(chairs[i].node,move_toward(0.,.02*sin(clock*3.+i),.02))
		box_.rotation.y+=dt*(1.4 if state=="walk" else 0.)
		squash(box_,0. if still or state!="walk" else sin(clock*8.)*.05)
		var mine:Node3D=gang[0].node
		you_are(mine.position+Vector3(0,.150,0))
		note_="Round %d of %d"%[mini(round_+1,rounds),rounds]
	func _next()->void:
		round_+=1
		var lost:Dictionary=still_in().filter(func(g):return g.to<0)[0]
		lost.out=true
		lost["place"]=round_-1
		if lost.n==0:
			gain(maxi(10,roundi((round_-1)*80./rounds)),Vector3(0,.2,0),"Out! What a round")
			return used(1.3)
		pop("Bye bye! Well danced",screen(stage.global_position+lost.node.position+Vector3(0,.16,0)),MUTED)
		if round_>=rounds:
			gain(100,Vector3(0,.25,0),"The last chair is yours!")
			puff("confetti",Vector3(0,.3,0),26)
			return used(1.5)
		joy()
		var c_:Dictionary=chairs.pop_back()
		c_.node.queue_free()
		_walk()

# --- treasure beach --------------------------------------------------------------
class Digging extends "res://play/arcade_party.gd":
	const COLS := 8
	const ROWS := 5
	const CELL := .094
	const WARM := ["#EE4B5E","#F2803C","#F6C445","#8CCB7A","#79B7E8","#9A8FD8"]
	var tiles:Array=[]
	var gold:Dictionary={} # tile -> what lies there
	var spade:Node3D
	var many:=3
	var dug:=0
	var busy:=0.
	static func plan(n:int)->Dictionary:
		var r:=RandomNumberGenerator.new()
		r.seed=n*7919
		var out:={"gold":[],"stones":[],"many":3+n/5}
		while out.gold.size()<out.many:
			var t:=r.randi()%(COLS*ROWS)
			if out.gold.all(func(o):return far(o,t)>1):out.gold.append(t)
		while out.stones.size()<n/3:
			var t:=r.randi()%(COLS*ROWS)
			if t not in out.gold and t not in out.stones:out.stones.append(t)
		return out
	static func far(a:int,b:int)->int:return maxi(absi(a%COLS-b%COLS),absi(a/COLS-b/COLS))
	static func tries(n:int,hard_:int)->int:return (3+n/5)*4+[7,4,2][hard_]
	func spot(i:int)->Vector3:return Vector3((i%COLS-(COLS-1)*.5)*CELL,.020,(i/COLS-(ROWS-1)*.5)*CELL+.02)
	func open()->void:
		var p:=plan(level)
		many=p.many
		whole(many*20.)
		turns=tries(level,hard) if not duo else ceili(tries(level,hard)*.5)
		board("tool_digbeach",Vector3(0,.002,.02))
		for i in COLS*ROWS:
			var n:=put("tool_sandtile",spot(i),CELL*.97,(i*7%4)*90.,true)
			tiles.append({"node":n,"open":false,"stone":i in p.stones})
			if i in p.stones:ride(put("tool_beachstone",Vector3.ZERO,.060,i*50.,true),n,Vector3.ZERO)
		for i in many:gold[p.gold[i]]="find_beach_%d"%((level*3+i*5)%15)
		spade=put("tool_digshovel",Vector3(.45,.02,.25),.150,0,true)
		look(Vector3(0,.88,.84),Vector3(0,0,.0))
	func fresh()->void:
		note_="%d of %d treasures   %d digs"%[dug,many,turns*(2 if duo else 1)-shot]
	func down(p:Vector3)->void:
		if busy>0.:return
		var c_:=Vector2i(floori(p.x/CELL+COLS*.5),floori((p.z-.02)/CELL+ROWS*.5))
		if c_.x<0 or c_.y<0 or c_.x>=COLS or c_.y>=ROWS:return
		var i:=c_.y*COLS+c_.x
		var t:Dictionary=tiles[i]
		if t.open:return
		busy=.42
		var at:=spot(i)
		hop(spade,at+Vector3(.045,.045,.02),.10,.20,func():
			puff("crumb",at+Vector3(0,.04,0),9)
			ring_out("place",.8))
		if t.stone:
			t.stone=false
			var s:Node3D=t.node.get_child(t.node.get_child_count()-1)
			ride(s,stage,at+Vector3(0,.02,0))
			hop(s,at+Vector3(signf(at.x+.01)*.5,-.05,.05),.22,.6,s.queue_free)
			miss(at+Vector3(0,.10,0),"A stone! Once more")
			return used(.45)
		t.open=true
		t.node.create_tween().tween_property(t.node,"scale",t.node.scale*Vector3(.9,.12,.9),.18).set_trans(Tween.TRANS_BACK)
		if gold.has(i):
			var g:=put(gold[i],at,.078,0,true)
			gold.erase(i)
			dug+=1
			g.scale*=.01
			var full:Vector3=g.get_meta("full")
			g.create_tween().tween_property(g,"scale",full,.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
			hop(g,at+Vector3(0,.022,0),.13,.5)
			gain(20,at+Vector3(0,.13,0),"Treasure!")
			puff("star",at+Vector3(0,.08,0),14)
			_shine()
			if gold.is_empty():
				joy()
				shot=turns*2 # nothing left to find
			return used(.7)
		var d:=COLS
		for o in gold:d=mini(d,far(i,o))
		t["far"]=d
		var foot:=token("heart",Color(WARM[mini(d-1,5)]),at+Vector3(0,.012,0),.060,true,true)
		foot.rotation.x=-PI*.5
		t["foot"]=foot
		var n:=Label3D.new()
		n.text=str(d)
		n.font_size=64
		n.pixel_size=.00052
		n.modulate=Color.WHITE
		n.outline_modulate=Color("#7a4a50")
		n.outline_size=14
		n.rotation.x=-PI*.5
		n.position=at+Vector3(0,.018,0)
		n.layers=1
		stage.add_child(n)
		t["label"]=n
		note(12-d*2)
		used(.42)
	## A treasure is out: the old numbers point to the ones still hidden.
	func _shine()->void:
		for i in tiles.size():
			if not tiles[i].has("far"):continue
			var d:=COLS
			for o in gold:d=mini(d,far(i,o))
			if gold.is_empty():
				tiles[i].label.hide()
				continue
			tiles[i].far=d
			tiles[i].label.text=str(d)
			tiles[i].foot.queue_free()
			tiles[i].foot=token("heart",Color(WARM[mini(d-1,5)]),spot(i)+Vector3(0,.012,0),.060,true,true)
			tiles[i].foot.rotation.x=-PI*.5
	func go(dt:float)->void:
		busy=maxf(0.,busy-dt)
		if not still:spade.rotation.z=.35+sin(clock*2.2)*.10-(busy*1.4)
