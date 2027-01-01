extends "res://scripts/prize_tailor.gd"
## Races and party games: karts, sleds, tea boats, the flower stage, the beach,
## and fifteen more plush friends. Small pieces are sized in play.
const SWEET := ["#F28BA6","#F6C445","#7CC6A4","#8FB2F0"]

# --- races ---------------------------------------------------------------------------
func g_kart()->void:
	var n:=int(word())
	var hex:String=["#F7A3B8","#FFE08A","#9ED9B4","#C9B0EE"][n]
	for e in [[.040,.036],[.082,.030]]:blob(hex,v3(0,e[0]),Vector3(.230,.052,.340),"Satin")
	blob("#FFF6E8",v3(0,.062),Vector3(.222,.034,.332),"Candy")
	for i in 22: # the crinkled foot of a macaron
		var a:=TAU*i/22.
		blob(hex,v3(sin(a)*.108,.050,cos(a)*.162),v3(.022,.016,.022),"Satin")
	lathe("#8A5A4A",[0,.092,.060,.094,.074,.106,.080,.102,.078,.090],"Velvet")
	for x in [-1.,1.]:
		for z in [-1.,1.]:
			put(X(v3(x*.118,.036,z*.108),Vector3(0,0,90)),func():
				lathe("#5B4450",[0,-.018,.030,-.018,.038,-.010,.038,.010,.030,.018,0,.018],"Velvet",12,.03)
				for k in [-1.,1.]:
					blob("#FFF6E8",v3(0,k*.017),v3(.040,.008,.040),"Candy")
					blob(SWEET[(n+1)%4],v3(0,k*.021),v3(.018,.008,.018),"Shiny"))
	smile(v3(0,.070,.168),.080)
	cord(c("#FFFDF8","Candy"),[v3(0,.088,.075),v3(0,.128,.060)],.007)
	cord(c("#EE5F7C","Candy"),ring(.026,24).map(func(q):return v3(q.x,.130+q.z*.8,.060+q.z*.5)),.006,true)
	for k in [-1.,1.]:cord(c("#FFFDF8","Candy"),[v3(k*.040,.050,-.150),v3(k*.040,.062,-.190)],.011)
	match n:
		0:
			straw_berry(v3(0,.118,.112),.052)
			for k in [-1.,1.]:leaf(c("#6FAE62","Satin"),X(v3(k*.050,.108,.105),Vector3(-50,k*60,0)),.050)
		1:
			for k in [-1.,1.]:blob("#FFC93C",v3(k*.120,.092,-.030),v3(.030,.060,.120),"Fluff",Vector3(18,0,-k*20))
			blob("#FF9A3D",v3(0,.062,.180),v3(.052,.022,.036),"Shiny")
		2:
			for k in [-1.,1.]:
				blob(hex,v3(k*.055,.116,.108),Vector3.ONE*.052,"Satin")
				blob("#FFFFFF",v3(k*.055,.120,.122),Vector3.ONE*.034,"Shiny")
				blob("#5A3440",v3(k*.055,.120,.137),Vector3.ONE*.016,"Shiny")
		3:
			for k in [-1.,1.]:
				put(X(v3(k*.060,.098,.100),Vector3(0,0,-k*18)),func():lathe(hex,[0,0,.028,0,.020,.026,0,.050],"Satin"))
			cord(c(hex,"Fluff"),smooth([v3(0,.080,-.160),v3(.02,.130,-.200),v3(-.02,.175,-.180)]),.013)
	flat("star",SWEET[(n+1)%4],X(v3(0,.112,-.118),Vector3(-90,0,0)),Vector2(.060,.060),.010,"Candy")
func g_racearch()->void:
	for k in [-1.,1.]:
		for i in 9:tube(["#FFFDF8","#EE5F7C"][i%2],v3(k*.42,i*.055,0),.030,.056,"Candy")
		blob("#F6CF6B",v3(k*.42,.515,0),Vector3.ONE*.080,"Shiny")
		pedestal_(k)
	var line:=range(13).map(func(i):return v3(cos(PI*i/12.)*.42,.500+sin(PI*i/12.)*.170,0))
	cord(c("#F7A3B8","Satin"),line,.040)
	for i in 13:blob(["#FFFDF8","#F6CF6B","#9ED9B4"][i%3],line[i]+v3(0,0,.036),Vector3.ONE*.038,"Shiny")
	for i in 9:flat("heart",SWEET[i%4],X(v3((i-4)*.084,.455-.018*(16-(i-4)*(i-4))/16.,.0)),Vector2(.062,.070),.010,"Satin")
	bow(c("#EE5F7C","Satin"),X(v3(0,.690,.030)),.170)
	smile(v3(0,.655,.045),.070)
func pedestal_(k:float)->void:
	dome("#FFF1EC",v3(k*.42,0),.075,.050,"Candy",9)
	for i in 5:blossom(c(SWEET[i%4]),c("#FFF3D8"),X(v3(k*.42+sin(i*1.25)*.070,.030,cos(i*1.25)*.070),Vector3(-50,i*72.,0)),.034)
func g_sweettree()->void:
	match int(word()):
		0: # a lollipop with a face
			tube("#FFFDF8",V,.018,.34,"Candy")
			put(X(v3(0,.44,0)),func():
				blob("#F7A3B8",V,v3(.270,.270,.070),"Candy")
				cord(c("#FFFDF8","Candy"),range(46).map(func(i):return v3(sin(i*.36)*(.012+.0026*i),cos(i*.36)*(.012+.0026*i)-.0,.036*sqrt(maxf(.05,1.-pow((.012+.0026*i)/.135,2.))))),.008)
				smile(v3(0,-.01,.044),.110)
				for i in 10:blob(["#FFFDF8","#F6CF6B"][i%2],v3(sin(TAU*i/10.)*.122,cos(TAU*i/10.)*.122,.010),Vector3.ONE*.026,"Shiny"))
			bow(c("#9ED9B4","Satin"),X(v3(0,.292,.020)),.110)
		1: # cotton candy
			lathe("#F3C58E",[0,0,.020,0,.058,.24,.050,.25,0,.24],"Soft",12,.06)
			for e in [[0,.33,0,.23],[-.085,.30,.02,.15],[.085,.31,0,.16],[.0,.43,0,.17],[-.05,.40,.03,.13],[.06,.42,.02,.12],[0,.30,.08,.14]]:blob("#C9B0EE" if e[0]>0. else "#F7B4CB",v3(e[0],e[1],e[2]),Vector3.ONE*e[3],"Fluff")
			smile(v3(0,.335,.130),.090)
			for i in 9:blob(["#FFFDF8","#F6CF6B","#9BD9E8"][i%3],v3(sin(i*2.4)*.110,.300+i*.021,cos(i*2.4)*.092),Vector3.ONE*.014,"Shiny")
		2: # a cupcake bush
			lathe("#F6C445",[0,0,.090,0,.120,.130,.112,.136,0,.134],"Satin",18,.06)
			for i in 4:lathe("#9ED9B4",[0,.128+i*.052,.128-.030*i,.132+i*.052,.120-.030*i,.176+i*.050,.0,.190+i*.050],"Fluff",9,.05)
			berry(X(v3(0,.375,0)),.070)
			smile(v3(0,.070,.108),.085)
			for i in 14:blob(["#EE5F7C","#FFFDF8","#8FB2F0"][i%3],v3(sin(i*2.4)*(.120-.006*i),.165+i*.013,cos(i*2.4)*(.120-.006*i)),v3(.020,.010,.010),"Shiny",Vector3(0,i*50.,30))
