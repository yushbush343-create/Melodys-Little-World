extends RefCounted
## Thirteen little table games. Hide and seek, the fourteenth, happens in the room.
const Board := preload("res://play/board.gd")
# id: [name, how to play, picture]
const LIST := {
	"pairs":["Sweet pairs","Turn two cards. Find every pair.","dish_macarons"],
	"catch":["Berry catch","Slide the basket. Mind the socks.","crop_strawberry"],
	"peek":["Peekaboo","Tap the chick when it pops up. Not the crab!","thing_chick"],
	"music":["Music box","Listen, then play it back.","icon_piano"],
	"slide":["Picture puzzle","Slide the tiles back in order.","dish_shortcake"],
	"bubbles":["Bubble pop","Pop the bubbles in counting order.","fish_cloud_puffer"],
	"tower":["Cake tower","Drop each layer right on top.","dish_swiss_roll"],
	"noughts":["Ribbons and stars","Three in a row beats Teddy.","dish_heart_cookies"],
	"maze":["Teapot maze","Draw a path to the biscuits.","dish_rose_tea"],
	"swap":["Candy swap","Swap neighbours to line up three.","dish_jelly"],
	"hop":["Cloud hop","Tap to hop up from cloud to cloud.","dish_onigiri"],
	"stars":["Star drawing","Join the stars in order.","crop_starflower"],
	"shells":["Shell shuffle","Keep your eye on the pearl.","fish_bubble_crab"]
}

static func make(id:String)->Board:
	return {"pairs":Pairs,"catch":Catch,"peek":Peek,"music":Music,"slide":Slide,"bubbles":Bubbles,"tower":Tower,"noughts":Noughts,"maze":Maze,"swap":Swap,"hop":Hop,"stars":Stars,"shells":Shells}[id].new()

class Pairs extends Board:
	var cards:Array=[]
	var open:Array=[]
	var found:={}
	var wait:=0.
	var tries:=0
	func begin()->void:
		var picks:=SWEETS.duplicate()
		mix_up(picks)
		cards=picks.slice(0,8)+picks.slice(0,8)
		mix_up(cards)
	func at(i:int)->Rect2:return Rect2(28+(i%8)*69,20+(i/8)*130,62,118)
	func tick(dt:float)->void:
		if wait<=0.:return
		wait-=dt
		if wait<=0.:open.clear()
	func press(p:Vector2)->void:
		if wait>0.:return
		for i in 16:
			if not at(i).has_point(p) or found.has(i) or i in open:continue
			open.append(i)
			ring_out("select",1.+.1*open.size())
			if open.size()<2:return
			tries+=1
			if cards[open[0]]==cards[open[1]]:
				for k in open:found[k]=true
				points+=10
				pop("Pair!",at(i).get_center())
				ring_out("place",1.3)
				open.clear()
				if found.size()==16:done(3 if tries<=14 else (2 if tries<=22 else 1))
			else:wait=.8
			return
	func paint()->void:
		for i in 16:
			var r:=at(i)
			if found.has(i) or i in open:
				box(r,PAPER if not found.has(i) else MINT,14,PINK,3)
				pic(dish(cards[i]),r.get_center(),58)
			else:
				box(r,Color("#f3a9b9"),14,Color("#fff3ee"),4)
				shape("heart",r.get_center(),30,PAPER)

class Catch extends Board:
	var basket:=300.
	var falling:Array=[]
	var next:=.4
	func press(p:Vector2)->void:basket=clampf(p.x,45,555)
	func drag(p:Vector2,_by:Vector2)->void:press(p)
	func tick(dt:float)->void:
		next-=dt
		if next<=0.:
			next=maxf(.32,.85-clock*.012)
			falling.append([Vector2(rng.randf_range(50,550),-20),rng.randi()%5,110.+clock*3.2])
		for f in falling:
			f[0].y+=f[2]*dt
			if f[0].y>235 and f[0].y<268 and absf(f[0].x-basket)<52:
				if f[1]==4:
					points=maxi(0,points-3)
					pop("A sock!",f[0],MUTED)
					ring_out("invalid")
				else:
					points+=1+int(f[1]==3)
					pop("+%d"%(1+int(f[1]==3)),f[0])
					ring_out("select",1.+.02*(points%20))
				f[0].y=900
		falling=falling.filter(func(f):return f[0].y<310)
		if clock>40.:done(3 if points>=34 else (2 if points>=18 else 1))
	func paint()->void:
		box(Rect2(6,2,588,286),SKY,24)
		for i in 4:shape("cloud",Vector2(80+i*150,54+(i%2)*26),120,Color(1,1,1,.7))
		box(Rect2(6,258,588,30),Color("#a9d6a5"),14)
		for f in falling:
			if f[1]==4:
				box(Rect2(f[0]-Vector2(8,18),Vector2(16,28)),LILAC,6)
				box(Rect2(f[0]+Vector2(-8,2),Vector2(26,14)),LILAC,7)
			else:pic(picture(["crop_strawberry","crop_blueberry","crop_lemon","dish_shortcake"][f[1]]),f[0],52,sin(clock*3.+f[0].x)*.2)
		box(Rect2(basket-46,236,92,44),Color("#d9a066"),16,Color("#b97f47"),3)
		for i in 5:draw_line(Vector2(basket-34+i*17,240),Vector2(basket-34+i*17,276),Color("#c38b50"),3)
		shape("heart",Vector2(basket,258),24,PINK)
		left(40.)
		word(str(points),Vector2(556,26),24,BERRY,TITLE)

