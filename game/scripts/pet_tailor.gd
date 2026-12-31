extends "res://scripts/play_tailor.gd"
## Sculpts the pets of play/pets_data.gd like clay: rounded lumps that melt
## into one smooth skin, with the markings painted into it. Written in
## centimetres in the pet's own space, standing on y=0, front toward +Z.
## Each joint is a node of its own, so play/pet.gd can move it.
const Pets := preload("res://play/pets_data.gd")
const CM := .01
enum {FUR,BELLY,MARK,BLUSH}

var _lumps:=[] # [kind, Transform3D to local or start, radii or end, melt, cut, slot, r0, r1]
var _dabs:=[] # [slot, Transform3D to local, radii, softness] or [slot, Callable]
var _coat:ShaderMaterial
var _joints:={}
var _box:=AABB()

static func P(x:float,y:float,z:float)->Vector3:return Vector3(x,y,z)

func pet(id:String)->Node3D:
	start({"Strawberry":"#EE4F68","Seeds":"#FFE39A","Leaves":"#6FAE62"})
	piece.name="Pet"
	_joints={}
	_coat=ShaderMaterial.new()
	_coat.shader=Pets.SHADER if id not in Pets.CLEAR else Pets.CLEAR_SHADER
	var colours:Array=Pets.LIST[id].colours
	for i in 3:_coat.set_shader_parameter(["fur","belly","mark"][i],Color(colours[i]))
	_coat.set_shader_parameter("glow",.55 if id in Pets.GLOWS else 0.)
	call(id)
	finish()
	if _joints.has("Open"):_joints.Open.visible=false
	for m in piece.find_children("*","MeshInstance3D",true,false):m.layers=1
	return piece

# --- joints ------------------------------------------------------------------
## Everything after this belongs to the joint; coordinates stay the pet's own.
func joint(name:String,where:Vector3,parent:="Body")->void:
	finish()
	var n:=Node3D.new()
	n.name=name
	var root:Node3D=_joints.get(parent,piece)
	root.add_child(n)
	n.position=where*CM-(root.get_meta("spot") if root!=piece else V)
	n.set_meta("spot",where*CM)
	_joints[name]=n
	node=n
	at=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*CM),-where*CM)

## Goes on with an earlier joint.
func rejoin(joint_:Node3D)->void:
	finish()
	node=joint_
	at=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*CM),-node.get_meta("spot"))

func mark(name:String,where:Vector3,parent:String,wide:float,tilt:=0.)->void:
	joint(name,where,parent)
	node.scale=Vector3.ONE*wide
	node.rotation.x=deg_to_rad(tilt)

# --- clay --------------------------------------------------------------------
func lump(p:Vector3,size:Vector3,slot:=FUR,rot:=V,melt:=2.2,cut:=false)->void:
	_lumps.append([0,Transform3D(Basis.from_euler(rot*PI/180.),p).affine_inverse(),size*.5,melt,cut,slot])
	var r:=maxf(size.x,maxf(size.y,size.z))*.5 if rot!=V else 0.
	_grow(AABB(p-size*.5,size) if rot==V else AABB(p-Vector3.ONE*r,Vector3.ONE*r*2.),cut)

func horn(a:Vector3,b:Vector3,ra:float,rb:float,slot:=FUR,melt:=1.4)->void:
	_lumps.append([1,a,b,melt,false,slot,ra,rb])
	var r:=Vector3.ONE*maxf(ra,rb)
	_grow(AABB(a.min(b)-r,(a-b).abs()+r*2.),false)

func _grow(b:AABB,cut:bool)->void:
	if not cut:_box=b if _lumps.size()==1 else _box.merge(b)

func dab(slot:int,p:Vector3,size:Vector3,soft:=.18,rot:=V)->void:_dabs.append([slot,Transform3D(Basis.from_euler(rot*PI/180.),p).affine_inverse(),size*.5,soft])
func rule(slot:int,how:Callable)->void:_dabs.append([slot,how])

func _one(s:Array,p:Vector3)->float:
	if s[0]==0:
		var q:Vector3=s[1]*p
		var a=(q/s[2]).length()
		var b=(q/(s[2]*s[2])).length()
		return a*(a-1.)/b if b>1e-5 else -minf(s[2].x,minf(s[2].y,s[2].z))
	var ba:Vector3=s[2]-s[1]
	var h:=clampf((p-s[1]).dot(ba)/maxf(ba.length_squared(),1e-6),0.,1.)
	return p.distance_to(s[1]+ba*h)-lerpf(s[6],s[7],h)

func depth(p:Vector3)->float:
	var r:=1e6
	for s in _lumps:
		var e:=_one(s,p)
		var k:float=s[3]
		if s[4]:
			var h:=maxf(k-absf(-r-e),0.)/k
			r=-(minf(-r,e)-h*h*k*.25)
		else:
			var h:=maxf(k-absf(r-e),0.)/k
			r=minf(r,e)-h*h*k*.25
	return r

func _tint(p:Vector3)->Color:
	var r:=1e6
	var w:=[0.,0.,0.]
	for s in _lumps:
		if s[4]:continue
		var e:=_one(s,p)
		var h:=clampf(.5+.5*(r-e)/(s[3]*.35),0.,1.)
		for i in 3:w[i]=lerpf(w[i],1. if s[5]==i+1 else 0.,h)
		r=minf(r,e)
	for d in _dabs:
		var t:float
		if d.size()==2:t=d[1].call(p)
		else:t=1.-smoothstep(1.-d[3],1.+d[3],((d[1]*p)/d[2]).length())
		for i in 3:w[i]=lerpf(w[i],1. if d[0]==i+1 else 0.,t)
	return Color(w[0],w[1],w[2])

func _lean(p:Vector3)->Vector3:
	var e:=.12
	return Vector3(depth(p+Vector3(e,0,0))-depth(p-Vector3(e,0,0)),depth(p+Vector3(0,e,0))-depth(p-Vector3(0,e,0)),depth(p+Vector3(0,0,e))-depth(p-Vector3(0,0,e))).normalized()

## Where the clay's front is, looking back along -Z: [point, outward].
func front(x:float,y:float,from:=40.)->Array:
	var p:=Vector3(x,y,from)
	for i in 90:
		var d:=depth(p)
		if d<.01:break
		p.z-=maxf(d*.7,.01)
	return [p,_lean(p)]

func top(x:float,z:float,from:=70.)->Vector3:
	var p:=Vector3(x,from,z)
	for i in 120:
		var d:=depth(p)
		if d<.01:break
		p.y-=maxf(d*.7,.01)
	return p

## Turns the lumps into one skin on the present joint (surface nets).
func skin(cell:=.62,keep:=false)->void:
	var box:=_box.grow(cell*2.+1.)
	var n:=Vector3i((box.size/cell).ceil())+Vector3i.ONE
	var v:=PackedFloat32Array()
	v.resize(n.x*n.y*n.z)
	var i:=0
	for z in n.z:
		for y in n.y:
			var x:=0
			while x<n.x:
				var d:=depth(box.position+Vector3(x,y,z)*cell)
				v[i]=d
				i+=1
				x+=1
				# Far from the skin the next few samples cannot matter.
				var far:=int(absf(d)*.55/cell)-1
				while far>0 and x<n.x:
					v[i]=d
					i+=1
					x+=1
					far-=1
	var step:=[1,n.x,n.x*n.y]
	var id:=PackedInt32Array()
	id.resize(v.size())
	id.fill(-1)
	var points:=PackedVector3Array()
	var edges:=[]
	for a in 8:
		for k in 3:
			if a&(1<<k)==0:edges.append([a,a|(1<<k)])
	for z in n.z-1:
		for y in n.y-1:
			for x in n.x-1:
				var o:=x+y*n.x+z*step[2] as int
				var s:=[v[o],v[o+1],v[o+n.x],v[o+n.x+1],v[o+step[2]],v[o+step[2]+1],v[o+step[2]+n.x],v[o+step[2]+n.x+1]]
				var inside:=0
				for k in 8:
					if s[k]<0.:inside+=1
				if inside==0 or inside==8:continue
				var sum:=V
				var count:=0
				for e in edges:
					var a:float=s[e[0]]
					var b:float=s[e[1]]
					if (a<0.)==(b<0.):continue
					var t:=a/(a-b)
					sum+=Vector3(e[0]&1,(e[0]>>1)&1,e[0]>>2).lerp(Vector3(e[1]&1,(e[1]>>1)&1,e[1]>>2),t)
					count+=1
				id[o]=points.size()
				points.append(box.position+(Vector3(x,y,z)+sum/count)*cell)
	var normals:=PackedVector3Array()
	var tints:=PackedColorArray()
	for k in points.size():
		var p:=points[k]
		for r in 2:p-=_lean(p)*clampf(depth(p),-cell,cell)
		points[k]=p
		normals.append(_lean(p))
		tints.append(_tint(p))
	var idx:=PackedInt32Array()
	for z in range(1,n.z-1):
		for y in range(1,n.y-1):
			for x in range(1,n.x-1):
				var o:=x+y*n.x+z*step[2] as int
				for k in 3:
					if (v[o]<0.)==(v[o+step[k]]<0.):continue
					var u:int=step[(k+1)%3]
					var w:int=step[(k+2)%3]
					var q:=[id[o],id[o-u],id[o-u-w],id[o-w]]
					if -1 in q:continue
					for t in [[q[0],q[1],q[2]],[q[0],q[2],q[3]]]:
						var face:=(points[t[1]]-points[t[0]]).cross(points[t[2]]-points[t[0]])
						if face.dot(normals[t[0]]+normals[t[1]]+normals[t[2]])>0.:t=[t[0],t[2],t[1]]
						idx.append_array(PackedInt32Array(t))
	for k in points.size():points[k]=at*points[k]
	var a:=[]
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX]=points
	a[Mesh.ARRAY_NORMAL]=normals
	a[Mesh.ARRAY_COLOR]=tints
	a[Mesh.ARRAY_INDEX]=idx
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	mesh.surface_set_material(0,_coat)
	_hang(mesh)
	if not keep:clean()

func clean()->void:
	_lumps=[]
	_dabs=[]

# --- faces -------------------------------------------------------------------
## Big wet eyes on the clay of the head, open and closed. Call before skin().
func gaze(x:float,y:float,s:float,iris:="#7A4A3A",z_from:=40.,lash:=false)->void:
	var spots:=[]
	for k in [-1.,1.]:spots.append(front(k*x,y,z_from))
	var mid:Vector3=(spots[0][0]+spots[1][0])*.5
	joint("Eyes",mid,"Head")
	for k in 2:
		var n:Vector3=spots[k][1]
		n=Vector3(n.x*.75,n.y*.4,n.z).normalized()
		put(lie(spots[k][0]-n*s*.06,n,s),func():
			blob("#3A2230",V,Vector3(.86,1.06,.34),"Shiny")
			blob(iris,Vector3(0,-.20,.075),Vector3(.62,.50,.22),"Shiny")
			blob("#3A2230",Vector3(0,-.02,.105),Vector3(.44,.56,.19),"Shiny")
			blob("#FFFFFF",Vector3(-.16,.24,.170),Vector3(.30,.34,.09),"Glow")
			blob("#FFFFFF",Vector3(.17,-.24,.160),Vector3(.14,.15,.07),"Glow")
			if lash:
				for j in 2:cord(c("#3A2230"),[Vector3((k*2-1)*(.34+j*.05),.30-j*.2,.05),Vector3((k*2-1)*(.58+j*.05),.46-j*.2,.02)],[.05,0.031,.012]))
	joint("Lids",mid,"Head")
	for k in 2:
		var arc:=[]
		for j in 9:
			var a:=PI*j/8.
			var f:=front(spots[k][0].x+cos(a)*s*.44,spots[k][0].y-.1*s+sin(a)*s*.26,z_from)
			arc.append(f[0]+f[1]*.10)
		cord(c("#3A2230"),arc,.24)
	node.visible=false
	_joints.Lids.visible=false

func nose(y:float,w:float,hex:="#E98A98",kind:="heart",z_from:=40.)->Vector3:
	var f:=front(0,y,z_from)
	rejoin(_joints.Head)
	if kind=="heart":flat("heart",hex,lie(f[0]+f[1]*w*.05,f[1]),Vector2(w,w*.80),w*.30,"Shiny")
	else:blob(hex,f[0],Vector3(w,w*.74,w*.66),"Shiny")
	blob("#FFFFFF",f[0]+f[1]*w*.30+Vector3(-w*.16,w*.16,0),Vector3(w*.20,w*.12,w*.08),"Glow")
	return f[0]

## "w" for cats, "u" for most. Under it waits a wide open, happy mouth.
func mouth(y:float,w:float,kind:="w",hex:="#6A3646",z_from:=40.,tongue:=false)->void:
	var mid:Vector3=front(0,y,z_from)[0]
	joint("Mouth",mid,"Head")
	for k in ([-1.,1.] if kind=="w" else [0.]):
		var arc:=[]
		for j in 9:
			var a:=PI*j/8.
			var f:=front((k*.5+cos(a)*(.5 if kind=="w" else 1.))*w*.5,y-sin(a)*w*(.24 if kind=="w" else .30),z_from)
			arc.append(f[0]+f[1]*.06)
		cord(c(hex),arc,.17)
	if tongue:
		var f:=front(0,y-w*.42,z_from)
		put(lie(f[0]+f[1]*.12,(f[1]+Vector3(0,-.2,0)).normalized()),func():
			blob("#F58CA0",Vector3(0,-w*.10,.1),Vector3(w*.42,w*.62,.5),"Shiny")
			cord(c("#E0708A"),[Vector3(0,w*.1,.38),Vector3(0,-w*.26,.36)],.07))
	joint("Open",mid,"Head")
	var deep:=clampf(w,2.6,6.4)
	var o:=front(0,y-deep*.26,z_from)
	put(lie(o[0]-o[1]*.12,o[1]),func():
		blob("#7E2E46",V,Vector3(deep*.80,deep*.74,.62),"Shiny")
		blob("#F58CA0",Vector3(0,-deep*.18,.14),Vector3(deep*.52,deep*.34,.52),"Shiny"))
	node.visible=false
	rejoin(_joints.Head)

func whiskers(x:float,y:float,length:=6.)->void:
	for k in [-1.,1.]:
		for j in 3:
			var f:=front(k*x,y-j*1.0,40.)
			cord(c("#FFFFFF"),[f[0],f[0]+Vector3(k*length*.6,(.6-j*.7),-.6),f[0]+Vector3(k*length,(.4-j*1.1),-2.)],[.085,.06,.02])

func cheeks(x:float,y:float,z:float,s:=4.)->void:
	for k in [-1.,1.]:dab(BLUSH,P(k*x,y,z),P(s,s*.72,s*1.4),.55)

func paws(_k:float,x:float,_z:float,r:float)->void:
	for j in 3:
		var line:=[]
		for i in 4:
			var f:=front(x+(j-1)*r*.58,r*(.34+i*.24))
			line.append(f[0]+f[1]*.03)
		cord(c("#D98C98"),line,.09)

## Ears come in twos; the maker gets -1 or 1 and works from the root.
func ears(root:Vector3,build:Callable,cell:=.54)->void:
	for k in [-1.,1.]:
		joint("EarL" if k<0. else "EarR",P(k*root.x,root.y,root.z),"Head")
		clean()
		build.call(k,P(k*root.x,root.y,root.z))
		skin(cell)

