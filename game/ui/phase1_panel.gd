extends "res://ui/phase0_menu.gd"
## Fabric-swatch catalog and local worlds. Each displayed row has a real ID.
signal catalog_item_requested(id: String)
signal favorite_toggled(id: String)
signal style_requested(style: String)
signal world_requested(action: String,id: String,name: String)
signal edit_action_requested(action: String)
signal item_colors_requested
signal stitch_studio_requested(mode:String)

var _defs: Array = []
var _favorites: Array = []
var _worlds: Array = []
var _active_world := ""
var _selected_world := ""
var _context: Dictionary = {}
var _mode := ""
var _category := "All"
var _filter_key:="category"
var _choosing:=false
var _favorite_only := false
var _search := ""
var _field: LineEdit
var _scroller: ScrollContainer
var _list: Container
const SWATCH_PAPER: Texture2D = preload("res://ui/swatch-paper.svg")
var _entry_rows: Dictionary = {}
var _body_controls: Array[Control] = []
var _icons: Dictionary = {}
const THUMB_ATLAS_PATH := "res://assets/catalog/thumbnails.png"
var _thumb_atlas: Texture2D
var _feedback := ""
var _template := "blank"
var _content_size := Vector2.ZERO
var _scroll_touch := -1
var _touch_start := Vector2.ZERO
var _scroll_start := 0
var _dragging := false

func open_panel(mode: String,bounds: Rect2,unit: float) -> void:
	_mode = mode
	_feedback = ""
	if mode == "worlds":
		_selected_world = _active_world
		_template = "blank"
	_clear_panel()
	show()
	arrange(bounds,unit)
	_rebuild()

func set_catalog(defs: Array,favorites: Array) -> void:
	_defs = defs.duplicate(true)
	_favorites = favorites.duplicate()
	if visible and _mode == "catalog":
		_refresh_catalog()

func set_worlds(worlds: Array,active: String) -> void:
	var active_changed := active != _active_world
	_worlds = worlds.duplicate(true)
	_active_world = active
	if active_changed or not _world_exists(_selected_world):
		_selected_world = active
	if visible and _mode == "worlds":
		_refresh_worlds()

func set_edit_context(info: Dictionary) -> void:
	_context = info.duplicate(true)

func set_status(text: String) -> void:
	_feedback = text
	if is_instance_valid(_status):
		_status.text = text

func arrange(bounds: Rect2,unit: float) -> void:
	_bounds = bounds
	if not bounds.has_area():
		return
	_panel_scale = minf(unit,minf(bounds.size.x / 340.0,bounds.size.y / 320.0))
	_panel.scale = Vector2.ONE * _panel_scale
	var logical_size := bounds.size / _panel_scale
	_panel.size = Vector2(minf(logical_size.x - 16,620),minf(logical_size.y - 16,386))
	_panel.position = bounds.position + (bounds.size - _panel.size * _panel_scale) / 2
	_layout()

func _clear_panel() -> void:
	_end_scroll_touch()
	for child in _panel.get_children():
		_panel.remove_child(child)
		child.queue_free()
	_buttons.clear()
	_entry_rows.clear()
	_preview_cards.clear()
	_body_controls.clear()
	_title = null
	_heading_mark = null
	_field = null
	_scroller = null
	_list = null
	_status = null

func _line_edit(placeholder: String,value: String) -> LineEdit:
	var field := LineEdit.new()
	field.text = value
	field.placeholder_text = placeholder
	field.accessibility_name = placeholder
	field.max_length = 80
	field.add_theme_font_override("font", TOOL_FONT)
	field.add_theme_font_size_override("font_size",16)
	field.add_theme_color_override("font_color",INK)
	field.add_theme_color_override("font_placeholder_color",MUTED)
	field.add_theme_stylebox_override("normal",_box(PAPER,THREAD,1))
	field.add_theme_stylebox_override("focus",_box(PAPER,FOCUS,2))
	field.virtual_keyboard_enabled = true
	# Raw screen touch does not focus LineEdit with mouse emulation disabled.
	# Explicitly enter editing, enabling the native Android keyboard.
	field.gui_input.connect(func(event: InputEvent):
		if event is InputEventScreenTouch:
			if event.pressed:
				field.grab_focus()
				field.edit()
				field.caret_column=field.text.length()
			field.accept_event())
	_panel.add_child(field)
	return field

