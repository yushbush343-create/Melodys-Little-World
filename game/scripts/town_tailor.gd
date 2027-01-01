extends "res://scripts/find_tailor.gd"
## The 20 cake islands and the 80 things to use on them, in metres.
## "Move" is the part that turns, tips or flies; "Seat" is where Melody sits.
var hue := "" # the place being made

func make(kind:String,id:String)->Node3D:
	if kind not in ["place","spot"]:return super(kind,id)
	start({"Strawberry":"#E9394F","Seeds":"#FFE39A","Leaves":"#6FAE62"})
	on("Stand")
	hue=id.get_slice("_",0)
	if kind=="spot":call("s_"+id)
	else:
		island(Town.PLACES[id])
		here(Vector3(Town.HOUSE.x,0,Town.HOUSE.y),24,1.,func():call("l_"+id))
		var deco:Array=Town.DECO[id]
		for i in Town.TALL.size():deco_at(deco[0][i%deco[0].size()],Town.TALL[i],i)
		for i in Town.LOW.size():deco_at(deco[1][i%deco[1].size()],Town.LOW[i],i+3)
	finish()
	for m in piece.find_children("*","MeshInstance3D",true,false):m.layers=1
	return piece

func deco_at(recipe:String,where:Array,seed_:int)->void:
	w=Array(recipe.split(" "))
	B=w[-1]
	A=w[-2]
	here(Vector3(where[0],0,where[1]),[20,-35,60,10,-15,40,75][seed_%7],[1.,.88,1.08,.95][seed_%4],func():call("d_"+w[0]))

# --- bricks to build with ------------------------------------------------------------
func here(p:Vector3,turn_:float,size:float,go:Callable)->void:put(X(p,Vector3(0,turn_,0),size),go)
func move(pivot:Vector3)->void:
	var ground:=at
	on("Move")
	node.transform=ground*Transform3D(Basis.IDENTITY,pivot)
	at=Transform3D(Basis.IDENTITY,-pivot)
func rest()->void:on("Stand")
func seat(p:Vector3,turn_:=0.)->void:
	var s:=Marker3D.new()
	s.name="Seat"
	s.position=at*p
	s.rotation.y=deg_to_rad(turn_)
	node.add_child(s)

func box(hex:String,p:Vector3,size:Vector3,surface:="Soft",turn_:=V)->void:
	put(X(p,turn_),func():
		var line:=outline("square",32)
		var r:=minf(size.z,minf(size.x,size.y))*.16
		var rows:=[]
		for k in [[-.5,-1.,0.],[-.5,1.,.0],[-.5,.3,.3],[-.5,0.,1.],[.5,0.,1.],[.5,.3,.3],[.5,1.,0.],[.5,-1.,0.]]:
			rows.append(line.map(func(q):return V if false else (v3(0,0,k[0]*size.z) if k[1]<0. else v3(q.x*(size.x-2.*r*k[1]),q.y*(size.y-2.*r*k[1]),signf(k[0])*(size.z*.5-r+r*(1.-k[2] if k[2]<1. else 0.))))))
		sheet(c(hex,surface),rows))

func tube(hex:String,p:Vector3,r:float,h:float,surface:="Soft",top:=-1.)->void:
	var t:=r if top<0. else top
	put(X(p),func():lathe(hex,[0,0,r*.96,0,r,h*.05,t,h*.95,t*.96,h,0,h],surface))
func spire(hex:String,p:Vector3,r:float,h:float,surface:="Soft",folds:=0)->void:put(X(p),func():lathe(hex,[0,-.02,r*.9,-.04,r,.0,r*.52,h*.42,r*.14,h*.86,0,h],surface,folds,.05 if folds else 0.))
func dome(hex:String,p:Vector3,r:float,h:float,surface:="Soft",folds:=0)->void:put(X(p),func():lathe(hex,[0,0,r,0,r*.98,h*.24,r*.80,h*.62,r*.46,h*.90,0,h],surface,folds,.05 if folds else 0.))
func rod(hex:String,a:Vector3,b:Vector3,r:float,surface:="Soft")->void:cord(c(hex,surface),[a,b],r,false,10)

func pane(p:Vector3,size:Vector2,turn_:=0.,kind:="round")->void:
	put(X(p,Vector3(0,turn_,0)),func():
		pad(c("#FFE7A8","Glow"),kind,X(V),size,.02,32)
		cord(c("#FFF9F2","Satin"),outline(kind,32).map(func(q):return v3(q.x*size.x*1.06,q.y*size.y*1.06,.015)),.032*sqrt(size.x*1.6),true)
		rod("#FFF9F2",v3(0,-size.y*.5,.02),v3(0,size.y*.5,.02),.012,"Satin")
		rod("#FFF9F2",v3(-size.x*.5,0,.02),v3(size.x*.5,0,.02),.012,"Satin")
		box("#C98F62",v3(0,-size.y*.62,.09),Vector3(size.x*1.2,.09,.16))
		for i in 4:blob([A if A else "#F28BA6","#FFD35C","#FFFFFF","#F28BA6"][i],v3((i-1.5)*size.x*.28,-size.y*.50,.10),Vector3.ONE*.085,"Fluff"))

func door(p:Vector3,size:Vector2,hex:String,motif_:String)->void:
	put(X(p),func():
		pad(c(hex,"Satin"),"round",X(v3(0,size.y*.62)),Vector2(size.x,size.x),.05,32)
		box(hex,v3(0,size.y*.31,.0),Vector3(size.x,size.y*.62,.09),"Satin")
		cord(c("#FFF9F2","Satin"),smooth([v3(-size.x*.54,0,.03),v3(-size.x*.54,size.y*.60,.03),v3(-size.x*.36,size.y*.62+size.x*.38,.03),v3(0,size.y*.62+size.x*.54,.03),v3(size.x*.36,size.y*.62+size.x*.38,.03),v3(size.x*.54,size.y*.60,.03),v3(size.x*.54,0,.03)]),.045)
		pad(c("#FFE7A8","Glow"),"heart",X(v3(0,size.y*.70,.045)),Vector2(size.x*.42,size.x*.42),.02)
		blob("#EDC062",v3(size.x*.34,size.y*.36,.07),Vector3.ONE*.07,"Gold")
		emb(motif_,v3(0,size.y*.34,.09),size.x*.44)
		box("#E9D3C0",v3(0,.03,.24),Vector3(size.x*1.4,.07,.42)))

func sign_(p:Vector3,wide:float,hex:String,motif_:String,turn_:=0.)->void:
	put(X(p,Vector3(0,turn_,0)),func():
		box(hex,V,Vector3(wide,wide*.46,.08),"Satin")
		cord(c("#EDC062","Gold"),outline("square",40).map(func(q):return v3(q.x*wide*.94,q.y*wide*.40,.045)),.014,true)
		emb(motif_,v3(0,0,.09),wide*.36)
		for k in [-1.,1.]:emb("heart",v3(k*wide*.32,0,.07),wide*.13))

func bulbs(a:Vector3,b:Vector3,n:int,sag:=.35,flags:=false)->void:
	var line:=range(17).map(func(i):return a.lerp(b,i/16.)-v3(0,sag*sin(PI*i/16.)))
	cord(c("#8A6A5A"),line,.010)
	for i in n:
		var p:Vector3=a.lerp(b,(i+.5)/n)-v3(0,sag*sin(PI*(i+.5)/n))
		var hex:String=["#FFD35C","#FF9FBE","#8FD6E8","#9BDDAE"][i%4]
		if flags:
			var side:=(b-a).normalized()*.10
			sheet(c(hex,"Satin"),[[p-side,p+side],[p-v3(0,.20),p-v3(0,.20)]],false)
		else:blob(hex,p-v3(0,.06),Vector3(.09,.11,.09),"Glow")

func awning(p:Vector3,wide:float,deep:float,a:String,b:String,n:=8)->void:
	put(X(p),func():
		for i in n:
			var x:=-wide*.5+wide*(i+.5)/n
			var h:=wide/n*.5
			sheet(c([a,b][i%2],"Satin"),[[v3(x-h,.24),v3(x+h,.24)],[v3(x-h,.12,deep*.6),v3(x+h,.12,deep*.6)],[v3(x-h,-.02,deep),v3(x+h,-.02,deep)],[v3(x-h*.9,-.14,deep+.02),v3(x+h*.9,-.14,deep+.02)],[v3(x-h*.3,-.20,deep+.02),v3(x+h*.3,-.20,deep+.02)]],false))

func pillow(hex:String,p:Vector3,size:Vector3,shape_:="square")->void:
	put(X(p),func():
		pad(c(hex,"Satin"),shape_,up(V),Vector2(size.x,size.z),size.y,36,true)
		cord(c("#FFF9F2","Satin"),outline(shape_,36).map(func(q):return Vector3(q.x*size.x,.0,q.y*size.z)),.014,true))
func dots(n:int,wide:Vector2,go:Callable)->void:
	for i in n:go.call(i,v3(sin(i*2.4)*wide.x*sqrt((i+.5)/n),0,cos(i*2.4)*wide.y*sqrt((i+.5)/n)))
func puff_smoke(p:Vector3,hex:="#FFFFFF")->void:
	for i in 4:blob(hex,p+v3(.07*i,.18*i,-.03*i),Vector3.ONE*(.17+.06*i),"Fluff")
func ripple(p:Vector3,r:float,hex:="#FFFFFF")->void:
	for i in 2:cord(c(hex,"Glow"),ring(r*(1.+.35*i)).map(func(q):return q+p),.010,true)
func pond(p:Vector3,size:Vector2,hex:="#8FD6E8",shape_:="round")->void:
	put(X(p),func():
		pad(c(hex,"Shiny"),shape_,up(v3(0,.012)),size,.022,44)
		cord(c("#FFFFFF","Fluff"),outline(shape_,44).map(func(q):return Vector3(q.x*size.x*.94,.03,q.y*size.y*.94)),.018,true)
		for i in 5:blob("#FFFFFF",v3(sin(i*2.4)*size.x*.28,.036,cos(i*2.4)*size.y*.28),Vector3(.20,.006,.05),"Glow"))

# --- the ground: a slab of cake with icing on top ------------------------------------------
func island(place:Dictionary)->void:
	var top:String=place.cake[0]
	var crumb:String=place.cake[1]
	var trail:String=place.cake[2]
	var size:=Vector2(14.6,12.8)
	var line:=outline("square",120)
	var at_=func(k:float,y:float,q:Vector2)->Vector3:return Vector3(q.x*size.x*k,y,q.y*size.y*k)
	var spin=func(q:Vector2)->float:return atan2(q.x,q.y)
	sheet(c(top),[line.map(func(_q):return V),line.map(func(q):return at_.call(.5,0,q)),line.map(func(q):return at_.call(.97,0,q)),line.map(func(q):return at_.call(1.,-.05,q)),
		line.map(func(q):return at_.call(1.008,-.22-.16*absf(sin(spin.call(q)*11.))-.10*sin(spin.call(q)*5.),q)),line.map(func(q):return at_.call(.992,-.24-.16*absf(sin(spin.call(q)*11.))-.10*sin(spin.call(q)*5.),q))])
	sheet(c(crumb),[line.map(func(q):return at_.call(.985,-.1,q)),line.map(func(q):return at_.call(.975,-.62,q))])
	sheet(c(trail,"Fluff"),[line.map(func(q):return at_.call(.980,-.58,q)),line.map(func(q):return at_.call(.996,-.66,q)),line.map(func(q):return at_.call(.980,-.74,q))])
	sheet(c(crumb),[line.map(func(q):return at_.call(.975,-.72,q)),line.map(func(q):return at_.call(.93,-1.15,q)),line.map(func(_q):return v3(0,-1.2))])
	for i in 40:
		var q:Vector2=line[i*3]
		blob([trail,"#F28BA6","#FFD35C"][i%3],at_.call(.994,-.06,q),Vector3.ONE*(.16+.05*(i%2)),"Shiny")
	# A round square to arrive on and stones that lead to the door.
	pad(c(trail,"Satin"),"scallop",up(v3(.4,.004,1.0)),Vector2(4.6,4.0),.018,64)
	pad(c(tone(trail,-.05),"Satin"),"flower",up(v3(.4,.016,1.0)),Vector2(2.5,2.2),.014,60)
	for i in 9:
		var t:=i/8.
		var p:=v3(.5,0,5.6).lerp(v3(.4,0,3.1),t*2.) if i<4 else v3(-1.3,0,-.4).lerp(v3(-2.8,0,-1.6),(i-4)/4.)
		pad(c(tone(trail,-.03 if i%2 else .1),"Satin"),["cloud","round","scallop"][i%3],up(p+v3(.10*(-1 if i%2 else 1),.004,0),i*40),Vector2(.66,.50),.028,30)
	var green:=tone(top,-.09)
	dots(70,Vector2(6.4,5.4),func(i,p):
		if absf(p.x-.4)<2.4 and absf(p.z-1.)<2.1:return
		if i%7==0:put(X(p),func():daisy(c("#FFFFFF" if i%2 else "#FFD9E6"),c("#FFD35C"),X(v3(0,.05,0),Vector3(-80,0,0)),.16))
		else:
			for k in 3:petal(c(green if i%3 else tone(top,.25)),X(p+v3((k-1)*.04,0),Vector3(8*(k-1),i*50,-22*(k-1))),.05,.10+.03*(i%3),.2,.9))

# --- things that stand around --------------------------------------------------------------
func trunk(hex:String,h:float,r:=.11)->void:
	cord(c(hex),smooth([v3(.02,0),v3(-.05,h*.5,.02),v3(.02,h)]),[r*1.5,r,r*.8])
	for i in 4:cord(c(hex),smooth([v3(0,.12),Vector3(sin(i*1.6)*r*2.4,.0,cos(i*1.6)*r*2.4)]),[r*.8,r*.5,r*.2])
func crown_of(p:Vector3,size:float,hex:String,n:=9,surface:="Fluff")->void:
	blob(hex,p,Vector3.ONE*size,surface)
	for i in n:
		var y:=1.-1.7*(i+.5)/n
		var r:=sqrt(1.-y*y)
		blob(tone(hex,.10 if y>.1 else -.06),p+Vector3(sin(i*2.4)*r,y*.8,cos(i*2.4)*r)*size*.42,Vector3.ONE*size*(.50+.08*(i%3)),surface)
func d_lolly()->void:
	rod("#FFF9F2",V,v3(0,1.5),.05,"Shiny")
	put(X(v3(0,1.95),Vector3(0,28,0),1.15),func():emb("lollipop",v3(0,-.18),1.5))
	grin(v3(.05,1.95,.24),.3)
func d_lamp()->void:
	lathe(A if A.begins_with("#") else B,[0,0,.18,0,.20,.05,.09,.12,.05,.22,.045,1.5,.07,1.54,0,1.55],"Shiny")
	cord(c(B,"Shiny"),smooth([v3(0,1.5),v3(.10,1.78),v3(.34,1.80),v3(.40,1.64)]),.028)
	put(X(v3(.40,1.32)),func():
		lathe("#FFE7A8",[0,0,.09,.0,.14,.10,.10,.24,0,.25],"Glow")
		lathe(B,[.13,.20,.15,.24,.05,.32,0,.33],"Shiny")
		glow(v3(0,.10),.12,"#FFF6D0"))
	emb(word(1) if w.size()>2 else "heart",v3(-.02,1.72,.06),.30)
	bow(c("#F28BA6","Satin"),X(v3(0,.95,.05)),.28)
func d_puffs()->void:
	trunk(B,1.0)
	crown_of(v3(0,1.55),1.15,A)
	grin(v3(.06,1.5,.60),.5)
	for i in 6:blob("#FFFFFF",v3(sin(i*2.4)*.5,1.6+.4*cos(i*1.7),.40+.14*cos(i)),Vector3.ONE*.10,"Pearl")
func d_oak()->void:
	trunk(B,1.0,.14)
	crown_of(v3(0,1.62),1.25,A,12)
	for i in 5:emb(["cherry","acorn","blossom","bird","peach"][i],v3(sin(i*1.3)*.55,1.35+.2*(i%3),.55),.20)
func d_blossom()->void:
	cord(c(B),smooth([v3(.05,0),v3(-.10,.6),v3(.10,1.1),v3(.0,1.5)]),[.16,.10,.06])
	for k in [-1.,1.]:cord(c(B),smooth([v3(.02,.9),v3(k*.35,1.25),v3(k*.6,1.35)]),[.07,.05,.03])
	for s in [[0,1.75,.95],[-.55,1.5,.75],[.55,1.52,.78],[.1,1.45,.8]]:blob(A,v3(s[0],s[1],.05*s[0]),Vector3(s[2],s[2]*.72,s[2]),"Fluff")
	for i in 16:blossom(c(tone(A,.3)),c("#F0718F"),lie(v3(sin(i*2.4)*.75,1.6+.32*cos(i*1.9),.42+.12*sin(i)),v3(sin(i*2.4)*.4,.3,1)),.19)
	for i in 6:petal(c(A),X(v3(sin(i)*.6,.02,cos(i*1.7)*.4+.3),Vector3(-84,i*60,0)),.09,.10,.2)
func d_pine(snowy:=false)->void:
	tube(B,V,.11,.5)
	for i in 4:
		put(X(v3(0,.35+.42*i)),func():
			lathe(tone(A,.05*i),[0,.0,.66-.14*i,-.04,.62-.14*i,.06,.20-.03*i,.42,0,.50],"Soft",11,.12)
			if snowy:lathe("#FFFFFF",[.46-.10*i,.18,.44-.10*i,.24,.20-.03*i,.45,0,.53],"Fluff",7,.16)
			for k in 5:blob(["#F0566F","#FFD35C","#8FC0F5"][(i+k)%3],Vector3(sin(k*1.26+i)*(.60-.13*i),.02,cos(k*1.26+i)*(.60-.13*i)),Vector3.ONE*.08,"Shiny"))
	emb("star",v3(0,2.14),.30)
	grin(v3(0,.72,.42),.34)
func d_snowpine()->void:d_pine(true)
func d_palm()->void:
	cord(c(B),smooth([V,v3(.16,.7),v3(.06,1.5),v3(-.10,1.95)]),[.14,.10,.08])
	for i in 8:cord(c(tone(B,-.15)),ring(.115-.004*i,16).map(func(q):return q+v3([0,.07,.12,.14,.13,.10,.05,.0][i],.14+.22*i)),.014,true)
	for i in 8:
		put(X(v3(-.10,1.95),Vector3(0,45*i,0)),func():
			var line:=smooth([V,v3(0,.24,.42),v3(0,.10,.86),v3(0,-.26,1.12)],6)
			cord(c(tone(A,-.1)),line,[.03,.02,.006])
			for j in range(2,line.size()):
				for k in [-1.,1.]:petal(c(A),X(line[j],Vector3(100,k*52,0)),.10,.34-.010*j,.2,1.))
	for i in 3:
		blob("#8A5A3C",v3(-.10+.13*sin(i*2.1),1.84,.13*cos(i*2.1)),Vector3.ONE*.20,"Soft")
	grin(v3(-.02,1.84,.235),.14)
func d_parasol()->void:
	rod("#FFF9F2",V,v3(.18,2.0),.035)
	put(X(v3(.18,1.9),Vector3(0,0,-8)),func():
		for i in 8:
			var a:=TAU*i/8.
			var b:=TAU*(i+1)/8.
			sheet(c([A,B][i%2],"Satin"),[[v3(0,.36),v3(0,.36)],[Vector3(sin(a)*.5,.26,cos(a)*.5),Vector3(sin(b)*.5,.26,cos(b)*.5)],[Vector3(sin(a)*.95,.0,cos(a)*.95),Vector3(sin(b)*.95,.0,cos(b)*.95)],[Vector3(sin(a)*.96,-.10,cos(a)*.96),Vector3(sin(b)*.96,-.10,cos(b)*.96)]],false)
			blob("#FFD35C",Vector3(sin(a)*.96,-.12,cos(a)*.96),Vector3.ONE*.08,"Shiny")
		blob("#FFD35C",v3(0,.40),Vector3.ONE*.12,"Shiny"))
	box("#8FD6E8",v3(-.1,.03,.45),Vector3(.7,.03,1.1),"Fluff",Vector3(0,12,0))
	emb("starfish",v3(.5,.10,.5),.22,Vector3(-60,0,0))
func d_bamboo()->void:
	for i in 5:
		var p:=v3([-.32,.0,.30,-.12,.18][i],0,[.05,-.12,.08,.26,-.28][i])
		var h:float=[2.0,2.5,1.9,1.5,2.2][i]
		cord(c([A,B][i%2],"Shiny"),smooth([p,p+v3(.04,h*.5),p+v3(.14*sin(i),h)]),[.07,.06,.045])
		for j in 6:cord(c(tone(A,-.2)),ring(.068,14).map(func(q):return q+p+v3(.02+.02*sin(i)*j*.4,h*(j+.5)/6.5)),.010,true)
		for j in 5:petal(c(tone(A,.08*(j%2))),X(p+v3(.14*sin(i),h*(.62+.09*j)),Vector3(20*sin(j),j*77,-70+30*(j%3))),.12,.44,.2,1.)
func d_giant()->void:
	cord(c("#6FAE62"),smooth([V,v3(-.10,.6),v3(.05,1.45)]),[.07,.05,.045])
	for k in [-1.,1.]:petal(c("#8FCB7A"),X(v3(-.04,.30),Vector3(10,0,-k*58)),.34,.72,.25)
	put(X(v3(.05,1.55,.05),Vector3(-12,24,0)),func():
		for layer in 2:
			for i in 11:petal(c(A if layer==0 else tone(A,.25)),X(v3(0,0,.05*layer),Vector3(0,0,360.*(i+.5*layer)/11.))*X(v3(0,.12,0),Vector3(14+16*layer,0,0)),.30,.52-.13*layer,.2)
		blob(B,v3(0,0,.12),Vector3(.44,.44,.24),"Fluff")
		grin(v3(0,.0,.23),.42))
	emb("bee",v3(.5,1.8,.3),.24,Vector3(0,30,0))
func d_topiary()->void:
	lathe("#FFF3EA",[0,0,.24,0,.30,.34,.34,.38,.30,.38,.26,.34,0,.34],"Porcelain",8,.03)
	rod("#9A6A4A",v3(0,.3),v3(0,1.6),.04)
	for i in 3:crown_of(v3(0,.72+.52*i),.62-.13*i,A,10)
	for i in 3:cord(c(B,"Satin"),ring(.30-.06*i).map(func(q):return q+v3(0,.70+.52*i)),.03,true)
	bow(c(B,"Satin"),X(v3(0,1.98,.05)),.44)
	grin(v3(0,.74,.34),.3)
func d_books()->void:
	var y:=0.
	for i in 6:
		var h:float=[.20,.16,.24,.15,.20,.14][i]
		here(v3(0,y+h*.5),[8,-14,5,20,-10,12][i],1.,func():
			box([A,B,"#8FC0F5","#F2C14E","#9BDDAE","#F0718F"][i],V,Vector3(.86-.07*i,h,.62-.04*i),"Velvet")
			box("#FFF6E0",v3(.03,0,.03),Vector3(.84-.07*i,h*.68,.62-.04*i))
			for k in [-1.,1.]:rod("#EDC062",v3(-(.40-.035*i),k*h*.2,.32-.02*i),v3((.40-.035*i),k*h*.2,.32-.02*i),.008,"Gold"))
		y+=h
	emb("cat",v3(0,y+.24,.03),.52)
func d_blocks()->void:
	for i in 4:here(v3([-.24,.26,.0,.02][i],[.24,.24,.72,1.18][i],[.05,-.03,.0,.02][i]),[8,-12,20,-10][i],1.,func():
		var s:float=[.48,.48,.46,.42][i]
		box("#F7DDB5",V,Vector3.ONE*s)
		pad(c([A,B,"#FFD35C","#9BDDAE"][i],"Satin"),"square",X(v3(0,0,s*.5)),Vector2(s*.8,s*.8),.02,30)
		pad(c([B,A,"#C9A2E8","#F28BA6"][i],"Satin"),"square",X(v3(s*.5,0),Vector3(0,90,0)),Vector2(s*.8,s*.8),.02,30)
		emb(["heart","star","bunny","duck"][i],v3(0,0,s*.5+.05),s*.55))
func d_blocks2()->void:here(V,20,.7,d_blocks)
func d_balloons()->void:
	box("#F28BA6",v3(0,.14),Vector3(.34,.28,.34),"Satin")
	bow(c("#FFD35C","Satin"),X(v3(0,.28,.10),Vector3(-30,0,0)),.36)
	for i in 5:
		var p:=v3([-.34,.0,.36,-.16,.22][i],[1.55,1.9,1.6,1.25,1.3][i],[.0,-.1,.05,.24,.22][i])
		cord(c("#FFFFFF"),smooth([v3(0,.3),p*.6,p-v3(0,.26)]),.008)
		blob([A,B,"#FFD35C","#C9A2E8","#9BDDAE"][i],p,Vector3(.42,.50,.42),"Shiny")
		blob("#FFFFFF",p+v3(-.09,.12,.16),Vector3(.08,.12,.03),"Glow",Vector3(-20,-24,20))
		if i in [1,3,4]:grin(p+v3(0,0,.205),.26)
func d_sign()->void:
	rod(A,V,v3(0,1.7),.05)
	for i in 3:here(v3(0,1.45-.34*i),[16,-24,30][i],1.,func():
		box([B,"#8FC0F5","#FFD35C"][i],v3([.16,-.14,.10][i],0,.05),Vector3(.86,.24,.06),"Satin")
		emb(["heart","star","crescent"][i],v3([.16,-.14,.10][i],0,.11),.20))
	emb("bird",v3(0,1.86),.32)
