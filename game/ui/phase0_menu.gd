extends Control
## Small paged notebook with full modal shielding. No simulated room actions.
signal settings_changed(options: Dictionary)
signal edit_requested
signal save_requested
signal load_requested
signal closed
signal worlds_requested
signal styles_requested
signal wardrobe_requested
signal character_requested
signal cameras_requested
signal cozy_requested

const Graphics=preload("res://core/graphics.gd")
const PRESETS := ["ultra","high","balanced","battery"]
const PAPER := Color("#fff6e8")
const INK := Color("#47283c")
const MUTED := Color("#705161")
const THREAD := Color("#845368")
const BLOOM := Color("#ffe4df")
const BERRY := Color("#943951")
const JAM := Color("#742b45")
const FOCUS := Color("#225e52")
const TITLE_FONT: Font = preload("res://ui/type/Fraunces_700Bold.ttf")
const NOTEBOOK_MARK: Texture2D = preload("res://ui/notebook-mark.png")
const TOOL_FONT: Font = preload("res://ui/type/Nunito_700Bold.ttf")

var _shade := ColorRect.new()
var _panel := Panel.new()
var _page := "home"
var _settings: Dictionary = {}
var _editing := false
var _title: Label
var _heading_mark: TextureRect
var _status: Label
var _status_text := ""
var _buttons: Dictionary = {}
var _layout_items: Array = []
var _panel_scale := 1.0
var _bounds := Rect2()
var _owner_hud: Control

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_shade.color = Color(0.25, 0.12, 0.18, 0.55)
	_shade.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_shade)
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_panel)
	var style := _box(PAPER, THREAD, 2)
	style.shadow_color = Color(0.25, 0.12, 0.18, 0.20)
	style.shadow_size = 5
	style.shadow_offset = Vector2(0, 3)
	_panel.add_theme_stylebox_override("panel", style)
	hide()

func configure(hud: Control) -> void:
	_owner_hud = hud

func open(bounds: Rect2, unit: float, options: Dictionary, editing: bool) -> void:
	_settings = options.duplicate(true)
	_editing = editing
	_page = "home"
	show()
	arrange(bounds, unit)
	_render()

func dismiss() -> void:
	if not visible:
		return
	hide()
	closed.emit()

func set_status(text: String) -> void:
	_status_text = text
	_refresh()

func set_settings(value: Dictionary) -> void:
	_settings = value.duplicate(true)
	_refresh()

func _gui_input(event: InputEvent) -> void:
	# Consume the background even when Android has mouse emulation disabled.
	if event is InputEventScreenTouch or event is InputEventScreenDrag or event is InputEventMouse:
		accept_event()

func arrange(bounds: Rect2, unit: float) -> void:
	_bounds = bounds
	if not bounds.has_area():
		return
	# 5 rows at 48 plus margins; extremely small landscape previews adapt as a
	# whole rather than overlapping actions. Native DP is checked on device.
	_panel_scale = minf(unit, minf(bounds.size.x / 332.0, bounds.size.y / 322.0))
	_panel.scale = Vector2.ONE * _panel_scale
	var logical_size := bounds.size / _panel_scale
	_panel.size = Vector2(minf(logical_size.x - 16.0, 500.0), 306.0)
	_panel.position = bounds.position + (bounds.size - _panel.size * _panel_scale) / 2.0
	_relayout()

func _box(fill: Color, edge: Color, width: int) -> StyleBoxFlat:
	var v := StyleBoxFlat.new()
	v.bg_color = fill
	v.border_color = edge
	v.set_corner_radius_all(12)
	v.set_border_width_all(width)
	for side in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
		v.set_content_margin(side, 4)
	return v

func _label(caption: String, title: bool = false) -> Label:
	var v := Label.new()
	v.text = caption
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	v.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	v.add_theme_font_override("font", TITLE_FONT if title else TOOL_FONT)
	v.add_theme_font_size_override("font_size", 21 if title else 13)
	v.add_theme_color_override("font_color", INK if title else MUTED)
	_panel.add_child(v)
	return v

func _button(id: String, caption: String, hint: String, action: Callable, active: bool = false) -> Button:
	var v := Button.new()
	v.text = caption
	v.tooltip_text = hint
	v.accessibility_name = hint
	v.focus_mode = Control.FOCUS_ALL
	v.mouse_filter = Control.MOUSE_FILTER_STOP
	v.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	v.add_theme_font_override("font", TOOL_FONT)
	v.add_theme_font_size_override("font_size", 15)
	v.pressed.connect(action)
	_panel.add_child(v)
	_buttons[id] = v
	_style(v, active)
	return v

