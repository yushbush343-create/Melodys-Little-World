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
# Every colour part of every worn borrowed piece takes a dye of its own.
func check_shared_dyes(game:Node,actor:Atelier)->void:
	var parts:=actor.get_color_parts().filter(func(row):return "/" in row.id and Atelier.SHARED.has(row.id.get_slice("/",0)))
	var spots:={}
	for row in parts:
		spots[row.id.get_slice("/",0)]=true
		var design:=actor.get_state()
		design.get_or_add("dyes",{})[row.id]="#123456"
		ok(Atelier.is_valid_state(design),"%s may dye %s"%[actor.entry.id,row.id])
	ok(spots.size()==Atelier.SHARED.size()-Atelier.Designs.TUNE.size(),actor.entry.id+" every borrowed piece has colours")
	var id:String=parts[0].id
	var ref:Array=actor._shared_parts(id.get_slice("/",0))[id][0]
	game._wardrobe_color(id,"#123456")
	ok(ref[0].get_active_material(ref[1]).albedo_color.to_html(false)=="123456",actor.entry.id+" borrowed piece dyed")
	game._wardrobe_color(id,"")
	ok(ref[0].get_active_material(ref[1])==ref[2],actor.entry.id+" borrowed piece dye cleared")
# Poses stay finite and above the floor on every body; smooth takes the slow way round.
func check_moves(actor:Atelier,smooth:bool)->void:
	var id:String=actor.entry.id
	var feet:=[actor.find_child("Foot_L",true,false),actor.find_child("Foot_R",true,false)]
	for clip in actor.Moves.EMOTES.keys()+actor.Moves.IDLES.keys().map(func(k):return "idle_"+k):
		ok(not actor._player.has_animation(clip),clip+" does not hide a baked clip")
		var length:float=actor.duration(clip)
		var steps:=int(length*60.) if smooth else 6
		var bad:=0
		var jump:=0.
		var last:=[]
		for i in steps+1:
			actor.animate(clip,length/steps,0.,0.,length*i/steps)
			var now:=[actor._moves.paw("L"),actor._moves.paw("R"),actor._moves.nodes.Head.quaternion*Vector3(0,0,.3),actor._moves.nodes.Body.quaternion*Vector3(0,0,.2)]
			for foot in feet:bad+=int(actor._model.to_local(foot.global_position).y<actor.Gaits.FOOT_Y-.004)
			for at in now:bad+=int(not at.is_finite())
			if i>12:
				for k in now.size():jump=maxf(jump,now[k].distance_to(last[k]))
			last=now
		ok(bad==0,"%s %s keeps her above the floor"%[id,clip])
		if smooth:ok(jump<.05,"%s %s moves smoothly (%.3f m in a frame)"%[id,clip,jump])
	for mood in actor.Moves.MOODS:
		for clip in ["idle","walk","idle_reading"]:
			for i in 3:actor.animate(clip,.1,.3,0.,i*.1,mood)
			ok(actor._moves.nodes.values().all(func(n):return n.transform.is_finite()) and actor._mood==mood,"%s %s %s"%[id,mood,clip])
	actor.animate("idle",.5,0.,0.)
	actor.animate("idle",.5,0.,0.,.5)
