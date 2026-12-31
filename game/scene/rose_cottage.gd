extends "res://scene/cottage_trim.gd"
## Building-scale carpentry. Coordinates for the roof run along the ridge (X)
## and from the back eave to the front eave (Z). Sections meet at room lines.
const BERRY=Color("#af3f60")
const JAM=Color("#802f50")
const TILE=Color("#d45570")
const CORAL=Color("#ee8190")
const IVORY=Color("#fff0cf")
const BUTTER=Color("#ffce74")
const OAK=Color("#9c5442")
const WALNUT=Color("#603548")
const DUCK=Color("#397c79")
const GLASS=Color("#6cbaba")
const HONEY=Color("#ffb953")
const BRASS=Color("#cf7a39")
const THYME=Color("#337764")
const SLATE=Color("#405479")

func block_at(p:Vector3,size:Vector3,color:Color,rotation:=Vector3.ZERO):
	batch.add(C._primitive("flat"),p,size,color,rotation)

func beam(a:Vector3,b:Vector3,thickness:float,color:Color):
	var axis=(b-a).normalized()
	var rot=Vector3(-asin(axis.y),atan2(axis.x,axis.z),0)
	block_at((a+b)*.5,Vector3(thickness,thickness,a.distance_to(b)+.025),color,rot)

func frustum(y:float,h:float,r:float,top:float,color:Color,segments:=16):
	var mesh=CylinderMesh.new()
	mesh.radial_segments=segments
	mesh.top_radius=top
	mesh.bottom_radius=r
	mesh.height=h
	mesh.rings=0
	batch.add(mesh,Vector3(0,y,0),Vector3.ONE,color,Vector3(0,PI/segments,0))

func cap(x:float,y:float,z:float,r:float):
	bead(x,y,z,r,r,r,BRASS)
	bead(x,y+r*.36,z,r*.84,r*.72,r*.84,HONEY)
	box(x,y+r*.82,z,.045,r,.045,BRASS)

func window_arch(x:float,y:float,z:float,r:float):
	for i in 3:
		var size=r*(1.-i*.14)
		var shade=[WALNUT,IVORY,Color("#ed954e")][i]
		bead(x,y,z+.041*i,2*size,2*size,.124,shade)
		block_at(Vector3(x,y-r*.46,z+.041*i),Vector3(2*size,r*.94,.116),shade)
	for i in [-1,0,1]:
		var length=r*(1.64 if i==0 else 1.49)
		box(x+i*r*.39,y-r*.93+length*.5,z+.176,.046,length,.05,IVORY)
	box(x,y-.115*r,z+.184,1.63*r,.056,.056,IVORY)
	box(x,y-.94*r,z+.11,2.35*r,.11,.33,IVORY)

func heart(x:float,y:float,z:float,r:float,color:Color):
	for side in [-1,1]:
		bead(x+side*.29*r,y,z,r,1.56*r,r*.33,color,-side*.61)

func rose(x:float,y:float,z:float,r:float,col:Color):
	for i in 5:
		var t=i*TAU/5
		bead(x+cos(t)*r*.51,y+sin(t)*r*.51,z,1.1*r,1.1*r,.76*r,col)
	bead(x,y,z+.41*r,r*1.32,r*1.32,.62*r,col.lightened(.24))
	bead(x,y,z+.68*r,r*.72,r*.72,.36*r,col.darkened(.18))

func vines(x:float,y:float,z:float,count:int,seed:int):
	for i in count:
		var t=1.61*i+seed
		var px=x+.13*sin(t)
		bead(px,y+.235*i,z,.34,.39,.35,THYME if i%2 else SAGE)
		bead(px+.19*cos(t),y+.235*i,z+.095,.25,.44,.17,LEAF,.97*cos(t))
		if i%3!=1:rose(px,y+.235*i,z+.22,.142+.046*cos(t),[TILE,PETAL,IVORY][(seed+i)%3])

