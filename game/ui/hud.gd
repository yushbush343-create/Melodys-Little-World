extends Control
## The room is the canvas. Only working camera and character commands belong here.

signal camera_reset_requested
signal camera_view_requested(view: String)
signal play_toggle_requested
signal zoom_requested(delta: float)
signal settings_changed(options: Dictionary)
signal edit_mode_requested
signal edit_action_requested(action: String)
signal save_requested
signal load_requested
signal catalog_item_requested(id:String)
signal favorite_toggled(id:String)
signal style_requested(style:String)
signal world_requested(action:String,id:String,name:String)
signal wardrobe_choice_requested(slot:String,choice:String)
signal wardrobe_color_requested(part:String,color:String)
signal item_color_requested(part:String,color:String)
signal item_colors_reset_requested
signal wardrobe_reset_requested
signal cozy_action_requested(action:String)
signal pattern_requested(part:String,design:Dictionary)
signal sticker_place_requested(kind:String,color:String,size:float,angle:float)
signal sticker_update_requested(id:String,patch:Dictionary)
signal sticker_remove_requested(id:String)
signal stickers_clear_requested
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

const PAPER := Color("#fff6e8")
const PINK := Color("#f5c6cf")
const BLOOM := Color("#ffe4df")
const INK := Color("#47283c")
const MUTED := Color("#705161")
const THREAD := Color("#845368")
const BERRY := Color("#943951")
const JAM := Color("#742b45")
const FOCUS := Color("#225e52")
const TITLE_FONT: Font = preload("res://ui/type/Fraunces_700Bold.ttf")
const TOOL_FONT: Font = preload("res://ui/type/Nunito_700Bold.ttf")
const TAG_TEXTURE: Texture2D = preload("res://ui/linen-label.svg")

var stick=preload("res://ui/travel_stick.gd").new()
var _sheet := Control.new()
var _tag := TextureRect.new()
var _name := Label.new()
var _hint := Label.new()
var _play: Button
var _change_view: Button
var _reset: Button
var _minus: Button
var _plus: Button
var _room_name := "Berry bedroom"
var _current_view := "dollhouse"
var _playing := false
var _editing := false
var _room_menu: Button
var _edit_tools: Array[Button] = []
var _edit_status := Label.new()
var _diagnostics := Label.new()
var _notice := Label.new()
var _notice_clock: Timer
var _menu: Control
var _phase1: Control
var _phase2: Control
var _character_context:Array=[]
var _wardrobe_options:Array=[]
var _wardrobe_parts:Array=[]
var _wardrobe_state:Dictionary={}
var _catalog_button: Button
var _tools_button: Button
var _color_button: Button
var _animate_button:Button
var _wave_button:Button
var _jump_button:Button
var _context: Dictionary = {}
var _catalog_defs: Array = []
var _catalog_favorites: Array = []
var _worlds: Array = []
var _active_world := ""

const DEFAULT_SETTINGS := {"preset": "balanced", "fps": 60, "scale": 1.0, "msaa": false, "physics": true,
	"shadows": true, "lighting": true, "effects": false, "reduced_motion": false,
	"audio": true, "volume": 0.7, "haptics": false, "diagnostics": false}
