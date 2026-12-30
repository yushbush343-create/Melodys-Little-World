extends SceneTree
## Copies the hats, back pieces, dresses and shoes in Atelier.SHARED out of their donor models
## into assets/atelier/shared, so borrowing one never loads a whole model.
## Run after importing or changing the models: godot --headless -s <this>.
const Atelier=preload("res://scene/atelier_actor.gd")
func _initialize()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(Atelier.DIR+"shared"))
	var failed:=0
	for spot in Atelier.BONES:
		for id in Atelier.SHARED[spot]:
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
	print("SHARED failed=",failed)
	quit(1 if failed else 0)