func _header(text: String) -> void:
	_title = _label(text,true)
	_heading_mark = TextureRect.new()
	_heading_mark.texture = NOTEBOOK_MARK
	_heading_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_heading_mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_heading_mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_panel.add_child(_heading_mark)
	_button("close","Close","Return to room",func():
		get_viewport().set_input_as_handled()
		dismiss())

func _make_scroll() -> void:
	_scroller = ScrollContainer.new()
	_scroller.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroller.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_scroller.follow_focus = true
	_scroller.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.add_child(_scroller)
	if _mode=="catalog":
		var grid:=GridContainer.new()
		grid.columns=2 if _panel.size.x>=572 else 1
		grid.add_theme_constant_override("h_separation",7)
		grid.add_theme_constant_override("v_separation",6)
		_list=grid
	else:
		_list=VBoxContainer.new()
		_list.add_theme_constant_override("separation",6)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroller.add_child(_list)

func _rebuild() -> void:
	_clear_panel()
	match _mode:
		"catalog":
			_header("Fabric & furniture")
			_field = _line_edit("Search items",_search)
			_field.text_changed.connect(func(value): _search=value; _refresh_catalog())
			_button("category",_category,"Filter by category, collection, color or material",_choose_filter)
			_button("favorites","Favorites","Show favorite catalog items",func():
				get_viewport().set_input_as_handled()
				_favorite_only = not _favorite_only
				_refresh_catalog())
			_button("prev","Up","Scroll to previous items",func(): _scroll(-1))
			_button("next","Down","Scroll to more items",func(): _scroll(1))
			_make_scroll()
			_status = _label("")
			_refresh_catalog()
		"worlds":
			_header("My little worlds")
			_field = _line_edit("World name","")
			_field.max_length = 48
			_button("template","Blank bedroom","Choose new world template",func():
				_template={"blank":"furnished","furnished":"cottage","cottage":"blank"}[_template]
				_buttons["template"].text={"blank":"Blank bedroom","furnished":"Furnished","cottage":"Cottage"}[_template])
			_make_scroll()
			_button("prev","Up","Scroll previous worlds",func(): _scroll(-1))
			_button("next","Down","Scroll more worlds",func(): _scroll(1))
			_button("new","New","Create a local world",func(): _world_action("new"))
			_button("rename","Rename","Rename selected world",func(): _world_action("rename"))
			_button("select","Select","Select world by its ID",func(): _world_action("select"))
			_button("save","Save","Save active world",func(): _world_action("save"))
			_button("load","Load","Load selected world",func(): _world_action("load"))
			_status = _label("Stored only on this device")
			_refresh_worlds()
		"tools":
			_header("Arrangement tools")
			_make_scroll()
			_button("prev","Up","Scroll previous tools",func(): _scroll(-1))
			_button("next","Down","Scroll more tools",func(): _scroll(1))
			_status = _label("")
			_refresh_tools()
		"style":
			_header("Materials")
			_status = _label("Same geometry, four material finishes")
			var ids:Array[String]=["plush","clay","anime","toy"]
			var names:Array[String]=["Soft plush","Matte clay","Pastel anime","Miniature toy"]
			for i in ids.size():
				var key:String=ids[i]
				_button(key,names[i],"Apply "+names[i]+" style",func():_emit_style(key),str(_context.get("style","plush"))==key)
				var v:=TextureRect.new()
				var path:String="res://assets/catalog/style-"+key+".png"
				v.texture=load(path) if ResourceLoader.exists(path) else _motif({"id":key,"category":"Textiles","thumbnail_color":Color("#DDA6B2") if key=="plush" else Color("#D6B489")})
				v.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
				v.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				v.mouse_filter=Control.MOUSE_FILTER_IGNORE
				_panel.add_child(v)
				_body_controls.append(v)
	_layout()

