extends RefCounted
## Original furnishings: stable definitions, metre-scale bottom-centred origins,
## immutable batched meshes, per-instance interaction and four palette choices.
## Row: id,label,category,x,z,height,mount,top_y,top_x,top_z,interaction,thumb,blocks_walk.
const FabricPatterns := preload("res://core/fabric_patterns.gd")
const INK := preload("res://scene/fabric_ink.gdshader")
const INK_TOON := preload("res://scene/fabric_ink_toon.gdshader")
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
	["#F1A7BA","#BBD3B8","#FFF1DC","#C6967E","#B16B85","#F2CA84"],
	["#ABD2C1","#E6B7CF","#FFF0DB","#BA9B80","#639B8C","#F2C689"],
	["#CEB7E3","#B1D4C6","#FFF1E5","#C6A0A8","#9673AB","#F4C898"],
	["#F5CB91","#E9AFC0","#FFF2D8","#C59C7E","#C67E70","#B4CDA7"],
]
## Explicit physical colour groups. Every authored primitive is tagged at its call site.
## Entries: stable part ID, human label, reference palette role (or fixed RGB).
const CottageCatalog=preload("res://scene/cottage_catalog.gd")
static var extras=CottageCatalog.entries()
const COLOR_PARTS := {
	"ribbon_stool": [["frame","Turned legs",3],["valance","Scalloped seat base",4],["seat","Cushion fabric",0],["piping","Piping and stitches",4],["ribbon","Ribbon bow",2]],
	"scallop_dresser": [["legs","Turned feet",3],["cabinet","Cabinet body",0],["top","Tabletop and crown",2],["drawers","Lower drawer fronts",0],["handles","Knobs and rosettes",5],["tray","Open drawer interior",3],["upper_drawer","Upper drawer face",0],["bow","Upper drawer bow",2]],
	"petal_bed": [["frame","Wood bed frame",3],["mattress","Mattress",2],["headboard","Scalloped headboard",0],["footboard","Footboard",0],["quilt","Quilt edging",0],["patch_rose","Rose quilt squares",0],["patch_cream","Cream quilt squares",2],["patch_leaf","Leaf quilt squares",1],["patch_gold","Gold quilt squares",5],["embroidery","Quilt embroidery",2],["pillows","Pillows and seams",2],["throw","Folded throw",1]],
	"sewing_desk": [["legs","Turned legs",3],["top","Writing surface",2],["apron","Scalloped apron",0],["drawer","Drawer face",2],["handle","Drawer knob",5],["flowers","Floral carvings",1],["braces","Lower stretchers",3]],
	"tea_table": [["legs","Bentwood legs",3],["apron","Petal apron",4],["rim","Cream rim",2],["top","Oval tabletop",0],["pearls","Pearl details",5]],
	"window_bench": [["legs","Turned feet",3],["frame","Scalloped frame",0],["backrest","Carved backrest",1],["flowers","Floral inlay",2],["seat","Seat cushion",0],["seat_panels","Seat fabric panels",2],["stitches","Front stitches",4],["arms","Armrests",3]],
	"bentwood_chair": [["legs","Legs and stretchers",3],["seat","Seat cushion",0],["stitches","Seat stitching",4],["back_frame","Bentwood back frame",3],["crest","Scalloped crest",4],["flower","Crest flower",0],["spindles","Back spindles",1]],
	"blush_bookcase": [["feet","Turned feet",3],["cabinet","Cabinet sides and back",0],["shelves","Shelves and trim",3],["cornice","Scalloped crown",4],["books","Book covers",0],["spines","Pages and spine bands",2],["basket","Woven bin",5],["ribbon","Bin ribbon",0]],
	"tulip_stand": [["base","Pedestal base",3],["stem","Sculpted stem",1],["petals","Petal skirt",0],["pearls","Pearl accents",2],["rim","Top rim",4],["top","Display tabletop",2]],
	"berry_cushion": [["fabric","Berry cushion fabric",0],["seam","Piping and stitching",4],["leaves","Felt leaf crown",1],["seeds","Embroidered seeds",2]],
	"star_pillow": [["fabric","Star fabric",5],["seam","Edge piping",4],["stitches","Star embroidery",2],["button","Centre button",0]],
	"patchwork_rug": [["edge","Rug backing and edge",4],["patch_rose","Rose patches",0],["patch_cream","Cream patches",2],["patch_leaf","Leaf patches",1],["patch_gold","Gold patches",5],["stitches","Diamond stitching",4],["border","Border stitching",2]],
	"folded_quilt": [["fold_cream","Cream fold",2],["fold_leaf","Leaf fold",1],["fold_rose","Rose fold",0],["patch_rose","Rose patches",0],["patch_cream","Cream patches",2],["patch_leaf","Leaf patches",1],["patch_gold","Gold patches",5],["stitches","Top stitching",2]],
	"honey_basket": [["wicker","Woven basket",3],["lining","Fabric lining",0],["rim","Lining rim",2],["ribbon","Ribbon bow",0],["handle","Wicker handle",3]],
	"ribbon_trunk": [["case","Wooden case",3],["panels","Front and lid fabric",0],["stitches","Lid and front stitches",4],["straps","Ribbons and straps",2],["hardware","Buckles and studs",5]],
	"hatbox": [["body","Box fabric",0],["lid","Lid and scallops",2],["bands","Decorative bands",1],["ribbon","Ribbon and bow",1],["medallion","Heart medallion",2]],
	"sewing_caddy": [["base","Wood base",3],["case","Painted box",0],["handle","Carrying handle",4],["thread_rose","Rose thread",0],["thread_leaf","Leaf thread",1],["thread_gold","Gold thread",5],["reels","Spool ends",2],["pincushion","Pincushion",5],["trim","Heart and trim",2]],
	"letter_rack": [["base","Wood base",3],["rack","Rack sides",0],["letter_leaf","Leaf envelope",1],["letter_cream","Cream envelope",2],["letter_rose","Rose envelope",0],["seals","Envelope seals",5],["front","Front rail and heart",4]],
	"buttercup_lamp": [["base","Porcelain foot",2],["stem","Lamp stem",1],["metal","Gold ornaments",5],["shade","Buttercup shade",0],["rim","Shade edging",2],["bulb","Light bulb",2]],
	"mushroom_lamp": [["base","Lamp base",1],["stem","Ceramic stem",2],["underside","Cap underside",3],["shade","Mushroom cap",0],["dots","Cap dots",2],["bulb","Light bulb",2]],
	"reading_floor_lamp": [["base","Ceramic foot",3],["stem","Spindle stem",1],["metal","Metal rings and finial",5],["bow","Stem bow",2],["shade","Shade fabric",0],["rim","Shade edging",2],["bulb","Light bulb",2]],
	"tea_cup": [["saucer","Porcelain saucer",2],["cup","Teacup body",0],["rim","Cup rim",2],["tea","Tea surface","#A97856"],["handle","Cup handle",0],["flower","Flower motif",2],["leaves","Motif leaves",1]],
	"teapot": [["body","Teapot body",1],["lid","Porcelain lid",2],["knob","Lid knob",5],["handle","Handle",0],["spout","Pouring spout",1],["rim","Spout edging",2],["flower","Flower decoration",0]],
	"cake_stand": [["pedestal","Porcelain pedestal",2],["plate","Scalloped plate",1],["sponge","Cake sponge",5],["jam","Jam layer",0],["icing","Icing and frosting",2],["berries","Berry topping",4],["leaves","Berry leaves",1],["seeds","Berry seeds",5]],
	"strawberry_clock": [["feet","Clock feet",3],["case","Clock case",0],["bezel","Raised bezel",4],["face","Clock face",2],["hands","Marks and hands",4],["bells","Bells and pin",5],["handle","Carry handle",4]],
	"milk_bottle": [["body","Bottle ceramic",2],["label","Wrapped label",0],["bands","Label edging",5],["cap","Fluted cap",1],["flower","Flower insignia",2]],
	"notebook": [["covers","Book covers",0],["paper","Paper pages",2],["binding","Spine binding",4],["bookmark","Ribbon bookmark",1],["label","Cover label",2],["flower","Cover flower",0],["studs","Corner studs",5]],
	"jewelry_box": [["base","Box base",4],["body","Velvet case",0],["lid","Layered lid",2],["hardware","Clasp and hinges",5],["pearls","Pearl edge",2],["ribbon","Top ribbon",1]],
	"perfume_bottle": [["body","Perfume flacon",0],["collar","Gold collar",5],["stopper","Flower stopper",2],["label","Oval label",2],["flower","Label flower",4]],
	"spool_tray": [["tray","Wood tray",3],["reels","Spool ends",2],["thread_rose","Rose thread",0],["thread_leaf","Leaf thread",1],["thread_berry","Berry thread",4],["tail","Loose thread tail",4]],
	"daisy_pot": [["pot","Painted pot",0],["rim","Foot and rim",2],["soil","Pot soil",3],["badge","Pot flower",2],["foliage","Stems and leaves",1],["petals","Daisy petals",2],["centers","Flower centres",5]],
	"tulip_planter": [["pot","Painted planter",0],["rim","Planter bands",2],["soil","Pot soil",3],["badge","Planter flower",2],["foliage","Stems and leaves",1],["tulip_rose","Left tulip",0],["tulip_gold","Middle tulip",5],["tulip_berry","Right tulip",4],["centers","Tulip centres",5]],
	"succulent_bowl": [["bowl","Bowl body",0],["rim","Bowl base and rim",2],["soil","Soil",3],["stones","Decorative stones",2],["leaves","Succulent leaves",1],["bud","Centre bud",1]],
	"fern_pot": [["pot","Painted fern pot",0],["base","Pot base",3],["rim","Pot rim",2],["soil","Pot soil",3],["stems","Fern stems",1],["fronds","Fern fronds",1]],
	"embroidery_hoop": [["hoop","Wooden hoop",3],["cloth","Embroidery cloth",2],["fastener","Hoop fastener",5],["stitches","Border stitches",4],["foliage","Embroidered leaves",1],["flowers","Embroidered flowers",0],["bow","Ribbon bow",0]],
	"heart_clock": [["frame","Outer heart frame",4],["body","Inner heart panel",0],["face","Clock face",2],["hands","Marks and hands",4],["pin","Centre pin",5],["flower","Heart flower",2]],
	"scallop_shelf": [["top","Shelf top",2],["rim","Shelf under-edge",3],["scallops","Scalloped trim",0],["brackets","Shelf brackets",3],["flowers","Bracket flowers",2],["studs","Pearl studs",5]],
	"botanical_frame": [["frame","Wood outer frame",3],["inlay","Coloured inner frame",0],["paper","Mount and paper",2],["foliage","Botanical leaves",1],["flowers","Botanical blooms",0]],
	"postcard_garland": [["rope","Hanging cord",3],["cards","Card paper",2],["card_rose","First card panel",0],["card_leaf","Second card panel",1],["card_blush","Third card panel",0],["card_gold","Fourth card panel",5],["pegs","Wood clips",3],["flowers","Card flowers",2],["ink","Lettering strokes",4]],
	"peg_rail": [["rail","Wooden rail",3],["inlay","Cream inner panel",2],["hearts","Heart plaques",0],["pegs","Pearl pegs",5],["screws","End fasteners",4]],
}
const STYLES := ["plush","clay","anime","toy"]
static var _definitions: Array[Dictionary] = []
static var _primitives := {}
static var _templates := {}
static var _materials := {}

class Builder:
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	# Parallel byte indices are assigned before every authored primitive. None
	# of the original vertex/color/index arrays are altered by this metadata.
	var regions := PackedByteArray()
	var _part_lookup := {}
	var _part := -1
	func configure_parts(specs:Array) -> void:
		for i in specs.size():
			_part_lookup[specs[i][0]]=i
	func use_part(id:String) -> void:
		_part=int(_part_lookup.get(id,255))
	func append_color(color:Color) -> void:
		colors.append(color)
		regions.append(_part)
	func add(mesh: Mesh, center: Vector3, size: Vector3, color: Color, rotation := Vector3.ZERO) -> void:
		var arrays := mesh.surface_get_arrays(0)
		var transform := Transform3D(Basis.from_euler(rotation).scaled_local(size),center)
		var normal_matrix := transform.basis.inverse().transposed()
		var start := vertices.size()
		for point in arrays[Mesh.ARRAY_VERTEX]:
			vertices.append(transform*point)
		for normal in arrays[Mesh.ARRAY_NORMAL]:
			normals.append((normal_matrix*normal).normalized())
			append_color(color)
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
		# Sphere poles and thin sculpted details can produce coincident indexed
		# corners. Remove only zero-area faces, not any visible surface.
		var clean_indices:=PackedInt32Array()
		for i in range(0,indices.size(),3):
			var v0:=vertices[indices[i]]
			var v1:=vertices[indices[i+1]]
			var v2:=vertices[indices[i+2]]
			if (v1-v0).cross(v2-v0).length_squared()>=1e-18:
				clean_indices.append(indices[i])
				clean_indices.append(indices[i+1])
				clean_indices.append(indices[i+2])
		arrays[Mesh.ARRAY_INDEX] = clean_indices
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		return mesh

static func get_defs() -> Array[Dictionary]:
	_init_defs()
	return _definitions.duplicate(true)

static func get_def(id: String) -> Dictionary:
	_init_defs()
	if extras.has(id):return extras[id].duplicate(true)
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

	for id in extras:
		_definitions.append(extras[id])

static func _specs(id:String)->Array:
	if extras.has(id):
		var parts=[["body","Enamel",0],["trim","Lining",2],["wood","Frame",3],["metal","Details",5]]
		if extras[id].interactive=="lamp":parts.append(["bulb","Light",2])
		return parts
	return COLOR_PARTS.get(id,[])

static func _primitive(kind: String) -> Mesh:
	if _primitives.has(kind):
		return _primitives[kind]
	var mesh: Mesh
	match kind:
		"flat":mesh=BoxMesh.new()
		"seed":
			var seed=SphereMesh.new()
			seed.radius=.5
			seed.height=1.
			seed.radial_segments=10
			seed.rings=4
			mesh=seed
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
			if kind=="photo_petal_beam":
				arrays[Mesh.ARRAY_INDEX]=_petal_beam_indices(v,n,arrays[Mesh.ARRAY_INDEX])
			var rounded:=ArrayMesh.new()
			rounded.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
			mesh=rounded
	_primitives[kind]=mesh
	return mesh

# The bent album-table pedestal contains 36 tiny rounded beams. Each has
# redundant triangles between its straight longitudinal rows at -0.25, 0,
# +0.25. Merge the two equal bands: keep the exact bevel, all vertex positions,
# normals and tint regions, and change only indices across the planar strips.
static func _petal_beam_indices(vertices:PackedVector3Array,normals:PackedVector3Array,indices:PackedInt32Array)->PackedInt32Array:
	var upper:={}
	for i in vertices.size():
		var v:=vertices[i]
		if is_equal_approx(v.y,.25):upper[[v.x,v.z,normals[i]]]=i
	var replacements:={}
	for i in vertices.size():
		var v:=vertices[i]
		if is_zero_approx(v.y):
			var key:=[v.x,v.z,normals[i]]
			if upper.has(key):replacements[i]=upper[key]
	var out:=PackedInt32Array()
	for k in range(0,indices.size(),3):
		var tri:=indices.slice(k,k+3)
		var lo:=INF
		var hi:=-INF
		for i in tri:
			lo=minf(lo,vertices[i].y)
			hi=maxf(hi,vertices[i].y)
		if is_zero_approx(lo) and is_equal_approx(hi,.25):
			# Upper half of a merged band: its surface is now covered below.
			continue
		if is_equal_approx(lo,-.25) and is_zero_approx(hi):
			for j in tri.size():
				if is_zero_approx(vertices[tri[j]].y):
					if not replacements.has(tri[j]):return indices
					tri[j]=replacements[tri[j]]
		out.append_array(tri)
	# Guard future rounded-box topology changes; never remove an unknown band.
	return out if indices.size()-out.size()==32*3 else indices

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

