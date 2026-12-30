extends Node3D
## Private Strawberry Notions bedroom. Metres, +Z opens toward the player.
## Imported furniture is restored from the preceding QA0 APK.

const BEDROOM := preload("res://assets/room/strawberry_notions.scn")
const MELODY := preload("res://assets/local/my_melody.glb")
const PICNIC := preload("res://assets/room/picnic_plate.scn")
const FLOOR_Y := 0.045
const STEP := 0.20
const ORIGIN := Vector2(-3.24,-2.30)
const MAP_SIZE := Vector2i(33,23)
const IDLE_SECONDS := 8.5
const DYNAMIC_RADIUS := 0.55
const GRID_MARGIN := STEP * 0.51
const PET_DURATION := 1.35
const WALK_SPEED := 1.02
# Expanded furniture footprints account for the plush body's width.
const BLOCKED := [
	Rect2(-3.62,-1.99,2.76,3.86),
	Rect2(-3.62,1.51,1.91,0.99),
	Rect2(-1.20,-2.44,1.55,1.35),
	Rect2(0.75,-2.54,2.86,1.40),
	Rect2(1.53,-1.74,1.32,1.21)
]
const FURNISHED_PLACEMENT := [
	Rect2(-3.32,-1.68,2.14,3.21),
	Rect2(-3.31,1.70,1.48,.76),
	Rect2(-.93,-2.20,.98,.83),
	Rect2(1.03,-2.71,2.32,1.86),
	Rect2(1.78,-1.58,.85,.83)
]
const SPAWN := Vector3(.77,FLOOR_Y,.67)
var _template := "furnished"
var _bedroom: Node3D
var _picnic: Node3D
var _static_blocks: Array[Rect2] = []
var _character := Node3D.new()
var _visual: Node3D
var _model: Node3D
var _head: Node3D
var _eyes: Array[Node3D] = []
var _ears: Array[Node3D] = []
var _feet: Array[Node3D] = []
var _rest: Dictionary = {}
var _grid := AStarGrid2D.new()
var _waypoints := PackedVector2Array()
var _index := 0
var _playing := false
var _clock := 0.0
var _idle_clock := 0.0
var _visit := 0
var _lean := 0.0
var _next_blink := 2.8
var _arms: Array[Node3D] = []
var _bow: Node3D
var _body: Node3D
var _anchors: Dictionary = {}
var _dynamic: Array[Rect2] = []
var _reduced_motion := false
var _pet_time := 0.0
var _stride_phase := 0.0
var _settle := 0.0
var _speed := 0.0
var _pose_state := "seated"
var _cozy_action := ""
var _cozy_remaining := 0.0
var _cozy_total := 0.0
var _pending_cozy := ""
signal petted


