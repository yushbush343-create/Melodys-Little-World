extends "res://scripts/atelier_tailor.gd"
## The second design book: more of every kind, plus tails, belts, capes, socks,
## mittens, earrings, mouth treats, little friends and things to stand on.

# --- shared bits -----------------------------------------------------------
# Eyes, blush and a tiny smile around p, looking along +Z.
func look(p:Vector3,gap:float,size:float,smile:=true)->void:
	for s in [-1.,1.]:
		ball("Eyes",p+Vector3(s*gap,0,0),Vector3(.8,1.,.5)*size,8)
		if cloth.has("Glow shine"):ball("Glow shine",p+Vector3(s*gap-size*.12,size*.18,size*.2),Vector3.ONE*size*.3,5)
		if cloth.has("Blush"):ball("Blush",p+Vector3(s*gap*1.6,-size*.8,-size*.12),Vector3(1.3,.8,.4)*size,7)
	if smile:cord("Eyes",smooth([Vector3(-.5,-.55,.1),Vector3(-.25,-.85,.14),Vector3(0,-.6,.16),Vector3(.25,-.85,.14),Vector3(.5,-.55,.1)].map(func(q):return p+q*size)),size*.10,false,5)

# A row of petals hanging from a ring around her.
func petals(part:String,n:int,r:float,y:float,w:float,h:float,lean:=.25,shift:=0.,curl:=.2,point:=0.)->void:
	for i in n:
		var g:=TAU*(i+shift)/n
		petal(part,lie(around(r,g,y),Vector3(sin(g),lean,cos(g)),1.,180.),w,h,curl,point)

func gumdrop(part:String,x:Transform3D,size:float)->void:
	put(x,func():turn(part,[Vector2(0,.55)*size,Vector2(.24,.50)*size,Vector2(.38,.22)*size,Vector2(.44,0)*size],16))

func clover(part:String,x:Transform3D,size:float,n:=4)->void:
	put(x,func():
		for i in n:put(X(Vector3.ZERO,Vector3(0,0,360.*i/n)),func():pad(part,"heart",X(Vector3(0,size*.25,0)),Vector2(size*.48,size*.46),size*.09,24,true)))

func paw(part:String,x:Transform3D,size:float)->void:
	put(x,func():
		ball(part,Vector3(0,-.12,0)*size,Vector3(.52,.42,.18)*size,9)
		for i in 4:ball(part,Vector3((i-1.5)*.23,.22-.08*absf(i-1.5),0)*size,Vector3(.19,.25,.15)*size,7))

func swirl(part:String,x:Transform3D,size:float,turns:=2.5)->void:
	put(x,func():cord(part,range(40).map(func(i):
		var t=i/39.
		return Vector3(sin(t*TAU*turns),cos(t*TAU*turns),0)*size*.5*t),[size*.05,size*.07,size*.04],false,6))

func tiny_bee(x:Transform3D,size:float)->void:
	put(x,func():
		for i in 5:ball("Stripes" if i%2 else "Honey",Vector3((i-2)*.16,0,0)*size,Vector3(.24,[.34,.50,.56,.50,.34][i],[.34,.50,.56,.50,.34][i])*size,9)
		for s in [-1.,1.]:petal("Glass wings",X(Vector3(0,.22,s*.06)*size,Vector3(s*28.,0,s*14.)),.26*size,.40*size,.05))

func dress(id:String)->void:
	on("Body")
	match id:
		"sunflower":
			bodice("Satin bodice")
			skirt("Petals deep",[.05,-.075,WAIST+.004,.215,12,.03,.8])
			petals("Petals deep",20,.196,.030,.080,.135,.30,.5,.18,.6)
			petals("Petals light",18,.192,.052,.076,.105,.42,0.,.22,.6)
			for row in 3:beads("Seeds",range(160).map(func(i):return around(.194-.004*row,TAU*(i+1.5*(row%2))/160.,.064+.010*row)),52,.012)
			for i in 15:leaf("Leaves",lie(around(body(.168)+.014,TAU*i/15.,.172),Vector3(sin(TAU*i/15.),.4,cos(TAU*i/15.)),1.,180.),.062)
			put(lie(around(body(.115)+.012,0.,.115),Vector3(0,.12,1)),func():
				daisy("Petals light","Seeds",X(Vector3.ZERO),.085,14)
				tiny_bee(X(Vector3(.046,.028,.018),Vector3(0,-20,20)),.030))
			sleeves("Satin bodice","Petals light","Leaves")
		"watermelon":
			bodice("Satin flesh")
			var s:=[.052,-.100,WAIST+.006,.255,12,.035,.75]
			skirt("Satin flesh",s)
			for q in [["Pale rind",.80,.016],["Green rind",.92,.020]]:cord(q[0],hemline(s,q[1]),q[2],true,8)
			for i in 24:put(lie(hem(s,TAU*i/24.,.955)+out(s,TAU*i/24.,.95)*.010,out(s,TAU*i/24.,.95),1.,12.*sin(i*2.)),func():ball("Dark stripes",Vector3.ZERO,Vector3(.008,.040,.014),6))
			for i in 32:
				var g:=TAU*fmod(i*.618,1.)
				var t:=.12+.56*fmod(i*.37,1.)
				put(lie(hem(s,g,t)+out(s,g,t)*.003,out(s,g,t)),func():
					ball("Seeds",Vector3.ZERO,Vector3(.010,.019,.008),7)
					ball("Seeds",Vector3(0,.009,0),Vector3(.005,.010,.005),5))
			for i in 9:put(lie(around(body(.10)+.013,(i%5-2)*.42,.075+.030*(i/5)+.012*(i%2)),Vector3(sin((i%5-2)*.42),0,cos((i%5-2)*.42))),func():ball("Seeds",Vector3.ZERO,Vector3(.008,.015,.006),6))
			cord("Green rind",range(60).map(func(i):return around(body(.052)+.018,TAU*i/60.,.054)),.010,true,8)
			bow("Green rind",X(Vector3(0,.060,.178)),.13)
			sleeves("Satin flesh","Pale rind","Green rind")
		"bumblebee":
			bodice("Fluff honey")
			for i in 5:
				var y:=.045-.032*i
				var r:float=[.190,.212,.224,.216,.192][i]
				cord("Fluff stripes" if i%2 else "Fluff honey",range(56).map(func(k):return around(r,TAU*k/56.,y)),.026,true,10)
				fluff("Fluff stripes" if i%2 else "Fluff honey",range(34).map(func(k):return around(r+.018,TAU*k/34.,y)),.016)
			for i in 12:
				var g:=TAU*i/12.
				var low:=.022+.020*absf(sin(i*1.9))
				cord("Glass syrup",[around(.202,g,.066),around(.216,g,.066-low)],[.010,.008,.012],false,8)
				ball("Glass syrup",around(.217,g,.062-low),Vector3.ONE*.024,8)
			cord("Glass syrup",range(60).map(func(i):return around(.200,TAU*i/60.,.068)),.011,true,8)
			for q in [[-.5,.115,.050],[.42,.100,.042],[.05,.140,.036]]:daisy("Daisies","Daisy hearts",lie(around(body(q[1])+.014,q[0],q[1]),Vector3(sin(q[0]),.1,cos(q[0]))),q[2])
			fluff("Fluff honey",range(28).map(func(i):return around(body(.176)+.016,TAU*i/28.,.176)),.032)
			sleeves("Fluff honey","","Fluff stripes",.08,.092)
		"pumpkin":
			bodice("Velvet bodice")
			sheet("Pumpkin",range(19).map(func(i):
				var u=PI*(.12+.80*i/18.)
				return PackedVector3Array(range(132).map(func(j):
					var a=TAU*j/132.
					var rib=1.-.10*pow(absf(cos(a*5.5)),6.)
					return around((.130+.128*sin(u))*rib,a,-.022+.092*cos(u))))))
			for i in 11:leaf("Leaves",lie(around(.158,TAU*i/11.,.066),Vector3(sin(TAU*i/11.),1.1,cos(TAU*i/11.)),1.,180.),.085)
			for i in 5:
				var g:=TAU*i/5.+.4
				cord("Vine",range(40).map(func(k):return around(.250+.012*cos(k*.75),g+k*.006,.040-.0017*k)+Vector3(0,.012*sin(k*.75),0)),.0028,false,5)
			for s in [-1.,1.]:pad("Glow face","heart",lie(around(.262,s*.26,.004),Vector3(s*.26,.05,1),1.,0.),Vector2(.042,.038),.010,30)
			cord("Glow face",smooth([-.30,-.15,0.,.15,.30].map(func(g):return around(.269,g,-.045-.022*cos(g*5.)))),.0065,false,7)
			bow("Satin ribbon",X(Vector3(0,.130,.158),Vector3(-10,0,0)),.12)
			sleeves("Velvet bodice","Leaves","Pumpkin")
		"jellyfish":
			bodice("Satin bodice")
			var s:=[.060,-.035,WAIST+.006,.262,16,.025,.42]
			skirt("Glass bell",s)
			skirt("Glass bell",[.055,-.020,WAIST,.225,12,.02,.5])
			lace("Pearl beads",s,32,.020)
			for i in 26:
				var g:=TAU*i/26.
				ball("Glow spots",hem(s,g,.45+.22*(i%2))+out(s,g,.5)*.003,Vector3.ONE*(.018-.006*(i%2)),8)
			for i in 14:
				var g:=TAU*i/14.
				var long:=.080+.022*(i%3)
				cord("Glass tentacles" if i%2 else "Satin tentacles",range(18).map(func(k):return around(.225+.012*sin(k*.8+i),g+.035*sin(k*.7+i*2.),-.030-long*k/17.)),[.0075,.006,.002],false,6)
				ball("Glow spots",around(.225+.012*sin(17*.8+i),g+.035*sin(17*.7+i*2.),-.034-long),Vector3.ONE*.013,7)
			for i in 3:cord("Pearl beads",range(20).map(func(k):return around(body(.12)+.014,-.7+1.4*k/19.,.150-.026*i-.018*sin(PI*k/19.))),.0026,false,5)
			put(X(Vector3(0,.130,.158),Vector3(-8,0,0)),func():
				for i in 7:petal("Glow spots",X(Vector3(0,-.012,0),Vector3(0,0,(i-3)*24.)),.018,.042,.12))
			sleeves("Glass bell","Glass bell","Pearl beads")
		"gingerbread":
			bodice("Gingerbread")
			var s:=[.052,-.100,WAIST+.006,.240,10,.018,.75]
			skirt("Gingerbread",s)
			for t in [.30,.94]:cord("Icing",range(192).map(func(i):
				var g=TAU*i/192.
				return hem(s,g,t+.045*sin(g*18.))+out(s,g,t)*.004),.0055,true,7)
			for i in 16:
				var g:=TAU*i/16.
				gumdrop(["Gumdrops red","Gumdrops green","Gumdrops yellow"][i%3],lie(hem(s,g,.62),out(s,g,.62))*X(Vector3.ZERO,Vector3(90,0,0)),.040)
				for k in 5:ball("Icing",hem(s,g+TAU/32.,.62)+out(s,g,.62)*.004+Vector3(sin(TAU*k/5.)*cos(g),cos(TAU*k/5.),-sin(TAU*k/5.)*sin(g))*.012,Vector3.ONE*.007,5)
			for i in 3:
				var p:=around(body(.075+.034*i)+.016,0.,.075+.034*i)
				gumdrop(["Gumdrops red","Gumdrops green","Gumdrops yellow"][i],lie(p,Vector3(0,.05,1))*X(Vector3.ZERO,Vector3(90,0,0)),.034)
			for s2 in [-1.,1.]:cord("Icing",range(30).map(func(k):return around(body(.06+.0038*k)+.014,s2*(.42+.05*sin(k*1.1)),.060+.0038*k)),.0045,false,6)
			for i in 40:cord("Candy red" if i%2 else "Candy white",[around(.196,TAU*i/40.,.046),around(.196,TAU*(i+1.)/40.,.058)],.0085,false,8)
			bow("Candy red",X(Vector3(0,.168,.146),Vector3(-16,0,0)),.12)
			sleeves("Gingerbread","","Icing")
		"pajamas":
			bodice("Knit cotton")
			var s:=[.058,-.105,WAIST+.008,.222,10,.030,.8]
			skirt("Knit cotton",s)
			for i in 26:
				var g:=TAU*fmod(i*.618,1.)
				var t:=.12+.72*fmod(i*.37,1.)
				var x:=lie(hem(s,g,t)+out(s,g,t)*.004,out(s,g,t),1.,i*37.)
				match i%3:
					0:star("Glow stars",x,.030)
					1:moon("Glow moons",x,.036)
					2:pad("Fluff clouds","cloud",x,Vector2(.042,.028),.007,28)
			fluff("Fluff trim",hemline(s,1.,54),.026)
			fluff("Fluff trim",range(26).map(func(i):return around(body(.178)+.014,TAU*i/26.,.178)),.028)
			cord("Satin piping",range(16).map(func(k):return around(body(.05+.008*k)+.015,.0,.050+.008*k)),.0035,false,6)
			for i in 4:
				ball("Pearl buttons",around(body(.065+.032*i)+.017,.07,.065+.032*i),Vector3(.017,.017,.008),9)
			put(lie(hem(s,.62,.36)+out(s,.62,.36)*.004,out(s,.62,.36)),func():
				pad("Satin piping","square",X(Vector3.ZERO),Vector2(.074,.068),.007,40)
				pad("Knit cotton","square",X(Vector3(0,0,.002)),Vector2(.066,.060),.008,40)
				ball("Fluff trim",Vector3(0,.046,.006),Vector3(.040,.036,.022),10)
				for e in [-1.,1.]:ball("Fluff trim",Vector3(e*.015,.066,.006),Vector3(.012,.014,.010),7)
				for e in [-1.,1.]:ball("Eyes",Vector3(e*.008,.048,.017),Vector3(.004,.005,.003),6))
			bow("Satin piping",X(Vector3(0,.172,.154),Vector3(-16,0,0)),.095)
			sleeves("Knit cotton","","Satin piping",.092)
		"macaron":
			bodice("Satin bodice")
			for i in 3:
				var y:=.030-.050*i
				var r:=.196+.026*i
				var part:String=["Macaron pink","Macaron mint","Macaron lemon"][i]
				for e in [-1.,1.]:
					cord(part,range(60).map(func(k):return around(r,TAU*k/60.,y+e*.013)),.0195,true,10,.62)
					fluff(part,range(30).map(func(k):return around(r+.014,TAU*k/30.,y+e*.0055)),.0105)
				cord("Cream",range(60).map(func(k):return around(r+.004,TAU*k/60.,y)),.013,true,8)
				skirt(part,[y+.028,y-.026,r-.012,r-.004,8,.0,1.])
				for k in 14:ball("Gold leaf",around(r+.017,TAU*(k+.3*i)/14.,y+.016),Vector3(.010,.004,.010),6)
			for i in 3:put(X(around(body(.15)+.018,(i-1)*.36,.150-.012*absf(i-1.)),Vector3(80,0,0)),func():
				for e in [-1.,1.]:ball(["Macaron mint","Macaron pink","Macaron lemon"][i],Vector3(0,e*.007,0),Vector3(.036,.013,.036),12)
				ball("Cream",Vector3.ZERO,Vector3(.034,.009,.034),10))
			bow("Satin ribbon",X(Vector3(0,.062,.186)),.15,"Gold leaf")
			sleeves("Satin bodice","Cream","Satin ribbon")
		"peacock":
			bodice("Satin bodice")
			var s:=[.05,-.105,WAIST+.006,.245,12,.02,.75]
			skirt("Satin bodice",s)
			for row in 4:
				var n:int=[20,18,16,14][row]
				for i in n:
					var g:=TAU*(i+.5*(row%2))/n
					put(lie(around([.250,.232,.214,.198][row],g,[-.020,.006,.032,.056][row]),Vector3(sin(g),.26,cos(g)),1.,180.),func():
						petal("Feathers" if row%2 else "Feathers light",X(Vector3.ZERO),.070,.088,.12,.15)
						ball("Gold eyes",Vector3(0,.060,.016),Vector3(.036,.040,.007),9)
						ball("Blue eyes",Vector3(0,.058,.020),Vector3(.022,.026,.007),8)
						ball("Glow dots",Vector3(0,.054,.024),Vector3(.010,.012,.004),6))
			for i in 9:feather("Feathers light","Gold eyes",lie(around(body(.165)+.010,(i-4)*.26,.165),Vector3((i-4)*.24,.5,1),1.,180.+(i-4)*9.),.060)
			pad("Blue eyes","drop",X(Vector3(0,.148,.166),Vector3(-10,0,0)),Vector2(.034,.040),.014,30)
			sleeves("Satin bodice","Feathers light","Gold eyes")
		_:super(id)

