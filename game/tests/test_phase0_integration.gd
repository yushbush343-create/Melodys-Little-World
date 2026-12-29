extends SceneTree
## Integrated contract; must use actual game tree and connected HUD signals.
var checks := 0
var failed := 0
func _initialize() -> void:
	call_deferred("_run")
func ck(v: bool, note: String) -> void:
	checks += 1
	if not v:
		failed += 1
		printerr("PHASE0 FAIL: ", note)
func _run() -> void:
	root.size = Vector2i(1280,720)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	var required := ["graphics", "placement", "local_save", "sound"]
	var columns := {}
	for name in required:
		var component = game.get(name)
		ck(component != null, "runtime module "+name)
		columns[name] = component
	if failed > 0:
		_finish()
		return
	var room = game.get("room")
	var hud = game.get("hud")
	var rig = game.get("rig")
	var graphics = columns.graphics
	var placement = columns.placement
	var save = columns.local_save
	var sound = columns.sound
	ck(game.has_method("_apply_options"), "graphics settings wired")
	ck(hud.has_signal("settings_changed"), "real UI settings signal")
	if not game.has_method("_apply_options") or not hud.has_signal("settings_changed"):
		_finish()
		return
	var options: Dictionary = graphics.default_options()
	ck(Engine.max_fps==60 and is_equal_approx(root.scaling_3d_scale,1.0), "full resolution High preset default")
	var view_before: Transform3D = rig.transform
	hud.emit_signal("camera_view_requested","overhead")
	ck(rig.transform.is_equal_approx(view_before), "view orientation starts transition smoothly")
	for n in 24:
		rig._process(1.0/60.0)
	ck(not rig.transform.is_equal_approx(view_before) and rig.get("view_name")=="overhead","view reaches overhead orientation")
	hud.emit_signal("camera_view_requested","dollhouse")
	for n in 24:
		rig._process(1.0/60.0)
	ck(rig.transform.is_equal_approx(view_before),"smooth return to initial dollhouse pose")
	ck(sound.get("_ambient").stream is AudioStreamWAV,"real ambience stream loaded")
	ck(sound.get("_ambient").stream.loop_mode==AudioStreamWAV.LOOP_FORWARD,"ambient seamless loop configured")
	ck(sound.get("_ambient").stream.get_length()>5.9,"six-second original breeze")
	
	options.fps = 30
	options.scale = .65
	options.shadows = false
	options.reduced_motion = true
	options.audio = false
	options.volume = .4
	options.diagnostics = true
	hud.emit_signal("settings_changed",options)
	ck(Engine.max_fps == 30, "UI changes actual FPS cap")
	ck(is_equal_approx(root.scaling_3d_scale,.65), "UI changes actual 3D render scale")
	ck(room.has_method("pet"),"real Melody pet reaction")
	ck(rig.has_method("set_reduced_motion"),"camera supports reduced motion")
	ck(sound.has_method("is_enabled") and not sound.is_enabled(),"audio toggle applied")
	var hero = room.get_character()
	var tris := 0
	var meshes := 0
	for m in hero.find_children("*","MeshInstance3D",true,false):
		if m.mesh:
			meshes += 1
			for i in m.mesh.get_surface_count():
				var a = m.mesh.surface_get_arrays(i)
				tris += int(a[Mesh.ARRAY_INDEX].size()/3.0) if a[Mesh.ARRAY_INDEX] else int(a[Mesh.ARRAY_VERTEX].size()/3.0)
	ck(tris==142214 and meshes==119,"all 142214 triangles/119 meshes preserved in Battery settings")
	hud.emit_signal("edit_mode_requested")
	ck(game.get("editing"),"HUD opens trial editing")
	ck(placement.get_state().size()>=3,"visible trial props")
	hud.emit_signal("edit_action_requested","snap")
	hud.emit_signal("edit_action_requested","done")
	ck(not game.get("editing"),"Done exits edit mode")
	hud.emit_signal("save_requested")
	var stored: Dictionary = save.load_state()
	ck(not stored.is_empty(), "real save persisted")
	ck(stored.get("settings",{}).get("fps",0)==30,"save contains changed settings")
	ck(stored.get("layout",[]).size()>=3,"saved props")
	ck(is_equal_approx(stored.settings.volume,.4),"volume persisted")
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	ck(hud.is_menu_open(),"Android Back opens notebook")
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	ck(not hud.is_menu_open(),"Android Back closes notebook")
	ck(game.has_method("_tap"),"tap world path present")
	game.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	ck(not room.is_processing(),"Android pause stops character updates")
	game.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	ck(room.is_processing(),"Android resume restores process")
	# Reload actual project in a new tree instance sharing this isolated test save.
	game.free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	ck(game.get("options").fps==30 and is_equal_approx(game.get("options").volume,.4),"room settings reopen across scene restart")
	ck(game.get("placement").get_state()==stored.layout,"exact saved arrangement reopens")
	game.free()
	await process_frame
	_finish()
func _finish() -> void:
	print("PHASE0_INTEGRATION checks=%d failed=%d" % [checks,failed])
	quit(0 if failed==0 else 1)
