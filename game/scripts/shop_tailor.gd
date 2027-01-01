extends "res://scripts/pet_tailor.gd"
## Everything sculpted for the heart shop. Keepsakes and trails are in metres,
## pet clothes in centimetres like the rest of the pet wardrobe.
const SNOW := "#FFFFFF"

func make(kind:String,id:String)->Node3D:
	if kind not in ["toy","trail","shop"] or kind=="toy" and "_" not in id:return super(kind,id)
	start({"Strawberry":"#EE4F68","Seeds":"#FFE39A","Leaves":"#6FAE62"})
	on("Stand")
	if kind=="trail":charm(id,Vector3(0,.02,0),.04)
	elif kind=="shop":gift_box()
	else:call("keep_"+id.get_slice("_",0),id.get_slice("_",1),Things.TOYS[id][1])
	finish()
	for m in piece.find_children("*","MeshInstance3D",true,false):m.layers=1
	return piece

func circle(n:int,r:float,y:float,go:Callable,from:=0.)->void:
	for i in n:
		var a:=TAU*(i+from)/n
		go.call(i,Vector3(sin(a)*r,y,cos(a)*r),rad_to_deg(a))

# A turned foot with a gold edge, padded hearts and pearls all round.
func pedestal(hex:String,r:float,h:float,shape:="heart")->void:
	lathe(hex,[0,0,r*.94,0,r,h*.10,r*.99,h*.26,r*.86,h*.42,r*.84,h*.62,r*.93,h*.80,r*.94,h*.94,r*.88,h,0,h],"Candy")
	cord(c("#EDC062","Gold"),ring(r*.985,60).map(func(p):return p+Vector3(0,h*.24,0)),.0032,true)
	cord(c("#EDC062","Gold"),ring(r*.925,60).map(func(p):return p+Vector3(0,h*.88,0)),.0026,true)
	circle(8,r*.86,h*.52,func(i,p,a):
		if i%2:blob("#FFF9F2",p,Vector3.ONE*h*.24,"Pearl")
		else:pad(c("#FFF6E8","Satin"),shape,X(p,Vector3(0,a,0)),Vector2(h*.46,h*.46),.005))

# --- snow globes ---------------------------------------------------------------
const SCENES := {
	"whale":[[["whale",0,.034,0,.092,0],["shell",-.040,.012,.034,.030,-20],["starfish",.036,.010,.040,.028,20],["drop",.0,.088,-.01,.022,0]],"#9BDDE8","#F3DDB3"],
	"bunny":[[["bunny",-.012,.040,.004,.082,10],["daisy",.044,.018,.026,.030,0],["toadstool",-.050,.018,-.012,.036,0],["butterfly",.036,.074,.004,.030,20]],"#A5DD9A","#A5DD9A"],
	"rocket":[[["rocket",0,.050,0,.090,-14],["planet",-.044,.074,-.018,.036,0],["star",.044,.030,.016,.026,14],["crescent",.040,.080,-.014,.030,0]],"#5C61B8","#D7D3F2"],
	"penguin":[[["penguin",-.016,.036,.010,.074,8],["mitten",.040,.016,.032,.028,-10],["snowflake",.034,.078,-.004,.030,0]],"#DDF1FF","#FFFFFF"],
	"frog":[[["frog",.008,.032,.0,.066,0],["lotus",-.040,.014,.030,.036,0],["lotus",.046,.012,.026,.026,40],["bee",-.030,.080,.004,.028,-20]],"#8FD6CF","#8FD6CF"],
	"cat":[[["cat",0,.036,.0,.078,0],["pumpkin",.046,.014,.022,.030,0],["fishbone",-.042,.012,.038,.028,30],["heart",.0,.092,-.004,.022,0]],"#F9C4CF","#FFE9D8"],
	"rainbow":[[["rainbow",0,.054,-.012,.104,0],["cloud",-.044,.022,.018,.040,0],["cloud",.044,.022,.014,.040,0],["heart",0,.024,.036,.028,0]],"#CFE4FA","#E9F6FF"],
	"honey":[[["bear",-.014,.038,0,.080,8],["honeypot",.040,.020,.024,.040,0],["bee",.026,.082,.0,.028,20],["daisy",-.044,.012,.036,.024,0]],"#FFD98A","#C9DE8F"]}
func keep_globe(id:String,hex:String)->void:
	pedestal(hex,.088,.052,["star","heart","flower"][SCENES.keys().find(id)%3])
	var mid:=Vector3(0,.130,0)
	# A little hill to stand on, snow drifts at its rim.
	lathe(SCENES[id][2],[0,.070,.036,.070,.060,.064,.072,.056,.070,.050,0,.050],"Fluff")
	circle(9,.062,.060,func(i,p,_a):blob(SNOW,p,Vector3(.026,.014+.005*(i%3),.022),"Fluff"),.3)
	for s in SCENES[id][0]:charm(s[0],Vector3(s[1],s[2]+.066,s[3]),s[4],Vector3(0,s[5],0))
	for i in 16:
		var a:=i*2.4
		var y:=-.5+1.35*fmod(i*.618,1.)
		var r:=sqrt(maxf(.05,.72-y*y))*.074
		blob(SNOW,mid+Vector3(sin(a)*r,y*.066,cos(a)*r-.006),Vector3.ONE*(.0045+.002*(i%3)),"Glow")
	ball(c("#E6F4FF","Glass"),mid,Vector3.ONE*.176,20)
	cloth["Glass #E6F4FF"].albedo_color.a=.20
	blob(SNOW,mid+Vector3(-.046,.046,.054),Vector3(.024,.036,.006),"Glow",Vector3(-32,-38,28))
	blob(SNOW,mid+Vector3(-.058,.014,.062),Vector3(.009,.013,.004),"Glow",Vector3(-10,-42,14))
	bow(c("#F28BA6","Satin"),X(Vector3(0,.056,.084),Vector3(-14,0,0)),.034,c("#EDC062","Gold"))

