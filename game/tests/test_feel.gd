extends SceneTree
## Does it look and feel right, not only "did it start". One part per run:
##   place MODEL SHARD OF   every seat, bed and swing at home: on it, not in it, no drift, back in place
##   town  MODEL            the same for every ride in town and the secret rooms
##   moves MODEL            every furniture move plays as itself
##   reach SHARD OF         she can walk to every usable thing in every ready-made house
##   camera SHARD OF        third person never loses her or sits inside something
##   screens SHAPE          every menu page on phone shape 0 to 3: nothing cut, covered or off the glass
##   light HOUSE            needs a display: no blown out or black picture in any weather
##   studio_bounds        intentional off-site photo studio is not a stray character
##   silly SEED             a robot presses random buttons for ten minutes of game time
## MODEL is plush or a Collector id. Run with --fixed-fps 60 so long waits pass quickly.
const Studio := preload("res://play/studio.gd")
const Catalog := preload("res://scene/catalog.gd")
const Houses := preload("res://play/houses.gd")
const Cottage := preload("res://core/cottage.gd")
const Town := preload("res://play/town_data.gd")
var main:Node
var play:Node
var checks:=0
var failed:=0
var args:=OS.get_cmdline_user_args()

func _initialize()->void:run.call_deferred()

func check(ok:bool,what:String)->void:
	checks+=1
	if not ok:
		failed+=1
		print("FAIL ",what)

func frames(n:int)->void:
	for i in n:await process_frame

func arg(i:int,other:="")->String:return args[i] if args.size()>i else other

func run()->void:
	main=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(main)
	await frames(8)
	play=main.play
	RenderingServer.render_loop_enabled=false # only "light" draws; safe with --fixed-fps, the game has no GPU particles here
	await call(arg(0,"moves"))
	print("FEEL_RESULT %s checks=%d failed=%d"%[" ".join(args),checks,failed])
	quit(1 if failed else 0)

func wear(model:String)->void:
	if model=="plush":return
	main.room.set_character_design({"model":model})
	for i in 900:
		await process_frame
		if main.room._atelier and main._loading_model.is_empty():return
	check(false,model+" loads")

func live(id:String)->void:
	check(main._switch_world(main.world_save.create_house("Feel "+id,Houses.plan(id))),id+" opens")

func center()->Vector3:return main.room._visual.global_transform*Vector3(0,.55,0)

## Rides for a while: the middle of her path must not wander, and she must stand in place afterwards.
func ride(name_:String,room:Node)->void:
	var early:=Vector3.ZERO
	var late:=Vector3.ZERO
	for i in 600:
		await process_frame
		if i<240:early+=center()/240.
		if i>=360:late+=center()/240.
	check(Vector2(early.x-late.x,early.z-late.z).length()<.12,"%s drifts %.2f"%[name_,Vector2(early.x-late.x,early.z-late.z).length()])
	var off:Vector3=center()-room._character.global_position
	check(Vector2(off.x,off.z).length()<1.,"%s leaves the seat %s"%[name_,off]) # a bounce goes up, never away
	room.unperch()
	await frames(50)
	check(Vector2(room._visual.position.x,room._visual.position.z).length()<.06,"%s stays shifted afterwards"%name_)

