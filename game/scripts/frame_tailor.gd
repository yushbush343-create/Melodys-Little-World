extends "res://scripts/story_tailor.gd"
## Carves the picture frames. Each design follows the edge of any shape, so a
## heart gets its roses just like a square does. PA, PB and PC can be dyed.
const Frames := preload("res://play/frame_data.gd")
var rim_:PackedVector2Array
var high:float # the top and side of this shape
var wide:float
var shape_:String

func make(kind:String,id:String)->Node3D:
	if kind=="icon" and id=="frames":return _icon()
	if kind!="frame":return super(kind,id)
	start({"Strawberry":"#E9394F","Seeds":"#FFE39A","Leaves":"#6FAE62","Candy white":"#FFFAF5","Candy swirl":"#F0718D"})
	on("Stand")
	shape_=id.get_slice("_",1)
	rim_=Frames.outline(shape_,120)
	wide=Frames.SHAPES[shape_][1]*.5
	high=rim_[0].y
	call("frame_design_"+id.get_slice("_",0))
	finish()
	for m in piece.find_children("*","MeshInstance3D",true,false):m.layers=1
	return piece

func _icon()->Node3D:
	var made:=make("frame","daisy_wide")
	var paper:=MeshInstance3D.new()
	paper.mesh=QuadMesh.new()
	paper.mesh.size=Vector2(.80,.60)
	paper.mesh.material=_material("Soft sky",Color("#BFE3F5"))
	made.add_child(paper)
	return made

# --- around the rim_ ---------------------------------------------------------------
func out_(t:float)->Vector2: # which way is out
	var i:=int(fposmod(t,1.)*120.)
	var way:Vector2=rim_[(i+1)%120]-rim_[(i+119)%120]
	return Vector2(-way.y,way.x).normalized()
func p(t:float,off:=0.,z:=.03)->Vector3:
	var k:=fposmod(t,1.)*120.
	var q:Vector2=rim_[int(k)%120].lerp(rim_[(int(k)+1)%120],k-int(k))+out_(t)*off
	return Vector3(q.x,q.y,z)
func facing(t:float,off:=0.,z:=.03,spin:=0.)->Transform3D: # local up points away from the picture
	var o:=out_(t)
	return X(p(t,off,z),Vector3(0,0,rad_to_deg(atan2(-o.x,o.y))+spin))
func loop_(off:=0.,z:=.03,n:=96)->Array:return range(n).map(func(i):return p(float(i)/n,off,z))
func some(t:float,to:float,off:=0.,z:=.03,n:=24)->Array:return range(n).map(func(i):return p(lerpf(t,to,i/(n-1.)),off,z))
func rail(part:String,off:=.025,thick:=.030,z:=.022,sides:=8)->void:cord(part,loop_(off,z),thick,true,sides)
func each(n:int,go:Callable,from:=0.)->void:
	for i in n:go.call(from+float(i)/n,i)
func side(k:float)->float: # where the rim_ is furthest right (k 1) or left
	var best:=0
	for i in 120:
		if rim_[i].x*k>rim_[best].x*k+.0001:best=i
	return best/120.
func hi(x:float)->float: # the upper edge, this far from the middle
	if shape_ in ["round","heart"]:x*=.78
	var best:=0
	for i in 120:
		if rim_[i].y>=-.02 and absf(rim_[i].x-x*wide)<absf(rim_[best].x-x*wide):best=i
	return best/120.
func lo(x:float)->float:
	if shape_ in ["round","heart"]:x*=.70
	var best:=60
	for i in 120:
		if rim_[i].y<0. and absf(rim_[i].x-x*wide)<absf(rim_[best].x-x*wide):best=i
	return best/120.
