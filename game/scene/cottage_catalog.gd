extends RefCounted
## Stable family IDs derive from the object name. Dimensions in centimetres.
const THEMES=["Strawberry Cottage","Sakura Dreams","Royal Ribbon","Honey Bakery","Cloud Nursery","Rose Garden","Vanilla Milk","Pastel Candy","Vintage Tea Party","Woodland Cottage","Moonlight Dream","Peach Blossom","Cozy Crochet","Crystal Princess","Little Artist"]
const TINTS=["ee8391","f3b6cc","cc91bf","dfa45f","a5c4ee","c7778c","e9d9bc","9ed8d5","98b4cd","95b485","898bc9","f0a07c","c4a492","b4d5e0","e4bb66"]
const HUES=["Pink","Pink","Purple","Gold","Blue","Pink","Cream","Mint","Blue","Green","Purple","Peach","Brown","Blue","Gold"]
const FAMILIES={
	"Bedroom":[
		["Sleigh bed","bed",150,200,95],["Canopy bed","canopy",170,215,210],["Daybed","bed",190,92,82],
		["Wardrobe","cabinet",120,65,205],["Nightstand","chest",52,46,62],["Dressing table","vanity",120,54,145],
		["Ottoman","seat",85,62,46],["Quilt trunk","chest",105,52,55],["Reading chair","chair",76,80,96]],
	"Kitchen":[
		["Refrigerator","fridge",84,74,186],["Range oven","oven",80,69,94],["Farm sink","sink",110,64,104],
		["Island","table",172,88,92],["Pantry","cabinet",94,58,195],["Spice rack","shelf",65,25,58],
		["Dish cupboard","shelf",110,48,184],["Breakfast stool","seat",42,42,65],["Kettle","pot",29,24,25],
		["Bread bin","chest",44,30,26],["Cookie jar","jar",19,19,25]],
	"Tea nook":[
		["Tea table","round",96,96,62],["Bistro chair","chair",46,50,88],["Serving cart","cart",76,46,75],
		["China hutch","shelf",104,42,172],["Teapot","pot",32,23,21],["Teacup","cup",15,12,10],
		["Saucer","plate",17,17,3],["Cake stand","cake",34,34,29]],
	"Bathroom":[
		["Soaking tub","tub",170,83,69],["Washstand","sink",84,52,97],["Linen cabinet","cabinet",64,48,169],
		["Laundry hamper","basket",49,42,65],["Towel ladder","ladder",64,27,155],["Soap dish","plate",16,12,4],
		["Toothbrush cup","cup",10,10,14],["Shampoo","bottle",9,9,24],["Bath mat","rug",91,54,3]],
	"Nursery":[
		["Cradle","crib",106,63,81],["Cot","crib",134,76,105],["Toy chest","chest",88,47,55],
		["Nursery rocker","chair",69,91,108],["Teddy","bear",33,26,42],["Stacking tower","tower",24,24,38],["Changing station","table",104,66,93]],
	"Hobby room":[
		["Craft desk","table",130,68,78],["Easel","easel",76,52,155],["Thread organizer","shelf",48,22,46],
		["Sewing box","chest",33,24,19],["Yarn basket","basket",39,32,30],["Paint pot","cup",14,14,16],
		["Art trolley","cart",52,43,86],["Studio bench","seat",125,40,48],["Sketchbook","book",30,24,5]],
	"Porch":[
		["Swing bench","swing",175,90,185],["Shoe rack","shelf",95,35,64],["Welcome mat","rug",84,52,3],
		["Porch rocker","chair",69,89,102],["Boot basket","basket",72,46,35]],
	"Garden":[
		["Gazebo","gazebo",230,210,250],["Bird fountain","fountain",89,89,119],["Garden bridge","bridge",167,87,55],
		["Rose arch","arch",135,47,214],["Picket fence","fence",150,17,80],["Flower bed","plant",130,58,64],
		["Picnic table","table",166,87,76],["Patio seat","chair",57,55,82],["Lily pond","pond",155,130,7],
		["Flagstone path","path",110,65,4],["Topiary","plant",59,59,137]],
	"Wall decorations":[
		["Portrait","frame",52,7,68],["Landscape","frame",88,8,52],["Clock","clock",46,10,46],
		["Vanity mirror","mirror",58,9,82],["Peg rail","rail",83,16,18],["Wall cubby","shelf",78,28,47]],
	"Lighting":[
		["Reading lamp","lamp",42,42,152],["Bedside lamp","lamp",30,30,45],["Garden lantern","lantern",38,38,97],
		["Desk light","lamp",25,25,39],["Carriage light","lantern",24,24,41]],
	"Textiles":[
		["Runner","rug",195,67,3],["Round carpet","circle",160,160,4],["Quilt","rug",173,138,5],
		["Floor pillow","pillow",65,65,21],["Bolster","pillow",78,30,24]],
	"Accessories":[
		["Perfume","bottle",11,9,15],["Cosmetic case","chest",24,16,13],["Notebook","book",19,15,3],
		["Storybooks","book",22,17,18],["Berry cake","cake",22,22,16],["Bud vase","plant",15,15,29],
		["Jam preserve","jar",12,12,14],["Ring tray","plate",14,12,3],["Cotton basket","basket",22,18,14],["Plush cub","bear",23,20,28]]
}

