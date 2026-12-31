extends SceneTree
const H=preload("res://core/cottage.gd")
func _initialize():run.call_deferred()
func press(button):
	for down in [true,false]:
		var tap=InputEventScreenTouch.new()
		tap.index=0
		tap.position=button.get_global_rect().get_center()
		tap.pressed=down
		root.push_input(tap,true)

func run():
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	assert(game.options.preset=="balanced")
	game._set_view("house")
	assert(game.hud._phase1._template=="cottage")
	game.hud.close_menu()
	game._world_requested("new_cottage","","Orchard")
	game._apply_options({"preset":"ultra"})
	assert(game._save_room(false))
	assert(game.world_save.load_world(game.world_save.get_active_id()).settings.scale==1.5)
	game._apply_options({"preset":"high","msaa":true})
	var ok=game._save_room(false)
	assert(ok,game.world_save.last_status)
	assert(game.world_save.load_world(game.world_save.get_active_id()).settings.msaa)
	game._set_view("house")
	await process_frame
	var view=game.house_view
	assert(view.shells.size()==8 and view.camera.current and not game.room.visible)
	var buttons=view.panel.buttons
	for i in 8:
		for j in i:assert(not view.bounds[i].intersects(view.bounds[j]))
		var shell=view.shells[i]
		assert(shell.walls.size()==4 and shell.doors.size()>=1)
		assert(shell.has_node("Item_starter_0"))
		if shell.roof:assert(not shell.roof.visible)
	press(buttons.all)
	assert(view.modes.roof==1)
	for s in view.shells:
		if s.roof:assert(s.roof.visible and s.roof.get_child(0).material_override.albedo_color.a<.5)
	press(buttons.all)
	assert(view.shells[0].roof.get_child(0).material_override.albedo_color.a==1.)
	press(buttons.all)
	assert(not view.shells[0].roof.visible)
	press(buttons.outside)
	for s in view.shells:
		for wall in s.walls:assert(wall.visible)
	press(buttons.reset)
	press(buttons.next)
	assert(view.selected==1)
	for i in 4:
		var wall=view.shells[1].walls[i]
		var other=view.shells[0].walls[i]
		var initial=other.visible
		for j in 3:
			press(buttons[str(i)])
			assert(other.visible==initial)
			assert(wall.visible==(view.modes[1][i]!=0))
	press(buttons.reset)
	press(buttons["1"])
	assert(view.shells[1].walls[1].visible and not view.shells[0].walls[1].visible)
	press(buttons.fly)
	assert(view.flying and view.panel.stick.visible)
	press(buttons.fit)
	assert(not view.flying)
	press(buttons.enter)
	await process_frame
	assert(not game.house_view and game.cottage.active==1 and game.room.visible)
	assert(game.shell.visibility_modes[1]==1 and game.shell.walls[1].visible)
	game._set_edit(true)
	game._show_cottage()
	var plan=game.cottage_panel.plan.duplicate(true)
	plan.rooms[1].extension=3
	plan.rooms[1].rotation=1
	game._commit_plan(plan,1)
	game._open_house()
	var mixed=game.house_view
	assert(mixed.bounds[1].size.is_equal_approx(Vector2(8.16,10.)))
	for i in 8:
		for j in i:assert(not mixed.bounds[i].intersects(mixed.bounds[j]))
	game._close_house(-1)
	assert(game.cottage_panel.visible and game.editing)
	game.free()
	print("WHOLE HOUSE PASS")
	quit()
