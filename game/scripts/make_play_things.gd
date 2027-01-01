extends SceneTree
## Sews every dish, crop and fish of play/things.gd, saves them under assets/play
## and photographs each one for the menus. Needs a display (xvfb-run is enough).
## Headless logic-test build only: -- --meshes-only [N/COUNT]. Never substitutes
## for a full art bake: produces no menu pictures, portraits or release proof.
const TownPack := preload("res://scripts/town_pack.gd")
const Things := preload("res://play/things.gd")
const Atelier := preload("res://scene/atelier_actor.gd")
const Zoo := preload("res://scripts/pet_tailor.gd")
const Arcade := preload("res://play/arcade_data.gd")
const Boutique := preload("res://scripts/brew_tailor.gd")
const Town := preload("res://play/town_data.gd")
const Magic := preload("res://play/magic_data.gd")
const Story := preload("res://play/story_data.gd")
const Shop := preload("res://play/shop_data.gd")
const Pets := preload("res://play/pets_data.gd")

# Where to look for each spot: [height, how much fits].
const FRAMES := {"shared_hat":[.98,1.],"shared_halo":[1.06,1.05],"shared_ears":[.95,1.05],"shared_clip":[.88,.74],"shared_face":[.72,.62],"shared_eyes":[.72,.58],"shared_mouth":[.64,.42],"shared_earring":[.72,.90],"shared_earcharm":[1.04,.9],
	"shared_neck":[.50,.48],"shared_wrist":[.40,.66],"shared_ring":[.36,.62],"shared_gloves":[.38,.70],"shared_waist":[.33,.56],"shared_shoes":[.12,.44],"shared_legs":[.16,.50],"shared_ground":[.18,.95],"shared_dress":[.40,.80],"shared_over":[.40,.80],"shared_under":[.28,.66],"shared_back":[.46,.95],"shared_cape":[.42,.90],"shared_tail":[.34,.70],"held":[.46,.90]}
func _initialize()->void:run.call_deferred()

# One of the 60 wearing just this piece, turned so it shows.
func _model(job:String)->Node3D:
	var id:=job.get_slice("_",0)
	var spot:=job.trim_prefix(id+"_")
	var who:=Atelier.new()
	who.setup(Atelier.INDEX.data[31].id)
	var slot:="hold_right" if spot=="held" else spot
	who.apply({"model":Atelier.INDEX.data[31].id,"removed":Atelier.INDEX.data[31].slots.map(func(s):return s[0]),"shared":{slot:id}})
	who.animate("idle",.3,0.,0.)
	who.rotation.y=2.7 if spot in ["shared_back","shared_cape","shared_tail"] else 0.
	return who

