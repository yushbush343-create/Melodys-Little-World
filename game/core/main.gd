extends Node3D
const RoomScript = preload("res://scene/room.gd")
const CameraScript = preload("res://core/camera_rig.gd")
const HudScript = preload("res://ui/hud.gd")
const GraphicsScript = preload("res://core/graphics.gd")
const PlacementScript = preload("res://scene/sandbox_placement.gd")
const WorldSaveScript = preload("res://core/world_save.gd")
const RoomStyleScript = preload("res://core/room_style.gd")
const Catalog = preload("res://scene/catalog.gd")
const SoundScript = preload("res://core/cozy_sound.gd")
const Collection = preload("res://scene/character_collection.gd")
const Motion = preload("res://scene/character_motion.gd")
const Atelier = preload("res://scene/atelier_actor.gd")
const Backup := preload("res://play/backup.gd")
const PlayScript = preload("res://play/playground.gd")
const Arcade := preload("res://play/arcade_data.gd")
const Houses = preload("res://play/houses.gd")
const WardrobeScript = preload("res://scene/wardrobe.gd")

var _portrait:Camera3D
var _portrait_stage:Node3D
var _portrait_lights:Array[DirectionalLight3D]=[]
var _studio_active:=false
# Newest model asked for; the current one stays live until it is ready.
var _pending_model:=""
# Model being read on a worker thread. One at a time, and always collected:
# Godot keeps an uncollected load in memory for good.
var _loading_model:=""
# Clothing and dye edits of every model in this room, by model id.
var _atelier_looks:={}
var room: Node3D
# Furniture actions, food, garden, games and paintings (play/).
var play: Node3D
var rig: Camera3D
var hud: Control
var playing := false
var editing := false
var graphics
var placement
var world_save
var room_style
var wardrobe
var sound
var options: Dictionary = {}
var favorites: Array[String] = []
var pending_catalog := ""
# Ephemeral sticker-placement tool. Never stored with the world.
var pending_sticker:Dictionary={}
var moving_item := false
var multi_select := false
var rotate_step := 15.0
var _loading_world := false
var _dirty := false
var _save_delay := 0.0
var _diagnostics_delay := 0.0
var _app_paused := false
var _was_playing := false
var _status := ""
var touches: Dictionary = {}
var touch_start: Dictionary = {}
var gesture_cancelled := false
var mouse_start := Vector2.ZERO
var mouse_last := Vector2.ZERO
var mouse_drag := false
var mouse_active := false
var _hold := 0. # counts down while a finger rests on Melody
var _hold_at := Vector2.ZERO

func _ready() -> void:
	Engine.max_fps = 60
	var restoring:=Backup.approved()
	var restored:=Backup.finish() # only an explicitly chosen copy may replace saves
	if Backup.recovery_pending():
		# A failed rollback is not a fresh game. Stop before loading or writing
		# either side of an incomplete directory swap. Restart can retry.
		set_process(false)
		set_process_input(false)
		set_process_unhandled_input(false)
		var layer:=CanvasLayer.new()
		add_child(layer)
		var panel:=CenterContainer.new()
		panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		layer.add_child(panel)
		var box:=VBoxContainer.new()
		panel.add_child(box)
		var label:=Label.new()
		label.text="The copy could not finish. Your files are being kept.\nFree some storage, then try again."
		label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(label)
		var retry:=Button.new()
		retry.text="Try again"
		retry.custom_minimum_size.y=60.
		retry.pressed.connect(func():get_tree().reload_current_scene.call_deferred())
		box.add_child(retry)
		return
	room = RoomScript.new()
	room.name = "Bedroom"
	add_child(room)
	rig = CameraScript.new()
	rig.name = "DollhouseCamera"
	rig.set("focus",room.get_focus_point())
	add_child(rig)
	rig.set_follow_actor(room.get_character())
	wardrobe=WardrobeScript.new()
	wardrobe.name="PersonalWardrobe"
	add_child(wardrobe)
	if not wardrobe.setup(room):push_error("Wardrobe could not initialize against the private model")
	graphics=GraphicsScript.new()
	graphics.name="GraphicsSettings"
	add_child(graphics)
	graphics.setup(room)
	room_style=RoomStyleScript.new()
	room_style.name="RoomStyle"
	add_child(room_style)
	room_style.setup(room)
	placement=PlacementScript.new()
	room.add_child(placement)
	placement.setup(room)
	_refresh_camera_obstacles()
	world_save=WorldSaveScript.new()
	sound=SoundScript.new()
	sound.name="CozySound"
	add_child(sound)
	var layer:=CanvasLayer.new()
	layer.name="Interface"
	add_child(layer)
	hud=HudScript.new()
	hud.name="PincushionHUD"
	layer.add_child(hud)
	hud.camera_reset_requested.connect(rig.reset_view)
	hud.camera_view_requested.connect(_set_view)
	hud.play_toggle_requested.connect(_toggle_play)
	hud.zoom_requested.connect(rig.zoom)
	hud.settings_changed.connect(_apply_options)
	hud.edit_mode_requested.connect(_toggle_edit)
	hud.edit_action_requested.connect(_edit_action)
	hud.save_requested.connect(_save_room)
	hud.load_requested.connect(_load_room)
	hud.catalog_item_requested.connect(_catalog_item)
	hud.favorite_toggled.connect(_toggle_favorite)
	hud.style_requested.connect(_style_requested)
	hud.world_requested.connect(_world_requested)
	hud.wardrobe_choice_requested.connect(_wardrobe_choice)
	hud.wardrobe_color_requested.connect(_wardrobe_color)
	hud.wardrobe_reset_requested.connect(_wardrobe_reset)
	hud.item_color_requested.connect(_item_part_color)
	hud.item_colors_reset_requested.connect(_item_colors_reset)
	hud.pattern_requested.connect(_pattern_requested)
	hud.sticker_place_requested.connect(_sticker_place_requested)
	hud.sticker_update_requested.connect(_sticker_update_requested)
	hud.sticker_remove_requested.connect(_sticker_remove_requested)
	hud.stickers_clear_requested.connect(_stickers_clear_requested)
	hud.cozy_action_requested.connect(_cozy_action_requested)
	hud.character_model_requested.connect(_character_model_requested)
	hud.character_shape_requested.connect(_character_shape_requested)
	hud.character_shapes_reset_requested.connect(_character_shapes_reset)
	hud.character_idle_requested.connect(_character_idle_requested)
	hud.character_mood_requested.connect(_character_mood_requested)
	hud.character_emote_requested.connect(_character_emote_requested)
	hud.character_emote_stop_requested.connect(room.stop_emote)
	hud.character_locomotion_requested.connect(_character_locomotion_requested)
	hud.character_jump_requested.connect(_character_jump_requested)
	hud.character_autonomy_requested.connect(_character_autonomy_requested)
	hud.character_studio_changed.connect(_character_studio_changed)
	room.character_performance_changed.connect(_refresh_character)
	_portrait=Camera3D.new()
	_portrait.name="CharacterFittingCamera"
	_portrait.projection=Camera3D.PROJECTION_ORTHOGONAL
	_portrait.keep_aspect=Camera3D.KEEP_HEIGHT
	_portrait.near=.05
	_portrait.far=30.
	# Isolate the single real model from room occlusion during fitting.
	_portrait.cull_mask=2|4
	add_child(_portrait)
	_portrait_stage=Node3D.new()
	_portrait_stage.name="FittingDisplay"
	add_child(_portrait_stage)
	for spec in [[.76,.065,-.031,Color("#CDA8B6")],[.71,.032,-.018,Color("#F1DDE5")],[.64,.016,-.003,Color("#FFF2DF")]]:
		var disc:=MeshInstance3D.new()
		var geometry:=CylinderMesh.new()
		geometry.top_radius=spec[0]
		geometry.bottom_radius=spec[0]
		geometry.height=spec[1]
		geometry.radial_segments=64
		disc.mesh=geometry
		var mat:=StandardMaterial3D.new()
		mat.albedo_color=spec[3]
		mat.roughness=.85
		disc.material_override=mat
		disc.position.y=float(spec[2])-float(spec[1])*.5
		disc.layers=4
		_portrait_stage.add_child(disc)
	_portrait_stage.hide()
	# Fitting-only studio lamps: camera mask excludes the bedroom's default
	# layer. Gentle key, fill and rim reveal microfiber and stitches.
	for setup in [[Color("#FFF5E4"),.78],[Color("#E5E8FF"),.38],[Color("#FFDDE7"),.26]]:
		var lamp:=DirectionalLight3D.new()
		lamp.layers=4
		lamp.light_cull_mask=2|4
		lamp.light_color=setup[0]
		lamp.light_energy=setup[1]
		lamp.shadow_enabled=false
		lamp.name="FittingLamp"+str(_portrait_lights.size())
		add_child(lamp)
		lamp.hide()
		_portrait_lights.append(lamp)
	rig.make_current()
	placement.changed.connect(_placement_changed)
	placement.selection_changed.connect(_edit_status)
	_apply_options(graphics.default_options(),false)
	_set_play(false)
	_refresh_catalog()
	_refresh_wardrobe()
	_refresh_character()
	_refresh_world_ui()
	_start_cottage()
	_load_room(false)
	play=PlayScript.new()
	play.name="Playground"
	add_child(play)
	play.setup(self)
	hud.attach_play(play)
	_dirty=false
	_edit_status()
	_warm_atelier_shaders()
	if restoring:
		hud.notify_status("Your copy is open" if restored else "The copy could not open. Your rooms were kept.")

