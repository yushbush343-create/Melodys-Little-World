extends RefCounted
## The seven booths of the little fair.
static func game(id:String)->Control:
	return {"claw":Claw,"balloons":Balloons,"marble":Marble,"pinball":Pinball,"coins":Coins,"ducks":Ducks,"stack":Stack}[id].new()

# --- cloud claw ------------------------------------------------------------
class Claw extends "res://play/arcade.gd":
	const HIGH := .40
	const CHUTE := Vector3(.37,0,.24)
	const LOOT := ["bear","duck","star","donut","mushroom","plush_frog","plush_pudding","plush_strawberry","jelly","globe_whale","lamp_moon","wind_snail","hug_strawberrycow","hug_moonbear","hug_eggchick","hug_axolotl"]
	var cloud:Node3D
	var toys:Array=[]
	var at:=Vector3(0,HIGH,.1)
	var want:=Vector3(0,HIGH,.1)
	var act:="steer"
	var t:=0.
	var got:=-1
	var slip:=false
	var shade:Node3D
	func open()->void:
		turns=6
		goal=95.
		cloth("#b79be8")
		board("tool_clawcase",Vector3(0,0,.0))
		cloud=put("tool_clawcloud",at,.24,0,true)
		shade=shape3(disc_mesh(),Color(.3,.2,.35,.35),Vector3.ZERO,Vector3(.07,.002,.07))
		look(Vector3(0,.92,1.20),Vector3(0,.17,-.02))
		_fill()
	func _fill()->void:
		var names:=LOOT.duplicate()
		mix_up(names)
		for i in 9:
			var a:=i*2.399
			var r:=.07+.042*sqrt(i)*2.1
			var rare:=i%4==3
			toys.append({"a":a,"r":minf(r,.27),"n":30 if rare else 20 if i%2 else 15,"held":false,"gone":false,
				"p":Vector3.ZERO,"node":put("toy_"+names[i],Vector3.ZERO,(.105 if rare else .135)*(1.-.12*lv()),rng.randf()*360.,true)})
		_spin(0.)
	func _spin(dt:float)->void:
		for i in toys.size():
			var e:Dictionary=toys[i]
			if e.gone or e.held:continue
			if level>3:e.a+=dt*(.10+.45*lv())*pace()
			e.p=Vector3(sin(e.a)*e.r-.03,.006,cos(e.a)*e.r*.8-.04)
			e.node.position=e.p
			breathe(e.node,i,.03)
	func fresh()->void:
		act="steer"
		got=-1
		note_="Grab %d of %d"%[shot/(2 if duo else 1)+1,turns]
		if toys.all(func(e):return e.gone):
			toys.clear()
			_fill()
	func down(p:Vector3)->void:move(p,Vector3.ZERO)
	func move(p:Vector3,_by:Vector3)->void:
		if act=="steer":want=Vector3(clampf(p.x,-.34,.34),HIGH,clampf(p.z,-.30,.24))
	func up(p:Vector3)->void:
		if act!="steer":return
		move(p,Vector3.ZERO)
		act="aim"
		t=0.
	func arms(open_:float)->void:
		for i in 3:
			var arm:Node3D=cloud.find_child("Arm%d"%i,true,false)
			if arm:arm.rotation.x=lerpf(.12,-.62,open_)
	func go(dt:float)->void:
		_spin(dt)
		var bob:=0. if still else sin(clock*2.2)*.010
		shade.position=Vector3(at.x,.008,at.z)
		t+=dt
		match act:
			"steer","aim":
				at=at.lerp(want+Vector3(sin(clock*2.4)*.02*lv(),0,0),1.-exp(-dt*7.))
				arms(1.)
				if act=="aim" and (t>.35):
					act="down"
					t=0.
					ring_out("select",.9)
			"down":
				at.y=move_toward(at.y,.115,dt*.75)
				if at.y<=.116:
					var i:=nearest(toys.filter(func(e):return not e.gone),at,.080*ease_(),func(e):return e.p)
					if i>=0:
						var e:Dictionary=toys.filter(func(o):return not o.gone)[i]
						got=toys.find(e)
						e.held=true
						slip=Vector2(e.p.x-at.x,e.p.z-at.z).length()>.052*ease_()
						ring_out("pet",1.6)
					act="lift"
					t=0.
			"lift":
				arms(maxf(0.,1.-t*5.) if got>=0 else .3)
				at.y=move_toward(at.y,HIGH,dt*.55)
				if got>=0 and slip and at.y>.27:
					var e:Dictionary=toys[got]
					e.held=false
					got=-1
					hop(e.node,e.p,.05,.35)
					miss(at,"It wriggled out!")
				if at.y>=HIGH:
					if got<0:
						if not slip:miss(at,"Just air")
						slip=false
						act="done"
						return used(.4)
					act="carry"
			"carry":
				at=at.move_toward(CHUTE+Vector3(0,HIGH,0),dt*.75)
				if at.distance_to(CHUTE+Vector3(0,HIGH,0))<.01:
					var e:Dictionary=toys[got]
					e.held=false
					e.gone=true
					hop(e.node,CHUTE+Vector3(0,.03,0),.10,.5)
					gain(e.n,CHUTE+Vector3(-.08,.34,0),"Got it!")
					puff("heart",CHUTE+Vector3(0,.2,0),10)
					joy()
					got=-1
					act="done"
					create_tween().tween_property(e.node,"scale",Vector3.ONE*.01,.3).set_delay(.7)
					return used(1.)
			"done":
				arms(1.)
				at=at.lerp(Vector3(0,HIGH,.1),1.-exp(-dt*4.))
				want=at
		cloud.position=at+Vector3(0,bob,0)
		if not still:cloud.rotation.z=clampf((want.x-at.x)*-1.2,-.3,.3) if act in ["steer","aim"] else 0.
		if got>=0:
			var e:Dictionary=toys[got]
			e.p=Vector3(e.p.x,.006,e.p.z)
			e.node.position=e.node.position.lerp(at+Vector3(0,-.13,0),1.-exp(-dt*16.))
			e.node.rotation.z=sin(clock*6.)*.12