class Peek extends Board:
	var up:={} # hole -> [is chick, seconds]
	var next:=.5
	func hole(i:int)->Vector2:return Vector2(110+(i%4)*127,115+(i/4)*115)
	func tick(dt:float)->void:
		next-=dt
		for i in up.keys():
			up[i][1]-=dt
			if up[i][1]<=0.:up.erase(i)
		if next<=0.:
			next=maxf(.34,.95-clock*.018)
			var i:=rng.randi()%8
			if not up.has(i):up[i]=[rng.randf()<.76,maxf(.75,1.5-clock*.02)]
		if clock>35.:done(3 if points>=26 else (2 if points>=13 else 1))
	func press(p:Vector2)->void:
		for i in up.keys():
			if p.distance_to(hole(i)-Vector2(0,18))<52:
				if up[i][0]:
					points+=1
					pop("Boo!",hole(i)-Vector2(0,50))
					ring_out("place",1.3)
				else:
					points=maxi(0,points-2)
					pop("Ouch",hole(i)-Vector2(0,50),MUTED)
					ring_out("invalid")
				up.erase(i)
				return
	func paint()->void:
		box(Rect2(6,2,588,286),Color("#bfe3b8"),24)
		for i in 26:shape("flower",Vector2(24+(i*97)%560,30+(i*61)%250),11,[PAPER,BUTTER,PINK][i%3])
		for i in 8:
			var c:=hole(i)
			dot(c+Vector2(0,8),46,Color("#a87552"))
			dot(c+Vector2(0,10),38,Color("#7c5140"))
			if up.has(i):pic(picture("thing_chick" if up[i][0] else "fish_bubble_crab"),c-Vector2(0,14),88*minf(1.,up[i][1]*6.))
			draw_arc(c+Vector2(0,8),42,.15,PI-.15,24,Color("#c08b63"),9.,true)
		left(35.)
		word(str(points),Vector2(556,26),24,BERRY,TITLE)

class Music extends Board:
	const TONES := [1.,1.122,1.26,1.498,1.682,2.]
	const HUES := ["#f59fb0","#ffc58a","#ffe28a","#a9dcb0","#a4cdf0","#cdb4ee"]
	var song:Array=[]
	var heard:=0
	var showing:=0
	var gap:=.8
	var lit:=-1
	var glow:=0.
	func begin()->void:
		hint="Listen first"
		song=[rng.randi()%6]
	func tick(dt:float)->void:
		glow=maxf(0.,glow-dt*2.4)
		if showing>=song.size():return
		gap-=dt
		if gap>0.:return
		play(song[showing])
		showing+=1
		gap=maxf(.36,.62-song.size()*.02)
		if showing==song.size():hint="Your turn"
	func play(i:int)->void:
		lit=i
		glow=1.
		ring_out("note",TONES[i])
	func press(p:Vector2)->void:
		if showing<song.size():return
		var i:=int((p.x-30)/90.)
		if p.x<30 or i>5:return
		play(i)
		if song[heard]!=i:
			points=song.size()-1
			done(3 if points>=8 else (2 if points>=4 else 1))
			return
		heard+=1
		if heard==song.size():
			points=song.size()
			pop("Lovely!",Vector2(300,60))
			if points>=12:
				done(3)
				return
			song.append(rng.randi()%6)
			heard=0
			showing=0
			gap=1.
			hint="Listen again"
	func paint()->void:
		box(Rect2(6,2,588,286),Color("#f7e3ef"),24)
		for i in 6:
			var on:=glow if lit==i else 0.
			var r:=Rect2(34+i*90,64+i*10-on*6,82,200-i*20)
			box(r,Color(HUES[i]).lightened(on*.5),18,Color.WHITE,4)
			for y in [r.position.y+16,r.end.y-16]:dot(Vector2(r.get_center().x,y),6,Color("#eac07a"))
			if on>.1:shape("star",r.get_center()-Vector2(0,50*on),34*on,Color("#fff6c8"))
		word(hint+"   %d notes"%song.size(),Vector2(300,30),20,INK,TITLE)

