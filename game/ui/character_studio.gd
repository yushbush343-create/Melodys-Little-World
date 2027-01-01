extends "res://ui/stitch_studio.gd"
## Character Studio tailors the one actual personal hero, never a duplicate actor.
signal character_model_requested(id:String)
signal character_shape_requested(id:String,amount:float)
signal character_shapes_reset_requested
signal character_idle_requested(id:String)
signal character_emote_requested(id:String)
signal character_mood_requested(id:String)
signal character_emote_stop_requested
signal character_locomotion_requested(id:String)
signal character_jump_requested
signal character_studio_changed(active:bool)
signal character_autonomy_requested(kind:String,enabled:bool)

const CHARACTER_PAGES:=["character","character_shapes","character_shape","character_reset","character_motion","character_idles","character_emotes","character_moods","character_movement","character_autonomy"]
const Motion=preload("res://scene/character_motion.gd")
var _movements:Array=Motion.get_locomotion_options()
var _studio_active:=false
var _gameplay_active:=false
var _models:Array=[]
var _shape_defs:Array=[]
var _appearance:Dictionary={}
var _idles:Array=[]
var _emotes:Array=[]
var _moods:Array=[]
var _motion:Dictionary={}
var _shape:Dictionary={}
var _fit:FitSlider
var _fit_value:Label
var _fit_label:Label
var _fit_note:Label
var _fit_max_note:Label
var _section_label:Label
var _entry_info:Dictionary={}

## Native HSlider keeps its keyboard accessibility. Its raw touch route works
## with emulate_mouse_from_touch disabled; no stalling other room gestures.
class FitSlider extends HSlider:
	signal committed(value:float)
	var finger:=-1
	var prior:=0.
	var mouse_drag:=false
	func _ready()->void:
		mouse_filter=Control.MOUSE_FILTER_STOP
		focus_mode=Control.FOCUS_ALL
		drag_started.connect(func():mouse_drag=true)
		drag_ended.connect(func(changed):
			mouse_drag=false
			if changed and finger<0:committed.emit(value))
		value_changed.connect(func(v):
			if finger<0 and not mouse_drag:committed.emit(v))
	func set_position_value(pos:Vector2)->void:
		var fraction:=clampf((pos.x-14.)/maxf(1.,size.x-28.),0.,1.)
		value=clampf(min_value+snappedf(fraction*(max_value-min_value),step),min_value,max_value)
	func _gui_input(e:InputEvent)->void:
		if e is InputEventScreenTouch:
			if e.pressed and finger<0:
				finger=e.index
				prior=value
				grab_focus()
				set_position_value(e.position)
			elif not e.pressed and e.index==finger:
				if e.canceled:
					value=prior
					finger=-1
				else:
					set_position_value(e.position)
					finger=-1
					if not is_equal_approx(prior,value):committed.emit(value)
			accept_event()
		elif e is InputEventScreenDrag:
			if e.index==finger:set_position_value(e.position)
			accept_event()

func set_character_context(models:Array,shape_controls:Array,appearance:Dictionary,idles:Array,emotes:Array,moods:Array,animation:Dictionary)->void:
	var old_model:=_active_model()
	var schema_changed:=_models!=models or _shape_defs!=shape_controls or _idles!=idles or _emotes!=emotes or _moods!=moods
	_models=models.duplicate(true)
	_shape_defs=shape_controls.duplicate(true)
	_appearance=appearance.duplicate(true)
	_idles=idles.duplicate(true)
	_emotes=emotes.duplicate(true)
	_moods=moods.duplicate(true)
	_motion=animation.duplicate(true)
	if visible and _mode in CHARACTER_PAGES:
		if _mode=="character_shape":
			var id:=str(_shape.get("id",""))
			var found:=false
			for field:Dictionary in _shape_defs:
				if str(field.get("id",""))==id:
					_shape=field.duplicate(true)
					found=true
					break
			if not found or old_model!=_active_model():
				# A remote/load-driven profile change must not apply an old draft
				# to the new look. Normal in-studio edits preserve the gesture.
				_show("character_shapes")
				return
		if schema_changed and _mode!="character_shape":_rebuild_preserving_scroll()
		else:_refresh_character()

