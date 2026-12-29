extends Node3D
## Three hand-built floor props for the private Phase 0 room.
## Placement is transactional: validate, update navigation, then publish transforms.
const FLOOR_Y := 0.045
const FLOOR := Rect2(-3.40,-2.48,6.80,4.96)
const SNAP_STEP := 0.25
const HISTORY_LIMIT := 20
const SPAWN := Vector2(.77,.67)
const SPAWN_CELL := Vector2(.76,.70)
const NAV_CLEARANCE := .66
const DEFINITIONS := {
	"berry_cushion": {"name":"Berry cushion","size":Vector2(0.62,0.48),"height":0.29},
	"honey_basket": {"name":"Honey basket","size":Vector2(0.56,0.50),"height":0.36},
	"ribbon_stool": {"name":"Ribbon stool","size":Vector2(0.52,0.42),"height":0.53},
}
const DEFAULT_LAYOUT := [
	{"id":"berry_cushion","x":2.83,"z":1.83,"quarter":0},
	{"id":"honey_basket","x":-0.36,"z":1.95,"quarter":0},
	{"id":"ribbon_stool","x":3.02,"z":-0.17,"quarter":0},
]
# Existing furniture footprints (raw physical clearance, not the expanded walking grid).
const STATIC_BLOCKS := [
	Rect2(-3.42,-1.79,2.36,3.46),
	Rect2(-3.42,1.71,1.51,0.59),
	Rect2(-1.00,-2.24,1.15,0.95),
	Rect2(0.95,-2.34,2.46,1.00),
	Rect2(1.73,-1.54,0.92,0.81),
]
var _room: Node3D
var _nodes: Dictionary = {}
var _materials: Dictionary = {}
var _layout: Array = []
var _history: Array[Array] = []
var _selected := ""
var _snap := true
var _editing := false
var _active := false
var _status := "Arrange three little belongings"
var _outline: Node3D
var _markers: Array[MeshInstance3D] = []

func setup(room: Node3D) -> bool:
	if _room != null or not is_instance_valid(room) or not room.has_method("set_dynamic_blocks"):
		return false
	_room = room
	name = "LittleBelongings"
	_layout = DEFAULT_LAYOUT.duplicate(true)
	visible = false
	return true

func _build_props() -> void:
	if not _nodes.is_empty():
		return
	for id in DEFINITIONS:
		var prop := Node3D.new()
		prop.name = id
		add_child(prop)
		_nodes[id] = prop
		match id:
			"berry_cushion": _build_cushion(prop)
			"honey_basket": _build_basket(prop)
			"ribbon_stool": _build_stool(prop)
	_outline = Node3D.new()
	_outline.name = "SelectedFootprint"
	add_child(_outline)
	for i in range(4):
		var marker := _part(_outline,BoxMesh.new(),Vector3.ZERO,Vector3.ONE,Color("#943951"))
		marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_markers.append(marker)


func has_active_layout() -> bool:
	return _active

func has_selection() -> bool:
	return not _selected.is_empty()

func is_snap_enabled() -> bool:
	return _snap

func get_selection_label() -> String:
	return DEFINITIONS[_selected]["name"] if has_selection() else "Choose an item"

func get_status() -> String:
	return _status

func set_editing(value: bool) -> bool:
	if _room == null:
		return false
	if value and not _active and not _commit(_layout,true):
		# If Melody is presently standing next to a default item, avoid spawning it on her.
		_status = "Guide Melody to the middle before arranging"
		return false
	_editing = value
	_selected = ""
	_status = "Tap a belonging, then a floor spot" if value else "Room arrangement kept"
	_update_outline()
	return true

func get_state() -> Array:
	return _layout.duplicate(true) if _active else []

func restore_state(value: Variant) -> bool:
	if _room == null:
		return false
	if value is Array and value.is_empty():
		var none: Array[Rect2] = []
		if not bool(_room.call("set_dynamic_blocks",none)):
			_status = "Could not clear the arrangement"
			return false
		_layout = DEFAULT_LAYOUT.duplicate(true)
		_history.clear()
		_selected = ""
		_active = false
		_editing = false
		visible = false
		_apply_transforms()
		_status = "Room arrangement cleared"
		return true
	var parsed := _validate_layout(value)
	if parsed.is_empty():
		_status = "That room arrangement is invalid"
		return false
	if not _commit(parsed,true):
		return false
	_history.clear()
	_selected = ""
	_update_outline()
	_status = "Room arrangement restored"
	return true

func toggle_snap() -> bool:
	_snap = not _snap
	_status = "Grid snap on" if _snap else "Free placement"
	return _snap

