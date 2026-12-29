extends SceneTree
## Desktop headless structural and movement QA.
var failures: Array[String] = []
var samples := 0
func check(ok: bool, label: String) -> void:
	if not ok and label not in failures:
		failures.append(label)
func _initialize() -> void:
	call_deferred("_test")
func _test() -> void:
	var r = load("res://scene/room.gd").new()
	root.add_child(r)
	var melody = r.get_character()
	var meshes := 0
	var tris := 0
	var room_count := 0
	for m in r.find_children("*","MeshInstance3D",true,false):
		if m.mesh:
			meshes += 1
			for i in range(m.mesh.get_surface_count()):
				var arrays = m.mesh.surface_get_arrays(i)
				tris += int(arrays[Mesh.ARRAY_INDEX].size()/3.0) if arrays[Mesh.ARRAY_INDEX] else int(arrays[Mesh.ARRAY_VERTEX].size()/3.0)
			if not melody.is_ancestor_of(m):
				room_count += 1
	check(room_count==12,"room + picnic restored mesh count")
	check(meshes>room_count,"character mesh present")
	for part in ["Head","Ear_L","Ear_R","Foot_L","Foot_R","Eye_L","Eye_R"]:
		check(melody.find_child(part,true,false)!=null,"character pivot " + part)
	check(r.get_focus_point()==Vector3(0,1.18,0),"finite camera target")
	var home: Vector3 = melody.position
	for frame in range(660):
		r._process(1.0/60.0)
	check(melody.position.distance_to(home)>.3,"default mode visits a different rug position")
	r.set_playing(true)
	for p in [Vector3(-2.25,0,0),Vector3(2.2,0,-1.97),Vector3(-.44,0,-1.8),Vector3(9,0,0),Vector3(INF,0,0)]:
		check(not r.set_character_target(p),"blocked or invalid target %s"%p)
	for p in [Vector3(2.6,0,1.7),Vector3(0.58,0,-1.86),Vector3(-.58,0,.58),Vector3(-1.1,0,2.0),Vector3(2.88,0,-.20),Vector3(.77,0,.67)]:
		check(r.set_character_target(p),"accepted reachable target %s"%p)
		for frame in range(500):
			r._process(1.0/60.0)
			var q := Vector2(melody.position.x,melody.position.z)
			for obstacle in r.BLOCKED:
				check(not obstacle.has_point(q),"route enters furniture %s"%obstacle)
			samples += 1
		check(melody.position.distance_to(Vector3(p.x,r.FLOOR_Y,p.z))<.025,"reached %s"%p)
	var guided_home: Vector3 = melody.position
	for frame in range(720):
		r._process(1.0/60.0)
	check(melody.position.distance_to(guided_home)<.0001,"guided mode has no automatic roaming")
	check(r.set_character_target(Vector3(2.88,0,1.43)),"route before switching back")
	for frame in range(30):
		r._process(1.0/60.0)
	r.set_playing(false)
	var stop: Vector3 = melody.position
	for frame in range(120):
		r._process(1.0/60.0)
	check(melody.position.distance_to(stop)<.0001,"watch mode cancels pending guided route")
	for frame in range(450):
		r._process(1.0/60.0)
	check(melody.position.distance_to(stop)>.05,"watch mode resumes after timeout")
	r.set_playing(true)
	stop = melody.position
	for frame in range(720):
		r._process(1.0/60.0)
	check(melody.position.distance_to(stop)<.0001,"guided mode cancels pending autonomous route and stays put")
	for reason in failures:
		printerr("FAIL: ",reason)
	print("Private room QA: ",meshes," meshes (",room_count," room/props); ",tris," triangles; ",samples," checked frames; ",failures.size()," failures")
	r.queue_free()
	quit(1 if failures.size()>0 else 0)
