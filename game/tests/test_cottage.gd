extends SceneTree
const House=preload("res://core/cottage.gd")
const Save=preload("res://core/world_save.gd")
func _initialize():
	var store=Save.new("user://cottage-test-"+str(OS.get_process_id()),"user://missing-legacy.json")
	var slot=store.create_world("Old room","blank")
	var path=store._base(slot)
	var original=JSON.parse_string(FileAccess.get_file_as_string(path))
	for version in [2,3,4,5]:
		original.version=version
		var file=FileAccess.open(path,FileAccess.WRITE)
		file.store_string(JSON.stringify(original))
		file.close()
		var restored=store.load_world(slot)
		assert(restored.template=="blank" and restored.layout.is_empty())
		assert(JSON.parse_string(FileAccess.get_file_as_string(path)).version==version)
		assert(store.save_world(slot,restored))
		assert(JSON.parse_string(FileAccess.get_file_as_string(path)).version==6)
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
	var full=House.unpack(Save.default_state(),House.complete(),0)
	assert(store.save_world(slot,full))
	assert(store.load_world(slot).cottage.rooms.size()==8)
	full.cottage.rooms[1].storage["missing"]=[]
	assert(not store.save_world(slot,full))
	assert(store.load_world(slot).cottage.rooms[1].storage.is_empty())
	print("COTTAGE PASS")
	quit()
