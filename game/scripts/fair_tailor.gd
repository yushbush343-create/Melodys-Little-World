extends "res://scripts/town_tailor.gd"
## Everything of the working town: the tools of the 20 jobs, 20 mailed recipes,
## 20 festival centrepieces and the keepsake each festival leaves behind.
const Fair := preload("res://play/festival_data.gd")

func make(kind:String,id:String)->Node3D:
	if kind=="toy" and id.begins_with("globe_fair_"):
		start({"Strawberry":"#E9394F","Seeds":"#FFE39A","Leaves":"#6FAE62"})
		on("Stand")
		keepsake(id.trim_prefix("globe_fair_"))
	elif kind=="tool" and has_method("t_"+id.get_slice("_",0)):
		start({"Strawberry":"#E9394F","Seeds":"#FFE39A","Leaves":"#6FAE62"})
		on("Stand")
		w=Array(id.split("_")).slice(1)
		call("t_"+id.get_slice("_",0))
	elif kind=="spot" and id.begins_with("fair_"):
		start({"Strawberry":"#E9394F","Seeds":"#FFE39A","Leaves":"#6FAE62"})
		on("Stand")
		_colours(id.trim_prefix("fair_"))
		call("c_"+id.trim_prefix("fair_"))
	elif kind=="icon" and id in ["jobs","favors","calendar"]:
		start({"Strawberry":"#E9394F","Seeds":"#FFE39A","Leaves":"#6FAE62"})
		on("Stand")
		call("i_"+id)
	else:return super(kind,id)
	finish()
	for m in piece.find_children("*","MeshInstance3D",true,false):m.layers=1
	return piece

var C_ := "" # third colour of a festival
func _colours(id:String)->void:
	A=Fair.DAYS[id][10][0]
	B=Fair.DAYS[id][10][1]
	C_=Fair.DAYS[id][10][2]

func one()->int:return int(word()) if word().is_valid_int() else 0
func mug_(p:Vector3,s:float,turn_:=V)->void:put(X(p,turn_),func():smile(V,s))

# --- tools of the trade ----------------------------------------------------------------
func t_teacup()->void:
	lathe("#FFFDF8",[0,0,.17,0,.19,.012,.31,.035,.33,.052,.30,.056,.18,.040,0,.040],"Shiny")
	lathe("#FFF7F2",[0,.04,.10,.04,.11,.055,.17,.10,.205,.19,.222,.30,.212,.302,.19,.19,.15,.10,.08,.066,0,.062],"Shiny")
	cord(c("#F28BA6","Shiny"),ring(.218,48).map(func(q):return q+v3(0,.302)),.012,true)
	cord(c("#FFF7F2","Shiny"),smooth([v3(-.205,.25),v3(-.30,.255),v3(-.325,.18),v3(-.27,.115),v3(-.17,.125)]),.020)
	for i in 5:
		var a:=-.9+.45*i
		emb(["heart","star","heart","star","heart"][i],v3(sin(a)*.207,.185,cos(a)*.207),.055,Vector3(-12,rad_to_deg(a),0))
	cord(c("#F2C14E","Gold"),ring(.315,44).map(func(q):return q+v3(0,.052)),.008,true)

func t_kettle()->void:
	lathe("#7FB59A",[0,0,.20,0,.27,.05,.29,.14,.24,.24,.13,.29,.10,.30,0,.30],"Shiny",0,0)
	lathe("#5F9A80",[0,.29,.115,.29,.10,.325,.03,.345,0,.345],"Shiny")
	blob("#F28BA6",v3(0,.375),Vector3.ONE*.065,"Shiny")
	cord(c("#7FB59A","Shiny"),smooth([v3(-.24,.12),v3(-.35,.17),v3(-.40,.27),v3(-.47,.30)]),.040)
	cord(c("#B98254","Satin"),smooth([v3(-.14,.27),v3(-.13,.46),v3(0,.53),v3(.13,.46),v3(.14,.27)]),.022)
	mug_(v3(0,.13,.285),.10,Vector3(-4,0,0))
	for k in [-1.,1.]:emb("blossom",v3(k*.17,.20,.20),.075,Vector3(-20,k*40,0))

func t_bun()->void:
	var tone_:String=["#F6E3C4","#E9A857","#9A6238"][one()]
	var under:String=["#EBD2AC","#D08B40","#7C4B2A"][one()]
	lathe(under,[0,0,.23,0,.31,.05,.325,.12,0,.12],"Soft")
	lathe(tone_,[0,.06,.315,.08,.328,.15,.292,.25,.17,.325,0,.345],"Satin",0,0)
	for i in 3:cord(c(tone(under,.12)),smooth([v3(-.12+.12*i,.335-.03*absf(i-1),-.16),v3(-.10+.12*i,.350-.03*absf(i-1),0),v3(-.12+.12*i,.32-.03*absf(i-1),.13)]),.016)
	for i in 14:blob("#FFF6DE",v3(sin(i*2.4)*(.07+.012*i),.335-.0011*i*i,cos(i*2.4)*(.07+.012*i)-.02),Vector3(.026,.014,.036),"Soft")
	if one()==0: # still dreaming
		for k in [-1.,1.]:cord(c("#4A342F"),smooth([v3(k*.13-.035,.17,.325),v3(k*.13,.152,.335),v3(k*.13+.035,.17,.325)]),.010)
		blob("#F2A7A0",v3(0,.115,.345),Vector3(.03,.022,.02))
	elif one()==1:
		smile(v3(0,.165,.335),.125)
		for k in [-1.,1.]:blob("#F98E86",v3(k*.20,.135,.285),Vector3(.075,.045,.03))
	else: # oh dear
		for k in [-1.,1.]:
			blob("#2E1C14",v3(k*.11,.18,.325),Vector3(.045,.055,.03),"Shiny")
			cord(c("#2E1C14"),[v3(k*.15,.255,.30),v3(k*.08,.235,.32)],.008)
		cord(c("#2E1C14"),smooth([v3(-.05,.10,.345),v3(-.02,.122,.35),v3(.02,.10,.35),v3(.05,.122,.345)]),.009)

func t_basket()->void:
	for y in 5:
		var r:=.30+.018*y
		cord(c(["#C98F55","#DDA669"][y%2]),ring(r,40).map(func(q):return q+v3(0,.04+.052*y+.010*sin(atan2(q.x,q.z)*12.+PI*y))),.032,true)
	lathe("#B57B45",[0,.012,.30,.012,.30,.035,0,.035])
	cord(c("#C98F55"),smooth([v3(-.36,.25),v3(-.34,.50),v3(0,.62),v3(.34,.50),v3(.36,.25)]),.024)
	for i in 16:
		var a:=TAU*i/16.
		petal(c(["#FFF6EE","#F7B8C8"][i%2],"Soft"),X(v3(sin(a)*.36,.27,cos(a)*.36),Vector3(110,rad_to_deg(a),0)),.11,.15,.2)
	emb("strawberry",v3(0,.19,.385),.16)

func t_vase()->void:
	if one()==0:
		lathe("#BFE0F2",[0,0,.14,0,.17,.03,.21,.13,.19,.24,.11,.34,.10,.40,.15,.45,.135,.452,.085,.40,0,.36],"Shiny")
		cord(c("#F28BA6","Satin"),ring(.112,32).map(func(q):return q+v3(0,.355)),.022,true)
		bow(c("#F28BA6","Satin"),X(v3(0,.35,.13)),.17)
		mug_(v3(0,.17,.205),.085)
	else:
		lathe("#D98A66",[0,0,.20,0,.26,.26,.30,.27,.30,.36,.26,.36,.25,.32,0,.32],"Soft")
		lathe("#6E4A35",[0,.32,.245,.32,.15,.345,0,.355],"Fluff")
		for i in 10:
			var a:=TAU*i/10.
			blob("#FFF3E4",v3(sin(a)*.305,.315,cos(a)*.305),Vector3.ONE*.038,"Shiny")
		mug_(v3(0,.16,.24),.09,Vector3(8,0,0))

func t_book()->void:
	if word()=="end":
		put(X(V,V,.5),func():
			box("#B98254",v3(0,.06),Vector3(.60,.12,.40),"Satin")
			emb("cat",v3(0,.55,.02),.86)
			box("#B98254",v3(0,.60,-.16),Vector3(.60,1.1,.07),"Satin"))
		return
	var hex:String=["#E0697F","#7E9BE0","#6FB98F","#E8A94A","#9C7BD0","#55A9B8"][one()]
	var mark_:String=["heart","crescent","acorn","bee","bunny","whale"][one()]
	for k in [-1.,1.]:put(X(v3(k*.17,.5,-.02),Vector3(0,90,0)),func():box(hex,V,Vector3(.72,1.,.05),"Velvet"))
	put(X(v3(0,.5,.33)),func():box(tone(hex,-.08),V,Vector3(.39,1.,.06),"Velvet"))
	box("#FFF4DC",v3(0,.5,-.03),Vector3(.29,.93,.64))
	for y in [.12,.18,.82,.88]:cord(c("#F2C14E","Gold"),[v3(-.185,y,.365),v3(.185,y,.365)],.014)
	mug_(v3(0,.36,.37),.12)
	emb(mark_,v3(0,.62,.37),.22)
	cord(c("#FFF1E8","Satin"),smooth([v3(.04,.98,.0),v3(.05,1.03,.2),v3(.06,.98,.36),v3(.07,.90,.40)]),.016)

func t_trolley()->void:
	box("#E9B44C",v3(0,.16,0),Vector3(1.,.07,.66),"Shiny")
	for i in 5:box("#C98F55",v3(-.38+.19*i,.205,0),Vector3(.15,.03,.60),"Satin")
	for x in [-.36,.36]:
		for z in [-.26,.26]:
			put(X(v3(x,.07,z)),func():
				cord(c("#5E5468","Shiny"),rim(.055,24),.028,true)
				blob("#FFD35C",V,Vector3(.05,.05,.05),"Gold"))
	cord(c("#E9B44C","Shiny"),smooth([v3(-.46,.18,-.26),v3(-.56,.62,-.26),v3(-.56,.66,0),v3(-.56,.62,.26),v3(-.46,.18,.26)]),.026)
	for k in 3:emb(["star","heart","star"][k],v3(-.30+.30*k,.155,.345),.11)

