extends RefCounted
## Small handmade things for the standing models: held in a paw, or brought out
## by one move. Each is a list of [shape, colour part, position, size, degrees].
## Shapes: s ball, b box, c tapered tube (top radius, bottom radius, height),
## t ring (outer, inner), h heart, a star (width, height, depth).
# Things she can keep holding, in menu order.
const HELD := {
	"tea":["Teacup"],"flower":["Daisy"],"wand":["Star wand"],"lantern":["Lantern"],"book":["Storybook"],"teddy":["Teddy"],
	"basket":["Berry basket"],"balloon":["Heart balloon"],"umbrella":["Umbrella"],"camera":["Toy camera"],"lollipop":["Lollipop"],"watering_can":["Watering can"],
}
const COLORS := {
	"snapshot":{"paper":"#FFF9EA","sky":"#9DCEDE","hill":"#9CB593","hood":"#DB7797","cream":"#FFF1D7","ink":"#664252","gold":"#E9B95D"},
	"tea":{"cup":"#FFF0D9","tea":"#A76D4E","trim":"#D899AC"},
	"flower":{"stem":"#7FA886","petals":"#FFF7EC","center":"#F0BE5A"},
	"wand":{"stick":"#F6D9E2","star":"#F6CF6B","bow":"#D899AC"},
	"lantern":{"frame":"#8A6A5A","light":"#FFE3A0","ring":"#D5A662"},
	"book":{"cover":"#B5657F","pages":"#FFF6E4","heart":"#F6CF6B"},
	"teddy":{"fur":"#D9A577","muzzle":"#F1D0A9","eyes":"#5A4048","bow":"#D899AC"},
	"basket":{"wicker":"#C6925E","cloth":"#FFF0F3","berries":"#D9536B"},
	"balloon":{"balloon":"#EF8FA8","string":"#FFF6E4"},
	"umbrella":{"canopy":"#9CC7DD","trim":"#FFF6E4","handle":"#A9745A"},
	"camera":{"body":"#F2B6C4","lens":"#4F5B73","trim":"#FFF6E4"},
	"lollipop":{"candy":"#F08BA6","swirl":"#FFF6E4","stick":"#FFF0D9"},
	"watering_can":{"can":"#8FC1B5","trim":"#FFF0D9"},
	"cookie":{"cookie":"#D9A25F","chips":"#6B4636"},
	"letter":{"paper":"#FFF6E4","seal":"#D9536B","ink":"#8A6A5A"},
	"ball":{"ball":"#F2A9BC","band":"#FFF6E4","dots":"#A4C4B3"},
	"gift":{"box":"#A9D3C4","ribbon":"#E27D95"},
	"bubble_wand":{"wand":"#9CC7DD"},
	"bowl":{"bowl":"#9CC7DD","batter":"#FFE9B8","spoon":"#A9745A"},
	"plane":{"paper":"#FDFBF5","fold":"#C9DCE8"},
	"drum":{"shell":"#D9536B","skin":"#FFF6E4","trim":"#F6CF6B"},
	"popper":{"cone":"#B79BD9","stripe":"#F6CF6B"},
	"cake":{"sponge":"#F3CFA2","icing":"#FFE3EA","berry":"#D9536B","plate":"#FFFFFF"},
	"paper":{"paper":"#B9D8EA","fold":"#FDFBF5"},
	"yarn":{"yarn":"#E79AB0","needles":"#C6925E","knit":"#FFE3EA"},
}
# Offset from the paw, tilt in degrees (x, y, and z leaning away from her head).
const PLACE := {
	"tea":[Vector3(0,.02,.03),Vector3.ZERO],"flower":[Vector3(0,.03,.02),Vector3(14,0,-20)],"wand":[Vector3(0,.04,.02),Vector3(16,0,-24)],
	"lantern":[Vector3(0,-.10,.03),Vector3.ZERO],"book":[Vector3(0,.03,.04),Vector3(-24,0,0)],"teddy":[Vector3(0,.0,.05),Vector3(0,0,-6)],
	"basket":[Vector3(0,-.10,.03),Vector3.ZERO],"balloon":[Vector3(0,.0,.02),Vector3(4,0,-26)],"umbrella":[Vector3(0,.02,.02),Vector3(6,0,-30)],
	"camera":[Vector3(0,.02,.05),Vector3.ZERO],"lollipop":[Vector3(0,.03,.02),Vector3(14,0,-20)],"watering_can":[Vector3(0,-.05,.05),Vector3.ZERO],
}
const PARTS := {
	# A physical contact print with a cream border, a blush hood portrait, and a signed heart.
	"snapshot":[
		["b","paper",Vector3.ZERO,Vector3(.132,.158,.005),Vector3.ZERO],
		["b","sky",Vector3(0,.011,.003),Vector3(.112,.108,.003),Vector3.ZERO],
		["s","hill",Vector3(.003,-.015,.005),Vector3(.105,.052,.003),Vector3.ZERO],
		["s","hood",Vector3(-.015,.022,.006),Vector3(.012,.042,.005),Vector3(0,0,12)],
		["s","hood",Vector3(.018,.020,.006),Vector3(.011,.036,.005),Vector3(0,0,-30)],
		["s","hood",Vector3(0,.002,.007),Vector3(.055,.043,.005),Vector3.ZERO],
		["s","cream",Vector3(0,0,.010),Vector3(.044,.026,.004),Vector3.ZERO],
		["s","ink",Vector3(-.010,.002,.012),Vector3(.004,.006,.002),Vector3.ZERO],
		["s","ink",Vector3(.010,.002,.012),Vector3(.004,.006,.002),Vector3.ZERO],
		["s","gold",Vector3(0,-.003,.013),Vector3(.006,.004,.002),Vector3.ZERO],
		["h","hood",Vector3(.034,-.060,.004),Vector3(.018,.016,.002),Vector3(0,0,-9)]],
	"tea":[["c","cup",Vector3.ZERO,Vector3(.05,.032,.07),Vector3.ZERO],["c","tea",Vector3(0,.031,0),Vector3(.046,.046,.01),Vector3.ZERO],["t","trim",Vector3(0,.035,0),Vector3(.053,.046,0),Vector3.ZERO],["t","cup",Vector3(.055,0,0),Vector3(.026,.017,0),Vector3(90,0,0)],["h","trim",Vector3(0,-.002,.043),Vector3(.03,.028,.01),Vector3(-14,0,0)]],
	"flower":[["c","stem",Vector3(0,-.02,0),Vector3(.006,.006,.17),Vector3.ZERO],["s","stem",Vector3(.022,-.03,0),Vector3(.045,.012,.022),Vector3(0,0,30)],["ring6","petals",Vector3(0,.075,.006),Vector3(.036,.046,.016),Vector3.ZERO],["s","center",Vector3(0,.075,.013),Vector3(.036,.036,.022),Vector3.ZERO]],
	"wand":[["c","stick",Vector3(0,-.01,0),Vector3(.007,.008,.18),Vector3.ZERO],["a","star",Vector3(0,.11,0),Vector3(.105,.105,.028),Vector3.ZERO],["s","bow",Vector3(-.018,.055,.01),Vector3(.034,.022,.014),Vector3(0,0,-20)],["s","bow",Vector3(.018,.055,.01),Vector3(.034,.022,.014),Vector3(0,0,20)]],
	"lantern":[["t","ring",Vector3(0,.085,0),Vector3(.030,.023,0),Vector3(90,0,0)],["c","frame",Vector3(0,.045,0),Vector3(.014,.045,.03),Vector3.ZERO],["c","light",Vector3(0,-.005,0),Vector3(.036,.036,.07),Vector3.ZERO],["c","frame",Vector3(0,-.046,0),Vector3(.045,.045,.014),Vector3.ZERO],["bars","frame",Vector3(0,-.005,0),Vector3(.008,.07,.038),Vector3.ZERO]],
	"book":[["b","cover",Vector3(0,0,-.012),Vector3(.13,.16,.007),Vector3.ZERO],["b","pages",Vector3(0,0,0),Vector3(.12,.148,.018),Vector3.ZERO],["b","cover",Vector3(0,0,.012),Vector3(.13,.16,.007),Vector3.ZERO],["h","heart",Vector3(0,.01,.018),Vector3(.055,.05,.008),Vector3.ZERO]],
	"teddy":[["s","fur",Vector3(0,-.045,0),Vector3(.09,.10,.075),Vector3.ZERO],["s","fur",Vector3(0,.03,.005),Vector3(.095,.085,.08),Vector3.ZERO],["s","fur",Vector3(-.038,.066,0),Vector3(.036,.036,.02),Vector3.ZERO],["s","fur",Vector3(.038,.066,0),Vector3(.036,.036,.02),Vector3.ZERO],["s","fur",Vector3(-.05,-.03,.01),Vector3(.036,.062,.036),Vector3(0,0,-24)],["s","fur",Vector3(.05,-.03,.01),Vector3(.036,.062,.036),Vector3(0,0,24)],["s","fur",Vector3(-.03,-.09,.022),Vector3(.042,.042,.055),Vector3.ZERO],["s","fur",Vector3(.03,-.09,.022),Vector3(.042,.042,.055),Vector3.ZERO],["s","muzzle",Vector3(0,.018,.04),Vector3(.04,.03,.022),Vector3.ZERO],["s","eyes",Vector3(-.022,.04,.042),Vector3(.010,.012,.006),Vector3.ZERO],["s","eyes",Vector3(.022,.04,.042),Vector3(.010,.012,.006),Vector3.ZERO],["s","eyes",Vector3(0,.025,.052),Vector3(.013,.009,.006),Vector3.ZERO],["s","bow",Vector3(-.016,-.012,.04),Vector3(.03,.02,.012),Vector3(0,0,-18)],["s","bow",Vector3(.016,-.012,.04),Vector3(.03,.02,.012),Vector3(0,0,18)]],
	"basket":[["c","wicker",Vector3(0,-.01,0),Vector3(.062,.046,.065),Vector3.ZERO],["t","wicker",Vector3(0,.022,0),Vector3(.069,.056,0),Vector3.ZERO],["t","wicker",Vector3(0,.03,0),Vector3(.064,.055,0),Vector3(90,0,0)],["c","cloth",Vector3(0,.018,0),Vector3(.058,.058,.012),Vector3.ZERO],["ring6","berries",Vector3(0,.030,0),Vector3(.034,.034,.034),Vector3(90,0,0)]],
	"balloon":[["c","string",Vector3(0,.09,0),Vector3(.0025,.0025,.26),Vector3.ZERO],["h","balloon",Vector3(0,.29,0),Vector3(.17,.16,.07),Vector3.ZERO],["c","balloon",Vector3(0,.215,0),Vector3(.004,.011,.014),Vector3.ZERO]],
	"umbrella":[["c","handle",Vector3(0,.09,0),Vector3(.006,.006,.27),Vector3.ZERO],["t","handle",Vector3(.016,-.045,0),Vector3(.022,.011,0),Vector3(90,0,0)],["c","canopy",Vector3(0,.225,0),Vector3(.008,.15,.075),Vector3.ZERO],["t","trim",Vector3(0,.188,0),Vector3(.154,.144,0),Vector3.ZERO],["s","trim",Vector3(0,.268,0),Vector3(.02,.02,.02),Vector3.ZERO]],
	"camera":[["b","body",Vector3.ZERO,Vector3(.12,.078,.045),Vector3.ZERO],["b","trim",Vector3(0,.018,.001),Vector3(.122,.012,.047),Vector3.ZERO],["c","trim",Vector3(0,-.004,.028),Vector3(.030,.030,.016),Vector3(90,0,0)],["c","lens",Vector3(0,-.004,.036),Vector3(.022,.022,.012),Vector3(90,0,0)],["b","body",Vector3(0,.045,0),Vector3(.045,.016,.03),Vector3.ZERO],["h","trim",Vector3(.042,-.018,.025),Vector3(.018,.017,.006),Vector3.ZERO]],
	"lollipop":[["c","stick",Vector3(0,-.02,0),Vector3(.005,.005,.15),Vector3.ZERO],["c","candy",Vector3(0,.085,0),Vector3(.048,.048,.022),Vector3(90,0,0)],["t","swirl",Vector3(0,.085,.011),Vector3(.036,.028,0),Vector3(90,0,0)],["t","swirl",Vector3(0,.085,.011),Vector3(.019,.011,0),Vector3(90,0,0)]],
	"watering_can":[["c","can",Vector3.ZERO,Vector3(.042,.050,.08),Vector3.ZERO],["t","trim",Vector3(0,.04,0),Vector3(.046,.038,0),Vector3.ZERO],["t","trim",Vector3(0,.045,-.012),Vector3(.042,.032,0),Vector3(90,90,0)],["c","can",Vector3(0,.012,.07),Vector3(.009,.013,.09),Vector3(52,0,0)],["c","trim",Vector3(0,.042,.108),Vector3(.022,.010,.014),Vector3(52,0,0)]],
	"cookie":[["c","cookie",Vector3.ZERO,Vector3(.042,.042,.014),Vector3(90,0,0)],["ring6","chips",Vector3(0,0,.008),Vector3(.011,.011,.008),Vector3.ZERO]],
	"letter":[["b","paper",Vector3.ZERO,Vector3(.15,.11,.006),Vector3.ZERO],["b","ink",Vector3(-.01,.028,-.005),Vector3(.09,.006,.003),Vector3.ZERO],["b","ink",Vector3(0,.008,-.005),Vector3(.11,.006,.003),Vector3.ZERO],["h","seal",Vector3(0,0,.007),Vector3(.034,.032,.008),Vector3.ZERO]],
	"ball":[["s","ball",Vector3.ZERO,Vector3(.12,.12,.12),Vector3.ZERO],["t","band",Vector3.ZERO,Vector3(.063,.054,0),Vector3(0,0,24)],["ring6","dots",Vector3(0,.04,.032),Vector3(.014,.014,.014),Vector3.ZERO]],
	"gift":[["b","box",Vector3.ZERO,Vector3(.11,.085,.095),Vector3.ZERO],["b","ribbon",Vector3.ZERO,Vector3(.018,.087,.097),Vector3.ZERO],["b","ribbon",Vector3.ZERO,Vector3(.112,.087,.018),Vector3.ZERO],["s","ribbon",Vector3(-.022,.053,0),Vector3(.044,.024,.022),Vector3(0,0,-18)],["s","ribbon",Vector3(.022,.053,0),Vector3(.044,.024,.022),Vector3(0,0,18)]],
	"bubble_wand":[["c","wand",Vector3(0,-.01,0),Vector3(.006,.006,.11),Vector3.ZERO],["t","wand",Vector3(0,.075,0),Vector3(.034,.025,0),Vector3(90,0,0)]],
	"bowl":[["c","bowl",Vector3.ZERO,Vector3(.075,.042,.065),Vector3.ZERO],["c","batter",Vector3(0,.029,0),Vector3(.069,.069,.008),Vector3.ZERO],["c","spoon",Vector3(.03,.06,0),Vector3(.007,.007,.11),Vector3(0,0,-28)]],
	"plane":[["b","paper",Vector3(-.022,.004,0),Vector3(.05,.003,.12),Vector3(0,14,12)],["b","paper",Vector3(.022,.004,0),Vector3(.05,.003,.12),Vector3(0,-14,-12)],["b","fold",Vector3(0,-.010,0),Vector3(.004,.026,.12),Vector3.ZERO]],
	"drum":[["c","shell",Vector3.ZERO,Vector3(.065,.065,.07),Vector3.ZERO],["c","skin",Vector3(0,.036,0),Vector3(.062,.062,.006),Vector3.ZERO],["t","trim",Vector3(0,.034,0),Vector3(.070,.060,0),Vector3.ZERO],["t","trim",Vector3(0,-.034,0),Vector3(.070,.060,0),Vector3.ZERO]],
	"popper":[["c","cone",Vector3.ZERO,Vector3(.034,.006,.10),Vector3.ZERO],["t","stripe",Vector3(0,.047,0),Vector3(.038,.029,0),Vector3.ZERO],["t","stripe",Vector3(0,.012,0),Vector3(.027,.019,0),Vector3.ZERO]],
	"cake":[["c","plate",Vector3(0,-.042,0),Vector3(.082,.07,.01),Vector3.ZERO],["c","sponge",Vector3(0,-.008,0),Vector3(.058,.058,.058),Vector3.ZERO],["c","icing",Vector3(0,.026,0),Vector3(.056,.062,.022),Vector3.ZERO],["ring6","berry",Vector3(0,.042,0),Vector3(.020,.020,.020),Vector3(90,0,0)]],
	"paper":[["b","paper",Vector3(-.022,.012,0),Vector3(.055,.004,.055),Vector3(0,45,28)],["b","paper",Vector3(.022,.012,0),Vector3(.055,.004,.055),Vector3(0,45,-28)],["b","fold",Vector3(0,.004,.012),Vector3(.012,.028,.07),Vector3(-24,0,0)]],
	"yarn":[["s","yarn",Vector3(0,-.02,.012),Vector3(.075,.075,.075),Vector3.ZERO],["t","yarn",Vector3(0,-.02,.012),Vector3(.040,.033,0),Vector3(30,0,30)],["b","knit",Vector3(0,.035,0),Vector3(.09,.05,.012),Vector3.ZERO],["c","needles",Vector3(-.02,.06,.01),Vector3(.004,.004,.15),Vector3(0,0,48)],["c","needles",Vector3(.02,.06,.01),Vector3(.004,.004,.15),Vector3(0,0,-48)]],
}

