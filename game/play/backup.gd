extends RefCounted
## Personal backups are copies of rooms, outfits, notebook, pictures and play.
## A preview never authorizes replacement. Only the matching explicit choice
## commits the restore marker, and startup performs the swap before loading.
const Archive:=preload("res://play/backup_archive.gd")
const Save:=preload("res://core/world_save.gd")
const Store:=preload("res://play/play_store.gd")
const Outfits:=preload("res://play/outfits.gd")
const Studio:=preload("res://play/studio_data.gd")
const Photo:=preload("res://play/photo_in.gd")
const PARTS := ["play","worlds"]
const NOTE := "melody.json"
const STAGE := "user://restore/"
const OLD := "user://before_restore/"
const BIGGEST := Archive.BIGGEST
const BAD:="That backup is damaged or uses files this version does not know"

static func _files(folder:String)->PackedStringArray:
	var out:=PackedStringArray()
	for f in DirAccess.get_files_at(folder):
		if not (f.ends_with(".tmp") or f.ends_with(".bak")):out.append(folder+"/"+f)
	for d in DirAccess.get_directories_at(folder):out.append_array(_files(folder+"/"+d))
	return out

static func file_name()->String:return "Melody-backup-%s.zip"%Time.get_date_string_from_system()

static func pack(base:="user://")->PackedByteArray:
	var path:=base+"backup_out.zip"
	if not _worlds(base):return PackedByteArray()
	var zip:=ZIPPacker.new()
	if zip.open(path)!=OK:return PackedByteArray()
	var good:=zip.start_file(NOTE)==OK and zip.write_file(JSON.stringify({"kind":"melody-backup","version":1}).to_utf8_buffer())==OK
	zip.close_file()
	var total:=0
	var count:=1
	for part in PARTS:
		for f in _files(base+part):
			var name:=f.trim_prefix(base)
			var length:=FileAccess.get_size(f)
			total+=length
			count+=1
			if not Archive.allowed(name) or length<0 or length>Archive.limit(name) or total>BIGGEST or count>Archive.COUNT:good=false;break
			var bytes:=FileAccess.get_file_as_bytes(f)
			if FileAccess.get_open_error()!=OK or bytes.size()!=length or not _payload(name,bytes):good=false;break
			var opened:=zip.start_file(name)==OK
			good=opened and (bytes.is_empty() or zip.write_file(bytes)==OK) and good
			if opened:zip.close_file()
		if not good:break
	good=zip.close()==OK and good
	var made:=FileAccess.open(path,FileAccess.READ) if good else null
	var valid:=not Archive.inspect(made).is_empty()
	if made:made.close()
	var out:=FileAccess.get_file_as_bytes(path) if valid else PackedByteArray()
	DirAccess.remove_absolute(path)
	return out

static func _write(path:String,body:PackedByteArray)->bool:
	var f:=FileAccess.open(path,FileAccess.WRITE)
	if f==null:return false
	var good:=f.store_buffer(body)
	f.flush()
	good=good and f.get_error()==OK
	f.close()
	return good

static func _stage(base:String)->String:return STAGE.replace("user://",base)

static func _token(path:String)->String:
	if not FileAccess.file_exists(path) or FileAccess.get_size(path)!=32:return ""
	var words:=FileAccess.get_file_as_string(path)
	for c in words.to_ascii_buffer():
		if not (c>=48 and c<=57 or c>=97 and c<=102):return ""
	return words if words.length()==32 else ""

static func pending(base:="user://")->String:return _token(_stage(base)+"review")

static func approved(base:="user://")->bool:
	var token:=pending(base)
	return not token.is_empty() and token==_token(_stage(base)+"ready")

static func recovery_pending(base:="user://")->bool:
	return approved(base) and FileAccess.file_exists(_stage(base)+"moving")

static func approve(token:String,base:="user://")->bool:
	if token.is_empty() or token!=pending(base) or approved(base):return false
	var path:=_stage(base)+"ready"
	return _write(path+".tmp",token.to_ascii_buffer()) and DirAccess.rename_absolute(path+".tmp",path)==OK

static func cancel(token:String,base:="user://")->void:
	if not token.is_empty() and token==pending(base) and not approved(base):wipe(_stage(base))

