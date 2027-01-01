extends SceneTree
## Direct gameplay controls must not depend on the fitting camera or mutate
## play mode. Actual option definitions + real native raw touches.
const Collection=preload("res://scene/character_collection.gd")
const Motion=preload("res://scene/character_motion.gd")
var checks:=0
var failed:=0
var hud:Control
var p:Control
var events:Array=[]
var state:Dictionary={}
var receiver:=Receiver.new()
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
func tap(pos:Vector2)->void:
	for down in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.index=0
		e.position=pos
		e.pressed=down
		root.push_input(e,true)
func press(b:Button)->void:tap(b.get_global_rect().get_center())
func context()->void:hud.set_character_context(Collection.get_presets(),Collection.get_shape_controls(),{},Motion.get_idle_options(),Motion.get_emote_options(),Motion.get_mood_options(),state)
func pick(id:String)->void:
	var b:Button=p._entry_rows[id][0]
	p._scroller.ensure_control_visible(b)
	await process_frame
	press(b)
	await process_frame
func open_notebook()->void:
	press(hud._animate_button)
	await process_frame
	expect(p.visible and p._mode=="character_motion" and p._gameplay_active,"Direct animate button opens real motion notebook")
	expect(not p._studio_active and not hud.get_character_panel_rect().has_area(),"No fitting stage requested during gameplay")
	expect(not p._buttons.has("looks") and not p._buttons.has("wear"),"Only actual gameplay actions in notebook")
func verify_buttons()->void:
	var room:=Rect2(Vector2.ZERO,Vector2(root.size))
	var direct:Array[Button]=[]
	for node in hud._sheet.get_children():
		if node is Button and node.is_visible_in_tree():direct.append(node)
	for i in direct.size():
		var b:=direct[i]
		expect(room.encloses(b.get_global_rect()),"Play HUD on screen "+b.text)
		expect(b.size.x>=48 and b.size.y>=48,"Play target "+b.text)
		expect(b.get_combined_minimum_size().x<=b.size.x,"Play caption fits "+b.text)
		expect(not b.accessibility_name.is_empty(),"Play accessible "+b.text)
		for j in range(i+1,direct.size()):
			expect(not b.get_global_rect().intersects(direct[j].get_global_rect()),"Play controls do not overlap "+b.text+" / "+direct[j].text)
