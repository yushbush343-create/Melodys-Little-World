extends "res://scripts/shop_tailor.gd"
## The 300 finds of the collection book. A recipe is "family words #main #second";
## each is shaped about one unit wide, facing +Z, then shrunk to pocket size.
const Town := preload("res://play/town_data.gd")
const POCKET := .17
var A := "" # main colour
var B := "" # second colour
var w := [] # the words between

func make(kind:String,id:String)->Node3D:
	if kind!="find":return super(kind,id)
	start({"Strawberry":"#E9394F","Seeds":"#FFE39A","Leaves":"#6FAE62"})
	on("Stand")
	var recipe:Array=Array(Town.find(id)[2].split(" "))
	A=recipe[-2]
	B=recipe[-1]
	w=recipe.slice(1,-2)
	put(X(Vector3(0,.5*POCKET,0),V,POCKET),func():call("f_"+recipe[0]))
	finish()
	for m in piece.find_children("*","MeshInstance3D",true,false):m.layers=1
	return piece

func tone(hex:String,k:float)->String:return "#"+(Color(hex).lightened(k) if k>0 else Color(hex).darkened(-k)).to_html(false)
func mix_(a:String,b:String,k:float)->String:return "#"+Color(a).lerp(Color(b),k).to_html(false)
func word(i:=0)->String:return w[i] if i<w.size() else ""
func has(s:String)->bool:return s in w
func num(i:int)->float:return float(w[i])
func v3(x:float,y:float,z:=0.)->Vector3:return Vector3(x,y,z)
func bar(hex:String,line:Array,thick:Variant,surface:="Soft",closed:=false)->void:cord(c(hex,surface),line,thick,closed)
func emb(id:String,p:Vector3,size:float,spin:=V)->void:charm(id,p,size,spin,.45)
func rim(r:float,n:=40,z:=0.)->Array:return range(n).map(func(i):return v3(sin(TAU*i/n)*r,cos(TAU*i/n)*r,z))
func cut(kind:String,hex:String,size:Vector2,thick:float,surface:="Soft",z:=0.)->void:pad(c(hex,surface),kind,X(v3(0,0,z)),size,thick,40,true)
func edge(kind:String,size:Vector2,z:=0.)->Array:return outline(kind,40).map(func(p):return v3(p.x*size.x,p.y*size.y,z))
func grin(p:Vector3,s:float)->void:smile(p,s)
func lean(deg:Vector3,go:Callable)->void:put(X(V,deg),go)
func glow(p:Vector3,size:float,hex:="")->void:blob(hex if hex else B,p,Vector3.ONE*size,"Glow")

# --- flowers and plants ----------------------------------------------------------
func f_bloom()->void:
	var n:=int(num(0))
	for layer in int(num(1)):
		var k:=1.-.19*layer
		for i in n:
			petal(c(A if layer%2==0 else mix_(A,B,.35),"Soft"),
				X(v3(0,0,.045*layer),Vector3(0,0,360.*(i+.5*layer)/n))*X(v3(0,.05,0),Vector3(12+13*layer,0,0)),.62*num(2)*k*minf(1.,6./n+.25),.46*k,num(3),num(4))
	blob(B,v3(0,0,.07),Vector3(.2,.2,.13),"Fluff")
	for i in 13:blob("#FFF6D6",v3(sin(i*2.4)*.021*sqrt(i)*1.1,cos(i*2.4)*.021*sqrt(i)*1.1,.135-.002*i),Vector3.ONE*.026)

func f_bells()->void:
	bar("#6FAE62",smooth([v3(-.12,-.5),v3(-.10,0),v3(.02,.40),v3(.24,.44)]),[.035,.026,.02])
	leaf(c("#7CC07A"),X(v3(-.12,-.44),Vector3(0,0,38)),.62)
	leaf(c("#8FD08A"),X(v3(-.12,-.44),Vector3(0,20,-34)),.44)
	var spec:Array={"snowdrop":[1,.34,3,.55],"bluebell":[4,.20,6,.32],"snap":[5,.17,2,.5],"trumpet":[2,.32,5,.26],"snowbell":[3,.22,4,.4]}[word()]
	for i in int(spec[0]):
		var p:=v3(.24-.10*i,.40-.19*i,.07*(i%2)) if spec[0]>1 else v3(.24,.40)
		var s:float=spec[1]*(1.+.12*i)
		bar("#6FAE62",[v3(p.x-.08,p.y+.05),p],.014)
		put(X(p,Vector3(10,0,[14.,-14.][i%2] if spec[0]>1 else 0.)),func():
			turn(c(A),[Vector2(0,0),Vector2(.42,-.10),Vector2(.46,-.55),Vector2(.44+.5*spec[3],-1.05)].map(func(q):return q*s),30,int(spec[2]),.16)
			for j in int(spec[2]):petal(c(A),X(V,Vector3(0,360.*j/spec[2],0))*X(v3(0,-.1*s,.36*s),Vector3(166,0,0)),s*.75,s*(1.3 if word()=="snowdrop" else .95),.25,.5)
			blob(B,v3(0,-1.*s,0),Vector3.ONE*s*.30,"Soft")
			blob("#6FAE62",V,Vector3.ONE*s*.34))

func f_bud()->void:
	bar("#6FAE62",smooth([v3(.06,-.5),v3(-.03,-.2),v3(0,.02)]),[.04,.03,.035])
	if word()=="rose":
		rose(c(A,"Velvet"),X(v3(0,.18,0),Vector3(-62,0,0)),.62)
		for i in 5:leaf(c(B),X(v3(0,.04,0),Vector3(0,72*i,0))*X(v3(0,0,.05),Vector3(48,0,0)),.24)
	else:
		for r in 3:
			for i in 6:petal(c([A,"#FFDCE9","#FFF0F5"][r]),X(v3(0,.0,0),Vector3(0,60*i+30*r,0))*X(v3(0,0,.10-.03*r),Vector3(30-12*r,0,0)),.26,.42+.05*r,-.25,.7)
		pad(c(B),"round",up(v3(0,-.03,0)),Vector2(.7,.7),.03)
	leaf(c("#7CC07A"),X(v3(-.02,-.22),Vector3(0,0,62)),.34)

func f_leaf()->void:
	match word():
		"clover4":
			for i in 4:
				pad(c(A),"heart",X(V,Vector3(0,0,90*i+45))*X(v3(0,.23,0)),Vector2(.42,.42),.05,40,true)
				bar(B,[v3(0,0,.04),v3(sin(PI*.5*i+PI*.25)*.30,cos(PI*.5*i+PI*.25)*.30,.055)],.012)
			bar(A,smooth([V,v3(.05,-.25,-.02),v3(.2,-.5,0)]),[.03,.024,.028])
		"fern","kelp":
			bar(B if word()=="fern" else A,smooth([v3(-.05,-.5),v3(.02,0),v3(.10,.5)]),[.03,.022,.01])
			for i in 9:
				for k in [-1.,1.]:leaf(c(A if i%2 else tone(A,.18)),X(v3(-.04+.014*i,-.36+.088*i),Vector3(0,0,-k*(66 if word()=="fern" else 42+14*sin(i)))),.34-.024*i+(.08*sin(i*2.) if word()=="kelp" else 0.))
			if word()=="kelp":
				blob(B,v3(.12,.44,.03),Vector3(.13,.13,.10))
				grin(v3(.12,.45,.08),.12)
		"oak":
			var line:=[]
			for i in 60:
				var a:=TAU*i/60.
				line.append(v3(sin(a)*(.20+.11*absf(cos(a*4.)))*(1.05-.3*cos(a)),cos(a)*.44+.05,.03*sin(a*3.)))
			sheet(c(A),[line,line.map(func(p):return p*.5+v3(0,.02,.05)),line.map(func(_p):return v3(0,.05,.055))])
			bar(B,smooth([v3(.06,-.52),v3(0,-.35,.03),v3(0,.40,.06)]),[.03,.02,.01])
			for i in 4:
				for k in [-1.,1.]:bar(B,[v3(0,-.2+.14*i,.058),v3(k*.18,-.1+.14*i,.045)],.009)
		"lily":
			var ringy:=rim(.46).map(func(p):return v3(p.x,p.y,.04*sin(p.x*9.)))
			ringy.remove_at(20)
			ringy[19]=v3(.03,-.10,.03)
			ringy[20]=v3(-.03,-.10,.03)
			sheet(c(A),[ringy,ringy.map(func(p):return p*.55+v3(0,0,.05)),ringy.map(func(_p):return v3(0,0,.04))])
			for i in 9:bar(B,[v3(0,0,.055),v3(sin(.6+i*.63)*.40,-cos(.6+i*.63)*.40,.04)],.010)
			blob("#DDF6FF",v3(.16,.14,.08),Vector3(.10,.10,.06),"Glass")
			emb("frog",v3(-.14,.08,.13),.24)
		"bamboo":
			bar("#A9C46A",[v3(-.32,-.42),v3(.12,.36)],.022)
			for s in [[.12,.36,-20,.52],[.02,.18,60,.5],[-.06,.04,-74,.5],[-.18,-.18,44,.42]]:petal(c(A if s[2]>0 else B),X(v3(s[0],s[1]),Vector3(0,0,s[2])),.16,s[3],.12,1.)
		"petal":
			petal(c(A,"Satin"),X(v3(0,-.45,0)),.86,.92,.35)
			for i in 5:bar(B,smooth([v3(0,-.42,.02),v3((i-2)*.09,-.05,.10),v3((i-2)*.15,.26,.24)]),[.014,.010,.004])
		"curl":
			var line:=[]
			for i in 46:
				var t:=i/45.
				line.append(v3(cos(t*13.)*(.27*(1.-t)+.03)-.02,sin(t*13.)*(.27*(1.-t)+.03)+.18,0))
			bar(A,[v3(.10,-.5),v3(.16,-.2),v3(.27,.05)]+line,[.04,.045,.02])
			for i in 11:leaf(c(B),X(line[i*2]*1.08,Vector3(0,0,-90+rad_to_deg(i*2/45.*13.))),.13)
		"holly":
			for s in [-52,8,64]:
				put(X(v3(0,-.12),Vector3(0,0,s)),func():
					var line:=[]
					for i in 48:
						var a:=TAU*i/48.
						line.append(v3(sin(a)*(.13+.06*pow(absf(cos(a*4.)),.5)),.26-cos(a)*.27,.02*cos(a*8.)))
					sheet(c(A,"Shiny"),[line,line.map(func(p):return v3(p.x*.4,p.y*.7+.08,.05)),line.map(func(_p):return v3(0,.26,.05))])
					bar("#DDF0F2",[v3(0,0,.05),v3(0,.48,.045)],.010))
			for i in 3:star(c(B,"Glow"),X(v3(sin(i*2.1)*.09,-.12+cos(i*2.1)*.09,.10)),.20)

func f_sprig()->void:
	bar("#7FAE62" if word()!="coral" else A,smooth([v3(.05,-.5),v3(-.03,-.1),v3(.03,.45)]),[.032,.026,.014] if word()!="coral" else [.09,.06,.045])
	match word():
		"wheat","braid":
			for i in 8:
				for k in [-1.,1.]:ball(c(A if i%2 else B if word()=="wheat" else A,"Satin"),v3(k*(.075+.02*sin(i)),-.06+.072*i,.03*k),Vector3(.095,.15,.08),8,Vector3(0,0,-k*28))
			for i in 5:bar(A,[v3((i-2)*.03,.44),v3((i-2)*.12,.62-.02*absf(i-2.))],.008)
			if word()=="braid":bow(c(B,"Satin"),X(v3(0,-.18,.06)),.34)
		"ribbon":
			for i in 5:petal(c(A if i%2 else "#A9DF9A"),X(v3(0,-.46),Vector3(0,20*i,[-34,-14,4,20,40][i])),.13,.9,.10,1.)
			bow(c(B,"Satin"),X(v3(0,-.08,.09)),.42)
		"coral":
			for i in 7:
				var k=[-1.,1.][i%2]
				var y:=-.3+.10*i
				bar(A,smooth([v3(0,y),v3(k*(.18+.02*i),y+.10,.05*k),v3(k*(.24+.02*(i%3)),y+.26,.07*k)]),[.05,.042,.034])
				blob(B,v3(k*(.24+.02*(i%3)),y+.27,.07*k),Vector3.ONE*.085,"Soft")
			blob(B,v3(.03,.46),Vector3.ONE*.10)
			grin(v3(0,-.18,.075),.20)
		"berries":
			for i in 6:
				var p:=v3([-.18,.20,-.06,.14,-.22,.02][i],[.30,.22,.14,.40,.10,.52][i],.05*(i%2))
				bar("#7A5A3A",[v3(0,p.y-.12),p],.012)
				blob(A,p,Vector3.ONE*.17,"Cherry")
				blob("#FFFFFF",p+v3(-.035,.04,.065),Vector3(.03,.03,.015))
			for s in [-58,40]:leaf(c(B),X(v3(0,-.18,0),Vector3(0,0,s)),.42)
		"cattail":
			for s in [[0,.22,1.],[-.17,.05,.8],[.17,-.02,.7]]:
				bar("#8FBF6A",[v3(s[0]*.3,-.5),v3(s[0],s[1])],.016)
				ball(c(A,"Velvet"),v3(s[0],s[1]+.06),Vector3(.13,.40,.13)*s[2],12)
				bar("#C99A6B",[v3(s[0],s[1]+.2*s[2]),v3(s[0],s[1]+.34*s[2])],.010)
			for s in [-26,30]:petal(c(B),X(v3(0,-.5),Vector3(0,0,s)),.10,.8,.12,1.)
		"tea":
			for s in [[0,.38,0,.40],[0,.16,-58,.42],[0,.10,56,.44],[0,-.12,-70,.38],[0,-.18,66,.36]]:
				petal(c(A if s[2]!=0 else B,"Shiny"),X(v3(s[0],s[1]-.05,.02),Vector3(8,0,s[2])),.24,s[3],.2,.8)
			blob("#DDF6FF",v3(-.2,.24,.09),Vector3.ONE*.06,"Glass")

func f_seed()->void:
	match word():
		"crown":
			for i in 7:ball(c([A,B][i%2],"Shiny"),v3((i-3)*.062,-.10,.0),Vector3(.12,.62-.03*absf(i-3.)*2.,.24-.03*absf(i-3.)),8)
			grin(v3(0,-.05,.14),.28)
			put(X(v3(0,.30,0)),func():crown_ring(.15,.20))
		"acorn":
			ball(c(A,"Shiny"),v3(0,-.12),Vector3(.52,.66,.52),14)
			blob(A,v3(0,-.46),Vector3(.08,.12,.08))
			turn(c(B,"Velvet"),[Vector2(.27,.02),Vector2(.33,.04),Vector2(.30,.18),Vector2(.14,.30),Vector2(0,.32)],30)
			for r in 3:
				for i in 12:blob(tone(B,.12),Vector3(sin(TAU*(i+.5*r)/12)*(.32-.07*r),.08+.085*r,cos(TAU*(i+.5*r)/12)*(.32-.07*r)),Vector3(.10,.07,.06))
			bar(B,smooth([v3(0,.30),v3(.02,.40),v3(.10,.46)]),.03)
			grin(v3(0,-.12,.25),.34)
			bow(c("#E9566B","Satin"),X(v3(0,-.30,.24)),.26)
		"cone":
			blob(A,v3(0,0),Vector3(.44,.76,.44))
			for r in 8:
				for i in 9:petal(c(A if (r+i)%2 else B),X(v3(0,-.36+.095*r,0),Vector3(0,40*i+20*r,0))*X(v3(0,0,.05+.17*sin(PI*(r+1)/9.)),Vector3(58,0,0)),.17,.19,-.2)
			grin(v3(0,.02,.30),.26)
		"heart":
			cut("heart",A,Vector2(.72,.74),.24)
			for i in 16:blob("#8A5A3C",v3(sin(i*2.4)*.07*sqrt(i)*.85,cos(i*2.4)*.07*sqrt(i)*.85+.02,.215-.008*i),Vector3(.05,.035,.03),"Soft",Vector3(0,0,i*40))
			leaf(c("#7CC07A"),X(v3(0,.26),Vector3(0,0,-30)),.28)
			blob(B,v3(.24,-.26,.10),Vector3(.16,.14,.12),"Shiny")
		"spark":
			ball(c(A,"Shiny"),v3(0,-.14),Vector3(.42,.52,.42),12)
			for i in 4:ribbon(c(B,"Gold"),smooth(range(6).map(func(j):return Vector3(sin(TAU*i/4.+j*.35)*.215*sin(PI*(j+.6)/6.),-.38+.09*j,cos(TAU*i/4.+j*.35)*.215*sin(PI*(j+.6)/6.)))),.03,Vector3(sin(TAU*i/4.+.9),0,cos(TAU*i/4.+.9)))
			for i in 9:
				var p:=v3(sin(TAU*i/9.)*.26,.32+.12*cos(TAU*i/9.),.06*cos(i*2.))
				bar("#FFF3CF",[v3(0,.10),p],.008,"Glow")
				star(c([B,"#FF9FBE","#8FD6E8"][i%3],"Glow"),X(p),.12)

func crown_ring(r:float,h:float,hex:="#EDC062")->void:
	var low:=ring(r,40)
	sheet(c(hex,"Gold"),[low,low.map(func(p):return p*1.12+v3(0,h*(.45+.55*pow(absf(cos(atan2(p.x,p.z)*2.5)),2.)),0))])
	for i in 5:blob("#F0718F",low[i*8]*1.14+v3(0,h*1.05,0),Vector3.ONE*h*.24,"Pearl")

func f_fruit()->void:
	match word():
		"cherry":
			for k in [-1.,1.]:
				bar("#7A8A4A",smooth([v3(k*.2,-.12),v3(k*.12,.18),v3(.02,.46)]),.016)
				ball(c(A,"Cherry"),v3(k*.21,-.24),Vector3(.38,.36,.38),14)
				blob("#FFFFFF",v3(k*.21-.08,-.15,.15),Vector3(.07,.09,.03))
			leaf(c(B),X(v3(.02,.44),Vector3(0,0,-64)),.40)
			grin(v3(-.21,-.25,.185),.22)
			grin(v3(.21,-.25,.185),.22)
		"strawberry":
			berry(X(v3(0,.34)),.80,c(A,"Shiny"))
			grin(v3(0,-.05,.34),.32)
		"carrot":
			lean(Vector3(0,0,-30),func():
				turn(c(A),[Vector2(0,-.5),Vector2(.06,-.36),Vector2(.14,0),Vector2(.17,.18),Vector2(.10,.27),Vector2(0,.28)],26)
				for i in 4:cord(c("#E57F35"),ring(.075+.028*i,24).slice(0,11).map(func(p):return p+v3(0,-.28+.12*i,.012)),.008)
				for s in [-26,0,26]:leaf(c(B),X(v3(0,.26),Vector3(0,0,s)),.32))
		"iceberry":
			ball(c(A,"Shiny"),V,Vector3.ONE*.46,14)
			for i in 6:leaf(c("#6FAE62"),X(v3(0,.20),Vector3(0,60*i,0))*X(V,Vector3(96,0,0)),.20)
			var cube:=edge("square",Vector2(.80,.80))
			sheet(c(B,"Glass"),[cube.map(func(p):return v3(p.x*.9,p.y*.9,-.40)),cube.map(func(p):return v3(p.x,p.y,-.34)),cube.map(func(p):return v3(p.x,p.y,.34)),cube.map(func(p):return v3(p.x*.9,p.y*.9,.40)),cube.map(func(_p):return v3(0,0,.41))])
			for s in [[-.24,.26,.42,.14],[.26,-.20,.42,.09]]:snowflake(c("#FFFFFF"),X(v3(s[0],s[1],s[2])),s[3]*1.6)
		"pea":
			lean(Vector3(0,0,24),func():
				petal(c(A,"Satin"),X(v3(-.52,0,-.05),Vector3(0,0,-90)),.42,1.04,.02,.8)
				for i in 5:ball(c(B,"Shiny"),v3(-.30+.15*i,0,.05),Vector3.ONE*(.20-.03*absf(i-2.)),10)
				grin(v3(0,.0,.155),.15)
				bar("#7CC07A",smooth([v3(-.5,0),v3(-.58,.08),v3(-.55,.18),v3(-.48,.14)]),.012))
		"radish":
			ball(c(A,"Shiny"),v3(0,-.06),Vector3(.54,.50,.54),14)
			bar("#FFFFFF",smooth([v3(0,-.27),v3(.02,-.40),v3(-.03,-.52)]),[.06,.025,.006])
			for s in [-34,-10,14,38]:petal(c(B),X(v3(0,.16),Vector3(8*sin(s),0,s)),.20,.42,.18,.2)
			grin(v3(0,-.04,.26),.36)
			for k in [-1.,1.]:petal(c("#FFD35C","Glow"),X(v3(k*.20,-.22,0),Vector3(0,0,k*146)),.14,.26,.1,1.)

