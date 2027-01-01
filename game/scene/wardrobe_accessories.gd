extends RefCounted
## Original hand-authored wearable geometry, generated in local units of the
## exact articulated character. No character model, textures or image assets
## are embedded here; every accessory is an independent one-surface mesh.
const Garments=preload("res://scene/wardrobe_garments.gd")
static var _shapes: Dictionary = {}
static var _cache: Dictionary = {}

class Builder:
	var v:=PackedVector3Array()
	var n:=PackedVector3Array()
	var c:=PackedColorArray()
	var ix:=PackedInt32Array()
	func add(m:Mesh,p:Vector3,size:Vector3,color:Color,rot:=Vector3.ZERO)->void:
		var a:=m.surface_get_arrays(0)
		var t:=Transform3D(Basis.from_euler(rot).scaled_local(size),p)
		var nom:=t.basis.inverse().transposed()
		var start:=v.size()
		for vertex in a[Mesh.ARRAY_VERTEX]:v.append(t*vertex)
		for normal in a[Mesh.ARRAY_NORMAL]:
			n.append((nom*normal).normalized())
			c.append(color)
		var ids:PackedInt32Array=a[Mesh.ARRAY_INDEX]
		if ids.is_empty():ids=PackedInt32Array(range(a[Mesh.ARRAY_VERTEX].size()))
		for k in range(0,ids.size(),3):
			var i0:=start+ids[k]
			var i1:=start+ids[k+1]
			var i2:=start+ids[k+2]
			if (v[i1]-v[i0]).cross(v[i2]-v[i0]).length_squared()>1e-18:
				ix.append_array(PackedInt32Array([i0,i1,i2]))
	func finish()->ArrayMesh:
		if ix.is_empty():return null
		var valid:=PackedInt32Array()
		# Godot uses clockwise front faces. Hand-sculpted concave silhouettes
		# are validated against their interpolated normals as they are batched.
		for k in range(0,ix.size(),3):
			var a:=ix[k];var b:=ix[k+1];var c0:=ix[k+2]
			var cross:Vector3=(v[b]-v[a]).cross(v[c0]-v[a])
			if cross.length_squared()<1e-18:continue
			var normal:Vector3=(n[a]+n[b]+n[c0]).normalized()
			if cross.dot(normal)>0.0:valid.append_array(PackedInt32Array([a,c0,b]))
			else:valid.append_array(PackedInt32Array([a,b,c0]))
		var arrays: Array=[];arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX]=v;arrays[Mesh.ARRAY_NORMAL]=n
		arrays[Mesh.ARRAY_COLOR]=c;arrays[Mesh.ARRAY_INDEX]=valid
		var mesh:=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		return mesh

static func _mesh(kind:String)->Mesh:
	if _shapes.has(kind):return _shapes[kind]
	var m:Mesh
	if kind=="ball":
		var sphere:=SphereMesh.new();sphere.radius=.5;sphere.height=1
		sphere.radial_segments=12;sphere.rings=6;m=sphere
	elif kind=="pearl":
		var sphere:=SphereMesh.new();sphere.radius=.5;sphere.height=1
		sphere.radial_segments=8;sphere.rings=4;m=sphere
	elif kind=="disk":
		var cyl:=CylinderMesh.new();cyl.top_radius=.5;cyl.bottom_radius=.5
		cyl.height=1;cyl.radial_segments=24;cyl.rings=0;m=cyl
	else:
		var box:=BoxMesh.new();box.size=Vector3.ONE;m=box
	_shapes[kind]=m
	return m

static func _s(b:Builder,p:Vector3,size:Vector3,col:Color,rot:=Vector3.ZERO,kind:="ball")->void:
	b.add(_mesh(kind),p,size,col,rot)
static func _disk(b:Builder,p:Vector3,size:Vector3,col:Color,rot:=Vector3.ZERO)->void:
	b.add(_mesh("disk"),p,size,col,rot)
