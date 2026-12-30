extends Node3D
const Trim=preload("res://scene/cottage_trim.gd")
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
	var plinth=Trim.new(Color(COLORS[int(r.back)%10]))
	for band in 3:
		var extra=.173-band*.058
		plinth.box(0,-.24+band*.102,0,2*half_x+extra,.125,2*half_z+extra,[Color("#A05A61"),Color("#F1AE78"),Color("#FFF1D6")][band])
	plinth.skirt(half_x,half_z)
	plinth.finish(self)
	var f=int(r.floor)
	var tint=Color(COLORS[f%12]).lerp(Color("#ECC194"),.63) if f<12 else Color(COLORS[f%12])
	if garden:tint=Color("#8EB976").lerp(tint,.12)
	block(self,Vector3(0,0,0),Vector3(2*half_x+.06,.082,2*half_z+.06),tint.darkened(.2))
	for j in 10:
		for i in (1 if f<12 else 12):
			var width=2*half_x if f<12 else half_x/6
			var tile=tint.lerp(Color("#fff4dc"),(.54 if f>=12 else .18) if (i+j)%2 else .03)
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
		var details=Trim.new(Color(COLORS[design%10]))
		var paper=Color(COLORS[design%10]).lerp(Color("#fff7e9"),.5)
		var cream=Color("#FFF0D9")
		var height=.63 if outside else 3.05
		for sign_x in [-1,1]:
			var gap=.68 if link>=0 else 0.0
			var span=width*.5-gap
			var cx=(gap+span*.5)*sign_x
			block(wall,Vector3(cx,height*.5,0),Vector3(span,height,.115),paper)
			details.wall_panel(cx,span,height,outside,design)
			if design>=10 and not outside:
				for i in 9:
					var x=cx+((i+.5)/9-.5)*span
					details.box(x,1.92,.059,.061,1.84,.005,paper.lightened(.21))
			if design>=20 and not outside:
				for i in 6:details.box(cx,1.14+i*.31,.06,span,.028,.005,paper.lightened(.19))
		if link>=0:
			details.door()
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
			details.window(x,Color(COLORS[int(r.window)]),int(r.window)%3)
			details.keepsake(r.kind,1.411)
		if garden and side in [0,3]:details.orchard(width,side)
		if outside and side in [0,3] and link<0:details.pergola(width)
		if side==3 and not outside:details.garland(width)
		details.finish(wall)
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
