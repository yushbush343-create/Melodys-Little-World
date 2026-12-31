extends "res://play/arcade.gd"
## Five races of the little fair, with plush drivers and real pets.
const Pets := preload("res://play/pets_data.gd")
const Pet := preload("res://play/pet.gd")

static func game(id_:String)->Control:
	return {"kart":Kart,"sled":Sled,"boats":Boats,"petrace":PetRace,"dashrun":Dash}[id_].new()

var racing:=0. # seconds since "Go!", below zero while they wait
func count_in()->void:
	racing=-1.6
	pop("Ready...",Vector2(300,150),BERRY)
	ring_out("select",1.)
func off_we_go(dt:float)->bool:
	var before:=racing
	racing+=dt
	if before<0. and racing>=0.:
		pop("Go!",Vector2(300,150),BERRY)
		ring_out("place",1.6)
		joy()
	return racing>=0.
## Where number 0 stands among all of them.
static func place_of(ways:Array)->int:return ways.filter(func(w):return w>ways[0]).size()

# --- karts -----------------------------------------------------------------
class Kart extends "res://play/arcade_race.gd":
	const N := 180
	const LAPS := 3
	const TOP := .78
	const GRIP := .95
	var line:Array=[]
	var bend:Array=[] # 1/radius, softened
	var step_:=0.
	var karts:Array=[]
	var held:=false
	var slip:=0.
	static func track(n:int)->Array:
		var k:=2+n%4
		var a_:=.05+.0065*n
		var turn_:=n*1.7
		var raw:=[]
		for i in 720:
			var a:=TAU*i/720.
			var w:=1.+a_*sin(a*k+turn_)
			raw.append(Vector2(cos(a)*.355*w,sin(a)*.262*w+.02))
		var long:=0.
		for i in 720:long+=raw[i].distance_to(raw[(i+1)%720])
		var out:=[raw[0]]
		var walked:=0.
		for i in 720:
			var d:float=raw[i].distance_to(raw[(i+1)%720])
			while out.size()<N and walked+d>=long/N*out.size():
				out.append(raw[i].lerp(raw[(i+1)%720],(long/N*out.size()-walked)/d))
			walked+=d
		while out.size()<N:out.append(raw[719])
		return out
	func open()->void:
		turns=1
		whole(100.)
		line=track(level)
		step_=line[0].distance_to(line[1])
		var raw:=[]
		for i in N:
			var a:Vector2=line[i]-line[i-3]
			var b:Vector2=line[(i+3)%N]-line[i]
			raw.append(angle_difference(a.angle(),b.angle())/(step_*3.))
		for i in N:
			var sum:=0.
			for j in range(-3,4):sum+=raw[(i+j+N)%N]
			bend.append(sum/7.)
		cloth("#8ccf7a")
		strip(line,.168,Color("#fff3e2"),.0082)
		strip(line,.150,Color("#e79ab0"),.0092)
		var dots_:=[]
		for i in N:
			var side:Vector2=(line[(i+1)%N]-line[i]).orthogonal().normalized()
			for k in [-1.,1.]:
				if i%2==0:
					var q:Vector2=line[i]+side*k*.082
					dots_.append([Vector3(q.x,.011,q.y),Vector3(.014,.012,.014),Color("#f0587a") if (i/2)%2 else Color("#ffffff")])
			if i%6==0:dots_.append([Vector3(line[i].x,.0096,line[i].y),Vector3(.016,.003,.007),Color("#fff6ea")])
		# The start: a chequered biscuit under the arch.
		var side0:Vector2=(line[1]-line[0]).normalized()
		var over_:=side0.orthogonal()
		for i in 8:
			for j in 2:
				var q:Vector2=line[0]+over_*(i-3.5)*.018+side0*(j-.5)*.018
				dots_.append([Vector3(q.x,.0098,q.y),Vector3(.018,.003,.018),Color("#7a4a50") if (i+j)%2 else Color.WHITE])
		sprinkle(dots_)
		put("tool_racearch",Vector3(line[0].x,.004,line[0].y),.215,rad_to_deg(-over_.angle()),true)
		# Sweets on the grass, wherever the road leaves room.
		var free:=[]
		for x in range(-4,5):
			for z in range(-3,5):
				var q:=Vector2(x*.10,z*.095)
				if Vector2(q.x/.44,(q.y-.03)/.36).length()<1. and line.all(func(w):return w.distance_to(q)>.115) and free.all(func(w):return w.distance_to(q)>.11):free.append(q)
		for i in mini(7,free.size()):
			put(["tool_sweettree_0","tool_golfjelly","tool_sweettree_1","tool_hedgehog","tool_sweettree_2"][i%5],Vector3(free[i].x,.004,free[i].y),[.12,.07,.11,.055,.12][i%5],i*50.,true)
		look(Vector3(0,1.02,.84),Vector3(0,0,-.005))
	func fresh()->void:
		for k in karts:k.node.queue_free()
		karts.clear()
		for i in 4:
			var n:=holder(Vector3.ZERO,true)
			ride(put("tool_kart_%d"%i,Vector3.ZERO,.098,0,true),n,Vector3.ZERO)
			ride(pal(i,Vector3.ZERO,.070),n,Vector3(0,.020,-.008))
			karts.append({"node":n,"s":-.055*(i+1)+.055*2*int(i==0),"v":0.,"lane":[.0,-.040,.040,-.012][i],"skill":0.,"spin":0.,"yaw":0.,"home":-1.})
			karts[i].skill=lerpf(.60,.90,lv())*[.90,1.,1.05][hard]-.05*(i-1) if i else 1.
		slip=0.
		held=false
		count_in()
	func down(_p:Vector3)->void:held=true
	func up(_p:Vector3)->void:held=false
	func bend_at(s:float)->float:return absf(bend[posmod(int(s/step_),N)])
	## The quickest it can go here and still make every bend ahead.
	func safe(s:float,grip:float)->float:
		var v:=TOP
		for i in 14:
			var ahead:=i*.022
			v=minf(v,sqrt(grip/maxf(.6,bend_at(s+ahead))+2.*1.3*ahead))
		return v
	func go(dt:float)->void:
		var run:=off_we_go(dt) and ready_
		var all:=N*step_*LAPS
		for i in karts.size():
			var k:Dictionary=karts[i]
			k.spin=maxf(0.,k.spin-dt)
			var want:=0.
			if run and k.spin<=0.:
				if i==0:want=TOP if held else .10
				else:want=safe(k.s,GRIP)*(k.skill+.05*sin(clock*.7+i*2.)+clampf((karts[0].s-k.s)*.06,-.05,.05))
			if k.home>=0.:want=.16
			k.v=move_toward(k.v,want,dt*(.62 if want>k.v else 1.30))
			k.s+=k.v*dt
			var hard_:float=k.v*k.v*bend_at(k.s)
			if i==0 and run and k.spin<=0.:
				slip=move_toward(slip,1.2 if hard_>GRIP*[1.35,1.12,1.][hard] else 0.,dt*(clampf(hard_/GRIP,1.,2.4)*1.9 if hard_>GRIP else 2.6))
				if slip>.35 and int(clock*16.)!=int((clock-dt)*16.):puff("snow",k.node.position,2)
				if slip>=1.:
					slip=0.
					k.spin=1.05
					k.v=0.
					miss(k.node.position+Vector3(0,.1,0),"Whoops, dizzy!")
					puff("star",k.node.position+Vector3(0,.08,0),8)
			var f:=fposmod(k.s/step_,float(N))
			var at:Vector2=line[int(f)].lerp(line[(int(f)+1)%N],f-int(f))
			var ahead_:Vector2=(line[(int(f)+2)%N]-line[int(f)]).normalized()
			var curve:float=bend[int(f)]
			at+=ahead_.orthogonal()*(k.lane+(signf(curve)*slip*.034 if i==0 else 0.))
			k.node.position=Vector3(at.x,.0115+(0. if still else absf(sin(clock*17.+i))*.0022*minf(1.,k.v*3.)),at.y)
			k.yaw=lerp_angle(k.yaw,atan2(ahead_.x,ahead_.y)-(curve*.035+signf(curve)*slip*.75 if i==0 else curve*.035),1.-exp(-dt*16.))
			k.node.rotation=Vector3(0,k.yaw+(k.spin/1.05*TAU*2. if k.spin>0. and not still else 0.),clampf(curve*k.v*.05,-.22,.22))
			if k.s>=all and k.home<0. and run:
				k.home=racing
				if i==0:
					held=false
					placed(karts.slice(1).filter(func(o):return o.home>=0.).size(),racing)
					return used(1.5)
		you_are(karts[0].node.position+Vector3(0,.105,0))
		note_="Lap %d of %d   %s"%[clampi(int(karts[0].s/(N*step_))+1,1,LAPS),LAPS,["First","Second","Third","Fourth"][place_of(karts.map(func(k):return k.s))]]

