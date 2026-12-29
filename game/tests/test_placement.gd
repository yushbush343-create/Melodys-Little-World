extends SceneTree
const RoomScript := preload("res://scene/room.gd")
const PlacementScript := preload("res://scene/placement.gd")
var fails: Array[String] = []
var checks := 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails.append(label)
func _initialize() -> void:
	call_deferred("_test")
func _test() -> void:
	var room := Node3D.new()
	room.set_script(RoomScript)
	root.add_child(room)
	room.call("set_playing",true)
	var placement := Node3D.new()
	placement.set_script(PlacementScript)
	room.add_child(placement)
	check(placement.setup(room),"setup succeeds")
	check(not placement.visible and placement.get_state().is_empty(),"inactive startup has no props")
	check(placement.get_child_count()==0,"no legacy geometry change")
	check(placement.set_editing(true),"default placement safe")
	check(placement.visible and placement.has_active_layout(),"edit activates props")
	check(placement.get_state().size()==3,"three unique props")
	var source_meshes := 0
	var source_tris := 0
	for id in PlacementScript.DEFINITIONS:
		var prop: Node3D = placement.get_node(id)
		var spec: Dictionary = PlacementScript.DEFINITIONS[id]
		var dims: Vector2 = spec.size
		var box := AABB(Vector3(-dims.x/2.0,0,-dims.y/2.0),Vector3(dims.x,spec.height,dims.y)).grow(.002)
		for part in prop.find_children("*","MeshInstance3D",true,false):
			source_meshes += 1
			var local_box: AABB = (prop.global_transform.affine_inverse()*part.global_transform)*part.get_aabb()
			check(box.encloses(local_box),"authored mesh lies within declared footprint and pick extents: "+id)
			for surface in range(part.mesh.get_surface_count()):
				var arrays = part.mesh.surface_get_arrays(surface)
				source_tris += int(arrays[Mesh.ARRAY_INDEX].size()/3.0) if arrays[Mesh.ARRAY_INDEX] else int(arrays[Mesh.ARRAY_VERTEX].size()/3.0)
	check(source_meshes<=30 and source_tris<=10000,"bounded source geometry budget")
	print("Placement props: ",source_meshes," meshes, ",source_tris," source triangles (selection border excluded)")
	check(placement.pick(Vector3(2.83,5.0,1.83),Vector3.DOWN),"ray hits cushion")
	check(placement.get_selection_label()=="Berry cushion","selection exact")
	var original: Array = placement.get_state()
	check(not placement.pick(Vector3(8,5,8),Vector3.DOWN) and placement.has_selection(),"miss preserves selection for placement")
	check(not placement.place_at(Vector3(.77,0,.67)),"spawn blocked")
	check(not placement.place_at(Vector3(-2.2,0,0)),"bed blocked")
	check(not placement.place_at(Vector3(8,0,8)),"off-floor blocked")
	check(not placement.place_at(Vector3(-.36,0,1.95)),"overlap blocked")
	check(not placement.place_at(Vector3(INF,0,0)),"non-finite blocked")
	check(placement.get_state()==original,"failed placement preserves state")
	check(placement.place_at(Vector3(2.46,0,1.79)),"valid snapped move")
	var state: Array = placement.get_state()
	check(state[0].x==2.5 and state[0].z==1.75,"grid snap exact")
	check(placement.rotate_selected(),"rotate works")
	check(placement.get_state()[0].quarter==1,"quarter-turn stored")
	check(placement.undo() and placement.get_state()==state,"undo exact rotation")
	check(placement.undo() and placement.get_state()==original,"undo exact move")
	check(not placement.toggle_snap(),"snap disabled")
	check(placement.place_at(Vector3(2.48,0,1.73)),"free move")
	check(absf(placement.get_state()[0].x-2.48)<0.00001,"free placement exact")
	var save_state: Array = placement.get_state()
	var hostile := save_state.duplicate(true)
	hostile[0].id="unknown"
	check(not placement.restore_state(hostile),"unknown ID rejected")
	hostile=save_state.duplicate(true)
	hostile[1].id=hostile[0].id
	check(not placement.restore_state(hostile),"duplicate ID rejected")
	hostile=save_state.duplicate(true)
	hostile[0].quarter=0.5
	check(not placement.restore_state(hostile),"fractional rotation rejected")
	hostile=save_state.duplicate(true)
	hostile[0].x="2.5"
	check(not placement.restore_state(hostile),"string coordinate rejected")
	hostile=save_state.duplicate(true)
	hostile[0].z=NAN
	check(not placement.restore_state(hostile),"NaN rejected")
	hostile=save_state.duplicate(true)
	hostile[0].extra=1
	check(not placement.restore_state(hostile),"extra field rejected")
	check(placement.get_state()==save_state,"malformed restore atomic")
	check(placement.set_editing(false),"close editing")
	check(placement.visible and not placement.has_selection(),"props stay placed; clear outline")
	check(not placement.pick(Vector3(2.48,5,1.73),Vector3.DOWN),"not pickable outside edit")
	check(not room.set_character_target(Vector3(2.48,0,1.73)),"navigation rejects occupied destination")
	var roundtrip = JSON.parse_string(JSON.stringify(save_state))
	check(placement.restore_state(roundtrip),"validated JSON state round trip")
	check(placement.get_state()==save_state,"restored exact save")
	check(placement.restore_state([]),"empty save clears placement")
	check(not placement.visible and placement.get_state().is_empty(),"cleared layout hidden and empty")
	check(room.set_character_target(Vector3(2.48,0,1.73)),"clearing removes dynamic block")
	# Move Melody into what would be a default restored prop.
	var melody: Node3D = room.get_character()
	melody.position=Vector3(2.48,.045,1.73)
	check(not placement.restore_state(save_state),"occupied restore rejected")
	check(placement.get_state().is_empty(),"blocked restore did not mutate")
	for failure in fails:
		printerr("FAIL: ",failure)
	print("Placement QA: ",checks," checks; ",fails.size()," failures")
	room.queue_free()
	quit(1 if fails.size()>0 else 0)