## Every mesh of the prop is named after the colour part it belongs to.
static func build(id:String)->Node3D:
	var out:=Node3D.new()
	var mats:={}
	for part in COLORS[id]:mats[part]=_material(Color(COLORS[id][part]),part)
	for row in PARTS[id]:
		if row[0]=="ring6":
			var turn:=Basis.from_euler(row[4]*PI/180.)
			for i in 6:
				var a:=TAU*i/6.
				_mesh(out,"s",mats[row[1]],row[2]+turn*(Vector3(sin(a),cos(a),0)*row[3].x*.95),row[3],Vector3(row[4].x,row[4].y,-rad_to_deg(a)))
		elif row[0]=="bars":
			for i in 4:
				var a:=TAU*(i+.5)/4.
				_mesh(out,"b",mats[row[1]],row[2]+Vector3(sin(a),0,cos(a))*row[3].z,Vector3(row[3].x,row[3].y,row[3].x),Vector3.ZERO)
		else:_mesh(out,row[0],mats[row[1]],row[2],row[3],row[4])
	return out

static func sprite(shape:String,color:Color,size:float)->Node3D:
	var out:=Node3D.new()
	_mesh(out,shape,_material(color,""),Vector3.ZERO,Vector3(size,size,size if shape=="s" else size*.3),Vector3.ZERO).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF # no smudges on faces
	return out

