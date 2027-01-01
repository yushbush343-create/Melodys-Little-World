extends RefCounted
## The eight sports of the little fair.
const Fair := preload("res://play/arcade_data.gd")

static func game(id:String)->Control:
	return {"golf":Golf,"bowling":Bowling,"basket":Basket,"rings":Rings,"archery":Archery,"soccer":Soccer,"pingpong":PingPong,"hockey":Hockey}[id].new()

# --- teacup golf -----------------------------------------------------------
class Golf extends "res://play/arcade.gd":
	## s start, c cup, par, o things in the way: w candy wall, b jelly bumper,
	## m windmill, h honey, p milk, f wind that pushes, t tunnel from to.
	const COURSES := [
		{"s":[0,.26],"c":[0,-.20],"par":2,"o":[]},
		{"s":[-.30,.26],"c":[.28,-.20],"par":2,"o":[["b",0,.02]]},
		{"s":[0,.28],"c":[0,-.22],"par":2,"o":[["w",-.16,.02,.16,.02]]},
		{"s":[-.34,.26],"c":[-.34,-.20],"par":3,"o":[["w",-.44,.04,-.08,.04]]},
		{"s":[0,.28],"c":[0,-.22],"par":2,"o":[["m",0,.02]]},
		{"s":[-.32,.24],"c":[.32,.24],"par":3,"o":[["w",0,.36,0,-.10]]},
		{"s":[.30,.26],"c":[-.28,-.20],"par":2,"o":[["h",0,.04,.11],["b",-.10,-.16]]},
		{"s":[0,.28],"c":[0,-.22],"par":3,"o":[["p",0,.02,.11],["b",-.24,-.02],["b",.24,-.02]]},
		{"s":[-.34,.28],"c":[.34,-.22],"par":3,"o":[["w",-.44,.10,.12,.10],["w",-.12,-.08,.44,-.08]]},
		{"s":[0,.28],"c":[.30,-.20],"par":3,"o":[["t",0,.04,-.30,-.20],["w",-.44,-.05,.44,-.05]]},
		{"s":[-.30,.26],"c":[.30,-.18],"par":3,"o":[["m",-.10,.08],["m",.16,-.06]]},
		{"s":[.34,.28],"c":[-.34,-.22],"par":3,"o":[["f",0,.03,.30,0.],["b",-.16,-.12]]},
		{"s":[0,.28],"c":[0,-.22],"par":3,"o":[["w",-.10,-.12,.10,-.12],["w",-.10,-.12,-.10,-.26],["b",.26,-.02],["b",-.26,-.02]]},
		{"s":[-.36,.30],"c":[.36,.30],"par":4,"o":[["w",-.20,.36,-.20,-.10],["w",.20,.36,.20,-.10],["m",0,.12]]},
		{"s":[0,.30],"c":[0,.02],"par":3,"o":[["w",-.14,.12,.14,.12],["w",-.14,.12,-.14,-.06],["w",.14,.12,.14,-.06]]},
		{"s":[-.34,.28],"c":[.34,-.22],"par":3,"o":[["p",0,.18,.10],["p",0,-.12,.10],["b",.20,.04]]},
		{"s":[.34,.28],"c":[.30,-.20],"par":3,"o":[["w",.44,.10,-.10,.10],["h",-.28,.04,.10],["w",.10,-.06,.44,-.06]]},
		{"s":[0,.30],"c":[0,-.24],"par":3,"o":[["m",-.18,.06],["m",.18,.06],["b",0,-.08]]},
		{"s":[-.36,.30],"c":[-.36,-.24],"par":4,"o":[["t",.32,.26,.32,-.20],["w",-.44,.04,.44,.04],["b",0,-.16]]},
		{"s":[.36,.30],"c":[-.36,-.24],"par":4,"o":[["w",.44,.14,-.18,.14],["w",-.44,-.04,.18,-.04],["m",0,.05],["f",0,-.16,.12,0.]]}
	]
	const SIDE := Vector2(.44,.33)
	const MID := .03
	const TOP := .012
	var ball:={}
	var cup:=Vector2.ZERO
	var start_:=Vector2.ZERO
	var course:={}
	var mills:Array=[]
	var strokes:=0
	var hand=null
	var sunk:=0.
	var warp:=0.
	var cupnode:Node3D
	func open()->void:
		turns=1
		whole(100.)
		board("tool_golfgreen",Vector3(0,-.002,MID))
		look(Vector3(0,.84,.86),Vector3(0,0,.045))
	func fresh()->void:
		walls.clear()
		mills.clear()
		course=COURSES[level-1]
		strokes=0
		sunk=0.
		for s in [[-1,-1,1,-1],[1,-1,1,1],[1,1,-1,1],[-1,1,-1,-1]]:wall(Vector2(s[0]*SIDE.x,MID+s[1]*SIDE.y),Vector2(s[2]*SIDE.x,MID+s[3]*SIDE.y),.75,.004)
		for o in course.o:_thing(o)
		cup=Vector2(course.c[0],course.c[1])
		start_=Vector2(course.s[0],course.s[1])
		cupnode=put("tool_golfcup",Vector3(cup.x,TOP,cup.y),.17*sqrt(ease_()))
		ball={"p":start_,"v":Vector2.ZERO,"r":.021,"m":1.,"node":put("tool_strawball",Vector3.ZERO,.046)}
		show_ball(ball,0.,TOP+.021)
		note_="Par %d"%course.par
	func _thing(o:Array)->void:
		var p:=Vector2(o[1],o[2])
		match o[0]:
			"w":
				var q:=Vector2(o[3],o[4])
				wall(p,q,.75,.014)
				var n:=maxi(1,roundi(p.distance_to(q)/.066))
				for i in n:
					var at:=p.lerp(q,(i+.5)/n)
					put("tool_golfcane",Vector3(at.x,TOP,at.y),p.distance_to(q)/n*1.04,rad_to_deg(-(q-p).angle()))
			"b":
				var w:=peg(p,.040,1.25)
				w["node"]=put("tool_golfjelly",Vector3(p.x,TOP,p.y),.092)
			"m":
				var w:=wall(p,p,.8,.012)
				mills.append([w,p,put("tool_golfmill",Vector3(p.x,TOP,p.y),.25),mills.size()])
			"h":
				var h:=holder(Vector3(p.x,TOP,p.y))
				bit(h,disc_mesh(),Color("#f2b13c"),Vector3(0,.002,0),Vector3(o[3]*2.,.004,o[3]*2.))
				bit(h,disc_mesh(),Color("#ffd676"),Vector3(-.02,.004,-.02),Vector3(o[3]*1.1,.003,o[3]*.8))
			"p":
				var h:=holder(Vector3(p.x,TOP,p.y))
				bit(h,disc_mesh(),Color("#e8d9c4"),Vector3(0,.001,0),Vector3(o[3]*2.15,.003,o[3]*2.15))
				bit(h,disc_mesh(),Color("#ffffff"),Vector3(0,.003,0),Vector3(o[3]*2.,.004,o[3]*2.))
			"f":
				for i in 6:
					var t:=token("flower",Color("#ffb7cf"),Vector3(p.x-.3+.1*i,TOP+.02,p.y+.02*sin(i*2.)),.026)
					t.set_meta("wind",[p,i,o[3]])
			"t":
				put("tool_burrow",Vector3(p.x,TOP-.004,p.y),.13)
				put("tool_burrow",Vector3(o[3],TOP-.004,o[4]),.13)
	func launch(v:Vector2)->void:
		ball.v=v.limit_length(1.5)
		strokes+=1
		dots([])
		ring_out("place",1.4)
	func down(p:Vector3)->void:
		if ball.v==Vector2.ZERO and sunk<=0.:hand=Vector2(p.x,p.z)
	func move(p:Vector3,_by:Vector3)->void:
		if hand==null:return
		var v:Vector2=((hand-Vector2(p.x,p.z))*5.).limit_length(1.5)
		var line:=[]
		for i in int([12,8,5][hard]):
			if v.length()>.1:
				var q:Vector2=ball.p+v.normalized()*(.045+.034*i)*minf(1.,.35+v.length()*.6)
				line.append(Vector3(q.x,TOP+.02,q.y))
		dots(line)
	func up(p:Vector3)->void:
		if hand==null:return
		var v:Vector2=(hand-Vector2(p.x,p.z))*5.
		hand=null
		dots([])
		if v.length()>.12:launch(v)
	func _hit(w:Dictionary,hard_:float)->void:
		ring_out("select",1.+minf(.8,hard_))
		if w.has("node") and not still:
			squash(w.node,.35)
			create_tween().tween_method(func(k:float):if is_instance_valid(w.node):squash(w.node,k),.35,0.,.35).set_trans(Tween.TRANS_ELASTIC)
	func go(dt:float)->void:
		for m in mills:
			var a:float=clock*(1.5 if m[3]%2 else -1.5)*pace()
			if still:a*=.5
			var d:=Vector2.from_angle(a)*.105
			m[0].a=m[1]-d
			m[0].b=m[1]+d
			if is_instance_valid(m[2]):m[2].rotation.y=-a
		for n in loose:
			if is_instance_valid(n) and n.has_meta("wind"):
				var w:Array=n.get_meta("wind")
				n.position.x=w[0].x-.36+fposmod(.12*w[1]+clock*.35*signf(w[2]),.72)
				n.rotation.y=clock*2.+w[1]
		breathe(cupnode,0,.02)
		if not ready_:return
		if sunk>0.:
			sunk-=dt
			ball.node.position=ball.node.position.lerp(Vector3(cup.x,TOP+.012,cup.y),1.-exp(-dt*14.))
			if sunk<=0.:used(.6)
			return
		if ball.v==Vector2.ZERO:return
		var slow:=.95
		for o in course.o:
			var p:=Vector2(o[1],o[2])
			var far:float=p.distance_to(ball.p)
			if o[0]=="h" and far<o[3]:slow=4.5
			elif o[0]=="f" and absf(ball.p.y-p.y)<.09:ball.v+=Vector2(o[3],0)*dt*1.4
			elif o[0]=="p" and far<o[3]*.92:
				puff("bubble",Vector3(ball.p.x,.04,ball.p.y),12)
				miss(Vector3(ball.p.x,.1,ball.p.y),"Splash!")
				ball.p=start_
				ball.v=Vector2.ZERO
				ball.node.rotation=Vector3.ZERO
			elif o[0]=="t" and warp<=0. and far<.034:
				ball.p=Vector2(o[3],o[4])
				ball.v=ball.v.limit_length(.8)
				warp=.7
				ring_out("pet",1.6)
		warp-=dt
		roll(ball,dt,slow,_hit)
		show_ball(ball,dt,TOP+.021)
		if ball.p.distance_to(cup)<.038*sqrt(ease_()) and ball.v.length()<1.15:
			ball.v=Vector2.ZERO
			sunk=.45
			var n:=maxi(20,100-20*maxi(0,strokes-int(course.par)))
			gain(n,Vector3(cup.x,.14,cup.y),"In one!" if strokes==1 else "Plop!")
			joy()
		elif ball.v.length()<.03:
			ball.v=Vector2.ZERO
			if strokes>=int(course.par)+4:
				# Always kind: the last one is dropped in by hand.
				hop(ball.node,Vector3(cup.x,TOP+.012,cup.y),.12,.5)
				gain(20,Vector3(cup.x,.14,cup.y),"A little help")
				used(1.)
		note_="Par %d   Hit %d"%[course.par,strokes]