var _settings: Dictionary = DEFAULT_SETTINGS.duplicate()
var _safe_bounds := Rect2()
var _logical_scale := 1.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_sheet)
	_sheet.add_child(stick)
	stick.hide()
	_tag.texture = TAG_TEXTURE
	_tag.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_tag.stretch_mode = TextureRect.STRETCH_SCALE
	_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tag.size = Vector2(216, 60)
	_sheet.add_child(_tag)
	_make_label(_name, TITLE_FONT, 18, INK, Rect2(45, 5, 155, 29))
	_make_label(_hint, TOOL_FONT, 12, MUTED, Rect2(46, 30, 155, 22))
	_name.text = _room_name
	_play = _button("Walk with Melody", true, "Switch to directing Melody")
	_change_view = _button("Top view", false, "Switch to a top-down view")
	_minus = _button("−", false, "Zoom out")
	_reset = _button("Reframe", false, "Reset the camera framing")
	_plus = _button("+", false, "Zoom in")
	for b: Button in [_minus, _plus]:
		b.add_theme_font_size_override("font_size", 24)
	_play.pressed.connect(func(): play_toggle_requested.emit())
	_change_view.pressed.connect(func():
		camera_view_requested.emit("overhead" if _current_view == "dollhouse" else "dollhouse"))
	_reset.pressed.connect(func(): camera_reset_requested.emit())
	_minus.pressed.connect(func(): zoom_requested.emit(-1.0))
	_plus.pressed.connect(func(): zoom_requested.emit(1.0))
	set_view(_current_view)
	set_playing(_playing)
	# Room navigation is optional; startup keeps the world directly playable.
	_room_menu = _button("Room", false, "Open room notebook")
	_room_menu.pressed.connect(open_menu)
	for action: String in ["rotate", "snap", "undo", "done"]:
		var b := _button(action.capitalize(), action == "done", action.capitalize() + " selected room item" if action != "done" else "Finish arranging the room")
		b.pressed.connect(func(): edit_action_requested.emit(action))
		_edit_tools.append(b)
	_info_label(_edit_status, "Select a piece, or open Catalog.", 14)
	_info_label(_diagnostics, "", 11)
	_diagnostics.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_info_label(_notice, "", 14)
	_notice_clock = Timer.new()
	_notice_clock.one_shot = true
	_notice_clock.wait_time = 3.0
	_notice_clock.timeout.connect(func(): _notice.hide())
	add_child(_notice_clock)
	_menu = preload("res://ui/phase0_menu.gd").new()
	add_child(_menu)
	_menu.configure(self)
	_menu.settings_changed.connect(func(options): settings_changed.emit(options.duplicate(true)))
	_menu.edit_requested.connect(func(): edit_mode_requested.emit())
	_menu.save_requested.connect(func(): save_requested.emit())
	_menu.load_requested.connect(func(): load_requested.emit())
	_menu.closed.connect(func(): _sheet.show())
	_menu.worlds_requested.connect(func(): open_phase1("worlds"))
	_menu.styles_requested.connect(func(): open_phase1("style"))
	_menu.wardrobe_requested.connect(func():open_phase2("wardrobe"))
	_menu.character_requested.connect(func():open_phase2("character"))
	_menu.cameras_requested.connect(func():open_phase2("cameras"))
	_menu.cozy_requested.connect(func():open_phase2("cozy"))
	_phase1 = preload("res://ui/phase1_panel.gd").new()
	add_child(_phase1)
	_phase1.closed.connect(func(): _sheet.show())
	_phase1.catalog_item_requested.connect(func(id): catalog_item_requested.emit(id))
	_phase1.favorite_toggled.connect(func(id): favorite_toggled.emit(id))
	_phase1.style_requested.connect(func(style): style_requested.emit(style))
	_phase1.world_requested.connect(func(action,id,name): world_requested.emit(action,id,name))
	_phase1.edit_action_requested.connect(func(action): edit_action_requested.emit(action))
	_phase1.item_colors_requested.connect(func():open_phase2("item_parts"))
	_phase1.stitch_studio_requested.connect(func(mode):open_phase2(mode))
	_phase2=preload("res://ui/character_studio.gd").new()
	add_child(_phase2)
	_phase2.closed.connect(func():_sheet.show())
	_phase2.wardrobe_choice_requested.connect(func(slot,choice):wardrobe_choice_requested.emit(slot,choice))
	_phase2.wardrobe_color_requested.connect(func(part,color):wardrobe_color_requested.emit(part,color))
	_phase2.item_color_requested.connect(func(part,color):item_color_requested.emit(part,color))
	_phase2.item_colors_reset_requested.connect(func():item_colors_reset_requested.emit())
	_phase2.wardrobe_reset_requested.connect(func():wardrobe_reset_requested.emit())
	_phase2.camera_view_requested.connect(func(view):camera_view_requested.emit(view))
	_phase2.cozy_action_requested.connect(func(action):cozy_action_requested.emit(action))
	_phase2.pattern_requested.connect(func(part,design):pattern_requested.emit(part,design))
	_phase2.sticker_place_requested.connect(func(kind,color,patch_size,angle):sticker_place_requested.emit(kind,color,patch_size,angle))
	_phase2.sticker_update_requested.connect(func(id,patch):sticker_update_requested.emit(id,patch))
	_phase2.sticker_remove_requested.connect(func(id):sticker_remove_requested.emit(id))
	_phase2.stickers_clear_requested.connect(func():stickers_clear_requested.emit())
	_phase2.character_model_requested.connect(func(id):character_model_requested.emit(id))
	_phase2.character_shape_requested.connect(func(id,amount):character_shape_requested.emit(id,amount))
	_phase2.character_shapes_reset_requested.connect(func():character_shapes_reset_requested.emit())
	_phase2.character_idle_requested.connect(func(id):character_idle_requested.emit(id))
	_phase2.character_emote_requested.connect(func(id):character_emote_requested.emit(id))
	_phase2.character_mood_requested.connect(func(id):character_mood_requested.emit(id))
	_phase2.character_emote_stop_requested.connect(func():character_emote_stop_requested.emit())
	_phase2.character_locomotion_requested.connect(func(id):character_locomotion_requested.emit(id))
	_phase2.character_jump_requested.connect(func():character_jump_requested.emit())
	_phase2.character_studio_changed.connect(func(active):character_studio_changed.emit(active))
	_phase2.character_autonomy_requested.connect(func(kind,enabled):character_autonomy_requested.emit(kind,enabled))
	if not _character_context.is_empty():
		_phase2.callv("set_character_context",_character_context)
	_phase2.set_wardrobe_context(_wardrobe_options,_wardrobe_parts,_wardrobe_state)
	_phase2.set_item_context(_context)
	_catalog_button = _button("Catalog",true,"Open furniture and decor catalog")
	_catalog_button.pressed.connect(func(): open_phase1("catalog"))
	_tools_button = _button("Tools",false,"More arrangement controls")
	_color_button = _button("Colors",false,"Selected item's independent part colors")
	_color_button.pressed.connect(func():open_phase2("item_parts"))
	_color_button.hide()
	# Direct play owns its own visible animation strip, independent of wardrobe
	# and room settings. Real animation signals travel to Main unchanged.
	_animate_button=_button("Animate",false,"Open gameplay animations, poses, moods and movement")
	_animate_button.pressed.connect(func():
		if not _editing:open_phase2("play_motion"))
	_wave_button=_button("Wave",false,"Play a little wave")
	_wave_button.pressed.connect(func():
		if not _has_direct_controls():return
		if str(_performance().get("emote","")).is_empty():character_emote_requested.emit("wave")
		else:character_emote_stop_requested.emit())
	_jump_button=_button("Jump",true,"Make Melody jump")
	_jump_button.pressed.connect(func():
		if _has_direct_controls() and not _jump_button.disabled:character_jump_requested.emit())
	_refresh_play_tools()
	_tools_button.pressed.connect(func():
		if bool(_context.get("moving",false)) or not str(_context.get("pending_label","")).is_empty():
			edit_action_requested.emit("place_cancel")
		else:
			open_phase1("tools"))
	_phase1.set_catalog(_catalog_defs,_catalog_favorites)
	_phase1.set_worlds(_worlds,_active_world)
	_phase1.set_edit_context(_context)
	set_editing(_editing)
	set_settings(_settings)
	_notice.hide()
	resized.connect(_layout)
	_layout()