# --- bodies ------------------------------------------------------------------
## Four legs. o: body [w,h,l,y,z], leg [r,x,front z,back z,hip y], socks slot.
func beast(o:Dictionary,extra:=Callable())->void:
	var b:Array=o.body
	joint("Body",P(0,o.leg[4],0),"")
	clean()
	lump(P(0,b[3],b[4]-b[2]*.16),P(b[0],b[1],b[2]*.72))
	lump(P(0,b[3]+.4,b[4]+b[2]*.17),P(b[0]*.92,b[1]*.96,b[2]*.66),FUR,V,3.)
	horn(P(0,b[3]+b[1]*.2,b[4]+b[2]*.28),o.neck,b[0]*.34,b[0]*.30,FUR,3.)
	dab(BELLY,P(0,b[3]-b[1]*.30,b[4]+b[2]*.34),P(b[0]*.72,b[1]*1.05,b[2]*.72),.22)
	if extra.is_valid():extra.call()
	mark("Neck",o.neck,"Body",b[0]*.68/11.,-8.)
	mark("Back",top(0,b[4]-b[2]*.05),"Body",b[0]/16.)
	rejoin(_joints.Body)
	skin(.76)
	var l:Array=o.leg
	for f in 2:
		for k in [-1.,1.]:
			var z:float=l[2+f]
			joint("Leg"+("F" if f==0 else "B")+("L" if k<0. else "R"),P(k*l[1],l[4],z),"")
			clean()
			horn(P(k*l[1],l[4]+l[0]*.3,z),P(k*l[1],l[0]*.9,z),l[0]*1.08,l[0]*.92)
			lump(P(k*l[1],l[0]*.72,z+l[0]*.42),P(l[0]*2.15,l[0]*1.44,l[0]*2.7))
			if o.has("socks"):dab(o.socks,P(k*l[1],0,z),P(l[0]*5,l[0]*3.6,l[0]*7),.16)
			lump(P(k*l[1],-l[0]*1.0,z),P(l[0]*8,l[0]*2.04,l[0]*8),FUR,V,.3,true)
			if o.get("toes",true):paws(k,k*l[1],z+l[0]*.42,l[0])
			skin(.60)

func head(p:Vector3,size:Vector3,parent:="Body",neck:=V)->void:
	joint("Head",neck if neck!=V else p-Vector3(0,size.y*.36,size.z*.12),parent)
	clean()
	lump(p,size)

## Closes the head: hat, glasses and skin.
func done(p:Vector3,size:Vector3,eye_y:float,cell:=.62)->void:
	var hat:=top(0,p.z-1.)
	var f:=front(0,eye_y)
	mark("Hat",hat,"Head",size.x/24.,-4.)
	mark("Face",f[0],"Head",size.x/24.)
	rejoin(_joints.Head)
	skin(cell)

func tail(root:Vector3,build:Callable,cell:=.60)->void:
	joint("Tail",root)
	clean()
	build.call(root)
	skin(cell)

## A bird stands on two feet. o: body size and height, wing [w,h], feet colour.
func bird(o:Dictionary)->void:
	var b:Array=o.body
	joint("Body",P(0,o.hip,0),"")
	clean()
	lump(P(0,b[3],0),P(b[0],b[1],b[2]))
	lump(P(0,b[3]-b[1]*.18,.6),P(b[0]*1.08,b[1]*.66,b[2]*1.06),FUR,V,3.)
	if o.has("extra"):o.extra.call()
	dab(BELLY,P(0,b[3]-b[1]*.10,b[2]*.5),P(b[0]*.86,b[1]*1.0,b[2]*.7),.16)
	mark("Neck",P(0,b[3]+b[1]*.40,.5),"Body",b[0]*.80/11.,-4.)
	mark("Back",front(0,b[3]+1.)[0]*Vector3(0,1,0)+P(0,0,-b[2]*.42),"Body",b[0]/16.,-70.)
	rejoin(_joints.Body)
	skin(.62)
	for k in [-1.,1.]:
		joint("LegBL" if k<0. else "LegBR",P(k*b[0]*.24,o.hip,0),"")
		var hex:String=o.feet
		cord(c(hex,"Shiny"),[P(k*b[0]*.24,o.hip+1.,0),P(k*b[0]*.25,.9,.4)],[.85,0.775,.7])
		for j in 3:
			cord(c(hex,"Shiny"),[P(k*b[0]*.25,.8,.2),P(k*b[0]*.25+(j-1)*1.9,.62,3.4-absf(j-1)*.5)],[.78,0.72,.66])
			blob(hex,P(k*b[0]*.25+(j-1)*1.9,.62,3.4-absf(j-1)*.5),P(1.5,1.2,1.5),"Shiny")
			if o.get("web",false) and j<2:blob(hex,P(k*b[0]*.25+(j-.5)*1.7,.45,2.2),P(2.2,.5,3.2),"Shiny")
	for k in [-1.,1.]:
		joint("WingL" if k<0. else "WingR",P(k*b[0]*.47,b[3]+b[1]*.20,0))
		clean()
		var w:Array=o.wing
		var slot:int=o.get("wing_slot",FUR)
		lump(P(k*(b[0]*.47+w[0]*.22),b[3]+b[1]*.18-w[1]*.36,-.4),P(w[0]*.52,w[1],w[1]*.74),slot,P(0,0,k*16))
		for j in 3:horn(P(k*(b[0]*.48+w[0]*.2),b[3]+b[1]*.06-w[1]*.35,-1.-j*.9),P(k*(b[0]*.50+w[0]*.40),b[3]+b[1]*.16-w[1]*(.92-j*.13),-1.6-j*1.7),1.1,.42,o.get("tip_slot",slot),.7)
		skin(.42)

# --- fluffy ------------------------------------------------------------------
const H := Vector3(0,27,7) # where most heads are

func kitten()->void:
	beast({"body":[14.5,14,20,12.6,-1.],"leg":[2.7,4.3,5.,-6.,9.],"neck":P(0,18.5,4.5),"socks":BELLY},func():
		for j in 4:dab(MARK,P(0,20,-1.-j*3.1),P(10.-j,5.4,1.25),.3)
		for j in 3:horn(P((j-1)*1.8,16.5,7.4),P((j-1)*2.4,13.2,9.6),1.5,.25,BELLY))
	var s:=P(24,20,20)
	head(H,s)
	for k in [-1.,1.]:lump(P(k*7.2,23.6,9.),P(10,8.6,11))
	lump(P(0,23.2,15.4),P(8.2,5.6,6.4),BELLY)
	dab(BELLY,P(0,21.6,16),P(15,10,14),.24)
	for j in 3:dab(MARK,P((j-1)*3.2,34.6,11.),P(1.3,7.4-absf(j-1)*1.6,12),.3)
	for k in [-1.,1.]:
		for j in 2:dab(MARK,P(k*11.6,26.2-j*2.8,8.),P(6,1.1,8),.3,P(0,0,k*(12-j*14)))
	cheeks(8.8,23.2,14.)
	gaze(5.3,26.6,4.9,"#5FA8A0")
	nose(24.4,1.9)
	mouth(23.3,3.6)
	whiskers(6.6,24.2)
	done(H,s,26.6)
	ears(P(7.2,33.6,6.),func(k,r):
		horn(r+P(k*.2,-1.,0),r+P(k*2.0,6.4,.2),4.2,.55)
		lump(r+P(k*1.0,1.6,3.3),P(4.4,8.,3.2),FUR,P(-6,0,-k*14),.8,true)
		dab(BLUSH,r+P(k*1.0,1.8,2.6),P(5.6,9.,4.),.2,P(0,0,-k*14))
		dab(MARK,r+P(k*2.1,6.8,0),P(4,4,6),.3))
	tail(P(0,14,-10),func(r):
		var line:=[P(0,0,0),P(.6,2.4,-4.4),P(2.,6.6,-6.8),P(2.6,11.4,-6.4),P(1.4,15.,-4.6)]
		for j in 4:horn(r+line[j],r+line[j+1],1.75-j*.05,1.70-j*.04)
		for j in 4:dab(MARK,r+P(1.4,4.+j*3.4,-6.4),P(9,1.3,9),.3))

func puppy()->void:
	beast({"body":[15.5,14.5,20,12.8,-1.],"leg":[3.1,4.6,5.,-6.,9.2],"neck":P(0,18.5,4.5),"socks":BELLY},func():
		dab(MARK,P(5,19,-5),P(10,9,9),.12)
		for j in 3:horn(P((j-1)*2.,16.4,7.6),P((j-1)*2.8,12.6,10.),1.7,.3,BELLY))
	var s:=P(23,20.5,20)
	head(H,s)
	for k in [-1.,1.]:lump(P(k*3.2,22.4,15.2),P(8.4,7.4,8.6),BELLY)
	lump(P(0,24.4,15.6),P(8,6,8),BELLY)
	dab(BELLY,P(0,30,17),P(4.4,16,12),.25)
	dab(MARK,P(6.6,28.6,13.5),P(10.5,11.5,12),.10)
	cheeks(9.2,22.6,12.4)
	gaze(5.5,27.4,4.5,"#8A5A34")
	nose(25.8,3.6,"#4A2F38","ball")
	mouth(22.6,4.4,"w","#6A3646",40.,true)
	done(H,s,27.4)
	ears(P(9.4,33.2,5.4),func(k,r):
		horn(r+P(-k*1.6,-.6,.4),r+P(k*2.6,-1.6,.8),2.7,3.2,MARK)
		horn(r+P(k*2.6,-1.6,.8),r+P(k*3.8,-9.4,2.),3.2,3.6,MARK,2.4)
		dab(BLUSH,r+P(k*1.0,-7.8,1.5),P(3.,7.,5.),.4))
	tail(P(0,16,-9.6),func(r):
		horn(r,r+P(0,4.2,-3.4),2.1,1.9)
		horn(r+P(0,4.2,-3.4),r+P(0,9.2,-2.6),1.9,.9)
		dab(BELLY,r+P(0,9.4,-2.4),P(6,5,6),.2))

func hamster()->void:
	beast({"body":[20,18,19,12.,-1.],"leg":[2.2,5.2,5.6,-4.6,5.2],"neck":P(0,18,3.5),"toes":false},func():
		lump(P(0,9.6,1.5),P(21,14.5,18),FUR,V,3.)
		dab(MARK,P(0,21.5,-5),P(4.6,8,18),.3))
	var h:=P(0,23.6,5.)
	var s:=P(23.5,18.5,18.5)
	head(h,s)
	for k in [-1.,1.]:lump(P(k*7.6,20.,9.4),P(12,11,12),BELLY)
	lump(P(0,20.8,13.4),P(6.6,5.,5.),BELLY)
	dab(MARK,P(0,33,6),P(5.,9.,15),.3)
	cheeks(9.8,19.8,13.6,4.6)
	gaze(5.3,24.2,3.9,"#5B3A2E")
	nose(22.0,1.6)
	mouth(21.,2.8)
	for k in [-1.,1.]:flat("square","#FFFFFF",lie(front(k*.42,19.6)[0]+P(0,0,.1),P(0,0,1)),Vector2(.8,1.1),.3,"Shiny")
	whiskers(5.6,21.4,4.6)
	done(h,s,24.2)
	ears(P(7.6,31.2,3.6),func(k,r):
		lump(r+P(k*.8,1.6,0),P(6.4,6.4,2.8))
		dab(BLUSH,r+P(k*.8,1.4,1.4),P(4.2,4.2,2.6),.25))
	tail(P(0,8,-10.2),func(r):lump(r,P(3.2,3.,4.),BELLY))
	joint("Prop",P(0,12.4,10.8)) # a seed between its paws
	for k in [-1.,1.]:blob(Pets.LIST.hamster.colours[1],P(k*2.7,12.2,10.),P(2.9,2.6,3.6))
	blob("#8B6A4C",P(0,13.,11.4),P(2.4,3.6,1.6),"Shiny")
	for j in 2:cord(c("#FFF3DC"),[P((j-.5)*1.1,11.8,12.1),P((j-.5)*.7,14.3,12.)],.10)

func lamb()->void:
	beast({"body":[16,15,19,14.6,-1.],"leg":[2.5,4.6,4.8,-5.4,10.6],"neck":P(0,20,4.),"socks":MARK,"toes":false},func():
		for j in 46:
			var a:=j*2.39996
			var y:=1.-2.*(j+.5)/46.
			var r:=sqrt(1.-y*y)
			var p:=P(cos(a)*r*8.2,14.8+y*7.6,-1.+sin(a)*r*9.4)
			lump(p,Vector3.ONE*(5.4+sin(j*1.7)*.5),FUR,V,.8)
		rule(BELLY,func(_p):return 0.))
	_joints.Neck.scale*=1.35
	var h:=P(0,28,7.5)
	var s:=P(20,18.5,18)
	head(h,s)
	lump(P(0,24.2,14.4),P(11,8.4,8.6))
	rule(BELLY,func(_p):return 1.)
	cheeks(7.8,24.6,13.6)
	gaze(4.9,28.2,4.4,"#8C6B4A")
	nose(26.0,2.1,"#EFA0AC")
	mouth(24.6,3.2)
	var hat:=P(0,37.6,6)
	done(h,s,28.2)
	_joints.Hat.position+=Vector3(0,.018,0)
	rejoin(_joints.Head)
	for j in 22: # a woolly fringe
		var a:=j*2.39996
		var r:=sqrt((j+.5)/22.)
		lump(P(cos(a)*r*8.8,37.2-r*r*3.8,4.6+sin(a)*r*7.6),Vector3.ONE*(5.6-r*.6),FUR,V,.8)
	skin(.5)
	ears(P(9.2,30.,4.6),func(k,r):
		horn(r,r+P(k*6.6,-2.2,.6),2.1,1.5,BELLY)
		lump(r+P(k*4.4,-.4,2.),P(6.,2.4,1.8),BELLY,P(0,0,-k*18),.5,true)
		dab(BLUSH,r+P(k*4.,-1.,1.4),P(7.,3.,3.),.3,P(0,0,-k*18)))
	tail(P(0,15.6,-10.6),func(r):
		for j in 7:lump(r+P(sin(j*2.4)*1.7,cos(j*2.4)*1.6,-j*.26),Vector3.ONE*3.6,FUR,V,.7))

func bunny()->void:
	beast({"body":[15,15,18,11.6,-1.],"leg":[2.6,4.6,5.,-4.6,7.4],"neck":P(0,17.5,4.),"socks":BELLY},func():
		for k in [-1.,1.]:lump(P(k*5.6,8.6,-4.4),P(8,11,12),FUR,V,2.6)
		for j in 5:horn(P((j-2)*1.6,16.4,6.6),P((j-2)*2.1,12.4-absf(j-2)*-.6,9.2),1.6,.35,BELLY))
	var h:=P(0,25.6,6.4)
	var s:=P(22.5,19.5,19)
	head(h,s)
	for k in [-1.,1.]:
		lump(P(k*6.4,22.4,9.4),P(10,8.6,10))
		lump(P(k*1.9,21.8,15.),P(5.4,4.8,4.8),BELLY)
	dab(BELLY,P(0,20.,16),P(12,9,10),.3)
	cheeks(8.4,22.2,13.4,4.6)
	gaze(5.6,26.,4.8,"#A05A78")
	nose(23.6,1.7)
	mouth(22.4,3.2)
	for k in [-1.,1.]:flat("square","#FFFFFF",lie(front(k*.5,20.6)[0]+P(0,0,.1),P(0,0,1)),Vector2(.95,1.4),.3,"Shiny")
	whiskers(5.4,22.8,5.)
	done(h,s,26.)
	ears(P(4.4,33.4,5.),func(k,r):
		if k<0.:horn(r,r+P(-1.6,14.6,-1.),2.6,2.1)
		else: # this one never stands up
			horn(r,r+P(1.8,8.4,-.4),2.6,2.7)
			horn(r+P(1.8,8.4,-.4),r+P(6.8,6.2,2.4),2.7,1.8,FUR,2.2)
		lump(r+P(k*1.0,6.2,2.7),P(3.2,13.,2.6),FUR,P(0,0,-k*8),.7,true)
		dab(BLUSH,r+P(k*.9,6.,2.2),P(4.,15.,3.4),.2,P(0,0,-k*8)))
	tail(P(0,11.4,-10),func(r):
		for j in 9:lump(r+P(cos(j*2.4)*1.6,sin(j*2.4)*1.6,-1.-(j%3)*.6),Vector3.ONE*3.8,BELLY,V,1.))

