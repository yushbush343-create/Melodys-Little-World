extends "res://scripts/atelier_tailor.gd"
## Shapes food, plants and fish with the sewing kit. Metres, standing on y=0,
## front toward +Z. Colours are named where they are used.
const Things := preload("res://play/things.gd")
const CREAM := "#FFF7E8"
const GOLD := "#E9A24C"
const V := Vector3.ZERO
const Motifs := preload("res://scripts/atelier_motifs.gd")
var unit := 1. # metres in one step of this tailor

func make(kind:String,id:String)->Node3D:
	start({"Strawberry":"#EE4F68","Seeds":"#FFE39A","Leaves":"#6FAE62","Candy swirl":"#F28BA6","Candy white":"#FFF9F2"})
	on("Stand")
	match kind:
		"dish":call(id)
		"fish":fish(Things.FISH[id])
		"crop":crop(id)
		"sprout":sprout(int(id))
		"thing","icon","toy","tool":call(kind+"_"+id)
	finish()
	for m in piece.find_children("*","MeshInstance3D",true,false):m.layers=1
	return piece

## One of Melody's little motifs, sewn into this piece.
func charm(id:String,p:Vector3,size:float,spin:=V,thick:=1.)->void:
	var m:=Motifs.new()
	for part in Motifs.PAINT:
		if not cloth.has(part):cloth[part]=_material(part,Color(Motifs.PAINT[part]))
	m.piece=piece
	m.node=node
	m.cloth=cloth
	m._geo=_geo
	m.at=at*Transform3D(Basis.from_scale(Vector3.ONE/unit),V)
	m.motif(id,X(p*unit,spin),size*unit,thick)

## Names a colour once, then hands its part name to the kit.
func c(hex:String,surface:="Soft")->String:
	var part:=surface+" "+hex
	if not cloth.has(part):cloth[part]=_material(part,Color(hex))
	return part

func v2(a:Array)->Array:
	var out:=[]
	for i in range(0,a.size(),2):out.append(Vector2(a[i],a[i+1]))
	return out

func lathe(hex:String,a:Array,surface:="Soft",folds:=0,ripple:=0.)->void:turn(c(hex,surface),v2(a),36,folds,ripple)
func blob(hex:String,p:Vector3,s:Vector3,surface:="Soft",spin:=V)->void:ball(c(hex,surface),p,s,10,spin)
func flat(shape:String,hex:String,x:Transform3D,size:Vector2,puff_:float,surface:="Soft")->void:pad(c(hex,surface),shape,x,size,puff_)
func up(p:Vector3,spin:=0.)->Transform3D:return X(p,Vector3(-90,0,0))*X(V,Vector3(0,0,spin))

# Two shiny eyes, a smile and warm cheeks.
func smile(p:Vector3,s:float,ink:="#5A3440")->void:
	for k in [-1.,1.]:
		blob(ink,p+Vector3(k*.30,0,0)*s,Vector3(.13,.17,.08)*s,"Shiny")
		blob("#FFFFFF",p+Vector3(k*.30+.03,.045,.035)*s,Vector3(.045,.05,.03)*s)
		blob("#F79AA8",p+Vector3(k*.50,-.14,-.01)*s,Vector3(.17,.10,.06)*s)
	var line:=[]
	for i in 7:
		var a:=PI*(i/6.)
		line.append(p+Vector3(cos(a)*.11,-.12-sin(a)*.075,.03)*s)
	cord(c(ink,"Shiny"),line,.018*s)

func plate(hex:="#FFE3EA",r:=.085)->void:
	lathe(hex,[0,.0,r*.62,.0,r*.70,.004,r,.012,r*1.02,.015,r*.97,.016,r*.66,.008,0,.008],"Shiny",10,.035)
	cord(c(GOLD,"Gold"),ring(r*.99,60).map(func(p):return p+Vector3(0,.0155,0)),.0012,true)

func bowl(hex:String,soup:String,r:=.078,h:=.058)->void:
	lathe(hex,[0,0,r*.45,0,r*.47,.006,r*.80,h*.42,r,h,r*.955,h,r*.84,h*.72,0,h*.70],"Shiny")
	cord(c(CREAM,"Shiny"),ring(r*.975,60).map(func(p):return p+Vector3(0,h,0)),.0026,true)
	lathe(soup,[0,h*.86,r*.6,h*.86,r*.90,h*.84],"Shiny")

# glass: tall, mug or cup, filled with one or two colours of drink.
func drink(shape:String,liquid:String,top:="",hex:="#FFFFFF")->void:
	if top.is_empty():top=liquid
	if shape=="tall":
		lathe(hex,[0,0,.030,0,.032,.004,.040,.115,.0385,.115],"Glass")
		lathe(liquid,[0,.006,.029,.006,.0335,.055],"Shiny")
		lathe(top,[.0335,.055,.0375,.102,0,.102],"Shiny")
	else:
		var r:=.044 if shape=="mug" else .046
		var h:=.066 if shape=="mug" else .044
		lathe(hex,[0,0,r*.6,0,r*(.95 if shape=="mug" else .72),.006,r,h,r*.93,h,r*.88,h*.8],"Shiny")
		cord(c(hex,"Shiny"),smooth([Vector3(r*.90,h*.80,0),Vector3(r*1.55,h*.78,0),Vector3(r*1.60,h*.38,0),Vector3(r*.86,h*.26,0)],6),.0052)
		lathe(top,[0,h*.88,r*.9,h*.87],"Shiny")
		cord(c(GOLD,"Gold"),ring(r*.97,48).map(func(p):return p+Vector3(0,h,0)),.0012,true)
	if shape=="cup":
		lathe(hex,[0,-.006,.045,-.006,.070,.002,.068,.004,.044,-.002,0,-.002],"Shiny",10,.04)

func straw(hex:="#F28BA6",p:=Vector3(.012,.05,0))->void:
	cord(c(hex),smooth([p,p+Vector3(.008,.075,0),p+Vector3(.030,.093,0)],5),.0036)
	for i in 5:cord(c(CREAM),ring(.0038,10).map(func(q):return q+p+Vector3(.0010+.0015*i,.022+.012*i,0)),.0011,true)

func cream(p:Vector3,s:float,hex:=CREAM)->void:
	put(X(p),func():
		for k in 3:
			var r:=s*(.5-.14*k)
			var line:=[]
			for i in 28:
				var a:=TAU*i/27.
				line.append(Vector3(cos(a)*r*(1.+.09*cos(a*7.)),s*(.20*k+.20*i/27.),sin(a)*r*(1.+.09*cos(a*7.))))
			cord(c(hex),line,s*(.20-.035*k),false,9)
		blob(hex,Vector3(0,s*.30,0),Vector3(.7,.5,.7)*s)
		turn(c(hex),[Vector2(s*.20,s*.56),Vector2(s*.10,s*.76),Vector2(0,s*.92)],14))

func straw_berry(p:Vector3,s:float,spin:=V)->void:berry(X(p,spin),s)
func blue(p:Vector3,s:float)->void:
	blob("#6674C4",p,Vector3.ONE*s,"Shiny")
	flat("star","#4B58A0",up(p+Vector3(0,s*.46,0)),Vector2(s,s)*.42,s*.06)
func scoop(hex:String,p:Vector3,s:float)->void:
	blob(hex,p,Vector3(s,s*.92,s))
	for i in 11:
		var a:=TAU*i/11.
		blob(hex,p+Vector3(cos(a)*s*.45,-s*.26+.03*s*sin(i*2.3),sin(a)*s*.45),Vector3.ONE*s*.25)
func sprinkles(p:Vector3,r:float,n:int,dome:=0.)->void:
	for i in n:
		var a:=i*2.399
		var d:=r*sqrt((i+.5)/n)
		blob(["#F36F8E","#7CC6E8","#FFD45E","#9BD39A","#B79AE6"][i%5],p+Vector3(cos(a)*d,dome*(1.-pow(d/r,2.)),sin(a)*d),Vector3(.0075,.0026,.0026),"Shiny",Vector3(0,i*67.,0))
func slice(hex:String,p:Vector3,r:float,t:Transform3D=Transform3D.IDENTITY)->void:
	put(X(p)*t,func():
		lathe(hex,[0,0,r,0,r*1.02,r*.09,r,r*.18,0,r*.18])
		lathe(CREAM,[0,r*.19,r*.86,r*.19])
		for i in 8:flat("drop",hex,up(Vector3(sin(TAU*i/8.),0,cos(TAU*i/8.))*r*.46+Vector3(0,r*.19,0),-45.*i+180.),Vector2(r*.42,r*.62),r*.06,"Shiny"))
func cookie_heart(hex:String,x:Transform3D,s:float,icing:String)->void:
	put(x,func():
		pad(c(hex),"heart",Transform3D.IDENTITY,Vector2(s,s),s*.12,36,true)
		pad(c(icing,"Shiny"),"heart",X(Vector3(0,0,s*.035)),Vector2(s,s)*.80,s*.11)
		beads(c(CREAM),outline("heart",36).map(func(q):return Vector3(q.x*s*.62,q.y*s*.62,s*.115)),18,s*.045))
func rice(p:Vector3,s:Vector3)->void:
	blob("#FFFDF6",p,s)
	for i in 46:
		var y:=1.-2.*(i+.5)/46.
		var a:=i*2.399
		var q:=Vector3(cos(a)*sqrt(1-y*y),y,sin(a)*sqrt(1-y*y))
		blob("#FFFFFF",p+q*s*.49,Vector3(.009,.005,.005),"Shiny",Vector3(0,i*50.,i*31.))

# --- drinks ----------------------------------------------------------------
func strawberry_milk()->void:
	drink("tall","#F58FA6","#FFD5DD")
	straw("#FFFFFF")
	straw_berry(Vector3(-.036,.128,.012),.034,Vector3(0,0,24))
	flat("heart","#F36F8E",X(Vector3(0,.052,.0365),Vector3(-4,0,0)),Vector2(.026,.026),.004)
func hot_cocoa()->void:
	drink("mug","#6F4031","#7C4A38","#F7B7C5")
	for i in 3:blob("#FFFDF8",Vector3([-.016,.017,.001][i],.066,[.004,.007,-.017][i]),Vector3(.021,.017,.021),"Soft",Vector3(9*i,30*i,8))
	smile(Vector3(0,.034,.044),.042)
	cream(Vector3(0,.066,-.002),.020)
func rose_tea()->void:
	drink("cup","#D96C7D","#E88391","#FFF4F0")
	rose(c("#F49AAF"),up(Vector3(.006,.041,0)),.030)
	leaf(c("#7DB573"),up(Vector3(-.014,.041,.010),70),.020)
	for i in 5:flat("heart","#F36F8E",X(V,Vector3(0,72.*i,0))*X(Vector3(0,.023,.0425),Vector3(-22,0,0)),Vector2(.012,.012),.002)
func honey_lemonade()->void:
	drink("tall","#FBD452","#FFF0A6")
	slice("#F8CF3D",Vector3(.040,.110,0),.024,X(V,Vector3(0,0,78)))
	straw("#8FCFC2",Vector3(-.012,.05,0))
	for i in 3:blob("#FFFFFF",Vector3([-.008,.012,-.002][i],.096,[.012,.004,-.013][i]),Vector3.ONE*.016,"Glass",Vector3(20*i,35*i,0))
	leaf(c("#7DB573"),X(Vector3(-.01,.102,.014),Vector3(-60,0,20)),.024)
func berry_smoothie()->void:
	drink("tall","#A65BA8","#E889B5")
	cream(Vector3(0,.103,0),.056)
	blue(Vector3(.017,.131,.018),.017)
	straw_berry(Vector3(-.013,.156,.012),.028,Vector3(0,0,14))
	straw("#FFD45E",Vector3(.012,.09,-.012))
func matcha_latte()->void:
	drink("mug","#A9C982","#C4DDA0","#FFF7E8")
	flat("heart",CREAM,up(Vector3(0,.0585,.002),180),Vector2(.038,.038),.0016)
	flat("heart","#A9C982",up(Vector3(0,.0598,.002),180),Vector2(.022,.022),.0012)
	smile(Vector3(0,.034,.044),.042)
	for k in [-1.,1.]:flat("drop","#FFF7E8",X(Vector3(k*.022,.080,-.030),Vector3(0,0,-k*9)),Vector2(.026,.044),.006,"Shiny")
func boba_tea()->void:
	drink("tall","#D8A77E","#F3D9BD")
	for i in 16:blob("#4A2B2C",Vector3(cos(i*2.4)*.024*sqrt((i%8+.5)/8.),.012+.011*(i/8),sin(i*2.4)*.024*sqrt((i%8+.5)/8.)+.004),Vector3.ONE*.0125,"Shiny")
	lathe("#F7B7C5",[.0405,.113,.041,.119,.026,.128,0,.130],"Shiny")
	straw("#F36F8E",Vector3(.006,.092,0))
	smile(Vector3(0,.066,.0375),.038)
func melon_soda()->void:
	drink("tall","#5CC98C","#A9EBC0")
	for i in 9:blob("#EFFFF5",Vector3(cos(i*2.4)*.024,.02+.009*i,sin(i*2.4)*.024),Vector3.ONE*(.003+.001*(i%3)),"Shiny")
	scoop("#FFF6E0",Vector3(0,.118,0),.054)
	blob("#E5384F",Vector3(.005,.150,.004),Vector3.ONE*.018,"Shiny")
	cord(c("#7DB573"),smooth([Vector3(.005,.157,.004),Vector3(.010,.172,.002),Vector3(.022,.179,0)],4),.0012)
	straw("#FFFFFF",Vector3(-.022,.085,.004))
func orange_juice()->void:
	drink("tall","#F79A3B","#FFC566")
	slice("#F58B2C",Vector3(-.040,.110,0),.025,X(V,Vector3(0,0,-76)))
	straw("#F36F8E")
	smile(Vector3(0,.055,.036),.040)
func peach_tea()->void:
	drink("tall","#D9793F","#F3A768")
	for i in 3:blob("#FFFFFF",Vector3([-.012,.011,.002][i],.099,[.010,.006,-.012][i]),Vector3.ONE*.019,"Glass",Vector3(20*i,35*i,0))
	for i in 3:flat("drop","#FBB38E",X(Vector3(-.018+.014*i,.108,.010),Vector3(-20,-20+20*i,60-40*i)),Vector2(.020,.034),.006,"Shiny")
	leaf(c("#7DB573"),X(Vector3(.016,.106,.010),Vector3(-30,0,-40)),.030)
	straw("#FFF7E8",Vector3(.0,.05,-.012))
func blueberry_float()->void:
	drink("tall","#6B63B8","#A79BE0")
	scoop("#E9DDFA",Vector3(0,.116,0),.056)
	for i in 4:blue(Vector3(cos(i*1.9)*.017,.138+.004*(i%2),sin(i*1.9)*.017),.014)
	flat("star","#FFD45E",X(Vector3(0,.056,.0365),Vector3(-4,0,0)),Vector2(.026,.026),.004)
	straw("#8FCFC2",Vector3(.022,.085,-.004))
