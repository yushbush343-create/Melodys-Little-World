extends SceneTree
const Catalog=preload("res://scene/catalog.gd")
## Native touch routing and genuine data/ID dispatch. Not physical Android QA.
var checks:=0
var failures:=0
var calls:Array=[]
var favorites:Array=[]
var definitions:Array=[]
var hud:Control
var world:=WorldReceiver.new()
class WorldReceiver extends Node:
	var count:=0
	func _unhandled_input(event:InputEvent)->void:
		if event is InputEventScreenTouch or event is InputEventScreenDrag:
			count+=1

func _initialize()->void: run.call_deferred()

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

func swipe_up(rect:Rect2)->void:
	var start:=rect.position+Vector2(rect.size.x*.5,rect.size.y*.75)
	var e:=InputEventScreenTouch.new()
	e.index=0
	e.position=start
	e.pressed=true
	root.push_input(e,true)
	for i in 4:
		var drag:=InputEventScreenDrag.new()
		drag.index=0
		drag.position=start-Vector2(0,rect.size.y*.12*(i+1))
		drag.relative=Vector2(0,-rect.size.y*.12)
		drag.screen_relative=drag.relative
		root.push_input(drag,true)
	e=InputEventScreenTouch.new()
	e.index=0
	e.position=start-Vector2(0,rect.size.y*.48)
	e.pressed=false
	root.push_input(e,true)

func type_word(value:String)->void:
	for codepoint in value:
		var event:=InputEventKey.new()
		event.unicode=codepoint.unicode_at(0)
		event.keycode=codepoint.unicode_at(0)
		event.pressed=true
		root.push_input(event,true)

func button(id:String)->Button: return hud._phase1._buttons[id]

func press(b:Button)->void:
	tap(b.get_global_rect().get_center())

func verify_buttons()->void:
	var p:Control=hud._phase1
	var rect:=Rect2(Vector2.ZERO,Vector2(root.size))
	for k in p._buttons:
		var b:Button=p._buttons[k]
		if not b.is_visible_in_tree(): continue
		# Scroll items may lie outside the viewport intentionally.
		if b.get_parent()!=p._panel: continue
		check(rect.encloses(b.get_global_rect()),"button offscreen "+str(k))
		check(b.size.x>=48 and b.size.y>=48,"minimum target "+str(k))
		check(b.get_combined_minimum_size().x<=b.size.x,"caption clipped "+str(k))
		check(not b.accessibility_name.is_empty(),"accessible button "+str(k))

