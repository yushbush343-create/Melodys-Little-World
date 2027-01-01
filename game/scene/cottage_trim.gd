extends RefCounted
## One vertex-colored mesh per wall so the cutaway also hides its woodwork.
const C=preload("res://scene/catalog.gd")
const CREAM=Color("#fff2d9")
const ROSE=Color("#dd6077")
const PEACH=Color("#f6ad88")
const PETAL=Color("#ffb7c4")
const SAGE=Color("#78a991")
const LEAF=Color("#448679")
const GOLD=Color("#eeb156")
const BLUE=Color("#93cfe2")
const INK=Color("#804852")
var batch=C.Builder.new()
var trim:Color
var bloom:Color

func _init(tone:Color):
	trim=tone
	bloom=ROSE.lerp(trim,.3)
	batch.configure_parts([["wood"]])
	batch.use_part("wood")

func box(x,y,z,w,h,d,c,angle:=0.):
	batch.add(C._primitive("box"),Vector3(x,y,z),Vector3(w,h,d),c,Vector3(0,0,angle))

func bead(x,y,z,w,h,d,c,angle:=0.):
	batch.add(C._primitive("seed"),Vector3(x,y,z),Vector3(w,h,d),c,Vector3(0,0,angle))

func bloom_at(x,y,z,r,c):
	for j in 5:
		var a=j*TAU/5
		bead(x+r*.57*sin(a),y+r*.57*cos(a),z,r*.89,r*.91,r*.51,c)
	bead(x,y,z+r*.23,r*.8,r*.8,r*.59,GOLD)

func bow(x,y,z,r):
	for s in [-1,1]:
		bead(x+s*r*.53,y+r*.164,z,r*1.2,r*.89,r*.56,bloom,.38*s)
		bead(x+s*r*.59,y+r*.17,z+r*.21,r*.62,r*.48,r*.24,PETAL,.38*s)
		box(x+s*r*.39,y-r*.58,z-.014,r*.38,r*1.25,r*.24,bloom,.49*s)
	bead(x,y,z+r*.22,r*.61,r*.6,r*.58,GOLD)

func wall_panel(cx:float,span:float,height:float,outside:bool,style:int):
	var base=trim.lerp(CREAM,.48)
	var rail=.49 if outside else .94
	box(cx,rail*.5,.064,span,rail,.028,base)
	var panels=ceili(span/.39)
	for i in panels:
		var x=cx+span*((i+.5)/panels-.5)
		box(x,rail*.54,.079,span/panels-.035,rail*.75,.028,base.lightened(.16))
		if outside:
			bead(x,rail+.036,.07,.31,.19,.14,CREAM)
			for j in 3:
				bead(x-.13+j*.12,.134,.27,.25,.23+.06*j,.28,SAGE if j%2 else LEAF)
			bloom_at(x,.32,.31,.086,[PETAL,GOLD,CREAM][i%3])
		else:
			bead(x,rail-.16,.102,.055,.054,.038,CREAM)
	box(cx,rail,.093,span,.105,.095,CREAM)
	box(cx,rail-.071,.112,span,.023,.046,GOLD)
	if outside:return
	box(cx,2.925,.085,span,.106,.115,trim)
	box(cx,2.855,.103,span,.036,.061,CREAM)
	# Spaced, alternating rows of appliqué, with a different repeat for
	# berry sprigs, stargazer diamonds and miniature pressed daisies.
	var columns=maxi(2,roundi(span/.64))
	for row in 4:
		for col in columns:
			var x=cx+span*((col+.32+.36*(row%2))/columns-.5)
			var y=1.27+.445*row
			match style%3:
				0:
					bead(x,y,.066,.093,.124,.032,bloom)
					for s in [-1,1]:bead(x+.025*s,y+.061,.07,.073,.032,.022,LEAF,.55*s)
					bead(x-.018,y+.015,.084,.018,.027,.01,CREAM)
				1:
					bead(x,y,.068,.042,.165,.027,GOLD)
					bead(x,y,.069,.137,.046,.027,GOLD)
					bead(x+.155,y+.107,.07,.037,.037,.024,CREAM)
				2:
					bloom_at(x,y,.069,.058,CREAM)