class Slide extends Board:
	var tiles:=[]
	var face:Texture2D
	var moves:=0
	func begin()->void:
		face=dish(SWEETS[rng.randi()%SWEETS.size()])
		tiles=range(9)
		# Shuffled by real moves, so it can always be solved.
		var hole:=8
		for n in 90:
			var ways:=near(hole)
			var k:int=ways[rng.randi()%ways.size()]
			tiles[hole]=tiles[k]
			tiles[k]=8
			hole=k
		if solved():begin()
	func near(i:int)->Array:
		return range(9).filter(func(k):return absi(k%3-i%3)+absi(k/3-i/3)==1)
	func solved()->bool:return tiles==range(9)
	func at(i:int)->Rect2:return Rect2(165+(i%3)*90,10+(i/3)*90,88,88)
	func press(p:Vector2)->void:
		for i in 9:
			if not at(i).has_point(p):continue
			var hole:=tiles.find(8)
			if i not in near(hole):return
			tiles[hole]=tiles[i]
			tiles[i]=8
			moves+=1
			ring_out("select",1.1)
			if solved():
				points=maxi(10,120-moves)
				done(3 if moves<=60 else (2 if moves<=130 else 1))
			return
	func paint()->void:
		box(Rect2(155,0,290,290),Color("#d9a066"),22,Color("#b97f47"),4)
		for i in 9:
			var t:int=tiles[i]
			if t==8 and not over:continue
			box(at(i),[BLOOM,BUTTER,MINT][(t/3+t)%3],10)
			draw_texture_rect_region(face,at(i).grow(-2),Rect2(Vector2(t%3,t/3)*64,Vector2(64,64)))
			word(str(t+1),at(i).position+Vector2(13,13),12,MUTED)
		box(Rect2(20,70,120,140),PAPER,16,PINK,3)
		pic(face,Vector2(80,132),100)
		word("%d moves"%moves,Vector2(80,194),14,MUTED)

class Bubbles extends Board:
	var float_:Array=[]
	var want:=1
	var round_:=0
	func begin()->void:
		want=1
		float_=[]
		for i in 6+round_*2:
			for tries in 60:
				var p:=Vector2(rng.randf_range(60,540),rng.randf_range(60,240))
				if float_.any(func(b):return b[0].distance_to(p)<74) and tries<59:continue
				float_.append([p,i+1,rng.randf()*TAU])
				break
	func tick(_dt:float)->void:
		if clock>45.:done(3 if points>=30 else (2 if points>=14 else 1))
	func where(b:Array)->Vector2:return b[0]+(Vector2.ZERO if still else Vector2(sin(clock+b[2])*8,cos(clock*1.3+b[2])*6))
	func press(p:Vector2)->void:
		var hit:=float_.filter(func(b):return where(b).distance_to(p)<40)
		if hit.is_empty():return
		var right:=hit.filter(func(b):return b[1]==want)
		if right.is_empty():
			clock+=1.5
			pop("Find %d"%want,p,MUTED)
			ring_out("invalid")
			return
		float_.erase(right[0])
		want+=1
		points+=1
		pop("Pop!",p)
		ring_out("select",1.+want*.06)
		if float_.is_empty():
			round_=mini(round_+1,4)
			begin()
	func paint()->void:
		box(Rect2(6,2,588,286),Color("#d5edf3"),24)
		box(Rect2(40,236,520,60),Color.WHITE,30)
		for i in 14:dot(Vector2(50+i*39,240+sin(i*2.)*6),24,Color(1,1,1,.9))
		for b in float_:
			var p:=where(b)
			dot(p,35,Color(Color.from_hsv(fmod(b[1]*.13,1.),.28,1.),.75))
			draw_arc(p,35,0,TAU,40,Color.WHITE,3.,true)
			dot(p-Vector2(12,13),7,Color(1,1,1,.9))
			word(str(b[1]),p,24,INK,TITLE)
		left(45.)
		word("Next: %d"%want,Vector2(540,24),18,BERRY,TITLE)