const ADDITIONS={
	"Kitchen":[["Drop leaf counter","fold",122,82,112]],
	"Nursery":[["Dollhouse","dollhouse",84,36,78],["Pram","pram",66,93,99]],
	"Garden":[["Mailbox","mail",57,49,116],["Flower hedge","hedge",132,54,81]],
	"Porch":[["Welcome sign","sign",78,39,118]],
	"Wall decorations":[["Roman blind","blind",111,14,123],["Sliding sash","window",125,18,114]],
	"Textiles":[["Pleated curtain","curtain",140,22,135],["Privacy screen","partition",136,32,161]]
}

const More=preload("res://scene/cottage_more.gd")

static func entries()->Dictionary:
	var result={}
	var groups=FAMILIES.duplicate(true)
	for category in ADDITIONS:groups[category].append_array(ADDITIONS[category])
	var order=[]
	for category in groups:
		for row in groups[category]:order.append([category,row])
	# Newer families go last: a piece's colours follow from its place in line.
	for category in More.ROWS:
		for row in More.ROWS[category]:order.append([category,row])
	for pair in order:
			var category:String=pair[0]
			var row:Array=pair[1]
			for shape in 4:
				var id:String="home_"+row[0].to_snake_case()+"_"+str(shape)
				var theme:int=(result.size()*7)%THEMES.size()
				var kind:String=row[1]
				var w:float=row[2]*.01
				var d:float=row[3]*.01
				var h:float=row[4]*.01
				var mount="wall" if category=="Wall decorations" or kind=="curtain" else ("table" if h<.5 and w<.5 else "floor")
				var flat=kind in ["washer","round","table","chest","book","shelf","cart","seat","plate","path","rug","circle","fridge","cabinet"]
				var action="drawer" if kind in ["fridge","cabinet","oven","chest","basket"] else ("lamp" if category=="Lighting" else "none")
				if kind in ["blind","curtain","window","fold"]:action=kind
				var travel=.19 if action=="drawer" else 0.0
				var label:String=["Classic","Fluted","Petal","Lattice"][shape]+" "+row[0]
				var tint=Color(TINTS[theme])
				result[id]={"id":id,"name":label,"category":category,"size":Vector2(w,d+travel),"travel":travel,"height":h,"mount":mount,
					"surface_height":h if flat else 0.0,"surface_size":Vector2(w,d)*(.66 if kind in ["round","plate","circle"] else .9) if flat else Vector2.ZERO,
					"surface_offset":Vector2(0,-travel*.5),"interactive":action,"thumbnail_color":tint,"thumbnail_key":id,
					"thumbnail_path":"","blocks_walk":kind not in ["path","rug","circle","pond"],"blocks_navigation":kind not in ["path","rug","circle","pond"],"kind":kind,"shape":shape,"trays":shape+2 if kind=="chest" else 1,"collection":THEMES[theme],"hue":HUES[theme],
					"material":material_family(kind)}
	return result