# Hand-made miniature botanical details: cached low-cost bead and leaf meshes.
static func _garden_bead(b:Builder,p:Vector3,s:Vector3,c:Color,r:=Vector3.ZERO)->void:
	if not _primitives.has("garden_bead"):
		var m:=SphereMesh.new()
		m.radius=.5
		m.height=1.0
		m.radial_segments=8
		m.rings=4
		_primitives["garden_bead"]=m
	b.add(_primitives["garden_bead"],p,s,c,r)
static func _garden_leaf(b:Builder,base:Vector3,tip:Vector3,w:float,c:Color)->void:
	var axis:=tip-base
	if axis.length()<.001:return
	var rot:=Basis.looking_at(axis.normalized(),Vector3.UP if absf(axis.normalized().dot(Vector3.UP))<.98 else Vector3.RIGHT).get_euler()
	_garden_bead(b,(base+tip)*.5,Vector3(w,w*.30,axis.length()),c,rot)
static func _garden_face_flower(b:Builder,p:Vector3,r:float,c:Color,center:Color)->void:
	for k in range(6):
		var ang:=TAU*k/6.0
		_garden_bead(b,p+Vector3(cos(ang)*r*.59,sin(ang)*r*.59,0),Vector3(r*.88,r*.43,r*.23),c,Vector3(0,0,ang))
	_garden_bead(b,p+Vector3(0,0,r*.05),Vector3(r*.48,r*.48,r*.28),center)
static func _garden_rim(b:Builder,p:Vector3,d:float,dy:float,c:Color)->void:
	_t(b,p,Vector3(d,dy,d),c)

# QA1.1 miniature furniture craft helpers. All are original, batched into
# the existing Builder; no new draw node, texture or external asset.
static func _f_bead(b:Builder,p:Vector3,s:Vector3,c:Color,r:=Vector3.ZERO)->void:
	if not _primitives.has("qa11_f_bead"):
		var sphere:=SphereMesh.new()
		sphere.radius=.5
		sphere.height=1.0
		sphere.radial_segments=10
		sphere.rings=4
		_primitives["qa11_f_bead"]=sphere
	b.add(_primitives["qa11_f_bead"],p,s,c,r)

static func _f_small_box(b:Builder,p:Vector3,s:Vector3,c:Color)->void:
	# Tiny flat spine bands and applique strokes do not need subdivided cuboids.
	if not _primitives.has("qa11_f_detailbox"):
		var shape:=BoxMesh.new()
		shape.size=Vector3.ONE
		_primitives["qa11_f_detailbox"]=shape
	b.add(_primitives["qa11_f_detailbox"],p,s,c)

static func _f_stitch(b:Builder,p:Vector3,length:float,c:Color,angle:=0.0)->void:
	_f_bead(b,p,Vector3(length,.010,.012),c,Vector3(0,angle,0))

static func _f_rosette(b:Builder,p:Vector3,r:float,petals:Color,center:Color,wall:=true)->void:
	for i in range(5):
		var angle:=TAU*i/5.0
		if wall:
			_f_bead(b,p+Vector3(cos(angle)*r*.54,sin(angle)*r*.54,0),Vector3(r*.91,r*.46,r*.24),petals,Vector3(0,0,angle))
		else:
			_f_bead(b,p+Vector3(cos(angle)*r*.54,0,sin(angle)*r*.54),Vector3(r*.91,r*.23,r*.46),petals,Vector3(0,-angle,0))
	_f_bead(b,p,Vector3(r*.49,r*.49,r*.28) if wall else Vector3(r*.49,r*.28,r*.49),center)

static func _f_sprig(b:Builder,p:Vector3,s:float,leaf:Color,bloom:Color,center:Color)->void:
	_line(b,p+Vector3(0,-s*.40,0),p+Vector3(0,s*.29,0),s*.043,leaf)
	for dir in [-1,1]:
		_f_bead(b,p+Vector3(dir*s*.19,-s*.10,0),Vector3(s*.39,s*.15,s*.12),leaf,Vector3(0,0,dir*.54))
	_f_rosette(b,p+Vector3(0,s*.25,0),s*.26,bloom,center)

static func _f_turn(b:Builder,p:Vector3,h:float,w:float,wood:Color,cream:Color)->void:
	# Bun foot, narrow waist, turned upper shoulder and square apron join.
	_f_bead(b,p+Vector3(0,h*.085,0),Vector3(w*1.15,h*.17,w*1.15),wood)
	_c(b,p+Vector3(0,h*.225,0),Vector3(w*.69,h*.21,w*.69),cream)
	_f_bead(b,p+Vector3(0,h*.44,0),Vector3(w*.86,h*.36,w*.86),wood)
	_c(b,p+Vector3(0,h*.68,0),Vector3(w*.70,h*.30,w*.70),cream)
	_f_bead(b,p+Vector3(0,h*.85,0),Vector3(w*.97,h*.19,w*.97),wood)
	_c(b,p+Vector3(0,h*.95,0),Vector3(w*.90,h*.10,w*.90),cream)

static func _f_fourturn(b:Builder,w:float,d:float,h:float,r:float,wood:Color,cream:Color)->void:
	for x in [-w*.5,w*.5]:
		for z in [-d*.5,d*.5]:
			_f_turn(b,Vector3(x,0,z),h,r,wood,cream)

static func _f_tri(v:Array[Vector3],n:Array[Vector3],a:Vector3,z:Vector3,c:Vector3,normal:Vector3)->void:
	v.append(a)
	if (z-a).cross(c-a).dot(normal)>0.0:
		v.append(c)
		v.append(z)
	else:
		v.append(z)
		v.append(c)
	n.append(normal)
	n.append(normal)
	n.append(normal)

static func _f_profile(b:Builder,poly:PackedVector2Array,z:float,d:float,color:Color)->void:
	# Genuine cut wood profile, closed front/back and side faces with normals.
	var indices:=Geometry2D.triangulate_polygon(poly)
	if indices.is_empty():
		return
	var vertices:Array[Vector3]=[]
	var normals:Array[Vector3]=[]
	for i in range(0,indices.size(),3):
		var pa:=poly[indices[i]]
		var pb:=poly[indices[i+1]]
		var pc:=poly[indices[i+2]]
		for sign_ in [-1.0,1.0]:
			var face_z:float=z+d*.5*float(sign_)
			_f_tri(vertices,normals,Vector3(pa.x,pa.y,face_z),Vector3(pb.x,pb.y,face_z),Vector3(pc.x,pc.y,face_z),Vector3(0,0,sign_))
	var winding:float=1.0 if not Geometry2D.is_polygon_clockwise(poly) else -1.0
	for i in range(poly.size()):
		var pa:=poly[i]
		var pb:=poly[(i+1)%poly.size()]
		var edge:=pb-pa
		if edge.length_squared()<0.0000001:continue
		var side:=Vector3(edge.y,-edge.x,0).normalized()*winding
		var a0:=Vector3(pa.x,pa.y,z-d*.5)
		var a1:=Vector3(pa.x,pa.y,z+d*.5)
		var b0:=Vector3(pb.x,pb.y,z-d*.5)
		var b1:=Vector3(pb.x,pb.y,z+d*.5)
		_f_tri(vertices,normals,a0,b0,b1,side)
		_f_tri(vertices,normals,a0,b1,a1,side)
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=PackedVector3Array(vertices)
	arrays[Mesh.ARRAY_NORMAL]=PackedVector3Array(normals)
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	b.add(mesh,Vector3.ZERO,Vector3.ONE,color)

static func _f_arch(b:Builder,width:float,y0:float,y1:float,z:float,d:float,scallops:int,color:Color)->void:
	var poly:=PackedVector2Array([Vector2(-width*.5,y0),Vector2(width*.5,y0)])
	var steps:=scallops*8
	for i in range(steps+1):
		var t:=float(i)/steps
		var arch:=sin(t*PI)
		var scallop:=absf(sin(t*PI*scallops))
		var y:=y0+(y1-y0)*(.66+.21*arch+.13*scallop)
		poly.append(Vector2(width*(.5-t),y))
	_f_profile(b,poly,z,d,color)

static func _f_apron(b:Builder,width:float,y0:float,y1:float,z:float,d:float,scallops:int,color:Color)->void:
	var poly:=PackedVector2Array()
	var steps:=scallops*8
	for i in range(steps+1):
		var t:=float(i)/steps
		poly.append(Vector2(width*(t-.5),y0+(y1-y0)*.34*(1.0-absf(sin(t*PI*scallops)))))
	poly.append(Vector2(width*.5,y1))
	poly.append(Vector2(-width*.5,y1))
	_f_profile(b,poly,z,d,color)

static func _f_cushion_seam(b:Builder,y:float,x_radius:float,z_radius:float,c:Color,count:=18)->void:
	for i in range(count):
		var t:=TAU*i/count
		_f_stitch(b,Vector3(cos(t)*x_radius,y,sin(t)*z_radius),.030,c,-t-PI*.5)

# QA1.1 textile tooling — low-sided tubular embroidery and sculpted fabric
# panels. All triangles are written into the original single-surface batch.
static func _tx_tube(b:Builder,pts:PackedVector3Array,radius:float,col:Color,closed:=false,sides:=6)->void:
	var n:=pts.size()
	if n<2:return
	var start:=b.vertices.size()
	for i in range(n):
		var prev:=pts[(i-1+n)%n] if closed or i>0 else pts[i]
		var nxt:=pts[(i+1)%n] if closed or i<n-1 else pts[i]
		var tang:Vector3=(nxt-prev).normalized()
		var seed:=Vector3.UP if absf(tang.dot(Vector3.UP))<.92 else Vector3.RIGHT
		var u:=tang.cross(seed).normalized()
		var v:=tang.cross(u).normalized()
		for k in range(sides):
			var ang:=TAU*k/float(sides)
			var normal:=u*cos(ang)+v*sin(ang)
			b.vertices.append(pts[i]+normal*radius)
			b.normals.append(normal)
			b.append_color(col)
	for i in range(n if closed else n-1):
		var j:=(i+1)%n
		for k in range(sides):
			var l:=(k+1)%sides
			var a:=start+i*sides+k
			var c:=start+j*sides+k
			var q:=start+i*sides+l
			var d:=start+j*sides+l
			b.indices.append_array(PackedInt32Array([a,c,q,q,c,d]))

static func _tx_outline(kind:String,angle:float)->Vector2:
	if kind=="berry":
		return Vector2(.294*cos(angle)*(1.0-.23*sin(angle)),.222*sin(angle))
	var radial:=.76+.24*cos(5.0*(angle-PI*.5))
	return Vector2(cos(angle),sin(angle))*.254*radial

static func _tx_loft(b:Builder,kind:String,levels:Array,col:Color,sides:=64)->void:
	var start:=b.vertices.size()
	var n:=levels.size()
	for ring in range(n):
		var prof:Vector2=levels[ring]
		var prev:Vector2=levels[maxi(0,ring-1)]
		var nxt:Vector2=levels[mini(n-1,ring+1)]
		for i in range(sides):
			var angle:=TAU*i/float(sides)
			var edge:=_tx_outline(kind,angle)
			var az:=_tx_outline(kind,angle+.002)-_tx_outline(kind,angle-.002)
			var meridian:=Vector3(edge.x*(nxt.y-prev.y),nxt.x-prev.x,edge.y*(nxt.y-prev.y))
			var normal:=meridian.cross(Vector3(az.x,0,az.y)).normalized()
			b.vertices.append(Vector3(edge.x*prof.y,prof.x,edge.y*prof.y))
			b.normals.append(normal)
			b.append_color(col.lightened(.045*maxf(0.0,normal.y)))
	for j in range(n-1):
		for i in range(sides):
			var k:=(i+1)%sides
			var a:=start+j*sides+i
			var q:=start+j*sides+k
			var c:=start+(j+1)*sides+i
			var d:=start+(j+1)*sides+k
			b.indices.append_array(PackedInt32Array([a,q,c,q,d,c]))

static func _tx_pillow_seam(b:Builder,kind:String,y:float,ratio:float,pipe:Color,thread:Color)->void:
	var path:=PackedVector3Array()
	for i in range(64):
		var e:=_tx_outline(kind,TAU*i/64.0)*ratio
		path.append(Vector3(e.x,y,e.y))
	_tx_tube(b,path,.0042,pipe,true,6)
	for i in range(0,64,3):
		var p0:=path[i]
		var p1:=path[(i+1)%64]
		_tx_tube(b,PackedVector3Array([p0.lerp(p1,.15)+Vector3.UP*.0034,p0.lerp(p1,.82)+Vector3.UP*.0034]),.0017,thread,false,5)

static func _tx_rect_seam(b:Builder,x:float,z:float,y:float,corner:float,center:Vector2,r:float,col:Color)->void:
	var path:=PackedVector3Array()
	for n in range(4):
		var a0:=PI*.5*n
		var c:=Vector2(signf(cos(a0+PI*.25))*(x*.5-corner),signf(sin(a0+PI*.25))*(z*.5-corner))+center
		for k in range(5):
			var a:=a0+PI*.5*k/4.0
			var q:=c+Vector2(cos(a),sin(a))*corner
			path.append(Vector3(q.x,y,q.y))
	_tx_tube(b,path,r,col,true,6)

static func _tx_seed(b:Builder,ratio:float,angle:float,cream:Color,dark:Color)->void:
	# Match the actual upper fabric loft profile. Seed patches therefore sit
	# on the cloth, not beneath it, and share its tilted local tangent plane.
	var edge:=_tx_outline("berry",angle)
	var p:=edge*ratio
	var y:=0.25
	var slope:float=-.025/.33
	if ratio<=.37:
		y=lerpf(.258,.25,ratio/.37)
		slope=-.008/.37
	elif ratio<=.70:
		y=lerpf(.25,.225,(ratio-.37)/.33)
	elif ratio<=.91:
		y=lerpf(.225,.186,(ratio-.70)/.21)
		slope=-.039/.21
	else:
		y=lerpf(.186,.141,(ratio-.91)/.075)
		slope=-.045/.075
	var grad:=Vector3(p.x,0,p.y).normalized()
	var n:Vector3=(Vector3.UP-grad*(slope/maxf(edge.length(),.01))).normalized()
	var tangent:=Vector3(cos(angle),0,sin(angle))
	var xaxis:=n.cross(tangent).normalized()
	var zaxis:=xaxis.cross(n).normalized()
	var rot:=Basis(xaxis,n,zaxis).get_euler()
	if not _primitives.has("tx_seed"):
		var seed:=SphereMesh.new()
		seed.radius=.5
		seed.height=1.0
		seed.radial_segments=8
		seed.rings=4
		_primitives["tx_seed"]=seed
	var base:=Vector3(p.x,y,p.y)
	var seed_mesh:Mesh=_primitives["tx_seed"]
	b.add(seed_mesh,base+n*.001,Vector3(.023,.006,.032),dark,rot)
	b.add(seed_mesh,base+n*.003,Vector3(.015,.008,.023),cream,rot)

