extends Node3D
## The moving part of the furniture: running water, flames, screens, a fish
## tank, a turning record. Each live piece rides on its furniture's transform
## and is never part of the saved furniture itself.
const Things := preload("res://play/things.gd")
const More := preload("res://scene/cottage_more.gd")
const Catalog := preload("res://scene/catalog.gd")
const Props := preload("res://scene/atelier_props.gd")
const WET := ["sink","tub","fountain","pond","shower","toilet","basin"]
const KINDS := WET+["tv","arcade","aquarium","fireplace","gramophone","washer"]
# Running until somebody turns them off.
const EAGER := ["fountain","pond","aquarium","fireplace"]
const CHANNELS := ["A film about a bunny on a hill","A film about fish","Hearts. Only hearts","Static. Very relaxing"]
const TUNE := [0,4,7,12,11,7,4,7,2,5,9,14,12,9,5,9,4,7,11,16,14,11,7,11,5,9,12,17,16,12,7,-1]

const WATER := """shader_type spatial;
render_mode cull_disabled,shadows_disabled;
uniform vec4 tint:source_color=vec4(.52,.83,.92,.82);
uniform float pace=1.;
uniform float swirl=0.;
uniform float busy=.25;
void fragment(){
	vec2 p=(UV-.5)*2.;
	float r=length(p);
	if(r>1.)discard;
	float a=atan(p.y,p.x)+swirl*(1.2-r)*5.;
	p=vec2(cos(a),sin(a))*r;
	float t=TIME*pace;
	float w=sin(p.x*9.+t*1.3+sin(p.y*7.-t))*sin(p.y*8.-t*1.1+sin(p.x*6.+t*.7));
	float ring=smoothstep(.75,1.,sin(r*22.-t*7.))*busy*(1.-r);
	float foam=smoothstep(.90,.99,r+.035*sin(a*9.+t*2.))*.55+swirl*smoothstep(.6,1.,sin(a*3.+r*9.-t*9.))*.5;
	float light=clamp(smoothstep(.45,.80,w)*.45+ring+foam,0.,1.);
	ALBEDO=mix(tint.rgb,vec3(1.),light);
	ALPHA=mix(tint.a,.96,light);
	ROUGHNESS=.12;SPECULAR=.6;
}"""
const STREAM := """shader_type spatial;
render_mode cull_disabled,shadows_disabled;
uniform vec4 tint:source_color=vec4(.66,.89,.97,.72);
uniform float pace=1.;
void vertex(){
	float k=1.-UV.y;
	VERTEX.xz*=1.+.22*sin(UV.y*26.-TIME*pace*17.)*(.3+UV.y);
}
void fragment(){
	float s=smoothstep(.35,.9,sin(UV.x*25.+sin(UV.y*9.-TIME*pace*11.)*1.4)*.5+.5);
	ALBEDO=mix(tint.rgb,vec3(1.),s*.75);
	ALPHA=mix(tint.a*.75,.92,s);
	ROUGHNESS=.1;
}"""
const FLAME := """shader_type spatial;
render_mode unshaded,cull_disabled,shadows_disabled;
uniform float pace=1.;
uniform float seed=0.;
void fragment(){
	float y=1.-UV.y;
	float t=TIME*pace*3.+seed*7.;
	float x=(UV.x-.5)*2.+(sin(y*5.-t*2.1)+.6*sin(y*9.-t*3.3+seed))*.16*y;
	float wide=(1.-y)*(.45+.75*sqrt(max(y,0.)))*1.15;
	float k=wide-abs(x);
	if(k<0.)discard;
	vec3 c=mix(vec3(1.,.42,.28),vec3(1.,.72,.28),smoothstep(.05,.30,k));
	c=mix(c,vec3(1.,.95,.72),smoothstep(.30,.62,k)*(1.-y*.6));
	ALBEDO=c;
	ALPHA=smoothstep(0.,.06,k);
}"""
# Little films, all drawn by hand in the shader: meadow, sea, hearts, snow, game, laundry.
const FILM := """shader_type spatial;
render_mode unshaded,shadows_disabled;
uniform int show=0;
uniform float pace=1.;
float disc(vec2 p,vec2 c,float r){return smoothstep(r,r-.015,length(p-c));}
float heart(vec2 p,float s){p/=s;p.y-=sqrt(abs(p.x))*.55;return smoothstep(1.,.93,length(p));}
float noise(vec2 p){return fract(sin(dot(p,vec2(12.98,78.23)))*43758.5);}
void fragment(){
	float t=TIME*pace;
	vec2 p=vec2(UV.x*1.7,1.-UV.y);
	vec3 c;
	if(show==4)p=floor(p*34.)/34.;
	if(show==0){
		c=mix(vec3(1.,.90,.80),vec3(.66,.86,.97),p.y);
		c=mix(c,vec3(1.,.86,.48),disc(p,vec2(1.38,.80),.11));
		for(int i=0;i<3;i++){vec2 q=vec2(mod(float(i)*.7+t*.05,2.1)-.2,.72+.08*float(i));c=mix(c,vec3(1.),max(disc(p,q,.07),max(disc(p,q+vec2(.08,.01),.055),disc(p,q-vec2(.07,.01),.05))));}
		c=mix(c,vec3(.72,.88,.66),step(p.y,.36+.07*sin(p.x*4.+t*.3)));
		c=mix(c,vec3(.55,.80,.56),step(p.y,.24+.05*sin(p.x*6.-t*.6)));
		vec2 b=vec2(.85+.35*sin(t*.5),.30+abs(sin(t*4.))*.13);
		float bunny=max(disc(p,b,.10),max(disc(p,b+vec2(.02,.12),.075),max(smoothstep(1.,.9,length((p-b-vec2(-.02,.23))/vec2(.026,.085))),smoothstep(1.,.9,length((p-b-vec2(.06,.23))/vec2(.026,.085))))));
		c=mix(c,vec3(1.,.97,.98),bunny);
		c=mix(c,vec3(.28,.16,.22),max(disc(p,b+vec2(0.,.13),.013),disc(p,b+vec2(.05,.13),.013)));
		c=mix(c,vec3(.97,.62,.70),max(disc(p,b+vec2(-.02,.105),.013),disc(p,b+vec2(.07,.105),.013)));
	}else if(show==1){
		c=mix(vec3(.30,.55,.78),vec3(.60,.88,.94),p.y+.06*sin(p.x*5.+t));
		c=mix(c,vec3(.98,.88,.68),step(p.y,.12+.02*sin(p.x*9.)));
		for(int i=0;i<4;i++){
			float f=float(i);float way=mod(f,2.)<.5?1.:-1.;
			vec2 q=vec2(mod(f*.6+way*t*(.12+.03*f),2.1)-.2,.28+.18*f+.03*sin(t*2.+f));
			vec2 d=(p-q)*vec2(way,1.);
			float body=max(smoothstep(1.,.92,length(d/vec2(.11,.065))),step(abs(d.y),(-d.x-.07)*.8)*step(-.17,d.x));
			c=mix(c,mix(vec3(1.,.62,.45),vec3(.98,.80,.42),mod(f,3.)*.5),body);
			c=mix(c,vec3(.2,.1,.2),disc(d,vec2(.06,.012),.012));
		}
		for(int i=0;i<6;i++){float f=float(i);c=mix(c,vec3(.92,.98,1.),.7*disc(p,vec2(.2+f*.26+.02*sin(t*3.+f),fract(f*.37+t*.16)),.018));}
	}else if(show==2){
		c=mix(vec3(.98,.80,.86),vec3(.86,.80,.98),.5+.5*sin(t*.5+p.x*2.));
		for(int i=0;i<9;i++){float f=float(i);vec2 q=p-vec2(fract(f*.618)*1.7,fract(f*.29+t*(.08+.02*mod(f,3.)))*1.3-.12);c=mix(c,mix(vec3(.95,.42,.55),vec3(1.,.97,.98),mod(f,2.)),heart(q,.055+.02*sin(t*2.+f)));}
	}else if(show==3){
		c=vec3(.75+.2*noise(floor(p*60.)+floor(t*10.)));c*=vec3(1.,.95,.98);
	}else if(show==4){
		c=mix(vec3(.24,.18,.42),vec3(.42,.28,.60),p.y);
		c=mix(c,vec3(1.,.93,.6),step(.985,noise(floor(p*34.)+floor(t*1.5)))*.7);
		float x=mod(p.x+t*.5,.8);
		c=mix(c,vec3(.56,.86,.66),step(p.y,.2));
		c=mix(c,vec3(.97,.62,.72),step(p.y,.36)*step(.55,x)*step(x,.68));
		vec2 b=vec2(.45,.27+max(0.,sin(mod(t*.5+.45,.8)/.8*6.28-1.1))*.30);
		c=mix(c,vec3(1.,.87,.45),max(disc(p,b,.075),disc(p,b+vec2(.05,.07),.05)));
		c=mix(c,vec3(1.),disc(p,vec2(mod(1.1-t*.5,.8)*2.,.62),.035));
	}else{
		vec2 q=(UV-.5)*2.;float r=length(q);if(r>1.)discard;
		float a=atan(q.y,q.x)+t*4.*(1.15-r*.5);
		c=mix(vec3(.72,.88,.96),vec3(1.),.35*sin(a*3.+r*6.));
		for(int i=0;i<5;i++){float f=float(i);vec2 h=vec2(cos(t*4.+f*1.26),sin(t*4.+f*1.26))*(.45+.12*sin(f*2.+t));c=mix(c,.55+.45*cos(vec3(0.,2.1,4.2)+f*1.4),smoothstep(.34,.28,length(q-h)));}
		c+=smoothstep(.10,.0,abs(q.x+q.y+.5))*.25;
	}
	ALBEDO=c;
}"""

