extends RefCounted
## Ten original private-figure design profiles. Every design retains the same
## single live actor, 119 original mesh nodes and all 142,214 triangles. Only
## the active ear's mesh and seam may need two private derived mesh resources.
const DEFAULT_MODEL:="original"
const Atelier=preload("res://scene/atelier_actor.gd")
const PRESETS := [
	["original","Original plush","The original hand-sewn strawberry plush.","#E98DAC",[1.00,0.0,0.0,1.00,1.00,1.00,0.00]],
	["pocket_petals","Pocket petals","Short petal ear, button eyes and a snug little bow.","#DEABC0",[.68,-12.0,-22.0,.99,.78,1.15,.13]],
	["sugar_cloud","Sugar cloud","Round cloud cheek silhouette and a soft outward curl.","#D5C0E0",[.78,12.0,-20.0,1.04,.94,1.17,-.19]],
	["garden_ribbon","Garden ribbon","Tall, outward-sweeping ear and a lifted picnic ribbon.","#9FBAA1",[1.11,13.0,18.0,.94,1.08,.96,-.23]],
	["sleepy_sugar","Sleepy sugar","Short curled ear and low floppy ear with sleepy buttons.","#C4ADD9",[.81,3.0,-28.0,1.01,.81,.86,.29]],
	["bluebell_drop","Bluebell drop","Slim bluebell-like sweep and an open hanging ear.","#A7C8D5",[.95,-15.0,-13.0,.92,.96,.97,-.25]],
	["teacup_bunny","Teacup bunny","Petite upright shape with a lifted right ear.","#EDBC8A",[.73,-7.0,34.0,.95,1.00,1.10,.23]],
	["strawberry_kiss","Strawberry kiss","A bouncy curl, wide generous ribbon and bright eye shape.","#E88C96",[.94,7.0,8.0,1.03,1.14,1.15,.30]],
	["moonbeam","Moonbeam","Elongated, inward-swept upper ear and a tiny tied ribbon.","#C4C0DF",[1.14,-18.0,22.0,.96,.75,.90,.18]],
	["blossom_bow","Blossom bow","Splayed tall petal and rounded face framed by a big bow.","#E5BAAF",[1.03,14.0,30.0,1.04,1.12,1.05,-.28]]
]
# Optional suggested dyes belong to an explicit model selection in Main.
# Shape edits and profile validation never write Wardrobe colors.
const PALETTE_ROLES := ["hood","bow","blush","embroidery","ear_pin","patches"]
const PALETTES := {
	"pocket_petals":["#E6A3BD","#F6D9A3","#F0B1BF","#B9728B","#D197BC","#F1CBD4"],
	"sugar_cloud":["#C8AFD9","#FFF1CF","#E7ADBD","#9E80B5","#ECC4F1","#D6BDDF"],
	"garden_ribbon":["#B6CDA7","#F3C78E","#E7ACBC","#829C75","#E8B2AA","#D4E3C0"],
	"sleepy_sugar":["#AFA8D3","#F8DCA4","#D9ADBE","#887EAF","#C8B7E4","#DED0EB"],
	"bluebell_drop":["#ABD1DC","#F6D8C1","#F1B3BF","#6B9DAE","#BDA9DA","#C9E0E8"],
	"teacup_bunny":["#F0BAA9","#F5E1A0","#F3B5B1","#C48C80","#F0AFC2","#F6D2BE"],
	"strawberry_kiss":["#E889A5","#FFF1D4","#F2A4B8","#BC5D7D","#D96C88","#F7BBC5"],
	"moonbeam":["#CED0E9","#FCE8AE","#E8B3C9","#9095BD","#DDD1EF","#E4E8F5"],
	"blossom_bow":["#E9B5C7","#B7D4C3","#F1ACBC","#BE839F","#EFC58F","#D7E5C8"]
}
# Complete selectable looks. Individual pieces are independently editable
# in Wardrobe; this data is only consumed by an explicit model choice.
const OUTFITS := {
	"pocket_petals":{"dress":"tulip_tea_frock","bag":"heart_pouch","wrist_left":"candy_daisy_cuff"},
	"sugar_cloud":{"dress":"ribbon_ballet_tutu","bow":"butterfly_ribbon","wrist_right":"pearl_bracelet"},
	"garden_ribbon":{"dress":"rain_garden_coat","hat":"flower_crown","bag":"blossom_satchel"},
	"sleepy_sugar":{"dress":"cloud_sleep_set","hat":"cloud_sleep_cap","sticker":"moonfelt_patch"},
	"bluebell_drop":{"dress":"sailor_day_dress","bag":"shell_macaron_purse","bow":"star_bow"},
	"teacup_bunny":{"dress":"almond_bakery_pinafore","bow":"almond_biscuit_brooch","wrist_right":"candy_daisy_cuff"},
	"strawberry_kiss":{"dress":"berry_market_apron","sticker":"berry_ribbon_patch","bag":"love_letter_pouch"},
	"moonbeam":{"dress":"moonbeam_bed_jacket","sticker":"moonfelt_patch","wrist_left":"pearl_bracelet"},
	"blossom_bow":{"dress":"picnic_check_dress","bow":"lace_bow","wrist_right":"flower_bracelet"}
}
# Ear bend uses native model-local lengths, not normalized world metres.
const SHAPES := [
	["ear_length","Ear length",.68,1.14,.01],
	["ear_spread","Ear tilt",-18.0,14.0,1.0],
	["ear_flop","Floppy ear",-28.0,34.0,1.0],
	["head_roundness","Face roundness",.92,1.04,.01],
	["bow_size","Ribbon size",.74,1.14,.01],
	["eye_size","Button eyes",.86,1.18,.01],
	["ear_curve","Ear curl",-.28,.30,.01]
]
const PIVOT_NAMES := ["Head","Ear_L","Ear_R","Eye_L","Eye_R","Buttercup_Bow"]
const BEND_MESHES := ["Tall_soft_plush_ear","Tall_soft_plush_ear_rear_seam"]
const PIN_NAME := "CH_Orchard_EarPin"

