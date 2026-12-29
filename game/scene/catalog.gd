extends RefCounted
## Original furnishings: stable definitions, metre-scale bottom-centred origins,
## immutable batched meshes, per-instance interaction and four palette choices.
## Row: id,label,category,x,z,height,mount,top_y,top_x,top_z,interaction,thumb,blocks_walk.
const ROWS := [
	["ribbon_stool","Ribbon stool","Furniture",.52,.42,.53,"floor",0.0,0.0,0.0,"none","#D4B9D8",true],
	["scallop_dresser","Scallop dresser","Furniture",.84,.98,.78,"floor",.78,.72,.47,"drawer","#D5A1AD",true],
	["petal_bed","Petal bed","Furniture",1.20,1.68,.88,"floor",0.0,0.0,0.0,"none","#DEABB6",true],
	["sewing_desk","Sewing desk","Furniture",.98,.58,.78,"floor",.78,.84,.45,"none","#D0AC93",true],
	["tea_table","Tea table","Furniture",.77,.66,.57,"floor",.57,.48,.39,"none","#B5C8A9",true],
	["window_bench","Window bench","Furniture",.98,.48,.64,"floor",0.454,.84,.25,"none","#E2B8C0",true],
	["bentwood_chair","Bentwood chair","Furniture",.58,.61,.83,"floor",0.0,0.0,0.0,"none","#C2B0D4",true],
	["blush_bookcase","Blush bookcase","Furniture",.73,.43,1.05,"floor",1.05,.61,.31,"none","#DAB6A5",true],
	["tulip_stand","Tulip stand","Furniture",.56,.56,.71,"floor",.71,.36,.36,"none","#B2C8B6",true],
	["berry_cushion","Berry cushion","Textiles",.62,.48,.29,"floor",0.0,0.0,0.0,"none","#E7A6B0",true],
	["star_pillow","Star pillow","Textiles",.53,.53,.24,"floor",0.0,0.0,0.0,"none","#E8C79A",true],
	["patchwork_rug","Patchwork rug","Textiles",1.30,1.04,.035,"floor",0.0,0.0,0.0,"none","#DDB3C2",false],
	["folded_quilt","Folded quilt","Textiles",.40,.32,.13,"table",0.0,0.0,0.0,"none","#C6BCD9",true],
	["honey_basket","Honey basket","Storage",.56,.50,.36,"floor",0.0,0.0,0.0,"none","#D8B98E",true],
	["ribbon_trunk","Ribbon trunk","Storage",.75,.49,.48,"floor",.48,.62,.32,"none","#C8A6B5",true],
	["hatbox","Hatbox","Storage",.35,.37,.31,"table",0.0,0.0,0.0,"none","#E6B5BB",true],
	["sewing_caddy","Sewing caddy","Storage",.41,.31,.34,"table",0.0,0.0,0.0,"none","#D8B8A1",true],
	["letter_rack","Letter rack","Storage",.37,.22,.37,"table",0.0,0.0,0.0,"none","#BFCCD3",true],
	["buttercup_lamp","Buttercup lamp","Lighting",.36,.36,.56,"table",0.0,0.0,0.0,"lamp","#E8CB9A",true],
	["mushroom_lamp","Mushroom lamp","Lighting",.41,.41,.42,"table",0.0,0.0,0.0,"lamp","#E1A3B0",true],
	["reading_floor_lamp","Reading floor lamp","Lighting",.47,.47,1.18,"floor",0.0,0.0,0.0,"lamp","#B9C9AD",true],
	["tea_cup","Rose teacup","Tiny things",.28,.22,.20,"table",0.0,0.0,0.0,"none","#E6B7C1",true],
	["teapot","Round teapot","Tiny things",.47,.30,.36,"table",0.0,0.0,0.0,"none","#C1D1BD",true],
	["cake_stand","Berry cake stand","Tiny things",.35,.35,.35,"table",0.0,0.0,0.0,"none","#E5B7A4",true],
	["strawberry_clock","Berry alarm clock","Tiny things",.33,.22,.37,"table",0.0,0.0,0.0,"none","#D7A0B1",true],
	["milk_bottle","Flower milk bottle","Tiny things",.21,.21,.32,"table",0.0,0.0,0.0,"none","#F2DEC2",true],
	["notebook","Ribbon notebook","Tiny things",.30,.23,.08,"table",0.0,0.0,0.0,"none","#C8B6D2",true],
	["jewelry_box","Pearl jewelry box","Tiny things",.32,.28,.25,"table",0.0,0.0,0.0,"none","#E5B8C1",true],
	["perfume_bottle","Petal perfume","Tiny things",.20,.19,.30,"table",0.0,0.0,0.0,"none","#D8C1DC",true],
	["spool_tray","Thread spool tray","Tiny things",.40,.21,.18,"table",0.0,0.0,0.0,"none","#C9D4BA",true],
	["daisy_pot","Daisy pot","Plants",.31,.31,.47,"table",0.0,0.0,0.0,"none","#E8D4A9",true],
	["tulip_planter","Tulip planter","Plants",.56,.32,.58,"floor",0.0,0.0,0.0,"none","#B9CEB0",true],
	["succulent_bowl","Succulent bowl","Plants",.34,.34,.23,"table",0.0,0.0,0.0,"none","#AFC9B4",true],
	["fern_pot","Fern pot","Plants",.55,.55,.71,"floor",0.0,0.0,0.0,"none","#A6C2AB",true],
	["embroidery_hoop","Flower embroidery","Wall decor",.45,.12,.48,"wall",0.0,0.0,0.0,"none","#D8B79B",true],
	["heart_clock","Heart clock","Wall decor",.46,.12,.48,"wall",0.0,0.0,0.0,"none","#E0B4C1",true],
	["scallop_shelf","Scallop shelf","Wall decor",.80,.29,.26,"wall",.26,.71,.23,"none","#D7B4A2",true],
	["botanical_frame","Botanical frame","Wall decor",.42,.12,.55,"wall",0.0,0.0,0.0,"none","#B8CCB6",true],
	["postcard_garland","Postcard garland","Wall decor",.84,.09,.32,"wall",0.0,0.0,0.0,"none","#D6BFD4",true],
	["peg_rail","Heart peg rail","Wall decor",.62,.15,.20,"wall",0.0,0.0,0.0,"none","#D6AEB7",true],
]
const PALETTES := [
	["#E4A9B6","#AFC8B3","#FFF0DA","#C59B81","#A46C80","#F1CB8E"],
	["#AFCCBE","#D7BBC8","#FFF0DB","#BBA58D","#729E98","#E8C791"],
	["#C6B9DD","#A9C8BD","#FAE9E1","#C1A1AC","#927BAD","#F2C59B"],
	["#F0CD9E","#D9B1BF","#FFF2D8","#C2A389","#C58A73","#ABC6AA"],
]
static var _definitions: Array[Dictionary] = []
static var _primitives := {}
static var _templates := {}
static var _materials := {}

