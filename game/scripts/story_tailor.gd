extends "res://scripts/magic_tailor.gd"
## The sleepy garden, its 20 friends, what they lost, and everything in their
## dreams. A friend has "Asleep" and "Awake" parts: the game shows one of them.
const Story := preload("res://play/story_data.gd")
const INK := "#5A3440"
const TREES := ["blossom #FFC2D6 #8A5A4A","willow #A5D69A #8A6A4A","topiary #8CC474 #F7B8D8"]
const SMALL := ["posies #F28BA6 #FFE39A","toads #E9616F #FFF9F0","ferns #8FCB8A #B9E08A"]

func make(kind:String,id:String)->Node3D:
	var garden:=kind=="secret" and id==Story.HERE
	var friend:=kind=="nook" and id.begins_with(Story.HERE+"_")
	if not garden and not friend and kind not in ["dream","bit"]:return super(kind,id)
	start({"Strawberry":"#E9394F","Seeds":"#FFE39A","Leaves":"#6FAE62"})
	on("Stand")
	if garden:
		hue=id
		island(Story.GARDEN)
		f_garden()
		for i in Town.TALL.size():deco_at(TREES[i%3],Town.TALL[i],i)
		for i in Town.LOW.size():deco_at(SMALL[i%3],Town.LOW[i],i+3)
	elif friend:call("fr_"+id.trim_prefix(Story.HERE+"_"))
	elif kind=="bit":call("lost_"+id)
	elif id.right(2).left(1)=="_" and has_method("zz_"+id.left(-2)):call("zz_"+id.left(-2),int(id.right(1)))
	else:call("zz_"+id)
	finish()
	var shut_:=piece.get_node_or_null("Asleep") # awake, unless the garden says otherwise
	if shut_:shut_.hide()
	for m in piece.find_children("*","MeshInstance3D",true,false):m.layers=1
	return piece

# --- faces: one asleep, one awake ----------------------------------------------------
func shut(p:Vector3,s:float,ink:=INK)->void:
	for k in [-1.,1.]:
		cord(c(ink,"Shiny"),smooth([p+v3(k*.42,.03,-.03)*s,p+v3(k*.30,-.05,.02)*s,p+v3(k*.18,.03,.02)*s]),.021*s)
		for l in 2:rod(ink,p+v3(k*(.37-.11*l),-.03,0)*s,p+v3(k*(.42-.10*l),-.10,.01)*s,.010*s,"Shiny")
		blob("#F79AA8",p+v3(k*.50,-.16,-.02)*s,v3(.19,.11,.06)*s)
	blob(ink,p+v3(0,-.17,.02)*s,v3(.085,.10,.04)*s,"Shiny")
	blob("#F58FA0",p+v3(0,-.185,.035)*s,v3(.05,.05,.03)*s)
func mood(p:Vector3,s:float,ink:=INK)->void:
	on("Asleep")
	shut(p,s,ink)
	on("Awake")
	smile(p,s,ink)
	on("Stand")
func grass(n:int,r:float,hex:="#8CC474")->void:
	round_(n,r,0.,func(i,p,a):put(X(p,v3(-14+6*(i%3),a),.75+.2*(i%3)),func():leaf(c(hex if i%2 else tone(hex,-.12),"Satin"),X(V),.20)))
func bud(hex:String,p:Vector3,s:float)->void:
	for k in 5:put(X(p,v3(0,72.*k),s),func():petal(c(hex,"Satin"),X(v3(0,0,.05),v3(-8,0)),.16,.26,.3,.4))

# --- the garden ------------------------------------------------------------------------
func f_garden()->void:
	# A winding path of flat stones, moss between them, and a stream of bluebells.
	var path:=smooth([v3(-.9,0,5.2),v3(-.2,0,3.4),v3(1.2,0,2.4),v3(.9,0,.9),v3(-.9,0,-.3),v3(.1,0,-2.),v3(2.4,0,-2.35),v3(5.6,0,-2.2)],6)
	for i in path.size():
		slab_(["#F3E6D2","#E8D6C4","#EFE0E2"][i%3],["scallop","round","square"][i%3],path[i]+v3([-.12,.13,.0][i%3],0),Vector2(.52,.42)*(1.+.12*(i%2)),.03,"Satin",i*37.)
		if i%2:blob("#9CCB84",path[i]+v3(.34,.01,.12),v3(.20,.07,.16),"Fluff")
	var k:=0
	for p in [[-5.2,-1.6],[-1.5,2.9],[1.5,-.3],[2.1,3.2],[1.9,-4.1],[5.9,-.3],[-3.5,-1.0],[.6,4.2],[-1.9,-.5],[3.9,1.4],[-5.3,4.6],[1.9,1.6]]:
		for j in 5:
			var at_:=v3(p[0]+sin(j*2.4)*.30,0,p[1]+cos(j*2.4)*.26)
			if k%2:daisy(c(["#FFFFFF","#F7B8D8","#C9A2E8"][j%3],"Satin"),c("#FFD35C","Fluff"),up(at_+v3(0,.10+.03*(j%3)),j*20.),.15)
			else:
				rod("#7DB668",at_,at_+v3(.02,.16),.008)
				put(X(at_+v3(.02,.15),v3(160,j*60.),.5),func():lathe("#8FA6F0",[0,0,.07,.02,.10,.12,.13,.17,.11,.16],"Satin",5,.12))
			leaf(c("#8CC474","Satin"),X(at_,v3(-40,j*72.)),.13)
		k+=1
	# Lamps that are poppies, and a ring of pillows for whoever stays.
	for p in [[-.5,4.7],[2.3,-2.3],[-5.7,-2.1],[6.0,-3.0]]:
		var at_:=v3(p[0],0,p[1])
		cord(c("#6FAE62","Satin"),smooth([at_,at_+v3(.10,.7),at_+v3(.02,1.3),at_+v3(.22,1.55)]),.028)
		put(X(at_+v3(.26,1.52),v3(150,0)),func():lathe("#F58F8F",[0,0,.13,.03,.19,.15,.23,.24,.20,.23],"Satin",6,.10))
		blob("#FFF0A8",at_+v3(.26,1.42),v3(.14,.14,.14),"Glow")
		leaf(c("#8CC474","Satin"),X(at_+v3(.06,.5),v3(-35,90)),.26)
	for i in 3:pillow(["#F7B8D8","#C9C2F2","#FFE39A"][i],v3(-1.95+.62*i,.09,3.05+.35*(i%2)),v3(.52,.16,.46),["heart","scallop","cloud"][i])

func fr_yawn()->void: # the tree in the middle of it all
	lathe("#A9805E",[1.25,0,1.02,.10,.80,.45,.72,1.1,.74,1.7,.66,2.3,.40,2.5],"Soft",9,.06)
	for i in 7:
		var a:=TAU*i/7.
		cord(c("#98704F"),smooth([v3(sin(a)*.72,.55,cos(a)*.72),v3(sin(a)*1.02,.14,cos(a)*.95),v3(sin(a+.2)*1.42,.03,cos(a+.2)*1.12)]),[.20,.15,.05])
	for l in 9:
		var at_:Vector3=[v3(0,3.3),v3(-.95,2.9,.1),v3(.95,2.95,.1),v3(-.5,3.75,-.1),v3(.55,3.8,-.1),v3(0,2.75,.55),v3(-.62,3.2,.55),v3(.64,3.25,.52),v3(0,4.15,-.1)][l]
		blob(["#8CC68A","#A5D69A","#79B87C"][l%3],at_,v3(1.35,1.05,1.15)*(1.-.04*l),"Fluff")
	for l in 22:
		var a:=l*2.39996
		var at_:=v3(sin(a)*(1.15-.02*l),2.55+.075*l,.55+.45*cos(a))
		put(X(at_,v3(10,20*sin(a))),func():daisy(c(["#FFD3E2","#FFFFFF","#F7A8C4"][l%3],"Satin"),c("#FFD35C","Fluff"),X(V),.26,5))
	for s in [-1.,1.]: # eyebrows of moss, a knot-hole nose
		blob("#8CC474",v3(s*.33,1.72,.68),v3(.34,.11,.14),"Fluff",v3(0,0,-s*10))
	blob("#C79A72",v3(0,1.34,.76),v3(.24,.20,.20))
	blob("#F7D9B0",v3(0,.86,.70),v3(.46,.20,.16),"Fluff") # a beard of lichen
	cord(c("#98704F"),smooth([v3(.55,2.3,.2),v3(1.05,2.25,.5),v3(1.25,2.1,.6)]),[.10,.07,.04])
	rod("#FFF6DC",v3(1.2,2.1,.6),v3(1.2,1.72,.6),.010)
	put(X(v3(1.2,1.45,.6)),func(): # a birdhouse with a nightcap
		cube("#FFD9A0",V,.28)
		spire("#F28BA6",v3(0,.28),.25,.24,"Satin",8)
		blob(INK,v3(0,.15,.14),v3(.10,.10,.03)))
	on("Asleep")
	shut(v3(0,1.48,.72),1.05)
	put(X(v3(.32,4.45,-.05),v3(0,0,-20)),func():
		lathe("#8C8AD0",[.72,0,.74,.08,.46,.40,.22,.72,0,.86],"Satin",9,.03)
		cord(c("#FFFFFF","Fluff"),ring(.72,30),.10,true)
		cord(c("#8C8AD0","Satin"),smooth([v3(0,.8),v3(.3,.8),v3(.55,.45)]),[.10,.08,.05])
		blob("#FFFFFF",v3(.57,.36),Vector3.ONE*.26,"Fluff"))
	on("Awake")
	smile(v3(0,1.48,.74),1.05)
	round_(12,1.1,3.9,func(i,p,_a):emb("blossom",p+v3(0,.25*sin(i*2.)),.34,v3(0,rad_to_deg(atan2(p.x,p.z)))))
	emb("crown",v3(0,4.75,0),.66)

# --- nineteen friends ---------------------------------------------------------------------
func fr_pip()->void: # a dandelion clock
	grass(7,.26)
	cord(c("#8CC474","Satin"),smooth([V,v3(.06,.3),v3(-.02,.62)]),.035)
	for s in [-1.,1.]:put(X(v3(s*.05,.28),v3(-55,s*80)),func():leaf(c("#7DB668","Satin"),X(V),.30))
	blob("#FFF6DC",v3(-.02,.80),v3(.44,.42,.40),"Fluff")
	round_(12,.24,.80,func(i,p,_a):pass)
	for i in 12: # hours round the edge
		var a:=TAU*i/12.
		blob("#F2B84B" if i%3==0 else "#E8D6B0",v3(-.02+sin(a)*.185,.80+cos(a)*.175,.135),Vector3.ONE*(.040 if i%3==0 else .024),"Shiny")
	mood(v3(-.02,.80,.19),.27)
	on("Awake")
	for i in 46:
		var y:=1.-2.*(i+.5)/46.
		var d:=v3(sqrt(1.-y*y)*sin(i*2.4),y,sqrt(1.-y*y)*cos(i*2.4))
		if d.z>.55:continue
		rod("#FFFFFF",v3(-.02,.80)+d*.20,v3(-.02,.80)+d*.36,.005)
		blob("#FFFFFF",v3(-.02,.80)+d*.38,Vector3.ONE*.065,"Fluff")
	on("Asleep")
	for i in 7:put(X(v3(-.02,.62),v3(0,i*51.)),func():petal(c("#8CC474","Satin"),X(v3(0,0,.10),v3(28,0)),.13,.24,.3,.5))
