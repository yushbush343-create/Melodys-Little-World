extends SceneTree
## Sews every dish, crop and fish of play/things.gd, saves them under assets/play
## and photographs each one for the menus. Needs a display (xvfb-run is enough).
const Things := preload("res://play/things.gd")
const Atelier := preload("res://scene/atelier_actor.gd")
const Kitchen := preload("res://scripts/play_tailor.gd")
const Zoo := preload("res://scripts/pet_tailor.gd")
const Pets := preload("res://play/pets_data.gd")

func _initialize()->void:run.call_deferred()

func run()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(Things.DIR))
	var only:=OS.get_cmdline_user_args()
	var jobs:=[]
	for id in Things.DISHES:jobs.append(["dish",id])
	for id in Things.FISH:jobs.append(["fish",id])
	for id in Things.CROPS:jobs.append(["crop",id])
	for stage in 3:jobs.append(["sprout",str(stage)])
	for id in ["switch","planter","dust","chick","puddle","leaves","snow0","snow1","snow2","blossoms","pinwheel","wheel","melon","rainbow","cloud","lantern","party","bunting","charm_spring","charm_summer","charm_autumn","charm_winter"]:jobs.append(["thing",id])
	for id in Things.TOYS:jobs.append(["toy",id])
	for id in Things.TOOLS:jobs.append(["tool",id])
	for id in Pets.LIST:jobs.append(["pet",id])
	for id in Pets.TREATS:jobs.append(["treat",id])
	for id in Pets.WEAR:jobs.append(["petwear",id])
	for id in ["hub","light","view","run","use","notebook","paint","piano","clean","house","mail","games","photo","seek","garden","toys","physics","weather","party","music","routine","pets"]:jobs.append(["icon",id])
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
		var made:Node3D
		match job[0]:
			"pet":made=Zoo.new().pet(job[1])
			"treat":made=Zoo.new().small("treat",job[1])
			"petwear":made=Zoo.new().small("wear",job[1])
			_:made=Kitchen.new().make(job[0],job[1])
		for m in made.find_children("*","",true,false):m.owner=made
		var pack:=PackedScene.new()
		pack.pack(made)
		if ResourceSaver.save(pack,Things.DIR+name+".scn",ResourceSaver.FLAG_COMPRESS)!=OK:failed+=1
		view.add_child(made)
		var box:AABB
		var first:=true
		for m in made.find_children("*","MeshInstance3D",true,false):
			var b:AABB=made.global_transform.affine_inverse()*m.global_transform*m.get_aabb()
			box=b if first else box.merge(b)
			first=false
		var mid:=box.get_center()
		cam.position=mid+Vector3(.35,.62,1.).normalized()*2.
		cam.look_at(mid)
		cam.size=box.size.length()*.86
		for i in 3:await process_frame
		var shot:=view.get_texture().get_image()
		if job[1] in Pets.CLEAR: # see-through skin comes out darkened by the empty backdrop
			shot.convert(Image.FORMAT_RGBA8)
			for y in 512:
				for x in 512:
					var px:=shot.get_pixel(x,y)
					if px.a>.02 and px.a<1.:shot.set_pixel(x,y,Color(px.r/px.a,px.g/px.a,px.b/px.a,px.a))
		shot.resize(192,192,Image.INTERPOLATE_LANCZOS)
		if ResourceSaver.save(ImageTexture.create_from_image(shot),Things.DIR+name+".res",ResourceSaver.FLAG_COMPRESS)!=OK:failed+=1
		view.remove_child(made)
		made.free()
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
