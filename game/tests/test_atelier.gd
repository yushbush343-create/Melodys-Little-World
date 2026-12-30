extends SceneTree
## Real game, all sixty standing models: load, slots, dyes, clips, save, return.
const Atelier=preload("res://scene/atelier_actor.gd")
const Collection=preload("res://scene/character_collection.gd")
var checks:=0
var failed:=0
func ok(value:bool,what:String)->void:
	checks+=1
	if not value:
		failed+=1
		print("FAIL ",what)
func _initialize()->void:run.call_deferred()
func pick(game:Node,id:String)->void:
	game._character_model_requested(id)
	while not game._pending_model.is_empty():await process_frame
func check_feet(actor:Node3D)->void:
	var player:AnimationPlayer=actor._player
	var body:Node3D=actor.find_child("MelodyStandingRig",true,false)
	for gait in actor.Gaits.GAITS:
		var g:Dictionary=actor.Gaits.GAITS[gait]
		player.play(gait)
		var worst:=0.
		for side in [["L",0.],["R",.5]]:
			var foot:Node3D=body.find_child("Foot_"+side[0],true,false)
			var rest_z:float=foot.position.z+foot.get_parent().position.z+foot.get_parent().get_parent().position.z
			for i in 12:
				var t:float=g.duty*i/12.
				player.seek(fposmod(t+side[1],1.),true)
				var at:Vector3=body.global_transform.affine_inverse()*foot.global_position
				worst=maxf(worst,maxf(absf(at.y-actor.Gaits.FOOT_Y),absf(at.z-rest_z-g.step*(.5-t/g.duty))))
		ok(worst<.005,"%s %s keeps planted feet still (%.4f m)"%[actor.entry.id,gait,worst])
	player.play("idle")
func check_warmup()->void:
	var warm:ArrayMesh=load("res://scene/atelier_warmup.tres")
	var kinds:={}
	for i in warm.get_surface_count():kinds[Atelier.shader_kind(warm.surface_get_material(i))]=true
	for row in Atelier.get_presets():
		var model:Node=load(Atelier.path_for(row.id)).instantiate()
		var missing:=0
		for mesh in model.find_children("*","MeshInstance3D",true,false):
			for i in mesh.mesh.get_surface_count():missing+=int(not kinds.has(Atelier.shader_kind(mesh.mesh.surface_get_material(i))))
		ok(missing==0,row.id+" shaders are all warmed")
		model.free()