# Geometry is authored in a unit envelope. The existing catalog baker handles
# normals, indexed batching and per-part colour regions for all sections.
var offset:Vector3
var scale3:Vector3
var body
var moving
var bulb
var primitive:Callable
var colors:Array
var shape:int

# Older saves can pin decals to the exact triangles of the first cottage release.
var original:=false

func part(x,y,z,w,h,d,slot:=0,mesh:="box",target=null,rotation:=Vector3.ZERO):
	var batch=body if target==null else target
	if not original and mesh=="ball" and maxf(w,maxf(h,d))<.39:mesh="seed"
	batch.use_part(["body","trim","wood","metal","bulb"][slot])
	batch.add(primitive.call(mesh),Vector3(x,y,z)*scale3+offset,Vector3(w,h,d)*scale3,colors[slot],rotation)

func legs(top:float):
	for x in [-.39,.39]:
		for z in [-.38,.38]:
			part(x,top/2,z,.105,top,.105,2,"disk" if shape%2 else "box")
			if shape>0:part(x,.06,z,.15,.12,.15,3,"ball")
	if shape==3:
		for x in [-.39,.39]:part(x,top*.36,0,.07,.08,.82,2)

func panel(y:float,h:float,depth:float):
	part(0,y,0,1,h,depth,0,"box")
	for i in shape+2:
		var x=(i+.5)/(shape+2)-.5
		part(x,y,depth*.46,.65/(shape+2),h*.77,.055,1,"ball" if shape==2 else "box")