# --- balloon zoo -----------------------------------------------------------
class Balloons extends "res://play/arcade.gd":
	const KIN := 6
	var air:Array=[]
	var next_:=0.
	var last_:=-1
	var combo:=0
	var left_out:=60
	func open()->void:
		timed(40.,1)
		turns=1
		goal=230.+level*8
		put("tool_napcushion",Vector3(0,0,-.05),.52,0,true)
		look(Vector3(0,.55,1.25),Vector3(0,.36,-.1))
	func down(_p:Vector3)->void:
		var best:=-1
		var near:=.085*ease_()
		for i in air.size():
			var d:=off(air[i].p)
			if d<near:
				near=d
				best=i
		if best>=0:burst_(air[best])
	func burst_(b:Dictionary)->void:
		air.erase(b)
		loose.erase(b.node)
		b.node.queue_free()
		if b.kind<0:
			combo=0
			last_=-1
			score[who]=maxi(0,score[who]-15)
			miss(b.p,"Bzz? You woke her")
			puff("petal",b.p,8)
			return
		combo=combo+1 if b.kind==last_ else 1
		last_=b.kind
		gain((25 if b.gold else 5)+5*mini(6,combo-1),b.p,"%s x%d"%[["Bunny","Kitty","Bear","Chick","Frog","Piglet"][b.kind],combo] if combo>1 else "")
		puff("confetti",b.p,8)
		note(combo*2)
		joy(combo==3)
	func go(dt:float)->void:
		next_-=dt
		if next_<=0. and (clocked() or left_out>0) and air.size()<14:
			next_=rng.randf_range(.45,.8)/pace()
			left_out-=1
			var bee:=rng.randf()<.08+.10*lv()
			var kind:=-1 if bee else (last_ if last_>=0 and rng.randf()<.30 else rng.randi()%KIN)
			var gold:=not bee and rng.randf()<.07
			var p:=Vector3(rng.randf_range(-.46,.46),-.12,rng.randf_range(-.28,.05))
			air.append({"kind":kind,"gold":gold,"p":p,"x":p.x,"w":rng.randf()*TAU,"v":rng.randf_range(.15,.24)*pace()*(1.5 if gold else 1.),
				"node":put("tool_beeballoon" if bee else "tool_zoo_%d"%kind,p,(.20 if not gold else .16)*sqrt(ease_()))})
			if gold:
				var ring__:=token("star",Color("#ffd35c"),Vector3.ZERO,.05,false)
				loose.erase(ring__)
				ring__.reparent(air.back().node,false)
				ring__.position=Vector3(0,.62,0)
				ring__.scale=Vector3.ONE*.6/maxf(.001,air.back().node.scale.x)*.2
		for i in air.size():
			var b:Dictionary=air[i]
			b.p.y+=b.v*dt
			b.p.x=b.x+sin(clock*1.6+b.w)*(.03+.05*lv())
			b.node.position=b.p-Vector3(0,.07,0)
			if not still:
				b.node.rotation=Vector3(0,sin(clock+b.w)*.35,cos(clock*1.6+b.w)*.16)
				squash(b.node,sin(clock*3.+b.w)*.03)
		for b in air.filter(func(e):return e.p.y>.98):
			air.erase(b)
			loose.erase(b.node)
			b.node.queue_free()
		note_="" if clocked() else "%d to come"%maxi(0,left_out)
		if not clocked() and left_out<=0 and air.is_empty():used(.2)

