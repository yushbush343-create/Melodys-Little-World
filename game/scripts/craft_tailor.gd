extends "res://scripts/race_tailor.gd"
## Everything from the craft table: 100 handmade things in three colours the
## player picks, the wearable ones again on Melody, 100 secret dishes and tools.
const Craft := preload("res://play/craft_data.gd")
const Secret := preload("res://play/secret_data.gd")
const Sets := preload("res://scripts/atelier_sets.gd")
const PA := "#F28BA7"
const PB := "#FFF1DF"
const PC := "#8CCBB1"
const GOLDEN := "#EDC062"
const WOOD := "#C98F5C"
var worn := false # sewn onto her, so colours carry names she can dye
var _named := {}

func make(kind:String,id:String)->Node3D:
	var how:=""
	if kind=="toy" and id.begins_with("made_"):how="m_"+id.get_slice("_",1)
	elif kind=="dish" and Secret.LIST.has(id):how="secret"
	elif kind=="tool" and has_method("k_"+id):how="k_"+id
	elif kind=="tool" and id.begins_with("charm_"):how="charm"
	elif kind=="icon" and has_method("j_"+id):how="j_"+id
	else:return super(kind,id)
	start({"Strawberry":"#E9394F","Seeds":"#FFE39A","Leaves":"#6FAE62","Candy white":"#FFFAF5","Candy swirl":"#F0718F","Wrapper":"#FFE3EC"})
	on("Stand")
	if how=="charm":
		match id.trim_prefix("charm_"):
			"leaf":leaf(c("#7DB874","Satin"),X(V),.1)
			_:charm(id.trim_prefix("charm_"),V,.1)
	elif how=="secret":secret(Secret.LIST[id][4])
	elif kind=="toy":call(how,int(id.get_slice("_",2)))
	else:call(how)
	finish()
	for m in piece.find_children("*","MeshInstance3D",true,false):m.layers=1
	return piece

func c(hex:String,surface:="Soft")->String:
	if not worn:return super(hex,surface)
	var part:=surface+" "
	if hex in Craft.PARTS:part+=["main","second","accent"][Craft.PARTS.find(hex)]
	else:
		if not _named.has(surface+hex):_named[surface+hex]="detail %d"%(_named.size()+1)
		part+=_named[surface+hex]
	if not cloth.has(part):cloth[part]=_material(part,Color(hex))
	return part

## The worn one, sewn in the space of her joint like every shared piece.
func sew_made(craft:String,n:int)->Node3D:
	worn=true
	var out:=start({"Strawberry":"#E9394F","Seeds":"#FFE39A","Leaves":"#6FAE62","Candy white":"#FFFAF5","Candy swirl":"#F0718F","Wrapper":"#FFE3EC"})
	match craft:
		"plush":
			on("Grip")
			put(X(v3(0,-.05,.0),V,.72),func():m_plush(n))
		"embroid":
			on("Patch")
			stitchery(n,.058)
			for g in _geo.values():
				for i in g[0].size():g[0][i].z+=.003-(g[0][i].x*g[0][i].x+g[0][i].y*g[0][i].y)/.5
		"knit":
			on("Body")
			scarf(n)
		"bracelet","ring":
			for s in [-1.,1.]:
				on("Forearm_L" if s<0. else "Forearm_R")
				at=Transform3D(Basis(Quaternion(Vector3.DOWN,Vector3(s*.52,-.72,.46).normalized())),Vector3(s*.004,-.002,.004))
				if craft=="bracelet":wristlet(n,.076)
				elif s>0.:
					at.origin=Vector3(s*.012,-.024,.010)
					put(X(v3(0,-.044,0)),func():finger(n,.0575))
		"bow":
			on("Head")
			var d:=Vector3(-.72,.62,.62)
			at=Transform3D(lie(hoodpoint(d),d+Vector3(.12,0,.25)))
			knotbow(n,.2)
		"crown":
			on("Head")
			at=X(Vector3(-.018,.212,.066),Vector3(17,0,4))
			wreath(n,.158)
	finish()
	return out
func hoodpoint(d:Vector3)->Vector3:return hood(d,.012)

func a(s:="Soft")->String:return c(PA,s)
func b(s:="Soft")->String:return c(PB,s)
func e(s:="Soft")->String:return c(PC,s)
func circ(n:int,r:float,y:=0.)->Array:return range(n).map(func(i):return v3(sin(TAU*i/n)*r,y,cos(TAU*i/n)*r))
func face3(p:Vector3,s:float)->void:
	for k in [-1.,1.]:blob("#F7A3B0",p+v3(k*s*.62,-s*.16,-.004),v3(s*.30,s*.18,s*.10),"Satin")
	smile(p,s)
func bun3(n:int,r:float)->Array:return range(n).map(func(i):
	var t:float=acos(1.-2.*(i+.5)/n)
	var g=i*2.39996
	return v3(sin(t)*sin(g),cos(t),sin(t)*cos(g))*r)

# --- plushies ---------------------------------------------------------------
func m_plush(n:int)->void:
	match n:
		0:
			friend(PA,{"belly":PB,"ear":"round","inner":PC,"nose":"#6B4636","tail":PA})
			bow(e("Satin"),X(v3(0,.137,.086)),.075,c(GOLDEN,"Gold"))
			for k in 9:blob(PB,v3(-.045+.011*k,.262+.006*sin(k*2.),.070-.002*absf(k-4)),Vector3.ONE*.010,"Pearl")
		1:
			friend(PB,{"belly":"","ear":"floppy","inner":PA,"nose":PA})
			for p in bun3(26,.078):if p.z<.05:blob(PB,p+v3(0,.09),Vector3.ONE*.050,"Fluff")
			for i in 7:blob(PB,v3(-.054+.018*i,.292+.012*sin(i*.52),.02),Vector3.ONE*.036,"Fluff")
			pad(a("Satin"),"cloud",X(v3(0,.085,.098)),Vector2(.085,.062),.016)
			for k in 3:pad(e("Satin"),"drop",X(v3(-.022+.022*k,.045,.108),Vector3(0,0,180)),Vector2(.012,.018),.005)
		2:
			blob(PB,v3(0,.090),v3(.235,.175,.190),"Fluff")
			for i in 13:
				var g:=(i-6)*.24
				cord(b("Fluff"),smooth([v3(sin(g)*.030,.186,.010+cos(g)*.012),v3(sin(g)*.075,.166,.030+cos(g)*.040),v3(sin(g)*.108,.115,.022+cos(g)*.070)]),.007)
			blob(PA,v3(0,.190),v3(.052,.030,.048),"Fluff")
			for k in [-1.,1.]:
				pad(b("Fluff"),"drop",X(v3(k*.070,.196,.006),Vector3(0,0,-k*20)),Vector2(.058,.074),.030,36,true)
				pad(a("Satin"),"drop",X(v3(k*.069,.192,.022),Vector3(0,0,-k*20)),Vector2(.030,.042),.006)
				blob(PB,v3(k*.050,.014,.070),v3(.052,.030,.058),"Fluff")
				for j in 2:rod("#8A6A5E",v3(k*.070,.082-.013*j,.088),v3(k*.112,.088-.020*j,.076),.0016)
			face3(v3(0,.085,.099),.105)
			cord(e("Satin"),smooth([v3(.080,.040,-.070),v3(.135,.060,-.080),v3(.140,.110,-.060),v3(.115,.130,-.050)]),.013)
		3:
			friend(PA,{"belly":PB,"ear":"none","nose":""})
			for i in 7:
				var g:=-.45+i*.42
				put(X(v3(0,.205+cos(g)*.082,.004-sin(g)*.084),Vector3(-rad_to_deg(g),0,0)),func():pad(e("Satin"),"drop",X(V,Vector3(0,90,0)),Vector2(.040,.052)*(1.-.05*i),.016,30,true))
			blob(PA,v3(0,.050,-.095),v3(.080,.066,.110),"Fluff")
			blob(PA,v3(0,.064,-.160),v3(.040,.036,.060),"Fluff",Vector3(-30,0,0))
			for k in [-1.,1.]:blob(PB,v3(k*.013,.186,.099),v3(.011,.014,.007),"Satin")
			put(X(v3(.060,.262,.056),Vector3(-20,20,0),.9),func():daisy(b("Satin"),c(GOLDEN),X(V),.046))
		4:
			blob(PA,v3(0,.150),v3(.200,.185,.185),"Fluff")
			for i in 8:
				var g:=TAU*i/8.
				var o:=v3(sin(g),0,cos(g))
				cord(a("Fluff"),smooth([o*.055+v3(0,.078),o*.100+v3(0,.038),o*.128+v3(0,.024),o*.150+v3(0,.050)]),[.026,.024,.021,.018,.017,.016,.016,.016,.015,.015,.014,.014,.013,.012,.011,.010])
				for j in 2:blob(PB,o*(.112+.022*j)+v3(0,.012+.006*j),v3(.012,.006,.012),"Satin")
			face3(v3(0,.140,.091),.105)
			pad(e("Satin"),"heart",X(v3(0,.084,.094),Vector3(12,0,0)),Vector2(.050,.048),.014)
			put(X(v3(-.055,.232,.030),Vector3(-22,-20,22)),func():bow(b("Satin"),X(V),.075,c(GOLDEN,"Gold")))

# --- embroidery: a round picture facing you ----------------------------------
func stitchery(n:int,r:float)->void:
	pad(b("Soft"),"circle",X(V),Vector2(r,r)*1.95,r*.05,56)
	for i in 9: # the weave of the cloth
		var y:=(i-4)*r*.2
		var x:=sqrt(maxf(0.,r*r*.86-y*y))
		cord(b(),[v3(-x,y,r*.045),v3(x,y,r*.045)],r*.006,false,4)
	for k in 2:cord(c(WOOD,"Satin"),outline("circle",72).map(func(p):return v3(p.x,p.y)*r*(2.02+.10*k)+v3(0,0,r*.05)),r*(.050-.008*k),true)
	rod(GOLDEN,v3(-r*.10,r*1.10,r*.05),v3(r*.10,r*1.10,r*.05),r*.05,"Gold")
	var z:=r*.07
	var line:=func(p:String,l:Array,m:int)->void:stitches(p,smooth(l).map(func(q):return v3(q.x*r,q.y*r,z)),m,r*.030)
	match n:
		0:
			pad(c("#FFE9A8","Satin"),"circle",X(v3(.30,.36)*r+v3(0,0,z)),Vector2(r,r)*.56,r*.07)
			pad(b(),"circle",X(v3(.42,.44)*r+v3(0,0,z*1.2)),Vector2(r,r)*.46,r*.06)
			for i in 5:star(a("Satin"),X(v3([-.55,-.2,.62,-.7,.05][i],[.5,.68,.02,.1,.24][i])*r+v3(0,0,z)),r*.17)
			for i in 7:
				var x:=-.66+.22*i
				line.call(e(),[v3(x,-.78),v3(x+.03,-.5),v3(x,-.25-.10*(i%2))],7)
				daisy(a("Satin"),c(GOLDEN),X(v3(x,-.25-.10*(i%2))*r+v3(0,0,z*1.2)),r*.24,7)
		1:
			pad(a("Satin"),"scallop",X(v3(0,-.38)*r+v3(0,0,z)),Vector2(1.15,.72)*r,r*.10)
			line.call(b(),[v3(-.45,-.30),v3(0,-.38),v3(.45,-.30)],12)
			cord(a("Satin"),smooth([v3(.52,-.22),v3(.82,-.26),v3(.78,-.52),v3(.50,-.52)]).map(func(q):return q*r+v3(0,0,z)),r*.05)
			charm("cat",v3(0,.22*r,z*1.1),r*.95,V,.4)
			for k in [-1.,1.]:charm("heart",v3(k*.62*r,.45*r,z),r*.24,V,.4)
			line.call(e(),[v3(-.8,-.80),v3(0,-.90),v3(.8,-.80)],16)
		2:
			for i in 12:
				var g:=TAU*i/12.
				put(X(v3(sin(g),cos(g))*r*.66+v3(0,0,z),Vector3(0,0,-rad_to_deg(g))),func():
					leaf(e("Satin"),X(v3(-.10*r,0),Vector3(0,0,62)),r*.30)
					if i%3==0:berry(X(V,Vector3(-90,0,0)),r*.24)
					elif i%3==1:blossom(a("Satin"),c(GOLDEN),X(v3(0,0,r*.03)),r*.28)
					else:blob(PA,v3(0,0,r*.04),Vector3.ONE*r*.13,"Shiny"))
			bow(a("Satin"),X(v3(0,-.72*r,z*1.6)),r*.5,c(GOLDEN,"Gold"))
			charm("heart",v3(0,0,z),r*.46,V,.4)
		3:
			charm("whale",v3(-.05*r,.02*r,z),r*1.05,V,.4)
			for k in 3:line.call([a(),e(),a()][k],range(9).map(func(i):return v3(-.72+.18*i,-.46-.15*k+.05*(-1. if i%2 else 1.))),14)
			for i in 3:charm("note",v3([.45,.62,.30][i]*r,[.50,.22,.74][i]*r,z),r*.24,Vector3(0,0,-14*i),.4)
		4:
			pad(c("#FFE7BE","Satin"),"square",X(v3(0,-.22)*r+v3(0,0,z)),Vector2(.86,.66)*r,r*.08)
			for k in 4:for i in 6-k:pad(a("Satin"),"drop",X(v3(-.42+.09*k+.17*i,.14+.12*k)*r+v3(0,0,z*(1.3+.1*k))),Vector2(.20,.24)*r,r*.05)
			pad(e("Satin"),"scallop",X(v3(0,-.34)*r+v3(0,0,z*1.5)),Vector2(.26,.44)*r,r*.05)
			for k in [-1.,1.]:
				pad(c("#FFE9A8","Glow"),"square",X(v3(k*.28,-.14)*r+v3(0,0,z*1.5)),Vector2(.18,.18)*r,r*.04)
				for i in 3:daisy(a("Satin"),c(GOLDEN),X(v3(k*(.42+.13*i),-.60+.05*i)*r+v3(0,0,z*1.3)),r*.17,6)
			line.call(e(),[v3(-.8,-.62),v3(0,-.70),v3(.8,-.62)],20)
			charm("cloud",v3(-.42*r,.62*r,z),r*.36,V,.4)