func bake(def:Dictionary,b,m,l,source:Callable,palette:Array):
	body=b
	moving=m
	bulb=l
	primitive=source
	scale3=Vector3(def.size.x,def.height,def.size.y-def.travel)
	offset=Vector3(0,0,-def.travel*.5)
	shape=def.shape
	colors=[Color(palette[0]).lerp(def.thumbnail_color,.46),Color(palette[2]),Color(palette[3]),Color(palette[5]),Color("#FFF2C0")]
	var k:String=def.kind
	var n=shape+2
	var rim="disk" if shape in [1,2] else "box"
	match k:
		"blind","curtain","window":
			part(0,.50,-.38,1,1,.21,2)
			part(0,.5,-.26,.88,.88,.1,1)
			for i in n:
				part((i+.5)/n-.5,.5,-.17,.033,.88,.08,3)
			part(0,.53,-.16,.91,.04,.09,2)
			part(0,.95,.11,.99,.09,.36,3)
			if k=="window":
				part(-.22,.48,.04,.43,.86,.19,0,"box",moving)
				part(-.06,.48,.21,.05,.17,.25,3,"box",moving)
			elif k=="curtain":
				for i in n+4:part((i+.5)/(n+4)-.5,.46,.23,.99/(n+4),.91,.38,i%2,"box",moving)
			else:
				for i in n+4:part(0,(i+.5)*.9/(n+4),.2,.94,.81/(n+4),.36,i%2,"box",moving)
		"partition":
			for i in n:
				var x=(i+.5)/n-.5
				part(x,.50,0,.98/n,1,.34,2)
				part(x,.52,0,.82/n,.88,.4,0)
				part(x,.74,.27,.54/n,.16,.14,1,"ball")
				part(x,.04,0,.76/n,.08,1,3)
		"fold":
			for x in [-.39,.39]:part(x,.34,-.22,.09,.68,.11,2)
			part(0,.67,-.22,1,.07,.55,1)
			part(0,.67,.22,1,.07,.43,0,"box",moving)
			for i in n:part((i+.5)/n-.5,.62,-.21,.7/n,.08,.46,3)
		"dollhouse":
			part(0,.43,-.4,.94,.84,.14,0)
			for x in [-.44,0,.44]:part(x,.41,0,.06,.82,.84,2)
			for i in n:part(0,.8*i/n+.04,0,1,.08,.9,1)
			part(0,.89,0,1,.22,1,0,"wedge")
			part(.31,.9,0,.11,.2,.16,3)
		"mail":
			part(0,.33,0,.13,.66,.17,2)
			part(0,.06,0,.54,.12,.6,1)
			part(0,.78,0,.75,.38,.92,0)
			part(0,.93,0,.81,.14,.99,1,"ball")
			part(0,.82,.46,.55,.048,.08,2)
			for i in n:part((i+.5)*.6/n-.3,.71,.46,.47/n,.05,.08,3)
		"hedge":
			part(0,.18,0,1,.36,1,2)
			for i in n+2:
				var x=(i+.5)/(n+2)-.5
				part(x,.64,0,.98/(n+2),.72,.96,0,"ball")
				part(x,.69,.44,.4/(n+2),.15,.11,1,"ball")
		"sign":
			part(0,.48,0,.11,.95,.29,2)
			part(0,.07,0,.57,.14,.98,1)
			part(0,.78,0,1,.36,.42,0)
			for i in n:part((i+.5)*.72/n-.36,.78,.24,.42/n,.1,.19,3,"ball")
		"pram":
			for x in [-.33,.33]:
				for z in [-.28,.28]:part(x,.15,z,.16,.3,.29,2,"ball")
			part(0,.46,0,.87,.49,.91,0,"ball")
			part(0,.68,-.21,.94,.64,.55,1,"ball")
			for i in n:part((i+.5)*.62/n-.31,.58,.31,.51/n,.11,.1,3,"ball")
		"bed","canopy","crib":
			var level=.23 if k=="canopy" else .46
			legs(level)
			part(0,level,0,1,.11,.98,2)
			part(0,level+.1,0,.95,.14,.91,1)
			part(0,level+.16,.14,.96,.12,.64)
			for i in n:part((i+.5)/n-.5,level+.2,-.29,.92/n,.14,.26,1,"ball")
			if k=="canopy":
				for x in [-.46,.46]:
					for z in [-.46,.46]:part(x,.5,z,.055,1,.055,2,"disk")
				panel(.95,.1,1)
			elif k=="crib":
				for x in [-.47,.47]:
					for i in n+5:part(x,.70,(i+.5)/(n+5)-.5,.045,.55,.045,2,"box" if original else "flat")
					part(x,.97,0,.06,.06,1,3)
			else:
				for i in n:part((i+.5)/n-.5,.62,-.44,.98/n,.76,.12,0,"ball")
		"chair","seat","table","round","vanity","swing","cart":
			var top=.92 if k in ["seat","table","round","cart"] else .46
			var sink:float=.35 if k=="swing" and not original else 0. # leaves headroom under the roof
			top-=sink
			if k=="round":
				part(0,.07,0,.64,.14,.64,2,"disk")
				part(0,.48,0,.19,.90,.19,2,"disk")
				for i in n:part(0,.2+i*.12,0,.32,.08,.32,3,"disk")
				part(0,.94,0,1,.12,1,0,"disk")
			else:
				legs(top)
				panel(top,.16,.96)
			if k=="cart":
				part(0,.28,0,.96,.08,.94,1)
				for x in [-.39,.39]:
					for z in [-.38,.38]:part(x,.09,z,.18,.18,.18,3,"ball")
			if k=="vanity":
				part(0,.75,-.41,.72,.5,.12,3,"ball")
				part(0,.75,-.37,.64,.44,.09,1,"ball")
			if k in ["chair","swing"]:
				for i in n:part((i+.5)/n-.5,.70-sink,-.41,.88/n,.60,.13,2,rim)
				part(0,.58-sink,.04,.94,.14,.84,1,"ball")
				if k=="swing":
					for x in [-.46,.46]:part(x,.7-sink*.5,0,.05,.56+sink,.05,3,"disk")
					part(0,.96,0,1,.08,1,1)
		"fridge","cabinet","oven","chest","basket","shelf":
			if original:
				part(0,.5,-.46,.98,1,.08,2)
				for x in [-.46,.46]:part(x,.5,0,.08,1,.86,0)
				for i in n+1:part(0,.04+.92*i/n,0,1,.08,.90,1)
			else:
				part(0,.5,-.46,.976,.965,.08,2)
				for x in [-.46,.46]:part(x,.5,0,.08,.954,.86,0)
				for i in n+1:part(0,.04+.92*i/n,0,1 if i in [0,n] else .874,.08,.90,1)
			if k!="shelf":
				for i in n:
					var y=(i+.5)/n
					if original:
						part(0,y,.41,.91,.94/n,.08,0,"box",moving)
					else:
						part(0,y,.424,.914,.91/n,.054,0,"box",moving)
					part(0,y,.47,.32,.042,.06,3,rim,moving)
					part(0,y,.03,.85,.03,.78,2,"box",moving)
				if k=="oven":
					part(0,.4,.46,.7,.38,.06,2,"box",moving)
					for x in [-.24,.24]:part(x,.99,0,.4,.02,.48,3,"disk")
				if k=="fridge":part(-.35,.75,.46,.07,.37,.08,1,"box",moving)
				if k=="basket":
					for i in n+3:part((i+.5)/(n+3)-.5,.5,.46,.044,.96,.06,2,"box",moving)
		"tub","sink","pond","plate","rug","circle","path","pillow":
			var form="disk" if k in ["circle","plate","pond","tub"] else ("ball" if k=="pillow" else "box")
			var y=.7 if k=="sink" else 1.0
			if not original and k in ["pond","sink","tub"]:colors[1]=Color("#83d5db")
			if k=="sink":
				legs(.65)
				part(0,.81,-.4,.08,.38,.09,3)
				part(0,.96,-.28,.08,.08,.28,3)
			if original:
				part(0,y*.47,0,1,y*.94,1,0,form)
				part(0,y*.92,0,.87,y*.16,.83,1,form)
			else:
				if k=="sink":
					part(0,.305,0,.961,.59,.94,0)
					for side in [-1,1]:
						part(.231*side,.316,.454,.431,.46,.043,1)
						part(.231*side,.312,.455,.364,.372,.039,0)
						part(.094*side,.423,.485,.069,.056,.03,3,"ball")
						part(.401*side,.585,0,.146,.113,.99,1)
					part(0,.603,0,1,.086,.975,2)
				else:
					part(0,y*.463,0,1,y*.926,1,0,form)
				part(0,y*.905,0,.87,y*.119,.83,1,form)
			for i in n:
				var pos=(i+.5)/n*.66-.33
				if original:
					part(pos,y*.98,0,.54/n,.04,.48 if k!="path" else .73,3 if k=="path" else 0,form)
				else:
					part(pos,y*.963,0,.54/n,.04,.48 if k!="path" else .73,3 if k=="path" else 0,form)
			if k in ["rug","circle","pond","path","plate"]:
				for i in n:
					var x=(i+.5)/n*.62-.31
					if original:
						part(x,.985,0,.41/n,.03,.48 if shape%2 else .2,3,"disk" if shape>=2 else "box")
					else:
						part(x,.966,0,.41/n,.03,.48 if shape%2 else .2,3,"disk" if shape>=2 else "box")
		"cup","jar","bottle","pot","cake","plant","tower","fountain":
			var v=.46 if k in ["plant","fountain","tower"] else .76
			part(0,v*.5,0,.66,v,.84,0,"pot" if k=="plant" else "disk")
			for i in n:part(0,v*(i+.5)/n,0,.72,.05,.87,1,"disk")
			if k in ["pot","cup"]:
				part(.32,.42,0,.34,.49,.14,3,"ring",null,Vector3(PI/2,0,0))
				part(0,.79,0,.7,.08,.85,1,"disk")
				if k=="cup":part(0,.835,0,.59,.02,.7,2,"disk")
				if k=="pot":
					part(-.35,.64,0,.3,.24,.24,0,"ball")
					part(0,.92,0,.2,.16,.2,3,"ball")
			elif k=="cake":
				part(0,.8,0,.84,.16,.96,1,"disk")
				for i in n+2:
					var angle=TAU*i/(n+2)
					part(.32*cos(angle),.91,.32*sin(angle),.13,.18,.13,0,"ball")
			elif k=="plant":
				for i in n+1:
					var x=(i*.8/n)-.4
					part(x,.61,0,.03,.47,.04,2)
					part(x,.8,0,.19,.4,.5,0,"ball")
					part(x,.77,.24,.11,.16,.15,3,"ball")
			elif k in ["tower","fountain"]:
				for i in n:part(0,.46+.5*(i+.5)/n,0,1-.72*i/n,.5/n,.98-.72*i/n,i%3,"disk")
			else:
				part(0,.83,0,.33 if k=="bottle" else .74,.14,.74,1,"disk")
				part(0,.94,0,.27,.12,.31,3,rim)
		"bear":
			part(0,.34,0,.65,.66,.76,0,"ball")
			part(0,.69,0,.79,.5,.84,0,"ball")
			for sign_x in [-1,1]:
				part(.31*sign_x,.88,0,.27,.24,.33,1,"ball")
				part(.16*sign_x,.72,.37,.08,.08,.08,2,"ball")
				part(.32*sign_x,.15,.15,.34,.3,.52,1,"ball")
			for i in n:part(0,.24+.05*i,.38,.08,.04,.09,3,"ball")
		"lamp","lantern":
			part(0,.07,0,.72,.14,.72,2,rim)
			part(0,.39,0,.13,.68,.13,3,"disk")
			for i in n:part(0,.21+.07*i,0,.31,.06,.31,0,rim)
			part(0,.84,0,1,.32,1,0,"shade" if k=="lamp" else "box")
			part(0,.68,0,.64,.28,.64,4,"ball",bulb)
		"gazebo","arch","bridge","fence","ladder","easel":
			var span=.42 if k!="fence" else .04
			var post=.77 if not original and k in ["gazebo","arch"] else .94
			for x in [-.44,.44]:
				for z in [-span,span]:part(x,post*.5,z,.1,post,.11,2,rim)
			if original and k in ["gazebo","arch"]:
				part(0,.88,0,1,.24,1,0,"cone" if k=="gazebo" else "box")
			elif k=="gazebo":
				part(0,.852,0,1,.248,1,0,"cone")
				part(0,.968,0,.076,.064,.076,3,"ball")
			elif k=="arch":
				for i in 15:
					var t=PI*i/14
					part(.426*cos(t),.73+.209*sin(t),0,.139,.111,.929,0,"ball")
			if k=="bridge":part(0,.12,0,1,.24,1,2)
			if k=="easel":part(0,.61,.31,.82,.68,.12,1)
			if k in ["fence","bridge"]:
				for i in n+3:part((i+.5)/(n+3)-.5,.5,span,.085,1,.11,0)
				part(0,.63,span,1,.1,.14,1)
			elif original or k in ["ladder","easel"]:
				for i in n:part(0,.1+i*.72/n,-span,.96,.07,.12,1)
		"mirror","clock","frame","rail","book":
			if k=="book":
				for i in n:
					part(0,(i+.5)/n,0,.96,.96/n,.92,i%3)
					part(0,(i+.5)/n,.46,.87,.68/n,.06,1)
			else:
				var form="ball" if k in ["clock","mirror"] else "box"
				part(0,.5,-.16,1,1,.68,2,form)
				part(0,.5,0,.87,.86,.58,1,form)
				for i in n:part((i+.5)/n*.72-.36,.42,.31,.1,.16,.34,0,"ball")
				if k=="clock":
					part(0,.65,.34,.04,.32,.14,2)
					part(.12,.5,.34,.26,.04,.14,2)
	# Distinct silhouettes and functional details on the larger pieces.
	match k:
		"canopy":
			for x in [-.46,.46]:
				part(x,.73,-.38,.08,.47,.22,1)
				part(x,.68,-.38,.08,.05,.23,3)
			for i in n+3:part((i+.5)/(n+3)-.5,.91,.45,.97/(n+3),.12,.07,1,"ball")
		"chair":
			part(0,.94,-.43,.99,.11,.13,0)
			if "rocker" in def.id:
				for x in [-.39,.39]:part(x,.058,0,.11,.105,1,2,"ball")
		"cabinet":
			if original:
				part(0,.5,.47,.028,.95,.04,1,"box",moving)
			else:
				part(0,.5,.464,.028,.95,.04,1,"box",moving)
			for x in [-.08,.08]:part(x,.5,.467,.052,.19,.062,3,"disk",moving)
		"fridge":
			part(0,.72,.452,.89,.025,.042,1,"box",moving)
			for i in 3:part(.11+i*.098,.84-i*.021,.464,.075,.038,.058,2+i%2,"ball",moving)
		"oven":
			for i in 4:part(i*.19-.29,.85,.465,.087,.079,.06,2,"ball",moving)
		"tub":
			if original:
				part(0,.965,0,.76,.067,.69,3,"disk")
			else:
				part(0,.964,0,.76,.039,.69,1,"disk")
			for i in n:part(i*.11-.24,.971,.12,.1,.056,.18,1,"ball")
		"lamp","lantern":
			for i in n+2:
				var t=TAU*i/(n+2)
				part(.39*cos(t),.7,.39*sin(t),.095,.072,.095,1,"ball")
		"gazebo","arch":
			for x in [-.44,.44]:
				part(x,.09,0,.12,.18,.94,1)
				for i in n+1:part(x,.40,(i+.5)*.8/(n+1)-.4,.07,.52,.052,3)
				part(x,.68,0,.1,.06,.93,1)
			if original or k=="gazebo":part(0,.76,.42,.96,.055,.11,2)
		"bridge":
			for i in n+4:
				part((i+.5)/(n+4)-.5,.29,0,.92/(n+4),.1,.94,1)
			part(0,.84,-.42,1,.13,.12,2)
		"plant":
			for i in n+1:part(i*.8/n-.4,.8,.303,.055,.08,.07,1,"ball")
		"bear":
			part(0,.62,.404,.28,.16,.17,1,"ball")
			part(0,.65,.47,.105,.072,.05,2,"ball")
			for x in [-.34,.34]:part(x,.4,0,.29,.32,.51,0,"ball")
		"frame":
			part(-.21,.68,.32,.25,.22,.16,3,"ball")
			part(.14,.33,.33,.51,.24,.14,2,"ball")
		"mirror":
			part(-.11,.66,.28,.06,.24,.06,3,"ball")
		"book":
			part(-.33,.5,0,.11,1,.96,2)
		"fountain":
			part(0,.29,0,.97,.15,.97,1,"pot")
			part(0,.94,0,.22,.12,.22,3,"ball")


	if More.new().has_method(k):More.new().build(def,self)
	elif not original:preload("res://scene/cottage_stitch.gd").new().garnishes(def,self)

static func material_family(kind:String)->String:
	if kind in ["bed","canopy","pillow","rug","circle","curtain","bear","seat","bunk","cloudbed","sofa","beanbag","tent","hammock"]:return "Fabric"
	if kind in ["lamp","lantern","fridge","oven","fold","cart","washer","vending","gramophone","arcade","candy","clawcab","pinball","popcart","sewtable"]:return "Metal"
	if kind in ["mirror","frame","window","bottle","jar","aquarium"]:return "Glass"
	if kind in ["cup","pot","plate","sink","tub","fountain","shower","toilet","basin"]:return "Ceramic"
	if kind in ["pond","path","plant","hedge"]:return "Garden stone"
	if kind in ["cake","book","tower","tv","trampoline","slide","ballpit","airhockey","dancefloor","kartseat","painteasel","yarnnook","mooncradle","canfountain","photobooth","backdrop","albumtable"]:return "Mixed"
	return "Wood"