# --- mushrooms -------------------------------------------------------------------
func f_shroom()->void:
	var tall:=num(1)
	var spots:=[[0,0,1.]] if num(2)<2 else ([[-.13,0,.8],[.20,.06,.55]] if num(2)<3 else [[-.02,-.05,.75],[-.27,.04,.48],[.25,.05,.55]])
	for s in spots:
		put(X(v3(s[0],-.5,s[1]),Vector3(0,40*s[0],-14*s[0]),s[2]),func():
			var h:=tall*.95
			turn(c(B),[Vector2(.13,0),Vector2(.115,.08),Vector2(.085,h*.5),Vector2(.095,h)],22)
			var cap:Array={"dome":[.40,0,.43,.06,.36,.25,.20,.38,0,.42],"bell":[.22,-.06,.27,.0,.24,.20,.15,.38,0,.46],"flat":[.46,.06,.48,.10,.36,.16,.18,.15,0,.12],
				"cone":[.30,-.05,.31,.02,.20,.18,.09,.34,0,.46],"cup":[.10,-.04,.26,.05,.38,.24,.36,.26,.22,.10],"ruffle":[.44,.08,.47,.12,.33,.22,.18,.30,0,.33]}[word()]
			put(X(v3(0,h,0)),func():
				turn(c(A,"Shiny" if has("dots") else ("Glow" if has("glow") else "Soft")),v2(cap),44,7 if word()=="ruffle" else 0,.10 if word()=="ruffle" else 0.)
				if word()!="cup":
					turn(c(B),v2([cap[0]*.98,cap[1],.10,cap[1]+.02,0,cap[1]+.02]),36)
					for i in 18:cord(c(tone(B,-.10)),[Vector3(sin(TAU*i/18.)*.10,cap[1]+.012,cos(TAU*i/18.)*.10),Vector3(sin(TAU*i/18.)*cap[0]*.92,cap[1]-.004,cos(TAU*i/18.)*cap[0]*.92)],.007)
				else:blob("#CFEFFF",v3(0,.10,0),Vector3(.18,.18,.18),"Glass")
				if has("dots"):
					for i in 14:
						var u:float=[.0,.62,.62,.62,.62,.62,1.12,1.12,1.12,1.12,1.12,1.12,1.12,1.12][i]
						var a:float=TAU*(i/5. if i<6 else (i+.5)/8.)
						blob("#FFFFFF",Vector3(sin(a)*sin(u)*.425,.03+cos(u)*.40,cos(a)*sin(u)*.425),Vector3.ONE*(.13-.02*(i%2)))
				if has("rings"):
					for i in 3:cord(c("#E9B98A"),ring(.12+.12*i,36).map(func(p):return p+v3(0,.150-.012*i,0)),.012,true)
				if has("glow"):
					for i in 6:glow(Vector3(sin(i)*.26,.05+.09*i,cos(i)*.20),.04))
			if word()!="ruffle":grin(v3(0,h*.55,.09),.26)
			else:
				grin(v3(0,h*.45,.09),.24)
				frill(c("#FFF9F2"),func(t):return Vector3(sin(t*TAU)*.10,h*.80,cos(t*TAU)*.10),14,.08,.10))
	blob("#8FC97A",v3(0,-.5,0),Vector3(.66,.09,.5),"Fluff")
	for i in 7:leaf(c("#A7DF94"),X(Vector3(sin(i)*.27,-.48,cos(i)*.2),Vector3(0,50*i,14)),.13)

# --- shells and sea ----------------------------------------------------------------
func f_shell()->void:
	match word():
		"fan":
			var rows:=[]
			for r in 9:
				rows.append(PackedVector3Array(range(57).map(func(i):
					var a:=lerpf(-1.15,1.15,i/56.)
					var d:=.08+.80*r/8.*(1.+.03*cos(a*22.))
					return v3(sin(a)*d*.62,cos(a)*d-.42,.16*sin(PI*pow(r/8.,.8))+.030*cos(a*22.)*r/8.))))
			sheet(c(A,"Pearl"),rows,false)
			for r in [4,6]:cord(c(B),Array(rows[r]).map(func(p):return p+v3(0,0,.008)),.010)
			for k in [-1.,1.]:pad(c(A,"Pearl"),"square",X(v3(k*.10,-.40,.02),Vector3(0,0,k*24)),Vector2(.18,.13),.04)
			blob("#FFFDF8",v3(.0,-.30,.10),Vector3.ONE*.10,"Pearl")
		"whorl","cone","conch":
			var turns:float={"whorl":4.2,"cone":7.,"conch":3.2}[word()]
			var rows:=[]
			for i in 90:
				var t:=i/89.
				var a:=t*turns*TAU
				var big:float=(1.-t)
				var r:=(.24 if word()=="cone" else .30)*big+.004
				var mid:=Vector3(sin(a)*r*.52,lerpf(-.28 if word()!="conch" else -.12,.52,pow(t,.8 if word()!="cone" else 1.)),cos(a)*r*.52)
				var out_:=Vector3(sin(a),0,cos(a))
				rows.append(PackedVector3Array(range(12).map(func(j):
					var b=TAU*j/12.
					return mid+(out_*cos(b)+Vector3.UP*sin(b)*(1.1 if word()!="cone" else .55))*(r*.62+.004+(.03*big if word()=="conch" and j in [2,3] and i%9<3 else 0.)))))
			sheet(c(A,"Pearl"),rows)
			for i in 5:blob(B,rows[i*14+6][1],Vector3.ONE*(.07-.008*i),"Pearl")
			if word()!="cone":
				petal(c(B,"Pearl"),X(v3(.05,-.12,.20),Vector3(150,0,-20)),.34 if word()=="whorl" else .5,.44,.35)
			if word()=="cone":
				bow(c(B,"Satin"),X(v3(0,-.22,.20)),.34)
		"cowrie":
			lean(Vector3(0,0,-20),func():
				ball(c(A,"Shiny"),V,Vector3(.62,.86,.46),18)
				ball(c(B,"Shiny"),v3(0,0,.09),Vector3(.34,.72,.34),14)
				bar("#8A5A4A",smooth([v3(-.03,.30,.24),v3(.03,0,.267),v3(-.03,-.30,.24)]),.016)
				for i in 9:
					for k in [-1.,1.]:bar("#FFFFFF",[v3(k*.012,-.24+.06*i,.262),v3(k*.085,-.24+.06*i,.245)],.012)
				for i in 10:blob("#C98F62",Vector3(sin(i*2.4)*.27,cos(i*1.7)*.30,-.02-.05*(i%2)),Vector3.ONE*.07))
		"dollar":
			cut("round",A,Vector2(.92,.92),.07)
			for i in 5:
				put(X(v3(0,0,.05),Vector3(0,0,72*i)),func():
					petal(c(B),X(v3(0,.05,.02)),.17,.27,.02,.4)
					blob("#8A6A4A",v3(.21,.29,-.01),Vector3(.035,.10,.02),"Soft",Vector3(0,0,-36))
					beads(c("#FFFFFF"),[v3(.0,.07,.035),v3(0,.13,.035),v3(0,.19,.035),v3(0,.25,.035)],4,.026))
		"urchin":
			ball(c(A,"Soft"),V,Vector3(.78,.60,.78),20)
			for i in 10:
				for j in 7:
					var a:=TAU*i/10.
					var b:=.38+j*.36
					var k:=Vector3(sin(b)*sin(a)*.39,cos(b)*.30,sin(b)*cos(a)*.39)
					blob(B if i%2 else "#E4D2FF",k,Vector3.ONE*(.040+.018*sin(b)),"Pearl")
			bar("#FFFFFF",ring(.07,16).map(func(p):return p+v3(0,.295,0)),.016,"Pearl",true)
		"clam":
			for k in [0,1]:
				put(X(v3(0,-.16,-.16),Vector3(-90 if k==0 else -18,0,0)),func():
					var rows:=[]
					for r in 7:rows.append(PackedVector3Array(range(49).map(func(i):
						var a:=lerpf(-1.35,1.35,i/48.)
						var d:=.05+.62*r/6.
						return v3(sin(a)*d*.75,cos(a)*d*(1.+.06*cos(a*14.)),(-1. if k==0 else 1.)*-.10*sin(PI*r/6.)+.03*cos(a*14.)*r/6.))))
					sheet(c(A,"Pearl"),rows,false))
			blob("#FFD9E4",v3(0,-.10,.14),Vector3(.52,.12,.40),"Satin")
			ball(c(B,"Pearl"),v3(0,.03,.15),Vector3.ONE*.25,14)
			grin(v3(0,.03,.27),.16)
		"nautilus":
			var rows:=[]
			for i in 80:
				var t:=i/79.
				var a:=t*TAU*2.3
				var r:=.055*exp(a*.13)
				var m:=v3(cos(a)*r*1.9,-sin(a)*r*1.9+.02)
				rows.append(PackedVector3Array(range(14).map(func(j):
					var b=TAU*j/14.
					return m+v3(cos(a)*cos(b),-sin(a)*cos(b),sin(b)*1.1)*r*.95)))
			sheet(c(A,"Pearl"),rows)
			for i in 12:
				var line:=Array(rows[44+i*3]).slice(0,9)
				cord(c(B),line.map(func(p):return p*1.01),[.006,.022,.006])
			for i in 5:bar("#FFB59A",smooth([Vector3(rows[79][0]),Vector3(rows[79][0])+v3(.02*i-.02,-.13,.05*(i-2)),Vector3(rows[79][0])+v3(.07*(i-2),-.20,.05*(i-2))]),[.025,.018,.008])
			for k in [-1.,1.]:blob("#40302C",(rows[78][4 if k>0 else 10] as Vector3)+v3(0,0,k*.02),Vector3.ONE*.06,"Shiny")
		"turtle":
			ball(c(A,"Shiny"),V,Vector3(.86,.94,.40),18)
			pad(c("#5F9A55"),"round",X(v3(0,0,.175)),Vector2(.30,.30),.05)
			for i in 6:
				pad(c(tone(A,.2)),"heart",lie(v3(sin(TAU*i/6.)*.27,cos(TAU*i/6.)*.29,.13),v3(sin(TAU*i/6.)*.5,cos(TAU*i/6.)*.5,1),1.,-60*i),Vector2(.23,.23),.035)
			bar(B,edge("scallop",Vector2(.90,.98)),.035,"Gold",true)
		"egg":
			ball(c(A,"Soft"),v3(0,-.02),Vector3(.62,.80,.62),18)
			if has("dots"):
				for i in 26:
					var y:=1.-2.*(i+.5)/26.
					var r:=sqrt(1-y*y)*.31
					blob(B,Vector3(sin(i*2.4)*r,y*.40-.02,cos(i*2.4)*r),Vector3.ONE*(.035+.02*(i%3)))
				grin(v3(0,.0,.305),.36)
				for i in 9:bar("#E9C069",smooth([Vector3(sin(i*.7)*.34,-.40,cos(i*.7)*.34),Vector3(sin(i*.7+.6)*.40,-.30,cos(i*.7+.6)*.40),Vector3(sin(i*.7+1.2)*.36,-.36,cos(i*.7+1.2)*.36)]),.02)
			else:
				# Hatched: a zigzag crack with a chick peeping out.
				bar(B,range(41).map(func(i):return Vector3(sin(TAU*i/40.)*.315,.08+.035*(1 if i%4<2 else -1),cos(TAU*i/40.)*.315)),.012,"Soft")
				emb("bird",v3(0,.36,.05),.40)
				for i in 8:blob("#7FC9C9",Vector3(sin(i*2.4)*.29,-.10-.02*i,cos(i*2.4)*.27),Vector3.ONE*.045)

func f_jelly()->void:
	turn(c(A,"Glass"),v2([.40,-.02,.42,.06,.34,.28,.18,.42,0,.46]),40,8,.06)
	ball(c(A,"Glow"),v3(0,.16),Vector3(.44,.40,.44),12)
	for i in 8:
		var a:=TAU*i/8.
		cord(c(B if i%2 else "#FFFFFF","Satin"),smooth([0,1,2,3,4].map(func(j):return Vector3(sin(a)*(.28-.02*j)+.05*sin(j*2.+i),.02-.13*j,cos(a)*(.28-.02*j)))),[.026,.02,.006])
	frill(c(B,"Satin"),func(t):return Vector3(sin(t*TAU)*.39,.02,cos(t*TAU)*.39),12,.07,.05)
	grin(v3(0,.14,.36),.36)
	for i in 5:glow(Vector3(sin(i*1.3)*.26,.34,cos(i*1.3)*.22),.05,"#FFFFFF")

func f_scale()->void:
	for r in 4:
		for i in 4-r if has("rainbow") else [3,4,3,2][r]:
			var n:int=4-r if has("rainbow") else [3,4,3,2][r]
			var hex:String=([A,B,"#FFE58A","#C9A2E8"][(i+r)%4] if has("rainbow") else [A,B,A,"#40302C"][r])
			pad(c(hex,"Pearl"),"drop",X(v3((i-(n-1)*.5)*.25,-.27+.20*r,.05*r-.05),Vector3(-14,0,180)),Vector2(.44,.36),.05,30,true)
	if has("stripes"):grin(v3(0,.10,.12),.3)

func f_anchor()->void:
	bar(A,[v3(0,.24),v3(0,-.36)],.052,"Shiny")
	bar(A,smooth([v3(-.38,-.10),v3(-.30,-.34),v3(0,-.46),v3(.30,-.34),v3(.38,-.10)]),[.034,.06,.034],"Shiny")
	for k in [-1.,1.]:petal(c(A,"Shiny"),X(v3(k*.38,-.18),Vector3(0,0,k*-12)),.20,.22,.1,.8)
	bar(A,[v3(-.22,.14),v3(.22,.14)],.036,"Shiny")
	bar(B,rim(.10).map(func(p):return p+v3(0,.36)),.030,"Gold",true)
	bar("#F2E2C4",smooth([v3(-.10,.32,.03),v3(.12,.10,.07),v3(-.12,-.10,.07),v3(.10,-.28,.07),v3(.02,-.42,.08)]),.026)
	grin(v3(0,-.02,.05),.22)

func f_tooth()->void:
	petal(c(A,"Porcelain"),X(v3(0,.28),Vector3(180,0,0)),.62,.78,.18,1.)
	pad(c(A,"Porcelain"),"drop",X(v3(0,-.10),Vector3(0,0,180)),Vector2(.80,.80),.13,36,true)
	pad(c(B),"cloud",X(v3(0,.28)),Vector2(.62,.24),.12,36,true)
	bar("#C99A6B",smooth([v3(-.30,.52),v3(-.08,.40,.05),v3(0,.34,.09),v3(.08,.40,.05),v3(.30,.52)]),.022)
	grin(v3(0,.02,.13),.38)

func f_comb()->void:
	if has("honey"):
		for q in [[0,0],[1,0],[-1,0],[.5,.866],[-.5,.866],[.5,-.866],[-.5,-.866]]:
			var p:=v3(q[0]*.29,q[1]*.29)
			var hexa:=range(6).map(func(i):return p+v3(sin(TAU*i/6.),cos(TAU*i/6.))*.155)
			bar(B,hexa,.034,"Satin",true)
			blob(A,p+v3(0,0,-.01),Vector3(.25,.25,.10),"Glass" if q[0]<.4 else "Shiny")
		cord(c(A,"Shiny"),smooth([v3(.14,-.34,.03),v3(.15,-.44,.04),v3(.13,-.50,.04)]),[.045,.035,.055])
		emb("bee",v3(-.12,.16,.14),.28,Vector3(0,20,-14))
		return
	pad(c(A,"Pearl"),"scallop",X(v3(0,.16)),Vector2(.94,.44),.05,40,true)
	for i in 9:
		if i in [2,6]:continue
		bar(A,[v3(-.36+.09*i,.05),v3(-.36+.09*i,-.38+.02*absf(i-4.))],[.030,.026,.012],"Pearl")
	emb("shell",v3(0,.20,.08),.28)
	for k in [-1.,1.]:emb("starfish",v3(k*.28,.16,.06),.15)
	beads(c(B,"Pearl"),smooth([v3(-.40,.10,.05),v3(0,.04,.06),v3(.40,.10,.05)]),11,.035)

# --- bugs and small creatures --------------------------------------------------------
func legs(n:int,r:float,y:float,hex:String,spread:=.13)->void:
	for i in n:
		for k in [-1.,1.]:
			var z:=(i-(n-1)*.5)*.16
			cord(c(hex,"Shiny"),smooth([Vector3(k*r*.7,y,z),Vector3(k*(r+spread*.7),y+.03,z*1.2),Vector3(k*(r+spread),y-.12,z*1.4)]),[.022,.018,.014])
func feelers(p:Vector3,hex:String,tip:String,long:=.20)->void:
	for k in [-1.,1.]:
		cord(c(hex,"Shiny"),smooth([p+v3(k*.05,0),p+Vector3(k*.10,long*.7,.05),p+Vector3(k*.18,long,.08)]),[.016,.013,.011])
		blob(tip,p+Vector3(k*.18,long,.08),Vector3.ONE*.06,"Shiny")