func hat(id:String)->void:
	on("Head")
	match id:
		"goldcrown":
			at=X(Vector3(-.01,.205,.050),Vector3(10,0,2))
			turn("Velvet cap",[Vector2(0,.120),Vector2(.080,.112),Vector2(.132,.070),Vector2(.138,.020)],48,0,0.)
			turn("Gold crown",[Vector2(.142,.0),Vector2(.150,.010),Vector2(.150,.030),Vector2(.144,.042)],60)
			fluff("Fluff ermine",ring(.150,36),.030)
			for i in 16:ball("Ermine spots",Vector3(sin(TAU*i/16.)*.166,.002,cos(TAU*i/16.)*.166),Vector3(.007,.012,.006),5)
			for i in 8:
				var g:=TAU*i/8.
				var p:=Vector3(sin(g),0,cos(g))
				cord("Gold crown",smooth([p*.147+Vector3(0,.035,0),p*.162+Vector3(0,.085,0),p*.110+Vector3(0,.140,0),p*.020+Vector3(0,.150,0)]),[.010,.007,.007],false,8)
				ball("Pearl beads",p*.164+Vector3(0,.086,0),Vector3.ONE*.020,8)
				put(lie(p*.154+Vector3(0,.024,0),p),func():pad("Glass rubies" if i%2 else "Glass sapphires","drop" if i%2 else "circle",X(Vector3.ZERO),Vector2(.024,.028),.012,24))
			ball("Gold crown",Vector3(0,.166,0),Vector3.ONE*.036,10)
			pad("Gold crown","heart",X(Vector3(0,.200,0)),Vector2(.048,.046),.012,36,true)
		"partyhat":
			at=X(Vector3(-.045,.225,.105),Vector3(20,0,8))
			for k in 8:sheet("Stripes" if k%2 else "Satin cone",range(13).map(func(i):return PackedVector3Array(range(5).map(func(j):
				var t=i/12.
				var a=TAU*(k+j/4.)/8.+t*1.6
				return Vector3(sin(a),0,cos(a))*lerpf(.004,.092,t)+Vector3(0,.235*(1.-t),0)))),false)
			fluff("Pompoms",[Vector3(0,.245,0)],.052)
			for i in 9:ball("Pompoms",Vector3(sin(i*2.4),cos(i*2.4),sin(i*1.3))*.022+Vector3(0,.245,0),Vector3.ONE*.028,7)
			fluff("Pompoms",ring(.094,26),.022)
			for i in 14:star("Glow confetti",lie(Vector3(sin(i*2.4),0,cos(i*2.4))*(.088-.0055*i)+Vector3(0,.020+.0142*i,0),Vector3(sin(i*2.4),.35,cos(i*2.4)),1.,i*40.),.022)
			for i in 8:
				var g:=TAU*i/8.+.2
				ribbon("Satin curls",range(18).map(func(k):return Vector3(sin(g),0,cos(g))*(.098+.012*sin(k*.9))+Vector3(.010*cos(k*.9),-.004*k,0)),.009,Vector3(sin(g),0,cos(g)))
		"catears":
			band("Satin band",.10,.012)
			for s in [-1.,1.]:
				put(lie(hood(Vector3(s*.40-.06,1.,.26),-.006),Vector3(0,.12,1),1.,-s*20.),func():
					for q in [["Fluff ears",.130,.150,.0,.034],["Satin lining",.080,.098,.012,.024]]:
						sheet(q[0],range(9).map(func(i):
							var t=i/8.
							var half=q[1]*.5*pow(1.-t,.72)
							return PackedVector3Array(range(12).map(func(j):
								var a=TAU*j/12.
								return Vector3(cos(a)*half,t*q[2],q[3]+sin(a)*q[4]*.5*pow(1.-t,.5))))))
					fluff("Fluff tufts",[Vector3(-.020,.014,.024),Vector3(0,.022,.026),Vector3(.020,.014,.024)],.024)
					bow("Satin bow",X(Vector3(s*.046,.006,.028),Vector3(0,0,s*10.)),.085,"Gold bell",.4)
					ball("Gold bell",Vector3(s*.046,-.018,.040),Vector3.ONE*.024,10))
		"chef":
			at=X(Vector3(-.030,.205,.075),Vector3(14,0,5))
			turn("Cotton hat",[Vector2(.118,.0),Vector2(.122,.030),Vector2(.120,.066)],60,20,.01)
			for i in 12:
				var g:=TAU*i/12.
				ball("Cotton hat",Vector3(sin(g)*.095,.112+.008*sin(i*2.),cos(g)*.095),Vector3(.110,.110,.110),11)
			ball("Cotton hat",Vector3(0,.140,0),Vector3(.210,.110,.210),14)
			cord("Satin ribbon",ring(.1235,60).map(func(p):return p+Vector3(0,.018,0)),.007,true,8)
			put(X(Vector3(0,.034,.124)),func():
				pad("Strawberry","heart",X(Vector3.ZERO),Vector2(.052,.048),.012,36)
				for i in 7:ball("Seeds",Vector3((i%3-1)*.012,.008-.010*(i/3),.012),Vector3(.004,.006,.003),5))
			for s in [-1.,1.]:put(X(Vector3(s*.052,.036,.112),Vector3(0,s*26.,-s*35.)),func():
				cord("Silver whisk",[Vector3(0,-.030,.006),Vector3(0,.008,.006)],.0030,false,6)
				for k in 3:cord("Silver whisk",smooth([Vector3(0,.008,.006),Vector3((k-1)*.012,.024,.008),Vector3(0,.040,.006),Vector3(-(k-1)*.012,.024,.004),Vector3(0,.008,.006)]),.0014,false,5))
		"nightcap":
			at=X(Vector3(-.02,.170,.040),Vector3(8,0,3))
			var path:=smooth([Vector3(0,.02,0),Vector3(-.01,.11,0),Vector3(-.06,.19,.01),Vector3(-.15,.20,.04),Vector3(-.23,.13,.08),Vector3(-.26,.04,.11)],7)
			for k in 8:
				var rows:=[]
				for i in path.size():
					var t:=i/float(path.size()-1)
					var r:=lerpf(.178,.018,pow(t,.62))
					var dir:Vector3=(path[mini(i+1,path.size()-1)]-path[maxi(i-1,0)]).normalized()
					var side:=dir.cross(Vector3.BACK).normalized()
					rows.append(PackedVector3Array(range(6).map(func(j):
						var a=TAU*(k+j/5.)/8.
						return path[i]+(side*cos(a)+side.cross(dir)*sin(a)*.88)*r)))
				sheet("Knit cap" if k%2 else "Knit stripes",rows,false)
			fluff("Fluff trim",ring(.182,40,.88).map(func(p):return p+Vector3(0,.014,0)),.040)
			for i in 12:ball("Fluff trim",path[-1]+Vector3(sin(i*2.4),cos(i*2.4),sin(i*1.3))*.026,Vector3.ONE*.036,7)
			moon("Glow moon",X(Vector3(.040,.090,.150),Vector3(-34,8,-20)),.070)
			for q in [[-.030,.075,.166,.028],[-.055,.120,.128,.022],[.090,.060,.146,.020]]:star("Glow stars",X(Vector3(q[0],q[1],q[2]),Vector3(-30,q[0]*200.,q[0]*400.)),q[3])
		"friedegg":
			at=X(Vector3(-.040,.232,.090),Vector3(22,0,8))
			sheet("Porcelain egg",range(10).map(func(i):
				var t=i/9.
				return PackedVector3Array(range(64).map(func(j):
					var a=TAU*j/64.
					var r=(.135+.016*sin(a*3.)+.010*cos(a*5.+1.))*t
					return Vector3(sin(a)*r,.028*sqrt(maxf(0.,1.-t*t))-.030*t*t,cos(a)*r)))))
			ball("Glass yolk",Vector3(.010,.030,.008),Vector3(.104,.074,.104),18)
			ball("Yolk",Vector3(.010,.026,.008),Vector3(.096,.066,.096),16)
			ball("Shine",Vector3(-.012,.062,.022),Vector3(.022,.008,.014),7,Vector3(-20,0,20))
			look(Vector3(.010,.036,.0585),.016,.012)
			for s in [-1.,1.]:put(X(Vector3(s*.095,.0,-.050),Vector3(0,s*50.,0)),func():cord("Bacon",range(24).map(func(k):return Vector3((k-12)*.007,.012+.010*sin(k*.9),0)),.017,false,8,.3);cord("Bacon fat",range(24).map(func(k):return Vector3((k-12)*.007,.0165+.010*sin(k*.9),.0)),.006,false,6,.5))
			for i in 9:leaf("Parsley",X(Vector3(.088+.012*sin(i*2.4),-.004,.062+.012*cos(i*2.4)),Vector3(-50.,i*40.,0)),.030)
		"propeller":
			at=X(Vector3(-.030,.175,.060),Vector3(12,0,5))
			for k in 6:sheet(["Red panel","Yellow panel","Blue panel"][k%3],range(9).map(func(i):return PackedVector3Array(range(7).map(func(j):
				var u=PI*.5*i/8.
				var a=TAU*(k+j/6.)/6.
				return Vector3(sin(a)*sin(u)*.165,cos(u)*.125,cos(a)*sin(u)*.150)))),false)
			for k in 6:cord("Stitches",range(9).map(func(i):
				var u=PI*.5*i/8.
				return Vector3(sin(TAU*k/6.)*sin(u)*.166,cos(u)*.126,cos(TAU*k/6.)*sin(u)*.151)),.0026,false,5)
			sheet("Red panel",range(5).map(func(i):return PackedVector3Array(range(17).map(func(j):
				var a=lerpf(-1.1,1.1,j/16.)
				return Vector3(sin(a)*(.163+.016*i),.004-.007*i*cos(a),cos(a)*(.148+.026*i*cos(a)))))),false)
			cord("Stitches",ring(.166,48,.91),.005,true,6)
			cord("Gold pin",[Vector3(0,.12,0),Vector3(0,.172,0)],.005,false,8)
			on("Head","spin",Vector3(-.012,.345,.098))
			ball("Gold pin",Vector3.ZERO,Vector3.ONE*.024,9)
			for s in 3:petal(["Yellow panel","Red panel","Blue panel"][s],X(Vector3.ZERO,Vector3(0,120.*s,0))*X(Vector3.ZERO,Vector3(-90,18,0)),.052,.120,.06)
		"flowerpot":
			at=X(Vector3(-.045,.220,.100),Vector3(20,0,8))
			turn("Terracotta",[Vector2(0,0),Vector2(.062,.002),Vector2(.078,.060),Vector2(.084,.082)],40)
			turn("Terracotta",[Vector2(.084,.074),Vector2(.097,.076),Vector2(.099,.104),Vector2(.088,.106)],40)
			ball("Soil",Vector3(0,.098,0),Vector3(.170,.034,.170),14)
			look(Vector3(0,.040,.074),.019,.015)
			for q in [[0.,0.,.155,.115,"Petals pink"],[-.045,.015,.110,.080,"Petals yellow"],[.048,.010,.105,.084,"Petals lilac"]]:
				var top:=Vector3(q[0]*1.5,.098+q[2],q[1]+.012)
				cord("Leaves",smooth([Vector3(q[0]*.6,.10,q[1]),Vector3(q[0]*.7,.10+q[2]*.5,q[1]-.004),top]),.0045,false,7)
				daisy(q[4],"Flower hearts",X(top,Vector3(-12,q[0]*260.,0)),q[3],8)
				for s in [-1.,1.]:leaf("Leaves",X(Vector3(q[0]*.7,.105+q[2]*.3,q[1]),Vector3(10,0,-s*62.)),.050)
			for i in 9:petal("Leaves",X(Vector3(sin(TAU*i/9.)*.070,.104,cos(TAU*i/9.)*.070),Vector3(0,40.*i,0))*X(Vector3.ZERO,Vector3(35,0,0)),.010,.034,.1,1.)
		"snowglobe":
			at=X(Vector3(-.040,.220,.095),Vector3(18,0,7))
			turn("Velvet base",[Vector2(0,0),Vector2(.092,.0),Vector2(.098,.016),Vector2(.084,.036),Vector2(.080,.044)],48)
			for r in [[.099,.012],[.084,.040]]:cord("Gold rim",ring(r[0],48).map(func(p):return p+Vector3(0,r[1],0)),.0045,true,7)
			for i in 8:star("Gold rim",lie(Vector3(sin(TAU*i/8.)*.094,.026,cos(TAU*i/8.)*.094),Vector3(sin(TAU*i/8.),.3,cos(TAU*i/8.))),.022)
			ball("Glass globe",Vector3(0,.120,0),Vector3.ONE*.190,20)
			ball("Fluff snow",Vector3(0,.056,0),Vector3(.140,.044,.140),12)
			for k in 3:turn("Fir tree",[Vector2(0,.150-.024*k),Vector2(.020+.007*k,.118-.022*k),Vector2(.030+.009*k,.100-.022*k)].map(func(q):return q+Vector2(0,.024)),24,8,.12)
			star("Glow snow",X(Vector3(0,.182,0)),.030)
			for i in 16:ball("Glow snow",Vector3(sin(i*2.4)*.066,.080+.0055*i,cos(i*2.4)*.066*(1.-.02*i)),Vector3.ONE*(.006+.003*(i%2)),5)
			for i in 9:ball("Baubles",Vector3(sin(i*2.4),0,cos(i*2.4))*(.042-.003*i)+Vector3(0,.086+.008*i,0),Vector3.ONE*.009,6)
		_:super(id)

func halo(id:String)->void:
	if id not in ["sunburst","candyring","butterflyring","snowring","moonphases"]:
		super(id)
		return
	on("Head","spin",Vector3(0,.42,-.03))
	var R:=.25
	match id:
		"sunburst":
			cord("Gold ring",ring(R*.92,72),.009,true,10)
			cord("Glow rays",ring(R,72),.005,true,8)
			for i in 24:
				var g:=TAU*i/24.
				var n:=Vector3(sin(g),0,cos(g))
				crystal("Glow rays" if i%2 else "Gold ring",Transform3D(Basis(Quaternion(Vector3.UP,(n+Vector3(0,.25,0)).normalized())),n*R),.017,.105 if i%2==0 else .062)
			beads("Pearl beads",ring(R*.92,240).map(func(p):return p+Vector3(0,.010,0)),24,.013)
		"candyring":
			for i in 48:cord("Candy swirl" if i%2 else "Candy white",[Vector3(sin(TAU*i/48.),-.03,cos(TAU*i/48.))*R,Vector3(sin(TAU*(i+1.)/48.),.03,cos(TAU*(i+1.)/48.))*R],.017,false,8)
			for i in 6:
				var g:=TAU*i/6.
				var n:=Vector3(sin(g),0,cos(g))
				if i%2:candy(lie(n*(R+.022),n,1.,25.),.066)
				else:gumdrop("Gumdrops",X(n*R+Vector3(0,.012,0)),.070)
		"butterflyring":
			cord("Glow ring",ring(R,72),.0055,true,8)
			for i in 9:
				var g:=TAU*i/9.
				var n:=Vector3(sin(g),.25,cos(g))
				butterfly("Glass wings" if i%2 else "Glass wings pink","Glass wings pink" if i%2 else "Glass wings","Gold veins",lie(Vector3(sin(g),.012*sin(i*2.),cos(g))*R+n*.012,n,1.,18.*sin(i*2.)),.105 if i%2==0 else .075)
		"snowring":
			cord("Glow core",ring(R,72),.006,true,8)
			for i in 10:
				var g:=TAU*i/10.
				var n:=Vector3(sin(g),0,cos(g))
				snowflake("Silver flakes",lie(n*(R+.006),n,1.,i*17.),.112 if i%2==0 else .070)
				crystal("Glass icicles",X(n*R,Vector3(180,0,0)),.013,.050+.022*(i%3))
		"moonphases":
			cord("Gold chain",ring(R,72),.0045,true,8)
			for i in 10:
				var g:=TAU*i/10.
				var n:=Vector3(sin(g),0,cos(g))
				var x:=lie(n*(R+.006),n)
				if i%5==0:ball("Glow moon",n*(R+.006),Vector3.ONE*.074,14)
				else:
					moon("Glow moon",x*X(Vector3.ZERO,Vector3(0,0,0 if i<5 else 180)),.078)
				star("Glow stars",lie(Vector3(sin(g+.31),0,cos(g+.31))*R,Vector3(sin(g+.31),0,cos(g+.31))),.026)
				beads("Pearl beads",range(4).map(func(k):return Vector3(sin(g+.31),0,cos(g+.31))*R+Vector3(0,-.022-.012*k,0)),4,.008)

