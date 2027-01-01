extends SceneTree
## Cross-matrix independently exercises the *actual* Main scene and room
## animator, not the standalone mathematical pose generator. No render claim.
const Motion=preload("res://scene/character_motion.gd")
const Collection=preload("res://scene/character_collection.gd")
var checks:=0
var failed:=0
var game:Node3D
var room:Node3D
var actor:Node3D
var model:Node3D
var source:Dictionary={}
var poses:Array[Node3D]=[]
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
	ck(designs.size()==10 and idles.size()>=12 and emotes.size()>=77,"ten designs and every move")
	var signatures:Dictionary={}
	var matrix:=0
	var poses_sampled:=0
	var unique_idle_min:=999
	var unique_emote_min:=999
	var outfits:=[]
	for group in wardrobe.get_options():
		if group.slot=="dress":outfits=group.choices
	ck(outfits.size()==10,"original plus nine separate outfits")
	for i in designs.size():
		var d:Dictionary=designs[i]
		var id:String=d.id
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
		ck(not signatures.has(shape_sig),"distinct geometric design "+id)
		signatures[shape_sig]=id
		if outfits.size()==10:
			hud.wardrobe_choice_requested.emit("dress",outfits[i].id)
			ck(wardrobe.get_state().get("choices",{}).get("dress","original")==outfits[i].id,"paired dress equips "+id)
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
	hud.wardrobe_reset_requested.emit()
	hud.character_model_requested.emit("original")
	ck(room.get_character_performance().idle=="upright","original look selection also restores standing default")
	room.set_reduced_motion(true);reset_clock();room.set_character_idle("seated");room._process(.01)
	ck(pose_signature()==signatures.keys()[0] and _hero_triangles(true)==originals,"original pose and mesh resource references restore after all designs/actions")
	game.queue_free()
	await process_frame
	print("QA22_LIVE_MATRIX_RESULT checks=%d failed=%d design_count=%d pose_cases=%d samples=%d min_idle=%d min_emote=%d" % [checks,failed,signatures.size(),matrix,poses_sampled,unique_idle_min,unique_emote_min])
	quit(1 if failed else 0)