# --- things that come toward you ---------------------------------------------
class Rush extends "res://play/arcade_race.gd":
	const FAR := .68
	const ME := .25
	var course:Array=[] # {s, x, kind}, nearest first
	var items:Array=[]
	var dist:=0.
	var speed:=.4
	var long:=10.
	func lay(s:float,x:float,kind:String,more:={})->void:
		more.merge({"s":s,"x":x,"kind":kind,"passed":false})
		course.append(more)
	func make_item(_e:Dictionary)->Node3D:return null
	func pass_(_e:Dictionary)->void:pass
	func clear_road()->void:
		for e in items:e.node.queue_free()
		items.clear()
		course.clear()
		dist=0.
	func flow(dt:float)->void:
		dist+=speed*dt
		while not course.is_empty() and course[0].s-dist<FAR:
			var e:Dictionary=course.pop_front()
			e.node=make_item(e)
			items.append(e)
		for e in items.duplicate():
			var z:float=ME-(e.s-dist)
			e.node.position.z=z
			# They grow out of the mist and shrink away at the edge.
			var k:=smoothstep(ME-FAR,ME-FAR+.12,z)*(1.-smoothstep(.36,.42,z))
			e.node.scale=e.node.get_meta("full",Vector3.ONE)*maxf(.001,k)*e.get("pop",1.)
			if not e.passed and e.s<=dist:
				e.passed=true
				pass_(e)
			if z>.42:
				items.erase(e)
				e.node.queue_free()

