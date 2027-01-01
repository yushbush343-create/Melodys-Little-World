extends SceneTree
## Studio-only regression boundaries. Run using isolated XDG_DATA_HOME, --fixed-fps 60.
## Google Play/device latency isn't modeled; a deliberately slow compositor makes
## a premature navigation observable on BOTH headless and display-backed runs.
const Studio := preload("res://play/studio.gd")
const Poses := preload("res://scene/atelier_poses.gd")
var passes:=0
var fails:=0
var main:Node
var sheet:Node

func _initialize()->void:run.call_deferred()
func expect(ok:bool,label:String)->void:
	if ok:passes+=1
	else:
		fails+=1
		print("FAIL: ",label)
func frames(n:int)->void:
	for i in n:await process_frame

class SlowAlbum extends RefCounted:
	var real
	var calls:=0
	var succeed:=false
	var shots:Array:
		get:return real.shots
	func find(file:String)->Dictionary:return real.find(file)
	func raw(shot:Dictionary)->Image:return real.raw(shot)
	func has_original(shot:Dictionary)->bool:return real.has_original(shot)
	func editable_source(shot:Dictionary)->Image:return real.editable_source(shot)
	func finish(host:Node,shot:Dictionary,draft:Dictionary)->bool:
		calls+=1
		for i in 4:await host.get_tree().process_frame
		if not succeed:return false
		return await real.finish(host,shot,draft)

func done_button()->Button:
	for button in sheet._body.find_children("*","Button",true,false):
		if button.text=="Done":return button
	return null

func test_done()->bool:
	var real=main.play.album
	var img:=Image.create(128,96,false,Image.FORMAT_RGB8)
	img.fill(Color("#8295a9"))
	var shot:Dictionary=real.add(img)
	if shot.is_empty():return false
	var mock:=SlowAlbum.new()
	mock.real=real
	main.play.album=mock
	var detail:String="shot:"+shot.file
	var edit:String="decorate:"+shot.file
	sheet.open(edit)
	await frames(3)
	var photo=sheet._body.find_child("Photo",true,false)
	var done:=done_button()
	if not photo or not done:return false
	photo.shot.words="Our strawberry picnic"
	done.pressed.emit()
	expect(sheet.page==edit,"Done waits for the decorated image before opening Photo")
	if is_instance_valid(done):done.pressed.emit()
	await frames(8)
	expect(mock.calls==1,"double tap launches just one save")
	expect(sheet.page==edit,"failed save stays on the editor")
	expect(real.find(shot.file).words=="","failed save restores metadata")
	if sheet.page!=edit:sheet.open(edit)
	photo=sheet._body.find_child("Photo",true,false)
	if not photo:return false
	expect(photo.shot.words=="Our strawberry picnic","failed save keeps the player's draft")
	photo.shot.words="Our strawberry picnic"
	mock.succeed=true
	done=done_button()
	if not done:return false
	done.pressed.emit()
	await frames(16)
	expect(sheet.page==detail,"successful save opens precisely its shot")
	expect(mock.calls==2,"successful Done is not saved twice by tree exit")
	expect(real.find(shot.file).words=="Our strawberry picnic","saved album entry has caption")
	# Leaving a slow save must finish once without pulling the user back in.
	sheet.open(edit)
	await frames(3)
	photo=sheet._body.find_child("Photo",true,false)
	done=done_button()
	if not photo or not done:return false
	photo.shot.words="Closed the album"
	done.pressed.emit()
	sheet.close()
	await frames(16)
	expect(not sheet.visible,"completed save does not reopen a closed sheet")
	expect(mock.calls==3,"closing a pending save does not relaunch it")
	expect(real.find(shot.file).words=="Closed the album","leaving after Done preserves the submitted draft")
	main.play.album=real
	# The only remaining JPEG already has the caption baked in. Keep it useful,
	# but don't offer a route that would stamp the words and stickers twice.
	DirAccess.remove_absolute(real.store.root+"album/"+shot.raw)
	sheet.open(detail)
	await frames(2)
	var actions:=[]
	for button in sheet._body.find_children("*","Button",true,false):actions.append(button.text)
	expect(not actions.has("Decorate") and actions.has("Hang on the wall") and actions.has("Throw away"),"finished-only photo remains usable without a misleading Decorate button")
	sheet.open(edit)
	await frames(2)
	expect(sheet.page==detail and not sheet._body.find_child("Photo",true,false),"direct edit link on a missing master returns to the finished photo")
	sheet.close()
	real.drop(shot)
	return true