func window(x:float,frame:Color,bars:int):
	# Layered miniature landscape behind a mullioned window.
	box(x,1.97,.105,1.386,1.263,.096,frame)
	box(x,1.97,.179,1.22,1.12,.022,BLUE)
	bead(x+.29,2.29,.196,.262,.262,.027,Color("#ffe58b"))
	for i in 5:
		bead(x-.45+i*.113,2.217,.202,.24,.132+.101*sin(i*.86),.025,CREAM)
	for i in 4:
		bead(x-.42+i*.291,1.526,.203+i*.009,.461,.46+.139*cos(i*2.),.025,SAGE if i%2 else LEAF)
	for i in bars:box(x+(i*2-1)*.325,1.97,.245,.035,1.13,.054,frame)
	for sign_x in [-1,0,1]:
		box(x+.62*sign_x,1.97,.248,.055,1.18,.049,CREAM)
	box(x,1.96,.248,1.28,.061,.052,CREAM)
	box(x,1.338,.218,1.65,.093,.371,CREAM)
	box(x,2.658,.237,1.82,.067,.063,GOLD)
	for s in [-1,1]:
		for i in 3:
			var xx=x+s*(.59+.077*i)
			bead(xx,2.207,.295,.204,.914,.171,trim.lightened(i*.093),-.13*s)
			bead(xx,1.605,.294,.162,.523,.152,trim.lightened(i*.092),.22*s)
		bow(x+s*.682,1.821,.403,.139)
		bead(x+.916*s,2.658,.236,.116,.116,.111,GOLD)
	for i in 11:
		var xx=x+(i-5)*.148
		bead(xx,2.54,.32,.212,.239+.077*cos(i*1.26),.153,CREAM)
		bead(xx,2.542,.345,.204,.183+.066*cos(i*1.26),.15,trim)
	bow(x,2.63,.429,.208)
	for i in 2:
		var px=x+.31+i*.215
		batch.add(C._primitive("pot"),Vector3(px,1.458,.314),Vector3(.168,.15,.156),[PEACH,CREAM][i])
		for s in [-1,1]:bead(px+s*.038,1.578,.322,.061,.167,.064,LEAF,-.55*s)
		bloom_at(px,1.647,.35,.068,[GOLD,ROSE][i])

func door():
	for s in [-1,1]:
		box(s*.695,1.135,.192,.041,2.237,.041,CREAM)
		box(s*.695,.202,.174,.19,.36,.138,trim)
		bloom_at(s*.692,2.283,.24,.123,CREAM)
	bow(0,2.539,.189,.176)

