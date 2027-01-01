extends RefCounted
## Phase 1 local worlds. Single-writer, file IDs never derived from player names.
const Legacy = preload("res://core/local_save.gd")
const Finish=preload("res://core/item_finish.gd")
const Catalog = preload("res://scene/catalog.gd")
const Wardrobe = preload("res://scene/wardrobe.gd")
const FabricPatterns = preload("res://core/fabric_patterns.gd")
const SurfaceStickers = preload("res://scene/surface_stickers.gd")
const CharacterCollection = preload("res://scene/character_collection.gd")
const Atelier = preload("res://scene/atelier_actor.gd")
const CharacterMotion = preload("res://scene/character_motion.gd")
const House=preload("res://core/cottage.gd")
const VERSION := 6
const DECOR_WORLD_VERSION := 4
const COLOR_WORLD_VERSION := 3
const LEGACY_WORLD_VERSION := 2
const ROOT := "user://worlds"
const MAX_BYTES := 2 * 1024 * 1024
const MAX_ITEMS := 256 # storage safety limit, not a currency/build limit
const MAX_NAME := 48
const MAX_DEPTH := 12
const SLOT_PREFIX := "w_"
const SUPPORTS := ["floor","wall_back","wall_left"]
const AUTONOMY_KEYS := ["idle","emotes","movement"]
const LEGACY_IDS := ["berry_cushion","honey_basket","ribbon_stool"]

var last_status := "missing"
var _root: String
var _active := ""
var _legacy_path: String
# Positive cache only. Validate against exact catalog-local mesh coordinates,
# never a probabilistic hash or a user cache file. Bound memory while scrolling slots.
var _trusted_anchors:Dictionary={}
const ANCHOR_CACHE_LIMIT:=512

func _init(directory: String = ROOT, legacy_path: String = "user://phase0.json", bootstrap:=true) -> void:
	_root = ProjectSettings.globalize_path(directory)
	_legacy_path = legacy_path
	if not bootstrap:return # inspect staged backups without creating or rewriting saves
	if not DirAccess.dir_exists_absolute(_root) and DirAccess.make_dir_recursive_absolute(_root) != OK:
		last_status = "write_failed"
		return
	_bootstrap()

static func default_state() -> Dictionary:
	return {"settings":preload("res://core/graphics.gd").default_options(),
		"layout":[],"playing":false,"style":"plush","favorites":[],"template":"furnished"}

# Optional, independent permissions for local autonomous variety. Off by
# default; never infer an enabled behavior merely from a saved animation ID.
static func is_valid_autonomy(raw:Variant)->bool:
	if not raw is Dictionary or raw.size()>AUTONOMY_KEYS.size():return false
	for key in raw:
		if not key is String or key not in AUTONOMY_KEYS or not raw[key] is bool:return false
	return true

static func canonical_autonomy(raw:Variant)->Dictionary:
	if not is_valid_autonomy(raw):return {}
	var sparse:Dictionary={}
	for key in AUTONOMY_KEYS:
		if raw.get(key,false):sparse[key]=true
	return sparse

static func _number(v: Variant) -> bool:
	return (v is int or v is float) and is_finite(float(v))

static func _slug(value: Variant) -> bool:
	if not value is String or value.length()<1 or value.length()>64:
		return false
	for code in value.to_ascii_buffer():
		if not ((code>=65 and code<=90) or (code>=97 and code<=122) or (code>=48 and code<=57) or code==95 or code==45):
			return false
	return true

static func _slot_id(value: Variant) -> bool:
	if not value is String or value.length()!=34 or not value.begins_with(SLOT_PREFIX):
		return false
	for code in value.substr(2).to_ascii_buffer():
		if not ((code>=48 and code<=57) or (code>=97 and code<=102)):
			return false
	return true

static func _name(value: Variant) -> String:
	if not value is String:
		return ""
	var result: String = value.strip_edges()
	if result.is_empty() or result.length()>MAX_NAME:
		return ""
	for i in result.length():
		var code := result.unicode_at(i)
		# Deny control and directional spoofing characters, but allow Unicode names.
		if code<32 or code==127 or (code>=0x202A and code<=0x202E) or (code>=0x2066 and code<=0x2069):
			return ""
	return result

func _base(id: String) -> String:
	return _root.path_join(id+".json")

func _active_path() -> String:
	return _root.path_join("active.json")

