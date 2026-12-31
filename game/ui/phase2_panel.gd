extends "res://ui/phase1_panel.gd"
## Real wardrobe, item-part color and camera choices. No invented options/state.
signal wardrobe_choice_requested(slot:String,choice:String)
signal wardrobe_color_requested(part:String,color:String)
signal item_color_requested(part:String,color:String)
signal item_colors_reset_requested
signal wardrobe_reset_requested
signal camera_view_requested(view:String)
signal cozy_action_requested(action:String)

const THREADS := [
	["Berry","#C34F75"],["Blush","#F5AFC5"],["Vanilla","#FFF0D8"],["Honey","#EDC57C"],
	["Mint","#A5D5BA"],["Lilac","#BFA9E0"],["Sky","#A8CAE7"],["Cocoa","#76546D"]]
var _wardrobe_options:Array=[]
var _wardrobe_parts:Array=[]
var _wardrobe_state:Dictionary={}
var _slot:Dictionary={}
var _part:Dictionary={}
var _color_scope:="wardrobe"
var _current_camera:="dollhouse"
var _editing_camera:=false
var _color_value:=""
var _palette_page:=""
var _color_filter:="All"
var _parts_return:="wardrobe"
var _body_rows:Array=[]

func set_wardrobe_context(options:Array,parts:Array,state:Dictionary)->void:
	_wardrobe_options=options.duplicate(true)
	_wardrobe_parts=parts.duplicate(true)
	_wardrobe_state=state.duplicate(true)
	if visible and _mode in ["wardrobe","wardrobe_choices","wardrobe_parts","palette","reset_all"]:
		_refresh_authoritative()

func set_camera_context(view:String,editing:bool)->void:
	_current_camera=view
	_editing_camera=editing

func set_item_context(info:Dictionary)->void:
	_context=info.duplicate(true)
	if visible and _mode in ["item_parts","palette"] and _color_scope=="item":
		_refresh_authoritative()

func arrange(bounds:Rect2,unit:float)->void:
	super.arrange(bounds,unit)
	if not bounds.has_area():return
	# The live 3D room is the only wardrobe/color preview. On roomy landscape
	# keep the sewing sheet at the side and the scene brighter, while the
	# invisible modal shield still prevents taps passing through.
	var color_panel:=_mode in ["wardrobe","wardrobe_choices","wardrobe_parts","item_parts","palette","reset_all","item_reset_all"]
	var logical_w:float=bounds.size.x/_panel_scale
	if color_panel and logical_w>=700:
		_panel.size.x=minf(340,logical_w*.44)
		_panel.position.x=bounds.position.x+8*_panel_scale
		_shade.color=Color(.25,.12,.18,.12)
	else:
		_shade.color=Color(.25,.12,.18,.55)
	_layout()

func _refresh_authoritative()->void:
	get_viewport().set_input_as_handled()
	if _mode=="palette":
		_color_value=_part_color(_part)
		if is_instance_valid(_field):
			_field.text=_color_value
		_update_palette_state()
	elif _mode in ["wardrobe","wardrobe_choices","wardrobe_parts","item_parts"]:
		_rebuild()

func _show(page:String)->void:
	get_viewport().set_input_as_handled()
	_mode=page
	_rebuild()

func _body_row(ids:Array,caption:Array,actions:Array,selected:Array=[])->void:
	var row:Array=[]
	for i in ids.size():
		row.append(_button(str(ids[i]),str(caption[i]),str(caption[i]),actions[i],bool(selected[i]) if not selected.is_empty() else false))
	_body_rows.append(row)

func _back_header(title:String,back:Callable)->void:
	_header(title)
	_button("back","Back","Return to previous notebook page",back)

func _paged_list()->void:
	_make_scroll()
	_button("prev","Up","Scroll previous entries",func():_scroll(-1))
	_button("next","Down","Scroll more entries",func():_scroll(1))

func _choice_label(slot:Dictionary)->String:
	var id:=str(_wardrobe_state.get("choices",{}).get(str(slot.get("slot","")),"original"))
	for choice:Dictionary in slot.get("choices",[]):
		if str(choice.get("id",""))==id:
			return str(choice.get("name",id))
	return "Original"

