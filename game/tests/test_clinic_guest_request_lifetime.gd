extends SceneTree
## Real Herb Clinic pages: cancel while loading, leave another loader's request
## alone, and the test's manual arrival bypass. Native ResourceLoader state is
## authoritative; no mocked resources and no synchronous close wait.
const Brew=preload("res://play/brew_data.gd")
const Actor=preload("res://scene/atelier_actor.gd")
var checks:=0
var failed:=0
var main:Node
var sheet:Control
func _init()->void:run.call_deferred()
func ck(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failed+=1;printerr("FAIL ",msg)
func frames(n:int)->void:
	for i in n:await process_frame
func idle_status(path:String)->bool:
	var deadline:=Time.get_ticks_msec()+15000
	while ResourceLoader.load_threaded_get_status(path)==ResourceLoader.THREAD_LOAD_IN_PROGRESS and Time.get_ticks_msec()<deadline:await process_frame
	await frames(4)
	return ResourceLoader.load_threaded_get_status(path)==ResourceLoader.THREAD_LOAD_INVALID_RESOURCE
func cleanup(path:String)->void:
	# Red-test cleanup only, to leave its genuine failed assertion without
	# contaminating subsequent independent cases.
	if ResourceLoader.load_threaded_get_status(path)!=ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		var unused=ResourceLoader.load_threaded_get(path)
func run()->void:
	main=load("res://main.tscn").instantiate()
	root.add_child(main)
	await frames(6)
	sheet=main.hud.play_sheet
	var goal:String=Brew.of("remedy")[0]
	sheet.open("heal:"+goal)
	var board=sheet._board
	ck(board!=null and board.phase=="arrive","actual clinic table opens")
	if board==null:return finish()
	var path:String=Actor.path_for(board.patient)
	ck(ResourceLoader.load_threaded_get_status(path)==ResourceLoader.THREAD_LOAD_INVALID_RESOURCE,"fresh clinic request")
	board._load_guest()
	ck(ResourceLoader.load_threaded_get_status(path)!=ResourceLoader.THREAD_LOAD_INVALID_RESOURCE,"actual guest request registered")
	sheet.close()
	ck(sheet._board==null and not sheet.visible,"fast close immediately exits clinic")
	ck(await idle_status(path),"clinic consumes its abandoned guest request asynchronously")
	cleanup(path)
	await frames(3)
	# Existing shared path request from a separate owner must survive clinic close.
	ck(ResourceLoader.load_threaded_request(path)==OK,"external caller has an actual token")
	sheet.open("heal:"+goal)
	board=sheet._board
	board._load_guest()
	sheet.close()
	await idle_status(path)
	ck(ResourceLoader.load_threaded_get_status(path)==ResourceLoader.THREAD_LOAD_LOADED,"clinic does not consume external caller's token")
	var external:Resource=ResourceLoader.load_threaded_get(path)
	ck(external is PackedScene,"external caller receives exact guest scene")
	await frames(3)
	ck(ResourceLoader.load_threaded_get_status(path)==ResourceLoader.THREAD_LOAD_INVALID_RESOURCE,"both owners balanced their requests")
	external=null
	cleanup(path)
	# The existing speed-up fixture calls _meet() before arrival; the board must
	# release its now-unneeded token just as when closing the real page.
	sheet.open("heal:"+goal)
	board=sheet._board
	board._load_guest()
	board._meet()
	ck(board.phase=="look","arrival bypass still enters same clue stage")
	ck(await idle_status(path),"arrival bypass releases its unneeded request")
	cleanup(path)
	sheet.close()
	await frames(4)
	finish()
func finish()->void:
	print("CLINIC_GUEST_REQUEST_LIFETIME checks=%d failed=%d"%[checks,failed])
	quit(1 if failed else 0)