# --- night lights ----------------------------------------------------------------
func keep_lamp(id:String,hex:String)->void:
	match id:
		"moon":
			for s in [[-.050,.028,.086],[.0,.034,.104],[.052,.026,.082]]:blob("#FFFFFF",Vector3(s[0],s[1],0),Vector3(s[2],s[2]*.74,s[2]*.86),"Fluff")
			moon(c(hex,"Glow"),X(Vector3(0,.130,0),Vector3(0,0,12)),.150)
			smile(Vector3(-.022,.128,.030),.048)
			charm("star",Vector3(.050,.166,.010),.046,Vector3(0,0,14))
			cord(c("#EDC062","Gold"),smooth([Vector3(.030,.196,0),Vector3(.044,.200,.006),Vector3(.050,.186,.010)]),.0018)
		"jar":
			lathe("#F7B08A",[0,.170,.050,.170,.054,.176,.054,.196,.046,.202,0,.202],"Candy")
			circle(11,.054,.186,func(_i,p,a):petal(c("#FFF6E8","Satin"),X(p,Vector3(150,a,0)),.026,.030,.3))
			for i in 9:
				var a:=i*2.4
				star(c("#FFE27A","Glow"),X(Vector3(sin(a)*.034,.028+.015*i,cos(a)*.030),Vector3(20*sin(i),a*50.,i*31)),.030)
			lathe(hex,[0,.004,.062,.004,.072,.018,.074,.080,.070,.132,.050,.160,.048,.172],"Glass")
			cloth["Glass "+hex].albedo_color.a=.28
			cord(c("#C08A55"),ring(.052,40).map(func(p):return p+Vector3(0,.166,0)),.004,true)
			bow(c("#F28BA6","Satin"),X(Vector3(0,.164,.054)),.040)
			charm("heart",Vector3(0,.070,.076),.030)
		"toadstool":
			lathe("#FFF1DC",[0,0,.052,0,.056,.014,.040,.052,.036,.088,.0,.092],"Glow")
			lathe(hex,[0,.082,.066,.080,.096,.090,.092,.116,.066,.152,.030,.174,0,.180],"Glow")
			circle(14,.070,.083,func(_i,p,a):petal(c("#FFE3C2"),X(Vector3(p.x*.2,.086,p.z*.2),Vector3(84,a,0)),.022,.072,.06))
			for i in 9:
				var q:=[.0,.052,.084][0 if i==0 else (1 if i<4 else 2)] as float
				blob("#FFFDF8",Vector3(sin(i*2.1)*q,[.178,.157,.118][0 if i==0 else (1 if i<4 else 2)],cos(i*2.1)*q),Vector3(.030,.018,.030)*(1. if i%2 else .75),"Soft",Vector3(cos(i*2.1)*q*560,0,-sin(i*2.1)*q*560))
			smile(Vector3(0,.044,.044),.052)
			charm("snail",Vector3(.058,.020,.036),.044,Vector3(0,24,0))
			for k in 5:leaf(c("#7CC08A"),X(Vector3(sin(k*1.3)*.056,.0,cos(k*1.3)*.056),Vector3(-50,k*74.,0)),.036)
		"jelly":
			pedestal("#8186CE",.060,.030,"star")
			lathe(hex,[.050,.112,.074,.108,.086,.122,.080,.156,.052,.188,0,.198],"Glow",12,.03)
			for i in 9:
				var a:=TAU*i/9.
				var line:=[]
				for j in 7:line.append(Vector3(sin(a+j*.12)*(.056-.004*j),.112-.013*j,cos(a+j*.12)*(.056-.004*j))+Vector3(sin(j*1.5+i),0,cos(j*1.5+i))*.005)
				cord(c(["#F9C4E4","#C9E6FF"][i%2],"Glow"),smooth(line),.0034)
			for i in 3:cord(c("#FFFFFF","Glow"),smooth([Vector3((i-1)*.016,.116,0),Vector3((i-1)*.020+.006,.086,.004),Vector3((i-1)*.014,.060,0),Vector3((i-1)*.018+.004,.036,0)]),.0056)
			smile(Vector3(0,.140,.080),.060)
			charm("star",Vector3(.030,.186,.030),.026)
		"tulip":
			lathe("#F7C873",[0,0,.044,0,.056,.044,.062,.048,.060,.058,.050,.056,.046,.050,0,.050],"Candy")
			charm("heart",Vector3(0,.028,.054),.028,Vector3(-12,0,0))
			cord(c("#7CC08A","Shiny"),smooth([Vector3(0,.050,0),Vector3(.006,.080,0),Vector3(0,.112,0)]),.006)
			for k in [-1.,1.]:petal(c("#7CC08A","Satin"),X(Vector3(k*.004,.052,0),Vector3(8,k*30,-k*34)),.036,.096,.35,.6)
			for r in 2:
				for i in 5:petal(c(hex if r else "#FFD3DF","Glow"),X(Vector3(0,.108,0),Vector3(0,i*72.+r*36.,0))*X(Vector3(0,0,.004),Vector3(14+r*9,0,0)),.056,.086,-.45,.35)
			blob("#FFE58A",Vector3(0,.140,0),Vector3(.030,.052,.030),"Glow")
			charm("bee",Vector3(.066,.172,.020),.036,Vector3(0,-30,0))
		"ghost":
			charm("ghost",Vector3(0,.098,0),.176)
			lathe(hex,[.046,.0,.052,.004,.046,.012,0,.012],"Glow")
			charm("candy",Vector3(.066,.050,.052),.044,Vector3(0,0,30))
			bow(c("#C9B0EE","Satin"),X(Vector3(.040,.172,.036),Vector3(-20,20,-24)),.044)
		"lantern":
			pedestal("#A85A54",.056,.026,"flower")
			lathe(hex,[.036,.040,.070,.058,.082,.096,.070,.134,.036,.152],"Glow",10,.05)
			for y in [.036,.150]:lathe("#8A3E46",[0,y,.040,y,.042,y+.006,.040,y+.012,0,y+.012],"Shiny")
			circle(10,.080,.096,func(i,_p,a):cord(c("#C9464F"),smooth([Vector3(0,.150,.037),Vector3(0,.134,.071),Vector3(0,.096,.083),Vector3(0,.058,.071),Vector3(0,.040,.037)].map(func(q):return Basis(Vector3.UP,deg_to_rad(a+18))*q)),.0017))
			charm("goldfish",Vector3(0,.098,.082),.054)
			cord(c("#EDC062","Gold"),smooth([Vector3(-.030,.160,0),Vector3(-.026,.196,0),Vector3(.026,.196,0),Vector3(.030,.160,0)]),.0036)
			for i in 5:cord(c("#EDC062","Satin"),[Vector3((i-2)*.004,.0,.056),Vector3((i-2)*.006,-.0,.074)],.002)
		"cloud":
			for s in [[-.062,.126,.082],[0,.140,.116],[.064,.126,.080],[-.030,.158,.082],[.034,.156,.076]]:blob(hex,Vector3(s[0],s[1],0),Vector3(s[2],s[2]*.9,s[2]*.86),"Glow")
			smile(Vector3(0,.130,.058),.066)
			for i in 7:
				var x:=(i-3)*.021
				cord(c("#FFFFFF"),[Vector3(x,.100,0),Vector3(x,.074-.014*(i%3),0)],.0010)
				charm("drop",Vector3(x,.060-.014*(i%3),0),.024)
			pedestal("#8CC8EC",.050,.022,"star")
			cord(c("#EDC062","Gold"),smooth([Vector3(0,.020,-.030),Vector3(0,.080,-.046),Vector3(0,.130,-.024)]),.0050)