func fr_tuggle()->void: # a snail with a teapot
	blob("#F2D3B0",v3(.02,.10,.06),v3(.86,.20,.34),"Satin")
	blob("#F2D3B0",v3(-.36,.24,.08),v3(.26,.38,.26),"Satin")
	put(X(v3(.10,.17,0)),func():
		lathe("#FFFFFF",[.16,0,.27,.05,.33,.20,.29,.36,.17,.44,0,.45],"Porcelain")
		lathe("#F28BA6",[.19,.42,.20,.46,.12,.52,0,.54],"Porcelain")
		blob("#F2B84B",v3(0,.57),Vector3.ONE*.08,"Gold")
		cord(c("#FFFFFF","Porcelain"),smooth([v3(.28,.14),v3(.42,.20),v3(.48,.38)]),[.07,.05,.035])
		cord(c("#F28BA6","Porcelain"),smooth([v3(-.26,.34),v3(-.44,.34),v3(-.44,.12),v3(-.27,.10)]),.03)
		for i in 6:emb(["cherries","leaf","rose"][i%3] if i%3!=1 else "heart",v3(-.20+.20*(i%3),.13+.15*(i/3),.305-.03*(i%3-1)*(i%3-1)),.13)
		for i in 9:blob("#F2B84B",v3(sin(i*.7)*.30,.37,cos(i*.7)*.28)*v3(.95,1,.95),Vector3.ONE*.025,"Gold"))
	mood(v3(-.36,.28,.21),.24)
	on("Awake")
	for s in [-1.,1.]:
		cord(c("#F2D3B0","Satin"),smooth([v3(-.36+s*.06,.40,.08),v3(-.38+s*.10,.54,.10),v3(-.38+s*.13,.62,.10)]),.022)
		blob("#FFFFFF",v3(-.38+s*.13,.65,.10),Vector3.ONE*.10,"Shiny")
		blob(INK,v3(-.38+s*.13,.65,.15),v3(.05,.06,.03),"Shiny")
	for k in 3:blob("#FFFFFF",v3(.60+.05*k,.64+.13*k),Vector3.ONE*(.10+.03*k),"Fluff")
	on("Asleep")
	put(X(v3(.10,.74),v3(0,0,14)),func():pillow("#C9C2F2",V,v3(.34,.10,.26),"square"))
func fr_bloop()->void: # a frog in his milk tea
	lathe("#C98F62",[0,0,.44,0,.46,.03,.44,.05,0,.05],"Shiny",8,.03)
	for i in 9:blob("#4A2C38",v3(sin(i*.7+.3)*.36,.05,cos(i*.7+.3)*.34),Vector3.ONE*.09,"Shiny")
	lathe("#8CC474",[0,.06,.30,.06,.32,.09,0,.09],"Satin",7,.05)
	blob("#8ED08A",v3(0,.34),v3(.56,.48,.46),"Satin")
	blob("#FFF6DC",v3(0,.28,.10),v3(.40,.34,.32),"Satin")
	blob("#8ED08A",v3(0,.56,.02),v3(.58,.34,.42),"Satin")
	for s in [-1.,1.]:
		blob("#8ED08A",v3(s*.17,.72,.02),Vector3.ONE*.18,"Satin")
		blob("#7ABF7C",v3(s*.27,.16,.10),v3(.24,.18,.34),"Satin")
		for t in 3:blob("#F7B8C8",v3(s*.27+(t-1)*.06,.09,.28),Vector3.ONE*.06,"Satin")
	blob("#F7E8B0",v3(-.12,.44,.20),v3(.05,.05,.02))
	on("Asleep")
	shut(v3(0,.60,.21),.44)
	blob("#BDE8F7",v3(.10,.55,.30),Vector3.ONE*.13,"Glass")
	on("Awake")
	smile(v3(0,.60,.215),.44)
	for s in [-1.,1.]:
		blob("#FFFFFF",v3(s*.17,.74,.08),v3(.13,.13,.09),"Shiny")
		blob(INK,v3(s*.17,.74,.125),v3(.07,.085,.03),"Shiny")
	rod("#F28BA6",v3(.34,.05,.16),v3(.40,.66,.10),.025,"Candy")
	emb("crown",v3(0,.90,.0),.24)
func fr_ding()->void: # three bells on one branch
	cord(c("#98704F"),smooth([v3(-.50,0),v3(-.46,.62),v3(-.20,.90),v3(.20,.92),v3(.48,.80)]),[.06,.05,.045,.04,.025])
	grass(5,.2,"#9CCB84")
	for k in 3:
		var at_:Vector3=[v3(-.22,.72),v3(.10,.80),v3(.38,.76)][k]
		var s_:float=[1.15,.90,.66][k]
		rod("#F2B84B",at_+v3(0,0),at_+v3(0,.12),.010,"Gold")
		put(X(at_,V,s_),func():
			lathe(["#8FA6F0","#F7A8C4","#FFD97A"][k],[0,0,.07,-.02,.13,-.10,.15,-.24,.21,-.33,.19,-.34],"Shiny",6,.06)
			cord(c("#FFFFFF","Pearl"),ring(.155,24).map(func(q):return v3(q.x,-.245,q.z)),.010,true))
	var faces:=func(go:Callable):
		for k in 3:go.call([v3(-.22,.52,.185),v3(.10,.645,.145),v3(.38,.645,.11)][k],[.24,.19,.14][k])
	on("Asleep")
	faces.call(func(p,s):shut(p,s))
	on("Awake")
	faces.call(func(p,s):smile(p,s))
	for k in 3:blob("#F2B84B",[v3(-.22,.30),v3(.10,.47),v3(.38,.52)][k],Vector3.ONE*[.09,.07,.05][k],"Gold")
	for k in 3:emb("note",v3(-.42+.42*k,1.10+.08*(k%2)),.15,v3(0,0,12-12*k))
func fr_puddle()->void: # mother duck in a shawl
	put(X(v3(0,.02)),func():lathe("#8FC9F0",[0,0,.50,0,.47,.02,0,.02],"Shiny",9,.05))
	blob("#FFF6E4",v3(0,.26,-.05),v3(.62,.46,.72),"Fluff")
	blob("#FFF6E4",v3(0,.48,-.34),v3(.20,.24,.24),"Fluff")
	blob("#FFF6E4",v3(0,.66,.16),v3(.40,.40,.38),"Fluff")
	for s in [-1.,1.]:blob("#F7E8CC",v3(s*.30,.30,-.06),v3(.13,.30,.46),"Fluff",v3(0,0,s*10))
	lathe("#C9A2E8",[.20,.44,.29,.40,.34,.30,.32,.29],"Velvet",12,.05)
	for i in 8:blob("#FFFFFF",v3(sin(i*.785)*.33,.295,cos(i*.785)*.33),Vector3.ONE*.05,"Pearl")
	emb("blossom",v3(0,.43,.30),.14)
	put(X(v3(0,.84,.13)),func(): # a straw hat with a rose
		lathe("#F2D58A",[0,.14,.13,.12,.16,.01,.28,-.01,.27,-.025],"Satin",14,.02)
		cord(c("#F28BA6","Satin"),ring(.16,24).map(func(q):return q+v3(0,.03)),.018,true)
		rose(c("#F28BA6","Satin"),X(v3(.12,.07,.12),v3(-30,40)),.13))
	blob("#F7A34B",v3(0,.62,.38),v3(.17,.06,.16),"Shiny")
	blob("#E98F3A",v3(0,.585,.36),v3(.13,.04,.12),"Shiny")
	on("Asleep")
	for s in [-1.,1.]:
		cord(c(INK,"Shiny"),smooth([v3(s*.15,.71,.29),v3(s*.10,.685,.335),v3(s*.055,.71,.345)]),.009)
		blob("#F79AA8",v3(s*.155,.64,.30),v3(.07,.045,.03))
	on("Awake")
	for s in [-1.,1.]:
		blob(INK,v3(s*.10,.71,.33),v3(.05,.07,.03),"Shiny")
		blob("#FFFFFF",v3(s*.10+.01,.728,.345),Vector3.ONE*.02)
		blob("#F79AA8",v3(s*.155,.64,.30),v3(.07,.045,.03))
	for k in 3:
		put(X(v3(-.34+.30*k,.03,.46),v3(0,-20+20*k)),func():
			blob("#FFE07A",v3(0,.07),v3(.14,.13,.15),"Fluff")
			blob("#FFE07A",v3(0,.16,.02),Vector3.ONE*.12,"Fluff")
			blob("#F7A34B",v3(0,.15,.085),v3(.04,.02,.04))
			for s in [-1.,1.]:blob(INK,v3(s*.03,.175,.07),Vector3.ONE*.018,"Shiny"))
func fr_postie()->void: # a mailbox with wings
	lathe("#98704F",[.05,0,.045,.3,.05,.55],"Soft")
	grass(6,.16)
	emb("blossom",v3(.07,.20,.05),.13)
	put(X(v3(0,.56)),func():
		pad(c("#F0788C","Shiny"),"round",X(v3(0,.17,.0)),Vector2(.44,.44),.17,40,true)
		box("#F0788C",v3(0,.10,0),v3(.44,.24,.36),"Shiny")
		box("#FFF6E4",v3(0,.115,.19),v3(.37,.20,.02),"Satin")
		cord(c("#FFFFFF","Satin"),[v3(-.22,-.02,.17),v3(.22,-.02,.17)],.018)
		emb("letter",v3(0,-.00,.205),.13))
	mood(v3(0,.76,.205),.30)
	on("Asleep")
	for s in [-1.,1.]:put(X(v3(s*.20,.66,-.04),v3(0,0,-s*160)),func():
		for k in 3:blob("#FFFFFF",v3(s*(.03+.03*k),.10-.02*k),v3(.10,.24-.04*k,.05),"Fluff"))
	rod("#F2B84B",v3(.24,.62,.05),v3(.24,.50,.05),.014,"Gold")
	on("Awake")
	for s in [-1.,1.]:put(X(v3(s*.22,.76,-.04),v3(0,s*-18,-s*58)),func():
		for k in 4:blob("#FFFFFF",v3(s*.02*k,.19-.035*k),v3(.10,.38-.07*k,.05),"Fluff",v3(0,0,-s*14*k)))
	rod("#F2B84B",v3(.24,.66,.05),v3(.24,.94,.05),.014,"Gold")
	pad(c("#FFD35C","Satin"),"heart",X(v3(.30,.92,.05)),Vector2(.15,.14),.03,30,true)
	for k in 2:emb("letter",v3(-.14+.26*k,1.10+.05*k,0),.17,v3(0,0,18-36*k))
func fr_crumb()->void: # a toadstool bakery
	lathe("#FFF3DC",[.30,0,.33,.06,.27,.34,.24,.56],"Soft",7,.03)
	put(X(v3(0,.52)),func():
		lathe("#E9616F",[0,.44,.20,.40,.40,.24,.47,.05,.43,.0,.22,.03],"Satin")
		lathe("#FFE3D0",[.43,.01,.24,.04,.20,.03],"Satin",26,.05)
		for i in 9:
			var a:=i*2.4
			var r:float=[.12,.28,.38][i%3]
			blob("#FFF9F0",v3(sin(a)*r,.42-.30*r*r*6.*.5-.02,cos(a)*r),v3(.13,.07,.13)*(1.-.15*(i%3))))
	rod("#B97A5A",v3(.20,.84,-.10),v3(.20,1.06,-.10),.055) # chimney
	cord(c("#FFF3DC"),ring(.055,16).map(func(q):return q+v3(.20,1.06,-.10)),.018,true)
	pad(c("#B97A5A","Satin"),"round",X(v3(0,.17,.285)),Vector2(.27,.27),.05)
	for s in [-1.,1.]:emb("bun",v3(s*.24,.06,.26),.14,v3(0,s*35))
	mood(v3(0,.425,.245),.26)
	on("Asleep")
	pad(c("#8A5636","Satin"),"round",X(v3(0,.165,.31)),Vector2(.19,.19),.03)
	emb("crescent",v3(0,.165,.335),.10)
	on("Awake")
	pad(c("#FFB347","Glow"),"round",X(v3(0,.165,.31)),Vector2(.19,.19),.02)
	blob("#E0A25E",v3(0,.14,.335),v3(.12,.08,.06),"Satin")
	for k in 3:blob("#FFFFFF",v3(.20+.04*sin(k*2.),1.16+.13*k,-.10),Vector3.ONE*(.10+.035*k),"Fluff")
	for k in 3:blob("#E0A25E",v3(-.16+.16*k,.05+.05*(k%2),.46),v3(.16,.10,.13),"Shiny")
