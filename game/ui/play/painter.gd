extends HBoxContainer
## An easel: nine brushes, stamps and stickers on a 640x480 canvas. A finished
## painting goes to the gallery and can hang on any wall.
const Notes := preload("res://ui/play/notebook.gd")
const Board := preload("res://play/board.gd")
const SIZE := Vector2i(640,480)
const COLOURS := ["#47283c","#ffffff","#e8476a","#f7a1b5","#f28a3c","#ffd45e","#6bbf74","#a9dcc3","#4f9fdb","#a5d8f3","#8a68cc","#a86a48"]
const BRUSHES := [["brush","Brush"],["crayon","Crayon"],["water","Water"],["spray","Spray"],["rainbow","Rainbow"],["fill","Fill"],["stamp","Stamp"],["sticker","Sticker"],["eraser","Rub out"]]
const STAMPS := ["heart","star","flower","cloud","drop"]
const STICKERS := ["thing_chick","dish_cupcake","dish_strawberry_milk","crop_strawberry","crop_tulip","fish_honey_koi","fish_jelly_drop","dish_mochi","icon_house","crop_sunflower","dish_donut","fish_moon_koi"]
var sheet
var store
var brush := "brush"
var ink := Color(COLOURS[2])
var wide := 14
var mirror := false
var image: Image
var saved := true
var print_id := "" # drawing cloth for a dress instead of a picture for the wall
var under: Image # a photo to draw on; the drawing stays on a clear sheet above it
var for_frame := -1 # the frame that gets the finished picture
var area := SIZE
var _texture: ImageTexture
var _canvas := TextureRect.new()
var _tools := {}
var _undo: Array = []
var _pick := 0
var _last := Vector2.INF
var _hue := 0.
var _changed := false
var _tips := {}
var _rng := RandomNumberGenerator.new()

func _ready()->void:
	add_theme_constant_override("separation",8)
	size_flags_vertical=SIZE_EXPAND_FILL
	if under:
		var k:=640./maxi(under.get_width(),under.get_height())
		area=Vector2i(maxi(1,int(under.get_width()*k)),maxi(1,int(under.get_height()*k)))
	image=Image.create(area.x,area.y,false,Image.FORMAT_RGBA8)
	image.fill(_blank())
	_texture=ImageTexture.create_from_image(image)
	var left:=GridContainer.new()
	left.columns=2
	left.add_theme_constant_override("h_separation",5)
	left.add_theme_constant_override("v_separation",5)
	add_child(left)
	for t in BRUSHES:
		var b:Button=sheet.btn(t[1],_choose.bind(t[0]),false,74)
		b.toggle_mode=true
		_tools[t[0]]=b
		left.add_child(b)
	var twin:Button=sheet.btn("Mirror",func():mirror=not mirror,false,74)
	twin.toggle_mode=true
	left.add_child(twin)
	_canvas.texture=_texture
	_canvas.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	_canvas.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_canvas.size_flags_horizontal=SIZE_EXPAND_FILL
	_canvas.size_flags_vertical=SIZE_EXPAND_FILL
	_canvas.custom_minimum_size=Vector2(240,160)
	_canvas.mouse_filter=MOUSE_FILTER_STOP
	_canvas.gui_input.connect(_input_on)
	if not print_id.is_empty():
		# Only the middle square becomes cloth; the sides are a little darker.
		_canvas.draw.connect(func():
			var k:=minf(_canvas.size.x/area.x,_canvas.size.y/area.y)
			var at:=(_canvas.size-Vector2(area)*k)*.5
			for x in [0.,560.]:_canvas.draw_rect(Rect2(at+Vector2(x*k,0),Vector2(80,480)*k),Color(.28,.16,.24,.22)))
	if under:
		var below:=TextureRect.new()
		below.texture=ImageTexture.create_from_image(under)
		below.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		below.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		below.show_behind_parent=true
		below.mouse_filter=MOUSE_FILTER_IGNORE
		below.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		_canvas.add_child(below)
	add_child(_canvas)
	left.add_child(sheet.btn("Size",func():
		wide={6:14,14:28,28:52,52:6}[wide]
		sheet.toast({6:"Fine tip",14:"Medium tip",28:"Big tip",52:"Giant tip"}[wide]),false,80))
	left.add_child(sheet.btn("Undo",undo,false,80))
	var right:=VBoxContainer.new()
	right.add_theme_constant_override("separation",5)
	add_child(right)
	var colours:=GridContainer.new()
	colours.columns=3
	colours.add_theme_constant_override("h_separation",4)
	colours.add_theme_constant_override("v_separation",4)
	right.add_child(colours)
	for c in COLOURS:colours.add_child(sheet.swatch(Color(c),func():
		ink=Color(c)
		if brush in ["eraser","rainbow","sticker"]:_choose("brush"),30))
	right.add_child(sheet.btn("New sheet",func():sheet.ask("Start a new sheet? This drawing is not kept unless you save it first.","New sheet",func():
		_keep()
		image.fill(_blank())
		_changed=true
		saved=true),false,98))
	right.add_child(sheet.btn("Save",save.bind(false),false,98))
	right.add_child(sheet.btn("Frame it" if for_frame>=0 else "Hang it" if print_id.is_empty() else "Wear it",save.bind(true),true,98))
	_choose("brush")