func _validated(data: Variant) -> Dictionary:
	if not data is Dictionary:
		return {}
	# Sparse optional fields are the only expansion of the authored state; do
	# not silently discard typos or future character preferences.
	for key in data:
		if key not in ["palettes","cottage","style","template","layout","favorites","settings","playing","wardrobe","character_design","atelier_looks","idle","mood","locomotion","autonomy"]:return {}
	var style: Variant = data.get("style")
	var template: Variant = data.get("template","furnished")
	if not template is String or template not in ["furnished","blank"]:
		return {}
	var layout: Variant = data.get("layout")
	var favorites: Variant = data.get("favorites")
	if not style is String or style not in ["plush","clay","anime","toy"] or not layout is Array or not favorites is Array:
		return {}
	if layout.size()>MAX_ITEMS or favorites.size()>MAX_ITEMS:
		return {}
	# Reuse tested Phase 0 options validator without its legacy item schema.
	var options := Legacy.new(_legacy_path)._validated({"settings":data.get("settings"),"layout":[],"playing":data.get("playing")})
	if options.is_empty():
		return {}
	var wardrobe_result:Dictionary=Wardrobe.validate_state(data.get("wardrobe",{}))
	if not wardrobe_result.get("ok",false):return {}
	var wardrobe:Dictionary=wardrobe_result.state
	var canonical := options
	var swatches:Variant=data.get("palettes",[])
	if not swatches is Array or swatches.size()>12:return {}
	for palette in swatches:
		if not palette is Array or palette.is_empty() or palette.size()>6:return {}
		for color in palette:
			if not Catalog._valid_rgb(color):return {}
	if not swatches.is_empty():canonical.palettes=swatches.duplicate(true)
	if not wardrobe.is_empty():
		canonical["wardrobe"]=wardrobe
	var design:Variant=data.get("character_design",{})
	if not CharacterCollection.is_valid_state(design):return {}
	var character:Dictionary=CharacterCollection.canonical_state(design)
	if not character.is_empty():canonical["character_design"]=character
	var looks:Variant=data.get("atelier_looks",{})
	if not Atelier.is_valid_looks(looks):return {}
	if not looks.is_empty():
		canonical["atelier_looks"]={}
		for id in looks:canonical.atelier_looks[id]=Atelier.canonical_state(looks[id])
	var idle:Variant=data.get("idle",CharacterMotion.DEFAULT_IDLE)
	if not CharacterMotion.is_valid_idle(idle):return {}
	if idle!=CharacterMotion.DEFAULT_IDLE:canonical["idle"]=idle
	var mood:Variant=data.get("mood",CharacterMotion.DEFAULT_MOOD)
	if not CharacterMotion.is_valid_mood(mood):return {}
	if mood!=CharacterMotion.DEFAULT_MOOD:canonical["mood"]=mood
	var locomotion:Variant=data.get("locomotion",CharacterMotion.DEFAULT_LOCOMOTION)
	if not CharacterMotion.is_valid_locomotion(locomotion):return {}
	if locomotion!=CharacterMotion.DEFAULT_LOCOMOTION:canonical["locomotion"]=locomotion
	var raw_autonomy:Variant=data.get("autonomy",{})
	if not is_valid_autonomy(raw_autonomy):return {}
	var autonomy:=canonical_autonomy(raw_autonomy)
	if not autonomy.is_empty():canonical["autonomy"]=autonomy
	var ids: Dictionary = {}
	var items: Array = []
	for value in layout:
		if not value is Dictionary or value.size()!=11+int(value.has("part_colors"))+int(value.has("patterns"))+int(value.has("stickers"))+int(value.has("mirror"))+int(value.has("locked"))+int(value.has("finish"))+int(value.has("tray")):
			return {}
		var id: Variant = value.get("id")
		var sku: Variant = value.get("catalog")
		var support: Variant = value.get("support")
		var group: Variant = value.get("group")
		var variant: Variant = value.get("variant")
		var state: Variant = value.get("state")
		if not _slug(id) or id in SUPPORTS or ids.has(id) or not _slug(sku) or not _slug(support):
			return {}
		if not group is String or (not group.is_empty() and not _slug(group)):
			return {}
		if not state is bool or not _number(variant) or float(variant)!=floorf(float(variant)) or variant<0 or variant>3:
			return {}
		var row := {"id":id,"catalog":sku,"support":support,"group":group,"state":state,"variant":int(variant)}
		for key in ["x","y","z","yaw","scale"]:
			var n: Variant = value.get(key)
			if not _number(n): return {}
			var bound := 360.0 if key=="yaw" else 128.0
			if key=="scale":
				if n<0.1 or n>5.0: return {}
			elif absf(float(n))>bound: return {}
			row[key] = float(n)
		var part_colors:Variant=value.get("part_colors",{})
		if not part_colors is Dictionary:return {}
		if not part_colors.is_empty():
			if not Catalog.is_valid_part_colors(sku,part_colors):return {}
			row["part_colors"]=Catalog.validate_part_colors(sku,part_colors)
		var patterns:Variant=value.get("patterns",{})
		if not patterns is Dictionary:return {}
		if not patterns.is_empty():
			if not FabricPatterns.is_valid(sku,patterns):return {}
			var ink:Dictionary=FabricPatterns.canonical(sku,patterns)
			if not ink.is_empty():row["patterns"]=ink
		var stickers:Variant=value.get("stickers",[])
		if not stickers is Array:return {}
		if not stickers.is_empty():
			if not SurfaceStickers.is_valid(sku,stickers):return {}
			var records:Array=SurfaceStickers.canonical(sku,stickers)
			if not _valid_anchors(sku,records):return {}
			row["stickers"]=records
		if not Finish.read(value,row):return {}
		ids[id]=support
		items.append(row)
	# Every non-surface support must refer to a present item. Resolve chains in
	# O(n): memoize visited roots and reject cycles instead of recursion.
	var rooted: Dictionary = {}
	for id in ids:
		var cursor: String = id
		var chain: Dictionary = {}
		while cursor not in SUPPORTS and not rooted.has(cursor):
			if chain.has(cursor) or not ids.has(cursor):
				return {}
			chain[cursor]=true
			cursor=ids[cursor]
		for member in chain:
			rooted[member]=true
	var favored: Dictionary = {}
	var favorite_values: Array = []
	for sku in favorites:
		if not _slug(sku) or favored.has(sku): return {}
		favored[sku]=true
		favorite_values.append(sku)
	canonical["layout"]=items
	canonical["style"]=style
	canonical["template"]=template
	canonical["favorites"]=favorite_values
	# The active layout stays in the existing editor fields, never duplicated.
	if data.has("cottage"):
		if not House.valid(data.cottage):return {}
		var h:Dictionary=data.cottage.duplicate(true)
		h.active=int(h.active)
		for i in h.rooms.size():
			var r:Dictionary=h.rooms[i]
			if i==h.active:
				if not r.layout.is_empty():return {}
				r.template=template
			else:
				var other=default_state()
				other.layout=r.layout
				var checked=_validated(other)
				if checked.is_empty():return {}
				r.layout=checked.layout
			if r.storage.size()>MAX_ITEMS:return {}
			var containers={}
			for item in (items if i==h.active else r.layout):
				var definition=Catalog.get_def(item.catalog)
				if definition.get("interactive")=="drawer":containers[item.id]=definition.get("trays",1)
			for owner in r.storage:
				if not containers.has(owner):return {}
				if not _slug(owner) or not r.storage[owner] is Array or r.storage[owner].size()>12:return {}
				var stored=default_state()
				stored.layout=r.storage[owner]
				var verified=_validated(stored)
				if verified.is_empty():return {}
				for obj in verified.layout:
					var spec=Catalog.get_def(obj.catalog)
					var compartment=false
					for tray in int(containers[owner]):
						if obj.group=="tray_"+str(tray):compartment=true
					if not compartment and obj.group!="":return {}
					if spec.get("mount")!="table" or spec.get("interactive")=="drawer" or obj.support!="floor":return {}
				r.storage[owner]=verified.layout
		canonical.cottage=h
	return canonical

