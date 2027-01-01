extends SceneTree
const Catalog := preload("res://scene/catalog.gd")
const Fabric := preload("res://core/fabric_patterns.gd")
var checks := 0
var failed := 0

func ck(ok:bool, label:String)->void:
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL fabric: ", label)

func tile(index:int=0,reps:int=2)->Dictionary:
	var d:=Fabric.default_design()
	d.cells=".".repeat(17)+str(index)+".".repeat(237)+"7"
	d["repeat"]=reps
	return d

func _initialize()->void:
	call_deferred("run")

func schema()->void:
	var a:=tile()
	ck(a.cells.length()==256 and a.colors.size()==8,"fixed grid/palette")
	var raw:={"seat":a}
	ck(Fabric.is_valid("ribbon_stool",raw),"valid custom map")
	for bad in [null,[],false,{"no_such_part":a},{"seat":null},{"seat":{}},{"seat":{"cells":a.cells,"colors":a.colors,"repeat":2,"extra":4}}]:
		ck(not Fabric.is_valid("ribbon_stool",bad),"malformed shape rejected")
	ck(not Fabric.is_valid("missing",{}),"unknown sku even empty")
	ck(not Fabric.is_valid("buttercup_lamp",{"bulb":a}),"emissive glass not printable")
	for bad_cells in ["", ".".repeat(255), ".".repeat(257), "8"+".".repeat(255), "１"+".".repeat(255), "-"+".".repeat(255), 12]:
		var d:=a.duplicate(true); d.cells=bad_cells
		ck(not Fabric.is_valid("ribbon_stool",{"seat":d}),"invalid cell stream")
	for bad_colors in [null,[],["#000000"],PackedStringArray(a.colors),"x".repeat(8)]:
		var d:=a.duplicate(true);d.colors=bad_colors
		ck(not Fabric.is_valid("ribbon_stool",{"seat":d}),"invalid palette container/count")
	for bad_color in ["#12345678","#12345G","abcdef","#FFF",12,false]:
		var d:=a.duplicate(true);d.colors[0]=bad_color
		ck(not Fabric.is_valid("ribbon_stool",{"seat":d}),"bad opaque hex")
	for bad_repeat in [0,-1,3,16,2.2,"4",null,true]:
		var d:=a.duplicate(true);d["repeat"]=bad_repeat
		ck(not Fabric.is_valid("ribbon_stool",{"seat":d}),"repeat must be an enumerated number")
	for r in [1,2,4,8]:
		var d:=a.duplicate(true);d["repeat"]=float(r)
		ck(Fabric.is_valid("ribbon_stool",{"seat":d}),"integer-valued JSON repeat")
	var full:={"seat":a,"frame":a,"piping":a,"valance":a}
	ck(Fabric.is_valid("ribbon_stool",full),"four independent regions")
	full["ribbon"]=a
	ck(not Fabric.is_valid("ribbon_stool",full),"fifth region rejected")
	var flexible:=a.duplicate(true);flexible.colors[0]="#afcd21";flexible["repeat"]=4.0
	var canonical:=Fabric.canonical("ribbon_stool",{"seat":flexible,"frame":tile(2),"ribbon":Fabric.default_design()})
	ck(canonical.keys()==["frame","seat"] and canonical.seat.colors[0]=="#AFCD21" and canonical.seat["repeat"] is int,"canonical order/case/blank omission")
	flexible.colors[0]="#000000"
	ck(canonical.seat.colors[0]=="#AFCD21","canonical palette detached")
	var atlas:=Fabric.ink_atlas(canonical)
	ck(atlas.get_size()==Vector2i(64,16) and atlas.get_format()==Image.FORMAT_RGBA8,"packed tile atlas format")
	ck(atlas.get_pixel(1,1)==Color(canonical.frame.colors[2]),"left tile palette index")
	ck(atlas.get_pixel(17,1)==Color("#AFCD21"),"independent right tile palette")
	ck(atlas.get_pixel(15,15)==Color(canonical.frame.colors[7]),"last cell at exact lower right")
	ck(atlas.get_pixel(0,0).a==0.0 and atlas.get_pixel(63,15).a==0.0,"blank cells expose material; unused slots clear")
	ck(Catalog.create("ribbon_stool",0,"plush",false,{},{"no":a})==null,"invalid create rejected")
	var fresh:=Fabric.default_design();fresh.colors[0]="#000001"
	ck(Fabric.default_design().colors[0]!="#000001","fresh default does not share arrays")

func regions()->void:
	var eligible:=0
	var section_count:=0
	for def in Catalog.get_defs().filter(func(d):return not d.id.begins_with("home_")):
		var sku:String=def.id
		var parts:=Catalog.get_pattern_parts(sku)
		var specs:Array=Catalog.COLOR_PARTS[sku]
		var template:=Catalog._template(sku,0,"plush")
		eligible+=parts.size()
		for start in range(0,parts.size(),4):
			var d:Dictionary={}
			for j in range(start,mini(start+4,parts.size())):
				d[parts[j].id]=tile(j%8)
			d=Fabric.canonical(sku,d)
			var observed:={}
			for sec in ["body","drawer"]:
				var tags:PackedByteArray=template[sec+"_regions"]
				var expected:=PackedByteArray()
				expected.resize(tags.size())
				var expected_visible:=false
				for n in tags.size():
					var region:int=tags[n]
					var key:String=specs[region][0]
					var slot:int=d.keys().find(key)+1
					expected[n]=slot
					if slot>0:
						expected_visible=true
						observed[key]=true
				var encoded:=Fabric.slot_image(tags,specs,d)
				ck((encoded!=null)==expected_visible,sku+"/"+sec+" allocated only for painted mesh")
				if encoded!=null:
					section_count+=1
					ck(encoded.get_format()==Image.FORMAT_R8 and encoded.get_data().slice(0,tags.size())==expected,sku+"/"+sec+" every vertex maps to correct tile")
			ck(observed.size()==d.size(),sku+" every eligible part actually appears in body/drawer geometry")
	ck(eligible==260 and section_count>40,"260 real printable paint parts")
	print("QA21_FABRIC_COVERAGE eligible=",eligible," section masks=",section_count)