func _choose(t:String)->void:
	if t==brush and t in ["stamp","sticker"]:
		_pick+=1
		sheet.toast("Next "+t)
	brush=t
	for k in _tools:_tools[k].set_pressed_no_signal(k==t)

func _blank()->Color:return Color.TRANSPARENT if under else Color("#fffdf6")

## The photo with the drawing on it, as sharp as the photo was.
func finished()->Image:
	if under==null:return image
	var out:Image=under.duplicate()
	out.convert(Image.FORMAT_RGBA8)
	var ink_:Image=image.duplicate()
	ink_.resize(out.get_width(),out.get_height(),Image.INTERPOLATE_BILINEAR)
	out.blend_rect(ink_,Rect2i(Vector2i.ZERO,out.get_size()),Vector2i.ZERO)
	out.convert(Image.FORMAT_RGB8)
	return out

func _keep()->void:
	_undo.append(image.duplicate())
	if _undo.size()>10:_undo.pop_front()

func undo()->void:
	if _undo.is_empty():return
	image=_undo.pop_back()
	_changed=true

func save(hang:bool)->String:
	if not print_id.is_empty():
		if not store.keep_print(image,print_id):
			sheet.toast("Could not save. Is the phone full?")
			return ""
		if not saved:sheet.play.earn(2,"paint")
		saved=true
		if hang:
			if sheet.play.shop.wear_print(print_id):sheet.close()
		else:sheet.toast("Saved as cloth")
		return print_id
	var name:String=store.keep_picture(finished(),under!=null)
	if name.is_empty():
		sheet.toast("Could not save. Is the phone full?")
		return ""
	if not saved:sheet.play.earn(2,"paint")
	saved=true
	if hang and for_frame>=0:
		if for_frame<sheet.play.world().hung.size():
			var h:Dictionary=sheet.play.world().hung[for_frame]
			h.file=name
			h.look.turn=0
			if under==null:h.look.merge({"zoom":1.,"x":.5,"y":.5},true)
			sheet.play.reframed(for_frame)
		sheet.toast("In its frame!")
		sheet.go_back()
		return name
	if hang and not sheet.play.hang(name,sheet.row.get("id","")):
		sheet.toast("Every wall is full. It is safe in the gallery")
		return name
	sheet.toast("On the wall!" if hang else "Saved in the gallery")
	return name

func _spot(p:Vector2)->Vector2:
	var k:=minf(_canvas.size.x/area.x,_canvas.size.y/area.y)
	return (p-(_canvas.size-Vector2(area)*k)*.5)/k

func _input_on(e:InputEvent)->void:
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		_canvas.accept_event()
		if not e.pressed:
			_last=Vector2.INF
			return
		var p:=_spot(e.position)
		if not Rect2(Vector2.ZERO,area).has_point(p):return
		_keep()
		saved=false
		_last=p
		if brush=="fill":fill(Vector2i(p))
		else:dab(p)
	elif e is InputEventMouseMotion and e.button_mask&MOUSE_BUTTON_MASK_LEFT and _last!=Vector2.INF:
		_canvas.accept_event()
		if brush in ["fill","stamp","sticker"]:return
		var p:=_spot(e.position)
		var gap:=maxf(1.5,wide*(.45 if brush in ["spray","crayon"] else .18))
		var n:=int(_last.distance_to(p)/gap)
		for i in mini(n,400):dab(_last+(p-_last)*(i+1.)/n)
		if n>0:_last=p

func dab(p:Vector2)->void:
	_one(p)
	if mirror:_one(Vector2(area.x-p.x,p.y))
	_changed=true

