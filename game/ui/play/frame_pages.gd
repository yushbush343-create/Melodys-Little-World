extends RefCounted
## Picture frames: put in a photo, a drawing or a gallery picture, then change
## everything about the frame around it. The wall changes along with the page.
const Frames := preload("res://play/frame_data.gd")
const Frame := preload("res://play/frame.gd")
const Craft := preload("res://play/craft_data.gd")
const PhotoIn := preload("res://play/photo_in.gd")
const TABS := {"design":"Design","shape":"Shape","colour":"Colors","picture":"Picture","extras":"Extras","wall":"Wall"}
const PARTS := ["Frame","Details","Accents"]
static var part:=0 # which of the three colours the palette paints
var s # the sheet
var at:=-1
var _shown:Frame
var _stage:Node3D

func _init(sheet)->void:s=sheet

func show(page:String,arg:String)->void:
	match page:
		"frames":_all()
		"framing":_edit(arg)
		"framepick":_pick(int(arg))

func _hung()->Array:return s.play.world().hung

func _all()->void:
	var big:=Vector2(150,128)
	var cards:=[s.tile(s.art("icon_view"),"A photo from my phone",photo.bind(-1),"",false,big),
		s.tile(s.art("icon_paint"),"Draw a picture",s.open.bind("paint"),"",false,big),s.tile(s.art("icon_photo"),"From the gallery",s.open.bind("framepick:-1"),"",false,big)]
	var here:int=s.play.room_index()
	for i in _hung().size():
		var h:Dictionary=_hung()[i]
		if h.room==here and h.item.is_empty():cards.append(s.tile(s.play.store.picture(h.file,true),"Change this one",s.open.bind("framing:%d"%i),Frames.STYLES[h.look.style][0] if h.has("look") else "",false,big))
	s._fill("Picture frames","Your photos and drawings, framed",s.grid(cards))

func _pick(index:int)->void:
	var cards:=[]
	for f in s.play.store.gallery().slice(0,60):cards.append(s.tile(s.play.store.picture(f,true),"",put.bind(f,index),"",false,Vector2(150,128)))
	if cards.is_empty():cards.append(s.text("The gallery is empty. Draw something, or take a photo of Melody first.",16))
	s._fill("Pick a picture","Tap one to frame it",s.grid(cards))

# --- pictures in ---------------------------------------------------------------------
func photo(index:int)->void:
	if not s._hubs._picker():return
	DisplayServer.file_dialog_show("Pick a photo","","",false,DisplayServer.FILE_DIALOG_MODE_OPEN_FILE,PackedStringArray(["*.jpg,*.jpeg,*.png,*.webp;Photos;image/jpeg,image/png,image/webp"]),func(ok:bool,paths:PackedStringArray,_filter:int):
		if ok and not paths.is_empty():take_in.call_deferred(FileAccess.get_file_as_bytes(paths[0]),index))

func take_in(bytes:PackedByteArray,index:int)->bool:
	var got:Dictionary=PhotoIn.read(bytes)
	if got.image==null:
		s.toast(got.why)
		return false
	var file:String=s.play.store.keep_picture(got.image,true)
	if file.is_empty():
		s.toast("Could not save. Is the phone full?")
		return false
	return put(file,index)

## Into this frame, or a new one on the first clear stretch of wall.
func put(file:String,index:int)->bool:
	if index>=0 and index<_hung().size():
		_hung()[index].file=file
		if _hung()[index].has("look"):_hung()[index].look.merge({"zoom":1.,"x":.5,"y":.5,"turn":0},true)
		s.play.reframed(index)
	else:
		var size_:Vector2=s.play.store.picture(file).get_size()
		var shape:="wide" if size_.x>size_.y*1.15 else ("tall" if size_.y>size_.x*1.15 else "square")
		if not s.play.hang(file,"",Frames.fresh(Frames.STYLES.keys().pick_random(),shape)):
			s.toast("Every wall is full. It is safe in the gallery")
			return false
		index=_hung().size()-1
	s._back=["hub","frames"] as Array
	s._show_page("framing:%d"%index)
	return true

# --- the workbench -----------------------------------------------------------------------
func look()->Dictionary:return _hung()[at].look