class Tower extends Board:
	var layers:Array=[] # x, width, colour
	var x:=0.
	var width:=170.
	var view:=0.
	const HUES := ["#f9a9bc","#fff1d6","#b9a0e0","#a9dcc3","#ffd98a","#c98a63"]
	func begin()->void:layers=[[300.,170.,0]]
	func tick(dt:float)->void:
		x=300+sin(clock*(1.5+layers.size()*.07))*210
		view=lerpf(view,maxf(0.,layers.size()-6)*24.,1.-exp(-dt*6.))
	func press(_p:Vector2)->void:
		var under:Array=layers[-1]
		var off:float=x-under[0]
		if absf(off)>=under[1]*.5+width*.5-8:
			ring_out("invalid")
			finish()
			return
		var lo:=maxf(x-width*.5,under[0]-under[1]*.5)
		var hi:=minf(x+width*.5,under[0]+under[1]*.5)
		if absf(off)<7:
			lo=under[0]-under[1]*.5
			hi=lo+minf(170.,under[1]+6.)
			pop("Perfect!",Vector2(under[0],70))
		width=hi-lo
		layers.append([(lo+hi)*.5,width,layers.size()%6])
		points=layers.size()-1
		ring_out("place",1.+points*.03)
		if width<14 or points>=30:finish()
	func finish()->void:done(3 if points>=14 else (2 if points>=7 else 1))
	func layer(p:Vector2,w:float,hue:int)->void:
		box(Rect2(p.x-w*.5,p.y,w,24),Color(HUES[hue]),7)
		box(Rect2(p.x-w*.5,p.y,w,8),Color.WHITE,4)
		for i in int(w/22):dot(p+Vector2(-w*.5+12+i*22,8),5,Color.WHITE)
	func paint()->void:
		box(Rect2(6,2,588,286),Color("#ffeef0"),24)
		for i in 9:shape("heart",Vector2(40+i*66,40+(i*83)%200),20,Color("#ffdbe1"))
		box(Rect2(180,268+view,240,16),Color.WHITE,8,PINK,3)
		for i in layers.size():layer(Vector2(layers[i][0],244-i*24+view),layers[i][1],layers[i][2])
		if not over:layer(Vector2(x,244-layers.size()*24+view-22),width,layers.size()%6)
		word(str(points),Vector2(556,28),26,BERRY,TITLE)

class Noughts extends Board:
	const LINES := [[0,1,2],[3,4,5],[6,7,8],[0,3,6],[1,4,7],[2,5,8],[0,4,8],[2,4,6]]
	var cells:=[0,0,0,0,0,0,0,0,0]
	var wins:=[0,0]
	var round_:=0
	var wait:=0.
	var said:="You are the ribbon"
	func at(i:int)->Rect2:return Rect2(170+(i%3)*88,14+(i/3)*88,82,82)
	func winner()->int:
		for l in LINES:
			if cells[l[0]]!=0 and cells[l[0]]==cells[l[1]] and cells[l[1]]==cells[l[2]]:return cells[l[0]]
		return 0 if cells.has(0) else 3
	func best(who:int)->int:
		for l in LINES:
			var own:Array=l.filter(func(i):return cells[i]==who)
			var free:Array=l.filter(func(i):return cells[i]==0)
			if own.size()==2 and free.size()==1:return free[0]
		return -1
	func press(p:Vector2)->void:
		if wait>0. or winner()!=0:return
		for i in 9:
			if at(i).has_point(p) and cells[i]==0:
				cells[i]=1
				ring_out("select",1.2)
				wait=.6 if winner()==0 else 1.4
				tell()
				return
	func tell()->void:
		var w:=winner()
		if w==0:return
		said=["","You win this one!","Teddy wins this one","A draw, how polite"][w]
		if w<3:wins[w-1]+=1
	func tick(dt:float)->void:
		if wait<=0.:return
		wait-=dt
		if wait>0.:return
		if winner()!=0:
			round_+=1
			if round_>=3:
				points=wins[0]
				done(1+mini(2,wins[0]))
				return
			cells=[0,0,0,0,0,0,0,0,0]
			said="Round %d of 3"%(round_+1)
			return
		# Teddy blocks and wins when it notices, which is most of the time.
		var pick:=-1
		if rng.randf()<.75:
			pick=best(2)
			if pick<0:pick=best(1)
		if pick<0:
			var free:=range(9).filter(func(i):return cells[i]==0)
			pick=free[rng.randi()%free.size()]
		cells[pick]=2
		ring_out("place",.9)
		tell()
		if winner()!=0:wait=1.4
	func paint()->void:
		for i in 9:
			box(at(i),PAPER if i%2 else BLOOM,16,PINK,3)
			var c:=at(i).get_center()
			if cells[i]==1:
				for k in [-1,1]:shape("drop",c+Vector2(k*17,0),46,Color("#f0718c"),-k*PI*.5)
				dot(c,9,BERRY)
			elif cells[i]==2:shape("star",c,58,Color("#ffcf4f"))
		word("You",Vector2(85,80),18,BERRY,TITLE)
		word(str(wins[0]),Vector2(85,115),34,INK,TITLE)
		word("Teddy",Vector2(515,80),18,Color("#a9742b"),TITLE)
		word(str(wins[1]),Vector2(515,115),34,INK,TITLE)
		word(said,Vector2(85,200) if said.length()<14 else Vector2(300,283),13,MUTED)

