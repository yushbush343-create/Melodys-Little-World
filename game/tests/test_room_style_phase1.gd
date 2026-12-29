extends SceneTree
const Style = preload("res://core/room_style.gd")
const Room = preload("res://scene/room.gd")
const Graphics = preload("res://core/graphics.gd")

var checks := 0
var errors := 0
func check(value: bool, label: String) -> void:
	checks += 1
	if not value:
		errors += 1
		printerr("STYLE FAIL: ",label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var room := Node3D.new()
	room.set_script(Room)
	root.add_child(room)
	await process_frame
	room.set_reduced_motion(true)
	var original_actor := _actor_signature(room.get_node("MyMelody"))
	var original_room := _room_signature(room)
	var environment: Environment
	for child in room.get_children():
		if child is WorldEnvironment:
			environment = child.environment
	var old_background := environment.background_color
	var style := Style.new()
	root.add_child(style)
	style.setup(room)
	check(style.get_style() == "plush","plush default")
	check(original_actor[1] == 119 and original_actor[2] == 142214,"full original hero 119 meshes and 142214 triangles")
	check(original_room.size() == 12,"exact 12 authored room+plate meshes")
	check(_room_signature(room) == original_room,"setup no source mutation")
	check(not style.apply("invalid") and style.get_style()=="plush","invalid style rejected")
	check(style.apply("clay") and style.get_style()=="clay","clay applies")
	check(environment.background_color != old_background,"clay background")
	var clay_room := _room_signature(room)
	var diff_count := 0
	var shader_count := 0
	var texture_preserved := 0
	for i in range(original_room.size()):
		var before: Array = original_room[i]
		var after: Array = clay_room[i]
		check(before[0] == after[0] and before[1] == after[1] and before[3] == after[3],"room same mesh/material source surfaces: %d"%i)
		if before[4] != after[4]:
			diff_count+=1
		for j in range(after[4].size()):
			var material: Material = after[4][j]
			if material is ShaderMaterial:
				shader_count+=1
				var original: Material = before[4][j]
				if original is StandardMaterial3D and original.albedo_texture != null:
					if material.get_shader_parameter("source_albedo")==original.albedo_texture:
						texture_preserved+=1
			elif material is StandardMaterial3D:
				var original: Material = before[4][j]
				if original is StandardMaterial3D and original.albedo_texture != null and original.albedo_texture==material.albedo_texture:
					texture_preserved+=1
	check(diff_count == original_room.size(),"all static room meshes receive real alternate materials")
	check(shader_count > 0,"actual vertex palette shader on static room")
	check(texture_preserved > 0,"original picnic fabric texture retained")
	check(_actor_signature(room.get_node("MyMelody")) == original_actor,"clay preserves exact hero mesh and material identity")
	var graphics := Graphics.new()
	root.add_child(graphics)
	graphics.setup(room)
	for preset in ["balanced","battery","high"]:
		graphics.apply({"preset":preset})
		check(style.get_style()=="clay" and _room_signature(room)==clay_room,"graphics and style independent "+preset)
		check(_actor_signature(room.get_node("MyMelody"))==original_actor,"graphics during clay preserves exact hero "+preset)
	check(style.apply("plush") and _room_signature(room)==original_room,"plush restores exact source material identity and overrides")
	check(environment.background_color == old_background,"plush original background")
	check(style.apply("clay") and _room_signature(room)==clay_room,"clay repeats cached materials")
	check(room.set_template("blank") and _room_signature(room)==clay_room,"blank template shares same clay shell material overrides")
	check(style.apply("plush") and _room_signature(room)==original_room,"blank template plush restores all original surfaces, including hidden furniture")
	check(room.set_template("furnished") and _room_signature(room)==original_room,"returning furnished template retains restored plush material references")
	check(style.apply("plush") and _actor_signature(room.get_node("MyMelody"))==original_actor,"final exact hero")
	print("ROOM_STYLE_PHASE1_RESULT checks=%d failed=%d"%[checks,errors])
	quit(int(errors>0))

func _actor_signature(subject: Node3D) -> Array:
	var signature: Array = []
	var tris := 0
	for mesh_node in subject.find_children("*","MeshInstance3D",true,false):
		var mesh: Mesh = mesh_node.mesh
		if not mesh:
			continue
		var data: Array = []
		for i in range(mesh.get_surface_count()):
			var surface: Array = mesh.surface_get_arrays(i)
			var vertices: int = surface[Mesh.ARRAY_VERTEX].size()
			var indices: int = surface[Mesh.ARRAY_INDEX].size() if surface[Mesh.ARRAY_INDEX]!=null else 0
			tris += int((indices if indices>0 else vertices)/3.0)
			data.append([vertices,indices,mesh.surface_get_material(i),mesh_node.get_surface_override_material(i),mesh_node.get_active_material(i)])
		signature.append([str(mesh_node.get_path()),mesh,mesh_node.material_override,mesh_node.visible,data])
	return [signature,signature.size(),tris]

func _room_signature(room: Node3D) -> Array:
	var result: Array = []
	for child in room.get_children():
		if child.scene_file_path not in Style.STATIC_ROOM_PATHS:
			continue
		for node in child.find_children("*","MeshInstance3D",true,false):
			var mesh: Mesh = node.mesh
			var original: Array[Material] = []
			var active: Array[Material] = []
			var override: Array[Material] = []
			for i in range(mesh.get_surface_count()):
				original.append(mesh.surface_get_material(i))
				active.append(node.get_active_material(i))
				override.append(node.get_surface_override_material(i))
			result.append([str(node.get_path()),mesh,node.material_override,original,active,override])
	return result
