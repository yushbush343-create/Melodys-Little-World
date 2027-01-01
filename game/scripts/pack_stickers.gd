extends SceneTree
## Packs what scripts/make-stickers.js drew into the game. -- FOLDER
const Things := preload("res://play/things.gd")
const Data := preload("res://play/studio_data.gd")
func _initialize()->void:
	var from:=OS.get_cmdline_user_args()[0].path_join("")
	var failed:=0
	for g in Data.STICKERS.values():
		for id in g[1]:failed+=int(not pack(from+"sticker_%s.png"%id,"sticker_"+id,256))
	for i in Data.FRAMES.size():
		failed+=int(not pack(from+"photo_%d.png"%i,"photo_%d"%i,1600))
		failed+=int(not pack(from+"photo_%d.png"%i,"photo_%d_small"%i,192))
	print("PACKED failed ",failed)
	quit(failed)

func pack(path:String,name:String,wide:int)->bool:
	var shot:=Image.load_from_file(path)
	if shot==null:return false
	if shot.get_width()>wide:shot.resize(wide,roundi(shot.get_height()*wide/float(shot.get_width())),Image.INTERPOLATE_LANCZOS)
	return ResourceSaver.save(ImageTexture.create_from_image(shot),Things.DIR+name+".res",ResourceSaver.FLAG_COMPRESS)==OK
