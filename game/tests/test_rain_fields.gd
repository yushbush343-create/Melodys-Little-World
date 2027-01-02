extends SceneTree
const Weather=preload("res://play/weather.gd")
var checks:=0
var failed:=0
func _init()->void:run.call_deferred()
func ck(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		failed+=1;print("FAIL ",msg)
func run()->void:
	for size in [Vector2(.6,.8),Vector2(3.4,2.48),Vector2(8.8,7.88)]:
		for still in [false,true]:
			for splash in [false,true]:
				var count:int=46 if splash else (82 if size.x<1. else 150)
				var f:=Weather.RainField.new(size,count,splash,still)
				root.add_child(f)
				ck(f._count==count and f._vertices.size()==f._base_vertices.size()*count and f._indices.size()==f._base_indices.size()*count and f._batch.get_surface_count()==1,"all original drops")
				ck(f._base_mesh is SphereMesh if splash else f._base_mesh is CapsuleMesh,"exact real weather shape")
				ck(not f.is_processing() if still else f.is_processing(),"same quiet setting")
				var before:=f._pose(0)
				for sample in 60:
					for i in count:
						var tr:=f._pose(i);var scale:=tr.basis.get_scale();var pos:=tr.origin
						ck(tr.is_finite(),"finite")
						ck((scale.x>=.0139 and scale.x<=.0241 if splash else is_equal_approx(scale.x,1.)) and scale.is_equal_approx(Vector3.ONE*scale.x),"exact physical size")
						ck(absf(pos.x)<=size.x+.2 and absf(pos.z)<=size.y+.2,"bounded emitter region")
						ck(pos.y>=.0069 and pos.y<=.092 if splash else pos.y>=-3.70 and pos.y<=.1001,"bounded height")
					f._process(1./60.)
				if still:ck(f._pose(0).is_equal_approx(before),"quiet frozen")
				else:ck(not f._pose(0).is_equal_approx(before),"ordinary weather moves")
				root.remove_child(f);f.free()
	print("RAIN_FIELD_GEOMETRY checks=%d failed=%d"%[checks,failed])
	quit(1 if failed else 0)
