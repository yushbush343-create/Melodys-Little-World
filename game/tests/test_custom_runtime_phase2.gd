extends SceneTree
## Full-scene QA2: actual UI signals, real meshes/materials, world reset/restore.
const Store=preload("res://core/world_save.gd")
const Catalog=preload("res://scene/catalog.gd")
const Wardrobe=preload("res://scene/wardrobe.gd")
var checks:=0
var failed:=0
var game:Node
func _initialize()->void:_run.call_deferred()
func ck(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failed+=1
		printerr("QA2 RUNTIME FAIL: ",label)
func _launch()->void:
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
func _close()->void:
	game.queue_free()
	await process_frame
	await process_frame
func eq(a:Variant,b:Variant)->bool:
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
	if a is float and b is float:return absf(a-b)<.000001
	return typeof(a)==typeof(b) and a==b
func row(id:String,x:float,part:String,color:String)->Dictionary:
	return {"id":id,"catalog":"ribbon_stool","x":x,"y":.045,"z":-1.2,"yaw":0.0,"scale":1.0,"variant":0,"support":"floor","group":"","state":false,"part_colors":{part:color}}
func actor_meshes()->Dictionary:
	var model:Node3D=game.get("room").call("get_character_model")
	var result:Dictionary={}
	for child in model.find_children("*","MeshInstance3D",true,false):
		if child.mesh:
			result[str(model.get_path_to(child))]=child.mesh
	return result
func original_materials(original:Dictionary)->Dictionary:
	var model:Node3D=game.get("room").call("get_character_model")
	var result:Dictionary={}
	for path in original:
		var node:=model.get_node_or_null(NodePath(path)) as MeshInstance3D
		if node==null:continue
		var materials:Array=[]
		for i in node.mesh.get_surface_count():
			var m:Material=node.get_active_material(i)
			if m is StandardMaterial3D:
				materials.append([m.albedo_color,m.albedo_texture])
			elif m is ShaderMaterial:
				materials.append([m.shader,m.resource_name,m.get_shader_parameter("tint")])
			else:
				materials.append(m)
		result[path]=materials
	return result
func retained(original:Dictionary)->bool:
	var current:=actor_meshes()
	for path in original:
		if not current.has(path) or current[path]!=original[path]:return false
	return true
func item_color_bytes(id:String)->PackedByteArray:
	var p:Node3D=game.get("placement")
	var item:Node3D=p.get_node_or_null("Item_"+id)
	var data:=PackedByteArray()
	if item==null:return data
	for child in item.find_children("*","MeshInstance3D",true,false):
		for surface in child.mesh.get_surface_count():
			var c:Variant=child.mesh.surface_get_arrays(surface)[Mesh.ARRAY_COLOR]
			if c is PackedColorArray:data.append_array(c.to_byte_array())
	return data
func wearable_bytes(slot:String)->PackedByteArray:
	var model:Node3D=game.get("room").call("get_character_model")
	var node:=model.find_child("Equipped_"+slot,true,false) as Node3D
	if node==null:return PackedByteArray()
	var wearable:=node.get_node_or_null("WearableSurface") as MeshInstance3D
	if wearable==null or wearable.mesh==null:return PackedByteArray()
	return wearable.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR].to_byte_array()
func finish()->void:
	print("QA2_RUNTIME_RESULT checks=%d failed=%d" % [checks,failed])
	quit(0 if failed==0 else 1)