func moon_milk()->void:
	drink("mug","#CFC0EE","#E3D8F8","#6F78B8")
	moon(c("#FFE79A","Shiny"),X(Vector3(0,.032,.044)),.034)
	for i in 5:flat("star","#FFE79A",up(Vector3(cos(i*2.4)*.022*sqrt((i+.5)/5.),.0585,sin(i*2.4)*.022),i*30.),Vector2(.009,.009),.002,"Shiny")
	for i in 3:
		cord(c("#7DA36F"),[Vector3(-.03-.002*i,.05,-.01),Vector3(-.036-.007*i,.104+.005*i,-.012)],.0012)
		for k in 6:blob("#A48AD0",Vector3(-.0345-.0055*i-.0008*k,.086+.005*k+.005*i,-.012+.003*(k%2)),Vector3.ONE*.0075)

# --- baking ----------------------------------------------------------------
func wedge(hex:String,r:float,y0:float,y1:float,surface:="Soft",out:=0.)->void:
	var half:=.42
	var rows:=[]
	for y in [y0,y1]:
		var row:=PackedVector3Array([Vector3(0,y,-r*.5)])
		for i in 9:
			var a:=lerpf(-half,half,i/8.)
			row.append(Vector3(sin(a)*(r+out),y,cos(a)*(r+out)-r*.5))
		rows.append(row)
	sheet(c(hex,surface),rows)
	for k in 2:
		var fan:=[]
		for t in 2:
			var row:=PackedVector3Array()
			for p in rows[k]:row.append(p if t==1-k else Vector3(0,p.y,0))
			fan.append(row)
		sheet(c(hex,surface),fan)
func shortcake()->void:
	plate()
	put(X(Vector3(0,.012,0),Vector3(0,38,0)),func():
		wedge("#FBDD9C",.105,0,.022)
		wedge(CREAM,.105,.022,.030,"Soft",.001)
		wedge("#FBDD9C",.105,.030,.052)
		wedge(CREAM,.105,.052,.064,"Soft",.003)
		for i in 5:flat("drop","#EE4F68",X(Vector3(-.0185,.026,-.034+.018*i),Vector3(0,-66,180)),Vector2(.013,.016),.002,"Shiny")
		for i in 5:cream(Vector3(sin(-.36+.18*i)*.092,.063,cos(-.36+.18*i)*.092-.0525),.019)
		straw_berry(Vector3(0,.108,.004),.044,Vector3(8,0,0)))
func cupcake()->void:
	lathe("#F28BA6",[0,0,.030,0,.042,.044,.039,.044,0,.040],"Soft",18,.05)
	lathe("#E9BE86",[.040,.040,.044,.049,.030,.060,0,.063])
	cream(Vector3(0,.055,0),.078,"#FFD0DC")
	bow(c("#EE5B73","Satin"),X(Vector3(0,.116,.016),Vector3(-12,0,0)),.036)
	sprinkles(Vector3(0,.078,0),.040,16,.034)
	smile(Vector3(0,.023,.037),.036)
func macarons()->void:
	plate("#E8F3EC")
	var tint:=["#F7A8BC","#A9DCC3","#C9B4EE"]
	for i in 3:
		put(X(Vector3([.0,-.004,.004][i],.016+.027*i,0),Vector3([0,4,-5][i],0,[0,5,-6][i])),func():
			lathe(tint[i],[0,0,.026,0,.033,.004,.032,.010])
			for k in 22:blob(tint[i],Vector3(cos(TAU*k/22.)*.031,.0095,sin(TAU*k/22.)*.031),Vector3.ONE*.0052)
			lathe(CREAM,[0,.010,.030,.010,.0315,.0135,.030,.017,0,.017])
			for k in 22:blob(tint[i],Vector3(cos(TAU*k/22.)*.031,.0175,sin(TAU*k/22.)*.031),Vector3.ONE*.0052)
			lathe(tint[i],[.032,.017,.033,.022,.024,.028,0,.029]))
	smile(Vector3(.004,.084,.031),.030)
	put(X(Vector3(.056,.018,.030),Vector3(74,20,0)),func():
		lathe("#FFD98A",[0,0,.022,0,.024,.004,.018,.011,0,.012]))
	rose(c("#F49AAF"),X(Vector3(-.055,.020,.030),Vector3(-50,0,0)),.026)
func heart_cookies()->void:
	plate("#FFF4DE")
	cookie_heart("#E3B06F",up(Vector3(-.026,.018,-.018),12),.070,"#F7A8BC")
	cookie_heart("#D79C5C",up(Vector3(.030,.018,-.006),-16),.066,"#FFFDF6")
	cookie_heart("#E3B06F",X(Vector3(.0,.046,.022),Vector3(-52,0,4)),.074,"#EE6F86")
	smile(Vector3(.0,.053,.038),.040)
func cream_puff()->void:
	plate("#E2EEF8")
	lathe("#E6AE66",[0,.012,.038,.013,.046,.026,.040,.038,0,.036],"Soft",9,.06)
	cream(Vector3(0,.032,0),.088)
	lathe("#EDBB74",[.041,.056,.045,.064,.036,.084,.018,.093,0,.095],"Soft",7,.07)
	for k in [-1.,1.]:
		flat("drop","#EDBB74",X(Vector3(k*.018,.116,0),Vector3(0,0,-k*12)),Vector2(.026,.060),.008)
		flat("drop","#F7B4C0",X(Vector3(k*.018,.114,.006),Vector3(0,0,-k*12)),Vector2(.013,.040),.004)
	smile(Vector3(0,.070,.043),.044)
	for i in 14:blob("#FFFFFF",Vector3(cos(i*2.4)*.034*sqrt((i+1)/14.),.093-.014*(i/14.),sin(i*2.4)*.034*sqrt((i+1)/14.)),Vector3.ONE*.004)
func berry_tart()->void:
	lathe("#D9A05B",[0,0,.052,0,.066,.026,.060,.026,.052,.018,0,.018],"Soft",20,.05)
	lathe("#FBE3A6",[0,.022,.057,.022])
	for r in 3:
		for i in [1,6,12][r]:blue(Vector3(cos(TAU*i/[1,6,12][r]+r*.3)*.021*r,.030+.003*(2-r),sin(TAU*i/[1,6,12][r]+r*.3)*.021*r),.0195)
	for i in 3:leaf(c("#7DB573"),up(Vector3(.006,.046,.004),40+i*120),.026)
	cream(Vector3(.0,.040,-.002),.020)
func pancakes()->void:
	plate("#DDEBF6")
	for i in 4:
		put(X(Vector3(.003*sin(i*2.),.012+.013*i,.003*cos(i*3.)),Vector3(0,40*i,2*sin(i*4.))),func():
			lathe("#F4D08B",[0,0,.050,0,.056,.006,.050,.0125,0,.0125])
			lathe("#C98443",[0,.0128,.046,.0128,.052,.0105]))
	lathe("#B8652E",[0,.0665,.030,.0665,.036,.064,.038,.061],"Shiny",5,.28)
	for i in 5:
		var a:=TAU*i/5.
		cord(c("#B8652E","Shiny"),smooth([Vector3(sin(a)*.036,.0655,cos(a)*.036),Vector3(sin(a)*.055,.060,cos(a)*.055),Vector3(sin(a)*.058,.040-.004*(i%3),cos(a)*.058)],4),[.006,.005,.0065])
	flat("square","#FFE680",up(Vector3(.002,.0665,0),18),Vector2(.026,.026),.012,"Shiny")
	straw_berry(Vector3(.052,.042,.040),.030,Vector3(30,0,-50))
	blue(Vector3(-.058,.022,.040),.018)
	blue(Vector3(-.044,.021,.053),.016)
func waffle()->void:
	plate("#FFE3EA")
	put(X(Vector3(0,.014,0),Vector3(0,20,0)),func():
		flat("square","#D99A4E",up(V),Vector2(.112,.112),.012)
		for i in 5:
			var d:=-.040+.020*i
			cord(c("#EDB767"),[Vector3(d,.013,-.048),Vector3(d,.013,.048)],.0042)
			cord(c("#EDB767"),[Vector3(-.048,.013,d),Vector3(.048,.013,d)],.0042))
	cream(Vector3(-.004,.026,-.004),.050)
	straw_berry(Vector3(.028,.052,.018),.032,Vector3(20,0,-20))
	straw_berry(Vector3(-.036,.047,.024),.028,Vector3(25,0,24))
	daisy(c("#FFFFFF"),c("#FFD45E"),up(Vector3(.030,.030,-.030)),.026)
	cord(c("#B8652E","Shiny"),smooth([Vector3(-.045,.019,-.02),Vector3(-.02,.030,.02),Vector3(.012,.021,.045),Vector3(.045,.019,.020)],5),.0045)
func croissant()->void:
	plate("#EAF1E2")
	var line:=[]
	for i in 9:line.append(Vector3(sin(lerpf(-1.5,1.5,i/8.))*.055,.030,-cos(lerpf(-1.5,1.5,i/8.))*.046+.030))
	for i in 9:
		var s:=.018+.034*sin(PI*(i+.6)/9.2)
		blob("#E2A04C" if i%2 else "#EDB767",line[i],Vector3(s*.72,s,s*1.05),"Shiny",Vector3(0,-lerpf(-86,86,i/8.),0))
	smile(Vector3(0,.036,.011),.036)
	blob("#FFE680",Vector3(.052,.022,.046),Vector3(.024,.014,.018),"Shiny",Vector3(0,30,0))
func melon_bread()->void:
	plate("#FFF1D8")
	lathe("#EBC27E",[0,.012,.044,.013,.053,.028,.048,.036])
	lathe("#CFE59A",[.053,.028,.051,.048,.034,.068,0,.076])
	for k in 5:
		var z:=-.036+.018*k
		for way in 2:
			var row:=[]
			for i in 13:
				var u:=lerpf(-1,1,i/12.)*sqrt(maxf(0.,1.-pow(z/.052,2.)))*.050
				var h:=.028+.0485*sqrt(maxf(0.,1.-(u*u+z*z)/(.0535*.0535)))
				row.append(Vector3(u,h,z) if way==0 else Vector3(z,h,u))
			cord(c("#A9C96C"),row,.0017)
	smile(Vector3(0,.040,.0515),.042)
	for i in 16:blob("#FFFFFF",Vector3(cos(i*2.4)*.03*sqrt((i+1)/16.),.0755-.013*(i/16.),sin(i*2.4)*.03*sqrt((i+1)/16.)),Vector3.ONE*.0032,"Shiny")
func donut()->void:
	plate("#E2EEF8")
	put(X(Vector3(0,.034,0)),func():
		cord(c("#E0A45C"),ring(.034,40),.021,true,16)
		var ice:=[]
		for i in 40:
			var a:=TAU*i/40.
			ice.append(PackedVector3Array())
			for j in 10:
				var u:=lerpf(-.35-.12*sin(a*5.),PI+.35+.12*cos(a*4.),j/9.)
				ice[i].append(Vector3(sin(a),0,cos(a))*(.034+cos(u)*.0222)+Vector3(0,sin(u)*.0222,0))
		ice.append(ice[0])
		sheet(c("#F79AB4","Shiny"),ice,false)
		for i in 26:
			var a:=i*2.399
			blob(["#FFFFFF","#7CC6E8","#FFD45E","#9BD39A"][i%4],Vector3(sin(a)*(.034+.011*sin(i*1.3)),.0215,cos(a)*(.034+.011*sin(i*1.3))),Vector3(.0075,.0028,.0028),"Shiny",Vector3(0,i*47.,0)))
	smile(Vector3(0,.036,.055),.036)
	for k in [-1.,1.]:flat("drop","#F79AB4",X(Vector3(k*.022,.074,-.018),Vector3(0,0,-k*16)),Vector2(.024,.044),.007,"Shiny")
func swiss_roll()->void:
	plate("#F3E8FB")
	put(X(Vector3(0,.046,.035),Vector3(90,0,0)),func():
		lathe("#F8D489",[0,-.075,.032,-.075,.034,-.072,.034,-.002,.032,0,0,0])
		var swirl:=[]
		for i in 44:swirl.append(Vector3(cos(i*.42)*(.003+.0265*i/43.),.0012,sin(i*.42)*(.003+.0265*i/43.)))
		cord(c(CREAM),swirl,.0038,false,8,.5))
	for i in 3:
		cream(Vector3(0,.076,.020-.027*i),.022)
		if i%2==0:straw_berry(Vector3(0,.106,.021-.027*i),.022)
	for i in 7:flat("cloud","#FFFFFF",X(Vector3([-.034,.034][i%2],.046+.012*sin(i*2.),.026-.010*i),Vector3(0,[-90,90][i%2],0)),Vector2(.014,.010),.002)
func carrot_cake()->void:
	plate("#EAF1E2")
	put(X(Vector3(0,.012,0),Vector3(0,20,0)),func():
		for i in 3:
			flat("square","#D08A4B",up(Vector3(0,.018*i,0)),Vector2(.086,.074),.018)
			flat("square",CREAM,up(Vector3(0,.018*i+.013,0)),Vector2(.088,.076),.008))
	for k in 3:
		put(X(Vector3(-.024+.024*k,.0665,.004),Vector3(68,0,0)),func():
			lathe("#F2873A",[0,.026,.004,.020,.0085,0,.006,-.004,0,-.005])
			for i in 3:leaf(c("#7DB573"),X(Vector3(0,-.004,0),Vector3(180,0,-24+24*i)),.017))
	smile(Vector3(.013,.034,.040),.036)
func apple_pie()->void:pie("#F2B25A","#D9954A")
func pumpkin_pie()->void:
	pie("#E07E34","")
	cream(Vector3(0,.030,0),.044)
	flat("star","#D9954A",X(Vector3(0,.074,.004),Vector3(-24,0,0)),Vector2(.030,.030),.005)
func pie(fill:String,lattice:String)->void:
	lathe("#F28BA6",[0,0,.048,0,.066,.024,.063,.025,.046,.004,0,.004],"Shiny",18,.05)
	lathe(fill,[0,.028,.045,.027,.060,.023],"Shiny")
	for i in 18:blob("#E9B469",Vector3(cos(TAU*i/18.)*.062,.027,sin(TAU*i/18.)*.062),Vector3(.021,.013,.016),"Soft",Vector3(0,-20.*i,0))
	if lattice.is_empty():return
	for i in 5:
		var d:=-.040+.020*i
		var half:=sqrt(.0575*.0575-d*d)
		for way in 2:
			var row:=[]
			for k in 11:
				var u:=lerpf(-half,half,k/10.)
				row.append(Vector3(u,.031+.0028*cos(u*PI/.020+PI*(i+way)),d) if way==0 else Vector3(d,.031+.0028*cos(u*PI/.020+PI*(i+way)),u))
			cord(c(lattice),row,.0052,false,8,.45)
	flat("heart","#E9B469",up(Vector3(0,.036,0),180),Vector2(.030,.030),.007)

