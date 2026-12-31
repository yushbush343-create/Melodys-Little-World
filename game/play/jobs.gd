extends "res://play/hands.gd"
## A shift on one of the islands: three customers, one after the other, served
## by hand at a table out in the open. Harder with every rank, never unkind.
const Data := preload("res://play/jobs_data.gd")
const ROUNDS := 3
const QUEUE := [Vector3(.92,0,-.72),Vector3(-.92,0,-.86),Vector3(-1.62,0,-1.25)] # neighbors in line, from the table
const HAPPY := ["clap","cheer","heart_hands","hop","twirl","giggle","victory"]
const OOPS := ["think","shy_blush","oops","shake_no"]

static func job(place_:String)->Control:
	var j:Control={"cafe":Cafe,"bakery":Bakery,"flowers":Flowers,"toyshop":Toys,"boutique":Sew,"library":Books,"station":Stack,"post":Post,"beach":Dig,"forest":Bedtime,"lake":Choir,"meadow":Lambs,"snow":Snow,"farm":Farm,"bamboo":Tea,"spring":Bath,"festival":Rockets,"park":Wheel,"aquarium":Feed,"lighthouse":Light}[place_].new()
	j.place=place_
	return j

var place:="cafe"
var rank:=0
var turn:=0
var wait:=0.
var part:=0. # how much of this round is done
var loose:Array=[] # what the next customer does not need
var card:Array=[] # pictures on the order
var said:=["",0.]
var line:Array=[] # neighbors in the queue
var _from:Array=[] # where they stood
var _size:={}

# What each job fills in.
func open()->void:pass
func deal()->void:pass
func go(_dt:float)->void:pass
func down(_p:Vector3)->void:pass
func move(_p:Vector3,_by:Vector3)->void:pass
func up(_p:Vector3)->void:pass

func set_up()->void:
	var up_:=table_height()
	var town:Node3D=play.town
	stage.position=town.global_position+Vector3(.35,up_,1.55)
	var r:=Rect2(Vector2(.35,1.55)-Vector2(1.5,1.6),Vector2(3.,4.2))
	for s in town.spots:
		if r.intersects(Rect2(town._flat(s.home.origin)-Vector2.ONE*.35,Vector2.ONE*.7)):_hide(s.node)
	for t in town.treasure+play.life.bits:
		if r.has_point(t.at):_hide(t.node)
	for b in [play.town.sign_post]:
		if is_instance_valid(b):_hide(b)
	furnish(up_)
	play.main.room.perch(stage.global_position+Vector3(0,-up_,-back()),0.,"work")
	look(Vector3(0,.92,1.24),Vector3(0,.21,-.10))
	_join(true)

## Neighbors who are here, or have only just arrived, get in line.
func _join(now:=false)->void:
	var folk:Array=play.town.folk
	if line.size()>=mini(3,folk.size()):return
	while line.size()<mini(3,folk.size()):
		_from.append(folk[line.size()].node.position)
		line.append(folk[line.size()])
	_queue(now)

## The next one steps up to the table.
func _queue(now:=false)->void:
	for i in line.size():
		var f:Dictionary=line[i]
		if not is_instance_valid(f.node):continue
		var to:Vector3=stage.position-play.town.global_position+QUEUE[posmod(i-turn,line.size())]
		to.y=0.
		f.path=[]
		f.busy=INF
		f["yaw"]=atan2(-to.x+.35,3.2-to.z)*.6
		if now or still:f.node.position=to
		else:
			play.town.act(f,"hop",.6)
			hop(f.node,to,.16,.5)

func start()->void:
	hint_y=275.
	hint=Data.JOBS[place][2]
	open()
	_deal()

func _deal()->void:
	for n in loose:
		if is_instance_valid(n):n.queue_free()
	loose.clear()
	part=0.
	deal()
	for n in loose:_near_layer(n)

func _near_layer(n:Node)->void:
	for m in n.find_children("*","MeshInstance3D",true,false):m.layers=1
	if n is MeshInstance3D:n.layers=1

func served(good:float,at:=Vector3(0,.42,0))->void:
	if wait>0. or over:return
	part=1.
	mark(good,at)
	wait=1.7
	if line.is_empty():return
	var f:Dictionary=line[turn%line.size()]
	play.town.act(f,(HAPPY if good>.5 else OOPS).pick_random())
	said=[Data.JOBS[place][3] if good>.85 else ["Lovely! Thank you","Oh, for me? Thank you!","That is just right"][turn%3] if good>.5 else "It has character. I like character",2.6]
	if good>.5:play.burst(f.node.global_position+Vector3(0,.9*play.tall(),0),"heart",10)

func work(dt:float)->void:
	_join()
	said[1]-=dt
	if wait>0.:
		wait-=dt
		if wait<=0.:
			turn+=1
			if turn>=ROUNDS:
				finish_up()
				for f in line:play.town.act(f,HAPPY.pick_random())
			else:
				_queue()
				_deal()
	if not over:go(dt)

func touch(p:Vector3)->void:
	if wait<=0.:down(p)
func slide(p:Vector3,by:Vector3)->void:
	if wait<=0.:move(p,by)
func let_go(p:Vector3)->void:
	if wait<=0.:up(p)
func meter()->float:return (minf(turn,ROUNDS-1)+clampf(part,0.,1.))/ROUNDS

