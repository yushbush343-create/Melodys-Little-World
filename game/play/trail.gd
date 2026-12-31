extends Node3D
## Little things that pop up behind a walking pet, each with its own dance.
const Shop := preload("res://play/shop_data.gd")
const LIFE := 2.4
var calm:=false
var _bits:Array=[] # [node, age, side]
var _style:=""
var _was:=Vector3.INF
var _next:=0

func _init(id:String,calm_:bool)->void:
	calm=calm_
	_style=Shop.TRAILS[id][1]
	var scene:PackedScene=load("res://assets/play/trail_%s.scn"%id)
	for i in 6 if calm else 12:
		var n:Node3D=scene.instantiate()
		n.hide()
		add_child(n)
		_bits.append([n,LIFE,1.])

func step(dt:float,at:Vector3,size:float,shown:=true)->void:
	if _was==Vector3.INF or _was.distance_to(at)>1.5:_was=at
	var way:=at-_was
	way.y=0.
	if shown and way.length()>(.30 if calm else .15)*size:
		var bit:Array=_bits[_next]
		_next=(_next+1)%_bits.size()
		var side:=1. if _next%2 else -1.
		var across:=way.normalized().cross(Vector3.UP)
		bit[0].position=_was+across*side*.06*size
		bit[0].set_meta("home",bit[0].position)
		bit[0].show()
		bit[1]=0.
		bit[2]=side
		_was=at
	for bit in _bits:
		if bit[1]>=LIFE:continue
		bit[1]+=dt
		var n:Node3D=bit[0]
		if bit[1]>=LIFE:
			n.hide()
			continue
		var t:float=bit[1]
		var f:=t/LIFE
		var home:Vector3=n.get_meta("home")
		# A springy arrival and a soft goodbye.
		var grow:=(1.-exp(-7.*t)*cos(11.*t)) if not calm else minf(1.,t*4.)
		var s:=maxf(.01,grow*smoothstep(1.,.72,f))*size
		var off:=Vector3.ZERO
		var turn:=Vector3(0,bit[2]*.5,0)
		if not calm:
			match _style:
				"hop":
					var j:=fmod(t,.55)/.55
					off=Vector3(0,.13*4.*j*(1.-j)*exp(-t*.9),0)
					turn=Vector3(0,t*2.2*bit[2],sin(t*9.)*.18*(1.-f))
				"fall":
					off=Vector3(sin(t*3.4+bit[2])*.05,.26*(1.-f)*(1.-f),cos(t*2.7)*.03)
					turn=Vector3(sin(t*3.)*.7,t*1.4,cos(t*2.6)*.6)
				"grow":turn=Vector3(0,bit[2]*.6+sin(t*1.6)*.25,sin(t*4.2)*.12)
				"float":
					off=Vector3(sin(t*2.6+bit[2])*.04,.05+.24*f,0)
					turn=Vector3(0,sin(t*2.)*.8,sin(t*3.1)*.16)
				"flutter":
					off=Vector3(sin(t*3.1)*.13*bit[2],.12+.06*sin(t*7.)+.10*f,cos(t*2.3)*.10)
					turn=Vector3(0,t*1.9*bit[2],sin(t*8.)*.25)
		n.transform=Transform3D(Basis.from_euler(turn).scaled(Vector3.ONE*s),home+off*size)
