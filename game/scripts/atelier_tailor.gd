extends RefCounted
## Sews the pieces named in scene/atelier_designs.gd. Metres, in the space of
## model 21's joints; +Z is her front. make_atelier_shared.gd saves the result.
var piece:Node3D
var feet:Dictionary={} # "L"/"R" -> TriangleMesh in her foot joint's space
var node:Node3D
var at:=Transform3D.IDENTITY
var cloth:Dictionary={}
var rng:=RandomNumberGenerator.new()
var _geo:Dictionary={}

# --- cloth and meshes ------------------------------------------------------
func start(colors:Dictionary)->Node3D:
	piece=Node3D.new()
	node=null
	rng.seed=7
	cloth={}
	for part in colors:cloth[part]=_material(part,Color(colors[part]))
	return piece

func _material(part:String,color:Color)->StandardMaterial3D:
	var m:=StandardMaterial3D.new()
	m.resource_name=part
	m.albedo_color=color
	m.roughness=.82
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	match part.get_slice(" ",0):
		"Satin":m.roughness=.36
		"Gold","Silver":
			m.roughness=.28
			m.metallic=.25
		"Pearl","Porcelain","Candy","Cherry","Shiny":m.roughness=.18
		"Fluff","Velvet","Pompoms":
			m.roughness=1.
			m.rim_enabled=true
			m.rim=.12
		"Glass":
			m.roughness=.08
			m.albedo_color.a=.62
			m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		"Glow":
			m.emission_enabled=true
			m.emission=color
			m.emission_energy_multiplier=.45
	if part=="Glow light":
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m.emission_enabled=false
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
		m.billboard_keep_scale=true
		m.albedo_color.a=.6
		var fade:=GradientTexture2D.new()
		fade.gradient=Gradient.new()
		fade.gradient.offsets=PackedFloat32Array([0.,.45,1.])
		fade.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.45),Color(1,1,1,0)])
		fade.fill=GradientTexture2D.FILL_RADIAL
		fade.fill_from=Vector2(.5,.5)
		fade.fill_to=Vector2(.5,0.)
		fade.width=128
		fade.height=128
		m.albedo_texture=fade
	return m

## Everything sewn next hangs from this joint; a flap swings about its pivot.
func on(joint:String,flap:="",pivot:=Vector3.ZERO)->void:
	finish()
	at=Transform3D.IDENTITY
	node=piece.get_node_or_null(joint)
	if node==null:
		node=Node3D.new()
		node.name=joint
		piece.add_child(node)
	if not flap.is_empty():
		var swing:=Node3D.new()
		swing.name=flap
		swing.position=pivot
		node.add_child(swing)
		node=swing

func finish()->void:
	for part in _geo:
		var g:Array=_geo[part]
		var a:=[]
		a.resize(Mesh.ARRAY_MAX)
		var normals:PackedVector3Array=g[1]
		for i in normals.size():normals[i]=normals[i].normalized() if normals[i].length_squared()>1e-20 else Vector3.UP
		# A 0.03 mm grid no eye can see lets the files pack much smaller.
		var spots:PackedVector3Array=g[0]
		for i in spots.size():spots[i]=spots[i].snappedf(1./32768.)
		a[Mesh.ARRAY_VERTEX]=spots
		a[Mesh.ARRAY_NORMAL]=normals
		a[Mesh.ARRAY_INDEX]=g[2]
		var mesh:=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,[],{},Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		mesh.surface_set_material(0,cloth[part])
		_hang(mesh)
	_geo.clear()

func _hang(mesh:Mesh)->MeshInstance3D:
	var out:=MeshInstance3D.new()
	out.mesh=mesh
	out.layers=2
	node.add_child(out)
	return out

func light(size:float,where:Vector3)->void:
	var quad:=QuadMesh.new()
	quad.size=Vector2(size,size)
	quad.material=cloth["Glow light"]
	var out:=_hang(quad)
	out.position=where
	out.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# --- shapes ----------------------------------------------------------------
# A sheet of points. Normals follow the winding, so either side lights right.
func sheet(part:String,rows:Array,wrap:=true)->void:
	if not _geo.has(part):_geo[part]=[PackedVector3Array(),PackedVector3Array(),PackedInt32Array()]
	var g:Array=_geo[part]
	var base:int=g[0].size()
	var n:int=rows[0].size()
	var v:=PackedVector3Array()
	var idx:=PackedInt32Array()
	for row in rows:
		for p in row:v.append(at*p)
	var normal:=PackedVector3Array()
	normal.resize(v.size())
	for i in rows.size()-1:
		for j in (n if wrap else n-1):
			var a:=i*n+j
			var b:=i*n+(j+1)%n
			for t in [[a,b,a+n],[b,b+n,a+n]]:
				var up:Vector3=(v[t[2]]-v[t[0]]).cross(v[t[1]]-v[t[0]])
				if up.length_squared()<1e-18:continue
				for k in t:
					normal[k]+=up
					idx.append(base+k)
	g[0].append_array(v)
	g[1].append_array(normal)
	g[2].append_array(idx)

func put(x:Transform3D,sew:Callable)->void:
	var old:=at
	at=at*x
	sew.call()
	at=old

static func X(p:Vector3,turn:=Vector3.ZERO,size:=1.)->Transform3D:
	return Transform3D(Basis.from_euler(turn*PI/180.).scaled_local(Vector3.ONE*size),p)

# Lies on a surface at p, facing along n.
static func lie(p:Vector3,n:Vector3,size:=1.,roll:=0.)->Transform3D:
	var z:=n.normalized()
	var x:=(Vector3.UP if absf(z.y)<.95 else Vector3.BACK).cross(z).normalized()
	return Transform3D(Basis(x,z.cross(x),z)*Basis(Vector3.BACK,deg_to_rad(roll)).scaled_local(Vector3.ONE*size),p)

func ball(part:String,p:Vector3,size:Vector3,fine:=10,turn:=Vector3.ZERO)->void:
	var rows:=[]
	var b:=Basis.from_euler(turn*PI/180.)
	for i in fine+1:
		var row:=PackedVector3Array()
		var u:=PI*i/fine
		for j in fine*2:row.append(p+b*(Vector3(sin(u)*cos(TAU*j/(fine*2)),cos(u),sin(u)*sin(TAU*j/(fine*2)))*size*.5))
		rows.append(row)
	sheet(part,rows)

static func smooth(points:Array,steps:=5,closed:=false)->Array:
	var out:=[]
	var n:=points.size()
	for i in (n if closed else n-1):
		var a:Variant=points[i]
		var b:Variant=points[(i+1)%n]
		var before:Variant=points[(i-1+n)%n] if closed or i>0 else a
		var after:Variant=points[(i+2)%n] if closed or i+2<n else b
		for k in steps:out.append(a.cubic_interpolate(b,before,after,float(k)/steps))
	if not closed:out.append(points[-1])
	return out

## Turned on a wheel: points are (radius, height). folds ripple the lower rows.
func turn(part:String,points:Array,seg:=36,folds:=0,ripple:=0.,deep:=1.)->void:
	var rows:=[]
	var line:=smooth(points)
	for i in line.size():
		var row:=PackedVector3Array()
		for j in seg:
			var a:=TAU*j/seg
			var r:float=line[i].x*(1.+ripple*(i/float(line.size()-1))*cos(folds*a))
			row.append(Vector3(sin(a)*r,line[i].y,cos(a)*r*deep))
		rows.append(row)
	sheet(part,rows)

## thick may be one radius or [start, middle, end].
func cord(part:String,points:Array,thick:Variant,closed:=false,sides:=8,flat:=1.)->void:
	var rows:=[]
	var n:=points.size()
	var side:=Vector3.ZERO
	for i in n+(1 if closed else 0):
		var p:Vector3=points[i%n]
		var dir:Vector3=(points[(i+1)%n]-points[(i-1+n)%n]) if closed else points[mini(i+1,n-1)]-points[maxi(i-1,0)]
		dir=dir.normalized()
		if side==Vector3.ZERO:side=dir.cross(Vector3.BACK if absf(dir.z)<.9 else Vector3.RIGHT)
		side=(side-dir*side.dot(dir)).normalized()
		var up:=dir.cross(side)
		var k:=i/float(maxi(1,n-1))
		var r:float=thick if thick is float else lerpf(thick[int(k*(thick.size()-1))],thick[mini(int(k*(thick.size()-1))+1,thick.size()-1)],fposmod(k*(thick.size()-1),1.))
		var row:=PackedVector3Array()
		for j in sides:row.append(p+(side*cos(TAU*j/sides)+up*sin(TAU*j/sides)*flat)*r)
		rows.append(row)
	sheet(part,rows)

static func ring(r:float,n:=40,deep:=1.)->Array:
	var out:=[]
	for i in n:out.append(Vector3(sin(TAU*i/n)*r,0,cos(TAU*i/n)*r*deep))
	return out

## One petal, root at the origin, tip up, cupped toward +Z.
func petal(part:String,x:Transform3D,w:float,h:float,curl:=.25,point:=0.)->void:
	put(x,func():
		var rows:=[]
		for i in 9:
			var t:=i/8.
			var half:=w*.5*pow(sin(PI*pow(t,lerpf(1.25,.6,point))*.96+.06),lerpf(.55,1.,point))
			var row:=PackedVector3Array()
			for j in 7:
				var u:=j/3.-1.
				row.append(Vector3(u*half,h*(t-.10*u*u*t),h*curl*(t*t*.9)+w*.15*u*u*(1.-t*.5)+w*.03*cos(u*7.)*t))
			rows.append(row)
		sheet(part,rows,false))

static func outline(shape:String,n:=36)->Array:
	var out:=[]
	for i in n:
		var a:=TAU*i/n
		var r:=.5
		match shape:
			"heart":
				out.append(Vector2(.52*pow(sin(a),3.),(13.*cos(a)-5.*cos(2.*a)-2.*cos(3.*a)-cos(4.*a))/30.+.07))
				continue
			"star":r=.5*(.60+.40*pow(absf(cos(a*2.5)),1.6))
			"flower":r=.5*(.72+.28*absf(cos(a*2.5)))
			"cloud":r=.5*(.86+.14*absf(cos(a*3.5)))
			"scallop":r=.5*(.92+.08*absf(cos(a*8.)))
			"drop":
				out.append(Vector2(.36*sin(a)*pow(sin(a*.5),1.1),.5*cos(a)))
				continue
			"square":r=.5*pow(pow(absf(sin(a)),5.)+pow(absf(cos(a)),5.),-.2)
		out.append(Vector2(sin(a)*r,cos(a)*r))
	return out

## A padded flat shape on the XY plane: puff is its height toward +Z.
func pad(part:String,shape:String,x:Transform3D,size:Vector2,puff:float,n:=36,both:=false)->void:
	put(x,func():
		var line:=outline(shape,n)
		for face in ([1.,-1.] if both else [1.]):
			var rows:=[]
			for k in 7:
				var u:=PI*.5*k/6.
				var row:=PackedVector3Array()
				for p in line:row.append(Vector3(p.x*size.x*cos(u),p.y*size.y*cos(u),puff*sin(u)*face))
				rows.append(row)
			sheet(part,rows))

func stitches(part:String,line:Array,count:int,size:float)->void:
	for i in count:
		var k:=int(line.size()*i/float(count))
		var p:Vector3=line[k]
		var dir:Vector3=(line[(k+1)%line.size()]-p).normalized()
		var b:=Basis(dir,Vector3.BACK.cross(dir).normalized() if absf(dir.z)<.9 else Vector3.UP,Vector3.BACK)
		put(Transform3D(b,p),func():ball(part,Vector3.ZERO,Vector3(size*2.6,size,size),5))

# --- trimmings -------------------------------------------------------------
func beads(part:String,line:Array,count:int,size:float,accent:="",every:=0)->void:
	for i in count:
		var p:Vector3=line[int(line.size()*i/float(count))]
		var big:=every>0 and i%every==0
		ball(accent if big else part,p,Vector3.ONE*size*(1.45 if big else 1.),7)

func star(part:String,x:Transform3D,size:float)->void:
	pad(part,"star",x,Vector2(size,size),size*.17,40,true)

func rose(part:String,x:Transform3D,size:float)->void:
	put(x,func():
		ball(part,Vector3(0,0,size*.20),Vector3(.26,.26,.40)*size,7)
		for layer in 4:
			var n:int=[3,4,5,6][layer]
			for i in n:
				var a:=360.*i/n+layer*37.
				var lean:float=[8.,24.,44.,66.][layer]
				petal(part,X(Vector3.ZERO,Vector3(0,0,a))*X(Vector3(0,size*(.05+.03*layer),size*(.13-.035*layer)),Vector3(90.-lean,0,0)),size*(.34+.09*layer),size*(.36+.045*layer),-.34 if layer>1 else -.22))

func daisy(part:String,heart:String,x:Transform3D,size:float,n:=9)->void:
	put(x,func():
		for i in n:petal(part,X(Vector3(0,0,size*.03),Vector3(0,0,360.*i/n))*X(Vector3(0,size*.08,0),Vector3(16,0,0)),size*.24,size*.42,.10)
		ball(heart,Vector3(0,0,size*.06),Vector3(.30,.30,.17)*size,8))

func blossom(part:String,heart:String,x:Transform3D,size:float)->void:
	put(x,func():
		for i in 5:petal(part,X(Vector3.ZERO,Vector3(0,0,72.*i))*X(Vector3(0,size*.04,0),Vector3(22,0,0)),size*.42,size*.48,.16)
		for i in 5:ball(heart,Vector3(sin(TAU*i/5.),cos(TAU*i/5.),.9)*size*.09,Vector3.ONE*size*.07,5)
		ball(heart,Vector3(0,0,size*.05),Vector3.ONE*size*.13,6))