static func _material(color:Color,part:String)->StandardMaterial3D:
	var mat:=StandardMaterial3D.new()
	mat.resource_name=part
	mat.albedo_color=color
	mat.roughness=.85
	return mat

static func _mesh(parent:Node3D,shape:String,mat:Material,at:Vector3,size:Vector3,turn:Vector3)->MeshInstance3D:
	var out:=MeshInstance3D.new()
	match shape:
		"s":
			var m:=SphereMesh.new()
			m.radius=.5
			m.height=1.
			m.radial_segments=16
			m.rings=8
			out.mesh=m
			out.scale=size
		"b":
			var m:=BoxMesh.new()
			m.size=size
			out.mesh=m
		"c":
			var m:=CylinderMesh.new()
			m.top_radius=size.x
			m.bottom_radius=size.y
			m.height=size.z
			m.radial_segments=20
			m.rings=1
			out.mesh=m
		"t":
			var m:=TorusMesh.new()
			m.outer_radius=size.x
			m.inner_radius=size.y
			m.rings=20
			m.ring_segments=8
			out.mesh=m
		_:out.mesh=_flat(shape,size)
	out.position=at
	out.rotation_degrees=turn
	out.layers=2
	out.mesh.surface_set_material(0,mat)
	if parent:parent.add_child(out)
	return out

