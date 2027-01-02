extends "res://play/hands.gd"
## The photo studio: a little set far from the house, built for one picture.
## One finger walks around her, two fingers (or the buttons) lean in and out.
const Data := preload("res://play/studio_data.gd")
const DOME := preload("res://play/town.gd").SKY
const FAR := Vector3(0,0,300) # away from the room, so nothing of it is seen
const LENS := Rect2(.5,.085,0.,.665) # the picture on the glass: middle, top, -, height
const SIZE := Vector2i(1600,1200)
var u:=1. # one Melody height in metres
var set_id:="cherry"
var pose_id:="peace"
var yaw:=.0
var pitch:=.06
var far:=1.
var facing:=0.
var postcard_lift:=0. # set only by the offline menu-picture baker
var _dome:MeshInstance3D
var _floor:=Node3D.new()
var _light:=OmniLight3D.new()
var _bits:=CPUParticles3D.new()
var _mood:=""
var _fingers:={}
var _gap:=0.
var _striking:=false

## A face selected for the shot must not change her saved everyday mood.
func saved_mood()->String:return _mood

func set_up()->void:
	u=play.tall()
	_mood=play.main.room.get_character_performance().mood
	stage.position=play.main.room.global_position+Vector3(0,play.main.room.FLOOR_Y,0)+FAR
	_dome=MeshInstance3D.new()
	_dome.mesh=SphereMesh.new()
	_dome.mesh.radius=50.
	_dome.mesh.height=100.
	var m:=ShaderMaterial.new()
	m.shader=Shader.new()
	m.shader.code=DOME
	_dome.material_override=m
	_dome.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(_dome)
	_light.omni_range=9.*u
	_light.position=Vector3(.7,2.1,2.3)*u
	_light.light_energy=.12 if play.hour_name()=="day" else 1.5
	stage.add_child(_light)
	stage.add_child(_floor)
	_bits.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	_bits.emission_box_extents=Vector3(1.7,.1,.9)*u
	_bits.position=Vector3(0,2.3,-.4)*u
	_bits.direction=Vector3.DOWN
	_bits.spread=25.
	_bits.gravity=Vector3.ZERO
	_bits.initial_velocity_min=.16*u
	_bits.initial_velocity_max=.3*u
	_bits.angular_velocity_max=40.
	_bits.scale_amount_min=.03*u
	_bits.scale_amount_max=.07*u
	_bits.lifetime=7.
	_bits.preprocess=7.
	_bits.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bits.amount=22
	_bits.emitting=not still # keep the set, not drifting confetti, for Reduced Motion
	stage.add_child(_bits)
	build(set_id)
	strike(pose_id)
	play.main.room.perch_released.connect(_lost_pose)

## Puts up another set; the old one is folded away.
func build(id:String)->void:
	set_id=id
	var row:Array=Data.SETS[id]
	for n in loose:
		if is_instance_valid(n):n.queue_free()
	loose.clear()
	for c in _floor.get_children():c.queue_free()
	_dome.material_override.set_shader_parameter("high",Color(row[1]))
	_dome.material_override.set_shader_parameter("low",Color(row[2]))
	# The ground fades into the sky at its rim, so the set has no hard edge.
	for ring in [[7.,Color(row[2]).lerp(Color(row[3]),.35),-.016],[4.6,Color(row[2]).lerp(Color(row[3]),.72),-.012],[2.9,Color(row[3]),-.008],[.78,Color(row[4]).darkened(.10),-.004],[.72,Color(row[4]),-.001]]:
		var disc:=MeshInstance3D.new()
		disc.mesh=CylinderMesh.new()
		disc.mesh.top_radius=ring[0]*u
		disc.mesh.bottom_radius=ring[0]*u
		disc.mesh.height=.002
		disc.mesh.radial_segments=72
		var m:=StandardMaterial3D.new()
		m.albedo_color=ring[1]*Color(.74,.74,.76) # the lights would burn pale ground to white
		m.roughness=1.
		disc.material_override=m
		disc.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		disc.position.y=ring[2]*u
		_floor.add_child(disc)
	for p in row[5]:
		var n:=put(p[0],Vector3(p[1],p[5] if p.size()>5 else 0.,p[2])*u,p[3]*u,p[4],true)
		for mesh in n.find_children("*","MeshInstance3D",true,false):mesh.layers=1
		loose.append(n)
	var shape:Node3D=Props.sprite({"star":"a","heart":"h","ball":"s","confetti":"b"}[row[6][0]],Color(row[6][1] if not row[6][1].is_empty() else "#FFD45E"),1.)
	_bits.mesh=shape.get_child(0).mesh
	shape.free()

