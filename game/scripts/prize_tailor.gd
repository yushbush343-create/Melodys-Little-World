extends "res://scripts/fair_tailor.gd"
## The little fair: boards and pieces of the 3D games, 35 plush prizes and a
## cup for every game. Boards are in metres; small pieces are sized in play.
const Arcade := preload("res://play/arcade_data.gd")

func make(kind:String,id:String)->Node3D:
	var how:=""
	if kind=="tool" and has_method("g_"+id.get_slice("_",0)):how="g_"+id.get_slice("_",0)
	elif kind=="toy" and id.begins_with("hug_"):how="hug"
	elif kind=="toy" and id.begins_with("cup_"):how="trophy"
	elif kind=="icon" and id in ["arcade","ticket"]:how="i_"+id
	else:return super(kind,id)
	start({"Strawberry":"#E9394F","Seeds":"#FFE39A","Leaves":"#6FAE62"})
	on("Stand")
	w=Array(id.split("_")).slice(1)
	if how in ["hug","trophy"]:call(how,id.substr(4))
	else:call(how)
	finish()
	for m in piece.find_children("*","MeshInstance3D",true,false):m.layers=1
	return piece

func flat_(hex:String,p:Vector3,size:Vector2,thick:float,surface:="Soft",kind:="square")->void:flat(kind,hex,up(p),size,thick,surface)
## A rounded slab: a board to play on.
func slab(hex:String,wide:float,deep:float,thick:float,surface:="Soft",y:=0.)->void:
	box(hex,v3(0,y+thick*.5,0),Vector3(wide,deep,thick),surface,Vector3(-90,0,0))
func fence(wide:float,deep:float,y:float,a:String,b:String,r:=.016,step_:=.055)->void:
	for e in [[Vector2(-wide,-deep),Vector2(wide,-deep)],[Vector2(wide,-deep),Vector2(wide,deep)],[Vector2(wide,deep),Vector2(-wide,deep)],[Vector2(-wide,deep),Vector2(-wide,-deep)]]:
		var n:=roundi(e[0].distance_to(e[1])/step_)
		for i in n:
			var p:Vector2=e[0].lerp(e[1],float(i)/n)
			blob(a if i%2 else b,v3(p.x,y,p.y),Vector3.ONE*r*2.1,"Candy")

# --- golf ----------------------------------------------------------------------------
func g_golfgreen()->void:
	slab("#C98F5C",.98,.76,.020,"Satin",-.012)
	slab("#7CC768",.93,.71,.010,"Fluff",.004)
	for i in 5:slab("#92D67A",.090,.70,.0012,"Fluff",.0136) if i==2 else null
	fence(.462,.352,.022,"#FFF6EE","#F7A9BC")
	for i in 26:
		var p:=v3(rng.randf_range(-.42,.42),.014,rng.randf_range(-.31,.31))
		if i%3==0:daisy(c("#FFFFFF"),c("#F6CF6B"),up(p,i*40.),.016,7)
		else:
			for k in 3:petal(c("#8CC46F"),X(p,Vector3(-12,k*120.,0)),.004,.012,.2)
	for k in [-1.,1.]:
		for q in [-1.,1.]:emb("strawberry",v3(k*.462,.052,q*.352),.052)

func g_golfcup()->void:
	lathe("#6B4A3A",[0,.002,.062,.002,.064,.006,0,.007])
	cord(c("#FFFDF8","Shiny"),ring(.066,40).map(func(q):return q+v3(0,.006)),.008,true)
	cord(c("#F28BA6","Shiny"),ring(.078,40).map(func(q):return q+v3(0,.003)),.004,true)
	cord(c("#FFFDF8","Shiny"),smooth([v3(.07,.006,0),v3(.105,.008,.012),v3(.108,.008,-.02),v3(.07,.006,-.022)]),.007)
	rod("#FFFDF8",v3(-.052,.0,-.048),v3(-.052,.26,-.048),.0045,"Shiny")
	pad(c("#EE5F7C","Satin"),"heart",X(v3(-.012,.225,-.048),Vector3(0,0,-90)),Vector2(.062,.074),.008)
	blob("#EDC062",v3(-.052,.266,-.048),Vector3.ONE*.014,"Gold")

func g_golfcane()->void:
	for i in 8:
		put(X(v3((i-3.5)*.040,.045,0),Vector3(0,0,-90)),func():lathe(["#FFFDF8","#EE5F7C"][i%2],[0,-.020,.036,-.020,.043,-.010,.043,.010,.036,.020,0,.020],"Candy"))
func g_golfjelly()->void:
	dome("#F79AC0",V,.10,.115,"Candy",10)
	dome("#FFC7DD",v3(0,.108),.045,.030,"Candy")
	smile(v3(0,.055,.093),.075)
	straw_berry(v3(0,.145,0),.045)
func g_golfmill()->void:
	tube("#FFE9C9",V,.045,.085,"Satin",.036)
	dome("#EE5F7C",v3(0,.083),.050,.050,"Candy",8)
	for k in 4:
		put(X(V,Vector3(0,k*90.,0)),func():
			if k%2==0:
				cord(c("#B98254","Satin"),[v3(0,.030),v3(.225,.030)],.012)
				for i in 4:emb(["heart","star"][i%2],v3(.075+.042*i,.045,.0),.050,Vector3(-70,0,0)))
func g_strawball()->void:
	berry(X(V),1.)
	smile(v3(0,.02,.40),.42)

# --- bowling -------------------------------------------------------------------------
func g_lane()->void:
	A="#6FB59A"
	B="#A9775A"
	slab("#8FB9DA",.66,.96,.016,"Satin",-.012)
	slab("#A9DDF5",.40,.95,.010,"Shiny",.0)
	for k in [-1.,1.]:
		box("#A9CFEA",v3(k*.226,.004,0),Vector3(.050,.95,.010),"Shiny",Vector3(-90,0,0))
		for i in 15:puff(c("#FFFFFF","Fluff"),v3(k*(.285+.012*(i%2)),.016,-.44+i*.063),Vector3(.075,.055,.075),6)
		for i in 3:put(X(v3(k*.30,.035,-.36+i*.34),V,.13),func():d_pine(true))
	for i in 7:snowflake(c("#FFFFFF","Glow"),up(v3([.09,-.10,.02,-.06,.11,-.12,.05][i],.0112,-.38+i*.125),i*20.),.040)
	for i in 5:flat_("#F28BA6",v3((i-2)*.055,.0115,.23+absf(i-2)*.03),Vector2(.020,.026),.002,"Candy","heart")
func g_penguin()->void:
	blob("#4B5B7C",v3(0,.16),Vector3(.21,.30,.19),"Velvet")
	blob("#FFFDF8",v3(0,.14,.032),Vector3(.165,.24,.145),"Velvet")
	blob("#4B5B7C",v3(0,.30,.0),Vector3(.185,.165,.17),"Velvet")
	for k in [-1.,1.]:
		blob("#FFFDF8",v3(k*.036,.295,.042),Vector3(.085,.095,.10),"Velvet")
		blob("#4B5B7C",v3(k*.112,.175,.0),Vector3(.045,.15,.085),"Velvet",Vector3(0,0,k*18))
		blob("#FFB35C",v3(k*.052,.012,.045),Vector3(.075,.028,.095),"Satin")
	smile(v3(0,.305,.092),.085)
	blob("#FFB35C",v3(0,.288,.108),Vector3(.034,.022,.040),"Satin")
	cord(c("#EE5F7C","Velvet"),ring(.092,32).map(func(q):return q+v3(0,.228)),.021,true)
	blob("#EE5F7C",v3(.062,.180,.088),Vector3(.036,.085,.022),"Velvet",Vector3(0,0,10))
	blob("#FFFDF8",v3(0,.392,0),Vector3.ONE*.045,"Fluff")
	dome("#F6CF6B",v3(0,.345),.070,.042,"Velvet",8)
func g_snowball()->void:
	blob("#F4FBFF",V,Vector3.ONE,"Fluff")
	for i in 16:
		var y:=1.-2.*(i+.5)/16.
		var a:=i*2.4
		blob("#FFFFFF",v3(sin(a)*sqrt(1-y*y),y,cos(a)*sqrt(1-y*y))*.44,Vector3.ONE*(.20+.06*(i%3)),"Fluff")
	smile(v3(0,.05,.49),.42)
	bow(c("#EE5F7C","Satin"),X(v3(.10,.47,.16),Vector3(-50,0,12)),.34,c("#EDC062","Gold"))

# --- hoops, rings, arrows ------------------------------------------------------------
func g_frog()->void:
	blob("#8CCB74",v3(0,.13),Vector3(.33,.27,.28),"Satin")
	blob("#F3F9D8",v3(0,.115,.055),Vector3(.25,.20,.20),"Satin")
	lathe("#8CCB74",[.0,.20,.115,.215,.150,.250,.145,.275,.118,.285],"Satin")
	lathe("#E9707F",[0,.225,.080,.235,.112,.270,.116,.284],"Satin")
	blob("#F79AA8",v3(0,.236,.03),Vector3(.10,.03,.12),"Satin")
	cord(c("#FFD35C","Gold"),ring(.127,44).map(func(q):return q+v3(0,.286)),.013,true)
	for k in [-1.,1.]:
		blob("#8CCB74",v3(k*.10,.325,-.075),Vector3.ONE*.115,"Satin")
		blob("#FFFFFF",v3(k*.10,.330,-.030),Vector3(.075,.080,.045),"Shiny")
		blob("#4A3340",v3(k*.097,.330,-.008),Vector3(.042,.052,.022),"Shiny")
		blob("#FFFFFF",v3(k*.097+.010,.342,.002),Vector3.ONE*.013)
		blob("#F79AA8",v3(k*.135,.215,.075),Vector3(.045,.028,.02))
		blob("#7DBE68",v3(k*.15,.055,.045),Vector3(.15,.10,.17),"Satin")
		for t in 3:blob("#7DBE68",v3(k*(.105+.045*t),.014,.145+.01*(t%2)),Vector3(.046,.026,.05),"Satin")
	emb("crown",v3(0,.40,-.09),.085)
	put(X(v3(0,.002)),func():lathe("#6FB58A",[0,0,.26,0,.265,.008,0,.010],"Satin"))
func g_peach()->void:
	blob("#FFB48C",V,Vector3(1,.95,1),"Velvet")
	blob("#FF9A92",v3(.12,.05,.05),Vector3(.85,.82,.92),"Velvet")
	leaf(c("#6FAE62","Satin"),X(v3(.02,.46,0),Vector3(-50,30,0)),.36)
	leaf(c("#8CC46F","Satin"),X(v3(-.02,.46,0),Vector3(-50,-120,0)),.30)
	cord(c("#8A5A3C"),[v3(0,.42),v3(.02,.58)],.035)
	smile(v3(.02,.02,.49),.40)
func g_earbunny()->void:
	blob("#FFF1EC",v3(0,.085),Vector3(.18,.165,.16),"Velvet")
	blob("#FFF1EC",v3(0,.205,.008),Vector3(.165,.140,.145),"Velvet")
	for k in [-1.,1.]:
		blob("#FFF1EC",v3(k*.030,.345,-.006),Vector3(.050,.185,.036),"Velvet",Vector3(0,0,-k*5))
		blob("#F9B4C4",v3(k*.030,.345,.010),Vector3(.026,.140,.018),"Velvet",Vector3(0,0,-k*5))
		blob("#FFF1EC",v3(k*.050,.018,.062),Vector3(.064,.040,.085),"Velvet")
		blob("#FFF1EC",v3(k*.070,.105,.050),Vector3(.040,.070,.045),"Velvet",Vector3(-30,0,k*30))
	smile(v3(0,.210,.080),.080)
	blob("#EE8FA6",v3(0,.203,.087),Vector3(.016,.011,.012),"Shiny")
	bow(c("#A9C8F5","Satin"),X(v3(0,.145,.078),Vector3(-10,0,0)),.060,c("#EDC062","Gold"))
	blob("#FFFFFF",v3(0,.055,-.085),Vector3.ONE*.060,"Fluff")
	for i in 7:petal(c("#8CC46F"),X(v3(sin(i*.9)*.11,.0,cos(i*.9)*.10),Vector3(-20,i*51.,0)),.012,.040,.25)