func neck(id:String)->void:
	on("Body")
	var line:=func(r:float,y:float,dip:float,n:int)->Array:return range(n).map(func(i):return around(r,TAU*i/n,y-dip*pow(maxf(0.,cos(TAU*i/n)),3.)))
	match id:
		"bowtie":
			cord("Satin collar",line.call(.166,.164,.004,72),.010,true,8,.6)
			put(X(Vector3(0,.142,.168),Vector3(-8,0,0)),func():
				for s in [-1.,1.]:
					pad("Satin bowtie","heart",X(Vector3(s*.046,0,.0),Vector3(0,0,-s*90.)),Vector2(.100,.092),.020,44)
					for i in 7:ball("Dots",Vector3(s*(.030+.014*(i%3)),(i/3-1)*.018+.004*(i%2),.0215-.004*absf(i/3-1.)),Vector3(.008,.008,.003),6)
				pad("Gold button","circle",X(Vector3(0,0,.010)),Vector2(.032,.034),.012,24)
				pad("Dots","heart",X(Vector3(0,0,.020)),Vector2(.014,.013),.004,20))
		"lei":
			for i in 22:
				var g:=TAU*i/22.
				var n:=Vector3(sin(g),.45,cos(g))
				blossom(["Petals pink","Petals yellow","Petals white"][i%3],"Flower hearts",lie(around(.180,g,.152-.040*pow(maxf(0.,cos(g)),3.)),n,1.,i*47.),.074)
				leaf("Leaves",lie(around(.178,g+.14,.142-.040*pow(maxf(0.,cos(g)),3.)),n,1.,150.+i*30.),.040)
		"medal":
			for s in [-1.,1.]:ribbon("Satin ribbon" if s<0. else "Satin stripe",smooth([around(.140,s*1.2,.180),around(.172,s*.55,.140),Vector3(s*.010,.082,.180)]),.026)
			put(X(Vector3(0,.052,.186)),func():
				pad("Gold medal","scallop",X(Vector3.ZERO),Vector2(.080,.080),.010,64,true)
				cord("Gold medal",ring(.031,40).map(func(p):return Vector3(p.x,p.z,.009)),.0025,true,6)
				pad("Glow star","star",X(Vector3(0,0,.008)),Vector2(.042,.042),.010,40)
				for i in 10:ball("Pearl beads",Vector3(sin(TAU*i/10.),cos(TAU*i/10.),0)*.036+Vector3(0,0,.006),Vector3.ONE*.006,5))
		"bib":
			put(X(Vector3(0,.092,.176),Vector3(-6,0,0)),func():
				pad("Lace","scallop",X(Vector3(0,0,-.004)),Vector2(.190,.150),.008,72)
				pad("Cotton bib","circle",X(Vector3.ZERO),Vector2(.164,.126),.010,48)
				ball("Fluff duck",Vector3(0,-.004,.010),Vector3(.066,.056,.020),12)
				ball("Beak",Vector3(0,-.010,.022),Vector3(.022,.011,.010),8)
				look(Vector3(0,.004,.0200),.016,.008,false)
				for s in [-1.,1.]:pad("Hearts","heart",X(Vector3(s*.054,-.002,.008)),Vector2(.018,.017),.005,24))
			bow("Satin ribbon",X(Vector3(0,.158,.176),Vector3(-12,0,0)),.095)
		"camera":
			for s in [-1.,1.]:cord("Straps",smooth([around(.140,s*1.3,.182),around(.176,s*.6,.120),Vector3(s*.050,.066,.186)]),.006,false,8,.5)
			put(X(Vector3(0,.046,.194)),func():
				pad("Camera","square",X(Vector3(0,0,-.012)),Vector2(.112,.076),.030,48,true)
				pad("Camera trim","square",X(Vector3(0,.026,.004)),Vector2(.100,.018),.016,32)
				cord("Silver lens",ring(.025,36).map(func(p):return Vector3(p.x,p.z-.006,.018)),.006,true,8)
				ball("Glass lens",Vector3(0,-.006,.016),Vector3(.044,.044,.022),12)
				ball("Glow flash",Vector3(.036,.026,.018),Vector3(.018,.012,.008),7)
				ball("Buttons",Vector3(-.034,.042,0),Vector3(.020,.010,.018),8)
				pad("Buttons","heart",X(Vector3(-.038,-.018,.018)),Vector2(.018,.017),.005,24))
		"keylocket":
			beads("Gold chain",line.call(.174,.158,.040,260),90,.0065)
			put(X(Vector3(0,.076,.182)),func():
				cord("Gold key",outline("heart",48).map(func(p):return Vector3(p.x*.050,p.y*.046+.016,0)),.0048,true,8)
				cord("Gold key",[Vector3(0,-.008,0),Vector3(0,-.062,0)],.0045,false,8)
				for k in 2:pad("Gold key","square",X(Vector3(.011,-.044-.014*k,0)),Vector2(.018-.004*k,.008),.004,20,true)
				ball("Glass gem",Vector3(0,.016,.002),Vector3(.020,.020,.010),9)
				for s in [-1.,1.]:petal("Pearl wings",X(Vector3(s*.024,.012,-.002),Vector3(0,0,-s*62.)),.024,.046,.05,.4))
		_:super(id)

func face(id:String)->void:
	on("Head")
	var z:=.262
	var eye:=.155
	match id:
		"flowershades":
			for s in [-1.,1.]:
				for i in 9:petal("Petals",X(Vector3(s*eye,-.080,z-.006),Vector3(0,0,40.*i))*X(Vector3(0,.052,0),Vector3(12,0,0)),.050,.052,.12)
				cord("Gold frames",ring(.060,40).map(func(p):return Vector3(p.x+s*eye,p.z-.080,z+.002)),.0055,true,8)
				pad("Glass lenses","circle",X(Vector3(s*eye,-.080,z)),Vector2(.116,.116),.006,40)
				ball("Pearl beads",Vector3(s*(eye+.040),-.044,z+.008),Vector3.ONE*.012,7)
				cord("Gold frames",smooth([Vector3(s*(eye+.085),-.070,z-.012),Vector3(s*.300,-.060,.200),Vector3(s*.345,-.050,.080)]),.0045,false,8)
			cord("Gold frames",smooth([Vector3(-eye+.060,-.072,z),Vector3(0,-.060,z+.010),Vector3(eye-.060,-.072,z)]),.0050,false,8)
		"sleepmask":
			# Pushed up on her forehead, so her eyes stay open.
			at=X(Vector3(0,.145,.0))
			for s in [-1.,1.]:
				put(lie(Vector3(s*.082,-.012,.226),Vector3(s*.42,.36,1.)),func():
					pad("Satin mask","circle",X(Vector3.ZERO),Vector2(.176,.118),.022,48)
					cord("Lace",ring(.5,48).map(func(p):return Vector3(p.x*.176,p.z*.118,.002)),.0055,true,7)
					cord("Lashes",range(13).map(func(k):return Vector3((k-6)*.0085,-.006-.016*cos((k-6)*.25),.0225)),.0032,false,6)
					for k in 4:cord("Lashes",[Vector3((k-1.5)*.024,-.020,.0215),Vector3((k-1.5)*.031,-.035,.0185)],[.0028,.002,.001],false,5))
			bow("Satin bow",X(Vector3(0,.022,.236),Vector3(-22,0,0)),.095)
			for s in [-1.,1.]:cord("Lace",range(12).map(func(k):return hood(Vector3(sin(.44+.14*k)*s,.42-.012*k,cos(.44+.14*k)),.006)-Vector3(0,.145,0)),.008,false,8,.4)
		"goggles":
			at=X(Vector3(0,.150,0))
			for s in [-1.,1.]:
				put(lie(Vector3(s*.086,-.008,.214),Vector3(s*.42,.38,1.)),func():
					for k in 2:cord("Brass" if k else "Leather",ring(.056-.004*k,40).map(func(p):return Vector3(p.x,p.z,.008+.012*k)),.012-.003*k,true,9)
					pad("Glass lenses","circle",X(Vector3(0,0,.012)),Vector2(.100,.100),.016,36)
					for k in 6:ball("Brass",Vector3(sin(TAU*k/6.),cos(TAU*k/6.),0)*.060+Vector3(0,0,.014),Vector3.ONE*.009,6))
				cord("Leather",range(12).map(func(k):return hood(Vector3(sin(.44+.14*k)*s,.42-.012*k,cos(.44+.14*k)),.006)-Vector3(0,.150,0)),.013,false,8,.4)
			cord("Brass",[Vector3(-.036,.004,.232),Vector3(0,.010,.238),Vector3(.036,.004,.232)],.008,false,8)
			star("Glow star",X(Vector3(0,.018,.246),Vector3(-20,0,0)),.040)
		"moonspecs":
			for s in [-1.,1.]:
				cord("Gold frames",ring(.068,44).map(func(p):return Vector3(p.x+s*eye,p.z-.080,z)),.0045,true,8)
				pad("Glass lenses","circle",X(Vector3(s*eye,-.080,z-.002)),Vector2(.134,.134),.006,40)
				moon("Gold frames",X(Vector3(s*(eye+.044),-.080,z+.008),Vector3(0,0,180 if s>0. else 0)),.130)
				for k in 3:
					beads("Gold frames",range(4+k).map(func(i):return Vector3(s*(eye+.020+.026*k),-.158-.009*i+.012*k,z)),4+k,.0050)
					star("Glow stars",X(Vector3(s*(eye+.020+.026*k),-.158-.009*(4+k)+.012*k-.008,z)),.022)
				cord("Gold frames",smooth([Vector3(s*(eye+.068),-.074,z),Vector3(s*.300,-.060,.200),Vector3(s*.345,-.050,.080)]),.0040,false,8)
			cord("Gold frames",smooth([Vector3(-eye+.068,-.074,z),Vector3(0,-.060,z+.010),Vector3(eye-.068,-.074,z)]),.0045,false,8)
		_:super(id)

func clip(id:String)->void:
	on("Head")
	var d:=Vector3(-.72,.62,.62)
	at=lie(hood(d,.010),d+Vector3(.12,0,.25))
	match id:
		"rainbowclip":
			for i in 4:cord(["Red arc","Yellow arc","Green arc","Blue arc"][i],range(19).map(func(k):return Vector3(cos(PI*k/18.),sin(PI*k/18.),0)*(.076-.015*i)+Vector3(0,-.014,.018)),.0085,false,9)
			for s in [-1.,1.]:puff("Fluff clouds",Vector3(s*.056,-.020,.024),Vector3(.070,.048,.036),9)
			for i in 3:star("Glow stars",X(Vector3((i-1)*.050,.078-.018*absf(i-1.),.026),Vector3(0,0,i*25.)),.026)
		"bearclip":
			ball("Fluff bear",Vector3(0,0,.022),Vector3(.116,.100,.056),16)
			for s in [-1.,1.]:
				ball("Fluff bear",Vector3(s*.044,.044,.018),Vector3(.046,.046,.026),11)
				ball("Muzzle",Vector3(s*.044,.044,.027),Vector3(.026,.026,.014),9)
			ball("Muzzle",Vector3(0,-.014,.046),Vector3(.050,.036,.020),11)
			ball("Eyes",Vector3(0,-.006,.057),Vector3(.014,.010,.007),8)
			look(Vector3(0,.010,.049),.027,.012,false)
			cord("Eyes",[Vector3(-.009,-.022,.055),Vector3(0,-.016,.0565),Vector3(.009,-.022,.055)],.0014,false,5)
			bow("Satin bow",X(Vector3(0,-.054,.030)),.095)
		"flakeclip":
			snowflake("Silver flakes",X(Vector3(0,.010,.020)),.150)
			snowflake("Glow flakes",X(Vector3(.062,-.046,.022),Vector3(0,0,20)),.075)
			for i in 6:crystal("Glass ice",X(Vector3(0,.010,.022),Vector3(0,0,60.*i+30.)),.012,.050)
			for i in 3:beads("Pearl beads",range(5+i).map(func(k):return Vector3(-.030+.030*i,-.056-.012*k,.018)),5+i,.010)
		"featherclip":
			for q in [[-24.,.170,"Feathers"],[0.,.200,"Feathers light"],[24.,.160,"Feathers"]]:feather(q[2],"Gold shafts",X(Vector3(0,-.030,.014),Vector3(0,0,q[0]-20.)),q[1])
			daisy("Petals","Gold shafts",X(Vector3(.006,-.032,.026)),.074,11)
			for i in 3:cord("Satin cords",smooth([Vector3((i-1)*.012,-.040,.020),Vector3((i-1)*.022,-.080,.022),Vector3((i-1)*.020,-.112,.016)]),.0026,false,5);ball("Beads",Vector3((i-1)*.020,-.116,.016),Vector3.ONE*.015,8)
		"buttonclip":
			for q in [[-.034,.016,.074,"Buttons pink"],[.036,.024,.060,"Buttons yellow"],[.006,-.040,.066,"Buttons blue"],[.064,-.026,.040,"Buttons pink"]]:
				put(X(Vector3(q[0],q[1],.014+.08*absf(q[0])),Vector3(0,0,q[0]*700.)),func():
					pad(q[3],"circle",X(Vector3.ZERO),Vector2(q[2],q[2]),.008,32)
					cord(q[3],ring(q[2]*.44,30).map(func(p):return Vector3(p.x,p.z,.005)),q[2]*.065,true,7)
					for k in 4:ball("Threads",Vector3(-1. if k%2 else 1.,-1. if k<2 else 1.,0)*q[2]*.09+Vector3(0,0,.0085),Vector3.ONE*q[2]*.09,5)
					for s in [-1.,1.]:cord("Threads",[Vector3(-.09,-.09*s,0)*q[2]+Vector3(0,0,.010),Vector3(.09,.09*s,0)*q[2]+Vector3(0,0,.010)],q[2]*.025,false,5))
			bow("Satin bow",X(Vector3(-.010,.058,.014)),.090)
		"sushiclip":
			for s in 2:put(X(Vector3(-.036+.076*s,.010-.030*s,.030),Vector3(8,0,12.-30.*s)),func():
				ball("Rice",Vector3(0,-.008,0),Vector3(.078,.038,.044),12)
				for i in 22:ball("Rice",Vector3(sin(i*2.4)*.034,-.010+.012*cos(i*1.7),.016*cos(i*2.4)),Vector3(.013,.008,.009),5,Vector3(0,0,i*40.))
				for k in 5:ball("Salmon" if s==0 else "Egg roll",Vector3((k-2)*.0165,.013-.0012*(k-2)*(k-2),0),Vector3(.0195,.020,.050),8)
				for k in 4:cord("Salmon lines",[Vector3((k-1.5)*.0165-.003,.022,.014),Vector3((k-1.5)*.0165+.003,.014,.0245)],.0014,false,5)
				cord("Seaweed",ring(.026,24).map(func(p):return Vector3(0,p.x-.002,p.z*.98)),.006,true,6)
				look(Vector3(0,-.010,.0225),.012,.0075))
			for i in 5:leaf("Wasabi leaf",X(Vector3(-.020+.012*i,-.040,.010),Vector3(10,0,(i-2)*-24.)),.046)
		_:super(id)

func wrist(id:String)->void:
	if id not in ["watch","bells","leafcuffs","ribboncuffs","candybands"]:
		super(id)
		return
	for s in ["L","R"]:
		on("Forearm_"+s)
		var side:=-1. if s=="L" else 1.
		at=Transform3D(Basis(Quaternion(Vector3.DOWN,Vector3(side*.52,-.72,.46).normalized())),Vector3(side*.004,-.002,.004))
		var r:=.073
		match id:
			"watch":
				cord("Leather",ring(r+.002),.011,true,8,.5)
				if s=="L":put(X(Vector3(0,0,r+.010)),func():
					for e in [-1.,1.]:ball("Gold case",Vector3(e*.022,.022,.0),Vector3(.018,.018,.012),8)
					pad("Gold case","circle",X(Vector3.ZERO),Vector2(.062,.062),.012,36)
					pad("Dial","circle",X(Vector3(0,0,.006)),Vector2(.050,.050),.009,32)
					for k in 12:ball("Hands",Vector3(sin(TAU*k/12.),cos(TAU*k/12.),0)*.019+Vector3(0,0,.0105),Vector3.ONE*(.0036 if k%3 else .0055),5)
					cord("Hands",[Vector3(0,0,.0165),Vector3(0,.013,.0150)],.0016,false,5);cord("Hands",[Vector3(0,0,.0165),Vector3(.010,-.004,.0150)],.0018,false,5))
				else:
					for i in 7:pad("Gold case","heart",lie(Vector3(sin((i-3)*.42),0,cos((i-3)*.42))*(r+.010),Vector3(sin((i-3)*.42),0,cos((i-3)*.42))),Vector2(.020,.019),.006,24)
			"bells":
				cord("Satin cord",ring(r+.002),.0060,true,8)
				for i in 9:
					var g:=TAU*i/9.
					var p:=Vector3(sin(g),0,cos(g))*(r+.010)+Vector3(0,-.014,0)
					ball("Gold bells" if i%2 else "Silver bells",p,Vector3.ONE*.025,10)
					cord("Bell slots",[p+Vector3(cos(g),0,-sin(g))*.008+Vector3(sin(g),0,cos(g))*.0105+Vector3(0,-.004,0),p-Vector3(cos(g),0,-sin(g))*.008+Vector3(sin(g),0,cos(g))*.0105+Vector3(0,-.004,0)],.0014,false,5)
				bow("Satin cord",X(Vector3(0,.006,r+.012)),.060)
			"leafcuffs":
				cord("Vine",ring(r+.002),.0050,true,7)
				for i in 14:
					var g:=TAU*i/14.
					leaf("Leaves" if i%2 else "Leaves light",lie(Vector3(sin(g),0,cos(g))*(r+.001),Vector3(sin(g),.35,cos(g)),1.,180.+20.*sin(i*2.)),.046)
					if i%2:ball("Berries",Vector3(sin(g),0,cos(g))*(r+.009)+Vector3(0,.006,0),Vector3.ONE*.014,8)
			"ribboncuffs":
				for k in 5:ribbon("Satin ribbon" if k%2 else "Satin light",range(25).map(func(i):
					var g=TAU*i/24.
					return Vector3(sin(g),0,cos(g))*(r+.004)+Vector3(0,.022-.011*k+.009*sin(g),0)),.014,Vector3.UP.lerp(Vector3.BACK,.2))
				bow("Satin ribbon",X(Vector3(side*.020,.010,r+.014),Vector3(0,side*14.,0)),.095,"Pearl knot",1.5)
			"candybands":
				for i in 20:
					var g:=TAU*i/20.
					ball(["Candy pink","Candy blue","Candy yellow","Candy mint"][i%4],Vector3(sin(g),0,cos(g))*(r+.004),Vector3(.024,.018,.024),9)
				candy(X(Vector3(0,-.010,r+.024),Vector3(0,0,20)),.036)

# A sock over her whole foot, in stripes if there are two parts. Shoes go over it.
func sock(part:String,top:float,part2:="",stripes:=1,off:=.0045)->void:
	for k in stripes:
		sheet(part2 if k%2 else part,range(19 if stripes==1 else 7).map(func(i):return PackedVector3Array(range(56).map(func(j):return sole(lerpf(top,-.083,(k+i/(18. if stripes==1 else 6.))/stripes),TAU*j/56.,off)))),true)
	sheet(part,[PackedVector3Array(range(56).map(func(j):return sole(-.083,TAU*j/56.,off))),PackedVector3Array(range(56).map(func(_j):return Vector3(0,-.083,.02)))])