func t_trunk()->void:
	var hex:String=["#D9667C","#6FA8D8","#7DBB8C","#E2A24E"][one()]
	box(hex,v3(0,.24,0),Vector3(1.,.46,.56),"Velvet")
	cord(c("#FFF3E2","Satin"),[v3(-.49,.33,.285),v3(.49,.33,.285)],.010)
	for x in [-.30,.30]:
		for z in [-.29,.29]:box("#8A5A3C",v3(x,.24,z),Vector3(.085,.48,.022),"Satin")
		box("#8A5A3C",v3(x,.475,0),Vector3(.085,.022,.58),"Satin")
		blob("#F2C14E",v3(x,.33,.31),Vector3(.085,.075,.03),"Gold")
	for x in [-.47,.47]:
		for y in [.04,.44]:blob("#F2C14E",v3(x,y,.26),Vector3.ONE*.095,"Gold")
	cord(c("#8A5A3C","Satin"),smooth([v3(-.12,.47,0),v3(-.10,.55,0),v3(.10,.55,0),v3(.12,.47,0)]),.024)
	mug_(v3(0,.18,.29),.13)
	emb(["bunny","whale","frog","bear"][one()],v3(.43,.20,.295),.15,Vector3(0,0,-14))
	emb(["heart","star","blossom","crescent"][one()],v3(-.42,.17,.295),.12,Vector3(0,0,12))

func t_mailbag()->void:
	lathe("#C98A5B",[0,0,.30,0,.38,.06,.40,.26,.34,.46,.30,.54,.27,.54,.30,.44,0,.36],"Velvet",0,0)
	lathe("#7A4F34",[0,.42,.28,.42,.0,.40],"Soft")
	cord(c("#FFF1DC","Satin"),ring(.302,40).map(func(q):return q+v3(0,.54)),.026,true)
	cord(c("#8A5A3C","Satin"),smooth([v3(-.30,.52,0),v3(-.46,.66,0),v3(-.30,.86,0),v3(.30,.86,0),v3(.46,.66,0),v3(.30,.52,0)]),.024)
	pad(c("#FFF6EA","Satin"),"round",X(v3(0,.27,.395),Vector3(-3,0,0)),Vector2(.36,.36),.03,40)
	for k in [-1.,1.]:blob("#F2C14E",v3(k*.30,.52,.07),Vector3.ONE*.06,"Gold")

func t_envelope()->void:
	box("#FFFBF2",v3(0,.05,0),Vector3(1.,.07,.68),"Satin")
	put(X(v3(0,.092,-.10),Vector3(-90,0,0)),func():sheet(c("#FBE3DC","Satin"),[[v3(-.48,.22),v3(0,.22,.012),v3(.48,.22)],[v3(-.24,.02),v3(0,.02,.012),v3(.24,.02)],[v3(-.02,-.17),v3(0,-.18,.012),v3(.02,-.17)]]))
	cord(c("#F2A7B4","Satin"),[v3(-.48,.09,-.32),v3(0,.10,.08),v3(.48,.09,-.32)],.010)
	for i in 12:blob(["#F28BA6","#8FC0F5"][i%2],v3(-.46+.084*i,.088,.315),Vector3(.05,.012,.03))

## One little thing of a festival, worn with a ribbon of light.
func t_token()->void:
	emb(preload("res://play/festival_data.gd").DAYS[word()][11],V,.34)
	cord(c("#FFE9A8","Glow"),ring(.25,40).map(func(q):return q+v3(0,-.20)),.012,true)

func t_burrow()->void:
	lathe("#8FBF6F",[0,-.02,.52,-.02,.55,.05,.46,.17,.33,.20,.27,.15,.0,.13],"Fluff",0,0)
	lathe("#5E4030",[0,.135,.285,.155,0,.14],"Soft")
	for i in 20:
		var a:=TAU*i/20.
		petal(c(["#7FB35F","#A6D386"][i%2],"Soft"),X(v3(sin(a)*.42,.17,cos(a)*.42),Vector3(-35,rad_to_deg(a),0)),.08,.16,.2)
	for i in 4:
		var a:=.6+1.5*i
		emb(["toadstool","daisy","strawberry","daisy"][i],v3(sin(a)*.47,.20,cos(a)*.47),.13,Vector3(-18,rad_to_deg(a),0))

func t_lily()->void:
	pad(c("#6FBF7F","Satin"),"heart",lie(v3(0,.02),Vector3.UP,1.),Vector2(1.,.96),.05,48)
	for i in 7:
		var a:=-1.2+.4*i
		cord(c("#A9DFA6"),[v3(0,.048,-.05),v3(sin(a)*.38,.048,cos(a)*.38)],.008)
	put(X(v3(.34,.06,-.26)),func():
		for i in 16:petal(c("#FFC2D6" if i%2 else "#FFE6EE","Satin"),X(V,Vector3(40 if i<8 else 65,i*45+(22 if i<8 else 0),0)),.09,.18 if i<8 else .13,.35)
		blob("#FFD35C",v3(0,.05),Vector3.ONE*.07,"Fluff"))
	for i in 5:blob("#E8FBFF",v3(-.30+.12*i,.055,.10*sin(i*3.)),Vector3(.05,.022,.05),"Shiny")

func t_pen()->void:
	pad(c("#D9EFB0","Fluff"),"round",lie(v3(0,.012),Vector3.UP,1.),Vector2(.94,.94),.03,48)
	for i in 13: # open toward -X
		var a:=-PI*.5+.62+(TAU-1.24)*i/12.
		var p:=v3(sin(a)*.47,0,cos(a)*.47)
		rod("#FFF8EE",p,p+v3(0,.24),.026,"Satin")
		blob("#F7B8C8",p+v3(0,.255),Vector3.ONE*.062,"Shiny")
	for y in [.09,.17]:cord(c("#FFF8EE","Satin"),range(31).map(func(i):
		var a:float=-PI*.5+.62+(TAU-1.24)*i/30.
		return v3(sin(a)*.47,y,cos(a)*.47)),.018)
	here(v3(.24,.03,-.20),-30,1.,func():
		box("#C98F55",v3(0,.05),Vector3(.26,.09,.13),"Satin")
		blob("#E7C766",v3(0,.105),Vector3(.24,.08,.12),"Fluff"))
	for k in [-1.,1.]:emb("daisy",v3(-.40,.23,k*.26),.13,Vector3(0,-90,0))
	bulbs(v3(-.38,.30,-.30),v3(-.38,.30,.30),5,.10,true)

func t_snowhat()->void:
	lathe("#6A5C9E",[0,0,.40,0,.41,.035,.26,.05,.25,.06,.24,.36,.22,.38,0,.385],"Velvet",0,0)
	lathe("#F28BA6",[.0,.06,.262,.06,.256,.14,0,.14],"Satin")
	bow(c("#F28BA6","Satin"),X(v3(.0,.10,.27)),.22)
	emb("snowflake",v3(.17,.12,.24),.13,Vector3(0,32,0))
	petal(c("#8FC97A","Satin"),X(v3(-.20,.12,.20),Vector3(-20,-30,30)),.09,.20,.2)

func t_bathtub()->void:
	lathe("#C99A68",[0,.0,.40,0,.44,.03,.47,.30,.45,.32,.41,.30,.38,.06,0,.05],"Satin",0,0)
	for i in 22:
		var a:=TAU*i/22.
		cord(c("#B08252","Satin"),[v3(sin(a)*.443,.03,cos(a)*.443),v3(sin(a)*.472,.30,cos(a)*.472)],.010)
	for y in [.09,.24]:cord(c("#F2C14E","Gold"),ring(.452+.09*(y-.09),48).map(func(q):return q+v3(0,y)),.016,true)
	mug_(v3(0,.17,.47),.12)
	for k in [-1.,1.]:
		cord(c(["#5FA8F0","#FF8A5C"][0 if k<0 else 1],"Shiny"),smooth([v3(k*.50,.26,-.10),v3(k*.52,.44,-.10),v3(k*.44,.48,-.08),v3(k*.38,.43,-.06)]),.026)
		blob(["#5FA8F0","#FF8A5C"][0 if k<0 else 1],v3(k*.52,.49,-.10),Vector3.ONE*.07,"Shiny")
	for i in 6:blob("#FFFFFF",v3(-.30+.05*(i%3),.335+.02*(i%2),.28+.03*(i/3)),Vector3.ONE*(.05+.012*(i%3)),"Shiny")

func t_rocket()->void:
	rod("#C98F55",v3(.03,-.30,-.05),v3(.03,.28,-.05),.012)
	lathe("#F0566F",[0,.06,.10,.06,.115,.10,.115,.40,0,.40],"Shiny",0,0)
	for y in [.14,.22,.30]:cord(c("#FFF6E8","Satin"),ring(.118,28).map(func(q):return q+v3(0,y+.012*sin(atan2(q.x,q.z)*4.))),.014,true)
	spire("#FFD35C",v3(0,.40),.145,.20,"Shiny")
	blob("#FFFFFF",v3(0,.61),Vector3.ONE*.05,"Glow")
	mug_(v3(0,.33,.118),.055)
	for i in 3:petal(c(["#FFD35C","#FF9A4D","#FFF1B8"][i],"Glow"),X(v3(0,.07),Vector3(180,i*120,0)),.09,.16,.4)
	bow(c("#8FC0F5","Satin"),X(v3(0,.10,.125)),.13)

func t_wheel()->void:
	if word()=="foot":
		for z in [-.13,.13]:
			for k in [-1.,1.]:rod("#FFF6EE",v3(k*.30,0,z),v3(0,.86,z),.030,"Satin")
			cord(c("#F28BA6","Shiny"),[v3(-.19,.30,z),v3(.19,.30,z)],.018)
		box("#F7B8C8",v3(0,.02,.05),Vector3(.90,.04,.52),"Satin")
		for i in 9:blob(["#FFD35C","#FFFFFF","#8FC0F5"][i%3],v3(-.40+.10*i,.045,.31),Vector3.ONE*.036,"Glow")
		box("#8E7BE0",v3(0,.055,.38),Vector3(.34,.03,.16),"Satin")
		return
	for z in [-.03,.03]:
		cord(c("#F28BA6","Shiny"),rim(.455,64,z),.018,true)
		cord(c("#FFF6EE","Satin"),rim(.30,48,z),.010,true)
	for i in 12:
		var a:=TAU*i/12.
		rod(["#FFF6EE","#FFD35C"][i%2],V,v3(sin(a)*.455,cos(a)*.455),.010,"Satin")
		blob(["#FFE27A","#8FE0D8","#FFB3CC"][i%3],v3(sin(a+.13)*.455,cos(a+.13)*.455,.05),Vector3.ONE*.036,"Glow")
	emb("star",v3(0,0,.07),.22)