func g_sled()->void:
	for k in [-1.,1.]:
		cord(c("#E0596F","Shiny"),smooth([v3(k*.085,.010,-.200),v3(k*.085,.006,.0),v3(k*.085,.012,.170),v3(k*.080,.060,.235),v3(k*.066,.110,.215),v3(k*.066,.100,.185)]),.012)
		for z in [-.120,.080]:tube("#F6CF6B",v3(k*.085,.012,z),.010,.050,"Gold")
	for i in 5:box(["#D9A066","#E5B580"][i%2],v3((i-2)*.044,.070,-.010),Vector3(.041,.020,.380),"Satin")
	blob("#EE8FA6",v3(0,.090,-.040),v3(.190,.045,.230),"Velvet")
	for i in 5:blob("#FFFDF8",v3((i-2)*.042,.088,.080),Vector3.ONE*.034,"Fluff")
	cord(c("#FFF6E8","Velvet"),smooth([v3(-.066,.100,.200),v3(-.040,.150,.110),v3(0,.160,.070),v3(.040,.150,.110),v3(.066,.100,.200)]),.008)
	emb("star",v3(0,.095,-.205),.070,Vector3(0,180,0))
	flat("heart","#FFFDF8",X(v3(0,.114,-.050),Vector3(-90,0,0)),Vector2(.070,.070),.008,"Satin")
func g_snowpine()->void:
	tube("#A9775A",V,.030,.080,"Satin")
	for i in 4:
		var r:=.170-.036*i
		var y:=.060+i*.092
		lathe(["#6DB594","#7CC6A4"][i%2],[0,y,r,y,r*.90,y+.024,r*.34,y+.118,0,y+.122],"Fluff",9,.07)
		circle(9,r*.93,y+.016,func(j,p,a):blob("#FFFFFF",v3(p.x,y+.022,p.z),v3(.060-.008*i,.026,.050-.008*i),"Fluff"))
	blob("#FFFFFF",v3(0,.440),v3(.070,.050,.070),"Fluff")
	emb("star",v3(0,.480,0),.080)
	smile(v3(0,.112,.142),.090)
	for i in 9:blob(SWEET[i%4],v3(sin(i*2.4)*(.130-.010*i),.120+.032*i,cos(i*2.4)*(.130-.010*i)),Vector3.ONE*.024,"Shiny")
func g_raceflag()->void:
	var hex:="#EE5F7C" if word()=="0" else "#5E8FE0"
	dome("#FFFFFF",V,.055,.036,"Fluff")
	for i in 8:tube([hex,"#FFFDF8"][i%2],v3(0,.02+i*.050),.013,.051,"Candy")
	sheet(c(hex,"Satin"),range(7).map(func(i):return PackedVector3Array(range(9).map(func(j):return v3(j*.024,.410-i*.026*(1.-.05*j),sin(j*.9)*.014)))))
	sheet(c(hex,"Satin"),range(7).map(func(i):return PackedVector3Array(range(9).map(func(j):return v3((8-j)*.024,.410-i*.026*(1.-.05*(8-j)),sin((8-j)*.9)*.014-.002)))))
	flat("star","#FFF3D8",X(v3(.090,.342,.016)),Vector2(.080,.080),.010,"Satin")
	blob("#F6CF6B",v3(0,.430),Vector3.ONE*.042,"Shiny")
func g_snowman()->void:
	blob("#FFFFFF",v3(0,.080),v3(.190,.170,.180),"Fluff")
	blob("#FFFFFF",v3(0,.205),v3(.150,.140,.145),"Fluff")
	smile(v3(0,.210,.070),.082)
	put(X(v3(0,.204,.074),Vector3(90,0,0)),func():lathe("#FF9A3D",[0,0,.013,0,.008,.030,0,.052],"Satin"))
	cord(c("#EE5F7C","Velvet"),ring(.062,30).map(func(q):return q+v3(0,.148)),.020,true)
	blob("#EE5F7C",v3(.044,.112,.076),v3(.030,.072,.020),"Velvet",Vector3(-14,0,12))
	for i in 3:blob(SWEET[i],v3(0,.110-i*.030,.086+.003*i),Vector3.ONE*.018,"Shiny")
	for k in [-1.,1.]:
		cord(c("#8A5A3C"),smooth([v3(k*.080,.100,.010),v3(k*.120,.125,.016),v3(k*.142,.160,.018)]),.006)
		blob("#9ED9B4",v3(k*.146,.168,.018),Vector3.ONE*.036,"Fluff")
		blob("#F7B4CB",v3(k*.062,.215,.008),v3(.040,.050,.050),"Fluff")
	cord(c("#F7B4CB","Satin"),range(13).map(func(i):return v3(cos(PI*i/12.)*.074,.215+sin(PI*i/12.)*.070,.004)),.008)
	leafs(v3(.0,.272,0),2,.045)
func g_teaboat()->void:
	var n:=int(word())
	var hex:String=["#FFF1EC","#FFF3C9","#DDF3E6"][n]
	var dark:String=["#EE8FA6","#F2B33D","#6DB594"][n]
	put(X(V,V),func():
		lathe(hex,[0,.022,.075,.024,.116,.056,.132,.100,.124,.104],"Candy")
		cord(c(dark,"Shiny"),ring(.130,40).map(func(q):return q+v3(0,.102)),.006,true)
		circle(9,.118,.060,func(i,p,a):
			if i%3!=0:blossom(c(dark),c("#F6CF6B"),X(v3(p.x,.062,p.z),Vector3(18,rad_to_deg(a),0)),.036))
		lathe(dark,[.070,.004,.150,.012,.165,.022,.150,.020,.070,.012],"Shiny",10,.04)
		lathe("#C98A5A",[0,.066,.108,.070,0,.070],"Shiny"))
	smile(v3(0,.064,.122),.074)
	cord(c(hex,"Shiny"),smooth([v3(0,.090,-.122),v3(0,.098,-.172),v3(0,.052,-.176),v3(0,.036,-.104)]),.012)
	cord(c("#D9A066"),[v3(.078,.070,-.040),v3(.078,.290,-.040)],.007)
	sheet(c("#FFFDF8","Satin"),range(9).map(func(i):return PackedVector3Array(range(7).map(func(j):return v3(.074-j*.022*(1.-i/9.),.110+i*.021,-.040-sin(PI*j/6.)*.026)))))
	flat("heart" if n==0 else "star" if n==1 else "flower",dark,X(v3(.030,.160,-.030)),Vector2(.052,.052),.008,"Satin")
	flat("drop",dark,X(v3(.050,.292,-.040),Vector3(0,0,80)),Vector2(.040,.056),.008,"Satin")