## Little eyes, a smile and two blushes.
func frame_smile(at_:Vector3,size:float,ink:="#47283C")->void:
	for s in [-1.,1.]:
		ball(c(ink,"Shiny"),at_+Vector3(s*.30,0,0)*size,Vector3(.13,.17,.07)*size,6)
		ball(c("#FFFFFF","Shiny"),at_+Vector3(s*.30+.04,.05,.04)*size,Vector3.ONE*.05*size,4)
		ball(c("#F59BB0"),at_+Vector3(s*.52,-.16,-.02)*size,Vector3(.20,.11,.04)*size,6)
	cord(c(ink),[Vector3(-.12,-.13,0),Vector3(-.06,-.20,.01),Vector3(0,-.15,.01),Vector3(.06,-.20,.01),Vector3(.12,-.13,0)].map(func(v):return at_+v*size),.022*size,false,5)
func drips(part:String,n:int,thick:float)->void: # runs down from the upper edge
	for i in n:
		var t:=hi(lerpf(-.88,.88,i/(n-1.)))
		var long:=thick*(1.4+2.2*absf(sin(i*2.3+.6)))
		var q:=p(t,.012,.046)
		cord(part,[q,q+Vector3(0,-long*.5,.004),q+Vector3(0,-long,0)],[thick*.50,thick*.40,thick*.52],false,7)
		ball(part,q+Vector3(0,-long,0),Vector3.ONE*thick*1.12,7)

## A star with just enough corners, for the little ones.
func spark(part:String,x:Transform3D,size:float)->void:
	pad(part,"star",x,Vector2(size,size),size*.17,40 if size>.1 else 10)

# --- the designs --------------------------------------------------------------------
func frame_design_ribbon()->void:
	rail(a("Satin"))
	rail(b(),.050,.008,.036,6)
	each(40,func(t,_i):cord(b(),some(t,t+.011,.025,.053,3),.0035,false,4))
	each(16,func(t,_i):ball(c("#FFFAF5","Pearl"),p(t,.060,.030),Vector3.ONE*.017,6),.03)
	bow(a("Satin"),X(p(0.,.045,.075)),.30,b("Satin"),1.1)
	pad(e("Gold"),"heart",X(p(0.,.045,.112)),Vector2(.055,.052),.02,20)
	bow(b("Satin"),X(p(lo(.8),.03,.062),Vector3(0,0,24)),.11,a("Satin"))
func frame_design_daisy()->void:
	for k in 2:cord(a() if k else c("#8DB873"),range(96).map(func(i):return p(i/96.,.026+.016*sin(i*TAU/12.+PI*k),.026+.014*cos(i*TAU/12.+PI*k))),.011,true,6)
	each(14,func(t,i):
		pad(b(),"flower",facing(t,.026,.050,i*23.),Vector2.ONE*(.085 if i%2 else .066),.014,20)
		ball(e(),p(t,.026,.064),Vector3(.030,.030,.018),7)
		leaf(c("#7DB874"),facing(t+.036,.030,.040,40. if i%2 else -50.),.050))
	daisy(b(),e(),X(p(hi(-.9),.035,.066),Vector3(0,0,15)),.17)
	frame_smile(p(hi(-.9),.035,.088),.045)
	charm("bee",p(hi(.62),.075,.07),.085,Vector3(0,0,-12))
func frame_design_biscuit()->void:
	each(44,func(t,_i):ball(a(),p(t,.046,.018),Vector3(.036,.036,.030),6))
	rail(a(),.026,.032,.020)
	rail(b("Satin"),.024,.021,.038)
	drips(b("Satin"),7,.026)
	var bits:=["#F28BA6","#FFD36B","#7CB8E8","#9C82D6","#8CCBB1"]
	each(36,func(t,i):
		var q:=p(t,.024+.010*sin(i*2.9),.060)
		var w:=Vector3(cos(i*2.1),sin(i*2.1),0)*.009
		cord(c(bits[i%5],"Candy"),[q-w,q,q+w],.0045,false,5))
	charm("strawberry",p(hi(-.62),.05,.080),.13,Vector3(0,0,14))
	charm("cookie",p(lo(.82),.03,.074),.12)
	pad(e("Satin"),"heart",X(p(hi(.72),.035,.066),Vector3(0,0,-14)),Vector2(.075,.07),.022,22)
