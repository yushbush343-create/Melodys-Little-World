extends "res://play/board.gd"
## Work done by hand in the room itself: a real table with real tools, a tub
## of live fish, or the furniture that needs a scrub. Fingers move the things,
## the camera leans in and Melody helps from the other side. Metres, with the
## table top (or the water) at y=0 and the camera on +Z.
const Works := preload("res://play/works.gd")
const Props := preload("res://scene/atelier_props.gd")
const STEP_NAMES := {"chop":"Chop","mix":"Mix","pour":"Pour","heat":"Cook","roll":"Roll the dough","top":"Decorate"}

static func step_for(id:String)->Control:
	return {"chop":Chop,"mix":Mix,"pour":Pour,"heat":Heat,"roll":Roll,"top":Top}[id].new()

var play:Node3D
var stage:Node3D
var cam:Camera3D
var tint:=Color("#f28ba6")
var dish_id:="cupcake"
var needs:Array=[]
# 0..1 for every try; the average becomes the stars.
var marks:Array=[]
var plane:=0.
var loose:Array=[] # pieces the next round does not need
var _size:={}
var _hidden:Array=[]
var _last:=Vector3.ZERO
var _down:=false
var _lean:=1.

# What each job fills in.
func start()->void:pass
func work(_dt:float)->void:pass
func touch(_p:Vector3)->void:pass
func slide(_p:Vector3,_by:Vector3)->void:pass
func let_go(_p:Vector3)->void:pass
func meter()->float:return -1.

func begin()->void:
	if play==null:return
	stage=Node3D.new()
	play.add_child(stage)
	cam=Camera3D.new()
	cam.near=.04
	cam.fov=46.
	play.add_child(cam)
	set_up()
	start()
	for m in stage.find_children("*","MeshInstance3D",true,false):m.layers=1
	cam.make_current()

## The little table, put down where she stands. Whatever would block the view
## is out of sight until the job is done.
func set_up()->void:
	var up:=table_height()
	var foot:Rect2=play.main.placement.footprint
	var me:Vector3=play.hero().position
	var at:=Vector2(clampf(me.x,foot.position.x+minf(1.,foot.size.x*.5),foot.end.x-minf(1.,foot.size.x*.5)),clampf(me.z+.6,foot.position.y+minf(1.3,foot.size.y*.5),foot.end.y-minf(1.35,foot.size.y*.5)))
	stage.position=Vector3(at.x,play.main.room.FLOOR_Y+up,at.y)+play.main.room.global_position
	clear_view(Rect2(at-Vector2(1.15,.75),Vector2(2.3,2.9)))
	furnish(up)
	play.main.room.perch(stage.global_position+Vector3(0,-up,-back()),0.,"work")
	look(Vector3(0,.92,1.24),Vector3(0,.21,-.10))

func table_height()->float:return .34*1.3
func back()->float:return .80
func furnish(up:float)->void:
	var t:=prop("tool_table",Vector3(0,-up,0),1.3)
	t.name="Table"
	shape3(disc_mesh(),Color("#c26f86"),Vector3(0,.001,.03),Vector3(1.02,.004,.86))
	shape3(disc_mesh(),Color("#d98a9c"),Vector3(0,.003,.03),Vector3(.97,.004,.81))
	for i in 24:
		var a:=TAU*i/24.
		shape3(ball_mesh(),Color("#fff3ee"),Vector3(sin(a)*.497,.004,.03+cos(a)*.418),Vector3(.020,.010,.020))

func clear_view(r:Rect2)->void:
	var o:Vector3=play.main.room.global_position
	for row in play.rows():
		var node:Node3D=play.node_of(row.id)
		var def:Dictionary=play.Catalog.get_def(row.catalog)
		if not is_instance_valid(node) or not node.visible or def.height<.05 and def.get("mount","")!="table":continue
		var half:float=maxf(def.size.x,def.size.y)*float(row.scale)*.42
		var p:=Vector2(node.global_position.x-o.x,node.global_position.z-o.z)
		if r.grow(half).has_point(p):_hide(node)
	for n in play.decor.get_children()+play.toys.bodies:
		if n.visible and r.has_point(Vector2(n.global_position.x-o.x,n.global_position.z-o.z)):_hide(n)

func _hide(n:Node3D)->void:
	n.visible=false
	_hidden.append(n)

func look(from:Vector3,at:Vector3)->void:
	cam.global_position=stage.global_position+from
	cam.look_at(stage.global_position+at)

func prop(name_:String,at:=Vector3.ZERO,s:=1.,turn:=Vector3.ZERO)->Node3D:
	var n:Node3D=play.piece(name_)
	stage.add_child(n)
	n.position=at
	n.scale=Vector3.ONE*s
	n.rotation_degrees=turn
	return n

func shape3(mesh:Mesh,color:Color,at:Vector3,s:=Vector3.ONE,glow:=false)->MeshInstance3D:
	var n:=MeshInstance3D.new()
	n.mesh=mesh
	var m:=StandardMaterial3D.new()
	m.albedo_color=color
	m.roughness=.55
	if color.a<1.:m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	if glow:
		m.emission_enabled=true
		m.emission=color
		m.emission_energy_multiplier=.7
	n.material_override=m
	stage.add_child(n)
	n.position=at
	n.scale=s
	return n

static func ball_mesh()->SphereMesh:
	var b:=SphereMesh.new()
	b.radius=.5
	b.height=1.
	return b

static func disc_mesh()->CylinderMesh:
	var c:=CylinderMesh.new()
	c.top_radius=.5
	c.bottom_radius=.5
	c.height=1.
	return c

func liquid(at:Vector3,wide:float,color:Color)->ShaderMaterial:
	var m:ShaderMaterial=play.works._stuff(Works.WATER,{"tint":color,"busy":.2})
	var n:=MeshInstance3D.new()
	n.mesh=play.works._quad(Vector2(wide,wide),true)
	n.material_override=m
	stage.add_child(n)
	n.position=at
	return m

func hop(n:Node3D,to:Vector3,high:float,time:float,then:=Callable())->void:
	var from:=n.position
	var t:=n.create_tween()
	t.tween_method(func(k:float):n.position=from.lerp(to,k)+Vector3(0,sin(PI*k)*high,0),0.,1.,time)
	if then.is_valid():t.tween_callback(then)