func fox()->void:
	beast({"body":[13.6,13.4,20,13.,-1.],"leg":[2.4,4.,5.4,-6.,10.],"neck":P(0,18.8,5.),"socks":MARK},func():
		for j in 5:horn(P((j-2)*1.7,18.,6.8),P((j-2)*2.4,12.4+absf(j-2)*1.0,10.4),2.,.3,BELLY))
	var s:=P(23,18.5,18.5)
	head(H,s)
	for k in [-1.,1.]:
		lump(P(k*7.6,24.4,8.4),P(10,8,10),FUR)
		horn(P(k*9.6,24.6,7.),P(k*14.2,22.2,5.),2.8,.3,BELLY)
	horn(P(0,24.4,14.),P(0,23.4,19.2),3.9,1.5,FUR)
	dab(BELLY,P(0,20.4,16.),P(18,8.4,17),.12)
	for k in [-1.,1.]:dab(BELLY,P(k*7.4,22.6,12),P(10,9.,12),.16)
	cheeks(8.6,23.4,13.)
	gaze(5.2,27.6,4.5,"#B5722E",16.6)
	nose(23.9,2.3,"#4A2F38","ball")
	mouth(22.,3.,"w")
	done(H,s,27.6)
	ears(P(7.2,33.2,5.4),func(k,r):
		horn(r+P(0,-1.4,0),r+P(k*2.8,9.4,0),4.3,.5)
		lump(r+P(k*1.2,2.4,3.5),P(4.6,11.,3.6),FUR,P(-4,0,-k*15),.7,true)
		dab(BELLY,r+P(k*1.0,1.8,2.4),P(5.8,11.,4.4),.2,P(0,0,-k*15))
		dab(MARK,r+P(k*2.9,9.4,0),P(6,7.5,7),.2))
	tail(P(0,14.4,-10.4),func(r):
		horn(r,r+P(0,1.6,-5.),1.9,3.7)
		horn(r+P(0,1.6,-5.),r+P(1.4,8.,-10.4),3.9,4.6,FUR,2.6)
		horn(r+P(1.4,8.,-10.4),r+P(2.4,16.8,-9.8),4.5,.5,FUR,2.6)
		dab(BELLY,r+P(2.4,17.4,-9.8),P(13,11.5,13),.10))

func red_panda()->void:
	beast({"body":[16,15,20,12.8,-1.],"leg":[3.,4.7,5.2,-6.,9.4],"neck":P(0,18.6,4.6),"socks":MARK},func():
		rule(MARK,func(p):return 1.-smoothstep(9.,12.,p.y+absf(p.x)*.3)))
	var s:=P(24.5,20,19.5)
	head(H,s)
	for k in [-1.,1.]:lump(P(k*7.6,23.6,8.8),P(10.6,9.,11))
	lump(P(0,23.6,15.),P(8.4,6.4,6.6),BELLY)
	for k in [-1.,1.]:
		dab(BELLY,P(k*8.6,24.,12.),P(8.6,7.6,12),.16)
		dab(BELLY,P(k*5.2,31.4,13.5),P(5.4,3.2,10),.2,P(0,0,-k*16))
		dab(MARK,P(k*7.2,21.4,14.),P(3.,6.4,10),.2,P(0,0,k*18))
	dab(BELLY,P(0,22.6,17),P(9,7,9),.14)
	cheeks(10.6,25.,11.,3.4)
	gaze(5.4,27.2,4.4,"#6B4630")
	nose(25.2,2.6,"#4A2F38","ball")
	mouth(23.2,3.4)
	whiskers(6.8,24.2,5.)
	done(H,s,27.2)
	ears(P(8.8,33.,4.6),func(k,r):
		horn(r,r+P(k*2.4,4.4,0),3.4,1.9,BELLY)
		lump(r+P(k*1.2,2.,2.9),P(3.8,6.,2.8),FUR,P(0,0,-k*28),.6,true)
		dab(MARK,r+P(k*1.2,1.8,2.2),P(4.4,6.4,3.4),.2,P(0,0,-k*28)))
	tail(P(0,13.4,-10.4),func(r):
		horn(r,r+P(.6,.6,-6.4),2.6,3.7)
		horn(r+P(.6,.6,-6.4),r+P(2.4,6.4,-11.8),3.7,3.8,FUR,2.4)
		horn(r+P(2.4,6.4,-11.8),r+P(3.8,14.,-12.4),3.8,2.2,FUR,2.4)
		rule(BELLY,func(p):
			var q:Vector3=p-r
			var along:=-q.z+maxf(q.y,0.)*1.15
			return smoothstep(-.25,.25,sin(along*.88)) if along>2. else 0.))

func hedgehog()->void:
	beast({"body":[19,16.5,21,11.6,-2.],"leg":[2.2,4.8,5.,-6.,5.6],"neck":P(0,15.5,5.),"toes":false},func():
		rule(MARK,func(p):return smoothstep(9.2,10.6,p.y-p.z*.55)))
	var n:=130 # a coat of soft spines, longest on top
	for j in n:
		var a:=j*2.39996
		var y:=1.-1.45*(j+.5)/n
		var r:=sqrt(maxf(0.,1.-y*y))
		var out_:=Vector3(cos(a)*r,y,sin(a)*r)
		if out_.z>.52:continue
		var from:=P(out_.x*8.6,12.+out_.y*7.6,-2.8+out_.z*9.6)
		horn(from,from+(out_+P(0,.25,-.55)).normalized()*(4.4+y*1.),1.05,.14,MARK if j%3 else BELLY,.5)
	rejoin(_joints.Body)
	skin(.42)
	_joints.Back.position+=Vector3(0,.035,0)
	var h:=P(0,18.4,8.4)
	var s:=P(18,15.6,15)
	head(h,s,"Body",P(0,15,3))
	horn(P(0,16.6,13.4),P(0,16.8,18.2),3.7,1.5)
	rule(BELLY,func(_p):return 1.)
	for j in 14: # spiky fringe
		var t:=(j-6.5)/6.5
		horn(P(t*7.2,25.4-t*t*3.4,6.2),P(t*9.4,29.4-t*t*4.8,7.8-absf(t)*2.),1.6,.2,MARK,.6)
	cheeks(6.6,16.6,14.,3.8)
	gaze(4.6,19.6,4.,"#6B4630",19.)
	nose(17.2,2.3,"#4A2F38","ball")
	mouth(15.2,2.6,"u")
	done(h,s,19.6,.5)
	ears(P(6.4,24.,6.6),func(k,r):
		lump(r+P(k*1.0,1.,0),P(4.8,4.8,2.4),BELLY)
		dab(BLUSH,r+P(k*1.0,.8,1.2),P(3.,3.,2.),.3))
	tail(P(0,8.4,-11.6),func(r):horn(r,r+P(0,.4,-2.2),1.5,.6,BELLY))

func squirrel()->void:
	beast({"body":[14.5,15.5,17,12.4,-1.],"leg":[2.5,4.4,4.6,-4.8,8.6],"neck":P(0,18.6,3.6),"toes":true},func():
		for k in [-1.,1.]:
			lump(P(k*5.2,9.4,-3.8),P(7.6,11,11),FUR,V,2.4)
			dab(BELLY,P(k*2.9,20,-4.),P(1.4,7,15),.3)
		dab(MARK,P(0,20.6,-4.),P(2.2,7,16),.3))
	var h:=P(0,26.4,6.2)
	var s:=P(21.5,19,18.5)
	head(h,s)
	for k in [-1.,1.]:lump(P(k*6.6,22.4,9.4),P(10,9.4,10),BELLY)
	lump(P(0,23.4,14.2),P(6.8,5.4,6.),BELLY)
	dab(MARK,P(0,36,6),P(3.4,9,14),.3)
	cheeks(8.2,22.2,13.6,4.4)
	gaze(5.2,26.8,4.6,"#5B3A2E")
	nose(24.8,1.7,"#8A4B52")
	mouth(23.4,3.)
	for k in [-1.,1.]:flat("square","#FFFFFF",lie(front(k*.45,21.8)[0]+P(0,0,.1),P(0,0,1)),Vector2(.85,1.3),.3,"Shiny")
	done(h,s,26.8)
	ears(P(6.4,33.2,4.4),func(k,r):
		horn(r+P(0,-.8,0),r+P(k*1.6,4.4,0),3.1,.9)
		for j in 3:horn(r+P(k*1.4,3.6,0),r+P(k*(2.2+j*.8),10.2-j*1.6,-.6),.8,.14,MARK,.6)
		dab(BLUSH,r+P(k*.8,1.4,2.),P(3.4,5.,3.),.25))
	tail(P(0,10,-8.6),func(r): # taller than the squirrel
		var line:=[P(0,0,0),P(0,4.,-5.6),P(0,13.,-9.),P(0,22.4,-7.4),P(0,27.4,-9.6),P(0,25.,-13.4)]
		var wide:=[2.2,4.6,5.8,5.6,4.4,3.]
		for j in 5:horn(r+line[j],r+line[j+1],wide[j],wide[j+1],FUR,2.8)
		rule(MARK,func(p):return smoothstep(2.6,1.2,absf(p.x))*smoothstep(-15.,-19.,p.z-(p.y-10.)*.02)))
	joint("Prop",P(0,13.2,9.6)) # and an acorn
	for k in [-1.,1.]:blob(Pets.LIST.squirrel.colours[0],P(k*2.8,13.,8.8),P(2.8,2.6,3.6))
	blob("#C98A4E",P(0,12.6,10.4),P(3.8,4.4,3.8),"Shiny")
	blob("#8B5E3C",P(0,14.6,10.4),P(4.6,2.4,4.6))
	cord(c("#8B5E3C"),[P(0,15.4,10.4),P(.4,17.,10.4)],.34)

func otter()->void:
	beast({"body":[14,13,26,11.4,-2.6],"leg":[2.7,4.6,5.6,-9.,7.6],"neck":P(0,17.4,5.2)},func():
		horn(P(0,12,2),P(0,18,6),5.8,5.2,FUR,3.))
	var h:=P(0,24.8,7.6)
	var s:=P(23,17.6,18.5)
	head(h,s)
	for k in [-1.,1.]:lump(P(k*3.3,21.,15.),P(8.4,6.8,7.),BELLY)
	for k in [-1.,1.]:lump(P(k*7.6,21.6,8.6),P(10,9,11))
	dab(BELLY,P(0,19.6,14),P(23,10,18),.16)
	cheeks(8.8,22.2,12.8)
	gaze(5.7,25.6,4.2,"#5B3A2E")
	nose(23.6,3.2,"#4A2F38","ball")
	mouth(20.9,4.)
	whiskers(5.8,22.,6.6)
	done(h,s,25.6)
	ears(P(9.4,30.6,4.6),func(k,r):
		lump(r+P(k*.8,.7,0),P(4.4,4.4,2.6))
		dab(MARK,r+P(k*.8,.6,1.2),P(2.6,2.6,2.),.3))
	tail(P(0,11,-14.6),func(r):
		horn(r,r+P(0,-3.,-8.),3.4,2.6)
		horn(r+P(0,-3.,-8.),r+P(1.4,-6.2,-15.),2.6,1.3,FUR,2.)
		dab(MARK,r+P(1.4,-6.4,-15.4),P(8,8,10),.4))
	joint("Prop",P(0,11.4,11.4)) # its favourite shell
	for j in 7:
		var a:=(j-3)*.36
		cord(c("#F7B7C4","Pearl"),[P(0,9.,11.6),P(sin(a)*3.4,9.+cos(a)*4.6,11.9)],[.45,0.75,1.05])
	blob("#F09CB0",P(0,8.9,11.8),P(3.,1.5,1.6),"Pearl")

# --- farm and water ----------------------------------------------------------
func beak(y:float,z:float,w:float,h:float,long:float,hex:="#F2944D",flat_:=false)->void:
	rejoin(_joints.Head)
	blob(hex,P(0,y+h*.10,z+long*.18),P(w,h*(.62 if flat_ else 1.),long),"Shiny",P(6 if flat_ else 16,0,0))
	for k in [-1.,1.]:blob("#A85A32",P(k*w*.16,y+h*.40,z+long*.30),P(.34,.22,.5))
	joint("Jaw",P(0,y-h*.2,z-long*.2),"Head")
	blob(hex,P(0,y-h*.34,z+long*.04),P(w*.80,h*.52,long*.72),"Shiny",P(-10,0,0))

func duckling()->void:
	bird({"body":[17,16,18.5,11.4],"hip":4.4,"wing":[7.6,8.4],"feet":"#F2944D","web":true,"extra":func():
		horn(P(0,12.6,-7.),P(0,17.4,-12.4),3.8,.6,FUR,2.6)
		horn(P(0,12.6,-7.),P(1.2,15.,-13.),3.,.5,FUR,2.)})
	var h:=P(0,25.4,2.6)
	var s:=P(20,18,18)
	head(h,s,"Body",P(0,18.6,1.))
	horn(P(0,19,1),P(0,22,2),6.,6.4,FUR,3.)
	for k in [-1.,1.]:lump(P(k*5.8,22.8,5.6),P(9,8,9))
	for j in 3:horn(P((j-1)*.8,33.4,2.),P((j-1)*2.6,38.4-absf(j-1)*1.2,-.4),1.2,.2,FUR,.9)
	cheeks(7.8,22.6,8.8,4.2)
	gaze(5.2,26.8,4.2,"#5B3A2E")
	done(h,s,26.8)
	beak(23.2,11.8,8.2,3.8,8.6,"#F6A04E",true)

func chick()->void:
	bird({"body":[19.5,19,18.5,13.2],"hip":4.6,"wing":[6.8,7.8],"feet":"#F2944D","extra":func():
		for j in 3:horn(P((j-1)*1.8,11.,-7.6),P((j-1)*3.4,14.6,-12.),1.8,.3,FUR,1.2)})
	var h:=P(0,24.2,1.4)
	var s:=P(20.5,18,17.5)
	head(h,s,"Body",P(0,18,0))
	horn(P(0,16,0),P(0,22,1),7.6,7.4,FUR,4.)
	for j in 3:lump(P(0,33.4-absf(j-1)*.9,3.6-j*2.4),P(2.4,4.2,3.4),MARK,V,.8)
	cheeks(7.6,22.,7.4,4.6)
	gaze(5.,25.4,4.,"#5B3A2E")
	done(h,s,25.4)
	_joints.Hat.position-=Vector3(0,.02,0)
	beak(23.2,9.4,3.8,3.4,4.6)

func owl()->void:
	bird({"body":[20,20,17.5,13.6],"hip":4.4,"wing":[8.4,13.5],"feet":"#E9A24C","tip_slot":MARK,"extra":func():
		for j in 3:horn(P((j-1)*2.,8.,-6.4),P((j-1)*2.6,4.,-11.),1.9,.8,MARK,1.)
		rule(MARK,func(p): # scalloped chest
			if p.z<4. or absf(p.x)>7.2 or p.y>19. or p.y<6.:return 0.
			var row_:=floorf(p.y/2.5)
			var u:=fposmod(p.x+(1.35 if int(row_)%2 else 0.)+20.25,2.7)-1.35
			var arc:=fposmod(p.y,2.5)-1.6+u*u*.62
			return smoothstep(.34,.12,absf(arc)))})
	var h:=P(0,27.,1.4)
	var s:=P(23.5,19,18)
	head(h,s,"Body",P(0,20.6,0))
	horn(P(0,20,0),P(0,25,1),8.2,8.4,FUR,4.)
	for k in [-1.,1.]:
		dab(BELLY,P(k*5.,27.2,9.),P(11.4,12.4,12),.10)
		dab(MARK,P(k*7.8,33.4,7.),P(9,3.,9),.2,P(0,0,k*24))
	cheeks(8.8,22.8,7.6,3.6)
	gaze(5.,27.6,6.2,"#E9A24C")
	done(h,s,27.6)
	beak(24.4,9.6,3.,3.8,3.4,"#F2B04D")
	ears(P(8.,34.2,1.8),func(k,r):
		for j in 3:horn(r+P(k*j*.5,-.6,-j*.6),r+P(k*(3.+j*1.1),5.8-j*1.5,-j*.8),2.1-j*.3,.25,MARK if j==0 else FUR,1.))

func penguin()->void:
	bird({"body":[18.5,21,17,13.6],"hip":3.8,"wing":[6.,14.],"feet":"#F2A24D","web":true,"extra":func():horn(P(0,5,-6),P(0,3.4,-10.4),2.4,.7,FUR,1.8)})
	var h:=P(0,27.4,1.2)
	var s:=P(21,18,18)
	head(h,s,"Body",P(0,21,0))
	horn(P(0,20,0),P(0,25,1),7.8,8.,FUR,4.)
	for k in [-1.,1.]:dab(BELLY,P(k*4.4,25.6,9.5),P(11.,12.,13),.10)
	dab(BELLY,P(0,21,9),P(13,9,12),.12)
	for k in [-1.,1.]:dab(MARK,P(k*10.,23.6,2.),P(5,6,7),.3)
	cheeks(6.8,23.4,8.8,3.8)
	gaze(4.9,27.4,4.2,"#4A6A9A")
	for j in 2:horn(P(0,35.6,1.),P((j-.5)*2.6,39.4,-1.6),1.,.2,FUR,.8)
	done(h,s,27.4)
	beak(24.9,9.8,3.8,2.9,4.6)