func g_ring()->void:
	var hex:String=["#EE5F7C","#5B9BD9","#F6B73C","#8E7BE0"][int(word())]
	lathe(hex,[.115,-.026,.165,-.026,.182,.0,.165,.026,.115,.026,.098,.0,.115,-.026],"Candy")
	circle(10,.148,.026,func(i,p,a):
		if i%2:blob("#FFFFFF",p,Vector3.ONE*.022,"Pearl")
		else:flat_("#FFF6E8",p,Vector2(.032,.032),.006,"Candy","star"))
func g_arrow()->void:
	cord(c("#C98F5C","Satin"),[v3(0,0,.20),v3(0,0,-.16)],.009)
	pad(c("#EE5F7C","Velvet"),"heart",X(v3(0,0,-.185),Vector3(-90,0,0)),Vector2(.080,.080),.026,36,true)
	for k in 3:petal(c(["#FFD3E0","#FFFFFF","#A9C8F5"][k],"Satin"),X(v3(0,0,.12),Vector3(70,0,k*120.)),.030,.085,.1)
func g_moontarget()->void:
	put(X(v3(0,.5,0),Vector3(90,0,0)),func():
		for i in 4:lathe(["#F6CF6B","#FFF3C4","#F7A9BC","#FFFDF8"][i],[0,.02+.018*i,[.50,.36,.23,.10][i],.02+.018*i,[.50,.36,.23,.10][i],-.05,0,-.05],"Velvet"))
	for k in [-1.,1.]:
		cord(c("#6A4A58","Shiny"),range(7).map(func(i):return v3(k*.20+cos(PI*i/6.)*.060,.60-sin(PI*i/6.)*.035,.075)),.012)
		blob("#F79AA8",v3(k*.29,.50,.060),Vector3(.090,.055,.03))
	cord(c("#6A4A58","Shiny"),range(7).map(func(i):return v3(cos(PI*i/6.)*.045,.355-sin(PI*i/6.)*.035,.082)),.012)
	dome("#8E7BE0",v3(.02,.93,0),.25,.20,"Velvet",10)
	cord(c("#FFFDF8","Fluff"),ring(.25,36).map(func(q):return q+v3(.02,.94)),.035,true)
	blob("#FFFDF8",v3(.20,1.12,.05),Vector3.ONE*.11,"Fluff")
func g_sleepcloud()->void:
	for e in [[0,.12,0,.30],[-.17,.08,.0,.22],[.17,.08,0,.22],[-.08,.17,-.02,.20],[.09,.18,-.02,.19],[-.27,.05,0,.14],[.27,.05,0,.14]]:blob("#FDFBFF",v3(e[0],e[1],e[2]),Vector3(e[3],e[3]*.86,e[3]*.80),"Fluff")
	for k in [-1.,1.]:
		cord(c("#6A4A58","Shiny"),range(7).map(func(i):return v3(k*.060+cos(PI*i/6.)*.022,.115-sin(PI*i/6.)*.014,.126)),.005)
		blob("#F7A9BC",v3(k*.100,.085,.110),Vector3(.040,.024,.02))
	blob("#E98A98",v3(0,.085,.128),Vector3(.018,.016,.012),"Shiny")
	emb("star",v3(.20,.17,.06),.060,Vector3(0,20,15))

# --- soccer --------------------------------------------------------------------------
func g_goal()->void:
	for k in [-1.,1.]:
		tube("#FFFDF8",v3(k*.29,0,.03),.013,.235,"Candy")
		cord(c("#FFFDF8","Candy"),smooth([v3(k*.29,.23,.03),v3(k*.29,.18,-.04),v3(k*.29,.0,-.07)]),.009)
		emb("strawberry",v3(k*.29,.262,.03),.060)
	cord(c("#FFFDF8","Candy"),[v3(-.29,.235,.03),v3(.29,.235,.03)],.013)
	for i in 6:cord(c("#EE5F7C","Candy"),[v3(-.26+i*.098,.235,.03),v3(-.225+i*.098,.235,.03)],.0145)
	for i in 14:cord(c("#EAF3FA"),[v3(-.27+i*.0415,.225,.02),v3(-.27+i*.0415,.0,-.068)],.0022)
	for j in 6:
		var t:=(j+.5)/6.
		cord(c("#EAF3FA"),[v3(-.285,lerpf(.225,0,t),lerpf(.02,-.068,t)),v3(.285,lerpf(.225,0,t),lerpf(.02,-.068,t))],.0022)
	for i in 9:
		daisy(c("#FFFFFF"),c("#F6CF6B"),up(v3(-.30+i*.075,.004,-.085+.01*(i%2)),i*30.),.030,7)
func g_keeper()->void:
	blob("#F6B77A",v3(0,.13),Vector3(.30,.26,.24),"Velvet")
	blob("#FFF6EA",v3(0,.105,.045),Vector3(.21,.18,.18),"Velvet")
	for i in 3:cord(c("#DB8E4E","Velvet"),smooth([v3(-.05+i*.05,.262-absf(i-1)*.008,.02),v3(-.05+i*.05,.255-absf(i-1)*.01,.075)]),.011)
	for k in [-1.,1.]:
		put(X(v3(k*.085,.245,0),Vector3(0,0,-k*20)),func():
			lathe("#F6B77A",[0,0,.050,0,.036,.04,.010,.082,0,.086],"Velvet")
			pad(c("#F9B4C4","Velvet"),"drop",X(v3(0,.035,.030),Vector3(-18,0,0)),Vector2(.034,.050),.006))
		blob("#F6B77A",v3(k*.075,.018,.09),Vector3(.085,.045,.10),"Velvet")
		put(X(v3(k*.185,.15,.05),Vector3(-15,0,k*-35)),func():
			blob("#5B9BD9",V,Vector3(.10,.115,.07),"Satin")
			for t in 3:blob("#5B9BD9",v3((t-1)*.030,.058,0),Vector3(.036,.050,.045),"Satin")
			pad(c("#FFFFFF","Satin"),"star",X(v3(0,0,.036)),Vector2(.045,.045),.006))
		for t in 2:cord(c("#8A5A3C"),[v3(k*.085,.14+.015*t,.120),v3(k*.155,.135+.03*t,.105)],.0022)
	smile(v3(0,.170,.118),.105)
	blob("#EE8FA6",v3(0,.158,.128),Vector3(.022,.015,.015),"Shiny")
	cord(c("#F6B77A","Velvet"),smooth([v3(.08,.06,-.10),v3(.17,.08,-.14),v3(.19,.18,-.13),v3(.15,.23,-.12)]),.022)
	lathe("#EE5F7C",[.118,.232,.126,.240,.120,.252,.110,.250],"Velvet")
func g_hedgehog()->void:
	blob("#A9775A",v3(0,.115,-.02),Vector3(.24,.21,.26),"Velvet")
	blob("#FFE6CC",v3(0,.085,.055),Vector3(.18,.14,.19),"Velvet")
	for i in 46:
		var y:=(i+.5)/46.
		var a:=i*2.4
		var r:=sqrt(1.-y*y)
		var d:=v3(sin(a)*r,y,cos(a)*r)
		if d.z>.45 and y<.75:continue
		put(X(v3(0,.10,-.02)+d*v3(.115,.110,.125),Vector3(rad_to_deg(acos(clampf(y,-1,1))),rad_to_deg(a),0)),func():lathe(["#8A5C42","#C2906C"][i%2],[0,-.01,.016,-.005,.010,.025,0,.048],"Satin"))
	smile(v3(0,.095,.138),.085)
	blob("#4A3340",v3(0,.088,.156),Vector3.ONE*.024,"Shiny")
	for k in [-1.,1.]:blob("#FFE6CC",v3(k*.055,.014,.06),Vector3(.050,.030,.065),"Velvet")
	emb("daisy",v3(.05,.225,.03),.070,Vector3(-50,0,-15))
func g_melonball()->void:
	blob("#7CC47E",V,Vector3.ONE,"Shiny")
	for k in 7:cord(c("#4E9A5C","Shiny"),range(15).map(func(i):
		var t=PI*i/14.
		var a:=TAU*k/7.+sin(i*1.6)*.10
		return v3(sin(t)*sin(a),cos(t),sin(t)*cos(a))*.497),.032)
	cord(c("#8A5A3C"),smooth([v3(0,.48),v3(.04,.60),v3(.12,.62)]),.030)
	smile(v3(0,.02,.50),.42)

# --- ping pong and hockey ------------------------------------------------------------
func g_pongtable()->void:
	slab("#E3A96B",.72,.88,.016,"Satin",-.010)
	slab("#F7C262",.66,.82,.006,"Satin",.005)
	for k in [-1.,1.]:box("#FFFDF8",v3(k*.322,.0118,0),Vector3(.010,.81,.001),"Satin",Vector3(-90,0,0))
	box("#FFFDF8",v3(0,.0118,0),Vector3(.006,.81,.001),"Satin",Vector3(-90,0,0))
	for k in [-1.,1.]:
		tube("#C98F5C",v3(k*.35,0,0),.012,.075,"Satin")
		emb("honeypot",v3(k*.35,.095,0),.055)
	cord(c("#FFFDF8","Satin"),[v3(-.35,.062,0),v3(.35,.062,0)],.005)
	for i in 24:cord(c("#FFF6E8"),[v3(-.34+i*.0296,.06,0),v3(-.34+(i+1)*.0296,.014,0)],.0018)
	for i in 24:cord(c("#FFF6E8"),[v3(-.34+(i+1)*.0296,.06,0),v3(-.34+i*.0296,.014,0)],.0018)
	fence(.352,.432,.010,"#EFC07E","#FFF0CC",.010,.045)
	for k in [-1.,1.]:flat_("#F2B13C",v3(k*.15,.0112,k*.22),Vector2(.11,.10),.002,"Shiny","cloud")
func g_paddle()->void:
	var blue:=word()=="1"
	put(X(v3(0,.12,0),Vector3(90,0,0)),func():
		lathe("#7B6A86" if blue else "#C98F5C",[0,-.022,.108,-.022,.122,-.005,.120,.004,0,.004],"Satin")
		lathe("#E8AE62",[0,.004,.106,.004,.112,.014,.104,.026,0,.028],"Velvet")
		lathe("#F6CE8C",[0,.0285,.088,.027,.0,.0295],"Velvet"))
	flat("square","#FFF3B0",X(v3(.012,.145,.036),Vector3(0,0,15)),Vector2(.045,.045),.012,"Shiny")
	flat("cloud","#D98B3A" if not blue else "#E9707F",X(v3(.0,.128,.029)),Vector2(.11,.085),.008,"Shiny")
	smile(v3(0,.095,.036),.060)
	cord(c("#7B6A86" if blue else "#C98F5C","Satin"),[v3(0,.005,-.006),v3(0,-.10,-.006)],.015)
	bow(c("#5B9BD9" if blue else "#EE5F7C","Satin"),X(v3(0,-.012,.014)),.055,c("#EDC062","Gold"))