# --- marble brook ----------------------------------------------------------
class Marble extends "res://play/arcade.gd":
	const COLS := 5
	const Z := -.10
	const STEP := .125
	const HUES := ["#ee5f7c","#5b9bd9","#f6b73c","#6fbf8f"]
	var rows_:=3
	var leaves:={} # Vector2i(col,row) -> {"way","node"}
	var drops:Array=[] # where each marble falls in
	var ends:Array=[] # where it must land
	var set_:={}
	var tries:=0
	var run_:Array=[]
	var on_:=0
	var along:=0.
	var right_:=0
	var hop_:Node3D
	func flips()->bool:return level>7 # later a leaf turns over each time a marble slides off
	## The columns and rows a marble goes through; ways are changed when leaves flip.
	static func trail(col:int,rows__:int,ways:Dictionary,flip:bool)->Array:
		var out:=[Vector2i(col,-1)]
		for r in rows__:
			var c:=Vector2i(col,r)
			out.append(c)
			if ways.has(c):
				var to:int=col+ways[c]
				if to>=0 and to<COLS:
					col=to
					out.append(Vector2i(col,r))
					if flip:ways[c]=-ways[c]
		out.append(Vector2i(col,rows__))
		return out
	static func ends_of(from:Array,rows__:int,ways:Dictionary,flip:bool)->Array:
		var w:=ways.duplicate()
		return from.map(func(c):return trail(c,rows__,w,flip).back().x)
	## A board that surely has an answer, turned away from it a little.
	static func plan(lv_:int)->Dictionary:
		var r:=RandomNumberGenerator.new()
		r.seed=4001+lv_*131
		var rows__:=3+mini(3,lv_/5)
		var many:=1+mini(3,lv_/4)
		while true:
			var ways:={}
			for y in rows__:
				for x in COLS:
					if r.randf()<.34+.02*lv_ and (x+y)%2==lv_%2:ways[Vector2i(x,y)]=1 if r.randf()<.5 else -1
			var from:=[]
			for i in many:from.append(r.randi()%COLS)
			var to:=ends_of(from,rows__,ways,lv_>7)
			var once:={}
			for e in to:once[e]=true
			if ways.size()<2+lv_/4 or once.size()<many:continue
			var turned:=ways.duplicate()
			for k in turned:
				if r.randf()<.5:turned[k]=-turned[k]
			if ends_of(from,rows__,turned,lv_>7)==to:continue
			return {"rows":rows__,"from":from,"to":to,"ways":turned,"answer":ways}
		return {}
	func spot(c:Vector2i)->Vector3:return Vector3((c.x-2)*STEP,.10+(rows_-1-c.y)*.085+.03,Z+.035)
	func open()->void:
		turns=1
		whole(100.)
		var p:=plan(level)
		rows_=p.rows
		drops=p.from
		ends=p.to
		set_=p.ways.duplicate()
		board("tool_marbleboard",Vector3(0,0,Z-.01))
		for c in set_:leaves[c]={"way":set_[c],"node":put("tool_leaframp",spot(c)-Vector3(0,.012,0),.115,0,true)}
		for i in ends.size():put("tool_pail_%d"%i,Vector3((ends[i]-2)*STEP,.012,Z+.04),.095,0,true)
		hop_=put("tool_hopper",Vector3(0,.10+rows_*.085+.055,Z+.03),.17,0,true)
		look(Vector3(0,.42,1.12),Vector3(0,.29,Z))
		hop_.position.x=(drops[0]-2)*STEP
		_line()
	func _line()->void:
		note_=("Leaves flip after each marble.   " if flips() else "")+"Marbles %d"%drops.size()
		for c in leaves:leaves[c].node.rotation.z=-.42*leaves[c].way
	func fresh()->void:_load(0)
	func _load(i:int)->void:
		on_=i
		along=0.
		run_=[]

		if i<drops.size():
			var b:=holder(Vector3((drops[i]-2)*STEP,hop_.position.y+.03,Z+.045))
			bit(b,ball_mesh(),Color(HUES[i]),Vector3.ZERO,Vector3.ONE*.036)
			bit(b,ball_mesh(),Color.WHITE,Vector3(-.006,.009,.012),Vector3.ONE*.010,true)
			b.name="Marble%d"%i
			b.set_meta("i",i)
	func down(_p:Vector3)->void:
		if not run_.is_empty() or right_<0:return
		var a:=aim(Z+.03)
		var best=null
		var near:=.058
		for c in leaves:
			var d:=Vector2(a.x-spot(c).x,a.y-spot(c).y).length()
			if d<near:
				near=d
				best=c
		if best!=null and on_==0:
			set_[best]=-set_[best]
			leaves[best].way=set_[best]
			ring_out("select",1.4)
			return
		if Vector2(a.x-hop_.position.x,a.y-hop_.position.y-.04).length()<.12:let_run()
	func let_run()->void:
		ring_out("place",1.2)
		var now:={}
		for c in leaves:now[c]=leaves[c].way
		run_=trail(drops[on_],rows_,now,false).map(func(c):return spot(c) if c.y>=0 and c.y<rows_ else (Vector3((c.x-2)*STEP,.045,Z+.045) if c.y>=rows_ else Vector3((c.x-2)*STEP,hop_.position.y-.02,hop_.position.z+.015)))
		along=0.
	func ball_()->Node3D:
		for n in loose:
			if is_instance_valid(n) and n.has_meta("i") and n.get_meta("i")==on_:return n
		return null
	func go(dt:float)->void:
		for c in leaves:
			var n:Node3D=leaves[c].node
			n.rotation.z=lerp_angle(n.rotation.z,-.42*leaves[c].way+(0. if still else sin(clock*2.+c.x)*.03),1.-exp(-dt*14.))
		hop_.position.x=lerpf(hop_.position.x,(drops[mini(on_,drops.size()-1)]-2)*STEP,1.-exp(-dt*8.))
		breathe(hop_,1,.03)
		var b:=ball_()
		if b==null or run_.is_empty() or not ready_:return
		var was:=int(along)
		along+=dt*5.5
		var i:=mini(int(along),run_.size()-2)
		b.position=run_[i].lerp(run_[i+1],clampf(along-i,0.,1.))+Vector3(0,.012*absf(sin(along*PI)),0)
		b.rotation.z-=dt*9.
		if int(along)!=was and is_equal_approx(run_[i].y,run_[i+1].y):
			note(i*2)
			for c in leaves:
				if flips() and spot(c).distance_to(run_[i])<.01:leaves[c].way=-leaves[c].way
		if along<run_.size()-1:return
		run_=[]
		var col:=roundi(b.position.x/STEP)+2
		if col==ends[on_]:
			right_+=1
			ring_out("place",1.5)
			puff("star",b.position+Vector3(0,.05,0),8)
		else:miss(b.position+Vector3(0,.10,0),"Not that one")
		if on_+1<drops.size():
			_load(on_+1)
			let_run.call_deferred()
			return
		tries+=1
		if right_==drops.size():
			gain([100,75,60,50][mini(3,tries-1)],Vector3(0,.40,Z),"Every one home!")
			joy()
			puff("confetti",Vector3(0,.4,Z),20)
			return used(.9)
		if tries>=6:
			gain(30,Vector3(0,.40,Z),"Good trying")
			return used(.9)
		right_=0
		for n in loose.duplicate():
			if is_instance_valid(n) and n.has_meta("i"):
				loose.erase(n)
				n.free()
		for c in leaves:leaves[c].way=set_[c]
		_load(0)

