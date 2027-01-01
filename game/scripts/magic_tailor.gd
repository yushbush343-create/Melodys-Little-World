extends "res://scripts/craft_tailor.gd"
## The secret rooms behind the tiny doors, 21 wands and the glimmers.
## Same rules as town_tailor.gd: metres, "Move" moves, "Seat" is where she sits.
const Magic := preload("res://play/magic_data.gd")

func make(kind:String,id:String)->Node3D:
	if kind not in ["secret","nook","tinydoor","wand","glimmer","magic"] and not (kind=="icon" and has_method("q_"+id)):return super(kind,id)
	start({"Strawberry":"#E9394F","Seeds":"#FFE39A","Leaves":"#6FAE62"})
	on("Stand")
	match kind:
		"secret":
			var room:Dictionary=Magic.ROOMS[id]
			hue=id
			island(room)
			call("secret_floor_"+room.floor)
			here(Vector3(Town.HOUSE.x,0,Town.HOUSE.y),24,1.,func():call("r_"+id))
			for i in Town.TALL.size():deco_at(Magic.DECO[id][0][i%3],Town.TALL[i],i)
			for i in Town.LOW.size():deco_at(Magic.DECO[id][1][i%3],Town.LOW[i],i+3)
		"nook":call("n_"+id)
		"tinydoor":tiny_door(Magic.ROOMS[id].door)
		"wand":wand(Magic.WANDS[id])
		"glimmer":glimmer(int(id))
		"magic":call("b_"+id)
		"icon":call("q_"+id)
	finish()
	for m in piece.find_children("*","MeshInstance3D",true,false):m.layers=1
	return piece

const SWEETS := ["#F28BA6","#FFD35C","#8FC0F5","#9BDDAE","#C9A2E8","#FFB07C"]
func sweet(i:int)->String:return SWEETS[posmod(i,SWEETS.size())]
## n spots round a ring: go(i, place, degrees).
func round_(n:int,r:float,y:float,go:Callable,from:=0.)->void:
	for i in n:
		var a:=from+TAU*i/n
		go.call(i,Vector3(sin(a)*r,y,cos(a)*r),rad_to_deg(a))
## A flat grid over the open floor: go(i, place).
func tiles(step:Vector2,wide:Vector2i,shift:float,go:Callable)->void:
	var n:=0
	for j in range(-wide.y,wide.y+1):
		for i in range(-wide.x,wide.x+1):
			var p:=v3((i+(shift if posmod(j,2)==1 else 0.))*step.x,0,j*step.y)
			if absf(p.x)<6.4 and absf(p.z)<5.5:go.call(n,p)
			n+=1
func slab_(hex:String,shape_:String,p:Vector3,size:Vector2,y:=.012,surface:="Satin",spin:=0.)->void:
	pad(c(hex,surface),shape_,up(p+v3(0,.002),spin),size,y,20)

## Folded paper: seen from both sides.
func paper(hex:String,rows:Array)->void:
	sheet(c(hex,"Satin"),rows,false)
	sheet(c(hex,"Satin"),rows.map(func(r):
		var back:Array=r.duplicate()
		back.reverse()
		return back),false)

# --- twenty floors ----------------------------------------------------------
func secret_floor_cubes()->void:tiles(Vector2(1.3,1.3),Vector2i(5,4),0.,func(i,p):slab_("#FBE7E4" if i%2 else "#F4C6D2","square",p,Vector2(1.16,1.16),.018))
func secret_floor_biscuit()->void:
	tiles(Vector2(1.7,1.4),Vector2i(4,4),.5,func(i,p):
		slab_("#C98F62" if i%2 else "#D9A56E","square",p,Vector2(1.58,1.28),.018)
		for k in 4:blob("#8A5636",p+v3([-.5,.5,-.5,.5][k],.018,[-.38,-.38,.38,.38][k]),Vector3(.07,.012,.07)))
func secret_floor_comb()->void:
	tiles(Vector2(1.36,1.18),Vector2i(5,5),.5,func(i,p):
		cord(c("#F2B33D","Satin"),range(6).map(func(k):return p+v3(sin(k*TAU/6.)*.74,.014,cos(k*TAU/6.)*.74)),.026,true)
		if i%3==0:slab_("#FFC94D","round",p,Vector2(.9,.9),.016,"Shiny"))
func secret_floor_parquet()->void:tiles(Vector2(1.2,.6),Vector2i(5,9),.5,func(i,p):slab_(["#F2CDBA","#F7DCD0","#EBC0AE"][i%3],"square",p,Vector2(1.14,.55),.014))
func secret_floor_quilt()->void:
	tiles(Vector2(1.5,1.5),Vector2i(4,3),0.,func(i,p):
		slab_(tone(sweet(i*5),.45),"square",p,Vector2(1.42,1.42),.026,"Soft")
		if i%2:emb(["button","heart","daisy","star"][(i/2)%4],p+v3(0,.04),.42,Vector3(-90,0,0)))
func secret_floor_page()->void:
	for j in 13:rod("#BFD4F2",v3(-6.2,.010,-4.9+j*.82),v3(6.2,.010,-4.9+j*.82),.011)
	rod("#F28BA6",v3(-5.0,.012,-5.2),v3(-5.0,.012,5.2),.014)
	for i in 5:emb(["star","heart","crown","key","rose"][i],v3(-5.7,.03,-4.0+i*2.),.40,Vector3(-90,0,0))
func secret_floor_rails()->void:
	for i in 17:box("#6A5A9A",v3(-6.2+i*.78,.0,3.6),Vector3(.24,.05,1.5),"Satin")
	for k in [-1.,1.]:rod("#F2D58A",v3(-6.5,.06,3.6+k*.48),v3(6.5,.06,3.6+k*.48),.035,"Gold")
	tiles(Vector2(1.5,1.5),Vector2i(4,3),.5,func(i,p):
		if p.z<2.4:emb("star" if i%3 else "crescent",p+v3(0,.02),.22+.06*(i%3),Vector3(-90,0,i*40)))
func secret_floor_planks()->void:
	for j in 12:
		box(["#CFA06E","#D9AE7E","#C6935F"][j%3],v3(0,-.005,-5.0+j*.9),Vector3(13.0,.03,.84))
		for k in 3:blob("#8A5F42",v3(-5.+k*5.+.6*(j%3),.012,-5.0+j*.9),Vector3(.05,.01,.05))
func secret_floor_sand()->void:
	for j in 8:cord(c("#EBD3A4"),range(40).map(func(i):return v3(-6.3+i*.323,.010,-4.6+j*1.25+.16*sin(i*.55+j))),.026)
	dots(26,Vector2(6.,5.),func(i,p):emb(["starfish","shell","shell"][i%3],p+v3(0,.02),.26+.05*(i%3),Vector3(-90,0,i*50)))
func secret_floor_rings()->void:
	for i in 8:cord(c("#B07F50"),range(72).map(func(k):
		var a=TAU*k/72.
		return v3(sin(a)*(.8+i*.72)*(1.+.02*sin(a*7.+i)),.010,cos(a)*(.7+i*.62))),.022+.008*(i%2),true)
	dots(12,Vector2(6.,5.),func(i,p):leaf(c(["#8FC97A","#F2C14E","#E98A4E"][i%3]),X(p+v3(0,.03),Vector3(-80,i*70,0)),.34))
func secret_floor_ripples()->void:
	dots(11,Vector2(5.4,4.6),func(i,p):
		slab_("#A9DDF7","round",p,Vector2(1.5,1.5),.016,"Shiny")
		for k in 2:cord(c("#FFFFFF","Glow"),ring(.55+.32*k,36).map(func(q):return q+p+v3(0,.022)),.011,true))
func secret_floor_burrow()->void:
	slab_("#F28BA6","scallop",v3(.6,0,1.0),Vector2(6.4,5.6),.020,"Soft")
	slab_("#FFF3E0","scallop",v3(.6,.016,1.0),Vector2(5.4,4.6),.016,"Soft")
	round_(12,2.0,.05,func(i,p,a):emb("daisy" if i%2 else "bunny",p+v3(.6,0,1.0),.42,Vector3(-90,0,-a)))
	dots(18,Vector2(6.2,5.2),func(i,p):blob("#A97D52",p,Vector3(.16,.04,.13)))
func secret_floor_ice()->void:
	dots(13,Vector2(5.8,4.9),func(i,p):
		slab_(["#C9E8FA","#D9F7EC","#DCD6FA"][i%3],"square",p,Vector2(1.5+.3*(i%3),1.3),.016,"Shiny",i*33.)
		if i%2:emb("snowflake",p+v3(0,.03),.44,Vector3(-90,0,i*25)))
func secret_floor_cobble()->void:tiles(Vector2(.86,.74),Vector2i(8,8),.5,func(i,p):slab_(["#E6B4A4","#EDC6B6","#DBA394"][i%3],"round",p,Vector2(.80,.68),.030,"Soft"))
func secret_floor_tatami()->void:
	for k in 8:
		var p:=v3([-4.7,-1.55,1.55,4.7][k%4],0,[-2.6,2.6][k/4])
		slab_("#D7DBA0","square",p,Vector2(3.0,5.0),.016,"Soft")
		for s in [-1.,1.]:box("#6E9A52",p+v3(s*1.42,.012),Vector3(.13,.016,4.9),"Satin")
		for i in 9:rod("#C5CB8B",p+v3(-1.3,.017,-2.1+i*.52),p+v3(1.3,.017,-2.1+i*.52),.008)
func secret_floor_cloud()->void:dots(46,Vector2(6.3,5.5),func(i,p):
	if p.distance_to(v3(.4,0,1.))>2.:blob(["#EEF1FC","#D9DDF6","#F8D9E6"][i%3],p+v3(0,-.05),Vector3(1.5,.24,1.3),"Fluff"))
func secret_floor_stars()->void:dots(30,Vector2(6.1,5.2),func(i,p):
	emb(["star","star","crescent","heart"][i%4],p+v3(0,.02),.24+.10*(i%3),Vector3(-90,0,i*44))
	if i%5==0:cord(c(sweet(i),"Glow"),ring(.42,26).map(func(q):return q+p+v3(0,.012)),.014,true))
func secret_floor_keys()->void:
	for i in 16:slab_("#FFFDF8","square",v3(-6.+i*.8,0,4.0),Vector2(.74,2.2),.030,"Shiny")
	for i in 15:
		if i%7 not in [2,6]:box("#5A3F50",v3(-5.6+i*.8,.05,3.5),Vector3(.40,.08,1.2),"Shiny")
	for j in 5:rod("#E9B9A0",v3(-6.2,.010,-2.4+j*.5),v3(6.2,.010,-2.4+j*.5),.010,"Gold")
	for i in 10:emb("note" if i%3 else "heart",v3(-5.4+i*1.2,.03,-2.2+.5*((i*3)%5)),.34,Vector3(-90,0,0))
func secret_floor_tummy()->void:
	for j in 8:cord(c("#FFD3DA","Satin"),range(30).map(func(i):return v3(-6.2+i*.428,.006+.05*sin(PI*i/29.),-4.4+j*1.2+.25*sin(PI*i/29.))),.10)
	dots(9,Vector2(5.6,4.6),func(i,p):slab_("#A9DDF7","cloud",p+v3(0,.05),Vector2(.9,.6),.02,"Shiny",i*40.))
func secret_floor_craters()->void:dots(15,Vector2(5.9,5.0),func(i,p):
	var r:float=.34+.13*(i%4)
	slab_("#DCCB94","round",p,Vector2(r*2.,r*2.),.010,"Soft")
	cord(c("#FFF4D0"),ring(r,30).map(func(q):return q+p+v3(0,.012)),.05,true))

# --- what stands around ------------------------------------------------------
func cube(hex:String,p:Vector3,s:float,turn_:=0.)->void:box(hex,p+v3(0,s*.5),Vector3.ONE*s,"Soft",Vector3(0,turn_,0))
func d_sugarstack()->void:
	for k in 6:cube(A if k%2 else tone(B,.35),v3([-.24,.24,0,-.06,.05,0][k],[0,0,.46,.92,1.38,1.78][k],[.05,-.04,0,.03,0,.02][k]),[.46,.46,.46,.46,.40,.30][k],k*17.)
	emb("heart",v3(0,1.15,.25),.24)
	emb("cherries",v3(0,2.20),.34)
func d_cubes()->void:
	for k in 4:cube(A if k%2==0 else B,v3([-.2,.18,0,.30][k],[0,0,.26,0][k],[0,.05,.02,.34][k]),.26,k*23.)
	grin(v3(0,.40,.16),.20)
func d_macaron()->void:
	for k in 3:
		put(X(v3([0,.02,-.02][k],.17+.30*k),Vector3(0,k*30,[0,4,-5][k])),func():
			for s in [-1.,1.]:put(X(V,Vector3(0,0,0 if s>0 else 180)),func():dome([A,B,tone(A,.3)][k],v3(0,.035),.26,.11,"Satin"))
			tube("#FFF9F2",v3(0,-.035),.235,.07)
			for i in 14:blob([A,B,tone(A,.3)][k],Vector3(sin(i*TAU/14.)*.25,.035 if i%2 else -.035,cos(i*TAU/14.)*.25),Vector3.ONE*.045,"Fluff"))
	grin(v3(.02,.47,.26),.22)
func d_gingertree()->void:
	for k in 4:
		pad(c("#C98F62" if k%2 else "#B87B4E"),"star",up(v3(0,.18+.42*k),k*20.),Vector2(1.35-.28*k,1.35-.28*k),.13,40,true)
		cord(c("#FFFFFF","Satin"),outline("star",50).map(func(q):return Vector3(q.x*(1.30-.28*k),.27+.42*k,q.y*(1.30-.28*k)).rotated(Vector3.UP,-deg_to_rad(k*20.))),.022,true)
		round_(5,.50-.09*k,.32+.42*k,func(i,p,_a):blob(sweet(i+k),p,Vector3.ONE*.10,"Candy"),k)
	emb("star",v3(0,1.96),.42)