func leaf(part:String,x:Transform3D,size:float)->void:
	petal(part,x,size*.5,size,.18,1.)

## Hangs from the origin, tip down.
func berry(x:Transform3D,size:float,body:="Strawberry",seeds:="Seeds",leaves:="Leaves")->void:
	put(x,func():
		var line:=[Vector2(.0,.0),Vector2(.30,-.02),Vector2(.44,-.24),Vector2(.36,-.58),Vector2(.17,-.90),Vector2(0.,-1.)]
		turn(body,line.map(func(p):return p*size),20)
		for r in 4:
			for i in [7,8,7,4][r]:
				var a:float=TAU*(i+.5*(r%2))/[7,8,7,4][r]
				var rad:float=[.425,.425,.335,.19][r]
				ball(seeds,Vector3(sin(a)*rad,[-.20,-.42,-.64,-.86][r],cos(a)*rad)*size,Vector3(.055,.10,.05)*size,5)
		for i in 6:leaf(leaves,X(Vector3(0,.01*size,0),Vector3(0,60.*i,0))*X(Vector3.ZERO,Vector3(102,0,0)),size*.46)
		cord(leaves,[Vector3.ZERO,Vector3(.02,.12,0)*size,Vector3(.07,.22,.01)*size],[.045*size,.03*size,.04*size],false,6))

func ribbon(part:String,line:Array,width:float,face:=Vector3.BACK)->void:
	var rows:=[]
	for i in line.size():
		var dir:Vector3=(line[mini(i+1,line.size()-1)]-line[maxi(i-1,0)]).normalized()
		var side:=dir.cross(face).normalized()*width*.5
		var up:=face.normalized()*width*.09
		rows.append(PackedVector3Array([line[i]-side,line[i]-side*.5+up,line[i]+up*1.3,line[i]+side*.5+up,line[i]+side]))
	sheet(part,rows,false)

## Two folded loops, a knot and two notched tails.
func bow(part:String,x:Transform3D,size:float,knot:="",tails:=1.)->void:
	put(x,func():
		for s in [-1.,1.]:
			for layer in 2:
				var rows:=[]
				var big:=1.-.24*layer
				for i in 13:
					var t:=i/12.
					var out:=sin(PI*t)
					var row:=PackedVector3Array()
					for j in 9:
						var v:=j/4.-1.
						var tall:=.10+.24*pow(out,.8)+.02*cos(v*9.)*out
						row.append(Vector3(s*(.05+.47*pow(out,.75)*(1.-.10*v*v)),v*tall+.05*out,.17*cos(PI*t)*(.35+.65*out)+.05*layer+.018*cos(v*11.)*out)*size*big)
					rows.append(row)
				sheet(part,rows,false)
			if tails>0.:
				var line:=[]
				for i in 9:
					var t:=i/8.
					line.append(Vector3(s*(.04+.24*t+.03*sin(t*7.)),-.05-.52*t*tails,.04+.05*sin(t*6.))*size)
				ribbon(part,line,.15*size)
		var k:=knot if not knot.is_empty() else part
		ball(k,Vector3(0,.01,.07)*size,Vector3(.19,.21,.19)*size,9))

func puff(part:String,p:Vector3,size:Vector3,n:=9)->void:
	ball(part,p,size*.72,9)
	for i in n:
		var a:=TAU*i/n
		ball(part,p+Vector3(cos(a)*.34,sin(a)*.27+.03,.05*cos(i*2.3))*size,size*(.40+.07*sin(i*1.9)),8)

func fluff(part:String,line:Array,size:float,step:=1)->void:
	for i in range(0,line.size(),step):
		var p:Vector3=line[i]
		ball(part,p,Vector3.ONE*size*(1.+.15*sin(i*2.7)),6)
		for k in 3:ball(part,p+Vector3(sin(i*1.7+k*2.1),cos(i*2.3+k*2.1),sin(i+k*2.1))*size*.34,Vector3.ONE*size*.62,5)

func snowflake(part:String,x:Transform3D,size:float)->void:
	put(x,func():
		for i in 6:
			put(X(Vector3.ZERO,Vector3(0,0,60.*i)),func():
				cord(part,[Vector3.ZERO,Vector3(0,.5,0)*size],[.045*size,.035*size,.02*size],false,6)
				for h in [.24,.36]:
					for s in [-1.,1.]:cord(part,[Vector3(0,h,0)*size,Vector3(s*(.44-h)*.8,h+.13,0)*size],[.03*size,.025*size,.015*size],false,5))
		ball(part,Vector3.ZERO,Vector3(.16,.16,.1)*size,6))

func candy(x:Transform3D,size:float,wrap:="Wrapper")->void:
	put(x,func():
		for i in 8:
			var rows:=[]
			for k in 9:
				var u:=PI*k/8.
				var row:=PackedVector3Array()
				for j in 5:
					var a:=TAU*(i+j/4.)/8.+u*.9
					row.append(Vector3(sin(u)*cos(a),sin(u)*sin(a),cos(u)*.62)*size*.5)
				rows.append(row)
			sheet("Candy swirl" if i%2 else "Candy white",rows,false)
		if not wrap.is_empty():
			for s in [-90.,90.]:
				put(X(Vector3.ZERO,Vector3(0,0,s))*X(Vector3(0,.44*size,0)),func():turn(wrap,[Vector2(.05,0)*size,Vector2(.10,.10)*size,Vector2(.30,.36)*size],30,7,.32,.6)))

func crystal(part:String,x:Transform3D,w:float,h:float)->void:
	put(x,func():
		# Hard facets: every face gets corners of its own.
		for i in 6:
			var a:=TAU*i/6.
			var b:=TAU*(i+1)/6.
			var p:=Vector3(sin(a),0,cos(a))*w*.5
			var q:=Vector3(sin(b),0,cos(b))*w*.5
			sheet(part,[PackedVector3Array([p*.7,q*.7]),PackedVector3Array([p+Vector3(0,h*.62,0),q+Vector3(0,h*.62,0)])],false)
			sheet(part,[PackedVector3Array([p+Vector3(0,h*.62,0),q+Vector3(0,h*.62,0)]),PackedVector3Array([Vector3(0,h,0),Vector3(0,h,0)])],false))

func moon(part:String,x:Transform3D,size:float)->void:
	put(x,func():
		var line:=[]
		for i in 21:
			var a:=lerpf(-2.35,2.35,i/20.)
			line.append(Vector3(-cos(a)*.40+.08,sin(a)*.42,0)*size)
		cord(part,line,[.005*size,.15*size,.005*size],false,10,.7))

func butterfly(wings:String,lower:String,veins:String,x:Transform3D,size:float,flaps:=false)->void:
	put(x,func():
		for s in [-1.,1.]:
			for w in [[wings,Vector3(s*.03,.02,0),-52.*s,.52,.62],[lower,Vector3(s*.03,-.02,0),-124.*s,.42,.46]]:
				petal(w[0],X(w[1]*size,Vector3(0,0,w[2]))*X(Vector3.ZERO,Vector3(12,0,0)),w[3]*size,w[4]*size,.05)
				for v in [-.16,0.,.16]:
					put(X(w[1]*size,Vector3(0,0,w[2]))*X(Vector3(0,0,.012*size),Vector3(12,0,0)),func():cord(veins,[Vector3.ZERO,Vector3(v*.5,w[4]*.5,.03)*size,Vector3(v*1.05,w[4]*.88,.06)*size],[.014*size,.01*size,.006*size],false,5))
			cord(veins,[Vector3(0,.13,.02)*size,Vector3(s*.06,.25,.04)*size,Vector3(s*.13,.30,.05)*size],.009*size,false,5)
			ball(veins,Vector3(s*.13,.30,.05)*size,Vector3.ONE*.035*size,5)
		ball(veins,Vector3(0,0,.02)*size,Vector3(.07,.30,.07)*size,8))

# --- dressmaking -----------------------------------------------------------
const WAIST := .172
# Body outline, half width at height; depth is .82 of it about z .016.
static func body(y:float)->float:
	var c:=[[-.05,.152],[0.,.172],[.05,.172],[.10,.164],[.15,.141],[.20,.088]]
	for i in c.size()-1:
		if y<=c[i+1][0]:return lerpf(c[i][1],c[i+1][1],clampf(inverse_lerp(c[i][0],c[i+1][0],y),0.,1.))
	return c[-1][1]
static func around(r:float,a:float,y:float)->Vector3:return Vector3(sin(a)*r,y,.016+cos(a)*r*.82)

func bodice(part:String,off:=.012,low:=.035,high:=.185)->void:
	var rows:=[]
	for i in 11:
		var y:=lerpf(high,low,i/10.)
		var row:=PackedVector3Array()
		for j in 48:row.append(around(body(y)+off,TAU*j/48.,y))
		rows.append(row)
	sheet(part,rows)

# A skirt is [top y, hem y, top radius, hem radius, folds, fold depth, flare].
static func hem(s:Array,a:float,t:float)->Vector3:
	var r=lerpf(s[2],s[3],pow(t,s[6]))*(1.+s[5]*t*cos(s[4]*a))
	return around(r,a,lerpf(s[0],s[1],t)+.010*t*cos(s[4]*a+1.2))
static func out(s:Array,a:float,t:float)->Vector3:
	var down:=hem(s,a,minf(1.,t+.04))-hem(s,a,maxf(0.,t-.04))
	return (hem(s,a+.03,t)-hem(s,a-.03,t)).cross(down).normalized()*-1.

func skirt(part:String,s:Array,other:="",stripes:=0)->void:
	var seg:=maxi(48,int(s[4])*8)
	if stripes==0:
		sheet(part,range(13).map(func(i):return PackedVector3Array(range(seg).map(func(j):return hem(s,TAU*j/seg,i/12.)))))
		return
	for k in stripes:
		sheet(part if k%2 else other,range(13).map(func(i):return PackedVector3Array(range(9).map(func(j):return hem(s,TAU*(k+j/8.)/stripes,i/12.)))),false)

func hemline(s:Array,t:=1.,n:=96)->Array:return range(n).map(func(i):return hem(s,TAU*i/n,t))

func lace(part:String,s:Array,n:int,size:float,t:=1.)->void:
	for i in n:
		var a:=TAU*i/n
		var x:=lie(hem(s,a,t),out(s,a,t))
		put(x,func():
			pad(part,"circle",X(Vector3(0,-size*.12,0)),Vector2(size*1.05,size),size*.12,14)
			for k in 3:ball(part,Vector3((k-1)*.32,-.62+.10*absf(k-1.),.05)*size,Vector3.ONE*size*.24,5))
	cord(part,hemline(s,t),size*.10,true,6)

func frill(part:String,line:Callable,n:int,drop:float,flare:float,turns:=56)->void:
	# line(angle) gives a point; the frill hangs and ripples outward from it.
	var rows:=[]
	for i in 6:
		var t:=i/5.
		var row:=PackedVector3Array()
		for j in n*8:
			var a:=TAU*j/(n*8)
			var p:Vector3=line.call(a)
			var away:=Vector3(sin(a),0,cos(a))
			row.append(p+away*(flare*t+.35*drop*t*cos(n*a))+Vector3(0,-drop*t,0))
		rows.append(row)
	sheet(part,rows)

func sleeves(part:String,cuff:="",band:="",long:=.085,fat:=.088)->void:
	for s in ["L","R"]:
		on("Arm_"+s)
		var side:=-1. if s=="L" else 1.
		at=Transform3D(Basis(Quaternion(Vector3.DOWN,Vector3(side*.50,-.86,.05).normalized())),Vector3(side*-.006,.022,.002))
		turn(part,[Vector2(.045,.018),Vector2(fat*.92,-.008),Vector2(fat*1.04,-long*.45),Vector2(fat*.98,-long*.8),Vector2(fat*.88,-long)],48,12,.045)
		if not band.is_empty():cord(band,ring(fat*.90).map(func(p):return p+Vector3(0,-long,0)),.007,true,8)
		if not cuff.is_empty():frill(cuff,func(a):return Vector3(sin(a),0,cos(a))*fat*.89+Vector3(0,-long,0),11,.022,.010)
	on("Body")