# --- sleds -----------------------------------------------------------------
class Sled extends Rush:
	const GAP := .072
	var me:Node3D
	var x:=0.
	var want:=0.
	var tumble:=0.
	var all:=0
	func open()->void:
		turns=1
		cloth("#7fbde6")
		strip([Vector2(0,-.42),Vector2(0,.41)],.64,Color("#a9d3ec"),.0085,false)
		var banks:=[]
		for i in 30:
			for k in [-1.,1.]:banks.append([Vector3(k*(.322+.010*sin(i*1.9)),.012,-.41+i*.028),Vector3(.062,.034+.010*sin(i*2.3),.050),Color("#ffffff") if i%3 else Color("#dff1fc")])
		sprinkle(banks)
		for i in 3:put("tool_sleepcloud",Vector3((i-1)*.27,.020,-.415),.25,0,true)
		me=holder(Vector3(0,.012,ME),true)
		ride(put("tool_sled",Vector3.ZERO,.135,180,true),me,Vector3.ZERO)
		ride(pal(0,Vector3.ZERO,.105,180),me,Vector3(0,.030,.010))
		look(Vector3(0,.62,1.02),Vector3(0,.0,-.055))
	func fresh()->void:
		clear_road()
		rng.seed=hash(id)+level*97
		x=0.
		want=0.
		tumble=0.
		all=0
		var gates:=16+level/2
		var gap:=lerpf(.52,.40,lv())
		var mid:=0.
		for i in gates:
			var s:=1.1+i*gap
			mid=clampf(mid+rng.randf_range(-1.,1.)*lerpf(.14,.24,lv()),-.20,.20)
			lay(s,mid,"gate",{"hue":i%2})
			all+=10
			for j in 3:lay(s-gap*(.25+.17*j),lerpf(last_x,mid,.5+.25*j),"star")
			all+=9
			if i>1 and rng.randf()<.30+.45*lv():
				var side:=-1. if mid>0. else 1.
				lay(s-gap*.5,clampf(mid+side*rng.randf_range(.16,.26),-.27,.27),["man","pine","pine"][i%3])
			lay(s-gap*.35,-.40,"tree")
			lay(s-gap*.7,.40,"tree")
			last_x=mid
		long=1.1+gates*gap+.35
		lay(long,0.,"arch")
		course.sort_custom(func(a,b):return a.s<b.s)
		goal=all*.80*[.75,1.,1.1][hard]
		speed=.05
		count_in()
	var last_x:=0.
	func make_item(e:Dictionary)->Node3D:
		if e.kind=="gate":
			var g:=holder(Vector3(e.x,.010,0),true)
			for k in [-1.,1.]:ride(put("tool_raceflag_%d"%e.hue,Vector3.ZERO,.135,0,true),g,Vector3(k*GAP*ease_(),0,0))
			return g
		if e.kind=="star":return put("tool_starlamp",Vector3(e.x,.030,0),.034,0,true)
		if e.kind=="arch":return put("tool_racearch",Vector3(0,.010,0),.50,0,true)
		return put({"man":"tool_snowman","pine":"tool_snowpine","tree":"tool_snowpine"}[e.kind],Vector3(e.x,.010,0),{"man":.115,"pine":.15,"tree":.17}[e.kind],e.s*70. if e.kind!="man" else 0.,true)
	func down(p:Vector3)->void:want=p.x
	func move(p:Vector3,_by:Vector3)->void:want=p.x
	func pass_(e:Dictionary)->void:
		var near:=absf(e.x-x)
		match e.kind:
			"gate":
				if near<GAP*ease_() and tumble<=0.:
					gain(10,Vector3(e.x-.13,.17,ME))
					speed=minf(speed+.035,.80)
				else:miss(Vector3(e.x,.12,ME),"Round the outside!")
			"star":
				if near<.050*ease_():
					gain(3,Vector3(e.x+.10,.10,ME))
					e.pop=.001
			"man","pine":
				if near<.058/ease_():
					tumble=.9
					speed=.12
					miss(Vector3(e.x,.12,ME),"Poof! Snow everywhere")
					puff("snow",Vector3(x,.08,ME),20)
			"arch":
				joy()
				puff("confetti",Vector3(0,.25,ME),26)
				used(1.4)
	func go(dt:float)->void:
		var run:=off_we_go(dt)
		tumble=maxf(0.,tumble-dt)
		if run and ready_:
			speed=move_toward(speed,lerpf(.40,.60,lv())*[.85,1.,1.12][hard],dt*.35)
			flow(dt)
		elif run:
			speed=move_toward(speed,0.,dt*.5)
			flow(dt)
		var was:=x
		if tumble<=0.:x=move_toward(lerpf(x,clampf(want,-.28,.28),1.-exp(-dt*9.)),clampf(want,-.28,.28),dt*.05)
		var side:=(x-was)/maxf(dt,.001)
		me.position=Vector3(x,.012+(0. if still else absf(sin(clock*11.))*.004*minf(1.,speed*2.)),ME)
		me.rotation.y=lerp_angle(me.rotation.y,-clampf(side*.7,-.6,.6)+(tumble/.9*TAU if tumble>0. and not still else 0.),1.-exp(-dt*(30. if tumble>0. else 10.)))
		me.rotation.z=lerpf(me.rotation.z,clampf(-side*.45,-.35,.35),1.-exp(-dt*8.))
		if run and absf(side)>.35 and int(clock*14.)!=int((clock-dt)*14.):puff("snow",Vector3(x,.02,ME+.05),2)
		note_="%d%% down the hill"%int(clampf(dist/long,0.,1.)*100.)