func g_rink()->void:
	slab("#F3C4CF",.66,.84,.020,"Satin",-.014)
	slab("#86CBEE",.56,.74,.007,"Shiny",.004)
	for k in [-1.,1.]:
		cord(c("#F28BA6","Glow"),range(17).map(func(i):return v3(cos(PI*i/16.)*.135,.0116,k*(.36-sin(PI*i/16.)*.10))),.0025)
		for i in 11:blob(["#FFFDF8","#F7A9BC"][i%2],v3(k*.292,.022,-.35+i*.07),Vector3(.030,.040,.068),"Candy")
		for q in [-1.,1.]:
			for i in 3:blob(["#FFFDF8","#F7A9BC"][i%2],v3(q*(.170+i*.050),.022,k*.382),Vector3(.052,.040,.030),"Candy")
			emb("lollipop",v3(q*.30,.060,k*.395),.080)
	cord(c("#F28BA6","Glow"),[v3(-.27,.0116,0),v3(.27,.0116,0)],.0025)
	cord(c("#F28BA6","Glow"),ring(.075,40).map(func(q):return q+v3(0,.0116)),.0025,true)
	flat_("#F7A9BC",v3(0,.0112,0),Vector2(.060,.060),.002,"Satin","heart")
	for i in 8:snowflake(c("#FFFFFF","Glow"),up(v3([-.18,.16,-.10,.20,-.21,.10,.17,-.15][i],.0112,-.28+i*.08),i*15.),.030)
func g_mallet()->void:
	var blue:=word()=="1"
	lathe("#7FB2E5" if blue else "#F28BA6",[0,0,.145,0,.165,.10,.160,.115,0,.115],"Satin",18,.05)
	for e in [[.0,.10,.150],[.0,.155,.115],[.0,.205,.078]]:lathe("#FFF6FA" if blue else "#FFF1D6",[0,e[1],e[2],e[1]+.005,e[2]*1.06,e[1]+.03,e[2]*.7,e[1]+.06,0,e[1]+.07],"Satin",9,.06)
	sprinkles(v3(0,.17,0),.11,16,.08)
	if blue:emb("star",v3(0,.31,0),.10)
	else:straw_berry(v3(0,.285,0),.090)
	smile(v3(0,.055,.158),.090)
func g_puck()->void:
	lathe("#C7A6EC",[0,0,.10,0,.118,.010,.120,.026,.108,.034,0,.034],"Satin")
	lathe("#FFF3DC",[0,.032,.104,.032,.108,.040,.104,.048,0,.048],"Satin")
	lathe("#C7A6EC",[0,.046,.108,.046,.120,.054,.118,.070,.098,.084,.05,.092,0,.094],"Satin")
	put(X(v3(0,.094,.0),Vector3(-90,0,0)),func():smile(v3(0,.0,.0),.085))

# --- booths --------------------------------------------------------------------------
func g_clawcase()->void:
	slab("#C9B0EE",1.0,.80,.012,"Satin",-.008)
	put(X(v3(-.03,.004,-.04)),func():
		lathe("#EFE4FF",[0,0,.335,0,.342,.004,0,.006],"Velvet")
		cord(c("#F6CF6B","Gold"),ring(.340,60).map(func(q):return q+v3(0,.005)),.004,true)
		circle(12,.305,.008,func(i,p,a):flat("star" if i%2 else "heart",["#FFFFFF","#F7A9BC"][i%2],up(p,a),Vector2(.030,.030),.003)))
	put(X(v3(.37,0,.24)),func():
		lathe("#EE5F7C",[.065,0,.082,0,.088,.050,.092,.056,.076,.056,.068,.040,.064,.004],"Candy")
		lathe("#6A4A7A",[0,.006,.066,.007,0,.008])
		circle(8,.087,.030,func(i,p,a):blob("#FFFFFF",p,Vector3.ONE*.014,"Pearl")))
	for k in [-1.,1.]:
		for i in 7:tube(["#FFFDF8","#F28BA6"][i%2],v3(k*.485,i*.076,-.385),.013,.077,"Candy")
		emb("crescent",v3(k*.485,.575,-.385),.075)
	bulbs(v3(-.485,.53,-.385),v3(.485,.53,-.385),13,.05)
	for i in 5:blob("#FFFFFF",v3(-.36+i*.18,.045,-.40),Vector3(.20,.12,.07),"Fluff")
func g_clawcloud()->void:
	g_sleepcloud()
	cord(c("#EDC062","Gold"),[v3(0,.03,0),v3(0,-.065,0)],.016)
	lathe("#F28BA6",[0,-.11,.040,-.105,.052,-.085,.040,-.062,0,-.058],"Candy")
	for i in 3:
		on("Hub%d"%i,"Arm%d"%i,v3(0,-.085,.030))
		node.get_parent().rotation.y=TAU*i/3.
		cord(c("#EDC062","Gold"),smooth([V,v3(0,-.030,.055),v3(0,-.085,.060),v3(0,-.125,.022)]),.0085)
		blob("#F28BA6",v3(0,-.030,.055),Vector3.ONE*.024,"Candy")
		blob("#FFFDF8",v3(0,-.125,.020),Vector3.ONE*.020,"Pearl")
func zoo_ears(kind:int,hex:String,inner:String)->void:
	for k in [-1.,1.]:
		match kind:
			0:
				blob(hex,v3(k*.10,.72,0),Vector3(.12,.36,.09),"Shiny",Vector3(0,0,-k*10))
				blob(inner,v3(k*.10,.72,.03),Vector3(.06,.26,.06),"Shiny",Vector3(0,0,-k*10))
			1,5:put(X(v3(k*.17,.60,.02),Vector3(0,0,-k*(28 if kind==1 else 48))),func():
				lathe(hex,[0,0,.09,0,.06,.09,0,.17],"Shiny")
				blob(inner,v3(0,.06,.05),Vector3(.07,.09,.04),"Shiny"))
			2:
				blob(hex,v3(k*.19,.62,0),Vector3(.15,.15,.10),"Shiny")
				blob(inner,v3(k*.19,.62,.035),Vector3(.09,.09,.06),"Shiny")
			4:
				blob(hex,v3(k*.14,.66,.05),Vector3.ONE*.16,"Shiny")
				blob("#FFFFFF",v3(k*.14,.67,.10),Vector3(.10,.11,.07),"Shiny")
				blob("#4A3340",v3(k*.135,.67,.134),Vector3(.05,.065,.03),"Shiny")
func balloon_(hex:String)->void:
	blob(hex,v3(0,.38,0),Vector3(.52,.56,.50),"Shiny")
	lathe(hex,[0,.075,.045,.07,.022,.10,.05,.14],"Shiny")
	blob("#FFFFFF",v3(-.13,.53,.15),Vector3(.06,.10,.05),"Glow",Vector3(-30,0,-25))
	cord(c("#FFFDF8"),smooth([v3(0,.07),v3(.03,-.02,.02),v3(-.03,-.12,-.01),v3(.01,-.22)]),.006)
func g_zoo()->void:
	var k:=int(word())
	var hex:String=["#F9B8CB","#C9B0EE","#D9A679","#FFE07A","#9ADBA0","#FFA6A6"][k]
	balloon_(hex)
	zoo_ears(k,hex,"#FFFDF8")
	if k!=4:smile(v3(0,.40,.245),.22)
	else:
		cord(c("#4A3340","Shiny"),range(9).map(func(i):return v3(cos(PI*i/8.)*.09,.36-sin(PI*i/8.)*.04,.245)),.010)
		for q in [-1.,1.]:blob("#F79AA8",v3(q*.15,.37,.205),Vector3(.07,.04,.03))
	match k:
		0:blob("#EE8FA6",v3(0,.385,.255),Vector3(.035,.024,.02),"Shiny")
		1:for q in [-1.,1.]:for t in 2:cord(c("#8E7BE0"),[v3(q*.15,.37+.03*t,.215),v3(q*.27,.36+.06*t,.16)],.004)
		2:
			blob("#F3DCC2",v3(0,.35,.215),Vector3(.17,.12,.10),"Shiny")
			blob("#4A3340",v3(0,.375,.265),Vector3(.05,.034,.03),"Shiny")
		3:
			put(X(v3(0,.37,.25),Vector3(90,0,0)),func():lathe("#FF9A3D",[0,0,.035,0,0,.07],"Shiny"))
			for i in 3:petal(c("#FFC93C","Shiny"),X(v3(0,.64,0),Vector3(0,0,(i-1)*30.)),.03,.12,.1)
		5:
			blob("#FF8A8F",v3(0,.36,.25),Vector3(.12,.085,.05),"Shiny")
			for q in [-1.,1.]:blob("#A24A56",v3(q*.026,.36,.276),Vector3(.02,.03,.012))
	bow(c("#FFFDF8","Satin"),X(v3(0,.10,.045)),.13)
func g_beeballoon()->void:
	balloon_("#FFD35C")
	for y in [.27,.40]:cord(c("#5A4632","Shiny"),ring(.252 if y>.3 else .225,40).map(func(q):return q+v3(0,y-.0)),.026,true)
	for k in [-1.,1.]:
		cord(c("#5A4632","Shiny"),range(7).map(func(i):return v3(k*.085+cos(PI*i/6.)*.035,.50-sin(PI*i/6.)*.022,.222)),.009)
		blob("#F79AA8",v3(k*.15,.465,.205),Vector3(.06,.035,.03))
		pad(c("#EAF6FF","Glass"),"drop",X(v3(k*.27,.52,-.08),Vector3(0,k*20,-k*60)),Vector2(.17,.26),.02,30,true)
		cord(c("#5A4632"),smooth([v3(k*.06,.64,.03),v3(k*.10,.73,.04),v3(k*.14,.75,.05)]),.008)
		blob("#5A4632",v3(k*.14,.75,.05),Vector3.ONE*.035,"Shiny")
	emb("crescent",v3(.27,.74,.05),.10)

func g_marbleboard()->void:
	box("#C98F5C",v3(0,.31,-.012),Vector3(.76,.62,.022),"Satin")
	box("#93CFA6",v3(0,.31,.002),Vector3(.71,.57,.010),"Velvet")
	for i in 6:cord(c("#D9F2DF"),[v3(-.3125+i*.125,.06,.008),v3(-.3125+i*.125,.56,.008)],.0016)
	for i in 14:
		var a:=v3([-.35,.35][i%2],.05+.04*i,.012)
		petal(c(["#7FB35F","#A6D386"][i%3%2],"Soft"),X(a,Vector3(0,0,(-60 if i%2 else 60)+i*7.)),.018,.050,.2)
	for k in [-1.,1.]:
		cord(c("#6FAE62"),smooth([v3(k*.365,.02,.012),v3(k*.350,.2,.018),v3(k*.368,.4,.014),v3(k*.350,.60,.018)]),.007)
		for i in 4:blossom(c(["#F7A9BC","#FFFFFF"][i%2]),c("#F6CF6B"),X(v3(k*.358,.10+i*.15,.022)),.045)
		box("#C98F5C",v3(k*.30,.012,.03),Vector3(.09,.16,.024),"Satin",Vector3(-90,0,0))
	for i in 5:emb(["butterfly","bee","butterfly","snail","butterfly"][i],v3((i-2)*.15,.605,.012),.050)
func g_leaframp()->void:
	petal(c("#7FC47A","Satin"),X(v3(-.30,0,.02),Vector3(-80,0,-90)),.20,.60,.12)
	cord(c("#5FA45C","Satin"),[v3(-.30,.012,.03),v3(.28,.012,.03)],.016)
	for i in 4:
		for k in [-1.,1.]:cord(c("#5FA45C"),[v3(-.18+i*.11,.014,.03),v3(-.12+i*.11,.014,.03+k*.055)],.007)
	blob("#EE5F7C",v3(0,-.015,.075),Vector3(.10,.075,.07),"Shiny")
	for i in 4:blob("#4A3340",v3([-.025,.025,-.012,.018][i],[-.0,.005,-.03,-.028][i],.108),Vector3.ONE*.016,"Shiny")
func g_hopper()->void:
	lathe("#F6CF6B",[.030,0,.036,.0,.050,.05,.130,.115,.142,.135,.132,.140,.116,.125,.040,.058,.028,.0],"Candy",12,.03)
	cord(c("#FFFDF8","Candy"),ring(.137,40).map(func(q):return q+v3(0,.138)),.009,true)
	smile(v3(0,.092,.108),.075)
	for i in 7:blob(["#EE5F7C","#5B9BD9","#F6B73C","#6FBF8F"][i%4],v3(sin(i*2.4)*.07,.135+.012*(i%2),cos(i*2.4)*.07),Vector3.ONE*.052,"Shiny")
	bow(c("#EE5F7C","Satin"),X(v3(0,.028,.045)),.070,c("#EDC062","Gold"))