var play:Node3D
var live:={} # furniture id -> {"node","kind","on", the parts that move}
var _code:={}
var _beat:=0
var _beat_in:=0.

func kind_of(row:Dictionary)->String:
	var kind:String=Catalog.get_def(row.catalog).get("kind","")
	return kind if kind in KINDS else ""

func is_on(id:String)->bool:
	var row:Dictionary=play.row_of(id)
	return false if row.is_empty() else play.world().on.get(play.key(id),kind_of(row) in EAGER)

func refresh()->void:
	var here:={}
	for row in play.rows():
		var kind:=kind_of(row)
		if kind.is_empty():continue
		here[row.id]=true
		# Rooms reuse ids: another piece under the same id starts afresh.
		if live.has(row.id) and live[row.id].home!=play.node_of(row.id).get_instance_id():
			live[row.id].node.queue_free()
			live.erase(row.id)
		if not live.has(row.id):
			_build(row,kind)
			if live.has(row.id):live[row.id].home=play.node_of(row.id).get_instance_id()
	for id in live.keys():
		if not here.has(id):
			live[id].node.queue_free()
			live.erase(id)
	for id in live:_show(id,is_on(id))
	_hush()

## Turns a piece on or off, or starts something that ends by itself.
func run(id:String)->void:
	if not live.has(id):return
	var w:Dictionary=live[id]
	match w.kind:
		"toilet":
			w.flush=3.4
			play.main.sound.water(.8)
			play.say("Whoosh! Off to the sea")
		"aquarium":
			w.fed=9.
			play.burst(w.node.global_transform*Vector3(0,.99,0),"crumb",16)
			play.say("Snack time. Everyone up to the top")
			play.earn(0,"feed")
		"washer":
			w.spin=0. if w.get("spin",0.)>0. else 12.
			_show(id,w.spin>0.)
			play.say("Round and round" if w.spin>0. else "Stopped. The socks are dizzy")
		_:
			var on:=not is_on(id)
			play.world().on[play.key(id)]=on
			play.store.dirty=true
			if on and w.kind=="tv":
				w.show=(int(w.get("show",-1))+1)%CHANNELS.size()
				w.film.set_shader_parameter("show",w.show)
			_show(id,on)
			play.say(_words(w,on))
	_hush()

