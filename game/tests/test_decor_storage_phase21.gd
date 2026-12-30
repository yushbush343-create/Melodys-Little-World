extends SceneTree
## Exercise editing through real generated meshes, not just round-tripping JSON.
const Store=preload("res://core/world_save.gd")
const Placement=preload("res://scene/sandbox_placement.gd")
const Stickers=preload("res://scene/surface_stickers.gd")
const Catalog=preload("res://scene/catalog.gd")
class TestRoom extends Node3D:
	func get_placement_blocks()->Array:return []
	func set_dynamic_blocks(_blocks:Array)->bool:return true
var checks:=0
var failed:=0
var place:Node3D
func _initialize()->void:_run.call_deferred()
func ck(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failed+=1
		printerr("QA21 DECOR FAIL: ",label," / ",place.last_error if place else "-")
func done()->void:
	print("QA21_DECOR_STORAGE_RESULT checks=%d failed=%d"%[checks,failed])
	quit(0 if failed==0 else 1)
func item(id:String,sku:String,x:float,z:float)->Dictionary:
	return {"id":id,"catalog":sku,"x":x,"y":.045,"z":z,"yaw":0.0,"scale":1.0,"variant":0,"support":"floor","group":"","state":false}
func design()->Dictionary:
	var cells:=".".repeat(256)
	for i in 16:
		cells=cells.substr(0,17*i)+str(i%8)+cells.substr(17*i+1)
	return {"cells":cells,"colors":["#df6a99","#eee3f0","#678818","#532942","#aa1311","#cc2133","#008086","#ff7800"],"repeat":2}
func save_payload(path:String,raw:Dictionary)->void:
	var f:=FileAccess.open(path,FileAccess.WRITE)
	assert(f!=null and f.store_string(JSON.stringify(raw,"",true,true)))
	f.close()
func eq(a:Variant,b:Variant)->bool:
	if a is float and b is float:return is_equal_approx(a,b)
	if a is Array and b is Array:
		if a.size()!=b.size():return false
		for i in a.size():
			if not eq(a[i],b[i]):return false
		return true
	if a is Dictionary and b is Dictionary:
		if a.size()!=b.size():return false
		for k in a:
			if not b.has(k) or not eq(a[k],b[k]):return false
		return true
	return typeof(a)==typeof(b) and a==b
func pick_camera(target:Vector3)->Camera3D:
	var cam:=Camera3D.new()
	root.add_child(cam)
	cam.position=target+Vector3(0,0,2.7)
	cam.look_at(target)
	cam.current=true
	cam.force_update_transform()
	return cam
func run_disk(layout:Array)->void:
	var world_dir:=ProjectSettings.globalize_path("user://decor-storage-qa21-"+str(OS.get_process_id()))
	var s:=Store.new(world_dir,world_dir+"/none.json")
	var id:=s.get_active_id()
	var other:=s.create_world("Other room","blank")
	var d:=Store.default_state();d.template="blank";d.style="toy"
	d.layout=layout
	d.wardrobe={"choices":{"dress":"tulip_tea_frock","hat":"berry_beret"},"colors":{"dress_trim":"#CCDDEE"}}
	ck(s.save_world(id,d) and s.select_world(id),"current writer stores full outfit and furniture decoration")
	if id.is_empty() or not FileAccess.file_exists(s._base(id)):
		ck(false,"world created on disk");return
	var expected:=s.load_world(id)
	ck(eq(d,expected),"canonical decoration records survive actual disk")
	var original:=FileAccess.get_file_as_string(s._base(id))
	if not eq(d,expected):return
	var payload:Dictionary=JSON.parse_string(original)
	ck(int(payload.version)==5 and int(JSON.parse_string(FileAccess.get_file_as_string(s._active_path())).version)==5,"world and active marker now v5")
	var reopened:=Store.new(world_dir,world_dir+"/none.json")
	ck(reopened.get_active_id()==id and eq(reopened.load_world(id),expected),"new store restores complete design and original item IDs")
	ck(place.replace_layout([]) and place.replace_layout(reopened.load_world(id).layout),"real scene rebuilds both drawn and sticker geometry from disk")
	ck(get_drawer().get_child_count()>0 and get_drawer().material_overlay!=null,"reconstructed drawer retains actual sticker mesh and fabric material")
	ck(s.load_world(other).layout.is_empty() and not s.load_world(other).has("wardrobe"),"other world stays independent")
	for field in ["patterns","stickers"]:
		for bad in [null,18,"path",{"unknown":"../escape"}]:
			var invalid:=d.duplicate(true);invalid.layout[0][field]=bad
			ck(not s.save_world(id,invalid),"invalid "+field+" never replaces saved design")
	var invalid:=d.duplicate(true)
	invalid.layout[0].patterns.upper_drawer.cells="9".repeat(256)
	ck(not s.save_world(id,invalid),"bad fabric alphabet rejected")
	invalid=d.duplicate(true);invalid.layout[0].patterns.upper_drawer.cells=".".repeat(257)
	ck(not s.save_world(id,invalid),"oversized painted grid rejected")
	invalid=d.duplicate(true);invalid.layout[0].patterns.upper_drawer.colors.resize(9)
	ck(not s.save_world(id,invalid),"oversized palette rejected")
	invalid=d.duplicate(true)
	for key in ["cabinet","drawers","legs","top"]:invalid.layout[0].patterns[key]=design()
	ck(not s.save_world(id,invalid),"four painted regions per item enforced")
	invalid=d.duplicate(true);invalid.layout[0].stickers[0].p=[0.0,0.0,0.0]
	ck(not s.save_world(id,invalid),"structurally valid but floating anchor cannot replace saved furniture")
	invalid=d.duplicate(true);invalid.layout[0].stickers.resize(7)
	ck(not s.save_world(id,invalid),"oversized sticker set rejected")
	invalid=d.duplicate(true);invalid.layout[0].stickers.append(invalid.layout[0].stickers[0].duplicate(true))
	ck(not s.save_world(id,invalid),"duplicate sticker ID rejected")
	for pair in [["angle",361],["section","../body"],["kind","res://asset"],["color","#0GGGGG"],["n",[0,0,0]],["p",[100,200,300]]]:
		invalid=d.duplicate(true);invalid.layout[0].stickers[0][pair[0]]=pair[1]
		ck(not s.save_world(id,invalid),"malformed sticker "+str(pair[0])+" rejected")
	ck(FileAccess.get_file_as_string(s._base(id))==original,"entire previous primary byte stream unchanged by rejected saves")
	var blank:=Store.default_state();blank.template="blank"
	var plain:=item("dresser","scallop_dresser",-2,-1)
	blank.layout=[plain];blank.style="toy"
	blank.layout[0]["part_colors"]={"upper_drawer":"#8A743B"}
	blank.wardrobe={"choices":{"hat":"berry_beret"}}
	for version in [2,3]:
		var old:=payload.duplicate(true);old.version=version;old.state=blank.duplicate(true)
		if version==2:
			old.state.style="plush";old.state.erase("wardrobe");old.state.layout[0].erase("part_colors")
		var legacy_expected:Dictionary=old.state.duplicate(true)
		save_payload(s._base(id),old);save_payload(s._active_path(),{"version":version,"active":id})
		var raw:=FileAccess.get_file_as_string(s._base(id))
		ck(Store.new(world_dir,world_dir+"/none.json").get_active_id()==id and eq(s.load_world(id),legacy_expected),"legacy v%d color/wardrobe shape remains readable"%version)
		ck(FileAccess.get_file_as_string(s._base(id))==raw,"reading v%d does not rewrite bytes"%version)
		for field in ["patterns","stickers"]:
			old.state.layout[0][field]={} if field=="patterns" else []
			save_payload(s._base(id),old)
			ck(s._inspect(s._base(id),id).status=="invalid","old v%d rejects even empty future field %s"%[version,field])
			old.state.layout[0].erase(field)
		if version==3:
			old.state.wardrobe.choices["dress"]="tulip_tea_frock"
			save_payload(s._base(id),old)
			ck(s._inspect(s._base(id),id).status=="invalid","old v3 rejects future wardrobe slot")
			old.state.wardrobe.choices.erase("dress")
		save_payload(s._base(id),old)
		ck(s.save_world(id,legacy_expected) and int(JSON.parse_string(FileAccess.get_file_as_string(s._base(id))).version)==5,"successful edit upgrades v%d to v5"%version)
	# Real QA2.1 v4 commercial-era fixture uses actual ray-placed anchor and
	# authored fabric. No new schema-5 keys or wardrobe additions are required.
	var v4:=payload.duplicate(true);v4.version=4;v4.state=d
	save_payload(s._base(id),v4);save_payload(s._active_path(),{"version":4,"active":id})
	var v4_bytes:=FileAccess.get_file_as_string(s._base(id))
	var old_decor:=Store.new(world_dir,world_dir+"/none.json")
	ck(old_decor.get_active_id()==id and eq(old_decor.load_world(id),expected),"explicit v4 fixture retains actual paint, anchor and old outfit")
	ck(FileAccess.get_file_as_string(s._base(id))==v4_bytes,"v4 decorated world is not rewritten during migration reads")
	ck(s.save_world(id,d) and int(JSON.parse_string(FileAccess.get_file_as_string(s._base(id))).version)==5,"v4 decorated world next save upgrades version only")
	var plain_ink:=d.duplicate(true);plain_ink.layout[0].patterns.upper_drawer.cells=".".repeat(256)
	plain_ink.layout[0].stickers=[]
	ck(s.save_world(other,plain_ink),"eraser-only design saves as bare furniture")
	var bare_row:Dictionary=s.load_world(other).layout[0]
	ck(not bare_row.has("patterns") and not bare_row.has("stickers") and bare_row.part_colors==d.layout[0].part_colors,"empty decoration fields omitted, not persisted as blank dictionaries")
	var newer:=d.duplicate(true);newer.layout[0].stickers[0].color="#223344"
	ck(s.save_world(id,newer),"store second revision")
	var broken:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(s._base(id)))
	broken.state.layout[0].patterns.upper_drawer.cells="bad"
	save_payload(s._base(id),broken)
	ck(eq(s.load_world(id),expected) and s.last_status=="recovered_backup","bad pattern on disk recovers prior exact fabric, sticker and wardrobe")
	broken.state=newer.duplicate(true);broken.state.layout[0].stickers[0].p=[0.0,0.0,0.0]
	save_payload(s._base(id),broken)
	ck(eq(s.load_world(id),expected) and s.last_status=="recovered_backup","corrupt geometric anchor in primary recovers valid backup")
	broken.version=6;save_payload(s._base(id),broken)
	ck(s.load_world(id).is_empty() and s.last_status=="unsupported_version" and not s.save_world(id,d),"unknown future primary not overwritten by otherwise valid backup")