func frame_design_cloud()->void:
	rail(a("Satin"),.018,.024)
	each(20,func(t,i):ball(b("Fluff"),p(t,.040,.032),Vector3(1.,.9,.75)*(.082 if i%2 else .064),8))
	puff(b("Fluff"),p(lo(-.8),.025,.058),Vector3(.20,.15,.10))
	frame_smile(p(lo(-.8),.025,.118),.075)
	moon(e("Satin"),X(p(hi(.84),.055,.070),Vector3(0,0,-20)),.15)
	for i in 3:
		var q:=p(hi(-.66+.5*i),.020,.060)
		cord(c("#FFFAF5"),[q,q+Vector3(0,-.030-.018*(i%2),0)],.0022,false,4)
		spark(e("Glow"),X(q+Vector3(0,-.055-.018*(i%2),.0),Vector3(0,0,i*12.)),.052)
func frame_design_bunny()->void:
	rail(a("Fluff"),.030,.036)
	rail(b(),.004,.010,.044,6)
	for s in [-1.,1.]:
		var q:=p(hi(s*.34),.040,.030)
		pad(a("Fluff"),"drop",X(q+Vector3(s*.016,.090,0),Vector3(0,0,180.-s*12.)),Vector2(.11,.26),.030,24,true)
		pad(b(),"drop",X(q+Vector3(s*.016,.082,.026),Vector3(0,0,180.-s*12.)),Vector2(.062,.18),.010,20)
		var paw:=p(lo(s*.52),.006,.060)
		ball(a("Fluff"),paw,Vector3(.10,.085,.060),9)
		for k in 3:ball(b(),paw+Vector3((k-1)*.024,.018-.006*absf(k-1.),.028),Vector3.ONE*.017,5)
		ball(b(),paw+Vector3(0,-.014,.028),Vector3(.036,.026,.014),6)
	bow(e("Satin"),X(p(hi(.34),.052,.082),Vector3(0,0,-14)),.14)
	puff(a("Fluff"),p(side(1.),.055,.030),Vector3.ONE*.085,7)
	frame_smile(p(0.,.032,.064),.075)
func frame_design_kitty()->void:
	rail(a("Fluff"),.030,.035)
	each(18,func(t,_i):cord(b(),some(t,t+.010,.040,.050,3),.006,false,5),.02)
	for s in [-1.,1.]:
		var x:=X(p(hi(s*.62),.058,.030),Vector3(0,0,-s*14.))
		put(x,func():
			cord(a("Fluff"),[Vector3(-.055,-.02,0),Vector3(-.018,.085,0),Vector3(.018,.085,0),Vector3(.055,-.02,0)],[.022,.016,.016,.022],false,7)
			pad(b(),"heart",X(Vector3(0,.022,.004),Vector3(0,0,180)),Vector2(.072,.088),.016,18))
		var paw:=p(lo(s*.45),.0,.062)
		ball(a("Fluff"),paw,Vector3(.095,.080,.058),9)
		pad(e(),"heart",X(paw+Vector3(0,-.010,.027),Vector3(0,0,180)),Vector2(.032,.028),.006,14)
		for k in 3:ball(e(),paw+Vector3((k-1)*.023,.020-.006*absf(k-1.),.026),Vector3.ONE*.015,5)
	var q:=p(side(1.),.045,.03)
	cord(a("Fluff"),[q+Vector3(-.01,-.10,0),q+Vector3(.05,-.07,.01),q+Vector3(.065,.01,.02),q+Vector3(.03,.07,.03),q+Vector3(.06,.12,.03)],[.022,.021,.020,.020,.014],false,8)
	frame_smile(p(0.,.030,.064),.075)
	ball(c("#F6CF6B","Gold"),p(lo(0.),.045,.060),Vector3.ONE*.05,9)
	cord(c("#8A5A2B"),[p(lo(0.),.045,.088)+Vector3(-.014,0,0),p(lo(0.),.045,.088)+Vector3(.014,0,0)],.003,false,4)
