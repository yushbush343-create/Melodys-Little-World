extends SubViewportContainer
## A small live 3D stage on the paper sheet, with its own light and rug.
var _stage:=SubViewport.new()
var _cam:=Camera3D.new()
var _dragged:=0.

func _init(side:=232.)->void:
	custom_minimum_size=Vector2(side,side)
	stretch=true
	size_flags_vertical=SIZE_SHRINK_CENTER
	mouse_filter=MOUSE_FILTER_STOP
	_stage.own_world_3d=true
	_stage.msaa_3d=Viewport.MSAA_4X
	add_child(_stage)
	var env:=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR # clear glass needs something behind it
	env.environment.background_color=Color("#fff6e8")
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