func _valid_anchors(sku:String,records:Array)->bool:
	var pending:Array=[]
	var keys:Array[String]=[]
	for r in records:
		var key:=JSON.stringify([sku,r.section,r.p,r.n],"",false,true)
		if _trusted_anchors.has(key) or key in keys:continue
		keys.append(key)
		pending.append(r)
	if pending.is_empty():return true
	if not SurfaceStickers.valid_anchors(sku,pending):return false
	if _trusted_anchors.size()+keys.size()>ANCHOR_CACHE_LIMIT:_trusted_anchors.clear()
	for key in keys:_trusted_anchors[key]=true
	return true

# Frozen choice/color namespaces of the old readers. New choices may be
# added to an existing slot; checking only slot identity would accept impossible
# v3/v4 records and relabel them as newer wardrobe state.
const LEGACY_WEARABLES:={
	"hat":["berry_beret","flower_crown"],
	"bow":["lace_bow","star_bow"],
	"bag":["heart_pouch","blossom_satchel"],
	"neck":["petal_collar","ribbon_cape"],
	"wrist_left":["pearl_bracelet","flower_bracelet"],
	"wrist_right":["pearl_bracelet","flower_bracelet"],
	"sticker":["hood_heart","hood_star"],
	"dress":["berry_market_apron","picnic_check_dress","moonbeam_bed_jacket","tulip_tea_frock"]
}
const LEGACY_BODY_COLORS:=["hood","face","body","blush","bow","bag","paws","eyes","mouth","nose","embroidery",
	"cuffs","berry","berry_leaves","berry_seeds","ear_pin","patches","outfit_primary","outfit_trim"]