func f_bug()->void:
	match word():
		"beetle":
			legs(3,.30,-.26,"#40302C")
			ball(c(A,"Candy"),v3(0,-.10,-.04),Vector3(.74,.56,.84),18)
			blob("#4A3A44",v3(0,-.10,.36),Vector3(.46,.40,.34),"Shiny")
			bar("#40302C" if word(1)!="jewel" else B,smooth([v3(0,-.02,.36),v3(0,.18,.10),v3(0,.13,-.24),v3(0,-.06,-.46)]),.012,"Shiny")
			grin(v3(0,-.06,.52),.32)
			feelers(v3(0,.06,.42),"#40302C",B if B!="#40302C" else A)
			match word(1):
				"dots":
					for s in [[.20,.14,.10],[.28,-.02,-.12],[.14,.14,-.22],[.32,-.04,.14]]:
						for k in [-1.,1.]:ball(c(B,"Shiny"),Vector3(k*s[0],s[1]-.0,s[2]),Vector3(.15,.09,.15),8,Vector3(0,0,-k*48))
					bow(c("#FF9FBE","Satin"),X(v3(0,.18,.34),Vector3(-20,0,0)),.30)
				"plain":
					for i in 3:cord(c(B),ring(.36-.03*i,30).slice(8,23).map(func(p):return Vector3(p.x,.02-.05*i,p.z*1.05)),.010)
				"jewel":
					for k in [-1.,1.]:
						for i in 3:crystal(c([B,"#F0718F","#8FC0F5"][i],"Glass"),lie(Vector3(k*.19,.14-.05*i,.12-.17*i),Vector3(k*.5,1,0)),.10,.10)
					bar(B,smooth([v3(0,-.12,-.44),v3(0,-.18,-.62)]),[.02,.012,.004],"Gold")
				"bow":
					ribbon(c(B,"Satin"),smooth([Vector3(-.38,-.10,-.04),Vector3(-.26,.12,-.04),Vector3(0,.20,-.04),Vector3(.26,.12,-.04),Vector3(.38,-.10,-.04)]),.12,Vector3.UP)
					bow(c(B,"Satin"),X(v3(0,.24,-.04),Vector3(-60,0,0)),.52)
				"horn":
					bar(B,smooth([v3(0,.06,.44),v3(0,.30,.62),v3(0,.50,.56)]),[.07,.045,.02],"Shiny")
					for k in [-1.,1.]:bar(B,smooth([v3(0,.36,.62),v3(k*.12,.46,.62)]),[.03,.02,.012],"Shiny")
					pad(c("#EDC062","Gold"),"heart",X(v3(.30,.0,.26),Vector3(-10,50,0)),Vector2(.24,.26),.04)
				"sleepy":
					for s in [[.22,.13,.08],[.24,.04,-.2]]:
						for k in [-1.,1.]:ball(c(B,"Shiny"),Vector3(k*s[0],s[1],s[2]),Vector3(.13,.08,.13),8,Vector3(0,0,-k*48))
					turn(c("#8FC0F5","Satin"),v2([.17,.08,.16,.14,.08,.34,.02,.46]),24)
					blob("#FFFFFF",v3(0,.48,0),Vector3.ONE*.12,"Fluff")
					fluff(c("#FFFFFF","Fluff"),ring(.17,20).map(func(p):return p+v3(0,.09,0)),.07)
		"crawl":
			for i in 6:
				var p:=v3(-.36+.15*i,-.22+.09*absf(sin(i*1.05))+(.18 if i==5 else 0.))
				ball(c(A if i%2 or word(1)!="dots" else B),p,Vector3.ONE*(.26 if i<5 else .36),12)
				if i<5:
					for k in [-1.,1.]:blob("#6A4A3F",p+Vector3(0,-.13,k*.06),Vector3(.05,.07,.05),"Shiny")
				if word(1)=="dots" and i<5:emb(["candy","heart","star"][i%3],p+v3(0,.02,.13),.11)
			grin(v3(.41,.0,.165),.30)
			feelers(v3(.40,.13,.02),"#6A4A3F",B)
			if word(1)=="glasses":
				for k in [-1.,1.]:cord(c("#EDC062","Gold"),rim(.075).map(func(p):return p+v3(.41+k*.09,.0,.215)),.012,true)
				emb("spellbook",v3(-.02,.10,.16),.26)
			if word(1)=="scarf":
				cord(c(B,"Fluff"),ring(.155,24).map(func(p):return p+v3(.36,-.13,0)),.05,true)
				pad(c(B,"Fluff"),"square",X(v3(.28,-.26,.16),Vector3(0,0,-8)),Vector2(.11,.22),.03)
		"hopper":
			lean(Vector3(0,-34,0),func():
				ball(c(A),v3(.02,-.08),Vector3(.72,.28,.26),12,Vector3(0,0,12))
				ball(c(A),v3(.36,.08),Vector3(.28,.30,.26),12)
				for k in [-1.,1.]:
					cord(c(A,"Shiny"),[Vector3(.0,-.06,k*.12),Vector3(-.26,.32,k*.20),Vector3(-.34,-.30,k*.22),Vector3(-.22,-.33,k*.22)],[.055,.04,.02])
					cord(c(A,"Shiny"),[Vector3(.24,-.04,k*.10),Vector3(.30,-.30,k*.18)],.018)
					blob("#40302C",Vector3(.44,.12,k*.10),Vector3.ONE*.08,"Shiny")
					blob("#F79AA8",Vector3(.46,.03,k*.09),Vector3(.05,.04,.04))
					cord(c(A),smooth([Vector3(.40,.20,k*.05),Vector3(.36,.38,k*.10),Vector3(.14,.50,k*.16)]),.012)
					petal(c(B),X(Vector3(.20,.05,k*.08),Vector3(k*14,0,100)),.18,.60,.05,.8)
				if word(1)=="stripes":
					for i in 4:cord(c("#6FAE42"),rim(.135-.012*i,20).map(func(p):return Vector3(.10-.13*i,p.x-.06-.03*i,p.y*.95)),.012,true)
				else:emb("note",v3(.10,.36,.1),.2))
		"bee":
			ball(c(A,"Fluff"),v3(-.04,-.08),Vector3(.66,.52,.52),16)
			for i in 3:cord(c(B,"Velvet"),rim(.262-.03*absf(i-.6),28).map(func(p):return Vector3(-.20+.16*i,p.x*.98-.08,p.y*.98)),.035,true)
			grin(v3(.12,-.04,.24),.32)
			feelers(v3(.16,.16,.06),B,A)
			for k in [-1.,1.]:petal(c("#E4F6FF","Glass"),X(Vector3(-.06,.14,k*.05),Vector3(k*38,0,18)),.36,.44,.1)
			cord(c(B,"Shiny"),[v3(-.36,-.08),v3(-.48,-.09)],[.03,.018,.004])
			emb("daisy",v3(.32,-.26,.14),.22)
		"strider":
			ball(c(A,"Shiny"),v3(0,.02),Vector3(.18,.16,.62),12)
			for i in 4:
				var k=[-1.,1.][i%2]
				var z=[-.16,.12][i/2]
				cord(c(A,"Shiny"),smooth([Vector3(k*.06,0,z),Vector3(k*.28,.14,z*1.6),Vector3(k*.46,-.20,z*2.6)]),.016)
				lathe_ring(Vector3(k*.46,-.22,z*2.6),.09)
			grin(v3(0,.06,.30),.18)
			pad(c("#CFEAFF","Glass"),"round",up(v3(0,-.25,0)),Vector2(1.,1.),.02)
			bow(c(B,"Satin"),X(v3(0,.14,.20),Vector3(-30,0,0)),.18)
		"fire":
			ball(c(A,"Shiny"),v3(0,.10,.02),Vector3(.42,.40,.36),14)
			ball(c(B,"Glow"),v3(0,-.22,-.02),Vector3(.44,.52,.40),14)
			for i in 2:cord(c("#D3F28F"),ring(.215-.02*i,24).map(func(p):return p+v3(0,-.17-.12*i,-.02)),.014,true)
			for k in [-1.,1.]:petal(c(A,"Satin"),X(v3(k*.10,.14,-.14),Vector3(-14,0,k*140)),.26,.52,.12)
			grin(v3(0,.12,.19),.34)
			feelers(v3(0,.27,.06),"#4A5A3A",B)
			pad(c("#E9566B","Satin"),"heart",X(v3(0,-.04,.20)),Vector2(.12,.12),.03)

func lathe_ring(p:Vector3,r:float)->void:cord(c("#FFFFFF","Glow"),ring(r,20).map(func(q):return q+p),.008,true)

func f_moth()->void:
	var dots:={"dots":"daisy","moon":"crescent","flakes":"snowflake","hearts":"heart","stars":"star"}
	var big:float={"round":1.,"swallow":1.08,"luna":1.02}[word()]
	for k in [-1.,1.]:
		put(Transform3D(Basis.from_euler(Vector3(0,-k*.32,0)).scaled_local(Vector3(k,1,1)),V),func():
			var top:Array={"round":[[.02,.02],[.20,.36],[.44,.40],[.48,.16],[.30,.0]],"swallow":[[.02,.04],[.18,.40],[.50,.46],[.40,.12],[.20,.0]],"luna":[[.02,.04],[.24,.34],[.54,.30],[.40,.10],[.22,.0]]}[word()]
			var low:Array={"round":[[.02,.0],[.30,.0],[.40,-.18],[.24,-.36],[.06,-.20]],"swallow":[[.02,.0],[.30,-.02],[.34,-.24],[.27,-.52],[.18,-.28],[.05,-.18]],"luna":[[.02,.0],[.26,.0],[.28,-.20],[.34,-.54],[.20,-.40],[.06,-.18]]}[word()]
			for half in [[top,A,.02],[low,A,0.]]:
				var line:=smooth(half[0].map(func(p):return v3(p[0],p[1])*big),6,true)
				var mid:Vector3=line.reduce(func(a,b):return a+b,V)/line.size()
				sheet(c(half[1],"Satin"),[line.map(func(p):return p+v3(0,0,half[2])),line.map(func(p):return p.lerp(mid,.5)+v3(0,0,half[2]+.035)),line.map(func(_p):return mid+v3(0,0,half[2]+.04))])
				cord(c(B,"Satin"),line.map(func(p):return p+v3(0,0,half[2]+.002)),.014,true)
			for s in [[.32,.26,.17],[.24,-.18,.12]]:
				var p:=v3(s[0]*big,s[1]*big,.055)
				match word(1):
					"lace":
						for i in 6:cord(c("#FFFFFF"),rim(.035,12).map(func(q):return q+p+v3(sin(i*1.05),cos(i*1.05))*s[2]*.45),.007,true)
					"plain":
						blob(B,p,Vector3(s[2],s[2],.02),"Pearl")
						blob("#6A5A8A",p+v3(0,0,.012),Vector3(s[2],s[2],.02)*.5,"Shiny")
				if word(1) in dots:emb(dots[word(1)],p,s[2]*1.15))
	ball(c("#FFF6E8" if word()!="swallow" or word(1)=="lace" else "#5A4438","Fluff"),v3(0,-.02,.05),Vector3(.15,.52,.15),12)
	blob("#FFF6E8" if word()!="swallow" or word(1)=="lace" else "#5A4438",v3(0,.26,.07),Vector3(.22,.20,.19),"Fluff")
	smile(v3(0,.26,.16),.20,"#5A3440" if word()!="swallow" or word(1)=="lace" else "#1E1410")
	for k in [-1.,1.]:
		if word()=="swallow":
			cord(c("#6A4A3F"),smooth([v3(k*.03,.34,.08),v3(k*.10,.46,.10),v3(k*.20,.50,.10)]),.011)
			blob(B,v3(k*.20,.50,.10),Vector3.ONE*.045)
		else:petal(c(B,"Fluff"),X(v3(k*.04,.33,.08),Vector3(10,0,-k*38)),.10,.24,.15,.5)

func f_dragonfly()->void:
	lean(Vector3(0,0,-24),func():
		cord(c(A,"Shiny"),[v3(0,.12),v3(0,-.14),v3(0,-.5)],[.055,.035,.022])
		for i in 5:cord(c(B,"Pearl"),ring(.040-.003*i,14).map(func(p):return p+v3(0,-.08-.08*i,0)),.008,true)
		ball(c(A,"Shiny"),v3(0,.16,0),Vector3(.20,.26,.20),12)
		ball(c(A,"Shiny"),v3(0,.34,.02),Vector3(.24,.20,.20),12)
		for k in [-1.,1.]:
			blob("#4A7FB8",v3(k*.09,.37,.06),Vector3(.14,.14,.12),"Shiny")
			blob("#FFFFFF",v3(k*.08,.40,.125),Vector3.ONE*.035)
			for s in [[78,.52],[112,.46]]:
				petal(c(B,"Glass"),X(v3(k*.05,.17,-.03),Vector3(0,k*10,-k*s[0])),.17,s[1],.05,.2)
				blob(A,X(v3(k*.05,.17,-.02),Vector3(0,k*10,-k*s[0]))*v3(0,s[1]*.86,.03),Vector3(.05,.05,.02),"Shiny")
		smile(v3(0,.30,.11),.12))

func f_creature()->void:
	match word():
		"duck":
			if has("hat"):
				emb("duck",v3(0,-.06),.92)
				put(X(v3(-.17,.40,.0),Vector3(0,0,10)),func():
					turn(c("#FFFFFF","Satin"),v2([.16,0,.17,.05,.20,.12,.12,.17,0,.18]),26)
					turn(c(B,"Shiny"),v2([.17,0,.18,.03,.17,.05]),26)
					emb("star",v3(0,.09,.19),.12))
			else:
				ball(c(A,"Shiny"),v3(-.04,-.16),Vector3(.72,.50,.54),16)
				ball(c(A,"Shiny"),v3(.06,.22,.04),Vector3(.46,.44,.44),16)
				petal(c(A,"Shiny"),X(v3(-.30,-.10),Vector3(0,0,56)),.26,.28,.3)
				for k in [-1.,1.]:petal(c("#FFC93A","Shiny"),X(Vector3(.10,-.08,k*.25),Vector3(k*70,0,104)),.26,.36,.2)
				blob(B,v3(.09,.16,.27),Vector3(.20,.08,.16),"Shiny")
				for k in [-1.,1.]:
					blob("#40302C",v3(.08+k*.11,.28,.22),Vector3(.07,.09,.05),"Shiny")
					blob("#FF9FAE",v3(.08+k*.17,.17,.20),Vector3(.09,.06,.04))
				for s in [-20,10]:petal(c(A),X(v3(.05,.42),Vector3(0,0,s)),.08,.15,.2)
		"snail":
			lean(Vector3(0,-28,0),func():
				cord(c("#F8DFC2","Shiny"),smooth([v3(-.48,-.44),v3(-.1,-.42),v3(.24,-.38),v3(.36,-.12)]),[.04,.12,.11])
				ball(c("#F8DFC2","Shiny"),v3(.38,-.04),Vector3(.28,.27,.27),12)
				for k in [-1.,1.]:
					cord(c("#F8DFC2","Shiny"),[Vector3(.40,.06,k*.06),Vector3(.45,.24,k*.12)],.018)
					blob("#40302C",Vector3(.45,.25,k*.12),Vector3.ONE*.06,"Shiny")
				put(X(v3(.50,-.05),Vector3(0,62,0)),func():smile(V,.20))
				if has("tower"):
					for i in 3:
						turn(c([A,B,A][i]),v2([.30-.07*i,0,.29-.07*i,.18,.24-.07*i,.20]).map(func(p):return p+Vector2(0,-.32+.19*i)),24)
						blob("#FFE58A",Vector3(.06,-.22+.19*i,.27-.07*i),Vector3(.09,.10,.03),"Glow")
					turn(c("#E9566B"),v2([.20,.24,.08,.42,0,.50]),24)
				elif has("cone"):
					for i in 5:blob([A,B][i%2],v3(-.10-.03*i,-.18+.13*i),Vector3(.62-.11*i,.24,.54-.10*i),"Shiny",Vector3(0,0,14))
				else:
					var line:=range(50).map(func(i):return v3(-.10+cos(i*.33)*(.25-.0046*i),-.10+sin(i*.33)*(.25-.0046*i),.20+.0012*i))
					ball(c(A,"Shiny"),v3(-.10,-.10),Vector3(.62,.62,.42),16)
					cord(c(B),line,.028)
					emb("letter",v3(-.12,.27,.06),.30,Vector3(-20,0,8)))
		"dragon":
			cord(c(A,"Satin"),smooth([v3(-.44,-.34),v3(-.24,-.10),v3(-.02,-.30),v3(.16,-.06),v3(.10,.22)]),[.05,.11,.10])
			ball(c(A,"Satin"),v3(.14,.28,.03),Vector3(.42,.34,.36),14)
			for i in 6:petal(c(B),X([v3(-.36,-.22),v3(-.24,-.04),v3(-.10,-.16),v3(.04,-.18),v3(.20,-.0),v3(.14,.44)][i],Vector3(0,0,[40,10,-20,20,30,0][i])),.10,.13,.1,.9)
			for k in [-1.,1.]:
				petal(c(B),X(v3(.10+k*.13,.42,0),Vector3(0,0,-k*24)),.09,.18,.1,1.)
				petal(c("#FFF3DC","Satin"),X(v3(.0,-.10,k*.10),Vector3(k*50,0,60)),.24,.32,.1,.5)
			grin(v3(.14,.27,.20),.36)
			cord(c("#C99A6B"),rim(.10).map(func(p):return p+v3(-.44,-.36)),.04,true)
		"hermit","crab","octopus":
			if word()!="octopus":
				for i in 3:
					for k in [-1.,1.]:cord(c(A,"Shiny"),smooth([v3(k*.20,-.26,.05*i),v3(k*(.36+.03*i),-.22-.04*i,.05*i),v3(k*(.42+.03*i),-.44,.06*i)]),[.035,.03,.015])
				for k in [-1.,1.]:
					cord(c(A,"Shiny"),smooth([v3(k*.24,-.18,.12),v3(k*.42,-.06,.18)]),.04)
					pad(c(A,"Shiny"),"heart",X(v3(k*.43,.06,.20),Vector3(0,0,-k*16)),Vector2(.24,.26),.08,30,true)
			if word()=="hermit":
				lathe_cup()
				ball(c(A,"Shiny"),v3(0,-.20,.18),Vector3(.44,.34,.30),14)
				for k in [-1.,1.]:
					cord(c(A,"Shiny"),[v3(k*.08,-.08,.22),v3(k*.10,.08,.26)],.02)
					blob("#FFFFFF",v3(k*.10,.10,.27),Vector3.ONE*.11,"Shiny")
					blob("#40302C",v3(k*.10,.10,.32),Vector3.ONE*.06,"Shiny")
				smile(v3(0,-.17,.32),.18)
			elif word()=="crab":
				ball(c(A,"Shiny"),v3(0,-.16),Vector3(.60,.42,.42),16)
				grin(v3(0,-.12,.20),.42)
				emb("shell",v3(0,.16,-.02),.46)
				blob("#FFFDF8",v3(0,.10,.14),Vector3.ONE*.12,"Pearl")
			else:
				ball(c(A,"Shiny"),v3(0,.14),Vector3(.60,.58,.54),16)
				for i in 8:
					var a:=TAU*(i+.5)/8.
					cord(c(A,"Shiny"),smooth([Vector3(sin(a)*.14,-.06,cos(a)*.14),Vector3(sin(a)*.30,-.30,cos(a)*.30),Vector3(sin(a)*.44,-.34,cos(a)*.40),Vector3(sin(a+.3)*.46,-.22,cos(a+.3)*.42)]),[.085,.055,.028])
					for j in 3:blob(B,Vector3(sin(a)*(.26+.07*j),-.30-.02*j,cos(a)*(.26+.07*j)+.05),Vector3.ONE*.045)
				grin(v3(0,.12,.27),.44)
				bow(c("#FFD35C","Satin"),X(v3(.18,.40,.10),Vector3(-10,0,-24)),.28)
		"seahorse":
			cord(c(A,"Shiny"),smooth([v3(.04,.22),v3(.12,.02),v3(.04,-.20),v3(-.10,-.36),v3(-.02,-.48),v3(.10,-.40),v3(.04,-.34)]),[.12,.10,.02])
			ball(c(A,"Shiny"),v3(.0,.30),Vector3(.30,.27,.24),14)
			cord(c(A,"Shiny"),[v3(-.10,.27),v3(-.32,.20)],[.06,.045,.05])
			for i in 6:petal(c(B,"Satin"),X(v3(.10+.09*sin(i*.6),.40-.10*i),Vector3(0,0,-60-8*i)),.09,.13,.1,.4)
			petal(c(B,"Satin"),X(v3(.16,.02),Vector3(0,0,-86)),.24,.24,.1)
			blob("#40302C",v3(-.05,.33,.12),Vector3(.07,.09,.04),"Shiny")
			blob("#FFFFFF",v3(-.04,.36,.14),Vector3.ONE*.028)
			blob("#FF9FAE",v3(-.08,.24,.11),Vector3(.09,.06,.03))
			for i in 4:cord(c("#FFE0A0"),[v3(-.02,.08-.10*i,.09),v3(.08,.08-.10*i,.10)],.014)
			put(X(v3(.0,.43,0)),func():crown_ring(.07,.10))
		"tadpole":
			ball(c(B,"Glass"),V,Vector3.ONE*.92,20)
			ball(c(A,"Shiny"),v3(-.10,.02,.05),Vector3(.38,.34,.32),14)
			cord(c(A,"Shiny"),smooth([v3(.05,0,.02),v3(.18,.10,0),v3(.27,-.06,0),v3(.36,.03,0)]),[.09,.05,.01])
			grin(v3(-.12,.03,.20),.28)
			for s in [[.12,.28,.06],[.02,.34,.04],[.20,-.26,.05]]:blob("#FFFFFF",v3(s[0],s[1],.18),Vector3.ONE*s[2],"Pearl")
			cord(c("#7CC98A"),smooth([v3(-.26,-.36),v3(-.30,-.2),v3(-.24,-.1)]),.02)
		"swan":
			ball(c(A,"Fluff"),v3(.06,-.26),Vector3(.76,.40,.46),14)
			cord(c(A,"Fluff"),smooth([v3(-.22,-.18),v3(-.38,.04),v3(-.22,.26),v3(-.30,.40),v3(-.40,.30)]),[.11,.085,.06])
			for k in [-1.,1.]:
				for i in 3:petal(c(A if i%2 else "#F4F0FA","Fluff"),X(Vector3(-.02,-.18,k*.16),Vector3(k*-10,k*12,-50+18*i)),.24,.56-.06*i,.12,.4)
			blob("#40302C",v3(-.33,.40,.06),Vector3.ONE*.04,"Shiny")
			cord(c("#F2B25C"),[v3(-.40,.30),v3(-.47,.24)],[.04,.025,.01])
			for i in 3:cord(c(B),rim(.0).slice(0,1)+[v3(.10+.09*i,-.42,.18),v3(.10+.09*i,-.10,.21)],.012)
			emb("heart",v3(.0,-.24,.24),.16)
		"lizard":
			lean(Vector3(28,0,24),func():
				cord(c(A,"Shiny"),smooth([v3(0,.18),v3(.06,-.02),v3(-.04,-.20),v3(.10,-.38),v3(.28,-.36),v3(.26,-.22)]),[.12,.10,.015])
				ball(c(A,"Shiny"),v3(0,.30,.02),Vector3(.32,.30,.22),14)
				for s in [[.08,.08,-60],[-.02,.10,60],[.06,-.14,-70],[-.06,-.12,66]]:
					var tip:=X(v3(s[0],s[1]),Vector3(0,0,s[2]))*v3(0,.24,0)
					cord(c(A,"Shiny"),[v3(s[0],s[1]),tip],.035)
					for j in 3:blob(B,tip+v3((j-1)*.05,.04*signf(s[2])*0.+.03),Vector3.ONE*.05,"Shiny")
				for i in 5:blob(B,v3([.03,.05,.0,-.03,.04][i],.12-.11*i,.11),Vector3(.09,.06,.04),"Glow")
				grin(v3(0,.32,.12),.30))
			emb("drop",v3(-.34,.30,.1),.18)
		"puffer":
			ball(c(A,"Shiny"),V,Vector3(.74,.70,.68),18)
			for i in 34:
				var y:=1.-2.*(i+.5)/34.
				var r:=sqrt(1.-y*y)
				var d:=Vector3(sin(i*2.4)*r,y,cos(i*2.4)*r)
				if d.z>.72 and absf(d.y)<.5:continue
				cord(c("#FFF6D6"),[d*Vector3(.36,.34,.33),d*Vector3(.45,.43,.42)],[.028,.016,.003])
			grin(v3(0,.02,.34),.50)
			blob("#F0718F",v3(0,-.08,.35),Vector3(.10,.08,.05),"Shiny")
			for k in [-1.,1.]:petal(c(B,"Satin"),X(v3(k*.35,.0),Vector3(0,k*20,-k*80)),.22,.22,.15)
			for i in 6:blob(B,Vector3(sin(i*1.05)*.20,.30,cos(i*1.05)*.16),Vector3(.09,.04,.09))