func run_world_switch_rollback(layout:Array)->void:
	var game:Node=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	place=game.placement
	var state:=Store.default_state();state.template="blank";state.layout=layout
	state.wardrobe={"choices":{"dress":"tulip_tea_frock"}}
	ck(game._apply_world_data(state) and place.select("dresser"),"real game accepts decorated room with full outfit")
	ck(place.set_snap("free",.125) and place.set_part_color("legs","#343434") and place.set_part_color("legs","#F0F1A1") and place.undo(),"builds real simultaneous undo and redo histories")
	var expected:Dictionary=game._capture_state()
	var history:Dictionary=place.capture_editor_history()
	var invalid:=expected.duplicate(true)
	invalid.style="anime";invalid.layout[0].scale=.00001;invalid.wardrobe={}
	ck(not game._apply_world_data(invalid),"spatially invalid candidate rejected after old world staged")
	ck(eq(game._capture_state(),expected) and place.capture_editor_history()==history,"world rejection restores exact layout, wardrobe, undo, redo, selection and snap")
	ck(place.get_selection()==["dresser"] and place.can_undo() and place.can_redo(),"prior single editable selection plus both stacks immediately usable")
	ck(place.redo() and place.get_selected_info().part_colors.legs=="#F0F1A1" and place.undo() and eq(game._capture_state(),expected),"restored transactions still publish meaningful geometry")
	ck(place.undo() and not place.get_selected_info().part_colors.has("legs") and place.get_selected_info().patterns==layout[0].patterns and place.get_selected_info().stickers==layout[0].stickers,"oldest restored edit keeps unrelated decoration and anchor exact")
	# Exercise the second failure path: the intended room has already been
	# built successfully, but a future staging envelope prevents pointer commit.
	var target:String=game.world_save.create_world("Switch rollback target","blank")
	var old_id:String=game.world_save.get_active_id()
	var completed:Dictionary=game._capture_state()
	var old_history:Dictionary=place.capture_editor_history()
	var pointer_path:String=game.world_save._active_path()
	save_payload(pointer_path+".tmp",{"version":90,"active":target})
	ck(not game._switch_world(target) and game.world_save.get_active_id()==old_id,"blocked active pointer does not publish a room switch")
	ck(eq(game._capture_state(),completed) and place.capture_editor_history()==old_history and place.can_redo(),"pointer rollback restores decorated room, outfit, selection, snap, and edit stacks")
	game.queue_free()
	await process_frame
	place=null

