extends RefCounted
## Small turned, embroidered and enamel details. Positions use the host's unit
## envelope. Bake into the existing part buffers, including moving sections.
const MILK=Color("#fff3d8")
const ROSE=Color("#de5372")
const LEAF=Color("#609880")
const MINT=Color("#9fd7b1")
const HONEY=Color("#eda348")
const COCOA=Color("#603341")
const WATER=Color("#83d5db")
const PLUM=Color("#976696")
static var bead:SphereMesh
var host
var section
var accent:Color
var contrast:Color
var count:int
var drop:=0. # the porch swing sits low under its roof

func dot(x,y,z,w,h,d,c:Color,group:="metal",angle:=0.0):
	section.use_part(group)
	section.add(bead,Vector3(x,y-drop,z)*host.scale3+host.offset,Vector3(w,h,d)*host.scale3,c,Vector3(0,0,angle))

func daisy(x,y,z,r,c:Color):
	for i in 5:
		var t=TAU*i/5
		dot(x+sin(t)*r*.55,y+cos(t)*r*.55,z,r*.84,r*.91,r*.36,c,"trim")
	dot(x,y,z+r*.16,r*.77,r*.77,r*.42,HONEY)

func ribbon(x,y,z,r):
	for s in [-1,1]:
		dot(x+s*r*.54,y+r*.13,z,r,r*.8,r*.45,accent,"body")
		dot(x+s*r*.54,y+r*.13,z+r*.16,r*.6,r*.37,r*.23,contrast)
		dot(x+s*r*.26,y-r*.39,z,r*.44,r*.93,r*.26,accent,"body")
	dot(x,y,z+r*.2,r*.57,r*.56,r*.55,HONEY)

func face(x,y,z,r):
	for s in [-1,1]:
		dot(x+s*r*.47,y,z,r*.22,r*.31,r*.12,COCOA)
		dot(x+s*r*.47-.025*r,y+.063*r,z+.048*r,r*.073,r*.084,r*.05,MILK)
		dot(x+s*r*.72,y-.22*r,z-.01*r,.39*r,.15*r,.095*r,ROSE,"body")
	dot(x,y-.12*r,z,r*.21,r*.14,r*.14,COCOA)

func blossom_top(x,y,z,r,c):
	for i in 6:
		var t=i*TAU/6
		dot(x+r*.57*cos(t),y,z+r*.57*sin(t),r*.85,.023,r*.85,c,"trim")
	dot(x,y+.007,z,r*.8,.024,r*.8,HONEY)