# --- music boxes -------------------------------------------------------------------
const TUNES := {"pony":["pony","hotair","stripes"],"bunny":["bunny","heart","mirror"],"bird":["bird","blossom","cage"],"teacup":["teacup","rose","stripes"],"duck":["duck","lotus","mirror"],"star":["star","crescent","cage"],"rose":["rose","butterfly","mirror"],"planet":["planet","rocket","cage"]}
func keep_tune(id:String,hex:String)->void:
	var t:Array=TUNES[id]
	pedestal(hex,.094,.060,["heart","star","flower"][TUNES.keys().find(id)%3])
	lathe("#FFF6E8",[0,.060,.078,.060,.080,.064,.076,.068,0,.068],"Satin")
	# The key at its side.
	cord(c("#EDC062","Gold"),[Vector3(.080,.030,0),Vector3(.106,.030,0)],.0040)
	for k in [-1.,1.]:cord(c("#EDC062","Gold"),range(18).map(func(j):return Vector3(.108,.030+k*.012+sin(TAU*j/18.)*.010,cos(TAU*j/18.)*.010)),.0026,true)
	match t[2]:
		"stripes":
			for i in 4:
				var a:=TAU*(i+.5)/4.
				cord(c("#EDC062","Gold"),[Vector3(sin(a)*.070,.066,cos(a)*.070),Vector3(sin(a)*.070,.168,cos(a)*.070)],.0030)
			circle(12,.0,.206,func(i,_p,a):petal(c([hex,"#FFF6E8"][i%2],"Satin"),X(Vector3(0,.208,0),Vector3(0,a,0))*X(V,Vector3(112,0,0)),.050,.096,.12))
			circle(12,.086,.166,func(i,p,_a):blob(["#FFE58A","#FFF9F2"][i%2],p,Vector3.ONE*.011,"Pearl"))
			charm("star",Vector3(0,.218,0),.034)
		"mirror":
			pad(c("#EDC062","Gold"),"scallop",X(Vector3(0,.138,-.062),Vector3(-6,0,0)),Vector2(.150,.156),.007,64)
			pad(c("#DDF0FA","Shiny"),"circle",X(Vector3(0,.138,-.055),Vector3(-6,0,0)),Vector2(.124,.130),.004,48)
			circle(3,.0,.0,func(i,_p,_a):charm(t[1],Vector3((i-1)*.052,.214-.012*absf(i-1),-.052),.030,Vector3(0,0,(1-i)*16)))
		"cage":
			circle(8,.074,.066,func(_i,p,_a):cord(c("#EDC062","Gold"),smooth([p,p+Vector3(0,.066,0),Vector3(p.x*.72,.186,p.z*.72),Vector3(0,.210,0)]),.0020))
			cord(c("#EDC062","Gold"),ring(.074,48).map(func(p):return p+Vector3(0,.120,0)),.0020,true)
			bow(c("#F28BA6","Satin"),X(Vector3(0,.212,.004)),.044)
	on("Spin")
	charm(t[0],Vector3(0,.118,0),.086)
	lathe("#FFFDF8",[0,.068,.036,.068,.034,.074,0,.076],"Satin")
	circle(4,.056,.092,func(i,p,a):
		cord(c("#EDC062","Gold"),[Vector3(p.x,.068,p.z),p-Vector3(0,.010,0)],.0014)
		charm(t[1],p+Vector3(0,.006*(i%2),0),.026,Vector3(0,a,0)))

# --- squeakers -----------------------------------------------------------------------
func keep_plush(id:String,hex:String)->void:
	var thin:=id in ["croissant","dango"]
	charm(id,Vector3(0,.122 if not thin else .140,0),.192,V,1.25)
	if thin:blob(hex,Vector3(0,.062,-.006),Vector3(.128,.112,.104),"Fluff")
	# Felt paws, arms and a ribbon turn the shape into a friend.
	var arm:float={"croissant":.062,"dango":.062,"strawberry":.066,"boba":.056,"pudding":.074}.get(id,.080)
	for k in [-1.,1.]:
		blob(hex,Vector3(k*.042,.026,.036),Vector3(.056,.044,.070),"Fluff")
		pad(c("#FFF6E8","Fluff"),"heart",X(Vector3(k*.042,.028,.070)),Vector2(.026,.026),.005)
		blob(hex,Vector3(k*arm,.082,.034),Vector3(.036,.062,.040),"Fluff",Vector3(-22,0,k*42))
	bow(c(["#FFF6E8","#F28BA6","#A9C8F5","#F6CF6B"][hash(id)%4],"Satin"),X(Vector3(.0,.052,.082),Vector3(-10,0,0)),.046,c("#EDC062","Gold"))
	# The tag with a heart on its seam.
	pad(c("#FFFFFF","Satin"),"square",X(Vector3(.092,.044,-.012),Vector3(0,60,-12)),Vector2(.026,.034),.002)
	pad(c("#EE5F6E"),"heart",X(Vector3(.094,.044,-.010),Vector3(0,60,-12)),Vector2(.014,.014),.003)
	stitches(c("#FFFFFF"),range(13).map(func(i):return Vector3((i-6)*.010,.040-.0016*absf(i-6),.070-.0008*(i-6)*(i-6))),7,.0016)

# --- wind-up friends ------------------------------------------------------------------
func keep_wind(id:String,hex:String)->void:
	pad(c(hex,"Candy"),"square",up(Vector3(0,.026,0)),Vector2(.128,.150),.022,48)
	cord(c("#FFF6E8","Satin"),outline("square",60).map(func(p):return Vector3(p.x*.122,.034,p.y*.144)),.0030,true)
	for i in 4:
		var w:=Vector3((-1. if i%2 else 1.)*.066,.022,(-1. if i<2 else 1.)*.046)
		lathe_wheel(w,signf(w.x))
	charm(id,Vector3(0,.116,.004),.152)
	charm("heart",Vector3(0,.030,.078),.024)
	on("Key")
	cord(c("#EDC062","Gold"),[Vector3(0,.108,-.046),Vector3(0,.108,-.094)],.0056)
	for k in [-1.,1.]:cord(c("#EDC062","Gold"),range(22).map(func(j):return Vector3(k*.022+cos(TAU*j/22.)*.017,.108+sin(TAU*j/22.)*.015,-.096)),.0046,true)