# --- moon pinball ----------------------------------------------------------
class Pinball extends "res://play/arcade.gd":
	const W := .30
	const FLIP := .088
	var ball:={}
	var arms_:Array=[]
	var lamps:Array=[]
	var tilt:=Vector2(0,1.05)
	var stuck:=0.
	var launched:=false
	var began:=0 # the score when this ball came
	var times:=1 # points double when every star is lit
	func open()->void:
		turns=3
		goal=300.+level*10
		board("tool_pinboard",Vector3(0,-.003,0))
		look(Vector3(0,1.08,.84),Vector3(0,0,-.015))
		var top:=[Vector2(-W,.24)]
		for i in 9:
			var a:=PI*(1.-i/8.)
			top.append(Vector2(cos(a)*W,-.20-sin(a)*.17))
		top.append(Vector2(W,.24))
		for i in top.size()-1:wall(top[i],top[i+1],.45,.004)
		for k in [-1.,1.]:
			wall(Vector2(k*W,.24),Vector2(k*.125,.315),.25,.006)
			var w:=wall(Vector2(k*.125,.32),Vector2(k*.125,.32),.35,.011)
			arms_.append({"w":w,"k":k,"a":.42,"up":0.,"node":put("tool_ladle",Vector3(k*.125,.012,.32),.125,0,true)})
		var n:=3+mini(4,level/4)
		for i in n:
			var a:=TAU*i/n+level*.8
			var p:=Vector2(sin(a)*(.10+.05*(i%2)),-.12+cos(a)*(.11+.02*(i%2)))
			var w:=peg(p,.034 if i%2==0 else .028,1.05)
			w["node"]=put("tool_shroom",Vector3(p.x,.004,p.y),.085 if i%2==0 else .070,0,true)
			w["n"]=10
		for i in 4+level/7:
			var a:=TAU*(i+.5)/(4+level/7)+level
			lamps.append({"p":Vector2(sin(a)*.21,-.10+cos(a)*.17),"on":false,"node":null})
			lamps[i].node=put("tool_starlamp",Vector3(lamps[i].p.x,.003,lamps[i].p.y),.050,0,true)
	func fresh()->void:
		launched=false
		began=score[who]
		stuck=0.
		ball={"p":Vector2(.04*(1 if shot%2 else -1),.26),"v":Vector2.ZERO,"r":.017,"m":1.,"node":holder(Vector3.ZERO)}
		bit(ball.node,ball_mesh(),Color("#fdf3ff"),Vector3.ZERO,Vector3.ONE*.036)
		bit(ball.node,ball_mesh(),Color("#c9b0ee"),Vector3(.004,.011,.008),Vector3(.015,.012,.012))
		show_ball(ball,0.,.022)
		note_="Ball %d of %d   Tap to launch"%[shot/(2 if duo else 1)+1,turns]
	func down(p:Vector3)->void:
		if not launched:
			launched=true
			ball.v=Vector2(rng.randf_range(-.35,.35),-1.35)
			ring_out("place",1.6)
			note_="Ball %d of %d%s"%[shot/(2 if duo else 1)+1,turns,"   Stars x%d"%times if times>1 else ""]
			return
		flip(0 if p.x<0. else 1)
	func flip(i:int)->void:
		arms_[i].up=.16
		# A ball lying on the ladle always leaves it: near the tip it flies furthest.
		var w:Dictionary=arms_[i].w
		var q:=Geometry2D.get_closest_point_to_segment(ball.p,w.a,w.b)
		if q.distance_to(ball.p)<.042 and ball.v.y>-.5:ball.v=Vector2(-arms_[i].k*.22,-(.85+8.*q.distance_to(w.a)))
		ring_out("select",1.1)
	func _hit(w:Dictionary,hard_:float)->void:
		if not w.has("n"):return
		gain(w.n*times,Vector3(w.a.x,.12,w.a.y))
		squash(w.node,.3)
		create_tween().tween_method(func(k:float):if is_instance_valid(w.node):squash(w.node,k),.3,0.,.4).set_trans(Tween.TRANS_ELASTIC)
		if hard_<.5:ball.v+=(ball.p-w.a).normalized()*.45
	func go(dt:float)->void:
		for e in arms_:
			e.up-=dt
			var to:=-.50 if e.up>0. else .42
			var was:float=e.a
			e.a=move_toward(e.a,to,dt*13.)
			var w:Dictionary=e.w
			w.b=w.a+Vector2(-e.k*cos(e.a),sin(e.a))*FLIP
			w["w"]=(e.a-was)/maxf(dt,.001)*e.k*.35
			e.node.rotation.y=e.k*e.a+(PI if e.k>0. else 0.)
		for i in lamps.size():
			var l:Dictionary=lamps[i]
			l.node.scale=l.node.get_meta("full")*(1.25+.12*sin(clock*5.+i) if l.on else 1.)
			l.node.position.y=.018 if l.on else .003
		if not launched or not ready_:return
		ball.v+=tilt*pace()*dt
		ball.v=ball.v.limit_length(2.)
		roll(ball,dt,.12,_hit)
		show_ball(ball,dt,.022)
		for l in lamps:
			if not l.on and l.p.distance_to(ball.p)<.040:
				l.on=true
				gain(20*times,Vector3(l.p.x,.1,l.p.y),"Star!")
				note(lamps.filter(func(o):return o.on).size()*2)
				if lamps.all(func(o):return o.on):
					times+=1
					for o in lamps:o.on=false
					puff("star",Vector3(0,.2,-.1),24)
					joy()
					note_="Every star! Points x%d"%times
				break
		stuck=stuck+dt if ball.v.length()<.05 else 0.
		if stuck>1.2:
			ball.v=Vector2(rng.randf_range(-.4,.4),-.7)
			stuck=0.
		if score[who]-began>=goal*(.5 if duo else 1.): # with two players nobody waits long
			ball.node.visible=false
			puff("star",Vector3(ball.p.x,.1,ball.p.y),20)
			joy()
			note_="What a ball! It needs a nap now"
			return used(1.2)
		if ball.p.y>.40 or absf(ball.p.x)>W+.05 or ball.p.y<-.45:
			miss(Vector3(0,.1,.34),"Good night, ball")
			ball.node.visible=false
			used(.8)

