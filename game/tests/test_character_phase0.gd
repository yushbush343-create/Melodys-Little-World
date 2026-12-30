extends SceneTree
# Offline isolated real imported room + original hero; no other project scripts.
var failures: Array[String] = []
var checks := 0
var room: Node3D
var actor: Node3D
var pulses := 0
func _initialize() -> void: call_deferred("_run")
func ck(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures.append(label)
		printerr("CHARACTER FAIL: ",label)
func frame(count := 1) -> void:
	for i in count:
		room.call("_process",1.0/60.0)
func _run() -> void:
	room = load("res://scene/room.gd").new()
	root.add_child(room)
	room.set_process(false)
	actor = room.call("get_character")
	room.call("set_playing",true)
	room.call("set_character_idle","seated")
	room.connect("petted",func(): pulses+=1)
	var original := actor.global_position
	var head := actor.find_child("Head",true,false) as Node3D
	var eye := actor.find_child("Eye_L",true,false) as Node3D
	var foot := actor.find_child("Foot_L",true,false) as Node3D
	var visual := actor.find_child("PlushMotion",true,false) as Node3D
	var arms := actor.find_children("Arm_*","Node3D",true,false)
	var full_meshes := 0
	var tris := 0
	for part in actor.find_children("*","MeshInstance3D",true,false):
		if part.mesh:
			full_meshes+=1
			for surf in range(part.mesh.get_surface_count()):
				tris+=int(part.mesh.surface_get_array_index_len(surf)/3.0)
	ck(full_meshes==119 and tris==142214,"exact 119 mesh/142214 triangle character retained")
	var slots := ["hat","bow","bag","neck","wrist_left","wrist_right"]
	for i in slots:
		var anchor: Node3D = room.call("get_wardrobe_anchor",i)
		ck(anchor != null and actor.is_ancestor_of(anchor),"live attached anchor "+i)
	ck(room.call("get_wardrobe_anchor","garbage")==null,"unknown slot rejected")
	var hat: Node3D = room.call("get_wardrobe_anchor","hat")
	var offset_before := hat.global_transform
	var eye_max := eye.scale.y
	var eye_min := eye_max
	for i in 290:
		frame()
		eye_min=minf(eye_min,eye.scale.y)
		eye_max=maxf(eye_max,eye.scale.y)
	ck(eye_min<0.2*eye_max and eye.scale.y>0.85*eye_max,"timed blink closes and reopens original eye")
	ck(not offset_before.is_equal_approx(hat.global_transform),"hat anchor follows live head in idle")
	ck(room.call("get_pose_state")=="seated","seated rest state")
	ck(actor.global_position.distance_to(original)<0.0001,"idle visual motion does not move actor")
	ck(arms.size()>=2,"articulated original arms")
	var foot_rest := foot.position
	ck(room.call("set_character_target",Vector3(2.7,0,1.55)),"guided floor route")
	var bob := 0.0
	var motion := 0.0
	for i in 60:
		frame()
		bob=maxf(bob,visual.position.y)
		motion=maxf(motion,foot.position.distance_to(foot_rest))
	ck(room.call("get_pose_state")=="walking","walking state engaged")
	ck(bob>0.02 and motion>0.02,"walking lifts and moves original visible feet")
	ck(room.call("pet"),"pet during route accepted")
	var stopped := actor.global_position
	ck(not room.call("pet") and pulses==1,"pet debounce")
	for i in 36: frame()
	ck(room.call("get_pose_state")=="petted" and eye.scale.y<eye_max*0.3,"pet leans and closes eyes")
	frame(100)
	ck(room.call("get_pose_state")=="seated","pet returns to seated state")
	ck(actor.global_position.distance_to(stopped)<0.0001,"pet cancels motion without teleport")
	ck(room.call("pet") and pulses==2,"pet can repeat after reaction completes")
	frame(100)
	room.call("set_reduced_motion",true)
	ck(visual.scale.is_equal_approx(Vector3.ONE) and visual.position.y==0.0,"reduce motion removes residual squash")
	ck(room.call("set_character_target",Vector3(0.60,0,1.50)),"navigation enabled under reduce motion")
	frame(120)
	ck(visual.scale.is_equal_approx(Vector3.ONE) and visual.position.y==0.0,"no bounce under reduce motion")
	frame(180)
	ck(actor.global_position.distance_to(Vector3(0.60,0.045,1.50))<0.03,"reduce motion does not change target")
	room.call("set_reduced_motion",false)
	var raw: Array[Rect2] = [Rect2(-0.9,-0.1,0.25,0.35)]
	ck(room.call("set_dynamic_blocks",raw),"valid raw occupancy accepted")
	ck(not room.call("set_character_target",Vector3(-0.4,0,0.3)),"expanded width blocks colliding target")
	raw.clear() # Mutation of caller's array cannot affect room.
	ck(not room.call("set_character_target",Vector3(-0.4,0,0.3)),"input copied")
	var bad: Array[Rect2] = [Rect2(0.50,1.40,0.2,0.2)]
	ck(not room.call("set_dynamic_blocks",bad),"occupied character rejected")
	ck(not room.call("set_character_target",Vector3(-0.4,0,0.3)),"failed occupancy does not disturb previous")
	var bad_number: Array[Rect2] = [Rect2(NAN,1.0,0.3,0.3)]
	ck(not room.call("set_dynamic_blocks",bad_number),"nonfinite occupancy rejected")
	var bad_size: Array[Rect2] = [Rect2(0,0,-1,0.4)]
	ck(not room.call("set_dynamic_blocks",bad_size),"negative footprint rejected")
	ck(room.call("set_dynamic_blocks",raw),"empty occupancy clear")
	ck(room.call("set_character_target",Vector3(-0.4,0,0.3)),"clearing previous blocked point reopens its grid cell")
	ck(room.call("set_character_target",Vector3(2.70,0,0.2)),"new route after occupancy clear")
	frame(10)
	var pos := actor.global_position
	var safely_away: Array[Rect2] = [Rect2(-0.65,0.45,0.1,0.1)]
	ck(room.call("set_dynamic_blocks",safely_away),"changing occupancy succeeds")
	frame(90)
	ck(pos.distance_to(actor.global_position)<0.001,"changed footprint safely stops stale navigation")
	# Move through free region alongside dynamically blocked footprint.
	ck(room.call("set_dynamic_blocks",raw),"clear for detour fixture")
	ck(room.call("set_character_target",Vector3(2.70,0,1.85)),"move to detour start")
	frame(240)
	var obstacle: Array[Rect2] = [Rect2(1.65,1.2,0.1,0.1)]
	ck(room.call("set_dynamic_blocks",obstacle),"test obstacle installed")
	ck(room.call("set_character_target",Vector3(0.15,0,0.5)),"detour route available")
	var safe := true
	for i in 500:
		frame()
		var rect := obstacle[0].grow(room.DYNAMIC_RADIUS)
		var q := Vector2(actor.position.x,actor.position.z)
		safe = safe and not rect.has_point(q)
	ck(safe,"no overlap during detour")
	ck(actor.global_position.distance_to(Vector3(0.15,0.045,0.5))<0.035,"arrived after detour")
	print("CHARACTER_PHASE0 checks=",checks," failed=",failures.size()," exact_triangles=",tris)
	quit(0 if failures.is_empty() else 1)