func _words(w:Dictionary,on:bool)->String:
	if w.kind in WET:return "Water on" if on else "Water off"
	match w.kind:
		"tv":return CHANNELS[w.show] if on else "Goodnight, television"
		"fireplace":return "Crackle, pop. Warm paws soon" if on else "The fire went to sleep"
		"gramophone":return "An old song that everyone knows" if on else "The record stopped"
	return "Beep! Player one, ready" if on else "Screen off"

func water_on(id:String)->void:
	if live.has(id) and live[id].kind in WET and not is_on(id):run(id)

func _show(id:String,on:bool)->void:
	var w:Dictionary=live[id]
	w.on=on
	for n in w.get("running",[]):n.visible=on
	for p in w.get("sprays",[]):p.emitting=on
	if w.kind in WET and w.has("pool"):w.pool.set_shader_parameter("busy",.9 if on else .12)

# One quiet hiss for all taps in the room.
func _hush()->void:
	var taps:=0
	for w in live.values():
		if w.on and w.kind in ["sink","tub","shower","basin","fountain"]:taps+=1
	play.main.sound.water(0.,taps>0)

# --- making ----------------------------------------------------------------
func _stuff(code:String,values:={})->ShaderMaterial:
	if not _code.has(code):
		_code[code]=Shader.new()
		_code[code].code=code
	var m:=ShaderMaterial.new()
	m.shader=_code[code]
	m.set_shader_parameter("pace",.0 if play.still() else 1.)
	for k in values:m.set_shader_parameter(k,values[k])
	return m