func pick(ray_origin: Vector3, ray_dir: Vector3) -> bool:
	if not _editing or not ray_origin.is_finite() or not ray_dir.is_finite() or ray_dir.length_squared()<0.000001:
		return false
	var nearest := INF
	var hit_id := ""
	for id in DEFINITIONS:
		var prop: Node3D = _nodes[id]
		var spec: Dictionary = DEFINITIONS[id]
		var dims: Vector2 = spec["size"]
		var h: float = spec["height"]
		var inverse := prop.global_transform.affine_inverse()
		var local_origin: Vector3 = inverse * ray_origin
		var local_dir := inverse.basis * ray_dir.normalized()
		var box := AABB(Vector3(-dims.x/2.0,0,-dims.y/2.0),Vector3(dims.x,h,dims.y))
		var hit: Variant = box.intersects_ray(local_origin,local_dir)
		if hit is Vector3:
			var world_hit: Vector3 = prop.global_transform * hit
			var t := (world_hit-ray_origin).dot(ray_dir.normalized())
			if t >= 0.0 and t < nearest:
				nearest = t
				hit_id = id
	if hit_id.is_empty():
		return false
	_selected = hit_id
	_status = "%s selected" % get_selection_label()
	_update_outline()
	return true

func place_at(ground: Vector3) -> bool:
	if not _editing or not has_selection() or not ground.is_finite():
		_status = "Choose a belonging first"
		return false
	var local := _room.to_local(ground)
	var xz := Vector2(local.x,local.z)
	if _snap:
		xz = xz.snapped(Vector2.ONE*SNAP_STEP)
	var next := get_state()
	for item in next:
		if item.id == _selected:
			item.x = xz.x
			item.z = xz.y
			break
	return _edit(next,"Placed "+get_selection_label())

func rotate_selected() -> bool:
	if not _editing or not has_selection():
		_status = "Choose a belonging first"
		return false
	var next := get_state()
	for item in next:
		if item.id == _selected:
			item.quarter = (int(item.quarter)+1)%4
			break
	return _edit(next,"Turned "+get_selection_label())

func undo() -> bool:
	if not _editing or _history.is_empty():
		_status = "Nothing to undo"
		return false
	var previous: Array = _history.back()
	if not _commit(previous,false):
		return false
	_history.pop_back()
	_status = "Previous arrangement restored"
	return true

func _edit(candidate: Array, message: String) -> bool:
	if candidate == _layout:
		_status = message
		return true
	var previous := get_state()
	if not _commit(candidate,false):
		return false
	_history.append(previous)
	if _history.size()>HISTORY_LIMIT:
		_history.pop_front()
	_status = message
	return true

func _number(value: Variant) -> bool:
	return (value is float or value is int) and is_finite(float(value))

func _validate_layout(value: Variant) -> Array:
	if not value is Array or value.size()!=DEFINITIONS.size():
		return []
	var by_id := {}
	for item in value:
		if not item is Dictionary or item.size()!=4:
			return []
		for key in ["id","x","z","quarter"]:
			if not item.has(key):
				return []
		if not item.id is String or not DEFINITIONS.has(item.id) or by_id.has(item.id):
			return []
		if not _number(item.x) or not _number(item.z) or not _number(item.quarter):
			return []
		if item.quarter<0 or item.quarter>3 or float(item.quarter)!=floor(float(item.quarter)):
			return []
		# Persist 0.1mm coordinate precision to avoid engine Vector2 float noise.
		# Check broad limits before rounding; overlarge finite inputs are rejected.
		if absf(float(item.x))>10.0 or absf(float(item.z))>10.0:
			return []
		by_id[item.id] = {"id":item.id,"x":round(float(item.x)*10000.0)/10000.0,"z":round(float(item.z)*10000.0)/10000.0,"quarter":int(item.quarter)}
	var validated: Array = []
	var footprints: Array[Rect2] = []
	for id in DEFINITIONS:
		var item: Dictionary = by_id[id]
		var rect := _footprint(item)
		if not FLOOR.encloses(rect):
			return []
		# Preserve spawn clearance so a saved arrangement can reopen safely.
		var reserved := rect.grow(NAV_CLEARANCE)
		if reserved.has_point(SPAWN) or reserved.has_point(SPAWN_CELL):
			return []
		for block: Rect2 in STATIC_BLOCKS:
			if rect.intersects(block,true):
				return []
		for occupied: Rect2 in footprints:
			if rect.grow(0.03).intersects(occupied,true):
				return []
		footprints.append(rect)
		validated.append(item)
	return validated

func _footprint(item: Dictionary) -> Rect2:
	var dims: Vector2 = DEFINITIONS[item.id].size
	if int(item.quarter)%2==1:
		dims = Vector2(dims.y,dims.x)
	return Rect2(Vector2(item.x,item.z)-dims/2.0,dims)