static func _tx_wicker(b:Builder,y0:float,y1:float,rx0:float,rz0:float,rx1:float,rz1:float,col:Color,highlight:Color,shadow:Color)->void:
	for row in range(7):
		var t:=float(row)/6.0
		var rx:=lerpf(rx0,rx1,t)
		var rz:=lerpf(rz0,rz1,t)
		var path:=PackedVector3Array()
		for i in range(48):
			var a:=TAU*i/48.0
			var ripple:=.004*cos(a*12.0+PI*row)
			path.append(Vector3((rx+ripple)*cos(a),lerpf(y0,y1,t),(rz+ripple)*sin(a)))
		_tx_tube(b,path,.0065,col.lerp(highlight,.36 if row%2 else .10),true,4)
	for i in range(24):
		var a:=TAU*i/24.0
		var path:=PackedVector3Array()
		for row in range(7):
			var t:=float(row)/6.0
			var ripple:=.005*cos(PI*(row+i))
			path.append(Vector3((lerpf(rx0,rx1,t)+ripple)*cos(a),lerpf(y0,y1,t),(lerpf(rz0,rz1,t)+ripple)*sin(a)))
		_tx_tube(b,path,.004,highlight.lerp(shadow,.18),false,4)

static func _tx_front_stitches(b:Builder,x0:float,x1:float,y:float,z:float,count:int,col:Color)->void:
	for i in range(count):
		var x:=lerpf(x0,x1,float(i)/maxf(1.0,float(count-1)))
		_tx_tube(b,PackedVector3Array([Vector3(x-.005,y,z),Vector3(x+.005,y,z)]),.0018,col,false,5)

# QA1.1 Tiny Things: hand-turned ceramic forms and deliberately low-cost details.
# Profile points are radius, local height, scallop amplitude; traversal from outer
# foot up toward rim (and down inner wall for an actual hollow vessel).
static func _tiny_lathe(b:Builder,p:Vector3,profile:Array,color:Color,segments:int=24,lobes:int=0)->void:
	var start:=b.vertices.size()
	var rows:=profile.size()
	for i in range(rows):
		var row:Vector3=profile[i]
		var before:Vector3=profile[maxi(i-1,0)]
		var after:Vector3=profile[mini(i+1,rows-1)]
		for j in range(segments):
			var angle:=TAU*j/segments
			var wave:=cos(angle*lobes) if lobes>0 else 0.0
			var r:=maxf(.0001,row.x+row.z*wave)
			var d_radius:=after.x-before.x+(after.z-before.z)*wave
			var d_angle:=-row.z*lobes*sin(angle*lobes) if lobes>0 else 0.0
			var across:=Vector3(d_angle*cos(angle)-r*sin(angle),0,d_angle*sin(angle)+r*cos(angle))
			var up:=Vector3(d_radius*cos(angle),after.y-before.y,d_radius*sin(angle))
			var normal:=up.cross(across).normalized()
			b.vertices.append(p+Vector3(r*cos(angle),row.y,r*sin(angle)))
			b.normals.append(normal if not normal.is_zero_approx() else Vector3.UP)
			b.append_color(color)
	for i in range(rows-1):
		for j in range(segments):
			var n:=(j+1)%segments
			var lo:=start+i*segments+j
			var ln:=start+i*segments+n
			var hi:=lo+segments
			var hn:=ln+segments
			b.indices.append_array(PackedInt32Array([lo,ln,hi,ln,hn,hi]))

# A physically open ceramic spout or visible thread tail, smooth swept circular
# profile in the local XY plane. Positions/radii are exact metres.
static func _tiny_sweep(b:Builder,path:Array,radii:Array,col:Color,segments:int=12)->void:
	var start:=b.vertices.size()
	for i in range(path.size()):
		var pos:Vector3=path[i]
		var direction:Vector3=(path[mini(i+1,path.size()-1)]-path[maxi(i-1,0)]).normalized()
		var side:=Vector3.BACK
		if absf(direction.dot(side))>.95:side=Vector3.RIGHT
		var other:=direction.cross(side).normalized()
		side=other.cross(direction).normalized()
		for j in range(segments):
			var angle:=TAU*j/segments
			var normal:=side*cos(angle)+other*sin(angle)
			b.vertices.append(pos+normal*float(radii[i]))
			b.normals.append(normal)
			b.append_color(col)
	for i in range(path.size()-1):
		for j in range(segments):
			var next:=(j+1)%segments
			var lo:=start+i*segments+j
			var ln:=start+i*segments+next
			var hi:=lo+segments
			var hn:=ln+segments
			b.indices.append_array(PackedInt32Array([lo,hi,ln,ln,hi,hn]))

# Low-poly bead, flattened petal or inlay with only 80 triangles. This keeps
# decorative detail visible while avoiding a full 16×8 sphere for every dot.
static func _tiny_bead(b:Builder,p:Vector3,s:Vector3,col:Color,r:=Vector3.ZERO)->void:
	var key:="tiny_bead_10x4"
	if not _primitives.has(key):
		var sphere:=SphereMesh.new()
		sphere.radius=.5
		sphere.height=1.
		sphere.radial_segments=10
		sphere.rings=3
		_primitives[key]=sphere
	b.add(_primitives[key],p,s,col,r)

static func _tiny_bloom(b:Builder,p:Vector3,r:float,petals:Color,center:Color,front:=true)->void:
	for j in range(5):
		var ang:=TAU*j/5.0
		if front:
			_tiny_bead(b,p+Vector3(cos(ang)*r*.47,sin(ang)*r*.47,0),Vector3(r*.82,r*.54,r*.18),petals,Vector3(0,0,ang))
		else:
			_tiny_bead(b,p+Vector3(cos(ang)*r*.47,0,sin(ang)*r*.47),Vector3(r*.82,r*.18,r*.54),petals,Vector3(0,-ang,0))
	_tiny_bead(b,p,Vector3(r*.52,r*.52,r*.22) if front else Vector3(r*.52,r*.22,r*.52),center)