# --- boats -----------------------------------------------------------------
class Boats extends "res://play/arcade_race.gd":
	const WIDE := Vector2(.405,.300)
	var boats:Array=[]
	var rings:Array=[]
	var pads:Array=[]
	var puffs:=0.
	var breeze:=Vector2.ZERO
	func open()->void:
		turns=1
		whole(100.)
		board("tool_fairpond",Vector3(0,-.006,.02))
		look(Vector3(0,.95,.88),Vector3(0,0,.0))
		for i in 40:
			var a:=Vector2.from_angle(TAU*i/40.)*WIDE
			var b:=Vector2.from_angle(TAU*(i+1)/40.)*WIDE
			wall(a+Vector2(0,.02),b+Vector2(0,.02),.5)
		var n:=6+level/4
		var last:=Vector2(-.25,.12)
		for i in n:
			var best:=Vector2.ZERO
			var far:=-1.
			for t in 30:
				var q:=Vector2.from_angle(rng.randf()*TAU)*sqrt(rng.randf())*(WIDE-Vector2(.085,.085))+Vector2(0,.02)
				var d:=minf(q.distance_to(last),.34)+minf(.10,q.length()*.4)
				if d>far:
					far=d
					best=q
			rings.append({"p":best,"node":put("tool_buoyring",Vector3(best.x,.010,best.y),.105*ease_(),0,true)})
			last=best
		for i in 2+level/5:
			for t in 40:
				var q:=Vector2.from_angle(rng.randf()*TAU)*sqrt(rng.randf())*(WIDE-Vector2(.07,.07))+Vector2(0,.02)
				if rings.all(func(r):return r.p.distance_to(q)>.10) and pads.all(func(o):return o.distance_to(q)>.17) and q.distance_to(Vector2(-.25,.12))>.12:
					pads.append(q)
					peg(q,.030,.9)["pad"]=put("tool_lilypad",Vector3(q.x,.009,q.y),.072,i*77.,true)
					break
		if level>8:breeze=Vector2.from_angle(level*2.1)*.05*lv()
	func fresh()->void:
		for b in boats:b.node.queue_free()
		boats.clear()
		for i in 3:
			var n:=holder(Vector3.ZERO,true)
			ride(put("tool_teaboat_%d"%i,Vector3.ZERO,.115,0,true),n,Vector3.ZERO)
			ride(pal(i,Vector3.ZERO,.068),n,Vector3(0,.022,.006))
			boats.append({"p":Vector2(-.28+.075*i,.09+.075*i),"v":Vector2.ZERO,"r":.044,"m":1.,"node":n,"next":0,"home":-1.,"yaw":1.5,"skill":(lerpf(.115,.215,lv())-.022*(i-1))*[.85,1.,1.10][hard]})
		count_in()
		_rings()
	func _rings()->void:
		for i in rings.size():
			var on:bool=i==boats[0].next
			rings[i].node.visible=i>=boats[0].next and i<=boats[0].next+1
			rings[i].node.set_meta("lit",on)
	func move(p:Vector3,by:Vector3)->void:
		if racing<0.:return
		var b:Dictionary=boats[0]
		b.v=(b.v+Vector2(by.x,by.z)*1.05).limit_length(.52)
		puffs+=by.length()
		if puffs>.09:
			puffs=0.
			puff("snow",p+Vector3(0,.03,0),2)
			ring_out("select",.7+rng.randf()*.2)
	func go(dt:float)->void:
		var run:=off_we_go(dt) and ready_
		for i in boats.size():
			var b:Dictionary=boats[i]
			if run and b.home<0.:
				var to:Vector2=rings[b.next].p
				if i:
					var way:Vector2=(to-b.p).normalized()
					for q in pads: # they steer round the lily pads
						var d:Vector2=b.p-q
						if d.length()<.09:way+=(d.normalized()+d.normalized().orthogonal()*.8)*(1.-d.length()/.09)*1.6
					b.v=b.v.move_toward(way.normalized()*b.skill,dt*.55)
				else:b.v+=breeze*dt
				if b.p.distance_to(to)<.056*ease_():
					b.next+=1
					if i==0:
						note(b.next*2)
						puff("bubble",Vector3(to.x,.05,to.y),10)
						pop("%d"%b.next,screen(stage.global_position+Vector3(to.x,.08,to.y)),BERRY)
					if b.next>=rings.size():
						b.home=racing
						b.next=rings.size()-1
						if i==0:
							placed(boats.slice(1).filter(func(o):return o.home>=0.).size(),racing)
							return used(1.5)
					if i==0:_rings()
			roll(b,dt,.85 if i==0 else .3,func(w,h):
				if w.has("pad") and h>.05:
					squash(w.pad,.35)
					w.pad.create_tween().tween_method(func(k:float):if is_instance_valid(w.pad):squash(w.pad,k),.35,0.,.5).set_trans(Tween.TRANS_ELASTIC))
			if b.home>=0.:b.v=b.v.move_toward((b.p-Vector2(0,.02)).normalized()*.12,dt*.5) # done: off to the shore, out of the way
			else:
				for j in i:
					if boats[j].home<0.:knock(boats[j],b,.5)
			if b.v.length()>.015:b.yaw=lerp_angle(b.yaw,atan2(b.v.x,b.v.y),1.-exp(-dt*6.))
			b.node.position=Vector3(b.p.x,.012+(0. if still else sin(clock*2.4+i*2.)*.004),b.p.y)
			b.node.rotation=Vector3(0. if still else sin(clock*2.1+i)*.07,b.yaw,0. if still else sin(clock*1.7+i*1.9)*.09)
		var late:=boats.slice(1).map(func(b):return b.home)
		if run and (late.min()>=0. and racing-late.max()>15. or racing>150.): # everyone waits on the shore
			placed(boats.size()-1,racing)
			return used(1.5)
		for r in rings:
			if r.node.visible:squash(r.node,(-.16 if r.node.get_meta("lit") else .25)+(0. if still else sin(clock*5.)*.06))
		you_are(boats[0].node.position+Vector3(0,.150,0))
		note_="Ring %d of %d   %s"%[boats[0].next+1,rings.size(),["First","Second","Third"][place_of(boats.map(func(b):return b.next*10.-b.p.distance_to(rings[b.next].p)))]]