# A pillowy heart, star, flower, cloud or drop: an outline with a raised middle on both faces.
static func _flat(shape:String,size:Vector3)->ArrayMesh:
	var rim:=PackedVector2Array()
	if shape in ["h","heart"]:
		for i in 28:
			var a:=TAU*i/28.
			rim.append(Vector2(.5*pow(sin(a),3.),(13.*cos(a)-5.*cos(2.*a)-2.*cos(3.*a)-cos(4.*a))/29.+.09))
	elif shape in ["flower","cloud","drop"]:
		for i in 40:
			var a:=TAU*i/40.
			match shape:
				"flower":rim.append(Vector2(sin(a),cos(a))*(.39+.11*cos(a*5.)))
				"cloud":rim.append(Vector2(sin(a),cos(a)*.66)*(.42+.08*absf(cos(a*3.))))
				"drop":rim.append(Vector2(sin(a)*sin(a*.5)*.40,cos(a)*.5))
	else:
		for i in 10:rim.append(Vector2(sin(TAU*i/10.),cos(TAU*i/10.))*(.5 if i%2==0 else .25))
	var tool:=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for face:float in [1.,-1.]:
		for i in rim.size():
			var a:=rim[i]
			var b:=rim[(i+1)%rim.size()]
			for p in ([Vector3(0,0,.5),Vector3(a.x,a.y,.12),Vector3(b.x,b.y,.12)] if face>0. else [Vector3(0,0,-.5),Vector3(b.x,b.y,-.12),Vector3(a.x,a.y,-.12)]):tool.add_vertex(p*size)
			var side:=[Vector3(a.x,a.y,.12),Vector3(a.x,a.y,-.12),Vector3(b.x,b.y,.12)] if face>0. else [Vector3(b.x,b.y,.12),Vector3(a.x,a.y,-.12),Vector3(b.x,b.y,-.12)]
			for p in side:tool.add_vertex(p*size)
	tool.generate_normals()
	return tool.commit()