func _apply_options(value:Dictionary,mark_dirty:=true)->void:
	options=graphics.apply(value)
	_update_fitting_lights()
	rig.set_reduced_motion(bool(options.reduced_motion))
	room.set_reduced_motion(bool(options.reduced_motion))
	sound.apply(options)
	hud.set_settings(options)
	hud.set_diagnostics(graphics.get_diagnostics())
	if play:
		play.relight()
		play.refresh_soon()
		play.toys.set_physics(bool(options.get("physics",true)))
	if mark_dirty: _mark_dirty()

# First draw of a new shader stalls for up to seconds; pay that behind the
# splash. The hidden mesh stays because its materials keep the shaders alive.
func _warm_atelier_shaders()->void:
	var warm:=MeshInstance3D.new()
	warm.name="AtelierWarmup"
	warm.mesh=preload("res://scene/atelier_warmup.tres")
	warm.layers=2
	room.add_child(warm)
	warm.global_position=room.get_character().global_position+Vector3.UP*.5
	# Studio lamps need their own variants: draw that view once, never shown.
	_studio_active=true
	_update_fitting_lights()
	_update_portrait()
	_portrait.make_current()
	for node in [warm,_portrait]+_portrait_lights:node.force_update_transform()
	RenderingServer.force_draw(false)
	_studio_active=false
	_update_fitting_lights()
	rig.make_current()
	await RenderingServer.frame_post_draw
	warm.hide()

func _mark_dirty()->void:
	if _loading_world:return
	_dirty=true
	_save_delay=1.0

func _refresh_camera_obstacles()->void:
	if placement==null or not is_instance_valid(rig) or play and play.town.on():return
	var boxes:Array[AABB]=room.get_static_camera_boxes()
	for row in placement.get_layout():
		var def:Dictionary=Catalog.get_def(row.catalog)
		if def.is_empty():continue
		var size:Vector2=def.size
		var bounds:=AABB(Vector3(-size.x*.5,0,-size.y*.5),Vector3(size.x,float(def.height),size.y))
		var xf:=Transform3D(Basis(Vector3.UP,deg_to_rad(float(row.yaw))).scaled(Vector3.ONE*float(row.scale)),Vector3(row.x,row.y,row.z))
		boxes.append(room.global_transform*xf*bounds)
	rig.set_obstacle_boxes(boxes)
	var walls:=[]
	if is_instance_valid(shell):
		for wall in shell.walls:walls.append_array(wall.find_children("*","MeshInstance3D",true,false))
	rig.set_obstacle_meshes(walls)

func _placement_changed()->void:
	_refresh_camera_obstacles()
	_mark_dirty()
	_edit_status()

func _capture_state()->Dictionary:
	var state:Dictionary={"settings":options.duplicate(true),"layout":placement.get_layout(),"playing":_was_playing if editing else playing,"style":room_style.get_style(),"favorites":favorites.duplicate(),"template":room.get_template()}
	if not saved_palettes.is_empty():state.palettes=saved_palettes.duplicate(true)
	if not cottage.is_empty():state.cottage=cottage.duplicate(true)
	if wardrobe!=null:
		var look:Dictionary=wardrobe.get_state()
		if not look.is_empty():state["wardrobe"]=look
	var design:Dictionary=room.get_character_design()
	if not design.is_empty():state["character_design"]=design
	if not _atelier_looks.is_empty():state["atelier_looks"]=_atelier_looks.duplicate(true)
	var performance:Dictionary=room.get_character_performance()
	var photo:=_active_photo_stage()
	if is_instance_valid(photo) and room.photo_pose_owned():performance.mood=photo.saved_mood()
	for key in ["idle","mood","locomotion"]:
		var default_value:String={"idle":Motion.DEFAULT_IDLE,"mood":"neutral","locomotion":"walk"}[key]
		if performance[key]!=default_value:state[key]=performance[key]
	var auto:Dictionary=WorldSaveScript.canonical_autonomy(room.get_autonomy_options())
	if not auto.is_empty():state["autonomy"]=auto
	return state

func _refresh_character()->void:
	if not is_instance_valid(hud) or not is_instance_valid(room):return
	var design:Dictionary=room.get_character_design()
	hud.set_character_context(Collection.get_presets()+Atelier.get_presets(),Collection.get_shape_controls(design.get("model","original")),design,room.get_idle_options(),room.get_emote_options(),room.get_mood_options(),room.get_character_performance())

func _remember_atelier_look()->void:
	var look:Dictionary=room.get_character_design()
	if not Atelier.owns(look):return
	if look.size()>1:_atelier_looks[look.model]=look
	else:_atelier_looks.erase(look.model)

func _atelier_requested(design:Dictionary)->bool:
	var ok:bool=room.set_character_design(design)
	if ok:
		_remember_atelier_look()
		_mark_dirty()
		sound.feedback("select")
	_refresh_wardrobe()
	_refresh_character()
	return ok

func _start_pending_model()->void:
	if ResourceLoader.load_threaded_request(Atelier.path_for(_pending_model))==OK:_loading_model=_pending_model
	else:
		_pending_model=""
		hud.notify_status("That look could not be loaded; previous look kept")

func _finish_loading_model()->void:
	var path:=Atelier.path_for(_loading_model)
	if ResourceLoader.load_threaded_get_status(path)==ResourceLoader.THREAD_LOAD_IN_PROGRESS:return
	# Held through the swap so the actor's own load() is served from cache.
	var scene:Resource=ResourceLoader.load_threaded_get(path)
	var id:=_loading_model
	_loading_model=""
	if id!=_pending_model:
		if not _pending_model.is_empty():_start_pending_model()
		return
	_pending_model=""
	if scene!=null and _atelier_requested(_atelier_looks.get(id,{"model":id})):
		if not room.get_idle_options().any(func(row):return row.id==room.get_character_performance().idle):room.set_character_idle(Motion.DEFAULT_IDLE)
		hud.notify_status("Now wearing: "+str(Atelier.find_entry(id).name))
	else:hud.notify_status("That look could not be loaded; previous look kept")

