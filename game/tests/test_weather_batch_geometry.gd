extends SceneTree
const Weather=preload("res://play/weather.gd")
var checks:=0
var bad:=0
func _initialize()->void:run.call_deferred()
func ck(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		bad+=1
		if bad<=20:print("FAIL ",label)
func run()->void:
	for extent in [Vector2(.6,.8),Vector2(3.4,2.48),Vector2(8.8,7.88)]:
		for still in [false,true]:
			for mode in ["rain","splash","snow"]:
				var splash:bool=mode=="splash"
				var snow:bool=mode=="snow"
				var count:int=46 if splash else (82 if extent.x<1. else 150)
				var f:=Weather.RainField.new(extent,count,splash,still,snow,5. if extent.x<1. else 24.)
				root.add_child(f)
				ck(f._count==count and f._vertices.size()==f._base_vertices.size()*count and f._indices.size()==f._base_indices.size()*count,"every original primitive retained")
				ck(f._base_mesh is SphereMesh if splash or snow else f._base_mesh is CapsuleMesh,"exact shape")
				ck(f.mesh is ArrayMesh and f._batch.get_surface_count()==1,"single noninstanced actual mesh")
				ck(not f.is_processing() if still else f.is_processing(),"unchanged quiet mode")
				var format:int=f.mesh.surface_get_format(0)
				ck(RenderingServer.mesh_surface_get_format_vertex_stride(format,f._vertices.size())==12,"exact 12 byte Vec3 vertex stream")
				ck(RenderingServer.mesh_surface_get_format_offset(format,f._vertices.size(),Mesh.ARRAY_VERTEX)==0,"vertex offset zero")
				ck(f._vertices.to_byte_array().size()==f._vertices.size()*12,"full vertex buffer byte count")
				var pre:=f._pose(0)
				for frame in 60:
					for i in count:
						var t:=f._pose(i)
						var v:=t.basis.get_scale()
						ck(t.is_finite(),"finite")
						ck((v.x>=.0179 and v.x<=.0451 if snow else (v.x>=.0139 and v.x<=.0241 if splash else is_equal_approx(v.x,1.))) and v.is_equal_approx(Vector3.ONE*v.x),"physical size")
						var margin:=1.7 if snow else .2
						ck(absf(t.origin.x)<=extent.x+margin and absf(t.origin.z)<=extent.y+margin,"bounded emitter")
						ck(t.origin.y>=-4.1 and t.origin.y<=.1001 if snow else (t.origin.y>=.0069 and t.origin.y<=.092 if splash else t.origin.y>=-3.70 and t.origin.y<=.1001),"bounded height")
						var base:=i*f._base_vertices.size()
						ck(f._vertices[base].is_equal_approx(t*f._base_vertices[0]),"first exact transformed vertex")
						ck(f._vertices[base+f._base_vertices.size()-1].is_equal_approx(t*f._base_vertices[-1]),"last exact transformed vertex")
						ck(f._indices[i*f._base_indices.size()]==base+f._base_indices[0],"unaltered primitive topology")
					f._process(1./60.)
				ck(f._pose(0).is_equal_approx(pre) if still else not f._pose(0).is_equal_approx(pre),"unchanged motion/still")
				root.remove_child(f);f.free()
	print("WEATHER_BATCH_GEOMETRY checks=",checks," failed=",bad)
	quit(0 if bad==0 else 1)
