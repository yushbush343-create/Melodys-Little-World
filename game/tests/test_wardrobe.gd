extends SceneTree
const Room=preload("res://scene/room.gd")
const Wardrobe=preload("res://scene/wardrobe.gd")
const Collection=preload("res://scene/character_collection.gd")
const Accessories=preload("res://scene/wardrobe_accessories.gd")
const Motion=preload("res://scene/character_motion.gd")
var checks:=0
var failed:=0
var _wardrobe:Node3D
var source:Dictionary={}
var base_triangles:=0
var wearable_max:=0
var max_all:=0
var slots_tested:=0
var clothes_count:=0
var old_wearable_max:=0
var old_dresses:=0
var expansion_count:=0
const LEGACY_DRESSES:=["berry_market_apron","picnic_check_dress","moonbeam_bed_jacket","tulip_tea_frock"]
const LEGACY_ACCESSORIES:=["berry_beret","flower_crown","lace_bow","star_bow","heart_pouch","blossom_satchel","petal_collar","ribbon_cape","pearl_bracelet","flower_bracelet","hood_heart","hood_star"]
var new_stats:Dictionary={}
var ensemble_frames:=0
var ensemble_switches:=0
var worst_eight_item_triangles:=0
var new_shape_fingerprints:Dictionary={}
func _initialize()->void:call_deferred("_run")
func ck(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failed+=1
		printerr("WARDROBE FAIL: ",label," / ",_wardrobe.last_error if _wardrobe else "")
func geometry(node:Node3D)->Dictionary:
	var result={"triangles":0,"bad":0,"reversed":0,"degenerate":0,"nodes":0}
	for m in node.find_children("*","MeshInstance3D",true,false):
		if not m.mesh:continue
		result.nodes+=1
		for s in m.mesh.get_surface_count():
			var a:Array=m.mesh.surface_get_arrays(s)
			var vs:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
			var ns:PackedVector3Array=a[Mesh.ARRAY_NORMAL]
			var ids:PackedInt32Array=a[Mesh.ARRAY_INDEX]
			if ns.size()!=vs.size() or ids.size()%3!=0:
				result.bad+=1;continue
			for i in range(vs.size()):
				if not vs[i].is_finite() or not ns[i].is_finite() or absf(ns[i].length()-1)>.015:result.bad+=1
			result.triangles+=int(ids.size()/3.0)
			for i in range(0,ids.size(),3):
				var ai:=ids[i];var bi:=ids[i+1];var ci:=ids[i+2]
				if mini(ai,mini(bi,ci))<0 or maxi(ai,maxi(bi,ci))>=vs.size():
					result.bad+=1;continue
				var cross:Vector3=(vs[bi]-vs[ai]).cross(vs[ci]-vs[ai])
				if cross.length_squared()<1e-18:
					result.degenerate+=1;continue
				var n:Vector3=(ns[ai]+ns[bi]+ns[ci]).normalized()
				if cross.normalized().dot(n)>.15:result.reversed+=1
	return result
func unchanged_geometry()->bool:
	var count:=0
	for m in source:
		if not is_instance_valid(m) or m.mesh!=source[m].mesh or not m.visible:return false
		for s in m.mesh.get_surface_count():count+=int(m.mesh.surface_get_array_index_len(s)/3.0)
	return count==142214
func exact_restored()->bool:
	for m in source:
		for i in range(source[m].mats.size()):
			if m.get_active_material(i)!=source[m].mats[i]:return false
			if m.get_surface_override_material(i)!=source[m].overrides[i]:return false
	return true
func _run()->void:
	var room=Room.new()
	root.add_child(room)
	room.set_process(false)
	room.set_playing(true)
	var model:Node3D=room.get_character_model()
	for m in model.find_children("*","MeshInstance3D",true,false):
		var mats:Array=[];var overrides:Array=[]
		for s in m.mesh.get_surface_count():
			mats.append(m.get_active_material(s));overrides.append(m.get_surface_override_material(s))
			base_triangles+=int(m.mesh.surface_get_array_index_len(s)/3.0)
		source[m]={"mesh":m.mesh,"mats":mats,"overrides":overrides}
	ck(source.size()==119 and base_triangles==142214,"exact original full-detail source mesh count")
	_wardrobe=Wardrobe.new()
	room.add_child(_wardrobe)
	ck(_wardrobe.setup(room),"wardrobe setup on actual original character anchors")
	ck(_wardrobe.get_state()=={},"empty means original appearance")
	ck(exact_restored() and unchanged_geometry(),"setup does not mutate source surfaces")
	ck(_wardrobe.get_options().size()==8 and _wardrobe.get_color_parts().size()==35,"eight slots retain all 33 earlier color roles plus two dress dyes")
	var refs_count:=0
	for role in _wardrobe._parts:
		refs_count+=_wardrobe._parts[role].size()
	ck(_wardrobe._parts.size()==17 and refs_count==117,"all intended original surfaces catalogued; glints remain original")
	ck(Wardrobe.is_valid_state({}) and Wardrobe.canonical_state({"colors":{},"choices":{}})=={},"sparse canonical default")
	ck(Wardrobe.canonical_state({"colors":{"hood":"#a3c4d5"}})=={"colors":{"hood":"#A3C4D5"}},"canonical hex")
	for invalid in [null,[],{"extra":true},{"choices":{"hat":"unknown"}},{"choices":{"hat":"original"}},{"colors":{"hood":"red"}},{"colors":{"hood":"#00000000"}},{"colors":{"hood":"#GGGGGG"}},{"colors":{"foreign":"#123456"}},{"colors":{"hood":123}}]:
		ck(not Wardrobe.is_valid_state(invalid),"invalid wardrobe input rejected "+str(invalid))
	# Verify each color part actually changes its mapped surface override and
	# no source resource or unrelated role changes; reset restores references.
	for part in _wardrobe.get_color_parts():
		var id:String=part.id
		ck(_wardrobe.set_color(id,"#39A57F"),"recolor individual role "+id)
		ck(_wardrobe.get_state().colors[id]=="#39A57F","stored chosen color "+id)
		if id in _wardrobe._parts:
			var refs:Array=_wardrobe._parts[id]
			var primary:Dictionary=refs[0]
			var mat:BaseMaterial3D=primary.node.get_active_material(primary.surface)
			ck(mat!=primary.material and mat.albedo_color.is_equal_approx(Color("#39A57F")),"actual duplicate selected material "+id)
			var role_ok:=true
			for role in _wardrobe._parts:
				for ref in _wardrobe._parts[role]:
					if role==id:
						role_ok=role_ok and ref.node.get_active_material(ref.surface)!=ref.material
						role_ok=role_ok and ref.material.albedo_color.is_equal_approx(ref.base_color)
					else:role_ok=role_ok and ref.node.get_active_material(ref.surface)==ref.material
			ck(role_ok,"selected role alone recolors; immutable base resources "+id)
		ck(_wardrobe.set_color(id,""),"reset original color "+id)
		ck(exact_restored(),"exact base materials restored "+id)
	ck(_wardrobe.get_state()=={},"reset removes sparse color keys")
	var all:Dictionary={}
	var largest_choices:Dictionary={}
	var largest_per_slot:Dictionary={}
	for option in _wardrobe.get_options():
		var slot:String=option.slot
		for choice in option.choices:
			var id:String=choice.id
			if id=="original":continue
			ck(_wardrobe.set_choice(slot,id),"equip "+slot+"/"+id)
			slots_tested+=1
			var legacy:=id in LEGACY_DRESSES or id in LEGACY_ACCESSORIES
			if not legacy:expansion_count+=1
			var anchor:Node3D=room.get_wardrobe_anchor("hat" if slot=="sticker" else slot)
			var worn:=anchor.get_node_or_null("Equipped_"+slot)
			ck(worn!=null and worn.get_meta("wardrobe_choice")==id,"stable accessory under real pivot "+id)
			if worn:
				var stats:=geometry(worn)
				ck(stats.triangles>0 and stats.triangles<(12000 if slot=="dress" else 3500) and stats.nodes==1,"one bounded real geometry batch "+id+" "+str(stats))
				ck(stats.bad==0 and stats.reversed==0 and stats.degenerate==0,"valid clock-wise normals "+id+" "+str(stats))
				wearable_max=maxi(wearable_max,stats.triangles)
				if stats.triangles>largest_per_slot.get(slot,0):
					largest_per_slot[slot]=stats.triangles
					largest_choices[slot]=id
				if slot=="dress":
					clothes_count+=1
					if legacy:old_dresses+=1
					ck(anchor.get_parent().name=="Body","garment is anchored to the actual torso "+id)
					var surface:MeshInstance3D=worn.get_node("WearableSurface")
					var bb:=surface.mesh.get_aabb()
					ck(bb.size.x>1.35 and bb.size.y>.35 and bb.size.z>.96,"front/side/back full torso coverage "+id+" "+str(bb))
					var verts:PackedVector3Array=surface.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
					var no_floor_or_face:=true
					var outside_left:=0;var outside_right:=0
					for v in verts:
						if v.y<.11 and v.z>-.26:
							if v.x<-.885:outside_left+=1
							if v.x>.885:outside_right+=1
						if v.y<-.54 or v.y>.48 or v.z>.685 or (v.z>.642 and (absf(v.x)<.33 or v.y<-.005)):no_floor_or_face=false;break
					ck(no_floor_or_face,"cloth stays above floor and behind nose of held berry "+id)
					ck(outside_left>=12 and outside_right>=12,"front-view silhouette clears both original sitting paws "+id)
					var snapshot_one:Dictionary=_wardrobe.get_state()
					ck(Wardrobe.canonical_state(JSON.parse_string(JSON.stringify(snapshot_one)))==snapshot_one,"individual garment ID roundtrips "+id)
				elif legacy:old_wearable_max=maxi(old_wearable_max,stats.triangles)
				if not legacy:
					var mesh:Mesh=worn.get_node("WearableSurface").mesh
					var arr:=mesh.surface_get_arrays(0)
					var key:=slot+"/"+id
					var new_fp:int=hash(arr[Mesh.ARRAY_VERTEX])
					ck(not new_shape_fingerprints.values().has(new_fp),"new choice has distinct actual geometry "+key)
					new_shape_fingerprints[key]=new_fp
					var old_vertex:PackedVector3Array=arr[Mesh.ARRAY_VERTEX]
					var old_color:PackedColorArray=arr[Mesh.ARRAY_COLOR]
					new_stats[key]=stats.triangles
					ck(_wardrobe.set_color(slot+"_primary","#669C85"),"new adornment independently recolored "+key)
					var painted:Node3D=anchor.get_node("Equipped_"+slot)
					var recolored:Array=painted.get_node("WearableSurface").mesh.surface_get_arrays(0)
					ck(recolored[Mesh.ARRAY_VERTEX]==old_vertex and recolored[Mesh.ARRAY_COLOR]!=old_color,"new choice dye changes color not silhouette "+key)
					ck(_wardrobe.set_color(slot+"_trim","#F7DA84"),"new adornment trim recolor "+key)
					painted=anchor.get_node("Equipped_"+slot)
					var retrimmed:Array=painted.get_node("WearableSurface").mesh.surface_get_arrays(0)
					ck(retrimmed[Mesh.ARRAY_VERTEX]==old_vertex and retrimmed[Mesh.ARRAY_COLOR]!=recolored[Mesh.ARRAY_COLOR],"new choice trim independent "+key)
					ck(_wardrobe.set_color(slot+"_primary","") and _wardrobe.set_color(slot+"_trim",""),"restore new apparel default "+key)
					worn=anchor.get_node("Equipped_"+slot)
				var before:Transform3D=worn.global_transform
				# Strong actual neck/head/cuff motion. Hat, bow, bag and wrist
				# items must retain their authored anchor-local pose.
				room.pet()
				for frame in 33:room._process(1.0/60.0)
				ck(worn.get_parent()==anchor and worn.transform.is_equal_approx(Transform3D.IDENTITY),"local accessory follows parent "+id)
				ck(not worn.global_transform.is_equal_approx(before),"wearable moves on actual animated pivot "+id)
				for frame in 90:room._process(1.0/60.0)
			ck(unchanged_geometry(),"equipping preserves all 142214 triangles "+id)
			ck(_wardrobe.set_choice(slot,"original"),"remove detachable item "+id)
			ck(anchor.get_node_or_null("Equipped_"+slot)==null,"original restored, wearable detached "+id)
		all[slot]=option.choices[1].id
	ck(_wardrobe.set_state({"choices":all}),"all eight accessory slots equip together")
	var first:Node3D=room.get_wardrobe_anchor("hat").get_node("Equipped_hat")
	var first_mesh:Mesh=first.get_node("WearableSurface").mesh
	var first_colors:PackedColorArray=first_mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	ck(_wardrobe.set_color("outfit_primary","#5C90D9"),"new outfit primary")
	var edited:Node3D=room.get_wardrobe_anchor("hat").get_node("Equipped_hat")
	var edited_mesh:Mesh=edited.get_node("WearableSurface").mesh
	ck(edited_mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]==first_mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] and edited_mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]!=first_colors,"outfit color changes material palette not wearable topology")
	ck(exact_restored(),"new outfit color leaves original character materials")
	ck(_wardrobe.set_color("outfit_trim","#A1EA89"),"independent new outfit trim")
	var inherited_primary:=""
	var inherited_trim:=""
	for entry in _wardrobe.get_color_parts():
		if entry.id=="hat_primary":inherited_primary=entry.default
		elif entry.id=="hat_trim":inherited_trim=entry.default
	ck(inherited_primary=="#5C90D9" and inherited_trim=="#A1EA89","slot swatch defaults show inherited shared colors")
	var bow_anchor:Node3D=room.get_wardrobe_anchor("bow")
	var bow_node:Node3D=bow_anchor.get_node("Equipped_bow")
	var bow_mesh:Mesh=bow_node.get_node("WearableSurface").mesh
	var bow_colors:PackedColorArray=bow_mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	var hat_node:Node3D=room.get_wardrobe_anchor("hat").get_node("Equipped_hat")
	var hat_mesh:Mesh=hat_node.get_node("WearableSurface").mesh
	ck(_wardrobe.set_color("hat_primary","#FF684F"),"independent headwear primary")
	var new_hat:Node3D=room.get_wardrobe_anchor("hat").get_node("Equipped_hat")
	var new_hat_mesh:Mesh=new_hat.get_node("WearableSurface").mesh
	ck(new_hat_mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]!=hat_mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR] and new_hat_mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]==hat_mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX],"hat colour independent of geometry")
	ck(bow_anchor.get_node("Equipped_bow")==bow_node and bow_mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]==bow_colors,"hat recolor leaves bow node/resource/colors untouched")
	ck(_wardrobe.set_color("hat_trim","#8E83B5"),"independent headwear trim")
	var final_hat:Node3D=room.get_wardrobe_anchor("hat").get_node("Equipped_hat")
	ck(_wardrobe.set_color("outfit_primary","#38B5D9") and room.get_wardrobe_anchor("hat").get_node("Equipped_hat")==final_hat,"slot-specific colors win over shared default")
	ck(_wardrobe.set_color("hat_primary",""),"reset independent hat color")
	var inherited_after_reset:=""
	for entry in _wardrobe.get_color_parts():
		if entry.id=="hat_primary":inherited_after_reset=entry.default
	ck(not _wardrobe.get_state().colors.has("hat_primary") and inherited_after_reset=="#38B5D9","slot reset restores current inherited shared color")
	ck(_wardrobe.set_color("sticker_primary","#DFA2F6"),"hood patch independently colored")
	ck(room.get_wardrobe_anchor("hat").get_node("Equipped_sticker").get_meta("wardrobe_choice")=="hood_heart","hood appliqué state remains real")
	var dress_anchor:Node3D=room.get_wardrobe_anchor("dress")
	var initial:MeshInstance3D=dress_anchor.get_node("Equipped_dress/WearableSurface")
	var old_arr:Array=initial.mesh.surface_get_arrays(0)
	var colors_before:PackedColorArray=old_arr[Mesh.ARRAY_COLOR]
	var verts_before:PackedVector3Array=old_arr[Mesh.ARRAY_VERTEX]
	var bow_before:Node3D=room.get_wardrobe_anchor("bow").get_node("Equipped_bow")
	ck(_wardrobe.set_color("dress_primary","#197AAE"),"independent full outfit cloth")
	var now:Array=dress_anchor.get_node("Equipped_dress/WearableSurface").mesh.surface_get_arrays(0)
	ck(now[Mesh.ARRAY_COLOR]!=colors_before and now[Mesh.ARRAY_VERTEX]==verts_before,"garment color leaves topology unchanged")
	ck(_wardrobe.set_color("dress_trim","#FFD517"),"independent full outfit binding")
	var final_arr:Array=dress_anchor.get_node("Equipped_dress/WearableSurface").mesh.surface_get_arrays(0)
	ck(now[Mesh.ARRAY_COLOR]!=final_arr[Mesh.ARRAY_COLOR] and now[Mesh.ARRAY_VERTEX]==final_arr[Mesh.ARRAY_VERTEX],"garment trim independently coloured")
	ck(bow_before==room.get_wardrobe_anchor("bow").get_node("Equipped_bow") and exact_restored(),"garment colours leave hero and other slots untouched")
	ck(not Wardrobe.is_valid_state({"choices":{"neck":"tulip_tea_frock"}}) and not Wardrobe.is_valid_state({"choices":{"dress":"petal_collar"}}),"garment and collar choices cannot cross slots")
	var snapshot:Dictionary=_wardrobe.get_state()
	var parsed:Variant=JSON.parse_string(JSON.stringify(snapshot,"",true,true))
	ck(_wardrobe.set_state(parsed) and _wardrobe.get_state()==snapshot,"JSON roundtrip wardrobe state")
	ck(not _wardrobe.set_state({"choices":{"hat":"unknown"}}) and _wardrobe.get_state()==snapshot,"invalid state transaction preserves outfit")
	for option in _wardrobe.get_options():
		var worn:Node3D=room.get_wardrobe_anchor("hat" if option.slot=="sticker" else option.slot).get_node("Equipped_"+option.slot)
		max_all+=geometry(worn).triangles
	ck(unchanged_geometry(),"combined outfit does not replace any original geometry")
	ck(_wardrobe.set_state({}) and exact_restored() and unchanged_geometry(),"full reset restores exact look")
	ck(_wardrobe.get_state()=={},"all sparse keys gone")
	ck(_wardrobe.set_state({"choices":largest_choices}),"equip largest geometry choice in every one of eight slots")
	for slot in largest_choices:
		var anchor:Node3D=room.get_wardrobe_anchor("hat" if slot=="sticker" else slot)
		worst_eight_item_triangles+=geometry(anchor.get_node("Equipped_"+slot)).triangles
	ck(worst_eight_item_triangles==largest_per_slot.values().reduce(func(a,b):return a+b,0) and worst_eight_item_triangles==26570,"combined eight-slot maximum preserves actual QA2.1 ceiling of 26570 triangles")
	ck(unchanged_geometry(),"largest wardrobe ensemble does not reduce original hero")
	ck(_wardrobe.set_state({}),"detach largest complete wardrobe")
	# Ten real shape designs, their curated wardrobe ensembles and actual
	# animation. Repeat selection and wait for queued removals; graph count
	# must match the chosen slots throughout, not accumulate invisible items.
	var emotes:=["wave","twirl","hop","sleepy_yawn","clap","sip_tea","read_letter","berry_bite","hug_teddy","play_ball"]
	var presets:=Collection.get_presets()
	room.set_character_studio(true)
	for round_id in 3:
		for i in presets.size():
			var profile:Dictionary=presets[i]
			var id:String=profile.id
			ck(room.set_character_design({"model":id}),"select real model profile "+id)
			ck(_wardrobe.set_state({"choices":profile.outfit,"colors":profile.colors}),"select curated real wardrobe "+id)
			ensemble_switches+=1
			await process_frame
			var equipped:=model.find_children("Equipped_*","Node3D",true,false)
			ck(equipped.size()==profile.outfit.size(),"one live wearable per chosen slot "+id)
			ck(Accessories._cache.size()<=32,"immutable template cache stays bounded")
			var source_count:=0
			for m in source:
				if not is_instance_valid(m):continue
				for j in m.mesh.get_surface_count():source_count+=int(m.mesh.surface_get_array_index_len(j)/3.0)
			ck(source_count==142214,"every profile preserves full hero triangle count "+id)
			if round_id!=0:continue
			ck(room.play_emote(emotes[i]),"actual fitting emote "+emotes[i])
			var good:=true
			for frame in 48:
				for sub in 3:room._process(1.0/60.0)
				ensemble_frames+=1
				for slot in profile.outfit:
					var anc:Node3D=room.get_wardrobe_anchor("hat" if slot=="sticker" else slot)
					var wearing:Node3D=anc.get_node_or_null("Equipped_"+slot)
					if not is_instance_valid(wearing) or not wearing.global_transform.is_finite() or wearing.get_parent()!=anc or not wearing.transform.is_equal_approx(Transform3D.IDENTITY):
						good=false
			ck(good,"actual animated anchors retain fitted garment transforms "+id)
			room.stop_emote()
			for frame in 15:room._process(1.0/60.0)
	ck(room.set_character_design({}) and _wardrobe.set_state({}),"reset all collection and wardrobe choices")
	await process_frame
	ck(model.find_children("Equipped_*","Node3D",true,false).is_empty(),"no accumulated wearable nodes after repeated switching")
	ck(exact_restored() and unchanged_geometry(),"full source resources restored after switching all 10 profiles")
	ck(clothes_count==10 and old_dresses==4 and expansion_count==20 and slots_tested==38,"ten full outfits, including unchanged legacy four and the 20 additional choices")
	ck(old_wearable_max==2928,"legacy mesh triangle budget intact")
	print("WARDROBE_EXPANSION_COUNTS ",JSON.stringify(new_stats))
	print("WARDROBE_QA_RESULT checks=",checks," failed=",failed," base_meshes=",source.size()," base_triangles=",base_triangles," color_roles=",refs_count," choices=",slots_tested," max_item_triangles=",wearable_max," eight_item_triangles=",max_all," original_max_item_triangles=",old_wearable_max," four_outfits=",old_dresses," full_outfits=",clothes_count," expanded_choices=",expansion_count," ensemble_switches=",ensemble_switches," animated_fitting_frames=",ensemble_frames," worst_eight_item_triangles=",worst_eight_item_triangles)
	quit(0 if failed==0 else 1)