func g_buoyring()->void:
	for i in 12:
		var a:=TAU*i/12.
		cord(c(["#EE5F7C","#FFFDF8"][i%2],"Shiny"),range(4).map(func(j):return v3(sin(a+j*TAU/36.)*.145,.024,cos(a+j*TAU/36.)*.145)),.026)
	for i in 6:
		var a:=TAU*(i+.5)/6.
		blob("#F6CF6B",v3(sin(a)*.145,.056,cos(a)*.145),Vector3.ONE*.026,"Gold")
	for k in [-1.,1.]:
		tube("#FFFDF8",v3(k*.145,.030),.007,.110,"Candy")
		emb("heart",v3(k*.145,.160),.060)
func g_lilypad()->void:
	sheet(c("#6FBF74","Satin"),range(5).map(func(i):return PackedVector3Array(range(33).map(func(j):
		var a=.22+j*(TAU-.44)/32.
		var r=.150*i/4.
		return v3(sin(a)*r,.006+.018*pow(i/4.,3.)+.003*sin(a*9.)*i/4.,cos(a)*r)))))
	for j in 7:
		var a:=.5+j*(TAU-1.)/6.
		cord(c("#4E9A62"),[v3(0,.010),v3(sin(a)*.075,.012,cos(a)*.075),v3(sin(a)*.125,.020,cos(a)*.125)],.003)
	for r in 2:
		for i in 7-r*2:petal(c(["#F9C4D4","#FFE3EC"][r],"Satin"),X(v3(0,.016,0),Vector3(-50+r*32,i*360./(7-r*2),0)),.044,.088-.016*r,.4)
	blob("#F6CF6B",v3(0,.040),v3(.030,.026,.030),"Fluff")
	smile(v3(0,.022,.112),.055)
func g_hurdle()->void:
	for e in [[-.15,.060,0,.13],[-.05,.066,.01,.14],[.06,.064,0,.14],[.155,.058,0,.12],[-.10,.125,0,.11],[.0,.135,.005,.12],[.11,.122,0,.11]]:blob("#7FC98B",v3(e[0],e[1],e[2]),v3(e[3],e[3]*.92,.100),"Fluff")
	for i in 15:
		var q:=v3(sin(i*2.4)*.185,.040+.0095*i,.050)
		if absf(q.x)>.045 or q.y>.11:blossom(c(SWEET[[0,1,3][i%3]]),c("#FFF3D8"),X(q,Vector3(-12,sin(i*2.4)*26.,i*30.)),.036)
	smile(v3(0,.076,.076),.080)
	for k in [-1.,1.]:tube("#FFFDF8",v3(k*.215,0,0),.014,.140,"Candy")
	for k in [-1.,1.]:blob("#F6CF6B",v3(k*.215,.150),Vector3.ONE*.036,"Shiny")
func g_lowsign()->void:
	for k in [-1.,1.]:
		for i in 8:tube(["#FFFDF8","#8FB2F0"][i%2],v3(k*.190,i*.036),.014,.037,"Candy")
		blob("#F6CF6B",v3(k*.190,.300),Vector3.ONE*.040,"Shiny")
	box("#FFF1D6",v3(0,.225,0),Vector3(.370,.110,.026),"Satin")
	cord(c("#F28BA6","Candy"),[v3(-.185,.172,.010),v3(.185,.172,.010)],.009)
	cord(c("#F28BA6","Candy"),[v3(-.185,.280,.010),v3(.185,.280,.010)],.009)
	smile(v3(0,.232,.018),.090)
	for k in [-1.,1.]:flat("star","#F6C445",X(v3(k*.120,.226,.014)),Vector2(.060,.060),.010,"Candy")
	for i in 7:flat("scallop",SWEET[i%4],X(v3((i-3)*.050,.156,.0)),Vector2(.048,.044),.010,"Satin")
	for i in 3:rose(c("#EE5F7C","Satin"),X(v3((i-1)*.036,.296,.006),Vector3(-30,0,0)),.040)
func g_jamjar()->void:
	lathe("#E9486A",[0,.006,.080,.008,.096,.024,.098,.150,.084,.176,0,.176],"Candy")
	lathe("#FBD9E2",[.078,.170,.082,.196,.080,.200,.072,.172],"Shiny")
	sheet(c("#FFF6E8","Satin"),range(5).map(func(i):return ring([0.,.074,.090,.108,.124][i],48).map(func(q):
		var a:=atan2(q.x,q.z)
		return q+v3(0,[.226,.222,.206,.184,.168][i]+(.010*sin(a*12.) if i>2 else 0.)))))
	for i in 18:
		var a:=TAU*i/18.
		blob("#EE5F7C",v3(sin(a)*(.050+.040*(i%2)),.226-.022*(i%2),cos(a)*(.050+.040*(i%2))),v3(.016,.008,.016),"Satin")
	cord(c("#9ED9B4","Satin"),ring(.088,32).map(func(q):return q+v3(0,.190)),.007,true)
	bow(c("#9ED9B4","Satin"),X(v3(0,.190,.092)),.070)
	flat("scallop","#FFFDF8",X(v3(0,.092,.092)),Vector2(.118,.100),.012,"Satin")
	smile(v3(0,.094,.104),.080)
	straw_berry(v3(0,.246,0),.050)

# --- party games ------------------------------------------------------------------------
func g_dancestage()->void:
	slab("#EE9FB8",.92,.74,.012,"Satin")
	fence(.46,.37,.010,"#FFFDF8","#F28BA6")
	for i in 7:
		for j in 6:
			if (i+j)%2==0:flat_("#F7BACB",v3((i-3)*.122,.0065,(j-2.5)*.114),Vector2(.116,.108),.0015,"Satin")
	for k in [-1.,1.]: # curtains drawn aside
		for i in 5:cord(c(["#EE5F7C","#F28BA6"][i%2],"Velvet"),smooth([v3(k*(.44-i*.036),.330,-.355),v3(k*(.44-i*.030),.200,-.345),v3(k*(.445-i*.014),.120,-.340),v3(k*(.45-i*.026),.012,-.335)]),.021)
		cord(c("#F6CF6B","Gold"),smooth([v3(k*.460,.130,-.335),v3(k*.410,.112,-.305),v3(k*.360,.130,-.335)]),.007)
	for i in 9:blob(["#EE5F7C","#F28BA6"][i%2],v3((i-4)*.106,.318+.012*absf(i-4)*.4,-.345),v3(.125,.080,.040),"Velvet")
	cord(c("#F6CF6B","Gold"),[v3(-.47,.350,-.350),v3(.47,.350,-.350)],.010)
	emb("star",v3(0,.352,-.325),.090)
	for i in 11:blob(["#FFF3B8","#FFD0DC"][i%2],v3((i-5)*.084,.022,.366),Vector3.ONE*.022,"Glow")
