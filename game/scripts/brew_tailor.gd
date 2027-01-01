extends "res://scripts/frame_tailor.gd"
## Blows the glasses for the bar, the cafe, the potion corner and the clinic, and
## sews the fish of the five new waters. No two drinks share a glass, colours,
## charm and trimmings all at once.
const Brew := preload("res://play/brew_data.gd")
var tones:Array # bottom, middle and top of this drink
var luck:=0 # picks the trimmings, always the same for the same drink

func make(kind:String,id:String)->Node3D:
	if kind!="dish" or Brew.look(id).is_empty():return super(kind,id)
	start({"Strawberry":"#E9394F","Seeds":"#FFE39A","Leaves":"#6FAE62","Candy white":"#FFFAF5","Candy swirl":"#F0718F","Wrapper":"#FFE3EC"})
	on("Stand")
	var w:=Brew.look(id)
	if Brew.LIST.has(id):
		var d:Dictionary=Brew.LIST[id]
		tones=d.mix.map(func(i):return "#"+Brew.tone(d.station,i).to_html(false))
		luck=absi(hash(id))
		call("drink_glass_"+w[0],w[3],w[4])
	else:secret(w)
	finish()
	for m in piece.find_children("*","MeshInstance3D",true,false):m.layers=1
	return piece

# --- helpers ----------------------------------------------------------------------
func shade(k:float)->String: # the drink's colour from the bottom (0) to the top (1)
	var a:=Color(tones[0]);var b_:=Color(tones[1]);var d:=Color(tones[2])
	var out:=a.lerp(b_,k*2.) if k<.5 else b_.lerp(d,k*2.-1.)
	out.s=minf(1.,out.s*1.35)
	return "#"+out.to_html(false)

static func _at(wall:Array,y:float)->float:
	for i in wall.size()-1:
		if y>=wall[i].y and y<=wall[i+1].y and wall[i+1].y>wall[i].y:return lerpf(wall[i].x,wall[i+1].x,(y-wall[i].y)/(wall[i+1].y-wall[i].y))
	return wall[-1].x

## A glass with this outline [r,y..], filled in bands of colour from y0 to y1.
func fill(line:Array,y0:float,y1:float,skin:="Glass",hex:="#FFFFFF",folds:=0)->void:
	var wall:=[]
	for i in line.size()/2:wall.append(Vector2(line[i*2],line[i*2+1]))
	lathe(hex,line+[line[-2]-.0025,line[-1]+.001,maxf(0.,line[-2]-.004),line[-1]-.006],skin,folds,.04 if folds else 0.)
	for i in 6:
		var a_:=lerpf(y0,y1,i/6.);var z_:=lerpf(y0,y1,(i+1)/6.)
		lathe(shade(i/5.),[0,a_,maxf(.001,_at(wall,a_)*.93),a_,maxf(.001,_at(wall,(a_+z_)*.5)*.93),(a_+z_)*.5,maxf(.001,_at(wall,z_)*.93),z_,0,z_],"Shiny")
	for i in 5:
		var y:=lerpf(y0,y1,.15+.16*i)
		blob("#FFFFFF",v3(sin(i*2.4+luck%7)*_at(wall,y)*.80,y,cos(i*2.4+luck%7)*_at(wall,y)*.80),Vector3.ONE*(.0035+.0012*(i%3)),"Glow")
	# A curl of light on the glass.
	cord(c("#FFFFFF","Shiny"),range(8).map(func(i):
		var y:=lerpf(y0,y1,.25+.07*i)
		return v3(-sin(.75)*(_at(wall,y)+.0006),y,cos(.75)*(_at(wall,y)+.0006))),[.0004,.0016,.0004])

## Rim, straw, fruit, ribbon: three trimmings out of ten, picked by the drink.
func trim(r:float,y:float,neck:=.0,neck_y:=.0)->void:
	var hex:=shade(1.);var deep:=shade(.1)
	match luck%5 if r>0. else -1:
		0:for i in 26:blob(["#FFFFFF",hex][i%2],v3(sin(TAU*i/26.)*r,y+.001,cos(TAU*i/26.)*r),Vector3.ONE*.0055,"Glow" if i%3==0 else "Candy")
		1:cord(c(GOLDEN,"Gold"),circ(44,r+.0006,y),.0014,true)
		2:for i in 9:blob(hex if i%2 else CREAM,v3(sin(-1.+i*.25)*r,y,cos(-1.+i*.25)*r),v3(.008,.006,.008),"Satin")
		3:circle(8,r,y+.001,func(i,p_,_a):star(c([GOLDEN,hex][i%2],"Candy"),up(p_),.011))
		4:cord(c(deep,"Shiny"),circ(44,r+.0004,y-.004),.0011,true);cord(c(hex,"Shiny"),circ(44,r+.0006,y),.0013,true)
	match (luck/5)%5 if r>0. else -1:
		0:straw(deep,v3(-r*.42,y-.05))
		1: # a little paper umbrella
			put(X(v3(-r*.72,y+.012,.002),Vector3(0,0,24)),func():
				rod("#E9CFA0",v3(0,-.050),v3(0,.030),.0012);lathe(hex,[.030,.016,.016,.024,0,.030],"Satin",8,.08);for i in 8:cord(c(deep),[v3(0,.0303),v3(sin(TAU*i/8.)*.0295,.0165,cos(TAU*i/8.)*.0295)],.0006,false,4);blob(GOLDEN,v3(0,.032),Vector3.ONE*.005,"Gold"))
		2:slice(hex,v3(-r*.98,y-.002,.006),.019,X(V,Vector3(0,70,0)))
		3:
			for q in 2:straw([deep,hex][q],v3(-r*(.30+.22*q),y-.05,-.008*q))
		4:put(X(v3(-r*.5,y-.01,0),Vector3(0,0,20)),func():
				rod("#E9CFA0",v3(0,-.04),v3(0,.045),.0012);for i in 3:blob([hex,deep,GOLDEN][i],v3(0,.018+.011*i),Vector3.ONE*.011,"Candy"))
	if neck>0.:
		match (luck/25)%4:
			0:bow(c(deep,"Satin"),X(v3(0,neck_y,neck+.003)),.034,c(GOLDEN,"Gold"))
			1:for i in 14:blob([GOLDEN,"#FFFFFF"][i%2],v3(sin(TAU*i/14.)*(neck+.002),neck_y,cos(TAU*i/14.)*(neck+.002)),Vector3.ONE*.005,"Pearl")
			2:cord(c(deep,"Satin"),circ(30,neck+.002,neck_y),.0026,true);flat("heart",hex,X(v3(0,neck_y-.004,neck+.004)),Vector2(.014,.013),.005,"Shiny")
			3:circle(6,neck+.002,neck_y,func(i,p_,a_):leaf(c("#7DB874","Satin"),X(p_,Vector3(0,a_,40*(1 if i%2 else -1))),.013))

