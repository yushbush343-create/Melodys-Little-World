extends RefCounted
## Cooking steps, scrubbing and the pond. Each is a board that rates the player.
const Board := preload("res://play/board.gd")
const Things := preload("res://play/things.gd")
const STEP_NAMES := {"chop":"Chop it","mix":"Stir round and round","pour":"Pour to the line","heat":"Take it out when golden","roll":"Roll left and right","top":"Decorate it"}

static func step_for(id:String)->Board:
	return {"chop":Chop,"mix":Mix,"pour":Pour,"heat":Heat,"roll":Roll,"top":Top}[id].new()

class Step extends Board:
	var tint:=Color("#f28ba6")
	var food:Texture2D
	# 0..1 for every try; the average becomes the stars.
	var marks:Array=[]
	func mark(good:float,at:Vector2)->void:
		marks.append(good)
		pop("Perfect!" if good>.85 else ("Nice" if good>.5 else "Oops"),at,BERRY if good>.5 else MUTED)
		ring_out("place" if good>.5 else "select",.9+good*.3)
	func quality()->float:
		return marks.reduce(func(a,b):return a+b,0.)/maxf(1.,marks.size())
	func finish_up()->void:
		points=int(quality()*100.)
		done(3 if quality()>.8 else (2 if quality()>.45 else 1))
	func counter_top()->void:
		box(Rect2(20,30,560,250),Color("#fbe7d2"),24,Color("#ecc9a6"),3)
		for i in 9:draw_line(Vector2(40+i*60,34),Vector2(40+i*60,276),Color("#f3d8ba"),2.)

class Chop extends Step:
	var spot:=.5
	var cuts:=0
	var down:=0.
	func begin()->void:hint="Tap when the knife is over a dotted line"
	func tick(dt:float)->void:
		spot=.5+.5*sin(clock*2.1)
		down=maxf(0.,down-dt*5.)
	func press(_p:Vector2)->void:
		if down>.4:return
		down=1.
		var near:=1.
		for i in 5:near=minf(near,absf(spot-(.14+.18*i)))
		cuts+=1
		mark(clampf(1.25-near*12.,0.,1.),Vector2(110+spot*380,80))
		if cuts>=5:finish_up()
	func paint()->void:
		counter_top()
		box(Rect2(80,130,440,110),Color("#d9a066"),18,Color("#b97f47"),3)
		for i in 6:
			var gap:=3.*mini(cuts,5)
			dot(Vector2(125+70*i+(i-2.5)*gap,185),34,tint)
			dot(Vector2(117+70*i+(i-2.5)*gap,175),9,Color(1,1,1,.45))
		for i in 5:
			for k in 5:dot(Vector2(110+(.14+.18*i)*380,142+k*20),2.4,INK)
		var x:=110+spot*380
		var y:=100+down*60
		box(Rect2(x-7,y-62,14,48),Color("#a9604a"),6)
		draw_colored_polygon([Vector2(x-9,y-16),Vector2(x+9,y-16),Vector2(x+9,y+42),Vector2(x-9,y+58)],Color("#e7edf4"))
		draw_line(Vector2(x-9,y+56),Vector2(x-9,y-14),Color("#b8c4d2"),2)
		word("%d of 5"%cuts,Vector2(300,52),16,MUTED)

class Mix extends Step:
	var turned:=0.
	var angle:=0.
	var last:=INF
	func begin()->void:hint="Draw circles in the bowl"
	func drag(p:Vector2,_by:Vector2)->void:
		var to:=p-Vector2(300,160)
		if to.length()<14:return
		if last!=INF:
			var d:=angle_difference(last,to.angle())
			if absf(d)<1.:
				turned+=absf(d)
				angle+=d
				if fmod(turned,TAU)<absf(d):ring_out("select",.8+turned*.02)
		last=to.angle()
		if turned>=TAU*7.:
			marks=[clampf(1.3-clock/26.,.3,1.)]
			finish_up()
	func release(_p:Vector2)->void:last=INF
	func paint()->void:
		counter_top()
		dot(Vector2(300,160),108,Color("#b9d9ea"))
		dot(Vector2(300,160),98,Color("#e8f5fb"))
		dot(Vector2(300,160),86,tint.lightened(.25))
		for k in 3:
			var line:=PackedVector2Array()
			for i in 26:line.append(Vector2(300,160)+Vector2.from_angle(angle+k*TAU/3.+i*.13)*(12+i*2.7))
			draw_polyline(line,tint.lightened(.55),5.,true)
		var tip:=Vector2(300,160)+Vector2.from_angle(angle)*52
		draw_line(tip,tip+Vector2(70,-88),Color("#c98f58"),13.,true)
		dot(tip,17,Color("#dba56c"))
		bar(Rect2(200,46,200,12),turned/(TAU*7.),Color("#f28ba6"))