func _info_label(label: Label, content: String, font_size: int) -> void:
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.text = content
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.add_theme_font_override("font", TOOL_FONT)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", INK)
	label.add_theme_stylebox_override("normal", _box(PAPER, THREAD, 1))
	_sheet.add_child(label)

func set_settings(options: Dictionary) -> void:
	_settings = DEFAULT_SETTINGS.duplicate(true)
	for key in _settings.keys():
		if options.has(key):
			_settings[key] = options[key]
	_diagnostics.visible = bool(_settings["diagnostics"])
	_refresh_play_tools()
	if is_instance_valid(_menu):
		_menu.set_settings(_settings)

func set_catalog(defs:Array,favorites:Array) -> void:
	_catalog_defs=defs.duplicate(true)
	_catalog_favorites=favorites.duplicate()
	if is_instance_valid(_phase1):
		_phase1.set_catalog(defs,favorites)

func set_worlds(worlds:Array,active:String) -> void:
	_worlds=worlds.duplicate(true)
	_active_world=active
	if is_instance_valid(_phase1):
		_phase1.set_worlds(worlds,active)

func set_wardrobe_context(options:Array,parts:Array,state:Dictionary)->void:
	_wardrobe_options=options.duplicate(true)
	_wardrobe_parts=parts.duplicate(true)
	_wardrobe_state=state.duplicate(true)
	if is_instance_valid(_phase2):
		_phase2.set_wardrobe_context(options,parts,state)