func g_pail()->void:
	var hex:String=["#EE5F7C","#5B9BD9","#F6B73C","#6FBF8F"][int(word())]
	lathe(hex,[0,0,.075,0,.105,.13,.112,.137,.100,.140,.094,.13,.066,.010,0,.010],"Candy")
	cord(c("#FFFDF8","Candy"),ring(.108,40).map(func(q):return q+v3(0,.138)),.007,true)
	cord(c("#EDC062","Gold"),range(13).map(func(i):return v3(cos(PI*i/12.)*.105,.135+sin(PI*i/12.)*.10,-.01)),.006)
	smile(v3(0,.072,.093),.080)

func g_pinboard()->void:
	slab("#4F4B86",.70,.90,.018,"Satin",-.012)
	slab("#6C68B0",.63,.83,.006,"Velvet",.004)
	var line:=[v3(-.312,.020,.25)]
	for i in 25:
		var a:=PI*(1.-i/24.)
		line.append(v3(cos(a)*.312,.020,-.20-sin(a)*.182))
	line.append(v3(.312,.020,.25))
	cord(c("#F6CF6B","Gold"),line,.012)
	for k in [-1.,1.]:cord(c("#F28BA6","Candy"),[v3(k*.312,.020,.24),v3(k*.128,.020,.318)],.013)
	for i in 34:
		var p:=v3(sin(i*2.4)*.29*sqrt(i/34.),.0112,-.06+cos(i*2.4)*.34*sqrt(i/34.))
		blob(["#FFFFFF","#FFE9A8","#CFE6F5"][i%3],p,Vector3(1,.3,1)*(.004+.003*(i%3)),"Glow")
	put(X(v3(0,.0108,-.12),Vector3(-90,0,0)),func():flat("star","#8480C8",X(V),Vector2(.20,.20),.002,"Satin"))
	for k in [-1.,1.]:
		emb("crescent" if k<0. else "planet",v3(k*.29,.055,-.37),.085)
		blob("#8480C8",v3(k*.25,.014,.38),Vector3(.13,.05,.11),"Fluff")
		blob("#A9A5E0",v3(k*.19,.014,.40),Vector3(.10,.04,.08),"Fluff")
func g_shroom()->void:
	lathe("#FFF6E8",[0,0,.060,0,.066,.02,.050,.07,.054,.10,0,.10],"Satin")
	dome("#EE5F7C",v3(0,.085),.110,.075,"Shiny")
	for i in 7:
		var a:=i*2.4
		var r:=.028+.011*i
		blob("#FFFDF8",v3(sin(a)*r,.160-.0052*i*(1.+i*.12),cos(a)*r),Vector3(.030,.014,.030),"Satin")
	smile(v3(0,.050,.058),.045)
func g_ladle()->void:
	cord(c("#FFFDF8","Shiny"),[V,v3(.55,.02,0)],.055)
	lathe("#EDC062",[0,-.05,.085,-.045,.09,.05,.07,.085,0,.09],"Gold")
	put(X(v3(.62,0,0)),func():lathe("#F28BA6",[0,-.05,.085,-.03,.10,.035,.085,.07,0,.075],"Candy"))
	flat_("#EE5F7C",v3(0,.093,0),Vector2(.10,.10),.012,"Candy","heart")
	for i in 3:flat_("#F7A9BC",v3(.17+.14*i,.066,0),Vector2(.06,.06),.008,"Candy","star")
func g_starlamp()->void:
	lathe("#FFFDF8",[0,0,.17,0,.18,.03,.15,.05,0,.05],"Satin")
	flat_("#FFD35C",v3(0,.055,0),Vector2(.36,.36),.075,"Glow","star")
	blob("#4A3340",v3(-.045,.110,.02),Vector3(.022,.014,.032),"Shiny")
	blob("#4A3340",v3(.045,.110,.02),Vector3(.022,.014,.032),"Shiny")
func g_coinboard()->void:
	box("#5B9BD9",v3(0,.31,-.014),Vector3(.74,.66,.022),"Satin")
	box("#7DBDE6",v3(0,.31,.0),Vector3(.68,.60,.008),"Satin")
	for i in 9:cord(c("#FFFFFF","Glow"),smooth([v3(-.30+i*.075,.60,.005),v3(-.29+i*.075,.42,.005),v3(-.305+i*.075,.24,.005),v3(-.295+i*.075,.08,.005)]),.0018)
	for k in [-1.,1.]:
		cord(c("#FFFDF8","Candy"),[v3(k*.348,.0,.03),v3(k*.348,.63,.03)],.013)
		for i in 5:rose(c(["#F28BA6","#FFFDF8"][i%2],"Satin"),X(v3(k*.362,.06+i*.135,.034)),.050)
	for i in 4:tube("#F6CF6B",v3((i-1.5)*.132,0,.030),.007,.092,"Candy")
	for i in 11:puff(c("#FFFFFF","Fluff"),v3(-.34+i*.068,.632+.012*(i%2),.01),Vector3(.085,.060,.060),6)
	emb("rainbow",v3(0,.70,-.01),.17)
	box("#5B9BD9",v3(0,.0,.05),Vector3(.76,.20,.014),"Satin",Vector3(-90,0,0))
func g_faircoin()->void:
	put(X(V,Vector3(90,0,0)),func():
		lathe("#F6B73C",[0,-.05,.40,-.05,.43,-.02,.43,.02,.40,.05,.35,.05,.34,.03,0,.03],"Gold")
		lathe("#F6B73C",[0,-.052,.35,-.052],"Gold"))
	emb("bunny",v3(0,0,.05),.42)
func g_piggy()->void:
	blob("#FFB3C4",v3(0,.14,-.01),Vector3(.25,.23,.29),"Shiny")
	blob("#FF93AB",v3(0,.135,.145),Vector3(.085,.065,.05),"Shiny")
	for k in [-1.,1.]:
		blob("#A24A56",v3(k*.018,.135,.170),Vector3(.013,.020,.01))
		put(X(v3(k*.075,.235,.055),Vector3(20,0,-k*30)),func():lathe("#FF93AB",[0,0,.040,0,.022,.04,0,.07],"Shiny"))
		for z in [-.08,.07]:tube("#FF93AB",v3(k*.07,0,z),.030,.055,"Shiny")
	smile(v3(0,.175,.125),.105)
	flat_("#A24A56",v3(0,.253,-.02),Vector2(.075,.016),.004,"Soft")
	cord(c("#EDC062","Gold"),range(20).map(func(i):return v3(cos(TAU*i/20.)*.044,.256,-.02+sin(TAU*i/20.)*.014)),.004,true)
	cord(c("#FF93AB","Shiny"),range(16).map(func(i):return v3(sin(i*.8)*.018,.16+cos(i*.8)*.018,-.155-i*.003)),.007)
	for i in 3:daisy(c("#FFFFFF"),c("#F6CF6B"),X(v3(.122,.13+.02*(i%2),-.06+i*.045),Vector3(0,90,0)),.034,7)
func g_fairpond()->void:
	put(X(V,V,1.),func():
		sheet(c("#8FC98A","Fluff"),[[0.,.001],[.0,.012],[.485,.012],[.500,.026],[.470,.034],[.450,.014]].map(func(e):return ring(e[0],64,.80).map(func(q):return q+v3(0,e[1]))))
		sheet(c("#7FD0EA","Shiny"),[[0.,.0155],[.462,.0155]].map(func(e):return ring(e[0],64,.80).map(func(q):return q+v3(0,e[1])))))
	for r in [.40,.27,.13]:cord(c("#C9EFFA","Glow"),ring(r,60,.78).map(func(q):return q+v3(0,.0165)),.0016,true)
	circle(26,.482,.030,func(i,p,a):
		var q:=v3(p.x,.030,p.z*.80)
		if i%4==0:put(X(q,V,.10),func():tulip_(["#EE5F7C","#F6CF6B","#C9A9F2"][i/4%3]))
		else:blob(["#DCD3E6","#F3EEF6"][i%2],q,Vector3(.055,.032,.045),"Satin"))
	for e in [[-.05,-.03],[.07,.03],[.01,.075]]:
		flat_("#6FBF74",v3(e[0],.018,e[1]),Vector2(.075,.075),.004,"Satin","flower")
		blossom(c("#F9C4D4"),c("#F6CF6B"),up(v3(e[0],.026,e[1])),.045)
func tulip_(hex:String)->void:
	cord(c("#6FAE62"),[V,v3(0,.55,0)],.04)
	for i in 5:petal(c(hex,"Satin"),X(v3(0,.50,0),Vector3(-8,i*72.,0)),.18,.36,.3)
	for k in [-1.,1.]:petal(c("#6FAE62"),X(V,Vector3(0,0,k*35)),.10,.42,.2)
func g_pondduck()->void:
	var gold:=word()=="1"
	var hex:="#FFC93C" if gold else "#FFE27A"
	var kind:="Gold" if gold else "Shiny"
	blob(hex,v3(0,.065,-.01),Vector3(.19,.13,.24),kind)
	blob(hex,v3(0,.085,-.125),Vector3(.10,.07,.09),kind,Vector3(35,0,0))
	blob(hex,v3(0,.175,.065),Vector3(.145,.140,.140),kind)
	for k in [-1.,1.]:blob("#FFF0B0" if not gold else "#FFDB73",v3(k*.092,.080,-.02),Vector3(.045,.080,.135),kind,Vector3(12,0,k*12))
	smile(v3(0,.185,.130),.075)
	blob("#FF9A3D",v3(0,.168,.148),Vector3(.060,.024,.045),"Shiny")
	cord(c("#EDC062","Gold"),range(18).map(func(i):return v3(cos(TAU*i/18.)*.030,.272+sin(TAU*i/18.)*.030,.055)),.0065,true)
	if gold:emb("crown",v3(0,.262,.085),.060)
	else:bow(c("#EE5F7C","Satin"),X(v3(0,.118,.118),Vector3(-20,0,0)),.060)
	for i in 3:flat("star","#F28BA6",X(v3((i-1)*.045,.002,.0),Vector3(90,0,0)),Vector2(.036,.036),.004)
func g_hookring()->void:
	lathe("#F28BA6",[.145,-.018,.180,-.016,.192,.0,.180,.016,.145,.018,.134,.0,.145,-.018],"Candy")
	circle(12,.186,0,func(i,p,a):blob("#FFFFFF",p,Vector3.ONE*.022,"Pearl"))
	for i in 3:
		var a:=TAU*i/3.
		cord(c("#FFFDF8","Satin"),[v3(sin(a)*.165,.01,cos(a)*.165),v3(0,.24,0)],.004)
	bow(c("#EE5F7C","Satin"),X(v3(0,.245,.0)),.10,c("#EDC062","Gold"))
