extends SceneTree
const Main=preload("res://core/main.gd")
const Collection=preload("res://scene/character_collection.gd")
const Motion=preload("res://scene/character_motion.gd")
var checks:=0
var failures:Array[String]=[]
func ck(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures.append(label)
		printerr("FAIL: ",label)
func _initialize()->void:call_deferred("_run")
func frames(room:Node3D,count:int)->void:
	for i in range(count):room._process(1.0/60.)
func _run()->void:
	var main:=Main.new()
	root.add_child(main)
	await process_frame
	main.room.set_process(false)
	ck(main.room.get_character_performance().idle=="upright","fresh native game standing default")
	ck(main.room.get_character_model().get_parent_node_3d().position.y>.07,"fresh native game visibly raised standing pose")
	main._world_requested("new_blank","","Character studio integration QA")
	main._set_play(true)
	var actor:Node3D=main.room.get_character()
	var model:Node3D=main.room.get_character_model()
	var hero_ids:Array=[]
	for mesh:Node in model.find_children("*","MeshInstance3D",true,false):
		hero_ids.append(mesh.get_instance_id())
	ck(hero_ids.size()==119,"original geometry initialized once")
	for look:Dictionary in Collection.get_presets():
		main.hud.emit_signal("character_model_requested",look.id)
		ck(main.room.get_character_design().get("model","original")==look.id,"HUD actual design "+look.id)
		ck(main.room.get_character_performance().idle=="upright","each chosen model starts standing "+look.id)
		var meshes:Array=model.find_children("*","MeshInstance3D",true,false)
		var tris:=0
		for mesh:MeshInstance3D in meshes:
			if mesh.get_instance_id() in hero_ids:
				for index in range(mesh.mesh.get_surface_count()):tris+=mesh.mesh.surface_get_array_index_len(index)/3
		ck(tris==142214,"all original hero triangles survive "+look.id)
	main.hud.emit_signal("character_model_requested","original")
	ck(main.room.get_character_design().is_empty(),"original state canonical empty")
	main.hud.emit_signal("character_model_requested","sugar_cloud")
	main.hud.emit_signal("character_shape_requested","ear_length",.90)
	ck(is_equal_approx(float(main.room.get_character_design().get("shapes",{}).get("ear_length",0.)),.90),"actual saved shape")
	var before:Dictionary=main.room.get_character_design()
	main.hud.emit_signal("character_shape_requested","fake",9.0)
	ck(main.room.get_character_design()==before,"invalid shape keeps previous design")
	main.hud.emit_signal("character_shapes_reset_requested")
	ck(main.room.get_character_design().get("model","")=="sugar_cloud" and main.room.get_character_design().get("shapes",{}).is_empty(),"shape reset preserves named look")
	main.hud.emit_signal("character_idle_requested","ear_twitch")
	main.hud.emit_signal("character_mood_requested","happy")
	main.hud.emit_signal("character_locomotion_requested","run")
	var perf:Dictionary=main.room.get_character_performance()
	ck(perf.idle=="ear_twitch" and perf.mood=="happy" and perf.locomotion=="run","idle mood pace signals update live")
	main.hud.emit_signal("character_emote_requested","wave")
	ck(main.room.get_character_performance().emote=="wave","actual emote signal starts clip")
	frames(main.room,10)
	main.hud.emit_signal("character_emote_stop_requested")
	frames(main.room,45)
	ck(main.room.get_character_performance().emote.is_empty(),"stop releases real motion")
	main.hud.emit_signal("character_jump_requested")
	ck(main.room.get_character_performance().jumping,"jump control actual")
	var actor_pos:=actor.position
	frames(main.room,16)
	ck(model.get_parent_node_3d().position.y>.02,"jump has raised visual, not nav")
	ck(actor.position.is_equal_approx(actor_pos),"jump does not change collision root")
	frames(main.room,60)
	ck(not main.room.get_character_performance().jumping,"jump returns to resting")
	# Guide movement through actual room constraint and compare pace over time.
	main.room.reset_character_for_world()
	var target:=Vector3(2.7,0,1.55)
	main.room.set_locomotion("walk")
	ck(main.room.set_character_target(target),"walk route accepted")
	frames(main.room,45)
	var walk_distance:=actor.position.distance_to(Vector3(.77,.045,.67))
	main.room.reset_character_for_world()
	main.room.set_locomotion("run")
	ck(main.room.set_character_target(target),"run route accepted")
	frames(main.room,45)
	ck(actor.position.distance_to(Vector3(.77,.045,.67))>walk_distance+.1,"running travels measurably farther")
	frames(main.room,180)
	ck(actor.position.distance_to(Vector3(2.7,.045,1.55))<.04,"run arrives at collision-safe destination")
	# The presentation switches current camera, not the actor resource.
	main._character_studio_changed(true)
	ck(main.get_viewport().get_camera_3d()==main._portrait,"actual portrait camera current")
	ck(main._portrait_stage.visible and main._portrait.cull_mask==6,"single real figure and isolated fitting stage")
	ck(main._portrait_lights.size()==3 and main._portrait_lights.all(func(l):return l.visible),"studio key/fill/rim live")
	var previous_options:Dictionary=main.options.duplicate(true)
	var battery:=previous_options.duplicate(true)
	battery.preset="battery"
	main._apply_options(battery,false)
	ck(main._portrait_lights.filter(func(l):return l.visible).size()==1,"battery fitting uses only key")
	battery.lighting=false
	main._apply_options(battery,false)
	ck(main._portrait_lights.filter(func(l):return l.visible).is_empty(),"lighting setting respected in fitted preview")
	main._apply_options(previous_options,false)
	main._character_studio_changed(false)
	ck(main.get_viewport().get_camera_3d()==main.rig,"game camera restored")
	ck(not main._portrait_stage.visible and main._portrait_lights.filter(func(l):return l.visible).is_empty(),"preview lights and stage cannot leak into room")
	main.hud.emit_signal("character_shape_requested","ear_curve",.12)
	ck(main._save_room(false),"save real named studio world")
	var saved:Dictionary=main._capture_state()
	main.hud.emit_signal("character_model_requested","original")
	main.hud.emit_signal("character_idle_requested","seated")
	main.hud.emit_signal("character_mood_requested","neutral")
	main.hud.emit_signal("character_locomotion_requested","walk")
	ck(main._apply_world_data(saved),"restore captured real saved state")
	ck(main._capture_state()==saved,"exact persistent design + animation preferences")
	var broken:=saved.duplicate(true)
	broken["character_design"]={"model":"bogus"}
	ck(not main._apply_world_data(broken),"reject malformed direct candidate")
	ck(main._capture_state()==saved,"malformed candidate preserves previous state")
	# Direct real HUD controls, no fitting camera or forced POV.
	main._set_play(true)
	ck(main.hud._animate_button.visible and main.hud._wave_button.visible and main.hud._jump_button.visible,"guided direct animation buttons visible")
	main.hud._animate_button.pressed.emit()
	ck(main.hud._phase2._gameplay_active and not main.hud._phase2._studio_active and main.get_viewport().get_camera_3d()==main.rig,"gameplay animation menu preserves room camera")
	main.hud.close_menu()
	main.hud._wave_button.pressed.emit()
	ck(main.room.get_character_performance().emote=="wave" and main.playing,"quick wave plays during real guided gameplay")
	main.room.stop_emote()
	frames(main.room,50)
	# Independently randomized autonomous options remain saved switches, not
	# changes to the player's explicit animation preferences.
	main.hud.emit_signal("character_idle_requested","upright")
	main.hud.emit_signal("character_locomotion_requested","walk")
	for kind in ["idle","emotes","movement"]:
		main.hud.emit_signal("character_autonomy_requested",kind,true)
	ck(main.room.get_autonomy_options()=={"idle":true,"emotes":true,"movement":true},"three random options enabled")
	main.room._auto_rng.seed=12345
	main.room._auto_idle_timer=0.
	main.room._auto_emote_timer=0.
	frames(main.room,5)
	ck(main.room.get_character_performance().active_idle=="upright" and main.room.get_character_performance().emote.is_empty(),"guided control never starts automatic clips")
	main._set_play(false)
	ck(main.hud._animate_button.visible and not main.hud._wave_button.visible,"menu available in autonomous mode; guided shortcuts hidden")
	main.room._auto_idle_timer=0.
	main.room._auto_emote_timer=20.
	frames(main.room,1)
	var perf_auto:Dictionary=main.room.get_character_performance()
	ck(perf_auto.active_idle!="upright" and Motion.is_valid_idle(perf_auto.active_idle) and perf_auto.idle=="upright","autonomous random idle distinct from saved manual preference")
	main.room._auto_emote_timer=0.
	frames(main.room,1)
	ck(Motion.is_valid_emote(main.room.get_character_performance().emote) and main.room._auto_emote,"autonomous random emote is real")
	main.room.stop_emote()
	frames(main.room,30)
	main.room._auto_emote_timer=20.
	main.room._idle_clock=main.room.IDLE_SECONDS+.1
	frames(main.room,1)
	var auto_gait:Dictionary=main.room.get_character_performance()
	ck(auto_gait.active_locomotion!="walk" and Motion.is_valid_locomotion(auto_gait.active_locomotion) and auto_gait.locomotion=="walk","autonomous random travel chooses actual differing gait")
	main._set_play(true)
	ck(main.room.get_character_performance().active_locomotion=="walk" and main.room.get_character_performance().active_idle=="upright","manual control restores chosen gait/idle")
	var auto_state:Dictionary=main._capture_state()
	ck(auto_state.get("autonomy",{})=={"idle":true,"emotes":true,"movement":true} and not auto_state.has("idle") and not auto_state.has("locomotion"),"saved random switches and sparse manual defaults")
	ck(main._save_room(false),"autonomous settings persisted")
	main.hud.emit_signal("character_autonomy_requested","emotes",false)
	ck(not main.room.get_autonomy_options().has("emotes"),"individual automatic emotes toggle off")
	ck(main._apply_world_data(auto_state) and main.room.get_autonomy_options().size()==3,"actual world reopen restores random settings")
	var opts:Dictionary=main.options.duplicate(true)
	opts.reduced_motion=true
	main._apply_options(opts,false)
	ck(not main.room.request_jump(),"reduced motion respects optional jump")
	ck(main.room.get_character_performance().idle=="upright","reduced motion preserves starting pose selection")
	print("QA22_CHARACTER_STUDIO_MAIN checks=%d failed=%d"%[checks,failures.size()])
	main.queue_free()
	quit(0 if failures.is_empty() else 1)