func lathe_wheel(p:Vector3,side:float)->void:
	put(X(p,Vector3(0,0,-90*side)),func():
		lathe("#FFFDF8",[0,-.004,.020,-.004,.023,.0,.023,.008,.020,.012,0,.012],"Candy")
		cord(c("#7B6A86"),ring(.022,30).map(func(q):return q+Vector3(0,.004,0)),.0042,true)
		star(c("#F6CF6B","Gold"),up(Vector3(0,.013,0)),.020))

# --- party makers -----------------------------------------------------------------------
func keep_pop(id:String,hex:String)->void:
	match id:
		"bubbles":
			pedestal("#FFF6E8",.074,.028,"heart")
			charm("whale",Vector3(0,.100,0),.170)
			cord(c("#EDC062","Gold"),range(26).map(func(j):return Vector3(cos(TAU*j/26.)*.022,.196+sin(TAU*j/26.)*.022,.0)),.0030,true)
			for i in 6:blob("#E8F6FF",Vector3([-.05,.03,.064,-.074,.012,.050][i],[.196,.222,.180,.150,.172,.226][i],[.01,.03,.02,.03,-.03,-.02][i]),Vector3.ONE*[.026,.022,.018,.020,.016,.014][i],"Glass")
		"confetti":
			put(X(Vector3(0,.060,0),Vector3(28,0,-24)),func():
				lathe("#F28BA6",[0,-.070,.014,-.066,.056,.060,.058,.066,.050,.064,.0,.044],"Satin")
				for j in 5:cord(c(["#FFF6E8","#F6CF6B"][j%2],"Satin"),ring(.022+.008*j,40).map(func(p):return p+Vector3(0,-.046+.024*j,0)),.0034,true)
				circle(12,.054,.066,func(j,p,a):petal(c(["#A9C8F5","#F6CF6B","#9BD9C0"][j%3],"Satin"),X(p,Vector3(38,a,0)),.022,.034,.3))
				for j in 7:cord(c(["#C9B0EE","#F6CF6B","#9BD9C0","#A9C8F5"][j%4],"Satin"),range(16).map(func(k):return Vector3(sin(j*1.7)*(.018+k*.0034)+cos(k*1.1)*.007,.060+k*.0068,cos(j*1.7)*(.018+k*.0034)+sin(k*1.1)*.007)),.0026)
				for j in 9:star(c(["#FFE58A","#F28BA6","#FFFFFF"][j%3],"Glow"),X(Vector3(sin(j*2.4)*.056,.110+.010*(j%4),cos(j*2.4)*.056),Vector3(j*20,j*50,0)),.018))
			pedestal(hex,.056,.022,"star")
			charm("heart",Vector3(-.004,.064,.052),.040,Vector3(-20,0,-24))
		"petals":
			lathe(hex,[0,0,.056,0,.064,.010,.080,.070,.084,.076,.078,.078,.066,.050,0,.046])
			for r in 5:circle(18,.066+.0032*r*1.2,.012+.013*r,func(_j,p,a):blob("#EBC48C",p,Vector3(.022,.011,.010),"Soft",Vector3(0,a,0)),.5*(r%2))
			cord(c(hex),smooth([Vector3(-.080,.072,0),Vector3(-.066,.170,0),Vector3(0,.206,0),Vector3(.066,.170,0),Vector3(.080,.072,0)]),.0070)
			for i in 11:charm(["blossom","rose","daisy"][i%3],Vector3(sin(i*2.4)*.050*sqrt(i/10.),.092+.014*(1.-i/10.),cos(i*2.4)*.050*sqrt(i/10.)),.044,Vector3(-58+30*(i/10.),rad_to_deg(i*2.4),0))
			bow(c("#F28BA6","Satin"),X(Vector3(0,.196,.010)),.060)
		"hearts":
			lathe(hex,[0,0,.060,0,.064,.010,.030,.026,.024,.050,.082,.066,.094,.082,.088,.088,.074,.080,0,.076],"Shiny",10,.03)
			lathe("#F9A3BE",[0,.082,.070,.084,.082,.086],"Glass")
			lathe(hex,[0,.076,.016,.080,.014,.116,.042,.126,.050,.138,.044,.142,0,.134],"Shiny",8,.04)
			charm("heart",Vector3(0,.176,0),.066)
			circle(6,.052,.130,func(_i,p,_a):cord(c("#F9A3BE","Glass"),smooth([Vector3(p.x*.8,.140,p.z*.8),Vector3(p.x*1.15,.132,p.z*1.15),Vector3(p.x*1.35,.088,p.z*1.35)]),.0050))
			circle(5,.076,.094,func(_i,p,a):charm("heart",p,.024,Vector3(0,a,0)))
		"snow":
			for s in [[-.056,.070,.090],[0,.082,.124],[.058,.070,.088],[-.026,.112,.090],[.032,.108,.084]]:blob("#FFFFFF",Vector3(s[0],s[1],0),Vector3(s[2],s[2]*.92,s[2]*.9),"Fluff")
			smile(Vector3(0,.076,.064),.070)
			pedestal(hex,.062,.026,"star")
			lathe("#EE5F6E",[.040,.146,.048,.140,.050,.152,.036,.190,.010,.206,0,.206],"Fluff")
			blob("#FFFFFF",Vector3(0,.212,0),Vector3.ONE*.030,"Fluff")
			circle(12,.046,.146,func(_i,p,_a):blob("#FFFFFF",p,Vector3.ONE*.020,"Fluff"))
			for i in 5:charm("snowflake",Vector3((i-2)*.036,.044-.008*(i%2),.066),.026)
		"stars":
			pedestal(hex,.066,.034,"star")
			cord(c("#FFF6E8","Candy"),[Vector3(0,.030,0),Vector3(0,.124,0)],.0070)
			for j in 6:cord(c("#F28BA6","Satin"),range(5).map(func(k):return Vector3(sin(j*1.05+k*.5)*.0076,.036+j*.014+k*.0034,cos(j*1.05+k*.5)*.0076)),.0024)
			charm("star",Vector3(0,.168,0),.100)
			for k in [-1.,1.]:cord(c(["#A9C8F5","#F28BA6"][int(k>0)],"Satin"),smooth([Vector3(k*.006,.126,0),Vector3(k*.034,.110,.010),Vector3(k*.030,.080,.018),Vector3(k*.052,.052,.014)]),[.0060,.0050,.0030])
			circle(5,.050,.042,func(i,p,a):charm(["crescent","star"][i%2],p,.026,Vector3(0,a,0)))
		"leaves":
			charm("acorn",Vector3(0,.052,-.004),.096)
			put(X(Vector3(0,.084,0),Vector3(34,0,0)),func():lathe("#F6CF6B",[.010,0,.014,.030,.026,.066,.060,.104,.064,.108,.056,.106,.022,.066,0,.040],"Gold"))
			circle(8,.058,.006,func(i,p,a):leaf(c(["#E9864C","#F6BE5A","#D8584C","#B7C56A"][i%4],"Satin"),X(p,Vector3(-64,a,0)),.058))
			charm("toadstool",Vector3(.056,.022,.034),.044)
			for i in 5:leaf(c(["#E9864C","#F6BE5A","#D8584C"][i%3],"Satin"),X(Vector3(sin(i*2.4)*.030,.176+.010*(i%3),.066+cos(i*2.4)*.026),Vector3(-60+i*24,i*70,0)),.030)
		"notes":
			pad(c("#B9793F","Shiny"),"square",up(Vector3(0,.024,0)),Vector2(.140,.130),.040,48)
			cord(c("#EDC062","Gold"),outline("square",60).map(func(p):return Vector3(p.x*.144,.026,p.y*.134)),.0030,true)
			lathe("#4A3550",[0,.046,.050,.046,.052,.050,0,.052],"Shiny")
			lathe("#F28BA6",[0,.052,.018,.052,.016,.055,0,.055],"Satin")
			cord(c("#EDC062","Gold"),smooth([Vector3(-.050,.044,-.036),Vector3(-.052,.110,-.046),Vector3(-.030,.130,-.028)]),[.0060,.0070,.0110])
			put(X(Vector3(-.030,.128,-.028),Vector3(58,38,0)),func():
				lathe(hex,[.010,0,.018,.034,.042,.066,.080,.084,.084,.082,.044,.058,.012,.018,0,.010],"Gold",10,.06)
				circle(10,.078,.084,func(_i,p,_a):blob("#FFF6F0",p,Vector3.ONE*.009,"Pearl")))
			charm("note",Vector3(.052,.106,.020),.050)
			charm("note",Vector3(.074,.158,-.006),.036,Vector3(0,0,-18))
			for k in [-1.,1.]:charm("heart",Vector3(k*.040,.022,.068),.022)