func g_napcat()->void:
	var k:=int(word())
	var hex:String=["#F6B77A","#D8D3E6","#FFF6EA","#8A7A98"][k]
	var dark:String=["#DB8E4E","#A9A2C4","#C98F6A","#FFF6EA"][k]
	blob(hex,v3(0,.075),Vector3(.40,.15,.24),"Velvet")
	blob(hex,v3(.115,.085,.045),Vector3(.185,.135,.165),"Velvet")
	for q in [-1.,1.]:put(X(v3(.115+q*.055,.135,.04),Vector3(0,0,-q*22)),func():
		lathe(hex,[0,0,.028,0,.018,.026,0,.050],"Velvet")
		blob("#F9B4C4",v3(0,.018,.014),Vector3(.022,.026,.012),"Velvet"))
	for q in [-1.,1.]:
		cord(c("#5A3440","Shiny"),range(7).map(func(i):return v3(.115+q*.034+cos(PI*i/6.)*.014,.090-sin(PI*i/6.)*.009,.126)),.0032)
		blob("#F79AA8",v3(.115+q*.058,.072,.114),Vector3(.024,.014,.012))
	blob("#EE8FA6",v3(.115,.079,.131),Vector3(.012,.008,.008),"Shiny")
	cord(c(hex,"Velvet"),smooth([v3(-.17,.06,.02),v3(-.19,.05,.10),v3(-.08,.035,.135),v3(.01,.03,.13)]),.021)
	blob(dark,v3(.01,.03,.13),Vector3.ONE*.045,"Velvet")
	match k:
		0:for i in 4:cord(c(dark,"Velvet"),range(7).map(func(j):return v3(-.13+i*.045,.075+sin(PI*(j+1)/8.)*.077,cos(PI*(j+1)/8.)*.115)),.008)
		1:
			for i in 3:blob(dark,v3(-.12+i*.075,.125,.03*(i%2)),Vector3(.07,.05,.08),"Velvet")
			emb("crescent",v3(-.03,.15,.03),.05,Vector3(-60,0,0))
		2:
			blob(dark,v3(-.09,.115,.02),Vector3(.12,.075,.15),"Velvet")
			blob("#4A3340",v3(.145,.135,.02),Vector3(.075,.055,.08),"Velvet")
		3:
			blob(dark,v3(.115,.066,.088),Vector3(.085,.050,.075),"Velvet")
			bow(c("#F6CF6B","Satin"),X(v3(.05,.05,.115),Vector3(-15,-20,0)),.050,c("#EDC062","Gold"))
func g_napcushion()->void:
	pillow("#C9B0EE",v3(0,.055,0),Vector3(.60,.11,.46))
	for k in [-1.,1.]:
		for q in [-1.,1.]:
			for i in 5:cord(c("#F6CF6B","Gold"),[v3(k*.27,.055,q*.20),v3(k*(.31+.012*sin(i*2.)),.03+.01*i,q*(.23+.012*cos(i*2.)))],.004)
	circle(8,.17,.112,func(i,p,a):flat_(["#FFFDF8","#F7A9BC"][i%2],v3(p.x,.098,p.z*.7),Vector2(.045,.045),.006,"Satin",["star","heart"][i%2]))

# --- cups ----------------------------------------------------------------------------
func trophy(id:String)->void:
	var hex:String=Things.TOYS["cup_"+id][1]
	pedestal(hex,.075,.052,"star")
	lathe("#F2C14E",[0,.052,.030,.053,.020,.066,.016,.082,.050,.100,.076,.135,.084,.176,.088,.180,.080,.182,.070,.140,.045,.110,0,.104],"Gold",14,.012)
	cord(c(hex,"Candy"),ring(.0845,44).map(func(q):return q+v3(0,.180)),.0045,true)
	for k in [-1.,1.]:cord(c("#F2C14E","Gold"),smooth([v3(k*.078,.165),v3(k*.118,.170),v3(k*.120,.128),v3(k*.066,.118)]),.0060)
	circle(6,.0815,.150,func(i,p,a):
		if i%3:blob(hex,v3(p.x,.150,p.z),Vector3.ONE*.013,"Shiny"))
	smile(v3(0,.140,.074),.042)
	var at_:=v3(0,.180,0)
	put(X(at_),func():
		var pieces:Dictionary={"golf":[g_strawball,.075,.040],"bowling":[g_penguin,.29,0.],"basket":[g_peach,.078,.036],"rings":[g_earbunny,.27,0.],"archery":[g_moontarget,.10,0.],"soccer":[g_melonball,.080,.038],"pingpong":[g_paddle,.36,.045],
			"hockey":[g_puck,.42,.0],"claw":[g_sleepcloud,.24,0.],"balloons":[g_zoo,.17,.045],"marble":[g_hopper,.42,0.],"pinball":[g_shroom,.50,0.],"coins":[g_piggy,.37,0.],"ducks":[g_pondduck,.40,0.],"stack":[g_napcat,.36,.0]}
		for e in {"kart":["kart",.30,.004],"sled":["sled",.26,.004],"boats":["teaboat",.32,0.],"petrace":["hurdle",.30,0.],"dashrun":["jamjar",.36,0.],"dance":["dancepad",.42,.004],"snowfight":["snowman",.40,0.],"angling":["fishreel",.46,.004],"chairs":["tinychair",.42,0.],"digging":["digshovel",.24,-.010]}.get(id,[]):
			if e is String:pieces[id]=[Callable(self,"g_"+e)]
			else:pieces[id].append(e)
		var e:Array=pieces[id]
		w=["0"]
		put(X(v3(0,e[2],0),V,e[1]),e[0]))

# --- icons ---------------------------------------------------------------------------
func i_arcade()->void:
	put(X(v3(0,0,0),V,.10),func():
		tube("#FFFDF8",v3(-.5,0,0),.05,1.0,"Candy")
		tube("#FFFDF8",v3(.5,0,0),.05,1.0,"Candy")
		for i in 6:put(X(v3(-.5+i*.2,1.0,0)),func():box(["#EE5F7C","#FFFDF8"][i%2],v3(0,.10,.12),Vector3(.2,.42,.05),"Satin",Vector3(-35,0,0)))
		box("#C9B0EE",v3(0,.30,.08),Vector3(1.15,.50,.10),"Satin")
		emb("star",v3(0,.32,.16),.34)
		put(X(v3(0,.62,.10),V,1.),func():g_piggy()))
func i_ticket()->void:
	put(X(v3(0,.05,0),Vector3(0,-14,14)),func():
		box("#FFD35C",V,Vector3(.12,.066,.006),"Satin")
		for k in [-1.,1.]:for i in 5:blob("#FFF6E8",v3(k*.060,-.026+i*.013,0),Vector3(.008,.008,.010),"Satin")
		flat("star","#EE5F7C",X(v3(0,0,.004)),Vector2(.044,.044),.006,"Candy")
		for k in [-1.,1.]:flat("heart","#F28BA6",X(v3(k*.038,0,.004)),Vector2(.016,.016),.004,"Candy"))

# --- plush prizes --------------------------------------------------------------------
## A sitting friend with soft paws, stitched seams and a tag. o may hold: belly,
## ear (round long cat floppy none), paw, size, head, eye height, nose, tail.
func friend(hex:String,o:={},surface:="Fluff")->void:
	var belly:String=o.get("belly","#FFF6E8")
	var paw:String=o.get("paw",hex)
	var fat:float=o.get("fat",1.)
	blob(hex,v3(0,.082),Vector3(.165*fat,.165,.150),surface)
	if belly:blob(belly,v3(0,.078,.022),Vector3(.115*fat,.120,.118),surface)
	var hs:Vector3=o.get("head",v3(.195,.165,.170))
	blob(hex,v3(0,.205,.008),hs,surface)
	for k in [-1.,1.]:
		blob(paw,v3(k*.062*fat,.030,.070),v3(.062,.056,.085),surface)
		pad(c("#F9B4C4","Satin"),"heart",X(v3(k*.062*fat,.032,.113)),Vector2(.026,.026),.004)
		blob(paw,v3(k*.086*fat,.115,.042),v3(.046,.080,.050),surface,Vector3(-28,0,k*34))
		match str(o.get("ear","round")):
			"round":
				blob(hex,v3(k*.068,.282,0),v3(.062,.062,.038),surface)
				blob(o.get("inner","#F9B4C4"),v3(k*.068,.282,.012),v3(.038,.038,.022),"Satin")
			"cat":put(X(v3(k*.060,.262,0),Vector3(0,0,-k*22)),func():
				lathe(hex,[0,0,.036,0,.026,.028,.008,.060,0,.063],surface)
				pad(c(o.get("inner","#F9B4C4"),"Satin"),"drop",X(v3(0,.026,.024),Vector3(-16,0,0)),Vector2(.024,.036),.005))
			"long":
				blob(hex,v3(k*.040,.345,-.004),v3(.046,.150,.034),surface,Vector3(0,0,-k*9))
				blob(o.get("inner","#F9B4C4"),v3(k*.040,.345,.010),v3(.024,.110,.016),"Satin",Vector3(0,0,-k*9))
			"floppy":blob(o.get("inner",hex),v3(k*.104,.205,.012),v3(.044,.115,.060),surface,Vector3(0,0,k*12))
	var y:float=o.get("face",.205)
	smile(v3(0,y,.008+hs.z*.5),.092)
	if o.get("nose","")!="":blob(o.nose,v3(0,y-.006,.016+hs.z*.5),v3(.018,.012,.012),"Shiny")
	if o.has("tail"):blob(o.tail,v3(0,.055,-.080),Vector3.ONE*.052,surface)
	stitches(c("#FFFFFF"),range(11).map(func(i):return v3((i-5)*.0002,.030+i*.0105,.082+.0008*i*(10-i)*.35)),6,.0016)
	pad(c("#FFFFFF","Satin"),"square",X(v3(.086*fat,.050,-.030),Vector3(0,65,-12)),Vector2(.024,.032),.002)
	pad(c("#EE5F6E"),"heart",X(v3(.088*fat,.050,-.029),Vector3(0,65,-12)),Vector2(.013,.013),.003)
func hug(id:String)->void:
	var hex:String=Arcade.HUGS[id][1]
	call("h_"+id,hex)
func horns(hex:String,x:float,y:float,s:float)->void:
	for k in [-1.,1.]:cord(c(hex,"Satin"),smooth([v3(k*x,y,0),v3(k*(x+.022*s),y+.012*s,0),v3(k*(x+.024*s),y+.040*s,.004)]),.0095*s)
func bill_(hex:String,y:float,z:float,s:=1.)->void:blob(hex,v3(0,y,z),v3(.046,.022,.040)*s,"Satin")
func wings_(hex:String,surface:="Fluff")->void:
	for k in [-1.,1.]:
		for i in 3:blob(hex,v3(k*(.090+.010*i),.118-.024*i,.0-.008*i),v3(.030,.075-.012*i,.075),surface,Vector3(0,0,k*(24+12*i)))
func leafs(p:Vector3,n:int,s:float,hex:="#6FAE62")->void:
	for i in n:petal(c(hex,"Satin"),X(p,Vector3(-38,360.*i/n,0)),s*.42,s,.25)

func h_strawberrycow(h:String)->void:
	friend(h,{"ear":"floppy","inner":"#F7A9B8","nose":""})
	for e in [[-.055,.245,.060,.055],[.070,.130,.045,.050],[-.075,.065,.045,.045],[.052,.262,-.02,.05]]:blob("#F0697E",v3(e[0],e[1],e[2]),v3(e[3],e[3]*.9,e[3]*.8),"Fluff")
	blob("#FBC3CF",v3(0,.178,.082),v3(.090,.056,.040),"Fluff")
	for k in [-1.,1.]:blob("#C2576B",v3(k*.018,.180,.102),v3(.011,.014,.008))
	horns("#FFF3D8",.050,.272,1.)
	leafs(v3(0,.284,0),6,.050)
	straw_berry(v3(0,.085,.105),.048)
func h_toastcat(h:String)->void:
	flat("cloud","#C98549",X(v3(0,.150,-.020)),Vector2(.270,.290),.060,"Fluff")
	flat("cloud","#FFE9C2",X(v3(0,.150,.022)),Vector2(.225,.245),.034,"Fluff")
	for k in [-1.,1.]:
		put(X(v3(k*.080,.262,0),Vector3(0,0,-k*18)),func():lathe("#C98549",[0,0,.036,0,.024,.032,0,.060],"Fluff"))
		blob(h,v3(k*.055,.026,.050),v3(.060,.052,.080),"Fluff")
		blob(h,v3(k*.112,.125,.040),v3(.044,.070,.050),"Fluff",Vector3(-20,0,k*40))
	smile(v3(0,.165,.060),.105)
	flat("square","#FFF08A",X(v3(.030,.232,.058),Vector3(0,0,14)),Vector2(.052,.046),.020,"Shiny")
	flat("cloud","#F2B13C",X(v3(.024,.218,.046)),Vector2(.105,.060),.010,"Shiny")
	cord(c("#C98549","Fluff"),smooth([v3(.07,.04,-.05),v3(.14,.05,-.07),v3(.15,.12,-.06)]),.016)
