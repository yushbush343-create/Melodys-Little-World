extends Control
## A little playing field. Everything is drawn on a 600x290 sheet that is
## fitted to whatever room the panel has, so touch spots never move apart.
signal finished(stars:int,points:int)
const Things := preload("res://play/things.gd")
const SHEET := Vector2(600,290)
const FONT := preload("res://ui/type/Nunito_700Bold.ttf")
const TITLE := preload("res://ui/type/Fraunces_700Bold.ttf")
const PAPER := Color("#fff6e8")
const PINK := Color("#f5c6cf")
const BLOOM := Color("#ffe4df")
const INK := Color("#47283c")
const MUTED := Color("#705161")
const BERRY := Color("#943951")
const MINT := Color("#bfe3cf")
const SKY := Color("#cfe6f5")
const BUTTER := Color("#ffe9a8")
const LILAC := Color("#dccff2")
const SWEETS := ["strawberry_milk","shortcake","cupcake","donut","macarons","ice_cream","onigiri","pudding","mochi","jelly","croissant","melon_soda"]

var rng := RandomNumberGenerator.new()
var points := 0
var clock := 0.
var over := false
var still := false # reduced motion
var hint := ""
var hint_y := 264.
var sound:=Callable() # kind, pitch
var _pops:Array=[]
static var _pictures:={}

static func picture(name:String)->Texture2D:
	if not _pictures.has(name):_pictures[name]=load(Things.DIR+name+".res")
	return _pictures[name]

static func dish(id:String)->Texture2D:return picture("dish_"+id)

func _init()->void:
	rng.randomize()
	mouse_filter=MOUSE_FILTER_STOP
	clip_contents=true
	size_flags_horizontal=SIZE_EXPAND_FILL
	size_flags_vertical=SIZE_EXPAND_FILL
	custom_minimum_size=Vector2(300,150)

func _ready()->void:begin()

# What each game fills in.
func begin()->void:pass
func tick(_dt:float)->void:pass
func press(_p:Vector2)->void:pass
func drag(_p:Vector2,_by:Vector2)->void:pass
func release(_p:Vector2)->void:pass
func paint()->void:pass

func fit()->Transform2D:
	var k:=minf(size.x/SHEET.x,size.y/SHEET.y)
	return Transform2D(0,Vector2.ONE*k,0,(size-SHEET*k)*.5)

func _process(delta:float)->void:step(minf(delta,.1))

func step(dt:float)->void:
	if not over:
		clock+=dt
		tick(dt)
	for pop in _pops:pop[3]-=dt
	_pops=_pops.filter(func(pop):return pop[3]>0.)
	queue_redraw()

func _gui_input(event:InputEvent)->void:
	if not (event is InputEventMouseButton or event is InputEventMouseMotion):return
	accept_event()
	var back:=fit().affine_inverse()
	var p:Vector2=back*event.position
	if event is InputEventMouseButton:
		if event.button_index!=MOUSE_BUTTON_LEFT or over:return
		if event.pressed:press(p)
		else:release(p)
	elif event.button_mask&MOUSE_BUTTON_MASK_LEFT and not over:drag(p,back.basis_xform(event.relative))

func done(stars:int)->void:
	if over:return
	over=true
	finished.emit(clampi(stars,1,3),points)

func mix_up(list:Array)->void:
	for i in range(list.size()-1,0,-1):
		var j:=rng.randi()%(i+1)
		var keep=list[i]
		list[i]=list[j]
		list[j]=keep

func ring_out(kind:String,pitch:=1.)->void:
	if sound.is_valid():sound.call(kind,pitch)

## A word that floats up and fades where something just happened.
func pop(text:String,at:Vector2,color:=BERRY)->void:_pops.append([text,at,color,.9])

func _draw()->void:
	draw_set_transform_matrix(fit())
	paint()
	for p in _pops:word(p[0],p[1]-Vector2(0,0 if still else (.9-p[3])*34.),20,Color(p[2],minf(1.,p[3]*2.)))

# --- crayons ---------------------------------------------------------------
func box(r:Rect2,color:Color,radius:=14.,edge:=Color.TRANSPARENT,line:=2.)->void:
	var style:=StyleBoxFlat.new()
	style.bg_color=color
	style.set_corner_radius_all(int(radius))
	if edge.a>0.:
		style.border_color=edge
		style.set_border_width_all(int(line))
	draw_style_box(style,r)

func dot(p:Vector2,r:float,color:Color)->void:draw_circle(p,r,color,true,-1.,true)

func word(text:String,p:Vector2,size_:=16,color:=INK,font:Font=FONT)->void:
	draw_string(font,p+Vector2(-300,size_*.35),text,HORIZONTAL_ALIGNMENT_CENTER,600,size_,color)

func pic(texture:Texture2D,p:Vector2,s:float,turn:=0.,tint:=Color.WHITE)->void:
	var at:=fit()*Transform2D(turn,p)
	draw_set_transform_matrix(at)
	draw_texture_rect(texture,Rect2(Vector2.ONE*-s*.5,Vector2.ONE*s),false,tint)
	draw_set_transform_matrix(fit())

func shape(kind:String,p:Vector2,s:float,color:Color,turn:=0.)->void:
	var line:=PackedVector2Array()
	for i in 40:
		var a:=TAU*i/40.
		var q:=Vector2.ZERO
		match kind:
			"heart":q=Vector2(pow(sin(a),3.),-(.8125*cos(a)-.3125*cos(2*a)-.125*cos(3*a)-.0625*cos(4*a)))
			"star":q=Vector2(sin(a),-cos(a))*(.74+.26*cos(a*5.))
			"flower":q=Vector2(sin(a),-cos(a))*(.80+.20*cos(a*5.))
			"drop":q=Vector2(sin(a)*sin(a*.5)*.75,-cos(a))
			"cloud":q=Vector2(sin(a),-cos(a)*.66)*(.88+.12*absf(cos(a*3.)))
		line.append(p+q.rotated(turn)*s*.5)
	draw_colored_polygon(line,color)
	line.append(line[0])
	draw_polyline(line,color,1.,true)

func bar(r:Rect2,amount:float,color:Color)->void:
	box(r,Color(INK,.10),r.size.y*.5)
	if amount>.02:box(Rect2(r.position,Vector2(maxf(r.size.y,r.size.x*clampf(amount,0.,1.)),r.size.y)),color,r.size.y*.5)

func left(seconds:float)->void:bar(Rect2(200,8,200,10),1.-clock/seconds,Color("#f28ba6"))