func lathe_cup()->void:
	put(X(v3(.02,-.02,-.10),Vector3(-12,0,14)),func():
		turn(c(B,"Porcelain"),v2([.14,-.20,.24,-.14,.32,.08,.34,.28,.31,.28,.28,.10,0,-.08]),32)
		bar("#8FD6E8",smooth([v3(.31,.18),v3(.48,.16),v3(.44,-.02),v3(.28,-.04)]),.035,"Porcelain")
		for i in 6:emb("heart",Vector3(sin(TAU*i/6.)*.325,.10,cos(TAU*i/6.)*.325),.10,Vector3(0,60*i,0))
		cord(c("#EDC062","Gold"),ring(.335).map(func(p):return p+v3(0,.28,0)),.014,true))

# --- stones, gems, glass --------------------------------------------------------------
func f_stone()->void:
	var size:Vector3={"heart":Vector3(.80,.80,.22),"square":Vector3(.74,.66,.24),"flat":Vector3(.92,.60,.30),"lump":Vector3(.80,.72,.62),"round":Vector3(.82,.72,.46),"egg":Vector3(.62,.80,.52),"potato":Vector3(.88,.58,.50),"comma":Vector3(.6,.6,.3)}[word()]
	var surface:="Glass" if has("glass") else "Satin"
	match word():
		"heart","square":cut(word(),A,Vector2(size.x,size.y),size.z,surface)
		"comma":
			ball(c(A,surface),v3(.04,.14),Vector3(.60,.58,.36),16)
			cord(c(A,surface),smooth([v3(.20,.10),v3(.22,-.16),v3(.0,-.42),v3(-.18,-.48)]),[.20,.14,.01])
			blob("#FFFFFF",v3(-.08,.26,.16),Vector3(.14,.09,.03),"Pearl",Vector3(0,0,30))
			cord(c(B),rim(.18,30).slice(4,20).map(func(p):return p+v3(.04,.14,.165)),.012)
		_:
			# Knobbly in its own way.
			var rows:=[]
			for i in 17:
				var u:=PI*i/16.
				rows.append(PackedVector3Array(range(28).map(func(j):
					var a=TAU*j/28.
					var k:=1.+(.09 if word() in ["lump","potato"] else .025)*sin(a*3.+u*2.)*sin(u*2.+a)
					return Vector3(sin(u)*cos(a),cos(u),sin(u)*sin(a))*size*.5*k)))
			sheet(c(A,surface),rows)
	var z:=size.z*(.5 if word() not in ["heart","square"] else 1.)
	match word(1):
		"swirl":
			cord(c(B),range(40).map(func(i):return v3(cos(i*.35)*.006*i,sin(i*.35)*.006*i+.04,z+.012-.0011*i)),[.014,.022,.03])
			for i in 5:blob("#FFFFFF",v3(-.34+.17*i,-.02+.05*sin(i),.05),Vector3(.20,.20,.20),"Fluff")
		"sun":
			for i in 10:petal(c(B),X(v3(0,0,z-.01),Vector3(0,0,36*i))*X(v3(0,.13,0)),.08,.14,.02,.8)
			blob(B,v3(0,0,z),Vector3(.24,.24,.05),"Shiny")
			grin(v3(0,.01,z+.02),.16)
		"smile":grin(v3(0,.02,z*.96),.55)
		"heart","star":
			emb(word(1),v3(0,.03,z+.01),.34)
			for i in 5:blob(B,v3(sin(i*1.26)*.30,cos(i*1.26)*.26,z*.55),Vector3(.05,.05,.03),"Shiny")
		"rings":
			for i in 3:cord(c(B),rim(.12+.11*i,40).map(func(p):return v3(p.x*1.1,p.y*.68,z*sqrt(maxf(0.,1.-pow((.12+.11*i)*2.35,2.)))+.006)),.014,true)
		"glass":
			emb("drop",v3(.0,.02,.0),.24)
			blob("#FFFFFF",v3(-.20,.18,z*.8),Vector3(.18,.08,.04),"Glow",Vector3(0,0,34))
		"paw":
			blob(B,v3(0,-.08,z),Vector3(.24,.20,.05),"Velvet")
			for i in 4:blob(B,v3((i-1.5)*.14,.12-.04*absf(i-1.5),z*.95),Vector3(.10,.12,.05),"Velvet")
		"glow":
			for i in 5:cord(c(B,"Glow"),smooth([v3((i-2)*.15,.26,z*.55),v3((i-2)*.13+.05,.05,z*.98),v3((i-2)*.15-.03,-.18,z*.72)]),[.012,.03,.010])
			grin(v3(0,.08,z*1.0),.34)
		"moon":
			emb("crescent",v3(0,.02,z+.02),.40)
			for i in 6:blob("#FFFFFF",v3(sin(i*2.4)*.30,cos(i*2.4)*.24,z*.6),Vector3.ONE*.05,"Glow")
		"plain":
			if word()!="comma":
				for i in 3:cord(c(B),smooth([v3(-.32,.14-.13*i,z*.55),v3(0,.10-.13*i,z*.99),v3(.32,.16-.13*i,z*.55)]),[.006,.016,.006])
				emb("daisy",v3(.14,.16,z*.86),.16)
			else:grin(v3(.05,.12,z*1.15),.34)

func f_gem()->void:
	match word():
		"round","drop","ink","lamp","prism","moon","amber":
			var s:String={"round":"diamond","drop":"tear","ink":"tear"}.get(word(),"oval")
			var n:=8 if word()!="prism" else 6
			var prof:=v2({"diamond":[0,-.46,.44,.10,.44,.16,.26,.34,0,.34],"tear":[0,-.42,.30,-.30,.34,-.08,.16,.26,0,.50],"oval":[0,-.46,.28,-.30,.34,0,.28,.30,0,.46]}[s])
			var surface:String={"lamp":"Glow","moon":"Pearl","ink":"Shiny"}.get(word(),"Glass")
			var last:=[]
			# Flat facets: every face gets its own corners.
			for i in prof.size():
				var row:=range(n).map(func(j):return Vector3(sin(TAU*(j+.5*(i%2))/n)*prof[i].x,prof[i].y,cos(TAU*(j+.5*(i%2))/n)*prof[i].x))
				if not last.is_empty():
					for j in n:
						sheet(c(A,surface),[[last[j],last[(j+1)%n]],[row[j],row[(j+1)%n]]],false)
				last=row
			if surface=="Glass":
				ball(c(B,"Glow"),V,Vector3(.24,.30,.24),6)
				blob("#FFFFFF",v3(-.16,.18,.24),Vector3(.07,.13,.03),"Glow",Vector3(0,0,-24))
			match word():
				"round":
					for i in 4:snowflake(c("#FFFFFF","Glow"),X(v3([-.42,.44,.36,-.38][i],[.34,.40,-.26,-.20][i],.1)),.13)
				"drop":emb("lavender",v3(0,-.10,.02),.26)
				"ink":
					grin(v3(0,-.14,.32),.36)
					for s_ in [[-.36,-.34,.10],[.38,-.30,.13],[.30,-.44,.07]]:blob(A,v3(s_[0],s_[1],.05),Vector3.ONE*s_[2],"Shiny")
				"lamp":
					for y in [-.40,.40]:
						turn(c(B,"Gold"),v2([0,-.05,.16,-.05,.18,0,.16,.05,0,.05]).map(func(p):return p+Vector2(0,y)),24)
					bar(B,rim(.08).map(func(p):return p+v3(0,.50)),.018,"Gold",true)
				"amber":emb("bee",v3(0,0,.0),.30)
				"prism":
					for i in 5:petal(c(["#FF9FBE","#FFE08A","#9BDDAE","#8FC0F5","#C9A2E8"][i],"Glow"),X(v3(.24,-.04+.04*i,0),Vector3(0,0,-84+7*i)),.06,.30,.02,.2)
				"moon":
					emb("crescent",v3(0,.02,.34),.26)
					cord(c("#EDC062","Gold"),ring(.35).map(func(p):return p),.022,true)
		"nugget":
			for i in 9:
				var y:=1.-2.*(i+.5)/9.
				crystal(c(A if i%2 else B,"Gold"),lie(Vector3(sin(i*2.4)*.13,y*.12,cos(i*2.4)*.13),Vector3(sin(i*2.4),y,cos(i*2.4))),.30,.34)
			ball(c(A,"Gold"),V,Vector3.ONE*.42,8)
			grin(v3(0,.02,.40),.24)
		"baroque":
			for s in [[-.10,-.12,.60],[.14,.06,.48],[.0,.26,.34],[.26,-.18,.26]]:ball(c(A,"Pearl"),v3(s[0],s[1]),Vector3.ONE*s[2],14)
			for i in 3:cord(c(B,"Pearl"),smooth([v3(-.32+.07*i,-.08-.09*i,.18),v3(-.05+.07*i,.03-.09*i,.29),v3(.20,.10-.10*i,.24)]),[.006,.018,.006])
			bar("#EDC062",rim(.07).map(func(p):return p+v3(0,.48)),.016,"Gold",true)
		"icicle":
			for s in [[0,.94,.16],[-.20,.60,.11],[.19,.70,.12],[.34,.40,.08]]:
				turn(c(A,"Glass"),v2([s[2],0,s[2]*.9,-s[1]*.3,s[2]*.45,-s[1]*.7,0,-s[1]]).map(func(p):return p+Vector2(0,.44)),14)
			fluff(c("#FFFFFF","Fluff"),smooth([v3(-.34,.45),v3(0,.48),v3(.42,.45)]),.17,2)
			for i in 3:blob("#E9566B",v3(0,.22-.13*i,.13),Vector3.ONE*.05,"Shiny")
		"apple":
			turn(c(A,"Cherry"),v2([0,-.36,.18,-.42,.38,-.20,.42,.08,.26,.28,.08,.22,0,.18]),36)
			cord(c(B),smooth([v3(0,.20),v3(.03,.38),v3(.0,.52)]),.04)
			for i in 9:cord(c(A,"Cherry"),smooth([Vector3(sin(i*.7)*.08,.24,cos(i*.7)*.08),Vector3(sin(i*.7)*.03,.32+.04*(i%2),cos(i*.7)*.03)]),.04)
			grin(v3(0,-.04,.42),.40)
			blob("#FFFFFF",v3(-.22,.12,.33),Vector3(.10,.16,.03),"Glow",Vector3(0,-30,-20))

func f_marble()->void:
	var glassy:=word() in ["swirl","bubble","rainbow","net"]
	ball(c(A,"Glass" if glassy else {"pearl":"Pearl","moss":"Fluff"}.get(word(),"Shiny")),V,Vector3.ONE*(.86 if word()!="dot" else .56),22)
	match word():
		"swirl":
			for k in 3:
				ribbon(c([B,"#C9A2E8","#FFE58A"][k],"Satin"),range(24).map(func(i):
					var t=i/23.
					return Vector3(sin(t*5.+k*2.1)*.24*sin(PI*t),lerpf(-.36,.36,t),cos(t*5.+k*2.1)*.24*sin(PI*t))),.10)
			emb("cloud",v3(.0,.0,.12),.26)
		"pearl":
			blob("#FFFFFF",v3(-.16,.18,.33),Vector3(.18,.14,.05),"Glow",Vector3(-20,-24,30))
			bow(c(B,"Satin"),X(v3(.0,.42,.05)),.40)
			grin(v3(0,-.02,.42),.40)
		"dot":
			blob("#FFFFFF",v3(-.10,.12,.22),Vector3(.10,.07,.03),"Shiny",Vector3(-20,-20,30))
			for i in 9:cord(c("#8E86A6"),[v3(sin(TAU*i/9.)*.36,cos(TAU*i/9.)*.36),v3(sin(TAU*i/9.)*.46,cos(TAU*i/9.)*.46)],.018)
			grin(v3(0,-.02,.27),.28)
		"bubble":
			for s in [[-.18,.20,.34,.16],[.20,-.14,.34,.08]]:blob("#FFFFFF",v3(s[0],s[1],s[2]),Vector3(s[3],s[3]*.6,.03),"Glow",Vector3(-20,-20,34))
			cut("square","#EAF4FF",Vector2(1.,1.),.03,"Satin",-.40)
			for i in 8:blob("#EAF4FF",v3([-.40,.40,-.40,.40,0,0,-.44,.44][i],[-.40,.40,.40,-.40,-.46,.46,0,0][i],-.34),Vector3.ONE*.14,"Glass")
		"moss":
			for i in 22:
				var y:=1.-1.6*(i+.5)/22.
				var r:=sqrt(1.-y*y)*.42
				var d:=Vector3(sin(i*2.4)*r,y*.42,cos(i*2.4)*r)
				if i%5==0:emb(["toadstool","daisy","acorn","blossom","butterfly"][i/5],d*1.12,.17,Vector3(0,rad_to_deg(i*2.4),0))
				else:blob(B if i%2 else A,d,Vector3.ONE*(.14+.05*(i%3)),"Fluff")
			grin(v3(0,-.02,.42),.34)
		"jade":
			for k in [-1.,1.]:
				for i in 7:petal(c(B,"Shiny"),X(v3(0,k*.40,0),Vector3(0,TAU*i/7.*57.3,0))*X(V,Vector3(120 if k>0 else 60,0,0)),.20,.24,-.6,.4)
			cord(c("#E0455F","Satin"),[v3(0,.62),v3(0,.40)],.03)
			cord(c("#E0455F","Satin"),[v3(0,-.40),v3(0,-.52)],.03)
			for i in 7:cord(c("#E0455F","Satin"),[v3(0,-.50),v3((i-3)*.03,-.70)],.012)
			emb("lotus",v3(0,0,.42),.30)
		"rainbow":
			for i in 5:cord(c(["#FF9DAE","#FFE08A","#9BDDAE","#8FC0F5",B][i],"Glow"),rim(.38-.035*i,40).slice(26,40).map(func(p):return p+v3(0,0,.18+.02*i)),[.004,.022,.004])
			blob("#FFFFFF",v3(.17,-.18,.32),Vector3(.12,.07,.03),"Glow",Vector3(20,20,40))
			grin(v3(0,.0,.41),.36)
			for s in [[.44,.36,.14],[-.44,-.34,.10]]:blob(A,v3(s[0],s[1]),Vector3.ONE*s[2],"Glass")
		"stripes":
			for i in 5:
				var y:=-.28+.14*i
				cord(c([B,"#FFFFFF"][i%2],"Shiny"),ring(sqrt(.43*.43-y*y)*1.005).map(func(p):return p+v3(0,y,0)),.035,true)
			emb("star",v3(0,0,.45),.30)
		"net":
			for i in 8:
				for k in [-1.,1.]:cord(c(B),range(17).map(func(j):
					var u=PI*(j+.6)/17.2
					var a=TAU*i/8.+k*u*.8
					return Vector3(sin(u)*sin(a),cos(u),sin(u)*cos(a))*.445),.014)
			bar(B,rim(.09).map(func(p):return p+v3(0,.52)),.03,"Soft",true)
			blob("#FFFFFF",v3(-.18,.18,.34),Vector3(.14,.09,.03),"Glow",Vector3(-20,-24,30))

# --- stars, buttons, coins, badges ---------------------------------------------------
func f_star()->void:
	var n:=int(num(0))
	var deep:=num(1)
	var line:=[]
	for i in n*2:
		var r:=.48 if i%2==0 else .48*deep
		line.append(v3(sin(PI*i/n)*r,cos(PI*i/n)*r))
	var how:=word(2)
	if how in ["seeds","fold","badge","charm","glow","tail"]:
		for i in n*2:
			# Folded points, each with a light and a dark side.
			var side:=c(A if i%2 or how in ["glow","tail"] else tone(A,-.12),"Glow" if how in ["glow","tail"] else ("Gold" if how in ["badge","charm"] else "Satin"))
			for z in [.16,-.12]:sheet(side,[[line[i],line[(i+1)%line.size()]],[v3(0,0,z),v3(0,0,z)]],false)
	else:
		var soft:=smooth(line,5,true)
		for z in [1.,-1.]:sheet(c(A,"Soft"),[0.,.35,.7,.9,1.].map(func(t):return soft.map(func(p):return v3(p.x*(1.-t*t),p.y*(1.-t*t),z*.17*sqrt(t)))))
	match how:
		"seeds":
			for i in n:ball(c(B,"Shiny"),X(V,Vector3(0,0,360.*i/n))*v3(0,.29,.075),Vector3(.075,.13,.06),8,Vector3(0,0,360.*i/n))
			blob(B,v3(0,0,.14),Vector3.ONE*.10)
		"pad":
			if n==5:
				for i in 14:blob("#FFFFFF" if i%2 else B,v3(sin(i*2.4)*.07*sqrt(i),cos(i*2.4)*.07*sqrt(i),.17-.008*i),Vector3(.05,.03,.03),"Soft",Vector3(0,0,i*50))
				cord(c(B),soft_edge(line),.03,true)
			else:
				for i in 7:blob(B,v3(sin(i*.9)*.43,cos(i*.9)*.43+.08,.10),Vector3.ONE*(.05+.03*(i%3)),"Glass")
			grin(v3(0,.02,.165),.42)
		"badge":
			cord(c(B,"Shiny"),rim(.19).map(func(p):return p+v3(0,0,.105)),.02,true)
			emb("heart",v3(0,0,.17),.22)
			for i in n:blob(A,line[i*2],Vector3.ONE*.11,"Gold")
		"charm":
			bar(B,rim(.08).map(func(p):return p+v3(0,.55)),.02,"Gold",true)
			crystal(c("#FF9FBE","Glass"),X(v3(0,-.10,.10)),.22,.24)
			for i in 5:cord(c(B,"Gold"),rim(.035).map(func(p):return p+v3(0,-.50-.06*i)),.010,true)
		"fold":
			for i in n:cord(c(B),[v3(0,0,.165),(line[i*2] as Vector3)*.86+v3(0,0,.03)],.010)
			grin(v3(0,.0,.14),.30)
		"tail":
			for i in 4:petal(c([B,"#FFFFFF","#C9A2E8",B][i],"Glow"),X(v3(.10+.08*(i-1.5),-.12+.04*i,-.06),Vector3(0,0,-128-9*(i-1.5))),.16,.66-.08*absf(i-1.5),.02,.7)
			grin(v3(0,.02,.15),.36)
		"glow":
			grin(v3(0,.0,.15),.40)
			pad(c("#FFF9F2"),"square",X(v3(.22,.10,.10),Vector3(0,0,-24)),Vector2(.20,.09),.02)
			for i in 4:star(c(B,"Glow"),X(v3([-.44,.46,.40,-.40][i],[.38,.36,-.36,-.32][i],.02)),.12)
		"ring":
			cord(c(B,"Shiny"),soft_edge(line).map(func(p):return p*1.04),.075,true)
			grin(v3(0,.02,.17),.44)

func soft_edge(line:Array)->Array:return smooth(line,5,true)

func f_button()->void:
	var kind:=word()
	cut(kind,A,Vector2(.92,.92),.10,"Candy")
	cord(c(A,"Candy"),edge(kind,Vector2(.92,.92),.03),.055,true)
	var holes:Array={"2":[[-.10,0],[.10,0]],"4":[[-.09,.09],[.09,.09],[-.09,-.09],[.09,-.09]]}.get(word(1),[])
	for h in holes:
		blob("#3A2A30",v3(h[0],h[1],.095),Vector3(.09,.09,.03))
		cord(c(B),rim(.05,16).map(func(p):return p+v3(h[0],h[1],.108)),.012,true)
	if holes.size()==2:cord(c(B),smooth([v3(-.10,0,.10),v3(0,.0,.16),v3(.10,0,.10)]),.026)
	if holes.size()==4:
		for k in [-1.,1.]:cord(c(B),smooth([v3(-.09,k*.09,.10),v3(0,0,.17),v3(.09,-k*.09,.10)]),.024)
	match word(1):
		"star","anchor":
			cord(c(B,"Gold"),rim(.31).map(func(p):return p+v3(0,0,.085)),.02,true)
			if word(1)=="star":emb("bird",v3(0,0,.15),.42)
			else:
				put(X(v3(0,0,.13),V,.46),f_anchor)
	if kind=="round" and word(1)=="4":
		blob("#FFFFFF",v3(-.24,.24,.08),Vector3(.16,.08,.03),"Glow",Vector3(0,0,42))
		for i in 5:cord(c(A),smooth([v3(-.22+.11*i,.42),v3(-.26+.13*i,.56)]),.018)
	if kind=="flower":
		for i in 5:blob(B,X(V,Vector3(0,0,72*i))*v3(0,.30,.06),Vector3(.14,.14,.07),"Candy")
	if kind=="heart":stitches(c(B),edge("heart",Vector2(.68,.68),.085),16,.018)
	if kind=="round" and word(1)=="2":
		for i in 6:petal(c(B,"Candy"),X(v3(0,0,.07),Vector3(0,0,60*i))*X(v3(0,.18,0),Vector3(0,0,24)),.12,.24,.03,.3)