func parrot()->void:
	bird({"body":[17,19,16.5,14.],"hip":4.6,"wing":[7.8,13.5],"wing_slot":MARK,"tip_slot":BELLY,"feet":"#9A8C98","extra":func():
		for j in 5:horn(P((j-2)*1.1,10.,-6.),P((j-2)*2.6,3.4-absf(j-2)*-.9,-16.+absf(j-2)*1.6),1.7,.7,[MARK,FUR,BELLY][j%3],.7)})
	var h:=P(0,27.4,1.8)
	var s:=P(20.5,18.5,18.5)
	head(h,s,"Body",P(0,21,0))
	horn(P(0,20,0),P(0,25,1),6.8,7.,FUR,4.)
	for k in [-1.,1.]:dab(BELLY,P(k*6.2,27.4,8.),P(8.4,9.4,10),.12)
	for j in 4:horn(P(0,35.4-j*.5,2.6-j*1.8),P(0,42.2-j*2.2,-1.-j*2.8),1.5,.4,[MARK,BELLY,MARK,FUR][j],.8)
	cheeks(8.4,23.6,7.4,3.6)
	gaze(5.8,28.,4.,"#5B3A2E")
	done(h,s,28.)
	rejoin(_joints.Head)
	clean()
	blob("#FFE2A8",P(0,25.6,10.4),P(5.2,5.4,6.),"Shiny",P(18,0,0))
	cord(c("#FFE2A8","Shiny"),smooth([P(0,26.4,11.4),P(0,25.4,13.4),P(0,23.2,13.6)]),[2.,1.5,.4])
	for k in [-1.,1.]:blob("#C98748",P(k*1.2,27.2,12.2),P(.5,.4,.4))
	joint("Jaw",P(0,23.4,9.6),"Head")
	blob("#E9B66A",P(0,23.2,10.8),P(3.2,1.8,3.8),"Shiny")

func piglet()->void:
	beast({"body":[17.5,16,21,12.6,-1.],"leg":[2.7,4.9,5.4,-6.2,8.4],"neck":P(0,18.4,4.6),"socks":MARK,"toes":false},func():dab(MARK,P(-6,17,-5),P(8,8,8),.14))
	var h:=P(0,26,7.4)
	var s:=P(23.5,20,19.5)
	head(h,s)
	for k in [-1.,1.]:lump(P(k*7.4,22.,9.6),P(10.4,9.4,10))
	horn(P(0,24.2,15.),P(0,24.,18.4),4.2,3.7,FUR,1.6)
	dab(MARK,P(0,24,21),P(8.4,7.8,6),.14)
	cheeks(9.,22.4,13.6,4.6)
	gaze(6.3,27.2,4.2,"#5B3A2E",16.6)
	for k in [-1.,1.]:
		var f:=front(k*1.5,24.4)
		rejoin(_joints.Head)
		blob("#A85A6C",f[0],P(1.1,1.7,.6))
	mouth(19.4,3.6,"u")
	done(h,s,27.2)
	ears(P(7.6,33.4,7.),func(k,r):
		horn(r+P(0,-.8,0),r+P(k*2.,3.6,1.),3.,2.4)
		horn(r+P(k*2.,3.6,1.),r+P(k*3.2,1.8,5.4),2.4,.6,FUR,1.8)
		dab(BLUSH,r+P(k*2.4,1.4,4.4),P(5.,4.,4.),.3))
	tail(P(0,15,-11),func(r):
		var was:Vector3=r
		for j in range(1,15):
			var a:=j*.62
			var p:Vector3=r+P(sin(a)*1.7,cos(a)*1.7-1.7+j*.10,-j*.40)
			horn(was,p,.95-j*.03,.95-j*.03,FUR,.3)
			was=p)

func hooves(l:Array,hex:="#7A5A58")->void:
	for f in 2:
		for k in [-1.,1.]:
			rejoin(_joints["Leg"+("F" if f==0 else "B")+("L" if k<0. else "R")])
			var z:float=l[2+f]+l[0]*.42
			put(X(P(k*l[1],0,z)),func():lathe(hex,[0,0,l[0]*1.16,0,l[0]*1.22,.5,l[0]*1.10,l[0]*.82,l[0]*.80,l[0]*.95,0,l[0]*.95],"Shiny"))
			cord(c("#5A4044"),[P(k*l[1],.3,z+l[0]*1.18),P(k*l[1],l[0]*.8,z+l[0]*1.02)],.16)

func calf()->void:
	var l:=[2.8,4.8,5.6,-6.4,10.]
	beast({"body":[17,15.5,22,14.2,-1.],"leg":l,"neck":P(0,20,5.2),"toes":false},func():
		for q in [[6,18,-6,9],[-6,14,1,8],[-5,20,-9,7],[3,21,3,6.4]]:dab(MARK,P(q[0],q[1],q[2]),P(q[3],q[3]*.9,q[3]*1.1),.12))
	hooves(l)
	var h:=P(0,28.4,8.)
	var s:=P(22,19.5,19)
	head(h,s)
	lump(P(0,24.,15.4),P(14.4,9.4,9.4),BELLY)
	dab(MARK,P(6.4,31.6,12),P(11,13,14),.10)
	dab(BELLY,P(0,33,17),P(4.,12,12),.2)
	cheeks(9.2,25.2,13.4,4.)
	gaze(5.6,29.6,4.4,"#6B4630",40.,true)
	for k in [-1.,1.]:
		var f:=front(k*2.6,25.4)
		rejoin(_joints.Head)
		blob("#B56A78",f[0],P(1.3,1.0,.6))
	mouth(22.6,5.,"u")
	for j in 4:horn(P((j-1.5)*1.6,37.4,8.),P((j-1.5)*2.4,35.4,13.),1.7,.4,FUR,1.)
	done(h,s,29.6)
	for k in [-1.,1.]:
		rejoin(_joints.Head)
		cord(c("#FFF0D0","Shiny"),[P(k*5.4,36.,6.4),P(k*7.2,39.,6.4),P(k*7.,41.4,6.8)],[1.5,1.1,.35])
	ears(P(9.6,33.,6.),func(k,r):
		horn(r,r+P(k*7.4,-.6,.4),2.3,1.5,MARK if k>0. else FUR)
		lump(r+P(k*4.4,.8,2.),P(7.,2.6,2.),FUR,P(0,0,-k*6),.5,true)
		dab(BLUSH,r+P(k*4.4,.4,1.4),P(8.,3.2,3.),.3))
	tail(P(0,18.4,-11.6),func(r):
		horn(r,r+P(0,-2.,-3.),.9,.75)
		horn(r+P(0,-2.,-3.),r+P(.4,-8.4,-3.6),.75,.65)
		horn(r+P(.4,-8.4,-3.6),r+P(.6,-12.6,-3.8),1.9,.3,MARK))

func mane(locks:Array,cell:=.44)->void: # [from, over, to, width, slot]
	clean()
	for m in locks:
		horn(m[0],m[1],m[3],m[3]*1.05,m[4],1.)
		horn(m[1],m[2],m[3]*1.05,m[3]*.22,m[4],.8)
	skin(cell)

func horse(slots:Array)->void:
	var l:=[2.7,4.5,5.6,-6.4,11.4]
	beast({"body":[15,14.5,21,15.4,-1.],"leg":l,"neck":P(0,22.6,6.2),"socks":BELLY,"toes":false},func():
		horn(P(0,16.4,4.),P(0,25,7.4),5.8,5.,FUR,3.)
		dab(FUR,P(0,16,10),P(14,16,14),.2))
	hooves(l,Pets.LIST.pony.hoof if slots.size()==1 else "#F6CF6B")
	var h:=P(0,30.6,8.6)
	var s:=P(20.5,18.5,18)
	head(h,s,"Body",P(0,23,5.6))
	horn(P(0,27.6,13.),P(0,26.2,18.),5.3,4.3,FUR,2.6)
	dab(BELLY,P(0,25.6,21),P(12,10,9),.2)
	dab(BELLY,P(0,33.6,17),P(3.6,9,10),.22)
	cheeks(8.2,27.6,14.2,4.2)
	gaze(6.1,31.,4.9,"#6A5A9A" if slots.size()>1 else "#6B4630",17.,true)
	for k in [-1.,1.]:
		var f:=front(k*1.9,27.2)
		rejoin(_joints.Head)
		blob("#A8707C",f[0],P(.9,.8,.5))
	mouth(24.6,3.8,"u")
	done(h,s,31.)
	_joints.Neck.scale*=1.15
	rejoin(_joints.Head)
	var locks:=[]
	for j in 4:locks.append([P(-1.6+j*1.,39.,8.),P(-2.4+j*1.8,38.6,13.6),P(-5.+j*2.7,33.6-j%2,17.),1.7,slots[j%slots.size()]])
	for j in 6:locks.append([P(0,39.4-j*2.6,4.6-j*.9),P(3.6,38.2-j*2.8,-.6-j*.9),P(6.6+sin(j)*.8,30.6-j*2.4,-1.8-j*.6),2.3,slots[(j+1)%slots.size()]])
	mane(locks)
	ears(P(5.4,37.8,5.8),func(k,r):
		horn(r+P(0,-.6,0),r+P(k*1.2,6.,.4),2.3,.4)
		dab(BLUSH,r+P(k*.6,2.2,1.6),P(2.6,6.,2.6),.25))
	joint("Tail",P(0,18.4,-11.))
	locks=[]
	for j in 6:locks.append([P((j-2.5)*.5,18.6,-11.),P((j-2.5)*1.2,18.4-j%2,-17.),P((j-2.5)*1.5+1.,5.4+absf(j-2.5)*1.2,-17.6+j%2),2.2,slots[j%slots.size()]])
	mane(locks)

func pony()->void:horse([MARK])

func frog()->void:
	beast({"body":[19,14,18,9.8,-1.],"leg":[2.6,6.,5.4,-3.4,6.],"neck":P(0,14.8,3.),"toes":false},func():
		for k in [-1.,1.]:lump(P(k*8.4,6.6,-3.6),P(8.6,10,13),FUR,V,2.2)
		for q in [[4,16,-5,4.6],[-4,16.4,-3,3.6],[1,16.6,-9,3.4]]:dab(MARK,P(q[0],q[1],q[2]),Vector3.ONE*q[3],.16))
	for k in [-1.,1.]:
		rejoin(_joints["LegFL" if k<0. else "LegFR"])
		for j in 3:blob("#F6D06B" if j==9 else Pets.LIST.frog.colours[0],P(k*6.+(j-1)*2.1,.8,9.6-absf(j-1)*.7),P(2.1,1.5,2.4),"Shiny")
	var h:=P(0,21.4,4.6)
	var s:=P(26,16,18.5)
	head(h,s,"Body",P(0,15,1.))
	for k in [-1.,1.]:lump(P(k*7.4,29.2,5.6),P(9.8,9.8,9.6),FUR,V,2.)
	dab(BELLY,P(0,15.6,12),P(28,11,18),.10)
	dab(MARK,P(0,29.6,3),P(5,4,5),.2)
	cheeks(9.4,20.8,11.2,4.8)
	gaze(7.4,29.8,6.,"#E9B64C")
	mouth(20.8,10.4,"u","#4A6A44")
	for k in [-1.,1.]:
		var f:=front(k*1.1,23.4)
		rejoin(_joints.Head)
		blob("#5E8A54",f[0],P(.5,.6,.3))
	done(h,s,29.8)
	_joints.Hat.position=Vector3(0,.137,.03)

func turtle()->void:
	beast({"body":[19,10,22,8.6,-1.],"leg":[2.9,7.4,6.4,-6.8,6.2],"neck":P(0,13,9.)},func():rule(BELLY,func(p):return smoothstep(8.,7.,p.y)))
	rejoin(_joints.Body) # the shell: six petals round a heart
	clean()
	lump(P(0,11.6,-1.6),P(23.5,18,25.5),MARK)
	lump(P(0,2.2,-1.6),P(60,15,60),MARK,V,1.2,true)
	for j in 7:
		var a:=TAU*j/6.
		var q:=P(0,20.2,-1.6) if j==6 else P(sin(a)*7.6,16.6,-1.6+cos(a)*8.2)
		lump(q,P(8.4,3.6,8.4),MARK,P(cos(a)*40.,0,-sin(a)*38.) if j<6 else V,.5)
		dab(BELLY,q,P(5.8,6.,5.8),.16)
	skin(.5)
	for j in 20:
		var a:=TAU*j/20.
		blob(Pets.LIST.turtle.colours[1],P(sin(a)*11.7,10.2,-1.6+cos(a)*12.8),P(3.4,2.2,3.4))
	_joints.Back.position=Vector3(0,.215,-.016)-_joints.Body.get_meta("spot")
	var h:=P(0,19.2,14.)
	var s:=P(17.5,15.5,15.5)
	head(h,s,"Body",P(0,12.6,8.))
	horn(P(0,10,7),P(0,17,12.4),4.2,4.6,FUR,2.6)
	dab(BELLY,P(0,14.4,20),P(11,6,12),.2)
	cheeks(6.4,17.,19.,3.8)
	gaze(4.5,20.4,4.,"#5B3A2E")
	mouth(16.6,4.6,"u")
	done(h,s,20.4,.52)
	tail(P(0,8,-12.4),func(r):horn(r,r+P(0,-.6,-3.8),1.9,.4))

# --- magic -------------------------------------------------------------------
func dragon()->void:
	beast({"body":[16.5,16,20,13.,-1.],"leg":[3.,4.8,5.2,-5.8,9.],"neck":P(0,19,4.6)},func():
		rule(BLUSH,func(p):return smoothstep(.20,.05,absf(fposmod(p.y,2.3)-1.15))*smoothstep(6.,5.2,absf(p.x))*smoothstep(4.,5.4,p.z)*.55)
		for j in 4:horn(P(0,20.2-j*.7,1.-j*3.6),P(0,24.4-j*.9,-.6-j*3.9),1.9,.35,MARK,.7))
	var s:=P(24,20,20)
	head(H,s)
	for k in [-1.,1.]:lump(P(k*7.,23.2,10.),P(10,9,10))
	lump(P(0,23.6,15.4),P(10.4,7.2,7.6))
	dab(BELLY,P(0,20.4,17),P(13,7,12),.2)
	cheeks(8.8,23.6,14.)
	gaze(5.7,28.,5.,"#E9A24C")
	for k in [-1.,1.]:
		var f:=front(k*1.7,25.4)
		rejoin(_joints.Head)
		blob("#4E8A7C",f[0],P(.8,.7,.4))
	mouth(22.8,5.,"u")
	flat("square","#FFFFFF",lie(front(1.7,21.4)[0]+P(0,0,.1),P(0,0,1),1.,180.),Vector2(.8,1.),.3,"Shiny")
	for j in 3:horn(P(0,36.6-j*.6,6.6-j*3.4),P(0,40.6-j*1.1,4.6-j*4.2),1.8,.3,MARK,.7)
	done(H,s,28.)
	ears(P(6.6,34.,3.6),func(k,r): # horns, and frilly ears below them
		horn(r,r+P(k*2.4,5.,-1.4),1.9,1.3,BELLY)
		horn(r+P(k*2.4,5.,-1.4),r+P(k*2.4,8.6,.6),1.3,.3,BELLY)
		for j in 3:horn(r+P(k*3.4,-4.6,.4),r+P(k*(9.6-j),-1.2-j*3.,-1.4),1.5,.35,MARK,.9))
	for k in [-1.,1.]:
		joint("WingL" if k<0. else "WingR",P(k*4.4,19.,-3.6))
		clean()
		var r:=P(k*4.4,19.,-3.6)
		var tips:=[P(k*17,15.6,-5),P(k*18.6,8.8,-7),P(k*14.6,3.2,-7.4),P(k*8.4,1.2,-6.)]
		horn(r,r+P(k*6.6,9.4,-2.6),1.1,.9)
		for q in tips:horn(r+P(k*6.6,9.4,-2.6),r+q*P(1,.72,1),.85,.4)
		for j in 3:
			for i in 5:horn(r+P(k*5.,6.,-2.4),r+(tips[j] as Vector3).lerp(tips[j+1],i/4.)*P(1,.72,1)*(.96-.13*sin(PI*i/4.)),.55,.42,MARK,1.2)
		skin(.42)
	tail(P(0,13,-10),func(r):
		horn(r,r+P(0,-1.6,-6.),3.3,2.2)
		horn(r+P(0,-1.6,-6.),r+P(1.6,2.4,-12.),2.2,1.2,FUR,2.)
		for k in [-1.,1.]:lump(r+P(1.6+k*1.6,5.4,-12.6),P(4.4,5.4,2.4),MARK,P(0,0,k*32),.9))

