extends SceneTree
## PRIVATE QA ONLY. Exports the live character and attachment in its actual
## in-game transform. Keep all rendered projects, meshes and stills private.
const Room=preload("res://scene/room.gd")
const Wardrobe=preload("res://scene/wardrobe.gd")
func _initialize()->void:call_deferred("_export")
func _export()->void:
	var args:=OS.get_cmdline_user_args()
	if args.size()<1 or args.size()>2 or not DirAccess.dir_exists_absolute(args[0]):quit(2);return
	var room:=Room.new();root.add_child(room);room.set_process(false);room.set_playing(true)
	var wardrobe:=Wardrobe.new();room.add_child(wardrobe)
	if not wardrobe.setup(room):quit(3);return
	var looks:Dictionary={}
	for id in Wardrobe.DRESS_SWATCHES:looks[id]={"dress":id}
	if args.size()==2 and args[1]=="expansion":
		looks={
			"almond_bakery_pinafore":{"dress":"almond_bakery_pinafore","hat":"lace_sunbonnet","bow":"almond_biscuit_brooch","bag":"love_letter_pouch","wrist_left":"candy_daisy_cuff","wrist_right":"candy_daisy_cuff","sticker":"berry_ribbon_patch"},
			"ribbon_ballet_tutu":{"dress":"ribbon_ballet_tutu","bow":"butterfly_ribbon"},
			"rain_garden_coat":{"dress":"rain_garden_coat","bag":"shell_macaron_purse"},
			"sailor_day_dress":{"dress":"sailor_day_dress","neck":"sailor_lace_collar","wrist_left":"ribbon_bell_cuff","wrist_right":"ribbon_bell_cuff"},
			"cloud_sleep_set":{"dress":"cloud_sleep_set","hat":"cloud_sleep_cap","neck":"cloud_shawl","sticker":"moonfelt_patch"}
		}
	for id in looks:
		if not wardrobe.set_state({"choices":looks[id]}):quit(4);return
		# Freeze the true current mesh transforms only. Export no environment,
		# animation tracks, game data, hidden preview nodes or light objects.
		var model:=room.get_character_model()
		var pose:=Node3D.new();pose.name=id;root.add_child(pose)
		for m in model.find_children("*","MeshInstance3D",true,false):
			var vis:=m as MeshInstance3D
			if not vis.is_visible_in_tree() or vis.mesh==null:continue
			var inst:=MeshInstance3D.new();pose.add_child(inst)
			inst.name=vis.name;inst.mesh=vis.mesh
			inst.transform=model.global_transform.affine_inverse()*vis.global_transform
			for s in inst.mesh.get_surface_count():
				inst.set_surface_override_material(s,vis.get_active_material(s))
		var doc:=GLTFDocument.new();var state:=GLTFState.new()
		var err:=doc.append_from_scene(pose,state)
		if err==OK:err=doc.write_to_filesystem(state,args[0].path_join(id+".glb"))
		print("Frozen body + garment ",id," mesh count ",pose.get_child_count()," err ",err)
		pose.free()
		if err!=OK:quit(5);return
	quit(0)
