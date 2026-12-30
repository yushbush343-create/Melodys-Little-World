extends Node
## Reversible, private room material styles. Only the two authored scene instances
## are eligible: character, catalog, graphics effects, and HUD are excluded.
const CLAY_SHADER := preload("res://core/room_clay.gdshader")
const ANIME_SHADER := preload("res://core/room_anime.gdshader")
const TOY_SHADER := preload("res://core/room_toy.gdshader")
const PLUSH := "plush"
const CLAY := "clay"
const ANIME := "anime"
const TOY := "toy"
const STYLES := [PLUSH, CLAY, ANIME, TOY]
const STATIC_ROOM_PATHS := ["res://assets/room/strawberry_notions.scn", "res://assets/room/picnic_plate.scn"]

var _room: Node3D
var _environment: Environment
var _background := Color("#eddbd4")
var _style := PLUSH
var _slots: Array[Dictionary] = []
var _variant_materials: Dictionary = {}

func setup(room: Node3D) -> void:
	# Restore old room's instance overrides before taking a new snapshot.
	if is_instance_valid(_room):
		apply(PLUSH)
	_room = room
	_style = PLUSH
	_slots.clear()
	_variant_materials.clear()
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
	var alternatives := {CLAY: [], ANIME: [], TOY: []}
	for i in range(instance.mesh.get_surface_count()):
		originals.append(instance.get_surface_override_material(i))
		for finish in [CLAY, ANIME, TOY]:
			alternatives[finish].append(_variant_for(instance.get_active_material(i), finish))
	_slots.append({"node":instance, "material_override":original_override, "surface_overrides":originals, "variants":alternatives})

func _variant_for(original: Material, finish: String) -> Material:
	if original == null:
		return null
	var key := "%s/%d" % [finish, original.get_instance_id()]
	if _variant_materials.has(key):
		return _variant_materials[key]
	var result: Material
	if original is StandardMaterial3D and original.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and original.cull_mode == BaseMaterial3D.CULL_BACK:
		var shader := ShaderMaterial.new()
		match finish:
			CLAY:
				shader.resource_name = "Fired clay: " + original.resource_name
				shader.shader = CLAY_SHADER
			ANIME:
				shader.resource_name = "Painted anime: " + original.resource_name
				shader.shader = ANIME_SHADER
			TOY:
				shader.resource_name = "Miniature satin: " + original.resource_name
				shader.shader = TOY_SHADER
		shader.set_shader_parameter("albedo_multiplier", original.albedo_color)
		shader.set_shader_parameter("use_vertex_palette", original.vertex_color_use_as_albedo)
		if original.albedo_texture:
			shader.set_shader_parameter("source_albedo", original.albedo_texture)
		result = shader
	elif original is StandardMaterial3D:
		# Preserve transparency/culling and original texture slots in uncommon cases.
		var matte := original.duplicate(false) as StandardMaterial3D
		matte.metallic = 0.0
		var shade := Color.WHITE
		match finish:
			CLAY:
				matte.roughness = 0.86
				matte.metallic_specular = 0.22
				shade = Color("#efd2bd")
			ANIME:
				matte.roughness = 0.95
				matte.metallic_specular = 0.0
				matte.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
				matte.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
				shade = Color("#f9e6fb")
			TOY:
				matte.roughness = 0.42
				matte.metallic_specular = 0.40
				shade = Color("#efeae2")
		shade.a = 1.0
		matte.albedo_color = original.albedo_color * shade
		result = matte
	else:
		# Unknown authored shader/material stays unchanged.
		result = original
	_variant_materials[key] = result
	return result

func apply(style: String) -> bool:
	if style not in STYLES or not is_instance_valid(_room) or _slots.is_empty():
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
			for i in range(slot.variants[style].size()):
				mesh_node.set_surface_override_material(i,slot.variants[style][i])
	if is_instance_valid(_environment):
		match style:
			PLUSH: _environment.background_color = _background
			CLAY: _environment.background_color = Color("#e4c7b7")
			ANIME: _environment.background_color = Color("#e9dce9")
			TOY: _environment.background_color = Color("#d9d7d0")
	_style = style
	return true

func get_style() -> String:
	return _style