func unicorn()->void:
	horse([MARK,BELLY,BLUSH])
	rejoin(_joints.Head)
	put(X(P(0,38.2,12.4),P(24,0,0)),func():
		lathe("#FFE3A0",[0,0,1.9,0,1.5,3.,1.0,6.4,.5,9.6,0,11.],"Pearl")
		var spin:=[]
		for j in 34:
			var t:=j/33.
			spin.append(Vector3(cos(t*TAU*3.2)*1.9*(1.-t*.86),t*10.4,sin(t*TAU*3.2)*1.9*(1.-t*.86)))
		cord(c("#F6B94C","Gold"),spin,.30))
	rejoin(_joints.Body)
	for k in [-1.,1.]:
		for j in 3:star(c("#F6CF6B","Glow"),lie(P(k*(7.4-j*.3),15.6+(j%2)*3.4,-7.+j*3.),P(k,.12,-.1)),1.5-j*.25)

func cloud_bunny()->void:
	joint("Body",P(0,14,0),"")
	clean()
	for q in [[0,15,0,17,14,16],[-7,12.6,1,11,9,11],[7,12.6,1,11,9,11],[-4,11.4,6,9,8,8],[4,11.4,6,9,8,8],[0,12,-7,13,10,10],[-9,14.6,-4,8,7,8],[9,14.6,-4,8,7,8],[0,10.4,1,15,7,13]]:lump(P(q[0],q[1],q[2]),P(q[3],q[4],q[5]),BELLY,V,1.2)
	lump(P(0,18.6,3.),P(12.5,12,11.5),FUR,V,1.)
	for k in [-1.,1.]:lump(P(k*4.,17.4,8.),P(4.2,3.6,5.),FUR,V,1.)
	mark("Neck",P(0,22.6,4.),"Body",.88)
	mark("Back",P(0,20.4,-5.),"Body",1.,-20.)
	rejoin(_joints.Body)
	skin(.6)
	var h:=P(0,29.4,5.)
	var s:=P(22,18.5,18)
	head(h,s)
	for k in [-1.,1.]:
		lump(P(k*6.2,26.2,8.2),P(10,8.4,9))
		lump(P(k*1.8,25.6,13.4),P(5.,4.4,4.4),BELLY)
	for q in [[-3,38,4,6],[1.4,39.2,3.4,7],[5,37.6,3,5]]:lump(P(q[0],q[1],q[2]),Vector3.ONE*q[3],BELLY,V,.9)
	cheeks(8.2,26.,12.2,4.8)
	gaze(5.4,29.8,4.7,"#7FA8E0")
	nose(27.3,1.6)
	mouth(26.1,3.)
	done(h,s,29.8)
	ears(P(5.2,36.8,3.6),func(k,r):
		horn(r,r+P(k*4.,9.,-1.6),2.4,2.6)
		horn(r+P(k*4.,9.,-1.6),r+P(k*9.4,5.,-2.),2.6,2.,FUR,2.)
		for j in 3:lump(r+P(k*(9.8+j*.9),4.2-j*1.2,-2.+j%2),Vector3.ONE*(4.4-j*.6),BELLY,V,.8)
		dab(BLUSH,r+P(k*2.,5.,1.),P(3.4,9.,3.6),.3,P(0,0,-k*22)))
	tail(P(0,15,-11),func(r):
		for j in 6:lump(r+P(cos(j*2.4)*1.9,sin(j*2.4)*1.7,-1.4),Vector3.ONE*4.4,BELLY,V,.8))

func star_fox()->void:
	fox_body_magic()

func fox_body_magic()->void:
	beast({"body":[13.4,13,19,13.,-1.],"leg":[2.3,3.9,5.2,-5.8,10.],"neck":P(0,18.8,4.8),"socks":MARK},func():
		for j in 7:horn(P((j-3)*1.5,18.6,6.4),P((j-3)*2.3,13.2+absf(j-3)*1.2,10.2),1.8,.25,BELLY)
		for q in [[6.4,15,-4],[-6.4,14.6,-1],[6.2,17,1],[-6.,17.6,-6]]:dab(MARK,P(q[0],q[1],q[2]),Vector3.ONE*2.4,.4))
	var s:=P(23,18.5,18.5)
	head(H,s)
	for k in [-1.,1.]:
		lump(P(k*7.4,24.2,8.4),P(10,8,10))
		for j in 2:horn(P(k*9.4,25.4-j*1.8,7.),P(k*(15.-j*1.4),25.-j*3.6,4.6),2.4,.25,BELLY,1.)
	horn(P(0,24.6,14.),P(0,23.8,18.2),3.7,1.4)
	dab(BELLY,P(0,20.6,16),P(17,8.4,16),.12)
	cheeks(8.4,23.6,13.2)
	gaze(5.3,27.4,4.8,"#B79CF0",16.4)
	nose(24.2,2.,"#5A3F7A","ball")
	mouth(22.4,2.9)
	done(H,s,27.4)
	rejoin(_joints.Head)
	star(c("#FFE58A","Glow"),lie(P(0,34.1,14.),P(0,.5,1)),2.3)
	ears(P(7.4,33.,5.2),func(k,r):
		horn(r+P(0,-1.4,0),r+P(k*4.2,11.8,-1.2),4.1,.35)
		lump(r+P(k*1.8,3.,3.2),P(4.2,13.,3.4),FUR,P(-6,0,-k*19),.7,true)
		dab(BLUSH,r+P(k*1.6,2.6,2.2),P(5.4,13.,4.2),.2,P(0,0,-k*19))
		dab(MARK,r+P(k*4.2,12.,-1.2),P(6,8,7),.25))
	joint("Tail",P(0,14.4,-9.8))
	clean()
	var r:=P(0,14.4,-9.8)
	for k in [-1.,0.,1.]: # three tails, a star on each
		horn(r,r+P(k*4.4,2.4,-5.4),1.7,3.,FUR,1.)
		horn(r+P(k*4.4,2.4,-5.4),r+P(k*9.4,9.4+(3. if k==0. else 0.),-9.4),3.1,3.3,FUR,1.4)
		horn(r+P(k*9.4,9.4+(3. if k==0. else 0.),-9.4),r+P(k*11.4,17.+(4. if k==0. else 0.),-7.4),3.2,.4,FUR,1.4)
		dab(MARK,r+P(k*11.4,18.+(4. if k==0. else 0.),-7.4),P(8.6,10,10),.2)
	skin(.52)
	for k in [-1.,0.,1.]:star(c("#FFE58A","Glow"),X(r+P(k*11.6,18.6+(4. if k==0. else 0.),-6.8)),1.9)

func moon_cat()->void:
	beast({"body":[13.6,13.6,20,13.2,-1.],"leg":[2.3,3.9,5.,-6.,10.2],"neck":P(0,18.8,4.6),"socks":MARK},func():
		for q in [[6.6,16,-5],[-6.6,14,-3],[5.6,18.4,0],[-5.4,18.8,-7],[6.8,13,1]]:dab(MARK,P(q[0],q[1],q[2]),Vector3.ONE*2.2,.4))
	var s:=P(24,19.5,19.5)
	head(H,s)
	for k in [-1.,1.]:lump(P(k*7.2,23.8,8.8),P(10,8.4,10.6))
	lump(P(0,23.4,15.),P(7.8,5.2,6.),BELLY)
	cheeks(8.8,23.4,13.8)
	gaze(5.4,27.,5.4,"#F6CF6B",40.,true)
	nose(24.6,1.7)
	mouth(23.5,3.4)
	whiskers(6.4,24.4,6.4)
	done(H,s,27.)
	rejoin(_joints.Head)
	moon(c("#FFE9A6","Glow"),lie(P(0,34.4,14.4),P(0,.5,1),1.,30.),2.5)
	ears(P(7.4,33.6,5.6),func(k,r):
		horn(r+P(0,-1.2,0),r+P(k*2.8,9.,0),4.2,.45)
		lump(r+P(k*1.2,2.4,3.4),P(4.4,10.,3.3),FUR,P(-6,0,-k*16),.7,true)
		dab(BLUSH,r+P(k*1.2,2.,2.4),P(5.4,11.,4.),.2,P(0,0,-k*16))
		dab(MARK,r+P(k*2.9,9.4,0),P(4,4.4,5),.3))
	joint("Tail",P(0,15,-10))
	clean()
	var r:=P(0,15,-10)
	var line:=[P(0,0,0),P(0,2.6,-5.),P(-1.4,8.,-8.),P(-1.,14.4,-7.4),P(2.,18.4,-6.4)]
	for j in 4:horn(r+line[j],r+line[j+1],1.5-j*.12,1.38-j*.12)
	dab(MARK,r+line[4],P(6,7,7),.3)
	skin(.44)
	moon(c("#FFE9A6","Glow"),X(r+P(3.4,20.4,-6.2),P(0,0,-20)),2.7)

func slime()->void:
	joint("Body",P(0,.5,0),"")
	joint("Head",P(0,10,0))
	clean()
	lump(P(0,9.6,0),P(29,25,27))
	lump(P(0,4.6,0),P(34,11,32),FUR,V,5.)
	horn(P(0,20,0),P(.6,27.4,-.6),4.4,.8,FUR,4.)
	lump(P(0,-5,0),P(80,10.6,80),FUR,V,.6,true)
	dab(BELLY,P(0,3,0),P(40,9,40),.6)
	cheeks(8.6,10.2,11.,5.)
	gaze(5.2,13.2,4.8,"#C95A84")
	mouth(9.8,4.,"u","#8A3A5A",40.,true)
	mark("Hat",P(0,25.,0),"Head",1.05)
	mark("Face",front(0,13.2)[0],"Head",1.05)
	mark("Neck",P(0,5.6,0),"Body",2.6)
	mark("Back",P(0,17,-10),"Body",1.2,-50.)
	rejoin(_joints.Head)
	skin(.7)
	rejoin(_joints.Body) # what it had for lunch, still floating inside
	put(X(P(-6.4,8.4,-1.),P(0,0,24)),func():berry(X(V),4.4))
	star(c("#FFE58A","Shiny"),X(P(6.6,14.4,-2.),P(0,-20,14)),2.2)
	for q in [[2,18,-3,1.5],[-3,16.6,3,1.1],[8,7.4,2,1.7],[-9,14.6,0,1.],[1.6,5.4,4,1.2]]:blob("#FFFFFF",P(q[0],q[1],q[2]),Vector3.ONE*q[3],"Pearl")

func mushroom()->void:
	joint("Body",P(0,4,0),"")
	clean()
	lump(P(0,10.4,0),P(16.5,15,15),BELLY)
	lump(P(0,7.2,0),P(18.5,9.6,17),BELLY,V,3.)
	mark("Neck",P(0,14.6,0),"Body",1.25)
	mark("Back",P(0,10.4,-7.4),"Body",.9,-80.)
	rejoin(_joints.Body)
	skin(.6)
	for k in [-1.,1.]:
		joint("LegBL" if k<0. else "LegBR",P(k*4.,4.4,0),"")
		clean()
		lump(P(k*4.2,1.9,1.2),P(6.,3.9,7.6),BELLY)
		skin(.45)
		joint("WingL" if k<0. else "WingR",P(k*8.,13.,1.))
		clean()
		horn(P(k*8.,13.,1.),P(k*11.6,9.4,2.6),1.9,2.2,BELLY)
		skin(.45)
	var h:=P(0,20,0)
	var s:=P(19,16,17)
	head(h,s,"Body",P(0,14.4,0))
	rule(BELLY,func(_p):return 1.)
	cheeks(7.2,16.6,6.6,4.4)
	gaze(4.6,19.2,4.4,"#7A4A3A")
	mouth(16.2,3.4,"u")
	skin(.55)
	lump(P(0,27.4,0),P(33,22,33)) # the cap
	lump(P(0,16.8,0),P(60,17.8,60),FUR,V,1.6,true)
	for j in 9:
		var a:=j*2.39996
		var r:=sqrt((j+.25)/9.)*13.4
		dab(MARK,P(cos(a)*r,27.4+11.*sqrt(maxf(0.,1.-r*r/270.)),sin(a)*r),Vector3.ONE*(6.4-r*.2),.10)
	dab(BELLY,P(0,24.2,0),P(30,3.6,30),.2)
	mark("Hat",top(0,0),"Head",1.05)
	mark("Face",P(0,19.2,8.6),"Head",.80)
	rejoin(_joints.Head)
	skin(.66)
	for j in 20:
		var a:=TAU*j/20.
		cord(c("#F3DCC4"),[P(sin(a)*7.6,25.2,cos(a)*7.6),P(sin(a)*14.4,25.6,cos(a)*14.4)],[.34,0.27,.2])
	put(X(P(9.4,35.4,6.),P(26,20,-30)),func():
		for j in 2:leaf(c("#8CC56F"),X(P((j-.5)*1.4,0,0),P(0,0,40-80*j)),3.))

func fairy()->void:
	joint("Body",P(0,12,0),"")
	clean()
	lump(P(0,13.4,0),P(11,12.5,10.5),BELLY)
	for k in [-1.,1.]:horn(P(k*2.4,9,0),P(k*3.,3.6,1.),1.8,1.5,BELLY)
	mark("Neck",P(0,18.4,0),"Body",.72)
	mark("Back",P(0,15,-5.4),"Body",.7,-85.)
	rejoin(_joints.Body)
	skin(.5)
	for row_ in 2: # a skirt of petals
		for j in 9:
			var a:=TAU*(j+row_*.5)/9.
			petal(c(Pets.LIST.fairy.colours[0] if row_ else Pets.LIST.fairy.colours[2]),X(P(0,15.4-row_*1.2,0),P(0,rad_to_deg(a),0))*X(P(0,0,3.2),P(142-row_*8,0,0)),6.4,9.4-row_*1.4,.35)
	for k in [-1.,1.]:
		joint("WingL" if k<0. else "WingR",P(k*2.4,17.6,-4.6))
		for j in 2:
			var a:=X(P(k*2.4,17.6,-4.6),P(-8,k*26,-k*(48+j*58)))
			petal(c("#D9F3E4","Glass"),a,7.6-j*1.6,17.-j*5.,.12,.35)
			cord(c("#9BD9C0"),[a*P(0,.4,.3),a*P(0,13.-j*4.,.4)],[.24,0.15,.06])
	var h:=P(0,27.4,1.)
	var s:=P(20,17.5,17)
	head(h,s,"Body",P(0,19.6,0))
	rule(BELLY,func(_p):return 1.)
	cheeks(7.2,24.8,8.,4.6)
	gaze(4.9,28.,4.6,"#6FAE62",40.,true)
	mouth(24.9,3.2,"u")
	done(h,s,28.)
	rejoin(_joints.Head)
	for ring_ in 2: # the flower it lives in
		clean()
		for j in 10:
			var a:=TAU*(j+ring_*.5)/10.
			var out_:=P(sin(a),cos(a),0)
			lump(P(0,27.6,-1.2-ring_*1.7)+out_*(11.+ring_*1.6),P(8.4,12.,2.8),FUR if ring_==0 else MARK,P(-14,0,-rad_to_deg(a)),.6)
		skin(.55)
	for k in [-1.,1.]:
		cord(c("#6FAE62"),[P(k*2.,36,2),P(k*4.,41,3),P(k*6.4,43,4.4)],[.42,.34,.26])
		blob("#FFE58A",P(k*6.6,43.4,4.6),Vector3.ONE*2.5,"Glow")