func _edit(arg:String)->void:
	at=int(arg.get_slice("-",0))
	var tab:String=arg.get_slice("-",1) if "-" in arg else "design"
	if at<0 or at>=_hung().size() or not _hung()[at].item.is_empty():return _all()
	var art:Texture2D=s.play._art_of(_hung()[at].file)
	if art==null:return _all()
	if not _hung()[at].has("look"):
		_hung()[at].look=Frames.fresh()
		s.play.reframed(at)
	var tabs:Control=s.line(TABS.keys().map(func(t):return s.btn(TABS[t],s._show_page.bind("framing:%d-%s"%[at,t]),t==tab,58)))
	var side:Control=s.column([tabs,s.grid([_wide(call("_"+tab))])])
	side.size_flags_stretch_ratio=1.35
	var h:=HBoxContainer.new()
	h.add_theme_constant_override("separation",12)
	h.add_child(_preview())
	side.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	h.add_child(side)
	s._fill("Picture frame",Frames.STYLES[look().style][0],h)

func _wide(c:Control)->Control:
	c.custom_minimum_size.x=330
	c.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	return c

func _preview()->Control:
	var box:=SubViewportContainer.new()
	box.stretch=true
	box.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	box.size_flags_vertical=Control.SIZE_EXPAND_FILL
	box.custom_minimum_size=Vector2(200,180)
	box.tooltip_text="Drag to move the picture"
	var view:=SubViewport.new()
	view.own_world_3d=true
	view.transparent_bg=true
	view.msaa_3d=Viewport.MSAA_4X
	box.add_child(view)
	var air:=WorldEnvironment.new()
	air.environment=Environment.new()
	air.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	air.environment.ambient_light_color=Color("#fff4ee")
	air.environment.ambient_light_energy=.62
	view.add_child(air)
	var sun:=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-38,-32,0)
	sun.light_energy=.7
	view.add_child(sun)
	var cam:=Camera3D.new()
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.position.z=3.
	view.add_child(cam)
	var fit:=func():cam.size=maxf(1.22,1.28*box.size.y/maxf(1.,box.size.x))
	box.resized.connect(fit)
	fit.call()
	_stage=Node3D.new()
	view.add_child(_stage)
	_redraw()
	box.gui_input.connect(func(e:InputEvent):
		if e is InputEventMouseMotion and e.button_mask&MOUSE_BUTTON_MASK_LEFT:
			box.accept_event()
			slide(-e.relative*cam.size/maxf(1.,box.size.y))
		elif e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and not e.pressed:s.play.reframed(at))
	return box

func _redraw()->void:
	for c in _stage.get_children():c.queue_free()
	var flat:=look().duplicate()
	flat.size="medium" # the preview always fills its space
	_shown=Frame.new(flat,s.play._art_of(_hung()[at].file),s.still())
	_stage.add_child(_shown)

## Moves the picture behind its frame; by is in frame sizes, right and down.
func slide(by:Vector2)->void:
	var l:=look()
	var photo_:Vector2=s.play._art_of(_hung()[at].file).get_size()
	var see:=Frames.window(l,photo_)
	var hole:=Vector2(Frames.SHAPES[l.shape][1],Frames.SHAPES[l.shape][2])
	for k in 2:
		var spare:=1.-see.size[k]
		if spare>.001:l["xy"[k]]=clampf(l["xy"[k]]+by[k]/hole[k]*see.size[k]/spare,0.,1.)
	_shown.crop(l)
	s.play.store.dirty=true

func _change(field:String,value:Variant)->void:
	look()[field]=value
	s.ring("select")
	s.play.reframed(at)
	s._show_page(s.page)

func _row(rows:Dictionary,field:String,wide:=84)->Control:
	return s.line(rows.keys().map(func(k):return s.btn(rows[k][0],_change.bind(field,k),look()[field]==k,wide)))
func _part(title:String,what:Control)->Control:return s.column([s.text(title,15,s.JAM),what],4)

# --- tabs ---------------------------------------------------------------------------------
func _design()->Control:
	return s.line(Frames.STYLES.keys().map(func(k):return s.tile(s.art("frame_"+k+"_wide"),Frames.STYLES[k][0],func():
		look().c=Frames.STYLES[k][1].duplicate()
		_change("style",k),"on" if look().style==k else "")))