func integration()->void:
	var sku:="scallop_dresser"
	var base:=Catalog.create(sku)
	var ink:={"upper_drawer":tile(1,4),"top":tile(7,2)}
	var item:=Catalog.create(sku,0,"plush",true,{},ink)
	ck(item!=null and base!=null,"create live catalog nodes")
	if item==null or base==null:return
	for label in ["Body","Drawer"]:
		var plain:MeshInstance3D=base.get_node(label)
		var printed:MeshInstance3D=item.get_node(label)
		ck(plain.mesh==printed.mesh and plain.mesh.get("_surfaces")==printed.mesh.get("_surfaces"),label+" no vertex/normal/index/attribute changes")
		ck(plain.material_override==printed.material_override and plain.material_overlay==null,label+" authored surface untouched")
		ck(printed.material_overlay is ShaderMaterial,label+" actual ink pass on receiver only")
		var mat:=printed.material_overlay as ShaderMaterial
		var tex:Texture2D=mat.get_shader_parameter("tile_atlas")
		var slots:Texture2D=mat.get_shader_parameter("vertex_slots")
		var origins:PackedVector3Array=mat.get_shader_parameter("region_origins")
		var sizes:PackedVector3Array=mat.get_shader_parameter("region_sizes")
		var slot:=0 if label=="Body" else 1 # sorted: top, upper_drawer
		var region_box:=AABB(origins[slot],sizes[slot])
		var surface_box:AABB=plain.mesh.get_aabb()
		ck(region_box.has_surface() and region_box!=surface_box and surface_box.grow(0.001).encloses(region_box),label+" full square motif fitted to actual part bounds")
		ck(tex!=null and tex.get_size()==Vector2(64,16) and slots!=null and slots.get_height()>1,label+" GPU sampler resources")
	ck(item.get_node("Drawer").position.z>.1 and Catalog.apply_state(item,sku,false) and item.get_node("Drawer").position.z==0.0,"printed drawer still closes")
	ck(Catalog.apply_state(item,sku,true) and item.get_node("Drawer").position.z>.1,"printed drawer opens")
	var old_meta:Dictionary=item.get_meta("patterns").duplicate(true)
	var old_mat:Material=item.get_node("Drawer").material_overlay
	ck(not Catalog.apply_patterns(item,sku,{"not_a_region":tile()}) and item.get_node("Drawer").material_overlay==old_mat and item.get_meta("patterns")==old_meta,"invalid mutation is atomic")
	var base_mat:Material=base.get_node("Drawer").material_override
	ck(Catalog.apply_part_colors(item,sku,{"upper_drawer":"#82AC9D"}),"tint beneath ink")
	ck(item.get_node("Drawer").material_overlay!=null and item.get_meta("patterns")==old_meta and base.get_node("Drawer").material_override==base_mat,"ink retained and other instance untouched")
	for i in Catalog.STYLES.size():
		var style:String=Catalog.STYLES[i]
		ck(Catalog.apply_variant(item,sku,i,style),"select "+style)
		var printed:MeshInstance3D=item.get_node("Drawer")
		var mat:=printed.material_overlay as ShaderMaterial
		var material:=printed.material_override as StandardMaterial3D
		ck(mat.shader==(Catalog.INK_TOON if style=="anime" else Catalog.INK) and is_equal_approx(mat.get_shader_parameter("fabric_roughness"),material.roughness),style+" actual BRDF settings")
		ck(item.get_meta("patterns")==old_meta and item.get_meta("part_colors")=={"upper_drawer":"#82AC9D"} and item.get_node("Drawer").position.z>.1,style+" ink/color/moving drawer preserved")
	ck(Catalog.apply_patterns(item,sku,{"top":Fabric.default_design(),"upper_drawer":tile()}),"selectively erase body")
	ck(item.get_node("Body").material_overlay==null and item.get_node("Drawer").material_overlay!=null,"only active mesh section gets an overlay")
	ck(Catalog.apply_patterns(item,sku,{}),"reset all ink")
	ck(item.get_meta("patterns").is_empty() and item.get_node("Drawer").material_overlay==null and item.get_meta("part_colors").size()==1,"clearing ink does not clear tint")
	var lamp:=Catalog.create("buttercup_lamp",2,"toy",true,{"bulb":"#B2F2DC"},{"shade":tile()})
	ck(lamp!=null,"painted interactive lamp")
	if lamp!=null:
		ck(lamp.get_node("Body").material_overlay!=null and lamp.get_node("Bulb").material_overlay==null,"ink on shade; never on bulb")
		ck(lamp.get_node("LampLight").visible and lamp.get_node("LampLight").light_color==Color("#B2F2DC"),"custom light emission survives")
		ck(Catalog.apply_state(lamp,"buttercup_lamp",false) and not lamp.get_node("LampLight").visible,"lamp toggles normally")
		lamp.free()
	base.free();item.free()

func run()->void:
	schema();regions();integration()
	print("QA21_FABRIC_RESULT checks=%d failed=%d"%[checks,failed])
	quit(1 if failed else 0)
