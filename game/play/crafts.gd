extends "res://play/hands.gd"
## The craft table: twenty things to make by hand, and the pot for secret
## dishes. Each craft is a short plan of moves: drag, trace, hold, rub, tap,
## pull or set. A little glowing finger shows the next move when she waits.
const Craft := preload("res://play/craft_data.gd")

var kind:="pottery_0" # craft and design, or "mix"
var cols:=[Color(Craft.PARTS[0]),Color(Craft.PARTS[1]),Color(Craft.PARTS[2])]
var foods:=["strawberry","milk"] # for the pot
var secret:="" # what comes out of it, or nothing
var id:=""
var n:=0
var plan:Array=[]
var at_step:=-1
var s:Dictionary={}
var i:=0
var amount:=0.
var held:Node3D
var product:Node3D
var _home:=Vector3.ZERO
var _item:=-1
var _on:=false # this finger has hold of something
var _idle:=0.
var _lifts:=0
var _keep:=[]
var _finger:Node3D
var _end:=-1.

static func make(kind_:String,colours:Array)->Control:
	var b:Control=load("res://play/crafts.gd").new()
	b.kind=kind_
	b.id=kind_.get_slice("_",0)
	b.n=int(kind_.get_slice("_",1))
	for k in mini(3,colours.size()):b.cols[k]=Color(colours[k])
	return b

func start()->void:
	hint_y=275.
	cloth({"wear":"#d98ba6","home":"#7fb39c","paper":"#d9a860"}.get(Craft.CRAFTS[id][1] if Craft.CRAFTS.has(id) else "","#a08fcf"))
	_keep=stage.get_children()
	_finger=token("heart",Color("#ff8fb0"),Vector3(0,.05,0),.055,true,true)
	_finger.hide()
	_keep.append(_finger)
	call("do_"+id)
	next()

func next()->void:
	at_step+=1
	i=0
	amount=0.
	_on=false
	_lifts=0
	if at_step>=plan.size():
		reveal()
		return
	s=plan[at_step]
	hint=s.hint
	if s.has("first"):s.first.call()
	for m in stage.find_children("*","MeshInstance3D",true,false):m.layers=1

func many()->int:
	match s["do"]:
		"drag":return s["items"].size()
		"trace":return s.path.size()
		"tap":return s.spots.size()
		"pull":return s.lines.size()
		"set":return s.goals.size()
	return s.get("spots",[0]).size() # hold and rub
func meter()->float:
	if at_step<0 or plan.is_empty():return 0.
	if at_step>=plan.size():return 1.
	return (at_step+(i+clampf(amount,0.,1.)*float(s["do"] in ["hold","rub","pull"]))/maxf(1.,many()))/plan.size()

## One move of a step is done.
func did(good:float,at:Vector3)->void:
	if many()>3 and i+1<many() and good>.5: # a word for every tap would hide the work
		marks.append(good)
		ring_out("place",.9+i*.05)
		play.burst(stage.global_position+at,"sparkle",4)
	else:mark(good,at)
	i+=1
	amount=0.
	_on=false
	if i>=many():next()

func say(what:String,at:Vector3)->void:pop(what,screen(stage.global_position+at),MUTED)
func flat2(a:Vector3,b:Vector3)->float:return Vector2(a.x-b.x,a.z-b.z).length()

# --- fingers -------------------------------------------------------------------
func touch(p:Vector3)->void:
	_idle=0.
	if at_step>=plan.size() or _end>=0.:return
	match s["do"]:
		"drag":
			_item=-1
			var best:=.16
			for k in s["items"].size():
				var it:Array=s["items"][k]
				if it.size()>3 and it[3] or flat2(it[0].position,p)>best:continue
				best=flat2(it[0].position,p)
				_item=k
			if _item>=0:
				held=s["items"][_item][0]
				_home=held.position
				_on=true
				ring_out("select",1.2)
		"trace":
			_on=true
			slide(p,Vector3.ZERO)
		"hold":_on=flat2(p,s.spots[i])<.24
		"rub":_on=true
		"tap":
			if s.has("when"):
				var good:float=s.when.call()
				if good<=0.:say("Wait for it",Vector3(0,.2,.2))
				else:
					s.on.call(i)
					did(good,Vector3(0,.1,.2))
				return
			if flat2(p,s.spots[i])<s.get("r",.13):
				var at:Vector3=s.spots[i]
				var good:=clampf(1.12-flat2(p,at)*3.5,.55,1.)
				s.on.call(i)
				did(good,at)
			elif s.has("strict"):say("The glowing one",p)
		"pull":_on=flat2(p,s.lines[i][0])<.20
		"set":_on=true

func slide(p:Vector3,by:Vector3)->void:
	_idle=0.
	if not _on or at_step>=plan.size():return
	match s["do"]:
		"drag":held.position=Vector3(p.x,.07,p.z)
		"trace":
			var steps:=maxi(1,int(by.length()/.03))
			for k in steps:
				var q:=p-by*(1.-(k+1.)/steps)
				if s.has("tool"):s.tool.position=Vector3(q.x,s.get("high",.02),q.z)
				while i<s.path.size() and flat2(q,s.path[i])<s.get("r",.055):
					s.on.call(i)
					i+=1
					if i%4==0:ring_out("select",.9+i*.03)
			if i>=s.path.size():
				var at:Vector3=s.path[-1]
				mark(clampf(1.-_lifts*.12,.5,1.),at)
				next()
		"rub":
			amount+=by.length()/s.need
			s.on.call(i,minf(amount,1.))
			if s.has("tool"):s.tool.position=Vector3(p.x,s.get("high",.05),p.z)
			if amount>=1.:did(1.,p)
		"pull":
			var line:Array=s.lines[i]
			var d:Vector3=line[1]-line[0]
			amount=clampf((p-line[0]).dot(d)/d.length_squared(),0.,1.)
			s.on.call(i,amount)
		"set":
			amount=clampf(amount+by.x*s.get("speed",2.4),0.,1.)
			s.on.call(i,amount)

func let_go(p:Vector3)->void:
	if at_step>=plan.size() or not _on:return
	_on=false
	match s["do"]:
		"drag":
			var it:Array=s["items"][_item]
			var to:Vector3=s.spots[i] if s.has("spots") else it[1]
			if flat2(p,to)<s.get("r",.13) and (not s.has("want") or it[2]==s.want[i]):
				if it.size()<4:it.resize(4)
				it[3]=true
				held.position=to
				s.on.call(_item)
				did(clampf(1.15-flat2(p,to)*3.,.6,1.),to)
			else:
				if s.has("want") and flat2(p,to)<s.get("r",.13):say("A different one",to)
				hop(held,_home,.10,.0001 if still else .3)
			held=null
		"trace":_lifts+=1
		"hold":
			if amount>.72:did(clampf(1.12-absf(amount-1.)*2.2,.3,1.),s.spots[i])
			elif amount>.05:say("A little more",s.spots[i])
		"pull":
			if amount>.8:
				amount=1.
				s.on.call(i,1.)
				did(1.,s.lines[i][1])
			else:
				amount=0.
				s.on.call(i,0.)
		"set":
			var off:=absf(amount-s.goals[i])
			if off<s.get("slack",.2):
				amount=s.goals[i]
				s.on.call(i,amount)
				did(clampf(1.1-off*2.6,.55,1.),s.get("at",Vector3(0,.1,0)))
			else:say("Almost",s.get("at",Vector3(0,.1,0)))