## One source of truth for the authoring command and release asset inventory.
static func authored_jobs()->Array:
	var jobs:=[]
	for id in Things.DISHES:jobs.append(["dish",id])
	for id in Things.FISH:jobs.append(["fish",id])
	for id in Magic.ROOMS:
		jobs.append(["secret",id])
		jobs.append(["tinydoor",id])
		for spot in Magic.ROOMS[id].spots:jobs.append(["nook",id+"_"+spot[0]])
	jobs.append(["nook","out"])
	jobs.append(["secret",Story.HERE])
	for id in Story.friends():
		jobs.append(["nook",Story.HERE+"_"+id])
		for task in Story.CHAPTERS[id][2]:
			if task[0]=="bits":jobs.append(["bit",task[1]])
	for id in Story.PIECES:jobs.append(["dream",id])
	for id in Magic.WANDS:jobs.append(["wand",id])
	for id in ["face","hat","boot","cloud","balloons"]:jobs.append(["magic",id])
	for n in Magic.GLIMMERS:jobs.append(["glimmer",str(n)])
	for id in Things.CROPS:jobs.append(["crop",id])
	for stage in 3:jobs.append(["sprout",str(stage)])
	for id in ["switch","planter","dust","chick","puddle","leaves","snow0","snow1","snow2","blossoms","pinwheel","wheel","melon","rainbow","cloud","lantern","party","bunting","charm_spring","charm_summer","charm_autumn","charm_winter"]:jobs.append(["thing",id])
	for id in Things.TOYS:jobs.append(["toy",id])
	for id in Things.TOOLS:jobs.append(["tool",id])
	for id in Things.Craft.TOOLS+Things.Craft.CHARMS.map(func(c):return "charm_"+c):jobs.append(["tool",id])
	for family in Arcade.FURNITURE:for n in 4:jobs.append(["play","%s_%d"%[family,n]])
	for id in Pets.LIST:jobs.append(["pet",id])
	for id in Pets.TREATS:jobs.append(["treat",id])
	for id in Pets.WEAR:jobs.append(["petwear",id])
	for id in Shop.TRAILS:jobs.append(["trail",id])
	for id in ["box"]:jobs.append(["shop",id])
	for place in Town.PLACES:
		jobs.append(["place",place])
		for spot in Town.PLACES[place].spots:jobs.append(["spot",place+"_"+spot[0]])
		for id in Town.finds(place):jobs.append(["find",id])
	for id in preload("res://play/festival_data.gd").DAYS:jobs.append(["spot","fair_"+id])
	for id in Shop.all():
		if id.begins_with("wear:"):jobs.append(["wear",id.trim_prefix("wear:").replace(":","_")])
	for id in ["hub","light","view","run","use","notebook","paint","piano","clean","house","mail","games","photo","seek","garden","toys","physics","weather","party","music","routine","pets","jobs","craft","stall","secret","prints","favors","calendar","arcade","ticket","wandbook","secrets","story","dreams"]:jobs.append(["icon",id])
	for id in ["frames","bar","cafe","potion","clinic","waters"]:jobs.append(["icon",id])
	for id in Boutique.Brew.TOOLS:jobs.append(["tool",id])
	for id in Boutique.Brew.charms():
		if id not in Things.Craft.CHARMS:jobs.append(["tool","charm_"+id])
	for id in Boutique.Frames.STYLES:for form in Boutique.Frames.SHAPES:jobs.append(["frame",id+"_"+form])
	return jobs