func leg(id:String)->void:
	for s in ["L","R"]:
		on("Foot_"+s)
		var side:=-1. if s=="L" else 1.
		var round:=func(y:float,off:float,n:int)->Array:return range(n).map(func(i):return sole(y,TAU*i/n,off))
		var face:=func(y:float,a:float,off:=.008)->Transform3D:return lie(sole(y,a,off),Vector3(sin(a),.45,cos(a)))
		match id:
			"stripes":
				sock("Knit light",.092,"Knit stripes",9)
				cord("Knit stripes",round.call(.092,.007,56),.010,true,8)
				pad("Hearts","heart",face.call(.030,0.),Vector2(.060,.056),.012,36)
			"legwarmers":
				for k in 7:cord("Fluff knit" if k%3 else "Fluff bands",round.call(.092-.0155*k,.008+.003*sin(k*1.7),52),.0110,true,8)
				for e in 2:
					cord("Satin cord",[sole(.088,side*(.55+.25*e),.018),sole(.040-.022*e,side*(.55+.25*e),.026)],.0026,false,5)
					fluff("Pompoms",[sole(.030-.022*e,side*(.55+.25*e),.030)],.034)
			"lacesocks":
				sock("Cotton socks",.092)
				for k in 2:frill("Lace",func(a):return sole(.094-.014*k,a,.006),15,.026,.014)
				cord("Satin ribbon",round.call(.094,.008,56),.0055,true,8)
				bow("Satin ribbon",X(sole(.080,0.,.022),Vector3(-14,0,0)),.095,"Pearl beads")
				for i in 26:ball("Pearl beads",sole(.050-.0045*i,TAU*fmod(i*.618,1.),.006),Vector3.ONE*.008,6)
			"starstockings":
				sock("Satin stockings",.094)
				for i in 30:
					var a:=TAU*fmod(i*.618,1.)
					star("Glow stars",lie(sole(.074-.0045*i,a,.006),Vector3(sin(a),.2,cos(a)),1.,i*30.),.022+.012*(i%2))
				cord("Gold trim",round.call(.094,.007,56),.006,true,8)
			"bunnysocks":
				sock("Knit light",.092)
				cord("Knit cuff",round.call(.090,.008,56),.012,true,8)
				put(face.call(-.004,0.,.006),func():
					for e in [-1.,1.]:
						ball("Blush",Vector3(e*.040,-.014,.004),Vector3(.020,.012,.008),8)
						ball("Fluff bunny",Vector3(e*.026,.066,.004),Vector3(.030,.076,.022),10,Vector3(-20,0,-e*10.))
						ball("Blush",Vector3(e*.026,.066,.014),Vector3(.014,.050,.010),8,Vector3(-20,0,-e*10.))
					look(Vector3(0,.004,.004),.026,.014))
			"garters":
				cord("Vine",round.call(.050,.006,60),.005,true,7)
				for i in 13:
					var a:=TAU*i/13.
					var n:=Vector3(sin(a),.35,cos(a))
					var p:=sole(.050,a,.010)
					if i%2:rose("Roses",lie(p,n),.044)
					else:daisy("Daisies","Daisy hearts",lie(p,n),.046,8)
					leaf("Vine",lie(p,n,1.,140.),.036)
				for e in [-1.,1.]:ribbon("Satin ribbon",range(9).map(func(k):return sole(.044-.012*k,side*1.1+e*.10+e*.012*k,.012)),.014,Vector3(side,0,.4))

func glove(id:String)->void:
	for s in ["L","R"]:
		on("Forearm_"+s)
		var side:=-1. if s=="L" else 1.
		var c:=Vector3(side*.012,-.024,.010)
		var axis:=Vector3(side*.52,-.72,.46).normalized()
		var cuff:=Transform3D(Basis(Quaternion(Vector3.DOWN,axis)),Vector3(side*.004,.000,.002))
		var shape:=func(part:String,grow:float)->void:
			# Covers her paw below the cuff.
			var b:=Basis(Quaternion(Vector3.UP,-axis))
			var rows:=[]
			for i in 15:
				var u:=PI*(.15+.85*i/14.)
				rows.append(PackedVector3Array(range(32).map(func(j):
					var a=TAU*j/32.
					return c+b*(Vector3(sin(u)*cos(a),cos(u),sin(u)*sin(a))*Vector3(.0765,.0850,.0790)*grow))))
			sheet(part,rows)
			ball(part,c+Vector3(-side*.050,.000,.046),Vector3(.040,.052,.040),10,Vector3(0,0,side*30.))
		match id:
			"mittens":
				shape.call("Knit mittens",1.07)
				put(cuff,func():
					fluff("Fluff cuff",ring(.076,26),.026)
					snowflake("Silver flakes",X(Vector3(side*.010,-.052,.076),Vector3(14,0,0)),.050))
			"catpaws":
				shape.call("Fluff paws",1.08)
				put(cuff,func():fluff("Fluff paws",ring(.076,24),.028))
				paw("Satin pads",lie(c+axis*.050+Vector3(0,.004,.050),axis+Vector3(0,0,1.1),1.,180.),.062)
				bow("Satin bow",cuff*X(Vector3(side*.03,.006,.080)),.066,"Gold bell",.4)
			"lacegloves":
				shape.call("Satin gloves",1.05)
				put(cuff,func():
					for k in 2:frill("Lace",func(a):return Vector3(sin(a),0,cos(a))*(.074)+Vector3(0,.014-.010*k,0),12,.024,.020)
					beads("Pearl beads",ring(.078,200),26,.009)
					rose("Roses",X(Vector3(0,.0,.084)),.040))
			"boxing":
				shape.call("Shiny leather",1.17)
				put(cuff,func():
					turn("White cuff",[Vector2(.074,.032),Vector2(.080,.014),Vector2(.080,-.010)],36)
					for k in 3:cord("Laces",[Vector3(-.014,.024-.012*k,.081),Vector3(.014,.018-.012*k,.081)],.0026,false,5)
					pad("Glow star","star",X(Vector3(side*.004,-.056,.084),Vector3(12,0,0)),Vector2(.046,.046),.010,40))
			"dinopaws":
				shape.call("Fluff dino",1.09)
				put(cuff,func():cord("Belly",ring(.076,36),.012,true,8))
				for k in 3:ball("Claws",c+axis*.074+Vector3(side*(k-1)*.026,.012*absf(k-1.),.030),Vector3(.020,.026,.022),8)
				for k in 4:petal("Spikes",Transform3D(Basis(Quaternion(Vector3.UP,(Vector3(side*.7,.55,-.1)).normalized())),c+axis*(.045-.030*k)+Vector3(side*.058,.030,-.006)),.030,.034,.05,1.)

func shoe(id:String)->void:
	if id not in ["duckslippers","skates","frogboots","candyboots","sandals","sneakers"]:
		super(id)
		return
	for s in ["L","R"]:
		on("Foot_"+s)
		var side:=-1. if s=="L" else 1.
		var under:=func(part:String,tall:float,off:float)->void:
			sheet(part,range(6).map(func(i):return PackedVector3Array(range(48).map(func(j):return sole(-.0835,TAU*j/48.,off-.004*absf(i-2.5)/2.5)+Vector3(0,tall*i/5.,0)))))
			sheet(part,[PackedVector3Array(range(48).map(func(j):return sole(-.0835,TAU*j/48.,off-.004))),PackedVector3Array(range(48).map(func(_j):return Vector3(0,-.0835,.02)))])
		var edge:=func(rim:Callable,n:int)->Array:return range(n).map(func(i):return rim.call(TAU*i/n))
		match id:
			"duckslippers":
				var rim:=shell("Fluff duck",.044,.026,.014)
				under.call("Beak",.014,.018)
				fluff("Fluff duck",edge.call(rim,28),.024)
				ball("Beak",Vector3(0,-.046,.184),Vector3(.076,.018,.050),11)
				ball("Beak",Vector3(0,-.036,.180),Vector3(.064,.020,.044),11)
				look(Vector3(0,-.012,.172),.034,.016,false)
				for k in 3:petal("Fluff duck",X(Vector3((k-1)*.010,.014,.128),Vector3(-20,0,-(k-1)*26.)),.018,.042,.2,.5)
				for e in [-1.,1.]:petal("Fluff duck",X(Vector3(e*.108,-.020,.030),Vector3(0,e*70.,0))*X(Vector3.ZERO,Vector3(-70,0,0)),.056,.070,.2,.3)
			"skates":
				var rim:=shell("Satin boot",.090,.0,.012)
				under.call("Skate plate",.016,.014)
				cord("Fluff cuff",edge.call(rim,40),.014,true,8)
				for z in [-.060,.110]:
					for e in [-1.,1.]:
						put(X(Vector3(e*.094,-.060,z),Vector3(0,0,90)),func():
							turn("Wheels",[Vector2(0,-.012),Vector2(.022,-.012),Vector2(.026,0),Vector2(.022,.012),Vector2(0,.012)],24)
							star("Glow stars",X(Vector3(0,-e*.013,0),Vector3(90,0,0)),.024))
				ball("Wheels",Vector3(0,-.062,.176),Vector3(.034,.030,.024),10)
				for i in 5:for e in [-1.,1.]:cord("Laces",[sole(-.012+.018*i,e*-.30,.015),sole(-.003+.018*i,0.,.019),sole(.006+.018*i,e*.30,.015)],.0032,false,6)
				bow("Laces",X(Vector3(0,.074,.104),Vector3(-6,0,0)),.080)
				pad("Hearts","heart",lie(sole(.020,side*1.4,.014),Vector3(side,0,.2)),Vector2(.046,.043),.012,32)
			"frogboots":
				var rim:=shell("Shiny frog",.092,.0,.012)
				under.call("Frog belly",.022,.017)
				cord("Shiny frog",edge.call(rim,48),.010,true,8)
				for e in [-1.,1.]:
					ball("Shiny frog",Vector3(e*.042,.006,.128),Vector3(.050,.050,.044),12)
					ball("Porcelain eyes",Vector3(e*.042,.008,.142),Vector3(.036,.036,.026),10)
					ball("Eyes",Vector3(e*.042,.008,.155),Vector3(.016,.020,.008),8)
					ball("Blush",Vector3(e*.058,-.036,.160),Vector3(.024,.014,.012),7)
				cord("Eyes",smooth([Vector3(-.036,-.030,.176),Vector3(-.018,-.042,.182),Vector3(0,-.038,.184),Vector3(.018,-.042,.182),Vector3(.036,-.030,.176)]),.0024,false,6)
			"candyboots":
				var n:=10
				for k in n:sheet("Candy swirl" if k%2 else "Candy white",range(5).map(func(i):return PackedVector3Array(range(48).map(func(j):return sole(lerpf(.092,-.083,(k+i/4.)/n),TAU*j/48.,.012)))))
				under.call("Icing",.020,.018)
				fluff("Icing",range(26).map(func(i):return sole(.092,TAU*i/26.,.012)),.028)
				for i in 9:gumdrop("Gumdrops" if i%2 else "Gumdrops mint",X(sole(-.066,TAU*i/9.,.024)),.032)
				candy(X(Vector3(0,.004,.164),Vector3(-26,0,side*18.)),.050)
			"sandals":
				under.call("Straw sole",.024,.012)
				for k in 2:
					cord("Straps",range(15).map(func(i):return sole(-.008+.040*k,lerpf(-1.4,1.4,i/14.),.012)),.0085,false,8,.45)
				cord("Straw sole",range(60).map(func(i):return sole(-.066,TAU*i/60.,.014+.002*(i%2))),.0045,true,6)
				daisy("Petals","Flower hearts",X(Vector3(0,.0,.160),Vector3(-26,0,0)),.092,15)
				for e in [-1.,1.]:leaf("Leaves",X(Vector3(e*.026,-.010,.158),Vector3(-26,0,-e*96.)),.050)
			"sneakers":
				var rim:=shell("Canvas",.074,.020,.012)
				under.call("Rubber",.026,.018)
				cord("Stripes",range(60).map(func(i):return sole(-.066,TAU*i/60.,.0195)),.0032,true,6)
				ball("Rubber",Vector3(0,-.040,.128),Vector3(.128,.050,.080),12)
				cord("Canvas",edge.call(rim,48),.009,true,8)
				for i in 4:for e in [-1.,1.]:cord("Laces",[sole(-.006+.018*i,e*-.32,.015),sole(.003+.018*i,0.,.019),sole(.012+.018*i,e*.32,.015)],.0036,false,6)
				bow("Laces",X(Vector3(0,.064,.104),Vector3(-10,0,0)),.085)
				star("Glow star",lie(sole(.010,side*1.45,.015),Vector3(side,0,.12)),.062)
				for e in [-1.,1.]:petal("Pearl wings",lie(sole(.030,e*2.3,.012),Vector3(e,.1,-.8),1.,-e*50.),.040,.070,.1,.4)