# Glow, sizes and moving pieces, on whichever model is on stage.
func check_designs(game:Node,actor:Atelier)->void:
	var offered:=func()->Array:return actor.get_options().map(func(row):return row.slot)
	ok("aura_glow" not in offered.call() and "eye_size" in offered.call(),"tuning is offered only for what she wears")
	for id in Atelier.SHARED.shared_aura:
		game._wardrobe_choice("shared_aura",id)
		var motes:Array=actor._shared.shared_aura.nodes.slice(0,-1)
		var seen:int=motes.filter(func(m):return m.visible).size()
		for i in 40:
			actor.animate("idle",.1,0.,0.)
			for mote in motes:
				if not mote.visible or not mote.transform.is_finite():continue
				var p:Vector3=mote.position
				ok(not (p.z>.52 and p.y>.4 and p.y<1.18) or mote.scale.x<.45,id+" keeps her face clear")
		game._wardrobe_choice("aura_amount","many")
		actor.animate("idle",.1,0.,0.)
		ok(motes.filter(func(m):return m.visible).size()>maxi(seen,Atelier.SHARED.shared_aura[id][3]),id+" can have more motes")
		var before:Array=motes.map(func(m):return m.transform)
		actor.animate("idle",.5,0.,0.,0.,"",true)
		ok(motes.map(func(m):return m.transform)==before,id+" rests under reduced motion")
		game._wardrobe_choice("aura_glow","off")
		ok(not actor._lamp.visible and not actor._shared.shared_aura.nodes[-1].visible,id+" glow can be turned off")
		game._wardrobe_choice("aura_glow","original")
		game._wardrobe_choice("aura_amount","original")
	game._wardrobe_color("shared_aura/hearts/Glow hearts","#123456")
	game._wardrobe_choice("shared_aura","hearts")
	var ref:Array=actor._shared_parts("shared_aura")["shared_aura/hearts/Glow hearts"][0]
	ok(ref[0].get_active_material(ref[1]).emission.to_html(false)=="123456","a dyed glow shines in its new colour")
	game._wardrobe_choice("shared_aura","original")
	ok(not actor._lamp.visible,"no aura, no light")
	var eye:MeshInstance3D=actor.find_child("Oval_embroidery_L",true,false)
	var plain:=eye.transform
	game._wardrobe_choice("eye_size","huge")
	game._wardrobe_choice("eye_size","huge")
	ok(is_equal_approx(eye.transform.basis.get_scale().x,plain.basis.get_scale().x*1.28),"eye size does not pile up")
	game._wardrobe_choice("eye_size","original")
	ok(eye.transform.is_equal_approx(plain),"eye size goes back")
	# Socks take the place of her shoes, a tail that of her puff, and a friend changes sides.
	game._wardrobe_choice("shared_legs","stripes")
	ok(actor._slots.values().all(func(list):return list.all(func(m):return not m.visible or m.get_parent().name!="Foot_L")),"socks replace her own shoes")
	game._wardrobe_choice("shared_tail","fox")
	ok(not actor.find_child("Small_back_puff",true,false).visible,"a tail replaces her puff")
	game._wardrobe_choice("shared_friend","chick")
	var beside:float=actor._shared.shared_friend.nodes[0].position.x
	game._wardrobe_choice("friend_side","right")
	ok(absf(actor._shared.shared_friend.nodes[0].position.x-beside)>.3,"a friend can stand on her other side")
	for spot in ["shared_legs","shared_tail","friend_side","shared_friend"]:game._wardrobe_choice(spot,"original")
	ok(actor.find_child("Small_back_puff",true,false).visible,"her puff returns")
	for bad in [{"shared_aura":"nope"},{"eye_size":"giant"},{"patch_nose":"heart"}]:ok(not Atelier.is_valid_state({"model":actor.entry.id,"shared":bad}),"refuses %s"%bad)

