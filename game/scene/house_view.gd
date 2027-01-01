extends Node3D
## Assemble the current save in plan coordinates, without changing room-local
## placement data. Each grid row/column accommodates its widest rotated room.
const Catalog=preload("res://scene/catalog.gd")
const Rose=preload("res://scene/rose_cottage.gd")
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
var showing_exterior:=false
var links:Dictionary={}
var flying:=false
var walking:=false
var passages:Array[Rect2]=[]
var obstacles:Array[Rect2]=[]
var owners:Dictionary={}
var lit:=true

func _centers(widths:Dictionary)->Dictionary:
	var keys=widths.keys()
	keys.sort()
	var centers={}
	var cursor=0.
	for k in keys:
		centers[k]=cursor+widths[k]*.5
		cursor+=widths[k]+.12
	return centers

func build(h:Dictionary,placement,preferences:Dictionary,options:Dictionary):
	plan=h
	lit=options.lighting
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
		var rect=Rect2(Vector2.ZERO,Vector2(widths[cell.x],depths[cell.y]))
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
		var bay=rect.size
		if int(r.rotation)%2:bay=Vector2(bay.y,bay.x)
		shell.build({"active":i,"rooms":h.rooms},true,bay)
		if r.template=="furnished":
			var fixed=preload("res://scene/room.gd").BEDROOM.instantiate()
			shell.add_child(fixed)
			for part in fixed.find_children("*","MeshInstance3D",true,false):
				part.visible=String(part.name).substr(0,2) in ["04","05","06","07","08","09"]
		for row in r.layout:
			var prop=placement._make(row,placement.get_style())
			var spec=Catalog.get_def(row.catalog)
			if row.support=="floor" and spec.get("blocks_walk",true) and spec.height*row.scale>.11:
				var box=placement._rect(row,spec)
				var a=box.position.rotated(-shell.rotation.y)+center
				var b=box.end.rotated(-shell.rotation.y)+center
				obstacles.append(Rect2(a,b-a).abs().grow(.112))
			if not prop:return false
			var extra=bay*.5-Vector2(3.4,2.48)-Vector2.ONE*H.margin(h,i)
			if row.support=="wall_back":prop.position.z-=extra.y
			if row.support=="wall_left":prop.position.x-=extra.x
			shell.add_child(prop)
			for lamp in prop.find_children("*","Light3D",true,false):lamp.shadow_enabled=false
	_join_rooms()
	for i in shells.size():_build_roof(i)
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
	if not modes.has("visited") or modes.get("closed",false):
		modes.visited=true
		exterior()
	return true

func fit():
	walking=false
	showing_exterior=false
	flying=false
	angle=.16
	pitch=.79
	zoom=1.
	var c=extent.get_center()
	focus=Vector3(c.x,1.,c.y)
	pose()
	panel.refresh()

func pose():
	if lit:camera.environment.ambient_light_energy=.55 if flying else .34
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
	if showing_exterior:
		tall=(s*w+c*d)*sin(pitch)+7.9*cos(pitch)
		wide*=1.12
	camera.size=maxf(wide,tall)*(1.23 if showing_exterior else 1.36)/zoom
	camera.position=focus+Vector3(sin(angle)*cos(pitch),sin(pitch),cos(angle)*cos(pitch))*(extent.size.length()*2+10)
	camera.look_at(focus)

func select(index:int):
	selected=wrapi(index,0,shells.size())
	if flying:
		var c=bounds[selected].get_center()
		camera.position=Vector3(c.x,1.55,c.y+1.5)
		if walking:camera.position=walk_spawn(selected)
		angle=0
		pitch=.117 if walking else .25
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
	if walking:return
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
	if walking:
		walk_step(step*.45)
		return
	var pos=camera.position+Vector3(step.x,0,step.y)
	var area=extent.grow(5.)
	camera.position=Vector3(clampf(pos.x,area.position.x,area.end.x),pos.y,clampf(pos.z,area.position.y,area.end.y))

func change(surface:int,all_rooms:=false):
	modes.closed=false
	var mode=(surface_mode(selected,surface)+1)%3
	if all_rooms:
		mode=(modes.get("roof",0)+1)%3
		modes.roof=mode
	var pair=links.get(Vector2i(selected,surface))
	if pair!=null:
		shells[pair.x].visibility_modes[pair.y]=mode
		shells[pair.x].cutaway(true)
	for i in shells.size():
		if all_rooms or i==selected:
			shells[i].visibility_modes[surface]=mode
			shells[i].cutaway(true)
	panel.refresh()