func _ready() -> void:
	name = "StrawberryNotions"
	var environment_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#eddbd4")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#fff9f4")
	env.ambient_light_energy = 0.39
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	environment_node.environment = env
	add_child(environment_node)
	var sun := DirectionalLight3D.new()
	sun.name = "AfternoonKey"
	sun.rotation_degrees = Vector3(-64,37,0)
	sun.light_color = Color("#fffaf4")
	sun.light_energy = 0.55
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 24.0
	sun.shadow_bias = 0.045
	sun.shadow_normal_bias = 0.65
	add_child(sun)
	_bedroom = BEDROOM.instantiate() as Node3D
	add_child(_bedroom)
	_static_blocks.assign(BLOCKED)
	var plate := PICNIC.instantiate() as Node3D
	plate.name = "TeaBreakBiscuits"
	plate.position = Vector3(1.89,0.97,-1.83)
	plate.scale = Vector3.ONE * 1.25
	add_child(plate)
	_picnic = plate
	_character.name = "MyMelody"
	_character.position = SPAWN
	_character.rotation.y = 0.52
	add_child(_character)
	_visual = Node3D.new()
	_visual.name = "PlushMotion"
	_character.add_child(_visual)
	_model = MELODY.instantiate() as Node3D
	_visual.add_child(_model)
	refresh_character_render_layer()
	_ground_and_scale()
	_head = _pivot("Head")
	for label in ["Ear_L","Ear_R"]:
		var part := _pivot(label)
		if part:
			_ears.append(part)
	for label in ["Foot_L","Foot_R"]:
		var part := _pivot(label)
		if part:
			_feet.append(part)
	for label in ["Eye_L","Eye_R"]:
		var part := _pivot(label)
		if part:
			_eyes.append(part)
	_body = _pivot("Body")
	_bow = _pivot("Buttercup_Bow")
	for label in ["Arm_L","Arm_R"]:
		var part := _pivot(label)
		if part:
			_arms.append(part)
	# The source's animation player is retained for editor/reference use only.
	# The live character controller is the sole owner of these pivot transforms.
	for player in _model.find_children("*","AnimationPlayer",true,false):
		player.stop()
		player.active = false
	_add_anchor("hat", "Head", Vector3(0,0.98,0))
	_add_anchor("bow", "Buttercup_Bow", Vector3.ZERO)
	_add_anchor("bag", "CH_BerryMail_Satchel", Vector3.ZERO)
	_add_anchor("neck", "Hood_ties", Vector3(0,0,0.51))
	# Garments follow the seated torso, not the independently animated head or paws.
	_add_anchor("dress", "Body", Vector3.ZERO)
	_add_anchor("wrist_left", "CH_Cuff_Left", Vector3.ZERO)
	_add_anchor("wrist_right", "CH_Cuff_Right", Vector3.ZERO)
	_build_walk_grid()

func _add_anchor(slot: String, pivot_name: String, offset: Vector3) -> void:
	var pivot := _model.find_child(pivot_name,true,false) as Node3D
	if pivot == null:
		return
	var anchor := Marker3D.new()
	anchor.name = "Wardrobe_" + slot
	anchor.position = offset
	pivot.add_child(anchor)
	_anchors[slot] = anchor

func get_wardrobe_anchor(slot: String) -> Node3D:
	return _anchors.get(slot) as Node3D

func get_character_model() -> Node3D:
	return _model

func refresh_character_render_layer() -> void:
	# Only first-person camera excludes layer 2. All hero meshes remain loaded,
	# with the original geometry, shadows and materials.
	if not is_instance_valid(_model):return
	for mesh in _model.find_children("*","MeshInstance3D",true,false):
		mesh.layers=2

func get_cozy_action() -> String:
	return _cozy_action

func request_cozy_action(action: String) -> bool:
	if not action in ["greet","nap","wander","tea"] or not is_instance_valid(_visual):
		return false
	if action=="wander":
		cancel_cozy_action()
		_clear_route()
		_idle_clock=IDLE_SECONDS
		return true
	_clear_route()
	_pet_time=0.0
	_idle_clock=0.0
	_cozy_action=action
	_cozy_total=5.5 if action=="nap" else (3.0 if action=="tea" else 2.1)
	_cozy_remaining=_cozy_total
	return true

func cancel_cozy_action() -> void:
	_cozy_action=""
	_cozy_remaining=0.0
	_pending_cozy=""

func request_cozy_near(center:Vector3,half:Vector2,degrees:float,action:String)->bool:
	if not center.is_finite() or not half.is_finite() or not is_finite(degrees) or action not in ["nap","tea"]:return false
	if half.x<=0.0 or half.y<=0.0:return false
	var angle:=deg_to_rad(degrees)
	var candidates:Array[Vector3]=[]
	for direction in [Vector2(0,1),Vector2(1,0),Vector2(-1,0),Vector2(0,-1)]:
		var distance:=half.y+.91 if direction.x==0.0 else half.x+.91
		var local:Vector2=(direction*distance).rotated(-angle)
		candidates.append(center+Vector3(local.x,0,local.y))
	candidates.sort_custom(func(a:Vector3,b:Vector3)->bool:return a.distance_squared_to(_character.global_position)<b.distance_squared_to(_character.global_position))
	for spot in candidates:
		if set_character_target(spot):
			_pending_cozy=action
			return true
	return false