var last_error := ""
var _model:Node3D
var _original_root:Transform3D
var _nodes:Dictionary={}
var _baseline:Dictionary={}
var _parents:Dictionary={}
var _source_meshes:Dictionary={}
var _rest:Dictionary={}
var _morph:Dictionary={}
var _active_curve:=0.0
var _state:Dictionary={}

static func _profile(id:String)->Array:
	for p in PRESETS:
		if p[0]==id:return p
	return []

static func get_presets()->Array[Dictionary]:
	var out:Array[Dictionary]=[]
	for p in PRESETS:
		out.append({"id":p[0],"name":p[1],"description":p[2],"swatch":p[3],"shapes":_shape_map(p),"colors":get_palette(p[0]),"outfit":get_outfit(p[0])})
	return out

static func get_palette(id:String)->Dictionary:
	var out:Dictionary={}
	if not PALETTES.has(id):return out
	for i in PALETTE_ROLES.size():out[PALETTE_ROLES[i]]=PALETTES[id][i]
	return out

static func get_outfit(id:String)->Dictionary:
	return OUTFITS.get(id,{}).duplicate(true)

static func _shape_map(p:Array)->Dictionary:
	var out:Dictionary={}
	for i in SHAPES.size():out[SHAPES[i][0]]=p[4][i]
	return out

static func get_shape_controls(model:String=DEFAULT_MODEL)->Array[Dictionary]:
	var p:=_profile(model)
	var out:Array[Dictionary]=[]
	if p.is_empty():return out
	for i in SHAPES.size():
		var control:Array=SHAPES[i]
		out.append({"id":control[0],"name":control[1],"min":control[2],"max":control[3],"step":control[4],"default":p[4][i]})
	return out