func _layout() -> void:
	if not is_instance_valid(_title):
		return
	var w := _panel.size.x
	var h := _panel.size.y
	var inner := w-20
	_heading_mark.position = Vector2(10,18)
	_heading_mark.size = Vector2(34,30)
	_title.position = Vector2(50,10)
	_title.size = Vector2(w-140,48)
	_place(_buttons["close"],w-80,10,70)
	if is_instance_valid(_status):
		_status.position = Vector2(10,h-30)
		_status.size = Vector2(inner,20)
	match _mode:
		"catalog":
			var third := (inner-12)/3
			var wide:=w>=572.0
			var body_y := 172.0
			if wide:
				var category_width:=144.0
				var favorites_width:=136.0
				var search_width:=inner-category_width-favorites_width-12
				_place(_field,10,64,search_width)
				_place(_buttons["category"],16+search_width,64,category_width)
				_place(_buttons["favorites"],22+search_width+category_width,64,favorites_width)
				body_y=118.0
			else:
				_place(_field,10,64,inner)
				_place(_buttons["category"],10,118,third*1.5+3)
				_place(_buttons["favorites"],10+third*1.5+9,118,third*1.5+3)
			if _list is GridContainer:
				_list.columns=2 if wide else 1
			_scroller.position = Vector2(10,body_y)
			_scroller.size = Vector2(inner-55,h-body_y-36)
			_place(_buttons["prev"],w-58,body_y,48)
			_place(_buttons["next"],w-58,h-84,48)
		"worlds":
			_place(_field,10,64,inner-134)
			_place(_buttons["template"],w-138,64,128)
			_scroller.position = Vector2(10,118)
			_scroller.size = Vector2(inner-55,h-118-90)
			_place(_buttons["prev"],w-58,118,48)
			_place(_buttons["next"],w-58,h-132,48)
			var bw := (inner-24)/5
			var ids := ["new","rename","select","save","load"]
			for i in ids.size():
				_place(_buttons[ids[i]],10+i*(bw+6),h-84,bw)
		"tools":
			_scroller.position = Vector2(10,64)
			_scroller.size = Vector2(inner-55,h-100)
			_place(_buttons["prev"],w-58,64,48)
			_place(_buttons["next"],w-58,h-84,48)
		"style":
			var half := (inner-10)/2
			var cell_h:float=(h-100)/2
			var ids:Array[String]=["plush","clay","anime","toy"]
			for i in ids.size():
				var px:=10.0+(i%2)*(half+10)
				var py:=64.0+floorf(float(i)/2.0)*cell_h
				var preview:TextureRect=_body_controls[i]
				var ph:float=maxf(44,cell_h-48)
				if preview.texture.get_width()<100:
					preview.size=Vector2(60,minf(52,ph))
					preview.position=Vector2(px+(half-60)/2,py)
				else:
					preview.position=Vector2(px,py)
					preview.size=Vector2(half,ph)
				_place(_buttons[ids[i]],px,py+ph,half)

func _place(c: Control,x:float,y:float,w:float) -> void:
	c.position=Vector2(x,y)
	c.size=Vector2(w,48)

func _clear_list() -> void:
	if not is_instance_valid(_list):
		return
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	_entry_rows.clear()
	_preview_cards.clear()

func _categories() -> Array[String]:
	var names: Array[String] = ["All","Recent"]
	for d in _defs:
		var c := str(d.get("category","Other"))
		if not c in names:
			names.append(c)
	return names

func _choose_filter() -> void:
	get_viewport().set_input_as_handled()
	if _choosing:
		_refresh_catalog()
		return
	_choosing=true
	_clear_list()
	_buttons["category"].text="Back to items"
	_status.text="Choose one filter"
	var available={}
	for key in ["category","collection","hue","material"]:
		for d in _defs:
			if d.has(key):available[d[key]]=key
	for tag in ["All","Recent"]+available.keys():
		var label:String=available.get(tag,"").capitalize()
		var pick=_list_button((label+" · " if not label.is_empty() else "")+tag,tag,func():
			_category=tag
			_filter_key=available.get(tag,"category")
			_refresh_catalog(),tag==_category)
		pick.clip_text=true
		pick.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		_list.add_child(pick)
	_scroller.scroll_vertical=0

# Native ScrollContainer mouse-drag emulation is deliberately off. Track
# genuine screen drags in the list, suppress the button release only when
# movement exceeds the threshold, and leave a stationary tap native.
func _input(event:InputEvent) -> void:
	if not visible or not is_instance_valid(_scroller):
		return
	if event is InputEventScreenTouch:
		if event.pressed and _scroller.get_global_rect().has_point(event.position):
			_scroll_touch=event.index
			_touch_start=event.position
			_scroll_start=_scroller.scroll_vertical
			_dragging=false
		elif not event.pressed and event.index==_scroll_touch:
			if _dragging:
				_end_scroll_touch.call_deferred()
			else:
				_end_scroll_touch()
	elif event is InputEventScreenDrag and event.index==_scroll_touch:
		var distance:float=event.position.y-_touch_start.y
		if _dragging or absf(distance)>=8*_panel_scale:
			_dragging=true
			_scroller.scroll_vertical=_scroll_start-roundi(distance/_panel_scale)
			get_viewport().set_input_as_handled()