static func _shallow(raw:PackedByteArray)->bool:
	var count:=0
	var quoted:=false
	var escaped:=false
	for c in raw:
		if c==0:return false
		if quoted:
			if escaped:escaped=false
			elif c==92:escaped=true
			elif c==34:quoted=false
		elif c==34:quoted=true
		elif c in [91,123]:
			count+=1
			if count>64:return false
		elif c in [93,125]:
			count-=1
			if count<0:return false
	return count==0 and not quoted

static func _json(raw:PackedByteArray)->Variant:
	if not _shallow(raw):return null
	var p:=JSON.new()
	return p.data if p.parse(raw.get_string_from_utf8())==OK and p.data is Dictionary else null

static func _playing(raw:Dictionary)->bool:
	# Old play files have no version. Accept missing fields from older releases,
	# but not unknown keys (future data) or type changes that would be silently lost.
	var blank:=Store._clean({})
	for k in raw:
		if not blank.has(k):return false
		var v:Variant=blank[k]
		if v is int or v is float:
			if not Save._number(raw[k]):return false
		elif typeof(v)!=typeof(raw[k]):return false
	return true

static func _payload(name:String,body:PackedByteArray)->bool:
	if name.ends_with(".json"):
		var data:Variant=_json(body)
		if not data is Dictionary:return false
		match name:
			"play/play.json","play/savepoint.json":return _playing(data)
			"play/notebook.json":return data.get("pages") is Array and data.pages.size()<=Store.PAGES and data.pages.all(func(p):return p is Dictionary)
			"play/outfits.json":return data.get("looks") is Array and data.looks.size()<=Outfits.MOST and data.looks.all(func(p):return p is Dictionary and Outfits.good(p) and p.get("file","") is String and (p.get("file","").is_empty() or Archive.allowed("play/outfits/"+p.file)))
			"play/album.json":return data.get("shots") is Array and data.shots.size()<=Studio.MOST_SHOTS and data.shots.all(func(p):return p is Dictionary and not Studio.shot(p).is_empty())
		# WorldSave verifies the actual schema and every slot after extraction.
		return name.begins_with("worlds/")
	# A backup may include private pictures. Validate their dimensions before
	# decoding; all game-created/imported files are at most the studio size.
	if body.size()<30:return false
	var jpg:=name.ends_with(".jpg")
	if jpg and (body[0]!=255 or body[1]!=216) or not jpg and (body.slice(0,8)!=PackedByteArray([137,80,78,71,13,10,26,10]) or body.slice(12,16).get_string_from_ascii()!="IHDR"):return false
	var info:=Photo.about(body)
	if info[0]<1 or info[1]<1 or info[0]>4096 or info[1]>4096 or info[0]*info[1]>16_777_216:return false
	var im:=Image.new()
	return (im.load_jpg_from_buffer(body) if jpg else im.load_png_from_buffer(body))==OK and not im.is_empty()

static func _worlds(to:String)->bool:
	if not FileAccess.file_exists(to+"play/play.json"):return false
	var w:=Save.new(to+"worlds",to+"no_legacy_file.json",false)
	var active:=w._inspect(w._active_path(),"",true)
	if not active.has("value"):return false
	var ids:=w._slot_ids()
	if ids.is_empty() or active.value.active not in ids:return false
	for id in ids:
		var entry:=w._inspect(w._base(id),id)
		if not entry.has("value"):return false
		var state:Dictionary=entry.value.state
		# A room that refers to furniture this build does not own must not
		# replace a working room, even if its JSON envelope is otherwise valid.
		var rooms:Array=state.get("cottage",{}).get("rooms",[{"layout":state.layout,"storage":{}}])
		for room in rooms:
			for list in [room.layout]+room.get("storage",{}).values():
				for item in list:
					if Save.Catalog.get_def(item.catalog).is_empty():return false
	return true

## "" when validated bytes are ready to REVIEW, or a plain reason why not.
static func stage(bytes:PackedByteArray,base:="user://")->String:
	if approved(base):return "Restart to finish the copy you already chose"
	if bytes.is_empty() or bytes.size()>BIGGEST:return "That file could not be read"
	var path:=base+"backup_in.zip"
	if not _write(path,bytes):return "There is no room left on this phone"
	var why:=_unpack(path,base)
	DirAccess.remove_absolute(path)
	return why