func _shape()->Control:
	return s.column([_part("Shape",_row(Frames.SHAPES,"shape")),_part("Size",_row(Frames.SIZES,"size")),_part("Hang it",_row(Frames.TILTS,"tilt"))],12)

func _colour()->Control:
	var palette:=[]
	for hex in Craft.PALETTE:palette.append(s.swatch(Color(hex),_paint.bind(hex)))
	return s.column([s.line(range(3).map(func(i):return s.btn(PARTS[i],func():
			part=i
			s._show_page(s.page),i==part,92))),
		s.line(range(3).map(func(i):return s.swatch(Color(look().c[i]),func():
			part=i
			s._show_page(s.page),44 if i==part else 30))),s.line(palette),
		s.line([s.btn("Surprise me",func():_change("c",range(3).map(func(_i):return Craft.PALETTE.pick_random()))),s.btn("Its own colors",func():_change("c",Frames.STYLES[look().style][1].duplicate()),false,130)])],12)

func _paint(hex:String)->void:
	var c:Array=look().c.duplicate()
	c[part]=hex
	_change("c",c)

func _picture()->Control:
	var zoom:=func(by:float):_change("zoom",clampf(look().zoom*by,1.,Frames.ZOOM))
	return s.column([_part("Drag the picture to move it",s.line([s.btn("Closer",zoom.bind(1.2),false,84),s.btn("Further",zoom.bind(1./1.2),false,84),s.btn("Turn",func():_change("turn",(int(look().turn)+1)%4),false,74),
			s.btn("Middle",func():
				look().merge({"zoom":1.,"x":.5,"y":.5},true)
				_change("turn",0),false,84)])),
		_part("Draw",s.line([s.btn("Draw on this picture",s.open.bind("paint:%d-over"%at),true,180),s.btn("Draw a new one",s.open.bind("paint:%d-new"%at),false,140)])),
		_part("Change the picture",s.line([s.btn("A photo from my phone",photo.bind(at),true,190),s.btn("From the gallery",s.open.bind("framepick:%d"%at),false,140)]))],12)

func _extras()->Control:
	var words:=LineEdit.new()
	words.text=look().words
	words.placeholder_text="Write a little name"
	words.max_length=Frames.WORDS
	words.custom_minimum_size=Vector2(200,42)
	words.accessibility_name="Name plate"
	words.add_theme_font_override("font",s.FONT)
	words.add_theme_font_size_override("font_size",16)
	words.add_theme_color_override("font_color",s.INK)
	words.add_theme_color_override("font_placeholder_color",s.MUTED)
	words.add_theme_stylebox_override("normal",s._style(Color("#fffdf8"),s.THREAD,2,14,8))
	var keep:=func():_change("words",words.text.strip_edges())
	words.text_submitted.connect(func(_w):keep.call())
	return s.column([_part("Name plate",s.line([words,s.btn("Put it on",keep,true,90)])),
		_part("Fairy lights",s.line([s.btn("On",_change.bind("lights",true),look().lights),s.btn("Off",_change.bind("lights",false),not look().lights)]))],14)

func _wall()->Control:
	var step:=func(by:Vector2,swap:=false):
		s.play.nudge(at,by,swap)
		s.ring("select")
	return s.column([_part("Move it on the wall",s.column([s.line([s.btn("Up",step.bind(Vector2(0,.1)),false,84)]),s.line([s.btn("Left",step.bind(Vector2(-.15,0)),false,84),s.btn("Right",step.bind(Vector2(.15,0)),false,84)]),s.line([s.btn("Down",step.bind(Vector2(0,-.1)),false,84)])],5)),
		s.line([s.btn("The other wall",step.bind(Vector2.ZERO,true),false,130),s.btn("See the room",s.close,true,120)]),
		s.line([s.btn("Take it down",func():s.ask("Take this frame down? The picture stays in the gallery.","Take it down",func():
			s.play.take_down(at)
			s._back=["hub"] as Array
			s._show_page("frames")),false,130)])],12)