func crest(top:String,side_:String,y:float,at_:Vector3,size:=.046)->void: # the two charms
	charm(top,v3(.004,y,.004),size,Vector3(-12,0,0))
	charm(side_,at_,.030,Vector3(-14,20,0))

func froth(y:float,r:float,hex:="")->void:
	for i in 9:blob(hex if hex!="" else ("#FFFDF8" if i%3 else shade(1.)),v3(sin(i*2.4)*r*.72*sqrt(i/9.),y+.003*(i%2),cos(i*2.4)*r*.72*sqrt(i/9.)),v3(r*.66,r*.34,r*.66),"Fluff")

# --- the little bar -------------------------------------------------------------------
func drink_glass_coupe(t_:String,s_:String)->void:
	lathe("#FFFFFF",[0,0,.034,0,.035,.003,.006,.008,.0045,.052,.0,.056],"Glass")
	fill([.0045,.056,.026,.062,.046,.080,.052,.100],.060,.094);trim(.052,.101,.006,.050);crest(t_,s_,.124,v3(.052,.012,.030))
func drink_glass_martini(t_:String,s_:String)->void:
	lathe("#FFFFFF",[0,0,.034,0,.035,.003,.006,.008,.0045,.056,.0,.058],"Glass")
	fill([.0045,.058,.060,.112],.062,.106);trim(.060,.113,.006,.054);crest(t_,s_,.134,v3(.052,.012,.030))
func drink_glass_flute(t_:String,s_:String)->void:
	lathe("#FFFFFF",[0,0,.030,0,.031,.003,.006,.008,.0045,.044,.0,.046],"Glass")
	fill([.0045,.046,.020,.056,.027,.090,.025,.140],.050,.132);trim(.025,.141,.006,.040);crest(t_,s_,.162,v3(.046,.012,.026),.042)
func drink_glass_highball(t_:String,s_:String)->void:
	fill([.0,0,.033,0,.035,.004,.037,.060,.038,.122],.006,.112);trim(.038,.123,.0375,.066)
	for i in 3:put(X(v3([-.012,.014,.0][i],.104-.010*i,[.008,.004,-.012][i]),Vector3(20*i,35*i,12)),func():box("#F2FBFF",V,Vector3.ONE*.020,"Glass"))
	crest(t_,s_,.143,v3(.054,.014,.030))
func drink_glass_hurricane(t_:String,s_:String)->void:
	lathe("#FFFFFF",[0,0,.032,0,.033,.003,.008,.008,.008,.018,.0,.019],"Glass")
	fill([.008,.019,.034,.040,.038,.062,.026,.096,.034,.130,.038,.138],.022,.126);trim(.038,.139,.0265,.096);crest(t_,s_,.160,v3(.054,.012,.028))
func drink_glass_copper(t_:String,s_:String)->void:
	lathe("#D98A55",[0,0,.040,0,.043,.004,.044,.084,.042,.086,.040,.082,.040,.072],"Gold");lathe(shade(.9),[0,.073,.040,.073],"Shiny")
	cord(c("#D98A55","Gold"),smooth([v3(.043,.068),v3(.074,.070),v3(.072,.022),v3(.043,.018)],6),.0045);for i in 24:blob("#F2B483",v3(sin(i*2.4)*.0442,.012+.0027*i,cos(i*2.4)*.0442),v3(.007,.007,.003),"Gold",Vector3(0,rad_to_deg(i*2.4),0))
	for i in 3:put(X(v3([-.014,.014,.0][i],.076,[.006,.010,-.014][i]),Vector3(24*i,35*i,12)),func():box("#F2FBFF",V,Vector3.ONE*.020,"Glass"))
	face3(v3(-.006,.042,.0445),.036);trim(.042,.087);crest(t_,s_,.112,v3(.048,.012,.044))
func drink_glass_fishbowl(t_:String,s_:String)->void:
	fill([.0,0,.030,0,.032,.004,.056,.026,.064,.054,.056,.084,.046,.098,.050,.104],.006,.084);trim(.050,.105,.047,.097)
	for i in 6:blob([shade(.2),GOLDEN,"#FFFFFF"][i%3],v3(sin(i*1.05)*.034,.010,cos(i*1.05)*.034),v3(.014,.009,.014),"Candy")
	put(X(v3(-.012,.046,.056),Vector3(0,-12,0)),func():
		blob("#FF9A5C",V,v3(.018,.011,.006),"Shiny");petal(c("#FF9A5C","Shiny"),X(v3(.008,0),Vector3(0,0,-90)),.010,.012,.1);blob("#47283C",v3(-.005,.002,.003),Vector3.ONE*.002,"Shiny"))
	crest(t_,s_,.126,v3(.066,.014,.034))
