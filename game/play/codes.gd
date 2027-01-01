extends RefCounted
## Outfits and rooms as text, to send to a friend. A code carries only the look
## or the furniture and its display name. Photos and hand-drawn prints stay local.
const House := preload("res://core/cottage.gd")
const Save := preload("res://core/world_save.gd")
const Outfits := preload("res://play/outfits.gd")
const Catalog := preload("res://scene/catalog.gd")
const ITEM_FIELDS := ["id","catalog","support","group","variant","state","x","y","z","yaw","scale","part_colors","stickers","mirror","locked","finish","tray"]
const MOST := 400000 # letters

static func write(kind:String,data:Dictionary)->String:
	var raw:=JSON.stringify(data).to_utf8_buffer()
	if raw.size()>Save.MAX_BYTES or kind not in ["LOOK","ROOM"]:return ""
	var code:="MELODY-%s-%s-END"%[kind,Marshalls.raw_to_base64(raw.compress(FileAccess.COMPRESSION_GZIP)).replace("+","_").replace("/",".").replace("=","")]
	return code if code.length()<=MOST else ""

## {"kind","data"} or {"why"}. Finds the code inside a whole pasted chat message,
## also when the chat app broke it into lines.
static func read(words:String)->Dictionary:
	if words.length()>MOST:return {"why":"That is too long for a code"}
	var tight:=RegEx.create_from_string("\\s+").sub(words,"",true)
	var hit:=RegEx.create_from_string("MELODY-(LOOK|ROOM)-([A-Za-z0-9_.]+)(-END)?").search(tight)
	if hit==null:return {"why":"There is no Melody code in that text"}
	if hit.get_string(3).is_empty():return {"why":"A piece of the code is missing. Copy all of it, up to END"}
	var b64:=hit.get_string(2).replace("_","+").replace(".","/")
	if b64.length()%4==1:return {"why":"That code is damaged. Ask for it again"}
	var zipped:=Marshalls.base64_to_raw(b64+"=".repeat((4-b64.length()%4)%4))
	# Reject invalid padding and sizes before asking the engine to unpack anything.
	if Marshalls.raw_to_base64(zipped).replace("=","")!=b64:return {"why":"That code is damaged. Ask for it again"}
	if zipped.size()<20 or zipped[0]!=0x1f or zipped[1]!=0x8b:return {"why":"That code is damaged. Ask for it again"}
	var expected:=zipped.decode_u32(zipped.size()-4)
	if expected<=0 or expected>Save.MAX_BYTES:return {"why":"That code is damaged or too large"}
	var raw:=zipped.decompress_dynamic(Save.MAX_BYTES,FileAccess.COMPRESSION_GZIP)
	if raw.is_empty() or expected!=raw.size() or crc(raw)!=zipped.decode_u32(zipped.size()-8):return {"why":"That code is damaged. Ask for it again"}
	var json:=JSON.new()
	if not deep_ok(raw) or json.parse(raw.get_string_from_utf8())!=OK or not json.data is Dictionary:return {"why":"That code is damaged. Ask for it again"}
	return {"kind":hit.get_string(1),"data":json.data}

static func deep_ok(raw:PackedByteArray)->bool:
	var depth:=0
	var quoted:=false
	var escaped:=false
	for b in raw:
		if quoted:
			if escaped:escaped=false
			elif b==0x5c:escaped=true
			elif b==0x22:quoted=false
		elif b==0x22:quoted=true
		elif b==0x7b or b==0x5b:
			depth+=1
			if depth>64:return false
		elif b==0x7d or b==0x5d:
			depth-=1
			if depth<0:return false
	return depth==0 and not quoted

static func crc(raw:PackedByteArray)->int:
	var table:=PackedInt64Array()
	for i in 256:
		var c:=i
		for k in 8:c=(c>>1)^0xEDB88320 if c&1 else c>>1
		table.append(c)
	var out:=0xFFFFFFFF
	for b in raw:out=(out>>8)^table[(out^b)&255]
	return out^0xFFFFFFFF

# --- outfits -----------------------------------------------------------------
static func _portable_design(original:Dictionary)->Dictionary:
	var design:Dictionary=original.duplicate(true)
	# Fabric she drew herself lives on this phone only.
	if str(design.get("shared",{}).get("shared_print","")).begins_with("print_"):
		design.shared.erase("shared_print")
		if design.shared.is_empty():design.erase("shared")
	for part in design.get("dyes",{}).keys():
		if str(part).begins_with("shared_print/print_"):design.dyes.erase(part)
	if design.has("dyes") and design.dyes.is_empty():design.erase("dyes")
	return design

static func look(one:Dictionary)->String:
	return write("LOOK",{"name":str(one.get("name","")).left(18),"design":_portable_design(one.design),"dress":one.dress})

static func _keys_ok(data:Dictionary,allowed:Array,limit:int)->bool:
	for key in data:
		if key not in allowed:return false
	var label:Variant=data.get("name","")
	return label is String and label.length()<=limit and (label.is_empty() or not Save._name(label).is_empty())

static func as_look(data:Dictionary)->Dictionary:
	if not _keys_ok(data,["name","design","dress"],18) or not Outfits.good(data):return {}
	if _portable_design(data.design)!=data.design:return {}
	var name_:=str(data.get("name","")).strip_edges().left(18)
	return {"name":name_ if not name_.is_empty() else "From a friend","file":"","design":data.design,"dress":data.dress}

# --- rooms --------------------------------------------------------------------
## One room, or the whole home with every room in it.
static func room(state:Dictionary,name_:String,whole:bool)->String:
	var h:=House.pack(state)
	if not whole:h={"active":0,"rooms":[h.rooms[int(h.active)]]}
	# House.pack copied everything. Filter that copy, including furniture in drawers.
	for r in h.rooms:
		for items in [r.layout]+r.storage.values():
			for item in items:
				for key in item.keys():
					if key not in ITEM_FIELDS:item.erase(key)
	var out:={"name":name_.left(Save.MAX_NAME),"style":state.style,"house":h}
	if state.has("palettes"):out.palettes=state.palettes
	return write("ROOM",out)

static func as_state(data:Dictionary)->Dictionary:
	if not _keys_ok(data,["name","style","house","palettes"],Save.MAX_NAME):return {}
	if data.get("style","plush") not in ["plush","clay","anime","toy"] or not House.valid(data.get("house")):return {}
	var h:Dictionary=data.house
	var seen:={}
	for r in h.rooms:
		if r.storage.size()>Save.MAX_ITEMS:return {}
		for items in [r.layout]+r.storage.values():
			if not items is Array or items.size()>Save.MAX_ITEMS:return {}
			for item in items:
				if not item is Dictionary or not item.get("catalog") is String:return {}
				for key in item:
					if key not in ITEM_FIELDS:return {}
				var sku:String=item.catalog
				if not seen.has(sku):
					if Catalog.get_def(sku).is_empty():return {}
					seen[sku]=true
	var state:=House.unpack(Save.default_state(),h,int(h.active))
	if data.has("style"):state.style=data.style
	if data.has("palettes"):state.palettes=data.palettes
	return state

static func things(data:Dictionary)->int:
	return data.house.rooms.reduce(func(n,r):return n+r.layout.size(),0)