func gift_box()->void:
	for f in 4:
		var t:=X(Vector3(0,.075,0),Vector3(0,f*90,0))
		pad(c("#F9A9BE","Satin"),"square",t*X(Vector3(0,0,.074)),Vector2(.158,.150),.010,48)
		pad(c("#FFF6E8","Satin"),"square",t*X(Vector3(0,0,.083)),Vector2(.026,.150),.005)
		for k in [-1.,1.]:
			charm("heart",t*Vector3(k*.046,.030,.082),.026,Vector3(0,f*90,0))
			charm("star",t*Vector3(k*.046,-.030,.082),.026,Vector3(0,f*90,0))
	blob("#F9A9BE",Vector3(0,.070,0),Vector3(.190,.170,.190),"Satin")
	smile(Vector3(0,.066,.096),.066)
	on("Stand","Lid",Vector3(0,.146,-.080))
	put(X(Vector3(0,0,.080)),func():
		pad(c("#F28BA6","Satin"),"square",up(Vector3(0,.004,0)),Vector2(.186,.186),.022,48)
		cord(c("#EDC062","Gold"),outline("square",60).map(func(p):return Vector3(p.x*.186,.006,p.y*.186)),.0036,true)
		pad(c("#FFF6E8","Satin"),"square",up(Vector3(0,.012,0)),Vector2(.028,.180),.020)
		pad(c("#FFF6E8","Satin"),"square",up(Vector3(0,.012,0)),Vector2(.180,.028),.020)
		bow(c("#FFF6E8","Satin"),X(Vector3(0,.052,0)),.110,c("#EDC062","Gold"))
		bow(c("#FFF6E8","Satin"),X(Vector3(0,.050,0),Vector3(0,90,0)),.090))

# --- pet clothes -------------------------------------------------------------------------
func wear_teacup_hat()->void:
	put(X(P(1.,-.8,0),P(-4,0,-9)),func():
		lathe("#F9C9D6",[0,0,3.4,0,5.6,.6,6.2,1.2,5.6,1.1,3.,.7,0,.7],"Shiny",10,.03)
		lathe("#F9C9D6",[0,.8,2.2,.8,2.6,1.4,4.,3.4,4.7,6.4,4.3,6.4,3.6,4.2,0,4.],"Shiny")
		lathe("#C98A4E",[0,5.5,4.1,5.5],"Shiny")
		cord(c("#EDC062","Gold"),ring(4.55,40).map(func(p):return p+P(0,6.45,0)),.22,true)
		cord(c("#F9C9D6","Shiny"),smooth([P(4.,5.4,0),P(7.,5.6,0),P(6.8,2.8,0),P(3.4,2.6,0)]),.55)
		for j in 6:charm("rose",P(sin(j*1.05)*3.9,3.6,cos(j*1.05)*3.9),1.8,P(-18,j*60,0))
		charm("bunny",P(-.6,7.2,.4),4.6)
		for k in 3:cord(c("#FFFFFF","Glass"),smooth([P(2.2-k*.8,6.,-1.6),P(2.8-k*.8,8.2,-1.6),P(1.8-k*.8,10.,-1.6)]),[.35,.3,.12]))
func wear_cake_hat()->void:
	put(X(P(.6,-.8,0),P(-4,0,-6)),func():
		lathe("#F9C9D6",[0,0,5.6,0,6.,.3,5.6,.7,0,.7],"Shiny",12,.05)
		for t in 2:
			var r:=4.6-t*1.5
			var y:=.6+t*3.
			lathe(["#FFF1DC","#F9A9BE"][t],[0,y,r,y,r+.1,y+.4,r,y+2.7,r-.4,y+3.,0,y+3.])
			for j in 10-t*2:
				var a:=TAU*j/(10-t*2)
				blob("#FFFDF8",P(sin(a)*r,y+3.,cos(a)*r),P(1.5,1.3,1.5),"Fluff")
				cord(c(["#F9A9BE","#FFFDF8"][t],"Shiny"),[P(sin(a)*(r+.05),y+2.9,cos(a)*(r+.05)),P(sin(a)*(r+.15),y+1.4+.7*(j%2),cos(a)*(r+.15))],.42)
		for j in 5:charm("strawberry",P(sin(j*1.257)*3.6,4.6,cos(j*1.257)*3.6),1.8,P(-20,j*72,0))
		cord(c("#A9C8F5","Candy"),[P(0,6.4,0),P(0,9.4,0)],.5)
		for j in 4:cord(c("#FFFDF8"),[P(-.4,6.9+j*.7,.36),P(.4,7.2+j*.7,.36)],.14)
		blob("#FFD35C",P(0,10.6,0),P(1.1,2.,1.1),"Glow")
		blob("#FF9A4D",P(0,10.2,.2),P(.6,1.,.6),"Glow"))