func fr_drizzle()->void: # a watering can who is an elephant
	lathe("#8FC0F5",[0,0,.28,0,.31,.05,.29,.40,.25,.47,.0,.47],"Shiny")
	for k in 2:cord(c("#FFFFFF","Shiny"),ring(.305-.02*k,30).map(func(q):return q+v3(0,.07+.34*k)),.014,true)
	for i in 5:emb("daisy" if i%2 else "blossom",v3(sin(-1.1+.55*i)*.30,.13,cos(-1.1+.55*i)*.30),.11,v3(0,rad_to_deg(-1.1+.55*i)))
	cord(c("#7AAEE8","Shiny"),smooth([v3(0,.42,-.20),v3(0,.78,-.24),v3(0,.80,.02),v3(0,.50,.10)]),.030) # handle
	for s in [-1.,1.]:put(X(v3(s*.27,.34,.02),v3(0,s*-25)),func():
		pad(c("#A9D0F8","Satin"),"round",X(v3(s*.13,0)),Vector2(.32,.36),.06,30,true)
		pad(c("#F7C6D8","Satin"),"round",X(v3(s*.13,0,.025)),Vector2(.20,.24),.03))
	for s in [-1.,1.]:for z in [-1.,1.]:blob("#7AAEE8",v3(s*.17,.03,z*.16),v3(.15,.10,.15),"Shiny")
	on("Asleep")
	shut(v3(0,.32,.285),.34)
	cord(c("#8FC0F5","Shiny"),smooth([v3(0,.24,.27),v3(0,.17,.40),v3(.03,.06,.46)]),[.075,.06,.055])
	put(X(v3(.03,.05,.47),v3(120,0)),func():lathe("#7AAEE8",[0,.05,.09,.05,.05,0],"Shiny"))
	on("Awake")
	for k in [-1.,1.]:
		blob(INK,v3(k*.12,.34,.275),v3(.05,.07,.03),"Shiny")
		blob("#FFFFFF",v3(k*.12+.01,.36,.29),Vector3.ONE*.02)
		blob("#F79AA8",v3(k*.19,.27,.25),v3(.07,.05,.03))
	cord(c("#8FC0F5","Shiny"),smooth([v3(0,.24,.27),v3(0,.28,.44),v3(0,.52,.54),v3(0,.64,.50)]),[.075,.062,.055])
	put(X(v3(0,.66,.50),v3(-15,0)),func():
		lathe("#7AAEE8",[.045,-.02,.11,.05,0,.06],"Shiny")
		for i in 7:
			cord(c(SWEETS[i%6],"Glass"),smooth([v3(0,.06),v3(sin(i*.9)*.13,.22,cos(i*.9)*.13),v3(sin(i*.9)*.24,.16,cos(i*.9)*.24)]),.012)
			blob("#BDE8F7",v3(sin(i*.9)*.25,.12,cos(i*.9)*.25),Vector3.ONE*.045,"Shiny"))
func fr_sunny()->void: # a sunflower
	grass(6,.18)
	cord(c("#7DB668","Satin"),smooth([V,v3(.05,.35),v3(0,.66)]),.05)
	for s in [-1.,1.]:put(X(v3(.03,.28),v3(-50,s*80)),func():leaf(c("#8CC474","Satin"),X(V),.40))
	on("Asleep")
	put(X(v3(0,.68,.06),v3(38,0)),func():
		for k in 14:put(X(V,v3(0,0,k*25.7)),func():petal(c("#F7C64B" if k%2 else "#FFD97A","Satin"),X(v3(0,.17,.02),v3(48,0)),.13,.22,.3,.5))
		blob("#9A6240",V,v3(.40,.40,.15),"Fluff")
		shut(v3(0,.02,.085),.36))
	on("Awake")
	put(X(v3(0,.84,.06),v3(-6,0)),func():
		for l in 2:for k in 15:put(X(v3(0,0,-.03*l),v3(0,0,k*24.+12.*l)),func():petal(c(["#FFD14E","#F7B733"][l],"Satin"),X(v3(0,.17),v3(6+10*l,0)),.14,.27,.25,.5))
		blob("#9A6240",V,v3(.42,.42,.17),"Fluff")
		for i in 26:
			var a:=i*2.4
			var r:=.165+.03*(i%2)
			blob("#7A4A30",v3(sin(a)*r,cos(a)*r,.055),Vector3.ONE*.03,"Satin")
		smile(v3(0,.01,.095),.36))
func fr_woolly()->void: # a hedge, and a sheep
	for s in [-1.,1.]:for z in [-1.,1.]:tube("#6A4A3C",v3(s*.22,0,z*.13),.045,.20)
	blob("#8CC474",v3(0,.42,-.02),v3(.78,.56,.56),"Fluff")
	for i in 30:
		var y:=1.-2.*(i+.5)/30.
		var d:=v3(sqrt(1.-y*y)*sin(i*2.4),y,sqrt(1.-y*y)*cos(i*2.4))
		blob(["#9CCF80","#7DB668","#A9D98C"][i%3],v3(0,.42,-.02)+d*v3(.38,.27,.27),Vector3.ONE*(.19+.03*(i%3)),"Fluff")
		if i%3==0 and y>-.4:daisy(c(["#FFFFFF","#F7B8D8"][i%2],"Satin"),c("#FFD35C","Fluff"),X(v3(0,.42,-.02)+d*v3(.50,.38,.38),v3(-rad_to_deg(asin(y)),rad_to_deg(atan2(d.x,d.z)))),.12)
	blob("#FFF3E0",v3(0,.50,.34),v3(.34,.34,.26),"Satin")
	blob("#A9D98C",v3(0,.68,.30),v3(.32,.17,.24),"Fluff")
	for s in [-1.,1.]:blob("#FFE0CC",v3(s*.23,.55,.28),v3(.17,.08,.10),"Satin",v3(0,0,-s*20))
	mood(v3(0,.50,.465),.25)
	on("Awake")
	for k in 3:put(X([v3(-.28,.82,0),v3(.26,.84,-.05),v3(0,.86,.20)][k],v3(0,-30+30*k)),func():
		blob(["#F28B7A","#8FC0F5","#FFD35C"][k],V,v3(.13,.13,.16),"Fluff")
		blob(["#F28B7A","#8FC0F5","#FFD35C"][k],v3(0,.07,.05),Vector3.ONE*.10,"Fluff")
		blob("#F7A34B",v3(0,.07,.11),v3(.025,.02,.04))
		for s in [-1.,1.]:blob(INK,v3(s*.03,.085,.09),Vector3.ONE*.016,"Shiny"))
	on("Asleep")
	blob("#A9D98C",v3(.16,.90,.06),v3(.22,.07,.16),"Fluff")
func fr_whirly()->void: # a pinwheel who is a bird
	rod("#FFFFFF",V,v3(0,.66),.022,"Shiny")
	for i in 6:cord(c("#F28BA6","Candy"),smooth([v3(.024,.06+.1*i,0),v3(0,.09+.1*i,.024),v3(-.024,.12+.1*i,0)]),.010)
	grass(5,.13)
	blob("#8FD0E8",v3(0,.74),v3(.34,.32,.28),"Satin")
	blob("#FFFFFF",v3(0,.69,.05),v3(.22,.20,.22),"Satin")
	blob("#F7A34B",v3(0,.745,.155),v3(.06,.05,.07),"Shiny")
	mood(v3(0,.77,.125),.24)
	on("Asleep")
	for k in 4:put(X(v3(0,.72,-.12),v3(0,0,150+20*k)),func():petal(c(SWEETS[k],"Satin"),X(V),.14,.40,.15,.5))
	on("Awake")
	for k in 8:put(X(v3(0,.76,-.12),v3(0,0,45.*k)),func():
		petal(c(SWEETS[k%6],"Satin"),X(v3(0,.06),v3(-16,22)),.19,.36,.35,.5)
		blob("#FFFFFF",v3(.02,.36,.02),Vector3.ONE*.035,"Pearl"))
	for s in [-1.,1.]:put(X(v3(s*.16,.74),v3(0,0,-s*70)),func():petal(c("#6FBAD8","Satin"),X(V),.12,.20,.3,.4))
func fr_fiddle()->void: # a cricket in a waistcoat
	for i in 3:put(X(v3(0,.0+.0*i,0),v3(0,120*i)),func():blob("#C79A72",v3(0,.08,.15),v3(.26,.16,.24),"Soft")) # a stump of roots
	lathe("#C79A72",[.20,0,.22,.20,0,.21],"Soft",9,.04)
	blob("#8ED08A",v3(0,.38),v3(.26,.38,.24),"Satin")
	blob("#8A5FB0",v3(0,.36,.01),v3(.275,.28,.25),"Velvet")
	for k in 3:blob("#F2B84B",v3(0,.28+.07*k,.135),Vector3.ONE*.03,"Gold")
	bow(c("#F28BA6","Satin"),X(v3(0,.50,.13)),.16)
	blob("#9CDA96",v3(0,.68),v3(.36,.32,.30),"Satin")
	for s in [-1.,1.]:
		cord(c("#6FAE62","Satin"),smooth([v3(s*.07,.82),v3(s*.14,1.0,.02),v3(s*.28,1.04,.04)]),.012)
		blob("#FFD35C",v3(s*.28,1.04,.04),Vector3.ONE*.045)
		cord(c("#7ABF7C","Satin"),smooth([v3(s*.10,.28),v3(s*.28,.46,-.02),v3(s*.24,.16,.10)]),.028)
		blob("#4A2C38",v3(s*.24,.14,.13),v3(.08,.06,.13),"Shiny")
	put(X(v3(0,.80),v3(0,0,-8)),func():
		lathe("#4A3A6A",[.16,0,.15,.01,.10,.02,.095,.16,0,.165],"Velvet")
		cord(c("#F28BA6","Satin"),ring(.10,20).map(func(q):return q+v3(0,.035)),.012,true))
	mood(v3(0,.69,.145),.28)
	var fiddle_:=func(x:Transform3D):put(x,func():
		blob("#B8683C",v3(0,-.05),v3(.15,.14,.05),"Shiny")
		blob("#B8683C",v3(0,.05),v3(.12,.11,.05),"Shiny")
		rod("#5A3440",v3(0,.06,.02),v3(0,.24,.02),.012)
		for k in [-1.,0.,1.]:rod("#FFF6DC",v3(k*.008,-.08,.03),v3(k*.008,.22,.035),.0025))
	on("Asleep")
	fiddle_.call(X(v3(.30,.12,.16),v3(-20,0,30)))
	on("Awake")
	fiddle_.call(X(v3(-.20,.50,.16),v3(-10,10,60)))
	rod("#FFF6DC",v3(-.34,.62,.24),v3(.06,.42,.26),.008)
func fr_patch()->void: # a pumpkin who is nearly a balloon
	for k in 9:
		var a:=TAU*k/9.
		blob(["#F59A4B","#F7AE62","#EE8A3A"][k%3],v3(sin(a)*.20,.36,cos(a)*.20),v3(.36,.60,.36),"Satin")
	lathe("#7DA85C",[.07,0,.05,.10,.035,.16,0,.17],"Soft",5,.1)
	put(X(v3(0,.64)),func():
		lathe("#7DA85C",[.09,0,.045,.07,.04,.15,0,.16],"Soft",5,.1)
		cord(c("#7DA85C","Satin"),smooth([v3(.05,.03),v3(.18,.12),v3(.15,.22),v3(.24,.20)]),.012)
		leaf(c("#8CC474","Satin"),X(v3(-.05,.02),v3(-60,-70)),.22))
	for k in 3:put(X([v3(-.27,.24,.27),v3(.29,.48,.25),v3(.16,.15,.345)][k],v3(0,[-45,48,24][k],[10,-12,6][k])),func():
		pad(c(["#8FC0F5","#F7B8D8","#FFE39A"][k],"Satin"),"square",X(V),Vector2(.15,.15),.03)
		for j in 4:rod("#FFFFFF",v3(-.055+.037*j,.066,.022),v3(-.055+.037*j,.086,.010),.005))
	mood(v3(0,.38,.375),.40)
	on("Awake")
	for k in 3:
		cord(c("#FFFFFF"),smooth([v3(0,.76),v3(-.12+.12*k,.95),v3(-.24+.24*k,1.10)]),.006)
		blob(["#F28BA6","#FFD35C","#8FC0F5"][k],v3(-.25+.25*k,1.24+.07*(k%2)),v3(.23,.28,.23),"Shiny")
		blob("#FFFFFF",v3(-.29+.25*k,1.31+.07*(k%2),.085),v3(.05,.07,.02))
	on("Asleep")
	for k in 3:blob(["#F28BA6","#FFD35C","#8FC0F5"][k],v3(-.30+.28*k,.03,.44+.03*(k%2)),v3(.16,.04,.12),"Shiny")