# --- penguin bowling -------------------------------------------------------
class Bowling extends "res://play/arcade.gd":
	const LANE := .19
	const SHAPES := [
		[[0,0],[-1,1],[1,1],[-2,2],[0,2],[2,2]],
		[[0,0],[-1,1],[1,1],[-2,2],[0,2],[2,2],[-3,3],[-1,3],[1,3],[3,3]],
		[[-3,1],[-2,1],[-1,1],[0,1],[1,1],[2,1],[3,1]],
		[[0,0],[0,1],[0,2],[0,3],[-2,1.5],[2,1.5]],
		[[-2,0],[2,0],[-3,1],[3,1],[-2,2],[2,2],[0,3],[0,1]],
		[[-3,0],[-2,1],[-1,2],[0,3],[1,2],[2,1],[3,0]],
		[[-3,0],[-3,2],[3,0],[3,2],[0,1],[-1,3],[1,3]],
		[[-1,0],[1,0],[-1,1.5],[1,1.5],[-1,3],[1,3],[-3,1.5],[3,1.5]],
		[[0,0],[-1,1],[1,1],[-3,1],[3,1],[-2,2],[2,2],[0,3]],
		[[-3,0],[-1,0],[1,0],[3,0],[-2,1.5],[0,1.5],[2,1.5],[-1,3],[1,3]]
	]
	var ball:={}
	var pins:Array=[]
	var thrown:=false
	var throws:=0
	var from=null
	var life_:=0.
	func open()->void:
		turns=3
		board("tool_lane",Vector3(0,-.003,.02))
		look(Vector3(0,.62,1.02),Vector3(0,.03,-.07))
		goal=SHAPES[(level-1)%10].size()*3*8.2
	func fresh()->void:
		pins.clear()
		throws=0
		walls.clear()
		if hard==0:
			for k in [-1.,1.]:wall(Vector2(k*(LANE+.008),.5),Vector2(k*(LANE+.008),-.5),.7,.004)
		for s in SHAPES[(level-1)%10]:
			var p:=Vector2(s[0]*.047,-.10-s[1]*.062)
			pins.append({"p":p,"v":Vector2.ZERO,"r":.023,"m":.55,"down":false,"home":p,"t":0.,"node":put("tool_penguin",Vector3(p.x,.004,p.y),.100)})
		_ball()
	func _ball()->void:
		thrown=false
		life_=0.
		if ball.has("node") and is_instance_valid(ball.node):
			loose.erase(ball.node)
			ball.node.queue_free()
		ball={"p":Vector2(0,.36),"v":Vector2.ZERO,"r":.042,"m":2.2,"gut":false,"node":put("tool_snowball",Vector3.ZERO,.088)}
		show_ball(ball,0.,.046)
		note_="Roll %d of 2"%(throws+1)
	func down(p:Vector3)->void:
		if thrown:return
		from=Vector2(p.x,p.z)
		ball.p.x=clampf(p.x,-LANE+.05,LANE-.05)
	func move(p:Vector3,_by:Vector3)->void:
		if from==null or thrown:return
		var d:Vector2=Vector2(p.x,p.z)-from
		if d.y>-.02:
			ball.p.x=clampf(p.x,-LANE+.05,LANE-.05)
			from=Vector2(p.x,minf(from.y,p.z))
			dots([])
		else:
			var v:=Vector2(d.x*1.1,d.y).normalized()
			dots(range(int([14,8,4][hard])).map(func(i):return Vector3(ball.p.x+v.x*(.07+.05*i),.03,ball.p.y+v.y*(.07+.05*i))).filter(func(q):return absf(q.x)<LANE))
	func up(p:Vector3)->void:
		if from==null or thrown:return
		var d:Vector2=Vector2(p.x,p.z)-from
		from=null
		dots([])
		if d.y>-.03:return
		ball.v=Vector2(d.x*1.1,d.y).normalized()*clampf(d.length()*5.,1.1,1.9)
		thrown=true
		ring_out("place",.7)
	func go(dt:float)->void:
		for i in pins.size():
			var a:Dictionary=pins[i]
			if a.down:
				a.t=minf(1.,a.t+dt*3.6)
				var to:Vector2=a.v if a.v.length()>.01 else a.get("way",Vector2.UP)
				a.way=to.normalized()
				a.node.rotation=Vector3(a.way.y,0,-a.way.x)*1.45*ease(a.t,.5)
			elif level>10 and not thrown and not still:
				# Up here they shuffle along the ice while they wait.
				a.p.x=a.home.x+sin(clock*1.1*pace()+a.home.y*20.)*.030
			if not a.down:breathe(a.node,i,.05)
			a.p+=a.v*dt
			a.v*=exp(-2.4*dt)
			a.node.position=Vector3(a.p.x,.006+(.022*sin(a.t*PI) if a.down else 0.),a.p.y)
		if not thrown or not ready_:return
		life_+=dt
		if not ball.gut:
			roll(ball,dt,.18)
			if absf(ball.p.x)>LANE:
				ball.gut=true
				miss(Vector3(ball.p.x,.12,ball.p.y),"Whee!")
			for a in pins:
				if knock(ball,a,.35)>.08:_fall(a)
		else:
			ball.p.x=move_toward(ball.p.x,signf(ball.p.x)*.225,dt*.4)
			ball.p.y+=ball.v.y*dt
		for i in pins.size():
			for j in range(i+1,pins.size()):
				if knock(pins[i],pins[j],.4)>.07:
					_fall(pins[i])
					_fall(pins[j])
		show_ball(ball,dt,.046 if not ball.gut else .022)
		if ball.p.y<-.44:ball.node.visible=false
		if life_>.6 and (life_>4. or ball.p.y<-.46 and pins.all(func(a):return a.v.length()<.06) or ball.v.length()<.05):_count()
	func _fall(a:Dictionary)->void:
		if a.down:return
		a.down=true
		gain(10,Vector3(a.p.x,.16,a.p.y))
		ring_out("pet",1.2+rng.randf()*.8)
	func _count()->void:
		throws+=1
		var up_:=pins.filter(func(a):return not a.down)
		if up_.is_empty():
			gain(pins.size()*(5 if throws==1 else 2),Vector3(0,.30,-.2),"Strike!" if throws==1 else "Spare!")
			joy()
			puff("snow",Vector3(0,.2,-.2),20)
			return used(1.3)
		if throws>=2:return used(.9)
		for a in pins:
			if a.down:hop(a.node,a.node.position+Vector3(0,-.12,-.05),.05,.35)
		pins=up_
		_ball()