func drink_glass_tiki(t_:String,s_:String)->void:
	var skin:=shade(.25)
	lathe(skin,[0,0,.034,0,.040,.006,.042,.050,.038,.096,.042,.112,.039,.113,.036,.098],"Shiny",9,.03);lathe(shade(.95),[0,.100,.037,.100],"Shiny")
	for k in [-1.,1.]:
		blob("#FFF6E4",v3(k*.015,.070,.037),v3(.020,.020,.010),"Shiny");blob("#47283C",v3(k*.015,.070,.042),v3(.010,.012,.006),"Shiny");blob("#FFFFFF",v3(k*.015+.003,.074,.045),Vector3.ONE*.0035,"Shiny")
		cord(c(GOLDEN,"Gold"),smooth([v3(k*.007,.085,.040),v3(k*.016,.090,.038),v3(k*.026,.083,.034)],4),.003)
		blob(shade(.7),v3(k*.026,.052,.036),v3(.010,.007,.005),"Candy")
	cord(c("#47283C"),smooth([v3(-.012,.050,.041),v3(0,.042,.0435),v3(.012,.050,.041)],5),.0016);for i in 3:box("#FFFDF8",v3((i-1)*.0075,.0475,.0425),Vector3(.0055,.006,.003),"Shiny")
	for i in 9:petal(c(["#7DB874","#9ACB82"][i%2],"Satin"),X(v3(sin(TAU*i/9.)*.040,.004,cos(TAU*i/9.)*.040),Vector3(8,rad_to_deg(TAU*i/9.),0)),.016,.028,.3)
	trim(.040,.113);crest(t_,s_,.136,v3(.058,.014,.034))

# --- the cafe ----------------------------------------------------------------------------
func _saucer(hex:String)->void:
	lathe(hex,[0,.002,.034,.002,.060,.010,.064,.014,.060,.013,.034,.006,0,.006],"Shiny");cord(c(GOLDEN,"Gold"),circ(50,.063,.0138),.0012,true)
	put(X(v3(-.044,.016,.036),Vector3(0,-40,0)),func():rod("#E8EBF2",v3(-.016,0),v3(.018,.004),.0016,"Silver");blob("#E8EBF2",v3(-.020,.000),v3(.012,.004,.009),"Silver"))
func _cup(r:float,h:float,skin:String,belly:=1.)->void:
	lathe(skin,[0,.008,r*.62,.008,r*.70,.012,r*.98*belly,.008+h*.45,r,.008+h,r*.95,.009+h,r*.92,.006+h*.88],"Shiny")
	cord(c(skin,"Shiny"),smooth([v3(r*.95,.008+h*.80),v3(r*1.55,.008+h*.84),v3(r*1.48,.008+h*.34),v3(r*.90,.008+h*.26)],6),.0042)
	lathe(shade(.1),[0,.007+h*.88,r*.92,.007+h*.88],"Shiny")
func drink_glass_espresso(t_:String,s_:String)->void:
	_saucer("#FFF6EA");_cup(.032,.046,shade(.9));cord(c("#C98A4A","Shiny"),circ(30,.024,.051),.003,true);blob(CREAM,v3(-.046,.022,-.010),v3(.018,.010,.014),"Satin",Vector3(0,30,0))
	face3(v3(0,.032,.032),.026);crest(t_,s_,.080,v3(.050,.022,.034),.040)
func drink_glass_cup(t_:String,s_:String)->void:
	_saucer(shade(.95));_cup(.044,.058,"#FFFDF8");froth(.062,.040)
	circle(7,.0445,.036,func(i,p_,a_):flat(["heart","flower","star"][luck%3],[shade(.5),shade(1.)][i%2],X(p_,Vector3(0,a_,0)),Vector2(.013,.013),.002,"Shiny"))
	crest(t_,s_,.096,v3(.058,.026,.038))
func drink_glass_latte(t_:String,s_:String)->void:
	_saucer("#FFF1E0");_cup(.056,.046,shade(.7),.86);lathe("#C48A5E",[0,.0505,.0505,.0505],"Soft")
	# Foam art: a heart, a fern or a small cat, whichever the milk felt like.
	match luck%3:
		0:for i in 3:pad(c("#FFF8EC","Soft"),"heart",up(v3(0,.0512+.0008*i,.006-.010*i)),Vector2(.046-.012*i,.042-.011*i),.002)
		1:for i in 5:
				for k in [-1.,1.]:petal(c("#FFF8EC","Soft"),X(v3(0,.052,.026-.011*i),Vector3(-84,k*48,0)),.012,.026-.003*absf(i-2),.1)
		2:
			blob("#FFF8EC",v3(0,.0515,.004),v3(.044,.004,.036),"Soft");for k in [-1.,1.]:
				petal(c("#FFF8EC","Soft"),X(v3(k*.013,.0515,-.006),Vector3(-88,k*-16,0)),.014,.020,.0);blob("#6B4130",v3(k*.008,.0536,.002),v3(.004,.002,.005))
			blob("#F59AA8",v3(0,.0538,.009),v3(.004,.002,.003))
	for i in 7:blob(shade(1.),v3(sin(i*.9)*.046,.053,cos(i*.9)*.046),Vector3.ONE*.005,"Candy")
	crest(t_,s_,.088,v3(.060,.026,.042),.042)
func drink_glass_iced(t_:String,s_:String)->void:
	fill([.0,0,.030,0,.032,.003,.042,.108],.005,.100);dome("#FFFFFF",v3(0,.108),.043,.036,"Glass");cord(c(shade(.9),"Shiny"),circ(40,.0435,.108),.003,true)
	for i in 16:blob("#3F2622",v3(sin(i*2.4)*(.010+.0155*(i%2)),.010+.0045*(i/4),cos(i*2.4)*(.010+.0155*(i%2))),Vector3.ONE*.012,"Shiny")
	for i in 3:put(X(v3([-.014,.016,.0][i],.092-.014*i,[.010,.004,-.014][i]),Vector3(20*i,35*i,12)),func():box("#F2FBFF",V,Vector3.ONE*.020,"Glass"))
	put(X(v3(-.010,.085,-.006),Vector3(4,0,9)),func():tube(shade(1.),v3(0,0),.0062,.105,"Candy"))
	flat("scallop","#FFFDF8",X(v3(0,.060,.0385),Vector3(-5,0,0)),Vector2(.040,.040),.003,"Soft");face3(v3(0,.060,.0425),.030)
	for i in 5:cord(c("#FFFFFF","Glass"),[v3(sin(i*1.3+.9)*.040,.030+.012*i,cos(i*1.3+.9)*.040),v3(sin(i*1.3+.9)*.0385,.018+.012*i,cos(i*1.3+.9)*.0385)],.0012,false,5)
	crest(t_,s_,.166,v3(.056,.014,.030))