static func _template(id:String,variant:int,_style:String,original:=false)->Dictionary:
	var key:="%s/%s"%[id,variant] + ("/original" if original else "")
	if _templates.has(key):
		return _templates[key]
	var colors: Array = PALETTES[variant]
	var a:=Color(colors[0]);var g:=Color(colors[1]);var cream:=Color(colors[2])
	var wood:=Color(colors[3]);var dark:=Color(colors[4]);var yellow:=Color(colors[5])
	var b:=Builder.new()
	var move:=Builder.new()
	var bulb:=Builder.new()
	var light_pos:=Vector3.ZERO
	var specs:Array=_specs(id)
	if specs.is_empty():return {}
	b.configure_parts(specs)
	move.configure_parts(specs)
	bulb.configure_parts(specs)
	match id:
		"ribbon_stool":
			# Heirloom spool stool: turned maple, a two-tone upholstered seat,
			# scalloped valance and little stitches around the piping.
			b.use_part("frame")
			_f_fourturn(b,.32,.24,.355,.079,wood,cream)
			for z in [-.12,.12]:
				b.use_part("frame")
				_c(b,Vector3(0,.15,z),Vector3(.036,.32,.036),wood,Vector3(0,0,PI*.5))
			b.use_part("valance")
			_c(b,Vector3(0,.353,0),Vector3(.47,.060,.37),cream)
			for i in range(12):
				var t:=TAU*i/12.0
				b.use_part("valance")
				_f_bead(b,Vector3(cos(t)*.216,.368,sin(t)*.166),Vector3(.088,.062,.070),dark,Vector3(0,-t,0))
			b.use_part("piping")
			_s(b,Vector3(0,.409,0),Vector3(.51,.108,.41),dark)
			b.use_part("seat")
			_s(b,Vector3(0,.466,0),Vector3(.50,.125,.40),a)
			b.use_part("piping")
			_f_cushion_seam(b,.481,.21,.166,cream,20)
			b.use_part("ribbon")
			_bow(b,Vector3(0,.452,.176),.20,cream,yellow)
		"scallop_dresser":
			# Real carcass + hollow drawer tray, not a solid cube with a fake face.
			b.use_part("legs")
			_f_fourturn(b,.62,.31,.12,.081,wood,cream)
			b.use_part("cabinet")
			_q(b,Vector3(0,.135,-.105),Vector3(.77,.07,.54),dark)
			b.use_part("cabinet")
			_q(b,Vector3(0,.405,-.352),Vector3(.75,.55,.045),wood)
			for x in [-.354,.354]:
				b.use_part("cabinet")
				_q(b,Vector3(x,.398,-.105),Vector3(.075,.56,.54),a)
			for y in [.183,.343,.505,.639]:
				b.use_part("cabinet")
				_q(b,Vector3(0,y,-.105),Vector3(.67,.035,.51),cream)
			b.use_part("cabinet")
			_f_apron(b,.68,.14,.19,.179,.043,5,cream)
			b.use_part("top")
			_q(b,Vector3(0,.700,-.105),Vector3(.80,.057,.56),dark)
			b.use_part("top")
			_q(b,Vector3(0,.744,-.105),Vector3(.84,.072,.58),cream)
			for y in [.253,.412]:
				b.use_part("drawers")
				_q(b,Vector3(0,y,.159),Vector3(.67,.136,.060),g)
				b.use_part("drawers")
				_f_apron(b,.615,y-.058,y+.046,.190,.021,5,a)
				b.use_part("drawers")
				_q(b,Vector3(0,y+.043,.205),Vector3(.55,.013,.012),cream)
				for x in [-.19,.19]:
					b.use_part("handles")
					_f_bead(b,Vector3(x,y-.004,.216),Vector3(.057,.057,.027),wood)
					b.use_part("handles")
					_f_bead(b,Vector3(x,y-.004,.234),Vector3(.035,.035,.038),yellow)
				b.use_part("handles")
				_f_rosette(b,Vector3(0,y-.004,.207),.027,cream,dark)
			# The top drawer has bottom, sides, rear wall and rose-panel face.
			move.use_part("tray")
			_q(move,Vector3(0,.532,-.074),Vector3(.62,.032,.46),wood)
			for x in [-.294,.294]:
				move.use_part("tray")
				_q(move,Vector3(x,.568,-.074),Vector3(.034,.084,.46),cream)
			move.use_part("tray")
			_q(move,Vector3(0,.568,-.288),Vector3(.61,.084,.035),cream)
			move.use_part("upper_drawer")
			_q(move,Vector3(0,.574,.164),Vector3(.67,.124,.073),a)
			move.use_part("upper_drawer")
			_f_apron(move,.60,.520,.622,.207,.025,5,dark)
			move.use_part("bow")
			_bow(move,Vector3(0,.572,.248),.19,cream,yellow)
		"petal_bed":
			# Handcrafted petal headboard and foot rail; layered mattress,
			# folded corner blanket, quilt seams and two piped pillows.
			b.use_part("frame")
			_f_fourturn(b,.88,1.24,.16,.098,wood,cream)
			b.use_part("frame")
			_q(b,Vector3(0,.203,0),Vector3(1.13,.108,1.53),wood)
			b.use_part("frame")
			_q(b,Vector3(0,.261,0),Vector3(1.16,.055,1.55),cream)
			b.use_part("mattress")
			_q(b,Vector3(0,.347,0),Vector3(1.10,.153,1.45),cream)
			b.use_part("headboard")
			_f_arch(b,1.17,.269,.874,-.739,.111,5,dark)
			b.use_part("headboard")
			_f_arch(b,1.075,.324,.820,-.676,.034,5,a)
			b.use_part("headboard")
			_f_arch(b,.930,.370,.744,-.654,.020,3,cream)
			b.use_part("headboard")
			_f_sprig(b,Vector3(0,.615,-.641),.20,g,a,yellow)
			for x in [-.47,.47]:
				b.use_part("headboard")
				_f_bead(b,Vector3(x,.600,-.631),Vector3(.062,.062,.022),yellow)
			b.use_part("footboard")
			_f_arch(b,1.17,.207,.414,.739,.111,5,dark)
			b.use_part("footboard")
			_f_arch(b,1.06,.242,.374,.803,.020,5,a)
			b.use_part("footboard")
			_f_rosette(b,Vector3(0,.311,.819),.052,cream,yellow)
			b.use_part("quilt")
			_q(b,Vector3(0,.429,.206),Vector3(1.10,.073,1.00),dark)
			b.use_part("quilt")
			_q(b,Vector3(0,.477,.206),Vector3(1.065,.057,.985),a)
			# Separated quilt squares with seam channels, no coplanar faces.
			for ix in range(4):
				for iz in range(3):
					var x:=(ix-1.5)*.254
					var z:=(iz-1)*.287+.205
					b.use_part(["patch_rose","patch_cream","patch_leaf","patch_gold"][(ix+iz*3)%4])
					_q(b,Vector3(x,.512,z),Vector3(.245,.028,.278),[a,cream,g,yellow][(ix+iz*3)%4])
					if (ix+iz)%3==0:
						b.use_part("embroidery")
						_f_rosette(b,Vector3(x,.529,z),.038,a if (ix+iz)%2 else cream,yellow,false)
			for x in [-.45,.45]:
				for iz in range(4):
					b.use_part("embroidery")
					_f_stitch(b,Vector3(x,.526,-.10+.19*iz),.030,dark,PI*.5)
			for x in [-.278,.278]:
				b.use_part("pillows")
				_q(b,Vector3(x,.471,-.445),Vector3(.469,.116,.375),a)
				b.use_part("pillows")
				_q(b,Vector3(x,.481,-.445),Vector3(.448,.126,.355),cream)
				b.use_part("pillows")
				_f_bead(b,Vector3(x,.545,-.445),Vector3(.038,.016,.038),g)
				b.use_part("pillows")
				_f_stitch(b,Vector3(x-.15,.542,-.343),.050,dark)
				b.use_part("pillows")
				_f_stitch(b,Vector3(x+.15,.542,-.343),.050,dark)
			b.use_part("throw")
			_q(b,Vector3(-.401,.538,.525),Vector3(.257,.039,.277),g)
			for i in range(5):
				b.use_part("throw")
				_f_stitch(b,Vector3(-.50+i*.048,.561,.620),.030,cream)
		"sewing_desk":
			# Scalloped writing apron, tucked pencil drawer, turned legs and
			# a clear usable cream tabletop with a thin inset rim below it.
			b.use_part("legs")
			_f_fourturn(b,.77,.38,.660,.083,wood,cream)
			b.use_part("top")
			_q(b,Vector3(0,.685,0),Vector3(.94,.045,.55),dark)
			b.use_part("top")
			_q(b,Vector3(0,.745,0),Vector3(.98,.070,.58),cream)
			b.use_part("apron")
			_f_apron(b,.82,.563,.681,.244,.055,5,a)
			b.use_part("drawer")
			_q(b,Vector3(-.001,.637,.265),Vector3(.54,.070,.025),cream)
			b.use_part("handle")
			_f_bead(b,Vector3(0,.636,.282),Vector3(.054,.052,.018),yellow)
			for x in [-.346,.346]:
				b.use_part("flowers")
				_f_sprig(b,Vector3(x,.620,.275),.107,g,cream,yellow)
			b.use_part("braces")
			_q(b,Vector3(0,.304,-.188),Vector3(.72,.053,.061),g)
			for x in [-.382,.382]:
				b.use_part("braces")
				_q(b,Vector3(x,.305,0),Vector3(.049,.053,.31),wood)
		"tea_table":
			# Three graceful bent supports, petal-shaped apron and a clear
			# oval tabletop. The edge is moulded, not just a torus stack.
			for i in range(3):
				var angle:=TAU*i/3.0
				var dir:=Vector3(cos(angle),0,sin(angle))
				var foot:=Vector3(dir.x*.276,.027,dir.z*.226)
				var bend:=Vector3(dir.x*.18,.18,dir.z*.14)
				var high:=Vector3(dir.x*.21,.445,dir.z*.16)
				b.use_part("legs")
				_f_bead(b,foot,Vector3(.096,.054,.096),wood)
				b.use_part("legs")
				_line(b,foot,bend,.033,wood)
				b.use_part("legs")
				_f_bead(b,bend,Vector3(.075,.096,.075),cream)
				b.use_part("legs")
				_line(b,bend,high,.043,wood)
			b.use_part("apron")
			_s(b,Vector3(0,.475,0),Vector3(.73,.085,.61),dark)
			for i in range(16):
				var ang:=TAU*i/16.0
				b.use_part("apron")
				_f_bead(b,Vector3(cos(ang)*.328,.486,sin(ang)*.275),Vector3(.076,.061,.060),a,Vector3(0,-ang,0))
			b.use_part("rim")
			_c(b,Vector3(0,.523,0),Vector3(.77,.034,.66),cream)
			b.use_part("top")
			_c(b,Vector3(0,.554,0),Vector3(.735,.032,.625),a)
			# Pearl details only under the rim, never across the support top.
			for i in range(12):
				var ang:=TAU*i/12.0
				b.use_part("pearls")
				_f_bead(b,Vector3(cos(ang)*.344,.537,sin(ang)*.289),Vector3(.022,.021,.022),yellow)
		"window_bench":
			# A shaped wooden back, cream inlay, upholstered seat and
			# little arms outside the declared usable seating rectangle.
			b.use_part("legs")
			_f_fourturn(b,.78,.30,.220,.085,wood,cream)
			b.use_part("frame")
			_q(b,Vector3(0,.251,0),Vector3(.94,.077,.46),dark)
			b.use_part("frame")
			_f_apron(b,.83,.192,.270,.207,.054,5,a)
			b.use_part("backrest")
			_f_arch(b,.94,.292,.638,-.185,.094,5,dark)
			b.use_part("backrest")
			_f_arch(b,.860,.324,.603,-.132,.022,5,g)
			b.use_part("flowers")
			_f_sprig(b,Vector3(0,.502,-.115),.15,a,cream,yellow)
			for x in [-.35,.35]:
				b.use_part("flowers")
				_f_rosette(b,Vector3(x,.494,-.117),.041,cream,yellow)
			b.use_part("seat")
			_q(b,Vector3(0,.393,0),Vector3(.91,.118,.420),a)
			for x in [-.31,-.103,.103,.31]:
				b.use_part("seat_panels")
				_q(b,Vector3(x,.4485,.038),Vector3(.198,.011,.343),cream)
			# Front valance seam sits below the uninterrupted seat surface.
			for i in range(10):
				b.use_part("stitches")
				_f_bead(b,Vector3(-.37+i*.082,.404,.207),Vector3(.023,.018,.012),dark)
			for x in [-.451,.451]:
				b.use_part("arms")
				_c(b,Vector3(x,.399,.143),Vector3(.063,.264,.063),wood)
				b.use_part("arms")
				_q(b,Vector3(x,.523,-.007),Vector3(.073,.051,.313),cream)
				b.use_part("arms")
				_f_bead(b,Vector3(x,.540,.137),Vector3(.073,.057,.071),a)
		"bentwood_chair":
			# Open bentwood frame, carved crest, spindles and embroidered seat.
			b.use_part("legs")
			_f_fourturn(b,.37,.39,.343,.068,wood,cream)
			for z in [-.195,.195]:
				b.use_part("legs")
				_c(b,Vector3(0,.142,z),Vector3(.028,.36,.028),wood,Vector3(0,0,PI*.5))
			b.use_part("legs")
			_c(b,Vector3(0,.343,0),Vector3(.53,.059,.51),cream)
			b.use_part("seat")
			_s(b,Vector3(0,.402,0),Vector3(.52,.118,.49),a)
			b.use_part("stitches")
			_f_cushion_seam(b,.422,.207,.197,dark,18)
			for dir in [-1,1]:
				var x:float=float(dir)*.218
				b.use_part("back_frame")
				_line(b,Vector3(x,.38,-.208),Vector3(x*1.10,.64,-.258),.035,wood)
				b.use_part("back_frame")
				_f_bead(b,Vector3(x*1.10,.64,-.258),Vector3(.073,.080,.073),wood)
				b.use_part("back_frame")
				_line(b,Vector3(x*1.10,.64,-.258),Vector3(x*.88,.771,-.251),.034,wood)
			b.use_part("crest")
			_f_arch(b,.48,.651,.827,-.251,.068,3,dark)
			b.use_part("crest")
			_f_arch(b,.402,.668,.798,-.213,.020,3,cream)
			b.use_part("flower")
			_f_rosette(b,Vector3(0,.737,-.200),.046,a,yellow)
			for x in [-.122,0.0,.122]:
				b.use_part("spindles")
				_line(b,Vector3(x,.443,-.224),Vector3(x*.92,.655,-.244),.019,g)
				b.use_part("spindles")
				_f_bead(b,Vector3(x,.548,-.235),Vector3(.055,.075,.047),cream)
		"blush_bookcase":
			# Molded cabinet with open shelves, a scalloped cornice, book
			# spine tooling, a woven bin and asymmetric stack of notebooks.
			b.use_part("feet")
			_f_fourturn(b,.57,.27,.085,.066,wood,cream)
			b.use_part("cabinet")
			_q(b,Vector3(0,.549,-.177),Vector3(.67,.931,.065),cream)
			for x in [-.322,.322]:
				b.use_part("cabinet")
				_q(b,Vector3(x,.55,0),Vector3(.081,.943,.394),a)
				b.use_part("cabinet")
				_q(b,Vector3(x,.55,.196),Vector3(.044,.926,.015),cream)
			for y in [.106,.386,.677]:
				b.use_part("shelves")
				_q(b,Vector3(0,y,0),Vector3(.73,.080,.43),wood)
				b.use_part("shelves")
				_q(b,Vector3(0,y+.016,.208),Vector3(.68,.022,.013),cream)
			b.use_part("cornice")
			_f_apron(b,.642,.844,1.002,.174,.053,7,dark)
			b.use_part("cornice")
			_q(b,Vector3(0,1.016,0),Vector3(.73,.068,.43),cream)
			# Lower shelf has horizontal notebooks and a compact woven bin.
			for i in range(3):
				b.use_part("books")
				_q(b,Vector3(-.156,.176+i*.051,.006),Vector3(.265,.043,.245),[g,a,dark][i])
				b.use_part("spines")
				_f_small_box(b,Vector3(-.156,.181+i*.051,.130),Vector3(.239,.023,.008),cream)
			b.use_part("basket")
			_q(b,Vector3(.172,.246,.008),Vector3(.237,.197,.272),yellow)
			for y in [.186,.233,.280]:
				b.use_part("basket")
				_f_small_box(b,Vector3(.172,y,.146),Vector3(.216,.018,.010),wood)
			b.use_part("ribbon")
			_bow(b,Vector3(.172,.27,.151),.112,a,cream)
			for row in range(2):
				for i in range(5):
					var ht:=.148+.022*((i+row)%3)
					var x:=-.228+i*.108
					var y:=.423+row*.294+ht*.5
					b.use_part("books")
					_q(b,Vector3(x,y,-.027),Vector3(.083,ht,.253),[a,g,cream,dark,yellow][(i+2*row)%5])
					for band in [-1,1]:
						b.use_part("spines")
						_f_small_box(b,Vector3(x,y+band*ht*.32,.101),Vector3(.065,.013,.008),cream if i!=2 else dark)
			b.use_part("cornice")
			_f_rosette(b,Vector3(0,.934,.204),.037,cream,yellow)
		"tulip_stand":
			# Flower-shaped pedestal: petal skirt, sculpted stem and leaf
			# relief, with an uninterrupted usable top.
			b.use_part("base")
			_c(b,Vector3(0,.033,0),Vector3(.53,.066,.53),wood)
			b.use_part("base")
			_c(b,Vector3(0,.070,0),Vector3(.46,.045,.46),cream)
			b.use_part("stem")
			_f_bead(b,Vector3(0,.133,0),Vector3(.27,.117,.27),g)
			b.use_part("stem")
			_c(b,Vector3(0,.314,0),Vector3(.100,.374,.100),g)
			for dir in [-1,1]:
				b.use_part("stem")
				_f_bead(b,Vector3(dir*.074,.319,.014),Vector3(.182,.066,.083),g.lightened(.13),Vector3(0,0,dir*.76))
			b.use_part("stem")
			_f_bead(b,Vector3(0,.540,0),Vector3(.193,.158,.193),g)
			for i in range(6):
				var angle:=TAU*i/6.0
				b.use_part("petals")
				_f_bead(b,Vector3(cos(angle)*.146,.592,sin(angle)*.146),Vector3(.229,.155,.185),a,Vector3(0,-angle,0))
				b.use_part("pearls")
				_f_bead(b,Vector3(cos(angle)*.205,.628,sin(angle)*.205),Vector3(.029,.028,.029),cream)
			b.use_part("rim")
			_c(b,Vector3(0,.663,0),Vector3(.56,.042,.56),dark)
			b.use_part("top")
			_c(b,Vector3(0,.693,0),Vector3(.54,.034,.54),cream)
		"berry_cushion":
			b.use_part("fabric")
			_tx_loft(b,"berry",[Vector2(0,.001),Vector2(.005,.55),Vector2(.035,.82),Vector2(.10,.97),Vector2(.141,.985),Vector2(.186,.91),Vector2(.225,.70),Vector2(.25,.37),Vector2(.258,.001)],a)
			b.use_part("seam")
			_tx_pillow_seam(b,"berry",.141,.986,dark.lightened(.16),cream)
			# Felt leaf crown and individually embroidered scattered seeds.
			for i in range(5):
				var ang:=TAU*i/5.0
				var pos:=Vector3(.077*cos(ang),.25,-.052+.058*sin(ang))
				b.use_part("leaves")
				_s(b,pos,Vector3(.145,.034,.057),g,Vector3(0,-ang,0))
				b.use_part("leaves")
				_tx_tube(b,PackedVector3Array([pos-Vector3(cos(ang),0,sin(ang))*.053+Vector3.UP*.015,pos+Vector3(cos(ang),0,sin(ang))*.049+Vector3.UP*.012]),.0022,g.darkened(.22),false,5)
			b.use_part("leaves")
			_s(b,Vector3(0,.276,-.061),Vector3(.032,.024,.031),g.darkened(.18))
			for pair in [Vector2(.42,.5),Vector2(.42,2.64),Vector2(.58,1.18),Vector2(.58,1.96),Vector2(.70,.32),Vector2(.70,2.82),Vector2(.80,.78),Vector2(.80,2.36),Vector2(.84,1.34),Vector2(.84,1.80),Vector2(.76,3.50),Vector2(.76,5.93)]:
				b.use_part("seeds")
				_tx_seed(b,pair.x,pair.y,cream,dark)
		"star_pillow":
			b.use_part("fabric")
			_tx_loft(b,"star",[Vector2(0,.001),Vector2(.014,.53),Vector2(.04,.83),Vector2(.096,1.0),Vector2(.125,.99),Vector2(.171,.84),Vector2(.21,.56),Vector2(.224,.001)],yellow.lerp(a,.35))
			b.use_part("seam")
			_tx_pillow_seam(b,"star",.105,.997,dark.lightened(.48),cream)
			var stitched:=PackedVector3Array()
			for i in range(10):
				var ang:=PI*.5+TAU*i/10.0
				var r:=.060 if i%2==0 else .028
				stitched.append(Vector3(cos(ang)*r,.222,sin(ang)*r))
			b.use_part("stitches")
			_tx_tube(b,stitched,.0031,cream,true,6)
			b.use_part("button")
			_s(b,Vector3(0,.227,0),Vector3(.025,.014,.025),a)
		"patchwork_rug":
			b.use_part("edge")
			_q(b,Vector3(0,.009,0),Vector3(1.30,.018,1.04),dark)
			b.use_part("edge")
			_q(b,Vector3(0,.018,0),Vector3(1.26,.014,1.00),cream)
			for x in range(5):
				for z in range(4):
					var center:=Vector2((x-2)*.236,(z-1.5)*.226)
					var col:Color=[a.lightened(.05),cream,g.lightened(.08),yellow.lightened(.1)][(x+z*3)%4]
					b.use_part(["patch_rose","patch_cream","patch_leaf","patch_gold"][(x+z*3)%4])
					_q(b,Vector3(center.x,.023,center.y),Vector3(.226,.018,.216),col)
					# Quilt each square with thin running diamonds and tiny lock stitches.
					for side in range(4):
						var ang:=TAU*side/4.0
						var u:=Vector2(cos(ang),sin(ang))
						var v:=Vector2(cos(ang+PI*.5),sin(ang+PI*.5))
						var lo:=center+u*.070
						var hi:=center+v*.066
						for k in range(3):
							var q0:=lo.lerp(hi,float(k)/3.0+.035)
							var q1:=lo.lerp(hi,float(k)/3.0+.245)
							b.use_part("stitches")
							_tx_tube(b,PackedVector3Array([Vector3(q0.x,.032,q0.y),Vector3(q1.x,.032,q1.y)]),.0015,dark.lightened(.60),false,4)
			b.use_part("border")
			_tx_rect_seam(b,1.258,1.0,.027,.046,Vector2.ZERO,.004,cream)
			b.use_part("border")
			_tx_rect_seam(b,1.222,.962,.030,.041,Vector2.ZERO,.0024,a.lightened(.34))
		"folded_quilt":
			for i in range(3):
				var col:Color=[cream,g,a][i]
				var y:=.019+i*.040
				b.use_part(["fold_cream","fold_leaf","fold_rose"][i])
				_q(b,Vector3(0,y,0),Vector3(.393,.038,.31),col)
				b.use_part(["fold_cream","fold_leaf","fold_rose"][i])
				_tx_rect_seam(b,.382,.302,y+.004,.026,Vector2.ZERO,.0036,col.darkened(.15))
			for ix in range(3):
				for iz in range(2):
					var x:float=(ix-1)*.119
					var z:float=(iz-.5)*.144
					b.use_part(["patch_rose","patch_cream","patch_leaf","patch_gold"][(ix+iz*2)%4])
					_q(b,Vector3(x,.119,z),Vector3(.108,.012,.134),[a,cream,g,yellow][(ix+iz*2)%4])
					var pts:=PackedVector3Array([Vector3(x-.033,.126,z),Vector3(x,.126,z-.044),Vector3(x+.033,.126,z),Vector3(x,.126,z+.044)])
					b.use_part("stitches")
					_tx_tube(b,pts,.0015,cream,true,5)
			b.use_part("stitches")
			_tx_rect_seam(b,.385,.302,.121,.027,Vector2.ZERO,.003,cream)
		"honey_basket":
			b.use_part("wicker")
			_pot(b,Vector3(0,.129,0),Vector3(.483,.258,.421),wood.darkened(.16))
			b.use_part("wicker")
			_tx_wicker(b,.024,.247,.180,.156,.250,.218,wood,cream.lerp(wood,.45),wood.darkened(.25))
			for y in [.012,.254]:
				var ring:=PackedVector3Array()
				var radius:=.183 if y<.1 else .254
				for i in range(48):
					var t:=TAU*i/48.0
					ring.append(Vector3(radius*cos(t),y,radius*.87*sin(t)))
				b.use_part("wicker")
				_tx_tube(b,ring,.008,wood.lightened(.15),true,7)
			b.use_part("lining")
			_s(b,Vector3(0,.287,0),Vector3(.548,.075,.475),a)
			b.use_part("lining")
			_s(b,Vector3(0,.300,0),Vector3(.492,.074,.418),cream)
			b.use_part("rim")
			_t(b,Vector3(0,.265,0),Vector3(.53,.043,.468),cream)
			var edging:=PackedVector3Array()
			for i in range(96):
				var ang:=TAU*i/96.0
				edging.append(Vector3(.253*cos(ang),.253+.009*cos(ang*16.0),.219*sin(ang)))
			b.use_part("rim")
			_tx_tube(b,edging,.0085,a.lightened(.12),true,5)
			b.use_part("ribbon")
			_bow(b,Vector3(0,.203,.223),.205,a,dark)
			var handle:=PackedVector3Array()
			for i in range(13):
				var t:=PI*i/12.0
				handle.append(Vector3(.063*cos(t),.326+.025*sin(t),0))
			b.use_part("handle")
			_tx_tube(b,handle,.006,wood.darkened(.12),false,7)
		"ribbon_trunk":
			b.use_part("case")
			_q(b,Vector3(0,.202,0),Vector3(.710,.404,.431),wood)
			b.use_part("panels")
			_q(b,Vector3(0,.207,.217),Vector3(.62,.316,.022),a)
			b.use_part("panels")
			_q(b,Vector3(0,.443,0),Vector3(.75,.074,.46),a.lightened(.05))
			b.use_part("stitches")
			_tx_rect_seam(b,.733,.442,.412,.040,Vector2.ZERO,.0042,dark)
			b.use_part("stitches")
			_tx_rect_seam(b,.702,.438,.030,.037,Vector2.ZERO,.005,cream)
			for x in [-.247,.247]:
				b.use_part("straps")
				_q(b,Vector3(x,.237,.224),Vector3(.048,.345,.021),cream)
				b.use_part("straps")
				_q(b,Vector3(x,.475,0),Vector3(.052,.010,.433),cream)
				b.use_part("hardware")
				_q(b,Vector3(x,.314,.240),Vector3(.076,.060,.008),yellow)
				b.use_part("hardware")
				_s(b,Vector3(x,.314,.244),Vector3(.025,.028,.002),dark)
			b.use_part("hardware")
			_q(b,Vector3(0,.281,.234),Vector3(.126,.106,.016),yellow)
			b.use_part("hardware")
			_heart(b,Vector3(0,.284,.244),.075,.064,.002,a.darkened(.19))
			for x in [-.31,.31]:
				for y in [.071,.372]:
					b.use_part("hardware")
					_s(b,Vector3(x,y,.235),Vector3(.053,.052,.015),yellow)
			b.use_part("stitches")
			_tx_front_stitches(b,-.185,.185,.149,.230,12,cream)
		"hatbox":
			b.use_part("body")
			_c(b,Vector3(0,.130,0),Vector3(.326,.26,.326),a)
			b.use_part("lid")
			_c(b,Vector3(0,.278,0),Vector3(.35,.048,.35),cream)
			b.use_part("bands")
			_t(b,Vector3(0,.253,0),Vector3(.346,.021,.346),g)
			b.use_part("bands")
			_t(b,Vector3(0,.035,0),Vector3(.331,.025,.331),g.darkened(.14))
			for i in range(20):
				var t:=TAU*i/20.0
				b.use_part("lid")
				_s(b,Vector3(cos(t)*.153,.232,sin(t)*.153),Vector3(.033,.055,.030),cream.lightened(.03))
			b.use_part("ribbon")
			_q(b,Vector3(0,.143,.163),Vector3(.053,.252,.015),g)
			b.use_part("ribbon")
			_q(b,Vector3(0,.306,0),Vector3(.054,.008,.321),g)
			b.use_part("ribbon")
			_bow(b,Vector3(0,.190,.170),.127,g,yellow)
			b.use_part("medallion")
			_s(b,Vector3(0,.099,.172),Vector3(.046,.047,.011),cream)
			b.use_part("medallion")
			_heart(b,Vector3(0,.098,.179),.028,.027,.009,dark)
		"sewing_caddy":
			b.use_part("base")
			_q(b,Vector3(0,.049,0),Vector3(.401,.098,.300),wood)
			b.use_part("case")
			_q(b,Vector3(0,.104,-.133),Vector3(.401,.160,.035),a)
			b.use_part("case")
			_q(b,Vector3(0,.071,.1375),Vector3(.401,.093,.029),a)
			for dir in [-1,1]:
				b.use_part("case")
				_q(b,Vector3(dir*.182,.106,0),Vector3(.034,.163,.275),a)
				b.use_part("handle")
				_line(b,Vector3(dir*.154,.176,-.034),Vector3(dir*.154,.300,-.034),.014,wood)
			var handle:=PackedVector3Array([Vector3(-.154,.28,-.034),Vector3(-.149,.306,-.034),Vector3(-.12,.325,-.034),Vector3(.12,.325,-.034),Vector3(.149,.306,-.034),Vector3(.154,.28,-.034)])
			b.use_part("handle")
			_tx_tube(b,handle,.013,dark,false,8)
			for i in range(3):
				var x:float=(i-1)*.102
				var col:Color=[a,g,yellow][i]
				b.use_part(["thread_rose","thread_leaf","thread_gold"][i])
				_c(b,Vector3(x,.139,.047),Vector3(.065,.103,.065),col)
				for y in [.093,.188]:
					b.use_part("reels")
					_c(b,Vector3(x,y,.047),Vector3(.084,.013,.084),cream)
				for y in [.119,.139,.159]:
					b.use_part(["thread_rose","thread_leaf","thread_gold"][i])
					_t(b,Vector3(x,y,.047),Vector3(.063,.014,.063),col.darkened(.22))
			b.use_part("pincushion")
			_s(b,Vector3(.078,.194,-.062),Vector3(.112,.10,.110),yellow)
			b.use_part("trim")
			_tx_rect_seam(b,.354,.259,.051,.026,Vector2.ZERO,.003,cream)
			b.use_part("trim")
			_heart(b,Vector3(0,.073,.153),.077,.067,.004,cream)
		"letter_rack":
			b.use_part("base")
			_q(b,Vector3(0,.035,0),Vector3(.370,.070,.220),wood)
			for x in [-.165,.165]:
				b.use_part("rack")
				_q(b,Vector3(x,.127,0),Vector3(.037,.222,.193),a)
				b.use_part("rack")
				_s(b,Vector3(x,.240,-.045),Vector3(.040,.12,.11),a)
			for i in range(3):
				var y:float=.157+i*.047
				var z:float=.046-i*.056
				var col:Color=[g,cream,a][i]
				b.use_part(["letter_leaf","letter_cream","letter_rose"][i])
				_q(b,Vector3(0,y,z),Vector3(.307,.19,.018),col,Vector3(-.10,0,0))
				var front:float=z+.011
				b.use_part(["letter_leaf","letter_cream","letter_rose"][i])
				_tx_tube(b,PackedVector3Array([Vector3(-.141,y+.075,front-.008),Vector3(0,y-.004,front),Vector3(.141,y+.075,front-.008)]),.0019,col.darkened(.23),false,5)
				b.use_part("seals")
				_s(b,Vector3(0,y-.009,front+.002),Vector3(.025,.025,.007),yellow)
			b.use_part("front")
			_q(b,Vector3(0,.072,.089),Vector3(.330,.080,.032),dark)
			b.use_part("front")
			_heart(b,Vector3(0,.083,.108),.068,.067,.003,cream)
			b.use_part("front")
			_tx_front_stitches(b,-.125,.125,.057,.107,10,a.lightened(.3))
		"buttercup_lamp":
			# Turned porcelain foot, soft leaf-green baluster, scalloped buttercup bell
			# with a real rolled rim and eight embossed brass-yellow flower studs.
			b.use_part("base")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.001,0,0),Vector3(.118,0,0),Vector3(.132,.009,0),Vector3(.135,.023,0),Vector3(.126,.045,0),Vector3(.102,.061,0),Vector3(.001,.061,0)],cream)
			b.use_part("stem")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.046,.058,0),Vector3(.057,.08,0),Vector3(.075,.12,0),Vector3(.069,.158,0),Vector3(.035,.219,0),Vector3(.023,.289,0),Vector3(.038,.326,0)],g)
			b.use_part("metal")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.059,.083,0),Vector3(.062,.089,0),Vector3(.061,.094,0)],yellow)
			b.use_part("shade")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.162,.321,.010),Vector3(.168,.332,.009),Vector3(.158,.352,.008),Vector3(.133,.394,.008),Vector3(.104,.444,.006),Vector3(.072,.494,.004),Vector3(.051,.530,.002),Vector3(.052,.541,.001),Vector3(.043,.540,0),Vector3(.042,.526,0),Vector3(.083,.456,.003),Vector3(.119,.401,.006),Vector3(.145,.349,.008),Vector3(.152,.331,.007),Vector3(.162,.321,.010)],a,40,8)
			b.use_part("rim")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.156,.320,.010),Vector3(.166,.322,.010),Vector3(.171,.330,.009),Vector3(.168,.337,.009),Vector3(.161,.340,.009)],cream,40,8)
			b.use_part("rim")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.052,.530,0),Vector3(.055,.536,0),Vector3(.049,.541,0)],cream)
			b.use_part("rim")
			_c(b,Vector3(0,.537,0),Vector3(.093,.008,.093),cream)
			b.use_part("metal")
			_tiny_bead(b,Vector3(0,.549,0),Vector3(.036,.020,.036),yellow)
			for j in range(8):
				var ang:=TAU*j/8.0+PI/8.0
				b.use_part("metal")
				_tiny_bead(b,Vector3(cos(ang)*.146,.366,sin(ang)*.146),Vector3(.015,.019,.015),yellow)
			bulb.use_part("bulb")
			_tiny_bead(bulb,Vector3(0,.326,0),Vector3(.14,.064,.14),cream)
			light_pos=Vector3(0,.306,0)
		"mushroom_lamp":
			# Mushroom nightlight: raised fluted base, curved ceramic stem, organic
			# cap with real recessed underside lip and cream polka-dot inlays.
			b.use_part("base")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.001,0,0),Vector3(.137,0,0),Vector3(.147,.010,0),Vector3(.143,.028,0),Vector3(.121,.039,0),Vector3(.001,.040,0)],g,28)
			b.use_part("stem")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.075,.036,0),Vector3(.085,.059,0),Vector3(.074,.118,0),Vector3(.050,.185,0),Vector3(.060,.221,0),Vector3(.091,.263,0)],cream)
			b.use_part("underside")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.093,.218,0),Vector3(.143,.230,.002),Vector3(.187,.244,.003),Vector3(.190,.252,.003),Vector3(.178,.269,.003),Vector3(.096,.270,0),Vector3(.001,.279,0)],wood,32,8)
			b.use_part("shade")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.113,.252,0),Vector3(.182,.248,.003),Vector3(.201,.261,.002),Vector3(.195,.282,.002),Vector3(.164,.334,.002),Vector3(.118,.378,.001),Vector3(.064,.405,0),Vector3(.020,.415,0),Vector3(.001,.416,0)],a,32,8)
			for j in range(7):
				var ang:=TAU*j/7.0
				var rad:=.135 if j%2==0 else .105
				var py:=.354 if j%2==0 else .386
				b.use_part("dots")
				_tiny_bead(b,Vector3(cos(ang)*rad,py,sin(ang)*rad),Vector3(.048,.012,.037),cream,Vector3(sin(ang)*.67,0,-cos(ang)*.67))
			b.use_part("dots")
			_tiny_bead(b,Vector3(.013,.414,-.015),Vector3(.032,.010,.025),cream)
			bulb.use_part("bulb")
			_tiny_bead(bulb,Vector3(0,.248,0),Vector3(.19,.060,.19),cream)
			light_pos=Vector3(0,.221,0)
		"reading_floor_lamp":
			# Spindle floor lamp with a stepped, heavy ceramic foot, petal-knit
			# drum shade, rolled cream trim and miniature tie detail.
			b.use_part("base")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.001,0,0),Vector3(.186,0,0),Vector3(.200,.010,0),Vector3(.204,.029,0),Vector3(.197,.054,0),Vector3(.148,.079,0),Vector3(.001,.08,0)],wood,32)
			b.use_part("stem")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.102,.077,0),Vector3(.094,.104,0),Vector3(.061,.133,0),Vector3(.043,.18,0),Vector3(.048,.218,0),Vector3(.027,.249,0),Vector3(.022,.624,0),Vector3(.035,.668,0),Vector3(.050,.695,0),Vector3(.037,.731,0),Vector3(.027,.784,0),Vector3(.043,.837,0)],g,24)
			for y in [.135,.242,.731]:
				b.use_part("metal")
				_tiny_lathe(b,Vector3.ZERO,[Vector3(.040,y-.008,0),Vector3(.054,y,0),Vector3(.039,y+.008,0)],yellow,20)
			b.use_part("bow")
			_bow(b,Vector3(0,.69,.045),.15,cream,yellow)
			b.use_part("shade")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.207,.797,.010),Vector3(.214,.811,.010),Vector3(.205,.837,.010),Vector3(.193,.894,.010),Vector3(.174,.982,.009),Vector3(.147,1.063,.006),Vector3(.115,1.127,.003),Vector3(.115,1.139,.003),Vector3(.104,1.139,.002),Vector3(.105,1.128,.002),Vector3(.138,1.062,.005),Vector3(.165,.982,.008),Vector3(.194,.838,.009),Vector3(.202,.814,.009),Vector3(.207,.797,.010)],a,48,12)
			b.use_part("rim")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.207,.794,.010),Vector3(.218,.798,.010),Vector3(.223,.809,.009),Vector3(.218,.821,.009),Vector3(.207,.826,.009)],cream,48,12)
			b.use_part("rim")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.111,1.126,.003),Vector3(.121,1.135,.003),Vector3(.117,1.146,.003),Vector3(.108,1.149,.002)],cream,48,12)
			b.use_part("rim")
			_c(b,Vector3(0,1.141,0),Vector3(.216,.008,.216),cream)
			b.use_part("metal")
			_tiny_bead(b,Vector3(0,1.155,0),Vector3(.05,.048,.05),yellow)
			for j in range(12):
				var ang:=TAU*j/12.0+PI/12.0
				b.use_part("metal")
				_tiny_bead(b,Vector3(cos(ang)*.194,.849,sin(ang)*.194),Vector3(.013,.016,.013),yellow)
			bulb.use_part("bulb")
			_tiny_bead(bulb,Vector3(0,.815,0),Vector3(.21,.078,.21),cream)
			light_pos=Vector3(0,.787,0)
		"tea_cup":
			# Double-lipped saucer and genuinely recessed cup full of warm tea.
			var cup:=Vector3(-.022,0,0)
			b.use_part("saucer")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.001,0,0),Vector3(.063,0,0),Vector3(.071,.005,0),Vector3(.102,.019,0),Vector3(.109,.031,0),Vector3(.105,.039,0),Vector3(.087,.030,0),Vector3(.068,.024,0),Vector3(.001,.027,0)],cream,32)
			b.use_part("cup")
			_tiny_lathe(b,cup,[Vector3(.043,.028,0),Vector3(.048,.036,0),Vector3(.061,.062,0),Vector3(.070,.109,0),Vector3(.079,.165,0),Vector3(.080,.179,0),Vector3(.078,.186,0),Vector3(.069,.188,0),Vector3(.064,.179,0),Vector3(.065,.167,0),Vector3(.059,.113,0),Vector3(.048,.064,0),Vector3(.001,.051,0)],a,32)
			b.use_part("rim")
			_tiny_lathe(b,cup,[Vector3(.073,.179,0),Vector3(.080,.180,0),Vector3(.081,.184,0),Vector3(.077,.189,0),Vector3(.069,.188,0)],cream,32)
			b.use_part("tea")
			_c(b,cup+Vector3(0,.152,0),Vector3(.132,.006,.132),Color("#A97856"))
			b.use_part("handle")
			_t(b,Vector3(.080,.115,0),Vector3(.112,.060,.128),a,Vector3(PI/2,0,0))
			b.use_part("flower")
			_tiny_bloom(b,Vector3(-.022,.119,.071),.030,cream,yellow)
			b.use_part("leaves")
			_tiny_bead(b,Vector3(-.050,.103,.064),Vector3(.023,.009,.003),g,Vector3(0,0,.45))
			b.use_part("leaves")
			_tiny_bead(b,Vector3(.007,.103,.064),Vector3(.023,.009,.003),g,Vector3(0,0,-.45))
		"teapot":
			# Rounded porcelain body, foot ring, domed lid, swept hollow rising
			# spout and large tea-loop handle. Floral line embossed on front.
			b.use_part("body")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.001,0,0),Vector3(.059,0,0),Vector3(.070,.005,0),Vector3(.084,.023,0),Vector3(.115,.048,0),Vector3(.137,.096,0),Vector3(.143,.150,0),Vector3(.133,.206,0),Vector3(.110,.252,0),Vector3(.085,.271,0),Vector3(.001,.271,0)],g,32)
			b.use_part("lid")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.091,.260,0),Vector3(.099,.264,0),Vector3(.102,.274,0),Vector3(.095,.284,0),Vector3(.072,.302,0),Vector3(.040,.310,0),Vector3(.001,.310,0)],cream,32)
			b.use_part("knob")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.021,.306,0),Vector3(.029,.316,0),Vector3(.031,.327,0),Vector3(.024,.340,0),Vector3(.001,.350,0)],yellow,20)
			b.use_part("handle")
			_t(b,Vector3(-.153,.168,0),Vector3(.149,.076,.167),a,Vector3(PI/2,0,0))
			b.use_part("spout")
			_tiny_sweep(b,[Vector3(.100,.130,0),Vector3(.135,.144,0),Vector3(.168,.173,0),Vector3(.191,.211,0),Vector3(.203,.240,0),Vector3(.208,.253,0),Vector3(.211,.261,0)],[.049,.041,.032,.024,.019,.019,.015],g,16)
			b.use_part("rim")
			_tiny_sweep(b,[Vector3(.207,.250,0),Vector3(.211,.260,0)],[.020,.020],cream,16)
			b.use_part("flower")
			_tiny_bloom(b,Vector3(0,.149,.143),.048,a,yellow)
			b.use_part("flower")
			_tiny_bead(b,Vector3(-.047,.126,.134),Vector3(.033,.013,.004),cream,Vector3(0,0,.42))
			b.use_part("flower")
			_tiny_bead(b,Vector3(.047,.126,.134),Vector3(.033,.013,.004),cream,Vector3(0,0,-.42))
		"cake_stand":
			# Scalloped porcelain cake plate, turned pedestal, two sponge tiers,
			# jam seam, fluted frosting and miniature textured berries.
			b.use_part("pedestal")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.001,0,0),Vector3(.105,0,0),Vector3(.120,.005,0),Vector3(.122,.014,0),Vector3(.107,.030,0),Vector3(.085,.041,0),Vector3(.046,.056,0),Vector3(.033,.085,0),Vector3(.044,.110,0),Vector3(.065,.121,0)],cream,28)
			b.use_part("plate")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.066,.11,0),Vector3(.142,.118,.006),Vector3(.168,.130,.006),Vector3(.168,.140,.006),Vector3(.160,.151,.006),Vector3(.001,.151,0)],g,40,10)
			b.use_part("sponge")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.116,.147,0),Vector3(.121,.153,0),Vector3(.124,.199,0),Vector3(.120,.205,0)],yellow,32)
			b.use_part("jam")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.121,.200,0),Vector3(.125,.207,0),Vector3(.124,.214,0),Vector3(.120,.218,0)],a,32)
			b.use_part("sponge")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.120,.211,0),Vector3(.124,.219,0),Vector3(.125,.251,0),Vector3(.123,.259,0)],yellow,32)
			b.use_part("icing")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.124,.248,.002),Vector3(.128,.261,.003),Vector3(.122,.279,.003),Vector3(.111,.285,0),Vector3(.001,.287,0)],cream,40,10)
			for j in range(10):
				var ang:=TAU*j/10.0
				b.use_part("icing")
				_tiny_bead(b,Vector3(cos(ang)*.120,.258,sin(ang)*.120),Vector3(.026,.034,.026),cream)
			for j in range(3):
				var ang:=TAU*j/3.0
				var bp:=Vector3(cos(ang)*.063,.282,sin(ang)*.063)
				b.use_part("berries")
				_tiny_lathe(b,bp,[Vector3(.006,0,0),Vector3(.017,.011,0),Vector3(.024,.027,0),Vector3(.021,.044,0),Vector3(.011,.051,0),Vector3(.001,.052,0)],dark,16)
				for k in range(3):
					var a2:=TAU*k/3.0
					b.use_part("leaves")
					_tiny_bead(b,bp+Vector3(cos(a2)*.010,.051,sin(a2)*.010),Vector3(.022,.006,.010),g,Vector3(0,-a2,0))
				for k in range(4):
					var a2:=TAU*k/4.0
					b.use_part("seeds")
					_tiny_bead(b,bp+Vector3(cos(a2)*.023,.027,sin(a2)*.023),Vector3(.004,.009,.004),yellow)
		"strawberry_clock":
			# Berry-shaped travel alarm: self-standing brass feet, raised
			# bezel, twelve marks, hand pin, paired bells and bridge handle.
			for x in [-.072,.072]:
				b.use_part("feet")
				_tiny_bead(b,Vector3(x,.028,.010),Vector3(.070,.056,.085),wood)
			b.use_part("case")
			_s(b,Vector3(0,.174,0),Vector3(.278,.276,.166),a)
			b.use_part("bezel")
			_t(b,Vector3(0,.178,.075),Vector3(.239,.072,.239),dark,Vector3(PI/2,0,0))
			b.use_part("face")
			_c(b,Vector3(0,.178,.083),Vector3(.215,.023,.215),cream,Vector3(PI/2,0,0))
			for j in range(12):
				var ang:=TAU*j/12.0
				var rr:=.087
				b.use_part("hands")
				_tiny_bead(b,Vector3(cos(ang)*rr,.178+sin(ang)*rr,.098),Vector3(.019 if j%3==0 else .010,.006,.005),dark,Vector3(0,0,ang))
			b.use_part("hands")
			_tiny_sweep(b,[Vector3(0,.178,.100),Vector3(-.024,.237,.100)],[.006,.004],dark,10)
			b.use_part("hands")
			_tiny_sweep(b,[Vector3(0,.178,.101),Vector3(.050,.165,.101)],[.007,.003],dark,10)
			b.use_part("bells")
			_tiny_bead(b,Vector3(0,.178,.103),Vector3(.019,.019,.009),yellow)
			for x in [-.092,.092]:
				b.use_part("bells")
				_tiny_lathe(b,Vector3(x,.292,0),[Vector3(.021,0,0),Vector3(.039,.012,0),Vector3(.044,.025,0),Vector3(.036,.044,0),Vector3(.020,.056,0),Vector3(.001,.056,0)],yellow,20)
				b.use_part("bells")
				_tiny_bead(b,Vector3(x,.349,0),Vector3(.024,.020,.024),cream)
			b.use_part("handle")
			_t(b,Vector3(0,.330,0),Vector3(.087,.035,.052),dark,Vector3(PI/2,0,0))
		"milk_bottle":
			# Porcelain milk jug with smooth shoulder, collar and fluted screw
			# cap, wrapped paper-like label seam and flower insignia.
			b.use_part("body")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.001,0,0),Vector3(.073,0,0),Vector3(.087,.006,0),Vector3(.096,.019,0),Vector3(.098,.080,0),Vector3(.097,.164,0),Vector3(.087,.199,0),Vector3(.066,.224,0),Vector3(.045,.240,0),Vector3(.045,.281,0),Vector3(.001,.281,0)],cream,32)
			b.use_part("label")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.098,.071,0),Vector3(.100,.077,0),Vector3(.099,.157,0),Vector3(.098,.166,0)],a,32)
			for y in [.072,.163]:
				b.use_part("bands")
				_tiny_lathe(b,Vector3.ZERO,[Vector3(.097,y,0),Vector3(.100,y+.004,0),Vector3(.099,y+.006,0)],yellow,32)
			b.use_part("cap")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.047,.253,0),Vector3(.051,.257,0),Vector3(.051,.266,0)],g,24)
			b.use_part("cap")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.056,.270,.002),Vector3(.058,.278,.002),Vector3(.057,.309,.002),Vector3(.050,.317,0),Vector3(.001,.318,0)],g,36,12)
			b.use_part("flower")
			_tiny_bloom(b,Vector3(0,.118,.100),.034,cream,yellow,true)
		"notebook":
			# Hardcover diary, rounded corner binding, real paper block and
			# tiny sewn cover label; bookmark tucked below paper-edge lines.
			b.use_part("covers")
			_q(b,Vector3(0,.007,0),Vector3(.296,.014,.226),a)
			b.use_part("paper")
			_q(b,Vector3(0,.037,0),Vector3(.280,.052,.210),cream)
			b.use_part("covers")
			_q(b,Vector3(0,.067,0),Vector3(.297,.018,.228),a)
			b.use_part("binding")
			_q(b,Vector3(-.132,.037,0),Vector3(.023,.071,.222),dark)
			for y in [.020,.028,.035,.043,.050]:
				b.use_part("paper")
				_q(b,Vector3(.010,y,.105),Vector3(.252,.0018,.003),wood.lightened(.36))
			b.use_part("bookmark")
			_q(b,Vector3(.092,.073,0),Vector3(.030,.007,.220),g)
			b.use_part("label")
			_q(b,Vector3(.060,.074,-.020),Vector3(.113,.006,.096),cream)
			b.use_part("flower")
			_tiny_bloom(b,Vector3(.060,.078,-.020),.030,a,yellow,false)
			for x in [-.110,.125]:
				for z in [-.087,.087]:
					b.use_part("studs")
					_tiny_bead(b,Vector3(x,.075,z),Vector3(.015,.006,.015),yellow)
		"jewelry_box":
			# Velvet keepsake box with stepped lid, pearl-raised edge, little
			# brass escutcheon and a real ribbon clasp motif.
			b.use_part("base")
			_q(b,Vector3(0,.012,0),Vector3(.287,.024,.240),dark)
			b.use_part("body")
			_q(b,Vector3(0,.093,0),Vector3(.304,.161,.257),a)
			b.use_part("lid")
			_q(b,Vector3(0,.169,0),Vector3(.309,.011,.263),wood)
			b.use_part("lid")
			_q(b,Vector3(0,.192,0),Vector3(.316,.046,.273),cream)
			b.use_part("lid")
			_q(b,Vector3(0,.218,0),Vector3(.274,.013,.233),a)
			b.use_part("hardware")
			_tiny_bead(b,Vector3(0,.128,.131),Vector3(.072,.062,.014),yellow)
			b.use_part("hardware")
			_tiny_bloom(b,Vector3(0,.128,.137),.017,dark,cream)
			for x in [-.088,.088]:
				b.use_part("hardware")
				_q(b,Vector3(x,.167,-.130),Vector3(.048,.036,.018),yellow)
			for j in range(7):
				var xx:=-.114+j*.038
				b.use_part("pearls")
				_tiny_bead(b,Vector3(xx,.205,.132),Vector3(.016,.016,.012),cream)
			b.use_part("ribbon")
			_bow(b,Vector3(0,.230,0),.104,g,yellow)
		"perfume_bottle":
			# Hand-faceted flacon with a gently ribbed ceramic shoulder, layered
			# flower-shaped stopper and embossed oval gold-rimmed paper label.
			b.use_part("body")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.001,0,0),Vector3(.066,0,0),Vector3(.081,.006,0),Vector3(.087,.018,0),Vector3(.092,.047,0),Vector3(.092,.154,0),Vector3(.084,.182,0),Vector3(.062,.204,0),Vector3(.031,.217,0),Vector3(.001,.217,0)],a,12)
			b.use_part("collar")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.032,.204,0),Vector3(.040,.211,0),Vector3(.042,.222,0),Vector3(.040,.236,0),Vector3(.027,.242,0)],yellow,24)
			b.use_part("stopper")
			_tiny_lathe(b,Vector3.ZERO,[Vector3(.022,.238,0),Vector3(.036,.247,.003),Vector3(.040,.270,.004),Vector3(.028,.287,.002),Vector3(.001,.295,0)],cream,30,6)
			b.use_part("stopper")
			_tiny_bead(b,Vector3(0,.291,0),Vector3(.026,.014,.026),yellow)
			b.use_part("label")
			_tiny_bead(b,Vector3(0,.115,.087),Vector3(.116,.111,.010),yellow)
			b.use_part("label")
			_tiny_bead(b,Vector3(0,.115,.092),Vector3(.098,.093,.004),cream)
			b.use_part("flower")
			_tiny_bloom(b,Vector3(0,.117,.093),.027,dark,yellow)
		"spool_tray":
			# Shallow sewing tray, raised rim, three thread reels with real
			# concentric winding relief/core holes, and a tucked thread tail.
			b.use_part("tray")
			_q(b,Vector3(0,.016,0),Vector3(.398,.032,.208),wood)
			b.use_part("tray")
			_q(b,Vector3(0,.031,0),Vector3(.370,.015,.179),cream)
			for x in [-.185,.185]:
				b.use_part("tray")
				_q(b,Vector3(x,.037,0),Vector3(.026,.036,.203),wood)
			for z in [-.092,.092]:
				b.use_part("tray")
				_q(b,Vector3(0,.037,z),Vector3(.392,.036,.024),wood)
			for i in range(3):
				var xp:=-.119+i*.119
				var p:=Vector3(xp,0,0)
				var col:Color=[a,g,dark][i]
				b.use_part("reels")
				_tiny_lathe(b,p,[Vector3(.001,.038,0),Vector3(.047,.038,0),Vector3(.049,.044,0),Vector3(.048,.057,0),Vector3(.040,.065,0),Vector3(.001,.065,0)],cream,24)
				var winding:Array=[Vector3(.032,.062,0)]
				for j in range(12):
					winding.append(Vector3(.038,.063+j*.006,0))
					winding.append(Vector3(.035,.066+j*.006,0))
				winding.append(Vector3(.032,.139,0))
				b.use_part(["thread_rose","thread_leaf","thread_berry"][i])
				_tiny_lathe(b,p,winding,col,24)
				b.use_part("reels")
				_tiny_lathe(b,p,[Vector3(.032,.137,0),Vector3(.046,.139,0),Vector3(.049,.146,0),Vector3(.049,.158,0),Vector3(.045,.164,0),Vector3(.017,.164,0),Vector3(.014,.158,0),Vector3(.014,.145,0)],cream,24)
				b.use_part("reels")
				_c(b,p+Vector3(0,.148,0),Vector3(.026,.004,.026),dark)
			b.use_part("tail")
			_tiny_sweep(b,[Vector3(-.12,.092,.038),Vector3(-.11,.055,.051),Vector3(-.073,.042,.067),Vector3(-.027,.041,.079),Vector3(.006,.041,.067)],[.003,.003,.003,.003,.0025],dark,8)
		"daisy_pot":
			b.use_part("pot")
			_pot(b,Vector3(0,.096,0),Vector3(.286,.192,.286),a)
			b.use_part("rim")
			_c(b,Vector3(0,.019,0),Vector3(.252,.038,.252),cream)
			b.use_part("pot")
			_c(b,Vector3(0,.187,0),Vector3(.292,.032,.292),a.lightened(.12))
			b.use_part("rim")
			_garden_rim(b,Vector3(0,.198,0),.303,.025,cream)
			b.use_part("soil")
			_c(b,Vector3(0,.192,0),Vector3(.238,.011,.238),wood.darkened(.17))
			for i in range(12):
				var ang:=TAU*i/12.0
				b.use_part("pot")
				_garden_bead(b,Vector3(cos(ang)*.111,.108,sin(ang)*.111),Vector3(.027,.091,.027),a.lightened(.14))
			b.use_part("badge")
			_garden_face_flower(b,Vector3(0,.106,.13),.035,cream,yellow)
			for i in range(3):
				var ang:=TAU*i/3.0
				var p:=Vector3(cos(ang)*.067,.355+i*.030,sin(ang)*.067)
				b.use_part("foliage")
				_line(b,Vector3(0,.2,0),p,.009,g.darkened(.19))
				b.use_part("foliage")
				_garden_leaf(b,Vector3(0,.235,0),Vector3(cos(ang+.9)*.117,.293,sin(ang+.9)*.117),.048,g)
				for k in range(8):
					var t:=TAU*k/8.0
					b.use_part("petals")
					_garden_bead(b,p+Vector3(cos(t)*.037,.012,sin(t)*.037),Vector3(.070,.024,.027),cream,Vector3(0,-t,.10))
				b.use_part("centers")
				_s(b,p+Vector3(0,.022,0),Vector3(.048,.030,.048),yellow)
		"tulip_planter":
			b.use_part("rim")
			_q(b,Vector3(0,.025,0),Vector3(.50,.05,.26),cream)
			b.use_part("pot")
			_q(b,Vector3(0,.12,0),Vector3(.52,.19,.28),a)
			b.use_part("rim")
			_q(b,Vector3(0,.212,0),Vector3(.55,.045,.315),cream)
			b.use_part("soil")
			_q(b,Vector3(0,.232,0),Vector3(.48,.016,.244),wood.darkened(.18))
			for x in [-.2,-.1,0,.1,.2]:
				b.use_part("pot")
				_q(b,Vector3(x,.119,.137),Vector3(.018,.125,.018),a.lightened(.17))
			b.use_part("badge")
			_garden_face_flower(b,Vector3(0,.124,.147),.043,cream,yellow)
			for i in range(3):
				var x:=(i-1)*.163
				var y:=.425+(.05 if i==1 else 0.0)
				var hue:Color=[a,yellow,dark.lightened(.25)][i]
				b.use_part("foliage")
				_line(b,Vector3(x,.24,0),Vector3(x,y,0),.011,g.darkened(.17))
				b.use_part("foliage")
				_garden_leaf(b,Vector3(x,.27,0),Vector3(x-.047,.39,.05),.053,g)
				b.use_part("foliage")
				_garden_leaf(b,Vector3(x,.29,0),Vector3(x+.04,.40,-.047),.049,g.lightened(.08))
				b.use_part(["tulip_rose","tulip_gold","tulip_berry"][i])
				_s(b,Vector3(x,y,0),Vector3(.078,.090,.080),hue.darkened(.09))
				for k in range(6):
					var t:=TAU*k/6.0
					b.use_part(["tulip_rose","tulip_gold","tulip_berry"][i])
					_garden_bead(b,Vector3(x+cos(t)*.033,y+.033,sin(t)*.033),Vector3(.058,.112,.040),hue.lightened(.10*(k%2)),Vector3(sin(t)*.27,0,-cos(t)*.27))
				b.use_part("centers")
				_garden_bead(b,Vector3(x,y+.060,0),Vector3(.041,.032,.041),yellow)
		"succulent_bowl":
			b.use_part("rim")
			_c(b,Vector3(0,.012,0),Vector3(.25,.024,.25),cream)
			b.use_part("bowl")
			_s(b,Vector3(0,.063,0),Vector3(.335,.125,.335),a)
			b.use_part("rim")
			_garden_rim(b,Vector3(0,.118,0),.336,.029,cream)
			b.use_part("soil")
			_c(b,Vector3(0,.12,0),Vector3(.278,.021,.278),wood.darkened(.17))
			for i in range(9):
				var t:=TAU*i/9.0
				b.use_part("stones")
				_garden_bead(b,Vector3(cos(t)*.098,.135,sin(t)*.098),Vector3(.035,.025,.035),cream)
			for ring in range(3):
				var n:=[10,8,5][ring] as int
				for i in range(n):
					var t:=TAU*i/n+ring*.19
					var radius:float=[.089,.053,.025][ring]
					var p:=Vector3(cos(t)*radius,.150+ring*.020,sin(t)*radius)
					b.use_part("leaves")
					_garden_bead(b,p,Vector3(.118-ring*.025,.045,.045-ring*.007),g.lightened(ring*.09).lerp(a,.09),Vector3(0,-t,-.30-ring*.10))
			b.use_part("bud")
			_garden_bead(b,Vector3(0,.207,0),Vector3(.037,.037,.037),g.lightened(.25))
		"fern_pot":
			b.use_part("pot")
			_pot(b,Vector3(0,.118,0),Vector3(.35,.236,.35),a)
			b.use_part("base")
			_c(b,Vector3(0,.021,0),Vector3(.30,.042,.30),wood)
			b.use_part("rim")
			_garden_rim(b,Vector3(0,.236,0),.365,.030,cream)
			b.use_part("soil")
			_c(b,Vector3(0,.243,0),Vector3(.285,.015,.285),wood.darkened(.19))
			for i in range(10):
				var t:=TAU*i/10.0
				b.use_part("pot")
				_garden_bead(b,Vector3(cos(t)*.132,.13,sin(t)*.132),Vector3(.026,.126,.026),a.lightened(.14))
			for i in range(7):
				var t:=TAU*i/7.0
				var side:=Vector3(-sin(t),0,cos(t))
				var last:=Vector3(0,.25,0)
				for j in range(1,7):
					var f:=j/6.0
					var p:=Vector3(cos(t)*.225*f,.25+sin(f*PI*.79)*(.33+.037*(i%2)),sin(t)*.225*f)
					b.use_part("stems")
					_line(b,last,p,.006,g.darkened(.18))
					if j>1:
						var w:=.075*(1.0-.65*f)
						for sign_ in [-1,1]:
							b.use_part("fronds")
							_garden_leaf(b,p,p+side*w*sign_+Vector3(cos(t)*w*.6,.021,sin(t)*w*.6),.026,g.lightened(.04*(j%3)))
					last=p
		"embroidery_hoop":
			b.use_part("hoop")
			_c(b,Vector3(0,.229,0),Vector3(.430,.047,.430),wood,Vector3(PI/2,0,0))
			b.use_part("cloth")
			_c(b,Vector3(0,.229,.023),Vector3(.375,.025,.375),cream,Vector3(PI/2,0,0))
			b.use_part("hoop")
			_t(b,Vector3(0,.229,.032),Vector3(.419,.031,.419),wood.lightened(.13),Vector3(PI/2,0,0))
			b.use_part("fastener")
			_q(b,Vector3(0,.456,0),Vector3(.085,.047,.055),yellow)
			for i in range(28):
				var t:=TAU*i/28.0
				b.use_part("stitches")
				_garden_bead(b,Vector3(cos(t)*.168,.229+sin(t)*.168,.037),Vector3(.021,.007,.008),dark.lightened(.30),Vector3(0,0,t+PI/2))
			for i in range(3):
				var x:=(i-1)*.085
				var y:=.265+(.054 if i==1 else 0.0)
				b.use_part("foliage")
				_line(b,Vector3(0,.105,.039),Vector3(x,y,.039),.006,g.darkened(.18))
				b.use_part("foliage")
				_garden_bead(b,Vector3(x*.65,.175,.041),Vector3(.057,.021,.010),g,Vector3(0,0,.6 if i%2==0 else -.6))
				b.use_part("flowers")
				_garden_face_flower(b,Vector3(x,y,.044),.039,[a,yellow,a.lightened(.17)][i],yellow)
			b.use_part("bow")
			_bow(b,Vector3(0,.123,.043),.073,a,yellow)
		"heart_clock":
			b.use_part("frame")
			_heart(b,Vector3(0,.230,0),.42,.435,.072,dark)
			b.use_part("body")
			_heart(b,Vector3(0,.236,.012),.387,.395,.071,a)
			b.use_part("face")
			_c(b,Vector3(0,.250,.046),Vector3(.238,.012,.238),cream,Vector3(PI/2,0,0))
			for i in range(12):
				var t:=TAU*i/12.0
				var p:=Vector3(sin(t)*.097,.250+cos(t)*.097,.053)
				b.use_part("hands")
				_garden_bead(b,p,Vector3(.013,.018 if i%3==0 else .009,.005),dark,Vector3(0,0,-t))
			b.use_part("hands")
			_line(b,Vector3(0,.250,.054),Vector3(-.043,.292,.054),.007,dark)
			b.use_part("hands")
			_line(b,Vector3(0,.250,.054),Vector3(.063,.278,.054),.005,dark)
			b.use_part("pin")
			_garden_bead(b,Vector3(0,.25,.054),Vector3(.022,.022,.005),yellow)
			b.use_part("flower")
			_garden_face_flower(b,Vector3(0,.095,.043),.037,cream,yellow)
		"scallop_shelf":
			b.use_part("top")
			_q(b,Vector3(0,.224,0),Vector3(.80,.072,.29),cream)
			b.use_part("rim")
			_q(b,Vector3(0,.182,.009),Vector3(.77,.025,.267),wood)
			for i in range(7):
				b.use_part("scallops")
				_garden_bead(b,Vector3((i-3)*.108,.166,.125),Vector3(.125,.081,.035),a)
			for x in [-.29,.29]:
				b.use_part("brackets")
				_q(b,Vector3(x,.105,-.082),Vector3(.085,.21,.097),wood)
				b.use_part("brackets")
				_line(b,Vector3(x,.036,-.08),Vector3(x,.175,.061),.025,a)
				b.use_part("flowers")
				_garden_face_flower(b,Vector3(x,.119,-.020),.032,cream,yellow)
			for x in [-.32,.32]:
				b.use_part("studs")
				_garden_bead(b,Vector3(x,.195,.130),Vector3(.023,.025,.021),yellow)
		"botanical_frame":
			b.use_part("frame")
			_q(b,Vector3(0,.275,0),Vector3(.42,.55,.072),wood)
			b.use_part("inlay")
			_q(b,Vector3(0,.275,.028),Vector3(.384,.509,.030),a)
			b.use_part("paper")
			_q(b,Vector3(0,.275,.040),Vector3(.338,.463,.017),cream)
			b.use_part("paper")
			_q(b,Vector3(0,.275,.051),Vector3(.292,.409,.008),Color("#F9E9D9"))
			for i in range(3):
				var x:=(i-1)*.081
				var y:=.36+(.05 if i==1 else 0.0)
				b.use_part("foliage")
				_line(b,Vector3(0,.115,.055),Vector3(x,y,.055),.005,g.darkened(.20))
				for j in range(2):
					b.use_part("foliage")
					_garden_bead(b,Vector3(x*.65+(j-.5)*.04,.19+j*.065,.055),Vector3(.067,.026,.006),g,Vector3(0,0,.6*(1 if j==0 else -1)))
				b.use_part("flowers")
				_garden_face_flower(b,Vector3(x,y,.055),.035,[a,yellow,a.lightened(.18)][i],yellow)
			b.use_part("flowers")
			_garden_bead(b,Vector3(0,.125,.055),Vector3(.041,.022,.008),yellow)
		"postcard_garland":
			var last:=Vector3(-.405,.29,-.012)
			for j in range(1,9):
				var x:=-.405+j*.10125
				var p:=Vector3(x,.29-.048*(1.0-pow(x/.405,2)),.002)
				b.use_part("rope")
				_line(b,last,p,.006,wood)
				last=p
			for i in range(4):
				var x:=-.30+i*.20
				var y:=.145+absf(x)*.125
				b.use_part("cards")
				_q(b,Vector3(x,y,0),Vector3(.176,.194,.029),cream,Vector3(0,0,(i-1.5)*.07))
				b.use_part(["card_rose","card_leaf","card_blush","card_gold"][i])
				_q(b,Vector3(x,y+.01,.016),Vector3(.145,.141,.009),[a,g,a.lightened(.17),yellow][i],Vector3(0,0,(i-1.5)*.07))
				b.use_part("pegs")
				_q(b,Vector3(x,y+.10,.008),Vector3(.027,.068,.036),wood)
				b.use_part("flowers")
				_garden_face_flower(b,Vector3(x,y+.015,.025),.047,cream,yellow)
				for j in range(2):
					b.use_part("ink")
					_q(b,Vector3(x,y-.05-j*.018,.017),Vector3(.060-j*.016,.004,.006),dark)
		"peg_rail":
			b.use_part("rail")
			_q(b,Vector3(0,.10,-.028),Vector3(.62,.187,.085),wood)
			b.use_part("inlay")
			_q(b,Vector3(0,.10,.01),Vector3(.585,.15,.028),cream)
			for x in [-.19,0,.19]:
				b.use_part("hearts")
				_heart(b,Vector3(x,.104,.033),.112,.110,.05,a)
				b.use_part("pegs")
				_c(b,Vector3(x,.074,.052),Vector3(.036,.037,.036),yellow,Vector3(PI/2,0,0))
				b.use_part("pegs")
				_garden_bead(b,Vector3(x,.074,.067),Vector3(.046,.044,.015),yellow.lightened(.09))
			for x in [-.276,.276]:
				b.use_part("screws")
				_garden_bead(b,Vector3(x,.10,.022),Vector3(.025,.025,.009),dark)
		_:
			if not extras.has(id):return {}
			var def:Dictionary=extras[id]
			var baker=CottageCatalog.new()
			baker.original=original
			baker.bake(def,b,move,bulb,_primitive,colors)
			light_pos=Vector3(0,def.height*.64,0)
	var lift:=-minf(b.get_bottom(),minf(move.get_bottom(),bulb.get_bottom()))
	b.shift_y(lift)
	move.shift_y(lift)
	bulb.shift_y(lift)
	light_pos.y+=lift
	var template:={"body":b.finish(),"drawer":move.finish(),"bulb":bulb.finish(),"light_pos":light_pos,
		"body_regions":b.regions,"drawer_regions":move.regions,"bulb_regions":bulb.regions}
	_templates[key]=template
	return template

