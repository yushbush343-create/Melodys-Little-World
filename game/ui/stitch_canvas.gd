extends Control
## Transparent sixteen-stitch tile, with one continuous stroke per pointer.
## Drawing, keyboard editing and a repeated swatch share the same image bytes.
signal cells_changed(value:String)
var cells:String=".".repeat(256)
var colors:Array=["#C34F75","#F5AFC5","#FFF0D8","#EDC57C","#A5D5BA","#BFA9E0","#A8CAE7","#76546D"]
var ink:=0
var erase:=false
var preview:=false
var copies:=2
var cursor:=Vector2i(0,0)
var _finger:=-1
var _mouse_down:=false
var _last:=Vector2i(-1,-1)
var _image:ImageTexture
const EDGING:=Color("#866778")
const PAPER:=Color("#FFF7E9")
const CHECK:=Color("#F2E1DD")

func _ready()->void:
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	texture_repeat=CanvasItem.TEXTURE_REPEAT_ENABLED
	mouse_filter=Control.MOUSE_FILTER_IGNORE if preview else Control.MOUSE_FILTER_STOP
	focus_mode=Control.FOCUS_NONE if preview else Control.FOCUS_ALL
	if not preview:
		mouse_default_cursor_shape=Control.CURSOR_CROSS
		accessibility_name="Sixteen by sixteen stitch canvas. Arrow keys move; Space paints; Delete erases."
		focus_entered.connect(queue_redraw)
		focus_exited.connect(queue_redraw)
	_refresh_image()

func set_design(design:Dictionary)->void:
	cells=str(design.get("cells",".".repeat(256)))
	colors=design.get("colors",colors).duplicate()
	copies=int(design.get("repeat",2))
	_refresh_image()

func _refresh_image()->void:
	if cells.length()!=256 or colors.size()!=8:return
	var im:=Image.create_empty(16,16,false,Image.FORMAT_RGBA8)
	var palette:Array[Color]=[]
	for c in colors:palette.append(Color(c))
	for i in 256:
		var code:=cells.unicode_at(i)-48
		if code>=0 and code<=7:im.set_pixel(i%16,floori(i/16.0),palette[code])
	if not is_instance_valid(_image):_image=ImageTexture.create_from_image(im)
	else:_image.update(im)
	queue_redraw()

func area()->Rect2:
	var side:=floorf(minf(size.x,size.y)-8)
	return Rect2(((size-Vector2.ONE*side)/2).floor(),Vector2.ONE*side)

func _draw()->void:
	var a:=area()
	if a.size.x<1:return
	draw_rect(a.grow(3),EDGING)
	draw_rect(a,PAPER)
	# Quiet linen checks distinguish clear cells from very light threads.
	var n:=8 if preview else 16
	var step:=a.size.x/n
	for y in n:
		for x in n:
			if (x+y)%2==1:draw_rect(Rect2(a.position+Vector2(x,y)*step,Vector2.ONE*(step+.12)),CHECK)
	if is_instance_valid(_image):
		draw_texture_rect_region(_image,a,Rect2(Vector2.ZERO,Vector2.ONE*16*(copies if preview else 1)),Color.WHITE,false,false)
	if not preview:
		for i in range(1,16):
			var p:=a.position+Vector2.ONE*a.size.x*i/16.0
			var c:=Color("#936F865C") if i%4==0 else Color("#936F8635")
			draw_line(Vector2(p.x,a.position.y),Vector2(p.x,a.end.y),c,1)
			draw_line(Vector2(a.position.x,p.y),Vector2(a.end.x,p.y),c,1)
		if has_focus():
			draw_rect(Rect2(a.position+Vector2(cursor)*step,Vector2.ONE*step),Color("#225E52"),false,2)

func _cell(p:Vector2)->Vector2i:
	var a:=area()
	if not a.has_point(p):return Vector2i(-1,-1)
	return Vector2i(((p-a.position)*16/a.size).floor())

func _dab(v:Vector2i,clear:bool)->bool:
	var i:=v.y*16+v.x
	var s:="." if clear else str(clampi(ink,0,7))
	if cells[i]==s:return false
	cells[i]=s
	return true

func _stroke(v:Vector2i)->void:
	if v.x<0:
		_last=v
		return
	var from:=v if _last.x<0 else _last
	var steps:=maxi(absi(v.x-from.x),absi(v.y-from.y))
	var changed:=false
	for k in range(0,steps+1):
		var xy:=Vector2i(Vector2(from).lerp(Vector2(v),float(k)/maxi(1,steps)).round())
		if _dab(xy,erase):changed=true
	cursor=v
	_last=v
	if changed:
		_refresh_image()
		cells_changed.emit(cells)
	else:queue_redraw()

func _gui_input(e:InputEvent)->void:
	if preview:return
	if e is InputEventScreenTouch:
		if e.pressed and _finger<0 and _cell(e.position).x>=0:
			grab_focus()
			_finger=e.index
			_last=Vector2i(-1,-1)
			_stroke(_cell(e.position))
		elif not e.pressed and e.index==_finger:
			if not e.canceled:_stroke(_cell(e.position))
			_finger=-1
			_last=Vector2i(-1,-1)
		accept_event()
	elif e is InputEventScreenDrag:
		if e.index==_finger:_stroke(_cell(e.position))
		accept_event()
	elif e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if e.pressed and _cell(e.position).x>=0:
			grab_focus()
			_mouse_down=true
			_last=Vector2i(-1,-1)
			_stroke(_cell(e.position))
		elif not e.pressed:
			if _mouse_down:_stroke(_cell(e.position))
			_mouse_down=false
			_last=Vector2i(-1,-1)
		accept_event()
	elif e is InputEventMouseMotion and _mouse_down:
		_stroke(_cell(e.position))
		accept_event()
	elif e is InputEventKey and e.pressed:
		match e.keycode:
			KEY_LEFT:cursor.x=maxi(0,cursor.x-1)
			KEY_RIGHT:cursor.x=mini(15,cursor.x+1)
			KEY_UP:cursor.y=maxi(0,cursor.y-1)
			KEY_DOWN:cursor.y=mini(15,cursor.y+1)
			KEY_SPACE,KEY_ENTER,KEY_KP_ENTER,KEY_DELETE,KEY_BACKSPACE:
				if _dab(cursor,erase or e.keycode in [KEY_DELETE,KEY_BACKSPACE]):
					_refresh_image()
					cells_changed.emit(cells)
			_:return
		queue_redraw()
		accept_event()