class Pour extends Step:
	var level:=0.
	var line:=.7
	var holding:=false
	var glass:=0
	func begin()->void:
		hint="Hold to pour. Let go at the heart line"
		line=rng.randf_range(.55,.88)
	func press(_p:Vector2)->void:holding=true
	func tick(dt:float)->void:
		if not holding:return
		level+=dt*(.30+.12*glass)
		if level>=1.05:release(Vector2.ZERO)
	func release(_p:Vector2)->void:
		if not holding:return
		holding=false
		if level<.12:return
		mark(clampf(1.2-absf(level-line)*7.,0.,1.),Vector2(300,70))
		glass+=1
		level=0.
		line=rng.randf_range(.5,.9)
		if glass>=3:finish_up()
	func paint()->void:
		counter_top()
		var cup:=Rect2(245,105,110,160)
		box(cup.grow(5),Color("#ffffff"),16,Color("#c7dcea"),4)
		var h:=minf(level,1.)*cup.size.y
		if h>4:box(Rect2(cup.position.x,cup.end.y-h,cup.size.x,h),tint,10)
		var y:=cup.end.y-line*cup.size.y
		for i in 6:draw_line(Vector2(250+i*18,y),Vector2(260+i*18,y),BERRY,3)
		shape("heart",Vector2(376,y),20,BERRY)
		var tip:=0. if not holding else .55
		var jug:=fit()*Transform2D(-tip,Vector2(410,70))
		draw_set_transform_matrix(jug)
		box(Rect2(-34,-38,68,76),Color("#f9c9d4"),14,Color("#e79aac"),3)
		shape("heart",Vector2(0,2),26,Color.WHITE)
		draw_colored_polygon([Vector2(-34,-30),Vector2(-60,-38),Vector2(-34,-8)],Color("#f9c9d4"))
		draw_set_transform_matrix(fit())
		if holding:draw_line(Vector2(352,68),Vector2(318,cup.end.y-h),tint,9.,true)
		word("Cup %d of 3"%mini(3,glass+1),Vector2(110,60),16,MUTED)

class Heat extends Step:
	var heat:=0.
	var tray:=0
	var pace:=.34
	func begin()->void:hint="Tap when the arrow is in the golden part"
	func tick(dt:float)->void:
		heat+=dt*pace
		if heat>1.:press(Vector2.ZERO)
	func press(_p:Vector2)->void:
		if heat<.08:return
		mark(clampf(1.35-absf(heat-.72)*8.,0.,1.),Vector2(300,60))
		heat=0.
		pace+=.12
		tray+=1
		if tray>=3:finish_up()
	func paint()->void:
		counter_top()
		box(Rect2(70,60,250,205),Color("#f7b9c6"),26,Color("#e58fa4"),4)
		box(Rect2(95,105,200,130),Color("#5b3542"),18)
		box(Rect2(103,113,184,114),Color("#ffb45e").lerp(Color("#7a4636"),.75-.5*heat),14)
		for i in 3:dot(Vector2(130+i*65,83),9,PAPER)
		if food:pic(food,Vector2(195,170),104+sin(clock*6.)*2.,0.,Color.WHITE.lerp(Color("#c98a50"),clampf(heat-.55,0.,.6)))
		for i in 3:shape("drop",Vector2(150+i*45,232-absf(sin(clock*7.+i))*6),18,Color("#ff8f4d"))
		var c:=Vector2(445,190)
		for i in 40:
			var k:=i/39.
			var col:=Color("#cfe6f5") if k<.60 else (Color("#ffcf4f") if k<.84 else Color("#d2604f"))
			draw_arc(c,88,PI+k*PI,PI+(k+.03)*PI,3,col,22.)
		var needle:=Vector2.from_angle(PI+minf(heat,1.)*PI)
		draw_line(c,c+needle*80,INK,6.,true)
		shape("heart",c,30,BERRY)
		word("Tray %d of 3"%mini(3,tray+1),Vector2(445,232),16,MUTED)