func _end_scroll_touch() -> void:
	_scroll_touch=-1
	_dragging=false

func _scroll(dir:int) -> void:
	_scroller.scroll_vertical += dir * int(maxf(56,_scroller.size.y-24))

func _catalog_matches(d:Dictionary) -> bool:
	if _favorite_only and not str(d.get("id","")) in _favorites:
		return false
	if _category=="Recent" and d.id not in _recent:return false
	if _category not in ["All","Recent"] and str(d.get(_filter_key,""))!=_category:
		return false
	var needle := _search.strip_edges().to_lower()
	return needle.is_empty() or needle in (str(d.get("name",""))+" "+str(d.get("id",""))+" "+str(d.get("category",""))+" "+str(d.get("mount",""))+" "+str(d.get("collection",""))+" "+str(d.get("hue",""))+" "+str(d.get("material",""))).to_lower()

func _list_button(text:String,hint:String,fn:Callable,active:bool=false) -> Button:
	var v := Button.new()
	v.text=text
	v.tooltip_text=hint
	v.accessibility_name=hint
	v.focus_mode=Control.FOCUS_ALL
	v.mouse_filter=Control.MOUSE_FILTER_STOP
	v.add_theme_font_override("font",TOOL_FONT)
	v.add_theme_font_size_override("font_size",15)
	v.custom_minimum_size=Vector2(48,52)
	v.pressed.connect(func():
		if _dragging:
			get_viewport().set_input_as_handled()
		else:
			fn.call())
	_style(v,active)
	return v


func _catalog_label(parent:Control,text:String,font_size:int,color:Color,top:float,height:float) -> Label:
	var label:=Label.new()
	label.text=text
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font",TOOL_FONT)
	label.add_theme_font_size_override("font_size",font_size)
	label.add_theme_color_override("font_color",color)
	label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	parent.add_child(label)
	label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	label.offset_left=70
	label.offset_right=-5
	label.offset_top=top
	label.offset_bottom=top+height
	return label

func _catalog_card(item:Button,d:Dictionary,title:String,mount:String) -> void:
	# An actual model thumbnail sits on a little sewn paper swatch. The whole
	# item still has one accessible hit target; all child visuals ignore touch.
	item.icon=_icons.get(d.id) if d.has("collection") else _motif(d)
	item.expand_icon=true
	item.add_theme_constant_override("icon_max_width",48)
	for state in ["icon_normal_color","icon_hover_color","icon_pressed_color","icon_focus_color","icon_hover_pressed_color"]:
		item.add_theme_color_override(state,Color.TRANSPARENT)
	item.custom_minimum_size=Vector2(110,76)
	item.text=""
	item.add_theme_stylebox_override("normal",_box(Color("#FFF2F3"),Color("#B78196"),1))
	item.add_theme_stylebox_override("hover",_box(Color("#FCE4E9"),JAM,2))
	item.add_theme_stylebox_override("pressed",_box(Color("#F3C6D1"),JAM,2))
	var patch:=TextureRect.new()
	patch.texture=SWATCH_PAPER
	patch.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	patch.stretch_mode=TextureRect.STRETCH_SCALE
	patch.mouse_filter=Control.MOUSE_FILTER_IGNORE
	item.add_child(patch)
	patch.position=Vector2(5,5)
	patch.size=Vector2(60,66)
	var art:=TextureRect.new()
	art.texture=item.icon
	if d.has("collection") and item.icon==null:_preview_cards[d.id]=art
	art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.mouse_filter=Control.MOUSE_FILTER_IGNORE
	patch.add_child(art)
	art.position=Vector2(3,3)
	art.size=Vector2(54,60)
	var size:Vector2=d.get("size",Vector2.ZERO)
	var interactive:=str(d.get("interactive","none"))
	var feature:=""
	if interactive=="lamp": feature=" · Lights up"
	elif interactive!="none": feature=" · Opens"
	var placement:=str(d.get("collection","On "+mount.to_lower()))+feature
	var dimensions:="%.2f x %.2f m"%[size.x,size.y] if size.x>0 and size.y>0 else "Original furnishing"
	_catalog_label(item,title,15,INK,6,23).name="ItemName"
	_catalog_label(item,placement,12,MUTED,30,19).name="ItemPlacement"
	_catalog_label(item,dimensions,11,MUTED,49,19).name="ItemFootprint"
	item.accessibility_name="Add "+title+". "+placement+". "+dimensions
	item.tooltip_text=item.accessibility_name