func f_coin()->void:
	cut(word(),A,Vector2(.90,.90),.09,"Gold" if B!="#8FC0F5" else "Shiny")
	cord(c(B if word(1)!="cow" else A,"Gold"),edge(word(),Vector2(.90,.90)),.045,true)
	match word(1):
		"teacup":emb("teacup",v3(0,.02,.12),.54)
		"heart":
			for i in 11:blob(A,v3(sin(i*.57)*.44,cos(i*.57)*.44),Vector3(.14+.05*(i%3),.14,.14),"Shiny")
			emb("rose",v3(0,0,.12),.42)
		"letter":
			emb("letter",v3(0,.02,.12),.42)
			bar("#FFFFFF",[v3(.20,.36,.05),v3(.10,.20,.10),v3(.17,.08,.11),v3(.06,-.10,.115),v3(.12,-.24,.10),v3(.0,-.40,.06)],.013)
		"star":
			emb("star",v3(0,0,.11),.32)
			for i in 4:emb("cloud",v3([-.24,.24,.24,-.24][i],[.24,.24,-.24,-.24][i],.08),.14)
		"cow":
			for s in [[-.20,.16,.24,.20],[.24,-.02,.18,.24],[-.12,-.24,.20,.14]]:blob("#5A4A58",v3(s[0],s[1],.075),Vector3(s[2],s[3],.05))
			blob("#FFC2CF",v3(.02,-.10,.10),Vector3(.30,.18,.08))
			for k in [-1.,1.]:blob("#40302C",v3(.02+k*.12,.10,.09),Vector3(.07,.09,.04),"Shiny")
			for i in 20:cord(c(B),[v3(sin(TAU*i/20.)*.45,cos(TAU*i/20.)*.45,-.05),v3(sin(TAU*i/20.)*.45,cos(TAU*i/20.)*.45,.05)],.02)
		"dragon":emb("dragon",v3(0,0,.12),.52)

func f_cookie()->void:
	if word()=="crescent":
		moon(c(A),X(V),.90)
		for i in 9:
			var a:=.6+i*.25
			blob(B if i%2 else "#FF9FBE",v3(-cos(a-1.6)*.36,sin(a-1.6)*.36,.10),Vector3(.05,.03,.03),"Soft",Vector3(0,0,i*50))
		emb("star",v3(.20,.02,.02),.30)
		return
	cut("round",A,Vector2(.90,.90),.12)
	cord(c(tone(A,-.12)),rim(.42),.05,true)
	cord(c(B,"Shiny"),edge("scallop" if word(1)=="heart" else "round",Vector2(.74,.74),.085),.022,true)
	if word(1)=="heart":
		emb("heart",v3(0,.06,.15),.34)
		for k in [-1.,1.]:blob("#40302C",v3(k*.12,-.20,.11),Vector3(.06,.07,.04),"Shiny")
		cord(c(B),smooth([v3(-.07,-.27,.115),v3(0,-.31,.115),v3(.07,-.27,.115)]),.014)
	else:
		emb("bunny",v3(0,-.02,.14),.46)
		for i in 8:petal(c(B),X(v3(0,0,.08),Vector3(0,0,45*i))*X(v3(0,.30,0)),.12,.10,.02)

func f_rosette()->void:
	for layer in 2:
		for i in 18:petal(c([A,B][layer],"Satin"),X(v3(0,.12,.03*layer),Vector3(0,0,20*i+10*layer))*X(v3(0,.10,0),Vector3(8,0,0)),.12-.02*layer,.26-.07*layer,.10)
	for k in [-1.,1.]:ribbon(c(A if word()!="star" else [A,B][int(k>0)],"Satin"),smooth([v3(k*.05,.0,-.02),v3(k*.10,-.24,.0),v3(k*.17,-.50,.0)]),.14)
	match word():
		"heart":
			blob("#FFFFFF",v3(0,.12,.10),Vector3(.32,.32,.06),"Satin")
			emb("heart",v3(0,.12,.16),.22)
		"rose":rose(c(A,"Satin"),X(v3(0,.12,.07)),.46)
		"star":
			blob(B,v3(0,.12,.10),Vector3(.34,.34,.08),"Gold")
			emb("star",v3(0,.12,.17),.26)
			grin(v3(0,.12,.21),.14)

func f_medal()->void:
	ribbon(c(B,"Satin"),[v3(-.20,.52),v3(0,.10)],.16)
	ribbon(c("#FFFFFF","Satin"),[v3(.20,.52,.02),v3(0,.10,.02)],.16)
	put(X(v3(0,-.14)),func():
		cut("scallop",A,Vector2(.66,.66),.08,"Gold")
		cord(c(A,"Gold"),rim(.25).map(func(p):return p+v3(0,0,.07)),.018,true)
		emb("bird",v3(0,0,.11),.36))

func f_compass()->void:
	cut("round",A,Vector2(.90,.90),.11,"Gold")
	blob("#FFF9F0",v3(0,0,.08),Vector3(.74,.74,.08),"Porcelain")
	for i in 8:
		var n:=.33 if i%2==0 else .20
		petal(c(["#8E86A6","#D8D2E6"][i%2]),X(v3(0,0,.118),Vector3(0,0,45*i)),.07,n,.01,1.)
	petal(c(B,"Shiny"),X(v3(0,0,.14),Vector3(0,0,-28)),.12,.32,.02,1.)
	petal(c("#FFFFFF","Shiny"),X(v3(0,0,.14),Vector3(0,0,152)),.12,.32,.02,1.)
	blob(A,v3(0,0,.15),Vector3(.09,.09,.06),"Gold")
	bar(A,rim(.10).map(func(p):return p+v3(0,.54)),.026,"Gold",true)
	emb("dango",v3(.20,.22,.13),.14)

# --- paper things ---------------------------------------------------------------------
func sheet_card(size:Vector2,hex:String,z:=0.)->void:
	cut("square",hex,size,.035,"Satin",z)

func f_card()->void:
	lean(Vector3(0,0,-7),func():
		match word():
			"packet":
				sheet_card(Vector2(.66,.90),A)
				cord(c(B),[v3(-.32,.36,.035),v3(.32,.36,.035)],.03)
				put(X(v3(0,-.02,.05),V,.62),func():
					cord(c("#6FAE62"),[v3(0,-.45),v3(0,.05)],.035)
					for s in [-24,0,24]:petal(c(B,"Satin"),X(v3(0,.0,.03*cos(s)),Vector3(0,0,s)),.34,.46,.12,.3)
					for s in [-50,46]:leaf(c("#7CC07A"),X(v3(0,-.40),Vector3(0,0,s)),.44))
			"library":
				sheet_card(Vector2(.92,.62),A)
				cord(c(B),[v3(-.40,.20,.03),v3(.40,.20,.03)],.022)
				for i in 4:cord(c("#C9BBD8"),[v3(-.02,.08-.10*i,.03),v3(.36-.06*(i%2),.08-.10*i,.03)],.013)
				emb("bird",v3(-.24,-.05,.07),.34)
				pad(c("#E0455F"),"round",X(v3(.30,-.18,.035)),Vector2(.17,.17),.015)
			"punched":
				sheet_card(Vector2(.90,.54),A)
				for i in 4:
					pad(c("#5A4A6A" if i<3 else B),"heart",X(v3(-.28+.19*i,0,.030)),Vector2(.16,.16),.012)
					cord(c(B),edge("heart",Vector2(.18,.18)).map(func(p):return p+v3(-.28+.19*i,0,.04)),.010,true)
				for i in 3:emb("heart",v3(-.10+.20*i,-.40,.04*i),.12,Vector3(0,40*i,30*i))
				for i in 9:blob("#FFFFFF",v3(-.40+.10*i,.20,.03),Vector3(.05,.05,.02))
			"letter":
				sheet_card(Vector2(.90,.62),A)
				for k in [-1.,1.]:cord(c("#E4D3DA"),[v3(k*.42,.28,.035),v3(0,-.04,.05)],.014)
				emb("heart",v3(0,-.02,.08),.22)
				for i in 10:pad(c([B,"#8FC0F5"][i%2]),"square",X(v3(-.38+.085*i,-.28,.03),Vector3(0,0,-20)),Vector2(.045,.06),.01)
				for k in [-1.,1.]:petal(c("#FFFFFF","Fluff"),X(v3(k*.42,.06,-.02),Vector3(0,0,-k*58)),.20,.30,.1)
			"post":
				sheet_card(Vector2(.94,.66),"#FFFFFF",-.01)
				sheet_card(Vector2(.84,.56),A)
				emb("crescent",v3(-.16,.04,.07),.38)
				for i in 6:star(c(B,"Glow"),X(v3([.10,.24,.34,.16,.30,-.36][i],[.16,.02,.18,-.14,-.16,-.16][i],.04)),.08)
				emb("bunny",v3(.16,-.08,.07),.22)
		pass)

func f_stamp()->void:
	cut("square",B,Vector2(.90,.90),.04,"Satin")
	for i in 9:
		for s in [[-.40+.1*i,.44],[-.40+.1*i,-.44],[.44,-.40+.1*i],[-.44,-.40+.1*i]]:blob(B,v3(s[0],s[1]),Vector3(.075,.075,.06))
	cut("square",A,Vector2(.72,.72),.055,"Satin",.01)
	emb(word(),v3(0,-.01,.12),.54)
	cord(c("#FFFFFF"),edge("square",Vector2(.66,.66),.055),.010,true)
	for i in 3:cord(c("#6A5A7A"),smooth([v3(.14,.40-.07*i,.07),v3(.26,.36-.07*i,.075),v3(.36,.40-.07*i,.07),v3(.46,.36-.07*i,.06)]),.009)

func f_sticker()->void:
	pad(c("#FFFFFF","Satin"),"cloud" if word()=="hotair" else "round",X(V),Vector2(.98,.98),.05,40,true)
	pad(c(B,"Satin"),"cloud" if word()=="hotair" else "round",X(v3(0,0,.012)),Vector2(.84,.84),.05)
	emb(word(),v3(0,0,.13),.66,Vector3(0,0,-12 if word()=="rocket" else 0))
	petal(c("#E9E4F2","Satin"),X(v3(.34,-.36,.05),Vector3(0,0,48)),.24,.24,.4,.2)
	for i in 5:star(c("#FFE58A","Shiny"),X(v3(sin(i*1.26+.5)*.35,cos(i*1.26+.5)*.35,.06)),.08)

func f_ticket()->void:
	lean(Vector3(0,0,14),func():
		cut("square",A,Vector2(.98,.52),.05,"Gold")
		cord(c(B),edge("square",Vector2(.86,.42),.045),.014,true)
		emb("star",v3(-.20,0,.09),.26)
		for i in 5:blob(B,v3(.12,-.18+.09*i,.045),Vector3(.03,.04,.02))
		emb("cloud",v3(.30,.04,.08),.22)
		cord(c(B),[v3(.20,-.12,.05),v3(.40,-.12,.05)],.014)
		for k in [-1.,1.]:blob("#FFF3CF",v3(k*.49,0),Vector3(.10,.12,.10)))

func f_map()->void:
	for i in 4:
		var x:=-.36+.24*i
		var l:=.05*(1 if i%2 else -1)
		sheet(c(A if i%2 else tone(A,-.05)),[[v3(x-.12,.40,-l),v3(x+.12,.40,l)],[v3(x-.12,-.40,-l),v3(x+.12,-.40,l)]],false)
	if word()=="cross":
		for i in 8:blob("#A9744A",v3(-.36+.075*i,-.24+.05*i+.06*sin(i*1.3),.07),Vector3(.05,.03,.02),"Soft",Vector3(0,0,30))
		for k in [-1.,1.]:cord(c(B),[v3(.20,.10-k*.09,.08),v3(.38,.10+k*.09,.08)],.028)
		emb("jamtoast",v3(-.24,.18,.09),.22)
		for s in [[-.05,-.28],[.05,.30]]:leaf(c("#7CC07A"),X(v3(s[0],s[1],.05)),.13)
	else:
		var dots:=[v3(-.36,.14,.07),v3(-.20,.22,.07),v3(-.06,.10,.07),v3(.10,.14,.07),v3(.32,.06,.07),v3(.28,-.16,.07),v3(.08,-.10,.07)]
		cord(c("#C9D4F7"),dots,.008)
		for p in dots:star(c(B,"Glow"),X(p),.11)
		cord(c("#FF9FBE","Glow"),rim(.08).map(func(p):return p+v3(-.20,-.20,.07)),.012,true)
		emb("heart",v3(-.20,-.20,.09),.08)

func f_fold()->void:
	var part:=c(A)
	var dark:=c(tone(A,-.10))
	var tri:=func(q:String,a:Vector3,b:Vector3,d:Vector3)->void:sheet(q,[[a,b],[d,d]],false)
	match word():
		"plane":
			put(X(V,Vector3(24,-34,20)),func():
				for k in [-1.,1.]:
					tri.call(part,v3(0,.02,.5),v3(k*.42,.10,-.40),v3(k*.05,.02,-.40))
					tri.call(dark,v3(0,.02,.5),v3(k*.05,.02,-.40),v3(0,-.18,-.36))
				cord(c(B),[v3(0,.03,.46),v3(-.20,.075,-.38)],.010)
				cord(c(B),[v3(0,.03,.46),v3(.20,.075,-.38)],.010)
				emb("heart",v3(.16,.09,-.18),.14,Vector3(-90,0,0)))
		"crane":
			tri.call(part,v3(0,-.30,.10),v3(-.10,-.06),v3(.14,-.06))
			for k in [-1.,1.]:
				tri.call(part,v3(-.12,-.10,k*.04),v3(.14,-.10,k*.04),v3(.04,.40,k*.36))
				tri.call(dark,v3(-.12,-.10,k*.04),v3(.02,-.28,k*.06),v3(.14,-.10,k*.04))
			tri.call(part,v3(-.10,-.14),v3(-.04,-.24),v3(-.42,.26))
			tri.call(dark,v3(-.42,.26),v3(-.38,.18),v3(-.52,.12))
			tri.call(part,v3(.10,-.24),v3(.14,-.12),v3(.48,.24))
			for i in 7:blob(B,v3(-.04+.03*i,.03+.05*i,.10+.034*i),Vector3.ONE*.035)
			blob("#40302C",v3(-.41,.20,.02),Vector3.ONE*.03)
		"boat":
			for z in [-1.,1.]:
				sheet(part if z>0 else dark,[[v3(-.48,.04),v3(.48,.04)],[v3(-.24,-.30,z*.16),v3(.24,-.30,z*.16)]],false)
				tri.call(part if z<0 else dark,v3(-.22,-.02,z*.06),v3(.22,-.02,z*.06),v3(0,.44))
			tri.call(c(B),v3(0,.42),v3(0,.58),v3(.18,.50))
			cord(c(B),[v3(-.40,-.04,.06),v3(-.20,-.18,.14),v3(.20,-.18,.14),v3(.40,-.04,.06)],.016)
			grin(v3(0,-.10,.13),.28)
			pad(c("#9BDDE8","Glass"),"cloud",up(v3(0,-.32,0)),Vector2(1.,.7),.05)

func f_book()->void:
	if word()=="star":
		put(X(V,Vector3(0,-24,-6)),func():
			for z in [-.13,.13]:cut("square",A,Vector2(.72,.90),.03,"Velvet",z)
			cut("square","#FFF6E0",Vector2(.64,.82),.11)
			cord(c(A,"Velvet"),[v3(-.36,-.42),v3(-.36,.42)],.13)
			for s in [[-1,1],[1,1],[1,-1],[-1,-1]]:blob(B,v3(s[0]*.31,s[1]*.40,.16),Vector3(.12,.12,.05),"Gold")
			emb("star",v3(0,.04,.20),.38)
			grin(v3(0,.03,.25),.18)
			ribbon(c("#F0718F","Satin"),[v3(.10,-.40,.0),v3(.12,-.60,.03)],.07))
	else:
		for k in [-1.,1.]:put(X(v3(0,-.36,0),Vector3(-80,0,0))*X(v3(k*.25,.04,0),Vector3(0,k*-8,0)),func():cut("square",A,Vector2(.50,.66),.03))
		for s in [[-.24,.36,.15],[.24,.36,.15],[0,.56,.20]]:
			turn(c(B),v2([s[2]*.8,-.34,s[2]*.78,-.34+s[1]]),20)
			put(X(v3(s[0],-.34,-.05 if s[0]==0 else .05)),func():
				turn(c(B),v2([s[2]*.8,0,s[2]*.76,s[1]]),20)
				for i in 7:blob(B,Vector3(sin(TAU*i/7.)*s[2]*.76,s[1],cos(TAU*i/7.)*s[2]*.76),Vector3(.06,.08,.06))
				turn(c([A,"#8FC0F5","#FFD35C"][int(s[0]*4+1)] if s[0]<=0 else "#8FC0F5"),v2([s[2]*.85,s[1]+.02,0,s[1]+.26]),20)
				blob("#FFE58A",v3(0,s[1]*.6,s[2]*.78),Vector3(.07,.10,.03),"Glow"))
		pad(c("#8A5A3C"),"round",X(v3(0,-.24,.13)),Vector2(.14,.22),.02)

func f_tag()->void:
	match word():
		"tea":
			cut("square",A,Vector2(.52,.60),.10,"Fluff",-.02)
			for i in 12:blob("#8A6A3A",v3(sin(i*2.4)*.13,cos(i*2.4)*.13-.06,.08),Vector3(.05,.03,.02))
			cord(c("#FFFFFF"),smooth([v3(0,.28),v3(.16,.46),v3(.40,.36),v3(.38,.16)]),.014)
			put(X(v3(.38,.02,.06),Vector3(0,0,-10)),func():
				cut("square",B,Vector2(.28,.28),.03)
				leaf(c("#FFF9E8"),X(v3(-.02,-.09,.03),Vector3(0,0,-10)),.20))
			grin(v3(0,.10,.09),.26)
		"mark":
			ribbon(c(B,"Satin"),smooth([v3(0,-.5),v3(.02,-.1),v3(0,.2)]),.26)
			for i in 4:cord(c("#EDC062"),[v3(-.10,-.40+.12*i,.03),v3(.10,-.40+.12*i,.03)],.010)
			emb("cat",v3(0,.22,.10),.58)
		"luggage":
			lean(Vector3(0,0,-16),func():
				cut("square",A,Vector2(.54,.86),.07,"Satin")
				stitches(c("#FFF3DC"),edge("square",Vector2(.46,.78),.058),24,.012)
				blob(B,v3(0,-.10,.05),Vector3(.38,.46,.06),"Satin")
				emb("heart",v3(0,-.04,.10),.20)
				for i in 2:cord(c("#B79A80"),[v3(-.12,-.20-.06*i,.08),v3(.12,-.20-.06*i,.08)],.010)
				cord(c("#EDC062","Gold"),rim(.06).map(func(p):return p+v3(0,.33,.05)),.02,true)
				cord(c(A,"Satin"),smooth([v3(0,.33,.05),v3(.14,.52),v3(-.10,.62),v3(0,.35,-.05)]),.03))
		"wind":
			cord(c("#C99A6B"),[v3(0,.5),v3(0,.10)],.012)
			turn(c("#EAF6FF","Glass"),v2([.22,.06,.25,.12,.20,.34,0,.42]),28)
			emb("goldfish",v3(.0,.22,.20),.22)
			cut("square",A,Vector2(.26,.46),.03,"Satin")
			put(X(v3(0,-.26,0)),func():
				cut("square",A,Vector2(.28,.50),.03,"Satin")
				emb("blossom",v3(0,.02,.05),.18)
				cord(c(B),smooth([v3(-.10,-.14,.03),v3(0,-.10,.03),v3(.10,-.16,.03)]),.012))