func _character_model_requested(id:String)->void:
	_pending_model=""
	if Atelier.owns({"model":id}):
		_pending_model=id
		hud.notify_status("Getting her dressed…")
		if _loading_model.is_empty():_start_pending_model()
		return
	var preset:Dictionary={}
	for row:Dictionary in Collection.get_presets():
		if row.get("id")==id:preset=row;break
	if preset.is_empty():
		hud.notify_status("That look is not in the collection")
		return
	var previous:Dictionary=room.get_character_design()
	var candidate:Dictionary={} if id=="original" else {"model":id}
	var look:Dictionary=wardrobe.get_state()
	var dye:Dictionary=look.get("colors",{})
	# Explicit named selection loads a coordinated ensemble and its six
	# signature dyes. Unrelated base and garment dye edits are preserved.
	for row:Dictionary in Collection.get_presets():
		for key in row.get("colors",{}):dye.erase(key)
	for key in preset.get("colors",{}):dye[key]=preset.colors[key]
	var ensemble:Dictionary=preset.get("outfit",{})
	if ensemble.is_empty():look.erase("choices")
	else:look["choices"]=ensemble
	if dye.is_empty():look.erase("colors")
	else:look["colors"]=dye
	var ok:bool=WardrobeScript.is_valid_state(look) and room.set_character_design(candidate)
	if ok and not wardrobe.set_state(look):
		room.set_character_design(previous)
		ok=false
	if ok:
		# Each explicitly selected model first presents its standing silhouette.
		# A seated/other idle remains an intentional subsequent selection.
		room.set_character_idle(Motion.DEFAULT_IDLE)
		_mark_dirty()
		_refresh_wardrobe()
		sound.feedback("select")
	else:hud.notify_status("That look could not be fitted; previous look kept")
	_refresh_character()

func _character_shape_requested(id:String,amount:float)->void:
	var candidate:Dictionary=room.get_character_design()
	var shapes:Dictionary=candidate.get("shapes",{})
	shapes[id]=amount
	candidate["shapes"]=shapes
	if room.set_character_design(candidate):_mark_dirty()
	else:hud.notify_status("That shape adjustment is outside the fitting range")
	_refresh_character()

func _character_shapes_reset()->void:
	if room.get_atelier():return
	var model:String=room.get_character_design().get("model","original")
	if room.set_character_design({} if model=="original" else {"model":model}):_mark_dirty()
	_refresh_character()

func _character_idle_requested(id:String)->void:
	if room.set_character_idle(id):_mark_dirty()
	_refresh_character()

func _character_mood_requested(id:String)->void:
	if room.set_character_mood(id):_mark_dirty()
	_refresh_character()

func _character_locomotion_requested(id:String)->void:
	if room.set_locomotion(id):_mark_dirty()
	_refresh_character()

func _character_autonomy_requested(kind:String,enabled:bool)->void:
	var candidate:Dictionary=room.get_autonomy_options()
	candidate[kind]=enabled
	if room.set_autonomy_options(candidate):_mark_dirty()
	else:hud.notify_status("Unknown automatic animation option")
	_refresh_character()

func _character_emote_requested(id:String)->void:
	if room.play_emote(id):sound.feedback("select")
	_refresh_character()

func _character_jump_requested()->void:
	if not room.request_jump():hud.notify_status("Jump unavailable during reduced motion or another jump")
	_refresh_character()

func _character_studio_changed(active:bool)->void:
	_studio_active=active
	room.set_character_studio(active)
	if is_instance_valid(_portrait_stage):_portrait_stage.visible=active
	_update_fitting_lights()
	if active and is_instance_valid(_portrait):
		_update_portrait()
		_portrait.make_current()
	elif is_instance_valid(rig):
		rig.make_current()

func _update_fitting_lights()->void:
	for i in _portrait_lights.size():
		var lamp:DirectionalLight3D=_portrait_lights[i]
		lamp.visible=_studio_active and bool(options.get("lighting",true)) and (i==0 or options.get("preset","high")!="battery")

func _update_portrait()->void:
	if not is_instance_valid(_portrait):return
	var actor:Node3D=room.get_character()
	var screen:=get_viewport().get_visible_rect().size
	if screen.y<1. or screen.x<1.:return
	# Live single camera: target lives in the right-hand unobstructed preview.
	var left:=minf(340.*screen.y/540.,screen.x*.70)
	if hud.has_method("get_character_panel_rect"):
		var panel:Rect2=hud.get_character_panel_rect()
		if panel.has_area():left=clampf(panel.end.x,0.,screen.x*.76)
	var tall:float=room.get_tall()
	if is_instance_valid(_portrait_stage):
		_portrait_stage.global_position=actor.global_position
		_portrait_stage.scale=Vector3.ONE*tall
	var target:=actor.global_position+Vector3(0,.68*tall,0)
	var forward:=actor.global_transform.basis.z.normalized()
	var eye:=target+forward*2.10+Vector3(0,.32,0)
	var basis:=Transform3D(Basis.IDENTITY,eye).looking_at(target,Vector3.UP).basis
	var visible_width:=maxf(screen.x-left,1.)
	var ratio:=visible_width/screen.y
	_portrait.size=maxf(2.03,1.52/ratio)*tall
	# Move the optical axis left: the character appears in the side preview.
	var shift:=left/screen.y*_portrait.size*.5
	_portrait.global_transform=Transform3D(basis,eye-basis.x*shift)
	var light_offsets:=[forward*2.0-basis.x*1.45+Vector3(0,2.0,0),forward*1.4+basis.x*1.65+Vector3(0,.65,0),-forward*1.6+Vector3(0,1.8,0)]
	for i in _portrait_lights.size():
		_portrait_lights[i].global_transform=Transform3D(Basis.IDENTITY,target+light_offsets[i]).looking_at(target,Vector3.UP)

func _refresh_wardrobe()->void:
	if wardrobe==null or not is_instance_valid(hud):return
	var atelier:Atelier=room.get_atelier()
	if atelier:
		var options_:=atelier.get_options()
		# Dream sets show up once they are bought, or when she already wears them.
		var worn:Dictionary=room.get_character_design().get("shared",{})
		if play:
			for row in options_:row.choices=row.choices.filter(func(c):return play.store.has_wear(row.slot,c.id) or worn.get(row.slot)==c.id)
		hud.set_wardrobe_context(options_,atelier.get_color_parts(),atelier.get_wardrobe_state())
		return
	room.refresh_character_render_layer()
	hud.set_wardrobe_context(wardrobe.get_options(),wardrobe.get_color_parts(),wardrobe.get_state())

func _wardrobe_choice(slot:String,choice:String)->void:
	if room.get_atelier():
		var design:Dictionary=room.get_character_design()
		if Atelier.SHARED.has(slot):
			var shared:Dictionary=design.get("shared",{})
			shared.erase(slot)
			if choice!="original":shared[slot]=choice
			design["shared"]=shared
		else:
			var removed:Array=design.get("removed",[])
			removed.erase(slot)
			if choice=="off":removed.append(slot)
			design["removed"]=removed
		if not _atelier_requested(design):hud.notify_status("That piece could not be changed")
		return
	var ok:bool=wardrobe.set_choice(slot,"original" if choice.is_empty() else choice)
	_refresh_wardrobe()
	if ok:
		_mark_dirty()
		sound.feedback("select")
	else:hud.notify_status("That accessory could not be applied")

func _wardrobe_color(part:String,color:String)->void:
	if room.get_atelier():
		var design:Dictionary=room.get_character_design()
		var dyes:Dictionary=design.get("dyes",{})
		if color.is_empty():dyes.erase(part)
		else:dyes[part]=color
		design["dyes"]=dyes
		if not _atelier_requested(design):hud.notify_status("Choose a valid six-digit color")
		return
	var ok:bool=wardrobe.set_color(part,color)
	_refresh_wardrobe()
	if ok:
		_mark_dirty()
		sound.feedback("select")
	else:hud.notify_status("Choose a valid six-digit color")

func _wardrobe_reset()->void:
	if room.get_atelier():
		if _atelier_requested({"model":room.get_character_design().model}):hud.notify_status("Original look restored")
		return
	if wardrobe.set_state({}):
		_refresh_wardrobe()
		_mark_dirty()
		hud.notify_status("Original look restored")
	else:hud.notify_status("Could not restore the original look")

func _item_part_color(part:String,color:String)->void:
	if not editing:return
	pending_sticker.clear()
	var ok:bool=placement.set_part_color(part,color)
	_status="Color customized" if ok else placement.last_error
	_edit_status()
	if ok:_mark_dirty()
	sound.feedback("select" if ok else "invalid",ok)

func _item_colors_reset()->void:
	if not editing:return
	pending_sticker.clear()
	var ok:bool=placement.reset_part_colors()
	_status="Original item colors restored" if ok else placement.last_error
	_edit_status()
	if ok:_mark_dirty()
	sound.feedback("select" if ok else "invalid",ok)

