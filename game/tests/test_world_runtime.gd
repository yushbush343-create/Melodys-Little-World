extends SceneTree
## Actual game scene persistence and switch rollback; isolated fresh user data required.
const Store=preload("res://core/world_save.gd")
const Legacy=preload("res://core/local_save.gd")
const Room=preload("res://scene/room.gd")
const Placement=preload("res://scene/sandbox_placement.gd")
var checks:=0
var failed:=0
var game: Node
var store: RefCounted

func _initialize()->void: _run.call_deferred()
func ck(ok:bool,title:String)->void:
	checks+=1
	if not ok:
		failed+=1
		printerr("WORLD_RUNTIME FAIL: ",title)
func finish()->void:
	print("WORLD_RUNTIME_RESULT checks=%d failed=%d" % [checks,failed])
	quit(0 if failed==0 else 1)
func launch()->void:
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
func close()->void:
	game.queue_free()
	await process_frame
	await process_frame
func tap_button(b:Button)->void:
	var p:=b.get_global_rect().get_center()
	for down in [true,false]:
		var event:=InputEventScreenTouch.new()
		event.index=0
		event.position=p
		event.pressed=down
		root.push_input(event,true)

func eq(a:Variant,b:Variant)->bool:
	if a is Array and b is Array:
		if a.size()!=b.size(): return false
		for i in a.size():
			if not eq(a[i],b[i]): return false
		return true
	if a is Dictionary and b is Dictionary:
		if a.size()!=b.size(): return false
		for k in a:
			if not b.has(k) or not eq(a[k],b[k]): return false
		return true
	if a is float and b is float: return absf(a-b)<.000001
	return typeof(a)==typeof(b) and a==b

