extends Node3D
## Toys with weight: grab one, throw it, and it bounces off the floor, the
## walls and the real shape of the furniture. Melody kicks what she runs into.
const Things := preload("res://play/things.gd")
const Craft := preload("res://play/craft_data.gd")
const Catalog := preload("res://scene/catalog.gd")
const PALETTE := ["","#F28BA6","#F6CF6B","#9BD9C0","#A9C8F5","#C9B0EE","#F7A678","#FFFDF8","#EE5F6E","#7B6A86"]
const FAST := 5.2 # no throw leaves the room faster than this

var play:Node3D
var bodies:Array=[] # RigidBody3D, each with a "toy" row like the saved one
var held:RigidBody3D
var away:=[] # the rows put away last, to bring back
var last:RigidBody3D # the one touched last
var colour:=""
var _finger:=-1
var _goal:=Vector3.ZERO
var _far:=2.
var _moved:=0.
var _solid:=Node3D.new()
var _solids:={} # furniture id -> StaticBody3D
var _todo:=[]
var _shell:StaticBody3D
var _shapes:={} # mesh -> Shape3D
var _said:=0.
var _room_:=-1

func _ready()->void:
	add_child(_solid)

func on()->bool:return bool(play.main.options.get("physics",true))

## Puts the saved toys of this room out again and rebuilds what they bounce on.
func refresh()->void:
	var here:=int(play.room_index())
	var id:String=play.main.world_save.get_active_id()
	if _room_!=here or get_meta("world","")!=id:
		_room_=here
		set_meta("world",id)
		drop()
		for b in bodies:b.queue_free()
		bodies.clear()
		for row in play.world().toys:
			if int(row[2])==here:_make(row)
	_todo=play.rows().map(func(r):return r.id) if not bodies.is_empty() else []
	for old in _solids.keys():
		if play.row_of(old).is_empty() or bodies.is_empty():
			_solids[old].queue_free()
			_solids.erase(old)
	if _shell:
		_shell.queue_free()
		_shell=null
	if not bodies.is_empty():_build_shell()

func add(kind:String,from:Vector3,push:=Vector3.ZERO,hex:="")->bool:
	if play.town.on():
		play.say("Toys stay at home, so none gets lost out here")
		return false
	if play.world().toys.size()>=Things.TOYS_MAX:
		play.say("The toy box is empty. Put some toys away first")
		return false
	var row:=[kind,colour if hex.is_empty() else hex,play.room_index(),from.x,from.y,from.z,randf()*TAU]
	play.world().toys.append(row)
	play.store.dirty=true
	var first:=bodies.is_empty()
	var b:=_make(row)
	if first:refresh()
	b.linear_velocity=push
	b.angular_velocity=Vector3(randf_range(-3,3),randf_range(-3,3),randf_range(-3,3))
	return true

func tidy(b:RigidBody3D=null)->void:
	drop()
	away=[]
	for one in bodies.duplicate():
		if b!=null and one!=b:continue
		var row:Array=one.get_meta("toy")
		if row[0].begins_with("made_"):play.store.data.made.append({"k":row[0].trim_prefix("made_"),"c":row[1]}) # back on the shelf
		else:away.append(row)
		play.burst(one.global_position,"star",8)
		play.world().toys.erase(one.get_meta("toy"))
		bodies.erase(one)
		one.queue_free()
	play.store.dirty=true

func bring_back()->void:
	if play.town.on():return
	for row in away:
		if play.world().toys.size()>=Things.TOYS_MAX:break
		row[2]=play.room_index()
		play.world().toys.append(row)
	away=[]
	play.store.dirty=true
	_room_=-1
	refresh()

func paint(b:RigidBody3D,hex:String)->void:
	if b.get_meta("toy")[0].begins_with("made_"):
		var row:Array=b.get_meta("toy")
		if not Craft.colours(hex): # one colour from the toy page goes on its main part
			row[1]=(Craft.PARTS[0] if hex.is_empty() else hex)+row[1].substr(7)
		play.store.dirty=true
		Craft.dress(b,row[1].split(","))
		return
	b.get_meta("toy")[1]=hex
	play.store.dirty=true
	var own:=Color(Things.TOYS[b.get_meta("toy")[0]][1])
	for m:MeshInstance3D in b.find_children("*","MeshInstance3D",true,false):
		for i in m.mesh.get_surface_count():
			var mat:=m.mesh.surface_get_material(i)
			if not mat is StandardMaterial3D or not Color(mat.albedo_color,1.).is_equal_approx(own):continue
			if hex.is_empty():m.set_surface_override_material(i,null)
			else:
				mat=mat.duplicate()
				mat.albedo_color=Color(Color(hex),mat.albedo_color.a)
				m.set_surface_override_material(i,mat)

