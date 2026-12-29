extends SceneTree
## Actual scene and signal integration; no physical device claim.
var checks := 0
var failed := 0
func _initialize():
	call_deferred("_run")
func ck(ok:bool, note:String):
	checks+=1
	if not ok:
		failed+=1
		printerr("PHASE1 FAIL: ",note)
func _run():
	root.size=Vector2i(1280,720)
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	ck(game.get("world_save")!=null,"new multi-world storage wired")
	ck(game.get("placement")!=null and game.placement.has_method("add_item"),"sandbox placement wired")
	ck(game.get("room_style")!=null,"room styles wired")
	if failed>0:
		_finish()
		return
	var hud=game.hud
	var room=game.room
	var first=game.world_save.get_active_id()
	ck(not first.is_empty(),"default persisted world")
	hud.emit_signal("world_requested","new_blank","","My blank bedroom")
	var blank=game.world_save.get_active_id()
	ck(blank!=first and not blank.is_empty(),"new blank slot independent")
	ck(room.get_template()=="blank","world switches to blank shell")
	ck(room.get_placement_blocks().is_empty(),"blank floor available")
	hud.emit_signal("edit_mode_requested")
	ck(game.editing,"edit mode")
	hud.emit_signal("catalog_item_requested","ribbon_stool")
	ck(game.get("pending_catalog")=="ribbon_stool","catalog arm")
	var spot=Vector3(-2.0,room.FLOOR_Y,0)
	game._tap(game.rig.unproject_position(spot))
	ck(game.placement.get_layout().size()==1,"actual catalog placement via world tap")
	var original=game.placement.get_layout().duplicate(true)
	hud.emit_signal("edit_action_requested","rotate")
	ck(game.placement.get_layout()[0].yaw!=original[0].yaw,"rotate action changes world")
	hud.emit_signal("edit_action_requested","undo")
	ck(game.placement.get_layout()==original,"undo actual layout")
	hud.emit_signal("edit_action_requested","redo")
	ck(game.placement.get_layout()[0].yaw!=original[0].yaw,"redo actual layout")
	hud.emit_signal("edit_action_requested","color_next")
	ck(game.placement.get_layout()[0].variant!=original[0].variant,"material variant")
	hud.emit_signal("style_requested","clay")
	ck(game.placement.get_style()=="clay" and game.room_style.get_style()=="clay","real clay room/catalog style")
	hud.emit_signal("favorite_toggled","ribbon_stool")
	ck("ribbon_stool" in game.favorites,"favorite stored")
	hud.emit_signal("edit_action_requested","done")
	ck(not game.editing,"finish editing")
	hud.emit_signal("save_requested")
	var saved=game.world_save.load_world(blank)
	ck(saved.layout.size()==1 and saved.style=="clay" and saved.favorites.has("ribbon_stool"),"save actual edited layout and style")
	hud.emit_signal("world_requested","select",first,"")
	ck(game.world_save.get_active_id()==first and room.get_template()=="furnished","switch to independent furnished world")
	ck(game.placement.get_layout().is_empty(),"no item leak across worlds")
	hud.emit_signal("world_requested","select",blank,"")
	ck(game.placement.get_layout()==saved.layout and room.get_template()=="blank","exact edited world reopens")
	hud.emit_signal("world_requested","rename",blank,"Strawberry hideaway")
	var seen=false
	for w in game.world_save.list_worlds():
		if w.id==blank and w.name=="Strawberry hideaway":seen=true
	ck(seen,"rename persisted")
	game.free()
	await process_frame
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	ck(game.world_save.get_active_id()==blank and game.placement.get_layout()==saved.layout,"fresh scene reopens active saved layout")
	ck(game.room.get_template()=="blank" and game.room_style.get_style()=="clay","template and style persist")
	var meshes=0
	var tris=0
	var hero=game.room.get_character()
	for m in hero.find_children("*","MeshInstance3D",true,false):
		if m.mesh:
			meshes+=1
			for i in m.mesh.get_surface_count():
				var a=m.mesh.surface_get_arrays(i)
				tris+=int(a[Mesh.ARRAY_INDEX].size()/3.0) if a[Mesh.ARRAY_INDEX] else int(a[Mesh.ARRAY_VERTEX].size()/3.0)
	ck(meshes==119 and tris==142214,"exact full-detail Melody")
	game.free()
	_finish()
func _finish():
	print("PHASE1_INTEGRATION checks=%d failed=%d"%[checks,failed])
	quit(1 if failed else 0)