## The next move: points for a finger, and how long it stays down.
func guide()->Dictionary:
	if at_step<0 or at_step>=plan.size():return {}
	match s["do"]:
		"drag":
			for k in s["items"].size():
				var it:Array=s["items"][k]
				if it.size()>3 and it[3] or s.has("want") and it[2]!=s.want[i]:continue
				return {"path":[it[0].position,s.spots[i] if s.has("spots") else it[1]]}
		"trace":return {"path":s.path.slice(i)}
		"hold":return {"path":[s.spots[i]],"hold":s.time*(1.-amount)}
		"rub":
			var at:Vector3=s.get("spots",[Vector3.ZERO])[i]
			return {"path":range(9).map(func(k):return at+Vector3(-.16 if k%2 else .16,0,.02*(k%3)))}
		"tap":return {"path":[Vector3(0,0,.2)],"wait":s.when.call()<.9} if s.has("when") else {"path":[s.spots[i]]}
		"pull":return {"path":s.lines[i]}
		"set":return {"path":[Vector3(0,0,.1),Vector3((s.goals[i]-amount)/s.get("speed",2.4),0,.1)]}
	return {}

func work(dt:float)->void:
	_idle+=dt
	if s.get("do","")=="hold" and _on and _end<0. and at_step<plan.size():
		amount+=dt/s.time
		s.on.call(i,minf(amount,1.3))
		if amount>=1.3:did(.4,s.spots[i])
	if s.has("tick") and at_step<plan.size():s.tick.call(dt)
	if _finger and _end<0.:
		var g:=guide()
		_finger.visible=_idle>1.6 and not _down and not g.is_empty()
		if _finger.visible:
			var t:=fmod(_idle-1.6,1.6)/1.6
			var path:Array=g.path
			var f:=minf(t*1.25,1.)*(path.size()-1)
			_finger.position=Vector3(path[int(f)]).lerp(path[mini(int(f)+1,path.size()-1)],f-int(f))+Vector3(0,.09+.03*absf(sin(_idle*5.)),0)
	if _end>=0.:
		_end-=dt
		if product and not still:
			var age:=1.9-_end
			product.rotation.y=age*2.6*exp(-age*.55)
			product.position.y=.02+absf(sin(age*7.))*.07*exp(-age*1.6)
		if _end<0.:finish_up()

func reveal()->void:
	for c in stage.get_children():
		if c not in _keep:c.hide()
	_finger.hide()
	hint="Look what you made!" if id!="mix" else ("A secret dish!" if secret!="" else "Tasty, but no secret yet")
	if id!="mix":product=thing(.40,Vector3(0,.02,0))
	elif secret!="":product=put("dish_"+secret,Vector3(0,.02,0),.36)
	else:
		for k in 2:put(food(foods[k]),Vector3(-.13+.26*k,.02,0),.2)
	_end=1.9
	ring_out("ready",1.)
	if play:
		play.main.room.perch(play.hero().global_position,0.,"boing" if not still else "work")
		var from:=cam.global_transform
		look(Vector3(0,1.12,1.95),Vector3(0,.47,-.30))
		var to:=cam.global_transform
		if not still:
			cam.global_transform=from
			cam.create_tween().tween_property(cam,"global_transform",to,.7).set_trans(Tween.TRANS_SINE)
		for k in 3:play.burst(stage.global_position+Vector3(-.25+.25*k,.25,0),["star","heart","flower"][k],12)

# --- pieces --------------------------------------------------------------------
func thing(size:float,at:Vector3)->Node3D:
	var p:=put("toy_"+Craft.toy(id,n),at,size)
	Craft.dress(p,cols)
	return p
static func food(f:String)->String:return "fish_honey_koi" if f=="fish" else ("dish_" if Works.Things.DISHES.has(f) else ("fish_" if Works.Things.FISH.has(f) else "crop_"))+f
func ball(c:Color,at:Vector3,s_:Vector3,glow:=false)->MeshInstance3D:return shape3(ball_mesh(),c,at,s_,glow)
func box3(c:Color,at:Vector3,size:Vector3)->MeshInstance3D:return shape3(BoxMesh.new(),c,at,size)
func hoop3(c:Color,at:Vector3,r:float,thick:float,glow:=false)->MeshInstance3D:
	var t:=TorusMesh.new()
	t.outer_radius=r
	t.inner_radius=r-thick
	return shape3(t,c,at,Vector3.ONE,glow)
func thread(a:Vector3,b:Vector3,r:float,c:Color)->void:
	var t:=shape3(disc_mesh(),c,(a+b)*.5,Vector3(r*2,a.distance_to(b)+r,r*2))
	if a.distance_to(b)>.001:t.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
func charm(name_:String,at:Vector3,size:float,lie:=true)->Node3D:
	var h:=holder(at)
	var c:=put("tool_charm_"+name_,at,size)
	stage.remove_child(c)
	h.add_child(c)
	c.position=Vector3.ZERO
	if lie:c.rotation_degrees.x=-62.
	return h
func flower3(c:Color,mid:Color,at:Vector3,size:float)->void:
	for k in 5:ball(c,at+Vector3(sin(TAU*k/5.)*size*.32,.004,cos(TAU*k/5.)*size*.32),Vector3(size*.42,.010,size*.42))
	ball(mid,at+Vector3(0,.007,0),Vector3(size*.30,.014,size*.30))
func jig(what:Node3D)->void: # a happy little squash
	if still or what==null:return
	var full:=what.scale
	var t:=what.create_tween()
	t.tween_property(what,"scale",full*Vector3(1.12,.86,1.12),.07)
	t.tween_property(what,"scale",full*Vector3(.94,1.08,.94),.09)
	t.tween_property(what,"scale",full,.10)
static func shape_path(which:String,r:float,m:int)->Array:
	return range(m+1).map(func(k):
		var a=TAU*k/m
		var q:=Vector2(sin(a),cos(a))
		match which:
			"heart":q=Vector2(pow(sin(a),3.),(13.*cos(a)-5.*cos(2.*a)-2.*cos(3.*a)-cos(4.*a))/16.)*1.05
			"star":q*=.72+.30*cos(a*5.)
			"flower":q*=.78+.20*cos(a*6.)
			"cloud":q=Vector2(q.x*1.1,q.y*.72)*(.88+.10*absf(sin(a*3.)))
			"house":q=Vector2(clampf(q.x*1.4,-.85,.85),q.y if q.y>0. else maxf(q.y*1.4,-.8))
			"fish":q=Vector2(sin(a)*1.1,sin(a*2.)*.42+cos(a)*.22)
		return Vector3(q.x*r,.012,-q.y*r))

