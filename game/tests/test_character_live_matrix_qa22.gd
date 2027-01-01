extends SceneTree
## Cross-matrix independently exercises the *actual* Main scene and room
## animator, not the standalone mathematical pose generator. No render claim.
const Motion=preload("res://scene/character_motion.gd")
const Collection=preload("res://scene/character_collection.gd")
# Retained v20/v21 catalog IDs, deliberately independent of the option getters.
# A removed, substituted or silently unexercised move/outfit must fail the gate.
const EXPECTED_DESIGNS := [
	"original","pocket_petals","sugar_cloud","garden_ribbon","sleepy_sugar","bluebell_drop",
	"teacup_bunny","strawberry_kiss","moonbeam","blossom_bow",
]
const EXPECTED_OUTFITS := [
	"original","berry_market_apron","picnic_check_dress","moonbeam_bed_jacket","tulip_tea_frock","almond_bakery_pinafore",
	"ribbon_ballet_tutu","rain_garden_coat","sailor_day_dress","cloud_sleep_set","photo_booth_gown",
]
const EXPECTED_IDLES := [
	"upright","seated","sleepy","ear_twitch","look_around","paw_groom",
	"shy","daydream","toe_tap","tummy_breathe","cuddle","listening",
	"gentle_sway","weight_shift","hands_behind","shoulder_roll","heel_rock","wing_flutter",
	"crafting","frosting","watering","folding","reading","hood_adjust",
	"humming","tiptoe_peek","stretching",
]
const EXPECTED_EMOTES := [
	"wave","cheer","twirl","giggle","bow","curtsy",
	"heart_hands","shy_blush","surprised","pout","sniffle","sleepy_yawn",
	"ear_shake","curious","stretch","hop","skip","clap",
	"sip_tea","berry_bite","hug_teddy","read_letter","blow_kiss","play_ball",
	"say_cheese","snap_friend","quick_poses","model_walk","superstar","photo_proud",
	"selfie","finger_frame","ear_flip","photo_bomb","wand_swish","wand_twirl",
	"big_magic","abracadabra","tiptoe_sneak","peek_door","shrink_giggle","catch_glimmer",
	"dizzy_stars","spell_oops","thread_needle","clay_hands","yarn_tangle","paint_dab",
	"button_sort","market_call","guess_what","glue_paws","scissor_dance","proud_maker",
	"jumping_jacks","happy_feet","wiggle","spin_jump","disco","swim",
	"sneeze","zoomies","belly_laugh","victory","robot","group_hug",
	"dance","hands_on_hips","blow_bubbles","smell_flower","give_gift","stir_bowl",
	"wink","nose_boop","peekaboo","salute","ta_da","oops",
	"think","offer_flower","paper_plane","open_gift","umbrella_pop","drumroll",
	"magic_wand","confetti_pop","catch_snow","take_photo","nod_yes","shake_no",
]
var checks:=0
var failed:=0
var game:Node3D
var room:Node3D
var actor:Node3D
var model:Node3D
var source:Dictionary={}
var poses:Array[Node3D]=[]
var dress_nodes:Array[Node]=[]
func _initialize()->void:_run.call_deferred()
func ck(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failed+=1
		printerr("QA22 LIVE FAIL: ",label)
func _hero_triangles(exact_original:=false)->int:
	var count:=0
	for m:MeshInstance3D in source:
		if not is_instance_valid(m) or not m.mesh or (exact_original and source[m]!=m.mesh):return -1
		for s in m.mesh.get_surface_count():
			var n:int=m.mesh.surface_get_array_index_len(s)
			count+=int(n/3.) if n>0 else int(m.mesh.surface_get_array_len(s)/3.)
	return count
func finite_pose()->bool:
	for n in poses:
		if not is_instance_valid(n) or not n.global_transform.is_finite():return false
		var scale:=n.transform.basis.get_scale().abs()
		if not scale.is_finite() or minf(scale.x,minf(scale.y,scale.z))<.00001 or maxf(scale.x,maxf(scale.y,scale.z))>30.:return false
	for m:MeshInstance3D in dress_nodes:
		if not is_instance_valid(m) or m.mesh==null or not m.global_transform.is_finite():return false
	return true
func pose_signature()->String:
	# Quantize only measurement noise; all actual live pivot/visual transforms,
	# including held-prop local motion, contribute to the signature.
	var values:=PackedFloat32Array()
	for n in poses:
		var t:=n.transform
		for v in [t.origin,t.basis.x,t.basis.y,t.basis.z]:
			values.append(snappedf(v.x,.0001));values.append(snappedf(v.y,.0001));values.append(snappedf(v.z,.0001))
	return values.to_byte_array().hex_encode().sha256_text()
func reset_clock()->void:
	room._cancel_performance()
	room.cancel_cozy_action()
	room._clear_route()
	room._clock=0.
	room._idle_motion_time=0.
	room._idle_clock=0.
	room._lean=0.
	room._stride_phase=0.
	room._settle=0.
	room._pet_time=0.
	room._idle_weight=1.
	room._next_blink=100.
func advance(amount:float)->void:
	var remain:=amount
	while remain>0.:
		var dt:=minf(remain,.06)
		room._process(dt)
		remain-=dt
func _run()->void:
	root.size=Vector2i(1280,720)
	game=load("res://main.tscn").instantiate() as Node3D
	root.add_child(game)
	await process_frame
	room=game.get("room")
	room.set_process(false)
	room.set_playing(true)
	ck(room.get_character_performance().idle=="upright","new actual world starts in standing mode")
	var hud:Control=game.get("hud")
	var wardrobe:Node3D=game.get("wardrobe")
	model=room.get_character_model()
	actor=room.get_character()
	poses.append(model.get_parent() as Node3D)
	poses.append(model)
	for n in model.find_children("*","Node3D",true,false):poses.append(n as Node3D)
	for m in model.find_children("*","MeshInstance3D",true,false):
		source[m]=m.mesh
	var originals:=_hero_triangles(true)
	ck(source.size()==119 and originals==142214,"exact original full-detail character")
	var designs:Array=Collection.get_presets()
	var idles:Array=Motion.get_idle_options()
	var emotes:Array=Motion.get_emote_options()
	ck(designs.map(func(x):return x.id)==EXPECTED_DESIGNS,"every retained classic design ID")
	ck(idles.map(func(x):return x.id)==EXPECTED_IDLES,"all 27 retained idle IDs")
	ck(emotes.map(func(x):return x.id)==EXPECTED_EMOTES,"all 90 retained emote IDs")
	var signatures:Dictionary={}
	var matrix:=0
	var poses_sampled:=0
	var unique_idle_min:=999
	var unique_emote_min:=999
	var outfits:=[]
	for group in wardrobe.get_options():
		if group.slot=="dress":outfits=group.choices
	ck(outfits.map(func(x):return x.id)==EXPECTED_OUTFITS,"original plus all ten separate outfit IDs")
	if failed:
		printerr("QA22 LIVE catalog mismatch: refusing to count an incomplete matrix")
		quit(1)
		return
	var seen_outfits:Dictionary={}
	var look_cases:=0
	for i in EXPECTED_OUTFITS.size():
		# Preserve all ten historical design/outfit pairings in their exact order.
		# The added Photo gown gets its own full 117-action pass on original.
		var d:Dictionary=designs[i] if i<designs.size() else designs[0]
		var id:String=d.id
		dress_nodes.clear()
		hud.wardrobe_reset_requested.emit()
		room.set_character_idle("seated")
		hud.character_model_requested.emit(id)
		ck(room.get_character_performance().idle=="upright","every actual named design selects standing first "+id)
		room.set_reduced_motion(false);reset_clock();advance(1.35)
		ck(finite_pose() and room.get_pose_state()=="upright","standing pose actually active and finite "+id)
		room.set_reduced_motion(true)
		reset_clock();room.set_character_idle("seated");room._process(.01)
		ck(room.get_character_design().get("model","original")==id,"actual HUD model request "+id)
		ck(_hero_triangles()==originals and finite_pose(),"design retains source geometry and finite pivots "+id)
		var shape_sig:=pose_signature()
		if i<designs.size():
			ck(not signatures.has(shape_sig),"distinct geometric design "+id)
			signatures[shape_sig]=id
		else:
			ck(signatures.has(shape_sig) and signatures.get(shape_sig)=="original","extra Photo outfit uses the same real original geometry")
		var outfit:String=outfits[i].id
		hud.wardrobe_choice_requested.emit("dress",outfit)
		ck(wardrobe.get_state().get("choices",{}).get("dress","original")==outfit,"paired dress equips "+id+"/"+outfit)
		dress_nodes.clear()
		var worn:Node3D=wardrobe._wearables.get("dress")
		if outfit=="original":
			ck(not is_instance_valid(worn),"original has no added dress")
		else:
			ck(is_instance_valid(worn) and worn.get_parent()==wardrobe._anchors["dress"],"actual attached dress "+outfit)
			if is_instance_valid(worn):
				dress_nodes=worn.find_children("*","MeshInstance3D",true,false)
				ck(not dress_nodes.is_empty(),"actual nonempty dress geometry "+outfit)
		ck(not seen_outfits.has(outfit),"each outfit exercised exactly once "+outfit)
		seen_outfits[outfit]=true
		look_cases+=1
		room.set_reduced_motion(false)
		var unique_idles:Dictionary={}
		for idle in idles:
			var k:String=idle.id
			reset_clock()
			hud.character_idle_requested.emit(k)
			room._idle_weight=1.
			ck(room.get_character_performance().idle==k,"actual HUD idle "+id+"/"+k)
			var key:=""
			for j in 3:
				advance(.55)
				ck(finite_pose(),"finite actual idle "+id+"/"+k+"/"+str(j))
				key+=pose_signature()
				poses_sampled+=1
			unique_idles[key.sha256_text()]=k
			matrix+=1
		var unique_emotes:Dictionary={}
		room.set_character_idle("seated")
		for emote in emotes:
			var k:String=emote.id
			reset_clock()
			hud.character_emote_requested.emit(k)
			ck(room.get_character_performance().emote==k,"actual HUD emote "+id+"/"+k)
			var key:=""
			for j in 3:
				advance(Motion.duration(k)*.23)
				ck(finite_pose(),"finite actual emote "+id+"/"+k+"/"+str(j))
				key+=pose_signature()
				poses_sampled+=1
			unique_emotes[key.sha256_text()]=k
			advance(Motion.duration(k)*.4)
			ck(room.get_character_performance().emote=="","one-shot exits "+id+"/"+k)
			matrix+=1
		unique_idle_min=mini(unique_idle_min,unique_idles.size())
		unique_emote_min=mini(unique_emote_min,unique_emotes.size())
		ck(unique_idles.size()==idles.size(),"all runtime idle signatures unique "+id)
		ck(unique_emotes.size()==emotes.size(),"all runtime emote signatures unique "+id)
		ck(_hero_triangles()==originals,"exact original mesh nodes/count retained through animation matrix "+id)
	dress_nodes.clear()
	ck(look_cases==11 and seen_outfits.keys()==EXPECTED_OUTFITS and signatures.size()==10,"all ten designs and eleven exact outfit motion passes")
	ck(matrix==1287 and poses_sampled==3861 and unique_idle_min==27 and unique_emote_min==90,"all 117 motions sampled three times in every outfit")
	hud.wardrobe_reset_requested.emit()
	hud.character_model_requested.emit("original")
	ck(room.get_character_performance().idle=="upright","original look selection also restores standing default")
	room.set_reduced_motion(true);reset_clock();room.set_character_idle("seated");room._process(.01)
	ck(pose_signature()==signatures.keys()[0] and _hero_triangles(true)==originals,"original pose and mesh resource references restore after all designs/actions")
	game.queue_free()
	await process_frame
	print("QA22_LIVE_MATRIX_RESULT checks=%d failed=%d design_count=%d outfit_count=%d look_cases=%d pose_cases=%d samples=%d min_idle=%d min_emote=%d" % [checks,failed,signatures.size(),seen_outfits.size(),look_cases,matrix,poses_sampled,unique_idle_min,unique_emote_min])
	quit(1 if failed else 0)
