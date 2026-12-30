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
		printerr("STYLE QA2 FAIL: ",label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var room := Room.new()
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
	var graphics := Graphics.new()
	root.add_child(graphics)
	graphics.setup(room)
	check(style.get_style() == "plush","plush remains default")
	check(original_actor[1] == 119 and original_actor[2] == 142214,"exact personal hero source mesh/triangle count")
	check(original_room.size() == 12,"exact restored room mesh count")
	var cached: Dictionary={"plush":original_room}
	var backgrounds: Dictionary={"plush":old_background}
	var expected_shaders := {"clay":Style.CLAY_SHADER,"anime":Style.ANIME_SHADER,"toy":Style.TOY_SHADER}
	for finish: String in ["clay","anime","toy"]:
		check(style.apply(finish) and style.get_style()==finish,"apply "+finish)
		var current := _room_signature(room)
		cached[finish]=current
		backgrounds[finish]=environment.background_color
		check(backgrounds[finish]!=old_background,"true background variant "+finish)
		check(_actor_signature(room.get_node("MyMelody")) == original_actor,"hero exact materials and geometry "+finish)
		var shader_count:=0
		var texture_count:=0
		for i in range(original_room.size()):
			var before: Array=original_room[i]
			var after: Array=current[i]
			check(before[0]==after[0] and before[1]==after[1] and before[3]==after[3] and before[4]!=after[4],"same room mesh/source materials, new override "+finish)
			for j in range(after[4].size()):
				var material: Material=after[4][j]
				if material is ShaderMaterial:
					check(material.shader==expected_shaders[finish],"actual variant shader "+finish)
					shader_count+=1
					var old: Material=before[4][j]
					if old is StandardMaterial3D and old.albedo_texture:
						check(material.get_shader_parameter("source_albedo")==old.albedo_texture,"original texture bound "+finish)
						texture_count+=1
				elif material is StandardMaterial3D:
					var old: Material=before[4][j]
					if old is StandardMaterial3D and old.albedo_texture:
						check(material.albedo_texture==old.albedo_texture,"fallback original texture bound "+finish)
						texture_count+=1
		check(shader_count>=12 and texture_count>=1,"all staticroom shaders / original fabric texture "+finish)
		for preset: String in ["balanced","battery","high"]:
			graphics.apply({"preset":preset})
			check(style.get_style()==finish and _room_signature(room)==current,"style persists through graphics "+finish+"/"+preset)
			check(_actor_signature(room.get_node("MyMelody"))==original_actor,"hero exact through graphics "+finish+"/"+preset)
		check(room.set_template("blank") and _room_signature(room)==current,"blank template style "+finish)
		check(room.set_template("furnished") and _room_signature(room)==current,"furnished template style "+finish)
		check(not style.apply("bad_finish") and _room_signature(room)==current and style.get_style()==finish,"reject invalid without mutating "+finish)
		check(style.apply("plush") and _room_signature(room)==original_room and environment.background_color==old_background,"exact plush material and background restoration "+finish)
	for first: String in Style.STYLES:
		for second: String in Style.STYLES:
			check(style.apply(first) and style.apply(second) and _room_signature(room)==cached[second],"cached style roundtrip "+first+"→"+second)
			check(_actor_signature(room.get_node("MyMelody"))==original_actor,"hero exact on every style transition")
			if first!=second:
				check(cached[first]!=cached[second] and backgrounds[first]!=backgrounds[second],"distinct visuals/materials "+first+" vs "+second)
	check(style.apply("plush") and _room_signature(room)==original_room,"final exact plush")
	print("ROOM_STYLE_PHASE2_RESULT checks=%d failed=%d"%[checks,errors])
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