func g_dancepad()->void:
	var n:=int(word())
	lathe(SWEET[n],[0,0,.140,0,.148,.010,.138,.020,.126,.021],"Candy",12,.03)
	lathe("#FFFDF8",[.128,.020,.120,.024,0,.024],"Candy")
	for i in 6:petal(c(SWEET[n],"Satin"),X(v3(0,.022,0),Vector3(-84,i*60.,0)),.108,.124,.06)
	for i in 6:petal(c(Color(SWEET[n]).lightened(.35).to_html(false).insert(0,"#"),"Satin"),X(v3(0,.028,0),Vector3(-80,i*60.+30.,0)),.070,.090,.06)
	blob("#FFF3C9",v3(0,.036),v3(.085,.034,.085),"Velvet")
	put(X(v3(0,.054,.002),Vector3(-62,0,0)),func():smile(V,.066))
func g_notepetal()->void:
	var n:=int(word())
	for i in 5:petal(c(SWEET[n],"Satin"),X(V,Vector3(-66,i*72.,0)),.120,.140,.15)
	blob("#FFF6D8",v3(0,.030),v3(.090,.066,.090),"Glow")
	cord(c("#FFFFFF","Shiny"),[v3(.012,.050,.020),v3(.012,.140,.020),v3(.048,.120,.020)],.008)
	blob("#FFFFFF",v3(-.006,.052,.020),v3(.040,.028,.028),"Shiny")
func g_snowwall()->void:
	var big:=word()=="1"
	for r in 3:
		for i in 6-r%2:
			var x:=(i-(2.5 if r%2==0 else 2.))*.080
			box(["#B4DAF2","#9CCBEA","#C9E6F6"][(i+r)%3],v3(x,.034+r*.060,0),Vector3(.082,.062,.075),"Fluff")
	for k in [-1.,1.]:
		if big:tube("#C9E8F8",v3(k*.225,0),.028,.200,"Shiny",.016)
		blob("#FFFFFF",v3(k*.225,.210 if big else .180),Vector3.ONE*.055,"Fluff")
	for i in 5:blob("#FFFFFF",v3((i-2)*.088,.188,0),v3(.080,.040,.080),"Fluff")
	if big:
		smile(v3(0,.108,.040),.110)
		for k in [-1.,1.]:flat("heart","#F28BA6",X(v3(k*.140,.100,.038)),Vector2(.060,.060),.010,"Satin")
		for i in 7:flat("drop",SWEET[i%4],X(v3((i-3)*.060,.160,.040),Vector3(0,0,180)),Vector2(.040,.050),.008,"Satin")
	else:snowflake(c("#9BCFEF","Shiny"),X(v3(0,.100,.040)),.090)
func g_fishreel()->void:
	lathe("#F6CF6B",[0,0,.100,0,.108,.012,.096,.024,0,.024],"Gold")
	lathe("#FFFDF8",[0,.024,.060,.024,.060,.062,0,.062],"Shiny")
	for i in 5:cord(c("#9BCFEF","Shiny"),ring(.063,28).map(func(q):return q+v3(0,.029+i*.007)),.0045,true)
	lathe("#F28BA6",[0,.060,.090,.060,.096,.072,.086,.082,0,.084],"Candy",8,.05)
	cord(c("#F6CF6B","Gold"),[v3(0,.090),v3(.104,.094,.0)],.011)
	tube("#EE5F7C",v3(.104,.092),.017,.062,"Candy")
	blob("#FFFDF8",v3(.104,.160),Vector3.ONE*.036,"Shiny")
	put(X(v3(-.020,.086,.010),Vector3(-70,0,0)),func():smile(V,.075))
	flat("heart","#FFFDF8",X(v3(-.018,.086,-.040),Vector3(-90,0,0)),Vector2(.036,.036),.006,"Candy")
func g_partybox()->void:
	lathe("#F9D3DF",[0,0,.150,0,.156,.014,.146,.030,.140,.110,.150,.122,0,.124],"Candy",12,.02)
	circle(12,.146,.066,func(i,p,a):
		if i%2:flat("heart","#EE5F7C",X(v3(p.x,.068,p.z),Vector3(0,rad_to_deg(a),0)),Vector2(.036,.036),.008,"Candy")
		else:blob("#F6CF6B",v3(p.x,.068,p.z),Vector3.ONE*.022,"Gold"))
	cord(c("#F6CF6B","Gold"),ring(.150,44).map(func(q):return q+v3(0,.124)),.007,true)
	tube("#F6CF6B",v3(0,.120),.012,.230,"Gold")
	for i in 4:
		put(X(V,Vector3(0,i*90.,0)),func():
			tube("#FFFDF8",v3(0,.124,.100),.006,.160,"Candy")
			blob(SWEET[i],v3(0,.190,.100),v3(.050,.058,.080),"Satin")
			blob(SWEET[i],v3(0,.226,.132),v3(.042,.046,.050),"Satin")
			for k in [-1.,1.]:blob(SWEET[i],v3(k*.012,.256,.126),v3(.012,.034,.012),"Satin")
			smile(v3(0,.228,.154),.028))
	lathe("#EE8FA6",[0,.290,.150,.284,.156,.290,.110,.328,.040,.372,0,.380],"Satin",8,.08)
	for i in 8:blob("#FFFDF8",v3(sin(TAU*i/8.)*.150,.284,cos(TAU*i/8.)*.150),Vector3.ONE*.028,"Shiny")
	emb("star",v3(0,.405,0),.070)
func g_tinychair()->void:
	var n:=int(word())
	for x in [-1.,1.]:
		for z in [-1.,1.]:
			tube("#FFF1D6",v3(x*.062,0,z*.056),.011,.100,"Candy",.014)
			blob("#F6CF6B",v3(x*.062,.008,z*.056),Vector3.ONE*.028,"Gold")
	blob(SWEET[n],v3(0,.112),v3(.185,.052,.170),"Velvet")
	for i in 16:blob("#FFFDF8",v3(sin(TAU*i/16.)*.088,.102,cos(TAU*i/16.)*.080),Vector3.ONE*.018,"Satin")
	for k in [-1.,1.]:cord(c("#FFF1D6","Candy"),smooth([v3(k*.066,.110,-.066),v3(k*.078,.180,-.078),v3(k*.050,.232,-.086)]),.012)
	flat(["heart","star","flower","cloud"][n],SWEET[n],X(v3(0,.200,-.082),Vector3(-6,0,0)),Vector2(.150,.140),.030,"Velvet")
	flat(["heart","star","flower","cloud"][n],Color(SWEET[n]).lightened(.4).to_html(false).insert(0,"#"),X(v3(0,.200,-.056),Vector3(-6,0,0)),Vector2(.095,.088),.014,"Velvet")
	put(X(v3(0,.200,-.040),Vector3(-6,0,0)),func():smile(V,.055))