func candy_bear()->void:
	beast({"body":[18,17,17.5,13.,-1.],"leg":[3.4,5.2,4.6,-4.4,8.6],"neck":P(0,20,2.6)})
	rejoin(_joints.Body) # a lollipop swirl on its tummy
	for j in 2:
		var swirl:=[]
		for i in 30:
			var t:=i/29.
			var a:=t*TAU*1.5+PI*j
			var p:=P(cos(a)*t*4.6,12.6+sin(a)*t*4.6,0)
			swirl.append(P(p.x,p.y,-1.+8.75*sqrt(maxf(.05,1.-pow(p.x/9.,2.)-pow((p.y-13.)/8.5,2.)))+.6))
		cord(c("#FFF9F2" if j else "#F28BA6","Candy"),swirl,.62)
	var h:=P(0,28.4,4.4)
	var s:=P(24,20.5,19.5)
	head(h,s)
	for k in [-1.,1.]:lump(P(k*7.,24.8,7.6),P(10,9,10))
	lump(P(0,25.,13.),P(9.4,7.2,7.),BELLY)
	cheeks(9.,24.8,11.2,4.8)
	gaze(5.7,29.,4.4,"#8A3A5A")
	nose(26.9,2.7,"#8A3A5A","ball")
	mouth(24.9,3.6)
	done(h,s,29.)
	ears(P(8.6,36.,3.),func(k,r):
		lump(r+P(k*.6,1.4,0),P(8.2,8.2,4.6))
		lump(r+P(k*.6,1.4,2.6),P(4.8,4.8,2.6),FUR,V,.8,true)
		dab(BELLY,r+P(k*.6,1.4,2.),P(5.4,5.4,3.),.2))
	tail(P(0,11,-9.6),func(r):lump(r,Vector3.ONE*5.2,BELLY))
	rejoin(_joints.Head) # one twist of wrapper by the ear
	bow(c("#FFF9F2","Satin"),X(P(8.4,34.8,8.6),P(-10,24,-22)),3.6,c("#F28BA6","Satin"))

func ghost()->void:
	joint("Body",P(0,13,0),"")
	joint("Head",P(0,14,0))
	clean()
	lump(P(0,22,0),P(24,24,22))
	horn(P(0,20,0),P(0,9,-1.),10.8,11.4,FUR,4.)
	horn(P(0,9,-6.),P(2.4,3.6,-13.),6.4,.8,FUR,4.)
	for j in 9:
		var a:=TAU*j/9.
		lump(P(sin(a)*8.6,3.6,-1.+cos(a)*8.),P(7.4,8.4,7.4),FUR,V,1.6)
	lump(P(0,1.6,-1.),P(18,10,17),FUR,V,1.4,true)
	dab(BELLY,P(0,2,0),P(40,14,40),.6)
	cheeks(7.6,20.,10.,4.8)
	gaze(4.7,23.4,4.6,"#8C7AD0")
	mouth(19.8,3.4,"u","#6A5A9A",40.,true)
	mark("Hat",top(0,-.6),"Head",1.)
	mark("Face",front(0,23.4)[0],"Head",1.)
	mark("Neck",P(0,14.6,0),"Body",1.95)
	mark("Back",P(0,19,-11),"Body",1.,-80.)
	rejoin(_joints.Head)
	skin(.62)
	for k in [-1.,1.]:
		joint("WingL" if k<0. else "WingR",P(k*10.4,17.,2.))
		clean()
		horn(P(k*10.,17.,2.),P(k*14.6,15.4,5.),2.5,1.9)
		skin(.45)
	rejoin(_joints.Head)
	bow(c("#F9A9BC","Satin"),X(P(7.4,32.,6.),P(-16,20,-26)),3.2)

# --- treats and things to wear -----------------------------------------------
func small(kind:String,id:String)->Node3D:
	start({"Strawberry":"#EE4F68","Seeds":"#FFE39A","Leaves":"#6FAE62"})
	piece.name=id
	node=piece
	at=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*CM),V)
	unit=CM
	call(kind+"_"+id)
	finish()
	for m in piece.find_children("*","MeshInstance3D",true,false):m.layers=1
	return piece

func hoop(part:String,x:Transform3D,r:float,thick:float)->void:
	put(x,func():
		var line:=[]
		for j in 28:line.append(P(cos(TAU*j/28)*r,sin(TAU*j/28)*r,0))
		cord(part,line,thick,true))

func cup_cake(cake:String,top_:String,paper:="#F9A9BC")->void:
	lathe(paper,[0,0,2.6,0,3.5,3.,0,3.],"Satin")
	for j in 14:cord(c("#FFFFFF"),[P(sin(TAU*j/14)*2.64,.1,cos(TAU*j/14)*2.64),P(sin(TAU*j/14)*3.5,2.9,cos(TAU*j/14)*3.5)],.12)
	blob(cake,P(0,3.2,0),P(7.4,3.,7.4))
	var line:=[]
	for j in 44:
		var t:=j/43.
		var a:=t*TAU*3.2
		line.append(P(cos(a)*3.*(1.-t),4.+t*3.6,sin(a)*3.*(1.-t)))
	cord(c(top_,"Satin"),line,[1.15,.9,.35])

func treat_fish_biscuit()->void:
	put(X(P(0,2.6,0),P(-24,0,0)),func():
		flat("heart","#E9B06A",X(P(-3.6,0,0),P(0,0,90)),Vector2(4.4,3.6),1.4)
		blob("#F2BE7C",V,P(7.6,4.8,1.8))
		for j in 3:cord(c("#C98748"),smooth([P(.2-j*1.3,1.3,.85),P(-.3-j*1.3,0,.95),P(.2-j*1.3,-1.3,.85)]),.16)
		blob("#5A3440",P(2.4,.5,.8),P(.7,.8,.4),"Shiny")
		cord(c("#5A3440"),smooth([P(2.2,-.7,.85),P(2.7,-.95,.8),P(3.1,-.7,.7)]),.13))
func treat_bone_cookie()->void:
	put(X(P(0,2.4,0),P(-30,0,-16)),func():
		for k in [-1.,1.]:
			for j in [-1.,1.]:blob("#EDC188",P(k*3.4,j*1.25,0),P(3.2,3.,1.9))
		blob("#EDC188",V,P(7.4,2.6,1.8))
		flat("heart","#F28BA6",X(P(0,0,.9)),Vector2(2.2,2.),.5,"Candy")
		for j in 6:blob("#FFF9F2",P(-3.6+j*1.45,.5-(j%2)*1.1,.92),P(.36,.36,.3)))
func treat_seed_mix()->void:
	lathe("#A9C8F5",[0,0,2.8,0,4.4,2.4,4.1,2.5,2.6,.5,0,.5],"Porcelain")
	for j in 34:
		var a:=j*2.4
		var r:=sqrt(j/34.)*3.5
		blob(["#8B6A4C","#F2C879","#FFF1D0","#D98C5F","#9CC47C"][j%5],P(cos(a)*r,2.3+(1.-r/3.5)*.9,sin(a)*r),P(1.,.55,1.5),"Shiny",P(j*20,j*47,0))
func treat_clover_cake()->void:
	lathe("#FFF6E6",[0,0,4.,0,4.2,.5,4.2,3.,3.8,3.5,0,3.6],"Satin")
	lathe("#A9D99A",[0,2.6,4.3,2.6,4.4,3.2,3.9,3.7,0,3.8],"Candy")
	for j in 9:blob("#A9D99A",P(sin(TAU*j/9)*4.2,2.5-(j%3)*.4,cos(TAU*j/9)*4.2),P(1.2,1.8,.9),"Candy")
	for j in 4:flat("heart","#6FB56A",X(P(0,4.2,0),P(-62,0,0))*X(P(0,0,0),P(0,0,j*90))*X(P(0,1.4,0),P(0,0,180)),Vector2(2.2,2.2),.5)
func treat_carrot_cupcake()->void:
	cup_cake("#D99A62","#FFF3DC","#F7B07A")
	put(X(P(0,8.6,0),P(14,0,0)),func():
		blob("#F28C4A",P(0,-.4,0),P(1.8,3.2,1.8))
		for j in 3:cord(c("#7CBF6B"),[P(0,1.,0),P((j-1)*.8,2.6,0)],[.34,.3,.1]))
func treat_berry_tart()->void:
	lathe("#E2A867",[0,0,3.4,0,4.6,2.2,4.2,2.3,3.4,1.,0,1.])
	blob("#FFF0CE",P(0,1.6,0),P(8.,1.6,8.),"Satin")
	for j in 8:
		var a:=TAU*j/7.
		var p:=P(sin(a)*2.6,2.7,cos(a)*2.6) if j<7 else P(0,3.3,0)
		blob(["#6E7FD0","#EE5F6E"][j%2],p,Vector3.ONE*2.2,"Shiny")
	leaf(c("#7CBF6B"),X(P(.9,4.2,0),P(-50,30,0)),1.8)
func treat_bamboo_roll()->void:
	for j in 3:
		put(X(P((j-1)*3.5,1.4+(1.6 if j==1 else 0.),(.0 if j==1 else .6)),P(90,0,0)),func():
			lathe("#6FAE62",[0,-1.3,1.6,-1.3,1.7,0,1.6,1.3,0,1.3])
			blob("#FFFDF4",P(0,1.2,0),P(2.7,.8,2.7))
			blob("#F28C6A",P(0,1.5,0),P(1.2,.6,1.2)))
func treat_apple_slice()->void:
	for j in 3:
		put(X(P((j-1)*2.5,2.2,0),P(0,(j-1)*24,(j-1)*-14)),func():
			blob("#EE5F6E",P(0,-.3,-.3),P(1.5,4.4,4.2),"Shiny")
			blob("#FFF6DC",P(0,.1,.25),P(1.62,3.9,3.6))
			for k in [-1.,1.]:blob("#6A4334",P(k*.82,.1,.5),P(.24,.9,.5),"Shiny"))
func treat_acorn_muffin()->void:
	cup_cake("#C98A4E","#D9A468","#9CC47C")
	blob("#C98A4E",P(0,8.2,0),P(1.9,2.4,1.9),"Shiny")
	blob("#8B5E3C",P(0,9.1,0),P(2.3,1.2,2.3))
func treat_clam_bun()->void:
	for k in [-1.,1.]:
		for j in 7:
			var a:=(j-3)*.40
			cord(c("#F7C6CF" if k>0 else "#F09CB0","Pearl"),[P(0,1.8,-3.),P(sin(a)*3.6,1.8+k*1.5+ (1. if k>0 else 0.),-3.+cos(a)*3.),P(sin(a)*4.6,1.8+k*.7+(1.4 if k>0 else 0.),-3.+cos(a)*6.)],[.4,.9,.8])
	blob("#FFFDF4",P(0,2.2,0),P(6.4,1.8,5.6))
	blob("#FFFFFF",P(0,2.9,2.2),Vector3.ONE*1.7,"Pearl")
func treat_pea_soup()->void:
	lathe("#FFE6A8",[0,0,2.4,0,4.6,2.8,4.2,3.,2.3,.6,0,.6],"Porcelain")
	blob("#9CCF7F",P(0,2.5,0),P(8.2,.8,8.2),"Shiny")
	for j in 7:blob("#6FAE62",P(cos(j*2.4)*(.6+j*.4),2.9,sin(j*2.4)*(.6+j*.4)),Vector3.ONE*1.25,"Shiny")
	cord(c("#FFFDF4"),smooth([P(-2.4,2.95,1.6),P(-1.,2.98,2.5),P(.8,2.95,1.9),P(2.4,2.95,2.2)]),.18)
func treat_corn_pop()->void:
	lathe("#F28BA6",[0,0,2.3,0,3.2,4.4,2.9,4.4,2.1,.5,0,.5],"Satin")
	for j in 6:cord(c("#FFFDF8"),[P(sin(TAU*j/6)*2.35,.1,cos(TAU*j/6)*2.35),P(sin(TAU*j/6)*3.2,4.3,cos(TAU*j/6)*3.2)],.46)
	for j in 16:
		var a:=j*2.4
		var r:=sqrt(j/16.)*2.9
		for k in 3:blob("#FFF6D6" if k else "#FFE08A",P(cos(a)*r+cos(k*2.1)*.5,5.6-r*.4+sin(k*2.1)*.4,sin(a)*r+(k-1)*.4),Vector3.ONE*1.3)
func treat_moon_cookie()->void:
	put(X(P(0,2.8,0),P(-22,0,-14)),func():
		moon(c("#F2CF86"),X(V),7.4)
		for j in 5:blob("#FFF9EC",P(-1.9+sin(j*1.2-1.6)*-1.2+.2,(j-2)*1.25,.9),Vector3.ONE*.5,"Pearl")
		star(c("#FFE58A","Glow"),X(P(1.6,.4,.2)),1.8))
func treat_ice_pop()->void:
	put(X(P(0,3.6,0),P(-14,0,18)),func():
		for j in 3:blob(["#A9DDF5","#FFFDF8","#F9A9BC"][j],P(0,2.4-j*1.7,0),P(4.,3.2,2.2),"Candy")
		blob("#EBCB9C",P(0,-3.4,0),P(1.1,3.6,.6))
		blob("#FFFFFF",P(-1.,2.8,.95),P(.5,1.6,.3),"Glow"))
func treat_mango_cube()->void:
	blob("#F2A24D",P(0,1.6,0),P(9.,3.,6.4),"Shiny")
	for x in 4:
		for z in 3:pad(c("#FFD063","Candy"),"square",X(P((x-1.5)*1.75,2.9-absf(x-1.5)*.3,(z-1)*1.7),P(-90,0,0)),Vector2(1.5,1.5),1.2)
	leaf(c("#7CBF6B"),X(P(4.,2.2,0),P(0,0,-60)),3.)
func treat_pumpkin_pie()->void:
	lathe("#E2A867",[0,0,3.8,0,5.,1.9,4.5,2.1,3.7,.8,0,.8])
	blob("#F0964A",P(0,1.6,0),P(9.,1.8,9.),"Satin")
	for j in 14:blob("#EDC188",P(sin(TAU*j/14)*4.6,2.1,cos(TAU*j/14)*4.6),P(1.9,1.1,1.5))
	blob("#FFFDF4",P(0,2.9,0),P(3.4,1.8,3.4),"Satin")
	blob("#FFFDF4",P(0,3.9,0),P(1.9,1.6,1.9),"Satin")
func treat_daisy_salad()->void:
	lathe("#F9C9D6",[0,0,2.4,0,4.4,2.4,4.1,2.6,2.3,.5,0,.5],"Porcelain")
	for j in 12:leaf(c("#8CC56F" if j%2 else "#B5DD94"),X(P(sin(j*2.4)*1.6,2.,cos(j*2.4)*1.6),P(38+j%3*14,j*137,0)),4.)
	for j in 3:daisy(c("#FFFFFF"),c("#F6CF6B"),X(P(sin(j*2.1)*1.9,4.2,cos(j*2.1)*1.9),P(-66,j*40,0)),2.6)
func treat_sugar_apple()->void:
	blob("#EE4F68",P(0,2.9,0),P(6.2,5.8,6.2),"Candy")
	blob("#FFE0A6",P(0,1.,0),P(5.6,2.,5.6),"Candy")
	cord(c("#EBCB9C"),[P(0,4.6,0),P(.8,9.4,0)],.42)
	for j in 16:blob("#FFFFFF",P(sin(j*2.4)*3.,1.4+(j%5)*.5,cos(j*2.4)*3.),Vector3.ONE*.42,"Pearl")
	blob("#FFFFFF",P(-1.6,4.4,2.),P(1.2,1.5,.6),"Glow")
func treat_lily_jelly()->void:
	blob("#6FB56A",P(0,.4,0),P(10,.8,9.4))
	blob("#BDEFD0",P(0,2.6,0),P(6.4,4.6,6.4),"Glass")
	for r in 2:
		for j in 6:petal(c("#F9B7CB" if r else "#FFE3EC"),X(P(0,1.8+r*.4,0),P(0,j*60+r*30,0))*X(V,P(34-r*16,0,0)),1.7,3.-r*.6,.4)
	blob("#F6CF6B",P(0,2.8,0),Vector3.ONE*1.1)
func treat_lettuce_wrap()->void:
	put(X(P(0,2.2,0),P(0,20,8)),func():
		blob("#A5D68A",V,P(8.4,3.6,3.8))
		for j in 9:blob("#C9EBA8",P(4.,sin(TAU*j/9)*1.6,cos(TAU*j/9)*1.7),P(1.4,1.5,1.5))
		for j in 3:blob(["#EE5F6E","#F6CF6B","#F28C4A"][j],P(4.4,sin(j*2.1)*.7,cos(j*2.1)*.7),P(1.6,1.1,1.1),"Shiny")
		cord(c("#F28BA6","Satin"),smooth([P(-.6,1.9,0),P(-.6,0,2.),P(-.6,-1.9,0),P(-.6,0,-2.),P(-.6,1.9,0)]),.3))