func fr_steep()->void: # a robin in a cup
	lathe("#FFFFFF",[0,.0,.30,.0,.42,.05,.41,.065,.28,.03,0,.03],"Porcelain")
	put(X(v3(0,.03)),func():
		lathe("#FFFFFF",[.14,0,.17,.03,.30,.15,.36,.36,.345,.37,.29,.18,0,.10],"Porcelain")
		cord(c("#F2B84B","Gold"),ring(.355,36).map(func(q):return q+v3(0,.365)),.010,true)
		cord(c("#FFFFFF","Porcelain"),smooth([v3(.33,.30),v3(.50,.30),v3(.48,.12),v3(.28,.12)]),.030)
		for i in 7:emb("berry" if false else ("strawberry" if i%2 else "leaf") if false else ("strawberry" if i%2 else "blossom"),v3(sin(-1.2+.4*i)*.325,.22,cos(-1.2+.4*i)*.325),.12,v3(-12,rad_to_deg(-1.2+.4*i))))
	blob("#B98A68",v3(0,.46),v3(.50,.42,.46),"Fluff")
	blob("#F2705A",v3(0,.42,.06),v3(.42,.34,.40),"Fluff")
	blob("#B98A68",v3(0,.66,.02),v3(.38,.32,.34),"Fluff")
	blob("#FFF3E0",v3(0,.63,.07),v3(.31,.23,.27),"Fluff")
	blob("#F2B84B",v3(0,.64,.215),v3(.05,.045,.07),"Shiny")
	for s in [-1.,1.]:blob("#A67858",v3(s*.25,.48),v3(.10,.28,.30),"Fluff",v3(0,0,s*14))
	mood(v3(0,.67,.195),.26)
	on("Asleep")
	pad(c("#FFFFFF","Fluff"),"cloud",up(v3(0,.80,.02)),Vector2(.38,.34),.08)
	for k in 5:blob("#FFFFFF",v3(sin(k*1.3)*.32,.40,cos(k*1.3)*.30),v3(.15,.07,.13),"Fluff")
	on("Awake")
	put(X(v3(.02,.80),v3(0,0,-10)),func():
		lathe("#8FC0F5",[.17,0,.18,.05,.10,.16,0,.19],"Fluff",12,.05)
		blob("#FFFFFF",v3(0,.20),Vector3.ONE*.09,"Fluff"))
	for k in 2:blob("#E0A25E",v3(-.30+.06*k,.08+.03*k,.24),v3(.15,.035,.15),"Satin")
	for k in 3:blob("#FFFFFF",v3(-.30+.04*k,.52+.12*k,.20),Vector3.ONE*(.05+.02*k),"Fluff")
func fr_glimmy()->void: # a little lantern on a crook
	cord(c("#98704F"),smooth([V,v3(.03,.6),v3(0,1.02),v3(.16,1.16),v3(.28,1.04)]),.035)
	grass(6,.15)
	put(X(v3(.28,.56)),func():
		rod("#F2B84B",v3(0,.40),v3(0,.48),.010,"Gold")
		lathe("#4A4B8C",[0,.44,.05,.42,.19,.33,.18,.31],"Satin",8,.03)
		lathe("#4A4B8C",[.17,.0,.19,-.03,.15,-.06,0,-.06],"Satin",8,.03)
		for i in 6:rod("#F2B84B",v3(sin(i*1.047)*.17,0,cos(i*1.047)*.17),v3(sin(i*1.047)*.17,.32,cos(i*1.047)*.17),.009,"Gold")
		emb("star",v3(0,.50),.10))
	on("Asleep")
	put(X(v3(.28,.56)),func():
		blob("#8C90B8",v3(0,.16),v3(.31,.33,.31),"Satin")
		shut(v3(0,.17,.155),.28,"#3A3A5A"))
	on("Awake")
	put(X(v3(.28,.56)),func():
		blob("#FFE58A",v3(0,.16),v3(.31,.33,.31),"Glow")
		smile(v3(0,.17,.158),.28)
		for i in 8:emb("star",v3(sin(i*.785)*.36,.17+cos(i*.785)*.34,0),.07))
func fr_splosh()->void: # a whale who is a fountain
	lathe("#F3E6D2",[0,0,.60,0,.64,.05,.60,.16,.55,.17,.53,.08,0,.07],"Satin",10,.03)
	lathe("#8FD0E8",[0,.13,.54,.13,.54,.11],"Shiny",8,.02)
	for i in 10:emb("shell" if i%2 else "starfish",v3(sin(i*.628)*.63,.09,cos(i*.628)*.63),.12,v3(0,i*36.))
	blob("#6FA8E0",v3(0,.36),v3(.78,.54,.66),"Satin")
	blob("#FFFFFF",v3(0,.28,.05),v3(.68,.38,.60),"Satin")
	for k in 4:cord(c("#DCE8F7","Satin"),smooth([v3(-.10+.07*k,.13,.33),v3(-.12+.08*k,.22,.345)]),.008)
	cord(c("#6FA8E0","Satin"),smooth([v3(0,.36,-.26),v3(0,.48,-.48),v3(0,.70,-.52)]),[.15,.10,.06])
	for s in [-1.,1.]:
		blob("#6FA8E0",v3(s*.13,.76,-.52),v3(.28,.10,.16),"Satin",v3(0,0,s*25))
		blob("#5A94D0",v3(s*.40,.26,.06),v3(.24,.08,.18),"Satin",v3(0,0,-s*25))
	mood(v3(0,.40,.315),.44)
	on("Asleep")
	blob("#BDE8F7",v3(0,.68),v3(.14,.10,.14),"Glass")
	on("Awake")
	for i in 9:
		var a:=TAU*i/9.
		cord(c("#CFF0FA","Glass"),smooth([v3(0,.60),v3(sin(a)*.10,.98,cos(a)*.10),v3(sin(a)*.30,.98,cos(a)*.30),v3(sin(a)*.38,.76,cos(a)*.38)]),[.03,.025,.02,.012])
		blob("#FFFFFF",v3(sin(a)*.38,.74,cos(a)*.38),Vector3.ONE*.05,"Shiny")
	emb("heart",v3(0,1.10),.18)
	emb("crown",v3(0,.66,.10),.20)
func fr_hayward()->void: # a scarecrow with friends
	rod("#98704F",V,v3(0,.9),.035)
	rod("#98704F",v3(-.44,.56),v3(.44,.56),.026)
	lathe("#6F9AD8",[.24,.22,.22,.24,.17,.42,.16,.58,.06,.64],"Satin",10,.04)
	for s in [-1.,1.]:
		rod("#F2D58A",v3(s*.14,.56),v3(s*.36,.56),.075,"Satin")
		for k in 5:rod("#E8C25A",v3(s*.36,.56),v3(s*.47,.50+.03*k,.03*(k%3-1)),.012)
	for k in 6:rod("#E8C25A",v3(sin(k*1.05)*.16,.24,cos(k*1.05)*.16),v3(sin(k*1.05)*.21,.08,cos(k*1.05)*.21),.014)
	pad(c("#F28BA6","Satin"),"heart",X(v3(-.07,.44,.165)),Vector2(.11,.10),.03)
	pad(c("#FFE39A","Satin"),"square",X(v3(.09,.34,.19),v3(0,0,12)),Vector2(.10,.10),.03)
	lathe("#F28B5A",[.17,.66,.20,.60,.13,.57],"Satin",9,.08)
	blob("#F7DDB0",v3(0,.80),v3(.40,.38,.36),"Satin")
	for s in [-1.,1.]:for k in 4:rod("#E8C25A",v3(s*.15,.90,.02),v3(s*(.24+.01*k),.72+.05*k,.04),.011)
	blob("#F28B5A",v3(0,.79,.19),v3(.05,.045,.07))
	mood(v3(0,.82,.17),.30)
	var hat:=func(x:Transform3D,hex:String,band:String):put(x,func():
		lathe(hex,[.28,0,.27,.015,.15,.03,.12,.15,.05,.22,0,.22],"Satin",11,.04)
		cord(c(band,"Satin"),ring(.15,22).map(func(q):return q+v3(0,.045)),.018,true)
		emb("daisy",v3(.07,.06,.14),.11))
	on("Asleep")
	for k in 3:hat.call(X(v3(.02*k,.93+.10*k),v3(12-6*k,0,6*k),1.-.12*k),["#C79A5A","#8A5FB0","#F28BA6"][k],["#E9616F","#FFD35C","#FFFFFF"][k])
	on("Awake")
	hat.call(X(v3(0,.96),v3(-6,0,-6)),"#C79A5A","#E9616F")
	for s in [-1.,1.]:put(X(v3(s*.34,.66,0),v3(0,-s*25)),func(): # his crows, in scarves
		blob("#4A4560",v3(0,.06),v3(.15,.16,.18),"Fluff")
		blob("#4A4560",v3(0,.18,.04),Vector3.ONE*.14,"Fluff")
		blob("#F7B84B",v3(0,.17,.13),v3(.04,.03,.07),"Shiny")
		for e in [-1.,1.]:
			blob("#FFFFFF",v3(e*.035,.20,.095),Vector3.ONE*.035,"Shiny")
			blob(INK,v3(e*.035,.20,.112),Vector3.ONE*.018,"Shiny")
		cord(c("#F28BA6" if s>0 else "#8FC0F5","Fluff"),ring(.06,16).map(func(q):return q+v3(0,.115,.02)),.020,true))
func fr_flip()->void: # a sloth under a swing
	for s in [-1.,1.]:
		cord(c("#98704F"),smooth([v3(s*.50,0),v3(s*.46,.6),v3(s*.40,1.16)]),[.05,.045,.04])
		leaf(c("#8CC474","Satin"),X(v3(s*.46,.5,.03),v3(-30,s*60)),.18)
	rod("#98704F",v3(-.50,1.14),v3(.50,1.14),.045)
	for k in 5:daisy(c(["#FFFFFF","#F7B8D8"][k%2],"Satin"),c("#FFD35C","Fluff"),X(v3(-.36+.18*k,1.19,.04),v3(-20,0)),.13)
	blob("#B99A7C",v3(.06,.80,-.02),v3(.56,.34,.34),"Fluff")
	blob("#E8D2B4",v3(.06,.86,.03),v3(.42,.22,.28),"Fluff")
	for k in 4:
		var x_:float=[-.14,.02,.18,.32][k]
		cord(c("#B99A7C","Fluff"),smooth([v3(x_,.86,.06*(k%2)),v3(x_+.01,1.02,.05),v3(x_,1.16,.05)]),.05)
		for t in 3:blob("#FFF6DC",v3(x_-.025+.025*t,1.18,.085),v3(.018,.05,.03),"Shiny")
	put(X(v3(-.30,.70,.06),v3(0,0,180)),func(): # upside down, so the smile is too
		blob("#B99A7C",V,v3(.36,.34,.30),"Fluff")
		blob("#F2E2C8",v3(0,-.01,.07),v3(.29,.25,.20),"Satin")
		for s in [-1.,1.]:blob("#8A6A50",v3(s*.075,.02,.145),v3(.11,.07,.05),"Satin",v3(0,0,-s*22))
		blob("#5A3440",v3(0,-.025,.175),v3(.055,.035,.03),"Shiny"))
	on("Asleep")
	put(X(v3(-.30,.70,.06),v3(0,0,180)),func():shut(v3(0,.02,.172),.24,"#FFF6DC"))
	on("Awake")
	put(X(v3(-.30,.70,.06),v3(0,0,180)),func():
		smile(v3(0,.02,.172),.25)
		emb("blossom",v3(.13,.14,.08),.13))
	cord(c("#F28BA6","Satin"),smooth([v3(-.44,.84,.02),v3(-.30,.90,.18),v3(-.16,.84,.05)]),.022)