func get_pose_state() -> String:
	return _pose_state

func pet() -> bool:
	if not is_instance_valid(_visual) or _pet_time > 0.0:
		return false
	cancel_cozy_action()
	_clear_route()
	_idle_clock = 0.0
	_pet_time = PET_DURATION
	petted.emit()
	return true

func set_reduced_motion(value: bool) -> void:
	_reduced_motion = value
	if _visual:
		_animate_plush()

func _clear_route() -> void:
	_waypoints.clear()
	_pending_cozy=""
	_index = 0
	_speed = 0.0

func set_dynamic_blocks(raw: Array[Rect2]) -> bool:
	if not is_inside_tree() or raw.size() > 256:
		return false
	var proposed: Array[Rect2] = []
	var current := Vector2(_character.position.x,_character.position.z)
	var center := _grid.get_point_position(_map_cell(current))
	for footprint in raw:
		if not footprint.position.is_finite() or not footprint.size.is_finite():
			return false
		if footprint.size.x <= 0.0 or footprint.size.y <= 0.0:
			return false
		var expanded := footprint.grow(DYNAMIC_RADIUS)
		if expanded.has_point(current) or expanded.grow(GRID_MARGIN).has_point(center):
			return false
		proposed.append(expanded)
	if proposed == _dynamic:
		return true
	_dynamic = proposed
	_clear_route()
	_build_walk_grid()
	return true

func _ground_and_scale() -> void:
	# Transform every mesh bounding box into the visual container's local space.
	# The source model is seated. Ground the lowest actual geometry, not its origin.
	var bounds: AABB
	var first := true
	for part in _model.find_children("*","MeshInstance3D",true,false):
		if part.mesh == null:
			continue
		var local_box: AABB = (_visual.global_transform.affine_inverse()*part.global_transform) * part.get_aabb()
		bounds = local_box if first else bounds.merge(local_box)
		first = false
	if first or bounds.size.y < 0.001:
		return
	# 1.27m high and ≤1.10m broad: larger than a cushion but fits the rug and corridor.
	var factor := minf(1.27/bounds.size.y,1.10/maxf(bounds.size.x,bounds.size.z))
	var center := bounds.get_center()
	_model.scale *= factor
	_model.position -= Vector3(center.x,bounds.position.y,center.z)*factor

func _pivot(label: String) -> Node3D:
	var part := _model.find_child(label,true,false) as Node3D
	if part:
		_rest[part] = part.transform
	return part

func get_template() -> String:
	return _template

func get_static_camera_boxes()->Array[AABB]:
	var boxes:Array[AABB]=[]
	if is_instance_valid(_bedroom) and _template=="furnished":
		for mesh in _bedroom.find_children("*","MeshInstance3D",true,false):
			if mesh.visible and String(mesh.name).substr(0,2) in ["04","05","06","07","08","09"]:
				boxes.append(mesh.global_transform*mesh.get_aabb())
	return boxes

func get_static_blocks() -> Array[Rect2]:
	return _static_blocks.duplicate()

func get_placement_blocks() -> Array[Rect2]:
	var result: Array[Rect2] = []
	if _template == "furnished":
		result.assign(FURNISHED_PLACEMENT)
	return result

func get_wall_placement_blocks(wall: String) -> Array[Rect2]:
	var result: Array[Rect2] = []
	if wall == "wall_back":
		result.append(Rect2(-2.08,1.22,2.90,2.17))
	elif wall == "wall_left" and _template == "furnished":
		result.append(Rect2(-.08,1.45,1.93,1.51))
	return result