func _make(row:Array)->RigidBody3D:
	var spec:Array=Things.TOYS[row[0]]
	var b:=RigidBody3D.new()
	var shape:=CollisionShape3D.new()
	var r:float=spec[3]
	if spec[2]=="ball":
		shape.shape=SphereShape3D.new()
		shape.shape.radius=r
	else:
		shape.shape=BoxShape3D.new()
		shape.shape.size=Vector3(r*2.,r*2.,(.09 if row[0]=="star" else r*2.)) if row[0]!="donut" else Vector3(.27,.09,.27)
	b.add_child(shape)
	var look:Node3D=play.piece("toy_"+row[0])
	# The pieces stand on the floor; the body turns about its middle.
	look.position.y=-r if row[0]!="donut" else -.045
	if row[0]=="balloon":look.position.y=-.18
	for m in look.find_children("*","MeshInstance3D",true,false):m.layers=1
	b.set_meta("look",look)
	if "_" in row[0]:
		# Keepsakes are half as big again and always land on their feet.
		var big:=Node3D.new()
		big.scale=Vector3.ONE*1.5
		look.position.y/=1.5
		big.add_child(look)
		b.add_child(big)
		b.axis_lock_angular_x=true
		b.axis_lock_angular_z=true
	else:b.add_child(look)
	b.mass=spec[5]
	b.gravity_scale=spec[6]
	b.linear_damp=.25 if spec[6]>.5 else 1.4
	b.angular_damp=.9 if spec[6]>.5 else 3.
	b.continuous_cd=true
	b.collision_layer=1<<19
	b.collision_mask=(1<<17)|(1<<18)|(1<<19)
	b.physics_material_override=PhysicsMaterial.new()
	b.physics_material_override.bounce=spec[4]
	b.physics_material_override.friction=.7
	b.contact_monitor=true
	b.max_contacts_reported=2
	b.body_entered.connect(_bump.bind(b))
	b.set_meta("toy",row)
	b.freeze=not on()
	add_child(b)
	b.global_position=Vector3(row[3],row[4],row[5])
	b.rotation.y=row[6]
	bodies.append(b)
	if not row[1].is_empty():paint(b,row[1])
	return b

# --- what they bounce on ---------------------------------------------------
func _slab(size:Vector3,at:Vector3)->void:
	var c:=CollisionShape3D.new()
	c.shape=BoxShape3D.new()
	c.shape.size=size
	c.position=at
	_shell.add_child(c)

func _build_shell()->void:
	_shell=StaticBody3D.new()
	_shell.collision_layer=1<<17 # fingers reach through the walls, toys do not
	_shell.collision_mask=0
	_solid.add_child(_shell)
	var f:Rect2=play.main.placement.footprint
	var o:Vector3=play.main.room.global_position
	var m:=f.get_center()
	_slab(Vector3(f.size.x+4.,1.,f.size.y+4.),o+Vector3(m.x,-.5+play.main.room.FLOOR_Y,m.y))
	_slab(Vector3(f.size.x+4.,1.,f.size.y+4.),o+Vector3(m.x,3.2,m.y))
	for k in [-1.,1.]:
		_slab(Vector3(1.,4.,f.size.y+3.),o+Vector3(m.x+k*(f.size.x*.5+.5),1.5,m.y))
		_slab(Vector3(f.size.x+3.,4.,1.),o+Vector3(m.x,1.5,m.y+k*(f.size.y*.5+.5)))

func _solidify(id:String)->void:
	var home:Node3D=play.node_of(id)
	if not is_instance_valid(home):return
	if _solids.has(id):
		_solids[id].queue_free()
		_solids.erase(id)
	var s:=StaticBody3D.new()
	s.collision_layer=1<<18
	s.collision_mask=0
	s.set_meta("id",id)
	for m:MeshInstance3D in home.find_children("*","MeshInstance3D",true,false):
		if m.mesh==null or not m.visible:continue
		if not _shapes.has(m.mesh):_shapes[m.mesh]=m.mesh.create_trimesh_shape()
		if _shapes[m.mesh]==null:continue
		var c:=CollisionShape3D.new()
		c.shape=_shapes[m.mesh]
		s.add_child(c)
		c.transform=home.global_transform.affine_inverse()*m.global_transform
	_solid.add_child(s)
	s.global_transform=home.global_transform
	_solids[id]=s

# --- fingers ---------------------------------------------------------------
func _hit(origin:Vector3,direction:Vector3)->RigidBody3D:
	var best:RigidBody3D
	var near:=INF
	for b in bodies:
		var along:float=(b.global_position-origin).dot(direction)
		var r:float=Things.TOYS[b.get_meta("toy")[0]][3]+.05
		if along>.05 and along<near and (origin+direction*along).distance_to(b.global_position)<r:
			near=along
			best=b
	return best

## Takes hold of the toy under a finger. False means the touch is not for us.
func grab(cam:Camera3D,where:Vector2,finger:int)->bool:
	if held:return false
	var origin:=cam.project_ray_origin(where)
	var direction:=cam.project_ray_normal(where)
	var b:=_hit(origin,direction)
	if b==null:return false
	# Furniture in front of the toy keeps the touch.
	var ray:=PhysicsRayQueryParameters3D.create(origin,b.global_position,1<<18)
	var wall:=get_world_3d().direct_space_state.intersect_ray(ray)
	if not wall.is_empty() and wall.position.distance_to(b.global_position)>.45:return false
	held=b
	last=b
	_finger=finger
	_moved=0.
	_far=(b.global_position-cam.global_position).dot(-cam.global_basis.z)
	_goal=b.global_position
	b.freeze=false
	b.sleeping=false
	b.gravity_scale=0.
	return true