func g_digbeach()->void:
	slab("#DDB273",.84,.56,.018,"Satin")
	cord(c("#FFF6E8","Candy"),[v3(-.415,.022,-.272),v3(.415,.022,-.272),v3(.415,.022,.272),v3(-.415,.022,.272)],.012,true)
	for i in 34:
		var t:=i/34.*4.
		var s:=fposmod(t,1.)*2.-1.
		var q:Vector3=[v3(s*.40,.034,-.272),v3(.415,.034,s*.26),v3(-s*.40,.034,.272),v3(-.415,.034,-s*.26)][int(t)]
		match i%4:
			0:put(X(q,Vector3(-60,i*40.,0)),func():
				for k in 5:cord(c(["#F7B4CB","#FFE3EC"][k%2],"Shiny"),[V,v3((k-2)*.0085,.030-absf(k-2)*.003,.004)],.0055))
			1:flat("star","#FF9F6B",X(q,Vector3(-90,i*30.,0)),Vector2(.042,.042),.010,"Fluff")
			2:blob("#DCEFF5",q,v3(.030,.018,.026),"Shiny")
			3:blob("#C9B0EE",q,v3(.022,.016,.022),"Shiny")
	put(X(v3(-.455,.0,-.20)),func(): # a parasol in the corner
		tube("#FFFDF8",V,.006,.200,"Candy")
		lathe("#EE8FA6",[.110,.170,.114,.174,.080,.208,.034,.228,0,.232],"Satin",8,.06)
		blob("#F6CF6B",v3(0,.236),Vector3.ONE*.020,"Gold"))
func g_sandtile()->void:
	blob("#EFC98A",v3(0,.018),v3(.200,.060,.200),"Fluff")
	box("#E6BC7A",v3(0,.012,0),Vector3(.196,.026,.196),"Fluff")
	for i in 4:cord(c("#D3A566"),smooth(range(6).map(func(j):return v3((j-2.5)*.030,.046-.0012*(j-2.5)*(j-2.5)-.004*absf(i-1.5),(i-1.5)*.036+sin(j*1.2)*.006))),.0032)
	blob("#FFF6E8",v3(.060,.040,.056),v3(.022,.012,.018),"Shiny")
	blob("#F7B4CB",v3(-.062,.040,-.050),v3(.018,.012,.016),"Shiny")
func g_beachstone()->void:
	blob("#B9B4C9",v3(0,.050),v3(.170,.120,.140),"Satin")
	blob("#CFCADB",v3(-.040,.080,.010),v3(.090,.070,.080),"Satin")
	smile(v3(.010,.056,.068),.075)
	blob("#8FCB8A",v3(.030,.104,-.010),v3(.090,.026,.070),"Fluff")
	daisy(c("#FFFFFF"),c("#F6CF6B"),X(v3(.040,.122,.004),Vector3(-60,0,0)),.050)
func g_digshovel()->void:
	cord(c("#F6CF6B","Candy"),[v3(0,.120,0),v3(0,.360,0)],.016)
	cord(c("#EE5F7C","Candy"),smooth([v3(-.050,.400),v3(-.046,.440),v3(0,.456),v3(.046,.440),v3(.050,.400),v3(0,.366)]),.014,true)
	sheet(c("#EE5F7C","Candy"),range(9).map(func(i):return PackedVector3Array(range(9).map(func(j):
		var t=i/8.
		var w_:=.072*sqrt(maxf(.02,1.-pow(maxf(0.,t-.35)/.66,2.)))
		return v3((j-4)/4.*w_,.150-t*.150,.020*pow((j-4)/4.,2.)-.010)))))
	sheet(c("#F28BA6","Candy"),range(9).map(func(i):return PackedVector3Array(range(9).map(func(j):
		var t=i/8.
		var w_:=.072*sqrt(maxf(.02,1.-pow(maxf(0.,t-.35)/.66,2.)))
		return v3((4-j)/4.*w_,.150-t*.150,.020*pow((4-j)/4.,2.)-.018)))))
	smile(v3(0,.082,-.004),.070)
	bow(c("#9BCFEF","Satin"),X(v3(0,.190,.018)),.080)

# --- fifteen more plush friends -------------------------------------------------------------
func h_mochibunny(h:String)->void:
	friend(h,{"ear":"long","belly":"#FFF3F6","fat":1.2})
	for k in [-1.,1.]:petal(c("#8DBE7C","Satin"),X(v3(k*.092,.030,.030),Vector3(-6,k*50,-k*10)),.105,.140,.12)
	blob("#F28BA6",v3(0,.118,.082),v3(.050,.036,.020),"Shiny")
	for i in 3:blossom(c("#F9B4C8"),c("#F6CF6B"),X(v3(.060+.020*i,.268-.022*i,.052),Vector3(-30,30,i*20.)),.036)
func h_ramencat(h:String)->void:
	put(X(V),func():lathe("#E0596F",[0,0,.060,0,.066,.016,.130,.092,.136,.104,.124,.100,0,.070],"Shiny"))
	circle(12,.112,.066,func(i,p,a):flat("square","#FFF6E8",X(v3(p.x,.066,p.z),Vector3(35,rad_to_deg(a),0)),Vector2(.026,.026),.004,"Satin"))
	for i in 9:
		var a:=TAU*i/9.
		cord(c("#FFE3A0","Satin"),range(18).map(func(j):return v3(sin(a)*.070+sin(j*.35+i)*.030,.104+.004*sin(j),cos(a)*.070+cos(j*.35+i)*.030)),.0065)
	blob(h,v3(0,.200,-.004),v3(.190,.160,.165),"Fluff")
	for k in [-1.,1.]:
		put(X(v3(k*.060,.258,-.006),Vector3(0,0,-k*22)),func():
			lathe(h,[0,0,.036,0,.026,.028,.008,.060,0,.063],"Fluff")
			pad(c("#F9B4C4","Satin"),"drop",X(v3(0,.026,.024),Vector3(-16,0,0)),Vector2(.024,.036),.005))
		blob(h,v3(k*.070,.124,.098),v3(.052,.040,.050),"Fluff")
	smile(v3(0,.198,.080),.092)
	put(X(v3(.094,.120,.048),Vector3(-50,30,0)),func():
		blob("#FFFDF8",V,v3(.066,.050,.030),"Shiny")
		blob("#FFB347",v3(0,0,.012),v3(.032,.030,.018),"Shiny"))
	flat("flower","#FFFDF8",X(v3(-.092,.122,.058),Vector3(-40,-25,0)),Vector2(.056,.056),.010,"Satin")
	cord(c("#F28BA6","Satin"),range(14).map(func(i):return v3(-.092+sin(i*.6)*.0012*i,.128+cos(i*.6)*.0010*i,.066)),.003)
	for k in [0,1]:cord(c("#B9704A","Candy"),[v3(.060+.018*k,.100,-.070),v3(.110+.022*k,.270,-.110)],.006)
	for i in 5:blob("#7CC68A",v3(sin(i*2.)*.052,.114,.092-.006*i),v3(.018,.008,.018),"Satin")