func d_mailbox()->void:
	rod("#C98F62",V,v3(0,.75),.05)
	put(X(v3(0,1.05),Vector3(0,20,0)),func():
		box(A,V,Vector3(.52,.56,.70),"Shiny")
		put(X(v3(0,.27),Vector3(90,0,0)),func():cord(c(A,"Shiny"),[v3(0,-.33),v3(0,.33)],.255,false,24))
		box("#FFFFFF",v3(0,.10,.36),Vector3(.34,.05,.03))
		emb("letter",v3(.02,.20,.42),.30)
		grin(v3(0,-.10,.36),.34)
		rod("#FFD35C",v3(.28,.0,-.1),v3(.28,.46,-.1),.02)
		emb("heart",v3(.30,.48,-.1),.18))
	blob("#8FC97A",V,Vector3(.6,.14,.5),"Fluff")
	emb("daisy",v3(.22,.10,.18),.18)
func d_wheat()->void:
	for i in 13:
		var p:=v3(sin(i*2.4)*.30*sqrt(i/13.),0,cos(i*2.4)*.26*sqrt(i/13.))
		var tip:=p*1.7+v3(0,1.25+.22*(i%3))
		cord(c(B),smooth([p,p*1.1+v3(0,.7),tip]),.016)
		for j in 5:
			for k in [-1.,1.]:blob(A,tip+v3(k*.045,-.24+.07*j),Vector3(.06,.10,.06),"Satin",Vector3(0,0,-k*24))
	cord(c("#F28BA6","Satin"),ring(.20,24).map(func(q):return q+v3(0,.55)),.05,true)
	bow(c("#F28BA6","Satin"),X(v3(0,.55,.22)),.44)
func d_willow()->void:
	trunk(B,1.4,.14)
	blob(A,v3(0,1.75),Vector3(1.2,.7,1.2),"Fluff")
	for i in 18:
		var a:=TAU*i/18.
		var line:=smooth([Vector3(sin(a)*.30,1.95,cos(a)*.30),Vector3(sin(a)*.66,1.6,cos(a)*.66),Vector3(sin(a)*.74,1.0,cos(a)*.74),Vector3(sin(a+.1)*.70,.55+.15*(i%3),cos(a+.1)*.70)],4)
		cord(c(tone(A,-.08*(i%2))),line,[.03,.02,.006])
		for j in range(4,line.size(),2):leaf(c(tone(A,.12)),X(line[j],Vector3(0,i*20,150)),.17)
	grin(v3(0,1.0,.13),.22)
func d_reeds()->void:
	for i in 7:
		var p:=v3(sin(i*2.4)*.24,0,cos(i*2.4)*.20)
		var h:=.75+.12*(i%4)
		cord(c(A),smooth([p,p*1.2+v3(0,h*.6),p*1.5+v3(0,h)]),.018)
		if i%2==0:blob(B,p*1.5+v3(0,h+.08),Vector3(.10,.30,.10),"Velvet")
		petal(c(tone(A,.1)),X(p,Vector3(0,i*50,14)),.09,h*.9,.3,1.)
	pond(V,Vector2(1.1,.9))
	emb("frog",v3(.18,.11,.32),.26,Vector3(0,20,0))
func d_coral()->void:
	for i in 5:
		var a:=i*1.26
		cord(c([A,B][i%2],"Shiny"),smooth([V,Vector3(sin(a)*.22,.5,cos(a)*.18),Vector3(sin(a)*.45,1.1+.16*i,cos(a)*.3)]),[.13,.09,.07])
		for j in 3:
			var p:=Vector3(sin(a)*(.18+.10*j),.45+.28*j,cos(a)*(.15+.06*j))
			cord(c([A,B][i%2],"Shiny"),smooth([p,p+Vector3(cos(a)*.16,.12,.05),p+Vector3(cos(a)*.20,.30,.08)]),[.06,.05,.045])
			blob("#FFF6EE",p+Vector3(cos(a)*.20,.32,.08),Vector3.ONE*.11,"Pearl")
	grin(v3(.0,.42,.20),.3)
	emb("goldfish",v3(.45,1.3,.3),.30)
func d_kelp()->void:
	for i in 5:
		var x:=(i-2)*.17
		var line:=smooth(range(7).map(func(j):return v3(x+.10*sin(j*1.4+i),.30*j*(1.-.07*absf(i-2)),.10*cos(j+i))),4)
		cord(c(tone(A,-.08*(i%2)),"Satin"),line,[.05,.035,.01])
		for j in range(2,line.size(),2):petal(c(tone(A,.1*(j%4)*.5),"Satin"),X(line[j],Vector3(0,i*30,-60 if j%4 else 60)),.13,.26,.2,.7)
	for i in 5:blob("#DDF6FF",v3(sin(i*2.)*.4,.5+.32*i,.2),Vector3.ONE*(.10+.03*(i%3)),"Glass")
	emb("starfish",v3(.1,.12,.25),.26)
func d_toad()->void:
	put(X(v3(0,.80),V,1.6),func():
		w=["dome",".5","1","dots"]
		f_shroom())
func d_toads()->void:
	w=["bell",".7","3","plain"]
	put(X(v3(0,.33),V,.66),f_shroom)
func d_lanterns()->void:
	for k in [-1.,1.]:rod("#8A5A6A",v3(k*.55,0),v3(k*.55,2.1),.045)
	cord(c("#8A5A6A"),smooth([v3(-.75,2.0),v3(-.4,2.14),v3(.4,2.14),v3(.75,2.0)]),.05)
	for i in 3:put(X(v3((i-1)*.42,1.55-.10*(i%2)),V,2.),func():
		lathe([A,B,"#FFE58A"][i],[0,0,.040,.004,.075,.040,.086,.085,.072,.132,.040,.165,0,.168],"Glow",12,.03)
		cord(c(B,"Satin"),[V,v3(0,-.08)],[.010,.008,.003])
		smile(v3(0,.084,.086),.055,"#8B4A3C"))
	for k in [-1.,1.]:rod("#8A5A6A",v3(0,2.1),v3(k*.42,1.88),.008)
func d_tent()->void:
	for i in 12:
		var a:=TAU*i/12.
		var b:=TAU*(i+1)/12.
		var P_=func(t:float,r:float,y:float)->Vector3:return Vector3(sin(t)*r,y,cos(t)*r)
		sheet(c([A,B][i%2],"Satin"),[[v3(0,2.2),v3(0,2.2)],[P_.call(a,.30,1.75),P_.call(b,.30,1.75)],[P_.call(a,.78,1.25),P_.call(b,.78,1.25)],[P_.call(a,.80,1.10),P_.call(b,.80,1.10)]],false)
		if i not in [0,11]:sheet(c([B,A][i%2],"Satin"),[[P_.call(a,.70,1.22),P_.call(b,.70,1.22)],[P_.call(a,.74,0),P_.call(b,.74,0)]],false)
		blob("#FFD35C",P_.call(a,.80,1.07),Vector3.ONE*.10,"Gold")
	emb("star",v3(0,2.34),.30)
	emb("bear",v3(0,.36,.36),.62)
# Low ones.
func d_bush()->void:
	crown_of(v3(0,.24),.62,A,8)
	for i in 7:blossom(c(B),c("#FFE58A"),lie(v3(sin(i*2.4)*.34,.30+.13*cos(i*2.),.34),v3(sin(i*2.4)*.5,.5,1)),.17)
	grin(v3(0,.22,.42),.3)
func d_mug()->void:
	lathe(A,[0,0,.26,0,.30,.10,.32,.46,.29,.46,.27,.14,0,.12],"Porcelain")
	put(X(v3(0,.40)),func():lathe(B,[0,.02,.28,.02,.285,0],"Shiny"))
	cord(c(A,"Porcelain"),smooth([v3(.30,.38),v3(.50,.36),v3(.48,.14),v3(.29,.12)]),.045)
	for i in 5:blob("#FFF9F2",v3(sin(i*1.3)*.12,.46+.03*(i%2),cos(i*1.3)*.12),Vector3.ONE*.18,"Fluff")
	grin(v3(0,.24,.31),.34)
	emb("croissant",v3(-.36,.10,.30),.32,Vector3(-30,0,20))
func d_beans()->void:
	for i in 6:put(X(v3(sin(i*2.4)*.30,.13,cos(i*2.4)*.22),Vector3(0,i*50,30)),func():
		blob([A,B][i%2],V,Vector3(.22,.34,.20),"Shiny")
		cord(c("#4A2A1C"),smooth([v3(.02,.15,.08),v3(-.02,0,.105),v3(.02,-.15,.08)]),.012))
	emb("bear",v3(0,.30,.0),.36)
func d_loaves()->void:
	box("#B98A58",v3(0,.12),Vector3(.90,.24,.56))
	for i in 5:put(X(v3(-.30+.15*i,.34,.02*(i%2)),Vector3(0,80,22)),func():
		blob(A,V,Vector3(.52,.18,.19),"Soft")
		for k in 3:rod(B,v3(-.14+.14*k,.07,-.05),v3(-.08+.14*k,.07,.06),.014))
	emb("jamtoast",v3(0,.14,.31),.24)
func d_sacks()->void:
	for s in [[-.22,.0,1.],[.24,.05,.8]]:here(v3(s[0],0,s[1]),s[0]*60,s[2],func():
		lathe(A,[0,0,.22,.0,.27,.16,.22,.40,.10,.48,.16,.58,.10,.60,0,.56],"Fluff",9,.05)
		cord(c(B,"Satin"),ring(.115).map(func(q):return q+v3(0,.48)),.022,true)
		emb("heart",v3(0,.24,.27),.18))
func d_posies()->void:
	for i in 9:
		var p:=v3(sin(i*2.4)*.40,0,cos(i*2.4)*.30)
		var h:=.22+.07*(i%4)
		cord(c("#7CC07A"),[p,p+v3(.02,h)],.014)
		leaf(c("#8FD08A"),X(p,Vector3(20,i*70,40)),.18)
		daisy(c([A,tone(A,.35),"#FFFFFF"][i%3]),c(B),X(p+v3(.02,h),Vector3(-34,i*17,0)),.27)
	emb("butterfly",v3(.10,.58,.05),.24,Vector3(-20,30,10))
func d_pots()->void:
	for i in 3:here(v3((i-1)*.30,0,.06*(i%2)),i*20,[.9,1.1,.8][i],func():
		lathe(A,[0,0,.11,0,.15,.22,.18,.22,.18,.28,.14,.28,0,.24],"Soft")
		for k in 4:petal(c("#8FCB7A"),X(v3(0,.26),Vector3(24,k*90,0)),.12,.24,.3)
		if i==1:rose(c(B),X(v3(0,.44,.04),Vector3(-40,0,0)),.32)
		else:emb(["lavender","rose"][i/2],v3(0,.42,.02),.34)
		grin(v3(0,.12,.145),.17))
func d_ball()->void:
	blob(A,v3(0,.32),Vector3.ONE*.64,"Shiny")
	for i in 3:cord(c([B,"#FFFFFF","#8FC0F5"][i],"Shiny"),rim(.322).map(func(q):return Basis(Vector3.UP,i*PI/3.)*q+v3(0,.32)),.03,true)
	emb("star",v3(0,.34,.34),.26)
func d_marbles()->void:
	for i in 7:
		var r:=.10+.035*(i%3)
		blob([A,B,"#FF9FBE","#FFD35C"][i%4],v3(sin(i*2.4)*.32,r,cos(i*2.4)*.26),Vector3.ONE*r*2.,"Shiny")
		blob("#FFFFFF",v3(sin(i*2.4)*.32-r*.3,r*1.4,cos(i*2.4)*.26+r*.75),Vector3.ONE*r*.35,"Glow")
	emb("rocket",v3(.0,.34,-.05),.44,Vector3(0,0,-14))
func d_boxes()->void:
	for i in 3:here(v3([-.18,.22,-.08][i],[.16,.13,.44][i],[0,.10,.02][i]),[8,-20,24][i],1.,func():
		var s:float=[.46,.36,.32][i]
		tube([A,B,"#FFF3EA"][i],v3(0,-s*.34),s*.5,s*.60,"Satin")
		tube([B,A,"#F28BA6"][i],v3(0,s*.20),s*.54,s*.16,"Satin")
		cord(c("#EDC062","Gold"),ring(s*.505).map(func(q):return q),.012,true)
		bow(c("#FFF9F2","Satin"),X(v3(0,s*.40),Vector3(-50,0,0)),s*.7))
func d_spools()->void:
	for i in 3:put(X(v3([-.24,.20,-.02][i],[.24,.18,.62][i],[0,.12,.04][i]),V,[.52,.40,.34][i]),func():
		A=[w[-2],w[-1],"#FFD35C"][i]
		w=["stars" if i==1 else "drops",w[-2],w[-1]]
		f_spool())
func d_bookpile()->void:here(V,30,.62,d_books)
func d_candles()->void:
	for i in 5:here(v3(sin(i*1.3)*.30,0,cos(i*1.3)*.24),i*40,1.,func():
		var h:float=[.5,.34,.42,.26,.38][i]
		lathe(A if i%2 else tone(A,.2),[0,0,.08,0,.085,.04,.08,h,.05,h-.01,0,h-.02],"Satin")
		cord(c("#6A4A3F"),[v3(0,h-.02),v3(0,h+.05)],.008)
		pad(c(B,"Glow"),"drop",X(v3(0,h+.12)),Vector2(.11,.17),.04,24,true)
		if i%2==0:grin(v3(0,h*.55,.08),.13))
func d_trunks()->void:
	for i in 3:here(v3([0,-.05,.04][i],[.18,.48,.74][i],0),[6,-10,14][i],1.,func():
		var s:=Vector3([.84,.66,.48][i],[.34,.26,.22][i],[.46,.40,.30][i])
		box([A,B,"#F28BA6"][i],V,s,"Satin")
		for k in [-1.,1.]:box("#FFF3DC",v3(k*s.x*.30,0),Vector3(.06,s.y*1.03,s.z*1.03))
		cord(c("#6A4A3F"),smooth([v3(-.08,s.y*.1,s.z*.52),v3(-.06,s.y*.3,s.z*.60),v3(.06,s.y*.3,s.z*.60),v3(.08,s.y*.1,s.z*.52)]),.016)
		emb(["hotair","starfish","heart"][i],v3(0,-s.y*.12,s.z*.53),s.y*.55))
func d_milk()->void:
	for i in 2:here(v3((i-.5)*.42,0,.1*i),i*30,[1.,.8][i],func():
		lathe(A,[0,0,.18,0,.20,.05,.19,.36,.11,.46,.11,.54,.15,.58,0,.60],"Shiny")
		cord(c(B,"Satin"),ring(.115).map(func(q):return q+v3(0,.49)),.026,true)
		grin(v3(0,.24,.195),.24))
func d_parcels()->void:
	for i in 4:here(v3([-.26,.24,-.04,.42][i],[.19,.16,.50,.09][i],[0,.06,.02,.32][i]),[10,-16,24,40][i],1.,func():
		var s:=Vector3([.46,.42,.36,.22][i],[.38,.32,.26,.18][i],[.40,.36,.30,.20][i])
		box([A,"#F2D9B5","#FFF3EA",B][i],V,s)
		box(B if i!=3 else "#FFFFFF",V,Vector3(.05,s.y*1.02,s.z*1.02),"Satin")
		box(B if i!=3 else "#FFFFFF",V,Vector3(s.x*1.02,s.y*1.02,.05),"Satin")
		bow(c(B if i!=3 else "#FFFFFF","Satin"),X(v3(0,s.y*.5),Vector3(-50,0,0)),s.x*.7))
func d_shells()->void:
	for i in 5:put(X(v3(sin(i*1.3)*.34,.14,cos(i*1.3)*.24),Vector3(-24,i*60,0),.34),func():
		A=[w[-2],w[-1],"#FFF3EA"][i%3] if w.size()>1 else A
		w=[["fan","whorl","cone","fan","whorl"][i],A,B]
		f_shell())
	blob("#FBE6BC",V,Vector3(1.0,.12,.8),"Fluff")
func d_rocks()->void:
	for i in 4:blob(tone(A,.12*(i%2)),v3([-.24,.20,.0,.40][i],[.18,.14,.12,.08][i],[0,.04,.28,.26][i]),Vector3([.56,.46,.40,.26][i],[.42,.34,.28,.20][i],[.46,.40,.34,.24][i]),"Satin",Vector3(0,i*40,8*i))
	for i in 6:blob(B,v3([-.30,-.18,.16,.24,.02,.40][i],[.38,.39,.31,.30,.25,.17][i],[.04,.08,.10,.02,.32,.28][i]),Vector3(.18,.07,.16),"Fluff")
	grin(v3(-.24,.20,.235),.24)
func d_ferns()->void:
	for i in 9:
		put(X(V,Vector3(0,40*i,0)),func():
			var line:=smooth([V,v3(0,.34,.16),v3(0,.42,.40),v3(0,.28,.56)],5)
			cord(c(A),line,[.016,.012,.005])
			for j in range(3,line.size()):
				for k in [-1.,1.]:leaf(c([A,B][i%2]),X(line[j],Vector3(80,k*60,0)),.17-.006*j))
	emb("snail",v3(.24,.12,.36),.24)
func d_lilies()->void:
	pond(V,Vector2(1.3,1.0))
	for i in 3:pad(c(A),"cloud",up(v3([-.34,.30,.02][i],.05,[.05,-.10,.28][i])),Vector2(.44,.40),.025)
	put(X(v3(-.34,.17,.05),Vector3(-50,0,0)),func():emb("lotus",V,.36))
	emb("frog",v3(.30,.18,-.08),.30)
func d_drifts()->void:
	for i in 5:blob([A,B][i%2],v3((i-2)*.24,.08,.10*sin(i*2.)),Vector3(.60,.34+.06*(i%2),.54),"Fluff")
	emb("penguin",v3(.05,.36,.10),.44,Vector3(0,14,0))
func d_ice()->void:
	for i in 6:put(X(v3(sin(i*1.05)*.22,0,cos(i*1.05)*.18),Vector3(18*cos(i*1.05),0,-18*sin(i*1.05))),func():crystal(c([A,B][i%2],"Glass"),X(v3(0,.0)),.20,.50+.14*(i%3)))
	emb("snowflake",v3(0,.62,.26),.30)
func d_pumpkins()->void:
	for s in [[-.22,.24,0,.52],[.26,.17,.10,.38],[.0,.12,.36,.26]]:emb("pumpkin",v3(s[0],s[1],s[2]),s[3],Vector3(0,s[0]*60,0))
	cord(c(B),smooth([v3(-.5,.03,.2),v3(-.2,.05,.34),v3(.1,.03,.2),v3(.5,.04,.4)]),.02)
func d_hay()->void:
	for i in 2:put(X(v3([-.1,.30][i],[.28,.20][i],[0,.24][i]),Vector3(0,i*50,90)),func():
		var r:float=[.28,.20][i]
		cord(c(A,"Fluff"),[v3(0,-r*1.1),v3(0,r*1.1)],r,false,24)
		for k in [-1.,1.]:
			for j in 4:cord(c(B),ring(r*(.25+.22*j),24).map(func(q):return q+v3(0,k*r*1.11)),.014,true))
	emb("bird",v3(-.1,.70),.32)
func d_berries()->void:
	box("#B98A58",v3(0,.13),Vector3(.72,.26,.50))
	for i in 9:berry(X(v3(-.24+.12*(i%5),.40+.06*(i/5),-.10+.18*(i/5)),Vector3(20*sin(i),i*40,14*cos(i))),.22)
	emb("heart",v3(0,.14,.27),.16)
func d_stones()->void:
	var y:=0.
	for i in 4:
		var s:=Vector3(.60-.12*i,.22-.03*i,.50-.10*i)
		blob(tone(A,.08*i),v3(.02*sin(i*2.),y+s.y*.5),s,"Satin")
		y+=s.y*.92
	emb("lotus",v3(0,y+.07),.20)
	for i in 5:blob(B,v3(sin(i*1.3)*.4,.04,cos(i*1.3)*.32),Vector3(.24,.10,.20),"Fluff")
	grin(v3(0,.12,.25),.28)
func d_stonelamp()->void:
	lathe(A,[0,0,.26,0,.27,.08,.10,.14,.09,.42,.22,.48,.22,.52,0,.52])
	box(A,v3(0,.64),Vector3(.30,.24,.30))
	for k in 4:put(X(v3(0,.64),Vector3(0,90*k,0)),func():pad(c(B,"Glow"),"round",X(v3(0,0,.15)),Vector2(.18,.18),.02,24))
	spire(tone(A,-.08),v3(0,.78),.36,.26)
	blob(A,v3(0,1.05),Vector3.ONE*.10)
	blob("#8FC97A",v3(.12,.88,.10),Vector3(.24,.07,.2),"Fluff")
func d_buckets()->void:
	for i in 3:
		A=w[-2]
		B=w[-1]
		put(X(v3([-.26,.24,.0][i],[.24,.20,.17][i],[0,.02,.36][i]),V,[.50,.42,.34][i]),f_bucket)
func d_drums()->void:
	w=["bow",A,B]
	put(X(v3(-.14,.28),V,.95),f_drum)
	put(X(v3(.42,.16,.26),Vector3(0,20,0),.55),f_drum)
func d_popcorns()->void:
	emb("popcorn",v3(-.14,.36),.72)
	for i in 7:blob("#FFF3CF",v3(.20+.10*sin(i*2.),.06,.20+.16*cos(i*2.)),Vector3.ONE*.11,"Fluff")
	emb("popcorn",v3(.38,.17,.05),.34,Vector3(0,20,0))
func d_bubbles()->void:
	for i in 8:
		var s:=.18+.09*(i%4)
		blob([A,B][i%2],v3(sin(i*2.4)*.36,s*.5+.09*i,cos(i*2.4)*.28),Vector3.ONE*s,"Glass")
		blob("#FFFFFF",v3(sin(i*2.4)*.36-s*.18,s*.5+.09*i+s*.2,cos(i*2.4)*.28+s*.40),Vector3.ONE*s*.16,"Glow")
	emb("whale",v3(0,.20,.10),.46)
func d_buoys()->void:
	for s in [[-.18,1.,-8],[.28,.72,14]]:put(X(v3(s[0],0,.1*s[2]*.1),Vector3(0,0,s[2]),s[1]),func():
		lathe(A,[0,0,.24,.04,.28,.22,.16,.50,.10,.66,0,.68],"Shiny")
		for y in [[.22,.285],[.42,.20]]:cord(c(B,"Shiny"),ring(y[1]).map(func(q):return q+v3(0,y[0])),.04,true)
		emb("bell",v3(0,.80),.24)
		grin(v3(0,.30,.255),.24))

# --- 20 landmarks, front to +Z, about 3.5 m wide ---------------------------------------------
func l_cafe()->void: # a teacup you can live in
	A="#C98F62"
	put(X(V),func():lathe("#F7E2D0",[0,0,1.85,.0,1.95,.10,1.50,.16,0,.18],"Porcelain",16,.03))
	lathe("#FFF6EC",[0,.16,1.05,.16,1.30,.5,1.52,1.2,1.58,2.0,1.60,2.06,1.52,2.08],"Porcelain")
	for i in 3:cord(c(["#F28BA6","#C98F62","#F28BA6"][i],"Satin"),ring([1.36,1.545,1.59][i],60).map(func(q):return q+v3(0,[.62,1.34,1.92][i])),.035,true)
	for i in 14:
		var a:=TAU*i/14.
		put(X(Vector3(sin(a)*1.56,1.62,cos(a)*1.56),Vector3(0,rad_to_deg(a),0)),func():emb("heart" if i%2 else "blossom",V,.24))
	lathe("#8A5636",[0,2.0,1.50,1.98,1.50,2.0],"Shiny")
	for i in 11:blob("#FFF9F2",Vector3(sin(i*TAU/11.)*1.12,2.14,cos(i*TAU/11.)*1.12),Vector3(.86,.62,.86),"Fluff")
	for i in 7:blob("#FFF3E6",Vector3(sin(i*TAU/7.)*.60,2.46,cos(i*TAU/7.)*.60),Vector3(.86,.66,.86),"Fluff")
	blob("#FFF9F2",v3(0,2.82),Vector3(.90,.80,.90),"Fluff")
	emb("cherry",v3(0,3.42),.62)
	for i in 14:blob("#B9743F",Vector3(sin(i*2.4)*1.1*sqrt(i/14.),2.86-.5*(i/14.),cos(i*2.4)*1.1*sqrt(i/14.)+.1),Vector3.ONE*.06)
	cord(c("#FFF6EC","Porcelain"),smooth([v3(1.50,1.7),v3(2.15,1.72),v3(2.20,1.05),v3(1.62,.66),v3(1.35,.66)]),.15)
	for s in [[.75,2.7],[.95,3.1]]:put(X(v3(-s[0],s[1],-.2),Vector3(0,0,18+10*s[0])),func():cord(c("#C98A55"),[V,v3(0,1.1)],.10,false,16))
	door(v3(0,.18,1.36),Vector2(.80,1.15),"#F28BA6","coffee")
	for k in [-1.,1.]:pane(Vector3(sin(k*.72)*1.44,1.14,cos(k*.72)*1.44),Vector2(.52,.52),k*41)
	grin(v3(0,1.72,1.60),.62)
	awning(v3(0,1.50,1.34),1.2,.45,"#F28BA6","#FFF6EC",6)
	for i in 3:cord(c("#FFFFFF","Glow"),smooth([v3(-.5+.5*i,3.2,-.7),v3(-.35+.5*i,3.5,-.7),v3(-.6+.5*i,3.8,-.7),v3(-.45+.5*i,4.1,-.7)]),[.05,.04,.008])