func set_character_context(models:Array,shape_controls:Array,appearance:Dictionary,idles:Array,emotes:Array,moods:Array,animation:Dictionary)->void:
	_character_context=[models,shape_controls,appearance,idles,emotes,moods,animation].duplicate(true)
	if is_instance_valid(_phase2):_phase2.callv("set_character_context",_character_context)
	_refresh_play_tools()

func get_character_panel_rect()->Rect2:
	if is_instance_valid(_phase2) and _phase2.visible and _phase2._studio_active:
		return _phase2._panel.get_global_rect()
	return Rect2()

func open_phase2(mode:String)->void:
	if not is_instance_valid(_phase2):return
	_sheet.hide()
	_phase2.set_camera_context(_current_view,_editing)
	_phase2.open_panel(mode,_safe_bounds,_logical_scale)

func set_edit_context(info:Dictionary) -> void:
	_context=info.duplicate(true)
	if is_instance_valid(_color_button):
		_layout()
	if is_instance_valid(_phase2):
		_phase2.set_item_context(info)
	if is_instance_valid(_phase1):
		_phase1.set_edit_context(info)
	if info.has("status") and not str(info["status"]).is_empty():
		set_edit_status(str(info["status"]))
	elif bool(info.get("moving",false)):
		set_edit_status("Tap the destination surface")
	elif not str(info.get("pending_label","")).is_empty():
		set_edit_status("Place "+str(info["pending_label"]))
	elif int(info.get("selection_count",0))>0:
		set_edit_status("Selected: "+str(info.get("selection_label","item")))
	else:
		set_edit_status("Select a piece, or open Catalog.")
	if is_instance_valid(_tools_button):
		var pending := bool(info.get("moving",false)) or not str(info.get("pending_label","")).is_empty()
		_tools_button.text = "Cancel" if pending else "Tools"
		_tools_button.accessibility_name = "Cancel pending placement or move" if pending else "More arrangement controls"
	if _edit_tools.size() == 4:
		if info.has("selection_count"):
			_edit_tools[0].disabled = int(info["selection_count"]) < 1
		if info.has("snap_mode"):
			_edit_tools[1].text = str(info["snap_mode"]).capitalize()
			_edit_tools[1].accessibility_name = "Snap mode: "+str(info["snap_mode"])+", tap to cycle"
		if info.has("can_undo"):
			_edit_tools[2].disabled = not bool(info["can_undo"])

func new_cottage_dialog():
	open_phase1("worlds")
	_phase1._template="cottage"
	_phase1._buttons.template.text="Cottage"
	_phase1._field.text="My cottage"
	_phase1._status.text="Create a cottage or choose a saved one"

func open_phase1(mode:String) -> void:
	if not is_instance_valid(_phase1):
		return
	_sheet.hide()
	_phase1.open_panel(mode,_safe_bounds,_logical_scale)

func set_editing(value: bool) -> void:
	_editing = value
	if is_instance_valid(_play):
		_play.visible = not value
		_play.disabled = value
	if is_instance_valid(_catalog_button):
		_catalog_button.visible = value
		_tools_button.visible = value
		if is_instance_valid(_color_button) and not value:
			_color_button.hide()
	if value and is_instance_valid(_phase2) and _phase2._gameplay_active:
		_phase2.dismiss()
	_refresh_play_tools()
	_edit_status.visible = value
	if play_pad:play_pad.set_state(_current_view,value)
	for b in _edit_tools:
		b.visible = value
	if is_instance_valid(_room_menu):
		_room_menu.text = "Room"
		_layout()
	_refresh_hint()

func set_edit_status(text: String) -> void:
	_edit_status.text = text

func set_diagnostics(text: String) -> void:
	_diagnostics.text = text

func notify_status(text: String) -> void:
	_notice.text = text
	# A long message gets a second line, upwards.
	var bottom:=_notice.position.y+_notice.size.y
	var tall:=62. if _notice.get_theme_font("font").get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x>_notice.size.x-24. else 32.
	_notice.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART if tall>32. else TextServer.AUTOWRAP_OFF
	_notice.size.y=tall
	_notice.position.y=bottom-tall
	_notice.visible = not text.is_empty()
	if is_instance_valid(_notice_clock):
		_notice_clock.start()
	if is_instance_valid(_menu):
		_menu.set_status(text)
	if is_instance_valid(_phase1):
		_phase1.set_status(text)
	if is_instance_valid(_phase2):
		_phase2.set_status(text)

