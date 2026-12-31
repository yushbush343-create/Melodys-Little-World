extends Camera3D
## Five views: orthographic cutaway + camera guided first-/third-person.
## Character viewpoint offset never modifies the original character geometry.
const DEFAULT_YAW := 0.65
const DEFAULT_TILT := 0.58
const DEFAULT_SIZE := 9.2
const OVERHEAD_SIZE := 10.6
const MIN_SIZE := 4.3
const MAX_SIZE := 12.0
const RANGE := 15.0
const VIEWS := ["dollhouse","overhead","first","third","free"]
const HERO_LAYER := 2
const CAMERA_TRANSITION := .34
var room_margin:=0.0:
	set(value):
		if view_name in ["dollhouse","overhead"] and is_inside_tree():
			size=clampf(size+2*(value-room_margin),MIN_SIZE,MAX_SIZE+value*2)
		room_margin=value
var flight:=Vector3.ZERO

func travel(input:Vector2,delta:float)->Vector2:
	var forward:=Vector2(sin(_look_yaw),cos(_look_yaw))
	var motion:=forward*(-input.y)+Vector2(-forward.y,forward.x)*input.x
	if view_name=="free" and not motion.is_zero_approx():
		flight+=Vector3(motion.x,0,motion.y)*minf(delta,.1)*3.2
		apply_pose()
	return motion
const ROOM_MIN := Vector2(-3.04,-2.10)
const ROOM_MAX := Vector2(3.04,2.10)
var _actor: Node3D
var _obstacles:Array[AABB]=[]
var _look_yaw := 0.0
var _look_pitch := .30
var _follow_distance := 2.3
var _follow_height := 1.65
var _actor_fade_mask := 1048575
var focus := Vector3(0, 1.18, 0)
var pan_offset := Vector3.ZERO
var yaw := DEFAULT_YAW
var tilt := DEFAULT_TILT
var view_name := "dollhouse"
var _reduced_motion := false
var _transition_time := 0.0
var _transition_from := Transform3D.IDENTITY
var _transition_to := Transform3D.IDENTITY

func set_reduced_motion(value: bool) -> void:
	_reduced_motion = value
	if value and _transition_time > 0.0:
		transform = _transition_to
		_transition_time = 0.0

func set_follow_actor(actor: Node3D) -> void:
	_actor = actor

func set_obstacle_boxes(boxes:Array[AABB])->void:
	# Cache on layout edits, not per rendered frame.
	_obstacles=boxes.duplicate()

func _safe_follow_camera(target:Vector3,desired:Vector3)->Vector3:
	var distance:=target.distance_to(desired)
	var direction:Vector3=(desired-target).normalized()
	if distance<.65:return target+Vector3(.025,1.15,0)
	var nearest:=distance
	for box in _obstacles:
		# Conservative body bounds work offline without physics colliders.
		var hit:Variant=box.grow(.08).intersects_segment(target,desired)
		if hit is Vector3:nearest=minf(nearest,target.distance_to(hit)-.13)
	if nearest<.72:
		return target+Vector3(.025,1.15,0)
	return target+direction*nearest

func _is_follow() -> bool:
	return view_name in ["first","third"]

func _process(delta: float) -> void:
	if _is_follow() and is_instance_valid(_actor):
		_transition_to = _follow_pose()
	if _transition_time > 0.0:
		_transition_time = maxf(0.,_transition_time-maxf(delta,0.))
		var f := 1.0-_transition_time/CAMERA_TRANSITION
		var ease := f*f*(3.-2.*f)
		transform = _transition_from.interpolate_with(_transition_to,ease)
	elif _is_follow() and is_instance_valid(_actor):
		# The eye-level camera follows without head-bob; reduced motion locks it
		# to the desired viewpoint rather than smoothing or adding shake.
		if _reduced_motion or view_name=="first":
			transform=_transition_to
		else:
			transform=transform.interpolate_with(_transition_to,1.0-exp(-maxf(0.,delta)*9.0))

func _follow_pose() -> Transform3D:
	var origin := _actor.global_position
	var base_yaw := _actor.global_rotation.y
	var angle := _look_yaw if view_name=="first" else base_yaw+_look_yaw
	var forward := Vector3(sin(angle),0,cos(angle))
	var target:Vector3
	var pos:Vector3
	if view_name=="first":
		# Stable eye-level POV with user-controlled world look direction. Actor
		# turning during tap-to-walk never flips the camera away from the target.
		# The full mesh stays in the scene,
		# only this camera masks the actor layer while inside the character.
		pos=origin+Vector3(0,.93,0)+forward*.13
		target=pos+Vector3(forward.x*cos(_look_pitch),-sin(_look_pitch),forward.z*cos(_look_pitch))
	else:
		target=origin+Vector3(0,.77,0)
		var desired:=origin-forward*_follow_distance+Vector3(0,_follow_height,0)
		# Keep following camera inside cutaway floor/wall limits; near an edge
		# prefer a raised nearby camera rather than clipping a wall.
		pos=Vector3(clampf(desired.x,ROOM_MIN.x-room_margin,ROOM_MAX.x+room_margin),desired.y,clampf(desired.z,ROOM_MIN.y-room_margin,ROOM_MAX.y+room_margin))
		if Vector2(pos.x-origin.x,pos.z-origin.z).length()<.60:
			pos.y=maxf(pos.y,target.y+1.30)
		if pos.distance_to(target)<.65:pos.y=target.y+.75
		pos=_safe_follow_camera(target,pos)
	var local_pos:=get_parent_node_3d().to_local(pos) if get_parent_node_3d() else pos
	var local_target:=get_parent_node_3d().to_local(target) if get_parent_node_3d() else target
	# Avoid a degenerate look_at when constrained directly above the actor.
	if absf((local_target-local_pos).normalized().dot(Vector3.UP))>.999:
		local_pos+=Vector3(.025,0,0)
	return Transform3D(Basis.IDENTITY,local_pos).looking_at(local_target,Vector3.UP)

