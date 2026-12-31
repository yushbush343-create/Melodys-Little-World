extends SceneTree
const H=preload("res://core/cottage.gd")
func _initialize():run.call_deferred()

func finger(id:int,pos:Vector2,pressed:bool):
	var event=InputEventScreenTouch.new()
	event.index=id
	event.position=pos
	event.pressed=pressed
	root.push_input(event,true)

func run():
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game._world_requested("new_cottage","","Travel")
	assert(game.house_view and game.house_view.showing_exterior)
	game._close_house(-1)
	var house=game.cottage.duplicate(true)
	house.rooms[0].extension=3
	assert(H.valid(house))
	game._commit_plan(house,0)
	assert(game.placement.footprint.size.is_equal_approx(Vector2(10,8.16)))
	assert(game.room.walk_size==Vector2i(49,39))
	var edge=game.room.walk_origin
	assert(game.room._slide(edge,Vector2(-1,-1))==edge)
	assert(game.room._slide(Vector2(4.2,3.3),Vector2(.1,0)).is_equal_approx(Vector2(4.3,3.3)))
	game.cottage_panel.hide()
	game._set_edit(false)
	var cam=game.rig
	cam.set_reduced_motion(true)
	game._set_view("free")
	var stick=game.hud.stick
	assert(stick.is_visible_in_tree())
	var actor=game.room.get_character()
	var start=actor.position
	var eye=cam.position
	cam.travel(Vector2.UP,.1)
	assert(cam.position.z<eye.z and actor.position==start)
	cam.zoom(1.)
	assert(cam.position.y>eye.y)
	cam.orbit(Vector2(430,-125))
	var forward=cam.travel(Vector2.UP,.1)
	assert(Vector2(-cam.basis.z.x,-cam.basis.z.z).normalized().is_equal_approx(forward))
	game._set_view("first")
	await process_frame
	var point=stick.get_global_transform_with_canvas()*(stick.size*Vector2(.5,.15))
	finger(3,point,true)
	assert(stick.direction.y<-.9)
	var center=root.get_visible_rect().size*.5
	finger(4,center,true)
	var drag=InputEventScreenDrag.new()
	drag.index=4
	drag.position=center+Vector2(85,0)
	drag.relative=Vector2(85,0)
	var before=cam.basis
	root.push_input(drag,true)
	assert(not cam.basis.is_equal_approx(before) and stick.direction.y<-.9)
	finger(4,drag.position,false)
	game._process(.05)
	game.room._process(.05)
	assert(actor.position.distance_to(start)>.001)
	finger(3,point,false)
	assert(stick.direction==Vector2.ZERO)
	game._process(.05)
	assert(game.room.steering==Vector2.ZERO)
	game._set_view("dollhouse")
	assert(not stick.visible)
	game.free()
	print("TRAVEL PASS")
	quit()
