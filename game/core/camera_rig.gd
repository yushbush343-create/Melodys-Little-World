extends Camera3D
## Orthographic dollhouse view constrained so cutaway walls stay behind the room.
const DEFAULT_YAW := 0.65
const DEFAULT_TILT := 0.58
const DEFAULT_SIZE := 9.2
const OVERHEAD_SIZE := 10.6
const MIN_SIZE := 4.3
const MAX_SIZE := 12.0
const RANGE := 15.0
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

func _process(delta: float) -> void:
	if _transition_time <= 0.0:
		return
	_transition_time = maxf(0., _transition_time-maxf(delta,0.))
	var f := 1.0-_transition_time/.34
	var ease := f*f*(3.-2.*f)
	transform = _transition_from.interpolate_with(_transition_to,ease)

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
	size = OVERHEAD_SIZE if view_name == "overhead" else DEFAULT_SIZE
	pan_offset = Vector3.ZERO
	apply_pose()

func switch_view(view: String) -> bool:
	if view != "dollhouse" and view != "overhead":
		return false
	var before := transform
	view_name = view
	reset_view()
	if not _reduced_motion:
		_transition_from = before
		_transition_to = transform
		_transition_time = .34
		transform = before
	return true

func orbit(relative: Vector2) -> void:
	yaw = clampf(yaw - relative.x * 0.005, 0.14, 1.40)
	if view_name == "dollhouse":
		tilt = clampf(tilt + relative.y * 0.004, 0.34, 0.86)
	apply_pose()

func zoom(delta: float) -> void:
	if not is_finite(delta):
		return
	size = clampf(size * exp(-delta * 0.14), MIN_SIZE, MAX_SIZE)
	apply_pose()

func pan(relative: Vector2) -> void:
	var right := global_transform.basis.x
	var forward := Vector3(-sin(yaw), 0, -cos(yaw))
	var scale_factor := size / maxf(get_viewport().get_visible_rect().size.y, 1.0)
	pan_offset += (-right * relative.x + forward * relative.y) * scale_factor
	pan_offset.x = clampf(pan_offset.x, -2.5, 2.5)
	pan_offset.z = clampf(pan_offset.z, -2.5, 2.5)
	pan_offset.y = 0
	apply_pose()

func apply_pose() -> void:
	_transition_time = 0.0
	var angle := 1.48 if view_name == "overhead" else tilt
	var offset := Vector3(sin(yaw) * cos(angle), sin(angle), cos(yaw) * cos(angle)) * RANGE
	var target := focus + pan_offset
	position = target + offset
	look_at(target, Vector3.UP)

func ground_point(screen_pos: Vector2) -> Variant:
	var origin := project_ray_origin(screen_pos)
	var direction := project_ray_normal(screen_pos)
	if absf(direction.y) < 0.0001:
		return null
	var k := -origin.y / direction.y
	return null if k < 0 else origin + direction * k