func _make_entry(caption:String,details:String,callback:Callable,active:=false,color_hex:="")->Button:
	var b:=_list_button("",caption+". "+details,callback,active)
	b.custom_minimum_size=Vector2(48,58)
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_list.add_child(b)
	var x:=10.0
	if not color_hex.is_empty():
		var swatch:=Panel.new()
		swatch.mouse_filter=Control.MOUSE_FILTER_IGNORE
		swatch.add_theme_stylebox_override("panel",_box(Color(color_hex),THREAD,1))
		b.add_child(swatch)
		swatch.position=Vector2(8,8)
		swatch.size=Vector2(42,42)
		x=58.0
	for i in 2:
		var label:=Label.new()
		label.mouse_filter=Control.MOUSE_FILTER_IGNORE
		label.add_theme_font_override("font",TOOL_FONT)
		label.add_theme_font_size_override("font_size",16 if i==0 else 12)
		label.add_theme_color_override("font_color",PAPER if active else (INK if i==0 else MUTED))
		label.text=caption if i==0 else details
		label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		b.add_child(label)
		label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
		label.offset_left=x
		label.offset_right=-8
		label.offset_top=6+24*i
		label.offset_bottom=30+24*i
	return b

func _part_group(part:Dictionary)->String:
	var explicit:=str(part.get("group",part.get("slot","")))
	if not explicit.is_empty():
		for slot:Dictionary in _wardrobe_options:
			if str(slot.get("slot",""))==explicit:
				return str(slot.get("label",explicit.capitalize()))
		return explicit.capitalize()
	var id:=str(part.get("id",""))
	for slot:Dictionary in _wardrobe_options:
		var slot_id:=str(slot.get("slot",""))
		if not slot_id.is_empty() and id.begins_with(slot_id+"_") and (id.ends_with("_primary") or id.ends_with("_trim")):
			return str(slot.get("label",slot_id.capitalize()))
	return "Melody"

func _part_groups()->Array[String]:
	var groups:Array[String]=["All"]
	for part:Dictionary in _wardrobe_parts:
		var group:=_part_group(part)
		if not group in groups:
			groups.append(group)
	return groups

func _slot_group()->String:
	var label:=str(_slot.get("label",""))
	return label if label in _part_groups() else "All"

func _cycle_parts()->void:
	var groups:=_part_groups()
	_color_filter=groups[(groups.find(_color_filter)+1)%groups.size()]
	_show("wardrobe_parts")

func _open_wardrobe_parts(filter:String="All",back:String="wardrobe")->void:
	_color_scope="wardrobe"
	_color_filter=filter
	_parts_return=back
	_show("wardrobe_parts")

func _part_color(part:Dictionary)->String:
	var id:=str(part.get("id",""))
	var colors:Dictionary=_wardrobe_state.get("colors",{}) if _color_scope=="wardrobe" else _context.get("part_colors",{})
	return _normalize_hex(str(colors.get(id,part.get("default","#FFF0D8"))))

func _is_custom(part:Dictionary)->bool:
	var colors:Dictionary=_wardrobe_state.get("colors",{}) if _color_scope=="wardrobe" else _context.get("part_colors",{})
	return colors.has(str(part.get("id",""))) and not str(colors.get(str(part.get("id","")),"")).is_empty()

func _part_name(part:Dictionary)->String:
	return str(part.get("name",part.get("label",part.get("id","Part"))))

func _normalize_hex(raw:String)->String:
	var value:=raw.strip_edges().to_upper()
	if value.begins_with("#"):value=value.substr(1)
	if value.length()!=6:return ""
	for ch in value:
		if not ch in "0123456789ABCDEF":return ""
	return "#"+value

func _send_color(raw:String,reset:bool=false)->void:
	var value:=_normalize_hex(raw) if not reset else ""
	if not reset and value.is_empty():
		_status.text="Use six hex digits, for example #F5AFC5."
		return
	get_viewport().set_input_as_handled()
	var id:=str(_part.get("id",""))
	if _color_scope=="wardrobe":
		wardrobe_color_requested.emit(id,value)
	else:
		item_color_requested.emit(id,value)

func _linear_channel(v:float)->float:
	return v/12.92 if v<=.04045 else pow((v+.055)/1.055,2.4)

func _relative_luminance(color:Color)->float:
	return .2126*_linear_channel(color.r)+.7152*_linear_channel(color.g)+.0722*_linear_channel(color.b)

func _swatch_ink(fill:Color)->Color:
	var lum:=_relative_luminance(fill)
	var ink_lum:=_relative_luminance(INK)
	if (lum+.05)/(ink_lum+.05)>=4.5:
		return INK
	return Color.BLACK if (lum+.05)/.05>=1.05/(lum+.05) else Color.WHITE

func _update_palette_state()->void:
	if not is_instance_valid(_status):return
	var value:=_part_color(_part)
	_status.text="Current "+value+(" · Custom" if _is_custom(_part) else " · Original")
	for pair in THREADS:
		var key:=str(pair[0])
		if not _buttons.has(key):continue
		var b:Button=_buttons[key]
		var hex:=str(pair[1])
		var fill:=Color(hex)
		var ink:=_swatch_ink(fill)
		for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:
			b.add_theme_color_override(state,ink)
		var active:=hex.to_upper()==value.to_upper()
		b.add_theme_stylebox_override("normal",_box(fill,ink if active else THREAD,3 if active else 1))
		b.add_theme_stylebox_override("hover",_box(fill,ink,2))
		b.add_theme_stylebox_override("pressed",_box(fill,INK,2))
		b.text=key
		b.accessibility_name=key+" "+hex+(" selected" if active else "")

