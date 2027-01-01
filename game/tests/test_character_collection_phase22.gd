extends SceneTree
const Collection := preload("res://scene/character_collection.gd")
const Original := preload("res://assets/local/my_melody.glb")
const Wardrobe := preload("res://scene/wardrobe.gd")
var checks:=0
var failed:=0
func ck(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL collection: ",label)
func _initialize()->void:call_deferred("run")
func bounds(node:Node3D)->AABB:
	var box:=AABB()
	var first:=true
	for n in node.find_children("*","MeshInstance3D",true,false):
		var b:AABB=n.global_transform*n.mesh.get_aabb()
		box=b if first else box.merge(b)
		first=false
	return box

func model_counts(node:Node3D)->Vector2i:
	var count:=0;var triangles:=0
	for m in node.find_children("*","MeshInstance3D",true,false):
		count+=1
		for si in m.mesh.get_surface_count():
			var a:Array=m.mesh.surface_get_arrays(si)
			var ix:Variant=a[Mesh.ARRAY_INDEX]
			triangles+=int((a[Mesh.ARRAY_VERTEX].size() if ix==null or ix.is_empty() else ix.size())/3)
	return Vector2i(count,triangles)

func actors()->void:
	var m:=Original.instantiate() as Node3D
	root.add_child(m)
	var box:=bounds(m)
	var f:=minf(1.27/box.size.y,1.10/maxf(box.size.x,box.size.z))
	var center:=box.get_center()
	m.scale*=f;m.position-=Vector3(center.x,box.position.y,center.z)*f
	m.force_update_transform()
	var baseline_root:=m.transform
	var original_nodes:=m.find_children("*","MeshInstance3D",true,false)
	var baseline_meshes:Dictionary={}
	var baseline_transforms:Dictionary={}
	var signature:Dictionary={}
	for n in m.find_children("*","Node3D",true,false):
		baseline_transforms[n]=n.transform
	for n in original_nodes:baseline_meshes[n]=n.mesh
	var original_count:=model_counts(m)
	ck(original_count==Vector2i(119,142214),"all original meshes and triangles")
	var c:=Collection.new()
	ck(c.setup(m),"bind original actor")
	var ear:=m.find_child("Tall_soft_plush_ear",true,false) as MeshInstance3D
	var seam:=m.find_child("Tall_soft_plush_ear_rear_seam",true,false) as MeshInstance3D
	var pin:=m.find_child("CH_Orchard_EarPin",true,false) as Node3D
	var original_ear:Array=ear.mesh.surface_get_arrays(0)
	var original_seam:Array=seam.mesh.surface_get_arrays(0)
	var original_material:Material=ear.mesh.surface_get_material(0)
	var dye:=original_material.duplicate() as StandardMaterial3D
	dye.albedo_color=Color("#7FB8C6")
	ear.set_surface_override_material(0,dye)
	for p in Collection.get_presets():
		ck(c.apply({"model":p.id}),"apply actual design: "+p.id)
		var applied:Dictionary=c.get_state()
		ck(applied.get("model","original")==p.id,"selected design state")
		ck(Collection.resolved_shapes(applied)==p.shapes,"exact preset shape")
		ck(model_counts(m)==original_count,"full triangle topology "+p.id)
		ck(m.find_children("*","MeshInstance3D",true,false).size()==original_nodes.size(),"one live actor, exact mesh node count")
		var measured:=bounds(m)
		ck(measured.position.y>=-.0003 and measured.position.y<.0003 and measured.size.y<=1.2703 and measured.size.x<=1.1003 and measured.size.z<=1.1003,"Grounded original nav envelope: "+p.id)
		var ea:Array=ear.mesh.surface_get_arrays(0)
		var sa:Array=seam.mesh.surface_get_arrays(0)
		ck(ea[Mesh.ARRAY_INDEX]==original_ear[Mesh.ARRAY_INDEX] and sa[Mesh.ARRAY_INDEX]==original_seam[Mesh.ARRAY_INDEX],"original ear+seam index streams")
		ck(ea[Mesh.ARRAY_TEX_UV]==original_ear[Mesh.ARRAY_TEX_UV] and sa[Mesh.ARRAY_TEX_UV]==original_seam[Mesh.ARRAY_TEX_UV],"authored UV coordinates untouched")
		ck(ear.get_surface_override_material(0)==dye and ear.mesh.surface_get_material(0)==original_material,"private dye and original base materials retained")
		if p.id=="original":
			ck(ear.mesh==baseline_meshes[ear] and seam.mesh==baseline_meshes[seam],"default resource identity")
			ck(pin.transform==baseline_transforms[pin] and m.transform==baseline_root,"default transform identities")
		else:
			ck(ea[Mesh.ARRAY_VERTEX]!=original_ear[Mesh.ARRAY_VERTEX] and sa[Mesh.ARRAY_VERTEX]!=original_seam[Mesh.ARRAY_VERTEX],"actual separately shaped ear and seam vertices")
			ck(pin.transform!=baseline_transforms[pin],"original attached pin follows bend")
			ck(pin.position.z>baseline_transforms[pin].origin.z and pin.position.z<baseline_transforms[pin].origin.z+.033,"curved ear pin backing remains fitted with visible face")
			var v:PackedVector3Array=ea[Mesh.ARRAY_VERTEX]
			var source:PackedVector3Array=original_ear[Mesh.ARRAY_VERTEX]
			var normals:PackedVector3Array=ea[Mesh.ARRAY_NORMAL]
			var min_n:=1.0
			var max_delta:=0.0
			for i in v.size():
				min_n=minf(min_n,normals[i].length())
				max_delta=maxf(max_delta,v[i].distance_to(source[i]))
			ck(min_n>.999 and max_delta<=.301 and max_delta>.04,"finite normalized deformation with bounded displacement")
			ck(ea[Mesh.ARRAY_VERTEX].size()==source.size(),"no ear vertex deleted")
		var data:=PackedByteArray()
		data.append_array(var_to_bytes(ea[Mesh.ARRAY_VERTEX]))
		for label in Collection.PIVOT_NAMES:data.append_array(var_to_bytes(c.get_rest(m.find_child(label,true,false))))
		var key:=data.hex_encode().sha256_text()
		ck(not signature.has(key),"distinct silhouette fingerprint "+p.id)
		signature[key]=p.id
		# Changing between any model preserves non-receiver meshes, body and paws.
		for n in original_nodes:
			if n==ear or n==seam:continue
			ck(n.mesh==baseline_meshes[n],"unaffected original mesh resource "+str(n.name))
		for label in ["Body","Arm_L","Arm_R","Foot_L","Foot_R"]:
			var pivot:=m.find_child(label,true,false) as Node3D
			ck(c.get_rest(pivot)==baseline_transforms[pivot],"immutable motion anchor "+label)
		var active:=c.get_state()
		var current_ear:=ear.mesh
		ck(c.apply(active) and ear.mesh==current_ear,"no resource churn on repeated selection")
	# Validate slider extrema, not merely authored nice preset combinations.
	var controls:=Collection.get_shape_controls()
	for mask in range(0,1<<controls.size(),7):
		var shapes:Dictionary={}
		for i in controls.size():shapes[controls[i].id]=controls[i].min if (mask & (1<<i))==0 else controls[i].max
		ck(c.apply({"model":"moonbeam","shapes":shapes}),"mixed legal shape extrema")
		var b:=bounds(m)
		ck(b.position.y>=-.0003 and b.position.y<.0003 and b.size.x<=1.1003 and b.size.z<=1.1003 and b.size.y<=1.2703,"all extreme silhouettes remain grounded and fit")
	# Invalid edits must leave existing resources/rest unchanged.
	var before:=c.get_state()
	var before_ear:=ear.mesh
	ck(not c.apply({"model":"nope"}) and c.get_state()==before and ear.mesh==before_ear,"invalid apply atomic")
	# Active body animation must never become the new stored design rest.
	var arm:=m.find_child("Arm_L",true,false) as Node3D
	arm.rotate_x(.4)
	ck(c.apply({"model":"garden_ribbon"}) and c.get_rest(arm)==baseline_transforms[arm],"animated arm doesn't contaminate stored rest")
	arm.transform=baseline_transforms[arm]
	ck(c.apply({}) and c.get_state().is_empty(),"exact visual reset")
	ck(m.transform==baseline_root,"exact root restoration")
	for n in original_nodes:ck(n.mesh==baseline_meshes[n],"exact original resource restoration "+str(n.name))
	for n in baseline_transforms:ck(n.transform==baseline_transforms[n],"exact original rest restored "+str(n.name))
	ck(ear.get_surface_override_material(0)==dye,"explicit dye not discarded even when resetting shape")
	m.free()

func schema()->void:
	var models:=Collection.get_presets()
	ck(models.size()==10 and models[0].id=="original","ten stable design choices")
	var ids:Dictionary={}
	var palettes:Dictionary={}
	var garments:Dictionary={}
	for model in models:
		ck(not ids.has(model.id),"unique model ID")
		ids[model.id]=true
		var controls:=Collection.get_shape_controls(model.id)
		ck(controls.size()==7,"seven bounded controls "+model.id)
		ck(Collection.is_valid_state({"model":model.id,"shapes":model.shapes}),"valid complete profile")
		var state:=Collection.canonical_state({"model":model.id,"shapes":model.shapes})
		ck(not state.has("shapes"),"default slider values are absent in saved profile")
		ck(Collection.is_valid_state(state) and Collection.canonical_state(state)==state,"idempotent canonical state")
		ck(Wardrobe.is_valid_state({"colors":model.colors,"choices":model.outfit}),"all default dyes and garments supported by Wardrobe")
		if model.id!="original":
			var sig:=JSON.stringify(model.colors)
			ck(model.colors.size()==6 and not palettes.has(sig),"distinct six-part palette")
			palettes[sig]=true
			ck(model.outfit.size()==3 and model.outfit.has("dress") and not garments.has(model.outfit.dress),"unique curated dress with two complementary accessories")
			garments[model.outfit.dress]=true
		else:ck(model.colors.is_empty() and model.outfit.is_empty(),"original default palette and outfit leave figure exact")
	for raw in [false,[],null,{"model":"missing"},{"model":1},{"shapes":[]},{"x":1},{"model":"moonbeam","shapes":{"invented":0}},{"shapes":{"eye_size":INF}},{"shapes":{"bow_size":NAN}},{"shapes":{"ear_spread":true}},{"shapes":{"ear_flop":"0"}},{"shapes":{"head_roundness":1.04001}},{"shapes":{"ear_curve":-.28001}}]:
		ck(not Collection.is_valid_state(raw),"strict corrupt/unknown shape rejected")
	var vals:={"model":"bluebell_drop","shapes":{"ear_length":.919,"bow_size":.902,"ear_curve":-.28}}
	var canon:=Collection.canonical_state(vals)
	ck(Collection.is_valid_state(canon) and Collection.canonical_state(canon)==canon,"shape rounding canonical roundtrip")
	var parsed:Variant=JSON.parse_string(JSON.stringify(canon))
	ck(Collection.is_valid_state(parsed) and Collection.canonical_state(parsed)==canon,"JSON roundtrip")
	ck(Collection.default_state().is_empty() and Collection.canonical_state({"model":"original"}).is_empty(),"sparse original")

func run()->void:
	schema()
	actors()
	print("QA22_COLLECTION_RESULT checks=%d failed=%d"%[checks,failed])
	quit(1 if failed else 0)