func treat_pepper_puff()->void:
	for j in 3:
		blob("#F2B36A",P((j-1)*3.,1.7+(1.8 if j==1 else 0.),(-1. if j==1 else .5)),P(4.2,3.6,4.))
		put(X(P((j-1)*3.,3.4+(1.8 if j==1 else 0.),(-1. if j==1 else .5)),P(-20,0,j*40-40)),func():
			blob("#EE4F4F",P(0,.6,0),P(1.1,2.2,1.1),"Shiny")
			cord(c("#6FAE62"),[P(0,1.5,0),P(.4,2.4,0)],.2))
func treat_rainbow_donut()->void:
	put(X(P(0,2.6,0),P(-26,0,0)),func():
		hoop(c("#EDC188"),X(V),3.,1.55)
		for j in 6:
			var line:=[]
			for i in 6:line.append(P(cos(TAU*(j+i/5.)/6)*3.,sin(TAU*(j+i/5.)/6)*3.,.42))
			cord(c(["#F58CA0","#F9B27A","#FBE08A","#A5DDA8","#A9C8F5","#C9B0EE"][j],"Candy"),line,1.4)
		for j in 14:blob("#FFFFFF",P(cos(j*2.4)*(2.3+j%3*.7),sin(j*2.4)*(2.3+j%3*.7),1.8),P(.3,.7,.3),"Pearl",P(0,0,j*50)))
func treat_cotton_candy()->void:
	cord(c("#FFFDF8"),[P(0,0,0),P(0,5,0)],[.4,.8,1.2])
	for j in 14:blob("#F9C0D8" if j%3 else "#BFE1F9",P(cos(j*2.4)*1.9,6.4+sin(j*1.7)*1.9,sin(j*2.4)*1.9),Vector3.ONE*3.7,"Fluff")
func treat_star_candy()->void:
	for j in 6:
		put(X(P(cos(j*1.05)*2.5,1.2+(1.7 if j%3==0 else 0.),sin(j*1.05)*2.2),P(-40,j*50,j*22)),func():
			star(c(["#FFE58A","#F9A9BC","#A9C8F5","#C9B0EE","#A5DDC8","#FFD0A0"][j],"Glow"),X(V),3.2))
func treat_moon_milk()->void:
	lathe("#5F6FA8",[0,0,2.3,0,2.8,.6,2.9,5.4,2.6,5.5,2.5,.8,0,.8],"Porcelain")
	blob("#F4F1FF",P(0,5.,0),P(5.1,.7,5.1),"Pearl")
	moon(c("#FFE9A6","Glow"),X(P(0,3.,2.9)),2.5)
	cord(c("#5F6FA8","Porcelain"),smooth([P(2.7,4.4,0),P(4.4,4.,0),P(4.3,2.,0),P(2.7,1.6,0)]),.42)
	for j in 3:star(c("#FFE9A6","Glow"),X(P((j-1)*1.3,5.5,(j%2)*.9),P(-80,0,j*20)),.9)
func treat_gummy_ring()->void:
	for j in 4:hoop(c(["#F28BA6","#A5DD9A","#FFD36B","#A9C8F5"][j],"Candy"),X(P((j-1.5)*1.9,1.1+(j%2)*1.4,(j%2)*-1.2),P(-70+j*16,j*20,0)),1.7,.78)
func treat_dew_drop()->void:
	leaf(c("#7CBF6B"),X(P(0,.5,-4.6),P(84,0,0)),10.)
	for j in 5:blob("#CDEFFF",P(cos(j*2.4)*(.3+j*.45),1.4,sin(j*2.4)*(.3+j*.45)),Vector3.ONE*(2.7-j*.32),"Glass")
	for j in 5:blob("#FFFFFF",P(cos(j*2.4)*(.3+j*.45)-.3,2.1-j*.1,sin(j*2.4)*(.3+j*.45)+.4),Vector3.ONE*.42,"Glow")
func treat_nectar_cup()->void:
	for j in 6:petal(c("#F9A3BE" if j%2 else "#FBC0D2"),X(P(0,.4,0),P(0,j*60,0))*X(V,P(26,0,0)),3.4,6.4,.35)
	blob("#FFC94D",P(0,3.,0),P(4.4,1.6,4.4),"Shiny")
	for j in 5:
		cord(c("#FFF0C0"),[P(0,2.6,0),P(cos(j*1.26)*.9,6.,sin(j*1.26)*.9)],.12)
		blob("#F2A24D",P(cos(j*1.26)*.9,6.2,sin(j*1.26)*.9),Vector3.ONE*.7,"Glow")
func treat_honey_pot()->void:
	lathe("#F2B04D",[0,0,2.6,0,3.8,1.8,3.6,4.2,2.6,5.2,2.9,5.7,2.4,5.8,2.3,5.,0,4.8],"Porcelain")
	blob("#FFC94D",P(0,5.3,0),P(4.8,1.2,4.8),"Shiny")
	cord(c("#FFC94D","Shiny"),smooth([P(1.8,5.7,1.9),P(2.3,5.,2.4),P(2.6,3.4,2.7)]),[.7,.8,.5])
	flat("heart","#FFF6DC",X(P(0,2.8,3.7),P(-8,0,0)),Vector2(2.6,2.3),.4)
	put(X(P(-.8,6.,0),P(0,0,24)),func():
		cord(c("#C98A4E"),[P(0,0,0),P(0,5.,0)],.34)
		for j in 4:blob("#D9A05F",P(0,-.6+j*.62,0),P(1.9-absf(j-1.5)*.3,.5,1.9-absf(j-1.5)*.3)))
func treat_night_macaron()->void:
	for j in 3:
		put(X(P((j-1)*3.2,1.8+(2.8 if j==1 else 0.),(-.3 if j==1 else 0.)),P(j*9-9,j*30,j*8-8)),func():
			for k in [-1.,1.]:blob(["#8C7AD0","#5F6FA8","#C9B0EE"][j],P(0,k*.95,0),P(4.6,2.,4.6),"Satin")
			blob("#FFF6DC",V,P(4.4,1.2,4.4),"Satin")
			star(c("#FFE58A","Glow"),X(P(0,2.,0),P(-90,0,0)),1.6))

# Hats stand on the head at y=0, the head being about 24 wide.
func wear_ribbon_bow()->void:bow(c("#F28BA6","Satin"),X(P(6.,-.4,4.),P(-24,16,-26)),9.,c("#FFE58A","Gold"))
func wear_flower_crown()->void:
	for j in 11:
		var a:=TAU*j/11.
		var x:=X(P(sin(a)*7.6,-1.6+cos(a)*.5,cos(a)*7.2),P(0,rad_to_deg(a),0))*X(V,P(-34,0,0))
		if j%3==0:rose(c("#F28BA6"),x,3.6)
		elif j%3==1:daisy(c("#FFFFFF"),c("#F6CF6B"),x,3.6)
		else:blossom(c("#C9B0EE"),c("#FFE58A"),x,3.2)
		leaf(c("#7CBF6B"),x*X(P(1.4,-1.,-.4),P(0,0,-120)),2.4)
func wear_party_hat()->void:
	put(X(P(1.5,-1.,0),P(-4,0,-10)),func():
		lathe("#A9C8F5",[0,0,4.6,0,.2,11.,0,11.],"Satin")
		for j in 9:
			var t:=(j%3)*.27+.12
			star(c("#FFE58A","Gold"),lie(P(sin(j*2.1)*4.7*(1.-t),t*11.,cos(j*2.1)*4.7*(1.-t)),P(sin(j*2.1),.4,cos(j*2.1))),1.5)
		for j in 14:blob("#F28BA6",P(sin(TAU*j/14)*4.5,.2,cos(TAU*j/14)*4.5),Vector3.ONE*2.1,"Fluff")
		for j in 8:blob("#F28BA6",P(cos(j*2.4)*.9,11.4+sin(j*1.7)*.8,sin(j*2.4)*.9),Vector3.ONE*1.9,"Fluff"))
func wear_strawberry_beret()->void:
	put(X(P(1.6,.2,0),P(-6,0,-14)),func():
		blob("#EE5F6E",P(0,1.,0),P(16,6.4,15),"Velvet")
		for j in 26:blob("#FFE39A",P(cos(j*2.4)*sqrt(j/26.)*6.8,1.+3.2*sqrt(maxf(0.,1.-j/26.*.80)),sin(j*2.4)*sqrt(j/26.)*6.4),P(.7,.5,1.),"Shiny")
		for j in 6:leaf(c("#7CBF6B"),X(P(0,4.,0),P(0,j*60,0))*X(V,P(78,0,0)),4.6)
		cord(c("#7CBF6B"),[P(0,4.,0),P(.6,6.2,.4)],.5))
func wear_tiny_crown()->void:
	put(X(P(0,-.6,0),P(-6,0,0)),func():
		lathe("#F6CF6B",[4.4,0,4.9,0,5.,2.4,4.5,2.4,4.4,0],"Gold")
		for j in 8:
			var a:=TAU*j/8.
			var d:=P(sin(a),0,cos(a))
			cord(c("#F6CF6B","Gold"),[d*4.7+P(0,2.,0),d*5.+P(0,5.4 if j%2==0 else 4.,0)],[1.3,.8,.3])
			blob("#F28BA6" if j%2==0 else "#A9C8F5",d*5.05+P(0,5.9 if j%2==0 else 4.4,0),Vector3.ONE*1.4,"Pearl")
			flat("heart","#EE4F68",lie(d*4.95+P(0,1.2,0),d),Vector2(1.5,1.4),.7,"Shiny"))
func wear_wizard_hat()->void:
	lathe("#7A6CC4",[0,-1.2,10.,-1.4,10.2,-.9,5.6,.4,4.6,4.4,2.8,9.,1.6,12.4,0,12.6],"Velvet")
	cord(c("#7A6CC4","Velvet"),smooth([P(0,11.6,0),P(.8,14.,-.6),P(3.,15.6,-1.6)]),[1.7,1.2,.4])
	hoop(c("#F6CF6B","Gold"),X(P(0,1.1,0),P(90,0,0)),5.4,.55)
	star(c("#FFE58A","Glow"),X(P(3.4,15.4,-1.6)),2.4)
	for j in 7:star(c("#FFE58A","Glow"),lie(P(sin(j*2.4)*(4.6-j*.3),3.+j*1.1,cos(j*2.4)*(4.6-j*.3)),P(sin(j*2.4),.3,cos(j*2.4))),1.4)
	moon(c("#FFE9A6","Glow"),lie(P(0,5.4,4.7),P(0,.3,1)),2.6)
func wear_sun_hat()->void:
	lathe("#F2D79A",[0,-1.6,12.4,-2.2,12.6,-1.7,6.4,.2,6.2,3.,4.4,5.,0,5.4])
	for j in 5:hoop(c("#DDB76F"),X(P(0,-1.75+j*.36,0),P(90,0,0)),12.-j*1.2,.16)
	hoop(c("#F28BA6","Satin"),X(P(0,.9,0),P(90,0,0)),6.4,.8)
	daisy(c("#FFFFFF"),c("#F6CF6B"),X(P(4.4,1.6,4.8),P(-14,42,0)),5.)
	bow(c("#F28BA6","Satin"),X(P(0,.9,-6.6),P(0,180,0)),5.4)
func wear_nightcap()->void:
	lathe("#A9C8F5",[0,-1.,7.4,-1.,6.4,2.4,4.2,5.,0,5.8],"Fluff")
	cord(c("#A9C8F5","Fluff"),smooth([P(0,3.8,0),P(3.4,7.6,-1.),P(8.,6.4,-1.6),P(10.,1.4,-1.)]),[4.4,3.,1.2])
	for j in 16:blob("#FFFDF8",P(sin(TAU*j/16)*7.3,-.8,cos(TAU*j/16)*7.3),Vector3.ONE*3.1,"Fluff")
	for j in 9:blob("#FFFDF8",P(10.2+cos(j*2.4)*.9,.6+sin(j*1.7)*.9,-1.+sin(j*2.4)*.9),Vector3.ONE*2.3,"Fluff")
	for j in 5:star(c("#FFE9A6","Glow"),lie(P(sin(j*1.4-2.8)*5.7,2.6,cos(j*1.4-2.8)*5.7),P(sin(j*1.4-2.8),.5,cos(j*1.4-2.8))),1.6)
func wear_halo()->void:
	hoop(c("#FFE9A6","Glow"),X(P(0,5.4,-.6),P(80,0,0)),5.4,.72)
	for j in 6:star(c("#FFFFFF","Glow"),X(P(sin(j*1.05)*5.4,5.6+cos(j*1.05)*.9,cos(j*1.05)*5.4-.6)),1.7)
func wear_bee_antennae()->void:
	cord(c("#5A3440","Satin"),smooth([P(-9.,-5.6,0),P(-5.,-.7,0),P(0,.5,0),P(5.,-.7,0),P(9.,-5.6,0)]),.55)
	for k in [-1.,1.]:
		cord(c("#5A3440","Satin"),smooth([P(k*3.,.2,0),P(k*4.,4.6,.6),P(k*6.4,7.,1.6)]),.34)
		blob("#FFD36B",P(k*6.7,7.4,1.8),Vector3.ONE*3.1,"Fluff")
		blob("#5A3440",P(k*6.7,7.4,1.8),P(3.2,.8,3.2),"Fluff")

# Faces: the middle of the eye line is the origin, the eyes sit near x=5.3.
func glasses(hex:String,rim:Callable)->void:
	for k in [-1.,1.]:
		put(X(P(k*5.4,0,.6),P(0,k*17,0)),rim.bind(k))
		cord(c(hex,"Gold"),smooth([P(k*8.2,.4,-.6),P(k*11.,.8,-5.),P(k*11.6,.6,-9.)]),.26)
	cord(c(hex,"Gold"),smooth([P(-2.4,.4,1.5),P(0,1.1,1.8),P(2.4,.4,1.5)]),.3)
func wear_round_glasses()->void:glasses("#E9A24C",func(_k):
	hoop(c("#E9A24C","Gold"),X(V),3.3,.36)
	blob("#E8F6FF",V,P(6.2,6.2,.3),"Glass"))
func wear_heart_glasses()->void:glasses("#EE5F6E",func(k):
	flat("heart","#EE5F6E",X(P(0,0,-.2)),Vector2(8.,7.2),.8,"Candy")
	flat("heart","#7E2E46",X(P(0,.1,.35)),Vector2(6.,5.3),.6,"Shiny")
	blob("#FFFFFF",P(-1.4*1.,1.2,.9),P(1.,.6,.3),"Glow",P(0,0,30)))
func wear_star_shades()->void:glasses("#FFD36B",func(_k):
	star(c("#FFD36B","Gold"),X(P(0,0,-.2)),8.4)
	blob("#5A3F7A",P(0,-.1,.5),P(3.6,3.6,.7),"Shiny")
	blob("#FFFFFF",P(-.8,.8,.95),P(.9,.6,.3),"Glow"))
func wear_monocle()->void:
	put(X(P(5.4,0,.8),P(0,17,0)),func():
		hoop(c("#E9A24C","Gold"),X(V),3.3,.44)
		blob("#E8F6FF",V,P(6.2,6.2,.3),"Glass"))
	cord(c("#E9A24C","Gold"),smooth([P(8.2,-1.6,.2),P(9.4,-6.,-.6),P(8.,-10.,1.)]),.18)
	beads(c("#E9A24C","Pearl"),smooth([P(8.2,-1.6,.2),P(9.2,-5.,-.4),P(8.4,-9.,.6)]),7,.6)
func wear_cheek_flowers()->void:
	for k in [-1.,1.]:
		blossom(c("#F9A3BE"),c("#FFE58A"),X(P(k*9.,-4.4,-1.8),P(0,k*44,k*14)),3.8)
		blob("#FFE58A",P(k*9.5,-4.4,-1.2),Vector3.ONE*1.1,"Glow")
func wear_star_freckles()->void:
	for k in [-1.,1.]:
		for j in 3:star(c("#FFE58A","Glow"),X(P(k*(7.4+j*1.5),-3.6-(j%2)*1.5,-.4-j*.9),P(0,k*(30+j*9),j*20)),1.7)
