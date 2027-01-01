extends Node3D
## One picture frame on a wall: the carved design in her colours, the photo cut
## to its shape, and, if wanted, a name plate and slow fairy lights.
const Frames := preload("res://play/frame_data.gd")
const Craft := preload("res://play/craft_data.gd")
const FONT := preload("res://ui/type/Nunito_700Bold.ttf")
const LIGHTS := """shader_type spatial;
render_mode unshaded,shadows_disabled;
uniform float still;
varying vec3 tone;
varying float when;
void vertex(){tone=COLOR.rgb;when=float(INSTANCE_ID);}
void fragment(){ALBEDO=mix(tone*.62,vec3(1.,.97,.86),still>.5?.5:.5+.5*sin(TIME*1.1+when*2.1));}
"""
var photo:=MeshInstance3D.new()

func _init(look:Dictionary,art:Texture2D,still:=false)->void:
	var wood:Node3D=load("res://assets/play/frame_%s_%s.scn"%[look.style,look.shape]).instantiate()
	Craft.dress(wood,look.c)
	add_child(wood)
	var paper:=StandardMaterial3D.new()
	paper.albedo_texture=art
	paper.roughness=.9
	paper.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	photo.material_override=paper
	photo.position.z=.012
	add_child(photo)
	crop(look)
	if look.lights:_lights(look,still)
	if look.words!="":_plate(look)
	scale=Vector3.ONE*Frames.SIZES[look.size][1]
	rotation.z=deg_to_rad(Frames.TILTS[look.tilt][1])

static func fan(line:PackedVector2Array,uv:Callable)->ArrayMesh:
	var spots:=PackedVector3Array([Vector3.ZERO])
	var uvs:=PackedVector2Array([uv.call(Vector2.ZERO)])
	var ups:=PackedVector3Array([Vector3.BACK])
	var order:=PackedInt32Array()
	for i in line.size():
		spots.append(Vector3(line[i].x,line[i].y,0))
		uvs.append(uv.call(line[i]))
		ups.append(Vector3.BACK)
		order.append_array([0,i+1,(i+1)%line.size()+1])
	var parts:=[]
	parts.resize(Mesh.ARRAY_MAX)
	parts[Mesh.ARRAY_VERTEX]=spots
	parts[Mesh.ARRAY_TEX_UV]=uvs
	parts[Mesh.ARRAY_NORMAL]=ups
	parts[Mesh.ARRAY_INDEX]=order
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,parts)
	return mesh

func crop(look:Dictionary)->void:
	var shape:Array=Frames.SHAPES[look.shape]
	var see:=Frames.window(look,photo.material_override.albedo_texture.get_size())
	photo.mesh=fan(Frames.outline(look.shape),func(q:Vector2)->Vector2:
		var at:=see.position+Vector2(q.x/shape[1]+.5,.5-q.y/shape[2])*see.size
		return [at,Vector2(at.y,1.-at.x),Vector2.ONE-at,Vector2(1.-at.y,at.x)][look.turn])

func _lights(look:Dictionary,still:bool)->void:
	var line:=Frames.outline(look.shape,22)
	var bulb:=SphereMesh.new()
	bulb.radius=.011
	bulb.height=.024
	bulb.radial_segments=8
	bulb.rings=5
	var glow:=ShaderMaterial.new()
	glow.shader=Shader.new()
	glow.shader.code=LIGHTS
	glow.set_shader_parameter("still",1. if still else 0.)
	bulb.material=glow
	var many:=MultiMesh.new()
	many.transform_format=MultiMesh.TRANSFORM_3D
	many.use_colors=true
	many.mesh=bulb
	many.instance_count=line.size()
	for i in line.size():
		many.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(line[i].x*1.16,line[i].y*1.18,.030)))
		many.set_instance_color(i,Color(["#FFD36B","#F28BA6","#A9DDF5","#CFE3A0"][i%4]))
	var all:=MultiMeshInstance3D.new()
	all.multimesh=many
	add_child(all)

func _plate(look:Dictionary)->void:
	var l:=Label3D.new()
	l.text=look.words
	l.font=FONT
	l.font_size=64
	l.pixel_size=.0009
	l.outline_size=0
	l.modulate=Color("#47283c")
	var wide:=FONT.get_string_size(look.words,HORIZONTAL_ALIGNMENT_LEFT,-1,64).x*.0009
	var room_:float=Frames.SHAPES[look.shape][1]*.92
	if wide>room_:l.pixel_size*=room_/wide
	wide=minf(wide,room_)
	var at:=Vector3(0,-Frames.SHAPES[look.shape][2]*.5-.085,.050)
	l.position=at+Vector3(0,0,.006)
	l.render_priority=1
	add_child(l)
	for k in 2: # a cream plate with a coloured rim
		var line:=PackedVector2Array()
		var half:=Vector2(wide*.5+.030,.038)+Vector2.ONE*(.007 if k==0 else 0.)
		for i in 32:
			var a:=TAU*i/32.
			line.append(Vector2(sin(a),cos(a))*half.y+Vector2(signf(sin(a))*(half.x-half.y),0.))
		var plate:=MeshInstance3D.new()
		plate.mesh=fan(line,func(_q):return Vector2.ZERO)
		var tone:=StandardMaterial3D.new()
		tone.albedo_color=Color(look.c[0]) if k==0 else Color("#fffaf0")
		tone.roughness=.6
		plate.material_override=tone
		plate.position=at+Vector3(0,0,.002*k)
		add_child(plate)