# --- knots, ribbons, rings --------------------------------------------------------------
func f_knot()->void:
	match word():
		"pretzel":
			cord(c(A,"Shiny"),smooth([v3(-.20,-.38,.06),v3(-.06,-.10,.09),v3(.12,.06,.07),v3(.38,.08),v3(.42,.30),v3(.20,.42),v3(0,.22,-.02),v3(-.20,.42),v3(-.42,.30),v3(-.38,.08),v3(-.12,.06,-.03),v3(.06,-.10,.02),v3(.20,-.38,.06)]),[.055,.085,.055])
			cord(c(A,"Shiny"),smooth([v3(-.40,.10),v3(-.32,-.24),v3(0,-.40),v3(.32,-.24),v3(.40,.10)]),.085)
			for i in 16:blob(B,v3(sin(i*2.4)*.36,-.05+cos(i*2.4)*.32,.10),Vector3(.035,.03,.03))
			grin(v3(0,-.38,.09),.30)
		"bow":
			for k in [-1.,1.]:
				cord(c(A),smooth([V,v3(k*.20,.20,.03),v3(k*.42,.18),v3(k*.38,-.04),V]),.036)
				cord(c(A),smooth([V,v3(k*.12,-.20,.04),v3(k*.24,-.46)]),.036)
				for i in 3:cord(c(B),[v3(k*.24,-.44),v3(k*(.20+.05*i),-.58)],.010)
			blob(A,v3(0,0,.03),Vector3(.16,.15,.14))
			for i in 9:cord(c(B),rim(.045,10).map(func(p):return v3(p.x*.4,p.y,0)+v3(-.36+.09*i,.17 if i in [0,1,7,8] else .10,.0)),.006,true)
		"lucky":
			for i in 4:
				put(X(v3(0,.06),Vector3(0,0,90*i+45)),func():
					cord(c(A,"Satin"),smooth([v3(-.04,.02,.03),v3(-.13,.22,.0),v3(0,.36,0),v3(.13,.22,0),v3(.04,.02,-.03)]),.034)
					cord(c(A,"Satin"),smooth([v3(-.03,.02,.05),v3(-.05,.14,.02),v3(0,.20,.02),v3(.05,.14,.02),v3(.03,.02,.0)]),.026))
			blob(B,v3(0,.06,.05),Vector3(.17,.17,.12),"Gold")
			cord(c(A,"Satin"),smooth([v3(0,.40),v3(.05,.52),v3(-.05,.52),v3(0,.40)]),.02)
			blob(B,v3(0,-.34),Vector3(.10,.08,.10),"Gold")
			for i in 9:cord(c(A,"Satin"),smooth([v3(0,-.36),v3((i-4)*.018,-.48),v3((i-4)*.026,-.64)]),.012)
		"rope":
			var a:=smooth([v3(-.5,.12),v3(-.16,.12),v3(.12,.24,.07),v3(.22,0,.03),v3(.10,-.22,-.06),v3(-.16,-.12),v3(-.5,-.12)],8)
			for s in [1.,-1.]:
				var line:=a.map(func(p):return v3(p.x*s,p.y,p.z*s))
				cord(c(A if s>0 else B),line,.062)
				for i in 13:cord(c("#FFF6E0"),rim(.066,10).slice(0,6).map(func(q):return Vector3(line[i*3+3])+v3(q.y*.5+q.x*.3,q.x,.03+absf(q.y)*.6)),.008)

func f_bow()->void:
	match word():
		"tie":
			for k in [-1.,1.]:
				pad(c(A,"Satin"),"drop",X(v3(k*.25,0),Vector3(0,0,k*90)),Vector2(.80,.52),.12,40,true)
				for s in [[.24,.10],[.36,-.05],[.22,-.12],[.38,.12]]:blob(B,v3(k*s[0],s[1],.115),Vector3(.07,.07,.03))
			blob(A,V,Vector3(.18,.24,.26),"Satin")
			grin(v3(0,.0,.13),.14)
		"long":
			ribbon(c(A,"Velvet"),smooth([v3(-.28,.46),v3(.10,.26,.06),v3(-.14,.0,.02),v3(.14,-.24,.06),v3(.04,-.5)]),.24)
			for k in [-1.,1.]:cord(c(B),smooth([v3(-.28+k*.02,.46+k*.11,.03),v3(.10+k*.02,.26+k*.12,.09),v3(-.14+k*.09,k*.09,.05),v3(.14+k*.10,-.24+k*.06,.09),v3(.04+k*.11,-.5,.03)]),.016)
			for i in 5:emb("heart",[v3(-.10,.38,.07),v3(.05,.20,.09),v3(-.10,.0,.06),v3(.08,-.20,.09),v3(.08,-.40,.06)][i],.10)
		"kite":
			cord(c("#FFF9F2"),smooth([v3(-.36,.5),v3(-.10,.22),v3(.12,-.08),v3(.36,-.44)]),.016)
			bow(c(A,"Satin"),X(v3(-.18,.28,.04),Vector3(0,0,-28)),.46)
			bow(c(B,"Satin"),X(v3(.04,.0,.05),Vector3(0,0,12)),.46)
			bow(c("#FFE08A","Satin"),X(v3(.27,-.30,.04),Vector3(0,0,-20)),.42)

func f_ribbon()->void:
	if word()=="aurora":
		for i in 4:
			ribbon(c([A,"#8FC0F5",B,"#FFB7D3"][i],"Glow"),smooth(range(7).map(func(j):return v3(-.48+.16*j,.24-.15*i+.12*sin(j*1.3+i*.5),.10*cos(j*1.3+i)))),.17)
		for i in 6:star(c("#FFFFFF","Glow"),X(v3(sin(i*2.4)*.44,cos(i*2.4)*.42,.16)),.09)
	else:
		ribbon(c(A,"Satin"),smooth([v3(-.06,.50),v3(.06,.2,.03),v3(-.05,-.14,.02),v3(.05,-.50)]),.34)
		cord(c("#C98F62"),[v3(-.36,.50),v3(.36,.52)],.04)
		for i in 3:cord(c(B),smooth([v3(-.08,.22-.13*i,.06),v3(-.03,.25-.13*i,.06),v3(.03,.21-.13*i,.06),v3(.09,.24-.13*i,.06)]),.012)
		emb("star",v3(0,-.24,.09),.20)
		leaf(c("#8FD08A"),X(v3(.24,.50,.02),Vector3(0,0,-150)),.22)

func f_ring()->void:
	match word():
		"smoke","bubble":
			var n:=14 if word()=="smoke" else 40
			if n==14:
				for i in n:blob(A if i%2 else B,v3(sin(TAU*i/n)*.35,cos(TAU*i/n)*.35,.03*sin(i*2.)),Vector3.ONE*(.21+.05*(i%3)),"Fluff")
				grin(v3(0,.36,.13),.26)
			else:
				cord(c(A,"Glass"),rim(.35,48),.10,true)
				cord(c("#FFFFFF","Glow"),rim(.38,48).slice(30,46).map(func(p):return p+v3(0,0,.085)),[.004,.02,.004])
				for i in 7:blob(B,v3(sin(i*2.4)*.30,cos(i*2.4)*.24,.12),Vector3.ONE*(.04+.03*(i%3)),"Glass")
				emb("whale",v3(0,-.02,0),.36)
		"glow":
			for i in 12:
				var p:=v3(sin(TAU*i/12.)*.36,cos(TAU*i/12.)*.36)
				blob(A,p,Vector3.ONE*.19,"Glow")
				blob(B,p*1.02+v3(0,0,-.02),Vector3.ONE*.16)
				if i%3==0:grin(p+v3(0,0,.09),.13)
		"candy":
			cord(c(A,"Shiny"),rim(.31,48).map(func(p):return v3(p.x*1.1,p.y*1.1)),.15,true)
			for i in 10:cord(c(B,"Shiny"),rim(.152,14).slice(0,8).map(func(q):return X(V,Vector3(0,0,36*i))*v3((q.y)*.25,.34+q.y,q.x)),.016)
			grin(v3(0,-.34,.15),.26)

# --- small household things ------------------------------------------------------------
func f_sugar()->void:
	put(X(v3(0,-.02),Vector3(16,-28,0)),func():
		var cube:=edge("square",Vector2(.62,.62))
		sheet(c(A,"Fluff"),[cube.map(func(_p):return v3(0,0,-.33)),cube.map(func(p):return v3(p.x*.94,p.y*.94,-.32)),cube.map(func(p):return v3(p.x,p.y,-.27)),cube.map(func(p):return v3(p.x,p.y,.27)),cube.map(func(p):return v3(p.x*.94,p.y*.94,.32)),cube.map(func(_p):return v3(0,0,.33))])
		for i in 24:blob("#EAF2FF",v3(sin(i*2.4)*.27,cos(i*3.1)*.27,.33),Vector3.ONE*.03,"Glow")
		grin(v3(0,.04,.34),.42)
		for k in [-1.,1.]:cord(c("#5A3440","Shiny"),smooth([v3(k*.12,-.30,.10),v3(k*.16,-.44,.18),v3(k*.22,-.46,.26)]),.026)
		bow(c(B,"Satin"),X(v3(.10,.33,.10),Vector3(-20,0,-10)),.40))
func f_spoon()->void:
	lean(Vector3(0,0,-28),func():
		cord(c(A,"Gold"),smooth([v3(0,-.5),v3(0,-.1,.03),v3(0,.14)]),[.045,.022,.035])
		if word()=="smile":
			ball(c(A,"Gold"),v3(0,.30),Vector3(.34,.44,.14),14)
			blob("#FFF6E8",v3(0,.30,.05),Vector3(.27,.36,.08),"Porcelain")
			grin(v3(0,.31,.09),.32)
			emb("heart",v3(0,-.46,.04),.20)
		else:
			star(c(A,"Silver"),X(v3(0,.28)),.50)
			for i in 7:star(c(B,"Glow"),X([v3(-.10,.34,.09),v3(.02,.30,.10),v3(.10,.22,.09),v3(0,.06,.05),v3(0,-.10,.05),v3(0,-.26,.05),v3(0,-.44,.05)][i]),.09))
func f_roll()->void:
	for k in [-1.,1.]:
		cord(c(A if k<0 else B),range(40).map(func(i):return v3(k*(.27-.20*i/39.)+cos(i*.32)*.0,0)+Vector3(k*sin(i*.32)*.13*(1.-i/50.),0,cos(i*.32)*.13*(1.-i/50.))),.02)
	put(X(V,Vector3(0,0,-24)),func():
		for k in [-1.,1.]:
			var rows:=[]
			for i in 40:
				var a:=i*.26
				var r:=.05+.0038*i
				rows.append([v3(k*.17+k*cos(a)*r,.46,sin(a)*r),v3(k*.17+k*cos(a)*r,-.46,sin(a)*r)])
			sheet(c(A),rows,false)
			cord(c(B),rows.map(func(p):return p[0]),.014)
		ribbon(c("#F28BA6","Satin"),smooth([v3(-.36,0,.0),v3(-.16,0,.21),v3(.16,0,.21),v3(.36,0,.0)]),.10)
		bow(c("#F28BA6","Satin"),X(v3(0,0,.24)),.34))
func f_bean()->void:
	for k in [-1.,1.]:
		put(X(v3(k*.20,k*-.06),Vector3(0,k*-14,k*-22)),func():
			ball(c(A if k<0 else B,"Shiny"),V,Vector3(.40,.64,.32),16)
			cord(c("#4A2A1C"),smooth([v3(.10,.28,.10),v3(.13,.1,.12),v3(.10,-.12,.13),v3(.13,-.28,.09)]),.018)
			grin(v3(-.04,.02,.155),.24))
	emb("heart",v3(.0,.42,.06),.18)
func f_lid()->void:
	put(X(v3(0,-.12),Vector3(18,0,0)),func():
		turn(c(A,"Porcelain"),v2([.40,-.10,.40,0,.46,.02,.45,.07,.30,.20,.10,.27,0,.28]),40)
		cord(c(B,"Gold"),ring(.455).map(func(p):return p+v3(0,.045,0)),.02,true)
		rose(c("#F0718F","Satin"),X(v3(0,.32,0),Vector3(-90,0,0)),.34)
		for i in 7:emb("daisy" if i%2 else "blossom",Vector3(sin(TAU*i/7.)*.36,.16,cos(TAU*i/7.)*.36),.13,Vector3(-52,rad_to_deg(TAU*i/7.),0)))
func f_spool()->void:
	for y in [-.36,.36]:turn(c("#E9C99A"),v2([0,-.07,.36,-.07,.38,0,.36,.07,0,.07]).map(func(p):return p+Vector2(0,y)),36)
	for i in 9:cord(c(A,"Satin" if word()=="stars" else "Shiny"),ring(.27+.015*sin(i*1.5),30).map(func(p):return p+v3(0,-.26+.065*i,0)),.042,true)
	cord(c(A,"Satin"),smooth([v3(.26,-.2,.08),v3(.42,-.30,.10),v3(.36,-.46,.12),v3(.52,-.5,.12)]),.018)
	if word()=="stars":
		for i in 5:emb("star",Vector3(sin(i*1.26)*.31,-.16+.08*i,cos(i*1.26)*.31),.13,Vector3(0,rad_to_deg(i*1.26),0))
		emb("crescent",v3(0,.52),.26)
	else:
		for i in 6:cord(c(A,"Shiny"),smooth([Vector3(sin(i*1.05)*.34,.32,cos(i*1.05)*.34),Vector3(sin(i*1.05)*.37,.18-.04*(i%3),cos(i*1.05)*.37)]),[.04,.035,.06])
		grin(v3(0,0,.32),.34)
func f_thimble()->void:
	turn(c(A,"Gold" if word()=="stars" else "Silver"),v2([.40,-.42,.43,-.40,.42,-.30,.34,-.26,.30,.10,.22,.34,0,.42]),36)
	for r in 4:
		for i in 14-2*r:blob("#C9A24A" if word()=="stars" else "#B4BCCB",Vector3(sin(TAU*(i+.5*r)/(14-2*r))*(.318-.016*r),-.06+.11*r,cos(TAU*(i+.5*r)/(14-2*r))*(.318-.016*r)),Vector3.ONE*.05)
	cord(c(B,"Satin"),ring(.355).map(func(p):return p+v3(0,-.22,0)),.04,true)
	bow(c(B if word()=="dots" else "#E9566B","Satin"),X(v3(.0,-.22,.37)),.34)
	if word()=="stars":
		petal(c("#E9566B","Satin"),X(v3(0,.40),Vector3(-24,0,18)),.16,.32,-.4,.5)
		for i in 5:emb("star",Vector3(sin(i*1.26)*.43,-.35,cos(i*1.26)*.43),.11,Vector3(0,72*i,0))
func f_key()->void:
	lean(Vector3(0,0,-38),func():
		cord(c(A,"Gold" if A=="#EDC062" else "Silver"),[v3(0,.12),v3(0,-.46)],.045)
		for i in 3 if word()=="star" else 2:pad(c(A,"Gold" if A=="#EDC062" else "Silver"),"square",X(v3(.11,-.42+.12*i)),Vector2(.18-.04*(i%2),.075),.04,20,true)
		if word()=="star":
			cord(c(A,"Silver"),edge("star",Vector2(.52,.52)).map(func(p):return p+v3(0,.28)),.045,true)
			emb("croissant",v3(0,.28,.0),.26)
		else:
			for k in [-1.,1.]:cord(c(A,"Gold"),edge("heart",Vector2(.34,.34)).map(func(p):return v3(p.x*cos(k*.7)+k*.19,p.y+.26,0)),.045,true)
			emb("heart",v3(0,.14,.06),.20)
		cord(c(B,"Satin"),ring(.06).map(func(p):return p+v3(0,.06,0)),.03,true)
		bow(c(B,"Satin"),X(v3(0,.05,.06)),.24))
func f_bottle()->void:
	var prof:Array={"round":[0,-.46,.30,-.46,.40,-.24,.34,.02,.13,.18,.12,.32],"tall":[0,-.5,.20,-.5,.22,-.40,.21,.08,.09,.24,.085,.40],"jar":[0,-.46,.32,-.46,.36,-.36,.36,.14,.28,.24,.27,.30],"long":[0,-.5,.24,-.5,.27,-.36,.26,.06,.09,.26,.08,.44]}[word()]
	var go:=func():
		turn(c("#EAF6FF" if word()!="round" else A,"Glass"),v2(prof),36)
		var top:float=prof[-1]
		var r:float=prof[-2]
		if word()=="jar":
			turn(c(B),v2([r+.05,top-.02,r+.06,top+.06,0,top+.10]),32)
			frill(c("#FFF9F2","Satin"),func(t):return Vector3(sin(t*TAU)*(r+.04),top,cos(t*TAU)*(r+.04)),16,.10,.09)
			cord(c("#F0718F","Satin"),ring(r+.05).map(func(p):return p+v3(0,top-.02,0)),.018,true)
		else:turn(c("#C08A55"),v2([r*.8,top-.06,r*1.05,top+.10,0,top+.11]),20)
		match word(1):
			"cloud":
				for i in 7:blob("#FFFFFF" if i%2 else A,Vector3(sin(i*2.4)*.15,-.24+.07*i,cos(i*2.4)*.12),Vector3.ONE*(.24-.012*i),"Fluff")
				grin(v3(0,-.14,.24),.30)
			"letter":
				cord(c("#FFF3D8"),[v3(-.05,-.40),v3(.06,.02)],.09)
				cord(c("#E0455F","Satin"),ring(.10).map(func(p):return p+v3(0,-.18,0)),.02,true)
				for i in 5:blob("#FBE6BC",Vector3(sin(i)*.09,-.46,cos(i)*.09),Vector3(.18,.07,.18))
				emb("shell",v3(0,-.42,.12),.14)
			"crescent","star":
				emb(word(1),v3(0,-.08,.0),.40,Vector3(0,0,-14))
				for i in 9:glow(Vector3(sin(i*2.4)*.22,-.36+.06*i,cos(i*2.4)*.18),.035,"#FFF3A8")
				if word(1)=="star":petal(c("#8FC0F5","Glow"),X(v3(.0,-.14,-.02),Vector3(0,0,-140)),.14,.32,.02,.8)
			"boat":
				put(X(v3(0,-.24,.0),Vector3(0,0,90),.34),func():
					petal(c("#B9743F"),X(v3(-.42,-.2),Vector3(0,0,-90)),.5,.84,.2,.2)
					cord(c("#8A5A3C"),[v3(0,-.2),v3(0,.5)],.03)
					for k in [-1.,1.]:sheet(c("#FFFFFF","Satin"),[[v3(k*.04,-.10),v3(k*.40,-.10)],[v3(k*.04,.44),v3(k*.04,.44)]],false)
					pad(c("#E0455F"),"heart",X(v3(.18,.08,.03)),Vector2(.16,.16),.02))
				blob("#6FB8E0",v3(.13,-.22),Vector3(.18,.46,.36),"Glass")
	if word()=="long":
		put(X(v3(.0,-.02),Vector3(0,0,-90)),go)
		for x in [-.28,.16]:pad(c("#B9743F"),"cloud",X(v3(x,-.30)),Vector2(.24,.14),.12,30,true)
	else:lean(Vector3(0,0,0. if word()!="tall" else 18.),go)
func f_feather()->void:
	var curl:float={"curl":.34,"quill":.10,"long":.16}.get(word(),.12)
	var wide:float={"down":.34,"long":.15,"eye":.24,"curl":.20}.get(word(),.19)
	var line:=smooth([v3(-.16,-.5),v3(-.06,-.18),v3(.02,.14),v3(.02+curl,.48)],8)
	cord(c("#FFF9F0" if word()!="quill" else B),line,[.02,.014,.004])
	for i in range(5,line.size()-1):
		var t:=float(i-5)/(line.size()-6)
		for k in [-1.,1.]:
			petal(c(A if (i+int(k>0))%3 or word()=="quill" else B,"Fluff" if word()=="down" else "Satin"),X(line[i],Vector3(k*8,0,-k*(58-26*t)-curl*70*t)),.055+.03*wide,wide*(.55+1.1*sin(PI*pow(t,.7)))+.04,.10,.4)
	if word()=="eye":
		var p:=v3(.10,.30,.05)
		for s in [[.30,"#EDC062"],[.21,A],[.13,B],[.05,"#FFFFFF"]]:pad(c(s[1],"Satin"),"drop",X(p+v3(0,0,.02*(1.-s[0]*3.))),Vector2(s[0],s[0]*1.2),.02)
	if word()=="quill":cord(c("#3B3A78"),[v3(-.16,-.5),v3(-.20,-.60)],[.02,.012,.003])
	if word()=="plain":emb("bird",v3(-.26,.26,.05),.26)
	if word()=="long":
		for i in 3:cord(c(B),smooth([line[14+i*2]+v3(-.10,-.05,.03),line[14+i*2]+v3(.10,.02,.03)]),.022)
	if word()=="down":grin(v3(-.02,.02,.06),.26)