func back(id:String)->void:
	match id:
		"turtle":
			on("Back")
			put(X(Vector3(0,.000,-.075)),func():
				ball("Shell",Vector3.ZERO,Vector3(.300,.320,.150),20)
				cord("Shell rim",ring(1.,60).map(func(p):return Vector3(p.x*.148,p.z*.158,.004)),.019,true,9)
				for i in 7:
					var a:=TAU*i/6.
					var p:=Vector3.ZERO if i==6 else Vector3(sin(a)*.092,cos(a)*.098,0)
					var z:=-.075*sqrt(maxf(0.,1.-pow(p.x/.150,2.)-pow(p.y/.160,2.)))
					put(lie(Vector3(p.x,p.y,z),Vector3(p.x*2.2,p.y*2.2,-.16)),func():
						cord("Shell lines",range(6).map(func(k):return Vector3(sin(TAU*k/6.),cos(TAU*k/6.),.02)*.044),.0042,true,6)
						pad("Shell plates","circle",X(Vector3(0,0,-.002)),Vector2(.072,.072),.010,24)
						if i%2==0:pad("Hearts","heart",X(Vector3(0,0,.007),Vector3(0,0,0)),Vector2(.028,.026),.006,26)
						else:blossom("Blossoms","Hearts",X(Vector3(0,0,.007)),.036))
				ball("Skin",Vector3(0,-.172,-.004),Vector3(.030,.058,.026),9)
				for s in [-1.,1.]:cord("Straps",smooth([Vector3(s*.095,.105,.030),Vector3(s*.112,.108,.120),Vector3(s*.130,.055,.235),Vector3(s*.150,-.050,.240),Vector3(s*.135,-.090,.050)]),.009,false,8,.6))
		"teddypack":
			on("Back")
			put(X(Vector3(0,.030,-.100),Vector3(0,180,0)),func():
				ball("Fluff teddy",Vector3(0,-.080,0),Vector3(.180,.190,.120),16)
				ball("Muzzle",Vector3(0,-.086,.044),Vector3(.110,.120,.046),12)
				ball("Fluff teddy",Vector3(0,.062,.010),Vector3(.176,.150,.128),16)
				for s in [-1.,1.]:
					ball("Fluff teddy",Vector3(s*.070,.128,.004),Vector3(.062,.062,.036),11)
					ball("Muzzle",Vector3(s*.070,.128,.020),Vector3(.036,.036,.014),9)
					ball("Fluff teddy",Vector3(s*.100,-.050,.026),Vector3(.058,.088,.058),11,Vector3(0,0,s*34.))
					ball("Fluff teddy",Vector3(s*.066,-.158,.052),Vector3(.066,.060,.082),11)
					ball("Muzzle",Vector3(s*.066,-.156,.092),Vector3(.040,.038,.012),9)
				ball("Muzzle",Vector3(0,.042,.070),Vector3(.072,.052,.034),12)
				ball("Eyes",Vector3(0,.054,.088),Vector3(.018,.013,.009),8)
				look(Vector3(0,.078,.070),.034,.015,false)
				cord("Eyes",smooth([Vector3(-.014,.032,.0850),Vector3(0,.040,.0885),Vector3(.014,.032,.0850)]),.0018,false,5)
				bow("Satin bow",X(Vector3(0,-.010,.070)),.130,"Gold bell")
				stitches("Stitches",range(30).map(func(k):return Vector3(0,-.030-.004*k,.0685-.00008*(k-14)*(k-14))),10,.0018))
			for s in [-1.,1.]:cord("Straps",smooth([Vector3(s*.075,.045,-.045),Vector3(s*.098,.088,.040),Vector3(s*.118,.070,.170),Vector3(s*.135,.000,.225),Vector3(s*.150,-.070,.170),Vector3(s*.120,-.090,-.030)]),.0095,false,8,.6)
		"jetpack":
			on("Back")
			for s in [-1.,1.]:
				put(X(Vector3(s*.066,-.030,-.095)),func():
					turn("Shiny tank",[Vector2(0,.150),Vector2(.034,.138),Vector2(.054,.095),Vector2(.056,.0),Vector2(.054,-.080),Vector2(.036,-.100)],30)
					for y in [.080,-.060]:cord("Silver bands",ring(.056,30).map(func(p):return p+Vector3(0,y,0)),.006,true,7)
					turn("Silver bands",[Vector2(.026,-.098),Vector2(.034,-.112),Vector2(.046,-.128)],24)
					for q in [["Glow flame",.034,.110],["Glow flame core",.018,.080]]:turn(q[0],[Vector2(q[1]*.8,-.126),Vector2(q[1],-.146),Vector2(q[1]*.5,-.126-q[2]*.6),Vector2(.001,-.126-q[2])],20)
					star("Glow stars",X(Vector3(0,.020,-.058),Vector3(0,180,0)),.056)
					petal("Fins",X(Vector3(s*.050,-.090,0),Vector3(0,0,-s*28.)),.050,.110,.02,.6))
			put(X(Vector3(0,-.010,-.125),Vector3(0,180,0)),func():
				pad("Hearts","heart",X(Vector3(0,.02,.020)),Vector2(.066,.062),.020,36)
				for i in 3:ball(["Glow stars","Hearts","Glow flame"][i],Vector3((i-1)*.020,-.036,.024),Vector3.ONE*.012,7))
			for s in [-1.,1.]:cord("Straps",smooth([Vector3(s*.075,.045,-.045),Vector3(s*.098,.088,.040),Vector3(s*.118,.070,.170),Vector3(s*.135,.000,.225),Vector3(s*.150,-.070,.170),Vector3(s*.120,-.090,-.030)]),.0095,false,8,.6)
		"balloons":
			on("Back","float",Vector3(0,.02,-.05))
			var list:=[[-.21,.62,-.10,"Shiny pink"],[.0,.74,-.16,"Shiny yellow"],[.21,.64,-.10,"Shiny blue"],[-.10,.52,-.24,"Shiny mint"],[.12,.50,-.24,"Shiny lilac"]]
			for i in 5:
				var q:Array=list[i]
				var p:=Vector3(q[0],q[1],q[2])
				if i in [1,3]:pad(q[3],"heart",X(p,Vector3(0,0,q[0]*-40.)),Vector2(.180,.170),.062,44,true)
				elif i==4:star(q[3],X(p,Vector3(0,0,-10)),.200)
				else:
					ball(q[3],p,Vector3(.150,.180,.150),16)
					ball(q[3],p-Vector3(0,.094,0),Vector3(.020,.016,.020),7)
				ball("Shine",p+Vector3(-.036,.044,.056 if i in [0,2] else .044),Vector3(.022,.034,.010),7,Vector3(0,0,-30))
				cord("Strings",smooth([Vector3.ZERO,Vector3(q[0]*.4+.02*sin(i*2.),q[1]*.45,q[2]*.8-.04),p-Vector3(0,.090,0)]),.0022,false,5)
			bow("Satin bow",X(Vector3(0,.0,-.030),Vector3(0,180,0)),.150)
		"leafwings","heartwings","moth","mechanical":
			for s in [-1.,1.]:
				on("Back","flap_l" if s<0. else "flap_r",Vector3(s*.030,.01,-.020))
				var fan:=func(deg:float)->Transform3D:return X(Vector3.ZERO,Vector3(0,s*14.,-s*deg))
				match id:
					"leafwings":
						for i in 7:
							var deg:=24.+21.*i
							var long:=.40-.036*absf(i-1.5)-.012*i
							put(fan.call(deg)*X(Vector3(0,.02,-.005*i)),func():
								petal("Leaves" if i%2 else "Leaves light",X(Vector3.ZERO),.120,long,.02,.9)
								cord("Gold veins",[Vector3.ZERO,Vector3(0,long*.5,.010),Vector3(0,long*.94,.014)],[.005,.0035,.001],false,6)
								for k in 5:
									for e in [-1.,1.]:cord("Gold veins",[Vector3(0,long*(.16+.13*k),.008),Vector3(e*.036*sin(PI*(.25+.14*k)),long*(.26+.13*k),.014)],[.002,.0016,.0008],false,4)
								ball("Glow dew",Vector3(.018,long*.62,.018),Vector3(.012,.016,.008),7))
						ball("Berries",Vector3(s*.014,.010,.006),Vector3.ONE*.030,9);ball("Berries",Vector3(s*.030,-.012,.006),Vector3.ONE*.024,8)
					"heartwings":
						for w in [[72.,.27,.0],[122.,.19,-.010],[158.,.12,-.018]]:
							put(fan.call(w[0])*X(Vector3(0,w[1]*.56,w[2])),func():
								pad("Glass hearts","heart",X(Vector3.ZERO),Vector2(w[1],w[1]*1.05),.016,56,true)
								cord("Satin edge",outline("heart",64).map(func(p):return Vector3(p.x*w[1],p.y*w[1]*1.05,0)),.0068,true,8)
								pad("Glow hearts","heart",X(Vector3(0,.0,.012)),Vector2(w[1],w[1]*1.05)*.42,.014,40)
								pad("Glow hearts","heart",X(Vector3(0,.0,-.012),Vector3(0,180,0)),Vector2(w[1],w[1]*1.05)*.42,.014,40)
								beads("Pearl beads",outline("heart",120).map(func(p):return Vector3(p.x*w[1]*.76,p.y*w[1]*.80,.012)),18,.009))
					"moth":
						for w in [["Velvet upper",58.,.34,.42],["Velvet lower",120.,.26,.30]]:
							put(fan.call(w[1]),func():
								petal(w[0],X(Vector3.ZERO),w[2],w[3],-.03)
								for z in [.016,-.010]:
									ball("Eyespots",Vector3(0,w[3]*.60,z),Vector3(.090,.090,.010),12)
									ball("Eyespot hearts",Vector3(0,w[3]*.60,z*1.35),Vector3(.054,.054,.010),10)
									ball("Glow dots",Vector3(-.010,w[3]*.62,z*1.8),Vector3(.018,.018,.006),7)
								fluff("Fluff edge",range(13).map(func(k):
									var a=lerpf(-1.1,1.1,k/12.)
									return Vector3(sin(a)*w[2]*.47,w[3]*(.60+.34*cos(a)),.022*absf(sin(a)))),.026))
						fluff("Fluff edge",[Vector3(s*.010,.02,.0),Vector3(s*.012,-.015,.0),Vector3(s*.008,.05,.0)],.050)
					"mechanical":
						for i in 6:
							var deg:=26.+20.*i
							var long:=.40-.045*absf(i-1.)-.014*i
							put(fan.call(deg)*X(Vector3(0,.03,-.005*i)),func():
								petal("Brass feathers" if i%2 else "Copper feathers",X(Vector3.ZERO),.070,long,.02,.4)
								cord("Gold rods",[Vector3(0,-.02,.006),Vector3(0,long*.9,.012)],[.006,.004,.002],false,7)
								for k in 4:ball("Gold rods",Vector3(0,long*(.2+.2*k),.012),Vector3.ONE*.010,6))
						for q in [[.030,.026,.070,10],[.066,-.014,.050,8]]:
							var cog:=range(q[3]*8).map(func(k):
								var a=TAU*k/(q[3]*8)
								return Vector3(sin(a),cos(a),0)*q[2]*.5*(1.12 if (k/4)%2 else .90))
							for z in [.016,-.022]:put(X(Vector3(s*q[0],q[1],z)),func():
								cord("Gold rods",cog,.0050,true,6)
								for k in 4:cord("Gold rods",[Vector3.ZERO,Vector3(sin(TAU*k/4.),cos(TAU*k/4.),0)*q[2]*.46],.0036,false,5)
								ball("Glow core",Vector3.ZERO,Vector3(.020,.020,.012),8))
		_:super(id)

# --- capes: u goes from her right edge to her left, t from collar to hem ----
static func fold(u:float,t:float,low:float,wide:float,folds:int)->Vector3:
	return Vector3(u*lerpf(.125,wide,pow(t,.8)),lerpf(.186,low,t)-.012*u*u*t,-lerpf(.075,.275,pow(t,.7))+.075*u*u*(1.-.45*t)+.016*t*cos(u*folds))

func cloak(part:String,lining:String,low:float,wide:float,folds:int,hem_:=Callable())->void:
	for face in 2:
		sheet(lining if face else part,range(17).map(func(i):return PackedVector3Array(range(57).map(func(j):
			var u=j/28.-1.
			var t=i/16.
			var p=fold(u,t,low,wide,folds)
			if hem_.is_valid():p.y+=hem_.call(u)*t*t
			return p+Vector3(0,0,.006*face)))),false)

func edge_of(low:float,wide:float,folds:int,n:int,hem_:=Callable())->Array:
	return range(n).map(func(i):
		var u=2.*i/(n-1.)-1.
		return fold(u,1.,low,wide,folds)+Vector3(0,hem_.call(u) if hem_.is_valid() else 0.,0))

func cape(id:String)->void:
	on("Body")
	var tie:=func(part:String)->void:cord(part,range(60).map(func(i):return around(.142,TAU*i/60.,.178)),.010,true,8)
	var spot:=func(u:float,t:float,low:float,wide:float,folds:int)->Transform3D:
		return lie(fold(u,t,low,wide,folds)+Vector3(0,0,-.004),Vector3(u*.5,.25,-1.))
	match id:
		"starcape":
			cloak("Velvet night","Satin lining",-.185,.300,14)
			for i in 34:star("Glow stars",spot.call(1.8*fmod(i*.7549,1.)-.9,.12+.80*fmod(i*.5698,1.),-.185,.300,14),.018+.018*fmod(i*.71,1.))
			moon("Gold trim",spot.call(-.1,.42,-.185,.300,14),.120)
			cord("Gold trim",edge_of(-.185,.300,14,80),.0065,false,7)
			tie.call("Gold trim")
			star("Glow stars",X(Vector3(0,.158,.150),Vector3(-12,0,0)),.050)
		"royal":
			cloak("Velvet cape","Satin lining",-.195,.315,12)
			fluff("Fluff ermine",edge_of(-.195,.315,12,44),.042)
			for i in 14:ball("Ermine spots",edge_of(-.195,.315,12,14)[i]+Vector3(0,.004,-.024),Vector3(.009,.020,.008),6)
			fluff("Fluff ermine",range(34).map(func(i):return around(.156,TAU*i/34.,.170)),.050)
			for i in 12:ball("Ermine spots",around(.186,TAU*i/12.,.166),Vector3(.009,.018,.009),6)
			for s in [-1.,1.]:ball("Gold clasp",Vector3(s*.032,.144,.176),Vector3(.030,.030,.014),10)
			beads("Gold clasp",range(20).map(func(k):return Vector3((k-9.5)*.0032,.140-.014*cos((k-9.5)*.16),.186)),9,.007)
			put(spot.call(0.,.45,-.195,.315,12),func():
				for i in 3:petal("Gold clasp",X(Vector3(0,-.02,0),Vector3(0,0,(i-1)*38.)),.040,.090,.05,.8)
				cord("Gold clasp",[Vector3(-.034,-.012,.006),Vector3(.034,-.012,.006)],.0055,false,7))
		"herocape":
			cloak("Satin cape","Satin lining",-.205,.330,10)
			tie.call("Satin cape")
			for s in [-1.,1.]:ball("Gold clasp",around(.158,s*.55,.160),Vector3(.034,.034,.016),10)
			put(spot.call(0.,.45,-.205,.330,10)*X(Vector3(0,0,.022)),func():
				pad("Emblem","circle",X(Vector3.ZERO),Vector2(.180,.180),.008,56)
				pad("Gold clasp","star",X(Vector3(0,0,.005)),Vector2(.150,.150),.014,60)
				pad("Satin cape","heart",X(Vector3(0,-.002,.015)),Vector2(.052,.049),.010,36))
		"leafcape":
			for row in 6:
				for i in 9-row%2:
					var u:=(i+.5*(row%2))/4.-1.
					put(lie(fold(u,.86-.155*row,-.150,.290,10)+Vector3(0,0,-.006),Vector3(u*.5,.35,-1.),1.,180.),func():
						leaf(["Leaves","Leaves light","Leaves gold"][(row*2+i)%3],X(Vector3.ZERO),.125)
						cord("Vine",[Vector3.ZERO,Vector3(0,.05,.004),Vector3(0,.105,.012)],[.0026,.002,.001],false,5))
			cloak("Leaves","Leaves light",-.130,.270,10)
			for k in 2:cord("Vine",range(90).map(func(i):return around(.146+.007*cos(i*.8+k*PI),TAU*i/90.,.176+.006*sin(i*.8+k*PI))),.0045,true,6)
			for i in 9:ball("Berries",around(.158,(i-4)*.34,.170),Vector3.ONE*(.024-.002*absf(i-4.)),9)
		"heartcape":
			cloak("Fluff cape","Satin lining",-.060,.270,8)
			fluff("Lace",edge_of(-.060,.270,8,40),.030)
			for i in 13:pad("Hearts","heart",spot.call((i%5-2)*.40,.30+.26*(i/5),-.060,.270,8),Vector2(.046,.043),.012,30)
			tie.call("Satin ribbon")
			bow("Satin ribbon",X(Vector3(0,.150,.160),Vector3(-10,0,0)),.170,"Pearl beads",1.4)
		"fairyveil":
			var wave:=func(u:float)->float:return -.035*absf(cos(u*4.7))
			cloak("Glass veil","Glass veil",-.200,.330,16,wave)
			cloak("Glass veil light","Glass veil light",-.090,.290,14,wave)
			for i in 26:ball("Glow dew",fold(1.8*fmod(i*.618,1.)-.9,.15+.8*fmod(i*.37,1.),-.200,.330,16)+Vector3(0,0,-.006),Vector3.ONE*(.007+.006*(i%2)),6)
			for i in 11:blossom("Blossoms","Blossom hearts",lie(around(.150,(i-5)*.44+PI,.174),Vector3(sin((i-5)*.44+PI),.5,cos((i-5)*.44+PI))),.052)
			beads("Pearl beads",edge_of(-.200,.330,16,160,wave),50,.010)
			tie.call("Pearl beads")

# --- belts: cut for a waist .200 wide at height .052 -------------------------
func waist(id:String)->void:
	on("Body")
	var line:=func(off:float,y:float,n:int)->Array:return range(n).map(func(i):return around(.200+off,TAU*i/n,.052+y))
	var front:=func(a:float,y:=0.,off:=.008)->Transform3D:return lie(around(.200+off,a,.052+y),Vector3(sin(a),0,cos(a)))
	match id:
		"pouchbelt":
			cord("Leather",line.call(.002,0.,64),.012,true,8,.5)
			pad("Gold buckle","square",front.call(0.),Vector2(.046,.038),.008,36)
			pad("Leather","square",front.call(0.,0.,.014),Vector2(.026,.020),.006,28)
			for s in [-1.,1.]:put(front.call(s*.95,-.022,.018),func():
				pad("Pouch","square",X(Vector3.ZERO),Vector2(.078,.074),.030,44,true)
				pad("Pouch flap","circle",X(Vector3(0,.016,.008)),Vector2(.080,.052),.026,40)
				ball("Gold buckle",Vector3(0,.004,.035),Vector3(.014,.014,.008),8)
				star("Glow star",X(Vector3(0,-.022,.030)),.026))
			for i in 3:beads("Gold buckle",range(6).map(func(k):return around(.212,.42+.07*i,.040-.010*k)),4+i,.007)
		"obi":
			for k in 4:cord("Satin sash",line.call(.002,.024-.016*k,64),.011,true,8,.6)
			cord("Gold cord",line.call(.012,0.,64),.0048,true,8)
			put(X(Vector3(0,.066,-.176),Vector3(0,180,0)),func():
				bow("Satin sash",X(Vector3.ZERO),.40,"Satin lining",.9)
				for i in 5:blossom("Blossoms","Gold cord",X(Vector3((i-2)*.062,.030-.018*absf(i-2.),.075),Vector3(0,(i-2)*12.,i*30.)),.044))
			for i in 3:blossom("Blossoms","Gold cord",front.call((i-1)*.24,0.,.016),.048 if i==1 else .034)
			for s in [-1.,1.]:cord("Gold cord",[around(.216,s*.05,.044),around(.222,s*.10,-.012)],.0030,false,6);fluff("Gold cord",[around(.222,s*.10,-.020)],.014)
		"pearlbelt":
			for k in 3:beads("Pearl beads",line.call(.004+.003*k,-.002-.002*k,260).map(func(p):return p-Vector3(0,.020*k*absf(sin(atan2(p.x,p.z)*3.)),0)),54,.012-.002*k,"Pearl accents",9)
			for i in 6:pad("Gold shells","scallop",front.call(TAU*i/6.,0.,.012),Vector2(.040,.036),.012,40)
			ball("Glass gem",around(.222,0.,.052),Vector3(.026,.026,.014),10)
		"flowerbelt":
			for k in 2:cord("Vine",range(96).map(func(i):return around(.203+.006*cos(i*.8+k*PI),TAU*i/96.,.052+.007*sin(i*.8+k*PI))),.0046,true,6)
			for i in 16:
				var a:=TAU*i/16.
				if i%2==0:rose("Roses",front.call(a),.054)
				else:daisy("Daisies","Daisy hearts",front.call(a),.052)
				leaf("Vine",front.call(a+.16)*X(Vector3.ZERO,Vector3(0,0,150.+20.*sin(i*3.))),.044)
			for i in 7:
				var a:=-.9+.3*i
				cord("Vine",range(8).map(func(k):return around(.212+.003*k,a+.03*sin(k),.044-.010*k)),.0022,false,5)
				blossom("Daisies","Daisy hearts",lie(around(.238,a+.03*sin(7),-.034),Vector3(sin(a),.1,cos(a))),.026)
		"peplum":
			for k in 3:frill(["Glass tulle","Satin tulle","Glass tulle"][k],func(a):return around(.198+.004*k,a,.058),18-3*k,.085-.022*k,.090-.020*k)
			cord("Satin sash",line.call(.004,.006,64),.012,true,8,.6)
			beads("Pearl beads",line.call(.014,.006,240),44,.009)
			bow("Satin sash",X(Vector3(.0,.060,.196)),.170,"Pearl beads")
		"candybelt":
			for i in 44:cord("Candy swirl" if i%2 else "Candy white",[around(.202,TAU*i/44.,.044),around(.202,TAU*(i+1.)/44.,.060)],.012,false,8)
			for i in 7:
				var a:=(i-3)*.42
				cord("Ribbon",[around(.214,a,.046),around(.222,a,.018)],.0024,false,5)
				match i%3:
					0:candy(front.call(a,-.050,.026),.040)
					1:gumdrop("Gumdrops",X(around(.224,a,-.012)),.046)
					2:pad("Lollipop","circle",front.call(a,-.050,.026),Vector2(.044,.044),.012,30);swirl("Candy white",front.call(a,-.050,.037),.036)