func wear_mushroom_cap()->void:
	put(X(P(0,-1.8,0),P(-4,0,0)),func():
		lathe("#EE5F6E",[0,1.8,5.4,1.2,7.6,.4,8.2,1.6,7.2,4.4,4.4,6.8,0,7.6],"Shiny")
		for j in 22:petal(c("#FFF1DC"),X(P(0,1.5,0),P(0,j*16.4,0))*X(P(0,0,2.),P(82,0,0)),1.5,5.2,.05)
		for j in 11:
			var q:=[0.,3.6,6.4][0 if j==0 else (1 if j<5 else 2)] as float
			var a:=j*(1.57 if j<5 else 1.05)
			blob("#FFFDF8",P(sin(a)*q,[7.4,6.6,4.6][0 if j==0 else (1 if j<5 else 2)],cos(a)*q),P(2.1,1.2,2.1)*(1. if j%2 else .8),"Soft",P(cos(a)*q*7.,0,-sin(a)*q*7.))
		charm("snail",P(2.6,7.8,1.8),3.4,P(-8,20,-10))
		charm("daisy",P(-5.2,1.6,5.4),2.4,P(-20,-40,0)))
func wear_carousel_hat()->void:
	put(X(P(0,-.8,0),P(-4,0,-4)),func():
		lathe("#FFF6E8",[0,0,5.6,0,5.8,.5,5.4,1.,0,1.],"Shiny")
		for j in 4:
			var a:=TAU*j/4.+.4
			cord(c("#EDC062","Gold"),[P(sin(a)*4.,.9,cos(a)*4.),P(sin(a)*4.,6.8,cos(a)*4.)],.22)
			charm(["bunny","duck","cat","frog"][j],P(sin(a)*4.,3.4+.6*(j%2),cos(a)*4.),3.1,P(0,rad_to_deg(a)+90,0))
		for j in 12:petal(c(["#F28BA6","#FFF6E8"][j%2],"Satin"),X(P(0,9.8,0),P(0,j*30,0))*X(V,P(116,0,0)),3.1,6.4,.12)
		for j in 12:blob("#FFE58A",P(sin(j*.5236)*5.5,6.7,cos(j*.5236)*5.5),Vector3.ONE*.9,"Glow")
		charm("star",P(0,10.8,0),2.8))
func wear_nest_hat()->void:
	put(X(P(0,-1.,0),P(-4,0,5)),func():
		for r in 5:
			for j in 9:
				var a:=j*.7+r*.33
				cord(c(["#B98A5A","#A3754A","#D0A878"][(j+r)%3]),smooth([P(sin(a)*(4.2+r*.3),.5+r*.66,cos(a)*(4.2+r*.3)),P(sin(a+.45)*(4.7+r*.3),.9+r*.62,cos(a+.45)*(4.7+r*.3)),P(sin(a+.95)*(4.1+r*.3),.4+r*.7,cos(a+.95)*(4.1+r*.3))]),.42)
		lathe("#B98A5A",[0,.2,4.2,.2,4.8,3.2,3.8,2.6,0,1.4])
		for j in 3:blob(["#BFE3F2","#F9D3DC","#FBEFB0"][j],P((j-1)*2.4,3.2,-1.2+.8*absf(j-1)),P(2.2,2.9,2.2),"Shiny",P(10,0,(j-1)*-14))
		charm("bird",P(.4,5.2,1.6),4.8)
		for j in 4:leaf(c("#7CC08A","Satin"),X(P(sin(j*1.7+.4)*5.,1.6,cos(j*1.7+.4)*5.),P(-40,rad_to_deg(j*1.7+.4),0)),2.8)
		charm("blossom",P(-4.4,2.6,2.8),2.6,P(-20,-50,0)))
func wear_planet_hat()->void:
	put(X(P(0,-1.6,0),P(-4,0,0)),func():
		cord(c("#4B4F94","Satin"),range(17).map(func(j):return P(cos(PI*j/16.)*6.2,sin(PI*j/16.)*2.6,0)),.55)
		cord(c("#EDC062","Gold"),smooth([P(0,2.4,0),P(.5,5.,0),P(0,7.,0)]),.22)
		blob("#7A6CC4",P(0,10.2,0),Vector3.ONE*6.6,"Shiny")
		for j in 3:hoop(c(["#F9C9D6","#FFE58A","#A9DDF5"][j],"Candy"),X(P(0,10.2,0),P(70,14,0)),4.6+j*.75,.30)
		for j in 5:blob("#9A8EE0",P(sin(j*2.4)*2.6,10.2+cos(j*1.7)*2.,cos(j*2.4)*2.4),P(1.6,1.3,.8),"Shiny",P(0,rad_to_deg(j*2.4),0))
		for k in [-1.,1.]:
			cord(c("#EDC062","Gold"),smooth([P(k*4.6,1.6,0),P(k*6.4,4.4,0),P(k*6.8,6.2,0)]),.18)
			charm(["rocket","star"][int(k>0)],P(k*7.,7.6,0),3.2,P(0,0,-k*14)))
func wear_flower_glasses()->void:glasses("#FFD36B",func(_k):
	for j in 9:petal(c("#FFFDF8","Satin"),X(P(0,0,-.1),P(0,0,j*40))*X(P(0,2.4,0)),2.,2.9,.2)
	hoop(c("#FFD36B","Gold"),X(P(0,0,.2)),2.9,.42)
	blob("#FFE9A8",V,P(5.4,5.4,.4),"Glass"))
func wear_cloud_shades()->void:glasses("#CFE4FA",func(k):
	flat("cloud","#CFE4FA",X(P(0,0,-.2)),Vector2(8.4,6.6),1.,"Fluff")
	flat("cloud","#5C7FB0",X(P(0,.1,.5)),Vector2(6.,4.6),.6,"Shiny")
	blob("#FFFFFF",P(-1.3,1.1,1.1),P(1.2,.7,.3),"Glow",P(0,0,30))
	for j in 3:charm("drop",P((j-1)*2.+k*.3,-4.4-1.*(j%2),.2),1.7))
func wear_butterfly_mask()->void:glasses("#C9B0EE",func(k):
	petal(c("#C9B0EE","Satin"),X(P(-k*1.6,-.6,-.2),P(0,0,-k*50)),6.6,9.4,.12)
	petal(c("#F9A3BE","Satin"),X(P(-k*1.6,-.4,-.2),P(0,0,-k*118)),5.,6.6,.12)
	hoop(c("#EDC062","Gold"),X(P(0,0,.7)),2.5,.34)
	for j in 3:blob("#FFE58A",P(k*(3.+j*1.1),3.4-j*2.5,1.),Vector3.ONE*1.1,"Pearl")
	cord(c("#5A3440"),smooth([P(-k*2.4,2.,.2),P(-k*2.,5.2,.6),P(-k*.6,7.,.8)]),.24)
	blob("#EDC062",P(-k*.6,7.2,.8),Vector3.ONE*.9,"Gold"))