func frame_design_shell()->void:
	each(54,func(t,i):pad(a("Satin"),"scallop",facing(t,.030+.018*(i%2),.022+.010*(1-i%2)),Vector2(.050,.050),.012,10))
	rail(b("Pearl"),.004,.009,.036,6)
	charm("shell",p(hi(-.85),.040,.074),.15,Vector3(0,0,20))
	charm("starfish",p(hi(.80),.045,.074),.14,Vector3(0,0,-15))
	charm("shell",p(lo(.84),.035,.074),.12,Vector3(0,0,-25))
	each(18,func(t,i):ball(e("Pearl"),p(t,.030+.022*sin(i*2.),.054),Vector3.ONE*(.014+.010*(i%3)/2.),6),.01)
	charm("whale",p(lo(-.62),.045,.080),.14)
func frame_design_rose()->void:
	for k in 2:cord(a(),range(96).map(func(i):return p(i/96.,.026+.013*sin(i*TAU/16.+PI*k),.026+.012*cos(i*TAU/16.+PI*k))),.009,true,6)
	each(22,func(t,i):leaf(a() if i%2 else c("#6FAE62"),facing(t,.028,.036,70. if i%2 else -70.),.055))
	for spec in [[hi(-.9),.12,0],[hi(-.52),.085,1],[lo(.9),.12,0],[lo(.52),.085,1]]:
		rose((e("Velvet") if spec[2] else b("Velvet")),X(p(spec[0],.028,.050)),spec[1])
	each(9,func(t,i):ball(b() if i%2 else e(),p(t,.050,.045),Vector3(.026,.030,.026),6),.06)
	charm("butterfly",p(hi(.7),.060,.080),.11,Vector3(0,0,-18))
func frame_design_candy()->void:
	rail(b("Candy"),.026,.030)
	for k in 2:
		cord(a("Candy"),range(192).map(func(i):
			var t:float=i/192.
			var w:float=TAU*i/192.*14.+PI*k
			return p(t,.026+.029*cos(w),.022+.029*sin(w))),.0085,true,5)
	for s in [-1.,1.]:
		candy(X(p(hi(s*.9),.03,.072),Vector3(0,0,-s*35.)),.15)
		ball(e("Candy"),p(lo(s*.62),.030,.064),Vector3.ONE*.050,9)
	charm("lollipop",p(lo(.92),.045,.080),.17,Vector3(0,0,-24))
	bow(e("Satin"),X(p(0.,.040,.070)),.17)
	charm("gummy",p(lo(-.9),.03,.080),.12,Vector3(0,0,12))
func frame_design_star()->void:
	rail(a("Satin"),.022,.026)
	rail(b("Gold"),.050,.007,.034,6)
	rail(b("Gold"),.0,.006,.038,6)
	each(16,func(t,i):spark(b("Glow") if i%2 else e("Satin"),facing(t,.026,.052,i*17.),.060 if i%2 else .036))
	spark(b("Glow"),X(p(hi(.8),.05,.088),Vector3(0,0,-12)),.19)
	frame_smile(p(hi(.8),.05,.112),.055)
	for k in 3:cord([b("Glow"),e("Satin"),b("Glow")][k],[p(hi(.66),.075-.02*k,.060),p(hi(.4),.082-.022*k,.062),p(hi(.05),.076-.022*k,.055),p(hi(-.3),.062-.018*k,.045)],[.009,.007,.004,.001],false,6)
