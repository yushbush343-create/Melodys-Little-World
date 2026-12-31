extends RefCounted
## A bounded, offline 16×16 ink tile. Dots reveal the actual material underneath.
## This script is data-only for validation; instancing a catalog mesh is not required.
const SIDE := 16
const MAX_REGIONS := 4
const REPEATS := [1, 2, 4, 8]
const PALETTE := ["#AA4169", "#F68DAB", "#FFF4D7", "#EDB74F", "#81A98A", "#75ADC4", "#A08AB9", "#594254"]

static func default_design() -> Dictionary:
	return {"cells": ".".repeat(SIDE * SIDE), "colors": PALETTE.duplicate(), "repeat": 2}

static func _is_hex(raw: Variant) -> bool:
	if not raw is String or raw.length() != 7 or raw[0] != "#": return false
	for i in range(1, 7):
		if not "0123456789ABCDEFabcdef".contains(raw[i]): return false
	return true

static func _valid_design(d: Variant) -> bool:
	if not d is Dictionary or d.size() != 3 or not d.has_all(["cells", "colors", "repeat"]): return false
	if not d.cells is String or d.cells.length() != SIDE * SIDE: return false
	if not d.colors is Array or d.colors.size() != 8: return false
	if not d["repeat"] is int and not d["repeat"] is float: return false
	var count := float(d["repeat"])
	if not is_finite(count) or count < 1.0 or count > 8.0 or count != floor(count) or not int(count) in REPEATS: return false
	for c in d.colors:
		if not _is_hex(c): return false
	for i in d.cells.length():
		var code: int = d.cells.unicode_at(i)
		if code != 46 and (code < 48 or code > 55): return false
	return true

static func is_valid(sku: String, raw: Variant) -> bool:
	if not raw is Dictionary or raw.size() > MAX_REGIONS: return false
	# Load only on demand to avoid a circular preload with the catalog renderer.
	var catalog: Script = load("res://scene/catalog.gd")
	if catalog.get_color_parts(sku).is_empty(): return false
	if raw.is_empty(): return true
	var allowed := {}
	for part in catalog.get_pattern_parts(sku): allowed[part.id] = true
	for key in raw:
		if not key is String or not allowed.has(key) or not _valid_design(raw[key]): return false
	return true

static func canonical(sku: String, raw: Variant) -> Dictionary:
	if not is_valid(sku, raw): return {}
	var out := {}
	var keys: Array = raw.keys()
	keys.sort()
	for key in keys:
		var d: Dictionary = raw[key]
		if d.cells == ".".repeat(SIDE * SIDE): continue
		var colors: Array[String] = []
		for c in d.colors: colors.append(c.to_upper())
		out[key] = {"cells": d.cells, "colors": colors, "repeat": int(d["repeat"])}
	return out

## One RGBA tile column per active part, ordered by canonical key. Transparency
## means no ink, not a transparent piece of furniture. No user-tile global cache.
static func ink_atlas(designs: Dictionary) -> Image:
	var image := Image.create_empty(SIDE * MAX_REGIONS, SIDE, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	var slot := 0
	for key in designs:
		var d: Dictionary = designs[key]
		var colors: Array[Color] = []
		for c in d.colors: colors.append(Color(c))
		for y in SIDE:
			for x in SIDE:
				var index: int = d.cells.unicode_at(y * SIDE + x) - 48
				if index >= 0: image.set_pixel(slot * SIDE + x, y, colors[index])
		slot += 1
	return image

## One private, compact R8 lookup per section with actual ink; a mesh's geometry,
## indices, normals, vertex colors and ordinary material stay exactly as authored.
## Each byte is slot 1..4 (0 skips); VERTEX_ID is the original index in the mesh.
static func slot_image(tags: PackedByteArray, specs: Array, designs: Dictionary) -> Image:
	if tags.is_empty() or designs.is_empty(): return null
	var lut := PackedByteArray()
	lut.resize(specs.size())
	var keys := designs.keys()
	for region in specs.size():
		lut[region] = keys.find(specs[region][0]) + 1
	var w := mini(tags.size(), 256)
	var h := ceili(float(tags.size()) / w)
	var pixels := PackedByteArray()
	pixels.resize(w * h)
	var has_ink := false
	for i in tags.size():
		var slot := lut[tags[i]] if tags[i] < lut.size() else 0
		pixels[i] = slot
		if slot != 0: has_ink = true
	if not has_ink: return null
	return Image.create_from_data(w, h, false, Image.FORMAT_R8, pixels)

## Bounds of each actual printable part, not the item's outer box. A tiny bow or
## shallow drawer front still shows a complete tile, rather than sampling one dot.
static func region_bounds(tags: PackedByteArray, points: PackedVector3Array, count: int) -> Array[AABB]:
	var boxes: Array[AABB] = []
	boxes.resize(count)
	var seen := PackedByteArray()
	seen.resize(count)
	if points.size() != tags.size(): return []
	for i in tags.size():
		var part := int(tags[i])
		if part >= count: continue
		if seen[part]:
			boxes[part] = boxes[part].expand(points[i])
		else:
			boxes[part] = AABB(points[i], Vector3.ZERO)
			seen[part] = 1
	return boxes