# --- sew and wear ----------------------------------------------------------------
func do_plush()->void:
	var p:=thing(.36,Vector3(0,0,-.10))
	var full:=p.scale
	var grow:=func(k:float):p.scale=full*Vector3(.80+.20*k,.42+.58*k,.35+.65*k)
	grow.call(0.)
	var puffs:=range(6).map(func(k):
		var h:=holder(Vector3((-.36 if k%2 else .36)+.03*(k/2-1),.03,.02+.11*(k/2)))
		for j in 5:bit(h,ball_mesh(),Color("#fffdf8"),Vector3(sin(j*1.26)*.028,.010*(j%2),cos(j*1.26)*.028),Vector3.ONE*.062)
		return [h,Vector3(0,0,-.02),0])
	var hearts:=range(5).map(func(k):return Vector3(-.16+.08*k,0,.20))
	plan=[{"do":"drag","items":puffs,"r":.2,"hint":"Push the fluff into the plushie","on":func(k):
			puffs[k][0].hide()
			grow.call((i+1)/6.)
			jig(p)},
		{"do":"tap","spots":hearts,"r":.09,"strict":true,"hint":"Tap the pins to sew the seam","first":func():
			for h in hearts:ball(cols[2],h+Vector3(0,.012,0),Vector3.ONE*.026,true),
			"on":func(k):
				if k>0:thread(hearts[k-1]+Vector3(0,.012,0),hearts[k]+Vector3(0,.012,0),.004,cols[0])
				for q in [-1.,1.]:thread(hearts[k]+Vector3(-.014,.016,-.014*q),hearts[k]+Vector3(.014,.016,.014*q),.003,cols[2])
				jig(p)},
		{"do":"rub","need":1.1,"spots":[Vector3(0,0,-.06)],"hint":"Cuddle it into shape","on":func(_k,a):p.rotation.z=sin(a*24.)*.13}]

func do_embroid()->void:
	put("tool_crafthoop",Vector3(0,0,.02),.60)
	var needle:=put("tool_craftneedle",Vector3(.3,.03,.2),.15)
	needle.rotation_degrees=Vector3(-40,0,-24)
	var one:=shape_path(["flower","heart","star","fish","house"][n],.185,24).map(func(q):return q+Vector3(0,.004,.02))
	var two:=shape_path("heart" if n!=1 else "flower",.075,12).map(func(q):return q+Vector3(0,.006,.02))
	for q in one:ball(Color("#d9b9c6"),q,Vector3(.010,.004,.010))
	var sew:=func(path:Array,c:Color)->Callable:return func(k):
		if k>0:thread(path[k-1],path[k],.0062,c)
	var knots:=range(5).map(func(k):return Vector3(sin(TAU*k/5.)*.125,.012,.02+cos(TAU*k/5.)*.125))
	plan=[{"do":"trace","path":one,"tool":needle,"high":.03,"hint":"Follow the dots with the needle","on":sew.call(one,cols[0])},
		{"do":"trace","path":two,"r":.05,"tool":needle,"high":.03,"hint":"Now the little one in the middle","first":func():
			for q in two:ball(cols[2],q,Vector3(.010,.004,.010),true),"on":sew.call(two,cols[2])},
		{"do":"tap","spots":knots,"r":.09,"hint":"Tap to tie little knots","first":func():
			for q in knots:ball(Color("#d9b9c6"),q,Vector3(.016,.004,.016)),"on":func(k):flower3(cols[2 if k%2 else 0],Color("#ffd45e"),knots[k],.05)}]

func do_knit()->void:
	var needles:=[put("tool_craftknit",Vector3(-.17,.05,.10),.34),put("tool_craftknit",Vector3(.17,.05,.10),.34)]
	for k in 2:needles[k].rotation_degrees=Vector3(-64,0,(-1. if k else 1.)*34.)
	var wool:=put("tool_craftyarn",Vector3(.40,0,-.14),.17)
	Craft.dress(wool,cols)
	var rows:=holder(Vector3(0,.012,-.02))
	var glow:=[ball(Color("#ffd45e",.55),Vector3(-.17,.03,.16),Vector3(.13,.02,.13),true),ball(Color("#ffd45e",.55),Vector3(.17,.03,.16),Vector3(.13,.02,.13),true)]
	plan=[{"do":"tap","spots":range(14).map(func(k):return Vector3(.17 if k%2 else -.17,0,.16)),"strict":true,"hint":"Tap the needle that glows, left and right","tick":func(_dt):
			for k in 2:glow[k].visible=i%2==k,
			"on":func(k):
				for old in rows.get_children():old.position.z-=.026
				for q in 9:
					var c:Color=[cols[0],cols[1],cols[0],cols[2]][(k/2)%4] if n%2==0 else cols[(k+q)%3]
					var v:=bit(rows,ball_mesh(),c,Vector3(-.112+.028*q,0,.05),Vector3(.030,.022,.036))
					v.rotation.y=.5*(-1. if q%2 else 1.)
				needles[k%2].rotation_degrees.x=-46.
				var t:Tween=needles[k%2].create_tween()
				t.tween_property(needles[k%2],"rotation_degrees:x",-64.,.18)
				wool.rotate_y(.7)}]

func do_bracelet()->void:
	var spots:=range(9).map(func(k):return Vector3(-.32+.08*k,.024,-.16+.0011*(k-4)*(k-4)*4.))
	for k in 8:thread(spots[k],spots[k+1],.004,Color("#c9a86a"))
	var want:=range(9).map(func(k):return [[0,1,2],[1,0,1],[0,2,0],[2,1,0],[1,2,1]][n][mini(k,8-k)%3])
	for k in 9:ball(Color(cols[want[k]],.40),spots[k],Vector3.ONE*.060)
	var pool:=want.duplicate()
	pool.sort()
	var items:=range(9).map(func(k):
		var h:=holder(Vector3(-.32+.08*k,.035,.17+.05*(k%2)))
		bit(h,ball_mesh(),cols[pool[k]],Vector3.ZERO,Vector3.ONE*.072)
		bit(h,ball_mesh(),Color.WHITE,Vector3(-.014,.024,.014),Vector3.ONE*.014,true)
		return [h,Vector3.ZERO,pool[k]])
	for k in 3:ball(Color("#fff6ea"),Vector3(-.24+.24*k,.004,.20),Vector3(.26,.012,.20))
	plan=[{"do":"drag","items":items,"spots":spots,"want":want,"r":.10,"hint":"String the beads to match the pattern","on":func(k):jig(items[k][0])},
		{"do":"pull","lines":[[Vector3(-.34,0,-.10),Vector3(-.03,0,.14)],[Vector3(.34,0,-.10),Vector3(.03,0,.14)]],"hint":"Pull both ends together and tie","on":func(k,a):
			for j in 9:
				var u:=clampf((i+a)/2.,0.,1.) if k==i else 1.
				var t:=TAU*(j-4)/9.
				items[want_item(items,want,j)][0].position=Vector3(spots[j]).lerp(Vector3(sin(t)*.13,.03,-.02-cos(t)*.13),u)}]
	_strung.clear()
