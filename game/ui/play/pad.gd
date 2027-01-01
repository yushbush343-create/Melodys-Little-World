extends Control
## Buttons over the room: things to do and the lights everywhere, the walking
## pad in first and third person, and a small card for the furniture in hand.
const Sheet := preload("res://ui/play/sheet.gd")
const Catalog := preload("res://scene/catalog.gd")
const SHOWN_FOR := 9.
var play
var sheet
var view := "dollhouse"
var editing := false
var wheel
var _keys := {}
var _card := PanelContainer.new()
var _high := false # the spell card sits above Melody, so she can be seen
var _card_box := GridContainer.new()
var _name := Label.new()
var _left := 0.
var _look := 0.
var _glance := 0
var _near := {}
var _area := Vector2.ZERO
var _foot := 0.

class Round extends Button:
	var art:Texture2D
	var words:=""
	var lit:=false # the open tab
	var dot:=false # something is waiting
	func _draw()->void:
		var r:=minf(size.x,size.y)*.5
		var c:=size*.5
		var down:=button_pressed or get_draw_mode() in [DRAW_PRESSED,DRAW_HOVER_PRESSED]
		draw_circle(c,r,Color("#943951") if down else Color("#f5c6cf"),true,-1.,true)
		draw_circle(c,r-3,Color("#ffd98a") if down or lit else Color("#fff6e8"),true,-1.,true)
		if disabled:draw_circle(c,r-3,Color("#efe2d8"),true,-1.,true)
		var s:=r*1.42
		draw_texture_rect(art,Rect2(c-Vector2(s*.5,s*.60),Vector2(s,s)),false,Color(1,1,1,.45 if disabled else 1.))
		var band:=Rect2(Vector2(c.x-r*.86,size.y-15),Vector2(r*1.72,16))
		var style:=StyleBoxFlat.new()
		style.bg_color=Color("#943951")
		style.set_corner_radius_all(8)
		draw_style_box(style,band)
		draw_string(preload("res://ui/type/Nunito_700Bold.ttf"),Vector2(band.position.x,size.y-3),words,HORIZONTAL_ALIGNMENT_CENTER,band.size.x,11,Color("#fff6e8"))
		if dot:
			draw_circle(Vector2(size.x-9,9),8,Color("#fff6e8"),true,-1.,true)
			draw_circle(Vector2(size.x-9,9),6,Color("#e8506f"),true,-1.,true)
		if has_focus():draw_arc(c,r+2,0,TAU,48,Color("#225e52"),3.,true)

func _ready()->void:
	mouse_filter=MOUSE_FILTER_IGNORE
	for spec in [["hub","To do","Things to do",func():sheet.open("hub")],["light","Lights","Switch the lights",func():play.flip_lights()],["house","Home","Go back home",func():play.town.leave()],["use","Use","Use what is in reach",_use],["run","Run","Run while walking",Callable()],["view","View","Switch between her eyes and following her",_swap],["bag","Quick","Open the quick wheel",func():wheel.open(size*.5)]]:
		var b:=round_button(Sheet.Board.picture("icon_routine" if spec[0]=="bag" else "icon_"+spec[0]),spec[1],spec[2])
		if spec[3].is_valid():b.pressed.connect(spec[3])
		add_child(b)
		_keys[spec[0]]=b
	_keys.run.toggle_mode=true
	_keys.run.toggled.connect(func(on):play.main.room.sprint=on)
	_card.add_theme_stylebox_override("panel",Sheet._style(Sheet.PAPER,Sheet.THREAD,2,18,6))
	add_child(_card)
	var h:=HBoxContainer.new()
	h.add_theme_constant_override("separation",8)
	_card.add_child(h)
	Sheet.dress(_name,15,Sheet.TITLE,Sheet.BERRY)
	_name.custom_minimum_size.x=122
	_name.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_name.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	_name.size_flags_vertical=SIZE_EXPAND_FILL
	h.add_child(_name)
	_card_box.add_theme_constant_override("h_separation",6)
	_card_box.add_theme_constant_override("v_separation",6)
	h.add_child(_card_box)
	h.add_child(Sheet.btn("X",dismiss,false,38))
	h.get_child(2).accessibility_name="Close"
	h.get_child(2).size_flags_vertical=SIZE_SHRINK_CENTER
	_card.hide()
	play.changed.connect(func():arrange(_area,_foot))
	wheel=load("res://ui/play/wheel.gd").new()
	wheel.pad=self
	add_child(wheel)