func m_embroid(n:int)->void:
	put(X(v3(0,.098,.006),Vector3(-12,0,0)),func():stitchery(n,.080))
	for k in [-1.,1.]:rod(WOOD,v3(k*.030,.17,-.018),v3(k*.066,0,.030),.0052,"Satin")
	rod(WOOD,v3(0,.17,-.022),v3(0,0,-.070),.0052,"Satin")
	rod(WOOD,v3(-.066,.016,.030),v3(.066,.016,.030),.006,"Satin")
	blob(PA,v3(.052,.014,.052),Vector3.ONE*.028,"Fluff")

# --- knitting ----------------------------------------------------------------
func plait(part:String,line:Array,w:float,m:int)->void: # a row of knitted V stitches
	var l:=smooth(line,4)
	for i in m:
		var p:Vector3=l[i*(l.size()-1)/maxi(1,m-1)]
		var q:Vector3=l[mini(l.size()-1,i*(l.size()-1)/maxi(1,m-1)+1)]
		var d:=(q-p).normalized() if q!=p else Vector3.RIGHT
		var side:=d.cross(Vector3(p.x,0,p.z).normalized()).normalized()
		for k in [-1.,1.]:cord(part,[p-side*k*w*.5-d*w*.30,p+d*w*.30],w*.24,false,6)
func scarf(n:int)->void:
	var line:=func(r:float,y:float,dip:float,m:int)->Array:return range(m).map(func(i):return around(r,TAU*i/m,y-dip*pow(maxf(0.,cos(TAU*i/m)),3.)))
	var tail:=func(x:float,y0:float,y1:float,part:String,w:float)->void:
		for i in 9:
			var y:=lerpf(y0,y1,i/8.)
			for k in [-1.,0.,1.]:blob(PA if part=="a" else PB if part=="b" else PC,v3(x+k*w*.32,y+.004*absf(k),.186+.0040*i),v3(w*.36,.020,.024),"Fluff",Vector3(0,0,k*22))
	match n:
		0:
			for k in 2:cord([a("Fluff"),b("Fluff")][k],line.call(.166+.004*k,.172-.024*k,.012,72),.018,true,10,.85)
			for i in 22:
				var g:=TAU*i/22.
				blob([PB,PC,PA][i%3],around(.184,g,.166-.012*pow(maxf(0.,cos(g)),3.)),Vector3.ONE*.020,"Fluff")
			tail.call(.060,.128,-.030,"a",.064)
			for i in 4:puff(e("Fluff"),v3(.036+.016*i,-.052,.226),Vector3.ONE*.022,8)
		1:
			for k in 4:cord([a("Fluff"),b("Fluff")][k%2],line.call(.160+.010*sin(k*1.1),.196-.017*k,.010,72),.014,true,10,.9)
			for q in 2:cord(e("Fluff"),range(90).map(func(i):
				var g=TAU*i/90.
				return around(.186,g,.170+.014*sin(g*11.+q*PI))+Vector3(0,-.010*pow(maxf(0.,cos(g)),3.),0)),.0075,true,8)
			for k in 3:blob(GOLDEN,v3(.075,.176-.018*k,.166-.004*k),Vector3(.013,.013,.007),"Gold")
		2:
			cord(b("Fluff"),line.call(.168,.164,.014,72),.026,true,12,.6)
			for i in 13:
				var g:=TAU*i/13.
				pad([a("Satin"),e("Satin")][i%2],"heart",lie(around(.188,g,.160-.014*pow(maxf(0.,cos(g)),3.)),Vector3(sin(g),.1,cos(g))),Vector2(.034,.032),.009)
			for k in 2:
				tail.call(-.052+.062*k,.126,-.020-.03*k,"b",.056)
				for i in 3:pad([a("Satin"),e("Satin")][(i+k)%2],"heart",X(v3(-.052+.062*k,.096-.044*i,.205+.004*i)),Vector2(.036,.034),.008)
				for i in 5:cord(a("Fluff"),[v3(-.074+.062*k+.011*i,-.028-.03*k,.222),v3(-.075+.062*k+.011*i,-.056-.03*k,.224)],.0042,false,5)
		3:
			for k in 4:cord([e("Fluff"),b("Fluff")][k%2],line.call(.164+.012*k,.182-.018*k,.020+.012*k,72),.013,true,8,.8)
			for i in 18:
				var g:=TAU*i/18.
				leaf([e("Satin"),a("Satin")][i%2],lie(around(.202,g,.118-.056*pow(maxf(0.,cos(g)),3.)),Vector3(sin(g),.2,cos(g)),1.,180.),.050)
			put(X(v3(0,.108,.214),Vector3(-10,0,0)),func():rose(a("Satin"),X(V),.056))
		4:
			for k in 3:cord([a("Fluff"),b("Fluff"),a("Fluff")][k],line.call(.170+.008*sin(k*1.6),.190-.022*k,.016,72),.020,true,10,.85)
			for i in 14:
				var g:=TAU*i/14.
				var p:=around(.188,g,.134-.016*pow(maxf(0.,cos(g)),3.))
				blob(PC,p+v3(0,-.006),Vector3.ONE*.013,"Fluff")
				for j in 3:cord(e("Fluff"),[p+v3((j-1)*.004,-.010),p+v3((j-1)*.007,-.036)],.0028,false,5)
			bow(b("Satin"),X(v3(.02,.160,.204),Vector3(-8,8,0)),.090,c(GOLDEN,"Gold"))
func m_knit(n:int)->void:
	# Folded on a little wooden rest, with the needles still in it.
	box(WOOD,v3(0,.010),Vector3(.200,.018,.120),"Satin")
	for k in 4:
		var y:=.034+.027*k
		var h:Array=[[PA,PB],[PA,PC],[PB,PA],[PC,PB],[PA,PB]][n]
		box(h[k%2],v3(0,y),Vector3(.180-.006*k,.028,.104),"Fluff")
		for i in 14:
			for q in [-1.,1.]:cord(c(h[(k+1)%2 if n!=1 else k%2],"Fluff"),[v3(-.080+.0124*i,y+.008,.053),v3(-.080+.0124*i+q*.005,y-.008,.054)],.0030,false,5)
	match n:
		0:for i in 7:blob([PB,PC][i%2],v3(-.072+.024*i,.142,.020*sin(i*2.)),Vector3.ONE*.024,"Fluff")
		1:for q in 2:cord(e("Fluff"),range(30).map(func(i):return v3(-.080+.0055*i,.138,.014*sin(i*.6+q*PI))),.008)
		2:for i in 3:pad([a("Satin"),e("Satin"),a("Satin")][i],"heart",up(v3(-.052+.052*i,.133,0)),Vector2(.044,.042),.014)
		3:for i in 7:leaf([e("Satin"),a("Satin")][i%2],up(v3(-.070+.023*i,.133,.0),30.*(i%2)),.052)
		4:for i in 8:for j in 3:cord(e("Fluff"),[v3(-.080+.023*i,.130,.054),v3(-.083+.023*i+.003*j,.094,.064)],.0026,false,5)
	for k in [-1.,1.]:
		rod("#F6E3C2",v3(k*.085,.160,-.02),v3(-k*.050,.150,.03),.0040,"Satin")
		blob(GOLDEN,v3(k*.085,.160,-.02),Vector3.ONE*.013,"Gold")
	blob(PA,v3(.118,.026,.050),Vector3.ONE*.052,"Fluff")
	for i in 5:cord(b("Fluff"),ring(.0265,24).map(func(p):return Basis.from_euler(Vector3(i*.6,i*1.1,0))*p+v3(.118,.026,.050)),.0022,true,5)

# --- bracelets: a loop lying flat -----------------------------------------------
func wristlet(n:int,r:float)->void:
	match n:
		0:
			beads(b("Pearl"),circ(200,r),22,.017,a("Candy"),3)
			for i in 6:candy(X(v3(sin(TAU*i/6.)*(r+.008),-.004,cos(TAU*i/6.)*(r+.008)),Vector3(0,60*i,0)),.030,a("Candy"))
			beads(e("Candy"),circ(200,r-.002,.013),26,.009)
		1:
			cord(e("Satin"),circ(48,r),.0040,true)
			for i in 11:
				var g:=TAU*i/11.
				daisy([b("Satin"),a("Satin")][i%2],c(GOLDEN),lie(v3(sin(g)*(r+.004),0,cos(g)*(r+.004)),v3(sin(g),.1,cos(g))),.038,8)
		2:
			for k in 2:cord(c(GOLDEN,"Gold"),circ(48,r+.001*k,.006*k),.0032,true)
			for i in 7:
				var g:=TAU*i/7.
				var p:=v3(sin(g)*(r+.004),-.018,cos(g)*(r+.004))
				cord(c(GOLDEN,"Gold"),[p+v3(0,.018),p+v3(0,.004)],.0014,false,5)
				star([a("Candy"),e("Candy"),b("Pearl")][i%3],lie(p,v3(sin(g),0,cos(g))),.032)
		3:
			for q in 3:cord([a("Fluff"),b("Fluff"),e("Fluff")][q],range(120).map(func(i):
				var g=TAU*i/120.
				var f=g*9.+q*TAU/3.
				return v3(sin(g)*(r+.006*cos(f)),.011*sin(f),cos(g)*(r+.006*cos(f)))),.0062,true,7)
			for k in [-1.,1.]:
				blob(PA,v3(k*.012,-.010,r+.006),Vector3.ONE*.012,"Fluff")
				for j in 3:cord([a("Fluff"),b("Fluff"),e("Fluff")][j],[v3(k*.012+(j-1)*.004,-.012,r+.006),v3(k*.016+(j-1)*.006,-.044,r+.010)],.0024,false,5)
		4:
			beads(b("Pearl"),circ(160,r),26,.013,a("Pearl"),4)
			for i in 6:
				var g:=TAU*i/6.
				put(lie(v3(sin(g)*(r+.006),-.010,cos(g)*(r+.006)),v3(sin(g),0,cos(g))),func():
					if i%2:for j in 5:petal(a("Pearl"),X(V,Vector3(0,0,(j-2)*24)),.010,.030,.3)
					else:for j in 5:petal(e("Pearl"),X(V,Vector3(0,0,j*72)),.009,.018,.2)
					blob(PB,v3(0,.002,.006),Vector3.ONE*.009,"Pearl"))
func m_bracelet(n:int)->void:
	# On a velvet roll, like in a good shop.
	put(X(v3(0,.076,0),Vector3(0,0,90)),func():
		lathe("#7B5A6E",[0,-.090,.036,-.090,.044,-.080,.044,.080,.036,.090,0,.090],"Velvet")
		for k in [-1.,1.]:cord(c(GOLDEN,"Gold"),circ(30,.042,k*.080),.0026,true))
	lathe("#FFF6EA",[0,0,.078,0,.080,.006,.070,.012,0,.012],"Satin")
	put(X(v3(0,.076,0),Vector3(0,14,90)),func():wristlet(n,.054))

# --- rings: a hoop lying flat, its stone toward +Z --------------------------------
func finger(n:int,r:float)->void:
	cord(c(GOLDEN,"Gold"),ring(r,48),.0056,true)
	var was:=at
	at=at*X(v3(0,0,r+.004))
	match n:
		0:
			for i in 7:petal(e("Pearl"),X(V,Vector3(0,0,i*51.4)),.015,.034,.35)
			blob(PA,v3(0,0,.012),v3(.040,.044,.026),"Candy")
			blob("#FFFFFF",v3(-.008,.010,.024),v3(.009,.012,.004),"Glow")
		1:
			for k in [-1.,1.]:
				pad([a("Candy"),e("Candy")][int(k>0)],"heart",X(v3(k*.019,.004*k,.006+.004*k),Vector3(0,0,-k*14)),Vector2(.046,.044),.018)
				blob("#FFFFFF",v3(k*.019-.008,.012,.018+.004*k),v3(.006,.008,.003),"Glow")
			beads(b("Pearl"),ring(r,60).slice(6,24).map(func(p):return p+v3(0,0,-r)),6,.007)
		2:
			moon(b("Pearl"),X(v3(0,0,.004)),.066)
			blob(PA,v3(.010,.0,.014),Vector3.ONE*.026,"Candy")
			for i in 3:star(e("Glow"),X(v3([.028,.034,.016][i],[.024,-.006,-.030][i],.010)),.014)
		3:
			for i in 6:leaf(e("Satin"),X(V,Vector3(0,0,i*60)),.046)
			for i in 5:blossom([a("Satin"),b("Satin")][i%2],c(GOLDEN),X(v3(sin(TAU*i/5.)*.021,cos(TAU*i/5.)*.021,.010)),.026)
			rose(a("Satin"),X(v3(0,0,.014)),.026)
		4:
			crystal(a("Candy"),X(v3(0,-.004,.004),Vector3(12,0,0)),.030,.046)
			for k in [-1.,1.]:crystal(e("Candy"),X(v3(k*.022,-.008,.002),Vector3(8,0,-k*24)),.018,.030)
			for i in 9:blob(PB,v3((i-4)*.0085,-.022,.008-.0004*(i-4)*(i-4)),Vector3.ONE*.0085,"Pearl")
	at=was
