extends SceneTree
const RoomScript=preload("res://scene/room.gd")
const CameraScript=preload("res://core/camera_rig.gd")
const Main=preload("res://core/main.gd")
var checks:=0
var failures:Array[String]=[]
func ck(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures.append(label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var parent:=Node3D.new()
	root.add_child(parent)
	var room:=RoomScript.new()
	parent.add_child(room)
	var rig:=CameraScript.new()
	parent.add_child(rig)
	rig.set_follow_actor(room.get_character())
	var actor:=room.get_character()
	var mesh_count:=0
	var original_triangles:=0
	for mesh in room.get_character_model().find_children("*","MeshInstance3D",true,false):
		mesh_count+=1
		ck(mesh.layers==2,"character layer stays independent")
		for surface in mesh.mesh.get_surface_count():
			var arrays:Array=mesh.mesh.surface_get_arrays(surface)
			var ix:Variant=arrays[Mesh.ARRAY_INDEX]
			original_triangles+=int((ix.size() if ix!=null and ix.size()>0 else arrays[Mesh.ARRAY_VERTEX].size())/3)
	ck(mesh_count==119 and original_triangles==142214,"original hero 119 meshes 142214 tris")
	ck(rig.switch_view("first"),"first camera selectable")
	for i in range(30):rig._process(1.0/60.0)
	ck(rig.projection==Camera3D.PROJECTION_PERSPECTIVE and rig.view_name=="first","real perspective first person")
	ck((rig.cull_mask&2)==0,"first person masks only own hero")
	ck(rig.position.distance_to(actor.position+Vector3(0,.93,0))<.2,"stable eye-level position")
	var first_basis:=rig.transform.basis
	rig.orbit(Vector2(85,40))
	ck(not rig.transform.basis.is_equal_approx(first_basis),"drag looks around")
	var fov:=rig.fov
	rig.zoom(2)
	ck(rig.fov<fov,"first zoom changes FOV")
	ck(rig.ground_point(root.get_visible_rect().size*.5) is Vector3,"first person ground ray")
	var controlled_heading:=rig.transform.basis
	var before_yaw:=actor.rotation.y
	actor.rotation.y+=PI
	rig._process(.1)
	ck(rig.transform.basis.is_equal_approx(controlled_heading),"first-person user look stable across actual actor turn")
	actor.rotation.y=before_yaw
	ck(rig.switch_view("third"),"third camera selectable")
	for i in range(45):rig._process(1.0/60.0)
	ck(rig.projection==Camera3D.PROJECTION_PERSPECTIVE and (rig.cull_mask&2)!=0,"third shows original hero")
	ck(rig.position.distance_to(actor.position)>1.1,"third follows from behind, not inside hero")
	var follow:=rig.position
	actor.position+=Vector3(.22,0,.12)
	for i in range(45):rig._process(1.0/60.0)
	ck(rig.position.distance_to(follow)>.12,"third camera tracks actual moving actor")
	# The third-person line shortens before a placed piece instead of clipping it.
	var target:=actor.position+Vector3(0,.77,0)
	var middle:=target.lerp(rig.position,.65)
	var obstacle:=AABB(middle-Vector3(.20,.25,.20),Vector3(.4,.5,.4))
	rig.set_obstacle_boxes([obstacle])
	for i in range(45):rig._process(1.0/60.0)
	ck(not obstacle.grow(.07).has_point(rig.position),"follow camera avoids catalog body")
	ck(rig.position.distance_to(target)<follow.distance_to(target)+.20,"third camera shortens or raises")
	rig.set_obstacle_boxes([])
	ck(rig.position.x>=-3.1 and rig.position.x<=3.1 and rig.position.z>=-2.2 and rig.position.z<=2.2,"third stays inside room")
	ck(rig.switch_view("overhead"),"overhead view retained")
	for i in range(30):rig._process(1.0/60.0)
	ck(rig.projection==Camera3D.PROJECTION_ORTHOGONAL and is_equal_approx(rig.size,10.6),"overhead defaults retained")
	rig.set_reduced_motion(true)
	ck(rig.switch_view("dollhouse") and rig._transition_time==0.0,"reduced motion instant transition")
	ck(not rig.switch_view("invalid"),"invalid view nonmutating")
	room.reset_character_for_world()
	room.set_playing(true)
	ck(room.request_cozy_action("greet"),"optional greet")
	for i in range(60):room._process(1.0/60.0)
	ck(room.get_pose_state()=="greet","greet real live pose")
	for i in range(140):room._process(1.0/60.0)
	ck(room.get_cozy_action().is_empty(),"greet completes")
	ck(room.request_cozy_action("nap"),"optional nap")
	var before:=actor.global_position
	for i in range(160):room._process(1.0/60.0)
	ck(room.get_pose_state()=="nap" and actor.global_position.is_equal_approx(before),"nap is voluntary stationary rest")
	var closed:=false
	for eye in room._eyes:
		if eye.scale.y<room._rest[eye].basis.get_scale().y*.20:closed=true
	ck(closed,"nap actively closes original eye pivots")
	ck(room.pet(),"pet interrupts rest")
	room._process(1.0/60.0)
	ck(room.get_cozy_action().is_empty() and room.get_pose_state()=="petted","pet cancels nap")
	ck(not room.request_cozy_action("invalid"),"invalid action rejected")
	room.set_template("blank")
	room.reset_character_for_world()
	ck(room.request_cozy_near(Vector3(-.9,0,-.65),Vector2(.55,.42),0.0,"nap"),"reachable voluntary furniture-adjacent action")
	var saw_nap:=false
	for i in range(400):
		room._process(1.0/60.0)
		if room.get_pose_state()=="nap":saw_nap=true
	ck(saw_nap,"near-furniture route actually starts nap")
	ck(actor.global_position.distance_to(before)>.2,"actually traveled to cozy spot")
	room.cancel_cozy_action()
	room.set_reduced_motion(true)
	ck(room.request_cozy_action("nap"),"reduced-motion rest")
	for i in range(100):room._process(1.0/60.0)
	ck(room._visual.rotation.length()<.0001,"reduced motion removes added body motion")
	parent.queue_free()
	await process_frame
	# Actual Main/HUD signals select the new views and keep arranging reliable.
	var main:=Main.new()
	root.add_child(main)
	main.hud.emit_signal("camera_view_requested","first")
	ck(main.rig.view_name=="first","native HUD connects first person")
	main.hud.emit_signal("camera_view_requested","third")
	ck(main.rig.view_name=="third","native HUD connects third person")
	main.hud.emit_signal("edit_mode_requested")
	ck(main.editing and main.rig.view_name=="dollhouse","arrange automatically restores dollhouse")
	main.hud.emit_signal("camera_view_requested","first")
	ck(main.rig.view_name=="dollhouse","first person cannot leaked into arrangement")
	main.hud.emit_signal("edit_mode_requested")
	main.hud.emit_signal("cozy_action_requested","nap")
	main.room._process(.1)
	ck(main.room.get_pose_state()=="nap","native HUD connects voluntary nap")
	main.room.cancel_cozy_action()
	main.hud.emit_signal("cozy_action_requested","wander")
	ck(not main.playing,"native HUD restores autonomy")
	main.queue_free()
	await process_frame
	for f in failures:printerr("FAIL: ",f)
	print("CAMERA_COZY_PHASE2_RESULT checks=%d failed=%d"%[checks,failures.size()])
	quit(0 if failures.is_empty() else 1)