func d_cane()->void:
	for k in 2:
		var line:=smooth([v3(0,0),v3(0,1.1),v3(0,1.6),v3(.16,1.86),v3(.40,1.78),v3(.46,1.52)],8)
		put(X(v3(-.12+.24*k,0,.08*k),Vector3(0,180*k,-8+16*k)),func():
			for i in line.size()-1:rod(A if i%4<2 else B,line[i],line[i+1],.085,"Candy"))
	bow(c("#7CC08A","Satin"),X(v3(0,.95,.16)),.55)
func d_combwall()->void:
	for k in 7:
		var p:=v3([0,-.42,.42,0,-.42,.42,0][k],[.42,.66,.66,.90,1.14,1.14,1.38][k]+.04,-.04*(k%2))
		put(X(p),func():
			pad(c(A if k%2 else B,"Satin"),"round",X(V),Vector2(.50,.50),.12,6,true)
			pad(c("#F2A52E","Shiny"),"round",X(v3(0,0,.07)),Vector2(.34,.34),.07,6))
	cord(c("#F2A52E","Shiny"),[v3(.42,.60,.14),v3(.42,.30,.15),v3(.42,.24,.15)],[.03,.035,.05])
	for k in 2:emb("bee",v3(-.25+.55*k,1.62+.16*k,.12),.34)
	tube("#8A5636",V,.30,.14)
func d_honeypots()->void:
	for k in 2:emb("honeypot",v3(-.17+.36*k,.24-.05*k,.06*k),.52-.10*k)
	emb("bee",v3(.06,.62,.05),.24)
func d_pins()->void:
	dome("#FFF1E6",V,.34,.34,"Soft",8)
	for k in 5:
		var p:=v3(-.5+.25*k,1.2+.22*((k*2)%3),.06*(k%2))
		rod("#DCE4EE",v3(-.12+.06*k,.25),p,.018,"Silver")
		blob([A,B,"#FFD35C"][k%3],p,Vector3.ONE*.24,"Pearl")
	grin(v3(0,.18,.34),.26)
func thread(hex:String,p:Vector3,r:float,h:float)->void:
	for s in [0.,1.]:tube("#E6C49A",p+v3(0,s*(h-.05)),r*1.18,.07)
	tube(hex,p+v3(0,.05),r,h-.08,"Satin")
	for i in 7:cord(c(tone(hex,-.09 if i%2 else .12),"Satin"),ring(r*1.02,26).map(func(q):return q+p+v3(.0,.09+(h-.16)*i/6.)),.014,true)
func d_spooltower()->void:
	for k in 3:thread([A,B,"#FFD35C"][k],v3([0,.03,-.02][k],.56*k),.30-.05*k,.56)
	cord(c(B,"Satin"),smooth([v3(.24,1.5,.1),v3(.5,1.1,.2),v3(.34,.5,.3),v3(.62,.02,.3)]),.014)
	emb("bobbin",v3(0,1.90),.36)
func d_buttons()->void:
	for k in 4:emb("button",v3([-.18,.16,.02,.1][k],[.05,.05,.13,.25][k],[.05,0,.1,-.14][k]),.42,Vector3(-90 if k<3 else -20,0,k*30))
func d_papertree()->void:
	rod("#E6D3AE",V,v3(0,.7),.05)
	for k in 3:
		for s in 4:
			var h:=.62-.12*k
			sheet(c(A if s%2 else tone(A,.2)),[[v3(0,.45+.42*k+h),v3(0,.45+.42*k+h)],[Vector3(sin(s*PI*.5),0,cos(s*PI*.5))*(.55-.13*k)+v3(0,.42+.42*k),Vector3(sin((s+1)*PI*.5),0,cos((s+1)*PI*.5))*(.55-.13*k)+v3(0,.42+.42*k)]],false)
	emb("heart",v3(0,1.98),.28)
	slab_("#FFFDF6","square",V,Vector2(.9,.9),.03)
func d_papercloud()->void:
	rod("#E6D3AE",V,v3(0,.34),.016)
	pad(c(A,"Satin"),"cloud",X(v3(0,.46)),Vector2(.78,.46),.07,40,true)
	grin(v3(0,.46,.08),.24)
	for k in 3:emb("drop" if k%2 else "star",v3(-.2+.2*k,.16,.02),.14)
func d_starpole()->void:
	lathe(B,[0,0,.22,0,.24,.06,.08,.14,.045,.3,.04,1.5,0,1.52],"Satin")
	put(X(v3(0,1.72),Vector3(0,0,12)),func():
		pad(c(A,"Glow"),"star",X(V),Vector2(.62,.62),.11,50,true)
		grin(v3(0,-.01,.11),.26))
	for k in 3:
		rod("#F2D58A",v3(-.2+.2*k,1.44),v3(-.2+.2*k,1.10-.14*(k%2)),.008,"Gold")
		emb(["heart","crescent","star"][k],v3(-.2+.2*k,1.02-.14*(k%2)),.17)
func d_letterpile()->void:
	for k in 9:
		put(X(v3(.05*sin(k*2.),.05+.15*k,.04*cos(k*3.)),Vector3(0,k*27,0)),func():
			box(A if k%2 else tone(B,.5),V,Vector3(.78,.10,.56))
			cord(c("#E0566A","Satin"),[v3(-.35,.055,-.24),v3(0,.056,.06),v3(.35,.055,-.24)],.012))
	emb("letter",v3(0,1.58),.50,Vector3(0,0,-8))
func d_roots()->void:
	for k in 5:
		var a:=k*TAU/5.
		cord(c(A),smooth([v3(sin(a)*.10,1.9,cos(a)*.10),v3(sin(a+.3)*.22,1.1,cos(a+.3)*.18),v3(sin(a)*.20,.4,cos(a)*.2),v3(sin(a)*.62,.03,cos(a)*.55)],6),[.13,.10,.05])
	for k in 7:leaf(c(B),X(v3(.24*sin(k*2.4),1.9+.05*(k%3),.24*cos(k*2.4)),Vector3(30,k*51,20)),.34)
	emb("toadstool",v3(.34,.20,.34),.30)
	emb("snail",v3(-.05,.95,.26),.26)
func d_dropstem()->void:
	for k in 3:
		var p:=v3(-.34+.34*k,[1.2,1.75,.95][k],.08*(k%2))
		cord(c("#FFFFFF","Glass"),smooth([v3(-.1+.1*k,0),v3(-.2+.2*k,.5),p]),.035)
		pad(c([A,B,A][k],"Shiny"),"drop",X(p+v3(0,.16)),Vector2(.48,.58),.20,40,true)
		blob("#FFFFFF",p+v3(-.07,.14,.20),Vector3(.08,.12,.03),"Glow")
	grin(v3(0,1.84,.20),.24)
func carrot_(p:Vector3,h:float,spin:=V)->void:
	put(X(p,spin),func():
		lathe(A,[0,0,h*.08,h*.06,h*.17,h*.55,h*.21,h*.88,h*.12,h,0,h*1.01],"Satin")
		for i in 4:cord(c(tone(A,-.14)),ring(h*(.10+.035*i),14).slice(0,5).map(func(q):return q+v3(0,h*(.25+.17*i))),h*.010)
		for i in 5:leaf(c(B),X(v3(0,h*.98),Vector3(-20,i*72,0)),h*.45))
func d_carrots()->void:
	carrot_(v3(0,0),1.25)
	carrot_(v3(-.36,0,.10),.85,Vector3(0,40,9))
	carrot_(v3(.35,0,.06),.95,Vector3(0,80,-8))
	grin(v3(0,.78,.25),.30)
func d_carrotbox()->void:
	for k in 2:box("#D9A66A",v3(0,.10+.15*k),Vector3(.74,.12,.48))
	for k in 4:carrot_(v3(-.24+.16*k,.20,.02*(k%2)),.42,Vector3(0,k*50,-14+9*k))
func d_icespire()->void:
	for k in 5:put(X(v3([0,-.28,.3,-.1,.16][k],0,[0,.06,.02,.24,-.2][k]),Vector3(0,k*40,[0,9,-10,5,-4][k])),func():turn(c(A if k%2 else B,"Glass"),v2([0,0,.20,0,.16,[1.3,.8,.9,.45,1.][k],0,[1.9,1.2,1.3,.7,1.5][k]]),6))
	emb("snowflake",v3(0,1.95,.05),.42)
func jar_(p:Vector3,hex:String,s:float)->void:
	put(X(p,V,s),func():
		lathe(hex,[0,.02,.15,.02,.17,.06,.17,.26,0,.28],"Shiny")
		lathe("#FFFFFF",[.0,0,.17,0,.19,.05,.19,.30,.14,.36],"Glass")
		dome("#FFF3E0",v3(0,.36),.20,.10,"Soft",9)
		pad(c("#FFFBF2"),"heart",X(v3(0,.17,.185)),Vector2(.17,.16),.014))
func d_jamshelf()->void:
	for k in [-1.,1.]:box(B,v3(k*.62,.95),Vector3(.10,1.9,.42))
	for j in 3:
		box(tone(B,.15),v3(0,.28+.60*j),Vector3(1.24,.08,.42))
		for i in 3:jar_(v3(-.38+.38*i,.32+.60*j,.02),[A,"#F2A65A","#C9A2E8"][(i+j)%3],.92)
	emb("strawberry",v3(0,2.02,.10),.44)
func d_jars()->void:
	for k in 3:jar_(v3(-.22+.22*k,0,.14*(k%2)),[A,"#F2A65A",B][k],1.)
func d_screen()->void:
	for k in 3:
		put(X(v3(-.60+.60*k,.95,.10*(k%2)),Vector3(0,[18,-18,18][k],0)),func():
			box(A,V,Vector3(.58,1.8,.03))
			for x in [-.28,0.,.28]:box(B,v3(x,0,.02),Vector3(.035,1.84,.05))
			for j in 5:box(B,v3(0,-.9+.45*j,.02),Vector3(.60,.035,.05))
			emb(["blossom","bird","blossom"][k],v3(0,.24,.05),.34))
func crane_(p:Vector3,hex:String,s:float,turn_:=0.)->void:
	put(X(p,Vector3(0,turn_,0),s),func():
		var q:=c(hex,"Satin")
		var d:=c(tone(hex,-.08),"Satin")
		for k in [-1.,1.]: # folded body, then a wing in two planes
			sheet(q,[[v3(0,.02,-.5),v3(0,.02,-.5)],[v3(0,.42,0),v3(k*.22,.14,0)],[v3(0,.02,.5),v3(0,.02,.5)]],false)
			sheet(d,[[v3(0,.02,-.5),v3(0,.02,-.5)],[v3(k*.22,.14,0),v3(0,.0,0)],[v3(0,.02,.5),v3(0,.02,.5)]],false)
			sheet(q,[[v3(k*.08,.28,-.24),v3(k*.08,.28,.24)],[v3(k*.62,.56,-.12),v3(k*.62,.56,.12)],[v3(k*1.05,.50,-.02),v3(k*1.05,.50,0)]],false)
			sheet(d,[[v3(k*.08,.27,.24),v3(k*.08,.27,-.24)],[v3(k*.62,.55,.12),v3(k*.62,.55,-.12)],[v3(k*1.05,.49,0),v3(k*1.05,.49,-.02)]],false)
			for m in [-1.,1.]:sheet(q if m>0 else d,[[v3(0,.04,.34),v3(k*.07,.10,.32)],[v3(0,.62,.72),v3(k*.03,.64,.70)],[v3(0,.50,.98),v3(0,.52,.97)]] if m>0 else [[v3(k*.07,.10,-.30),v3(0,.04,-.34)],[v3(k*.02,.60,-.86),v3(0,.60,-.88)]],false)
		for k in [-1.,1.]:blob("#5A3440",v3(k*.035,.60,.76),Vector3.ONE*.05,"Shiny"))
func d_cranes()->void:
	for k in 3:crane_(v3([-.26,.24,0][k],.02,[0,.05,.34][k]),[A,B,"#FFE08A"][k],.34,k*50.-30.)
func d_cloudtower()->void:
	round_(7,.34,.10,func(_i,p,_a):blob(A,p,Vector3.ONE*.42,"Fluff"))
	tube(A,V,.28,1.4,"Satin",.24)
	round_(8,.26,1.42,func(_i,p,_a):box(A,p,Vector3(.13,.18,.12),"Satin",Vector3(0,rad_to_deg(atan2(p.x,p.z)),0)))
	spire(B,v3(0,1.46),.25,.62,"Satin",8)
	emb("star",v3(0,2.18),.28)
	pane(v3(0,.95,.26),Vector2(.20,.26),0.,"heart")
	grin(v3(0,.55,.28),.26)
func d_rockets()->void:
	for k in 3:
		put(X(v3(-.34+.34*k,0,.1*(k%2)),Vector3(0,0,8-8*k)),func():
			rod("#E6C49A",V,v3(0,1.0),.025)
			tube([A,B,"#C9A2E8"][k],v3(0,.72),.13,.62,"Satin")
			for i in 3:cord(c("#FFF9F2","Satin"),ring(.133,24).map(func(q):return q+v3(0,.84+.18*i)),.014,true)
			spire("#F2C14E",v3(0,1.34),.16,.32,"Gold")
			cord(c("#F2D58A","Glow"),smooth([v3(0,.72),v3(.06,.60,.06),v3(-.03,.50,.08)]),.014))
	emb("star",v3(0,1.10,.15),.20)
func d_powders()->void:
	for k in 3:
		tube("#8A5A4A",v3(-.24+.24*k,0,.12*(k%2)),.13,.20,"Soft",.15)
		dome([A,B,"#F2C14E"][k],v3(-.24+.24*k,.19,.12*(k%2)),.135,.14,"Glow")
func d_cylinder()->void:
	for k in [-1.,1.]:box(B,v3(k*.50,.45),Vector3(.10,.9,.34))
	put(X(v3(0,.80),Vector3(0,0,90)),func():
		tube(A,v3(0,-.44),.34,.88,"Gold")
		for j in 6:round_(9,.35,-.36+.145*j,func(i,p,_a):
			if (i*3+j*2)%4:blob("#FFF1C2",p,Vector3.ONE*.045,"Gold"),j*.5))
	emb("note",v3(0,1.42),.44)