func fr_nimbus()->void: # a cloud on a string
	for s in [-1.,1.]:
		tube("#F3E6D2",v3(s*.26,0,-.05),.035,.34)
		spire("#F3E6D2",v3(s*.26,.34,-.05),.045,.09)
	for k in 2:rod("#F3E6D2",v3(-.36,.12+.14*k,-.05),v3(.36,.12+.14*k,-.05),.022)
	emb("blossom",v3(-.10,.20,-.02),.14)
	cord(c("#F28BA6","Satin"),smooth([v3(.26,.30,0),v3(.34,.44,.05),v3(.10,.52,.03),v3(.05,.66)]),.010)
	bow(c("#F28BA6","Satin"),X(v3(.26,.30,.0)),.13)
	for k in 7:blob(["#FFFFFF","#EAF1FB","#DCE6F7"][k%3],v3(0,.86)+[v3(0,.02),v3(-.24,-.04),v3(.24,-.04),v3(-.12,.13,-.02),v3(.13,.11,-.02),v3(-.10,-.09,.06),v3(.12,-.09,.06)][k],[v3(.44,.36,.34),v3(.28,.24,.26),v3(.28,.24,.26),v3(.28,.26,.26),v3(.26,.24,.26),v3(.26,.18,.24),v3(.26,.18,.24)][k],"Fluff")
	mood(v3(0,.86,.19),.34)
	on("Asleep")
	for k in 3:pad(c("#8FC9F0","Shiny"),"drop",X(v3(-.16+.16*k,.62-.05*(k%2),.05)),Vector2(.06,.09),.04,24,true)
	on("Awake")
	for k in 5:cord(c(SWEETS[k],"Satin"),range(13).map(func(i):return v3(.02-cos(PI*i/12.)*(.40-.04*k),.92+sin(PI*i/12.)*(.42-.04*k),-.16)),.022)

# --- what they lost ------------------------------------------------------------------------
func lost_minute()->void: # a seed with a clock on it
	lathe("#FFF6DC",[0,-.02,.10,-.02,.10,.02,0,.02],"Satin")
	put(X(v3(0,.0,.0)),func():
		pad(c("#FFF6DC","Satin"),"round",X(v3(0,.10)),Vector2(.17,.17),.05,30,true)
		for s in [-1.,1.]:
			rod(INK,v3(0,.10,s*.055),v3(0,.15,s*.05),.006)
			rod(INK,v3(0,.10,s*.055),v3(.035,.10,s*.055),.006)
		for k in 9:
			rod("#FFFFFF",v3(0,.19),v3(sin(k*.7)*.09,.30,cos(k*.7)*.09),.004)
			blob("#FFFFFF",v3(sin(k*.7)*.09,.31,cos(k*.7)*.09),Vector3.ONE*.05,"Fluff"))
func lost_leaf()->void:
	for k in 3:put(X(v3(0,.04),v3(-20,120*k)),func():leaf(c(["#6FAE62","#8CC474","#A9D98C"][k],"Satin"),X(V),.24))
	blob("#F2B84B",v3(0,.06),Vector3.ONE*.05,"Gold")
func lost_pearl()->void:
	blob("#4A2C38",v3(0,.11),Vector3.ONE*.22,"Shiny")
	smile(v3(0,.12,.10),.14,"#FFF6DC")
func lost_clapper()->void:
	rod("#F2B84B",v3(0,.10),v3(0,.30),.018,"Gold")
	blob("#F2B84B",v3(0,.08),Vector3.ONE*.15,"Gold")
	bow(c("#F28BA6","Satin"),X(v3(0,.28,.02)),.18)
func lost_feather()->void:
	rod("#F7D9B0",v3(0,0),v3(.03,.32),.008)
	for k in 7:for s in [-1.,1.]:put(X(v3(.004*k,.06+.035*k),v3(0,0,-s*(58-4*k))),func():petal(c("#FFFFFF" if k%2 else "#FFF0CC","Fluff"),X(V),.05,.13-.008*k,.1,.4))
func lost_letter()->void:put(X(v3(0,.13),v3(-12,0)),func():
	box("#FFF6E4",V,v3(.30,.20,.025),"Satin")
	cord(c("#E8CDB0","Satin"),[v3(-.145,.09,.016),v3(0,-.01,.018),v3(.145,.09,.016)],.008)
	pad(c("#F0788C","Shiny"),"heart",X(v3(0,-.01,.02)),Vector2(.08,.075),.03))
func lost_bun()->void:
	blob("#E0A25E",v3(0,.08),v3(.26,.17,.24),"Shiny")
	blob("#FFF6E4",v3(0,.145),v3(.17,.05,.15),"Shiny")
	blob("#E9394F",v3(0,.18),Vector3.ONE*.05,"Shiny")
	smile(v3(0,.085,.11),.15)
func lost_drop()->void:
	pad(c("#8FD0F0","Glass"),"drop",X(v3(0,.15)),Vector2(.20,.28),.08,30,true)
	smile(v3(0,.105,.078),.085)
func lost_ray()->void:
	put(X(v3(0,.02),v3(0,0,12)),func():
		petal(c("#FFD14E","Satin"),X(V),.17,.32,.3,.5)
		petal(c("#F7B733","Satin"),X(v3(0,0,-.03),v3(0,180)),.17,.32,.3,.5))
	blob("#FFF0A8",v3(-.03,.14),Vector3.ONE*.07,"Glow")
func lost_wool()->void:
	for k in 7:blob(["#9CCF80","#7DB668","#A9D98C"][k%3],v3(sin(k*2.4)*.07,.08+.02*k,cos(k*2.4)*.07),Vector3.ONE*.13,"Fluff")
	daisy(c("#FFFFFF","Satin"),c("#FFD35C","Fluff"),X(v3(.05,.18,.09)),.11)
func lost_vane()->void:put(X(v3(0,.02),v3(0,0,-20)),func():
	for s in [0,180]:petal(c(["#F28BA6","#8FC0F5"][int(s>0)],"Satin"),X(v3(0,0,0),v3(-6,s)),.17,.32,.4,.5)
	blob("#FFFFFF",v3(0,.28,.02),Vector3.ONE*.05,"Pearl"))
func lost_note()->void:
	emb("note",v3(0,.16),.34)
func lost_patchwork()->void:put(X(v3(0,.14),v3(-10,0,8)),func():
	pad(c("#FFE39A","Satin"),"square",X(V),Vector2(.27,.27),.05,30,true)
	pad(c("#F28BA6","Satin"),"heart",X(v3(0,0,.03)),Vector2(.13,.12),.03)
	for k in 12:
		var a:=TAU*k/12.
		blob("#F2705A",v3(sin(a)*.105,cos(a)*.105,.03),v3(.03,.012,.012),"Soft",v3(0,0,-rad_to_deg(a))))
func lost_sugar()->void:
	cube("#FFFFFF",V,.17,20)
	blob("#FFFFFF",v3(.10,.03,.10),Vector3.ONE*.05)
	smile(v3(.032,.09,.085),.13)
func lost_spark()->void:
	blob("#FFF0A8",v3(0,.15),Vector3.ONE*.13,"Glow")
	for k in 4:emb("star",v3(sin(k*1.57)*.10,.15+cos(k*1.57)*.10),.10)
func lost_coin()->void:put(X(v3(0,.14),v3(0,15)),func():
	pad(c("#F2B84B","Gold"),"round",X(V),Vector2(.26,.26),.05,36,true)
	emb("whale",v3(0,0,.052),.17))
func lost_button()->void:put(X(v3(0,.13),v3(-12,0)),func():
	cord(c("#E9616F","Shiny"),rim(.105,30),.024,true)
	pad(c("#F28BA6","Shiny"),"round",X(V),Vector2(.20,.20),.04,30,true)
	for k in 4:blob("#7A2C44",v3([-.03,.03,-.03,.03][k],[-.03,-.03,.03,.03][k],.040),v3(.03,.03,.02)))
func lost_blossom()->void:
	emb("blossom",v3(0,.15),.32)
	rod("#98704F",V,v3(0,.10,-.02),.012)
func lost_fluff()->void:
	for k in 5:blob("#FFFFFF" if k%2 else "#EAF1FB",v3(-.10+.05*k,.10+.03*(k%2)),Vector3.ONE*(.13+.03*(k%3)),"Fluff")
	smile(v3(0,.11,.085),.14)
func lost_acorn()->void:
	lathe("#C98F4B",[0,0,.05,.03,.09,.10,.09,.17],"Shiny")
	lathe("#8A5636",[.10,.16,.11,.18,.06,.25,0,.26],"Soft",14,.03)
	rod("#8A5636",v3(0,.25),v3(.02,.31),.012)
	smile(v3(0,.12,.085),.14)

# --- dreams: what she rides -------------------------------------------------------------------
func zz_star()->void:
	pad(c("#FFE07A","Glow"),"star",X(V),Vector2(1,1),.14,50,true)
	smile(v3(0,-.02,.16),.42)
	on("Stand")
func zz_letter()->void:put(X(v3(0,0),V,3.2),func():
	put(X(v3(0,-.13)),func():lost_letter())
	for s in [-1.,1.]:put(X(v3(s*.15,.06,-.02),v3(0,0,-s*50)),func():
		for k in 3:blob("#FFFFFF",v3(0,.09-.02*k),v3(.06,.18-.04*k,.03),"Fluff",v3(0,0,-s*14*k))))
func zz_pillow()->void:
	pillow("#C9C2F2",v3(0,-.12),v3(1.15,.26,1.15),"square")
	for k in 9:emb("star" if k%2 else "crescent",v3(-.34+.34*(k%3),.025,-.34+.34*(k/3)),.16,v3(-80,0))
	for k in 4:
		var q:Vector3=v3([-.58,.58,-.58,.58][k],-.14,[-.58,-.58,.58,.58][k])
		blob("#F2B84B",q,Vector3.ONE*.09,"Gold")
		for j in 4:rod("#F7D58A",q,q+v3(sin(j*1.6)*.05,-.22,cos(j*1.6)*.05),.012)
	for s in [-1.,1.]:put(X(v3(s*.52,-.10,-.05),v3(0,0,-s*62)),func():
		for k in 4:blob("#FFFFFF",v3(0,.24-.04*k),v3(.16,.50-.09*k,.08),"Fluff",v3(0,0,-s*12*k)))
func zz_comet()->void:
	blob("#FFD97A",v3(0,-.28,.04),v3(.95,.60,.95),"Glow")
	for k in 7:emb("star",v3(sin(k*.9)*.47,-.26+.06*(k%2),cos(k*.9)*.47),.15,v3(0,k*51.5))
	smile(v3(0,-.26,.50),.34)
	on("Stand")
	for k in 7:cord(c(SWEETS[k%6],"Satin"),smooth([v3(-.27+.09*k,-.30,-.35),v3(-.34+.11*k,-.18+.06*(k%2),-.9),v3(-.42+.14*k,-.24,-1.35-.1*(k%3))]),[.07,.05,.01])
	blob("#F0788C",v3(.42,-.06,-.12),v3(.30,.34,.24),"Satin") # the mail bag
	emb("letter",v3(.45,-.04,.02),.20)
func zz_paperplane()->void:
	paper("#FFFBEF",[[v3(0,-.16,.95),v3(-.72,0,-.55)],[v3(0,-.16,.95),v3(-.10,-.02,-.55)]])
	paper("#FFFBEF",[[v3(0,-.16,.95),v3(.10,-.02,-.55)],[v3(0,-.16,.95),v3(.72,0,-.55)]])
	paper("#EADFC8",[[v3(0,-.16,.95),v3(-.10,-.02,-.55)],[v3(0,-.16,.95),v3(0,-.34,-.55)]])
	paper("#F3E8D2",[[v3(0,-.16,.95),v3(0,-.34,-.55)],[v3(0,-.16,.95),v3(.10,-.02,-.55)]])
	for s in [-1.,1.]:
		for k in 4:rod("#8FC0F5",v3(s*(.16+.10*k),.00,-.48),v3(s*(.08+.05*k),-.06,.20-.06*k),.006)
		emb("heart",v3(s*.38,.02,-.36),.17,v3(-85,0,0))
	for s in [-1.,1.]:cord(c("#F28BA6","Satin"),smooth([v3(s*.66,0,-.5),v3(s*.72,.06,-.9),v3(s*.62,-.04,-1.2)]),.018)
