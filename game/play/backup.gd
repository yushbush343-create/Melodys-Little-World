extends RefCounted
## One file with everything: rooms, outfits, notebook, paintings, garden, pets.
## Opening one only stages it; finish() swaps it in before anything is read, so
## a broken file or a closed app never harms what is already on the phone.
const PARTS := ["play","worlds"]
const NOTE := "melody.json"
const STAGE := "user://restore/"
const OLD := "user://before_restore/"
const BIGGEST := 400*1024*1024

static func _files(folder:String)->PackedStringArray:
	var out:=PackedStringArray()
	for f in DirAccess.get_files_at(folder):
		if not (f.ends_with(".tmp") or f.ends_with(".bak")):out.append(folder+"/"+f)
	for d in DirAccess.get_directories_at(folder):out.append_array(_files(folder+"/"+d))
	return out

static func file_name()->String:return "Melody-backup-%s.zip"%Time.get_date_string_from_system()

static func pack(base:="user://")->PackedByteArray:
	var path:=base+"backup_out.zip"
	var zip:=ZIPPacker.new()
	if zip.open(path)!=OK:return PackedByteArray()
	var good:=zip.start_file(NOTE)==OK and zip.write_file(JSON.stringify({"kind":"melody-backup","version":1}).to_utf8_buffer())==OK
	zip.close_file()
	for part in PARTS:
		for f in _files(base+part):
			var bytes:=FileAccess.get_file_as_bytes(f)
			if FileAccess.get_open_error()!=OK:good=false
			good=zip.start_file(f.trim_prefix(base))==OK and good
			good=(bytes.is_empty() or zip.write_file(bytes)==OK) and good
			zip.close_file()
	good=zip.close()==OK and good
	var out:=FileAccess.get_file_as_bytes(path) if good else PackedByteArray()
	DirAccess.remove_absolute(path)
	return out

static func _safe(name:String)->bool:
	if "\\" in name or ":" in name or name.begins_with("/"):return false
	var steps:=name.split("/")
	return steps.size()>1 and steps[0] in PARTS and ".." not in steps and "." not in steps

## "" when the file is ready to be swapped in, or a plain reason why not.
static func stage(bytes:PackedByteArray,base:="user://")->String:
	var to:=STAGE.replace("user://",base)
	wipe(to)
	if bytes.is_empty() or bytes.size()>BIGGEST:return "That file could not be read"
	var path:=base+"backup_in.zip"
	var f:=FileAccess.open(path,FileAccess.WRITE)
	if f==null:return "There is no room left on this phone"
	f.store_buffer(bytes)
	f.close()
	var zip:=ZIPReader.new()
	var why:=""
	if zip.open(path)!=OK:why="That is not a Melody backup"
	else:
		var names:=zip.get_files()
		var note:Variant=JSON.parse_string(zip.read_file(NOTE).get_string_from_utf8()) if NOTE in names else null
		if not note is Dictionary or note.get("kind")!="melody-backup" or names.size()>20000:why="That is not a Melody backup"
		elif not (note.get("version") is float and note.version==1.):why="That backup is from a newer version of the game"
		for name in names:
			if not why.is_empty():break
			if name==NOTE or name.ends_with("/"):continue
			if not _safe(name):
				why="That backup is damaged"
				break
			var body:=zip.read_file(name)
			if name.ends_with(".json") and not JSON.parse_string(body.get_string_from_utf8()) is Dictionary:
				why="That backup is damaged"
				break
			DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path((to+name).get_base_dir()))
			var o:=FileAccess.open(to+name,FileAccess.WRITE)
			if o==null or not o.store_buffer(body):why="There is no room left on this phone"
			else:o.close()
		zip.close()
	DirAccess.remove_absolute(path)
	if why.is_empty() and not (FileAccess.file_exists(to+"play/play.json") or DirAccess.dir_exists_absolute(to+"worlds")):why="That backup is empty"
	if why.is_empty():
		var ready:=FileAccess.open(to+"ready",FileAccess.WRITE)
		if ready==null:why="There is no room left on this phone"
		else:ready.close()
	if not why.is_empty():wipe(to)
	return why

## Runs first thing at start. What was there before waits in before_restore.
static func finish(base:="user://")->bool:
	var from:=STAGE.replace("user://",base)
	if not FileAccess.file_exists(from+"ready"):
		if DirAccess.dir_exists_absolute(from):wipe(from)
		return false
	var old:=OLD.replace("user://",base)
	# Interrupted half way: what already moved is no longer in the stage.
	if not FileAccess.file_exists(from+"moving"):
		wipe(old)
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(old))
		var mark:=FileAccess.open(from+"moving",FileAccess.WRITE)
		if mark==null:return false
		mark.close()
	for part in PARTS:
		if not DirAccess.dir_exists_absolute(from+part):continue
		if DirAccess.dir_exists_absolute(base+part) and DirAccess.rename_absolute(base+part,old+part)!=OK:return false
		if DirAccess.rename_absolute(from+part,base+part)!=OK:
			DirAccess.rename_absolute(old+part,base+part)
			return false
	wipe(from)
	return true

static func wipe(folder:String)->void:
	if not DirAccess.dir_exists_absolute(folder):return
	for f in DirAccess.get_files_at(folder):DirAccess.remove_absolute(folder.path_join(f))
	for d in DirAccess.get_directories_at(folder):wipe(folder.path_join(d))
	DirAccess.remove_absolute(folder)