class Roll extends Step:
	var width:=0.
	var pin:=300.
	var way:=0
	var turns:=0
	func begin()->void:hint="Slide the rolling pin side to side"
	func drag(p:Vector2,by:Vector2)->void:
		pin=clampf(p.x,130,470)
		width=minf(1.,width+absf(by.x)/2600.)
		var side:=1 if pin>430 else (-1 if pin<170 else 0)
		if side!=0 and side!=way:
			way=side
			turns+=1
			ring_out("select",.9+width*.4)
		if width>=1. and turns>=5:
			marks=[clampf(1.25-clock/24.,.35,1.)]
			finish_up()
	func paint()->void:
		counter_top()
		for i in 24:dot(Vector2(60+i*21,60+fmod(i*67.,200)),2.5,Color(1,1,1,.8))
		var r:=Vector2(90+width*130,70-width*8)
		var dough:=PackedVector2Array()
		for i in 48:dough.append(Vector2(300,165)+Vector2.from_angle(TAU*i/48.)*r*(1.+.025*sin(i*1.7)))
		draw_colored_polygon(dough,tint.lerp(Color("#f8dfae"),.7))
		for k in [-1,1]:
			dot(Vector2(300+k*22,160),5,INK)
			dot(Vector2(300+k*40,172),8,Color("#f7a5ae"))
		draw_arc(Vector2(300,164),9,.3,PI-.3,10,INK,3.,true)
		box(Rect2(pin-14,62,28,206),Color("#d9a066"),12,Color("#b97f47"),2)
		box(Rect2(pin-7,42,14,26),Color("#b97f47"),6)
		box(Rect2(pin-7,262,14,20),Color("#b97f47"),6)
		bar(Rect2(200,44,200,10),width,Color("#f28ba6"))

class Top extends Step:
	var spots:Array=[]
	var laid:Array=[]
	var shapes:=["heart","star","flower"]
	func begin()->void:
		hint="Tap each glowing spot before it fades"
		for i in 8:spots.append([Vector2(300,165)+Vector2.from_angle(i*2.4)*(30+i*9),0.])
	func tick(dt:float)->void:
		if laid.size()>=8:return
		spots[laid.size()][1]+=dt
		if spots[laid.size()][1]>2.4:lay(.1)
	func lay(good:float)->void:
		laid.append([spots[laid.size()][0],rng.randi()%3,rng.randf()])
		mark(good,laid[-1][0]-Vector2(0,30))
		if laid.size()>=8:finish_up()
	func press(p:Vector2)->void:
		if laid.size()>=8:return
		if p.distance_to(spots[laid.size()][0])<42:lay(clampf(1.4-spots[laid.size()][1]*.45,.35,1.))
	func paint()->void:
		counter_top()
		dot(Vector2(300,165),116,Color("#f7cfd8"))
		dot(Vector2(300,165),106,PAPER)
		if food:pic(food,Vector2(300,160),190,0.,Color(1,1,1,.92))
		if laid.size()<8:
			var next:Array=spots[laid.size()]
			var fade:float=1.-next[1]/2.4
			dot(next[0],24+(0. if still else sin(clock*6.)*3.),Color("#ffd45e",.35+.4*fade))
			draw_arc(next[0],28,-PI/2,-PI/2+TAU*fade,30,BERRY,4.,true)
		for l in laid:shape(shapes[l[1]],l[0],26,[Color("#f36f8e"),Color("#ffd45e"),Color("#a48ad0")][l[1]],l[2])
		word("%d of 8"%laid.size(),Vector2(90,60),16,MUTED)