func frame_design_mushroom()->void:
	for k in 3:cord(a() if k else c("#A8744A"),range(96).map(func(i):return p(i/96.,.026+.011*sin(i*.52+TAU*k/3.),.024+.011*cos(i*.47+TAU*k/3.))),.013,true,6)
	each(12,func(t,i):leaf(e(),facing(t,.040,.036,30. if i%2 else -40.),.055))
	var cap:=func(t:float,size:float)->void:
		put(X(p(t,.020,.052)),func():
			ball(c("#FFF1DF"),Vector3(0,-.10,0)*size,Vector3(.34,.60,.34)*size,8)
			turn(b("Satin"),[Vector2(0,.52),Vector2(.30,.44),Vector2(.50,.20),Vector2(.52,.05),Vector2(.30,.02),Vector2(0,.06)].map(func(v):return v*size),14)
			for i in 6:ball(c("#FFFAF5"),Vector3(sin(i*1.05-2.6)*.36,.20+.18*((i*3)%4)/3.,.34)*size,Vector3(.13,.13,.09)*size,5))
	cap.call(lo(-.86),.16)
	cap.call(lo(-.58),.105)
	cap.call(lo(.90),.12)
	charm("snail",p(hi(.45),.070,.06),.15)
	charm("acorn",p(hi(-.86),.03,.070),.11,Vector3(0,0,15))
	each(5,func(t,i):cord(a("Glow"),[p(t,.06,.03),p(t,.075,.045),p(t,.062,.055)],.002,false,4),.1)
func frame_design_castle()->void:
	each(34,func(t,i):pad(a() if i%3 else c("#C7B2E8"),"square",facing(t,.026,.020),Vector2(.075,.056),.026,12))
	rail(e("Gold"),-.002,.006,.034,6)
	for s in [-1.,1.]:
		put(X(p(hi(s*.94),.01,.045)),func():
			turn(a(),[Vector2(.050,-.10),Vector2(.046,.06),Vector2(.060,.075),Vector2(.060,.10),Vector2(0,.10)],14)
			turn(b("Satin"),[Vector2(.074,.098),Vector2(.040,.16),Vector2(.0,.24)],14)
			cord(e("Gold"),[Vector3(0,.23,0),Vector3(0,.30,0)],.004,false,5)
			pad(b("Satin"),"heart",X(Vector3(.030,.280,0),Vector3(0,0,90)),Vector2(.045,.05),.006,16,true)
			pad(c("#47283C"),"drop",X(Vector3(0,.005,.046)),Vector2(.034,.052),.004,14)
			for i in 3:ball(c("#7DB874"),Vector3(.03*(i-1),-.09,.045),Vector3.ONE*.034,6))
	pad(e("Glow"),"heart",X(p(0.,.045,.070)),Vector2(.11,.105),.03,26)
	charm("dragon",p(lo(.5),.035,.080),.15)
	charm("rose",p(lo(-.8),.03,.070),.10)
func frame_design_choco()->void:
	each(30,func(t,i):
		pad(a("Satin"),"square",facing(t,.026,.018),Vector2(.084,.064),.030,14)
		pad(b("Satin") if i%5==2 else a("Shiny"),"heart" if i%5==2 else "square",facing(t,.026,.044),Vector2(.036,.032),.010,12))
	drips(a("Shiny"),8,.028)
	charm("strawberry",p(hi(-.84),.045,.085),.13,Vector3(0,0,16))
	ball(e("Cherry"),p(hi(.8),.050,.080),Vector3.ONE*.070,10)
	cord(c("#7DB874"),[p(hi(.8),.080,.080),p(hi(.8),.115,.085)+Vector3(.02,0,0)],.004,false,5)
	puff(b("Fluff"),p(hi(.8),.020,.060),Vector3(.13,.075,.06),7)
	charm("donut",p(lo(.82),.03,.080),.13)
func frame_design_lace()->void:
	each(30,func(t,_i):
		pad(b(),"scallop",facing(t,.052,.016),Vector2(.072,.072),.008,14)
		ball(a("Pearl"),p(t,.076,.024),Vector3.ONE*.013,5)
		ball(e(),p(t,.050,.026),Vector3(.016,.016,.008),5))
	rail(a("Satin"),.016,.020)
	each(48,func(t,_i):ball(c("#FFFAF5","Pearl"),p(t,.014,.040),Vector3.ONE*.013,5))
	pad(e("Porcelain"),"circle",X(p(0.,.045,.050)),Vector2(.13,.155),.020,28)
	charm("bunny",p(0.,.045,.076),.085)
	each(20,func(t,_i):ball(c("#EDC062","Gold"),p(0.,.045,.058)+Vector3(sin(TAU*t)*.068,cos(TAU*t)*.081,0),Vector3.ONE*.013,5))
	for s in [-1.,1.]:bow(e("Satin"),X(p(lo(s*.86),.03,.056),Vector3(0,0,s*25.)),.13)