class Builder:
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	func add(mesh: Mesh, center: Vector3, size: Vector3, color: Color, rotation := Vector3.ZERO) -> void:
		var arrays := mesh.surface_get_arrays(0)
		var transform := Transform3D(Basis.from_euler(rotation).scaled_local(size),center)
		var normal_matrix := transform.basis.inverse().transposed()
		var start := vertices.size()
		for point in arrays[Mesh.ARRAY_VERTEX]:
			vertices.append(transform*point)
		for normal in arrays[Mesh.ARRAY_NORMAL]:
			normals.append((normal_matrix*normal).normalized())
			colors.append(color)
		if arrays[Mesh.ARRAY_INDEX] and not arrays[Mesh.ARRAY_INDEX].is_empty():
			for index in arrays[Mesh.ARRAY_INDEX]:
				indices.append(start+index)
		else:
			for i in range(arrays[Mesh.ARRAY_VERTEX].size()):
				indices.append(start+i)
	func get_bottom() -> float:
		var bottom:=INF
		for vertex in vertices:
			bottom=minf(bottom,vertex.y)
		return bottom
	func shift_y(offset:float)->void:
		for i in range(vertices.size()):
			vertices[i].y+=offset
	func finish() -> ArrayMesh:
		if vertices.is_empty():
			return null
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = vertices
		arrays[Mesh.ARRAY_NORMAL] = normals
		arrays[Mesh.ARRAY_COLOR] = colors
		arrays[Mesh.ARRAY_INDEX] = indices
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		return mesh

static func get_defs() -> Array[Dictionary]:
	_init_defs()
	return _definitions.duplicate(true)

static func get_def(id: String) -> Dictionary:
	_init_defs()
	for def in _definitions:
		if def.id==id:
			return def.duplicate(true)
	return {}

static func _init_defs() -> void:
	if not _definitions.is_empty():
		return
	for row in ROWS:
		var index:=_definitions.size()
		_definitions.append({"id":row[0],"name":row[1],"category":row[2],
			"size":Vector2(row[3],row[4]),"height":float(row[5]),"mount":row[6],
			"surface_height":float(row[7]),"surface_size":Vector2(row[8],row[9]),
			"surface_offset":Vector2(0,-.105) if row[0]=="scallop_dresser" else (Vector2(0,.045) if row[0]=="window_bench" else Vector2.ZERO),
			"interactive":row[10],"thumbnail_color":Color(row[11]),"thumbnail_key":row[0],
			"thumbnail_path":"res://assets/catalog/thumbnails.png",
			"thumbnail_region":Rect2i((index%8)*160,int(index/8)*160,160,160),
			"blocks_walk":row[12],"blocks_navigation":row[12]})