var _strung:={}
func want_item(items:Array,want:Array,slot:int)->int: # which bead hangs in this slot
	if _strung.is_empty():
		var used:=[]
		for j in want.size():
			for k in items.size():
				if k in used or items[k][2]!=want[j]:continue
				used.append(k)
				_strung[j]=k
				break
	return _strung[slot]

func do_ring()->void:
	var gem:=holder(Vector3(0,.07,.12))
	var stone:=bit(gem,ball_mesh(),cols[0].darkened(.35),Vector3.ZERO,Vector3(.17,.13,.17))
	stone.mesh=SphereMesh.new()
	stone.mesh.radius=.5
	stone.mesh.height=1.
	stone.mesh.radial_segments=8
	stone.mesh.rings=3
	var rag:=ball(cols[1],Vector3(.3,.05,.2),Vector3(.12,.03,.10))
	var band:=hoop3(Color("#edc062"),Vector3(0,.10,-.20),.11,.018)
	band.rotation.x=PI*.5
	ball(Color("#fff6ea"),Vector3(0,.0,-.20),Vector3(.30,.05,.16))
	var spark:=range(3).map(func(k):return Vector3(-.10+.10*k,0,-.10))
	plan=[{"do":"rub","need":2.4,"tool":rag,"high":.13,"spots":[Vector3(0,0,.12)],"hint":"Rub the stone until it shines","on":func(_k,a):
			stone.material_override.albedo_color=cols[0].darkened(.35*(1.-a))
			stone.material_override.roughness=.55-.5*a
			stone.material_override.metallic_specular=.5+.5*a
			gem.rotation.y=a*4.},
		{"do":"drag","items":[[gem,Vector3(0,0,-.20)]],"r":.18,"hint":"Set the stone on the ring","first":func():rag.hide(),"on":func(_k):
			gem.position=Vector3(0,.225,-.19)
			jig(gem)},
		{"do":"tap","spots":spark,"hint":"Tap to add tiny sparkles","first":func():
			for q in spark:ball(cols[2],q+Vector3(0,.012,0),Vector3(.03,.01,.03),true),"on":func(k):
				star3(cols[2],Vector3(-.075+.075*k,.20+.05*float(k==1),-.17))}]
func star3(c:Color,at:Vector3)->void:
	var t:=token("star",c,at,.05,false)
	jig(t)

func do_bow()->void:
	var loops:=[]
	for q in [-1.,1.]:
		var h:=holder(Vector3(0,.03,-.04))
		bit(h,ball_mesh(),cols[0],Vector3(q*.5,0,0),Vector3(1.,.16,.62))
		bit(h,ball_mesh(),cols[1],Vector3(q*.52,.03,0),Vector3(.62,.14,.34))
		h.scale=Vector3(.06,.30,.24)
		loops.append(h)
	var tails:=[]
	for q in [-1.,1.]:
		var h:=holder(Vector3(0,.012,-.02))
		bit(h,BoxMesh.new(),cols[0],Vector3(0,0,.5),Vector3(.30,.04,1.))
		bit(h,BoxMesh.new(),cols[2],Vector3(0,.03,.5),Vector3(.06,.03,1.))
		h.scale=Vector3(.22,.22,.05)
		h.rotation.y=q*.42
		tails.append(h)
	var knot:=holder(Vector3(.36,.04,.20))
	bit(knot,ball_mesh(),cols[2],Vector3.ZERO,Vector3(.10,.07,.10))
	bit(knot,ball_mesh(),Color("#edc062"),Vector3(0,.035,0),Vector3.ONE*.04)
	plan=[{"do":"pull","lines":[[Vector3(-.05,0,-.04),Vector3(-.32,0,-.08)],[Vector3(.05,0,-.04),Vector3(.32,0,-.08)],[Vector3(-.04,0,.06),Vector3(-.14,0,.30)],[Vector3(.04,0,.06),Vector3(.14,0,.30)]],"hint":"Pull the loops, then the tails","on":func(k,a):
			if k<2:loops[k].scale=Vector3(.06+.25*a,.30,.24+.08*a)
			else:tails[k-2].scale.z=.05+.27*a},
		{"do":"drag","items":[[knot,Vector3(0,0,-.03)]],"r":.14,"hint":"Pop the knot in the middle","on":func(_k):jig(knot)},
		{"do":"tap","spots":[Vector3(-.20,0,-.05),Vector3(.20,0,-.05),Vector3(-.10,0,.20),Vector3(.10,0,.20)],"hint":"Tap to pin on some pearls","on":func(k):
			for j in 3:ball(Color("#fffdf8"),s.spots[k]+Vector3(.022*(j-1),.085 if k<2 else .03,.010*(j%2)),Vector3.ONE*.022)}]

func do_crown()->void:
	var wreath:=holder(Vector3(0,.03,-.02))
	var vine:=TorusMesh.new()
	vine.outer_radius=.25
	vine.inner_radius=.225
	bit(wreath,vine,Color("#8a6a4c"),Vector3.ZERO,Vector3.ONE)
	for k in 24:
		var l:=bit(wreath,ball_mesh(),Color("#7db874"),Vector3(sin(TAU*k/24.)*.238,.008,cos(TAU*k/24.)*.238),Vector3(.030,.008,.062))
		l.rotation.y=TAU*k/24.+(.7 if k%2 else -.7)
	var gaps:=range(8).map(func(k):return bit(wreath,ball_mesh(),Color("#ffd45e",.6),Vector3(sin(TAU*k/8.)*.238,.02,cos(TAU*k/8.)*.238),Vector3(.07,.02,.07),true))
	var arrow:=token("heart",Color("#ff6f98"),Vector3(0,.03,.33),.06)
	plan=[{"do":"tap","spots":range(8).map(func(_k):return Vector3(0,0,.22)),"hint":"Tap when a glowing gap reaches the heart","tick":func(dt):
			wreath.rotation.y+=dt*(.85 if not still else .5)
			arrow.position.y=.03+.02*absf(sin(clock*4.)),
			"when":func()->float:return maxf(0.,1.-absf(wrapf(wreath.rotation.y+TAU*i/8.,-PI,PI))/.42),
			"on":func(k):
				gaps[k].hide()
				var c:=charm([["daisy","blossom"],["rose","daisy"],["blossom","leaf"],["strawberry","leaf"],["cloud","star"]][n][k%2],Vector3.ZERO,.10)
				stage.remove_child(c)
				wreath.add_child(c)
				c.position=gaps[k].position+Vector3(0,.02,0)
				c.rotation.y=TAU*k/8.
				jig(c)}]