# --- meals -----------------------------------------------------------------
func onigiri()->void:
	plate("#EAF1E2")
	for k in 2:
		put(X(Vector3([-.032,.030][k],.012,[-.012,.012][k]),Vector3(-6,[14,-12][k],0)),func():
			var line:=[]
			for i in 36:
				var a:=TAU*i/36.
				var r:=.030+.0065*cos(3.*a)
				line.append(Vector2(sin(a)*r,cos(a)*r+.030))
			for face_ in [1.,-1.]:
				var rows:=[]
				for j in 7:
					var u:=PI*.5*j/6.
					var row:=PackedVector3Array()
					for p in line:row.append(Vector3(p.x*cos(u)*1.08,(p.y-.030)*cos(u)*1.08+.030,.018*sin(u)*face_))
					rows.append(row)
				sheet(c("#FFFDF6"),rows)
			flat("square","#38513F",X(Vector3(0,.013,.0135)),Vector2(.026,.027),.006)
			smile(Vector3(0,.040,.0175),.034))
	slice("#F6B9CB",Vector3(.052,.020,.044),.013)
	straw_berry(Vector3(-.050,.040,.040),.022,Vector3(20,0,30))
func omurice()->void:
	plate("#FFF4DE",.09)
	blob("#FFD964",Vector3(0,.034,0),Vector3(.128,.052,.086),"Shiny")
	flat("heart","#DF3F3B",X(Vector3(0,.056,.008),Vector3(-72,0,0)),Vector2(.052,.046),.005,"Shiny")
	cord(c("#DF3F3B","Shiny"),smooth([Vector3(-.048,.045,.014),Vector3(-.036,.054,.004),Vector3(-.030,.055,.014)],4),.0028)
	smile(Vector3(0,.034,.0405),.044)
	for i in 3:
		cord(c("#7DB573"),[Vector3(.058+.006*i,.016,.034),Vector3(.060+.008*i,.032,.038)],.0026)
		puff(c("#6CA85F"),Vector3(.060+.008*i,.036,.038),Vector3.ONE*.015,6)
	blob("#E9584C",Vector3(-.060,.026,.038),Vector3.ONE*.022,"Shiny")
func noodles(y:float,r:float,hex:="#FBE2A0")->void:
	for k in 9:
		var line:=[]
		for i in 30:line.append(Vector3(cos(i*.35+k*.7)*r*(.35+.065*k)*(1.+.10*sin(i*.9+k)),y+.0032*sin(i*1.1+k*2.),sin(i*.35+k*.7)*r*(.35+.065*k)))
		cord(c(hex,"Shiny"),line,.0023,false,6)
func egg(p:Vector3,s:float)->void:
	put(X(p,Vector3(-28,0,0)),func():
		blob("#FFFFFF",V,Vector3(1.,.42,.78)*s,"Shiny")
		blob("#F9AE36",Vector3(0,.15*s,0),Vector3(.46,.20,.42)*s,"Shiny"))
func ramen()->void:
	bowl("#E9586B","#E8B062")
	noodles(.052,.066)
	egg(Vector3(-.026,.060,.012),.040)
	put(X(Vector3(.026,.058,.014),Vector3(12,0,-6)),func():
		lathe("#FFFDF6",[0,0,.017,0,.018,.003,.017,.006,0,.006],"Soft",8,.10)
		cord(c("#F28BA6"),range(18).map(func(i):return Vector3(cos(i*.55)*.0006*i,.0068,sin(i*.55)*.0006*i)),.0014))
	for i in 2:flat("square","#38513F",X(Vector3(.016+.016*i,.078,-.046),Vector3(-12,-14*i,0)),Vector2(.034,.050),.002)
	for i in 9:cord(c("#79B765"),ring(.0040,10).map(func(p):return p+Vector3(-.004+.012*sin(i*2.),.0585+.001*i,.030-.007*cos(i*3.))),.0014,true,6)
	for k in 2:cord(c("#A9673E","Shiny"),[Vector3(-.075,.066+.001*k,-.030+.012*k),Vector3(.090,.074,-.044+.010*k)],.0024)
func bear_curry()->void:
	bowl("#8FC3E0","#B06A30",.086,.052)
	rice(Vector3(0,.054,-.006),Vector3(.066,.050,.052))
	for k in [-1.,1.]:rice(Vector3(k*.017,.092,-.010),Vector3(.018,.046,.016))
	smile(Vector3(0,.060,.0195),.042)
	for i in 5:
		var a:=.35+i*.62
		if i%2:flat("flower","#F2873A",up(Vector3(cos(a)*.056,.047,sin(a)*.050)),Vector2(.026,.026),.007,"Shiny")
		else:blob("#F0CF83",Vector3(cos(a)*.056,.048,sin(a)*.050),Vector3(.024,.018,.020),"Soft",Vector3(0,i*40,10))
	for i in 7:blob("#79B765",Vector3(cos(i*.9+.1)*.066,.047,sin(i*.9+.1)*.058),Vector3.ONE*.0085,"Shiny")
func tomato_soup()->void:
	bowl("#FFF4E4","#E5533F")
	cord(c(CREAM,"Shiny"),range(26).map(func(i):return Vector3(cos(i*.5)*(.006+.0014*i),.0510,sin(i*.5)*(.006+.0014*i))),.0018)
	for i in 3:leaf(c("#6CA85F"),up(Vector3(.0,.0525,.002),120*i),.024)
	for k in [-1.,1.]:cord(c("#FFF4E4","Shiny"),smooth([Vector3(k*.070,.050,0),Vector3(k*.096,.052,0),Vector3(k*.094,.034,0),Vector3(k*.066,.034,0)],5),.0055)
	smile(Vector3(0,.030,.063),.050)
	flat("square","#E7B469",X(Vector3(.030,.064,-.030),Vector3(-30,-20,14)),Vector2(.040,.050),.007)
func sandwich()->void:
	plate("#DDEBF6")
	for k in 2:
		put(X(Vector3([-.030,.030][k],.014,[-.012,.014][k]),Vector3(0,[28,-26][k],0)),func():
			var layers:=[["#FFF0CF",.0,.010],["#8CC56F",.010,.014],["#FFD964",.014,.019],["#E9584C",.019,.025],["#FFFDF6",.025,.029],["#FFF0CF",.029,.039]]
			for l in layers:
				var rows:=[]
				for y in [l[1],l[1],l[2],l[2]]:
					var row:=PackedVector3Array()
					var grow:=0. if rows.size() in [0,3] else 1.
					for p in [Vector3(-.034,0,-.018),Vector3(.034,0,-.018),Vector3(0,0,.030)]:row.append(Vector3(p.x*grow,y,p.z*grow))
					rows.append(row)
				sheet(c(l[0]),rows)
			cord(c("#8CC56F"),range(25).map(func(i):return Vector3(lerpf(-.036,.036,i/24.),.012+.0015*sin(i*2.),-.0185)),.0028)
			flat("flower","#F28BA6",up(Vector3(0,.040,-.003)),Vector2(.018,.018),.003))
	cord(c("#C98443"),[Vector3(-.030,.050,-.012),Vector3(-.030,.088,-.012)],.0012)
	blob("#EE4F68",Vector3(-.030,.090,-.012),Vector3.ONE*.013,"Shiny")
func pizza()->void:
	lathe("#E3A95C",[0,0,.076,0,.086,.008,.080,.018,.070,.012,0,.010])
	lathe("#E5533F",[0,.0125,.071,.0125],"Shiny")
	lathe("#FFDD7A",[0,.0155,.05,.0155,.066,.0135],"Shiny",9,.09)
	for i in 6:
		var a:=TAU*i/6.
		lathe_at(Vector3(sin(a)*.044,.0155,cos(a)*.044),"#D9463C",.012)
	for i in 5:flat("star","#FFF4C4",up(Vector3(sin(TAU*i/5.+.5)*.024,.0165,cos(TAU*i/5.+.5)*.024),i*20.),Vector2(.019,.019),.005,"Shiny")
	for i in 7:leaf(c("#6CA85F"),up(Vector3(sin(i*2.4)*.055,.0175,cos(i*2.4)*.055),i*71.),.018)
	for i in 6:cord(c("#4A3B4A","Shiny"),ring(.0048,12).map(func(p):return p+Vector3(sin(i*2.4+1)*.036,.0185,cos(i*2.4+1)*.036)),.0020,true,6)
func lathe_at(p:Vector3,hex:String,r:float)->void:put(X(p),func():lathe(hex,[0,.0035,r*.7,.0035,r,.0025,r*1.02,0],"Shiny"))
func sushi()->void:
	put(X(Vector3(0,.006,0)),func():flat("square","#B97745",up(V),Vector2(.17,.105),.010))
	for k in 2:
		put(X(Vector3([-.044,.004][k],.018,[-.016,-.016][k]),Vector3(0,[8,-4][k],0)),func():
			rice(Vector3(0,.011,0),Vector3(.030,.022,.054))
			blob(["#F8906B","#F26A6A"][k],Vector3(0,.024,0),Vector3(.034,.013,.066),"Shiny")
			for i in 4:cord(c("#FFE2D2"),[Vector3(-.014,.0285,-.020+.013*i),Vector3(.014,.0285,-.026+.013*i)],.0012))
	for k in 3:
		put(X(Vector3([.048,.060,.034][k],.017,[-.024,.012,.028][k])),func():
			lathe("#38513F",[0,0,.016,0,.0165,.012,.016,.022,.0145,.022],"Shiny")
			lathe("#FFFDF6",[0,.0215,.0148,.0215])
			blob(["#F8906B","#79B765","#FFD45E"][k],Vector3(0,.022,0),Vector3(.013,.005,.013),"Shiny"))
	blob("#A9CF77",Vector3(-.050,.021,.036),Vector3(.018,.013,.016))
	rose(c("#F9BFC9"),X(Vector3(-.020,.018,.036),Vector3(-90,0,0)),.026)
	smile(Vector3(.034,.028,.0445),.020)
func bento()->void:
	flat("square","#F28BA6",up(V),Vector2(.19,.14),.012,"Shiny")
	var wall:=outline("square",48).map(func(p):return Vector3(p.x*.186,.016,p.y*.136))
	cord(c("#F28BA6","Shiny"),wall,.011,true,8,1.)
	cord(c(GOLD,"Gold"),wall.map(func(p):return p+Vector3(0,.0105,0)),.0016,true)
	rice(Vector3(-.046,.022,.006),Vector3(.070,.026,.090))
	flat("flower","#EE6F86",up(Vector3(-.046,.0345,.006)),Vector2(.026,.026),.003)
	smile(Vector3(-.046,.030,.040),.034)
	for i in 3:
		put(X(Vector3(.014,.020,-.030+.026*i),Vector3(0,90,0)),func():
			blob("#E8665A",Vector3(0,.006,0),Vector3(.022,.018,.022),"Shiny")
			for k in 5:cord(c("#E8665A","Shiny"),[Vector3(cos(TAU*k/5.)*.006,0,sin(TAU*k/5.)*.006),Vector3(cos(TAU*k/5.)*.014,-.004,sin(TAU*k/5.)*.014)],.0028))
	for i in 3:flat("flower","#F2873A",up(Vector3(.040,.020,-.034+.018*i),20*i),Vector2(.021,.021),.006,"Shiny")
	egg(Vector3(.058,.026,.032),.032)
	puff(c("#6CA85F"),Vector3(.064,.026,-.022),Vector3.ONE*.030)
	puff(c("#6CA85F"),Vector3(.066,.026,.002),Vector3.ONE*.024)
func dumplings()->void:
	lathe("#D9A566",[0,0,.070,0,.073,.006,.073,.028,.069,.030,.066,.014,0,.012])
	for i in 3:cord(c("#B97F45"),ring(.0735,48).map(func(p):return p+Vector3(0,.007+.009*i,0)),.0022,true)
	for k in 4:
		var p:=Vector3(cos(TAU*k/4.+.7)*.036,.014,sin(TAU*k/4.+.7)*.036)
		put(X(p),func():
			lathe("#FFF7EA",[0,0,.022,.001,.028,.014,.020,.030,.006,.040],"Soft",9,.10)
			for i in 9:cord(c("#F3E3CB"),smooth([Vector3(cos(TAU*i/9.)*.024,.020,sin(TAU*i/9.)*.024),Vector3(cos(TAU*i/9.+.3)*.014,.034,sin(TAU*i/9.+.3)*.014),Vector3(0,.041,0)],4),.0016)
			if p.z>0:smile(Vector3(0,.016,.0275),.028))
	leaf(c("#7DB573"),up(Vector3(0,.030,0),30),.03)
func fish_pie()->void:
	plate("#DDEBF6",.095)
	blob("#E3A44F",Vector3(-.010,.032,0),Vector3(.128,.040,.076),"Shiny")
	put(X(Vector3(.062,.030,0),Vector3(-90,0,-90)),func():flat("heart","#D9954A",Transform3D.IDENTITY,Vector2(.060,.050),.012))
	for r in 4:
		for i in 4-r%2:
			flat("scallop","#EFBC6B",X(Vector3(.034-.020*r,.0505-.0045*absf(r-1.6),(-.024 if r%2==0 else -.016)+.016*i),Vector3(-90,0,90)),Vector2(.020,.020),.005,"Shiny")
	blob("#5A3440",Vector3(-.052,.045,.022),Vector3.ONE*.010,"Shiny")
	blob("#F79AA8",Vector3(-.050,.036,.032),Vector3(.013,.008,.006))
	cord(c("#5A3440","Shiny"),smooth([Vector3(-.072,.034,.008),Vector3(-.070,.030,.014),Vector3(-.066,.032,.020)],4),.0014)
	slice("#F8CF3D",Vector3(.046,.016,.054),.016)
	leaf(c("#7DB573"),up(Vector3(.022,.018,.062),70),.030)
func salad()->void:
	bowl("#FFE9B0","#A9CF77",.082,.050)
	for i in 14:
		var a:=i*2.399
		var d:=.060*sqrt((i+.5)/14.)
		petal(c(["#8CC56F","#A9D67F","#6CA85F"][i%3]),X(Vector3(cos(a)*d,.044,sin(a)*d),Vector3(38*sin(a),-rad_to_deg(a),30)),.040,.038,.3)
	for i in 4:blob("#E9584C",Vector3(cos(i*1.7)*.040,.064,sin(i*1.7)*.040),Vector3.ONE*.022,"Shiny")
	for i in 5:flat("flower","#F2873A",up(Vector3(cos(i*1.3+.6)*.030,.070,sin(i*1.3+.6)*.030)),Vector2(.018,.018),.004)
	daisy(c("#FFFFFF"),c("#FFD45E"),X(Vector3(0,.076,.006),Vector3(-70,0,0)),.040)
	blossom(c("#F28BA6"),c("#FFD45E"),X(Vector3(.040,.068,.026),Vector3(-60,30,0)),.030)

# --- sweets ----------------------------------------------------------------
func parfait()->void:
	lathe("#FFFFFF",[0,0,.028,0,.026,.004,.007,.012,.007,.024,.030,.050,.043,.122,.0415,.122],"Glass")
	var bands:=[["#F58FA6",.030,.018],["#FFF7E8",.046,.0275],["#8C86D6",.062,.031],["#FFF0B8",.078,.0345],["#F9A9BC",.094,.0375],["#FFF7E8",.112,.040]]
	for i in 5:
		var a:Array=bands[i]
		var b:Array=bands[i+1]
		lathe(a[0],[0,a[1],a[2],a[1],b[2],b[1],0,b[1]],"Shiny")
	scoop("#FFD0DC",Vector3(-.013,.132,0),.044)
	cream(Vector3(.018,.120,.002),.044)
	straw_berry(Vector3(-.012,.176,.006),.030)
	cord(c("#D9954A"),[Vector3(.022,.120,-.014),Vector3(.040,.190,-.022)],.0045)
	flat("heart","#F36F8E",X(Vector3(.026,.158,.016),Vector3(-20,0,-16)),Vector2(.022,.022),.004)
	blue(Vector3(.004,.147,.026),.015)