# The part schema is data-only. Inspectors and save validation need not instantiate
# the mesh library, and returned dictionaries cannot mutate the registry.
static func _part_anchor(spec:Array,variant:int)->Color:
	return Color(PALETTES[variant][spec[2]]) if spec[2] is int else Color(spec[2])

static func get_color_parts(id:String,variant:int=0)->Array[Dictionary]:
	var result:Array[Dictionary]=[]
	if variant<0 or variant>=PALETTES.size():return result
	for spec in _specs(id):
		result.append({"id":spec[0],"label":spec[1],"default":"#"+_part_anchor(spec,variant).to_html(false).to_upper()})
	return result

static func get_pattern_parts(id:String,variant:int=0)->Array[Dictionary]:
	var parts:Array[Dictionary]=[]
	for part in get_color_parts(id,variant):
		# Bulbs are emissive glass, not printable, and keep their real light control.
		if part.id!="bulb":parts.append(part)
	return parts

static func _valid_rgb(raw:Variant)->bool:
	if not raw is String or raw.length()!=7 or raw[0]!="#":return false
	for i in range(1,7):
		if not "0123456789ABCDEFabcdef".contains(raw[i]):return false
	return true

static func is_valid_part_colors(id:String,raw:Variant)->bool:
	if _specs(id).is_empty() or not raw is Dictionary:return false
	var specs:Array=_specs(id)
	if raw.size()>specs.size():return false
	for key in raw:
		if not key is String or not _valid_rgb(raw[key]):return false
		var known:=false
		for spec in specs:
			if key==spec[0]:
				known=true
				break
		if not known:return false
	return true