# --- eyes and fingers ------------------------------------------------------
func _ray(where:Vector2)->Array:
	# The 3D picture may be drawn at another size than the interface.
	var p:=get_global_transform_with_canvas()*where
	return [cam.project_ray_origin(p),cam.project_ray_normal(p)]

func point(where:Vector2)->Vector3:
	var ray:=_ray(where)
	var hit=Plane(Vector3.UP,stage.global_position.y+plane).intersects_ray(ray[0],ray[1])
	return stage.to_local(hit) if hit!=null else _last

func _gui_input(event:InputEvent)->void:
	if not (event is InputEventMouseButton or event is InputEventMouseMotion) or cam==null:return
	accept_event()
	if over:return
	if event is InputEventMouseButton:
		if event.button_index!=MOUSE_BUTTON_LEFT:return
		var p:=point(event.position)
		if event.pressed:
			_down=true
			_last=p
			feel(event.position)
			touch(p)
		elif _down:
			_down=false
			let_go(p)
	elif _down and event.button_mask&MOUSE_BUTTON_MASK_LEFT:
		var p:=point(event.position)
		feel(event.position)
		slide(p,p-_last)
		_last=p

func feel(_where:Vector2)->void:pass

func screen(world:Vector3)->Vector2:
	return fit().affine_inverse()*(get_global_transform_with_canvas().affine_inverse()*cam.unproject_position(world))

func mark(good:float,at:Vector3)->void:
	marks.append(good)
	if cam:pop("Perfect!" if good>.85 else ("Nice!" if good>.5 else "Oops"),screen(stage.global_position+at),BERRY if good>.5 else MUTED)
	ring_out("place" if good>.5 else "select",.9+good*.3)
	if play and good>.85:play.burst(stage.global_position+at,"star",7)

func quality()->float:return marks.reduce(func(a,b):return a+b,0.)/maxf(1.,marks.size())
func finish_up()->void:
	points=int(quality()*100.)
	if play:play.main.room.perch(play.hero().global_position,0.,"boing" if not still else "work")
	done(3 if quality()>.8 else (2 if quality()>.45 else 1))

func tick(dt:float)->void:
	if cam and not still:
		# The camera settles in with a little ease and then breathes.
		_lean=lerpf(_lean,0.,1.-exp(-dt*3.5))
		cam.fov=46.+_lean*16.+sin(clock*.7)*.25
	work(dt)

