extends SceneTree
## QA1 saved transforms, SKU identity and state remain real after upgraded meshes.
const World=preload("res://core/world_save.gd")
const C=preload("res://scene/catalog.gd")
var checks:=0
var failed:=0
var game:Node
func _initialize()->void:_run.call_deferred()
func ck(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failed+=1
		printerr("QA11 SAVED FAIL: ",label)
func row(id:String,sku:String,x:float,y:float,z:float,parent:String,angle:float,variant:int,state:bool)->Dictionary:
	return {"id":id,"catalog":sku,"x":x,"y":y,"z":z,"yaw":angle,"scale":1.0,"variant":variant,"support":parent,"group":"","state":state}
func equal(a:Variant,b:Variant)->bool:
	if a is Dictionary and b is Dictionary:
		if a.size()!=b.size():return false
		for key in a:
			if not b.has(key) or not equal(a[key],b[key]):return false
		return true
	if a is Array and b is Array:
		if a.size()!=b.size():return false
		for i in a.size():
			if not equal(a[i],b[i]):return false
		return true
	if a is float and b is float:return absf(a-b)<.000001
	return typeof(a)==typeof(b) and a==b

func launch()->void:
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
func destroy()->void:
	game.queue_free()
	await process_frame
	await process_frame

func _verify_real(expected:Dictionary)->void:
	var p:Node3D=game.get("placement")
	var room:Node3D=game.get("room")
	var d:Node3D=p.get_node_or_null("Item_qa1_dresser")
	var l:Node3D=p.get_node_or_null("Item_qa1_lamp")
	ck(d!=null and l!=null,"both persisted items are actual meshes")
	if not(d and l):return
	ck(equal(p.get_layout(),expected.layout),"exact restored layout/support/transform metadata")
	ck(room.call("get_template")==expected.template and p.get_style()==expected.style,"true restored template and material style")
	ck(d.get_meta("variant")==2 and l.get_meta("variant")==3,"exact saved variants")
	ck(d.get_meta("state") and l.get_meta("state"),"saved interactive state true")
	ck((d.get_node("Drawer") as Node3D).position.z>.1,"dresser physically open")
	var light:=l.get_node("LampLight") as OmniLight3D
	var bulb:=l.get_node("Bulb") as MeshInstance3D
	ck(light.visible and bulb.material_override.emission_enabled,"real lamp light material and OmniLight active")
	var target_height:float=d.position.y+float(C.get_def("scallop_dresser").surface_height)
	ck(is_equal_approx(l.position.y,target_height),"saved support relation remains on dresser surface plane")
	ck(is_equal_approx(d.position.x,expected.layout[0].x) and is_equal_approx(d.position.z,expected.layout[0].z),"dresser transform unchanged")
	ck(is_equal_approx(l.position.x,expected.layout[1].x) and is_equal_approx(l.position.z,expected.layout[1].z),"lamp transform unchanged")

func _run()->void:
	root.size=Vector2i(1280,720)
	if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(World.ROOT)):
		ck(false,"fresh isolated XDG data required")
		finish()
		return
	var store:=World.new()
	var id:=store.get_active_id()
	var s:=World.default_state()
	s.template="blank";s.style="plush";s.playing=true
	s.favorites=["scallop_dresser","buttercup_lamp"]
	# QA1 exact definitions (not read from QA11 models): dresser support
	# plane +0.780 and local z offset -0.105; lamp base .36x.36.
	s.layout=[row("qa1_dresser","scallop_dresser",-2.1,.045,-.85,"floor",0,2,true),
		row("qa1_lamp","buttercup_lamp",-2.1,.825,-.955,"qa1_dresser",0,3,true)]
	ck(store.save_world(id,s),"real QA1-compatible state saved")
	await launch()
	_verify_real(s)
	var hud:Control=game.get("hud")
	hud.emit_signal("style_requested","clay")
	await process_frame
	s.style="clay"
	_verify_real(s)
	hud.emit_signal("world_requested","save",id,"")
	await process_frame
	ck(equal(World.new().load_world(id),s),"actual updated style + saved interactions persisted")
	await destroy()
	await launch()
	_verify_real(s)
	ck(equal(game.call("_capture_state"),s),"full scene recreated from prior-compatible data")
	await destroy()
	finish()
func finish()->void:
	print("QA11_SAVED_RESULT checks=%d failed=%d" % [checks,failed])
	quit(0 if failed==0 else 1)