static func validate_part_colors(id:String,raw:Variant)->Dictionary:
	if not is_valid_part_colors(id,raw):return {}
	var clean:Dictionary={}
	for spec in _specs(id):
		if raw.has(spec[0]):
			clean[spec[0]]=str(raw[spec[0]]).to_upper()
	return clean

static func _colored_mesh(mesh:ArrayMesh,regions:PackedByteArray,specs:Array,variant:int,part_colors:Dictionary)->ArrayMesh:
	# Defaults remain exact shared meshes. Nonempty overrides allocate a
	# private ArrayMesh for affected draw sections, never enter the cache.
	if mesh==null or part_colors.is_empty():return mesh
	if mesh.get_surface_count()!=1:return null
	var count:=mesh.surface_get_array_len(0)
	if count!=regions.size():return null
	var delta:Dictionary={}
	for i in specs.size():
		var spec:Array=specs[i]
		if part_colors.has(spec[0]):
			var target:=Color(part_colors[spec[0]])
			var anchor:=_part_anchor(spec,variant)
			# Change only encoded colour bytes, retaining authored highlight
			# and shade offsets relative to the selected base RGB.
			delta[i]=Vector3i(roundi((target.r-anchor.r)*255),roundi((target.g-anchor.g)*255),roundi((target.b-anchor.b)*255))
	# Godot 4.8 serializes ArrayMesh surfaces as raw vertex, attribute and
	# index buffers. Copy the stored surface and change ONLY the RGBA byte
	# attribute, not decoded normals: rebuilding decoded normals would
	# cause a second octahedral encoding quantization. Check the exact
	# format/stride before touching bytes; fail closed if engine format changes.
	var surfaces:Variant=mesh.get("_surfaces")
	if not surfaces is Array or surfaces.size()!=1 or not surfaces[0] is Dictionary:return null
	var surface:Dictionary=surfaces[0]
	var raw:Variant=surface.get("attribute_data")
	if not raw is PackedByteArray:return null
	var format:=mesh.surface_get_format(0)
	if (format & Mesh.ARRAY_FORMAT_COLOR)==0:return null
	var stride:=RenderingServer.mesh_surface_get_format_attribute_stride(format,count)
	var offset:=RenderingServer.mesh_surface_get_format_offset(format,count,Mesh.ARRAY_COLOR)
	if stride!=4 or offset!=0 or raw.size()!=count*stride:return null
	var bytes:PackedByteArray=raw.duplicate()
	var affected:=false
	for i in regions.size():
		var region:int=regions[i]
		if not delta.has(region):continue
		var shift:Vector3i=delta[region]
		if shift==Vector3i.ZERO:continue
		var at:=i*stride+offset
		for channel in range(3):
			var value:=clampi(int(bytes[at+channel])+shift[channel],0,255)
			if value!=bytes[at+channel]:
				bytes[at+channel]=value
				affected=true
	if not affected:return mesh
	surface=surface.duplicate()
	surface["attribute_data"]=bytes
	var result:=ArrayMesh.new()
	result.set("_surfaces",[surface])
	if result.get_surface_count()!=1 or result.surface_get_format(0)!=format:return null
	return result