func reset_surfaces():
	modes.closed=false
	showing_exterior=false
	modes.erase("roof")
	for shell in shells:
		shell.visibility_modes.clear()
		shell.cutaway(true)
	fit()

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
		trim.box(center.x,-.034,center.y,rect.size.x+.119,.115,rect.size.y+.119,Color("#e4ae8c"))
	for k in 2:
		var n=mini(40,ceili(w/.68))
		for i in n:
			var x=extent.position.x+(i+.5)*w/n
			var z=c.y+(d*.5+.58)*(2*k-1)
			if k==1 and _gate(x):continue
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
	var groves=Rose.new(Rose.PETAL)
	for side in [-1,1]:
		groves.tree(c.x+side*(w*.5+.38),c.y-d*.36,1)
		groves.tree(c.x+side*(w*.5+.31),c.y+d*(.47 if side==1 else .33),3)
	groves.finish(self)

func exterior():
	modes.closed=true
	walking=false
	var center=extent.get_center()
	focus=Vector3(center.x,3.22,center.y)
	showing_exterior=true
	flying=false
	angle=.34
	pitch=.335
	zoom=1.
	pose()
	modes.roof=2
	for shell in shells:
		for side in 5:shell.visibility_modes[side]=2
		shell.cutaway(false)
	panel.refresh()


func _gate(x:float)->bool:
	for i in bounds.size():
		if bounds[i].end.y<extent.end.y-.01:continue
		if _outside(i) and absf(x-bounds[i].get_center().x)<1.62:return true
	return false

func _outside(i:int)->bool:
	return i>=0 and plan.rooms[i].kind in ["Porch","Garden"]

func _neighbor(i:int,side:int)->int:
	return H.index_at(plan,H.cell(plan.rooms[i])+H.SIDES[side])

func _local_side(i:int,side:int)->int:
	return posmod(side-int(plan.rooms[i].rotation),4)

func _join_rooms():
	# One partition per shared boundary. Retain only one set of jambs and
	# put the matching switch on the opposite side of that same partition.
	for i in shells.size():
		for direction in [1,2]:
			var j=_neighbor(i,direction)
			if j<0:continue
			var a=_local_side(i,direction)
			var b=_local_side(j,(direction+2)%4)
			var keep_i=_outside(j) and not _outside(i)
			var owner=i if keep_i else j
			var side=a if keep_i else b
			var other=j if keep_i else i
			var opposite=b if keep_i else a
			var wall=shells[owner].walls[side]
			owners[Vector2i(other,opposite)]=Vector2i(owner,side)
			var duplicate=shells[other].walls[opposite]
			# Preserve the far room's painted trim against the same structural wall.
			for child in duplicate.get_children():
				if child.name=="HandcraftedTrim" and not _outside(other):
					child.reparent(wall,true)
				else:child.free()
			links[Vector2i(owner,side)]=Vector2i(other,opposite)
			links[Vector2i(other,opposite)]=Vector2i(owner,side)
			var rect=bounds[i]
			var center=rect.get_center()
			var mid=center+Vector2(H.SIDES[direction])*(rect.size*.5+Vector2.ONE*.06)
			var gap=Vector2(.72,.838) if direction==1 else Vector2(.838,.72)
			passages.append(Rect2(mid-gap*.5,gap))
			var span=rect.size.y if direction==1 else rect.size.x
			var threshold=Vector3(.12,.016,span) if direction==1 else Vector3(span,.016,.12)
			shells[i].block(self,Vector3(mid.x,.037,mid.y),threshold,Color("#d7a87a"))
			if keep_i and direction==2 and plan.rooms[j].kind=="Garden":
				var entry=Rose.new(Rose.TILE)
				entry.entrance()
				var port=Node3D.new()
				wall.add_child(port)
				port.rotation.y=PI
				entry.finish(port)

func _indoor(i:int)->bool:
	return i>=0 and not _outside(i)

