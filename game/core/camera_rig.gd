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
var open_air:=false # no walls or ceiling to stay inside

func travel(input:Vector2,delta:float)->Vector2:
	var facing:=_shown.x if view_name=="third" else _look_yaw # up on the stick is up on the screen
	var forward:=Vector2(sin(facing),cos(facing))
	var motion:=forward*(-input.y)+Vector2(-forward.y,forward.x)*input.x
	if view_name=="free" and not motion.is_zero_approx():
		flight+=Vector3(motion.x,0,motion.y)*minf(delta,.1)*3.2
		apply_pose()
	return motion
const ROOM_MIN := Vector2(-3.04,-2.10)
const ROOM_MAX := Vector2(3.04,2.10)
var _actor: Node3D
var _obstacles:Array[AABB]=[]
var _solids:Array=[] # walls and door frames by their real shape: [box, shape, world to shape]
var _detour:=Vector2.ZERO # extra turn, and the lowest height, that see her past furniture
var _look_yaw := 0.0
var _look_pitch := .30
var _follow_distance := 2.9
# What the third-person view shows right now; it eases toward the three above.
var _shown := Vector3(0,.32,2.9)
var _since_drag := 9.
var _actor_was := Vector3.ZERO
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

## Walls with holes in them need more than a box.
func set_obstacle_meshes(meshes:Array)->void:
	_solids=[]
	for m:MeshInstance3D in meshes:
		if m.mesh==null or not m.is_visible_in_tree():continue
		var shape:=m.mesh.generate_triangle_mesh()
		if shape:_solids.append([m.global_transform*m.get_aabb(),shape,m.global_transform.affine_inverse()])

# How far the view line runs before a wall, the ceiling or furniture.
func _clear_distance(target:Vector3,back:Vector3,distance:float)->float:
	var low:=Vector3(ROOM_MIN.x-room_margin,.18,ROOM_MIN.y-room_margin)
	var high:=Vector3(ROOM_MAX.x+room_margin,2.86,ROOM_MAX.y+room_margin)
	if open_air:
		low-=Vector3(3,0,3)
		high+=Vector3(3,6,3)
	for i in 3:
		if absf(back[i])>.0001:distance=minf(distance,maxf(0.,((high[i] if back[i]>0. else low[i])-target[i])/back[i]))
	for box in _obstacles:
		# The bed she lies on or the rug she stands on must not blind the camera.
		if box.has_point(target):continue
		var near_:=target.distance_to(target.clamp(box.position,box.end))
		var solid:=box.grow(clampf(near_-.02,0.,.17))
		var hit:Variant=solid.intersects_segment(target,target+back*distance)
		if hit is Vector3:distance=maxf(0.,target.distance_to(hit)-.05)
	for solid in _solids:
		if not solid[0].grow(.1).intersects_segment(target,target+back*distance) is Vector3:continue
		var at:Dictionary=solid[1].intersect_segment(solid[2]*target,solid[2]*(target+back*(distance+.25)))
		if not at.is_empty():distance=maxf(0.,minf(distance,target.distance_to(solid[2].affine_inverse()*at.position)-.25))
	return distance

func _back(angle:float,pitch:float)->Vector3:
	return Vector3(-sin(angle)*cos(pitch),sin(pitch),-cos(angle)*cos(pitch))

func _tall()->float:return _actor.get_meta("tall",1.)
func _lift()->float:return _actor.get_meta("lift",0.)
func _follow_target()->Vector3:return _actor.global_position+Vector3(0,.77*_tall()+_lift(),0)

# Eases the third-person view: swings in behind her when she walks and nobody is
# steering the camera, and looks from higher up when something is in the way.
func _ease_follow(delta:float)->void:
	_since_drag+=delta
	var step:=_actor.global_position-_actor_was
	_actor_was=_actor.global_position
	if _since_drag>1.1 and step.length()>.002 and step.length()<.4:
		var turn:=angle_difference(_look_yaw,atan2(step.x,step.z))
		# Walking toward the camera keeps it still, so it never spins around.
		if absf(turn)<2.3:_look_yaw=wrapf(_look_yaw+turn*(1.-exp(-delta*1.3)),-PI,PI)
	var target:=_follow_target()
	var pitch:=_look_pitch
	var room_for:=_clear_distance(target,_back(_look_yaw,pitch),_follow_distance)
	var want:=minf(1.7,_follow_distance)
	var best:=Vector2.ZERO
	if room_for<want:
		# A peek from above or from the side, never straight down. Staying put wins a tie.
		var score:=-INF
		for turn:float in [0.,.45,-.45,.9,-.9,1.5,-1.5,2.2,-2.2]:
			for higher:float in [0.,.5,.72,.92]:
				if higher>0. and higher<=_look_pitch:continue
				var there:=_clear_distance(target,_back(_look_yaw+turn,maxf(pitch,higher)),_follow_distance)
				var worth:=minf(there,want)-.16*absf(turn)-.22*higher+(.2 if Vector2(turn,higher)==_detour else 0.)
				if worth>score:
					score=worth
					best=Vector2(turn,higher)
					room_for=there
	_detour=best
	pitch=maxf(pitch,best.y)
	var k:=1. if _reduced_motion else 1.-exp(-maxf(0.,delta)*7.)
	_shown.x=wrapf(_shown.x+angle_difference(_shown.x,_look_yaw+best.x)*k,-PI,PI)
	_shown.y=lerpf(_shown.y,pitch,k)
	_shown.z=lerpf(_shown.z,room_for,k*.6)