func wear_snorkel()->void:
	pad(c("#6FC3D8","Candy"),"square",X(P(0,.2,.6)),Vector2(18.,8.),1.7)
	pad(c("#DFF6FF","Glass"),"square",X(P(0,.2,1.7)),Vector2(15.6,6.),1.3)
	cord(c("#FFD36B","Candy"),smooth([P(10.6,-5.6,0),P(11.6,-2.,-1.),P(11.6,5.,-2.),P(11.,9.6,-2.)]),.95)
	for j in 3:blob("#FFFFFF",P(11.+j*.5,11.4+j*1.8,-2.),Vector3.ONE*(1.4-j*.3),"Glass")
func wear_moustache()->void:
	for k in [-1.,1.]:cord(c("#8A5238","Satin"),smooth([P(0,-4.6,2.6),P(k*2.6,-5.6,2.6),P(k*5.4,-5.,1.6),P(k*6.8,-3.2,.8)]),[1.3,1.2,.3])
func wear_clown_nose()->void:
	blob("#EE4F4F",P(0,-2.6,3.6),Vector3.ONE*4.2,"Candy")
	blob("#FFFFFF",P(-.8,-1.4,5.2),P(1.,.7,.4),"Glow")
func wear_lollipop()->void:
	put(X(P(3.6,-6.2,3.),P(-20,30,-50)),func():
		cord(c("#FFFDF8"),[P(0,-1.,0),P(0,5.,0)],.34)
		blob("#F28BA6",P(0,7.2,0),P(5.4,5.4,2.2),"Candy")
		var line:=[]
		for j in 26:line.append(P(cos(j*.5)*j*.09,7.2+sin(j*.5)*j*.09,1.15))
		cord(c("#FFFDF8","Candy"),line,.34))

# Necks: a ring of radius 6.4 lying flat, chest toward +Z.
func collar(hex:String,thick:=.8,style:="Satin")->void:hoop(c(hex,style),X(V,P(90,0,0)),6.5,thick)
func wear_bell_collar()->void:
	collar("#EE5F6E",.95)
	blob("#F6CF6B",P(0,-2.,7.1),Vector3.ONE*3.8,"Gold")
	hoop(c("#D9A03C","Gold"),X(P(0,-2.2,7.1),P(90,0,0)),1.9,.22)
	blob("#7A4A24",P(0,-3.3,8.4),P(.9,.8,.5))
	for j in 9:star(c("#FFE58A","Gold"),lie(P(sin(j*.7+.35)*7.3,0,cos(j*.7+.35)*7.3),P(sin(j*.7+.35),0,cos(j*.7+.35))),1.1)
func wear_bow_tie()->void:
	collar("#A9C8F5",.6)
	bow(c("#A9C8F5","Satin"),X(P(0,-.6,7.4)),9.5,c("#FFE58A","Pearl"))
	for k in [-1.,1.]:
		for j in 3:blob("#FFFFFF",P(k*(1.9+j*.9),-.6+(j%2)*.9-.4,8.3-j*.2),Vector3.ONE*.62,"Pearl")
func wear_scarf()->void:
	for j in 3:hoop(c("#F28BA6" if j!=1 else "#FFFDF8","Fluff"),X(P(0,(j-1)*1.25,0),P(90,0,0)),6.6-absf(j-1)*.3,1.15)
	for k in 2:
		for j in 6:pad(c("#F28BA6" if j%2==0 else "#FFFDF8","Fluff"),"square",X(P(2.+k*2.6,-2.-j*1.45,7.6+k*.4-j*.12),P(8,0,k*10-6)),Vector2(3.2,1.7),1.)
		for j in 4:cord(c("#F28BA6","Fluff"),[P(1.1+k*3.1+j*.62,-10.2,7.4),P(1.1+k*3.2+j*.68,-12.2,7.3)],.26)
func wear_pearls()->void:
	for j in 22:blob("#FFF6F0",P(sin(TAU*j/22)*6.9,cos(TAU*j/22)*-.8,cos(TAU*j/22)*6.9),Vector3.ONE*(1.9+maxf(0.,cos(TAU*j/22))*.7),"Pearl")
	flat("heart","#F28BA6",X(P(0,-3.1,7.5)),Vector2(3.6,3.3),1.3,"Shiny")
func wear_flower_lei()->void:
	for j in 15:
		var a:=TAU*j/15.
		blossom(c(["#F9A3BE","#FFE08A","#FFFDF8","#C9B0EE"][j%4]),c("#FFE58A"),lie(P(sin(a)*7.,cos(a)*-1.,cos(a)*7.),P(sin(a),.5,cos(a))),4.)
func wear_bandana()->void:
	collar("#EE5F6E",.8)
	put(X(P(0,-.4,6.9),P(6,0,180)),func():pad(c("#EE5F6E","Satin"),"heart",X(P(0,2.8,0)),Vector2(10.,9.4),.9))
	for j in 7:blob("#FFFDF8",P(((j%3)-1)*2.4+(j/3)*.8-.6,-1.4-(j/3)*1.8,7.7),Vector3.ONE*.8)
	bow(c("#EE5F6E","Satin"),X(P(0,0,-7.2),P(0,180,0)),5.)
func wear_heart_locket()->void:
	for j in 20:hoop(c("#F6CF6B","Gold"),X(P(sin(TAU*j/20)*6.9,-cos(TAU*j/20)*.9,cos(TAU*j/20)*6.9),P(90 if j%2 else 0,j*18,0)),.72,.20)
	flat("heart","#F6CF6B",X(P(0,-3.4,7.4)),Vector2(4.8,4.4),1.5,"Gold")
	flat("heart","#F28BA6",X(P(0,-3.3,8.3)),Vector2(2.8,2.5),.7,"Shiny")
func wear_ruffle()->void:
	for r in 2:
		for j in 18:petal(c("#FFFDF8" if r else "#F9C9D6","Satin"),X(P(0,.4-r*.5,0),P(0,j*20+r*10,0))*X(P(0,0,5.6),P(88+r*14,0,0)),3.4,4.8-r*.8,.5)
	bow(c("#F28BA6","Satin"),X(P(0,.6,8.)),5.,c("#FFE58A","Pearl"))
func wear_star_chain()->void:
	collar("#C9B0EE",.34,"Gold")
	for j in 9:star(c("#FFE58A","Glow"),lie(P(sin((j-4)*.36)*7.,-1.8-(1.4 if j==4 else 0.)+absf(j-4)*.3,cos((j-4)*.36)*7.),P(sin((j-4)*.36),0,cos((j-4)*.36))),3.4 if j==4 else 2.)
func wear_medal()->void:
	for k in [-1.,1.]:pad(c("#7CB8E8","Satin"),"square",X(P(k*1.8,-2.2,7.2),P(4,0,k*-24)),Vector2(2.4,6.),.5)
	collar("#7CB8E8",.7)
	put(X(P(0,-6.,7.9)),func():
		for j in 12:blob("#F6CF6B",P(sin(TAU*j/12)*2.5,cos(TAU*j/12)*2.5,0),P(1.5,1.5,1.),"Gold")
		blob("#F6CF6B",V,P(5.4,5.4,1.5),"Gold")
		star(c("#FFFDF8","Pearl"),X(P(0,0,.8)),3.2))

# Backs: the spine is y=0, the tail toward -Z.
func wear_angel_wings()->void:
	for k in [-1.,1.]:
		for r in 3:
			for j in 6-r:petal(c("#FFFDF8","Fluff"),X(P(k*(1.4+j*1.5),2.+j*1.1-r*.7,-r*.55+j*.1),P(-12,k*22,-k*(30+j*15))),3.2-r*.4,10.5-r*2.6-absf(j-2)*.5,.22,.3)
		cord(c("#FFFDF8","Fluff"),smooth([P(k*1.,.4,0),P(k*4.4,5.4,0),P(k*9.,7.6,0)]),[1.5,1.3,.7])
func wear_butterfly_wings()->void:
	for k in [-1.,1.]:
		for j in 2:
			var x:=X(P(k*1.,1.,0),P(-10,k*24,-k*(42+j*56)))
			petal(c("#C9B0EE","Satin"),x,10.-j*2.2,15.-j*4.,.10,.2)
			petal(c("#F9A3BE","Glow"),x*X(P(0,2.,.4)),6.6-j*1.6,10.-j*3.,.10,.2)
			for i in 3:blob("#FFFDF8",x*P((i-1)*2.2,11.-j*3.4-absf(i-1)*1.2,.7),Vector3.ONE*1.1,"Pearl")
	cord(c("#5A3440","Velvet"),smooth([P(0,0,-2.6),P(0,1.6,0),P(0,2.6,3.)]),[.5,1.1,.9])
func wear_bee_wings()->void:
	for k in [-1.,1.]:
		for j in 2:
			var x:=X(P(k*1.,.8,0),P(-20,k*30,-k*(46+j*42)))
			petal(c("#DDF3FF","Glass"),x,6.-j*1.2,12.-j*3.,.1,.1)
			cord(c("#A9D3E8"),[x*P(0,.6,.2),x*P(0,9.6-j*3.,.3)],[.26,.2,.06])
	for j in 3:hoop(c("#FFD36B" if j%2==0 else "#5A3440","Fluff"),X(P(0,.4,(j-1)*1.9)),1.6,1.05)
func wear_hero_cape()->void:
	sheet_cape("#EE5F6E")
	hoop(c("#F6CF6B","Gold"),X(P(0,.6,5.4),P(80,0,0)),4.6,.5)
	star(c("#FFE58A","Gold"),X(P(0,1.6,-3.6),P(-82,0,180)),5.4)
func sheet_cape(hex:String)->void:
	var rows:=[]
	for i in 12:
		var row:=PackedVector3Array()
		var t:=i/11.
		for j in 19:
			var u:=j/9.-1.
			row.append(P(u*(5.+t*5.4),.9+1.1*sin(t*PI)-u*u*(2.4+t*2.2)-t*t*4.,5.4-t*18.)+P(0,sin(u*11.)*.45*t,0))
		rows.append(row)
	sheet(c(hex,"Satin"),rows,false)
	for i in 12:
		var row:PackedVector3Array=rows[i]
		row.reverse()
		for j in 19:row[j].y-=.12
		rows[i]=row
	sheet(c(hex,"Satin"),rows,false)
	for j in 15:blob("#FFFDF8",P((j/7.-1.)*10.2,-2.9-pow(j/7.-1.,2.)*4.6,-12.6),Vector3.ONE*1.9,"Fluff")
func wear_backpack()->void:
	pad(c("#7CC5B8","Candy"),"square",X(P(0,3.6,-.6),P(-78,0,0)),Vector2(9.,10.),4.4)
	pad(c("#FFE6A8","Satin"),"square",X(P(0,6.4,-2.),P(-82,0,0)),Vector2(6.4,4.8),2.)
	flat("heart","#F28BA6",X(P(0,7.8,-2.),P(-84,0,180)),Vector2(2.6,2.4),.8,"Shiny")
	for k in [-1.,1.]:cord(c("#7CC5B8","Satin"),smooth([P(k*3.4,4.4,4.),P(k*7.,.6,3.),P(k*7.6,-4.6,1.6)]),.7)
	for k in [-1.,1.]:blob("#FFD36B",P(k*4.9,3.6,-1.),P(2.6,4.,5.),"Candy")
	bunny_charm(P(5.2,3.,-6.2))
func bunny_charm(p:Vector3)->void:
	blob("#FFFDF8",p,Vector3.ONE*2.6,"Fluff")
	for k in [-1.,1.]:blob("#FFFDF8",p+P(k*.6,2.,0),P(.9,2.6,.8),"Fluff")
	for k in [-1.,1.]:blob("#5A3440",p+P(k*.5,.2,-1.2),P(.4,.5,.3),"Shiny")
func wear_picnic_blanket()->void:
	for i in 7:
		for j in 7:
			var u:=(i-3)/3.
			pad(c("#EE5F6E" if (i+j)%2 else "#FFFDF8","Satin"),"square",X(P(u*7.8,.7-u*u*4.2,(j-3)*1.9),P(-90,0,0))*X(V,P(0,u*52,0)),Vector2(2.75,2.05),.5)
	put(X(P(0,1.1,0)),func():
		lathe("#D9A468",[0,0,3.2,0,3.7,2.6,3.2,2.6,3.,.5,0,.5])
		for j in 12:cord(c("#B9824A"),[P(sin(j*.52)*3.2,.1,cos(j*.52)*3.2),P(sin(j*.52)*3.7,2.6,cos(j*.52)*3.7)],.18)
		cord(c("#D9A468"),smooth([P(-3.4,2.4,0),P(-2.6,6.,0),P(2.6,6.,0),P(3.4,2.4,0)]),.4)
		for j in 3:berry(X(P(sin(j*2.1)*1.5,4.6,cos(j*2.1)*1.5),P(20,j*90,0)),2.8))
func wear_rocket_pack()->void:
	for k in [-1.,1.]:
		put(X(P(k*2.7,3.,0),P(-84,0,0)),func():
			lathe("#FFFDF8",[0,-4.6,1.9,-4.6,2.4,-1.,2.2,3.,0,6.2],"Candy")
			lathe("#EE5F6E",[0,2.9,2.25,2.9,1.3,5.2,0,6.5],"Candy")
			hoop(c("#7CB8E8","Candy"),X(P(0,-1.,0),P(90,0,0)),2.4,.4)
			lathe("#F6CF6B",[0,-6.4,2.2,-6.4,1.4,-4.4,0,-4.4],"Gold")
			for j in 3:blob(["#FFE58A","#F9B27A","#F28C6A"][j],P(0,-6.6-j*1.3,0),P(2.6-j*.7,3.,2.6-j*.7),"Glow"))
	star(c("#FFE58A","Glow"),X(P(0,5.8,0),P(-84,0,180)),3.4)
	for k in [-1.,1.]:cord(c("#7CB8E8","Satin"),smooth([P(k*4.,2.6,3.),P(k*7.4,.0,2.4),P(k*7.6,-5.,1.6)]),.6)
func wear_balloon()->void:
	cord(c("#FFFDF8"),smooth([P(0,0,0),P(1.,8.,-1.),P(-.6,16.,-1.6),P(0,23.,-1.6)]),.16)
	flat("heart","#F28BA6",X(P(0,28.6,-1.6)),Vector2(13.,12.),6.,"Candy")
	blob("#FFFFFF",P(-3.2,31.4,1.),P(2.,2.8,.7),"Glow",P(0,0,-24))
	bow(c("#FFFDF8","Satin"),X(P(0,.8,.6),P(-40,0,0)),4.6)
func wear_lantern_staff()->void:
	cord(c("#A9754E"),smooth([P(4.,-2.,-3.),P(5.,8.,-4.),P(4.,15.,-4.),P(-.6,16.6,-3.),P(-2.,13.6,-2.4)]),.6)
	lathe_lantern(P(-2.,9.8,-2.4))
	cord(c("#F28BA6","Satin"),smooth([P(-7.,-3.,1.),P(0,1.2,0),P(7.,-3.,-1.)]),.7)
	for j in 3:leaf(c("#8CC56F"),X(P(4.8,4.+j*3.4,-3.8),P(0,j*110,-50)),2.8)
func lathe_lantern(p:Vector3)->void:
	put(X(p),func():
		blob("#FFE58A",V,P(4.8,5.2,4.8),"Glow")
		for j in 6:cord(c("#F6CF6B","Gold"),[P(sin(j*1.05)*.8,2.7,cos(j*1.05)*.8),P(sin(j*1.05)*2.55,0,cos(j*1.05)*2.55),P(sin(j*1.05)*.8,-2.7,cos(j*1.05)*.8)],.22)
		blob("#F6CF6B",P(0,2.8,0),P(2.6,1.,2.6),"Gold")
		blob("#F6CF6B",P(0,-2.8,0),P(2.6,1.,2.6),"Gold"))
func wear_dragon_spikes()->void:
	for j in 5:
		var h:=5.4-absf(j-1.6)*1.1
		put(X(P(0,.2-j*j*.10,5.-j*3.),P(-14,0,0)),func():
			lathe("#8ED8C4",[0,-.8,1.9,-.8,1.7,.6,.9,h*.6,0,h],"Candy")
			hoop(c("#FFE58A","Gold"),X(P(0,.1,0),P(90,0,0)),1.8,.28))
	for k in [-1.,1.]:cord(c("#8ED8C4","Satin"),smooth([P(0,.6,3.),P(k*6.,-1.4,2.4),P(k*7.6,-6.,1.6)]),.6)