func m_ring(n:int)->void:
	# In its open box, on a cushion.
	box(PA,v3(0,.030),Vector3(.130,.056,.120),"Velvet")
	box(PB,v3(0,.058,.002),Vector3(.112,.014,.102),"Satin")
	put(X(v3(0,.060,-.060),Vector3(-18,0,0)),func():
		box(PA,v3(0,.056),Vector3(.130,.112,.022),"Velvet")
		pad(b("Satin"),"square",X(v3(0,.056,.012)),Vector2(.106,.090),.012)
		charm("heart",v3(0,.088,.026),.026,V,.4))
	for k in [-1.,1.]:blob(GOLDEN,v3(k*.052,.052,-.062),v3(.018,.012,.012),"Gold")
	put(X(v3(0,.086,.004),Vector3(-78,0,0),1.05),func():finger(n,.036))
	bow(e("Satin"),X(v3(0,.026,.062)),.050,c(GOLDEN,"Gold"))

# --- hair bows, facing you, w wide ------------------------------------------------
func knotbow(n:int,w:float)->void:
	match n:
		0:
			bow(a("Satin"),X(V),w,"",1.1);bow(b("Satin"),X(v3(0,.004,.014)),w*.72,"",0.);bow(e("Satin"),X(v3(0,.004,.028)),w*.42,c(GOLDEN,"Gold"),0.)
			for k in [-1.,1.]:for i in 4:blob(PB,v3(k*w*(.16+.075*i),.018-.004*i*i,.040-.004*i),Vector3.ONE*w*.035,"Pearl")
		1:
			for k in [-1.,1.]:
				put(X(v3(k*w*.10,w*.06),Vector3(0,0,-k*24)),func():
					pad(a("Fluff"),"drop",X(v3(0,w*.34)),Vector2(w*.42,w*.66),w*.10,40,true)
					pad(b("Satin"),"drop",X(v3(0,w*.31,w*.085)),Vector2(w*.22,w*.46),w*.03))
				put(X(v3(k*w*.10,-w*.02),Vector3(0,0,k*62)),func():pad(a("Fluff"),"drop",X(v3(0,-w*.20,0),Vector3(0,0,180)),Vector2(w*.30,w*.36),w*.07,36,true))
			blob(PC,V+v3(0,.0,w*.05),v3(w*.20,w*.17,w*.14),"Satin")
			charm("heart",v3(0,0,w*.13),w*.12,V,.5)
		2:
			for k in 3:bow([a("Satin"),b("Satin"),e("Satin")][k],X(v3(0,w*(.12-.17*k),.010*k)),w*(.94-.19*k),c(GOLDEN,"Gold") if k==2 else "",0.)
			for q in [-1.,1.]:for k in 3:ribbon([a("Satin"),b("Satin"),e("Satin")][k],smooth([v3(q*.010,-w*.20,.012),v3(q*w*(.12+.06*k),-w*.42,.018),v3(q*w*(.08+.09*k),-w*(.62+.06*k),.012)]),w*.085)
		3:
			for k in 3:for i in 14-3*k:
				var g:=TAU*i/(14.-3.*k)
				petal([a("Satin"),b("Satin"),e("Satin")][k],X(v3(sin(g),cos(g))*w*(.20-.06*k)+v3(0,0,.012*k),Vector3(18,0,-rad_to_deg(g))),w*(.145-.014*k),w*(.24-.03*k),.3)
			rose(a("Satin"),X(v3(0,0,.040)),w*.22)
			for q in [-1.,1.]:ribbon(b("Satin"),smooth([v3(q*.010,-w*.18),v3(q*w*.13,-w*.44,.010),v3(q*w*.09,-w*.66)]),w*.12)
		4:
			butterfly(a("Satin"),b("Satin"),c(GOLDEN,"Gold"),X(v3(0,0,.012)),w*.95)
			bow(e("Satin"),X(v3(0,-w*.05,.026)),w*.36,c(GOLDEN,"Gold"),1.2)
			for k in [-1.,1.]:for i in 3:blob(PC,v3(k*w*(.20+.09*i),w*(.12+.05*i),.022),Vector3.ONE*w*.045,"Pearl")
func m_bow(n:int)->void:
	# Pinned to a card with a scalloped edge.
	put(X(v3(0,.098,-.012),Vector3(-10,0,0)),func():
		pad(c("#FFFDF8","Satin"),"scallop",X(V),Vector2(.196,.196),.010,60)
		stitches(e(),outline("circle",60).map(func(p):return v3(p.x*.160,p.y*.160,.008)),28,.0018)
		put(X(v3(0,.006,.034)),func():knotbow(n,.150)))
	put(X(v3(0,0,-.05)),func():box(WOOD,v3(0,.008,.02),Vector3(.100,.016,.070),"Satin"))

# --- flower crowns, lying flat ------------------------------------------------------
func wreath(n:int,r:float)->void:
	var s:=r/.13
	for q in 2:cord(c("#8A6A4C" if n!=4 else "#FFFDF8","Fluff"),range(90).map(func(i):
		var g=TAU*i/90.
		return v3(sin(g)*r,.006*sin(g*14.+q*PI),cos(g)*(r+.005*cos(g*14.+q*PI)))),.0055*s,true,6)
	var each:=func(m:int,go:Callable)->void:
		for i in m:
			var g:=TAU*i/m
			go.call(i,lie(v3(sin(g)*(r+.006),.012*s,cos(g)*(r+.006)),v3(sin(g),.65,cos(g))),absf(wrapf(g,-PI,PI)))
	each.call(26,func(i,x,_g):leaf(c("#7DB874","Satin") if n!=4 else e("Satin"),x*X(v3(.006*(-1. if i%2 else 1.),0,-.008),Vector3(0,0,70*(-1. if i%2 else 1.))),.050*s))
	match n:
		0:each.call(13,func(i,x,g):daisy([b("Satin"),a("Satin")][i%2],c(GOLDEN),x,(.062-.007*g)*s,10))
		1:
			each.call(11,func(i,x,g):rose([a("Satin"),b("Satin"),e("Satin")][i%3],x,(.066-.011*g)*s))
			for i in 7:
				var g:=(i-3)*.30
				put(X(v3(sin(g)*r,.010,cos(g)*r)),func():rose(a("Satin"),X(v3(0,.050*s*cos(g*1.2)),Vector3(-20,rad_to_deg(g),0)),.036*s))
		2:
			each.call(17,func(i,x,_g):
				for j in 6:blob([PA,PC][int(j>3)] if i%2 else PB,x*v3(.004*(-1. if j%2 else 1.),.006*j,.006+.004*j),v3(.011,.013,.011)*s,"Fluff"))
			bow(b("Satin"),X(v3(0,.0,-r-.012),Vector3(10,180,0)),.110*s,"",1.5)
		3:
			each.call(9,func(i,x,g):
				if i%3==0:straw_berry(x*v3(0,.004,.008),(.046-.004*g)*s)
				elif i%3==1:blossom(b("Satin"),c(GOLDEN),x,.052*s)
				else:for j in 3:blob([PA,PC,PA][j],x*v3([-.012,.012,0][j],[0,0,.016][j],.010),Vector3.ONE*.022*s,"Shiny"))
			for i in 5:cord(e("Satin"),smooth(range(12).map(func(k):return v3(sin(i*1.25)*r+.006*cos(k*1.1),.012+.004*k,cos(i*1.25)*r+.006*sin(k*1.1)))),.0016)
		4:
			each.call(20,func(i,x,_g):blob("#FFFFFF",x*v3(0,-.004,-.004),v3(.040,.032,.040)*s*(1.+.15*sin(i*2.)),"Fluff"))
			each.call(10,func(i,x,g):blossom([a("Satin"),b("Satin")][i%2],c(GOLDEN),x*X(v3(0,0,.004)),(.050-.004*g)*s))
			for k in [-1.,1.]:star(e("Glow"),X(v3(k*.050,.050,r),Vector3(-20,0,0)),.028*s)
func m_crown(n:int)->void:
	lathe("#FFF6EA",[0,0,.060,0,.062,.008,.030,.018,.024,.060,.052,.082,.056,.090,0,.096],"Porcelain",12,.03)
	put(X(v3(0,.100),Vector3(8,0,0)),func():wreath(n,.098))

# --- fabric prints ----------------------------------------------------------------
func m_print(n:int)->void:
	match n:
		0:
			for i in 7:for j in 7:box([PA,PB][(i+j)%2],v3((i-3)*.030,.008,(j-3)*.030),Vector3(.030,.010,.030),"Soft")
			for i in 28:pad(e("Satin"),"drop",up(v3([-.112,.112,(i/4-3)*.032,(i/4-3)*.032][i%4],.006,[(i/4-3)*.032,(i/4-3)*.032,-.112,.112][i%4]),[90,-90,0,180][i%4]),Vector2(.030,.024),.004)
			for k in 3:put(X(v3([.05,-.045,.0][k],.016,[.04,-.02,.0][k])),func():
				if k==0:lathe(PC,[0,.004,.030,.004,.040,.016,.038,.017,.028,.008,0,.008],"Shiny")
				elif k==1:straw_berry(v3(0,.024),.036)
				else:charm("daisy",v3(0,.010),.034,Vector3(-90,0,0)))
		1:
			box(PB,v3(0,.075),Vector3(.140,.140,.040),"Soft")
			for k in [-1.,1.]:cord(a("Satin"),smooth([v3(-.038,.130,k*.022),v3(-.034,.200,k*.018),v3(.034,.200,k*.018),v3(.038,.130,k*.022)]),.006)
			for i in 9:pad([a("Satin"),e("Satin")][i%2],["heart","star","flower"][i%3],X(v3((i%3-1)*.042,.036+.038*(i/3),.022),Vector3(0,0,i*17)),Vector2(.028,.028),.005)
			stitches(a(),[v3(-.066,.010,.022),v3(.066,.010,.022)],18,.0018)
			straw_berry(v3(.032,.156,0),.038);leaf(e("Satin"),X(v3(-.030,.150),Vector3(0,0,14)),.060)
		2:
			pad(a("Velvet"),"square",X(v3(0,.086),Vector3(-10,0,0)),Vector2(.180,.170),.046,44,true)
			for i in 4:
				var p:=v3([-.088,.088,-.088,.088][i],[.006,.006,.166,.166][i])
				blob(GOLDEN,p,Vector3.ONE*.013,"Gold")
				for j in 4:cord(e("Fluff"),[p,p+v3(signf(p.x)*(.010+.004*j),-.030+.003*j,.004*j)],.0030,false,5)
			for i in 12:
				var g:=TAU*i/12.
				petal([b("Satin"),e("Satin")][i%2],X(v3(sin(g)*.018,.088+cos(g)*.018,.060),Vector3(-6,0,-rad_to_deg(g))),.020,.050,.1)
			blob(GOLDEN,v3(0,.088,.066),v3(.030,.030,.016),"Satin")
		3:
			for k in [-1.,1.]:
				rod(WOOD,v3(k*.120,0),v3(k*.120,.190),.005,"Satin")
				lathe_at(v3(k*.120,.0),"#FFF6EA",.030)
				blob(GOLDEN,v3(k*.120,.194),Vector3.ONE*.014,"Gold")
			var l:=smooth([v3(-.120,.180),v3(0,.140),v3(.120,.180)],10)
			cord(b(),l,.0028)
			for i in 7:
				var p:Vector3=l[1+i*3]
				put(X(p,Vector3(0,0,(i-3)*-5.)),func():
					pad([a("Satin"),b("Satin"),e("Satin")][i%3],"drop",X(v3(0,-.030),Vector3(0,0,180)),Vector2(.034,.062),.005,30,true)
					charm(["heart","star","daisy","strawberry"][i%4],v3(0,-.026,.004),.018,V,.4))
		4:
			box(PA,v3(0,.050),Vector3(.140,.092,.110),"Satin")
			for i in 14:pad([b("Satin"),e("Satin")][i%2],["flower","circle"][i%2],X(v3(-.055+.018*(i%7),.028+.040*(i/7),.056)),Vector2(.018,.018),.003)
			for i in 4:
				var g:=TAU*(i+.5)/4.
				pad(a("Satin"),"drop",X(v3(sin(g)*.034,.118,cos(g)*.030),Vector3(-22,rad_to_deg(g),0)),Vector2(.052,.064),.014,30,true)
			blob(PC,v3(0,.100),v3(.040,.026,.040),"Satin")
			charm("blossom",v3(.040,.100,.050),.034,Vector3(-30,14,0))
			for k in [-1.,1.]:leaf(e("Satin"),X(v3(k*.022,.100,.052),Vector3(-20,0,-k*70)),.040)

