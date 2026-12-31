extends Node
## Rendering presets are deliberately independent of the character asset and geometry.
const PRESETS := ["high","balanced","battery","ultra","custom"]
const SCALES := [0.65,0.8,1.0,1.5,2.0]
const BOOL_KEYS := ["shadows","lighting","effects","reduced_motion","audio","haptics","diagnostics"]
const SAMPLE_LIMIT := 180

var _room: Node3D
var _sun: DirectionalLight3D
var _environment: Environment
var _dust: Node3D
var _motes: Array[MeshInstance3D] = []
var _origins: Array[Vector3] = []
var _clock := 0.0
var _samples := PackedFloat64Array()
var _sample_cursor := 0
var _last_tick := 0
var _options: Dictionary = default_options()

static func default_options() -> Dictionary:
	return {"preset":"balanced","fps":60,"scale":1.0,"shadows":true,"lighting":true,"effects":false,
		"reduced_motion":false,"audio":true,"volume":0.7,"haptics":false,"diagnostics":false}

static func preset_options(preset: String) -> Dictionary:
	var result := default_options()
	match preset:
		"high","ultra":
			result.merge({"preset":preset,"scale":1.5 if preset=="ultra" else 1.0,"effects":true},true)
		"battery":
			result.merge({"preset":"battery","fps":30,"scale":0.65,"shadows":false,"effects":false}, true)
		"custom":
			result["preset"] = "custom"
	return result

func setup(room: Node3D) -> void:
	_room = room
	_sun = room.get_node_or_null("AfternoonKey") as DirectionalLight3D
	for node in room.get_children():
		if node is WorldEnvironment:
			_environment = node.environment
			break
	_create_motes()
	apply(_options)

func apply(options: Dictionary) -> Dictionary:
	# Inputs are effective fields; if only a preset is supplied, use its defaults.
	var preset: Variant = options.get("preset","balanced")
	if not preset is String or not preset in PRESETS:
		preset = "balanced"
	var normalized := preset_options(preset)
	var fps: Variant = options.get("fps",normalized.fps)
	if typeof(fps) == TYPE_INT and fps in [30,60]:
		normalized.fps = fps
	var scale: Variant = options.get("scale",normalized.scale)
	if (scale is float or scale is int) and is_finite(float(scale)):
		for allowed in SCALES:
			if is_equal_approx(float(scale),allowed):
				normalized.scale = allowed
	var volume: Variant = options.get("volume",normalized.volume)
	if (volume is float or volume is int) and is_finite(float(volume)) and float(volume) >= 0.0 and float(volume) <= 1.0:
		normalized.volume = float(volume)
	for key in BOOL_KEYS:
		if options.has(key) and typeof(options[key]) == TYPE_BOOL:
			normalized[key] = options[key]
	if options.get("physics") is bool:normalized["physics"]=options.physics
	if options.get("msaa") is bool and options.msaa and normalized.scale==1.0:
		normalized["msaa"]=true
	_options = normalized
	Engine.max_fps = _options.fps
	if is_instance_valid(_room):
		var vp := _room.get_viewport()
		if vp:
			vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
			vp.scaling_3d_scale = _options.scale
			# High, Balanced and Battery all render original full-resolution mesh.
			vp.mesh_lod_threshold = 0.0
			# Native only. Sub-native MSAA can leak memory on Mali GPUs.
			vp.msaa_3d = Viewport.MSAA_2X if _options.get("msaa",false) else Viewport.MSAA_DISABLED
		if is_instance_valid(_sun):
			_sun.shadow_enabled = _options.shadows
			_sun.light_energy = 0.55 if _options.lighting else 0.0
			_sun.visible = _options.lighting
		if is_instance_valid(_environment):
			# Ambient fill remains if directional lighting is disabled.
			_environment.ambient_light_energy = 0.39 if _options.lighting else 0.82
		if is_instance_valid(_dust):
			_dust.visible = _options.effects
			if _options.reduced_motion:
				_reset_motes()
	_samples.clear()
	_sample_cursor = 0
	_last_tick = 0
	set_process(_options.diagnostics or (_options.effects and not _options.reduced_motion))
	return _options.duplicate()

