extends SceneTree
## Offline UI contract; real native events/scene controls, authoritative test listener.
var checks:=0
var fails:=0
var hud:Control
var p:Control
var events:Array=[]
var ctx:Dictionary
var receiver:=Receiver.new()
class Receiver extends Node:
	var touches:=0
	func _unhandled_input(e:InputEvent)->void:
		if e is InputEventScreenDrag or e is InputEventScreenTouch:touches+=1

func _initialize()->void:run.call_deferred()
func expect(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		fails+=1
		push_error(label)
func touch(pos:Vector2,down:bool,index:int=0,canceled:bool=false)->void:
	var e:=InputEventScreenTouch.new()
	e.index=index
	e.position=pos
	e.pressed=down
	e.canceled=canceled
	root.push_input(e,true)
func drag(pos:Vector2,index:int=0)->void:
	var e:=InputEventScreenDrag.new()
	e.index=index
	e.position=pos
	root.push_input(e,true)
func tap(pos:Vector2)->void:
	touch(pos,true)
	touch(pos,false)
func press(b:Button)->void:tap(b.get_global_rect().get_center())
func cell(x:int,y:int)->Vector2:
	var a:Rect2=p._tile.area()
	return p._tile.get_global_transform()*(a.position+Vector2(x+.5,y+.5)*a.size/16)
func hit(key:String)->void:press(p._buttons[key])
func keypress(code:Key)->void:
	var e:=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	root.push_input(e,true)
func compatible()->Dictionary:
	var c=preload("res://scene/catalog.gd")
	return {"selection_count":1,"selection_id":"placed_8","selection_label":"Ribbon stool","catalog":"ribbon_stool","pattern_parts":c.get_pattern_parts("ribbon_stool"),"color_parts":c.get_color_parts("ribbon_stool"),"patterns":{},"stickers":[],"color_editable":true,"pattern_editable":true,"sticker_editable":true}
func vis()->void:
	var bounds:=Rect2(Vector2.ZERO,Vector2(root.size))
	var controls:Array=[]
	for id in p._buttons:
		var b:Button=p._buttons[id]
		if b.get_parent()!=p._panel:continue
		expect(bounds.encloses(b.get_global_rect()),"On screen: "+id)
		expect(b.size.x>=48 and b.size.y>=48,"48 logical target: "+id+" "+str(b.size))
		expect(b.get_combined_minimum_size().x<=b.size.x,"No clipped label: "+id+" "+str(b.size)+" versus "+str(b.get_combined_minimum_size()))
		expect(not b.accessibility_name.is_empty(),"Named button: "+id)
		controls.append(b)
	for i in controls.size():
		for j in range(i+1,controls.size()):
			expect(not controls[i].get_global_rect().intersects(controls[j].get_global_rect()),"No overlap "+controls[i].text+" / "+controls[j].text)
func open_tool(mode:String)->void:
	hud.open_phase1("tools")
	await process_frame
	var control:Button=hud._phase1._buttons[mode]
	hud._phase1._scroller.ensure_control_visible(control)
	await process_frame
	press(control)
	await process_frame
	expect(p.visible and p._mode==mode,"Tools opens "+mode)
func first_tile()->String:
	await open_tool("patterns")
	vis()
	var id:String=ctx.pattern_parts[0].id
	expect(p._entry_rows.size()==ctx.pattern_parts.size(),"All real printable regions")
	press(p._entry_rows[id][0])
	await process_frame
	expect(p._mode=="tile","Actual region opens canvas")
	vis()
	return id
func run()->void:
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	root.add_child(receiver)
	hud=preload("res://ui/hud.gd").new()
	root.add_child(hud)
	p=hud._phase2
	hud.set_editing(true)
	hud.pattern_requested.connect(func(part,design):
		events.append(["tile",part,design.duplicate(true)])
		if design.is_empty():ctx.patterns.erase(part)
		else:ctx.patterns[part]=design.duplicate(true)
		hud.set_edit_context(ctx))
	hud.sticker_place_requested.connect(func(kind,col,sz,a):events.append(["place",kind,col,sz,a]))
	hud.sticker_update_requested.connect(func(id,patch):
		events.append(["update",id,patch.duplicate(true)])
		for record:Dictionary in ctx.stickers:
			if record.id==id:record.merge(patch,true)
		hud.set_edit_context(ctx))
	hud.sticker_remove_requested.connect(func(id):
		events.append(["remove",id])
		ctx.stickers=ctx.stickers.filter(func(s):return s.id!=id)
		hud.set_edit_context(ctx))
	hud.stickers_clear_requested.connect(func():
		events.append(["clear"])
		ctx.stickers=[]
		hud.set_edit_context(ctx))
	for dim:Vector2i in [Vector2i(1280,720),Vector2i(2460,1080),Vector2i(640,360),Vector2i(480,320),Vector2i(360,240)]:
		root.size=dim
		receiver.touches=0
		events.clear()
		ctx=compatible()
		hud.set_edit_context(ctx)
		await process_frame
		var id:=await first_tile()
		expect(p._tile.get_global_rect().size.x>100 and p._swatch.size.x>=48,"Visible editor and repeated sample")
		touch(cell(2,3),true)
		drag(cell(8,3))
		touch(cell(8,3),false)
		expect(p._design.cells.substr(3*16+2,7)=="0".repeat(7),"Unbroken interpolated drag")
		expect(p._swatch.cells==p._design.cells and p._swatch.preview and p._swatch.copies==2,"Real repeat preview derives from painted bytes")
		hit("eraser")
		tap(cell(3,3))
		expect(p._design.cells[51]==".","Individual stitch erased")
		hit("brush")
		hit("threads")
		await process_frame
		vis()
		hit("ink2")
		await process_frame
		p._field.text="#xyz123"
		hit("set_hex")
		expect(p._status.text.contains("six hex digits"),"Invalid custom hex cannot change palette")
		p._field.text="7abc0e"
		hit("set_hex")
		await process_frame
		expect(p._design.colors[2]=="#7ABC0E","Custom thread normalized")
		hit("back")
		await process_frame
		tap(cell(0,0))
		expect(p._design.cells[0]=="2","Palette index mapped to correct brush")
		keypress(KEY_RIGHT)
		keypress(KEY_SPACE)
		expect(p._design.cells[1]=="2","Keyboard brush and focus cursor")
		keypress(KEY_DELETE)
		expect(p._design.cells[1]==".","Keyboard erase")
		touch(cell(1,7),true,1)
		touch(cell(15,7),true,2)
		drag(cell(15,8),2)
		touch(cell(15,8),false,2)
		touch(cell(2,7),false,1,true)
		expect(p._design.cells[7*16+1]=="2" and p._design.cells[7*16+2]=="." and p._design.cells[8*16+15]==".","Independent pointer and canceled release")
		hit("repeat")
		expect(p._design.repeat==4 and p._swatch.copies==4,"Repeat changes visible sample")
		expect(ctx.patterns.is_empty() and events.is_empty(),"Draft does not mutate world")
		tap(Vector2.ONE)
		expect(receiver.touches==0,"No modal paper tap leaks to world")
		hit("close")
		expect(events.is_empty(),"Close discards draft")
		await first_tile()
		expect(p._design.cells.count(".")==256,"Discard actually resets all pixels")
		tap(cell(1,1))
		hit("clear_tile")
		expect(p._design.cells.count(".")==256 and events.is_empty(),"Clear pad is strictly local")
		tap(cell(4,5))
		hit("apply_tile")
		await process_frame
		expect(not p.visible and ctx.patterns.has(id) and ctx.patterns[id].cells[84]=="0","Apply sends exact region and data")
		expect(events.size()==1 and events[0][0]=="tile","Single application")
		await first_tile()
		expect(p._design.cells[84]=="0","Reopening actual authored pattern")
		hit("reset_tile")
		await process_frame
		hit("keep")
		await process_frame
		expect(events.size()==1 and p._design.cells[84]=="0","Remove confirmation can be canceled")
		hit("reset_tile")
		await process_frame
		hit("confirm")
		await process_frame
		expect(not ctx.patterns.has(id) and events[-1]==["tile",id,{}],"Explicit removal restores base")
		await open_tool("stickers")
		vis()
		hit("new_patch")
		await process_frame
		expect(p._buttons.has("heart") and p._buttons.has("star") and p._buttons.has("berry") and p._buttons.has("daisy") and p._buttons.has("bow") and p._buttons.has("moon"),"All six authored motifs")
		vis()
		hit("berry")
		await process_frame
		vis()
		var sample_size:Vector2=p._patch_sample.size
		hit("larger")
		hit("right")
		expect(p._patch_sample.size.x>sample_size.x and is_equal_approx(p._patch_sample.rotation,deg_to_rad(15.)),"Sample tracks actual scale and turn")
		expect(p._patch_sample.texture.get_size()==Vector2(96,96),"Full-resolution shared transfer art")
		hit("patch_color")
		await process_frame
		vis()
		hit("ink4")
		await process_frame
		hit("back")
		await process_frame
		hit("apply_patch")
		await process_frame
		expect(not p.visible and events[-1][0]=="place" and events[-1][1]=="berry" and events[-1][2]=="#A5D5BA" and is_equal_approx(events[-1][3],.125) and events[-1][4]==15.0,"Placement armed with authored style")
		expect(ctx.stickers.is_empty(),"No UI-fabricated placement")
		ctx.stickers=[{"id":"s_4","kind":"berry","size":.125,"angle":15.0,"color":"#A5D5BA"},{"id":"s_5","kind":"star","size":.10,"angle":0.,"color":"#BFA9E0"}]
		hud.set_edit_context(ctx)
		await open_tool("stickers")
		expect(p._entry_rows.size()==2,"Exact placed patches listed")
		press(p._entry_rows.s_4[0])
		await process_frame
		hit("patch_color")
		await process_frame
		p._field.text="#BADA55"
		hit("set_hex")
		await process_frame
		hit("back")
		await process_frame
		hit("left")
		hit("smaller")
		hit("apply_patch")
		await process_frame
		expect(ctx.stickers[0].color=="#BADA55" and is_equal_approx(ctx.stickers[0].size,.11) and ctx.stickers[0].angle==0. and ctx.stickers[1].color=="#BFA9E0","Specific patch update preserves neighbors")
		press(p._entry_rows.s_4[0])
		await process_frame
		hit("remove_patch")
		await process_frame
		expect(events[-1]==["remove","s_4"] and ctx.stickers.size()==1,"Remove exact ID")
		hit("clear_patches")
		await process_frame
		hit("keep")
		await process_frame
		expect(ctx.stickers.size()==1,"Cancel clear leaves stickers alone")
		hit("clear_patches")
		await process_frame
		hit("confirm")
		await process_frame
		expect(events[-1]==["clear"] and ctx.stickers.is_empty(),"Confirmed batch clear signal")
		for i in 6:ctx.stickers.append({"id":"s_"+str(i),"kind":"bow","color":"#AA6655","size":.11,"angle":0.})
		hud.set_edit_context(ctx)
		expect(p._buttons.new_patch.disabled,"Full book prevents seventh patch")
		hit("close")
		await first_tile()
		ctx.selection_id="placed_9"
		hud.set_edit_context(ctx)
		expect(not p.visible,"Identity change discards stale draft")
		for j in 4:ctx.patterns[ctx.pattern_parts[j].id]={"cells":"0".repeat(256),"colors":["#000000","#111111","#222222","#333333","#444444","#555555","#666666","#777777"],"repeat":1}
		hud.set_edit_context(ctx)
		await open_tool("patterns")
		for j in ctx.pattern_parts.size():
			expect(p._entry_rows[ctx.pattern_parts[j].id][0].disabled==(j>=4),"Four-region cap matches actual model storage; other parts readable")
		hit("close")
		ctx.pattern_editable=false
		ctx.sticker_editable=false
		hud.set_edit_context(ctx)
		hud.open_phase1("tools")
		await process_frame
		expect(hud._phase1._buttons.patterns.disabled and hud._phase1._buttons.stickers.disabled,"Grouped selection cannot open decoration editors")
		press(hud._phase1._buttons.close)
	print("QA21_STUDIO_UI_RESULT checks=%d failed=%d"%[checks,fails])
	quit(1 if fails else 0)