# --- the potion corner ---------------------------------------------------------------------
func _cork(y:float,r:float)->void:
	tube("#C99562",v3(0,y-.006),r,.022,"Soft",r*1.15);for i in 5:blob("#A87445",v3(sin(i*2.4)*r*.95,y+.004+.002*i,cos(i*2.4)*r*.95),Vector3.ONE*.003)
func _tag(at_:Vector3)->void: # what it does, on a paper tag
	put(X(at_,Vector3(0,14,-12)),func():
		flat("square","#FFF1D2",X(V),Vector2(.026,.018),.002);for i in 3:cord(c("#8A5A48"),[v3(-.008,.004-.004*i,.0022),v3(.007-.003*i,.004-.004*i,.0022)],.0006,false,4)
		cord(c(GOLDEN,"Gold"),smooth([v3(-.011,.006),v3(-.020,.016),v3(-.016,.030,-.010)],4),.0007))
func _glints(n:int,r:float,y:float,h_:float)->void:
	for i in n:star(c([shade(1.),GOLDEN,"#FFFFFF"][i%3],"Glow"),X(v3(sin(i*2.4)*r,y+h_*i/n,cos(i*2.4)*r),Vector3(0,rad_to_deg(i*2.4),0)),.006+.003*(i%3))
func drink_glass_vial(t_:String,s_:String)->void:
	fill([.0,0,.026,0,.030,.005,.030,.086,.016,.102,.015,.124,.019,.127],.006,.084);_cork(.128,.0135);_glints(7,.030,.018,.06);trim(.0,.0,.0155,.108);_tag(v3(.016,.090,.022));crest(t_,s_,.166,v3(.048,.014,.026),.042)
func drink_glass_round(t_:String,s_:String)->void:
	fill([.0,0,.030,0,.034,.003,.054,.028,.058,.048,.050,.072,.026,.090,.015,.100,.015,.122,.020,.125],.005,.074);_cork(.126,.0135);_glints(9,.058,.032,.03);trim(.0,.0,.0155,.104);_tag(v3(.018,.092,.026));crest(t_,s_,.164,v3(.064,.014,.034),.044)
func _flask(shape:String,w_:float,h_:float,y:float)->void:
	pad(c("#FFFFFF","Glass"),shape,X(v3(0,y)),Vector2(w_,h_),.032,40,true);pad(c(shade(.15),"Shiny"),shape,X(v3(0,y-.002)),Vector2(w_*.88,h_*.88),.026,40,true)
	pad(c(shade(.9),"Candy"),shape,X(v3(0,y-.006,.020)),Vector2(w_*.50,h_*.50),.010,30)
	for i in 6:blob("#FFFFFF",v3(sin(i*2.4)*w_*.24,y+.010+.006*i-h_*.1,.027),Vector3.ONE*(.004+.001*(i%3)),"Glow")
	tube("#FFFFFF",v3(0,y+h_*.40),.014,.026,"Glass");_cork(y+h_*.40+.027,.0125);lathe(shade(.5),[0,0,.036,0,.038,.005,.024,.010,0,.010],"Shiny");cord(c(GOLDEN,"Gold"),circ(34,.037,.005),.0016,true)
func drink_glass_heart(t_:String,s_:String)->void:
	_flask("heart",.112,.104,.062);_tag(v3(.022,.098,.030));bow(c(shade(1.),"Satin"),X(v3(0,.108,.015)),.034,c(GOLDEN,"Gold"));crest(t_,s_,.164,v3(.060,.014,.034),.042)
func drink_glass_star(t_:String,s_:String)->void:
	_flask("star",.122,.122,.066);_glints(6,.050,.040,.05);crest(t_,s_,.172,v3(.060,.014,.034),.042)
func drink_glass_moon(t_:String,s_:String)->void:
	lathe(shade(.5),[0,0,.036,0,.038,.005,.024,.010,0,.010],"Shiny");cord(c(GOLDEN,"Gold"),circ(34,.037,.005),.0016,true)
	# A crescent of glass with the drink pooled inside.
	var arc:=range(25).map(func(i):
		var a_:=lerpf(-.62,3.76,i/24.)+PI*.5
		return v3(sin(a_)*.048-.006,.064+cos(a_)*.048))
	cord(c("#FFFFFF","Glass"),arc,[.012,.018,.026,.018,.004],false,14);cord(c(shade(.2),"Shiny"),arc,[.002,.014,.021,.014,.002],false,12);cord(c(shade(.95),"Glow"),arc.map(func(p_):return p_+v3(0,0,.019)),[.0004,.0014,.0026,.0014,.0004])
	face3(v3(-.040,.064,.026),.026);for i in 3:star(c(GOLDEN,"Gold"),X(v3(.022+.012*(i%2),.052+.020*i,.004)),.016-.003*i);cord(c(GOLDEN,"Gold"),[v3(.030,.112),v3(.030,.060)],.0008,false,4)
	var tip:Vector3=arc[0]
	put(X(v3(tip.x,tip.y-.002)),func():_cork(.0,.0115));charm(t_,tip+v3(.002,.040,.004),.042,Vector3(-12,0,0));charm(s_,v3(-.058,.014,.034),.030,Vector3(-14,20,0))