func ice_cream()->void:
	lathe("#E3AA5C",[0,0,.004,.002,.030,.078,.032,.086,.028,.086])
	for i in 6:
		for s in [-1.,1.]:cord(c("#C5853F"),range(9).map(func(k):return Vector3(sin(TAU*i/6.+s*k*.13),0,cos(TAU*i/6.+s*k*.13))*(.0045+.0033*k)+Vector3(0,.004+.0094*k,0)),.0012,false,6)
	scoop("#FFC7D4",Vector3(0,.104,0),.064)
	scoop("#FFF6DE",Vector3(0,.146,0),.054)
	smile(Vector3(0,.106,.031),.040)
	for i in 5:cord(c("#8A4B3A","Shiny"),smooth([Vector3(0,.174,0),Vector3(cos(TAU*i/5.)*.021,.164,sin(TAU*i/5.)*.021),Vector3(cos(TAU*i/5.)*.026,.146-.005*(i%2),sin(TAU*i/5.)*.026)],4),[.006,.0052,.006])
	blob("#E5384F",Vector3(0,.180,0),Vector3.ONE*.018,"Shiny")
	flat("heart","#E3AA5C",X(Vector3(.024,.170,-.004),Vector3(0,0,-24)),Vector2(.030,.030),.004)
func pudding()->void:
	plate("#E8F3EC")
	lathe("#FBD67A",[0,.012,.044,.012,.046,.016,.036,.056,.032,.060,0,.060],"Shiny")
	lathe("#8E4A26",[0,.064,.030,.064,.036,.060,.0375,.053],"Shiny",7,.05)
	for i in 6:blob("#8E4A26",Vector3(cos(i*1.05)*.0385,.049-.004*(i%3),sin(i*1.05)*.0385),Vector3(.009,.018,.007),"Shiny")
	lathe("#8E4A26",[0,.0125,.052,.0125,.056,.011],"Shiny",6,.10)
	cream(Vector3(0,.063,0),.030)
	blob("#E5384F",Vector3(0,.094,0),Vector3.ONE*.015,"Shiny")
	smile(Vector3(0,.032,.0425),.042)
func mochi()->void:
	plate("#F3E8FB")
	for k in 2:
		put(X(Vector3([-.030,.032][k],.012,[-.008,.012][k]),Vector3(0,[14,-16][k],0)),func():
			lathe(["#FFFBF4","#FFD3DE"][k],[0,0,.026,.001,.033,.014,.028,.032,.012,.041,0,.042])
			for s in [-1.,1.]:blob(["#FFFBF4","#FFD3DE"][k],Vector3(s*.011,.050,-.002),Vector3(.012,.030,.010),"Soft",Vector3(0,0,-s*10))
			smile(Vector3(0,.020,.0315),.036))
	leaf(c("#7DB573"),up(Vector3(.0,.018,.050),80),.034)
	leaf(c("#7DB573"),up(Vector3(.0,.018,.050),-60),.030)
	blossom(c("#F49AAF"),c("#FFD45E"),up(Vector3(.0,.021,.050)),.024)
func jelly()->void:
	plate("#FFF1D8")
	lathe("#F7A3C0",[0,.012,.046,.012,.050,.020,.042,.050,.028,.066,0,.068],"Glass",8,.10)
	lathe("#F36F8E",[0,.013,.040,.013,.043,.018,.040,.024,0,.024],"Shiny",8,.10)
	blossom(c("#FFFFFF"),c("#FFD45E"),up(Vector3(0,.044,0)),.046)
	cream(Vector3(0,.066,0),.026)
	flat("star","#FFE79A",X(Vector3(0,.096,.004),Vector3(-20,0,0)),Vector2(.020,.020),.004,"Shiny")
func dango()->void:
	plate("#DDEBF6")
	for k in 2:
		put(X(Vector3([-.012,.020][k],.030,[-.018,.022][k]),Vector3(0,[10,-6][k],4)),func():
			cord(c("#C99558"),[Vector3(-.092,0,0),Vector3(.054,0,0)],.0024)
			for i in 3:
				var p:=Vector3(.038-.031*i,0,0)
				blob(["#F9A9BC","#FFFBF4","#B9DB94"][i],p,Vector3(.032,.031,.032),"Shiny")
				smile(p+Vector3(0,.001,.0145),.024))

# --- garden ----------------------------------------------------------------
func stem(a:Vector3,b:Vector3,r:=.004)->void:cord(c("#6FA85F"),smooth([a,(a+b)*.5+Vector3(.006,0,.004),b],5),r)
func bush(n:int,r:float,h:float)->void:
	for i in n:
		var a:=i*2.399
		petal(c(["#7DB573","#93C67E","#65A35B"][i%3]),X(Vector3(cos(a),0,sin(a))*r*.25,Vector3(0,90.-rad_to_deg(a),0))*X(V,Vector3(28+26*(i%3),0,0)),h*.55,h,.28,.4)
func sprout(stage:int)->void:
	if stage==0:
		blob("#8A5B45",Vector3(0,.004,0),Vector3(.050,.018,.050))
		blob("#F3DDA8",Vector3(0,.013,.006),Vector3(.012,.009,.009))
	elif stage==1:
		stem(V,Vector3(0,.040,0),.0035)
		for k in [-1.,1.]:petal(c("#93C67E"),X(Vector3(0,.038,0),Vector3(0,0,-k*58)),.026,.036,.3)
	else:
		stem(V,Vector3(0,.075,0))
		bush(9,.03,.062)
		for k in [-1.,1.]:petal(c("#A9D67F"),X(Vector3(0,.072,0),Vector3(0,0,-k*50)),.026,.036,.3)
func crop(id:String)->void:
	match id:
		"strawberry":
			bush(12,.05,.075)
			for i in 4:straw_berry(Vector3(cos(i*1.6+.5)*.050,.052+.006*(i%2),sin(i*1.6+.5)*.050),.036,Vector3(14*sin(i*1.6+.5),0,-14*cos(i*1.6+.5)))
			daisy(c("#FFFFFF"),c("#FFD45E"),X(Vector3(0,.080,.02),Vector3(-50,0,0)),.028)
		"blueberry":
			stem(V,Vector3(0,.10,0),.005)
			for i in 14:petal(c(["#7DB573","#93C67E"][i%2]),X(Vector3(0,.03+.007*i,0),Vector3(0,i*137.5,0))*X(V,Vector3(58,0,0)),.026,.055,.2,.5)
			for i in 13:blue(Vector3(cos(i*2.4)*.034,.045+.006*i,sin(i*2.4)*.034),.020)
		"carrot":
			lathe("#F2873A",[0,-.03,.020,.004,.023,.018,.013,.027,0,.028],"Soft",7,.03)
			for i in 7:
				var a:=TAU*i/7.
				var tip:=Vector3(cos(a)*.040,.115+.010*(i%2),sin(a)*.040)
				cord(c("#6FA85F"),smooth([Vector3(0,.026,0),Vector3(cos(a)*.012,.07,sin(a)*.012),tip],4),.0022)
				for k in 5:blob("#8CC56F",Vector3(0,.026,0).lerp(tip,.45+.13*k)+Vector3(.007*sin(k*3.),0,.007*cos(k*3.)),Vector3.ONE*.013)
			smile(Vector3(0,.012,.022),.026)
		"tomato":
			cord(c("#B98A5A"),[Vector3(-.012,0,-.010),Vector3(-.012,.17,-.010)],.004)
			stem(V,Vector3(0,.15,0),.0045)
			for i in 9:petal(c(["#7DB573","#65A35B"][i%2]),X(Vector3(0,.03+.014*i,0),Vector3(0,i*137.5,0))*X(V,Vector3(66,0,0)),.034,.056,.2,.6)
			for i in 5:
				var p:=Vector3(cos(i*2.4)*.034,.048+.023*i,sin(i*2.4)*.034)
				blob("#E9503F",p,Vector3(.036,.031,.036),"Shiny")
				flat("star","#6FA85F",up(p+Vector3(0,.014,0),i*40),Vector2(.026,.026),.003)
		"potato":
			bush(10,.05,.085)
			for i in 4:blob("#D3A86F",Vector3(cos(i*1.6)*.052,.008,sin(i*1.6)*.052),Vector3(.040,.028,.030),"Soft",Vector3(0,i*50,8))
			smile(Vector3(.004,.011,.066),.024)
			for i in 3:blossom(c("#E9DDFA"),c("#FFD45E"),X(Vector3(.02*cos(i*2.1),.082,.02*sin(i*2.1)),Vector3(-60,0,0)),.020)
		"pumpkin":
			for i in 9:blob("#EF9440" if i%2 else "#F3A552",Vector3(cos(TAU*i/9.)*.024,.034,sin(TAU*i/9.)*.024),Vector3(.050,.066,.050),"Shiny")
			cord(c("#6FA85F"),smooth([Vector3(0,.060,0),Vector3(.004,.076,0),Vector3(.016,.085,.004)],4),[.008,.006,.007])
			smile(Vector3(0,.035,.0485),.050)
			leaf(c("#7DB573"),X(Vector3(-.008,.066,.006),Vector3(-55,0,60)),.052)
			cord(c("#6FA85F"),range(22).map(func(i):return Vector3(.012+.0022*i,.066-.0016*i+.005*sin(i*1.2),.010+.005*cos(i*1.2))),.0017)
		"melon":
			blob("#A6D58B",Vector3(0,.042,0),Vector3(.090,.084,.090))
			for i in 12:cord(c("#E9F3CF"),range(13).map(func(k):return Vector3(sin(PI*k/12.)*cos(TAU*i/12.+.12*sin(k*2.)),cos(PI*k/12.)*.93,sin(PI*k/12.)*sin(TAU*i/12.+.12*sin(k*2.)))*.0453+Vector3(0,.042,0)),.0012,false,5)
			for i in 3:cord(c("#E9F3CF"),ring(.0452*cos((i-1)*.6),36).map(func(p):return p+Vector3(0,.042+.0435*sin((i-1)*.6),0)),.0012,true,5)
			cord(c("#6FA85F"),[Vector3(-.014,.102,0),Vector3(.014,.102,0)],.003)
			cord(c("#6FA85F"),[Vector3(0,.082,0),Vector3(0,.102,0)],.003)
			smile(Vector3(0,.040,.0455),.044)
			leaf(c("#7DB573"),X(Vector3(.034,.010,.030),Vector3(-70,0,-50)),.060)
		"lemon":
			cord(c("#A97B52"),[V,Vector3(.002,.08,0)],[.008,.006,.005])
			for i in 12:puff(c(["#7DB573","#8CC56F"][i%2]),Vector3(cos(i*2.4)*.034*sqrt((i+.5)/12.),.112+.026*cos(i*1.3),sin(i*2.4)*.034*sqrt((i+.5)/12.)),Vector3.ONE*.042,5)
			for i in 6:blob("#F6D548",Vector3(cos(i*1.05)*.050,.094+.018*(i%3),sin(i*1.05)*.050),Vector3(.022,.029,.022),"Shiny",Vector3(0,0,20*sin(i)))
		"rice":
			for i in 12:
				var a:=i*2.399
				var tip:=Vector3(cos(a)*(.030+.004*(i%4)),.115+.008*(i%3),sin(a)*(.030+.004*(i%4)))
				var line:=smooth([Vector3(cos(a),0,sin(a))*.010,Vector3(cos(a)*.014,.09,sin(a)*.014),tip,tip+Vector3(cos(a)*.022,-.018,sin(a)*.022)],5)
				cord(c("#B8C46A"),line,.0018,false,5)
				for k in 7:blob("#EFD27C",line[-1-k]+Vector3(.003*sin(k*3.),0,.003*cos(k*3.)),Vector3(.007,.010,.007),"Shiny")
		"rose":
			for i in 3:
				var top:=Vector3(cos(i*2.1)*.030,.085+.022*i,sin(i*2.1)*.030)
				stem(V,top)
				rose(c(["#E5688A","#F49AAF","#FFD0DC"][i]),X(top,Vector3(-60,0,0)),.056)
				for k in 2:leaf(c("#7DB573"),X(top*.55,Vector3(-30,k*180+i*50,40)),.036)
		"lavender":
			for i in 9:
				var top:=Vector3(cos(i*2.4)*.040,.095+.008*(i%3),sin(i*2.4)*.040)
				stem(V,top,.0018)
				for k in 8:blob("#A48AD0" if k%2 else "#BBA5E2",top+Vector3(.004*cos(k*2.4),.006*k-.010,.004*sin(k*2.4)),Vector3.ONE*(.012-.0008*k))
			bush(6,.02,.045)
		"sunflower":
			stem(V,Vector3(0,.150,0),.0055)
			for i in 4:leaf(c("#7DB573"),X(Vector3(0,.040+.022*i,0),Vector3(0,i*180+30,0))*X(V,Vector3(0,0,58)),.050)
			put(X(Vector3(0,.165,.008),Vector3(-12,0,0)),func():
				for i in 18:petal(c("#F9C23C" if i%2 else "#FFD868"),X(Vector3(0,0,-.003*(i%2)),Vector3(0,0,20*i))*X(Vector3(0,.018,0)),.022,.040,.1,.6)
				blob("#8B5A3C",Vector3(0,0,.003),Vector3(.050,.050,.020))
				smile(Vector3(0,.004,.012),.034,"#FFF0D9"))
		"tulip":
			for i in 3:
				var top:=Vector3(-.026+.026*i,.090+.014*(i%2),.008*(i%2))
				stem(Vector3(-.012+.012*i,0,0),top)
				for k in 6:petal(c(["#F291A8","#FFD45E","#C9A5EC"][i]),X(top,Vector3(0,60*k,0))*X(Vector3(0,0,.008),Vector3(6,0,0)),.028,.040,-.16,.5)
				petal(c("#7DB573"),X(Vector3(-.012+.012*i,0,.006),Vector3(16,0,18-18*i)),.018,.072,.2,.7)
		"starflower":
			stem(V,Vector3(0,.13,0),.005)
			bush(6,.02,.050)
			put(X(Vector3(0,.150,.004),Vector3(-14,0,0)),func():
				star(c("#8FB8F0","Shiny"),Transform3D.IDENTITY,.088)
				star(c("#FFF0A6","Shiny"),X(Vector3(0,0,.008)),.046)
				smile(Vector3(0,.002,.016),.028))
			for i in 7:blob("#FFF0A6",Vector3(cos(i*2.4)*.055,.09+.014*i,sin(i*2.4)*.03),Vector3.ONE*.007,"Glow")