func f_puff()->void:
	match word():
		"clock":
			cord(c(B),smooth([v3(.06,-.5),v3(-.02,-.2),v3(0,.10)]),.022)
			blob("#C9B48A",v3(0,.12),Vector3.ONE*.12)
			for i in 46:
				var y:=1.-2.*(i+.5)/46.
				var r:=sqrt(1.-y*y)
				var d:=Vector3(sin(i*2.4)*r,y,cos(i*2.4)*r)
				cord(c("#E9E4D8"),[v3(0,.12)+d*.06,v3(0,.12)+d*.31],.004)
				blob(A,v3(0,.12)+d*.33,Vector3.ONE*.075,"Fluff")
		"owl":
			puff_ball(.80,30,A,B)
			for k in [-1.,1.]:
				blob("#FFF6E0",v3(k*.15,.10,.33),Vector3(.26,.26,.14))
				blob("#40302C",v3(k*.15,.10,.40),Vector3(.13,.13,.06),"Shiny")
				blob("#FFFFFF",v3(k*.13,.13,.425),Vector3.ONE*.04)
				petal(c(A,"Fluff"),X(v3(k*.22,.30,.05),Vector3(0,0,-k*22)),.16,.24,.1,.8)
			petal(c("#F2B25C"),X(v3(0,.04,.40),Vector3(170,0,0)),.10,.14,.3,.8)
		"cloud":
			for s in [[0,.02,.50],[-.24,-.08,.38],[.25,-.06,.40],[-.12,.16,.34],[.14,.14,.30],[0,-.14,.36]]:blob(A if s[1]>-.07 else B,v3(s[0],s[1]),Vector3.ONE*s[2],"Fluff")
			grin(v3(0,.0,.25),.44)
			for i in 3:emb("drop",v3(-.18+.18*i,-.40-.05*(i%2),.02),.12)
		"candy":
			for i in 34:
				var t:=i/33.
				blob([A,B][int(t*5.)%2],Vector3(sin(i*.9)*.30*(1.-t*.75),-.24+.68*t,cos(i*.9)*.28*(1.-t*.75)),Vector3.ONE*(.30-.14*t),"Fluff")
			grin(v3(0,-.04,.40),.36)
			cord(c("#FFF9F0"),[v3(0,-.26),v3(0,-.60)],.028)
		"pollen":
			ball(c(B),V,Vector3.ONE*.66,14)
			for i in 40:
				var y:=1.-2.*(i+.5)/40.
				var r:=sqrt(1.-y*y)
				blob(A,Vector3(sin(i*2.4)*r,y,cos(i*2.4)*r)*.36,Vector3.ONE*.10,"Glow")
			grin(v3(0,.02,.40),.38)
			for k in [-1.,1.]:petal(c("#E4F6FF","Glass"),X(v3(k*.30,.20,-.05),Vector3(0,0,-k*50)),.24,.30,.1)
		"wool":
			for i in 7:cord(c(A,"Fluff"),range(16).map(func(j):return v3(sin(i*.9)*.24,cos(i*.9)*.22)+v3(cos(j*.7)*(.15-.008*j),sin(j*.7)*(.15-.008*j),.10-.004*j)),.045)
			ball(c(A,"Fluff"),V,Vector3(.66,.60,.30),12)
			bow(c(B,"Satin"),X(v3(0,.02,.22)),.44)
		"pompom":
			puff_ball(.78,46,A,B)
			for k in [-1.,1.]:cord(c("#FFFFFF","Fluff"),smooth([v3(0,.34),v3(k*.12,.50),v3(k*.26,.46)]),.022)
func puff_ball(size:float,n:int,a:String,b:String)->void:
	ball(c(a,"Fluff"),V,Vector3.ONE*size*.8,14)
	for i in n:
		var y:=1.-2.*(i+.5)/n
		var r:=sqrt(1.-y*y)
		var d:=Vector3(sin(i*2.4)*r,y,cos(i*2.4)*r)
		blob(b if i%4==0 else a,d*size*.40,Vector3.ONE*size*.24,"Fluff")
func f_bell()->void:
	match word():
		"round","jester":
			ball(c(A,"Gold" if word()=="round" else "Shiny"),v3(0,-.06),Vector3(.76,.70,.76),20)
			cord(c(tone(A,-.15),"Gold"),ring(.385).map(func(p):return p+v3(0,-.05,0)),.026,true)
			for k in [-1.,1.]:cord(c("#5A3A2A"),smooth([v3(k*.20,-.16,.31),v3(0,-.26,.32)]),.024)
			blob("#5A3A2A",v3(0,-.28,.30),Vector3(.08,.08,.04))
			cord(c(A if word()=="round" else B,"Gold"),rim(.09).map(func(p):return p+v3(0,.36)),.026,true)
			grin(v3(0,.02,.37),.40)
			if word()=="round":bow(c(B,"Satin"),X(v3(0,.30,.10)),.48)
			else:
				for i in 5:
					var a:=TAU*i/5.
					petal(c([A,B][i%2],"Satin"),X(v3(0,.24,0),Vector3(0,72*i,0))*X(v3(0,0,.05),Vector3(112,0,0)),.24,.46,-.35,1.)
					blob(B,Vector3(sin(a)*.46,.0,cos(a)*.46),Vector3.ONE*.10,"Gold")
		"cow":
			var a:=edge("square",Vector2(.50,.34))
			sheet(c(A,"Gold"),[a.map(func(_p):return v3(0,.24,0)),a.map(func(p):return Vector3(p.x*.7,.24,p.y*.7)),a.map(func(p):return Vector3(p.x,.16,p.y)),a.map(func(p):return Vector3(p.x*1.4,-.34,p.y*1.5))])
			cord(c(B,"Gold"),a.map(func(p):return Vector3(p.x*1.42,-.34,p.y*1.52)),.03,true)
			blob(B,v3(0,-.40),Vector3.ONE*.16,"Gold")
			cord(c(B),smooth([v3(-.16,.24),v3(-.14,.44),v3(.14,.44),v3(.16,.24)]),.035)
			emb("daisy",v3(0,-.06,.24),.30)
		"ship":
			turn(c(A,"Gold"),v2([.44,-.34,.42,-.28,.28,-.10,.22,.16,.12,.26,0,.28]),36)
			for y in [-.20,-.02]:cord(c(B,"Gold"),ring(.36 if y<-.1 else .265).map(func(p):return p+v3(0,y,0)),.014,true)
			blob("#8A6A3A",v3(0,-.38),Vector3.ONE*.15,"Gold")
			cord(c("#F2E2C4"),smooth([v3(0,-.42),v3(.03,-.52),v3(-.03,-.62)]),.022)
			cord(c("#6FA0D0"),smooth([v3(-.20,.44),v3(-.10,.32),v3(.10,.32),v3(.20,.44)]),.03)
			emb("crescent",v3(0,.03,.28),.22)
func f_glove()->void:
	var one:=func(hex:String,trim:String,k:float):
		blob(hex,v3(0,.10),Vector3(.44,.50,.20),"Fluff")
		blob(hex,v3(k*.23,.0),Vector3(.18,.30,.16),"Fluff",Vector3(0,0,-k*42))
		pad(c(hex,"Fluff"),"square",X(v3(0,-.12)),Vector2(.38,.30),.10,30,true)
		for i in 5:cord(c(trim,"Fluff"),[v3(-.16+.08*i,-.38,.08),v3(-.16+.08*i,-.22,.10)],.032)
	if word()=="mitten":
		put(X(v3(0,.02),Vector3(0,0,-10),1.2),func():
			one.call(A,B,1.)
			emb("heart",v3(0,.14,.12),.20)
			snowflake(c(B),X(v3(-.02,-.06,.105)),.10))
	else:
		for k in [-1.,1.]:put(X(v3(k*.25,-.14),Vector3(0,0,k*12),.78),func():
			one.call(A,B,-k)
			emb("star" if k<0 else "snowflake",v3(0,.12,.12),.18))
		cord(c(B),smooth([v3(-.27,-.44,-.02),v3(-.46,.0,-.03),v3(-.30,.44,0),v3(0,.30,.02),v3(.30,.44,0),v3(.46,.0,-.03),v3(.27,-.44,-.02)]),.022)
func f_float()->void:
	if word()=="stripes":
		ball(c(A,"Shiny"),v3(0,-.04),Vector3(.60,.62,.60),18)
		turn(c(B,"Shiny"),v2([.302,-.09,.306,-.04,.302,.01]),36)
		cord(c("#FFFFFF"),[v3(0,.24),v3(0,.48)],.035)
		blob("#FFD35C",v3(0,.50),Vector3.ONE*.10,"Shiny")
		cord(c("#6A5A6A"),[v3(0,-.34),v3(0,-.46)],.02)
		grin(v3(0,.06,.29),.34)
		for i in 2:cord(c("#9BD8F0","Glass"),ring(.40+.09*i).map(func(p):return p+v3(0,-.10,0)),.016,true)
	else:
		ball(c(A,"Shiny"),v3(0,-.12),Vector3(.72,.68,.72),18)
		for k in 3:cord(c([B,"#FF9FBE","#FFE08A"][k],"Shiny"),range(20).map(func(i):
			var t=(i+1)/21.
			var a=t*3.+k*2.1
			return v3(0,-.12)+Vector3(sin(PI*t)*sin(a)*.365,cos(PI*t)*.345,sin(PI*t)*cos(a)*.365)),.022)
		blob(A,v3(0,.24),Vector3(.12,.10,.12))
		cord(c("#FFFFFF"),smooth([v3(0,.26),v3(.10,.40),v3(-.08,.46),v3(0,.56)]),.016)
		cord(c("#FF9FBE"),rim(.08).map(func(p):return p+v3(0,.60)),.022,true)
func f_hat()->void:
	if word()=="straw":
		put(X(v3(0,-.14),Vector3(20,0,0)),func():
			for i in 9:cord(c(A if i%2 else "#E9C870"),ring(.48-.028*i).map(func(p):return p+v3(0,.012*sin(atan2(p.x,p.z)*3.)+.006*i,0)),.020,true)
			for i in 8:cord(c(A if i%2 else "#E9C870"),ring(.26*sqrt(1.-pow(i/8.5,2.))).map(func(p):return p+v3(0,.05+.036*i,0)),.024,true)
			ball(c(A),v3(0,.06),Vector3(.50,.56,.50),12)
			cord(c(B,"Satin"),ring(.275).map(func(p):return p+v3(0,.08,0)),.04,true)
			bow(c(B,"Satin"),X(v3(.14,.09,.26),Vector3(0,26,0)),.36)
			emb("daisy",v3(-.14,.10,.27),.18,Vector3(0,-26,0)))
	else:
		put(X(v3(0,-.10),Vector3(14,0,-8)),func():
			turn(c(A,"Satin"),v2([.24,.0,.24,-.36,0,-.36]).map(func(p):return p+Vector2(0,.30)),32)
			turn(c(A,"Satin"),v2([.24,.28,.42,.27,.44,.31,.24,.32]),36)
			cord(c(B,"Satin"),ring(.25).map(func(p):return p+v3(0,.20,0)),.04,true)
			for k in [-1.,1.]:
				petal(c("#FFFFFF","Fluff"),X(v3(k*.08,.30,.0),Vector3(0,0,-k*10)),.14,.38,.05,.2)
				petal(c("#FFB3C6","Satin"),X(v3(k*.08,.32,.02),Vector3(0,0,-k*10)),.07,.28,.05,.2)
			ball(c("#FFFFFF","Fluff"),v3(0,.34,.04),Vector3(.34,.26,.28),12)
			grin(v3(0,.36,.17),.24))
func f_fan()->void:
	if word()=="one":
		for i in 11:
			var a:=-62.+12.4*i
			put(X(v3(0,-.36),Vector3(0,0,-a)),func():
				sheet(c(A if i%2 else "#FBEDE0","Satin"),[[v3(-.045,.26,.012*(i%2)),v3(.045,.26,.012*((i+1)%2))],[v3(-.09,.80,.03*(i%2)),v3(.09,.80,.03*((i+1)%2))]],false)
				cord(c("#A9744A"),[v3(0,0),v3(0,.79,.015)],[.016,.012,.008]))
		emb("blossom",v3(-.18,.18,.07),.22)
		emb("blossom",v3(.06,.28,.07),.16)
		cord(c("#6A4A3F"),smooth([v3(-.36,.04,.05),v3(-.10,.16,.05),v3(.20,.20,.05),v3(.36,.12,.05)]),.012)
		for i in 5:cord(c(B,"Satin"),smooth([v3(0,-.36,.02),v3(-.06+.03*i,-.52,.02)]),.012)
	else:
		put(X(v3(0,.08)),func():
			cut("round",A,Vector2(.80,.74),.04,"Satin")
			cord(c("#C98F62"),edge("round",Vector2(.82,.76)),.022,true)
			emb("goldfish",v3(-.08,.06,.07),.36)
			for i in 3:cord(c(B),rim(.07+.05*i,24).slice(0,10).map(func(p):return p+v3(.16,-.20,.045)),.010))
		cord(c("#C98F62"),[v3(0,-.26),v3(0,-.62)],.035)
		cord(c(B,"Satin"),smooth([v3(0,-.56),v3(.12,-.60),v3(.14,-.72)]),.018)
func f_baton()->void:
	lean(Vector3(0,0,-34),func():
		cord(c(A),[v3(0,-.5),v3(0,.26)],[.045,.035,.03])
		if word()=="star":
			ball(c("#FFF6E8","Shiny"),v3(0,.32),Vector3(.18,.26,.18),12)
			for i in 6:cord(c(B if i%2 else "#FFFFFF"),ring(.05).map(func(p):return p+v3(0,-.42+.05*i,0)),.026,true)
			emb("star",v3(0,.02,.07),.24)
		else:
			for i in 26:
				var y:=1.-2.*(i+.5)/26.
				var r:=sqrt(1.-y*y)
				var d:=Vector3(sin(i*2.4)*r,y,cos(i*2.4)*r)
				cord(c(B,"Glow"),[v3(0,.28),v3(0,.28)+d*(.16+.08*(i%3))],[.012,.008,.003])
				if i%3==0:star(c(["#FFF3A8","#FF9FBE","#8FD6E8"][i/3%3],"Glow"),X(v3(0,.28)+d*.33),.09))

# --- one of a kind --------------------------------------------------------------------
func f_m()->void:charm(word(),V,.96)
func f_block()->void:
	put(X(V,Vector3(18,-30,0)),func():
		for s in 3:
			put(X(V,[V,Vector3(0,90,0),Vector3(-90,0,0)][s]),func():
				cut("square",A,Vector2(.70,.70),.02,"Soft",.33)
				cord(c([B,"#8FC0F5","#9BDDAE"][s]),edge("square",Vector2(.62,.62),.35),.03,true)
				if s==0:cord(c(B,"Shiny"),[v3(-.17,-.17,.37),v3(-.15,.17,.37),v3(0,-.04,.38),v3(.15,.17,.37),v3(.17,-.17,.37)],.045)
				else:emb(["heart","star"][s-1],v3(0,0,.40),.36))
		for k in [-1.,1.]:cut("square",A,Vector2(.70,.70),.02,"Soft",-.33))
func f_jigsaw()->void:
	put(X(V,Vector3(0,-16,-12)),func():
		cut("square",A,Vector2(.62,.62),.07)
		for s in [[0,.38],[.38,0]]:blob(A,v3(s[0],s[1]),Vector3(.24,.24,.13))
		for s in [[0,-.27],[-.27,0]]:blob("#5C7FB8",v3(s[0],s[1],.05),Vector3(.18,.18,.05))
		emb("cloud",v3(-.04,.05,.10),.36)
		emb("bird",v3(.14,-.16,.10),.18))
func f_spring()->void:
	cord(c(A,"Silver"),range(90).map(func(i):return Vector3(sin(i*.42)*(.28-.0008*i),-.44+.0072*i,cos(i*.42)*(.28-.0008*i))),.035)
	ball(c("#FFE0C9"),v3(0,.34),Vector3(.38,.34,.36),14)
	grin(v3(0,.33,.18),.36)
	for i in 3:
		petal(c([B,"#8FC0F5","#FFD35C"][i],"Satin"),X(v3((i-1)*.10,.44),Vector3(0,0,-40*(i-1))),.18,.28,.1,.9)
		blob("#EDC062",X(v3((i-1)*.10,.44),Vector3(0,0,-40*(i-1)))*v3(0,.29,.03),Vector3.ONE*.07,"Gold")
func f_drum()->void:
	turn(c(A,"Shiny"),v2([.40,-.26,.41,.20]),36)
	for y in [-.26,.20]:cord(c(B,"Gold"),ring(.41).map(func(p):return p+v3(0,y,0)),.04,true)
	turn(c("#FFF9F0"),v2([.40,.22,.2,.235,0,.235]),32)
	for i in 10:cord(c("#FFFFFF"),[Vector3(sin(TAU*i/10.)*.42,-.24,cos(TAU*i/10.)*.42),Vector3(sin(TAU*(i+.5)/10.)*.42,.18,cos(TAU*(i+.5)/10.)*.42),Vector3(sin(TAU*(i+1)/10.)*.42,-.24,cos(TAU*(i+1)/10.)*.42)],.014)
	for k in [-1.,1.]:
		cord(c("#C98F62"),[v3(k*.34,.52,.10),v3(k*-.06,.27,.04)],.022)
		blob("#FFF3CF",v3(k*-.06,.27,.04),Vector3.ONE*.09,"Shiny")
	bow(c("#8FC0F5","Satin"),X(v3(0,-.02,.44)),.34)
func f_domino()->void:
	put(X(V,Vector3(0,-20,12)),func():
		cut("square",A,Vector2(.52,.96),.12,"Shiny")
		cord(c("#D8CFC4"),[v3(-.18,0,.115),v3(.18,0,.115)],.014)
		for s in [[-.10,.34],[.10,.14],[-.10,-.12],[0,-.24],[.10,-.36]]:emb("heart",v3(s[0],s[1],.13),.13))
func f_yoyo()->void:
	put(X(v3(0,-.10),Vector3(0,-34,0)),func():
		for z in [-.10,.10]:ball(c(A,"Candy"),v3(0,0,z),Vector3(.72,.72,.24),18)
		cord(c("#FFFFFF"),rim(.12),.05,true)
		emb("crescent",v3(0,0,.24),.38)
		for i in 5:star(c(B,"Glow"),X(v3(sin(i*1.26)*.27,cos(i*1.26)*.27,.19)),.07))
	cord(c("#FFF9F0"),smooth([v3(.0,.0),v3(.14,.30),v3(.02,.42),v3(.12,.56)]),.014)
	cord(c("#FFF9F0"),rim(.06).map(func(p):return p+v3(.14,.62)),.014,true)
func f_top()->void:
	lean(Vector3(0,0,12),func():
		turn(c(A,"Candy"),v2([0,-.46,.06,-.36,.34,-.06,.44,.06,.40,.14,.14,.20,.05,.22,.05,.40,0,.42]),40)
		for i in 3:cord(c([B,"#FFE08A","#FFFFFF"][i],"Shiny"),ring([.20,.32,.445][i]).map(func(p):return p+v3(0,[-.21,-.08,.06][i],0)),.026,true)
		for i in 8:emb("heart" if i%2 else "star",Vector3(sin(TAU*i/8.)*.31,.17,cos(TAU*i/8.)*.31),.11,Vector3(-74,45*i,0))
		blob("#EDC062",v3(0,.44),Vector3.ONE*.12,"Gold"))
func f_crown()->void:
	put(X(v3(0,-.18),Vector3(14,0,0)),func():
		var low:=ring(.40,60)
		sheet(c(A),[low.map(func(p):return p+v3(0,-.12,0)),low.map(func(p):return p*1.06+v3(0,.10+.34*absf(fposmod(atan2(p.x,p.z)/TAU*6.,1.)-.5)*2.,0))])
		for i in 6:
			var a:=TAU*i/6.
			blob("#FFFFFF",Vector3(sin(a)*.43,.46,cos(a)*.43),Vector3.ONE*.09,"Fluff")
			emb("heart" if i%2 else "star",Vector3(sin(a)*.42,.06,cos(a)*.42),.17,Vector3(0,60*i,0))
		cord(c(B,"Satin"),ring(.41).map(func(p):return p+v3(0,-.10,0)),.032,true))
func f_swatch()->void:
	for i in 6:
		var p:=v3(-.22+.22*(i%3)*1.05,.20-.36*(i/3))
		var hex:String=[A,B,"#FFE08A","#C9A2E8","#9BDDAE","#FFB59A"][i]
		pad(c(hex,["Satin","Velvet","Fluff"][i%3]),"scallop",X(p+v3(0,0,.02*(i%2)),Vector3(0,0,8*(i%2)-4)),Vector2(.36,.42),.05,40,true)
		emb(["heart","star","daisy","drop","bow","crescent"][i] if i!=4 else "blossom",p+v3(0,0,.09),.15)
	cord(c("#EDC062","Gold"),rim(.09).map(func(p):return p+v3(0,.48)),.022,true)
	cord(c("#FFFFFF"),[v3(-.36,.02,.06),v3(.36,.02,.06)],.018)
func f_slipper()->void:
	put(X(v3(0,.04),Vector3(6,28,0)),func():
		# A pointed toe, an open top and one high heel.
		var rows:=[]
		for i in 21:
			var t:=i/20.
			var base:=lerpf(.12,-.30,smoothstep(.05,.62,t))
			var wide:=(.085+.075*sin(PI*pow(t,.9)))*(1. if t<.86 else sqrt(maxf(.0,1.-pow((t-.86)/.14,2.))))
			var high:=lerpf(.26,.06,smoothstep(.0,.40,t))+.12*smoothstep(.52,.68,t)-.14*smoothstep(.74,1.,t)
			rows.append(PackedVector3Array(range(13).map(func(j):
				var a=PI*j/12.
				var over:=.45*smoothstep(.55,.66,t)
				return Vector3(-.44+.92*t,base+sin(a)*0.+(high*pow(absf(cos(a)),.6)*(1.-over)+over*high),-cos(a)*wide*(1.-over*.0))if j in [0,12] else Vector3(-.44+.92*t,base+high*pow(absf(cos(a)),2.2),-cos(a)*wide))))
		sheet(c(A,"Glass"),rows,false)
		sheet(c(B,"Glass"),rows.slice(12,21).map(func(r):return [r[0],Vector3(r[0]).lerp(r[12],.5)+v3(0,.035),r[12]]),false)
		for k in [0,12]:cord(c("#FFFFFF","Glow"),rows.slice(0,13).map(func(r):return r[k]),.012)
		cord(c("#FFFFFF","Glow"),[v3(-.40,.12),v3(-.36,-.12),v3(-.37,-.32)],[.05,.026,.022])
		emb("rose",v3(.17,-.10,.04),.24,Vector3(-20,0,0))
		for k in [-1.,1.]:petal(c("#8FC0F5","Satin"),X(v3(.17,-.10,.02),Vector3(0,0,k*70)),.12,.20,.1,.6))
	for i in 5:star(c("#FFFFFF","Glow"),X(v3(sin(i*2.4)*.44,cos(i*2.4)*.38,.1)),.10)