func gear_(hex:String,p:Vector3,r:float,spin:=V)->void:
	put(X(p,spin),func():
		pad(c(hex,"Gold"),"scallop",X(V),Vector2(r*2.,r*2.),r*.20,64,true)
		cord(c(tone(hex,.3),"Gold"),rim(r*.62,30,r*.20),r*.06,true)
		blob("#FFF1C2",v3(0,0,r*.20),Vector3.ONE*r*.36,"Shiny"))
func d_gears()->void:
	gear_(A,v3(-.12,.26,0),.26)
	gear_(B,v3(.25,.17,.06),.17,Vector3(0,14,0))
	gear_("#FFD35C",v3(.06,.58,.02),.13)
func d_ribs()->void:
	for k in 3:cord(c(A,"Satin"),smooth([v3(-.62,0,-.3+.3*k),v3(-.60,1.0,-.3+.3*k),v3(0,1.75,-.3+.3*k),v3(.60,1.0,-.3+.3*k),v3(.62,0,-.3+.3*k)],8),[.10,.09,.06])
	bulbs(v3(-.5,1.5,.02),v3(.5,1.5,.02),4,.12)
func d_moonrocks()->void:
	for k in 3:
		blob(A if k%2 else tone(A,.2),v3(-.22+.24*k,.13,.12*(k%2)),Vector3(.38,.30,.34))
		blob(tone(A,-.14),v3(-.22+.24*k,.25,.12*(k%2)+.08),Vector3(.11,.04,.10))
	emb("star",v3(.02,.44),.24)

# --- twenty centerpieces, about three metres wide ------------------------------
func r_sugarbowl()->void:
	A="#F7B8C8"
	lathe("#FFFFFF",[0,0,.70,0,.80,.10,1.30,.50,1.55,1.20,1.45,1.85,1.52,1.95,1.38,1.98,1.30,1.84,0,1.80],"Porcelain",12,.03)
	for k in [-1.,1.]:cord(c("#F7B8C8","Porcelain"),smooth([v3(k*1.40,1.60),v3(k*2.0,1.66),v3(k*2.05,1.0),v3(k*1.46,.86)],8),.11)
	round_(11,1.53,1.20,func(i,p,a):emb(["rose","heart","blossom"][i%3],p,.36,Vector3(0,a,0)))
	cord(c("#EDC062","Gold"),ring(1.50,60).map(func(q):return q+v3(0,1.93)),.045,true)
	for k in 9:cube(["#FFFFFF","#FFE3EC"][k%2],v3(.75*sin(k*2.4)*sqrt(k/9.),1.80+.16*(k%3),.75*cos(k*2.4)*sqrt(k/9.)),.52,k*31.)
	put(X(v3(.5,2.5,.1),Vector3(0,0,-24)),func():
		dome("#FFFFFF",V,1.05,.62,"Porcelain",12)
		blob("#F7B8C8",v3(0,.74),Vector3.ONE*.34,"Porcelain")
		cord(c("#EDC062","Gold"),ring(1.04,50),.04,true))
	grin(v3(0,1.18,1.55),.90)
func r_gingerhearth()->void:
	A="#F2A65A"
	box("#C98F62",v3(0,1.1),Vector3(2.9,2.2,1.5))
	for k in [-1.,1.]:put(X(v3(k*.80,2.55),Vector3(0,0,-k*38)),func():
		box("#8A5636",V,Vector3(2.1,.20,1.9))
		for i in 6:blob(sweet(i),v3(-.8+.32*i,.12,.72),Vector3(.24,.20,.24),"Candy"))
	cord(c("#FFFFFF","Satin"),range(25).map(func(i):return v3(-1.5+i*.125,1.98-.13*absf(sin(i*.9)),.79)),.07)
	pad(c("#4A2A22"),"round",X(v3(0,.80,.76)),Vector2(1.5,1.5),.03)
	for k in 9:
		var a:=PI*k/8.
		box("#FFF1DC" if k%2 else "#F0718F",v3(cos(a)*.84,.80+sin(a)*.84,.80),Vector3(.26,.30,.16),"Candy",Vector3(0,0,rad_to_deg(a)-90))
	for k in 5:petal(c(["#FF9A3D","#FFD35C","#F0566F"][k%3],"Glow"),X(v3(-.42+.21*k,.30,.84+.02*k)),.34,[.5,.8,1.,.7,.5][k],.2,.5)
	for k in 2:rod("#8A5636",v3(-.6,.20+.1*k,.90),v3(.6,.28-.1*k,.96),.09)
	for k in 4:emb(["cookie","candy","bun","cookie"][k],v3(-1.05+.7*k,1.72,.84),.34)
	tube("#C98F62",v3(.85,2.6,-.2),.26,1.0)
	puff_smoke(v3(.85,3.7,-.2),"#FFE3EC")
	round_(2,0.,0.,func(i,_p,_a):put(X(v3([-1.15,1.15][i],0,1.1)),func(): # two gingerbread guards
		blob("#D99A5B",v3(0,.34),Vector3(.44,.56,.22))
		blob("#D99A5B",v3(0,.80),Vector3(.50,.46,.24))
		for s in [-1.,1.]:cord(c("#D99A5B"),[v3(s*.14,.46),v3(s*.36,.56+.2*i)],.09)
		grin(v3(0,.80,.12),.34)
		bow(c("#F0566F","Satin"),X(v3(0,.58,.14)),.22)))
func r_honeyhall()->void:
	A="#F2B33D"
	for k in 6:
		var r:float=[1.25,1.52,1.55,1.35,1.0,.55][k]
		cord(c("#F2B33D" if k%2 else "#FFC94D","Satin"),ring(r,50).map(func(q):return q+v3(0,.30+.48*k)),.30,true,14)
	for k in 6:tube("#FFD98A",v3(0,.06+.48*k),[1.2,1.48,1.5,1.3,.95,.5][k],.5)
	blob("#F2B33D",v3(0,3.0),Vector3(.5,.5,.5),"Satin")
	pad(c("#5A3420"),"round",X(v3(0,1.05,1.80)),Vector2(.9,1.0),.03)
	cord(c("#FFF1C2","Satin"),rim(.50,36).map(func(q):return q+v3(0,1.05,1.82)),.07,true)
	emb("bee",v3(0,1.0,1.92),.56)
	for k in 4:cord(c("#F2A52E","Shiny"),smooth([v3(-.9+.6*k,2.5-.2*absf(k-1.5),1.0),v3(-.95+.62*k,1.9,1.6),v3(-.95+.62*k,1.2+.25*(k%2),1.72)]),[.08,.06,.12])
	round_(5,2.0,1.6,func(i,p,a):emb("bee",p+v3(0,.5*(i%3)),.36,Vector3(0,a+60,0)),.4)
	for k in [-1.,1.]:emb("daisy",v3(k*1.1,2.2,1.05),.50)
func r_dollhouse()->void:
	A="#F0718F"
	box("#FFE3EC",v3(0,1.3,-.2),Vector3(3.0,2.6,.9))
	for f in 2:
		for s in 3:
			var p:=v3(-.95+.95*s,.66+1.26*f,.28)
			box(tone(sweet(f*3+s),.45),p,Vector3(.88,1.10,.06))
			for e in [-1.,1.]:box("#FFFFFF",p+v3(0,e*.58,.14),Vector3(.98,.07,.42),"Satin")
			emb([["teacup","heart","note"],["crescent","star","bear"]][f][s],p+v3(0,.10,.14),.44)
			box(sweet(s+f+2),p+v3(0,-.38,.16),Vector3(.50,.24,.26),"Satin")
	for s in [-1.,1.]:put(X(v3(s*.82,3.05,-.1),Vector3(0,0,-s*34)),func():
		box("#F0718F",V,Vector3(2.05,.14,1.3),"Satin")
		for i in 6:blob("#FFFFFF",v3(-.9+.36*i,-.02,.66),Vector3.ONE*.17,"Satin"))
	pane(v3(0,2.95,.34),Vector2(.44,.44),0.,"heart")
	put(X(v3(0,0,1.05),V,.28),func(): # and in front of it, a dollhouse
		box("#FFE3EC",v3(0,1.0),Vector3(2.4,2.0,1.2))
		for s in [-1.,1.]:box("#F0718F",v3(s*.68,2.35),Vector3(1.8,.16,1.5),"Satin",Vector3(0,0,-s*36))
		pane(v3(0,1.2,.62),Vector2(.8,.8)))
	bow(c("#F0718F","Satin"),X(v3(0,3.78,.2)),.9)
func r_buttonbox()->void:
	A="#C9A2E8"
	box("#C9A2E8",v3(0,.62),Vector3(3.0,1.24,2.0),"Satin")
	for k in 7:emb("button",v3(-1.2+.4*k,.62+.14*(k%2),1.04),.40)
	for k in 30:put(X(v3(1.2*sin(k*2.4)*sqrt(k/30.),1.26+.5*(1.-sqrt(k/30.)),.75*cos(k*2.4)*sqrt(k/30.)),Vector3(-70+25*(k%3),k*37,0),.50+.08*(k%3)),func():button_(sweet(k)))
	put(X(v3(0,1.30,-1.0),Vector3(-70,0,0)),func():
		box("#B98BC0",v3(0,1.0),Vector3(3.0,2.0,.16),"Satin")
		emb("bobbin",v3(0,1.0,.14),.9))
	thread("#F28BA6",v3(1.5,0,1.1),.26,.7)
	rod("#DCE4EE",v3(-1.7,.0,1.2),v3(-1.3,2.3,.9),.035,"Silver")
	cord(c("#F28BA6","Satin"),smooth([v3(-1.32,2.2,.92),v3(-.7,1.7,1.3),v3(.4,1.35,1.3),v3(1.4,.6,1.3)],8),.025)
	grin(v3(0,.98,1.03),.50)
func button_(hex:String)->void:
	pad(c(hex,"Candy"),"round",X(V),Vector2(1,1),.13,36,true)
	cord(c(tone(hex,.25),"Candy"),rim(.42,30,.10),.055,true)
	for k in 4:blob(tone(hex,-.35),v3([-.12,.12,-.12,.12][k],[-.12,-.12,.12,.12][k],.13),Vector3(.12,.12,.03))
func r_popup()->void:
	A="#F7B8C8"
	for s in [-1.,1.]: # the open book
		box("#8E7BE0",v3(s*.95,.05,.2),Vector3(1.9,.10,2.6),"Satin")
		for k in 3:sheet(c("#FFF8E6" if k%2==0 else "#F2E2C4"),[range(9).map(func(i):return v3(s*i*.225,.14+.05*k+.16*sin(PI*i/8.),-1.0)),range(9).map(func(i):return v3(s*i*.225,.14+.05*k+.16*sin(PI*i/8.),1.4))] if s>0 else [range(9).map(func(i):return v3(s*i*.225,.14+.05*k+.16*sin(PI*i/8.),1.4)),range(9).map(func(i):return v3(s*i*.225,.14+.05*k+.16*sin(PI*i/8.),-1.0))],false)
	for k in 5: # a castle cut from card
		var x:float=[0.,-.72,.72,-1.25,1.25][k]
		var h:float=[2.5,1.9,1.9,1.3,1.3][k]
		var z:=-.5+.22*(k/2)
		box(["#F7B8C8","#BFE3FA","#BFE3FA","#FFE8A8","#FFE8A8"][k],v3(x,.3+h*.5,z),Vector3(.62,h,.05))
		sheet(c(["#8E7BE0","#F0718F","#F0718F","#9BCB6A","#9BCB6A"][k]),[[v3(x,.95+h,z+.03),v3(x,.95+h,z+.03)],[v3(x-.42,.28+h,z+.03),v3(x+.42,.28+h,z+.03)]],false)
		sheet(c("#E9D9F7"),[[v3(x,.95+h,z-.03),v3(x,.95+h,z-.03)],[v3(x+.42,.28+h,z-.03),v3(x-.42,.28+h,z-.03)]],false)
		for j in 2:pane(v3(x,.3+h*(.45+.32*j),z+.04),Vector2(.20,.28))
		emb("star",v3(x,1.02+h,z),.20)
	door(v3(0,.30,-.44),Vector2(.44,.72),"#F0718F","crown")
	for k in 4:put(X(v3(-1.3+.86*k,.36,.55+.1*(k%2)),Vector3(-12,0,0)),func():
		rod("#E6D3AE",V,v3(0,.34),.016)
		emb(["rose","bunny","dragon","blossom"][k],v3(0,.50),.40))
func r_nighttrain()->void:
	A="#8C8AD0"
	box("#3F3F80",v3(0,1.25),Vector3(3.4,1.7,1.6),"Satin")
	put(X(v3(0,2.1),Vector3(0,0,90)),func():cord(c("#F2D58A","Satin"),[v3(0,-1.75),v3(0,1.75)],.82,false,28))
	for s in [-1.,1.]:blob("#F2D58A",v3(s*1.75,2.1),Vector3(.10,1.6,1.6),"Satin")
	for k in 4:
		pane(v3(-1.2+.8*k,1.45,.83),Vector2(.56,.66))
		sheet(c("#C9C2F2","Satin"),[range(7).map(func(i):return v3(-1.44+.8*k+i*.08,1.84,.90+.03*(i%2))),range(7).map(func(i):return v3(-1.44+.8*k+i*.05,1.30,.90+.03*(i%2)))],false)
	for k in 4:put(X(v3(-1.2+.8*k,.30,.78)),func():
		cord(c("#F2D58A","Gold"),rim(.26,30),.06,true)
		for i in 3:rod("#F2D58A",v3(sin(i*PI/3.)*.26,cos(i*PI/3.)*.26),v3(-sin(i*PI/3.)*.26,-cos(i*PI/3.)*.26),.025,"Gold"))
	cord(c("#F2D58A","Gold"),[v3(-1.7,.95,.83),v3(1.7,.95,.83)],.04)
	for k in 5:emb("star" if k%2 else "crescent",v3(-1.2+.6*k,2.72-.05*absf(k-2),.50),.30,Vector3(-40,0,0))
	tube("#5C5AA8",v3(1.1,2.8),.16,.42,"Satin",.24)
	puff_smoke(v3(1.1,3.4),"#DAD6F7")
	put(X(v3(0,2.1,.84)),func():
		grin(V,.72)
		blob("#FFFFFF",v3(.62,.36),Vector3(.24,.12,.06),"Fluff"))