# --- coin waterfall --------------------------------------------------------
class Coins extends "res://play/arcade.gd":
	const TOP := .60
	const Z := -.10
	const W := .33
	const CUPS := [10,20,40,20,10]
	var cloud:Node3D
	var x:=0.
	var want:=0.
	var coin:={}
	var piggy:Node3D
	var px:=0.
	var pegs:Array=[]
	func at3(p:Vector2)->Vector3:return Vector3(p.x,TOP-p.y,Z+.03)
	func open()->void:
		turns=8
		goal=170.+level
		board("tool_coinboard",Vector3(0,0,Z-.01))
		look(Vector3(0,.52,1.18),Vector3(0,.32,Z))
		for k in [-1.,1.]:wall(Vector2(k*W,-.1),Vector2(k*W,.62),.6,.004)
		for r in 5:
			for i in 5+(r%2):
				if level>4 and (r*7+i*3+level)%(9-mini(4,level/5))==0:continue
				var p:=Vector2((i-(4+r%2)*.5)*.125,.12+r*.075)
				var w:=peg(p,.013,.55)
				w["i"]=pegs.size()
				w["node"]=put("tool_shroom" if (r+i+level)%6==0 else "tool_starlamp",at3(p)-Vector3(0,.02,.0),.042,0,true)
				if (r+i+level)%6==0:
					w.k=1.2
					w["n"]=5
				pegs.append(w)
		for i in 4:wall(Vector2((i-1.5)*.132,.505),Vector2((i-1.5)*.132,.60),.3,.006)
		for i in 5:
			var t:=token("star" if CUPS[i]==40 else "heart",Color(["#a9c8f5","#f6cf6b","#f28ba6","#f6cf6b","#a9c8f5"][i]),Vector3((i-2)*.132,.045,Z+.05),[.030,.040,.055,.040,.030][i],false,true)
			t.name="Cup%d"%i
		cloud=put("tool_sleepcloud",Vector3(0,TOP+.005,Z+.02),.16,0,true)
		piggy=put("tool_piggy",Vector3(0,.0,Z+.13),.13,0,true)
	func fresh()->void:
		coin={"p":Vector2(x,.02),"v":Vector2.ZERO,"r":.018,"m":1.,"live":false,"node":put("tool_faircoin",at3(Vector2(x,.02)),.040)}
		note_="Coin %d of %d"%[shot/(2 if duo else 1)+1,turns]
	func down(_p:Vector3)->void:want=clampf(aim(Z).x,-W+.05,W-.05)
	func move(p:Vector3,_by:Vector3)->void:down(p)
	func up(_p:Vector3)->void:drop()
	func drop()->void:
		if coin.live:return
		coin.live=true
		coin.v=Vector2(rng.randf_range(-.05,.05),0)
		ring_out("select",1.7)
	func _hit(w:Dictionary,_h:float)->void:
		if not w.has("node"):return
		note([0,2,4,7,9,12,14,16][w.i%8])
		squash(w.node,.3)
		create_tween().tween_method(func(k:float):if is_instance_valid(w.node):squash(w.node,k),.3,0.,.3)
		if w.has("n"):gain(w.n,at3(w.a)+Vector3(0,.04,0))
		coin.v.x+=rng.randf_range(-.06,.06)
	func go(dt:float)->void:
		x=lerpf(x,want,1.-exp(-dt*12.))
		px=sin(clock*.55*pace())*.27
		cloud.position.x=x
		breathe(cloud,0,.05)
		piggy.position=Vector3(px,0 if still else absf(sin(clock*7.))*.010,Z+.13)
		piggy.rotation.y=.6*signf(cos(clock*.55*pace()))
		if not coin.live:
			coin.p=Vector2(x,.02)
			coin.node.position=at3(coin.p)
			if not still:coin.node.rotation.y=clock*3.
			return
		if not ready_:return
		coin.v.y+=1.7*dt
		coin.v=coin.v.limit_length(1.1)
		roll(coin,dt,.25,_hit)
		coin.node.position=at3(coin.p)
		if not still:coin.node.rotation.z-=coin.v.x*dt*30.
		if coin.p.y>.585:
			var i:=clampi(roundi(coin.p.x/.132)+2,0,4)
			var pig:=absf(px-coin.p.x)<.075*ease_()
			gain(CUPS[i]*(2 if pig else 1),at3(coin.p)+Vector3(0,.09,0),"Oink! Double" if pig else ("Jackpot!" if i==2 else ""))
			if pig:
				puff("heart",piggy.position+Vector3(0,.12,0),8)
				hop(coin.node,piggy.position+Vector3(0,.10,0),.10,.35)
			used(.55)