static func _legacy_wardrobe(raw:Variant,version:int)->bool:
	if not raw is Dictionary:return false
	for key in raw:
		if key not in ["choices","colors"]:return false
	var choices:Variant=raw.get("choices",{})
	var colors:Variant=raw.get("colors",{})
	if not choices is Dictionary or not colors is Dictionary:return false
	for slot in choices:
		if not slot is String or not LEGACY_WEARABLES.has(slot) or (version<DECOR_WORLD_VERSION and slot=="dress"):return false
		if not choices[slot] is String or choices[slot] not in LEGACY_WEARABLES[slot]:return false
	for key in colors:
		if not key is String:return false
		if key in LEGACY_BODY_COLORS:continue
		var known:=false
		for slot in LEGACY_WEARABLES:
			if version<DECOR_WORLD_VERSION and slot=="dress":continue
			if key==slot+"_primary" or key==slot+"_trim":known=true;break
		if not known:return false
	return true

# Keep JSON input bounded before parser, without interpreting quoted values.
func _shallow(raw: PackedByteArray) -> bool:
	var depth := 0
	var quoted := false
	var escaped := false
	for byte in raw:
		if byte==0: return false
		if quoted:
			if escaped: escaped=false
			elif byte==92: escaped=true
			elif byte==34: quoted=false
		elif byte==34: quoted=true
		elif byte==123 or byte==91:
			depth+=1
			if depth>MAX_DEPTH: return false
		elif byte==125 or byte==93:
			depth-=1
			if depth<0: return false
	return depth==0 and not quoted

func _inspect(path: String, id: String, pointer := false) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"status":"invalid" if DirAccess.dir_exists_absolute(path) else "missing"}
	var file := FileAccess.open(path,FileAccess.READ)
	if file==null: return {"status":"invalid"}
	var n := file.get_length()
	if n<=0 or n>MAX_BYTES:
		file.close()
		return {"status":"invalid"}
	var raw := file.get_buffer(n)
	file.close()
	if raw.size()!=n or not _shallow(raw):
		return {"status":"invalid"}
	var parser := JSON.new()
	if parser.parse(raw.get_string_from_utf8())!=OK or not parser.data is Dictionary:
		return {"status":"invalid"}
	var d: Dictionary = parser.data
	var v: Variant=d.get("version")
	if not _number(v) or float(v)!=floorf(float(v)): return {"status":"invalid"}
	if v!=VERSION and v!=5 and v!=DECOR_WORLD_VERSION and v!=COLOR_WORLD_VERSION and v!=LEGACY_WORLD_VERSION: return {"status":"unsupported_version"}
	if pointer:
		if not _slot_id(d.get("active")): return {"status":"invalid"}
		return {"status":"loaded","value":{"version":VERSION,"active":d.active}}
	if d.get("id")!=id or not _slot_id(d.get("id")):
		return {"status":"invalid"}
	var name := _name(d.get("name"))
	var updated: Variant = d.get("updated")
	var raw_state:Variant=d.get("state")
	# Version 2 predates region colors, wardrobe and new styles. Read its
	# original plain shape without rewriting disk; next explicit save is v6.
	if v==LEGACY_WORLD_VERSION:
		if not raw_state is Dictionary or raw_state.get("style") not in ["plush","clay"] or raw_state.has("wardrobe") or not raw_state.get("layout") is Array:
			return {"status":"invalid"}
		for item in raw_state.layout:
			if item is Dictionary and item.has("part_colors"):return {"status":"invalid"}
	# v3 added the original seven wardrobe slots and furniture colour regions.
	# Never silently relabel newer fields under a legacy envelope, even if empty.
	if v < VERSION and raw_state is Dictionary and (raw_state.has("cottage") or raw_state.has("palettes")):return {"status":"invalid"}
	if v < 5:
		if not raw_state is Dictionary or not raw_state.get("layout") is Array:return {"status":"invalid"}
		if raw_state.has("character_design") or raw_state.has("atelier_looks") or raw_state.has("idle") or raw_state.has("mood") or raw_state.has("locomotion") or raw_state.has("autonomy"):return {"status":"invalid"}
		if v < DECOR_WORLD_VERSION:
			for item in raw_state.layout:
				if item is Dictionary and (item.has("patterns") or item.has("stickers")):return {"status":"invalid"}
		if v>=COLOR_WORLD_VERSION and not _legacy_wardrobe(raw_state.get("wardrobe",{}),int(v)):return {"status":"invalid"}
	var state := _validated(raw_state)
	if name.is_empty() or not _number(updated) or updated<0 or updated>9007199254740991 or floorf(float(updated))!=float(updated) or state.is_empty():
		return {"status":"invalid"}
	return {"status":"loaded","value":{"version":VERSION,"id":id,"name":name,"updated":int(updated),"state":state}}