# --- pond ------------------------------------------------------------------
func fish(row:Array)->void:
	var a:String=row[2]
	var b:String=row[3]
	match row[1]:
		"jelly":
			lathe(a,[.052,.060,.056,.072,.046,.104,.022,.120,0,.122],"Shiny",10,.05)
			for i in 9:cord(c(b,"Shiny"),range(12).map(func(k):return Vector3(cos(TAU*i/9.)*(.034+.007*sin(k*.9+i)),.064-.0055*k,sin(TAU*i/9.)*(.034+.007*cos(k*.9+i)))),[.0045,.0035,.001])
			for i in 5:flat("heart",b,X(V,Vector3(0,-60+30*i,0))*X(Vector3(0,.104,.038),Vector3(-48,0,0)),Vector2(.014,.014),.002)
			smile(Vector3(0,.082,.0505),.046)
		"turtle":
			lathe(b,[0,0,.052,0,.062,.012,.056,.016,0,.014],"Shiny",12,.05)
			lathe(a,[.050,.016,.050,.026,.036,.050,0,.058],"Shiny")
			for i in 7:flat("flower",b,X(Vector3(0,.018,0),Vector3(0,i*51.4,0))*X(Vector3(0,.022 if i else .041,.034 if i else 0),Vector3(-50 if i else -90,0,0)),Vector2(.020,.020),.003,"Shiny")
			blob(a,Vector3(0,.034,.066),Vector3(.040,.038,.036),"Shiny")
			smile(Vector3(0,.037,.083),.034)
			for k in 4:blob(a,Vector3([-1,1][k%2]*.050,.012,[-.030,.036][k/2]),Vector3(.030,.014,.022),"Shiny",Vector3(0,[30,-30][k%2],0))
		"ray":
			var rows:=[]
			for i in 13:
				var u:=lerpf(-1,1,i/12.)
				var row_:=PackedVector3Array()
				for j in 16:
					var t:=TAU*j/16.
					row_.append(Vector3(u*.090,.030+.018*absf(u)*absf(u)+sin(t)*.014*(1.-u*u*.9),cos(t)*.055*(1.-pow(absf(u),1.4))+.012*absf(u)))
				rows.append(row_)
			sheet(c(a,"Shiny"),rows)
			for i in 9:star(c(b,"Shiny"),up(Vector3(cos(i*2.4)*.020*sqrt(i),.044+.0006*i,sin(i*2.4)*.011*sqrt(i)),i*20),.013)
			cord(c(a,"Shiny"),smooth([Vector3(0,.030,-.045),Vector3(.010,.032,-.085),Vector3(-.006,.040,-.115)],5),[.006,.004,.001])
			smile(Vector3(0,.034,.054),.038,"#FFF0D9")
		"crab":
			blob(a,Vector3(0,.036,0),Vector3(.096,.056,.064),"Shiny")
			for k in [-1.,1.]:
				for i in 3:cord(c(a,"Shiny"),smooth([Vector3(k*.036,.026,-.014+.014*i),Vector3(k*.062,.030,-.020+.020*i),Vector3(k*.070,.002,-.022+.022*i)],4),.0045)
				cord(c(a,"Shiny"),smooth([Vector3(k*.040,.040,.014),Vector3(k*.066,.052,.022),Vector3(k*.062,.072,.024)],4),.006)
				flat("heart",a,X(Vector3(k*.062,.088,.024),Vector3(0,0,-k*10)),Vector2(.042,.040),.012,"Shiny")
			smile(Vector3(0,.040,.0315),.046)
			for i in 5:blob(b,Vector3(-.026+.013*i,.062-.003*absf(i-2),.004),Vector3.ONE*.007)
			for i in 4:blob("#E8F6FF",Vector3(.012*cos(i*2.),.078+.013*i,.006*sin(i*3.)),Vector3.ONE*(.012-.0015*i),"Glass")
		_:
			var size:Vector3={"round":Vector3(.096,.070,.052),"long":Vector3(.130,.048,.040),"puff":Vector3(.092,.088,.084),"tall":Vector3(.082,.096,.034),"fancy":Vector3(.092,.056,.044)}[row[1]]
			var mid:=Vector3(0,.060,0)
			blob(a,mid,size,"Shiny")
			blob(b,mid+Vector3(-.004,-size.y*.20,0),size*Vector3(.86,.66,.97),"Shiny")
			var long:=.075 if row[1]=="fancy" else .042
			for k in ([-1.,0.,1.] if row[1]=="fancy" else [-1.,1.]):petal(c(b if k==0. else a,"Shiny"),X(mid+Vector3(size.x*.44,0,0),Vector3(0,0,-90+k*34)),.042,long,.12)
			for i in (7 if row[1]=="fancy" else 5):petal(c(a if i%2 else b,"Shiny"),X(mid+Vector3(-.022+.010*i,size.y*.42,0),Vector3(0,0,-14-9*i)),.018,(.046 if row[1]=="fancy" else .026),.1)
			for k in [-1.,1.]:petal(c(b,"Shiny"),X(mid+Vector3(-.004,-size.y*.12,k*size.z*.46),Vector3(k*46,0,-110)),.026,.034,.2)
			for r in 3:
				for i in 3:flat("scallop",b,X(mid+Vector3(.004+.014*r,.012-.011*i+.005*(r%2),size.z*.485*sqrt(maxf(.1,1.-pow((.004+.014*r)/(size.x*.5),2.)-pow((.012-.011*i)/(size.y*.5),2.))))),Vector2(.010,.010),.0015,"Shiny")
			if row[1]=="puff":
				for i in 26:
					var y:=1.-2.*(i+.5)/26.
					var q:=Vector3(cos(i*2.4)*sqrt(1-y*y),y,sin(i*2.4)*sqrt(1-y*y))
					if q.z<.55:blob(b,mid+q*size*.5,Vector3.ONE*.010)
			# Swims toward -X, but looks at whoever caught it.
			smile(mid+Vector3(-size.x*.24,.004,size.z*.43),.036)

# --- small room things -----------------------------------------------------
func thing_switch()->void:
	flat("scallop","#FFF4DE",Transform3D.IDENTITY,Vector2(.17,.21),.016,"Shiny")
	cord(c(GOLD,"Gold"),outline("scallop",48).map(func(p):return Vector3(p.x*.145,p.y*.18,.013)),.0025,true)
	flat("heart","#F28BA6",X(Vector3(0,-.004,.014)),Vector2(.085,.085),.020,"Shiny")
	bow(c("#EE5B73","Satin"),X(Vector3(0,.082,.018)),.075)
	for k in [-1.,1.]:blob(GOLD,Vector3(k*.052,-.072,.012),Vector3(.012,.012,.008),"Gold")
	smile(Vector3(0,.002,.034),.045)
func thing_planter()->void:
	flat("square","#C98B5A",up(V),Vector2(.24,.18),.018)
	for k in [-1.,1.]:
		for y in 2:
			cord(c("#DDA470"),[Vector3(-.118,.022+.032*y,k*.084),Vector3(.118,.022+.032*y,k*.084)],.0155,false,6,.5)
			cord(c("#DDA470"),[Vector3(k*.114,.022+.032*y,-.080),Vector3(k*.114,.022+.032*y,.080)],.0155,false,6,.5)
	for i in 4:blob("#F6D9B0",Vector3([-.114,.114][i%2],.075,[-.084,.084][i/2]),Vector3(.026,.028,.026))
	flat("square","#7A4E3C",up(Vector3(0,.050,0)),Vector2(.215,.155),.016)
	for i in 18:blob("#8F5F49",Vector3(cos(i*2.4)*.095*sqrt((i+.5)/18.),.064,sin(i*2.4)*.062*sqrt((i+.5)/18.)),Vector3.ONE*(.009+.003*(i%3)))
	flat("heart","#F28BA6",X(Vector3(0,.040,.096)),Vector2(.040,.040),.006,"Shiny")
func thing_dust()->void:
	fluff(c("#D9CFDD","Fluff"),range(12).map(func(i):return Vector3(cos(i*2.4)*.045*sqrt((i+.5)/12.),.052+.022*sin(i*1.7),sin(i*2.4)*.045*sqrt((i+.5)/12.))),.055)
	blob("#E9E1EC",Vector3(0,.052,0),Vector3(.12,.10,.11),"Fluff")
	for k in [-1.,1.]:blob("#E9E1EC",Vector3(k*.026,.122,-.006),Vector3(.026,.070,.022),"Fluff",Vector3(0,0,-k*14))
	smile(Vector3(0,.056,.060),.066)
	blob("#FFFFFF",Vector3(0,.050,-.066),Vector3.ONE*.040,"Fluff")
func thing_chick()->void:
	blob("#FFE07A",Vector3(0,.055,0),Vector3(.105,.100,.098),"Fluff")
	for i in 3:petal(c("#FFE07A"),X(Vector3(0,.100,0),Vector3(-10,0,-26+26*i)),.014,.030,.3)
	for k in [-1.,1.]:
		petal(c("#FFD04F"),X(Vector3(k*.046,.066,0),Vector3(0,k*90,180-k*8)),.040,.044,.4)
		for i in 3:cord(c("#F2944D"),[Vector3(k*.022,.004,.010),Vector3(k*.022+.010*(i-1),.002,.034)],.0032)
	blob("#F2944D",Vector3(0,.056,.052),Vector3(.018,.012,.018),"Shiny")
	for k in [-1.,1.]:
		blob("#5A3440",Vector3(k*.020,.070,.045),Vector3(.010,.013,.008),"Shiny")
		blob("#F79AA8",Vector3(k*.032,.058,.042),Vector3(.014,.009,.006))

# --- toys: made to be thrown, standing on y=0 --------------------------------
func toy_ball()->void:
	for i in 6:
		var a:=TAU*i/6.
		var rows:=[]
		for j in 11:
			var t:=PI*j/10.
			var line:=[]
			for k in 7:
				var b:=a+TAU/6.*k/6.
				line.append(Vector3(sin(t)*sin(b)*.13,.13+cos(t)*.13,sin(t)*cos(b)*.13))
			rows.append(line)
		sheet(c("#F28BA6" if i%2 else "#FFF7E8","Shiny"),rows,false)
	star(c("#F6CF6B","Shiny"),X(Vector3(0,.258,0),Vector3(-90,0,0)),.036)
	star(c("#F6CF6B","Shiny"),X(Vector3(0,.002,0),Vector3(90,0,0)),.036)
func toy_star()->void:
	pad(c("#F6CF6B","Fluff"),"star",X(Vector3(0,.13,0),V),Vector2(.27,.27),.055,36,true)
	smile(Vector3(0,.128,.052),.085)
	bow(c("#F28BA6"),X(Vector3(.050,.205,.030),Vector3(0,0,-20)),.030)
func toy_duck()->void:
	blob("#FFD75E",Vector3(0,.062,0),Vector3(.150,.115,.190),"Shiny")
	blob("#FFD75E",Vector3(0,.150,.040),Vector3(.115,.110,.112),"Shiny")
	petal(c("#FFD75E","Shiny"),X(Vector3(0,.090,-.085),Vector3(-50,0,0)),.050,.055,.3)
	for k in [-1.,1.]:
		petal(c("#FFC63F","Shiny"),X(Vector3(k*.070,.085,.005),Vector3(0,k*80,200)),.060,.070,.35)
		blob("#5A3440",Vector3(k*.030,.168,.088),Vector3(.014,.020,.010),"Shiny")
		blob("#FFFFFF",Vector3(k*.030+.003,.174,.093),Vector3(.005,.006,.004))
		blob("#F79AA8",Vector3(k*.044,.146,.080),Vector3(.020,.013,.012))
	blob("#F2944D",Vector3(0,.146,.104),Vector3(.046,.018,.040),"Shiny")
	bow(c("#7CC6E8"),X(Vector3(0,.104,.084),V),.030)
	for i in 3:petal(c("#FFD75E","Shiny"),X(Vector3(0,.200,.035),Vector3(-15,0,-24+24*i)),.012,.030,.3)
func toy_jelly()->void:
	lathe("#F79AA8",[0,0,.105,0,.112,.012,.100,.060,.086,.110,.066,.128,0,.134],"Glass",8,.05)
	lathe("#FFF7E8",[0,.130,.040,.133,.048,.128,.046,.142,.020,.156,0,.160])
	straw_berry(Vector3(0,.150,0),.030)
	smile(Vector3(0,.062,.100),.075)
func toy_balloon()->void:
	lathe("#F28BA6",[0,0,.012,.004,.010,.018,.030,.040,.090,.105,.118,.180,.112,.240,.070,.292,0,.308],"Shiny")
	blob("#FFFFFF",Vector3(-.050,.235,.078),Vector3(.028,.050,.014),"Soft",Vector3(0,-30,24))
	smile(Vector3(0,.175,.114),.085)
	var line:=[]
	for i in 12:line.append(Vector3(sin(i*.9)*.012,-.02*i,cos(i*.7)*.008))
	cord(c("#FFF7E8"),line,.0022)
	bow(c("#F6CF6B"),X(Vector3(0,.004,.010),V),.026)
func toy_marshmallow()->void:
	lathe("#FFFDF8",[0,0,.075,0,.092,.012,.096,.060,.092,.110,.075,.122,0,.122],"Fluff")
	lathe("#F9C4CF",[.0925,.048,.0985,.052,.0985,.070,.0925,.074],"Fluff")
	smile(Vector3(0,.088,.092),.060)
	for k in [-1.,1.]:blob("#FFFDF8",Vector3(k*.040,.142,0),Vector3(.034,.060,.030),"Fluff",Vector3(0,0,-k*14))
func toy_block()->void:
	for f in 6:
		var t:=X(Vector3(0,.075,0),[V,Vector3(0,90,0),Vector3(0,180,0),Vector3(0,270,0),Vector3(-90,0,0),Vector3(90,0,0)][f])
		pad(c(["#9BD9C0","#FFF7E8"][f%2]),"square",t*X(Vector3(0,0,.066),V),Vector2(.142,.142),.010)
		var spot:=t*X(Vector3(0,0,.080),V)
		match f%3:
			0:pad(c("#F28BA6"),"heart",spot,Vector2(.070,.070),.010)
			1:star(c("#F6CF6B"),spot,.036)
			2:daisy(c("#FFFFFF"),c("#F6CF6B"),spot,.036)
	blob("#9BD9C0",Vector3(0,.075,0),Vector3(.146,.146,.146))
func toy_bear()->void:
	blob("#C99A6E",Vector3(0,.070,0),Vector3(.130,.140,.110),"Fluff")
	blob("#F3DDC0",Vector3(0,.066,.040),Vector3(.080,.090,.050),"Fluff")
	blob("#C99A6E",Vector3(0,.178,.006),Vector3(.140,.122,.120),"Fluff")
	for k in [-1.,1.]:
		blob("#C99A6E",Vector3(k*.054,.232,0),Vector3(.050,.050,.030),"Fluff")
		blob("#F79AA8",Vector3(k*.054,.232,.012),Vector3(.026,.026,.014))
		blob("#C99A6E",Vector3(k*.070,.092,.028),Vector3(.046,.078,.046),"Fluff",Vector3(-30,0,k*36))
		blob("#C99A6E",Vector3(k*.046,.024,.050),Vector3(.056,.048,.080),"Fluff")
		pad(c("#F79AA8"),"heart",X(Vector3(k*.046,.026,.090),V),Vector2(.026,.026),.004)
	blob("#F3DDC0",Vector3(0,.160,.056),Vector3(.056,.042,.036),"Fluff")
	smile(Vector3(0,.184,.062),.074)
	bow(c("#F28BA6"),X(Vector3(0,.120,.058),V),.036)
