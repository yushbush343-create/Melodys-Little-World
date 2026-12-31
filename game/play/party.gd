extends Node3D
## A tea party: a quilt on the floor, treats from the pantry, and one or two of
## the other models as guests. Guests are loaded in the background.
const Atelier := preload("res://scene/atelier_actor.gd")
const Things := preload("res://play/things.gd")
const Sheet := preload("res://ui/play/sheet.gd")
const TURNS := 9
const BEAT := 4.4
const HELLO := ["You kept my cup warm!","I brought my good ears","Is that cake? I smelled cake","What a soft quilt"]
const CHAT := ["The tea is telling jokes","My cup has a tiny face","I saved you the big one","Did you hear the kettle sing?","This one tastes like Sunday","I dreamed about a very round cloud",
	"Your ears look lovely today","One more sip, then one more","The spoon and I are friends now","Shall we do this every day?","I counted the sprinkles. Nine!","Careful, the biscuit is shy","If I hum, does the tea stay warm?","I would live in a teapot"]
const BYE := ["That was the best tea","See you soon, sweet bun","I left you something"]

var play # playground
var guests:Array[Node3D]=[]
var _who:Array=[]
var _food:Array=[]
var _state:=""
var _time:=0.
var _turn:=0
var _place:=""
var _middle:=Vector3.ZERO
var _set:Node3D
var _dishes:Array[Node3D]=[]
var _snug:=1. # a full room gets a smaller quilt
var _bubble:PanelContainer
var _words:Label
var _name:Label
var _speaker:=0
var _from:=0. # which way the camera is
var _frame:Array=[] # the view from before the party
var _kept:Array[Resource]=[] # models stay loaded only while the guests are here

func on()->bool:return not _state.is_empty()

func _here()->String:return "%s:%d"%[play.main.world_save.get_active_id(),play.room_index()]

## Room for the quilt and everyone around it, as near to Melody as it gets.
func find_spot()->Vector2:
	for snug in [1.,.86,.72]:
		_snug=snug
		var spot:=_look_for_floor()
		if spot!=Vector2.INF:return spot
	return Vector2.INF

func _look_for_floor()->Vector2:
	var reach:float=play.tall()/1.3*_snug
	var foot:Rect2=play.main.placement.footprint.grow(-.98*reach)
	var me:=Vector2(play.hero().position.x,play.hero().position.z)
	var best:=Vector2.INF
	for i in 13:
		for j in 13:
			var p:=foot.position+foot.size*Vector2(i,j)/12.
			if best!=Vector2.INF and p.distance_to(me)>=best.distance_to(me):continue
			var clear:bool=play.main.room._free(p)
			for r in 16:
				for d in [.35,.65,.95]:clear=clear and play.main.room._free(p+Vector2.from_angle(TAU*r/16.)*d*reach)
			if clear:best=p
	return best

func start(who:Array,food:Array)->bool:
	if on() or who.is_empty() or food.is_empty():return false
	var spot:=find_spot()
	if spot==Vector2.INF:
		play.say("Clear a bit of floor first. The quilt is big")
		return false
	_who=who.slice(0,2)
	_food=food.slice(0,3)
	for id in _food:play.store.add(play.store.data.pantry,id,-1)
	play.store.dirty=true
	_place=_here()
	_state="load"
	play.relight()
	_time=0.
	_turn=0
	_middle=Vector3(spot.x,play.main.room.FLOOR_Y,spot.y)
	var cam:Vector3=play.main.rig.global_position-play.main.room.to_global(_middle)
	_from=atan2(cam.x,cam.z)
	_set=play.piece("thing_party")
	_set.rotation.y=_from
	_set.scale=Vector3.ONE*play.tall()*.86*_snug
	add_child(_set)
	_set.position=_middle
	for i in _food.size():
		var d:Node3D=play.piece("dish_"+_food[i])
		var a:float=[0.,-.85,.85][i]
		d.scale=Vector3.ONE*.95
		d.position=Vector3(sin(a)*.34,.022,cos(a)*.34)
		_set.add_child(d)
		_dishes.append(d)
	var made:=make_bubble(play)
	_bubble=made[0]
	_name=made[1]
	_words=made[2]
	_look_closer()
	var back:=_seat(0)
	play.main.room.perch(play.main.room.to_global(back),_facing(back),"sit_floor")
	play.burst(play.main.room.to_global(_middle)+Vector3(0,.4,0),"heart",16)
	play.say("The kettle is on")
	play.changed.emit()
	return true