func place()->void:
	await wear(arg(1,"plush"))
	main.room.set_character_size("cozy")
	var row0:Dictionary=Cottage.furnished("Garden",0,0).layout[0].duplicate(true)
	var n:=-1
	for def in Catalog.get_defs():
		if def.id.begins_with("home_") and def.id[-1] in ["1","2","3"]:continue
		var poses:={}
		for x in play.actions({"catalog":def.id}):
			if x[2]=="pose":poses[x[3]]=1
		if poses.is_empty():continue
		n+=1
		if n%int(arg(3,"1"))!=int(arg(2,"0")):continue
		var row:=row0.duplicate(true)
		row.merge({"id":"thing","catalog":def.id,"x":0.,"yaw":0.,"variant":0,"support":"floor","group":"","state":false},true)
		var ok:=false
		for size in [1.,.85,.7,.55,.4]:
			for z in [-.9,0.,-.5,.4,-1.3,-1.7,.2]:
				for y in [0.,.045]:
					if ok:break
					row.merge({"scale":size,"z":z,"y":y},true)
					ok=main.placement.replace_layout([row])
		if not ok:continue # big pieces that only fit in a larger room
		await process_frame
		for pose in poses:
			var name_:="%s %s"%[def.id,pose]
			play._sit("thing",pose)
			await frames(40)
			check(not main.room.perched().is_empty(),name_+" sits")
			var node:Node3D=play.node_of("thing")
			var seat:float=main.room._perch.get("seat",0.)
			var gap:=_gap(node,main.room._character.global_position,seat)
			if pose!="bath" and not (pose=="sit_floor" and absf(seat-node.global_position.y)<.03): # she floats in the water, or sits on the room's own floor
				check(absf(gap)<=.06,"%s rests %.2f off the surface"%[name_,gap])
			if main.room.perched() not in ["lie","hammock","bath","bath_balls","shower"]:
				var roof:=_roof(node,main.room._character.global_position,seat)
				check(roof>(1.3 if main.room.perched() in ["bounce","boing"] else .85)*main.room.get_tall(),"%s: her head meets a roof %.2f up"%[name_,roof])
			await ride(name_,main.room)

## Free room straight above her, past her own cushion.
func _roof(node:Node3D,at:Vector3,seat:float)->float:
	var best:=INF
	for m:MeshInstance3D in node.find_children("*","MeshInstance3D",true,false):
		if m.mesh==null or not m.is_visible_in_tree():continue
		var solid:=m.mesh.generate_triangle_mesh()
		if solid==null:continue
		var inv:=m.global_transform.affine_inverse()
		var hit:Dictionary=solid.intersect_ray(inv*Vector3(at.x,seat+.25,at.z),(inv.basis*Vector3.UP).normalized())
		if not hit.is_empty():best=minf(best,(m.global_transform*hit.position).y-seat)
	return best

## How far the nearest real surface under her is from where she rests.
func _gap(node:Node3D,at:Vector3,seat:float)->float:
	var best:=9.
	for m:MeshInstance3D in node.find_children("*","MeshInstance3D",true,false):
		if m.mesh==null or not m.is_visible_in_tree():continue
		var solid:=m.mesh.generate_triangle_mesh()
		if solid==null:continue
		var inv:=m.global_transform.affine_inverse()
		for dx in [-.08,0.,.08]:
			for dz in [-.08,0.,.08]:
				var hit:Dictionary=solid.intersect_ray(inv*Vector3(at.x+dx,seat+.06,at.z+dz),(inv.basis*Vector3.DOWN).normalized())
				if hit.is_empty():continue
				var d:float=seat-(m.global_transform*hit.position).y
				if absf(d)<absf(best):best=d
	return best

func town()->void:
	await wear(arg(1,"plush"))
	for id in Town.PLACES.keys()+play.magic.Magic.ROOMS.keys():
		if not play.town.visit(id):
			check(false,id+" opens")
			continue
		await frames(20)
		for s in play.town.spots.duplicate():
			if not str(s.row[10]).begins_with("seat_") or s.row[3]=="slide":continue
			play.town._start(s)
			await frames(3)
			s.t=-1. # the ride would end by itself
			await ride("%s %s"%[id,s.row[0]],play.town._room())
			play.town.riding={}
		play.town.leave()
		await frames(10)

func moves()->void:
	await wear(arg(1,"plush"))
	var seen:={}
	for kind in play.Things.USES:
		for a in play.Things.USES[kind]:
			if a[2]!="move" or seen.has(a[3][0]):continue
			seen[a[3][0]]=1
			main.room.cancel_cozy_action()
			await frames(2)
			check(main.room.play_emote(a[3][0]) or main.room.busy(a[3][0],2.),"%s %s is a real move"%[kind,a[3][0]])
			var bones:={}
			for i in 30:
				await process_frame
				if i%6==0:bones[str(_pose())]=1
			check(bones.size()>2,"%s %s moves her"%[kind,a[3][0]])
	check(seen.size()>30,"many moves were tried")