func h_avobear(h:String)->void:
	friend(h,{"belly":"#EDF3B8","inner":"#EDF3B8","nose":"#4A3340"})
	blob("#9A6A45",v3(0,.080,.076),v3(.066,.070,.040),"Shiny")
	leafs(v3(0,.286,0),2,.048)
	cord(c("#8A5A3C"),[v3(0,.282),v3(.004,.312)],.006)
func h_sushiseal(h:String)->void:
	blob("#FFFFFF",v3(0,.052),v3(.190,.090,.290),"Fluff")
	for i in 40:blob("#FDFBF4",v3(sin(i*2.4)*.088,.045+.03*cos(i*1.7),cos(i*2.4)*.135),v3(.022,.016,.030),"Satin")
	blob(h,v3(0,.115,-.01),v3(.165,.105,.270),"Fluff")
	blob(h,v3(0,.165,.085),v3(.165,.145,.150),"Fluff")
	for k in [-1.,1.]:
		blob(h,v3(k*.095,.100,.050),v3(.075,.024,.060),"Fluff",Vector3(0,0,-k*22))
		blob(h,v3(k*.038,.120,-.160),v3(.050,.022,.080),"Fluff",Vector3(-15,k*24,0))
		for t in 2:cord(c("#8A8FA0"),[v3(k*.045,.150-.010*t,.150),v3(k*.080,.152-.018*t,.140)],.0014)
	lathe("#3E5B48",[0,0,0,0])if false else null
	box("#3E5B48",v3(0,.092,-.035),v3(.196,.150,.052),"Satin")
	smile(v3(0,.170,.158),.090)
	blob("#4A3340",v3(0,.160,.166),v3(.020,.014,.012),"Shiny")
	flat("cloud","#FF8E6E",X(v3(0,.238,.075),Vector3(-90,0,0)),Vector2(.070,.060),.022,"Shiny")
func h_moonbear(h:String)->void:
	friend(h,{"belly":"","inner":"#FFE08A","nose":"#4A3340"})
	flat("star","#FFE08A",X(v3(-.045,.262,.052),Vector3(-40,-10,10)),Vector2(.034,.034),.007,"Glow")
	put(X(v3(0,.082,.078)),func():emb("crescent",V,.090))
	for i in 12:blob("#FFE9A8",v3(sin(i*2.4)*.072,.06+i*.018,-.02-cos(i*2.4)*.050),Vector3.ONE*.010,"Glow")
	dome("#A9A5E0",v3(0,.272,-.010),.052,.055,"Fluff",8)
	blob("#FFE08A",v3(.0,.335,-.01),Vector3.ONE*.026,"Fluff")
func h_cactushog(h:String)->void:
	friend("#FFE6CC",{"belly":"#FFF6EA","ear":"none","nose":"#4A3340"})
	blob(h,v3(0,.150,-.034),v3(.225,.255,.150),"Fluff")
	for i in 54:
		var y:=1.-2.*(i+.5)/54.
		var a:=i*2.4
		var d:=v3(sin(a)*sqrt(1-y*y),y,cos(a)*sqrt(1-y*y))
		if d.z<.35:cord(c("#FFFDF0"),[v3(0,.150,-.034)+d*v3(.110,.125,.073),v3(0,.150,-.034)+d*v3(.128,.143,.088)],.0022)
	for e in [[0.,.285],[-.05,.262],[.055,.255]]:blossom(c("#F28BA6","Satin"),c("#F6CF6B"),X(v3(e[0],e[1],-.005),Vector3(-55,0,e[0]*-500)),.050)
func h_donutdino(h:String)->void:
	friend(h,{"ear":"none","belly":"#FFF3C4"})
	for i in 6:put(X(v3(0,.292-.040*i,-.052-.016*sin(i*.6)-.008*i),Vector3(-50-12*i,0,0)),func():pad(c(["#F28BA6","#F6CF6B"][i%2],"Satin"),"heart",X(V),Vector2(.040,.040),.012,30,true))
	cord(c(h,"Fluff"),smooth([v3(0,.050,-.050),v3(.03,.035,-.110),v3(.09,.035,-.130)]),.026)
	put(X(v3(0,.118,.030),Vector3(-14,0,0)),func():
		lathe("#F2B26B",[.072,-.030,.110,-.024,.120,.0,.110,.020,.072,.026,.062,.0,.072,-.030],"Satin")
		lathe("#F7A9C4",[.070,.012,.114,.006,.116,.020,.092,.034,.070,.026],"Shiny",12,.03)
		circle(14,.094,.034,func(i,p,a):blob(["#FFFFFF","#F6CF6B","#8CC8EC"][i%3],p,v3(.012,.005,.005),"Satin",Vector3(0,a*2.,0))))
func h_lemonlion(h:String)->void:
	circle(12,.098,0,func(i,p,a):petal(c(["#FFD23F","#FFF3A6"][i%2],"Fluff"),X(v3(0,.205,-.012)+v3(p.x,p.z,0)*.45,Vector3(0,0,-a)),.060,.092,.12))
	friend(h,{"nose":"#D98B3A","inner":"#FFF6C9"})
	cord(c(h,"Fluff"),smooth([v3(.06,.04,-.06),v3(.12,.06,-.08),v3(.13,.12,-.07)]),.010)
	put(X(v3(.13,.145,-.07),V,.055),func():
		blob("#FFD23F",V,v3(.8,1.,.8),"Satin")
		leaf(c("#6FAE62"),X(v3(0,.5,0),Vector3(-40,0,0)),.5))
	leafs(v3(.02,.282,.01),2,.040)
func h_peachpig(h:String)->void:
	friend(h,{"belly":"#FFE6D6","ear":"cat","inner":"#FF9FA6","fat":1.12})
	blob("#FF9FA6",v3(.050,.235,-.010),v3(.120,.110,.140),"Fluff")
	blob("#FF9FA6",v3(0,.198,.094),v3(.058,.042,.030),"Fluff")
	for k in [-1.,1.]:blob("#B05560",v3(k*.012,.198,.109),v3(.009,.014,.008))
	cord(c("#8A5A3C"),[v3(0,.282),v3(.006,.312)],.006)
	leafs(v3(.004,.300,0),2,.058)
	cord(c("#FF9FA6","Fluff"),range(14).map(func(i):return v3(sin(i*.8)*.013,.075+cos(i*.8)*.013,-.078-i*.003)),.006)
func h_cloudsheep(h:String)->void:
	friend("#F7E3D6",{"ear":"floppy","inner":"#F7D2C4","belly":""})
	for i in 30:
		var y:=1.-2.*(i+.5)/30.
		var a:=i*2.4
		var d:=v3(sin(a)*sqrt(1-y*y),y,cos(a)*sqrt(1-y*y))
		blob(h,v3(0,.088,-.008)+d*v3(.080,.066,.072),Vector3.ONE*.062,"Fluff")
	for i in 9:blob(h,v3(sin(i*2.4)*.055,.275+.010*(i%3),cos(i*2.4)*.040-.01),Vector3.ONE*.062,"Fluff")
	emb("rainbow",v3(0,.100,.105),.085)
	for k in [-1.,1.]:for i in 2:blob("#9FD0F2",v3(k*(.10+.02*i),.030-.0*i,.02+.05*i),v3(.012,.018,.012),"Shiny")
func h_mushfrog(h:String)->void:
	friend(h,{"ear":"none","belly":"#F6F8D4"})
	put(X(v3(0,.252,-.004)),func():
		dome("#E9586B",V,.132,.085,"Fluff")
		lathe("#FFF3DC",[0,-.004,.128,-.002,.0,.004],"Satin")
		for i in 9:
			var a:=i*2.4
			var r:=.02+.0115*i
			blob("#FFFDF8",v3(sin(a)*r,.086-.0045*i-.0004*i*i,cos(a)*r),v3(.030,.013,.030),"Satin"))
	for k in [-1.,1.]:blob("#F79AA8",v3(k*.066,.182,.078),v3(.026,.016,.012))
	emb("snail",v3(.090,.036,.092),.050)
func h_cinnasnail(h:String)->void:
	blob("#FFE3C2",v3(0,.030,.010),v3(.120,.060,.270),"Fluff")
	blob("#FFE3C2",v3(0,.115,.110),v3(.115,.170,.105),"Fluff")
	put(X(v3(0,.135,-.040),Vector3(0,90,0)),func():
		for i in 58:
			var a:=i*.30
			var r:=.108-.0018*i
			blob(h if i%2 else "#D99A5E",v3(cos(a)*r,sin(a)*r,0),v3(.046,.046,.105-.0004*i),"Fluff")
		for q in [-1.,1.]:cord(c("#FFFDF8","Shiny"),range(40).map(func(i):
			var a=i*.34
			var r=.110-.0024*i
			return v3(cos(a)*r,sin(a)*r,q*(.052+.0002*i))),.007))
	for k in [-1.,1.]:
		cord(c("#FFE3C2","Fluff"),smooth([v3(k*.028,.190,.110),v3(k*.040,.235,.118),v3(k*.046,.255,.120)]),.009)
		blob("#F28BA6",v3(k*.046,.262,.120),Vector3.ONE*.026,"Satin")
	smile(v3(0,.140,.162),.085)
func h_matchaturtle(h:String)->void:
	friend("#D9E8B0",{"ear":"none","belly":"#FFF6DC"})
	put(X(v3(0,.100,-.030),Vector3(-72,0,0)),func():
		dome(h,V,.112,.080,"Fluff")
		cord(c("#FFF6DC","Fluff"),ring(.112,40),.013,true)
		for i in 7:flat_("#7FAE62",v3(sin(TAU*i/6.)*.062*(1 if i<6 else 0),.058 if i<6 else .082,cos(TAU*i/6.)*.062*(1 if i<6 else 0)),Vector2(.042,.042),.010,"Satin","flower"))
	put(X(v3(0,.270,0)),func():
		lathe("#FFFDF8",[0,0,.040,0,.058,.030,.060,.034,.052,.032,.036,.008,0,.006],"Shiny")
		lathe("#8FBF5F",[0,.022,.050,.024,0,.026],"Shiny"))
func h_bobabear(h:String)->void:
	friend(h,{"belly":"#FFF1DC","nose":"#4A3340","inner":"#FFF1DC"})
	put(X(v3(0,.070,.095),Vector3(-6,0,0)),func():
		lathe("#F6DCC0",[0,-.030,.030,-.030,.040,.040,0,.040],"Glass")
		for i in 8:blob("#4A3340",v3(sin(i*2.4)*.022,-.022+.008*(i%2),cos(i*2.4)*.022),Vector3.ONE*.014,"Shiny")
		lathe("#F28BA6",[0,.040,.043,.040,.040,.050,0,.056],"Candy")
		cord(c("#EE5F7C","Candy"),[v3(0,.045),v3(.016,.095)],.0055))
	dome("#F28BA6",v3(0,.276,-.005),.050,.026,"Candy")
	cord(c("#EE5F7C","Candy"),[v3(.01,.290),v3(.03,.350)],.009)
func h_eggchick(h:String)->void:
	put(X(v3(0,.012,0)),func():flat("cloud","#FFFFFF",up(V),Vector2(.330,.290),.026,"Satin"))
	blob(h,v3(0,.125,0),v3(.205,.195,.190),"Fluff")
	smile(v3(0,.140,.094),.110)
	put(X(v3(0,.128,.094),Vector3(90,0,0)),func():lathe("#FF9A3D",[0,0,.018,0,0,.034],"Satin"))
	for k in [-1.,1.]:
		blob(h,v3(k*.100,.115,.005),v3(.038,.080,.075),"Fluff",Vector3(0,0,k*28))
		for t in 3:blob("#FF9A3D",v3(k*.045+(t-1)*.016,.030,.092),v3(.014,.012,.030),"Satin")
	lathe("#FFFDF8",[0,.262,.055,.250,.092,.215,.098,.196],"Shiny",0,0)
	for i in 9:put(X(v3(sin(TAU*i/9.)*.096,.200,cos(TAU*i/9.)*.096),Vector3(0,40.*i,180)),func():lathe("#FFFDF8",[0,0,.022,0,0,.022],"Shiny"))