func t_cabin()->void:
	var hex:String=["#F28BA6","#8FC0F5","#FFD35C"][one()]
	lathe(hex,[0,0,.22,.01,.31,.08,.34,.20,.31,.21,.27,.10,0,.06],"Shiny",0,0)
	cord(c("#FFF6EE","Satin"),ring(.335,36).map(func(q):return q+v3(0,.205)),.018,true)
	for k in [-1.,1.]:rod("#FFF6EE",v3(k*.30,.20),v3(k*.24,.62),.014,"Satin")
	lathe(tone(hex,.25),[0,.80,.10,.765,.25,.68,.33,.62,.30,.615,0,.70],"Satin",8,.05)
	blob("#FFFFFF",v3(0,.82),Vector3.ONE*.06,"Glow")
	emb(["heart","star","bunny"][one()],v3(0,.11,.31),.15)

func t_beacon()->void:
	lathe("#8D84A8",[0,0,.38,0,.34,.10,.24,.15,0,.16],"Soft",9,.10)
	for i in 5:
		var y:=.14+.13*i
		lathe(["#FFF6EE","#F0566F"][i%2],[0,y,.215-.014*i,y,.203-.014*i,y+.13,0,y+.13],"Satin")
	lathe("#FFF6EE",[0,.79,.20,.79,.21,.82,0,.82],"Satin")
	lathe("#FFF1B0",[0,.82,.10,.82,.10,.95,0,.95],"Glow")
	spire("#F0566F",v3(0,.95),.17,.17,"Shiny")
	blob("#FFE27A",v3(0,1.13),Vector3.ONE*.05,"Glow")
	mug_(v3(0,.42,.19),.075)
	for i in 6:blob("#FFFFFF",v3(sin(i*1.05)*.36,.03,cos(i*1.05)*.36),Vector3(.13,.05,.10),"Fluff")

func t_jobsign()->void:
	for k in [-1.,1.]:rod("#C98F55",v3(k*.30,0),v3(k*.30,.72),.034,"Satin")
	box("#E6B681",v3(0,.80),Vector3(.86,.50,.07),"Satin")
	cord(c("#FFF6EE","Satin"),edge("square",Vector2(.80,.45),.045).map(func(q):return q+v3(0,.80)),.014,true)
	awning(v3(0,1.10,-.04),1.0,.22,"#F28BA6","#FFF6EE",6)
	pad(c("#FFF6EA","Satin"),"heart",X(v3(0,.80,.05)),Vector2(.34,.32),.04,40)
	mug_(v3(0,.80,.085),.085)
	emb("star",v3(-.29,.92,.05),.13)
	emb("teacup",v3(.29,.68,.05),.15)
	emb("key",v3(-.29,.68,.05),.13)
	emb("bell",v3(.29,.92,.05),.12)
	for i in 7:petal(c("#8FC97A","Soft"),X(v3(-.36+.12*i,0,.05),Vector3(-15,i*50,0)),.07,.17,.2)
	emb("daisy",v3(-.34,.12,.07),.15)
	emb("daisy",v3(.36,.10,.07),.12)

# --- 20 recipes by mail ----------------------------------------------------------------
func ears_(hex:String,inner:String,p:Vector3,s:float)->void:
	for k in [-1.,1.]:
		blob(hex,p+v3(k*.35*s,0),Vector3(.36,.80,.22)*s,"Satin",Vector3(0,0,-k*12))
		blob(inner,p+v3(k*.35*s,-.02*s,.07*s),Vector3(.18,.52,.14)*s,"Satin",Vector3(0,0,-k*12))

func cloud_latte()->void:
	drink("mug","#C08B5E","#E5C8A5","#CFE3F7")
	for s in [[0,.078,0,.050],[-.028,.072,.006,.036],[.028,.072,.004,.038],[.004,.074,.026,.034],[-.006,.074,-.024,.036]]:blob("#FFFFFF",v3(s[0],s[1],s[2]),Vector3(s[3],s[3]*.8,s[3]),"Fluff")
	smile(v3(.004,.082,.040),.034)
	for i in 3:blob("#9CC9F0",v3([-.024,.0,.024][i],.050-.006*(i%2),[.040,.047,.040][i]),Vector3(.007,.012,.005),"Shiny")
	flat("heart","#F28BA6",up(v3(.022,.092,-.004)),Vector2(.016,.016),.004,"Shiny")
func butterfly_pea()->void:
	drink("tall","#4C56C0","#C58CE0")
	slice("#F8CF3D",v3(-.040,.108,0),.023,X(V,Vector3(0,0,-76)))
	for k in [-1.,1.]:
		flat("drop","#7B7FE8",X(v3(.012+k*.014,.128,.020),Vector3(-20,k*24,k*62)),Vector2(.026,.036),.005,"Satin")
		flat("drop","#B9A6F5",X(v3(.012+k*.010,.114,.022),Vector3(-20,k*24,k*118)),Vector2(.018,.024),.005,"Satin")
	cord(c("#4A3A6A"),[v3(.012,.108,.024),v3(.012,.138,.016)],.003)
	straw("#FFFFFF",v3(.004,.05,-.014))
	smile(v3(0,.050,.0365),.036)
func watermelon_punch()->void:
	lathe("#3F9A5A",[0,0,.030,.002,.056,.022,.066,.050,.062,.074,.056,.072,.050,.060,0,.056],"Shiny")
	for i in 10:
		var a:=TAU*i/10.
		cord(c("#9ED68A","Shiny"),smooth([v3(sin(a)*.036,.008,cos(a)*.036),v3(sin(a+.08)*.0575,.028,cos(a+.08)*.0575),v3(sin(a)*.0655,.056,cos(a)*.0655)]),.007)
	lathe("#F2566F",[0,.0705,.055,.0705,.058,.073],"Shiny")
	for i in 5:blob("#FF8296",v3(sin(i*2.4)*.030,.075,cos(i*2.4)*.028),Vector3.ONE*.020,"Shiny")
	for i in 7:blob("#3A2A30",v3(sin(i*2.4+.8)*.040,.0745,cos(i*2.4+.8)*.038),Vector3(.005,.003,.008),"Shiny",Vector3(0,i*50.,0))
	straw("#FFD45E",v3(.018,.055,-.010))
	smile(v3(0,.054,.0665),.046)
	cord(c("#C9A2E8"),smooth([v3(-.046,.078,-.02),v3(-.034,.120,-.01),v3(-.030,.136,0)]),.002)
	lathe("#C9A2E8",[0,.138,.030,.120,.031,.121,0,.141],"Satin",8,.06)
func galaxy_soda()->void:
	drink("tall","#2E2A66","#8A5FC8")
	for i in 14:blob(["#FFE79A","#FFFFFF","#F7B8E0"][i%3],v3(sin(i*2.4)*.0365,.018+.0062*i,cos(i*2.4)*.0365),Vector3.ONE*(.004+.002*(i%3)),"Glow")
	put(X(v3(.004,.128,0),Vector3(16,0,18)),func():
		blob("#FFC98A",V,Vector3.ONE*.040,"Satin")
		cord(c("#F28BA6","Shiny"),ring(.032,40).map(func(q):return q),.006,true)
		smile(v3(0,.009,.0185),.024))
	flat("star","#FFE79A",X(v3(-.028,.116,.020),Vector3(-20,0,14)),Vector2(.022,.022),.005,"Glow")
	straw("#8FE0D8",v3(-.016,.06,-.010))
func pretzel_heart()->void:
	plate("#FFF1D8")
	var line:=[]
	for i in 41:
		var a:=-2.45+4.9*i/40.
		line.append(v3(sin(a)*.052*(1.+.15*cos(a)),.030+.004*cos(a*3.),cos(a)*.044-.004))
	cord(c("#B9713A","Satin"),smooth([v3(.026,.036,-.022),v3(-.012,.040,.012),v3(-.036,.034,.030)]),.013)
	cord(c("#B9713A","Satin"),smooth([v3(-.026,.036,-.022),v3(.012,.043,.012),v3(.036,.034,.030)]),.013)
	cord(c("#C27C42","Satin"),line,.0145)
	for i in 26:blob("#FFFFFF",line[(i*3)%41]+v3(.004*sin(i*4.),.0135,.004*cos(i*5.)),Vector3(.0045,.0035,.0045),"Shiny",Vector3(0,i*40.,0))
	smile(v3(0,.040,.056),.034)
	flat("heart","#F0566F",up(v3(0,.046,-.030)),Vector2(.024,.024),.006,"Shiny")
func bee_cake()->void:
	plate("#CFE8D5")
	for i in 4:lathe(["#F6C445","#6A4630"][i%2],[0,.012+.014*i,.052-.002*i,.012+.014*i,.054-.002*i,.019+.014*i,.052-.002*i,.026+.014*i,0,.026+.014*i],"Satin")
	blob("#F6C445",v3(0,.072,0),Vector3(.100,.036,.100),"Satin")
	smile(v3(0,.044,.054),.050)
	for k in [-1.,1.]:
		flat("drop","#FFFFFF",X(v3(k*.050,.082,-.010),Vector3(-30,k*20,k*-58)),Vector2(.044,.062),.006,"Shiny")
		cord(c("#6A4630"),smooth([v3(k*.012,.088,.014),v3(k*.018,.108,.018),v3(k*.028,.114,.020)]),.0028)
		blob("#F28BA6",v3(k*.029,.115,.020),Vector3.ONE*.010,"Shiny")
	for i in 5:blob("#FFE39A",v3(sin(i*1.26)*.068,.020,cos(i*1.26)*.068),Vector3(.014,.010,.014),"Shiny")
func snail_roll()->void:
	plate("#E3F0D0")
	var line:=[]
	for i in 60:
		var a:=i*.30
		line.append(v3(cos(a)*(.007+.00068*i),.058+sin(a)*(.007+.00068*i),-.006))
	cord(c("#C98247","Satin"),line,.0165)
	cord(c("#FFF3E2","Shiny"),line.map(func(q):return q+v3(0,0,.0125)),.0055)
	cord(c("#F3D2A2","Satin"),smooth([v3(-.060,.018,-.002),v3(-.020,.018,0),v3(.034,.019,.002),v3(.056,.030,.004),v3(.062,.052,.006)]),[.008,.018,.020,.022,.024])
	for k in [-1.,1.]:
		cord(c("#F3D2A2"),smooth([v3(.062,.058,.006+k*.008),v3(.070,.078,.006+k*.012)]),.0035)
		blob("#5A3440",v3(.071,.081,.006+k*.012),Vector3.ONE*.0085,"Shiny")
	put(X(v3(.062,.050,.019),Vector3(0,14,0)),func():smile(V,.024))
	flat("heart","#F28BA6",X(v3(0,.058,.012)),Vector2(.018,.018),.006,"Shiny")