func strike(id:String)->void:
	_striking=true
	pose_id=id
	var sits:bool=play.main.room.Atelier.Moves.Poses.sits("pose_"+id)
	play.main.room.perch(stage.global_position+Vector3(0,.13*u if sits and play.main.room.get_atelier() else 0.,0),facing,"pose_"+id)
	_striking=false

## Explicit travel, reset or teardown can release the pose. Close the owning
## photo page synchronously, before the next activity captures her position.
func _lost_pose(clip:String)->void:
	if _striking or not clip.begins_with("pose_") or not is_inside_tree():return
	var sheet:=get_parent()
	if sheet and sheet.visible and sheet.page=="studio" and sheet.get_node_or_null("Stage")==self:
		sheet.close()

func turn_her(by:float)->void:
	facing=wrapf(facing+by,-PI,PI)
	play.main.room.get_character().rotation.y=facing

func closer(by:float)->void:far=clampf(far*by,.42,1.55)

func tick(dt:float)->void:
	super(dt)
	if cam==null or stage==null:return
	var mid:=Vector3(0,lerpf(.72,.60,clampf(far-.42,0.,1.)),0)*u
	var away:=3.5*far*u
	cam.fov=46.
	# The lens sits above the buttons, so the whole view is moved up by as much.
	var shift:=.5-(LENS.position.y+LENS.size.y*.5)
	cam.v_offset=-shift*2.*away*tan(deg_to_rad(cam.fov*.5))
	var at:=stage.global_position+mid+Vector3.UP*postcard_lift*u
	var from:=Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))*away
	from.y=maxf(from.y,.06*u-mid.y)
	cam.global_position=at+from
	cam.look_at(at)

func touch(_p:Vector3)->void:pass
func _gui_input(event:InputEvent)->void:
	if event is InputEventScreenTouch:
		if event.pressed:_fingers[event.index]=event.position
		else:_fingers.erase(event.index)
		_gap=0.
	elif event is InputEventScreenDrag and _fingers.has(event.index):
		_fingers[event.index]=event.position
		if _fingers.size()==1:
			_orbit(event.relative)
		elif _fingers.size()==2:
			var two:Array=_fingers.values()
			var gap:float=two[0].distance_to(two[1])
			if _gap>1. and gap>1.:closer(_gap/gap)
			_gap=gap
	elif event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:closer(.92 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1.08)
	elif event is InputEventMouseMotion and event.button_mask&MOUSE_BUTTON_MASK_LEFT:
		if event.device==InputEvent.DEVICE_ID_EMULATION or not _fingers.is_empty():return
		_orbit(event.relative)
	else:return
	accept_event()

func _orbit(delta:Vector2)->void:
	var h:=maxf(1.,size.y)
	yaw=clampf(yaw-delta.x/h*2.4,-.75,.75) # the set has a front, not a back
	pitch=clampf(pitch+delta.y/h*1.8,-.12,.75)

func lens()->Rect2:
	var h:=size.y*LENS.size.y
	return Rect2(size.x*.5-h*2./3.,size.y*LENS.position.y,h*4./3.,h)

func paint()->void:pass
func _draw()->void:
	var r:=lens()
	var k:=size.y/720.
	for c in [[r.position,Vector2(1,1)],[Vector2(r.end.x,r.position.y),Vector2(-1,1)],[r.end,Vector2(-1,-1)],[Vector2(r.position.x,r.end.y),Vector2(1,-1)]]:
		draw_polyline(PackedVector2Array([c[0]+Vector2(0,c[1].y*34)*k,c[0],c[0]+Vector2(c[1].x*34,0)*k]),PAPER,5*k,true)

## The picture inside the lens, drawn again at full size without any buttons.
func snap()->Image:
	if DisplayServer.get_name()=="headless":
		var plain:=Image.create(SIZE.x,SIZE.y,false,Image.FORMAT_RGBA8)
		plain.fill(Color(Data.SETS[set_id][2]))
		return plain
	var view:=SubViewport.new()
	view.size=SIZE
	view.msaa_3d=Viewport.MSAA_4X
	view.world_3d=cam.get_world_3d()
	var eye:=Camera3D.new()
	view.add_child(eye)
	add_child(view)
	eye.cull_mask=cam.cull_mask
	var tall:=2.*cam.near*tan(deg_to_rad(cam.fov*.5))
	eye.set_frustum(tall*LENS.size.y,Vector2(0,tall*(.5-LENS.position.y-LENS.size.y*.5)),cam.near,cam.far)
	eye.global_transform=cam.get_camera_transform()
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	for i in 2:await RenderingServer.frame_post_draw
	var shot:=view.get_texture().get_image()
	view.queue_free()
	return shot

func _exit_tree()->void:
	if play and is_instance_valid(play.main.room):
		if play.main.room.perch_released.is_connected(_lost_pose):play.main.room.perch_released.disconnect(_lost_pose)
		if not _mood.is_empty():play.main.room.set_character_mood(_mood)
	super()