func _pose()->Array:
	var out:=[]
	for n in main.room._character.find_children("*","Node3D",true,false):
		if n is Skeleton3D:
			for b in n.get_bone_count():out.append(n.get_bone_pose(b).basis.get_euler().snapped(Vector3.ONE*.002))
		elif out.size()<400:out.append(n.transform.basis.get_euler().snapped(Vector3.ONE*.002))
	return out

func each_room(go:Callable)->void:
	var n:=-1
	for id in Houses.PLANS:
		n+=1
		if n%int(arg(2,"1"))!=int(arg(1,"0")):continue
		live(id)
		for r in Houses.plan(id).rooms.size():
			main.go_to_room(r)
			await frames(70)
			await go.call("%s room %d"%[id,r])

func reach()->void:await each_room(_reach_room)

func _reach_room(name_:String)->void:
	var room:Node=main.room
	var start:Vector3=room._character.global_position
	for row in play.rows():
		if play.actions(row).is_empty():continue
		var on:Dictionary=row
		while not play.row_of(str(on.support)).is_empty():on=play.row_of(str(on.support))
		var def:=Catalog.get_def(on.catalog)
		room.unperch()
		room._character.global_position=start
		check(room.approach(play.node_of(on.id).global_position,def.size*float(on.scale)*.5,float(on.yaw),Callable()),"%s: she can get to %s"%[name_,row.catalog])
		room._land()
		room._clear_route()
		room._arrive=Callable()

var _solids:=[]
var _tri:={}
func camera()->void:await each_room(_camera_room)

func _camera_room(name_:String)->void:
	var room:Node=main.room
	var rig:Node=main.rig
	main._set_view("third")
	main._refresh_camera_obstacles()
	_solids=[]
	for m:MeshInstance3D in main.find_children("*","MeshInstance3D",true,false):
		if not m.is_visible_in_tree() or m.mesh==null or room._character.is_ancestor_of(m):continue
		var box:AABB=m.global_transform*m.get_aabb()
		if box.size.length()<.12:continue
		if not _tri.has(m.mesh):_tri[m.mesh]=m.mesh.generate_triangle_mesh()
		if _tri[m.mesh]:_solids.append([box,_tri[m.mesh],m.global_transform.affine_inverse(),m.name])
	var free:=[]
	for z in room.walk_size.y:
		for x in room.walk_size.x:
			if not room._grid.is_point_solid(Vector2i(x,z)):free.append(room._grid.get_point_position(Vector2i(x,z)))
	var rng:=RandomNumberGenerator.new()
	rng.seed=7
	for k in 14:
		var p:Vector2=free[rng.randi()%free.size()]
		room._character.position=Vector3(p.x,room.FLOOR_Y,p.y)
		rig._look_pitch=.32
		rig.look_along(rng.randf()*TAU)
		rig._ease_follow(9.)
		rig._ease_follow(9.)
		rig.transform=rig._follow_pose()
		var eye:Vector3=rig.global_position
		var head:Vector3=rig._follow_target()
		var d:=eye.distance_to(head)
		check(d>=1.1,"%s spot %d: camera too close %.2f"%[name_,k,d])
		check((eye-head).normalized().y<=.88,"%s spot %d: looks straight down"%[name_,k])
		check(_first(eye,head)>=d-.25,"%s spot %d: she is hidden"%[name_,k])
		var clear:=INF
		for o in [Vector2.ZERO,Vector2(-.75,0),Vector2(.75,0),Vector2(-.7,-.4),Vector2(.7,-.4),Vector2(0,.45),Vector2(0,-.5)]:
			clear=minf(clear,_first(eye,eye+rig.global_basis*Vector3(o.x,o.y,-1.).normalized()*.45))
		check(clear>.45,"%s spot %d: something in the lens"%[name_,k])

func _first(a:Vector3,b:Vector3)->float:
	var best:=INF
	for s in _solids:
		if s[0].intersects_segment(a,b)==null and not s[0].has_point(a):continue
		var h:Dictionary=s[1].intersect_segment(s[2]*a,s[2]*b)
		if not h.is_empty():best=minf(best,a.distance_to(s[2].affine_inverse()*h.position))
	return best