func open_menu() -> void:
	if not is_instance_valid(_menu):
		return
	_sheet.hide()
	_menu.open(_safe_bounds, _logical_scale, _settings, _editing)

## The play screens and walking pad sit on top of the ordinary HUD.
var play_sheet: Control
var play_pad: Control

func attach_play(play: Node) -> void:
	play_sheet=preload("res://ui/play/sheet.gd").new()
	play_sheet.play=play
	add_child(play_sheet)
	play_sheet.closed.connect(func():_sheet.show())
	play_pad=preload("res://ui/play/pad.gd").new()
	play_pad.play=play
	play_pad.sheet=play_sheet
	_sheet.add_child(play_pad)
	play.words.connect(notify_status)
	play.item_ready.connect(play_pad.show_card)
	play.pets.tapped.connect(play_pad.show_pet)
	play.screen.connect(func(page:String,arg:String,row:Dictionary):open_play(page+(":"+arg if not arg.is_empty() and page!="gallery" else ""),row))
	play_sheet.visibility_changed.connect(func():
		if play_sheet.visible:_sheet.hide())
	play_pad.set_state(_current_view,_editing)
	_layout()

func open_play(page: String, row := {}) -> void:
	if _editing:return
	stick.release()
	play_sheet.open(page,row)

func close_menu() -> bool:
	if play_pad and play_pad.wheel.visible:
		play_pad.wheel.close()
		return true
	if play_sheet and play_sheet.visible:
		play_sheet.go_back()
		return true
	if is_instance_valid(_phase2) and _phase2.visible:
		_phase2.dismiss()
		return true
	if is_instance_valid(_phase1) and _phase1.visible:
		_phase1.dismiss()
		return true
	if not is_instance_valid(_menu) or not _menu.visible:
		return false
	_menu.dismiss()
	return true

func is_menu_open() -> bool:
	return (play_sheet and play_sheet.visible) or (play_pad and play_pad.wheel.visible) or (is_instance_valid(_menu) and _menu.visible) or (is_instance_valid(_phase1) and _phase1.visible) or (is_instance_valid(_phase2) and _phase2.visible)

func _make_label(label: Label, font: Font, font_size: int, color: Color, area: Rect2) -> void:
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	_tag.add_child(label)
	label.position = area.position
	label.size = area.size

