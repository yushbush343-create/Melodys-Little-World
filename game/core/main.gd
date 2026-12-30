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
const WardrobeScript = preload("res://scene/wardrobe.gd")

var room: Node3D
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

func _ready() -> void:
	Engine.max_fps = 60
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
	placement.changed.connect(_placement_changed)
	placement.selection_changed.connect(_edit_status)
	_apply_options(graphics.default_options(),false)
	_set_play(false)
	_refresh_catalog()
	_refresh_wardrobe()
	_refresh_world_ui()
	_load_room(false)
	_dirty=false
	_edit_status()

func _apply_options(value:Dictionary,mark_dirty:=true)->void:
	options=graphics.apply(value)
	rig.set_reduced_motion(bool(options.reduced_motion))
	room.set_reduced_motion(bool(options.reduced_motion))
	sound.apply(options)
	hud.set_settings(options)
	hud.set_diagnostics(graphics.get_diagnostics())
	if mark_dirty: _mark_dirty()

func _mark_dirty()->void:
	if _loading_world:return
	_dirty=true
	_save_delay=1.0

func _refresh_camera_obstacles()->void:
	if placement==null or not is_instance_valid(rig):return
	var boxes:Array[AABB]=room.get_static_camera_boxes()
	for row in placement.get_layout():
		var def:Dictionary=Catalog.get_def(row.catalog)
		if def.is_empty():continue
		var size:Vector2=def.size
		var bounds:=AABB(Vector3(-size.x*.5,0,-size.y*.5),Vector3(size.x,float(def.height),size.y))
		var xf:=Transform3D(Basis(Vector3.UP,deg_to_rad(float(row.yaw))).scaled(Vector3.ONE*float(row.scale)),Vector3(row.x,row.y,row.z))
		boxes.append(room.global_transform*xf*bounds)
	rig.set_obstacle_boxes(boxes)

func _placement_changed()->void:
	_refresh_camera_obstacles()
	_mark_dirty()
	_edit_status()

func _capture_state()->Dictionary:
	var state:Dictionary={"settings":options.duplicate(true),"layout":placement.get_layout(),"playing":_was_playing if editing else playing,"style":room_style.get_style(),"favorites":favorites.duplicate(),"template":room.get_template()}
	if wardrobe!=null:
		var look:Dictionary=wardrobe.get_state()
		if not look.is_empty():state["wardrobe"]=look
	return state

func _refresh_wardrobe()->void:
	if wardrobe==null or not is_instance_valid(hud):return
	room.refresh_character_render_layer()
	hud.set_wardrobe_context(wardrobe.get_options(),wardrobe.get_color_parts(),wardrobe.get_state())

func _wardrobe_choice(slot:String,choice:String)->void:
	var ok:bool=wardrobe.set_choice(slot,"original" if choice.is_empty() else choice)
	_refresh_wardrobe()
	if ok:
		_mark_dirty()
		sound.feedback("select")
	else:hud.notify_status("That accessory could not be applied")

func _wardrobe_color(part:String,color:String)->void:
	var ok:bool=wardrobe.set_color(part,color)
	_refresh_wardrobe()
	if ok:
		_mark_dirty()
		sound.feedback("select")
	else:hud.notify_status("Choose a valid six-digit color")

func _wardrobe_reset()->void:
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
			hud.set_room_name(w.name)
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

func _apply_world_data(state:Dictionary)->bool:
	# The old layout is recoverable and the active-slot pointer isn't changed
	# until the candidate is known spatially valid. Every layout reserves spawn.
	if state.is_empty():return false
	var previous:=_capture_state()
	var previous_history:Dictionary=placement.capture_editor_history()
	var character:Node3D=room.get_character()
	var previous_pose:=character.transform
	var was_editing:=editing
	pending_sticker.clear()
	_loading_world=true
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
	if not ok:
		placement.replace_layout([])
		room.set_template(previous.template)
		placement.set_style(previous.style)
		room_style.apply(previous.style)
		placement.replace_layout(previous.layout)
		placement.restore_editor_history(previous_history)
		wardrobe.set_state(previous.get("wardrobe",{}))
		_refresh_wardrobe()
		character.transform=previous_pose
		_loading_world=false
		editing=was_editing
		_edit_status()
		return false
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
	_loading_world=false
	_dirty=false
	_edit_status()
	return true

func _load_room(show_notice:=true)->bool:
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
	_refresh_world_ui()
	hud.notify_status("Room opened")
	return true