func roof_slice(width:float,start:float,end:float,ridge:float,rise:float,left:bool,right:bool,front:bool,back:bool):
	var a=-width*.5-(.39 if left else 0.)
	var b=width*.5+(.39 if right else 0.)
	var w=b-a
	var x=(a+b)*.5
	var slope=rise/(ridge+.38)
	var peak=3.08+rise
	for side in [-1,1]:
		var near=maxf(0.,(start-ridge) if side==1 else (ridge-end))
		var far=minf(ridge+.38,(end-ridge) if side==1 else (ridge-start))
		if far<=near+.0001:continue
		var center=(near+far)*.5
		var angle=atan(slope)*side
		var length=(far-near)/cos(angle)
		block_at(Vector3(x,peak-slope*center,ridge+side*center),Vector3(w,.216,length),JAM,Vector3(angle,0,0))
		# Staggered rows of rounded tile ends. Clip each course to this bay.
		var rows=ceili((ridge+.38)/.435)
		var depth=(ridge+.38)/rows
		for j in rows:
			var lo=maxf(near,j*depth)
			var hi=minf(far,(j+1)*depth)
			if hi-lo<.002:continue
			var mid=(hi+lo)*.5
			var shade=TILE.lerp(BERRY,.17+.19*cos(j*1.6))
			if trim!=Color("#F2ADBA"):shade=shade.lerp(trim,.63)
			block_at(Vector3(x,peak-slope*mid+.146,ridge+side*mid),Vector3(w,.112,(hi-lo)/cos(angle)),shade,Vector3(angle,0,0))
			for i in ceili(w/.55)+1:
				var px=a+.55*(i+(.5 if j%2 else 0.))
				if px>=b-.056:continue
				var tone=shade.lerp(CORAL,.21+.13*sin(i*9+j*7))
				batch.add(C._primitive("seed"),Vector3(px,peak-slope*mid+.169,ridge+side*mid),Vector3(.591,.16,(hi-lo)*1.34/cos(angle)),tone,Vector3(angle,0,0))
		for s in [-1,1]:
			if not (left if s<0 else right):continue
			var edge=a if s<0 else b
			block_at(Vector3(edge,peak-slope*center+.057,ridge+side*center),Vector3(.176,.378,length+.062),IVORY,Vector3(angle,0,0))
		if (side==1 and front) or (side==-1 and back):
			var eave=ridge+side*far
			block_at(Vector3(x,3.04,eave),Vector3(w,.22,.19),IVORY)
			for i in ceili(w/.36):
				bead(a+(i+.5)*w/ceili(w/.36),2.955,eave,.387,.34,.162,IVORY)
	# Vertical attic ends follow the same roof pitch even for deep rooms.
	for s in [-1,1]:
		if not (left if s<0 else right):continue
		var px=s*(width*.5-.064)
		var strips=ceili((end-start)/.18)
		for i in strips:
			var z=start+(i+.5)*(end-start)/strips
			var h=peak-slope*absf(z-ridge)-2.99
			block_at(Vector3(px,2.99+h*.5,z),Vector3(.162,h,(end-start)/strips+.002),IVORY if i%2 else Color("#f7dbb8"))
		if start<=ridge and ridge<=end:
			block_at(Vector3(px,3.03,ridge),Vector3(.32,.24,end-start),OAK)
	if start<=ridge and ridge<end:
		block_at(Vector3(x,peak+.132,ridge),Vector3(w,.321,.366),BERRY)
		for i in ceili(w/.51):bead(a+(i+.5)*w/ceili(w/.51),peak+.25,ridge,.555,.3,.41,CORAL)

# Front-facing attic with carved bargeboards and a rose window.
func gable(span:float,h:float,depth:float,grand:bool):
	var slope=h/span
	var mesh=PrismMesh.new()
	mesh.size=Vector3(2*span,h,depth)
	batch.add(mesh,Vector3(0,h*.5,-depth*.5),Vector3.ONE,IVORY,Vector3.ZERO)
	for s in [-1,1]:
		var theta=-s*atan(slope)
		var length=sqrt(span*span+h*h)+.52
		var cx=span*.5*s
		var y=h*.5+.035
		var z=-depth*.5+.066
		block_at(Vector3(cx,y,z),Vector3(length,.19,depth+.38),BERRY,Vector3(0,0,theta))
		var count=ceili(length/.33)
		for i in count:
			var t=(i+.5)/count-.5
			block_at(Vector3(cx+s*t*length*cos(theta),y+.118-t*length*absf(sin(theta)),z),Vector3(length/count+.018,.087,depth+.395),TILE if i%2 else CORAL,Vector3(0,0,theta))
		for k in 2:
			block_at(Vector3(cx,y-.14*k,.298),Vector3(length,.162,.173),IVORY if k==0 else OAK,Vector3(0,0,theta))
		for i in count:
			var t=(i+.5)/count
			bead(span*t*s,h*(1.-t)-.221,.286,.266,.266,.126,IVORY)
		block_at(Vector3(span*s*.92,.021,-depth*.5),Vector3(.165,.29,depth+.15),OAK)
	box(0,.008,.035,span*2,.192,.16,OAK)
	if grand:
		for i in range(-4,5):
			var x=i*span*.165
			var height=h-absf(x)*slope-.28
			if height>.1:box(x,height*.5,.03,.088,height,.114,Color("#de9979"))
		for i in 4:
			var radius=[1.88,1.71,1.55,1.36][i]
			bead(0,1.246,.125+.067*i,radius,radius,.16,[OAK,IVORY,BERRY,DUCK][i])
		for j in 8:
			var t=j*TAU/8
			bead(.437*sin(t),1.246+.437*cos(t),.434,.253,.449,.06,BUTTER,-t)
		heart(0,1.247,.51,.293,PETAL)
		for s in [-1,1]:vines(s*1.59,.01,.206,4,2)
	else:
		window_arch(0,.39,.16,.472)
	cap(0,h+.251,.24,.249)