static func _tube(b:Builder,pts:PackedVector3Array,r:float,col:Color,closed:=false,sides:=6)->void:
	if pts.size()<2:return
	var count:=pts.size()
	var start:=b.v.size()
	for i in range(count):
		var prev:=pts[(i-1+count)%count] if closed or i>0 else pts[i]
		var nxt:=pts[(i+1)%count] if closed or i<count-1 else pts[i]
		var dir:Vector3=(nxt-prev).normalized()
		if dir.is_zero_approx():dir=Vector3.RIGHT
		var axis:=Vector3.UP if absf(dir.dot(Vector3.UP))<.9 else Vector3.FORWARD
		var u:=dir.cross(axis).normalized()
		var v:=dir.cross(u).normalized()
		for k in range(sides):
			var angle:=TAU*k/float(sides)
			var normal:=u*cos(angle)+v*sin(angle)
			b.v.append(pts[i]+r*normal);b.n.append(normal);b.c.append(col)
	for i in range(count if closed else count-1):
		var j:=(i+1)%count
		for k in range(sides):
			var l:=(k+1)%sides
			var a:=start+i*sides+k;var q:=start+i*sides+l
			var c:=start+j*sides+k;var d:=start+j*sides+l
			b.ix.append_array(PackedInt32Array([a,c,q,q,c,d]))

static func _oval(b:Builder,center:Vector3,rx:float,ry:float,r:float,col:Color,horizontal:=false,steps:=32)->void:
	var pts:=PackedVector3Array()
	for i in range(steps):
		var t:=TAU*i/float(steps)
		pts.append(center+(Vector3(rx*cos(t),0,ry*sin(t)) if horizontal else Vector3(rx*cos(t),ry*sin(t),0)))
	_tube(b,pts,r,col,true)

static func _petals(b:Builder,p:Vector3,r:float,primary:Color,trim:Color,horizontal:=false,count:=5)->void:
	for i in range(count):
		var t:=TAU*i/float(count)
		if horizontal:
			_s(b,p+Vector3(cos(t)*r*.56,0,sin(t)*r*.56),Vector3(r*.98,r*.28,r*.53),primary,Vector3(0,-t,0),"pearl")
		else:
			_s(b,p+Vector3(cos(t)*r*.56,sin(t)*r*.56,0),Vector3(r*.98,r*.52,r*.27),primary,Vector3(0,0,t),"pearl")
	_s(b,p,Vector3(r*.66,r*.27,r*.66) if horizontal else Vector3(r*.66,r*.66,r*.31),trim,Vector3.ZERO,"pearl")

static func _bow(b:Builder,p:Vector3,w:float,primary:Color,trim:Color)->void:
	for dir in [-1,1]:
		_s(b,p+Vector3(dir*w*.29,0,0),Vector3(w*.70,w*.41,w*.23),primary,Vector3(0,0,dir*.27))
		var fold:=PackedVector3Array([p+Vector3(dir*w*.10,-w*.04,w*.12),p+Vector3(dir*w*.22,w*.035,w*.12),p+Vector3(dir*w*.35,w*.085,w*.10)])
		_tube(b,fold,w*.014,trim,false,5)
	_s(b,p+Vector3(0,0,w*.055),Vector3(w*.26,w*.36,w*.29),trim)

static func _shape_xy(kind:String,a:float)->Vector2:
	if kind=="heart":
		return Vector2(pow(sin(a),3), (13*cos(a)-5*cos(2*a)-2*cos(3*a)-cos(4*a))/16.0+.12)
	var r:=.72+.28*cos(5*(a-PI*.5))
	return Vector2(cos(a),sin(a))*r