func _add(w:Dictionary,mesh:Mesh,mat:Material,at:Vector3,running:=false)->MeshInstance3D:
	var n:=MeshInstance3D.new()
	n.mesh=mesh
	n.material_override=mat
	n.position=at
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.node.add_child(n)
	if running:w.running.append(n)
	return n

func _quad(size:Vector2,flat:=false)->Mesh:
	var q:=PlaneMesh.new() if flat else QuadMesh.new()
	q.size=size
	return q

func _pool(w:Dictionary,at:Vector3,size:Vector2,tint:=Color(.52,.83,.92,.82))->void:
	w.pool=_stuff(WATER,{"tint":tint})
	_add(w,_quad(size,true),w.pool,at)

func _stream(w:Dictionary,from:Vector3,fall:float,wide:=.022)->void:
	var c:=CylinderMesh.new()
	c.top_radius=wide*.75
	c.bottom_radius=wide
	c.height=fall
	c.radial_segments=10
	c.rings=8
	c.cap_top=false
	c.cap_bottom=false
	_add(w,c,_stuff(STREAM),from-Vector3(0,fall*.5,0),true)

## Drops, steam or bubbles that keep coming while the piece runs.
func _spray(w:Dictionary,at:Vector3,shape:String,color:Color,amount:int,life:float,speed:Vector2,pull:float,size:float,spread:=40.,wide:=.04)->CPUParticles3D:
	var p:=CPUParticles3D.new()
	var body:=Props.sprite(shape,color,1.)
	p.mesh=body.get_child(0).mesh
	body.free()
	p.amount=amount if not play.still() else maxi(1,amount/4)
	p.lifetime=life
	p.direction=Vector3.UP
	p.spread=spread
	p.initial_velocity_min=speed.x
	p.initial_velocity_max=speed.y
	p.gravity=Vector3(0,pull,0)
	p.emission_shape=CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius=wide
	p.angle_max=50.
	p.scale_amount_min=size*.6
	p.scale_amount_max=size
	var fade:=Curve.new()
	for k in [Vector2(0,.3),Vector2(.2,1),Vector2(.7,.8),Vector2(1,0)]:fade.add_point(k)
	p.scale_amount_curve=fade
	p.position=at
	p.emitting=false
	w.node.add_child(p)
	w.sprays.append(p)
	return p