func chimney():
	for i in 9:
		box(0,.15+i*.294,0,1.02,.28,.86,Color("#bf6653") if i%2 else Color("#cd7658"))
		for j in 2:box((j-.64+(i%2)*.31)*.51,.15+i*.294,.436,.028,.28,.013,Color("#ffc8a7"))
	for j in 2:
		box(0,2.69+j*.18,0,1.21,.18,1.04,[IVORY,OAK][j])
		box((j-.5)*.54,3.17,0,.397,.482,.428,BRASS)
		box((j-.5)*.54,3.41,0,.482,.142,.52,BERRY)

func turret():
	frustum(2.144,4.29,1.56,1.56,Color("#ffdda9"),12)
	for i in 12:
		var a=i*TAU/12
		var dir=Vector3(sin(a),0,cos(a))
		var rot=Vector3(0,a,0)
		block_at(dir*1.526+Vector3.UP*2.25,Vector3(.655,2.43,.118),WALNUT,rot)
		block_at(dir*1.60+Vector3.UP*2.25,Vector3(.521,2.29,.076),HONEY,rot)
		for y in [1.85,2.76]:block_at(dir*1.65+Vector3.UP*y,Vector3(.68,.069,.056),IVORY,rot)
		block_at(dir*1.65+Vector3.UP*2.25,Vector3(.051,2.32,.068),IVORY,rot)
		bead(dir.x*1.61,3.885,dir.z*1.61,.224,.224,.224,ROSE)
	for y in [.21,.925,3.56,4.13]:
		frustum(y,.164,1.73,1.694,IVORY,12)
		frustum(y-.105,.068,1.675,1.684,OAK,12)
	for j in 11:
		var r=1.98*pow(1.-j/11.,1.48)
		var top=1.98*pow(1.-(j+1)/11.,1.48)
		frustum(4.42+j*.361,.431,r+.11,top,[SLATE,Color("#586998"),Color("#697aab")][j%3])
		if j==0:
			for i in 32:bead(2.*sin(i*TAU/32),4.217,2.*cos(i*TAU/32),.401,.375,.401,IVORY)
	cap(0,8.37,0,.424)
	for i in 5:
		var t=TAU*i/5
		bead(.154*sin(t),9.06+.154*cos(t),0,.21,.58,.154,HONEY,-t)
	for i in 20:
		var a=i*TAU/20
		bead(1.59*sin(a),.45,1.59*cos(a),.707,.86,.681,THYME if i%2 else LEAF)
		rose(1.812*sin(a),.704,1.812*cos(a),.216,PETAL if i%2 else CORAL)

