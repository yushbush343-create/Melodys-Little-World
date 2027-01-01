extends Control
## A photo with its frame, colours, stickers and words. On the decorating page
## fingers move the stickers; composed once at full size it is the saved picture.
signal changed
const Data := preload("res://play/studio_data.gd")
const Board := preload("res://play/board.gd")
const LOOK := "shader_type canvas_item;uniform vec3 tint:source_color;uniform float much;uniform float sat;uniform float light;uniform float edge;void fragment(){vec3 c=texture(TEXTURE,UV).rgb*light;float g=dot(c,vec3(.3,.59,.11));c=mix(vec3(g),c,sat);c=mix(c,tint*(.35+.75*g),much);float d=smoothstep(.45,.95,length((UV-.5)*vec2(1.15,1.)*1.35));COLOR=vec4(c*(1.-edge*d),1.);}"
const FULL := Vector2i(1600,1200)
var shot:={}
var live:=false
var picked:=-1
var _pic:=TextureRect.new()
var _top:=Control.new()
var _down:=false
var _grip:=false
var _fingers:={}
var _two:=[]

func _init(shot_:Dictionary,photo:Texture2D,live_:=false)->void:
	shot=shot_
	live=live_
	clip_contents=true
	mouse_filter=MOUSE_FILTER_STOP if live else MOUSE_FILTER_IGNORE
	for c in [_pic,_top]:
		c.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		c.mouse_filter=MOUSE_FILTER_IGNORE
		add_child(c)
	_pic.texture=photo
	_pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	_pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_pic.material=ShaderMaterial.new()
	_pic.material.shader=Shader.new()
	_pic.material.shader.code=LOOK
	_top.draw.connect(_draw_top)
	again()

func again()->void:
	var l:Array=Data.LOOKS[shot.look]
	for v in [["tint",Color(l[1])],["much",l[2]],["sat",l[3]],["light",l[4]],["edge",l[5]]]:_pic.material.set_shader_parameter(v[0],v[1])
	_top.queue_redraw()

func _draw_top()->void:
	if shot.frame>=0:_top.draw_texture_rect(Board.picture("photo_%d"%shot.frame),Rect2(Vector2.ZERO,size),false)
	for i in shot.stickers.size():
		var s:Array=shot.stickers[i]
		var big:float=s[3]*size.y
		_top.draw_set_transform(Vector2(s[1],s[2])*size,s[4],Vector2(1. if s[0].begins_with("say:") else s[5],1)) # words never run backwards
		if s[0].begins_with("say:"):_ribbon(_top,s[0].substr(4),big)
		else:_top.draw_texture_rect(Board.picture("sticker_"+s[0]),Rect2(-Vector2.ONE*big*.5,Vector2.ONE*big),false)
	_top.draw_set_transform(Vector2.ZERO)
	if not shot.words.is_empty():_caption()
	if live and picked>=0 and picked<shot.stickers.size():
		var s:Array=shot.stickers[picked]
		var at:=Vector2(s[1],s[2])*size
		_top.draw_arc(at,s[3]*size.y*.56,0,TAU,48,Color("#fffdf8"),4,true)
		_top.draw_arc(at,s[3]*size.y*.56,0,TAU,48,Board.BERRY,2,true)
		_top.draw_circle(_knob(),11,Board.BERRY)
		_top.draw_circle(_knob(),8,Color("#fffdf8"))
		_top.draw_arc(_knob(),4.5,.4,5.4,16,Board.BERRY,2,true)

static func _ribbon(on:Control,words:String,big:float)->void:
	var font:=Board.TITLE
	var px:=maxi(8,int(big*.26))
	var wide:=font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	var r:=Rect2(-wide*.5-px*.7,-px*.85,wide+px*1.4,px*1.7)
	for side in [-1.,1.]:
		var x:float=r.end.x if side>0 else r.position.x
		on.draw_colored_polygon(PackedVector2Array([Vector2(x-side*px*.5,-px*.55),Vector2(x+side*px*1.05,-px*.4),Vector2(x+side*px*.6,px*.35),Vector2(x+side*px*1.05,px*1.1),Vector2(x-side*px*.5,px*1.05)]),Color("#F0809C"))
	var box:=StyleBoxFlat.new()
	box.bg_color=Color("#FFD9E2")
	box.border_color=Color("#fffdf8")
	box.set_border_width_all(maxi(1,int(px*.14)))
	box.set_corner_radius_all(int(px*.35))
	on.draw_style_box(box,r)
	on.draw_string(font,Vector2(-wide*.5,px*.36),words,HORIZONTAL_ALIGNMENT_LEFT,-1,px,Color("#943951"))

