extends RefCounted
## The outfit book: up to 100 whole looks, each with a photo of her in it.
const Atelier := preload("res://scene/atelier_actor.gd")
const Collection := preload("res://scene/character_collection.gd")
const Wardrobe := preload("res://scene/wardrobe.gd")
const MOST := 100
var play
var looks:Array=[] # {"name","file","design","dress"}
var before:={} # what she wore before the last change

func _init(playground)->void:
	play=playground
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_folder()))
	for raw in _list(play.store._read("outfits.json").get("looks")):
		if raw is Dictionary and looks.size()<MOST and good(raw):
			var file:=str(raw.get("file",""))
			looks.append({"name":str(raw.get("name","")).left(18),"file":file if file.is_valid_filename() else "","design":raw.design,"dress":raw.dress})

static func _list(v:Variant)->Array:return v if v is Array else []
func _folder()->String:return play.store.root+"outfits/"

static func good(look:Dictionary)->bool:
	var d:Variant=look.get("design")
	if not d is Dictionary or not look.get("dress") is Dictionary:return false
	return (Atelier.is_valid_state(d) if Atelier.owns(d) else Collection.is_valid_state(d)) and Wardrobe.is_valid_state(look.dress)

func save()->bool:return play.store._write("outfits.json",{"looks":looks})

func now()->Dictionary:
	return {"design":play.main.room.get_character_design(),"dress":play.main.wardrobe.get_state()}

func add(photo:Image)->int:
	if looks.size()>=MOST:return -1
	var look:=now()
	look.name="Look %d"%(looks.size()+1)
	look.file=_keep(photo)
	looks.append(look)
	return looks.size()-1 if save() else -1

func _keep(photo:Image)->String:
	if photo==null or photo.is_empty():return ""
	var file:="%d_%03d.png"%[play.now(),Time.get_ticks_msec()%1000]
	return file if photo.save_png(_folder()+file)==OK else ""

func rephoto(i:int,photo:Image)->void:
	var file:=_keep(photo)
	if file.is_empty():return
	_forget(looks[i].file)
	looks[i].file=file
	save()

func remove(i:int)->void:
	_forget(looks[i].file)
	looks.remove_at(i)
	save()

func _forget(file:String)->void:
	if file.is_valid_filename():DirAccess.remove_absolute(_folder()+file)

func picture(i:int)->Texture2D:
	var path:String=_folder()+looks[i].file
	if looks[i].file.is_empty() or not FileAccess.file_exists(path):return null
	var image:=Image.load_from_file(path)
	return null if image==null or image.is_empty() else ImageTexture.create_from_image(image)

func wear(look:Dictionary)->bool:
	if not good(look):return false
	var was:=now()
	var main:Node=play.main
	var design:Dictionary=look.design.duplicate(true)
	if Atelier.owns(design):
		var hers:Atelier=main.room.get_atelier()
		if hers and hers.entry.id==design.model:
			if not main._atelier_requested(design):return false
		else:
			if design.size()>1:main._atelier_looks[design.model]=design
			else:main._atelier_looks.erase(design.model)
			main._character_model_requested(design.model)
	else:
		if not main.room.set_character_design(design):return false
		if not main.wardrobe.set_state(look.dress):
			main.room.set_character_design(was.design)
			return false
		main._mark_dirty()
		main._refresh_wardrobe()
		main._refresh_character()
	before=was
	return true

## Two themes she owns, mixed on the look she has now. Dyes stay hers.
func surprise()->bool:
	var main:Node=play.main
	var hers:Atelier=main.room.get_atelier()
	var look:=now()
	if hers==null:
		var pick:={}
		for row in main.wardrobe.get_options():
			var one:Dictionary=row.choices.pick_random()
			if one.id!="none" and one.id!="original":pick[row.slot]=one.id
		look.dress.choices=pick
		return wear(look)
	var sets:Dictionary=Atelier.Designs.SETS.data
	var themes:=[]
	for id in sets.shared_dress:
		if play.store.has_wear("shared_dress",id):themes.append(id)
	themes.shuffle()
	var shared:={}
	var body:="shared_dress" if randf()<.75 else "shared_over"
	for spot in [body,"shared_shoes","shared_tail"]:_try(shared,spot,themes[0])
	for spot in [["shared_hat","shared_halo","shared_ears"].pick_random(),"shared_neck",["shared_back","shared_cape"].pick_random()]:_try(shared,spot,themes[1])
	for spot in ["shared_wrist","shared_earring","shared_clip","shared_face","shared_waist"]:
		if randf()<.45:_try(shared,spot,themes[randi()%2])
	if randf()<.5:_try(shared,"shared_aura",themes[0])
	if randf()<.35:_try(shared,"hold_right",themes[1])
	look.design.shared=shared
	return wear(look)

func _try(shared:Dictionary,spot:String,id:String)->void:
	if Atelier.SHARED.has(spot) and Atelier.SHARED[spot].has(id) and play.store.has_wear(spot,id):shared[spot]=id

## A portrait of her as she stands, on a paper pink card.
func photo()->Image:
	var main:Node=play.main
	if DisplayServer.get_name()=="headless":return null
	var view:=SubViewport.new()
	view.size=Vector2i(300,390)
	view.transparent_bg=true
	view.msaa_3d=Viewport.MSAA_4X
	view.world_3d=main.get_viewport().find_world_3d()
	main.add_child(view)
	var cam:=Camera3D.new()
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.cull_mask=2|4
	view.add_child(cam)
	var her:Node3D=main.room.get_character()
	var tall:float=main.room.get_tall()
	var mid:Vector3=her.global_position+Vector3(0,.66*tall,0)
	cam.size=1.56*tall
	cam.look_at_from_position(mid+her.global_basis.z.normalized()*2.6+her.global_basis.x.normalized()*.5+Vector3(0,.35,0),mid)
	main._update_portrait()
	for lamp in main._portrait_lights:lamp.visible=true
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	for i in 2:await RenderingServer.frame_post_draw
	var shot:=view.get_texture().get_image()
	main._update_fitting_lights()
	view.queue_free()
	if shot==null or shot.is_empty():return null
	shot.convert(Image.FORMAT_RGBA8)
	var card:=Image.create(300,390,false,Image.FORMAT_RGBA8)
	card.fill(Color("#FBDDE2"))
	card.blend_rect(shot,Rect2i(Vector2i.ZERO,shot.get_size()),Vector2i.ZERO)
	return card