func _refresh_catalog() -> void:
	if not is_instance_valid(_list):
		return
	_clear_list()
	_choosing=false
	_buttons["category"].text = "All categories" if _category=="All" else _category
	_buttons["category"].accessibility_name="Category: "+_category+". Tap to filter."
	_buttons["favorites"].text = "Kept only" if _favorite_only else "All items"
	_buttons["favorites"].accessibility_name="Show only kept items" if not _favorite_only else "Show all items"
	_style(_buttons["favorites"],_favorite_only)
	var count:=0
	for d:Dictionary in _defs:
		if not _catalog_matches(d): continue
		var id:=str(d.get("id",""))
		if id.is_empty(): continue
		count+=1
		var row:=HBoxContainer.new()
		row.add_theme_constant_override("separation",5)
		row.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		_list.add_child(row)
		var title:=str(d.get("name",id))
		var mount:=str(d.get("mount","floor")).capitalize()
		var item:=_list_button(title+"  ·  "+mount,"Add "+title+" ("+mount+")",func():
			get_viewport().set_input_as_handled()
			dismiss()
			_recent.erase(id)
			_recent.push_front(id)
			if _recent.size()>20:_recent.pop_back()
			catalog_item_requested.emit(id))
		_catalog_card(item,d,title,mount)
		item.alignment=HORIZONTAL_ALIGNMENT_LEFT
		item.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		item.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		row.add_child(item)
		var fav:=_list_button("Kept" if id in _favorites else "Fav",("Remove favorite: " if id in _favorites else "Favorite: ")+title,func():
			get_viewport().set_input_as_handled()
			favorite_toggled.emit(id),id in _favorites)
		fav.custom_minimum_size=Vector2(48,76)
		fav.add_theme_font_size_override("font_size",14)
		row.add_child(fav)
		_entry_rows[id]=[item,fav]
	_status.text = "%d of %d items · tap the swatch to place" % [count,_defs.size()] if count else "No matching items. Try another search."
	if count == 0:
		var label:=_label("No items",false)
		_panel.remove_child(label)
		_list.add_child(label)
		label.custom_minimum_size.y=48

func _world_exists(id:String) -> bool:
	for world in _worlds:
		if str(world.get("id",""))==id: return true
	return false

func _refresh_worlds() -> void:
	if not is_instance_valid(_list): return
	_clear_list()
	for w:Dictionary in _worlds:
		var id:=str(w.get("id",""))
		if id.is_empty(): continue
		var name:=str(w.get("name",id))
		var template := str(w.get("template","")).capitalize()
		var caption := name+("  ·  "+template if not template.is_empty() else "")+("  ·  Active" if id==_active_world else "")
		var b:=_list_button(caption,"Choose world "+caption,func():
			get_viewport().set_input_as_handled()
			_selected_world=id
			_field.text=name
			_refresh_worlds(), id==_selected_world)
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		_list.add_child(b)
		_entry_rows[id]=[b]
	for key in ["rename","select","load"]:
		_buttons[key].disabled = not _world_exists(_selected_world)
	_buttons["save"].disabled = not _world_exists(_active_world)
	_status.text = _feedback if not _feedback.is_empty() else "%d local worlds" % _worlds.size()

func _world_action(action:String) -> void:
	var id := _active_world if action=="save" else _selected_world
	var name := _field.text.strip_edges()
	if action=="new":
		id=""
	if action in ["new","rename"] and name.is_empty():
		_status.text="Enter a world name first."
		return
	get_viewport().set_input_as_handled()
	world_requested.emit("new_"+_template if action=="new" else action,id,name if action in ["new","rename"] else "")
	if action in ["select","load"]:
		dismiss()

func _tool_row(ids:Array, captions:Array,enabled:Array) -> void:
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",6)
	_list.add_child(row)
	for i in ids.size():
		var id:=str(ids[i])
		var b:=_list_button(str(captions[i]),str(captions[i]),func():
			get_viewport().set_input_as_handled()
			dismiss()
			edit_action_requested.emit(id))
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		b.disabled=not bool(enabled[i])
		b.add_theme_stylebox_override("disabled",_box(Color("#F8E8E9"),Color("#D7B7BF"),1))
		b.add_theme_color_override("font_disabled_color",Color("#806778"))
		if id=="multi" and bool(_context.get("multi",false)):
			_style(b,true)
		if id=="move" and bool(enabled[i]):
			_style(b,true)
		row.add_child(b)
		_buttons[id]=b