func paint()->void:
	super()
	if not card.is_empty():
		var wide:=40.*card.size()+16.
		box(Rect2(592-wide,34,wide,52),Color(PAPER,.95),14,PINK,2)
		for i in card.size():pic(picture(card[i][0]),Vector2(592-wide+28+40*i,60),40,0.,Color(1,1,1,.32) if card[i][1] else Color.WHITE)
	if said[1]>0. and not line.is_empty() and is_instance_valid(line[turn%line.size()].node):
		var at:Vector2=screen(line[turn%line.size()].node.global_position+Vector3(0,1.02*play.tall(),0))
		var wide:float=FONT.get_string_size(said[0],HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+26.
		at=Vector2(clampf(at.x,wide*.5+4,596-wide*.5),clampf(at.y-14.,112.,220.))
		box(Rect2(at.x-wide*.5,at.y-14,wide,28),Color(PAPER,.96),14,PINK,2)
		word(said[0],at,14)

func _exit_tree()->void:
	if play and play.is_inside_tree():
		for i in line.size():
			if is_instance_valid(line[i].node):
				line[i].node.position=_from[i]
				line[i].busy=0.
				line[i].until=0.
	super()

# --- small helpers ---------------------------------------------------------
## A baked piece that is `size` across at its longest, standing on the table.
func put(name_:String,at:Vector3,size:float,turn_:=0.,stay:=false)->Node3D:
	var n:=prop(name_,at,1.,Vector3(0,turn_,0))
	if not _size.has(name_):
		var b:=AABB()
		var back_:=n.global_transform.affine_inverse()
		for m:MeshInstance3D in n.find_children("*","MeshInstance3D",true,false):
			var one:AABB=back_*m.global_transform*m.get_aabb()
			b=one if b.size==Vector3.ZERO else b.merge(one)
		_size[name_]=maxf(.001,b.get_longest_axis_size())
	n.scale=Vector3.ONE*size/_size[name_]
	n.set_meta("full",n.scale)
	_near_layer(n)
	if not stay:loose.append(n)
	return n

## A plain shape inside a holder, so it can wobble as one thing.
func bit(on:Node3D,mesh:Mesh,color:Color,at:Vector3,s:Vector3,glow:=false)->MeshInstance3D:
	var n:=shape3(mesh,color,at,s,glow)
	stage.remove_child(n)
	on.add_child(n)
	n.layers=1
	return n

func holder(at:Vector3,stay:=false)->Node3D:
	var n:=Node3D.new()
	stage.add_child(n)
	n.position=at
	if not stay:loose.append(n)
	return n

func token(kind:String,color:Color,at:Vector3,size:float,flat:=true,stay:=false)->Node3D:
	var n:=Props.sprite(kind,color,size)
	stage.add_child(n)
	n.position=at
	if flat:n.rotation.x=-PI*.42
	_near_layer(n)
	if not stay:loose.append(n)
	return n

func cloth(hex:String)->void:
	shape3(disc_mesh(),Color(hex),Vector3(0,.0045,.03),Vector3(.955,.004,.80))

func nearest(list:Array,p:Vector3,reach:float,where:=func(e):return e.node.position)->int:
	var best:=-1
	for i in list.size():
		var q:Vector3=where.call(list[i])
		var d:=Vector2(q.x-p.x,q.z-p.z).length()
		if d<reach:
			reach=d
			best=i
	return best

func puff(kind:String,at:Vector3,n:=8)->void:play.burst(stage.global_position+at,kind,n)
func squash(n:Node3D,by:float)->void:
	var s:Vector3=n.get_meta("full",Vector3.ONE)
	n.scale=Vector3(s.x*(1.+by*.5),s.y*(1.-by),s.z*(1.+by*.5))
func note(half_steps:int)->void:play.main.sound.note(pow(2.,half_steps/12.))
func fair(good:float,all:float)->float:return clampf(good/maxf(1.,all),0.,1.)

# --- cafe: two layers and a topping ----------------------------------------
class Cafe extends "res://play/jobs.gd":
	const DEEP := .135
	var order:Array=[]
	var jugs:Array=[]
	var tops:Array=[]
	var cup:Node3D
	var fills:Array=[]
	var lip:Array=[]
	var held:=-1
	var level:=0.
	var step_:=0
	var got:Array=[]
	var falls:MeshInstance3D
	func open()->void:
		cloth("#f6d9c4")
		falls=shape3(disc_mesh(),Color.WHITE,Vector3.ZERO,Vector3(.016,.1,.016))
		falls.hide()
	func deal()->void:
		order=Data.menu(rank).pick_random()
		step_=0
		level=0.
		got=[]
		jugs=[]
		tops=[]
		fills=[]
		lip=[]
		cup=put("tool_teacup",Vector3(0,0,.12),.27)
		for i in 2:
			var f:=shape3(disc_mesh(),Color(Data.POURS[order[1+i]]),Vector3(0,.03,.12),Vector3(.13,.001,.13))
			f.hide()
			loose.append(f)
			fills.append(f)
		for i in 9:lip.append(token("heart",BERRY,Vector3.ZERO,.018,false))
		var kinds:=[order[1],order[2]]
		var others:Array=Data.POURS.keys().filter(func(k):return k not in kinds)
		mix_up(others)
		kinds.append_array(others.slice(0,1+mini(2,rank/2)))
		mix_up(kinds)
		for i in kinds.size():
			var x:=(i-(kinds.size()-1)*.5)*.19
			var n:=put("tool_jug",Vector3(x,0,-.25),.17)
			var b:=bit(n,ball_mesh(),Color(Data.POURS[kinds[i]]),Vector3(0,_size.tool_jug*.62,0),Vector3(.62,.34,.62)*_size.tool_jug)
			b.name="Drink"
			jugs.append({"node":n,"kind":kinds[i],"home":n.position})
		var t:Array=Data.TOPS.keys()
		mix_up(t)
		for i in t.size():
			var side:=-1. if i<2 else 1.
			var at:=Vector3(side*(.29+.10*(i%2)),.035,.10+.14*(i%2))
			var dish_:=shape3(disc_mesh(),Color("#fff6ee"),at-Vector3(0,.026,0),Vector3(.095,.012,.095))
			loose.append(dish_)
			tops.append({"node":token(t[i] if t[i]!="blossom" else "flower",Color(Data.TOPS[t[i]]),at,.070),"kind":t[i]})
	func down(p:Vector3)->void:
		if step_<2:
			held=nearest(jugs,p,.14)
			if held>=0 and step_==1 and jugs[held].kind==order[1] and order[2]!=order[1]:level=maxf(level,.5)
		else:
			var i:=nearest(tops,p,.10)
			if i<0:return
			got.append(1. if tops[i].kind==order[3] else .15)
			step_=3
			hop(tops[i].node,cup.position+Vector3(0,.175,0),.16,.35,func():
				puff("sparkle",Vector3(0,.22,.12))
				served((got[0]+got[1]+got[2])/3.))
	func up(_p:Vector3)->void:
		if held<0:return
		var right:bool=jugs[held].kind==order[1+step_]
		held=-1
		var goal:=.5*(step_+1)
		if level<goal-.36:return
		got.append((clampf(1.25-absf(level-goal)*5.,.2,1.)) if right else .1)
		ring_out("place" if right else "select",1.1+.2*step_)
		if not right:pop("Not that one!",screen(stage.global_position+Vector3(0,.3,.1)),MUTED)
		step_+=1
		level=.5 if step_==1 else level
		hint="Now the top layer" if step_==1 else "Add the topping on the card"
	func go(dt:float)->void:
		if held>=0:
			level+=dt*(.26+.03*rank)
			if level>.5*(step_+1)+.16:up(Vector3.ZERO)
		if step_==0 and wait<=0. and held<0 and turn>0:hint=Data.JOBS.cafe[2]
		for i in jugs.size():
			var j:Dictionary=jugs[i]
			var on:=i==held
			j.node.position=j.node.position.lerp(cup.position+Vector3(.15,.24,0) if on else j.home,1.-exp(-dt*11.))
			j.node.rotation.z=lerpf(j.node.rotation.z,1.05 if on else 0.,1.-exp(-dt*10.))
			if not on and not still:squash(j.node,sin(clock*2.+i)*.018)
		if held>=0:fills[mini(1,step_)].material_override.albedo_color=Color(Data.POURS[jugs[held].kind])
		for i in 2:
			var low:=.5*i
			var here:=clampf((level if step_==i or i==0 and step_>0 and false else (.5 if step_>i else 0.) if i==0 else (level if step_>=1 else 0.))-low,0.,.62)
			fills[i].visible=here>.01
			fills[i].scale=Vector3(.118+.030*(low+here),maxf(.001,here*DEEP),.118+.030*(low+here))
			fills[i].position.y=.022+low*DEEP+here*DEEP*.5
		for i in 9:
			lip[i].visible=step_<2
			var a:=PI*(i/8.-.5)
			var y:=.022+.5*(minf(step_,1)+1)*DEEP
			lip[i].position=cup.position+Vector3(sin(a)*.112,y,cos(a)*.112)
			lip[i].rotation.y=a
		falls.visible=held>=0 and jugs[held].node.rotation.z>.6
		if falls.visible:
			falls.material_override.albedo_color=Color(Data.POURS[jugs[held].kind])
			var top_:=.25
			var low_:=.022+level*DEEP
			falls.scale.y=top_-low_
			falls.position=cup.position+Vector3(.045,(top_+low_)*.5,0)
		part=step_/3.
	func paint()->void:
		super()
		if order.is_empty():return
		box(Rect2(462,34,130,104),Color(PAPER,.96),14,PINK,2)
		word(order[0],Vector2(527,50),14,BERRY)
		var k:=Color(Data.POURS[order[1]])
		box(Rect2(494,82,42,44),Color("#ffffff"),10,Color(INK,.35),2)
		box(Rect2(498,104,34,19),k,6)
		box(Rect2(498,86,34,19),Color(Data.POURS[order[2]]),6)
		shape(order[3] if order[3]!="blossom" else "flower",Vector2(515,74),20,Color(Data.TOPS[order[3]]).darkened(.06))
		for i in 3:
			if step_>i:shape("heart",Vector2(558,[114,95,74][i]),13,BERRY)

# --- bakery: out of the oven when golden ------------------------------------
class Bakery extends "res://play/jobs.gd":
	var buns:Array=[]
	var sum:=0.
	var out_:=0
	func open()->void:
		cloth("#efc79a")
		put("tool_basket",Vector3(.40,0,.20),.26,0.,true)
		shape3(BoxMesh.new(),Color("#8d7f8f"),Vector3(-.10,.014,.05),Vector3(.62,.016,.46))
		for z in [-.19,.29]:shape3(BoxMesh.new(),Color("#a99bab"),Vector3(-.10,.024,z),Vector3(.62,.030,.014))
	func deal()->void:
		buns=[]
		sum=0.
		out_=0
		var many:=mini(9,5+rank/2+turn)
		for i in many:
			var at:=Vector3(-.31+.21*(i%3),.02,-.09+.145*(i/3)) if many>6 else Vector3(-.31+.21*(i%3),.02,-.05+.20*(i/3))
			var b:={"at":at,"t":-rng.randf()*.35,"pace":rng.randf_range(.11,.19)*(1.+.10*rank),"look":-1,"node":null,"faces":[]}
			b.node=holder(at)
			for k in 3:
				var n:=put("tool_bun_%d"%k,Vector3.ZERO,.135)
				loose.erase(n)
				stage.remove_child(n)
				b.node.add_child(n)
				b.faces.append(n)
			buns.append(b)
	func down(p:Vector3)->void:
		var i:=nearest(buns,p,.11)
		if i<0:return
		var b:Dictionary=buns[i]
		var good:=clampf(1.35-absf(b.t-.72)*5.,.1,1.)
		_take(b,good)
	func _take(b:Dictionary,good:float)->void:
		buns.erase(b)
		sum+=good
		out_+=1
		pop("Golden!" if good>.8 else ("Still dreamy" if b.t<.72 else "Extra crunchy"),screen(b.node.global_position+Vector3(0,.12,0)),BERRY if good>.8 else MUTED)
		note(12+out_*2 if good>.8 else 5)
		puff("steam",b.at+Vector3(0,.1,0),6)
		var all:=out_+buns.size()
		hop(b.node,Vector3(.36+.06*(out_%3)-.03,.075+.028*(out_/3),.17+.05*(out_%2)),.22,.42)
		part=float(out_)/all
		if buns.is_empty():served(sum/all)
	func go(dt:float)->void:
		for b in buns.duplicate():
			b.t+=dt*b.pace
			var look_:=0 if b.t<.60 else (1 if b.t<.88 else 2)
			if look_!=b.look:
				b.look=look_
				for k in 3:b.faces[k].visible=k==look_
				if look_==1:
					puff("sparkle",b.at+Vector3(0,.12,0),5)
					note(19)
			var rise:=.72+.28*smoothstep(0.,.65,b.t)
			b.node.scale=Vector3.ONE*rise*(1.+(0. if still else sin(clock*(9. if b.t>.60 else 3.)+b.at.x*20.)*(.035 if b.t>.60 else .012)))
			if b.t>1.12:_take(b,.15)

# --- flowers: the bunch on the card -----------------------------------------
class Flowers extends "res://play/jobs.gd":
	const KINDS := ["rose","tulip","sunflower","lavender","starflower"]
	var pots:Array=[]
	var want:Array=[]
	var have:=0
	var slips:=0
	var vase:Node3D
	func open()->void:
		cloth("#cfe6c0")
		for i in 5:
			var at:=Vector3((i-2)*.19,0,-.23+.045*absf(i-2))
			put("tool_vase_1",at,.12,0.,true)
			pots.append({"node":put("crop_"+KINDS[i],at+Vector3(0,.055,0),.19,0.,true),"kind":KINDS[i],"t":1.})
	func deal()->void:
		want=[]
		have=0
		slips=0
		vase=put("tool_vase_0",Vector3(0,0,.17),.20)
		for i in mini(7,4+turn+rank/2):want.append([KINDS.pick_random(),false])
		_card()
	func _card()->void:card=want.map(func(w):return ["crop_"+w[0],w[1]])
	func down(p:Vector3)->void:
		var i:=nearest(pots,p,.12)
		if i<0:return
		var k:String=pots[i].kind
		pots[i].t=0.
		var left_:=want.filter(func(w):return w[0]==k and not w[1])
		if left_.is_empty():
			slips+=1
			pop("Not in this bunch",screen(pots[i].node.global_position+Vector3(0,.2,0)),MUTED)
			ring_out("select",.8)
			return
		left_[0][1]=true
		var a:=have*2.4
		var n:=put("crop_"+k,pots[i].node.position,.18)
		var to:=vase.position+Vector3(sin(a)*.045,.105+.012*(have%3),cos(a)*.030)
		n.rotation=Vector3(cos(a)*.30,a,-sin(a)*.38)
		hop(n,to,.18,.38,func():puff("petal",to+Vector3(0,.12,0),6))
		have+=1
		note([0,4,7,12,16,19,24][mini(6,have-1)]+7)
		_card()
		part=float(have)/want.size()
		if have>=want.size():
			for s in [-1.,1.]:token("heart",Color("#f28ba6"),vase.position+Vector3(s*.03,.10,.075),.05,false)
			served(clampf(1.-slips*.22,.2,1.),vase.position+Vector3(0,.36,0))
	func go(dt:float)->void:
		for i in pots.size():
			pots[i].t+=dt
			squash(pots[i].node,(sin(pots[i].t*16.)*.22*exp(-pots[i].t*4.)+sin(clock*1.8+i)*.02)*(.3 if still else 1.))
		if vase and wait>0. and not still:vase.rotation.y+=dt*2.

# --- toy shop: parts and shadows --------------------------------------------
class Toys extends "res://play/jobs.gd":
	# [shape, colour, x, z, wide, deep, height it sits at]
	const TOYS := {
		"bunny":[["round","#ffe3ec",0,.09,.22,.20,.05],["round","#fff1f5",0,-.09,.20,.18,.07],["round","#f7b8cc",-.05,-.25,.065,.17,.05],["round","#f7b8cc",.05,-.25,.065,.17,.05],["heart","#f0566f",0,.09,.10,.10,.11],["round","#ffffff",.13,.15,.08,.08,.04]],
		"bear":[["round","#d9a066",0,.09,.24,.21,.05],["round","#e6b681",0,-.10,.21,.19,.07],["round","#c98f55",-.09,-.19,.09,.09,.04],["round","#c98f55",.09,-.19,.09,.09,.04],["star","#ffd35c",0,.09,.11,.11,.11],["round","#c98f55",-.14,.08,.09,.13,.04],["round","#c98f55",.14,.08,.09,.13,.04]],
		"robot":[["square","#9cc9f0",0,.09,.22,.20,.05],["square","#bfe0fa",0,-.09,.19,.15,.06],["round","#ffd35c",0,-.21,.05,.05,.05],["heart","#f0566f",0,.09,.09,.09,.11],["square","#8e7be0",-.15,.09,.06,.15,.04],["square","#8e7be0",.15,.09,.06,.15,.04],["square","#7fb0d8",0,.22,.15,.05,.04]],
		"duck":[["round","#ffd95c",0,.09,.28,.19,.05],["round","#ffe27a",.07,-.09,.17,.16,.07],["round","#ff9a3d",.18,-.08,.08,.05,.05],["drop","#ffc93c",-.04,.09,.12,.12,.10],["round","#ff9a3d",-.05,.20,.07,.04,.04],["round","#ff9a3d",.05,.20,.07,.04,.04]],
		"rocket":[["round","#fff6ea",0,-.01,.18,.36,.05],["heart","#f0566f",0,-.20,.15,.13,.07],["round","#8fc0f5",0,-.03,.10,.10,.10],["drop","#f0566f",-.12,.13,.10,.13,.04],["drop","#f0566f",.12,.13,.10,.13,.04],["flower","#ffb347",0,.21,.12,.10,.04]]}
	var parts:Array=[]
	var held:=-1
	var fixed_:=0
	var misses:=0
	var all_:Node3D
	func open()->void:
		cloth("#cfe3f7")
		plane=.05
	func _piece(row:Array,color:Color,on:Node3D,thick:float)->Node3D:
		var n:=Node3D.new()
		on.add_child(n)
		if row[0]=="round":bit(n,ball_mesh(),color,Vector3.ZERO,Vector3(row[4],thick,row[5]))
		elif row[0]=="square":bit(n,BoxMesh.new(),color,Vector3.ZERO,Vector3(row[4],thick,row[5]))
		else:
			var s:=Props.sprite(row[0],color,1.)
			s.rotation.x=-PI*.5
			s.scale=Vector3(row[4],row[5],thick*2.6)
			n.add_child(s)
			_near_layer(s)
		return n
	func deal()->void:
		parts=[]
		held=-1
		fixed_=0
		misses=0
		all_=holder(Vector3(0,0,.02))
		var rows:Array=TOYS[TOYS.keys().pick_random()].duplicate()
		var order:=range(rows.size())
		mix_up(order)
		for i in rows.size():
			var r:Array=rows[i]
			var ghost:=_piece(r,Color("#7f9cc4").lerp(Color(r[1]),.18),all_,.004)
			ghost.position=Vector3(r[2],.010+.0015*i,r[3])
			var k:int=order[i]
			var home:=Vector3((-1. if k%2 else 1.)*(.30+.075*(k%3%2)),.03,-.20+.125*(k/2)+.02*(k%2))
			var n:=_piece(r,Color(r[1]),all_,.075)
			n.position=home
			if i==1: # the head looks at you, even before it is on
				for side in [-1.,1.]:
					bit(n,ball_mesh(),Color("#47283c"),Vector3(side*r[4]*.20,.036,r[5]*.06),Vector3(.018,.014,.024))
					bit(n,ball_mesh(),Color("#f79aa8"),Vector3(side*r[4]*.33,.030,r[5]*.22),Vector3(.024,.010,.015))
			parts.append({"node":n,"row":r,"home":home,"done":false,"ghost":ghost})
	func down(p:Vector3)->void:
		held=nearest(parts,p,.12,func(e):return Vector3(9,9,9) if e.done else e.node.position+all_.position)
		if held>=0:ring_out("select",1.1)
	func move(p:Vector3,_by:Vector3)->void:
		if held>=0:parts[held].node.position=Vector3(p.x,.16,p.z)-all_.position
	func up(_p:Vector3)->void:
		if held<0:return
		var e:Dictionary=parts[held]
		held=-1
		var best:={}
		for o in parts:
			# Twins may swap places.
			if o.has("full") or o.row[0]!=e.row[0] or absf(o.row[4]-e.row[4])>.011 or absf(o.row[5]-e.row[5])>.011 or o.row[1]!=e.row[1]:continue
			var d:=Vector2(o.row[2]-e.node.position.x,o.row[3]-e.node.position.z).length()
			if d<.085 and (best.is_empty() or d<best.d):best={"o":o,"d":d}
		if best.is_empty():
			if Vector2(e.node.position.x,e.node.position.z).length()<.24:misses+=1
			hop(e.node,e.home,.06,.22)
			return
		var r:Array=best.o.row
		best.o["full"]=true
		best.o.ghost.hide()
		e.done=true
		fixed_+=1
		part=float(fixed_)/parts.size()
		note(7+2*fixed_)
		hop(e.node,Vector3(r[2],r[6],r[3]),.05,.16)
		puff("sparkle",all_.position+Vector3(r[2],.12,r[3]),5)
		if fixed_>=parts.size():
			served(clampf(1.05-misses*.16,.2,1.))
	func go(dt:float)->void:
		if wait>0. and all_: # alive again: it sits up and wiggles
			all_.rotation.x=lerpf(all_.rotation.x,1.05,1.-exp(-dt*6.))
			all_.position.y=lerpf(all_.position.y,.25,1.-exp(-dt*6.))
			if not still:all_.rotation.z=sin(clock*11.)*.14

# --- boutique: along the dots -----------------------------------------------
class Sew extends "res://play/jobs.gd":
	const LOOKS := [["heart","#f0566f","strawberry"],["star","#ffc93c","crescent"],["flower","#c9a2e8","butterfly"],["cloud","#8fc0f5","rainbow"],["drop","#7fd0b8","lotus"]]
	var dots:Array=[]
	var at_:=0
	var needle:Node3D
	var off:=0.
	var way:=0.
	var look_:Array=[]
	var last_:=Vector3.INF
	func open()->void:
		cloth("#ead9f5")
		shape3(BoxMesh.new(),Color("#fff4f8"),Vector3(0,.012,.04),Vector3(.62,.010,.56))
		for i in 26:shape3(ball_mesh(),Color("#f7b8d0"),Vector3(-.31+.62*(i%13)/12.,.014,.04+(-.28 if i<13 else .28)),Vector3(.034,.012,.034))
		needle=holder(Vector3(0,.1,.1),true)
		bit(needle,disc_mesh(),Color("#dfe6f2"),Vector3(0,.09,0),Vector3(.010,.18,.010))
		bit(needle,ball_mesh(),Color("#f0566f"),Vector3(0,.185,0),Vector3.ONE*.036)
		needle.rotation=Vector3(.35,0,-.45)
	func _shape(kind:String,a:float)->Vector2:
		match kind:
			"heart":return Vector2(pow(sin(a),3.),-(.8125*cos(a)-.3125*cos(2*a)-.125*cos(3*a)-.0625*cos(4*a)))
			"star":return Vector2(sin(a),-cos(a))*(.74+.26*cos(a*5.))
			"flower":return Vector2(sin(a),-cos(a))*(.80+.20*cos(a*5.))
			"drop":return Vector2(sin(a)*sin(a*.5)*.75,-cos(a))
		return Vector2(sin(a),-cos(a)*.72)*(.88+.12*absf(cos(a*3.)))
	func deal()->void:
		look_=LOOKS[(turn+rng.randi()%3)%5]
		dots=[]
		at_=0
		off=0.
		way=0.
		var many:=30+4*rank
		for i in many:
			var q:=_shape(look_[0],TAU*i/many)*.225
			dots.append({"at":Vector3(q.x,.022,q.y+.04),"node":token("s",Color("#b79ad0"),Vector3(q.x,.020,q.y+.04),.016)})
		needle.position=dots[0].at
	func move(p:Vector3,_by:Vector3)->void:
		if dots.is_empty() or at_>=dots.size():return
		needle.position=Vector3(p.x,.022,p.z)
		var near:=INF
		for d in dots:near=minf(near,Vector2(d.at.x-p.x,d.at.z-p.z).length())
		if at_>0:
			way+=1.
			off+=clampf((near-.018)*22.,0.,1.)
		for k in 3: # a quick finger may skip over a dot or two
			if at_+k<dots.size() and Vector2(dots[at_+k].at.x-p.x,dots[at_+k].at.z-p.z).length()<.036:
				for j in k+1:_stitch()
				break
	func _stitch()->void:
		var d:Dictionary=dots[at_]
		d.node.hide()
		var to:Vector3=dots[(at_+1)%dots.size()].at
		var s:=shape3(ball_mesh(),Color(look_[1]),d.at.lerp(to,.5)+Vector3(0,.003,0),Vector3(.018,.014,d.at.distance_to(to)*.86))
		s.rotation.y=atan2(to.x-d.at.x,to.z-d.at.z)
		loose.append(s)
		_near_layer(s)
		at_+=1
		part=float(at_)/dots.size()
		if at_%4==0:note([0,2,4,7,9,12,14,16,19,21,24][mini(10,at_/4)])
		if at_>=dots.size():
			var badge:=put("trail_"+look_[2],Vector3(0,.03,.04),.02)
			badge.rotation.x=-PI*.42
			var full:Vector3=badge.scale*11.
			badge.create_tween().tween_property(badge,"scale",full,.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			puff("sparkle",Vector3(0,.2,.04),16)
			served(clampf(1.15-1.3*off/maxf(1.,way),.25,1.))
	func go(_dt:float)->void:
		if at_<dots.size() and not still:dots[at_].node.scale=Vector3.ONE*(1.7+.5*sin(clock*7.))

# --- library: small to tall -------------------------------------------------
class Books extends "res://play/jobs.gd":
	var row:Array=[]
	var held:={}
	var moves:=0
	var need:=0
	func open()->void:
		cloth("#d8cdf2")
		plane=.10
		shape3(BoxMesh.new(),Color("#b98254"),Vector3(0,.018,-.02),Vector3(.92,.030,.24))
		for s in [-1.,1.]:put("tool_basket" if s>9 else "tool_book_end",Vector3(s*.45,.033,-.02),.17,90.-90.*s,true)
	func deal()->void:
		row=[]
		moves=0
		held={}
		var many:=mini(8,5+turn+rank/3)
		var tall:=range(many)
		while _run(tall)>many-2:mix_up(tall)
		need=many-_run(tall)
		for i in many:row.append({"tall":tall[i],"node":put("tool_book_%d"%((tall[i]*3+turn)%6),Vector3(_x(i,many),.033,-.02),.15+.021*tall[i])})
	## The longest run already in order: those books can stay where they are.
	func _run(list:Array)->int:
		var best:=[]
		for i in list.size():
			var here:=1
			for j in i:
				if list[j]<list[i]:here=maxi(here,best[j]+1)
			best.append(here)
		return best.max()
	func _x(i:int,many:int)->float:return (i-(many-1)*.5)*.098
	func down(p:Vector3)->void:
		var i:=nearest(row,p,.16,func(e):return Vector3(e.node.position.x,0,p.z))
		if i<0:return
		held=row[i]
		held["was"]=i
		ring_out("select",.9+.05*held.tall)
	func move(p:Vector3,_by:Vector3)->void:
		if held.is_empty():return
		held.node.position=Vector3(clampf(p.x,-.44,.44),.14,.06)
		row.erase(held)
		var i:=0
		while i<row.size() and _x(i,row.size()+1)+.049<held.node.position.x:i+=1
		row.insert(i,held)
	func up(_p:Vector3)->void:
		if held.is_empty():return
		if row.find(held)!=held.was:moves+=1
		held={}
		ring_out("place",1.1)
		for i in row.size()-1:
			if row[i].tall>row[i+1].tall:return
		for b in row:puff("sparkle",b.node.position+Vector3(0,.2,0),3)
		served(clampf(1.05-.17*(moves-need),.3,1.),Vector3(0,.45,0))
	func go(dt:float)->void:
		var right:=1
		for i in row.size():
			if i>0 and row[i].tall==row[i-1].tall+1:right+=1
			if row[i]!=held:
				var jump:=0. if wait<=0. or still else absf(sin(clock*7.-i*.6))*.05
				row[i].node.position=row[i].node.position.lerp(Vector3(_x(i,row.size()),.033+jump,-.02),1.-exp(-dt*13.))
		part=float(right)/maxi(1,row.size())

# --- station: a tower of trunks ---------------------------------------------
class Stack extends "res://play/jobs.gd":
	const HIGH := .092
	var pile:Array=[]
	var next_:Node3D
	var falling:=-1.
	var sum:=0.
	var many:=4
	func open()->void:cloth("#cfd9ee")
	func deal()->void:
		pile=[]
		sum=0.
		many=mini(6,3+turn+rank/3)
		put("tool_trolley",Vector3(0,0,.06),.36)
		_hang()
	func _hang()->void:
		falling=-1.
		next_=put("tool_trunk_%d"%(rng.randi()%4),Vector3(-.4,_top()+.26,.06),.20-.012*pile.size())
	func _top()->float:return .065+HIGH*pile.size()
	func down(_p:Vector3)->void:
		if next_ and falling<0.:falling=0.
	func go(dt:float)->void:
		if wait>0. and not still:
			for i in pile.size():pile[i].rotation.y=sin(clock*6.+i)*.10
		if next_==null or wait>0.:return
		var under:float=pile[-1].position.x if not pile.is_empty() else 0.
		if falling<0.:
			next_.position.x=sin(clock*(1.35+.16*rank+.18*turn))*.33
			next_.rotation.z=0. if still else cos(clock*2.7)*.07
			next_.position.y=_top()+.20
			return
		falling+=dt*2.6
		next_.position.y-=falling*dt*1.6
		next_.rotation.z=lerpf(next_.rotation.z,0.,1.-exp(-dt*9.))
		if next_.position.y>_top():return
		var gap:=absf(next_.position.x-under)
		if gap>.115: # it slides off and waddles back to the queue
			var n:=next_
			next_=null
			sum-=.12
			pop("Whoops!",screen(n.global_position),MUTED)
			hop(n,Vector3(signf(n.position.x-under)*.42,.0,.25),.10,.35,func():
				n.queue_free()
				_hang())
			return
		next_.position.y=_top()
		sum+=clampf(1.2-gap*11.,.2,1.)
		pile.append(next_)
		next_.set_meta("full",next_.scale)
		note(3*pile.size())
		puff("crumb",next_.position,5)
		var n:=next_
		n.create_tween().tween_method(func(k:float):squash(n,sin(k*PI*3.)*.18*(1.-k)),0.,1.,.4)
		next_=null
		part=float(pile.size())/many
		if pile.size()>=many:served(clampf(sum/many,.2,1.),Vector3(0,_top()+.12,.06))
		else:_hang()

# --- post: letters on a belt ------------------------------------------------
class Post extends "res://play/jobs.gd":
	const MARKS := [["heart","#f0566f"],["star","#ffc02e"],["flower","#8e7be0"],["cloud","#5fb0e8"]]
	var bags:Array=[]
	var mail:Array=[]
	var held:={}
	var sent:=0
	var right:=0
	var all_:=6
	var next_:=0.
	var stripes:Array=[]
	func open()->void:
		cloth("#f7d6d6")
		shape3(BoxMesh.new(),Color("#6f6478"),Vector3(0,.014,.25),Vector3(.90,.020,.15))
		for i in 9:stripes.append(shape3(BoxMesh.new(),Color("#8b7f95"),Vector3(-.4+.1*i,.0255,.25),Vector3(.012,.003,.14)))
	func deal()->void:
		var many:=3 if rank<3 else 4
		if bags.is_empty():
			for i in many:
				var at:=Vector3((i-(many-1)*.5)*.25,0,-.17)
				var n:=put("tool_mailbag",at,.23,0.,true)
				token(MARKS[i][0],Color(MARKS[i][1]),at+Vector3(0,.085,.098),.062,false,true)
				bags.append({"node":n,"t":1.})
		mail=[]
		held={}
		sent=0
		right=0
		all_=mini(12,5+turn+rank)
		next_=0.
	func down(p:Vector3)->void:
		var i:=nearest(mail,p,.11)
		if i<0:return
		held=mail[i]
		ring_out("select",1.2)
	func move(p:Vector3,_by:Vector3)->void:
		if not held.is_empty():held.node.position=Vector3(p.x,.14,p.z)
	func up(p:Vector3)->void:
		if held.is_empty():return
		var e:=held
		held={}
		var i:=nearest(bags,p,.15)
		if i<0:
			e.node.position=Vector3(clampf(p.x,-.42,.42),.03,.25)
			return
		mail.erase(e)
		bags[i].t=0.
		var good:bool=i==e.kind
		if good:right+=1
		note(12+right*2 if good else 3)
		if not good:pop("Wrong bag",screen(bags[i].node.global_position+Vector3(0,.25,0)),MUTED)
		hop(e.node,bags[i].node.position+Vector3(0,.13,0),.14,.26,func():
			puff("heart" if good else "crumb",bags[i].node.position+Vector3(0,.22,0),5)
			e.node.queue_free())
		_gone()
	func _gone()->void:
		sent+=1
		part=float(sent)/all_
		if sent>=all_:served(fair(right,all_))
	func go(dt:float)->void:
		if wait>0.:return
		var pace:=.085+.012*rank+.01*turn
		for s in stripes:s.position.x=wrapf(s.position.x+pace*dt,-.45,.45)
		next_-=dt
		if next_<=0. and sent+mail.size()<all_:
			next_=1.75-.09*rank
			var k:=rng.randi()%bags.size()
			var n:=put("tool_envelope",Vector3(-.43,.03,.25),.125)
			var s:=Props.sprite(MARKS[k][0],Color(MARKS[k][1]),.36*_size.tool_envelope)
			n.add_child(s)
			s.position=Vector3(0,.12*_size.tool_envelope,.05*_size.tool_envelope)
			s.rotation.x=-PI*.5
			_near_layer(s)
			mail.append({"node":n,"kind":k})
		for e in mail.duplicate():
			if e==held:continue
			e.node.position.x+=pace*dt
			if not still:e.node.rotation.z=sin(clock*9.+e.node.position.x*9.)*.05
			if e.node.position.x>.47:
				mail.erase(e)
				pop("It will try again",screen(e.node.global_position),MUTED)
				hop(e.node,Vector3(.62,-.2,.3),.08,.3,e.node.queue_free)
				_gone()
		for b in bags:
			b.t+=dt
			squash(b.node,sin(b.t*15.)*.20*exp(-b.t*4.))

# --- beach: what the sand hides ---------------------------------------------
class Dig extends "res://play/jobs.gd":
	var sand:Array=[]
	var hid:Array=[]
	var spent:=0.
	func open()->void:
		cloth("#e8cf9a")
		put("spot_beach_castle",Vector3(-.40,0,-.24),.16,25.,true)
	func deal()->void:
		sand=[]
		hid=[]
		spent=0.
		var ids:Array=play.town.Town.finds("beach")
		mix_up(ids)
		for i in 3:
			var at:=Vector3(-.24+.24*i+rng.randf_range(-.05,.05),.012,rng.randf_range(-.10,.22))
			var n:=put("find_"+ids[i],at,.13,rng.randf_range(-30.,30.))
			hid.append({"node":n,"at":at,"out":false,"full":n.scale})
			n.scale*=.4
		for i in 11:
			for j in 7:
				var at:=Vector3((i-5)*.072+rng.randf_range(-.016,.016),.028,.05+(j-3)*.078+rng.randf_range(-.016,.016))
				if Vector2(at.x/.44,(at.z-.04)/.34).length()>1.:continue
				var n:=shape3(ball_mesh(),Color("#f3dca6").lerp(Color("#e3bd77"),rng.randf()),at,Vector3(.125,.085,.125)*rng.randf_range(.9,1.15))
				n.layers=1
				loose.append(n)
				sand.append({"node":n,"left":1.})
	func down(p:Vector3)->void:_rub(p,.12)
	func move(p:Vector3,by:Vector3)->void:_rub(p,by.length()*2.6)
	func _rub(p:Vector3,much:float)->void:
		for s in sand.duplicate():
			var d:Vector3=s.node.position-p
			if Vector2(d.x,d.z).length()>.085:continue
			s.left-=much
			if s.left<=0.:
				sand.erase(s)
				var n:Node3D=s.node
				if rng.randf()<.35:puff("crumb",n.position,3)
				n.create_tween().tween_property(n,"scale",Vector3.ONE*.001,.18)
			else:s.node.scale=s.node.scale.lerp(Vector3(.10,.05,.10),.12)
		for h in hid:
			if h.out or sand.any(func(s):return Vector2(s.node.position.x-h.at.x,s.node.position.z-h.at.z).length()<.062):continue
			h.out=true
			part=hid.filter(func(x):return x.out).size()/3.
			note([7,12,19][int(part*3.)-1])
			puff("star",h.at+Vector3(0,.12,0),12)
			var n:Node3D=h.node
			n.create_tween().tween_property(n,"scale",h.full,.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			hop(n,h.at+Vector3(0,.02,0),.18,.4)
			if part>=1.:served(clampf(1.35-spent/(26.-1.5*rank),.4,1.))
	func go(dt:float)->void:
		if wait<=0.:spent+=dt
		for h in hid:
			if h.out and not still:h.node.rotation.y+=dt*1.6

# --- forest: nine burrows ---------------------------------------------------
class Bedtime extends "res://play/jobs.gd":
	const WHO := ["hedgehog","squirrel","fox","bunny","red_panda","owl","otter","mushroom"]
	var holes:Array=[]
	var next_:=0.
	var came:=0
	var asleep:=0
	var gone:=0
	var all_:=6
	func open()->void:
		cloth("#a9cf8e")
		plane=.06
		for i in 9:
			var at:=Vector3((i%3-1)*.29,.004,-.20+.215*(i/3))
			put("tool_burrow",at,.23,0.,true)
			holes.append({"at":at,"node":null,"t":0.,"state":""})
	func deal()->void:
		for h in holes:h.merge({"node":null,"t":0.,"state":""},true)
		next_=.4
		came=0
		asleep=0
		gone=0
		all_=6+turn+rank
	func down(p:Vector3)->void:
		var i:=nearest(holes,p,.14,func(h):return h.at)
		if i<0 or holes[i].state!="up":return
		var h:Dictionary=holes[i]
		h.state="sleep"
		h.t=0.
		asleep+=1
		note([19,16,14,12,9,7,4,2,0][asleep%9])
		pop("Zzz",screen(stage.global_position+h.at+Vector3(0,.24,0)),Color("#6a5fb0"))
		puff("star",h.at+Vector3(0,.18,0),5)
		_count()
	func _count()->void:
		gone+=1
		part=float(gone)/all_
		if gone>=all_:served(fair(asleep,all_))
	func go(dt:float)->void:
		next_-=dt
		if next_<=0. and came<all_ and wait<=0.:
			var free:=holes.filter(func(h):return h.state=="")
			if not free.is_empty():
				next_=maxf(.75,1.35-.07*rank-.06*turn)
				came+=1
				var h:Dictionary=free.pick_random()
				h.node=put("pet_"+WHO.pick_random(),h.at+Vector3(0,.05,-.005),.17)
				h.state="up"
				h.t=0.
		for h in holes:
			if h.state=="" or not is_instance_valid(h.node):continue
			h.t+=dt
			var stay:=2.5-.14*rank
			var up_:=1.
			if h.state=="up":
				up_=minf(1.,h.t*4.)
				h.node.rotation.y=0. if still else sin(h.t*5.)*.4
				if h.t>stay:
					h.state="away"
					h.t=0.
					_count()
			else:
				up_=1.-smoothstep(.15 if h.state=="away" else .5,.9,h.t)
				h.node.rotation.z=lerpf(h.node.rotation.z,.5 if h.state=="sleep" else 0.,1.-exp(-dt*8.))
				if h.t>1.:
					h.node.hide()
					h.state=""
			var full:Vector3=h.node.get_meta("full")
			h.node.scale=full*maxf(.01,up_*(1.+(0. if still else .16*sin(h.t*18.)*exp(-h.t*5.))))

# --- lake: sing it back -----------------------------------------------------
class Choir extends "res://play/jobs.gd":
	const TUNE := [0,4,7,12,16]
	const TINT := ["#ffb3c7","#ffe08a","#a9dcc3","#a9cdf5","#cdb8f2"]
	var frogs:Array=[]
	var song:Array=[]
	var at_:=0
	var show_:=-1.
	var tries:=0
	func open()->void:
		cloth("#7fcfe0")
		plane=.05
		var many:=4 if rank<2 else 5
		for i in many:
			var a:=(i-(many-1)*.5)*.52
			var at:=Vector3(sin(a)*.36,.004,.16-cos(a)*.30)
			var pad_:=put("tool_lily",at,.24,i*40.,true)
			shape3(disc_mesh(),Color(TINT[i]),at+Vector3(0,.012,0),Vector3(.10,.006,.10))
			frogs.append({"node":put("pet_frog",at+Vector3(0,.014,0),.15,rad_to_deg(-a)*.5,true),"at":at,"t":9.,"pad":pad_})
	func deal()->void:
		song=[]
		for i in 3+turn+rank/2:song.append(rng.randi()%frogs.size())
		tries=0
		_listen()
	func _listen()->void:
		show_=-.7
		at_=0
		hint="Listen..."
	func _sing(i:int)->void:
		frogs[i].t=0.
		note(TUNE[i]+7)
		puff("note",frogs[i].at+Vector3(0,.2,0),2)
	func down(p:Vector3)->void:
		if show_>-9.:return
		var i:=nearest(frogs,p,.13)
		if i<0:return
		_sing(i)
		if i!=song[at_]:
			tries+=1
			pop("Almost! Listen once more",Vector2(300,130),MUTED)
			_listen()
			show_=-1.3
			return
		at_+=1
		part=float(at_)/song.size()
		if at_>=song.size():served(clampf(1.-.28*tries,.25,1.))
	func go(dt:float)->void:
		if show_>-9. and wait<=0.:
			var was:=floori(show_/.62)
			show_+=dt
			var now:=floori(show_/.62)
			if now!=was and now>=0:
				if now<song.size():_sing(song[now])
				else:
					show_=-10.
					hint="Your turn"
		for i in frogs.size():
			var f:Dictionary=frogs[i]
			f.t+=dt
			var puffed:=maxf(0.,1.-f.t*2.4)
			squash(f.node,-.30*puffed*(.4 if still else 1.)+(0. if still else sin(clock*2.2+i)*.02))
			f.node.position.y=.018+.06*sin(PI*minf(1.,f.t*3.))*(0. if still else 1.)

# --- meadow: gently, gently -------------------------------------------------
class Lambs extends "res://play/jobs.gd":
	const PEN := Vector2(.30,-.02)
	var flock:Array=[]
	var hand_:=Vector3.INF
	var spent:=0.
	func open()->void:
		cloth("#b5dc92")
		put("tool_pen",Vector3(PEN.x,0,PEN.y),.34,0.,true)
		for i in 9:put("crop_"+["tulip","lavender","starflower"][i%3],Vector3(-.40+.04*(i%3),0,-.26+.065*i),.075,i*50.,true)
	func deal()->void:
		flock=[]
		spent=0.
		for i in mini(7,3+turn+rank/2):
			flock.append({"node":put("pet_lamb",Vector3(rng.randf_range(-.30,.0),.004,rng.randf_range(-.18,.26)),.125,rng.randf()*360.),"go":Vector2.ZERO,"home":false,"t":rng.randf()*9.})
	func down(p:Vector3)->void:hand_=p
	func move(p:Vector3,_by:Vector3)->void:hand_=p
	func up(_p:Vector3)->void:hand_=Vector3.INF
	func go(dt:float)->void:
		if wait<=0.:spent+=dt
		for l in flock:
			var n:Node3D=l.node
			var at:=Vector2(n.position.x,n.position.z)
			l.t+=dt
			if l.home:
				if not still:n.position.y=.004+absf(sin(l.t*6.))*.02
				continue
			var push:=Vector2(sin(l.t*.9),cos(l.t*.7))*.022 # they nibble about
			if hand_!=Vector3.INF:
				var away:=at-Vector2(hand_.x,hand_.z)
				if away.length()<.22:push+=away.normalized()*(.24-away.length())*1.9
			for o in flock:
				if o!=l and not o.home:
					var gap:=at-Vector2(o.node.position.x,o.node.position.z)
					if gap.length()<.10:push+=gap.normalized()*.10
			l.go=l.go.lerp(push,1.-exp(-dt*6.))
			at+=l.go*dt
			at=Vector2(clampf(at.x,-.40,.40),clampf(at.y,-.27,.33))
			# In through the open side, never through the fence.
			if at.distance_to(PEN)<.115:
				l.home=true
				note(7+2*flock.filter(func(x):return x.home).size())
				puff("heart",n.position+Vector3(0,.15,0),5)
				part=float(flock.filter(func(x):return x.home).size())/flock.size()
				if part>=1.:served(clampf(1.4-spent/(20.+4.*flock.size()),.4,1.))
			elif at.distance_to(PEN)<.175 and at.x>PEN.x-.07:at=PEN+(at-PEN).normalized()*.175
			n.position=Vector3(at.x,.004+absf(sin(l.t*13.))*.018*clampf(l.go.length()*9.,0.,1.)*(0. if still else 1.),at.y)
			if l.go.length()>.012:n.rotation.y=lerp_angle(n.rotation.y,atan2(l.go.x,l.go.y),1.-exp(-dt*8.))

# --- snow: roll, stop, stack ------------------------------------------------
class Snow extends "res://play/jobs.gd":
	const WIDE := [.24,.18,.13]
	var ball:MeshInstance3D
	var ring_:Array=[]
	var size_:=.04
	var goal:=.2
	var step_:=0
	var sum:=0.
	var high:=0.
	func open()->void:cloth("#eef6ff")
	func deal()->void:
		step_=0
		sum=0.
		high=0.
		_next()
	func _next()->void:
		size_=.045
		goal=WIDE[step_]*rng.randf_range(.9,1.1)
		for r in ring_:r.queue_free()
		ring_=[]
		for i in 18:
			var a:=TAU*i/18.
			var d:=shape3(ball_mesh(),Color("#6fb3e8"),Vector3(-.17+sin(a)*goal*.5,.012,.12+cos(a)*goal*.5),Vector3.ONE*.016,true)
			d.layers=1
			ring_.append(d)
		ball=shape3(ball_mesh(),Color("#fbfdff"),Vector3(-.17,.03,.12),Vector3.ONE*size_)
		ball.layers=1
		loose.append(ball)
		hint=["Draw circles to roll. Let go when it fits the ring","Now a middle one","And a little head"][step_]
	func move(_p:Vector3,by:Vector3)->void:
		if ball==null:return
		size_=minf(.32,size_+by.length()*(.052+.004*rank))
		ball.rotate_x(by.z*9.)
		ball.rotate_z(-by.x*9.)
		if rng.randf()<.12:puff("snow",ball.position,2)
	func up(_p:Vector3)->void:
		if ball==null or size_<.08:return
		var good:=clampf(1.25-absf(size_-goal)*16.,.15,1.)
		sum+=good
		pop("Perfect fit" if good>.85 else ("A bit round" if size_>goal else "A bit tiny"),screen(ball.global_position+Vector3(0,.15,0)),BERRY if good>.85 else MUTED)
		var to:=Vector3(.20,high+size_*.45,-.02)
		high+=size_*.80
		note([0,7,12][step_]+7)
		ball.rotation=Vector3.ZERO
		hop(ball,to,.18,.36)
		ball=null
		step_+=1
		part=step_/3.
		if step_<3:
			_next()
			return
		for r in ring_:r.queue_free()
		ring_=[]
		var s:=size_
		for k in [-1.,1.]:
			loose.append(shape3(ball_mesh(),INK,to+Vector3(k*s*.17,s*.10,s*.46),Vector3.ONE*s*.13))
			loose.append(shape3(ball_mesh(),Color("#f7a5b8"),to+Vector3(k*s*.29,-s*.05,s*.41),Vector3(.20,.12,.08)*s))
		put("crop_carrot",to+Vector3(0,s*.02,s*.42),s*.62).rotation.x=PI*.5
		put("tool_snowhat",to+Vector3(0,s*.40,0),s*1.15)
		for i in 14: # a scarf
			var a:=TAU*i/14.
			var c:=shape3(ball_mesh(),Color("#e9586b") if i%2 else Color("#fff3ee"),to+Vector3(sin(a)*s*.43,-s*.40,cos(a)*s*.43),Vector3.ONE*s*.24)
			c.layers=1
			loose.append(c)
		served(sum/3.,to+Vector3(0,.22,0))
	func go(_dt:float)->void:
		if ball:
			ball.scale=Vector3.ONE*size_
			ball.position=Vector3(-.17,size_*.46,.12)
			for d in ring_:d.material_override.albedo_color=Color("#ff7f9e") if absf(size_-goal)<.02 else Color("#6fb3e8")

# --- farm: pull! ------------------------------------------------------------
class Farm extends "res://play/jobs.gd":
	const KINDS := ["carrot","potato","strawberry","pumpkin","tomato","melon","lemon","blueberry"]
	var beds:Array=[]
	var want:Array=[]
	var held:={}
	var tug:=0.
	var slips:=0
	func open()->void:
		cloth("#a87c56")
		for j in 3:
			for i in 9:shape3(ball_mesh(),Color("#8f6544"),Vector3((i-4)*.095,.004,-.17+.19*j),Vector3(.12,.05,.13))
	func deal()->void:
		beds=[]
		want=[]
		held={}
		slips=0
		var kinds:=KINDS.duplicate()
		mix_up(kinds)
		var many:=mini(7,3+turn+rank/2)
		var all:=[]
		for i in many:
			var k:String=kinds[i%3]
			want.append([k,false])
			all.append(k)
		while all.size()<12:all.append(kinds[3+rng.randi()%5])
		mix_up(all)
		for i in 12:
			var at:=Vector3((i%4-1.5)*.205,.012,-.17+.19*(i/4))
			beds.append({"node":put("crop_"+all[i],at,.115,rng.randf_range(-40.,40.)),"kind":all[i],"at":at})
		_card()
	func _card()->void:card=want.map(func(w):return ["crop_"+w[0],w[1]])
	func down(p:Vector3)->void:
		var i:=nearest(beds,p,.11)
		if i<0:return
		held=beds[i]
		tug=0.
	func move(_p:Vector3,by:Vector3)->void:
		if held.is_empty():return
		tug+=by.length()
		if int(tug*40.)%3==0:puff("crumb",held.at,1)
		if tug<.20:return
		var e:=held
		held={}
		var left_:=want.filter(func(w):return w[0]==e.kind and not w[1])
		if left_.is_empty():
			slips+=1
			pop("Not on the card",screen(e.node.global_position+Vector3(0,.15,0)),MUTED)
			hop(e.node,e.at,.10,.3)
			return
		beds.erase(e)
		left_[0][1]=true
		_card()
		var got:=want.filter(func(w):return w[1]).size()
		note(7+3*got)
		pop("Plop!",screen(e.node.global_position+Vector3(0,.2,0)))
		puff("crumb",e.at,10)
		hop(e.node,Vector3(.40-.055*(got%3),.03+.03*(got/3),.34),.30,.45)
		part=float(got)/want.size()
		if got>=want.size():served(clampf(1.-.2*slips,.25,1.))
	func up(_p:Vector3)->void:
		if not held.is_empty():
			hop(held.node,held.at,.02,.15)
			held={}
	func go(_dt:float)->void:
		for b in beds:
			if b==held:
				b.node.position=b.at+Vector3(0,tug*.18,0)
				squash(b.node,-tug*1.4)
				if not still:b.node.rotation.z=sin(clock*40.)*tug*.5
			elif not still:b.node.rotation.z=sin(clock*2.+b.at.x*9.)*.05

# --- bamboo: one long breath ------------------------------------------------
class Tea extends "res://play/jobs.gd":
	const LINE := .78
	const DEEP := .085
	var cups:Array=[]
	var pot:Node3D
	var falls:MeshInstance3D
	var pouring:=false
	var hand_:=Vector3(0,0,.2)
	var spilt:=0.
	func open()->void:
		cloth("#cfe3b4")
		pot=put("tool_kettle",Vector3(0,.26,.2),.22,0.,true)
		falls=shape3(disc_mesh(),Color("#b9d06a"),Vector3.ZERO,Vector3(.014,.1,.014))
		falls.layers=1
	func deal()->void:
		cups=[]
		spilt=0.
		var many:=mini(6,3+turn+rank/3)
		for i in many:
			var a:=(i-(many-1)*.5)*.36
			var at:=Vector3(sin(a)*.42,0,.30-cos(a)*.40+.02*(i%2)*mini(rank,2))
			var f:=shape3(disc_mesh(),Color("#a9c45a"),at,Vector3(.10,.001,.10))
			loose.append(f)
			cups.append({"node":put("tool_teacup",at,.165),"at":at,"fill":0.,"tea":f,"mood":token("heart",Color("#ffffff"),at+Vector3(0,.05,.10),.03,false)})
	func down(p:Vector3)->void:
		pouring=true
		hand_=p
	func move(p:Vector3,_by:Vector3)->void:hand_=p
	func up(_p:Vector3)->void:
		pouring=false
		if cups.all(func(c):return c.fill>.5):_done()
	func _done()->void:
		pouring=false
		var good:=0.
		for c in cups:good+=clampf(1.25-absf(c.fill-LINE)*3.4,.1,1.)
		served(clampf(good/cups.size()-spilt*.12,.15,1.))
	func go(dt:float)->void:
		if wait>0.:pouring=false
		pot.position=pot.position.lerp(Vector3(clampf(hand_.x,-.45,.45)+.12,.235,clampf(hand_.z,-.25,.35)),1.-exp(-dt*12.))
		pot.rotation.z=lerpf(pot.rotation.z,.62 if pouring else 0.,1.-exp(-dt*10.))
		falls.visible=pouring and pot.rotation.z>.35
		var tip:=pot.position+Vector3(-.12,-.02,0)
		if falls.visible:
			falls.position=Vector3(tip.x,tip.y*.5+.01,tip.z)
			falls.scale.y=tip.y-.02
			var i:=nearest(cups,tip,.072)
			if i<0:
				spilt+=dt
				if rng.randf()<.2:puff("drop",Vector3(tip.x,.03,tip.z),2)
			else:cups[i].fill=minf(1.1,cups[i].fill+dt*(.44+.03*rank))
		for c in cups:
			c.tea.visible=c.fill>.02
			c.tea.position=c.at+Vector3(0,.018+c.fill*DEEP*.5*.8,0)
			c.tea.scale=Vector3(.078+.018*c.fill,maxf(.001,c.fill*DEEP*.8),.078+.018*c.fill)
			c.mood.scale=Vector3.ONE*(1.5 if absf(c.fill-LINE)<.12 else .8)
			var m:MeshInstance3D=c.mood if c.mood is MeshInstance3D else c.mood.find_children("*","MeshInstance3D",true,false)[0]
			m.material_override=_heart(absf(c.fill-LINE)<.12,c.fill>LINE+.12)
		part=cups.reduce(func(a,c):return a+minf(1.,c.fill/LINE),0.)/maxi(1,cups.size())
		if wait<=0. and cups.all(func(c):return c.fill>=LINE+.02):_done()
	var _hearts:={}
	func _heart(good:bool,full:bool)->StandardMaterial3D:
		var k:="#f0566f" if good else ("#8fb8d8" if full else "#ffffff")
		if not _hearts.has(k):
			_hearts[k]=StandardMaterial3D.new()
			_hearts[k].albedo_color=Color(k)
		return _hearts[k]

# --- hot spring: just right -------------------------------------------------
class Bath extends "res://play/jobs.gd":
	const GUESTS := ["duckling","otter","penguin","turtle","hamster","slime","red_panda"]
	const LONG := 9.
	var guest:Node3D
	var heat_:=.5
	var rush:=0.
	var hold_:=0.
	var spent:=0.
	var good:=0.
	var water:ShaderMaterial
	var beads:Array=[]
	var goal:=.5
	func open()->void:
		cloth("#bfe0dc")
		put("tool_bathtub",Vector3(0,0,-.02),.46,0.,true)
		water=liquid(Vector3(0,.135,-.02),.33,Color("#8fd6e8"))
		for i in 17:beads.append(shape3(ball_mesh(),Color.WHITE,Vector3((i-8)*.05,.02,.32),Vector3.ONE*.034,true))
		for s in [-1.,1.]:token("drop",Color("#5fa8f0") if s<0 else Color("#ff8a5c"),Vector3(s*.45,.05,.20),.08,false,true)
	func deal()->void:
		guest=put("pet_"+GUESTS.pick_random(),Vector3(0,.075,-.02),.20)
		heat_=.2 if rng.randf()<.5 else .8
		rush=0.
		hold_=0.
		spent=0.
		good=0.
	func down(p:Vector3)->void:hold_=signf(p.x)
	func move(p:Vector3,_by:Vector3)->void:hold_=signf(p.x)
	func up(_p:Vector3)->void:hold_=0.
	func go(dt:float)->void:
		if wait<=0.:
			spent+=dt
			rush=lerpf(rush,hold_*.42+sin(spent*1.3+turn)*(.10+.02*rank),1.-exp(-dt*3.))
			heat_=clampf(heat_+rush*dt,0.,1.)
			goal=.5+sin(spent*.55)*.03*rank
			if absf(heat_-goal)<.14:good+=dt
			part=spent/LONG
			if spent>=LONG:served(clampf(good/(LONG*.72),.15,1.),Vector3(0,.42,-.02))
		var nice:=absf(heat_-goal)<.14
		water.set_shader_parameter("tint",Color("#7fb4f5").lerp(Color("#f79a86"),heat_) if not nice else Color("#8fe0cf"))
		guest.position.y=.075+(0. if still else sin(clock*2.4)*.008)
		guest.rotation=Vector3(0,sin(clock*(1.4 if nice else 14.))*(.35 if nice else .10),0) if not still else Vector3.ZERO
		if rng.randf()<dt*(1.5 if heat_<goal+.14 else 6.):puff("steam",Vector3(rng.randf_range(-.12,.12),.2,-.02),1)
		if nice and rng.randf()<dt*1.2:puff("heart",Vector3(0,.32,-.02),1)
		if heat_<goal-.14 and rng.randf()<dt*3.:puff("snow",Vector3(0,.3,-.02),1)
		for i in beads.size():
			var k:=i/16.
			var me:=absf(k-heat_)<.035
			var c:=Color("#ffd35c") if absf(k-goal)<.14 else Color("#9cc4f5").lerp(Color("#ff9c86"),k)
			beads[i].material_override.albedo_color=c
			beads[i].material_override.emission=c if me else Color.BLACK
			beads[i].scale=Vector3.ONE*(.062 if me else .032)

# --- festival: inside the ring ----------------------------------------------
class Rockets extends "res://play/jobs.gd":
	const FIRE := ["star","heart","petal","sparkle","confetti","note"]
	var rocket:Node3D
	var high:=.55
	var ring_:Array=[]
	var speed_:=.4
	var sum:=0.
	var done_:=0
	var many:=3
	var sparks:Array=[]
	func open()->void:
		cloth("#4b4f8f")
		put("tool_basket",Vector3(0,0,-.05),.20,0.,true)
		for i in 20:
			var d:=shape3(ball_mesh(),Color("#ffe27a"),Vector3.ZERO,Vector3.ONE*.022,true)
			ring_.append(d)
		look(Vector3(0,.80,1.50),Vector3(0,.42,-.10))
	func deal()->void:
		sum=0.
		done_=0
		many=mini(6,3+turn+rank/3)
		_light()
	func _light()->void:
		high=rng.randf_range(.46,.78)
		speed_=rng.randf_range(.30,.42)*(1.+.07*rank)
		rocket=put("tool_rocket",Vector3(rng.randf_range(-.18,.18),.06,-.05),.19)
	func down(_p:Vector3)->void:
		if rocket==null or rocket.position.y<.14:return
		_boom(clampf(1.3-absf(rocket.position.y+.06-high)*7.,.15,1.))
	func _boom(good:float)->void:
		var at:=rocket.position+Vector3(0,.08,0)
		rocket.queue_free()
		rocket=null
		sum+=good
		done_+=1
		part=float(done_)/many
		note([7,12,16,19,24,28][mini(5,done_)])
		pop("Ooooh!" if good>.8 else ("Pretty!" if good>.45 else "A shy one"),screen(stage.global_position+at),Color("#ffe9a8"))
		puff(FIRE.pick_random(),at,24 if good>.8 else 9)
		var tone_:=Color.from_hsv(rng.randf(),.45,1.)
		for i in (22 if good>.5 else 8):
			var s:=shape3(ball_mesh(),tone_.lerp(Color.WHITE,.3*(i%3)),at,Vector3.ONE*.026,true)
			s.layers=1
			loose.append(s)
			var a:=i*2.4
			var up_:=1.-2.*(i+.5)/22.
			sparks.append({"node":s,"go":Vector3(cos(a)*sqrt(1.-up_*up_),up_,sin(a)*sqrt(1.-up_*up_))*(.42 if good>.5 else .2),"t":0.})
		if done_>=many:served(sum/many,at)
		else:get_tree().create_timer(.55).timeout.connect(func():
			if is_inside_tree() and not over and rocket==null and wait<=0.:_light())
	func go(dt:float)->void:
		for s in sparks.duplicate():
			s.t+=dt
			if s.t>1.5 or not is_instance_valid(s.node):
				if is_instance_valid(s.node):s.node.hide()
				sparks.erase(s)
				continue
			s.go*=exp(-dt*1.8)
			s.node.position+=(s.go+Vector3(0,-.10*s.t,0))*dt
			s.node.scale=Vector3.ONE*.030*(1.-smoothstep(.7,1.5,s.t))
		var x:=rocket.position.x if rocket else 0.
		var hit:=rocket!=null and absf(rocket.position.y+.06-high)<.06
		for i in ring_.size():
			var a:=TAU*i/20.
			ring_[i].visible=rocket!=null
			ring_[i].position=Vector3(x+sin(a)*.13,high+cos(a)*.10,-.05)
			ring_[i].scale=Vector3.ONE*(.032 if hit else .020)
		if rocket==null:return
		rocket.position.y+=speed_*dt*(.4+rocket.position.y)
		if not still:rocket.rotation.z=sin(clock*17.)*.05
		if rng.randf()<dt*9.:puff("sparkle",rocket.position,1)
		if rocket.position.y>high+.22:_boom(.15)

# --- fun park: mind the little paws -----------------------------------------
class Wheel extends "res://play/jobs.gd":
	const RIDERS := ["kitten","puppy","bunny","chick","piglet","hamster","candy_bear","lamb"]
	const HUB := Vector3(0,.36,-.10)
	const R := .235
	var cabins:Array=[]
	var spokes:Node3D
	var ang:=0.
	var riders:Array=[]
	var sum:=0.
	var seated:=0
	var many:=4
	func open()->void:
		cloth("#f9cfe0")
		put("tool_wheel_foot",Vector3(0,0,-.13),.42,0.,true)
		spokes=put("tool_wheel_ring",HUB,.52,0.,true)
		for i in 6:cabins.append({"node":put("tool_cabin_%d"%(i%3),Vector3.ZERO,.125,0.,true),"rider":null})
		look(Vector3(0,.74,1.34),Vector3(0,.28,-.10))
	func deal()->void:
		for c in cabins:c.rider=null
		riders=[]
		sum=0.
		seated=0
		many=mini(6,3+turn+rank/3)
		for i in many:riders.append(put("pet_"+RIDERS[(i+turn*3)%8],Vector3(-.16-.10*i,.0,.20),.115,40.))
	func _low(i:int)->float:return absf(wrapf(ang+TAU*i/6.,-PI,PI))
	func down(_p:Vector3)->void:
		if riders.is_empty():return
		var best:=0
		for i in 6:
			if _low(i)<_low(best):best=i
		var c:Dictionary=cabins[best]
		if c.rider!=null or _low(best)>.42:
			sum-=.12
			pop("Taken!" if c.rider!=null else "Not yet",screen(stage.global_position+Vector3(0,.2,.1)),MUTED)
			ring_out("select",.8)
			return
		var good:=clampf(1.25-_low(best)*2.4,.3,1.)
		sum+=good
		seated+=1
		var pet:Node3D=riders.pop_front()
		c.rider=pet
		pet.set_meta("in",0.)
		pet.set_meta("from",pet.position)
		note([0,4,7,12,16,19][mini(5,seated)]+7)
		part=float(seated)/many
		pop("All aboard!" if good>.8 else "Hop in!",screen(stage.global_position+Vector3(0,.2,.1)))
		if riders.is_empty():served(clampf(sum/many,.2,1.),Vector3(0,.6,-.1))
	func go(dt:float)->void:
		ang+=dt*(.62+.06*rank+.05*turn)*(2.4 if wait>0. and not still else 1.)
		spokes.rotation.z=-ang
		for i in 6:
			var a:=ang+TAU*i/6.
			var c:Dictionary=cabins[i]
			c.node.position=HUB+Vector3(-sin(a)*R,-cos(a)*R-.055,.04)
			c.node.rotation.z=0. if still else sin(clock*2.6+i)*.10
			if is_instance_valid(c.rider):
				var k:float=minf(1.,c.rider.get_meta("in")+dt*2.6)
				c.rider.set_meta("in",k)
				var seat_:Vector3=c.node.position+Vector3(0,.022,.012)
				c.rider.position=(c.rider.get_meta("from") as Vector3).lerp(seat_,k)+Vector3(0,sin(PI*k)*.14,0)
				c.rider.rotation.y=lerpf(c.rider.rotation.y,0.,k)
		for i in riders.size():
			riders[i].position=riders[i].position.lerp(Vector3(-.14-.085*i,(0. if still else absf(sin(clock*5.+i))*.022),.20),1.-exp(-dt*6.))

# --- aquarium: the right snack ----------------------------------------------
class Feed extends "res://play/jobs.gd":
	const FISH := ["berry_betta","honey_koi","mint_minnow","violet_tang","moon_koi","peach_guppy","cloud_puffer"]
	const SNACK := [["#f0566f","heart"],["#ffc02e","star"],["#5fc39a","flower"],["#8e7be0","cloud"],["#4fa3ec","drop"]]
	var fish:Array=[]
	var bowls:Array=[]
	var held:={}
	var right:=0
	var fed:=0
	var all_:=6
	func open()->void:
		cloth("#5fb6dc")
		liquid(Vector3(0,.012,-.05),.80,Color("#8fd9ee"))
		plane=.06
	func deal()->void:
		fish=[]
		bowls=[]
		right=0
		fed=0
		var many:=mini(5,3+(turn+rank)/2)
		all_=many+2+turn
		for i in many:
			var f:={"node":put("fish_"+FISH[(i+turn*2)%7],Vector3.ZERO,.16),"t":rng.randf()*9.,"way":1. if i%2 else -1.,"want":0,"bub":null,"z":-.24+.33*i/maxf(1.,many-1),"glad":0.}
			_dream(f,i%many)
			fish.append(f)
		for i in many:
			var at:=Vector3((i-(many-1)*.5)*.16,.0,.33)
			loose.append(shape3(disc_mesh(),Color("#fff6ee"),at+Vector3(0,.014,0),Vector3(.12,.018,.12)))
			bowls.append({"node":token(SNACK[i][1],Color(SNACK[i][0]),at+Vector3(0,.045,0),.07),"kind":i,"at":at+Vector3(0,.045,0)})
	func _dream(f:Dictionary,k:int)->void:
		f.want=k
		if is_instance_valid(f.bub):f.bub.queue_free()
		f.bub=holder(Vector3.ZERO)
		bit(f.bub,ball_mesh(),Color("#ffffff"),Vector3.ZERO,Vector3(.095,.080,.03))
		bit(f.bub,ball_mesh(),Color("#ffffff"),Vector3(-.03,-.055,0),Vector3.ONE*.022)
		var s:=Props.sprite(SNACK[k][1],Color(SNACK[k][0]),.052)
		f.bub.add_child(s)
		s.position.z=.02
		_near_layer(s)
	func down(p:Vector3)->void:
		var i:=nearest(bowls,p,.10)
		if i<0:return
		held=bowls[i]
		ring_out("select",1.2)
	func move(p:Vector3,_by:Vector3)->void:
		if not held.is_empty():held.node.position=Vector3(p.x,.13,p.z)
	func up(p:Vector3)->void:
		if held.is_empty():return
		var b:=held
		held={}
		b.node.position=b.at
		var i:=nearest(fish,p,.14)
		if i<0:return
		var f:Dictionary=fish[i]
		fed+=1
		var good:bool=f.want==b.kind
		if good:right+=1
		f.glad=1. if good else 0.
		note(12+2*right if good else 3)
		pop("Yum!" if good else "Bleh! But thanks",screen(f.node.global_position+Vector3(0,.15,0)),BERRY if good else MUTED)
		puff("heart" if good else "bubble",f.node.position+Vector3(0,.12,0),7)
		_dream(f,(f.want+1+rng.randi()%(bowls.size()-1))%bowls.size())
		part=float(fed)/all_
		if fed>=all_:served(fair(right,all_))
	func go(dt:float)->void:
		for f in fish:
			f.t+=dt*(.55+.05*rank)*(1.+f.glad)
			f.glad=maxf(0.,f.glad-dt*.7)
			var x:=sin(f.t*f.way)*.32
			var ahead:float=cos(f.t*f.way)*f.way
			f.node.position=Vector3(x,.05+(0. if still else sin(f.t*3.)*.010)+.10*sin(PI*f.glad),f.z)
			f.node.rotation.y=lerp_angle(f.node.rotation.y,.55*signf(ahead),1.-exp(-dt*5.))
			f.node.rotation.z=0. if still else sin(f.t*6.)*.06+f.glad*TAU
			f.bub.position=f.node.position+Vector3(.055,.155,.01)

# --- lighthouse: hold it still ----------------------------------------------
class Light extends "res://play/jobs.gd":
	const TOP := Vector3(0,.02,-.24)
	var boats:Array=[]
	var ang:=0.
	var beam:MeshInstance3D
	var tower:Node3D
	var spent:=0.
	func open()->void:
		cloth("#33508f")
		liquid(Vector3(0,.010,.04),.86,Color("#4a73b8"))
		tower=put("tool_beacon",Vector3(TOP.x,0,TOP.z),.30,0.,true)
		var fan:=ImmediateMesh.new()
		fan.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 8:
			var a:=-.20+.05*i
			for q in [Vector3.ZERO,Vector3(sin(a+.05),0,cos(a+.05)),Vector3(sin(a),0,cos(a))]:
				fan.surface_set_normal(Vector3.UP)
				fan.surface_add_vertex(q*.62)
		fan.surface_end()
		beam=shape3(fan,Color(1.,.93,.62,.42),TOP+Vector3(0,.018,0),Vector3.ONE,true)
		beam.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED
		beam.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	func deal()->void:
		boats=[]
		spent=0.
		var many:=mini(6,3+turn+rank/2)
		for i in many:
			var a:=(i-(many-1)*.5)*(1.9/many)+rng.randf_range(-.08,.08)
			boats.append({"node":put("find_lake_14",Vector3.ZERO,.115),"a":a,"far":rng.randf_range(.50,.58),"t":rng.randf()*6.,"home":false})
	func _aim(p:Vector3)->void:ang=clampf(atan2(p.x-TOP.x,p.z-TOP.z),-1.35,1.35)
	func down(p:Vector3)->void:_aim(p)
	func move(p:Vector3,_by:Vector3)->void:_aim(p)
	func go(dt:float)->void:
		beam.rotation.y=lerp_angle(beam.rotation.y,ang,1.-exp(-dt*14.))
		if wait<=0.:spent+=dt
		for b in boats:
			b.t+=dt
			var n:Node3D=b.node
			if b.home:
				if not still:n.rotation.y+=dt*2.
				continue
			var lit:=absf(wrapf(b.a-beam.rotation.y,-PI,PI))<.20
			if lit:
				b.far-=dt*(.13-.006*rank)
				if rng.randf()<dt*4.:puff("sparkle",n.position+Vector3(0,.1,0),1)
			else:b.a+=sin(b.t*.8)*dt*.07*(1.+.2*rank)
			n.position=TOP+Vector3(sin(b.a),0,cos(b.a))*b.far+Vector3(0,-.002+(0. if still else sin(b.t*2.6)*.006),0)
			n.rotation=Vector3(0,b.a+PI*.5,0 if still else sin(b.t*2.2)*.10)
			if b.far<.15:
				b.home=true
				note(7+3*boats.filter(func(x):return x.home).size())
				puff("star",n.position+Vector3(0,.14,0),8)
				part=float(boats.filter(func(x):return x.home).size())/boats.size()
				if part>=1.:served(clampf(1.45-spent/(5.2*boats.size()),.4,1.))