func do_print()->void:
	box3(cols[1],Vector3(0,.008,-.02),Vector3(.62,.016,.46))
	for k in 12:for q in [-1.,1.]:box3(cols[0],Vector3(-.2875+.0523*k,.010,-.02+q*.237),Vector3(.026,.010,.016))
	var stamp:=put("tool_craftstamp",Vector3(.40,0,.16),.15)
	var spots:=range(9).map(func(k):return Vector3(-.19+.19*(k%3)+(.05 if (k/3)%2 else -.02),.018,-.16+.145*(k/3)))
	for q in spots:for j in 2:
		var x:=box3(Color("#d9b9c6"),q+Vector3(0,.0,0),Vector3(.034,.003,.006))
		x.rotation.y=PI*.25*(1. if j else -1.)
	plan=[{"do":"tap","spots":spots,"r":.10,"hint":"Stamp right on the crosses","on":func(k):
			hop(stamp,spots[k]+Vector3(0,.09,0),.10,.12)
			if (k+n)%3==0:flower3(cols[0],Color("#ffd45e"),spots[k],.10)
			elif (k+n)%3==1:flower3(cols[2],cols[1].lightened(.4),spots[k],.075)
			else:token("heart",cols[0],spots[k]+Vector3(0,.012,0),.08)},
		{"do":"rub","need":1.6,"spots":[Vector3(0,0,0)],"tool":ball(Color("#fffdf8"),Vector3(.36,.05,-.2),Vector3(.13,.05,.08)),"high":.05,"hint":"Smooth the cloth flat","on":func(_k,_a):pass}]

# --- for the home --------------------------------------------------------------------
func do_pottery()->void:
	put("tool_craftwheel",Vector3(0,0,-.05),.44)
	var spin:=holder(Vector3(0,.09,-.05))
	var goals:Array=[[.5,.9,.62,.25,.5],[.6,.72,.74,.72,.72],[.3,.5,.8,1.,1.],[.45,.8,.9,.5,.65],[.5,.75,.95,.9,.7]][n]
	var clay:=range(5).map(func(k):return bit(spin,ball_mesh(),cols[2 if n==3 else (1 if n==2 else 0)],Vector3(0,.028+.048*k,0),Vector3(.10,.078,.10)))
	var aims:=range(5).map(func(k):
		var h:=hoop3(Color("#ffd45e",.75),Vector3(0,.118+.048*k,-.05),.04+.12*goals[k]+.012,.007,true)
		h.hide()
		return h)
	for k in 6:bit(spin,ball_mesh(),cols[1],Vector3(sin(k*1.05)*.05,.22,cos(k*1.05)*.05),Vector3.ONE*.010)
	plan=[{"do":"set","goals":goals,"speed":2.2,"at":Vector3(0,.25,0),"hint":"Slide right or left until the clay meets the ring","tick":func(dt):
			spin.rotation.y+=dt*(7. if not still else 1.)
			for k in 5:aims[k].visible=k==i,
			"on":func(k,a):
				var r=.08+.24*a
				clay[k].scale=Vector3(r,.078,r)},
		{"do":"trace","path":range(14).map(func(k):return Vector3(-.22+.034*k,0,.18+.03*sin(k*1.2))),"r":.06,"hint":"Paint a wavy stripe","first":func():
			for k in 14:ball(cols[1],Vector3(-.22+.034*k,.008,.18+.03*sin(k*1.2)),Vector3(.014,.006,.014)),
			"tick":func(dt):spin.rotation.y+=dt*(3. if not still else 0.),
			"on":func(k):
				ball(cols[2],s.path[k]+Vector3(0,.012,0),Vector3(.045,.012,.045))
				var a=TAU*k/14.
				var r=.05+.12*goals[2]
				bit(spin,ball_mesh(),cols[1 if n!=2 else 0],Vector3(sin(a)*r,.124+.010*sin(k*2.),cos(a)*r),Vector3(.030,.016,.016))}]

func do_candle()->void:
	var pot:=put("tool_craftpot",Vector3(0,0,-.06),.36)
	var wax:=shape3(disc_mesh(),cols[0],Vector3(0,.128,-.06),Vector3(.27,.004,.27))
	var c:=holder(Vector3(0,.42,-.06))
	bit(c,disc_mesh(),Color("#5b4450"),Vector3(0,.10,0),Vector3(.007,.20,.007))
	var body:=bit(c,disc_mesh(),cols[1],Vector3(0,-.05,0),Vector3(.03,.16,.03))
	var coats:=[]
	var fire:=bit(c,ball_mesh(),Color("#ffb347"),Vector3(0,.14,0),Vector3(.028,.055,.028),true)
	fire.hide()
	var from:=Vector3(0,0,-.12)
	plan=[{"do":"pull","lines":range(5).map(func(_k):return [from,Vector3(0,0,.24)]),"hint":"Dip the candle down, then let go","on":func(k,a):
			c.position.y=.42-.25*a
			wax.material_override.albedo_color=cols[[0,1,2][k%3]]
			if a>=1.:
				body.scale+=Vector3(.017,.0,.017)
				coats.append(bit(c,disc_mesh(),cols[k%3],Vector3(0,-.12+.034*k,0),Vector3.ONE*.02))
				for w in coats:w.scale=Vector3(body.scale.x+.014,.022,body.scale.z+.014)
				if k<4:hop(c,Vector3(0,.42,-.06),.04,.35)},
		{"do":"hold","time":1.1,"spots":[Vector3(0,0,-.04)],"hint":"Hold to light it, let go when it glows","first":func():
			pot.hide()
			wax.hide()
			c.position=Vector3(0,.16,-.06),
			"on":func(_k,a):
				fire.show()
				fire.scale=Vector3(.028,.055,.028)*clampf(a,.05,1.25)}]

func do_soap()->void:
	put("tool_craftmold",Vector3(0,0,-.02),.52)
	var h:=[cols[0],cols[1],cols[2]]
	box3(h[0],Vector3(0,.030,-.02),Vector3(.44,.040,.29))
	var path:=range(22).map(func(k):return Vector3(-.19+.018*k,.052,-.02+.10*sin(k*1.05)))
	var stick:=box3(Color("#c98f5c"),Vector3(.32,.10,.2),Vector3(.014,.13,.014))
	stick.rotation.z=-.4
	var cuts:=[[Vector3(-.075,0,-.17),Vector3(-.075,0,.16)],[Vector3(.075,0,-.17),Vector3(.075,0,.16)]]
	plan=[{"do":"trace","path":path,"r":.06,"tool":stick,"high":.11,"hint":"Swirl the second color through","first":func():
			for q in path:ball(Color(1,1,1,.8),q,Vector3(.012,.005,.012)),
			"on":func(k):
				ball(h[1],path[k],Vector3(.062,.014,.050))
				if k%2:ball(h[2],path[k]+Vector3(.012,.005,.016),Vector3(.026,.010,.022))},
		{"do":"tap","spots":range(5).map(func(k):return Vector3(-.16+.08*k,0,.03*(-1. if k%2 else 1.))),"hint":"Tap to drop in some petals","on":func(k):charm(["heart","cloud","rose","star","star"][n],s.spots[k]+Vector3(0,.064,0),.06)},
		{"do":"pull","lines":cuts,"hint":"Slice it into bars, top to bottom","on":func(k,a):
			var at:Vector3=cuts[k][0].lerp(cuts[k][1],a)
			stick.position=at+Vector3(0,.12,0)
			if a>=1.:box3(Color("#fffdf8"),Vector3(at.x,.046,-.02),Vector3(.010,.044,.30))}]