# --- the herb clinic -------------------------------------------------------------------------
func _leaves(r:float,y:float,n:=7)->void:
	circle(n,r,y,func(i,p_,a_):leaf(c([tones[0],"#7DB874",tones[1]][i%3],"Satin"),X(p_,Vector3(-50,a_,0)),.020))
func _cross(at_:Vector3)->void: # the clinic's little heart-and-leaf seal
	flat("scallop","#FFFDF8",X(at_),Vector2(.034,.034),.003,"Shiny");flat("heart","#EE6F88",X(at_+v3(0,.001,.003)),Vector2(.019,.018),.004,"Shiny")
func drink_glass_teapot(t_:String,s_:String)->void:
	var skin:=shade(.5)
	lathe(skin,[0,.004,.030,.004,.034,.0,.036,.006,.056,.028,.060,.048,.048,.074,.032,.082,0,.082],"Shiny");dome(shade(1.),v3(0,.080),.034,.018,"Shiny");blob(GOLDEN,v3(0,.101),Vector3.ONE*.010,"Gold")
	cord(c(skin,"Shiny"),smooth([v3(.050,.034),v3(.078,.046),v3(.086,.074),v3(.098,.080)],6),[.012,.008,.006]);cord(c(skin,"Shiny"),smooth([v3(-.048,.066),v3(-.088,.072),v3(-.086,.026),v3(-.052,.028)],6),.005)
	for i in 3:blob("#FFFFFF",v3(.100+.005*i,.092+.013*i),Vector3.ONE*(.009+.003*i),"Glass")
	circle(8,.0605,.046,func(i,p_,a_):daisy(c([tones[0],"#FFFDF8"][i%2],"Satin"),c(GOLDEN,"Shiny"),X(p_,Vector3(0,a_,0)),.016,7));face3(v3(0,.030,.0565),.032);crest(t_,s_,.130,v3(-.040,.016,.060),.042)
func drink_glass_bowl(t_:String,s_:String)->void:
	lathe("#E9D3B4",[0,0,.030,0,.034,.006,.060,.040,.062,.054,.058,.055,.055,.046],"Satin",10,.03);lathe(shade(.6),[0,.047,.056,.047],"Shiny");_leaves(.034,.050)
	for i in 6:blob(tones[i%3],v3(sin(i*2.4)*.030,.052,cos(i*2.4)*.030),v3(.014,.010,.014),"Candy")
	put(X(v3(-.040,.060,-.004),Vector3(0,0,34)),func():rod("#C98F5C",v3(0,-.016),v3(0,.060),.0042,"Satin");blob("#C98F5C",v3(0,.062),Vector3.ONE*.013,"Satin"))
	_cross(v3(0,.030,.054));crest(t_,s_,.084,v3(.062,.014,.034))
func drink_glass_jar(t_:String,s_:String)->void:
	fill([.0,0,.040,0,.044,.004,.046,.014,.046,.060,.040,.070,.041,.076],.005,.060);lathe(shade(1.),[.052,.072,.050,.078,.045,.092,0,.098],"Satin",12,.07);cord(c(GOLDEN,"Gold"),circ(40,.045,.078),.0026,true)
	for i in 7:petal(c([tones[1],"#FFFDF8"][i%2],"Satin"),X(v3(sin(i*.9)*.030,.018+.005*i,cos(i*.9)*.030),Vector3(40*i,50*i,0)),.012,.018,.3)
	flat("square","#FFF6E4",X(v3(0,.034,.046)),Vector2(.046,.030),.002);_cross(v3(0,.034,.048));_leaves(.046,.006,9);crest(t_,s_,.118,v3(.056,.014,.036))
func drink_glass_pouch(t_:String,s_:String)->void:
	var skin:=shade(.35)
	lathe(skin,[0,0,.036,0,.052,.012,.056,.034,.044,.060,.020,.074],"Soft",9,.06);lathe(skin,[.020,.074,.030,.090,.040,.098,.036,.098,.018,.078],"Soft",9,.10);cord(c(GOLDEN,"Gold"),circ(30,.022,.075),.0032,true);bow(c(shade(1.),"Satin"),X(v3(0,.074,.024)),.046,c(GOLDEN,"Gold"))
	for i in 12:cord(c("#FFF6E4"),[v3(sin(i*.52)*.0568,.030+.003*(i%2),cos(i*.52)*.0568),v3(sin(i*.52+.2)*.0568,.030+.003*(i%2),cos(i*.52+.2)*.0568)],.0011,false,4)
	circle(6,.024,.092,func(i,p_,a_):leaf(c([tones[0],"#7DB874"][i%2],"Satin"),X(p_,Vector3(-20,a_,0)),.024));_cross(v3(0,.034,.057));crest(t_,s_,.122,v3(.060,.014,.034))