func mushroom_puffs()->void:
	plate("#F4DDC6")
	for i in 3:
		put(X(v3([-.036,.036,.002][i],.012,[-.010,-.006,.032][i]),Vector3(0,[14,-14,0][i],0),[1.,.92,.84][i]),func():
			lathe("#FFF0D6",[0,0,.018,0,.020,.012,.015,.030,0,.032],"Satin")
			lathe(["#E9586B","#E8A23F","#E9586B"][i],[0,.026,.026,.024,.036,.030,.033,.046,.018,.060,0,.064],"Satin")
			for k in 6:blob("#FFF6E6",v3(sin(k*2.4)*.021,.054-.0022*k,cos(k*2.4)*.024),Vector3(.010,.005,.010),"Shiny")
			smile(v3(0,.015,.0195),.024))
	for i in 5:leaf(c("#7DB573"),up(v3(sin(i*1.3)*.062,.017,cos(i*1.3)*.060),i*70.),.016)
func stargazy_tart()->void:
	plate("#D7D3F5")
	lathe("#E0A55E",[0,.010,.056,.010,.068,.034,.064,.038,.058,.034,0,.032],"Satin",22,.05)
	lathe("#4A4FA0",[0,.036,.050,.036,.059,.034],"Shiny")
	for i in 11:flat("star",["#F3C983","#FFE79A"][i%2],up(v3(sin(i*2.4)*.013*sqrt(i),.040+.001*(i%3),cos(i*2.4)*.013*sqrt(i)),i*25.),Vector2.ONE*(.024-.0008*i),.007,"Satin")
	flat("star","#FFE79A",X(v3(0,.064,-.004),Vector3(-34,0,0)),Vector2(.052,.052),.014,"Satin")
	put(X(v3(0,.066,.004),Vector3(-34,0,0)),func():smile(V,.030))
func rainbow_crepe()->void:
	plate("#FFFFFF")
	for i in 8:lathe(["#F58B9C","#F9B26B","#FBE07A","#9BD9A0","#8CC8F0","#A99BE8","#E3A6E0","#F58B9C"][i],[0,.012+.0075*i,.055-.0006*i,.012+.0075*i,.057-.0006*i,.0155+.0075*i,.055-.0006*i,.0185+.0075*i,0,.0185+.0075*i],"Satin",13,.02)
	cream(v3(0,.070,-.008),.042)
	for i in 4:straw_berry(v3(sin(i*1.57+.6)*.032,.080,cos(i*1.57+.6)*.030),.020,Vector3(0,i*60.,0))
	smile(v3(0,.040,.057),.048)
func panda_buns()->void:
	lathe("#D9A968",[0,0,.066,0,.070,.004,.070,.026,.066,.026,.065,.010,0,.010],"Satin")
	for i in 20:cord(c("#C08C4C"),[v3(sin(i*TAU/20.)*.0705,.002,cos(i*TAU/20.)*.0705),v3(sin(i*TAU/20.+.12)*.0705,.026,cos(i*TAU/20.+.12)*.0705)],.003)
	for i in 3:put(X(v3([-.028,.030,0][i],.012,[-.018,-.014,.030][i]),Vector3(0,[10,-12,0][i],0)),func():
		blob("#FFFDF8",v3(0,.022),Vector3(.050,.044,.048),"Satin")
		for k in [-1.,1.]:
			blob("#4A3F4A",v3(k*.019,.041,-.002),Vector3(.016,.016,.010),"Satin")
			blob("#4A3F4A",v3(k*.010,.025,.0215),Vector3(.013,.016,.006),"Satin",Vector3(0,0,k*20))
			blob("#FFFFFF",v3(k*.0095,.0265,.0248),Vector3.ONE*.0045,"Shiny")
			blob("#F79AA8",v3(k*.017,.016,.0195),Vector3(.007,.005,.004))
		blob("#4A3F4A",v3(0,.0185,.0245),Vector3(.005,.004,.004),"Shiny"))
func lantern_soup()->void:
	bowl("#E9586B","#F9B24A")
	for i in 4:put(X(v3(sin(i*1.57+.4)*.034,.058,cos(i*1.57+.4)*.034),Vector3(0,i*80.,0)),func():
		lathe(["#FFD96B","#FF9A8A"][i%2],[0,0,.010,.001,.017,.010,.016,.020,.009,.027,0,.028],"Glow",8,.06)
		lathe("#B5563F",[0,.026,.008,.026,.008,.030,0,.030],"Satin"))
	for i in 5:leaf(c("#7DB573"),up(v3(sin(i*1.26)*.054,.054,cos(i*1.26)*.054),i*72.),.014)
	put(X(v3(sin(.4)*.034,.066,cos(.4)*.034+.014)),func():smile(V,.020))
	for y in [.014,.046]:cord(c(GOLD,"Gold"),ring(.045 if y<.02 else .070,48).map(func(q):return q+v3(0,y)),.0018,true)
func seashell_pasta()->void:
	plate("#CDEBF5",.088)
	lathe("#F9D9A0",[0,.012,.050,.014,.040,.026,.018,.036,0,.038],"Satin")
	for i in 15:charm(["shell","shell","starfish"][i%3],v3(sin(i*2.4)*.0135*sqrt(i),.026+.018*(1.-i/15.),cos(i*2.4)*.0135*sqrt(i)),.032,Vector3(-48,i*57.,10*sin(i*2.)))
	for i in 5:blob("#F0566F",v3(sin(i*2.1)*.050,.024,cos(i*2.1)*.050),Vector3.ONE*.015,"Shiny")
	for i in 6:leaf(c("#7DB573"),up(v3(sin(i*1.9+1.)*.036,.042,cos(i*1.9+1.)*.032),i*61.),.013)
	charm("starfish",v3(.050,.034,.040),.034,Vector3(-40,10,0))
func cloud_stew()->void:
	bowl("#8FBFE8","#F6E3BE")
	for i in 4:
		var p:=v3(sin(i*1.57)*.034,.060,cos(i*1.57)*.030)
		for k in 4:blob("#FFFFFF",p+v3(.011*(k-1.5),.004+.006*(k%2),0),Vector3(.018,.018,.020),"Fluff")
	smile(v3(0,.067,.042),.022)
	for i in 5:blob(["#F5894D","#8FCB7A"][i%2],v3(sin(i*2.4+.5)*.045,.054,cos(i*2.4+.5)*.045),Vector3(.012,.006,.012),"Shiny")
func taco_garden()->void:
	plate("#FFE6C2")
	for k in [-1.,1.]:put(X(v3(0,.012,k*.011),Vector3(k*14,0,0)),func():pad(c("#F2C05A","Satin"),"round",X(v3(0,.028)),Vector2(.112,.080),.006,40,true))
	for i in 9:
		var a:=-1.15+2.3*i/8.
		var p:=v3(sin(a)*.044,.032+cos(a)*.034,.0)
		match i%3:
			0:leaf(c("#86C46A"),X(p,Vector3(-20,0,-rad_to_deg(a))),.026)
			1:blob("#F0566F",p,Vector3.ONE*.018,"Shiny")
			2:charm("daisy",p+v3(0,.006,.004),.024)
	smile(v3(0,.034,.0245),.050)
func hedgehog_rice()->void:
	plate("#DDEBC8")
	blob("#8A5A3C",v3(0,.040,-.006),Vector3(.094,.066,.078),"Soft")
	rice(v3(0,.030,.030),Vector3(.056,.044,.036))
	for i in 44:
		var a:=i*2.4
		var y:=.96-i*.024
		var n:=v3(cos(a)*sqrt(maxf(0.,1.-y*y)),y,sin(a)*sqrt(maxf(0.,1.-y*y)))
		if n.z>.62 and n.y<.5:continue
		blob("#F2D3A4",v3(0,.040,-.006)+n*Vector3(.047,.033,.039),Vector3(.007,.020,.007),"Satin",Vector3(rad_to_deg(asin(clampf(n.z,-1.,1.))),0,-rad_to_deg(asin(clampf(n.x,-1.,1.)))))
	smile(v3(0,.034,.049),.034)
	blob("#4A342F",v3(0,.031,.052),Vector3(.008,.007,.006),"Shiny")
	for k in [-1.,1.]:blob("#F3DDBE",v3(k*.020,.014,.040),Vector3(.014,.010,.014),"Satin")
	blue(v3(.056,.024,.030),.018)
func unicorn_sundae()->void:
	lathe("#FFFFFF",[0,0,.030,0,.032,.004,.007,.010,.007,.030,.026,.040,.042,.070,.040,.070,0,.052],"Glass")
	lathe("#F9B9D6",[0,.044,.026,.046,.038,.068,0,.070],"Shiny")
	scoop("#F7F1FF",v3(0,.092,0),.062)
	lathe("#FFD45E",[0,.120,.008,.118,.005,.134,0,.152],"Gold",0,0)
	cord(c("#FFF6E8","Gold"),range(16).map(func(i):return v3(cos(i*1.0)*(.0075-.0004*i),.120+.0019*i,sin(i*1.0)*(.0075-.0004*i))),.0022)
	for i in 7:blob(["#F58B9C","#FBE07A","#9BD9A0","#8CC8F0","#C9A2E8","#F7B8E0","#8FE0D8"][i],v3(-.024+.004*(i%2),.116-.009*i,-.022),Vector3(.018,.014,.018),"Shiny")
	for k in [-1.,1.]:flat("drop","#FFFFFF",X(v3(k*.022,.124,.002),Vector3(0,0,-k*18)),Vector2(.014,.024),.005,"Satin")
	smile(v3(0,.090,.031),.036)
