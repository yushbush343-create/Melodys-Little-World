extends Node3D
## Assemble the current save in plan coordinates, without changing room-local
## placement data. Each grid row/column accommodates its widest rotated room.
const H=preload("res://core/cottage.gd")
const Shell=preload("res://scene/cottage_shell.gd")
const Controls=preload("res://ui/house_controls.gd")
signal finished(index:int)
var plan:Dictionary
var modes:Dictionary
var selected:int
var shells:Array[Node3D]=[]
var bounds:Array[Rect2]=[]
var extent:=Rect2()
var camera:=Camera3D.new()
var panel:=Controls.new()
var focus:=Vector3.ZERO
var angle:=.16
var pitch:=.79
var zoom:=1.
var flying:=false

func _centers(widths:Dictionary)->Dictionary:
	var keys=widths.keys()
	keys.sort()
	var centers={}
	var cursor=0.
	for k in keys:
		centers[k]=cursor+widths[k]*.5
		cursor+=widths[k]+.64
	return centers

func build(h:Dictionary,placement,preferences:Dictionary,options:Dictionary):
	plan=h
	selected=int(h.active)
	modes=preferences
	var widths={}
	var depths={}
	for i in h.rooms.size():
		var r=h.rooms[i]
		var size=Vector2(6.8,4.96)+Vector2.ONE*2*H.margin(h,i)
		if int(r.rotation)%2:size=Vector2(size.y,size.x)
		var cell=H.cell(r)
		widths[cell.x]=maxf(widths.get(cell.x,0.),size.x)
		depths[cell.y]=maxf(depths.get(cell.y,0.),size.y)
		bounds.append(Rect2(Vector2.ZERO,size))
	var xs=_centers(widths)
	var zs=_centers(depths)
	for i in h.rooms.size():
		var r=h.rooms[i]
		var cell=H.cell(r)
		var center=Vector2(xs[cell.x],zs[cell.y])
		var rect=bounds[i]
		rect.position=center-rect.size*.5
		bounds[i]=rect
		extent=rect if i==0 else extent.merge(rect)
		var shell=Shell.new()
		shell.name="Room%d"%i
		shell.position=Vector3(center.x,0,center.y)
		shell.rotation.y=-int(r.rotation)*PI*.5
		add_child(shell)
		shells.append(shell)
		if not modes.has(i):modes[i]={}
		shell.visibility_modes=modes[i]
		shell.build({"active":i,"rooms":h.rooms})
		if r.template=="furnished":
			var fixed=preload("res://scene/room.gd").BEDROOM.instantiate()
			shell.add_child(fixed)
			for part in fixed.find_children("*","MeshInstance3D",true,false):
				part.visible=String(part.name).substr(0,2) in ["04","05","06","07","08","09"]
		for row in r.layout:
			var prop=placement._make(row,placement.get_style())
			if not prop:return false
			shell.add_child(prop)
			for lamp in prop.find_children("*","Light3D",true,false):lamp.shadow_enabled=false
	for i in h.rooms.size():
		for side in [1,2]:
			var j=H.index_at(h,H.cell(h.rooms[i])+H.SIDES[side])
			if j>=0:_passage(i,j,side)
	_grounds(xs,zs)
	var sun=DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees=Vector3(-62,32,0)
	sun.light_energy=.21 if options.lighting else 0.
	sun.shadow_enabled=options.shadows
	sun.directional_shadow_max_distance=extent.size.length()*3+20
	camera.environment=Environment.new()
	camera.environment.background_mode=Environment.BG_COLOR
	camera.environment.background_color=Color("#f1d9ce")
	camera.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color=Color("#fff5ed")
	camera.environment.ambient_light_energy=.34 if options.lighting else .75
	camera.environment.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
	add_child(camera)
	camera.near=.04
	camera.far=maxf(100.,extent.size.length()*5)
	camera.make_current()
	add_child(panel)
	panel.setup(self)
	get_viewport().size_changed.connect(pose)
	fit()
	return true

func _passage(i:int,j:int,side:int):
	var dir=Vector2(H.SIDES[side])
	var start=bounds[i].get_center()+dir*bounds[i].size*.5
	var end=bounds[j].get_center()-dir*bounds[j].size*.5
	var mid=(start+end)*.5
	var length=start.distance_to(end)
	var link=Node3D.new()
	add_child(link)
	link.name="Passage%d_%d"%[i,j]
	link.position=Vector3(mid.x,0,mid.y)
	if side==1:link.rotation.y=PI*.5
	var maker=shells[i]
	maker.block(link,Vector3(0,-.123,0),Vector3(1.39,.328,length),Color("#c58369"))
	var n=ceili(length/.24)
	for k in n:
		maker.block(link,Vector3(0,.041,((k+.5)/n-.5)*length),Vector3(1.362,.008,length/n-.005),Color("#f3cf99"))
	for s in [-1,1]:
		maker.block(link,Vector3(.666*s,.088,0),Vector3(.09,.108,length),Color("#fff2d6"))

func fit():
	flying=false
	angle=.16
	pitch=.79
	zoom=1.
	var c=extent.get_center()
	focus=Vector3(c.x,1.,c.y)
	pose()
	panel.refresh()

func pose():
	if flying:
		camera.projection=Camera3D.PROJECTION_PERSPECTIVE
		camera.fov=69.
		camera.rotation=Vector3(-pitch,angle,0)
		return
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	var screen=get_viewport().get_visible_rect().size
	var w=extent.size.x+1.
	var d=extent.size.y+1.
	var c=absf(cos(angle))
	var s=absf(sin(angle))
	var wide=(c*w+s*d)*screen.y/maxf(1.,screen.x)
	var tall=(s*w+c*d)*sin(pitch)+4.8*cos(pitch)
	camera.size=maxf(wide,tall)*1.40/zoom
	camera.position=focus+Vector3(sin(angle)*cos(pitch),sin(pitch),cos(angle)*cos(pitch))*(extent.size.length()*2+10)
	camera.look_at(focus)