func _pattern_requested(part:String,design:Dictionary)->void:
	if not editing:return
	pending_sticker.clear()
	var ok:bool=placement.set_pattern(part,design)
	_status=("Original fabric restored" if design.is_empty() else "Pattern applied") if ok else placement.last_error
	_edit_status()
	if ok:_mark_dirty()
	sound.feedback("select" if ok else "invalid",ok)

func _valid_sticker_setup(kind:String,color:String,size:float,angle:float)->bool:
	if kind not in ["heart","star","berry","daisy","bow","moon"] or color.length()!=7 or not color.begins_with("#"):return false
	for i in range(1,7):
		if not "0123456789ABCDEFabcdef".contains(color[i]):return false
	return is_finite(size) and is_finite(angle) and size>=.035 and size<=.22 and angle>=-180.0 and angle<=180.0

func _sticker_place_requested(kind:String,color:String,size:float,angle:float)->void:
	if not editing:return
	var info:Dictionary=placement.get_selected_info()
	if not bool(info.get("sticker_editable",false)) or not _valid_sticker_setup(kind,color,size,angle):
		hud.notify_status("Choose one item and a valid sticker")
		return
	if info.get("stickers",[]).size()>=6:
		hud.notify_status("Remove a sticker first (six per item)")
		return
	pending_sticker={"target":info.id,"kind":kind,"color":color.to_upper(),"size":size,"angle":angle}
	pending_catalog=""
	moving_item=false
	multi_select=false
	_status="Tap the visible surface of "+String(info.get("name","the selected item"))
	hud.close_menu()
	# Cancel any touch started under the notebook; only the next world tap places.
	touches.clear()
	touch_start.clear()
	gesture_cancelled=true
	mouse_active=false
	_edit_status()

func _sticker_update_requested(id:String,patch:Dictionary)->void:
	if not editing:return
	pending_sticker.clear()
	var ok:bool=placement.update_sticker(id,patch)
	_status="Sticker updated" if ok else placement.last_error
	_edit_status()
	if ok:_mark_dirty()
	sound.feedback("select" if ok else "invalid",ok)

func _sticker_remove_requested(id:String)->void:
	if not editing:return
	pending_sticker.clear()
	var ok:bool=placement.remove_sticker(id)
	_status="Sticker removed" if ok else placement.last_error
	_edit_status()
	if ok:_mark_dirty()
	sound.feedback("select" if ok else "invalid",ok)

func _stickers_clear_requested()->void:
	if not editing:return
	pending_sticker.clear()
	var ok:bool=placement.clear_stickers()
	_status="Stickers cleared" if ok else placement.last_error
	_edit_status()
	if ok:_mark_dirty()
	sound.feedback("select" if ok else "invalid",ok)

func _cozy_action_requested(action:String)->void:
	if editing:return
	if action=="wander":_set_play(false)
	if room.request_cozy_action(action):
		hud.notify_status({"greet":"Melody says hello!","nap":"A little rest","wander":"Melody can wander freely"}.get(action,"Cozy time"))
		sound.feedback("select",true)
		_mark_dirty()

func _refresh_catalog()->void:
	hud.set_catalog(Catalog.get_defs(),favorites.duplicate())

func _refresh_world_ui()->void:
	var worlds:Array=world_save.list_worlds()
	var active:String=world_save.get_active_id()
	hud.set_worlds(worlds,active)
	for w:Dictionary in worlds:
		if w.id==active:
			hud.set_room_name(play.town.about().name if play and play.town.on() else w.name)
			return

func _save_room(show_notice:=true)->bool:
	if world_save==null or not is_instance_valid(placement):return false
	var id:String=world_save.get_active_id()
	if id.is_empty():
		if show_notice: hud.notify_status("Create or open a room before saving")
		return false
	var ok:bool=world_save.save_world(id,_capture_state())
	if ok:
		_dirty=false
		_refresh_world_ui()
	else:
		# Preserve unsaved changes, but don't retry a disk failure every frame.
		_dirty=true
		_save_delay=INF
	if show_notice or not ok:
		hud.notify_status("Room saved locally" if ok else "Save failed; changes still in this room")
	return ok

## Release the actual active photo stage before a new room can snapshot her
## temporary remote pose; decoration/album and other boards are not affected.
func _active_photo_stage()->Node:
	if not is_instance_valid(hud) or not is_instance_valid(hud.play_sheet):return null
	var sheet:Control=hud.play_sheet
	return sheet.get_node_or_null("Stage") if sheet.visible and sheet.page=="studio" else null

func _leave_photo_stage()->void:
	if is_instance_valid(_active_photo_stage()):hud.play_sheet.close()

func _apply_world_data(state:Dictionary)->bool:
	# The old layout is recoverable and the active-slot pointer isn't changed
	# until the candidate is known spatially valid. Every layout reserves spawn.
	if state.is_empty():return false
	if play:play.town.leave()
	_pending_model=""
	if not Collection.is_valid_state(state.get("character_design",{})) or not Motion.is_valid_idle(state.get("idle",Motion.DEFAULT_IDLE)) or not Motion.is_valid_mood(state.get("mood","neutral")) or not Motion.is_valid_locomotion(state.get("locomotion","walk")) or not WardrobeScript.is_valid_state(state.get("wardrobe",{})) or not WorldSaveScript.is_valid_autonomy(state.get("autonomy",{})):return false
	_leave_photo_stage()
	var previous:=_capture_state()
	var previous_history:Dictionary=placement.capture_editor_history()
	var character:Node3D=room.get_character()
	var previous_pose:=character.transform
	var was_editing:=editing
	pending_sticker.clear()
	_loading_world=true
	var old_doors=placement.doorways
	var old_bounds:Rect2=placement.footprint
	var incoming:Dictionary=state.get("cottage",{})
	var margin=House.margin(incoming,int(incoming.get("active",0)))
	placement.footprint=Rect2(-3.4,-2.48,6.8,4.96).grow(margin)
	room.set_room_margin(margin)
	placement.doorways=House.thresholds(incoming,int(incoming.get("active",0)))
	var ok:bool=placement.replace_layout([])
	if ok:
		ok=room.set_template(String(state.get("template","furnished")))
	if ok:
		ok=placement.set_style(String(state.get("style","plush")))
	if ok:
		ok=room_style.apply(String(state.get("style","plush")))
	if ok:
		ok=placement.replace_layout(state.get("layout",[]))
	if ok:
		ok=wardrobe.set_state(state.get("wardrobe",{}))
	if ok:
		ok=room.set_character_design(state.get("character_design",{}))
	if ok:
		ok=room.set_character_idle(state.get("idle",Motion.DEFAULT_IDLE)) and room.set_character_mood(state.get("mood","neutral")) and room.set_locomotion(state.get("locomotion","walk")) and room.set_autonomy_options(state.get("autonomy",{}))
	if not ok:
		placement.doorways=old_doors
		placement.footprint=old_bounds
		room.set_room_margin(House.margin(cottage,int(cottage.get("active",0))))
		placement.replace_layout([])
		room.set_template(previous.template)
		placement.set_style(previous.style)
		room_style.apply(previous.style)
		placement.replace_layout(previous.layout)
		placement.restore_editor_history(previous_history)
		wardrobe.set_state(previous.get("wardrobe",{}))
		room.set_character_design(previous.get("character_design",{}))
		room.set_character_idle(previous.get("idle",Motion.DEFAULT_IDLE))
		room.set_character_mood(previous.get("mood","neutral"))
		room.set_locomotion(previous.get("locomotion","walk"))
		room.set_autonomy_options(previous.get("autonomy",{}))
		_refresh_wardrobe()
		_refresh_character()
		character.transform=previous_pose
		_loading_world=false
		editing=was_editing
		_edit_status()
		return false
	_install_house(state)
	_atelier_looks=state.get("atelier_looks",{}).duplicate(true)
	_remember_atelier_look() # rooms saved before atelier_looks existed
	favorites.assign(state.get("favorites",[]))
	editing=false
	pending_catalog=""
	moving_item=false
	multi_select=false
	placement.clear_selection()
	hud.set_editing(false)
	_apply_options(state.get("settings",graphics.default_options()),false)
	_set_play(bool(state.get("playing",false)))
	_status=""
	_refresh_catalog()
	_refresh_wardrobe()
	_refresh_character()
	_loading_world=false
	_dirty=false
	_edit_status()
	return true