func peach_bun()->void:
	plate("#DDEFD5")
	for k in [-1.,1.]:blob("#FBC2B0",v3(k*.016,.044,0),Vector3(.062,.068,.066),"Satin")
	blob("#F58E8E",v3(0,.076,.002),Vector3(.026,.022,.024),"Satin")
	for i in 3:leaf(c("#86C46A","Satin"),X(v3([-.040,.040,.0][i],.018,[.018,.018,-.040][i]),Vector3(-50,[-40,40,180][i],0)),.044)
	smile(v3(0,.040,.034),.046)
	put(X(v3(.052,.012,.038),Vector3(0,-20,0),.42),func():
		blob("#FBC2B0",v3(0,.040),Vector3(.076,.070,.070),"Satin")
		smile(v3(0,.038,.036),.050))
func jewel_jelly()->void:
	plate("#F2F0FF")
	for i in 7:
		var a:=TAU*i/6.
		var p:=v3(0,.012,0) if i==6 else v3(sin(a)*.036,.012,cos(a)*.036)
		var h:float=.052 if i==6 else [.030,.036,.028,.034,.030,.038][i]
		var hex:String=["#F0668A","#F9A24A","#F6D64A","#62C98A","#5FA8F0","#A07BE8","#F7A8E0"][i]
		put(X(p,Vector3(0,i*20.,0)),func():turn(c(hex,"Shiny"),[Vector2(0,0),Vector2(.014,0),Vector2(.018,h*.62),Vector2(.010,h),Vector2(0,h)],6))
		blob("#FFFFFF",p+v3(-.006,h*.75,.012),Vector3(.004,.008,.002),"Glow")
	smile(v3(0,.036,.0215),.026)
func moon_cake()->void:
	plate("#CFC9F2")
	lathe("#D99A4E",[0,.012,.050,.012,.054,.018,.054,.040,.050,.045,0,.045],"Satin",16,.05)
	cord(c("#C17F36","Satin"),ring(.043,60).map(func(q):return q+v3(0,.046)),.003,true)
	moon(c("#FFF0C2","Shiny"),up(v3(0,.047,0)),.044)
	for i in 8:flat("star","#FFE79A",up(v3(sin(i*.785)*.036,.0465,cos(i*.785)*.036),i*20.),Vector2(.009,.009),.003,"Shiny")
	put(X(v3(.056,.036,.034),Vector3(-12,28,0),.72),func():
		lathe("#D99A4E",[0,-.026,.026,-.026,.030,0,.026,.026,0,.026],"Satin",10,.05)
		blob("#F3C44A",v3(0,0,.022),Vector3(.040,.040,.012),"Glow"))
	smile(v3(0,.029,.054),.040)

# --- 20 festival centrepieces, about two metres tall --------------------------------------
func stage_(r:=.62)->void:
	lathe("#FFF6EE",[0,0,r,0,r*1.02,.05,r*.96,.10,0,.10],"Satin",0,0)
	cord(c(A,"Satin"),ring(r*.99,64).map(func(q):return q+v3(0,.085)),.026,true)
	for i in 16:
		var a:=TAU*i/16.
		blob([B,C_][i%2],v3(sin(a)*r*.99,.05,cos(a)*r*.99),Vector3.ONE*.050,"Glow")
func flags_(h:float,wide:float)->void:
	for k in [-1.,1.]:
		rod("#FFF6EE",v3(k*wide,0,-.25),v3(k*wide,h,-.25),.026,"Satin")
		blob(B,v3(k*wide,h+.04,-.25),Vector3.ONE*.09,"Glow")
	bulbs(v3(-wide,h,-.25),v3(wide,h,-.25),9,.26,true)

func c_newyear()->void:
	stage_()
	for k in [-1.,1.]:
		cord(c("#C46A52","Satin"),smooth([v3(k*.52,.10),v3(k*.50,1.0),v3(k*.46,1.72)]),.052)
	cord(c("#C46A52","Satin"),smooth([v3(-.72,1.84),v3(-.3,1.76),v3(.3,1.76),v3(.72,1.84)]),.065)
	emb("crescent",v3(0,1.96),.34)
	move(v3(0,1.70))
	spun("#EDC062",v3(0,.86),[0,.80,.07,.79,.20,.70,.26,.48,.30,.20,.40,.05,.40,0,.35,0,.22,.36,0,.50],"Gold")
	for y in [.94,1.14]:cord(c("#FFF3CF","Gold"),ring(.385 if y<1. else .305,48).map(func(q):return q+v3(0,y)),.018,true)
	mug_(v3(0,1.22,.29),.19,Vector3(-8,0,0))
	blob("#C9913A",v3(0,.84),Vector3.ONE*.15,"Gold")
	bow(c("#F0566F","Satin"),X(v3(0,1.62,.10)),.30)
	rest()
	for k in [-1.,1.]:emb("star",v3(k*.52,.34,.10),.24,Vector3(0,0,k*12))
func c_mitten()->void:
	stage_()
	trunk("#A9744A",.62,.10)
	move(v3(0,.60))
	for i in 4:lathe(["#7FB59A","#8FC4A8","#A2D3B6","#B9E2C8"][i],[0,.52+.32*i,.56-.12*i,.50+.32*i,.50-.12*i,.56+.32*i,.16-.03*i,.92+.32*i,0,.94+.32*i],"Fluff",9,.07)
	for i in 14:
		var a:=i*2.4
		var y:=.62+.082*i
		var r:=.52-.031*i
		put(X(v3(sin(a)*r,y,cos(a)*r),Vector3(0,rad_to_deg(a),[-12,10][i%2])),func():
			var m:String=[A,B,"#FFD35C","#9C7BD0"][i%4]
			blob(m,v3(0,-.07,.03),Vector3(.13,.17,.07),"Fluff")
			blob(m,v3(.075,-.05,.03),Vector3(.06,.09,.06),"Fluff")
			cord(c("#FFFFFF","Fluff"),ring(.055,16).map(func(q):return v3(q.x,.02,q.z*.6+.03)),.026,true)
			flat("heart","#FFFFFF",X(v3(0,-.08,.068)),Vector2(.05,.05),.012,"Satin"))
	emb("star",v3(0,1.98),.36)
	mug_(v3(0,1.00,.47),.20,Vector3(-20,0,0))
	rest()
	for i in 6:blob("#FFFFFF",v3(sin(i*1.05)*.48,.12,cos(i*1.05)*.48),Vector3(.30,.12,.22),"Fluff")
func c_hearts()->void:
	stage_()
	box("#F0566F",v3(0,.62),Vector3(.86,1.0,.62),"Shiny")
	cord(c("#FFF3E8","Satin"),edge("square",Vector2(.72,.84),.32).map(func(q):return q+v3(0,.62)),.018,true)
	box("#8E2F4A",v3(0,.92,.315),Vector3(.44,.06,.02),"Satin")
	mug_(v3(0,.66,.325),.30)
	for i in 7:put(X(v3(-.33+.11*i,.92+.05*sin(i*2.),.36+.02*(i%2)),Vector3(-20,0,-24+8*i)),func():
		pad(c(["#FFFFFF","#FFE3EA"][i%2],"Satin"),"square",X(V),Vector2(.16,.11),.012)
		flat("heart","#F0566F",X(v3(0,0,.010)),Vector2(.05,.05),.012,"Shiny"))
	move(v3(0,1.12))
	pad(c("#F7849C","Shiny"),"heart",X(v3(0,1.50)),Vector2(.98,.88),.26,56,true)
	pad(c("#FFD9E1","Shiny"),"heart",X(v3(-.16,1.64,.15),Vector3(0,0,14)),Vector2(.20,.16),.05,30)
	for k in [-1.,1.]:
		for i in 4:petal(c("#FFFFFF","Fluff"),X(v3(k*.46,1.46+.05*i,-.05),Vector3(0,0,-k*(58+16*i))),.15,.42-.05*i,.2)
	rest()
	for k in [-1.,1.]:emb("letter",v3(k*.50,.22,.26),.26,Vector3(0,k*20,k*8))
func c_books()->void:
	stage_()
	for i in 3:here(v3(0,.16+.13*i),[14,-10,6][i],1.,func():
		box([A,"#F0718F","#5FB0A8"][i],V,Vector3(1.0-.08*i,.12,.78-.05*i),"Velvet")
		box("#FFF4DC",v3(.02,0,.03),Vector3(.98-.08*i,.08,.78-.05*i)))
	move(v3(0,.52))
	for k in [-1.,1.]:put(X(v3(0,.56),Vector3(0,0,k*13)),func():
		box(A,v3(k*.36,.0),Vector3(.74,.05,.90),"Velvet")
		for i in 3:box("#FFF9EA",v3(k*(.34-.01*i),.04+.022*i),Vector3(.68-.03*i,.022,.82))
		for i in 5:cord(c("#C9B7A0"),[v3(k*.10,.098,-.28+.13*i),v3(k*(.58-.06*(i%3)),.098,-.28+.13*i)],.010))
	mug_(v3(0,.18,.41),.22)
	emb("dragon",v3(-.34,1.02,.02),.46,Vector3(0,14,0))
	emb("whale",v3(.36,1.10,-.05),.42,Vector3(0,-14,0))
	emb("rocket",v3(.04,1.42,-.10),.40,Vector3(0,0,-12))
	for i in 11:blob(["#FFE79A","#FFFFFF"][i%2],v3(sin(i*2.4)*(.12+.036*i),.76+.095*i,cos(i*2.4)*.20),Vector3.ONE*(.05-.002*i),"Glow")
	rest()
func c_blossom()->void:
	stage_()
	cord(c("#8A5A4A","Satin"),smooth([v3(0,.08),v3(.05,.45),v3(-.06,.85),v3(.02,1.15)]),[.17,.12,.10,.08])
	for k in [-1.,1.]:cord(c("#8A5A4A","Satin"),smooth([v3(-.02,.80),v3(k*.24,1.05),v3(k*.46,1.22)]),[.07,.05,.03])
	mug_(v3(.03,.52,.175),.20)
	move(v3(0,.9))
	for s in [[0,1.52,.72],[-.44,1.32,.54],[.46,1.34,.56],[-.20,1.72,.46],[.24,1.74,.44],[.04,1.28,.50]]:crown_of(v3(s[0],s[1],.02*s[2]),s[2],A,7)
	for i in 30:
		var a:=i*2.4
		var y:=1.05+.030*i
		emb("blossom",v3(sin(a)*(.62-.010*i),y,absf(cos(a))*(.40-.004*i)+.06),.13+.02*(i%3),Vector3(-10,rad_to_deg(sin(a))*.5,i*30.))
	rest()
	for i in 12:petal(c(["#FFC2D6","#FFFFFF"][i%2],"Satin"),lie(v3(sin(i*2.4)*.50,.115,cos(i*2.4)*.50),Vector3.UP,1.,i*50.),.08,.10,.2)
	emb("dango",v3(-.42,.30,.30),.30)