func _world_requested(action:String,id:String,name:String)->void:
	match action:
		"new","new_blank","new_furnished":
			if _dirty and not world_save.get_active_id().is_empty() and not _save_room(false):
				hud.notify_status("Save your current room before creating another")
				return
			var created:String=world_save.create_world(name,"furnished" if action=="new_furnished" else "blank")
			if created.is_empty():
				hud.notify_status("Enter a room name and try again")
			else:
				_switch_world(created)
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
	if not editing:_set_edit(true)
	pending_sticker.clear()
	placement.clear_selection()
	moving_item=false
	pending_catalog=id
	_status="Tap a surface to place %s"%d.name
	_edit_status()

func _cancel_placement()->void:
	pending_sticker.clear()
	pending_catalog=""
	moving_item=false
	_status="Choose a belonging or open the catalog"
	_edit_status()

func _toggle_edit()->void:
	_set_edit(not editing)

func _set_edit(value:bool)->void:
	if editing==value:return
	if value:
		if rig.get("view_name") in ["first","third"]:_set_view("dollhouse")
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
	if _dirty:
		_save_delay-=delta
		if _save_delay<=0.0:_save_room(false)
	if bool(options.get("diagnostics",false)):
		_diagnostics_delay-=delta
		if _diagnostics_delay<=0.0:
			_diagnostics_delay=.75
			hud.set_diagnostics(graphics.get_diagnostics())

func _set_view(view:String)->void:
	if editing and view in ["first","third"]:
		hud.notify_status("Finish arranging to explore with Melody")
		return
	if rig.switch_view(view):hud.set_view(view)

func _toggle_play()->void:
	if editing:return
	_set_play(not playing)
	_mark_dirty()

func _set_play(value:bool)->void:
	playing=value
	hud.set_playing(playing)
	room.set_playing(playing)

func _tap(where:Vector2)->void:
	if _app_paused:return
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
	var head:=actor.global_position+Vector3(0,.92,0)
	var in_front:=maxf(0.,(head-ray_origin).dot(ray_direction))
	if rig.get("view_name")!="first" and in_front>0.0 and (ray_origin+in_front*ray_direction).distance_to(head)<.39:
		if room.pet():sound.feedback("pet",true)
		return
	var picked:String=placement.select_at(rig,where)
	if not picked.is_empty():
		var item:Dictionary=placement.get_selected_info()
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
	if playing or rig.get("view_name") in ["first","third"]:
		var point:Variant=rig.ground_point(where)
		if point is Vector3 and room.set_character_target(point):
			sound.feedback("select")

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		touches.clear()
		touch_start.clear()
		gesture_cancelled = true
		mouse_active = false
	if what == NOTIFICATION_APPLICATION_PAUSED and is_instance_valid(room) and not _app_paused:
		_app_paused = true
		if not pending_sticker.is_empty():
			_cancel_placement()
		if _dirty:
			_save_room(false)
		room.set_process(false)
		sound.set_paused(true)
	if what == NOTIFICATION_APPLICATION_RESUMED and is_instance_valid(room) and _app_paused:
		_app_paused = false
		room.set_process(true)
		sound.set_paused(false)
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_instance_valid(hud):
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

func _input(event: InputEvent) -> void:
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
	if event is InputEventScreenTouch:
		if event.pressed:
			if touches.is_empty():
				gesture_cancelled = false
			touches[event.index] = event.position
			touch_start[event.index] = event.position
			if touches.size() > 1:
				gesture_cancelled = true
		else:
			if touches.has(event.index):
				var start: Vector2 = touch_start[event.index]
				if not gesture_cancelled and not event.canceled and event.position.distance_to(start) < 12.0:
					_tap(event.position)
				touches.erase(event.index)
				touch_start.erase(event.index)
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and touches.has(event.index):
		var previous: Vector2 = touches[event.index]
		var positions := touches.values()
		touches[event.index] = event.position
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
				mouse_last = event.position
				mouse_drag = false
				mouse_active = true
			elif mouse_active:
				if not mouse_drag and event.position.distance_to(mouse_start) < 12.0:
					_tap(event.position)
				mouse_active = false
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and mouse_active:
		if event.position.distance_to(mouse_start) >= 12.0:
			mouse_drag = true
		if mouse_drag:
			rig.call("orbit", event.position - mouse_last)
		mouse_last = event.position
		get_viewport().set_input_as_handled()