func select(index:int):
	selected=wrapi(index,0,shells.size())
	if flying:
		var c=bounds[selected].get_center()
		camera.position=Vector3(c.x,1.55,c.y+1.5)
		angle=0
		pitch=.25
		pose()
	elif zoom>1.5:
		var c=bounds[selected].get_center()
		focus=Vector3(c.x,1.,c.y)
		pose()
	panel.refresh()

func pick(at:Vector2):
	if flying:return
	var point=Plane(Vector3.UP,.045).intersects_ray(camera.project_ray_origin(at),camera.project_ray_normal(at))
	if point==null:return
	for i in bounds.size():
		if bounds[i].has_point(Vector2(point.x,point.z)):
			select(i)
			return

func orbit(delta:Vector2):
	angle-=delta.x*.005
	pitch=clampf(pitch+delta.y*.004,-1.48 if flying else .18,1.52)
	pose()

func magnify(amount:float):
	if flying:
		camera.position.y=clampf(camera.position.y+amount*.45,.18,14.)
	else:
		zoom=clampf(zoom*exp(amount*.21),.65,maxf(4.,extent.size.length()*.4))
		pose()

func pan(delta:Vector2):
	if flying:return
	var movement=Vector2(-delta.x,-delta.y/sin(pitch)).rotated(-angle)*camera.size/get_viewport().get_visible_rect().size.y
	var p=(Vector2(focus.x,focus.z)+movement).clamp(extent.position,extent.end)
	focus=Vector3(p.x,1.,p.y)
	pose()

func _process(dt:float):
	if not flying or not get_window().has_focus():return
	var input:Vector2=panel.stick.direction
	if input.is_zero_approx():
		input=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized()
	var step=input.rotated(-angle)*minf(.1,dt)*4.5
	var pos=camera.position+Vector3(step.x,0,step.y)
	var area=extent.grow(5.)
	camera.position=Vector3(clampf(pos.x,area.position.x,area.end.x),pos.y,clampf(pos.z,area.position.y,area.end.y))

func change(surface:int,all_rooms:=false):
	var mode=(shells[selected].visibility_modes.get(surface,0 if surface in [1,2,4] else 2)+1)%3
	if all_rooms:
		mode=(modes.get("roof",0)+1)%3
		modes.roof=mode
	for i in shells.size():
		if all_rooms or i==selected:
			shells[i].visibility_modes[surface]=mode
			shells[i].cutaway(true)
	panel.refresh()

func reset_surfaces():
	modes.erase("roof")
	for shell in shells:
		shell.visibility_modes.clear()
		shell.cutaway(true)
	panel.refresh()

# A common foundation joins the room plinths. Unbuilt corners become little
# courtyards without claiming a cell or altering the saved floor plan.
func _grounds(xs:Dictionary,zs:Dictionary):
	var trim=preload("res://scene/cottage_trim.gd").new(Color("#f5a2ac"))
	var c=extent.get_center()
	var w=extent.size.x
	var d=extent.size.y
	trim.box(c.x,-.55,c.y,w+1.86,.35,d+1.86,Color("#b25c64"))
	trim.box(c.x,-.37,c.y,w+1.94,.105,d+1.94,Color("#fff2d4"))
	trim.box(c.x,-.215,c.y,w+1.84,.245,d+1.84,Color("#8ab982"))
	for rect in bounds:
		var center=rect.get_center()
		trim.box(center.x,-.034,center.y,rect.size.x+.587,.115,rect.size.y+.587,Color("#e4ae8c"))
	for k in 2:
		var n=mini(40,ceili(w/.68))
		for i in n:
			var x=extent.position.x+(i+.5)*w/n
			var z=c.y+(d*.5+.58)*(2*k-1)
			trim.bead(x,.045,z,w/n*1.24,.52+.14*sin(i*1.5),.64,Color("#569975") if i%2 else Color("#7caf78"))
			if i%2==0:trim.bloom_at(x,.24,z+.22,.14,[trim.CREAM,trim.PETAL,trim.GOLD][i%3])
	var gardens=0
	for x in xs:
		for z in zs:
			if gardens>=4 or H.index_at(plan,Vector2i(x,z))>=0:continue
			gardens+=1
			var cx=xs[x]
			var cz=zs[z]
			trim.bead(cx,-.08,cz,4.1,.29,3.35,Color("#629668"))
			trim.bead(cx,.051,cz,3.47,.24,2.63,Color("#ffe6c5"))
			trim.bead(cx,.113,cz,3.18,.189,2.38,Color("#75c3d5"))
			for i in 12:
				var a=i*TAU/12
				var px=cx+1.91*cos(a)
				var pz=cz+1.57*sin(a)
				trim.bead(px,.139,pz,.67,.59,.53,trim.SAGE)
				trim.bloom_at(px,.35,pz+.138,.19,trim.PETAL if i%2 else trim.CREAM)
			for i in 3:
				trim.bead(cx-.66+i*.48,.239,cz+.18*cos(i*2),.51,.09,.433,trim.LEAF)
				trim.bloom_at(cx-.66+i*.48,.33,cz+.18*cos(i*2),.143,trim.CREAM)
	trim.finish(self)

func exterior():
	modes.roof=2
	for shell in shells:
		for side in 5:shell.visibility_modes[side]=2
		shell.cutaway(false)
	panel.refresh()
