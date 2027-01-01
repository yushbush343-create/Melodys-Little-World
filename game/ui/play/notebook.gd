extends HBoxContainer
## A real notebook: type on the lines, or draw with pencil, pen and highlighter,
## rub out, stamp, and turn the page. Everything is kept in the play store.
const Store := preload("res://play/play_store.gd")
const PAGE := Vector2(460,330)
const PAPERS := ["Lines","Squares","Dots","Plain"]
const INKS := ["#47283c","#d6456b","#ef8a3c","#e3b32f","#4d9d68","#3f7fc4","#8a5fc0","#a9664a"]
const STAMPS := ["heart","star","flower","cloud","drop"]
const NIBS := {"pencil":2.4,"pen":4.,"marker":17.}
var sheet
var store
var page := 0
var tool := "pencil"
var ink := INKS[0]
var stamp := "heart"
var thick := 1.
var _writing: TextEdit
var _paper := Paper.new()
var _over := Paper.new()
var _holder := Control.new()
var _number := Label.new()
var _tools := {}
var _stroke: Array = []
var _undo: Array = []
var _turning := false
var _wrote := false

class Paper extends Control:
	var draw_it:Callable
	func _draw()->void:draw_it.call(self)

func _ready()->void:
	add_theme_constant_override("separation",8)
	size_flags_vertical=SIZE_EXPAND_FILL
	var left:=GridContainer.new()
	left.columns=2
	left.add_theme_constant_override("h_separation",5)
	left.add_theme_constant_override("v_separation",5)
	add_child(left)
	for t in [["type","Type"],["pencil","Pencil"],["pen","Pen"],["marker","Glow"],["eraser","Rub out"],["stamp","Stamp"]]:
		var b:Button=sheet.btn(t[1],_pick.bind(t[0]),false,74)
		b.toggle_mode=true
		_tools[t[0]]=b
		left.add_child(b)
	left.add_child(sheet.btn("Undo",undo,false,74))
	left.add_child(sheet.btn("Size",_size,false,74))
	for c in INKS:
		var b:Button=sheet.swatch(Color(c),func():
			ink=c
			if tool in ["type","eraser"]:_pick("pencil"))
		left.add_child(b)
	_holder.size_flags_horizontal=SIZE_EXPAND_FILL
	_holder.size_flags_vertical=SIZE_EXPAND_FILL
	_holder.custom_minimum_size=Vector2(240,160)
	add_child(_holder)
	_paper.draw_it=_draw_paper
	_paper.mouse_filter=MOUSE_FILTER_IGNORE
	_paper.size=PAGE
	_holder.add_child(_paper)
	_writing=TextEdit.new()
	_writing.position=Vector2(44,24)
	_writing.size=PAGE-Vector2(58,38)
	_writing.wrap_mode=TextEdit.LINE_WRAPPING_BOUNDARY
	_writing.context_menu_enabled=false
	_writing.add_theme_font_override("font",sheet.FONT)
	_writing.add_theme_font_size_override("font_size",16)
	_writing.add_theme_constant_override("line_spacing",2)
	for k in ["font_color","font_readonly_color"]:_writing.add_theme_color_override(k,Color(INKS[0]))
	_writing.add_theme_color_override("caret_color",Color("#d6456b"))
	for k in ["normal","focus","read_only"]:_writing.add_theme_stylebox_override(k,StyleBoxEmpty.new())
	_writing.text_changed.connect(_typed)
	_writing.accessibility_name="Notebook page"
	_paper.add_child(_writing)
	_over.draw_it=_draw_marks
	_over.size=PAGE
	_over.gui_input.connect(_scribble)
	_paper.add_child(_over)
	_holder.resized.connect(_fit)
	var right:=VBoxContainer.new()
	right.add_theme_constant_override("separation",5)
	add_child(right)
	_number.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	sheet.dress(_number,16)
	right.add_child(_number)
	right.add_child(sheet.btn("Next page",turn.bind(1),true,96))
	right.add_child(sheet.btn("Page back",turn.bind(-1),false,96))
	right.add_child(sheet.btn("Paper",func():
		_now().paper=(int(_now().paper)+1)%PAPERS.size()
		_mark(),false,96))
	right.add_child(sheet.btn("Clear page",_clear,false,96))
	right.add_child(sheet.btn("Hang page",_hang,false,96))
	_pick("pencil")
	_show()

func _now()->Dictionary:return store.pages[page]

func _mark()->void:
	store.pages_dirty=true
	_paper.queue_redraw()
	_over.queue_redraw()
	if not _wrote:
		_wrote=true
		sheet.play.earn(1,"write")