func _tool_section(text:String) -> void:
	# Functional notebook dividers, not additional interactive chrome.
	var section:=HBoxContainer.new()
	section.mouse_filter=Control.MOUSE_FILTER_IGNORE
	section.add_theme_constant_override("separation",9)
	_list.add_child(section)
	var label:=Label.new()
	label.text=text
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font",TITLE_FONT)
	label.add_theme_font_size_override("font_size",14)
	label.add_theme_color_override("font_color",MUTED)
	label.custom_minimum_size.y=22
	label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	section.add_child(label)
	var line:=ColorRect.new()
	line.color=Color("#D9A8B7")
	line.custom_minimum_size.y=1
	line.mouse_filter=Control.MOUSE_FILTER_IGNORE
	line.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	line.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	section.add_child(line)
	section.set_meta("section",text)

func _refresh_tools() -> void:
	_clear_list()
	var selected:=int(_context.get("selection_count",0))
	var has_selection:=selected>0
	var has_pending:=not str(_context.get("pending_label","")).is_empty() or bool(_context.get("moving",false))
	var multi:=bool(_context.get("multi",false))
	_tool_row(["cottage"],["Cottage map, finishes & storage"],[true])
	_tool_row(["move","redo"],["Move item","Redo"],[has_selection,bool(_context.get("can_redo",false))])
	_tool_section("How it moves")
	_tool_row(["rotate_step","snap"],["Rotate: %d°" % roundi(float(_context.get("rotate_step",45))),"Snap: "+str(_context.get("snap_mode","grid")).capitalize()],[true,true])
	_tool_row(["resize_down","resize_up"],["Smaller","Larger"],[has_selection,has_selection])
	_tool_section("Make an arrangement")
	_tool_row(["duplicate","delete"],["Duplicate","Remove"],[has_selection,has_selection])
	_tool_row(["snap_step","multi"],["Grid: %.2f" % float(_context.get("snap_step",.1)),"Multi: "+("on" if multi else "off")],[true,true])
	_tool_row(["group","ungroup"],["Group","Ungroup"],[selected>1,has_selection])
	_tool_section("Finishing touches")
	_tool_row(["lock","mirror"],["Lock / unlock","Mirror"],[selected==1,selected==1])
	_tool_row(["copy_finish","paste_finish"],["Copy look","Paste look"],[selected==1,selected==1])
	_tool_row(["reset_finish"],["Reset appearance"],[selected==1])
	if selected==1 and not _context.get("color_parts",[]).is_empty():
		var colors:=_list_button("Color threads","Change selected item's individual part colors",func():
			get_viewport().set_input_as_handled()
			dismiss()
			item_colors_requested.emit(),true)
		colors.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		_list.add_child(colors)
		_buttons["item_colors"]=colors
	var pair:=HBoxContainer.new()
	pair.add_theme_constant_override("separation",6)
	_list.add_child(pair)
	for mode:String in ["patterns","stickers"]:
		var title:="Patterns" if mode=="patterns" else "Stickers"
		var b:=_list_button(title,"Open the selected item's "+title.to_lower(),func():
			get_viewport().set_input_as_handled()
			dismiss()
			stitch_studio_requested.emit(mode))
		b.disabled=selected!=1 or has_pending or (mode=="patterns" and (not bool(_context.get("pattern_editable",true)) or _context.get("pattern_parts",_context.get("color_parts",[])).is_empty())) or (mode=="stickers" and not bool(_context.get("sticker_editable",_context.get("color_editable",true))))
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		pair.add_child(b)
		_buttons[mode]=b
	if bool(_context.get("interactive",false)):
		_tool_row(["color_next","interact"],["Next color","Use item"],[has_selection,true])
	else:
		_tool_row(["color_next"],["Next color"],[has_selection])
	if has_pending:
		_tool_row(["place_cancel"],["Cancel placement"],[true])
	_status.text = "Tap destination surface to move" if bool(_context.get("moving",false)) else (str(_context.get("selection_label","")) if has_selection else ("Placing "+str(_context.get("pending_label","")) if has_pending else "Tap an item to select it."))

func _emit_style(mode:String) -> void:
	get_viewport().set_input_as_handled()
	dismiss()
	style_requested.emit(mode)