func dress(id:String)->void:
	on("Body")
	match id:
		"shortcake":
			bodice("Satin bodice")
			var a:=[.055,-.005,WAIST+.008,.222,14,.030,.7]
			var b:=[.030,-.055,.196,.246,16,.030,.8]
			var c:=[-.02,-.108,.218,.262,18,.035,.8]
			skirt("Sponge",c);skirt("Cream",b);skirt("Sponge",a)
			for s in [a,b,c]:
				# Icing runs down each tier in uneven drips, with piped dollops on top.
				for i in 18:
					var g:=TAU*i/18.
					put(lie(hem(s,g,.18),out(s,g,.4)),func():ball("Cream",Vector3(0,-.012-.006*sin(i*2.1),0),Vector3(.056,.052+.018*sin(i*2.1),.022),7))
				cord("Cream",hemline(s,.08),.012,true,8)
				cord("Satin ribbon",hemline(s,1.),.005,true,6)
			for i in 14:
				var g:=TAU*i/14.
				var p:=hem(b,g,.02)
				put(X(p+Vector3(0,.006,0)),func():
					for k in 3:ball("Cream",Vector3(0,.008*k,0),Vector3(.030-.008*k,.014,.030-.008*k),6))
			for i in 9:
				var g:=TAU*(i+.5)/9.
				berry(X(hem(c,g,.10)+out(c,g,.1)*.010+Vector3(0,.030,0),Vector3(0,rad_to_deg(g),0)),.036)
			for i in 5:ball("Cream",around(body(.06+.026*i)+.018,0.,.06+.026*i),Vector3(.012,.012,.008),6)
			bow("Satin ribbon",X(Vector3(0,.158,.150),Vector3(-14,0,0)),.10)
			berry(X(Vector3(0,.163,.166),Vector3(-10,0,0)),.032)
			sleeves("Satin bodice","Cream","Satin ribbon")
		"starlight":
			bodice("Satin bodice")
			var a:=[.05,-.10,WAIST+.008,.250,12,.05,.75]
			var b:=[.052,-.085,WAIST+.014,.275,16,.07,.6]
			skirt("Satin skirt",a);skirt("Glass tulle",b)
			for i in 34:
				var g:=TAU*fmod(i*.618,1.)
				var t:=.15+.8*fmod(i*.37,1.)
				star("Glow stars",lie(hem(b,g,t)+out(b,g,t)*.004,out(b,g,t),1.,i*31.),.020+.016*fmod(i*.71,1.))
			beads("Pearl beads",hemline(b,1.),64,.008,"Glow stars",8)
			cord("Gold trim",hemline(a,1.),.005,true,6)
			cord("Gold trim",hemline(b,.02),.007,true,8)
			# Constellation stitched across the bodice.
			var sky:=[[-.55,.075],[-.25,.115],[.05,.085],[.32,.125],[.60,.09]].map(func(q):return around(body(q[1])+.016,q[0],q[1]))
			cord("Gold trim",sky,.0018,false,5)
			for p in sky:star("Glow stars",lie(p,p-Vector3(0,p.y,0)),.020)
			moon("Gold trim",X(Vector3(0,.158,.158),Vector3(-12,0,-20)),.055)
			sleeves("Satin bodice","Glass tulle","Gold trim")
		"rosegarden":
			bodice("Satin bodice")
			skirt("Petals light",[.05,-.09,WAIST+.006,.215,12,.04,.8])
			for row in 4:
				var n:int=[17,15,13,12][row]
				for i in n:
					var g:=TAU*(i+.5*(row%2))/n
					var y:float=[-.030,-.004,.022,.046][row]
					var r:float=[.226,.214,.200,.184][row]
					petal("Petals deep" if row%2 else "Petals light",lie(around(r,g,y),Vector3(sin(g),.32,cos(g)),1.,180.),.088-.004*row,.086-.004*row,.30)
			for i in 11:
				var g:=TAU*i/11.
				var p:=around(.192,g,.056)
				rose("Roses",lie(p,Vector3(sin(g),.35,cos(g)),1.,i*40.),.044 if i%2==0 else .032)
				for s in [-1.,1.]:leaf("Leaves",lie(p-Vector3(sin(g),0,cos(g))*.004,Vector3(sin(g),.35,cos(g)),1.,s*72.),.036)
			beads("Pearl beads",range(60).map(func(i):return around(body(.172)+.014,TAU*i/60.,.172-.014*absf(cos(TAU*i/60.*3.)))),44,.008)
			for i in 3:rose("Roses",lie(around(body(.14)+.012,(i-1)*.22,.142-.012*absf(i-1.)),Vector3((i-1)*.3,.1,1)),.030 if i!=1 else .042)
			sleeves("Petals light","Petals deep","Roses")
		"rainbow":
			bodice("Satin bodice")
			var bands:=["Violet band","Blue band","Green band","Yellow band","Red band"]
			for i in 5:
				var y:=.056-.030*i
				skirt(bands[i],[y,y-.036,.178+.017*i,.199+.017*i,14,.018+.006*i,.8])
				cord(bands[i],hemline([y,y-.036,.178+.017*i,.199+.017*i,14,.018+.006*i,.8],1.),.004,true,6)
			for i in 11:
				var g:=TAU*i/11.
				put(lie(around(.262,g,-.100),Vector3(sin(g),0,cos(g))),func():puff("Fluff clouds",Vector3.ZERO,Vector3(.105,.062,.05)))
			put(X(Vector3(0,.125,.150),Vector3(-10,0,0)),func():
				ball("Glow sun",Vector3.ZERO,Vector3(.046,.046,.022),10)
				for i in 10:petal("Glow sun",X(Vector3.ZERO,Vector3(0,0,36.*i))*X(Vector3(0,.022,0)),.012,.020,.05,1.)
				puff("Fluff clouds",Vector3(.030,-.018,.010),Vector3(.050,.030,.022)))
			for i in 9:
				var g:=TAU*i/9.
				put(lie(around(body(.178)+.012,g,.176),Vector3(sin(g),.3,cos(g))),func():puff("Fluff clouds",Vector3.ZERO,Vector3(.062,.032,.028),7))
			sleeves("Satin bodice","","")
			for s in ["L","R"]:
				on("Arm_"+s)
				for i in 8:puff("Fluff clouds",Vector3((-1. if s=="L" else 1.)*.046,-.055,0)+Vector3(0,sin(TAU*i/8.)*.062,cos(TAU*i/8.)*.076).rotated(Vector3.BACK,(-1. if s=="L" else 1.)*.55),Vector3(.040,.036,.036),5)
			on("Body")
		"mermaid":
			bodice("Satin bodice")
			var s:=[.055,-.075,WAIST+.006,.212,8,.012,.7]
			skirt("Pearl scales",s)
			for row in 6:
				var n:=22
				for i in n:
					var g:=TAU*(i+.5*(row%2))/n
					var t:=.92-.155*row
					petal("Pearl scales" if (row+i)%3 else "Pearl scale tips",lie(hem(s,g,t)+out(s,g,t)*.004,out(s,g,t)+Vector3(0,.20,0),1.,180.),.062,.044,.16)
			for i in 13:
				var g:=TAU*i/13.
				petal("Glass fins",lie(around(.205,g,-.055),Vector3(sin(g),1.0,cos(g)),1.,180.),.11,.085,.24)
			for h in 3:
				for i in 6:
					var a0:=TAU*i/6.
					beads("Pearl beads",range(12).map(func(k):return around(.190+.008*h,a0+TAU/6.*k/12.,.048-(.018+.016*h)*sin(PI*k/12.))),12,.0075)
			for side in [-1.,1.]:
				put(lie(around(body(.125)+.012,side*.42,.125),Vector3(side*.4,.05,1)),func():
					for i in 7:petal("Shells",X(Vector3(0,-.026,0),Vector3(0,0,(i-3)*19.)),.020,.056,.14))
			ball("Pearl beads",Vector3(0,.120,.152),Vector3.ONE*.018,9)
			sleeves("Glass fins","","Pearl beads",.07,.090)
		"snowqueen":
			bodice("Velvet coat",.018)
			var s:=[.055,-.10,WAIST+.012,.258,10,.035,.8]
			skirt("Velvet coat",s)
			fluff("Fluff trim",hemline(s,1.,54),.034)
			fluff("Fluff trim",range(9).map(func(i):return hem(s,0.,i/9.)),.026)
			fluff("Fluff trim",range(34).map(func(i):return around(body(.165)+.030,TAU*i/34.,.168)),.040)
			for i in 10:
				var g:=TAU*(i+.5)/10.
				snowflake("Glow snowflakes",lie(hem(s,g,.58)+out(s,g,.58)*.004,out(s,g,.58),1.,i*17.),.050)
				for side in [-1.,1.]:
					cord("Silver embroidery",smooth([hem(s,g,.92),hem(s,g+side*.10,.80),hem(s,g+side*.16,.88),hem(s,g+side*.11,.90)]).map(func(p):return p+Vector3(sin(g),.2,cos(g))*.004),.0022,false,5)
			for i in 3:snowflake("Silver embroidery",X(around(body(.075+.032*i)+.026,.10,.075+.032*i)),.026)
			cord("Satin ribbon",hemline(s,.02),.010,true,8,.6)
			bow("Satin ribbon",X(Vector3(0,.055,.168)),.085)
			sleeves("Velvet coat","","",.088,.090)
			for q in ["L","R"]:
				on("Arm_"+q)
				var side:=-1. if q=="L" else 1.
				var b:=Basis(Quaternion(Vector3.DOWN,Vector3(side*.50,-.86,.05).normalized()))
				fluff("Fluff trim",ring(.080,20).map(func(p):return b*(p+Vector3(0,-.088,0))+Vector3(0,.022,.002)),.034)
			on("Body")
		"peppermint":
			var top:=[.186,.045,.100,WAIST+.012,8,.0,.45]
			skirt("Satin stripes",top,"Cream stripes",16)
			var s:=[.05,-.10,WAIST+.010,.256,16,.06,.75]
			skirt("Satin stripes",s,"Cream stripes",32)
			lace("Cream stripes",s,32,.026)
			for i in 8:
				var g:=TAU*(i+.5)/8.
				candy(lie(hem(s,g,.80)+out(s,g,.8)*.014,out(s,g,.8),1.,20.*sin(i*3.)),.040,"Satin bow")
			cord("Satin bow",hemline(s,.02),.010,true,8,.6)
			bow("Satin bow",X(Vector3(0,.150,.152),Vector3(-14,0,0)),.125)
			candy(X(Vector3(0,.151,.172),Vector3(-14,0,0)),.036,"")
			bow("Satin bow",X(Vector3(0,.055,-.150),Vector3(0,180,0)),.20)
			sleeves("Cream stripes","Satin stripes","Satin bow")
		"tulip":
			bodice("Satin bodice")
			skirt("Petals inner",[.05,-.07,WAIST+.006,.205,10,.02,.8])
			for row in 3:
				var n:int=[9,8,7][row]
				for i in n:
					var g:=TAU*(i+.5*(row%2))/n
					petal("Petals inner" if row==1 else "Petals outer",lie(around(.178+.008*row,g,.040+.010*row),Vector3(sin(g),.50-.06*row,cos(g)),1.,180.),.150-.012*row,.158-.026*row,.10,.45)
					if row==2:
						for v in [-.12,0.,.12]:
							put(lie(around(.181+.008*row,g,.040+.010*row),Vector3(sin(g),.50-.06*row,cos(g)),1.,180.),func():cord("Petals inner",[Vector3(v*.05,.01,.004),Vector3(v*.16,.055,.007),Vector3(v*.17,.092,.012)],.0016,false,5))
			for i in 12:
				var g:=TAU*i/12.
				leaf("Leaves",lie(around(.176,g,.070),Vector3(sin(g),.30,cos(g)),1.,180.),.062)
				leaf("Leaves",lie(around(body(.17)+.006,g,.172),Vector3(sin(g),.6,cos(g)),1.,180.),.048)
			for i in 16:
				var g:=TAU*fmod(i*.618,1.)
				ball("Glow dew",around(.216+.012*sin(i*2.),g,-.02-.06*fmod(i*.43,1.)),Vector3.ONE*(.007+.005*fmod(i*.29,1.)),7)
			put(X(Vector3(.055,.110,.150),Vector3(-8,18,-25)),func():
				ball("Ladybug",Vector3.ZERO,Vector3(.032,.036,.022),9)
				ball("Ladybug spots",Vector3(0,.018,.002),Vector3(.022,.016,.016),7)
				for q in [[-.008,.004],[.008,.004],[-.007,-.008],[.007,-.008]]:ball("Ladybug spots",Vector3(q[0],q[1],.0095),Vector3(.007,.007,.004),5)
				cord("Ladybug spots",[Vector3(0,.014,.011),Vector3(0,-.016,.008)],.0012,false,5))
			sleeves("Petals outer","Petals inner","Leaves",.075,.092)
		"lace":
			bodice("Velvet bodice")
			for i in 3:
				var s:=[.05-.045*i,-.015-.045*i,WAIST+.008+.022*i,.222+.020*i,16,.055,.7]
				skirt("Velvet skirt",s)
				lace("Lace",s,30,.024)
				cord("Satin ribbon",hemline(s,.80).map(func(p):return p*Vector3(1.012,1,1.012)),.0035,true,6)
			for i in 6:
				var g:=TAU*(i+.5)/6.
				var p:=around(.236,g,-.020)
				bow("Satin ribbon",lie(p,Vector3(sin(g),.3,cos(g))),.052,"Pearl beads")
			for i in 5:
				var y:=.052+.022*i
				for side in [-1.,1.]:
					cord("Satin ribbon",[around(body(y)+.018,side*-.20,y),around(body(y+.011)+.022,0.,y+.011),around(body(y+.022)+.018,side*.20,y+.022)],.003,false,6)
					ball("Pearl beads",around(body(y)+.018,side*.21,y),Vector3.ONE*.008,6)
			frill("Lace",func(a):return around(body(.176)+.012,a,.178),16,.026,.020)
			rose("Roses",X(Vector3(0,.168,.146),Vector3(-15,0,0)),.044)
			bow("Satin ribbon",X(Vector3(0,.060,-.150),Vector3(0,180,0)),.24)
			sleeves("Velvet bodice","Lace","Satin ribbon")
		"cupcake":
			# Pleated paper cup below, piped frosting swirl above.
			var cup:=[.045,-.105,.226,.186,30,.030,1.]
			skirt("Paper cup",cup)
			cord("Paper cup trim",hemline(cup,.0,180),.007,true,6)
			cord("Paper cup trim",hemline(cup,1.,180),.004,true,6)
			for i in 15:
				var g:=TAU*(i+.5)/15.
				pad("Paper cup trim","heart" if i%2 else "circle",lie(hem(cup,g,.52)+out(cup,g,.5)*.008,out(cup,g,.5)),Vector2(.020,.020),.005,20)
			var swirl:=[]
			for i in 150:
				var t:=i/149.
				var y:=lerpf(.040,.182,t)
				swirl.append(around(lerpf(.206,body(.18)+.012,pow(t,.85)),PI+t*TAU*4.,y))
			cord("Frosting",swirl,[.030,.026,.016],false,12)
			bodice("Frosting",.010)
			for i in 58:
				var g:=TAU*fmod(i*.618,1.)
				var t:=fmod(i*.377,1.)
				var p:=around(lerpf(.206,body(.18)+.012,pow(t,.85))+.025*(1.-t*.4),g,lerpf(.046,.176,t))
				ball(["Sprinkles pink","Sprinkles yellow","Sprinkles blue"][i%3],p,Vector3(.016,.006,.006),5,Vector3(0,rad_to_deg(g),i*47.))
			put(X(Vector3(0,.120,.176)),func():
				ball("Cherry",Vector3.ZERO,Vector3.ONE*.040,12)
				cord("Stem",smooth([Vector3(0,.018,0),Vector3(.004,.036,.004),Vector3(.018,.050,.004)]),.0022,false,6)
				leaf("Stem",X(Vector3(.012,.044,.004),Vector3(0,0,-70)),.026))
			sleeves("Frosting","Paper cup","Paper cup trim")