# --- frog hoops ------------------------------------------------------------
class Basket extends "res://play/arcade.gd":
	const FROM := Vector3(0,.055,.32)
	const R := .036
	var frog:Node3D
	var hoop:=Vector3(0,.27,-.24)
	var balls:Array=[] # in the air
	var mine:Node3D
	var hand=null
	var gulp:=0.
	var streak:=0
	func rim()->float:return .064*sqrt(ease_())
	func open()->void:
		timed(45.,8)
		goal=100.+level*4 if calm or duo else 240.+level*9 # the clock lets many more peaches fly
		cloth("#86cf9c")
		frog=put("tool_frog",Vector3(0,0,hoop.z),.30,0,true)
		look(Vector3(0,.72,1.20),Vector3(0,.16,-.06))
	func fresh()->void:
		balls.clear()
		_peach()
	func _peach()->void:mine=put("tool_peach",FROM,R*2.1)
	func throw(v:Vector3)->void:
		balls.append({"p":FROM,"v":v,"node":mine,"in":false,"rim":false})
		mine=null
		dots([])
		ring_out("select",1.5)
	func speed(d:Vector2)->Vector3:
		var k:=clampf(d.length()/.26,0.,1.)
		return Vector3(-d.x*3.,lerpf(1.7,3.1,k),-lerpf(.45,1.05,k))
	func down(p:Vector3)->void:
		if mine:hand=Vector2(p.x,p.z)
	func move(p:Vector3,_by:Vector3)->void:
		if hand==null or mine==null:return
		var d:Vector2=Vector2(p.x,p.z)-hand
		if d.y>.02:dots(arc(FROM,speed(d),.02))
		else:dots([])
		mine.position=FROM+Vector3(d.x*.25,0,clampf(d.y,0.,.2)*.3)
	func up(p:Vector3)->void:
		if hand==null or mine==null:return
		var d:Vector2=Vector2(p.x,p.z)-hand
		hand=null
		if d.y>.02:throw(speed(d))
		else:
			dots([])
			mine.position=FROM
	func go(dt:float)->void:
		var wide:=0. if level<4 else minf(.24,.05+.012*level)
		hoop.x=sin(clock*.9*pace())*wide
		if level>12:hoop.z=-.24+sin(clock*.6*pace())*.06
		frog.position=Vector3(hoop.x,0 if still else absf(sin(clock*1.8*pace()))*(.02 if wide>0. else .006),hoop.z)
		frog.rotation.z=-cos(clock*.9*pace())*.10 if wide>0. and not still else 0.
		gulp=maxf(0.,gulp-dt*2.5)
		squash(frog,sin(gulp*PI)*.22+(0. if still else sin(clock*2.4)*.015))
		for b in balls:
			var was:Vector3=b.p
			b.v.y-=G*dt
			b.p+=b.v*dt
			if not still:b.node.rotate(Vector3(1,.2,0).normalized(),-dt*7.)
			b.node.position=b.p
			if b.in:
				if b.p.y<hoop.y-.10:b.node.visible=false
				continue
			var flat:=Vector2(b.p.x-hoop.x,b.p.z-hoop.z)
			if was.y>=hoop.y and b.p.y<hoop.y and b.v.y<0. and flat.length()<rim():
				b.in=true
				b.v=Vector3(0,-.8,0)
				gulp=1.
				streak+=1
				gain((20 if not b.rim else 15)+mini(10,(streak-1)*5),hoop+Vector3(0,.16,0),"Gulp!" if streak<3 else "%d in a row!"%streak)
				continue
			# The lip of the mouth: a soft ring to bounce on.
			var lip:=hoop+Vector3(flat.x,0,flat.y).normalized()*(rim()+.012)
			var d:Vector3=b.p-lip
			if d.length()<R*.85 and b.v.dot(d)<0.:
				b.rim=true
				b.v=b.v.bounce(d.normalized())*.55
				ring_out("select",1.1)
			if b.p.y<R and b.v.y<0.:
				b.v=Vector3(b.v.x*.7,-b.v.y*.5,b.v.z*.7)
				b["hops"]=b.get("hops",0)+1
				if b.hops==1:
					streak=0
					miss(b.p+Vector3(0,.12,0))
		for b in balls.filter(func(e):return e.p.y<-.2 or e.get("hops",0)>3 or not e.node.visible):
			balls.erase(b)
			b.node.queue_free()
			loose.erase(b.node)
			if not clocked():return used(.4)
		if clocked() and mine==null and (balls.is_empty() or balls.back().p.z<.0):_peach()

