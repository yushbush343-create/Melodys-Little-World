extends RefCounted
## Joins the parts of a finished sculpt that differ only in colour, and gives
## them lighter versions for far away. Up close every triangle stays.

## cell: size in metres of the tiles a big sculpt is cut into, so the far side
## can be light while the near side is full. 0 keeps it whole.
static func pack(made:Node3D,cell:=0.)->void:
	var groups:={}
	for m:MeshInstance3D in made.find_children("*","MeshInstance3D",true,false):
		if m.get_child_count()>0 or not m.mesh is ArrayMesh:continue
		var plain:=true
		for i in m.mesh.get_surface_count():
			var mat:Material=m.mesh.surface_get_material(i)
			if not mat is StandardMaterial3D or mat.albedo_texture or mat.vertex_color_use_as_albedo or mat.billboard_mode!=0:plain=false
		if not plain:continue
		for i in m.mesh.get_surface_count():
			var mat:StandardMaterial3D=m.mesh.surface_get_material(i)
			var a:Array=m.mesh.surface_get_arrays(i)
			var kind:=_kind(mat)
			var spots:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
			var normals:PackedVector3Array=a[Mesh.ARRAY_NORMAL]
			var index:PackedInt32Array=a[Mesh.ARRAY_INDEX]
			var turn:=m.transform.basis.inverse().transposed()
			var seen:={} # tile and old number to new number
			for t in range(0,index.size(),3):
				var mid:=m.transform*((spots[index[t]]+spots[index[t+1]]+spots[index[t+2]])/3.)
				var tile:=Vector2i(floori(mid.x/cell+.5),floori(mid.z/cell+.5)) if cell>0. else Vector2i.ZERO
				var key:=[m.get_parent(),kind,tile]
				if not groups.has(key):groups[key]=[PackedVector3Array(),PackedVector3Array(),PackedColorArray(),PackedInt32Array(),mat,m.layers]
				var g:Array=groups[key]
				if not seen.has(tile):seen[tile]={}
				var numbers:Dictionary=seen[tile]
				for k in 3:
					var old:=index[t+k]
					if not numbers.has(old):
						numbers[old]=g[0].size()
						g[0].append(m.transform*spots[old])
						g[1].append((turn*normals[old]).normalized())
						g[2].append(mat.albedo_color)
					g[3].append(numbers[old])
		m.get_parent().remove_child(m)
		m.free()
	var paints:={}
	for key in groups:
		var g:Array=groups[key]
		if not paints.has(key[1]):
			var paint:StandardMaterial3D=g[4].duplicate()
			paint.albedo_color=Color.WHITE
			paint.vertex_color_use_as_albedo=true
			paint.vertex_color_is_srgb=true
			paints[key[1]]=paint
		var a:=[]
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX]=g[0]
		a[Mesh.ARRAY_NORMAL]=g[1]
		a[Mesh.ARRAY_COLOR]=g[2]
		a[Mesh.ARRAY_INDEX]=g[3]
		var im:=ImporterMesh.new()
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES,a,[],{},paints[key[1]],"",Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		im.generate_lods(60.,25.,[])
		var out:=MeshInstance3D.new()
		out.mesh=im.get_mesh()
		out.layers=g[5]
		key[0].add_child(out)

static func _kind(mat:StandardMaterial3D)->String:
	var out:=[]
	for p in mat.get_property_list():
		if p.usage&PROPERTY_USAGE_STORAGE and p.name!="albedo_color" and not p.name.begins_with("resource"):out.append(mat.get(p.name))
	return str(out)