## What she sees through an open door: a corner of the next room, or the garden path.
func beyond(kind:String,tone:Color,floor_tone:Color):
	var garden:=kind in ["Garden","Porch"]
	var back:=Color("#BFE3EE") if garden else tone.lerp(CREAM,.45)
	box(0,1.22,-1.02,1.78,2.7,.05,back)
	for s in [-1,1]:box(s*.79,1.22,-.53,.05,2.7,1.06,back.darkened(.05))
	box(0,2.47,-.53,1.7,.05,1.06,back.lightened(.2))
	box(0,.0,-.53,1.7,.06,1.06,Color("#93C47D") if garden else floor_tone)
	if garden:
		bead(.42,1.98,-.97,.34,.34,.05,GOLD)
		for i in 3:bead(-.45+i*.2,1.86+.06*(i%2),-.96,.3,.17,.05,CREAM)
		for i in 7:bead((i-3)*.25,.42+.1*(i%3),-.92,.42,.62+.14*(i%2),.16,LEAF.lightened(.07*(i%3)))
		for i in 5:bloom_at((i-2)*.28,.5+.19*(i%2),-.8,.085,[PETAL,GOLD,CREAM,PEACH,ROSE][i])
		for i in 3:bead((i%2)*.16-.08,.04,-.25-i*.26,.3,.03,.19,CREAM)
	else:
		box(0,.34,-.985,1.56,.62,.03,CREAM)
		for i in 7:box((i-3)*.22,.34,-.965,.02,.56,.02,tone)
		box(0,.67,-.97,1.58,.05,.06,tone)
		box(-.1,1.5,-.985,.56,.48,.03,GOLD)
		box(-.1,1.5,-.965,.48,.40,.03,CREAM)
		bead(-.1,1.47,-.94,.2,.2,.03,ROSE)
		for s in [-1,1]:bead(-.1+s*.055,1.62,-.94,.07,.17,.03,ROSE,-.2*s)
		box(.46,.36,-.8,.34,.05,.3,GOLD)
		box(.46,.17,-.8,.05,.34,.05,GOLD)
		batch.add(C._primitive("pot"),Vector3(.46,.47,-.8),Vector3(.18,.17,.18),PEACH)
		for i in 3:bloom_at(.46+(i-1)*.1,.68+.06*(i%2),-.79,.08,[PETAL,CREAM,GOLD][i])
		bead(0,.045,-.5,1.1,.025,.6,tone)
		bead(0,.055,-.5,.84,.02,.42,CREAM)
		box(0,2.33,-.5,.02,.24,.02,INK)
		bead(0,2.16,-.5,.26,.22,.26,GOLD)

func garland(width:float):
	var half_width=width*.46
	for i in 11:
		var x=half_width*(i/5.-1)
		var y=2.75-.31*absf(sin(i*PI/5))
		if i<10:
			var dy=2.75-.31*absf(sin((i+1)*PI/5))-y
			var step=half_width/5
			box(x+step*.5,y+dy*.5,.159,sqrt(step*step+dy*dy)+.016,.021,.021,INK,atan2(dy,step))
		if i%5==0:bow(x,y,.202,.121)
		else:
			box(x,y-.061,.151,.018,.118,.021,GOLD)
			bead(x,y-.172,.155,.16,.201,.119,[PETAL,CREAM,BLUE,PEACH][i%4])
			bead(x-.029,y-.144,.205,.037,.049,.016,CREAM)

func finish(parent:Node3D):
	parent.add_child(C._mesh_node("HandcraftedTrim",batch.finish(),"plush"))