func l_bakery()->void: # a loaf with a croissant on top
	A="#F2A65A"
	put(X(v3(0,1.15),Vector3(90,0,0)),func():cord(c("#D9974F"),[v3(0,-1.15),v3(0,1.10)],1.18,false,36))
	box("#E3AA66",v3(0,.55),Vector3(2.36,1.1,2.3))
	pad(c("#F8E2B8"),"round",X(v3(0,1.18,1.14)),Vector2(2.10,2.10),.09,48)
	box("#F8E2B8",v3(0,.58,1.10),Vector3(2.10,1.10,.16))
	for i in 18:blob("#EBCB94",v3(sin(i*2.4)*.95*sqrt(i/18.),1.15+.95*cos(i*2.4)*sqrt(i/18.),1.20),Vector3(.09,.06,.03))
	for i in 4:cord(c("#F3C98A"),smooth([v3(-.7,2.08,.8-.55*i),v3(0,2.36,.7-.55*i),v3(.7,2.10,.5-.55*i)]),[.03,.10,.03])
	put(X(v3(0,2.62,.1),Vector3(-12,0,0)),func():emb("croissant",V,1.7))
	door(v3(0,.0,1.24),Vector2(.80,1.12),"#B9743F","bear")
	awning(v3(0,1.40,1.18),2.3,.55,"#F0718F","#FFF9F2",10)
	for k in [-1.,1.]:
		pane(v3(k*.76,.86,1.20),Vector2(.46,.50),0,"square")
		for i in 3:emb(["cookie","bun","croissant"][i],v3(k*.76-.16+.16*i,.72,1.27),.16)
	grin(v3(0,1.88,1.23),.62)
	for i in 5:put(X(v3(-1.3,.0,.4-.5*i)),func():lathe("#D9A66A",[0,0,.15,0,.19,.42,.16,.42,0,.36]))
	for i in 3:put(X(v3(-1.3+.08*i,.55,.42-.5*i),Vector3(0,30*i,20)),func():blob("#E0A868",V,Vector3(.13,.95,.13)))
	put(X(v3(.85,2.0,-.5)),func():tube("#C97B5A",V,.20,.75))
	puff_smoke(v3(.85,2.95,-.5))
func l_flowers()->void: # a greenhouse inside a tulip
	A="#FF9FBE"
	tube("#FFF6EC",V,1.45,.35)
	for i in 6:
		var a:=TAU*(i+.5)/6.
		put(X(Vector3(sin(a)*.62,.25,cos(a)*.62),Vector3(0,rad_to_deg(a),0)),func():
			petal(c(["#FF9FBE","#FFC2D6"][i%2],"Satin"),X(V,Vector3(24,0,0)),1.55,2.7,-.28,.7))
	for i in 5:
		var a:=TAU*i/5.
		put(X(Vector3(sin(a)*1.0,.1,cos(a)*1.0),Vector3(0,rad_to_deg(a),0)),func():petal(c("#8FCB7A","Satin"),X(V,Vector3(54,0,0)),.80,1.35,.35))
	blob("#FFE58A",v3(0,2.55),Vector3(1.05,.9,1.05),"Fluff")
	for i in 12:
		var a:=TAU*i/12.
		cord(c("#FFD35C","Satin"),[Vector3(sin(a)*.3,2.5,cos(a)*.3),Vector3(sin(a)*.5,3.25,cos(a)*.5)],.025)
		blob("#F2A65A",Vector3(sin(a)*.5,3.28,cos(a)*.5),Vector3(.12,.17,.12),"Fluff")
	door(v3(0,.18,1.34),Vector2(.80,1.15),"#8FCB7A","blossom")
	for k in [-1.,1.]:
		pane(Vector3(sin(k*.85)*1.30,1.15,cos(k*.85)*1.30),Vector2(.50,.50),k*49,"flower")
		here(v3(k*1.25,0,1.35),k*16,1.,func():
			w=["pots","#E2A97E","#C9A2E8"]
			A=w[1]
			B=w[2]
			d_pots())
	A="#FF9FBE"
	grin(v3(0,1.72,1.52),.60)
	bulbs(v3(-1.6,2.3,.8),v3(1.6,2.3,.8),8,.55)
	emb("butterfly",v3(1.0,3.0,.8),.5,Vector3(0,-20,14))
func l_toyshop()->void: # stacked blocks, a drum and a jack's hat
	A="#8FD6E8"
	box("#FFD98A",v3(0,.85),Vector3(2.7,1.7,2.3),"Satin")
	for k in [-1.,1.]:
		cord(c("#F0566F","Satin"),outline("square",48).map(func(q):return v3(q.x*2.62,.85+q.y*1.62,k*1.14)),.06,true)
		box("#8FC0F5",v3(k*1.05,.85,1.10),Vector3(.10,1.6,.12),"Satin")
	put(X(v3(0,1.70,-.05)),func():
		tube("#F0566F",V,1.02,.92,"Shiny")
		for y in [.03,.90]:cord(c("#EDC062","Gold"),ring(1.04,48).map(func(q):return q+v3(0,y)),.06,true)
		for i in 12:
			var a:=TAU*i/12.
			cord(c("#FFFFFF","Satin"),[Vector3(sin(a)*1.04,.88,cos(a)*1.04),Vector3(sin(a+.26)*1.04,.05,cos(a+.26)*1.04),Vector3(sin(a+.52)*1.04,.88,cos(a+.52)*1.04)],.02))
	for i in 4:
		var a:=TAU*(i+.5)/4.
		var tip:=Vector3(sin(a)*1.15,3.0,cos(a)*1.15)
		cord(c(["#8E7BE0","#FFD35C","#8FD6E8","#F28BA6"][i],"Satin"),smooth([v3(0,2.62),Vector3(sin(a)*.55,3.45,cos(a)*.55),Vector3(sin(a)*.95,3.45,cos(a)*.95),tip]),[.55,.44,.22,.05])
		blob("#EDC062",tip,Vector3.ONE*.26,"Gold")
	door(v3(0,.0,1.17),Vector2(.82,1.15),"#8FC0F5","bear")
	for k in [-1.,1.]:
		pane(v3(k*.86,.92,1.17),Vector2(.52,.60),0,"square")
		emb(["duck","rocket"][int(k>0.)],v3(k*.86,.86,1.24),.34)
	for i in 3:here(v3(1.55,.22+.42*i,.85-.06*i),18*i,1.,func():
		box(["#9BDDAE","#F28BA6","#C9A2E8"][i],V,Vector3.ONE*.42,"Satin")
		emb(["star","heart","daisy"][i],v3(0,0,.24),.26))
	grin(v3(0,2.18,1.04),.70)
	sign_(v3(0,1.56,1.22),1.1,"#FFF9F2","pinwheel")
func l_boutique()->void: # three hat boxes and one ribbon
	A="#F28BA6"
	var tint:=["#F7B8C8","#D9C2F0","#FFF1E4"]
	for i in 3:
		var r:=1.42-.32*i
		put(X(v3(.10*sin(i*2.),[.0,1.38,2.42][i],0),Vector3(0,i*14,0)),func():
			var h:float=[1.30,.98,.72][i]
			tube(tint[i],V,r,h,"Satin")
			lathe(tint[(i+1)%3],[r*.9,h-.10,r*1.07,h-.10,r*1.08,h+.10,r*1.0,h+.14,0,h+.16],"Satin")
			cord(c("#EDC062","Gold"),ring(r*1.08,56).map(func(q):return q+v3(0,h-.08)),.022,true)
			for j in 14:
				var a:=TAU*j/14.
				put(X(Vector3(sin(a)*r,h*.45,cos(a)*r),Vector3(0,rad_to_deg(a),0)),func():
					if j%2:emb(["bow","heart","crown"][i],V,.22)
					else:blob("#FFFFFF",v3(0,.0,.01),Vector3.ONE*.09,"Pearl")))
	for k in [0.,90.]:put(X(V,Vector3(0,k+22,0)),func():sheet(c("#F0718F","Satin"),smooth([v3(1.47,.1),v3(1.55,1.42),v3(1.22,1.5),v3(1.22,2.46),v3(.90,2.56),v3(.90,3.18),v3(0,3.36),v3(-.90,3.18),v3(-.90,2.56),v3(-1.22,2.46),v3(-1.22,1.5),v3(-1.55,1.42),v3(-1.47,.1)]).map(func(p):return [p-v3(0,0,.09),p+v3(0,0,.09)]),false))
	bow(c("#F0718F","Satin"),X(v3(0,3.62,.1)),1.7)
	door(v3(0,.0,1.44),Vector2(.78,1.08),"#C9A2E8","crown")
	for k in [-1.,1.]:pane(Vector3(sin(k*.82)*1.44,.72,cos(k*.82)*1.44),Vector2(.48,.56),k*47,"heart")
	grin(v3(.10,1.86,1.14),.62)
	awning(v3(0,1.18,1.42),1.1,.4,"#F0718F","#FFF9F2",6)
func l_library()->void: # an open book for a roof, shelves for walls
	A="#8E7BE0"
	box("#F1DFC0",v3(0,.95),Vector3(2.9,1.9,2.1))
	for k in [-1.,1.]:
		for row in 3:
			box("#A9744A",v3(k*.98,.28+.56*row,1.12),Vector3(.86,.05,.24))
			for i in 7:box(["#F28BA6","#8FC0F5","#F2C14E","#9BDDAE","#C9A2E8","#E0866A","#7FB0A0"][(i*3+row)%7],v3(k*.98-.36+.12*i,.50+.56*row,1.12),Vector3(.10,.30+.06*((i+row)%3),.18),"Velvet",Vector3(0,0,8 if i==6 else 0))
		tube("#FFF6E8",v3(k*.50,0,1.22),.10,1.8)
		blob("#EDC062",v3(k*.50,1.86,1.22),Vector3.ONE*.24,"Gold")
	put(X(v3(0,2.1)),func():
		for k in [-1.,1.]:
			for layer in 3:
				var y:=.12*layer
				var rows:=[]
				for j in 9:
					var t:=j/8.
					var p:=v3(k*1.85*t*(1.-.02*layer),.18+y+.34*sin(PI*pow(t,.7))+.18*t)
					rows.append([p-v3(0,0,1.32-.04*layer),p+v3(0,0,1.32-.04*layer)])
				sheet(c(["#8E7BE0","#FFF3DC","#FFFBF2"][layer],["Velvet","Soft","Soft"][layer]),rows,false)
				sheet(c(["#7A68CC","#F2E2C0","#F6EAD0"][layer]),rows.map(func(r):return [r[0]-v3(0,.10),r[1]-v3(0,.10)]),false)
				for z in [0,1]:sheet(c(["#7A68CC","#F2E2C0","#F6EAD0"][layer]),rows.map(func(r):return [r[z],r[z]-v3(0,.10)]),false)
			for i in 5:rod("#C9B8A0",v3(k*.42,.86-.004*i,-.9+.36*i),v3(k*1.45,.86+.0*i,-.9+.36*i),.012)
		ribbon(c("#F0566F","Satin"),smooth([v3(0,.52,-1.2),v3(.03,.56,0),v3(0,.50,1.32),v3(.06,.10,1.46),v3(-.03,-.30,1.42)]),.16,Vector3(0,.8,.6)))
	emb("cat",v3(.75,3.24,.2),.72)
	door(v3(0,.0,1.10),Vector2(.80,1.15),"#7A68CC","spellbook")
	grin(v3(0,1.62,1.08),.60)
	for i in 4:here(v3(-1.75,.08+.17*i,.8),i*17,1.,func():box(["#F28BA6","#8FC0F5","#F2C14E","#9BDDAE"][i],V,Vector3(.52,.16,.40),"Velvet"))
func l_station()->void: # marshmallow towers and a clock
	A="#F28BA6"
	for k in [-1.,1.]:
		for i in 3:put(X(v3(k*1.18,.0+.74*i)),func():lathe([["#FFFFFF","#FFD9E3"][i%2],["#DDEFFD","#FFFFFF"][i%2]][int(k>0.)],[0,0,.56,.02,.64,.12,.64,.60,.56,.72,0,.74],"Fluff"))
		dome("#F28BA6",v3(k*1.18,2.22),.74,.62,"Satin",10)
		emb("star",v3(k*1.18,2.98),.36)
		pane(v3(k*1.18,1.12,.64),Vector2(.46,.50))
	box("#FFF3DC",v3(0,.95,-.1),Vector3(1.6,1.9,1.4),"Fluff")
	put(X(v3(0,1.9,-.1),Vector3(90,0,0)),func():cord(c("#8FC0F5","Satin"),[v3(0,-.8),v3(0,.84)],.86,false,32))
	pad(c("#FFFDF6","Porcelain"),"round",X(v3(0,2.02,.80)),Vector2(1.16,1.16),.06,48)
	cord(c("#EDC062","Gold"),rim(.60).map(func(q):return q+v3(0,2.02,.82)),.05,true)
	for i in 12:emb("heart",v3(sin(i*TAU/12.)*.47,2.02+cos(i*TAU/12.)*.47,.87),.09)
	for h in [[.0,.40,.03],[.26,.10,.04]]:rod("#6A4A5A",v3(0,2.02,.88),v3(h[0],2.02+h[1],.88),h[2])
	grin(v3(0,1.88,.87),.34)
	door(v3(0,.0,.66),Vector2(.80,1.12),"#6FA8E0","hotair")
	awning(v3(0,1.26,.62),3.1,.75,"#F28BA6","#FFFDF6",12)
	for k in [-1.,1.]:rod("#EDC062",v3(k*1.45,0,1.28),v3(k*1.45,1.22,1.28),.04,"Gold")
	bulbs(v3(-1.45,1.14,1.36),v3(1.45,1.14,1.36),9,.16)
func l_post()->void: # one huge envelope with a mailbox beside it
	A="#F28BA6"
	box("#FFF9EE",v3(0,1.15),Vector3(3.0,2.3,1.7))
	for i in 15:
		for y in [.10,2.22]:box(["#F0566F","#FFFFFF","#8FC0F5"][i%3],v3(-1.40+.20*i,y,.86),Vector3(.13,.13,.05),"Satin",Vector3(0,0,-24))
	sheet(c("#FFE9DC","Satin"),range(9).map(func(i):
		var t=i/8.
		return [v3(-1.52*(1.-t),2.42-1.22*t,.88+.18*sin(PI*t)),v3(1.52*(1.-t),2.42-1.22*t,.88+.18*sin(PI*t))]),false)
	cord(c("#F28BA6","Satin"),[v3(-1.52,2.42,.90),v3(0,1.20,.96),v3(1.52,2.42,.90)],.04)
	pad(c("#F0566F","Shiny"),"heart",X(v3(0,1.30,1.02)),Vector2(.62,.58),.16,44)
	grin(v3(0,1.32,1.12),.36)
	sheet(c("#F0718F","Satin"),[[v3(-1.7,2.36,1.1),v3(1.7,2.36,1.1)],[v3(-1.6,3.0,0),v3(1.6,3.0,0)],[v3(-1.7,2.36,-1.1),v3(1.7,2.36,-1.1)]],false)
	for k in [-1.,1.]:sheet(c("#FFF9EE"),[[v3(k*1.5,2.28,.85),v3(k*1.5,2.28,-.85)],[v3(k*1.48,2.94,0),v3(k*1.48,2.94,0)]],false)
	for i in 9:blob("#FFF9F2",v3(-1.6+.4*i,2.36,1.10),Vector3(.42,.20,.20),"Fluff")
	emb("bird",v3(.6,3.22),.62)
	door(v3(-.0,.0,.90),Vector2(.74,1.0),"#8FC0F5","letter")
	for k in [-1.,1.]:pane(v3(k*1.0,.78,.90),Vector2(.46,.50),0,"heart")
	here(v3(1.85,0,.75),-14,1.,func():
		w=["mailbox","#E0566A","#FFFFFF"]
		A=w[1]
		B=w[2]
		d_mailbox())
	A="#F28BA6"
	bulbs(v3(-1.6,2.2,1.15),v3(1.6,2.2,1.15),12,.20,true)
func l_beach()->void: # a shell house on stilts and the lemonade sea
	A="#FFB59A"
	pond(v3(-.2,.0,-.5),Vector2(4.4,2.7),"#8FE0E8","cloud")
	for i in 6:rod("#C99A6B",v3([-1.,1.,-1.,1.,0,0][i],0,[.7,.7,-.9,-.9,.7,-.9][i]),v3([-1.,1.,-1.,1.,0,0][i],.62,[.7,.7,-.9,-.9,.7,-.9][i]),.08)
	for i in 11:box(["#E7C08D","#DDB27C"][i%2],v3(-1.35+.27*i,.64,-.05),Vector3(.25,.09,2.3))
	put(X(v3(0,.68,-.25)),func():
		lathe("#FFE3D0",[0,0,1.05,0,1.18,.35,1.10,1.0,.8,1.2,0,1.25],"Pearl",12,.06)
		for i in 5:put(X(v3(.05*i,1.05+.36*i,0),Vector3(0,i*34,-6*i)),func():lathe(["#FFB7A8","#FFD9C8"][i%2],[0,-.1,1.12-.24*i,.0,1.20-.24*i,.18,.92-.20*i,.40,0,.48],"Pearl",9,.05))
		emb("starfish",v3(.42,2.98,.2),.5)
		door(v3(0,.0,1.10),Vector2(.74,1.05),"#8FD6E8","shell")
		for k in [-1.,1.]:pane(Vector3(sin(k*.84)*1.13,.62,cos(k*.84)*1.13),Vector2(.42,.42),k*48)
		grin(v3(.02,1.34,1.17),.56))
	for i in 3:box("#E7C08D",v3(0,.50-.20*i,1.22+.20*i),Vector3(.9,.08,.24))
	for i in 4:rod("#C99A6B",v3(-1.35 if i<2 else 1.35,.66,.95 if i%2 else -1.0),v3(-1.35 if i<2 else 1.35,1.2,.95 if i%2 else -1.0),.045)
	for k in [-1.,1.]:cord(c("#FFF6E0"),smooth([v3(k*1.35,1.16,-1.),v3(k*1.35,.98,0),v3(k*1.35,1.16,.95)]),.03)
	bulbs(v3(-1.35,1.2,.97),v3(-.5,1.2,.97),3,.10)
	bulbs(v3(.5,1.2,.97),v3(1.35,1.2,.97),3,.10)
	emb("whale",v3(-1.65,.30,.35),.55,Vector3(0,24,0))
func l_forest()->void: # a hollow oak with a door
	A="#8FC97A"
	lathe("#A9775A",[0,0,1.45,0,1.12,.22,.92,.9,.86,1.6,1.05,2.2,.8,2.4,0,2.4],"Soft",11,.07)
	for i in 8:
		var a:=TAU*(i+.5)/8.
		cord(c("#A9775A"),smooth([Vector3(sin(a)*.9,.45,cos(a)*.9),Vector3(sin(a)*1.4,.12,cos(a)*1.4),Vector3(sin(a+.2)*1.85,.02,cos(a+.2)*1.7)]),[.24,.16,.04])
	for k in [-1.,1.]:cord(c("#A9775A"),smooth([v3(k*.6,1.9),v3(k*1.2,2.3,.1),v3(k*1.6,2.8,.0)]),[.24,.17,.08])
	crown_of(v3(0,3.05,-.1),2.3,"#8FC97A",14)
	for k in [-1.,1.]:crown_of(v3(k*1.35,2.80,.05),1.15,"#A5D88A",9)
	for i in 9:emb(["acorn","blossom","bird","cherry","daisy"][i%5],v3(sin(i*1.35)*1.35,2.65+.42*cos(i*1.9),1.05-.08*absf(sin(i*1.35))*3.),.30)
	door(v3(0,.0,1.02),Vector2(.80,1.18),"#E0866A","acorn")
	pane(v3(-.42,1.66,.92),Vector2(.36,.36),-16)
	pane(v3(.46,1.52,.90),Vector2(.32,.32),18)
	grin(v3(.02,1.98,1.00),.50)
	for i in 5:put(X(v3(.95+.10*i,.55+.22*i,.62-.22*i),Vector3(0,40,0)),func():
		A=["#E9394F","#FFB04A"][i%2]
		w=["dome",".3","1","dots",A]
		lathe(A,[0,.0,.24,.0,.22,.08,.12,.15,0,.17],"Shiny")
		lathe("#FFF3E0",[0,-.12,.06,-.12,.05,0,0,0]))
	A="#8FC97A"
	bulbs(v3(-1.55,2.30,.9),v3(1.55,2.30,.9),9,.34)
	emb("bird",v3(-1.25,2.52,.75),.40)
func l_lake()->void: # a frog house on lily pads
	A="#8FCF8A"
	pond(v3(0,0,.1),Vector2(4.6,3.0),"#8FDDE0","cloud")
	for s in [[0,-.1,2.7],[-1.7,.8,1.0],[1.7,.9,.9]]:pad(c("#7CC98A","Satin"),"cloud",up(v3(s[0],.06,s[1]),s[2]*20),Vector2(s[2],s[2]*.86),.07,50)
	put(X(v3(0,.1,-.15)),func():
		lathe("#9BDB96",[0,0,1.05,0,1.28,.4,1.26,1.1,1.02,1.7,.5,2.02,0,2.08],"Satin")
		lathe("#F4F7D8",[1.0,.02,1.30,.16,1.34,.42,1.30,.62,1.0,.7],"Satin")
		for k in [-1.,1.]:
			blob("#9BDB96",v3(k*.62,2.05,.35),Vector3.ONE*.74,"Satin")
			blob("#FFFFFF",v3(k*.62,2.10,.62),Vector3(.46,.46,.26),"Shiny")
			blob("#4A342F",v3(k*.60,2.08,.74),Vector3(.24,.28,.10),"Shiny")
			blob("#FFFFFF",v3(k*.60+.05,2.16,.80),Vector3.ONE*.08,"Glow")
			blob("#FFA9B8",v3(k*.86,1.46,.92),Vector3(.26,.15,.06),"Satin",Vector3(0,k*40,0))
			pane(Vector3(sin(k*.86)*1.30,.88,cos(k*.86)*1.30),Vector2(.42,.42),k*49)
		cord(c("#5A7A4A"),smooth([v3(-.42,1.52,1.10),v3(-.2,1.40,1.18),v3(0,1.48,1.20),v3(.2,1.40,1.18),v3(.42,1.52,1.10)]),.026)
		door(v3(0,.0,1.30),Vector2(.76,1.02),"#F28BA6","lotus")
		lathe("#EDC062",[.30,2.06,.40,2.06,.44,2.34,.36,2.30],"Gold")
		for i in 6:blob("#F0718F",Vector3(sin(i*TAU/6.)*.42,2.40,cos(i*TAU/6.)*.42),Vector3.ONE*.13,"Shiny"))
	emb("lotus",v3(-1.7,.28,.85),.62,Vector3(-20,0,0))
	emb("duck",v3(1.7,.32,.95),.56,Vector3(0,-20,0))
func l_meadow()->void: # a windmill with petals for sails
	A="#FFD35C"
	lathe("#FFF9EE",[0,0,1.25,0,1.18,.4,.86,2.1,.90,2.25,0,2.25])
	for i in 4:cord(c("#F7C6D3","Satin"),ring([1.20,1.10,1.0,.90][i],50).map(func(q):return q+v3(0,[.14,.72,1.3,1.9][i])),.04,true)
	put(X(v3(0,2.2)),func():lathe("#F0718F",[0,-.02,1.08,-.06,1.10,.06,.72,.62,.18,1.05,0,1.12],"Satin",14,.05))
	emb("bird",v3(0,3.52),.42)
	door(v3(0,.0,1.22),Vector2(.80,1.12),"#8FC97A","daisy")
	pane(v3(-.62,1.02,1.0),Vector2(.42,.42),-28)
	pane(v3(.62,1.02,1.0),Vector2(.42,.42),28)
	for i in 6:here(v3([-1.4,-1.0,1.0,1.4,-1.6,1.6][i],0,[1.2,1.5,1.5,1.2,.6,.6][i]),i*30,.7,func():
		A=["#FFFFFF","#F28BA6","#FFD35C"][i%3]
		B="#F7C948"
		d_posies())
	A="#FFD35C"
	move(v3(0,2.0,1.25))
	rod("#C98F62",v3(0,2.0,.8),v3(0,2.0,1.3),.07)
	for i in 8:
		put(X(v3(0,2.0,1.28),Vector3(0,0,45*i)),func():
			petal(c(["#FFFFFF","#FFD3E0"][i%2],"Satin"),X(v3(0,.14),Vector3(3,12,0)),.50,1.05,.08,.6)
			cord(c("#F7C948","Satin"),[v3(0,.2,.03),v3(0,1.2,.05)],[.025,0.017,.008]))
	blob("#FFC94D",v3(0,2.0,1.36),Vector3(.58,.58,.26),"Fluff")
	grin(v3(0,2.0,1.49),.46)
	rest()
func l_snow()->void: # an igloo with a sugar roof and a scarf
	A="#8FC0F5"
	dome("#EDF6FF",V,1.62,1.85,"Satin")
	for row in 4:
		var y:float=[.30,.72,1.12,1.46][row]
		cord(c("#BFD9F0"),ring(1.62*[.985,.94,.84,.66][row],56).map(func(q):return q+v3(0,y)),.022,true)
	for i in 12:
		var a:=TAU*i/12.
		cord(c("#BFD9F0"),smooth([Vector3(sin(a)*1.61,.05,cos(a)*1.61),Vector3(sin(a)*1.60,.30,cos(a)*1.60)]),.02)
	for i in 13:blob("#FFFFFF",Vector3(sin(i*2.4)*1.0*sqrt(i/13.),1.84-.42*(i/13.),cos(i*2.4)*1.0*sqrt(i/13.)),Vector3(.72,.34,.72),"Fluff")
	put(X(v3(0,.0,1.25),Vector3(90,0,0)),func():cord(c("#DDEBFA","Satin"),[v3(0,0,-.55),v3(0,.62,-.55)],.72,false,30))
	cord(c("#FFFFFF","Fluff"),range(17).map(func(i):return v3(cos(PI*i/16.)*.72,.55+sin(PI*i/16.)*.72,1.88)),.11)
	door(v3(0,.0,1.90),Vector2(.80,1.0),"#F0718F","snowflake")
	for k in [-1.,1.]:pane(Vector3(sin(k*.95)*1.55,.86,cos(k*.95)*1.50),Vector2(.44,.44),k*54,"star")
	cord(c("#F0566F","Fluff"),ring(1.10,40).map(func(q):return q+v3(0,1.44)),.13,true)
	ribbon(c("#F0566F","Fluff"),smooth([v3(.7,1.44,.86),v3(.95,1.1,1.2),v3(1.0,.75,1.42)]),.30)
	emb("penguin",v3(-.2,2.24,.2),.80)
	grin(v3(0,1.44,1.36),.5)
	for i in 7:put(X(v3(-.66+.22*i,1.10-.10*absf(i-3),1.93),Vector3(180,0,0)),func():spire("#CDE9FB",V,.05,.20+.06*(i%2),"Glass"))