func r_letterattic()->void:
	A="#E0566A"
	for s in [-1.,1.]:for j in 8:box(["#B9825A","#C6935F"][j%2],v3(s*(1.75-.22*j),.20+.40*j,-.3),Vector3(.10,.52,2.2),"Soft",Vector3(0,0,s*28))
	box("#E6C49A",v3(0,1.35,-1.0),Vector3(3.0,2.7,.10))
	for j in 4:
		var n:int=[6,5,4,2][j]
		for i in n:
			var p:=v3((i-(n-1)*.5)*.46,.36+.56*j,-.80)
			box("#8A5F42",p,Vector3(.42,.50,.34))
			box("#FFF3E0",p+v3(0,0,.12),Vector3(.35,.42,.16))
			if (i+j)%3:put(X(p+v3(0,-.04,.24),Vector3(0,0,(i*17)%20-10)),func():
				box("#FFFDF6" if i%2 else "#FFD9E6",V,Vector3(.30,.22,.03))
				emb("heart",v3(0,0,.03),.10))
	put(X(v3(0,.0,.55)),func():
		for k in 14:box(["#FFF6E6","#FFD9E6","#DCEBFA"][k%3],v3(.75*sin(k*2.4)*sqrt(k/14.),.08+.06*(k%4),.45*cos(k*2.4)*sqrt(k/14.)),Vector3(.52,.05,.36),"Soft",Vector3(8*(k%3),k*41,0))
		emb("letter",v3(0,.72),.9,Vector3(-10,0,6)))
	pad(c("#FFE7A8","Glow"),"round",X(v3(0,2.72,-.70)),Vector2(.66,.66),.03)
	emb("bird",v3(.55,2.55,-.5),.40)
func r_undersea()->void:
	A="#8FE0D8"
	for i in 9: # a shell stage
		petal(c(["#FFB7A8","#FFD9CC"][i%2],"Pearl"),X(v3(0,.35,-.6-.05*absf(i-4)),Vector3(-12,0,-19.*(i-4))),.86,2.9-.10*absf(i-4),.16)
	slab_("#FFF3DC","scallop",v3(0,0,.4),Vector2(3.5,2.4),.26,"Pearl")
	round_(13,1.0,.0,func(i,p,_a):blob("#FFFFFF",v3(p.x*1.62,.20,p.z*1.08+.4),Vector3.ONE*.20,"Pearl"))
	blob("#FFF6FA",v3(0,1.05,.35),Vector3.ONE*1.25,"Pearl")
	grin(v3(0,1.05,.97),.72)
	emb("crown",v3(0,1.86,.35),.62)
	for s in [-1.,1.]:
		cord(c("#FF8F9C"),smooth([v3(s*1.7,0,.5),v3(s*1.9,.8,.5),v3(s*1.6,1.5,.5)]),[.16,.12,.07])
		for k in 3:cord(c("#FF8F9C"),[v3(s*(1.82-.05*k),.5+.35*k,.5),v3(s*(2.1-.55*(k%2)),.9+.35*k,.55)],[.08,.06,.05])
		emb("starfish",v3(s*1.0,.38,1.35),.44,Vector3(-50,0,s*20))
	for k in 7:blob("#DDF6FF",v3(1.3*sin(k*2.1),2.3+.24*k,.2*cos(k)),Vector3.ONE*(.14+.05*(k%3)),"Glass")
func r_hollow()->void:
	A="#A7D08A"
	sheet(c("#8A6448"),range(9).map(func(i):
		var y=i*.42
		return range(40).map(func(j):
			var a=TAU*j/40.
			var r:=(1.25+.75*pow(1.-i/8.,3.))*(1.+.07*cos(a*6.)+.03*sin(a*11.+i))
			return Vector3(sin(a)*r,y,cos(a)*r*.86))))
	door(v3(-.35,0,1.30),Vector2(.82,1.34),"#7CA86A","acorn")
	pane(v3(.72,1.35,1.02),Vector2(.48,.48),34.)
	pane(v3(.15,2.45,1.06),Vector2(.38,.38))
	for k in 16:blob(["#8FC97A","#A7D08A","#7CB56A"][k%3],v3(1.5*sin(k*2.4)*sqrt(k/16.),3.35+.55*(1.-k/16.),1.25*cos(k*2.4)*sqrt(k/16.)),Vector3(1.15,.85,1.1),"Fluff")
	for k in 6:emb("acorn",v3(1.7*sin(k*1.1-2.6) if k%2 else 1.3*sin(k*1.1),2.9-.1*(k%3),1.15),.34)
	for k in 4:put(X(v3(1.35-.10*k,.45+.52*k,.95-.25*k),Vector3(0,40+12*k,0)),func():dome("#E9394F" if k%2 else "#F2A65A",V,.34,.20,"Satin"))
	rod("#8A6448",v3(-1.0,2.6,.7),v3(-1.9,2.9,.9),.10)
	emb("bird",v3(-1.75,3.16,.9),.44)
	grin(v3(.30,1.80,1.18),.50)
func r_raindrop()->void:
	A="#7CC6E8"
	lathe("#9ED4F2",[0,.0,.9,.05,1.5,.55,1.62,1.15,1.35,1.85,.80,2.55,.32,3.20,0,3.75],"Glass")
	pond(v3(0,.10),Vector2(2.5,2.3),"#7CC6E8")
	put(X(v3(0,.15),V,.8),func(): # a house under the water line
		box("#FFF9F2",v3(0,.55),Vector3(1.1,1.1,.9))
		spire("#F28BA6",v3(0,1.1),.95,.85,"Satin",8)
		door(v3(0,0,.46),Vector2(.44,.74),"#8FC0F5","umbrella")
		for k in [-1.,1.]:emb("lotus",v3(k*.95,.1,.55),.46,Vector3(-30,0,0)))
	emb("goldfish",v3(.75,1.75,.55),.46)
	emb("goldfish",v3(-.70,2.15,.45),.36,Vector3(0,180,0))
	for k in 3:blob("#FFFFFF",v3(-.85+.12*k,1.9+.3*k,1.0-.25*k),Vector3(.18,.32,.06),"Glow",Vector3(0,-30,-20))
	grin(v3(0,1.55,1.52),.66)
	round_(8,1.9,.02,func(i,p,_a):ripple(p,.20+.06*(i%3)))
func r_burrow()->void:
	A="#FF9A3D"
	blob("#B98A5C",v3(0,.35,-.2),Vector3(4.0,3.3,3.0))
	for k in 24:blob(["#9CCB7A","#B9D98A"][k%2],v3(1.75*sin(k*2.4)*sqrt(k/24.),1.95-.95*k/24.,-.2+1.25*cos(k*2.4)*sqrt(k/24.)),Vector3(.75,.30,.65),"Fluff")
	door(v3(0,0,1.28),Vector2(.96,1.24),"#FF9A3D","bunny")
	for s in [-1.,1.]:
		pane(v3(s*1.05,.95,1.00),Vector2(.46,.46),s*34.)
		put(X(v3(s*.34,1.75,.2),Vector3(-8,0,-s*12)),func(): # the hill has ears
			petal(c("#FFF3E0","Fluff"),X(V),.56,1.5,.14)
			petal(c("#FFC2D6","Satin"),X(v3(0,.12,.05)),.30,1.15,.14))
	for k in 5:put(X(v3(-1.5+.75*k,.0,1.75-.2*absf(k-2)),V,.55),func():
		A="#FF9A3D"
		B="#7CC07A"
		carrot_(v3(0,-.42),1.0))
	tube("#C98F62",v3(1.0,1.6,-.6),.20,.85)
	puff_smoke(v3(1.0,2.55,-.6))
func r_auroraice()->void:
	A="#BFE3FA"
	for k in 9:
		var x:=-1.6+.4*k
		var h:float=[1.3,2.1,1.7,2.7,3.5,2.7,1.7,2.1,1.3][k]
		put(X(v3(x,0,-.25-.1*(k%2)),Vector3(0,k*33,0)),func():turn(c(["#BFE3FA","#9BE8D0","#C9C2F2"][k%3],"Glass"),v2([0,0,.32,0,.30,h*.76,0,h]),6))
	pad(c("#E4F4FD","Pearl"),"round",X(v3(0,1.0,.25)),Vector2(1.5,2.0),.12)
	door(v3(0,0,.38),Vector2(.80,1.28),"#8FC0F5","snowflake")
	for j in 3:sheet(c(["#9BE8D0","#C9C2F2","#F7B8E0"][j],"Glow"),[range(25).map(func(i):return v3(-2.0+i*.166,3.0+.24*j+.22*sin(i*.55+j),-.7-.14*j)),range(25).map(func(i):return v3(-2.0+i*.166,3.6+.24*j+.22*sin(i*.55+j+.4),-.8-.14*j))],false)
	for s in [-1.,1.]:emb("penguin",v3(s*1.1,.42,.75),.84,Vector3(0,-s*14,0))
	emb("snowflake",v3(0,2.35,.20),.80)
	round_(10,1.9,.06,func(i,p,_a):blob("#FFFFFF",p,Vector3(.5,.26,.4),"Fluff"))
func r_jamcellar()->void:
	A="#F0566F"
	lathe("#E9394F",[0,.06,1.15,.06,1.32,.25,1.34,1.95,1.18,2.15,0,2.15],"Shiny")
	lathe("#FFFFFF",[0,0,1.30,0,1.46,.20,1.48,2.10,1.25,2.45,1.22,2.62],"Glass")
	lathe("#FFF3E0",[0,3.02,1.0,2.98,1.30,2.82,1.34,2.62,1.70,2.30,1.62,2.24,1.30,2.52],"Soft",16,.05)
	round_(20,1.52,2.42,func(i,p,a):emb("strawberry" if i%2 else "heart",p,.20,Vector3(-40,a,0)))
	cord(c("#C9464F","Satin"),ring(1.33,50).map(func(q):return q+v3(0,2.62)),.07,true)
	bow(c("#C9464F","Satin"),X(v3(0,2.62,1.38)),.85)
	pad(c("#FFFBF2"),"scallop",X(v3(0,1.20,1.46)),Vector2(1.55,1.25),.06,48)
	emb("strawberry",v3(0,1.42,1.56),.58)
	grin(v3(0,.95,1.53),.48)
	for k in 7:blob("#B8303F",v3(1.0*sin(k*2.4),.6+.2*k,1.0*cos(k*2.4)),Vector3.ONE*.24,"Shiny")
	for s in [-1.,1.]:rod("#A9683A",v3(1.45+.14*s,0,1.2),v3(1.20+.14*s,2.5,.9),.05)
	for k in 6:rod("#A9683A",v3(1.27-.04*k,.35+.36*k,1.16-.05*k),v3(1.55-.04*k,.35+.36*k,1.16-.05*k),.035)
func r_craneroom()->void:
	A="#F7B8C8"
	for s in [-1.,1.]:tube("#C9464F",v3(s*1.45,0,.2),.13,2.7,"Satin",.10)
	cord(c("#C9464F","Satin"),smooth([v3(-2.1,2.98,.2),v3(-1.1,2.76,.2),v3(0,2.70,.2),v3(1.1,2.76,.2),v3(2.1,2.98,.2)],8),.15)
	box("#C9464F",v3(0,2.25,.2),Vector3(3.1,.16,.18),"Satin")
	for k in 9: # strings of folded cranes
		var x:=-1.2+.3*k
		rod("#F2D58A",v3(x,2.2,.2),v3(x,.75+.25*absf(k-4)*.6,.2),.007)
		for j in 3:crane_(v3(x,1.0+.36*j+.10*absf(k-4),.2),sweet(k+j*2),.24,k*40.+j*60.)
	crane_(v3(0,.35,.9),"#FFFBF0",1.15,0.)
	slab_("#E6D3AE","square",v3(0,0,.85),Vector2(2.2,1.5),.16)
	for s in [-1.,1.]:put(X(v3(s*1.9,0,.9)),func():lathe("#FFE7A8",[0,.10,.24,.12,.30,.40,.24,.70,0,.72],"Glow",10,.03))
	emb("blossom",v3(0,2.98,.36),.54)
func r_cloudcastle()->void:
	A="#F7B8C8"
	dots(16,Vector2(1.9,1.1),func(i,p):blob(["#FFFFFF","#FFF0F5"][i%2],p+v3(0,.26),Vector3(1.1,.8,.95),"Fluff"))
	for k in 5:
		var x:float=[0.,-1.,1.,-.5,.5][k]
		var h:float=[2.4,1.7,1.7,1.9,1.9][k]
		var z:float=[-.1,.2,.2,-.6,-.6][k]
		tube("#FFFFFF",v3(x,.3,z),.42,h,"Satin",.37)
		round_(10,.40,.3+h,func(_i,p,a):box("#FFFFFF",p+v3(x,0,z),Vector3(.16,.22,.13),"Satin",Vector3(0,a,0)))
		spire(["#F7B8C8","#BFD9F7","#BFD9F7","#C9B8F2","#C9B8F2"][k],v3(x,.38+h,z),.40,.95,"Satin",8)
		emb("star" if k else "heart",v3(x,1.45+h,z),.30)
		if k<3:pane(v3(x,.3+h*.66,z+.40),Vector2(.28,.36),0.,"heart")
	door(v3(0,.34,.50),Vector2(.66,.98),"#F7B8C8","cloud")
	var bow_:=["#FF8F9C","#FFC27A","#FFE88A","#A8E0A8","#9CCBF5","#C9A8F0"]
	for k in 6:cord(c(bow_[k],"Satin"),range(25).map(func(i):return v3(-cos(PI*i/24.)*(2.2-.11*k),.5+sin(PI*i/24.)*(2.9-.11*k),-1.0)),.06)
	for s in [-1.,1.]:grin(v3(s*1.5,.42,1.05),.44)