# Skins, new ears and the layers worn over one another.
func check_layers(game:Node,actor:Atelier)->void:
	for spot in Atelier.SHARED:
		var names:Array=Atelier.SHARED[spot].values().map(func(row):return row[0])
		for name_ in names:ok(names.count(name_)==1,"%s has one %s"%[spot,name_])
	for spot in Atelier.Designs.SETS.data:ok(Atelier.Designs.SETS.data[spot].size()>=20,"twenty or more new "+spot)
	var hood:MeshInstance3D=actor.find_child(Atelier.BARE.Head,true,false)
	var cloth:=range(hood.mesh.get_surface_count()).filter(func(i):return hood.mesh.surface_get_material(i).resource_name.begins_with("Hood"))[0] as int
	var own:=hood.get_active_material(cloth)
	for id in Atelier.SHARED.shared_skin:
		game._wardrobe_choice("shared_skin",id)
		ok(hood.get_active_material(cloth).albedo_color.is_equal_approx(Color(Atelier.SHARED.shared_skin[id][1].Fur)) and hood.get_active_material(cloth).detail_mask!=null,id+" skin colours and prints her hood")
	game._wardrobe_choice("skin_print","none")
	ok(not hood.get_active_material(cloth).detail_enabled,"a skin can go without its print")
	for spot in ["skin_print","shared_skin"]:game._wardrobe_choice(spot,"original")
	ok(hood.get_active_material(cloth)==own,"her own skin returns")
	var ids:Array=Atelier.Designs.SETS.data.shared_ears.keys()
	for id in ids:
		game._wardrobe_choice("shared_ears",id)
		ok(actor._ears.all(func(m):return not m.visible),id+" ears replace her own")
		for spot in ["shared_earcharm","patch_ear_l"]:game._wardrobe_choice(spot,Atelier.SHARED[spot].keys()[0])
		for node in actor._shared.shared_earcharm.nodes+actor._shared.patch_ear_l.nodes:ok(node.position.length()<.6,id+" ears hold charms and stickers")
	game._wardrobe_choice("ear_match","match")
	var ear:Array=actor._shared_parts("shared_ears")["shared_ears/%s/Fluff ear"%ids[-1]][0]
	ok(ear[0].get_active_material(ear[1])==own,"new ears can match her hood")
	for spot in ["ear_match","shared_ears","shared_earcharm","patch_ear_l"]:game._wardrobe_choice(spot,"original")
	ok(actor._ears.all(func(m):return m.visible),"her own ears return")
	# A belt goes round a coat, two necklaces hang apart and a ring fits over a glove.
	game._wardrobe_choice("shared_waist",ids[0])
	var slim:float=actor._shared.shared_waist.nodes[0].scale.x
	for spot in ["shared_over","shared_neck","shared_neck2","shared_ring"]:game._wardrobe_choice(spot,ids[0])
	ok(actor._shared.shared_waist.nodes[0].scale.x>slim,"a belt goes round a coat")
	ok(actor._shared.shared_neck2.nodes[0].position.y<actor._shared.shared_neck.nodes[0].position.y-.02,"two necklaces hang apart")
	var bare:float=actor._shared.shared_ring.nodes[0].scale.x
	game._wardrobe_choice("shared_gloves",ids[0])
	ok(actor._shared.shared_ring.nodes[0].scale.x>bare,"a ring fits over a glove")
	for spot in ["shared_waist","shared_over","shared_neck","shared_neck2","shared_ring","shared_gloves"]:game._wardrobe_choice(spot,"original")

func check_warmup()->void:
	var warm:ArrayMesh=load("res://scene/atelier_warmup.tres")
	var kinds:={}
	for i in warm.get_surface_count():kinds[Atelier.shader_kind(warm.surface_get_material(i))]=true
	for path:String in Atelier.get_presets().map(func(row):return Atelier.path_for(row.id))+Atelier.warm_paths():
		var model:Node=load(path).instantiate()
		var missing:=0
		for mesh in model.find_children("*","MeshInstance3D",true,false):
			for mat in Atelier.worn_materials(mesh):missing+=int(not kinds.has(Atelier.shader_kind(mat)))
		ok(missing==0,path+" shaders are all warmed")
		model.free()
