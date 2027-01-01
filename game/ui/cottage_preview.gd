extends RefCounted
## Orthographic CPU thumbnails use the same batched mesh vertices as placement.
## Works offline and under the headless renderer, without an extra viewport.
const Catalog=preload("res://scene/catalog.gd")
const SIZE=80
static var VIEW := Vector3(.57,.55,1).normalized()
static var RIGHT := Vector3.UP.cross(VIEW).normalized()
static var DOWN := RIGHT.cross(VIEW)
static var SUN := Vector3(-.45,.83,.36).normalized()

static func render(id:String)->Image:
	var d=Catalog.get_def(id)
	var model=Catalog.create(id)
	var image=Image.create(SIZE,SIZE,false,Image.FORMAT_RGBA8)
	var depth=PackedFloat32Array()
	depth.resize(SIZE*SIZE)
	depth.fill(-INF)
	var box=Vector3(d.size.x,d.height,d.size.y)
	var scale=72.0/maxf(box.dot(RIGHT.abs()),box.dot(DOWN.abs()))
	for mesh in model.get_children():
		if not mesh is MeshInstance3D:continue
		var data=mesh.mesh.surface_get_arrays(0)
		var points=PackedVector3Array()
		var colors=PackedColorArray()
		var index:PackedInt32Array=data[Mesh.ARRAY_INDEX]
		for i in data[0].size():
			var p:Vector3=data[0][i]-Vector3.UP*d.height*.5
			points.append(Vector3(40+RIGHT.dot(p)*scale,40+DOWN.dot(p)*scale,VIEW.dot(p)))
			var c:Color=data[Mesh.ARRAY_COLOR][i]
			var light=.69+.37*maxf(0,SUN.dot(data[Mesh.ARRAY_NORMAL][i]))
			colors.append(Color(c.r*light,c.g*light,c.b*light))
		for i in range(0,index.size(),3):
			var a=points[index[i]]
			var b=points[index[i+1]]
			var c=points[index[i+2]]
			var u=b-a
			var v=c-a
			var det=u.x*v.y-v.x*u.y
			if absf(det)<.0001:continue
			var low=a.min(b).min(c)
			var high=a.max(b).max(c)
			var start=maxi(0,ceili(low.x))
			var stop=mini(SIZE,floori(high.x)+1)
			for y in range(maxi(0,ceili(low.y)),mini(SIZE,floori(high.y)+1)):
				for x in range(start,stop):
					var j=((x-a.x)*v.y-(y-a.y)*v.x)/det
					var k=((y-a.y)*u.x-(x-a.x)*u.y)/det
					if j<0 or k<0 or j+k>1:continue
					var z=a.z+j*u.z+k*v.z
					if z<=depth[y*SIZE+x]:continue
					depth[y*SIZE+x]=z
					image.set_pixel(x,y,colors[index[i]]*(1-j-k)+colors[index[i+1]]*j+colors[index[i+2]]*k)
	model.free()
	return image