func _style(b: Button, active: bool) -> void:
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(state, PAPER if active else INK)
	b.add_theme_stylebox_override("normal", _box(BERRY if active else PAPER, JAM if active else THREAD, 1))
	b.add_theme_stylebox_override("hover", _box(JAM if active else BLOOM, THREAD, 2))
	b.add_theme_stylebox_override("pressed", _box(JAM if active else BLOOM, JAM, 2))
	var focus := _box(Color.TRANSPARENT, FOCUS, 3)
	focus.draw_center = false
	focus.set_expand_margin_all(2)
	b.add_theme_stylebox_override("focus", focus)

func _row(nodes: Array, row: int, weights: Array = []) -> void:
	_layout_items.append([nodes, row, weights])

func _relayout() -> void:
	var inset := 10.0
	var gap := 6.0
	var avail := _panel.size.x - inset * 2
	for item in _layout_items:
		var nodes: Array = item[0]
		var row: int = item[1]
		var weights: Array = item[2]
		var total := 0.0
		for i in nodes.size():
			total += float(weights[i]) if not weights.is_empty() else 1.0
		var x := inset
		for i in nodes.size():
			var width := (avail - gap * (nodes.size() - 1)) * (float(weights[i]) if not weights.is_empty() else 1.0) / total
			var control: Control = nodes[i]
			control.position = Vector2(x, inset + row * 54)
			control.size = Vector2(width, 48)
			x += width + gap
	# One handmade mark, aligned to the title rather than repeated on controls.
	if is_instance_valid(_heading_mark) and is_instance_valid(_title):
		_heading_mark.position = _title.position + Vector2(0, 8)
		_heading_mark.size = Vector2(36, 32)
		_title.position.x += 42
		_title.size.x -= 42
	if _page=="home" and is_instance_valid(_status):
		_status.position=Vector2(inset,278)
		_status.size=Vector2(avail,22)

func _navigate(page: String) -> void:
	# Consume release before rebuilding the currently pressed button.
	get_viewport().set_input_as_handled()
	_page = page
	_render()

func _render() -> void:
	for child in _panel.get_children():
		_panel.remove_child(child)
		child.queue_free()
	_buttons.clear()
	_layout_items.clear()
	_status = null
	_title = _label("Room notes" if _page == "home" else "Settings", true)
	_heading_mark = TextureRect.new()
	_heading_mark.texture = NOTEBOOK_MARK
	_heading_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_heading_mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_heading_mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_panel.add_child(_heading_mark)
	if _page == "home":
		_row([_title, _button("close", "Close", "Return to the room", dismiss)], 0, [2.4, 1])
		_row([_button("resume", "Return", "Return to your room", dismiss, true),
			_button("wardrobe", "Wardrobe", "Customize Melody", func():
				get_viewport().set_input_as_handled()
				dismiss()
				wardrobe_requested.emit()),
			_button("character", "Character", "Open Melody’s Character Studio", func():
				get_viewport().set_input_as_handled()
				dismiss()
				character_requested.emit())], 1)
		_row([_button("arrange", "Arrange room" if not _editing else "Keep arranging",
			"Edit movable room items", func():
				dismiss()
				if not _editing:
					edit_requested.emit()),
			_button("worlds", "Worlds", "Choose and manage local worlds", func():
				get_viewport().set_input_as_handled()
				dismiss()
				worlds_requested.emit())], 2)
		_row([_button("save", "Save room", "Save arrangement to this device", func(): save_requested.emit()),
			_button("load", "Load room", "Load saved arrangement from this device", func(): load_requested.emit())], 3)
		_row([_button("settings", "Settings", "Open graphics and comfort settings", func(): _navigate("graphics")),
			_button("styles","Materials","Choose room materials",func():
				get_viewport().set_input_as_handled()
				dismiss()
				styles_requested.emit()),
			_button("cameras","Views","Choose any camera view",func():
				get_viewport().set_input_as_handled()
				dismiss()
				cameras_requested.emit()),
			_button("cozy","Cozy","Choose an activity with Melody",func():
				get_viewport().set_input_as_handled()
				dismiss()
				cozy_requested.emit())], 4)
		_status = _label("Saved on this device only.")
	else:
		_row([_title,
			_button("back", "Back", "Return to room notebook", func(): _navigate("home")),
			_button("close", "Close", "Return to the room", dismiss)], 0, [2.0, 1, 1])
		_row([_button("tab_graphics", "Graphics", "Display resolution and frame cap", func(): _navigate("graphics"), _page == "graphics"),
			_button("tab_details", "Details", "Rendering detail toggles", func(): _navigate("details"), _page == "details"),
			_button("tab_comfort", "Comfort", "Audio, motion and touch", func(): _navigate("comfort"), _page == "comfort")], 1)
		if _page == "graphics":
			_row([_button("battery", "Low", "Battery saver", func(): _preset("battery")),
				_button("balanced", "Medium", "Medium graphics preset", func(): _preset("balanced")),
				_button("high", "High", "Native resolution with 2× MSAA", func(): _preset("high")),
				_button("ultra","Ultra","150% rendering",func():_preset("ultra"))],2,[.85,1.24,.93,.98])
			_row([_button("fps", "", "Toggle frame rate cap", _fps), _button("scale", "", "Cycle rendering resolution", _scale)], 3)
			_status = _label("")
			_row([_status], 4)
		elif _page == "details":
			_row([_toggle_button("shadows", "Toggle shadows"), _toggle_button("lighting", "Toggle lighting")], 2)
			_row([_toggle_button("effects", "Toggle visual effects"), _toggle_button("diagnostics", "Toggle live diagnostics")], 3)
			_status = _label("")
			_row([_toggle_button("msaa","2× edge smoothing at native resolution"),_status],4)
		else:
			_row([_toggle_button("reduced_motion", "Toggle reduced motion"), _toggle_button("audio", "Toggle audio")], 2)
			_row([_toggle_button("haptics", "Toggle haptics"), _button("volume", "", "Cycle audio volume", _cycle_volume)], 3)
			_status = _label("Toys bounce and roll")
			_row([_toggle_button("physics", "Toggle toy physics"), _status], 4)
	_refresh()
	_relayout()