func set_template(value: String) -> bool:
	# World lifecycle clears editable layout first. The shell is shared; only
	# the authored furniture submeshes are hidden in the blank template.
	if value not in ["blank","furnished"] or not is_instance_valid(_bedroom):
		return false
	if value == _template:
		reset_character_for_world()
		return true
	if not _dynamic.is_empty():
		return false
	_template = value
	_static_blocks.clear()
	if value == "furnished":
		_static_blocks.assign(BLOCKED)
	for part in _bedroom.find_children("*","MeshInstance3D",true,false):
		if String(part.name).substr(0,2) in ["04","05","06","07","08","09"]:
			part.visible = value == "furnished"
	if is_instance_valid(_picnic):
		_picnic.visible = value == "furnished"
	reset_character_for_world()
	_build_walk_grid()
	return true

func reset_character_for_world() -> void:
	cancel_cozy_action()
	_clear_route()
	_character.position = SPAWN
	_character.rotation.y = .52
	_pet_time = 0.
	_idle_clock = 0.
	_visit = 0

func get_focus_point() -> Vector3:
	return Vector3(0,1.18,0)

func get_character() -> Node3D:
	return _character

func set_playing(value: bool) -> void:
	# True: direct guided control. False: autonomous play after an idle timeout.
	if _playing == value:
		return
	_playing = value
	_idle_clock = 0.0
	_clear_route()

func _build_walk_grid() -> void:
	_grid.region = Rect2i(Vector2i.ZERO,MAP_SIZE)
	_grid.cell_size = Vector2.ONE * STEP
	_grid.offset = ORIGIN
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.update()
	for iz in range(MAP_SIZE.y):
		for ix in range(MAP_SIZE.x):
			var cell := Vector2i(ix,iz)
			# AStarGrid2D.update() may preserve old solids if dimensions are
			# unchanged; explicitly reset every cell when a footprint moves.
			_grid.set_point_solid(cell,not _free(_grid.get_point_position(cell), true))

func _free(p: Vector2, grid_margin := false) -> bool:
	for r: Rect2 in _static_blocks:
		if r.has_point(p):
			return false
	for r in _dynamic:
		if (r.grow(GRID_MARGIN) if grid_margin else r).has_point(p):
			return false
	return true

# Parametric segment/slab intersection prevents even sub-cell-width obstacles
# from being tunneled through when moving between centres or to a final tap.
func _intersects_block(a: Vector2, b: Vector2, r: Rect2) -> bool:
	var d := b-a
	var low := 0.0
	var high := 1.0
	for axis in range(2):
		if absf(d[axis]) < 0.000001:
			if a[axis] < r.position[axis] or a[axis] > r.end[axis]:
				return false
			continue
		var t0 := (r.position[axis]-a[axis])/d[axis]
		var t1 := (r.end[axis]-a[axis])/d[axis]
		low = maxf(low,minf(t0,t1))
		high = minf(high,maxf(t0,t1))
		if low > high:
			return false
	return true

func _dynamic_line_free(a: Vector2, b: Vector2) -> bool:
	for obstacle in _dynamic:
		if _intersects_block(a,b,obstacle):
			return false
	return true

func _map_cell(p: Vector2) -> Vector2i:
	return Vector2i(((p-ORIGIN)/STEP).round()).clamp(Vector2i.ZERO,MAP_SIZE-Vector2i.ONE)

func set_character_target(world_point: Vector3) -> bool:
	if not is_inside_tree() or not world_point.is_finite():
		return false
	var local := to_local(world_point)
	var dest := Vector2(local.x,local.z)
	if not Rect2(ORIGIN,Vector2(MAP_SIZE-Vector2i.ONE)*STEP).has_point(dest):
		return false
	if not _free(dest):
		return false
	var to_id := _map_cell(dest)
	var from_id := _map_cell(Vector2(_character.position.x,_character.position.z))
	if _grid.is_point_solid(to_id) or _grid.is_point_solid(from_id):
		return false
	var points := _grid.get_point_path(from_id,to_id)
	if points.is_empty():
		return false
	var current := Vector2(_character.position.x,_character.position.z)
	# Existing legacy paths skip the start centre. Prefer this path if it is
	# dynamically safe, otherwise route through the initial grid centre.
	points.append(dest)
	var start := 1 if points.size() > 2 else 0
	if not _dynamic_line_free(current, points[start]):
		start = 0
	var previous := current
	for i in range(start,points.size()):
		if not _dynamic_line_free(previous,points[i]):
			return false
		previous = points[i]
	cancel_cozy_action()
	_pet_time = 0.0
	_waypoints = points
	_index = start
	_idle_clock = 0.0
	return true