func finger(b:Studio,id:int,down:bool,p:Vector2)->void:
	var e:=InputEventScreenTouch.new()
	e.index=id;e.pressed=down;e.position=p
	b._gui_input(e)
func drag(b:Studio,id:int,at:Vector2,delta:Vector2)->void:
	var e:=InputEventScreenDrag.new()
	e.index=id;e.position=at;e.relative=delta
	b._gui_input(e)
func gestures(b:Studio)->void:
	var start:=Vector2(220,180)
	var x:=b.yaw
	finger(b,0,true,start)
	drag(b,0,start+Vector2(30,6),Vector2(30,6))
	expect(b.yaw<x,"one native touch rotates the set")
	x=b.yaw
	var e:=InputEventMouseMotion.new()
	e.device=InputEvent.DEVICE_ID_EMULATION
	e.button_mask=MOUSE_BUTTON_MASK_LEFT
	e.relative=Vector2(30,6)
	b._gui_input(e)
	expect(is_equal_approx(b.yaw,x),"emulated mouse does not orbit twice")
	var z:=b.far
	finger(b,1,true,start+Vector2(140,6))
	drag(b,1,start+Vector2(160,6),Vector2(20,0))
	drag(b,1,start+Vector2(220,6),Vector2(60,0))
	expect(b.far<z and is_equal_approx(b.yaw,x),"two native fingers zoom only")
	finger(b,0,false,start);finger(b,1,false,start)
	for i in 20:b.closer(.1)
	expect(is_equal_approx(b.far,.42),"zoom has a near stop")
	for i in 20:b.closer(4.)
	expect(is_equal_approx(b.far,1.55),"zoom has a far stop")
	b.far=1.;b.yaw=0.;b.pitch=.06

func pose_camera(b:Studio)->void:
	var sitting:=0
	for id in Poses.TABLE:
		var row:Array=Poses.TABLE[id]
		if row[1]!="sit":continue
		sitting+=1
		b.strike(id)
		await frames(4)
		var intent:String="pose_"+id
		expect(main.room.perched()==intent,"%s activates its seat pose"%id)
		expect(Poses.sits(intent),"%s recognised as sitting"%id)
		var where:Vector3=main.room.get_character().global_position
		expect(Vector2(where.x,where.z).distance_to(Vector2(b.stage.global_position.x,b.stage.global_position.z))<.05,"%s stays on set"%id)
		b.tick(0.)
		var face:=b.stage.global_position+Vector3.UP*b.u*.68
		expect(not b.cam.is_position_behind(face),"studio camera faces %s"%id)
		var viewport:=b.cam.get_viewport().get_visible_rect().size
		var pix:=b.cam.unproject_position(face)
		var local:=pix*b.size/viewport
		expect(b.lens().has_point(local),"face aim inside lens for %s"%id)
	expect(sitting==11,"all eleven sitting poses tested")
	b.strike("bigheart")
	await frames(40)
	expect(main.room.perched()=="pose_bigheart","Big heart activates its own pose (not a visual verdict)")

	if main.room.get_atelier()==null:
		var room:Node=main.room
		var fingertips:bool=room._motion._tips.size()==2 and is_instance_valid(room._head)
		expect(fingertips,"original model exposes both real mittens and hood")
		if fingertips:
			for side in ["L","R"]:
				var paw:Vector3=room._visual.global_transform*room._motion._paw(side)
				expect(not blocked_by_hood(room._head,b.cam.get_camera_transform().origin,paw,b.u),"Big heart "+side+" mitten is not hidden inside the hood")

			# A clear mitten can still cover the eyes. The failed intermediate
			# pose did exactly that, so check against each actual eye as well.
			for eye_side in ["L","R"]:
				var eye_part:Node3D=room._motion._parts.get("Eye_"+eye_side)
				expect(is_instance_valid(eye_part),"original eye "+eye_side+" exists")
				if not is_instance_valid(eye_part):continue
				for side in ["L","R"]:
					var arm:Node3D=room._motion._parts["Arm_"+side]
					expect(not blocked_by_hood(arm,b.cam.get_camera_transform().origin,eye_part.global_position,.1*b.u),"Big heart "+side+" mitten leaves "+eye_side+" eye clear")