func toy_donut()->void:
	lathe("#E9B777",[.045,.030,.062,.006,.095,0,.130,.012,.145,.045,.128,.074,.095,.082,.062,.072,.045,.048,.045,.030])
	lathe("#F28BA6",[.050,.056,.064,.078,.095,.092,.126,.082,.144,.054,.136,.050,.095,.070,.056,.052],"Shiny",9,.05)
	for i in 26:
		var a:=i*2.4
		var r:=.075+.040*fmod(i*.618,1.)
		blob(["#FFF7E8","#9BD9C0","#F6CF6B","#A9C8F5"][i%4],Vector3(sin(a)*r,.092-.35*absf(r-.095),cos(a)*r),Vector3(.018,.007,.007),"Shiny",Vector3(0,a*90.,0))
func toy_cloud()->void:
	for s in [[-.070,.052,.105],[0,.068,.135],[.072,.050,.100],[-.030,.100,.095],[.038,.096,.090]]:blob("#DCEBFA",Vector3(s[0],s[1],0),Vector3(s[2],s[2]*.92,s[2]*.86),"Fluff")
	smile(Vector3(0,.060,.060),.070)
	for i in 3:blob("#7CC6E8",Vector3((i-1)*.045,.0,.0),Vector3(.012,.018,.012),"Shiny")
func toy_mushroom()->void:
	lathe("#FFF1DC",[0,0,.050,0,.056,.020,.044,.060,.046,.085,0,.085])
	lathe("#EE5F6E",[0,.078,.080,.074,.108,.086,.100,.128,.064,.166,0,.180],"Shiny")
	for i in 7:
		var a:=TAU*i/7.
		var q:=.052 if i%2 else .086
		blob("#FFFDF8",Vector3(sin(a)*q,.160 if i%2 else .128,cos(a)*q),Vector3(.030,.016,.030),"Soft",Vector3(cos(a)*40,0,-sin(a)*40))
	smile(Vector3(0,.040,.048),.056)
func toy_drop()->void:
	lathe("#8CCBEF",[0,0,.050,.004,.086,.030,.096,.070,.080,.112,.042,.156,.014,.190,0,.200],"Glass")
	blob("#FFFFFF",Vector3(-.036,.100,.070),Vector3(.018,.034,.010),"Soft",Vector3(0,-24,20))
	smile(Vector3(0,.068,.090),.070)

# --- tools for work done by hand ---------------------------------------------
func tool_table()->void:
	lathe("#F7D9BE",[0,.306,.43,.306,.450,.316,.450,.332,.436,.340,0,.340])
	lathe("#F9C4CF",[.452,.312,.462,.316,.462,.332,.452,.336])
	var hem:=[]
	for j in 5:
		var line:=[]
		for i in 72:
			var a:=TAU*i/72.
			var r:=.452+.012*j+.010*j*.5*sin(a*18.)
			line.append(Vector3(sin(a)*r,.330-.026*j-(.010*sin(a*18.) if j==4 else 0.),cos(a)*r))
		hem.append(line)
	sheet(c("#FFF7E8"),hem)
	for i in 18:
		var a:=TAU*(i+.25)/18.
		pad(c("#F28BA6"),"heart",X(Vector3(sin(a)*.486,.270,cos(a)*.486),Vector3(0,rad_to_deg(a),0)),Vector2(.036,.034),.005)
	lathe("#E9B777",[0,0,.190,0,.200,.016,.120,.030,.046,.052,.040,.160,.060,.290,.110,.306,0,.306])
func tool_board()->void:
	pad(c("#D9A066"),"square",up(Vector3(0,.012,0)),Vector2(.42,.24),.012)
	blob("#D9A066",Vector3(0,.012,0),Vector3(.44,.022,.25))
	for i in 5:cord(c("#C48A52"),[Vector3(-.19,.0245,-.09+i*.045),Vector3(0,.0255,-.085+i*.045),Vector3(.19,.0245,-.092+i*.045)],.0014)
func tool_knife()->void:
	pad(c("#E7EDF4","Shiny"),"square",X(Vector3(0,.055,0),V),Vector2(.018,.10),.004,36,true)
	blob("#E7EDF4",Vector3(0,.050,0),Vector3(.010,.100,.060),"Shiny")
	blob("#F28BA6",Vector3(0,.145,-.004),Vector3(.030,.105,.036),"Shiny")
	pad(c("#FFF7E8"),"heart",X(Vector3(.015,.148,-.004),Vector3(0,90,0)),Vector2(.026,.026),.004)
func tool_bowl()->void:
	lathe("#A9D8E8",[0,0,.070,0,.076,.010,.130,.060,.158,.130,.166,.134,.160,.140,.146,.132,.120,.066,.066,.020,0,.018],"Shiny")
	for i in 12:
		var a:=TAU*i/12.
		blob("#FFFDF8",Vector3(sin(a)*.137,.078,cos(a)*.137),Vector3(.026,.026,.010),"Shiny",Vector3(-20,rad_to_deg(a),0))
func tool_spoon()->void:
	blob("#DDA66F",Vector3(0,.030,0),Vector3(.052,.070,.022))
	cord(c("#DDA66F"),[Vector3(0,.060,0),Vector3(0,.180,-.004),Vector3(0,.290,-.012)],.0095)
	pad(c("#F28BA6"),"heart",X(Vector3(0,.300,-.012),V),Vector2(.044,.042),.009,36,true)
func tool_jug()->void:
	lathe("#FFF7E8",[0,0,.058,0,.066,.012,.072,.060,.058,.110,.050,.140,.060,.168,.054,.168,.044,.140,.050,.110,.062,.060,.056,.014,0,.012],"Shiny")
	petal(c("#FFF7E8","Shiny"),X(Vector3(-.052,.150,0),Vector3(0,-90,-12)),.040,.034,.5)
	cord(c("#F28BA6","Shiny"),[Vector3(.056,.145,0),Vector3(.100,.130,0),Vector3(.104,.080,0),Vector3(.068,.050,0)],.009)
	smile(Vector3(0,.066,.068),.050)
func tool_glass()->void:
	lathe("#EAF6FC",[0,0,.044,0,.048,.008,.056,.170,.060,.174,.056,.176,.052,.170,.044,.012,0,.010],"Glass")
func tool_pan()->void:
	lathe("#7B6A86",[0,0,.120,0,.140,.034,.146,.036,.140,.040,.132,.034,.114,.008,0,.007],"Shiny")
	cord(c("#F28BA6","Shiny"),[Vector3(.136,.030,0),Vector3(.200,.046,0),Vector3(.290,.056,0)],.015)
	blob("#FFF7E8",Vector3(.290,.056,0),Vector3(.034,.030,.034),"Shiny")
func tool_stove()->void:
	lathe("#FFF7E8",[0,0,.150,0,.164,.012,.160,.046,.146,.054,0,.054],"Shiny")
	lathe("#7B6A86",[.060,.054,.112,.054,.118,.060,.112,.066,.060,.066,.054,.060,.060,.054],"Shiny")
	smile(Vector3(0,.030,.158),.046)
func tool_pin()->void:
	blob("#E9B777",V+Vector3(0,.030,0),Vector3(.250,.058,.058))
	for k in [-1.,1.]:
		blob("#F28BA6",Vector3(k*.150,.030,0),Vector3(.060,.028,.028),"Shiny")
		blob("#FFF7E8",Vector3(k*.182,.030,0),Vector3(.022,.034,.034),"Shiny")
func tool_can()->void:
	lathe("#9BD9C0",[0,0,.074,0,.082,.010,.078,.100,.062,.122,.054,.118,.066,.096,.070,.014,0,.012],"Shiny")
	cord(c("#9BD9C0","Shiny"),[Vector3(-.070,.035,0),Vector3(-.120,.070,0),Vector3(-.165,.135,0)],[.018,.013,.011])
	lathe("#F6CF6B",[0,0,.010,0],"Shiny")
	put(X(Vector3(-.172,.146,0),Vector3(0,0,40)),func():lathe("#F6CF6B",[0,.020,.030,.018,.036,.010,.012,-.012,0,-.012],"Shiny"))
	cord(c("#F28BA6","Shiny"),[Vector3(.072,.030,0),Vector3(.130,.060,0),Vector3(.120,.130,0),Vector3(.040,.165,0),Vector3(-.040,.120,0)],.009)
	smile(Vector3(0,.054,.078),.054)
	daisy(c("#FFFFFF"),c("#F6CF6B"),X(Vector3(.040,.092,.062),Vector3(0,30,0)),.018)
func tool_sponge()->void:
	blob("#FFD98A",Vector3(0,.024,0),Vector3(.130,.050,.086),"Fluff")
	blob("#9BD9C0",Vector3(0,.004,0),Vector3(.126,.020,.082),"Fluff")
	smile(Vector3(0,.030,.040),.046)
	for i in 9:
		var a:=i*2.4
		blob("#FFFFFF",Vector3(sin(a)*.050,.050,cos(a)*.030),Vector3.ONE*(.014+.006*(i%3)),"Shiny")
func tool_rod()->void:
	cord(c("#DDA66F"),[V,Vector3(0,.25,.06),Vector3(0,.50,.18),Vector3(0,.68,.34)],[.012,.010,.007,.004])
	blob("#F28BA6",Vector3(0,.030,.004),Vector3(.034,.110,.034),"Shiny")
	blob("#7CC6E8",Vector3(.022,.110,.018),Vector3(.030,.044,.044),"Shiny")
	blob("#F6CF6B",Vector3(.044,.118,.018),Vector3(.014,.014,.014),"Shiny")
func tool_bobber()->void:
	blob("#EE5F6E",Vector3(0,.012,0),Vector3(.044,.044,.044),"Shiny")
	blob("#FFFDF8",Vector3(0,-.002,0),Vector3(.046,.030,.046),"Shiny")
	cord(c("#F6CF6B","Shiny"),[Vector3(0,.030,0),Vector3(0,.060,0)],.004)
	petal(c("#FFFDF8"),X(Vector3(0,.052,0),Vector3(0,0,30)),.012,.030,.2)
func tool_tub()->void:
	lathe("#E9B777",[0,0,.46,0,.480,.020,.500,.150,.520,.160,.520,.176,.480,.176,.470,.150,.450,.030,0,.026])
	for i in 28:
		var a:=TAU*i/28.
		cord(c("#C98F58"),[Vector3(sin(a)*.480,.018,cos(a)*.480),Vector3(sin(a)*.502,.150,cos(a)*.502)],.004)
	for y in [.050,.120]:cord(c("#F28BA6","Shiny"),range(48).map(func(i):return Vector3(sin(TAU*i/48.)*(.480+y*.16),y,cos(TAU*i/48.)*(.480+y*.16))),.009,true)
	for i in 5:
		var a:=.7+i*1.1
		leaf(c("#8CC56F"),X(Vector3(sin(a)*.500,.180,cos(a)*.500),Vector3(-70,rad_to_deg(a),0)),.060)
		blossom(c("#F9A9BC"),c("#F6CF6B"),X(Vector3(sin(a+.16)*.500,.190,cos(a+.16)*.500),Vector3(-70,rad_to_deg(a),0)),.034)
func tool_tray()->void:
	lathe("#FFE3EA",[0,0,.100,0,.180,.016,.186,.024,.178,.026,.098,.010,0,.010],"Shiny",16,.03)

func paw(hex:String,p:Vector3,s:float,turn_:=V,surface:="Shiny")->void:
	put(X(p,turn_),func():
		blob(hex,Vector3(0,-.12*s,0),Vector3(.62,.50,.22)*s,surface)
		for i in 4:blob(hex,Vector3((i-1.5)*.27*s,(.30 if i in [1,2] else .12)*s,0),Vector3(.23,.29,.18)*s,surface,Vector3(0,0,(1.5-i)*14.)))
func tool_petbath()->void:
	lathe("#F9C6D2",[0,.004,.150,.004,.172,.022,.196,.096,.206,.104,.206,.118,.186,.118,.180,.100,.160,.032,0,.028],"Shiny")
	for i in 16: # a scalloped rim, like whipped cream
		var a:=TAU*i/16.
		blob("#FFF7F0",Vector3(sin(a)*.198,.114,cos(a)*.198),Vector3(.046,.032,.046),"Shiny")
	for i in 4: # little lion feet
		var a:=PI*.25+PI*.5*i
		blob("#F6CF6B",Vector3(sin(a)*.128,.006,cos(a)*.128),Vector3(.040,.034,.040),"Shiny")
	lathe("#BFE6F7",[0,.078,.176,.078,.176,.074,0,.074],"Shiny")
	for i in 34:
		var a:=i*2.4
		var r:=.105+.062*sqrt(i/34.)
		blob("#FFFFFF" if i%4 else "#E3D7FA",Vector3(sin(a)*r,.080+.007*(i%3),cos(a)*r),Vector3.ONE*(.024+.012*(i%4)),"Shiny")
	paw("#F28BA6",Vector3(0,.062,.192),.060,Vector3(-14,0,0))
	blob("#FFD75E",Vector3(.120,.096,.104),Vector3(.046,.034,.054),"Shiny")
	blob("#FFD75E",Vector3(.128,.122,.118),Vector3(.034,.032,.034),"Shiny")
	blob("#F2933F",Vector3(.136,.119,.137),Vector3(.018,.008,.014),"Shiny")
	for k in [-1.,1.]:blob("#5A3440",Vector3(.128+k*.012,.126,.133-k*.004),Vector3(.005,.006,.004),"Shiny")
func tool_petsponge()->void:
	pad(c("#FFD98A","Fluff"),"heart",X(V),Vector2(.092,.086),.044,36,true)
	pad(c("#9BD9C0","Fluff"),"heart",X(Vector3(0,0,-.020)),Vector2(.094,.088),.020,36,true)
	smile(Vector3(0,.002,.030),.034)
	for i in 8:
		var a:=i*2.4
		blob("#FFFFFF",Vector3(sin(a)*.034,.036+.010*cos(a),.018),Vector3.ONE*(.012+.006*(i%3)),"Shiny")
func tool_petshower()->void: # a daisy that rains
	for i in 9:
		var a:=TAU*i/9.
		blob("#FFFFFF",Vector3(sin(a)*.046,0,cos(a)*.046),Vector3(.034,.016,.034),"Shiny")
	blob("#F6CF6B",Vector3(0,-.004,0),Vector3(.062,.026,.062),"Shiny")
	smile(Vector3(0,.004,.030),.022)
	cord(c("#8CC56F","Shiny"),smooth([Vector3(0,.012,0),Vector3(0,.060,-.012),Vector3(0,.110,-.060),Vector3(0,.120,-.120)],6),.009)
	leaf(c("#8CC56F"),X(Vector3(.010,.070,-.020),Vector3(-40,60,0)),.040)
	for i in 7:
		var a:=TAU*i/7.
		blob("#7CC6E8",Vector3(sin(a)*.030,-.050-.020*(i%3),cos(a)*.030),Vector3(.008,.016,.008),"Shiny")