class Maze extends Board:
	const COLS := 13
	const ROWS := 6
	const CELL := 44.
	var open:={} # cell -> reachable neighbours
	var trail:Array=[Vector2i.ZERO]
	var level:=0
	func begin()->void:
		open={}
		trail=[Vector2i.ZERO]
		var stack:=[Vector2i.ZERO]
		var seen:={Vector2i.ZERO:true}
		while not stack.is_empty():
			var here:Vector2i=stack[-1]
			var ways:=[Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT].filter(func(d):
				var to:Vector2i=here+d
				return to.x>=0 and to.y>=0 and to.x<COLS and to.y<ROWS and not seen.has(to))
			if ways.is_empty():
				stack.pop_back()
				continue
			var to:Vector2i=here+ways[rng.randi()%ways.size()]
			open.get_or_add(here,[]).append(to)
			open.get_or_add(to,[]).append(here)
			seen[to]=true
			stack.append(to)
	func mid(c:Vector2i)->Vector2:return Vector2(14,13)+(Vector2(c)+Vector2.ONE*.5)*CELL
	func press(p:Vector2)->void:drag(p,Vector2.ZERO)
	func drag(p:Vector2,_by:Vector2)->void:
		var c:=Vector2i(((p-Vector2(14,13))/CELL).floor())
		# Fast fingers skip cells: follow the finger one open step at a time.
		for n in 20:
			var here:Vector2i=trail[-1]
			if c==here:return
			var steps:Array=open[here].filter(func(to):return Vector2(to-c).length()<Vector2(here-c).length() and Vector2(here-c).length()<2.3)
			if steps.is_empty():return
			if trail.size()>1 and trail[-2]==steps[0]:trail.pop_back()
			else:trail.append(steps[0])
			ring_out("select",1.+.01*trail.size())
			if trail[-1]==Vector2i(COLS-1,ROWS-1):
				level+=1
				points+=1
				pop("Biscuits!",Vector2(300,140))
				if level>=3:done(3 if clock<70 else (2 if clock<130 else 1))
				else:begin()
				return
	func paint()->void:
		box(Rect2(4,3,592,284),Color("#bfe0b4"),18)
		for x in COLS:
			for y in ROWS:
				var c:=Vector2i(x,y)
				box(Rect2(mid(c)-Vector2.ONE*18,Vector2.ONE*36),PAPER,9)
				for to in open.get(c,[]):draw_line(mid(c),mid(to),PAPER,36.)
		var line:=PackedVector2Array(trail.map(mid))
		if line.size()>1:draw_polyline(line,Color("#f4a2b4"),12.,true)
		pic(dish("heart_cookies"),mid(Vector2i(COLS-1,ROWS-1)),46)
		pic(dish("rose_tea"),mid(trail[-1]),48)
		for i in 3:shape("heart",Vector2(516+i*18,281),12,BERRY if i<level else Color(1,1,1,.7))

