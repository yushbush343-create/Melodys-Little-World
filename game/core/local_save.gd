extends RefCounted
## Versioned, bounded offline state. One writer, synchronous commit at safe UI boundaries.
## Paths are fixed app-private names; the optional constructor argument is only for tests.
const VERSION := 1
const DEFAULT_PATH := "user://phase0.json"
const MAX_BYTES := 128 * 1024
const MAX_LAYOUT := 128
const PROP_IDS := ["berry_cushion","honey_basket","ribbon_stool"]
const MAX_DEPTH := 12
const MAX_VALUES := 4096
const BOOL_SETTINGS := ["shadows","lighting","effects","reduced_motion","audio","haptics","diagnostics"]
const PRESETS := preload("res://core/graphics.gd").PRESETS

var last_status := "missing"
var _path: String

func _init(path: String = DEFAULT_PATH) -> void:
	_path = ProjectSettings.globalize_path(path)

# Validate plain values before serialization: no Nodes, resources, vectors, paths,
# object deserialization, arbitrary key types, excessive/recursive arrays or NaNs.
func _plain(value: Variant, depth: int, budget: Array[int]) -> bool:
	budget[0] -= 1
	if depth > MAX_DEPTH or budget[0] < 0:
		return false
	match typeof(value):
		TYPE_NIL, TYPE_BOOL:
			return true
		TYPE_INT:
			return value >= -9007199254740991 and value <= 9007199254740991
		TYPE_FLOAT:
			return is_finite(value) and absf(value) <= 9007199254740991.0
		TYPE_STRING:
			return value.length() <= 256
		TYPE_ARRAY:
			if value.size() > MAX_LAYOUT: return false
			for child in value:
				if not _plain(child, depth + 1, budget): return false
			return true
		TYPE_DICTIONARY:
			if value.size() > 64: return false
			for key in value:
				if not key is String or key.length() > 64:
					return false
				if not _plain(value[key], depth + 1, budget): return false
			return true
	return false

func _number(v: Variant) -> bool:
	return (v is int or v is float) and is_finite(float(v))

func _validated(data: Dictionary) -> Dictionary:
	var budget: Array[int] = [MAX_VALUES]
	if not _plain(data, 0, budget):
		return {}
	var settings: Variant = data.get("settings")
	var layout: Variant = data.get("layout")
	var playing: Variant = data.get("playing")
	if not settings is Dictionary or not layout is Array or not playing is bool:
		return {}
	if layout.size() not in [0,PROP_IDS.size()]:
		return {}
	var seen: Array[String] = []
	var canonical_layout: Array = []
	for item in layout:
		if not item is Dictionary or item.size() != 4:
			return {}
		var id: Variant = item.get("id")
		var x: Variant = item.get("x")
		var z: Variant = item.get("z")
		var q: Variant = item.get("quarter")
		if not id is String or id not in PROP_IDS or id in seen:
			return {}
		if not _number(x) or not _number(z) or absf(x)>16.0 or absf(z)>16.0:
			return {}
		if not _number(q) or float(q) != floorf(float(q)) or q < 0 or q > 3:
			return {}
		seen.append(id)
		canonical_layout.append({"id":id,"x":float(x),"z":float(z),"quarter":int(q)})
	# Room rechecks floor bounds and collision against actual scene geometry.
	var preset: Variant = settings.get("preset")
	var fps: Variant = settings.get("fps")
	var scale_factor: Variant = settings.get("scale")
	if not preset is String or preset not in PRESETS:
		return {}
	if not (fps is int or fps is float) or (fps != 30 and fps != 60):
		return {}
	if not (scale_factor is int or scale_factor is float) or float(scale_factor) not in preload("res://core/graphics.gd").SCALES:
		return {}
	var volume: Variant = settings.get("volume")
	if not _number(volume) or volume < 0.0 or volume > 1.0:
		return {}
	var canonical := {"preset":preset,"fps":int(fps),"scale":float(scale_factor),"volume":float(volume)}
	if settings.has("physics"):
		if not settings.physics is bool:return {}
		canonical["physics"]=settings.physics
	if settings.has("msaa"):
		if not settings.msaa is bool:return {}
		if settings.msaa and scale_factor==1.0:canonical["msaa"]=true
	for key in BOOL_SETTINGS:
		if not settings.get(key) is bool:
			return {}
		canonical[key] = settings[key]
	return {"settings":canonical,"layout":canonical_layout,"playing":playing}