func _run()->void:
	root.size=Vector2i(1280,720)
	if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(Store.ROOT)):
		ck(false,"fresh isolated XDG data required");finish();return
	var world:=Store.new()
	var a:=world.get_active_id()
	var b:=world.create_world("Custom look","blank")
	var c:=world.create_world("Damaged wardrobe","blank")
	var part:String=Catalog.get_color_parts("ribbon_stool")[0].id
	var target:=Store.default_state()
	target.template="blank"
	target.style="anime"
	target.layout=[row("first",-2.2,part,"#1360AB"),row("second",-1.2,part,"#EF10AB")]
	target.wardrobe=Wardrobe.validate_state({"choices":{"hat":"berry_beret","bow":"star_bow","sticker":"hood_heart"},"colors":{"hood":"#E2BB66","outfit_trim":"#FDA2ED","hat_primary":"#C48320","sticker_primary":"#70AA90"}}).state
	ck(world.save_world(b,target),"valid independent color and wardrobe world fixture")
	var invalid:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(world._base(c)))
	invalid.state.wardrobe={"choices":{"hat":"not_valid"}}
	var f:=FileAccess.open(world._base(c),FileAccess.WRITE);f.store_string(JSON.stringify(invalid));f.close()
	await _launch()
	var hud:Control=game.get("hud")
	var p:Node3D=game.get("placement")
	var original:=actor_meshes()
	var original_mats:=original_materials(original)
	ck(original.size()==119,"original hero contains exact 119 authored meshes")
	ck(game.get("wardrobe").get_state().is_empty(),"original wardrobe empty by default")
	hud.emit_signal("world_requested","select",b,"")
	await process_frame
	ck(Store.new().get_active_id()==b and eq(game.call("_capture_state"),target),"selected world restores complete wardrobe and part-color state")
	ck(retained(original),"custom appearance does not replace original hero geometry")
	ck(original_materials(original)!=original_mats,"actual original model material properties changed")
	ck(actor_meshes().size()>original.size(),"chosen accessories are actual attached mesh instances")
	ck(not wearable_bytes("sticker").is_empty(),"saved hood appliqué is an actual visible mesh")
	var first:=item_color_bytes("first")
	var second:=item_color_bytes("second")
	ck(not first.is_empty() and not second.is_empty() and first!=second,"live same-SKU meshes carry independent vertex colors")
	hud.emit_signal("edit_mode_requested")
	p.select("first")
	hud.emit_signal("item_color_requested",part,"#7843ef")
	await process_frame
	ck(p.get_layout()[0].part_colors[part]=="#7843EF","actual HUD item color signal updates selected part")
	ck(item_color_bytes("first")!=first and item_color_bytes("second")==second,"recolor changes real first mesh only")
	hud.emit_signal("item_colors_reset_requested")
	ck(not p.get_layout()[0].has("part_colors") and item_color_bytes("second")==second,"actual HUD item-wide reset clears selected model only")
	hud.emit_signal("edit_action_requested","undo")
	ck(p.get_layout()[0].part_colors[part]=="#7843EF","actual HUD undo restores custom color after reset")
	hud.emit_signal("wardrobe_choice_requested","bag","heart_pouch")
	hud.emit_signal("wardrobe_color_requested","hood","#aaffbb")
	await process_frame
	var new_look:Dictionary=game.get("wardrobe").get_state()
	ck(new_look.choices.get("bag")=="heart_pouch" and new_look.colors.get("hood")=="#AAFFBB","actual wardrobe HUD signals modify canonical appearance")
	var previous_hat:=wearable_bytes("hat")
	var previous_bag:=wearable_bytes("bag")
	var previous_sticker:=wearable_bytes("sticker")
	ck(not previous_hat.is_empty() and not previous_bag.is_empty() and not previous_sticker.is_empty(),"hat, bag and sticker have actual independent mesh color arrays")
	hud.emit_signal("wardrobe_color_requested","hat_primary","#ee6522")
	await process_frame
	ck(wearable_bytes("hat")!=previous_hat and wearable_bytes("bag")==previous_bag and wearable_bytes("sticker")==previous_sticker,"hat color affects its own geometry only")
	hud.emit_signal("wardrobe_color_requested","sticker_primary","#9955ee")
	await process_frame
	ck(wearable_bytes("sticker")!=previous_sticker and wearable_bytes("bag")==previous_bag,"sticker recolor independent from bag")
	ck(game.get("wardrobe").get_state().colors.hat_primary=="#EE6522" and game.get("wardrobe").get_state().colors.sticker_primary=="#9955EE","actual HUD per-wearable colors canonical")
	ck(retained(original) and actor_meshes().size()>original.size(),"new accessory and recolor preserve hero geometry")
	hud.emit_signal("style_requested","toy")
	await process_frame
	ck(p.get_style()=="toy" and p.get_layout()[0].part_colors[part]=="#7843EF" and p.get_layout()[1].part_colors[part]=="#EF10AB","actual style switch preserves independent colors")
	if game.get("editing"):hud.emit_signal("edit_mode_requested")
	var current:Dictionary=game.call("_capture_state")
	hud.emit_signal("wardrobe_choice_requested","hat","wrong")
	hud.emit_signal("wardrobe_color_requested","hood","#ff")
	ck(eq(game.call("_capture_state"),current),"invalid HUD wardrobe edits leave complete current state")
	var bad:=current.duplicate(true)
	bad.template="furnished"
	bad.layout=[]
	bad.style="plush"
	bad.wardrobe={"choices":{"hat":"unknown"}}
	ck(not game.call("_apply_world_data",bad),"invalid wardrobe in direct candidate rejects transaction")
	ck(eq(game.call("_capture_state"),current) and retained(original),"failed apply restores prior room, item colors, look and hero")
	hud.emit_signal("world_requested","select",c,"")
	ck(Store.new().get_active_id()==b and eq(game.call("_capture_state"),current),"corrupt target world never replaces active appearance")
	hud.emit_signal("world_requested","select",a,"")
	await process_frame
	ck(Store.new().get_active_id()==a and game.get("wardrobe").get_state().is_empty(),"first world restores original wardrobe")
	ck(actor_meshes().size()==original.size() and original_materials(original)==original_mats and retained(original),"all temporary accessories and color overrides reverted")
	ck(eq(Store.new().load_world(b),current),"dirty outgoing look and colors persist in correct slot")
	hud.emit_signal("world_requested","load",b,"")
	await process_frame
	ck(eq(game.call("_capture_state"),current),"load selected restores full independently saved appearance")
	await _close()
	await _launch()
	ck(Store.new().get_active_id()==b and eq(game.call("_capture_state"),current),"reopened game restores selected world appearance")
	ck(actor_meshes().size()>119 and item_color_bytes("first")!=item_color_bytes("second"),"actual accessories and independent per-item colors visible on reopen")
	hud=game.get("hud")
	hud.emit_signal("wardrobe_reset_requested")
	await process_frame
	ck(game.get("wardrobe").get_state().is_empty() and actor_meshes().size()==119,"reset original restores exact original mesh count")
	ck(game.get("placement").get_layout()[0].part_colors[part]=="#7843EF","wardrobe reset does not reset item color")
	await _close()
	finish()