func screens()->void:
	root.size=[Vector2i(1280,720),Vector2i(1600,720),Vector2i(960,720),Vector2i(1680,720)][int(arg(1,"0"))]
	var sheet:Node=main.find_children("*","",true,false).filter(func(x):return x.has_method("go_back") and "page" in x)[0]
	await frames(3)
	var view:=root.get_visible_rect().size
	check(absf(view.aspect()-Vector2(root.size).aspect())<.02,"no black bars")
	for id in sheet.HUB.map(func(h):return h[1])+["hub"]:
		sheet.open(id)
		await frames(6)
		var glass:=Rect2(Vector2.ZERO,view).grow(2)
		var bad:={}
		var seen:=[]
		for c:Control in sheet.find_children("*","Control",true,false):
			if not c.is_visible_in_tree():continue
			var r:=c.get_global_rect()
			var scrolled:=false
			var p:=c.get_parent()
			while p and p!=sheet:
				if p is ScrollContainer:scrolled=true
				p=p.get_parent()
			if c is Label:
				var wide:float=c.get_theme_font("font").get_string_size(c.text,HORIZONTAL_ALIGNMENT_LEFT,-1,c.get_theme_font_size("font_size")).x
				if c.autowrap_mode==TextServer.AUTOWRAP_OFF and "\n" not in c.text and wide>r.size.x+3:bad["cut: "+c.text.left(50)]=1
				if c.autowrap_mode!=TextServer.AUTOWRAP_OFF and c.get_line_count()>c.get_visible_line_count():bad["cut lines: "+c.text.left(50)]=1
			if c is BaseButton:
				if not scrolled and not glass.encloses(r):bad["off the glass: "+str(c.get("text"))]=1
				for o in seen:
					if o[2]==scrolled and o[1].grow(-3).intersects(r.grow(-3)) and not o[0].is_ancestor_of(c):bad["covered: "+str(c.get("text"))]=1
				seen.append([c,r,scrolled])
		check(bad.is_empty(),"page %s %s"%[id,bad.keys().slice(0,4)])
		sheet.close()
		await frames(2)

func light()->void:
	live(arg(1,"manor"))
	main.hud.hide()
	for sky in ["clear","rain","snow"]:
		for time in ["day","night"]:
			play.set_time(time)
			play.weather.set_weather(sky)
			for r in main.cottage.rooms.size():
				main.go_to_room(r)
				await frames(40)
				main._set_view("third")
				await frames(40)
				_look("%s %s %s"%[sky,time,main.cottage.rooms[r].kind],await _shot())
			for id in ["beach","festival"]:
				if not play.town.visit(id):continue
				await frames(60)
				_look("%s %s %s"%[sky,time,id],await _shot())
				play.town.leave()
				await frames(10)

func _shot()->Image:
	RenderingServer.render_loop_enabled=true
	await frames(4)
	var im:=root.get_texture().get_image()
	RenderingServer.render_loop_enabled=false
	im.resize(200,150)
	return im

func _look(name_:String,im:Image)->void:
	var white:=0
	var black:=0
	for y in 150:
		for x in 200:
			var c:=im.get_pixel(x,y)
			if minf(c.r,minf(c.g,c.b))>.985:white+=1
			if maxf(c.r,maxf(c.g,c.b))<.03:black+=1
	check(white<3000,"%s is %d%% pure white"%[name_,white/300])
	check(black<3000,"%s is %d%% pure black"%[name_,black/300])

## The studio deliberately perches Melody 300m from the room. Only a live
## studio with its selected pose may use that location; never excuse off-stage drift.
func _silly_place_ok(sheet:Node,at:Vector3,off:Vector3)->bool:
	if not (at.is_finite() and off.is_finite() and at.y>-.5 and at.y<4. and Vector2(off.x,off.z).length()<2.2):return false
	var board:=sheet.get_node_or_null("Stage") as Studio
	if sheet.visible and sheet.page=="studio" and is_instance_valid(board):
		if not is_instance_valid(board.stage) or main.room.perched()!="pose_"+board.pose_id:return false
		var anchor:Vector3=main.room.to_local(board.stage.global_position)
		return Vector2(at.x-anchor.x,at.z-anchor.z).length()<.15
	return Vector2(at.x,at.z).length()<14.