func frame_design_honey()->void:
	each(30,func(t,i):
		cord(a("Satin"),range(6).map(func(k):return p(t,.030+.018*(i%2),.026)+Vector3(sin(TAU*k/6.),cos(TAU*k/6.),0)*.030),.0075,true,5)
		if i%3:ball(b("Shiny"),p(t,.030+.018*(i%2),.020),Vector3(.046,.046,.022),6))
	rail(a("Satin"),.006,.014,.026,7)
	drips(b("Shiny"),8,.024)
	charm("honeypot",p(lo(-.82),.035,.080),.16)
	charm("bee",p(hi(.78),.065,.080),.11,Vector3(0,0,-15))
	charm("bee",p(side(1.)+.03,.050,.080),.075,Vector3(0,0,20))
	pad(e(),"flower",X(p(lo(.84),.03,.060)),Vector2.ONE*.11,.016,20)
	ball(b(),p(lo(.84),.03,.078),Vector3(.036,.036,.02),7)
func frame_design_moon()->void:
	rail(a("Velvet"),.026,.030)
	each(22,func(t,i):spark(b("Glow"),facing(t,.020+.020*(i%2),.050,i*31.),.018+.012*(i%3)))
	moon(b("Satin"),X(p(hi(-.84),.055,.075),Vector3(0,0,18)),.22)
	charm("dreamsheep",p(hi(.30),.072,.070),.15)
	pad(b("Satin"),"cloud",X(p(lo(.78),.030,.056)),Vector2(.17,.11),.03,22)
	frame_smile(p(lo(.78),.030,.088),.050)
	puff(e("Fluff"),p(lo(-.72),.03,.055),Vector3(.20,.11,.08),8)
	charm("dreampillow",p(lo(-.72),.02,.100),.11,Vector3(0,0,10))
	for k in 3:
		var q:=p(hi(.62),.085+.045*k,.07)+Vector3(.03*k,0,0)
		var z:=.016+.007*k
		cord(b("Glow"),[q+Vector3(-z,z,0),q+Vector3(z,z,0),q+Vector3(-z,-z,0),q+Vector3(z,-z,0)],.0035,false,4)
func frame_design_toast()->void:
	rail(a(),.034,.032,.018)
	rail(b(),.012,.018,.032)
	each(30,func(t,i):ball(c("#B97A45"),p(t,.048+.010*sin(i*1.9),.042),Vector3(.010,.010,.006),4))
	drips(e("Shiny"),7,.030)
	cord(e("Shiny"),some(hi(-.88)-1.,hi(.88),.020,.046,30) if hi(-.88)>.5 else some(hi(-.88),hi(.88),.020,.046,30),.019,false,7)
	pad(c("#FFE39A","Satin"),"square",X(p(hi(.35),.035,.066),Vector3(0,0,14)),Vector2(.11,.09),.030,16)
	charm("jamtoast",p(lo(.82),.035,.080),.15,Vector3(0,0,-10))
	charm("strawberry",p(hi(-.8),.05,.086),.12,Vector3(0,0,18))
	frame_smile(p(lo(0.),.030,.056),.085)
func frame_design_pencil()->void:
	var tones:=[a("Satin"),b("Satin"),e("Satin")]
	each(12,func(t,i):
		cord(tones[i%3],some(t+.006,t+.060,.026,.028,8),.022,false,6)
		cord(c("#E9C9A0"),[p(t+.060,.026,.028),p(t+.069,.026,.028)],[.021,.009],false,6)
		cord(tones[i%3],[p(t+.069,.026,.028),p(t+.075,.026,.028)],[.009,.001],false,6)
		ball(c("#F5A3B5"),p(t+.005,.026,.028),Vector3.ONE*.042,7))
	for spec in [[hi(-.86),a("Shiny"),.16],[lo(.86),e("Shiny"),.15],[hi(.9),b("Shiny"),.12]]:
		pad(spec[1],"cloud",X(p(spec[0],.028,.052)),Vector2.ONE*spec[2],.022,26)
		for k in 3:ball(spec[1],p(spec[0],.028,.054)+Vector3(sin(k*2.2+.4),cos(k*2.2+.4),0)*spec[2]*.68,Vector3.ONE*(.022-.004*k),6)
	frame_smile(p(hi(-.86),.028,.078),.060)
	charm("palette",p(lo(-.84),.035,.080),.16,Vector3(0,0,14))
	charm("paintpot",p(lo(.5),.040,.080),.12)