func open_panel(mode:String,bounds:Rect2,unit:float)->void:
	var was_active:=_studio_active
	_gameplay_active=mode=="play_motion"
	_studio_active=not _gameplay_active and mode in CHARACTER_PAGES
	_shape={}
	super.open_panel("character_motion" if _gameplay_active else mode,bounds,unit)
	if was_active!=_studio_active:character_studio_changed.emit(_studio_active)

func dismiss()->void:
	var was_active:=visible and _studio_active
	_studio_active=false
	_gameplay_active=false
	super.dismiss()
	if was_active:character_studio_changed.emit(false)

func arrange(bounds:Rect2,unit:float)->void:
	super.arrange(bounds,unit)
	if not _studio_active or not bounds.has_area():return
	# Preserve live model staging on the right at all ordinary landscape
	# aspects, while retaining the full-screen modal input shield.
	var logical_w:=bounds.size.x/_panel_scale
	if logical_w>=450:
		_panel.size.x=minf(340.,logical_w*.70)
		_panel.position.x=bounds.position.x+8.*_panel_scale
		_shade.color=Color(.25,.12,.18,.0)
		_layout()

func _clear_panel()->void:
	_fit=null
	_fit_value=null
	_fit_label=null
	_fit_note=null
	_fit_max_note=null
	_section_label=null
	_entry_info.clear()
	super._clear_panel()

func _default_model()->String:
	for row:Dictionary in _models:
		if str(row.get("id",""))=="original":return "original"
	return str(_models[0].get("id","")) if not _models.is_empty() else ""

func _active_model()->String:return str(_appearance.get("model",_default_model()))

func _shape_amount(def:Dictionary)->float:
	return float(_appearance.get("shapes",{}).get(str(def.get("id","")),def.get("default",1.)))

func _option_name(row:Dictionary)->String:return str(row.get("name",row.get("label",row.get("id","Choice"))))

func _option_label(rows:Array,id:String,fallback:="None")->String:
	for row:Dictionary in rows:
		if str(row.get("id",""))==id:return _option_name(row)
	return fallback if id.is_empty() else id.capitalize()

func _option_value(def:Dictionary,value:float)->String:
	var precision:=0
	var step:float=absf(float(def.get("step",.01)))
	while precision<3 and not is_equal_approx(step*pow(10.,precision),roundf(step*pow(10.,precision))):precision+=1
	return ("%.*f"%[precision,value])+("°" if str(def.get("id","")) in ["ear_spread","ear_flop"] else "")

func _rebuild_preserving_scroll()->void:
	var scroll:=_scroller.scroll_vertical if is_instance_valid(_scroller) else 0
	_rebuild()
	if is_instance_valid(_scroller):
		_scroller.set_deferred("scroll_vertical",scroll)

func _book_header(title:String,back:String="")->void:
	if back.is_empty():
		_header(title)
	else:
		_back_header(title,func():_show(back))
	_title.add_theme_font_size_override("font_size",18)

func _studio_tabs(page:String)->void:
	_body_row(["looks","shape","wear","motion"],["Looks","Shape","Wear","Motion"],[func():_show("character"),func():_show("character_shapes"),func():_show("wardrobe"),func():_show("character_motion")],[page=="looks",page=="shape",page=="wear",page=="motion"])