func paint()->void:
	if meter()>=0.:bar(Rect2(200,14,200,11),meter(),Color("#f28ba6"))
	var wide:=FONT.get_string_size(hint,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+34.
	box(Rect2(300-wide*.5,hint_y-14,wide,28),Color(PAPER,.94),14,PINK,2)
	word(hint,Vector2(300,hint_y),15,INK)

func _exit_tree()->void:
	for n in _hidden:
		if is_instance_valid(n):n.visible=true
	_hidden.clear()
	if play==null or cam==null:return
	if is_instance_valid(stage):stage.queue_free()
	if is_instance_valid(cam):cam.queue_free()
	cam=null
	if play.is_inside_tree():
		play.main.room.unperch()
		play.main.rig.make_current()

# --- small helpers ---------------------------------------------------------
## A baked piece that is `size` across at its longest, standing on the table.
func put(name_:String,at:Vector3,size:float,turn_:=0.,stay:=false)->Node3D:
	var n:=prop(name_,at,1.,Vector3(0,turn_,0))
	if not _size.has(name_):
		var b:=AABB()
		var back_:=n.global_transform.affine_inverse()
		for m:MeshInstance3D in n.find_children("*","MeshInstance3D",true,false):
			var one:AABB=back_*m.global_transform*m.get_aabb()
			b=one if b.size==Vector3.ZERO else b.merge(one)
		_size[name_]=maxf(.001,b.get_longest_axis_size())
	n.scale=Vector3.ONE*size/_size[name_]
	n.set_meta("full",n.scale)
	_near_layer(n)
	if not stay:loose.append(n)
	return n

## A plain shape inside a holder, so it can wobble as one thing.
func bit(on:Node3D,mesh:Mesh,color:Color,at:Vector3,s:Vector3,glow:=false)->MeshInstance3D:
	var n:=shape3(mesh,color,at,s,glow)
	stage.remove_child(n)
	on.add_child(n)
	n.layers=1
	return n

func holder(at:Vector3,stay:=false)->Node3D:
	var n:=Node3D.new()
	stage.add_child(n)
	n.position=at
	if not stay:loose.append(n)
	return n

func token(kind:String,color:Color,at:Vector3,size:float,flat:=true,stay:=false)->Node3D:
	var n:=Props.sprite(kind,color,size)
	stage.add_child(n)
	n.position=at
	if flat:n.rotation.x=-PI*.42
	_near_layer(n)
	if not stay:loose.append(n)
	return n

func cloth(hex:String)->void:
	shape3(disc_mesh(),Color(hex),Vector3(0,.0045,.03),Vector3(.955,.004,.80))

func nearest(list:Array,p:Vector3,reach:float,where:=func(e):return e.node.position)->int:
	var best:=-1
	for i in list.size():
		var q:Vector3=where.call(list[i])
		var d:=Vector2(q.x-p.x,q.z-p.z).length()
		if d<reach:
			reach=d
			best=i
	return best

func puff(kind:String,at:Vector3,n:=8)->void:play.burst(stage.global_position+at,kind,n)
func squash(n:Node3D,by:float)->void:
	var s:Vector3=n.get_meta("full",Vector3.ONE)
	n.scale=Vector3(s.x*(1.+by*.5),s.y*(1.-by),s.z*(1.+by*.5))
func note(half_steps:int)->void:play.main.sound.note(pow(2.,half_steps/12.))
func fair(good:float,all:float)->float:return clampf(good/maxf(1.,all),0.,1.)

func _near_layer(n:Node)->void:
	for m in n.find_children("*","MeshInstance3D",true,false):m.layers=1
	if n is MeshInstance3D:n.layers=1

# --- cooking ---------------------------------------------------------------
class Chop extends "res://play/hands.gd":
	const CUTS := 5
	var knife:Node3D
	var parts:Array=[]
	var open:Array=[]
	var guides:Array=[]
	var swing:=0.
	var at:=.0
	func start()->void:
		hint="Slide the knife to a white line, then let go"
		prop("tool_board",Vector3(0,.02,.03),1.55)
		knife=prop("tool_knife",Vector3(-.28,.12,.06),1.25)
		for i in CUTS+1:
			var c:=shape3(disc_mesh(),tint.lerp(Color("#ffe6cf"),.12 if i%2 else 0.),Vector3((i-2.5)*.082,.115,.03),Vector3(.13,.080,.13))
			c.rotation.z=PI*.5
			var face_:=shape3(disc_mesh(),tint.lightened(.55),Vector3.ZERO,Vector3(.84,1.03,.84))
			stage.remove_child(face_)
			c.add_child(face_)
			parts.append(c)
		for i in CUTS:guides.append(shape3(disc_mesh(),Color("#fffaf0"),Vector3((i-2)*.082,.115,.03),Vector3(.137,.005,.137),true))
		for g in guides:g.rotation.z=PI*.5
		for i in mini(2,needs.size()):
			if Things.CROPS.has(needs[i]):prop("crop_"+needs[i],Vector3(.36-.72*i,.0,-.24),1.3)
	func place(x:float)->void:at=clampf(x,-.27,.27)
	func touch(p:Vector3)->void:place(p.x)
	func slide(p:Vector3,_by:Vector3)->void:place(p.x)
	func let_go(_p:Vector3)->void:
		if swing>0.:return
		swing=1.
		var best:=-1
		for i in CUTS:
			if i not in open and (best<0 or absf((i-2)*.082-at)<absf((best-2)*.082-at)):best=i
		open.append(best)
		if best<guides.size():guides[best].hide()
		mark(clampf(1.25-absf((best-2)*.082-at)*26.,0.,1.),Vector3(at,.25,.05))
		if play:play.burst(stage.global_position+Vector3(at,.14,.05),"crumb",6)
		if open.size()>=CUTS:finish_up()
	func work(dt:float)->void:
		swing=maxf(0.,swing-dt*3.5)
		if knife==null:return
		var dip:=sin(PI*swing)
		knife.position=knife.position.lerp(Vector3(at,.215-.165*dip,.06),minf(1.,dt*(26. if swing>0. else 14.)))
		knife.rotation=Vector3(-.25*(1.-dip),0,0)
		for i in parts.size():
			var gap:=0.
			for c in open:gap+=.011 if i>c else -.011
			parts[i].position.x=lerpf(parts[i].position.x,(i-2.5)*.082+gap,minf(1.,dt*9.))
			if over:parts[i].rotation.y=lerpf(parts[i].rotation.y,sin(i*2.)*.5,minf(1.,dt*6.))
	func meter()->float:return float(open.size())/CUTS

class Mix extends "res://play/hands.gd":
	const TURNS := 7.
	var soup:ShaderMaterial
	var spoon:Node3D
	var food:Array=[]
	var hold:Node3D
	var turned:=0.
	var last:=INF
	func start()->void:
		hint="Drop everything into the bowl"
		prop("tool_bowl",Vector3(0,0,.05),1.45)
		soup=liquid(Vector3(0,.130,.05),.36,Color(tint,.96))
		spoon=prop("tool_spoon",Vector3(.38,.03,.10),1.3,Vector3(-80,0,40))
		var names:Array=needs.filter(func(n):return Things.CROPS.has(n)).map(func(n):return "crop_"+n)
		for extra in ["egg","flour","butter"]:
			if names.size()<3:names.append(extra)
		for i in names.size():
			var n:Node3D
			var spot:Vector3=[Vector3(-.36,.0,.16),Vector3(.33,.0,-.20),Vector3(-.30,.0,-.22)][i%3]
			match names[i]:
				"egg":n=shape3(ball_mesh(),Color("#ffeedd"),spot,Vector3(.085,.11,.085))
				"flour":n=shape3(ball_mesh(),Color("#ffffff"),spot,Vector3(.13,.10,.13))
				"butter":n=shape3(BoxMesh.new(),Color("#ffe27a"),spot,Vector3(.13,.06,.08))
				_:n=prop(names[i],spot,1.35)
			if n is MeshInstance3D:n.position.y=n.scale.y*.5
			food.append(n)
	func touch(p:Vector3)->void:
		if food.is_empty():return
		for n in food:
			if hold==null or Vector2(n.position.x-p.x,n.position.z-p.z).length()<Vector2(hold.position.x-p.x,hold.position.z-p.z).length():hold=n
		if Vector2(hold.position.x-p.x,hold.position.z-p.z).length()>.19:hold=null
		else:ring_out("select",1.3)
	func slide(p:Vector3,_by:Vector3)->void:
		if hold:
			hold.position=Vector3(p.x,.24,p.z-.05)
			return
		if food.is_empty():stir(p-Vector3(0,0,.05))
	func stir(to:Vector3)->void:
		var flat:=Vector2(to.x,to.z)
		if flat.length()<.025:return
		if last!=INF:
			var d:=angle_difference(last,flat.angle())
			if absf(d)<1.:
				turned+=absf(d)
				if fmod(turned,TAU)<absf(d):
					ring_out("select",.8+turned*.02)
					if play:play.burst(stage.global_position+Vector3(0,.2,.05),"bubble",4)
		last=flat.angle()
		if spoon:spoon.position=Vector3(0,.10,.05)+Vector3(cos(last),0,sin(last))*minf(.12,flat.length())
		if turned>=TAU*TURNS:
			marks=[clampf(1.35-clock/34.,.3,1.)]
			finish_up()
	func let_go(p:Vector3)->void:
		last=INF
		if hold==null:return
		var n:=hold
		hold=null
		if Vector2(p.x,p.z-.05).length()<.27:drop_in(n)
		else:hop(n,Vector3(clampf(p.x,-.42,.42),n.scale.y*.5 if n is MeshInstance3D else 0.,clampf(p.z,-.3,.3)),.04,.2)
	func drop_in(n:Node3D)->void:
		food.erase(n)
		ring_out("place",1.2)
		hop(n,Vector3(0,.02,.05),.10,.32,func():
			if play:play.burst(stage.global_position+Vector3(0,.18,.05),"drop",9)
			n.queue_free())
		if food.is_empty():hint="Now stir in circles"
	func work(dt:float)->void:
		if soup:soup.set_shader_parameter("swirl",minf(1.,turned/14.) if not still else 0.)
		if spoon and food.is_empty():
			spoon.rotation=spoon.rotation.lerp(Vector3(.10,0,-.22),minf(1.,dt*8.))
			if turned==0.:spoon.position=spoon.position.lerp(Vector3(.06,.10,.05),minf(1.,dt*6.))
	func meter()->float:return turned/(TAU*TURNS)

class Pour extends "res://play/hands.gd":
	const TALL := .20
	var level:=0.
	var line_:=.7
	var holding:=false
	var glass:=0
	var fills:Array=[]
	var rings:Array=[]
	var jug:Node3D
	var stream:Node3D
	func start()->void:
		hint="Hold to pour. Let go at the hearts"
		line_=rng.randf_range(.55,.88)
		for i in 3:
			prop("tool_glass",Vector3((i-1)*.25,0,.10),1.25)
			var f:=shape3(disc_mesh(),Color(tint,1.),Vector3((i-1)*.25,.02,.10),Vector3(.112,.001,.112))
			f.hide()
			fills.append(f)
		for i in 7:
			var h:=Props.sprite("heart",BERRY,.024)
			stage.add_child(h)
			rings.append(h)
		jug=prop("tool_jug",Vector3(-.10,.30,.08),1.15)
		stream=shape3(disc_mesh(),Color(tint,.95),Vector3.ZERO,Vector3(.014,.1,.014))
		stream.hide()
	func touch(_p:Vector3)->void:holding=true
	func let_go(_p:Vector3)->void:
		if not holding:return
		holding=false
		if level<.12 or glass>2:return
		mark(clampf(1.2-absf(level-line_)*7.,0.,1.),Vector3((glass-1)*.25,.36,.10))
		glass+=1
		level=0.
		line_=rng.randf_range(.5,.9)
		if glass>=3:finish_up()
	func work(dt:float)->void:
		if holding:
			level+=dt*(.30+.12*glass)
			if level>=1.05:let_go(Vector3.ZERO)
		if jug==null:return
		var g:=mini(2,glass)
		var x:=(g-1)*.25
		var tip:=1. if holding else 0.
		jug.position=jug.position.lerp(Vector3(x+.13-.02*tip,.30+.03*tip,.10),minf(1.,dt*9.))
		jug.rotation.z=lerpf(jug.rotation.z,1.15*tip,minf(1.,dt*9.))
		if glass<3:
			fills[glass].visible=level>.01
			fills[glass].scale.y=maxf(.001,level*TALL)
			fills[glass].position.y=.016+level*TALL*.5
		for i in 7:
			var a:=PI*(i/6.-.5)
			rings[i].visible=glass<3
			rings[i].position=Vector3(x+sin(a)*.078,.016+line_*TALL,.10+cos(a)*.078)
			rings[i].rotation.y=a
		stream.visible=holding and jug.rotation.z>.7
		var top:=jug.position.y+.02
		var low:=.016+level*TALL
		stream.scale.y=maxf(.01,top-low)
		stream.position=Vector3(x-.004,(top+low)*.5,.10)
	func meter()->float:return (glass+minf(1.,level))/3.

class Heat extends "res://play/hands.gd":
	const BEADS := 22
	var heat:=0.
	var tray:=0
	var pace:=.34
	var food:Node3D
	var pan:Node3D
	var beads:Array=[]
	var toss:=0.
	func start()->void:
		hint="Tap to toss it when the glow reaches gold"
		prop("tool_stove",Vector3(0,0,.05),1.35)
		pan=prop("tool_pan",Vector3(0,.092,.05),1.35,Vector3(0,-28,0))
		food=prop("dish_"+dish_id,Vector3(0,.108,.05),1.35)
		for i in 5:
			var f:MeshInstance3D=MeshInstance3D.new()
			f.mesh=play.works._quad(Vector2(.07,.075))
			f.material_override=play.works._stuff(Works.FLAME,{"seed":float(i)})
			stage.add_child(f)
			f.position=Vector3((i-2)*.055,.085,.05+.13-absf(i-2)*.02)
		for i in BEADS:
			var a:=PI*(1.15-1.30*i/(BEADS-1.))
			beads.append(shape3(ball_mesh(),Color("#ead9cf"),Vector3(cos(a)*.40,.03,.12-sin(a)*.34),Vector3.ONE*.036,true))
	func touch(_p:Vector3)->void:
		if heat<.08 or toss>0.:return
		mark(clampf(1.35-absf(heat-.72)*8.,0.,1.),Vector3(0,.42,.05))
		if play:play.burst(stage.global_position+Vector3(0,.25,.05),"steam",8)
		heat=0.
		pace+=.12
		tray+=1
		toss=1.
		if tray>=3:finish_up()
	func work(dt:float)->void:
		if toss<=0.:heat+=dt*pace
		if heat>1.:touch(Vector3.ZERO)
		toss=maxf(0.,toss-dt*1.6)
		if food==null:return
		food.position.y=.108+sin(PI*toss)*.28
		food.rotation=Vector3(0,toss*TAU,0)+Vector3(sin(clock*13.)*.02,0,0)*(0. if still else 1.)
		pan.rotation.x=-sin(PI*clampf(toss*2.-1.,0.,1.))*.25
		for i in BEADS:
			var k:=i/(BEADS-1.)
			var gold:=k>=.60 and k<=.84
			var c:=Color("#ffc93c") if gold else (Color("#f28ba6") if k<.60 else Color("#b9544a"))
			var lit:=k<=heat
			var m:StandardMaterial3D=beads[i].material_override
			m.albedo_color=c if lit else c.lerp(Color("#fff6e8"),.68 if not gold else .35)
			m.emission=c if lit else Color.BLACK
			beads[i].scale=Vector3.ONE*(.046 if lit else .034)
	func meter()->float:return tray/3.

class Roll extends "res://play/hands.gd":
	var wide:=0.
	var way:=0
	var turns:=0
	var pin:Node3D
	var dough:MeshInstance3D
	var eyes:Node3D
	func start()->void:
		hint="Push the rolling pin side to side"
		var c:=tint.lerp(Color("#e9b96e"),.80)
		dough=shape3(ball_mesh(),c,Vector3(0,.07,.05),Vector3(.20,.14,.20))
		eyes=Node3D.new()
		stage.add_child(eyes)
		for k in [-1.,1.]:
			for spec in [[INK,Vector3(k*.022,0,0),Vector3(.012,.006,.017)],[Color("#f7a5ae"),Vector3(k*.042,-.001,.016),Vector3(.022,.005,.014)]]:
				var e:=shape3(ball_mesh(),spec[0],spec[1],spec[2])
				stage.remove_child(e)
				eyes.add_child(e)
		for i in 14:
			var a:=i*2.4
			shape3(ball_mesh(),Color("#fffdf8"),Vector3(sin(a)*(.18+.02*i),.001,cos(a)*(.12+.012*i)),Vector3(.05,.004,.04))
		pin=Node3D.new() # turns about its middle, not its underside
		stage.add_child(pin)
		pin.rotation.y=PI*.5
		var wood:=prop("tool_pin",Vector3(0,-.0405,0),1.35)
		wood.reparent(pin,false)
	func slide(p:Vector3,by:Vector3)->void:
		var x:=clampf(p.x,-.30,.30)
		if pin:
			pin.position.x=x
			pin.rotate_object_local(Vector3.RIGHT,-by.x*18.)
		wide=minf(1.,wide+absf(by.x)/4.4)
		var side:=1 if x>.18 else (-1 if x<-.18 else 0)
		if side!=0 and side!=way:
			way=side
			turns+=1
			ring_out("select",.9+wide*.4)
		if wide>=1. and turns>=5:
			marks=[clampf(1.3-clock/28.,.35,1.)]
			finish_up()
	func work(dt:float)->void:
		if dough==null:return
		var want:=Vector3(lerpf(.20,.52,wide),lerpf(.14,.030,wide),lerpf(.20,.40,wide))
		dough.scale=dough.scale.lerp(want,minf(1.,dt*8.))
		dough.position.y=dough.scale.y*.5
		eyes.position=Vector3(0,dough.scale.y*.93,.07)
		if pin:pin.position.y=lerpf(pin.position.y,dough.scale.y*.8+.03,minf(1.,dt*8.))
	func meter()->float:return wide

class Top extends "res://play/hands.gd":
	const COUNT := 8
	var spots:Array=[]
	var glow:MeshInstance3D
	var solid:Array=[]
	var laid:=0
	func start()->void:
		hint="Tap the glowing spot before it fades"
		prop("tool_tray",Vector3(0,.004,.05),1.35)
		var d:=prop("dish_"+dish_id,Vector3(0,.018,.05),2.3)
		solid=d.find_children("*","MeshInstance3D",true,false)
		look(Vector3(0,.86,.88),Vector3(0,.15,.0))
		for i in COUNT:
			var out:=Vector2.from_angle(i*2.4)*(.022+i*.010)
			spots.append([Vector3(out.x,0,out.y+.05),0.])
			spots[i][0].y=height(spots[i][0])
		glow=shape3(ball_mesh(),Color("#ffd45e"),Vector3.ZERO,Vector3.ONE*.05,true)
	func height(at:Vector3)->float:
		var hit:=play_cast(solid,stage.global_position+Vector3(at.x,.8,at.z),Vector3.DOWN) if play else {}
		return maxf(.02,hit.position.y-stage.global_position.y) if not hit.is_empty() else .03
	func lay(good:float)->void:
		if laid>=COUNT:return
		var at:Vector3=spots[laid][0]
		if play:
			var kind:int=rng.randi()%3
			var t:=Props.sprite(["heart","star","heart"][kind],[Color("#f36f8e"),Color("#ffd45e"),Color("#a48ad0")][kind],.042)
			stage.add_child(t)
			t.position=at+Vector3(0,.5,0)
			t.rotation=Vector3(-1.1,rng.randf_range(-.5,.5),0)
			var fall:=t.create_tween()
			fall.tween_property(t,"position",at+Vector3(0,.006,0),.42).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		laid+=1
		mark(good,at+Vector3(0,.12,0))
		if laid>=COUNT:finish_up()
	func touch(p:Vector3)->void:
		if laid>=COUNT:return
		var at:Vector3=spots[laid][0]
		if cam==null or screen(stage.global_position+at).distance_to(get_board())<46.:lay(clampf(1.4-spots[laid][1]*.45,.35,1.))
	var _where:=Vector2.ZERO
	func feel(where:Vector2)->void:_where=where
	func get_board()->Vector2:return fit().affine_inverse()*_where
	func work(dt:float)->void:
		if laid>=COUNT:
			if glow:glow.hide()
			return
		spots[laid][1]+=dt
		var fade:float=1.-spots[laid][1]/2.8
		if glow:
			glow.position=spots[laid][0]
			glow.scale=Vector3.ONE*(.030+.045*maxf(0.,fade))*(1. if still else 1.+.12*sin(clock*8.))
		if fade<=0.:lay(.1)
	func meter()->float:return float(laid)/COUNT

## Nearest hit of a ray on real mesh surfaces: position and normal in the world.
func play_cast(meshes:Array,origin:Vector3,direction:Vector3)->Dictionary:
	var best:={}
	for m:MeshInstance3D in meshes:
		if not is_instance_valid(m) or m.mesh==null:continue
		if not play._shapes.has(m.mesh):play._shapes[m.mesh]=m.mesh.generate_triangle_mesh()
		if play._shapes[m.mesh]==null:continue
		var to:=m.global_transform.affine_inverse()
		var hit:Dictionary=play._shapes[m.mesh].intersect_ray(to*origin,(to.basis*direction).normalized())
		if hit.is_empty():continue
		var at:Vector3=m.global_transform*hit.position
		if best.is_empty() or at.distance_to(origin)<best.position.distance_to(origin):best={"position":at,"normal":(m.global_transform.basis.inverse().transposed()*hit.normal).normalized()}
	return best

# --- scrubbing the furniture itself ----------------------------------------
class Clean extends "res://play/hands.gd":
	const LOOKS := {"dishes":["Dishes","#8d6a4d"],"shelf":["Shelf","#a9a3ad"],"mirror":["Glass","#9fb3bd"],"tub":["Tub","#b7a58f"],"rug":["Rug","#9c8268"],"fence":["Fence","#94a874"],"hedge":["Hedge","#7d5a3e"]}
	const SPOTS := 16
	# Brought to the table when the room has none of its own.
	const SAMPLE := {"shelf":"home_thread_organizer_0","mirror":"home_vanity_mirror_0","tub":"home_soaking_tub_0","rug":"home_welcome_mat_0","fence":"home_picket_fence_0","hedge":"home_flower_hedge_0"}
	var kind:="dishes"
	var item:="" # the furniture this was opened from
	var solid:Array=[]
	var dirt:Array=[]
	var sponge:Node3D
	var total:=0.
	var _where:=Vector2.ZERO
	var _then:=Vector2.ZERO
	func set_up()->void:
		if item.is_empty() or not is_instance_valid(play.node_of(item)) or kind=="dishes":
			super.set_up()
			if kind!="dishes":
				var thing:Node3D=play.Catalog.create(SAMPLE[kind])
				var def_:Dictionary=play.Catalog.get_def(SAMPLE[kind])
				stage.add_child(thing)
				thing.scale=Vector3.ONE*minf(.62/maxf(def_.size.x,.01),.50/maxf(def_.height,.01))
				if kind=="rug": # hung up, the way one beats the dust out
					thing.scale=Vector3.ONE*.56/maxf(def_.size.x,def_.size.y)
					thing.rotation_degrees.x=62.
					thing.position.y=.24
				solid=thing.find_children("*","MeshInstance3D",true,false)
				return
			for i in 3:
				var t:=prop("tool_tray",Vector3((i-1)*.36,.02+.05*(i%2),.04+.05*absf(i-1)),.85,Vector3(16,0,0))
				solid.append_array(t.find_children("*","MeshInstance3D",true,false))
			return
		var node:Node3D=play.node_of(item)
		var row:Dictionary=play.row_of(item)
		var def:Dictionary=play.Catalog.get_def(row.catalog)
		var s:=float(row.scale)
		var middle:=node.global_position+Vector3(0,def.height*s*.5,0)
		solid=node.find_children("*","MeshInstance3D",true,false)
		stage.global_position=middle
		var foot:Rect2=play.main.placement.footprint.grow(.25)
		var o:Vector3=play.main.room.global_position
		var far:float=maxf(def.height,maxf(def.size.x,def.size.y))*s*1.15+.45
		var way:=node.global_basis.z.normalized()
		var from:=middle+way*far
		if not foot.has_point(Vector2(from.x-o.x,from.z-o.z)):
			var inside:=Vector3(foot.get_center().x+o.x-middle.x,0,foot.get_center().y+o.z-middle.z)
			if inside.length()>.2:way=inside.normalized()
			from=middle+way*far
		from.y+=far*(.30 if def.height*s>.5 else .95)
		from.y=minf(from.y,o.y+2.5)
		cam.global_position=from
		cam.look_at(middle)
		var a:=Vector2(middle.x-o.x,middle.z-o.z)
		var b:=Vector2(from.x-o.x,from.z-o.z)
		for k in 7:clear_view(Rect2(a.lerp(b,.32+k*.12)-Vector2(.35,.35),Vector2(.7,.7)))
		node.visible=true
		_hidden.erase(node)
		# She helps from the side, out of the picture's middle.
		var side:=way.cross(Vector3.UP)*(maxf(def.size.x,def.size.y)*s*.5+.34)+way*.12
		var spot:=Vector3(middle.x,o.y+play.main.room.FLOOR_Y,middle.z)+side
		if not foot.grow(-.45).has_point(Vector2(spot.x-o.x,spot.z-o.z)):spot=Vector3(middle.x,o.y+play.main.room.FLOOR_Y,middle.z)-side+way*.24
		play.main.room.perch(spot,atan2(middle.x-spot.x,middle.z-spot.z)+.5*signf(side.x),"work")
	func start()->void:
		hint="Rub every spot until it shines"
		if play==null:
			for i in SPOTS:dirt.append([null,Vector2(rng.randf_range(80,520),rng.randf_range(66,250)),1.])
			total=dirt.size()
			return
		var seen:=get_viewport().get_visible_rect().size
		for tries in 400:
			if dirt.size()>=SPOTS:break
			var p:=Vector2(rng.randf_range(.18,.82)*seen.x,rng.randf_range(.12,.84)*seen.y)
			var hit:=play_cast(solid,cam.project_ray_origin(p),cam.project_ray_normal(p))
			if hit.is_empty():continue
			# A spot needs shape all around it, or it would hang past an edge.
			var far:=cam.global_position.distance_to(hit.position)
			var big:=far*rng.randf_range(.045,.075)*(1. if tries<250 else .5)
			var px:=big*.5*seen.y/(2.*tan(deg_to_rad(cam.fov)*.5)*far)
			if [Vector2(px,0),Vector2(-px,0),Vector2(0,px),Vector2(0,-px)].any(func(o):
				var near:=play_cast(solid,cam.project_ray_origin(p+o),cam.project_ray_normal(p+o))
				return near.is_empty() or near.position.distance_to(hit.position)>big*1.1):continue
			var n:=shape3(ball_mesh(),Color(Color(LOOKS[kind][1]).lerp(Color("#6d5145"),rng.randf()*.4),.80),Vector3.ZERO)
			n.global_position=hit.position+hit.normal*.004
			var other:=Vector3.UP if absf(hit.normal.y)<.9 else Vector3.RIGHT
			n.look_at(n.global_position+hit.normal,other)
			n.scale=Vector3(big,big*rng.randf_range(.7,1.),.010)
			n.set_meta("s",n.scale)
			dirt.append([n,hit.position,1.])
		total=maxf(1.,dirt.size())
		sponge=prop("tool_sponge",Vector3(0,.3,.3))
		sponge.scale=Vector3.ONE*clampf(cam.global_position.distance_to(stage.global_position)*.75,.8,2.)
	func feel(where:Vector2)->void:
		_where=where
	func touch(_p:Vector3)->void:
		_then=_where
		rub(.3)
	func slide(_p:Vector3,_by:Vector3)->void:
		rub(minf(1.,_where.distance_to(_then)/get_viewport_rect().size.y*9.))
		_then=_where
	func rub(hard:float)->void:
		if cam==null:return
		var ray:=_ray(_where)
		var seen:=get_global_transform_with_canvas()*_where
		var reach:=get_viewport_rect().size.y*.075
		var hit:=play_cast(solid,ray[0],ray[1])
		# Thin legs are easy to miss: a spot next to the finger counts as touched.
		if hit.is_empty():
			for d in dirt:
				if d[2]>0. and cam.unproject_position(d[1]).distance_to(seen)<reach:hit={"position":d[1],"normal":-ray[1]}
			if hit.is_empty():return
		var up:Vector3=hit.normal
		sponge.global_position=hit.position+up*.012
		var s:=sponge.scale
		sponge.global_basis=Basis(Quaternion(Vector3.UP,up)).scaled(s)
		for d in dirt:
			if d[2]>0. and cam.unproject_position(d[1]).distance_to(seen)<reach:
				d[2]-=hard*.24
				if d[2]<=0.:
					d[0].hide()
					ring_out("select",1.+rng.randf()*.4)
					play.burst(d[1],"sparkle",6)
				else:
					d[0].scale=d[0].get_meta("s")*Vector3(.55+.45*d[2],.55+.45*d[2],1.)
					d[0].material_override.albedo_color.a=.25+.55*d[2]
		if rng.randf()<hard*.25:play.burst(hit.position,"bubble",3)
		check()
	func check()->void:
		if dirt.all(func(d):return d[2]<=0.):
			marks=[clampf(1.45-clock/45.,.3,1.)]
			if play:play.burst(stage.global_position,"sparkle",26)
			finish_up()
	func work(_dt:float)->void:
		if play and total<=1. and dirt.is_empty():check()
	func meter()->float:return 1.-dirt.reduce(func(a,d):return a+maxf(0.,d[2]),0.)/maxf(1.,total)

# --- a tub of live fish ----------------------------------------------------
class Pond extends "res://play/hands.gd":
	signal caught(id:String)
	signal found(id:String)
	const Brew := preload("res://play/brew_data.gd")
	const WIDE := .58
	# idle, wait, bite, reel, got, lost
	var state:="idle"
	var since:=0.
	var nibble:=2.
	var fish:="" # "*key" and the like is treasure
	var where:="pond"
	var bait:="bread"
	var long_:=0 # centimetres
	var near:=0. # 0 far out, 1 at the rim
	var strain:=0.
	var tug:=false
	var held:=false
	var night:=false
	var float_at:=Vector3(0,0,-.1)
	var bobber:Node3D
	var rod:Node3D
	var line_:MeshInstance3D
	var thread:=ImmediateMesh.new()
	var swimmers:Array=[]
	var prize:Node3D
	var water:ShaderMaterial
	func table_height()->float:return .19
	func back()->float:return 1.0
	func furnish(up:float)->void:
		prop("tool_tub",Vector3(0,-up,0),1.30)
	func start()->void:
		hint="Tap the water to cast"
		water=liquid(Vector3(0,-.015,0),1.22,Color(Color(Brew.WATERS[where][2]),.66) if not night else Color(Color(Brew.WATERS[where][2]).lerp(Color(.26,.34,.62),.6),.72))
		var bed:=shape3(disc_mesh(),Color(Brew.WATERS[where][3]).lerp(Color("#3c4d7a"),.7 if night else 0.),Vector3(0,-.145,0),Vector3(1.16,.01,1.16))
		bed.name="Bed"
		for i in 5:
			var a:=i*1.31+.5
			if where!="pond":
				var bits:Array={"sea":["shell","starfish"],"brook":["leaf","sprout"],"candy":["lollipop","candy"],"moon":["lotus","star"],"sky":["cloud","rainbow"]}[where]
				prop("tool_charm_"+bits[i%2],Vector3(sin(a)*.50,-.012,cos(a)*.50),.9)
				continue
			var pad_:=shape3(disc_mesh(),Color("#7fbf86"),Vector3(sin(a)*.47,-.006,cos(a)*.47),Vector3(.15,.006,.15))
			if i%2==0:
				var f:=Props.sprite("star",Color("#f9a9bc"),.075)
				f.position=pad_.position+Vector3(0,.02,0)
				f.rotation.x=-1.2
				stage.add_child(f)
		bobber=prop("tool_bobber",Vector3(0,0,-.1),1.5)
		bobber.hide()
		rod=prop("tool_rod",Vector3(.15,.20,-.86),1.25)
		line_=MeshInstance3D.new()
		line_.mesh=thread
		line_.material_override=StandardMaterial3D.new()
		line_.material_override.albedo_color=Color.WHITE
		line_.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		stage.add_child(line_)
		for i in 5:
			var here:=Things.FISH.keys().filter(func(f):return Things.water(f)==where)
			var id:String=here[(i*5+int(rng.randi()%16))%here.size()]
			var f:=prop("fish_"+id,Vector3.ZERO)
			f.scale=Vector3.ONE*.95
			swimmers.append([f,rng.randf()*TAU,rng.randf_range(.16,.42),rng.randf_range(.35,.7)*(1. if i%2 else -1.)])
		look(Vector3(0,1.22,1.52),Vector3(0,.16,-.22))
	func go(next:String)->void:
		state=next
		since=0.
		hint={"idle":"Tap the water to cast","wait":"Shh. Wait until the float goes under","bite":"Now! Tap!","reel":"Hold to pull. Let go while it tugs","got":"Tap to fish again","lost":"It got away. Tap to try again"}[next]
	func pick()->String:
		if rng.randf()<(.40 if bait=="magnet" else .07):return "*"+Brew.TREASURES.keys()[rng.randi()%Brew.TREASURES.size()]
		var bag:=[]
		for id in Things.FISH:
			if Things.water(id)!=where:continue
			for i in ([0,12,7,3,1] if bait!="honey" else [0,5,7,7,4])[Things.FISH[id][4]]*(3 if night and id=="moon_koi" else 1):bag.append(id)
		return bag[rng.randi()%bag.size()]
	func rare()->int:return 1 if fish.begins_with("*") else Things.FISH[fish][4]
	func about()->Array: # [name, line]
		if fish.begins_with("*"):return Brew.TREASURES[fish.substr(1)]
		return ["%s, %d cm"%[Things.FISH[fish][0],long_],Things.FISH[fish][5]]
	func touch(p:Vector3)->void:
		match state:
			"idle","got","lost":
				if since<.25:return
				if is_instance_valid(prize):prize.queue_free()
				var flat:=Vector2(p.x,p.z).limit_length(WIDE*.72)
				float_at=Vector3(flat.x,0,flat.y)
				if bobber:
					bobber.show()
					bobber.position=rod_tip()
					hop(bobber,float_at,.35,.45,func():
						if play:play.burst(stage.global_position+float_at,"drop",9))
				nibble=rng.randf_range(1.6,4.2)
				go("wait")
				ring_out("select",.8)
			"wait":
				if cam:pop("Too soon",screen(stage.global_position+float_at),MUTED)
				go("idle")
			"bite":
				fish=pick()
				long_=int([8,12,20,34,58][rare()]*rng.randf_range(.7,1.3)*(1.35 if bait=="disco" else 1.))
				near=.12
				strain=.15
				go("reel")
				ring_out("place",1.2)
		held=true
	func let_go(_p:Vector3)->void:held=false
	func work(dt:float)->void:
		since+=dt
		match state:
			"wait":
				if since>nibble:
					go("bite")
					ring_out("place",1.5)
					if play:play.burst(stage.global_position+float_at,"drop",14)
			"bite":
				if since>1.35:go("lost")
			"reel":
				var hard:=minf(4.,rare()+.5*(Brew.WATERS[where][4]-1))
				tug=fmod(since*(.55+.08*hard)+.25*hard,1.)>.68-.04*hard
				if held:
					near+=dt*(.05 if tug else .36)
					strain+=dt*((.85+.12*hard) if tug else .10)
				else:
					near-=dt*(.07+.015*hard)*(1.8 if tug else 1.)
					strain-=dt*.75
				near=maxf(0.,near)
				strain=clampf(strain,0.,1.)
				hint="Hold to pull. Let go while it tugs" if not tug else "It tugs! Let go!"
				if strain>=1.:go("lost")
				elif near>=1.:
					go("got")
					points+=1
					if fish.begins_with("*"):found.emit(fish.substr(1))
					else:caught.emit(fish)
					ring_out("pet",1.)
					if play:land()
		if cam:show_it(dt)
	func land()->void:
		prize=prop("tool_charm_"+Brew.TREASURES[fish.substr(1)][3],float_at,3.) if fish.begins_with("*") else prop("fish_"+fish,float_at,1.6*clampf(.8+long_/120.,.85,1.35))
		for m in prize.find_children("*","MeshInstance3D",true,false):m.layers=1
		play.burst(stage.global_position+float_at,"drop",26)
		hop(prize,Vector3(0,.44,.12),.45,.7,func():
			if play:
				play.burst(stage.global_position+Vector3(0,.5,.12),"star",16))
		play.main.room.perch(play.hero().global_position,0.,"boing" if not still else "work")
		get_tree().create_timer(1.8).timeout.connect(func():
			if is_instance_valid(self) and is_inside_tree() and cam:play.main.room.perch(play.hero().global_position,0.,"work"))
	func rod_tip()->Vector3:return rod.transform*Vector3(0,.68,.34)
	func show_it(dt:float)->void:
		var swims:=0. if still else 1.
		for s in swimmers:
			s[1]+=dt*s[3]*swims
			var goal:=Vector3(sin(s[1])*s[2],-.085,cos(s[1])*s[2]*.9)
			s[0].position=goal
			s[0].rotation.y=s[1]+(PI*.5 if s[3]>0 else -PI*.5)+s[0].get_meta("turn",0.)+sin(clock*7.+s[2]*9.)*.14*swims
		bobber.visible=state in ["wait","bite","reel"]
		var out:=float_at
		if state=="reel":
			out=float_at.lerp(Vector3(.05,0,-.50),near)
			out.x+=sin(since*(9. if tug else 3.))*.05*swims
		if since>.46 or state!="wait":bobber.position=out+Vector3(0,(sin(clock*3.)*.006*swims) if state=="wait" else -.035+sin(clock*30.)*.010*swims,0)
		rod.rotation.x=lerpf(rod.rotation.x,.28-.85*(near if state=="reel" else 0.)-(.18*strain if state=="reel" else 0.),minf(1.,dt*7.))
		thread.clear_surfaces()
		if bobber.visible:
			var a:=rod_tip()
			var b:=bobber.position+Vector3(0,.08,0)
			var sag:=.16*(1.-strain) if state=="reel" else .16
			thread.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
			for i in 15:
				var k:=i/14.
				var q:=a.lerp(b,k)-Vector3(0,sin(PI*k)*sag,0)
				thread.surface_add_vertex(q-Vector3(.0022,0,0))
				thread.surface_add_vertex(q+Vector3(.0022,0,0))
			thread.surface_end()
		if is_instance_valid(prize) and not still:prize.rotation.y=sin(since*2.)*.7
		water.set_shader_parameter("busy",.95 if state in ["bite","reel"] else .3)
	func paint()->void:
		super.paint()
		if state=="reel":
			bar(Rect2(150,14,300,14),near,Color("#ffcf4f"))
			word("strain",Vector2(170,40),12,PAPER)
			bar(Rect2(200,35,200,9),strain,Color("#7cc79a").lerp(Color("#d2455a"),strain))
		if state=="bite" and cam:word("!",screen(stage.global_position+float_at+Vector3(0,.22,0)),44,BERRY,TITLE)
		if state=="got":
			box(Rect2(130,184,340,58),Color(PAPER,.94),18,PINK,2)
			word(about()[0],Vector2(300,202),22,BERRY,TITLE)
			word(about()[1],Vector2(300,226),14,INK)