func f_cameo()->void:
	cut("round",A,Vector2(.70,.88),.09,"Satin")
	cord(c(B,"Gold"),edge("round",Vector2(.76,.94)),.05,true)
	beads(c("#FFFDF8","Pearl"),edge("round",Vector2(.84,1.02)),26,.055)
	put(X(v3(.0,-.04,.10)),func():
		blob("#FFFDF8",v3(0,.02),Vector3(.30,.30,.10),"Porcelain")
		blob("#FFFDF8",v3(.0,-.22),Vector3(.34,.22,.09),"Porcelain")
		for s in [6,-22]:petal(c("#FFFDF8","Porcelain"),X(v3(.03,.12),Vector3(0,0,s)),.12,.30,.05,.3)
		blob("#FFFDF8",v3(-.13,.0),Vector3(.12,.10,.08),"Porcelain")
		beads(c(B,"Gold"),smooth([v3(-.10,-.12,.05),v3(0,-.15,.06),v3(.11,-.11,.05)]),6,.03))
func f_glasses()->void:
	for k in [-1.,1.]:
		cord(c(A,"Gold"),rim(.19).map(func(p):return p+v3(k*.25,0)),.032,true)
		pad(c(B,"Glass"),"round",X(v3(k*.25,0)),Vector2(.36,.36),.03)
		cord(c("#FFFFFF","Glow"),[v3(k*.25-.09,.02,.035),v3(k*.25+.02,.11,.035)],.014)
		cord(c(A,"Gold"),smooth([v3(k*.44,.05),v3(k*.46,.08,-.30),v3(k*.44,-.06,-.42)]),.02)
		emb("heart",v3(k*.44,.07,.03),.10)
	cord(c(A,"Gold"),smooth([v3(-.07,.05),v3(0,.10,.02),v3(.07,.05)]),.028)
	cord(c("#F28BA6","Satin"),smooth([v3(-.44,-.06,-.42),v3(-.2,-.34,-.30),v3(.2,-.34,-.30),v3(.44,-.06,-.42)]),.014)
func f_hourglass()->void:
	turn(c("#EAF6FF","Glass"),v2([.27,-.36,.29,-.22,.05,0,.29,.22,.27,.36]),32)
	for y in [-.42,.42]:
		turn(c(A,"Gold"),v2([0,-.05,.34,-.05,.37,0,.34,.05,0,.05]).map(func(p):return p+Vector2(0,y)),36)
	circle(3,.32,0,func(_i,p,_a):cord(c(A,"Gold"),[p+v3(0,-.40,0),p+v3(0,.40,0)],.024))
	turn(c(B,"Glow"),v2([.26,-.36,.22,-.27,.05,-.18,0,-.17]),24)
	turn(c(B,"Glow"),v2([0,.03,.05,.05,.18,.16,0,.17]),24)
	cord(c(B,"Glow"),[v3(0,.04),v3(0,-.2)],.010)
	emb("star",v3(0,.52),.22)
func f_whistle()->void:
	lean(Vector3(0,-14,10),func():
		cord(c(A,"Gold"),rim(.22,40),.0+.12,true)
		for z in [-.11,.11]:ball(c(A,"Gold"),v3(0,0,z),Vector3(.50,.50,.05),16)
		pad(c(A,"Gold"),"square",X(v3(.26,.21)),Vector2(.60,.20),.11,30,true)
		pad(c("#5A4438"),"square",X(v3(.08,.30)),Vector2(.13,.06),.09)
		emb("rocket",v3(0,-.02,.17),.30)
		cord(c(A,"Gold"),rim(.07).map(func(p):return p+v3(-.32,.06)),.022,true)
		cord(c(B,"Satin"),smooth([v3(-.36,.04),v3(-.50,-.20),v3(-.30,-.44),v3(.10,-.42),v3(.34,-.50)]),.03))
func f_nail()->void:
	lean(Vector3(0,0,-30),func():
		turn(c(A,"Gold"),v2([0,-.52,.05,-.38,.075,-.2,.08,.26]),14)
		turn(c(A,"Gold"),v2([.08,.26,.21,.28,.24,.35,.18,.42,0,.44]),24)
		emb("star",v3(0,.36,.21),.16)
		for i in 3:cord(c(B),smooth([v3(-.05,-.20+.15*i,.07),v3(0,-.17+.15*i,.085),v3(.05,-.20+.15*i,.07)]),.010)
		ribbon(c("#F0718F","Satin"),smooth([v3(.08,.18,.03),v3(.26,.10,.05),v3(.22,-.08,.03),v3(.36,-.18,.03)]),.08))
func f_watch()->void:
	put(X(v3(0,-.08)),func():
		cut("round",A,Vector2(.80,.80),.13,"Gold")
		blob(B,v3(0,0,.09),Vector3(.64,.64,.10),"Porcelain")
		for i in 12:blob("#F0718F" if i%3==0 else "#B9A9C9",v3(sin(TAU*i/12.)*.26,cos(TAU*i/12.)*.26,.135),Vector3.ONE*(.045 if i%3==0 else .028))
		emb("bunny",v3(0,-.04,.15),.26)
		cord(c("#5A3440"),[v3(0,0,.21),v3(-.10,-.17,.17)],.016)
		cord(c("#5A3440"),[v3(0,0,.21),v3(0,-.22,.17)],.012))
	blob(A,v3(0,.36),Vector3(.14,.12,.12),"Gold")
	for i in 7:cord(c(A,"Gold"),rim(.045,14).map(func(p):return p+v3(.05*i,.46+.02*sin(i*1.2),.02*(i%2))),.012,true)
func f_gear()->void:
	for i in 9:put(X(V,Vector3(0,0,40*i)),func():pad(c(A,"Fluff"),"square",X(v3(0,.38)),Vector2(.20,.22),.13,24,true))
	cord(c(A,"Fluff"),rim(.26),.13,true)
	cord(c(B,"Satin"),rim(.14).map(func(p):return p+v3(0,0,.07)),.03,true)
	for i in 9:emb("heart",X(V,Vector3(0,0,40*i+20))*v3(0,.27,.13),.08)
	grin(v3(0,-.27,.135),.28)
func f_crayon()->void:
	lean(Vector3(0,0,-32),func():
		turn(c(A),v2([0,-.44,.19,-.42,.19,.20,.17,.24,.09,.40,.05,.46,0,.46]),28)
		turn(c(B,"Satin"),v2([.20,-.30,.202,.10]),30)
		for y in [-.26,.06]:cord(c(A),ring(.203).map(func(p):return p+v3(0,y,0)),.012,true)
		emb("heart",v3(0,-.10,.21),.18))
	cord(c(A),smooth([v3(.30,.36,.0),v3(.42,.24),v3(.30,.14),v3(.44,.02),v3(.34,-.10)]),.03)
func f_flag()->void:
	cord(c("#C98F62"),[v3(-.30,-.52),v3(-.30,.50)],.028)
	blob("#EDC062",v3(-.30,.52),Vector3.ONE*.10,"Gold")
	var rows:=[]
	for i in 9:
		var t:=i/8.
		rows.append([v3(-.29+.72*t,.46-.16*t,.07*sin(t*6.)),v3(-.29+.72*t,.0+.16*t-.0,.07*sin(t*6.))])
	sheet(c(A,"Satin"),rows,false)
	emb("heart",v3(-.04,.22,.09),.24)
	for i in 5:blob("#FBE6BC",v3(-.30+.09*sin(i*2.),-.50,.09*cos(i*2.)),Vector3(.26,.12,.22),"Fluff")
	emb("shell",v3(-.14,-.44,.12),.18)
func f_globe()->void:
	turn(c(B),v2([0,-.5,.34,-.5,.36,-.44,.28,-.32,.27,-.28]),32)
	ball(c(A,"Glass"),v3(0,.06),Vector3.ONE*.80,20)
	blob("#FFFFFF",v3(0,-.20),Vector3(.58,.20,.58),"Fluff")
	put(X(v3(.04,-.12,.04),Vector3(0,-14,0)),func():
		cut("square","#F7B8C8",Vector2(.22,.20),.09)
		put(X(v3(0,.12)),func():pad(c("#E9566B"),"drop",X(v3(0,.02)),Vector2(.44,.20),.12,30,true))
		blob("#FFE58A",v3(0,.0,.09),Vector3(.07,.08,.02),"Glow"))
	for i in 3:turn(c("#6FAE82"),v2([.11-.03*i,-.14+.10*i,0,.02+.10*i]).map(func(p):return p),16)
	put(X(v3(-.20,0,-.02)),func():
		for i in 3:turn(c("#6FAE82"),v2([.12-.03*i,-.14+.09*i,0,.0+.10*i]),16))
	for i in 14:blob("#FFFFFF",Vector3(sin(i*2.4)*.28,-.06+.028*i,cos(i*2.4)*.20),Vector3.ONE*.03,"Glow")
	bow(c("#E9566B","Satin"),X(v3(0,-.38,.32)),.24)
func f_skate()->void:
	blob(A,v3(-.10,.16),Vector3(.32,.56,.28),"Satin")
	blob(A,v3(.08,-.08),Vector3(.62,.28,.28),"Satin")
	fluff(c("#FFFFFF","Fluff"),ring(.16,16).map(func(p):return p+v3(-.10,.42,0)),.12)
	for i in 4:cord(c("#F0718F"),smooth([v3(.03,.30-.09*i,.10),v3(.09,.27-.09*i,.0),v3(.03,.30-.09*i,-.10)]),.014)
	bow(c("#F0718F","Satin"),X(v3(.10,.30,.06),Vector3(0,30,0)),.26)
	for x in [-.12,.20]:cord(c(B,"Silver"),[v3(x,-.20),v3(x,-.36)],.03)
	cord(c(B,"Silver"),smooth([v3(-.32,-.36),v3(.1,-.37),v3(.36,-.36),v3(.46,-.26),v3(.40,-.20)]),.028)
	emb("snowflake",v3(-.10,.12,.16),.20)
func f_horseshoe()->void:
	cord(c(A,"Silver"),smooth([v3(-.26,-.42),v3(-.38,-.04),v3(-.24,.34),v3(0,.44),v3(.24,.34),v3(.38,-.04),v3(.26,-.42)]),[.075,.10,.075],false)
	for i in 6:blob("#6A6A7A",[v3(-.32,-.18,.08),v3(-.32,.08,.09),v3(-.18,.33,.09),v3(.18,.33,.09),v3(.32,.08,.09),v3(.32,-.18,.08)][i],Vector3(.05,.05,.03))
	emb("daisy",v3(0,.42,.12),.30)
	emb("blossom",v3(-.22,.34,.12),.20)
	emb("rose",v3(.22,.34,.12),.20)
	bow(c(B,"Satin"),X(v3(0,-.02,.02)),.46)
func f_doll()->void:
	turn(c(A),v2([.0,-.46,.32,-.44,.24,-.20,.09,.06,.07,.10]),30,9,.10)
	ball(c("#FBE6BC"),v3(0,.24),Vector3(.30,.30,.28),14)
	grin(v3(0,.23,.14),.28)
	for k in [-1.,1.]:
		cord(c(A),smooth([v3(k*.06,.06),v3(k*.24,.0,.04),v3(k*.30,-.10,.08)]),.035)
		cord(c("#E9C069"),smooth([v3(k*.12,.30),v3(k*.22,.16,.02),v3(k*.20,.02,.05)]),.045)
	for i in 6:petal(c("#8FBF6A"),X(v3(0,.32),Vector3(0,60*i,0))*X(V,Vector3(56,0,0)),.14,.24,-.5,.6)
	cord(c(B,"Satin"),ring(.12).map(func(p):return p+v3(0,.02,0)),.03,true)
	bow(c(B,"Satin"),X(v3(0,.02,.13)),.26)
	emb("heart",v3(0,-.24,.27),.12)
func f_flute()->void:
	lean(Vector3(0,0,-52),func():
		turn(c(A,"Shiny"),v2([.0,-.55,.075,-.55,.08,.55,.0,.55]),20)
		for y in [-.36,-.02,.32]:cord(c("#7FA84F"),ring(.082).map(func(p):return p+v3(0,y,0)),.018,true)
		for i in 5:blob("#4A3A2A",v3(0,-.30+.11*i,.078),Vector3(.045,.055,.02))
		cord(c(B),ring(.088).map(func(p):return p+v3(0,.42,0)),.026,true)
		for i in 5:cord(c("#E0455F","Satin"),smooth([v3(.08,.42),v3(.16,.36+.02*i),v3(.26+.02*i,.34)]),.012))
	emb("note",v3(-.26,.30,.05),.26)
	emb("note",v3(.32,-.22,.05),.18)
func f_bucket()->void:
	turn(c(A),v2([0,-.40,.29,-.40,.36,.16,.33,.16,.27,-.02,0,-.02]),36)
	for i in 14:cord(c("#B98A58"),[Vector3(sin(TAU*i/14.)*.292,-.39,cos(TAU*i/14.)*.292),Vector3(sin(TAU*i/14.)*.36,.15,cos(TAU*i/14.)*.36)],.008)
	for y in [-.28,.04]:cord(c("#EDC062","Gold"),ring(.306 if y<0 else .347).map(func(p):return p+v3(0,y,0)),.024,true)
	blob(B,v3(0,.10),Vector3(.64,.12,.64),"Glass")
	cord(c("#C99A6B"),smooth([v3(-.35,.12),v3(-.26,.46),v3(.26,.46),v3(.35,.12)]),.024)
	emb("duck",v3(.02,.24,.04),.32)
	grin(v3(0,-.12,.33),.34)
func f_flame()->void:
	for s in [[.80,A,0.],[.56,"#FFD35C",.05],[.34,B,.09]]:pad(c(s[1],"Glow"),"drop",X(v3(0,-.34+s[0]*.42,s[2])),Vector2(s[0]*.95,s[0]*1.1),.16*s[0]+.04,36,true)
	for k in [-1.,1.]:petal(c(A,"Glow"),X(v3(k*.20,-.10),Vector3(0,0,-k*26)),.18,.40,.1,.9)
	grin(v3(0,-.14,.22),.34)
	for i in 4:glow(v3(sin(i*2.)*.34,.30+.07*i,.05),.05)
func f_mask()->void:
	pad(c(A,"Porcelain"),"heart",X(v3(0,-.08),V),Vector2(.94,.86),.16,40,true)
	for k in [-1.,1.]:
		petal(c(A,"Porcelain"),X(v3(k*.26,.16),Vector3(0,0,-k*16)),.28,.36,.1,.8)
		petal(c(B,"Satin"),X(v3(k*.26,.19,.03),Vector3(0,0,-k*16)),.15,.25,.1,.8)
		cord(c("#40302C"),smooth([v3(k*.12,-.04,.17),v3(k*.20,.03,.17),v3(k*.30,.0,.15)]),[.012,.026,.010])
		for i in 2:cord(c(B),smooth([v3(k*.18,-.16-.06*i,.17),v3(k*.30,-.15-.06*i,.13)]),[.02,.014,.004])
		cord(c(B,"Satin"),smooth([v3(k*.42,.0),v3(k*.52,-.2),v3(k*.46,-.5)]),.022)
		blob("#EDC062",v3(k*.46,-.52),Vector3.ONE*.09,"Gold")
	blob("#40302C",v3(0,-.24,.17),Vector3(.09,.06,.05),"Shiny")
	pad(c(B,"Satin"),"flower",X(v3(0,.12,.15)),Vector2(.17,.17),.03)
func f_paw()->void:
	cord(c(A,"Porcelain"),smooth([v3(.04,-.5),v3(-.02,-.2),v3(0,.08)]),[.15,.15,.18])
	ball(c(A,"Porcelain"),v3(0,.20),Vector3(.52,.46,.40),16)
	blob(B,v3(0,.14,.18),Vector3(.20,.16,.08),"Velvet")
	for i in 3:blob(B,v3(-.14+.14*i,.31-.03*absf(i-1.),.17),Vector3(.10,.11,.07),"Velvet")
	cord(c("#E0455F","Satin"),ring(.16).map(func(p):return p+v3(0,-.22,0)),.045,true)
	blob("#EDC062",v3(0,-.26,.18),Vector3.ONE*.14,"Gold")
	cord(c("#8A6A3A"),[v3(-.05,-.27,.25),v3(.05,-.27,.25)],.012)
func f_lamp()->void:
	ball(c(A,"Glow"),v3(0,.14),Vector3(.62,.64,.62),18)
	turn(c(B,"Gold"),v2([.19,-.14,.20,-.20,.19,-.36,.10,-.46,0,-.48]),24)
	for i in 3:cord(c("#C9A24A","Gold"),ring(.20).map(func(p):return p+v3(0,-.20-.07*i,.0)),.020,true)
	cord(c("#FFFFFF","Glow"),smooth([v3(-.08,-.10,.10),v3(-.10,.10,.30),v3(0,.0,.32),v3(.10,.10,.30),v3(.08,-.10,.10)]),.016)
	grin(v3(0,.22,.30),.36)
	for i in [0,1,2,3,5,6,7]:cord(c(A,"Glow"),[v3(sin(TAU*i/8.)*.38,.14+cos(TAU*i/8.)*.38),v3(sin(TAU*i/8.)*.48,.14+cos(TAU*i/8.)*.48)],.018)
func f_confetti()->void:
	for i in 40:
		var r:=.075*sqrt(i)
		pad(c([A,B,"#FF9FBE","#9BDDAE","#C9A2E8"][i%5],"Satin"),["square","heart","star","round"][i%4],X(Vector3(sin(i*2.4)*r,-.36+.30*maxf(0.,1.-r*2.2)+.02*(i%4),cos(i*2.4)*r*.8),Vector3(-60+25*(i%5),i*47,i*31)),Vector2(.17,.13),.02,20,true)
	emb("popcorn",v3(0,.18),.44)
func f_record()->void:
	cut("round",A,Vector2(.94,.94),.04,"Shiny")
	for i in 5:cord(c("#5C6FA8","Shiny"),rim(.24+.045*i).map(func(p):return p+v3(0,0,.037-.004*i)),.007,true)
	blob(B,v3(0,0,.035),Vector3(.38,.38,.05),"Satin")
	emb("whale",v3(0,0,.09),.30)
	cord(c("#FFFFFF","Glow"),rim(.36,60).slice(48,56).map(func(p):return p+v3(0,0,.045)),[.004,.016,.004])
	emb("note",v3(.36,.36,.10),.24)
func f_chest()->void:
	put(X(v3(0,-.14),Vector3(10,-22,0)),func():
		var a:=edge("square",Vector2(.80,.50))
		sheet(c(A),[a.map(func(_p):return v3(0,-.26,0)),a.map(func(p):return Vector3(p.x,-.26,p.y)),a.map(func(p):return Vector3(p.x,.06,p.y))])
		for i in 16:blob(["#FFD35C","#F0718F","#8FC0F5","#9BDDAE"][i%4],Vector3(sin(i*2.4)*.08*sqrt(i),.10+.02*(i%3),cos(i*2.4)*.045*sqrt(i)),Vector3.ONE*(.12 if i%4 else .15),"Gold" if i%4==0 else "Shiny")
		put(X(v3(0,.08,-.24),Vector3(-58,0,0)),func():
			for r in 9:cord(c(A if r%2 else "#C98A52"),range(12).map(func(i):return Vector3(-.38+.069*i,sin(PI*r/8.)*.16,.24-cos(PI*r/8.)*.24)),.035))
		for x in [-.28,.28]:cord(c(B,"Gold"),[Vector3(x,-.24,.25),Vector3(x,.06,.26)],.03)
		cord(c(B,"Gold"),a.map(func(p):return Vector3(p.x*1.02,.05,p.y*1.02)),.026,true)
		blob(B,v3(0,-.06,.27),Vector3(.16,.18,.06),"Gold")
		blob("#5A3A2A",v3(0,-.07,.305),Vector3(.04,.07,.02)))
	for i in 4:blob("#DDF6FF",v3(.10+.06*i,.26+.09*i,.05),Vector3.ONE*(.09-.012*i),"Glass")
