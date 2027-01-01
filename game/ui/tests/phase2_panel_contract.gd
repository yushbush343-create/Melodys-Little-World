extends SceneTree
## Native GUI contract using exact wardrobe/part schema, raw touch and no mouse emulation.
var checks:=0
var failures:=0
var calls:Array=[]
var hud:Control
var world:=WorldReceiver.new()
var wardrobe_options:Array=[]
var wardrobe_parts:Array=[]
var hood_default:=""
var wardrobe_state:Dictionary={"choices":{},"colors":{}}
var item_context:Dictionary={"selection_count":1,"selection_label":"Ribbon stool","color_parts":[],"part_colors":{},"can_undo":true,"can_redo":false,"style":"plush"}
class WorldReceiver extends Node:
	var count:=0
	func _unhandled_input(event:InputEvent)->void:
		if event is InputEventScreenTouch or event is InputEventScreenDrag:count+=1

func _initialize()->void:run.call_deferred()

func check(ok:bool,desc:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(desc)

func tap(p:Vector2)->void:
	for down in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.index=0
		e.position=p
		e.pressed=down
		root.push_input(e,true)

func press(b:Button)->void:
	tap(b.get_global_rect().get_center())

func type_word(value:String)->void:
	for ch in value:
		var e:=InputEventKey.new()
		e.unicode=ch.unicode_at(0)
		e.keycode=ch.unicode_at(0)
		e.pressed=true
		root.push_input(e,true)

func panel()->Control:return hud._phase2
func button(id:String)->Button:return panel()._buttons[id]

func verify()->void:
	var p:=panel()
	var screen:=Rect2(Vector2.ZERO,Vector2(root.size))
	var direct:Array=[]
	for id in p._buttons:
		var b:Button=p._buttons[id]
		if b.get_parent()!=p._panel:continue
		direct.append(b)
		check(screen.encloses(b.get_global_rect()),"offscreen "+str(id))
		check(b.size.x>=48 and b.size.y>=48,"small target "+str(id))
		check(b.get_combined_minimum_size().x<=b.size.x,"caption clipped "+str(id))
		check(not b.accessibility_name.is_empty(),"accessibility "+str(id))
	for i in direct.size():
		for j in range(i+1,direct.size()):
			check(not direct[i].get_global_rect().intersects(direct[j].get_global_rect()),"button overlap")

func run()->void:
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	root.add_child(world)
	var wardrobe=preload("res://scene/wardrobe.gd").new()
	wardrobe_options=wardrobe.get_options()
	wardrobe_parts=wardrobe.get_color_parts()
	wardrobe.free()
	item_context.color_parts=preload("res://scene/catalog.gd").get_color_parts("ribbon_stool")
	check(wardrobe_options.size()>=7 and wardrobe_parts.size()>=33,"real expanded wardrobe definitions")
	check(item_context.color_parts.size()>=5,"real furniture material parts")
	for part:Dictionary in wardrobe_parts:
		if part.id=="hood":hood_default=part.default
	hud=preload("res://ui/hud.gd").new()
	root.add_child(hud)
	hud.wardrobe_choice_requested.connect(func(slot,choice):
		calls.append(["choice",slot,choice])
		if choice=="original":wardrobe_state.choices.erase(slot)
		else:wardrobe_state.choices[slot]=choice
		hud.set_wardrobe_context(wardrobe_options,wardrobe_parts,wardrobe_state))
	hud.wardrobe_color_requested.connect(func(part,color):
		calls.append(["wardrobe_color",part,color])
		if color=="":wardrobe_state.colors.erase(part)
		else:wardrobe_state.colors[part]=color
		hud.set_wardrobe_context(wardrobe_options,wardrobe_parts,wardrobe_state))
	hud.item_color_requested.connect(func(part,color):
		calls.append(["item_color",part,color])
		if color=="":item_context.part_colors.erase(part)
		else:item_context.part_colors[part]=color
		hud.set_edit_context(item_context))
	hud.item_colors_reset_requested.connect(func():
		calls.append(["item_reset"])
		item_context.part_colors={}
		hud.set_edit_context(item_context))
	hud.wardrobe_reset_requested.connect(func():
		calls.append(["reset"])
		wardrobe_state={"choices":{},"colors":{}}
		hud.set_wardrobe_context(wardrobe_options,wardrobe_parts,wardrobe_state))
	hud.camera_view_requested.connect(func(id):calls.append(["view",id]);hud.set_view(id))
	hud.cozy_action_requested.connect(func(id):calls.append(["cozy",id]))
	for r:Vector2i in [Vector2i(1280,720),Vector2i(2460,1080),Vector2i(640,360),Vector2i(480,320),Vector2i(360,240)]:
		root.size=r
		wardrobe_state={"choices":{},"colors":{}}
		item_context.part_colors={}
		hud.set_wardrobe_context(wardrobe_options,wardrobe_parts,wardrobe_state)
		hud.set_edit_context(item_context)
		hud.set_editing(false)
		hud.set_view("dollhouse")
		await process_frame
		calls.clear()
		world.count=0
		hud.open_menu()
		press(hud._menu._buttons["wardrobe"])
		await process_frame
		check(panel().visible and panel()._mode=="wardrobe","wardrobe route")
		if panel()._bounds.size.x/panel()._panel_scale>=700:
			check(panel()._panel.get_global_rect().end.x<root.size.x*.5,"live render visible next to wardrobe")
		verify()
		tap(Vector2(1,1))
		check(world.count==0,"modal shield")
		press(panel()._entry_rows["hat"][0])
		await process_frame
		check(panel()._mode=="wardrobe_choices","slot choices")
		verify()
		panel()._scroller.ensure_control_visible(panel()._entry_rows["berry_beret"][0])
		await process_frame
		press(panel()._entry_rows["berry_beret"][0])
		await process_frame
		check(calls[-1]==["choice","hat","berry_beret"] and wardrobe_state.choices.hat=="berry_beret","real garment choice")
		check(not wardrobe_state.choices.has("bow"),"independent garment slots")
		check(panel()._status.text.contains("Berry beret"),"actual selected garment")
		check(panel()._buttons.has("slot_colors"),"shortcut to real slot-specific colors")
		if panel()._buttons.has("slot_colors"):
			press(button("slot_colors"))
			await process_frame
			check(panel()._entry_rows.has("hat_primary") and panel()._entry_rows.has("hat_trim") and panel()._entry_rows.size()==2,"slot color filter")
			press(button("back"))
			await process_frame
		press(button("back"))
		await process_frame
		press(button("colors"))
		await process_frame
		check(panel()._mode=="wardrobe_parts","color part route")
		check(panel()._entry_rows.size()==wardrobe_parts.size(),"all real part IDs accessible")
		press(button("part_filter"))
		await process_frame
		check(panel()._entry_rows.size()<wardrobe_parts.size(),"group filter selects subset")
		press(button("part_all"))
		await process_frame
		check(panel()._entry_rows.size()==wardrobe_parts.size(),"show all colors restores full catalog")
		panel()._scroller.ensure_control_visible(panel()._entry_rows["hood"][0])
		await process_frame
		press(panel()._entry_rows["hood"][0])
		await process_frame
		verify()
		check(panel()._mode=="palette" and panel()._status.text.contains(hood_default),"original part color")
		for pair in panel().THREADS:
			var lum:float=panel()._relative_luminance(Color(pair[1]))
			var ink_lum:float=panel()._relative_luminance(button(pair[0]).get_theme_color("font_color"))
			check((maxf(lum,ink_lum)+.05)/(minf(lum,ink_lum)+.05)>=4.5,"swatch label contrast "+pair[0])
		press(button("Mint"))
		check(calls[-1]==["wardrobe_color","hood","#A5D5BA"],"named swatch color")
		check(not wardrobe_state.colors.has("bow"),"separate material part")
		panel()._field.clear()
		tap(panel()._field.get_global_rect().get_center())
		check(panel()._field.has_focus(),"hex field native focus")
		type_word("#a1b2c3")
		check(panel()._field.text=="#a1b2c3","hex key input")
		press(button("apply"))
		check(calls[-1]==["wardrobe_color","hood","#A1B2C3"],"custom hex normalized")
		var before:=calls.size()
		panel()._field.text="invalid"
		press(button("apply"))
		check(calls.size()==before and panel()._status.text.contains("six hex"),"invalid hex rejected")
		press(button("reset_part"))
		check(calls[-1]==["wardrobe_color","hood",""] and not wardrobe_state.colors.has("hood"),"single color reset")
		press(button("back"))
		await process_frame
		press(button("back"))
		await process_frame
		press(button("reset_all"))
		await process_frame
		verify()
		check(panel()._mode=="reset_all","reset reviews action")
		press(button("confirm"))
		check(calls[-1]==["reset"] and wardrobe_state.choices.is_empty() and wardrobe_state.colors.is_empty(),"all wardrobe reset")
		hud.close_menu()
		hud.set_editing(true)
		if hud._color_button.visible:
			check(not hud._color_button.get_global_rect().intersects(hud._catalog_button.get_global_rect()),"direct color button fits")
			press(hud._color_button)
			check(panel().visible,"direct item colors")
			hud.close_menu()
		hud.open_phase1("tools")
		await process_frame
		check(hud._phase1._buttons.has("item_colors"),"selected furniture color tool")
		hud._phase1._scroller.ensure_control_visible(hud._phase1._buttons["item_colors"])
		await process_frame
		press(hud._phase1._buttons["item_colors"])
		await process_frame
		check(panel().visible and panel()._mode=="item_parts","furniture color route")
		panel()._scroller.ensure_control_visible(panel()._entry_rows["seat"][0])
		await process_frame
		press(panel()._entry_rows["seat"][0])
		await process_frame
		press(button("Blush"))
		check(calls[-1]==["item_color","seat","#F5AFC5"] and not item_context.part_colors.has("frame"),"item part color independent")
		press(button("reset_part"))
		check(calls[-1]==["item_color","seat",""],"item part reset")
		press(button("Berry"))
		press(button("back"))
		await process_frame
		press(button("reset_item"))
		await process_frame
		check(panel()._mode=="item_reset_all","item all-part confirmation")
		press(button("confirm"))
		check(calls[-1]==["item_reset"] and item_context.part_colors.is_empty(),"item atomic reset request")
		hud.close_menu()
		hud.open_phase2("cameras")
		await process_frame
		verify()
		check(button("first").disabled and button("third").disabled and button("free").disabled,"edit prevents follow camera")
		hud.close_menu()
		hud.set_editing(false)
		for view in ["dollhouse","overhead","free","first","third"]:
			hud.open_phase2("cameras")
			await process_frame
			verify()
			press(button(view))
			check(calls[-1]==["view",view] and not hud.is_menu_open(),"actual camera signal "+view)
		check(hud._current_view=="third","third person camera state retained")
		hud.open_phase2("cozy")
		await process_frame
		verify()
		press(button("greet"))
		check(calls[-1]==["cozy","greet"],"cozy action dispatch")
		check(world.count==0,"modal gestures isolated")
		tap(Vector2(r)/2)
		check(world.count==2,"world input restored")
	print("Phase2 panel: %d checks, %d failures."%[checks,failures])
	quit(1 if failures else 0)
