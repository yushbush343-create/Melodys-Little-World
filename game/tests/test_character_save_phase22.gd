extends SceneTree
## Actual disk and full-scene migration/rollback for the QA2.2 character studio.
const Store=preload("res://core/world_save.gd")
const Collection=preload("res://scene/character_collection.gd")
const Motion=preload("res://scene/character_motion.gd")
const Wardrobe=preload("res://scene/wardrobe.gd")
var checks:=0
var failed:=0
func _initialize()->void:_run.call_deferred()
func ck(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failed+=1
		printerr("QA22 CHARACTER SAVE FAIL: ",label)
func done()->void:
	print("QA22_CHARACTER_SAVE_RESULT checks=%d failed=%d"%[checks,failed])
	quit(0 if failed==0 else 1)
func eq(a:Variant,b:Variant)->bool:
	if a is float and b is float:return absf(a-b)<.000001
	if a is Array and b is Array:
		if a.size()!=b.size():return false
		for i in a.size():
			if not eq(a[i],b[i]):return false
		return true
	if a is Dictionary and b is Dictionary:
		if a.size()!=b.size():return false
		for k in a:
			if not b.has(k) or not eq(a[k],b[k]):return false
		return true
	return typeof(a)==typeof(b) and a==b
func payload(path:String)->Dictionary:
	var raw:Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
	assert(raw is Dictionary)
	return raw
func write(path:String,data:Dictionary)->void:
	var f:=FileAccess.open(path,FileAccess.WRITE)
	assert(f!=null and f.store_string(JSON.stringify(data,"",true,true)))
	f.close()

func design_world()->Dictionary:
	var d:=Store.default_state()
	d.template="blank";d.style="anime"
	d.character_design={"model":"pocket_petals","shapes":{"ear_length":.92,"bow_size":.9,"ear_curve":.12}}
	d.wardrobe={"choices":{"dress":"rain_garden_coat","hat":"cloud_sleep_cap","sticker":"berry_ribbon_patch"},
		"colors":{"hood":"#EEDDCC","dress_primary":"#467C46","dress_trim":"#EECCBB","hat_trim":"#ABCDEF"}}
	d.idle="look_around";d.mood="curious";d.locomotion="skip"
	d["autonomy"]={"idle":true,"movement":true}
	return d
func assert_new_shape(state:Dictionary)->void:
	var d:=design_world()
	ck(state.has("character_design") and state.character_design.model=="pocket_petals","preset ID stored explicitly")
	ck(is_equal_approx(state.character_design.shapes.get("ear_length"),.92) and is_equal_approx(state.character_design.shapes.get("bow_size"),.9) and is_equal_approx(state.character_design.shapes.get("ear_curve"),.12),"concrete user adjustments, not flattened preset choices")
	ck(state.wardrobe==d.wardrobe and state.idle=="look_around" and state.mood=="curious" and state.locomotion=="skip","new accessories, mood, idle and locomotion remain independent")
	ck(state.get("autonomy",{})=={"idle":true,"movement":true},"independent optional autonomy flags persist with emotes off")

func test_disk()->void:
	var base:=ProjectSettings.globalize_path("user://character-save-qa22-"+str(OS.get_process_id()))
	if DirAccess.dir_exists_absolute(base):
		ck(false,"isolated test directory already exists");return
	var s:=Store.new(base,base+"/absent.json")
	var id:=s.get_active_id()
	var second:=s.create_world("Independent room","blank")
	ck(not id.is_empty() and not second.is_empty(),"fresh v5 worlds initialized")
	if id.is_empty() or second.is_empty():return
	var d:=design_world()
	ck(s.save_world(id,d) and s.select_world(id),"fully customized character saved to v5")
	var result:=s.load_world(id)
	if result.is_empty():
		ck(false,"character world lost during initial write");return
	assert_new_shape(result)
	ck(eq(result,d),"all authored fields survive exact canonical roundtrip")
	ck(payload(s._base(id)).version==5 and payload(s._active_path()).version==5,"writer emits v5 envelopes")
	var reopened:=Store.new(base,base+"/absent.json")
	ck(reopened.get_active_id()==id and eq(reopened.load_world(id),d),"reopened store keeps exact preset adjustments and preferences")
	ck(not reopened.load_world(second).has("wardrobe") and not reopened.load_world(second).has("character_design"),"new independent slot untouched")
	var raw:=FileAccess.get_file_as_string(s._base(id))
	for bad in [null,0,{},[],true,"",{"name":"pocket_petals"}]:
		if bad is Dictionary and bad.is_empty():continue # canonical clear is legitimate
		var invalid:=d.duplicate(true);invalid.character_design=bad
		ck(not s.save_world(id,invalid),"invalid character shape container rejected")
	for bad in ["not_known","../model.glb","",false,{"id":"original"}]:
		var invalid:=d.duplicate(true);invalid.character_design.model=bad
		ck(not s.save_world(id,invalid),"unknown, empty or path-like model cannot enter v5")
	for bad in [null,[],false,"stretch",{"dummy":1.0},{"ear_length":"0.9"},{"ear_length":NAN},{"ear_length":INF},{"ear_length":0.0},{"ear_length":99},{"head_roundness":2.0},{"ear_curve":9.0}]:
		var invalid:=d.duplicate(true);invalid.character_design.shapes=bad
		ck(not s.save_world(id,invalid),"invalid, nonfinite or out-of-bound character adjustment rejected")
	for field in ["idle","mood","locomotion"]:
		for invalid_value in [null,{},[],false,1,"","../pose.glb","not-a-real-id"]:
			var invalid:=d.duplicate(true);invalid[field]=invalid_value
			ck(not s.save_world(id,invalid),field+" rejects unknown/type-confused value as entire save")
	for raw_autonomy in [null,[],false,true,1,"enabled",{"idle":1},{"emotes":"true"},{"movement":null},{"idle":[]},{"unknown":false},{"idle":true,"emotes":true,"movement":true,"oops":true}]:
		var invalid:=d.duplicate(true);invalid["autonomy"]=raw_autonomy
		ck(not s.save_world(id,invalid),"autonomy schema rejects malformed values and unknown keys")
	var bad:=d.duplicate(true);bad.character_design["unknown"]=true
	ck(not s.save_world(id,bad),"unexpected collection field rejected")
	bad=d.duplicate(true);bad["locomtoion"]="walk"
	ck(not s.save_world(id,bad),"misspelled or future top-level state field rejected instead of silently discarded")
	bad=d.duplicate(true);bad.wardrobe.choices.dress="not-a-real-outfit"
	ck(not s.save_world(id,bad),"bad wardrobe and valid design still rejected as unit")
	ck(FileAccess.get_file_as_string(s._base(id))==raw and eq(s.load_world(id),d),"all invalid saves preserve complete committed original bytes")
	var reset:=Store.default_state();reset.template="blank"
	reset.character_design={"model":"original","shapes":{}}
	ck(Motion.DEFAULT_IDLE=="upright","new default appearance stands upright")
	reset.idle=Motion.DEFAULT_IDLE;reset.mood=Motion.DEFAULT_MOOD;reset.locomotion=Motion.DEFAULT_LOCOMOTION
	reset.wardrobe={"choices":{},"colors":{}}
	reset["autonomy"]={"idle":false,"emotes":false,"movement":false}
	ck(s.save_world(second,reset),"explicit default character saved")
	var baseline:=s.load_world(second)
	ck(not baseline.has("character_design") and not baseline.has("idle") and not baseline.has("mood") and not baseline.has("locomotion") and not baseline.has("wardrobe") and not baseline.has("autonomy"),"sparse defaults exactly omit optional character fields")
	var expected_blank:=Store.default_state();expected_blank.template="blank"
	ck(eq(baseline,expected_blank) and eq(s.load_world(id),d),"resetting second world leaves first person's actual selected look untouched")
	# Seating is now an explicit player choice, not the absent-field default.
	var seated:=expected_blank.duplicate(true);seated["idle"]="seated"
	ck(s.save_world(second,seated) and s.load_world(second).get("idle","")=="seated","explicit sitting retained in new v5 save")
	ck(Store.new(base,base+"/absent.json").load_world(second).get("idle","")=="seated","explicit sitting survives reopening")
	var standing:=expected_blank.duplicate(true);standing["idle"]="upright"
	ck(s.save_world(second,standing) and not s.load_world(second).has("idle"),"choosing default standing removes redundant persisted idle field")
	ck(eq(s.load_world(id),d),"standing reset changes only selected slot")
	# All combinations of three independent autonomous variety opts remain
	# distinct from the explicit chosen idle/mood/locomotion preferences.
	for mask in range(8):
		var vary:=expected_blank.duplicate(true)
		var flags:Dictionary={"idle":(mask&1)!=0,"emotes":(mask&2)!=0,"movement":(mask&4)!=0}
		vary["autonomy"]=flags
		vary["idle"]="seated";vary["locomotion"]="sneak"
		var want:Dictionary={}
		for k in flags:
			if flags[k]:want[k]=true
		ck(s.save_world(second,vary),"optional independent autonomy combination "+str(mask))
		var persisted:=s.load_world(second)
		ck(persisted.get("autonomy",{})==want and persisted.get("idle","")=="seated" and persisted.get("locomotion","")=="sneak" and persisted.has("autonomy")== (not want.is_empty()),"autonomy canonical combination reopens without changing chosen pose or pace")
	ck(eq(s.load_world(id),d),"autonomy editing one slot cannot overwrite another")
	# Every advertised preset and selector choice must survive its actual
	# roundtrip, without discarding a non-default or expanding a sparse default.
	for id_model in ["original","pocket_petals","sugar_cloud","garden_ribbon","sleepy_sugar","bluebell_drop","teacup_bunny","strawberry_kiss","moonbeam","blossom_bow"]:
		var look:=expected_blank.duplicate(true);look.character_design={"model":id_model}
		ck(s.save_world(second,look),"preset "+id_model+" writes")
		var got:Dictionary=s.load_world(second)
		ck(got.get("character_design",{}).get("model","original")==id_model,"preset "+id_model+" reopens distinctly")
	# Interleave all motion choices, including sparse defaults, in one world.
	var idle_ids:=["seated","upright","sleepy","ear_twitch","look_around","paw_groom","shy","daydream","toe_tap","tummy_breathe","cuddle","listening"]
	var mood_ids:=["neutral","happy","sad","excited","curious","shy","sleepy","grumpy","calm"]
	var movement_ids:=["walk","run","sneak","skip"]
	for i in idle_ids.size():
		var motion:=expected_blank.duplicate(true);motion.idle=idle_ids[i];motion.mood=mood_ids[i%mood_ids.size()];motion.locomotion=movement_ids[i%movement_ids.size()]
		ck(s.save_world(second,motion),"every advertised motion preference writes")
		var got:=s.load_world(second)
		ck(got.get("idle","upright")==motion.idle and got.get("mood","neutral")==motion.mood and got.get("locomotion","walk")==motion.locomotion,"independent motion enum choices reopen exactly")
	# Shape endpoints survive snappedf normalization and actual JSON revalidation.
	for endpoint in [0,1]:
		var edge:=expected_blank.duplicate(true);edge.character_design={"model":"original","shapes":{}}
		for control in Collection.get_shape_controls("original"):
			edge.character_design.shapes[control.id]=control.min if endpoint==0 else control.max
		ck(s.save_world(second,edge),"all concrete shape bounds write without rounding past legal limits")
		var got:=s.load_world(second)
		ck(eq(Collection.resolved_shapes(got.get("character_design",{})),Collection.resolved_shapes(edge.character_design)),"snapped shape endpoint reload remains exact (%s %s)"%[endpoint,s.last_status])
	# Frozen legacy fixtures are intentionally explicit, not generated from the
	# expanded QA2.2 enums. New v5 names must not pass as v3 or v4.
	var envelope:=payload(s._base(id))
	for version in [2,3,4]:
		var historic:=Store.default_state();historic.template="blank"
		if version>=3:
			historic.style="toy"
			historic.wardrobe={"choices":{"hat":"berry_beret","bow":"star_bow","bag":"heart_pouch","neck":"petal_collar","wrist_left":"pearl_bracelet","wrist_right":"flower_bracelet","sticker":"hood_star"},
				"colors":{"hood":"#FFDDDD","outfit_trim":"#AABBCC","hat_primary":"#665544","sticker_trim":"#EECCBB"}}
		if version==4:
			historic.wardrobe.choices["dress"]="berry_market_apron"
			historic.wardrobe.colors["dress_trim"]="#ABCDEF"
		var legacy:=envelope.duplicate(true);legacy.version=version;legacy.state=historic
		write(s._base(id),legacy);write(s._active_path(),{"version":version,"active":id})
		var before:=FileAccess.get_file_as_string(s._base(id))
		var before_pointer:=FileAccess.get_file_as_string(s._active_path())
		var old:=Store.new(base,base+"/absent.json")
		ck(old.get_active_id()==id and eq(old.load_world(id),historic),"legacy v%d canonical state & active pointer restored exactly"%version)
		ck(FileAccess.get_file_as_string(s._base(id))==before and FileAccess.get_file_as_string(s._active_path())==before_pointer,"legacy v%d opening does not rewrite files"%version)
		for field in ["idle","mood","locomotion","character_design","autonomy"]:
			legacy.state[field]=d[field];write(s._base(id),legacy)
			ck(s._inspect(s._base(id),id).status=="invalid","old v%d envelope rejects new %s field"%[version,field])
			legacy.state[field]={"idle":"upright","mood":"neutral","locomotion":"walk","character_design":{},"autonomy":{}}[field]
			write(s._base(id),legacy)
			ck(s._inspect(s._base(id),id).status=="invalid","old v%d rejects even default %s key"%[version,field])
			legacy.state.erase(field)
		if version>=3:
			legacy.state.wardrobe.choices.hat="cloud_sleep_cap";write(s._base(id),legacy)
			ck(s._inspect(s._base(id),id).status=="invalid","old v%d rejects newly added choice in existing hat slot"%version)
			legacy.state.wardrobe.choices.hat="berry_beret"
		if version==3:
			legacy.state.wardrobe.choices.dress="berry_market_apron";write(s._base(id),legacy)
			ck(s._inspect(s._base(id),id).status=="invalid","v3 still rejects v4 garment choices")
			legacy.state.wardrobe.choices.erase("dress")
		write(s._base(id),legacy)
		var changed:=old.save_world(id,historic)
		ck(changed and payload(s._base(id)).version==5,"legacy v%d next save upgrades envelope without changing state (%s)"%[version,old.last_status])
		ck(eq(old.load_world(id),historic),"upgraded v%d exact state retained"%version)
	# Actual backup recovery for structurally invalid new preference, including
	# preservation when the previous primary is replaced with a corrupt file.
	ck(s.save_world(id,d),"seed complete decoration/preferences prior revision")
	var newer:=d.duplicate(true);newer.idle="daydream"
	ck(s.save_world(id,newer),"write newer revision")
	var corrupt:=payload(s._base(id));corrupt.state.character_design.shapes.ear_length=100
	write(s._base(id),corrupt)
	ck(eq(s.load_world(id),d) and s.last_status=="recovered_backup","invalid on-disk character geometry preference falls back to exact prior v5 backup")
	corrupt.state.character_design=d.character_design;corrupt.state.mood="nonexistent"
	write(s._base(id),corrupt)
	ck(eq(s.load_world(id),d) and s.last_status=="recovered_backup","invalid mood falls back atomically as complete world")
	corrupt.version=6;write(s._base(id),corrupt)
	var future:=FileAccess.get_file_as_string(s._base(id))
	ck(s.load_world(id).is_empty() and s.last_status=="unsupported_version" and not s.save_world(id,d) and not s.rename_world(id,"No overwrite"),"schema v6 refuses read, save, rename even with valid backup")
	ck(FileAccess.get_file_as_string(s._base(id))==future,"unsupported future payload byte-identical (not downgraded)")

func test_named_presets(game:Node,desired:Dictionary)->void:
	var hud:Control=game.hud
	var initial_dirty:bool=game._dirty
	# Error injection: a valid named outfit requires a live garment anchor.
	# Null only the registry entry (not the actual node or its transforms) and
	# restore it immediately, so failure cannot be masked by a geometry deletion.
	var anchor:Node3D=game.wardrobe._anchors["dress"]
	game.wardrobe._anchors["dress"]=null
	hud.emit_signal("character_model_requested","moonbeam")
	ck(eq(game._capture_state(),desired) and game._dirty==initial_dirty,"failed coordinated outfit does not commit new shape, wardrobe or dirty flag")
	game.wardrobe._anchors["dress"]=anchor
	for id in ["nonexistent","../model"]:
		hud.emit_signal("character_model_requested",id)
		ck(eq(game._capture_state(),desired),"invalid named appearance leaves the exact old state")
	for key in ["character_design","idle","mood","locomotion","wardrobe","autonomy"]:
		for raw in [null,42,[]]:
			var malformed:=desired.duplicate(true);malformed[key]=raw
			ck(not game._apply_world_data(malformed) and eq(game._capture_state(),desired),"runtime rejects type-confused "+key+" before any live mutation")
	# Named looks deliberately apply their coordinated ensemble; the user's
	# independent skin and wardrobe-part dyes are not silently lost.
	hud.emit_signal("wardrobe_color_requested","face","#ECDDCC")
	for preset in Collection.get_presets():
		var id:String=preset.id
		hud.emit_signal("character_model_requested",id)
		var model:Dictionary=game.room.get_character_design()
		var outfit:Dictionary=game.wardrobe.get_state()
		ck(model.get("model","original")==id and outfit.get("choices",{})==preset.outfit,"actual coordinated named look "+id+" is complete")
		ck(outfit.get("colors",{}).get("face")=="#ECDDCC" and outfit.get("colors",{}).get("dress_primary")=="#467C46","named look keeps independent body and garment-specific dye")
		for key in preset.colors:
			ck(outfit.get("colors",{}).get(key)==preset.colors[key],id+" applies actual coordinated dye "+key)
	# Direct shape customization never resubmits the wardrobe ensemble or dyes.
	var previous_look:Dictionary=game.wardrobe.get_state()
	hud.emit_signal("character_shape_requested","ear_length",.89)
	ck(is_equal_approx(game.room.get_character_design().shapes.ear_length,.89) and game.wardrobe.get_state()==previous_look,"shape control independent from selected ensemble and custom dyes")
	var customized:Dictionary=game._capture_state()
	hud.emit_signal("character_shape_requested","ear_length",5.0)
	hud.emit_signal("character_shape_requested","not-a-shape",.89)
	ck(eq(game._capture_state(),customized),"invalid shape controls never change saved design or dyes")
	hud.emit_signal("character_idle_requested","invalid")
	hud.emit_signal("character_locomotion_requested","invalid")
	hud.emit_signal("character_mood_requested","invalid")
	ck(eq(game._capture_state(),customized),"invalid performance selectors change no persisted state")
	# If the active world's pending edits cannot be written, do not display a
	# different room and make those unsaved edits look as if they were committed.
	var old_id:String=game.world_save.get_active_id()
	var target:String=game.world_save.create_world("Other stale world","blank")
	var temp:String=game.world_save._base(old_id)+".tmp"
	ck(game._dirty and DirAccess.make_dir_absolute(temp)==OK,"fixture blocks dirty-world temp publication")
	ck(not game._switch_world(target) and game.world_save.get_active_id()==old_id and game._dirty and eq(game._capture_state(),customized),"failed outgoing save retains unsaved edited live character")
	ck(DirAccess.remove_absolute(temp)==OK,"remove only injected empty test staging directory")
	ck(game._switch_world(target) and eq(game.world_save.load_world(old_id),customized),"successful next switch first saves all pending shape/dye changes")
	ck(game._switch_world(old_id) and eq(game._capture_state(),customized),"saved dirty outgoing design reopens exactly")
	# One-shot actions are deliberately not durable world preferences. They
	# must not resurrect a mid-emote prop or jump in an unrelated loaded room.
	ck(game.room.play_emote("sip_tea") and game.room.get_character_performance().emote=="sip_tea","actual one-shot action begins")
	ck(eq(game._capture_state(),customized) and game._save_room(false) and eq(game.world_save.load_world(old_id),customized),"in-progress emote never appears in durable world snapshot")
	ck(game._switch_world(target) and game.room.get_character_performance().emote=="" and not game.room.get_character_performance().jumping,"world reset clears transient animation state")
	ck(game._switch_world(old_id) and eq(game._capture_state(),customized) and game.room.get_character_performance().emote=="","reloaded appearance does not restart one-shot emote")
	ck(game._apply_world_data(desired) and game.world_save.save_world(old_id,desired),"restore original full-runtime fixture for later relaunch checks")

func test_runtime()->void:
	# Source and exact PCK harness both instantiate the real Main scene.
	# Start with an actual QA2.1 v4 active slot, whose absent idle must now
	# resolve standing without rewriting the legacy file upon opening.
	var prior_store:=Store.new()
	var prior_id:=prior_store.get_active_id()
	var prior:=payload(prior_store._base(prior_id));prior.version=4
	write(prior_store._base(prior_id),prior);write(prior_store._active_path(),{"version":4,"active":prior_id})
	var historical_bytes:=FileAccess.get_file_as_string(prior_store._base(prior_id))
	var game:Node=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	var store:RefCounted=game.world_save
	var current_id:String=store.get_active_id()
	ck(current_id==prior_id and game.room.get_character_performance().idle=="upright","real previous v4 active room opens in standing default")
	ck(not game._capture_state().has("idle") and FileAccess.get_file_as_string(store._base(current_id))==historical_bytes,"old active room remains unchanged and sparse until player saves")
	var desired:=design_world()
	var b:String=store.create_world("Character design fixture","blank")
	ck(store.save_world(b,desired) and game._switch_world(b),"real Main switches into saved preset + outfit + mood/idle/locomotion")
	ck(eq(game._capture_state(),desired),"actual runtime capture includes every persisted character field exactly")
	# Actual randomly chosen activity is transient, independent from saved
	# preference IDs and permissions. Use the real scheduler at an expired
	# timer, not a fabricated persistent-state assignment.
	game.room._tick_autonomy(10.0,false)
	var performance:Dictionary=game.room.get_character_performance()
	ck(performance.active_idle!=desired.idle and performance.idle==desired.idle and eq(game._capture_state(),desired),"actual random idle differs without rewriting the chosen idle")
	game.room._idle_clock=100.0
	game.room._process(.01)
	performance=game.room.get_character_performance()
	ck(performance.active_locomotion!=desired.locomotion and performance.locomotion==desired.locomotion and eq(game._capture_state(),desired),"actual random wander pace not persisted as chosen pace")
	game.room.reset_character_for_world()
	game.hud.emit_signal("character_autonomy_requested","emotes",true)
	var with_emotes:=desired.duplicate(true);with_emotes.autonomy["emotes"]=true
	ck(eq(game._capture_state(),with_emotes),"gameplay toggle adds only the requested opt-in permission")
	game.room._tick_autonomy(30.0,false)
	ck(not game.room.get_character_performance().emote.is_empty() and eq(game._capture_state(),with_emotes),"actual random emote never persisted as a selected preference")
	ck(game._save_room(false) and eq(game.world_save.load_world(b),with_emotes),"autosave during actual random emote keeps only authored preferences")
	game.hud.emit_signal("character_autonomy_requested","emotes",false)
	ck(game.room.get_character_performance().emote.is_empty() and eq(game._capture_state(),desired),"disabling random emotes stops current autonomous action and removes only that flag")
	game.hud.emit_signal("character_autonomy_requested","nonsense",true)
	ck(eq(game._capture_state(),desired),"unknown autonomous toggle cannot change persistent selections")
	game.room.reset_character_for_world()
	var bad:=desired.duplicate(true);bad.character_design.shapes.ear_length=99.0
	bad.template="furnished";bad.wardrobe={"choices":{"dress":"cloud_sleep_set"}}
	ck(not game._apply_world_data(bad) and eq(game._capture_state(),desired),"direct invalid design candidate rolls back actual world, look and all motion states")
	bad=desired.duplicate(true);bad.idle="unknown_idle";bad.wardrobe={}
	ck(not game._apply_world_data(bad) and eq(game._capture_state(),desired),"invalid motion applied after valid data cannot partially clear prior look")
	bad=desired.duplicate(true);bad.mood="unknown_mood";bad.locomotion="run"
	ck(not game._apply_world_data(bad) and eq(game._capture_state(),desired),"invalid mood rolls back as one transaction")
	bad=desired.duplicate(true);bad.locomotion="teleport";bad.mood="calm"
	ck(not game._apply_world_data(bad) and eq(game._capture_state(),desired),"invalid locomotion rolls back as one transaction")
	for raw_autonomy in [{"idle":1},{"emotes":"yes"},{"unknown":true}]:
		bad=desired.duplicate(true);bad["autonomy"]=raw_autonomy;bad.wardrobe={}
		ck(not game._apply_world_data(bad) and eq(game._capture_state(),desired),"invalid autonomous permission cannot partially clear current wardrobe/design")
	test_named_presets(game,desired)
	ck(game._switch_world(current_id),"return to plain room")
	var clear:Dictionary=game._capture_state()
	ck(not clear.has("character_design") and not clear.has("idle") and not clear.has("mood") and not clear.has("locomotion") and not clear.has("wardrobe") and not clear.has("autonomy"),"world switch restores default character without leaking preferences")
	ck(game.room.get_character_performance().idle=="upright","runtime plain world resolves omitted preference to standing")
	ck(Store.canonical_autonomy(game.room.get_autonomy_options()).is_empty(),"new world autonomous variety is opt-in, no behavior leaks from previous world")
	# Gameplay control and the studio share the same saved preference; an
	# explicit seated choice survives scene reload even with no studio open.
	game.hud.emit_signal("character_idle_requested","seated")
	ck(game.room.get_character_performance().idle=="seated" and game._capture_state().get("idle","")=="seated","explicit gameplay sit is a durable preference")
	ck(game._save_room(false) and game.world_save.load_world(current_id).idle=="seated" and int(payload(game.world_save._base(current_id)).version)==5,"gameplay sit upgrades to v5 and writes seated, not the sparse standing default")
	ck(game._load_room() and game.room.get_character_performance().idle=="seated","explicit sitting survives actual scene world reload")
	game.hud.emit_signal("character_idle_requested","upright")
	ck(game._save_room(false) and not game.world_save.load_world(current_id).has("idle") and game.room.get_character_performance().idle=="upright","standing restores sparse storage and actual standing runtime")

	ck(game._switch_world(b) and eq(game._capture_state(),desired),"reopened custom room restores entire look and motion state")
	game.queue_free()
	await process_frame
	await process_frame
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	ck(game.world_save.get_active_id()==b and eq(game._capture_state(),desired),"new scene/process-state reconstruction preserves selected custom room and motion")
	var target:String=game.world_save.create_world("Pointer blocked","blank")
	var path:String=game.world_save._active_path()+".tmp"
	write(path,{"version":60,"active":target})
	ck(not game._switch_world(target) and game.world_save.get_active_id()==b and eq(game._capture_state(),desired),"failed active pointer publication rolls back preset, outfit and all motion choices")
	game.queue_free()
	await process_frame

func _run()->void:
	root.size=Vector2i(1280,720)
	if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(Store.ROOT)):
		ck(false,"fresh isolated profile required");done();return
	test_disk()
	await test_runtime()
	done()