func c_egg()->void:
	stage_()
	for i in 22:
		var a:=TAU*i/22.
		petal(c(["#8FC97A","#B7DF94"][i%2],"Soft"),X(v3(sin(a)*.46,.08,cos(a)*.46),Vector3(22,rad_to_deg(a),0)),.12,.36,.2)
	lathe("#FFF9EE",[0,.10,.26,.12,.44,.36,.48,.62,.47,.78,.44,.74,0,.70],"Satin")
	for i in 13:
		var a:=TAU*i/13.
		spire("#FFF9EE",v3(sin(a)*.445,.76,cos(a)*.445),.10,.13,"Satin")
	for i in 9:emb(["heart","star","daisy"][i%3],v3(sin(TAU*i/9.)*.475,.52,cos(TAU*i/9.)*.475),.17,Vector3(0,360.*i/9.,0))
	blob("#FFE27A",v3(0,.98,0),Vector3(.62,.60,.58),"Fluff")
	mug_(v3(0,.98,.285),.24)
	flat("drop","#FF9A3D",X(v3(0,.90,.32),Vector3(-60,0,180)),Vector2(.10,.10),.05,"Shiny")
	for k in [-1.,1.]:petal(c("#FFD35C","Fluff"),X(v3(k*.28,.98,.02),Vector3(0,0,-k*70)),.18,.30,.3)
	move(v3(0,1.18))
	lathe("#FFF9EE",[0,1.72,.16,1.68,.31,1.50,.40,1.24,.36,1.26,0,1.30],"Satin")
	for i in 13:spire("#FFF9EE",v3(sin(TAU*i/13.)*.365,1.27,cos(TAU*i/13.)*.365),.09,-.12,"Satin")
	for i in 7:emb(["star","heart"][i%2],v3(sin(TAU*i/7.)*.33,1.46,cos(TAU*i/7.)*.33),.14,Vector3(-26,360.*i/7.,0))
	bow(c(B,"Satin"),X(v3(0,1.74,.02)),.34)
	rest()
func c_rain()->void:
	stage_()
	pond(v3(0,.10),Vector2(1.0,1.0))
	rod("#C98F55",v3(0,.10),v3(0,1.55),.036,"Satin")
	cord(c("#C98F55","Satin"),smooth([v3(0,.30),v3(0,.18),v3(.10,.13),v3(.18,.22)]),.042)
	move(v3(0,1.2))
	for i in 8:
		var a0:=TAU*i/8.
		sheet(c([A,B][i%2],"Shiny"),range(6).map(func(k):return range(7).map(func(j):
			var a:float=a0+TAU/8.*j/6.
			var r:float=.82*sin(k/5.*PI*.48)
			return v3(sin(a)*r*(1.-.05*sin(PI*j/6.)*k/5.),1.12+.62*cos(k/5.*PI*.5)+.03*sin(PI*j/6.)*k/5.,cos(a)*r*(1.-.05*sin(PI*j/6.)*k/5.)))),false)
		blob("#FFFFFF",v3(sin(a0)*.82,1.13,cos(a0)*.82),Vector3.ONE*.06,"Shiny")
		blob("#A9E3F7",v3(sin(a0)*.80,.98-.10*(i%2),cos(a0)*.80),Vector3(.045,.075,.045),"Shiny")
	blob("#FFD35C",v3(0,1.79),Vector3.ONE*.10,"Shiny")
	for i in 4:emb(["frog","drop","snail","duck"][i],v3(sin(i*1.57+.4)*.65,1.52,cos(i*1.57+.4)*.65),.22,Vector3(-38,rad_to_deg(i*1.57+.4),0))
	rest()
	put(X(v3(-.30,.12,.28),Vector3(0,20,0)),func():
		for k in [-1.,1.]:
			lathe_boot(v3(k*.10,0),B)
	)
	emb("frog",v3(.32,.30,.32),.34,Vector3(0,-14,0))
func lathe_boot(p:Vector3,hex:String)->void:
	put(X(p),func():
		lathe(hex,[0,.02,.075,.02,.08,.26,.07,.26,.065,.10,0,.10],"Shiny")
		blob(hex,v3(0,.05,.07),Vector3(.15,.11,.20),"Shiny")
		cord(c("#FFFFFF","Shiny"),ring(.078,24).map(func(q):return q+v3(0,.25)),.020,true))
func c_tea()->void:
	stage_()
	for i in 5:here(v3(sin(i*1.26+.3)*.46,.10,cos(i*1.26+.3)*.46),i*60,.62,func():t_teacup())
	move(v3(0,.62))
	lathe(A,[0,.34,.24,.34,.44,.52,.52,.84,.44,1.18,.24,1.34,0,1.36],"Shiny")
	lathe("#FFF6E8",[0,1.33,.24,1.33,.22,1.40,.08,1.48,0,1.49],"Shiny")
	blob(C_,v3(0,1.55),Vector3.ONE*.14,"Gold")
	cord(c(A,"Shiny"),smooth([v3(.44,.70),v3(.68,.78),v3(.74,1.02),v3(.90,1.12)]),[.13,.10,.08,.07])
	cord(c("#FFF6E8","Shiny"),smooth([v3(-.42,1.10),v3(-.74,1.14),v3(-.80,.82),v3(-.62,.62),v3(-.46,.64)]),.06)
	mug_(v3(0,.86,.52),.32)
	for i in 8:emb(["rose","daisy","heart"][i%3],v3(sin(TAU*i/8.+.4)*.42,1.16,cos(TAU*i/8.+.4)*.42),.17,Vector3(-34,rad_to_deg(TAU*i/8.+.4),0))
	cord(c(C_,"Gold"),ring(.27,48).map(func(q):return q+v3(0,1.335)),.022,true)
	rest()
	lathe("#C98F55",[0,.10,.30,.10,.34,.20,.26,.34,.22,.34,.24,.20,0,.18],"Satin")
	puff_smoke(v3(.92,1.22,0))
func c_bubbles()->void:
	stage_()
	here(v3(0,.10),0,1.35,func():t_bathtub())
	for i in 24:blob("#FFFFFF",v3(sin(i*2.4)*.09*sqrt(i),.56+.05*sin(i*3.),cos(i*2.4)*.09*sqrt(i)),Vector3.ONE*(.16+.04*(i%3)),"Fluff")
	emb("duck",v3(.26,.74,.20),.30,Vector3(0,-14,0))
	move(v3(0,.7))
	put(X(v3(0,1.26)),func():
		ball(c("#D8F1FF","Glass"),V,Vector3.ONE*.92,20)
		cloth["Glass #D8F1FF"].albedo_color.a=.30
		blob("#FFFFFF",v3(-.24,.24,.30),Vector3(.12,.20,.03),"Glow",Vector3(-32,-38,28))
		for i in 3:cord(c(["#F9C4E4","#BFE9FF","#FFF2B0"][i],"Glow"),range(12).map(func(j):
			var a:float=.5+.13*j
			return v3(sin(a)*(.40-.03*i),-cos(a)*(.40-.03*i),.17+.03*i)),.014)
		emb("whale",v3(0,-.02),.44))
	for i in 9:put(X(v3(sin(i*2.4)*.62,.86+.12*i,cos(i*2.4)*.40)),func():ball(c("#D8F1FF","Glass"),V,Vector3.ONE*(.10+.03*(i%4)),12))
	rest()
func c_star()->void:
	stage_()
	cord(c("#8FBF6F","Satin"),smooth([v3(0,.08),v3(-.04,.70),v3(.06,1.35),v3(.24,1.92)]),[.05,.045,.036,.02])
	cord(c("#7FB35F","Satin"),smooth([v3(-.12,.08),v3(-.20,.70),v3(-.26,1.30),v3(-.44,1.74)]),[.045,.040,.032,.018])
	for i in 26:
		var side:=i%2
		var y:=.55+.050*i
		var x:=(.02+.20*pow(y/1.9,3.)) if side==0 else (-.18-.22*pow(y/1.8,3.))
		petal(c(["#7FB35F","#A6D386"][i%3%2],"Satin"),X(v3(x,y,0),Vector3(10*sin(i*3.),i*70.,[-115,115][i%2]+20*sin(i*2.))),.07,.26,.3)
	for i in 13:
		var p:=v3(-.46+.075*i,1.05+.30*sin(i*1.7),.12+.08*sin(i*2.9))
		cord(c("#FFFFFF"),[p+v3(0,.16),p],.006)
		pad(c([A,B,C_,"#8FE0D8","#FF9A8A"][i%5],"Satin"),"square",X(p+v3(0,-.10,0),Vector3(0,20*sin(i*2.),6*sin(i*3.))),Vector2(.085,.22),.014)
		flat(["star","heart"][i%2],"#FFF6D8",X(p+v3(0,-.08,.012)),Vector2(.05,.05),.012,"Glow")
	move(v3(0,1.6))
	pad(c("#FFE58A","Glow"),"star",X(v3(0,1.78,.10)),Vector2(.62,.62),.20,60,true)
	mug_(v3(0,1.77,.21),.20)
	for i in 5:blob("#FFF6D8",v3(-.10-.12*i,1.66-.09*i,.05),Vector3.ONE*(.09-.013*i),"Glow")
	rest()
	bow(c(C_,"Satin"),X(v3(-.06,.42,.07)),.26)