func _one(p:Vector2)->void:
	var c:=ink
	if brush=="rainbow":
		_hue=fmod(_hue+.004,1.)
		c=Color.from_hsv(_hue,.55,1.)
	if brush=="eraser":c=Color("#fffdf6")
	var tip:=_tip(c)
	if under and brush=="eraser":
		image.blit_rect_mask(Image.create(tip.get_width(),tip.get_height(),false,Image.FORMAT_RGBA8),tip,Rect2i(Vector2i.ZERO,tip.get_size()),Vector2i(p)-tip.get_size()/2)
		return
	image.blend_rect(tip,Rect2i(Vector2i.ZERO,tip.get_size()),Vector2i(p)-tip.get_size()/2)

func _tip(c:Color)->Image:
	var kind:="round" if brush in ["brush","rainbow","eraser"] else brush
	var pick:=_pick if kind in ["stamp","sticker"] else (_rng.randi()%4 if kind in ["crayon","spray"] else 0)
	var key:="%s %s %d %d"%[kind,c.to_html(),wide,pick]
	if _tips.has(key):return _tips[key]
	if _tips.size()>400:_tips.clear()
	var s:=wide+2
	var out:Image
	if kind=="sticker":
		s=48+wide*2
		out=Board.picture(STICKERS[pick%STICKERS.size()]).get_image().duplicate()
		if out.is_compressed():out.decompress()
		out.convert(Image.FORMAT_RGBA8)
		out.resize(s,s,Image.INTERPOLATE_LANCZOS)
	elif kind=="stamp":
		s=24+wide*2
		out=Image.create(s,s,false,Image.FORMAT_RGBA8)
		var line:=Notes.outline(STAMPS[pick%STAMPS.size()],Vector2.ONE*s*.5,s-4.)
		for y in s:
			for x in s:
				var on:=0
				for k in [Vector2(.25,.25),Vector2(.75,.25),Vector2(.25,.75),Vector2(.75,.75)]:on+=int(Geometry2D.is_point_in_polygon(Vector2(x,y)+k,line))
				if on>0:out.set_pixel(x,y,Color(c,on*.25))
	else:
		out=Image.create(s,s,false,Image.FORMAT_RGBA8)
		for y in s:
			for x in s:
				var d:=Vector2(x+.5,y+.5).distance_to(Vector2.ONE*s*.5)
				var a:=clampf(wide*.5-d+.5,0.,1.)
				match kind:
					"crayon":a*=float(_rng.randf()<.42)
					"spray":a*=float(_rng.randf()<.07)*.8
					"water":a=smoothstep(wide*.5,0.,d)*.10
				if a>0.:out.set_pixel(x,y,Color(c,a))
	_tips[key]=out
	return out

## Fills one area of alike colour, row by row.
func fill(at:Vector2i)->void:
	var w:=area.x
	var h:=area.y
	var bytes:=image.get_data()
	var cells:=bytes.to_int32_array()
	var start:=at.y*w+at.x
	var r0:=bytes[start*4]
	var g0:=bytes[start*4+1]
	var b0:=bytes[start*4+2]
	var a0:=bytes[start*4+3]
	var paint:=PackedByteArray([ink.r8,ink.g8,ink.b8,255]).decode_s32(0)
	var seen:=PackedByteArray()
	seen.resize(w*h)
	var alike:=func(i:int)->bool:
		return seen[i]==0 and absi(bytes[i*4]-r0)+absi(bytes[i*4+1]-g0)+absi(bytes[i*4+2]-b0)+absi(bytes[i*4+3]-a0)<70
	var todo:=[start]
	while not todo.is_empty():
		var i:int=todo.pop_back()
		if not alike.call(i):continue
		var row:=i/w*w
		var a:=i
		while a>row and alike.call(a-1):a-=1
		var up:=false
		var below:=false
		while a<row+w and alike.call(a):
			seen[a]=1
			cells[a]=paint
			if row>0:
				var ok:bool=alike.call(a-w)
				if ok and not up:todo.append(a-w)
				up=ok
			if row<w*(h-1):
				var ok:bool=alike.call(a+w)
				if ok and not below:todo.append(a+w)
				below=ok
			a+=1
	image=Image.create_from_data(w,h,false,Image.FORMAT_RGBA8,cells.to_byte_array())
	_changed=true

func _process(_dt:float)->void:
	if _changed:
		_changed=false
		_texture.update(image)
