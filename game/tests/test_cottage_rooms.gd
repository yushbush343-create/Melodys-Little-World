extends SceneTree
const H=preload("res://core/cottage.gd")
const P=preload("res://scene/sandbox_placement.gd")
class EmptyRoom extends Node3D:
	func set_dynamic_blocks(_blocks):return true
	func get_placement_blocks():return []
func _initialize():
	var room=EmptyRoom.new()
	var p=P.new()
	room.add_child(p)
	assert(p.setup(room))
	var h=H.complete()
	assert(H.valid(h))
	for i in h.rooms.size():
		var s=H.unpack({},h,i)
		assert(s.layout.size()>=12)
		p.doorways=H.thresholds(h,i)
		assert(p.replace_layout(s.layout),h.rooms[i].kind+" "+p.last_error)
		assert(H.pack(s).rooms==h.rooms and s.cottage.active==i)
	room.free()
	print("ROOMS PASS")
	quit()