# --- duck pond -------------------------------------------------------------
class Ducks extends "res://play/arcade.gd":
	var flock:Array=[]
	var ring_:Node3D
	var want:=Vector3(0,.13,.2)
	var at:=Vector3(0,.13,.2)
	var dip:=0.
	var held:={}
	func open()->void:
		timed(45.,8)
		goal=130.+level*3 if calm or duo else 240.+level*8
		board("tool_fairpond",Vector3(0,-.006,.02))
		ring_=put("tool_hookring",at,.13,0,true)
		look(Vector3(0,.84,.92),Vector3(0,.02,.02))
		for i in 8:_duck(i)
	func _duck(i:int)->void:
		var gold:=i==7
		var worth:=[10,10,15,15,20,20,25,40][i] as int
		flock.append({"i":i,"n":worth,"a":TAU*i/8.*(1.+.5*(i%2)),"lane":i%2,"gold":gold,"away":0.,"under":0.,"p":Vector3.ZERO,"node":put("tool_pondduck_%d"%int(gold),Vector3.ZERO,.115 if not gold else .095,0,true)})
	func _place(d:Dictionary,dt:float)->void:
		var way:=1. if d.lane==0 else -1.
		d.a+=dt*way*(.32+.30*lv()+(.35 if d.gold else 0.))*pace()
		var r:=Vector2(.36,.26) if d.lane==0 else Vector2(.19,.12)
		d.p=Vector3(sin(d.a)*r.x,.004,cos(d.a)*r.y+.02)
		# From level 9 some of them dive for a moment.
		d.under=clampf(sin(clock*.8+d.i*1.7)*4.-2.6,0.,1.) if level>8 and d.i%2 else 0.
		d.node.position=d.p-Vector3(0,.075*d.under,0)
		d.node.rotation.y=atan2(cos(d.a)*r.x*way,-sin(d.a)*r.y*way)
		if not still:
			d.node.position.y+=sin(clock*3.+d.i)*.004
			d.node.rotation.z=sin(clock*2.6+d.i)*.08
	func down(p:Vector3)->void:
		if dip==0.:want=Vector3(clampf(p.x,-.45,.45),.13,clampf(p.z,-.33,.38))
	func move(p:Vector3,_by:Vector3)->void:down(p)
	func up(p:Vector3)->void:
		if dip!=0. or not held.is_empty():return
		down(p)
		at=want
		dip=.001
		ring_out("select",.9)
	func go(dt:float)->void:
		for d in flock:
			if d==held:continue
			if d.away>0.:
				d.away-=dt
				d.node.visible=d.away<=0.
			_place(d,dt)
		if dip==0.:at=at.lerp(want,1.-exp(-dt*14.))
		else:
			dip+=dt*2.6
			at.y=.13-.10*sin(minf(dip,1.)*PI) if held.is_empty() else lerpf(at.y,.24,1.-exp(-dt*6.))
			if dip>.45 and held.is_empty() and dip<.60:
				var up_:=flock.filter(func(d):return d.away<=0. and d.under<.5)
				var i:=nearest(up_,at,.062*ease_(),func(d):return d.p)
				if i>=0:
					held=up_[i]
					puff("bubble",held.p,8)
					ring_out("pet",1.9)
			if dip>=1. and held.is_empty():
				puff("bubble",Vector3(at.x,.01,at.z),4)
				miss(at,"Splish!")
				dip=0.
				if not clocked():used(.3)
			elif dip>2.2:
				gain(held.n,at+Vector3(0,.12,0),"Golden duck!" if held.gold else "%d stars"%(held.n/5))
				held.away=2.5
				held.node.visible=false
				held.node.rotation=Vector3.ZERO
				held={}
				dip=0.
				if not clocked():used(.3)
		if not held.is_empty():
			held.node.position=held.node.position.lerp(at-Vector3(0,.075,0),1.-exp(-dt*14.))
			held.node.rotation.x=lerpf(held.node.rotation.x,-.75,1.-exp(-dt*5.)) # shows its tummy
			held.node.rotation.y=lerp_angle(held.node.rotation.y,0.,1.-exp(-dt*6.))
		ring_.position=at
		if not still:ring_.rotation.z=sin(clock*2.)*.08