# A different dimensional shop sign for each room, hung on two cords.
func keepsake(kind:String,x:float):
	var y=2.21
	for s in [-1,1]:
		box(x+.18*s,y+.424,.104,.021,.608,.019,INK,.61*s)
	bead(x,y+.654,.139,.084,.084,.072,GOLD)
	bead(x,y,.113,1.178,1.075,.104,INK)
	bead(x,y,.134,1.143,1.045,.108,GOLD)
	bead(x,y,.168,1.093,.991,.111,CREAM)
	bead(x,y,.195,.951,.845,.098,trim.darkened(.19))
	for i in 28:
		var a=i*TAU/28
		bead(x+.513*cos(a),y+.46*sin(a),.203,.067,.067,.054,CREAM)
	match kind:
		"Bedroom":
			# Velvet strawberry with cream seed stitches.
			for s in [-1,1]:
				bead(x+s*.103,y+.048,.252,.366,.397,.128,ROSE)
				bead(x+s*.115,y+.24,.316,.291,.091,.056,LEAF,.33*s)
			bead(x,y-.082,.257,.396,.416,.131,ROSE)
			for i in 3:
				for j in 3-i:
					bead(x+.133*(j-1+i*.5),y+.106-.135*i,.324,.036,.06,.025,CREAM)
		"Kitchen":
			# Three puffy loaves in a checked baker's basket.
			for i in 3:
				bead(x+(i-1)*.168,y+.093,.258,.172,.46,.121,GOLD,(1-i)*.38)
				for j in 2:bead(x+(i-1)*(.18+.044*j),y+.102+j*.094,.318,.103,.028,.019,CREAM,.35)
			box(x,y-.141,.306,.51,.221,.113,PEACH)
			for i in 5:box(x+(i-2)*.105,y-.141,.365,.041,.219,.009,CREAM)
			bow(x,y-.153,.393,.132)
		"Tea nook":
			bead(x,y-.029,.293,.537,.401,.17,CREAM)
			bead(x,y+.133,.302,.404,.091,.138,PETAL)
			bead(x,y+.214,.301,.094,.102,.101,GOLD)
			bead(x-.281,y+.034,.286,.106,.287,.107,CREAM,.708)
			bead(x+.235,y,.279,.233,.252,.112,CREAM)
			bead(x+.255,y,.321,.118,.144,.058,trim)
			bloom_at(x,y-.037,.386,.122,bloom)
		"Bathroom":
			bead(x+.054,y-.092,.274,.523,.304,.162,GOLD)
			bead(x-.117,y+.086,.301,.337,.34,.165,Color("#ffdb67"))
			bead(x-.18,y+.122,.381,.046,.061,.02,INK)
			bead(x-.278,y+.036,.351,.154,.068,.074,PEACH)
			bead(x+.113,y-.075,.36,.225,.113,.051,CREAM,.31)
			for i in 3:bead(x+.18+.081*cos(i*PI),y+.076+i*.1,.31,.081,.08,.071,CREAM)
		"Nursery":
			for s in [-1,1]:
				bead(x+.202*s,y+.172,.299,.219,.232,.105,PEACH)
				bead(x+.202*s,y+.172,.343,.132,.138,.041,PETAL)
			bead(x,y,.314,.542,.487,.216,PEACH)
			bead(x,y-.082,.41,.257,.163,.089,CREAM)
			bead(x,y-.052,.455,.082,.059,.049,INK)
			for s in [-1,1]:bead(x+.121*s,y+.034,.42,.051,.068,.044,INK)
		"Hobby room":
			bead(x,y,.291,.652,.441,.119,CREAM,.52)
			for i in 5:bead(x+.217*cos(i*1.2),y+.128*sin(i*1.2),.351,.101,.097,.067,[LEAF,GOLD,ROSE,BLUE,PEACH][i])
			box(x+.021,y,.389,.034,.601,.036,INK,-.59)
			bead(x+.211,y+.283,.392,.086,.164,.077,ROSE,-.59)
	bow(x,y-.446,.257,.158)

func skirt(half_x:float,half_z:float):
	for side in 2:
		var extent=half_x if side==0 else half_z
		var n=ceili(extent*5.8)
		for i in n:
			var t=(2*(i+.5)/n-1)*extent
			var x=t if side==0 else half_x+.032
			var z=t if side==1 else half_z+.032
			bead(x,-.082,z,.421 if side==0 else .09,.233,.421 if side==1 else .09,CREAM)
			bead(x+side*.046,-.103,z+(1-side)*.046,.066,.067,.066,trim)

func pergola(width:float):
	# Garden festival lights on the fence, kept above the walking plane.
	var span=width*.47
	for s in [-1,1]:
		box(s*span,1.17,.137,.092,2.32,.089,LEAF)
		bead(s*span,2.36,.137,.148,.173,.148,GOLD)
	var step=2*span/18
	for i in 18:
		var x=-span+i*step
		var y=2.294-.531*sin(PI*i/18.)
		var dy=2.294-.531*sin(PI*(i+1)/18.)-y
		box(x+step*.5,y+dy*.5,.143,sqrt(step*step+dy*dy)+.01,.018,.022,LEAF,atan2(dy,step))
		if i%2:
			box(x,y-.064,.149,.023,.128,.024,GOLD)
			bead(x,y-.192,.151,.187,.214,.181,[PETAL,CREAM,PEACH,BLUE][(i>>1)%4])
			bead(x,y-.309,.154,.06,.09,.049,GOLD)