func zz_whale()->void:
	blob("#7AAEE8",v3(0,-.34),v3(1.15,.72,1.5),"Satin")
	blob("#FFFFFF",v3(0,-.43,.06),v3(1.02,.56,1.36),"Satin")
	cord(c("#7AAEE8","Satin"),smooth([v3(0,-.34,-.6),v3(0,-.22,-.95),v3(0,0,-1.12)]),[.22,.14,.08])
	for s in [-1.,1.]:
		blob("#7AAEE8",v3(s*.22,.05,-1.14),v3(.46,.12,.26),"Satin",v3(0,s*15,s*18))
		blob("#6A9ED8",v3(s*.62,-.40,.10),v3(.50,.12,.32),"Satin",v3(0,0,-s*22))
		emb("star",v3(s*.53,-.20,.25),.20,v3(0,s*70))
	smile(v3(0,-.30,.74),.55)
	on("Stand")
	pad(c("#F7B8D8","Velvet"),"scallop",up(v3(0,.0,-.05)),Vector2(.62,.58),.06)
	for k in 5:blob("#FFFFFF",v3(-.24+.12*k,-.02,.27),Vector3.ONE*.06,"Fluff")
func zz_donut()->void:
	cord(c("#E0A25E","Satin"),ring(.42,40).map(func(q):return q+v3(0,-.05)),.22,true)
	cord(c("#F7A8C4","Shiny"),ring(.42,40).map(func(q):return q+v3(0,.02)),.19,true,8,.8)
	for k in 26:
		var a:=k*2.4
		put(X(v3(sin(a)*(.42+.12*sin(k*1.7)),.19,cos(a)*(.42+.12*sin(k*1.7))),v3(90,k*47.)),func():blob(SWEETS[k%6],V,v3(.03,.09,.03),"Shiny"))
func zz_bubble()->void:
	blob("#CFEFFA",V,Vector3.ONE,"Glass")
	blob("#FFFFFF",v3(-.24,.28,.33),v3(.20,.13,.05),"Glass",v3(0,0,35))
	for k in 5:blob("#E8F8FF",v3(sin(k*1.3)*.58,-.28+.16*k,cos(k*1.3)*.2),Vector3.ONE*(.07+.03*(k%2)),"Glass")
func zz_pumpkin()->void:
	for k in 9:
		var a:=TAU*k/9.
		blob(["#F59A4B","#F7AE62","#EE8A3A"][k%3],v3(sin(a)*.28,-.30,cos(a)*.28),v3(.48,.72,.48),"Satin")
	smile(v3(0,-.28,.52),.48)
	on("Stand")
	pad(c("#8FC0F5","Satin"),"square",X(v3(.40,-.20,.34),v3(0,50,10)),Vector2(.20,.20),.04)
	for k in 4:
		cord(c("#FFFFFF"),smooth([v3(-.06+.04*k,.0,-.3),v3(-.3+.2*k,.9,-.34),v3(-.45+.3*k,1.5,-.36)]),.010)
		blob(SWEETS[k],v3(-.46+.31*k,1.72+.12*(k%2),-.36),v3(.38,.46,.38),"Shiny")
		blob("#FFFFFF",v3(-.53+.31*k,1.83+.12*(k%2),-.20),v3(.08,.11,.03))
func zz_parasol()->void: # held above, hangs below
	rod("#FFFFFF",v3(0,-.1,-.16),v3(0,1.25,-.16),.022,"Shiny")
	put(X(v3(0,1.02,-.16)),func():
		lathe("#F7B8D8",[0,.32,.22,.29,.46,.17,.60,0,.57,0,.42,.13,0,.26],"Satin",8,.07)
		for k in 8:blob("#FFFFFF",v3(sin(k*.785)*.60,-.01,cos(k*.785)*.60),Vector3.ONE*.07,"Pearl")
		for k in 8:emb("blossom",v3(sin(k*.785+.39)*.40,.225,cos(k*.785+.39)*.40),.18,v3(-58,rad_to_deg(k*.785+.39)))
		blob("#F2B84B",v3(0,.36),Vector3.ONE*.08,"Gold"))
	pad(c("#C9A2E8","Satin"),"cloud",up(v3(0,-.10)),Vector2(.7,.5),.14,40,true)

# --- what she holds, and what she flies through --------------------------------------------------
func zz_blanket()->void:
	var rows:=[]
	for i in 13:
		var line:=[]
		for j in 9:
			var x:=(i-6)/6.
			var z:=(j-4)/4.
			line.append(v3(x*.5,-.10+.10*(x*x)+.05*z*z+.008*sin(i*1.7+j),z*.26))
		rows.append(line)
	paper("#8C8AD0",rows)
	for k in 9:emb("star" if k%2 else "crescent",v3(-.40+.10*k,-.085+.10*pow((k-4)/5.,2.)+.012,.10-.20*(k%2)),.10,v3(-75,0))
	for s in [-1.,1.]:cord(c("#FFFFFF","Fluff"),range(13).map(func(i):return v3((i-6)/12.,-.10+.10*pow((i-6)/6.,2.)+.055,s*.265)),.020)
func zz_plate()->void:
	lathe("#FFFFFF",[0,-.03,.28,-.03,.46,.03,.48,.045,.45,.05,.28,.0,0,.0],"Porcelain")
	cord(c("#F2B84B","Gold"),ring(.465,40).map(func(q):return q+v3(0,.046)),.010,true)
	for k in 10:emb("daisy",v3(sin(k*.628)*.38,.035,cos(k*.628)*.38),.10,v3(-70,rad_to_deg(k*.628)))
func zz_teacup()->void:
	lathe("#FFFFFF",[0,-.24,.20,-.24,.24,-.20,.40,-.06,.48,.14,.46,.15,.38,-.04,0,-.14],"Porcelain")
	cord(c("#F2B84B","Gold"),ring(.47,40).map(func(q):return q+v3(0,.145)),.014,true)
	cord(c("#FFFFFF","Porcelain"),smooth([v3(.45,.08),v3(.66,.08),v3(.62,-.14),v3(.36,-.12)]),.035)
	for k in 7:emb("snowflake" if k%2 else "blossom",v3(sin(-1.2+.4*k)*.42,-.0,cos(-1.2+.4*k)*.42),.14,v3(-18,rad_to_deg(-1.2+.4*k)))
func zz_brolly()->void: # the wrong way up, to hold the song
	put(X(v3(0,-.02),v3(180,0)),func():
		lathe("#8FC0F5",[0,.26,.24,.23,.42,.12,.50,0,.47,0,.38,.10,0,.20],"Satin",8,.07)
		for k in 8:blob("#FFFFFF",v3(sin(k*.785)*.50,-.01,cos(k*.785)*.50),Vector3.ONE*.05,"Pearl"))
	rod("#F2B84B",v3(0,-.28),v3(0,-.50),.016,"Gold")
	for k in 6:emb("note",v3(sin(k*1.047)*.36,-.16,cos(k*1.047)*.36),.14,v3(20,rad_to_deg(k*1.047)))
func zz_hoop()->void:
	cord(c("#FFF0A8","Glow"),rim(.46,48),.035,true)
	for k in 12:
		var a:=TAU*k/12.
		if k%2:daisy(c(SWEETS[k/2],"Satin"),c("#FFD35C","Fluff"),X(v3(sin(a)*.46,cos(a)*.46,.03)),.18)
		else:emb("star",v3(sin(a)*.46,cos(a)*.46,.04),.15)
	for s in [-1.,1.]:cord(c("#F28BA6","Satin"),smooth([v3(s*.06,-.48),v3(s*.14,-.62,.03),v3(s*.07,-.76)]),.018)
func zz_starbox()->void:
	rod("#F2B84B",v3(0,-.5),v3(0,-.12),.025,"Gold")
	blob("#FFE8B0",v3(0,-.50),v3(.42,.16,.42),"Glow")
	pad(c("#F0788C","Shiny"),"star",X(v3(0,.12)),Vector2(.72,.72),.14,50,true)
	box("#5A2438",v3(0,.20,.155),v3(.22,.035,.03),"Satin")
	emb("letter",v3(0,-.02,.15),.15)
	for s in [-1.,1.]:blob("#FFFFFF",v3(s*.42,.10),v3(.24,.12,.06),"Fluff",v3(0,0,s*25))
func zz_gate()->void: # the way out of every dream
	for l in 3:cord(c(["#F7B8D8","#FFF0A8","#C9C2F2"][l],"Satin"),range(25).map(func(i):return v3(-cos(PI*i/24.)*(.50-.045*l),-.34+sin(PI*i/24.)*(.62-.045*l),0)),.030)
	for s in [-1.,1.]:for k in 5:blob("#FFFFFF",v3(s*(.44+.05*sin(k*2.)),-.42+.035*k,.04*cos(k*2.)),Vector3.ONE*.17,"Fluff")
	for k in 9:emb(["star","blossom","crescent"][k%3],v3(-cos(PI*(k+.5)/9.)*.50,-.34+sin(PI*(k+.5)/9.)*.62,.05),.12)
	bow(c("#F28BA6","Satin"),X(v3(0,.33,.06)),.26)

# --- what she bumps into: never mean, only busy --------------------------------------------------
func zz_clock()->void:
	for s in [-1.,1.]:
		blob("#F2B84B",v3(s*.22,.38),v3(.26,.22,.20),"Gold",v3(0,0,-s*35))
		blob("#F2B84B",v3(s*.22,-.42),v3(.12,.16,.12),"Gold")
	pad(c("#F0788C","Shiny"),"round",X(V),Vector2(.84,.84),.12,44,true)
	pad(c("#FFF6E4","Satin"),"round",X(v3(0,0,.085)),Vector2(.66,.66),.07)
	for k in 12:blob(INK,v3(sin(k*.5236)*.27,cos(k*.5236)*.27,.17),Vector3.ONE*(.045 if k%3==0 else .025))
	smile(v3(0,0,.17),.38)
func zz_sock()->void:
	cord(c("#8FD0C8","Soft"),smooth([v3(-.10,.42),v3(-.10,-.12),v3(.02,-.28),v3(.30,-.30)]),[.17,.16,.18,.15])
	for k in 3:cord(c("#FFFFFF","Soft"),ring(.17,20).map(func(q):return q+v3(-.10,.10+.13*k)),.020,true)
	cord(c("#F28BA6","Fluff"),ring(.17,20).map(func(q):return q+v3(-.10,.42)),.05,true)
	blob("#F28BA6",v3(.38,-.30),v3(.20,.26,.28))
	smile(v3(-.06,-.06,.17),.28)
func zz_rock()->void:
	for k in 6:blob(["#A89AC8","#9688B8","#B8ACD6"][k%3],v3(sin(k*1.9)*.16,cos(k*2.3)*.14,sin(k*2.9)*.12),Vector3.ONE*(.56+.04*(k%3)),"Satin")
	for k in 4:blob("#7F72A4",v3(-.26+.18*k,.20-.16*(k%3),.30),v3(.13,.13,.05))
	blob(INK,v3(-.11,.03,.40),v3(.07,.09,.04),"Shiny")
	blob(INK,v3(.13,.03,.40),v3(.07,.09,.04),"Shiny")
	rod(INK,v3(-.05,-.11,.40),v3(.07,-.11,.40),.014)