# --- pottery -----------------------------------------------------------------------
func m_pottery(n:int)->void:
	match n:
		0:
			lathe(PA,[0,0,.044,0,.048,.006,.074,.050,.078,.076,.060,.108,.030,.128,.030,.146,.042,.160,.037,.160,.025,.146,0,.140],"Porcelain")
			for k in 2:cord(b("Porcelain"),circ(48,.0745-.012*k,.058+.046*k),.0035,true)
			circle(9,.0785,.080,func(i,p,g):pad([b("Porcelain"),e("Porcelain")][i%2],"flower",X(p,Vector3(0,g,0)),Vector2(.034,.034),.005))
			for i in 3:put(X(v3(0,.150),Vector3([-10,8,2][i],0,[14,-16,0][i])),func():
				stem(V,v3(0,.066+.012*i));charm(["tulip" if false else "daisy","rose","blossom"][i],v3(0,.072+.012*i,.004),.040))
		1:
			lathe(PA,[0,0,.050,0,.056,.008,.060,.050,.058,.092,.053,.094,.050,.080,0,.078],"Porcelain")
			lathe("#7B4F36",[0,.080,.050,.081],"Shiny")
			for k in [-1.,1.]:
				put(X(v3(k*.034,.090,.030),Vector3(0,0,-k*16)),func():lathe(PA,[0,0,.018,0,.012,.018,.003,.032,0,.033],"Porcelain"))
				for j in 2:rod(PB,v3(k*.026,.046-.010*j,.056),v3(k*.050,.050-.016*j,.036),.0014,"Satin")
			face3(v3(0,.050,.059),.066)
			cord(b("Porcelain"),smooth([v3(.056,.074),v3(.096,.080),v3(.100,.036),v3(.056,.024)]),.0070)
			cream(v3(0,.082),.052);pad(e("Porcelain"),"heart",X(v3(0,.018,.057)),Vector2(.020,.018),.004)
		2:
			lathe(PB,[0,0,.034,0,.036,.006,.070,.034,.090,.064,.084,.065,.062,.036,0,.026],"Porcelain")
			circle(12,.088,.062,func(i,p,_g):blob(PB,p,Vector3.ONE*(.024+.005*(i%2)),"Porcelain"))
			circle(8,.070,.032,func(i,p,g):pad([a("Porcelain"),e("Porcelain")][i%2],"drop",X(p,Vector3(24,g,180)),Vector2(.016,.024),.004))
			face3(v3(0,.040,.077),.050)
			for i in 6:blob([PA,PC,"#FFD98A"][i%3],v3(sin(i*2.4)*.034,.060+.010*(i%2),cos(i*2.4)*.030),Vector3.ONE*.030,"Candy")
		3:
			lathe(PC,[0,0,.040,0,.044,.006,.066,.044,.066,.072,.040,.106,.034,.126,.050,.150,.045,.151,.029,.128,0,.12],"Porcelain")
			for k in [-1.,1.]:cord(a("Porcelain"),smooth([v3(k*.038,.128),v3(k*.082,.138),v3(k*.094,.096),v3(k*.064,.066)]),.0072)
			for q in 3:cord([b("Porcelain"),a("Porcelain"),b("Porcelain")][q],range(60).map(func(i):
				var g=TAU*i/60.
				return v3(sin(g)*.068,.046+.012*q+.005*sin(g*8.),cos(g)*.068)),.0028,true,6)
			charm("goldfish",v3(0,.090,.056),.044,Vector3(-28,0,0),.5)
		4:
			lathe(PA,[0,0,.050,0,.058,.010,.070,.050,.066,.086,.058,.088,.056,.076,0,.076],"Porcelain")
			lathe("#7A5140",[0,.078,.056,.079],"Fluff")
			for k in [-1.,1.]:
				blob(PA,v3(k*.030,.120,-.020),v3(.030,.092,.018),"Porcelain",Vector3(8,0,-k*10))
				blob(PB,v3(k*.030,.120,-.010),v3(.016,.066,.008),"Porcelain",Vector3(8,0,-k*10))
				blob(PB,v3(k*.034,.012,.062),v3(.036,.022,.034),"Porcelain")
			face3(v3(0,.048,.068),.072)
			for i in 9:petal(e("Satin"),X(v3(sin(i*2.4)*.018,.078,cos(i*2.4)*.018+.010),Vector3(-18+4*(i%3),i*137.,0)),.012,.052,.4)
			charm("blossom",v3(.010,.128,.020),.030)

# --- candles ------------------------------------------------------------------------
func flame(p:Vector3,s:=1.)->void:
	cord(c("#5B4450"),[p,p+v3(.001,.012)*s],.0016*s,false,5)
	blob("#FFB347",p+v3(0,.024)*s,v3(.015,.028,.015)*s,"Glow")
	blob("#FFF3B8",p+v3(0,.020,.003)*s,v3(.008,.015,.010)*s,"Glow")
func m_candle(n:int)->void:
	lathe("#FFF9F2",[0,0,.060,0,.076,.010,.078,.014,.058,.008,0,.008],"Porcelain",12,.03)
	cord(c(GOLDEN,"Gold"),circ(60,.076,.013),.0016,true)
	match n:
		0:
			for q in 3:cord([a("Candy"),b("Candy"),e("Candy")][q],range(50).map(func(i):
				var g=i*.22+q*TAU/3.
				return v3(sin(g)*.020,.014+.0026*i,cos(g)*.020)),.020)
			dome(PB,v3(0,.140),.026,.012,"Candy");flame(v3(0,.150))
		1:
			for k in 3:
				var h:String=[PA,PC,PA][k]
				var y:=.012+.038*k
				for q in 2:lathe(h,[0,y+.022*q,.040-.004*k,y+.022*q,.044-.004*k,y+.006+.022*q,.040-.004*k,y+.013+.022*q,0,y+.014+.022*q],"Candy")
				lathe(PB,[0,y+.012,.041-.004*k,y+.012,.041-.004*k,y+.024,0,y+.024],"Satin",16,.04)
			charm("strawberry",v3(.016,.134),.026);flame(v3(-.006,.126))
		2:
			put(X(v3(0,.010,-.030)),func():
				wedge(PB,.110,0.,.030,"Satin");wedge(PA,.112,.030,.040,"Candy");wedge(PB,.110,.040,.070,"Satin");wedge(PA,.114,.070,.082,"Candy",.002))
			for i in 4:blob(PA,v3(-.030+.020*i,.074-.006*(i%2),.062),v3(.016,.030,.012),"Candy")
			cream(v3(0,.092,.020),.034);straw_berry(v3(.0,.118,.036),.030);flame(v3(0,.120,-.006))
			blob(PC,v3(.026,.096,-.012),Vector3.ONE*.014,"Shiny")
		3:
			for j in 5:for i in 11:
				var g:=TAU*(i+.5*(j%2))/11.
				put(lie(v3(sin(g)*.040,.022+.021*j,cos(g)*.040),v3(sin(g),0,cos(g))),func():
					cord(a("Satin"),range(6).map(func(k):return v3(sin(TAU*k/6.),cos(TAU*k/6.))*.0118),.0032,true,5);blob(PB,V,v3(.017,.017,.006),"Shiny"))
			tube(PA,v3(0,.008),.037,.112,"Satin")
			charm("bee",v3(.030,.084,.044),.036,Vector3(0,30,10));charm("bee",v3(-.040,.040,.032),.028,Vector3(0,-40,-10))
			cord(e("Satin"),circ(40,.043,.060),.005,true);bow(e("Satin"),X(v3(0,.060,.048)),.050,c(GOLDEN,"Gold"));flame(v3(0,.120))
		4:
			for i in 9:blob([PB,"#FFFFFF"][i%2],v3((i-4)*.015,.018+.006*(i%3),.012*sin(i*2.)),Vector3.ONE*.036,"Fluff")
			moon(a("Candy"),X(v3(0,.088)),.124)
			for i in 3:star(e("Candy"),X(v3([.030,.044,.022][i],[.110,.076,.056][i],.006)),[.026,.018,.014][i])
			face3(v3(-.030,.078,.018),.030);flame(v3(.004,.146))

# --- soap ---------------------------------------------------------------------------
func suds(n:int,r:float)->void:
	for i in n:blob("#F2FAFF",v3(sin(i*2.4)*r,.010+.004*(i%3),cos(i*2.4)*r*.8),Vector3.ONE*(.012+.006*(i%3)),"Glass")
func m_soap(n:int)->void:
	lathe("#FFFDF8",[0,.004,.074,.004,.100,.018,.104,.026,.094,.026,.076,.014,0,.012],"Porcelain",10,.03)
	for k in 3:rod(PC,v3(-.060,.018,(k-1)*.034),v3(.060,.018,(k-1)*.034),.004,"Porcelain")
	var y:=.042
	at=at*X(v3(0,-.004),V,1.28)
	match n:
		0:
			blob(PA,v3(0,y),v3(.120,.046,.100),"Candy");blob(PB,v3(0,y+.012,.018),v3(.056,.034,.044),"Candy")
			for i in 4:blob(PB,v3((i-1.5)*.026,y+.014,-.012-.012*sin(i*1.05)),v3(.022,.026,.026),"Candy")
			cord(e("Candy"),smooth(range(16).map(func(i):return v3(-.056+.0075*i,y+.004,.047*sqrt(maxf(0.,1.-pow((-.056+.0075*i)/.062,2.)))))),.005)
		1:
			for i in 9:blob([PB,PA][int(i%4==3)],v3((i-4)*.013,y+.010*sin(i*.78),.020*sin(i*2.)),v3(.050,.046,.056),"Candy")
			face3(v3(0,y+.006,.042),.046)
			for i in 3:blob(PC,v3((i-1)*.030,y+.036,0),v3(.012,.016,.012),"Candy")
		2:
			for k in 3:for i in 7-k:petal([a("Candy"),b("Candy"),a("Candy")][k],X(v3(0,.022+.004*k),Vector3(-62+18*k,i*360./(7-k)+20*k,0)),.036-.005*k,.066-.012*k,.4)
			put(X(v3(0,.050),Vector3(-90,0,0)),func():rose(a("Candy"),X(V),.046))
			for k in [-1.,1.]:leaf(e("Candy"),up(v3(k*.060,.026,.020),-k*70),.056)
		3:
			for i in 11:
				var g:=(i-5)*.27
				cord([a("Candy"),b("Candy")][i%2],smooth([v3(0,.026,.040),v3(sin(g)*.034,.058,.030-cos(g)*.040),v3(sin(g)*.066,.034,.038-cos(g)*.086)]),.0095)
			blob(PB,v3(0,.030,.044),v3(.044,.022,.020),"Candy");blob("#FFFFFF",v3(.0,.052,.030),Vector3.ONE*.022,"Pearl")
			charm("starfish",v3(.062,.030,.034),.030,Vector3(-60,20,0),.6);blob(PC,v3(-.062,.028,.040),Vector3.ONE*.016,"Pearl")
		4:
			put(up(v3(0,.040)),func():
				pad(c(PA,"Glass"),"star",X(V),Vector2(.150,.150),.050,50,true);pad(b("Candy"),"star",X(v3(0,0,.004)),Vector2(.080,.080),.026,40,true))
			for i in 9:blob([PC,PB][i%2],v3(sin(i*2.4)*.034,.044,cos(i*2.4)*.034),Vector3.ONE*.008,"Glow")
			face3(v3(0,.058,.030),.034)
	suds(13,.070)

# --- perfume --------------------------------------------------------------------------
func m_perfume(n:int)->void:
	var neck_:=func(y:float)->void:
		tube(GOLDEN,v3(0,y),.013,.014,"Gold");cord(c(GOLDEN,"Gold"),circ(24,.015,y+.003),.0024,true)
	match n:
		0:
			put(X(v3(0,.056)),func():
				pad(c(PA,"Glass"),"heart",X(V),Vector2(.128,.118),.056,56,true);pad(a("Candy"),"heart",X(v3(0,-.012)),Vector2(.088,.070),.034,44,true))
			neck_.call(.098);pad(b("Candy"),"heart",X(v3(0,.134)),Vector2(.044,.042),.024,36,true)
			bow(e("Satin"),X(v3(0,.102,.018)),.060,c(GOLDEN,"Gold"))
		1:
			moon(c(PC,"Glass"),X(v3(0,.068)),.136);moon(e("Candy"),X(v3(.002,.062)),.100)
			lathe(GOLDEN,[0,0,.036,0,.038,.006,.020,.010,0,.010],"Gold")
			neck_.call(.126);star(b("Candy"),X(v3(0,.160)),.046)
			for i in 3:star(a("Glow"),X(v3([.026,.040,.028][i],[.092,.066,.040][i],.008)),.014)
		2:
			blob(PB,v3(0,.040),v3(.120,.076,.090),"Glass");blob(PA,v3(0,.032),v3(.092,.044,.066),"Candy")
			cord(b("Candy"),smooth([v3(.044,.050),v3(.076,.090),v3(.050,.128),v3(.040,.146),v3(.060,.148)]),.010)
			blob(PC,v3(.070,.145),v3(.018,.010,.010),"Candy")
			for k in [-1.,1.]:
				blob("#4A3440",v3(.054,.152,k*.009),Vector3.ONE*.006,"Shiny")
				for i in 4:petal(b("Satin"),X(v3(.010-.012*i,.046,k*(.038+.002*i)),Vector3(-30*k,0,60+10*i)),.016,.056,.3)
			neck_.call(.074);blob(PA,v3(0,.100),Vector3.ONE*.026,"Candy")
		3:
			lathe(PC,[0,0,.040,0,.044,.006,.034,.060,.028,.080,.014,.090,0,.090],"Glass",8,.05);lathe(PA,[0,.006,.036,.006,.029,.054,0,.054],"Candy")
			neck_.call(.088)
			for i in 6:petal([a("Satin"),b("Satin")][i%2],X(v3(0,.102),Vector3(-8,i*60,0)),.024,.056,.55)
			for k in [-1.,1.]:leaf(e("Satin"),X(v3(k*.034,.030,.026),Vector3(0,k*20,-k*20)),.066)
		4:
			put(X(v3(0,.066)),func():
				pad(c(PB,"Glass"),"star",X(V),Vector2(.142,.142),.052,56,true);pad(a("Candy"),"star",X(V),Vector2(.098,.098),.030,44,true))
			neck_.call(.122)
			cord(e("Fluff"),smooth([v3(.012,.130),v3(.050,.140),v3(.078,.110),v3(.080,.084)]),.0045);blob(PC,v3(.080,.066),v3(.036,.040,.036),"Fluff");pad(e("Candy"),"heart",X(v3(0,.152)),Vector2(.036,.034),.018,30,true)
			for i in 5:cord(e("Fluff"),[v3(.080,.050),v3(.072+.004*i,.026)],.0022,false,5)