func _pick(t:String)->void:
	if t=="stamp" and tool=="stamp":
		stamp=STAMPS[(STAMPS.find(stamp)+1)%STAMPS.size()]
		sheet.toast("Stamp: "+stamp)
	tool=t
	for k in _tools:_tools[k].set_pressed_no_signal(k==t)
	_over.mouse_filter=MOUSE_FILTER_IGNORE if t=="type" else MOUSE_FILTER_STOP
	if t=="type":_writing.grab_focus()
	else:_writing.release_focus()

func _size()->void:
	thick={1.:1.8,1.8:3.,3.:.6,.6:1.}[thick]
	sheet.toast({1.:"Medium",1.8:"Thick",3.:"Very thick",.6:"Fine"}[thick])

func _typed()->void:
	if _writing.text.length()>4000:
		_writing.text=_writing.text.left(4000)
		_writing.set_caret_line(_writing.get_line_count()-1)
	_now().text=_writing.text
	_mark()

func _show()->void:
	_writing.text=_now().text
	_undo.clear()
	_number.text="%d / %d"%[page+1,Store.PAGES]
	_paper.queue_redraw()
	_over.queue_redraw()

func _fit()->void:
	var k:=minf(_holder.size.x/PAGE.x,_holder.size.y/PAGE.y)
	_paper.scale=Vector2.ONE*k
	_paper.position=(_holder.size-PAGE*k)*.5
	_paper.pivot_offset=Vector2.ZERO

# The keyboard covers the lower half of a phone: keep the caret above it.
func _process(_dt:float)->void:
	if not is_visible_in_tree() or not _writing.has_focus():return
	var tall:=PAGE.y-38.
	var keys:=DisplayServer.virtual_keyboard_get_height()
	if keys>0:
		var screen:=float(DisplayServer.window_get_size().y)
		var view:=get_viewport_rect().size.y
		var top:=_writing.global_position.y
		tall=clampf((view*(1.-keys/screen)-top)/_writing.get_global_transform().get_scale().y-6.,44.,tall)
	if absf(_writing.size.y-tall)>1.:
		_writing.size.y=tall
		_writing.adjust_viewport_to_caret()

func turn(by:int)->void:
	var to:=clampi(page+by,0,Store.PAGES-1)
	if to==page or _turning:
		if to==page:sheet.toast("That is the first page" if by<0 else "That is the last page")
		return
	_writing.release_focus()
	store.save()
	sheet.ring("select",1.2)
	if sheet.still():
		page=to
		_show()
		return
	_turning=true
	# The leaf folds over its spiral edge, then the next one lies down.
	var k:=_paper.scale.y
	var t:=create_tween()
	t.tween_method(func(v:float):
		_paper.scale=Vector2(k*maxf(.02,v),k)
		_paper.rotation=(1.-v)*-.05*by
		_paper.modulate=Color.WHITE.darkened((1.-v)*.25),1.,.02,.17).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func():
		page=to
		_show())
	t.tween_method(func(v:float):
		_paper.scale=Vector2(k*maxf(.02,v),k)
		_paper.rotation=(1.-v)*.05*by
		_paper.modulate=Color.WHITE.darkened((1.-v)*.25),.02,1.,.22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func():
		_turning=false
		_paper.rotation=0.
		_fit())

func undo()->void:
	if _undo.is_empty():return
	_now().marks=_undo.pop_back()
	_mark()

func _keep()->void:
	_undo.append(_now().marks.duplicate())
	if _undo.size()>30:_undo.pop_front()

func _clear()->void:
	if _now().marks.is_empty() and _now().text.is_empty():return
	sheet.ask("Clear this page? The words and drawings on it will be gone.","Clear page",func():
		_keep()
		_now().marks=[]
		_now().text=""
		_writing.text=""
		_mark())

func _scribble(e:InputEvent)->void:
	if _turning:return
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if e.pressed:
			_keep()
			if tool=="stamp":
				_now().marks.append([stamp,ink,snappedf(30.*thick,.1),snappedf(e.position.x,.1),snappedf(e.position.y,.1)])
				sheet.ring("place",1.2)
				_mark()
			elif tool=="eraser":_rub(e.position)
			else:_stroke=[tool,ink,snappedf(NIBS[tool]*thick,.1),snappedf(e.position.x,.1),snappedf(e.position.y,.1)]
		elif not _stroke.is_empty():
			_now().marks.append(_stroke)
			_stroke=[]
			_mark()
		_over.accept_event()
	elif e is InputEventMouseMotion and e.button_mask&MOUSE_BUTTON_MASK_LEFT:
		var p:Vector2=e.position.clamp(Vector2.ZERO,PAGE)
		if tool=="eraser":_rub(p)
		elif not _stroke.is_empty() and Vector2(_stroke[-2],_stroke[-1]).distance_to(p)>1.6 and _stroke.size()<4000:
			_stroke.append_array([snappedf(p.x,.1),snappedf(p.y,.1)])
			_over.queue_redraw()
		_over.accept_event()