static func default_state()->Dictionary:return {}

static func is_valid_state(raw:Variant)->bool:
	if Atelier.owns(raw):return Atelier.is_valid_state(raw)
	if not raw is Dictionary or raw.size()>2:return false
	for key in raw:
		if key not in ["model","shapes"]:return false
	var id:Variant=raw.get("model",DEFAULT_MODEL)
	if not id is String or _profile(id).is_empty():return false
	var shape:Variant=raw.get("shapes",{})
	if not shape is Dictionary or shape.size()>SHAPES.size():return false
	var controls:Dictionary={}
	for s in SHAPES:controls[s[0]]=s
	for key in shape:
		if not key is String or not controls.has(key):return false
		var v:Variant=shape[key]
		if not v is float and not v is int:return false
		var limits:Array=controls[key]
		if not is_finite(float(v)) or float(v)<limits[2] or float(v)>limits[3]:return false
		# Snap only after bounds/type checks; a crafted almost-integral number
		# cannot introduce an unbounded/off-slider value to durable state.
	return true

static func canonical_state(raw:Variant)->Dictionary:
	if not is_valid_state(raw):return {}
	if Atelier.owns(raw):return Atelier.canonical_state(raw)
	var id:String=raw.get("model",DEFAULT_MODEL)
	var p:=_profile(id)
	var clean:Dictionary={}
	for i in SHAPES.size():
		var key:String=SHAPES[i][0]
		if not raw.get("shapes",{}).has(key):continue
		var value:=float(raw.shapes[key])
		var step_size:float=SHAPES[i][4]
		value=clampf(snappedf(value,step_size),float(SHAPES[i][2]),float(SHAPES[i][3]))
		if not is_equal_approx(value,float(p[4][i])):clean[key]=value
	var out:Dictionary={}
	if id!=DEFAULT_MODEL:out["model"]=id
	if not clean.is_empty():out["shapes"]=clean
	return out

static func resolved_shapes(raw:Dictionary)->Dictionary:
	var clean:=canonical_state(raw)
	var p:=_profile(clean.get("model",DEFAULT_MODEL))
	var out:=_shape_map(p)
	for key in clean.get("shapes",{}):out[key]=clean.shapes[key]
	return out

func _fail(message:String)->bool:
	last_error=message
	return false

func setup(model:Node3D)->bool:
	if is_instance_valid(_model) or not is_instance_valid(model):return _fail("A live original figure is required")
	var needed:Array[String]=[]
	needed.assign(PIVOT_NAMES);needed.append_array(BEND_MESHES);needed.append(PIN_NAME)
	var found:Dictionary={}
	for label in needed:
		var n:=model.find_child(label,true,false) as Node3D
		if n==null:return _fail("Original figure pivot missing: "+label)
		found[label]=n
	for label in BEND_MESHES:
		var mesh_node:=found[label] as MeshInstance3D
		if mesh_node==null or not mesh_node.mesh is ArrayMesh or mesh_node.get_parent()!=found["Ear_L"] or not mesh_node.transform.is_equal_approx(Transform3D.IDENTITY):
			return _fail("Original stitched ear geometry does not match the expected local frame")
	_model=model
	_original_root=model.transform
	_nodes=found
	_capture(model)
	for label in PIVOT_NAMES:_rest[found[label]]=_baseline[found[label]]
	last_error=""
	return true

func _capture(parent:Node3D)->void:
	for child in parent.get_children():
		if not child is Node3D:continue
		_baseline[child]=child.transform
		_parents[child]=parent
		if child is MeshInstance3D and child.mesh!=null:_source_meshes[child]=child.mesh
		_capture(child)

func get_state()->Dictionary:return _state.duplicate(true)

func get_rest(pivot:Node3D)->Transform3D:
	return _rest.get(pivot,_baseline.get(pivot,pivot.transform))

func controls_pivot(pivot:Node3D)->bool:return _rest.has(pivot)