func run()->void:
	check_warmup()
	var game:Node=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	var room:Node3D=game.room
	var stride:=[INF,-INF]
	var wardrobe_before:Dictionary=game.wardrobe.get_state()
	ok(Atelier.get_presets().size()==60,"sixty presets")
	for row:Dictionary in Atelier.INDEX.data:
		var id:String=row.id
		await pick(game,id)
		var actor:Atelier=room.get_atelier()
		if actor==null or actor.entry.id!=id:
			ok(false,id+" load")
			continue
		check_feet(actor)
		ok(not room.get_character_model().visible,id+" hides hero")
		ok(actor._slots.size()==row.slots.size(),id+" slots")
		for slot in row.slots:ok(actor._slots.has(slot[0]),id+" slot "+slot[0])
		for dye in row.dyes:
			ok(actor._dyes.has(dye[0]),id+" dye "+dye[0])
			if actor._dyes.has(dye[0]):ok("#"+actor._dyes[dye[0]][0][2].albedo_color.to_html(false).to_upper()==dye[2],id+" default "+dye[0])
		# Take off and dye through the same handlers the wardrobe menu calls.
		var slot:String=row.slots[0][0]
		var part:String=row.dyes[0][0]
		game._wardrobe_choice(slot,"off")
		game._wardrobe_color(part,"#123456")
		ok(actor==room.get_atelier(),id+" edits keep the loaded model")
		ok(actor._slots[slot].all(func(m):return not m.visible),id+" off")
		var ref:Array=actor._dyes[part][0]
		ok(ref[0].get_active_material(ref[1]).albedo_color.to_html(false)=="123456",id+" dyed")
		# Borrow every shared piece; her own steps aside and returns.
		var before:Array=actor._slots.values().map(func(list):return list.map(func(m):return m.visible))
		for spot in Atelier.SHARED:
			for piece in Atelier.SHARED[spot]:
				game._wardrobe_choice(spot,piece)
				var worn:Node3D=actor._shared.get(spot)
				ok(worn!=null and worn.get_child_count()>0 and actor.get_wardrobe_state().choices[spot]==piece,id+" wears "+piece)
		var bone:Node=actor.find_child("Back",true,false)
		for list in actor._slots.values():
			for mesh in list:
				if bone.is_ancestor_of(mesh) and mesh.visible:ok(false,id+" own back piece still shows")
		ok(Collection.canonical_state(JSON.parse_string(JSON.stringify(room.get_character_design())))==room.get_character_design(),id+" shared save round trip")
		for spot in Atelier.SHARED:game._wardrobe_choice(spot,"original")
		ok(actor._shared.is_empty() and not room.get_character_design().has("shared"),id+" gives shared pieces back")
		ok(actor._slots.values().map(func(list):return list.map(func(m):return m.visible))==before,id+" own pieces return")
		var saved:Dictionary=JSON.parse_string(JSON.stringify(room.get_character_design()))
		ok(Collection.canonical_state(saved)==room.get_character_design(),id+" save round trip")
		game._character_shapes_reset()
		ok(room.get_character_design().has("removed"),id+" shape reset keeps clothes")
		game._wardrobe_reset()
		ok(actor._slots[slot].all(func(m):return m.visible) and ref[0].get_active_material(ref[1])==ref[2],id+" reset")
		for emote in room.get_emote_options():
			ok(room.play_emote(emote.id),id+" "+emote.id)
			for i in 12:room._process(.1)
			ok(actor._player.assigned_animation==emote.id,id+" plays "+emote.id)
		room.stop_emote()
		for i in 5:room._process(.1)
		ok(actor._player.assigned_animation=="idle",id+" idles")
		# Walk loop: record planted-foot travel and prove no seam jump.
		var foot:Node3D=actor.find_child("Foot_L",true,false)
		var prior:=Vector3.ZERO
		var jump:=0.
		for i in 240:
			actor.animate("walk",1./60.,Atelier.WALK_METRES/Atelier.WALK_CYCLE,0.)
			var at:=actor.to_local(foot.global_position)
			if i>40:
				jump=maxf(jump,at.distance_to(prior))
				stride=[minf(stride[0],at.z),maxf(stride[1],at.z)]
			prior=at
		ok(jump<.03,id+" walk seam "+str(jump))
	print("foot z range ",stride)
	ok(not Collection.is_valid_state({"model":"atelier_99"}),"unknown model")
	ok(not Collection.is_valid_state({"model":"atelier_01","removed":["nope"]}),"unknown slot")
	for bad in [[],{"nope":"witch"},{"shared_hat":"nope"},{"shared_hat":["witch"]}]:ok(not Collection.is_valid_state({"model":"atelier_01","shared":bad}),"bad shared piece")
	ok(not Collection.is_valid_state({"model":"atelier_01","dyes":{Atelier.INDEX.data[0].dyes[0][0]:"#12345G"}}),"bad dye")
	room.set_reduced_motion(true)
	ok(room.get_atelier()._player.assigned_animation=="neutral","reduced motion")
	room.set_reduced_motion(false)
	ok(room.set_character_target(Vector3(1.75,0,1.43)),"walk target")
	var from:Vector3=room.get_character().position
	for i in 20:room._process(.05)
	ok(room.get_character().position.distance_to(from)>.2 and room.get_atelier()._player.assigned_animation=="walk","walks")
	for gait in ["run","sneak","skip"]:
		room.set_locomotion(gait)
		from=room.get_character().position
		room.set_character_target(room.to_global(Vector3(-.4,0,1.1) if from.x>.2 else Vector3(1.75,0,1.43)))
		var used:=false
		for i in 30:
			room._process(.05)
			used=used or room.get_atelier()._player.assigned_animation==gait
		ok(used and room.get_character().position.distance_to(from)>.2,gait+" moves her with its own clip")
	room.set_locomotion("walk")
	game._world_requested("new_furnished","","Atelier test")
	await pick(game,"atelier_45")
	# Fast taps: only the last choice may land, and choosing the hero cancels.
	game._character_model_requested("atelier_03")
	ok(room.get_atelier().entry.id=="atelier_45","old model stays while loading")
	await pick(game,"atelier_04")
	for i in 30:await process_frame
	ok(room.get_atelier().entry.id=="atelier_04","last tap wins")
	game._character_model_requested("atelier_05")
	game._character_model_requested("original")
	for i in 30:await process_frame
	ok(room.get_atelier()==null,"hero cancels pending model")
	for id in ["atelier_10","atelier_11","atelier_12","atelier_13","atelier_14"]:
		game._character_model_requested(id)
		await process_frame
	await pick(game,"atelier_04")
	game._character_model_requested("atelier_15")
	game._character_model_requested("original")
	while not game._loading_model.is_empty():await process_frame
	for i in 5:await process_frame
	for id in ["atelier_05","atelier_10","atelier_11","atelier_12","atelier_13","atelier_14","atelier_15"]:
		ok(not ResourceLoader.has_cached(Atelier.path_for(id)),id+" is released after being tapped past")
	await pick(game,"atelier_45")
	game._wardrobe_color(room.get_atelier().entry.dyes[0][0],"#ABCDEF")
	# Durable save through the actual world store.
	game._wardrobe_choice(room.get_atelier().entry.slots[1][0],"off")
	game._wardrobe_choice("shared_hat","witch")
	var design:Dictionary=room.get_character_design()
	# Each model keeps its own edits, in play and through a save.
	await pick(game,"atelier_07")
	ok(room.get_character_design()=={"model":"atelier_07"},"other model starts clean")
	game._wardrobe_choice(room.get_atelier().entry.slots[0][0],"off")
	var second:Dictionary=room.get_character_design()
	await pick(game,"atelier_45")
	ok(room.get_character_design()==design,"edits return with the model")
	game._save_room()
	game._character_model_requested("original")
	ok(room.get_atelier()==null and room.get_character_model().visible and game.wardrobe.get_state()==wardrobe_before,"original hero returns")
	ok(room.play_emote("cheer"),"original emotes return")
	game._dirty=false
	ok(game._load_room(),"load")
	ok(room.get_character_design()==design,"world reopens the saved model and clothes")
	ok(room.get_atelier()._shared.has("shared_hat"),"world reopens with the shared hat on")
	await pick(game,"atelier_07")
	ok(room.get_character_design()==second,"unworn model edits survive a save")
	game._wardrobe_reset()
	ok(not game._capture_state().atelier_looks.has("atelier_07"),"reset forgets edits")
	var old:Dictionary=game._capture_state()
	old.erase("atelier_looks")
	old["character_design"]=design
	ok(not game.world_save._validated(old).is_empty() and game._apply_world_data(old),"older save opens")
	ok(game._atelier_looks=={"atelier_45":design},"older save seeds its one look")
	for bad in [[],{"atelier_07":design},{"atelier_45":{"model":"atelier_45","dyes":{"nope":"#FFFFFF"}}},{"x":1}]:
		old["atelier_looks"]=bad
		ok(game.world_save._validated(old).is_empty(),"bad looks rejected")
	game._world_requested("new_furnished","","Atelier second room")
	ok(game._atelier_looks.is_empty(),"new room starts without edits")
	print("ATELIER_RESULT checks=%d failed=%d"%[checks,failed])
	quit(1 if failed else 0)