func _process(delta: float) -> void:
	if not _visual:
		return
	var dt := clampf(delta,0.0,0.1)
	_clock += dt
	_pet_time = maxf(_pet_time-dt,0.0)
	if _cozy_remaining>0.0:
		_cozy_remaining=maxf(0.0,_cozy_remaining-dt)
		if _cozy_remaining<=0.0:
			_cozy_action=""
			_idle_clock=0.0
	var moving := _index < _waypoints.size()
	if moving:
		var old := Vector2(_character.position.x,_character.position.z)
		var target := _waypoints[_index]
		var distance := old.distance_to(target)
		var remaining := distance
		if _index < _waypoints.size()-1:
			remaining += target.distance_to(_waypoints[_index+1])
		var desired := minf(WALK_SPEED,maxf(0.24,sqrt(3.8*remaining)))
		_speed = move_toward(_speed,desired,dt*3.8)
		var step := old.move_toward(target,dt*_speed)
		var displacement := step-old
		if not _dynamic_line_free(old,step):
			_clear_route()
			moving = false
		elif displacement.length_squared()>0.000001:
			_character.rotation.y = lerp_angle(_character.rotation.y,atan2(displacement.x,displacement.y),1.0-exp(-dt*8.0))
			_character.position = Vector3(step.x,FLOOR_Y,step.y)
			# Distance, not wall time, governs gait (no sliding at standstill).
			_stride_phase = fposmod(_stride_phase+displacement.length()*TAU/0.44,TAU)
		if moving and step.distance_to(target)<0.004:
			_index += 1
			if _index >= _waypoints.size():
				_settle = 0.32
				_speed = 0.0
				moving = false
				if not _pending_cozy.is_empty():
					var next:=_pending_cozy
					request_cozy_action(next)
	elif not _playing and _pet_time <= 0.0 and _cozy_action.is_empty():
		_idle_clock += dt
		if _idle_clock>IDLE_SECONDS:
			var spots := [Vector3(0.77,0,0.67),Vector3(1.75,0,1.43),Vector3(-0.47,0,1.16),Vector3(2.70,0,0.12)]
			for i in range(spots.size()):
				_visit = (_visit+1)%spots.size()
				if set_character_target(to_global(spots[_visit])):
					break
			_idle_clock = 0.0
	_lean = lerpf(_lean,1.0 if moving else 0.0,1.0-exp(-dt*8.0))
	if _lean < 0.0001:
		_lean = 0.0
	_settle = maxf(_settle-dt,0.0)
	_pose_state = _cozy_action if not _cozy_action.is_empty() else ("petted" if _pet_time > 0.0 else ("walking" if moving else ("settling" if _settle > 0.0 else "seated")))
	_animate_plush()