func _load_room(show_notice:=true)->bool:
	_leave_photo_stage()
	if show_notice and _dirty and not _save_room(false):return false
	var id:String=world_save.get_active_id()
	if id.is_empty():
		if show_notice:hud.notify_status("No room is selected")
		return false
	var state:Dictionary=world_save.load_world(id)
	var status:String=world_save.last_status
	if not _apply_world_data(state):
		if show_notice or not state.is_empty():hud.notify_status("Room could not be reopened safely. Your current room is unchanged.")
		return false
	_refresh_world_ui()
	if show_notice or status.begins_with("recovered_"):
		hud.notify_status("Recovered earlier room save" if status.begins_with("recovered_") else "Room reopened")
	return true

func _switch_world(id:String)->bool:
	if id.is_empty():return false
	_leave_photo_stage()
	if play:play.town.leave()
	var previous:=_capture_state()
	var old_history:Dictionary=placement.capture_editor_history()
	var old_pose:Transform3D=room.get_character().transform
	var old_editing:=editing
	var old_id:String=world_save.get_active_id()
	if id==old_id:return _load_room()
	if _dirty and not old_id.is_empty() and not _save_room(false):
		hud.notify_status("Save your current room before switching")
		return false
	var data:Dictionary=world_save.load_world(id)
	if data.is_empty() or not _apply_world_data(data):
		hud.notify_status("That room cannot be opened safely")
		return false
	if not world_save.select_world(id):
		if _apply_world_data(previous):
			room.get_character().transform=old_pose
			editing=old_editing
			_was_playing=bool(previous.playing)
			if editing:_set_play(true)
			hud.set_editing(editing)
			placement.restore_editor_history(old_history)
			_edit_status()
		hud.notify_status("Could not select room; previous room restored")
		return false
	if shell:shell.visibility_modes=_room_surfaces()
	_refresh_world_ui()
	hud.notify_status("Room opened")
	return true

func _world_requested(action:String,id:String,name:String)->void:
	match action:
		"new","new_blank","new_furnished","new_cottage":
			if _dirty and not world_save.get_active_id().is_empty() and not _save_room(false):
				hud.notify_status("Save your current room before creating another")
				return
			var created:String=world_save.create_world(name,"cottage" if action=="new_cottage" else ("furnished" if action=="new_furnished" else "blank"))
			if created.is_empty():
				hud.notify_status("Enter a room name and try again")
			elif _switch_world(created) and action=="new_cottage":
				hud.close_menu()
				_open_house()
		"select":_switch_world(id)
		"rename":
			hud.notify_status("Room renamed" if world_save.rename_world(id,name) else "Could not rename room")
			_refresh_world_ui()
		"save":_save_room()
		"load":
			if not id.is_empty() and id!=world_save.get_active_id():
				_switch_world(id)
			else:
				# Loading must not silently discard a pending edit.
				if not _dirty or _save_room(false):_load_room()

func _style_requested(style:String)->void:
	var old:String=room_style.get_style()
	if style not in ["plush","clay","anime","toy"]: return
	if not placement.set_style(style):
		hud.notify_status("Style could not be applied")
		return
	if not room_style.apply(style):
		placement.set_style(old)
		hud.notify_status("Style could not be applied")
		return
	_status={"plush":"Soft plush","clay":"Clay miniature","anime":"Pastel anime","toy":"Realistic miniature toy"}[style]
	_mark_dirty()
	_edit_status()

func _toggle_favorite(id:String)->void:
	if Catalog.get_def(id).is_empty():return
	if id in favorites:favorites.erase(id)
	else:favorites.append(id)
	_refresh_catalog()
	_mark_dirty()

func _catalog_item(id:String)->void:
	var d:Dictionary=Catalog.get_def(id)
	if d.is_empty():return
	if Arcade.locked(id,play.store.data.owned): # won at the fair, not free
		if editing:_set_edit(false)
		hud.open_play("prize:"+id)
		return
	if not editing:_set_edit(true)
	pending_sticker.clear()
	placement.clear_selection()
	moving_item=false
	pending_catalog=id
	_status="Tap a surface to place %s"%d.name
	_edit_status()

func _cancel_placement()->void:
	placement.clear_preview()
	pending_sticker.clear()
	pending_catalog=""
	moving_item=false
	_status="Choose a belonging or open the catalog"
	_edit_status()

func _toggle_edit()->void:
	_set_edit(not editing)

func _set_edit(value:bool)->void:
	if editing==value:return
	if value and play:
		play.magic.stop()
		play.town.leave()
	placement.clear_preview()
	if value:
		if rig.get("view_name") in ["first","third","free"]:_set_view("dollhouse")
		room.cancel_cozy_action()
		_was_playing=playing
		_set_play(true)
		_status="Choose a belonging or open the catalog"
	else:
		pending_sticker.clear()
		pending_catalog=""
		moving_item=false
		multi_select=false
		placement.clear_selection()
	editing=value
	if not editing:_set_play(_was_playing)
	hud.set_editing(editing)
	_edit_status()
	_mark_dirty()

func _edit_status()->void:
	if not is_instance_valid(hud) or placement==null:return
	var info:Dictionary=placement.get_selected_info()
	var snap:Dictionary=placement.get_snap()
	var pending:Dictionary=Catalog.get_def(pending_catalog) if not pending_catalog.is_empty() else {}
	var count:int=placement.get_selection().size()
	var label:String=info.get("name","Choose an item")
	if count>1:label="%d items selected"%count
	# A different selection can result from Undo or a world change; never
	# deliver an armed sticker to a different item.
	if not pending_sticker.is_empty() and (count!=1 or not bool(info.get("sticker_editable",false)) or info.get("id","")!=pending_sticker.target):
		pending_sticker.clear()
		_status="Sticker placement cancelled"
	var pending_label:String="Sticker: "+String(pending_sticker.kind).capitalize() if not pending_sticker.is_empty() else pending.get("name","")
	var ctx:Dictionary={"selection_count":count,"selection_id":info.get("id","") if count==1 else "","selection_label":label,"pending_label":pending_label,"snap_mode":snap.mode,"snap_step":snap.step,"rotate_step":rotate_step,"can_undo":placement.can_undo(),"can_redo":placement.can_redo(),"interactive":count==1 and info.get("interactive","none")!="none","variant":info.get("variant",0),"multi":multi_select,"moving":moving_item,"style":room_style.get_style(),"status":_status,"catalog":info.get("catalog",""),"color_parts":info.get("color_parts",[]),"part_colors":info.get("part_colors",{}),"color_editable":bool(info.get("color_editable",false)),"pattern_parts":info.get("pattern_parts",[]),"patterns":info.get("patterns",{}),"pattern_editable":bool(info.get("pattern_editable",false)),"stickers":info.get("stickers",[]),"sticker_editable":bool(info.get("sticker_editable",false)),"sticker_pending":not pending_sticker.is_empty()}
	hud.set_edit_context(ctx)
	if not _status.is_empty():hud.set_edit_status(_status)