func _motif(d:Dictionary) -> Texture2D:
	var id:=str(d.get("thumbnail_key",d.get("id","item")))
	if _icons.has(id): return _icons[id]
	# The supplied atlas is offline-rendered from the exact original catalog
	# meshes. Only accept bounded known metadata regions; illustrations remain
	# a fallback rather than pretending to be a render.
	if d.get("thumbnail_path","")==THUMB_ATLAS_PATH and d.has("thumbnail_region"):
		if _thumb_atlas==null and ResourceLoader.exists(THUMB_ATLAS_PATH):
			_thumb_atlas=load(THUMB_ATLAS_PATH)
		if _thumb_atlas!=null:
			var region:=Rect2(d["thumbnail_region"])
			if Rect2(Vector2.ZERO,_thumb_atlas.get_size()).encloses(region) and region.has_area():
				var cropped:=AtlasTexture.new()
				cropped.atlas=_thumb_atlas
				cropped.region=region
				cropped.filter_clip=true
				_icons[id]=cropped
				return cropped
	var c:Color = d.get("thumbnail_color", Color("#E2AAB8"))
	var fill := "#"+c.to_html(false)
	var category:=str(d.get("category","")).to_lower()
	var shape:=""
	if id=="plush":
		shape='<rect x="7" y="6" width="46" height="40" rx="14" fill="'+fill+'" stroke="#845368" stroke-width="2"/><rect x="12" y="11" width="36" height="30" rx="11" fill="none" stroke="#fff6e8" stroke-width="2" stroke-dasharray="3 3"/><path d="M30 36Q12 23 23 20L30 23Q40 13 45 24Z" fill="#fff6e8"/>'
	elif id=="clay":
		shape='<path d="M11 27Q11 8 30 8Q48 8 50 28Q45 45 30 45Q14 44 11 27Z" fill="'+fill+'" stroke="#845368" stroke-width="2"/><path d="M17 24Q18 15 27 14" stroke="#fff6e8" fill="none" stroke-width="3" stroke-linecap="round"/>'
	elif "chair" in id:
		shape='<path d="M19 9Q30 5 41 9V30H47V35H15V30H19Z" fill="'+fill+'" stroke="#845368" stroke-width="2.5" stroke-linejoin="round"/><path d="M20 35V46M41 35V46" stroke="#845368" stroke-width="3"/>'
	elif "dresser" in id or "bookcase" in id:
		shape='<rect x="12" y="7" width="36" height="39" rx="3" fill="'+fill+'" stroke="#845368" stroke-width="2"/><path d="M14 19H46M14 31H46" stroke="#845368" stroke-width="1.5"/><path d="M25 13H35M25 25H35M25 37H35" stroke="#fff6e8" stroke-width="3" stroke-linecap="round"/>'
	elif "rug" in id or "quilt" in id:
		shape='<rect x="6" y="12" width="48" height="33" rx="5" fill="'+fill+'" stroke="#845368" stroke-width="2"/><path d="M7 23H53M7 34H53M21 13V44M38 13V44" stroke="#fff6e8" stroke-width="2" stroke-dasharray="4 2"/>'
	elif "star_pillow" in id:
		shape='<path d="M30 5L37 18L52 20L41 31L43 46L30 39L17 46L19 31L8 20L23 18Z" fill="'+fill+'" stroke="#845368" stroke-width="2" stroke-linejoin="round"/><path d="M27 29H33" stroke="#fff6e8" stroke-width="3" stroke-linecap="round"/>'
	elif "tea_cup" in id or "teapot" in id:
		shape='<path d="M13 16H43V26Q43 39 28 39Q13 39 13 26Z" fill="'+fill+'" stroke="#845368" stroke-width="2"/><path d="M43 20Q54 18 53 29Q52 36 42 34M9 41H48" fill="none" stroke="#845368" stroke-width="2.5" stroke-linecap="round"/><path d="M25 20Q27 26 31 20" stroke="#fff6e8" stroke-width="2" fill="none"/>'
	elif "clock" in id:
		shape='<circle cx="30" cy="27" r="19" fill="'+fill+'" stroke="#845368" stroke-width="2"/><circle cx="30" cy="27" r="14" fill="#fff6e8"/><path d="M30 16V28L38 33" stroke="#845368" stroke-width="2.5" fill="none" stroke-linecap="round"/>'
	elif "notebook" in id:
		shape='<rect x="12" y="7" width="34" height="39" rx="4" fill="'+fill+'" stroke="#845368" stroke-width="2"/><path d="M18 8V45M26 17H39M26 22H39" stroke="#fff6e8" stroke-width="2"/><path d="M33 34V49L38 45L43 49V34" fill="#547d64"/>'
	elif "mushroom_lamp" in id:
		shape='<path d="M11 25Q13 6 30 6Q47 6 49 25Z" fill="'+fill+'" stroke="#845368" stroke-width="2"/><rect x="25" y="25" width="10" height="17" rx="4" fill="#fff6e8" stroke="#845368" stroke-width="2"/><circle cx="23" cy="16" r="3" fill="#fff6e8"/><circle cx="37" cy="18" r="3" fill="#fff6e8"/>'
	elif "lighting" in category or "lamp" in id:
		shape='<path d="M18 39H42M30 39V22M15 23L22 7H38L45 23Z" stroke="#845368" stroke-width="2.8" fill="'+fill+'" stroke-linejoin="round"/>'
	elif "plants" in category:
		shape='<path d="M20 27H40L37 44H23Z" fill="'+fill+'" stroke="#845368" stroke-width="2"/><path d="M30 27V9" stroke="#547d64" stroke-width="3"/><ellipse cx="22" cy="13" rx="9" ry="5" fill="#89b29b" transform="rotate(38 22 13)"/><ellipse cx="37" cy="12" rx="9" ry="5" fill="#547d64" transform="rotate(-38 37 12)"/>'
	elif "wall" in category:
		shape='<rect x="12" y="7" width="36" height="36" rx="3" fill="'+fill+'" stroke="#845368" stroke-width="2"/><rect x="17" y="12" width="26" height="26" rx="2" fill="#fff6e8"/><path d="M30 32Q11 18 25 17L30 21Q40 10 42 23Z" fill="#c54c6a"/>'
	elif "furniture" in category:
		if "bed" in id: shape='<rect x="9" y="10" width="42" height="30" rx="4" fill="'+fill+'" stroke="#845368" stroke-width="2"/><rect x="12" y="13" width="36" height="10" rx="4" fill="#fff6e8"/><path d="M16 40V45M44 40V45" stroke="#845368" stroke-width="3"/>'
		else: shape='<path d="M12 17H48V26H12ZM17 26V43M43 26V43" fill="'+fill+'" stroke="#845368" stroke-width="3" stroke-linejoin="round"/><path d="M18 12H42" stroke="#fff6e8" stroke-width="4" stroke-linecap="round"/>'
	elif "storage" in category:
		shape='<rect x="14" y="8" width="32" height="35" rx="3" fill="'+fill+'" stroke="#845368" stroke-width="2"/><path d="M15 20H45M15 32H45" stroke="#845368" stroke-width="1.5"/><path d="M27 14H33M27 26H33M27 38H33" stroke="#fff6e8" stroke-width="3" stroke-linecap="round"/>'
	elif "textiles" in category:
		shape='<rect x="10" y="11" width="40" height="31" rx="9" fill="'+fill+'" stroke="#845368" stroke-width="2"/><rect x="15" y="16" width="30" height="21" rx="6" fill="none" stroke="#fff6e8" stroke-width="1.6" stroke-dasharray="3 2"/><path d="M30 32Q12 19 25 19L30 22Q40 13 42 23Z" fill="#fff6e8"/>'
	else:
		shape='<circle cx="30" cy="26" r="17" fill="'+fill+'" stroke="#845368" stroke-width="2"/><path d="M30 37Q10 21 23 19L30 22Q39 11 44 22Z" fill="#fff6e8"/>'
	var svg:="<svg xmlns='http://www.w3.org/2000/svg' width='60' height='52' viewBox='0 0 60 52'>"+shape+"</svg>"
	var img:=Image.new()
	img.load_svg_from_string(svg)
	var texture:=ImageTexture.create_from_image(img)
	_icons[id]=texture
	return texture

const Thumb=preload("res://ui/cottage_preview.gd")
var _recent:Array[String]=[]
var _preview_cards:Dictionary={}

func _process(_delta:float):
	if not visible or _mode!="catalog" or not is_instance_valid(_scroller):return
	var visible_area=_scroller.get_global_rect()
	for id in _preview_cards:
		var art:TextureRect=_preview_cards[id]
		if not art.get_global_rect().intersects(visible_area):continue
		var tex=ImageTexture.create_from_image(Thumb.render(id))
		_icons[id]=tex
		art.texture=tex
		_entry_rows[id][0].icon=tex
		_preview_cards.erase(id)
		break