func l_farm()->void: # a strawberry barn
	A="#F28BA6"
	lathe("#E9394F",[0,0,1.05,.0,1.48,.55,1.62,1.35,1.42,2.1,.8,2.55,0,2.62],"Shiny")
	for row in 5:
		for i in 13:
			var a:=TAU*(i+.5*(row%2))/13.
			var y:=.45+.42*row
			var r:float=[1.42,1.60,1.64,1.56,1.30][row]
			if absf(sin(a))<.36 and cos(a)>0. and row<3:continue
			blob("#FFE39A",Vector3(sin(a)*r,y,cos(a)*r),Vector3(.09,.15,.05),"Satin",Vector3(0,rad_to_deg(a),0))
	for i in 9:
		var a:=TAU*i/9.
		put(X(Vector3(0,2.58,0),Vector3(0,rad_to_deg(a),0)),func():petal(c(["#7CC07A","#8FCB7A"][i%2],"Satin"),X(V,Vector3(100+6*(i%2),0,0)),.72,1.45,-.35))
	cord(c("#7CC07A"),smooth([v3(0,2.5),v3(.05,2.95),v3(.28,3.2)]),[.17,.12,.10])
	door(v3(0,.0,1.50),Vector2(.95,1.2),"#FFF6EC","strawberry")
	pane(v3(0,1.96,1.49),Vector2(.48,.48),0)
	for k in [-1.,1.]:pane(Vector3(sin(k*.80)*1.60,1.12,cos(k*.80)*1.60),Vector2(.44,.44),k*45)
	grin(v3(0,1.55,1.63),.66)
	emb("bird",v3(.5,2.86,.3),.40)
	for k in [-1.,1.]:
		for i in 3:rod("#FFF9F2",v3(k*(1.2+.36*i),0,1.55-.10*i),v3(k*(1.2+.36*i),.55,1.55-.10*i),.045)
		for y in [.20,.42]:rod("#FFF9F2",v3(k*1.1,y,1.58),v3(k*2.05,y,1.33),.03)
	here(v3(-1.75,0,.5),20,.8,func():
		A="#F2D58A"
		B="#D9B25A"
		d_hay())
func l_bamboo()->void: # a tea house with a panda under the eaves
	A="#F28BA6"
	box("#D9C49A",v3(0,.18),Vector3(3.3,.36,2.7))
	for k in [-1.,1.]:
		for z in [-1.05,1.15]:
			cord(c("#A9CB6A","Shiny"),[v3(k*1.35,.3,z),v3(k*1.35,2.0,z)],.09)
			for i in 4:cord(c("#7FA84F"),ring(.095,16).map(func(q):return q+v3(k*1.35,.55+.42*i,z)),.018,true)
	box("#FFF6E0",v3(0,1.15,-.25),Vector3(2.4,1.65,1.6))
	for k in [-1.,1.]:
		box("#FFFDF4",v3(k*.80,1.08,.60),Vector3(.72,1.36,.06),"Glow")
		for i in 3:rod("#A9744A",v3(k*.80-.24+.24*i,.42,.65),v3(k*.80-.24+.24*i,1.74,.65),.018)
		for i in 4:rod("#A9744A",v3(k*.80-.36,.50+.40*i,.65),v3(k*.80+.36,.50+.40*i,.65),.018)
	for level in 2:
		var y:=2.0+.80*level
		var r:=2.15-.75*level
		sheet(c("#7E9B6A","Satin"),[ring(r,4).map(func(q):return Basis(Vector3.UP,PI/4.)*q*Vector3(1.,1.,.84)+v3(0,y+.16)),ring(r*.72,4).map(func(q):return Basis(Vector3.UP,PI/4.)*q*Vector3(1.,1.,.84)+v3(0,y+.22)),ring(r*.36,4).map(func(q):return Basis(Vector3.UP,PI/4.)*q*Vector3(1.,1.,.84)+v3(0,y+.56)),ring(.04,4).map(func(q):return q+v3(0,y+.86))])
		sheet(c("#6A8458"),[ring(r,4).map(func(q):return Basis(Vector3.UP,PI/4.)*q*Vector3(1.,1.,.84)+v3(0,y+.15)),ring(.04,4).map(func(q):return q+v3(0,y+.10))])
		for i in 4:
			var a:=PI/4.+PI*.5*i
			var tip:=Vector3(sin(a)*r,y+.16,cos(a)*r*.84)
			cord(c("#EDC062","Gold"),smooth([tip*Vector3(.8,1,.8)+v3(0,.05),tip,tip*Vector3(1.08,1.,1.08)+v3(0,.18)]),[.05,.04,.02])
			put(X(tip-v3(0,.40),V,1.5),func():lathe("#FFB04A",[0,0,.05,.01,.085,.09,.05,.17,0,.18],"Glow",10,.03))
	put(X(v3(0,3.62)),func():lathe("#EDC062",[0,0,.10,.02,.05,.10,.10,.20,0,.34],"Gold"))
	door(v3(0,.34,.60),Vector2(.74,1.12),"#E0866A","matcha")
	emb("bear",v3(1.15,.72,1.15),.66,Vector3(0,-14,0))
	for i in 2:box("#C9B083",v3(0,.24-.14*i,1.45+.24*i),Vector3(1.0,.12,.26))
	grin(v3(0,1.72,.60),.40)
func l_spring()->void: # a peach with a steaming roof
	A="#F2A65A"
	put(X(v3(0,1.42),Vector3(0,0,0)),func():
		blob("#FFC2A8",v3(-.40,0),Vector3(2.4,2.75,2.4),"Fluff",Vector3(0,0,8))
		blob("#FFB09A",v3(.40,0),Vector3(2.4,2.75,2.4),"Fluff",Vector3(0,0,-8)))
	cord(c("#F0866F"),smooth([v3(0,2.72,.3),v3(0,2.36,.92),v3(0,1.9,1.10)]),[.03,.05,.02])
	cord(c("#9A6A4A"),smooth([v3(0,2.6),v3(.05,3.0),v3(.24,3.2)]),[.13,.10,.08])
	for s in [[-1,62],[1,50]]:petal(c("#8FC97A","Satin"),X(v3(.06,2.82),Vector3(24,0,-s[0]*s[1])),.74,1.40,.3)
	door(v3(0,.0,1.16),Vector2(.86,1.15),"#F28BA6","drop")
	for i in 3:sheet(c(["#F0718F","#FFF3EA","#F0718F"][i],"Satin"),[[v3(-.54+.36*i,1.40,1.30),v3(-.20+.36*i,1.40,1.30)],[v3(-.55+.36*i,1.12,1.38),v3(-.19+.36*i,1.12,1.38)],[v3(-.56+.36*i,.88,1.36),v3(-.18+.36*i,.88,1.36)]],false)
	rod("#C99A6B",v3(-.70,1.42,1.30),v3(.70,1.42,1.30),.04)
	for k in [-1.,1.]:pane(Vector3(sin(k*.78)*1.55,1.32,cos(k*.78)*1.28),Vector2(.44,.44),k*52)
	grin(v3(0,1.76,1.17),.62)
	for k in [-1.,1.]:puff_smoke(v3(k*.9,2.55,-.5))
	for i in 9:blob(["#B9ADB0","#A89CA4","#C9BEBE"][i%3],Vector3(sin(i*.7-2.8)*1.7,.12,cos(i*.7-2.8)*1.45),Vector3(.5,.30,.42),"Satin")
	bulbs(v3(-1.5,1.9,.9),v3(1.5,1.9,.9),8,.5)
func l_festival()->void: # a gate, a shrine for wishes and a paper dragon
	A="#F0566F"
	for k in [-1.,1.]:
		cord(c("#E0566A","Satin"),[v3(k*1.35,0,.75),v3(k*1.22,2.6,.75)],.14)
		tube("#4A3A5A",v3(k*1.35,0,.75),.22,.24)
	cord(c("#E0566A","Satin"),smooth([v3(-1.85,3.0,.75),v3(-.9,2.78,.75),v3(.9,2.78,.75),v3(1.85,3.0,.75)]),.16)
	cord(c("#4A3A5A","Satin"),smooth([v3(-1.95,3.18,.75),v3(-.9,2.96,.75),v3(.9,2.96,.75),v3(1.95,3.18,.75)]),.10)
	rod("#E0566A",v3(-1.4,2.25,.75),v3(1.4,2.25,.75),.09,"Satin")
	sign_(v3(0,2.52,.86),.72,"#4A3A5A","crescent")
	box("#6A4A78",v3(0,.16,-.35),Vector3(2.9,.32,1.7))
	box("#F7D9B0",v3(0,.95,-.5),Vector3(1.9,1.35,1.1))
	sheet(c("#7A5AA8","Satin"),[[v3(-1.6,1.55,.5),v3(1.6,1.55,.5)],[v3(-1.3,1.85,.05),v3(1.3,1.85,.05)],[v3(-1.1,2.25,-.5),v3(1.1,2.25,-.5)],[v3(-1.3,1.85,-1.0),v3(1.3,1.85,-1.0)]],false)
	cord(c("#EDC062","Gold"),[v3(-1.6,1.55,.5),v3(1.6,1.55,.5)],.05)
	door(v3(0,.30,.08),Vector2(.72,.95),"#F2C77E","star")
	for i in 8:
		var x:=-1.05+.30*i
		put(X(v3(x,1.98-.14*sin(PI*i/7.),.80),V,1.7),func():lathe(["#FF9C7A","#FFD35C","#FF9FBE","#8FD6E8"][i%4],[0,0,.040,.004,.075,.040,.086,.085,.072,.132,.040,.165,0,.168],"Glow",12,.03))
	for k in [-1.,1.]:put(X(v3(k*1.62,0,1.0)),func():
		box("#8A7A9A",v3(0,.20),Vector3(.46,.40,.46))
		emb("cat",v3(0,.66,.05),.56))
	var line:=smooth(range(9).map(func(i):return v3(-1.9+.47*i,3.38+.16*sin(i*1.5),.45+.20*cos(i*1.5))),5)
	cord(c("#8FD6C8","Satin"),line,range(line.size()).map(func(i):return .19 if i>6 else .05+.02*i),false,14)
	for i in range(2,line.size(),2):petal(c("#FFD35C","Satin"),X(line[i]+v3(0,.13),Vector3(0,90,0)),.18,.26,.1)
	emb("dragon",line[-1]+v3(.12,.12,.16),.80)
	grin(v3(0,1.40,.08),.36)
func l_park()->void: # a circus tent with a star on top
	A="#FFD35C"
	for i in 16:
		var a:=TAU*i/16.
		var b:=TAU*(i+1)/16.
		var p=func(t:float,r:float,y:float)->Vector3:return Vector3(sin(t)*r,y,cos(t)*r)
		var tint:String=["#F0566F","#FFFDF6"][i%2]
		sheet(c(tint,"Satin"),[[v3(0,3.35),v3(0,3.35)],[p.call(a,.42,2.70),p.call(b,.42,2.70)],[p.call(a,1.1,2.10),p.call(b,1.1,2.10)],[p.call(a,1.72,1.72),p.call(b,1.72,1.72)],[p.call(a,1.74,1.58),p.call(b,1.74,1.58)],[p.call((a+b)*.5-.06,1.75,1.44),p.call((a+b)*.5+.06,1.75,1.44)]],false)
		sheet(c(["#FFE7B0","#8FC0F5"][i%2],"Satin"),[[p.call(a,1.62,1.75),p.call(b,1.62,1.75)],[p.call(a,1.52,0),p.call(b,1.52,0)]],false)
		blob("#EDC062",p.call(a,1.74,1.60),Vector3.ONE*.13,"Gold")
	rod("#EDC062",v3(0,3.2),v3(0,3.85),.04,"Gold")
	emb("star",v3(0,3.92),.62)
	door(v3(0,.0,1.54),Vector2(.95,1.2),"#8E7BE0","popcorn")
	for k in [-1.,1.]:
		put(X(v3(k*.72,.0,1.50)),func():ribbon(c("#F0566F","Velvet"),smooth([v3(0,1.55),v3(-k*.16,.9,.06),v3(k*.14,.62,.05),v3(k*.10,.05,.02)]),.40))
		emb(["lollipop","balloons"][int(k>0.)],v3(k*1.65,.62,1.35),1.0)
	grin(v3(0,2.02,1.24),.66)
	bulbs(v3(-1.72,1.5,1.0),v3(0,1.62,1.86),6,.12)
	bulbs(v3(0,1.62,1.86),v3(1.72,1.5,1.0),6,.12)
func l_aquarium()->void: # the whale is the building
	A="#8FD6E8"
	put(X(v3(0,1.30,-.1)),func():
		blob("#6F9FE0",V,Vector3(3.5,2.7,2.9),"Satin")
		blob("#EAF4FF",v3(0,-.42,.12),Vector3(3.2,2.1,2.8),"Satin")
		for i in 7:cord(c("#C9DDF5"),range(9).map(func(j):
			var x:=-1.05+.35*i
			var t=j/8.
			var y=-.62-.5*t
			return v3(x*(1.-.2*t),y,.12+1.4*sqrt(maxf(.0,1.-pow((y+.42)/1.05,2.)-pow(x*(1.-.2*t)/1.6,2.))))),.018)
		for k in [-1.,1.]:
			put(X(v3(k*1.62,-.35,.45),Vector3(0,k*24,-k*30)),func():blob("#6F9FE0",V,Vector3(.95,.26,.70),"Satin"))
			blob("#3F4A78",v3(k*.98,.36,1.06),Vector3(.24,.30,.14),"Shiny",Vector3(0,k*38,0))
			blob("#FFFFFF",v3(k*.98+.04,.45,1.14),Vector3.ONE*.09,"Glow")
			blob("#FFA9B8",v3(k*1.18,.08,1.02),Vector3(.30,.17,.08),"Satin",Vector3(0,k*46,0))
			pane(Vector3(k*.62,-.52,1.40),Vector2(.42,.42),k*18)
		cord(c("#3F4A78"),smooth([v3(-.34,.30,1.36),v3(-.17,.20,1.42),v3(0,.27,1.43),v3(.17,.20,1.42),v3(.34,.30,1.36)]),.024))
	cord(c("#6F9FE0","Satin"),smooth([v3(-1.1,1.6,-.7),v3(-1.9,2.1,-.9),v3(-2.0,2.8,-.7)]),[.55,.30,.18])
	for k in [-1.,1.]:petal(c("#6F9FE0","Satin"),X(v3(-2.0,2.75,-.7),Vector3(0,0,k*62)),.55,.95,.2)
	for i in 5:cord(c("#BFEBFF","Glass"),smooth([v3(0,2.6,-.1),v3((i-2)*.16,3.3,-.1),v3((i-2)*.42,3.5,-.1),v3((i-2)*.55,3.15-.05*absf(i-2),-.1)]),[.07,.06,.03])
	for i in 6:blob("#DDF6FF",v3((i-2.5)*.28,3.45+.22*(i%3),.0),Vector3.ONE*(.12+.05*(i%2)),"Glass")
	door(v3(0,.0,1.36),Vector2(.80,1.06),"#F28BA6","goldfish")
	emb("starfish",v3(.9,2.42,.5),.44,Vector3(-40,0,0))
func l_lighthouse()->void: # it wears a nightcap
	A="#FFD35C"
	for i in 9:blob(["#9A96AA","#B4B0C2","#8A879C"][i%3],Vector3(sin(i*.7)*1.35,.14,cos(i*.7)*1.2),Vector3(.75,.50,.62),"Satin")
	lathe("#FFFDF6",[0,0,1.05,.1,.98,.5,.70,2.3,0,2.3],"Satin")
	for i in 3:
		var y:=.55+.66*i
		lathe("#F0718F",[1.00-.105*(i*1.05)-.02,y-.02,.99-.105*i*1.05,y,.94-.105*i*1.05,y+.32,.92-.105*i*1.05,y+.34],"Satin")
	put(X(v3(0,2.28)),func():
		lathe("#EDC062",[0,0,.95,.0,.98,.06,.92,.10,0,.10],"Gold")
		for i in 14:rod("#EDC062",Vector3(sin(i*TAU/14.)*.90,.08,cos(i*TAU/14.)*.90),Vector3(sin(i*TAU/14.)*.90,.34,cos(i*TAU/14.)*.90),.018,"Gold")
		cord(c("#EDC062","Gold"),ring(.90,44).map(func(q):return q+v3(0,.35)),.03,true)
		tube("#FFF1B8",v3(0,.10),.54,.72,"Glow")
		for i in 6:rod("#6A78B8",Vector3(sin(i*TAU/6.)*.55,.1,cos(i*TAU/6.)*.55),Vector3(sin(i*TAU/6.)*.55,.82,cos(i*TAU/6.)*.55),.028)
		grin(v3(0,.46,.56),.48))
	cord(c("#7F8FD8","Fluff"),smooth([v3(0,3.10),v3(.0,3.5),v3(.30,3.88),v3(.72,3.72),v3(.92,3.32)]),[.62,.46,.32,.20,.10],false,20)
	cord(c("#FFFFFF","Fluff"),ring(.60,40).map(func(q):return q+v3(0,3.08)),.13,true)
	blob("#FFFFFF",v3(.95,3.20),Vector3.ONE*.34,"Fluff")
	for i in 5:emb("star",v3(-.24+.2*i,3.46+.10*sin(i*2.),.46-.05*i),.18)
	door(v3(0,.16,1.0),Vector2(.74,1.05),"#7F8FD8","whale")
	pane(v3(-.26,1.62,.80),Vector2(.32,.36),-10)
	pane(v3(.30,2.0,.74),Vector2(.28,.32),12)

# --- 80 things to use ---------------------------------------------------------------------
func part(name_:String,pivot:Vector3)->void:
	on(name_)
	node.position=pivot
	at=Transform3D(Basis.IDENTITY,-pivot)
func feet_(hex:String,x:float,z:float,h:float,r:=.035)->void:
	for a in [-1.,1.]:
		for b in [-1.,1.]:rod(hex,v3(a*x*1.1,0,b*z*1.1),v3(a*x,h,b*z),r)
func hoop_(hex:String,r:float,y:float,thick:=.025,surface:="Satin")->void:cord(c(hex,surface),ring(r,44).map(func(q):return q+v3(0,y)),thick,true)
func swing_frame(hex:String,wide:float,h:float,deco_:String)->void:
	for k in [-1.,1.]:
		for z in [-1.,1.]:cord(c(hex),smooth([v3(k*wide,0,z*.36),v3(k*wide*.97,h*.6,z*.13),v3(k*wide*.95,h,0)]),.05)
		emb(deco_,v3(k*wide*.96,h+.10,.02),.30)
	rod(hex,v3(-wide,h,0),v3(wide,h,0),.05)

func s_cafe_machine()->void:
	box("#A9744A",v3(0,.24),Vector3(1.25,.48,.72))
	for k in [-1.,1.]:emb("heart",v3(k*.36,.24,.38),.20)
	move(v3(0,.48))
	box("#F28BA6",v3(0,.92),Vector3(1.0,.84,.56),"Shiny")
	put(X(v3(0,1.34)),func():lathe("#EDC062",[0,0,.42,0,.40,.10,.24,.26,.06,.32,.06,.38,0,.40],"Gold"))
	emb("crown",v3(0,1.80),.26)
	grin(v3(0,1.10,.29),.44)
	for k in [-1.,1.]:
		cord(c("#EDC062","Gold"),smooth([v3(k*.24,.86,.28),v3(k*.24,.84,.46),v3(k*.24,.74,.48)]),.035)
		cord(c("#C98F62"),[v3(k*.52,1.0,.1),v3(k*.68,1.22,.16)],.03)
		blob("#FFD35C",v3(k*.69,1.25,.17),Vector3.ONE*.12,"Shiny")
	for k in [-1.,1.]:emb("teacup",v3(k*.24,.58,.46),.24)
	for i in 5:blob(["#FFD35C","#9BDDAE","#8FC0F5"][i%3],v3(-.28+.14*i,.80,.29),Vector3.ONE*.06,"Glow")
func s_cafe_cup()->void:
	lathe("#F7E2D0",[0,0,.62,0,.64,.05,.3,.08,0,.08],"Porcelain")
	move(v3(0,.08))
	lathe("#FFF6EC",[0,.08,.30,.08,.50,.30,.60,.66,.62,.86,.57,.86,.54,.60,.42,.34,0,.32],"Porcelain")
	for i in 10:
		var a:=TAU*i/10.
		put(X(Vector3(sin(a)*.59,.60,cos(a)*.59),Vector3(-8,rad_to_deg(a),0)),func():emb(["heart","rose"][i%2],V,.18))
	hoop_("#EDC062",.60,.86,.022,"Gold")
	cord(c("#FFF6EC","Porcelain"),smooth([v3(.60,.72),v3(.90,.70),v3(.88,.38),v3(.50,.32)]),.055)
	pillow("#F28BA6",v3(0,.36),Vector3(.8,.12,.8),"flower")
	grin(v3(0,.36,.545),.32)
	seat(v3(0,.42,0))
func s_cafe_table()->void:
	put(X(v3(.34,0,-.1)),func():
		lathe("#FFF6EC",[0,0,.22,0,.06,.06,.05,.58,.36,.62,.37,.66,0,.67],"Porcelain")
		rod("#C98F62",v3(0,.6),v3(0,1.85),.03)
		put(X(v3(0,1.55)),func():
			for i in 10:
				var a:=TAU*i/10.
				var b:=TAU*(i+1)/10.
				sheet(c(["#F28BA6","#FFF9F2"][i%2],"Satin"),[[v3(0,.42),v3(0,.42)],[Vector3(sin(a)*.45,.28,cos(a)*.45),Vector3(sin(b)*.45,.28,cos(b)*.45)],[Vector3(sin(a)*.80,.0,cos(a)*.80),Vector3(sin(b)*.80,.0,cos(b)*.80)],[Vector3(sin(a)*.80,-.12,cos(a)*.80),Vector3(sin(b)*.80,-.12,cos(b)*.80)]],false))
		emb("cherry",v3(0,2.02),.24)
		emb("teacup",v3(-.12,.76,.14),.24)
		emb("strawberry",v3(.14,.76,.06),.18))
	put(X(v3(-.34,0,.10)),func():
		feet_("#C98F62",.22,.20,.38)
		pillow("#F28BA6",v3(0,.40),Vector3(.60,.12,.56),"heart")
		cord(c("#C98F62"),smooth([v3(-.24,.38,-.22),v3(-.30,.95,-.28),v3(0,1.12,-.30),v3(.30,.95,-.28),v3(.24,.38,-.22)]),.035)
		emb("heart",v3(0,.80,-.27),.34)
		seat(v3(0,.46,.02),0))
func s_cafe_dome()->void:
	lathe("#FFF6EC",[0,0,.30,0,.08,.10,.07,.60,.46,.68,.48,.74,0,.75],"Porcelain")
	put(X(v3(0,.75)),func():
		tube("#FFE3EC",V,.30,.16,"Fluff")
		tube("#FFF9F2",v3(0,.16),.29,.06,"Fluff")
		tube("#F7B8C8",v3(0,.22),.28,.15,"Fluff")
		for i in 7:emb("strawberry",Vector3(sin(i*TAU/7.)*.20,.44,cos(i*TAU/7.)*.20),.13)
		grin(v3(0,.10,.305),.24))
	move(v3(0,.76,-.42))
	put(X(v3(0,.76)),func():lathe("#DDF6FF",[.43,0,.44,.30,.34,.54,0,.64],"Glass"))
	hoop_("#EDC062",.435,.77,.018,"Gold")
	blob("#EDC062",v3(0,1.44),Vector3.ONE*.12,"Gold")
func s_bakery_oven()->void:
	A="#F28BA6"
	dome("#D98A6A",v3(0,.36),.72,.92)
	box("#C9785A",v3(0,.18),Vector3(1.40,.36,1.0))
	for i in 9:
		var a:=-1.2+.3*i
		box(["#E8A488","#C9785A"][i%2],v3(sin(a)*.40,.52+cos(a)*.38,.66),Vector3(.17,.13,.14),"Soft",Vector3(0,0,-rad_to_deg(a)))
	pad(c("#5A3A34"),"round",X(v3(0,.56,.62)),Vector2(.70,.70),.04,32)
	for i in 5:pad(c(["#FF9D4D","#FFD35C"][i%2],"Glow"),"drop",X(v3(-.18+.09*i,.46,.66)),Vector2(.13,.22+.05*(i%2)),.03,24)
	tube("#C9785A",v3(.0,1.20,-.15),.16,.55)
	puff_smoke(v3(0,1.88,-.15),"#FFF3E6")
	grin(v3(0,1.10,.56),.40)
	move(v3(0,.24,.72))
	pad(c("#F0718F","Shiny"),"round",X(v3(0,.54,.72)),Vector2(.66,.66),.06,32)
	pane(v3(0,.56,.76),Vector2(.26,.26))
	rod("#EDC062",v3(-.12,.80,.80),v3(.12,.80,.80),.025,"Gold")
func s_bakery_sack()->void:
	move(V)
	lathe("#F7ECD6",[0,0,.50,0,.62,.14,.60,.36,.44,.50,0,.52],"Fluff",9,.05)
	pillow("#FFFDF4",v3(0,.50),Vector3(.86,.16,.86),"cloud")
	emb("bun",v3(0,.24,.62),.34)
	for k in [-1.,1.]:emb("heart",v3(k*.38,.26,.48),.14,Vector3(0,k*36,0))
	seat(v3(0,.54))
	rest()
	for i in 7:blob("#FFFDF6",v3(sin(i*.9)*.72,.03,cos(i*.9)*.66),Vector3(.30,.08,.24),"Fluff")