func r_starforge()->void:
	A="#F2C14E"
	lathe("#4A3560",[0,0,1.0,0,1.25,.2,1.35,.8,1.05,1.3,.75,1.5,0,1.5],"Satin")
	lathe("#F2C14E",[1.02,1.24,1.14,1.34,1.05,1.48,.80,1.52],"Gold")
	pad(c("#FFB04A","Glow"),"round",X(v3(0,.70,1.26),Vector3(-12,0,0)),Vector2(.95,.80),.04)
	for k in 5:rod("#2F2140",v3(-.36+.18*k,.36,1.34),v3(-.36+.18*k,1.04,1.24),.03)
	dots(9,Vector2(.6,.6),func(i,p):emb("star",p+v3(0,1.66+.12*(i%3)),.50,Vector3(-20,i*40,i*25)))
	tube("#4A3560",v3(0,1.5,-.6),.30,1.5,"Satin",.20)
	for k in 12: # one that got out
		var a:=k*TAU/12.
		cord(c(sweet(k),"Glow"),smooth([v3(sin(a)*.18,3.35+cos(a)*.18,-.5),v3(sin(a)*.62,3.35+cos(a)*.62,-.45),v3(sin(a)*.95,3.25+cos(a)*.92,-.40)]),[.03,.04,.06])
	for s in [-1.,1.]:put(X(v3(s*1.55,0,.5)),func():
		box("#8A5A4A",v3(0,.30),Vector3(.60,.60,.60))
		A="#F0566F"
		B="#8FC0F5"
		here(v3(0,.60),0.,.62,d_rockets))
	grin(v3(0,1.16,1.20),.56)
func r_musicbox()->void:
	A="#F2C14E"
	box("#B9785A",v3(0,.55),Vector3(3.0,1.1,2.0),"Satin")
	box("#F9DCE4",v3(0,1.12),Vector3(2.8,.08,1.8),"Velvet")
	put(X(v3(0,1.1,-.98),Vector3(-14,0,0)),func():
		box("#B9785A",v3(0,1.0),Vector3(3.0,2.0,.14),"Satin")
		pad(c("#DDF0FA","Shiny"),"round",X(v3(0,1.0,.07)),Vector2(1.9,1.6),.03)
		cord(c("#F2C14E","Gold"),rim(.9,50,.09).map(func(q):return v3(q.x*1.08,1.0+q.y*.92,q.z)),.05,true)
		for k in 6:emb("rose",v3(-1.25+2.5*(k%2),.35+.62*(k/2),.10),.30))
	for k in 5:emb(["note","heart","note","heart","note"][k],v3(-1.1+.55*k,.55,1.04),.34)
	for s in [-1.,1.]:for z in [-.85,.85]:blob("#F2C14E",v3(s*1.35,.02,z),Vector3.ONE*.26,"Gold")
	tube("#F2C14E",v3(0,1.15,.1),.50,.10,"Gold")
	lathe_dancer(v3(0,1.25,.1),1.)
	put(X(v3(1.62,.60,0),Vector3(0,90,0)),func():
		cord(c("#F2C14E","Gold"),[V,v3(0,0,.3),v3(0,.45,.3),v3(0,.45,.55)],.05)
		blob("#F0718F",v3(0,.45,.58),Vector3.ONE*.22,"Shiny"))
func lathe_dancer(p:Vector3,s:float)->void:
	put(X(p,V,s),func():
		cord(c("#FFF1E8"),[v3(0,0),v3(0,.50)],.035)
		blob("#F7B8C8",v3(0,.02,.03),Vector3(.09,.08,.14),"Satin")
		cord(c("#FFF1E8"),smooth([v3(.02,.48),v3(.20,.34,.02),v3(.04,.22,.03)]),.03)
		for k in 3:lathe(["#FFD9E6","#F7B8C8","#FFFFFF"][k],[.06,.60+.03*k,.40-.05*k,.50+.05*k],"Satin",12,.10)
		lathe("#F0718F",[0,.55,.085,.58,.10,.72,.06,.80,0,.81],"Satin")
		for k in [-1.,1.]:cord(c("#FFF1E8"),smooth([v3(k*.08,.76),v3(k*.26,.92),v3(k*.05,1.34)]),.026)
		blob("#FFF1E8",v3(0,.98),Vector3(.30,.28,.27))
		for k in [-1.,1.]:petal(c("#FFF1E8"),X(v3(k*.08,1.06),Vector3(0,0,-k*10)),.11,.34,.15)
		grin(v3(0,.97,.135),.20)
		bow(c("#F0718F","Satin"),X(v3(0,1.12,.10)),.16))
func r_whale()->void:
	A="#F7C2CC"
	for k in 5: # the great ribs and the smile seen from inside
		var z:=-.9+.42*k
		cord(c("#FFF3E6","Satin"),smooth([v3(-1.9,0,z),v3(-1.85,1.5,z),v3(-1.0,2.9,z),v3(0,3.25,z),v3(1.0,2.9,z),v3(1.85,1.5,z),v3(1.9,0,z)],7),[.20,.16,.13])
	blob("#F0718F",v3(0,.12,.5),Vector3(2.3,.50,2.0),"Satin")
	cord(c("#E0607F","Satin"),[v3(0,.36,-.3),v3(0,.38,1.2)],.03)
	box("#C98F62",v3(-.55,.72,.2),Vector3(.9,.10,.7)) # somebody lives here
	for x in [-.9,-.2]:rod("#C98F62",v3(x,.3,.2),v3(x,.70,.2),.05)
	emb("teacup",v3(-.60,.94,.25),.36)
	tube("#FFF9F2",v3(-.25,.77,.15),.06,.22)
	blob("#FFD35C",v3(-.25,1.06,.15),Vector3(.08,.14,.08),"Glow")
	put(X(v3(.75,.34,.35),Vector3(0,-24,0)),func():
		box("#6C9BD6",v3(0,.20),Vector3(.9,.30,1.1),"Satin")
		pillow("#FFF3E6",v3(0,.38,-.32),Vector3(.60,.16,.32))
		pillow("#8FD6E8",v3(0,.38,.18),Vector3(.86,.10,.72)))
	pad(c("#F2849C","Satin"),"heart",X(v3(0,2.1,-.9)),Vector2(1.5,1.4),.34)
	grin(v3(0,2.12,-.56),.60)
	bulbs(v3(-1.5,2.3,.3),v3(1.5,2.3,.3),8,.40)
	for s in [-1.,1.]:emb("goldfish",v3(s*1.45,1.0,.8),.44,Vector3(0,90-s*90,0))
func r_moonroom()->void:
	A="#F2D58A"
	blob("#F7EBC2",v3(0,1.75,-.3),Vector3(2.9,2.9,1.5))
	for k in 6:blob("#E6D6A0",v3([-.9,.95,-.35,.6,-1.0,.1][k],[2.3,1.2,2.8,2.5,1.1,.75][k],[.18,.22,.16,.22,.16,.30][k]),Vector3(.44,.44,.16)*[1.,.9,.7,.8,.6,.7][k])
	put(X(v3(.1,2.95,-.2),Vector3(0,0,-18)),func(): # nightcap
		lathe("#8C8AD0",[1.0,-.05,1.05,.10,.70,.55,.34,1.0,.0,1.2],"Satin",10,.03)
		cord(c("#FFFFFF","Fluff"),ring(1.0,40),.14,true)
		cord(c("#8C8AD0","Satin"),smooth([v3(0,1.1),v3(.4,1.1,.1),v3(.8,.6,.2)]),[.14,.10,.05])
		blob("#FFFFFF",v3(.84,.48,.2),Vector3.ONE*.34,"Fluff"))
	for s in [-1.,1.]: # shut eyes
		cord(c("#6A5A7A"),smooth([v3(s*.72,1.95,.38),v3(s*.50,1.82,.46),v3(s*.28,1.95,.48)]),.035)
		blob("#F7A8BD",v3(s*.85,1.62,.34),Vector3(.34,.20,.10),"Satin")
	cord(c("#6A5A7A"),smooth([v3(-.14,1.62,.48),v3(0,1.53,.50),v3(.14,1.62,.48)]),.03)
	box("#6F6AB8",v3(0,.28,.30),Vector3(3.3,.50,1.6),"Satin") # tucked in
	put(X(v3(0,.62,.55)),func():
		pillow("#C9C2F2",V,Vector3(3.0,.42,1.5))
		for k in 7:emb("star" if k%2 else "crescent",v3(-1.2+.4*k,.24,.15+.2*(k%2)),.30,Vector3(-60,0,0)))
	for s in [-1.,1.]:put(X(v3(s*1.75,0,.3)),func():
		tube("#4A4B8C",V,.11,1.4,"Satin")
		emb("star",v3(0,1.55),.42))

# --- forty things to use ------------------------------------------------------
func n_sugarbowl_slide()->void:
	slide_("#FFF9FB","#F7B8C8","#FFFFFF","cherries")
	for k in 3:cube("#FFFFFF",v3(-.55+.55*k,0,-1.18),.30,k*25.)
func n_sugarbowl_tongs()->void:
	cube("#FFFFFF",v3(0,0,0),.34,10)
	move(v3(0,.38))
	for k in [-1.,1.]:
		cord(c("#F2C14E","Gold"),smooth([v3(k*.20,.44,-.95),v3(k*.26,.42,-.3),v3(k*.26,.42,.3),v3(k*.20,.44,.95)],6),.045)
		pillow("#F7B8C8",v3(0,.48,k*.62),Vector3(.60,.12,.46),"heart")
		rod("#F2C14E",v3(-.22,.62,k*.34),v3(.22,.62,k*.34),.03,"Gold")
		for s in [-1.,1.]:rod("#F2C14E",v3(s*.22,.44,k*.34),v3(s*.22,.62,k*.34),.03,"Gold")
	put(X(v3(0,.53,-.62)),func():
		cube("#FFFFFF",V,.34)
		grin(v3(0,.18,.175),.26))
	seat(v3(0,.55,.62),180)
func n_gingerhearth_drums()->void:
	for i in 4:
		on("N%d"%i)
		put(X(v3(-.60+.40*i,0,.10*absf(i-1.5))),func():
			lathe(sweet(i),[0,0,.19,0,.21,.06,.19,.32+.07*i,.13,.42+.07*i,0,.44+.07*i],"Candy")
			for k in 10:blob("#FFFFFF",v3(.19*sin(k*2.4),.08+.03*k,.19*cos(k*2.4)),Vector3.ONE*.035)
			grin(v3(0,.22,.20),.20))
	rest()
	rod("#F2E2C4",v3(-.5,.02,.46),v3(.05,.04,.40),.022)
	rod("#F2E2C4",v3(.5,.02,.46),v3(.0,.06,.44),.022)
func n_gingerhearth_pudding()->void:
	slab_("#FFF9F2","scallop",V,Vector2(1.5,1.5),.06,"Porcelain")
	move(V)
	lathe("#F8D58A",[0,.04,.66,.04,.62,.30,.52,.50,0,.50],"Satin",16,.03)
	lathe("#A9683A",[.60,.34,.56,.46,.50,.54,0,.55],"Shiny",9,.04)
	grin(v3(0,.22,.63),.44)
	blob("#FFFFFF",v3(0,.56,-.34),Vector3(.50,.20,.30),"Fluff")
	emb("cherries",v3(0,.78,-.36),.28)
	seat(v3(0,.56,.06))
func n_honeyhall_fountain()->void:
	lathe("#FFF1C2",[0,0,.62,0,.66,.08,.62,.30,.55,.30,.52,.14,0,.12],"Porcelain",12,.03)
	pad(c("#F2A52E","Shiny"),"round",up(v3(0,.20)),Vector2(1.06,1.06),.04)
	move(v3(0,.2))
	for k in 3:lathe("#FFD98A",[0,.34+.34*k,.38-.10*k,.38+.34*k,.40-.10*k,.44+.34*k,0,.42+.34*k],"Porcelain",10,.04)
	lathe("#FFF1C2",[.09,.2,.06,.5,.05,1.1,0,1.14],"Porcelain")
	for k in 8:
		var a:=k*TAU/8.
		cord(c("#F2A52E","Shiny"),smooth([v3(0,1.20),v3(sin(a)*.16,1.20,cos(a)*.16),v3(sin(a)*.24,.95,cos(a)*.24),v3(sin(a)*.36,.62,cos(a)*.36),v3(sin(a)*.42,.22,cos(a)*.42)]),[.04,.035,.045])
	emb("bee",v3(0,1.38),.34)
func n_honeyhall_carousel()->void: # flies along +Z
	put(X(v3(0,.42)),func():
		blob("#FFC94D",V,Vector3(.66,.58,.98),"Fluff")
		for k in 3:cord(c("#6A4630","Fluff"),rim(.315-.02*absf(k-1),30).map(func(q):return v3(q.x*1.04,q.y*.92,-.24+.22*k)),.055,true)
		grin(v3(0,.04,.48),.46)
		for k in [-1.,1.]:
			cord(c("#6A4630"),smooth([v3(k*.10,.26,.34),v3(k*.16,.46,.44),v3(k*.22,.50,.54)]),.020)
			blob("#F0718F",v3(k*.22,.50,.55),Vector3.ONE*.08,"Shiny")
			petal(c("#EAF7FF","Glass"),X(v3(k*.28,.22,-.02),Vector3(-50,0,-k*72)),.44,.72,.1)
			petal(c("#EAF7FF","Glass"),X(v3(k*.26,.20,-.20),Vector3(-70,0,-k*84)),.32,.52,.1)
		pillow("#F0718F",v3(0,.30,-.08),Vector3(.44,.10,.44),"heart"))
	seat(v3(0,.76,-.08))
