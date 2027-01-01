extends SceneTree
## A standing model, fully dressed, living in the cottage: rooms, views, saves.
const Atelier=preload("res://scene/atelier_actor.gd")
var checks:=0
var failed:=0
func ok(value:bool,what:String)->void:
	checks+=1
	if not value:
		failed+=1
		print("COTTAGE_MODELS FAIL ",what)
func _initialize()->void:run.call_deferred()
func pick(game:Node,id:String)->void:
	game._character_model_requested(id)
	while not game._pending_model.is_empty():await process_frame
func run()->void:
	var game:Node=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game._world_requested("new_cottage","","Models at home")
	game._close_house(-1)
	game._character_model_requested("atelier_21")
	game._open_house()
	for i in 10:await process_frame
	game._close_house(-1)
	while not game._pending_model.is_empty():await process_frame
	ok(game.room.get_atelier()!=null,"a model still loading when the whole house opens arrives after it closes")
	var worn:={}
	for spot in Atelier.SHARED:
		if not Atelier.Designs.TUNE.has(spot):worn[spot]=Atelier.SHARED[spot].keys().back()
	var look:={"model":"atelier_21","shared":worn}
	ok(game._atelier_requested(look),"every kind of piece goes on at once")
	var state:Dictionary=game.room.get_character_design()
	for i in 8:
		game._commit_plan(game.cottage,i)
		await process_frame
		var actor=game.room.get_atelier()
		ok(game.cottage.active==i and actor!=null and game.room.get_character_design()==state,"room %d keeps her outfit"%i)
		var at:Vector3=game.room.get_character().position
		ok(game.room._slide(Vector2(at.x,at.z),Vector2.ZERO)==Vector2(at.x,at.z) and is_finite(at.length()),"room %d stands her inside"%i)
	game.cottage_panel.hide()
	game._set_edit(false)
	for view in ["first","third","free","dollhouse"]:
		game._set_view(view)
		for i in 3:await process_frame
		ok(game.rig.view_name==view,view+" view opens")
		if view=="first":
			var seen:Array=game.room.get_atelier().find_children("*","GeometryInstance3D",true,false).filter(func(m):return m.is_visible_in_tree() and m.layers&game.rig.cull_mask)
			ok(seen.is_empty(),"nothing she wears blocks first person "+str(seen.slice(0,4)))
	game._open_house()
	for i in 3:await process_frame
	game._close_house(3)
	ok(game.room.get_character_design()==state,"outfit survives the whole house view")
	await pick(game,"atelier_33")
	await pick(game,"atelier_21")
	ok(game.room.get_character_design()==state,"each model keeps its own look in the cottage")
	ok(game._save_room(false),"cottage and outfit save together")
	var id:String=game.world_save.get_active_id()
	var rooms:int=game.cottage.rooms.size()
	game.free()
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	for i in 3:await process_frame
	while not game._pending_model.is_empty():await process_frame
	ok(game.world_save.get_active_id()==id and game.cottage.rooms.size()==rooms and game.cottage.active==3,"cottage opens again in the same room")
	ok(game.room.get_character_design()==state,"outfit opens again")
	game.free()
	print("COTTAGE_MODELS_RESULT checks=%d failed=%d"%[checks,failed])
	quit(1 if failed else 0)