func s_bakery_pretzel()->void:
	swing_frame("#B9743F",.80,1.95,"croissant")
	move(v3(0,1.95))
	for k in [-1.,1.]:cord(c("#FFE0B0"),smooth([v3(k*.42,1.92),v3(k*.44,1.2),v3(k*.40,.60)]),.022)
	cord(c("#C9803F","Shiny"),smooth([v3(-.10,.40,.10),v3(-.45,.44,.05),v3(-.55,.72),v3(-.30,.92),v3(0,.62,.0),v3(.30,.92),v3(.55,.72),v3(.45,.44,.05),v3(.10,.40,.10)]),.085)
	box("#D99A55",v3(0,.40,.02),Vector3(.95,.10,.42),"Shiny")
	for i in 12:blob("#FFFFFF",v3(-.42+.077*i,.455,.12*sin(i*2.)),Vector3.ONE*.035)
	grin(v3(0,.40,.24),.22)
	seat(v3(0,.46,.02))
func s_bakery_pin()->void:
	box("#E9C795",v3(0,.36),Vector3(1.25,.08,.62))
	feet_("#C98F62",.50,.22,.34,.04)
	pad(c("#FFF1D6","Fluff"),"cloud",up(v3(0,.405)),Vector2(1.05,.52),.05,40)
	for k in [-1.,1.]:emb("cookie",v3(k*.46,.45,.24),.14,Vector3(-80,0,0))
	move(v3(0,.62))
	put(X(v3(0,.62),Vector3(0,0,90)),func():
		lathe("#D9A05F",[0,-.46,.17,-.46,.18,-.42,.18,.42,.17,.46,0,.46],"Shiny")
		for k in [-1.,1.]:lathe("#F0718F",[0,k*.46,.055,k*.48,.07,k*.60,.04,k*.68,0,k*.69],"Shiny")
		for i in 3:cord(c("#F28BA6","Satin"),ring(.183,30).map(func(q):return q+v3(0,-.24+.24*i)),.016,true))
	grin(v3(0,.62,.185),.22)
	for i in 6:emb("heart",v3(-.35+.14*i,.62+.18*cos(i*2.2),.18*sin(i*2.2)),.08,Vector3(-90+i*126,0,0))
func s_flowers_cart()->void:
	for k in [-1.,1.]:put(X(v3(k*.52,.28,.40)),func():
		cord(c("#C98F62"),rim(.25),.035,true)
		for i in 6:rod("#E9C795",V,v3(sin(i*TAU/6.)*.25,cos(i*TAU/6.)*.25),.014)
		emb("daisy",v3(0,0,.04),.15))
	for k in [-1.,1.]:rod("#FFF9F2",v3(k*.78,.4,-.30),v3(k*.78,1.62,-.30),.03)
	awning(v3(0,1.55,-.32),1.75,.85,"#8FCB7A","#FFF9F2",9)
	box("#F7B8C8",v3(0,.55),Vector3(1.60,.30,.74),"Satin")
	grin(v3(0,.54,.38),.32)
	move(v3(0,.66))
	for i in 15:
		var p:=v3(-.66+.33*(i%5),.92+.13*(i/5),.24-.24*(i/5))
		cord(c("#7CC07A"),[v3(p.x*.95,.62,p.z),p],.014)
		if i%3==0:rose(c(["#F0566F","#FF9FBE"][i%2]),X(p,Vector3(-30,0,0)),.26)
		elif i%3==1:daisy(c(["#FFFFFF","#C9A2E8"][i%2]),c("#FFD35C"),X(p,Vector3(-30,0,0)),.28)
		else:emb("lavender",p,.28)
func s_flowers_can()->void:
	pond(v3(0,.0,.42),Vector2(1.0,.7))
	for i in 5:emb("daisy",v3(-.4+.2*i,.12,.72),.17,Vector3(-30,0,0))
	for k in [-1.,1.]:cord(c("#C98F62"),smooth([v3(k*.42,0,-.2),v3(k*.42,.5,-.2),v3(k*.38,.86,-.2)]),.04)
	move(v3(0,.82,-.2))
	lathe_can()
func lathe_can()->void:
	put(X(v3(0,.50,-.2)),func():lathe("#8FC0F5",[0,0,.32,0,.34,.04,.27,.54,.24,.54,.26,.40,0,.38],"Shiny"))
	cord(c("#8FC0F5","Shiny"),smooth([v3(0,.62,.08),v3(0,.84,.38),v3(0,1.10,.56)]),[.09,.06,.05])
	put(X(v3(0,1.12,.58),Vector3(50,0,0)),func():lathe("#8FC0F5",[0,-.02,.05,0,.13,.08,.13,.10,0,.12],"Shiny"))
	cord(c("#EDC062","Gold"),smooth([v3(0,1.02,.02),v3(0,1.28,-.2),v3(0,1.10,-.52),v3(0,.70,-.50)]),.03)
	hoop_("#FFFFFF",.28,.0)
	grin(v3(0,.80,.10),.30)
	emb("daisy",v3(.22,.66,.06),.16,Vector3(0,40,0))
func s_flowers_tulip()->void:
	for i in 4:petal(c("#8FCB7A","Satin"),X(v3(0,.02),Vector3(66,i*90+45,0)),.42,.72,.3)
	lathe("#F0718F",[0,.02,.22,.03,.46,.16,.56,.36,.50,.40,.40,.30,0,.28],"Satin",6,.05)
	for i in 5:
		var a:=PI+(i-2)*.72
		put(X(Vector3(sin(a)*.40,.24,cos(a)*.40),Vector3(0,rad_to_deg(a),0)),func():
			petal(c(["#F0718F","#FF9FBE"][i%2],"Satin"),X(V,Vector3(10,0,0)),.62,1.05-.08*absf(i-2),-.22,.6)
			petal(c("#FFD1DF","Satin"),X(v3(0,.05,-.03),Vector3(10,180,0)*Vector3(-1,1,1)),.50,.90-.08*absf(i-2),.22,.6))
	pillow("#FFE58A",v3(0,.36),Vector3(.66,.16,.66),"flower")
	grin(v3(0,.22,.50),.30)
	emb("bee",v3(.52,1.20,.0),.24,Vector3(0,20,0))
	seat(v3(0,.42))
func s_flowers_wheel()->void:
	for k in [-1.,1.]:cord(c("#C98F62"),smooth([v3(k*.42,0,-.05),v3(k*.10,.9,-.05)]),.045)
	emb("heart",v3(0,1.70,.02),.20,Vector3(0,0,180))
	move(v3(0,.96))
	cord(c("#C98F62"),rim(.60).map(func(q):return q+v3(0,.96)),.045,true)
	for i in 8:
		var a:=TAU*i/8.
		var p:=v3(sin(a)*.44,.96+cos(a)*.44,.03)
		pad(c(["#FFD9E6","#FFF1C2","#DDF0D0","#E4D9F7"][i%4],"Satin"),"drop",X(v3(sin(a)*.32,.96+cos(a)*.32),Vector3(0,0,-rad_to_deg(a)+180)),Vector2(.42,.56),.03,24)
		emb(["rose","daisy","blossom","lavender"][i%4],p+v3(0,0,.05),.24,Vector3(0,0,-rad_to_deg(a)))
	blob("#FFD35C",v3(0,.96,.06),Vector3(.24,.24,.12),"Fluff")
	grin(v3(0,.96,.12),.18)
func s_toyshop_horse()->void:
	move(V)
	for k in [-1.,1.]:
		cord(c("#F0566F","Shiny"),smooth([v3(k*.26,.26,-.72),v3(k*.26,.06,-.38),v3(k*.26,.03,0),v3(k*.26,.06,.38),v3(k*.26,.28,.74)]),.05)
		for z in [-.30,.30]:rod("#FFF1DC",v3(k*.26,.06,z),v3(k*.18,.42,z*.8),.055)
	blob("#FFF6E8",v3(0,.55),Vector3(.52,.46,.92),"Satin")
	cord(c("#FFF6E8","Satin"),smooth([v3(0,.62,.32),v3(0,.90,.50),v3(0,1.06,.54)]),[.19,.16,.15])
	blob("#FFF6E8",v3(0,1.10,.64),Vector3(.34,.32,.50),"Satin")
	blob("#F7C6B0",v3(0,1.04,.84),Vector3(.26,.22,.20),"Satin")
	for k in [-1.,1.]:
		petal(c("#FFF6E8","Satin"),X(v3(k*.12,1.22,.52),Vector3(0,0,-k*18)),.13,.20,.2)
		blob("#4A342F",v3(k*.155,1.14,.74),Vector3(.05,.08,.06),"Shiny")
		blob("#FFA9B8",v3(k*.15,1.04,.76),Vector3(.04,.07,.09),"Satin")
	for i in 8:blob(["#F28BA6","#F7B8C8"][i%2],v3(.03*sin(i*2.),1.30-.09*i,.48-.045*i),Vector3(.18,.18,.18),"Fluff")
	cord(c("#F28BA6","Fluff"),smooth([v3(0,.66,-.44),v3(0,.74,-.62),v3(0,.40,-.74)]),[.09,.12,.03])
	pillow("#8E7BE0",v3(0,.78,-.04),Vector3(.44,.10,.44),"round")
	emb("star",v3(.27,.56,.02),.18,Vector3(0,90,0))
	cord(c("#EDC062","Gold"),smooth([v3(-.17,1.02,.74),v3(-.20,.92,.30),v3(0,.86,.14),v3(.20,.92,.30),v3(.17,1.02,.74)]),.018)
	seat(v3(0,.82,-.04))
func s_toyshop_jack()->void:
	box("#8FC0F5",v3(0,.36),Vector3(.78,.72,.78),"Satin")
	for k in 4:put(X(v3(0,.36),Vector3(0,90*k,0)),func():
		pad(c("#FFF1C2","Satin"),"round",X(v3(0,0,.39)),Vector2(.54,.54),.02,36)
		emb(["star","heart","rocket","duck"][k],v3(0,0,.43),.34))
	cord(c("#EDC062","Gold"),[v3(.39,.36),v3(.54,.36),v3(.54,.54),v3(.62,.54)],.025)
	blob("#F0566F",v3(.64,.54),Vector3.ONE*.10,"Shiny")
	move(v3(0,.72))
	for i in 6:hoop_(["#F28BA6","#FFD35C"][i%2],.20,.58+.055*i,.026,"Shiny")
	blob("#FFE3CC",v3(0,1.10),Vector3.ONE*.46,"Satin")
	grin(v3(0,1.08,.22),.34)
	blob("#F0566F",v3(0,1.07,.25),Vector3.ONE*.07,"Shiny")
	for i in 3:
		var x:=(i-1)*.28
		cord(c(["#8E7BE0","#F0566F","#9BDDAE"][i],"Satin"),smooth([v3(x*.3,1.24),v3(x*.8,1.50),v3(x*1.35,1.36+.18*float(i==1))]),[.15,.10,.02])
		blob("#EDC062",v3(x*1.35,1.34+.20*float(i==1)),Vector3.ONE*.10,"Gold")
	for i in 9:emb("heart" if i%2 else "star",Vector3(sin(i*TAU/9.)*.25,.89,cos(i*TAU/9.)*.25),.10,Vector3(-50,i*40,0))
func s_toyshop_train()->void: # drives along +Z
	A="#F0566F"
	put(X(v3(0,.0,.62)),func():
		put(X(v3(0,.42),Vector3(90,0,0)),func():cord(c("#F0566F","Shiny"),[v3(0,-.26),v3(0,.28)],.24,false,24))
		box("#8FC0F5",v3(0,.55,-.30),Vector3(.52,.66,.34),"Satin")
		box("#FFD35C",v3(0,.91,-.30),Vector3(.62,.07,.46),"Satin")
		lathe("#FFD35C",[0,.60,.07,.60,.07,.78,.13,.90,0,.90],"Shiny")
		for i in 2:blob("#FFFFFF",v3(0,1.02+.15*i,-.05*i),Vector3.ONE*(.18+.05*i),"Fluff")
		grin(v3(0,.44,.29),.34)
		blob("#FFA05C",v3(0,.43,.31),Vector3.ONE*.08,"Shiny"))
	put(X(v3(0,0,-.28)),func():
		box("#9BDDAE",v3(0,.32),Vector3(.60,.26,.74),"Satin")
		pillow("#FFF1C2",v3(0,.45),Vector3(.52,.10,.62))
		emb("star",v3(.31,.32,0),.18,Vector3(0,90,0))
		emb("star",v3(-.31,.32,0),.18,Vector3(0,-90,0)))
	rod("#8A7A9A",v3(0,.22,.2),v3(0,.22,.0),.03)
	for z in [.80,.38,-.05,-.50]:
		for k in [-1.,1.]:put(X(v3(k*.31,.14,z),Vector3(0,k*90,0)),func():
			cord(c("#8E7BE0","Shiny"),rim(.10),.04,true)
			pad(c("#FFD35C","Shiny"),"star",X(v3(0,0,.02)),Vector2(.14,.14),.03,30))
	seat(v3(0,.50,-.28))
func s_toyshop_chimes()->void:
	for k in [-1.,1.]:cord(c("#C98F62"),smooth([v3(-.78,.40,k*.34),v3(0,.44,k*.24),v3(.78,.48,k*.15)]),.05)
	feet_("#C98F62",.62,.20,.42,.045)
	for i in 8:
		var h:=.82-.055*i
		part("N%d"%i,v3(-.68+.195*i,.50,0))
		box(["#F0566F","#FF9D4D","#FFD35C","#9BDDAE","#6FC8C8","#8FC0F5","#8E7BE0","#F28BA6"][i],v3(-.68+.195*i,.51),Vector3(.165,.06,h),"Shiny")
		for z in [-1.,1.]:blob("#FFFFFF",v3(-.68+.195*i,.55,z*h*.36),Vector3.ONE*.05,"Pearl")
		emb(["star","heart"][i%2],v3(-.68+.195*i,.55),.10,Vector3(-90,0,0))
	rest()
	for k in [-1.,1.]:put(X(v3(k*.35,.75,.30),Vector3(60,0,k*20)),func():
		rod("#E9C795",V,v3(0,.42),.018)
		blob(["#F0566F","#8FC0F5"][int(k>0.)],V,Vector3.ONE*.13,"Shiny"))
func s_boutique_mirror()->void:
	lathe("#F7B8C8",[0,0,.46,0,.48,.05,.10,.10,0,.10],"Satin")
	move(v3(0,.08))
	pad(c("#DDEBFA","Pearl"),"round",X(v3(0,.98)),Vector2(.86,1.44),.05,52)
	cord(c("#EDC062","Gold"),outline("round",60).map(func(q):return v3(q.x*.90,.98+q.y*1.48,.02)),.05,true)
	for i in 5:blob("#FFFFFF",v3(-.24+.05*i,1.26-.16*i,.045),Vector3(.05,.18,.01),"Glow",Vector3(0,0,-32))
	bow(c("#F0718F","Satin"),X(v3(0,1.76,.05)),.56)
	for i in 12:
		var a:=TAU*(i+.5)/12.
		if absf(a-PI)>.0:emb(["rose","heart","star"][i%3],v3(sin(a)*.47,.98-cos(a)*-.77,.06),.15)
	grin(v3(0,.55,.06),.24)
func s_boutique_form()->void:
	lathe("#EDC062",[0,0,.30,0,.30,.04,.05,.10,.04,.50,0,.50],"Gold")
	move(v3(0,.42))
	put(X(v3(0,.36)),func():
		lathe("#F7A8C0",[0,.10,.50,.0,.52,.05,.36,.34,.13,.56,.17,.76,.20,.92,.08,1.0,0,1.0],"Satin",10,.12)
		for i in 3:cord(c("#FFF9F2","Fluff"),range(40).map(func(j):return Vector3(sin(TAU*j/40.)*(.51-.09*i),.08+.13*i+.02*sin(j*TAU/5.),cos(TAU*j/40.)*(.51-.09*i))),.026,true)
		cord(c("#F0566F","Satin"),ring(.14,30).map(func(q):return q+v3(0,.56)),.03,true)
		bow(c("#F0566F","Satin"),X(v3(0,.57,.16)),.36)
		for k in [-1.,1.]:blob("#FFD9E6",v3(k*.22,.86,0),Vector3.ONE*.24,"Fluff")
		for i in 9:emb("heart",Vector3(sin(i*TAU/9.)*.40,.26,cos(i*TAU/9.)*.40),.10,Vector3(-30,i*40,0))
		tube("#C98F62",v3(0,1.0),.05,.08)
		blob("#EDC062",v3(0,1.12),Vector3.ONE*.10,"Gold"))
func s_boutique_scent()->void:
	move(V)
	blob("#E4C9F7",v3(0,.46),Vector3(.86,.86,.62),"Glass")
	blob("#F28BA6",v3(0,.38),Vector3(.70,.60,.48),"Shiny")
	lathe("#EDC062",[0,.86,.12,.86,.14,.92,.10,1.02,.13,1.06,0,1.08],"Gold")
	put(X(v3(0,1.22),Vector3(0,20,0)),func():crystal(c("#F7B8E0","Crystal"),X(v3(0,-.16)),.26,.38))
	cord(c("#C9A2E8","Satin"),smooth([v3(.10,.98),v3(.42,1.04),v3(.52,.80,.12)]),.03)
	blob("#C9A2E8",v3(.54,.66,.14),Vector3(.26,.32,.26),"Satin")
	for i in 7:cord(c("#EDC062","Satin"),[v3(.54,.50,.14),v3(.54+.07*sin(i*.9),.34,.14+.07*cos(i*.9))],.012)
	bow(c("#FFFFFF","Satin"),X(v3(0,.86,.13)),.34)
	grin(v3(0,.44,.33),.36)
	rest()
	pad(c("#F7E3F0","Satin"),"scallop",up(v3(0,.01)),Vector2(1.1,.9),.04,50)
func s_boutique_pouf()->void:
	move(V)
	lathe("#F28BA6",[0,.02,.46,.0,.60,.12,.60,.28,.48,.40,.16,.42,0,.36],"Velvet",12,.05)
	pad(c("#FFD35C","Shiny"),"round",up(v3(0,.40)),Vector2(.34,.34),.08,32)
	for k in 4:blob("#9A6A2A",v3(.05*(1 if k%2 else -1),.45,.05*(1 if k<2 else -1)),Vector3(.045,.02,.045))
	for i in 14:blob("#FFF9F2",Vector3(sin(i*TAU/14.)*.60,.20,cos(i*TAU/14.)*.60),Vector3.ONE*.09,"Pearl")
	frill(c("#FFD9E6","Satin"),func(t):return Vector3(sin(TAU*t)*.55,.10,cos(TAU*t)*.55),22,.10,.06)
	seat(v3(0,.46))
func s_library_globe()->void:
	lathe("#A9744A",[0,0,.36,0,.38,.06,.10,.14,.07,.34,0,.34],"Shiny")
	cord(c("#EDC062","Gold"),range(19).map(func(i):return v3(cos(-PI*.5+PI*i/18.)*.52,.88+sin(-PI*.5+PI*i/18.)*.52)),.035)
	move(v3(0,.88))
	blob("#8FC8F0",v3(0,.88),Vector3.ONE*.90,"Shiny")
	for i in 7:
		var n:=Vector3(sin(i*1.9),.7*cos(i*2.7),cos(i*1.9)).normalized()
		pad(c(["#A7D98A","#FFE0A6","#F7B8C8"][i%3],"Satin"),["heart","cloud","star"][i%3],lie(v3(0,.88)+n*.445,n,1.),Vector2(.34,.34),.04,40)
		emb(["bunny","whale","cat","dragon","bird","bear","fishbone"][i],v3(0,.88)+n*.50,.17,Vector3(-rad_to_deg(asin(n.y)),rad_to_deg(atan2(n.x,n.z)),0))
	for y in [.45,.435]:blob("#EDC062",v3(0,.88+(y if y==.45 else -.45)),Vector3.ONE*.09,"Gold")
func s_library_stack()->void:
	for i in 4:here(v3(.04*sin(i*2.),.065+.12*i,0),[6,-9,12,-4][i],1.,func():
		box(["#8E7BE0","#F28BA6","#8FC0F5","#F2C14E"][i],V,Vector3(.92-.05*i,.115,.80-.04*i),"Velvet")
		box("#FFF6E0",v3(.02,0,.03),Vector3(.90-.05*i,.075,.80-.04*i)))
	pillow("#FFF1E4",v3(0,.50),Vector3(.66,.14,.60))
	for i in 5:here(v3(0,.30+.21*i,-.44-.01*i),0,1.,func():box(["#9BDDAE","#E0866A","#C9A2E8","#7FB0D0","#F0718F"][i],V,Vector3(.92-.04*i,.20,.10),"Velvet",Vector3(-8,0,0)))
	emb("spellbook",v3(.46,.74,.0),.30,Vector3(0,-30,0))
	emb("cat",v3(-.30,1.46,-.44),.34)
	seat(v3(0,.56,.04))
func s_library_owl()->void:
	lathe("#8A6448",[0,0,.32,0,.34,.05,.08,.10,.06,.50,0,.50],"Shiny")
	move(v3(0,.46))
	blob("#B9906A",v3(0,.92),Vector3(.72,.86,.58),"Fluff")
	blob("#F3E2C4",v3(0,.80,.10),Vector3(.50,.56,.46),"Fluff")
	for i in 9:petal(c("#D9BC94","Soft"),X(v3((i%3-1)*.13,.92-.12*(i/3),.325-.02*(i/3)),Vector3(0,0,180)),.12,.11,.2)
	for k in [-1.,1.]:
		blob("#FFE7A8",v3(k*.16,1.12,.24),Vector3(.30,.30,.14),"Glow")
		blob("#4A342F",v3(k*.15,1.12,.31),Vector3(.13,.15,.05),"Shiny")
		blob("#FFFFFF",v3(k*.15+.03,1.16,.335),Vector3.ONE*.045,"Glow")
		cord(c("#EDC062","Gold"),rim(.155).map(func(q):return q+v3(k*.16,1.12,.31)),.016,true)
		put(X(v3(k*.36,.90),Vector3(0,0,k*12)),func():blob("#A67C58",V,Vector3(.18,.56,.40),"Fluff"))
		petal(c("#A67C58","Fluff"),X(v3(k*.22,1.27,.05),Vector3(0,0,-k*26)),.16,.24,.2)
	petal(c("#F2A65A","Shiny"),X(v3(0,1.06,.31),Vector3(24,0,180)),.10,.13,.4)
	lathe("#6A5AA8",[.26,1.32,.44,1.30,.40,1.36,.24,1.38,.20,1.56,0,1.58],"Velvet")
	emb("spellbook",v3(0,.60,.34),.34)
func s_library_slide()->void:slide_("#F0566F","#FFD35C","#8E7BE0","star")
func s_post_slide()->void:slide_("#FFF6EA","#F0566F","#8FC0F5","letter")
func slide_(bed:String,rail:String,wood:String,motif_:String)->void:
	for k in [-1.,1.]:
		rod(wood,v3(k*.40,0,-1.02),v3(k*.36,1.95,-.80),.05,"Satin")
		rod(wood,v3(k*.40,0,-.35),v3(k*.36,1.20,-.70),.045,"Satin")
		cord(c(rail,"Shiny"),smooth([v3(k*.36,1.44,-.85),v3(k*.37,1.36,-.55),v3(k*.38,.78,.15),v3(k*.38,.36,.72),v3(k*.38,.32,1.08)]),.05)
		emb(motif_,v3(k*.36,2.05,-.80),.28)
	for i in 5:rod(rail,v3(-.38,.22+.24*i,-1.0+.03*i),v3(.38,.22+.24*i,-1.0+.03*i),.028,"Shiny")
	var line:=smooth([v3(0,1.28,-.92),v3(0,1.26,-.62),v3(0,.70,.12),v3(0,.24,.70),v3(0,.18,1.08)],6)
	sheet(c(bed,"Shiny"),line.map(func(p):return range(9).map(func(i):return p+v3(-.34+.085*i,.05*pow(absf(i-4)/4.,2.)))),false)
	sheet(c(tone(bed,-.08),"Shiny"),line.map(func(p):return range(9).map(func(i):return p+v3(.34-.085*i,-.03+.05*pow(absf(i-4)/4.,2.)))),false)
	for i in 4:emb(["heart",motif_][i%2],line[4+i*4]+v3(0,.04),.18,Vector3(-52,0,0))
	awning(v3(0,1.95,-1.10),.95,.60,rail,"#FFF9F2",5)
	pillow("#FFD9E6",v3(0,.05,1.28),Vector3(.90,.12,.40))
	var s:=Marker3D.new()
	s.name="Seat"
	s.position=v3(0,1.32,-.80)
	node.add_child(s)