func _entry(key:String,row:Dictionary,detail:String,on_choose:Callable,current:bool=false,swatch:="")->void:
	var b:=_make_entry(_option_name(row),detail,on_choose,current,swatch)
	_entry_rows[key]=[b]
	_entry_info[key]=row.duplicate(true)
	# Real descriptive rows wrap on narrow phones instead of hiding their
	# distinguishing detail behind a desktop-only hover tooltip.
	if _mode in ["character","character_idles","character_emotes","character_moods","character_movement"]:
		b.custom_minimum_size.y=84
		var line:=0
		for child in b.get_children():
			if child is Label:
				if line==1:
					child.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
					child.add_theme_font_size_override("font_size",13)
					child.max_lines_visible=3
					child.offset_top=28
					child.offset_bottom=80
				line+=1
			elif child is Panel:child.position.y=21
	# A real color chip (not invented model photography) is placed on the linen
	# ticket. The actual right-hand hero remains the only model preview.
	if not swatch.is_empty():
		for child in b.get_children():
			if child is Panel:
				child.add_theme_stylebox_override("panel",_box(Color("#F9DCE1"),THREAD,1))
				var paper:=TextureRect.new()
				paper.mouse_filter=Control.MOUSE_FILTER_IGNORE
				paper.texture=SWATCH_PAPER
				paper.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
				paper.size=Vector2(42,42)
				child.add_child(paper)
				var dyes:Array=[swatch]
				var palette:Dictionary=row.get("colors",{})
				for dye_key:String in ["bow","embroidery","patches"]:
					dyes.append(str(palette.get(dye_key,swatch)))
				for i in 4:
					var sample:=Panel.new()
					sample.mouse_filter=Control.MOUSE_FILTER_IGNORE
					sample.position=Vector2(6+15*(i%2),6+15*floori(float(i)/2.))
					sample.size=Vector2(14,14)
					var patch:=_box(Color(dyes[i]),Color("#936F86"),1)
					patch.set_corner_radius_all(3)
					sample.add_theme_stylebox_override("panel",patch)
					child.add_child(sample)

func _active_for(page:String)->String:
	match page:
		"character":return _active_model()
		"character_idles":return str(_motion.get("idle","upright"))
		"character_emotes":return str(_motion.get("emote",""))
		"character_moods":return str(_motion.get("mood","neutral"))
		"character_movement":return str(_motion.get("locomotion","walk"))
	return ""

func _current_detail(row:Dictionary,page:String,active:bool)->String:
	var detail:=str(row.get("description",""))
	if page=="character_motion":
		match str(row.get("id","")):
			"idles":return "%d poses · %s"%[_idles.size(),_option_label(_idles,str(_motion.get("idle","upright")))]
			"emotes":return "%d little performances"%_emotes.size()
			"moods":return "%d moods · %s"%[_moods.size(),_option_label(_moods,str(_motion.get("mood","neutral")))]
			"movement":return "Walk, run, tiptoe, skip or jump"
			"autonomy":return "Choose what to vary while she wanders"
	elif page=="character":
		if active and detail.is_empty():return "Selected look"
	elif page=="character_shapes":
		return _option_value(row,_shape_amount(row))+"   ·   Adjust shape"
	elif page=="character_emotes":
		if active:return "Playing now"
		var seconds:=float(row.get("duration",0.))
		if seconds>0.:return ("%.1f s"%seconds)+("  ·  "+detail if not detail.is_empty() else "")
	elif active:return "Selected"+(" · "+detail if not detail.is_empty() else "")
	return detail if not detail.is_empty() else "Tap to try"