static func round_button(art:Texture2D,words:String,tip:String)->Round:
	var b:=Round.new()
	b.art=art
	b.words=words
	b.flat=true
	b.tooltip_text=tip
	b.accessibility_name=tip
	b.mouse_filter=MOUSE_FILTER_STOP
	for k in ["normal","hover","pressed","focus","disabled","hover_pressed"]:b.add_theme_stylebox_override(k,StyleBoxEmpty.new())
	return b

func walking()->bool:return view in ["first","third"]

func _swap()->void:play.main._set_view("third" if view=="first" else "first")

func _use()->void:
	if _near.has("thing") and play.main.room.perched().is_empty():return play.town.touch(_near.thing)
	if not play.main.room.perched().is_empty():
		play.main.room.unperch()
		dismiss()
	elif not _near.is_empty():play.tap_item(_near.id)
	else:play.say("Walk up to something first")

func set_state(view_:String,editing_:bool)->void:
	view=view_
	editing=editing_
	if editing or not walking():
		_keys.run.button_pressed=false
		_near={}
	if editing:dismiss()
	arrange(_area,_foot)

## foot is the top edge of the toolbar in the HUD's own units.
func arrange(area:Vector2,foot:float)->void:
	_area=area
	_foot=foot
	size=area
	var on:=walking() and not editing
	for k in ["hub","light","house"]:_keys[k].visible=not editing
	_keys.light.visible=not editing and not play.town.on()
	_keys.house.visible=not editing and play.town.on()
	for k in ["use","run","view","bag"]:_keys[k].visible=on
	var w:=area.x
	var y:=foot-8.
	for spec in [["hub",Vector2(12,72),58.],["light",Vector2(76,72),58.],["house",Vector2(76,72),58.],["use",Vector2(w-92,y-80),80.],["run",Vector2(w-162,y-64),64.],["view",Vector2(w-76,y-150),64.],["bag",Vector2(w-146,y-134),64.]]:
		var big:=1.22 if play.store.data.large else 1.
		var at:Vector2=spec[1]
		if spec[0] in ["hub","light","house"]:at.x=12.+(at.x-12.)*big
		else:
			at=Vector2(w,y)+(at-Vector2(w,y))*big
			if play.store.data.left:at.x=w-at.x-spec[2]*big
		_keys[spec[0]].position=at
		_keys[spec[0]].size=Vector2.ONE*spec[2]*big
	_fit_card()

func _fit_card()->void:
	if not _card.visible:return
	var most:=_area.x-(24. if not walking() else 350.)
	var wide:=80.
	for c:Control in _card_box.get_children():wide=maxf(wide,c.get_combined_minimum_size().x)
	_card_box.columns=3 if _high else clampi(int(clampf(most-190.,150.,460.)/(wide+6.)),1,maxi(1,_card_box.get_child_count()))
	_card.reset_size()
	var left:=12. if not walking() else 160.
	var right:=_area.x-(12. if not walking() else 174.)
	if walking() and play.store.data.left:
		left=174.
		right=_area.x-160.
	_card.position=Vector2(clampf((left+right-_card.size.x)*.5,8.,maxf(8.,_area.x-_card.size.x-8.)),66. if _high else maxf(66.,_foot-_card.size.y-(46. if not walking() else 42.)))

func show_card(row:Dictionary)->void:
	var def:Dictionary=Catalog.get_def(row.catalog)
	_open(def.name)
	for a in play.actions(row):_add(a[1],play.use.bind(row,a))
	var plot:Dictionary=play.store_plot(row.id)
	if not plot.is_empty():_add("Tend the box",play.tend.bind(row.id))
	_fit_card()