# Puffy symmetrical silhouette viewed from +Z, rim and convex front/back.
static func _medallion(b:Builder,kind:String,p:Vector3,w:float,h:float,depth:float,main:Color,trim:Color)->void:
	var count:=40
	var profiles: Array[Vector2]=[Vector2(-.5,.22),Vector2(-.36,.71),Vector2(-.08,1),Vector2(.09,1),Vector2(.38,.72),Vector2(.5,.22)]
	var start:=b.v.size()
	for j in range(profiles.size()):
		var prof:=profiles[j]
		var prev:=profiles[maxi(j-1,0)]
		var next:=profiles[mini(j+1,profiles.size()-1)]
		for i in range(count):
			# Heart formula traces clockwise in XY; enforce matching order.
			var a:=TAU*i/count*(1 if kind=="heart" else -1)
			var edge:=_shape_xy(kind,a)*Vector2(w*.5,h*.5)
			var tangent:=(_shape_xy(kind,a+.001)-_shape_xy(kind,a-.001))*Vector2(w*.5,h*.5)*(1 if kind=="heart" else -1)
			var along:=Vector3(edge.x*(next.y-prev.y),edge.y*(next.y-prev.y),depth*(next.x-prev.x))
			var normal:=Vector3(tangent.x,tangent.y,0).cross(along).normalized()
			# On the right edge, clockwise tangent points down, so negate.
			normal=-normal
			b.v.append(p+Vector3(edge.x*prof.y,edge.y*prof.y,prof.x*depth))
			b.n.append(normal);b.c.append(main)
	for j in range(profiles.size()-1):
		for i in range(count):
			var k:=(i+1)%count
			var a:=start+j*count+i;var v:=start+j*count+k
			var c:=start+(j+1)*count+i;var d:=start+(j+1)*count+k
			b.ix.append_array(PackedInt32Array([a,v,c,v,d,c]))
	# Closed inset center fans; use normal directions matching glossy cushion.
	for side in [-1,1]:
		var pole:=b.v.size();b.v.append(p+Vector3(0,0,depth*.5*side));b.n.append(Vector3(0,0,side));b.c.append(main)
		var row:=start if side<0 else start+(profiles.size()-1)*count
		for i in range(count):
			var j:=(i+1)%count
			if side>0:b.ix.append_array(PackedInt32Array([pole,row+i,row+j]))
			else:b.ix.append_array(PackedInt32Array([pole,row+j,row+i]))
	var rim:=PackedVector3Array()
	for i in range(count):
		var a:=TAU*i/count
		var q:=_shape_xy(kind,a)*Vector2(w*.5,h*.5)*.996
		rim.append(p+Vector3(q.x,q.y,depth*.08))
	_tube(b,rim,.008,trim,true,6)
	for i in range(0,count,3):
		var a:=rim[i]+Vector3(0,0,.008)
		var v:=rim[(i+1)%count]+Vector3(0,0,.008)
		_tube(b,PackedVector3Array([a.lerp(v,.12),a.lerp(v,.79)]),.0035,trim.lightened(.20),false,5)

static func _cape(b:Builder,primary:Color,trim:Color)->void:
	# Cloth lies over the torso's rear shell, not the face, berry or paws.
	var count:=36;var levels:=8;var start:=b.v.size()
	for j in range(levels):
		var s:=float(j)/(levels-1)
		for i in range(count):
			var t:=PI+PI*i/float(count-1)
			# Exact seated torso: center y=-.42,z=-.56; ellipsoid
			# radii .72,.57,.53 in the anchor's model units. Ease a notch
			# above the separate cotton tail at rear center.
			var tail_notch:=exp(-pow((t-PI*1.5)/.30,2.0))
			var hem:= -.69+.40*tail_notch+.026*cos(t*12.0)
			var y:=lerpf(-.075,hem,s)
			var ellipsoid:=sqrt(maxf(.14,1.0-pow((y+.42)/.57,2.0)))
			var ripple:=.012*sin(t*10.0)*s
			var x:=(.72*ellipsoid+.055+ripple)*cos(t)
			var z:=-.56+(.53*ellipsoid+.055+ripple)*sin(t)
			b.v.append(Vector3(x,y,z))
			b.n.append(Vector3(cos(t),.10,sin(t)).normalized())
			b.c.append(primary.lightened(.045*cos(t*6.0)))
	for j in range(levels-1):
		for i in range(count-1):
			var a:=start+j*count+i;var q:=a+1;var c:=a+count;var d:=c+1
			b.ix.append_array(PackedInt32Array([a,q,c,q,d,c]))
	for row in [0,levels-1]:
		var seam:=PackedVector3Array()
		for i in range(count):seam.append(b.v[start+row*count+i])
		_tube(b,seam,.019,trim,false,7)
	for sign in [-1,1]:
		var seam:=PackedVector3Array()
		for row in range(levels):seam.append(b.v[start+row*count+(0 if sign<0 else count-1)])
		_tube(b,seam,.014,trim,false,6)
		_bow(b,Vector3(sign*.635,-.16,-.35),.19,trim,primary)

# Both head garments sit on the measured convex hood between ear roots.
# The little sleep bonnet follows the hood surface, while the lace sunbonnet
# flares out over the forehead with a shaped visor.
static func _hood_y(x:float,z:float)->float:
	return -.98+.96*sqrt(maxf(.02,1-pow(x/1.36,2.0)-pow(z/.82,2.0)))