func wear_rose_mouth()->void:
	put(X(P(1.4,-7.2,3.4),P(-14,24,-68)),func():
		cord(c("#5E9A58"),smooth([P(0,-6.,0),P(.4,0,.2),P(0,5.4,0)]),.36)
		rose(c("#EE4F68","Satin"),X(P(0,6.8,0),P(-40,0,0)),6.4)
		leaf(c("#7CC08A","Satin"),X(P(.2,1.4,0),P(-10,0,-60)),3.6)
		leaf(c("#7CC08A","Satin"),X(P(.2,-.6,0),P(-10,0,60)),3.2)
		for j in 3:blob("#8FCBFF",P(1.2-j*1.1,7.4-j*.7,2.2),P(.7,.8,.5),"Glass"))
func wear_letter_mouth()->void:
	put(X(P(0,-8.6,4.4),P(-12,0,-7)),func():
		pad(c("#FFF8EC","Satin"),"square",X(V),Vector2(9.6,6.4),.8,48)
		cord(c("#E8CDB4"),[P(-4.4,2.7,.5),P(0,-.2,.7),P(4.4,2.7,.5)],.22)
		flat("scallop","#EE5F6E",X(P(0,-.2,.6)),Vector2(2.8,2.8),.7,"Shiny")
		flat("heart","#FFD3DF",X(P(0,-.2,1.2)),Vector2(1.4,1.4),.3)
		flat("square","#A9C8F5",X(P(3.4,-1.8,.4)),Vector2(1.6,1.9),.3)
		charm("star",P(3.4,-1.8,.8),1.1)
		for k in 2:cord(c("#D9B6C4"),[P(-3.8,-1.6-k*.8,.5),P(-1.6,-1.6-k*.8,.5)],.14))
func wear_bubble_wand()->void:
	put(X(P(3.2,-6.8,3.2),P(-10,20,-46)),func():
		cord(c("#8CC8EC","Candy"),[P(0,-2.,0),P(0,6.,0)],.42)
		for j in 4:blob("#FFF6E8",P(0,-1.4+j*1.4,0),P(1.2,.4,1.2),"Candy")
		cord(c("#8CC8EC","Candy"),outline("heart",36).map(func(p):return P(p.x*5.4,8.8+p.y*5.4,0)),.42,true)
		pad(c("#E8F6FF","Glass"),"heart",X(P(0,8.8,0)),Vector2(4.8,4.8),.2)
		for j in 5:blob("#E8F6FF",P([2.8,-2.4,3.8,.4,-3.6][j],[12.,13.,8.6,15.,10.][j],[.4,1.,1.,.2,.4][j]),Vector3.ONE*[2.,1.6,1.3,1.8,1.1][j],"Glass"))
func wear_berry_beads()->void:
	for j in 24:blob(["#EE4F68","#FFFDF8"][j%2],P(sin(TAU*j/24)*6.9,-cos(TAU*j/24)*.8,cos(TAU*j/24)*6.9),Vector3.ONE*1.5,"Candy")
	for j in 5:charm("strawberry",P((j-2)*2.4,-2.7-.5*(2-absf(j-2)),7.5-absf(j-2)*.55),3.-absf(j-2)*.3,P(0,(j-2)*18,0))
	charm("blossom",P(0,-.4,7.9),2.4)
func wear_candy_necklace()->void:
	for j in 20:blob(["#F9A3BE","#A9DDF5","#FBEFB0","#A5DD9A","#C9B0EE"][j%5],P(sin(TAU*j/20)*6.9,-cos(TAU*j/20)*.8,cos(TAU*j/20)*6.9),P(1.9,1.9,1.),"Candy",P(0,j*18+90,0))
	for j in 3:charm(["lollipop","candy","gummy"][j],P((j-1)*3.4,-3.3-.7*(1-absf(j-1)),7.5-absf(j-1)*.8),3.6,P(0,(j-1)*22,(j-1)*8))
func wear_shell_necklace()->void:
	collar("#9BD9C0",.42)
	for j in 14:blob("#FFF6F0",P(sin(j*.45-2.9)*7.2,-.2,cos(j*.45-2.9)*7.2),Vector3.ONE*1.1,"Pearl")
	for j in 5:charm(["starfish","shell","shell","shell","starfish"][j],P((j-2)*2.7,-2.3-.7*(2-absf(j-2)),7.7-absf(j-2)*.65),2.8+.5*(2-absf(j-2)),P(0,(j-2)*20,0))
	blob("#FFF6F0",P(0,-1.2,8.6),Vector3.ONE*1.6,"Pearl")
func wear_lantern_collar()->void:
	collar("#C9464F",.8)
	for j in 7:star(c("#FFE58A","Gold"),lie(P(sin(j*.7-2.1)*7.3,0,cos(j*.7-2.1)*7.3),P(sin(j*.7-2.1),0,cos(j*.7-2.1))),1.2)
	for j in 3:
		cord(c("#EDC062","Gold"),[P((j-1)*3.3,-.6,7.4-absf(j-1)*.9),P((j-1)*3.3,-1.8,7.8-absf(j-1)*.9)],.16)
		charm("lantern",P((j-1)*3.3,-4.-.6*(1-absf(j-1)),7.9-absf(j-1)*.9),3.8+.6*(1-absf(j-1)),P(0,(j-1)*20,0))
func wear_snow_collar()->void:
	for j in 16:blob("#FFFFFF",P(sin(TAU*j/16)*6.6,.1*sin(j*2.),cos(TAU*j/16)*6.6),Vector3.ONE*(3.1+.4*(j%2)),"Fluff")
	for j in 5:charm("snowflake",P((j-2)*2.5,-1.8-.4*(2-absf(j-2)),8.3-absf(j-2)*.6),2.8,P(0,(j-2)*18,j*12))
	blob("#A9DDF5",P(0,-3.8,8.2),P(1.8,2.4,1.4),"Glass")
	bow(c("#A9DDF5","Satin"),X(P(0,.6,8.4)),5.2,c("#DDE6F2","Silver"))