func get_drawer()->MeshInstance3D:return place.get_node("Item_dresser/Drawer") as MeshInstance3D
func _run()->void:
	root.size=Vector2i(1280,720)
	if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(Store.ROOT)):
		ck(false,"fresh isolated profile required; refusing to touch existing worlds");done();return
	var room:=TestRoom.new();root.add_child(room)
	place=Placement.new();room.add_child(place)
	ck(place.setup(room),"placement initialized")
	var base:=[item("dresser","scallop_dresser",-2,-1),item("other","ribbon_stool",1.9,-1)]
	ck(place.replace_layout(base) and place.select("dresser"),"real drawer selected")
	var fabric:=design()
	ck(place.set_part_color("upper_drawer","#A44F85") and place.set_pattern("upper_drawer",fabric),"same drawer region accepts color and freehand design")
	var info:Dictionary=place.get_selected_info()
	if not info.get("patterns",{}).has("upper_drawer"):
		ck(false,"rendered pattern is present");done();return
	ck(info.pattern_editable and info.sticker_editable and info.color_editable and info.pattern_parts.any(func(p):return p.id=="upper_drawer"),"selected context exposes editable region")
	ck(info.patterns.upper_drawer.cells==fabric.cells and info.patterns.upper_drawer.colors[0]=="#DF6A99","pixel painting canonical and not flattened into a preset")
	fabric.cells=".".repeat(256);info.patterns.clear()
	ck(place.get_selected_info().patterns.upper_drawer.cells!=fabric.cells,"no caller alias in saved painting")
	var drawer:=get_drawer()
	ck(drawer.material_overlay is ShaderMaterial,"paint visible on actual moving drawer section")
	var target:=drawer.to_global(Vector3(.18,.57,.2))
	var camera:=pick_camera(target)
	var screen:=camera.unproject_position(target)
	var before:Array=place.get_layout()
	ck(not place.add_sticker_from_ray(camera,Vector2(-999,-999),"heart","#FA8CB1",.08,0) and place.get_layout()==before,"miss does not create surface sticker or dirty layout")
	ck(place.add_sticker_from_ray(camera,screen,"heart","#fa8cb1",.08,12),"tap creates first real sticker on drawer")
	var stickers:Array=place.get_selected_info().stickers
	if stickers.size()!=1:
		ck(false,"actual sticker hit exists");done();return
	var rec:Dictionary=stickers[0]
	ck(rec.section=="Drawer" and rec.color=="#FA8CB1" and rec.id.begins_with("_s"),"exact clicked moving section, canonical colour and stable sticker ID")
	ck(get_drawer().get_child_count()>0,"actual sticker node attached under drawer")
	var node:Node3D=get_drawer().get_child(0)
	var closed:=node.global_position
	ck(place.toggle_state() and get_drawer().get_child(0).global_position.distance_to(closed)>.16,"attached sticker follows opened drawer")
	ck(place.get_selected_info().stickers[0]==rec and place.get_selected_info().patterns.has("upper_drawer"),"opening drawer preserves local anchor and fabric")
	ck(place.update_sticker(rec.id,{"angle":-33.0,"color":"#cc8172","size":.1}),"independent sticker recolor/turn/resize")
	ck(place.get_selected_info().stickers[0].color=="#CC8172" and place.get_selected_info().stickers[0].p==rec.p,"editing preserves surface anchor")
	var edited:Array=place.get_layout()
	for invalid in [{"p":[0,0,0]},{"id":"_s8"},{"size":999},{"angle":NAN},{"color":"invalid"},{}]:
		ck(not place.update_sticker(rec.id,invalid) and place.get_layout()==edited,"invalid sticker patch atomic")
	ck(not place.set_pattern("upper_drawer",{"cells":"bad"}) and place.get_layout()==edited,"malformed design leaves exact state")
	ck(place.remove_sticker(rec.id) and not place.get_layout()[0].has("stickers") and place.undo() and place.get_layout()==edited,"remove/undo restores exact annotation")
	ck(place.redo() and place.undo() and place.get_layout()==edited,"redo and undo preserve original sticker id")
	ck(place.reset_patterns() and not place.get_layout()[0].has("patterns") and place.undo() and place.get_layout()==edited,"reset painting retains stickers and undo restores exact painting")
	ck(place.set_style("anime") and place.set_variant(2) and place.set_style("toy") and get_drawer().material_overlay!=null and get_drawer().get_child_count()>0,"render rebuilt in alternate styles and palette with both layers")
	var latest:Array=place.get_layout()
	ck(place.duplicate_selected(),"duplicate decorated dresser")
	var copy:=place.get_selected_info() as Dictionary
	ck(copy.id!="dresser" and copy.patterns==latest[0].patterns and copy.stickers==latest[0].stickers and copy.part_colors==latest[0].part_colors,"duplicate deep-copies both decoration layers, palette, and part colors")
	ck(place.update_sticker(rec.id,{"color":"#EEEEEE"}) and place.select("dresser") and place.get_selected_info().stickers[0].color=="#CC8172","duplicate sticker edit isolated from original")
	ck(place.select(copy.id,true) and place.group_selected() and not place.get_selected_info().sticker_editable and not place.clear_stickers() and not place.reset_patterns(),"grouped edits fail atomically")
	ck(place.ungroup_selected() and place.select("dresser"),"single restored")
	var bad_rows:Array=place.get_layout()
	bad_rows[0].stickers[0].p=[0.0,0.0,0.0]
	var current:Array=place.get_layout();var live:Node3D=get_drawer();var history_size:int=place._undo.size()
	ck(not place.replace_layout(bad_rows) and place.get_layout()==current and get_drawer()==live and place._undo.size()==history_size,"plausible off-surface anchor rejects staged rebuild; no live instance/history touched")
	# Mount another dresser closer to the camera. The selected drawer is still
	# geometrically hit by the ray, but its surface is now completely occluded.
	var blocked:Array=latest.duplicate(true)
	blocked.append(item("occluder","scallop_dresser",-2,.25))
	ck(place.replace_layout(blocked) and place.select("dresser"),"occlusion setup")
	ck(not place.add_sticker_from_ray(camera,screen,"star","#FFFFFF",.09,0) and place.get_layout()==blocked,"closer actual furniture blocks clicks through to selected item")
	ck(place.replace_layout(latest) and place.select("dresser"),"restore decorated instance")
	for i in range(5):
		ck(place.add_sticker_from_ray(camera,screen,"star","#FEF0F3",.06,i*9),"legitimate sticker "+str(i+2))
	var capped:Array=place.get_layout()
	ck(capped[0].stickers.size()==6 and not place.add_sticker_from_ray(camera,screen,"star","#FFFFFF",.1,0) and place.get_layout()==capped,"six stickers allowed, seventh refused")
	ck(place.clear_stickers() and not place.get_layout()[0].has("stickers") and place.undo() and place.get_layout()==capped,"clear-all is exactly one reversible transaction")
	ck(place.replace_layout(latest),"restore one sticker with drawing for disk fixtures")
	run_disk(latest)
	camera.free();room.free();place=null
	await run_world_switch_rollback(latest)
	done()
