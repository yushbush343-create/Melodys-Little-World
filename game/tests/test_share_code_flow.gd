extends SceneTree
## Runs the actual share page, including the second consent before creating a world.
## Disposable user data only. xvfb-run adds native Linux clipboard coverage:
## XDG_DATA_HOME=/tmp/mlw-share-ui-UNIQUE xvfb-run -a godot --path game --fixed-fps 60 --script res://tests/test_share_code_flow.gd
const House := preload("res://core/cottage.gd")
const Codes := preload("res://play/codes.gd")
const Page := preload("res://ui/play/studio_pages.gd")
var checks:=0
var failures:=0
var main:Node
var sheet:Node
var native_clipboard:=false

func _initialize()->void:run.call_deferred()

func check(ok:bool,title:String)->void:
	checks+=1
	if not ok:
		failures+=1
		printerr("SHARE PAGE FAIL: ",title)

func frames(n:int=2)->void:
	for i in n:await process_frame

func press(label:String)->bool:
	# A confirmation opens above the page and can repeat its button label.
	var found:=sheet.find_children("*","Button",true,false)
	found.reverse()
	for button:Button in found:
		if button.text==label and button.is_visible_in_tree():
			button.pressed.emit()
			return true
	check(false,"visible button: "+label)
	return false

func get_copy(label:String,fallback:String)->String:
	if not native_clipboard:return fallback
	if not press(label):return ""
	var actual:=DisplayServer.clipboard_get()
	check(actual==fallback,"clipboard matches "+label)
	return actual

func supply(code:String)->void:
	var field:TextEdit=sheet.find_children("*","TextEdit",true,false)[0]
	if native_clipboard:
		DisplayServer.clipboard_set(code)
		press("Paste")
	else:
		field.text=code
		field.text_changed.emit()
	check(field.text==code,"pasted text reaches the field")

func run()->void:
	# These interactions create worlds and outfits. Don't point them at a player's save.
	var data:=OS.get_environment("XDG_DATA_HOME").simplify_path()
	var worlds_folder:=ProjectSettings.globalize_path("user://worlds")
	if not data.begins_with("/tmp/") or (DirAccess.dir_exists_absolute(worlds_folder) and not DirAccess.get_files_at(worlds_folder).is_empty()):
		printerr("Set XDG_DATA_HOME to an unused /tmp/ directory before running this test")
		quit(2)
		return
	main=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(main)
	await frames(12)
	var pages:=main.find_children("*","",true,false).filter(func(n):return n.has_method("go_back") and "page" in n)
	if pages.is_empty():check(false,"actual play sheet exists");quit(1);return
	sheet=pages[0]
	native_clipboard=DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD)
	var store=main.world_save
	var house:=House.complete()
	var original:String=store.create_house("Share test cottage",house)
	if original.is_empty() or not main._switch_world(original):check(false,"start furnished house");quit(1);return
	main.go_to_room(1)
	await frames(8)
	var old_room_count:int=main.cottage.rooms.size()
	var old_layout=main.placement.get_layout()
	check(old_room_count==8 and not old_layout.is_empty(),"start in furnished kitchen of eight-room home")
	sheet.open("codes")
	await frames()
	var page:=Page.new(sheet)
	var home_code:=get_copy("Copy the whole home",page._room(true))
	var room_code:=get_copy("Copy this room",page._room(false))
	var look_code:=get_copy("Copy her outfit",Codes.look(main.play.outfits.now().merged({"name":""})))
	check(home_code!=room_code and not look_code.is_empty(),"three portable codes")
	if native_clipboard:
		page._copy("","Home")
		check(DisplayServer.clipboard_get()==look_code,"oversized export keeps the previous clipboard")
	var worlds_before:int=store.list_worlds().size()
	supply("broken short message")
	press("Open it")
	await frames()
	check(store.list_worlds().size()==worlds_before and store.get_active_id()==original,"bad code cannot change the world")
	supply(room_code)
	press("Open it")
	await frames()
	check(store.list_worlds().size()==worlds_before and store.get_active_id()==original,"preview doesn't import")
	press("Keep it")
	await frames()
	check(store.list_worlds().size()==worlds_before,"cancelling leaves save alone")
	press("Open it")
	await frames()
	press("Open it")
	await frames(10)
	var room_id:String=store.get_active_id()
	check(room_id!=original and store.list_worlds().size()==worlds_before+1 and main.cottage.rooms.size()==1,"confirm makes a separate one-room world")
	check(main.placement.get_layout().size()==old_layout.size(),"kitchen furniture loads into the live editor")
	sheet.open("codes")
	await frames()
	supply(home_code)
	press("Open it")
	await frames()
	press("Open it")
	await frames(10)
	check(store.get_active_id()!=original and store.get_active_id()!=room_id and main.cottage.rooms.size()==8 and int(main.cottage.active)==1,"home opens at the kitchen with all eight rooms")
	check(store.load_world(original).cottage.rooms.size()==8,"original world still on disk")
	sheet.open("codes")
	await frames()
	var count:int=main.play.outfits.looks.size()
	supply(look_code)
	press("Open it")
	await frames(4)
	check(main.play.outfits.looks.size()==count+1 and sheet.page=="outfit:%d"%count,"imported look opens in the actual outfit book")
	if main.play.outfits.looks.size()>count:check(main.play.outfits.looks[count].file=="","no imported photo")
	print("SHARE PAGE: ",checks-failures,"/",checks," passed; native clipboard=",native_clipboard)
	quit(1 if failures else 0)