func _commit(candidate: Array, activate: bool) -> bool:
	var clean := _validate_layout(candidate)
	if clean.is_empty():
		_status = "Needs a clear floor spot"
		return false
	var footprints: Array[Rect2] = []
	for item in clean:
		footprints.append(_footprint(item))
	if not bool(_room.call("set_dynamic_blocks",footprints)):
		_status = "Leave more room for Melody"
		return false
	_layout = clean
	_active = _active or activate
	if _active:
		_build_props()
	_apply_transforms()
	visible = _active
	return true

func _apply_transforms() -> void:
	if _nodes.is_empty():
		return
	for item in _layout:
		var prop: Node3D = _nodes[item.id]
		prop.position = Vector3(item.x,FLOOR_Y,item.z)
		prop.rotation.y = int(item.quarter)*PI/2.0
	_update_outline()

func _update_outline() -> void:
	if _outline == null:
		return
	_outline.visible = _editing and has_selection() and _active
	if not _outline.visible:
		return
	for item in _layout:
		if item.id != _selected:
			continue
		var rect := _footprint(item).grow(.045)
		_outline.position = Vector3(item.x,FLOOR_Y+.012,item.z)
		var half: Vector2 = rect.size/2.0
		for i in range(4):
			var marker := _markers[i]
			if i<2:
				marker.position = Vector3(0,0,-half.y if i==0 else half.y)
				marker.scale = Vector3(rect.size.x,.012,.025)
			else:
				marker.position = Vector3(-half.x if i==2 else half.x,0,0)
				marker.scale = Vector3(.025,.012,rect.size.y)
		break

func _part(parent: Node3D, mesh: Mesh, pos: Vector3, dims: Vector3, color: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = pos
	instance.scale = dims
	var key := color.to_html(false)
	if not _materials.has(key):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = .93
		_materials[key] = mat
	instance.material_override = _materials[key]
	parent.add_child(instance)
	return instance

func _ball(parent: Node3D, pos: Vector3, dims: Vector3, color: String) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = .5
	mesh.height = 1.0
	mesh.radial_segments = 16
	mesh.rings = 8
	return _part(parent,mesh,pos,dims,Color(color))

func _disk(parent: Node3D, pos: Vector3, dims: Vector3, color: String, taper := 1.0) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = .5*taper
	mesh.bottom_radius = .5
	mesh.height = 1.0
	mesh.radial_segments = 16
	mesh.rings = 1
	return _part(parent,mesh,pos,dims,Color(color))

func _build_cushion(p: Node3D) -> void:
	_ball(p,Vector3(0,.115,0),Vector3(.57,.21,.43),"#E8A7AE")
	_ball(p,Vector3(0,.125,0),Vector3(.60,.075,.46),"#BE7786")
	_ball(p,Vector3(0,.16,0),Vector3(.56,.20,.42),"#F5C4C8")
	var leaf := _ball(p,Vector3(-.08,.25,-.04),Vector3(.18,.045,.07),"#80AB94")
	leaf.rotation.y = -.6
	leaf = _ball(p,Vector3(.06,.25,-.03),Vector3(.18,.042,.07),"#A2BE95")
	leaf.rotation.y = .7
	for x in [-.075,.075]:
		_ball(p,Vector3(x,.255,.085),Vector3(.027,.014,.035),"#FFF0BD")

func _build_basket(p: Node3D) -> void:
	_disk(p,Vector3(0,.125,0),Vector3(.46,.25,.39),"#C4A47F",1.11)
	_disk(p,Vector3(0,.065,0),Vector3(.478,.025,.405),"#E5C7A4")
	_disk(p,Vector3(0,.175,0),Vector3(.51,.026,.43),"#E6C9A6")
	_ball(p,Vector3(0,.27,0),Vector3(.55,.11,.45),"#F0DABC")
	_ball(p,Vector3(0,.285,0),Vector3(.47,.105,.36),"#FFEDD6")
	for x in [-.068,.068]:
		var loop := _ball(p,Vector3(x,.20,.204),Vector3(.138,.075,.044),"#D28A9B")
		loop.rotation.z = x*3.5
	_ball(p,Vector3(0,.20,.225),Vector3(.065,.071,.038),"#B9758B")

func _build_stool(p: Node3D) -> void:
	for x in [-.16,.16]:
		for z in [-.12,.12]:
			_disk(p,Vector3(x,.19,z),Vector3(.095,.38,.095),"#BD9278",.82)
	_ball(p,Vector3(0,.392,0),Vector3(.50,.115,.40),"#DFB8BF")
	_ball(p,Vector3(0,.435,0),Vector3(.51,.15,.41),"#B9A9D4")
	_ball(p,Vector3(0,.46,0),Vector3(.47,.13,.37),"#D8C9E8")
	_ball(p,Vector3(-.06,.475,.166),Vector3(.13,.047,.035),"#F3DFC4")
	_ball(p,Vector3(.06,.475,.166),Vector3(.13,.047,.035),"#F3DFC4")
	_ball(p,Vector3(0,.475,.19),Vector3(.055,.056,.035),"#EBC69D")