func show_pet()->void:
	var pets:Node3D=play.pets
	_open(pets.called())
	var jobs:={"feed":["Treat",sheet.open.bind("pet_food")],"wash":["Bath",pets.wash],"brush":["Brush",pets.brush],"cuddle":["Cuddle",pets.cuddle]}
	if jobs.has(pets.want):_add(jobs[pets.want][0],jobs[pets.want][1]) # what it is thinking of comes first
	for id in jobs:
		if id!=pets.want:_add(jobs[id][0],jobs[id][1])
	_add(pets.Pets.LIST[pets.pet.id].move_name,pets.special)
	_add("More",sheet.open.bind("pet"))
	_fit_card()

## While the wand is up: change the spell, or put it away.
func show_magic()->void:
	var magic:Node3D=play.magic
	var all:Array=magic.spells()
	var now:String=play.store.data.wand.spell
	_open(magic.Magic.SPELLS[now][0])
	_high=true
	_add("Next",func():magic.ready_spell(all[(all.find(now)+1)%all.size()]))
	_add("Book",sheet.open.bind("magic"))
	_add("Done",magic.put_away)
	_fit_card()

func show_door()->void:
	_open("Tiny door")
	_add("Make her tiny",play.magic.shrink_and_enter)
	_add("Secret rooms",sheet.open.bind("secrets"))
	_fit_card()

## A nap has begun: any dream she knows may come.
func show_dream()->void:
	_open("Melody is dreaming")
	_add("Dream along",func():sheet.open("dreamplay:"+play.story.dreams().pick_random()))
	_add("Pick a dream",sheet.open.bind("dreams"))
	_fit_card()

func show_neighbor(id:String)->void:
	var town:Node3D=play.town
	_open(town.nick(id))
	var mine:int=play.life.carrying(id)
	if mine>=0 and play.life.ready(mine):_add("Here you go!",play.life.finish.bind(mine))
	_add("Chat",town.chat.bind(id))
	_add("Gift",sheet.open.bind("gift:"+id))
	_add("Dance",town.together.bind(id))
	if mine<0 and play.life.offer(id)>=0:_add("Can I help?",sheet.open.bind("favor:%d"%play.life.offer(id)))
	_add("About",sheet.open.bind("neighbor:"+id))
	_fit_card()

func _open(title:String)->void:
	for c in _card_box.get_children():
		_card_box.remove_child(c)
		c.queue_free()
	_name.text=title
	_high=false
	_card.show()
	_left=SHOWN_FOR

func _add(words:String,go:Callable)->void:
	_card_box.add_child(Sheet.btn(words,func():
		dismiss()
		go.call(),_card_box.get_child_count()==0,80))

func dismiss()->void:_card.hide()

func _process(dt:float)->void:
	if not is_visible_in_tree():return
	if _card.visible:
		_left-=dt
		if _left<=0.:dismiss()
	_look-=dt
	if _look>0.:return
	_look=.2
	_glance-=1
	if _glance<=0:
		_glance=10
		var waits:bool=not play.plants(true).is_empty() or not play.plants(false).is_empty() or play.pets.pet!=null and play.pets.want!="" or play.life.waits()
		if waits!=_keys.hub.dot:
			_keys.hub.dot=waits
			_keys.hub.queue_redraw()
	var up:bool=not play.main.room.perched().is_empty()
	if up and not _card.visible and not walking() and not editing and not play.party.on():
		_open("Comfy")
		_add("Stand up",play.main.room.unperch)
		_fit_card()
	if not _keys.use.visible:return
	_near=play.in_reach() if not up else {}
	var words:String="Stand up" if up else ("Use" if not _near.is_empty() else "...")
	_keys.use.disabled=not up and _near.is_empty()
	if _keys.use.words!=words:
		_keys.use.words=words
		_keys.use.queue_redraw()