# --- scrubbing -------------------------------------------------------------
class Clean extends Step:
	const LOOKS := {"dishes":["Dishes","#cfe6f5","#8d6a4d"],"shelf":["Shelf","#e9c79d","#a9a3ad"],"mirror":["Glass","#dff1f7","#9fb3bd"],"tub":["Tub","#fff3f5","#b7a58f"],"rug":["Rug","#f3b8c6","#9c8268"],"fence":["Fence","#fbf3e6","#94a874"],"hedge":["Hedge","#9ccb8d","#7d5a3e"]}
	var kind:="dishes"
	var dirt:Array=[]
	var total:=0.
	var sponge:=Vector2(520,60)
	func begin()->void:
		hint="Rub every spot until it shines"
		for i in 34:dirt.append([Vector2(rng.randf_range(80,520),rng.randf_range(66,250)),rng.randf_range(15,30),1.,rng.randf()*TAU])
		total=dirt.size()
	func press(p:Vector2)->void:
		sponge=p
		rub(p,14.)
	func drag(p:Vector2,by:Vector2)->void:
		sponge=p
		rub(p,by.length())
	func rub(p:Vector2,far:float)->void:
		for d in dirt:
			if d[2]>0. and p.distance_to(d[0])<d[1]+26:
				d[2]-=minf(far,40.)*.011
				if d[2]<=0.:
					pop("*",d[0],Color("#ffb52e"))
					ring_out("select",1.+rng.randf()*.4)
		if dirt.all(func(d):return d[2]<=0.):
			marks=[clampf(1.45-clock/40.,.3,1.)]
			finish_up()
	func paint()->void:
		var look:Array=LOOKS[kind]
		var base:=Color(look[1])
		box(Rect2(20,30,560,250),base.darkened(.10),26)
		match kind:
			"dishes":
				for i in 3:
					var c:=Vector2(130+170*i,158)
					dot(c,82,Color.WHITE)
					draw_arc(c,70,0,TAU,48,PINK,5.,true)
					dot(c,50,Color("#fdf7f0"))
					shape(["heart","star","flower"][i],c,34,PINK)
			"rug":
				box(Rect2(50,50,500,210),base,20,PAPER,6)
				for i in 15:shape("flower",Vector2(100+(i%5)*100,90+(i/5)*66),40,[BLOOM,BUTTER,LILAC][i%3],i)
			"hedge","fence":
				for i in 12:
					if kind=="fence":box(Rect2(34+i*45,56,36,214),base,16,Color("#e8d5bb"),2)
					else:shape("cloud",Vector2(60+(i%6)*96,110+(i/6)*100),150,base.lightened(.06*(i%3)),i)
			"shelf":
				for y in [120,200,268]:box(Rect2(40,y,520,12),Color("#c9925c"),5)
				for i in 21:box(Rect2(54+(i%7)*70,[66,146,214][i/7]+(i*13)%12,30,54-(i*13)%12),[PINK,MINT,BUTTER,LILAC,SKY][i%5],5)
			_:
				box(Rect2(60,46,480,222),base,90 if kind=="mirror" else 60,Color("#eac07a") if kind=="mirror" else PINK,8)
				for i in 3:draw_line(Vector2(130+i*30,220),Vector2(210+i*30,80),Color(1,1,1,.55),9.,true)
		for d in dirt:
			if d[2]>0.:
				shape("cloud",d[0],d[1]*2.3,Color(Color(look[2]),d[2]*.72),d[3])
		for i in 6:dot(sponge+Vector2.from_angle(i*1.05+clock)*30,7,Color(1,1,1,.7))
		box(Rect2(sponge-Vector2(30,19),Vector2(60,38)),Color("#ffd45e"),11,Color("#e9b23c"),2)
		box(Rect2(sponge-Vector2(30,19),Vector2(60,12)),Color("#8fcfa8"),8)
		for k in [-1,1]:dot(sponge+Vector2(k*9,4),3,INK)
		draw_arc(sponge+Vector2(0,6),5,.3,PI-.3,8,INK,2.,true)
		bar(Rect2(200,10,200,10),1.-dirt.reduce(func(a,d):return a+maxf(0.,d[2]),0.)/total,Color("#7cc79a"))

