extends SceneTree
## Actual scene; test low-level background interruptions vs explicit travel.
const H:=preload("res://core/cottage.gd")
const W:=preload("res://core/world_save.gd")
var main:Node
var sheet:Node
var checks:=0
var failed:=0
func _initialize()->void:run.call_deferred()
func ck(ok:bool,title:String)->void:
	checks+=1
	if not ok:
		failed+=1
		printerr("OWNERSHIP_FAIL ",title)
func frames(n:int=4)->void:
	for i in n:await process_frame
func staged()->bool:
	var b=sheet.get_node_or_null("Stage")
	if not sheet.visible or sheet.page!="studio" or not is_instance_valid(b):return false
	var hero:Node3D=main.room.get_character()
	var anchor:Vector3=main.room.to_local(b.stage.global_position)
	var at:Vector3=hero.position
	return main.room.perched()=="pose_"+b.pose_id and Vector2(at.x-anchor.x,at.z-anchor.z).length()<.15 and root.get_camera_3d()==b.cam
func normal()->bool:
	var at:Vector3=main.room.get_character().position
	return (not sheet.visible or sheet.page!="studio") and not sheet.has_node("Stage") and Vector2(at.x,at.z).length()<14. and root.get_camera_3d()==main.rig
func fresh_studio(count_fixture:=true)->void:
	if sheet.visible:sheet.close()
	await frames()
	sheet.open("studio")
	await frames()
	if count_fixture:ck(staged(),"real photo stage initially owns pose and current camera")
	elif not staged():printerr("Could not recover the red fixture for the next independent action")