static func _primitive(kind: String) -> Mesh:
	if _primitives.has(kind):
		return _primitives[kind]
	var mesh: Mesh
	match kind:
		"ball":
			var sphere := SphereMesh.new()
			sphere.radius=.5
			sphere.height=1.0
			sphere.radial_segments=16
			sphere.rings=8
			mesh=sphere
		"ring":
			var ring := TorusMesh.new()
			ring.inner_radius=.35
			ring.outer_radius=.5
			ring.rings=16
			ring.ring_segments=8
			mesh=ring
		"disk","pot","cone","shade":
			var cyl := CylinderMesh.new()
			cyl.height=1.0
			cyl.radial_segments=16
			cyl.rings=1
			cyl.bottom_radius=.36 if kind=="pot" else .5
			cyl.top_radius=.02 if kind=="cone" else (.28 if kind=="shade" else .5)
			mesh=cyl
		"wedge":
			var prism := PrismMesh.new()
			prism.size=Vector3.ONE
			mesh=prism
		_:
			var cube := BoxMesh.new()
			cube.size=Vector3.ONE
			cube.subdivide_width=3
			cube.subdivide_height=3
			cube.subdivide_depth=3
			var arrays := cube.surface_get_arrays(0)
			var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var n: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
			for i in range(v.size()):
				var core := v[i].clamp(Vector3.ONE*-.40,Vector3.ONE*.40)
				var edge := (v[i]-core).normalized()
				v[i] = core+edge*.10
				n[i]=edge
			arrays[Mesh.ARRAY_VERTEX]=v
			arrays[Mesh.ARRAY_NORMAL]=n
			var rounded:=ArrayMesh.new()
			rounded.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
			mesh=rounded
	_primitives[kind]=mesh
	return mesh

# The local helpers keep authored proportions readable; every item is batched
# into a single vertex-colour mesh except moving drawer and illuminated lamp.
static func _q(b: Builder,p:Vector3,s:Vector3,c:Color,r:=Vector3.ZERO)->void:
	b.add(_primitive("box"),p,s,c,r)
static func _s(b: Builder,p:Vector3,s:Vector3,c:Color,r:=Vector3.ZERO)->void:
	b.add(_primitive("ball"),p,s,c,r)
static func _c(b: Builder,p:Vector3,s:Vector3,c:Color,r:=Vector3.ZERO)->void:
	b.add(_primitive("disk"),p,s,c,r)
static func _t(b: Builder,p:Vector3,s:Vector3,c:Color,r:=Vector3.ZERO)->void:
	b.add(_primitive("ring"),p,s,c,r)
static func _pot(b:Builder,p:Vector3,s:Vector3,c:Color)->void:
	b.add(_primitive("pot"),p,s,c)
static func _line(b:Builder,a:Vector3,z:Vector3,radius:float,c:Color)->void:
	var direction := z-a
	if direction.length_squared()<0.0000001:
		return
	var axis := direction.normalized()
	var side := Vector3.FORWARD if absf(axis.dot(Vector3.FORWARD))<.95 else Vector3.RIGHT
	var basis := Basis(side.cross(axis).normalized(),axis,side.cross(axis).cross(axis).normalized())
	# Construct positive-determinant rotation whose +Y follows the stem.
	basis.z = basis.x.cross(basis.y).normalized()
	_c(b,(a+z)*.5,Vector3(radius*2,direction.length(),radius*2),c,basis.get_euler())
static func _bow(b:Builder,p:Vector3,w:float,c:Color,knot:Color)->void:
	for dir in [-1,1]:
		_s(b,p+Vector3(dir*w*.29,0,0),Vector3(w*.66,w*.36,w*.20),c,Vector3(0,0,dir*.25))
	_s(b,p,Vector3(w*.24,w*.31,w*.25),knot)
static func _flower(b:Builder,p:Vector3,r:float,petals:Color,center:Color,wall:=false)->void:
	for i in range(5):
		var a:=TAU*i/5.0
		if wall:
			_s(b,p+Vector3(cos(a)*r*.56,sin(a)*r*.56,0),Vector3(r*.98,r*.51,r*.20),petals,Vector3(0,0,a))
		else:
			_s(b,p+Vector3(cos(a)*r*.56,0,sin(a)*r*.56),Vector3(r*.98,r*.20,r*.51),petals,Vector3(0,-a,0))
	_s(b,p,Vector3(r*.66,r*.25,r*.66) if not wall else Vector3(r*.66,r*.66,r*.25),center)
static func _legs(b:Builder,w:float,d:float,h:float,c:Color,r:=.044)->void:
	for x in [-w/2,w/2]:
		for z in [-d/2,d/2]:
			_c(b,Vector3(x,h/2,z),Vector3(r*2,h,r*2),c)
static func _heart(b:Builder,p:Vector3,w:float,h:float,depth:float,c:Color)->void:
	_s(b,p+Vector3(-w*.20,h*.13,0),Vector3(w*.61,h*.62,depth),c,Vector3(0,0,-.28))
	_s(b,p+Vector3(w*.20,h*.13,0),Vector3(w*.61,h*.62,depth),c,Vector3(0,0,.28))
	_q(b,p+Vector3(0,-h*.12,0),Vector3(w*.60,h*.55,depth*.91),c,Vector3(0,0,PI/4.0))