func _edit_action(action:String)->void:
	if action=="cottage":
		_show_cottage()
		return
	if not editing:return
	if action!="place_cancel":
		pending_sticker.clear()
	var ok:=false
	var snap:Dictionary=placement.get_snap()
	match action:
		"rotate":ok=placement.rotate_selected(rotate_step)
		"rotate_step":
			var choices:=[15.,45.,90.]
			rotate_step=choices[(choices.find(rotate_step)+1)%choices.size()]
			ok=true
		"undo":ok=placement.undo()
		"redo":ok=placement.redo()
		"snap":
			var modes:=["grid","free","surface"]
			ok=placement.set_snap(modes[(modes.find(snap.mode)+1)%modes.size()],snap.step)
		"snap_step":
			var steps:=[.05,.1,.25,.5]
			ok=placement.set_snap(snap.mode,steps[(steps.find(snap.step)+1)%steps.size()])
		"resize_up":ok=placement.resize_selected(1.1)
		"resize_down":ok=placement.resize_selected(1.0/1.1)
		"duplicate":ok=placement.duplicate_selected()
		"delete":ok=placement.remove_selected()
		"color_next":
			ok=placement.set_variant((int(placement.get_selected_info().get("variant",0))+1)%4)
		"group":ok=placement.group_selected()
		"ungroup":ok=placement.ungroup_selected()
		"multi":
			multi_select=not multi_select
			ok=true
		"move":
			if not placement.get_selection().is_empty():
				pending_catalog=""
				moving_item=true
				_status="Tap a new floor, shelf or wall position"
				_edit_status()
			return
		"lock","mirror","copy_finish","paste_finish","reset_finish":ok=placement.finish_action(action)
		"interact":ok=placement.toggle_state()
		"deselect":
			placement.clear_selection()
			_cancel_placement()
			return
		"place_cancel":
			_cancel_placement()
			return
		"done":
			_set_edit(false)
			return
		_:return
	_status="Ready" if ok else (placement.last_error if not placement.last_error.is_empty() else "Choose an item first")
	_edit_status()
	sound.feedback("place" if ok else "invalid",ok)
	if ok:_mark_dirty()

func _process(delta:float)->void:
	if _app_paused or options.is_empty():return
	if house_view:return
	if shell and not cottage_panel.visible:
		shell.cutaway(rig.view_name in ["overhead","dollhouse","free"])
	if rig.view_name in ["first","third","free"]:
		var axis:=Vector2.ZERO
		if hud.stick.is_visible_in_tree() and not hud.is_menu_open() and not cottage_panel.visible and not _studio_active and get_window().has_focus():
			axis=hud.stick.direction
			if axis.is_zero_approx():
				axis=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized()
		var motion:Vector2=rig.travel(axis,delta)
		if rig.view_name!="free":
			room.steer(motion)
			if play and play.walk_through(motion):return
	_holding(delta)
	if _studio_active:_update_portrait()
	if not _loading_model.is_empty():_finish_loading_model()
	if _dirty:
		_save_delay-=delta
		if _save_delay<=0.0:_save_room(false)
	if bool(options.get("diagnostics",false)):
		_diagnostics_delay-=delta
		if _diagnostics_delay<=0.0:
			_diagnostics_delay=.75
			hud.set_diagnostics(graphics.get_diagnostics())

func _set_view(view:String)->void:
	if view=="house":
		_open_house()
		return
	if editing and view in ["first","third","free"]:
		hud.notify_status("Finish arranging to explore with Melody")
		return
	if rig.switch_view(view):
		room.first_person=view in ["first","third"]
		room.steer(Vector2.ZERO)
		hud.set_view(view)
		if play:play.relight()

func _toggle_play()->void:
	if editing:return
	_set_play(not playing)
	_mark_dirty()

func _set_play(value:bool)->void:
	playing=value
	hud.set_playing(playing)
	room.set_playing(playing)

func _tap(where:Vector2)->void:
	if _app_paused or rig.view_name=="free" or not hud.stick.direction.is_zero_approx():return
	var ray_origin:=rig.project_ray_origin(where)
	var ray_direction:=rig.project_ray_normal(where)
	if editing:
		var ok:=false
		if not pending_sticker.is_empty():
			var info:Dictionary=placement.get_selected_info()
			if info.get("id","")!=pending_sticker.target or not bool(info.get("sticker_editable",false)):
				pending_sticker.clear()
				_status="Sticker placement cancelled; select one item"
			else:
				var request:Dictionary=pending_sticker.duplicate()
				ok=placement.add_sticker_from_ray(rig,where,request.kind,request.color,request.size,request.angle)
				if ok:
					pending_sticker.clear()
					_status="Sticker placed"
				else:_status=placement.last_error if not placement.last_error.is_empty() else "Tap the selected item surface"
		elif not pending_catalog.is_empty():
			var target:Dictionary=placement.target_from_ray(rig,where,pending_catalog)
			if not target.is_empty():
				ok=not placement.add_item(pending_catalog,target.position,target.support).is_empty()
			if ok:
				pending_catalog=""
				_status="Item placed"
			else:_status=placement.last_error if not placement.last_error.is_empty() else "Tap a valid support surface"
		elif moving_item:
			var target:Dictionary=placement.target_from_ray(rig,where)
			if not target.is_empty():ok=placement.move_selected(target.position,target.support)
			if ok:
				moving_item=false
				_status="Item moved"
			else:_status=placement.last_error if not placement.last_error.is_empty() else "Tap a valid support surface"
		else:
			var selected:String=placement.select_at(rig,where,multi_select)
			if not selected.is_empty():
				ok=true
				_status="Selected "+String(placement.get_selected_info().get("name",""))
			elif not multi_select and not placement.get_selection().is_empty():
				var target:Dictionary=placement.target_from_ray(rig,where)
				if not target.is_empty():ok=placement.move_selected(target.position,target.support)
				_status="Item moved" if ok else (placement.last_error if not placement.last_error.is_empty() else "Choose a valid support")
			else:_status="Choose an item or open the catalog"
		_edit_status()
		sound.feedback("place" if ok else "invalid",ok)
		return
	var actor:Node3D=room.get_character()
	if play and play.tap(ray_origin,ray_direction):
		hud.play_pad.dismiss()
		return
	var head:=actor.global_position+Vector3(0,.92*room.get_tall()+float(actor.get_meta("lift",0.)),0)
	var in_front:=maxf(0.,(head-ray_origin).dot(ray_direction))
	if rig.get("view_name")!="first" and in_front>0.0 and (ray_origin+in_front*ray_direction).distance_to(head)<.39*room.get_tall():
		if room.pet():sound.feedback("pet",true)
		return
	if play and play.town.on():
		hud.play_pad.dismiss()
		var ground:Variant=rig.ground_point(where)
		if ground is Vector3 and room.set_character_target(ground):sound.feedback("select")
		return
	if shell and placement._ray_hit(rig,where).is_empty():
		var dest=shell.destination(ray_origin,ray_direction)
		if dest>=0:
			go_to_room(dest)
			return
	var picked:String=placement.select_at(rig,where)
	if picked.is_empty() and play:hud.play_pad.dismiss()
	if not picked.is_empty():
		var item:Dictionary=placement.get_selected_info()
		if play and not play.seeking.is_empty():
			placement.clear_selection()
			play.tap_item(picked)
			return
		if play:play.tap_item.call_deferred(picked)
		if item.get("interactive","none")!="none":
			var ok:bool=placement.toggle_state()
			placement.clear_selection()
			sound.feedback("place" if ok else "invalid",ok)
			return
		if item.get("catalog","") in ["petal_bed","tea_table","window_bench"]:
			var action: String="tea" if item.catalog=="tea_table" else "nap"
			var def:Dictionary=Catalog.get_def(item.catalog)
			var center:=room.to_global(Vector3(item.x,0,item.z))
			var extent:Vector2=def.size*float(item.scale)*.5
			var accepted:bool=room.request_cozy_near(center,extent,float(item.yaw),action)
			placement.clear_selection()
			if accepted:
				hud.notify_status("Melody is finding a cozy spot")
				sound.feedback("select",true)
				return
		placement.clear_selection()
		if play:
			sound.feedback("select",true)
			return
	if playing or rig.get("view_name") in ["first","third"]:
		var point:Variant=rig.ground_point(where)
		if point is Vector3 and room.set_character_target(point):
			sound.feedback("select")

## Starts the game again, with what is on the phone now.
func restart()->void:
	_save_room(false)
	play.store.save()
	get_tree().reload_current_scene.call_deferred()

## True when the point is on Melody herself.
func _over_her(where:Vector2)->bool:
	if rig.view_name in ["first","free"]:return false
	var from:=rig.project_ray_origin(where)
	var way:=rig.project_ray_normal(where)
	var tall:float=room.get_tall()
	var low:Vector3=room.get_character().global_position+Vector3(0,.15*tall,0)
	var near:=Geometry3D.get_closest_points_between_segments(low,low+Vector3(0,.95*tall,0),from,from+way*40.)
	return near[0].distance_to(near[1])<.33*tall