func run()->void:
	var data:=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not data.begins_with("/tmp/") or DirAccess.dir_exists_absolute("user://worlds"):
		printerr("Use fresh disposable XDG_DATA_HOME");quit(2);return
	main=load("res://main.tscn").instantiate()
	root.add_child(main)
	await frames(8)
	sheet=main.hud.play_sheet
	var id:String=main.world_save.create_house("Ownership fixture",H.complete())
	ck(not id.is_empty() and main._switch_world(id),"actual multi-room home")
	await frames(6)
	await fresh_studio()
	ck(main.hud.is_menu_open() and not main.hud._sheet.visible,"ordinary world HUD is hidden while photo stage open")
	var t:=InputEventScreenTouch.new()
	t.index=0;t.position=Vector2(500,350);t.pressed=true
	main._input(t);main._unhandled_input(t)
	t.pressed=false;main._input(t);main._unhandled_input(t)
	await frames()
	ck(staged() and main.touches.is_empty(),"ordinary world touch cannot disturb photo stage")
	var b=sheet.get_node("Stage")
	b.strike("bigheart")
	await frames()
	ck(staged(),"normal pose swap keeps same photo stage and camera")
	ck(not main.room.play_emote("not_a_real_emote") and staged(),"invalid emote cannot disturb stage")
	# These can arrive through delayed gameplay callbacks and must not move
	# the actor away from the current shot, however they are invoked.
	var accepted:bool=main.room.play_emote("wave")
	await frames()
	ck(not accepted and staged(),"external ordinary wave ignored while photo pose owns actor")
	if not staged():await fresh_studio(false)
	accepted=main.room.busy("upright",2.)
	await frames()
	ck(not accepted and staged(),"ordinary busy pose ignored by photo owner")
	if not staged():await fresh_studio(false)
	accepted=main.room.request_jump()
	await frames()
	ck(not accepted and staged(),"ordinary jump ignored by photo owner")
	if not staged():await fresh_studio(false)
	accepted=main.room.request_cozy_action("greet")
	await frames()
	ck(not accepted and staged(),"ordinary cozy action ignored by photo owner")
	if not staged():await fresh_studio(false)
	var home:Vector3=main.room.to_global(Vector3.ZERO)
	accepted=main.room.request_cozy_near(home,Vector2(.1,.1),0.,"tea")
	await frames(5)
	ck(not accepted and staged(),"delayed cozy-near route cannot interrupt the photo shot")
	if not staged():await fresh_studio(false)
	accepted=main.room.set_character_target(home)
	await frames(8)
	ck(not accepted and staged(),"ordinary guided walk ignored by photo owner")
	if not staged():await fresh_studio(false)
	accepted=main.room.approach(home,Vector2(.1,.1),0.,Callable())
	await frames(8)
	ck(not accepted and staged(),"delayed furniture approach ignored by photo owner")
	if not staged():await fresh_studio(false)
	main.room.steer(Vector2(.5,0))
	await frames(8)
	ck(staged(),"outside steering cannot pull actor from shot")
	main.room.steer(Vector2.ZERO)
	if not staged():await fresh_studio(false)
	main.room.perch(home,0.,"work")
	await frames()
	ck(staged(),"external seat callback cannot replace current photo pose")
	if not staged():await fresh_studio(false)
	var rocker:=Node3D.new()
	main.room.add_child(rocker)
	var pose_before:Transform3D=main.room._perch_transform()
	main.room.rock_with(rocker)
	ck(staged() and not main.room._perch.has("rocker") and main.room._perch_transform().is_equal_approx(pose_before),"delayed rocker cannot steal photo pose or change her support transform")
	if main.room._perch.has("rocker"):main.room.unperch()
	rocker.queue_free()
	if not staged():await fresh_studio(false)
	sheet.close()
	await frames()
	ck(normal(),"ordinary back restores the camera and room position")
	ck(main.room.play_emote("wave"),"normal direct emote still works after exiting")
	await frames(3)
	ck(main.room.get_character_performance().emote=="wave","normal requested emote survives")
	main.room._cancel_performance()
	main.room.set_playing(false)
	main.room.set_autonomy_options({"emotes":true})
	main.room._auto_emote_timer=.001
	await frames(3)
	ck(main.room._auto_emote and not main.room.get_character_performance().emote.is_empty(),"normal autonomous emote works after photo ownership ends")
	main.room.set_autonomy_options({})
	main.room._cancel_performance()
	await fresh_studio()
	var before_mood:String=main.room.get_character_performance().mood
	var photo_mood:="happy" if before_mood!="happy" else "neutral"
	ck(main.room.set_character_mood(photo_mood) and staged(),"photo face can be chosen without leaving her pose")
	ck(main._save_room(false) and main.world_save.load_world(id).get("mood","neutral")==before_mood and staged(),"ordinary save excludes temporary photo face without closing the shot")
	ck(main.go_to_room(1),"explicit room travel succeeds")
	await frames(8)
	ck(main.cottage.active==1 and normal(),"room travel closes ownership before moving and restores gameplay camera")
	ck(main.room.get_character_performance().mood==before_mood,"room navigation restores the everyday face before state snapshots")
	await fresh_studio()
	var invalid:Dictionary=main._capture_state().duplicate(true)
	var row:Dictionary=H.furnished("Garden",0,0).layout[0].duplicate(true)
	row.catalog="not_a_real_catalog_row"
	invalid.layout=[row]
	ck(not main._apply_world_data(invalid),"invalid explicit room candidate rejected")
	await frames(8)
	ck(normal(),"failed world apply cannot restore remote photo transform")
	await fresh_studio()
	main.room.unperch()
	await frames()
	ck(normal(),"explicit lost perch closes exact owning sheet and camera")
	await fresh_studio()
	ck(main.play.town.visit("boutique"),"explicit town travel succeeds")
	await frames(15)
	ck(not sheet.visible and not sheet.has_node("Stage") and root.get_camera_3d()==main.rig,"town travel relinquishes photo stage")
	main.play.town.leave()
	await frames()
	ck(normal(),"return from town remains in room")
	print("STUDIO_OWNERSHIP_RESULT checks=",checks," failed=",failed)
	quit(1 if failed else 0)