static func _mesh_set(id:String,variant:int,style:String,part_colors:Dictionary,original:=false)->Dictionary:
	var template:=_template(id,variant,style,original)
	if template.is_empty() or template.body==null:return {}
	var specs:Array=_specs(id)
	var result:=template.duplicate()
	for section in ["body","drawer","bulb"]:
		if template[section]!=null:
			var mesh:=_colored_mesh(template[section],template[section+"_regions"],specs,variant,part_colors)
			if mesh==null:return {}
			result[section]=mesh
	return result

static func _material(style:String,glow:=false)->StandardMaterial3D:
	var key:="%s/%s"%[style,glow]
	if _materials.has(key):return _materials[key]
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	match style:
		"plush":
			mat.roughness=.94
			mat.metallic_specular=.18
		"clay":
			mat.roughness=.67
			mat.metallic_specular=.36
		"anime":
			mat.roughness=.92
			mat.diffuse_mode=BaseMaterial3D.DIFFUSE_TOON
			mat.specular_mode=BaseMaterial3D.SPECULAR_DISABLED
			mat.metallic_specular=0.0
		"toy":
			mat.roughness=.34
			mat.metallic_specular=.51
			mat.clearcoat_enabled=true
			mat.clearcoat=.20
			mat.clearcoat_roughness=.38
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