# --- bouquets ---------------------------------------------------------------------------
func m_bouquet(n:int)->void:
	# A paper cone, two layers, tied at the waist.
	lathe([PB,PC,PB,PA,PC][n],[0,.004,.018,.0,.024,.030,.060,.092,.078,.106,.072,.104,.052,.086,0,.05],"Satin",9,.10)
	lathe([PA,PB,PA,PB,PA][n],[.026,.028,.056,.080,.070,.092],"Satin",11,.12)
	bow([PC,PA,PC,PC,PB].map(func(h):return c(h,"Satin"))[n],X(v3(0,.034,.034),Vector3(-10,0,0)),.084,c(GOLDEN,"Gold"),1.4)
	var spots:=func(m:int,go:Callable)->void:
		for i in m:
			var r:=.052*sqrt((i+.4)/m)
			var g:=i*2.4
			go.call(i,X(v3(sin(g)*r,.116+.030*(1.-r/.052),cos(g)*r),Vector3(-90+58*r/.052*cos(g)+16,0,-58*r/.052*sin(g))))
	for i in 9:leaf(c("#7DB874","Satin"),X(v3(sin(i*.7)*.054,.098,cos(i*.7)*.054),Vector3(-30,rad_to_deg(i*.7),0)),.062)
	match n:
		0:spots.call(9,func(i,x):rose([a("Satin"),b("Satin"),a("Satin")][i%3],x,.050))
		1:spots.call(13,func(i,x):
			if i%4==0:daisy(b("Satin"),c(GOLDEN),x,.046)
			elif i%4==1:blossom(a("Satin"),c(GOLDEN),x,.040)
			elif i%4==2:for j in 5:blob(PC,x*v3(.008*sin(j*2.4),.008*cos(j*2.4),.010+.003*j),Vector3.ONE*.013,"Fluff")
			else:blob(PA,x*v3(0,0,.012),Vector3.ONE*.026,"Fluff"))
		2:spots.call(15,func(i,x):
			for j in 8:blob([PA,PC][i%2] if j<6 else PB,x*v3(.005*sin(j*2.4),.005*cos(j*2.4),.007*j),Vector3.ONE*(.014-.0008*j),"Fluff"))
		3:spots.call(8,func(i,x):
			for j in 5:petal([a("Satin"),b("Satin"),e("Satin")][i%3],x*X(V,Vector3(0,0,j*72))*X(v3(0,.004),Vector3(68,0,0)),.018,.050,.5))
		4:
			spots.call(7,func(i,x):
				for j in 8:petal([b("Pearl"),e("Pearl")][i%2],x*X(V,Vector3(0,0,j*45))*X(v3(0,.004),Vector3(34,0,0)),.012,.034,.35)
				blob(PA,x*v3(0,0,.010),Vector3.ONE*.014,"Glow"))
			moon(c("#FFE9A8","Glow"),X(v3(.044,.166,.010),Vector3(0,0,-14)),.036)

# --- lanterns -----------------------------------------------------------------------------
func m_lantern(n:int)->void:
	var cap_:=func(y0:float,y1:float,r:float)->void:
		lathe(GOLDEN,[0,y0-.010,r,y0-.010,r*1.1,y0-.004,r,y0,0,y0],"Gold");lathe(GOLDEN,[0,y1,r,y1,r*1.1,y1+.004,r*.8,y1+.010,0,y1+.012],"Gold")
		cord(c(GOLDEN,"Gold"),smooth([v3(-r*.7,y1+.008),v3(0,y1+.050),v3(r*.7,y1+.008)]),.0024)
	match n:
		0:
			for k in 9:
				var t:=PI*(k+.5)/9.
				lathe(PA,[sin(t-.17)*.066,.088-cos(t-.17)*.064,sin(t)*.071,.088-cos(t)*.066,sin(t+.17)*.066,.088-cos(t+.17)*.064],"Glow")
			cap_.call(.024,.152,.026);charm("bunny",v3(0,.088,.068),.060,V,.4)
			for i in 6:star(b("Glow"),X(v3(sin(1.+i*.8)*.068,.088+.030*sin(i*2.),cos(1.+i*.8)*.068),Vector3(0,rad_to_deg(1.+i*.8),0)),.020)
			for i in 5:cord(e("Fluff"),[v3(0,.014),v3((i-2)*.004,-.0+.001)],.0026,false,5)
		1:
			blob(PA,v3(0,.080),v3(.140,.100,.090),"Glow")
			for q in 4:cord(b("Glow"),ring(.045-.004*absf(q-1.5),30).map(func(p):return v3(-.036+.024*q,.080+p.x*1.05,p.z*.98)),.0028,true,5)
			for k in [-1.,1.]:
				petal(e("Satin"),X(v3(-.060,.084),Vector3(0,k*24,90+k*28)),.040,.080,.2);petal(e("Satin"),X(v3(.010,.076,k*.042),Vector3(k*50,0,120)),.022,.050,.2)
				blob("#4A3440",v3(.052,.092,k*.028),Vector3.ONE*.013,"Shiny");blob("#F7A3B0",v3(.056,.074,k*.028),v3(.012,.008,.008),"Satin")
			petal(e("Satin"),X(v3(.0,.126),Vector3(0,90,0)),.040,.036,.1)
			rod(WOOD,v3(0,.0),v3(0,.036),.005,"Satin");lathe_at(V,WOOD,.036)
		2:
			put(X(v3(0,.092)),func():
				pad(a("Glow"),"star",X(V),Vector2(.180,.180),.070,60,true)
				for k in [-1.,1.]:pad(b("Glow"),"star",X(v3(0,0,k*.030),Vector3(0,90-90*k,0)),Vector2(.090,.090),.020,50)
				face3(v3(0,-.006,.082),.052))
			for i in 5:blob(PC,v3(sin(TAU*i/5.)*.086,.092+cos(TAU*i/5.)*.086),Vector3.ONE*.018,"Pearl")
			for i in 7:cord([e("Fluff"),b("Fluff")][i%2],[v3((i-3)*.003,.030),v3((i-3)*.006,.002)],.0026,false,5)
			cord(c(GOLDEN,"Gold"),ring(.012,20).map(func(p):return v3(p.x,.190+p.z)),.0022,true)
		3:
			for k in 3:for i in 8:petal([a("Glow"),b("Glow"),a("Glow")][k],X(v3(0,.012),Vector3(-66+20*k,i*45+22*k,0)),.030-.003*k,.092-.010*k,.45)
			blob("#FFE9A8",v3(0,.044),v3(.034,.046,.034),"Glow")
			for i in 6:flat("circle",PC,up(v3(sin(i*1.05)*.074,.006,cos(i*1.05)*.074)),Vector2(.058,.058),.006,"Satin")
			charm("frog",v3(.074,.022,.044),.032,Vector3(-10,30,0))
		4:
			box(PB,v3(0,.052),Vector3(.092,.090,.084),"Satin")
			for k in 5:for i in 6-k%2:for q in [-1.,1.]:put(X(v3((i-2.5+.5*(k%2))*.020,.100+.012*k,q*(.052-.011*k)),Vector3(-q*46,0,0)),func():box([PA,PC][int((i+k)%4==0)],V,Vector3(.019,.022,.004),"Satin"))
			for k in [-1.,1.]:
				box("#FFE39A",v3(k*.024,.060,.043),Vector3(.022,.026,.004),"Glow");cord(a("Satin"),range(4).map(func(i):return v3(k*.024+[-.012,.012,.012,-.012][i],.060+[-.014,-.014,.014,.014][i],.045)),.0022,true,5)
				box("#FFE39A",v3(k*.047,.056),Vector3(.003,.034,.034),"Glow")
			pad(e("Satin"),"scallop",X(v3(0,.024,.043)),Vector2(.024,.040),.005);box("#C98F7C",v3(.028,.150,-.010),Vector3(.016,.034,.016),"Satin")
			for i in 3:blob("#FFFFFF",v3(.030+.008*i,.176+.014*i,-.010),Vector3.ONE*(.012+.005*i),"Fluff")

# --- snow globes, terrariums ----------------------------------------------------------------
func glassball(y:float,r:float)->void:
	ball(c("#E6F4FF","Glass"),v3(0,y),Vector3.ONE*r*2.,20)
	for part in cloth:if part.ends_with("#E6F4FF"):cloth[part].albedo_color.a=.20
	blob("#FFFFFF",v3(-r*.52,y+r*.52,r*.62),v3(.022,.034,.006),"Glow",Vector3(-32,-38,28))
func m_globe(n:int)->void:
	pedestal(PA,.080,.046,["star","flower","heart","heart","star"][n])
	lathe([PB,PC,PB,PA,"#F3DDB3"][n],[0,.066,.036,.066,.056,.058,.066,.050,.064,.046,0,.046],"Fluff")
	var g0:=.066
	match n:
		0:
			box(PC,v3(0,g0+.018),Vector3(.050,.036,.040),"Satin")
			for k in [-1.,1.]:put(X(v3(k*.015,g0+.046),Vector3(0,0,-k*42)),func():box("#FFFFFF",V,Vector3(.044,.009,.052),"Fluff"))
			box("#FFE39A",v3(-.010,g0+.020,.021),Vector3(.012,.014,.002),"Glow");box(PA,v3(.012,g0+.012,.021),Vector3(.012,.024,.002),"Satin")
			for k in [-1.,1.]:for i in 3:lathe_cone(v3(k*.042,g0-.004+.014*i,-.006),"#7DB874",.018-.004*i,.022)
		1:
			charm("bunny",v3(-.014,g0+.032,.006),.066);charm("toadstool",v3(.036,g0+.012,.016),.036)
			for i in 5:charm("daisy",v3(sin(i*1.3)*.046,g0-.002,cos(i*1.3)*.036),.018,Vector3(-60,0,0))
			for i in 7:blob(PC,v3(-.044+.004*sin(i*2.),g0+.036+.006*sin(i*1.7),-.018+.012*cos(i*2.)),Vector3.ONE*.026,"Fluff")
			rod(WOOD,v3(-.044,g0-.004,-.018),v3(-.044,g0+.030,-.018),.005)
		2:
			for e_ in [[0.,.052,.015],[-.030,.034,.011],[.030,.034,.011]]:
				tube(PB,v3(e_[0],g0-.004,-.004),e_[2],e_[1],"Satin");lathe_cone(v3(e_[0],g0+e_[1]-.004,-.004),PC,e_[2]*1.3,.028)
				blob(GOLDEN,v3(e_[0],g0+e_[1]+.026,-.004),Vector3.ONE*.007,"Gold")
			pad(a("Satin"),"scallop",X(v3(0,g0+.010,.012)),Vector2(.016,.026),.004)
			for k in [-1.,1.]:charm("rose",v3(k*.044,g0+.004,.018),.022)
			charm("star",v3(0,g0+.030,.016),.014)
		3:
			for k in 3:lathe([PB,PA,PB][k],[0,g0-.004+.016*k,.036-.009*k,g0-.004+.016*k,.036-.009*k,g0+.011+.016*k,0,g0+.012+.016*k],"Candy")
			circle(9,.034,g0+.012,func(_i,p,_a):blob(PC,p,Vector3.ONE*.008,"Pearl"))
			straw_berry(v3(0,g0+.052),.022)
			for k in [-1.,1.]:charm("lollipop",v3(k*.046,g0+.016,.004),.044)
		4:
			charm("whale",v3(.004,g0+.044,-.004),.060);charm("starfish",v3(.040,g0,.024),.026,Vector3(-50,0,0));charm("shell",v3(-.036,g0+.002,.030),.026)
			for k in [-1.,1.]:for i in 4:cord([a("Satin"),e("Satin")][i%2],smooth([v3(k*.044,g0-.006,-.010),v3(k*(.044+.004*i),g0+.014,-.012),v3(k*(.036+.008*i),g0+.034+.004*i,-.010)]),.0042)
	for i in 14:
		var y:=-.5+1.35*fmod(i*.618,1.)
		var r:=sqrt(maxf(.05,.72-y*y))*.066
		blob("#FFFFFF",v3(sin(i*2.4)*r,.112+y*.058,cos(i*2.4)*r),Vector3.ONE*(.0042+.002*(i%3)),"Glow")
	glassball(.114,.078)
func lathe_cone(p:Vector3,hex:String,r:float,h:float)->void:put(X(p),func():lathe(hex,[0,0,r,0,r*.55,h*.5,0,h],"Satin",9,.06))