func drag(cam:Camera3D,where:Vector2,by:Vector2)->void:
	if held==null:return
	_moved+=by.length()
	_goal=cam.project_position(where,_far)
	var f:Rect2=play.main.placement.footprint.grow(-.12)
	var o:Vector3=play.main.room.global_position
	_goal=Vector3(clampf(_goal.x,o.x+f.position.x,o.x+f.end.x),clampf(_goal.y,o.y+.15,o.y+2.5),clampf(_goal.z,o.z+f.position.y,o.z+f.end.y))

func drop()->void:
	if held==null:return
	var b:=held
	held=null
	_finger=-1
	if not is_instance_valid(b):return
	b.gravity_scale=Things.TOYS[b.get_meta("toy")[0]][6]
	if _moved<12.:
		_said=1.2
		if "_" in b.get_meta("toy")[0]:
			play.keeps.tap(b)
			play.toy_tapped.emit(b)
			if not on():_settle(b)
			return
		b.linear_velocity=Vector3(randf_range(-.4,.4),2.6,randf_range(-.4,.4))
		b.angular_velocity=Vector3(randf_range(-4,4),randf_range(-4,4),randf_range(-4,4))
		play.main.sound.feedback("pet",true,1.5)
		play.burst(b.global_position,"heart",4)
		play.toy_tapped.emit(b)
	else:
		b.linear_velocity=b.linear_velocity.limit_length(FAST)
		play.earn(0,"throw")
		play.pets.fetch(b)
	if not on():_settle(b)

# With physics off a toy simply stays where it is put down.
func _settle(b:RigidBody3D)->void:
	b.freeze=true
	var ray:=PhysicsRayQueryParameters3D.create(b.global_position,b.global_position+Vector3.DOWN*3.,(1<<17)|(1<<18))
	var hit:=get_world_3d().direct_space_state.intersect_ray(ray)
	if not hit.is_empty():b.global_position=hit.position+Vector3.UP*Things.TOYS[b.get_meta("toy")[0]][3]
	b.rotation=Vector3(0,b.rotation.y,0)

func set_physics(live:bool)->void:
	for b in bodies:
		if b==held:continue
		if live:
			b.freeze=false
			b.sleeping=false
		elif not b.freeze:_settle(b)

# --- every step ------------------------------------------------------------
func _bump(_other:Node,b:RigidBody3D)->void:
	if _said>0. or not is_instance_valid(b):return
	var hard:=b.linear_velocity.length()
	if hard<.9:return
	_said=.13
	play.main.sound.note(clampf(1.7-b.mass+hard*.08,.5,2.2)*(1. if b.get_meta("toy")[0]!="jelly" else .6))

func _physics_process(dt:float)->void:
	if bodies.is_empty():return
	_said-=dt
	if not _todo.is_empty():_solidify(_todo.pop_back()) # one a step, so nothing stutters
	if is_instance_valid(held):
		var to:=_goal-held.global_position
		held.linear_velocity=(to*14.).limit_length(FAST*1.5)
		held.angular_velocity*=.92
	var hero:Node3D=play.hero()
	var walk:Vector3=(hero.global_position-get_meta("was",hero.global_position))/maxf(dt,.001)
	set_meta("was",hero.global_position)
	walk.y=0.
	for b in bodies:
		if b==held:continue
		# Lost toys come home.
		if b.global_position.y<-1. or b.global_position.length()>60.:
			b.global_position=hero.global_position+Vector3(0,1.4,0)
			b.linear_velocity=Vector3.ZERO
		if b.freeze:continue
		var way:Vector3=b.global_position-hero.global_position
		if way.y<-.05 or way.y>.85*play.tall():continue
		way.y=0.
		var r:float=.17*play.tall()+Things.TOYS[b.get_meta("toy")[0]][3]
		if way.length()<r and walk.length()<6.:
			way=way.normalized() if way.length()>.01 else Vector3.FORWARD
			var kick:=maxf(.35,walk.dot(way)*1.5)
			b.sleeping=false
			b.linear_velocity=way*kick+Vector3(0,maxf(b.linear_velocity.y,minf(1.9,kick*.9)),0)
			b.angular_velocity=Vector3(way.z,0,-way.x)*kick*5.
			if kick>.9 and _said<=0.:
				_said=.4
				play.main.sound.feedback("pet",false,1.7)
				play.earn(0,"kick")

## Writes the places back, so a toy is where it was left.
func remember()->void:
	for b in bodies:
		var row:Array=b.get_meta("toy")
		if b.sleeping and is_equal_approx(row[3],b.position.x) and is_equal_approx(row[5],b.position.z):continue
		row[3]=snappedf(b.position.x,.001)
		row[4]=snappedf(b.position.y,.001)
		row[5]=snappedf(b.position.z,.001)
		row[6]=snappedf(b.rotation.y,.001)
		play.store.dirty=true