func h_honeybear(h:String)->void:
	friend(h,{"belly":"#FFE9C0"})
	put(X(v3(0,.060,.112),V,.82),func():
		lathe("#D98A4E",[0,0,.046,0,.062,.030,.060,.066,.048,.084,.054,.092,.040,.092,0,.086],"Shiny")
		flat("heart","#FFF3D8",X(v3(0,.040,.060)),Vector2(.050,.046),.006,"Satin"))
	for i in 7:cord(c("#FFC23D","Shiny"),smooth([v3((i-3)*.022,.284-.0016*(i-3)*(i-3),.040),v3((i-3)*.027,.262,.078),v3((i-3)*.028,.238-.012*(i%3),.090)]),.012)
	blob("#FFC23D",v3(0,.286,.004),v3(.150,.030,.130),"Shiny")
	blob("#6A4A3A",v3(0,.200,.098),v3(.026,.018,.014),"Shiny")
	put(X(v3(.050,.310,.0),Vector3(0,-30,14)),func():
		for i in 3:blob(["#FFD23F","#6A4A3A","#FFD23F"][i],v3(0,0,(i-1)*.012),v3(.028,.028,.016),"Fluff")
		for k in [-1.,1.]:petal(c("#EAF6FF","Satin"),X(v3(0,.012,0),Vector3(-30,k*70,0)),.022,.034,.2))
func h_macaronmouse(h:String)->void:
	friend(h,{"ear":"none","belly":"#FFF6E8","nose":"#EE7F92"})
	for k in [-1.,1.]:
		put(X(v3(k*.098,.290,-.004),Vector3(90,0,-k*20)),func():
			for s in [-1.,1.]:blob(["#F7A3B8","#9ED9B4"][int(k>0)],v3(0,s*.013),v3(.112,.026,.112),"Satin")
			blob("#FFFDF8",V,v3(.100,.016,.100),"Candy")
			for i in 14:blob(["#F7A3B8","#9ED9B4"][int(k>0)],v3(sin(TAU*i/14.)*.051,.008,cos(TAU*i/14.)*.051),Vector3.ONE*.013,"Satin"))
	cord(c("#F9B4C4","Satin"),smooth([v3(0,.040,-.080),v3(.060,.036,-.130),v3(.120,.080,-.120),v3(.120,.140,-.100)]),.009)
	for k in [-1.,1.]:for i in 2:cord(c("#8A6A74"),[v3(k*.050,.196-.012*i,.088),v3(k*.092,.200-.020*i,.082)],.0018)
	bow(c("#C9B0EE","Satin"),X(v3(0,.134,.088)),.080)
func h_kiwibird(h:String)->void:
	blob(h,v3(0,.115,-.006),v3(.225,.210,.205),"Fluff")
	put(X(v3(0,.108,.082),Vector3(-6,0,0)),func():
		blob("#F1F6D2",V,v3(.165,.155,.050),"Satin")
		blob("#A5D05A",v3(0,0,.006),v3(.146,.136,.050),"Satin")
		blob("#F4F8DC",v3(0,0,.016),v3(.050,.046,.040),"Satin")
		for i in 14:blob("#4A3440",v3(sin(TAU*i/14.)*.043,cos(TAU*i/14.)*.040,.027),v3(.008,.014,.006),"Shiny",Vector3(0,0,-360.*i/14.)))
	blob(h,v3(0,.250,.010),v3(.150,.130,.135),"Fluff")
	smile(v3(0,.254,.072),.074)
	cord(c("#F2C98A","Satin"),smooth([v3(0,.246,.068),v3(0,.236,.120),v3(0,.206,.158)]),.012)
	for k in [-1.,1.]:
		blob(h,v3(k*.112,.120,.0),v3(.035,.095,.080),"Fluff",Vector3(0,0,k*16))
		for i in 3:blob("#F2B36B",v3(k*.058+(i-1)*.020,.010,.066+.010*absf(i-1)*-1.),v3(.020,.018,.054),"Satin",Vector3(0,(i-1)*18,0))
	for i in 3:cord(c("#6FAE62","Satin"),smooth([v3(0,.306,0),v3((i-1)*.016,.330,-.004),v3((i-1)*.036,.344,-.012)]),.006)
func h_blueberrybat(h:String)->void:
	friend(h,{"ear":"cat","inner":"#C9B0EE","belly":"#DDE4FF","fat":.95})
	for k in [-1.,1.]:
		for i in 3:petal(c(["#7E8FD8","#A3B0EE","#7E8FD8"][i],"Satin"),X(v3(k*.074,.140,-.052-.003*i),Vector3(0,k*16,-k*(52+30*i))),.098,.170-.018*i,.06)
		cord(c("#5D6CB8","Satin"),smooth([v3(k*.070,.140,-.050),v3(k*.140,.200,-.060),v3(k*.216,.214,-.064)]),.008)
	put(X(v3(0,.290,.004)),func():
		circle(6,.034,0,func(i,p,a):petal(c("#5D6CB8","Satin"),X(v3(p.x,-.006,p.z),Vector3(18,rad_to_deg(a),0)),.030,.044,.2)))
	for k in [-1.,1.]:put(X(v3(k*.020,.176,.092),Vector3(180,0,0)),func():lathe("#FFFFFF",[0,0,.006,0,0,.014],"Shiny"))
	for i in 3:blob("#5468C4",v3(-.050+.026*i,.062+.012*(i%2),.092),Vector3.ONE*.030,"Shiny")
func h_softllama(h:String)->void:
	blob(h,v3(0,.095,-.010),v3(.200,.160,.190),"Fluff")
	for i in 16:blob(h,v3(sin(i*2.4)*.084,.050+.0075*i,cos(i*2.4)*.076-.010),Vector3.ONE*.062,"Fluff")
	for i in 5:blob(h,v3(0,.170+i*.028,.030+.004*i),v3(.098-.004*i,.052,.092-.004*i),"Fluff")
	blob("#FFF6E8",v3(0,.312,.052),v3(.130,.118,.130),"Fluff")
	blob("#FFFDF8",v3(0,.294,.104),v3(.070,.050,.046),"Fluff")
	smile(v3(0,.318,.108),.080)
	blob("#F28BA6",v3(0,.302,.128),v3(.016,.011,.010),"Shiny")
	for k in [-1.,1.]:
		blob("#FFF6E8",v3(k*.050,.386,.030),v3(.026,.066,.022),"Fluff",Vector3(0,0,-k*10))
		blob("#F9B4C4",v3(k*.051,.386,.040),v3(.014,.044,.012),"Satin",Vector3(0,0,-k*10))
		blob("#E8D3C4",v3(k*.060,.022,.070),v3(.054,.044,.066),"Satin")
	for i in 3:lathe("#FFE3EC",[0,.360+i*.022,.050-.013*i,.362+i*.022,.044-.013*i,.386+i*.020,0,.392+i*.022],"Satin",8,.06)
	put(X(v3(0,.160,-.012)),func():
		sheet(c("#EE8FA6","Satin"),range(7).map(func(i):return PackedVector3Array(range(9).map(func(j):return v3(sin((j-4)*.36)*.112,.012*cos((j-4)*.36)-.040*pow((j-4)/4.,2.)+.010,(i-3)*.020))))))
	for i in 5:blob(SWEET[i%4],v3((i-2)*.030,.168-.004*(i-2)*(i-2),.092),Vector3.ONE*.020,"Fluff")