static func _hat_canopy(b:Builder,primary:Color,trim:Color,sun:bool)->void:
	var count:=36;var rows:=6
	var p0:=Vector3(.13,0,.18)
	var start:=b.v.size()
	var rim:=PackedVector3Array();var binding:=PackedVector3Array()
	for j in range(rows+1):
		var f:=lerpf(.024,1.0,j/float(rows))
		for i in count:
			var a:=TAU*i/count;var ripple:float=(.012 if sun else .023)*cos(a*8)*f
			var x:=p0.x+(.36+ripple if sun else .30+ripple)*sin(a)*f
			var z:=p0.z+(.26+(.14 if sun else .035)*maxf(0,cos(a)))*cos(a)*f
			var y:=_hood_y(x,z)+.026+.156*(1-f*f)
			if sun:y+=.046*f*f
			var norm:=Vector3(.25*sin(a)*f,1,.40*cos(a)*f).normalized()
			b.v.append(Vector3(x,y,z));b.n.append(norm);b.c.append(trim if sun and f>.76 else primary.lightened(.04*cos(a*8)*f))
			if j==rows:rim.append(Vector3(x,y,z))
			if j==rows-1:binding.append(Vector3(x,y+.013,z))
	for j in rows:
		for i in count:
			var a:=start+j*count+i;var q:=start+j*count+(i+1)%count
			b.ix.append_array(PackedInt32Array([a,q,a+count,q,q+count,a+count]))
	# Close the tiny first ring rather than exposing a pinhole of the old hood.
	var cap:=b.v.size()
	b.v.append(Vector3(p0.x,_hood_y(p0.x,p0.z)+.182,p0.z))
	b.n.append(Vector3.UP);b.c.append(primary)
	for i in count:b.ix.append_array(PackedInt32Array([cap,start+i,start+(i+1)%count]))
	_tube(b,rim,.013,trim,true,7)
	_tube(b,binding,.010,primary if sun else trim,true,6)
	if sun:
		for i in range(0,count,3):
			_s(b,rim[i]+Vector3(0,.009,0),Vector3(.060,.026,.052),trim,Vector3.ZERO,"pearl")
		_bow(b,Vector3(p0.x+.30,_hood_y(p0.x+.30,.23)+.09,.20),.18,primary,trim)
	else:
		# Sculpted cloud cushion crowning the cap, small tucked crescent charm.
		for i in 3:
			var x:=p0.x+(i-1)*.087
			_s(b,Vector3(x,.17+.028*sin(i*PI/2),p0.z),Vector3(.13,.103,.115),trim,Vector3.ZERO,"pearl")
		var moon:=PackedVector3Array()
		for i in 14:
			var a:=TAU*i/17+.40
			moon.append(Vector3(p0.x+.077*cos(a),_hood_y(p0.x,.41)+.101+.056*sin(a),.419))
		_tube(b,moon,.010,trim,false,6)

static func _padded_envelope(b:Builder,p:Vector3,primary:Color,trim:Color)->void:
	# Rounded sewn rectangular bag body; raked front seams with a flap and
	# sealing heart raised above the face, not floating in front of it.
	var outline:=PackedVector3Array()
	var start:=b.v.size();var count:=32
	var profile:=[Vector2(-.044,.73),Vector2(-.029,1),Vector2(.050,1),Vector2(.068,.91)]
	for j in range(profile.size()):
		for i in count:
			var t:=TAU*i/count
			var x:=.179*signf(cos(t))*pow(absf(cos(t)),.44)
			var y:=.134*signf(sin(t))*pow(absf(sin(t)),.44)
			b.v.append(p+Vector3(x*profile[j].y,y*profile[j].y,profile[j].x))
			b.n.append(Vector3(cos(t)*.61,sin(t)*.61,-.5 if j<2 else .6).normalized())
			b.c.append(primary if j<2 else trim)
			if j==2:outline.append(p+Vector3(x,y,.055))
	for j in range(profile.size()-1):
		for i in count:
			var k:=start+j*count+i;var q:=start+j*count+(i+1)%count
			b.ix.append_array(PackedInt32Array([k,q,k+count,q,q+count,k+count]))
	for j in [0,3]:
		var middle:=b.v.size()
		b.v.append(p+Vector3(0,0,profile[j].x));b.n.append(Vector3(0,0,-1 if j==0 else 1));b.c.append(primary if j==0 else trim)
		for i in count:
			b.ix.append_array(PackedInt32Array([middle,start+j*count+i,start+j*count+(i+1)%count]))
	_tube(b,outline,.008,primary,true,6)
	for sg in [-1,1]:
		_tube(b,PackedVector3Array([p+Vector3(sg*.15,.108,.070),p+Vector3(sg*.072,.044,.073),p+Vector3(0,-.017,.075)]),.010,primary,false,6)
		_tube(b,PackedVector3Array([p+Vector3(sg*.15,-.102,.069),p+Vector3(sg*.076,-.052,.071),p+Vector3(0,-.017,.075)]),.007,primary,false,6)
	_medallion(b,"heart",p+Vector3(0,-.01,.083),.102,.093,.025,primary,trim)