class Swap extends Board:
	const COLS := 9
	const ROWS := 5
	const KINDS := ["dish_cupcake","dish_donut","crop_blueberry","crop_lemon","dish_mochi","crop_carrot"]
	var grid:=[]
	var pick:=Vector2i(-1,-1)
	var moves:=20
	var busy:=0.
	func begin()->void:
		grid=[]
		for i in COLS*ROWS:
			var k:=rng.randi()%6
			while (i%COLS>1 and grid[i-1]==k and grid[i-2]==k) or (i>=COLS*2 and grid[i-COLS]==k and grid[i-COLS*2]==k):k=rng.randi()%6
			grid.append(k)
		if not possible():begin()
	func ix(c:Vector2i)->int:return c.y*COLS+c.x
	func matched()->Dictionary:
		var out:={}
		for i in grid.size():
			for way in [Vector2i.RIGHT,Vector2i.DOWN]:
				var c:=Vector2i(i%COLS,i/COLS)
				var end:Vector2i=c+way*2
				if end.x>=COLS or end.y>=ROWS:continue
				if grid[i]==grid[ix(c+way)] and grid[i]==grid[ix(end)]:
					for k in 3:out[ix(c+way*k)]=true
		return out
	func trade(a:int,b:int)->void:
		var keep=grid[a]
		grid[a]=grid[b]
		grid[b]=keep
	func possible()->bool:return not some_swap().is_empty()
	func some_swap()->Array:
		for i in grid.size():
			for k in [i+1,i+COLS]:
				if k>=grid.size() or (k==i+1 and k%COLS==0):continue
				trade(i,k)
				var good:=not matched().is_empty()
				trade(i,k)
				if good:return [i,k]
		return []
	func at(c:Vector2i)->Vector2:return Vector2(72+c.x*57,33+c.y*56)
	func press(p:Vector2)->void:
		if busy>0.:return
		var c:=Vector2i(((p-Vector2(44,5))/Vector2(57,56)).floor())
		if c.x<0 or c.y<0 or c.x>=COLS or c.y>=ROWS:return
		if pick.x>=0 and absi(pick.x-c.x)+absi(pick.y-c.y)==1:swap(pick,c)
		else:pick=c
	func drag(p:Vector2,_by:Vector2)->void:
		if pick.x<0 or busy>0.:return
		var off:=p-at(pick)
		if off.length()<34:return
		var way:=Vector2i(int(signf(off.x)),0) if absf(off.x)>absf(off.y) else Vector2i(0,int(signf(off.y)))
		var to:=pick+way
		if to.x>=0 and to.y>=0 and to.x<COLS and to.y<ROWS:swap(pick,to)
	func swap(a:Vector2i,b:Vector2i)->void:
		pick=Vector2i(-1,-1)
		trade(ix(a),ix(b))
		if matched().is_empty():
			trade(ix(a),ix(b))
			ring_out("invalid")
			return
		moves-=1
		busy=.28
		ring_out("select",1.2)
	func tick(dt:float)->void:
		if busy<=0.:return
		busy-=dt
		if busy>0.:return
		var gone:=matched()
		if gone.is_empty():
			if moves<=0:done(3 if points>=110 else (2 if points>=70 else 1))
			elif not possible():begin()
			return
		points+=gone.size()
		pop("+%d"%gone.size(),at(Vector2i(gone.keys()[0]%COLS,gone.keys()[0]/COLS)))
		ring_out("place",1.+gone.size()*.05)
		for x in COLS:
			var column:=[]
			for y in ROWS:
				if not gone.has(y*COLS+x):column.append(grid[y*COLS+x])
			while column.size()<ROWS:column.push_front(rng.randi()%6)
			for y in ROWS:grid[y*COLS+x]=column[y]
		busy=.3
	func paint()->void:
		box(Rect2(36,0,528,290),Color("#fbe3ea"),22,PINK,3)
		for i in grid.size():
			var c:=Vector2i(i%COLS,i/COLS)
			box(Rect2(at(c)-Vector2(26,26),Vector2(52,52)),Color.WHITE if (c.x+c.y)%2 else BLOOM,12,BERRY if c==pick else Color.TRANSPARENT,3)
			pic(picture(KINDS[grid[i]]),at(c),46)
		word(str(points),Vector2(18,40),20,BERRY,TITLE)
		word("%d"%moves,Vector2(582,40),20,INK,TITLE)
		word("left",Vector2(582,60),11,MUTED)