func garnishes(def:Dictionary,baker):
	if not bead:
		bead=SphereMesh.new()
		bead.radius=.5
		bead.height=1.
		bead.radial_segments=8
		bead.rings=3
	host=baker
	section=host.body
	count=def.shape+2
	drop=.35 if def.kind=="swing" else 0.
	accent=[ROSE,LEAF,PLUM,Color("#d67645")][def.shape]
	contrast=def.thumbnail_color.lightened(.53)
	var kind:String=def.kind
	details(kind,def.id)
	match kind:
		"bed","crib","canopy":
			var y=.46 if kind!="canopy" else .23
			# Diamond-tufted duvet, piping, folded hem and flower buttons.
			for i in 5:
				for j in 4:
					var x=(i-2)*.178
					var z=(j-1.5)*.146+.14
					dot(x,y+.217,z,.211,.058,.181,contrast if (i+j)%2 else host.colors[0],"body")
					if (i+j)%3==0:blossom_top(x,y+.246,z,.046,MILK)
			for i in 11:
				dot((i-5)*.079,y+.244,-.15,.106,.045,.11,MILK,"trim")
				dot((i-5)*.08,y+.165,.454,.108,.118,.046,MILK,"trim")
			ribbon(0,y+.18,.447,.104)
			for s in [-1,1]:
				dot(.393*s,.13,.38,.135,.14,.13,HONEY)
			if kind=="canopy":
				for i in 7:dot((i-3)*.137,.87,.45,.094,.105,.085,HONEY)
		"chair","swing","seat","table","cart","vanity","round":
			if kind in ["chair","swing"]:
				dot(0,.825,-.324,.73,.28,.12,contrast,"trim")
				ribbon(0,.84,-.25,.185)
				for s in [-1,1]:
					dot(.404*s,.725,.01,.105,.09,.73,host.colors[2],"wood")
					dot(.404*s,.619,.31,.101,.23,.105,HONEY)
			elif kind=="vanity":
				dot(0,.75,-.344,.575,.395,.092,WATER,"trim")
				for i in 13:
					var t=i*TAU/13
					dot(.31*cos(t),.744+.22*sin(t),-.303,.058,.046,.05,MILK)
				ribbon(0,.924,-.259,.09)
			elif kind!="round":
				var top=.92
				for i in 10:
					dot((i-4.5)*.091,top-.08,.441,.103,.15,.074,MILK,"trim")
				for s in [-1,1]:daisy(.32*s,top-.045,.47,.057,accent)
			else:
				for i in 22:
					var t=i*TAU/22
					dot(.444*cos(t),.892,.444*sin(t),.111,.125,.111,MILK,"trim")
				for i in 7:
					blossom_top(.36*cos(i*TAU/7),.985,.36*sin(i*TAU/7),.047,contrast)
		"cabinet","chest","fridge","oven","basket":
			section=host.moving
			for i in count:
				var y=(i+.5)/count
				for s in [-1,1]:
					if kind!="oven":daisy(.295*s,y,.458,minf(.097,.33/count),MILK if i%2 else contrast)
				if kind=="chest":
					dot(0,y,.482,.144,.16/count,.032,accent)
			if kind=="fridge":
				# A pinned grocery note, heart magnets and a tiny berry.
				host.part(.176,.607,.46,.27,.176,.016,1,"box",section)
				dot(.166,.686,.478,.064,.032,.03,ROSE)
				for i in 3:dot(.168,.64-i*.038,.477,.162-.029*i,.01,.009,LEAF)
			if kind=="oven":
				for i in 3:
					dot((i-1)*.189,.31,.487,.187,.16,.024,HONEY)
					dot((i-1)*.189,.35,.497,.049,.014,.006,MILK)
			section=host.body
			for i in 10:dot((i-4.5)*.091,.955,.424,.104,.074,.065,MILK,"trim")
		"shelf","dollhouse":
			# Books with gilded spines, stacked hat boxes and a trailing vine.
			for i in 5:
				var x=-.35+i*.094
				var h=(.53+.18*sin(i*2.)) / count
				var start=.08 if kind=="shelf" else .081
				host.part(x,start+h*.5,.14,.083,h,.38,i%3)
				dot(x,start+h*.72,.334,.068,.015,.015,HONEY)
			for i in 3:
				dot(.268,.1+i*.137/count,.1,.285,.139/count,.458,[MINT,MILK,accent][i],"trim")
			if kind=="shelf":
				for i in 9:dot(.367+.037*cos(i*2),.96-.042*i,.45,.086,.072,.067,LEAF if i%2 else MINT,"trim")
		"rug","circle","plate","pond","path":
			for i in 28:
				var t=TAU*i/28
				dot(.39*cos(t),.986,.39*sin(t),.045,.024,.045,MILK,"trim")
			if kind=="pond":
				for i in 3:
					var t=TAU*i/3
					dot(.21*cos(t),.988,.21*sin(t),.228,.018,.16,LEAF)
					blossom_top(.21*cos(t),.981,.21*sin(t),.082,Color("#ffadc7"))
			else:
				blossom_top(0,.981,0,.155,accent)
				for i in 6:blossom_top(.251*cos(i*TAU/6),.982,.251*sin(i*TAU/6),.062,contrast)
		"plant","hedge":
			for i in count+1:
				var x=.78*i/count-.39
				daisy(x,.801+.065*sin(i*1.7),.304,.097,[ROSE,MILK,HONEY][i%3])
				dot(x,.603,.15,.169,.108,.072,LEAF,"trim")
			if kind=="plant":ribbon(0,.277,.413,.16)
		"cup","jar","pot","bottle","cake","tower","bear","pillow":
			if kind=="bear":
				ribbon(0,.481,.402,.127)
				daisy(-.296,.88,.162,.113,accent)
			elif kind=="cake":
				for i in 14:
					var t=i*TAU/14
					dot(.355*cos(t),.733,.438*sin(t),.144,.21,.105,MILK,"trim")
				for i in count+2:
					var t=i*TAU/(count+2)
					dot(.32*cos(t),.972,.32*sin(t),.136,.048,.085,LEAF)
			elif kind=="pillow":
				blossom_top(0,.976,0,.196,accent)
			else:
				dot(0,.416,.399,.484,.312,.106,MILK,"trim")
				face(0,.432,.454,.193)
				if kind in ["jar","bottle"]:ribbon(0,.724,.367,.19)
		"gazebo","arch","bridge","fence","ladder","easel":
			if kind=="easel":
				dot(.186,.765,.382,.173,.124,.016,HONEY)
				for i in 5:
					dot((i-2)*.144,.482,.385,.212,.118+.07*cos(i),.029,LEAF if i%2 else MINT)
					daisy((i-2)*.142,.579+.071*sin(i*2),.416,.075,[accent,HONEY,MILK][i%3])
			elif kind in ["arch","gazebo"]:
				for s in [-1,1]:
					for i in 9:
						var y=.19+i*.077
						dot(.403*s+.034*sin(i*2),y,.438,.113,.124,.105,LEAF if i%2 else MINT,"trim")
						if i%3==1:daisy(.396*s,y,.464,.081,ROSE if i==4 else MILK)
				for i in 9:
					var y=.765 if kind=="gazebo" else .732+.183*sin((i+1)*PI/10)
					dot((i-4)*.087,y,.439,.099,.088,.086,contrast,"trim")
				ribbon(0,.784 if kind=="gazebo" else .917,.424,.137)
			else:
				for i in 5:daisy((i-2)*.184,.634,.436 if kind=="bridge" else .134,.076,contrast)
		"lamp","lantern":
			for i in 12:
				var t=i*TAU/12
				dot(.443*cos(t),.682,.443*sin(t),.105,.116,.105,MILK,"trim")
			ribbon(0,.576,.202,.146)
		"frame","mirror","clock","rail","window","curtain","blind","partition","sign":
			if kind in ["frame","mirror","clock"]:
				for i in 18:
					var t=i*TAU/18
					dot(.408*cos(t),.5+.405*sin(t),.23,.064,.062,.104,MILK,"trim")
			ribbon(0,.831,.374,.18)
		"tub","sink":
			for i in 10:
				dot(.27*cos(i),.978 if kind=="tub" else .69,.31*sin(i),.107,.044,.121,WATER if i%2 else MILK,"trim")
			if kind=="tub":daisy(0,.44,.449,.134,contrast)
			else:
				for x in [-.202,.202]:daisy(x,.255,.474,.069,accent)
		_:
			daisy(0,.54,.409,.151,contrast)