func orchard(width:float,side:int):
	# Branches lean out over the fence, keeping the editable lawn clear.
	var x=width*.5-.56
	var sign_x=1 if side==0 else -1
	x*=sign_x
	box(x,1.41,-.14,.165,2.32,.19,INK,-.078*sign_x)
	for s in [-1,1]:
		box(x+.25*s,1.98,-.121,.103,.998,.123,INK,-.65*s)
	for i in 9:
		var t=i*TAU/9
		var cx=x+cos(t)*.529
		var y=2.581+.326*sin(t)
		var tone=[ROSE.lerp(PETAL,.68),PETAL,PEACH.lerp(CREAM,.32)][i%3]
		bead(cx,y,-.112,.957,.899,.934,tone)
		bead(cx,y-.23,.176,.653,.569,.521,tone)
		bloom_at(cx,y-.162,.453,.113,CREAM)
		bead(cx+.115,y+.039,.39,.155,.089,.065,LEAF,.65)
	bead(x,2.68,.079,1.23,1.06,.968,PETAL)
	for i in 5:
		var px=x+(i-2)*.288
		var py=1.779-.172*(i%2)
		box(px,py+.297,.198,.012,.588,.017,GOLD)
		bead(px,py,.198,.143,.174,.133,ROSE)
		bead(px-.039,py+.041,.259,.032,.048,.018,CREAM)
		bead(px+.043,py+.089,.206,.106,.046,.055,LEAF,.51)

# Outward-facing trim is a child of its wall. The cutaway and glass controls
# therefore affect the entire window box, shutters and flowers in one pass.
func facade(width:float):
	box(0,.24,.074,width,.32,.09,trim)
	box(0,.45,.097,width,.082,.14,CREAM)
	for side in [-1,1]:
		box(side*(width*.5-.09),1.54,.09,.152,3.03,.16,CREAM)
		var x=side*width*.245
		box(x,1.63,.091,1.375,1.42,.118,CREAM)
		box(x,1.63,.163,1.18,1.26,.082,Color("#7296a5"))
		for s in [-1,1]:
			box(x+.835*s,1.61,.172,.31,1.31,.115,trim)
			for j in 6:box(x+.835*s,1.12+j*.184,.242,.278,.067,.038,bloom)
		box(x,1.63,.221,.064,1.31,.041,CREAM)
		box(x,1.63,.222,1.28,.066,.041,CREAM)
		box(x,2.38,.233,1.8,.118,.382,CREAM)
		box(x,.922,.246,1.62,.244,.402,trim)
		for j in 7:
			var dx=x+(j-3)*.213
			bead(dx,2.294,.362,.259,.247,.221,CREAM if j%2 else bloom)
			bead(dx,1.095,.329,.323,.276,.284,LEAF)
			bloom_at(dx,1.145+.052*cos(j*2),.454,.106,[PETAL,GOLD,CREAM][j%3])
	bow(0,2.56,.157,.213)

func rooftop(width:float,run:float,pitch:float,kitchen:bool):
	var height=3.1+run*tan(pitch)
	if kitchen:
		box(width*.267,height+.235,-.67,.74,1.61,.77,PEACH)
		for i in 3:box(width*.267,height+.769+i*.145,-.67,.87,.104,.94,CREAM if i==1 else ROSE)
		box(width*.267,height+1.105,-.67,.52,.017,.6,INK)
	var z=run*.62
	var y=height-.34*tan(pitch)
	box(0,y,z-.56,1.58,1.18,1.18,CREAM)
	for s in [-1,1]:
		box(.47*s,y+.65,z-.5,1.19,.166,1.41,bloom,-s*.419)
		bead(.668*s,y,z+.048,.196,.73,.14,trim)
	bead(0,y+.055,z+.039,1.003,1.005,.123,ROSE)
	bead(0,y+.055,z+.092,.84,.84,.069,BLUE)
	box(0,y+.055,z+.145,.825,.064,.069,CREAM)
	box(0,y+.055,z+.145,.064,.827,.069,CREAM)
	bow(0,y+.571,z+.137,.176)
	for i in 7:bloom_at((i-3)*.195,y-.337,z+.162,.128,PETAL if i%2 else GOLD)
