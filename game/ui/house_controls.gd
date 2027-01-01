extends CanvasLayer
const Stick=preload("res://ui/travel_stick.gd")
const FontFace=preload("res://ui/type/Nunito_700Bold.ttf")
const CAPTIONS=["Off","Glass","On"]
var view
var stick=Stick.new()
var sheet=Control.new()
var buttons={}
var fingers={}
var start:=Vector2.ZERO
var dragged:=false
var unit:=1.

func button(key:String,text:String,action:Callable):
	var b=Button.new()
	b.text=text
	b.add_theme_font_override("font",FontFace)
	b.add_theme_font_size_override("font_size",15)
	b.clip_text=true
	b.focus_mode=Control.FOCUS_NONE
	b.pressed.connect(action)
	sheet.add_child(b)
	buttons[key]=b
	paint(b,key in ["enter","done"])

func paint(b:Button,accent:bool):
	var style=StyleBoxFlat.new()
	style.bg_color=Color("#99395c") if accent else Color("#fff4e7")
	style.set_corner_radius_all(roundi(15*unit))
	style.shadow_size=roundi(2*unit)
	style.shadow_color=Color("#70334835")
	b.add_theme_stylebox_override("normal",style)
	for state in ["hover","pressed"]:
		var hover=style.duplicate()
		hover.bg_color=style.bg_color.darkened(.08)
		b.add_theme_stylebox_override(state,hover)
	for state in ["font_color","font_pressed_color","font_hover_color"]:
		b.add_theme_color_override(state,Color.WHITE if accent else Color("#66374c"))

func setup(house):
	view=house
	layer=81
	var capture=Control.new()
	add_child(capture)
	capture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	capture.gui_input.connect(gesture)
	add_child(sheet)
	sheet.mouse_filter=Control.MOUSE_FILTER_IGNORE
	sheet.add_child(stick)
	button("prev","<",func():view.select(view.selected-1))
	button("room","",func():
		if not view.flying:
			view.zoom=maxf(2.,view.extent.size.length()/9.)
		view.select(view.selected))
	button("next",">",func():view.select(view.selected+1))
	button("enter","Enter",func():view.finished.emit(view.selected))
	button("walk","Walk",view.start_walk)
	button("fly","Fly",func():
		if view.flying:view.fit()
		else:
			view.flying=true
			view.select(view.selected))
	button("fit","Fit",view.fit)
	button("done","Close",func():view.finished.emit(-1))
	button("up","+",func():view.magnify(1.))
	button("down","−",func():view.magnify(-1.))
	button("all","",func():view.change(4,true))
	for i in 5:button(str(i),"",func():view.change(i))
	button("reset","Open",view.reset_surfaces)
	button("outside","Exterior",view.exterior)
	buttons.prev.accessibility_name="Previous room"
	buttons.next.accessibility_name="Next room"
	get_viewport().size_changed.connect(layout)
	layout()

func layout():
	var area=get_viewport().get_visible_rect()
	if OS.get_name()=="Android":
		var safe=DisplayServer.get_display_safe_area()
		var screen=DisplayServer.screen_get_size()
		if safe.has_area() and screen.x>0 and screen.y>0:
			var ratio=area.size/Vector2(screen)
			area=Rect2(Vector2(safe.position)*ratio,Vector2(safe.size)*ratio)
	unit=minf(area.size.x/810.,area.size.y/475.)
	sheet.position=area.position
	sheet.size=area.size
	var size=sheet.size/unit
	var x=(size.x-715)*.5
	for key in ["prev","room","next","enter","walk","fly","fit","done"]:
		var w=float({"room":190,"enter":84,"walk":76,"fly":74,"fit":62,"done":86}.get(key,49))
		buttons[key].position=Vector2(x,9)
		buttons[key].size=Vector2(w,48)
		x+=w+7
	x=(size.x-794)*.5
	for key in ["all","4","0","1","2","3","outside","reset"]:
		var w=114 if key=="all" else (60 if key=="reset" else 96)
		buttons[key].position=Vector2(x,size.y-56)
		buttons[key].size=Vector2(w,48)
		x+=w+6
	for i in 2:
		var b=buttons[["up","down"][i]]
		b.position=Vector2(size.x-62,size.y*.5-53+i*56)
		b.size=Vector2(50,50)
	for key in buttons:
		var b=buttons[key]
		b.position*=unit
		b.add_theme_font_size_override("font_size",roundi(15*unit))
		b.size*=unit
		paint(b,key in ["enter","done"])
	stick.size=Vector2(118,118)*unit
	stick.position=Vector2(20,size.y-193)*unit

func refresh():
	var i:int=view.selected
	var shell=view.shells[i]
	buttons.room.text="%s   %d/%d"%[view.plan.rooms[i].kind,i+1,view.shells.size()]
	buttons.room.tooltip_text="Focus on selected room"
	buttons.fly.text="Map" if view.flying else "Fly"
	stick.visible=view.flying
	buttons.up.visible=not view.walking
	buttons.down.visible=not view.walking
	paint(buttons.walk,view.walking)
	var roofs=[]
	for part in view.shells:
		if part.roof:roofs.append(part.visibility_modes.get(4,0))
	buttons.all.disabled=roofs.is_empty()
	buttons.all.text="Roofs · "+CAPTIONS[view.modes.get("roof",0)]
	if not roofs.is_empty() and roofs.min()!=roofs.max():buttons.all.text="Roofs · Mix"
	buttons.all.tooltip_text="All roofs together"
	for side in 5:
		var mode=view.surface_mode(i,side)
		var label=["Back","Right","Front","Left","Roof"][side]
		var b=buttons[str(side)]
		b.text=label+" · "+CAPTIONS[mode]
		b.tooltip_text=view.plan.rooms[i].kind+" "+label.to_lower()
		paint(b,mode==1)
	buttons["4"].disabled=not shell.roof
	if not shell.roof:buttons["4"].text="Open sky"

func gesture(event:InputEvent):
	if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		view.magnify(1. if event.button_index==MOUSE_BUTTON_WHEEL_UP else -1.)
		return
	var touch=event is InputEventScreenDrag or event is InputEventScreenTouch
	if not touch and not (event is InputEventMouseButton or event is InputEventMouseMotion):return
	var id:int=event.index if touch else -1
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		if event.pressed:
			fingers[id]=event.position
			start=event.position
			dragged=fingers.size()>1
		elif fingers.has(id):
			if not dragged and start.distance_to(event.position)<10.:view.pick(event.position)
			fingers.erase(id)
		return
	if not fingers.has(id):return
	var old:Vector2=fingers[id]
	fingers[id]=event.position
	if fingers.size()==2:
		var ids=fingers.keys()
		var other:Vector2=fingers[ids[1] if ids[0]==id else ids[0]]
		view.magnify(log(maxf(10.,other.distance_to(event.position))/maxf(10.,other.distance_to(old)))/.21)
		view.pan((event.position-old)*.5)
	elif fingers.size()==1:
		if start.distance_to(event.position)>8.:dragged=true
		if not dragged:return
		if not touch and event.button_mask&MOUSE_BUTTON_MASK_RIGHT:view.pan(event.position-old)
		else:view.orbit(event.position-old)

func _notification(what:int):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT or what==NOTIFICATION_APPLICATION_PAUSED:
		fingers.clear()
		stick.release()