# Relief work stays on the same mesh as the part it decorates.
func bear_cushion(y:float,z:float,r:float):
	for s in [-1,1]:
		dot(s*r*.69,y+r*.48,z,r*.58,r*.58,r*.22,HONEY,"trim")
		dot(s*r*.69,y+r*.48,z+r*.108,r*.35,r*.33,r*.074,ROSE)
	dot(0,y,z,1.74*r,1.26*r,.36*r,MILK,"trim")
	dot(0,y-.13*r,z+.167*r,.62*r,.42*r,.125*r,contrast)
	for s in [-1,1]:
		for i in 5:
			dot((s*.415+(i-2)*.045)*r,y+(.046+.012*(i-2)*(i-2))*r,z+.166*r,.07*r,.053*r,.039*r,COCOA)
		dot(s*r*.545,y-r*.115,z+.142*r,r*.233,r*.084,r*.047,ROSE)
	dot(0,y-.085*r,z+.226*r,r*.18,r*.108,r*.063,COCOA)

func strawberry(x:float,y:float,z:float,r:float):
	dot(x,y,z,r*1.44,r*1.55,r*.34,ROSE,"body")
	dot(x,y-.43*r,z,r*.96,r*.91,r*.33,ROSE,"body")
	for i in [-1,0,1]:
		dot(x+i*r*.34,y+r*.55,z+r*.15,r*.32,r*.67,r*.12,LEAF,"trim",i*.93)
		dot(x+i*r*.34,y+r*.082,z+r*.168,r*.112,r*.195,r*.067,MILK)
	for s in [-1,1]:dot(x+s*r*.184,y-r*.345,z+r*.16,r*.103,r*.173,r*.072,HONEY)