# --- on her head -----------------------------------------------------------
# A point on the hood along a direction from the middle of her head.
static func hood(d:Vector3,off:=0.)->Vector3:
	var n:=d.normalized()
	return n/sqrt(n.x*n.x/.121+n.y*n.y/.0666+n.z*n.z/.0650)+n*off
func band(part:String,tilt:float,thick:=.010,off:=.004,flat:=1.)->Array:
	var line:=range(25).map(func(i):return hood(Vector3(sin(lerpf(-1.35,1.35,i/24.)),cos(lerpf(-1.35,1.35,i/24.)),tilt),off))
	cord(part,line,thick,false,10,flat)
	return line

func hat(id:String)->void:
	on("Head")
	match id:
		"cakehat":
			at=X(Vector3(-.045,.222,.120),Vector3(24,0,7))
			turn("Plate",[Vector2(0,.0),Vector2(.09,.0),Vector2(.128,.012),Vector2(.132,.018)],48,16,.03)
			cord("Gold rim",ring(.131,64).map(func(p):return p+Vector3(0,.018,0)),.0035,true,6)
			for tier in 2:
				var r:=.094-.030*tier
				var y:=.008+.066*tier
				turn("Sponge",[Vector2(r,y),Vector2(r+.002,y+.02),Vector2(r+.002,y+.045),Vector2(r,y+.058)],40)
				cord("Cream",ring(r+.001).map(func(p):return p+Vector3(0,y+.028,0)),.006,true,8)
				turn("Cream",[Vector2(0,y+.070),Vector2(r*.7,y+.069),Vector2(r+.006,y+.060),Vector2(r+.004,y+.050)],40)
				for i in 14-4*tier:
					var g:=TAU*i/(14-4*tier)
					ball("Cream",Vector3(sin(g),0,cos(g))*(r+.003)+Vector3(0,y+.050-.006*sin(i*2.3),0),Vector3(.022,.034+.012*sin(i*2.3),.014),7)
					put(X(Vector3(sin(g),0,cos(g))*(r-.012)+Vector3(0,y+.068,0)),func():
						for k in 3:ball("Cream",Vector3(0,.006*k,0),Vector3(.020-.005*k,.011,.020-.005*k),6))
			for i in 6:berry(X(Vector3(sin(TAU*i/6.),0,cos(TAU*i/6.))*.078+Vector3(0,.104,0),Vector3(20.*cos(TAU*i/6.),0,-20.*sin(TAU*i/6.))),.030)
			berry(X(Vector3(0,.190,0),Vector3(0,0,8)),.056)
			for i in 8:berry(X(Vector3(sin(TAU*i/8.),0,cos(TAU*i/8.))*.096+Vector3(0,.036,0)),.018)
		"starband":
			var line:=band("Satin band",.05,.012)
			beads("Pearl beads",line.slice(3,22),15,.014)
			for s in [-1.,1.]:
				var coil:=[]
				for i in 90:
					var t:=i/89.
					coil.append(hood(Vector3(s*.22-.18,1.,.12))+Vector3(s*.030*t*t+.013*cos(t*44.),t*.150,.12*t+.013*sin(t*44.)))
				cord("Springs",coil,.0028,false,6)
				star("Glow stars",X(coil[-1]+Vector3(0,.030,0),Vector3(8,s*10.,-s*12.)),.105)
				for i in 3:star("Glow stars",X(coil[-1]+Vector3(s*(.055+.012*i),.045-.045*i,.02),Vector3(0,0,i*25.)),.026)
		"sunhat":
			at=X(Vector3(0,.150,.012),Vector3(-9,0,0))
			turn("Straw",[Vector2(0,.170),Vector2(.09,.166),Vector2(.165,.140),Vector2(.215,.075),Vector2(.232,.030),Vector2(.30,.012),Vector2(.375,.004),Vector2(.425,-.012)],96,9,.035,.86)
			for i in 11:
				var r:=.250+.017*i
				cord("Straw weave",range(120).map(func(j):
					var g=TAU*j/120.
					var q:=r*(1.+.030*cos(9*g)*inverse_lerp(.20,.43,r))
					return Vector3(sin(g)*q,.032-.044*inverse_lerp(.235,.425,r)+.0015*(1. if (j/3+i)%2 else -1.),cos(g)*q*.86)),.0022,true,5)
			for i in 6:cord("Straw weave",ring([.05,.09,.13,.165,.19,.207][i],90,.86).map(func(p):return p+Vector3(0,[.171,.168,.158,.142,.117,.094][i],0)),.0024,true,5)
			turn("Satin ribbon",[Vector2(.219,.072),Vector2(.232,.052),Vector2(.240,.030)],60,0,0.,.86)
			bow("Satin ribbon",X(Vector3(.215,.055,.100),Vector3(0,62,0)),.17)
			for i in 9:
				var g:=lerpf(-1.25,.95,i/8.)
				var p:=Vector3(sin(g)*.246,.050+.008*sin(i*2.),cos(g)*.246*.86)
				daisy("Daisies","Daisy hearts",lie(p,Vector3(sin(g),.45,cos(g)),1.,i*20.),.062 if i%2==0 else .044)
				leaf("Leaves",lie(p-Vector3(0,.012,0),Vector3(sin(g),.6,cos(g)),1.,120.+i*31.),.040)
		"giantbow":
			bow("Satin bow",X(Vector3(0,.300,.040),Vector3(-6,0,0)),.52,"",.62)
			bow("Lace",X(Vector3(0,.300,.022),Vector3(-6,0,0)),.58,"",.0)
			for i in 14:ball("Pearl beads",Vector3(sin(TAU*i/14.)*.056,.303+cos(TAU*i/14.)*.060,.108),Vector3.ONE*.014,7)
			pad("Lace","heart",X(Vector3(0,.302,.112),Vector3(-6,0,0)),Vector2(.065,.062),.022,32)
		"icecrown":
			at=X(Vector3(0,.205,.035),Vector3(8,0,0))
			turn("Silver band",[Vector2(.150,.000),Vector2(.156,.012),Vector2(.156,.026),Vector2(.150,.036)],60)
			for i in 15:
				var g:=TAU*i/15.
				var tall:=.150 if i==0 else (.095 if i%2==0 else .062)
				var p:=Vector3(sin(g),0,cos(g))*.150+Vector3(0,.022,0)
				crystal("Glass crystals",X(p,Vector3(9.*cos(g),0,-9.*sin(g))),.036,tall)
				crystal("Glow core",X(p,Vector3(9.*cos(g),0,-9.*sin(g))),.014,tall*.78)
				ball("Pearl beads",Vector3(sin(g+.21),0,cos(g+.21))*.160+Vector3(0,.018,0),Vector3.ONE*.013,7)
			snowflake("Silver band",X(Vector3(0,.075,.178)),.085)
		"rainbowband":
			band("Satin band",.05,.012)
			for i in 4:
				var r:=.135-.024*i
				cord(["Red arc","Yellow arc","Green arc","Blue arc"][i],range(25).map(func(k):return Vector3(-.035+cos(PI*k/24.)*r,.212+sin(PI*k/24.)*r*1.1,.130)),.0132,false,10)
			for s in [-1.,1.]:puff("Fluff clouds",Vector3(-.035+s*.108,.216,.140),Vector3(.125,.085,.08),10)
			for i in 6:ball("Fluff clouds",Vector3(-.035+(i-2.5)*.030,.205,.160),Vector3.ONE*(.036+.01*sin(i*2.)),8)
		"teacup":
			at=X(Vector3(-.045,.224,.115),Vector3(22,0,8))
			turn("Porcelain",[Vector2(0,.0),Vector2(.07,.002),Vector2(.125,.014),Vector2(.145,.026)],48)
			turn("Porcelain",[Vector2(.045,.008),Vector2(.050,.020),Vector2(.085,.050),Vector2(.105,.095),Vector2(.112,.130)],48)
			turn("Tea",[Vector2(0,.114),Vector2(.06,.114),Vector2(.107,.113)],40)
			for r in [[.145,.026],[.112,.130],[.052,.016]]:cord("Gold rim",ring(r[0],60).map(func(p):return p+Vector3(0,r[1],0)),.0036,true,6)
			cord("Porcelain",smooth([Vector3(.098,.110,0),Vector3(.150,.118,0),Vector3(.158,.075,0),Vector3(.120,.045,0),Vector3(.080,.048,0)]),.010,false,9)
			for i in 8:
				var g:=TAU*i/8.
				rose("Roses",lie(Vector3(sin(g)*.103,.080,cos(g)*.103),Vector3(sin(g),-.3,cos(g)),1.,i*40.),.026)
				leaf("Leaves",lie(Vector3(sin(g+.18)*.099,.072,cos(g+.18)*.099),Vector3(sin(g+.18),-.3,cos(g+.18)),1.,-70.),.024)
			put(X(Vector3(-.02,.122,.02),Vector3(20,30,12)),func():pad("Sugar","square",X(Vector3.ZERO),Vector2(.036,.036),.018,24,true))
			rose("Roses",X(Vector3(.045,.120,.030),Vector3(-75,0,0)),.050)
			for i in 3:leaf("Leaves",X(Vector3(.045,.118,.030),Vector3(-80,0,120.*i)),.046)
		"berrycrown":
			at=X(Vector3(0,.175,.02),Vector3(8,0,0))
			for k in 3:cord("Vine",range(90).map(func(i):
				var g=TAU*i/90.
				return Vector3(sin(g),0,cos(g)*.80)*(.222+.012*cos(g*9.+k*2.1))+Vector3(0,.012*sin(g*9.+k*2.1),0)),.0050,true,6)
			for i in 18:
				var g:=TAU*i/18.
				var n:=Vector3(sin(g),.35,cos(g))
				var p:=Vector3(sin(g)*.232,.008,cos(g)*.188)
				for s in [-1.,1.]:leaf("Leaves",lie(p,n,1.,s*(60.+15.*sin(i*2.))),.060)
				match i%3:
					0:berry(X(p+Vector3(sin(g)*.018,.030,cos(g)*.018),Vector3(14.*cos(g),rad_to_deg(g),-14.*sin(g))),.060)
					1:blossom("Blossoms","Blossom hearts",lie(p+n*.012,n,1.,i*20.),.064)
					2:
						for q in 3:ball("Blueberry",p+n*.018+Vector3(cos(g)*(q-1)*.022,.014 if q==1 else -.006,-sin(g)*(q-1)*.022),Vector3.ONE*.030,9)