func studio_bounds()->void:
	var sheet:Node=main.hud.play_sheet
	var hero:Node3D=main.room.get_character()
	var start:Vector3=hero.position
	var off:Vector3=main.room._visual.position
	check(_silly_place_ok(sheet,start,off),"normal room position")
	sheet.open("studio")
	await frames(4)
	var at:Vector3=hero.position
	off=main.room._visual.position
	check(Vector2(at.x,at.z).length()>14. and _silly_place_ok(sheet,at,off),"intentional Creator stage passes only while perched")
	check(not _silly_place_ok(sheet,at+Vector3.RIGHT,off),"one metre studio drift rejected")
	check(not _silly_place_ok(sheet,at,Vector3(3,0,0)),"visual drift still rejected on stage")
	sheet.close()
	await frames(4)
	check(not _silly_place_ok(sheet,at,off),"old studio location rejected after exit")
	check(_silly_place_ok(sheet,hero.position,main.room._visual.position) and hero.position.distance_to(start)<.15,"room position restored after studio")

func silly()->void:
	var rng:=RandomNumberGenerator.new()
	rng.seed=int(arg(1,"1"))
	live(Houses.PLANS.keys()[rng.randi()%Houses.PLANS.size()])
	var sheet:Node=main.find_children("*","",true,false).filter(func(x):return x.has_method("go_back") and "page" in x)[0]
	var pages:Array=sheet.HUB.map(func(h):return h[1])
	var last:=[]
	var t:=0
	while t<36000:
		var what:int=rng.randi()%13
		var did:=str(what)
		var rows:Array=play.rows().filter(func(r):return not play.actions(r).is_empty())
		match what:
			0,1,2,3:
				if not rows.is_empty() and not play.town.on():
					var row:Dictionary=rows[rng.randi()%rows.size()]
					var acts:Array=play.actions(row)
					var a:Array=acts[rng.randi()%acts.size()]
					did="use %s %s"%[row.catalog,a[0]]
					play.use(row,a)
			4:
				var to:int=rng.randi()%main.cottage.rooms.size()
				did="room %d"%to
				if not play.town.on():main.go_to_room(to)
			5:
				var view:String=["third","first","dollhouse"][rng.randi()%3]
				did="view "+view
				if not play.town.on():main._set_view(view)
			6:
				did="model"
				main._character_model_requested(["classic","atelier_25","atelier_07","atelier_60"][rng.randi()%4])
			7,8:
				var page:String=pages[rng.randi()%pages.size()]
				did="page "+page
				sheet.open(page)
				await frames(4)
				var buttons:Array=sheet.find_children("*","BaseButton",true,false).filter(func(b):return b.is_visible_in_tree() and not b.disabled)
				if not buttons.is_empty():
					var b:BaseButton=buttons[rng.randi()%buttons.size()]
					did+=" > "+str(b.accessibility_name)
					b.pressed.emit()
			9:
				did="close"
				sheet.close()
			10:
				var id:String=Town.PLACES.keys()[rng.randi()%Town.PLACES.size()]
				did="town "+id
				if play.town.on():play.town.leave()
				else:play.town.visit(id)
			11:
				var moves_:Array=main.room.get_emote_options()
				var e:Variant=moves_[rng.randi()%moves_.size()]
				did="emote"
				main.room.play_emote(e.id if e is Dictionary else str(e))
			12:
				did="walk and save"
				var w:Vector2i=main.room.walk_size
				main.room.set_character_target(main.room.to_global(Vector3(rng.randf_range(-.5,.5)*w.x*.2,0,rng.randf_range(-.5,.5)*w.y*.2)))
				play.store.dirty=true
				check(play.store.save(),"play data saves")
		last.append(did)
		if last.size()>6:last.pop_front()
		var wait:=rng.randi_range(5,160)
		t+=wait
		await frames(wait)
		var at:Vector3=main.room._character.position
		var off:Vector3=main.room._visual.position
		var fine:=_silly_place_ok(sheet,at,off)
		check(fine,"she is in her place: %s %s after %s"%[at,off,last])
		if not fine:main.room.unperch()