func get_options() -> Dictionary:
	return _options.duplicate()

func _create_motes() -> void:
	# Four subtle little sunlit dust flecks near the window, not attached to Melody.
	if is_instance_valid(_dust):
		return
	_dust = Node3D.new()
	_dust.name = "OptionalWindowDust"
	_room.add_child(_dust)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("#fff1d4")
	var mesh := SphereMesh.new()
	mesh.radius = 0.015
	mesh.height = 0.03
	mesh.radial_segments = 5
	mesh.rings = 2
	mesh.material = mat
	_origins.assign([Vector3(-0.1,2.18,-1.86),Vector3(0.39,2.52,-1.66),Vector3(0.74,1.64,-1.48),Vector3(0.20,1.95,-1.12)])
	for origin in _origins:
		var fleck := MeshInstance3D.new()
		fleck.mesh = mesh
		fleck.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_dust.add_child(fleck)
		fleck.position = origin
		_motes.append(fleck)

func _reset_motes() -> void:
	for i in range(_motes.size()):
		_motes[i].position = _origins[i]

func _process(delta: float) -> void:
	if _options.effects and not _options.reduced_motion:
		_clock = fmod(_clock + delta * 0.4,TAU)
		for i in range(_motes.size()):
			var phase := _clock + i*1.57
			_motes[i].position = _origins[i] + Vector3(sin(phase)*0.09,cos(phase*2.0)*0.07,sin(phase*2.0)*0.08)
	if _options.diagnostics:
		# Actual interval between process callbacks; not GPU frame time.
		var now := Time.get_ticks_usec()
		if _last_tick > 0 and now > _last_tick:
			var ms := float(now - _last_tick) / 1000.0
			if _samples.size() < SAMPLE_LIMIT:
				_samples.append(ms)
			else:
				_samples[_sample_cursor] = ms
			_sample_cursor = (_sample_cursor + 1) % SAMPLE_LIMIT
		_last_tick = now

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_RESUMED:
		_last_tick = 0
		_samples.clear()
		_sample_cursor = 0

func frame_stats() -> Dictionary:
	if _samples.is_empty():
		return {"count":0,"average_ms":0.0,"p95_ms":0.0}
	var sorted := _samples.duplicate()
	sorted.sort()
	var sum := 0.0
	for ms in sorted:
		sum += ms
	var index := clampi(ceili(sorted.size()*0.95)-1,0,sorted.size()-1)
	return {"count":sorted.size(),"average_ms":sum/sorted.size(),"p95_ms":sorted[index]}

func get_diagnostics() -> String:
	if not _options.diagnostics:
		return "Diagnostics off"
	var stats := frame_stats()
	var fields: Array[String] = [
		"Target %d FPS | 3D scale %d%%" % [_options.fps,roundi(_options.scale*100)],
		"Live FPS: %d" % Engine.get_frames_per_second()
	]
	fields.append("Frame interval: %.1f ms avg / %.1f ms p95 (%d)" % [stats.average_ms,stats.p95_ms,stats.count] if stats.count > 0 else "Frame interval: collecting samples")
	if DisplayServer.get_name() != "headless" and is_instance_valid(_room):
		var vp := _room.get_viewport()
		var draw_calls := vp.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
		var primitives := vp.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)
		fields.append("Visible draw calls: %d | primitives: %d" % [draw_calls,primitives] if draw_calls > 0 else "Visible draws/primitives: unavailable")
	else:
		fields.append("Visible draws/primitives: unavailable (headless)")
	var static_bytes := Performance.get_monitor(Performance.MEMORY_STATIC)
	fields.append("Engine tracked memory: %.1f MiB" % (static_bytes/1048576.0) if static_bytes > 0 else "Engine tracked memory: unavailable")
	fields.append("GPU time / allocated VRAM / device memory: unavailable")
	return "\n".join(fields)