func halo(id:String)->void:
	on("Head","spin",Vector3(0,.42,-.03))
	var R:=.25
	match id:
		"golden":
			cord("Glow ring",ring(R,72),.013,true,12)
			for i in 8:star("Gold stars",lie(Vector3(sin(TAU*i/8.),0,cos(TAU*i/8.))*(R+.012),Vector3(sin(TAU*i/8.),0,cos(TAU*i/8.))),.072 if i%2==0 else .044)
		"double":
			for k in 2:cord("Glow ring",ring(R-.012*k,72).map(func(p):return p+Vector3(0,.052*k-.026,0)),.007,true,10)
			ribbon("Satin ribbon",range(145).map(func(i):
				var g=TAU*i/144.
				return Vector3(sin(g),0,cos(g))*(R+.004*cos(g*12.))+Vector3(0,.028*sin(g*12.),0)),.022,Vector3.UP)
			beads("Pearl beads",ring(R+.004,72),12,.018)
			bow("Satin ribbon",X(Vector3(0,0,R+.012)),.12)
		"pearls":
			cord("Glow core",ring(R,72),.006,true,8)
			beads("Pearl beads",ring(R,220),40,.026,"Pearl accents",5)
			for i in 8:
				var g:=TAU*i/8.
				beads("Pearl beads",range(5).map(func(k):return Vector3(sin(g),0,cos(g))*R+Vector3(0,-.022-.018*k,0)),5,.013)
		"rosevine":
			for k in 3:cord("Vine",range(96).map(func(i):
				var g=TAU*i/96.
				return Vector3(sin(g),0,cos(g))*(R+.010*cos(g*10.+k*2.1))+Vector3(0,.010*sin(g*10.+k*2.1),0)),.0045,true,6)
			for i in 14:
				var g:=TAU*i/14.
				var n:=Vector3(sin(g),.5,cos(g))
				var p:=Vector3(sin(g),0,cos(g))*R
				if i%2==0:rose("Roses",lie(p+n*.008,n,1.,i*30.),.066)
				for s in [-1.,1.]:leaf("Leaves",lie(p,n,1.,s*70.+i*9.),.048)
				ball("Glow dew",p+Vector3(0,-.016,0)+n*.012,Vector3.ONE*.010,7)
		"orbit":
			cord("Glow ring",ring(R,72),.0055,true,8)
			cord("Glow ring",ring(R*.90,72).map(func(p):return p.rotated(Vector3.RIGHT,.22)),.0035,true,8)
			put(X(Vector3(0,0,R),Vector3(18,0,20)),func():
				ball("Planet",Vector3.ZERO,Vector3.ONE*.088,14)
				cord("Planet ring",ring(.070,40),.007,true,8,.3))
			ball("Moon",Vector3(R*sin(2.3),0,R*cos(2.3)),Vector3.ONE*.050,10)
			for i in 9:star("Glow stars",lie(Vector3(sin(i*.7+.6),0,cos(i*.7+.6))*R+Vector3(0,.022*sin(i*2.),0),Vector3(sin(i*.7+.6),0,cos(i*.7+.6))),.030+.014*(i%3))
		"cloudring":
			for i in 12:
				var g:=TAU*i/12.
				put(lie(Vector3(sin(g),0,cos(g))*R,Vector3(sin(g),0,cos(g))),func():puff("Fluff clouds" if i%3 else "Fluff blush",Vector3.ZERO,Vector3(.150,.085,.075)*(1.+.12*sin(i*2.)),9))
				if i%2==0:star("Glow stars",lie(Vector3(sin(g),0,cos(g))*(R+.045)+Vector3(0,.015,0),Vector3(sin(g),.2,cos(g))),.036)
		"heartring":
			node.name="float"
			node.position=Vector3(0,.10,-.285)
			var line:=outline("heart",96).map(func(p):return Vector3(p.x*1.12,p.y*1.06+.10,0))
			cord("Glow heart",line,.016,true,12)
			beads("Pearl beads",line.map(func(p):return p*1.0+Vector3(0,0,.018)),34,.015)
			for i in [12,84]:bow("Satin ribbon",X(line[i]+Vector3(0,0,.03),Vector3(0,0,-20 if i==12 else 20)),.17)
		"crescent":
			node.name="float"
			node.position=Vector3(0,.10,-.285)
			moon("Glow moon",X(Vector3(.06,.06,0),Vector3(0,0,-28)),1.18)
			for i in 5:
				var x:=-.06+.09*i
				var top:=Vector3(x,.40-.05*i,.01)
				var low:=.10+.05*(i%2)
				cord("Gold chain",[top,top-Vector3(0,low,0)],.0022,false,5)
				star("Glow stars",X(top-Vector3(0,low+.026,0)),.060)

func neck(id:String)->void:
	on("Body")
	var line:=func(r:float,y:float,dip:float,n:int)->Array:return range(n).map(func(i):return around(r,TAU*i/n,y-dip*pow(maxf(0.,cos(TAU*i/n)),3.)))
	match id:
		"heartpearls":
			beads("Pearl beads",line.call(.168,.160,.030,240),42,.019)
			beads("Pearl beads",line.call(.180,.146,.052,240),46,.013)
			ball("Gold clasp",Vector3(0,.112,.168),Vector3(.016,.016,.010),8)
			pad("Glass heart","heart",X(Vector3(0,.082,.176),Vector3(-6,0,0)),Vector2(.058,.056),.018,40,true)
			cord("Gold clasp",outline("heart",48).map(func(p):return Vector3(p.x*.062,p.y*.060+.082,.177)),.0032,true,6)
		"bell":
			var l:Array=line.call(.170,.160,.012,72)
			cord("Satin ribbon",l,.013,true,10,.55)
			bow("Satin ribbon",X(Vector3(0,.142,.166),Vector3(-8,0,0)),.16)
			put(X(Vector3(0,.104,.186)),func():
				ball("Gold bell",Vector3.ZERO,Vector3.ONE*.050,14)
				cord("Gold bell",ring(.0255,30),.0028,true,6)
				ball("Bell slot",Vector3(0,-.010,.022),Vector3(.008,.008,.006),6)
				cord("Bell slot",[Vector3(-.014,-.017,.0175),Vector3(0,-.020,.0165),Vector3(.014,-.017,.0175)],.0018,false,5)
				cord("Gold bell",ring(.007,16).map(func(p):return Vector3(p.x,p.z+.029,0)),.0022,true,6))
		"ruffle":
			for k in 3:frill("Lace",func(a):return around(.140+.012*k,a,.178-.010*k),18-k*2,.030,.030+.012*k)
			cord("Satin ribbon",line.call(.156,.172,.0,72),.009,true,8,.6)
			put(X(Vector3(0,.135,.196),Vector3(-12,0,0)),func():
				bow("Satin ribbon",X(Vector3(0,.004,-.014)),.13)
				pad("Gold brooch","scallop",X(Vector3.ZERO),Vector2(.050,.058),.008,48)
				pad("Glass gem","circle",X(Vector3(0,0,.004)),Vector2(.034,.042),.014,30)
				for i in 10:ball("Gold brooch",Vector3(sin(TAU*i/10.)*.022,cos(TAU*i/10.)*.026,.007),Vector3.ONE*.006,6))
		"scarf":
			for k in 3:
				# Three plies twisted like cable knit.
				cord("Fluff yarn",range(150).map(func(i):
					var g=TAU*i/150.
					return around(.176+.014*cos(g*15.+k*TAU/3.),g,.152+.016*sin(g*15.+k*TAU/3.))),.0165,true,8)
			put(X(Vector3(.055,.140,.168),Vector3(-4,14,6)),func():
				for row in 9:
					for c in 5:
						for s in [-1.,1.]:ball("Fluff stripes" if row in [2,3,6,7] else "Fluff yarn",Vector3((c-2)*.0135+s*.0032,-.013*row,0),Vector3(.0075,.016,.012),6,Vector3(0,0,s*28.))
				for c in 3:
					cord("Fluff yarn",[Vector3((c-1)*.024,-.112,0),Vector3((c-1)*.028,-.130,.002)],.002,false,5)
					fluff("Pompoms",[Vector3((c-1)*.028,-.138,.002)],.020))
		"berrychain":
			beads("Gold chain",line.call(.172,.158,.036,260),86,.0075)
			for i in 5:
				var g:=(i-2)*.36
				var y:=.158-.036*pow(cos(g),3.)
				berry(X(around(.176,g,y-.004),Vector3(0,rad_to_deg(g),0)),.046 if i==2 else .032)
		"starchoker":
			cord("Velvet band",line.call(.164,.162,.0,72),.013,true,10,.5)
			beads("Pearl beads",line.call(.176,.174,.0,240),52,.007)
			for i in 9:
				var g:=(i-4)*.30
				star("Glow stars",lie(around(.176,g,.160-(.012 if i%2==0 else 0.)),Vector3(sin(g),0,cos(g))),.052 if i==4 else .030)

func face(id:String)->void:
	on("Head")
	var z:=.262
	var eye:=.155
	var rim:=func(part:String,shape:String,size:float,thick:float)->void:
		for s in [-1.,1.]:
			var l:=outline(shape,72).map(func(p):return Vector3(s*eye+p.x*size,p.y*size-.080,z-.10*absf(p.x*s+.0)*0.))
			cord(part,l,thick,true,10)
			pad("Glass lenses",shape,X(Vector3(s*eye,-.080,z-.002)),Vector2(size,size)*.97,.006,48)
			cord(part,smooth([Vector3(s*(eye+size*.48),-.070,z),Vector3(s*.300,-.060,.200),Vector3(s*.345,-.050,.080)]),thick*.75,false,8)
		cord(part,smooth([Vector3(-eye+size*.47,-.072,z),Vector3(0,-.058,z+.010),Vector3(eye-size*.47,-.072,z)]),thick*.85,false,8)
	match id:
		"heartglasses":
			rim.call("Frames","heart",.172,.0085)
			for s in [-1.,1.]:beads("Pearl beads",outline("heart",120).map(func(p):return Vector3(s*eye+p.x*.172,p.y*.172-.080,z+.008)),16,.009)
		"roundglasses":
			rim.call("Gold frames","circle",.150,.0050)
			for s in [-1.,1.]:beads("Gold chain",smooth([Vector3(s*.300,-.066,.200),Vector3(s*.320,-.150,.190),Vector3(s*.300,-.200,.120)],14),18,.007)
		"starshades":
			rim.call("Frames","star",.200,.0085)
			for s in [-1.,1.]:
				for i in 5:ball("Pearl beads",Vector3(s*eye+sin(TAU*i/5.)*.100,cos(TAU*i/5.)*.100-.080,z+.008),Vector3.ONE*.014,7)
		"catglasses":
			rim.call("Frames","circle",.158,.0085)
			for s in [-1.,1.]:
				for e in [-1.,1.]:petal("Frames",X(Vector3(s*eye+e*.046,-.020,z),Vector3(0,0,-e*26.)),.042,.052,.05,1.)
				star("Silver stars",X(Vector3(s*(eye+.066),-.034,z+.010)),.026)
		"monocle":
			for i in 14:petal("Petals",X(Vector3(eye,-.080,z-.004),Vector3(0,0,360.*i/14.))*X(Vector3(0,.070,0),Vector3(14,0,0)),.040,.040,.10)
			cord("Gold frames",ring(.074,48).map(func(p):return Vector3(p.x+eye,p.z-.080,z)),.0055,true,8)
			pad("Glass lenses","circle",X(Vector3(eye,-.080,z-.002)),Vector2(.145,.145),.006,40)
			beads("Gold chain",smooth([Vector3(eye+.070,-.100,z),Vector3(.262,-.170,.220),Vector3(.285,-.200,.140)],14),20,.007)

func clip(id:String)->void:
	on("Head")
	var d:=Vector3(-.72,.62,.62)
	at=lie(hood(d,.010),d+Vector3(.12,0,.25))
	match id:
		"bows":
			bow("Lace",X(Vector3(0,0,-.006)),.27,"",.0)
			bow("Satin bow",X(Vector3.ZERO,Vector3(0,0,8)),.235)
			for i in 8:ball("Pearl beads",Vector3(sin(TAU*i/8.)*.026,cos(TAU*i/8.)*.028+.002,.034),Vector3.ONE*.009,6)
		"roses":
			for q in [[-.045,-.010,.078,"Roses"],[.040,.020,.066,"Roses light"],[.005,-.055,.056,"Roses light"],[-.010,.055,.050,"Roses"],[.062,-.035,.040,"Roses"]]:rose(q[3],X(Vector3(q[0],q[1],.012),Vector3(-q[1]*220.,q[0]*220.,q[0]*900.)),q[2])
			for i in 8:leaf("Leaves",X(Vector3(sin(TAU*i/8.),cos(TAU*i/8.),0)*.050,Vector3(0,0,-45.*i))*X(Vector3.ZERO,Vector3(18,0,0)),.060)
			for i in 9:ball("Pearl beads",Vector3(sin(i*2.4)*.070,cos(i*2.4)*.060,.022),Vector3.ONE*(.008+.004*(i%3)),6)
		"stars":
			star("Glow stars",X(Vector3(-.030,.030,.022),Vector3(0,0,14)),.125)
			for i in 3:ribbon("Satin tail" if i%2==0 else "Satin tail light",range(12).map(func(k):return Vector3(.00+.017*k,.018-.030*i*.6-.0125*k+.006*sin(k*.9+i),.012+.004*i-.0010*k*k*.5)),.026)
			for i in 5:star("Glow stars",X(Vector3(.030+.030*i,.045-.030*i+.02*sin(i*2.),.022-.006*i),Vector3(0,0,i*30.)),.030-.003*i)
		"mooncharm":
			moon("Gold moon",X(Vector3(0,.030,.018),Vector3(0,0,-25)),.130)
			for i in 4:
				var p:=Vector3(-.035+.028*i,.0,.020)
				var low:=.040+.022*((i*2)%3)
				beads("Gold chain",range(8).map(func(k):return p-Vector3(0,low*k/8.,0)),8,.0055)
				star("Glow stars",X(p-Vector3(0,low+.014,0)),.032)
		"butterflyclip":
			butterfly("Glass wings","Glass wings","Gold veins",X(Vector3(0,0,.016),Vector3(-8,0,12)),.20)
			butterfly("Glass wings","Glass wings","Gold veins",X(Vector3(.085,-.060,.014),Vector3(-8,0,-24)),.09)
			for i in 6:ball("Pearl beads",Vector3(-.030+.012*i,-.066-.006*sin(i*1.5),.012),Vector3.ONE*.010,6)
		"candyclip":
			candy(X(Vector3(-.040,.020,.030),Vector3(0,0,24)),.070)
			put(X(Vector3(.045,-.010,.026),Vector3(76,0,0)),func():
				cord("Donut",ring(.026,30),.017,true,12)
				cord("Donut icing",ring(.026,30).map(func(p):return p+Vector3(0,.0045,0)),.0165,true,12)
				for i in 14:ball("Sprinkles" if i%2 else "Candy swirl",Vector3(sin(i*.45),0,cos(i*.45))*(.026+.006*sin(i*3.))+Vector3(0,.021,0),Vector3(.009,.0035,.0035),5,Vector3(0,i*50.,0)))
			candy(X(Vector3(.010,-.056,.024),Vector3(0,0,-30)),.040)

