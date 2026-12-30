extends SceneTree
## Rebuilds scene/atelier_warmup.tres: one tiny triangle per shader kind used by
## the 60 models. Run after changing the models: godot --headless -s <this>.
const Atelier=preload("res://scene/atelier_actor.gd")
func _initialize()->void:
	var out:=ArrayMesh.new()
	var seen:={}
	for file in DirAccess.get_files_at("res://assets/atelier"):
		if not file.ends_with(".glb"):continue
		var model:Node=load("res://assets/atelier/"+file).instantiate()
		for mesh in model.find_children("*","MeshInstance3D",true,false):
			for i in mesh.mesh.get_surface_count():
				var kind:=Atelier.shader_kind(mesh.mesh.surface_get_material(i))
				if seen.has(kind):continue
				seen[kind]=true
				var mat:BaseMaterial3D=mesh.mesh.surface_get_material(i).duplicate()
				for t in BaseMaterial3D.TEXTURE_MAX:mat.set_texture(t,null)
				var a:=[];a.resize(Mesh.ARRAY_MAX)
				a[Mesh.ARRAY_VERTEX]=PackedVector3Array([Vector3.ZERO,Vector3(.001,0,0),Vector3(0,.001,0)])
				a[Mesh.ARRAY_NORMAL]=PackedVector3Array([Vector3.BACK,Vector3.BACK,Vector3.BACK])
				a[Mesh.ARRAY_TANGENT]=PackedFloat32Array([1,0,0,1,1,0,0,1,1,0,0,1])
				a[Mesh.ARRAY_TEX_UV]=PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.DOWN])
				out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
				out.surface_set_material(out.get_surface_count()-1,mat)
		model.free()
	print("WARMUP kinds ",out.get_surface_count()," save ",ResourceSaver.save(out,"res://scene/atelier_warmup.tres"))
	quit()
