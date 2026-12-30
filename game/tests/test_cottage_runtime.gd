extends SceneTree
## Run with a disposable user data directory and authorized local game resources.
const H=preload("res://core/cottage.gd")
func _initialize():run.call_deferred()
func run():
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game._world_requested("new_cottage","","Rose cottage")
	assert(game.cottage.rooms.size()==8)
	game._set_edit(true)
	game._show_cottage()
	await process_frame
	for i in range(1,8):
		game._commit_plan(game.cottage_panel.plan,i)
		assert(game.cottage.active==i,game.cottage_panel.hint.text)
		assert(game.placement.get_layout().size()==5)
		await process_frame
	game._commit_plan(game.cottage_panel.plan,1)
	var p=game.placement
	assert(p.select("starter_1"))
	assert(p.toggle_state())
	var rows=p.get_layout()
	var cup=rows[0].duplicate(true)
	cup.merge({"id":"cup","catalog":"home_teacup_0","x":0,"z":-1},true)
	rows.append(cup)
	assert(p.replace_layout(rows))
	game._inventory("starter_1","cup",false)
	assert(p.get_layout().size()==5)
	assert(game._load_room(false))
	var stored=game.cottage.rooms[1].storage.starter_1
	assert(stored.size()==1)
	game._inventory("starter_1",stored[0].id,true)
	assert(p.get_layout().size()==6)
	assert(game.cottage.rooms[1].storage.is_empty())
	print("COTTAGE RUNTIME PASS")
	game.queue_free()
	await process_frame
	quit()