func c_icecream()->void:
	stage_()
	lathe("#FFF6EE",[0,.10,.26,.10,.28,.16,.16,.22,.16,.34,.20,.36,0,.36],"Shiny")
	move(v3(0,.34))
	lathe("#E2A85C",[0,.24,.05,.26,.36,1.02,.40,1.06,.36,1.08,0,1.04],"Satin")
	for i in 10:
		var a:=TAU*i/10.
		for k in [-1.,1.]:cord(c("#C98A3F","Satin"),range(9).map(func(j):
			var t:float=j/8.
			return v3(sin(a+k*t*1.2)*(.06+.30*t),.28+.73*t,cos(a+k*t*1.2)*(.06+.30*t))),.014)
	for s in [[-.18,1.18,.05,.50,0],[.18,1.18,.03,.50,1],[0,1.50,0,.50,2]]:
		var hex:String=[A,B,"#FFF3D8"][s[4]]
		blob(hex,v3(s[0],s[1],s[2]),Vector3.ONE*s[3],"Satin")
		for i in 12:blob(hex,v3(s[0]+sin(i*.52)*.22,s[1]-.13+.03*sin(i*2.3),s[2]+cos(i*.52)*.22),Vector3.ONE*.13,"Satin")
	mug_(v3(0,1.50,.25),.24)
	for i in 22:blob(["#F0566F","#8FC0F5","#FFD35C","#9C7BD0"][i%4],v3(sin(i*2.4)*.05*sqrt(i),1.735-.007*i,cos(i*2.4)*.05*sqrt(i)),Vector3(.06,.022,.022),"Shiny",Vector3(0,i*67.,0))
	blob("#E5384F",v3(.02,1.82),Vector3.ONE*.15,"Shiny")
	cord(c("#7DB573"),smooth([v3(.02,1.88),v3(.06,1.98),v3(.15,2.02)]),.016)
	for k in 2:put(X(v3(-.26+.08*k,1.62,-.10),Vector3(0,30,20)),func():cord(c("#D99A4E","Satin"),[V,v3(0,.36)],.050))
	rest()
	for i in 4:emb("shell",v3(sin(i*1.57+.7)*.48,.18,cos(i*1.57+.7)*.48),.20,Vector3(-30,rad_to_deg(i*1.57+.7),0))
func c_splash()->void:
	stage_()
	pond(v3(0,.10),Vector2(1.16,1.16))
	move(v3(0,.10))
	blob("#7FB2E5",v3(0,.52),Vector3(1.0,.80,.86),"Satin")
	blob("#F3FAFF",v3(0,.40,.10),Vector3(.86,.58,.76),"Satin")
	for i in 5:cord(c("#CFE4F5","Satin"),smooth([v3(-.24+.12*i,.24,.40),v3(-.24+.12*i,.38,.475)]),.012)
	mug_(v3(0,.60,.44),.34)
	for k in [-1.,1.]:
		petal(c("#6FA3DA","Satin"),X(v3(k*.46,.44,.10),Vector3(20,0,-k*112)),.26,.44,.3)
		petal(c("#7FB2E5","Satin"),X(v3(k*.04,.86,-.42),Vector3(-24,0,-k*48)),.26,.42,.3)
	for i in 7:
		var a:=TAU*i/7.
		cord(c("#BFEBFA","Shiny"),smooth([v3(0,.90),v3(sin(a)*.10,1.34,cos(a)*.10),v3(sin(a)*.34,1.52,cos(a)*.34),v3(sin(a)*.50,1.28,cos(a)*.50)]),[.05,.045,.035,.02])
		blob("#DDF6FF",v3(sin(a)*.52,1.20,cos(a)*.52),Vector3(.06,.09,.06),"Shiny")
	lathe("#FF8FA8",[0,1.02,.20,1.00,.21,1.03,.12,1.05,.11,1.24,0,1.25],"Satin")
	bow(c("#FFD35C","Satin"),X(v3(0,1.09,.12)),.18)
	rest()
	for k in [-1.,1.]:emb(["goldfish","starfish"][0 if k<0 else 1],v3(k*.50,.24,.32),.26,Vector3(0,k*18,0))
func c_train()->void:
	for k in [-1.,1.]:cord(c("#8A7F99","Satin"),[v3(k*.24,.05,-1.0),v3(k*.24,.05,1.0)],.026)
	for i in 9:box("#B98254",v3(0,.025,-.92+.23*i),Vector3(.66,.04,.09),"Satin")
	move(v3(0,.0))
	for z in [-.62,-.30,.18,.52]:
		for k in [-1.,1.]:put(X(v3(k*.27,.16,z),Vector3(0,k*90,0)),func():
			cord(c("#FFD35C","Shiny"),rim(.09,28),.038,true)
			blob("#FFFFFF",v3(0,0,.03),Vector3.ONE*.07,"Shiny"))
	box("#7F8FD8",v3(0,.24,.35),Vector3(.50,.08,.72),"Satin")
	put(X(v3(0,.50,.42),Vector3(90,0,0)),func():
		cord(c(A,"Shiny"),[v3(0,-.26),v3(0,.28)],.25,false,28)
		cord(c("#EDC062","Gold"),ring(.255,36).map(func(q):return q+v3(0,.20)),.018,true))
	mug_(v3(0,.52,.70),.28)
	box(B,v3(0,.66,.02),Vector3(.52,.76,.36),"Satin")
	lathe("#FFF6EE",[0,1.04,.40,1.02,.40,1.08,.20,1.16,0,1.17],"Satin")
	pane(v3(0,.80,.205),Vector2(.24,.22))
	put(X(v3(0,.72,.50)),func():lathe("#FFD35C",[0,0,.06,0,.065,.14,.12,.26,.10,.26,0,.20],"Shiny"))
	puff_smoke(v3(0,1.06,.50))
	box("#7F8FD8",v3(0,.24,-.48),Vector3(.50,.08,.56),"Satin")
	box("#8FD6A8",v3(0,.42,-.48),Vector3(.54,.30,.56),"Satin")
	for i in 7:blob(["#F0566F","#FFD35C","#C9A2E8"][i%3],v3(-.15+.10*(i%4),.62+.05*(i/4),-.62+.16*(i%3)),Vector3.ONE*.18,"Shiny")
	emb("bear",v3(.02,.86,-.46),.36)
	rest()
func c_harvest()->void:
	stage_(.70)
	move(v3(0,.10))
	for i in 12:
		var a:=TAU*i/12.
		blob([A,tone(A,.10)][i%2],v3(sin(a)*.34,.62,cos(a)*.34),Vector3(.44,.96,.44),"Satin")
	cord(c(B,"Satin"),smooth([v3(0,1.02),v3(.04,1.20),v3(.16,1.30),v3(.24,1.26)]),[.10,.075,.06,.05])
	for k in [-1.,1.]:petal(c("#8FC97A","Satin"),X(v3(k*.10,1.06,.06),Vector3(24,0,-k*62)),.28,.36,.25)
	cord(c("#8FC97A","Satin"),range(26).map(func(i):return v3(-.16-.012*i,1.10+.05*sin(i*.9),.14+.05*cos(i*.9))),.016)
	mug_(v3(0,.62,.56),.42)
	pad(c("#FFE27A","Gold"),"flower",X(v3(-.40,.86,.42),Vector3(-6,-38,-10)),Vector2(.26,.26),.05,40)
	put(X(v3(-.40,.86,.455),Vector3(-6,-38,-10)),func():
		blob("#FFFFFF",V,Vector3(.13,.13,.03),"Satin")
		flat("star","#F0566F",X(v3(0,0,.016)),Vector2(.10,.10),.02,"Shiny"))
	rest()
	for i in 6:
		var a:=.5+i*1.05
		here(v3(sin(a)*.60,.10,cos(a)*.60),i*50,1.,func():
			if i%2:blob("#E7C766",v3(0,.09),Vector3(.26,.18,.18),"Fluff")
			else:
				for q in 6:blob(["#F6B24E","#F4E0B0"][i/2%2],v3(sin(q*1.05)*.05,.07,cos(q*1.05)*.05),Vector3(.09,.13,.09),"Satin")
				rod("#8A6A3A",v3(0,.12),v3(.02,.19),.018))
func c_mushroom()->void:
	lathe("#FFF3E0",[0,0,.22,0,.26,.05,.18,.16,.17,.30,0,.32],"Satin")
	mug_(v3(0,.18,.185),.14)
	move(v3(0,.26))
	lathe(A,[0,.26,.50,.24,.70,.32,.68,.44,.44,.56,0,.60],"Satin")
	for i in 9:
		var a:=i*2.4
		var r:=.20*sqrt(i)
		pad(c(B,"Glow"),"round",lie(v3(sin(a)*r,.605-.24*pow(r/.70,2.2),cos(a)*r),v3(sin(a)*r*.6,1.,cos(a)*r*.6).normalized(),1.),Vector2(.17,.17),.03,28)
	rest()
	for i in 4:
		var a:=.78+i*1.57
		put(X(v3(sin(a)*.80,0,cos(a)*.62),Vector3(0,rad_to_deg(a),0)),func():
			var h:float=[1.05,1.30,.80,.95][i]
			cord(c("#FFF3E0","Satin"),smooth([V,v3(.03,h*.5),v3(0,h)]),[.08,.06,.05])
			lathe([A,"#8E7BE0","#F2A24E","#5FB0A8"][i],[0,h-.04,.20,h-.06,.27,h+.02,.22,h+.14,.10,h+.23,0,h+.25],"Satin")
			for k in 6:blob("#FFF6E6",v3(sin(k*1.05)*.19,h+.10,cos(k*1.05)*.19),Vector3(.06,.03,.06),"Glow")
			put(X(v3(.02,h*.62,.055)),func():smile(V,.075)))
	bulbs(v3(-.56,1.04,.44),v3(.56,1.28,.44),8,.22)
	emb("note",v3(-.28,1.36,.10),.22)
	emb("note",v3(.24,1.60,.10),.26)
func c_boo()->void:
	stage_()
	here(v3(-.46,.10,.28),20,1.,func():emb("pumpkin",v3(0,.16),.36))
	here(v3(.48,.10,.24),-20,1.,func():emb("cat",v3(0,.17),.38))
	lathe("#6A5C9E",[0,.10,.36,.10,.40,.18,.38,.40,.42,.46,.34,.46,0,.40],"Shiny")
	for i in 9:blob("#A6E3A0",v3(sin(i*.70)*.28,.46+.02*sin(i*2.),cos(i*.70)*.28),Vector3.ONE*(.14+.03*(i%3)),"Glow")
	move(v3(0,.46))
	lathe(C_,[0,1.56,.18,1.52,.33,1.34,.40,1.04,.44,.74,.40,.70,.30,.80,0,.86],"Satin",9,.08)
	mug_(v3(0,1.18,.385),.36)
	for k in [-1.,1.]:blob(C_,v3(k*.44,1.08,.14),Vector3(.20,.16,.16),"Satin",Vector3(0,0,k*30))
	lathe(A,[0,1.94,.03,1.92,.13,1.68,.18,1.54,.34,1.52,.34,1.49,0,1.49],"Velvet")
	cord(c(B,"Satin"),ring(.185,36).map(func(q):return q+v3(0,1.555)),.036,true)
	emb("crescent",v3(0,1.60,.20),.15)
	bow(c(B,"Satin"),X(v3(0,.96,.40)),.26)
	rest()
	for k in [-1.,1.]:emb("bat",v3(k*.60,1.62+.1*k,-.05),.32,Vector3(0,0,k*14))