## Android picker path may refer to an external file. First make a bounded
## private snapshot so ZIP metadata cannot change during extraction.
static func stage_file(path:String,base:="user://")->String:
	if approved(base):return "Restart to finish the copy you already chose"
	var f:=FileAccess.open(path,FileAccess.READ)
	if f==null:return "That file could not be read"
	var left:=f.get_length()
	var safe:=base+"backup_in.zip"
	if left<=0 or left>BIGGEST or ProjectSettings.globalize_path(path)==ProjectSettings.globalize_path(safe):
		f.close();return "That file could not be read, or is too big"
	var out:=FileAccess.open(safe,FileAccess.WRITE)
	if out==null:
		f.close();return "There is no room left on this phone"
	var good:=true
	while left>0:
		var size:=mini(left,1024*1024)
		var part:=f.get_buffer(size)
		if part.size()!=size or not out.store_buffer(part):good=false;break
		left-=size
	out.flush()
	good=good and out.get_error()==OK
	f.close()
	out.close()
	var why:=_unpack(safe,base) if good else "The file could not be copied"
	DirAccess.remove_absolute(safe)
	return why

static func _unpack(path:String,base:String)->String:
	var to:=_stage(base)
	wipe(to)
	var file:=FileAccess.open(path,FileAccess.READ)
	var entries:=Archive.inspect(file)
	if file:file.close()
	if entries.is_empty():return BAD
	var zip:=ZIPReader.new()
	if zip.open(path)!=OK:return BAD
	var why:=""
	var names:=zip.get_files()
	var note:Variant=_json(zip.read_file(NOTE)) if names.size()==entries.size() and entries.has(NOTE) else null
	if not note is Dictionary or note.get("kind")!="melody-backup" or note.size()!=2:why=BAD
	elif note.get("version")!=1:why="That backup is from a newer version of the game"
	for name in names:
		if not why.is_empty():break
		if not entries.has(name):
			why=BAD;break
		if name==NOTE or name.ends_with("/"):continue
		var body:=zip.read_file(name)
		if body.size()!=entries[name] or not _payload(name,body):
			why=BAD;break
		if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path((to+name).get_base_dir()))!=OK or not _write(to+name,body):
			why="There is no room left on this phone";break
	zip.close()
	if why.is_empty() and not _worlds(to):why=BAD
	if why.is_empty():
		var token:=Crypto.new().generate_random_bytes(16).hex_encode()
		if not _write(to+"review",token.to_ascii_buffer()):why="There is no room left on this phone"
	if not why.is_empty():wipe(to)
	return why

## Runs first thing at start, only for a confirmed snapshot. Preserve the
## prior directories in before_restore. The moving marker resumes an
## interruption between atomic renames; rollback on a failed rename.
static func finish(base:="user://")->bool:
	var from:=_stage(base)
	if not approved(base):
		if DirAccess.dir_exists_absolute(from):wipe(from)
		return false
	var old:=OLD.replace("user://",base)
	if not FileAccess.file_exists(from+"moving"):
		if not _worlds(from):wipe(from);return false
		wipe(old)
		if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(old))!=OK or not _write(from+"moving",PackedByteArray([1])):return false
	for part in PARTS:
		if not DirAccess.dir_exists_absolute(from+part):
			if DirAccess.dir_exists_absolute(base+part):continue # previous rename committed
			_rollback(base,from,old)
			return false
		if DirAccess.dir_exists_absolute(base+part) and (DirAccess.dir_exists_absolute(old+part) or DirAccess.rename_absolute(base+part,old+part)!=OK):
			_rollback(base,from,old)
			return false
		if DirAccess.rename_absolute(from+part,base+part)!=OK:
			_rollback(base,from,old)
			return false
	wipe(from)
	return true

static func _rollback(base:String,from:String,old:String)->void:
	var good:=true
	for part in PARTS:
		if not DirAccess.dir_exists_absolute(from+part) and DirAccess.dir_exists_absolute(base+part):
			good=(DirAccess.rename_absolute(base+part,from+part)==OK) and good
		if DirAccess.dir_exists_absolute(old+part):
			good=(DirAccess.rename_absolute(old+part,base+part)==OK) and good
	if good:wipe(from)

static func wipe(folder:String)->void:
	if not DirAccess.dir_exists_absolute(folder):return
	for f in DirAccess.get_files_at(folder):DirAccess.remove_absolute(folder.path_join(f))
	for d in DirAccess.get_directories_at(folder):wipe(folder.path_join(d))
	DirAccess.remove_absolute(folder)