func n_dollhouse_key()->void:
	tube("#F7B8C8",V,.48,.16,"Satin",.42)
	box("#FFF9F2",v3(0,.42),Vector3(.42,.60,.30),"Satin")
	emb("heart",v3(0,.34,.16),.24)
	move(v3(0,1.0))
	cord(c("#F2C14E","Gold"),[v3(0,1.0,-.20),v3(0,1.0,.22)],.07)
	for k in [-1.,1.]:cord(c("#F2C14E","Gold"),rim(.26,30,.20).map(func(q):return q+v3(k*.28,1.0)),.065,true)
	emb("heart",v3(0,1.0,.28),.24)
	rest()
	rod("#FFF9F2",v3(0,.6,-.1),v3(0,1.0,-.1),.09)
func n_dollhouse_teddy()->void:
	move(V)
	blob("#C98F62",v3(0,.52,-.24),Vector3(1.20,1.10,.72),"Fluff")
	blob("#F2DCC0",v3(0,.50,.04),Vector3(.80,.78,.34),"Fluff")
	blob("#C98F62",v3(0,1.30,-.22),Vector3(.92,.80,.70),"Fluff")
	for k in [-1.,1.]:
		blob("#C98F62",v3(k*.36,1.66,-.24),Vector3(.34,.34,.20),"Fluff")
		blob("#F7B8C8",v3(k*.36,1.66,-.14),Vector3(.20,.20,.08),"Satin")
		cord(c("#C98F62","Fluff"),smooth([v3(k*.56,.86,-.10),v3(k*.74,.56,.18),v3(k*.52,.44,.44)]),[.17,.17,.15])
		blob("#C98F62",v3(k*.36,.16,.38),Vector3(.38,.34,.56),"Fluff")
		emb("heart",v3(k*.36,.18,.67),.18)
	blob("#F2DCC0",v3(0,1.20,.12),Vector3(.42,.32,.20),"Fluff")
	grin(v3(0,1.30,.16),.50)
	bow(c("#F0718F","Satin"),X(v3(0,.96,.12)),.56)
	seat(v3(0,.48,.28))
func n_buttonbox_bounce()->void:
	for k in 6:
		var a:=k*TAU/6.
		cord(c("#DCE4EE","Silver"),range(14).map(func(i):return v3(sin(a)*.58+.06*sin(i*2.),.02+.022*i,cos(a)*.58+.06*cos(i*2.))),.018)
	move(V)
	put(up(v3(0,.34)),func():
		pad(c("#F0718F","Candy"),"round",X(V),Vector2(1.56,1.56),.12,44,true)
		cord(c("#FFC2D6","Candy"),rim(.66,44,.09),.09,true))
	for k in 4:blob("#A83A58",v3([-.16,.16,-.16,.16][k],.455,[-.16,-.16,.16,.16][k]),Vector3(.15,.03,.15))
	grin(v3(0,.34,.80),.34)
	seat(v3(0,.48,0))
func n_buttonbox_spools()->void:
	move(V)
	A="#8FC0F5"
	B="#9BDDAE"
	d_spooltower()
	round_(6,.48,.06,func(i,p,_a):blob(sweet(i),p,Vector3.ONE*.15,"Pearl"))
func n_popup_dragon()->void:
	box("#8E7BE0",v3(0,.06),Vector3(1.6,.12,.9),"Satin")
	box("#FFF8E6",v3(0,.14),Vector3(1.48,.08,.80))
	move(v3(0,.18))
	var body:=smooth([v3(-.62,.20),v3(-.40,.62),v3(-.10,.40),v3(.18,.86),v3(.44,1.10)],8)
	cord(c("#9BCB6A","Satin"),body,[.05,.11,.15,.16,.13])
	for i in range(3,body.size(),4):put(X(body[i]+v3(0,.14),Vector3(0,0,10)),func():pad(c("#F2C14E","Satin"),"heart",X(V),Vector2(.16,.16),.03,24,true))
	blob("#9BCB6A",v3(.54,1.18,.02),Vector3(.50,.38,.36),"Satin")
	blob("#F2E8B8",v3(.70,1.10,.06),Vector3(.28,.20,.28),"Satin")
	grin(v3(.56,1.18,.18),.28)
	for k in [-1.,1.]:cord(c("#F2C14E","Satin"),smooth([v3(.44,1.32,k*.1),v3(.36,1.48,k*.14),v3(.40,1.58,k*.16)]),[.04,.03,.015])
	for k in [-1.,1.]:petal(c("#F28BA6","Satin"),X(v3(-.02,.60,k*.12),Vector3(-k*30,0,30)),.34,.60,.1)
	for k in 3:petal(c(["#FF9A3D","#FFD35C","#F0566F"][k],"Glow"),X(v3(.82,1.10,.05),Vector3(0,0,-70-20*k)),.14,.34-.05*k,.1)
	rest()
func n_popup_boat()->void:
	ripple(v3(0,.02),.60,"#BFE3FA")
	move(V)
	for k in [-1.,1.]: # two folded sides that meet at a point fore and aft
		paper("#FFFDF6" if k>0 else "#F7EEDC",[[v3(0,.06,-.50),v3(0,.06,.50)],[v3(k*.42,.34,-.42),v3(k*.42,.34,.42)],[v3(k*.44,.50,-.40),v3(k*.44,.50,.40)]])
		for z in [-1.,1.]:paper("#FFF6E0" if z>0 else "#F2E6CC",[[v3(0,.06,z*.50),v3(k*.42,.34,z*.42)],[v3(0,.66,z*.88),v3(k*.44,.50,z*.40)]])
	paper("#F28BA6",[[v3(0,1.55,-.5),v3(0,1.55,-.5)],[v3(-.34,.72,-.5),v3(.34,.72,-.5)]])
	rod("#E6C49A",v3(0,.1,-.51),v3(0,1.62,-.51),.022)
	emb("heart",v3(0,1.0,-.47),.24)
	pillow("#8FC0F5",v3(0,.30,.08),Vector3(.56,.12,.60))
	seat(v3(0,.40,.08))
	rest()
func n_nighttrain_bunk()->void:
	swing_frame("#5C5AA8",.88,2.0,"crescent")
	move(v3(0,2.0))
	for k in [-1.,1.]:
		rod("#F2D58A",v3(k*.76,1.98),v3(k*.76,.50),.022,"Gold")
		box("#3F3F80",v3(k*.78,.56),Vector3(.08,.46,.74),"Satin")
	box("#4A4B8C",v3(0,.40),Vector3(1.56,.12,.76),"Satin")
	pillow("#C9C2F2",v3(0,.50),Vector3(1.44,.14,.68))
	pillow("#FFFFFF",v3(-.48,.62),Vector3(.40,.14,.52))
	for k in 4:emb("star",v3(-.20+.26*k,.61,.14*(k%2)),.17,Vector3(-90,0,0))
	seat(v3(.12,.60,.04))
func n_nighttrain_whistle()->void:
	tube("#3F3F80",V,.34,.12,"Satin")
	rod("#F2D58A",V,v3(0,.9),.05,"Gold")
	move(v3(0,.9))
	for k in 3:
		tube("#F2D58A",v3(-.20+.20*k,.86),.09,.46+.13*k,"Gold")
		box("#5A4630",v3(-.20+.20*k,1.02,.085),Vector3(.10,.05,.03))
		blob("#F2D58A",v3(-.20+.20*k,1.34+.13*k),Vector3.ONE*.13,"Gold")
	box("#5C5AA8",v3(0,.86),Vector3(.70,.14,.24),"Satin")
	cord(c("#F28BA6","Satin"),smooth([v3(.32,.86),v3(.46,.60,.05),v3(.42,.34,.06)]),.018)
	emb("star",v3(.42,.26,.06),.24)
func n_letterattic_plane()->void:
	cord(c("#C68B5C"),smooth([v3(0,0,-.5),v3(0,.30,-.1),v3(0,.62,.46)]),.05)
	tube("#C68B5C",v3(0,0,-.2),.30,.10)
	move(V)
	for k in [-1.,1.]:
		paper("#FFF6E6" if k>0 else "#FFE8EF",[[v3(k*.03,.70,-.52),v3(k*.62,.78,-.52)],[v3(0,.72,.76),v3(0,.72,.76)]])
		paper("#F2E2C4",[[v3(k*.03,.70,-.52),v3(0,.44,-.52)],[v3(0,.72,.76),v3(0,.70,.74)]])
	emb("heart",v3(.24,.76,-.26),.20,Vector3(-86,0,0))
	emb("letter",v3(-.24,.76,-.26),.22,Vector3(-86,0,0))
func n_letterattic_trunk()->void:
	box("#A9744A",v3(0,.30),Vector3(1.3,.60,.80),"Satin")
	for k in [-1.,1.]:box("#F2C14E",v3(k*.42,.30),Vector3(.09,.62,.84),"Gold")
	for k in 5:put(X(v3(-.40+.20*k,.62,-.05+.1*(k%2)),Vector3(-20,k*24,0)),func():box(["#FFF6E6","#FFD9E6","#DCEBFA"][k%3],V,Vector3(.32,.24,.02)))
	emb("locket",v3(0,.40,.42),.26)
	move(v3(0,.60,-.38))
	put(X(v3(0,.60),Vector3(0,0,90)),func():sheet(c("#B9825A","Satin"),[-.65,.65].map(func(y):return range(17).map(func(i):return v3(.34*sin(PI*i/16.),-y,-.40*cos(PI*i/16.)))),false))
	for k in [-1.,1.]:cord(c("#F2C14E","Gold"),range(17).map(func(i):return v3(k*.42,.60+.35*sin(PI*i/16.),-.41*cos(PI*i/16.))),.04)
	emb("crown",v3(0,.80,.34),.22)
	rest()
func n_undersea_clam()->void:
	for i in 9:petal(c(["#C9A2E8","#E4D2FF"][i%2],"Pearl"),X(v3(0,.22,-.30),Vector3(-16,0,-17.*(i-4))),.44,1.22-.05*absf(i-4),.14)
	slab_("#C9A2E8","scallop",v3(0,0,.05),Vector2(1.64,1.24),.20,"Pearl")
	pillow("#FFE3EC",v3(0,.24,.06),Vector3(1.20,.20,.84),"scallop")
	blob("#FFFDF8",v3(-.46,.46,.0),Vector3.ONE*.28,"Pearl")
	grin(v3(-.46,.46,.14),.18)
	emb("starfish",v3(.56,.40,.24),.26,Vector3(-30,0,0))
	seat(v3(.06,.38,.10))
func n_undersea_jelly()->void:
	slab_("#8FE0D8","scallop",V,Vector2(1.3,1.3),.06,"Pearl")
	move(V)
	lathe("#F7B8E0",[0,.10,.50,.10,.56,.16,.48,.30,0,.34],"Shiny",10,.05)
	pillow("#FFFFFF",v3(0,.34),Vector3(.72,.10,.72),"flower")
	for k in 8:
		var a:=k*TAU/8.
		cord(c("#FFD9F2","Glass"),smooth([v3(sin(a)*.48,.14,cos(a)*.48),v3(sin(a+.3)*.52,.0,cos(a+.3)*.52),v3(sin(a)*.42,-.16,cos(a)*.42)]),.03)
		if k%2==0:cord(c("#F7B8E0","Glass"),[v3(sin(a)*.50,.24,cos(a)*.50),v3(sin(a)*.50,1.50,cos(a)*.50)],.018)
	lathe("#F7B8E0",[.58,1.46,.60,1.54,.46,1.80,.22,1.94,0,1.98],"Glass",10,.04)
	grin(v3(0,1.66,.52),.36)
	seat(v3(0,.42,0))
func n_hollow_acorn()->void:
	swing_frame("#8A6448",.78,2.1,"bird")
	move(v3(0,2.1))
	rod("#A9744A",v3(0,2.1),v3(0,1.52),.03)
	lathe("#8A6448",[.0,1.50,.24,1.44,.50,1.20,.46,1.12,.36,1.16],"Soft",14,.06)
	lathe("#C98F4E",[0,.18,.16,.22,.42,.46,.48,.72,.44,.74,.34,.46,0,.36],"Shiny")
	for k in 3:rod("#C98F4E",v3(.44*sin(k*TAU/3.+PI),.70,.44*cos(k*TAU/3.+PI)),v3(.44*sin(k*TAU/3.+PI),1.18,.44*cos(k*TAU/3.+PI)),.035,"Shiny")
	pillow("#A7D08A",v3(0,.40),Vector3(.60,.12,.60),"flower")
	seat(v3(0,.46,0))
func n_hollow_toads()->void:
	for i in 5:
		on("N%d"%i)
		var h:float=.34+.13*i
		put(X(v3(-.68+.34*i,0,.14*(i%2))),func():
			tube("#FFF3E0",V,.07,h,"Soft",.06)
			dome(sweet(i),v3(0,h-.05),.19,.17,"Shiny")
			for k in 5:blob("#FFFFFF",v3(.12*sin(k*2.4),h+.06+.012*k,.12*cos(k*2.4)),Vector3.ONE*.04)
			grin(v3(0,h*.55,.065),.13))
	rest()
func n_raindrop_choir()->void:
	for i in 3:
		on("N%d"%i)
		put(X(v3(-.56+.56*i,0,-.10*absf(i-1))),func():
			slab_("#7CC98A","round",V,Vector2(.54,.54),.04,"Shiny")
			emb("frog",v3(0,.34),.58+.06*(1-absi(i-1)))
			bow(c(sweet(i),"Satin"),X(v3(0,.13,.12)),.20))
	rest()
	put(X(v3(0,0,.36)),func(): # the conductor is a snail
		tube("#F2C14E",V,.15,.10,"Gold")
		emb("snail",v3(0,.24),.30,Vector3(0,180,0)))
func n_raindrop_lily()->void:
	ripple(v3(0,.02),.52)
	move(V)
	slab_("#7CC98A","round",V,Vector2(1.24,1.24),.09,"Shiny")
	for k in 16:
		var a:=k*TAU/9. if k<9 else .4+k*TAU/7.
		petal(c("#FFB7D3" if k<9 else "#FFE3EC","Satin"),X(v3(sin(a)*(.34 if k<9 else .22),.08,cos(a)*(.34 if k<9 else .22)),Vector3(50 if k<9 else 28,rad_to_deg(a),0)),.30,.46 if k<9 else .34,.3)
	pillow("#FFE08A",v3(0,.16),Vector3(.50,.12,.50))
	seat(v3(0,.26,0))