static func _collar_new(b:Builder,primary:Color,trim:Color,shawl:bool)->void:
	# Curved shoulder piece in Hood_ties coordinate system. The cloth avoids
	# the central front strawberry. Rear hem short enough to coexist with dress.
	var count:=32;var rows:=4
	for sg in [-1,1]:
		var start:=b.v.size()
		var seam:=PackedVector3Array();var inset:=PackedVector3Array()
		for j in range(rows+1):
			var s:=j/float(rows)
			for i in count:
				var a:=lerpf(.38,PI,i/float(count-1))
				var y:=lerpf(-.081,-.265-.042*cos(a*7) if shawl else -.22,s)
				var ell:=sqrt(maxf(.14,1-pow((y+.42)/.57,2.0)))
				var pos:=Vector3(sg*(.72*ell+.052+.018*s)*sin(a),y,-.56+(.53*ell+.058+.023*s)*cos(a))
				var norm:=Vector3(sg*sin(a),.21,cos(a)).normalized()
				b.v.append(pos);b.n.append(norm);b.c.append(primary.lerp(trim,.16+.19*cos(a*7)*s if shawl else .03))
				if j==rows:seam.append(pos)
				if j==rows-1:inset.append(pos+norm*.006)
		for j in rows:
			for i in range(count-1):
				var k:=start+j*count+i;b.ix.append_array(PackedInt32Array([k,k+1,k+count,k+1,k+count+1,k+count]))
		_tube(b,seam,.014,trim,false,5)
		_tube(b,inset,.008,trim,false,5)
		if shawl:
			for i in [5,11,17,23,29]:
				_s(b,seam[i]+Vector3(0,-.015,.008),Vector3(.08,.069,.041),trim,Vector3.ZERO,"pearl")
		else:
			_bow(b,Vector3(sg*.60,-.13,-.26),.155,trim,primary)

