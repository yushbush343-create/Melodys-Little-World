extends SceneTree
const Store=preload("res://core/world_save.gd")
const Catalog=preload("res://scene/catalog.gd")
const Wardrobe=preload("res://scene/wardrobe.gd")
var checks:=0
var failed:=0
func _initialize()->void:_run.call_deferred()
func ck(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failed+=1
		printerr("QA2 CUSTOM SAVE FAIL: ",label)
func put(path:String,raw:String)->void:
	var f:=FileAccess.open(path,FileAccess.WRITE)
	assert(f)
	assert(f.store_string(raw))
	f.close()
func row(id:String,x:float)->Dictionary:
	return {"id":id,"catalog":"ribbon_stool","x":x,"y":.045,"z":-1.0,"yaw":0.0,"scale":1.0,"variant":0,"support":"floor","group":"","state":false}
func finish()->void:
	print("QA2_CUSTOM_SAVE_RESULT checks=%d failed=%d" % [checks,failed])
	quit(0 if failed==0 else 1)
func _run()->void:
	var path:=ProjectSettings.globalize_path("user://custom-save-qa2-"+str(OS.get_process_id()))
	if DirAccess.dir_exists_absolute(path):
		ck(false,"isolated storage required");finish();return
	var s:=Store.new(path,path+"/none.json")
	var id:=s.get_active_id()
	var other:=s.create_world("Independent world")
	var old:=Store.default_state()
	old.layout=[row("one",-2.0),row("two",-1.0)]
	ck(s.save_world(id,old),"prior rows persist without optional fields")
	ck(s.load_world(id)==old and not s.load_world(id).has("wardrobe"),"exact legacy canonical state persists")
	var v2:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(s._base(id)))
	v2.version=2
	put(s._base(id),JSON.stringify(v2))
	put(s._active_path(),JSON.stringify({"version":2,"active":id}))
	var prior_v2_bytes:=FileAccess.get_file_as_string(s._base(id))
	s=Store.new(path,path+"/none.json")
	ck(s.get_active_id()==id and s.load_world(id)==old,"real prior v2 slot and active pointer migrated on load")
	ck(FileAccess.get_file_as_string(s._base(id))==prior_v2_bytes,"reading old slot does not mutate bytes")
	var part:String=Catalog.get_color_parts("ribbon_stool")[0].id
	var d:=old.duplicate(true)
	d.style="anime"
	d.layout[0].part_colors={part:"#12abEF"}
	d.layout[1].part_colors={part:"#59ab70"}
	d.wardrobe={"choices":{"hat":"berry_beret","bag":"heart_pouch","sticker":"hood_star"},"colors":{"hood":"#ea99aa","outfit_primary":"#7711ff","hat_primary":"#22aabb","bag_trim":"#aa2244","sticker_primary":"#eebb77"}}
	var validation:Dictionary=Wardrobe.validate_state(d.wardrobe)
	ck(validation.get("ok",false),"wardrobe fixture accepted through shared validator")
	if not validation.get("ok",false):
		finish();return
	var expected:=d.duplicate(true)
	expected.layout[0].part_colors[part]="#12ABEF"
	expected.layout[1].part_colors[part]="#59AB70"
	expected.wardrobe=validation.state
	ck(s.save_world(id,d),"validated independent colors and wardrobe saved")
	var current:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(s._base(id)))
	ck(current.version==5,"new save uses schema v5, protecting against prior clients")
	ck(s.select_world(id) and JSON.parse_string(FileAccess.get_file_as_string(s._active_path())).version==5,"new active marker uses v5")
	ck(s.load_world(id)==expected,"canonical color + wardrobe + anime roundtrip")
	ck(s.load_world(id).wardrobe.choices.sticker=="hood_star" and s.load_world(id).wardrobe.colors.hat_primary=="#22AABB" and s.load_world(id).wardrobe.colors.bag_trim=="#AA2244" and s.load_world(id).wardrobe.colors.sticker_primary=="#EEBB77","independent wearable and sticker overrides persisted")
	ck(Store.new(path,path+"/none.json").load_world(id)==expected,"actual local reopen roundtrip")
	var second:=Store.default_state()
	second.template="blank"
	ck(s.load_world(other)==second,"other world unaffected")
	var raw:=FileAccess.get_file_as_string(s._base(id))
	for invalid in ["#FF","#12345678","red",123,null,["#FFFFFF"],{"nested":"#ABCDEF"}]:
		var bad:=d.duplicate(true)
		bad.layout[0].part_colors={part:invalid}
		ck(not s.save_world(id,bad),"invalid color input not committed")
	for bad_override in [{"no_such_part":"#123456"},[],null,"#123456"]:
		var bad:=d.duplicate(true)
		bad.layout[0].part_colors=bad_override
		ck(not s.save_world(id,bad),"malformed override map rejected")
	for bad_wardrobe in [
		{"choices":{"hat":"not_in_catalog"}},{"choices":{"../path":"berry_beret"}},
		{"colors":{"hood":"#BAD"}},{"colors":{"unknown_region":"#123456"}},
		{"colors":{"hood":["#ABCDEF"]}},{"choices":{"hat":42}},{"choices":{"sticker":"berry_beret"}},{"colors":{"nonexistent_primary":"#FFFFFF"}},{"extra":{}},[],null]:
		var bad:=d.duplicate(true)
		bad.wardrobe=bad_wardrobe
		ck(not s.save_world(id,bad),"invalid wardrobe rejected as a unit")
	ck(FileAccess.get_file_as_string(s._base(id))==raw and s.load_world(id)==expected,"rejected updates never replace previous save bytes")
	var toy:=expected.duplicate(true)
	toy.style="toy"
	toy.wardrobe.colors.hood="#EECCAA"
	ck(s.save_world(id,toy),"toy style and altered wardrobe save")
	put(s._base(id),"{\"version\":")
	ck(s.load_world(id)==expected and s.last_status=="recovered_backup","truncated primary recovers independent colors and wardrobe from backup")
	ck(s.save_world(id,toy),"save after wardrobe backup recovery")
	var clear:=toy.duplicate(true)
	clear.wardrobe={"choices":{},"colors":{}}
	clear.layout[0].part_colors={}
	ck(s.save_world(id,clear),"clear wardrobe and part override saves")
	var cleared:=s.load_world(id)
	ck(not cleared.has("wardrobe") and not cleared.layout[0].has("part_colors") and cleared.layout[1].part_colors[part]=="#59AB70","empty extensions omitted, other color persists")
	ck(s.load_world(other)==second,"independent world unchanged after corruption and clear")
	finish()