func wrist(id:String)->void:
	for s in ["L","R"]:
		on("Forearm_"+s)
		var side:=-1. if s=="L" else 1.
		var axis:=Vector3(side*.52,-.72,.46).normalized()
		at=Transform3D(Basis(Quaternion(Vector3.DOWN,axis)),Vector3(side*.004,-.002,.004))
		var r:=.073
		match id:
			"frills":
				for k in 2:frill("Lace",func(a):return Vector3(sin(a)*r,.004-.010*k,cos(a)*r),11-k,.026,.018)
				cord("Satin ribbon",ring(r+.003),.0065,true,8)
				bow("Satin ribbon",X(Vector3(0,0,r+.010)),.070)
			"pearlcuffs":
				for k in 3:beads("Pearl beads",ring(r+.002,240).map(func(p):return p+Vector3(0,.014-.014*k,0)),30,.0135,"Pearl accents",6)
				pad("Gold charm","heart",X(Vector3(0,-.030,r+.012)),Vector2(.026,.025),.007,30,true)
			"scrunchies":
				var rows:=[]
				for i in 120:
					var a:=TAU*i/120.
					var row:=PackedVector3Array()
					for j in 12:
						var b:=TAU*j/12.
						var f:=.017*(1.+.24*cos(a*22.)+.10*cos(a*13.+b))
						row.append(Vector3(sin(a)*(r+cos(b)*f),sin(b)*f*1.15,cos(a)*(r+cos(b)*f)))
					rows.append(row)
				rows.append(rows[0])
				sheet("Velvet",rows)
				star("Gold charm",X(Vector3(0,0,r+.020)),.030)
			"starbangles":
				for k in 2:cord("Gold bangle",ring(r+.002).map(func(p):return p+Vector3(0,.010-.020*k,0)),.0042,true,8)
				for i in 8:star("Glow stars",lie(Vector3(sin(TAU*i/8.),0,cos(TAU*i/8.))*(r+.008),Vector3(sin(TAU*i/8.),0,cos(TAU*i/8.))),.032 if i%2==0 else .022)
			"flowercuffs":
				for k in 2:cord("Vine",range(60).map(func(i):
					var a=TAU*i/60.
					return Vector3(sin(a),0,cos(a))*(r+.003*cos(a*8.+k*PI))+Vector3(0,.006*sin(a*8.+k*PI),0)),.0035,true,6)
				for i in 8:
					var a:=TAU*i/8.
					var n:=Vector3(sin(a),0,cos(a))
					if i%2:daisy("Blossoms","Blossom hearts",lie(n*(r+.006),n),.042)
					else:rose("Roses",lie(n*(r+.004),n),.034)
					leaf("Vine",lie(n*(r+.002),n,1.,60.),.026)

# Her foot from the side, front and back, by height; the real mesh where it is met.
func sole(y:float,a:float,off:float)->Vector3:
	var c:=[[-.084,.088,.150,.086],[-.07,.097,.158,.092],[-.04,.101,.162,.095],[0.,.099,.146,.094],[.04,.088,.112,.084],[.07,.076,.086,.073],[.10,.074,.080,.072]]
	var q:Array=c[-1]
	for i in c.size()-1:
		if y<=c[i+1][0]:
			var k:=clampf(inverse_lerp(c[i][0],c[i+1][0],y),0.,1.)
			q=[y,lerpf(c[i][1],c[i+1][1],k),lerpf(c[i][2],c[i+1][2],k),lerpf(c[i][3],c[i+1][3],k)]
			break
	var out:=Vector3(sin(a)*q[1],y,cos(a)*(q[2] if cos(a)>0. else q[3]))
	var flat:=Vector3(sin(a),0,cos(a))
	if y<.075:
		var way:=Vector3(out.x,0,out.z).normalized()
		var hit:Dictionary=feet[str(node.name).right(1)].intersect_ray(Vector3(0,clampf(y,-.076,.07),0)+way*.5,-way)
		if not hit.is_empty() and Vector2(hit.position.x,hit.position.z).length()>Vector2(out.x,out.z).length():out=Vector3(hit.position.x,y,hit.position.z)
	return out+flat*off

func shell(part:String,top:float,dip:float,off:=.010,low:=-.083)->Callable:
	# dip lowers the opening over her toes. Returns the rim, for trimmings.
	var rim:=func(a:float)->Vector3:return sole(top-dip*pow(maxf(0.,cos(a)),1.5),a,off)
	sheet(part,range(12).map(func(i):return PackedVector3Array(range(48).map(func(j):
		var a=TAU*j/48.
		return sole(lerpf(rim.call(a).y,low,i/11.),a,off)))))
	return rim

func shoe(id:String)->void:
	for s in ["L","R"]:
		on("Foot_"+s)
		var side:=-1. if s=="L" else 1.
		var under:=func(part:String,tall:float,off:float)->void:
			sheet(part,range(6).map(func(i):return PackedVector3Array(range(48).map(func(j):return sole(-.0835,TAU*j/48.,off-.004*absf(i-2.5)/2.5)+Vector3(0,tall*i/5.,0)))))
			sheet(part,[PackedVector3Array(range(48).map(func(j):return sole(-.0835,TAU*j/48.,off-.004))),PackedVector3Array(range(48).map(func(_j):return Vector3(0,-.0835,.02)))])
		var edge:=func(rim:Callable,n:int)->Array:return range(n).map(func(i):return rim.call(TAU*i/n))
		match id:
			"bunnyslippers":
				var rim:=shell("Fluff bunny",.040,.028,.014)
				under.call("Sole",.016,.018)
				fluff("Fluff bunny",edge.call(rim,30),.026)
				for e in [-1.,1.]:
					put(X(Vector3(e*.036,.020,.110),Vector3(-38,0,-e*16.)),func():
						ball("Fluff bunny",Vector3(0,.046,0),Vector3(.040,.108,.024),10)
						ball("Ear pink",Vector3(0,.046,.009),Vector3(.022,.078,.012),9))
					ball("Eyes",Vector3(e*.034,-.030,.166),Vector3(.013,.017,.008),8)
					ball("Ear pink",Vector3(e*.054,-.048,.154),Vector3(.020,.012,.010),7)
				pad("Nose","heart",X(Vector3(0,-.042,.177)),Vector2(.015,.013),.005,24)
				fluff("Fluff bunny",[Vector3(0,-.015,-.112)],.040)
			"starplatforms":
				var rim:=shell("Satin shoe",.030,.040,.010,-.052)
				under.call("Platform",.036,.016)
				cord("Satin shoe",edge.call(rim,60),.005,true,6)
				for i in 14:
					var a:=TAU*i/14.
					var p:=sole(-.066,a,.018)
					star("Glow stars",lie(p,Vector3(sin(a),0,cos(a))),.026)
				for k in 2:cord("Straps",range(17).map(func(i):
					var a:=lerpf(-1.45,1.45,i/16.)
					return sole(.018+.026*k,a,.016)),.0075,false,8,.5)
				star("Glow stars",X(Vector3(0,.022,.156),Vector3(-30,0,0)),.072)
			"cloudbooties":
				shell("Knit boot",.092,.0,.012)
				under.call("Sole",.016,.018)
				for k in 7:cord("Knit boot",range(48).map(func(i):return sole(.060-.020*k,TAU*i/48.,.0135)),.0048,true,6)
				for i in 9:
					var a:=TAU*i/9.
					put(lie(sole(.086,a,.018),Vector3(sin(a),.1,cos(a))),func():puff("Fluff clouds",Vector3.ZERO,Vector3(.066,.044,.040),7))
				put(X(Vector3(side*.010,-.004,.158),Vector3(-22,0,0)),func():puff("Fluff clouds",Vector3.ZERO,Vector3(.080,.048,.034)))
				star("Glow stars",X(Vector3(side*.034,.018,.158),Vector3(-22,0,14)),.036)
			"maryjanes":
				var rim:=shell("Satin shoe",.012,.032,.010)
				under.call("Sole",.018,.016)
				cord("Satin shoe",edge.call(rim,60),.005,true,6)
				for k in 2:frill("Socks lace",func(a):return sole(.088-.010*k,a,.004),15,.024,.012)
				cord("Straps",range(17).map(func(i):return sole(.034,lerpf(-1.55,1.55,i/16.),.012)),.0085,false,8,.5)
				bow("Satin bow",X(Vector3(0,-.006,.160),Vector3(-34,0,0)),.105,"Pearl beads",.4)
				ball("Pearl beads",sole(.034,side*1.35,.020),Vector3.ONE*.016,8)
			"berryshoes":
				var rim:=shell("Strawberry",.036,.026,.012)
				under.call("Sole",.018,.017)
				for row in 4:
					for i in 13:
						var a:=TAU*(i+.5*(row%2))/13.
						var p:=sole(-.050+.022*row,a,.013)
						if p.y<rim.call(a).y-.008:ball("Seeds",p,Vector3(.008,.013,.006),5,Vector3(0,rad_to_deg(a),0))
				for i in 13:
					var a:=TAU*i/13.
					leaf("Leaves",lie(rim.call(a),Vector3(sin(a),.45,cos(a)),1.,180.),.050)
				cord("Leaves",edge.call(rim,60),.007,true,6)
				blossom("Blossoms","Blossom hearts",X(Vector3(side*.020,.006,.156),Vector3(-34,side*8.,0)),.066)
				blossom("Blossoms","Blossom hearts",X(Vector3(-side*.026,-.004,.160),Vector3(-30,0,30)),.042)
			"rosebooties":
				shell("Velvet boot",.094,.0,.012)
				under.call("Sole",.020,.017)
				for k in 2:frill("Lace",func(a):return sole(.098-.012*k,a,.012),15,.024,.014)
				for i in 5:
					var y:=-.014+.018*i
					for e in [-1.,1.]:cord("Satin laces",[sole(y,e*-.30,.015),sole(y+.009,0.,.019),sole(y+.018,e*.30,.015)],.003,false,6)
				bow("Satin laces",X(Vector3(0,.072,.106),Vector3(-6,0,0)),.085)
				rose("Roses",X(Vector3(side*.022,-.026,.168),Vector3(-16,side*10.,0)),.052)
				rose("Roses",X(Vector3(-side*.022,-.034,.168),Vector3(-14,-side*8.,40)),.036)
				for i in 4:leaf("Leaves",X(Vector3(0,-.032,.166),Vector3(-16,0,45.+90.*i)),.052)