func _build(row:Dictionary,kind:String)->void:
	var def:=Catalog.get_def(row.catalog)
	var s:=Vector3(def.size.x,def.height,def.size.y)
	var w:={"node":Node3D.new(),"kind":kind,"on":false,"running":[],"sprays":[]}
	add_child(w.node)
	live[row.id]=w
	w.node.global_transform=play.node_of(row.id).global_transform
	var spot:Dictionary=More.SPOTS.get(kind,{})
	match kind:
		"shower":
			_pool(w,Vector3(0,.125,0),Vector2(.80,.80),Color(.62,.88,.95,.40))
			for i in 9:
				var a:=i*2.4
				var r:=.095*sqrt(i/8.)
				_stream(w,spot.tap+Vector3(sin(a)*r,-.01,cos(a)*r),spot.fall,.0075)
			_spray(w,Vector3(0,.14,-.08),"s",Color("#E4F6FD"),18,.45,Vector2(.4,.9),-3.,.022,60.,.16)
			_spray(w,Vector3(0,.7,-.05),"s",Color(1,1,1),7,2.6,Vector2(.05,.16),.10,.085,40.,.26)
		"toilet":_pool(w,Vector3(0,.408,.055),Vector2(.27,.30))
		"basin","sink","tub":
			var top:float={"basin":.792/s.y,"sink":.70,"tub":.97}[kind]
			_pool(w,Vector3(0,top*s.y+.006,0),Vector2(.32,.28) if kind=="basin" else Vector2(s.x*.80,s.z*.72))
			var tap:=Vector3(0,.915,-.02) if kind=="basin" else Vector3(0,.92*s.y,-.15*s.z)
			if kind=="tub":
				tap=Vector3(-s.x*.40,s.y+.13,0)
				var gold:=StandardMaterial3D.new()
				gold.albedo_color=Color("#F2CB74")
				gold.metallic=.35
				gold.roughness=.3
				for part in [[Vector3(-s.x*.47,s.y+.06,0),Vector3(.05,.22,.05)],[Vector3(-s.x*.435,s.y+.16,0),Vector3(.14,.05,.05)],[Vector3(-s.x*.47,s.y+.07,.11),Vector3(.055,.05,.055)],[Vector3(-s.x*.47,s.y+.07,-.11),Vector3(.055,.05,.055)]]:
					var ball:=SphereMesh.new()
					ball.radius=.5
					ball.height=1.
					_add(w,ball,gold,part[0]).scale=part[1]
			var fall:float=tap.y-top*s.y
			_stream(w,tap,fall,.017)
			_spray(w,Vector3(tap.x,top*s.y+.02,tap.z),"s",Color("#E4F6FD"),9,.38,Vector2(.3,.65),-3.,.02,55.,.02)
			if kind=="tub":
				_spray(w,Vector3(0,s.y+.03,0),"s",Color("#F4FBFF"),12,2.4,Vector2(.05,.14),.03,.055,40.,s.z*.36)
				_spray(w,Vector3(0,s.y+.15,0),"s",Color(1,1,1),6,3.,Vector2(.06,.15),.08,.10,40.,s.z*.36)
		"fountain":
			_pool(w,Vector3(0,s.y*.63,0),Vector2(s.x*.92,s.z*.90),Color(.56,.86,.93,.70))
			_stream(w,Vector3(0,s.y+.20,0),.22,.02)
			for i in 10:
				var a:=TAU*i/10.
				_stream(w,Vector3(sin(a)*.165,s.y*.97,cos(a)*.165),s.y*.33,.010)
			_spray(w,Vector3(0,s.y+.18,0),"s",Color("#DDF3FC"),26,.85,Vector2(.7,1.05),-3.4,.030,34.,.02)
		"pond":
			_pool(w,Vector3(0,s.y*1.0+.008,0),Vector2(s.x*.84,s.z*.80),Color(.50,.82,.88,.62))
			_school(w,["honey_koi","tea_turtle","button_carp"],Vector3(0,s.y+.005,0),Vector3(s.x*.30,0,s.z*.26),.30)
			_spray(w,Vector3(0,s.y+.01,0),"s",Color("#E4F6FD"),4,1.6,Vector2(.02,.07),.02,.03,40.,s.x*.25)
		"tv","arcade":
			w.film=_stuff(FILM,{"show":4 if kind=="arcade" else 0})
			_add(w,_quad(spot.size),w.film,spot.screen,true)
		"aquarium":
			var glass:=StandardMaterial3D.new()
			glass.albedo_color=Color(.62,.88,.96,.26)
			glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
			glass.roughness=.08
			var tank:=BoxMesh.new()
			tank.size=spot.size
			_add(w,tank,glass,spot.tank)
			var top:=glass.duplicate() as StandardMaterial3D
			top.albedo_color=Color(.86,.97,1.,.45)
			_add(w,_quad(Vector2(.85,.31),true),top,Vector3(0,.995,0))
			_school(w,["peach_guppy","lemon_disc","violet_tang","jelly_drop","ribbon_eel"],spot.tank,Vector3(.31,.12,.09),.12)
			_spray(w,Vector3(.24,.63,0),"s",Color("#F2FBFF"),8,1.8,Vector2(.14,.20),.02,.020,8.,.02)
		"fireplace":
			for i in 4:
				var f:=_add(w,_quad(Vector2(.24-.03*i,[.40,.32,.30,.24][i])),_stuff(FLAME,{"seed":float(i)}),spot.fire+Vector3([0,-.10,.11,.03][i],[.20,.16,.15,.11][i],[-.02,.02,.03,.07][i]),true)
				f.rotation.y=[0.,.35,-.35,.1][i]
			_spray(w,spot.fire+Vector3(0,.25,.03),"star",Color("#FFC05A"),6,1.3,Vector2(.15,.4),.2,.018,30.,.08)
			w.glow=OmniLight3D.new()
			w.glow.light_color=Color("#FF9A55")
			w.glow.omni_range=2.6
			w.glow.light_energy=.8
			w.glow.position=spot.fire+Vector3(0,.35,.45)
			w.node.add_child(w.glow)
			w.running.append(w.glow)
		"gramophone":
			w.disc=Node3D.new()
			w.disc.position=spot.disc
			w.node.add_child(w.disc)
			for i in 6:
				var dot:=Props.sprite(["heart","star"][i%2],[Color("#F28BA6"),Color("#F6CF6B")][i%2],.035)
				dot.position=Vector3(sin(TAU*i/6.)*.085,.006,cos(TAU*i/6.)*.085)
				dot.rotation=Vector3(-PI*.5,0,0)
				w.disc.add_child(dot)
			_spray(w,spot.horn+Vector3(0,.06,.08),"star",Color("#C9B0EE"),5,1.9,Vector2(.2,.35),.06,.045,35.,.05)
		"washer":
			w.film=_stuff(FILM,{"show":5})
			_add(w,_quad(Vector2(.35,.35)),w.film,spot.drum+Vector3(0,0,.032),true)
	for m in w.node.find_children("*","MeshInstance3D",true,false):m.layers=1

