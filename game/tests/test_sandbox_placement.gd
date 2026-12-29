extends SceneTree
const Room=preload("res://scene/room.gd")
const Placement=preload("res://scene/sandbox_placement.gd")
const Catalog=preload("res://scene/catalog.gd")
var checks:=0
var failures:=0
var room:Node3D
var p:Node3D
func _initialize()->void: call_deferred("_run")
func ck(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		printerr("SANDBOX FAIL: ",label," / ", p.last_error if p else "-")
func row(id:String)->Dictionary:
	for r in p.get_layout():
		if r.id==id:return r
	return {}
func record(id:String,sku:String,x:float,z:float,scale_v:=1.0,y:=0.045,support:="floor")->Dictionary:
	return {"id":id,"catalog":sku,"x":x,"y":y,"z":z,"yaw":0.0,"scale":scale_v,"variant":0,"support":support,"group":"","state":false}
func smallest(mount:String)->String:
	var best:=INF
	var found:=""
	for d in Catalog.get_defs():
		if d.mount!=mount:continue
		var footprint:float=d.size.x*d.size.y
		if footprint<best:
			found=d.id;best=footprint
	return found
func _run()->void:
	room=Room.new()
	root.add_child(room)
	room.set_process(false)
	room.set_playing(true)
	p=Placement.new()
	room.add_child(p)
	ck(p.setup(room),"room setup")
	ck(p.get_layout().is_empty(),"no item economy or initial locks")
	ck(p.add_item("unknown",Vector3(2,0,2)).is_empty(),"unknown SKU rejected")
	ck(p.add_item("berry_cushion",Vector3(.77,0,.67)).is_empty(),"Melody and permanent spawn protected")
	ck(p.add_item("berry_cushion",Vector3(-2.20,0,0)).is_empty(),"furnished room's original bed protected")
	ck(p.set_snap("free",.10),"free placement")
	var a:String=p.add_item("berry_cushion",Vector3(2.52,0,1.72))
	ck(not a.is_empty(),"actual cushion created")
	var snapshot:Array=p.get_layout()
	ck(p.add_item("honey_basket",Vector3(2.52,0,1.72)).is_empty() and p.get_layout()==snapshot,"collision rejected atomically")
	ck(not p.move_selected(Vector3(INF,0,0)) and p.get_layout()==snapshot,"nonfinite move rejected")
	ck(p.set_snap("grid",.10),"adjustable grid")
	ck(not p.set_snap("unknown",.1),"unknown snap rejected")
	ck(p.move_selected(Vector3(2.53,0,1.57)),"grid move")
	ck(is_equal_approx(row(a).x,2.5) and is_equal_approx(row(a).z,1.6),"grid snaps horizontal coordinates")
	ck(p.rotate_selected(45),"arbitrary yaw")
	ck(is_equal_approx(row(a).yaw,45),"45-degree transform retained")
	ck(p.resize_selected(.75),"uniform resize")
	ck(is_equal_approx(row(a).scale,.75),"scale committed")
	ck(not p.resize_selected(100),"scale limit")
	ck(p.set_variant(3) and row(a).variant==3,"material variant selected")
	ck(not p.set_variant(999),"invalid variant")
	var layout_before:Array=p.get_layout()
	ck(p.set_style("clay") and p.get_layout()==layout_before,"style preserves transforms")
	ck(p.set_style("plush") and p.get_layout()==layout_before,"round-trip visual style")
	ck(p.duplicate_selected(),"free duplicate")
	ck(p.get_layout().size()==2 and row(a).id==a,"multiple same-SKU instances")
	var duplicate_id:String=p.get_selection()[0]
	ck(p.select(a) and p.select(duplicate_id,true),"multiple selected")
	ck(p.group_selected() and row(a).group==row(duplicate_id).group and not row(a).group.is_empty(),"persistent group")
	var grouped:Array=p.get_layout()
	ck(p.ungroup_selected() and row(a).group.is_empty() and row(duplicate_id).group.is_empty(),"ungroup")
	ck(p.undo() and p.get_layout()==grouped,"undo group transform")
	ck(p.redo() and row(a).group.is_empty(),"redo ungroup")
	ck(p.select(a) and p.remove_selected() and row(a).is_empty(),"remove item")
	ck(p.undo() and not row(a).is_empty(),"undo remove")
	ck(p.redo() and row(a).is_empty(),"redo remove")
	ck(p.replace_layout([]) and p.get_layout().is_empty(),"clear layout")
	ck(room.set_template("blank"),"blank template frees prior furniture area")
	var table:String=p.add_item("tea_table",Vector3(-2.45,0,-1.45))
	ck(not table.is_empty(),"table placed in blank bedroom")
	var table_def:=Catalog.get_def("tea_table")
	var sku:=smallest("table")
	var child:String=p.add_item(sku,Vector3(-2.45,0,-1.45),table)
	ck(not child.is_empty(),"tabletop prop placed on real support")
	if not child.is_empty():
		ck(is_equal_approx(row(child).y,.045+float(table_def.surface_height)),"height derives from support surface")
		layout_before=p.get_layout()
		ck(p.add_item(sku,Vector3(2.7,0,1.8),table).is_empty() and p.get_layout()==layout_before,"overhang rejected atomically")
		ck(p.select(table) and p.move_by(Vector3(.2,0,0)),"support moves subtree")
		ck(is_equal_approx(row(child).x,row(table).x),"support child carried with parent")
		ck(p.rotate_selected(90) and is_equal_approx(row(child).yaw,90),"support rotation carries child")
		ck(p.resize_selected(.85) and is_equal_approx(row(child).scale,.85),"support resize scales child")
		ck(is_equal_approx(row(child).y,.045+float(table_def.surface_height)*.85),"scaled support height recalculated")
		var bad:Array=p.get_layout()
		for r in bad:
			if r.id==child:r.y+=1.0
		layout_before=p.get_layout()
		ck(not p.replace_layout(bad) and p.get_layout()==layout_before,"floating saved prop rejected")
		bad=p.get_layout()
		for r in bad:
			if r.id==child:r.support=child
		ck(not p.replace_layout(bad) and p.get_layout()==layout_before,"cyclic support rejected")
		var parsed:Variant=JSON.parse_string(JSON.stringify(layout_before,"",true,true))
		ck(parsed is Array and p.replace_layout(parsed) and p.get_layout()==layout_before,"JSON round-trip canonical layout")
		ck(p.select(table) and p.remove_selected() and p.get_layout().is_empty(),"removing support cascades descendants")
	else:
		p.replace_layout([])
	# Wall decoration aligns flush, is not a floor obstacle; central window is protected.
	var wall:=smallest("wall")
	var wid:String=p.add_item(wall,Vector3(2.5,2.0,-2.48),"wall_back")
	ck(not wid.is_empty(),"wall decoration mounted back wall")
	if not wid.is_empty():
		var wr:=row(wid)
		ck(is_equal_approx(wr.z,-2.48+float(Catalog.get_def(wall).size.y)*.5),"wall mount flush")
		ck(not p.rotate_selected(45),"wall cannot detach through rotation")
		ck(p.add_item(wall,Vector3(-.8,2.0,-2.48),"wall_back").is_empty(),"actual window kept clear")
		var left:String=p.add_item(wall,Vector3(-3.4,2.0,-.9),"wall_left")
		ck(not left.is_empty() and is_equal_approx(row(left).yaw,90),"left wall normal orientation")
		p.replace_layout([])
	for d in Catalog.get_defs():
		if d.get("interactive")=="lamp" and d.mount=="floor":
			var lamp_id:String=p.add_item(d.id,Vector3(2.5,0,1.65))
			ck(not lamp_id.is_empty(),"interactive floor lamp")
			if not lamp_id.is_empty():
				ck(p.toggle_state() and row(lamp_id).state,"lamp on")
				ck(p.toggle_state() and not row(lamp_id).state,"lamp off")
			break
	p.replace_layout([])
	# Bench has a backrest above the usable seat; support metadata defines
	# a real offset surface rather than accepting arbitrary intersections.
	var bench_id:String=p.add_item("window_bench",Vector3(-2.45,0,-.95))
	ck(not bench_id.is_empty(),"blank template bench")
	var bench_def:=Catalog.get_def("window_bench")
	var bench_offset:Vector2=bench_def.surface_offset
	var bench_row:=row(bench_id)
	var bench_child:String=p.add_item(sku,Vector3(bench_row.x+bench_offset.x,0,bench_row.z+bench_offset.y),bench_id)
	ck(not bench_child.is_empty(),"bench lower declared seating surface accepts small prop")
	if not bench_child.is_empty():
		ck(is_equal_approx(row(bench_child).y,.045+float(bench_def.surface_height)),"bench item height is actual seat not backrest top")
	p.replace_layout([])
	var shelf_id:String=p.add_item("scallop_shelf",Vector3(2.3,1.65,-2.48),"wall_back")
	ck(not shelf_id.is_empty(),"real wall shelf mounted")
	if not shelf_id.is_empty():
		var sr:=row(shelf_id)
		var child_id:String=p.add_item(sku,Vector3(sr.x,0,sr.z),shelf_id)
		ck(not child_id.is_empty(),"wall shelf functions as actual prop support")
		if not child_id.is_empty():
			var before_y:=float(row(child_id).y)
			ck(p.select(shelf_id) and p.move_selected(Vector3(-3.4,1.85,-1.3),"wall_left"),"moving wall shelf onto other wall carries contents")
			ck(is_equal_approx(row(shelf_id).yaw,90) and is_equal_approx(row(child_id).yaw,90) and float(row(child_id).y)>before_y,"shelf contents rotate and move at proper height")
			ck(p.resize_selected(1.7),"wall shelf and its props scale together while staying flush")
			ck(is_equal_approx(row(child_id).x,row(shelf_id).x),"wall resize moves child with mounting correction")
	p.replace_layout([])
	# Group motion and picking from a live camera, including new item ray
	# support targeting while its potential furniture support is selected.
	var q1:String=p.add_item("berry_cushion",Vector3(-2.3,0,0))
	var q2:String=p.add_item("honey_basket",Vector3(-1.3,0,0))
	ck(not q1.is_empty() and not q2.is_empty(),"group motion fixture")
	if not q1.is_empty() and not q2.is_empty():
		ck(p.select(q1) and p.select(q2,true) and p.group_selected(),"group selected")
		var before1:=float(row(q1).z)
		var before2:=float(row(q2).z)
		ck(p.select(q1) and p.move_by(Vector3(0,0,.7)),"single selection moves whole group")
		ck(is_equal_approx(row(q1).z,before1+.7) and is_equal_approx(row(q2).z,before2+.7),"both group members follow")
	p.replace_layout([])
	var camera:=Camera3D.new()
	root.add_child(camera)
	camera.position=Vector3(0,10,0)
	camera.rotation_degrees=Vector3(-90,0,0)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=8
	camera.make_current()
	root.size=Vector2i(1280,720)
	var ray_table:String=p.add_item("tea_table",Vector3(-2.2,0,-1.2))
	ck(not ray_table.is_empty(),"ray table fixture")
	if not ray_table.is_empty():
		var trow:=row(ray_table)
		var center:=Vector3(trow.x,trow.y+float(Catalog.get_def("tea_table").surface_height),trow.z)
		var pixel:=camera.unproject_position(center)
		ck(p.select_at(camera,pixel)==ray_table,"actual camera ray picks nearest catalog item")
		var target:Dictionary=p.target_from_ray(camera,pixel,sku)
		ck(target.get("support")==ray_table,"adding tabletop item can target selected table")
		if target.get("support")==ray_table:
			ck(not p.add_item(sku,target.position,target.support).is_empty(),"ray target adds onto true surface")
	camera.queue_free()
	p.replace_layout([])
	# Real 100-object stress in blank template. Smallest actual tabletop model
	# may be placed on floor. No hidden count-only or placeholder object.
	var rows:Array=[]
	var d:=Catalog.get_def(sku)
	var spacing:=maxf(.18,maxf(d.size.x,d.size.y)*.35+.02)
	for iz in range(30):
		for ix in range(34):
			var x:float=-3.28+ix*spacing
			var z:float=-2.33+iz*spacing
			if x>3.27 or z>2.33:continue
			if absf(x-.77)<.83 and absf(z-.67)<.83:continue
			if rows.size()<100:rows.append(record("stress_%d"%rows.size(),sku,x,z,.35))
	ck(rows.size()==100,"stress fixture generated 100 legal intended placements")
	var started:=Time.get_ticks_msec()
	ck(p.replace_layout(rows),"100 real catalog instances committed")
	var elapsed:=Time.get_ticks_msec()-started
	var node_count:=0
	var mesh_count:=0
	for n in p.get_children():
		if String(n.name).begins_with("Item_"):
			node_count+=1
			mesh_count+=n.find_children("*","MeshInstance3D",true,false).size()
	ck(p.get_layout().size()==100 and node_count==100 and mesh_count>=100,"actual 100 node and visible mesh instances")
	ck(p.replace_layout([]) and p.get_layout().is_empty(),"clear stress fixture safely")
	ck(room.set_character_target(Vector3(-2.4,0,-1.4)),"blank navigation cells restored after clearing all furniture")
	print("SANDBOX_PHASE1 checks=",checks," failed=",failures," stress_items=",node_count," actual_meshes=",mesh_count," host_commit_ms=",elapsed)
	quit(0 if failures==0 else 1)