func tool_petbrush()->void:
	pad(c("#F28BA6","Shiny"),"heart",X(V),Vector2(.086,.080),.022,36,true)
	pad(c("#FFF7F0","Shiny"),"heart",X(Vector3(0,.001,-.010)),Vector2(.062,.058),.012,36,true)
	cord(c("#F28BA6","Shiny"),smooth([Vector3(0,-.030,0),Vector3(0,-.080,.004),Vector3(0,-.135,0)],6),[.014,.012,.016])
	bow(c("#F6CF6B","Shiny"),X(Vector3(0,-.046,.014)),.034)
	blossom(c("#FFFFFF"),c("#F6CF6B"),X(Vector3(0,.008,.014)),.026)
	for x in range(-3,4):
		for y in range(-2,4):
			if absf(x)*.9+absf(y-.8)>3.6:continue
			cord(c("#FFFDF8"),[Vector3(x*.009,y*.010,-.014),Vector3(x*.010,y*.011,-.034)],.0022)
func tool_petbubble()->void:
	for b in [[0,.100,.150],[-.066,.090,.110],[.066,.092,.114],[-.036,.140,.104],[.040,.142,.108],[-.030,.056,.096],[.034,.056,.100]]:blob("#FFFDFB",Vector3(b[0],b[1],0),Vector3(b[2],b[2],.040),"Shiny")
	blob("#FFFDFB",Vector3(-.070,-.004,0),Vector3(.036,.032,.026),"Shiny")
	blob("#FFFDFB",Vector3(-.096,-.036,0),Vector3(.021,.019,.018),"Shiny")
func icon_pets()->void:
	paw("#F28BA6",Vector3(0,.20,0),.42)
	flat("heart","#FFE3EA",X(Vector3(0,.150,.052)),Vector2(.110,.104),.016,"Shiny")
	bow(c("#F6CF6B","Shiny"),X(Vector3(.150,.330,.030),Vector3(0,0,-24)),.100)
func icon_toys()->void:
	toy_ball()
func icon_physics()->void:
	toy_jelly()

# --- menu pictures ---------------------------------------------------------
func icon_hub()->void:
	put(X(Vector3(0,.10,0),Vector3(-14,-16,0)),func():
		flat("square","#EE7F98",Transform3D.IDENTITY,Vector2(.15,.19),.030,"Shiny")
		flat("square","#FFF7E8",X(Vector3(.006,0,-.004)),Vector2(.146,.180),.026)
		star(c("#FFD45E","Shiny"),X(Vector3(0,.012,.020)),.090)
		smile(Vector3(0,.010,.036),.040)
		bow(c("#FFF7E8","Satin"),X(Vector3(0,.082,.022)),.060))
func icon_light()->void:
	lathe("#F28BA6",[0,0,.040,0,.044,.006,.012,.014,.009,.075,0,.075],"Shiny")
	lathe("#FFE79A",[.074,.072,.070,.078,.040,.140,.034,.142],"Shiny",10,.05)
	blob("#FFF6C8",Vector3(0,.090,0),Vector3(.050,.055,.050),"Glow")
	smile(Vector3(0,.098,.056),.040)
func icon_view()->void:
	flat("square","#8FCFC2",X(Vector3(0,.07,0)),Vector2(.17,.115),.050,"Shiny")
	for r in [[.044,"#FFF7E8",.046],[.034,"#5A3440",.056],[.020,"#8FB8F0",.064]]:blob(r[1],Vector3(0,.066,r[2]),Vector3(r[0]*2,r[0]*2,.030),"Shiny")
	blob("#FFFFFF",Vector3(.010,.078,.080),Vector3.ONE*.012)
	flat("square","#F28BA6",X(Vector3(-.045,.138,0)),Vector2(.042,.026),.024,"Shiny")
	flat("heart","#F36F8E",X(Vector3(.060,.108,.028)),Vector2(.026,.026),.008,"Shiny")
func icon_run()->void:
	blob("#F28BA6",Vector3(0,.040,.012),Vector3(.090,.066,.140),"Shiny")
	blob("#FFF7E8",Vector3(0,.016,.012),Vector3(.098,.026,.150))
	cord(c("#FFF7E8","Fluff"),ring(.036,24).map(func(p):return p+Vector3(0,.076,-.026)),.014,true)
	bow(c("#FFD45E","Satin"),X(Vector3(0,.074,.040),Vector3(-50,0,0)),.060)
func icon_use()->void:
	blob("#FFF7F2",Vector3(0,.075,0),Vector3(.130,.120,.060),"Fluff")
	flat("heart","#F28BA6",X(Vector3(0,.062,.030),Vector3(-6,0,0)),Vector2(.062,.054),.014,"Shiny")
	for i in 4:blob("#F28BA6",Vector3(-.045+.030*i,.108+.012*(1.-absf(i-1.5)/1.5),.026),Vector3(.024,.028,.018),"Shiny")
func icon_notebook()->void:
	put(X(Vector3(0,.09,0),Vector3(-10,18,-4)),func():
		flat("square","#A48AD0",Transform3D.IDENTITY,Vector2(.14,.18),.026,"Shiny")
		flat("square","#FFF7E8",X(Vector3(.006,0,.020)),Vector2(.112,.150),.016)
		for i in 5:cord(c("#CFE6F5"),[Vector3(-.034,.048-.022*i,.0300),Vector3(.046,.048-.022*i,.0300)],.0018)
		for i in 6:cord(c(GOLD,"Gold"),ring(.010,14).map(func(p):return Vector3(p.x-.068,.066-.026*i,p.z)),.0024,true,6))
	put(X(Vector3(.075,.085,.040),Vector3(0,0,-28)),func():
		cord(c("#FFD45E","Shiny"),[Vector3(0,-.055,0),Vector3(0,.055,0)],.0095,false,6)
		cord(c("#F7D9B5"),[Vector3(0,-.055,0),Vector3(0,-.066,0),Vector3(0,-.076,0)],[.0095,.006,.001],false,6)
		blob("#F28BA6",Vector3(0,.062,0),Vector3(.020,.018,.020)))
func icon_paint()->void:
	put(X(Vector3(0,.085,0),Vector3(-12,0,10)),func():
		blob("#E0AF78",V,Vector3(.190,.140,.022),"Shiny")
		for i in 6:blob(["#F36F8E","#FFD45E","#9BD39A","#7CC6E8","#B79AE6","#FFFFFF"][i],Vector3(cos(.3+i*.72)*.064,sin(.3+i*.72)*.044,.012),Vector3(.034,.030,.016),"Shiny"))
	put(X(Vector3(.055,.095,.030),Vector3(0,0,-36)),func():
		cord(c("#C98B5A","Shiny"),[Vector3(0,-.02,0),Vector3(0,.090,0)],[.006,.005,.004])
		cord(c(GOLD,"Gold"),[Vector3(0,-.036,0),Vector3(0,-.018,0)],.0075)
		blob("#F36F8E",Vector3(0,-.050,0),Vector3(.020,.036,.018)))
func icon_piano()->void:
	flat("square","#F7B4C2",X(Vector3(0,.075,-.010)),Vector2(.20,.13),.060,"Shiny")
	flat("square","#F7B4C2",up(Vector3(0,.040,.040)),Vector2(.20,.070),.026,"Shiny")
	for i in 7:flat("square","#FFFDF6",up(Vector3(-.078+.026*i,.056,.046)),Vector2(.024,.050),.010,"Shiny")
	for i in [0,1,3,4,5]:flat("square","#5A3440",up(Vector3(-.065+.026*i,.063,.036)),Vector2(.013,.030),.010,"Shiny")
	smile(Vector3(0,.102,.022),.044)
func icon_clean()->void:
	cord(c("#D9A066","Shiny"),[Vector3(.050,.20,0),Vector3(-.006,.080,0)],.0075)
	for i in 15:cord(c("#FFD98A" if i%2 else "#F3C46C"),smooth([Vector3(-.006,.082,0),Vector3(-.030+.004*(i-7),.045,.004*sin(i*2.)),Vector3(-.036+.0105*(i-7),.004,.012*sin(i*2.))],4),[.006,.007,.005])
	cord(c("#F36F8E","Satin"),ring(.020,20).map(func(p):return p+Vector3(-.012,.068,0)),.006,true)
	for i in 3:star(c("#FFF0A6","Shiny"),X(Vector3([.075,.095,-.080][i],[.06,.11,.10][i],.01)),[.036,.026,.030][i])
func icon_house()->void:
	lathe("#FFF1DC",[0,0,.056,0,.062,.020,.054,.090,0,.095],"Shiny",24,0.)
	lathe("#F07F97",[0,.078,.070,.076,.106,.086,.100,.118,.066,.156,.026,.178,0,.182],"Shiny",28,0.)
	for p in [Vector3(0,.142,.080),Vector3(-.062,.120,.066),Vector3(.064,.122,.060),Vector3(-.030,.168,.040),Vector3(.040,.164,.036)]:blob("#FFF7E8",p,Vector3(.034,.030,.022))
	flat("heart","#B98AD0",X(Vector3(0,.030,.058)),Vector2(.050,.056),.014,"Shiny")
	for k in [-1.,1.]:blob("#8FCFE8",Vector3(k*.036,.062,.044),Vector3(.022,.024,.014),"Shiny")
	for i in 9:puff(c("#8CC56F"),Vector3(-.080+.020*i,.006,.056),Vector3.ONE*.026,5)
func icon_mail()->void:
	flat("square","#FFF7E8",X(Vector3(0,.080,0),Vector3(-8,-10,0)),Vector2(.19,.13),.020,"Shiny")
	cord(c("#F28BA6"),[Vector3(-.086,.134,.016),Vector3(0,.076,.026),Vector3(.086,.134,.036)],.0040)
	flat("heart","#EE5B73",X(Vector3(0,.074,.026)),Vector2(.050,.046),.012,"Shiny")
func icon_games()->void:
	for i in 3:
		blob(["#A9DCC3","#FFD98A","#F9A9BC"][i],Vector3([0,.006,-.004][i],.034+.054*i,0),Vector3(.140-.022*i,.070,.110-.018*i),"Shiny")
		smile(Vector3([0,.006,-.004][i],.036+.054*i,.050-.008*i),.050-.006*i)
	star(c("#FFD45E","Shiny"),X(Vector3(0,.198,0)),.060)
func icon_photo()->void:
	put(X(Vector3(0,.09,0),Vector3(-8,0,8)),func():
		flat("square","#FFFDF6",Transform3D.IDENTITY,Vector2(.15,.18),.012)
		flat("square","#A9DCF0",X(Vector3(0,.018,.008)),Vector2(.124,.118),.010)
		blob("#FFE79A",Vector3(.034,.050,.020),Vector3(.034,.034,.010),"Shiny")
		for i in 3:blob("#8CC56F",Vector3(-.032+.032*i,-.024,.020),Vector3(.050,.036,.010))
		flat("heart","#EE5B73",X(Vector3(0,-.066,.008)),Vector2(.024,.024),.004,"Shiny"))
func icon_seek()->void:
	for k in [-1.,1.]:
		blob("#8CC56F",Vector3(k*.050,.040,.02),Vector3(.10,.080,.07))
		puff(c("#7DB573"),Vector3(k*.050,.052,.030),Vector3.ONE*.080,8)
	blob("#FFF7F2",Vector3(0,.096,-.010),Vector3(.096,.086,.076),"Fluff")
	for k in [-1.,1.]:blob("#FFF7F2",Vector3(k*.026,.160,-.014),Vector3(.026,.074,.024),"Fluff",Vector3(0,0,-k*10))
	smile(Vector3(0,.104,.030),.058)
func icon_garden()->void:
	lathe("#E58B5F",[0,0,.040,0,.056,.060,.064,.060,.064,.076,.052,.076,.050,.068,0,.068],"Shiny")
	smile(Vector3(0,.036,.050),.044)
	stem(Vector3(0,.068,0),Vector3(0,.130,0))
	for i in 7:petal(c("#F9A9BC"),X(Vector3(0,.150,.004),Vector3(0,0,i*51.4))*X(Vector3(0,.010,0)),.030,.040,.1)
	blob("#FFD45E",Vector3(0,.150,.010),Vector3(.030,.030,.018),"Shiny")
	for k in [-1.,1.]:leaf(c("#7DB573"),X(Vector3(0,.090,0),Vector3(0,0,-k*62)),.040)

# --- weather, seasons and parties -----------------------------------------
func thing_puddle()->void:
	for p in [[V,.30],[Vector3(.22,0,.08),.16],[Vector3(-.18,0,-.12),.14]]:
		put(X(p[0]),func():lathe("#A9D8EE",[0,.004,p[1]*.8,.007,p[1],.003,p[1]*1.02,0],"Shiny",9,.04))
	for r in [.10,.17]:cord(c("#FFFFFF","Shiny"),ring(r,30).map(func(p):return p+Vector3(.03,.009,.02)),.0028,true,5)
	leaf(c("#8CC56F"),X(Vector3(-.10,.014,.09),Vector3(-88,40,0)),.060)
func thing_leaves()->void:
	var tones:=["#E8894A","#F2B25A","#D9644E","#C98F58","#F6CF6B"]
	for i in 5:puff(c(tones[i]),Vector3(cos(i*1.26)*.12,.07,sin(i*1.26)*.12),Vector3(.24,.14,.24),8)
	puff(c("#E8894A"),Vector3(0,.15,0),Vector3(.26,.18,.26),9)
	for i in 34:
		var a:=i*2.4
		var r:=.06+.0105*i
		leaf(c(tones[i%5]),X(Vector3(cos(a)*r,maxf(.012,.27-r*.62),sin(a)*r),Vector3(-62+i%4*12,rad_to_deg(-a)+90,i*31)),.075)
	blob("#B9794E",Vector3(.07,.285,.05),Vector3(.040,.044,.040),"Shiny")
	blob("#8B5A3C",Vector3(.07,.305,.05),Vector3(.044,.020,.044))
func snow_ball(p:Vector3,s:float)->void:
	blob("#FFFFFF",p,Vector3.ONE*s,"Fluff")
	for i in 7:blob("#EAF4FC",p+Vector3(sin(i*2.4),-.2+.18*(i%3),cos(i*2.4)).normalized()*s*.47,Vector3.ONE*s*.16,"Shiny")
func thing_snow0()->void:
	snow_ball(Vector3(0,.13,0),.30)
	for i in 6:blob("#FFFFFF",Vector3(sin(i*1.05)*.20,.02,cos(i*1.05)*.20),Vector3(.13,.06,.13),"Fluff")
func thing_snow1()->void:
	thing_snow0()
	snow_ball(Vector3(0,.36,0),.23)
	for y in [.33,.40]:blob("#F28BA6",Vector3(0,y,.112),Vector3.ONE*.024,"Shiny")
func thing_snow2()->void:
	thing_snow1()
	snow_ball(Vector3(0,.55,0),.20)
	for k in [-1.,1.]:
		blob("#FFFFFF",Vector3(k*.050,.70,-.01),Vector3(.050,.17,.042),"Fluff",Vector3(0,0,-k*9))
		blob("#F9C6D2",Vector3(k*.050,.70,.008),Vector3(.026,.12,.022),"Soft",Vector3(0,0,-k*9))
		cord(c("#B9794E"),[Vector3(k*.10,.38,0),Vector3(k*.19,.43,.02),Vector3(k*.25,.50,.02)],[.009,.007,.004])
		cord(c("#B9794E"),[Vector3(k*.19,.43,.02),Vector3(k*.25,.42,.03)],[.006,.005,.003])
	smile(Vector3(0,.545,.096),.090)
	blob("#F2944E",Vector3(0,.545,.115),Vector3(.018,.018,.050),"Shiny")
	cord(c("#EE5F6E","Fluff"),ring(.098,30).map(func(p):return p+Vector3(0,.455,0)),.022,true)
	cord(c("#EE5F6E","Fluff"),[Vector3(.05,.455,.09),Vector3(.07,.38,.12),Vector3(.065,.31,.125)],.019)
