extends SceneTree
const House=preload("res://core/cottage.gd")
func _initialize():run.call_deferred()
func run():
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game._world_requested("new_blank","","Map editor")
	game._set_edit(true)
	game._edit_action("cottage")
	var panel=game.cottage_panel
	assert(panel.visible)
	panel.change("add")
	assert(game.cottage.rooms.size()==2)
	var p=game.placement
	assert(p.select("starter_1"))
	assert(p.finish_action("finish",10))
	assert(p.finish_action("mirror"))
	assert(p.finish_action("lock"))
	assert(not p.remove_selected())
	assert(game._save_room(false))
	assert(game._load_room(false))
	assert(p.select("starter_1"))
	var info=p.get_selected_info()
	assert(info.locked and info.mirror and info.finish==10)
	assert(p.finish_action("lock"))
	assert(p.finish_action("reset_finish"))
	assert(p.undo())
	assert(p.redo())
	game._set_edit(true)
	game._show_cottage()
	panel.cycle("floor")
	assert(game.cottage.rooms[1].floor==3)
	panel.change("remove")
	assert(game.cottage.rooms.size()==2)
	panel.change("remove")
	assert(game.cottage.rooms.size()==1)
	panel.hide()
	game.hud.open_phase1("catalog")
	var sheet=game.hud._phase1
	sheet._search="Rose Garden"
	sheet._refresh_catalog()
	assert(sheet._entry_rows.size()>=12)
	for i in 8:await process_frame
	assert(sheet._icons.keys().any(func(k):return k.begins_with("home_")))
	print("EDITOR PASS")
	game.queue_free()
	await process_frame
	quit()