func _run()->void:
	root.size=Vector2i(1280,720)
	if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(Store.ROOT)):
		ck(false,"test requires an empty isolated user data directory")
		finish()
		return
	store=Store.new()
	var a:String=store.get_active_id()
	var b:String=store.create_world("Clay room","blank")
	var c:String=store.create_world("Invalid geometry","blank")
	var state:=Store.default_state()
	state.template="blank"
	state.style="clay"
	state.playing=true
	state.settings.preset="battery"
	state.settings.fps=30
	state.settings.scale=.65
	state.settings.shadows=false
	state.settings.effects=false
	state.settings.volume=.35
	state.favorites=["berry_cushion"]
	state.layout=[{"id":"item_42","catalog":"berry_cushion","x":2.83,"y":.045,"z":1.83,"yaw":90.0,"scale":1.0,"variant":1,"support":"floor","group":"","state":false}]
	ck(store.save_world(b,state),"write valid target fixture")
	var invalid:=state.duplicate(true)
	invalid.layout[0].x=40.0
	ck(store.save_world(c,invalid),"write structurally safe but spatially invalid fixture")
	await launch()
	var hud:Control=game.get("hud")
	var room:Node=game.get("room")
	ck(hud!=null and room!=null and hud.has_signal("world_requested") and game.has_method("_capture_state"),"actual game world integration available")
	if not game.has_method("_capture_state") or not hud.has_signal("world_requested"):
		finish()
		return
	ck(room.call("get_template")=="furnished" and Store.new().get_active_id()==a,"default active world restored")
	hud.emit_signal("world_requested","select",b,"")
	await process_frame
	ck(Store.new().get_active_id()==b,"select commits actual active marker")
	ck(room.call("get_template")=="blank","blank room applied")
	ck(Engine.max_fps==30 and is_equal_approx(root.scaling_3d_scale,.65),"selected world settings applied to engine")
	ck(game.get("playing"),"guided mode restored")
	var selected:Dictionary=game.call("_capture_state")
	ck(eq(selected,state),"actual selected world state matches saved fixture")
	hud.emit_signal("world_requested","select",c,"")
	await process_frame
	ck(Store.new().get_active_id()==b,"invalid geometry does not become active")
	ck(eq(game.call("_capture_state"),selected),"failed switch restores outgoing world and settings")
	var updated:Dictionary=selected.settings.duplicate(true)
	updated.volume=.7
	hud.emit_signal("settings_changed",updated)
	await process_frame
	hud.emit_signal("world_requested","select",a,"")
	await process_frame
	ck(Store.new().get_active_id()==a and room.call("get_template")=="furnished","return to first world restores furnished template")
	ck(is_equal_approx(Store.new().load_world(b).settings.volume,.7),"dirty outgoing world saved on switch")
	ck(Store.new().load_world(a).settings.volume==.7 and Store.new().load_world(a).style=="plush","other slot independent")
	hud.emit_signal("world_requested","select",b,"")
	await process_frame
	var before:Dictionary=game.call("_capture_state")
	game.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	game.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	await close()
	await launch()
	ck(Store.new().get_active_id()==b,"new actual main scene opens last selected world")
	ck(eq(game.call("_capture_state"),before),"reopened world state exact")
	hud=game.get("hud")
	hud.call("open_phase1","worlds")
	await process_frame
	var panel:Control=hud.get("_phase1")
	ck(panel.visible,"actual worlds panel visible")
	panel.get("_field").text="Touch-created room"
	tap_button(panel.get("_buttons").new)
	await process_frame
	var newest:=Store.new()
	var d:String=newest.get_active_id()
	ck(d!=a and d!=b and d!=c and newest.load_world(d).template=="blank","touch New creates and selects blank world")
	ck(newest.list_worlds().any(func(w):return w.id==d and w.name=="Touch-created room"),"new room named and listed")
	# Select the known active slot in panel before renaming; selection persists
	# independently of the active marker.
	hud.call("open_phase1","worlds")
	await process_frame
	panel.get("_field").text="Touch-renamed room"
	tap_button(panel.get("_buttons").rename)
	await process_frame
	ck(Store.new().list_worlds().any(func(w):return w.id==d and w.name=="Touch-renamed room"),"touch Rename changes exact active world name")
	hud.emit_signal("world_requested","load",b,"")
	await process_frame
	ck(Store.new().get_active_id()==b,"load selected different world switches to exact ID")
	ck(game.call("_capture_state").style=="clay","selected world load restores selected style, not previous active")
	var unsaved:Dictionary=game.call("_capture_state").settings.duplicate(true)
	unsaved.volume=.35
	hud.emit_signal("settings_changed",unsaved)
	hud.emit_signal("world_requested","load",b,"")
	await process_frame
	ck(Store.new().load_world(b).settings.volume==.35 and is_equal_approx(game.call("_capture_state").settings.volume,.35),"loading active flushes dirty settings instead of silently discarding")
	await close()
	await legacy_geometry()
	finish()

func legacy_geometry()->void:
	var legacy_path:="user://legacy_runtime_fixture.json"
	var old:=Legacy.new(legacy_path)
	var v1:=Store.default_state()
	v1.erase("style");v1.erase("template");v1.erase("favorites")
	v1.layout=[{"id":"berry_cushion","x":2.25,"z":1.75,"quarter":3},
		{"id":"honey_basket","x":-.36,"z":1.95,"quarter":0},
		{"id":"ribbon_stool","x":3.02,"z":-.17,"quarter":1}]
	ck(old.save_state(v1),"real legacy moved prop fixture written")
	var migrated:=Store.new("user://migration_runtime_fixture",legacy_path)
	var state:=migrated.load_world(migrated.get_active_id())
	var room:Node3D=Room.new()
	root.add_child(room)
	room.set_process(false)
	var placement:Node3D=Placement.new()
	room.add_child(placement)
	ck(placement.setup(room),"actual furnished placement engine set up")
	var migrated_ok:bool=placement.replace_layout(state.get("layout",[]))
	if not migrated_ok:
		print("LEGACY ACTUAL FIT: ",placement.last_error)
	ck(migrated_ok,"migrated legacy layout fits actual furnished room")
	ck(eq(placement.get_layout(),state.get("layout",[])),"legacy transforms retained in actual geometry")
	room.queue_free()
	await process_frame