func thing_blossoms()->void:
	for i in 13:
		var a:=i*2.4
		var r:=.055*sqrt(i)
		var h:=.10+.05*(i%3)
		var at:=Vector3(cos(a)*r,0,sin(a)*r)
		stem(at,at+Vector3(0,h,0))
		leaf(c("#7DB573"),X(at+Vector3(0,h*.45,0),Vector3(0,i*50,-60)),.050)
		if i%3==0:rose(c(["#F28BA6","#FFB6A0"][i%2]),X(at+Vector3(0,h,0),Vector3(-60,i*40,0)),.068)
		elif i%3==1:daisy(c("#FFFFFF"),c("#F6CF6B"),X(at+Vector3(0,h,0),Vector3(-66,i*70,0)),.064)
		else:blossom(c("#B79AE6"),c("#FFE79A"),X(at+Vector3(0,h,0),Vector3(-60,i*25,0)),.064)
	for i in 12:puff(c("#8CC56F"),Vector3(sin(i*2.4),0,cos(i*2.4))*.052*sqrt(i)+Vector3(0,.014,0),Vector3(.12,.06,.12),6)
func thing_pinwheel()->void:
	cord(c("#FFF7E8","Shiny"),[V,Vector3(0,.62,0)],.011)
	for i in 5:cord(c("#F28BA6","Shiny"),[Vector3(0,.06+.11*i,.011),Vector3(0,.09+.11*i,.011)],.0045)
	for i in 6:puff(c("#8CC56F"),Vector3(sin(i*1.05)*.06,.012,cos(i*1.05)*.06),Vector3(.09,.05,.09),6)
func thing_wheel()->void: # the part that turns
	for i in 8:petal(c(["#F28BA6","#FFD45E","#9BD9C0","#A48AD0"][i%4],"Shiny"),X(V,Vector3(0,0,i*45))*X(Vector3(.012,.012,.004*(i%2)),Vector3(0,24,0)),.095,.17,.35)
	blob("#FFF7E8",Vector3(0,0,.020),Vector3(.046,.046,.026),"Shiny")
	smile(Vector3(0,0,.030),.032)
func thing_melon()->void:
	put(X(Vector3(0,.012,0)),func():plate("#FFF7E8",.20))
	for i in 3:
		put(X(Vector3((i-1)*.085,.030,.02*(i%2)),Vector3(-6,(i-1)*14,0)),func():
			pad(c("#6FB36A","Shiny"),"heart",X(Vector3(0,.075,-.004)),Vector2(.17,.17),.030,30,true)
			pad(c("#EE5F6E"),"heart",X(Vector3(0,.080,0)),Vector2(.145,.145),.040,30,true)
			for n in 5:blob("#5A3440",Vector3([-.03,.03,0,-.015,.018][n],[.10,.10,.08,.055,.05][n],.021),Vector3(.007,.012,.005),"Shiny"))
func thing_rainbow()->void:
	for i in 6:
		var r:=1.30-.085*i
		cord(c(["#F48C9B","#FBB982","#FFE28A","#A6DDB0","#9CCDF2","#C3AEEB"][i]),range(33).map(func(n):return Vector3(cos(PI*n/32.)*r,sin(PI*n/32.)*r,0)),.043,false,8)
	for k in [-1.,1.]:
		for i in 5:blob("#FFFFFF",Vector3(k*(1.08+[-.24,-.08,.10,.26,.02][i]),[.05,.14,.16,.05,.02][i],.03),Vector3.ONE*[.26,.32,.32,.26,.40][i],"Fluff")
	smile(Vector3(-1.06,.10,.235),.13)
func thing_cloud()->void:
	for p in [[0.,.0,.36],[-.21,-.03,.26],[.22,-.02,.28],[-.09,.10,.26],[.11,.10,.25]]:blob("#FFFFFF",Vector3(p[0],p[1],0),Vector3.ONE*p[2],"Fluff")
	smile(Vector3(0,.0,.178),.10)
func thing_lantern()->void:
	lathe("#FFE0A6",[0,0,.040,.004,.075,.040,.086,.085,.072,.132,.040,.165,0,.168],"Glow",12,.03)
	for y in [.004,.166]:put(X(Vector3(0,y,0)),func():lathe("#F28BA6",[0,-.006,.044,-.006,.046,.006,0,.008],"Shiny"))
	cord(c("#F28BA6","Satin"),[Vector3(0,-.002,0),Vector3(0,-.075,0)],[.008,.006,.003])
	smile(Vector3(0,.084,.086),.055,"#8B5A3C")
# A quilt with a cake stand, a teapot and little treats round the edge.
func thing_party()->void:
	put(X(Vector3(0,.004,0)),func():lathe("#F7A8BD",[0,.010,.50,.010,.545,.014,.560,.006,.560,0],"Soft",18,.025))
	put(X(Vector3(0,.014,0)),func():lathe("#FFE0C4",[0,.004,.40,.004,.42,.001],"Soft",18,.02))
	for i in 18:
		var a:=TAU*i/18.
		if i%2:flat("heart","#FFF7E8",up(Vector3(sin(a)*.475,.021,cos(a)*.475),-rad_to_deg(a)),Vector2(.060,.056),.008)
		else:blossom(c("#FFD9A0"),c("#F28BA6"),X(Vector3(sin(a)*.475,.024,cos(a)*.475),Vector3(-90,0,0)),.030)
	lathe("#FFF7E8",[0,.018,.070,.018,.074,.026,.020,.046,.016,.330,0,.335],"Shiny")
	for t in [[.075,.165],[.175,.125],[.275,.085]]:
		put(X(Vector3(0,t[0],0)),func():lathe("#CDEBE2",[0,0,t[1]*.8,0,t[1],.012,t[1]*1.03,.022,t[1]*.98,.022,t[1]*.8,.008,0,.008],"Shiny",16,.03))
	for i in 7:
		var a:=TAU*i/7.
		cookie_heart("#E9B777",up(Vector3(sin(a)*.122,.098,cos(a)*.122),-rad_to_deg(a)),.044,["#F9A9BC","#FFF7E8"][i%2])
	for i in 5:
		var a:=TAU*i/5.
		blob(["#F9A9BC","#CDE7B0","#FFE28A","#C3AEEB","#FFC9A0"][i],Vector3(sin(a)*.086,.205,cos(a)*.086),Vector3(.050,.040,.050),"Shiny")
		blob("#FFFFFF",Vector3(sin(a)*.086,.205,cos(a)*.086),Vector3(.053,.012,.053))
	for i in 3:straw_berry(Vector3(sin(TAU*i/3.)*.048,.312,cos(TAU*i/3.)*.048),.040)
	bow(c("#F28BA6","Satin"),X(Vector3(0,.350,.004)),.070)
	put(X(Vector3(.255,.018,.02),Vector3(0,24,0)),func():
		lathe("#F9C6D2",[0,0,.050,0,.056,.010,.086,.040,.092,.075,.074,.115,.044,.128,0,.130],"Shiny")
		lathe("#FFF7E8",[0,.127,.046,.128,.040,.144,.010,.152,0,.166],"Shiny")
		cord(c("#F9C6D2","Shiny"),[Vector3(.070,.050,0),Vector3(.120,.070,0),Vector3(.140,.125,0)],[.018,.013,.010])
		cord(c("#F9C6D2","Shiny"),[Vector3(-.080,.095,0),Vector3(-.140,.105,0),Vector3(-.135,.045,0),Vector3(-.082,.040,0)],.010)
		smile(Vector3(0,.070,.092),.060)
		daisy(c("#FFFFFF"),c("#F6CF6B"),X(Vector3(.030,.110,.066),Vector3(-20,20,0)),.022))
	for i in 3:
		var a:=PI+(i-1)*1.0
		put(X(Vector3(sin(a)*.30,.018,cos(a)*.30)),func():
			lathe("#FFF7E8",[0,0,.052,0,.066,.008,.060,.010,0,.006],"Shiny")
			lathe(["#CDEBE2","#FFE28A","#C3AEEB"][i],[0,.010,.022,.010,.036,.030,.040,.058,.036,.058,.030,.030,0,.018],"Shiny")
			blob("#C98B5A",Vector3(0,.050,0),Vector3(.066,.006,.066),"Shiny"))
func thing_bunting()->void: # one metre of flags
	var hang:=func(k:float)->Vector3:return Vector3(k-.5,-.10*4.*k*(1.-k),0)
	cord(c("#FFF7E8"),range(17).map(func(i):return hang.call(i/16.)),.006)
	for i in 7:
		var p:Vector3=hang.call((i+.5)/7.)
		if i%2:flat("heart",["#F28BA6","#A48AD0","#FFB59A"][i/2],X(p+Vector3(0,-.050,0)),Vector2(.085,.085),.012)
		else:star(c(["#FFD45E","#9BD9C0","#8FB8F0","#FFD45E"][i/2]),X(p+Vector3(0,-.048,0)),.095)

func thing_charm_spring()->void:
	cord(c("#FFF7E8"),[Vector3(0,.02,0),Vector3(0,-.07,0)],.004)
	blossom(c("#F9A9BC"),c("#F6CF6B"),X(Vector3(0,-.11,.01)),.075)
	for k in [-1.,1.]:leaf(c("#8CC56F"),X(Vector3(k*.02,-.15,0),Vector3(0,0,-k*110)),.060)
func thing_charm_summer()->void:
	cord(c("#FFF7E8"),[Vector3(0,.02,0),Vector3(0,-.05,0)],.004)
	for i in 9:petal(c("#FFB95E"),X(Vector3(0,-.115,0),Vector3(0,0,i*40))*X(Vector3(0,.040,0)),.026,.034,.1)
	blob("#FFD45E",Vector3(0,-.115,.004),Vector3(.090,.090,.034),"Shiny")
	smile(Vector3(0,-.115,.021),.048)
func thing_charm_autumn()->void:
	cord(c("#FFF7E8"),[Vector3(0,.02,0),Vector3(0,-.06,0)],.004)
	for i in 3:leaf(c(["#D9644E","#F2B25A","#E8894A"][i]),X(Vector3(0,-.055,.006*i),Vector3(0,0,180+(i-1)*38)),.110)
	for k in [-1.,1.]:blob("#D9405A",Vector3(k*.014,-.064,.022),Vector3.ONE*.022,"Shiny")
func thing_charm_winter()->void:
	cord(c("#FFF7E8"),[Vector3(0,.02,0),Vector3(0,-.05,0)],.004)
	snowflake(c("#BFE3F7","Shiny"),X(Vector3(0,-.12,.006)),.075)
	blob("#FFFFFF",Vector3(0,-.12,.012),Vector3.ONE*.022,"Shiny")
func icon_weather()->void:
	blob("#FFD45E",Vector3(.035,.115,-.03),Vector3(.10,.10,.05),"Shiny")
	for i in 9:petal(c("#FFB95E","Shiny"),X(Vector3(.035,.115,-.035),Vector3(0,0,i*40))*X(Vector3(0,.064,0)),.024,.034,.1)
	for p in [[-.01,.060,.095],[-.060,.050,.070],[.045,.050,.075],[-.030,.085,.070]]:blob("#FFFFFF",Vector3(p[0],p[1],.02),Vector3.ONE*p[2],"Fluff")
	smile(Vector3(-.008,.060,.068),.044)
	for i in 3:blob("#7CC6E8",Vector3(-.050+.045*i,.004-.008*(i%2),.03),Vector3(.014,.024,.014),"Shiny")
func icon_party()->void:
	put(X(V,V,.42),func():
		put(X(Vector3(-.10,0,0),V),func():
			lathe("#F9C6D2",[0,0,.090,0,.100,.018,.155,.072,.166,.135,.133,.207,.080,.230,0,.234],"Shiny")
			lathe("#FFF7E8",[0,.229,.083,.230,.072,.260,.018,.274,0,.300],"Shiny")
			cord(c("#F9C6D2","Shiny"),[Vector3(.126,.09,0),Vector3(.216,.126,0),Vector3(.252,.225,0)],[.032,.023,.018])
			cord(c("#F9C6D2","Shiny"),[Vector3(-.144,.171,0),Vector3(-.252,.189,0),Vector3(-.243,.081,0),Vector3(-.148,.072,0)],.018)
			smile(Vector3(0,.126,.166),.110))
		put(X(Vector3(.24,0,.12)),func():
			lathe("#CDEBE2",[0,0,.05,0,.085,.06,.092,.13,.084,.13,.07,.06,0,.04],"Shiny")
			blob("#C98B5A",Vector3(0,.115,0),Vector3(.15,.012,.15),"Shiny"))
		flat("heart","#F36F8E",X(Vector3(.22,.32,0),Vector3(0,0,-14)),Vector2(.10,.10),.03,"Shiny"))
func icon_music()->void:
	flat("square","#A48AD0",X(Vector3(0,.045,0)),Vector2(.17,.085),.085,"Shiny")
	flat("square","#C3AEEB",X(Vector3(0,.125,-.050),Vector3(-24,0,0)),Vector2(.17,.10),.018,"Shiny")
	smile(Vector3(0,.045,.048),.050)
	blob("#FFF7F2",Vector3(0,.115,0),Vector3(.034,.050,.030),"Fluff")
	for k in [-1.,1.]:blob("#FFF7F2",Vector3(k*.010,.150,0),Vector3(.011,.034,.010),"Fluff",Vector3(0,0,-k*10))
	for i in 2:
		var x:=Vector3([-.072,.074][i],[.155,.165][i],.03)
		blob("#F36F8E",x,Vector3(.028,.021,.014),"Shiny",Vector3(0,0,20))
		cord(c("#F36F8E","Shiny"),[x+Vector3(.012,.002,0),x+Vector3(.012,.056,0),x+Vector3(.030,.044,0)],.0036)
func icon_routine()->void:
	put(X(Vector3(0,.09,0),Vector3(-6,0,0)),func():
		pad(c("#F9A9BC","Shiny"),"circle",X(V),Vector2(.18,.18),.05,40,true)
		pad(c("#FFFDF6"),"circle",X(Vector3(0,0,.032)),Vector2(.142,.142),.03,40,true)
		for i in 12:blob("#F36F8E" if i%3==0 else "#D9C2CF",Vector3(sin(TAU*i/12.)*.060,cos(TAU*i/12.)*.056,.048),Vector3.ONE*(.012 if i%3==0 else .007),"Shiny")
		cord(c("#5A3440","Shiny"),[Vector3(0,0,.054),Vector3(-.026,.022,.053)],.0045)
		cord(c("#5A3440","Shiny"),[Vector3(0,0,.054),Vector3(.010,.046,.051)],.0036)
		for k in [-1.,1.]:
			blob("#FFD45E",Vector3(k*.056,.092,0),Vector3(.060,.046,.044),"Shiny",Vector3(0,0,-k*28))
			blob("#FFD45E",Vector3(k*.056,-.092,0),Vector3(.024,.030,.024),"Shiny"))