func _is_follow() -> bool:
	return view_name in ["first","third"]

func _process(delta: float) -> void:
	if _is_follow() and is_instance_valid(_actor):
		if view_name=="third":_ease_follow(delta)
		_transition_to = _follow_pose()
	if _transition_time > 0.0:
		_transition_time = maxf(0.,_transition_time-maxf(delta,0.))
		var f := 1.0-_transition_time/CAMERA_TRANSITION
		var ease := f*f*(3.-2.*f)
		transform = _transition_from.interpolate_with(_transition_to,ease)
	elif _is_follow() and is_instance_valid(_actor):
		transform=_transition_to

func _follow_pose() -> Transform3D:
	var origin := _actor.global_position
	var target:Vector3
	var pos:Vector3
	if view_name=="first":
		# Stable eye-level POV with user-controlled world look direction. Actor
		# turning during tap-to-walk never flips the camera away from the target.
		# The full mesh stays in the scene,
		# only this camera masks the actor layer while inside the character.
		var forward := Vector3(sin(_look_yaw),0,cos(_look_yaw))
		pos=origin+Vector3(0,.93+(_tall()-1.)*.75+_lift(),0)+forward*.13
		target=pos+Vector3(forward.x*cos(_look_pitch),-sin(_look_pitch),forward.z*cos(_look_pitch))
	else:
		target=_follow_target()
		var back:=_back(_shown.x,_shown.y)
		pos=target+back*maxf(.45,_clear_distance(target,back,_shown.z))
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
	_look_pitch=.10
	_follow_distance=2.9
	pan_offset = Vector3.ZERO
	if _is_follow() or view_name=="free":
		if view_name=="free":
			flight=Vector3(0,1.6,1.9+room_margin)
			_look_yaw=PI
		if view_name=="first" and is_instance_valid(_actor):
			var p:=_actor.global_position
			_look_yaw=atan2(-p.x,-p.z) if Vector2(p.x,p.z).length()>.25 else _actor.global_rotation.y
		if view_name=="third" and is_instance_valid(_actor):
			_look_yaw=_actor.global_rotation.y
			_look_pitch=.32
			_actor_was=_actor.global_position
			_shown=Vector3(_look_yaw,_look_pitch,_follow_distance)
			_ease_follow(9.) # start from a clear spot, not through a wall
		projection=Camera3D.PROJECTION_PERSPECTIVE
		fov=72.0 if view_name=="first" else 55.0
		near=.045
		cull_mask=_actor_fade_mask & ~HERO_LAYER if view_name=="first" else _actor_fade_mask
	else:
		projection=Camera3D.PROJECTION_ORTHOGONAL
		near=.1
		cull_mask=_actor_fade_mask
		size = (OVERHEAD_SIZE if view_name == "overhead" else DEFAULT_SIZE)+2*room_margin
	apply_pose()

## Points a walking view a given way, after stepping through a door.
func look_along(turn:float)->void:
	if not _is_follow():return
	_look_yaw=turn
	_actor_was=_actor.global_position
	_shown=Vector3(turn,_look_pitch,_follow_distance)
	if view_name=="third":_ease_follow(9.)
	_transition_time=0.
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
			_look_pitch=clampf(_look_pitch+relative.y*.004,-.12,1.3)
			_since_drag=0.
			_shown.x=_look_yaw # her viewer's finger is never lagged behind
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
		_follow_distance=clampf(_follow_distance*exp(-delta*.14),1.4,4.4)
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
	pan_offset.x = clampf(pan_offset.x,-2.5-room_margin,2.5+room_margin)
	pan_offset.z = clampf(pan_offset.z,-2.5-room_margin,2.5+room_margin)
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
