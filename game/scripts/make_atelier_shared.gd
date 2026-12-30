extends SceneTree
## Sews the handmade designs, and copies borrowed pieces out of their donor models
## into assets/atelier/shared, so borrowing one never loads a whole model.
## Run after importing or changing the models: godot --headless -s <this>.
const Atelier=preload("res://scene/atelier_actor.gd")
const Tailor=preload("res://scripts/atelier_tailor.gd")
func _initialize()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(Atelier.DIR+"shared"))
	var failed:=0
	for spot in Atelier.BONES:
		for id in Atelier.BORROWED.get(spot,{}):
			var donor:Array=Atelier.SHARED[spot][id]
			var model:Node3D=load(Atelier.path_for(donor[1])).instantiate()
			var piece:=Node3D.new()
			var found:={}
			for mesh in model.find_children("*","MeshInstance3D",true,false):
				var slot:String=mesh.get_meta("extras",{}).get("wardrobe_slot","")
				if slot not in donor[2]:continue
				found[slot]=true
				var at:Transform3D=mesh.transform
				var bone:Node3D=mesh.get_parent()
				while str(bone.name) not in Atelier.BONES[spot]:
					at=bone.transform*at
					bone=bone.get_parent()
				var part:=piece.get_node_or_null(str(bone.name))
				if part==null:
					part=Node3D.new()
					part.name=bone.name
					piece.add_child(part)
					part.owner=piece
				# Duplicates carry no path, so the file owns them instead of pointing at the donor.
				var copy:=MeshInstance3D.new()
				copy.mesh=mesh.mesh.duplicate()
				for i in copy.mesh.get_surface_count():copy.mesh.surface_set_material(i,mesh.get_active_material(i).duplicate())
				copy.transform=Atelier.fit(bone).affine_inverse()*at
				copy.layers=2
				part.add_child(copy)
				copy.owner=piece
			var path:=Atelier.shared_path(spot,id)
			var pack:=PackedScene.new()
			pack.pack(piece)
			var ok:bool=found.size()==donor[2].size() and ResourceSaver.save(pack,path,ResourceSaver.FLAG_COMPRESS)==OK
			for dep in ResourceLoader.get_dependencies(path):ok=ok and not ".glb" in dep.get_slice("::",2)
			if not ok:
				failed+=1
				print("FAIL ",spot," ",id," found ",found.keys())
			piece.free()
			model.free()
	# Handmade pieces are cut on model 21, so its joints undo the fit.
	var stand:Node3D=load(Atelier.path_for("atelier_21")).instantiate()
	var most:=0
	for spot in Atelier.SHARED:
		if spot in Atelier.Designs.PLACES and spot!="patch_tummy":continue
		for id in Atelier.SHARED[spot]:
			var row:Array=Atelier.SHARED[spot][id]
			if row.size()<2 or not row[1] is Dictionary:continue
			var tailor:=Tailor.new()
			for side in ["L","R"]:tailor.feet[side]=stand.find_child("Foot_"+side,true,false).get_node(Atelier.BARE["Foot_"+side]).mesh.generate_triangle_mesh()
			var piece:=tailor.sew("patch" if spot=="patch_tummy" else spot,id,row[1])
			var unused:Array=row[1].keys()
			var points:=0
			for mesh:MeshInstance3D in piece.find_children("*","MeshInstance3D",true,false):
				unused.erase(mesh.mesh.surface_get_material(0).resource_name)
				if mesh.mesh is ArrayMesh:points+=mesh.mesh.surface_get_array_index_len(0)/3
			for part in piece.get_children():
				if not Atelier.BONES.has(spot):continue
				# A node of its own, so wings and halos below it still turn true.
				var cut:=Node3D.new()
				cut.transform=Atelier.fit(stand.find_child(str(part.name),true,false)).affine_inverse()
				for child in part.get_children():child.reparent(cut,false)
				part.add_child(cut)
			for node in piece.find_children("*","",true,false):node.owner=piece
			var pack:=PackedScene.new()
			pack.pack(piece)
			if not unused.is_empty() or ResourceSaver.save(pack,Atelier.shared_path(spot,id),ResourceSaver.FLAG_COMPRESS)!=OK:
				failed+=1
				print("FAIL ",spot," ",id," unused colours ",unused)
			most=maxi(most,points)
			print("SEWN ",spot," ",id," ",points)
			piece.free()
	stand.free()
	print("SHARED most triangles=",most," failed=",failed)
	quit(1 if failed else 0)