func _toggle_button(key: String, hint: String) -> Button:
	return _button(key, "", hint, func(): _toggle(key))

func _preset(name: String) -> void:
	var profile=Graphics.preset_options(name)
	for key in ["fps","scale","shadows","lighting","effects"]:
		_settings[key]=profile[key]
	_settings.msaa=name=="high"
	_settings["preset"] = name
	_emit()

func _toggle(key: String) -> void:
	_settings[key] = not bool(_settings[key])
	if key in ["shadows", "lighting", "effects","msaa"]:
		_settings["preset"] = "custom"
	_emit()

func _fps() -> void:
	_settings["fps"] = 30 if int(_settings["fps"]) == 60 else 60
	_settings["preset"] = "custom"
	_emit()

func _scale() -> void:
	var scale := float(_settings["scale"])
	_settings["scale"] = Graphics.SCALES[(Graphics.SCALES.find(scale)+1)%Graphics.SCALES.size()]
	_settings.msaa=false
	_settings["preset"] = "custom"
	_emit()

func _cycle_volume() -> void:
	var vol := float(_settings.get("volume", 0.7))
	_settings["volume"] = 0.0 if vol >= 0.999 else (0.35 if vol < 0.349 else (0.7 if vol < 0.699 else 1.0))
	_emit()

func _emit() -> void:
	_refresh()
	settings_changed.emit(_settings.duplicate(true))

func _refresh() -> void:
	if _settings.is_empty() or not is_instance_valid(_status):
		return
	if _page == "home":
		_status.text = _status_text if not _status_text.is_empty() else "Saved on this device only."
	elif _page == "graphics":
		var preset := String(_settings["preset"])
		for name in PRESETS:
			_style(_buttons[name], preset == name)
			_buttons[name].accessibility_name = _buttons[name].text + (" selected" if preset == name else " graphics preset")
		_buttons["fps"].text = "%d FPS cap" % int(_settings["fps"])
		_buttons["scale"].text = "%d%% resolution" % roundi(float(_settings["scale"]) * 100)
		var pixels=Vector2(get_viewport().size)*float(_settings.scale)
		_status.text="3D target  %d × %d"%[roundi(pixels.x),roundi(pixels.y)]
	elif _page == "details":
		_buttons.msaa.disabled=float(_settings.scale)!=1.
		_toggle_caption("msaa","2× MSAA")
		_status.text="Needs 100%" if _buttons.msaa.disabled else "Smooth edges"
		for key in ["shadows", "lighting", "effects", "diagnostics"]:
			_toggle_caption(key, key.capitalize())
	else:
		_toggle_caption("reduced_motion", "Less motion")
		_toggle_caption("audio", "Audio")
		_toggle_caption("physics", "Toy physics")
		_toggle_caption("haptics", "Haptics")
		_buttons["volume"].text = "%d%% volume" % roundi(float(_settings.get("volume",0.7)) * 100)

func _toggle_caption(key: String, label: String) -> void:
	var value := bool(_settings.get(key,false))
	var b: Button = _buttons[key]
	b.text = "%s: %s" % [label, "On" if value else "Off"]
	b.accessibility_name = b.text + ", toggle"
	_style(b, value)