func _rebuild()->void:
	_clear_panel()
	_body_rows.clear()
	match _mode:
		"wardrobe":
			_header("Wardrobe")
			_body_row(["clothes","colors"],["Clothes","Color threads"],[func():_show("wardrobe"),func():_open_wardrobe_parts()],[true,false])
			_paged_list()
			for slot:Dictionary in _wardrobe_options:
				var id:=str(slot.get("slot",""))
				var title:=str(slot.get("label",id))
				var b:=_make_entry(title,"Wearing: "+_choice_label(slot),func():_slot=slot.duplicate(true);_show("wardrobe_choices"))
				_entry_rows[id]=[b]
			_body_row(["reset_all"],["Reset wardrobe"],[func():_show("reset_all")])
			_status=_label("")
			_status.text="Choose a slot; see changes on Melody."
		"wardrobe_choices":
			_back_header(str(_slot.get("label","Clothes")),func():_show("wardrobe"))
			_paged_list()
			var current:=str(_wardrobe_state.get("choices",{}).get(str(_slot.get("slot","")),"original"))
			for choice:Dictionary in _slot.get("choices",[]):
				var id:=str(choice.get("id",""))
				var title:=str(choice.get("name",id))
				var b:=_make_entry(title,"Wearing now" if id==current else ("Restore original garment" if id=="original" else "Try this on Melody"),func():
					get_viewport().set_input_as_handled()
					wardrobe_choice_requested.emit(str(_slot.get("slot","")),id),id==current)
				_entry_rows[id]=[b]
			if _slot_group()!="All":
				_body_row(["slot_colors"],["Colors for this slot"],[func():_open_wardrobe_parts(_slot_group(),"wardrobe_choices")])
			_status=_label("Wearing: "+_choice_label(_slot))
		"wardrobe_parts","item_parts":
			if _mode=="wardrobe_parts":
				_color_scope="wardrobe"
				_back_header("Color threads",func():_show(_parts_return))
				_body_row(["part_filter","part_all"],["All parts" if _color_filter=="All" else _color_filter,"Show all"],[_cycle_parts,func():_color_filter="All";_show("wardrobe_parts")])
				_buttons["part_filter"].accessibility_name="Color group "+_color_filter+", tap to cycle"
				_buttons["part_all"].disabled=_color_filter=="All"
			else:
				_color_scope="item"
				_header("Item colors")
			_paged_list()
			var parts:Array=_wardrobe_parts if _color_scope=="wardrobe" else _context.get("color_parts",[])
			var previous_group:=""
			var shown:=0
			for part:Dictionary in parts:
				var group:=_part_group(part) if _color_scope=="wardrobe" else ""
				if _color_scope=="wardrobe" and _color_filter!="All" and group!=_color_filter:
					continue
				if _color_scope=="wardrobe" and _color_filter=="All" and group!=previous_group:
					if _wardrobe_parts.size()>8:
						_tool_section(group)
					previous_group=group
				var id:=str(part.get("id",""))
				var value:=_part_color(part)
				shown+=1
				var b:=_make_entry(_part_name(part),value+(" · Custom" if _is_custom(part) else " · Original"),func():
					_part=part.duplicate(true)
					_palette_page=_mode
					_color_value=_part_color(part)
					_show("palette"),false,value if not value.is_empty() else "#FFF0D8")
				_entry_rows[id]=[b]
			if _mode=="item_parts":
				_body_row(["reset_item"],["Reset item colors"],[func():_show("item_reset_all")])
				_buttons["reset_item"].disabled=_context.get("part_colors",{}).is_empty()
			_status=_label("%d parts · choose a color thread"%shown)
			if parts.is_empty():
				_status.text="Select a compatible item first."
		"palette":
			_back_header(_part_name(_part),func():_show(_palette_page))
			for r in 2:
				var ids:Array=[];var captions:Array=[];var actions:Array=[]
				for i in range(r*4,r*4+4):
					var pair:Array=THREADS[i]
					ids.append(pair[0]);captions.append(pair[0])
					var value:=str(pair[1])
					actions.append(func():_send_color(value))
				_body_row(ids,captions,actions)
			_field=_line_edit("Custom hex #RRGGBB",_part_color(_part))
			_field.max_length=7
			_button("apply","Apply","Apply custom hex color",func():_send_color(_field.text))
			_body_row(["reset_part"],["Original color"],[func():_send_color("",true)])
			_status=_label("")
			_update_palette_state()
		"reset_all":
			_back_header("Reset wardrobe?",func():_show("wardrobe"))
			_status=_label("Restore every garment and color to original.")
			_body_row(["keep","confirm"],["Keep outfit","Reset all"],[func():_show("wardrobe"),func():
				get_viewport().set_input_as_handled()
				wardrobe_reset_requested.emit()
				_show("wardrobe")])
		"item_reset_all":
			_back_header("Reset item?",func():_show("item_parts"))
			_status=_label("Restore all parts of this selected item.")
			_body_row(["keep","confirm"],["Keep colors","Reset all"],[func():_show("item_parts"),func():
				get_viewport().set_input_as_handled()
				item_colors_reset_requested.emit()
				_show("item_parts")])
		"cameras":
			_header("Camera views")
			_body_row(["dollhouse","overhead"],["Dollhouse","Top view"],[func():_choose_camera("dollhouse"),func():_choose_camera("overhead")],[_current_camera=="dollhouse",_current_camera=="overhead"])
			_body_row(["first","third"],["First person","Third person"],[func():_choose_camera("first"),func():_choose_camera("third")],[_current_camera=="first",_current_camera=="third"])
			_body_row(["free","house"],["Free camera","Whole house"],[func():_choose_camera("free"),func():_choose_camera("house")],[_current_camera=="free",false])
			_buttons["free"].disabled=_editing_camera
			_buttons["first"].disabled=_editing_camera
			_buttons["third"].disabled=_editing_camera
			_status=_label("Arrange in dollhouse/top view" if _editing_camera else "First and third follow Melody")
		"cozy":
			_header("Time with Melody")
			_body_row(["greet","nap"],["Greet","Take a nap"],[func():_cozy("greet"),func():_cozy("nap")])
			_body_row(["wander"],["Let her wander"],[func():_cozy("wander")])
			for key in ["greet","nap","wander"]:
				_buttons[key].disabled=_editing_camera
			_status=_label("Finish arranging to spend time together" if _editing_camera else "No timer. Choose something cozy together.")
	_layout()