func do_perfume()->void:
	var flasks:=range(3).map(func(k):
		var f:=put("tool_craftflask",Vector3(-.30+.30*k,0,.20),.15)
		Craft.dress(f,[cols[k],cols[k],cols[k]])
		return f)
	var layers:=range(3).map(func(k):return shape3(disc_mesh(),cols[k],Vector3(0,.012+.07*k,-.14),Vector3(.15,.001,.15)))
	shape3(disc_mesh(),Color(.92,.97,1.,.28),Vector3(0,.12,-.14),Vector3(.17,.24,.17))
	hoop3(Color("#edc062"),Vector3(0,.24,-.14),.09,.012)
	for k in 3:hoop3(Color("#ffd45e",.9),Vector3(0,.012+.07*(k+1),-.14),.092,.006,true)
	var spots:=[Vector3(-.30,0,.20),Vector3(0,0,.20),Vector3(.30,0,.20)]
	var drop:=shape3(disc_mesh(),cols[0],Vector3(0,.33,-.14),Vector3(.014,.16,.014))
	drop.hide()
	plan=[{"do":"hold","time":1.5,"spots":spots,"hint":"Hold a flask, let go at the golden line","tick":func(dt):
			for k in 3:
				var up_:=k==i and _on
				flasks[k].position=flasks[k].position.lerp(Vector3(-.11,.33,-.14) if up_ else spots[k],1.-exp(-dt*12.))
				flasks[k].rotation.z=lerpf(flasks[k].rotation.z,-1.75 if up_ else 0.,1.-exp(-dt*12.))
			drop.visible=_on,
			"on":func(k,a):
				drop.material_override.albedo_color=cols[k]
				layers[k].scale.y=.001+.07*a
				layers[k].position.y=.012+.07*k+.035*a},
		{"do":"rub","need":1.7,"spots":[Vector3(0,0,-.05)],"hint":"Shake it gently, side to side","on":func(_k,a):
			for l in layers:
				l.material_override.albedo_color=l.material_override.albedo_color.lerp(cols[0],.05)
				l.position.x=sin(a*30.)*.02}]

func do_bouquet()->void:
	var wrap_:=put("tool_craftwrap",Vector3(0,0,.03),.46)
	Craft.dress(wrap_,cols)
	var names:Array=[["rose","rose","leaf"],["daisy","blossom","leaf"],["blossom","leaf","butterfly"],["rose","leaf","daisy"],["moon","daisy","star"]][n]
	var items:=range(7).map(func(k):
		var h:=charm(names[k%3],Vector3((-.38 if k%2 else .38)+.02*(k%3),.03,-.24+.075*k),.13)
		bit(h,disc_mesh(),Color("#7db874"),Vector3(0,-.012,.07),Vector3(.010,.15,.010)).rotation.x=PI*.5
		return [h,Vector3(sin(k*2.4)*.022*(k+1.),.05+.012*(6-k),-.02+cos(k*2.4)*.018*(k+1.)),0])
	var tie:=range(17).map(func(k):return Vector3(sin(TAU*k/16.)*.20,.02,.02+cos(TAU*k/16.)*.17))
	plan=[{"do":"drag","items":items,"r":.17,"hint":"Tuck the flowers into the paper","on":func(k):
			items[k][0].position=items[k][1]
			jig(items[k][0])},
		{"do":"trace","path":tie,"r":.075,"hint":"Draw a circle to tie the ribbon","first":func():
			for q in tie:ball(cols[2],q,Vector3(.014,.006,.014),true),"on":func(k):
				if k>0:thread(tie[k-1]+Vector3(0,.02,0),tie[k]+Vector3(0,.02,0),.010,cols[2])}]

func do_lantern()->void:
	var folds:=range(7).map(func(k):return ball(cols[0] if k%2==0 else cols[1],Vector3(0,.02+.008*k,-.06),Vector3(.20+.10*sin(PI*(k+.5)/7.),.03,.20+.10*sin(PI*(k+.5)/7.)),true))
	for f in folds:f.material_override.emission_energy_multiplier=0.
	var top:=shape3(disc_mesh(),Color("#edc062"),Vector3(0,.08,-.06),Vector3(.12,.018,.12))
	var line:=[Vector3(0,0,.14),Vector3(0,0,-.24)]
	plan=[{"do":"pull","lines":[line,line,line],"hint":"Pull up to unfold the paper","on":func(k,a):
			var o=(k+a)/3.
			for j in 7:
				folds[j].position.y=.02+(.008+.036*o)*j
				folds[j].scale.y=.03+.040*o
			top.position.y=.03+(.008+.036*o)*7.},
		{"do":"tap","spots":[Vector3(-.09,0,.05),Vector3(.09,0,.05),Vector3(0,0,.12)],"hint":"Tap to stick on decorations","on":func(k):
			var c:=charm([["star","bunny"],["star","leaf"],["heart","star"],["daisy","leaf"],["heart","daisy"]][n][int(k==2)],Vector3([-.09,.09,0.][k],[.20,.20,.12][k],.085),.075,false)
			jig(c)},
		{"do":"hold","time":1.2,"spots":[Vector3(0,0,-.02)],"hint":"Hold to light it, let go when it glows","on":func(_k,a):
			for f in folds:f.material_override.emission_energy_multiplier=a*.9}]