# --- tails: they start at the puff on her back and wag -----------------------
func tail(id:String)->void:
	on("Body","flap_l",Vector3(0,-.030,-.105))
	# Fat tail along a path, with a coloured tip.
	var brush:=func(part:String,tip:String,path:Array,fat:Array,from:float)->void:
		var line:=smooth(path,8)
		var n:=line.size()
		for face in 2:
			var a0:=0 if face==0 else int(n*from)
			var a1:=int(n*from)+1 if face==0 else n
			var rows:=[]
			for i in range(a0,a1):
				var t:=i/float(n-1)
				var dir:Vector3=(line[mini(i+1,n-1)]-line[maxi(i-1,0)]).normalized()
				var side:=Vector3.RIGHT
				var k:=t*(fat.size()-1)
				var r:=lerpf(fat[int(k)],fat[mini(int(k)+1,fat.size()-1)],smoothstep(0.,1.,k-int(k)))
				rows.append(PackedVector3Array(range(26).map(func(j):
					var a=TAU*j/26.
					return line[i]+(side*cos(a)+side.cross(dir)*sin(a))*r*(1.+.06*cos(a*7.+t*9.)))))
			sheet(tip if face else part,rows)
	match id:
		"fox":
			brush.call("Fluff fox","Fluff tip",[Vector3.ZERO,Vector3(.03,-.03,-.11),Vector3(.08,.03,-.21),Vector3(.10,.15,-.24),Vector3(.07,.27,-.19)],[.022,.055,.078,.066,.004],.68)
			fluff("Fluff tip",range(14).map(func(i):return Vector3(.097+sin(TAU*i/14.)*.064,.150+.012*(i%2),-.232+cos(TAU*i/14.)*.060)),.030)
			bow("Satin bow",X(Vector3(.030,-.006,-.075),Vector3(0,180,0)),.120)
		"cat":
			cord("Fluff cat",smooth([Vector3.ZERO,Vector3(-.03,-.03,-.10),Vector3(-.08,.02,-.18),Vector3(-.09,.12,-.19),Vector3(-.05,.20,-.17),Vector3(-.10,.26,-.15)],8),[.036,.033,.028],false,14)
			for i in 6:put(X([Vector3(-.055,-.012,-.145),Vector3(-.081,.024,-.182),Vector3(-.092,.070,-.190),Vector3(-.088,.122,-.190),Vector3(-.062,.170,-.178),Vector3(-.054,.206,-.169)][i],Vector3([60,30,8,0,-10,0][i],0,[20,10,0,-14,-20,20][i])),func():cord("Stripes",ring([.0345,.0335,.0325,.0315,.0300,.0290][i],20),.0045,true,6))
			ball("Stripes",Vector3(-.10,.262,-.150),Vector3.ONE*.062,10)
			bow("Satin bow",X(Vector3(-.092,.100,-.212),Vector3(0,180,0)),.100,"Gold bell")
			ball("Gold bell",Vector3(-.092,.074,-.224),Vector3.ONE*.026,10)
		"dragon":
			brush.call("Shiny scales","Shiny tip",[Vector3.ZERO,Vector3(0,-.05,-.10),Vector3(.04,-.10,-.20),Vector3(.12,-.09,-.27),Vector3(.18,-.02,-.29)],[.060,.054,.038,.024,.010],.8)
			for i in 9:
				var p:Vector3=smooth([Vector3(0,.055,-.010),Vector3(0,.004,-.10),Vector3(.04,-.062,-.20),Vector3(.12,-.066,-.27)],3)[i]
				petal("Spikes",X(p,Vector3(-24,90,0)),.046-.0030*i,.054-.0035*i,.02,1.)
			pad("Glow heart","heart",X(Vector3(.195,.024,-.292),Vector3(0,30,-24)),Vector2(.092,.086),.022,40,true)
		"mermaidtail":
			cord("Pearl scales",smooth([Vector3.ZERO,Vector3(0,-.05,-.08),Vector3(0,-.07,-.16),Vector3(0,-.02,-.23)],8),[.050,.034,.018],false,18)
			for i in 26:ball("Pearl accents",[Vector3(0,-.012,-.030),Vector3(0,-.040,-.075),Vector3(0,-.050,-.125),Vector3(0,-.034,-.175)][i%4]+Vector3(sin(i*2.4)*(.040-.007*(i%4)),.026*cos(i*2.4)+.008,.0),Vector3(.016,.012,.016),7)
			for s in [-1.,1.]:
				petal("Glass fins",X(Vector3(0,-.025,-.225),Vector3(-34,0,-s*46.)),.110,.190,.10)
				petal("Glass fins",X(Vector3(0,-.025,-.225),Vector3(-34,0,-s*80.)),.070,.120,.14)
				for v in [-1.,0.,1.]:put(X(Vector3(0,-.025,-.222),Vector3(-34,0,-s*46.)),func():cord("Pearl accents",[Vector3.ZERO,Vector3(v*.022,.09,.010),Vector3(v*.034,.165,.018)],[.0032,.0022,.001],false,5))
			star("Pearl accents",X(Vector3(0,-.012,-.236)),.036)
		"comet":
			for i in 5:
				ribbon(["Satin pink","Satin yellow","Satin blue","Satin pink","Satin yellow"][i],range(20).map(func(k):return Vector3((i-2)*.0034*k+.010*sin(k*.6+i),-.010+.0009*k*k*.55+.010*cos(k*.5+i),-.012*k)),.030-.002*absf(i-2.),Vector3.UP)
			for i in 14:star("Glow stars",X(Vector3((i%5-2)*.022+.012*sin(i*2.),.010+.010*(i%3)+.0009*i*i,-.030-.0150*i),Vector3(20,i*40.,i*30.)),.022+.010*(i%3))
			star("Glow stars",X(Vector3(0,.004,-.020),Vector3(0,180,0)),.110)
		"squirrel":
			brush.call("Fluff squirrel","Fluff tip",[Vector3.ZERO,Vector3(0,-.03,-.09),Vector3(0,.06,-.18),Vector3(0,.20,-.19),Vector3(0,.31,-.23),Vector3(0,.29,-.30),Vector3(0,.23,-.29)],[.026,.054,.076,.084,.066,.042,.010],.60)
			for s in 2:put(X(Vector3(.050-.10*s,.10+.05*s,-.120),Vector3(0,0,20)),func():
				ball("Acorn",Vector3(0,-.010,0),Vector3(.034,.044,.034),11)
				ball("Acorn cap",Vector3(0,.010,0),Vector3(.042,.022,.042),11)
				cord("Acorn cap",[Vector3(0,.018,0),Vector3(.004,.034,0)],.003,false,5))
		"unicorn":
			for i in 7:
				var x:=(i-3)*.014
				cord(["Hair pink","Hair lilac","Hair blue"][i%3],smooth([Vector3(x*.4,.02,.0),Vector3(x,.05,-.08),Vector3(x*2.,-.01,-.16),Vector3(x*3.+.02,-.12,-.17),Vector3(x*3.6-.01,-.20,-.13),Vector3(x*3.+.03,-.24,-.16)],6),[.016,.020,.003],false,9)
			bow("Satin bow",X(Vector3(0,.030,-.050),Vector3(-20,180,0)),.140)
			for i in 9:star("Glow stars",X(Vector3((i%4-1.5)*.030,.010-.022*i,-.178-.010*sin(i)),Vector3(0,180,i*30.)),.024)
		"bunnypuff":
			for i in 26:
				var u:=acos(1.-2.*(i+.5)/26.)
				ball("Fluff puff",Vector3(sin(u)*cos(i*2.4),cos(u),sin(u)*sin(i*2.4))*.066+Vector3(0,.012,-.060),Vector3.ONE*.062,8)
			for i in 9:ball("Pearl beads",Vector3(sin(i*2.4)*.075,.012+cos(i*2.4)*.075,-.110-.012*(i%2)),Vector3.ONE*.013,7)
			bow("Satin bow",X(Vector3(0,.092,-.060),Vector3(0,180,0)),.150)

# --- earrings beside her face ------------------------------------------------
func earring(id:String)->void:
	on("Head")
	for s in [-1.,1.]:
		at=X(Vector3(s*.298,-.122,.072),Vector3(0,s*24.,0))
		ball("Gold hooks",Vector3(0,.004,0),Vector3.ONE*.014,8)
		match id:
			"cherries":
				for e in [-1.,1.]:
					cord("Stem",smooth([Vector3(0,.0,0),Vector3(e*.010,-.030,.004),Vector3(e*.020,-.058,.004)]),.0024,false,6)
					ball("Cherry",Vector3(e*.021,-.078,.004),Vector3.ONE*.043,14)
					ball("Shine",Vector3(e*.021-.008,-.068,.022),Vector3(.009,.013,.004),6,Vector3(0,0,-25))
				for e in [-1.,1.]:leaf("Leaves",X(Vector3(0,-.004,.004),Vector3(0,0,-e*80.)),.042)
			"stardrops":
				for k in 3:
					beads("Gold hooks",range(3).map(func(i):return Vector3(0,-.012-.036*k-.006*i,0)),3,.0045)
					star("Glow stars",X(Vector3(0,-.040-.038*k,0),Vector3(0,0,k*18.)),.044-.007*k)
			"pearldrops":
				cord("Gold hooks",ring(.020,24).map(func(p):return Vector3(p.x,p.z-.022,0)),.0026,true,6)
				ball("Pearl beads",Vector3(0,-.022,0),Vector3.ONE*.026,11)
				ball("Pearl beads",Vector3(0,-.066,0),Vector3(.036,.046,.036),13)
				for i in 6:petal("Gold hooks",X(Vector3(0,-.046,0),Vector3(0,60.*i,0))*X(Vector3.ZERO,Vector3(140,0,0)),.012,.020,.2,.6)
			"heartdrops":
				cord("Gold hooks",[Vector3.ZERO,Vector3(0,-.026,0)],.0022,false,5)
				pad("Glass hearts","heart",X(Vector3(0,-.056,0)),Vector2(.062,.060),.018,40,true)
				cord("Gold hooks",outline("heart",44).map(func(p):return Vector3(p.x*.066,p.y*.064-.056,0)),.0030,true,6)
				pad("Glow hearts","heart",X(Vector3(0,-.105,0)),Vector2(.030,.028),.010,30,true)
			"lanterns":
				cord("Gold hooks",[Vector3.ZERO,Vector3(0,-.022,0)],.0022,false,5)
				ball("Glow paper",Vector3(0,-.056,0),Vector3(.062,.056,.062),14)
				for y in [-.036,-.046,-.056,-.066,-.076]:cord("Lantern ribs",ring(.031*sqrt(maxf(.05,1.-pow((y+.056)/.030,2.))),22).map(func(p):return p+Vector3(0,y,0)),.0014,true,5)
				for y in [-.030,-.083]:cord("Gold hooks",ring(.013,18).map(func(p):return p+Vector3(0,y,0)),.0036,true,6)
				for i in 5:cord("Tassels",[Vector3((i-2)*.003,-.085,0),Vector3((i-2)*.006,-.122,.002)],.0018,false,5)
			"candydrops":
				cord("Gold hooks",[Vector3.ZERO,Vector3(0,-.022,0)],.0022,false,5)
				candy(X(Vector3(0,-.054,0),Vector3(0,0,90)),.046)
				ball("Pearl beads",Vector3(0,-.104,0),Vector3.ONE*.014,7)
			"seashells":
				cord("Gold hooks",[Vector3.ZERO,Vector3(0,-.018,0)],.0022,false,5)
				for i in 7:petal("Shells",X(Vector3(0,-.074,0),Vector3(0,0,(i-3)*20.)),.022,.054,.10)
				ball("Pearl beads",Vector3(0,-.074,.010),Vector3.ONE*.018,9)
				star("Starfish",X(Vector3(0,-.104,.002),Vector3(0,0,12)),.036)

# --- at her smile (0, -.18, .24) ---------------------------------------------
func mouth(id:String)->void:
	on("Head")
	at=X(Vector3(0,-.182,.240))
	match id:
		"lollipop":
			at=X(Vector3(.020,-.182,.248),Vector3(24,28,0))
			cord("Stick",[Vector3(0,0,-.010),Vector3(.0,.0,.060)],.0040,false,8)
			put(X(Vector3(0,0,.088)),func():
				pad("Candy pink","circle",X(Vector3.ZERO),Vector2(.080,.080),.016,40,true)
				for z in [.0135,-.0135]:swirl("Candy white",X(Vector3(0,0,z)),.070,2.6)
				bow("Satin bow",X(Vector3(0,-.044,0)),.060))
		"pacifier":
			pad("Shield","heart",X(Vector3(0,.002,.012)),Vector2(.090,.076),.012,44)
			for s in [-1.,1.]:ball("Ring",Vector3(s*.026,.008,.022),Vector3(.010,.010,.004),7)
			ball("Button",Vector3(0,.0,.026),Vector3(.034,.030,.018),11)
			cord("Ring",ring(.020,26).map(func(p):return Vector3(p.x,p.z-.018,.038)),.0040,true,8)
			star("Glow star",X(Vector3(0,.0,.036)),.020)
		"toast":
			at=X(Vector3(.010,-.196,.256),Vector3(-14,0,-10))
			for q in [["Crust",1.,.012,0.],["Bread",.86,.013,.002]]:
				pad(q[0],"square",X(Vector3(0,-.006,q[3])),Vector2(.090,.076)*q[1],q[2],40,true)
				for s in [-1.,1.]:ball(q[0],Vector3(s*.022,.028,q[3]),Vector3(.050*q[1],.036*q[1],.022),11)
			pad("Butter","square",X(Vector3(.004,.004,.013),Vector3(0,0,20)),Vector2(.030,.028),.010,28)
			for i in 5:ball("Jam",Vector3(sin(i*1.3)*.024,-.012+.012*cos(i*2.1),.0135),Vector3(.026,.018,.008),8)
		"bubblegum":
			ball("Glass gum",Vector3(0,.002,.052),Vector3(.096,.092,.096),18)
			ball("Gum",Vector3(0,.0,.006),Vector3(.034,.022,.022),10)
			ball("Shine",Vector3(-.022,.026,.088),Vector3(.016,.022,.008),7,Vector3(0,0,-30))
			ball("Shine",Vector3(.020,-.022,.092),Vector3(.007,.008,.004),6)
		"rose":
			at=X(Vector3(-.004,-.180,.256),Vector3(0,0,-76))
			cord("Leaves",smooth([Vector3(0,-.080,-.018),Vector3(.004,0,.004),Vector3(0,.070,-.012)]),.0038,false,7)
			rose("Roses",X(Vector3(0,.084,-.010),Vector3(-90,0,0))*X(Vector3.ZERO,Vector3(40,0,0)),.066)
			for q in [[-.044,60.],[-.030,-64.],[.038,58.]]:leaf("Leaves",X(Vector3(0,q[0],.0),Vector3(10,0,q[1])),.038)
			for i in 3:petal("Leaves",X(Vector3(0,-.012+.016*i,.0),Vector3(0,0,-80. if i%2 else 80.)),.006,.012,.1,1.)
		"moustache":
			for s in [-1.,1.]:cord("Fluff moustache",smooth([Vector3(0,.030,.010),Vector3(s*.026,.022,.014),Vector3(s*.056,.018,.008),Vector3(s*.082,.034,-.006),Vector3(s*.078,.050,-.004)],7),[.014,.013,.003],false,12)
		"catnose":
			pad("Nose","heart",X(Vector3(0,.050,.018)),Vector2(.060,.048),.016,34)
			ball("Shine",Vector3(-.012,.060,.034),Vector3(.007,.005,.003),5)
			for s in [-1.,1.]:
				for i in 3:cord("Whiskers",smooth([Vector3(s*.066,.030-.014*i,.000),Vector3(s*.105,.034-.020*i,.012),Vector3(s*.150,.044-.028*i,.004)]),[.0024,.0018,.0008],false,5)
				for i in 3:ball("Whiskers",Vector3(s*(.044+.010*(i%2)),.030-.009*i,.004),Vector3(.005,.005,.004),5)
		"carrot":
			at=X(Vector3(.0,-.186,.252),Vector3(62,24,0))
			cord("Carrot",range(14).map(func(k):return Vector3(0,.075-.0095*k,0)),[.019,.016,.004],false,16)
			for i in 6:put(X(Vector3(0,.060-.018*i,0),Vector3(6,i*70.,0)),func():cord("Carrot lines",range(7).map(func(k):return Vector3(sin(k*.3),0,cos(k*.3))*(.0190-.0020*i)),.0010,false,4))
			for i in 6:feather("Leaves","Leaves",X(Vector3(0,.072,0),Vector3(0,60.*i,0))*X(Vector3.ZERO,Vector3(20,0,0)),.066)
		"icepop":
			at=X(Vector3(.004,-.196,.262),Vector3(-52,0,-8))
			for k in 3:ball(["Red ice","Cream ice","Blue ice"][k],Vector3(0,.022-.020*k,.0),Vector3(.050,.034,.026),12)
			cord("Stick",[Vector3(0,-.034,0),Vector3(0,-.068,0)],.0055,false,8,.5)
			for i in 9:ball("Sprinkles",Vector3(sin(i*2.4)*.018,.028-.006*i,.0125),Vector3(.007,.003,.003),5,Vector3(0,0,i*50.))