func run()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(Things.DIR))
	var only:=OS.get_cmdline_user_args()
	var mesh_only:=only.has("--meshes-only")
	if mesh_only:
		only.remove_at(only.find("--meshes-only"))
	elif DisplayServer.get_name()=="headless":
		push_error("Full play art bake needs a rendering display; use --meshes-only only for logic tests.")
		quit(1)
		return
	var meshes_written:=0
	var jobs:=authored_jobs()
	var view:=SubViewport.new()
	view.size=Vector2i(512,512)
	view.transparent_bg=true
	view.own_world_3d=true
	view.msaa_3d=Viewport.MSAA_4X
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var env:=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("#fff4ee")
	env.environment.ambient_light_energy=.62
	view.add_child(env)
	for spec in [[Vector3(-38,-32,0),.72],[Vector3(-14,60,0),.22]]:
		var sun:=DirectionalLight3D.new()
		sun.rotation_degrees=spec[0]
		sun.light_energy=spec[1]
		view.add_child(sun)
	var cam:=Camera3D.new()
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	view.add_child(cam)
	var failed:=0
	for n in jobs.size():
		var job:Array=jobs[n]
		var name:="%s_%s"%job
		# "2/4" sews the third of four shares, so four runs can go side by side.
		if only.size()==1 and "/" in only[0]:
			if n%int(only[0].get_slice("/",1))!=int(only[0].get_slice("/",0)):continue
		elif not only.is_empty() and job[1] not in only and not (job[0]+"s" in only and n%4==int(only[-1])):continue
		if mesh_only and job[0] in ["wear","play"]:continue # thumbnails only; no packed scene
		var made:Node3D
		match job[0]:
			"pet":made=Zoo.new().pet(job[1])
			"treat":made=Zoo.new().small("treat",job[1])
			"petwear":made=Boutique.new().small("wear",job[1])
			"wear":made=_model(job[1])
			"play": # furniture is built by its catalog; only the picture is kept
				made=preload("res://scene/catalog.gd").create(job[1])
				for m in made.find_children("*","VisualInstance3D",true,false):m.layers=1
			_:made=Boutique.new().make(job[0],job[1])
		if made==null:
			failed+=1
			push_error("No authored geometry for "+name)
			continue
		if job[0] in ["place","spot","find","secret","nook","tinydoor"] or job[1]=="cloud" and job[0]!="wand":TownPack.pack(made,4.5 if job[0] in ["place","secret"] else 0.)
		for m in made.find_children("*","",true,false):m.owner=made
		var pack:=PackedScene.new()
		if pack.pack(made)!=OK:
			failed+=1
			push_error("Could not pack authored geometry for "+name)
			made.free()
			continue
		if job[0] not in ["wear","play"]:
			if ResourceSaver.save(pack,Things.DIR+name+".scn",ResourceSaver.FLAG_COMPRESS)!=OK:failed+=1
			else:meshes_written+=1
		if mesh_only:
			made.free()
			continue
		if job[0]=="frame" and not job[1].ends_with("_wide"): # one picture per design
			made.free()
			continue
		view.add_child(made)
		var box:AABB
		var first:=true
		for m in made.find_children("*","MeshInstance3D",true,false):
			var b:AABB=made.global_transform.affine_inverse()*m.global_transform*m.get_aabb()
			box=b if first else box.merge(b)
			first=false
		var mid:=box.get_center()
		cam.position=mid+Vector3(.35,.62,1.).normalized()*maxf(2.,box.size.length())
		cam.look_at(mid)
		cam.size=box.size.length()*.86
		if job[0]=="frame":cam.position=mid+Vector3(.1,.1,2.)
		if job[0]=="frame":cam.look_at(mid)
		if job[0]=="wear":
			var spot:String=job[1].substr(job[1].find("_")+1)
			var frame:Array=FRAMES.get(spot,[.62,1.42])
			for m in made.find_children("*","MeshInstance3D",true,false):m.layers=1
			cam.position=Vector3(.45,frame[0]+.25,2.)
			cam.look_at(Vector3(0,frame[0],0))
			cam.size=frame[1]
		for i in 3:await process_frame
		var shot:=view.get_texture().get_image()
		if job[1] in Pets.CLEAR or job[0] in ["wear","trail","petwear"] or job[0]=="toy" and "_" in job[1]: # see-through skin comes out darkened by the empty backdrop
			shot.convert(Image.FORMAT_RGBA8)
			for y in 512:
				for x in 512:
					var px:=shot.get_pixel(x,y)
					if px.a>.02 and px.a<1.:shot.set_pixel(x,y,Color(px.r/px.a,px.g/px.a,px.b/px.a,px.a))
		var wide:=320 if job[0] in ["wear","place","secret"] else 192
		shot.resize(wide,wide,Image.INTERPOLATE_LANCZOS)
		if ResourceSaver.save(ImageTexture.create_from_image(shot),Things.DIR+name+".res",ResourceSaver.FLAG_COMPRESS)!=OK:failed+=1
		view.remove_child(made)
		made.free()
	if mesh_only:
		if meshes_written==0:failed+=1
		print("PLAY_MESHES scenes=%d pictures=not_baked failed=%d"%[meshes_written,failed])
		quit(1 if failed else 0)
		return
	# Portraits of everyone who can come to tea.
	if only.is_empty() or "guests" in only or "/" in only[0]:
		var share:String=only[-1] if not only.is_empty() and "/" in only[-1] else "0/1"
		for n in Atelier.INDEX.data.size():
			if n%int(share.get_slice("/",1))!=int(share.get_slice("/",0)):continue
			var id:String=Atelier.INDEX.data[n].id
			var who:=Atelier.new()
			view.add_child(who)
			who.setup(id)
			who.animate("idle",.3,0.,0.)
			for m in who.find_children("*","MeshInstance3D",true,false):m.layers=1
			cam.position=Vector3(.35,.98,2.)
			cam.look_at(Vector3(0,.88,0))
			cam.size=1.02
			for i in 3:await process_frame
			var shot:=view.get_texture().get_image()
			shot.resize(192,192,Image.INTERPOLATE_LANCZOS)
			if ResourceSaver.save(ImageTexture.create_from_image(shot),Things.DIR+"guest_"+id+".res",ResourceSaver.FLAG_COMPRESS)!=OK:failed+=1
			view.remove_child(who)
			who.free()
	print("PLAY_THINGS made=%d failed=%d"%[jobs.size(),failed])
	quit(1 if failed else 0)