class Hop extends Board:
	var pads:Array=[] # x, height, drift
	var who:=Vector2(300,0)
	var rise:=0.
	var on:=0
	var air:=false
	var view:=0.
	func begin()->void:
		pads=[]
		for i in 40:pads.append([300. if i==0 else rng.randf_range(130,470),i*62.,0. if i<2 else rng.randf_range(40,120)*minf(1.6,1.+i*.02)])
	func pad(i:int)->Vector2:return Vector2(clampf(pads[i][0]+sin(clock*1.4+i*1.7)*pads[i][2],60,540),pads[i][1])
	func press(_p:Vector2)->void:
		if air:return
		air=true
		rise=300.
		ring_out("select",1.+on*.02)
	func tick(dt:float)->void:
		if not air:
			who=pad(on)
		else:
			var was:=who.y
			rise-=620.*dt
			who.y+=rise*dt
			for i in [on,on+1]:
				if i>=pads.size():continue
				var p:=pad(i)
				if rise<0. and was>=p.y and who.y<=p.y and absf(p.x-who.x)<50:
					if i>on:
						points+=1
						pop("+1",Vector2(who.x,190-(who.y-view)))
					on=i
					air=false
					ring_out("place",1.+on*.02)
					if on==pads.size()-1:done(3)
			if who.y<pads[on][1]-90:done(3 if points>=16 else (2 if points>=7 else 1))
		view=lerpf(view,pads[on][1],1.-exp(-dt*4.))
	func paint()->void:
		box(Rect2(6,2,588,286),Color("#cfe2f7").lerp(Color("#6b6bb0"),minf(.8,view/2400.)),24)
		for i in 16:shape("star",Vector2(30+(i*131)%560,fposmod(20+(i*77)+view*.2,280)),9,Color(1,1,1,.5))
		for i in range(maxi(0,on-2),mini(pads.size(),on+5)):
			var p:=pad(i)
			var y:=215-(p.y-view)
			if y>-30 and y<300:
				shape("cloud",Vector2(p.x,y+12),112,Color.WHITE)
				dot(Vector2(p.x-12,y+12),2.5,INK)
				dot(Vector2(p.x+12,y+12),2.5,INK)
		pic(picture("thing_dust"),Vector2(who.x,215-(who.y-view)-24),64,0. if not air else rise*.0006)
		word(str(points),Vector2(556,28),26,BERRY,TITLE)

class Stars extends Board:
	const SHAPES := {
		"Teacup":[Vector2(200,90),Vector2(230,200),Vector2(330,200),Vector2(360,90),Vector2(200,90)],
		"Bunny":[Vector2(250,250),Vector2(215,180),Vector2(235,120),Vector2(225,40),Vector2(275,105),Vector2(325,105),Vector2(375,40),Vector2(365,120),Vector2(385,180),Vector2(350,250),Vector2(250,250)],
		"Heart":[Vector2(300,240),Vector2(200,140),Vector2(215,80),Vector2(265,65),Vector2(300,105),Vector2(335,65),Vector2(385,80),Vector2(400,140),Vector2(300,240)],
		"Little house":[Vector2(210,240),Vector2(210,140),Vector2(300,60),Vector2(390,140),Vector2(390,240),Vector2(210,240)],
		"Fish":[Vector2(180,150),Vector2(250,95),Vector2(340,110),Vector2(420,80),Vector2(400,150),Vector2(420,220),Vector2(340,190),Vector2(250,205),Vector2(180,150)],
		"Crown":[Vector2(200,220),Vector2(180,100),Vector2(245,160),Vector2(300,70),Vector2(355,160),Vector2(420,100),Vector2(400,220),Vector2(200,220)]
	}
	var names:=[]
	var step_:=0
	var pen:=Vector2.ZERO
	var level:=0
	var shine:=0.
	func begin()->void:
		names=SHAPES.keys()
		mix_up(names)
	func dots()->Array:return SHAPES[names[level]]
	func press(p:Vector2)->void:drag(p,Vector2.ZERO)
	func drag(p:Vector2,_by:Vector2)->void:
		if shine>0.:return
		pen=p
		if p.distance_to(dots()[step_])<24:
			step_+=1
			ring_out("note",1.+step_*.08)
			if step_==dots().size():
				points+=1
				shine=1.6
				pop(names[level]+"!",Vector2(300,30),Color("#ffe79a"))
	func release(_p:Vector2)->void:pen=Vector2.ZERO
	func tick(dt:float)->void:
		if shine<=0.:return
		shine-=dt
		if shine<=0.:
			step_=0
			pen=Vector2.ZERO
			if level==4:done(3 if clock<75 else (2 if clock<130 else 1))
			else:level+=1
	func paint()->void:
		box(Rect2(6,2,588,286),Color("#3f4a82"),24)
		for i in 40:dot(Vector2(20+(i*137)%560,14+(i*89)%264),1.+(i%3)*.6,Color(1,1,1,.35+.3*sin(clock+i)*(0. if still else 1.)))
		var line:=PackedVector2Array(dots().slice(0,step_))
		if shine>0.:draw_colored_polygon(line.slice(0,-1),Color("#ffe79a",.35))
		if pen!=Vector2.ZERO and step_>0 and shine<=0.:line.append(pen)
		if line.size()>1:draw_polyline(line,Color("#ffe79a"),4.,true)
		for i in dots().size()-1:
			var next:bool=i==step_ or (step_==dots().size()-1 and i==0)
			shape("star",dots()[i],34 if next else 22,Color("#ffe79a") if i<step_ or next else Color("#c9d0f5"))
			if i>=step_:word(str(i+1),dots()[i]+Vector2(20,-14),13,Color.WHITE)
		word("%d of 5"%(level+1),Vector2(550,24),15,Color.WHITE)