# --- pets ------------------------------------------------------------------
class PetRace extends "res://play/arcade_race.gd":
	const MINE := -.10 # where my pet runs on the table
	const LANE := [.215,.075,-.060,-.190]
	const FLOW := .46 # how quick the ground slides
	var pets:Array=[]
	var beats:Array=[] # {t, kind, node, done}
	var turf:Array=[]
	var heat:=.35
	var combo:=0
	var long:=10.
	var spoken:=0
	func open()->void:
		turns=1
		whole(100.)
		cloth("#8fd07c")
		for z in LANE:
			strip([Vector2(-.43,z),Vector2(.43,z)],.112,Color("#dfae78"),.0085,false)
		var fence:=[]
		for i in 34:
			for z in [LANE[0]+.068,-.258]:fence.append([Vector3(-.43+i*.026,.013,z),Vector3(.018,.018,.018),Color("#ffffff") if i%2 else Color("#f28ba6")])
		sprinkle(fence)
		for i in 30:
			var z:float=(LANE[i%4])+(-.03 if i%3 else .028)
			turf.append(token("petal",Color("#fff0dc") if i%2 else Color("#e3b27e"),Vector3(-.43+i*.0287,.0105,z),.018,true,true))
		look(Vector3(-.02,.72,1.02),Vector3(-.02,.03,-.035))
	func fresh()->void:
		for p in pets:p.node.queue_free()
		pets.clear()
		for b in beats:
			if is_instance_valid(b.node):b.node.queue_free()
		beats.clear()
		rng.seed=hash(id)+level*97
		var mine:String=play.pets.pet.id if is_instance_valid(play.pets.pet) else "kitten"
		var others:=Pets.LIST.keys().filter(func(p):return p!=mine)
		for i in 4:
			var which:String=mine if i==0 else others[(level*7+i*11)%others.size()]
			var n:=Pet.new(which)
			stage.add_child(n)
			_near_layer(n)
			n.calm=still
			n.scale=Vector3.ONE*.125/maxf(.05,n.height())
			n.rotation.y=PI*.5
			pets.append({"node":n,"d":0.,"home":-1.,"jump":0.,"skill":(lerpf(.36,.84,lv())-.07*(i-1))*[.85,1.,1.08][hard]})
		var gap:=lerpf(1.02,.60,lv())
		var t:=1.4
		while t<40.:
			beats.append({"t":t,"kind":"hedge" if rng.randf()<.30+.2*lv() else "treat","node":null,"done":false})
			t+=gap*(.5 if level>6 and rng.randf()<.15+.15*lv() else 1.)
		heat=.35
		combo=0
		long=6.2+level*.10
		count_in()
	func soon()->int:
		for i in beats.size():
			if not beats[i].done:return i
		return -1
	func down(_p:Vector3)->void:
		if racing<0.:return
		var i:=soon()
		pets[0].jump=.42
		pets[0].node.squish(.7)
		ring_out("select",1.5)
		if i<0:return
		var off_:=absf(beats[i].t-racing)
		if off_>.26*ease_():return
		var good:=off_<.10*ease_()
		beats[i].done=true
		combo+=1
		heat=minf(1.,heat+(.17 if good else .09))
		note([0,2,4,7,9,12,14,16][combo%8])
		pop("Perfect!" if good else "Hop!",screen(stage.global_position+Vector3(MINE,.20,LANE[0])),BERRY)
		pets[0].node.joy(.8)
		if beats[i].kind=="treat":
			puff("heart",Vector3(MINE,.08,LANE[0]),5)
			if is_instance_valid(beats[i].node):beats[i].node.hide()
	func go(dt:float)->void:
		var run:=off_we_go(dt)
		var at_:=soon()
		if run and ready_ and at_>=0 and racing-beats[at_].t>.20*ease_():
			beats[at_].done=true
			combo=0
			heat=maxf(.10,heat-(.26 if beats[at_].kind=="hedge" else .10))
			if beats[at_].kind=="hedge":
				miss(Vector3(MINE,.18,LANE[0]),"Oof!")
				pets[0].node.squish(2.)
				puff("petal",Vector3(MINE,.05,LANE[0]),8)
				if is_instance_valid(beats[at_].node):beats[at_].node.rotation.z=-1.1
		if run:heat=move_toward(heat,.30,dt*.035)
		for b in beats:
			var x:float=MINE+(b.t-maxf(0.,racing))*FLOW
			if b.node==null and x<.43:
				b.node=put("tool_hurdle" if b.kind=="hedge" else "treat_"+Pets.LIST[pets[0].node.id].fav,Vector3(x,.010,LANE[0]),.085 if b.kind=="hedge" else .050,90 if b.kind=="hedge" else 0,true)
			if b.node!=null and is_instance_valid(b.node):
				b.node.position.x=x
				if b.kind=="treat" and not still:b.node.position.y=.022+absf(sin(clock*5.+b.t))*.014
				if x<-.43:b.node.queue_free()
		for i in pets.size():
			var p:Dictionary=pets[i]
			var speed_:=0.
			if run and p.home<0.:speed_=.30+.26*(heat if i==0 else clampf(p.skill+.12*sin(racing*.9+i*2.3)+clampf((pets[0].d-p.d)*.12,-.08,.08),.05,1.))
			elif run:speed_=.20
			p.d+=speed_*dt
			p.jump=maxf(0.,p.jump-dt)
			p.node.pace=speed_*3.2
			p.node.hop_goal(0.)
			var up_:=sin(PI*p.jump/.42)*.060
			var x:float=MINE+clampf((p.d-pets[0].d)*.75,-.30,.46)
			p.node.position=Vector3(lerpf(p.node.position.x if p.node.position.x else x,x,1.-exp(-dt*8.)),.010+up_,LANE[i])
			if i and run and not still and p.jump<=0. and rng.randf()<dt*.5:p.jump=.42
			if p.d>=long and p.home<0.:
				p.home=racing
				if i==0 and ready_:
					var place:=pets.slice(1).filter(func(o):return o.home>=0.).size()
					placed(place,racing)
					p.node.act("cheer",1.4)
					p.node.joy()
					used(1.6)
		if run:
			for i in turf.size():
				turf[i].position.x-=FLOW*dt*(1. if ready_ else .4)
				if turf[i].position.x<-.43:turf[i].position.x+=.86
		you_are(pets[0].node.position+Vector3(0,.165,0))
		note_="%d%% there   %s"%[int(clampf(pets[0].d/long,0.,1.)*100.),["First","Second","Third","Fourth"][place_of(pets.map(func(p):return p.d))]]

