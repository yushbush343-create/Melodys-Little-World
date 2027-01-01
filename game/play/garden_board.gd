extends "res://play/board.gd"
## Ten pots to seed, water and pick: six on the windowsill, up to four from the
## plants standing in this room.
const Store := preload("res://play/play_store.gd")
var garden # playground
var pots:Array=[] # [plot holder kind, key]
var tool:="hand"
var seed_:="strawberry"
var at_:=Vector2(-99,-99)
var down:=false
var buzz:=Vector2(300,60)

func begin()->void:
	hint="Pick a seed, tap a pot, then slide the watering can over it"
	pots=[]
	for i in Store.SILL:pots.append(["sill",i])
	for row in garden.rows():
		if pots.size()<10 and garden.Things.use_of(garden.Catalog.get_def(row.catalog))=="plant" and garden.Catalog.get_def(row.catalog).mount!="wall":pots.append(["room",row.id])

func plot(i:int)->Dictionary:
	return garden.store.data.sill[pots[i][1]] if pots[i][0]=="sill" else garden.store_plot(pots[i][1])

func where(i:int)->Vector2:return Vector2(62+(i%5)*96,92+(i/5)*104)
func seed_at(i:int)->Vector2:return Vector2(34+i*41,266)
func tool_at(i:int)->Vector2:return Vector2(548,58+i*82)

func press(p:Vector2)->void:
	at_=p
	down=true
	for i in 2:
		if p.distance_to(tool_at(i))<38:
			tool=["can","hand"][i]
			ring_out("select")
			return
	for i in Things.CROPS.size():
		if p.distance_to(seed_at(i))<21:
			seed_=Things.CROPS.keys()[i]
			tool="seed"
			ring_out("select",1.2)
			return
	work(p)

func drag(p:Vector2,_by:Vector2)->void:
	at_=p
	work(p)

func release(_p:Vector2)->void:down=false

func work(p:Vector2)->void:
	for i in pots.size():
		if p.distance_to(where(i))>44:continue
		var now:int=garden.now()
		var it:=Store.grow(plot(i),now)
		if it.is_empty():
			if tool=="can":continue
			if pots[i][0]=="sill":garden.store.data.sill[pots[i][1]]={"c":seed_,"s":0,"w":0}
			else:garden.sow(pots[i][1],seed_)
			garden.store.data.last.seed=seed_
			garden.store.dirty=true
			pop(Things.CROPS[seed_][0],where(i)-Vector2(0,40))
			ring_out("place",1.1)
		elif it.s==3 and tool!="can":
			var n:int=garden.pick(it)
			points+=n
			pop("+%d"%n,where(i)-Vector2(0,44))
			if pots[i][0]=="sill":garden.store.data.sill[pots[i][1]]={}
			else:
				garden.world().plots.erase(garden.key(pots[i][1]))
				garden.refresh_soon()
			garden.store.dirty=true
		elif Store.thirsty(it):
			garden.water(it)
			garden.refresh_soon()
			garden.store.dirty=true
			pop("Gulp",where(i)-Vector2(0,44),Color("#3f86b5"))
		return

func paint()->void:
	box(Rect2(4,2,592,238),Color("#dff0e2"),24)
	box(Rect2(4,2,496,44),Color("#cfe6f5"),20)
	for i in 5:shape("cloud",Vector2(50+i*105,22),70,Color(1,1,1,.8))
	for y in [128,232]:box(Rect2(12,y,488,10),Color("#d9a066"),5)
	for i in 10:
		var c:=where(i)
		if i>=pots.size():
			box(Rect2(c-Vector2(26,4),Vector2(52,40)),Color(1,1,1,.35),12)
			word("add a plant",c+Vector2(0,16),9,MUTED)
			continue
		var it:=plot(i)
		var clay:=Color("#e58b5f") if pots[i][0]=="sill" else Color("#b79ae6")
		if not it.is_empty():
			var wave:=0. if still else sin(clock*2.+i)*.05
			var name:="crop_"+str(it.c) if it.s==3 else "sprout_%d"%it.s
			pic(picture(name),c-Vector2(0,18),76 if it.s==3 else 58+it.s*6,wave)
		box(Rect2(c-Vector2(27,-4),Vector2(54,30)),clay,10)
		box(Rect2(c-Vector2(31,-2),Vector2(62,11)),clay.lightened(.15),5)
		for k in [-1,1]:dot(c+Vector2(k*8,21),2.2,INK)
		draw_arc(c+Vector2(0,22),4,.3,PI-.3,8,INK,1.6,true)
		if it.is_empty():continue
		if it.s==3:shape("star",c+Vector2(28,-40),20+sin(clock*4.)*2.,Color("#ffcf4f"))
		elif Store.thirsty(it):shape("drop",c+Vector2(28,-34),20,Color("#5fb4e0"))
		else:bar(Rect2(c+Vector2(-24,-52),Vector2(48,6)),float(garden.now()-it.w)/Things.CROPS[it.c][2],Color("#7cc79a"))
	for i in 2:
		var c:=tool_at(i)
		var on:bool=tool==["can","hand"][i]
		dot(c,37,BERRY if on else PINK)
		dot(c,33,PAPER)
		if i==0:can(c,.8)
		else:pic(picture("icon_use"),c,54)
	box(Rect2(4,244,592,44),PAPER,16,PINK,2)
	for i in Things.CROPS.size():
		var id:String=Things.CROPS.keys()[i]
		if tool=="seed" and id==seed_:dot(seed_at(i),20,Color("#ffd98a"))
		pic(picture("crop_"+id),seed_at(i),38)
	word("Seed: "+Things.CROPS[seed_][0] if tool=="seed" else ("Watering can" if tool=="can" else "Hand: plant, water, pick"),Vector2(250,150),13,INK)
	var fly:=Vector2(250+sin(clock*.5)*210,60+sin(clock*1.7)*24) if not still else Vector2(470,60)
	for k in [-1,1]:shape("heart",fly+Vector2(k*7,0),14*(.6+.4*absf(sin(clock*9.))),Color("#b79ae6"),k*.9)
	if down and tool=="can":
		can(at_-Vector2(-14,40),1.1)
		for i in 5:shape("drop",at_+Vector2(-22+i*5,fmod(clock*90.+i*13.,36.)),8,Color("#5fb4e0"))

func can(p:Vector2,k:float)->void:
	draw_line(p+Vector2(-14,6)*k,p+Vector2(-36,-14)*k,Color("#74b9d6"),7*k,true)
	dot(p+Vector2(-37,-15)*k,7*k,Color("#9fd4ea"))
	draw_arc(p+Vector2(18,2)*k,14*k,-PI*.6,PI*.6,18,Color("#74b9d6"),5*k,true)
	box(Rect2(p-Vector2(17,14)*k,Vector2(36,32)*k),Color("#8fcbe4"),9*k)
	shape("heart",p+Vector2(1,2)*k,14*k,PAPER)