## Everyone sits on the far side of the quilt, so faces and treats stay in view:
## Melody in the middle, or beside a single guest.
func _seat(i:int)->Vector3:
	var a:float=_from+PI+([0.,-1.32,1.32][i] if _who.size()>1 else [-.62,.62][i])
	return _middle+Vector3(sin(a),0,cos(a))*.76*play.tall()/1.3*_snug

# Towards the quilt, and a little towards whoever is watching.
func _facing(at:Vector3)->float:return lerp_angle(atan2(_middle.x-at.x,_middle.z-at.z),_from,.38)

func _process(dt:float)->void:
	if _state.is_empty():return
	if _here()!=_place or play.main.editing:return stop()
	_time+=dt
	match _state:
		"load":_load()
		"hello":
			if _time>2.8:_next("tea")
		"tea":
			if _time>BEAT:
				_turn+=1
				if _turn>TURNS:_next("bye")
				else:_say_turn()
		"bye":
			if _time>3.2:return _finish()
	for i in guests.size():_pose(guests[i],i+1,dt)
	if _bubble.visible:
		_bubble.modulate.a=clampf(minf(_time*4.,(BEAT-.4-_time)*3.),0.,1.)
		_place_bubble()

func _place_bubble()->void:
	place_bubble(play,_bubble,play.main.room.to_global(_seat(_speaker)+Vector3(0,(1.36 if _state!="tea" else 1.18)*play.tall(),0)))

## A speech bubble on the HUD: [panel, name, words].
static func make_bubble(play_)->Array:
	var panel:=PanelContainer.new()
	panel.add_theme_stylebox_override("panel",Sheet._style(Color("#fffaf0"),Color("#f3a9bb"),3,18,10))
	var name_:=Sheet.text("",11,Sheet.MUTED)
	var said:=Sheet.text("",16,Sheet.BERRY,Sheet.TITLE)
	for l:Label in [name_,said]:l.autowrap_mode=TextServer.AUTOWRAP_OFF
	panel.add_child(Sheet.column([name_,said],0))
	for c in [panel]+panel.find_children("*","Control",true,false):c.mouse_filter=Control.MOUSE_FILTER_IGNORE
	panel.visible=false
	play_.main.hud.add_child(panel)
	play_.main.hud.move_child(panel,0)
	return [panel,name_,said]

static func place_bubble(play_,panel:PanelContainer,head:Vector3)->void:
	var cam:Camera3D=play_.main.rig
	var view:=play_.get_viewport().get_visible_rect().size as Vector2
	if cam.is_position_behind(head) or not Rect2(Vector2.ZERO,Vector2(view.x,view.y*.8)).grow(view.x*.08).has_point(cam.unproject_position(head)):
		panel.modulate.a=0.
		return
	panel.scale=Vector2.ONE*play_.main.hud.play_sheet._unit*(1. if play_.main.rig.view_name in ["first","third"] else .72)
	panel.reset_size()
	var box:=panel.size*panel.scale
	var left_:=view.x*.19 if cam.unproject_position(head).y-box.y<view.y*.33 else 8. # clear of the round buttons
	panel.global_position=(cam.unproject_position(head)-Vector2(box.x*.5,box.y)).clamp(Vector2(left_,view.y*.155),(Vector2(view.x,view.y*.84)-box-Vector2(8,8)).max(Vector2(left_,view.y*.155))) # below the top buttons

## In the room views the camera leans in for the party and back out after it.
func _look_closer()->void:
	var rig:Camera3D=play.main.rig
	if rig.view_name not in ["dollhouse","overhead"]:return
	_frame=[rig.view_name,rig.size,rig.pan_offset]
	_glide(3.5*play.tall()/1.3,play.main.room.to_global(_middle)+Vector3(0,.62*play.tall(),0)-rig.focus)