func n_burrow_slide()->void:
	slide_("#FF9A3D","#7CC07A","#C98F62","bunny")
	for k in 6:leaf(c("#7CC07A"),X(v3(-.4+.16*k,2.25,-1.1),Vector3(-10,0,40-16*k)),.42)
func n_burrow_pile()->void:
	move(V)
	for k in 8:pillow(sweet(k),v3(.42*sin(k*2.4)*(1.-k/16.),.08+.055*k,.36*cos(k*2.4)*(1.-k/16.)),Vector3(.86-.04*k,.20,.72-.03*k),["square","heart","flower","round"][k%4])
	emb("bunny",v3(-.52,.50,-.28),.50)
	seat(v3(.04,.60,.04))
func n_auroraice_chimes()->void:
	for k in [-1.,1.]:cord(c("#BFE3FA","Glass"),[v3(k*.80,0),v3(k*.76,1.75)],[.10,.07,.05])
	cord(c("#FFFFFF","Fluff"),smooth([v3(-.9,1.72),v3(0,1.86),v3(.9,1.72)]),.09)
	for i in 7:
		on("N%d"%i)
		var x:=-.60+.20*i
		rod("#F2D58A",v3(x,1.76),v3(x,1.56),.007)
		put(X(v3(x,1.58),Vector3(180,0,0)),func():turn(c(["#BFE3FA","#9BE8D0","#C9C2F2"][i%3],"Shiny"),v2([0,0,.065,.02,.055,.3,0,.50+.09*i]),6))
	rest()
	emb("snowflake",v3(0,1.96,.05),.38)
func n_auroraice_penguin()->void: # slides along +Z
	for k in [-1.,1.]:cord(c("#F2C14E","Gold"),smooth([v3(k*.28,.05,-.58),v3(k*.28,.05,.50),v3(k*.28,.22,.70),v3(k*.28,.32,.62)]),.03)
	put(X(v3(0,.34)),func(): # he is the sled
		blob("#4A5A8A",V,Vector3(.66,.46,1.06),"Satin")
		blob("#FFFFFF",v3(0,-.07,.08),Vector3(.56,.38,1.0),"Satin")
		blob("#4A5A8A",v3(0,.16,.56),Vector3(.50,.46,.44),"Satin")
		blob("#FFFFFF",v3(0,.14,.66),Vector3(.38,.34,.28),"Satin")
		grin(v3(0,.18,.80),.30)
		blob("#FF9A3D",v3(0,.11,.84),Vector3(.11,.06,.12),"Shiny")
		for k in [-1.,1.]:
			petal(c("#4A5A8A","Satin"),X(v3(k*.28,.02,.15),Vector3(-90,-k*40,0)),.22,.50,.1)
			blob("#FF9A3D",v3(k*.16,-.06,-.56),Vector3(.17,.06,.24),"Satin")
		cord(c("#F0566F","Fluff"),ring(.22,24).map(func(q):return Vector3(q.x,q.z*.9+.10,.40)),.055,true))
	pillow("#F7B8C8",v3(0,.58,-.14),Vector3(.44,.08,.44),"heart")
	seat(v3(0,.64,-.14))
func n_jamcellar_bath()->void:
	lathe("#FFFFFF",[.50,0,.60,.05,.66,.22,.66,.56,.60,.64],"Glass")
	lathe("#F0566F",[0,.03,.50,.03,.58,.12,.60,.40,0,.42],"Shiny")
	cord(c("#F7B8C8","Satin"),ring(.62,44).map(func(q):return q+v3(0,.64)),.045,true)
	pad(c("#FFFBF2"),"heart",X(v3(0,.32,.67)),Vector2(.44,.40),.03)
	emb("strawberry",v3(0,.34,.71),.22)
	move(V)
	for k in 7:emb("strawberry",v3(.42*sin(k*2.4),.45,.42*cos(k*2.4)) if k else v3(0,.45,-.44),.19,Vector3(-60,k*50,0))
	for k in 6:blob("#FFD3D9",v3(.34*sin(k*1.9+1.),.44,.34*cos(k*1.9+1.)),Vector3.ONE*(.09+.03*(k%2)),"Glass")
	seat(v3(0,.34,0))
	rest()
func n_jamcellar_barrel()->void:
	for k in [-1.,1.]:box("#8A5636",v3(k*.48,.10),Vector3(.10,.20,.90))
	move(v3(0,.56))
	put(X(v3(0,.56),Vector3(0,0,90)),func():
		lathe("#C98F5A",[0,-.60,.36,-.60,.46,0,.36,.60,0,.60],"Satin",14,.02)
		for y in [-.46,-.18,.18,.46]:cord(c("#F2C14E","Gold"),ring(.465-.19*y*y,40).map(func(q):return q+v3(0,y)),.028,true))
	emb("strawberry",v3(0,.56,.47),.34)
	for k in [-1.,1.]:emb("heart",v3(k*.30,.56,.45),.14)
	emb("cherries",v3(0,.56,-.47),.30,Vector3(0,180,0))
	rest()
func n_craneroom_crane()->void: # flies along +Z
	crane_(v3(0,.10),"#F7B8C8",1.15)
	pillow("#FFFBF0",v3(0,.58,-.04),Vector3(.36,.10,.40),"flower")
	for k in 3:emb("blossom",v3([.5,-.5,0.][k],.66 if k<2 else .14,[0,0,-.3][k]),.15,Vector3(-80,0,0))
	seat(v3(0,.66,-.04))
func n_craneroom_bell()->void:
	for k in [-1.,1.]:rod("#8FB85A",v3(k*.44,0),v3(k*.40,1.7),.045,"Satin")
	rod("#8FB85A",v3(-.55,1.66),v3(.55,1.66),.045,"Satin")
	move(v3(0,1.64))
	rod("#F28BA6",v3(0,1.64),v3(0,1.44),.010)
	lathe("#CDEAF7",[.24,1.06,.26,1.14,.22,1.34,.10,1.45,0,1.46],"Glass")
	emb("goldfish",v3(.03,1.26,.24),.17)
	emb("blossom",v3(-.11,1.18,.235),.11)
	rod("#F28BA6",v3(0,1.3),v3(0,.84),.007)
	box("#FFF6E6",v3(0,.66),Vector3(.20,.40,.015))
	emb("bird",v3(0,.68,.02),.16)
	rest()
func n_cloudcastle_slide()->void:
	slide_("#FFFFFF","#F7B8C8","#BFD9F7","cloud")
	var line:=smooth([v3(0,1.31,-.90),v3(0,1.29,-.62),v3(0,.73,.12),v3(0,.27,.70),v3(0,.21,1.06)],6)
	for k in 6:cord(c(["#FF8F9C","#FFC27A","#FFE88A","#A8E0A8","#9CCBF5","#C9A8F0"][k],"Shiny"),line.map(func(q):return q+v3(-.24+.096*k,0)),.05,false,8,.3)
	for k in 7:blob("#FFFFFF",v3(-.6+.2*k,.10,-1.1+.06*(k%2)),Vector3(.44,.36,.40),"Fluff")
func n_cloudcastle_sheep()->void:
	move(V)
	for k in 14:blob("#FFFFFF" if k%3 else "#FFF0F5",v3(.42*sin(k*2.4)*sqrt((k+1)/14.),.34+.10*cos(k*1.3),.52*cos(k*2.4)*sqrt((k+1)/14.)),Vector3(.58,.50,.56),"Fluff")
	blob("#F2D9CC",v3(0,.48,.72),Vector3(.42,.40,.34),"Satin")
	for k in [-1.,1.]:
		petal(c("#F2D9CC","Satin"),X(v3(k*.18,.56,.70),Vector3(0,0,-k*112)),.14,.28,.15)
		cord(c("#6A5A7A"),smooth([v3(k*.14,.50,.885),v3(k*.09,.465,.90),v3(k*.04,.50,.90)]),.012)
		blob("#F7A8BD",v3(k*.14,.42,.865),Vector3(.09,.05,.04))
	blob("#FFFFFF",v3(0,.72,.66),Vector3(.38,.24,.32),"Fluff")
	emb("star",v3(0,.28,.90),.17)
	seat(v3(0,.64,-.06))
func n_starforge_rocket()->void:
	tube("#8A5A4A",V,.44,.14,"Satin",.38)
	round_(3,.34,.14,func(_i,p,_a):rod("#F2C14E",p,p*.5+v3(0,.34),.03,"Gold"))
	move(V)
	tube("#F0566F",v3(0,.30),.25,.92,"Satin",.23)
	for k in 4:cord(c("#FFF9F2" if k%2 else "#F2C14E","Satin"),ring(.25,32).map(func(q):return q+v3(0,.42+.22*k)),.028,true)
	spire("#8FC0F5",v3(0,1.20),.30,.56,"Satin")
	emb("star",v3(0,1.82),.28)
	grin(v3(0,.76,.245),.34)
	for k in 3:petal(c("#8FC0F5","Satin"),X(v3(sin(k*TAU/3.)*.22,.62,cos(k*TAU/3.)*.22),Vector3(150,rad_to_deg(k*TAU/3.),0)),.30,.44,.1)
	cord(c("#FFE08A","Glow"),smooth([v3(0,.30),v3(.08,.18,.08),v3(-.04,.10,.14)]),.022)
func n_starforge_wheel()->void:
	for k in [-1.,1.]:cord(c("#8A5A4A","Satin"),[v3(k*.42,0,-.10),v3(0,1.0,-.10)],.05)
	move(v3(0,1.0))
	for k in 6:
		var a:=k*TAU/6.
		rod("#F2C14E",v3(0,1.0,.04),v3(sin(a)*.58,1.+cos(a)*.58,.04),.022,"Gold")
		put(X(v3(sin(a)*.60,1.+cos(a)*.60,.04),Vector3(0,0,-rad_to_deg(a)-90)),func():
			tube(sweet(k),v3(0,-.14),.07,.28,"Satin")
			for i in 5:cord(c("#FFF0A8","Glow"),[v3(0,.15),v3(.12*sin(i-2.),.36+.05*(i%2),.08*cos(i*2.))],[.016,.012,.006]))
	cord(c("#C9464F","Satin"),rim(.58,44,.04).map(func(q):return q+v3(0,1.0)),.026,true)
	emb("star",v3(0,1.0,.12),.34)
	rest()
func n_musicbox_dancer()->void:
	tube("#B9785A",V,.72,.10,"Satin")
	move(V)
	tube("#F9DCE4",v3(0,.10),.66,.12,"Porcelain")
	cord(c("#F2C14E","Gold"),ring(.66,50).map(func(q):return q+v3(0,.21)),.035,true)
	round_(10,.56,.23,func(i,p,a):emb("note" if i%2 else "rose",p,.17,Vector3(-90,0,-a)))
	lathe_dancer(v3(0,.22,-.34),.72)
	pillow("#F7B8C8",v3(0,.24,.22),Vector3(.46,.10,.42),"heart")
	seat(v3(0,.32,.22))
func n_musicbox_comb()->void:
	box("#B9785A",v3(0,.20),Vector3(1.60,.40,.70),"Satin")
	for i in 8:
		on("N%d"%i)
		box("#F2C14E",v3(-.63+.18*i,.47,.02),Vector3(.13,.06,.62-.045*i),"Gold")
		blob(sweet(i),v3(-.63+.18*i,.53,.24-.022*i),Vector3.ONE*.10,"Shiny")
	rest()
	rod("#F7B8C8",v3(-.74,.42,-.33),v3(.74,.42,-.33),.05,"Satin")
	grin(v3(0,.20,.36),.34)
func n_whale_spout()->void:
	slab_("#8FD6E8","cloud",V,Vector2(1.4,1.2),.08,"Shiny")
	move(V)
	lathe("#DDF6FF",[0,0,.14,0,.12,.20,.26,.32,.50,.38,.46,.46,0,.46],"Glass",9,.06)
	for k in 9:
		var a:=k*TAU/9.
		cord(c("#BFEBFF","Glass"),smooth([v3(sin(a)*.38,.42,cos(a)*.38),v3(sin(a)*.60,.50,cos(a)*.60),v3(sin(a)*.66,.20,cos(a)*.66)]),[.06,.05,.03])
		blob("#FFFFFF",v3(sin(a)*.66,.16,cos(a)*.66),Vector3.ONE*.07,"Glow")
	pillow("#FFD9E6",v3(0,.46),Vector3(.60,.12,.60),"flower")
	seat(v3(0,.54,0))
func n_whale_ribs()->void:
	for k in [-1.,1.]:rod("#F7C2CC",v3(-.84,.34,k*.20),v3(.84,.30,k*.14),.045,"Satin")
	for x in [-.76,.76]:for z in [-.18,.18]:rod("#F7C2CC",v3(x,0,z),v3(x,.34,z),.045,"Satin")
	for i in 7:
		on("N%d"%i)
		var x:=-.72+.24*i
		var l:=.46-.035*i
		cord(c("#FFF3E6","Satin"),smooth([v3(x,.40,-l),v3(x,.48,0),v3(x,.40,l)]),[.07,.055,.07])
		for z in [-l,l]:for e in [-.035,.035]:blob("#FFF3E6",v3(x+e,.40,z),Vector3.ONE*.11,"Satin")
		blob(sweet(i),v3(x,.535,0),Vector3(.09,.03,.09),"Shiny")
	rest()
func n_moonroom_cradle()->void:
	move(v3(0,.10))
	var outer:=range(21).map(func(i):return v3(0,.78-.72*sin(PI*i/20.),-.74*cos(PI*i/20.)))
	for k in range(-5,6):cord(c("#F7EBC2","Satin"),outer.map(func(q):return v3(k*.13,q.y+.012*k*k,q.z)),[.03,.09,.11,.09,.03])
	for k in [-1.,1.]:
		cord(c("#F2C14E","Gold"),outer.map(func(q):return v3(k*.68,q.y+.34,q.z)),[.02,.03,.03,.03,.02])
		emb("star",v3(k*.70,1.16,-.74),.30)
	pillow("#C9C2F2",v3(0,.30),Vector3(1.10,.18,.74))
	pillow("#FFFFFF",v3(0,.48,-.34),Vector3(.66,.16,.26),"cloud")
	grin(v3(0,.40,.66),.26)
	seat(v3(0,.40,.06))