func frame_design_washi()->void:
	for k in 4:rail(a(),.008+.020*k,.013,.012,5)
	for spec in [[-.88,b(),40.,1],[.88,e(),-40.,1],[-.88,e(),-40.,0],[.88,b(),40.,0]]:
		var t:=hi(spec[0]) if spec[3] else lo(spec[0])
		put(X(p(t,.030,.036),Vector3(0,0,spec[2])),func():
			ribbon(spec[1],[Vector3(-.095,0,0),Vector3(-.03,0,.003),Vector3(.03,0,.002),Vector3(.095,0,0)],.058)
			for i in 5:pad(a(),"heart" if spec[3] else "star",X(Vector3(-.07+.035*i,0,.003)),Vector2(.020,.020),.003,12))
	put(X(p(0.,.045,.05)),func():
		for s in [-1.,1.]:cord(c("#C98F5C"),[Vector3(s*.011,-.055,0),Vector3(s*.011,.055,0)],.010,false,6)
		cord(c("#EDC062","Gold"),[Vector3(-.02,.01,.010),Vector3(.02,.01,.010)],.005,false,5)
		pad(b("Satin"),"heart",X(Vector3(0,-.01,.016)),Vector2(.065,.062),.016,20))
	charm("letter",p(lo(.55),.035,.060),.11,Vector3(0,0,-12))
	charm("cat",p(lo(-.52),.035,.060),.11,Vector3(0,0,8))
func frame_design_winter()->void:
	rail(a("Satin"),.022,.026)
	each(20,func(t,i):
		if p(t).y>0.:puff(b("Fluff"),p(t,.045,.034),Vector3(.075,.055,.05)*(1.+.2*sin(i*2.)),5)
		else:crystal(a("Glass"),X(p(t,.030,.030),Vector3(180,0,0)),.016,.040+.035*absf(sin(i*1.7))))
	for spec in [[hi(-.84),.17],[hi(.5),.10],[lo(.88),.14]].slice(0,2 if shape_=="heart" else 3):snowflake(b("Satin"),X(p(spec[0],.030,.076),Vector3(0,0,12)),spec[1])
	charm("penguin",p(lo(-.78),.045,.080),.16)
	charm("mitten",p(hi(.86),.040,.080),.13,Vector3(0,0,-16))
	ribbon(e("Satin"),[p(lo(-.2),.03,.050),p(lo(0.),.045,.058),p(lo(.25),.03,.050)],.045)
	bow(e("Satin"),X(p(lo(.25),.03,.062)),.12)
func frame_design_butterfly()->void:
	for k in 2:cord(a() if k else c("#8DB873"),range(96).map(func(i):return p(i/96.,.026+.014*sin(i*TAU/12.+PI*k),.024+.012*cos(i*TAU/12.+PI*k))),.010,true,6)
	each(16,func(t,i):leaf(a(),facing(t,.032,.034,55. if i%2 else -55.),.052))
	for spec in [[hi(-.86),.17,14.],[hi(.55),.11,-20.],[side(1.)+.02,.10,-35.],[lo(.84),.15,-12.],[lo(-.5),.10,24.]]:
		butterfly(b("Satin"),e("Satin"),c("#FFFAF5"),X(p(spec[0],.035,.066),Vector3(-18,0,spec[2])),spec[1])
	each(9,func(t,i):
		pad(e() if i%2 else c("#FFFAF5"),"flower",facing(t,.028,.046,i*20.),Vector2.ONE*.060,.012,18)
		ball(c("#F6CF6B"),p(t,.028,.058),Vector3(.022,.022,.012),6),.05)
	charm("sprout",p(lo(-.86),.04,.074),.13)