# --- wings and packs -------------------------------------------------------
func back(id:String)->void:
	if id=="bigbow":
		on("Back")
		at=X(Vector3(0,-.02,-.055),Vector3(0,180,0))
		bow("Lace",X(Vector3(0,0,-.012)),.64,"",.0)
		bow("Satin bow",X(Vector3.ZERO),.57,"Satin lining",.72)
		for q in [[0.,.01,.090],[-.055,-.030,.060],[.055,-.028,.060]]:rose("Roses",X(Vector3(q[0],q[1],.105),Vector3(0,q[0]*400.,q[0]*900.)),q[2])
		for i in 6:leaf("Leaves",X(Vector3(0,-.01,.095),Vector3(12,0,60.*i+30.)),.105)
		return
	if id=="berrypack":
		on("Back")
		put(X(Vector3(0,.060,-.105)),func():
			ball("Fluff strawberry",Vector3(0,-.085,0),Vector3(.230,.220,.150),18)
			ball("Fluff strawberry",Vector3(0,-.128,0),Vector3(.186,.168,.130),14)
			for i in 30:
				var u:=.35+1.9*fmod(i*.377,1.)
				var a:=TAU*fmod(i*.618,1.)
				ball("Seeds",Vector3(sin(u)*cos(a)*.117,cos(u)*.112-.085,sin(u)*sin(a)*.077),Vector3(.009,.015,.009),5)
			for i in 8:leaf("Leaves",X(Vector3(0,.034,0),Vector3(0,45.*i,0))*X(Vector3.ZERO,Vector3(106,0,0)),.120)
			cord("Leaves",smooth([Vector3(0,.018,0),Vector3(.006,.046,0),Vector3(.026,.066,0)]),[.010,.007,.009],false,7)
			for s in [-1.,1.]:
				ball("Smile",Vector3(s*.034,-.080,-.076),Vector3(.013,.018,.008),8)
				ball("Blush",Vector3(s*.058,-.098,-.070),Vector3(.022,.013,.008),7)
			cord("Smile",smooth([Vector3(-.014,-.096,-.077),Vector3(-.007,-.103,-.077),Vector3(0,-.097,-.077),Vector3(.007,-.103,-.077),Vector3(.014,-.096,-.077)]),.0022,false,5))
		for s in [-1.,1.]:
			# Straps run over the shoulders to the front of the body.
			cord("Straps",smooth([Vector3(s*.075,.045,-.045),Vector3(s*.098,.088,.040),Vector3(s*.118,.070,.170),Vector3(s*.135,.000,.225),Vector3(s*.150,-.070,.170),Vector3(s*.120,-.090,-.030)]),.0095,false,8,.6)
			pad("Gold buckle","square",X(Vector3(s*.137,.000,.236),Vector3(0,s*24.,0)),Vector2(.026,.026),.006,24)
		return
	for s in [-1.,1.]:
		on("Back","flap_l" if s<0. else "flap_r",Vector3(s*.030,.01,-.020))
		# Wings lie on the XY plane, root at the origin, spreading along s.
		var fan:=func(deg:float)->Transform3D:return X(Vector3.ZERO,Vector3(0,s*14.,-s*deg))
		match id:
			"butterfly":
				for w in [["Glass upper",54.,.33,.42],["Glass lower",118.,.26,.31]]:
					petal(w[0],fan.call(w[1]),w[2],w[3],-.03)
					put(fan.call(w[1])*X(Vector3(0,0,.0)),func():
						var edge:=[]
						for i in 40:
							var a:=PI*(i+.5)/40.
							var t:=.5-.5*cos(a)
							edge.append(t)
						for v in 7:
							var u:=(v-3)/3.2
							var line:=range(9).map(func(k):
								var t=k/8.*.93
								return Vector3(u*w[2]*.5*sin(PI*pow(t,1.25)*.96+.06)*.9,w[3]*(t-.10*u*u*t),-.03*w[3]*t*t+w[2]*.15*u*u*(1.-t*.5)))
							cord("Gold veins",line,[.0045,.0032,.0022],false,6)
						for side in [-1.,1.]:
							cord("Gold veins",range(17).map(func(k):
								var t=k/16.
								return Vector3(side*w[2]*.5*pow(sin(PI*pow(t,1.25)*.96+.06),.55),w[3]*(t-.10*t),-.03*w[3]*t*t*.9+w[2]*.15*(1.-t*.5))),.0062,false,7)
						for i in 5:ball("Pearl spots",Vector3((i-2)*w[2]*.17,w[3]*(.86-.035*absf(i-2.)*absf(i-2.)),w[2]*.03),Vector3(.026,.026,.012)*(1.-.12*absf(i-2.)),8))
			"crystal":
				for i in 7:
					var deg:=22.+20.*i
					var long:=.42-.040*absf(i-1.5)-.018*i
					crystal("Glass crystals" if i%2==0 else "Glass tips",fan.call(deg)*X(Vector3(0,.035,-.004*i)),.052-.003*i,long)
					crystal("Glow core",fan.call(deg)*X(Vector3(0,.045,-.004*i)),.018,long*.72)
				ball("Glow core",Vector3(s*.012,0,0),Vector3.ONE*.050,8)
			"cloudwings":
				for q in [[.09,.05,.17],[.20,.13,.19],[.31,.20,.16],[.18,.00,.15],[.29,.07,.15],[.10,-.07,.12],[.21,-.10,.11]]:
					puff("Fluff clouds",Vector3(s*q[0],q[1],-.012),Vector3(q[2],q[2]*.80,q[2]*.52),9)
				for q in [[.13,-.115,.085],[.26,-.035,.095],[.37,.125,.095]]:puff("Fluff blush",Vector3(s*q[0],q[1],-.020),Vector3(q[2],q[2]*.75,q[2]*.5),8)
				for i in 4:star("Glow stars",X(Vector3(s*(.12+.075*i),.075+.045*i*(1. if i<3 else .6),-.075),Vector3(0,180,i*20.)),.046)
				for i in 3:star("Glow stars",X(Vector3(s*(.16+.08*i),.045+.06*i,.055),Vector3(0,0,i*20.)),.040)
			"bat":
				var tips:=[Vector3(.12,.24,0),Vector3(.33,.21,0),Vector3(.36,.02,0),Vector3(.26,-.13,0),Vector3(.09,-.14,0)]
				for i in 4:
					var a:Vector3=tips[i]
					var b:Vector3=tips[i+1]
					for face in 2:
						sheet("Velvet wings" if face else "Satin lining",range(9).map(func(k):
							return PackedVector3Array(range(13).map(func(j):
								var u=j/12.
								var rim:=a.lerp(b,u)*(1.-.20*sin(PI*u))
								var p=rim*(k/8.)
								return Vector3(s*p.x,p.y,-.012*sin(PI*k/8.)*sin(PI*u)*2.-(.006 if face else 0.))))),false)
				for t in tips:
					cord("Velvet wings",smooth([Vector3.ZERO,Vector3(s*t.x*.55,t.y*.55+.018,-.006),Vector3(s*t.x,t.y,-.003)]),[.013,.010,.007],false,8)
					ball("Velvet wings",Vector3(s*t.x,t.y,-.003),Vector3.ONE*.026,8)
				for q in [[.15,.09,.060],[.23,.03,.046],[.13,-.03,.038]]:
					for z in [[.006,0.],[-.020,180.]]:pad("Hearts","heart",X(Vector3(s*q[0],q[1],z[0]),Vector3(0,z[1],-s*14.)),Vector2(q[2],q[2]),.010,36)
				bow("Satin bow",X(Vector3(s*.115,.245,-.004),Vector3(0,0,-s*10.)),.10)
			"dragonfly":
				for w in [[48.,.115,.46],[78.,.110,.42],[112.,.095,.32]]:
					petal("Glass wings",fan.call(w[0]),w[1],w[2],-.02)
					put(fan.call(w[0]),func():
						for v in 5:
							var u:=(v-2)/2.3
							cord("Silver veins",range(9).map(func(k):return Vector3(u*w[1]*.45*sin(PI*pow(k/8.*.95,1.25)*.96+.06),w[2]*k/8.*.95,w[1]*.15*u*u*(1.-k/16.))),[.0032,.0022,.0012],false,5)
						for k in 6:
							var t:=.18+.13*k
							cord("Silver veins",range(7).map(func(j):
								var u=j/3.-1.
								return Vector3(u*w[1]*.40,w[2]*(t+.02*sin(j*2.)),w[1]*.15*u*u*(1.-t*.5)*.8)),.0011,false,4)
						for side in [-1.,1.]:cord("Glass edges",range(17).map(func(k):
							var t=k/16.
							return Vector3(side*w[1]*.5*pow(sin(PI*pow(t,1.25)*.96+.06),.55),w[2]*t*.92,w[1]*.15*(1.-t*.5))),.0042,false,6)
						ball("Glow dew",Vector3(0,w[2]*.88,.012),Vector3(.030,.018,.010),8))
			"feather":
				for layer in 3:
					var n:int=[9,8,6][layer]
					for i in n:
						var deg:=lerpf(18.,150.,i/float(n-1))
						var long:float=(.40-.10*layer)*(1.-.42*pow(i/float(n-1),1.4))
						feather(["Feathers blue","Feathers yellow","Feathers pink"][layer],"Gold shafts",fan.call(deg)*X(Vector3(0,.01,.010-.012*layer)),long)

func feather(part:String,shaft:String,x:Transform3D,size:float)->void:
	put(x,func():
		for s in [-1.,1.]:
			for i in 11:
				var t:=.10+.082*i
				petal(part,X(Vector3(0,size*t,0),Vector3(0,0,-s*(44.-22.*t)))*X(Vector3.ZERO,Vector3(4,0,0)),size*.075,size*(.10+.17*sin(PI*clampf(t*.95,0.,1.))),.04,.7)
		petal(part,X(Vector3(0,size*.86,0)),size*.09,size*.16,.02,.7)
		cord(shaft,[Vector3.ZERO,Vector3(0,.5,.004)*size,Vector3(0,.96,0)*size],[.012*size,.008*size,.003*size],false,6))

# --- patches: .10 m wide, lying on +Z --------------------------------------
func patch(id:String)->void:
	on("Patch")
	var base:=func(shape:String,w:float,h:float)->void:
		# A felt backing with a raised edge and hand stitches.
		pad("Border",shape,X(Vector3.ZERO),Vector2(w,h),.007,60)
		var line:=outline(shape,120).map(func(p):return Vector3(p.x*w*.95,p.y*h*.95,.0025))
		cord("Border",line,.0026,true,7)
		if cloth.has("Stitches"):stitches("Stitches",outline(shape,120).map(func(p):return Vector3(p.x*w*.85,p.y*h*.85,.0055)),20,.0017)
	var eyes:=func(gap:float,y:float,z:float,size:float)->void:
		for s in [-1.,1.]:
			ball("Eyes",Vector3(s*gap,y,z),Vector3(.8,1.,.5)*size,8)
			if cloth.has("Blush"):ball("Blush",Vector3(s*gap*1.55,y-size*.85,z-.0012),Vector3(1.4,.8,.4)*size,7)
	match id:
		"heart":
			base.call("heart",.112,.108)
			pad("Felt","heart",X(Vector3(0,.001,.004)),Vector2(.080,.077),.013,48)
			stitches("Stitches",outline("heart",120).map(func(p):return Vector3(p.x*.068,p.y*.066+.001,.0115)),16,.0014)
			ball("Pearl button",Vector3(0,.004,.017),Vector3(.018,.018,.007),10)
			for i in 4:ball("Stitches",Vector3(-.0025 if i%2 else .0025,.004+(.0025 if i<2 else -.0025),.0205),Vector3.ONE*.0022,5)
		"star":
			base.call("star",.122,.122)
			pad("Felt","star",X(Vector3(0,0,.004)),Vector2(.090,.090),.014,60)
			crystal("Glow gem",X(Vector3(0,-.001,.014),Vector3(90,0,0)),.026,.010)
			for i in 5:ball("Stitches",Vector3(sin(TAU*i/5.),cos(TAU*i/5.),0)*.030+Vector3(0,0,.012),Vector3.ONE*.005,6)
		"berry":
			base.call("circle",.112,.112)
			berry(X(Vector3(0,.034,.006))*Transform3D(Basis.from_scale(Vector3(1.,1.,.5)),Vector3.ZERO),.066)
		"bunny":
			base.call("circle",.112,.112)
			for s in [-1.,1.]:
				ball("Felt",Vector3(s*.017,.040,.007),Vector3(.022,.060,.012),10,Vector3(0,0,-s*10.))
				ball("Ear pink",Vector3(s*.017,.040,.0115),Vector3(.011,.042,.006),8,Vector3(0,0,-s*10.))
			ball("Felt",Vector3(0,-.008,.007),Vector3(.072,.056,.022),14)
			eyes.call(.017,-.008,.0170,.0075)
			ball("Ear pink",Vector3(0,-.015,.0185),Vector3(.007,.005,.003),6)
		"bear":
			base.call("scallop",.114,.114)
			for s in [-1.,1.]:
				ball("Felt",Vector3(s*.028,.027,.007),Vector3(.030,.030,.014),10)
				ball("Muzzle",Vector3(s*.028,.027,.0125),Vector3(.016,.016,.006),8)
			ball("Felt",Vector3(0,-.003,.007),Vector3(.076,.066,.022),14)
			ball("Muzzle",Vector3(0,-.013,.0155),Vector3(.034,.025,.010),10)
			eyes.call(.018,.004,.0170,.0075)
			ball("Eyes",Vector3(0,-.008,.0210),Vector3(.010,.007,.004),7)
			cord("Eyes",[Vector3(-.006,-.018,.0195),Vector3(0,-.014,.0205),Vector3(.006,-.018,.0195)],.0009,false,5)
		"cloud":
			for i in 3:cord(["Red arc","Yellow arc","Blue arc"][i],range(21).map(func(k):return Vector3(cos(PI*k/20.)*(.046-.0095*i),.004+sin(PI*k/20.)*(.046-.0095*i),.005)),.0052,false,8)
			for s in [-1.,1.]:puff("Fluff cloud",Vector3(s*.036,-.004,.006),Vector3(.050,.034,.020),8)
			puff("Fluff cloud",Vector3(0,-.012,.010),Vector3(.082,.044,.024),9)
			eyes.call(.013,-.012,.0215,.0065)
		"moon":
			base.call("circle",.112,.112)
			moon("Felt",X(Vector3(-.004,0,.012),Vector3(0,0,-20)),.088)
			cord("Eyes",smooth([Vector3(-.036,.004,.0205),Vector3(-.031,.0005,.0212),Vector3(-.026,.004,.0205)]),.0011,false,5)
			for q in [[.018,.022,.022],[.030,-.006,.016],[.012,-.022,.013]]:star("Glow stars",X(Vector3(q[0],q[1],.010),Vector3(0,0,q[0]*900.)),q[2])
		"cherry":
			base.call("circle",.112,.112)
			for s in [-1.,1.]:
				ball("Cherry",Vector3(s*.019,-.018,.012),Vector3(.036,.035,.026),12)
				ball("Shine",Vector3(s*.019-.007,-.010,.0235),Vector3(.007,.010,.003),6,Vector3(0,0,-25))
				cord("Stem",smooth([Vector3(s*.019,-.004,.014),Vector3(s*.012,.018,.012),Vector3(.004,.036,.010)]),.0018,false,6)
			for s in [-1.,1.]:leaf("Leaves",X(Vector3(.004,.034,.010),Vector3(0,0,-s*68.)),.034)
		"daisy":
			base.call("scallop",.114,.114)
			daisy("Blossoms","Blossom hearts",X(Vector3(0,0,.007)),.096,12)
			for i in 9:ball("Stitches",Vector3(sin(i*2.4),cos(i*2.4),0)*.0035*sqrt(i)+Vector3(0,0,.021),Vector3.ONE*.0032,5)
		"mushroom":
			base.call("circle",.112,.112)
			ball("Stalk",Vector3(0,-.020,.009),Vector3(.036,.044,.020),11)
			ball("Cap",Vector3(0,.010,.010),Vector3(.080,.050,.030),14)
			for q in [[0.,.020,.014],[-.022,.010,.011],[.023,.011,.010],[-.010,.004,.007],[.012,.000,.007]]:ball("Spots",Vector3(q[0],q[1],.0235-absf(q[0])*.18),Vector3(q[2],q[2]*.85,.005),7)
			eyes.call(.007,-.022,.0185,.0050)
		"blush":
			pad("Blush","circle",X(Vector3.ZERO),Vector2(.120,.078),.006,48)
			for i in 3:cord("Shine",[Vector3((i-1)*.026-.007,-.014,.0062),Vector3((i-1)*.026+.007,.014,.0062)],.0030,false,6)
		"bandage":
			put(X(Vector3.ZERO,Vector3(0,0,28)),func():
				pad("Bandage","square",X(Vector3.ZERO),Vector2(.122,.040),.007,48)
				for s in [-1.,1.]:
					ball("Bandage",Vector3(s*.056,0,.002),Vector3(.030,.038,.011),9)
					for i in 6:ball("Dots",Vector3(s*(.032+.010*(i%3)),.008 if i<3 else -.008,.0072),Vector3(.0035,.0035,.0015),5)
				pad("Pad","square",X(Vector3(0,0,.004)),Vector2(.042,.036),.006,40)
				pad("Heart","heart",X(Vector3(0,0,.009)),Vector2(.024,.023),.007,32))
		"cupcake":
			base.call("circle",.114,.114)
			put(X(Vector3(0,-.022,.008))*Transform3D(Basis.from_scale(Vector3(1,1,.45)),Vector3.ZERO),func():turn("Paper cup",[Vector2(.034,.016),Vector2(.030,.0),Vector2(.025,-.018)],72,18,.07))
			for k in 4:ball("Frosting",Vector3(0,-.004+.0115*k,.010),Vector3(.072-.017*k,.021,.032-.005*k),12)
			for i in 12:ball("Sprinkles",Vector3(sin(i*2.4)*.024*(1.-i*.03),-.002+.028*fmod(i*.37,1.),.0245-.004*absf(sin(i*2.4))),Vector3(.007,.0028,.0028),5,Vector3(0,0,i*50.))
			ball("Cherry",Vector3(0,.042,.014),Vector3.ONE*.016,9)
		"butterfly":
			butterfly("Border","Border","Gold veins",X(Vector3(0,0,.001)),.128)
			butterfly("Upper wings","Lower wings","Gold veins",X(Vector3(0,0,.005)),.112)
		"planet":
			base.call("circle",.114,.114)
			put(X(Vector3(0,0,.012),Vector3(20,0,-18)),func():
				ball("Planet",Vector3.ZERO,Vector3(.056,.056,.034),14)
				for y in [-.012,.004,.016]:cord("Planet bands",range(15).map(func(k):
					var a:=lerpf(-1.4,1.4,k/14.)
					var r:=sqrt(maxf(0.,.0282*.0282-y*y))
					return Vector3(sin(a)*r,y,cos(a)*r*.62)),.0019,false,5)
				cord("Gold ring",ring(.045,48,.55),.0030,true,7))
			for i in 6:star("Glow stars",X(Vector3(sin(i*1.05+.4)*.043,cos(i*1.05+.4)*.043,.007),Vector3(0,0,i*30.)),.010+.005*(i%2))
		"letter":
			base.call("square",.120,.092)
			pad("Paper","square",X(Vector3(0,0,.004)),Vector2(.096,.068),.008,48)
			for s in [-1.,1.]:cord("Paper fold",[Vector3(s*.044,.029,.0095),Vector3(0,-.002,.0130)],.0016,false,5)
			for s in [-1.,1.]:cord("Paper fold",[Vector3(s*.044,-.029,.0090),Vector3(s*.014,-.008,.0120)],.0012,false,5)
			pad("Heart","heart",X(Vector3(0,-.002,.011)),Vector2(.030,.028),.008,36)
		"gem":
			pad("Gold setting","scallop",X(Vector3.ZERO),Vector2(.088,.100),.009,72)
			put(X(Vector3(0,0,.008))*Transform3D(Basis.from_scale(Vector3(1.,1.18,1.)),Vector3.ZERO),func():
				for i in 8:
					var a:=TAU*i/8.
					var b:=TAU*(i+1)/8.
					var p:=Vector3(sin(a),cos(a),0)*.032
					var q:=Vector3(sin(b),cos(b),0)*.032
					var up:=Vector3(0,0,.012)
					sheet("Glass gem",[PackedVector3Array([p,q]),PackedVector3Array([p*.58+up,q*.58+up])],false)
					sheet("Glass gem",[PackedVector3Array([p*.58+up,q*.58+up]),PackedVector3Array([up,up])],false))
			for i in 16:ball("Pearl beads",Vector3(sin(TAU*i/16.)*.040,cos(TAU*i/16.)*.046,.006),Vector3.ONE*.0085,7)