func _ready() -> void:
	projection = Camera3D.PROJECTION_ORTHOGONAL
	keep_aspect = Camera3D.KEEP_HEIGHT
	near = 0.1
	far = 80.0
	reset_view()
	make_current()

func reset_view() -> void:
	_transition_time = 0.0
	yaw = DEFAULT_YAW
	tilt = DEFAULT_TILT
	_look_yaw=0.0
	_look_pitch=.30
	_follow_distance=2.3
	_follow_height=1.65
	pan_offset = Vector3.ZERO
	if _is_follow() or view_name=="free":
		if view_name=="free":
			flight=Vector3(0,1.6,1.9+room_margin)
			_look_yaw=PI
		if view_name=="first" and is_instance_valid(_actor):
			var p:=_actor.global_position
			_look_yaw=atan2(-p.x,-p.z) if Vector2(p.x,p.z).length()>.25 else _actor.global_rotation.y
		projection=Camera3D.PROJECTION_PERSPECTIVE
		fov=67.0 if view_name=="first" else 60.0
		near=.045
		cull_mask=_actor_fade_mask & ~HERO_LAYER if view_name=="first" else _actor_fade_mask
	else:
		projection=Camera3D.PROJECTION_ORTHOGONAL
		near=.1
		cull_mask=_actor_fade_mask
		size = (OVERHEAD_SIZE if view_name == "overhead" else DEFAULT_SIZE)+2*room_margin
	apply_pose()

func switch_view(view: String) -> bool:
	if view not in VIEWS or (view in ["first","third"] and not is_instance_valid(_actor)):
		return false
	var before := transform
	var previous_projection:=projection
	view_name = view
	reset_view()
	if not _reduced_motion:
		_transition_from = before
		_transition_to = transform
		_transition_time = CAMERA_TRANSITION
		transform = before
		# Keep the same active camera, no duplicate render or model switching.
		if previous_projection!=projection:
			_transition_time=CAMERA_TRANSITION
	return true

func orbit(relative: Vector2) -> void:
	if not relative.is_finite():return
	if _is_follow() or view_name=="free":
		_look_yaw=wrapf(_look_yaw-relative.x*.005,-PI,PI)
		if view_name in ["first","free"]:
			_look_pitch=clampf(_look_pitch+relative.y*.004,-1.48,1.48)
		else:
			_follow_height=clampf(_follow_height+relative.y*.006,1.15,2.8)
	else:
		yaw = clampf(yaw-relative.x*0.005,0.14,1.40)
		if view_name == "dollhouse":
			tilt = clampf(tilt+relative.y*0.004,0.34,0.86)
	apply_pose()

func zoom(delta: float) -> void:
	if not is_finite(delta): return
	delta=clampf(delta,-20.0,20.0)
	if view_name=="free":
		flight.y+=delta*.35
	elif view_name=="first":
		fov=clampf(fov-delta*5.0,44.0,82.0)
	elif view_name=="third":
		_follow_distance=clampf(_follow_distance*exp(-delta*.14),1.10,3.8)
	else:
		size = clampf(size*exp(-delta*0.14),MIN_SIZE,MAX_SIZE+2*room_margin)
	apply_pose()

func pan(relative: Vector2) -> void:
	if not relative.is_finite():return
	if _is_follow() or view_name=="free":
		# Two fingers turn the viewpoint, never teleport the character.
		orbit(relative*.55)
		return
	var right := global_transform.basis.x
	var forward := Vector3(-sin(yaw),0,-cos(yaw))
	var scale_factor := size/maxf(get_viewport().get_visible_rect().size.y,1.0)
	pan_offset += (-right*relative.x+forward*relative.y)*scale_factor
	pan_offset.x = clampf(pan_offset.x,-2.5,2.5)
	pan_offset.z = clampf(pan_offset.z,-2.5,2.5)
	pan_offset.y = 0
	apply_pose()

func apply_pose() -> void:
	_transition_time=0.0
	if view_name=="free":
		flight=flight.clamp(Vector3(-9,.12,-9),Vector3(9,12,9))
		position=flight
		rotation=Vector3(-_look_pitch,_look_yaw-PI,0)
		_transition_to=transform
		return
	if _is_follow() and is_instance_valid(_actor):
		transform=_follow_pose()
		_transition_to=transform
		return
	var angle := 1.48 if view_name=="overhead" else tilt
	var offset := Vector3(sin(yaw)*cos(angle),sin(angle),cos(yaw)*cos(angle))*RANGE
	var target := focus+pan_offset
	position=target+offset
	look_at(target,Vector3.UP)
	_transition_to=transform

func ground_point(screen_pos: Vector2) -> Variant:
	var origin := project_ray_origin(screen_pos)
	var direction := project_ray_normal(screen_pos)
	if absf(direction.y) < 0.0001:
		return null
	var k := -origin.y / direction.y
	return null if k < 0 else origin + direction * k