# --- a little friend at her left, standing on the floor -----------------------
func friend(id:String)->void:
	on("Stand","bob" if id in ["ghost","jelly","bee","cloudy","starling","dragonet"] else "hop")
	at=X(Vector3(.47,0,.14),Vector3(0,-14,0))
	match id:
		"chick":
			ball("Fluff chick",Vector3(0,.085,0),Vector3(.150,.150,.140),18)
			fluff("Fluff chick",range(16).map(func(i):return Vector3(sin(TAU*i/16.)*.066,.050,cos(TAU*i/16.)*.060)),.026)
			ball("Beak",Vector3(0,.088,.072),Vector3(.026,.018,.024),9)
			look(Vector3(0,.108,.060),.030,.015,false)
			for s in [-1.,1.]:
				petal("Fluff chick",X(Vector3(s*.070,.094,0),Vector3(0,s*90.,0))*X(Vector3.ZERO,Vector3(150,0,0)),.050,.060,.2,.3)
				for k in 3:cord("Beak",[Vector3(s*.028,.010,.014),Vector3(s*.028+(k-1)*.012,.004,.040)],.0036,false,6)
			for k in 3:petal("Fluff chick",X(Vector3(0,.154,0),Vector3(-10,0,(k-1)*28.)),.014,.036,.2,.5)
			bow("Satin bow",X(Vector3(.034,.150,.030),Vector3(-20,20,-24)),.070)
		"kitty":
			ball("Fluff kitty",Vector3(0,.070,-.010),Vector3(.130,.140,.150),16)
			ball("Fluff chest",Vector3(0,.072,.044),Vector3(.072,.090,.050),11)
			ball("Fluff kitty",Vector3(0,.180,.020),Vector3(.170,.140,.140),18)
			for s in [-1.,1.]:
				petal("Fluff kitty",X(Vector3(s*.052,.226,.020),Vector3(0,0,-s*16.)),.062,.066,.05,1.)
				petal("Satin ears",X(Vector3(s*.052,.230,.026),Vector3(0,0,-s*16.)),.036,.042,.05,1.)
				ball("Fluff chest",Vector3(s*.032,.016,.056),Vector3(.044,.032,.052),9)
				for i in 2:cord("Eyes",[Vector3(s*.050,.168-.010*i,.078),Vector3(s*.094,.172-.018*i,.066)],.0010,false,4)
			look(Vector3(0,.184,.086),.036,.018)
			ball("Satin ears",Vector3(0,.174,.092),Vector3(.012,.008,.006),7)
			cord("Fluff kitty",smooth([Vector3(0,.040,-.070),Vector3(.050,.030,-.110),Vector3(.090,.080,-.100),Vector3(.076,.130,-.090)],7),[.018,.016,.013],false,11)
			cord("Collar",ring(.052,30).map(func(p):return p+Vector3(0,.118,.012)),.0070,true,8)
			ball("Gold bell",Vector3(0,.108,.072),Vector3.ONE*.022,9)
		"ghost":
			sheet("Porcelain ghost",range(17).map(func(i):
				var t=i/16.
				return PackedVector3Array(range(48).map(func(j):
					var a=TAU*j/48.
					var r=.082*sin(minf(PI*.5,t*3.4))*(1.+.16*t+.08*t*cos(a*6.))
					return Vector3(sin(a)*r,.340-.190*t-.014*t*cos(a*6.),cos(a)*r)))))
			look(Vector3(0,.282,.080),.028,.018)
			for s in [-1.,1.]:ball("Porcelain ghost",Vector3(s*.088,.250,.030),Vector3(.046,.030,.034),9,Vector3(0,0,s*30.))
			bow("Satin bow",X(Vector3(-.036,.336,.028),Vector3(-30,0,22)),.085)
			pad("Glow heart","heart",X(Vector3(.060,.236,.076),Vector3(0,20,0)),Vector2(.046,.043),.014,34,true)
		"jelly":
			sheet("Glass jelly",range(12).map(func(i):
				var u=PI*.56*i/11.
				return PackedVector3Array(range(40).map(func(j):
					var a=TAU*j/40.
					return Vector3(sin(a)*sin(u)*.100,.300+cos(u)*.086,cos(a)*sin(u)*.100)))))
			fluff("Satin frill",range(24).map(func(i):return Vector3(sin(TAU*i/24.)*.096,.288,cos(TAU*i/24.)*.096)),.018)
			look(Vector3(0,.318,.094),.028,.016)
			for i in 9:cord("Glass jelly" if i%2 else "Satin frill",range(14).map(func(k):return Vector3(sin(TAU*i/9.)*.060+.010*sin(k*.7+i),.286-.0125*k,cos(TAU*i/9.)*.060+.010*cos(k*.7+i))),[.007,.006,.002],false,6)
			for i in 7:ball("Glow spots",Vector3(sin(i*2.4)*.050,.366-.004*i,cos(i*2.4)*.050),Vector3.ONE*.013,7)
		"bee":
			put(X(Vector3(0,.290,0),Vector3(0,-50,0)),func():
				tiny_bee(X(Vector3.ZERO),.180)
				ball("Honey",Vector3(-.092,.006,0),Vector3(.090,.090,.090),13)
				put(X(Vector3(-.092,.012,0),Vector3(0,-40,0)),func():look(Vector3(0,0,.042),.018,.013))
				for s in [-1.,1.]:cord("Stripes",smooth([Vector3(-.108,.046,s*.014),Vector3(-.124,.072,s*.022),Vector3(-.142,.076,s*.028)]),.0026,false,5);ball("Stripes",Vector3(-.142,.076,s*.028),Vector3.ONE*.013,7)
				ball("Stripes",Vector3(.078,0,0),Vector3(.026,.014,.014),7))
			berry(X(Vector3(0,.215,.010)),.040)
		"froggy":
			ball("Shiny frog",Vector3(0,.066,0),Vector3(.170,.120,.140),18)
			ball("Belly",Vector3(0,.052,.030),Vector3(.120,.084,.096),13)
			for s in [-1.,1.]:
				ball("Shiny frog",Vector3(s*.046,.122,.026),Vector3(.056,.056,.052),12)
				ball("Porcelain eyes",Vector3(s*.046,.124,.044),Vector3(.038,.038,.026),10)
				ball("Eyes",Vector3(s*.046,.124,.057),Vector3(.016,.020,.008),8)
				ball("Blush",Vector3(s*.056,.076,.062),Vector3(.026,.014,.012),7)
				ball("Shiny frog",Vector3(s*.076,.026,-.010),Vector3(.056,.052,.096),11)
				for k in 3:ball("Shiny frog",Vector3(s*.044+(k-1)*.014,.007,.070),Vector3(.013,.012,.024),7)
			cord("Eyes",smooth([Vector3(-.040,.086,.0665),Vector3(-.018,.076,.0745),Vector3(0,.078,.0765),Vector3(.018,.076,.0745),Vector3(.040,.086,.0665)]),.0022,false,6)
			put(X(Vector3(0,.150,.010),Vector3(-8,0,0)),func():
				for i in 5:petal("Gold crown",X(Vector3(sin(TAU*i/5.)*.022,0,cos(TAU*i/5.)*.022),Vector3(0,72.*i,0)),.026,.034,.02,1.)
				cord("Gold crown",ring(.022,20),.0045,true,7))
		"dragonet":
			put(X(Vector3(0,.230,0)),func():
				ball("Shiny dragon",Vector3.ZERO,Vector3(.110,.130,.110),16)
				ball("Belly",Vector3(0,-.006,.022),Vector3(.076,.100,.078),12)
				ball("Shiny dragon",Vector3(0,.108,.014),Vector3(.140,.116,.120),17)
				ball("Shiny dragon",Vector3(0,.090,.066),Vector3(.072,.050,.050),11)
				look(Vector3(0,.118,.072),.036,.018,false)
				for s in [-1.,1.]:
					ball("Eyes",Vector3(s*.012,.098,.090),Vector3(.005,.006,.004),5)
					cord("Horns",smooth([Vector3(s*.036,.154,.0),Vector3(s*.050,.184,-.010),Vector3(s*.046,.206,-.004)]),[.010,.007,.002],false,8)
					for k in 3:petal("Glass wings",X(Vector3(s*.040,.020,-.044),Vector3(0,s*20.,-s*(38.+30.*k))),.060,.130-.016*k,.04,.5)
					ball("Shiny dragon",Vector3(s*.036,-.062,.030),Vector3(.042,.036,.056),9)
				cord("Shiny dragon",smooth([Vector3(0,-.030,-.040),Vector3(.030,-.070,-.080),Vector3(.080,-.060,-.090)],7),[.026,.018,.008],false,10)
				pad("Glow heart","heart",X(Vector3(.094,-.050,-.090),Vector3(0,0,-30)),Vector2(.044,.041),.012,32,true)
				for k in 4:petal("Horns",X(Vector3(0,.166-.034*k,-.046-.008*k),Vector3(-60,90,0)),.024,.026,.02,1.))
		"cloudy":
			puff("Fluff clouds",Vector3(0,.310,0),Vector3(.210,.140,.120),11)
			look(Vector3(0,.306,.072),.030,.017)
			for i in 6:cord("Glass rain",[Vector3((i-2.5)*.026,.232-.018*(i%2),.010),Vector3((i-2.5)*.026,.206-.018*(i%2),.010)],[.002,.006,.007],false,7)
			for i in 4:cord(["Red arc","Yellow arc","Green arc","Blue arc"][i],range(19).map(func(k):return Vector3(cos(PI*k/18.),sin(PI*k/18.),0)*(.096-.012*i)+Vector3(.040,.345,-.030)),.0065,false,8)
		"starling":
			star("Glow star",X(Vector3(0,.300,0)),.210)
			look(Vector3(0,.302,.033),.026,.017)
			for i in 4:ribbon(["Satin pink","Satin blue"][i%2],range(16).map(func(k):return Vector3(-.030-.010*k,.270-.010*k+.012*sin(k*.6+i),-.012*(i-1.5)-.004*k)),.020,Vector3.BACK)
			for i in 6:star("Glow star",X(Vector3(sin(i*2.4)*.130,.300+cos(i*2.4)*.100,.010),Vector3(0,0,i*30.)),.024)
		"hedgehog":
			ball("Skin",Vector3(0,.066,.024),Vector3(.130,.110,.140),16)
			for i in 90:
				var u:=.10+1.55*sqrt(fmod(i*.317,1.))
				var a:=TAU*fmod(i*.618,1.)
				var n:=Vector3(sin(u)*cos(a),cos(u),sin(u)*sin(a)).rotated(Vector3.RIGHT,-.75)
				crystal("Spines" if i%3 else "Spine tips",Transform3D(Basis(Quaternion(Vector3.UP,(n+Vector3(0,.1,-.25)).normalized())),Vector3(0,.070,-.010)+n*Vector3(.062,.062,.070)),.016,.042)
			ball("Eyes",Vector3(0,.066,.098),Vector3(.020,.016,.014),9)
			look(Vector3(0,.080,.084),.026,.013,false)
			for s in [-1.,1.]:ball("Skin",Vector3(s*.034,.010,.056),Vector3(.034,.020,.042),8)
			ball("Apple",Vector3(-.014,.158,-.022),Vector3(.052,.048,.052),12);leaf("Leaves",X(Vector3(-.014,.178,-.022),Vector3(0,0,-50)),.034)

# --- under her feet: flat enough to stand on ----------------------------------
func ground(id:String)->void:
	on("Stand")
	var flat:=func(part:String,shape:String,size:float,y:float)->void:pad(part,shape,X(Vector3(0,y,0),Vector3(-90,0,0)),Vector2(size,size),.004,72)
	match id:
		"magiccircle":
			on("Stand","spin",Vector3(0,.008,0))
			for r in [[.46,.0050],[.43,.0025],[.30,.0035]]:cord("Glow lines",ring(r[0],96),r[1],true,6)
			for k in 2:cord("Glow lines",range(3).map(func(i):return Vector3(sin(TAU*i/3.+k*PI),0,cos(TAU*i/3.+k*PI))*.43),.0040,true,6)
			for i in 12:
				var g:=TAU*i/12.
				put(X(Vector3(sin(g),0,cos(g))*.365,Vector3(-90,rad_to_deg(g),0)),func():
					if i%3==0:star("Glow symbols",X(Vector3.ZERO),.048)
					elif i%3==1:moon("Glow symbols",X(Vector3.ZERO),.056)
					else:pad("Glow symbols","heart",X(Vector3.ZERO),Vector2(.042,.040),.006,30))
		"meadow":
			flat.call("Grass","cloud",.96,.002)
			for i in 90:
				var g:=TAU*fmod(i*.618,1.)
				var r:=.30+.16*fmod(i*.37,1.)
				petal("Grass blades",X(Vector3(sin(g)*r,.002,cos(g)*r),Vector3(0,rad_to_deg(g)+i*50.,0))*X(Vector3.ZERO,Vector3(18.*sin(i*2.),0,0)),.011,.034+.020*fmod(i*.71,1.),.2,1.)
			for i in 22:
				var g:=TAU*(i+.5)/22.
				var r:=.34+.10*fmod(i*.43,1.)
				var p:=Vector3(sin(g)*r,.036+.020*(i%3),cos(g)*r)
				cord("Grass blades",[Vector3(p.x,0,p.z),p],.0024,false,5)
				daisy(["Petals pink","Petals white","Petals lilac"][i%3],"Flower hearts",X(p,Vector3(-58,rad_to_deg(g),0)),.054+.012*(i%2),8)
		"cloudrug":
			for i in 14:
				var g:=TAU*i/14.
				put(X(Vector3(sin(g)*.35,.030,cos(g)*.33),Vector3(0,rad_to_deg(g),0)),func():puff("Fluff clouds" if i%3 else "Fluff blush",Vector3.ZERO,Vector3(.190,.095,.130)*(1.+.12*sin(i*2.)),8))
			flat.call("Fluff clouds","circle",.70,.004)
			for i in 8:star("Glow stars",X(Vector3(sin(TAU*i/8.+.2)*.43,.060+.014*(i%2),cos(TAU*i/8.+.2)*.41),Vector3(-20,45.*i,i*20.)),.046)
		"lilypad":
			sheet("Lily pad",range(9).map(func(i):return PackedVector3Array(range(73).map(func(j):
				var a=.16+(TAU-.32)*j/72.
				var r=.45*i/8.
				return Vector3(sin(a+PI*.75)*r,.004+.022*pow(i/8.,8.),cos(a+PI*.75)*r)))),false)
			for i in 11:
				var a:=.30+(TAU-.60)*i/10.+PI*.75
				cord("Lily veins",[Vector3.ZERO+Vector3(0,.006,0),Vector3(sin(a)*.40,.007,cos(a)*.40)],[.006,.004,.001],false,5)
			put(X(Vector3(-.35,.012,.20)),func():
				for row in 3:
					for i in 8:petal(["Lotus deep","Lotus","Lotus light"][row],X(Vector3(0,.004+.006*row,0),Vector3(0,45.*i+22.*row,0))*X(Vector3.ZERO,Vector3(72.-24.*row,0,0)),.046-.006*row,.092-.012*row,.24,.7)
				for i in 9:ball("Flower hearts",Vector3(sin(i*2.4)*.003*i,.024,cos(i*2.4)*.003*i),Vector3.ONE*.009,6))
			for i in 9:ball("Glass drops",Vector3(sin(i*2.4)*(.14+.03*i),.010,cos(i*2.4)*(.14+.03*i)),Vector3(.026,.012,.022)*(1.-.05*i),9)
		"heartrug":
			flat.call("Lace","heart",1.04,.002)
			flat.call("Fluff rug","heart",.96,.005)
			for q in [[.78,"Satin stripe"],[.60,"Satin stripe"]]:cord(q[1],outline("heart",96).map(func(p):return Vector3(p.x*q[0],.0085,-p.y*q[0])),.0045,true,6)
			fluff("Fluff trim",outline("heart",72).map(func(p):return Vector3(p.x*.98,.012,-p.y*.98)),.030)
			for i in 14:
				var p:Vector2=outline("heart",14)[i]*.69
				pad("Hearts","heart",X(Vector3(p.x,.009,-p.y),Vector3(-90,0,0)),Vector2(.046,.043),.006,28)
		"pond":
			flat.call("Glass water","cloud",.90,.003)
			for r in [.40,.30,.20]:cord("Glow ripples",range(80).map(func(i):
				var a=TAU*i/80.
				return Vector3(sin(a),0,cos(a))*(r+.006*cos(a*5.))+Vector3(0,.008,0)),.0024,true,5)
			for i in 15:
				var g:=TAU*i/15.
				ball("Pebbles" if i%2 else "Pebbles light",Vector3(sin(g)*.44,.012,cos(g)*.43),Vector3(.074,.036,.058)*(1.+.2*sin(i*2.)),10)
			for i in 3:put(X(Vector3([-.27,.25,.02][i],.010,[.18,.22,-.30][i]),Vector3(0,[30,150,-60][i],0)),func():
				ball("Koi",Vector3.ZERO,Vector3(.034,.008,.090),11)
				ball("Koi spots",Vector3(0,.003,.012),Vector3(.022,.006,.028),8)
				for s in [-1.,1.]:petal("Koi",X(Vector3(0,.001,-.040),Vector3(-90,0,0))*X(Vector3.ZERO,Vector3(0,0,180.+s*26.)),.022,.040,.02,.4))
		"cakestand":
			turn("Porcelain",[Vector2(.0,.006),Vector2(.38,.006),Vector2(.44,.010),Vector2(.47,.026)],96,24,.012)
			cord("Gold rim",range(96).map(func(i):
				var a=TAU*i/96.
				return Vector3(sin(a),0,cos(a))*.471*(1.+.012*cos(24.*a))+Vector3(0,.027,0)),.0045,true,6)
			for i in 20:
				var g:=TAU*i/20.
				put(X(Vector3(sin(g)*.405,.010,cos(g)*.405)),func():
					for k in 4:ball("Cream",Vector3(0,.012*k,0),Vector3(.060-.014*k,.024,.060-.014*k),9)
					if i%2:berry(X(Vector3(0,.076,0),Vector3(0,0,8)),.040)
					else:ball("Cherry",Vector3(0,.056,0),Vector3.ONE*.030,10))
		"moonstage":
			flat.call("Velvet night","circle",.94,.003)
			moon("Glow moon",X(Vector3(-.06,.008,.04),Vector3(-90,0,24)),.86)
			cord("Gold rim",ring(.47,96).map(func(p):return p+Vector3(0,.006,0)),.0085,true,8)
			for i in 28:star("Glow stars",X(Vector3(sin(i*2.4),0,cos(i*2.4))*(.08+.0125*i)+Vector3(0,.011,0),Vector3(-90,0,i*30.)),.024+.014*(i%3))