## Rubs out only what the eraser touches: a line is cut in two, not deleted.
func _rub(at:Vector2)->void:
	var r:=9.*maxf(1.,thick)
	var out:=[]
	var hit:=false
	for m in _now().marks:
		if m[0] in STAMPS:
			if Vector2(m[3],m[4]).distance_to(at)<r+m[2]*.4:hit=true
			else:out.append(m)
			continue
		var part:Array=m.slice(0,3)
		for i in range(3,m.size(),2):
			var here:=Vector2(m[i],m[i+1])
			var before:=Vector2(m[i-2],m[i-1]) if i>3 else here
			if Geometry2D.get_closest_point_to_segment(at,before,here).distance_to(at)<r+m[2]*.4:
				hit=true
				if part.size()>5:out.append(part)
				part=m.slice(0,3)
			if here.distance_to(at)>=r+m[2]*.4:part.append_array([m[i],m[i+1]])
		if part.size()>=5:out.append(part)
	if hit:
		_now().marks=out
		_mark()

func _draw_paper(on:Control)->void:
	var card:=StyleBoxFlat.new()
	card.bg_color=Color("#fffdf6")
	card.set_corner_radius_all(10)
	card.shadow_color=Color(.28,.12,.2,.25)
	card.shadow_size=6
	on.draw_style_box(card,Rect2(Vector2.ZERO,PAGE))
	var rule:=Color("#bcd8ec")
	match PAPERS[int(_now().paper)%4]:
		"Lines":
			for i in 12:on.draw_line(Vector2(34,48+i*24),Vector2(PAGE.x-10,48+i*24),rule,1.2)
		"Squares":
			for i in 18:on.draw_line(Vector2(34+i*24,10),Vector2(34+i*24,PAGE.y-10),rule,1.)
			for i in 13:on.draw_line(Vector2(34,14+i*24),Vector2(PAGE.x-10,14+i*24),rule,1.)
		"Dots":
			for x in 18:
				for y in 13:on.draw_circle(Vector2(40+x*24,18+y*24),1.4,rule)
	on.draw_line(Vector2(34,8),Vector2(34,PAGE.y-8),Color("#f5b3c0"),1.6)
	for i in 11:
		on.draw_circle(Vector2(15,24+i*28),5,Color("#e5d3cb"))
		on.draw_arc(Vector2(6,24+i*28),10,-1.4,1.4,12,Color("#d8a95f"),3.,true)

func _draw_marks(on:Control)->void:
	for m in _now().marks:_draw_one(on,m)
	if not _stroke.is_empty():_draw_one(on,_stroke)

static func _draw_one(on:Control,m:Array)->void:
	var c:=Color(m[1])
	if m[0] in STAMPS:
		_draw_stamp(on,m[0],Vector2(m[3],m[4]),m[2],c)
		return
	if m[0]=="marker":c.a=.36
	elif m[0]=="pencil":c=Color(c.lightened(.16),.86)
	var line:=PackedVector2Array()
	for i in range(3,m.size(),2):line.append(Vector2(m[i],m[i+1]))
	if line.size()==1:on.draw_circle(line[0],m[2]*.6,c)
	else:
		on.draw_polyline(line,c,m[2],true)
		if m[0]!="marker":
			on.draw_circle(line[0],m[2]*.5,c)
			on.draw_circle(line[-1],m[2]*.5,c)

static func _draw_stamp(on:Control,kind:String,p:Vector2,s:float,c:Color)->void:
	on.draw_colored_polygon(outline(kind,p,s),c)

static func outline(kind:String,p:Vector2,s:float)->PackedVector2Array:
	var out:=PackedVector2Array()
	for i in 40:
		var a:=TAU*i/40.
		var q:=Vector2.ZERO
		match kind:
			"heart":q=Vector2(pow(sin(a),3.),-(.8125*cos(a)-.3125*cos(2*a)-.125*cos(3*a)-.0625*cos(4*a)))
			"star":q=Vector2(sin(a),-cos(a))*(.74+.26*cos(a*5.))
			"flower":q=Vector2(sin(a),-cos(a))*(.80+.20*cos(a*5.))
			"drop":q=Vector2(sin(a)*sin(a*.5)*.75,-cos(a))
			_:q=Vector2(sin(a),-cos(a)*.66)*(.88+.12*absf(cos(a*3.)))
		out.append(p+q*s*.5)
	return out

func _hang()->void:
	_writing.release_focus()
	var image:Image=await sheet.snapshot(_paper)
	if image==null:return
	image=image.get_region(Rect2i((image.get_width()-image.get_height()*4/3)/2,0,image.get_height()*4/3,image.get_height()))
	image.resize(640,480,Image.INTERPOLATE_LANCZOS)
	var name:String=store.keep_picture(image)
	if name.is_empty():sheet.toast("Could not save the page")
	else:
		sheet.play.hang(name)
		sheet.toast("The page is on the wall")