func zz_grump()->void: # a cloud who got up too early
	for k in 6:blob(["#A8B2D0","#98A2C4","#B8C0DA"][k%3],[v3(0,.03),v3(-.28,-.04),v3(.28,-.04),v3(-.13,.17),v3(.14,.15),v3(0,-.10,.08)][k],[v3(.56,.44,.40),v3(.38,.30,.30),v3(.38,.30,.30),v3(.34,.30,.30),v3(.32,.28,.30),v3(.56,.22,.30)][k],"Fluff")
	for s in [-1.,1.]:
		blob(INK,v3(s*.11,.03,.225),v3(.06,.08,.03),"Shiny")
		rod(INK,v3(s*.17,.14,.215),v3(s*.07,.10,.225),.014)
		blob("#F79AA8",v3(s*.20,-.05,.20),v3(.09,.05,.03))
	cord(c(INK,"Shiny"),smooth([v3(-.05,-.10,.24),v3(0,-.07,.245),v3(.05,-.10,.24)]),.010)
func zz_fork()->void:
	rod("#C9D2DE",v3(0,.50),v3(0,-.05),.040,"Silver")
	blob("#C9D2DE",v3(0,-.12),v3(.34,.20,.08),"Silver")
	for k in 4:rod("#C9D2DE",v3(-.12+.08*k,-.16),v3(-.12+.08*k,-.46),.022,"Silver")
	smile(v3(0,-.11,.05),.24)
func zz_zap()->void:
	put(X(V,v3(0,0,-8)),func():
		for s in [-1.,1.]:cord(c("#FFD35C","Glow"),[v3(.14,.48,s*.02),v3(-.16,.06,s*.02),v3(.12,.06,s*.02),v3(-.12,-.48,s*.02)],.075)
		smile(v3(0,.07,.09),.24))
func zz_kite()->void:
	paper("#F58F8F",[[v3(0,.50),v3(-.34,.10)],[v3(0,.10,.06),v3(0,-.50)]])
	paper("#FFD97A",[[v3(0,.50),v3(0,.10,.06)],[v3(.34,.10),v3(0,-.50)]])
	smile(v3(0,.10,.08),.34)
	cord(c("#FFFFFF"),smooth([v3(0,-.50),v3(.12,-.64),v3(-.08,-.80),v3(.06,-.95)]),.010)
	for k in 3:bow(c(SWEETS[k+2],"Satin"),X(v3([.10,-.05,.04][k],-.62-.14*k)),.16)
func zz_pot()->void:
	lathe("#E0905E",[0,-.5,.24,-.5,.34,-.08,.40,-.08,.40,.04,.33,.04,.30,-.05,0,-.05],"Soft")
	emb("heart",v3(0,-.28,.29),.20)
	blob("#8CC474",v3(0,.18),v3(.56,.50,.56),"Fluff")
	for k in 16:
		var a:=k*2.4
		var y:=.05+.022*k
		rod("#FFF6DC",v3(sin(a)*.26,y,cos(a)*.26),v3(sin(a)*.34,y+.02,cos(a)*.34),.010)
	smile(v3(0,.18,.27),.32)
	daisy(c("#F28BA6","Satin"),c("#FFD35C","Fluff"),X(v3(.08,.44,.10),v3(-35,0)),.24)
func zz_boba()->void:
	blob("#4A2C38",V,Vector3.ONE*.96,"Shiny")
	blob("#8A6070",v3(-.20,.26,.30),v3(.20,.13,.08),"Shiny",v3(0,0,30))
	smile(v3(0,0,.46),.48,"#FFF1DC")
func zz_jelly(n:int)->void:
	var a_:String=["#F7A8D0","#A9B8F8"][n]
	lathe(a_,[0,.42,.20,.38,.36,.22,.42,.02,.38,-.04,.30,.0,0,.06],"Glass",12,.05)
	lathe(tone(a_,.4),[0,.28,.18,.22,.24,.04,0,.02],"Satin",8,.05)
	for k in 8:cord(c(tone(a_,.25),"Satin"),smooth([v3(sin(k*.785)*.28,0,cos(k*.785)*.28),v3(sin(k*.785+.3)*.34,-.22,cos(k*.785+.3)*.24),v3(sin(k*.785)*.22,-.40-.05*(k%3),cos(k*.785)*.24)]),[.03,.022,.008])
	smile(v3(0,.13,.40),.36)
	on("Stand")
	if n:emb("crown",v3(0,.48,.05),.26)
	else:bow(c("#FFFFFF","Satin"),X(v3(.10,.42,.14),v3(-25,0)),.24)

# --- what she lands on: the top is at zero ----------------------------------------------------------
func zz_shroompad(n:int)->void:
	var a_:String=["#E9616F","#8F8AE0","#F2A64B"][n]
	lathe(a_,[0,0,.30,-.03,.47,-.14,.50,-.22,.44,-.25,.20,-.20],"Satin")
	lathe("#FFE9D8",[.45,-.24,.20,-.21,.10,-.21],"Satin",24,.05)
	lathe("#FFF3DC",[.11,-.20,.10,-.38,.15,-.52,0,-.53],"Soft")
	for k in 8:blob("#FFF9F0",v3(sin(k*2.4)*[.14,.30,.40][k%3],[-.005,-.03,-.085][k%3],cos(k*2.4)*[.14,.30,.40][k%3]),v3(.12,.05,.12))
	smile(v3(0,-.33,.11),.20)
func zz_macpad(n:int)->void:
	var a_:String=["#F7A8C4","#B8E0B0","#C9B0F0"][n]
	lathe(a_,[0,0,.34,-.01,.48,-.08,.49,-.14,.0,-.14],"Satin")
	cord(c(tone(a_,.2),"Fluff"),ring(.46,40).map(func(q):return q+v3(0,-.16)),.035,true)
	lathe("#FFF6E4",[0,-.15,.44,-.15,.46,-.20,.44,-.25,0,-.25],"Shiny",18,.03)
	lathe(a_,[0,-.25,.49,-.25,.49,-.31,.36,-.39,0,-.40],"Satin")
	smile(v3(0,-.20,.47),.24)
func zz_keypad(n:int)->void:
	box("#FFFDF5" if n==0 else "#4A3A6A",v3(0,-.09),v3(1.,.18,.56),"Shiny")
	cord(c("#F2B84B","Gold"),[v3(-.48,-.17,.285),v3(.48,-.17,.285)],.014)
	emb(["note","heart"][n],v3(0,.005,.02),.24,v3(-85,0))
	smile(v3(0,-.085,.285),.17,INK if n==0 else "#FFF6DC")
func zz_lamppad(n:int)->void:
	var a_:String=["#F58F6C","#F7C65A","#F28BA6"][n]
	lathe("#8A4A3A",[0,0,.26,0,.28,-.03,.26,-.06],"Satin")
	lathe(a_,[.24,-.05,.44,-.16,.49,-.32,.44,-.48,.24,-.58],"Glow",12,.06)
	lathe("#8A4A3A",[.26,-.57,.27,-.61,0,-.62],"Satin")
	smile(v3(0,-.30,.49),.34)
	on("Stand")
	cord(c("#F2B84B","Satin"),smooth([v3(0,-.62),v3(.03,-.75),v3(0,-.86)]),[.03,.05,.02])

# --- home for those who follow -----------------------------------------------------------------------
func zz_nest()->void:
	for k in 26:
		var a:=k*.9
		cord(c(["#D9B070","#C79A5A","#E8C98A"][k%3],"Soft"),range(7).map(func(i):return v3(sin(a+i*.22)*(.44+.03*sin(k)),.05+.012*(k%9),cos(a+i*.22)*(.44+.03*sin(k)))),.030)
	lathe("#FFF6E4",[0,.05,.34,.06,.40,.12],"Fluff")
	for k in 6:emb("star",v3(sin(k*1.047)*.50,.12,cos(k*1.047)*.50),.13,v3(0,k*60.))
	for s in [-1.,1.]:rod("#98704F",v3(s*.42,0,-.34),v3(s*.42,.62,-.34),.020)
	bulbs(v3(-.42,.60,-.34),v3(.42,.60,-.34),7,.12)
func zz_pen()->void:
	for k in 15:
		var a:=PI*.28+TAU*.72*k/14.
		put(X(v3(sin(a)*.47,0,cos(a)*.36),v3(0,rad_to_deg(a))),func():
			pad(c("#FFF9F0","Satin"),"round",X(v3(0,.20)),Vector2(.075,.09),.035,20,true)
			box("#FFF9F0",v3(0,.09),v3(.070,.20,.030),"Satin"))
	for y in [.06,.14]:cord(c("#F7D9C8","Satin"),range(24).map(func(i):return v3(sin(PI*.28+TAU*.72*i/23.)*.455,y,cos(PI*.28+TAU*.72*i/23.)*.345)),.012)
	lathe("#9CD084",[0,.012,.42,.012,.40,0],"Fluff",9,.05)
	for k in 9:daisy(c("#FFFFFF","Satin"),c("#FFD35C","Fluff"),up(v3(sin(k*2.4)*.05*k*.8,.03,cos(k*2.4)*.04*k*.8),0),.07)
	for s in [-1.,1.]:put(X(v3(s*.365,0,.25)),func():
		tube("#98704F",V,.022,.34)
		rose(c("#F28BA6","Satin"),X(v3(0,.36),v3(-70,0)),.10))
func zz_lantern()->void:
	lathe("#98704F",[.30,0,.32,.05,.24,.08,0,.08],"Soft",8,.04)
	lathe("#FFE9B8",[.20,.08,.30,.30,.30,.55,.18,.72,.0,.73],"Glass")
	blob("#FFF0A8",v3(0,.34),Vector3.ONE*.20,"Glow")
	lathe("#F2B84B",[.20,.70,.21,.78,.12,.84,0,.85],"Gold",10,.03)
	cord(c("#F2B84B","Gold"),range(13).map(func(i):return v3(cos(PI*i/12.)*.18,.80+sin(PI*i/12.)*.20)),.014)
	for k in 7:emb("daisy" if k%2 else "star",v3(sin(k*.9)*.30,.10,cos(k*.9)*.30),.13,v3(0,rad_to_deg(k*.9)))
func zz_bigtree()->void:
	fr_yawn()
	on("Awake")
	on("Stand")
	piece.get_node("Asleep").free()
func zz_firefly()->void:
	blob("#5A4A6A",v3(0,.05,.10),v3(.30,.28,.30),"Satin")
	blob("#FFF07A",v3(0,.0,-.16),v3(.32,.30,.40),"Glow")
	for s in [-1.,1.]:
		pad(c("#E8F4FF","Glass"),"drop",X(v3(s*.22,.22,-.04),v3(-50,0,-s*50)),Vector2(.24,.38),.02,24,true)
		cord(c("#5A4A6A"),smooth([v3(s*.05,.16,.18),v3(s*.10,.30,.22)]),.012)
		blob("#FFF07A",v3(s*.10,.31,.22),Vector3.ONE*.05,"Glow")
	smile(v3(0,.05,.25),.28,"#FFF6DC")
func zz_hedgesheep()->void:fr_woolly_small()
func fr_woolly_small()->void:
	for s in [-1.,1.]:for z in [-1.,1.]:tube("#6A4A3C",v3(s*.16,0,z*.18),.045,.18)
	for i in 16:
		var y:=1.-2.*(i+.5)/16.
		var d:=v3(sqrt(1.-y*y)*sin(i*2.4),y,sqrt(1.-y*y)*cos(i*2.4))
		blob(["#FFFFFF","#FFF6EC","#F7EEF7"][i%3],v3(0,.36)+d*v3(.20,.16,.26),Vector3.ONE*.24,"Fluff")
	blob("#FFE0CC",v3(0,.46,.36),v3(.26,.26,.22),"Satin")
	blob("#FFFFFF",v3(0,.60,.32),v3(.24,.13,.18),"Fluff")
	for s in [-1.,1.]:blob("#FFCDB8",v3(s*.18,.50,.32),v3(.14,.06,.08),"Satin",v3(0,0,-s*20))
	smile(v3(0,.46,.465),.21)
	daisy(c("#F7A8C4","Satin"),c("#FFD35C","Fluff"),X(v3(.09,.64,.38),v3(-25,0)),.12)

