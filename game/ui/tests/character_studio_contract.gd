extends SceneTree
## Native Character Studio checks; actual catalog/options and raw GUI events.
const Collection=preload("res://scene/character_collection.gd")
var checks:=0
var failed:=0
var hud:Control
var p:Control
var events:Array=[]
var wardrobe
var appearance:Dictionary={}
var wardrobe_state:Dictionary={"choices":{},"colors":{}}
var motion:Dictionary={}
var receiver:=Receiver.new()
var idle_rows:Array=[]
var emote_rows:Array=[]
var mood_rows:Array=[]
class Receiver extends Node:
	var touches:=0
	func _unhandled_input(e:InputEvent)->void:
		if e is InputEventScreenTouch or e is InputEventScreenDrag:touches+=1

func _initialize()->void:run.call_deferred()
func expect(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failed+=1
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
func press(b:Button)->void:
	var pos:=b.get_global_rect().get_center()
	touch(pos,true)
	touch(pos,false)
func hit(key:String)->void:press(p._buttons[key])
func keyboard(key:Key)->void:
	for pressed in [true,false]:
		var event:=InputEventKey.new()
		event.keycode=key
		event.physical_keycode=key
		event.pressed=pressed
		root.push_input(event,true)
func context()->void:
	hud.set_character_context(Collection.get_presets(),Collection.get_shape_controls(appearance.get("model","original")),appearance,idle_rows,emote_rows,mood_rows,motion)
func wear_context()->void:hud.set_wardrobe_context(wardrobe.get_options(),wardrobe.get_color_parts(),wardrobe_state)
func pick(id:String)->void:
	var b:Button=p._entry_rows[id][0]
	p._scroller.ensure_control_visible(b)
	await process_frame
	press(b)
	await process_frame
func show_menu()->void:
	hud.open_menu()
	await process_frame
	press(hud._menu._buttons.character)
	await process_frame
func verify()->void:
	var bounds:=Rect2(Vector2.ZERO,Vector2(root.size))
	var direct:Array=[]
	for id in p._buttons:
		var b:Button=p._buttons[id]
		if b.get_parent()!=p._panel:continue
		expect(bounds.encloses(b.get_global_rect()),"Button offscreen "+id)
		expect(b.size.x>=48 and b.size.y>=48,"Touch target too small "+id)
		expect(b.get_combined_minimum_size().x<=b.size.x,"Clipped button "+id+" "+str(b.get_combined_minimum_size())+" / "+str(b.size))
		expect(not b.accessibility_name.is_empty(),"Missing name "+id)
		direct.append(b)
	for i in direct.size():
		for j in range(i+1,direct.size()):
			expect(not direct[i].get_global_rect().intersects(direct[j].get_global_rect()),"Overlap: "+direct[i].text+" / "+direct[j].text)
	if is_instance_valid(p._scroller):
		expect(p._scroller.get_global_rect().size.y>40.,"List must display one choice")
		for id in p._entry_rows:
			var b:Button=p._entry_rows[id][0]
			expect(not b.accessibility_name.is_empty(),"Named list item "+id)
			expect(b.size.x>=48 and b.size.y>=48,"List target "+id)
			for child in b.get_children():
				if child is Label and child.autowrap_mode!=TextServer.AUTOWRAP_OFF and child.max_lines_visible>0:
					expect(child.get_line_count()<=child.max_lines_visible,"Full wrapped choice subtitle "+id)
func run()->void:
	var Motion:Script=load("res://scene/character_motion.gd")
	if Motion==null:
		push_error("Real motion option script unavailable")
		quit(1)
		return
	idle_rows=Motion.get_idle_options()
	emote_rows=Motion.get_emote_options()
	mood_rows=Motion.get_mood_options()
	expect(Collection.get_presets().size()==10,"Ten actual profiles")
	expect(idle_rows.size()>=10,"At least ten actual idles")
	expect(emote_rows.size()>=20,"At least twenty actual emotes")
	expect(mood_rows.size()>=6,"Actual moods")
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	root.add_child(receiver)
	hud=preload("res://ui/hud.gd").new()
	root.add_child(hud)
	p=hud._phase2
	wardrobe=preload("res://scene/wardrobe.gd").new()
	hud.character_studio_changed.connect(func(active):events.append(["studio",active]))
	hud.character_model_requested.connect(func(id):
		events.append(["model",id])
		appearance=Collection.canonical_state({"model":id})
		context())
	hud.character_shape_requested.connect(func(id,value):
		events.append(["shape",id,value])
		var next:Dictionary=appearance.duplicate(true)
		if not next.has("shapes"):next.shapes={}
		next.shapes[id]=value
		expect(Collection.is_valid_state(next),"Slider emitted valid bounded shape")
		appearance=Collection.canonical_state(next)
		context())
	hud.character_shapes_reset_requested.connect(func():
		events.append(["reset_shapes"])
		appearance=Collection.canonical_state({"model":appearance.get("model","original")})
		context())
	hud.character_idle_requested.connect(func(id):events.append(["idle",id]);motion.idle=id;context())
	hud.character_emote_requested.connect(func(id):events.append(["emote",id]);motion.emote=id;context())
	hud.character_mood_requested.connect(func(id):events.append(["mood",id]);motion.mood=id;context())
	hud.character_emote_stop_requested.connect(func():events.append(["stop"]);motion.emote="";context())
	hud.character_locomotion_requested.connect(func(id):events.append(["move",id]);motion.locomotion=id;context())
	hud.character_jump_requested.connect(func():events.append(["jump"]);motion.jumping=true;context())
	hud.wardrobe_choice_requested.connect(func(slot,id):
		events.append(["wear",slot,id])
		wardrobe_state.choices[slot]=id
		wear_context())
	hud.wardrobe_color_requested.connect(func(part,hex):
		events.append(["dye",part,hex])
		wardrobe_state.colors[part]=hex
		wear_context())
	for res:Vector2i in [Vector2i(1280,720),Vector2i(2460,1080),Vector2i(640,360),Vector2i(768,432),Vector2i(480,320),Vector2i(360,240)]:
		root.size=res
		appearance={}
		motion={"idle":"seated","emote":"","mood":"neutral","locomotion":"walk","jumping":false}
		wardrobe_state={"choices":{},"colors":{}}
		context()
		wear_context()
		hud.set_editing(false)
		await process_frame
		events.clear()
		receiver.touches=0
		await show_menu()
		expect(p._mode=="character" and hud.get_character_panel_rect().has_area(),"Direct Room notebook route")
		expect(p._studio_active and events==[["studio",true]],"Preview camera activation exactly once")
		expect(hud.get_character_panel_rect().end.x<root.size.x*.78,"Live one-character preview unobstructed")
		verify()
		expect(p._entry_rows.size()==Collection.get_presets().size(),"Every real look visible in selector")
		for row:Dictionary in Collection.get_presets():
			await pick(row.id)
			expect(events[-1]==["model",row.id],"Real stable look selected")
			expect(appearance.get("model","original")==row.id,"Authoritative selected model state")
		expect(p._status.text.contains("Blossom bow") and p._section_label.text.contains("matching outfit"),"Selected look name and ensemble behavior disclosed")
		hit("shape")
		await process_frame
		verify()
		expect(p._entry_rows.size()==Collection.get_shape_controls("blossom_bow").size(),"All current shape controls listed")
		for control:Dictionary in Collection.get_shape_controls("blossom_bow"):
			await pick(control.id)
			expect(p._mode=="character_shape","Shape connects to a real slider")
			verify()
			var fit:HSlider=p._fit
			expect(fit.size.x>=48 and fit.size.y>=48,"Slider touch surface")
			expect(is_equal_approx(fit.value,float(control.default)),"Preset-specific default")
			var rect:=fit.get_global_rect()
			var left:=rect.get_center()-Vector2(rect.size.x*.49,0)
			var right:=rect.get_center()+Vector2(rect.size.x*.49,0)
			var to_max:=not is_equal_approx(float(control.default),float(control.max))
			var goal:float=float(control.max if to_max else control.min)
			var from:=left if to_max else right
			var to:=right if to_max else left
			touch(from,true)
			drag(to)
			var in_drag:=fit.value
			motion.emote=emote_rows[0].id
			context()
			expect(is_equal_approx(fit.value,in_drag),"Unrelated performance update leaves in-progress slider intact")
			motion.emote=""
			context()
			touch(to,false)
			await process_frame
			expect(events[-1][0]=="shape" and events[-1][1]==control.id,"Raw drag requests selected shape")
			expect(is_equal_approx(float(events[-1][2]),goal),"Slider reaches precise chosen bound")
			expect(is_equal_approx(fit.value,goal),"Authoritative bound echoed")
			var count:=events.size()
			touch(from,true,2)
			touch(from,false,2,true)
			expect(events.size()==count and is_equal_approx(fit.value,goal),"Canceled slider gesture unchanged")
			hit("minus" if to_max else "plus")
			await process_frame
			expect(events[-1][1]==control.id and not is_equal_approx(events[-1][2],goal),"Accessible step actually changes shape")
			fit.grab_focus()
			var before_key:=events.size()
			keyboard(KEY_LEFT if to_max else KEY_RIGHT)
			await process_frame
			expect(events.size()>before_key and events[-1][1]==control.id,"Native keyboard slider changes shape")
			hit("reset_shape")
			await process_frame
			expect(is_equal_approx(fit.value,float(control.default)),"Restore this preset’s individual shape")
			hit("back")
			await process_frame
		await pick("ear_length")
		var previous:=events.size()
		appearance={"model":"moonbeam"}
		context()
		await process_frame
		expect(p._mode=="character_shapes" and events.size()==previous,"External profile replacement abandons stale fitting editor")
		appearance={"model":"blossom_bow"}
		context()
		await process_frame
		hit("reset_shapes")
		await process_frame
		verify()
		hit("confirm")
		await process_frame
		expect(appearance=={"model":"blossom_bow"},"Shape reset preserves selected model")
		hit("dyes")
		await process_frame
		expect(p._mode=="wardrobe_parts","Direct dyes route")
		await pick("hood")
		hit("Mint")
		expect(wardrobe_state.colors.hood=="#A5D5BA","Swatches actually modify wardrobe color")
		hit("back")
		await process_frame
		hit("back")
		await process_frame
		hit("wear")
		await process_frame
		expect(p._mode=="wardrobe" and p._buttons.has("back") and hud.get_character_panel_rect().has_area(),"Studio keeps fitting camera in wardrobe")
		expect(p._entry_rows.size()==wardrobe.get_options().size(),"All wardrobe slots present")
		await pick("dress")
		var options:Array=p._slot.choices
		expect(options.size()>=5,"Real expanded dresses")
		var chosen:String=options[-1].id
		await pick(chosen)
		expect(wardrobe_state.choices.dress==chosen and hud.get_character_panel_rect().has_area(),"Long wardrobe list selectable with live preview")
		hit("back")
		await process_frame
		hit("back")
		await process_frame
		hit("motion")
		await process_frame
		expect(p._mode=="character_motion" and hud.get_character_panel_rect().has_area(),"Motion notebook route with same single live preview")
		verify()
		await pick("idles")
		verify()
		expect(p._entry_rows.size()==idle_rows.size(),"All actual idle options")
		await pick(str(idle_rows[-1].id))
		expect(events[-1]==["idle",idle_rows[-1].id] and motion.idle==idle_rows[-1].id,"Selected actual idle")
		hit("back")
		await process_frame
		await pick("emotes")
		verify()
		expect(p._entry_rows.size()==emote_rows.size(),"All actual emotes available")
		expect(p._buttons.stop_emote.disabled,"Stop disabled when no performance")
		for i in [0,emote_rows.size()-1]:
			await pick(emote_rows[i].id)
			expect(events[-1]==["emote",emote_rows[i].id],"Actual emote dispatch")
			expect(not p._buttons.stop_emote.disabled,"Stop reflects actual active emote")
			hit("stop_emote")
			expect(events[-1]==["stop"] and p._buttons.stop_emote.disabled,"Stop works, state current")
		hit("back")
		await process_frame
		await pick("moods")
		verify()
		await pick(mood_rows[-1].id)
		expect(motion.mood==mood_rows[-1].id,"Mood dispatch")
		hit("neutral")
		expect(events[-1]==["mood","neutral"],"Clear mood")
		hit("back")
		await process_frame
		await pick("movement")
		verify()
		for gait in ["walk","run","sneak","skip"]:
			await pick(gait)
			expect(events[-1]==["move",gait],"Locomotion exact ID")
		hit("jump")
		expect(events[-1]==["jump"] and p._buttons.jump.disabled,"Jump event and pending guard")
		var world_count:=receiver.touches
		touch(Vector2.ONE,true);touch(Vector2.ONE,false)
		expect(receiver.touches==world_count and world_count==0,"Studio modal shield with visible room")
		expect(hud.close_menu(),"Android Back closes studio")
		expect(events[-1]==["studio",false] and not hud.get_character_panel_rect().has_area(),"Camera restored after close")
		touch(Vector2(root.size)*.5,true);touch(Vector2(root.size)*.5,false)
		expect(receiver.touches==2,"Room touch re-enabled")
		hud.open_menu()
		await process_frame
		press(hud._menu._buttons.wardrobe)
		await process_frame
		expect(p._mode=="wardrobe" and not p._studio_active and not p._buttons.has("back"),"Legacy Wardrobe preserved as its own route")
		hud.close_menu()
	wardrobe.free()
	print("QA22_CHARACTER_UI_RESULT checks=%d failed=%d"%[checks,failed])
	quit(1 if failed else 0)
