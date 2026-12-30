extends SceneTree
## Copies the hats and back pieces in Atelier.SHARED out of their donor models
## into assets/atelier/shared, so borrowing one never loads a whole model.
## Run after importing or changing the models: godot --headless -s <this>.
const Atelier=preload("res://scene/atelier_actor.gd")
func _initialize()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(Atelier.DIR+"shared"))
	var failed:=0
	for spot in Atelier.SHARED:
		for id in Atelier.SHARED[spot]:
			var donor:Array=Atelier.SHARED[spot][id]
			var model:Node3D=load(Atelier.path_for(donor[1])).instantiate()
			var bone:Node3D=model.find_child("Head" if spot=="shared_hat" else "Back",true,false)
			var fit:=Atelier.skull_fit(bone).affine_inverse() if spot=="shared_hat" else Transform3D.IDENTITY
			var piece:=Node3D.new()
			var found:={}
			for mesh in bone.find_children("*","MeshInstance3D",true,false):
				var slot:String=mesh.get_meta("extras",{}).get("wardrobe_slot","")
				if slot not in donor[2]:continue
				found[slot]=true
				var at:Transform3D=mesh.transform
				var up:Node3D=mesh.get_parent()
				while up!=bone:
					at=up.transform*at
					up=up.get_parent()
				# Duplicates carry no path, so the file owns them instead of pointing at the donor.
				var copy:=MeshInstance3D.new()
				copy.mesh=mesh.mesh.duplicate()
				for i in copy.mesh.get_surface_count():copy.mesh.surface_set_material(i,mesh.get_active_material(i).duplicate())
				copy.transform=fit*at
				copy.layers=2
				piece.add_child(copy)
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