# --- new fish --------------------------------------------------------------------------------
func fish(row:Array)->void:
	var a_:String=row[2]
	var d:String=row[3]
	match row[1]:
		"flat":
			pad(c(a_,"Shiny"),"drop",X(v3(0,.020),Vector3(-90,0,90)),Vector2(.086,.130),.020,30,true);pad(c(d,"Shiny"),"drop",X(v3(-.004,.034),Vector3(-90,0,90)),Vector2(.050,.084),.008)
			for i in 20:petal(c([a_,d][i%2],"Shiny"),X(v3(cos(TAU*i/20.)*.058,.020,sin(TAU*i/20.)*.036),Vector3(-88,90-rad_to_deg(TAU*i/20.),0)),.012,.016,.1)
			for i in 9:blob(d,v3(.030*cos(i*2.4)*sqrt(i/9.)+.014,.033,.024*sin(i*2.4)*sqrt(i/9.)),v3(.008,.004,.008),"Shiny")
			petal(c(d,"Shiny"),X(v3(.062,.020),Vector3(-80,-90,0)),.044,.036,.1);put(X(v3(-.030,.038,.012),Vector3(-52,0,0)),func():smile(V,.036))
		"octopus":
			blob(a_,v3(0,.078),v3(.078,.082,.072),"Shiny");blob(a_,v3(0,.040),v3(.056,.040,.052),"Shiny")
			for i in 8:
				var q:=TAU*(i+.5)/8.
				var arm:=smooth([v3(sin(q)*.018,.036,cos(q)*.018),v3(sin(q)*.044,.018,cos(q)*.044),v3(sin(q+.15)*.066,.006,cos(q+.15)*.066),v3(sin(q+.34)*.076,.018+.008*(i%2),cos(q+.34)*.076),v3(sin(q+.42)*.066,.026,cos(q+.42)*.066)],5)
				cord(c(a_,"Shiny"),arm,[.011,.009,.006,.002])
				for j in 4:blob(d,arm[3+j*3]+v3(0,-.004,0),Vector3.ONE*(.007-.001*j),"Shiny")
			for i in 6:blob(d,v3(sin(i*2.4)*.026,.104+.004*(i%3),cos(i*2.4)*.022-.008),v3(.012,.007,.012),"Shiny")
			smile(v3(0,.066,.036),.052);bow(c(d,"Satin"),X(v3(.022,.112,.018),Vector3(-20,0,-22)),.040)
		"seahorse":
			cord(c(a_,"Shiny"),smooth([v3(.0,.114),v3(.016,.094),v3(.018,.066),v3(.004,.044),v3(-.012,.030),v3(-.010,.012),v3(.008,.008),v3(.014,.020),v3(.004,.022)],6),[.013,.017,.020,.015,.010,.007,.005,.003],false,12)
			for i in 6:cord(c(d,"Shiny"),smooth([v3(-.004+.003*sin(i*.6),.092-.010*i,.016-.0012*i),v3(.008,.090-.010*i,.0205-.0015*i),v3(.022-.001*i,.092-.010*i,.012)],4),.0018)
			blob(a_,v3(-.004,.124),v3(.042,.036,.034),"Shiny");cord(c(a_,"Shiny"),[v3(-.016,.120),v3(-.044,.112)],[.009,.007]);blob(a_,v3(-.045,.112),v3(.012,.016,.014),"Shiny")
			for i in 6:petal(c([d,a_][i%2],"Shiny"),X(v3(.004+.003*i,.140-.012*i,-.002),Vector3(0,0,-20-16*i)),.013,.020,.2)
			for k in [-1.,1.]:petal(c(d,"Shiny"),X(v3(.028,.072,k*.010),Vector3(k*30,0,-96)),.034,.032,.2);blob("#47283C",v3(-.010,.128,k*.016),Vector3.ONE*.008,"Shiny");blob("#FFFFFF",v3(-.012,.131,k*.0195),Vector3.ONE*.003,"Shiny");blob("#FF9AAE",v3(-.016,.117,k*.014),v3(.008,.005,.004))
		"lantern":
			fishy(a_,d,v3(.100,.082,.070));cord(c(a_,"Shiny"),smooth([v3(-.012,.098),v3(-.030,.130),v3(-.066,.126),v3(-.070,.108)],6),[.004,.0026,.002]);blob(d,v3(-.070,.100),Vector3.ONE*.022,"Glow");for i in 5:star(c(d,"Glow"),X(v3(-.070+.020*sin(i*1.26),.100+.020*cos(i*1.26),.004)),.008)
			for i in 5:petal(c("#FFFDF8","Shiny"),X(v3(-.042+.006*absf(i-2),.040,.016-.008*i),Vector3(0,-90,0)),.006,.009,0.)
			for i in 6:blob(d,v3(.010+.008*i,.052+.006*sin(i*2.),.033-.003*i),Vector3.ONE*.005,"Glow")
		"star":
			pad(c(a_,"Shiny"),"star",X(v3(0,.064),Vector3(-12,0,0)),Vector2(.136,.136),.024,50,true);pad(c(d,"Shiny"),"star",X(v3(0,.063,.014),Vector3(-12,0,0)),Vector2(.088,.088),.014,50)
			for i in 15:
				var q:=TAU*(i%5)/5.
				blob(d,v3(sin(q)*(.030+.014*(i/5)),.064+cos(q)*(.030+.014*(i/5)),.020-.005*(i/5)),Vector3.ONE*(.010-.002*(i/5)),"Candy")
			smile(v3(0,.060,.032),.046)
		"whale":
			blob(a_,v3(-.006,.052),v3(.130,.084,.084),"Shiny");blob(d,v3(-.012,.040),v3(.118,.060,.078),"Shiny");cord(c(a_,"Shiny"),smooth([v3(.046,.052),v3(.074,.064),v3(.088,.086)],5),[.024,.014,.008])
			for k in [-1.,1.]:petal(c(a_,"Shiny"),X(v3(.088,.084,k*.004),Vector3(k*62,0,-20)),.030,.042,.2);petal(c(a_,"Shiny"),X(v3(-.010,.036,k*.040),Vector3(k*112,0,10)),.028,.044,.2)
			for i in 7:cord(c(a_,"Shiny"),smooth([v3(-.062+.003*absf(i-3),.030,-.018+.006*i),v3(-.040,.018,-.021+.007*i),v3(-.006,.0115,-.021+.007*i)],4),.0009,false,4)
			for i in 9:blob(["#FFFFFF","#CFEBFA"][i%2],v3(-.020+sin(i*2.4)*.020*(i/9.),.100+.006*i,cos(i*2.4)*.018*(i/9.)),Vector3.ONE*(.006+.001*i),"Glass")
			smile(v3(-.030,.050,.0395),.046);for i in 5:flat("circle",d,X(v3(.004+.010*i,.074-.002*i,.030-.003*i),Vector3(-40,0,0)),Vector2.ONE*(.008-.001*i),.0015,"Shiny")
		"snail":
			cord(c(d,"Shiny"),smooth([v3(.060,.008),v3(.020,.010),v3(-.030,.012),v3(-.050,.026),v3(-.050,.048)],6),[.006,.016,.018,.016,.015]);blob(d,v3(-.052,.056),v3(.036,.034,.034),"Shiny")
			cord(c(a_,"Shiny"),range(40).map(func(i):return v3(.016+sin(i*.36)*(.036-.0009*i),.050+cos(i*.36)*(.036-.0009*i),.0004*i)),[.015,.013,.010,.007])
			blob(a_,v3(.016,.050),v3(.070,.070,.034),"Shiny");for i in 12:blob(d,v3(.016+sin(TAU*i/12.)*.037,.050+cos(TAU*i/12.)*.037,.014),Vector3.ONE*.006,"Pearl")
			for k in [-1.,1.]:cord(c(d,"Shiny"),[v3(-.056,.070,k*.008),v3(-.064,.092,k*.014)],.0024);blob("#47283C",v3(-.064,.094,k*.014),Vector3.ONE*.008,"Shiny")
			smile(v3(-.056,.054,.017),.028);for i in 5:petal(c(a_,"Shiny"),X(v3(.056-.016*i,.006,.014),Vector3(70,0,0)),.016,.018,.2)
		_:super(row)