static func _template(id:String,variant:int,_style:String)->Dictionary:
	var key:="%s/%s"%[id,variant]
	if _templates.has(key):
		return _templates[key]
	var colors: Array = PALETTES[variant]
	var a:=Color(colors[0]);var g:=Color(colors[1]);var cream:=Color(colors[2])
	var wood:=Color(colors[3]);var dark:=Color(colors[4]);var yellow:=Color(colors[5])
	var b:=Builder.new()
	var move:=Builder.new()
	var bulb:=Builder.new()
	var light_pos:=Vector3.ZERO
	match id:
		"ribbon_stool":
			_legs(b,.32,.24,.38,wood,.047)
			_s(b,Vector3(0,.40,0),Vector3(.50,.11,.40),dark)
			_s(b,Vector3(0,.46,0),Vector3(.51,.14,.41),a)
			_bow(b,Vector3(0,.475,.173),.23,cream,yellow)
		"scallop_dresser":
			_legs(b,.63,.32,.10,wood,.048)
			_q(b,Vector3(0,.39,-.105),Vector3(.76,.58,.54),a)
			_q(b,Vector3(0,.735,-.105),Vector3(.84,.09,.58),cream)
			for y in [.24,.40]:
				_q(b,Vector3(0,y,.179),Vector3(.70,.134,.07),g)
				for x in [-.20,.20]:
					_s(b,Vector3(x,y,.228),Vector3(.075,.056,.04),yellow)
			_q(b,Vector3(0,.565,.13),Vector3(.70,.15,.12),dark)
			_q(move,Vector3(0,.549,.205),Vector3(.67,.116,.10),a)
			_q(move,Vector3(0,.50,.045),Vector3(.62,.035,.40),wood)
			for x in [-.29,.29]:
				_q(move,Vector3(x,.542,.045),Vector3(.04,.10,.40),cream)
			_bow(move,Vector3(0,.551,.267),.22,cream,yellow)
		"petal_bed":
			_legs(b,.84,1.25,.13,wood,.075)
			_q(b,Vector3(0,.20,0),Vector3(1.09,.19,1.52),wood)
			_q(b,Vector3(0,.335,0),Vector3(1.11,.22,1.49),cream)
			_q(b,Vector3(0,.46,.18),Vector3(1.08,.09,1.1),a)
			for x in [-.32,0,.32]:
				for z in [-.14,.18,.50]:
					_q(b,Vector3(x,.514,z),Vector3(.29,.035,.29),g if int(round((x+z)*3))%2 else a)
			for x in [-.29,.29]:
				_q(b,Vector3(x,.47,-.48),Vector3(.46,.18,.39),cream)
			_q(b,Vector3(0,.48,-.73),Vector3(1.15,.52,.12),dark)
			for i in range(5):
				_s(b,Vector3((i-2)*.21,.70,-.73),Vector3(.26,.32,.14),a)
		"sewing_desk":
			_legs(b,.78,.37,.69,wood,.05)
			_q(b,Vector3(0,.735,0),Vector3(.98,.09,.58),cream)
			_q(b,Vector3(.22,.62,0),Vector3(.45,.15,.46),a)
			_s(b,Vector3(.22,.62,.251),Vector3(.088,.06,.042),yellow)
			_q(b,Vector3(0,.34,-.19),Vector3(.73,.08,.07),g)
		"tea_table":
			for i in range(3):
				var ang:=TAU*i/3.0
				_line(b,Vector3(cos(ang)*.25,.02,sin(ang)*.21),Vector3(cos(ang)*.12,.49,sin(ang)*.10),.047,wood)
			_s(b,Vector3(0,.505,0),Vector3(.77,.11,.66),dark)
			_c(b,Vector3(0,.545,0),Vector3(.74,.05,.63),a)
		"window_bench":
			_legs(b,.78,.30,.23,wood,.05)
			_q(b,Vector3(0,.26,0),Vector3(.94,.13,.46),wood)
			_q(b,Vector3(0,.378,0),Vector3(.93,.124,.43),a)
			for x in [-.33,-.11,.11,.33]:
				_q(b,Vector3(x,.447,.03),Vector3(.18,.014,.35),cream)
			_q(b,Vector3(0,.49,-.18),Vector3(.92,.30,.10),g)
		"bentwood_chair":
			_legs(b,.38,.38,.35,wood,.042)
			_s(b,Vector3(0,.395,0),Vector3(.52,.14,.49),a)
			for x in [-.22,.22]:
				_line(b,Vector3(x,.38,-.22),Vector3(x,.75,-.25),.045,wood)
			_t(b,Vector3(0,.64,-.25),Vector3(.51,.51,.35),wood,Vector3(PI/2,0,0))
			_q(b,Vector3(0,.66,-.26),Vector3(.26,.18,.06),g)
		"blush_bookcase":
			_legs(b,.57,.28,.08,wood,.04)
			_q(b,Vector3(0,.56,-.175),Vector3(.68,.95,.07),cream)
			for x in [-.32,.32]:
				_q(b,Vector3(x,.56,0),Vector3(.08,.95,.37),a)
			for y in [.105,.39,.69,1.005]:
				_q(b,Vector3(0,y,0),Vector3(.73,.09,.43),wood)
			for row in range(2):
				for i in range(5):
					var ht:=.14+.025*((i+row)%3)
					_q(b,Vector3(-.21+i*.10,.15+row*.30+ht/2.0,-.03),Vector3(.074,ht,.24),[a,g,cream,dark,yellow][i])
		"tulip_stand":
			_c(b,Vector3(0,.035,0),Vector3(.54,.07,.54),wood)
			_c(b,Vector3(0,.34,0),Vector3(.12,.61,.12),g)
			for i in range(5):
				var t:=TAU*i/5.0
				_s(b,Vector3(cos(t)*.15,.59,sin(t)*.15),Vector3(.23,.14,.23),a)
			_c(b,Vector3(0,.68,0),Vector3(.54,.06,.54),cream)
		"berry_cushion":
			_s(b,Vector3(0,.115,0),Vector3(.57,.21,.43),a)
			_s(b,Vector3(0,.125,0),Vector3(.60,.075,.46),dark)
			_s(b,Vector3(0,.16,0),Vector3(.56,.20,.42),a.lightened(.08))
			for x in [-.07,.07]:
				_s(b,Vector3(x,.25,-.04),Vector3(.17,.046,.07),g,Vector3(0,x*8,0))
				_s(b,Vector3(x,.255,.085),Vector3(.027,.014,.035),cream)
		"star_pillow":
			_s(b,Vector3(0,.105,0),Vector3(.32,.21,.32),yellow)
			for i in range(5):
				var t:=TAU*i/5.0
				_s(b,Vector3(cos(t)*.15,.10,sin(t)*.15),Vector3(.22,.16,.125),a,Vector3(0,-t,0))
			_s(b,Vector3(0,.211,0),Vector3(.075,.028,.075),cream)
		"patchwork_rug":
			_q(b,Vector3(0,.012,0),Vector3(1.30,.024,1.04),dark)
			for x in range(5):
				for z in range(4):
					_q(b,Vector3((x-2)*.24,.025,(z-1.5)*.23),Vector3(.23,.016,.22),[a,cream,g,yellow][(x+z*3)%4])
		"folded_quilt":
			for i in range(3):
				_q(b,Vector3(0,.022+i*.040,0),Vector3(.40,.044,.32),[cream,g,a][i])
			for x in [-.12,0,.12]:
				_q(b,Vector3(x,.124,0),Vector3(.09,.010,.28),cream)
		"honey_basket":
			_pot(b,Vector3(0,.125,0),Vector3(.52,.25,.43),wood)
			for y in [.06,.13,.20]:
				_c(b,Vector3(0,y,0),Vector3(.52,.018,.43),cream)
			_s(b,Vector3(0,.275,0),Vector3(.55,.11,.45),yellow)
			_s(b,Vector3(0,.284,0),Vector3(.47,.105,.36),cream)
			_bow(b,Vector3(0,.20,.214),.24,a,dark)
		"ribbon_trunk":
			_q(b,Vector3(0,.21,0),Vector3(.72,.42,.44),wood)
			_q(b,Vector3(0,.44,0),Vector3(.75,.08,.46),a)
			for x in [-.24,.24]:
				_q(b,Vector3(x,.244,.224),Vector3(.055,.39,.018),cream)
			_q(b,Vector3(0,.31,.225),Vector3(.14,.11,.025),yellow)
			_t(b,Vector3(0,.27,.235),Vector3(.10,.10,.10),dark,Vector3(PI/2,0,0))
		"hatbox":
			_c(b,Vector3(0,.135,0),Vector3(.32,.27,.32),a)
			_c(b,Vector3(0,.28,0),Vector3(.35,.06,.35),cream)
			_q(b,Vector3(0,.15,.166),Vector3(.06,.26,.018),g)
			_bow(b,Vector3(0,.20,.16),.17,g,yellow)
		"sewing_caddy":
			_q(b,Vector3(0,.105,0),Vector3(.40,.21,.30),wood)
			_q(b,Vector3(0,.19,0),Vector3(.37,.06,.27),cream)
			for dir in [-1,1]:
				_line(b,Vector3(dir*.15,.20,0),Vector3(dir*.15,.30,0),.025,dark)
			_line(b,Vector3(-.15,.30,0),Vector3(.15,.30,0),.028,dark)
			for x in [-.10,.0,.10]:
				_c(b,Vector3(x,.23,.065),Vector3(.057,.075,.057),[g,a,yellow][int(round((x+.10)*10))])
		"letter_rack":
			_q(b,Vector3(0,.045,0),Vector3(.37,.09,.22),wood)
			for i in range(3):
				_q(b,Vector3(0,.15+i*.048,-.068+i*.048),Vector3(.32,.20,.035),[g,cream,a][i],Vector3(-.16,0,0))
			_q(b,Vector3(0,.10,.084),Vector3(.35,.10,.03),dark)
		"buttercup_lamp","mushroom_lamp","reading_floor_lamp":
			var floor_lamp:=id=="reading_floor_lamp"
			var mushroom:=id=="mushroom_lamp"
			var h:=1.18 if floor_lamp else (.42 if mushroom else .56)
			var dia:=.43 if floor_lamp else (.40 if mushroom else .34)
			_c(b,Vector3(0,.029,0),Vector3(dia*.73,.058,dia*.73),wood)
			_c(b,Vector3(0,h*.39,0),Vector3(.072 if not mushroom else .12,h*.71,.072 if not mushroom else .12),g)
			if mushroom:
				_s(b,Vector3(0,h*.75,0),Vector3(dia,h*.47,dia),a)
				for i in range(5):
					var ang:=TAU*i/5.0
					_s(b,Vector3(cos(ang)*.12,h*.86,sin(ang)*.12),Vector3(.056,.035,.056),cream)
			else:
				b.add(_primitive("shade"),Vector3(0,h*.80,0),Vector3(dia,h*.40,dia),a)
				_t(b,Vector3(0,h*.61,0),Vector3(dia*.77,.20,dia*.77),cream)
			_s(bulb,Vector3(0,h*.60,0),Vector3(dia*.55,.064,dia*.55),cream)
			light_pos=Vector3(0,h*.58,0)
		"tea_cup":
			_c(b,Vector3(0,.018,0),Vector3(.22,.036,.22),cream)
			_pot(b,Vector3(-.025,.11,0),Vector3(.16,.15,.16),a)
			_c(b,Vector3(-.025,.190,0),Vector3(.142,.012,.142),Color("#A97856"))
			_t(b,Vector3(-.025,.191,0),Vector3(.17,.05,.17),cream)
			_t(b,Vector3(.082,.115,0),Vector3(.115,.115,.115),a,Vector3(PI/2,0,0))
		"teapot":
			_s(b,Vector3(0,.15,0),Vector3(.28,.29,.28),g)
			_c(b,Vector3(0,.277,0),Vector3(.20,.06,.20),cream)
			_s(b,Vector3(0,.323,0),Vector3(.068,.062,.068),yellow)
			_t(b,Vector3(-.143,.17,0),Vector3(.13,.15,.13),a,Vector3(PI/2,0,0))
			_line(b,Vector3(.116,.13,0),Vector3(.202,.245,0),.039,g)
		"cake_stand":
			_c(b,Vector3(0,.025,0),Vector3(.24,.05,.24),cream)
			_c(b,Vector3(0,.075,0),Vector3(.07,.10,.07),cream)
			_c(b,Vector3(0,.136,0),Vector3(.35,.025,.35),g)
			_c(b,Vector3(0,.208,0),Vector3(.25,.12,.25),yellow)
			_c(b,Vector3(0,.27,0),Vector3(.25,.032,.25),cream)
			for i in range(5):
				var ang:=TAU*i/5.0
				_s(b,Vector3(cos(ang)*.08,.307,sin(ang)*.08),Vector3(.055,.065,.055),dark)
		"strawberry_clock":
			for x in [-.075,.075]:
				_s(b,Vector3(x,.025,0),Vector3(.08,.05,.09),wood)
			_s(b,Vector3(0,.18,0),Vector3(.28,.29,.17),a)
			_c(b,Vector3(0,.18,.082),Vector3(.225,.025,.225),cream,Vector3(PI/2,0,0))
			_line(b,Vector3(0,.18,.097),Vector3(0,.25,.097),.010,dark)
			_line(b,Vector3(0,.18,.097),Vector3(.05,.16,.097),.010,dark)
			for x in [-.088,.088]:
				_s(b,Vector3(x,.315,0),Vector3(.09,.07,.09),yellow)
		"milk_bottle":
			_s(b,Vector3(0,.12,0),Vector3(.20,.24,.20),cream)
			_c(b,Vector3(0,.245,0),Vector3(.093,.12,.093),cream)
			_c(b,Vector3(0,.30,0),Vector3(.105,.04,.105),a)
			_flower(b,Vector3(0,.13,.094),.044,a,yellow,true)
		"notebook":
			_q(b,Vector3(0,.034,0),Vector3(.28,.055,.21),cream)
			_q(b,Vector3(0,.006,0),Vector3(.30,.012,.23),a)
			_q(b,Vector3(0,.063,0),Vector3(.30,.014,.23),a)
			_q(b,Vector3(.08,.064,0),Vector3(.034,.012,.22),dark)
			_s(b,Vector3(0,.071,0),Vector3(.045,.01,.045),yellow)
		"jewelry_box":
			_q(b,Vector3(0,.092,0),Vector3(.30,.18,.23),a)
			_q(b,Vector3(0,.197,0),Vector3(.32,.046,.25),cream)
			_s(b,Vector3(0,.13,.124),Vector3(.064,.06,.022),yellow)
			_bow(b,Vector3(0,.218,0),.12,g,cream)
		"perfume_bottle":
			_q(b,Vector3(0,.105,0),Vector3(.19,.21,.16),a)
			_c(b,Vector3(0,.222,0),Vector3(.08,.033,.08),yellow)
			_s(b,Vector3(0,.267,0),Vector3(.09,.062,.09),cream)
			_q(b,Vector3(0,.11,.081),Vector3(.12,.09,.008),cream)
			_flower(b,Vector3(0,.11,.087),.029,dark,yellow,true)
		"spool_tray":
			_q(b,Vector3(0,.022,0),Vector3(.40,.044,.21),wood)
			for i in range(3):
				var x:=-.12+i*.12
				_c(b,Vector3(x,.10,0),Vector3(.079,.115,.079),[a,g,dark][i])
				for y in [.05,.155]:
					_c(b,Vector3(x,y,0),Vector3(.097,.022,.097),cream)
		"daisy_pot":
			_pot(b,Vector3(0,.105,0),Vector3(.29,.21,.29),a)
			_c(b,Vector3(0,.208,0),Vector3(.265,.018,.265),wood)
			for i in range(3):
				var ang:=TAU*i/3.0
				var p:=Vector3(cos(ang)*.065,.39+i*.017,sin(ang)*.065)
				_line(b,Vector3(0,.21,0),p,.015,g)
				_flower(b,p,.064,cream,yellow)
		"tulip_planter":
			_q(b,Vector3(0,.11,0),Vector3(.55,.22,.30),wood)
			_q(b,Vector3(0,.219,0),Vector3(.54,.022,.29),cream)
			for i in range(3):
				var x:=(i-1)*.16
				var y:=.45+(.06 if i==1 else 0.0)
				_line(b,Vector3(x,.22,0),Vector3(x,y,0),.018,g)
				_s(b,Vector3(x-.025,.34,0),Vector3(.06,.19,.035),g,Vector3(0,0,.40))
				_s(b,Vector3(x,y,0),Vector3(.11,.13,.10),[a,yellow,dark][i])
		"succulent_bowl":
			_s(b,Vector3(0,.06,0),Vector3(.34,.12,.34),a)
			_c(b,Vector3(0,.115,0),Vector3(.28,.025,.28),wood)
			for i in range(7):
				var ang:=TAU*i/7.0
				_s(b,Vector3(cos(ang)*.068,.17,sin(ang)*.068),Vector3(.14,.10,.042),g,Vector3(0,-ang,-.26))
			_s(b,Vector3(0,.188,0),Vector3(.075,.08,.075),g.lightened(.18))
		"fern_pot":
			_pot(b,Vector3(0,.13,0),Vector3(.34,.26,.34),wood)
			_c(b,Vector3(0,.255,0),Vector3(.31,.02,.31),cream)
			for i in range(7):
				var ang:=TAU*i/7.0
				var tip:=Vector3(cos(ang)*.19,.52+(.09 if i%2 else 0.0),sin(ang)*.19)
				_line(b,Vector3(0,.26,0),tip,.018,g)
				for j in range(3):
					var p:=Vector3(0,.26,0).lerp(tip,.50+j*.15)
					_s(b,p,Vector3(.12,.037,.07),g.lightened(.10*(j%2)),Vector3(0,-ang,.42))
		"embroidery_hoop":
			_c(b,Vector3(0,.235,0),Vector3(.43,.055,.43),wood,Vector3(PI/2,0,0))
			_c(b,Vector3(0,.235,.027),Vector3(.37,.023,.37),cream,Vector3(PI/2,0,0))
			_q(b,Vector3(0,.463,0),Vector3(.09,.034,.06),yellow)
			_line(b,Vector3(0,.115,.043),Vector3(0,.27,.043),.015,g)
			_flower(b,Vector3(0,.28,.041),.078,a,yellow,true)
		"heart_clock":
			_heart(b,Vector3(0,.235,0),.44,.43,.075,a)
			_c(b,Vector3(0,.24,.043),Vector3(.22,.012,.22),cream,Vector3(PI/2,0,0))
			_line(b,Vector3(0,.24,.05),Vector3(0,.31,.05),.009,dark)
			_line(b,Vector3(0,.24,.05),Vector3(.06,.25,.05),.009,dark)
		"scallop_shelf":
			_q(b,Vector3(0,.22,0),Vector3(.80,.08,.29),wood)
			for x in [-.29,.29]:
				_q(b,Vector3(x,.10,-.055),Vector3(.11,.20,.13),a)
			for i in range(5):
				_s(b,Vector3((i-2)*.15,.185,.126),Vector3(.17,.095,.035),cream)
		"botanical_frame":
			_q(b,Vector3(0,.275,0),Vector3(.42,.55,.065),wood)
			_q(b,Vector3(0,.275,.034),Vector3(.34,.47,.012),cream)
			_line(b,Vector3(-.09,.11,.041),Vector3(.07,.41,.041),.015,g)
			for i in range(4):
				_s(b,Vector3(-.055+i*.034,.17+i*.057,.041),Vector3(.13,.045,.012),g,Vector3(0,0,.55 if i%2 else -.50))
		"postcard_garland":
			for i in range(4):
				var x:=-.30+i*.20
				var y:=.15+absf(x)*.19
				_q(b,Vector3(x,y,0),Vector3(.18,.20,.045),[a,cream,g,yellow][i],Vector3(0,0,(i-1.5)*.11))
				_s(b,Vector3(x,y,.025),Vector3(.07,.07,.015),dark)
			_line(b,Vector3(-.41,.27,.016),Vector3(.41,.27,.016),.009,wood)
		"peg_rail":
			_q(b,Vector3(0,.10,-.025),Vector3(.62,.19,.095),wood)
			for x in [-.20,0,.20]:
				_heart(b,Vector3(x,.102,.035),.12,.13,.06,a)
				_s(b,Vector3(x,.08,.062),Vector3(.047,.047,.026),yellow)
		_:
			return {}
	var lift:=-minf(b.get_bottom(),minf(move.get_bottom(),bulb.get_bottom()))
	b.shift_y(lift)
	move.shift_y(lift)
	bulb.shift_y(lift)
	light_pos.y+=lift
	var template:={"body":b.finish(),"drawer":move.finish(),"bulb":bulb.finish(),"light_pos":light_pos}
	_templates[key]=template
	return template