class Shells extends Board:
	var order:=[0,1,2] # which shell sits in each place
	var pearl:=0
	var round_:=0
	var swaps:=0
	var pair:=[]
	var k:=0.
	var state:="show"
	var wait:=1.4
	var choice:=-1
	func begin()->void:pearl=rng.randi()%3
	func place(i:int)->Vector2:return Vector2(140+i*160,160)
	func spot(shell:int)->Vector2:
		var i:=order.find(shell)
		if pair.is_empty() or i not in pair:return place(i)
		var to:int=pair[1] if i==pair[0] else pair[0]
		return place(i).lerp(place(to),smoothstep(0.,1.,k))+Vector2(0,sin(PI*k)*(46 if i==pair[0] else -46))
	func tick(dt:float)->void:
		match state:
			"show":
				wait-=dt
				if wait<=0.:
					state="mix"
					swaps=3+round_*2
			"mix":
				if pair.is_empty():
					var a:=rng.randi()%3
					pair=[a,(a+1+rng.randi()%2)%3]
					k=0.
				k+=dt*(1.8+round_*.45)
				if k>=1.:
					var keep=order[pair[0]]
					order[pair[0]]=order[pair[1]]
					order[pair[1]]=keep
					pair=[]
					swaps-=1
					ring_out("select",1.+.05*swaps)
					if swaps<=0:state="ask"
			"told":
				wait-=dt
				if wait<=0.:
					round_+=1
					if round_>=6:done(3 if points>=5 else (2 if points>=3 else 1))
					else:
						state="show"
						wait=1.
						choice=-1
	func press(p:Vector2)->void:
		if state!="ask":return
		for shell in 3:
			if spot(shell).distance_to(p)<66:
				choice=shell
				state="told"
				wait=1.3
				if shell==pearl:
					points+=1
					pop("There it is!",spot(shell)-Vector2(0,80))
					ring_out("place",1.4)
				else:
					pop("Not that one",spot(shell)-Vector2(0,80),MUTED)
					ring_out("invalid")
				return
	func paint()->void:
		box(Rect2(6,2,588,286),Color("#fbe9c8"),24)
		for i in 5:draw_arc(Vector2(60+i*120,300),70,PI,TAU,24,Color("#a9d9e6"),10.,true)
		var seen:=state in ["show","told"]
		dot(spot(pearl)+Vector2(0,30),15,Color("#fffdf7"))
		dot(spot(pearl)+Vector2(-4,25),4,Color.WHITE)
		for shell in 3:
			var lift:=54. if seen and (state=="show" or shell in [pearl,choice]) else 0.
			var p:=spot(shell)-Vector2(0,lift)
			var fan:=PackedVector2Array()
			for i in 25:
				var a:=PI+PI*i/24.
				fan.append(p+Vector2(cos(a)*62,sin(a)*66+34)*(1.+.05*absf(sin(i*1.05))))
			draw_colored_polygon(fan,[Color("#f7a8bc"),Color("#bfa8ea"),Color("#8fd0c0")][shell])
			for i in 5:draw_line(p+Vector2(0,34),p+Vector2(cos(PI+PI*(i+1)/6.)*56,sin(PI+PI*(i+1)/6.)*60+34),Color(1,1,1,.55),4.,true)
		word({"show":"Watch the pearl","mix":"Round and round","ask":"Where is the pearl?","told":""}[state],Vector2(300,26),20,INK,TITLE)
		word("%d found"%points,Vector2(540,270),14,MUTED)
