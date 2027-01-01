extends RefCounted
## The photo album: what each photo is made of, so it can be decorated again.
const Data := preload("res://play/studio_data.gd")
const View := preload("res://ui/play/photo_view.gd")
var store
var shots:Array=[] # newest first

func _init(store_)->void:
	store=store_
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_folder()))
	var raw:Variant=store._read("album.json").get("shots")
	for r in raw if raw is Array else []:
		var s:=Data.shot(r)
		if not s.is_empty() and shots.size()<Data.MOST_SHOTS:shots.append(s)

func _folder()->String:return store.root+"album/"
func save()->bool:return store._write("album.json",{"shots":shots})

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
	if photo==null or photo.is_empty() or shots.size()>=Data.MOST_SHOTS:return {}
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

func raw(s:Dictionary)->Image:
	var path:String=_folder()+s.raw
	var image:Image=Image.load_from_file(path) if not s.raw.is_empty() and FileAccess.file_exists(path) else null
	return store.load_picture(s.file) if image==null or image.is_empty() else image

## Draws the decorated photo over the saved one, wherever it already hangs.
func finish(host:Node,s:Dictionary)->bool:
	var out:Image=await View.compose(host,s,raw(s))
	if out==null or out.is_empty():return false
	out.convert(Image.FORMAT_RGB8)
	return store.change_picture(s.file,out) and save()

func drop(s:Dictionary)->void:
	store.drop_picture(s.file)
	_forget(s)
	save()