func _school(w:Dictionary,names:Array,middle:Vector3,reach:Vector3,long:float)->void:
	w.fish=[]
	for i in names.size():
		var f:Node3D=play.piece("fish_"+names[i])
		var box:AABB
		for m in f.find_children("*","MeshInstance3D",true,false):box=box.merge(f.transform.affine_inverse()*m.transform*m.get_aabb())
		f.scale=Vector3.ONE*long/maxf(.01,box.get_longest_axis_size())
		w.node.add_child(f)
		w.fish.append([f,middle,reach,i])

# --- every frame -----------------------------------------------------------
func _process(dt:float)->void:
	var quiet:bool=play.still()
	var time:float=play._clock
	for id in live.keys():
		var w:Dictionary=live[id]
		var home:Node3D=play.node_of(id)
		if not is_instance_valid(home):continue
		w.node.global_transform=home.global_transform
		w.node.visible=home.is_visible_in_tree()
		if w.has("glow"):w.glow.light_energy=.8 if quiet else .75+.12*sin(time*9.)+.08*sin(time*23.)
		if w.has("disc") and w.on and not quiet:w.disc.rotate_y(-dt*2.6)
		if w.has("fish"):
			w.fed=maxf(0.,w.get("fed",0.)-dt)
			for f in w.fish:_swim(f,0. if quiet else time*(1.+.8*minf(1.,w.fed)),minf(1.,w.fed))
		if w.get("flush",0.)>0.:
			w.flush-=dt
			w.pool.set_shader_parameter("swirl",0. if quiet else sin(PI*clampf(w.flush/3.4,0.,1.)))
		if w.get("spin",0.)>0.:
			w.spin-=dt
			if not quiet and not play.main.editing:w.node.position+=Vector3(sin(time*61.),0,cos(time*53.))*.002
			if w.spin<=0.:
				_show(id,false)
				play.burst(play._middle(id,1.),"sparkle",14)
				play.main.sound.feedback("place",true,1.6)
				play.say("Ding! Warm, clean and one sock short")
				play.earn(1,"clean")
	_beat_in-=dt
	if _beat_in<=0.:
		_beat_in=.27
		if live.values().any(func(w):return w.kind=="gramophone" and w.on):
			_beat+=1
			var n:int=TUNE[_beat%TUNE.size()]
			if n>=0 and _beat%8!=7:play.main.sound.note(pow(2.,n/12.)*.75)

func _swim(f:Array,time:float,hungry:float)->void:
	var i:int=f[3]
	var t:=time*(.45+.07*i)+i*2.1
	var at:=func(k:float)->Vector3:return f[1]+Vector3(sin(k),sin(k*1.7+i)*(1.-hungry)+hungry,sin(k*2.+i)*.9)*f[2]
	var here:Vector3=at.call(t)
	var way:Vector3=at.call(t+.05)-here
	f[0].position=here
	f[0].rotation.y=atan2(way.x,way.z)+f[0].get_meta("turn",0.)+sin(t*9.)*.12