## Supplement visual inspection: cast into the actual hood and facial triangles
## before the real mitten. Ignore a one-centimetre contact at the cheek.
func blocked_by_hood(hood:Node3D,eye:Vector3,paw:Vector3,tall:float)->bool:
	var end:=paw.move_toward(eye,.01*tall)
	var parts:Array=hood.find_children("*","MeshInstance3D",true,false)
	if hood is MeshInstance3D:parts.append(hood)
	for part:MeshInstance3D in parts:
		if not part.is_visible_in_tree() or part.mesh==null:continue
		var inv:=part.global_transform.affine_inverse()
		var a:=inv*eye
		var z:=inv*end
		if part.get_aabb().intersects_segment(a,z)==null:continue
		var mesh:=part.mesh.generate_triangle_mesh()
		if mesh and not mesh.intersect_segment(a,z).is_empty():return true
	return false

func run()->void:
	main=load("res://main.tscn").instantiate()
	root.add_child(main)
	await frames(10)
	sheet=main.hud.play_sheet
	var args:=OS.get_cmdline_user_args()
	var model:String=args[0] if args.size()>0 else "plush"
	var ids:Array=["plush"]
	if model=="all":
		for entry in main.room.Atelier.INDEX.data:ids.append(entry.id)
		expect(ids.size()==61,"original and all sixty Collector models present")
		if args.size()>1:
			var pieces:=args[1].split("/")
			if pieces.size()!=2 or not str(pieces[0]).is_valid_int() or not str(pieces[1]).is_valid_int() or int(pieces[1])<=0 or int(pieces[0])<0 or int(pieces[0])>=int(pieces[1]):
				expect(false,"invalid shard; use e.g. all 0/4")
				quit(1)
				return
			var subset:=[]
			for n in ids.size():
				if n%int(pieces[1])==int(pieces[0]):subset.append(ids[n])
			ids=subset
	else:ids=[model]
	var ok:Variant=await test_done()
	expect(ok==true,"complete Done flow")
	var completed:=0
	for id:String in ids:
		var before:=fails
		var checked:Variant=await test_model(id)
		expect(checked==true,id+": entire studio path returned")
		if checked==true:completed+=1
		print("STUDIO_MODEL id=%s failed=%d"%[id,fails-before])
	expect(completed==ids.size() and completed>0,"every requested model finished")
	print("STUDIO_FEEL passed=%d failed=%d"%[passes,fails])
	quit(1 if fails else 0)

func test_model(model:String)->bool:
	if model!="plush":
		if not main.room.set_character_design({"model":model}):return false
		for i in 900:
			await process_frame
			if main.room.get_atelier() and main._loading_model.is_empty():break
		if not main.room.get_atelier() or main.room.get_character_design().get("model")!=model:return false
	else:
		if main.room.get_atelier()!=null:return false
	sheet.open("studio")
	await frames(4)
	var board:=sheet.get_node_or_null("Stage") as Studio
	if not board:return false
	gestures(board)
	await pose_camera(board)
	sheet.close()
	await frames(2)
	return true
