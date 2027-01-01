extends SceneTree
const Graphics = preload("res://core/graphics.gd")
const Room = preload("res://scene/room.gd")
var checks := 0
var errors := 0
func check(value: bool, label: String) -> void:
	checks += 1
	if not value:
		errors += 1
		printerr("GRAPHICS FAIL: ",label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var room := Node3D.new()
	room.set_script(Room)
	root.add_child(room)
	await process_frame
	var graphics := Graphics.new()
	root.add_child(graphics)
	graphics.setup(room)
	var subject := room.get_node("MyMelody")
	var original := _signature(subject)
	if FileAccess.file_exists("res://project.binary"):
		check(ResourceLoader.exists("res://assets/local/my_melody.glb","PackedScene"),"exported imported Melody scene present")
	else:
		var source_hash := FileAccess.get_sha256("res://assets/local/my_melody.glb")
		check(source_hash == "e10aedf575db12a1ff6b420532fd8ce97846dc2e524f9cd50cc40057983dbb0a","original V4 GLB source bytes")
	var tris := 0
	for item in original:
		for surface in item[4]:
			tris += int((surface[1] if surface[1] > 0 else surface[0])/3.0)
	check(original.size() == 119 and tris == 142214,"exact full 119 meshes / 142214 triangles")
	var expected := {"high":[60,1.0,true,true,true],"balanced":[60,1.0,true,true,false],"battery":[30,0.65,false,true,false]}
	for preset: String in ["high","battery","balanced","high"]:
		var options := graphics.apply({"preset":preset})
		var row: Array = expected[preset]
		check(options.fps == row[0],"fps "+preset)
		check(Engine.max_fps == row[0],"engine cap "+preset)
		check(is_equal_approx(root.scaling_3d_scale,row[1]),"3D scale "+preset)
		check(root.scaling_3d_mode == Viewport.SCALING_3D_MODE_BILINEAR,"scale mode "+preset)
		check(root.mesh_lod_threshold == 0,"no automatic mesh LOD "+preset)
		check(root.msaa_3d == Viewport.MSAA_DISABLED,"MSAA stays disabled "+preset)
		check(room.get_node("AfternoonKey").shadow_enabled == row[2],"shadow "+preset)
		check(room.get_node("AfternoonKey").visible == row[3],"lighting "+preset)
		check(room.get_node("OptionalWindowDust").visible == row[4],"dust effects "+preset)
		check(_signature(subject) == original,"same visible meshes/resources/materials "+preset)
	check(Graphics.default_options().preset=="balanced","Medium on first load")
	graphics.apply({"preset":"ultra"})
	check(root.scaling_3d_scale==1.5,"Ultra sampling")
	graphics.apply({"scale":2.0,"msaa":true})
	check(root.scaling_3d_scale==2.0 and root.msaa_3d==Viewport.MSAA_DISABLED,"2x supersampling")
	graphics.apply({"preset":"high","msaa":true})
	check(root.msaa_3d==Viewport.MSAA_2X,"Native MSAA")
	var custom := graphics.apply({"preset":"custom","fps":30,"scale":0.65,"shadows":false,"lighting":false,"effects":true,"reduced_motion":true,"audio":false,"volume":0.4,"haptics":true,"diagnostics":true})
	check(not room.get_node("AfternoonKey").visible,"custom lighting off")
	check(custom.audio == false and custom.volume == 0.4 and custom.haptics,"preference pass-through")
	var dust := room.get_node("OptionalWindowDust")
	var start: Vector3 = dust.get_child(0).position
	for i in range(10):
		await process_frame
	check(dust.get_child(0).position == start,"reduced motion stops optional effect")
	var stats := graphics.frame_stats()
	check(stats.count > 0 and stats.average_ms > 0 and stats.p95_ms > 0,"local frame samples")
	check("unavailable (headless)" in graphics.get_diagnostics(),"no false GPU data")
	var changed := graphics.apply({"fps":"bad","scale":NAN,"preset":"typo","volume":INF,"shadows":"off"})
	check(changed == Graphics.default_options(),"invalid fields fall back to medium")
	check(graphics.frame_stats().count == 0 and graphics.get_diagnostics() == "Diagnostics off","disabled diagnostics reset")
	check(_signature(subject) == original,"no character geometry changes after custom")
	print("GRAPHICS_PHASE0_RESULT checks=%d failed=%d" % [checks, errors])
	quit(int(errors > 0))

func _signature(subject: Node3D) -> Array:
	var result: Array = []
	for node in subject.find_children("*","MeshInstance3D",true,false):
		var mesh := node.mesh as Mesh
		if not mesh:
			continue
		var surfaces: Array = []
		for index in range(mesh.get_surface_count()):
			var data: Array = mesh.surface_get_arrays(index)
			var indexes: PackedInt32Array = data[Mesh.ARRAY_INDEX] if data[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			surfaces.append([data[Mesh.ARRAY_VERTEX].size(),indexes.size(),mesh.surface_get_material(index),node.get_surface_override_material(index)])
		result.append([str(node.get_path()),mesh,node.material_override,node.visible,surfaces])
	return result