func patch(id:String)->void:
	on("Patch")
	var base:=func(shape:String,w:float,h:float)->void:
		pad("Border",shape,X(Vector3.ZERO),Vector2(w,h),.007,60)
		cord("Border",outline(shape,120).map(func(p):return Vector3(p.x*w*.95,p.y*h*.95,.0025)),.0026,true,7)
		if cloth.has("Stitches"):stitches("Stitches",outline(shape,120).map(func(p):return Vector3(p.x*w*.85,p.y*h*.85,.0055)),20,.0017)
	match id:
		"rainbow":
			for i in 5:cord(["Red arc","Orange arc","Yellow arc","Green arc","Blue arc"][i],range(21).map(func(k):return Vector3(cos(PI*k/20.),sin(PI*k/20.),0)*(.056-.0088*i)+Vector3(0,-.018,.005)),.0050,false,8)
			for s in [-1.,1.]:pad("Glow hearts","heart",X(Vector3(s*.038,-.028,.004)),Vector2(.036,.034),.012,32)
		"frog":
			base.call("circle",.112,.112)
			ball("Felt",Vector3(0,-.008,.007),Vector3(.078,.056,.022),14)
			for s in [-1.,1.]:ball("Felt",Vector3(s*.021,.020,.008),Vector3(.030,.030,.020),10);ball("Shine",Vector3(s*.021,.021,.0155),Vector3(.020,.020,.008),9);ball("Eyes",Vector3(s*.021,.021,.0195),Vector3(.009,.011,.003),7);ball("Blush",Vector3(s*.026,-.012,.0155),Vector3(.013,.008,.004),7)
			cord("Eyes",smooth([Vector3(-.014,-.006,.0185),Vector3(-.007,-.013,.0190),Vector3(0,-.009,.0192),Vector3(.007,-.013,.0190),Vector3(.014,-.006,.0185)]),.0013,false,5)
		"duck":
			base.call("circle",.112,.112)
			ball("Felt",Vector3(-.006,-.016,.008),Vector3(.072,.044,.022),12)
			ball("Felt",Vector3(.012,.016,.010),Vector3(.042,.040,.022),12)
			ball("Beak",Vector3(.036,.013,.012),Vector3(.022,.011,.010),8)
			ball("Eyes",Vector3(.018,.022,.0205),Vector3(.006,.008,.003),7);ball("Blush",Vector3(.012,.010,.0205),Vector3(.010,.006,.002),6)
			petal("Wing",X(Vector3(.010,-.014,.016),Vector3(0,0,96)),.026,.036,.1,.3)
			for i in 3:cord("Water",range(9).map(func(k):return Vector3((k-4)*.0085+(i-1)*.004,-.036-.004*i+.0024*sin(k*1.6),.007)),.0014,false,5)
		"kitty":
			base.call("scallop",.114,.114)
			ball("Felt",Vector3(0,-.006,.007),Vector3(.076,.060,.022),14)
			for s in [-1.,1.]:
				petal("Felt",X(Vector3(s*.024,.010,.008),Vector3(0,0,-s*16.)),.030,.034,.04,1.);petal("Blush",X(Vector3(s*.024,.014,.011),Vector3(0,0,-s*16.)),.016,.020,.04,1.)
				for i in 2:cord("Eyes",[Vector3(s*.026,-.012-.006*i,.0155),Vector3(s*.044,-.010-.009*i,.0110)],.0007,false,4)
			look(Vector3(0,-.004,.0172),.017,.0078)
		"crown":
			base.call("circle",.112,.112)
			for i in 5:petal("Gold crown",X(Vector3((i-2)*.0145,-.018,.008),Vector3(0,0,-(i-2)*9.)),.022,.050-.006*absf(i-2.),.05,1.);ball("Pearl beads",Vector3((i-2)*.0195,.030-.0062*absf(i-2.),.012),Vector3.ONE*.008,7)
			cord("Gold crown",[Vector3(-.033,-.018,.010),Vector3(0,-.021,.013),Vector3(.033,-.018,.010)],.0060,false,8)
			for i in 3:ball("Glass gems",Vector3((i-1)*.018,-.019,.019),Vector3(.009,.009,.005),7)
		"bolt":
			base.call("star",.124,.124)
			var z:=[Vector2(.010,.040),Vector2(-.020,.0),Vector2(-.003,.0),Vector2(-.012,-.036),Vector2(.020,.008),Vector2(.004,.008)]
			for h in 2:sheet("Glow bolt",[PackedVector3Array(z.map(func(p):return Vector3(p.x,p.y,.004+.010*h))),PackedVector3Array(z.map(func(p):return Vector3(p.x*(1.-.9*h),p.y*(1.-.9*h),.014+.003*h)))])
		"donut":
			cord("Dough",ring(.034,40).map(func(p):return Vector3(p.x,p.z,.006)),.021,true,12,.55)
			cord("Icing",ring(.034,40).map(func(p):return Vector3(p.x,p.z,.0095)*Vector3(1.+.03*sin(p.x*300.),1.,1.)),.0180,true,12,.55)
			for i in 20:ball(["Sprinkles pink","Sprinkles blue","Sprinkles yellow"][i%3],Vector3(sin(i*2.4),cos(i*2.4),0)*(.026+.014*fmod(i*.37,1.))+Vector3(0,0,.0190),Vector3(.0075,.0028,.0028),5,Vector3(0,0,i*50.))
		"icecream":
			base.call("circle",.114,.114)
			put(X(Vector3(0,-.040,.010))*Transform3D(Basis.from_scale(Vector3(1,1,.5)),Vector3.ZERO),func():turn("Waffle",[Vector2(.001,0),Vector2(.012,.022),Vector2(.021,.040)],24))
			for k in 4:for s in [-1.,1.]:cord("Waffle lines",[Vector3(-s*(.003+.004*k),-.034+.010*k,.0145+.002*k),Vector3(s*(.006+.003*k),-.026+.010*k,.0145+.0015*k)],.0008,false,4)
			ball("Scoop pink",Vector3(-.011,.006,.011),Vector3(.036,.034,.024),11);ball("Scoop mint",Vector3(.012,.006,.011),Vector3(.036,.034,.024),11);ball("Scoop cream",Vector3(0,.026,.012),Vector3(.036,.034,.024),11)
			ball("Cherry",Vector3(0,.045,.014),Vector3.ONE*.014,8)
		"melon":
			base.call("circle",.112,.112)
			for q in [["Green rind",.044,.010],["Pale rind",.039,.012],["Flesh",.035,.015]]:sheet(q[0],range(6).map(func(i):return PackedVector3Array(range(21).map(func(k):
				var a=PI+PI*k/20.
				var r=q[1]*cos(PI*.5*i/5.)
				return Vector3(cos(a)*r,sin(a)*r+.018,.004+(q[2]-.004)*sin(PI*.5*i/5.))))),false)
			for i in 5:ball("Seeds",Vector3((i-2)*.012,.004-.008*(2.-absf(i-2.)),.0145),Vector3(.004,.007,.004),6)
			look(Vector3(0,.010,.0150),.011,.0050)
		"flake":
			base.call("circle",.112,.112)
			snowflake("Silver flake",X(Vector3(0,0,.010)),.086)
			for i in 6:ball("Pearl beads",Vector3(sin(TAU*(i+.5)/6.),cos(TAU*(i+.5)/6.),0)*.036+Vector3(0,0,.008),Vector3.ONE*.008,7)
		"paw":
			base.call("circle",.112,.112)
			paw("Felt",X(Vector3(0,-.002,.009)),.078)
			pad("Heart","heart",X(Vector3(0,-.012,.0145)),Vector2(.018,.017),.006,26)
		"toast":
			base.call("square",.112,.108)
			for q in [["Crust",1.,.006],["Bread",.84,.010]]:pad(q[0],"square",X(Vector3(0,-.006,q[2]-.002)),Vector2(.074,.060)*q[1],.010,40);for s in [-1.,1.]:ball(q[0],Vector3(s*.019,.022,q[2]),Vector3(.040,.028,.016)*q[1],10)
			look(Vector3(0,-.004,.0190),.014,.0068)
		"avocado":
			pad("Skin","drop",X(Vector3(0,.004,0)),Vector2(.128,.112),.008,48)
			pad("Flesh","drop",X(Vector3(0,.002,.004)),Vector2(.104,.092),.010,48)
			ball("Stone",Vector3(0,-.016,.013),Vector3(.034,.034,.022),12)
			ball("Shine",Vector3(-.006,-.008,.0235),Vector3(.007,.008,.002),6)
			look(Vector3(0,.012,.0140),.010,.0048,false)
		"sun":
			for i in 14:petal("Rays",X(Vector3(0,0,.003),Vector3(0,0,360.*i/14.))*X(Vector3(0,.028,0)),.018,.030 if i%2 else .022,.05,.8)
			pad("Glow sun","circle",X(Vector3(0,0,.002)),Vector2(.072,.072),.014,40)
			look(Vector3(0,.002,.0155),.013,.0070)
		"clover":
			base.call("circle",.112,.112)
			clover("Felt",X(Vector3(0,.004,.010)),.072)
			cord("Felt",smooth([Vector3(0,0,.010),Vector3(.006,-.022,.009),Vector3(.016,-.038,.007)]),.0026,false,6)
			ball("Glow dew",Vector3(-.014,.018,.0165),Vector3(.008,.008,.004),7)
		"unicorn":
			base.call("circle",.112,.112)
			ball("Felt",Vector3(0,-.006,.007),Vector3(.064,.064,.022),14)
			for s in [-1.,1.]:petal("Felt",X(Vector3(s*.022,.016,.008),Vector3(0,0,-s*22.)),.018,.026,.05,.8)
			put(X(Vector3(0,.018,.012)),func():cord("Gold horn",range(9).map(func(k):return Vector3(0,.0042*k,.0)),[.0062,.004,.0008],false,9);for k in 4:cord("Border",[Vector3(-.005+.001*k,.004+.007*k,.004),Vector3(.005-.001*k,.007+.007*k,.004)],.0007,false,4))
			for i in 6:ball(["Hair pink","Hair blue"][i%2],Vector3(-.026+.007*i,.018+.004*sin(i*2.),.0135),Vector3(.016,.013,.010),8)
			look(Vector3(0,-.006,.0174),.015,.0070)
		"stamp":
			pad("Paper","square",X(Vector3.ZERO),Vector2(.104,.120),.006,56)
			for i in 28:
				var a:Vector2=outline("square",28)[i]
				ball("Paper",Vector3(a.x*.106,a.y*.122,.001),Vector3(.0085,.0085,.005),6)
			pad("Picture","square",X(Vector3(0,.004,.003)),Vector2(.078,.086),.006,44)
			blossom("Blossoms","Blossom hearts",X(Vector3(0,.006,.009)),.060)
			for k in 3:cord("Ink",range(13).map(func(i):return Vector3(-.006+.0042*i,-.036+.007*k+.002*sin(i*1.4),.0100)),.0009,false,4)
		_:super(id)

func eyes(id:String)->void:
	if id not in ["flowers","moons","rainbowshine","doll"]:
		super(id)
		return
	for s in ["L","R"]:
		on("Eye_"+s)
		var side:=-1. if s=="L" else 1.
		match id:
			"flowers":
				for i in 5:petal("Glow petals",X(Vector3(-.010,.018,.013),Vector3(0,0,72.*i)),.013,.016,.05)
				ball("Glow shine",Vector3(-.010,.018,.015),Vector3(.007,.007,.004),6)
			"moons":moon("Glow moons",X(Vector3(-.006,.014,.012),Vector3(0,0,-20)),.038);star("Glow shine",X(Vector3(.010,.024,.012)),.012)
			"rainbowshine":
				for i in 3:cord(["Glow pink","Glow yellow","Glow blue"][i],range(9).map(func(k):
					var a=lerpf(-2.2,-.95,k/8.)
					return Vector3(cos(a)*(.021-.0045*i),sin(a)*(.037-.006*i),.0085+.0005*i)),.0021,false,6)
				ball("Glow shine",Vector3(-.009,.020,.012),Vector3(.016,.020,.005),7)
			"doll":
				for i in 5:cord("Lashes",smooth([Vector3(side*(-.012+.009*i),.049-.0035*i*i*.6,.008),Vector3(side*(-.014+.013*i),.061-.0035*i*i*.6,.012),Vector3(side*(-.018+.017*i),.071-.0035*i*i*.6,.010)]),[.0036,.0026,.0008],false,6)
				for i in 2:cord("Lashes",[Vector3(side*(.012+.009*i),-.044+.008*i,.008),Vector3(side*(.017+.013*i),-.055+.007*i,.010)],[.0026,.0018,.0006],false,5)
				ball("Glow shine",Vector3(-.009,.019,.012),Vector3(.018,.022,.005),8)
		ball("Glow shine",Vector3(.006,-.032,.011),Vector3(.009,.009,.004),6)

func aura(id:String)->void:
	if id not in ["leaves","paws","planets","confetti","clovers","lanterns","bees","sparkle"]:
		super(id)
		return
	var mote:=func(i:int)->void:on("Mote%d"%i)
	match id:
		"leaves":
			for i in 3:
				mote.call(i)
				var part:String=["Leaves red","Leaves gold","Leaves brown"][i]
				if i==0:for k in 5:petal(part,X(Vector3(0,-.01,0),Vector3(0,0,(k-2)*46.)),.026,.050-.006*absf(k-2.),.1,1.)
				else:leaf(part,X(Vector3(0,-.03,0)),.074)
				cord("Stems",[Vector3(0,-.034,.002),Vector3(.002,.020,.006)],[.0022,.0018,.0008],false,5)
		"paws":
			mote.call(0);paw("Glow paws",X(Vector3.ZERO),.070)
			mote.call(1);paw("Satin paws",X(Vector3.ZERO,Vector3(0,0,18)),.050)
			mote.call(2);pad("Glow paws","heart",X(Vector3.ZERO),Vector2(.036,.034),.012,30,true)
		"planets":
			mote.call(0);ball("Planet peach",Vector3.ZERO,Vector3.ONE*.062,14);cord("Gold ring",ring(.050,40).map(func(p):return p.rotated(Vector3.RIGHT,.4).rotated(Vector3.BACK,.3)),.0038,true,7)
			mote.call(1);ball("Planet blue",Vector3.ZERO,Vector3.ONE*.048,12);puff("Clouds",Vector3(0,.004,.018),Vector3(.030,.014,.010),5)
			mote.call(2);star("Glow stars",X(Vector3.ZERO),.050)
			mote.call(3);ball("Planet lilac",Vector3.ZERO,Vector3.ONE*.040,11);for i in 5:ball("Clouds",Vector3(sin(i*2.4)*.012,cos(i*2.4)*.012,.0165),Vector3(.007,.007,.003),6)
		"confetti":
			for i in 5:
				mote.call(i)
				var part:String=["Satin pink","Satin yellow","Satin blue","Satin mint","Glow stars"][i]
				if i==4:star(part,X(Vector3.ZERO),.040)
				elif i%2:ribbon(part,range(16).map(func(k):return Vector3(.012*cos(k*.7),-.032+.0042*k,.012*sin(k*.7))),.010,Vector3.UP)
				else:pad(part,"square",X(Vector3.ZERO),Vector2(.030,.022),.003,20,true)
		"clovers":
			mote.call(0);clover("Leaves",X(Vector3.ZERO),.072)
			mote.call(1);clover("Leaves light",X(Vector3.ZERO,Vector3(0,0,20)),.050,3)
			mote.call(2);ball("Glow dust",Vector3.ZERO,Vector3.ONE*.016,7);ball("Glow dust",Vector3(.018,.012,0),Vector3.ONE*.010,6)
		"lanterns":
			mote.call(0)
			turn("Glow paper",[Vector2(.0,.044),Vector2(.026,.040),Vector2(.034,.010),Vector2(.024,-.034)],24)
			cord("Gold rims",ring(.024,24).map(func(p):return p+Vector3(0,-.034,0)),.0028,true,6);pad("Hearts","heart",X(Vector3(0,.004,.032)),Vector2(.020,.019),.005,26)
			mote.call(1);ball("Glow paper",Vector3.ZERO,Vector3(.040,.036,.040),12)
			for y in [-.010,0.,.010]:cord("Gold rims",ring(sqrt(1.-pow(y/.018,2.))*.0200,20).map(func(p):return p+Vector3(0,y,0)),.0010,true,4)
			cord("Hearts",[Vector3(0,-.018,0),Vector3(0,-.040,0)],[.002,.003,.004],false,6)
		"bees":
			mote.call(0);tiny_bee(X(Vector3.ZERO,Vector3(0,30,0)),.070)
			mote.call(1);daisy("Petals","Honey",X(Vector3.ZERO),.056)
			mote.call(2);ball("Glow honey",Vector3.ZERO,Vector3(.018,.024,.018),8)
		"sparkle":
			mote.call(0);for i in 4:petal("Glow sparkles",X(Vector3.ZERO,Vector3(0,0,90.*i)),.022,.066 if i%2 else .046,.0,1.)
			mote.call(1);for i in 8:petal("Glow pink",X(Vector3.ZERO,Vector3(0,0,45.*i)),.009,.040 if i%2 else .022,.0,1.)
			mote.call(2);crystal("Glass gems",X(Vector3(0,-.018,0)),.026,.044);crystal("Glass gems",X(Vector3(0,-.012,0),Vector3(180,0,0)),.026,.022)
	on("Light");light(1.9,Vector3.ZERO)

func sew(spot:String,id:String,colors:Dictionary)->Node3D:
	var make:={"shared_cape":cape,"shared_waist":waist,"shared_tail":tail,"shared_earring":earring,"shared_mouth":mouth,"shared_gloves":glove,"shared_legs":leg,"shared_friend":friend,"shared_ground":ground}
	if not make.has(spot):return super(spot,id,colors)
	var out:=start(colors)
	make[spot].call(id)
	finish()
	return out
