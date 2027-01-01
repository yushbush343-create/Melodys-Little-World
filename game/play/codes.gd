extends RefCounted
## Outfits and rooms as text, to send to a friend. A code carries only the look
## or the furniture: no photos, drawings, names of people or anything else.
const House := preload("res://core/cottage.gd")
const Save := preload("res://core/world_save.gd")
const Outfits := preload("res://play/outfits.gd")
const MOST := 400000 # letters

static func write(kind:String,data:Dictionary)->String:
	return "MELODY-%s-%s-END"%[kind,Marshalls.raw_to_base64(JSON.stringify(data).to_utf8_buffer().compress(FileAccess.COMPRESSION_GZIP)).replace("+","_").replace("/",".").replace("=","")]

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
	# A gzip ends with its own checksum, so a changed letter never gets through.
	if zipped.size()<20 or zipped[0]!=0x1f or zipped[1]!=0x8b:return {"why":"That code is damaged. Ask for it again"}
	var raw:=zipped.decompress_dynamic(Save.MAX_BYTES,FileAccess.COMPRESSION_GZIP)
	if raw.is_empty() or zipped.decode_u32(zipped.size()-4)!=raw.size() or crc(raw)!=zipped.decode_u32(zipped.size()-8):return {"why":"That code is damaged. Ask for it again"}
	var json:=JSON.new()
	if not deep_ok(raw) or json.parse(raw.get_string_from_utf8())!=OK or not json.data is Dictionary:return {"why":"That code is damaged. Ask for it again"}
	return {"kind":hit.get_string(1),"data":json.data}

static func deep_ok(raw:PackedByteArray)->bool:
	var depth:=0
	for b in raw:
		if b==0x7b or b==0x5b:
			depth+=1
			if depth>64:return false
		elif b==0x7d or b==0x5d:depth-=1
	return true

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
static func look(one:Dictionary)->String:
	var design:Dictionary=one.design.duplicate(true)
	# Fabric she drew herself lives on this phone only.
	if str(design.get("shared",{}).get("shared_print","")).begins_with("print_"):
		design.shared.erase("shared_print")
		if design.shared.is_empty():design.erase("shared")
		for part in design.get("dyes",{}).keys():
			if str(part).begins_with("shared_print/"):design.dyes.erase(part)
	return write("LOOK",{"name":str(one.get("name","")).left(18),"design":design,"dress":one.dress})

static func as_look(data:Dictionary)->Dictionary:
	if not Outfits.good(data):return {}
	var name_:=str(data.get("name","")).strip_edges().left(18)
	return {"name":name_ if not name_.is_empty() else "From a friend","file":"","design":data.design,"dress":data.dress}

# --- rooms --------------------------------------------------------------------
## One room, or the whole home with every room in it.
static func room(state:Dictionary,name_:String,whole:bool)->String:
	var h:=House.pack(state)
	if not whole:h={"active":0,"rooms":[h.rooms[int(h.active)]]}
	var out:={"name":name_.left(Save.MAX_NAME),"style":state.style,"house":h}
	if state.has("palettes"):out.palettes=state.palettes
	return write("ROOM",out)

static func as_state(data:Dictionary)->Dictionary:
	if not House.valid(data.get("house")):return {}
	var h:Dictionary=data.house
	if h.rooms.is_empty():return {}
	var state:=House.unpack(Save.default_state(),h,int(h.active))
	if data.has("style"):state.style=data.style
	if data.has("palettes"):state.palettes=data.palettes
	return state

static func things(data:Dictionary)->int:
	return data.house.rooms.reduce(func(n,r):return n+r.layout.size(),0)
