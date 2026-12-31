extends SceneTree
## Real GUI event routing in headless Godot; not a physical device test.
var checks := 0
var failures := 0
var calls: Array[String] = []
var snapshots: Array[Dictionary] = []
var hud: Control
class WorldReceiver extends Node:
	var count := 0
	func _unhandled_input(event: InputEvent) -> void:
		if event is InputEventScreenTouch or event is InputEventScreenDrag:
			count += 1
var world := WorldReceiver.new()

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func tap(pos: Vector2) -> void:
	for down in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = pos
		event.index = 0
		event.pressed = down
		root.push_input(event, true)

func press(id: String) -> void:
	var b: Button = hud._menu._buttons[id]
	tap(b.get_global_rect().get_center())

func verify_page() -> void:
	var menu: Control = hud._menu
	var screen := Rect2(Vector2.ZERO, Vector2(root.size))
	var buttons: Array = menu._buttons.values()
	for i in buttons.size():
		var b: Button = buttons[i]
		check(screen.encloses(b.get_global_rect()), "offscreen " + b.text)
		check(b.size.x >= 48 and b.size.y >= 48, "touch target " + b.text)
		check(b.get_combined_minimum_size().x <= b.size.x, "label squeezed " + b.text)
		check(not b.accessibility_name.is_empty(), "missing name " + b.text)
		for j in range(i + 1, buttons.size()):
			check(not b.get_global_rect().intersects(buttons[j].get_global_rect()), "button overlap")
	check(menu._panel.get_global_rect().has_area(), "missing modal panel")
	var label: Label = menu._title
	var font := label.get_theme_font("font")
	check(font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size")).x <= label.size.x, "notebook heading cropped")
	check(not menu._heading_mark.get_global_rect().intersects(label.get_global_rect()), "heading mark overlaps title")

func run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.add_child(world)
	hud = preload("res://ui/hud.gd").new()
	root.add_child(hud)
	hud.settings_changed.connect(func(options):
		snapshots.append(options.duplicate(true))
		hud.set_settings(options))
	hud.edit_mode_requested.connect(func(): calls.append("edit"))
	hud.edit_action_requested.connect(func(action): calls.append(action))
	hud.save_requested.connect(func(): calls.append("save"))
	hud.load_requested.connect(func(): calls.append("load"))
	for resolution: Vector2i in [Vector2i(1280,720),Vector2i(2460,1080),Vector2i(640,360),Vector2i(480,320),Vector2i(360,240)]:
		root.size = resolution
		hud.set_settings(hud.DEFAULT_SETTINGS)
		hud.set_editing(false)
		await process_frame
		check(hud._settings["preset"] == "balanced" and hud._settings["fps"] == 60 and hud._settings["scale"] == 1.0, "default profile")
		world.count = 0
		calls.clear()
		snapshots.clear()
		tap(hud._room_menu.get_global_rect().get_center())
		check(hud.is_menu_open(), "notebook did not open")
		check(not hud._sheet.visible, "underlying actions visible")
		verify_page()
		tap(Vector2(1,1))
		check(world.count == 0, "modal background leaked touch")
		press("save")
		press("load")
		check(calls == ["save","load"], "save/load fake or duplicated")
		press("settings")
		verify_page()
		press("battery")
		check(snapshots[-1]["preset"] == "battery" and snapshots[-1]["fps"] == 30 and snapshots[-1]["scale"] == 0.65 and not snapshots[-1]["shadows"] and snapshots[-1]["lighting"] and not snapshots[-1]["effects"], "battery profile")
		press("balanced")
		check(snapshots[-1]["preset"] == "balanced" and snapshots[-1]["fps"] == 60 and snapshots[-1]["scale"] == 1.0 and snapshots[-1]["shadows"] and not snapshots[-1]["effects"], "balanced profile")
		press("fps")
		check(snapshots[-1]["preset"] == "custom" and snapshots[-1]["fps"] == 30 and snapshots[-1]["scale"] == 1.0, "fps independence")
		press("scale")
		check(snapshots[-1]["fps"] == 30 and snapshots[-1]["scale"] == 1.5, "resolution independence")
		press("tab_details")
		verify_page()
		press("shadows")
		press("lighting")
		press("effects")
		press("diagnostics")
		check(not snapshots[-1]["shadows"] and not snapshots[-1]["lighting"] and snapshots[-1]["effects"] and snapshots[-1]["diagnostics"], "detail toggle independence")
		press("tab_comfort")
		verify_page()
		press("reduced_motion")
		press("audio")
		press("haptics")
		press("volume")
		check(snapshots[-1]["reduced_motion"] and not snapshots[-1]["audio"] and snapshots[-1]["haptics"] and snapshots[-1]["volume"] == 1.0, "comfort toggle independence")
		press("tab_graphics")
		press("ultra")
		check(snapshots[-1].scale==1.5,"Ultra supersampling")
		press("scale")
		check(snapshots[-1].scale==2.0,"Double resolution")
		press("high")
		check(snapshots[-1].msaa,"High native edge smoothing")
		press("tab_details")
		press("msaa")
		check(not snapshots[-1].msaa,"native edge smoothing switch")
		press("tab_graphics")
		press("high")
		check(snapshots[-1]["preset"] == "high" and snapshots[-1]["shadows"] and snapshots[-1]["lighting"] and snapshots[-1]["effects"] and not snapshots[-1]["audio"] and snapshots[-1]["volume"] == 1.0, "preset reset unrelated preferences")
		check(world.count == 0, "settings touch passed to world")
		press("back")
		press("arrange")
		check(not hud.is_menu_open() and hud._sheet.visible, "arrange failed to dismiss")
		check(calls == ["save","load","edit"], "edit signal")
		hud.set_editing(true)
		hud.set_diagnostics("Target 60 FPS | 3D scale 100%\nLive FPS: 60\nFrame interval: 16.7 ms avg / 17.5 ms p95 (120)\nVisible draw calls: 164 | primitives: 124000\nEngine tracked memory: 198.2 MiB\nGPU time / allocated VRAM / device memory: unavailable")
		await process_frame
		var diagnostic_font: Font = hud._diagnostics.get_theme_font("font")
		var diagnostic_size: int = hud._diagnostics.get_theme_font_size("font_size")
		for line in hud._diagnostics.text.split("\n"):
			check(diagnostic_font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, diagnostic_size).x + 10 <= hud._diagnostics.size.x, "diagnostic line width")
		check(diagnostic_font.get_height(diagnostic_size) * 6 + 10 <= hud._diagnostics.size.y, "diagnostic line height")
		for i in hud._edit_tools.size():
			var button: Button = hud._edit_tools[i]
			check(Rect2(Vector2.ZERO,Vector2(resolution)).encloses(button.get_global_rect()), "editing bounds")
			check(button.size.y >= 48 and button.size.x >= 48, "editing target")
			for other: Button in [hud._change_view,hud._reset,hud._minus,hud._plus]:
				check(not button.get_global_rect().intersects(other.get_global_rect()), "edit/camera overlap")
			tap(button.get_global_rect().get_center())
		check(calls.slice(3) == ["rotate","snap","undo","done"], "edit tool signal dispatch")
		hud.set_editing(false)
		tap(Vector2(resolution) / 2.0)
		check(world.count == 2, "world did not receive free tap")
		hud.open_menu()
		check(hud.close_menu() and not hud.close_menu(), "back dismiss contract")
	print("Phase0 menu: %d checks, %d failures, five landscape sizes; raw touch." % [checks,failures])
	quit(1 if failures else 0)