func m_terrarium(n:int)->void:
	lathe("#D8B894",[0,.004,.064,.004,.070,.016,.071,.022,0,.022],"Soft");lathe(PA,[.071,.022,.0725,.032,0,.032],"Soft");lathe("#7A5140",[.0725,.032,.072,.044,0,.046],"Fluff")
	for i in 9:blob(["#C9C2BA","#E6DED4"][i%2],v3(sin(i*.7)*.068,.012,cos(i*.7)*.068),v3(.018,.012,.014),"Shiny")
	var y:=.046
	match n:
		0:
			for i in 9:blob(["#8FC46F","#7DB45F"][i%2],v3(sin(i*2.4)*.034,y+.006,cos(i*2.4)*.034),v3(.050,.026+.012*(i%3),.046),"Fluff")
			charm("snail",v3(.020,y+.030,.030),.034);for i in 4:petal(e("Satin"),X(v3(-.024,y+.014,-.008),Vector3(-14,i*90,0)),.012,.060,.4)
			for i in 3:blob(PA,v3(-.024+.014*i,y+.062-.010*i,-.004),Vector3.ONE*.013,"Shiny")
		1:
			for q in [[-.020,.052,.026],[.026,.036,.020]]:
				put(X(v3(q[0],y)),func():lathe(PC,[0,0,q[2]*.6,.002,q[2],q[1]*.4,q[2]*.8,q[1]*.85,0,q[1]],"Satin",9,.12)
				);blossom(a("Satin"),c(GOLDEN),up(v3(q[0],y+q[1])),.030)
				for i in 10:blob("#FFFDF8",v3(q[0]+sin(i*2.4)*q[2]*.95,y+q[1]*(.2+.06*i),cos(i*2.4)*q[2]*.95),Vector3.ONE*.0035)
			face3(v3(-.020,y+.026,.027),.026);charm("crystal",v3(.006,y+.010,.040),.026)
		2:
			for i in 6:blob("#8FC46F",v3((i-2.5)*.022,y+.004,-.020+.010*sin(i*2.)),v3(.044,.034+.012*(i%2),.040),"Fluff")
			pad(a("Satin"),"scallop",X(v3(0,y+.032,.012)),Vector2(.044,.068),.010);cord(c(WOOD),[v3(-.024,y,.014),v3(-.024,y+.050,.014),v3(0,y+.070,.014),v3(.024,y+.050,.014),v3(.024,y,.014)],.004)
			blob(GOLDEN,v3(.012,y+.026,.020),Vector3.ONE*.006,"Gold");pad(c("#FFE39A","Glow"),"heart",X(v3(0,y+.044,.018)),Vector2(.014,.013),.003)
			for i in 5:flat("circle","#D9CFC4",up(v3(.006*sin(i*2.),y+.003,.022+.010*i)),Vector2(.016,.011),.004)
			for k in [-1.,1.]:charm("toadstool",v3(k*.036,y+.014,.018),.030);charm("butterfly",v3(.026,y+.078,.010),.026)
		3:
			for q in [[0.,.056,.034],[-.034,.034,.022],[.034,.028,.019]]:
				tube("#FFF6E8",v3(q[0],y),q[2]*.28,q[1],"Soft");put(X(v3(q[0],y+q[1]*.8)),func():
					lathe(PA,[0,-.002,q[2],0,q[2]*.94,q[2]*.35,q[2]*.55,q[2]*.72,0,q[2]*.82],"Candy")
					for i in 6:blob(PB,v3(sin(i*1.05)*q[2]*.74,q[2]*.52,cos(i*1.05)*q[2]*.74),v3(.24,.10,.24)*q[2],"Satin"))
			for i in 8:blob(PC,v3(sin(i*.8)*.050,y+.004,cos(i*.8)*.050),Vector3.ONE*.022,"Fluff");face3(v3(0,y+.022,.011),.022)
		4:
			lathe("#7FC8E6",[0,y+.002,.052,y+.002],"Shiny")
			for i in 4:flat("circle",PC,up(v3([-.026,.026,.004,-.004][i],y+.005,[.014,.022,-.024,.040][i])),Vector2(.038,.038),.005,"Satin")
			charm("frog",v3(-.026,y+.022,.014),.034);charm("lotus",v3(.026,y+.018,.022),.036)
			charm("goldfish",v3(.004,y+.008,.0),.026,Vector3(-70,20,0));for i in 5:rod("#7DB45F",v3(.040+.004*i,y,-.020),v3(.036+.008*i,y+.060+.008*(i%2),-.022),.0022)
			for i in 3:blob("#8A5F48",v3(.040+.012*i,y+.066,-.021),v3(.007,.020,.007))
	put(X(V),func():lathe("#E6F4FF",[.072,.004,.077,.030,.078,.090,.066,.128,.050,.140],"Glass"))
	for part in cloth:if part.ends_with("#E6F4FF"):cloth[part].albedo_color.a=.20
	cord(c("#FFFFFF","Shiny"),circ(48,.050,.141),.0028,true);lathe(PB,[0,.140,.048,.140,.046,.156,.0,.160],"Satin");blob(PA,v3(0,.166),Vector3.ONE*.018,"Candy")
	blob("#FFFFFF",v3(-.040,.100,.058),v3(.010,.034,.005),"Glow",Vector3(-8,-34,8))

# --- cards ------------------------------------------------------------------------------------
func m_card(n:int)->void:
	# Open like a book, standing, the picture jumping out of the fold.
	box(PB,v3(0,.004,.044),Vector3(.170,.006,.088),"Satin");put(X(v3(0,.004),Vector3(-6,0,0)),func():box(PA,v3(0,.066,-.002),Vector3(.170,.128,.005),"Satin"))
	for i in 15:for q in 2:blob(PC,[v3(-.080+.0114*i,.008,.084),v3(-.080+.0114*i,.126,-.010)][q],Vector3(.009,.004,.004) if q==0 else Vector3(.009,.006,.004),"Satin")
	var stand:=func(z:float,go:Callable)->void:
		for k in [-1.,1.]:box(PB,v3(k*.030,.012,z-.008),Vector3(.010,.004,.018),"Satin")
		put(X(v3(0,.006,z)),go)
	match n:
		0:stand.call(.030,func():
			for k in 3:box([PA,PB,PC][k],v3(0,.014+.024*k),Vector3(.100-.026*k,.024,.008),"Satin")
			for k in 3:for i in 7-2*k:blob("#FFFFFF",v3((i-3+k)*.015,.025+.024*k,.005),v3(.014,.010,.006),"Fluff")
			for i in 3:rod([PA,PC,PA][i],v3((i-1)*.014,.074),v3((i-1)*.014,.092),.0022);flame(v3((i-1)*.014,.092),.6))
		1:stand.call(.026,func():
			for i in 9:
				var g:=(i-4)*.33
				rod(GOLDEN,V,v3(sin(g)*.070,cos(g)*.078),.0012,"Gold");pad([a("Satin"),e("Satin"),b("Satin")][i%3],"heart",X(v3(sin(g)*.074,cos(g)*.082,.004*(i%2)),Vector3(0,0,-rad_to_deg(g))),Vector2(.030,.028),.007)
			pad(a("Candy"),"heart",X(v3(0,.040,.010)),Vector2(.066,.062),.018);face3(v3(0,.044,.020),.034))
		2:stand.call(.032,func():
			for i in 7:put(X(v3((i-3)*.019,0)),func():box("#FFFFFF",v3(0,.028),Vector3(.012,.052+.012*cos(i-3.),.004),"Satin");blob(PC,v3(0,.056+.006*cos(i-3.)),Vector3.ONE*.010,"Satin"))
			cord(c("#7DB874"),smooth([v3(-.066,0),v3(-.062,.090),v3(0,.112),v3(.062,.090),v3(.066,0)]),.004)
			for i in 11:
				var g:=(i-5)*.28
				rose([a("Satin"),b("Satin")][i%2],X(v3(sin(g)*.066,.044+cos(g)*.066,.004)),.022)
			charm("butterfly",v3(.020,.080,.012),.030);charm("bunny",v3(-.018,.028,.014),.044))
		3:stand.call(.022,func():
			for k in 4:cord([a("Satin"),c("#FFD98A","Satin"),e("Satin"),b("Satin")][k],range(20).map(func(i):return v3(cos(PI*i/19.),sin(PI*i/19.))*(.074-.010*k)),.0052)
			for q in [-1.,1.]:charm("cloud",v3(q*.062,.014,.008),.048)
			charm("star",v3(0,.052,.006),.032);charm("bird",v3(.020,.094,.004),.030))
		4:stand.call(.034,func():
			charm("cat",v3(0,.050,0),.096,V,.6);charm("heart",v3(.056,.066,.006),.026);charm("letter",v3(-.052,.022,.010),.036)
			for k in [-1.,1.]:blob(PC,v3(k*.072,.012),Vector3.ONE*.020,"Fluff"))

# --- sticker sheets ------------------------------------------------------------------------------
func m_sticker(n:int)->void:
	var all:Array=[["strawberry","cherries","peach","lemon","melon","blossom"],["star","crescent","planet","rocket","cloud","rainbow"],["coffee","croissant","cookie","cat","teacup","pudding"],["whale","shell","starfish","goldfish","duck","drop"],["ghost","pumpkin","bat","potion","candy","spellbook"]][n]
	put(X(v3(0,.094,0),Vector3(-14,0,0)),func():
		box(PB,V,Vector3(.146,.178,.004),"Satin");box(PA,v3(0,.078,.001),Vector3(.146,.022,.005),"Satin")
		for i in 3:blob(PC,v3(-.056+.014*i,.078,.004),v3(.007,.007,.003),"Candy")
		cord(c("#C9BFC6","Silver"),smooth([v3(.030,.078,.003),v3(.044,.084,.004),v3(.058,.078,.003)]),.002)
		for i in 6:
			var p:=v3(-.034+.068*(i%2),.042-.050*(i/2),.004)
			var peel:=i==3
			put(X(p+(v3(.004,-.004,.010) if peel else V),Vector3(24,-16,-10) if peel else Vector3(0,0,[6,-6,-4,0,8,-5][i])),func():
				pad(c("#FFFFFF","Shiny"),["scallop","circle","cloud"][i%3],X(V),Vector2(.056,.048),.003,44);charm(all[i],v3(0,0,.004),.038,V,.35))
		for i in 12:blob([PA,PC][i%2],v3([-.064,.064][i%2],.056-.012*i,.003),Vector3.ONE*.005,"Glow"))
	put(X(v3(0,0,-.03)),func():box(WOOD,v3(0,.007,.03),Vector3(.110,.014,.050),"Satin"))

# --- paper folding --------------------------------------------------------------------------------
func sail(part:String,corners:Array)->void: # a crisp folded facet, seen from both sides
	var m:Vector3=(corners[0]+corners[1]+corners[2])/3.
	var n:Vector3=(corners[1]-corners[0]).cross(corners[2]-corners[0]).normalized()*.0009
	sheet(part,[PackedVector3Array([corners[0]+n,corners[1]+n]),PackedVector3Array([corners[2]+n,corners[2]+n])],false)
	cord(part,[corners[0],corners[1],corners[2]],.0009,true,4)
	if m.y<0.:pass
func m_paper(n:int)->void:
	match n:
		0:
			for k in [-1.,1.]:
				sail(a("Satin"),[v3(0,.060,.030),v3(0,.064,-.030),v3(k*.112,.120,.004)]);sail(e("Satin"),[v3(0,.060,.030),v3(k*.060,.088,.020),v3(k*.112,.120,.004)])
				sail(b("Satin"),[v3(0,.020,0),v3(0,.062,.034),v3(k*.030,.056,0)]);sail(a("Satin"),[v3(0,.020,0),v3(0,.062,-.034),v3(k*.030,.056,0)])
				sail(b("Satin"),[v3(k*.010,.050,.026),v3(0,.062,.034),v3(0,.138,.070)]);sail(a("Satin"),[v3(k*.010,.050,-.026),v3(0,.062,-.034),v3(0,.128,-.086)])
			for k in [-1.,1.]:sail(a("Satin"),[v3(0,.138,.070),v3(k*.006,.128,.068),v3(0,.118,.098)])
		1:
			for k in [-1.,1.]:
				sail(a("Satin"),[v3(0,.076,.044),v3(k*.050,.004,.034),v3(0,.004,.050)]);sail(b("Satin"),[v3(0,.076,.044),v3(k*.050,.004,.034),v3(k*.044,.070,-.024)]);sail(a("Satin"),[v3(k*.044,.070,-.024),v3(k*.050,.004,.034),v3(k*.040,.004,-.062)])
				sail(b("Satin"),[v3(0,.076,.044),v3(k*.044,.070,-.024),v3(0,.092,-.030)]);sail(a("Satin"),[v3(0,.092,-.030),v3(k*.044,.070,-.024),v3(0,.030,-.080)])
				sail(a("Satin"),[v3(k*.006,.088,.010),v3(k*.034,.080,-.010),v3(k*.040,.180,-.030)]);sail(e("Satin"),[v3(k*.014,.092,.008),v3(k*.030,.086,-.004),v3(k*.036,.160,-.022)])
				blob("#4A3440",v3(k*.018,.056,.042),Vector3.ONE*.009,"Shiny");blob("#F7A3B0",v3(k*.026,.040,.038),v3(.012,.008,.006),"Satin")
			blob(PC,v3(0,.050,-.080),Vector3.ONE*.026,"Fluff")
		2:
			for k in [-1.,1.]:
				sail(a("Satin"),[v3(0,.104,.030),v3(k*.050,.110,.016),v3(0,.052,.066)]);sail(b("Satin"),[v3(k*.050,.110,.016),v3(0,.052,.066),v3(k*.022,.056,.030)])
				sail(a("Satin"),[v3(k*.018,.106,.026),v3(k*.050,.110,.016),v3(k*.050,.158,.010)]);sail(e("Satin"),[v3(k*.026,.108,.027),v3(k*.044,.110,.019),v3(k*.046,.142,.014)])
				sail(a("Satin"),[v3(0,.100,.010),v3(k*.040,.0,.020),v3(k*.030,.0,-.050)]);sail(b("Satin"),[v3(0,.072,.034),v3(k*.040,.0,.020),v3(0,.0,.036)])
				sail(a("Satin"),[v3(k*.010,.010,-.050),v3(k*.012,.070,-.120),v3(0,.112,-.116)]);sail(b("Satin"),[v3(0,.112,-.116),v3(k*.012,.070,-.120),v3(0,.134,-.140)])
				blob("#4A3440",v3(k*.020,.086,.045),v3(.008,.010,.005),"Shiny")
			blob("#4A3440",v3(0,.052,.068),Vector3.ONE*.009,"Shiny")
		3:
			for k in [-1.,1.]:
				sail(a("Satin"),[v3(-.050,.010,0),v3(.050,.010,0),v3(-.100,.058,k*.034)]);sail(a("Satin"),[v3(.050,.010,0),v3(.100,.058,k*.034),v3(-.100,.058,k*.034)])
				sail(e("Satin"),[v3(-.100,.058,k*.035),v3(.100,.058,k*.035),v3(0,.050,k*.024)]);sail(b("Satin"),[v3(-.044,.040,k*.004),v3(.044,.040,k*.004),v3(0,.140,0)])
			rod(WOOD,v3(0,.120),v3(0,.166),.0022);pad(a("Satin"),"drop",X(v3(.016,.158),Vector3(0,0,-90)),Vector2(.022,.032),.003,24,true)
			charm("duck",v3(.040,.074,.004),.040)
			for i in 9:blob("#BFE3F5",v3((i-4)*.026,.004,.030*sin(i*2.)),v3(.036,.008,.022),"Glass")
		4:
			for k in [-1.,1.]:
				put(X(v3(0,.070),Vector3(0,-k*28,0)),func():
					sail(a("Satin"),[v3(0,.014),v3(k*.100,.076),v3(k*.082,.006)]);sail(e("Satin"),[v3(0,.014),v3(k*.050,.070),v3(k*.100,.076)]);sail(b("Satin"),[v3(0,.004),v3(k*.074,.000),v3(k*.056,-.056)]);sail(a("Satin"),[v3(0,.004),v3(k*.056,-.056),v3(k*.016,-.040)])
					for i in 3:blob(PB,v3(k*(.060+.012*i),.050-.014*i,.002),v3(.010,.010,.003),"Satin"))
				cord(c("#5B4450"),smooth([v3(0,.096,.004),v3(k*.012,.122,.008),v3(k*.022,.130,.010)]),.0014)
			blob(PC,v3(0,.066,.004),v3(.014,.070,.014),"Satin");rod(WOOD,V,v3(0,.040),.003);lathe_at(V,PB,.034)