# One smoothly curved surface deformation in shared ear-local coordinates.
# The authored seam uses the EXACT same field; no new triangle, index, UV or
# texture is substituted. A finite derivative transports normals analytically.
static func _curve_weight(y:float)->float:
	var t:=clampf((y-.08)/1.28,0.0,1.0)
	return t*t*(3.0-2.0*t)

static func _curve_derivative(y:float)->float:
	var t:=clampf((y-.08)/1.28,0.0,1.0)
	return 6.0*t*(1.0-t)/1.28

static func _bend_point(p:Vector3,curve:float)->Vector3:
	return p+Vector3(curve*_curve_weight(p.y),0,0)

static func _bend_mesh(base:ArrayMesh,curve:float)->ArrayMesh:
	if is_zero_approx(curve):return base
	var mesh:=ArrayMesh.new()
	for si in base.get_surface_count():
		if base.surface_get_primitive_type(si)!=Mesh.PRIMITIVE_TRIANGLES:return null
		var arrays:=base.surface_get_arrays(si)
		var points:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
		var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
		var tangents:PackedFloat32Array=arrays[Mesh.ARRAY_TANGENT] if arrays[Mesh.ARRAY_TANGENT]!=null else PackedFloat32Array()
		if points.size()!=normals.size() or not tangents.is_empty() and tangents.size()!=points.size()*4:return null
		for i in points.size():
			var p:=points[i]
			var slope:=curve*_curve_derivative(p.y)
			points[i]=_bend_point(p,curve)
			var n:=normals[i]
			normals[i]=Vector3(n.x,n.y-slope*n.x,n.z).normalized()
			if not tangents.is_empty():
				var at:=i*4
				var t:=Vector3(tangents[at]+slope*tangents[at+1],tangents[at+1],tangents[at+2])
				t=(t-normals[i]*t.dot(normals[i])).normalized()
				tangents[at]=t.x;tangents[at+1]=t.y;tangents[at+2]=t.z
		arrays[Mesh.ARRAY_VERTEX]=points
		arrays[Mesh.ARRAY_NORMAL]=normals
		if not tangents.is_empty():arrays[Mesh.ARRAY_TANGENT]=tangents
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		mesh.surface_set_material(si,base.surface_get_material(si))
	return mesh

func _shaped_basis(label:String,scale:Vector3,angle_degrees:float=0.0)->Transform3D:
	var t:Transform3D=_baseline[_nodes[label]]
	t.basis=t.basis*Basis.from_scale(scale)
	if not is_zero_approx(angle_degrees):
		t.basis=Basis(Vector3.BACK,deg_to_rad(angle_degrees))*t.basis
	return t

func _local_transform(node:Node3D,overrides:Dictionary,memo:Dictionary)->Transform3D:
	if node==_model:return Transform3D.IDENTITY
	if memo.has(node):return memo[node]
	var t:Transform3D=overrides.get(node,_baseline[node])
	t=_local_transform(_parents[node],overrides,memo)*t
	memo[node]=t
	return t

func _fit_frame(rest:Dictionary,meshes:Dictionary)->Transform3D:
	# Static authored pose only. Do not measure moving limbs or dynamic
	# wardrobe props while the player changes their design during a wave.
	var first:=true
	var bounds:=AABB()
	var memo:Dictionary={}
	for node in _source_meshes:
		var mesh:Mesh=meshes.get(node,_source_meshes[node])
		var box:=_local_transform(node,rest,memo)*mesh.get_aabb()
		bounds=box if first else bounds.merge(box)
		first=false
	var t:=_original_root
	if first or bounds.size.y<.001:return t
	var factor:=minf(_original_root.basis.get_scale().abs().x,minf(1.27/bounds.size.y,1.10/maxf(bounds.size.x,bounds.size.z)))
	t.basis=_original_root.basis.orthonormalized().scaled_local(Vector3.ONE*factor)
	var p:=Vector3(bounds.get_center().x,bounds.position.y,bounds.get_center().z)
	t.origin=-(t.basis*p)
	return t