func _animate_plush() -> void:
	var motion := 0.0 if _reduced_motion else 1.0
	var breath := sin(_clock*2.0)
	var stride := sin(_stride_phase)
	var lift := pow(absf(stride),1.4)*_lean
	var settle := sin(PI*clampf(_settle/0.32,0.0,1.0))
	var pet_progress := clampf(1.0-_pet_time/PET_DURATION,0.0,1.0)
	var cozy_progress:=1.0-_cozy_remaining/maxf(.01,_cozy_total)
	var cozy_blend:=sin(PI*clampf(cozy_progress,0.0,1.0)) if not _cozy_action.is_empty() else 0.0
	var nap:=cozy_blend if _cozy_action=="nap" else 0.0
	var greet:=cozy_blend if _cozy_action=="greet" else 0.0
	var tea:=cozy_blend if _cozy_action=="tea" else 0.0
	var affection := sin(PI*pet_progress)
	if _pet_time <= 0.0:
		affection = 0.0
	# A soft toy's brief bounces, dip and recovery. The sculpt retains its
	# seated feet in rest pose, never a human-shaped rig or substitute mesh.
	_visual.position.y = maxf(0.0,(0.061*lift + 0.018*settle + 0.024*affection)*motion)
	_visual.rotation = Vector3((0.016*_lean+nap*.09)*motion,0.0,(0.036*stride*_lean+nap*.10+sin(_clock*10.0)*greet*.035)*motion)
	_visual.scale = Vector3(1.0+(-0.004*breath-0.008*lift+0.013*affection)*motion,1.0+(0.009*breath+0.018*lift-0.025*affection-0.010*settle)*motion,1.0+(-0.004*breath-0.006*lift+0.012*affection)*motion)
	if _head:
		_head.transform = _rest[_head]
		_head.rotate_object_local(Vector3.FORWARD,(sin(_clock*1.29)*0.023+stride*0.044*_lean-0.10*affection)*motion)
		_head.rotate_object_local(Vector3.UP,sin(_clock*.71)*0.07*(1.0-_lean)*motion)
		_head.rotate_object_local(Vector3.RIGHT,(-0.07*_lean+0.02*lift-0.085*affection+nap*.12+sin(_clock*7.0)*greet*.06+tea*.10)*motion)
	for i in range(_ears.size()):
		var ear := _ears[i]
		ear.transform = _rest[ear]
		ear.rotate_object_local(Vector3.BACK,(sin(_clock*2.0+i*1.57)*0.023+sin(_stride_phase-.42-i*.5)*0.105*_lean+affection*0.067*(1.0-2.0*i))*motion)
		ear.rotate_object_local(Vector3.RIGHT,(sin(_stride_phase-.81+i*.7)*0.065*_lean+affection*.095+nap*.12+greet*sin(_clock*8.0+i)*.09)*motion)
	if _bow:
		_bow.transform = _rest[_bow]
		_bow.rotate_object_local(Vector3.BACK,(0.027*sin(_stride_phase-.57)*_lean+0.03*affection)*motion)
	for i in range(_feet.size()):
		var foot := _feet[i]
		foot.transform = _rest[foot]
		var step := sin(_stride_phase+i*PI)*_lean*motion
		foot.rotate_object_local(Vector3.RIGHT,step*0.115)
		foot.position.y += maxf(step,0.0)*0.105
		foot.position.z += 0.095*step
	for i in range(_arms.size()):
		var arm := _arms[i]
		arm.transform = _rest[arm]
		# Melody really holds the berry, so limit arm motions near her prop.
		arm.rotate_object_local(Vector3.RIGHT,(-sin(_stride_phase+i*PI)*0.047*_lean-0.065*affection)*motion)
		arm.rotate_object_local(Vector3.FORWARD,((1.0-2.0*i)*0.055*affection+(0.10+sin(_clock*12.0)*.06)*greet*(1.0 if i==0 else 0.0))*motion)
	# Asymmetric deterministic blink intervals; relaxed, closed eyes during pet.
	var since := _clock-_next_blink
	if since>0.19:
		_next_blink = _clock+3.4+0.7*sin(_clock*0.51)
		since = -1.0
	var blink := sin(PI*clampf(since/0.19,0.0,1.0)) if since>=0.0 else 0.0
	blink = maxf(blink,smoothstep(0.12,0.30,pet_progress)*(1.0-smoothstep(0.62,0.84,pet_progress)) if _pet_time > 0.0 else 0.0)
	if _cozy_action=="nap":blink=maxf(blink,smoothstep(0.0,.22,cozy_progress)*(1.0-smoothstep(.79,1.0,cozy_progress)))
	for eye in _eyes:
		eye.transform = _rest[eye]
		eye.scale.y *= 1.0-0.91*blink