## Her own words under the picture, on the frame's lower edge.
func _caption()->void:
	var px:=int(size.y*.050)
	var font:=Board.TITLE
	while px>6 and font.get_string_size(shot.words,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>size.x*.74:px-=1
	var wide:=font.get_string_size(shot.words,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	var tall:bool=shot.frame in [0,23] # these two have a broad lower lip
	var at:=Vector2(size.x*.5-wide*.5,size.y*(.935 if tall else .945))
	if not tall:
		var box:=StyleBoxFlat.new()
		box.bg_color=Color("#fffdf8")
		box.set_corner_radius_all(int(px*.7))
		_top.draw_style_box(box,Rect2(at+Vector2(-px*.7,-px*1.02),Vector2(wide+px*1.4,px*1.42)))
	_top.draw_string(font,at,shot.words,HORIZONTAL_ALIGNMENT_LEFT,-1,px,Color("#943951"))

# --- fingers ---------------------------------------------------------------
func _knob()->Vector2:
	var s:Array=shot.stickers[picked]
	var p:Vector2=Vector2(s[1],s[2])*size+Vector2.from_angle(s[4]+.785)*s[3]*size.y*.56
	return p.clamp(Vector2(12,12),size-Vector2(12,12))

func _at(p:Vector2)->int:
	for i in range(shot.stickers.size()-1,-1,-1):
		var s:Array=shot.stickers[i]
		if p.distance_to(Vector2(s[1],s[2])*size)<maxf(18.,s[3]*size.y*.46):return i
	return -1

func _gui_input(e:InputEvent)->void:
	if not live:return
	accept_event()
	if e is InputEventScreenTouch:
		if e.pressed:_fingers[e.index]=e.position
		else:_fingers.erase(e.index)
		_two=[]
	elif e is InputEventScreenDrag and _fingers.has(e.index):
		_fingers[e.index]=e.position
		if _fingers.size()==2 and picked>=0:
			var v:Array=_fingers.values()
			var d:Vector2=v[1]-v[0]
			if not _two.is_empty() and d.length()>4.:resize(d.length()/_two[0],wrapf(d.angle()-_two[1],-PI,PI))
			_two=[maxf(4.,d.length()),d.angle()]
	elif e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if e.pressed and _fingers.size()<2:
			_down=true
			_grip=picked>=0 and picked<shot.stickers.size() and e.position.distance_to(_knob())<24.
			if not _grip:picked=_at(e.position)
			_top.queue_redraw()
			changed.emit()
		elif not e.pressed:
			_down=false
	elif e is InputEventMouseMotion and _down and picked>=0 and _fingers.size()<2:
		var s:Array=shot.stickers[picked]
		if _grip:
			var d:Vector2=e.position-Vector2(s[1],s[2])*size
			s[3]=clampf(d.length()/.56/size.y,.06,.9)
			s[4]=wrapf(d.angle()-.785,-PI,PI)
		else:
			s[1]=clampf(s[1]+e.relative.x/size.x,0.,1.)
			s[2]=clampf(s[2]+e.relative.y/size.y,0.,1.)
		_top.queue_redraw()

func resize(k:float,by:=0.)->void:
	if picked<0:return
	var s:Array=shot.stickers[picked]
	s[3]=clampf(s[3]*k,.06,.9)
	s[4]=wrapf(s[4]+by,-PI,PI)
	_top.queue_redraw()

## The finished picture at full size.
static func compose(host:Node,shot_:Dictionary,photo:Image)->Image:
	if DisplayServer.get_name()=="headless":return photo.duplicate()
	var view:=SubViewport.new()
	view.size=FULL
	view.disable_3d=true
	var me:Control=(load("res://ui/play/photo_view.gd") as GDScript).new(shot_,ImageTexture.create_from_image(photo))
	view.add_child(me)
	host.add_child(view)
	me.position=Vector2.ZERO
	me.size=Vector2(FULL)
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	for i in 2:await RenderingServer.frame_post_draw
	var out:=view.get_texture().get_image()
	view.queue_free()
	return out