func h_croissantcrab(h:String)->void:
	for i in 7: # a croissant shell in seven rolls
		var x:=(i-3)*.046
		blob(["#E9AE62","#F0BF7C"][i%2],v3(x,.120-.0055*(i-3)*(i-3),-.016),v3(.064,.120-.008*absf(i-3),.140-.012*absf(i-3)),"Satin",Vector3(0,0,-(i-3)*9.))
	blob(h,v3(0,.075,.010),v3(.240,.110,.170),"Fluff")
	blob("#FFF1E0",v3(0,.064,.040),v3(.160,.075,.120),"Fluff")
	smile(v3(0,.090,.094),.090)
	for k in [-1.,1.]:
		cord(c(h,"Fluff"),smooth([v3(k*.110,.080,.040),v3(k*.156,.110,.070),v3(k*.150,.160,.084)]),.015)
		put(X(v3(k*.146,.190,.086),Vector3(0,0,k*10)),func():
			blob(h,V,v3(.080,.072,.045),"Fluff")
			for s in [-1.,1.]:blob(h,v3(s*.022,.040,0),v3(.034,.056,.034),"Fluff",Vector3(0,0,-s*14)))
		for i in 3:cord(c(h,"Fluff"),smooth([v3(k*.090,.050,-.030+.036*i),v3(k*(.140+.008*i),.046,-.030+.040*i),v3(k*(.156+.006*i),.010,-.026+.044*i)]),.012)
	for i in 6:blob("#FFFFFF",v3(sin(i*2.1)*.080,.180-.006*i,.020+.006*i),v3(.012,.006,.012),"Satin")
	bow(c("#F28BA6","Satin"),X(v3(.052,.188,.030),Vector3(-20,20,-14)),.070)
func h_pinegator(h:String)->void:
	friend(h,{"ear":"none","belly":"#FFF3B8","face":.232})
	blob(h,v3(0,.186,.104),v3(.130,.062,.110),"Fluff")
	blob("#FFF3B8",v3(0,.170,.100),v3(.118,.040,.100),"Fluff")
	for k in [-1.,1.]:
		blob("#4E8A5E",v3(k*.026,.214,.146),v3(.014,.010,.012),"Shiny")
		for i in 4:blob("#FFFFFF",v3(k*(.024+.0*i)+k*.010*i,.168,.150-.014*i),v3(.012,.016,.012),"Shiny")
	for r in 4: # pineapple scales down the back
		for i in 5:
			var a:=PI+(i-2+(r%2)*.5)*.42
			put(X(v3(sin(a)*(.076-.004*r),.050+r*.036,cos(a)*.072),Vector3(-10,rad_to_deg(a),0)),func():
				flat("square","#F6C445",X(V,Vector3(0,0,45)),Vector2(.038,.038),.014,"Satin")
				blob("#C98A3A",v3(0,0,.014),Vector3.ONE*.009,"Satin"))
	for r in 2:for i in 6:petal(c(["#5DAE72","#7CC68A"][r],"Satin"),X(v3(0,.280,-.010),Vector3(-36+22*r,i*60.+30.*r,0)),.034,.090+.018*r,.35)
	cord(c(h,"Fluff"),smooth([v3(0,.050,-.070),v3(.040,.034,-.130),v3(.100,.030,-.140)]),.024)
func h_teaphant(h:String)->void:
	friend(h,{"ear":"none","belly":"#FFFDF8","fat":1.15})
	for k in [-1.,1.]:
		blob(h,v3(k*.122,.210,-.006),v3(.110,.140,.034),"Fluff",Vector3(0,k*18,k*8))
		blob("#F9C4D4",v3(k*.124,.208,.010),v3(.076,.104,.022),"Satin",Vector3(0,k*18,k*8))
	cord(c(h,"Fluff"),smooth([v3(0,.190,.086),v3(0,.160,.140),v3(0,.172,.176),v3(0,.208,.182)]),.020)
	blob("#F6CF6B",v3(0,.214,.182),v3(.046,.016,.042),"Gold")
	lathe("#FFFDF8",[0,.274,.076,.272,.080,.278,.056,.300,0,.310],"Shiny")
	cord(c("#F28BA6","Shiny"),ring(.078,32).map(func(q):return q+v3(0,.277)),.005,true)
	blob("#F6CF6B",v3(0,.322),Vector3.ONE*.028,"Gold")
	for i in 5:blossom(c("#F28BA6"),c("#F6CF6B"),X(v3(sin(i*1.25)*.056,.294,cos(i*1.25)*.056),Vector3(-60,i*72.,0)),.026)
	cord(c("#F6CF6B","Gold"),smooth([v3(0,.120,-.074),v3(0,.140,-.130),v3(0,.080,-.146),v3(0,.044,-.076)]),.010)
func h_snowmoth(h:String)->void:
	for k in [-1.,1.]:
		for e in [[0,-62.,.150,.190],[1,-104.,.120,.140]]:
			petal(c(["#F7A9C0","#A9C4F2"][e[0]],"Velvet"),X(v3(k*.040,.150,-.050),Vector3(0,k*12,k*e[1])),e[2],e[3],.04)
			petal(c(["#FFE9A8","#DCCBF7"][e[0]],"Velvet"),X(v3(k*.060,.150,-.030),Vector3(0,k*12,k*e[1])),e[2]*.5,e[3]*.62,.04)
		blob("#EE8FA6",v3(k*.150,.216,-.030),v3(.030,.030,.012),"Shiny")
		cord(c("#C99A6A"),smooth([v3(k*.026,.282,.020),v3(k*.050,.330,.024),v3(k*.090,.350,.020)]),.005)
		for i in 6:for s in [-1.,1.]:cord(c("#E5C39A","Fluff"),[v3(k*(.036+.010*i),.306+.008*i,.022),v3(k*(.036+.010*i)+s*.010,.322+.008*i+s*k*.004,.024)],.0034)
	blob(h,v3(0,.090),v3(.130,.150,.125),"Fluff")
	for i in 3:cord(c("#F3DDC4","Fluff"),ring(.060-.004*i,24).map(func(q):return q+v3(0,.050+.030*i)),.012,true)
	for i in 14:blob("#FFFFFF",v3(sin(TAU*i/14.)*.066,.148+.008*(i%2),cos(TAU*i/14.)*.062),Vector3.ONE*.048,"Fluff")
	blob(h,v3(0,.222,.008),v3(.170,.145,.150),"Fluff")
	smile(v3(0,.222,.080),.092)
	for k in [-1.,1.]:blob("#F3DDC4",v3(k*.040,.022,.056),v3(.044,.036,.056),"Fluff")
