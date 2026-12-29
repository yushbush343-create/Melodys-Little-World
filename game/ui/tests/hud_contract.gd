extends SceneTree
## Run with: godot --headless -s res://ui/tests/hud_contract.gd
## Source-based, native raw touch routing; not physical Android QA.

class WorldReceiver extends Node:
	var touches := 0
	func _unhandled_input(event: InputEvent) -> void:
		if event is InputEventScreenTouch:
			touches += 1

var calls: Array = []
var failures: Array[String] = []
var checks := 0

func _initialize() -> void:
	run.call_deferred()

func check(value: bool, description: String) -> void:
	checks += 1
	if not value:
		failures.append(description)
		push_error(description)

func touch(p: Vector2, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.position = p
	event.pressed = down
	event.index = 0
	root.push_input(event, true)

func tap(p: Vector2) -> void:
	touch(p, true)
	touch(p, false)

func check_text_fit(label: Label) -> void:
	var font := label.get_theme_font("font")
	var text_width := font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x
	check(text_width <= label.size.x, "default label cut off: %s (%s vs %s)" % [label.text, text_width, label.size.x])

func run() -> void:
	root.size = Vector2i(1280, 720)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	var receiver := WorldReceiver.new()
	root.add_child(receiver)
	var hud = preload("res://ui/hud.gd").new()
	root.add_child(hud)
	hud.play_toggle_requested.connect(func(): calls.append("play"))
	hud.camera_view_requested.connect(func(v): calls.append(v))
	hud.camera_reset_requested.connect(func(): calls.append("reset"))
	hud.zoom_requested.connect(func(d): calls.append(d))
	for test_size: Vector2i in [Vector2i(1280,720), Vector2i(2460,1080), Vector2i(640,360), Vector2i(480,320), Vector2i(360,240)]:
		root.size = test_size
		await process_frame
		hud.set_view("dollhouse")
		hud.set_playing(false)
		check(hud._play.text == "Walk with Melody", "default label changed")
		if hud._tag.visible:
			check_text_fit(hud._hint)
		calls.clear()
		receiver.touches = 0
		var btns: Array[Button] = [hud._play,hud._change_view,hud._minus,hud._reset,hud._plus]
		for b in btns:
			var box := b.get_global_rect()
			check(Rect2(Vector2.ZERO,Vector2(test_size)).encloses(box), "off-screen: %s at %s" % [b.text,test_size])
			check(b.accessibility_name.length() > 0, "missing accessible name")
			check(b.size.y >= 48 and b.size.x >= 48, "target too small")
			for next in btns:
				if b != next:
					check(not box.intersects(next.get_global_rect()), "overlap: %s and %s" % [b.text,next.text])
			tap(box.get_center())
		check(calls == ["play","overhead",-1.0,"reset",1.0], "touch activation mismatch: %s" % [calls])
		check(receiver.touches == 0, "HUD touch escaped to world")
		tap(Vector2(test_size) * 0.5)
		check(receiver.touches == 2, "world interaction blocked")
		calls.clear()
		hud.set_view("overhead")
		if hud._tag.visible:
			check_text_fit(hud._hint)
		hud.set_playing(true)
		await process_frame
		check(hud._play.text == "Let Melody wander", "mode label stale")
		check(hud._play.get_combined_minimum_size().x <= hud._play.size.x, "long button caption clipped")
		check(Rect2(Vector2.ZERO,Vector2(test_size)).encloses(hud._play.get_global_rect()), "long button label overflow")
		tap(hud._change_view.get_global_rect().get_center())
		check(calls == ["dollhouse"], "wrong return view")
		check(hud._hint.text == "Tap the floor to walk", "play cue stale")
		if hud._tag.visible:
			check(hud._name.text == "Berry bedroom", "default room label changed unexpectedly")
			check_text_fit(hud._name)
			check_text_fit(hud._hint)
			check(not hud._tag.get_global_rect().intersects(hud._play.get_global_rect()), "title/action overlap")
	print("HUD: %d checks, %d failures, five landscape sizes, raw screen touches." % [checks,failures.size()])
	quit(0 if failures.is_empty() else 1)