func do_globe()->void:
	shape3(disc_mesh(),cols[0],Vector3(0,.03,-.06),Vector3(.27,.06,.27))
	hoop3(Color("#edc062"),Vector3(0,.06,-.06),.137,.012)
	var g:=holder(Vector3(0,.19,-.06))
	var water:=bit(g,ball_mesh(),Color("#9fd4f2",.42),Vector3(0,-.11,0),Vector3(.23,.01,.23))
	var glass:=bit(g,ball_mesh(),Color(.92,.97,1.,.20),Vector3.ZERO,Vector3(.27,.27,.27))
	glass.sorting_offset=1.
	var names:Array=[["house","star","heart"],["bunny","toadstool","daisy"],["star","rose","heart"],["strawberry","heart","star"],["whale","star","cloud"]][n]
	names=names.map(func(x):return "moon" if x=="house" else x)
	var items:=range(3).map(func(k):return [charm(names[k],Vector3([-.36,.36,.30][k],.05,[.02,.02,.24][k]),.10,false),Vector3(0,0,-.03),0])
	var flakes:=range(18).map(func(k):return bit(g,ball_mesh(),Color("#fffdf8") if k%3 else cols[2],Vector3(sin(k*2.4)*.07,-.085,cos(k*2.4)*.07),Vector3.ONE*.010,true))
	plan=[{"do":"hold","time":1.4,"spots":[Vector3(0,0,0)],"hint":"Hold to fill it with water, almost to the top","on":func(_k,a):
			var u:=minf(a,1.1)
			water.scale=Vector3(.23,.24*u,.23)
			water.position.y=-.12+.11*u},
		{"do":"drag","items":items,"r":.19,"hint":"Drop your little world inside","on":func(k):
			items[k][0].position=Vector3([-.045,.045,0.][k],.13,[-.07,-.07,-.01][k])
			items[k][0].scale=Vector3.ONE*.85},
		{"do":"rub","need":2.4,"spots":[Vector3(0,0,-.02)],"hint":"Shake, shake, shake!","on":func(_k,a):
			g.rotation.z=sin(a*44.)*.16
			for k in 18:
				var t=a*9.+k*2.4
				flakes[k].position=Vector3(sin(t)*.085,-.07+.15*absf(sin(t*.6+k)),cos(t)*.085)}]

func do_terrarium()->void:
	shape3(disc_mesh(),Color(.92,.97,1.,.22),Vector3(0,.13,-.08),Vector3(.32,.26,.32)).sorting_offset=1.
	hoop3(Color("#fffdf8"),Vector3(0,.26,-.08),.165,.012)
	var tones:=[Color("#d8b894"),cols[0],Color("#7a5140")]
	var beds:=range(3).map(func(k):
		var b:=shape3(disc_mesh(),tones[k],Vector3(0,.01+.032*k,-.08),Vector3(.305,.001,.305))
		b.hide()
		return b)
	var bag:=holder(Vector3(0,.36,-.08))
	var sack:=bit(bag,ball_mesh(),tones[0],Vector3.ZERO,Vector3(.11,.13,.09))
	var grains:=range(6).map(func(k):return bit(bag,ball_mesh(),tones[0],Vector3(sin(k*2.)*.03,-.08-.02*k,cos(k*2.)*.03),Vector3.ONE*.014))
	var names:Array=[["snail","leaf","daisy"],["blossom","leaf","star"],["toadstool","butterfly","daisy"],["toadstool","toadstool","leaf"],["leaf","blossom","duck"]][n]
	plan=[{"do":"rub","need":1.0,"tool":bag,"high":.36,"spots":[Vector3(0,0,-.06),Vector3(0,0,-.06),Vector3(0,0,-.06)],"hint":"Sprinkle stones, sand and soil in","on":func(k,a):
			sack.material_override.albedo_color=tones[k]
			for g in grains:
				g.material_override.albedo_color=tones[k]
				g.position.y=-.08-fmod(a*1.4+g.get_index()*.03,.20)
			beds[k].show()
			beds[k].scale.y=.002+.032*a
			beds[k].position.y=.01+.032*k+.016*a},
		{"do":"tap","spots":[Vector3(-.09,0,-.02),Vector3(.09,0,-.02),Vector3(0,0,.05)],"hint":"Tap the soil to plant","first":func():
			bag.hide()
			for q in s.spots:ball(Color("#ffd45e",.7),Vector3(q.x*.8,.112,q.z*.6-.07),Vector3(.05,.01,.05),true),"on":func(k):
				jig(charm(names[k],Vector3(s.spots[k].x*.8,.155,s.spots[k].z*.6-.07),.10,false))},
		{"do":"hold","time":1.1,"spots":[Vector3(0,0,0)],"hint":"Hold to water it, just enough","on":func(_k,a):
			beds[2].material_override.albedo_color=tones[2].lerp(Color("#4f3327"),minf(a,1.))}]

# --- paper and wood ------------------------------------------------------------------------
func do_card()->void:
	box3(cols[1],Vector3(0,.006,-.03),Vector3(.44,.012,.36))
	for k in 16:for q in [-1.,1.]:ball(cols[2],Vector3(-.205+.0273*k,.012,-.03+q*.165),Vector3(.016,.008,.016))
	var names:Array=[["strawberry","star","heart","cloud","daisy"],["heart","heart","star","rose","butterfly"],["rose","bunny","butterfly","daisy","leaf"],["cloud","star","cloud","heart","moon"],["cat","heart","star","daisy","cloud"]][n]
	var spots:=[Vector3(0,.02,-.05),Vector3(-.14,.02,-.12),Vector3(.14,.02,-.12),Vector3(-.13,.02,.06),Vector3(.13,.02,.06)]
	for k in 5:
		var dark:=charm(names[k],spots[k],.17 if k==0 else .11)
		for m:MeshInstance3D in dark.find_children("*","MeshInstance3D",true,false):m.material_override=_shade()
	var items:=range(5).map(func(k):return [charm(names[(k*2+1)%5],Vector3([-.38,.38,-.38,.38,0.][k],.03,[-.16,-.16,.12,.12,.27][k]),.17 if (k*2+1)%5==0 else .11),spots[(k*2+1)%5],0])
	var dots:=range(12).map(func(k):return Vector3(-.19+.0345*k,.018,.115))
	plan=[{"do":"drag","items":items,"r":.10,"hint":"Glue every piece on its shadow","on":func(k):
			items[k][0].position=items[k][1]+Vector3(0,.012,0)
			jig(items[k][0])},
		{"do":"trace","path":dots,"r":.06,"hint":"Draw a glitter line under it","first":func():
			for q in dots:ball(Color("#d9b9c6"),q,Vector3(.010,.004,.010)),"on":func(k):
				for j in 3:ball([cols[0],Color("#ffd45e"),cols[2]][j],dots[k]+Vector3(.010*(j-1),.006,.012*sin(k*2.+j)),Vector3.ONE*.013,true)}]
func _shade()->StandardMaterial3D:
	var m:=StandardMaterial3D.new()
	m.albedo_color=Color(.45,.30,.38,.28)
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

func do_sticker()->void:
	box3(cols[0],Vector3(0,.004,-.02),Vector3(.52,.008,.46))
	var path:=shape_path(["heart","star","cloud","fish","flower"][n],.19,28).map(func(q):return q+Vector3(0,0,-.02))
	var inner:=charm(["strawberry","star","cat","whale","moon"][n],Vector3(0,.03,-.02),.20)
	for q in path:ball(Color("#fffdf8"),q,Vector3(.030,.004,.030))
	var cut:=put("tool_craftscissors",Vector3(.34,.03,.18),.16)
	cut.rotation_degrees=Vector3(-80,20,0)
	plan=[{"do":"trace","path":path,"r":.05,"tool":cut,"high":.04,"hint":"Cut along the white line","on":func(k):
			if k>0:thread(path[k-1],path[k],.0055,cols[2])},
		{"do":"pull","lines":[[Vector3(.10,0,.10),Vector3(-.10,0,-.24)]],"hint":"Peel it off, slowly","first":func():cut.hide(),"on":func(_k,a):
			inner.position=Vector3(0,.03+.16*a,-.02-.03*a)
			inner.rotation=Vector3(a*.5,0,sin(a*PI)*.2)},
		{"do":"rub","need":1.2,"spots":[Vector3(0,0,-.02)],"hint":"Rub it to make it shine","on":func(_k,a):inner.rotation.y=sin(a*20.)*.2}]