func _choose_camera(view:String)->void:
	get_viewport().set_input_as_handled()
	dismiss()
	camera_view_requested.emit(view)

func _cozy(action:String)->void:
	get_viewport().set_input_as_handled()
	dismiss()
	cozy_action_requested.emit(action)

func _layout()->void:
	if not is_instance_valid(_title):return
	var w:float=_panel.size.x
	var h:float=_panel.size.y
	var inner:=w-20
	_heading_mark.position=Vector2(10,18)
	_heading_mark.size=Vector2(34,30)
	_title.position=Vector2(50,10)
	var back_visible:=_buttons.has("back")
	if back_visible:
		_title.add_theme_font_size_override("font_size",17)
		_title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		_title.max_lines_visible=2
	_title.size=Vector2(w-(206 if back_visible else 140),48)
	_place(_buttons["close"],w-80,10,70)
	if back_visible:_place(_buttons["back"],w-146,10,60)
	if is_instance_valid(_status):
		_status.position=Vector2(10,h-30)
		_status.size=Vector2(inner,20)
	match _mode:
		"wardrobe":
			_place_row(_body_rows[0],64)
			_layout_scroll(118,h-90)
			_place_row(_body_rows[1],h-84)
		"wardrobe_choices":
			if _body_rows.is_empty():
				_layout_scroll(64,h-36)
			else:
				_layout_scroll(64,h-90)
				_place_row(_body_rows[0],h-84)
		"wardrobe_parts":
			_place_row(_body_rows[0],64)
			_layout_scroll(118,h-36)
		"item_parts":
			_layout_scroll(64,h-90)
			_place_row(_body_rows[0],h-84)
		"palette":
			_place_row(_body_rows[0],64)
			_place_row(_body_rows[1],118)
			_place(_field,10,172,inner-84)
			_place(_buttons["apply"],w-88,172,78)
			_place_row(_body_rows[2],226)
		"cameras","cozy":
			_place_row(_body_rows[0],64)
			_place_row(_body_rows[1],118)
			if _mode=="cameras":_place_row(_body_rows[2],172)
		"reset_all","item_reset_all":
			_place_row(_body_rows[0],118)

func _layout_scroll(top:float,bottom:float)->void:
	var w:=_panel.size.x
	_scroller.position=Vector2(10,top)
	_scroller.size=Vector2(w-75,bottom-top)
	_place(_buttons["prev"],w-58,top,48)
	_place(_buttons["next"],w-58,maxf(top+54,bottom-48),48)

func _place_row(nodes:Array,y:float)->void:
	var width:=(_panel.size.x-20-6*(nodes.size()-1))/nodes.size()
	for i in nodes.size():
		_place(nodes[i],10+i*(width+6),y,width)