func _read(base: String, id: String, pointer := false) -> Dictionary:
	var invalid := false
	for pair in [["","loaded"],[".bak","recovered_backup"],[".tmp","recovered_temp"]]:
		var result := _inspect(base+str(pair[0]),id,pointer)
		if result.status=="unsupported_version": return result
		if result.status=="loaded": return {"status":pair[1],"value":result.value}
		if result.status!="missing": invalid=true
	return {"status":"invalid" if invalid else "missing"}

func _commit(base: String, id: String, payload: Dictionary, pointer := false) -> bool:
	var main := _inspect(base,id,pointer)
	var previous := _inspect(base+".bak",id,pointer)
	var pending := _inspect(base+".tmp",id,pointer)
	for entry in [main,previous,pending]:
		if entry.status=="unsupported_version":
			last_status="unsupported_version"
			return false
	var raw := JSON.stringify(payload,"",true,true).to_utf8_buffer()
	if raw.size()>MAX_BYTES:
		last_status="invalid_state"
		return false
	var temp := base+".tmp"
	if main.status!="loaded" and previous.status!="loaded" and pending.status=="loaded":
		if DirAccess.rename_absolute(temp,base)!=OK:
			last_status="write_failed"
			return false
		main=_inspect(base,id,pointer)
	var f:=FileAccess.open(temp,FileAccess.WRITE)
	if f==null:
		last_status="write_failed"
		return false
	var written:=f.store_buffer(raw)
	f.flush()
	var err:=f.get_error()
	f.close()
	if not written or err!=OK or _inspect(temp,id,pointer).status!="loaded" or FileAccess.get_file_as_bytes(temp)!=raw:
		last_status="write_failed"
		return false
	if main.status=="loaded" and DirAccess.rename_absolute(base,base+".bak")!=OK:
		last_status="write_failed"
		return false
	if DirAccess.rename_absolute(temp,base)!=OK:
		last_status="write_failed"
		return false
	last_status="saved"
	return true

func _slot_ids() -> Array[String]:
	var ids: Array[String]=[]
	var dir:=DirAccess.open(_root)
	if dir==null: return ids
	for filename in dir.get_files():
		var id:=filename.get_slice(".",0)
		if _slot_id(id) and filename in [id+".json",id+".json.bak",id+".json.tmp"] and id not in ids:
			ids.append(id)
	ids.sort()
	return ids

func list_worlds() -> Array:
	var results: Array = []
	for id in _slot_ids():
		var entry:=_read(_base(id),id)
		if entry.has("value"):
			var d: Dictionary=entry.value
			results.append({"id":id,"name":d.name,"updated":d.updated})
	results.sort_custom(func(a,b): return a.updated>b.updated or (a.updated==b.updated and a.id<b.id))
	return results

func get_active_id() -> String:
	return _active

