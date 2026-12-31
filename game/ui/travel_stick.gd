extends Control

var direction:=Vector2.ZERO
var pointer:=-1
var offset:=Vector2.ZERO

func _ready():
	accessibility_name="Movement joystick"
	visibility_changed.connect(release)

func release():
	pointer=-1
	offset=Vector2.ZERO
	direction=Vector2.ZERO
	queue_redraw()

func _has_point(point:Vector2)->bool:
	return point.distance_to(size*.5)<=size.x*.5

func _gui_input(event:InputEvent):
	var touch:=event is InputEventScreenTouch or event is InputEventScreenDrag
	if not touch and not (event is InputEventMouseButton or event is InputEventMouseMotion):return
	var id:int=event.index if touch else -2
	if event is InputEventMouseButton and event.button_index!=MOUSE_BUTTON_LEFT:return
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		if event.pressed and pointer==-1:pointer=id
		elif not event.pressed and pointer==id:
			release()
			accept_event()
			return
	if id!=pointer:return
	offset=((event.position-size*.5)/(size.x*.325)).limit_length()
	direction=offset.normalized()*maxf(0.,(offset.length()-.12)/.88)
	queue_redraw()
	accept_event()

func _draw():
	var c:=size*.5
	var r:=c.x
	var cream:=Color("#fff1d9")
	draw_circle(c,r,Color("#61395199"))
	draw_arc(c,r-3,0,TAU,64,cream,2,true)
	for i in 4:
		var axis:=Vector2.UP.rotated(i*PI*.5)
		var tip:=c+axis*r*.84
		for side in [-1,1]:draw_line(tip,tip-axis.rotated(side*.72)*r*.16,cream,3,true)
	var knob:=c+offset*r*.65
	draw_circle(knob,r*.35,cream)
	draw_circle(knob,r*.30,Color("#e8829c"))
	for i in 5:draw_circle(knob+Vector2.UP.rotated(i*TAU/5)*r*.12,r*.085,cream)
	draw_circle(knob,r*.075,Color("#e9ac47"))