func _refresh_character()->void:
	if not is_instance_valid(_title):return
	var current:=_active_for(_mode)
	for id in _entry_info:
		var b:Button=_entry_rows[id][0]
		var row:Dictionary=_entry_info[id]
		var active:=str(id)==current
		_style(b,active)
		var detail:=_current_detail(row,_mode,active)
		var labels:=0
		for child in b.get_children():
			if child is Label:
				child.add_theme_color_override("font_color",PAPER if active else (INK if labels==0 else MUTED))
				if labels==1:child.text=detail
				labels+=1
		b.accessibility_name=_option_name(row)+(". Selected. " if active else ". ")+detail
		b.tooltip_text=b.accessibility_name
	if _mode=="character_shape" and is_instance_valid(_fit) and _fit.finger<0 and not _fit.mouse_drag:
		var minv:=float(_shape.get("min",0.))
		var maxv:=float(_shape.get("max",1.))
		_fit.min_value=minv
		_fit.max_value=maxv
		_fit.step=float(_shape.get("step",.01))
		_fit.set_value_no_signal(_shape_amount(_shape))
		_update_fit_value()
	if _mode=="character_emotes" and _buttons.has("stop_emote"):
		_buttons.stop_emote.disabled=current.is_empty()
	if _mode=="character_autonomy":
		for key:String in ["idle","emotes","movement"]:
			var b:Button=_buttons["auto_"+key]
			var enabled:=bool(_motion.get("autonomy",{}).get(key,false))
			var label:=str({"idle":"Idle poses","emotes":"Emotes","movement":"Movement"}[key])
			b.text=label+" · "+("On" if enabled else "Off")
			b.accessibility_name="Random "+label.to_lower()+", "+("on" if enabled else "off")
			b.tooltip_text=b.accessibility_name
			_style(b,enabled)
	if _mode=="character_movement" and _buttons.has("jump"):
		_buttons.jump.disabled=bool(_motion.get("jumping",false)) or _editing_camera or not bool(_motion.get("can_jump",true))
	if not is_instance_valid(_status):return
	match _mode:
		"character":
			_status.text="Current: "+_option_label(_models,_active_model(),"Choose a look")
		"character_shapes":
			_status.text="Shape tailoring affects this one Melody only."
		"character_idles":
			_status.text="Idle: "+_option_label(_idles,current)
		"character_emotes":
			_status.text="Choose an emote" if current.is_empty() else "Playing: "+_option_label(_emotes,current)
		"character_moods":
			_status.text="Mood: "+_option_label(_moods,current)
		"character_movement":
			_status.text="Close; Walk with Melody; tap a floor spot."
		"character_motion":
			_status.text="Pick an animation; return straight to the room." if _gameplay_active else "Try a motion on the real character."
		"character_autonomy":
			_status.text="Only active while Melody wanders." if bool(_motion.get("autonomous",false)) else "Applies when you let Melody wander."

func _choose_model(id:String)->void:
	get_viewport().set_input_as_handled()
	character_model_requested.emit(id)

func _open_shape(data:Dictionary)->void:
	_shape=data.duplicate(true)
	_show("character_shape")

func _request_shape(value:float)->void:
	if not _shape.is_empty():
		get_viewport().set_input_as_handled()
		character_shape_requested.emit(str(_shape.id),value)

func _update_fit_value()->void:
	if not is_instance_valid(_fit):return
	var amount:=_fit.value
	var def:=float(_shape.get("default",amount))
	_fit_value.text=_option_value(_shape,amount)
	_fit.accessibility_name=_option_name(_shape)+": "+_fit_value.text
	_fit_label.text="Original for this look · "+_option_value(_shape,def)
	_fit_note.text=_option_value(_shape,_fit.min_value)
	_fit_max_note.text=_option_value(_shape,_fit.max_value)
	_buttons.minus.disabled=amount<=_fit.min_value+_fit.step/2.
	_buttons.plus.disabled=amount>=_fit.max_value-_fit.step/2.
	_buttons.reset_shape.disabled=is_equal_approx(amount,def)