# --- what stands around -----------------------------------------------------------------------------
func zz_moonlet()->void:
	put(X(V,v3(0,0,18)),func():
		pad(c("#F7EBB8","Glow"),"moon" if false else "round",X(V),Vector2(.9,.9),.17,44,true)
		for k in 5:blob("#E6D69A",v3(-.24+.13*k,.22-.13*(k%3),.17),v3(.12,.12,.04))
		shut(v3(.04,-.06,.19),.40))
	put(X(v3(.14,.36,.0),v3(0,0,-22)),func():
		lathe("#8FC0F5",[.27,0,.28,.05,.17,.24,.07,.40,0,.44],"Satin",9,.03)
		cord(c("#FFFFFF","Fluff"),ring(.27,26),.05,true)
		blob("#FFFFFF",v3(0,.46),Vector3.ONE*.13,"Fluff"))
func zz_vine()->void:
	cord(c("#6FAE62","Satin"),smooth([v3(.05,-.5),v3(-.10,-.2),v3(.10,.1),v3(-.04,.5)]),.030)
	for k in 7:put(X(v3([.0,-.09,-.02,.09,.06,-.02,-.04][k],-.42+.15*k),v3(-20,70 if k%2 else -70)),func():leaf(c(["#8CC474","#7DB668"][k%2],"Satin"),X(V),.24))
	for k in 3:daisy(c(SWEETS[k],"Satin"),c("#FFD35C","Fluff"),X(v3([-.08,.10,-.03][k],-.24+.32*k,.04)),.17)
func zz_sugar()->void:
	cube("#FFFFFF",v3(0,-.4),.80,15)
	smile(v3(.10,0,.41),.55)
func zz_straw()->void:
	rod("#FFFFFF",v3(-.06,-.5),v3(.04,.42),.045,"Candy")
	for k in 7:put(X(v3(-.06+.014*k,-.46+.13*k),v3(0,0,-6)),func():cord(c("#F28BA6","Candy"),smooth([v3(-.047,-.03,.0),v3(0,0,.047),v3(.047,.03,0)]),.018))
	rod("#FFFFFF",v3(.04,.42),v3(.22,.50),.045,"Candy")
func zz_icecube()->void:
	box("#D8F2FC",v3(0,-.06),Vector3.ONE*.72,"Glass",v3(8,25,6))
	blob("#FFFFFF",v3(-.1,.06,.1),v3(.2,.2,.2),"Glass")
	smile(v3(.16,-.06,.40),.36)
func zz_crater()->void:
	cord(c("#C4BEDC","Satin"),ring(.40,30),.10,true)
	lathe("#A9A2C8",[0,.01,.36,.02,.34,0],"Satin")
	for k in 4:blob("#D4CEE8",v3(sin(k*1.9)*.46,.03,cos(k*1.9)*.46),Vector3.ONE*(.12+.03*k),"Satin")
	rod("#FFFFFF",v3(.10,0),v3(.10,.55),.012)
	paper("#F28BA6",[[v3(.10,.54),v3(.10,.34)],[v3(.36,.48,.03),v3(.36,.30,.03)]])
	emb("bunny",v3(.23,.42,.04),.13)
func zz_planet(n:int)->void:
	blob(["#F7A8C4","#8FD0C8"][n],V,Vector3.ONE*.62,"Satin")
	for k in 3:cord(c(["#FFD3E2","#B8E8E0"][n],"Satin"),ring(.31*cos(-.5+.5*k)+.002,30).map(func(q):return q+v3(0,.31*sin(-.5+.5*k))),.022,true)
	put(X(V,v3(18,0,[14,-22][n])),func():cord(c(["#FFE39A","#F7B8D8"][n],"Pearl"),ring(.47,48),.035,true,8,.3))
	smile(v3(0,.02,.31),.30)
func zz_coral()->void:
	for k in 6:
		var a:=-1.0+.4*k
		cord(c(["#F58F9A","#F7A8C4"][k%2],"Satin"),smooth([v3(0,0,.03*k),v3(a*.18,.32),v3(a*.34,.62+.14*cos(a))]),[.07,.055,.035])
		blob("#FFE3EA",v3(a*.34,.64+.14*cos(a)),Vector3.ONE*.09,"Fluff")
	emb("starfish",v3(.10,.16,.10),.18)
func zz_weed()->void:
	for k in 5:cord(c(["#5FB89A","#7ACBA8"][k%2],"Satin"),smooth([v3(-.18+.09*k,0),v3(-.10+.07*k,.3),v3(-.26+.12*k,.6),v3(-.14+.08*k,.92-.08*(k%3))]),[.045,.04,.03,.008],false,8,.4)
	emb("shell",v3(.14,.06,.08),.16)
func zz_pancake()->void:
	lathe("#E8A85A",[0,-.10,.42,-.10,.49,-.03,.42,.08,0,.09],"Satin")
	lathe("#F7D08A",[.47,-.04,.50,0,.47,.03],"Satin")
	lathe("#C97A32",[0,.10,.34,.10,.32,.085],"Shiny",7,.10)
	box("#FFF0A0",v3(0,.14),v3(.19,.07,.19),"Shiny",v3(0,20))
func zz_syrup()->void:
	lathe("#B8622A",[0,0,.24,0,.27,.10,.25,.42,.11,.60,.10,.74],"Glass")
	lathe("#FFF6E4",[.13,.72,.13,.82,0,.84],"Satin")
	cord(c("#B8622A","Glass"),smooth([v3(.10,.64),v3(.24,.62),v3(.22,.46)]),.022)
	pad(c("#FFF6E4","Satin"),"leaf" if false else "heart",X(v3(0,.24,.26)),Vector2(.28,.26),.04)
	smile(v3(0,.25,.30),.20)
func zz_haybale()->void:
	put(X(v3(0,.34),v3(0,0,90)),func():
		lathe("#F2D58A",[0,-.34,.33,-.34,.36,-.28,.36,.28,.33,.34,0,.34],"Fluff",16,.02)
		for y in [-.16,.16]:cord(c("#F28BA6","Satin"),ring(.365,30).map(func(q):return q+v3(0,y)),.016,true))
	bow(c("#F28BA6","Satin"),X(v3(.16,.68,.10),v3(-50,0)),.24)
	smile(v3(-.02,.34,.37),.34)
func zz_crane()->void:
	paper("#F7B8D8",[[v3(-.05,0,-.1),v3(-.55,.32,0)],[v3(-.05,0,.1),v3(-.50,.28,.12)]])
	paper("#F7B8D8",[[v3(.05,0,-.1),v3(.55,.32,0)],[v3(.05,0,.1),v3(.50,.28,.12)]])
	blob("#FFD3E2",v3(0,-.04),v3(.20,.20,.40),"Satin")
	cord(c("#FFD3E2","Satin"),smooth([v3(0,0,.16),v3(0,.28,.34)]),[.05,.025])
	blob("#F7B8D8",v3(0,.30,.38),v3(.06,.06,.16),"Satin",v3(20,0))
	cord(c("#FFD3E2","Satin"),smooth([v3(0,0,-.16),v3(0,.22,-.44)]),[.05,.01])
func zz_papertree()->void:
	rod("#E8D2B4",V,v3(0,.36),.05,"Satin")
	for k in 3:lathe(["#B8E0B0","#A0D49C","#CDEBC4"][k],[0,.50+.24*k,.34-.08*k,.20+.22*k,.30-.08*k,.20+.22*k],"Satin",12,.16)
	emb("star",v3(0,1.02),.18)
func zz_quaver()->void:emb("note",V,1.)
func zz_gramophone()->void:
	box("#B8683C",v3(0,.10),v3(.52,.20,.52),"Shiny")
	lathe("#4A2C38",[0,.20,.22,.20,.22,.22,0,.22],"Shiny")
	cord(c("#F2B84B","Gold"),smooth([v3(.18,.22,-.16),v3(.22,.52,-.20),v3(.06,.58,-.06)]),.030)
	put(X(v3(.04,.60,-.02),v3(62,10)),func():lathe("#F7A8C4",[.04,0,.10,.14,.24,.28,.36,.34,.34,.35],"Shiny",8,.07))
	smile(v3(0,.10,.265),.24)
func zz_flake()->void:
	for k in 6:put(X(V,v3(0,0,60*k)),func():
		rod("#DCEEFF",V,v3(0,.46),.030,"Shiny")
		for s in [-1.,1.]:for j in 2:rod("#FFFFFF",v3(0,.20+.13*j),v3(s*.12,.30+.13*j),.020,"Shiny"))
	blob("#8FC0F5",V,v3(.24,.24,.14),"Shiny")
	smile(v3(0,0,.06),.22,"#FFFFFF")
func zz_marsh()->void:
	put(X(V,v3(0,0,12)),func():
		lathe("#FFC4D8",[0,-.34,.36,-.34,.42,-.26,.42,.26,.36,.34,0,.34],"Fluff")
		smile(v3(0,0,.42),.55))
func zz_mint()->void:
	for k in 3:put(X(v3(0,-.2),v3(-30,0,-46+46*k)),func():leaf(c(["#7ACB98","#9BDDAE","#7ACB98"][k],"Satin"),X(V),.72))
	smile(v3(0,.10,.10),.34)
func zz_shynight()->void: # the dark itself, peeping
	for k in 5:blob("#2A2F5A",v3(-.2+.1*k,.24+.09*(k%2)),v3(.34,.46,.30),"Fluff")
	for s in [-1.,1.]:
		blob("#FFFFFF",v3(s*.11,.34,.17),v3(.14,.17,.05),"Shiny")
		blob("#2A2F5A",v3(s*.11+.02,.33,.195),v3(.07,.09,.03),"Shiny")
		blob("#F79AA8",v3(s*.22,.23,.15),v3(.10,.06,.04))
		blob("#3A406E",v3(s*.10,.14,.17),v3(.12,.10,.09),"Fluff")
func zz_fishcloud()->void:
	blob("#FFFFFF",V,v3(.66,.42,.34),"Fluff")
	blob("#FFE3EA",v3(.18,-.05),v3(.38,.28,.30),"Fluff")
	for s in [-1.,1.]:blob("#FFD9E4",v3(-.42,s*.13),v3(.28,.20,.12),"Fluff",v3(0,0,-s*35))
	blob("#FFD9E4",v3(0,.22),v3(.26,.18,.10),"Fluff")
	smile(v3(.16,.02,.17),.28)
func zz_hat()->void:
	lathe("#F2D58A",[.50,-.16,.48,-.13,.26,-.10,.22,.12,.10,.20,0,.20],"Satin",12,.03)
	cord(c("#E9616F","Satin"),ring(.255,24).map(func(q):return q+v3(0,-.07)),.035,true)
	rose(c("#F28BA6","Satin"),X(v3(.10,-.02,.24),v3(-10,25)),.20)
func zz_bush()->void:
	for k in 7:blob(["#8CC474","#A5D69A","#79B87C"][k%3],v3(-.30+.10*k,.18+.10*(k%2),.06*sin(k)),Vector3.ONE*(.36+.04*(k%3)),"Fluff")
	for k in 8:daisy(c(["#FFFFFF","#F7A8C4","#FFE39A"][k%3],"Satin"),c("#F2B84B","Fluff"),X(v3(-.36+.10*k,.24+.13*(k%3),.23),v3(-8,0)),.15)
	blob("#A5D69A",v3(0,.16,.12),v3(.34,.30,.34),"Fluff")
	smile(v3(0,.17,.285),.26)
func zz_drop(n:int)->void:
	pad(c(["#F28BA6","#FFD35C","#8FC0F5","#9BDDAE"][n],"Shiny"),"drop",X(V),Vector2(.68,.98),.24,40,true)
	blob("#FFFFFF",v3(-.07,.06,.20),v3(.05,.12,.04),"Shiny",v3(0,0,-15))
	smile(v3(0,-.16,.235),.28)

# --- menu pictures --------------------------------------------------------------------------------
func q_story()->void:
	box("#C79A72",v3(0,-.02),v3(.66,.05,.46),"Soft",v3(12,0))
	for s in [-1.,1.]:box("#FFF9EE",v3(s*.155,.025),v3(.30,.045,.42),"Satin",v3(12,0,s*7))
	put(X(v3(0,.04,.0),v3(0,0),.62),func():
		fr_sunny())
func q_dreams()->void:
	put(X(v3(0,-.05),v3(12,0),.8),func():zz_pillow())
	put(X(v3(.04,.34,.05),V,.44),func():zz_star())
