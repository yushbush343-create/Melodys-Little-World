extends SceneTree
## Run directly in the project OR against the extracted Android asset directory.
## Assertions use actual SceneTree input dispatch, not direct script callbacks.
var checks := 0
var failures: Array[String] = []
var game: Node3D
var room: Node3D
var rig: Camera3D
var hud: Control
var actor: Node3D
var ticks := 0

func _initialize() -> void:
	call_deferred("_run")

func ck(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures.append(label)
		printerr("PERSONAL FAIL: ", label)

func close_to(a: float, b: float, eps := 0.001) -> bool:
	return absf(a - b) <= eps

func touch(i: int, p: Vector2, down: bool, cancelled := false) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = p
	e.pressed = down
	e.canceled = cancelled
	root.push_input(e, true)

func drag(i: int, a: Vector2, b: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = b
	e.relative = b - a
	root.push_input(e, true)

func advance(frames: int) -> void:
	for i in frames:
		room.call("_process", 1.0 / 60.0)
		ticks += 1

func finish() -> void:
	print("PERSONAL_QA_RESULT checks=%d failed=%d simulated_frames=%d" % [checks, failures.size(), ticks])
	quit(0 if failures.is_empty() else 1)

func _run() -> void:
	root.size = Vector2i(1280,720)
	var source := load("res://main.tscn") as PackedScene
	ck(source != null, "load actual startup scene")
	if not source:
		finish()
		return
	game = source.instantiate() as Node3D
	root.add_child(game)
	await process_frame
	await process_frame
	await process_frame
	room = game.get("room") as Node3D
	rig = game.get("rig") as Camera3D
	hud = game.get("hud") as Control
	ck(room != null and rig != null and hud != null, "scene supplies room, camera, HUD")
	if not (room and rig and hud):
		finish()
		return
	room.set_process(false)
	actor = room.call("get_character") as Node3D
	ck(actor != null, "actual playable actor instantiated")
	if not actor:
		finish()
		return
	print("PERSONAL actor=", actor.get_path(), " spawn=", actor.global_position)
	identity_tests()
	animation_tests()
	camera_tests()
	var world_point := Vector2(590, 358)
	gestures(world_point)
	guide_tests()
	finish()

func identity_tests() -> void:
	var names: Array[String] = []
	var meshes := 0
	var other: Array[String] = []
	for n in room.find_children("*", "", true, false):
		var ident := String(n.name).to_lower().replace("_","").replace("-","").replace(" ","")
		names.append(ident)
		for disallowed in ["bluebell","buttercream","lambplush","mouseplush","kuromi","mymelodyfriend"]:
			if disallowed in ident:
				other.append(str(n.get_path()))
		if n is MeshInstance3D and actor.is_ancestor_of(n):
			if n.mesh != null and n.is_visible_in_tree():
				meshes += 1
	print("PERSONAL room_nodes=", names.size(), " visible_actor_meshes=", meshes)
	ck("mymelody" in "".join(names), "My Melody identified in actual scene graph")
	ck(meshes == 119, "all 119 distinct visible V4 character mesh instances are loaded")
	var fig := actor.find_child("My_Melody", true, false)
	ck(fig != null, "exact V4 actor root found beneath controller")
	var local_instances := 0
	for n in room.find_children("*","Node3D",true,false):
		if n.scene_file_path == "res://assets/local/my_melody.glb":
			local_instances += 1
	ck(local_instances == 1, "exactly one actual isolated character scene instance")
	ck(other.is_empty(), "no second plush character names in room: " + str(other))
	var text_parts: Array[String] = []
	for n in hud.find_children("*", "", true, false):
		if n is BaseButton and "text" in n: text_parts.append(n.text)
		elif n is Label: text_parts.append(n.text)
		if n is Control: text_parts.append(n.tooltip_text)
	var copy := " ".join(text_parts).to_lower()
	ck("bluebell" not in copy and "buttercream" not in copy, "retired cast absent in HUD labels")
	ck("melody" in copy, "HUD identifies Melody")

func animation_tests() -> void:
	var head := actor.find_child("Head",true,false) as Node3D
	var left := actor.find_child("Ear_L",true,false) as Node3D
	var right := actor.find_child("Ear_R",true,false) as Node3D
	var eye := actor.find_child("Eye_L",true,false) as Node3D
	ck(head != null and left != null and right != null and eye != null,"named sculpt animation pivots exist")
	if not(head and left and right and eye): return
	var rest_head := head.transform
	var rest_ear := left.transform
	var largest := eye.scale.y
	var smallest := largest
	for n in 290:
		advance(1)
		largest = maxf(largest,eye.scale.y)
		smallest = minf(smallest,eye.scale.y)
	ck(not head.transform.is_equal_approx(rest_head) and not left.transform.is_equal_approx(rest_ear), "idle head & ears animate on real V4 pivots")
	ck(smallest < largest*0.25, "embroidered eyes perform a complete timed blink")
	print("PERSONAL blink_min_ratio=",smallest/largest)

func camera_tests() -> void:
	ck(root.get_camera_3d() == rig, "startup sets active camera")
	ck(rig.projection == Camera3D.PROJECTION_ORTHOGONAL, "orthographic world camera")
	ck(close_to(rig.size, 9.2), "dollhouse startup size 9.2")
	var before: String = rig.get("view_name")
	ck(not rig.call("switch_view", "bogus") and rig.get("view_name") == before, "unknown view leaves state alone")
	hud.emit_signal("zoom_requested", 1.0)
	ck(rig.size < 9.2, "HUD emits zoom to real camera")
	rig.call("zoom", 100.0)
	ck(close_to(rig.size, 4.3), "near zoom clamp")
	rig.call("zoom", -100.0)
	ck(close_to(rig.size, 12.0), "far zoom clamp")
	rig.call("zoom", NAN)
	ck(close_to(rig.size, 12.0), "nonfinite zoom ignored")
	rig.call("orbit", Vector2(1e4, 1e4))
	ck(close_to(rig.get("yaw"), 0.14) and close_to(rig.get("tilt"), 0.86), "orbit lower yaw and upper tilt clamps")
	rig.call("orbit", Vector2(-1e4, -1e4))
	ck(close_to(rig.get("yaw"), 1.4) and close_to(rig.get("tilt"), 0.34), "orbit upper yaw and lower tilt clamps")
	rig.call("pan", Vector2(1e6,1e6))
	var pan: Vector3 = rig.get("pan_offset")
	ck(absf(pan.x) <= 2.5 and absf(pan.z) <= 2.5 and pan.y == 0.0 and pan.length() > 2.0, "world pan clamps")
	hud.emit_signal("camera_reset_requested")
	ck(close_to(rig.size,9.2) and rig.get("pan_offset") == Vector3.ZERO and close_to(rig.get("yaw"),0.65), "HUD restores dollhouse framing")
	hud.emit_signal("camera_view_requested", "overhead")
	ck(rig.get("view_name") == "overhead" and close_to(rig.size,10.6), "HUD overhead default size 10.6")
	for p in [Vector3.ZERO, Vector3(1,0,-1), Vector3(-1,0,1)]:
		var hit: Variant = rig.call("ground_point", rig.unproject_position(p))
		ck(hit is Vector3 and hit.distance_to(p) < 0.002, "ground pick round-trip " + str(p))
	hud.emit_signal("camera_view_requested", "dollhouse")
	ck(rig.get("view_name") == "dollhouse" and close_to(rig.size,9.2), "HUD dollhouse restores 9.2")

func gestures(p: Vector2) -> void:
	ck(not game.get("playing"), "default autonomous")
	var play_button := hud.get("_play") as Button
	var button_center := play_button.get_global_rect().get_center()
	touch(0,button_center,true)
	ck(game.get("touches").is_empty(),"touching HUD button does not start world gesture")
	touch(0,button_center,false)
	ck(game.get("playing"), "actual touchscreen HUD press enters guide mode")
	ck(play_button.text == "Let Melody wander","button changes to return-to-autonomy action")
	var spawn := actor.global_position
	touch(0,p,true)
	ck(game.get("touches").has(0), "world receives primary touch")
	drag(0,p,p+Vector2(6,1))
	ck(close_to(rig.get("yaw"),0.65), "small touch drift does not orbit")
	drag(0,p+Vector2(6,1),p+Vector2(65,20))
	ck(not close_to(rig.get("yaw"),0.65), "world drag orbits camera")
	touch(0,p+Vector2(65,20),false)
	ck(game.get("touches").is_empty(), "drag release clears capture")
	advance(40)
	ck(actor.global_position.distance_to(spawn) < 0.02, "drag does not issue walking tap")
	hud.emit_signal("camera_reset_requested")
	touch(1,p,true)
	touch(2,p+Vector2(100,0),true)
	ck(game.get("touches").size()==2, "two-finger capture")
	drag(2,p+Vector2(100,0),p+Vector2(160,0))
	ck(rig.size < 9.1 and rig.get("pan_offset") != Vector3.ZERO, "real pinch zoom and two-finger pan")
	touch(2,p+Vector2(160,0),false)
	touch(1,p,false)
	advance(40)
	ck(actor.global_position.distance_to(spawn) < 0.02 and game.get("touches").is_empty(), "pinch release not a walking tap")
	hud.emit_signal("camera_reset_requested")
	touch(0,p,true)
	touch(0,p,false,true)
	advance(40)
	ck(actor.global_position.distance_to(spawn) < 0.02 and game.get("touches").is_empty(), "OS cancel cannot commit walk")
	touch(0,p,true)
	game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	ck(game.get("touches").is_empty() and game.get("touch_start").is_empty(), "focus interruption drops touches")
	touch(0,p,false)
	advance(40)
	ck(actor.global_position.distance_to(spawn)<0.02, "release after losing focus cannot commit walk")

func guide_tests() -> void:
	var spawn := actor.global_position
	advance(1400)
	ck(actor.global_position.distance_to(spawn) < 0.025, "guided actor stays put without input")
	# Pick a visibly reachable ground position, using the actual camera and GUI dispatch.
	ck(not room.call("set_character_target", Vector3(-2.25,0,0)), "bed footprint rejects walking")
	ck(not room.call("set_character_target", Vector3(50,0,50)), "outside-room target rejected")
	ck(not room.call("set_character_target", Vector3(NAN,0,1)), "nonfinite target rejected")
	var reached := false
	for target: Vector3 in [Vector3(0,0,1.15), Vector3(1.4,0,1.3), Vector3(-0.7,0,1.45)]:
		if Vector2(target.x-spawn.x, target.z-spawn.z).length() < 0.45: continue
		var point := rig.unproject_position(target)
		touch(0,point,true)
		touch(0,point,false)
		advance(240)
		var pos := actor.global_position
		if Vector2(pos.x-target.x,pos.z-target.z).length()<0.35 and pos.distance_to(spawn)>0.4:
			reached = true
			print("PERSONAL floor_walk=", spawn, " -> ", pos, " requested=", target)
			break
	ck(reached, "guide tap physically moves Melody to a picked world point")
	hud.emit_signal("play_toggle_requested")
	ck(not game.get("playing"), "HUD returns to autonomous mode")
	var idle_origin := actor.global_position
	var max_displacement := 0.0
	for i in 48:
		advance(60)
		max_displacement=maxf(max_displacement,actor.global_position.distance_to(idle_origin))
	print("PERSONAL autonomous_excursion=", max_displacement)
	ck(max_displacement>0.30, "unguided Melody independently moves after idle")