func eyes(id:String)->void:
	for s in ["L","R"]:
		on("Eye_"+s)
		var side:=-1. if s=="L" else 1.
		var big:=X(Vector3(-.011,.020,.013))
		match id:
			"stars":star("Glow stars",big,.034);star("Glow stars",X(Vector3(.012,-.020,.013),Vector3(0,0,20)),.018)
			"hearts":pad("Glow hearts","heart",big,Vector2(.030,.028),.006,30);pad("Glow hearts","heart",X(Vector3(.011,-.020,.012),Vector3(0,0,-14)),Vector2(.016,.015),.005,24)
			"twinkle":
				for i in 4:petal("Glow twinkle",X(Vector3(-.009,.017,.015),Vector3(0,0,90.*i)),.011,.026 if i%2==0 else .017,.0,1.)
				ball("Glow twinkle",Vector3(.011,-.021,.012),Vector3(.013,.015,.005),7)
			"lashes":
				for i in 3:cord("Lashes",smooth([Vector3(side*(.014+.007*i),.044-.013*i,.008),Vector3(side*(.027+.008*i),.053-.012*i,.012),Vector3(side*(.036+.008*i),.066-.012*i,.012)]),[.0040,.0030,.0010],false,6)
				ball("Glow shine",Vector3(-.009,.020,.012),Vector3(.015,.018,.005),7)
		ball("Glow shine",Vector3(.006,-.032,.011),Vector3(.009,.009,.004),6)

# --- auras: a few kinds of mote, about .1 m wide ----------------------------
func aura(id:String)->void:
	var mote:=func(i:int)->void:on("Mote%d"%i)
	match id:
		"hearts":
			mote.call(0);pad("Glow hearts","heart",X(Vector3.ZERO),Vector2(.095,.090),.026,40,true)
			mote.call(1);pad("Satin hearts","heart",X(Vector3.ZERO,Vector3(0,0,12)),Vector2(.060,.057),.018,36,true);pad("Glow hearts","heart",X(Vector3(.034,.026,0),Vector3(0,0,-14)),Vector2(.032,.030),.010,30,true)
		"stars":
			mote.call(0);star("Glow stars",X(Vector3.ZERO),.080)
			mote.call(1);star("Gold stars",X(Vector3.ZERO),.050);ball("Glow stars",Vector3(.032,.024,0),Vector3.ONE*.012,6);ball("Glow stars",Vector3(-.028,-.026,0),Vector3.ONE*.009,6)
			mote.call(2)
			for i in 4:petal("Glow stars",X(Vector3.ZERO,Vector3(0,0,90.*i)),.018,.044 if i%2 else .058,.0,1.)
		"rosefall":
			mote.call(0);petal("Petals deep",X(Vector3(0,-.03,0)),.062,.072,.34)
			mote.call(1);petal("Petals light",X(Vector3(0,-.025,0)),.050,.060,.42)
			mote.call(2);rose("Petals deep",X(Vector3.ZERO),.062)
		"clouds":
			mote.call(0);puff("Fluff clouds",Vector3.ZERO,Vector3(.140,.085,.075),10)
			mote.call(1);puff("Fluff blush",Vector3.ZERO,Vector3(.095,.060,.055),8)
		"butterflies":
			for i in 3:
				mote.call(i)
				var wing:="Glass wings pink" if i==1 else "Glass wings"
				for s in [-1.,1.]:
					on("Mote%d"%i,"flap_l" if s<0. else "flap_r")
					petal(wing,X(Vector3.ZERO,Vector3(0,0,-s*52.)),.056,.066,.05)
					petal(wing,X(Vector3.ZERO,Vector3(0,0,-s*124.)),.044,.048,.05)
					for v in [-1.,0.,1.]:put(X(Vector3(0,0,.002),Vector3(0,0,-s*52.)),func():cord("Gold bodies",[Vector3.ZERO,Vector3(v*.016,.050,.004)],.0011,false,4))
				mote.call(i)
				ball("Gold bodies",Vector3.ZERO,Vector3(.010,.040,.010),8)
				for s in [-1.,1.]:cord("Gold bodies",[Vector3(0,.018,0),Vector3(s*.008,.032,.002),Vector3(s*.016,.037,.004)],.0010,false,4)
		"moondust":
			mote.call(0);moon("Glow moons",X(Vector3.ZERO,Vector3(0,0,-20)),.090)
			for i in 2:
				mote.call(1+i)
				for k in 5:ball("Glow dust",Vector3(sin(k*2.4),cos(k*2.4),sin(k*1.3))*(.010+.008*k),Vector3.ONE*(.012-.0016*k),6)
		"snow":
			mote.call(0);snowflake("Glow snowflakes",X(Vector3.ZERO),.090)
			mote.call(1);snowflake("Glow snowflakes",X(Vector3.ZERO),.055)
			mote.call(2);ball("Pearl snow",Vector3.ZERO,Vector3.ONE*.022,8);ball("Pearl snow",Vector3(.026,.018,0),Vector3.ONE*.012,6)
		"blossoms":
			mote.call(0);blossom("Blossoms","Blossom hearts",X(Vector3.ZERO),.085)
			mote.call(1);petal("Petals light",X(Vector3(0,-.02,0)),.036,.046,.30)
			mote.call(2);petal("Blossoms",X(Vector3(0,-.02,0)),.032,.040,.38)
		"pearls":
			mote.call(0);ball("Pearl beads",Vector3.ZERO,Vector3.ONE*.036,12)
			mote.call(1);ball("Pearl accents",Vector3.ZERO,Vector3.ONE*.026,10)
			mote.call(2);ball("Pearl beads",Vector3.ZERO,Vector3.ONE*.018,8);ball("Pearl accents",Vector3(.020,.012,0),Vector3.ONE*.011,7)
		"ribbons":
			for i in 2:
				mote.call(i)
				ribbon("Satin ribbon" if i==0 else "Satin ribbon light",range(28).map(func(k):return Vector3(.020*cos(k*.55),-.060+.0045*k,.020*sin(k*.55))),.016,Vector3.UP)
			mote.call(2);star("Glow stars",X(Vector3.ZERO),.045)
		"candy":
			mote.call(0);candy(X(Vector3.ZERO,Vector3(0,0,20)),.060)
			mote.call(1);star("Glow stars",X(Vector3.ZERO),.042)
			mote.call(2)
			cord("Candy white",[Vector3(0,-.050,0),Vector3(0,.010,0)],.0035,false,6)
			candy(X(Vector3(0,.022,0)),.058,"")
		"feathers":
			mote.call(0);feather("Feathers white","Gold shafts",X(Vector3(0,-.06,0),Vector3(0,0,12)),.125)
			mote.call(1);feather("Feathers blue","Gold shafts",X(Vector3(0,-.045,0),Vector3(0,0,-10)),.092)
		"bubbles":
			for i in 3:
				mote.call(i)
				var size:float=[.082,.054,.036][i]
				ball("Glass bubbles" if i!=1 else "Glass bubbles pink",Vector3.ZERO,Vector3.ONE*size,14)
				ball("Glow shine",Vector3(-.22,.24,.30)*size,Vector3(.20,.12,.08)*size,7,Vector3(0,0,35))
				ball("Glow shine",Vector3(.20,-.24,.30)*size,Vector3(.08,.06,.04)*size,6)
		"berries":
			mote.call(0);berry(X(Vector3(0,.030,0),Vector3(0,0,10)),.066)
			mote.call(1);blossom("Blossoms","Blossom hearts",X(Vector3.ZERO),.070)
		"fireflies":
			for i in 2:
				mote.call(i)
				ball("Glow fireflies",Vector3.ZERO,Vector3.ONE*(.032-.009*i),9)
				cord("Glow halo",ring(.034-.009*i,24).map(func(p):return Vector3(p.x,p.z,0)),.0012,true,5)
		"music":
			mote.call(0)
			ball("Notes",Vector3(-.014,-.036,0),Vector3(.034,.025,.016),10,Vector3(0,0,24))
			cord("Notes",[Vector3(.001,-.032,0),Vector3(.001,.042,0)],.0035,false,7)
			ribbon("Notes",smooth([Vector3(.001,.040,0),Vector3(.018,.026,0),Vector3(.024,.006,0),Vector3(.016,-.008,0)]),.011)
			mote.call(1)
			for s in [-1.,1.]:
				ball("Notes pink",Vector3(s*.026-.010,-.034+.004*s,0),Vector3(.028,.021,.014),9,Vector3(0,0,24))
				cord("Notes pink",[Vector3(s*.026+.002,-.030+.004*s,0),Vector3(s*.026+.002,.036+.006*s,0)],.0030,false,6)
			ribbon("Notes pink",[Vector3(-.026,.028,0),Vector3(.030,.040,0)],.013)
			mote.call(2);star("Glow stars",X(Vector3.ZERO),.036)
	on("Light");light(1.9,Vector3.ZERO)

func sew(spot:String,id:String,colors:Dictionary)->Node3D:
	var out:=start(colors)
	match spot:
		"shared_dress":dress(id)
		"shared_hat":hat(id)
		"shared_halo":halo(id)
		"shared_back":back(id)
		"shared_neck":neck(id)
		"shared_face":face(id)
		"shared_clip":clip(id)
		"shared_wrist":wrist(id)
		"shared_shoes":shoe(id)
		"shared_aura":aura(id)
		"shared_eyes":eyes(id)
		"patch":
			patch(id)
			# Curved like her tummy, so the rim lies down on round cloth.
			for g in _geo.values():
				for i in g[0].size():g[0][i].z+=.003-(g[0][i].x*g[0][i].x+g[0][i].y*g[0][i].y)/.5
	finish()
	return out