static func _material(style:String,glow:=false)->StandardMaterial3D:
	var key:="%s/%s"%[style,glow]
	if _materials.has(key):return _materials[key]
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.roughness=.94 if style=="plush" else .67
	mat.metallic_specular=.18 if style=="plush" else .36
	if glow:
		mat.emission_enabled=true
		mat.emission=Color("#FFE5A6")
		mat.emission_energy_multiplier=1.15
	_materials[key]=mat
	return mat

static func _mesh_node(label:String,mesh:Mesh,style:String)->MeshInstance3D:
	var node:=MeshInstance3D.new()
	node.name=label
	node.mesh=mesh
	node.material_override=_material(style)
	return node

static func create(id:String,variant:int=0,style:String="plush",state:bool=false)->Node3D:
	var def:=get_def(id)
	if def.is_empty() or variant<0 or variant>=PALETTES.size() or not style in ["plush","clay"]:
		return null
	var template:=_template(id,variant,style)
	if template.is_empty() or template.body==null:return null
	var root:=Node3D.new()
	root.name=id
	root.set_meta("catalog_id",id)
	root.set_meta("variant",variant)
	root.set_meta("style",style)
	root.set_meta("state",false)
	root.add_child(_mesh_node("Body",template.body,style))
	if template.drawer!=null:
		root.add_child(_mesh_node("Drawer",template.drawer,style))
	if template.bulb!=null:
		root.add_child(_mesh_node("Bulb",template.bulb,style))
		var light:=OmniLight3D.new()
		light.name="LampLight"
		light.position=template.light_pos
		light.light_color=Color("#FFE9B7")
		light.light_energy=.28
		light.omni_range=1.25
		light.shadow_enabled=false
		root.add_child(light)
	apply_state(root,id,state)
	return root