func h_acornsquirrel(h:String)->void:
	friend(h,{"ear":"cat","nose":"#6A4A3A"})
	for i in 9: # the tail rolls over like a wave
		var t:=i/8.
		blob([h,"#F3C79A"][int(i>6)],v3(.030+.030*sin(t*3.),.060+.230*t,-.100-.050*sin(t*3.4)+.030*t),Vector3.ONE*(.080+.050*sin(t*2.8)),"Fluff")
	put(X(v3(0,.268,.0),Vector3(-6,0,0)),func():
		lathe("#A8704A",[0,-.004,.088,-.012,.094,.000,.070,.034,.030,.050,0,.052],"Satin")
		for r in 3:circle(12-r*3,.082-.022*r,.004+.016*r,func(i,p,a):blob("#8A5A3C",v3(p.x,.008+.016*r,p.z),v3(.022,.012,.020),"Satin"))
		cord(c("#6A4A3A"),smooth([v3(0,.050),v3(.006,.070),v3(.018,.078)]),.007))
	put(X(v3(0,.086,.104)),func():
		blob("#D99A5A",V,v3(.056,.066,.052),"Shiny")
		lathe("#A8704A",[0,.020,.032,.016,.030,.030,0,.044],"Satin"))
	for k in [-1.,1.]:blob("#FFF6E8",v3(k*.046,.180,.064),v3(.060,.052,.048),"Fluff")
func h_candyseahorse(h:String)->void:
	cord(c(h,"Fluff"),smooth([v3(0,.190,.010),v3(0,.120,-.012),v3(0,.060,.010),v3(0,.026,.060),v3(0,.040,.110),v3(0,.076,.104),v3(0,.074,.074)]),.034)
	for i in 6:cord(c("#FFFDF8","Satin"),ring(.037,20).map(func(q):return q+v3(0,.176-.024*i,.004-.010*sin(i*.6))),.006,true)
	blob("#FFF3D8",v3(0,.140,.026),v3(.070,.110,.060),"Fluff")
	blob(h,v3(0,.250,.016),v3(.160,.140,.145),"Fluff")
	cord(c(h,"Fluff"),[v3(0,.236,.080),v3(0,.230,.132)],.020)
	cord(c("#FFFDF8","Satin"),range(14).map(func(i):return v3(cos(TAU*i/14.)*.020,.230+sin(TAU*i/14.)*.020,.138)),.006,true)
	for k in [-1.,1.]:
		smile_eye(k)
		for i in 3:petal(c(["#F7A3B8","#FFD0DC","#F7A3B8"][i],"Satin"),X(v3(k*.044,.160,-.030),Vector3(0,k*30,-k*(50+28*i))),.036,.086,.2)
	for i in 5:petal(c(SWEET[i%4],"Satin"),X(v3(0,.312-.012*absf(i-2),.036-.030*i),Vector3(50-34*i,0,0)),.044,.062,.1)
	star(c("#F6CF6B","Gold"),X(v3(0,.312,.066)),.050)
func smile_eye(k:float)->void:
	blob("#5A3440",v3(k*.044,.262,.076),v3(.018,.024,.012),"Shiny")
	blob("#FFFFFF",v3(k*.041,.268,.082),Vector3.ONE*.007,"Shiny")
	blob("#F7A3B8",v3(k*.060,.240,.066),v3(.026,.016,.014),"Satin")
func h_flosspoodle(h:String)->void:
	friend(h,{"ear":"none","belly":"","nose":"#6A4A58"})
	for i in 14:blob(["#F7B4CB","#FBD0DE"][i%2],v3(sin(i*2.4)*.062,.268+.005*(i%5),cos(i*2.4)*.052-.010),Vector3.ONE*.066,"Fluff")
	for k in [-1.,1.]:
		for i in 5:blob(["#C9B0EE","#DCCFF2"][i%2],v3(k*(.104+.012*sin(i*2.)),.236-.026*i,.006+.010*cos(i*2.)),Vector3.ONE*(.050+.006*i),"Fluff")
		for i in 6:blob("#F7B4CB",v3(k*.062+sin(i*1.05)*.026,.044,.052+cos(i*1.05)*.022),Vector3.ONE*.038,"Fluff")
	for i in 14:blob(["#F7B4CB","#C9B0EE"][i%2],v3(sin(i*2.4)*.074,.074+.0055*i,cos(i*2.4)*.066),Vector3.ONE*.050,"Fluff")
	blob("#FFFDF8",v3(0,.184,.084),v3(.076,.048,.042),"Fluff")
	cord(c("#FFFDF8"),[v3(0,.060,-.070),v3(0,.120,-.120)],.009)
	blob("#9BCFEF",v3(0,.136,-.128),Vector3.ONE*.074,"Fluff")
	bow(c("#EE5F7C","Satin"),X(v3(.056,.300,.050),Vector3(-20,20,-16)),.080)
func h_mallowghost(h:String)->void:
	sheet(c(h,"Fluff"),range(11).map(func(i):
		var t=i/10.
		return ring(.004+.108*pow(sin(minf(1.,t*1.5)*PI*.5),.8)+.030*t*t,48).map(func(q):
			var a:=atan2(q.x,q.z)
			return q*(1.+.07*sin(a*6.)*t*t)+v3(0,.310-.292*pow(t,1.25)+.010*cos(a*6.)*t*t))))
	smile(v3(0,.196,.120),.110)
	for k in [-1.,1.]:
		blob(h,v3(k*.122,.150,.052),v3(.060,.050,.056),"Fluff",Vector3(0,0,k*30))
		blob("#8A5A42",v3(k*.050,.018,.060),v3(.068,.036,.082),"Shiny")
	lathe("#8A5A42",[0,.318,.052,.306,.074,.282,.066,.282,0,.300],"Shiny",7,.12)
	for i in 8:blob(SWEET[i%4],v3(sin(i*2.4)*.046,.312-.002*i,cos(i*2.4)*.046),v3(.014,.008,.008),"Shiny",Vector3(0,i*50.,20))
	put(X(v3(.120,.176,.086),Vector3(0,-20,-18)),func():
		cord(c("#C99A6A"),[v3(0,-.060),v3(0,.060)],.005)
		for i in 3:blob(["#F7B4CB","#FFFDF8","#9ED9B4"][i],v3(0,.030+.030*i),v3(.038,.032,.038),"Fluff"))
