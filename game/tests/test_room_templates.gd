extends SceneTree
var checks := 0
var failed := 0
func _initialize() -> void:
	call_deferred("_test")
func ck(value:bool, label:String) -> void:
	checks += 1
	if not value:
		failed += 1
		printerr("TEMPLATE FAIL: ",label)
func _test() -> void:
	var room := Node3D.new()
	room.set_script(load("res://scene/room.gd"))
	root.add_child(room)
	await process_frame
	ck(room.has_method("set_template"),"room supports selectable template")
	if not room.has_method("set_template"):
		_finish()
		return
	var bed := room.find_child("05_Strawberry_quilt_bed",true,false)
	var wall := room.find_child("02_Print_and_panel",true,false)
	var hero = room.get_character()
	var old = room.get_static_blocks().size()
	ck(bed.visible and wall.visible and old>0,"initial furnished")
	ck(room.set_template("blank"),"switch blank")
	ck(not bed.visible and wall.visible and hero.visible,"blank removes furniture retains room and hero")
	ck(room.get_static_blocks().is_empty() and room.get_placement_blocks().is_empty(),"blank clears static collisions")
	ck(room.set_character_target(Vector3(-2.25,0,0)),"blank former bed location walkable")
	ck(not room.get_wall_placement_blocks("wall_back").is_empty(),"window reserved")
	ck(room.get_wall_placement_blocks("wall_left").is_empty(),"blank left wall clear")
	ck(room.set_template("furnished"),"restores furnished")
	ck(bed.visible and old==room.get_static_blocks().size(),"furnished visual and collision restored")
	ck(not room.set_character_target(Vector3(-2.25,0,0)),"bed blocks path again")
	ck(not room.set_template("invalid") and room.get_template()=="furnished","invalid template rejected")
	_finish()
func _finish():
	print("ROOM_TEMPLATE_QA checks=%d failed=%d"%[checks,failed])
	quit(1 if failed else 0)