# --- wooden toys ------------------------------------------------------------------------------------
func wheel_(p:Vector3,r:float,hex:String)->void:
	put(X(p,Vector3(0,0,90)),func():
		lathe(hex,[0,-.008,r*.8,-.008,r,-.004,r,.004,r*.8,.008,0,.008],"Satin")
		for k in [-1.,1.]:blob(GOLDEN,v3(0,k*.009),v3(r*.4,.006,r*.4),"Gold"))
func m_wood(n:int)->void:
	match n:
		0:
			box(WOOD,v3(0,.030),Vector3(.076,.012,.130),"Satin");for x in [-1.,1.]:for z in [-1.,1.]:wheel_(v3(x*.044,.022,z*.042),.022,PC)
			blob(PA,v3(0,.066,-.006),v3(.074,.066,.110),"Satin");blob(PA,v3(0,.118,.032),v3(.062,.058,.060),"Satin");blob("#F7A04A",v3(0,.110,.066),v3(.030,.014,.030),"Satin")
			for k in [-1.,1.]:
				blob("#4A3440",v3(k*.017,.126,.058),Vector3.ONE*.009,"Shiny");pad(b("Satin"),"drop",X(v3(k*.038,.070,-.012),Vector3(0,k*90,90)),Vector2(.036,.060),.010)
			cord(b(),smooth([v3(0,.030,.066),v3(.010,.010,.100),v3(-.010,.004,.130)]),.0024);blob(PC,v3(-.010,.008,.134),Vector3.ONE*.018,"Satin")
		1:
			box(WOOD,v3(0,.007),Vector3(.110,.014,.090),"Satin")
			for k in 5:cord(c([PA,PB,PC,PA,PB][k],"Satin"),circ(40,.036-.005*k,.024+.018*k),.0135,true)
			blob(WOOD,v3(0,.132),v3(.066,.058,.056),"Satin");for k in [-1.,1.]:
				blob(WOOD,v3(k*.026,.160),Vector3.ONE*.024,"Satin");blob(PA,v3(k*.026,.160,.008),Vector3.ONE*.014,"Satin")
			blob("#F6E3C2",v3(0,.124,.024),v3(.032,.024,.016),"Satin");face3(v3(0,.134,.029),.036)
		2:
			for q in 3:
				var z:=.076-.070*q
				box(WOOD,v3(0,.026,z),Vector3(.050,.010,.060),"Satin");for x in [-1.,1.]:for k in [-1.,1.]:wheel_(v3(x*.028,.015,z+k*.018),.015,[PC,PA,PB][q])
			put(X(v3(0,.044,.080),Vector3(90,0,0)),func():tube(PA,v3(0,-.028),.019,.050,"Satin"))
			box(PB,v3(0,.056,.056),Vector3(.044,.050,.026),"Satin");box(PC,v3(0,.084,.056),Vector3(.054,.008,.036),"Satin");tube(PC,v3(0,.060,.090),.007,.022,"Satin",.011)
			for i in 3:blob("#FFFFFF",v3(0,.092+.014*i,.088-.010*i),Vector3.ONE*(.014+.004*i),"Fluff")
			face3(v3(0,.044,.103),.026);for q in 2:charm([["bear","heart"],["star","strawberry"]][q][0],v3(0,.056,.006-.070*q),.048);charm("heart",v3(.0,.040,-.036),.022)
		3:
			lathe(PA,[0,.0,.006,.012,.060,.056,.064,.066,.058,.074,.012,.084,.009,.130,.012,.138,0,.142],"Satin")
			for k in 3:cord([b("Satin"),e("Satin"),b("Satin")][k],circ(48,.030+.013*k,.0335+.0098*k),.0034,true)
			circle(8,.044,.079,func(i,p,g):star([e("Satin"),b("Satin")][i%2],up(p,g),.024));blob(GOLDEN,v3(0,.142),Vector3.ONE*.016,"Gold")
		4:
			for k in [-1.,1.]:
				cord(c(WOOD,"Satin"),smooth(range(13).map(func(i):return v3(k*.030,.006+.030*pow((i-6)/6.,2.),(i-6)*.014))),.006)
				for z in [-1.,1.]:rod(PA,v3(k*.026,.012,z*.040),v3(k*.018,.066,z*.028),.008,"Satin")
			blob(PA,v3(0,.078),v3(.056,.050,.104),"Satin");blob(PA,v3(0,.112,.048),v3(.034,.066,.040),"Satin",Vector3(24,0,0));blob(PA,v3(0,.140,.072),v3(.036,.036,.058),"Satin",Vector3(14,0,0))
			box(PC,v3(0,.102,-.004),Vector3(.050,.008,.044),"Satin");for i in 6:blob(PB,v3(0,.164-.013*i,.054-.008*i),Vector3.ONE*.022,"Fluff")
			for i in 4:blob(PB,v3(0,.086-.014*i,-.056-.008*i),v3(.020,.026,.020),"Fluff")
			for k in [-1.,1.]:
				blob("#4A3440",v3(k*.017,.146,.076),Vector3.ONE*.008,"Shiny");pad(a("Satin"),"drop",X(v3(k*.012,.168,.058)),Vector2(.013,.024),.006,24,true);rod(WOOD,v3(0,.126,.062),v3(k*.034,.126,.062),.0036,"Satin")

# --- secret dishes ---------------------------------------------------------------------------------
func secret(w_:Array)->void:
	var h:String=w_[1]
	var k:String=w_[2]
	var top:=.1 # where the charm on top goes
	var size:=.050
	var side_:=v3(.066,.022,.046)
	var lean:=Vector3(-12,0,0)
	match w_[0]:
		"glass":
			drink("tall",h,k);cream(v3(0,.104),.040,k);straw(k,v3(-.016,.060));top=.140
			cord(c(k,"Shiny"),circ(40,.0345,.055),.0022,true);side_=v3(.058,.022,.030)
		"mug":
			plate(k,.078);put(X(v3(0,.006),Vector3(0,24,0)),func():drink("mug",h,k,"#FFFDF8" if k!="#FFFFFF" else "#F7B4C4"));cream(v3(0,.066),.044,k);top=.108
			pad(c(h,"Shiny"),"heart",X(v3(-.004,.036,.050)),Vector2(.022,.020),.004)
		"float":
			lathe("#FFFFFF",[0,0,.034,0,.036,.004,.010,.012,.010,.028,.040,.056,.048,.100,.046,.100],"Glass");lathe(h,[0,.032,.034,.054,.042,.088,0,.088],"Shiny");lathe(k,[.042,.088,.045,.096,0,.096],"Shiny")
			scoop(k,v3(-.012,.108),.044);scoop(h,v3(.020,.106,.006),.036);top=.146;straw(h,v3(-.030,.080))
		"parfait":
			lathe("#FFFFFF",[0,0,.034,0,.012,.010,.034,.030,.044,.110,.042,.110],"Glass")
			for i in 5:lathe([h,CREAM,k,h,k][i],[0,.028+.016*i,.033+.0020*i,.028+.016*i,.035+.0020*i,.043+.016*i,0,.043+.016*i],"Shiny")
			cream(v3(0,.108),.052);for i in 5:blob([h,k][i%2],v3(sin(i*1.26)*.034,.114,cos(i*1.26)*.034),Vector3.ONE*.014,"Candy")
			top=.156
		"cake":
			plate(k,.092)
			for i in 3:
				lathe([h,k,h][i],[0,.014+.026*i,.062-.010*i,.014+.026*i,.063-.010*i,.036+.026*i,.058-.010*i,.040+.026*i,0,.040+.026*i],"Satin")
				circle(14-2*i,.061-.010*i,.040+.026*i,func(j,p,_a):blob([CREAM,k,CREAM][(i+j)%3],p,Vector3.ONE*.013,"Satin"))
			for i in 9:blob(GOLDEN,v3(sin(i*.7)*.063,.024,cos(i*.7)*.063),Vector3.ONE*.006,"Pearl")
			top=.122;size=.056
		"roll":
			plate(k,.092)
			put(X(v3(0,.048),Vector3(90,0,0)),func():
				tube(h,v3(0,-.040),.036,.080,"Satin");cord(c(k),range(44).map(func(i):return v3(sin(i*.34)*(.004+.0007*i),.041,cos(i*.34)*(.004+.0007*i))),.0036))
			circle(5,.0,.086,func(i,_p,_a):blob(CREAM,v3((i-2)*.0,.084,(i-2)*.018),v3(.024,.014,.016),"Satin"))
			top=.108;side_=v3(.064,.030,.036)
		"bun":
			plate(k,.092)
			for i in 3:
				var p:=v3([-.034,.034,0][i],.036,[-.010,-.006,.032][i])
				blob(h,p,v3(.062,.050,.060),"Satin");dome(k,p+v3(0,.008),.027,.021,"Shiny")
				sprinkles(p+v3(0,.026),.016,6,.004)
			face3(v3(0,.034,.063),.030);top=.080
		"tart":
			plate(k,.094);lathe("#D99B55",[0,.012,.060,.012,.074,.036,.070,.038,.060,.026,0,.026],"Satin",22,.05);lathe(h,[0,.034,.066,.032],"Shiny")
			circle(12,.056,.038,func(i,p,a_):petal(c([k,h][i%2],"Satin"),X(p,Vector3(-60,a_+180,0)),.016,.034,.3))
			circle(6,.024,.040,func(i,p,_a):blob([h,k][i%2],p,Vector3.ONE*.016,"Candy"));top=.066;size=.054;lean=Vector3(-40,0,0)
		"stack":
			plate(k,.092)
			for i in 4:lathe([h,k,h,h][i],[0,.014+.016*i,.052-.003*i,.014+.016*i,.056-.003*i,.021+.016*i,.052-.003*i,.029+.016*i,0,.029+.016*i],"Satin")
			for i in 7:cord(c(k,"Shiny"),smooth([v3(sin(i*.9)*.020,.079,cos(i*.9)*.020),v3(sin(i*.9)*.048,.076,cos(i*.9)*.048),v3(sin(i*.9)*.054,.050-.008*(i%3),cos(i*.9)*.054)]),.0060)
			top=.104
		"bowl":
			bowl(k if k!="#FFFFFF" else h,h,.080,.056)
			for i in 6:blob([k,CREAM,h][i%3],v3(sin(i*2.4)*.040,.052,cos(i*2.4)*.036),v3(.028,.016,.026),"Shiny",Vector3(0,i*40,0))
			cord(c(CREAM),smooth(range(14).map(func(i):return v3(sin(i*.9)*(.050-.002*i),.052,cos(i*.9)*(.050-.002*i)))),.0040)
			for i in 6:flat("circle","#8CC46F",up(v3(sin(i*1.7)*.052,.054,cos(i*1.7)*.050)),Vector2(.010,.010),.003)
			top=.078;size=.056
		"pot":
			lathe(h,[0,0,.056,0,.076,.018,.080,.050,.070,.072,.064,.072,.066,.060,0,.058],"Shiny");lathe(k,[0,.064,.066,.063],"Shiny")
			for q in [-1.,1.]:cord(c(GOLDEN,"Gold"),smooth([v3(q*.076,.054),v3(q*.100,.056),v3(q*.098,.036),v3(q*.079,.034)]),.0050)
			for i in 7:blob(k,v3(sin(i*2.4)*.040,.068,cos(i*2.4)*.040),Vector3.ONE*(.016+.006*(i%3)),"Glass")
			for i in 3:blob(CREAM,v3((i-1)*.028,.068,.022),Vector3.ONE*.026,"Satin")
			face3(v3(0,.036,.081),.056);top=.094
		"bento":
			box(h,v3(0,.020),Vector3(.176,.036,.120),"Satin");box("#FFFDF8",v3(0,.036,0),Vector3(.164,.006,.108),"Soft");for q in 2:box(h,[v3(.016,.038),v3(.048,.038,.004)][q],[Vector3(.005,.012,.108),Vector3(.062,.012,.005)][q],"Satin")
			rice(v3(-.034,.050,0),v3(.082,.036,.088))
			for i in 4:blob([k,"#F2944D"][i%2],v3(.034+.026*(i%2),.046,-.036+.018*(i/2)),v3(.022,.018,.018),"Shiny")
			for i in 5:petal(c("#8CC46F","Satin"),X(v3(.048,.040,.030),Vector3(-40,i*72,0)),.014,.026,.3)
			top=.086;side_=v3(.048,.058,.030);size=.056;charm(w_[3],v3(-.034,.070,.012),.050,Vector3(-60,0,0),.7);top=-1.
		"skewer":
			plate(k,.092)
			for q in 3:
				put(X(v3((q-1)*.040,.030,.004),Vector3(-70,(q-1)*8,0)),func():
					rod("#D9B07A",v3(0,-.070),v3(0,.066),.0024)
					for i in 3:blob([h,CREAM,k][(i+q)%3],v3(0,-.022+.032*i),Vector3.ONE*.034,"Satin"))
			top=.072
		"dome":
			plate(k,.092);dome(h,v3(0,.012),.060,.066,"Glass",9);dome(h,v3(0,.012),.046,.040,"Candy",9)
			for i in 8:blob([k,CREAM][i%2],v3(sin(i*2.4)*.034,.030+.004*i,cos(i*2.4)*.034),Vector3.ONE*.011,"Candy")
			circle(11,.066,.018,func(i,p,_a):blob([k,CREAM][i%2],p,Vector3.ONE*.018,"Satin"));face3(v3(0,.036,.058),.040);top=.100
		"cone":
			lathe_at(V,k,.050);put(X(v3(0,.004)),func():lathe("#D99B55",[0,.0,.008,.002,.032,.076,.028,.077],"Satin",10,.04))
			for i in 5:cord(c("#B9793F"),range(12).map(func(j):return v3(sin(j*.35+i*1.26)*(.010+.0019*j),.006+.006*j,cos(j*.35+i*1.26)*(.010+.0019*j))),.0014,false,4)
			scoop(h,v3(0,.094),.062);scoop(k,v3(0,.134),.046);sprinkles(v3(0,.146),.020,10,.010);top=.176;size=.044;side_=v3(.044,.022,.030)
		"toast":
			plate(k,.092)
			for q in [-1.,1.]:put(X(v3(q*.026,.052,-.008+.010*q),Vector3(-22,0,-q*8)),func():
				pad(c("#D99B55","Satin"),"cloud",X(V),Vector2(.082,.082),.022,40,true);pad(c(h,"Satin"),"cloud",X(v3(0,0,.010)),Vector2(.066,.066),.012);pad(c(k,"Shiny"),"heart",X(v3(0,0,.018)),Vector2(.036,.034),.008))
			for i in 5:blob([h,k][i%2],v3((i-2)*.026,.022,.054-.004*absf(i-2)),Vector3.ONE*.016,"Candy")
			top=.106
		"ball":
			plate(k,.092)
			for q in [[-.034,-.012,.056],[.036,-.010,.052],[.002,.030,.060]]:
				blob(h,v3(q[0],.014+q[2]*.45,q[1]),Vector3(q[2],q[2]*.90,q[2]),"Satin");flat("scallop",k,up(v3(q[0],.014+q[2]*.88,q[1])),Vector2(q[2],q[2])*.62,.006,"Satin")
				face3(v3(q[0],.014+q[2]*.46,q[1]+q[2]*.49),q[2]*.55)
			top=.086;size=.042
		"steam":
			for q in 2:cord(c("#D9B07A","Satin"),circ(44,.078,.008+.014*q),.008,true)
			lathe("#EBCB98",[0,.010,.074,.010],"Soft");flat("scallop","#A9D08A",up(v3(0,.013)),Vector2(.130,.130),.004)
			for i in 5:
				var p:=v3(sin(i*1.26)*.040,.034,cos(i*1.26)*.040)
				blob([h,k][i%2],p,v3(.046,.040,.046),"Satin");for j in 6:cord(c([h,k][i%2],"Satin"),smooth([p+v3(0,.022),p+v3(sin(j*1.05)*.012,.018,cos(j*1.05)*.012),p+v3(sin(j*1.05)*.021,.004,cos(j*1.05)*.021)]),.0030)
			for i in 3:blob("#FFFFFF",v3((i-1)*.024,.092+.010*(i%2),-.034),Vector3.ONE*.020,"Glass")
			top=.080
		"cup":
			lathe(k,[0,0,.036,0,.052,.052,.049,.052],"Satin",18,.05);dome(h,v3(0,.048),.052,.036,"Shiny")
			for i in 6:blob(CREAM,v3(sin(i*1.05)*.036,.066,cos(i*1.05)*.036),v3(.014,.010,.014),"Satin")
			face3(v3(0,.026,.046),.034);top=.104;side_=v3(.060,.022,.030)
		"ring":
			plate(k,.092)
			for q in 3:put(X(v3([-.036,.036,0][q],.026+.004*q,[-.014,-.010,.026][q]),Vector3(-20*int(q==2),0,0)),func():
				cord(c("#D99B55","Satin"),circ(30,.021),.015,true,12);cord(c([h,k,h][q],"Shiny"),circ(30,.021,.006),.0135,true,12)
				for i in 9:blob([k,CREAM,GOLDEN][i%3],v3(sin(i*.7)*.021,.019,cos(i*.7)*.021),v3(.007,.003,.003),"Shiny",Vector3(0,i*50,0)))
			top=.080
	if top>0.:charm(w_[3],v3(0,top,.006),size,lean)
	charm(w_[4],side_+v3(0,.004),.034,Vector3(-16,18,0))