static func create(id:String,variant:int=0,style:String="plush",state:bool=false,part_colors:Dictionary={},patterns:Dictionary={},original:=false)->Node3D:
	var def:=get_def(id)
	if def.is_empty() or variant<0 or variant>=PALETTES.size() or not style in STYLES or not is_valid_part_colors(id,part_colors):
		return null
	if not patterns.is_empty() and not FabricPatterns.is_valid(id,patterns):return null
	var clean:=validate_part_colors(id,part_colors)
	var template:=_mesh_set(id,variant,style,clean,original)
	if template.is_empty() or template.body==null:return null
	var root:=Node3D.new()
	root.name=id
	if original:root.set_meta("original_mesh",true)
	root.set_meta("catalog_id",id)
	root.set_meta("variant",variant)
	root.set_meta("style",style)
	root.set_meta("state",false)
	root.set_meta("part_colors",clean)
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
	if not patterns.is_empty() and not apply_patterns(root,id,patterns):
		root.free()
		return null
	root.set_meta("patterns",root.get_meta("patterns",{}))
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
	elif def.interactive in ["window","fold","curtain","blind"]:
		var moving:=node.get_node_or_null("Drawer") as Node3D
		if not moving:return false
		moving.transform=Transform3D.IDENTITY
		if state:
			match def.interactive:
				"window":moving.position.x=def.size.x*.45
				"curtain":
					moving.scale.x=.2
					moving.position.x=-def.size.x*.39
				"blind":
					moving.scale.y=.16
					moving.position.y=def.height*.74
				"fold":
					var pivot=Vector3(0,def.height*.67,def.size.y*.005)
					moving.rotation.x=PI*.5
					moving.position=pivot-moving.basis*pivot
	elif def.interactive=="lamp":
		var bulb:=node.get_node_or_null("Bulb") as MeshInstance3D
		var light:=node.get_node_or_null("LampLight") as OmniLight3D
		if bulb==null or light==null:return false
		var style:String=node.get_meta("style","plush")
		var overrides:Dictionary=node.get_meta("part_colors",{})
		var chosen:String=overrides.get("bulb","")
		var material:=_material(style,state)
		# Custom bulb emission is per instance (not a shared/cache mutation).
		if state and not chosen.is_empty():
			material=material.duplicate() as StandardMaterial3D
			material.emission=Color(chosen)
		bulb.material_override=material
		light.light_color=Color(chosen) if not chosen.is_empty() else Color("#FFE9B7")
		light.visible=state
	elif state:
		return false
	node.set_meta("state",state)
	return true

static func _apply_appearance(node:Node3D,id:String,variant:int,style:String,part_colors:Dictionary)->bool:
	if not is_instance_valid(node) or node.get_meta("catalog_id","")!=id or variant<0 or variant>=PALETTES.size() or not style in STYLES or not is_valid_part_colors(id,part_colors):return false
	var clean:=validate_part_colors(id,part_colors)
	var template:=_mesh_set(id,variant,style,clean,node.get_meta("original_mesh",false))
	if template.is_empty():return false
	var parts:Dictionary={}
	for label in ["Body","Drawer","Bulb"]:
		var part:=node.get_node_or_null(label) as MeshInstance3D
		var mesh:Variant=template[label.to_lower()]
		if (part==null)!=(mesh==null):return false
		if part!=null:parts[label]=part
	if template.bulb!=null and not (node.get_node_or_null("LampLight") is OmniLight3D):return false
	# Build/validate first, then publish as one operation; transforms/state intact.
	for label in parts:
		var part:MeshInstance3D=parts[label]
		part.mesh=template[label.to_lower()]
		part.material_override=_material(style)
	node.set_meta("variant",variant)
	node.set_meta("style",style)
	node.set_meta("part_colors",clean)
	var ink:Dictionary=node.get_meta("patterns",{})
	if not ink.is_empty() and not apply_patterns(node,id,ink):return false
	return apply_state(node,id,node.get_meta("state",false))

static func apply_part_colors(node:Node3D,id:String,colors:Dictionary)->bool:
	if not is_instance_valid(node):return false
	return _apply_appearance(node,id,int(node.get_meta("variant",0)),str(node.get_meta("style","plush")),colors)

static func apply_variant(node:Node3D,id:String,variant:int,style:String)->bool:
	if not is_instance_valid(node):return false
	return _apply_appearance(node,id,variant,style,node.get_meta("part_colors",{}))

## One extra draw per actually printed mesh section, regardless of how many
## regions are painted. Entirely instance-owned; all default meshes are shared.
static func apply_patterns(node:Node3D,id:String,patterns:Dictionary)->bool:
	if not is_instance_valid(node) or node.get_meta("catalog_id","")!=id:return false
	if not FabricPatterns.is_valid(id,patterns):return false
	var designs:=FabricPatterns.canonical(id,patterns)
	var variant:int=node.get_meta("variant",0)
	var style:String=node.get_meta("style","plush")
	var t:=_template(id,variant,style,node.get_meta("original_mesh",false))
	if t.is_empty():return false
	var atlas:ImageTexture
	var repeats:=Vector4.ONE
	if not designs.is_empty():
		atlas=ImageTexture.create_from_image(FabricPatterns.ink_atlas(designs))
		var slot:=0
		for key in designs:
			repeats[slot]=float(designs[key]["repeat"])
			slot+=1
	var specs:Array=_specs(id)
	var base:=_material(style)
	var pending:Dictionary={}
	for section in ["body","drawer"]:
		var part:=node.get_node_or_null(str(section).capitalize()) as MeshInstance3D
		if (part==null)!=(t[section]==null):return false
		if part==null:continue
		if part.mesh==null:return false
		var tags:PackedByteArray=t[section+"_regions"]
		if tags.size()!=part.mesh.surface_get_array_len(0):return false
		pending[part]=null
		if designs.is_empty():continue
		var slots:=FabricPatterns.slot_image(tags,specs,designs)
		if slots==null:continue
		var mat:=ShaderMaterial.new()
		mat.shader=INK_TOON if style=="anime" else INK
		mat.render_priority=1
		mat.set_shader_parameter("vertex_slots",ImageTexture.create_from_image(slots))
		mat.set_shader_parameter("slot_width",slots.get_width())
		mat.set_shader_parameter("tile_atlas",atlas)
		mat.set_shader_parameter("tile_repeats",repeats)
		# Projection domains are geometry-only and bounded to the current section
		# of this instance. Editing freehand cells never increases template caches.
		var source:ArrayMesh=t[section]
		var bounds:Array=part.get_meta("ink_part_bounds",[])
		if bounds.is_empty() or part.get_meta("ink_bounds_source",0)!=source.get_instance_id():
			bounds=FabricPatterns.region_bounds(tags,source.surface_get_arrays(0)[Mesh.ARRAY_VERTEX],specs.size())
			if bounds.size()!=specs.size():return false
			part.set_meta("ink_part_bounds",bounds)
			part.set_meta("ink_bounds_source",source.get_instance_id())
		var origins:=PackedVector3Array()
		var sizes:=PackedVector3Array()
		origins.resize(FabricPatterns.MAX_REGIONS);sizes.resize(FabricPatterns.MAX_REGIONS)
		var design_keys:=designs.keys()
		for region in specs.size():
			var index:=design_keys.find(specs[region][0])
			if index>=0:
				var box:AABB=bounds[region]
				origins[index]=box.position
				sizes[index]=box.size
		mat.set_shader_parameter("region_origins",origins)
		mat.set_shader_parameter("region_sizes",sizes)
		mat.set_shader_parameter("fabric_roughness",base.roughness)
		mat.set_shader_parameter("fabric_specular",base.metallic_specular)
		mat.set_shader_parameter("fabric_clearcoat",base.clearcoat if base.clearcoat_enabled else 0.0)
		pending[part]=mat
	# Commit only after validating every actual mesh section.
	for part in pending:
		part.material_overlay=pending[part]
	node.set_meta("patterns",designs)
	return true
