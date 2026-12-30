extends SceneTree
const Room=preload("res://scene/room.gd")
const Placement=preload("res://scene/sandbox_placement.gd")
const Catalog=preload("res://scene/catalog.gd")
var checks:=0
var failed:=0
var room:Node3D
var p:Node3D
func _initialize()->void:_run.call_deferred()
func ck(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failed+=1
		printerr("QA2 COLORS FAIL: ",label," / ",p.last_error if p else "")
func find(id:String)->Dictionary:
	for r in p.get_layout():
		if r.id==id:return r
	return {}
func colors(id:String)->Dictionary:return find(id).get("part_colors",{})
func instance(id:String)->Node3D:return p.get_node_or_null("Item_"+id)
func color_bytes(id:String)->PackedByteArray:
	var bytes:=PackedByteArray()
	var n:=instance(id)
	if n==null:return bytes
	for child in n.find_children("*","MeshInstance3D",true,false):
		if not child.mesh:continue
		for surface in child.mesh.get_surface_count():
			var palette:Variant=child.mesh.surface_get_arrays(surface)[Mesh.ARRAY_COLOR]
			if palette is PackedColorArray:bytes.append_array(palette.to_byte_array())
	return bytes
func finish()->void:
	print("QA2_COLORS_RESULT checks=%d failed=%d" % [checks,failed])
	quit(0 if failed==0 else 1)
func _run()->void:
	room=Room.new()
	root.add_child(room)
	room.set_process(false)
	room.set_playing(true)
	ck(room.set_template("blank"),"blank template")
	p=Placement.new()
	room.add_child(p)
	ck(p.setup(room),"actual placement engine")
	var a:String=p.add_item("ribbon_stool",Vector3(-2.2,0,-1.2))
	var b:String=p.add_item("ribbon_stool",Vector3(-1.2,0,-1.2))
	ck(not a.is_empty() and not b.is_empty(),"two same-SKU actual models")
	if a.is_empty() or b.is_empty():
		finish();return
	p.select(a)
	var descriptors:Array=p.get_selected_info().get("color_parts",[])
	ck(not descriptors.is_empty(),"selection exposes meaningful catalog regions")
	if descriptors.is_empty():
		finish();return
	var part:String=descriptors[0].id
	ck(p.get_selected_info().color_editable and p.get_selected_info().part_colors.is_empty(),"single selection editable with empty overrides")
	var pristine_a:=color_bytes(a)
	var pristine_b:=color_bytes(b)
	ck(not pristine_a.is_empty() and pristine_a==pristine_b,"matching unmodified same-SKU vertex colors")
	ck(p.set_part_color(part,"#1a2b3c"),"customizable actual named part")
	ck(colors(a)=={part:"#1A2B3C"} and colors(b).is_empty(),"canonical uppercase override, independent default second")
	ck(color_bytes(a)!=pristine_a and color_bytes(b)==pristine_b,"actual changed palette only selected instance")
	ck(p.get_selected_info().part_colors==colors(a),"selected info reflects actual override")
	var snapshot:Array=p.get_layout()
	var selection:Array=p.get_selection()
	for bad in ["#FFF","#12345678","red","123456","#GG0000","../bad"]:
		ck(not p.set_part_color(part,bad),"malformed color denied "+bad)
	ck(not p.set_part_color("unknown_part","#FFFF00"),"unknown part denied")
	ck(p.get_layout()==snapshot and p.get_selection()==selection and color_bytes(b)==pristine_b,"failed edits preserve layout, selection and other item")
	ck(p.undo() and colors(a).is_empty(),"undo returns pre-color state, rejected edits not added to history")
	ck(color_bytes(a)==pristine_a,"undo restores actual original colors")
	ck(p.redo() and colors(a).get(part)=="#1A2B3C","redo restores selected override")
	var colored_a:=color_bytes(a)
	p.select(b)
	ck(p.set_part_color(part,"#EF10AB"),"second same-SKU independent color")
	ck(colors(b).get(part)=="#EF10AB" and colors(a).get(part)=="#1A2B3C" and color_bytes(a)==colored_a,"no shared cache contamination")
	p.select(a)
	ck(p.set_variant(2) and colors(a).get(part)=="#1A2B3C","palette variant preserves custom region")
	for style in ["clay","anime","toy","plush"]:
		ck(p.set_style(style),"actual model style "+style)
		ck(colors(a).get(part)=="#1A2B3C" and colors(b).get(part)=="#EF10AB","style retains independent overrides "+style)
		ck(instance(a).get_meta("style")==style and instance(b).get_meta("style")==style,"actual instance material style "+style)
	ck(p.duplicate_selected(),"duplicate recolored piece")
	var copies:Array=p.get_selection()
	ck(copies.size()==1 and copies[0]!=a and colors(copies[0]).get(part)=="#1A2B3C","duplicate keeps independent copied override")
	if copies.size()==1 and copies[0]!=a:
		var clone:String=copies[0]
		ck(p.set_part_color(part,"#77ABEF") and colors(a).get(part)=="#1A2B3C","recolor duplicate cannot mutate original")
		ck(p.undo() and colors(clone).get(part)=="#1A2B3C","undo duplicate recolor")
		ck(p.redo() and colors(clone).get(part)=="#77ABEF","redo duplicate recolor")
		ck(p.remove_selected(),"remove duplicate only")
	p.select(a);p.select(b,true)
	ck(not p.set_part_color(part,"#FFFFFF"),"explicit multiselect denied")
	ck(p.group_selected(),"group selected pieces")
	p.select(a)
	ck(not p.get_selected_info().color_editable and not p.set_part_color(part,"#FFFFFF"),"effective group cannot broadcast misleading part color")
	ck(p.ungroup_selected(),"ungroup leaves independent overrides")
	p.select(a)
	ck(p.set_part_color(part,"") and colors(a).is_empty() and not find(a).has("part_colors"),"clear restores default, omit empty optional field")
	ck(colors(b).get(part)=="#EF10AB","clear does not affect independent other item")
	ck(p.undo() and colors(a).get(part)=="#1A2B3C","undo custom clear")
	var second_part:String=Catalog.get_color_parts("ribbon_stool",2)[1].id
	ck(p.set_part_color(second_part,"#BB8855"),"second region independently overridden")
	var both_before:Array=p.get_layout()
	ck(colors(a).size()==2 and colors(b).get(part)=="#EF10AB","two named regions held on one item")
	ck(p.reset_part_colors() and colors(a).is_empty() and colors(b).get(part)=="#EF10AB","item-wide reset removes only selected item's custom regions")
	ck(p.undo() and p.get_layout()==both_before,"undo one atomic reset restores both region colors exactly")
	ck(p.redo() and colors(a).is_empty(),"redo one atomic reset clears both regions")
	ck(p.undo() and p.get_layout()==both_before,"retain both overrides for restore regression")
	p.select(b,true)
	ck(not p.reset_part_colors() and p.get_layout()==both_before,"item-wide reset denied on multi-selection")
	p.select(a)
	var good:Array=p.get_layout()
	var hostile:=good.duplicate(true)
	hostile[0]["part_colors"]={"unknown_part":"#FFFFFF"}
	ck(not p.replace_layout(hostile) and p.get_layout()==good,"malformed restore atomic")
	hostile=good.duplicate(true);hostile[0]["part_colors"]=[]
	ck(not p.replace_layout(hostile) and p.get_layout()==good,"non-dictionary restore atomic")
	ck(p.replace_layout(good) and p.get_layout()==good,"legitimate restored exact colored layout")
	# Real interactive state must survive color-driven replacement of live nodes.
	ck(p.replace_layout([]),"clear QA layout before interaction fixture")
	var dresser:String=p.add_item("scallop_dresser",Vector3(-2.1,0,-1.0))
	ck(not dresser.is_empty(),"dresser fixture")
	if not dresser.is_empty():
		ck(p.toggle_state(),"open actual drawer")
		var dresser_part:String=Catalog.get_color_parts("scallop_dresser")[0].id
		ck(p.set_part_color(dresser_part,"#1246AB"),"recolor open dresser")
		ck(find(dresser).state and instance(dresser).get_node("Drawer").position.z>.1,"drawer remains open after rebuild")
		var parent:=find(dresser)
		var lamp:String=p.add_item("buttercup_lamp",Vector3(parent.x,.825,parent.z-.105),dresser)
		ck(not lamp.is_empty(),"lamp stacked on dresser fixture")
		if not lamp.is_empty():
			ck(p.toggle_state(),"lit actual lamp")
			var lamp_part:String=Catalog.get_color_parts("buttercup_lamp")[0].id
			ck(p.set_part_color(lamp_part,"#FFBB89"),"recolor lit lamp")
			ck(find(lamp).state and instance(lamp).get_node("LampLight").visible and instance(lamp).get_node("Bulb").material_override.emission_enabled,"lamp emission persists")
			ck(find(lamp).support==dresser and is_equal_approx(find(lamp).y,.825),"stack support and actual height unchanged")
	room.queue_free()
	await process_frame
	finish()