# --- the craft table's tools ----------------------------------------------------------------------------
func k_craftwheel()->void:
	lathe("#8A5F48",[0,0,.10,0,.11,.02,.06,.05,0,.05],"Satin");lathe("#E8D9C4",[0,.05,.13,.05,.135,.056,.13,.064,0,.064],"Shiny");for i in 3:cord(c("#CDB99E"),circ(48,.04+.035*i,.065),.0012,true)
func k_crafthoop()->void:
	for k in 2:cord(c(WOOD,"Satin"),circ(72,.236+.012*k,.010),.009,true)
	lathe("#FFFBF3",[0,.010,.232,.010],"Soft");put(X(v3(0,.010,-.262)),func():tube(GOLDEN,v3(-.0,-.006),.010,.030,"Gold"))
	for i in 11:cord(c("#F1E7D8"),[v3(-sqrt(.052-pow((i-5)*.042,2.)),.0112,(i-5)*.042),v3(sqrt(.052-pow((i-5)*.042,2.)),.0112,(i-5)*.042)],.0007,false,4)
func k_craftneedle()->void:
	rod("#DCE2EA",v3(0,.002),v3(.0,.150),.0032,"Silver");cord(c("#DCE2EA","Silver"),ring(.006,16).map(func(p):return v3(p.x*.6,.152+p.z)),.0016,true);blob("#EE5F7C",v3(0,.166),Vector3.ONE*.012,"Fluff")
func k_craftknit()->void:
	rod("#F6E3C2",v3(0,0),v3(0,.220),.006,"Satin");blob("#EDC062",v3(0,.226),Vector3.ONE*.020,"Gold");charm("heart",v3(0,.226,.010),.018)
func k_craftyarn()->void:
	blob(PA,v3(0,.05),Vector3.ONE*.10,"Fluff");for i in 14:cord(a("Fluff"),ring(.0505,30).map(func(p):return Basis.from_euler(Vector3(i*.7,i*1.3,i*.4))*p+v3(0,.05)),.0032,true,5)
	face3(v3(0,.050,.052),.050)
func k_craftpot()->void:
	lathe("#B9A6C9",[0,0,.090,0,.105,.012,.110,.100,.100,.104,.098,.090,0,.090],"Shiny");for q in [-1.,1.]:cord(c(GOLDEN,"Gold"),smooth([v3(q*.106,.080),v3(q*.135,.082),v3(q*.132,.050),v3(q*.108,.048)]),.006)
	face3(v3(0,.046,.108),.070)
func k_craftmold()->void:
	for e_ in [[v3(0,.02,-.115),Vector3(.32,.045,.02)],[v3(0,.02,.115),Vector3(.32,.045,.02)],[v3(-.15,.02),Vector3(.02,.045,.21)],[v3(.15,.02),Vector3(.02,.045,.21)]]:box("#D8A877",e_[0],e_[1],"Satin")
	box("#C4925F",v3(0,.003),Vector3(.30,.006,.22),"Satin")
func k_craftflask()->void:
	lathe("#EAF6FF",[0,0,.050,0,.056,.010,.020,.080,.020,.110,.026,.114,.018,.114],"Glass");lathe(PA,[0,.006,.050,.008,.034,.044,0,.044],"Shiny");for i in 4:blob("#FFFFFF",v3(.02*sin(i*2.),.022+.008*i,.022*cos(i*2.)),Vector3.ONE*.007,"Glow")
func k_craftwrap()->void:
	put(X(v3(0,.004)),func():lathe("#FFF3E6",[0,0,.05,.0,.17,.030,.20,.036,.17,.034,.05,.006,0,.006],"Satin",13,.10));bow(a("Satin"),X(v3(0,.02,.16),Vector3(-50,0,0)),.12,c(GOLDEN,"Gold"))
func k_craftsaw()->void:
	box("#DCE2EA",v3(-.03,.05),Vector3(.20,.040,.004),"Silver");for i in 14:sail(c("#DCE2EA","Silver"),[v3(-.125+.014*i,.032),v3(-.113+.014*i,.032),v3(-.119+.014*i,.022)])
	cord(c("#EE8F7C","Satin"),smooth([v3(.070,.030),v3(.070,.075),v3(.110,.080),v3(.120,.045),v3(.095,.020)],5,true),.011,true);charm("heart",v3(.02,.05,.004),.022,V,.4)
func k_craftscissors()->void:
	for k in [-1.,1.]:
		cord(c("#DCE2EA","Silver"),[v3(-k*.004,.13),v3(k*.008,.05)],[.0015,.0060],false,6);cord(c("#EE8F7C","Satin"),ring(.017,24).map(func(p):return v3(k*.020+p.x,.030+p.z*1.2)),.0055,true)
	blob(GOLDEN,v3(0,.060,.005),Vector3.ONE*.010,"Gold")
func k_craftstamp()->void:
	lathe("#C98F5C",[0,.012,.030,.012,.032,.022,.012,.034,.012,.060,.022,.074,.016,.090,0,.094],"Satin");lathe("#EE8F9C",[0,0,.030,0,.031,.012,0,.012],"Candy");charm("star",v3(0,.076,.022),.020)
func k_craftpress()->void: # the mixing pot for secret dishes
	lathe("#6C549E",[0,0,.10,0,.150,.030,.168,.090,.150,.150,.158,.160,.146,.162,.136,.140,0,.132],"Shiny");cord(c(GOLDEN,"Gold"),circ(60,.153,.160),.006,true)
	for i in 3:tube(GOLDEN,v3(sin(i*2.1)*.10,-.02,cos(i*2.1)*.10),.012,.03,"Gold")
	face3(v3(0,.078,.168),.110);for i in 5:star(c("#F6CF6B","Gold"),X(v3(sin(-1.3+.65*i)*.168,.120-.016*absf(i-2),cos(-1.3+.65*i)*.160),Vector3(0,rad_to_deg(-1.3+.65*i),0)),.028)
func k_craftstall()->void:
	for k in [-1.,1.]:tube("#FFFDF8",v3(k*.62,0,-.24),.020,.86,"Candy");for i in 12:cord(c("#F28BA6","Satin"),[v3(k*.62,.04+.07*i,-.219),v3(k*.62+.015,.075+.07*i,-.226)],.005,false,5)
	for i in 10:
		put(X(v3(-.585+.13*i,.86,-.10),Vector3(24,0,0)),func():
			box(["#F28BA6","#FFFDF8"][i%2],V,Vector3(.13,.012,.36),"Satin");lathe_drop(["#F28BA6","#FFFDF8"][i%2]))
	var l:=smooth([v3(-.6,.80,.08),v3(-.3,.71,.10),v3(0,.76,.10),v3(.3,.71,.10),v3(.6,.80,.08)],8)
	cord(c("#FFFDF8"),l,.003);for i in 11:pad(c(SWEET[i%4],"Satin"),"drop",X(l[2+i*3]+v3(0,-.030),Vector3(0,0,180)),Vector2(.05,.06),.006,24,true)
	put(X(v3(0,.985,-.02),Vector3(8,0,0)),func():pad(c("#FFF6E8","Satin"),"cloud",X(V),Vector2(.44,.20),.03,50);charm("heart",v3(-.12,0,.024),.06);charm("star",v3(.12,0,.024),.06);face3(v3(0,0,.024),.09))
func lathe_drop(hex:String)->void:pad(c(hex,"Satin"),"scallop",X(v3(0,-.022,.178),Vector3(-24,0,0)),Vector2(.13,.09),.012)

# --- icons ------------------------------------------------------------------------------------------------
func j_craft()->void:
	put(X(v3(-.03,0),V,.9),func():k_craftyarn());put(X(v3(.052,.0,.02),Vector3(0,0,-16),.72),func():k_craftknit());put(X(v3(.050,.02,.04),V,.7),func():pad(c("#8CCBB1","Candy"),"circle",X(v3(0,.012)),Vector2(.05,.05),.014))
func j_stall()->void:put(X(V,V,.16),func():k_craftstall())
func j_secret()->void:put(X(V,V,.5),func():k_craftpress());charm("star",v3(0,.108,.02),.045);charm("heart",v3(.042,.098,.02),.026)
func j_prints()->void:
	put(X(v3(0,.0),V,.9),func():m_print(1));put(X(v3(.075,.02,.03),Vector3(0,0,-24),.8),func():k_craftstamp())
