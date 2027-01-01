extends RefCounted
## The photo album: what each photo is made of, so it can be decorated again.
const Data := preload("res://play/studio_data.gd")
const View := preload("res://ui/play/photo_view.gd")
var store
var shots:Array=[] # newest first
# Bit committed with the index. An old JPEG's slot records which edit it belongs to.
var _edit_generation:=0
const STAGED := "decoration.tmp"

func _init(store_)->void:
	store=store_
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_folder()))
	var saved:Dictionary=store._read("album.json")
	var generation:Variant=saved.get("edit_generation",0)
	if generation is int or generation is float:_edit_generation=1 if generation==1 else 0
	_recover_decoration()
	var raw:Variant=saved.get("shots")
	var seen:={}
	for r in raw if raw is Array else []:
		if shots.size()>=Data.MOST_SHOTS:break
		var s:=Data.shot(r)
		if not s.is_empty() and not seen.has(s.file):
			seen[s.file]=true
			shots.append(s)

func _folder()->String:return store.root+"album/"
func save()->bool:return store._write("album.json",{"shots":shots,"edit_generation":_edit_generation})

## Recover the old JPEG if the index never committed, or keep the new one if
## it did. Never keep a thumbnail from the opposite side of an interrupted edit.
func _recover_decoration()->bool:
	var ok:=true
	for entry in DirAccess.get_files_at(_folder()):
		var slot:=0 if entry.ends_with(".edit0.bak") else (1 if entry.ends_with(".edit1.bak") else -1)
		if slot<0:continue
		var name:String=entry.trim_suffix(".edit%d.bak"%slot)
		if not name.is_valid_filename() or not name.ends_with(".jpg"):continue
		var old:=_folder()+entry
		var current:String=store.root+"gallery/"+name
		if slot==_edit_generation and FileAccess.file_exists(current):
			var thumb:String=store.root+"gallery/small/"+name
			if FileAccess.file_exists(thumb) and DirAccess.remove_absolute(thumb)!=OK:
				ok=false
				continue
			if DirAccess.remove_absolute(old)!=OK:ok=false
		elif DirAccess.rename_absolute(old,current)!=OK:ok=false
	var staged:=_folder()+STAGED
	if FileAccess.file_exists(staged) and DirAccess.remove_absolute(staged)!=OK:ok=false
	return ok

## Photos thrown away in the gallery leave the album too.
func tidy()->void:
	var gone:=shots.filter(func(s):return not FileAccess.file_exists(store.root+"gallery/"+s.file))
	if gone.is_empty():return
	for s in gone:_forget(s)
	save()

func _forget(s:Dictionary)->void:
	if not s.raw.is_empty():DirAccess.remove_absolute(_folder()+s.raw)
	shots.erase(s)

func find(file:String)->Dictionary:
	for s in shots:
		if s.file==file:return s
	return {}

## A new photo, plain for now. Empty when the phone is full.
func add(photo:Image)->Dictionary:
	if photo==null or photo.is_empty():return {}
	# Deleting in the separate gallery must free a slot without reopening the book.
	if shots.size()>=Data.MOST_SHOTS:tidy()
	if shots.size()>=Data.MOST_SHOTS:return {}
	photo.convert(Image.FORMAT_RGB8)
	var file:String=store.keep_picture(photo,true)
	if file.is_empty():return {}
	var s:=Data.shot({"file":file,"raw":file})
	if photo.save_jpg(_folder()+file,.95)!=OK:
		store.drop_picture(file)
		return {}
	shots.push_front(s)
	if save():return s
	store.drop_picture(file)
	_forget(s)
	return {}

## The visible JPEG may already contain its frame, colour and lettering. It is
## safe to show, but never use it as a new editing base if the original is lost.
func has_original(s:Dictionary)->bool:
	return not s.raw.is_empty() and FileAccess.file_exists(_folder()+s.raw) and FileAccess.get_size(_folder()+s.raw)>0

func editable_source(s:Dictionary)->Image:
	if not has_original(s):return null
	var image:=Image.load_from_file(_folder()+s.raw)
	return null if image==null or image.is_empty() else image

func raw(s:Dictionary)->Image:
	var image:=editable_source(s)
	return store.load_picture(s.file) if image==null else image

## Draws the decorated photo over the saved one, wherever it already hangs.
func finish(host:Node,s:Dictionary,draft:Dictionary={})->bool:
	var real:=find(s.get("file",""))
	if real.is_empty() or not FileAccess.file_exists(store.root+"gallery/"+real.file):return false
	var original:=editable_source(real)
	var desired:=Data.shot(s if draft.is_empty() else draft)
	if original==null or original.is_empty() or desired.is_empty() or desired.file!=real.file:return false
	desired.raw=real.raw
	var before:=real.duplicate(true)
	var out:Image=await View.compose(host,desired,original)
	# A render spans frames. Neither resurrect a discarded photo, overwrite a
	# more recent edit, nor expose this draft to other saves during those frames.
	if not is_same(real,find(real.file)) or real!=before or not FileAccess.file_exists(store.root+"gallery/"+real.file):return false
	if out==null or out.is_empty():return false
	if not _recover_decoration():return false
	out.convert(Image.FORMAT_RGB8)
	var staged:=_folder()+STAGED
	var visible:String=store.root+"gallery/"+s.file
	var next:=1-_edit_generation
	var previous:=_folder()+str(s.file)+".edit%d.bak"%next
	# Only one extra full-size JPEG on disk. Moving the previous bytes aside is
	# atomic and costs no additional allocation, even when the phone fills up.
	if out.save_jpg(staged,.93)!=OK:return false
	if DirAccess.rename_absolute(visible,previous)!=OK:
		_recover_decoration()
		return false
	var updated:=shots.duplicate()
	updated[shots.find(real)]=desired
	if DirAccess.rename_absolute(staged,visible)!=OK or not store._write("album.json",{"shots":updated,"edit_generation":next}):
		_recover_decoration()
		return false
	_edit_generation=next
	real.merge(desired,true)
	store._small(out,s.file)
	DirAccess.remove_absolute(previous)
	return true

func drop(s:Dictionary)->void:
	if find(s.file).is_empty():return
	store.drop_picture(s.file)
	_forget(s)
	save()
	store.save() # Wall links must also stay gone after an immediate restart.
