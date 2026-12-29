extends Node
## Reversible, private room material styles. Only the two authored scene instances
## are eligible: character, catalog, graphics effects, and HUD are excluded.
const CLAY_SHADER := preload("res://core/room_clay.gdshader")
const PLUSH := "plush"
const CLAY := "clay"
const STATIC_ROOM_PATHS := ["res://assets/room/strawberry_notions.scn", "res://assets/room/picnic_plate.scn"]

var _room: Node3D
var _environment: Environment
var _background := Color("#eddbd4")
var _style := PLUSH
var _slots: Array[Dictionary] = []
var _clay_materials: Dictionary = {}

func setup(room: Node3D) -> void:
	# Restore old room's instance overrides before taking a new snapshot.
	if is_instance_valid(_room):
		apply(PLUSH)
	_room = room
	_style = PLUSH
	_slots.clear()
	_clay_materials.clear()
	_environment = null
	for child in room.get_children():
		if child is WorldEnvironment:
			_environment = child.environment
			if _environment:
				_background = _environment.background_color
		# Explicit allowlist, not a broad traversal that could include Melody.
		if child.scene_file_path not in STATIC_ROOM_PATHS:
			continue
		_capture_mesh(child)
		for mesh_node in child.find_children("*", "MeshInstance3D", true, false):
			_capture_mesh(mesh_node)

func _capture_mesh(node: Node) -> void:
	if not node is MeshInstance3D or node.mesh == null:
		return
	var instance := node as MeshInstance3D
	var original_override := instance.material_override
	var originals: Array[Material] = []
	var alternatives: Array[Material] = []
	for i in range(instance.mesh.get_surface_count()):
		originals.append(instance.get_surface_override_material(i))
		alternatives.append(_clay_for(instance.get_active_material(i)))
	_slots.append({"node":instance, "material_override":original_override, "surface_overrides":originals, "clays":alternatives})

func _clay_for(original: Material) -> Material:
	if original == null:
		return null
	var key := original.get_instance_id()
	if _clay_materials.has(key):
		return _clay_materials[key]
	var clay: Material
	if original is StandardMaterial3D and original.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and original.cull_mode == BaseMaterial3D.CULL_BACK:
		var shader := ShaderMaterial.new()
		shader.resource_name = "Fired clay: " + original.resource_name
		shader.shader = CLAY_SHADER
		shader.set_shader_parameter("albedo_multiplier", original.albedo_color)
		shader.set_shader_parameter("use_vertex_palette", original.vertex_color_use_as_albedo)
		if original.albedo_texture:
			shader.set_shader_parameter("source_albedo", original.albedo_texture)
		clay = shader
	elif original is StandardMaterial3D:
		# Preserve transparency/culling and original texture slots in uncommon cases.
		var matte := original.duplicate(false) as StandardMaterial3D
		matte.roughness = 0.86
		matte.metallic = 0.0
		matte.metallic_specular = 0.22
		var shade := Color("#efd2bd")
		shade.a = 1.0
		matte.albedo_color = original.albedo_color * shade
		clay = matte
	else:
		# Unknown authored shader/material left unchanged, not silently replaced.
		clay = original
	_clay_materials[key] = clay
	return clay

func apply(style: String) -> bool:
	if style not in [PLUSH, CLAY] or not is_instance_valid(_room) or _slots.is_empty():
		return false
	for slot in _slots:
		var mesh_node: MeshInstance3D = slot.node
		if not is_instance_valid(mesh_node):
			continue
		if style == PLUSH:
			mesh_node.material_override = slot.material_override
			for i in range(slot.surface_overrides.size()):
				mesh_node.set_surface_override_material(i,slot.surface_overrides[i])
		else:
			mesh_node.material_override = null
			for i in range(slot.clays.size()):
				mesh_node.set_surface_override_material(i,slot.clays[i])
	if is_instance_valid(_environment):
		_environment.background_color = _background if style == PLUSH else Color("#e4c7b7")
	_style = style
	return true

func get_style() -> String:
	return _style
