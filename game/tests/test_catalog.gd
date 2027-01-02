extends SceneTree
const Catalog:=preload("res://scene/catalog.gd")
var failures: Array[String]=[]
var checks:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures.append(label)
func _initialize()->void:
	call_deferred("_test")
func _area(mesh:Mesh)->float:
	var faces:=mesh.get_faces()
	var area:=0.
	for i in range(0,faces.size(),3):area+=0.5*((faces[i+1]-faces[i]).cross(faces[i+2]-faces[i])).length()
	return area
func _test()->void:
	# Photo-petal beams only merge the straight central strip. Every original
	# position and shading normal (including bevels) remains exactly the same.
	var full:=Catalog._primitive("box")
	var compact:=Catalog._primitive("photo_petal_beam")
	var a:=full.surface_get_arrays(0)
	var b:=compact.surface_get_arrays(0)
	check(a[Mesh.ARRAY_VERTEX]==b[Mesh.ARRAY_VERTEX],"petal beam retains every source vertex")
	check(a[Mesh.ARRAY_NORMAL]==b[Mesh.ARRAY_NORMAL],"petal beam retains every source normal")
	check(a[Mesh.ARRAY_INDEX].size()-b[Mesh.ARRAY_INDEX].size()==32*3,"petal beam removes only 32 redundant triangles")
	check(full.get_aabb()==compact.get_aabb() and absf(_area(full)-_area(compact))<.000002,"petal beam keeps rounded silhouette and area")
	var defs:=Catalog.get_defs()
	check(defs.size()>=35,"catalog breadth")
	var ids:={}
	var signatures:={}
	var max_tris:=0
	var sum_tris:=0
	for def in defs:
		check(not ids.has(def.id),"unique ID "+def.id)
		ids[def.id]=true
		check(def.size.x>0 and def.size.y>0 and def.height>0,"positive dimensions "+def.id)
		check(def.mount in ["floor","table","wall"],"valid mount "+def.id)
		check(def.surface_height>=0 and def.surface_height<=def.height+.001,"surface height "+def.id)
		check(def.surface_size.x<=def.size.x and def.surface_size.y<=def.size.y,"surface footprint "+def.id)
		check((def.surface_offset.abs()+def.surface_size/2).x<=def.size.x/2+.001 and (def.surface_offset.abs()+def.surface_size/2).y<=def.size.y/2+.001,"surface offset inside item "+def.id)
		check(def.blocks_walk==(def.id!="patchwork_rug" and def.get("kind","") not in ["path","rug","circle","pond"]),"walk policy "+def.id)
		check(def.thumbnail_color is Color and not def.thumbnail_key.is_empty(),"thumbnail metadata "+def.id)
		var node:=Catalog.create(def.id)
		check(node!=null,"instantiate "+def.id)
		if node==null:
			continue
		root.add_child(node)
		var expected:=AABB(Vector3(-def.size.x/2.0,0,-def.size.y/2.0),Vector3(def.size.x,def.height,def.size.y)).grow(.0025)
		var tris:=0
		var meshes:=node.find_children("*","MeshInstance3D",true,false)
		check(meshes.size()<=2,"merged draw budget "+def.id)
		for mesh_node in meshes:
			var mesh:Mesh=mesh_node.mesh
			if mesh==null:continue
			var transformed: AABB=(node.global_transform.affine_inverse()*mesh_node.global_transform)*mesh.get_aabb()
			check(expected.encloses(transformed),"%s %s bounds %s exceeds %s"%[def.id,mesh_node.name,transformed,expected])
			var arrays:=mesh.surface_get_arrays(0)
			tris+=int(arrays[Mesh.ARRAY_INDEX].size()/3.0)
			if mesh_node.name=="Body":
				var hash_context:=HashingContext.new()
				hash_context.start(HashingContext.HASH_SHA256)
				hash_context.update(arrays[Mesh.ARRAY_VERTEX].to_byte_array())
				var sig:=hash_context.finish().hex_encode()
				check(not signatures.has(sig),"distinct authored geometry "+def.id)
				signatures[sig]=def.id
		check(tris>0 and tris<12000,"triangle budget "+def.id)
		sum_tris+=tris
		max_tris=maxi(max_tris,tris)
		if def.interactive=="drawer":
			check(Catalog.apply_state(node,def.id,true),"drawer opens")
			var drawer:=node.get_node("Drawer") as MeshInstance3D
			var opened: AABB=(node.global_transform.affine_inverse()*drawer.global_transform)*drawer.mesh.get_aabb()
			check(drawer.position.z>.1,"drawer visibly extends")
			check(expected.encloses(opened),"open drawer bounds "+str(opened))
			check(Catalog.apply_state(node,def.id,false) and drawer.position.z==0.0,"drawer closes")
		elif def.interactive=="lamp":
			var bulb:=node.get_node("Bulb") as MeshInstance3D
			var light:=node.get_node("LampLight") as OmniLight3D
			check(not light.visible and not bulb.material_override.emission_enabled,"lamp initially off "+def.id)
			check(Catalog.apply_state(node,def.id,true) and light.visible and bulb.material_override.emission_enabled,"lamp emits "+def.id)
		var base_colors: PackedColorArray = node.get_node("Body").mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
		var base_vertices: PackedVector3Array = node.get_node("Body").mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for variant in range(4):
			for style in ["plush","clay"]:
				check(Catalog.apply_variant(node,def.id,variant,style),"variant/style "+def.id)
				var m: MeshInstance3D = node.get_node("Body")
				var variant_arrays:=m.mesh.surface_get_arrays(0)
				check(variant_arrays[Mesh.ARRAY_VERTEX]==base_vertices,"variant preserves geometry "+def.id)
				if variant!=0:
					check(variant_arrays[Mesh.ARRAY_COLOR]!=base_colors,"variant visibly changes palette "+def.id)
				check(absf(m.material_override.roughness-(.94 if style=="plush" else .67))<.001,"actual style material "+def.id)
			check(node.get_meta("variant")==variant,"stored variant "+def.id)
		if def.interactive=="lamp":
			check(node.get_node("LampLight").visible,"variant retains lamp state "+def.id)
		node.free()
	check(Catalog.create("unknown")==null,"unknown rejected")
	check(Catalog.create("ribbon_stool",-1)==null,"negative variant rejected")
	check(Catalog.create("ribbon_stool",4)==null,"bad variant rejected")
	check(Catalog.create("ribbon_stool",0,"unknown")==null,"unknown style rejected")
	check(Catalog.get_def("patchwork_rug").blocks_walk==false,"rug is nonblocking")
	var lamp_a:=Catalog.create("buttercup_lamp")
	var lamp_b:=Catalog.create("buttercup_lamp")
	Catalog.apply_state(lamp_a,"buttercup_lamp",true)
	check(lamp_a.get_node("LampLight").visible and not lamp_b.get_node("LampLight").visible,"lamp states independent")
	Catalog.apply_variant(lamp_a,"buttercup_lamp",2,"clay")
	check(lamp_b.get_meta("variant")==0 and lamp_b.get_meta("style")=="plush","palette and style states independent")
	lamp_a.free()
	lamp_b.free()
	var copy:=Catalog.get_def("ribbon_stool")
	copy.name="corrupt"
	check(Catalog.get_def("ribbon_stool").name!="corrupt","definition copies are isolated")
	for failure in failures:printerr("FAIL: ",failure)
	print("Catalog QA: ",defs.size()," models; ",sum_tris," sum base triangles; ",max_tris," max triangles; ",checks," checks; ",failures.size()," failures")
	quit(1 if not failures.is_empty() else 0)