func _new_world(name: String, data: Dictionary) -> String:
	var canonical:=_validated(data)
	if canonical.is_empty() or name.is_empty():
		last_status="invalid_state"
		return ""
	for attempt in 8:
		var id:=SLOT_PREFIX+Crypto.new().generate_random_bytes(16).hex_encode()
		if not _slot_id(id): continue
		var path:=_base(id)
		var exists:=false
		for suffix in ["",".bak",".tmp"]:
			if FileAccess.file_exists(path+suffix) or DirAccess.dir_exists_absolute(path+suffix):
				exists=true
		if exists: continue
		var payload:={"version":VERSION,"id":id,"name":name,"updated":int(Time.get_unix_time_from_system()),"state":canonical}
		return id if _commit(path,id,payload) else ""
	last_status="write_failed"
	return ""

func create_world(name: String, template: String = "blank") -> String:
	var state:=default_state()
	if template=="cottage":return _new_world(_name(name),House.unpack(state,House.complete(),0))
	state.template=template
	return _new_world(_name(name),state)

func create_house(name:String,house:Dictionary)->String:
	return _new_world(_name(name),House.unpack(default_state(),house,0)) if House.valid(house) else ""

func select_world(id: String) -> bool:
	if not _slot_id(id):
		last_status="invalid_id"
		return false
	var entry:=_read(_base(id),id)
	if not entry.has("value"):
		last_status=entry.status
		return false
	if not _commit(_active_path(),"",{"version":VERSION,"active":id},true):
		return false
	_active=id
	last_status="selected"
	return true

func load_world(id: String) -> Dictionary:
	if not _slot_id(id):
		last_status="invalid_id"
		return {}
	var entry:=_read(_base(id),id)
	last_status=entry.status
	return entry.value.state if entry.has("value") else {}

func save_world(id: String, data: Dictionary) -> bool:
	if not _slot_id(id):
		last_status="invalid_id"
		return false
	var canonical:=_validated(data)
	if canonical.is_empty():
		last_status="invalid_state"
		return false
	var entry:=_read(_base(id),id)
	if not entry.has("value"):
		last_status=entry.status
		return false
	var payload: Dictionary=entry.value
	payload.state=canonical
	payload.updated=int(Time.get_unix_time_from_system())
	return _commit(_base(id),id,payload)

func rename_world(id: String, name: String) -> bool:
	if not _slot_id(id):
		last_status="invalid_id"
		return false
	var new_name:=_name(name)
	if new_name.is_empty():
		last_status="invalid_name"
		return false
	var entry:=_read(_base(id),id)
	if not entry.has("value"):
		last_status=entry.status
		return false
	var payload: Dictionary=entry.value
	payload.name=new_name
	payload.updated=int(Time.get_unix_time_from_system())
	return _commit(_base(id),id,payload)

func _migrate_legacy(old: Dictionary) -> Dictionary:
	var state:=old.duplicate(true)
	state.style="plush"
	state.template="furnished"
	state.favorites=[]
	var items: Array=[]
	for row in old.layout:
		items.append({"id":row.id,"catalog":row.id,"x":row.x,"y":0.045,"z":row.z,
			"yaw":float(row.quarter)*90.0,"scale":1.0,"variant":0,"support":"floor","group":"","state":false})
	state.layout=items
	return state

func _bootstrap() -> void:
	var marker:=_read(_active_path(),"",true)
	if marker.status=="unsupported_version":
		last_status="unsupported_version"
		return
	var ids:=_slot_ids()
	if marker.has("value"):
		var id: String=marker.value.active
		var chosen:=_read(_base(id),id)
		if chosen.has("value"):
			_active=id
			last_status=marker.status
			return
		# A known active world that cannot be opened must not silently become
		# another world. Player may explicitly select a different valid slot.
		last_status=chosen.status
		return
	if not ids.is_empty():
		var worlds:=list_worlds()
		if not worlds.is_empty():
			select_world(worlds[0].id)
		else:
			last_status="invalid"
		return
	var legacy:=Legacy.new(_legacy_path)
	var old: Dictionary=legacy.load_state()
	var migration:=not old.is_empty()
	var initial:=_migrate_legacy(old) if migration else default_state()
	var id:=_new_world("Berry bedroom",initial)
	if not id.is_empty() and select_world(id):
		last_status="migrated" if migration else "created"