# --- picnic dash -------------------------------------------------------------
class Dash extends Rush:
	const LANES := [-.175,0.,.175]
	var me:Node3D
	var body:Node3D
	var lane:=1
	var jump:=0.
	var duck:=0.
	var trip:=0.
	var from:=Vector3.ZERO
	var swiped:=false
	var tiles:Array=[]
	func open()->void:
		turns=1
		cloth("#8ccf7a")
		strip([Vector2(0,-.42),Vector2(0,.41)],.57,Color("#c98f7a"),.0085,false)
		for l in LANES:
			strip([Vector2(l,-.42),Vector2(l,.41)],.158,Color("#e58aa2"),.0092,false)
		for i in 21:
			var t:=shape3(disc_mesh(),Color("#f9c9cf"),Vector3(LANES[i%3],.0098,-.42+(i/3)*.12),Vector3(.120,.002,.050))
			t.layers=1
			tiles.append(t)
		for i in 3:put("tool_sleepcloud",Vector3((i-1)*.25,.020,-.415),.23,0,true)
		me=holder(Vector3(0,.012,ME),true)
		body=pal(0,Vector3.ZERO,.150,180)
		ride(body,me,Vector3.ZERO)
		look(Vector3(0,.66,1.03),Vector3(0,.0,-.05))
	func fresh()->void:
		clear_road()
		rng.seed=hash(id)+level*97
		lane=1
		jump=0.
		duck=0.
		trip=0.
		var rows_:=15+level/2
		var gap:=lerpf(.62,.44,lv())
		var all:=0
		var free:=1
		for i in rows_:
			var s:=1.2+i*gap
			var next_:=clampi(free+rng.randi_range(-1,1),0,2)
			for l in 3:
				var kind:=""
				if l==next_:kind=["","hedge","sign"][rng.randi_range(0,2)] if rng.randf()<.45+.4*lv() else ""
				elif rng.randf()<.55+.4*lv():kind=["jamjar","hedge","sign","jamjar"][rng.randi_range(0,3)]
				if kind!="":lay(s,LANES[l],kind,{"lane":l,"best":l==next_})
			all+=5
			for j in 3:
				lay(s-gap*(.60-.17*j),LANES[next_],"star",{"lane":next_})
				all+=3
			for k in [-1.,1.]:lay(s-gap*.4*(1.+k*.3),k*.385,"side",{"n":i+int(k>0)})
			free=next_
			lay(s+.001,0.,"row")
		long=1.2+rows_*gap+.25
		lay(long,0.,"arch")
		course.sort_custom(func(a,b):return a.s<b.s)
		goal=all*.80*[.75,1.,1.1][hard]
		speed=.05
		bumped=false
		count_in()
	var bumped:=false
	func make_item(e:Dictionary)->Node3D:
		match e.kind:
			"row":return holder(Vector3.ZERO,true)
			"star":return put("tool_starlamp",Vector3(e.x,.045,0),.042,0,true)
			"arch":return put("tool_racearch",Vector3(0,.010,0),.52,0,true)
			"side":return put(["tool_sweettree_0","tool_golfjelly","tool_sweettree_1","tool_sweettree_2"][e.n%4],Vector3(e.x,.006,0),[.14,.07,.13,.14][e.n%4],e.n*40.,true)
			"hedge":return put("tool_hurdle",Vector3(e.x,.010,0),.150,0,true)
			"sign":return put("tool_lowsign",Vector3(e.x,.010,0),.185,0,true)
		return put("tool_jamjar",Vector3(e.x,.010,0),.150,0,true)
	func down(p:Vector3)->void:
		from=p
		swiped=false
	func move(p:Vector3,_by:Vector3)->void:
		var d:=p-from
		if swiped or maxf(absf(d.x),absf(d.z))<.045:return
		swiped=true
		if absf(d.x)>absf(d.z):step_to(lane+int(signf(d.x)))
		elif d.z<0.:leap()
		else:
			duck=.62
			jump=0.
			ring_out("select",.8)
	func up(_p:Vector3)->void:
		if not swiped:leap() # a plain tap jumps
	func leap()->void:
		if jump>0.:return
		jump=.60
		duck=0.
		ring_out("select",1.5)
	func step_to(l:int)->void:
		lane=clampi(l,0,2)
		ring_out("select",1.2)
	func pass_(e:Dictionary)->void:
		var here:bool=e.get("lane",-1)==lane
		match e.kind:
			"star":
				if here and trip<=0.:
					gain(3,Vector3(e.x+.11,.12,ME))
					e.pop=.001
			"jamjar","hedge","sign":
				if not here:return
				if e.kind=="hedge" and jump>.06 or e.kind=="sign" and duck>.02:return
				bumped=true
				trip=.75
				speed=.14
				miss(Vector3(e.x,.16,ME),{"jamjar":"Bonk! Jam","hedge":"Jump this one","sign":"Mind your ears"}[e.kind])
				puff("star",Vector3(e.x,.12,ME),9)
			"row":
				if not bumped:gain(5,Vector3(LANES[lane]-.12,.20,ME))
				bumped=false
			"arch":
				joy()
				puff("confetti",Vector3(0,.25,ME),26)
				used(1.4)
	func go(dt:float)->void:
		var run:=off_we_go(dt)
		trip=maxf(0.,trip-dt)
		jump=maxf(0.,jump-dt)
		duck=maxf(0.,duck-dt)
		if run:
			speed=move_toward(speed,lerpf(.44,.66,lv())*[.82,1.,1.12][hard] if ready_ else 0.,dt*.5)
			flow(dt)
			for t in tiles:
				t.position.z+=speed*dt
				if t.position.z>.42:t.position.z-=.84
		var step_:=clock*lerpf(9.,13.,lv())
		var going:=minf(1.,speed*3.) if run else 0.
		me.position.x=lerpf(me.position.x,LANES[lane],1.-exp(-dt*13.))
		me.position.y=.012+sin(PI*jump/.60)*.150+(0. if still else absf(sin(step_))*.016*going)
		me.rotation.z=(LANES[lane]-me.position.x)*-2.6+(0. if still else sin(step_)*.07*going)
		me.rotation.x=(-.16*going if duck<=0. else -.5)+(sin(trip*22.)*.3*trip if not still else 0.)
		squash(body,.42 if duck>0. else (0. if still else cos(step_*2.)*.06*going-.12*sin(PI*jump/.60)))
		note_="%d%% of the path"%int(clampf(dist/long,0.,1.)*100.)