func wear_cookie_bib()->void:
	collar("#F28BA6",.5)
	flat("scallop","#FFFDF8",X(P(0,-4.,7.),P(-10,0,0)),Vector2(11.,9.),1.,"Satin")
	cord(c("#F28BA6","Satin"),outline("scallop",60).map(func(p):return P(p.x*10.4,-4.+p.y*8.5,7.7+p.y*-1.5)),.26,true)
	charm("cookie",P(0,-4.3,8.4),5.2,P(-10,0,0))
	for k in [-1.,1.]:charm("heart",P(k*3.6,-2.2,8.),1.5,P(-10,0,-k*12))
	for j in 4:blob("#D9A468",P(-2.+j*1.5,-7.4+.4*(j%2),8.4),Vector3.ONE*.6)
	bow(c("#F28BA6","Satin"),X(P(0,.2,7.8)),4.4)
func wear_snail_shell()->void:
	put(X(P(0,4.8,-1.),P(0,90,0)),func():
		var line:=[]
		var fat:=[]
		for j in 44:
			var a:=j*.33
			var r:=6.*(1.-j/50.)
			line.append(P(cos(a-1.2)*r*.62,sin(a-1.2)*r*.62+1.,j*.012))
		cord(c("#D9A06B","Shiny"),line.slice(0,18),2.6)
		cord(c("#E9B98C","Shiny"),line.slice(16,32),2.2)
		cord(c("#F6D3AE","Shiny"),line.slice(30,44),1.6)
		for k in [-1.,1.]:
			charm("heart",P(0,1.2,k*2.6),2.6,P(0,0 if k>0 else 180,0))
			for j in 6:blob("#FFF6E8",P(cos(j*1.05)*4.,1.+sin(j*1.05)*4.,k*2.1),Vector3.ONE*1.1,"Pearl"))
	for k in [-1.,1.]:cord(c("#F28BA6","Satin"),smooth([P(k*1.6,2.,3.),P(k*6.4,.4,2.6),P(k*7.2,-4.6,1.6)]),.5)
	charm("daisy",P(0,1.8,4.6),2.6,P(-50,0,0))
func wear_parasol()->void:
	cord(c("#FFF6E8","Candy"),smooth([P(1.6,-1.,0),P(1.8,9.,-1.),P(0,19.,-2.)]),.42)
	put(X(P(0,20.4,-2.),P(-8,0,6)),func():
		for j in 10:petal(c(["#F28BA6","#FFF6E8"][j%2],"Satin"),X(V,P(0,j*36,0))*X(V,P(112,0,0)),7.2,12.4,.22)
		for j in 20:blob("#FFFDF8",P(sin(TAU*j/20)*11.,-5.6,cos(TAU*j/20)*11.),Vector3.ONE*1.3,"Pearl")
		for j in 5:charm(["strawberry","blossom"][j%2],P(sin(j*1.257)*6.4,-1.2,cos(j*1.257)*6.4),2.6,P(-50,j*72,0))
		charm("heart",P(0,1.6,0),2.8))
	bow(c("#F28BA6","Satin"),X(P(1.6,2.,1.),P(-10,0,0)),4.4)
func wear_crystal_wings()->void:
	for k in [-1.,1.]:
		for j in 5:crystal(c(["#A7E3F5","#C9B0EE","#F9C4E4","#CFF5E6","#A7E3F5"][j],"Glass"),X(P(k*(1.4+j*.5),2.4-j*.5,-.4*j),P(-8,k*16,-k*(18+j*24))),2.4-j*.16,[9.,11.,9.6,7.4,5.4][j])
		for j in 6:blob("#FFFFFF",P(k*(4.+j*1.5),7.4-absf(j-2)*1.7,-.6),Vector3.ONE*(.5+.2*(j%2)),"Glow")
		charm("butterfly",P(k*8.6,9.6,-.6),2.4,P(0,0,-k*20))
	charm("heart",P(0,2.6,.8),2.8)
	cord(c("#DDE6F2","Silver"),smooth([P(-3.,2.8,.2),P(0,1.8,.7),P(3.,2.8,.2)]),.36)
func wear_balloon_ride()->void:
	charm("hotair",P(0,19.6,-1.6),15.)
	cord(c("#FFFDF8"),smooth([P(0,0,0),P(.6,5.,-1.),P(0,12.4,-1.6)]),.18)
	for k in [-1.,1.]:charm("cloud",P(k*8.6,15.6+k*2.,-1.4),4.6)
	for j in 6:flat("heart",["#F28BA6","#F6CF6B","#A9DDF5"][j%3],X(P(.4+sin(j)*.5,2.2+j*1.7,-.6-j*.15),P(0,0,sin(j*2.)*20)),Vector2(1.6,1.6),.3,"Satin")
	bow(c("#FF9FBE","Satin"),X(P(0,.8,.6),P(-40,0,0)),4.8)
func wear_cloud_pillow()->void:
	for s in [[-4.,2.6,0,5.6],[0,3.4,-.4,7.],[4.,2.6,0,5.6],[-2.,4.2,-2.4,5.4],[2.4,4.,-2.2,5.2],[0,2.6,2.6,5.4]]:blob("#FFFFFF",P(s[0],s[1],s[2]),P(s[3],s[3]*.76,s[3]*.9),"Fluff")
	charm("crescent",P(.4,8.4,-.6),6.4,P(-8,0,10))
	for k in [-1.,1.]:
		charm("star",P(k*5.,6.4,.6),2.4,P(0,0,k*14))
		cord(c("#A9C8F5","Satin"),smooth([P(k*4.,2.,2.),P(k*7.,-.6,2.4),P(k*7.4,-4.6,1.6)]),.6)
	charm("drop",P(-3.6,1.6,4.6),1.5)
func wear_kite_tail()->void:
	put(X(P(0,17.,-3.),P(-16,0,14)),func():
		pad(c("#7CB8E8","Satin"),"square",X(V,P(0,0,45)),Vector2(10.,10.),.7)
		for j in 4:pad(c(["#F9A3A8","#FFD36B","#A5DD9A","#C9B0EE"][j],"Satin"),"heart",X(P([0,3.4,0,-3.4][j],[3.4,0,-3.4,0][j],.6),P(0,0,[0,-90,180,90][j])),Vector2(3.6,3.6),.5)
		charm("cat",P(0,0,1.2),4.6,V,.6)
		cord(c("#EDC062","Gold"),[P(-6.8,0,-.2),P(6.8,0,-.2)],.24))
	var tail:=smooth([P(1.8,10.6,-2.4),P(4.4,8.,-3.),P(2.,5.6,-3.6),P(5.,3.,-4.)])
	cord(c("#FFFDF8"),tail,.18)
	for j in 4:bow(c(["#F9A3A8","#FFD36B","#A5DD9A","#C9B0EE"][j],"Satin"),X(tail[mini(tail.size()-1,int((j+.5)*tail.size()/4.))],P(0,0,j*30)),2.8)
	cord(c("#FFFDF8"),smooth([P(0,0,0),P(-1.4,7.,-1.4),P(0,14.,-3.)]),.16)