func _build_roof(i:int):
	var r=plan.rooms[i]
	var rect=bounds[i]
	var shell=shells[i]
	if r.kind=="Garden":return
	var roof=Node3D.new()
	shell.add_child(roof)
	shell.roof=roof
	roof.rotation.y=-shell.rotation.y
	var w=rect.size.x+.12
	var d=rect.size.y+.12
	var tile=Color(Shell.COLORS[int(r.roof)])
	var trim=Rose.new(tile)
	if r.kind=="Porch":
		var posts=Rose.new(tile)
		posts.veranda(w,d)
		var landing=Node3D.new()
		roof.add_child(landing)
		landing.position.z=d*.5
		posts.finish(landing)
		trim.block_at(Vector3(0,3.43,0),Vector3(w+.23,.182,d+.61),Rose.DUCK,Vector3(.149,0,0))
		for n in 19:
			var x=w*(n-9)/18.
			trim.block_at(Vector3(x,3.527,0),Vector3(.065,.075,d+.6),Rose.GLASS,Vector3(.149,0,0))
			trim.bead(x,2.941,d*.5+.236,.436,.395,.328,Rose.IVORY)
	else:
		# Clip a single slope to each room so the ridge crosses the full
		# indoor span, including nonuniform bays and rotated rooms.
		trim.ceiling(w,d)
		trim.finish(roof)
		if lit:
			var light=OmniLight3D.new()
			light.position=Vector3(0,2.19,0)
			light.light_color=Color("#ffecd5")
			light.light_energy=1.12
			light.omni_range=4.82
			roof.add_child(light)
		var first=i
		var last=i
		while _indoor(_neighbor(first,0)):first=_neighbor(first,0)
		while _indoor(_neighbor(last,2)):last=_neighbor(last,2)
		var origin=bounds[first].position.y-.06
		var ridge=(bounds[last].end.y+.06-origin)*.5
		var rise=minf(3.88,ridge*.708)
		var start=rect.position.y-.06-origin
		var front=last==i
		var back=first==i
		var left=not _indoor(_neighbor(i,3))
		var right=not _indoor(_neighbor(i,1))
		var slope_node=Node3D.new()
		roof.add_child(slope_node)
		slope_node.position.z=origin-rect.get_center().y
		var shingles=Rose.new(tile)
		shingles.roof_slice(w,start-.38 if back else start,start+d+.38 if front else start+d,ridge,rise,left,right,front,back)
		shingles.finish(slope_node)
		if front and not (right and not _outside(_neighbor(i,2))):
			var g=Rose.new(tile)
			var large=_outside(_neighbor(i,2)) and plan.rooms[_neighbor(i,2)].kind=="Garden"
			var dormer=Node3D.new()
			roof.add_child(dormer)
			dormer.position=Vector3(0,3.065 if large else 4.11,d*.5+(.677 if large else -.543))
			if large:g.gable(2.595,3.49,minf(d+.82,ridge+.91),true)
			else:g.gable(1.23,1.46,minf(3.15,ridge),false)
			g.finish(dormer)
		if front and right and not _outside(_neighbor(i,2)):
			var tower=Node3D.new()
			roof.add_child(tower)
			tower.position=Vector3(w*.5-1.13,0,d*.5-.14)
			var spire=Rose.new(tile)
			spire.turret()
			spire.finish(tower)
		if r.kind=="Kitchen":
			var stack=Node3D.new()
			roof.add_child(stack)
			stack.position=Vector3(-1.58,2.01+rise,clampf(ridge-start-d*.5,-d*.5+.4,d*.5-.4))
			var brick=Rose.new(tile)
			brick.chimney()
			brick.finish(stack)
	# The parent above is the alpha/visibility group for all its carved trim.
	if r.kind=="Porch":trim.finish(roof)
	shell.cutaway(true)

func surface_mode(index:int,side:int)->int:
	var face=owners.get(Vector2i(index,side),Vector2i(index,side))
	return shells[face.x].visibility_modes.get(face.y,0 if face.y in [1,2,4] else 2)

func start_walk():
	if walking:
		fit()
		return
	exterior()
	flying=true
	walking=true
	select(selected)

func can_walk(p:Vector2)->bool:
	for obstacle in obstacles:
		if obstacle.has_point(p):return false
	for floor_rect in bounds:
		if floor_rect.grow(-.186).has_point(p):return true
	for opening in passages:
		if opening.has_point(p):return true
	return false

func walk_spawn(index:int)->Vector3:
	var rect=bounds[index]
	# Prefer an unobstructed approach to the front of the room.
	for j in 13:
		for dx in [0.,-.4,.4,-.9,.9,-1.5,1.5,-2.,2.]:
			var p=rect.get_center()+Vector2(dx,1.74-.29*j)
			if rect.grow(-.2).has_point(p) and can_walk(p):return Vector3(p.x,1.36,p.y)
	return Vector3(rect.get_center().x,1.36,rect.get_center().y)

func walk_step(delta:Vector2):
	if delta.is_zero_approx():return
	var p=Vector2(camera.position.x,camera.position.z)
	var steps=maxi(1,ceili(delta.length()/.06))
	for k in steps:
		for axis in 2:
			var next=p
			next[axis]+=delta[axis]/steps
			if can_walk(next):p=next
	camera.position=Vector3(p.x,1.36,p.y)
	for i in bounds.size():
		if i!=selected and bounds[i].has_point(p):
			selected=i
			panel.refresh()
			break
