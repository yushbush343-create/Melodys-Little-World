extends SceneTree
## MUST use empty isolated XDG_DATA_HOME (guarded) to avoid modifying the owner's save.
const PATH := "user://phase0.json"
var checks := 0
var failed := 0
var petted := 0
var game: Node
var room: Node3D
var hud: Control
var rig: Camera3D
var menu: Control

func _initialize() -> void:
	_run.call_deferred()

func ck(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		printerr("RUNTIME SAVE FAIL: ",label)

func touch(pos: Vector2, down: bool, idx := 0) -> void:
	var event := InputEventScreenTouch.new()
	event.index=idx
	event.position=pos
	event.pressed=down
	root.push_input(event,true)

func tap(pos: Vector2) -> void:
	touch(pos,true)
	touch(pos,false)

func button(b: Button) -> void:
	ck(is_instance_valid(b) and b.is_visible_in_tree(),"actual visible button "+b.text)
	tap(b.get_global_rect().get_center())

func notebook(id: String) -> void:
	var b: Button = menu.get("_buttons").get(id)
	if b == null:
		ck(false,"missing notebook button "+id)
	else:
		button(b)

func launch() -> void:
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	room=game.get("room")
	hud=game.get("hud")
	rig=game.get("rig")
	menu=hud.get("_menu")

func destroy() -> void:
	game.queue_free()
	await process_frame
	await process_frame

func finish() -> void:
	print("RUNTIME_SAVE_PHASE0 checks=%d failed=%d" % [checks,failed])
	quit(0 if failed==0 else 1)

func _run() -> void:
	root.size=Vector2i(1280,720)
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(PATH+suffix):
			ck(false,"use a new isolated testing data directory")
			finish()
			return
	await launch()
	var actor: Node3D = room.call("get_character")
	room.connect("petted",func(): petted+=1)
	tap(rig.unproject_position(actor.global_position+Vector3(0,.92,0)))
	ck(petted==1,"actual touch pets My Melody")
	button(hud.get("_room_menu"))
	ck(hud.call("is_menu_open"),"room modal opened by native touch")
	var start: float=rig.get("yaw")
	var pos:=Vector2(640,360)
	touch(pos,true)
	var drag:=InputEventScreenDrag.new()
	drag.index=0
	drag.position=pos+Vector2(170,0)
	drag.relative=Vector2(170,0)
	root.push_input(drag,true)
	touch(drag.position,false)
	ck(is_equal_approx(start,rig.get("yaw")) and game.get("touches").is_empty(),"modal intercepts world drag")
	notebook("settings")
	notebook("battery")
	ck(Engine.max_fps==30 and is_equal_approx(root.scaling_3d_scale,.65),"battery actual touch applies settings")
	notebook("tab_comfort")
	notebook("audio")
	ck(not game.get("options").audio,"audio actual touch toggles")
	notebook("close")
	ck(not hud.call("is_menu_open") and game.get("touches").is_empty(),"close modal release does not leak into world")
	button(hud.get("_play"))
	ck(game.get("playing"),"manual guide selected")
	button(hud.get("_room_menu"))
	notebook("arrange")
	ck(game.get("editing"),"room arrangement activated using real GUI")
	var placement: Node = game.get("placement")
	ck(placement.call("get_state").size()==3,"three real active props")
	var tools: Array= hud.get("_edit_tools")
	button(hud.get("_change_view"))
	ck(rig.get("view_name")=="overhead","native overhead camera button in edit")
	var original: Array=placement.call("get_state")
	# Default overhead framing: the edit shelf must not intercept this prop.
	tap(rig.unproject_position(Vector3(2.83,.18,1.83)))
	ck(placement.call("get_selection_label")=="Berry cushion","native tap picks exact cushion")
	button(tools[0]) # Rotate
	ck(placement.call("get_state")[0].quarter==1,"actual rotate button updates prop")
	button(tools[2]) # Undo
	ck(placement.call("get_state")==original,"actual undo button restores prop")
	tap(rig.unproject_position(Vector3(2.20,0,1.79)))
	var moved: Array=placement.call("get_state")
	ck(moved[0].x==2.25 and moved[0].z==1.75,"native ground tap places snapped cushion")
	button(tools[1]) # Snap
	button(tools[3]) # Done
	ck(not game.get("editing") and game.get("playing"),"done restores guide mode")
	var expected: Dictionary=game.call("_capture_state")
	game.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	ck(not room.is_processing(),"pause freezes room")
	ck(FileAccess.file_exists(PATH),"dirty settings and layout written during pause")
	game.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	ck(room.is_processing(),"resume re-enables character process")
	await destroy()
	await launch()
	ck(game.call("_capture_state")==expected,"new actual main scene restores identical state")
	ck(Engine.max_fps==30 and is_equal_approx(root.scaling_3d_scale,.65),"reopened engine settings restored")
	var prior: Dictionary=game.call("_capture_state")
	var updated: Dictionary=prior.settings.duplicate(true)
	updated.volume=.35
	game.call("_apply_options",updated)
	ck(game.call("_save_room",false),"second snapshot saves newer settings")
	await destroy()
	var f:=FileAccess.open(PATH,FileAccess.WRITE)
	ck(f!=null,"fixture can truncate personal test save")
	if f:
		f.store_string("{\"version\":")
		f.close()
	await launch()
	ck(game.get("local_save").last_status=="recovered_backup","boot detects corrupted main and loads backup")
	ck(game.call("_capture_state")==prior,"previous layout and options restored atomically")
	await destroy()
	finish()