func _press(where:Vector2)->void:
	_hold=.42 if play and not editing and not _studio_active and _over_her(where) else 0.
	_hold_at=where

func _holding(dt:float)->void:
	if _hold<=0.:return
	if gesture_cancelled or mouse_drag or touches.size()!=1 and not mouse_active:
		_hold=0.
		return
	_hold-=dt
	if _hold>0.:return
	touches.clear()
	touch_start.clear()
	gesture_cancelled=true
	mouse_active=false
	var pad:Control=hud.play_pad
	pad.wheel.open(pad.get_global_transform().affine_inverse()*_hold_at)

func go_to_room(dest:int)->bool:
	_leave_photo_stage()
	var view:String=rig.view_name
	_commit_plan(House.pack(_capture_state()),dest)
	cottage_panel.hide()
	_set_edit(false)
	if view in ["first","third"]:_set_view(view)
	var there:bool=int(cottage.active)==dest
	hud.notify_status(cottage.rooms[dest].kind if there else "Room change failed")
	return there

func move_into(plan:String)->void:
	_leave_photo_stage()
	if _dirty and not world_save.get_active_id().is_empty() and not _save_room(false):
		hud.notify_status("Save your current room before moving")
		return
	_arrive_in(world_save.create_house(Houses.PLANS[plan][0],Houses.plan(plan)),Houses.PLANS[plan][0])

## A friend's room or home, opened as a world of its own. She keeps her own look.
func move_to_state(name_:String,state:Dictionary)->bool:
	_leave_photo_stage()
	if _dirty and not world_save.get_active_id().is_empty() and not _save_room(false):
		hud.notify_status("Save your current room before moving")
		return false
	var own:=_capture_state()
	for key in ["settings","character_design","atelier_looks","wardrobe","idle","mood","locomotion","autonomy"]:
		if own.has(key):state[key]=own[key]
	return _arrive_in(world_save._new_world(name_,state),name_)

func _arrive_in(id:String,name_:String)->bool:
	var good:=not id.is_empty() and _switch_world(id)
	hud.notify_status("Welcome home to the %s"%name_ if good else "The house could not be built")
	return good

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		if is_instance_valid(hud):hud.stick.release()
		if is_instance_valid(room):room.steer(Vector2.ZERO)
		touches.clear()
		touch_start.clear()
		gesture_cancelled = true
		mouse_active = false
	if what == NOTIFICATION_APPLICATION_PAUSED and is_instance_valid(room) and not _app_paused:
		_app_paused = true
		if play:play.store.save()
		if not pending_sticker.is_empty():
			_cancel_placement()
		if _dirty:
			_save_room(false)
		room.set_process(false)
		sound.set_paused(true)
	if what == NOTIFICATION_APPLICATION_RESUMED and is_instance_valid(room) and _app_paused:
		_app_paused = false
		room.set_process(not house_view)
		sound.set_paused(false)
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_instance_valid(hud):
		if house_view:
			_close_house(-1)
			return
		if not hud.call("close_menu"):
			if editing:
				if not pending_catalog.is_empty() or moving_item or not pending_sticker.is_empty():
					_cancel_placement()
				else:
					_set_edit(false)
			else:
				hud.call("open_menu")
	if what == NOTIFICATION_WM_CLOSE_REQUEST and _dirty:
		_save_room(false)

## A finger that holds a toy belongs to the toy until it lets go.
func _toy_event(event:InputEvent)->bool:
	if play==null or play.toys.held==null and play.pets._finger==-9:return false
	var toys:Node3D=play.toys if play.toys.held else play.pets
	if event is InputEventScreenDrag and event.index==toys._finger or event is InputEventMouseMotion and toys._finger==-2:
		toys.drag(rig,event.position,event.relative)
	elif event is InputEventScreenTouch and event.index==toys._finger and not event.pressed or event is InputEventMouseButton and toys._finger==-2 and event.button_index==MOUSE_BUTTON_LEFT and not event.pressed:
		toys.drop()
	else:return false
	get_viewport().set_input_as_handled()
	return true

func _input(event: InputEvent) -> void:
	if house_view:return
	if _toy_event(event):return
	if cottage_panel and cottage_panel.visible:return
	# A second pointer can open the notebook during a world gesture. Never let
	# its remaining captured drag/release rotate or move behind the modal.
	if is_instance_valid(hud) and hud.call("is_menu_open"):
		touches.clear()
		touch_start.clear()
		gesture_cancelled = true
		mouse_active = false
		return
	# Capture the continuation of a gesture started in world space.
	if event is InputEventScreenDrag and touches.has(event.index):
		_unhandled_input(event)
	elif event is InputEventScreenTouch and not event.pressed and touches.has(event.index):
		_unhandled_input(event)
	elif event is InputEventMouseMotion and mouse_active:
		_unhandled_input(event)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed and mouse_active:
		_unhandled_input(event)

func _unhandled_input(event: InputEvent) -> void:
	if house_view:
		if event.is_action_pressed("ui_cancel"):_close_house(-1)
		get_viewport().set_input_as_handled()
		return
	if cottage_panel and cottage_panel.visible:
		if event.is_action_pressed("ui_cancel"):
			cottage_panel.hide()
			get_viewport().set_input_as_handled()
		return
	if _app_paused:
		return
	if event.is_action_pressed("ui_cancel"):
		if hud.has_method("close_menu") and hud.call("close_menu"):
			get_viewport().set_input_as_handled()
		elif editing:
			if not pending_catalog.is_empty() or moving_item or not pending_sticker.is_empty():
				_cancel_placement()
			else:
				_set_edit(false)
			get_viewport().set_input_as_handled()
		return
	if is_instance_valid(hud) and hud.call("is_menu_open"):
		return
	if play and not editing and rig.view_name!="free" and touches.is_empty() and (event is InputEventScreenTouch and event.pressed or event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and not mouse_active):
		var finger:int=event.index if event is InputEventScreenTouch else -2
		if not play.magic.aiming and (play.toys.grab(rig,event.position,finger) or play.pets.grab(rig,event.position,finger)):
			get_viewport().set_input_as_handled()
			return
	if event is InputEventScreenTouch:
		if event.pressed:
			if touches.is_empty():
				gesture_cancelled = false
			touches[event.index] = event.position
			touch_start[event.index] = event.position
			if touches.size()==1:_press(event.position)
			if touches.size() > 1:
				placement.clear_preview()
				gesture_cancelled = true
			elif editing and pending_catalog!="":placement.preview_item(rig,event.position,pending_catalog)
		else:
			if touches.has(event.index):
				var start: Vector2 = touch_start[event.index]
				placement.clear_preview()
				if not gesture_cancelled and not event.canceled and (event.position.distance_to(start) < 12.0 or pending_catalog!=""):
					_tap(event.position)
				touches.erase(event.index)
				touch_start.erase(event.index)
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and touches.has(event.index):
		var previous: Vector2 = touches[event.index]
		var positions := touches.values()
		touches[event.index] = event.position
		if touches.size()==1 and not gesture_cancelled and pending_catalog!="":
			placement.preview_item(rig,event.position,pending_catalog)
			get_viewport().set_input_as_handled()
			return
		if event.position.distance_to(touch_start[event.index]) >= 12.0:
			gesture_cancelled = true
		if touches.size() == 1:
			if gesture_cancelled:
				rig.call("orbit", event.position - previous)
		elif touches.size() == 2:
			var now := touches.values()
			var old_a: Vector2 = positions[0]
			var old_b: Vector2 = positions[1]
			var new_a: Vector2 = now[0]
			var new_b: Vector2 = now[1]
			var old_distance := old_a.distance_to(old_b)
			var new_distance := new_a.distance_to(new_b)
			if old_distance > 8.0 and new_distance > 8.0:
				rig.call("zoom", log(new_distance / old_distance) / 0.14)
				rig.call("pan", ((new_a + new_b) - (old_a + old_b)) * 0.5)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			rig.call("zoom", 1.0)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			rig.call("zoom", -1.0)
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				mouse_start = event.position
				_press(event.position)
				mouse_last = event.position
				mouse_drag = false
				mouse_active = true
				if pending_catalog!="":placement.preview_item(rig,event.position,pending_catalog)
			elif mouse_active:
				placement.clear_preview()
				if pending_catalog!="" or (not mouse_drag and event.position.distance_to(mouse_start) < 12.0):
					_tap(event.position)
				mouse_active = false
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and mouse_active:
		if pending_catalog!="":
			placement.preview_item(rig,event.position,pending_catalog)
			get_viewport().set_input_as_handled()
			return
		if event.position.distance_to(mouse_start) >= 12.0:
			mouse_drag = true
		if mouse_drag:
			rig.call("orbit", event.position - mouse_last)
		mouse_last = event.position
		get_viewport().set_input_as_handled()