func fishy(a_:String,d:String,size:Vector3)->void: # a round body to build on
	var mid:=v3(0,.060)
	blob(a_,mid,size,"Shiny");blob(d,mid+v3(0,-size.y*.22),size*Vector3(.84,.62,.96),"Satin")
	for k in [-1.,1.]:petal(c(a_,"Shiny"),X(mid+v3(size.x*.44,0),Vector3(0,0,-90+k*34)),.040,.044,.12);petal(c(d,"Shiny"),X(mid+v3(.006,-.010,k*size.z*.46),Vector3(k*46,0,-110)),.026,.034,.2)
	for i in 5:petal(c(a_ if i%2 else d,"Shiny"),X(mid+v3(-.016+.010*i,size.y*.42),Vector3(0,0,-14-9*i)),.018,.026,.1)
	smile(mid+v3(-size.x*.20,.006,size.z*.44),.040)

# --- things on the mixing table ------------------------------------------------------------------
# Bottles stand empty: the board fills them with the colour of what is inside.
func k_brewjar_bar()->void:
	lathe("#F4FBFF",[0,0,.034,0,.037,.004,.037,.062,.014,.084,.0125,.108,.016,.110,.014,.112],"Glass");tube("#E8C27A",v3(0,.108),.011,.014,"Gold",.013);cord(c("#E8C27A","Gold"),circ(36,.0375,.006),.0016,true);cord(c("#E8C27A","Gold"),circ(36,.0375,.060),.0012,true)
	flat("scallop","#FFFDF8",X(v3(0,.034,.0372)),Vector2(.040,.040),.0025)
func k_brewjar_cafe()->void:
	lathe("#F4FBFF",[0,0,.036,0,.039,.004,.039,.076,.036,.080],"Glass");lathe("#B9794A",[.040,.080,.041,.084,.038,.096,0,.099],"Satin");cord(c("#8F5834","Satin"),circ(36,.0405,.085),.0022,true);blob("#8F5834",v3(0,.103),Vector3.ONE*.014,"Satin")
	flat("square","#FFF3DF",X(v3(0,.038,.0392)),Vector2(.044,.034),.0025)
func k_brewjar_potion()->void:
	lathe("#F1ECFF",[0,0,.026,0,.030,.003,.042,.024,.040,.046,.022,.066,.013,.074,.013,.096,.017,.098,.014,.100],"Glass");tube("#C99562",v3(0,.094),.0115,.018,"Soft",.014);cord(c("#8A6BD0","Satin"),circ(30,.0145,.080),.0030,true);for k in [-1.,1.]:cord(c("#8A6BD0","Satin"),smooth([v3(0,.080,.014),v3(k*.010,.070,.020),v3(k*.008,.058,.030)],4),.0016)
	star(c("#F6CF6B","Gold"),X(v3(0,.080,.018)),.014)
func k_brewjar_remedy()->void:
	lathe("#E8D2B2",[0,0,.032,0,.036,.006,.042,.050,.045,.054,.044,.066,.039,.067,.037,.054],"Satin");lathe("#7C5A45",[0,.056,.038,.056],"Soft");cord(c("#C99C70","Satin"),circ(36,.0445,.060),.0016,true)
	for i in 9:leaf(c(["#7DB874","#9ACB82","#5FA060"][i%3],"Satin"),X(v3(sin(i*.7)*.022,.058,cos(i*.7)*.022),Vector3(20,rad_to_deg(i*.7),0)),.030);flat("scallop","#FFFDF8",X(v3(0,.028,.040),Vector3(-7,0,0)),Vector2(.036,.034),.0025)
func k_brewpot_bar()->void: # a mixing glass
	lathe("#F7FCFF",[0,0,.088,0,.094,.006,.104,.200,.100,.202,.097,.196,.090,.012],"Glass");cord(c("#E8C27A","Gold"),circ(60,.1045,.200),.0030,true);cord(c("#E8C27A","Gold"),circ(60,.0955,.012),.0040,true)
	for i in 3:cord(c("#FFFFFF","Shiny"),range(6).map(func(j):return v3(sin(1.9+.09*j)*(.0965+.0024*(1+i*2)),.045+.045*i,cos(1.9+.09*j)*(.0965+.0024*(1+i*2)))),.0011,false,4)
	flat("heart","#F58BA6",X(v3(0,.150,.1025),Vector3(-3,0,0)),Vector2(.026,.025),.004,"Shiny")
