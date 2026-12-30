extends Node3D
const House=preload("res://core/cottage.gd")
const COLORS=["#F2ADBA","#9CB89F","#B3BEDF","#E4BB85","#C5A8CC","#ACCBD1","#B9907D","#E6D5B6","#DB9985","#889CAD","#A7B87D","#D8C0BD"]
var materials={}
var doors={}
var fronts:Array[Node3D]=[]
var roof:Node3D

func block(parent:Node3D,p:Vector3,s:Vector3,color:Color)->MeshInstance3D:
	var node=MeshInstance3D.new()
	var box=BoxMesh.new()
	box.size=s
	node.mesh=box
	if not materials.has(color):
		var mat=StandardMaterial3D.new()
		mat.albedo_color=color
		mat.roughness=.81
		materials[color]=mat
	node.material_override=materials[color]
	node.position=p
	parent.add_child(node)
	return node

func cutaway(open:bool):
	for front in fronts:front.visible=not open
	if roof:roof.visible=not open

func build(h:Dictionary,open:=true):
	var r:Dictionary=h.rooms[int(h.active)]
	var garden:bool=r.kind=="Garden"
	var outside:bool=garden or r.kind=="Porch"
	var margin=House.margin(h,h.active)
	var half_x=3.4+margin
	var half_z=2.48+margin
	var f=int(r.floor)
	var tint=Color(COLORS[f%12])
	if garden:tint=tint.lerp(Color("#99BA7B"),.7)
	block(self,Vector3(0,0,0),Vector3(2*half_x+.06,.082,2*half_z+.06),tint.darkened(.2))
	for j in 10:
		for i in (1 if f<12 else 12):
			var width=2*half_x if f<12 else half_x/6
			var tile=tint.lightened(.12 if (i+j)%2 else .03)
			block(self,Vector3(-half_x+width*(i+.5),.041,-half_z+half_z*.2*(j+.5)),Vector3(width-.008,.008,half_z*.2-.006),tile)
	for side in 4:
		var wall=Node3D.new()
		add_child(wall)
		if side in [1,2]:fronts.append(wall)
		wall.rotation.y=-side*PI/2
		wall.position=wall.transform.basis*Vector3(0,0,-half_z-.06 if side%2==0 else -half_x-.06)
		var width=2*half_x+.1 if side%2==0 else 2*half_z+.04
		var link=House.neighbor(h,h.active,side)
		var design=int(r.back if side%2==0 else r.left)
		var paper=Color(COLORS[design%10]).lightened(.38)
		var cream=Color("#FFF0D9")
		var height=.63 if outside else 3.05
		for sign_x in [-1,1]:
			var gap=.68 if link>=0 else 0.0
			var span=width*.5-gap
			var cx=(gap+span*.5)*sign_x
			block(wall,Vector3(cx,height*.5,0),Vector3(span,height,.115),paper)
			block(wall,Vector3(cx,.135,.066),Vector3(span,.19,.055),cream)
			block(wall,Vector3(cx,height-.045,.065),Vector3(span,.09,.08),cream)
			if design>=10 or outside:
				for i in 8:
					var x=cx+((i+.5)/8-.5)*span
					block(wall,Vector3(x,height*.5,.062),Vector3(.058,height-.15,.012),paper.darkened(.09))
			if design>=20 and not outside:
				for i in 5:
					block(wall,Vector3(cx,1.2+i*.32,.064),Vector3(span,.037,.014),cream)
		if link>=0:
			doors[wall]=link
			var paint=Color(COLORS[int(r.door)])
			var profile=int(r.door)%3
			if profile==1:
				for x in [-.63,.63]:block(wall,Vector3(x,2.12,.1),Vector3(.34,.13,.25),paint).rotation.z=signf(x)*PI*.25
			elif profile==2:
				for x in [-.69,.69]:
					for y in [.18,2.12]:block(wall,Vector3(x,y,.07),Vector3(.24,.18,.27),cream)
			for x in [-.69,.69]:block(wall,Vector3(x,1.14,.07),Vector3(.13,2.28,.23),paint)
			block(wall,Vector3(0,2.3,.07),Vector3(1.55,.16,.25),paint)
			if not outside:block(wall,Vector3(0,2.7,0),Vector3(1.36,.69,.11),paper)
			var label=Label3D.new()
			label.text=h.rooms[link].kind
			label.position=Vector3(0,2.32,.21)
			label.pixel_size=.005
			label.font_size=24
			wall.add_child(label)
		if side==0 and not outside:
			var x=-1.67
			var frame=Color(COLORS[int(r.window)])
			block(wall,Vector3(x,1.97,.1),Vector3(1.38,1.25,.08),frame)
			for a in [-1,1]:
				for b in [-1,1]:
					block(wall,Vector3(x+.322*a,1.97+.29*b,.145),Vector3(.58,.52,.025),Color("#D5ECF3"))
			for bar in int(r.window)%3:
				block(wall,Vector3(x+(bar*2-1)*.32,1.97,.17),Vector3(.045,1.17,.035),frame)
			block(wall,Vector3(x,1.33,.15),Vector3(1.53,.08,.3),cream)
	if not garden:
		roof=Node3D.new()
		add_child(roof)
		for sign_z in [-1,1]:
			var pitch=.19+int(r.roof)*.037
			var run=half_z+.28
			var slab=block(roof,Vector3(0,3.1+run*.5*tan(pitch),run*.5*sign_z),Vector3(half_x*2+.46,.17,(run+.08)/cos(pitch)),Color(COLORS[int(r.roof)]))
			slab.rotation.x=pitch*sign_z
	cutaway(open)

func destination(origin:Vector3,direction:Vector3)->int:
	var nearest=INF
	var result=-1
	for frame in doors:
		if not frame.visible:continue
		var inv:Transform3D=frame.global_transform.affine_inverse()
		var point=Plane(Vector3.BACK,.08).intersects_ray(inv*origin,inv.basis*direction)
		if point==null or absf(point.x)>.68 or point.y<.04 or point.y>2.48:continue
		var distance=origin.distance_to(frame.global_transform*point)
		if distance<nearest:
			result=doors[frame]
			nearest=distance
	return result