func h_pancakepup(h:String)->void:
	for i in 3:put(X(v3(.004*(i-1),.018+.030*i,0)),func():
		lathe(h,[0,-.014,.128-.006*i,-.014,.140-.006*i,.0,.128-.006*i,.014,0,.014],"Fluff")
		lathe("#D99A5E",[.126-.006*i,-.008,.1415-.006*i,0,.126-.006*i,.008],"Fluff"))
	flat_("#C9762E",v3(0,.092,0),Vector2(.215,.200),.010,"Shiny","cloud")
	for k in [-1.,1.]:blob("#C9762E",v3(k*.098,.070,.075),v3(.026,.056,.018),"Shiny")
	blob("#FFF1DC",v3(0,.170,.006),v3(.190,.160,.165),"Fluff")
	for k in [-1.,1.]:
		blob("#D99A5E",v3(k*.100,.172,.006),v3(.046,.115,.066),"Fluff",Vector3(0,0,k*14))
		blob("#FFF1DC",v3(k*.050,.100,.085),v3(.050,.036,.050),"Fluff")
	blob("#D99A5E",v3(.040,.205,.050),v3(.070,.070,.050),"Fluff")
	smile(v3(0,.172,.088),.095)
	blob("#4A3340",v3(0,.166,.096),v3(.024,.017,.014),"Shiny")
	flat("square","#FFF08A",X(v3(-.020,.256,.012),Vector3(-80,0,20)),Vector2(.050,.046),.020,"Shiny")
func h_melonwhale(h:String)->void:
	blob(h,v3(0,.110,0),v3(.240,.200,.270),"Fluff")
	for k in 6:cord(c("#4E9A5C","Fluff"),range(9).map(func(i):
		var a=-.2+i*.40
		return v3((k-2.5)*.036+sin(i*1.8)*.006,.110+sin(a)*.099*sqrt(1.-pow((k-2.5)/3.6,2.)),-cos(a)*-.132*sqrt(1.-pow((k-2.5)/3.6,2.)))),.007)
	blob("#FF8D93",v3(0,.082,.024),v3(.215,.130,.236),"Fluff")
	smile(v3(0,.120,.140),.110)
	for i in 6:blob("#4A3340",v3((i-2.5)*.028,.052+.010*(i%2),.118-.006*absf(i-2.5)),v3(.009,.014,.008),"Shiny")
	for k in [-1.,1.]:
		blob(h,v3(k*.130,.080,.030),v3(.080,.026,.060),"Fluff",Vector3(0,-k*20,-k*25))
		blob(h,v3(k*.048,.185,-.150),v3(.090,.030,.055),"Fluff",Vector3(0,k*25,k*20))
	cord(c(h,"Fluff"),smooth([v3(0,.110,-.100),v3(0,.140,-.140),v3(0,.180,-.150)]),.034)
	for k in [-1.,0.,1.]:cord(c("#BFE6F7","Shiny"),smooth([v3(0,.205),v3(k*.020,.250),v3(k*.048,.250-.012*absf(k))]),.007)
func h_tulipbee(h:String)->void:
	friend(h,{"ear":"none","belly":""})
	for y in [.055,.100]:cord(c("#6A4A3A","Fluff"),ring(.081 if y<.08 else .083,36,.91).map(func(q):return q+v3(0,y)),.012,true)
	for i in 6:petal(c(["#F28BA6","#F7A9BC"][i%2],"Satin"),X(v3(0,.255,-.006),Vector3(-12,i*60.,0)),.070,.105,.35)
	for k in [-1.,1.]:
		pad(c("#EAF6FF","Glass"),"drop",X(v3(k*.100,.175,-.062),Vector3(0,k*18,-k*52)),Vector2(.085,.130),.012,30,true)
		cord(c("#6A4A3A"),smooth([v3(k*.030,.275,.040),v3(k*.046,.320,.055),v3(k*.066,.328,.062)]),.004)
		blob("#6A4A3A",v3(k*.066,.328,.062),Vector3.ONE*.016,"Shiny")
func h_puddingcat(h:String)->void:
	lathe(h,[0,0,.125,0,.130,.012,.106,.180,.096,.205,0,.208],"Shiny",0,0)
	lathe("#A9622E",[0,.200,.100,.196,.104,.180,.108,.160,.100,.206,.070,.216,0,.218],"Shiny",9,.05)
	for k in [-1.,1.]:
		put(X(v3(k*.062,.205,0),Vector3(0,0,-k*14)),func():lathe("#A9622E",[0,0,.030,0,.020,.028,0,.052],"Shiny"))
		blob(h,v3(k*.070,.026,.104),v3(.052,.042,.050),"Shiny")
		for t in 2:cord(c("#A9622E"),[v3(k*.066,.110-.012*t,.098),v3(k*.108,.112-.022*t,.078)],.0018)
	smile(v3(0,.112,.114),.105)
	cream(v3(0,.216,0),.060)
	blob("#EE4F68",v3(0,.268,0),Vector3.ONE*.036,"Shiny")
func h_cherrytwins(h:String)->void:
	for k in [-1.,1.]:
		put(X(v3(k*.086,.090,.010*k),Vector3(0,-k*10,k*6)),func():
			blob(h if k<0. else "#F28BA6",V,v3(.165,.160,.155),"Fluff")
			smile(v3(0,.010,.080),.090)
			for q in [-1.,1.]:blob("#FFF6E8",v3(q*.040,-.076,.040),v3(.044,.030,.056),"Fluff")
			blob("#FFFFFF",v3(-.040,.050,.050),v3(.022,.030,.012),"Satin",Vector3(0,0,-30)))
		cord(c("#6FAE62","Satin"),smooth([v3(k*.080,.165,0),v3(k*.060,.240,0),v3(0,.305,0)]),.006)
	for k in [-1.,1.]:leaf(c("#7DBE68","Satin"),X(v3(0,.302,0),Vector3(0,0,-k*70)),.095)
	blob("#FFF6E8",v3(0,.070,.050),v3(.034,.024,.026),"Fluff")
	flat("heart","#FFFDF8",X(v3(0,.072,.066)),Vector2(.026,.026),.008,"Satin")
func h_axolotl(h:String)->void:
	friend(h,{"ear":"none","belly":"#FFF1F5","head":v3(.235,.150,.170)})
	for k in [-1.,1.]:
		for i in 3:
			var hue:String=["#F28BA6","#F6CF6B","#8CC8EC"][i]
			cord(c(hue,"Fluff"),smooth([v3(k*.100,.200+.026*i,-.004),v3(k*.140,.205+.042*i,-.008),v3(k*.165,.235+.048*i,-.010)]),.011)
			for j in 4:blob(hue,v3(k*(.122+.012*j),.212+.040*i+.008*j,-.006),v3(.026,.026,.016),"Fluff")
	cord(c(h,"Fluff"),smooth([v3(0,.050,-.060),v3(.03,.045,-.120),v3(.09,.070,-.140)]),.022)
	for i in 5:blob(["#F6CF6B","#9BD9C0","#C9B0EE"][i%3],v3(sin(i*2.)*.055,.055+i*.014,.079),Vector3.ONE*.011,"Satin")
func h_starfishy(h:String)->void:
	put(X(v3(0,.150,0),Vector3(-6,0,0)),func():
		for i in 5:
			var a:=TAU*i/5.
			for j in 4:blob(h,v3(sin(a),cos(a),0)*(.030+.030*j),Vector3.ONE*(.120-.018*j)*v3(1,1,.70),"Fluff")
			blob("#FFE3B8",v3(sin(a),cos(a),0)*.110+v3(0,0,.026),Vector3.ONE*.020,"Satin")
			blob("#FFE3B8",v3(sin(a),cos(a),0)*.080+v3(0,0,.036),Vector3.ONE*.015,"Satin")
		smile(v3(0,.0,.056),.110))
	emb("shell",v3(.050,.215,.040),.055)
func h_jellyocto(h:String)->void:
	blob(h,v3(0,.180,0),v3(.230,.200,.215),"Fluff")
	for i in 8:
		var a:=TAU*(i+.5)/8.
		cord(c(h,"Fluff"),smooth([v3(sin(a)*.060,.115,cos(a)*.060),v3(sin(a)*.100,.050,cos(a)*.100),v3(sin(a)*.120,.022,cos(a)*.120),v3(sin(a+.3)*.135,.040,cos(a+.3)*.135)]),.021)
		blob("#F9D3F2",v3(sin(a)*.118,.018,cos(a)*.118),v3(.026,.014,.026),"Satin")
	smile(v3(0,.165,.106),.115)
	flat("heart","#F28BA6",X(v3(.055,.245,.066),Vector3(-35,30,-10)),Vector2(.036,.036),.010,"Shiny")
	bow(c("#F6CF6B","Satin"),X(v3(-.055,.268,.030),Vector3(-35,-15,14)),.075,c("#EDC062","Gold"))
	for i in 6:blob("#FFFFFF",v3(sin(i*2.4)*.075,.225+.006*i,cos(i*2.4)*.070),Vector3.ONE*.012,"Pearl")
func h_popduck(h:String)->void:
	lathe("#FFFDF8",[0,0,.080,0,.108,.120,.112,.126,.100,.124,0,.110],"Satin",12,.05)
	for i in 6:put(X(V,Vector3(0,i*60.,0)),func():sheet(c("#EE5F7C","Satin"),[[v3(-.016,.004,.0835),v3(.016,.004,.0835)],[v3(-.022,.118,.111),v3(.022,.118,.111)]],false))
	for i in 18:blob(["#FFF3C4","#FFFDF0","#FFE28A"][i%3],v3(sin(i*2.4)*.090*sqrt(i/18.),.128+.010*(i%3),cos(i*2.4)*.090*sqrt(i/18.)),v3(.046,.040,.044),"Fluff")
	blob(h,v3(0,.200,0),v3(.170,.155,.155),"Fluff")
	smile(v3(0,.215,.074),.092)
	bill_("#FF9A3D",.196,.088)
	for i in 5:blob("#FFFDF0",v3(sin(i*2.4)*.024,.280+.006*(i%2),cos(i*2.4)*.020),Vector3.ONE*.036,"Fluff")
	for k in [-1.,1.]:blob(h,v3(k*.092,.165,.020),v3(.036,.070,.060),"Fluff",Vector3(0,0,k*36))
func h_carrotbun(h:String)->void:
	friend("#FFF3EA",{"ear":"long","inner":h,"tail":"#FFFFFF","nose":"#EE8FA6"})
	put(X(v3(0,.112,.098),Vector3(0,0,150)),func():
		lathe(h,[0,-.050,.026,-.040,.034,-.026,.022,.030,.006,.080,0,.084],"Fluff")
		for i in 3:cord(c("#E08A44"),[v3(-.018+.004*i,-.010+.024*i,.030-.007*i),v3(.004,-.008+.024*i,.032-.007*i)],.002)
		leafs(v3(0,-.050,0),0,.05)
		for i in 5:petal(c("#6FAE62"),X(v3(0,-.046,0),Vector3(150,i*72.,0)),.014,.052,.2))
	bow(c(h,"Satin"),X(v3(.052,.278,.040),Vector3(-25,0,-18)),.060)