# --- sleepy cat stack ------------------------------------------------------
class Stack extends "res://play/arcade.gd":
	const TALL := .056
	var pile:Array=[] # {x,node}
	var cat:={}
	var crane:Node3D
	var lives:=3
	var high:=0.
	var sway:=0.
	var wide:=.10
	func open()->void:
		turns=1
		goal=90.+level*5
		wide=(.115-.030*lv())
		crane=put("tool_sleepcloud",Vector3(0,.42,0),.20,0,true)
		put("tool_napcushion",Vector3(0,0,0),.26,0,true)
	func fresh()->void:
		for e in pile:e.node.queue_free()
		pile.clear()
		lives=3
		high=0.
		_next()
	func base()->float:return .052+pile.size()*TALL
	func _next()->void:
		cat={"x":0.,"y":0.,"v":0.,"fall":false,"node":put("tool_napcat_%d"%((pile.size()+shot)%4),Vector3.ZERO,.150-.03*lv())}
		note_="%d cats   %s"%[pile.size(),"Naps left %d"%lives]
	func down(_p:Vector3)->void:drop()
	func drop()->void:
		if cat.is_empty() or cat.fall:return
		cat.fall=true
		cat.v=0.
		ring_out("select",1.3)
	func go(dt:float)->void:
		high=lerpf(high,maxf(0.,base()-.16),1.-exp(-dt*3.))
		look(Vector3(0,.52+high,1.02),Vector3(0,.22+high,0))
		sway=0. if still else sin(clock*1.5)*.0011*pile.size()
		var swing:=sin(clock*1.55*pace())*(.13+.07*lv())
		crane.position=Vector3(swing,.40+high,0)
		breathe(crane,2,.05)
		for i in pile.size():
			var e:Dictionary=pile[i]
			e.node.position=Vector3(e.x+sway*i,.052+i*TALL,0)
			squash(e.node,e.flat+(0. if still else sin(clock*1.9+i)*.035))
			e.flat=lerpf(e.flat,0.,1.-exp(-dt*9.))
		if cat.is_empty() or not ready_:return
		if not cat.fall:
			cat.x=swing
			cat.node.position=crane.position-Vector3(0,.085,0)
			cat.node.rotation.z=cos(clock*1.55*pace())*-.15
			return
		cat.v+=dt*3.2
		cat.node.position.y-=cat.v*dt
		cat.node.rotation.z=lerpf(cat.node.rotation.z,0.,1.-exp(-dt*10.))
		var under:float=pile.back().x+sway*(pile.size()-1) if not pile.is_empty() else 0.
		var off_:float=cat.x-under
		if cat.node.position.y<=base():
			if absf(off_)<wide*.62*sqrt(ease_()):
				loose.erase(cat.node)
				var x:float=lerpf(cat.x,under,.15)
				pile.append({"x":x,"node":cat.node,"flat":.30})
				var close:=absf(off_)<wide*.16
				gain(15 if close else 10,cat.node.position+Vector3(0,.08,0),"Purrfect!" if close else "")
				note([0,2,4,7,9,12,14,16,19,21,24][mini(10,pile.size()-1)])
				puff("heart" if close else "star",cat.node.position,5)
				if not still:
					for k in range(maxi(0,pile.size()-4),pile.size()-1):pile[k].flat=.12
				if pile.size()>=24:return used(1.)
				return _next()
			# It rolls off, lands on its feet and trots away.
			var n:Node3D=cat.node
			var way:=signf(off_) if off_!=0. else 1.
			hop(n,Vector3(way*.42,.02,.10),.10,.7)
			miss(n.position+Vector3(0,.1,0),"Mrrp!")
			lives-=1
			if lives<=0:
				cat={}
				note_="%d cats asleep"%pile.size()
				return used(1.1)
			_next()