# Bound nesting *before* parsing untrusted bytes. JSON.parse() avoids engine error
# logs on intentionally corrupt fixtures. Raw string contents are ignored here.
func _shallow_enough(bytes: PackedByteArray) -> bool:
	var depth := 0
	var in_string := false
	var escaped := false
	for code in bytes:
		if code == 0: return false
		if in_string:
			if escaped: escaped = false
			elif code == 92: escaped = true
			elif code == 34: in_string = false
		elif code == 34:
			in_string = true
		elif code == 123 or code == 91:
			depth += 1
			if depth > MAX_DEPTH + 2: return false
		elif code == 125 or code == 93:
			depth -= 1
			if depth < 0: return false
	return depth == 0 and not in_string

func _inspect(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"status":"missing"}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null: return {"status":"invalid"}
	var length := f.get_length()
	if length <= 0 or length > MAX_BYTES:
		f.close()
		return {"status":"invalid"}
	var raw := f.get_buffer(length)
	f.close()
	if raw.size() != length or not _shallow_enough(raw):
		return {"status":"invalid"}
	var parser := JSON.new()
	if parser.parse(raw.get_string_from_utf8()) != OK or not parser.data is Dictionary:
		return {"status":"invalid"}
	var d: Dictionary = parser.data
	var version: Variant = d.get("version")
	if not (version is int or version is float) or not is_finite(float(version)) or floorf(float(version)) != float(version):
		return {"status":"invalid"}
	if version != VERSION:
		return {"status":"unsupported_version"}
	var candidate := _validated(d)
	if candidate.is_empty():
		return {"status":"invalid"}
	return {"status":"loaded","state":candidate}

func load_state() -> Dictionary:
	var found_invalid := false
	for pair in [[_path,"loaded"],[_path+".bak","recovered_backup"],[_path+".tmp","recovered_temp"]]:
		var result := _inspect(pair[0])
		if result.status == "unsupported_version":
			last_status = "unsupported_version"
			return {}
		if result.status == "loaded":
			last_status = pair[1]
			return result.state
		if result.status != "missing": found_invalid = true
	last_status = "invalid" if found_invalid else "missing"
	return {}

func save_state(data: Dictionary) -> bool:
	var normalized := _validated(data)
	if normalized.is_empty():
		last_status = "invalid_state"
		return false
	var main := _inspect(_path)
	var backup := _inspect(_path+".bak")
	var temp := _inspect(_path+".tmp")
	# Never downgrade or destroy an unknown-schema snapshot. The current build
	# cannot reconstruct it, even if an older backup is available.
	if main.status == "unsupported_version" or backup.status == "unsupported_version" or temp.status == "unsupported_version":
		last_status = "unsupported_version"
		return false
	normalized["version"] = VERSION
	var raw := JSON.stringify(normalized, "", true, true).to_utf8_buffer()
	if raw.size() > MAX_BYTES:
		last_status = "invalid_state"
		return false
	var staging := _path + ".tmp"
	# If the only valid snapshot is an interrupted first-save temp, promote it
	# before overwriting staging. Rotation below will preserve it.
	if main.status != "loaded" and backup.status != "loaded" and temp.status == "loaded":
		if DirAccess.rename_absolute(staging, _path) != OK:
			last_status = "write_failed"
			return false
		main = _inspect(_path)
	var f := FileAccess.open(staging, FileAccess.WRITE)
	if f == null:
		last_status = "write_failed"
		return false
	var wrote := f.store_buffer(raw)
	f.flush()
	var write_error := f.get_error()
	f.close()
	if not wrote or write_error != OK or _inspect(staging).status != "loaded" or FileAccess.get_file_as_bytes(staging) != raw:
		last_status = "write_failed"
		return false
	# Preserve the previous GOOD primary only. Never overwrite a good backup
	# with corrupt primary bytes.
	if main.status == "loaded":
		if DirAccess.rename_absolute(_path,_path+".bak") != OK:
			last_status = "write_failed"
			return false
	if DirAccess.rename_absolute(staging,_path) != OK:
		last_status = "write_failed"
		return false
	last_status = "saved"
	return true