func run()->void:
	var args:=OS.get_cmdline_user_args()
	var scope:="all"
	var shard:=0
	var shards:=1
	var historical_modulo:=false
	if not args.is_empty():
		if args.size()==1 and args[0] in ["warmup","contract"]:
			scope=args[0]
		elif args.size()==2 and args[0]=="models" or args.size()==1 and "/" in args[0]:
			historical_modulo=args.size()==1
			scope="legacy_shard" if historical_modulo else "models"
			var pair:=args[-1].split("/")
			if pair.size()!=2 or not pair[0].is_valid_int() or not pair[1].is_valid_int():
				printerr("Use models INDEX/COUNT, COUNT 1..60")
				quit(2);return
			shard=int(pair[0]);shards=int(pair[1])
			if shards<1 or shards>60 or shard<0 or shard>=shards:
				printerr("Invalid Atelier model shard")
				quit(2);return
		else:
			printerr("Use warmup, contract, or models INDEX/COUNT")
			quit(2);return
	# The previous single-process gate contained three independent scopes:
	# shader coverage, each model's full wardrobe/motion checks, and cross-model
	# interaction/save tests. Production runs them once each, with one bounded
	# model ID per shard. The old no-argument and shorthand behavior is retained.
	var roster:=Atelier.get_presets().map(func(row):return row.id)
	var expected_roster:=[]
	for i in 60:expected_roster.append("atelier_%02d"%(i+1))
	ok(roster==expected_roster,"all sixty exact Collector IDs")
	if scope in ["all","legacy_shard","warmup"]:
		check_warmup()
	if scope=="warmup":
		var paths:=Atelier.get_presets().map(func(row):return Atelier.path_for(row.id))+Atelier.warm_paths()
		ok(paths.size()>60,"all shared shader inputs retained")
		print("ATELIER_WARMUP_RESULT checks=%d paths=%d failed=%d"%[checks,paths.size(),failed])
		quit(1 if failed else 0);return
	var game:Node=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	var room:Node3D=game.room
	var stride:=[INF,-INF]
	var wardrobe_before:Dictionary=game.wardrobe.get_state()
	var expected:=[]
	if scope!="contract":
		for i in 60:
			var index:=i+1 if historical_modulo else i
			if index%shards==shard:expected.append("atelier_%02d"%(i+1))
	var visited:=[]
	var completed:=0
	for row:Dictionary in Atelier.INDEX.data:
		var id:String=row.id
		if not id in expected:continue
		var failed_before_model:=failed
		visited.append(id)
		await pick(game,id)
		var actor:Atelier=room.get_atelier()
		if actor==null or actor.entry.id!=id:
			ok(false,id+" load")
			print("ATELIER_MODEL id=%s passed=false"%id)
			continue
		check_feet(actor)
		if id=="atelier_21":ok(Atelier.fit(actor.find_child("Body",true,false)).is_equal_approx(Atelier.SEWN_ON),"belts are sewn on this body")
		if id=="atelier_21":
				check_designs(game,actor)
				check_layers(game,actor)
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
			var pieces:Array=Atelier.SHARED[spot].keys()
			# Patches share one set, so each model tries a different one per place.
			if Atelier.Designs.PLACES.has(spot):pieces=[pieces[(int(id.right(2))+Atelier.Designs.PATCHES.find(spot)*2)%pieces.size()]]
			for piece in pieces:
				game._wardrobe_choice(spot,piece)
				if Atelier.Designs.TUNE.has(spot):
					ok(actor.get_wardrobe_state().choices[spot]==piece,id+" tunes "+spot)
					continue
				var worn:Dictionary=actor._shared.get(spot,{"nodes":[]})
				ok((spot in ["shared_skin","shared_print"] or not worn.nodes.is_empty()) and worn.nodes.all(func(n):return n.is_inside_tree() and n.get_child_count()>0) and actor.get_wardrobe_state().choices[spot]==piece,id+" wears "+piece)
		var bone:Node=actor.find_child("Back",true,false)
		for list in actor._slots.values():
			for mesh in list:
				if mesh.visible and (bone.is_ancestor_of(mesh) or mesh.get_parent().name in ["Body","Arm_L","Leg_R","Foot_L"]):ok(false,id+" own piece still shows under a borrowed one")
		check_shared_dyes(game,actor)
		for spot in Atelier.Designs.PLACES:
			var place:Array=Atelier.Designs.PLACES[spot]
			ok(not actor._shared[spot].nodes[0].position.is_equal_approx(place[2]+place[3]*.85),id+" "+spot+" lies on cloth")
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
			for i in 6:room._process(.1)
			ok(actor._clip==emote.id and (actor.Moves.EMOTES.has(emote.id) or actor._player.assigned_animation==emote.id),id+" plays "+emote.id)
		room.stop_emote()
		for i in 5:room._process(.1)
		ok(actor._player.assigned_animation=="idle",id+" idles")
		check_moves(actor,id in ["atelier_01","atelier_15","atelier_21","atelier_60"])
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
		var passed:=failed==failed_before_model
		if passed:completed+=1
		print("ATELIER_MODEL id=%s passed=%s"%[id,str(passed).to_lower()])
	if scope!="contract":
		print("foot z range ",stride)
		ok(visited==expected and completed==expected.size() and not expected.is_empty(),"complete exact requested Atelier model sweep")
		if scope=="models":
			print("ATELIER_MODELS_RESULT checks=%d failed=%d completed=%d requested=%d shard=%d/%d"%[checks,failed,completed,expected.size(),shard,shards])
			quit(1 if failed else 0);return
	else:
		# The full historical loop ended on model 60 with its default outfit.
		# Start the independent cross-model contract from that same real model.
		await pick(game,"atelier_60")
		ok(room.get_atelier()!=null and room.get_atelier().entry.id=="atelier_60","cross-model contract starts on original final Collector")
		if failed:
			quit(1);return

	ok(not Collection.is_valid_state({"model":"atelier_99"}),"unknown model")
	ok(not Collection.is_valid_state({"model":"atelier_01","removed":["nope"]}),"unknown slot")
	for bad in [[],{"nope":"witch"},{"shared_hat":"nope"},{"shared_hat":["witch"]}]:ok(not Collection.is_valid_state({"model":"atelier_01","shared":bad}),"bad shared piece")
	ok(not Collection.is_valid_state({"model":"atelier_01","dyes":{Atelier.INDEX.data[0].dyes[0][0]:"#12345G"}}),"bad dye")
	for bad in ["shared_hat/witch/nope","shared_hat/nope/x","hold_left/tea/nope","hold_left/tea","/","//"]:ok(not Collection.is_valid_state({"model":"atelier_01","dyes":{bad:"#123456"}}),"bad shared dye "+bad)
	# Paws: empty by default, kept through walks, put away for a busy move, back after.
	ok(room.get_atelier()._shared.is_empty(),"paws start empty")
	game._wardrobe_choice("hold_right","wand")
	game._wardrobe_choice("hold_left","basket")
	var held:Dictionary=room.get_atelier()._shared
	for i in 5:room._process(.1)
	ok(held.hold_right.nodes[0].visible and held.hold_left.nodes[0].position.distance_to(room.get_atelier()._moves.paw("L"))<.13,"holds both")
	room.play_emote("sip_tea")
	for i in 12:room._process(.1)
	ok(not held.hold_right.nodes[0].visible and room.get_atelier()._prop.visible,"sips from the cup instead")
	room.play_emote("offer_flower")
	for i in 12:room._process(.1)
	ok(room.get_atelier()._prop.visible,"next emote brings its own thing")
	room.stop_emote()
	for i in 5:room._process(.1)
	ok(held.hold_right.nodes[0].visible and held.hold_left.nodes[0].visible and room.get_atelier()._prop==null,"takes them up again")
	game._wardrobe_choice("hold_right","original")
	game._wardrobe_choice("hold_left","original")
	# Idle and mood are kept between standing models and survive a save.
	ok(room.get_idle_options().size()==26 and room.get_mood_options().size()==9 and room.get_emote_options().size()>=45,"menus are full")
	ok(room.set_character_idle("reading") and room.set_character_mood("happy"),"new idle and mood")
	for i in 3:room._process(.1)
	ok(room.get_atelier()._clip=="idle_reading" and room.get_atelier()._mood=="happy","idle and mood show")
	await pick(game,"atelier_59")
	ok(room.get_character_performance().idle=="reading","idle stays with the next model")
	var kept:Dictionary=game.world_save._validated(game._capture_state())
	ok(kept.get("idle")=="reading" and kept.get("mood")=="happy","idle and mood are saved")
	room.set_reduced_motion(true)
	for i in 3:room._process(.1)
	var pose:Transform3D=room.get_atelier()._moves.nodes.Head.global_transform
	for i in 9:room._process(.1)
	ok(room.get_atelier()._moves.nodes.Head.global_transform.is_equal_approx(pose),"reduced motion holds one pose")
	room.set_reduced_motion(false)
	room.set_character_idle("upright")
	room.set_character_mood("neutral")
	for i in 5:room._process(.1)
	await pick(game,"atelier_60")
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
	game._wardrobe_choice("shared_dress","kimono")
	game._wardrobe_choice("hold_right","tea")
	game._wardrobe_color("hold_right/tea/cup","#ABCDEF")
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
	ok(room.get_atelier()._shared.keys()==["shared_hat","shared_dress","hold_right"],"world reopens with borrowed pieces on")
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
	if scope=="contract":print("ATELIER_CONTRACT_RESULT checks=%d failed=%d"%[checks,failed])
	else:print("ATELIER_RESULT checks=%d failed=%d"%[checks,failed])
	quit(1 if failed else 0)