func frame_design_piano()->void:
	rail(a("Shiny"),.026,.030)
	each(44,func(t,i):
		pad(b("Shiny"),"square",facing(t,.030,.046),Vector2(.036,.062),.010,8)
		if i%7 not in [2,6]:pad(a("Shiny"),"square",facing(t+.0114,.040,.056),Vector2(.017,.036),.010,8))
	for spec in [[hi(-.84),.17,12.],[lo(.84),.15,-10.],[hi(.66),.11,-14.]]:charm("note",p(spec[0],.055,.084),spec[1],Vector3(0,0,spec[2]))
	pad(e("Satin"),"heart",X(p(lo(-.84),.03,.066),Vector3(0,0,12)),Vector2(.12,.115),.03,24)
	frame_smile(p(lo(-.84),.032,.098),.050)
	for k in 3:cord(e("Gold"),[p(hi(-.3),.070+.012*k,.03),p(hi(-.1),.085+.012*k,.03),p(hi(.1),.070+.012*k,.03),p(hi(.3),.085+.012*k,.03)],.0022,false,4)
func frame_design_rainbow()->void:
	var tones:=[a("Satin"),b("Satin"),e("Satin")]
	for k in 3:rail(tones[k],.006+.022*k,.013,.024+.004*(k%2),7)
	each(20,func(t,_i):spark(c("#FFFAF5","Glow"),facing(t,.028,.044),.022))
	for spec in [[lo(-.86),.22],[lo(.86),.20]]:puff(c("#FFFAF5","Fluff"),p(spec[0],.030,.056),Vector3(1.,.68,.5)*spec[1],9)
	frame_smile(p(lo(-.86),.030,.118),.075)
	frame_smile(p(lo(.86),.030,.114),.065)
	charm("balloons",p(hi(.84),.060,.070),.17,Vector3(0,0,-10))
	charm("bird",p(hi(-.66),.075,.070),.12)
	for i in 3:pad(tones[i],"drop",X(p(lo(-.3+.3*i),.055,.040)),Vector2(.028,.042),.010,14)
func frame_design_crown()->void:
	rail(a("Velvet"),.026,.030)
	rail(b("Gold"),.054,.010,.030,7)
	rail(b("Gold"),-.002,.009,.034,7)
	each(26,func(t,i):
		if i%2:ball(b("Gold"),p(t,.026,.052),Vector3.ONE*.020,6)
		else:pad(b("Gold"),"flower",facing(t,.026,.048),Vector2.ONE*.040,.010,16))
	put(X(p(0.,.050,.060)),func():
		cord(b("Gold"),[Vector3(-.11,0,0),Vector3(0,-.012,.03),Vector3(.11,0,0)],.016,false,7)
		for i in 5:
			var x:=(i-2)*.050
			var tall:=.085+.030*(2-absi(i-2))
			cord(b("Gold"),[Vector3(x-.022,.0,.02),Vector3(x,tall,.012),Vector3(x+.022,0,.02)],[.011,.005,.011],false,6)
			ball(e("Shiny") if i%2 else a("Shiny"),Vector3(x,tall+.012,.012),Vector3.ONE*.028,7)
			pad(e("Shiny"),"heart" if i==2 else "drop",X(Vector3(x,.018,.034)),Vector2(.026,.030),.012,14))
	for s in [-1.,1.]:
		crystal(e("Glass"),X(p(lo(s*.88),.005,.060),Vector3(0,0,s*150.)),.035,.11)
		crystal(e("Glass"),X(p(lo(s*.88),.005,.060),Vector3(0,0,s*185.)),.026,.08)
		bow(a("Satin"),X(p(side(s),.035,.062),Vector3(0,0,90)),.13,b("Gold"))