func entrance():
	for side in [-1,1]:
		for i in 12:
			block_at(Vector3(side*2.069,.146+i*.242,.065),Vector3(2.747,.227,.041),Color("#ffe8ca"))
		box(side*3.28,1.531,.081,.165,3.052,.14,IVORY)
	# Two open sage doors flank a clear passage under the transom.
	for side in [-1,1]:
		var x=side*1.16
		block_at(Vector3(x,1.09,.18),Vector3(.807,2.17,.142),DUCK,Vector3(0,side*.23,0))
		for j in 2:
			block_at(Vector3(x, .568+j*.995,.267),Vector3(.616,.819,.078),GLASS,Vector3(0,side*.23,0))
		bead(x+side*.216,1.01,.271,.125,.125,.131,BUTTER)
		box(side*.696,1.155,.157,.157,2.31,.193,IVORY)
		box(side*2.32,1.53,.11,.213,3.04,.206,OAK)
		box(side*2.32,1.54,.198,.127,3.02,.116,IVORY)
		vines(side*2.246,.13,.354,12,3 if side>0 else 6)
		var lx=side*1.77
		box(lx,2.35,.271,.07,.075,.566,OAK)
		box(lx,2.061,.483,.255,.418,.246,BUTTER)
		for y in [1.836,2.292]:box(lx,y,.483,.332,.105,.341,WALNUT)
		for k in [-1,1]:box(lx+k*.114,2.065,.62,.027,.383,.035,OAK)
	bead(0,2.35,.127,1.48,1.05,.153,OAK)
	bead(0,2.35,.211,1.21,.865,.11,BUTTER)
	for i in range(-2,3):
		var a=i*.57
		beam(Vector3(0,2.228,.282),Vector3(.625*sin(a),2.35+.47*cos(a),.282),.055,IVORY)
	box(0,2.243,.27,1.571,.135,.227,IVORY)
	heart(0,2.549,.325,.178,TILE)
	for i in 12:
		var x=(i-5.5)*.362
		bead(x,2.976,.31,.38,.31,.35,IVORY if i%2 else CORAL)

func veranda(width:float,depth:float):
	for s in [-1,1]:
		var x=(width*.5-.26)*s
		box(x,1.52,0,.282,3.04,.275,IVORY)
		for y in [.31,2.76]:box(x,y,0,.402,.22,.41,ROSE)
		beam(Vector3(x,2,0),Vector3(x-.941*s,2.967,0),.149,OAK)
		vines(x,.115,.17,9,3)
	box(0,2.954,0,width,.193,.274,IVORY)
	for i in 17:
		var x=width*(i-8)/17
		var y=2.601+.232*cos(i*PI/4.)
		if i<16:beam(Vector3(x,y,.115),Vector3(x+width/17,2.601+.232*cos((i+1)*PI/4.),.115),.037,OAK)
		bead(x,y-.076,.149,.137,.183,.137,HONEY if i%2 else PETAL)
	for i in 3:
		block_at(Vector3(0,-.012-i*.041,.245+i*.311),Vector3(2.6+.24*i,.089,.349),IVORY if i%2 else Color("#cf896d"))

func tree(x:float,z:float,k:int):
	beam(Vector3(x,-.12,z),Vector3(x,2.56,z),.423,OAK)
	for i in 6:
		var t=i*TAU/6+k
		var a=Vector3(x+.892*sin(t),2.765+.243*cos(i*4),z+.81*cos(t))
		beam(Vector3(x,1.24,z),a,.221,OAK)
		bead(a.x,a.y,a.z,1.88,1.841,1.794,[CORAL,PETAL,Color("#ed9cb1")][i%3])
		rose(a.x+.67*sin(t),a.y-.378,a.z+.68*cos(t),.224,IVORY)
		bead(a.x+.48*sin(t),a.y-.87,a.z+.49*cos(t),.303,.345,.303,BERRY)
	bead(x,3.628,z,2.25,1.865,2.24,PETAL)
	for i in 7:bead(x+.576*sin(i),.194,z+.62*cos(i),1.12,.847,.981,THYME if i%2 else SAGE)

func ceiling(w:float,d:float):
	block_at(Vector3(0,3.087,0),Vector3(w,.084,d),IVORY)
	for j in 5:
		block_at(Vector3(0,3.01,d*(j-2)*.215),Vector3(w,.128,.148),OAK)
	for s in [-1,1]:
		block_at(Vector3((w*.5-.165)*s,2.928,0),Vector3(.178,.143,d),OAK)
		block_at(Vector3((w*.5-.164)*s,2.841,0),Vector3(.208,.054,d),IVORY)
	box(0,2.876,0,.067,.314,.067,BRASS)
	for i in 8:
		var t=i*TAU/8
		bead(.267*cos(t),2.611,.267*sin(t),.336,.337,.336,IVORY if i%2 else PETAL)
	bead(0,2.517,0,.468,.353,.468,BUTTER)
	bead(0,2.317,0,.114,.134,.114,BRASS)
