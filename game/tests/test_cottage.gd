extends SceneTree
const House=preload("res://core/cottage.gd")
const Save=preload("res://core/world_save.gd")
func _initialize():
	var store=Save.new("user://cottage-test-"+str(OS.get_process_id()),"user://missing-legacy.json")
	var state=Save.default_state()
	var house=House.start()
	state.cottage=house
	assert(not store._validated(state).is_empty())
	house.rooms.append(House.room("Kitchen",1,0))
	assert(House.valid(house))
	house.rooms[1].x=3
	assert(store._validated(state).is_empty())
	house.rooms[1].x=0
	assert(not House.valid(house))
	print("COTTAGE PASS")
	quit()