func _box(fill: Color, edge: Color, width: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(width)
	box.set_corner_radius_all(12)
	box.corner_detail = 5
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		box.set_content_margin(side, 5)
	return box

func _button(caption: String, primary: bool, description: String) -> Button:
	var b := Button.new()
	b.text = caption
	b.tooltip_text = description
	b.accessibility_name = description
	b.focus_mode = Control.FOCUS_ALL
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", TOOL_FONT)
	b.add_theme_font_size_override("font_size", 16)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(state, PAPER if primary else INK)
	b.add_theme_stylebox_override("normal", _box(BERRY if primary else PAPER, JAM if primary else THREAD, 1))
	b.add_theme_stylebox_override("hover", _box(JAM if primary else BLOOM, JAM if primary else THREAD, 2))
	b.add_theme_stylebox_override("pressed", _box(JAM if primary else PINK, INK, 2))
	var focus := _box(Color.TRANSPARENT, FOCUS, 3)
	focus.draw_center = false
	focus.set_expand_margin_all(3)
	b.add_theme_stylebox_override("focus", focus)
	_sheet.add_child(b)
	return b

func set_room_name(value: String) -> void:
	_room_name = value
	if is_instance_valid(_name):
		_name.text = value
		_name.add_theme_font_size_override("font_size",clampi(230/maxi(1,value.length()),10,18))

func set_view(value: String) -> void:
	_current_view = value if value in ["dollhouse","overhead","first","third","free"] else "dollhouse"
	stick.release()
	stick.visible=_current_view in ["free","first","third"]
	if play_pad:play_pad.set_state(_current_view,_editing)
	if is_instance_valid(_phase2):
		_phase2.set_camera_context(_current_view,_editing)
	if not is_instance_valid(_change_view):
		return
	_minus.tooltip_text="Lower camera" if _current_view=="free" else "Zoom out"
	_plus.tooltip_text="Raise camera" if _current_view=="free" else "Zoom in"
	_minus.accessibility_name=_minus.tooltip_text
	_plus.accessibility_name=_plus.tooltip_text
	_change_view.text = "Top view" if _current_view == "dollhouse" else "Dollhouse"
	_change_view.tooltip_text = "Switch to a top-down view" if _current_view == "dollhouse" else "Return to the dollhouse view"
	_change_view.accessibility_name = _change_view.tooltip_text
	_refresh_play_tools()
	if is_instance_valid(_animate_button):_layout()
	_refresh_hint()

func _performance()->Dictionary:
	return _character_context[6] if _character_context.size()>6 else {}

func _has_direct_controls()->bool:
	return not _editing and (_playing or _current_view in ["first","third"])

func _refresh_play_tools()->void:
	if not is_instance_valid(_animate_button):return
	var active:=_has_direct_controls()
	_animate_button.visible=not _editing
	_wave_button.visible=active
	_jump_button.visible=active
	var performing:=not str(_performance().get("emote","")).is_empty()
	_wave_button.text="Stop" if performing else "Wave"
	_wave_button.accessibility_name="Stop the current emote" if performing else "Play a little wave"
	_wave_button.tooltip_text=_wave_button.accessibility_name
	var jumping:=bool(_performance().get("jumping",false))
	var blocked:=bool(_settings.get("reduced_motion",false)) or not bool(_performance().get("can_jump",true))
	_jump_button.disabled=jumping or blocked
	_jump_button.accessibility_name="Jump in progress" if jumping else ("Jump unavailable with reduced motion" if blocked else "Make Melody jump")
	_jump_button.tooltip_text=_jump_button.accessibility_name

func set_playing(value: bool) -> void:
	_playing = value
	if not is_instance_valid(_play):
		return
	_play.text = "Let Melody wander" if value else "Walk with Melody"
	_play.tooltip_text = "Return control to Melody" if value else "Switch to directing Melody"
	_play.accessibility_name = _play.tooltip_text
	_refresh_play_tools()
	if is_instance_valid(_animate_button):_layout()
	_refresh_hint()

func _refresh_hint() -> void:
	if _editing:
		_hint.text = "Arrange your room"
	elif _current_view=="free":
		_hint.text="Fly · + / − for height"
	elif _current_view=="first":
		_hint.text="Stick to walk · drag to look"
	elif _playing:
		_hint.text = "Tap the floor to walk"
	elif _current_view == "overhead":
		_hint.text = "Top-down view"
	elif _current_view == "third":
		_hint.text = "Stick to walk · drag to look"
	else:
		_hint.text = "Drag to turn the room"

func _layout() -> void:
	if not is_instance_valid(_plus) or size.x < 1 or size.y < 1:
		return
	# Desktop previews fit 416 logical points vertically; Android sizes by physical
	# density instead. Convert full-screen safe pixels to Godot viewport units.
	var bounds := Rect2(Vector2.ZERO, size)
	var unit := clampf(size.y / 416.0, 0.78, 1.8)
	if OS.get_name() == "Android":
		var screen_px := Vector2(DisplayServer.screen_get_size())
		if screen_px.x > 0 and screen_px.y > 0:
			var vpp := size / screen_px
			var safe := DisplayServer.get_display_safe_area()
			if safe.has_area():
				bounds = bounds.intersection(Rect2(Vector2(safe.position) * vpp, Vector2(safe.size) * vpp))
			unit = maxf(0.75, float(DisplayServer.screen_get_dpi()) / 160.0 * vpp.y)
	if not bounds.has_area():
		bounds = Rect2(Vector2.ZERO, size)
	unit = maxf(0.45, minf(unit, bounds.size.x / 340.0))
	_sheet.position = bounds.position
	_sheet.scale = Vector2.ONE * unit
	_sheet.size = bounds.size / unit
	var w := _sheet.size.x
	var h := _sheet.size.y
	var margin := 12.0
	_tag.position = Vector2(margin, margin)
	var play_width := 160.0
	_tag.visible = w >= 526
	_room_menu.position = Vector2(236 if _tag.visible else margin, margin)
	_room_menu.size = Vector2(80, 48)
	_play.position = Vector2(w - margin - play_width, margin)
	_play.size = Vector2(play_width, 48)
	if is_instance_valid(_catalog_button):
		_catalog_button.position=Vector2(w-margin-168,margin)
		_catalog_button.size=Vector2(90,48)
		_tools_button.position=Vector2(w-margin-72,margin)
		_tools_button.size=Vector2(72,48)
		if is_instance_valid(_color_button):
			var left_bound:=316.0 if _tag.visible else 92.0
			var color_x:=w-margin-168-90
			_color_button.position=Vector2(color_x,margin)
			_color_button.size=Vector2(84,48)
			_color_button.visible=_editing and int(_context.get("selection_count",0))==1 and not _context.get("color_parts",[]).is_empty() and color_x>=left_bound+6
	# Visible actions stay grouped at the thumb edge; blank HUD area passes
	# touches through to the room. No decorative buttons or disabled shop tabs.
	var toolbar_y := h - margin - 48
	stick.size=Vector2.ONE*clampf(minf(w,h)*.28,84,132)
	stick.position=Vector2(margin,toolbar_y-stick.size.y-10)
	_change_view.position = Vector2(margin, toolbar_y)
	_change_view.size = Vector2(92, 48)
	var x := w - margin - 198
	_minus.position = Vector2(x, toolbar_y)
	_minus.size = Vector2(48, 48)
	_reset.position = Vector2(x + 56, toolbar_y)
	_reset.size = Vector2(86, 48)
	_plus.position = Vector2(x + 150, toolbar_y)
	_plus.size = Vector2(48, 48)

	# On wide phones fit all direct play actions on the same bottom edge.
	# On shorter/narrower previews a second row occupies only the right edge.
	var motion_y:=toolbar_y
	if is_instance_valid(_animate_button):
		var motion_width:=254. if _has_direct_controls() else 102.
		var motion_x:=x-10.-motion_width
		if motion_x<margin+100.:
			motion_x=w-margin-motion_width
			motion_y=toolbar_y-56.
			if motion_x<stick.position.x+stick.size.x+8:stick.position.y-=56.
		_animate_button.position=Vector2(motion_x,motion_y)
		_animate_button.size=Vector2(102,48)
		_wave_button.position=Vector2(motion_x+110,motion_y)
		_wave_button.size=Vector2(68,48)
		_jump_button.position=Vector2(motion_x+186,motion_y)
		_jump_button.size=Vector2(68,48)

	if play_sheet:
		play_sheet.arrange(bounds,unit)
		if play_pad.play.store.data.left:
			for c in [stick,_animate_button,_wave_button,_jump_button]:
				if is_instance_valid(c):c.position.x=w-c.position.x-c.size.x
		play_pad.arrange(_sheet.size,motion_y)
	if is_instance_valid(_menu):
		_safe_bounds = bounds
		_logical_scale = unit
		_menu.arrange(bounds, unit)
	if is_instance_valid(_phase1):
		_phase1.arrange(bounds,unit)
	if is_instance_valid(_phase2):
		_phase2.arrange(bounds,unit)
	# On normal landscape, join the bottom edge instead of covering a movable
	# prop on the floor. Short/narrow previews keep the second row.
	var single_row := w >= 660.0
	var edit_left := margin + 100.0 if single_row else margin
	var edit_right := w - margin - 206.0 if single_row else w - margin
	var edit_width := minf(340.0, edit_right - edit_left)
	var edit_x := (edit_left + edit_right - edit_width) / 2.0
	var edit_y := toolbar_y if single_row else toolbar_y - 56
	var tool_width := (edit_width - 24.0) / 4
	for i in _edit_tools.size():
		_edit_tools[i].position = Vector2(edit_x + i * (tool_width + 8), edit_y)
		_edit_tools[i].size = Vector2(tool_width, 48)
	_edit_status.position = Vector2(edit_x, edit_y - 30)
	_edit_status.size = Vector2(edit_width, 26)
	var info_width := minf(340.0, w - margin * 2)
	_notice.position = Vector2((w - info_width) / 2, edit_y - 66 if _editing else motion_y-38)
	_notice.size = Vector2(info_width, 32)
	_diagnostics.position = Vector2(margin, 64)
	_diagnostics.size = Vector2(minf(326.0, w - margin * 2), 94)