func k_brewpot_cafe()->void: # a milk pitcher, cut open so you can see the coffee
	lathe("#F9F5F0",[0,0,.092,0,.100,.008,.104,.110,.092,.180,.098,.196,.094,.197,.087,.180],"Glass");for y in [.008,.196]:cord(c("#B9794A","Satin"),circ(60,.101 if y<.1 else .097,y),.0045,true)
	cord(c("#B9794A","Satin"),smooth([v3(-.096,.170),v3(-.160,.172),v3(-.156,.060),v3(-.102,.050)],6),.0095);petal(c("#F9F5F0","Glass"),X(v3(.090,.184),Vector3(0,90,0)),.046,.034,.5);flat("heart","#C98A5A",X(v3(0,.036,.1025)),Vector2(.026,.025),.004,"Shiny")
func k_brewpot_potion()->void:
	lathe("#5B4A86",[0,-.004,.060,-.004,.104,.022,.124,.070,.112,.120,.104,.134,.120,.140,.118,.146,.100,.142,.100,.128,.108,.100],"Shiny");cord(c("#F6CF6B","Gold"),circ(60,.120,.143),.0042,true)
	for i in 3:tube("#F6CF6B",v3(sin(i*2.1+PI)*.070,-.0,cos(i*2.1+PI)*.070),.010,.022,"Gold");for q in [-1.,1.]:cord(c("#F6CF6B","Gold"),smooth([v3(q*.116,.110),v3(q*.146,.112),v3(q*.142,.078),v3(q*.122,.078)],6),.0050)
	face3(v3(0,.060,.122),.074);for i in 4:star(c("#F6CF6B","Gold"),X(v3([-.072,.072,-.088,.088][i],[.098,.098,.056,.056][i],[.092,.092,.084,.084][i]),Vector3(0,[-38,38,-46,46][i],0)),.018)
func k_brewpot_remedy()->void:
	lathe("#F2EADF",[0,0,.070,0,.078,.008,.070,.020,.098,.058,.112,.112,.110,.120,.102,.118,.098,.100],"Shiny",0);cord(c("#8CC0A0","Satin"),circ(60,.1115,.116),.0036,true);circle(10,.1085,.090,func(i,p_,a_):leaf(c(["#7DB874","#9ACB82"][i%2],"Satin"),X(p_,Vector3(0,a_,[60,-60][i%2])),.026))
	flat("scallop","#FFFDF8",X(v3(0,.050,.093),Vector3(-22,0,0)),Vector2(.050,.050),.003,"Shiny");flat("heart","#EE6F88",X(v3(0,.050,.097),Vector3(-22,0,0)),Vector2(.028,.026),.005,"Shiny")
func k_brewlid()->void: # the shaker's silver hat
	lathe("#DCE2EA",[.100,0,.102,.006,.094,.030,.050,.058,.040,.064,.040,.092,.036,.098,0,.100],"Silver");cord(c("#F6CF6B","Gold"),circ(60,.102,.004),.0036,true);bow(c("#F58BA6","Satin"),X(v3(0,.066,.046)),.060,c("#F6CF6B","Gold"));face3(v3(0,.026,.093),.050)
func k_brewpestle()->void:
	lathe("#F2EADF",[0,0,.022,.002,.030,.018,.026,.040,.014,.060,.012,.170,.018,.184,.016,.196,0,.200],"Shiny");cord(c("#8CC0A0","Satin"),circ(30,.0135,.120),.0030,true);charm("heart",v3(0,.120,.016),.022)
func k_brewwhisk()->void:
	tube("#B9794A",v3(0,.110),.010,.110,"Satin",.012);for i in 7:cord(c("#DCE2EA","Silver"),smooth(range(13).map(func(j):
		var q:float=PI*j/12.
		return Basis(Vector3.UP,PI*i/7.)*v3(cos(q)*.032*sin(clampf(q,.5,2.64)),.112-.112*sin(q)))),.0014,false,5)
	blob("#F58BA6",v3(0,.224),Vector3.ONE*.018,"Candy")
func k_brewsign()->void: # waiting-room sign
	for k in [-1.,1.]:rod("#B9794A",v3(k*.10,0),v3(k*.10,.20),.008,"Satin")
	pad(c("#FFFDF8","Satin"),"cloud",X(v3(0,.20)),Vector2(.30,.18),.020,50,true);flat("heart","#EE6F88",X(v3(0,.215,.022)),Vector2(.070,.066),.012,"Shiny");for k in [-1.,1.]:leaf(c("#7DB874","Satin"),X(v3(k*.052,.200,.024),Vector3(0,0,-k*50)),.050)
func k_brewstool()->void: # where a patient sits
	for i in 4:rod("#B9794A",v3([-.11,.11][i%2],0,[-.09,.09][i/2]),v3([-.085,.085][i%2],.20,[-.07,.07][i/2]),.011,"Satin")
	blob("#F58BA6",v3(0,.215),v3(.30,.075,.26),"Satin");cord(c("#FFF3E6","Satin"),circ(50,.148,.214).map(func(p_):return Vector3(p_.x,p_.y,p_.z*.87)),.0045,true);circle(8,.080,.248,func(i,p_,_a):flat("heart","#FFF3E6",up(p_),Vector2(.026,.025),.003,"Shiny"))

func j_bar()->void:_icon_drink("hurricane",["#E0577C","#FFB45E","#FFE06A"],"cherries","umbrella")
func j_cafe()->void:_icon_drink("latte",["#8A5537","#C98A5A","#F7B4C4"],"bear","croissant")
func j_potion()->void:_icon_drink("round",["#8A6BD0","#F58BC6","#7FE0DC"],"star","crescent")
func j_clinic()->void:_icon_drink("teapot",["#8CC46F","#9ADBC0","#F7A3C4"],"heart","daisy")
func j_waters()->void:
	put(X(v3(0,.02)),func():fish(["","whale","#7FB4E8","#F1F8FF"]));lathe("#8FD6EE",[0,0,.088,0,.096,.008,.088,.020,0,.018],"Glass");charm("starfish",v3(.058,.028,.060),.036)
func _icon_drink(glass:String,hues:Array,top:String,side_:String)->void:
	tones=hues;luck=26
	call("drink_glass_"+glass,top,side_)