const House=preload("res://core/cottage.gd")
const Shell=preload("res://scene/cottage_shell.gd")
const CottagePanel=preload("res://ui/cottage_panel.gd")
var cottage:Dictionary={}
var cottage_panel:CottagePanel
var shell:Shell

func _start_cottage():
	cottage_panel=CottagePanel.new()
	add_child(cottage_panel)
	cottage_panel.overview_requested.connect(_open_house)
	cottage_panel.requested.connect(_commit_plan)
	cottage_panel.inventory.connect(_inventory)
	cottage_panel.palette_requested.connect(_palette_requested)
	cottage_panel.finish_requested.connect(func(all_items,index):
		if placement.finish_action("room_finish" if all_items else "finish",index):
			_mark_dirty()
			cottage_panel.plan=House.pack(_capture_state())
			cottage_panel.hint.text="Finish applied"
		else:cottage_panel.hint.text=placement.last_error)
	cottage_panel.cutaway_changed.connect(func(open):
		if shell:shell.cutaway(open))
	cottage_panel.visibility_changed.connect(func():
		if shell and not cottage_panel.visible:shell.cutaway(true))

func _show_cottage():
	_cancel_placement()
	cottage_panel.palettes=saved_palettes
	cottage_panel.present(House.pack(_capture_state()),placement.get_selected_info())

func _install_house(state:Dictionary):
	placement.clear_preview()
	saved_palettes=state.get("palettes",[]).duplicate(true)
	cottage=state.get("cottage",{}).duplicate(true)
	rig.room_margin=House.margin(cottage,int(cottage.get("active",0)))
	if shell:
		room.remove_child(shell)
		shell.queue_free()
		shell=null
	room.set_custom_shell(false)
	placement.protected_ids=[]
	if cottage.is_empty():return
	var current:Dictionary=cottage.rooms[int(cottage.active)]
	placement.protected_ids=current.storage.keys()
	if current.template=="furnished":return
	room.set_custom_shell(true)
	shell=Shell.new()
	shell.visibility_modes=_room_surfaces()
	room.add_child(shell)
	shell.build(cottage)

func _commit_plan(h:Dictionary,target:int):
	if not House.valid(h) or target<0 or target>=h.rooms.size():return
	for i in h.rooms.size():
		if not placement.fits_doors(h.rooms[i].layout,House.thresholds(h,i)):
			cottage_panel.hint.text="Move furniture away from the doorway in "+h.rooms[i].kind
			return
	_leave_photo_stage()
	if not _save_room(false):
		cottage_panel.hint.text="Could not save the current room."
		return
	var previous=_capture_state()
	var history:Dictionary=placement.capture_editor_history()
	var next=House.unpack(previous,h,target)
	if not _apply_world_data(next):
		cottage_panel.hint.text="That arrangement does not fit."
		return
	if not _save_room(false):
		_apply_world_data(previous)
		placement.restore_editor_history(history)
		_set_edit(true)
		cottage_panel.hint.text="Could not save. Reverted changes."
		return
	_set_edit(true)
	_show_cottage()

func _inventory(owner:String,item:String,retrieve:bool):
	var h=House.pack(_capture_state())
	var r:Dictionary=h.rooms[h.active]
	var bin:Array=r.storage.get(owner,[])
	var container:Dictionary=placement._find(r.layout,owner)
	if container.is_empty() or not container.state or Catalog.get_def(container.catalog).interactive!="drawer":return
	var compartment="tray_"+str(int(container.get("tray",0)))
	if retrieve:
		var record:Dictionary=placement._find(bin,item)
		if record.is_empty() or record.group not in ["",compartment]:return
		bin.erase(record)
		record.group=""
		record.id=placement._next_id("i",r.layout)
		r.layout.append(record)
		var found=false
		for x in range(-6,7):
			for z in range(-4,5):
				record.x=x*.5
				record.z=z*.5
				if not placement._canonical(r.layout,false).is_empty():
					found=true
					break
			if found:break
		if not found:
			cottage_panel.hint.text="Clear a floor space first."
			return
	else:
		var record:Dictionary=placement._find(r.layout,item)
		if record.is_empty() or item==owner:return
		var spec:Dictionary=Catalog.get_def(record.catalog)
		if record.get("locked",false) or spec.mount!="table" or spec.interactive=="drawer" or bin.size()>=12 or r.layout.any(func(row):return row.support==item):
			cottage_panel.hint.text="Choose a loose tabletop item. Each container holds 12."
			return
		r.layout.erase(record)
		record.id=placement._next_id("bin",bin)
		record.support="floor"
		record.y=.045
		record.group=compartment
		bin.append(record)
	if bin.is_empty():r.storage.erase(owner)
	else:r.storage[owner]=bin
	_commit_plan(h,h.active)

var saved_palettes:Array=[]
func _palette_requested(index:int,whole:bool):
	if index==-1:
		var colors:Array=placement.capture_palette()
		if colors.is_empty() or colors in saved_palettes or saved_palettes.size()>=12:return
		saved_palettes.append(colors)
	elif index<0:
		saved_palettes.remove_at(-index-2)
	elif not placement.apply_palette(saved_palettes[index],whole):
		cottage_panel.hint.text=placement.last_error
		return
	_mark_dirty()
	cottage_panel.plan=House.pack(_capture_state())
	cottage_panel.refresh()

const HouseView=preload("res://scene/house_view.gd")
var house_view:HouseView
var house_from_editor:=false
var surface_preferences:Dictionary={}
var surface_plan:Array=[]

func _house_modes(h:Dictionary)->Dictionary:
	var signature=[world_save.get_active_id()]
	for r in h.rooms:signature.append([r.kind,r.x,r.z])
	if signature!=surface_plan:
		surface_preferences={}
		surface_plan=signature
	return surface_preferences

func _room_surfaces()->Dictionary:
	# The outside and walking presets should never obscure the room editor.
	var prefs=_house_modes(cottage)
	var surfaces:Dictionary=prefs.get(int(cottage.active),{})
	return {} if prefs.get("closed",false) or surfaces.get(4)==2 else surfaces.duplicate()

func _open_house():
	if play:play.town.leave()
	if house_view:return
	house_from_editor=cottage_panel.visible
	if cottage.is_empty() and not house_from_editor:
		hud.new_cottage_dialog()
		return
	var h=House.pack(_capture_state())
	house_view=HouseView.new()
	add_child(house_view)
	if not house_view.build(h,placement,_house_modes(h),options):
		house_view.queue_free()
		house_view=null
		hud.notify_status("Could not assemble this floor plan")
		return
	house_view.finished.connect(_close_house)
	touches.clear()
	touch_start.clear()
	mouse_active=false
	room.steer(Vector2.ZERO)
	room.set_process(false)
	room.hide()
	hud.hide()
	cottage_panel.hide()

func _close_house(target:int):
	if not house_view:return
	var plan=house_view.plan
	remove_child(house_view)
	house_view.queue_free()
	house_view=null
	rig.make_current()
	room.show()
	room.set_process(not _app_paused)
	hud.show()
	if shell:shell.visibility_modes=_room_surfaces()
	if target>=0:
		if target!=int(plan.active):
			_commit_plan(plan,target)
			if cottage.is_empty() or int(cottage.active)!=target:
				hud.notify_status("Could not enter that room")
				return
		cottage_panel.hide()
		_set_edit(false)
	elif house_from_editor:_show_cottage()