static func apply_state(node:Node3D,id:String,state:bool)->bool:
	if not is_instance_valid(node) or node.get_meta("catalog_id","")!=id:return false
	var def:=get_def(id)
	if def.is_empty():return false
	if def.interactive=="drawer":
		var drawer:=node.get_node_or_null("Drawer") as Node3D
		if drawer==null:return false
		drawer.position.z=.19 if state else 0.0
	elif def.interactive=="lamp":
		var bulb:=node.get_node_or_null("Bulb") as MeshInstance3D
		var light:=node.get_node_or_null("LampLight") as OmniLight3D
		if bulb==null or light==null:return false
		bulb.material_override=_material(node.get_meta("style","plush"),state)
		light.visible=state
	elif state:
		return false
	node.set_meta("state",state)
	return true

static func apply_variant(node:Node3D,id:String,variant:int,style:String)->bool:
	if not is_instance_valid(node) or node.get_meta("catalog_id","")!=id or variant<0 or variant>=PALETTES.size() or not style in ["plush","clay"]:
		return false
	var template:=_template(id,variant,style)
	if template.is_empty():return false
	var body:=node.get_node_or_null("Body") as MeshInstance3D
	if body==null:return false
	body.mesh=template.body
	body.material_override=_material(style)
	for label in ["Drawer","Bulb"]:
		var part:=node.get_node_or_null(label) as MeshInstance3D
		if part:
			part.mesh=template[label.to_lower()]
			part.material_override=_material(style)
	node.set_meta("variant",variant)
	node.set_meta("style",style)
	return apply_state(node,id,node.get_meta("state",false))
