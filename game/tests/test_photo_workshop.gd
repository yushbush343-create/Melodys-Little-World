extends SceneTree
## Checks v21 Photo furniture and the new photo session on the real game and its rigs.
## -- art            mesh + shop previews only (no display or private hero needed)
## -- play MODEL OUT_DIR  actual wardrobe, seat and emote test; optional real rendered PNGs
const Catalog=preload("res://scene/catalog.gd")
const Preview=preload("res://ui/cottage_preview.gd")
const Things=preload("res://play/things.gd")
const Moves=preload("res://scene/atelier_moves.gd")
const Props=preload("res://scene/atelier_props.gd")
const Wardrobe=preload("res://scene/wardrobe.gd")
const Cottage=preload("res://core/cottage.gd")
const NEW_MOVES=["say_cheese","snap_friend","quick_poses","model_walk","superstar","photo_proud","selfie","finger_frame","ear_flip","photo_bomb"]
const NEW_KINDS=["bigcamera","photobooth","backdrop","albumtable","photoline"]
var missing:=0
var checks:=0

func expect(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		missing+=1
		printerr("PHOTO_ART FAIL: "+label)

func _initialize()->void:run.call_deferred()
func tick(n:int)->void:
	for i in n:await process_frame

func run()->void:
	var args:=OS.get_cmdline_user_args()
	if args.is_empty() or args[0]=="art":
		art(args[1] if args.size()>1 else "")
	elif args[0]=="play":
		await play(args[1] if args.size()>1 else "plush",args[2] if args.size()>2 else "")
	else:
		expect(false,"unknown test section")
	print("PHOTO_ART_RESULT checks=%d failed=%d"%[checks,missing])
	quit(1 if missing else 0)

func art(dir:String)->void:
	var seen_ids:={}
	var seen_geometry:={}
	var seen_pictures:={}
	var family_shapes:={}
	var output:=Image.create(Preview.SIZE*4,Preview.SIZE*5,false,Image.FORMAT_RGBA8)
	output.fill(Color("#fff4e7"))
	for row in Catalog.get_defs():
		if row.get("category","")!="Photo":continue
		var key:String=row.id
		expect(not seen_ids.has(key),key+" stable unique id")
		seen_ids[key]=true
		var kind:String=row.kind
		expect(kind in NEW_KINDS and row.shape in [0,1,2,3],key+" is one of five families with four cuts")
		if not kind in NEW_KINDS:continue
		var shapes:Dictionary=family_shapes.get_or_add(kind,{})
		shapes[row.shape]=true
		var model:Node3D=Catalog.create(key)
		var mesh:Mesh=model.get_node("Body").mesh
		var a:=mesh.get_aabb()
		expect(a.size.x<=row.size.x+.005 and a.size.z<=row.size.y+.005 and a.end.y<=row.height+.003,key+" visible parts fit footprint "+str(a))
		expect(maxf(-a.position.x,a.end.x)<=row.size.x*.5+.005 and maxf(-a.position.z,a.end.z)<=row.size.y*.5+.005,key+" fits either side of the placement center")
		var vertices:=mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array
		var geometry:=hash(vertices)
		expect(not seen_geometry.has(geometry),key+" different shape, not only a dye")
		seen_geometry[geometry]=key
		model.free()
		var thumb:=Preview.render(key)
		expect(thumb.get_used_rect().get_area()>140,key+" has a real model-derived thumbnail")
		var ink:=hash(thumb.get_data())
		expect(not seen_pictures.has(ink),key+" distinct inventory picture")
		seen_pictures[ink]=true
		output.blend_rect(thumb,Rect2i(0,0,Preview.SIZE,Preview.SIZE),Vector2i(row.shape,NEW_KINDS.find(kind))*Preview.SIZE)
		var actions:Array=Things.USES[kind]
		expect(actions.any(func(a):return a[2]=="open" and a[3] in ["studio","photos"]),key+" opens its studio or album")
		for action in actions:
			if action[2]=="move":expect(action[3][0] in NEW_MOVES,key+" uses a new move")
	expect(seen_ids.size()==20,"twenty distinct photo pieces")
	for kind in NEW_KINDS:expect(family_shapes.get(kind,{}).size()==4,kind+" has four shapes")
	for id in NEW_MOVES:
		expect(Moves.EMOTES.has(id),id+" is a real authored move")
		if Moves.EMOTES.has(id):
			var move:Array=Moves.EMOTES[id]
			expect(move[2]>=2. and move[3].size()>=4,id+" has a developed gesture")
	expect(Moves.EMOTES.photo_proud[4].get("prop")=="snapshot","proud photo emote holds a photo, not a closed storybook")
	if Props.PARTS.has("snapshot"):
		var print_prop:=Props.build("snapshot")
		expect(print_prop.get_child_count()>=7,"photo includes frame, paper print and image details")
		print_prop.free()
	expect(Wardrobe._is_choice("dress","photo_booth_gown"),"Photo booth outfit selectable on original rig")
	if dir!="":
		DirAccess.make_dir_recursive_absolute(dir)
		expect(output.save_png(dir.path_join("photo-furniture-menu.png"))==OK,"saved actual in-game shop previews")

func play(model:String,dir:String)->void:
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await tick(12)
	game._character_model_requested("original" if model=="plush" else model)
	var ready:=false
	for i in 1200:
		await process_frame
		if game._pending_model.is_empty() and game._loading_model.is_empty() and ((game.room.get_atelier()==null)==(model=="plush")):
			ready=true
			break
	expect(ready,model+" loads")
	if not ready:return
	# Avoid autonomous motion or an old saved outfit affecting the test images.
	game.room.set_character_studio(true)
	if model=="plush":
		game._wardrobe_choice("dress","photo_booth_gown")
		expect(game.wardrobe.get_state().get("choices",{}).get("dress")=="photo_booth_gown","classic wears the fitted photo gown")
		expect(game.wardrobe._wearables.has("dress"),"classic has a real dress mesh")
	else:
		var actor=game.room.get_atelier()
		var pieces:=0
		# Apply the set to its real bones via the normal family wardrobe API.
		for spot in ["shared_dress","shared_hat","shared_neck","shared_face","shared_shoes"]:
			if not actor.SHARED.get(spot,{}).has("photobooth"):continue
			game._wardrobe_choice(spot,"photobooth")
			var entry:Dictionary=actor._shared.get(spot,{})
			expect(not entry.get("nodes",[]).is_empty(),"Collector wears baked "+spot)
			if spot=="shared_face":
				var found_lenses:=false
				for joint in entry.get("nodes",[]):
					for mesh:MeshInstance3D in joint.find_children("*","MeshInstance3D",true,false):
						for surface in mesh.mesh.get_surface_count():
							var mat:=mesh.get_active_material(surface) as StandardMaterial3D
							if mat!=null and mat.resource_name=="Glass lenses":
								found_lenses=true
								expect(mat.transparency==BaseMaterial3D.TRANSPARENCY_ALPHA and mat.albedo_color.a<=.16,"Photo spectacles reveal eyes through their two padded sides")
				expect(found_lenses,"Photo spectacles have real translucent lenses")
			pieces+=1
		expect(pieces==5,"all five Photo booth pieces were fitted")
	await tick(6)
	var vp:SubViewport
	var camera:Camera3D
	if dir!="":
		DirAccess.make_dir_recursive_absolute(dir)
		expect(DisplayServer.get_name()!="headless","pictures require a real rendering driver")
		if DisplayServer.get_name()!="headless":
			vp=SubViewport.new()
			vp.size=Vector2i(480,520)
			vp.world_3d=game.room.get_world_3d()
			vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
			game.add_child(vp)
			camera=Camera3D.new()
			vp.add_child(camera)
			camera.current=true
			camera.cull_mask=2
			camera.projection=Camera3D.PROJECTION_ORTHOGONAL
			camera.environment=Environment.new()
			camera.environment.background_mode=Environment.BG_COLOR
			camera.environment.background_color=Color("#f1e1d8")
			camera.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
			camera.environment.ambient_light_color=Color("#fff3e9")
			camera.environment.ambient_light_energy=0.72
			var height:float=game.room.get_tall()
			camera.size=height*1.29
			var hero:Node3D=game.room.get_character()
			var target:Vector3=hero.global_position+Vector3.UP*(height*.49)
			camera.global_position=target+hero.global_basis.z.normalized()*3.+Vector3.UP*.14
			camera.look_at(target)
			await tick(8)
			# Front, three-quarter and back of the actually equipped garment, without camera/UI overlays.
			for angle in [0.,PI*.33,PI]:
				var offset:=hero.global_basis.z.normalized().rotated(Vector3.UP,angle)*3.
				camera.global_position=target+offset+Vector3.UP*.14
				camera.look_at(target)
				await tick(2)
				await RenderingServer.frame_post_draw
				var garment:=vp.get_texture().get_image()
				expect(garment!=null and not garment.is_empty(),model+" dress rendered")
				if garment!=null:
					expect(garment.save_png(dir.path_join("%s-gown-%d.png"%[model,roundi(rad_to_deg(angle))]))==OK,model+" gown picture written")
			camera.global_position=target+hero.global_basis.z.normalized()*3.+Vector3.UP*.14
			camera.look_at(target)
	for id in NEW_MOVES:
		expect(game.room.play_emote(id),model+" starts "+id)
		await tick(1)
		var movesig:={}
		for t in 3:
			game.room._emote_elapsed=(float(t)*.27+.22)*float(Moves.EMOTES[id][2])
			await tick(2)
			expect(game.room._character_emote==id,model+" plays "+id+" without replacement")
			var actual:String=game.room.get_atelier()._clip if model!="plush" else game.room._motion._prop_id
			expect(actual==id,model+" evaluated exact authored move "+id)
			if Moves.EMOTES[id][4].has("prop"):
				var held:Node3D=game.room.get_atelier()._prop if model!="plush" else game.room._motion._active_prop
				expect(is_instance_valid(held) and held.get_child_count()>0,model+" has actual "+Moves.EMOTES[id][4].prop+" in paw")
			var bones:Array=[]
			var rig:Node=game.room.get_atelier() if model!="plush" else game.room.get_character_model()
			if rig:
				for bone in ["Head","Arm_L","Arm_R"]:
					var child:=rig.find_child(bone,true,false) as Node3D
					if child:bones.append(child.global_transform)
			expect(bones.size()==3,model+" has three actual animation pivots for "+id)
			movesig[str(bones)]=true
			if vp!=null:
				await RenderingServer.frame_post_draw
				var pic:=vp.get_texture().get_image()
				expect(pic!=null and not pic.is_empty(),id+" rendered")
				if pic!=null:
					expect(pic.save_png(dir.path_join("%s-%s-%d.png"%[model,id,t]))==OK,id+" picture written")
		expect(movesig.size()>1,model+" moves through distinct poses for "+id)
	var def:=Catalog.get_def("home_photo_booth_0")
	var row:Dictionary=Cottage.furnished("Garden",0,0).layout[0].duplicate(true)
	for yaw in [0.,90.]:
		# A clean blank template is a real supported room. Reset the old seat
		# and walk position between orientations, as a world switch would.
		expect(game.placement.replace_layout([]),"cleared last booth before rotating")
		expect(game.room.set_template("blank"),"opened blank studio room")
		row.merge({"id":"photo_seat","catalog":def.id,"x":-1.65,"y":.045,"z":-.55,"yaw":yaw,"scale":1.,"variant":0,"support":"floor","group":"","state":false},true)
		var fitted:bool=game.placement.replace_layout([row])
		expect(fitted,"placed full-size booth at yaw "+str(yaw)+": "+game.placement.last_error)
		if not fitted:continue
		await tick(2)
		# Exercise the furniture's actual "Squeeze in" action, including
		# route selection and arrival. Never teleport to the seat for QA.
		var placed:Dictionary=game.play.row_of("photo_seat")
		var sits:Array=game.play.actions(placed).filter(func(option):return option[0]=="sit")
		expect(sits.size()==1,"the booth exposes one Squeeze in action")
		if sits.is_empty():continue
		game.play.use(placed,sits[0])
		for i in 600:
			await process_frame
			if game.room.perched()=="sit":break
		expect(game.room.perched()=="sit","walked up and sat through the actual furniture action")
		await tick(4)
		var node:Node3D=game.play.node_of("photo_seat")
		var c:Vector3=game.room.get_character().global_position
		c.y=game.room._perch.get("seat",0.)
		var local:=node.to_local(c)
		expect(Vector2(local.x-def.size.x*.03,local.z+.02).length()<.035,"booth seated on actual stool center "+str(local))
		expect(absf(local.y-.58)<.035,"booth seated on stool cushion "+str(local))
		var booth_mesh:MeshInstance3D=node.get_node("Body")
		var solid:=booth_mesh.mesh.generate_triangle_mesh()
		var hero:Node3D=game.room.get_character()
		for side in ["L","R"]:
			var eye:=hero.find_child("Eye_"+side,true,false) as Node3D
			expect(eye!=null,"seated "+model+" has a real "+side+" eye")
			if eye:
				var face:=booth_mesh.to_local(eye.global_position)
				var look_from:=Vector3(face.x,face.y,def.size.y+.35)
				expect(solid.intersect_segment(look_from,face).is_empty(),"booth curtains and cabinet keep "+side+" eye visible")
		# Trace through the tip itself, not the character pivot: tall Collector
		# ears used to go straight through the opaque canopy.
		var ear:=hero.find_child("Tall_soft_plush_ear" if model=="plush" else "Padded_ear_L",true,false) as MeshInstance3D
		expect(ear!=null,model+" has a real outer ear for clearance")
		if ear:
			var hi:=Vector3(0,-INF,0)
			for surf in ear.mesh.get_surface_count():
				for v:Vector3 in ear.mesh.surface_get_arrays(surf)[Mesh.ARRAY_VERTEX]:
					var pt:=booth_mesh.to_local(ear.to_global(v))
					if pt.y>hi.y:hi=pt
			expect(solid.intersect_segment(hi-Vector3.UP*.19,hi+Vector3.UP*.25).is_empty(),"seated ear passes freely through booth skylight")
		game.room.unperch()
	game.free()
