extends SubViewportContainer
## A live little stage: the pet turns, blinks and reacts while it is dressed.
const Pet := preload("res://play/pet.gd")
var pet:Pet
var _stage:=SubViewport.new()
var _cam:=Camera3D.new()
var _dragged:=0.

func _init(id:String,calm:bool,side:=232.)->void:
	custom_minimum_size=Vector2(side,side)
	stretch=true
	size_flags_vertical=SIZE_SHRINK_CENTER
	mouse_filter=MOUSE_FILTER_STOP
	_stage.own_world_3d=true
	_stage.transparent_bg=true
	_stage.msaa_3d=Viewport.MSAA_4X
	add_child(_stage)
	var env:=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("#fff1ea")
	env.environment.ambient_light_energy=.55
	_stage.add_child(env)
	var sun:=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-42,-30,0)
	sun.light_energy=.62
	_stage.add_child(sun)
	var rug:=MeshInstance3D.new()
	var disc:=CylinderMesh.new()
	disc.top_radius=.24
	disc.bottom_radius=.25
	disc.height=.02
	var m:=StandardMaterial3D.new()
	m.albedo_color=Color("#F9C6D2")
	disc.material=m
	rug.mesh=disc
	rug.position.y=-.011
	_stage.add_child(rug)
	_cam.fov=28
	_stage.add_child(_cam)
	pet=Pet.new(id)
	pet.calm=calm
	_stage.add_child(pet)
	pet.rotation.y=-.35

func _ready()->void:
	var tall:=pet.height()
	_cam.look_at_from_position(Vector3(0,tall*.62+.10,1.28),Vector3(0,tall*.50+.02,0))
	_cam.make_current()

func _gui_input(event:InputEvent)->void:
	if event is InputEventMouseMotion and event.button_mask&1 or event is InputEventScreenDrag:
		pet.rotation.y+=event.relative.x*.012
		_dragged+=absf(event.relative.x)
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:_dragged=0.
		elif _dragged<8.:
			pet.squish(1.2)
			pet.joy()
