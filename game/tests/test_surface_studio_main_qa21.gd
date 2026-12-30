extends SceneTree
const Main=preload("res://core/main.gd")
const Catalog=preload("res://scene/catalog.gd")
const FabricPatterns=preload("res://core/fabric_patterns.gd")
var checks:=0
var failures:Array[String]=[]
func ck(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures.append(label)
func _initialize()->void:call_deferred("_run")
func _sample_tile()->Dictionary:
	var design:Dictionary=FabricPatterns.default_design().duplicate(true)
	var cells:PackedStringArray=[]
	# Original hand-drawn miniature heart in a repeat tile. A transparent
	# background lets the existing independently chosen fabric color show through.
	for y in range(16):
		for x in range(16):
			var mark:=((x in [3,4,5,10,11,12]) and y in [3,4]) or (y in [5,6,7] and x>=2 and x<=13) or (y==8 and x>=3 and x<=12) or (y==9 and x>=4 and x<=11) or (y==10 and x>=5 and x<=10) or (y==11 and x>=6 and x<=9) or (y==12 and x>=7 and x<=8)
			cells.append("0" if mark else ".")
	design["cells"]="".join(cells)
	design["repeat"]=4
	return design
func _row(main:Node3D,id:String)->Dictionary:
	for row in main.placement.get_layout():
		if row.id==id:return row
	return {}
func _run()->void:
	var main:=Main.new()
	root.add_child(main)
	await process_frame
	main._world_requested("new_blank","","Fabric studio QA")
	ck(main.room.get_template()=="blank","new real blank room")
	main._set_edit(true)
	var id:String=main.placement.add_item("ribbon_stool",Vector3(-1.45,0,1.02))
	ck(not id.is_empty(),"real selected floor item added")
	if id.is_empty():
		_finish(main);return
	main.placement.select(id)
	var info:Dictionary=main.placement.get_selected_info()
	ck(info.get("pattern_editable",false) and info.get("sticker_editable",false),"editable regions authoritative")
	var parts:Array=info.get("pattern_parts",[])
	ck(not parts.is_empty(),"real catalog exposes paintable parts")
	if parts.is_empty():
		_finish(main);return
	var part:String=parts[0].id
	for p in parts:
		if "seat" in str(p.id):part=p.id;break
	var design:=_sample_tile()
	ck(FabricPatterns.is_valid("ribbon_stool",{part:design}),"authored original tile schema valid")
	# UI applies exact draft; this is an actual production HUD signal, not a
	# replacement test UI or mock save.
	main.hud.emit_signal("pattern_requested",part,design)
	var row:=_row(main,id)
	ck(row.get("patterns",{}).has(part),"HUD pattern updates actual selected row")
	ck(row.get("patterns",{}).get(part,{}).get("cells","")==design.cells,"exact hand-painted tile pixels retained")
	var item:Node3D=main.placement._nodes[id]
	var body:MeshInstance3D=item.get_node_or_null("Body")
	ck(is_instance_valid(body) and body.material_overlay!=null,"actual patterned material overlay applied")
	var old_layout:Array=main.placement.get_layout()
	main.hud.emit_signal("pattern_requested",part,{"cells":"bad","colors":[],"repeat":999})
	ck(main.placement.get_layout()==old_layout,"invalid pattern leaves live layout and history intact")
	# Arm through the actual HUD then tap a real surface through the Main camera.
	main.hud.emit_signal("sticker_place_requested","heart","#D76A99",.096,0.0)
	ck(not main.pending_sticker.is_empty() and main.pending_sticker.target==id,"HUD arms exact selected item")
	main._tap(Vector2(-5000,-5000))
	ck(not main.pending_sticker.is_empty() and _row(main,id).get("stickers",[]).is_empty(),"miss never moves item or places a phantom sticker")
	body=main.placement._nodes[id].get_node("Body")
	var bounds:=body.get_aabb()
	var local:=Vector3(0,bounds.end.y-.004,0)
	var screen:Vector2=main.rig.unproject_position(body.to_global(local))
	main._tap(screen)
	row=_row(main,id)
	var stickers:Array=row.get("stickers",[])
	ck(stickers.size()==1 and main.pending_sticker.is_empty(),"actual ray tap attached one sticker and disarmed")
	if stickers.size()!=1:
		print("STUDIO ray error ",main.placement.last_error," screen=",screen," position=",body.to_global(local))
		_finish(main);return
	var sid:String=stickers[0].id
	ck(stickers[0].kind=="heart" and stickers[0].color=="#D76A99","actual saved sticker kind/color")
	ck(stickers[0].section=="Body" and stickers[0].p.size()==3 and stickers[0].n.size()==3,"actual section-local hit saved")
	main.hud.emit_signal("sticker_update_requested",sid,{"color":"#A5D5BA","angle":35.0,"size":.105})
	row=_row(main,id);stickers=row.get("stickers",[])
	ck(stickers.size()==1 and stickers[0].color=="#A5D5BA" and is_equal_approx(float(stickers[0].angle),35.0),"HUD sticker rotate/resize/color real")
	ck(main.placement.undo(),"undo sticker modification")
	ck(_row(main,id).stickers[0].color=="#D76A99","undo restores exact sticker color")
	ck(main.placement.redo(),"redo sticker modification")
	ck(_row(main,id).stickers[0].color=="#A5D5BA","redo restores exact sticker")
	main.hud.emit_signal("style_requested","anime")
	row=_row(main,id)
	ck(main.room_style.get_style()=="anime" and row.patterns.has(part) and row.stickers.size()==1,"style preserves painted fabric and real sticker")
	main.hud.emit_signal("item_color_requested",part,"#C34F75")
	row=_row(main,id)
	ck(row.part_colors.get(part,"")=="#C34F75" and row.patterns.has(part) and row.stickers.size()==1,"part tint combines with pattern/sticker")
	main.hud.emit_signal("sticker_remove_requested",sid)
	ck(_row(main,id).get("stickers",[]).is_empty(),"HUD removes sticker")
	ck(main.placement.undo() and _row(main,id).stickers.size()==1,"undo restores removed sticker")
	main.hud.emit_signal("pattern_requested",part,{})
	ck(not _row(main,id).get("patterns",{}).has(part),"HUD restores unpainted material")
	ck(main.placement.undo() and _row(main,id).patterns.has(part),"undo restores painted tile")
	main.hud.emit_signal("sticker_place_requested","star","#F1C777",.09,0.)
	ck(not main.pending_sticker.is_empty(),"next sticker armed")
	main._edit_action("place_cancel")
	ck(main.pending_sticker.is_empty() and _row(main,id).stickers.size()==1,"cancel does not change sticker count")
	main.hud.emit_signal("sticker_place_requested","fake","#bad",2.5,0.)
	ck(main.pending_sticker.is_empty(),"invalid sticker cannot arm")
	main.hud.emit_signal("stickers_clear_requested")
	ck(_row(main,id).get("stickers",[]).is_empty(),"clear all is actual action")
	ck(main.placement.undo() and _row(main,id).stickers.size()==1,"clear all undoable")
	var state:Dictionary=main._capture_state()
	ck(main._save_room(false),"actual world save with surface designs")
	ck(main._load_room(false),"actual saved world reopens")
	ck(main._capture_state().layout==state.layout,"exact painted and sticker data survives Main save/reopen")
	ck(main.room_style.get_style()=="anime","style survives save")
	_finish(main)
func _finish(main:Node3D)->void:
	for f in failures:printerr("FAIL: ",f)
	print("QA21_STUDIO_MAIN_RESULT checks=%d failed=%d"%[checks,failures.size()])
	main.queue_free()
	quit(0 if failures.is_empty() else 1)