func c_lantern()->void:
	stage_()
	move(v3(0,.10))
	lathe("#D08B40",[0,.10,.40,.10,.50,.24,.54,.50,.50,.80,.34,1.06,0,1.14],"Satin")
	for i in 3:cord(c("#F6E3C4","Satin"),smooth([v3(-.24+.24*i,1.10-.06*absf(i-1),-.26),v3(-.20+.24*i,1.15-.07*absf(i-1),0),v3(-.24+.24*i,1.04-.06*absf(i-1),.28)]),.048)
	for i in 7:
		var a:=TAU*i/7.
		if i==0:continue
		pad(c("#FFE7A8","Glow"),["star","heart"][i%2],X(v3(sin(a)*.52,.56,cos(a)*.52),Vector3(0,rad_to_deg(a),0)),Vector2(.24,.24),.03,40)
	mug_(v3(0,.58,.535),.34)
	cord(c("#8A5A3C","Satin"),smooth([v3(-.42,.92),v3(-.40,1.44),v3(0,1.66),v3(.40,1.44),v3(.42,.92)]),.036)
	bow(c("#F0566F","Satin"),X(v3(0,1.62,.03)),.30)
	rest()
	for i in 4:here(v3(sin(i*1.57+.78)*.54,.10,cos(i*1.57+.78)*.54),i*90,.40,func():
		w=["1"]
		t_bun()
		glow(v3(0,.50),.12,"#FFE7A8"))
	flags_(1.75,.74)
func c_toys()->void:
	stage_()
	move(v3(0,.10))
	for i in 3:
		var a:=TAU*i/3.
		put(X(V,Vector3(0,rad_to_deg(a),0)),func():
			emb(["bear","bunny","duck"][i],v3(0,.60,.44),.44)
			rod("#EDC062",v3(0,.14,.42),v3(0,.42,.42),.02,"Gold"))
	lathe(A,[0,.14,.24,.14,.25,.18,.25,.58,.24,.62,0,.62],"Shiny")
	for y in [.18,.58]:cord(c("#EDC062","Gold"),ring(.252,40).map(func(q):return q+v3(0,y)),.026,true)
	for i in 12:cord(c("#FFF6EE","Satin"),[v3(sin(i*TAU/12.)*.255,.18 if i%2 else .58,cos(i*TAU/12.)*.255),v3(sin((i+1)*TAU/12.)*.255,.58 if i%2 else .18,cos((i+1)*TAU/12.)*.255)],.012)
	lathe("#FFF6EE",[0,.62,.24,.62,.24,.64,0,.64],"Satin")
	blob("#8FC0F5",v3(0,.98),Vector3(.32,.46,.26),"Satin")
	blob("#FFE3C8",v3(0,1.32),Vector3.ONE*.30,"Satin")
	mug_(v3(0,1.32,.145),.17)
	lathe(A,[0,1.44,.15,1.44,.17,1.72,0,1.74],"Velvet")
	cord(c("#EDC062","Gold"),ring(.155,30).map(func(q):return q+v3(0,1.45)),.022,true)
	blob("#FFFFFF",v3(0,1.80),Vector3(.10,.16,.10),"Fluff")
	for i in 3:blob("#EDC062",v3(0,.88+.09*i,.13),Vector3.ONE*.035,"Gold")
	for k in [-1.,1.]:
		cord(c("#8FC0F5","Satin"),smooth([v3(k*.15,1.12),v3(k*.27,.94,.08),v3(k*.17,.80,.18)]),.05)
		cord(c("#C98F55","Satin"),[v3(k*.18,.80,.18),v3(k*.04,.66,.12)],.016)
		blob("#EDC062",v3(k*.17,1.14),Vector3(.13,.07,.13),"Gold")
	rest()
	put(X(v3(0,.60,-.60)),func():
		cord(c("#EDC062","Gold"),[V,v3(0,0,.36)],.03)
		pad(c("#EDC062","Gold"),"heart",X(V,Vector3(0,0,0)),Vector2(.36,.32),.05,40,true))
	flags_(1.9,.72)
func c_flower()->void:
	stage_()
	for i in 8:blob("#FFFFFF",v3(sin(i*.785)*.44,.12,cos(i*.785)*.44),Vector3(.34,.14,.26),"Fluff")
	cord(c("#7FB59A","Satin"),smooth([v3(0,.10),v3(.07,.5),v3(-.03,.90),v3(0,1.18)]),[.08,.06,.05,.05])
	for k in [-1.,1.]:petal(c("#8FC9A8","Satin"),X(v3(.02,.34,.02),Vector3(18,0,-k*66)),.24,.56,.35)
	move(v3(0,1.14))
	for ring_n in 3:
		var many:int=[11,9,7][ring_n]
		for i in many:petal(c([B,"#FBD3DE",A][ring_n],"Satin"),X(v3(0,1.20+.03*ring_n),Vector3([72,48,24][ring_n],360.*(i+.5*ring_n)/many,0)),[.32,.28,.22][ring_n],[.62,.54,.42][ring_n],.35)
	blob("#FFE27A",v3(0,1.36),Vector3(.30,.24,.30),"Fluff")
	put(X(v3(0,1.44,.155),Vector3(-34,0,0)),func():smile(V,.24))
	for i in 10:
		var a:=TAU*i/10.
		cord(c("#FFF3CF"),smooth([v3(sin(a)*.10,1.42,cos(a)*.10),v3(sin(a)*.18,1.62,cos(a)*.18)]),.012)
		blob("#FFD35C",v3(sin(a)*.185,1.64,cos(a)*.185),Vector3.ONE*.045,"Glow")
	rest()
	for i in 4:emb("snowflake",v3(sin(i*1.57+.4)*.56,.42+.22*i,cos(i*1.57+.4)*.40),.18)
func c_cosy()->void:
	stage_()
	trunk("#8A5A3C",.36,.12)
	move(v3(0,.30))
	for i in 5:lathe([A,tone(A,.10)][i%2],[0,.34+.27*i,.62-.11*i,.31+.27*i,.56-.11*i,.38+.27*i,.18-.03*i,.72+.27*i,0,.74+.27*i],"Fluff",11,.08)
	for i in 34:
		var a:=i*.74
		var k:=i/33.
		blob(["#FFE27A","#FF9AB0","#9CD9F5","#FFFFFF"][i%4],v3(sin(a)*(.60-.49*k),.40+1.28*k,cos(a)*(.60-.49*k)),Vector3.ONE*.066,"Glow")
	for i in 10:
		var a:=.4+i*2.4
		var k:=i/10.
		emb(["candy","bear","mitten","heart","bell"][i%5],v3(sin(a)*(.56-.42*k),.48+1.14*k,cos(a)*(.56-.42*k)),.18,Vector3(-16,rad_to_deg(a),0))
	pad(c("#FFE27A","Glow"),"star",X(v3(0,1.90)),Vector2(.46,.46),.14,50,true)
	mug_(v3(0,1.89,.085),.15)
	mug_(v3(0,.90,.46),.20,Vector3(-18,0,0))
	rest()
	for i in 5:here(v3(sin(i*1.1-.9)*.54,.10,cos(i*1.1-.9)*.50),i*33,1.,func():
		var hex:String=["#F0566F","#8FC0F5","#FFD35C","#C9A2E8","#9BDDAE"][i]
		box(hex,v3(0,.10),Vector3(.24,.20,.22),"Satin")
		for q in [Vector3(.05,.205,.225),Vector3(.245,.205,.05)]:box("#FFFFFF",v3(0,.10),q,"Satin")
		bow(c("#FFFFFF","Satin"),X(v3(0,.23)),.18))

## A globe with the whole festival inside, for the shelf at home.
func keepsake(id:String)->void:
	_colours(id)
	pedestal(A,.088,.052,"star")
	put(X(v3(0,.062,0),V,.068),func():call("c_"+id))
	# One piece for the toy box: nothing in it turns by itself.
	for i in 14:
		var a:=i*2.4
		var y:=-.4+1.25*fmod(i*.618,1.)
		var r:=sqrt(maxf(.05,.72-y*y))*.074
		blob("#FFFFFF",v3(sin(a)*r,.130+y*.066,cos(a)*r-.006),Vector3.ONE*(.0045+.002*(i%3)),"Glow")
	ball(c("#E6F4FF","Glass"),v3(0,.130),Vector3.ONE*.176,20)
	cloth["Glass #E6F4FF"].albedo_color.a=.18
	blob("#FFFFFF",v3(-.046,.176,.054),Vector3(.024,.036,.006),"Glow",Vector3(-32,-38,28))
	bow(c(B,"Satin"),X(v3(0,.056,.084),Vector3(-14,0,0)),.034,c("#EDC062","Gold"))

func i_jobs()->void:put(X(V,V,.10),func():t_jobsign())
func i_favors()->void:put(X(V,V,.10),func():
	pad(c("#FFF9EC","Satin"),"square",X(v3(0,.60),Vector3(-4,0,-5)),Vector2(.86,1.04),.05,40)
	for i in 3:
		flat("heart",["#F0566F","#F0566F","#F7C3CF"][i],X(v3(-.26,.88-.26*i,.05),Vector3(-4,0,-5)),Vector2(.15,.15),.05,"Shiny")
		cord(c("#C9A2B4"),[v3(-.10,.88-.26*i,.05),v3(.28,.90-.26*i,.05)],.030)
	emb("bunny",v3(.30,.24,.12),.42,Vector3(0,-8,8)))
func i_calendar()->void:put(X(V,V,.10),func():
	box("#FFF9EC",v3(0,.52),Vector3(1.,.96,.10),"Satin")
	box("#F0566F",v3(0,.90,.01),Vector3(1.02,.24,.12),"Shiny")
	for k in [-1.,1.]:cord(c("#EDC062","Gold"),rim(.08,24).map(func(q):return Vector3(k*.26,1.03+q.y,q.x)),.024,true)
	for i in 12:blob(["#F7C3CF","#CFE3F7","#FFE7A8"][i%3],v3(-.33+.22*(i%4),.64-.17*(i/4),.06),Vector3(.13,.11,.03),"Satin")
	emb("star",v3(.24,.36,.12),.50,Vector3(0,0,-10)))