func _slider_controls()->void:
	_fit=FitSlider.new()
	_fit.min_value=float(_shape.get("min",0.))
	_fit.max_value=float(_shape.get("max",1.))
	_fit.step=float(_shape.get("step",.01))
	_fit.set_value_no_signal(_shape_amount(_shape))
	_fit.custom_minimum_size=Vector2(48,54)
	var track:=_box(Color("#E9D5D2"),THREAD,1)
	track.set_corner_radius_all(6)
	track.content_margin_top=5
	track.content_margin_bottom=5
	_fit.add_theme_stylebox_override("slider",track)
	var fill:=_box(Color("#C34F75"),THREAD,1)
	fill.set_corner_radius_all(6)
	_fit.add_theme_stylebox_override("grabber_area",fill)
	_fit.add_theme_stylebox_override("grabber_area_highlight",fill)
	var focus_ring:=_box(Color.TRANSPARENT,FOCUS,2)
	focus_ring.draw_center=false
	_fit.add_theme_stylebox_override("focus",focus_ring)
	var grabber:=Image.new()
	grabber.load_svg_from_string("<svg xmlns='http://www.w3.org/2000/svg' width='30' height='34' viewBox='0 0 30 34'><rect x='3' y='2' width='24' height='30' rx='9' fill='#F5AFC5' stroke='#845368' stroke-width='2'/><path d='M10 10V24 M15 10V24 M20 10V24' stroke='#943951' stroke-width='1.6' stroke-linecap='round'/></svg>")
	_fit.add_theme_icon_override("grabber",ImageTexture.create_from_image(grabber))
	_fit.add_theme_icon_override("grabber_highlight",ImageTexture.create_from_image(grabber))
	_panel.add_child(_fit)
	_fit_value=_label("",true)
	_fit_value.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_fit_value.add_theme_font_size_override("font_size",24)
	_fit_label=_label("")
	_fit_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_fit_note=_label("")
	_fit_max_note=_label("")
	_fit_max_note.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	_body_row(["minus","reset_shape","plus"],["−","Original","+"],[func():_request_shape(maxf(_fit.min_value,_fit.value-_fit.step)),func():_request_shape(float(_shape.default)),func():_request_shape(minf(_fit.max_value,_fit.value+_fit.step))])
	_buttons.minus.accessibility_name="Decrease "+_option_name(_shape)
	_buttons.plus.accessibility_name="Increase "+_option_name(_shape)
	_buttons.reset_shape.accessibility_name="Restore original "+_option_name(_shape)+" for this design"
	_fit.value_changed.connect(func(_v):_update_fit_value())
	_fit.committed.connect(_request_shape)
	_update_fit_value()

func _motion_list(rows:Array,page:String)->void:
	var current:=_active_for(page)
	_paged_list()
	for row:Dictionary in rows:
		var id:=str(row.get("id",""))
		var action:=func():
			get_viewport().set_input_as_handled()
			if _gameplay_active:dismiss()
			match page:
				"character_idles":character_idle_requested.emit(id)
				"character_emotes":character_emote_requested.emit(id)
				"character_moods":character_mood_requested.emit(id)
				"character_movement":character_locomotion_requested.emit(id)
		_entry(id,row,_current_detail(row,page,id==current),action,id==current)
	_status=_label("")