func n_moonroom_mobile()->void:
	lathe("#8C8AD0",[0,0,.34,0,.36,.07,.10,.14,.045,.3,.04,1.9,0,1.92],"Satin")
	move(v3(0,1.9))
	emb("crescent",v3(0,2.08),.46)
	for k in 3:cord(c("#F2C14E","Gold"),smooth([v3(sin(k*TAU/6.)*.56,1.80,cos(k*TAU/6.)*.56),v3(0,1.90),v3(-sin(k*TAU/6.)*.56,1.80,-cos(k*TAU/6.)*.56)]),.02)
	round_(6,.56,1.80,func(i,p,a):
		var h=1.24-.22*(i%3)
		rod("#F2D58A",p,Vector3(p.x,h,p.z),.007,"Gold")
		emb(["star","planet","rocket","star","cloud","heart"][i],Vector3(p.x,h-.10,p.z),.28,Vector3(0,a,0)))
	rest()

# --- the way in, and the way back out -------------------------------------------
func tiny_door(look:Array)->void:
	var hex:String=look[0]
	A=hex
	for k in 9:blob(["#8FC97A","#A5D88A","#7CB56A"][k%3],v3(.30*sin(k*2.4)*sqrt((k+1)/9.),.10+.16*cos(k*.9)*.5,-.15+.04*cos(k*2.4)),Vector3(.26,.24,.18),"Fluff")
	pad(c("#FFF0C2","Glow"),"round",X(v3(0,.26,.055)),Vector2(.37,.37),.01,32)
	box("#FFF0C2",v3(0,.13,.05),Vector3(.37,.26,.03),"Glow")
	put(X(v3(0,0,.07),V,.5),func():door(V,Vector2(.62,.84),hex,look[1]))
	blob("#EDC062",v3(.105,.17,.115),Vector3.ONE*.032,"Gold")
	for k in 3:emb(["toadstool","daisy","toadstool"][k],v3([-.26,.28,.33][k],[.09,.07,.17][k],.10),[.17,.13,.12][k])
	for k in 3:pad(c("#FFF9F2","Satin"),"round",up(v3(.03*(k%2),.004,.26+.11*k)),Vector2(.14,.09),.012,20)
	rod("#8A6448",v3(-.20,.44,.08),v3(-.20,.40,.16),.008)
	glow(v3(-.20,.37,.16),.05,"#FFE08A")
func n_out()->void:
	A="#FFD35C"
	B="#FFF0C2"
	for k in [-1.,1.]:cord(c("#FFF9F2","Satin"),smooth([v3(k*.56,0),v3(k*.56,1.0),v3(k*.36,1.5),v3(0,1.68)],7),.09)
	pad(c("#FFF0C2","Glow"),"round",X(v3(0,1.04,-.03)),Vector2(.98,.98),.02)
	box("#FFF0C2",v3(0,.52,-.03),Vector3(.98,1.04,.03),"Glow")
	for k in 6:emb(["star","heart","blossom"][k%3],v3([-.56,.56,-.50,.50,-.24,.24][k],[.55,.55,1.16,1.16,1.52,1.52][k],.10),.22)
	move(v3(-.44,0))
	pad(c("#F28BA6","Satin"),"round",X(v3(0,1.02)),Vector2(.90,.90),.05)
	box("#F28BA6",v3(0,.52),Vector3(.90,1.04,.08),"Satin")
	pane(v3(0,1.08,.05),Vector2(.34,.34),0.,"heart")
	grin(v3(0,.56,.05),.34)
	blob("#EDC062",v3(.34,.60,.08),Vector3.ONE*.09,"Gold")
	rest()

# --- wands: three colours the player picks, about 30 cm -----------------------------
func wand(row:Array)->void:
	var a:String=Craft.PARTS[0]
	var b:String=Craft.PARTS[1]
	var d:String=Craft.PARTS[2]
	var h:=.20
	match row[2]:
		"twist":for k in 2:cord(c([a,d][k],"Satin"),range(30).map(func(i):return v3(.0055*sin(i*.62+k*PI),h*i/29.,.0055*cos(i*.62+k*PI))),.0065)
		"pearls":
			for i in 11:blob([a,b][i%2],v3(0,.008+h*i/11.),Vector3.ONE*.021,"Pearl")
		"stripe":for i in 10:rod([a,b][i%2],v3(0,h*i/10.),v3(0,h*(i+1)/10.),.0085,"Candy")
		"dipper":
			rod(a,V,v3(0,h),.006)
			for i in 5:lathe(b,[0,.13+.014*i,.017-.002*absf(i-2),.134+.014*i,.017-.002*absf(i-2),.139+.014*i,0,.143+.014*i],"Satin")
		"ribbon":
			rod(a,V,v3(0,h),.007,"Satin")
			cord(c(b,"Satin"),range(50).map(func(i):return v3(.010*sin(i*.7),h*i/49.,.010*cos(i*.7))),.0035)
			for k in [-1.,1.]:cord(c(d,"Satin"),smooth([v3(0,h*.92),v3(k*.03,h*.75,.01),v3(k*.02,h*.55,.02),v3(k*.045,h*.38,.01)]),[.005,.006,.003])
		"needle":
			lathe(a,[0,0,.003,.03,.008,.10,.008,h,0,h+.002],"Silver")
			cord(c(b,"Satin"),smooth([v3(0,h*.9),v3(.04,h*.7,.01),v3(-.03,h*.5,.02),v3(.03,h*.3,.01),v3(0,h*.12,.02)]),.003)
		"quill":
			rod(d,V,v3(0,h),.0045)
			for k in [-1.,1.]:for i in 7:petal(c(a,"Satin"),X(v3(0,.055+.018*i),Vector3(0,0,-k*(58-3*i))),.016,.040+.003*i,.1)
		"branch":
			cord(c(a),smooth([v3(0,0),v3(.007,h*.4),v3(-.005,h*.7),v3(0,h)]),[.009,.008,.006])
			for k in 4:
				var s:=-1. if k%2 else 1.
				cord(c(a),[v3(0,.05+.035*k),v3(s*.03,.07+.035*k,.005)],[.005,.003])
				blob(b,v3(s*.032,.073+.035*k,.005),Vector3.ONE*.013,"Pearl")
		"hook":
			cord(c(a,"Shiny"),smooth([v3(.045,.030),v3(.040,.004),v3(.014,.0),v3(0,.03),v3(0,.1),v3(0,h)],8),.0075)
			for i in 3:lathe(b,[0,.07+.045*i,.011,.072+.045*i,.011,.080+.045*i,0,.082+.045*i],"Satin")
		"carrot":
			lathe(a,[0,0,.006,.01,.016,.12,.021,h-.01,.010,h,0,h],"Satin")
			for i in 6:leaf(c(b),X(v3(0,h-.004),Vector3(-25,i*60,0)),.045)
		"icicle":
			turn(c(a,"Glass"),v2([0,0,.008,.06,.015,h-.01,0,h]),6)
			for i in 4:blob(b,v3(.012*sin(i*2.),.05+.04*i,.012*cos(i*2.)),Vector3.ONE*.008,"Glow")
		"spoon":
			rod(a,v3(0,.05),v3(0,h),.006,"Shiny")
			blob(a,v3(0,.028),Vector3(.036,.054,.014),"Shiny")
			blob(b,v3(0,.030,.006),Vector3(.026,.038,.010),"Shiny")
		"bamboo":
			for i in 4:
				tube(a,v3(0,h*i/4.),.0085,h/4.-.002,"Satin")
				lathe(a,[0,h*(i+1)/4.-.004,.011,h*(i+1)/4.-.002,0,h*(i+1)/4.],"Satin")
			leaf(c(b,"Satin"),X(v3(.008,.11),Vector3(0,0,-60)),.05)
		"fringe":
			rod(a,V,v3(0,h),.0065,"Satin")
			for i in 24:cord(c([b,d][i%2],"Glow"),[v3(0,h*.45+.0045*i),v3(.022*sin(i*2.4),h*.47+.0045*i,.022*cos(i*2.4))],[.002,.0012])
	# Every one has a collar, two little wings and a topper with a glow behind it.
	lathe(b,[0,h-.006,.014,h-.003,.016,h+.004,.010,h+.010,0,h+.010],"Gold")
	for k in [-1.,1.]:petal(c(d,"Pearl"),X(v3(k*.010,h+.004),Vector3(0,0,-k*66)),.030,.052,.2)
	pad(c(b,"Glow"),"star",X(v3(0,h+.050,-.010)),Vector2(.105,.105),.006,50,true)
	emb(row[1],v3(0,h+.050),.078)
	for k in 3:blob(d,v3(.055*sin(k*TAU/3.+.5),h+.05+.055*cos(k*TAU/3.+.5),.004),Vector3.ONE*.011,"Glow")

## Five shapes of caught light.
func glimmer(n:int)->void:
	A=sweet(n)
	B="#FFF6D0"
	pad(c("#FFF0A8","Glow"),["star","heart","flower","drop","cloud"][n],X(V),Vector2(.17,.17),.05,50,true)
	blob("#FFFFFF",V,Vector3.ONE*.085,"Glow")
	grin(v3(0,0,.05),.09)
	for k in [-1.,1.]:petal(c("#FFFFFF","Glass"),X(v3(k*.05,.02,-.02),Vector3(0,0,-k*58)),.07,.12,.2)
	for k in 3:blob(A,v3(.12*sin(k*TAU/3.),.12*cos(k*TAU/3.)),Vector3.ONE*.02,"Glow")

func q_wandbook()->void:
	put(X(v3(-.02,-.06),Vector3(0,0,-32),1.),func():wand(Magic.WANDS.star))
	for k in 3:emb("star",v3([.10,-.09,.11][k],[-.02,.10,.14][k],.01),[.05,.04,.035][k])
func q_secrets()->void:
	tiny_door(["#F28BA6","key"])
	glimmer_at(v3(.24,.50,.05))
func glimmer_at(p:Vector3)->void:put(X(p),func():glimmer(0))

# --- what the spells bring along: one metre wide, sized in play ---------------------------
func b_face()->void:
	for k in [-1.,1.]:
		blob("#4A2C38",v3(k*.25,.04),Vector3(.15,.21,.06),"Shiny")
		blob("#FFFFFF",v3(k*.25+.03,.10,.03),Vector3(.055,.065,.03),"Glow")
		blob("#FFFFFF",v3(k*.25-.03,.0,.03),Vector3(.03,.035,.02),"Glow")
		blob("#F79AA8",v3(k*.40,-.12),Vector3(.19,.10,.03),"Satin")
		cord(c("#4A2C38"),smooth([v3(k*.17,.21),v3(k*.25,.25),v3(k*.33,.22)]),.012)
	pad(c("#8A3048","Satin"),"heart",X(v3(0,-.13),Vector3(0,0,180)),Vector2(.20,.19),.02)
	blob("#F28BA6",v3(0,-.155,.02),Vector3(.10,.06,.02),"Satin")
func b_hat()->void:
	lathe("#F28BA6",[0,0,.34,0,.35,.03,.16,.50,0,.86],"Satin")
	for i in 5:cord(c(["#FFD35C","#FFFFFF","#8FC0F5"][i%3],"Satin"),range(16).map(func(j):
		var t=j/15.
		var a=i*TAU/5.+t*2.
		var r=.35*(1.-t)+.01
		return v3(sin(a)*r,.03+.80*t,cos(a)*r)),[.022,.014,.006])
	round_(16,.34,.03,func(i,p,_a):blob(["#FFFFFF","#FFF1C2"][i%2],p,Vector3.ONE*.12,"Fluff"))
	emb("star",v3(0,.92),.30)
	emb("heart",v3(0,.26,.25),.17,Vector3(-20,0,0))
func b_boot()->void:
	blob("#E9394F",v3(0,.16,.10),Vector3(.44,.34,.66),"Shiny")
	lathe("#E9394F",[0,.10,.18,.12,.17,.50,.20,.54,0,.54],"Shiny")
	lathe("#FFFFFF",[.17,.47,.23,.50,.22,.60,.15,.60],"Fluff")
	blob("#8A2A3A",v3(0,.02,.08),Vector3(.44,.07,.66))
	bow(c("#FFD35C","Satin"),X(v3(0,.33,.30)),.30)
func b_cloud()->void:
	for k in 7:blob("#FFFFFF",v3(-.36+.12*k,.06*sin(k*1.3),.04*cos(k*2.)),Vector3(.40,.34+.06*(k%2),.34),"Fluff")
	grin(v3(0,-.01,.20),.36)
	for k in 6:cord(c(["#FF8F9C","#FFC27A","#FFE88A","#A8E0A8","#9CCBF5","#C9A8F0"][k],"Satin"),range(17).map(func(i):return v3(-cos(PI*i/16.)*(.46-.035*k),.02+sin(PI*i/16.)*(.52-.035*k),-.12)),.020)
	for k in 6:pad(c("#7CC6E8","Shiny"),"drop",X(v3(-.32+.128*k,-.30-.10*(k%3),.02)),Vector2(.075,.11),.03,20,true)
func b_balloons()->void:
	for k in 3:
		var p:=v3([-.24,.25,0.][k],[.66,.72,.96][k],[.05,0,-.08][k])
		cord(c("#FFF9F2"),smooth([V,v3(p.x*.3,.28,.02),p-v3(0,.20)]),.007)
		lathe_balloon(p,["#F28BA6","#8FC0F5","#FFD35C"][k])
		if k<2:grin(p+v3(0,.0,.165),.20)
	bow(c("#F28BA6","Satin"),X(v3(0,.04,.02)),.20)
func lathe_balloon(p:Vector3,hex:String)->void:
	put(X(p),func():lathe(hex,[0,-.23,.03,-.235,.02,-.20,.10,-.14,.175,.0,.16,.12,.09,.20,0,.22],"Shiny"))
