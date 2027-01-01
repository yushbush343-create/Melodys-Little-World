extends RefCounted
## The game's ZIP writer emits single-disk ZIP32 with sizes in the local
## headers. Check bounds and names BEFORE ZIPReader allocates any inflated data.
## No encrypted entries, aliases, ZIP64, or streamed data descriptors. Every
## accepted archive fits the same bounded profile as an ordinary game backup.
const Save:=preload("res://core/world_save.gd")
const BIGGEST:=400*1024*1024
const ENTRY:=16*1024*1024
const JSON_MAX:=8*1024*1024
const COUNT:=20000
const NOTE:="melody.json"
const DIRS:=["play/","worlds/","play/gallery/","play/gallery/small/","play/prints/","play/outfits/","play/album/"]
const RECORDS:=["play/play.json","play/notebook.json","play/outfits.json","play/album.json","play/savepoint.json","worlds/active.json"]

static func allowed(name:String)->bool:
	if name==NOTE or name in DIRS or name in RECORDS:return true
	if name.length()>160:return false
	var p:=name.split("/")
	if p.size()<2:return false
	var leaf:String=p[-1]
	if leaf.is_empty() or leaf.count(".")!=1:return false
	for c in leaf.to_ascii_buffer():
		if not (c>=48 and c<=57 or c>=65 and c<=90 or c>=97 and c<=122 or c in [45,46,95]):return false
	if p.size()==2 and p[0]=="worlds":return leaf.ends_with(".json") and Save._slot_id(leaf.trim_suffix(".json"))
	var folder:=name.get_base_dir()
	match folder:
		"play/gallery":return leaf.ends_with(".jpg") or leaf.ends_with(".png")
		"play/gallery/small","play/album":return leaf.ends_with(".jpg")
		"play/outfits","play/prints":return leaf.ends_with(".png")
	return false

static func limit(name:String)->int:
	if name==NOTE:return 256
	if name.begins_with("worlds/"):return Save.MAX_BYTES
	return JSON_MAX if name.ends_with(".json") else ENTRY

static func inspect(file:FileAccess)->Dictionary:
	if file==null:return {}
	var size:=file.get_length()
	if size<22 or size>BIGGEST:return {}
	var tail_size:=mini(size,65557)
	file.seek(size-tail_size)
	var tail:=file.get_buffer(tail_size)
	var end:=-1
	# End of central directory plus its declared comment must end at EOF.
	for i in range(tail_size-22,-1,-1):
		if tail.decode_u32(i)==0x06054b50 and i+22+tail.decode_u16(i+20)==tail_size:
			end=i
			break
	if end<0:return {}
	var count:=tail.decode_u16(end+10)
	var central_size:=tail.decode_u32(end+12)
	var central:=tail.decode_u32(end+16)
	if tail.decode_u16(end+4)!=0 or tail.decode_u16(end+6)!=0 or tail.decode_u16(end+8)!=count or count<1 or count>COUNT or central+central_size!=size-tail_size+end:return {}
	# Parse one bounded central entry and matching local header at a time.
	var at:=central
	var out:={}
	var seen:={}
	var ranges:=[]
	var total:=0
	for i in count:
		if at+46>central+central_size:return {}
		file.seek(at)
		var h:=file.get_buffer(46)
		if h.size()!=46 or h.decode_u32(0)!=0x02014b50:return {}
		var flags:=h.decode_u16(8)
		var method:=h.decode_u16(10)
		var compressed:=h.decode_u32(20)
		var plain:=h.decode_u32(24)
		var width:=h.decode_u16(28)
		var extra:=h.decode_u16(30)
		var comment:=h.decode_u16(32)
		var local:=h.decode_u32(42)
		if flags&~0x0806 or method not in [0,8] or h.decode_u16(34)!=0 or width<1 or width>160:return {}
		# Do not turn an archived symbolic link into a path on the phone.
		var mode:=h.decode_u32(38)>>16
		if (mode&0xf000)==0xa000:return {}
		if at+46+width+extra+comment>central+central_size or local+30>central:return {}
		var name_bytes:=file.get_buffer(width)
		for b in name_bytes:
			if b<32 or b>126:return {}
		var name:=name_bytes.get_string_from_ascii()
		if not allowed(name) or seen.has(name.to_lower()) or plain>limit(name) or (method==0 and compressed!=plain):return {}
		seen[name.to_lower()]=true
		if name.ends_with("/") and plain!=0:return {}
		total+=plain
		if total>BIGGEST:return {}
		at+=46+width+extra+comment
		file.seek(local)
		var l:=file.get_buffer(30)
		if l.size()!=30 or l.decode_u32(0)!=0x04034b50 or l.decode_u16(6)!=flags or l.decode_u16(8)!=method or l.decode_u32(14)!=h.decode_u32(16) or l.decode_u32(18)!=compressed or l.decode_u32(22)!=plain or l.decode_u16(26)!=width:return {}
		var finish:=local+30+width+l.decode_u16(28)+compressed
		if finish>central or file.get_buffer(width)!=name_bytes:return {}
		ranges.append([local,finish])
		out[name]=plain
	if at!=central+central_size or not out.has(NOTE):return {}
	ranges.sort_custom(func(a,b):return a[0]<b[0])
	var past:=0
	for r in ranges:
		if r[0]<past:return {}
		past=r[1]
	return out