func h_cocoaowl(h:String)->void:
	blob(h,v3(0,.125,0),v3(.220,.240,.195),"Fluff")
	blob("#F6E3CC",v3(0,.095,.030),v3(.160,.160,.150),"Fluff")
	for i in 9:blob("#D9B08C",v3((i%3-1)*.036,.060+.026*(i/3),.104-.003*absf(i%3-1)-.004*absf(i/3-1)),v3(.022,.014,.010),"Fluff")
	for k in [-1.,1.]:
		blob("#FFF6E8",v3(k*.048,.180,.072),v3(.092,.092,.050),"Fluff")
		put(X(v3(k*.070,.225,0),Vector3(0,0,-k*26)),func():lathe(h,[0,0,.030,0,.016,.034,0,.058],"Fluff"))
		blob("#8A5C42",v3(k*.108,.115,.0),v3(.040,.140,.110),"Fluff",Vector3(0,0,k*10))
		for t in 3:blob("#FF9A3D",v3(k*.045+(t-1)*.015,.008,.085),v3(.014,.014,.032),"Satin")
	smile(v3(0,.182,.098),.115)
	bill_("#FFB35C",.162,.104,.7)
	put(X(v3(0,.246,.010)),func():
		lathe("#FFFDF8",[0,0,.048,0,.050,.026,0,.026],"Shiny")
		lathe("#8A5C42",[0,.020,.046,.028,0,.030],"Shiny")
		for i in 3:blob("#FFFDF8",v3((i-1)*.022,.034,.010*(i%2)),Vector3.ONE*.022,"Fluff"))
func h_wafflefox(h:String)->void:
	friend(h,{"ear":"cat","inner":"#FFF1DC","nose":"#4A3340","belly":"#FFF1DC"})
	for k in [-1.,1.]:blob("#FFF1DC",v3(k*.052,.180,.062),v3(.080,.060,.055),"Fluff")
	put(X(v3(.105,.105,-.060),Vector3(0,0,-24)),func():
		blob(h,V,v3(.100,.210,.090),"Fluff")
		blob("#FFF1DC",v3(0,.080,0),v3(.075,.080,.070),"Fluff"))
	put(X(v3(0,.078,.092),Vector3(-8,0,0)),func():
		flat("heart","#E3A45C",X(V),Vector2(.095,.090),.020,"Satin")
		for i in 3:
			cord(c("#B9763A"),[v3(-.030,-.018+i*.018,.012),v3(.030,-.018+i*.018,.012)],.0026)
			cord(c("#B9763A"),[v3(-.018+i*.018,-.026,.012),v3(-.018+i*.018,.026,.012)],.0026))
	emb("strawberry",v3(-.056,.278,.040),.050)
func h_conepenguin(h:String)->void:
	put(X(v3(0,.0,0)),func():lathe("#E9B06A",[0,0,.018,.004,.092,.130,.098,.140,0,.140],"Satin"))
	for i in 5:
		for q in [-1.,1.]:cord(c("#C98549"),range(6).map(func(j):
			var y=.012+j*.024
			var a:float=TAU*i/5.+q*j*.24
			var r=.022+(.094-.018)*(y-.004)/.126
			return v3(sin(a)*r,y,cos(a)*r)),.0026)
	blob(h,v3(0,.195,0),v3(.205,.175,.185),"Fluff")
	lathe(h,[0,.130,.108,.130,.118,.145,.095,.165,0,.170],"Fluff",12,.06)
	for k in [-1.,1.]:
		blob("#FFFDF8",v3(k*.034,.196,.052),v3(.090,.100,.090),"Fluff")
		blob(h,v3(k*.106,.180,.010),v3(.034,.090,.055),"Fluff",Vector3(0,0,k*30))
	smile(v3(0,.204,.098),.095)
	bill_("#FFB35C",.188,.104,.75)
	lathe("#F7A9BC",[0,.290,.040,.283,.075,.262,.082,.248,.060,.262,0,.270],"Shiny",8,.05)
	blob("#EE4F68",v3(0,.304,0),Vector3.ONE*.038,"Shiny")
	put(X(v3(.055,.268,-.030),Vector3(-18,0,-26)),func():tube("#D99A5E",V,.010,.090,"Satin"))
func h_cornhamster(h:String)->void:
	friend("#F2C288",{"belly":"#FFF6E8","nose":"#EE8FA6","fat":1.08,"head":v3(.215,.165,.175)})
	for k in [-1.,1.]:blob("#FFF6E8",v3(k*.060,.180,.060),v3(.085,.066,.060),"Fluff")
	put(X(v3(0,.085,.100),Vector3(0,0,-68)),func():
		for i in 11:for j in 7:
			var a:=TAU*j/7.+i*.45
			var r:=.024*sqrt(maxf(.1,1.-pow((i-4.)/7.5,2.)))
			blob(h if (i+j)%3 else "#FFD23F",v3(sin(a)*r,-.050+i*.0105,cos(a)*r),v3(.016,.012,.014),"Shiny")
		for k in 3:petal(c("#8CC46F","Satin"),X(v3(0,-.056,0),Vector3(-16,k*120.,0)),.044,.080,.35))
	blob("#D99A5E",v3(0,.272,-.004),v3(.070,.030,.080),"Fluff")
func h_grapedragon(h:String)->void:
	friend(h,{"ear":"none","belly":"#EBDDFB"})
	for i in 12:blob(["#8E6FD0","#A586E0"][i%2],v3(sin(i*2.4)*.050,.275+.018*(i%3)-.002*i,cos(i*2.4)*.042-.010),Vector3.ONE*.046,"Shiny")
	leafs(v3(0,.318,-.01),3,.060)
	cord(c("#8A5A3C"),smooth([v3(0,.310),v3(.012,.345),v3(.034,.350)]),.006)
	horns("#FFF3D8",.060,.262,.9)
	for k in [-1.,1.]:
		for i in 3:petal(c(["#C9B0EE","#DCCFF2","#C9B0EE"][i],"Satin"),X(v3(k*.070,.145,-.050),Vector3(0,k*20,-k*(38+26*i))),.044,.115,.2)
	cord(c(h,"Fluff"),smooth([v3(0,.045,-.055),v3(-.04,.035,-.115),v3(-.10,.050,-.120)]),.022)
	flat("heart","#8E6FD0",X(v3(-.120,.062,-.118),Vector3(0,0,70)),Vector2(.046,.046),.014,"Satin")
func h_pumpkitty(h:String)->void:
	for i in 9:
		var a:=TAU*i/9.
		blob(h if i%2 else "#FFB56B",v3(sin(a)*.060,.095,cos(a)*.060),v3(.105,.180,.105),"Fluff")
	for k in [-1.,1.]:
		put(X(v3(k*.062,.172,.010),Vector3(0,0,-k*20)),func():
			lathe(h,[0,0,.036,0,.024,.034,0,.062],"Fluff")
			blob("#FFE3B8",v3(0,.022,.020),v3(.026,.032,.014),"Satin"))
		blob("#FFB56B",v3(k*.052,.022,.110),v3(.050,.040,.050),"Fluff")
		for t in 2:cord(c("#8A5A3C"),[v3(k*.075,.100-.010*t,.110),v3(k*.122,.104-.022*t,.090)],.0018)
	smile(v3(0,.110,.118),.125)
	cord(c("#6B9B4E","Satin"),smooth([v3(0,.180),v3(.006,.220),v3(.030,.238)]),.014)
	cord(c("#8CC46F"),range(18).map(func(i):return v3(-.02-.0035*i,.205+sin(i*.9)*.012,.02+cos(i*.9)*.012)),.003)
	leafs(v3(-.004,.188,0),3,.066)
func h_pearkoala(h:String)->void:
	friend(h,{"ear":"none","belly":"#F6F9D0","head":v3(.170,.170,.155),"fat":1.22})
	for k in [-1.,1.]:
		for i in 6:blob("#EAF2B8",v3(k*.100+sin(i*1.05)*.026,.236+cos(i*1.05)*.026,-.004),v3(.040,.040,.030),"Fluff")
		blob("#F9B4C4",v3(k*.100,.236,.014),v3(.040,.040,.022),"Satin")
	blob("#5A4632",v3(0,.203,.090),v3(.030,.042,.022),"Shiny")
	cord(c("#8A5A3C"),smooth([v3(0,.284),v3(.004,.312),v3(.018,.326)]),.007)
	leafs(v3(.004,.302,0),1,.075)
	for i in 10:blob("#B5C76A",v3(sin(i*2.4)*.060,.050+.011*i,.076-.002*i),Vector3.ONE*.006)
func h_planetpanda(h:String)->void:
	friend(h,{"paw":"#5B5470","inner":"#5B5470","belly":"","nose":"#4A3340"})
	for k in [-1.,1.]:
		blob("#5B5470",v3(k*.068,.284,-.002),v3(.066,.066,.036),"Fluff")
		blob("#5B5470",v3(k*.032,.202,.078),v3(.046,.054,.030),"Fluff",Vector3(0,0,k*22))
	smile(v3(0,.206,.096),.095,"#FFF6E8")
	put(X(v3(0,.102,.0),Vector3(14,0,-14)),func():
		lathe("#F6CF6B",[.100,-.004,.150,-.002,.152,.002,.100,.006],"Satin")
		lathe("#F28BA6",[.118,-.005,.130,-.005,.131,.007,.118,.007],"Satin")
		circle(9,.140,.006,func(i,p,a):blob("#FFFDF8",p,Vector3.ONE*.010,"Glow")))
	emb("star",v3(.0,.335,-.01),.050)
	cord(c("#EDC062","Gold"),[v3(0,.280),v3(0,.318)],.003)
func h_cakecorn(h:String)->void:
	put(X(V),func():lathe("#F7A9C4",[0,0,.085,0,.115,.095,.108,.100,0,.100],"Satin",18,.05))
	blob(h,v3(0,.115,0),v3(.225,.060,.215),"Fluff")
	blob(h,v3(0,.195,.010),v3(.190,.165,.170),"Fluff")
	blob("#FFE3EC",v3(0,.168,.070),v3(.105,.075,.070),"Fluff")
	smile(v3(0,.205,.096),.090)
	for k in [-1.,1.]:
		put(X(v3(k*.062,.258,-.004),Vector3(0,0,-k*18)),func():lathe(h,[0,0,.022,0,.016,.030,0,.052],"Fluff"))
		blob(h,v3(k*.070,.110,.080),v3(.050,.042,.056),"Fluff")
	put(X(v3(0,.268,.040),Vector3(16,0,0)),func():
		lathe("#F6CF6B",[0,0,.017,0,.009,.045,0,.088],"Gold")
		cord(c("#FFFDF8","Pearl"),range(20).map(func(i):return v3(sin(i*.9)*.0165*(1.-i/22.),i*.0042,cos(i*.9)*.0165*(1.-i/22.))),.0024))
	for i in 9:blob(["#F7A9C4","#F6E08A","#A9DCC9","#BFD4F7","#D6C3F2"][i%5],v3(-.012+.02*sin(i*2.),.275-.022*i,-.050-.028*sin(i*.38)),v3(.052,.050,.050),"Fluff")
	sprinkles(v3(0,.135,0),.10,14,.02)
func h_cocoabison(h:String)->void:
	friend(h,{"ear":"floppy","inner":"#8A5C42","belly":"","fat":1.14})
	for i in 22:
		var a:=TAU*i/22.
		cord(c(["#8A5C42","#A9775A"][i%2],"Fluff"),smooth([v3(sin(a)*.070,.105,cos(a)*.064),v3(sin(a)*.100,.060,cos(a)*.094),v3(sin(a+.1)*.104,.022,cos(a+.1)*.098)]),.013)
	for i in 7:cord(c("#8A5C42","Fluff"),smooth([v3((i-3)*.008,.285,.020),v3((i-3)*.020,.268,.070),v3((i-3)*.024,.244,.084)]),.010)
	blob("#F6DCC4",v3(0,.180,.080),v3(.095,.058,.042),"Fluff")
	for k in [-1.,1.]:blob("#8A5C42",v3(k*.018,.183,.101),v3(.010,.013,.008))
	horns("#FFF3D8",.066,.262,1.5)
	for i in 3:box("#FFFDF8",v3((i-1)*.042,.300+.010*(i%2),-.010),v3(.036,.032,.034),"Fluff",Vector3(0,20*i,10*(i-1)))
