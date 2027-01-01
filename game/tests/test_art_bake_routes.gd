extends SceneTree
## Host-side authoring regression; run against source before export. The packaging
## preset deliberately excludes the authoring scripts from the shipped game.
const Final := preload("res://scripts/brew_tailor.gd")
const Floors := preload("res://scripts/magic_tailor.gd")
const Finds := preload("res://scripts/find_tailor.gd")
const Frames := preload("res://scripts/frame_tailor.gd")
const Town := preload("res://play/town_data.gd")
const Food := preload("res://scripts/play_tailor.gd")
const Drinks := preload("res://play/brew_data.gd")
var checks := 0
var failures := 0

func _initialize()->void:
	prove.call_deferred()

func require(ok:bool, what:String)->void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",what)

# Compare triangle counts, material names and actual vertex buffers after routing
# through the final subclass. Names, AABBs and successful serialization alone
# would not catch pocket-size cookie finds being replaced by a frame's design.
func geometry(model:Node3D)->PackedStringArray:
	if model==null:return []
	var rows:=PackedStringArray()
	for mi:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		for surf in mi.mesh.get_surface_count():
			var arr:=mi.mesh.surface_get_arrays(surf)
			var verts:PackedVector3Array=arr[Mesh.ARRAY_VERTEX]
			var idx:PackedInt32Array=arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX]!=null else PackedInt32Array()
			var mat:=mi.mesh.surface_get_material(surf)
			rows.append(str(mat.resource_name if mat!=null else "",":",verts.size(),":",verts.to_byte_array().hex_encode().sha256_text(),":",idx.to_byte_array().hex_encode().sha256_text()))
	rows.sort()
	model.free()
	return rows

func same_route(kind:String,id:String,owner)->void:
	var correct:=geometry(owner.new().make(kind,id))
	require(not correct.is_empty(),"authored geometry exists: %s/%s"%[kind,id])
	require(correct==geometry(Final.new().make(kind,id)),"final tailor preserves %s/%s"%[kind,id])

func prove()->void:
	var needed:=["comb","shell","star","crown","ribbon"]
	for place in Town.PLACES:
		for id in Town.finds(place):
			var style:String=Town.find(id)[2].get_slice(" ",0)
			if style not in needed:continue
			same_route("find",id,Finds)
			needed.erase(style)
	require(needed.is_empty(),"all at-risk collectible families have representative items")
	for id in ["gingerhearth","cloudcastle","honeyhall"]:same_route("secret",id,Floors)
	for style in ["biscuit","cloud","ribbon","shell","star","crown"]:same_route("frame",style+"_wide",Frames)
	# A real kitchen bowl must dispatch the original tool, not a later
	# two-argument drink-glass constructor selected by has_method().
	same_route("tool","bowl",Food)
	var moon:=geometry(Final.new().make("tool","charm_moon"))
	var crescent:=geometry(Final.new().make("tool","charm_crescent"))
	require(not moon.is_empty(),"Craft moon has real sewn geometry")
	require(moon==crescent,"Craft moon resolves the authored crescent motif")
	var shapes:={}
	for id in Drinks.LIST:
		var glass:String=Drinks.look(id)[0]
		if shapes.has(glass):continue
		shapes[glass]=true
		require(not geometry(Final.new().make("dish",id)).is_empty(),"real drink geometry: "+glass)
	require(shapes.size()==21,"all 21 actual drink glass families still dispatch")
	print("ART_ROUTE checks=%d failed=%d"%[checks,failures])
	quit(1 if failures else 0)