func s_station_engine()->void: # drives along +Z
	A="#8FD6E8"
	for z in [-.62,-.10,.45]:
		for k in [-1.,1.]:put(X(v3(k*.46,.24,z),Vector3(0,k*90,0)),func():
			cord(c("#F28BA6","Shiny"),rim(.19),.055,true)
			for i in 5:rod("#FFD35C",V,v3(sin(i*TAU/5.)*.19,cos(i*TAU/5.)*.19),.02)
			blob("#FFD35C",v3(0,0,.03),Vector3(.12,.12,.08),"Shiny"))
	box("#7F8FD8",v3(0,.40,-.05),Vector3(.80,.16,1.80),"Satin")
	put(X(v3(0,.80,.38),Vector3(90,0,0)),func():
		cord(c("#8FD6E8","Shiny"),[v3(0,-.42),v3(0,.42)],.38,false,32)
		for y in [-.36,0.,.36]:cord(c("#EDC062","Gold"),ring(.39,40).map(func(q):return q+v3(0,y)),.022,true))
	spun("#F28BA6",v3(0,1.10,.55),[0,0,.10,0,.10,.24,.20,.44,.17,.46,0,.42])
	for i in 4:blob("#FFFFFF",v3(.05*sin(i*2.),1.66+.16*i,.52-.11*i),Vector3.ONE*(.24+.06*i),"Fluff")
	blob("#EDC062",v3(0,1.22,.15),Vector3(.24,.26,.24),"Gold")
	grin(v3(0,.80,.81),.56)
	for k in [-1.,1.]:blob("#FFE7A8",v3(k*.30,.52,.86),Vector3.ONE*.14,"Glow")
	for i in 5:rod("#F28BA6",v3(-.30+.15*i,.34,.84),v3(-.36+.18*i,.10,1.06),.03,"Shiny")
	pillow("#FFF1C2",v3(0,.50,-.45),Vector3(.70,.14,.62))
	for k in [-1.,1.]:
		box("#8FD6E8",v3(k*.38,.64,-.50),Vector3(.08,.36,.70),"Satin")
		rod("#EDC062",v3(k*.36,.8,-.82),v3(k*.36,1.90,-.82),.03,"Gold")
		emb("star",v3(k*.44,.64,-.50),.24,Vector3(0,k*90,0))
	box("#8FD6E8",v3(0,.80,-.86),Vector3(.80,.70,.08),"Satin")
	awning(v3(0,1.84,-.98),.92,.62,"#F28BA6","#FFFDF6",6)
	seat(v3(0,.58,-.45))
func spun(hex:String,p:Vector3,profile:Array,surface:="Shiny")->void:put(X(p),func():lathe(hex,profile,surface))
func s_station_bell()->void:
	for k in [-1.,1.]:cord(c("#8FC0F5","Satin"),smooth([v3(k*.34,0),v3(k*.32,1.2),v3(k*.16,1.62),v3(0,1.70)]),.045)
	pillow("#F28BA6",v3(0,.03),Vector3(.95,.06,.62),"round")
	emb("hotair",v3(0,1.94),.44)
	move(v3(0,1.60))
	spun("#EDC062",v3(0,.92),[0,.10,.30,-.02,.34,.0,.26,.20,.20,.46,.08,.60,0,.62],"Gold")
	grin(v3(0,1.12,.26),.26)
	blob("#C9973F",v3(0,.88),Vector3.ONE*.14,"Gold")
	cord(c("#F0566F","Satin"),smooth([v3(0,.86),v3(.03,.66),v3(-.02,.46)]),.022)
	blob("#F0566F",v3(-.02,.40),Vector3(.12,.18,.12),"Fluff")
	bow(c("#F0718F","Satin"),X(v3(0,1.52,.08)),.36)
func s_station_trolley()->void:
	for k in [-1.,1.]:
		for z in [-.28,.28]:put(X(v3(k*.45,.10,z),Vector3(0,90,0)),func():cord(c("#6A5A7A","Shiny"),rim(.07),.035,true))
		cord(c("#EDC062","Gold"),smooth([v3(k*.62,.2,-.42),v3(k*.62,1.2,-.42),v3(k*.40,1.52,-.42),v3(0,1.60,-.42)]),.035)
	box("#EDC062",v3(0,.20),Vector3(1.30,.06,.84),"Gold")
	move(v3(0,.23))
	box("#C68B5C",v3(0,.38),Vector3(1.05,.30,.70),"Satin")
	for k in [-1.,1.]:box("#FFF3DC",v3(k*.34,.38),Vector3(.08,.31,.72))
	box("#8FC0F5",v3(-.02,.62),Vector3(.84,.18,.60),"Satin")
	emb("starfish",v3(-.22,.62,.32),.14)
	emb("hotair",v3(0,.38,.37),.26)
	pillow("#F28BA6",v3(0,.74),Vector3(.72,.14,.54))
	seat(v3(0,.80))
	rest()
	for k in [-1.,1.]:emb(["bear","bunny"][int(k>0.)],v3(k*.56,1.62,-.42),.24)
func s_station_booth()->void:
	A="#F28BA6"
	box("#F7C6D3",v3(0,.46),Vector3(.98,.92,.74),"Satin")
	for k in [-1.,1.]:rod("#FFF9F2",v3(k*.44,.9,.30),v3(k*.44,1.62,.30),.035)
	box("#FFF3DC",v3(0,1.26,-.30),Vector3(.96,.74,.08))
	awning(v3(0,1.62,-.34),1.15,.86,"#8FC0F5","#FFFDF6",7)
	box("#FFF9F2",v3(0,.95,.12),Vector3(1.10,.07,.66),"Satin")
	emb("bear",v3(.18,1.22,-.05),.50)
	sign_(v3(0,1.90,.30),.72,"#F0718F","rocket")
	grin(v3(0,.55,.38),.40)
	for k in [-1.,1.]:emb("star",v3(k*.34,.24,.39),.16)
	move(v3(-.24,.98,.16))
	pad(c("#FFD35C","Satin"),"square",X(v3(-.24,1.16,.18)),Vector2(.30,.38),.03,36)
	emb("heart",v3(-.24,1.18,.21),.16)
	for i in 3:rod("#C98F62",v3(-.34+.06*i,1.06,.20),v3(-.30+.06*i,1.06,.20),.008)
func s_post_stamp()->void:
	box("#C98F62",v3(0,.32),Vector3(.92,.10,.72))
	feet_("#C98F62",.36,.26,.30,.04)
	pad(c("#FFFDF6"),"square",up(v3(0,.375)),Vector2(.64,.48),.02,36)
	pad(c("#F0566F","Satin"),"heart",up(v3(0,.40)),Vector2(.28,.26),.02,30)
	move(v3(0,.40))
	spun("#F0566F",v3(0,.44),[0,0,.30,0,.31,.10,.24,.14,0,.14])
	spun("#E9B777",v3(0,.56),[0,0,.10,.0,.08,.30,.18,.48,.20,.64,.12,.76,0,.78])
	grin(v3(0,1.12,.185),.24)
	bow(c("#8FC0F5","Satin"),X(v3(0,.84,.11)),.34)
	emb("crown",v3(0,1.42),.22)
func s_post_parcels()->void:
	w=["parcels","#D9A66A","#F28BA6"]
	here(v3(-.22,0,-.05),0,1.12,func():
		A=w[1]
		B=w[2]
		d_parcels())
	A="#F28BA6"
	here(v3(.42,0,.18),-10,1.,func():
		box("#8FC0F5",v3(0,.22),Vector3(.46,.44,.44),"Satin")
		grin(v3(0,.22,.23),.26)
		blob("#FFFFFF",v3(0,.42),Vector3(.34,.12,.32),"Fluff"))
	move(v3(.42,.46,-.04))
	box("#A9D0FA",v3(.42,.48,.18),Vector3(.52,.10,.50),"Satin")
	bow(c("#F0566F","Satin"),X(v3(.42,.54,.18),Vector3(-50,0,0)),.46)
func s_post_plane()->void:
	box("#C98F62",v3(0,.20),Vector3(.70,.40,.62))
	grin(v3(0,.22,.32),.40)
	for k in [-1.,1.]:emb("letter",v3(k*.24,.10,.33),.14)
	put(X(v3(0,.52,-.02),Vector3(-24,0,0)),func():
		box("#8FC0F5",V,Vector3(.52,.08,1.0),"Satin")
		for k in [-1.,1.]:rod("#EDC062",v3(k*.23,.07,-.5),v3(k*.23,.07,.5),.025,"Gold")
		emb("heart",v3(0,.05,.38),.16,Vector3(-90,0,0)))
	move(v3(0,.72))
	put(X(v3(0,.80,-.04),Vector3(-24,0,0)),func():
		var tri:=func(hex:String,a:Vector3,b:Vector3,d:Vector3)->void:sheet(c(hex,"Satin"),[[a,b],[d,d]],false)
		for k in [-1.,1.]:
			tri.call("#FFFDF6",v3(0,.02,.66),v3(k*.56,.13,-.52),v3(k*.06,.02,-.52))
			tri.call("#F7C9D6",v3(0,.02,.66),v3(k*.06,.02,-.52),v3(0,-.22,-.48))
			cord(c("#F28BA6","Satin"),[v3(0,.03,.62),v3(k*.27,.085,-.50)],.013)
			emb("heart",v3(k*.24,.10,-.26),.17,Vector3(-90,0,0)))
func s_beach_castle()->void:
	move(V)
	lathe("#F2D3A0",[0,0,.88,0,.80,.22,.70,.26,0,.27],"Soft",12,.03)
	for i in 5:
		var p:Vector3=[v3(-.52,.22,.12),v3(.52,.22,.12),v3(-.30,.22,-.30),v3(.32,.22,-.30),v3(0,.22,.0)][i]
		var h:float=[.50,.50,.78,.78,1.05][i]
		var r:float=[.18,.18,.17,.17,.26][i]
		spun("#F2D3A0",p,[0,0,r*1.08,0,r,h,r*1.16,h+.02,r*1.16,h+.10,0,h+.10],"Soft")
		for j in 6:box("#F2D3A0",p+Vector3(sin(j*TAU/6.)*r*1.05,h+.14,cos(j*TAU/6.)*r*1.05),Vector3(.07,.09,.07))
		spire(["#FFB7A8","#8FE0D8","#C9A2E8","#FFD98A","#F28BA6"][i],p+v3(0,h+.10),r*.92,.30+.08*float(i==4),"Pearl",7)
		emb(["shell","starfish","shell","starfish","star"][i],p+v3(0,h+.46+.10*float(i==4)),.16)
	door(v3(0,.24,.28),Vector2(.30,.40),"#8FC0F5","shell")
	grin(v3(0,.92,.265),.28)
	rest()
	for i in 6:emb(["shell","starfish"][i%2],v3(sin(i*1.1-2.7)*.98,.07,cos(i*1.1-2.7)*.74),.20,Vector3(-60,i*40,0))
	here(v3(.72,0,.62),30,1.,func():
		A="#F0566F"
		lathe("#8FC0F5",[0,0,.13,0,.17,.24,.15,.24,.12,.04,0,.04],"Shiny")
		cord(c("#FFD35C","Shiny"),smooth([v3(-.16,.22),v3(0,.42),v3(.16,.22)]),.018))
func s_beach_duck()->void:
	pond(V,Vector2(1.7,1.5),"#8FE0E8","cloud")
	move(v3(0,.1))
	cord(c("#FFD84D","Shiny"),ring(.46,48).map(func(q):return q+v3(0,.22)),.20,true,20)
	pillow("#FFF1A8",v3(0,.20),Vector3(.62,.12,.62),"round")
	cord(c("#FFD84D","Shiny"),smooth([v3(0,.32,.46),v3(0,.58,.52),v3(0,.76,.50)]),[.16,.14,.18])
	blob("#FFD84D",v3(0,.90,.52),Vector3(.50,.46,.46),"Shiny")
	blob("#FF9D4D",v3(0,.84,.78),Vector3(.24,.10,.20),"Shiny")
	for k in [-1.,1.]:
		blob("#4A342F",v3(k*.13,.96,.72),Vector3(.07,.09,.05),"Shiny")
		blob("#FFFFFF",v3(k*.13+.02,.985,.745),Vector3.ONE*.028,"Glow")
		blob("#FFA9B8",v3(k*.19,.86,.68),Vector3(.09,.06,.05),"Satin")
		petal(c("#FFC933","Shiny"),X(v3(k*.60,.28,.10),Vector3(-50,k*20,-k*40)),.30,.42,.3)
	petal(c("#FFC933","Shiny"),X(v3(0,.30,-.56),Vector3(-34,0,0)),.30,.36,.3)
	bow(c("#F0566F","Satin"),X(v3(.16,1.14,.52),Vector3(0,0,-16)),.28)
	seat(v3(0,.27,-.02))
func s_beach_hammock()->void:
	for k in [-1.,1.]:here(v3(k*.98,0,0),0 if k<0. else 180,.82,func():
		A="#7FC98A"
		B="#B98A58"
		d_palm())
	A="#F28BA6"
	move(v3(0,1.25))
	var bed:=range(17).map(func(i):
		var t=i/16.
		var x=-.72+1.44*t
		var y:=.52+.42*pow(absf(2.*t-1.),2.2)
		return range(9).map(func(j):return v3(x,y+.10*pow(absf(j-4)/4.,2.),(-.36+.09*j)*(1.-.35*pow(absf(2.*t-1.),3.)))))
	for i in 16:sheet(c(["#F0718F","#FFF6EA","#8FD6E8","#FFF6EA"][i%4],"Satin"),[bed[i],bed[i+1]],false)
	for i in 16:sheet(c("#F7C6D3","Satin"),[bed[i+1].map(func(p):return p-v3(0,.012)),bed[i].map(func(p):return p-v3(0,.012))],false)
	for k in [-1.,1.]:
		for j in 5:rod("#FFF6E0",v3(k*.72,.94,(-.22+.11*j)),v3(k*.90,1.22,0),.010)
		for j in 7:cord(c("#FFF6E0"),[bed[4+j*1][8 if k>0. else 0],bed[4+j][8 if k>0. else 0]-v3(0,.13)],.012)
	pillow("#FFE58A",v3(-.42,.66),Vector3(.34,.14,.44))
	seat(v3(0,.56),90)
func s_beach_clam()->void:
	blob("#FBE6BC",V,Vector3(1.3,.14,1.0),"Fluff")
	clam_half(X(v3(0,.10,-.36),Vector3(94,0,0)))
	blob("#FFD9E6",v3(0,.19,.04),Vector3(.78,.12,.56),"Satin")
	blob("#FFFDF6",v3(0,.36,.08),Vector3.ONE*.34,"Pearl")
	grin(v3(0,.36,.25),.24)
	move(v3(0,.14,-.36))
	clam_half(X(v3(0,.14,-.36),Vector3(-6,0,0)))
	bow(c("#F28BA6","Satin"),X(v3(.34,.86,-.24),Vector3(0,0,-24)),.34)
	rest()
	for i in 3:emb(["note","starfish","shell"][i],v3([-.52,.55,.40][i],[.16,.10,.10][i],[.36,.34,.46][i]),.18)
# One ribbed half shell standing up from its hinge, hollow side to +Z.
func clam_half(T_:Transform3D)->void:
	put(T_,func():
		for side in [0,1]:
			var rows:=[]
			for i in 9:
				var r:=.10+.76*i/8.
				rows.append(range(37).map(func(j):
					var a:=lerpf(1.25,-1.25,j/36.)*(1. if side else -1.)
					var rib:=.022*absf(sin(a*7.))*r
					return v3(sin(a)*r*(1.+.05*cos(a*14.)*(i/8.)),cos(a)*r,-.26*sin(PI*.62*i/8.)*cos(a*.8)-rib-.02*(1-side))))
			sheet(c(["#C9A2E8","#F1DDFB"][side],"Pearl"),rows,false)
		cord(c("#FFF3FA","Pearl"),range(37).map(func(j):
			var a:=lerpf(-1.25,1.25,j/36.)
			return v3(sin(a)*.86*(1.+.05*cos(a*14.)),cos(a)*.86,-.26*sin(PI*.62)*cos(a*.8))),.028))
func s_forest_cap()->void:
	put(X(V),func():lathe("#FFF3E0",[0,0,.26,0,.20,.10,.18,.24,0,.26],"Satin"))
	grin(v3(0,.13,.215),.20)
	move(v3(0,.18))
	spun("#E9394F",v3(0,.18),[0,.02,.36,.0,.60,.02,.58,.14,.42,.28,.20,.35,0,.36])
	spun("#FFE3C9",v3(0,.17),[0,-.0,.56,.0,.58,.02],"Satin")
	for i in 11:
		var u:=.32 if i<4 else .50
		var a:=i*TAU/(4. if i<4 else 7.)
		blob("#FFFDF4",Vector3(sin(a)*u*.92,.50 if i<4 else .36,cos(a)*u*1.05),Vector3(.13,.05,.13) if i<4 else Vector3(.13,.11,.11),"Satin")
	seat(v3(0,.54))
	rest()
	for i in 8:petal(c("#8FC97A"),X(v3(sin(i*.8)*.36,0,cos(i*.8)*.36),Vector3(20,i*45,0)),.08,.22,.2,1.)
	emb("snail",v3(.46,.12,.30),.24)
func s_forest_swing()->void:
	swing_frame("#A9775A",.80,2.0,"bird")
	for i in 9:leaf(c(["#8FC97A","#A5D88A"][i%2]),X(v3(-.72+.18*i,2.02,.04),Vector3(40,i*40,i*30)),.24)
	move(v3(0,2.0))
	for k in [-1.,1.]:
		var line:=smooth([v3(k*.42,1.98),v3(k*.46,1.3),v3(k*.40,.48)],6)
		cord(c("#7FB86A"),line,.026)
		for i in range(1,line.size(),2):
			leaf(c("#8FC97A"),X(line[i],Vector3(20,i*70,k*50)),.17)
			if i%4==1:blossom(c("#FFC2D6"),c("#FFD35C"),X(line[i]+v3(0,0,.05)),.14)
	put(X(v3(0,.42)),func():
		box("#C99A6B",V,Vector3(.96,.10,.40))
		pillow("#CDE7A8",v3(0,.08),Vector3(.80,.08,.36),"cloud"))
	seat(v3(0,.52))
func s_forest_drum()->void:
	for i in 3:
		var x:float=[-.46,.02,.48][i]
		var s:float=[1.1,.9,.72][i]
		part("N%d"%i,v3(x,0,.06*i))
		put(X(v3(x,0,.06*i),V,s),func():
			lathe("#A9704A",[0,0,.12,.02,.24,.18,.27,.40,.25,.46,0,.46],"Shiny")
			lathe("#6A4530",[.27,.42,.31,.44,.30,.56,.24,.60,.22,.56],"Soft",16,.05)
			lathe("#FFF1DC",[0,.57,.23,.57,.24,.55],"Satin")
			emb(["heart","star","blossom"][i],v3(0,.595,0),.16,Vector3(-90,0,0))
			grin(v3(0,.26,.255),.24))
	rest()
	for k in [-1.,1.]:put(X(v3(k*.24,.86,.10),Vector3(70,0,k*30)),func():
		rod("#C99A6B",V,v3(0,.36),.018)
		blob("#F0566F",V,Vector3.ONE*.10,"Shiny"))
func s_forest_door()->void:
	put(X(V),func():lathe("#A9775A",[0,0,.50,0,.40,.10,.36,.8,.40,1.12,.26,1.20,0,1.18],"Soft",9,.06))
	crown_of(v3(0,1.42),.78,"#A5D88A",9)
	pad(c("#5A3A2A"),"round",X(v3(0,.52,.37)),Vector2(.46,.60),.02,36)
	emb("bear",v3(0,.48,.40),.32)
	emb("acorn",v3(.32,1.32,.34),.24)
	pane(v3(.02,.98,.385),Vector2(.20,.20))
	for i in 3:blob("#B9A99A",v3(-.12+.12*i,.03,.62),Vector3(.26,.06,.20),"Satin")
	move(v3(-.24,.5,.40))
	pad(c("#F2A65A","Satin"),"round",X(v3(0,.52,.42)),Vector2(.46,.60),.05,36)
	emb("heart",v3(0,.62,.46),.16)
	blob("#EDC062",v3(.15,.48,.46),Vector3.ONE*.06,"Gold")
func s_lake_swan()->void: # glides along +Z
	lathe_swan("#FFFDF8")
	pillow("#F7B8C8",v3(0,.36,-.10),Vector3(.60,.12,.62),"heart")
	seat(v3(0,.42,-.10))
	ripple(v3(0,.02,0),.72)
func lathe_swan(hex:String)->void:
	sheet(c(hex,"Satin"),range(9).map(func(i):
		var t=i/8.
		return range(25).map(func(j):
			var a=TAU*j/24.
			var r:=sin(PI*.5*t)
			return Vector3(sin(a)*.44*r,.04+.36*t*t+.10*t*maxf(0.,-cos(a)),cos(a)*.70*r))))
	cord(c(hex,"Satin"),outline("round",40).map(func(q):return Vector3(q.x*.88,.40+.10*maxf(0.,-q.y*2.),q.y*1.40)),.05,true)
	cord(c(hex,"Satin"),smooth([v3(0,.34,.56),v3(0,.62,.80),v3(0,.96,.66),v3(0,1.22,.62),v3(0,1.26,.80)]),[.16,.11,.09,.11,.12])
	blob(hex,v3(0,1.27,.80),Vector3(.26,.24,.30),"Satin")
	put(X(v3(0,1.23,.94),Vector3(90,0,0)),func():spire("#FF9D4D",V,.06,.18,"Shiny"))
	for k in [-1.,1.]:
		blob("#4A342F",v3(k*.10,1.30,.88),Vector3(.05,.07,.05),"Shiny")
		blob("#FFA9B8",v3(k*.115,1.23,.86),Vector3(.04,.05,.06),"Satin")
		for i in 4:petal(c(tone(hex,-.04*(i%2)),"Satin"),X(v3(k*.44,.30+.04*i,.26-.14*i),Vector3(-62+8*i,k*8,-k*14)),.30,.62,.25)
	emb("crown",v3(0,1.46,.76),.22)
	for i in 3:petal(c(hex,"Satin"),X(v3((i-1)*.10,.44,-.62),Vector3(-36,0,(1-i)*22)),.20,.36,.25)
func s_lake_pad()->void:
	pond(V,Vector2(1.7,1.6),"#8FDDE0")
	move(v3(0,.05))
	put(X(v3(0,.10)),func():
		sheet(c("#7CC98A","Satin"),[range(41).map(func(_i):return V),range(41).map(func(i):
			var a=.24+(TAU-.48)*i/40.
			return Vector3(sin(a)*.44,.05,cos(a)*.44)),range(41).map(func(i):
			var a=.24+(TAU-.48)*i/40.
			return Vector3(sin(a)*.60,.10+.02*sin(a*5.),cos(a)*.60)),range(41).map(func(i):
			var a=.24+(TAU-.48)*i/40.
			return Vector3(sin(a)*.62,.02+.02*sin(a*5.),cos(a)*.62)),range(41).map(func(_i):return v3(0,-.02))],false)
		for i in 9:
			var a:=.45+.67*i
			cord(c("#A9E0A4"),[v3(0,.03),Vector3(sin(a)*.52,.095,cos(a)*.52)],[.016,0.011,.005])
		for k in 3:emb("frog",Vector3(sin(2.2+k*.95)*.48,.20,cos(2.2+k*.95)*.48),.20))
	seat(v3(0,.17,.02))
	rest()
	emb("lotus",v3(.66,.14,.42),.34,Vector3(-30,0,0))
func s_lake_choir()->void:
	pond(V,Vector2(1.6,1.0),"#8FDDE0")
	for i in 4:
		var x:=-.51+.34*i
		part("N%d"%i,v3(x,.10,.10*absf(i-1.5)))
		put(X(v3(x,.10,.10*absf(i-1.5)-.05)),func():
			var g:String=["#8FD48A","#A9DF8A","#7CC99A","#B9E08A"][i]
			blob(g,v3(0,.17),Vector3(.32,.32,.28),"Shiny")
			blob("#F7F9DC",v3(0,.14,.08),Vector3(.24,.24,.16),"Satin")
			for k in [-1.,1.]:
				blob(g,v3(k*.09,.35,.03),Vector3.ONE*.13,"Shiny")
				blob("#4A342F",v3(k*.09,.36,.085),Vector3(.05,.065,.03),"Shiny")
				blob("#FFA9B8",v3(k*.13,.25,.10),Vector3(.05,.03,.03),"Satin")
			blob("#C9505F",v3(0,.23,.135),Vector3(.09,.08,.03),"Satin")
			bow(c(["#F0566F","#FFD35C","#8E7BE0","#F28BA6"][i],"Satin"),X(v3(0,.10,.15)),.18))
	rest()
	for i in 4:pad(c("#7CC98A","Satin"),"round",up(v3(-.51+.34*i,.07,.10*absf(i-1.5)-.03)),Vector2(.38,.36),.05,30)
	for i in 3:emb("note",v3(-.4+.4*i,.86+.10*(i%2),-.1),.22)
func s_lake_pier()->void:
	pond(v3(0,0,.35),Vector2(1.7,1.2),"#8FDDE0","cloud")
	for k in [-1.,1.]:
		for z in [-.5,.42]:rod("#A9775A",v3(k*.40,0,z),v3(k*.40,.52 if z<0. else .34,z),.06)
		cord(c("#FFF6E0"),smooth([v3(k*.40,.48,-.5),v3(k*.40,.40,-.05),v3(k*.40,.36,.42)]),.018)
	for i in 7:box(["#D9A97A","#C9955F"][i%2],v3(0,.30,-.58+.175*i),Vector3(.90,.07,.16))
	emb("duck",v3(-.62,.16,.62),.30,Vector3(0,40,0))
	emb("lotus",v3(.66,.12,.70),.28,Vector3(-30,0,0))
	spun("#FFE7A8",v3(.40,.56,-.5),[0,0,.08,.02,.09,.12,0,.17],"Glow")
	pillow("#8FC0F5",v3(0,.36,.34),Vector3(.52,.08,.40))
	seat(v3(0,.40,.40))
func s_meadow_puff()->void:
	cord(c("#8FCB7A"),smooth([V,v3(.06,.5),v3(0,.98)]),[.05,.04,.035])
	for i in 6:petal(c("#8FCB7A"),X(V,Vector3(60,i*60,0)),.18,.50,.3,.9)
	blob("#C9A97A",v3(0,1.0),Vector3.ONE*.16)
	grin(v3(0,.99,.08),.10)
	move(v3(0,1.0))
	for i in 60:
		var y:=1.-2.*(i+.5)/60.
		var n:=Vector3(sin(i*2.4)*sqrt(1.-y*y),y,cos(i*2.4)*sqrt(1.-y*y))
		cord(c("#FFFFFF"),[v3(0,1.)+n*.09,v3(0,1.)+n*.34],.004)
		snowflake(c("#FFFFFF","Fluff"),lie(v3(0,1.)+n*.36,n,1.),.13)