func _rebuild()->void:
	if not _mode in CHARACTER_PAGES:
		super._rebuild()
		if _studio_active and _mode=="wardrobe":
			# Existing wardrobe schema, dyes, slot shortcuts and reset unchanged.
			_button("back","Back","Return to character studio",func():_show("character"))
			_layout()
		return
	_clear_panel()
	_body_rows.clear()
	match _mode:
		"character":
			_book_header("Melody’s looks")
			_studio_tabs("looks")
			_section_label=_label("A look adds its matching outfit and dyes.")
			_section_label.add_theme_color_override("font_color",INK)
			_paged_list()
			for row:Dictionary in _models:
				var id:=str(row.get("id",""))
				var chip= row.get("swatch","#F5AFC5")
				var hex:String=str(chip) if chip is String else ("#"+chip.to_html(false) if chip is Color else "#F5AFC5")
				if _normalize_hex(hex).is_empty():hex="#F5AFC5"
				_entry(id,row,_current_detail(row,_mode,id==_active_model()),func():_choose_model(id),id==_active_model(),hex)
			_status=_label("")
		"character_shapes":
			_book_header("Shape tailoring")
			_studio_tabs("shape")
			_paged_list()
			for data:Dictionary in _shape_defs:
				_entry(str(data.id),data,_current_detail(data,_mode,false),func():_open_shape(data))
			_body_row(["dyes","reset_shapes"],["Color threads","Reset shapes"],[func():_open_wardrobe_parts("All","character_shapes"),func():_show("character_reset")])
			_status=_label("")
		"character_shape":
			_book_header(_option_name(_shape), "character_shapes")
			_slider_controls()
			_status=_label("Drag, release and see the real shape.")
		"character_reset":
			_book_header("Reset shapes?", "character_shapes")
			_status=_label("Keep this look and colors; restore its shape.")
			_body_row(["keep","confirm"],["Keep edits","Reset shapes"],[func():_show("character_shapes"),func():character_shapes_reset_requested.emit();_show("character_shapes")])
		"character_motion":
			_book_header("Motion notebook")
			if not _gameplay_active:_studio_tabs("motion")
			_paged_list()
			_entry("idles",{"id":"idles","name":"Idle poses"},"%d poses  ·  %s"%[_idles.size(),_option_label(_idles,str(_motion.get("idle","upright")))],func():_show("character_idles"))
			_entry("emotes",{"id":"emotes","name":"Emotes"},"%d little performances"%_emotes.size(),func():_show("character_emotes"))
			_entry("moods",{"id":"moods","name":"Mood"},"%d expressions  ·  %s"%[_moods.size(),_option_label(_moods,str(_motion.get("mood","neutral")))],func():_show("character_moods"))
			_entry("movement",{"id":"movement","name":"Movement"},"Walk, run, tiptoe, skip or jump",func():_show("character_movement"))
			if _gameplay_active:
				_entry("autonomy",{"id":"autonomy","name":"Autonomy"},"Choose what to vary while she wanders",func():_show("character_autonomy"))
			_status=_label("")
		"character_idles":
			_book_header("Idle poses","character_motion")
			_motion_list(_idles,_mode)
		"character_emotes":
			_book_header("Emote tin","character_motion")
			_motion_list(_emotes,_mode)
			_body_row(["stop_emote"],["Stop emote"],[func():
				if _gameplay_active:dismiss()
				character_emote_stop_requested.emit()])
		"character_moods":
			_book_header("Mood notebook","character_motion")
			_motion_list(_moods,_mode)
			_body_row(["neutral"],["Clear mood"],[func():
				if _gameplay_active:dismiss()
				character_mood_requested.emit("neutral")])
		"character_autonomy":
			_book_header("Wander settings","character_motion")
			for key:String in ["idle","emotes","movement"]:
				_body_row(["auto_"+key],[key.capitalize()],[func():
					get_viewport().set_input_as_handled()
					character_autonomy_requested.emit(key,not bool(_motion.get("autonomy",{}).get(key,false)))])
			_status=_label("")
		"character_movement":
			_book_header("Movement","character_motion")
			_motion_list(_movements,_mode)
			_body_row(["jump"],["Jump"],[func():
				if _gameplay_active:dismiss()
				character_jump_requested.emit()],[true])
	_refresh_character()
	_layout()

func _layout()->void:
	# A closed gameplay hub has no studio tabs. Main may immediately resize,
	# switch direct control or load a room; never layout disposed modal rows.
	if not visible:return
	if not _mode in CHARACTER_PAGES:
		super._layout()
		return
	if not is_instance_valid(_title):return
	super._layout()
	var w:=_panel.size.x
	var h:=_panel.size.y
	match _mode:
		"character":
			_place_row(_body_rows[0],64)
			_section_label.position=Vector2(10,116)
			_section_label.size=Vector2(w-20,22)
			_layout_scroll(140,h-36)
		"character_motion":
			if _gameplay_active:_layout_scroll(64,h-36)
			else:
				_place_row(_body_rows[0],64)
				_layout_scroll(118,h-36)
		"character_shapes":
			_place_row(_body_rows[0],64)
			_layout_scroll(118,h-90)
			_place_row(_body_rows[1],h-84)
		"character_shape":
			_fit_value.position=Vector2(12,66)
			_fit_value.size=Vector2(w-24,40)
			_fit_label.position=Vector2(12,106)
			_fit_label.size=Vector2(w-24,24)
			_fit.position=Vector2(16,134)
			_fit.size=Vector2(w-32,54)
			_fit_note.position=Vector2(12,187)
			_fit_note.size=Vector2((w-24)/2.,24)
			_fit_max_note.position=Vector2(w*.5,187)
			_fit_max_note.size=Vector2(w*.5-12,24)
			_place_row(_body_rows[0],h-84)
		"character_reset":_place_row(_body_rows[0],110)
		"character_idles":_layout_scroll(64,h-36)
		"character_autonomy":
			for i in _body_rows.size():_place_row(_body_rows[i],72+54*i)
		"character_emotes","character_moods","character_movement":
			_layout_scroll(64,h-90)
			_place_row(_body_rows[0],h-84)