func run()->void:
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	root.add_child(receiver)
	hud=preload("res://ui/hud.gd").new()
	root.add_child(hud)
	p=hud._phase2
	hud.play_toggle_requested.connect(func():
		events.append(["play"])
		hud.set_playing(not hud._playing))
	hud.character_studio_changed.connect(func(active):events.append(["studio",active]))
	hud.character_emote_requested.connect(func(id):events.append(["emote",id]);state.emote=id;context())
	hud.character_emote_stop_requested.connect(func():events.append(["stop"]);state.emote="";context())
	hud.character_idle_requested.connect(func(id):events.append(["idle",id]);state.idle=id;context())
	hud.character_mood_requested.connect(func(id):events.append(["mood",id]);state.mood=id;context())
	hud.character_locomotion_requested.connect(func(id):events.append(["gait",id]);state.locomotion=id;context())
	hud.character_jump_requested.connect(func():events.append(["jump"]);state.jumping=true;context())
	hud.character_autonomy_requested.connect(func(kind,on):
		events.append(["auto",kind,on])
		state.autonomy[kind]=on
		context())
	for dim:Vector2i in [Vector2i(1280,720),Vector2i(2460,1080),Vector2i(768,432),Vector2i(640,360),Vector2i(480,320),Vector2i(360,240)]:
		root.size=dim
		state={"idle":"upright","emote":"","mood":"neutral","locomotion":"walk","jumping":false,"autonomy":{"idle":false,"emotes":false,"movement":false},"autonomous":true}
		hud.set_editing(false)
		hud.set_playing(false)
		hud.set_view("dollhouse")
		hud.set_settings(hud.DEFAULT_SETTINGS)
		context()
		await process_frame
		events.clear()
		receiver.touches=0
		expect(hud._animate_button.visible and not hud._jump_button.visible and not hud._wave_button.visible,"Animation notebook available while wandering without direct buttons")
		await open_notebook()
		await pick("autonomy")
		expect(p._mode=="character_autonomy" and p._status.text.contains("wanders"),"Independent wandering controls")
		press(p._buttons.auto_idle)
		expect(events[-1]==["auto","idle",true] and state.autonomy=={"idle":true,"emotes":false,"movement":false},"Random idle independent")
		press(p._buttons.auto_emotes)
		expect(events[-1]==["auto","emotes",true] and state.autonomy.emotes and state.autonomy.idle,"Random emotes independent")
		press(p._buttons.auto_movement)
		expect(events[-1]==["auto","movement",true] and state.autonomy.values().count(true)==3,"Random movement independent")
		press(p._buttons.auto_idle)
		expect(events[-1]==["auto","idle",false] and not state.autonomy.idle and state.autonomy.emotes and state.autonomy.movement,"Disable only chosen toggle")
		expect(p._buttons.auto_idle.text.ends_with("Off") and p._buttons.auto_movement.text.ends_with("On"),"Echo actual authoritative toggle states")
		expect(hud.close_menu() and hud._animate_button.visible and not hud._playing,"Autonomy settings return to wandering without camera switch")
		press(hud._play)
		state.autonomous=false
		context()
		await process_frame
		expect(hud._playing and hud._animate_button.visible and hud._wave_button.visible and hud._jump_button.visible,"Controls immediately visible when directing Melody")
		verify_buttons()
		press(hud._wave_button)
		expect(events[-1]==["emote","wave"] and hud._wave_button.text=="Stop","Quick wave starts real emote")
		press(hud._wave_button)
		expect(events[-1]==["stop"] and hud._wave_button.text=="Wave","Quick Stop clears authoritative emote")
		press(hud._jump_button)
		expect(events[-1]==["jump"] and hud._jump_button.disabled,"Quick jump starts actual jump, no double dispatch")
		state.jumping=false
		context()
		expect(not hud._jump_button.disabled,"Quick jump re-enabled when motion ends")
		await open_notebook()
		await pick("emotes")
		expect(p._entry_rows.size()==Motion.get_emote_options().size() and p._entry_rows.size()>=24,"Every actual emote available from direct play")
		await pick("cheer")
		expect(events[-1]==["emote","cheer"] and not p.visible and hud._playing and hud._current_view=="dollhouse","Choice closes to unchanged playable room")
		await open_notebook()
		await pick("idles")
		expect(p._entry_rows.size()==Motion.get_idle_options().size() and p._entry_rows.size()>=12 and p._status.text.contains("Stand"),"All idles and upright default")
		await pick("sleepy")
		expect(events[-1]==["idle","sleepy"] and not p.visible,"Real idle choice dismisses to gameplay")
		await open_notebook()
		await pick("moods")
		expect(p._entry_rows.size()==Motion.get_mood_options().size() and p._entry_rows.size()>=9,"All real mood choices")
		await pick("happy")
		expect(events[-1]==["mood","happy"] and not p.visible,"Mood applied without changing camera")
		await open_notebook()
		await pick("movement")
		await pick("skip")
		expect(events[-1]==["gait","skip"] and not p.visible,"Actual gait selection")
		await open_notebook()
		await pick("autonomy")
		expect(p._status.text.contains("when you let"),"Guided players can choose future wandering preferences")
		press(p._buttons.auto_idle)
		expect(state.autonomy.idle,"Guided preference commits for next wander")
		press(p._buttons.back)
		await process_frame
		await pick("emotes")
		var before:=events.size()
		tap(Vector2.ONE)
		expect(receiver.touches==0 and events.size()==before,"Notebook modal isolates world touches")
		expect(hud.close_menu() and not p.visible and hud._playing,"Back returns to direct gameplay")
		tap(Vector2(dim)*.5)
		expect(receiver.touches==2,"Direct room floor touch still works")
		expect(events.filter(func(e):return e[0]=="studio").is_empty(),"Never entered fitting camera")
		var opts:Dictionary=hud.DEFAULT_SETTINGS.duplicate(true)
		opts.reduced_motion=true
		hud.set_settings(opts)
		expect(hud._jump_button.disabled,"Reduced motion disables Jump")
		hud.set_editing(true)
		expect(not hud._animate_button.visible and not hud._jump_button.visible,"Arranging keeps character controls out of way")
		hud.set_editing(false)
		hud.set_playing(false)
		hud.set_view("third")
		expect(hud._animate_button.visible and hud._jump_button.visible,"Follow camera direct exploration exposes controls")
		verify_buttons()
		await open_notebook()
		await pick("emotes")
		await pick("wave")
		expect(hud._current_view=="third" and not p.visible,"Emote selection preserves follow camera")
		hud.set_view("dollhouse")
		expect(hud._animate_button.visible and not hud._wave_button.visible and not hud._jump_button.visible,"Observe camera keeps animation notebook but removes direct quick controls")
		await open_notebook()
		expect(hud.close_menu() and not p.visible,"Close gameplay hub without studio tabs")
		hud.set_playing(true)
		hud.set_edit_context({"selection_count":0})
		hud.set_editing(true)
		hud.set_editing(false)
		hud.set_playing(false)
		expect(not p.visible and not hud.get_character_panel_rect().has_area(),"Hidden hub survives camera, direct play and room load relayouts")
	print("QA22B_PLAY_MOTION_UI checks=%d failed=%d"%[checks,failed])
	quit(1 if failed else 0)