func _replace_mesh(node:MeshInstance3D,mesh:Mesh)->void:
	if node.mesh==mesh:return
	# Replacing a mesh must not discard an independently dyed Wardrobe role.
	var materials:Array[Material]=[]
	for i in node.mesh.get_surface_count():materials.append(node.get_surface_override_material(i))
	var whole:=node.material_override
	node.mesh=mesh
	node.material_override=whole
	for i in mini(materials.size(),mesh.get_surface_count()):
		node.set_surface_override_material(i,materials[i])

func apply(raw:Variant)->bool:
	if not is_instance_valid(_model):return _fail("Character collection not ready")
	if Atelier.owns(raw) or not is_valid_state(raw):return _fail("Invalid character model or shape slider")
	var clean:=canonical_state(raw)
	if clean==_state:last_error="";return true
	var shape:=resolved_shapes(clean)
	var rest:Dictionary={}
	var head:float=shape.head_roundness
	var length:float=shape.ear_length
	rest[_nodes.Head]=_shaped_basis("Head",Vector3(head,1.0-.82*(head-1.0),1.0))
	rest[_nodes.Ear_L]=_shaped_basis("Ear_L",Vector3(1.0,length,1.0),shape.ear_spread)
	rest[_nodes.Ear_R]=_shaped_basis("Ear_R",Vector3(1.0+(length-1.0)*.66,1.0+(length-1.0)*.40,1.0),shape.ear_flop-shape.ear_spread*.28)
	rest[_nodes.Eye_L]=_shaped_basis("Eye_L",Vector3.ONE*shape.eye_size)
	rest[_nodes.Eye_R]=_shaped_basis("Eye_R",Vector3.ONE*shape.eye_size)
	rest[_nodes.Buttercup_Bow]=_shaped_basis("Buttercup_Bow",Vector3.ONE*shape.bow_size)
	var curve:float=shape.ear_curve
	var pin:Node3D=_nodes[PIN_NAME]
	var pin_t:Transform3D=_baseline[pin]
	if not is_zero_approx(curve):
		var slope:=curve*_curve_derivative(pin_t.origin.y)
		pin_t.origin=_bend_point(pin_t.origin,curve)
		# The original pin backing is embedded in the plush by ~0.026 model
		# units. The stiff embroidered ornament follows the bend without its
		# rigid edge sinking into deformed fabric; preserve a fitted backing.
		# 0.032 maximum leaves its rear thickness embedded (never a floating pin).
		pin_t.origin.z+=.020+.012*absf(curve)/.30
		pin_t.basis=Basis(Vector3.BACK,-atan(slope))*pin_t.basis
	rest[pin]=pin_t
	var staged:Dictionary={}
	for label in BEND_MESHES:
		var n:MeshInstance3D=_nodes[label]
		var base:ArrayMesh=_source_meshes[n]
		var bent:ArrayMesh
		if is_zero_approx(curve):bent=base
		elif is_equal_approx(curve,_active_curve) and _morph.has(n):bent=_morph[n]
		else:bent=_bend_mesh(base,curve)
		if bent==null:return _fail("Could not shape original ear geometry")
		staged[n]=bent
	# A model identity may differ even with every slider matching the classic
	# figure. Exact original geometry/root are restored whenever the resolved
	# shape is classic, independent of the selected catalogue label.
	var root_transform:=_original_root
	if shape!=_shape_map(PRESETS[0]):root_transform=_fit_frame(rest,staged)
	else:
		for n in rest:rest[n]=_baseline[n]
	for pivot in rest:pivot.transform=rest[pivot]
	_model.transform=root_transform
	for n in staged:_replace_mesh(n,staged[n])
	_rest=rest
	_active_curve=curve
	_morph=staged if not is_zero_approx(curve) else {}
	_state=clean
	last_error=""
	return true