func s_meadow_sheep()->void:
	for k in [-1.,1.]:
		for z in [-.26,.26]:
			rod("#6A5A5F",v3(k*.24,0,z),v3(k*.24,.3,z),.065)
	move(v3(0,.1))
	blob("#FFFDF6",v3(0,.62),Vector3(.96,.80,1.06),"Fluff")
	for i in 22:
		var y:=1.-1.7*(i+.5)/22.
		var r:=sqrt(1.-y*y)
		blob("#FFFFFF",v3(0,.62)+Vector3(sin(i*2.4)*r*.42,y*.34,cos(i*2.4)*r*.46),Vector3.ONE*.34,"Fluff")
	blob("#FFE3D0",v3(0,.80,.58),Vector3(.44,.42,.32),"Satin")
	grin(v3(0,.78,.74),.36)
	for i in 5:blob("#FFFFFF",v3(-.18+.09*i,1.02-.02*absf(i-2),.56),Vector3.ONE*.20,"Fluff")
	for k in [-1.,1.]:petal(c("#FFE3D0","Satin"),X(v3(k*.20,.90,.52),Vector3(0,0,-k*104)),.15,.28,.25)
	emb("daisy",v3(.16,1.10,.62),.18)
	cord(c("#F0718F","Satin"),smooth([v3(-.24,.62,.52),v3(0,.54,.66),v3(.24,.62,.52)]),.035)
	emb("bell",v3(0,.50,.72),.18)
func s_meadow_picnic()->void:
	for i in 6:
		for j in 5:pad(c(["#F0718F","#FFF9F2"][(i+j)%2],"Fluff"),"square",up(v3(-.62+.25*i,.012,-.50+.25*j)),Vector2(.26,.26),.018,16)
	put(X(v3(.46,.0,-.22),Vector3(0,-20,0)),func():
		lathe("#D9A25F",[0,0,.24,0,.29,.26,.26,.26,.22,.05,0,.05],"Soft",12,.04)
		cord(c("#B9803F"),smooth([v3(-.27,.24),v3(0,.56),v3(.27,.24)]),.028)
		for i in 4:emb(["croissant","strawberry","bun","peach"][i],v3(-.12+.08*i,.32,.06*(i%2)),.18)
		bow(c("#F28BA6","Satin"),X(v3(0,.54,.03)),.24))
	emb("jamtoast",v3(-.50,.09,.24),.24,Vector3(-60,0,0))
	emb("teacup",v3(.42,.12,.34),.24)
	pillow("#FFE58A",v3(-.04,.08,.02),Vector3(.54,.14,.50),"flower")
	seat(v3(-.04,.16,.04))
func s_meadow_kite()->void:
	lathe("#E9C795",[0,0,.16,0,.17,.05,.06,.10,.06,.24,.17,.30,0,.32],"Shiny")
	for i in 5:hoop_("#FFFFFF",.085,.11+.025*i,.014)
	move(v3(0,.35))
	put(X(v3(0,1.10),Vector3(-10,0,0)),func():
		pad(c("#F0566F","Satin"),"heart",X(V),Vector2(.84,.80),.05,44)
		pad(c("#FF9FBE","Satin"),"heart",X(v3(0,.01,.03)),Vector2(.56,.52),.03,40)
		rod("#FFF6E0",v3(0,-.40,-.03),v3(0,.28,-.03),.014)
		grin(v3(0,.04,.06),.36)
		for i in 5:bow(c(["#FFD35C","#8FC0F5","#9BDDAE"][i%3],"Satin"),X(v3(.08*sin(i*1.4),-.52-.12*i,0),Vector3(0,0,20*sin(i))),.16))
	cord(c("#FFFFFF"),smooth([v3(0,.70),v3(.06,.5),v3(0,.28)]),.006)
func s_snow_sled()->void:
	sheet(c("#FFFFFF","Fluff"),range(13).map(func(i):
		var t=i/12.
		var h:=1.10*pow(cos(PI*.5*clampf((t-.10)/.90,0.,1.)),1.5)
		return range(17).map(func(j):
			var x=-1.+j/8.
			return v3(x*(.70+.10*(1.-t)),h*(1.-pow(absf(x),3.)*.95)+.10*float(absf(x)>.5 and absf(x)<.9)*(1.-t*.5),-1.35+2.75*t))),false)
	sheet(c("#EAF3FF","Fluff"),[range(9).map(func(j):return v3(-.72+.18*j,0,-1.36)),range(9).map(func(j):return v3(-.72+.18*j,1.10*(1.-pow(absf(-1.+j/4.),3.)*.95),-1.35))],false)
	for i in 5:emb("snowflake",v3(-.74 if i%2 else .74,.18+.12*(4-i)*.6,-.9+.5*i),.22)
	for k in [-1.,1.]:put(X(v3(k*.72,0,-1.0),V,.42),func():
		A="#7FB0A0"
		B="#8A6448"
		d_pine(true))
	A="#F0566F"
	move(v3(0,1.10,-1.10))
	for k in [-1.,1.]:cord(c("#EDC062","Gold"),smooth([v3(k*.24,1.12,-1.50),v3(k*.24,1.12,-.80),v3(k*.24,1.20,-.62),v3(k*.24,1.36,-.62)]),.025)
	box("#F0566F",v3(0,1.22,-1.12),Vector3(.60,.07,.82),"Shiny")
	pillow("#FFF9F2",v3(0,1.28,-1.14),Vector3(.50,.08,.56))
	emb("snowflake",v3(0,1.24,-.70),.18)
	seat(v3(0,1.32,-1.10))
func s_snow_snowman()->void:
	move(V)
	blob("#FFFFFF",v3(0,.40),Vector3(.92,.84,.86),"Fluff")
	blob("#FFFFFF",v3(0,1.02),Vector3(.66,.60,.60),"Fluff")
	for k in [-1.,1.]:
		put(X(v3(k*.16,1.26),Vector3(0,0,-k*10)),func():
			blob("#FFFFFF",v3(0,.24),Vector3(.18,.60,.15),"Fluff")
			blob("#FFC2D0",v3(0,.24,.055),Vector3(.09,.42,.06),"Satin"))
		cord(c("#8A6448"),smooth([v3(k*.42,.56,.1),v3(k*.66,.74,.14),v3(k*.74,.94,.16)]),[.03,.025,.012])
		blob("#F0566F",v3(k*.74,.96,.16),Vector3(.16,.18,.12),"Fluff")
	grin(v3(0,1.00,.30),.42)
	blob("#FF9FBE",v3(0,1.00,.325),Vector3(.10,.07,.06),"Shiny")
	cord(c("#8FC0F5","Fluff"),ring(.26,30).map(func(q):return q+v3(0,.78)),.075,true)
	ribbon(c("#8FC0F5","Fluff"),smooth([v3(.14,.76,.26),v3(.22,.56,.42),v3(.20,.36,.46)]),.16)
	for i in 3:emb("heart",v3(0,.62-.17*i,.42),.11)
	emb("crown",v3(0,1.40,.02),.20)
func s_snow_kettle()->void:
	box("#C98F62",v3(0,.32,-.1),Vector3(.98,.08,.66))
	feet_("#C98F62",.38,.24,.30,.04)
	for i in 3:emb(["mitten","teacup","gummy"][i],v3(-.32+.32*i,.50 if i!=1 else .48,.18),.24)
	for k in [-1.,1.]:rod("#EDC062",v3(k*.30,.36,-.18),v3(k*.30,.82,-.18),.028,"Gold")
	move(v3(0,.84,-.18))
	spun("#F0566F",v3(0,.58,-.18),[0,0,.20,.0,.29,.12,.27,.32,.16,.42,0,.43])
	spun("#F0566F",v3(0,1.0,-.18),[0,0,.17,.0,.10,.06,.03,.08,.05,.14,0,.17])
	cord(c("#F0566F","Shiny"),smooth([v3(0,.74,.06),v3(0,.84,.26),v3(0,1.0,.32)]),[.07,.05,.04])
	cord(c("#EDC062","Gold"),smooth([v3(-.24,.90,-.18),v3(-.16,1.26,-.18),v3(.16,1.26,-.18),v3(.24,.90,-.18)]),.026)
	for k in [-1.,1.]:emb("snowflake",v3(k*.20,.78,.02),.14,Vector3(0,k*46,0))
	grin(v3(0,.72,.105),.22)
func s_snow_ice()->void:
	pad(c("#CDE9FB","Shiny"),"round",up(v3(0,.01)),Vector2(1.6,1.6),.02,50)
	for i in 5:cord(c("#FFFFFF","Glow"),smooth([v3(sin(i*1.3)*.2,.03,cos(i*1.3)*.2),v3(sin(i*1.3+.5)*.45,.03,cos(i*1.3+.5)*.45),v3(sin(i*1.3+1.)*.70,.03,cos(i*1.3+1.)*.70)]),.007)
	for i in 13:blob("#FFFFFF",Vector3(sin(i*TAU/13.)*.80,.04,cos(i*TAU/13.)*.80),Vector3(.34,.14,.24),"Fluff")
	move(v3(0,.05))
	snowflake(c("#8FC0F5","Shiny"),up(v3(0,.12)),1.20)
	snowflake(c("#FFFFFF","Shiny"),up(v3(0,.16),30),.80)
	pillow("#F7B8C8",v3(0,.24),Vector3(.62,.14,.62),"flower")
	for i in 6:blob("#FFFFFF",Vector3(sin(i*TAU/6.)*.60,.14,cos(i*TAU/6.)*.60),Vector3.ONE*.12,"Pearl")
	seat(v3(0,.30))
func s_farm_tractor()->void: # drives along +Z
	for k in [-1.,1.]:
		put(X(v3(k*.42,.34,-.34),Vector3(0,k*90,0)),func():
			cord(c("#5A6A5A","Satin"),rim(.27),.085,true)
			for i in 12:box("#6F7F6A",v3(sin(i*TAU/12.)*.36,cos(i*TAU/12.)*.36),Vector3(.10,.05,.15),"Satin",Vector3(0,0,-i*30.))
			pad(c("#FFD35C","Shiny"),"flower",X(v3(0,0,.03)),Vector2(.36,.36),.06,40))
		put(X(v3(k*.34,.20,.52),Vector3(0,k*90,0)),func():
			cord(c("#5A6A5A","Satin"),rim(.14),.06,true)
			pad(c("#FFD35C","Shiny"),"flower",X(v3(0,0,.02)),Vector2(.20,.20),.05,36))
	blob("#E9394F",v3(0,.56,.38),Vector3(.62,.56,.86),"Shiny")
	for i in 14:blob("#FFE39A",v3(sin(i*2.4)*.30,.60+.22*cos(i*1.7),.42+.34*sin(i*1.1)).lerp(v3(0,.56,.38),-.06),Vector3.ONE*.04,"Satin")
	box("#E9394F",v3(0,.42,-.28),Vector3(.56,.20,.70),"Shiny")
	for i in 6:petal(c("#7CC07A","Satin"),X(v3(0,.82,.26),Vector3(74,i*60,0)),.18,.32,.3)
	cord(c("#C9D3DE","Shiny"),smooth([v3(.18,.76,.52),v3(.18,1.14,.52)]),.035)
	for i in 2:blob("#FFFFFF",v3(.18,1.24+.14*i,.50-.05*i),Vector3.ONE*(.14+.05*i),"Fluff")
	grin(v3(0,.54,.80),.40)
	put(X(v3(0,.90,.08),Vector3(-56,0,0)),func():cord(c("#5A4A4A","Shiny"),rim(.13),.025,true))
	rod("#5A4A4A",v3(0,.72,.20),v3(0,.90,.08),.02)
	pillow("#FFF1C2",v3(0,.56,-.32),Vector3(.48,.12,.44),"heart")
	box("#7CC07A",v3(0,.74,-.58),Vector3(.50,.40,.08),"Satin")
	seat(v3(0,.62,-.30))
func s_farm_jam()->void:
	for i in 6:pad(c(["#FF9D4D","#FFD35C"][i%2],"Glow"),"drop",X(v3(-.30+.12*i,.10,.18*cos(i*2.)),Vector3(0,i*30,0)),Vector2(.16,.24),.05,24)
	for i in 3:rod("#8A6448",v3(-.4+.1*i,.04,-.2+.2*i),v3(.4-.1*i,.05,.2-.2*i),.05)
	move(v3(0,.2))
	spun("#7F8FA8",v3(0,.18),[0,0,.34,0,.50,.16,.52,.44,.46,.54,.52,.58,.44,.58,.42,.50])
	pad(c("#D92F4F","Shiny"),"round",up(v3(0,.70)),Vector2(.86,.86),.06,40)
	for i in 5:emb("strawberry",v3(sin(i*1.3)*.24,.79,cos(i*1.3)*.24),.17,Vector3(-30,i*50,0))
	for i in 4:blob("#F7A8B8",v3(sin(i*1.8+.6)*.30,.76,cos(i*1.8+.6)*.28),Vector3.ONE*.08,"Glass")
	cord(c("#C99A6B"),[v3(.08,.72,.0),v3(.36,1.34,-.10)],.032)
	emb("heart",v3(.37,1.38,-.10),.16)
	for k in [-1.,1.]:cord(c("#EDC062","Gold"),smooth([v3(k*.50,.60,-.10),v3(k*.66,.56,0),v3(k*.50,.60,.10)]),.026)
	grin(v3(0,.42,.51),.40)
func s_farm_crow()->void:
	rod("#A9775A",V,v3(0,.55),.045)
	for i in 5:blob("#F2D58A",v3(sin(i*1.3)*.16,.05,cos(i*1.3)*.16),Vector3(.24,.12,.18),"Fluff")
	move(v3(0,.45))
	spun("#8FC0F5",v3(0,.46),[0,0,.24,0,.26,.06,.20,.40,.10,.46,0,.46],"Satin")
	rod("#A9775A",v3(-.55,.86),v3(.55,.86),.03)
	for k in [-1.,1.]:
		cord(c("#8FC0F5","Satin"),smooth([v3(k*.10,.86),v3(k*.32,.88),v3(k*.46,.84)]),[.11,.10,.11])
		for i in 6:cord(c("#F2D58A"),[v3(k*.46,.84),v3(k*(.60+.02*(i%2)),.84+.09*sin(i),.09*cos(i))],.014)
		emb("heart",v3(k*.11,.60,.215),.10)
	blob("#FBE3BE",v3(0,1.10),Vector3(.44,.42,.40),"Fluff")
	grin(v3(0,1.08,.20),.34)
	for i in 9:cord(c("#F2C66A"),[v3(sin(i*.7-2.8)*.18,1.20,cos(i*.7-2.8)*.14),v3(sin(i*.7-2.8)*.28,1.04,cos(i*.7-2.8)*.20)],.016)
	spun("#D9A25F",v3(0,1.24),[0,.02,.40,-.03,.41,.0,.19,.04,.16,.20,.08,.24,0,.24],"Soft")
	hoop_("#F0566F",.185,1.30,.028)
	emb("daisy",v3(.14,1.33,.14),.16)
	cord(c("#F0566F","Satin"),ring(.13,24).map(func(q):return q+v3(0,.90)),.04,true)
	emb("bird",v3(-.50,1.00,.02),.22)
func s_farm_basket()->void:
	lathe("#D9A25F",[0,0,.46,0,.62,.30,.56,.30,.42,.06,0,.06],"Soft",20,.03)
	for i in 3:hoop_("#B9803F",.50+.055*i,.07+.09*i,.030)
	for k in [-1.,1.]:cord(c("#B9803F"),smooth([v3(k*.62,.26,-.14),v3(k*.84,.40,0),v3(k*.62,.26,.14)]),.035)
	grin(v3(0,.16,.565),.30)
	move(v3(0,.2))
	pillow("#FFF6EA",v3(0,.30),Vector3(1.0,.14,1.0),"cloud")
	for i in 11:emb(["strawberry","cherry","strawberry"][i%3],Vector3(sin(i*TAU/11.)*.44,.42,cos(i*TAU/11.)*.44),.22,Vector3(-20,i*33,0))
	seat(v3(0,.38))
func s_bamboo_tipper()->void:
	pond(v3(0,.0,.26),Vector2(1.0,.72),"#A9E0DC")
	for i in 9:blob(["#B4B8A8","#C6C9BC"][i%2],v3(sin(i*.7)*.56,.07,.26+cos(i*.7)*.42),Vector3(.24,.16,.20),"Satin")
	for k in [-1.,1.]:
		rod("#A9CB6A",v3(k*.17,0,-.22),v3(k*.17,.66,-.22),.045,"Shiny")
		for i in 2:band_at("#7FA84F",v3(k*.17,.22+.26*i,-.22),.05)
	cord(c("#A9CB6A","Shiny"),smooth([v3(-.42,0,-.34),v3(-.42,1.05,-.34),v3(-.30,1.16,-.34),v3(0,1.10,-.30)]),.05)
	cord(c("#CDF2F2","Glass"),smooth([v3(.02,1.08,-.30),v3(.03,.85,-.28),v3(.03,.66,-.26)]),.03)
	emb("bird",v3(-.40,1.26,-.34),.24)
	move(v3(0,.58,-.22))
	put(X(v3(0,.60,-.12),Vector3(74,0,0)),func():
		cord(c("#C3DE85","Shiny"),[v3(0,-.46),v3(0,.42)],.085,false,20)
		for y in [-.24,.12]:cord(c("#7FA84F"),ring(.088,20).map(func(q):return q+v3(0,y)),.016,true)
		pad(c("#EEF6CF"),"round",up(v3(0,.425)),Vector2(.14,.14),.02,20))
	grin(v3(.0,.62,.0),.13)
func band_at(hex:String,p:Vector3,r:float)->void:cord(c(hex),ring(r,16).map(func(q):return q+p),.014,true)
func s_bamboo_gong()->void:
	for k in [-1.,1.]:
		cord(c("#C9505F","Satin"),smooth([v3(k*.56,0),v3(k*.52,1.5)]),.06)
		box("#C9505F",v3(k*.56,.04),Vector3(.18,.08,.50),"Satin")
	cord(c("#C9505F","Satin"),smooth([v3(-.74,1.58),v3(-.4,1.48),v3(.4,1.48),v3(.74,1.58)]),.06)
	for k in [-1.,1.]:emb("lantern",v3(k*.72,1.36),.24)
	move(v3(0,1.44))
	for k in [-1.,1.]:rod("#FFE58A",v3(k*.22,1.44),v3(k*.22,1.16),.012,"Satin")
	lathe_gong()
func lathe_gong()->void:
	put(X(v3(0,.82),Vector3(90,0,0)),func():lathe("#EDC062",[0,-.04,.38,-.04,.43,.0,.42,.05,.36,.03,.16,.03,.12,.08,0,.09],"Gold"))
	cord(c("#C9973F","Gold"),rim(.27).map(func(q):return q+v3(0,.82,.04)),.014,true)
	emb("crescent",v3(-.22,.98,.07),.16)
	grin(v3(.0,.76,.07),.32)
func s_bamboo_panda()->void:
	move(V)
	for k in [-1.,1.]:cord(c("#C9A06A","Shiny"),smooth([v3(k*.28,.24,-.60),v3(k*.28,.05,-.3),v3(k*.28,.03,0),v3(k*.28,.05,.3),v3(k*.28,.26,.62)]),.05)
	blob("#FFFDF6",v3(0,.48,-.04),Vector3(.68,.60,.86),"Fluff")
	for k in [-1.,1.]:
		for z in [-.30,.28]:blob("#4A4548",v3(k*.26,.24,z),Vector3(.24,.36,.26),"Fluff")
		blob("#4A4548",v3(k*.22,1.08,.36),Vector3(.20,.20,.12),"Fluff")
		blob("#4A4548",v3(k*.13,.84,.68),Vector3(.15,.18,.08),"Fluff",Vector3(0,0,k*24))
		blob("#FFFFFF",v3(k*.12,.86,.725),Vector3.ONE*.045,"Glow")
		blob("#FFA9B8",v3(k*.22,.74,.66),Vector3(.12,.08,.05),"Satin")
	blob("#FFFDF6",v3(0,.82,.42),Vector3(.62,.56,.54),"Fluff")
	blob("#4A4548",v3(0,.78,.70),Vector3(.08,.055,.05),"Shiny")
	cord(c("#4A4548"),smooth([v3(-.05,.725,.69),v3(0,.70,.70),v3(.05,.725,.69)]),.010)
	cord(c("#9BCB6A","Shiny"),[v3(-.28,.70,.70),v3(.26,.72,.72)],.025)
	leaf(c("#8FC97A"),X(v3(.28,.74,.72),Vector3(0,0,-50)),.20)
	pillow("#8FCB8A",v3(0,.78,-.12),Vector3(.44,.10,.42),"round")
	emb("daisy",v3(-.20,1.12,.46),.16)
	seat(v3(0,.82,-.12))
func s_bamboo_mat()->void:
	box("#DCCB8E",v3(0,.03),Vector3(1.24,.06,1.08))
	for k in [-1.,1.]:box("#7E9B6A",v3(k*.58,.035),Vector3(.10,.065,1.09),"Satin")
	for i in 9:rod("#C9B678",v3(-.50+.125*i,.064,-.52),v3(-.50+.125*i,.064,.52),.006)
	put(X(v3(.30,.06,.24)),func():
		box("#A9744A",v3(0,.10),Vector3(.42,.05,.34),"Shiny")
		for k in [-1.,1.]:box("#A9744A",v3(k*.16,.04),Vector3(.05,.08,.28),"Shiny")
		emb("matcha",v3(-.08,.20,.03),.20)
		emb("dango",v3(.11,.20,.0),.20))
	pillow("#E0866A",v3(-.20,.12,-.10),Vector3(.60,.16,.56),"flower")
	put(X(v3(.42,.06,-.34)),func():
		lathe("#8FB0A8",[0,0,.09,0,.12,.10,.05,.20,.07,.24,0,.22],"Porcelain")
		for i in 3:blossom(c("#FFC2D6"),c("#F0718F"),X(v3(-.05+.06*i,.34+.08*i,.02)),.12)
		cord(c("#8A5A4A"),smooth([v3(0,.2),v3(-.03,.36),v3(.08,.54)]),.012))
	seat(v3(-.20,.20,-.08))
func s_spring_bath()->void:
	for i in 17:
		var a:=TAU*i/17.
		blob(["#B9ADB0","#C9BEBE","#A89CA4"][i%3],Vector3(sin(a)*.98,.16,cos(a)*.80),Vector3(.44,.38+.05*(i%2),.38),"Satin",Vector3(0,rad_to_deg(a),0))
	pad(c("#FFD0C0","Shiny"),"round",up(v3(0,.18)),Vector2(1.84,1.46),.03,50)
	for i in 6:blob("#FFFFFF",v3(sin(i*2.4)*.55,.215,cos(i*2.4)*.45),Vector3(.24,.008,.05),"Glow")
	for i in 3:emb("peach",v3([-.58,.52,.40][i],.28,[.10,.30,-.34][i]),.24)
	emb("duck",v3(-.40,.32,.42),.26,Vector3(0,30,0))
	for i in 5:blossom(c("#FFC2D6"),c("#F0718F"),up(v3(sin(i*2.)*.6,.215,cos(i*2.)*.5)),.14)
	for i in 3:cord(c("#FFFFFF","Glass"),smooth([v3(-.5+.5*i,.4,-.4),v3(-.4+.5*i,.75,-.4),v3(-.55+.5*i,1.1,-.4)]),[.05,.07,.02])
	seat(v3(0,.10,-.12))
func s_spring_bucket()->void:
	pad(c("#C9BEBE","Satin"),"cloud",up(v3(0,.0,.15)),Vector2(.95,.85),.04,40)
	for k in [-1.,1.]:cord(c("#A9775A"),smooth([v3(k*.38,0,-.24),v3(k*.36,1.60,-.24)]),.045)
	rod("#A9775A",v3(-.46,1.56,-.24),v3(.46,1.56,-.24),.045)
	emb("bird",v3(.32,1.74,-.24),.24)
	cord(c("#F0566F","Satin"),smooth([v3(.30,1.40,-.12),v3(.34,.95,.0),v3(.30,.62,.04)]),.018)
	emb("bell",v3(.30,.52,.05),.18)
	move(v3(0,1.30,-.24))
	rod("#EDC062",v3(-.36,1.30,-.24),v3(.36,1.30,-.24),.02,"Gold")
	spun("#D9AE7A",v3(0,1.04,-.24),[0,0,.20,0,.26,.40,.23,.40,.19,.05,0,.05],"Soft")
	for y in [1.12,1.32]:cord(c("#EDC062","Gold"),ring(.225+.10*(y-1.12),30).map(func(q):return q+v3(0,y,-.24)),.016,true)
	pad(c("#8FD6E8","Shiny"),"round",up(v3(0,1.40,-.24)),Vector2(.46,.46),.03,30)
	grin(v3(0,1.22,.0),.24)
func s_spring_milk()->void:
	box("#F7C6D3",v3(0,.38),Vector3(.98,.76,.58),"Satin")
	awning(v3(0,1.50,-.34),1.12,.72,"#F28BA6","#FFFDF6",7)
	for k in [-1.,1.]:rod("#FFF9F2",v3(k*.46,.7,-.2),v3(k*.46,1.58,-.2),.03)
	box("#FFF9F2",v3(0,.79),Vector3(1.06,.06,.64),"Satin")
	for i in 3:put(X(v3(-.32+.32*i,.82,-.08)),func():
		lathe(["#FFC2D0","#FFF6E8","#C99A74"][i],[0,0,.09,0,.10,.03,.10,.22,.05,.30,.05,.36,.07,.38,0,.39],"Shiny")
		emb(["strawberry","daisy","bear"][i],v3(0,.13,.105),.12))
	grin(v3(0,.50,.30),.40)
	for k in [-1.,1.]:emb("milk",v3(k*.34,.26,.31),.20)
	move(v3(0,.82,.18))
	spun("#FFFDF6",v3(0,.82,.18),[0,0,.10,0,.11,.03,.11,.24,.055,.33,.055,.40,.08,.42,0,.43])
	spun("#F0566F",v3(0,1.24,.18),[0,0,.075,0,.075,.04,0,.05])
	emb("heart",v3(0,.95,.295),.14)