func details(kind:String,sku:String):
	match kind:
		"bed","crib":
			bear_cushion(.838,-.365,.192)
			for s in [-1,1]:
				dot(.428*s,.352,.416,.136,.682,.135,host.colors[2],"wood")
				dot(.428*s,.668,.416,.141,.136,.14,HONEY)
				dot(.428*s,.622,.416,.144,.029,.145,MILK)
			for i in 9:
				dot((i-4)*.087,.4,.477,.106,.173-.054*cos(i*PI/2),.036,contrast if i%2 else MILK,"trim")
		"chair","swing":
			for s in [-1,1]:
				dot(.339*s,.757,-.214,.201,.463,.246,host.colors[0],"body",-.17*s)
				dot(.339*s,.811,-.103,.108,.27,.042,contrast,"trim",-.17*s)
				for j in 4:dot(.4*s,.726,-.128+j*.127,.066,.046,.066,MILK)
			for i in 9:dot((i-4)*.086,.492,.475,.111,.15,.046,accent if i%2 else contrast,"trim")
		"vanity":
			for i in 3:
				var x=.32 if i==0 else -.407+(i-1)*.18
				var h=[.127,.08,.104][i]
				dot(x,.54+h*.48,-.127,.132,h,.19,[PLUM,MINT,ROSE][i],"body")
				dot(x,.54+h,-.127,.069,.044,.088,HONEY)
				dot(x,.572+h,-.127,.094,.041,.113,MILK)
				dot(x,.54+h*.5,-.039,.053,h*.48,.021,MILK)
			for s in [-1,1]:
				host.part(.256*s,.394,0,.46,.126,.81,1)
				dot(.256*s,.385,.423,.108,.049,.096,HONEY)
		"cabinet","chest","basket","fridge":
			section=host.moving
			for i in count:
				var y=(i+.5)/count
				for s in [-1,1]:
					host.part(0,y+s*.362/count,.452,.827,.026/count,.005,1,"flat",section)
					host.part(.412*s,y,.452,.012,.741/count,.005,1,"flat",section)
					dot(.145*s,y,.48,.062,.104/count,.039,HONEY)
			section=host.body
			# Painted climbing vines on both exposed side panels.
			for s in [-1,1]:
				for i in 7:
					var z=.178*sin(.67*i)
					var y=.17+i*.11
					dot(.498*s,y,z,.004,.13,.035,LEAF,"trim")
					dot(.498*s,y,z+.061*(-1 if i%2 else 1),.006,.046,.151,MINT if i%2 else LEAF,"trim")
					if i%4==1:dot(.499*s,y,z,.005,.063,.135,accent)
		"table","seat","cart":
			for s in [-1,1]:
				for z in [-.38,.38]:
					dot(s*.39,.738,z,.157,.211,.154,host.colors[2],"wood")
					dot(s*.39,.666,z,.155,.056,.157,HONEY)
					dot(s*.39,.193,z,.132,.073,.13,contrast,"trim")
				dot(s*.389,.254,0,.076,.073,.765,host.colors[2],"wood")
			if kind=="table":
				for i in 3:
					host.part((i-1)*.316,.712,.336,.305,.213,.126,1)
					strawberry((i-1)*.316,.705,.406,.087)
		"clock":
			dot(0,.5,.31,.827,.825,.177,MILK,"trim")
			for i in 12:
				var a=i*PI/6
				dot(.322*sin(a),.5+.322*cos(a),.39,.043,.079,.026,HONEY,"metal",-a)
			dot(0,.607,.412,.037,.237,.038,COCOA)
			dot(.084,.544,.412,.202,.04,.039,COCOA,"metal",.47)
			dot(0,.5,.434,.083,.083,.048,ROSE)
		"lamp","lantern":
			for i in 8:
				var a=i*TAU/8
				var x=.395*cos(a)
				var z=.395*sin(a)
				dot(x,.57,z,.013,.165,.013,HONEY)
				dot(x,.495,z,.059,.072,.059,accent if i%2 else MILK)
		"shelf":
			# Each shelf has its own little collection, fitted between the boards.
			for row in range(1,count):
				var base=.08+.92*row/count
				var h=.92/count-.08
				for i in 3:
					var x=(i-1)*.258
					var glaze=[accent,MINT,contrast][(row+i)%3]
					if "thread" in sku:
						for side in [0.,.65]:dot(x,base+h*(.075+side),.075,.244,.15*h,.52,HONEY)
						dot(x,base+h*.39,.075,.197,.64*h,.452,glaze,"body")
					elif "shoe" in sku:
						for side in [-1,1]:
							dot(x+side*.056,base+h*.197,.12,.108,h*.394,.55,glaze,"body")
							dot(x+side*.056,base+h*.36,.019,.106,h*.51,.282,contrast)
					elif row%2==0 or "spice" in sku:
						dot(x,base+h*.316,.092,.219,h*.632,.459,glaze,"body")
						dot(x,base+h*.636,.092,.139,h*.127,.318,HONEY)
						dot(x,base+h*.351,.311,.094,h*.243,.047,MILK)
					else:
						for j in 3:
							dot(x,base+h*(.092+j*.146),.065,.239,.184*h,.568,MILK if j!=1 else glaze,"trim")
		"oven":
			for x in [-.24,.24]:
				host.part(x,.999,0,.401,.004,.481,3,"disk")
				host.part(x,1.001,0,.289,.0024,.361,2,"disk")
		"mail":
			host.part(.405,.793,-.12,.037,.386,.037,3)
			host.part(.408,.928,.025,.042,.116,.295,0)
			strawberry(0,.678,.463,.114)
		"sign":
			for i in 3:strawberry((i-1)*.273,.773,.315,.158)