func run()->void:
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	root.add_child(world)
	hud=preload("res://ui/hud.gd").new()
	root.add_child(hud)
	definitions=preload("res://scene/catalog.gd").get_defs()
	hud.set_catalog(definitions,favorites)
	hud.set_worlds([{"id":"room-ab12","name":"Berry bedroom","template":"furnished"},{"id":"room-cd34","name":"Quiet study","template":"blank"}],"room-ab12")
	hud.set_edit_context({"selection_count":2,"selection_label":"Two items","interactive":true,"can_undo":true,"can_redo":true,"snap_mode":"grid","snap_step":.1,"rotate_step":45.0,"style":"plush","multi":true,"variant":0,"pending_label":"Cushion"})
	hud.catalog_item_requested.connect(func(id): calls.append(["item",id]))
	hud.favorite_toggled.connect(func(id):
		calls.append(["favorite",id])
		if favorites.has(id): favorites.erase(id)
		else: favorites.append(id)
		hud.set_catalog(definitions,favorites))
	hud.world_requested.connect(func(action,id,name): calls.append([action,id,name]))
	hud.style_requested.connect(func(style): calls.append(["style",style]))
	hud.edit_action_requested.connect(func(action): calls.append(["tool",action]))
	for resolution:Vector2i in [Vector2i(1280,720),Vector2i(2460,1080),Vector2i(640,360),Vector2i(480,320),Vector2i(360,240)]:
		root.size=resolution
		hud.set_editing(true)
		await process_frame
		check(not hud._play.visible and hud._play.disabled,"Melody control remained active in editor")
		favorites.clear()
		hud.set_catalog(definitions,favorites)
		calls.clear()
		world.count=0
		press(hud._catalog_button)
		await process_frame
		var p:Control=hud._phase1
		check(p.visible and p._mode=="catalog","catalog opens")
		verify_buttons()
		tap(Vector2(1,1))
		check(world.count==0,"catalog shield leaked")
		p._search=""
		p._category="All"
		p._favorite_only=false
		p._refresh_catalog()
		await process_frame
		var total:int=p._entry_rows.size()
		check(total==Catalog.get_defs().size(),"all catalog definitions visible")
		check(p._list is GridContainer and p._list.columns==(2 if p._panel.size.x>=572 else 1),"responsive scrapbook columns")
		for id in p._entry_rows:
			# Cottage pieces draw their own preview once they scroll into view.
			if str(id).begins_with("home_"):continue
			check(p._entry_rows[id][0].icon is AtlasTexture,"actual atlas mesh preview "+str(id))
			check(p._entry_rows[id][0].icon.get_size()==Vector2(160,160),"thumbnail cell bounds")
			var item:Button=p._entry_rows[id][0]
			var fav:Button=p._entry_rows[id][1]
			check(item.size.y>=76 and fav.size.y>=48 and fav.size.x>=48,"catalog touch height")
			check(not item.get_global_rect().intersects(fav.get_global_rect()),"favorite/item separate")
			check(item.get_global_rect().end.x<=p._scroller.get_global_rect().end.x and fav.get_global_rect().end.x<=p._scroller.get_global_rect().end.x,"catalog no horizontal clipping")
			var label:Label=item.get_node("ItemName")
			var placement:Label=item.get_node("ItemPlacement")
			var footprint:Label=item.get_node("ItemFootprint")
			check(not label.text.is_empty() and placement.text.begins_with("On ") and footprint.text.ends_with(" m"),"actual named mounting dimensions")
			for info:Label in [label,placement,footprint]:
				check(info.mouse_filter==Control.MOUSE_FILTER_IGNORE and item.get_global_rect().encloses(info.get_global_rect()),"details preserve hit target")
			check(item.accessibility_name.contains(label.text) and item.accessibility_name.contains(placement.text) and item.accessibility_name.contains(footprint.text),"accessible full item detail")
		press(button("category"))
		await process_frame
		for pick in p._list.get_children():
			if pick is Button and pick.text.ends_with("Furniture"):
				pick.pressed.emit()
				break
		await process_frame
		check(p._category=="Furniture" and p._entry_rows.size()>=9 and p._entry_rows.size()<total,"actual category filter")
		p._category="All"
		p._refresh_catalog()
		await process_frame
		swipe_up(p._scroller.get_global_rect())
		await process_frame
		check(p._scroller.scroll_vertical>0,"real swipe scroll")
		check(hud.is_menu_open() and calls.is_empty(),"swipe did not add item")
		p._scroller.scroll_vertical=0
		await process_frame
		press(button("next"))
		await process_frame
		check(p._scroller.scroll_vertical>0,"catalog scroll button")
		press(button("prev"))
		p._field.clear()
		tap(p._field.get_global_rect().get_center())
		check(p._field.has_focus(),"search gets real touch focus")
		type_word("berry cushion")
		await process_frame
		check(p._field.text=="berry cushion","typed search string entered")
		check(p._entry_rows.keys()==["berry_cushion"],"search filters actual ID")
		if not p._entry_rows.has("berry_cushion"):
			quit(1)
			return
		press(p._entry_rows["berry_cushion"][1])
		await process_frame
		check(calls==[["favorite","berry_cushion"]] and favorites.has("berry_cushion"),"favorite real ID")
		press(button("favorites"))
		await process_frame
		check(p._entry_rows.keys()==["berry_cushion"],"favorite filter")
		p._field.text=""
		p._field.text_changed.emit("")
		await process_frame
		check(p._entry_rows.keys()==["berry_cushion"],"favorites persist without search")
		if not p._entry_rows.has("berry_cushion"):
			quit(1)
			return
		press(p._entry_rows["berry_cushion"][0])
		check(calls[-1]==["item","berry_cushion"] and not hud.is_menu_open(),"add selected item")
		check(world.count==0,"catalog actions leaked to world")
		hud.open_phase1("tools")
		await process_frame
		var tools:Dictionary=p._buttons
		var sections:=0
		for child in p._list.get_children():
			if child.has_meta("section"):
				sections+=1
		check(sections==3,"three meaningful Tools sections")
		check(tools.has("duplicate") and tools.has("group") and tools.has("resize_up") and tools.has("interact") and not tools["interact"].disabled,"context controls")
		press(tools["redo"])
		check(calls[-1]==["tool","redo"] and not hud.is_menu_open(),"redo request")
		hud.open_phase1("tools")
		await process_frame
		press(button("next"))
		await process_frame
		check(p._scroller.scroll_vertical>0,"tools scroll")
		p._scroller.scroll_vertical=0
		await process_frame
		press(button("move"))
		check(calls[-1]==["tool","move"] and not hud.is_menu_open(),"arm surface move")
		hud.open_phase1("style")
		await process_frame
		verify_buttons()
		check(p._body_controls.size()==4 and p._body_controls[0].texture.get_width()>=500 and p._body_controls[1].texture.get_width()>=500 and p._body_controls[2].texture.get_width()>=500 and p._body_controls[3].texture.get_width()>=500,"actual room style render previews")
		press(button("clay"))
		check(calls[-1]==["style","clay"],"clay request")
		hud.open_phase1("worlds")
		await process_frame
		verify_buttons()
		check(p._entry_rows.has("room-ab12") and p._entry_rows.has("room-cd34"),"actual world IDs")
		p._field.text="New room"
		press(button("new"))
		check(calls[-1]==["new_blank","","New room"],"new blank world")
		press(button("template"))
		press(button("new"))
		check(calls[-1]==["new_furnished","","New room"],"new furnished world")
		p._scroller.ensure_control_visible(p._entry_rows["room-cd34"][0])
		await process_frame
		press(p._entry_rows["room-cd34"][0])
		await process_frame
		p._field.text="Study"
		press(button("rename"))
		check(calls[-1]==["rename","room-cd34","Study"],"rename selected ID")
		press(button("save"))
		check(calls[-1]==["save","room-ab12",""],"save active ID")
		press(button("load"))
		check(calls[-1]==["load","room-cd34",""] and not hud.is_menu_open(),"load selected ID")
		hud.open_phase1("worlds")
		await process_frame
		press(button("select"))
		check(calls[-1]==["select","room-ab12",""],"select active ID")
		hud.open_phase1("tools")
		check(hud.close_menu() and not hud.close_menu(),"Back dismissal")
		check(world.count==0,"modal interactions passed through")
		press(hud._tools_button)
		check(calls[-1]==["tool","place_cancel"],"direct pending cancellation")
		hud.set_editing(false)
		check(hud._play.visible and not hud._play.disabled,"play restored")
		tap(Vector2(resolution)/2)
		check(world.count==2,"world touch after back")
	print("Phase1 panel: %d checks, %d failures."%[checks,failures])
	quit(1 if failures else 0)