# --- bunny ear rings -------------------------------------------------------
class Rings extends "res://play/arcade.gd":
	const FROM := Vector3(0,.09,.36)
	const UP := 1.7
	var bunnies:Array=[]
	var ring_:Node3D
	var fly:={}
	var hand=null
	func open()->void:
		turns=6
		goal=110.+level*3
		cloth("#9ad27e")
		look(Vector3(0,.70,1.00),Vector3(0,.10,-.03))
		var n:=3+mini(3,level/5)
		for i in n:
			var a:=i*2.399+level*.7
			var p:=Vector3(sin(a)*(.10+.045*i),0,-.10-.24*float(i)/n+cos(a)*.05)
			var worth:int=10+10*(i*3/n)
			bunnies.append({"home":p,"p":p,"n":worth,"got":0,"node":put("tool_earbunny",p,.19-.012*i,0,true)})
			var tag:=token("star",Color(["#a9c8f5","#f6cf6b","#f28ba6"][worth/10-1]),p+Vector3(0,.004,.075),.040,true,true)
			tag.set_meta("of",i)
			bunnies[i]["tag"]=tag
	func reach()->float:return .046*ease_()
	func fresh()->void:
		fly={}
		ring_=put("tool_ring_%d"%(shot%4),FROM,.115*sqrt(ease_()))
	func speed(d:Vector2)->Vector3:return Vector3(-d.x*2.4,UP,-lerpf(.45,1.5,clampf(d.length()/.26,0.,1.)))
	func throw(v:Vector3)->void:
		fly={"p":FROM,"v":v}
		dots([])
		ring_out("select",1.7)
	func down(p:Vector3)->void:
		if fly.is_empty():hand=Vector2(p.x,p.z)
	func move(p:Vector3,_by:Vector3)->void:
		if hand==null:return
		var d:Vector2=Vector2(p.x,p.z)-hand
		dots(arc(FROM,speed(d),.11) if d.y>.02 else [])
	func up(p:Vector3)->void:
		if hand==null:return
		var d:Vector2=Vector2(p.x,p.z)-hand
		hand=null
		dots([])
		if d.y>.02:throw(speed(d))
	func go(dt:float)->void:
		for i in bunnies.size():
			var b:Dictionary=bunnies[i]
			if level>5:b.p.x=b.home.x+sin(clock*.8*pace()+i*2.)*(.02+.05*lv())
			var high:=0.
			if level>11 and not still:high=maxf(0.,sin(clock*1.6*pace()+i*1.9))*.03
			b.node.position=b.p+Vector3(0,high,0)
			b.tag.position=b.p+Vector3(0,.004,.075)
			breathe(b.node,i,.035)
		if fly.is_empty() or not ready_:return
		fly.v.y-=G*dt
		fly.p+=fly.v*dt
		ring_.position=fly.p
		if not still:ring_.rotation=Vector3(sin(clock*9.)*.25,clock*9.,0)
		if fly.v.y>0. or fly.p.y>.125:return
		var i:=nearest(bunnies,fly.p,reach(),func(b):return b.p)
		ring_.rotation=Vector3.ZERO
		if i>=0:
			var b:Dictionary=bunnies[i]
			b.got+=1
			loose.erase(ring_)
			ring_.reparent(b.node)
			var t:=ring_.create_tween()
			t.tween_property(ring_,"position",Vector3(0,b.node.to_local(stage.global_position+b.node.position+Vector3(0,.085+.014*mini(3,b.got),0)).y,0),.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			gain(b.n+(5 if b.got==1 else 0),b.p+Vector3(0,.26,0),"Boop!")
			puff("heart",b.p+Vector3(0,.2,0),8)
			used(.7)
		else:
			hop(ring_,Vector3(fly.p.x,.012,fly.p.z-.05),.05,.35)
			miss(fly.p+Vector3(0,.1,0),"Clink!")
			used(.7)

# --- moon archery ----------------------------------------------------------
class Archery extends "res://play/arcade.gd":
	const Z := -.30
	var marks_:Array=[]
	var cross:Node3D
	var arrow:Node3D
	var hold:=false
	var want:=Vector3.ZERO
	var spot:=Vector3(0,.3,Z)
	var fly:=-1.
	var wind:=0.
	var flags:Array=[]
	func open()->void:
		turns=6
		goal=78.+level
		cloth("#6e74b8")
		look(Vector3(0,.50,1.16),Vector3(0,.28,-.1))
		for i in 1+mini(2,level/6):
			marks_.append({"home":Vector3([0.,-.24,.24][i],[.32,.42,.24][i],Z),"p":Vector3.ZERO,"s":(.20-.025*i)*sqrt(ease_()),"node":put("tool_moontarget",Vector3.ZERO,(.20-.025*i)*sqrt(ease_()),0,true),"i":i})
		for i in 3:put("tool_sleepcloud",Vector3(-.36+.36*i,.02,Z+.02),.24,0,true)
		cross=token("heart",Color("#ee5f7c"),spot,.05,false,true)
		cross.visible=false
		for i in 7:flags.append(token("flower",Color("#ffd3e0"),Vector3.ZERO,.024,false,true))
	func fresh()->void:
		fly=-1.
		hold=false
		wind=0. if level<4 else rng.randf_range(-1,1)*(.03+.05*lv())
		arrow=put("tool_arrow",Vector3(0,.12,.40),.20)
		note_="Arrow %d of %d%s"%[shot/(2 if duo else 1)+1,turns,"" if absf(wind)<.01 else ("   Breeze to the right" if wind>0. else "   Breeze to the left")]
	func down(_p:Vector3)->void:
		hold=true
		want=aim(Z)
		spot=want
		cross.visible=true
	func move(_p:Vector3,_by:Vector3)->void:want=aim(Z)
	func up(_p:Vector3)->void:
		if not hold or fly>=0.:return
		hold=false
		fly=0.
		arrow.look_at_from_position(arrow.global_position,stage.global_position+spot)
		ring_out("place",1.8)
	func sway()->Vector3:
		if still:return Vector3.ZERO
		return Vector3(sin(clock*2.1),cos(clock*1.7),0)*[.006,.014,.024][hard]
	func go(dt:float)->void:
		for m in marks_:
			var w=clock*pace()*.9+m.i*2.
			m.p=m.home+(Vector3(sin(w)*(.05+.16*lv()),sin(w*1.4)*.05*lv(),0) if level>2 else Vector3.ZERO)
			m.node.position=m.p+Vector3(0,-m.s*.5,0)
			breathe(m.node,m.i,.025)
		for i in flags.size():
			flags[i].visible=absf(wind)>.01
			flags[i].position=Vector3(-.45+fposmod(i*.13+clock*wind*6.,.9),.16+.05*i,Z+.12)
			flags[i].rotation.z=clock*2.+i
		if hold:
			spot=spot.lerp(want+sway(),1.-exp(-dt*12.))
			cross.position=spot+Vector3(0,0,.05)
			cross.scale=Vector3.ONE*(1.+sin(clock*6.)*.08)
		if fly<0. or not ready_:return
		fly=minf(1.,fly+dt*3.2)
		var end:=spot+Vector3(wind,0,0)
		arrow.position=Vector3(0,.12,.40).lerp(end,fly)+Vector3(0,sin(fly*PI)*.03,0)
		if fly<1.:return
		cross.visible=false
		for m in marks_:
			var far:float=Vector2(end.x-m.p.x,end.y-m.p.y).length()/m.s
			if far<.56:
				var n:int=[20,14,8][0 if far<.15 else (1 if far<.34 else 2)]
				gain(n,end+Vector3(0,.10,.05),["Dream shot!","Lovely!","Tickles!"][0 if n==20 else (1 if n==14 else 2)])
				loose.erase(arrow)
				arrow.reparent(m.node)
				puff("star",end,8)
				return used(.8)
		miss(end+Vector3(0,.08,0),"Into the clouds")
		hop(arrow,arrow.position+Vector3(0,-.3,-.05),.05,.5)
		used(.8)

# --- cat in goal -----------------------------------------------------------
class Soccer extends "res://play/arcade.gd":
	const Z := -.30
	const HALF := .27
	var ball:={}
	var keeper:Node3D
	var kx:=0.
	var hogs:Array=[]
	var star_:Node3D
	var line:Array=[]
	var path:Array=[]
	var gone:=0.
	var dive:=0.
	func open()->void:
		turns=6
		goal=105.
		cloth("#7cc768")
		board("tool_goal",Vector3(0,0,Z-.04))
		keeper=put("tool_keeper",Vector3(0,.004,Z+.02),.15,0,true)
		look(Vector3(0,.80,1.08),Vector3(0,.05,-.02))
		for i in (0 if level<3 else mini(3,1+level/6)):
			hogs.append({"i":i,"p":Vector2.ZERO,"node":put("tool_hedgehog",Vector3.ZERO,.085,0,true)})
	func fresh()->void:
		path.clear()
		line.clear()
		gone=0.
		ball={"p":Vector2(rng.randf_range(-.16,.16)*lv(),.33),"v":Vector2.ZERO,"r":.032,"m":1.,"node":put("tool_melonball",Vector3.ZERO,.068)}
		show_ball(ball,0.,.036)
		star_=token("star",Color("#ffd35c"),Vector3((HALF-.06)*(1 if rng.randf()<.5 else -1),.10,Z),.07,false)
	func down(p:Vector3)->void:
		if path.is_empty():line=[ball.p,Vector2(p.x,p.z)] if Vector2(p.x,p.z).distance_to(ball.p)<.16 else []
	func move(p:Vector3,_by:Vector3)->void:
		if line.is_empty():return
		var q:=Vector2(p.x,p.z)
		if q.distance_to(line.back())>.018 and line.size()<80:line.append(q)
		var show_:=[]
		for i in range(1,line.size(),maxi(1,line.size()/13)):show_.append(Vector3(line[i].x,.03,line[i].y))
		dots(show_)
	func up(_p:Vector3)->void:
		dots([])
		if line.size()>2 and line.back().y<ball.p.y-.08:kick(line)
		line=[]
	## The drawn line, carried on straight until it crosses the goal.
	func kick(l:Array)->void:
		path=[ball.p]
		for q in l.slice(1):
			if q.y<path.back().y+.03:path.append(q)
		var way:Vector2=(path.back()-path[maxi(0,path.size()-4)]).normalized()
		if way.y>-.2:way=Vector2(way.x,-.5).normalized()
		for i in 30:
			if path.back().y<Z-.03:break
			path.append(path.back()+way*.03)
		ring_out("place",.9)
	func go(dt:float)->void:
		var reach_:=HALF-.09
		if ready_ and not path.is_empty():
			# He watches the ball and slides after it, a little late.
			kx=move_toward(kx,clampf(ball.p.x,-reach_,reach_),dt*(.16+.20*lv())*pace())
		else:kx=lerpf(kx,sin(clock*1.3*pace())*reach_*.75,1.-exp(-dt*3.))
		dive=lerpf(dive,clampf((ball.p.x-kx)*4. if not path.is_empty() else 0.,-1.,1.),1.-exp(-dt*8.))
		keeper.position.x=kx
		breathe(keeper,0,.04)
		if not still:
			keeper.rotation.z=-dive*.35
			keeper.position.y=.004+absf(sin(clock*5.))*.010
		for h in hogs:
			h.p=Vector2(sin(clock*.7*pace()+h.i*2.2)*.20,-.02-.055*h.i)
			h.node.position=Vector3(h.p.x,0 if still else absf(sin(clock*6.+h.i))*.012,h.p.y)
			h.node.rotation.y=cos(clock*.7*pace()+h.i*2.2)*1.1
		if is_instance_valid(star_):star_.rotation.y=sin(clock*2.)*.6
		if path.is_empty() or not ready_:return
		var step_:float=.95*dt
		while step_>0. and path.size()>1:
			var d:Vector2=path[1]-ball.p
			if d.length()<=step_:
				step_-=d.length()
				ball.p=path[1]
				path.remove_at(0)
			else:
				ball.v=d.normalized()*.95
				ball.p+=d.normalized()*step_
				step_=0.
		show_ball(ball,dt,.036)
		var at:=Vector3(ball.p.x,.16,ball.p.y)
		for h in hogs:
			if h.p.distance_to(ball.p)<.056:
				miss(at,"Boing! Hedgehog")
				return _bounce()
		if ball.p.y<Z+.06 and absf(ball.p.x-kx)<.062/sqrt(ease_()):
			miss(at,"Caught! So proud")
			ring_out("pet",.8)
			return _bounce()
		if ball.p.y<=Z or path.size()<2:
			if absf(ball.p.x)<HALF:
				var star_hit:bool=absf(ball.p.x-star_.position.x)<.075
				gain(30 if star_hit else 20,at,"Star corner!" if star_hit else "Goal!")
				if star_hit:star_.visible=false
				puff("confetti",at,14)
			else:miss(at,"Just wide")
			path.clear()
			hop(ball.node,Vector3(ball.p.x*.9,.036,Z-.09),.04,.3)
			used(.9)
	func _bounce()->void:
		path.clear()
		hop(ball.node,Vector3(ball.p.x*.6,.036,.16),.10,.55)
		used(1.)

# --- two on one phone: each finger keeps its own half ----------------------
class Versus extends "res://play/arcade.gd":
	var fingers:={} # index -> player
	var hands_:=[Vector3(0,0,.30),Vector3(0,0,-.30)]
	func _gui_input(event:InputEvent)->void:
		if not (event is InputEventScreenTouch or event is InputEventScreenDrag):
			if event is InputEventMouse and event.device==InputEvent.DEVICE_ID_EMULATION and duo:return accept_event()
			return super(event)
		if not duo or cam==null or over:return
		accept_event()
		var p:=point(event.position)
		if event is InputEventScreenTouch:
			if not event.pressed:
				fingers.erase(event.index)
				return
			fingers[event.index]=0 if p.z>0. else 1
		if fingers.has(event.index):hands_[fingers[event.index]]=p
	func down(p:Vector3)->void:hands_[0 if not duo or p.z>0. else 1]=p
	func move(p:Vector3,_by:Vector3)->void:down(p)

# --- pancake ping pong -----------------------------------------------------
class PingPong extends Versus:
	const END := .33
	const WIDE := .27
	var pans:Array=[]
	var x:=[0.,0.]
	var ball:Node3D
	var from:=0.
	var to:=0.
	var t:=0.
	var side:=0 # who must hit it next
	var speed:=1.
	var rally:=0
	var serve:=0.
	var slack:=0. # how far off Melody is this time
	var need:=5
	func open()->void:
		turns=999
		need=[3,5,7][hard]
		whole(need*20.)
		board("tool_pongtable",Vector3(0,0,0))
		for i in 2:pans.append(put("tool_paddle_%d"%i,Vector3(0,.07,END if i==0 else -END),.17,0,true))
		ball=put("tool_strawball",Vector3.ZERO,.042,0,true)
		look(Vector3(0,.72,1.12),Vector3(0,.04,-.06))
		hint="Slide your pan under the ball" if not duo else "One finger each, near and far"
		_serve(0)
	func _serve(to_:int)->void:
		side=to_
		t=0.
		serve=1.
		rally=0
		from=0.
		to=rng.randf_range(-.12,.12)
		speed=.62*pace()
		slack=0.
	func _back()->void:
		rally+=1
		speed=minf(1.7,speed*1.06)
		t=0.
		side=1-side
		# She reads most balls. The rest she only nearly reaches.
		slack=0. if side==0 or duo else (rng.randf_range(.10,.18)*signf(rng.randf()-.5) if rng.randf()<[.42,.26,.16][hard]-.10*lv()+.03*rally else 0.)
	func place_()->Vector3:
		var s:=-1. if side==0 else 1.
		var z:=lerpf(-END*-s,END*-s,t) # from the far pan to the near one, or back
		var h:=sin(t/.62*PI)*.13 if t<.62 else sin((t-.62)/.38*PI*.62)*.10
		return Vector3(lerpf(from,to,t),.045+h,z)
	func go(dt:float)->void:
		var fast:=1.6 if duo else (.55+.5*lv())*pace()
		x[0]=lerpf(x[0],clampf(hands_[0].x,-WIDE,WIDE),1.-exp(-dt*22.))
		var goal_x:float=hands_[1].x if duo else (to+slack if side==1 else 0.)
		x[1]=lerpf(x[1],clampf(goal_x,-WIDE,WIDE),1.-exp(-dt*22.)) if duo else move_toward(x[1],clampf(goal_x,-WIDE,WIDE),dt*fast)
		for i in 2:
			var near:=side==i and t>.75
			pans[i].position=Vector3(x[i],.062+(.03*sin((t-.75)*4.*PI) if near and not still else 0.),END if i==0 else -END)
			pans[i].rotation.z=clampf((to-x[i])*1.5,-.5,.5) if side==i else sin(clock*2.+i)*.05
		if not duo and play.main.room.perched()!="":
			play.main.room.perch_to(stage.global_position+Vector3(x[1]*.8,-table_height(),-back()))
		if serve>0.:
			serve-=dt
			ball.position=place_()+Vector3(0,.02*sin(clock*8.),0)
			return
		var was:=t
		t+=dt*speed*1.25
		ball.position=place_()
		if not still:ball.rotate(Vector3.RIGHT,dt*9.)
		if was<.62 and t>=.62:ring_out("select",1.5)
		if t<1.:return
		var off_:float=to-x[side]
		if absf(off_)<.078*sqrt(ease_() if side==0 else 1.):
			ring_out("place",1.3+rally*.04)
			from=to
			to=clampf(from*.35+off_*3.2+rng.randf_range(-.10,.10)*(1.+lv()),-WIDE,WIDE)
			squash(pans[side],.25)
			create_tween().tween_method(func(k:float):if is_instance_valid(pans[0]):squash(pans[0],k);squash(pans[1],k),.2,0.,.2)
			puff("star",ball.position,3)
			_back()
			return
		var won:=1-side
		if duo or won==0:
			who=won
			gain(20,Vector3(ball.position.x,.2,ball.position.z),"Point!")
			who=0
		else:
			score[1]+=20
			miss(ball.position+Vector3(0,.1,0),"Melody's point")
			_joy=1.1
			if not still:play.main.room._perch.clip="boing"
		note_="" if duo else "Melody %d"%(score[1]/20)
		if maxi(score[0],score[1])>=need*20:return wrap_up()
		_serve(won if won==0 else 0)

# --- macaron hockey --------------------------------------------------------
class Hockey extends Versus:
	const W := .27
	const L := .36
	const NET := .135
	var puck:={}
	var cups:Array=[]
	var need:=5
	var stuck:=0.
	var pause:=0.
	var camp:=0.
	var half_:=1.
	func net()->float:return NET*(1. if duo else [1.15,1.,.92][hard])
	func open()->void:
		turns=999
		timed(75.,999)
		need=[2,3,4][hard]
		whole(need*20.)
		board("tool_rink",Vector3(0,-.004,0))
		for k in [-1.,1.]:
			wall(Vector2(k*W,-L),Vector2(k*W,L),.9,.004)
			for e in [-1.,1.]:wall(Vector2(k*W,e*L),Vector2(k*net(),e*L),.9,.004)
		for i in (0 if level<6 else 1+level/8):
			var p:=Vector2([-.15,.15,0.][i%3],0.)
			var w:=peg(p,.026,1.15)
			w["node"]=put("tool_golfjelly",Vector3(p.x,.004,p.y),.062,0,true)
		for i in 2:cups.append({"p":Vector2(0,.24 if i==0 else -.24),"v":Vector2.ZERO,"r":.048,"m":8.,"node":put("tool_mallet_%d"%i,Vector3.ZERO,.100,0,true)})
		puck={"p":Vector2(0,.08),"v":Vector2.ZERO,"r":.030,"m":1.,"node":put("tool_puck",Vector3.ZERO,.062,0,true)}
		hands_=[Vector3(0,0,.24),Vector3(0,0,-.24)]
		look(Vector3(0,1.14,.80),Vector3(0,0,-.02))
		if duo:hint="One finger each, near and far"
	func _drive(i:int,to_:Vector2,dt:float,fast:float)->void:
		var c:Dictionary=cups[i]
		var low=.05 if i==0 else -L+c.r
		var high:float=L-c.r if i==0 else -.05
		var want:=Vector2(clampf(to_.x,-W+c.r,W-c.r),clampf(to_.y,low,high))
		var next:Vector2=c.p.move_toward(want,fast*dt)
		c.v=((next-c.p)/maxf(dt,.001)).limit_length(2.2)
		c.p=next
		c.node.position=Vector3(c.p.x,.004,c.p.y)
		if not still:
			c.node.rotation.z=-c.v.x*.12
			c.node.rotation.x=c.v.y*.12
	func go(dt:float)->void:
		_drive(0,Vector2(hands_[0].x,hands_[0].z),dt,3.)
		if duo:_drive(1,Vector2(hands_[1].x,hands_[1].z),dt,3.)
		else:
			# Melody guards, then darts out when the macaron comes to her side.
			var p:Vector2=puck.p
			var to_:=Vector2(clampf(p.x*(.35+.35*lv()),-.10,.10),-.27)
			var fast:=(.17+.45*lv())*pace()
			if p.y<-.02 and puck.v.y<.35:
				# Behind it first, then a real swing through it.
				var c:Vector2=cups[1].p
				if c.y<p.y-.05 and absf(c.x-p.x)<.035:
					to_=p+Vector2(0,.05)
					fast=.9+.5*lv()
				else:to_=Vector2(p.x if c.y<p.y-.05 else p.x+.09*signf(c.x-p.x+.001),p.y-.085)
			_drive(1,to_,dt,fast)
			play.main.room.perch_to(stage.global_position+Vector3(cups[1].p.x*.6,-table_height(),-back()))
		if pause>0.:
			pause-=dt
			return
		for c in cups:
			var hit:float=knock(c,puck,.9)
			if hit>.05:
				ring_out("place",1.+minf(.8,hit*.4))
				if hit>.6:puff("star",Vector3(puck.p.x,.05,puck.p.y),4)
		puck.v=puck.v.limit_length(1.8*sqrt(pace()))
		roll(puck,dt,.10,func(w,h):
			ring_out("select",1.+minf(.6,h))
			if w.has("node"):squash(w.node,.2))
		puck.node.position=Vector3(puck.p.x,.012,puck.p.y)
		if not still:puck.node.rotation.y+=dt*(puck.v.x+puck.v.y)*6.
		# Too long on one side: a breeze carries it over the middle.
		camp=camp+dt if signf(puck.p.y)==half_ else 0.
		half_=signf(puck.p.y)
		if camp>4.:
			camp=0.
			puck.v=Vector2(-puck.p.x*1.5,-half_*.8)
			puff("snow",Vector3(puck.p.x,.04,puck.p.y),8)
			ring_out("select",1.8)
		stuck=stuck+dt if puck.v.length()<.04 else 0.
		if stuck>2.5 or absf(puck.p.x)>W+.05:
			puck.p=Vector2(0,.08 if duo and rng.randf()<.5 else -.06)
			puck.v=Vector2(rng.randf_range(-.2,.2),.35)
			stuck=0.
		if absf(puck.p.y)>L+.02:
			var won:=0 if puck.p.y<0. else 1
			var at:=Vector3(puck.p.x,.12,puck.p.y)
			if duo or won==0:
				who=won
				gain(20,at,"Goal!")
				who=0
			else:
				score[1]+=20
				miss(at,"Melody scores")
				_joy=1.1
				if not still:play.main.room._perch.clip="boing"
			puff("confetti",at,14)
			note_="" if duo else "Melody %d"%(score[1]/20)
			puck.p=Vector2(0,-.08 if won==0 else .08)
			puck.v=Vector2.ZERO
			pause=.7
			puck.node.position=Vector3(puck.p.x,.012,puck.p.y)
			if maxi(score[0],score[1])>=need*20:return wrap_up()