var _paper:=Vector2(.80,.66)
var _flap:Node3D
func _sheet(k:int)->void: # half stays, half turns over the fold
	for q in loose:if is_instance_valid(q) and q.has_meta("paper"):q.hide()
	var side:=k%2==0
	var half:=Vector3(_paper.x*.5,.006+.004*k,_paper.y) if side else Vector3(_paper.x,.006+.004*k,_paper.y*.5)
	var off:=Vector3(half.x*.5,0,0) if side else Vector3(0,0,half.z*.5)
	var rest:=holder(Vector3(0,.008,-.03))
	rest.set_meta("paper",true)
	bit(rest,BoxMesh.new(),cols[k%2],-off,half)
	_flap=holder(Vector3(0,.010,-.03))
	_flap.set_meta("paper",true)
	bit(_flap,BoxMesh.new(),cols[k%2],off,half)
	bit(_flap,BoxMesh.new(),cols[1-k%2],off+Vector3(0,-half.y*.6,0),half*Vector3(.98,.4,.98))
	if k<4:for j in 9:bit(rest,ball_mesh(),cols[2],(Vector3(0,.008,(j-4)*_paper.y*.11) if side else Vector3((j-4)*_paper.x*.11,.008,0)),Vector3(.010,.004,.010))
	for q in loose:if q.has_meta("paper"):_near_layer(q)
func do_paper()->void:
	var lines:=[[Vector3(.34,0,-.03),Vector3(-.28,0,-.03)],[Vector3(0,0,.24),Vector3(0,0,-.26)],[Vector3(.17,0,-.03),Vector3(-.17,0,-.03)],[Vector3(0,0,.12),Vector3(0,0,-.18)]]
	plan=[{"do":"pull","lines":lines,"hint":"Fold it over, edge to edge","first":func():_sheet(0),"on":func(k,a):
			if k%2==0:_flap.rotation.z=a*PI*.985
			else:_flap.rotation.x=-a*PI*.985
			if a>=1.:
				if k%2==0:_paper.x*=.5
				else:_paper.y*=.5
				if k<3:_sheet(k+1)},
		{"do":"rub","need":1.3,"spots":[Vector3(0,0,-.03)],"hint":"Press the folds flat","on":func(_k,_a):pass},
		{"do":"tap","spots":[Vector3(-.10,0,-.03),Vector3(.10,0,-.03)],"hint":"Tap twice to puff it open","on":func(k):
			for j in 6:ball(cols[j%3],s.spots[k]+Vector3(sin(j*1.05)*.04,.05,cos(j*1.05)*.04),Vector3.ONE*.014,true)}]

func do_wood()->void:
	var wood:=Color("#d9a56e")
	var block:=box3(wood,Vector3(-.06,.045,-.06),Vector3(.30,.09,.18))
	var end:=box3(wood.lightened(.1),Vector3(.18,.045,-.06),Vector3(.16,.09,.18))
	for k in 3:box3(wood.darkened(.15),Vector3(-.06,.091,-.11+.05*k),Vector3(.26,.002,.006))
	var saw:=put("tool_craftsaw",Vector3(.10,.11,-.02),.30)
	saw.rotation.y=PI*.5
	var groove:=box3(Color("#8a5f3c"),Vector3(.10,.09,-.06),Vector3(.010,.002,.185))
	var sand:=box3(cols[1],Vector3(.36,.03,.2),Vector3(.11,.035,.08))
	var dabs:=[Vector3(-.15,0,-.04),Vector3(-.06,0,-.04),Vector3(.03,0,-.04)]
	plan=[{"do":"rub","need":2.6,"spots":[Vector3(.10,0,-.03)],"hint":"Saw back and forth","on":func(_k,a):
			saw.position=Vector3(.10,.13-.06*a,-.04+sin(a*34.)*.09)
			groove.scale.y=.002+.09*a
			groove.position.y=.091-.045*a
			if a>=1.:
				hop(end,Vector3(.36,.045,-.16),.10,.35)
				saw.hide()},
		{"do":"rub","need":1.8,"tool":sand,"high":.115,"spots":[Vector3(-.06,0,-.04)],"hint":"Sand it until it is smooth","on":func(_k,a):
			block.material_override.albedo_color=wood.lerp(Color("#f3d2a4"),a)
			block.material_override.roughness=.55-.3*a},
		{"do":"tap","spots":dabs,"hint":"Tap to paint it","first":func():sand.hide(),"on":func(k):
			box3(cols[k],Vector3(-.16+.10*k,.047,-.06),Vector3(.101,.094,.184))
			for j in 5:ball(cols[(k+1)%3],Vector3(-.16+.10*k,.096,-.13+.035*j),Vector3(.020,.008,.020))}]

# --- secret dishes ---------------------------------------------------------------------------
func do_mix()->void:
	put("tool_craftpress",Vector3(0,0,-.08),.42)
	var soup:=liquid(Vector3(0,.165,-.08),.31,Color("#b8a0ea"))
	var items:=range(2).map(func(k):return [put(food(foods[k]),Vector3(-.36+.72*k,.0,.16),.17),Vector3(0,0,-.04),0])
	var spoon:=put("tool_spoon",Vector3(.10,.20,-.08),.30)
	var bubbles:=range(8).map(func(k):return ball(Color("#fffdf8",.6),Vector3(sin(k*2.4)*.09,.17,-.08+cos(k*2.4)*.08),Vector3.ONE*(.018+.006*(k%3))))
	plan=[{"do":"drag","items":items,"r":.20,"hint":"Drop both in the pot","tick":func(_dt):_boil(bubbles),"on":func(k):
			items[k][0].hide()
			play.burst(stage.global_position+Vector3(0,.2,-.08),"drop",9)},
		{"do":"rub","need":3.2,"spots":[Vector3(0,0,-.05)],"hint":"Stir and stir. What will it be?","tick":func(_dt):_boil(bubbles),"on":func(_k,a):
			spoon.position=Vector3(sin(a*22.)*.07,.20,-.08+cos(a*22.)*.06)
			soup.set_shader_parameter("tint",Color("#b8a0ea").lerp(Color("#ffd45e") if secret!="" else Color("#cfc6d8"),a))}]
func _boil(list:Array)->void:
	for k in list.size():list[k].position.y=.165+.05*fposmod(clock*.8+k*.37,1.)*(0. if still else 1.)