func _glide(size:float,pan:Vector3)->void:
	var rig:Camera3D=play.main.rig
	var from:=rig.size
	var was:Vector3=rig.pan_offset
	var view:String=rig.view_name
	var tween:=rig.create_tween()
	tween.tween_method(func(k:float):
		if rig.view_name!=view:return
		rig.size=lerpf(from,size,k)
		rig.pan_offset=was.lerp(pan,k)
		rig.apply_pose(),0.,1.,.01 if play.still() else .9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _load()->void:
	if not play.main._loading_model.is_empty():return # one model at a time
	var id:String=_who[_kept.size()]
	var path:=Atelier.path_for(id)
	var at:=ResourceLoader.load_threaded_get_status(path)
	if at==ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		if ResourceLoader.load_threaded_request(path)!=OK:stop()
		return
	if at==ResourceLoader.THREAD_LOAD_IN_PROGRESS:return
	var scene:Resource=ResourceLoader.load_threaded_get(path)
	if scene==null:return stop()
	_kept.append(scene)
	var guest:=Atelier.new()
	add_child(guest)
	guest.setup(id)
	guests.append(guest)
	guest.scale=Vector3.ONE*.01
	if _kept.size()<_who.size():return
	for i in guests.size():
		play.burst(play.main.room.to_global(_seat(i+1))+Vector3(0,.5,0),"star",18)
	play.main.sound.feedback("pet",true,1.3)
	_next("hello")
	_speak(1,HELLO.pick_random())

func _next(state:String)->void:
	_state=state
	_time=0.
	if state=="tea":_say_turn()
	elif state=="bye":
		_speak(1,BYE.pick_random())
		if play.main.room.perched() in ["tea","sit_floor"]:
			play.main.room.unperch()
			play.main.room.play_emote("wave")

func _say_turn()->void:
	_time=0.
	var who:=_turn%(guests.size()+1)
	if who>0:_speak(who,CHAT[(play.store.data.day+_turn*5+_who[who-1].hash())%CHAT.size()])
	else:_bubble.visible=false
	# Her own sip, unless she has wandered off.
	if play.main.room.perched() in ["tea","sit_floor"]:play.main.room.perch(play.hero().global_position,play.hero().rotation.y,"tea" if who==0 else "sit_floor")
	if _turn>0 and _turn%3==0 and not _dishes.is_empty():
		var d:Node3D=_dishes.pop_back()
		play.burst(d.global_position+Vector3(0,.05,0),"crumb",12)
		play.main.sound.feedback("place",false,1.5)
		d.queue_free()

func _speak(who:int,words:String)->void:
	if who>guests.size():return
	_words.text=words
	_name.text=Atelier.find_entry(_who[who-1]).name
	_speaker=who
	_bubble.modulate.a=0.
	_bubble.visible=true

func _pose(g:Node3D,i:int,dt:float)->void:
	var tall:float=play.tall()
	var at:=_seat(i)
	var standing:=_state in ["load","hello","bye"]
	var grow:=1.
	if _state=="load":grow=.01
	elif _state=="hello":grow=smoothstep(0.,.45,_time)
	elif _state=="bye":grow=1.-smoothstep(2.7,3.1,_time)
	g.scale=Vector3.ONE*tall*maxf(.01,grow)
	g.position=at-Vector3(0,0. if standing else .185*tall,0)
	g.rotation.y=_facing(at)
	var talking:=_state=="tea" and _turn%(guests.size()+1)==i
	var clip:="wave" if standing else ("idle_seat_chat" if talking else ("idle_seat_tea" if (_turn+i)%2 else "idle_seat_sit_floor"))
	g.animate(clip,dt,0.,0.,_time+(0. if standing else i*.7),"happy",play.still())

func _finish()->void:
	var friends:Dictionary=play.store.data.friends
	for id in _who:
		friends[id]=int(friends.get(id,0))+1
		play.town.grow_closer(id,2)
		play.burst(play.main.room.to_global(_middle)+Vector3(0,.5,0),"heart",12)
	var sweets:=Things.DISHES.keys().filter(func(d):return Things.DISHES[d][1]=="sweet" and play.life.knows(d))
	var gift:String=sweets.pick_random()
	play.store.add(play.store.data.pantry,gift)
	play.say("%s left you a present: %s"%[Atelier.find_entry(_who[0]).name,Things.DISHES[gift][0]])
	_clear()
	play.earn(4+2*_who.size(),"party")

## Called off: anything not eaten yet goes back to the pantry.
func stop()->void:
	if not on():return
	for i in _dishes.size():play.store.add(play.store.data.pantry,_food[i])
	play.store.dirty=true
	if play.main.room.perched() in ["tea","sit_floor"]:play.main.room.unperch()
	_clear()

func _clear()->void:
	if _state=="load" and _kept.size()<_who.size():
		# A load that was started has to be collected, or it stays in memory.
		var path:=Atelier.path_for(_who[_kept.size()])
		if ResourceLoader.load_threaded_get_status(path)!=ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:ResourceLoader.load_threaded_get(path)
	_state=""
	if is_inside_tree():play.relight()
	for c in get_children():c.queue_free()
	if is_instance_valid(_bubble):_bubble.queue_free()
	if not _frame.is_empty() and is_inside_tree() and play.main.rig.view_name==_frame[0]:_glide(_frame[1],_frame[2])
	_frame=[]
	guests.clear()
	_dishes.clear()
	_kept.clear()
	_set=null
	_bubble=null
	play.changed.emit()

func _exit_tree()->void:
	if on():stop()