# --- the pond --------------------------------------------------------------
class Pond extends Board:
	signal caught(id:String)
	# idle, wait, bite, reel, got, lost
	var state:="idle"
	var since:=0.
	var nibble:=2.
	var fish:=""
	var spot:=.5
	var net:=.4
	var speed:=0.
	var held:=false
	var hold:=.35
	var shown:=0.
	var night:=false
	func begin()->void:hint="Tap the water to cast"
	func go(next:String)->void:
		state=next
		since=0.
		hint={"idle":"Tap the water to cast","wait":"Wait for a big splash","bite":"Now! Tap!","reel":"Hold to lift the net. Keep the fish inside","got":"Tap to fish again","lost":"It got away. Tap to try again"}[next]
	func pick()->String:
		var bag:=[]
		for id in Things.FISH:
			for i in [0,12,7,3,1][Things.FISH[id][4]]*(3 if night and id=="moon_koi" else 1):bag.append(id)
		return bag[rng.randi()%bag.size()]
	func press(_p:Vector2)->void:
		match state:
			"idle","got","lost":
				if since<.25:return
				nibble=rng.randf_range(1.4,4.2)
				go("wait")
				ring_out("select",.8)
			"wait":
				pop("Too soon",Vector2(300,150),MUTED)
				go("idle")
			"bite":
				fish=pick()
				spot=.5
				net=.4
				hold=.35
				speed=0.
				go("reel")
				ring_out("place",1.2)
		held=true
	func release(_p:Vector2)->void:held=false
	func tick(dt:float)->void:
		since+=dt
		match state:
			"wait":
				if since>nibble:
					go("bite")
					ring_out("place",1.5)
			"bite":
				if since>1.25:go("lost")
			"reel":
				var rare:int=Things.FISH[fish][4]
				spot=clampf(.5+.40*sin(since*(.7+.28*rare))*cos(since*(.45+.15*rare)+rare),.05,.95)
				speed=clampf(speed+(2.4 if held else -2.0)*dt,-.9,.9)
				net=clampf(net+speed*dt,.12,.88)
				if net in [.12,.88]:speed=0.
				hold=clampf(hold+(.30 if absf(net-spot)<.17 else -.16)*dt,0.,1.)
				if hold>=1.:
					go("got")
					points+=1
					caught.emit(fish)
					ring_out("pet",1.)
				elif hold<=0.:go("lost")
	func paint()->void:
		var deep:=Color("#86bfd8") if not night else Color("#4a5c98")
		box(Rect2(10,6,580,278),deep,30)
		for i in 5:shape("cloud",Vector2(80+i*115,30+(i%2)*10),110,Color("#a9d6a5") if not night else Color("#5f8f86"),0)
		for i in 7:
			var p:=Vector2(60+i*82,90+(i*53)%150)
			draw_arc(p,16+fmod(clock*9.+i*7.,18.),0,TAU,30,Color(1,1,1,.22),2.,true)
		for i in 4:
			var lily:=Vector2([70,520,470,120][i],[200,90,240,110][i])
			dot(lily,24,Color("#7fbf86"))
			if i%2==0:shape("flower",lily,22,PINK,i)
		var float_at:=Vector2(300,150)
		if state in ["wait","bite","reel"]:
			draw_line(Vector2(560,10),float_at,Color(1,1,1,.8),2.,true)
			var dip:=sin(clock*3.)*2. if state=="wait" else 9.+sin(clock*30.)*3.
			if state!="reel":
				dot(float_at+Vector2(0,dip),13,Color("#ffffff"))
				draw_arc(float_at+Vector2(0,dip),6.5,PI,TAU,16,Color("#ee5b73"),13.)
		match state:
			"bite":
				shape("star",float_at-Vector2(0,56),66,Color("#ffd45e"),sin(clock*12.)*.1)
				word("!",float_at-Vector2(0,56),34,BERRY,TITLE)
			"reel":
				box(Rect2(505,30,50,230),Color(1,1,1,.55),22)
				box(Rect2(508,230-net*200-32,44,74),Color("#9bdcae"),18,Color("#5fae7d"),3)
				pic(picture("fish_"+fish),Vector2(530,235-spot*200),54)
				bar(Rect2(150,250,300,16),hold,Color("#ffcf4f"))
				pic(picture("fish_"+fish),float_at+Vector2(sin(clock*7.)*22,cos(clock*5.)*8),70,sin(clock*8.)*.2,Color(0,0,.2,.35))
			"got":
				dot(Vector2(300,140),88,Color("#ffe9a8",.85))
				pic(picture("fish_"+fish),Vector2(300,140),170,sin(clock*3.)*.06)
				word(Things.FISH[fish][0],Vector2(300,228),22,Color.WHITE,TITLE)
				word(Things.FISH[fish][5],Vector2(300,252),14,Color.WHITE)
		if state!="got":word(hint,Vector2(300,270),15,Color.WHITE)