func s_spring_paw()->void:
	move(V)
	lathe("#F7C6B8",[0,.0,.44,.0,.54,.10,.54,.26,.44,.36,0,.38],"Fluff")
	pad(c("#FF9FA8","Satin"),"heart",up(v3(0,.37,.10),180),Vector2(.50,.44),.10,44)
	for i in 4:blob("#FF9FA8",Vector3(sin(-1.05+.7*i)*.36,.38,-.10-cos(-1.05+.7*i)*.24),Vector3(.18,.12,.20),"Satin")
	grin(v3(0,.18,.535),.34)
	for k in [-1.,1.]:emb("blossom",v3(k*.34,.20,.44),.14,Vector3(0,k*38,0))
	seat(v3(0,.44))
	rest()
	pad(c("#FFF1E4","Fluff"),"cloud",up(v3(0,.005)),Vector2(1.3,1.2),.03,40)
func s_festival_drum()->void:
	for k in [-1.,1.]:
		cord(c("#8A5A4A"),smooth([v3(k*.40,0,.30),v3(k*.32,.42,.0),v3(k*.40,0,-.30)]),.06)
	move(v3(0,.80))
	put(X(v3(0,.82),Vector3(90,0,0)),func():
		lathe("#C9464F",[0,-.36,.38,-.36,.46,-.16,.46,.16,.38,.36,0,.36],"Shiny")
		for k in [-1.,1.]:lathe("#FFF1DC",[0,k*.37,.36,k*.37,.39,k*.34],"Satin")
		for y in [-.32,.32]:cord(c("#EDC062","Gold"),ring(.40,36).map(func(q):return q+v3(0,y)),.026,true)
		for i in 14:
			for y in [-.26,.26]:blob("#EDC062",Vector3(sin(i*TAU/14.)*.44,y,cos(i*TAU/14.)*.44),Vector3.ONE*.05,"Gold"))
	emb("crescent",v3(-.14,.96,.41),.16)
	grin(v3(0,.80,.385),.40)
	rest()
	for k in [-1.,1.]:put(X(v3(k*.52,.55,.42),Vector3(20,0,k*30)),func():
		rod("#E9C795",v3(0,-.2),v3(0,.28),.028)
		blob("#FFFFFF",v3(0,.30),Vector3.ONE*.10,"Fluff"))
	emb("lantern",v3(.0,1.42,-.05),.30)
func s_festival_fish()->void:
	lathe("#E0866A",[0,0,.62,0,.66,.05,.66,.24,.58,.26,.56,.10,0,.10],"Satin")
	for i in 12:emb("heart" if i%2 else "star",Vector3(sin(i*TAU/12.)*.67,.13,cos(i*TAU/12.)*.67),.11,Vector3(0,i*30,0))
	pad(c("#8FD6E8","Shiny"),"round",up(v3(0,.17)),Vector2(1.12,1.12),.03,44)
	move(v3(0,.18))
	for i in 5:emb("goldfish",v3(sin(i*1.26)*.32,.24,cos(i*1.26)*.30),.24,Vector3(-50,i*72,0))
	for i in 4:blob("#FFFFFF",v3(sin(i*1.7)*.40,.205,cos(i*1.7)*.40),Vector3(.18,.006,.04),"Glow")
	rest()
	for i in 2:put(X(v3([-.42,.50][i],.42,[.40,.24][i]),Vector3(-50,i*70,20)),func():
		cord(c(["#F0566F","#8E7BE0"][i],"Shiny"),rim(.11),.018,true)
		pad(c("#FFFFFF","Glass"),"round",X(V),Vector2(.20,.20),.006,24)
		rod(["#F0566F","#8E7BE0"][i],v3(0,-.12),v3(0,-.34),.018,"Shiny"))
func s_festival_candy()->void:
	box("#F7B8D8",v3(0,.34),Vector3(1.06,.68,.62),"Satin")
	grin(v3(0,.36,.32),.42)
	for k in [-1.,1.]:
		rod("#FFFDF6",v3(k*.48,.66,-.24),v3(k*.48,1.66,-.24),.03)
		emb("candy",v3(k*.36,.18,.33),.18)
	awning(v3(0,1.62,-.38),1.22,.76,"#8E7BE0","#FFE58A",7)
	spun("#C9D3DE",v3(0,.68),[0,0,.36,0,.40,.12,.37,.12,.32,.04,0,.04])
	move(v3(0,.72))
	rod("#FFFDF6",v3(0,.72),v3(0,.96),.022)
	for i in 16:
		var y:=1.-1.8*(i+.5)/16.
		blob(["#FFC2E0","#C9E4FF","#F7D0F0"][i%3],v3(0,1.18)+Vector3(sin(i*2.4)*sqrt(1.-y*y)*.17,y*.20,cos(i*2.4)*sqrt(1.-y*y)*.17),Vector3.ONE*.23,"Fluff")
	grin(v3(0,1.16,.295),.22)
	for i in 5:emb("star",Vector3(sin(i*TAU/5.)*.30,.80,cos(i*TAU/5.)*.30),.10)
func s_festival_wish()->void:
	pad(c("#5B4A85","Velvet"),"star",up(v3(0,.01)),Vector2(.90,.90),.05,60)
	for i in 5:spun("#FFE7A8",Vector3(sin(i*TAU/5.)*.34,.05,cos(i*TAU/5.)*.34),[0,0,.05,0,.055,.08,0,.10],"Glow")
	move(v3(0,.1))
	spun("#FFC27A",v3(0,.24),[.20,0,.22,.02,.34,.44,.30,.72,.12,.86,0,.87],"Glow")
	cord(c("#C98F62"),ring(.21,30).map(func(q):return q+v3(0,.25)),.018,true)
	for i in 2:rod("#C98F62",Basis(Vector3.UP,PI*.5*i)*v3(-.2,.25),Basis(Vector3.UP,PI*.5*i)*v3(.2,.25),.010)
	pad(c("#FFF3B0","Glow"),"drop",X(v3(0,.32)),Vector2(.12,.20),.05,24,true)
	grin(v3(0,.66,.335),.32)
	for i in 6:emb(["heart","star","crescent"][i%3],Vector3(sin(.8+i*.95)*.335,.86-.10*(i%2),cos(.8+i*.95)*.335),.13,Vector3(0,rad_to_deg(.8+i*.95),0))
func s_park_wheel()->void:
	for z in [-.26,.26]:
		for k in [-1.,1.]:cord(c("#FFFDF6","Satin"),[v3(k*.62,0,z*1.5),v3(0,1.62,z)],.055)
	box("#8FC0F5",v3(0,.06),Vector3(1.8,.12,.95),"Satin")
	move(v3(0,1.62))
	for z in [-.18,.18]:
		cord(c("#F28BA6","Shiny"),rim(1.12).map(func(q):return q+v3(0,1.62,z)),.040,true)
		cord(c("#FFD35C","Shiny"),rim(.62).map(func(q):return q+v3(0,1.62,z)),.028,true)
	for i in 6:
		var a:=TAU*i/6.
		for z in [-.18,.18]:rod("#FFFDF6",v3(0,1.62,z),v3(sin(a)*1.12,1.62-cos(a)*1.12,z),.028,"Satin")
		rod("#EDC062",v3(sin(a)*1.12,1.62-cos(a)*1.12,-.18),v3(sin(a)*1.12,1.62-cos(a)*1.12,.18),.025,"Gold")
		for j in 3:blob(["#FFD35C","#9BDDAE","#8FD6E8"][j],v3(sin(a+.26*(j+1))*1.12,1.62-cos(a+.26*(j+1))*1.12,.22),Vector3.ONE*.07,"Glow")
	emb("star",v3(0,1.62,.28),.52)
	for i in 6:
		var a:=TAU*i/6.
		var p:=v3(sin(a)*1.12,1.62-cos(a)*1.12)
		part("C%d"%i,p)
		var tint:String=["#F0566F","#FFD35C","#9BDDAE","#8FC0F5","#C9A2E8","#FF9D7A"][i]
		put(X(p-v3(0,.40)),func():
			lathe(tint,[0,0,.18,.0,.26,.10,.27,.20,.24,.20,.20,.10,0,.08],"Shiny")
			for k in [-1.,1.]:rod("#FFFDF6",v3(k*.24,.18),v3(k*.10,.40),.014)
			emb(["bear","bunny","frog","whale","cat","bird"][i],v3(0,.10,.26),.13))
		if i==0:seat(p-v3(0,.28))
func s_park_carousel()->void:
	lathe("#F28BA6",[0,0,.92,0,.94,.05,.90,.12,0,.12],"Shiny")
	for i in 16:blob("#FFE7A8",Vector3(sin(i*TAU/16.)*.93,.07,cos(i*TAU/16.)*.93),Vector3.ONE*.07,"Glow")
	move(v3(0,.12))
	tube("#FFFDF6",v3(0,.12),.12,1.70,"Satin")
	for i in 4:emb("heart",Vector3(sin(i*TAU/4.)*.14,1.0,cos(i*TAU/4.)*.14),.18,Vector3(0,i*90,0))
	put(X(v3(0,1.78)),func():
		for i in 12:
			var a:=TAU*i/12.
			var b:=TAU*(i+1)/12.
			sheet(c(["#8E7BE0","#FFFDF6"][i%2],"Satin"),[[v3(0,.50),v3(0,.50)],[Vector3(sin(a)*.5,.22,cos(a)*.5),Vector3(sin(b)*.5,.22,cos(b)*.5)],[Vector3(sin(a)*.94,.0,cos(a)*.94),Vector3(sin(b)*.94,.0,cos(b)*.94)],[Vector3(sin(a)*.94,-.13,cos(a)*.94),Vector3(sin(b)*.94,-.13,cos(b)*.94)]],false)
			blob("#EDC062",Vector3(sin(a)*.94,-.14,cos(a)*.94),Vector3.ONE*.08,"Gold")
		emb("star",v3(0,.62),.34))
	for i in 3:put(X(Vector3(sin(i*TAU/3.)*.56,.16,cos(i*TAU/3.)*.56),Vector3(0,rad_to_deg(i*TAU/3.)+90.,0),.62),func():
		rod("#EDC062",v3(0,.2,-.36),v3(0,2.58,-.36),.03,"Gold")
		lathe_swan(["#FFFDF8","#FFD9E6","#DDEFFD"][i])
		pillow("#F0718F",v3(0,.42,-.02),Vector3(.56,.12,.56),"heart"))
	seat(v3(0,.46,.56),90)
func s_park_hammer()->void:
	box("#8E7BE0",v3(0,.10,.06),Vector3(.62,.20,.56),"Satin")
	pad(c("#F0566F","Shiny"),"round",up(v3(0,.21,.14)),Vector2(.32,.32),.08,30)
	box("#FFF1DC",v3(0,1.10,-.14),Vector3(.34,1.90,.10),"Satin")
	for i in 6:box(["#9BDDAE","#FFD35C","#FF9D4D","#F0718F","#F0566F","#C9A2E8"][i],v3(0,.42+.24*i,-.08),Vector3(.26,.20,.05),"Shiny")
	spun("#EDC062",v3(0,2.02,-.12),[0,.04,.20,.0,.17,.10,.12,.24,.05,.30,0,.31],"Gold")
	grin(v3(0,2.14,.04),.16)
	for i in 8:blob("#FFE7A8",v3(.18*(1 if i%2 else -1),.40+.42*(i/2),-.07),Vector3.ONE*.06,"Glow")
	put(X(v3(.40,.28,.28),Vector3(0,30,-24)),func():
		rod("#C99A6B",v3(0,-.2),v3(0,.44),.028)
		put(X(v3(0,.50),Vector3(0,0,90)),func():lathe("#F28BA6",[0,-.17,.11,-.17,.13,-.12,.13,.12,.11,.17,0,.17],"Shiny")))
	move(v3(0,.34))
	emb("star",v3(0,.36,-.02),.28)
func s_park_balloons()->void:
	pad(c("#FFF6C8","Fluff"),"cloud",up(v3(0,.005)),Vector2(.90,.80),.03,40)
	move(V)
	lathe("#D9A25F",[0,.02,.28,.02,.34,.28,.30,.28,.26,.08,0,.08],"Soft",14,.04)
	hoop_("#F0566F",.335,.27,.03)
	pillow("#FFF6EA",v3(0,.16),Vector3(.46,.10,.46),"round")
	grin(v3(0,.16,.325),.22)
	for i in 9:
		var p:=v3(0,2.12)+Vector3(sin(i*2.4)*.40*sqrt(i/9.),.26-.52*(i/9.),cos(i*2.4)*.40*sqrt(i/9.))
		cord(c("#FFFFFF"),[Vector3(sin(i*TAU/9.)*.31,.28,cos(i*TAU/9.)*.31),p-v3(0,.2)],.006)
		blob(["#F0566F","#FFD35C","#8FC0F5","#9BDDAE","#C9A2E8","#FF9FBE"][i%6],p,Vector3(.36,.44,.36),"Shiny")
		blob("#FFFFFF",p+v3(-.08,.10,.13),Vector3(.06,.10,.03),"Glow",Vector3(-20,-24,20))
		if i in [4,6]:grin(p+v3(0,0,.175),.20)
	seat(v3(0,.22))
func s_aquarium_jelly()->void:
	lathe("#5B7FB8",[0,0,.42,0,.44,.05,.40,.24,0,.24],"Satin")
	emb("shell",v3(0,.13,.42),.24)
	spun("#CFEFFC",v3(0,.24),[.36,0,.38,.4,.38,1.0,.30,1.22,0,1.28],"Glass")
	spun("#5B7FB8",v3(0,1.46),[0,.0,.24,0,.20,.10,0,.14],"Satin")
	for i in 6:blob("#FFFFFF",v3(sin(i*2.4)*.22,.4+.16*i,cos(i*2.4)*.20),Vector3.ONE*(.05+.02*(i%3)),"Glow")
	for i in 5:blob(["#F7B8E0","#8FE0D8"][i%2],v3(sin(i*1.3)*.2,.29,cos(i*1.3)*.2),Vector3(.18,.10,.18),"Shiny")
	move(v3(0,.80))
	spun("#F7B8E0",v3(0,.90),[0,.02,.22,-.02,.24,.04,.18,.20,0,.27],"Glow")
	grin(v3(0,.97,.225),.24)
	for i in 7:
		var a:=TAU*i/7.
		cord(c("#FFD9F0","Glow"),smooth([Vector3(sin(a)*.16,.90,cos(a)*.16),Vector3(sin(a)*.20,.74,cos(a)*.18),Vector3(sin(a+.4)*.13,.58,cos(a+.4)*.13),Vector3(sin(a)*.17,.44,cos(a)*.15)]),[.022,.018,.014,.006])
func s_aquarium_bubbler()->void:
	box("#8E7BE0",v3(0,.34),Vector3(.82,.68,.60),"Satin")
	grin(v3(0,.36,.31),.40)
	for k in [-1.,1.]:emb("starfish",v3(k*.28,.16,.32),.14)
	spun("#FFD35C",v3(-.08,.68),[0,0,.10,0,.10,.16,.28,.40,.24,.42,.06,.18,0,.18])
	for i in 6:
		blob("#DDF6FF",v3(-.08+.16*sin(i*2.1),1.16+.15*i,.12*cos(i*2.1)),Vector3.ONE*(.16+.05*(i%3)),"Glass")
		blob("#FFFFFF",v3(-.11+.16*sin(i*2.1),1.20+.15*i,.06+.12*cos(i*2.1)),Vector3.ONE*.03,"Glow")
	move(v3(.30,.62,.34))
	cord(c("#EDC062","Gold"),rim(.17).map(func(q):return q+v3(.30,.62,.36)),.030,true)
	for i in 4:rod("#EDC062",v3(.30,.62,.36),v3(.30+sin(i*PI*.5)*.17,.62+cos(i*PI*.5)*.17,.36),.018,"Gold")
	blob("#F0566F",v3(.30,.79,.42),Vector3(.09,.09,.14),"Shiny")
	emb("heart",v3(.30,.62,.40),.11)
func s_aquarium_seal()->void:
	lathe("#F0566F",[0,0,.50,0,.52,.04,.44,.24,0,.24],"Shiny")
	for i in 10:emb("star",Vector3(sin(i*TAU/10.)*.49,.13,cos(i*TAU/10.)*.49),.13,Vector3(-14,i*36,0))
	cord(c("#9AAED0","Satin"),smooth([v3(0,.34,-.42),v3(0,.40,-.12),v3(0,.62,.10),v3(0,.98,.12)]),[.10,.26,.24,.20],false,24)
	blob("#9AAED0",v3(0,1.04,.14),Vector3(.44,.40,.44),"Satin")
	blob("#EAF1FB",v3(0,.62,.20),Vector3(.34,.50,.26),"Satin")
	for k in [-1.,1.]:
		blob("#4A4A5F",v3(k*.11,1.08,.33),Vector3(.08,.11,.05),"Shiny")
		blob("#FFFFFF",v3(k*.11+.02,1.11,.355),Vector3.ONE*.03,"Glow")
		blob("#FFA9B8",v3(k*.17,.98,.30),Vector3(.08,.05,.04),"Satin")
		blob("#F4F8FF",v3(k*.05,.97,.345),Vector3(.13,.10,.08),"Satin")
		petal(c("#8A9EC4","Satin"),X(v3(k*.20,.46,.14),Vector3(40,k*20,-k*106)),.22,.44,.2)
		petal(c("#8A9EC4","Satin"),X(v3(k*.05,.34,-.44),Vector3(-76,0,-k*40)),.20,.32,.2)
		for i in 2:cord(c("#6A7A9A"),[v3(k*.08,.97-.02*i,.38),v3(k*.24,.98-.05*i,.40)],.004)
	blob("#4A4A5F",v3(0,1.02,.375),Vector3(.07,.05,.05),"Shiny")
	cord(c("#FFD35C","Satin"),ring(.21,24).map(func(q):return q+v3(0,.86,.11)),.035,true)
	move(v3(0,1.24,.16))
	blob("#FFFDF6",v3(0,1.42,.16),Vector3.ONE*.36,"Shiny")
	for i in 3:cord(c(["#F0566F","#8FC0F5","#FFD35C"][i],"Shiny"),rim(.182).map(func(q):return Basis(Vector3.UP,i*PI/3.)*q+v3(0,1.42,.16)),.028,true)
func s_aquarium_sub()->void:
	pond(V,Vector2(1.6,1.3),"#8FC8F0","cloud")
	move(v3(0,.1))
	sheet(c("#FFD35C","Shiny"),range(9).map(func(i):
		var t=i/8.
		return range(25).map(func(j):
			var a=TAU*j/24.
			return Vector3(sin(a)*.46*sin(PI*.5*t),.06+.44*(1.-cos(PI*.5*t)),cos(a)*.64*sin(PI*.5*t)))))
	cord(c("#F0566F","Shiny"),outline("round",44).map(func(q):return Vector3(q.x*.94,.50,q.y*1.30)),.045,true)
	for k in [-1.,1.]:
		put(X(v3(k*.415,.34,.08),Vector3(-10,k*82,0)),func():
			pad(c("#CFEFFC","Glow"),"round",X(V),Vector2(.24,.24),.03,28)
			cord(c("#EDC062","Gold"),rim(.13),.022,true))
		petal(c("#F0566F","Shiny"),X(v3(k*.38,.30,-.38),Vector3(-40,0,-k*78)),.22,.34,.2)
	grin(v3(0,.36,.60),.34)
	blob("#FFE7A8",v3(0,.56,.66),Vector3.ONE*.13,"Glow")
	cord(c("#EDC062","Gold"),smooth([v3(.26,.5,-.42),v3(.26,1.18,-.42),v3(.26,1.32,-.36),v3(.26,1.32,-.22)]),.04)
	for i in 4:petal(c("#EDC062","Gold"),X(v3(0,.34,-.70),Vector3(0,30,90*i)),.12,.20,.2)
	pillow("#8FC0F5",v3(0,.34,-.08),Vector3(.60,.14,.62),"round")
	seat(v3(0,.42,-.08))
func s_lighthouse_scope()->void:
	for i in 3:rod("#A9744A",Vector3(sin(i*TAU/3.)*.34,0,cos(i*TAU/3.)*.34),v3(0,.92),.032)
	blob("#EDC062",v3(0,.92),Vector3.ONE*.16,"Gold")
	move(v3(0,.96))
	put(X(v3(0,1.04),Vector3(52,0,0)),func():
		cord(c("#5C6FA8","Shiny"),[v3(0,-.44),v3(0,.10)],.10,false,24)
		cord(c("#7F8FD8","Shiny"),[v3(0,.06),v3(0,.60)],.135,false,24)
		for y in [-.44,.06,.58]:cord(c("#EDC062","Gold"),ring(.115 if y<.0 else .145,28).map(func(q):return q+v3(0,y)),.022,true)
		pad(c("#CFE6FF","Glow"),"round",up(v3(0,.605)),Vector2(.24,.24),.03,28)
		for i in 6:emb("star",v3(.0,.14+.075*i,.0)+Vector3(sin(i*2.1)*.14,0,cos(i*2.1)*.14),.09,Vector3(-90,i*120,0)))
	bow(c("#F28BA6","Satin"),X(v3(0,1.18,.0)),.24)
func s_lighthouse_horn()->void:
	lathe("#A9744A",[0,0,.32,0,.34,.05,.10,.12,.08,.52,0,.52],"Shiny")
	move(v3(0,.55))
	var line:=range(33).map(func(i):
		var t=i/32.
		var a=t*TAU*1.6
		var r=.06+.22*t
		return v3(-.16-cos(a)*r*.9,.80+sin(a)*r,.02*sin(a*2.)))
	cord(c("#F7C6B8","Pearl"),line,range(33).map(func(i):return .04+.10*i/32.),false,18)
	put(X(v3(.20,.86),Vector3(0,0,-62)),func():lathe("#FFD9CC",[0,0,.12,-.05,.16,.14,.32,.36,.30,.38,.13,.16,0,.12],"Pearl",9,.06))
	for i in 6:cord(c("#FFF3EA","Pearl"),ring(.062+.014*i,14).map(func(q):return Basis(Vector3.RIGHT,PI*.5)*q+line[6+i*4]),.012,true)
	grin(v3(-.16,.74,.14),.24)
	emb("starfish",v3(-.36,1.04,.12),.18)
	emb("note",v3(.62,1.30),.24)
func s_lighthouse_helm()->void:
	lathe("#7F8FD8",[0,0,.28,0,.30,.05,.12,.14,.10,.62,.18,.70,0,.72],"Satin")
	rod("#EDC062",v3(0,.92,-.12),v3(0,.92,.10),.045,"Gold")
	box("#7F8FD8",v3(0,.80,-.06),Vector3(.18,.40,.14),"Satin")
	move(v3(0,.92,.10))
	cord(c("#B9803F","Shiny"),rim(.34).map(func(q):return q+v3(0,.92,.12)),.050,true)
	cord(c("#EDC062","Gold"),rim(.34).map(func(q):return q+v3(0,.92,.17)),.014,true)
	for i in 8:
		var a:=TAU*i/8.
		rod("#C99455",v3(sin(a)*.08,.92+cos(a)*.08,.12),v3(sin(a)*.44,.92+cos(a)*.44,.12),.024,"Shiny")
		blob("#EDC062" if i else "#F0566F",v3(sin(a)*.48,.92+cos(a)*.48,.12),Vector3.ONE*.09,"Shiny")
	blob("#EDC062",v3(0,.92,.13),Vector3(.24,.24,.12),"Gold")
	grin(v3(0,.92,.19),.18)
func s_lighthouse_boat()->void:
	pond(V,Vector2(1.6,2.1),"#7FA8D8","cloud")
	move(v3(0,.08))
	var hull=func(t:float,k:float)->Vector3:
		var z:=-.80+1.60*t
		var wide:=.42*pow(sin(PI*clampf(t*.86+.10,0.,1.)),.6)
		var high:=.48+.18*pow(absf(2.*t-1.),2.5)
		return v3(k*wide,.06+(high-.06)*pow(absf(k),2.2),z)
	sheet(c("#F28BA6","Shiny"),range(15).map(func(i):return range(13).map(func(j):return hull.call(i/14.,-1.+j/6.))),false)
	sheet(c("#FFE3CC","Satin"),range(15).map(func(i):return range(13).map(func(j):return hull.call(i/14.,1.-j/6.)*Vector3(.94,1.,.96)+v3(0,.025))),false)
	for k in [-1.,1.]:
		cord(c("#FFFDF6","Shiny"),range(15).map(func(i):return hull.call(i/14.,k)),.035)
		put(X(v3(k*.40,.52,.06),Vector3(0,0,-k*62)),func():
			rod("#C99A6B",v3(0,-.20),v3(0,.56),.022)
			petal(c("#C99A6B"),X(v3(0,.50)),.16,.32,.1))
		emb("star",v3(k*.40,.34,.20),.16,Vector3(0,k*84,0))
	for z in [-.10,.44]:box("#C99A6B",v3(0,.32,z),Vector3(.74,.06,.22))
	pillow("#8FC0F5",v3(0,.37,-.10),Vector3(.52,.10,.34))
	rod("#C99A6B",v3(0,.5,.78),v3(0,1.10,.82),.022)
	spun("#FFE7A8",v3(0,.98,.84),[0,0,.07,.01,.09,.10,.05,.18,0,.20],"Glow")
	seat(v3(0,.42,-.10))