static func _template(slot:String,choice:String,primary:Color,trim:Color)->ArrayMesh:
	# Bound the cache: user can pick arbitrary colors. Templates are immutable.
	var key:="%s/%s/%s/%s"%[slot,choice,primary.to_html(false),trim.to_html(false)]
	if _cache.has(key):return _cache[key]
	var b:=Builder.new()
	match choice:
		"berry_market_apron","picnic_check_dress","moonbeam_bed_jacket","tulip_tea_frock","almond_bakery_pinafore","ribbon_ballet_tutu","rain_garden_coat","sailor_day_dress","cloud_sleep_set","photo_booth_gown":
			if slot!="dress" or not Garments.build(b,choice,primary,trim):return null
		"cloud_sleep_cap":
			_hat_canopy(b,primary,trim,false)
		"lace_sunbonnet":
			_hat_canopy(b,primary,trim,true)
		"almond_biscuit_brooch":
			# Scalloped sandwich biscuit with almond glaze and little almond slivers.
			var p:=Vector3(0,.031,.265)
			_disk(b,p,Vector3(.34,.078,.282),primary.darkened(.12),Vector3(PI/2,0,0))
			_disk(b,p+Vector3(0,0,.026),Vector3(.323,.016,.267),trim,Vector3(PI/2,0,0))
			_disk(b,p+Vector3(0,0,.044),Vector3(.310,.034,.252),primary,Vector3(PI/2,0,0))
			_oval(b,p+Vector3(0,0,.061),.139,.109,.009,trim,false,24)
			for i in 12:
				var a:=TAU*i/12
				_s(b,p+Vector3(.145*cos(a),.110*sin(a),.025),Vector3(.050,.049,.061),primary,Vector3.ZERO,"pearl")
			for i in 6:
				var a:=TAU*i/6+.15
				_s(b,p+Vector3(.063*cos(a),.052*sin(a),.065),Vector3(.049,.022,.014),trim,Vector3(0,0,a+.5),"pearl")
			_s(b,p+Vector3(0,0,.065),Vector3(.035,.032,.020),Color("#E3AB89"),Vector3.ZERO,"pearl")
		"butterfly_ribbon":
			var p:=Vector3(0,.04,.278)
			for sg in [-1,1]:
				_s(b,p+Vector3(sg*.090,.055,0),Vector3(.210,.141,.068),primary,Vector3(0,0,sg*.55))
				_s(b,p+Vector3(sg*.080,-.058,.010),Vector3(.153,.098,.065),trim,Vector3(0,0,-sg*.49))
				var stitch:=PackedVector3Array([p+Vector3(sg*.025,.035,.030),p+Vector3(sg*.104,.083,.035),p+Vector3(sg*.150,.115,.022)])
				_tube(b,stitch,.009,trim,false,5)
				_tube(b,PackedVector3Array([p+Vector3(sg*.010,.054,.02),p+Vector3(sg*.025,.126,.02),p+Vector3(sg*.054,.148,.02)]),.005,trim,false,6)
				_s(b,p+Vector3(sg*.054,.148,.020),Vector3(.030,.030,.030),trim,Vector3.ZERO,"pearl")
				_s(b,p+Vector3(sg*.122,.058,.034),Vector3(.041,.031,.013),trim,Vector3(0,0,sg*.55),"pearl")
			_s(b,p+Vector3(0,0,.044),Vector3(.051,.153,.048),trim)
		"shell_macaron_purse":
			var p:=Vector3(.012,-.023,.195)
			_s(b,p+Vector3(0,0,-.021),Vector3(.350,.302,.112),primary)
			_s(b,p+Vector3(0,0,.032),Vector3(.345,.296,.057),trim)
			_s(b,p+Vector3(0,0,.063),Vector3(.317,.281,.079),primary)
			_oval(b,p+Vector3(0,-.005,.072),.157,.133,.009,trim,false,28)
			for i in range(7):
				var a:float=PI*.15+PI*.70*i/6
				var start:=p+Vector3(.016*cos(a),-.095,.101)
				var upper:=p+Vector3(.104*cos(a),.121*sin(a),.101)
				_tube(b,PackedVector3Array([start,start.lerp(upper,.50)+Vector3(0,0,.008),upper]),.007,trim,false,6)
			for x in [-.075,.075]:_oval(b,p+Vector3(x,.167,.019),.039,.056,.010,trim,false,16)
			_s(b,p+Vector3(0,-.085,.113),Vector3(.052,.042,.025),Color("#D5B477"),Vector3.ZERO,"pearl")
		"love_letter_pouch":
			var p:=Vector3(.013,-.02,.203)
			_padded_envelope(b,p,primary,trim)
		"sailor_lace_collar":
			_collar_new(b,primary,trim,false)
		"cloud_shawl":
			_collar_new(b,primary,trim,true)
		"candy_daisy_cuff","ribbon_bell_cuff":
			var sg:float=-1.0 if slot=="wrist_left" else 1.0
			var a:=PackedVector3Array();var q:=PackedVector3Array()
			for i in 30:
				var t:=TAU*i/30
				a.append(Vector3(.235*cos(t),.236*sin(t),.035))
				q.append(Vector3(.239*cos(t),.239*sin(t),.111))
			_tube(b,a,.020,primary,true,7);_tube(b,q,.013,trim,true,6)
			for i in 12:
				var t:=TAU*i/12
				_s(b,Vector3(.238*cos(t),.240*sin(t),.077),Vector3(.050,.050,.079),primary if i%2 else trim,Vector3.ZERO,"pearl")
			if choice=="candy_daisy_cuff":
				_petals(b,Vector3(sg*.26,.002,.123),.094,trim,Color("#DFB06B"),false)
				_s(b,Vector3(sg*.26,.002,.159),Vector3(.041,.041,.032),primary,Vector3.ZERO,"pearl")
			else:
				_bow(b,Vector3(sg*.247,.015,.127),.167,primary,trim)
				_s(b,Vector3(sg*.25,-.075,.134),Vector3(.072,.086,.073),trim,Vector3.ZERO,"pearl")
				_disk(b,Vector3(sg*.25,-.106,.134),Vector3(.065,.014,.062),trim.darkened(.21))
		"moonfelt_patch":
			_s(b,Vector3.ZERO,Vector3(.215,.210,.046),primary)
			_oval(b,Vector3(0,0,.021),.100,.098,.007,trim,false,28)
			var cres:=PackedVector3Array()
			for i in range(19):
				var t:=.22+PI*1.47*i/18
				cres.append(Vector3(.062*cos(t)-.009,.073*sin(t),.027))
			_tube(b,cres,.014,trim,false,7)
			for p in [Vector3(.035,.033,.029),Vector3(.046,-.015,.028)]:
				_s(b,p,Vector3(.023,.023,.018),trim,Vector3.ZERO,"pearl")
		"berry_ribbon_patch":
			_s(b,Vector3.ZERO,Vector3(.198,.184,.046),primary)
			_oval(b,Vector3(0,-.007,.024),.091,.078,.006,trim,false,24)
			_s(b,Vector3(0,-.045,.030),Vector3(.135,.099,.025),primary.darkened(.09),Vector3.ZERO,"pearl")
			for i in range(5):
				var t:=float(i-2)*.43
				_s(b,Vector3(.043*sin(t),.035+.025*cos(t),.029),Vector3(.079,.029,.016),Color("#95B18A"),Vector3(0,0,t+PI*.38),"pearl")
			for p in [Vector3(-.032,-.014,.043),Vector3(.033,-.018,.043),Vector3(.004,-.058,.045)]:
				_s(b,p,Vector3(.016,.024,.010),trim,Vector3.ZERO,"pearl")
			_bow(b,Vector3(.041,.066,.031),.079,trim,primary)
		"berry_beret":
			var center:=Vector3(.09,.020,.055)
			_disk(b,center+Vector3(0,-.012,0),Vector3(.53,.059,.45),trim)
			_s(b,center+Vector3(0,.073,0),Vector3(.68,.218,.57),primary)
			_oval(b,center+Vector3(0,.046,0),.325,.269,.010,trim,true)
			for i in range(4):
				var a:=TAU*i/4.0
				_s(b,center+Vector3(.083*cos(a),.164,.083*sin(a)),Vector3(.155,.040,.059),Color("#86B59A"),Vector3(0,-a,0))
			_s(b,center+Vector3(0,.194,0),Vector3(.047,.049,.047),trim)
			for i in range(9):
				var a:=TAU*i/9.0+.17
				_s(b,center+Vector3(.231*cos(a),.146,.181*sin(a)),Vector3(.024,.014,.037),trim,Vector3(0,-a,0),"pearl")
		"flower_crown":
			var arc:=PackedVector3Array()
			for i in range(19):
				var t:=PI*.10+PI*.8*i/18.0
				var x:=.47*cos(t)+.055
				var z:=.29+.080*sin(t)
				# Original hood is an ellipsoid 1.36 x .96 x .82, centered
				# at y=-.98 relative to the existing Head/hat attachment.
				var y:=-.98+.96*sqrt(maxf(0.0,1.0-pow(x/1.36,2.0)-pow(z/.82,2.0)))+.015
				arc.append(Vector3(x,y,z))
			_tube(b,arc,.027,Color("#86B59A"),false,8)
			for i in [2,6,10,14,17]:
				var p:=arc[i]+Vector3(0,.014,.020)
				_petals(b,p,.105 if i!=10 else .125,primary if i%2==0 else trim,Color("#E2B665"),false)
				_s(b,p+Vector3(.064,-.043,.014),Vector3(.12,.052,.028),Color("#86B59A"),Vector3(0,0,-.48))
		"lace_bow":
			# A detachable rosette overlay: the original embroidered bow stays.
			_oval(b,Vector3(0,.035,.239),.167,.131,.014,trim)
			for i in range(10):
				var t:=TAU*i/10
				_s(b,Vector3(.151*cos(t),.035+.114*sin(t),.249),Vector3(.067,.045,.036),trim,Vector3(0,0,t),"pearl")
			_bow(b,Vector3(0,.035,.274),.29,primary,trim)
			_s(b,Vector3(0,.03,.318),Vector3(.064,.064,.042),Color("#F0D4A6"),Vector3.ZERO,"pearl")
		"star_bow":
			_medallion(b,"star",Vector3(0,.033,.267),.31,.31,.095,primary,trim)
			_s(b,Vector3(0,.03,.320),Vector3(.064,.064,.029),trim,Vector3.ZERO,"pearl")
			for i in range(3):
				_s(b,Vector3(0,-.132-i*.052,.258),Vector3(.045,.052,.036),trim,Vector3.ZERO,"pearl")
			_medallion(b,"heart",Vector3(0,-.305,.262),.125,.117,.049,primary,trim)
		"heart_pouch":
			_medallion(b,"heart",Vector3(.012,-.026,.193),.345,.342,.122,primary,trim)
			_oval(b,Vector3(.014,.147,.129),.066,.055,.011,trim)
			_bow(b,Vector3(.013,.073,.260),.17,trim,primary)
		"blossom_satchel":
			_s(b,Vector3(.016,-.016,.191),Vector3(.338,.301,.132),primary)
			_oval(b,Vector3(.016,-.016,.245),.143,.127,.012,trim)
			_petals(b,Vector3(.016,-.016,.268),.108,trim,Color("#E2B665"))
			for x in [-.10,.10]:_oval(b,Vector3(x,.144,.145),.034,.048,.009,trim)
		"petal_collar":
			for sign in [-1,1]:
				var arc:=PackedVector3Array()
				for i in range(13):
					var t:=float(i)/12
					arc.append(Vector3(sign*(.30+.42*t),-.060-.105*t,-.25+.29*t))
				_tube(b,arc,.038,trim,false,8)
				for i in range(2,13,2):
					var p:=arc[i]+Vector3(0,-.063,.032)
					_s(b,p,Vector3(.149,.128,.070),primary,Vector3(0,0,-sign*.32),"pearl")
					_s(b,p+Vector3(0,.003,.038),Vector3(.032,.044,.017),trim,Vector3.ZERO,"pearl")
				_bow(b,Vector3(sign*.67,-.165,.083),.18,trim,primary)
		"ribbon_cape":
			_cape(b,primary,trim)
		"hood_heart","hood_star":
			# Thin quilted removable patch, in its own face plane; positioned
			# relative to the measured right upper hood surface in create().
			_medallion(b,"heart" if choice=="hood_heart" else "star",Vector3.ZERO,.223,.214,.037,primary,trim)
			var core:=Vector3(0,0,.024)
			if choice=="hood_heart":
				_s(b,core,Vector3(.031,.031,.012),trim,Vector3.ZERO,"pearl")
			else:
				_petals(b,core,.044,trim,primary)
		"pearl_bracelet","flower_bracelet":
			_oval(b,Vector3(0,0,.060),.234,.236,.012,trim)
			for i in range(12):
				var a:=TAU*i/12.0
				_s(b,Vector3(.236*cos(a),.236*sin(a),.066),Vector3(.055,.055,.055),trim if i%3 else primary,Vector3.ZERO,"pearl")
			var side:float=-1.0 if slot=="wrist_left" else 1.0
			if choice=="flower_bracelet":
				_petals(b,Vector3(side*.257,.006,.117),.095,primary,trim)
			else:
				_medallion(b,"heart",Vector3(side*.258,.003,.110),.121,.117,.053,primary,trim)
		_:
			return null
	var mesh:=b.finish()
	if _cache.size()>=32:_cache.clear()
	_cache[key]=mesh
	return mesh

static func create(slot:String,choice:String,primary:Color,trim:Color)->Node3D:
	var mesh:=_template(slot,choice,primary,trim)
	if mesh==null:return null
	var item:=Node3D.new()
	item.name="Equipped_"+slot
	item.set_meta("wardrobe_slot",slot);item.set_meta("wardrobe_choice",choice)
	var part:=MeshInstance3D.new();part.name="WearableSurface"
	part.mesh=mesh
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.roughness=.93;mat.metallic_specular=.19
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	part.material_override=mat
	if slot=="sticker":
		# GLB upper hood sample near x=.58,y=-.30 has z≈.45 in Head/hat
		# space. Its outward normal is approximately (.52,.91,1). Patch
		# lies flush along the tangent rather than floating in front of face.
		var normal:=Vector3(.52,.91,1).normalized()
		part.transform=Transform3D(Basis.looking_at(-normal,Vector3.UP),Vector3(.58,-.30,.451)+normal*.014)
	item.add_child(part)
	return item
