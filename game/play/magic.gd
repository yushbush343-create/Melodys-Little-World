extends Node3D
## The magic wand. Pick a spell, tap anything, and it lasts a little while.
## Nothing here is saved into a room: every spell puts back what it found.
## It also looks after the tiny doors and the glimmers in the secret rooms.
const Magic := preload("res://play/magic_data.gd")
const Town := preload("res://play/town_data.gd")
const Craft := preload("res://play/craft_data.gd")
var slow_end:=1. # the dev menu makes spells last
var many:=6 # spells at once; the oldest one ends first
const NEAR := [[-4.9,2.9],[4.9,3.3],[-4.7,.3],[4.9,-.4],[-1.9,4.1],[3.6,4.0]] # where doors like to hide
const COUNT := {"orbit":6,"rain":9,"fountain":9,"crown":1,"spiral":8,"wings":6,"halo":7,"trail":7,"bloom":9,"belt":6,"comet":5,"breath":5} # charms in each pattern
const COAT := """shader_type spatial;render_mode blend_mix,depth_draw_never,unshaded,cull_back;
uniform int kind=0;uniform float go=0.;uniform float still=0.;varying vec3 at;varying vec3 flat_n;
void vertex(){at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;VERTEX+=NORMAL*.0015;}
vec3 hue(float h){return clamp(abs(mod(h*6.+vec3(0.,4.,2.),6.)-3.)-1.,0.,1.);}
void fragment(){
	float t=TIME*(1.-still*.85);
	float edge=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.);
	if(kind==0){ALBEDO=mix(vec3(1.),hue(at.y*.9+at.x*.25-t*.22),.62);ALPHA=go*.58;}
	else if(kind==1){float s=smoothstep(.75,1.,sin(at.y*5.+at.x*3.-t*2.2));ALBEDO=mix(vec3(.96,.70,.24),vec3(1.,.95,.70),max(s,edge));ALPHA=go*.74;}
	else if(kind==2){ALBEDO=mix(vec3(1.,.86,.50),vec3(1.,.97,.85),edge);ALPHA=go*(.20+.55*edge+.08*sin(t*2.5));}
	else{vec3 q=fract(at*5.5+vec3(0.,t*.06,0.))-.5;float d=smoothstep(.36,.31,length(q));ALBEDO=vec3(1.,.985,.96);ALPHA=go*d*.92;}
}"""
const BUBBLE := """shader_type spatial;render_mode blend_mix,depth_draw_never,unshaded,cull_back;uniform float go=0.;
void fragment(){float e=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.2);vec2 u=UV*6.;
vec3 c=.72+.28*cos(vec3(0.,2.1,4.2)+u.y*2.+sin(u.x*2.+TIME*.6)+TIME*.4);ALBEDO=mix(vec3(1.),c,.6);ALPHA=go*(.07+.62*e);}"""

var play # playground
var aiming := false
var active:Array[Dictionary]=[]
var glimmers:Array[Dictionary]=[]
var door:Node3D
var door_at := Vector2.ZERO
var _wand:Node3D
var _wand_id := ""
var _flick := 1.
var _clock := 0.
var _kit:Array[Resource]=[] # keeps the little pieces loaded between casts

func data()->Dictionary:return play.store.data

# --- what she has ------------------------------------------------------------
func total()->int:
	var n:=0
	for id in data().glimmers:n+=Magic.caught(data().glimmers[id])
	return n
func wands()->Array:
	return Magic.WANDS.keys().filter(func(id):
		var home:=Magic.home_of(id)
		return home.is_empty() or Magic.caught(data().glimmers.get(home,0))==Magic.GLIMMERS)
func spells()->Array:return Magic.SPELLS.keys().filter(func(id):return Magic.ready(id,total()))
func wand()->String:return data().wand.id if data().wand.id in wands() else "star"
func colours(id:String)->Array:
	return Array(data().wand.tints[id].split(",")) if data().wand.tints.has(id) else Magic.WANDS[id][3]

# --- casting -------------------------------------------------------------------
## Holds up the wand: the next things tapped get this spell.
func ready_spell(id:String)->bool:
	if play.main.editing or play.main.house_view or id not in spells():return false
	data().wand.spell=id
	play.store.dirty=true
	aiming=true
	_raise()
	play.main.sound.feedback("select",true)
	play.say("%s: tap anything. Melody too!"%Magic.SPELLS[id][0])
	play.main.hud.play_pad.show_magic()
	return true

func put_away()->void:
	aiming=false
	if is_instance_valid(_wand):_wand.queue_free()
	_wand=null

func _raise()->void:
	var id:=wand()
	var sign_:=id+",".join(colours(id))
	if is_instance_valid(_wand) and _wand_id==sign_:return
	if is_instance_valid(_wand):_wand.queue_free()
	_wand_id=sign_
	_wand=play.piece("wand_"+id)
	Craft.dress(_wand,colours(id))
	add_child(_wand)
	_follow()

## A tap while the wand is up. Empty ground is still for walking.
func tap(origin:Vector3,direction:Vector3)->bool:
	if not aiming:return false
	var t:=_under(origin,direction)
	if t.is_empty():return false
	cast(data().wand.spell,t)
	play.main.hud.play_pad.show_magic()
	return true

## [node, part that changes, height, width] of everything a spell can touch.
func targets()->Array:
	var out:=[]
	var me:Node3D=play.hero()
	var tall:float=play.tall()
	out.append(_body(me,tall))
	if play.pets.pet and play.pets.pet.is_visible_in_tree():out.append({"node":play.pets.pet,"parts":_parts(play.pets.pet),"high":.42,"wide":.42,"who":"pet"})
	if play.town.on():
		for f in play.town.folk:out.append(_body(f.node,tall,"folk"))
		for s in play.town.spots:
			if s.row[0]!="out":out.append({"node":s.node,"parts":_parts(s.node),"high":0.,"wide":0.,"who":"thing","spot":s})
	else:
		for b in play.toys.bodies:out.append({"node":b,"parts":_parts(b),"high":0.,"wide":0.,"who":"toy"})
	return out

func _body(node:Node3D,tall:float,who:="melody")->Dictionary:
	var model:Node3D=node.get("_model") if node.get("_model") is Node3D else null
	if who=="melody" and play.main.room.get_atelier():model=play.main.room.get_atelier()._model
	return {"node":node,"parts":[model] if model else _parts(node),"high":1.27*tall if who=="melody" or model==null else 1.27,"wide":.62,"who":who}

## Everything you can see of it, never the thing itself: that belongs to the room.
func _parts(node:Node3D)->Array:
	return node.get_children().filter(func(c):return c is Node3D and not c is CollisionShape3D and not c is CollisionObject3D and not c is Light3D and not c is Marker3D)

func _under(origin:Vector3,direction:Vector3)->Dictionary:
	var best:={}
	var near:=INF
	for t in targets():
		if t.high==0.:_measure(t)
		var lift:=float(t.node.get_meta("lift",0.)) if t.who=="melody" else 0.
		var mid:Vector3=t.node.global_position+Vector3(0,t.high*.5+lift,0)
		var r:float=maxf(t.high*.5,t.wide*.5)
		var along:=(mid-origin).dot(direction)
		if along<=0. or along>near:continue
		var away:=origin+direction*along-mid
		if Vector2(away.x,away.z).length()>maxf(t.wide*.55,.14) or absf(away.y)>maxf(t.high*.55,.14) or away.length()>r*1.15+.08:continue
		if t.who=="melody" and play.main.rig.view_name=="first":continue
		near=along
		best=t
	if not play.town.on():
		var rig:Camera3D=play.main.rig
		var id:String=play.main.placement._ray_hit(rig,rig.unproject_position(origin+direction*3.))
		var node:Node3D=play.node_of(id) if id!="" else null
		if node:
			var t:={"node":node,"parts":_parts(node),"high":0.,"wide":0.,"who":"thing","id":id}
			_measure(t)
			if (node.global_position+Vector3(0,t.high*.5,0)-origin).dot(direction)<near:best=t
	return best

func _measure(t:Dictionary)->void:
	var box:AABB=play.town._bounds(t.node)
	t.high=maxf(box.end.y-t.node.global_position.y,.06)
	t.wide=maxf(maxf(box.size.x,box.size.z),.10)

func cast(spell:String,t:Dictionary)->bool:
	if spell not in spells() or not is_instance_valid(t.node):return false
	if t.has("spot") and (t.spot.t>=0. or t.spot.go>0.):
		play.say("It is busy. Wait for it to finish")
		return false
	settle(t.node)
	while active.size()>=many:_end(active[0])
	if t.high==0.:_measure(t)
	var s:={"spell":spell,"node":t.node,"who":t.who,"high":t.high,"wide":t.wide,"t":0.,"long":Magic.SPELLS[spell][5]*slow_end,"parts":[],"coat":[],"note":0,"bits":[],"aura":Node3D.new(),"seed":randf()*TAU}
	for p:Node3D in t.parts:s.parts.append([p,p.transform])
	s.aura.top_level=true
	add_child(s.aura)
	_dress(s)
	active.append(s)
	_flick=0.
	var at:Vector3=t.node.global_position+Vector3(0,t.high*.6,0)
	play.burst(at,Magic.SPELLS[spell][3],16)
	play.main.sound.feedback("pet",true,1.35)
	var room:Node3D=play.main.room
	if room.perched().is_empty():
		if t.who!="melody":room.face_point(t.node.global_position)
		room.play_emote("dance" if spell=="dance" else ("wand_twirl" if t.who=="melody" else "wand_swish"))
	if t.who=="folk":play.say("%s giggles. Again!"%play.town.nick(_folk_id(t.node)))
	play.earn(0,"magic")
	if t.has("spot") and play.story.here() and t.spot.row[0]==play.story.now():play.story.note("spell",spell)
	# A new spell tried for the first time is worth a little something.
	if not data().counts.has("spell:"+spell):
		data().counts["spell:"+spell]=1
		play.earn(2,"magic")
	play.store.dirty=true
	return true

## What one sip does: a move, little charms flying in a pattern, and maybe a coat.
## Lasts `long` seconds and undoes itself like any other spell.
func sip(t:Dictionary,fx:Dictionary,long:=14.)->void:
	if not is_instance_valid(t.node):return
	settle(t.node)
	while active.size()>=many:_end(active[0])
	if t.high==0.:_measure(t)
	var s:={"spell":"sip","fx":fx,"node":t.node,"who":t.who,"high":t.high,"wide":t.wide,"t":0.,"long":long,"parts":[],"coat":[],"note":0,"bits":[],"aura":Node3D.new(),"seed":randf()*TAU}
	for p:Node3D in t.parts:s.parts.append([p,p.transform])
	s.aura.top_level=true
	add_child(s.aura)
	_dress(s)
	active.append(s)
	play.burst(t.node.global_position+Vector3(0,t.high*.6,0),"star",14)

func _folk_id(node:Node3D)->String:
	for f in play.town.folk:
		if f.node==node:return f.id
	return ""

func has_spell(node:Node3D,spell:String)->bool:return active.any(func(s):return s.node==node and (s.spell==spell or s.has("fx") and s.fx.move==spell))
func tiny()->bool:return has_spell(play.hero(),"tiny")

## Ends whatever is on this thing, because the room wants it back now.
func settle(node:Node3D)->void:
	for s in active.duplicate():
		if s.node==node:_end(s)
func stop()->void:
	put_away()
	for s in active.duplicate():_end(s)

func _end(s:Dictionary)->void:
	active.erase(s)
	for p in s.parts:
		if is_instance_valid(p[0]):p[0].transform=p[1]
	for c in s.coat:
		if is_instance_valid(c[0]):c[0].material_overlay=c[1]
	if is_instance_valid(s.aura):s.aura.queue_free()

# --- what each spell brings along ------------------------------------------------
func _bit(s:Dictionary,name_:String,size:float)->Node3D:
	var n:Node3D=play.piece(name_)
	var kept:Resource=load("res://assets/play/"+name_+".scn")
	if kept not in _kit:_kit.append(kept)
	n.scale=Vector3.ONE*size
	s.aura.add_child(n)
	s.bits.append(n)
	return n

func _coat(s:Dictionary,kind:int)->void:
	var m:=ShaderMaterial.new()
	m.shader=_shader(COAT)
	m.set_shader_parameter("kind",kind)
	m.set_shader_parameter("still",1. if play.still() else 0.)
	s["paint"]=m
	for p in s.parts:
		for mesh:MeshInstance3D in p[0].find_children("*","MeshInstance3D",true,false)+([p[0]] if p[0] is MeshInstance3D else []):
			s.coat.append([mesh,mesh.material_overlay])
			mesh.material_overlay=m

var _shaders:={}
func _shader(code:String)->Shader:
	if not _shaders.has(code):
		_shaders[code]=Shader.new()
		_shaders[code].code=code
	return _shaders[code]

func _dress(s:Dictionary)->void:
	var w:float=s.wide
	var h:float=s.high
	var r:=clampf(maxf(w,h*.5),.16,1.6)
	match s.spell:
		"sip":
			for i in COUNT[s.fx.way]:_bit(s,"tool_charm_"+s.fx.charm,clampf(r*(1.9 if s.fx.way=="crown" else 1.5),.6,1.9))
			if s.fx.coat>=0:_coat(s,s.fx.coat)
		"sparkle":for i in 8:_bit(s,"tool_charm_star",clampf(r*1.1,.5,1.5))
		"rainbow":_coat(s,0)
		"gold":_coat(s,1)
		"glow":
			_coat(s,2)
			var lamp:=OmniLight3D.new()
			lamp.light_color=Color("#ffe2a0")
			lamp.omni_range=clampf(h*2.2,1.2,3.2)
			lamp.light_energy=0.
			lamp.position.y=h*.5
			s.aura.add_child(lamp)
			s["lamp"]=lamp
		"dotty":_coat(s,3)
		"giggle":_bit(s,"magic_face",clampf(minf(w,h)*.75,.14,.9))
		"bubble":
			var m:=MeshInstance3D.new()
			var ball:=SphereMesh.new()
			ball.radius=.5
			ball.height=1.
			m.mesh=ball
			var paint:=ShaderMaterial.new()
			paint.shader=_shader(BUBBLE)
			m.material_override=paint
			m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			s["paint"]=paint
			s.aura.add_child(m)
			s.bits.append(m)
		"bloom":for i in 11:_bit(s,"tool_charm_"+["daisy","rose","blossom","toadstool"][i%4],clampf(r*1.5,.7,1.7)*(1.+.25*(i%3)))
		"cloud":_bit(s,"magic_cloud",clampf(w,.35,1.1))
		"flutter":for i in 6:_bit(s,"tool_charm_butterfly",clampf(r*1.5,.7,1.5))
		"balloons":_bit(s,"magic_balloons",clampf(h*.8,.45,1.1))
		"waddle":for i in 2:_bit(s,"magic_boot",clampf(w*.55,.14,.6))
		"party":_bit(s,"magic_hat",clampf(w*.55,.14,.55))

# --- the part that moves --------------------------------------------------------
func _process(dt:float)->void:
	_clock+=dt
	_flick=minf(1.,_flick+dt*2.2)
	if aiming and (play.main.editing or play.main.house_view):put_away()
	_follow()
	for s in active.duplicate():
		if not is_instance_valid(s.node) or not s.node.is_inside_tree() or s.parts.any(func(p):return not is_instance_valid(p[0])):
			_end(s)
			continue
		s.t+=dt
		if s.t>=s.long:_end(s)
		else:_move(s)
	for g in glimmers:
		var k:=.4 if play.still() else 1.
		g.node.position.y=g.high+sin(_clock*1.7+g.n*1.9)*.07*k
		g.node.rotation.y=sin(_clock*.9+g.n)*.7*k
	if is_instance_valid(door) and not play.still():door.scale=Vector3.ONE*(1.35+.02*sin(_clock*2.4))

func _follow()->void:
	if not is_instance_valid(_wand):return
	var me:Node3D=play.hero()
	_wand.visible=play.main.rig.view_name!="first" and me.is_visible_in_tree()
	var tall:float=play.tall()*(.42 if tiny() else 1.)
	var b:=me.global_basis.orthonormalized()
	var bob:=0. if play.still() else sin(_clock*3.1)*.015
	var swing:=sin(_flick*PI)*(1.-_flick)*1.9
	_wand.global_transform=Transform3D(b*Basis(Vector3.BACK,-.34+swing)*Basis(Vector3.RIGHT,.18+swing*.5),me.global_position+(b*Vector3(-.52,.50+bob,.10))*tall+Vector3(0,float(me.get_meta("lift",0.)),0))
	_wand.scale=Vector3.ONE*tall*1.5

static func _ease(x:float)->float: # a soft overshoot on the way in
	var k:=clampf(x,0.,1.)-1.
	return 1.+k*k*(2.7*k+1.7)

func _move(s:Dictionary)->void:
	var t:float=s.t
	var calm:=.35 if play.still() else 1.
	var go:=_ease(t/.7)*smoothstep(0.,.6,s.long-t)
	var goes:=clampf(go,0.,1.)
	var h:float=s.high
	var w:float=s.wide
	var seed_:float=s.seed
	var lift:=0.
	var size:=Vector3.ONE
	var tilt:=Vector3.ZERO
	var middle:=0. # turn about this height instead of the feet
	match s.fx.move if s.has("fx") else s.spell:
		"float","balloons","bubble":
			lift=(clampf(h*.45,.18,.55)+.06*sin(t*1.9)*calm)*goes
			tilt=Vector3(sin(t*1.3)*.10,0,sin(t*1.1+1.)*.12)*calm*goes
		"tiny":size*=lerpf(1.,.42,go)
		"big":size*=lerpf(1.,1.5,go)*(1.+.02*sin(t*3.)*calm)
		"spin":
			tilt.y=TAU*smoothstep(0.,1.,t/s.long)*(7. if calm==1. else 2.)
			lift=.05*absf(sin(t*6.))*calm*goes
		"bounce":
			var hop:=absf(sin(t*4.2))
			lift=hop*clampf(h*.35,.10,.32)*calm*goes
			var squash:=(1.-hop)*.22*goes*calm
			size=Vector3(1.+squash*.5,1.-squash,1.+squash*.5)
		"jelly":
			var q:=sin(t*8.5)*.13*goes*calm
			size=Vector3(1.-q*.6,1.+q,1.-q*.6)
			tilt=Vector3(sin(t*6.1)*.07,0,cos(t*5.3)*.09)*goes*calm
		"giggle":
			size.y=1.+.035*sin(t*16.)*goes*calm*maxf(0.,sin(t*1.9))
			tilt.z=.05*sin(t*13.)*goes*calm*maxf(0.,sin(t*1.9))
		"waddle":
			lift=clampf(w*.20,.05,.16)*goes
			tilt=Vector3(0,sin(t*1.4)*.5,sin(t*5.6)*.13*calm)*goes
		"stretch":size=Vector3(1.-.16*goes,1.+(.26+.12*sin(t*2.6)*calm)*goes,1.-.16*goes)
		"pancake":
			var flop:=(.5+.08*sin(t*5.)*calm)*goes
			size=Vector3(1.+flop*.45,1.-flop,1.+flop*.45)
		"hiccup":
			var hic:=fmod(t,1.5)/.34
			var up_:=sin(PI*minf(hic,1.))*goes*calm
			lift=up_*clampf(h*.20,.05,.24)
			size=Vector3(1.-.09*up_,1.+.16*up_,1.-.09*up_)
			tilt.z=.10*up_*(1. if int(t/1.5)%2 else -1.)
		"sway":tilt=Vector3(sin(t*1.1)*.05,sin(t*.8)*.22,sin(t*1.7)*.17)*goes*calm
		"shiver":
			tilt=Vector3(0,sin(t*31.)*.035,sin(t*37.)*.022)*goes*calm*(.55+.45*sin(t*2.1))
			size=Vector3(1.-.04*goes,1.-.05*goes,1.-.04*goes)
		"pulse":
			var beat_:=pow(maxf(0.,sin(t*5.2)),6.)+.6*pow(maxf(0.,sin(t*5.2-1.1)),6.)
			size*=1.+.13*beat_*goes*calm
		"flip":
			tilt.x=TAU*(floorf(t/2.6)+smoothstep(.25,.85,fmod(t/2.6,1.)))*(1. if calm==1. else 0.) if s.long-t>.8 else 0.
			lift=sin(PI*smoothstep(.1,1.,fmod(t/2.6,1.)))*clampf(h*.42,.12,.6)*goes*calm
			middle=h*.5
		"peek":
			lift=-h*.62*pow(maxf(0.,sin(t*1.5)),2.)*goes*calm
			tilt.y=sin(t*.75)*.5*goes*calm
		"zoom":
			tilt=Vector3(.12*goes,sin(t*3.1)*.35*calm*goes,sin(t*24.)*.03*calm*goes)
			lift=absf(sin(t*12.))*.025*calm*goes
			size=Vector3(1.,1.-.05*absf(sin(t*12.))*calm*goes,1.06)
		"dance","party":
			var beat:=absf(sin(t*4.4))
			lift=beat*.07*goes*calm
			tilt=Vector3(0,sin(t*2.2)*.55,sin(t*4.4)*.12)*goes*calm
			size=Vector3(1.+.05*(1.-beat),1.-.07*(1.-beat),1.+.05*(1.-beat))
	var scale_:float=maxf(.01,s.node.global_basis.get_scale().y)
	var fx:=Transform3D(Basis.from_euler(tilt).scaled(size) if tilt==Vector3.ZERO else Basis.from_euler(tilt)*Basis.from_scale(size),Vector3(0,lift/scale_,0))
	if middle>0.:fx.origin+=Vector3(0,middle/scale_,0)-fx.basis*Vector3(0,middle/scale_,0)
	for p in s.parts:p[0].transform=fx*p[1]
	# Little waddling steps take it nowhere: the room keeps its place.
	var base:float=float(s.node.get_meta("lift",0.)) if s.who=="melody" else 0.
	s.aura.global_position=s.node.global_position+Vector3(0,base,0)
	if s.has("paint"):s.paint.set_shader_parameter("go",goes)
	if s.has("lamp"):s.lamp.light_energy=1.3*goes
	var ring:=maxf(w*.62,.16)
	match s.spell:
		"sip":_fly(s,goes,calm,ring,h*size.y,lift,tilt)
		"sparkle":
			for i in s.bits.size():
				var a=TAU*i/s.bits.size()+t*1.5*calm
				var b:Node3D=s.bits[i]
				b.position=Vector3(sin(a)*ring,h*(.25+.6*(.5+.5*sin(t*1.3*calm+i*1.7))),cos(a)*ring)
				b.rotation=Vector3(0,a,t*2.*calm+i)
				b.visible=goes>.15
		"giggle","party":
			# The face and the hat ride along with every wobble.
			var face:Node3D=s.bits[0]
			var turn_:float=s.node.global_rotation.y
			if s.spell=="giggle":
				var cam:Vector3=play.main.rig.global_position-s.aura.global_position
				turn_=atan2(cam.x,cam.z)
				face.position=Vector3(sin(turn_)*w*.5,h*.56,cos(turn_)*w*.5)
				face.rotation=Vector3(0,turn_,tilt.z)
			else:
				face.position=Vector3(0,h*size.y+lift-.02,0)
				face.rotation=Vector3(0,turn_+tilt.y,tilt.z)
			face.visible=goes>.1
		"bubble":
			var r:=maxf(h*1.15,w*1.25)
			s.bits[0].position=Vector3(0,h*.5+lift,0)
			s.bits[0].scale=Vector3(1.+.03*sin(t*2.3),1.+.03*cos(t*2.9),1.)*r*maxf(goes,.05)
		"bloom":
			for i in s.bits.size():
				var a=i*2.4+seed_
				var b:Node3D=s.bits[i]
				var up:=_ease((t-.12*i)/.6)*smoothstep(0.,.6,s.long-t)
				b.position=Vector3(sin(a)*(ring+.05*(i%3)),.05*maxf(up,0.)+.045,cos(a)*(ring+.05*(i%3)))
				b.rotation=Vector3(-.35,a,sin(t*2.+i)*.14*calm)
				b.visible=up>.05
		"cloud":
			s.bits[0].position=Vector3(sin(t*.9)*.05*calm,h+.20+.02*sin(t*2.)*calm,0)
			s.bits[0].rotation.y=atan2(play.main.rig.global_position.x-s.aura.global_position.x,play.main.rig.global_position.z-s.aura.global_position.z)
			s.bits[0].visible=goes>.1
		"flutter":
			for i in s.bits.size():
				var a=i*TAU/6.+t*(.7+.12*(i%3))*calm+seed_
				var b:Node3D=s.bits[i]
				b.position=Vector3(sin(a)*ring*(1.1+.2*sin(t+i)),h*(.5+.45*sin(t*.9*calm+i*2.)),cos(a)*ring*(1.1+.2*sin(t+i)))
				b.rotation=Vector3(-.5,a+PI*.5,0)
				b.scale=Vector3(absf(cos(t*11.*calm+i))*.75+.25,1.,1.)*clampf(ring*2.,.7,1.5)*maxf(goes,.05)
		"balloons":
			s.bits[0].position=Vector3(0,h*.9+lift,0)
			s.bits[0].rotation=Vector3(sin(t*1.1)*.09,t*.2*calm,sin(t*1.4)*.09)*calm
			s.bits[0].visible=goes>.1
		"waddle":
			for i in 2:
				var side:=-1. if i else 1.
				var step_:=maxf(0.,sin(t*5.6)*side)
				s.bits[i].position=Vector3(side*w*.22,step_*.05*calm,0).rotated(Vector3.UP,s.node.global_rotation.y+tilt.y)
				s.bits[i].rotation=Vector3(-step_*.5*calm,s.node.global_rotation.y+tilt.y,0)
				s.bits[i].visible=goes>.1
	# Each spell hums its own little tune once, and now and then drops a spark.
	var tune:Array=Magic.SPELLS[s.spell][4] if not s.has("fx") else TUNES[hash(s.fx.move+s.fx.way)%TUNES.size()]
	if s.note<tune.size() and t>.13*s.note:
		play.main.sound.note(pow(2.,tune[s.note]/12.))
		s.note+=1
	if int(t/1.6)!=int((t-get_process_delta_time())/1.6):play.burst(s.node.global_position+Vector3(0,h*.7+lift,0),Magic.SPELLS[s.spell][3] if not s.has("fx") else "star",4)

## The charms of a sip. Every pattern keeps clear of the face.
const TUNES := [[0,4,7,12],[7,4,0,7],[0,2,4,7,9],[12,9,7,4],[0,7,5,12],[4,7,11,14],[0,3,7,10],[5,9,12,17]]
func _fly(s:Dictionary,goes:float,calm:float,ring:float,h:float,lift:float,tilt:Vector3)->void:
	var t:float=s.t*(1. if calm==1. else .3)
	var n:int=s.bits.size()
	var face_:float=s.node.global_rotation.y
	for i in n:
		var b:Node3D=s.bits[i]
		var k:=float(i)/n
		var a:float=TAU*k+s.seed
		var at:=Vector3.ZERO
		var turn_:=Vector3(0,a+t,0)
		var big:=goes
		match s.fx.way:
			"orbit":
				a+=t*1.5
				at=Vector3(sin(a)*ring*1.15,h*(.45+.10*sin(t*2.+i*1.3))+lift,cos(a)*ring*1.15)
				turn_=Vector3(0,a,sin(t*3.+i)*.2)
			"rain":
				var d:=fposmod(k*3.7+t*.33,1.)
				at=Vector3(sin(a*2.4)*ring*(.95+.35*(i%3)*.5),lerpf(h*1.35,.03,d)+lift*.4,cos(a*2.4)*ring*(.95+.35*(i%2)))
				turn_=Vector3(t+i,a,sin(t*2.+i)*.5)
				big*=smoothstep(0.,.12,d)*smoothstep(1.,.86,d)
			"fountain":
				var d:=fposmod(k+t*.42,1.)
				at=Vector3(sin(a)*ring*(.15+1.25*d),h*1.02+lift+h*(1.3*d-1.75*d*d),cos(a)*ring*(.15+1.25*d))
				turn_=Vector3(d*5.,a,0)
				big*=smoothstep(0.,.1,d)*smoothstep(1.,.8,d)
			"crown":
				at=Vector3(0,h+lift+.03+.02*sin(t*2.4),0)
				turn_=Vector3(0,face_+tilt.y+sin(t*1.2)*.3,tilt.z)
				big*=1.5
			"spiral":
				var d:=fposmod(k+t*.22,1.)
				a=TAU*2.*d+s.seed+t*.5
				at=Vector3(sin(a)*ring*(1.25-.5*d),h*1.25*d+lift,cos(a)*ring*(1.25-.5*d))
				big*=smoothstep(0.,.1,d)*smoothstep(1.,.88,d)
			"wings":
				var side:=-1. if i%2 else 1.
				var row:=floorf(i/2.)
				var flap:=sin(t*6.)*.35
				var out:=ring*(.55+.36*row)
				at=Vector3(side*out*cos(flap),h*(.62+.10*row)+out*sin(flap)+lift,-ring*.55).rotated(Vector3.UP,face_+tilt.y)
				turn_=Vector3(0,face_+tilt.y,side*(flap+.5))
			"halo":
				a+=t*1.1
				at=Vector3(sin(a)*ring*.72,h*1.10+lift+.02*sin(t*3.+i),cos(a)*ring*.72)
				big*=.75
				turn_=Vector3(0,a,0)
			"trail":
				var d:=fposmod(k+t*.3,1.)
				at=Vector3(sin(t*2.+i*2.)*ring*.3,h*(.35+.25*sin(i*2.1))+lift*(1.-d),-ring*(.6+1.9*d)).rotated(Vector3.UP,face_)
				big*=(1.-d)*smoothstep(0.,.1,d)
			"bloom":
				var d:=fposmod(k*2.+t*.28,1.)
				at=Vector3(sin(a*2.4)*ring*(1.1+.2*(i%3)),.03,cos(a*2.4)*ring*(1.1+.2*(i%3)))
				turn_=Vector3(-.3,a*2.4,sin(t*3.+i)*.15)
				big*=_ease(d*4.)*smoothstep(1.,.8,d)
			"belt":
				a+=sin(t*1.6)*.9
				at=Vector3(sin(a)*ring*1.05,h*.30+lift+.05*sin(t*4.+i*PI),cos(a)*ring*1.05)
				turn_=Vector3(0,a,0)
			"comet":
				a=s.seed+t*3.-i*.30
				at=Vector3(sin(a)*ring*1.3,h*(.55+.35*sin(a*.5+s.seed))+lift,cos(a)*ring*1.3)
				turn_=Vector3(0,a+PI*.5,0)
				big*=1.-.15*i
			"breath":
				var d:=fposmod(k+t*.4,1.)
				at=Vector3(sin(i*2.)*.10*d,h*(.42+.28*d)+lift,ring*(.55+1.3*d)).rotated(Vector3.UP,face_+tilt.y)
				turn_=Vector3(0,face_+d*2.,0)
				big*=(.35+.9*d)*smoothstep(1.,.75,d)
		b.position=at
		b.rotation=turn_
		if not b.has_meta("one"):b.set_meta("one",b.scale.x)
		b.scale=Vector3.ONE*float(b.get_meta("one"))*maxf(big,.001)
		b.visible=big>.04

# --- tiny doors, secret rooms and glimmers -----------------------------------------
## Picks the place of the door before the island is fenced in.
func plan(rows:Array)->void:
	door_at=Vector2.INF
	var id:=Magic.room_of(play.town.here)
	if id.is_empty():return
	var want:Array=NEAR[hash(id)%NEAR.size()]
	door_at=play.life._clearing(Vector2(want[0],want[1]),.42,rows)

func build()->void:
	glimmers.clear()
	door=null
	var town:Node3D=play.town
	if door_at!=Vector2.INF:
		door=play.piece("tinydoor_"+Magic.room_of(town.here))
		door.position=Vector3(door_at.x,0,door_at.y)
		door.rotation.y=atan2(.6-door_at.x,1.-door_at.y)
		door.scale=Vector3.ONE*1.35
		town.add_child(door)
	if not Magic.ROOMS.has(town.here):return
	var mask:int=data().glimmers.get(town.here,0)
	var rng:=RandomNumberGenerator.new()
	rng.seed=hash(town.here)
	var taken:Array[Vector2]=[]
	for n in Magic.GLIMMERS:
		var p:=Vector2.ZERO
		for tries in 200:
			p=Vector2(rng.randf_range(-5.2,5.2),rng.randf_range(-3.4,4.3))
			if town._open(p) and p.distance_to(Vector2(1.,3.))>1.3 and not taken.any(func(q):return q.distance_to(p)<1.8):break
		taken.append(p)
		if (mask>>n)&1:continue
		var g:Node3D=play.piece("glimmer_%d"%n)
		var high:=rng.randf_range(.45,.85)
		g.position=Vector3(p.x,high,p.y)
		g.scale=Vector3.ONE*1.9
		town.add_child(g)
		glimmers.append({"n":n,"node":g,"high":high,"at":p})

func things()->Array:
	var out:=[]
	for g in glimmers:out.append(["glimmer",g,g.node.global_position,.30,"Glimmer"])
	if is_instance_valid(door):out.append(["tinydoor",{},door.global_position+Vector3(0,.3,0),.36,"Tiny door"])
	return out

func touch(t:Array)->void:
	var room:Node3D=play.main.room
	if t[0]=="glimmer":
		if not room.set_character_target(Vector3(t[1].node.global_position.x,play.town.global_position.y,t[1].node.global_position.z)):catch_glimmer(t[1])
		return
	var knock:=func():
		if not is_instance_valid(door):return
		room.face_point(door.global_position)
		if tiny():
			enter()
			return
		room.play_emote("peek_door")
		play.main.sound.feedback("pet",false,1.6)
		play.say("A door for somebody the size of a teacup. If only she were tiny!")
		play.main.hud.play_pad.show_door()
	if not room.approach(door.global_position,Vector2(.22,.18),door.rotation_degrees.y,knock):knock.call()

func shrink_and_enter()->void:
	cast("tiny",_body(play.hero(),play.tall()))
	get_tree().create_timer(1.1).timeout.connect(func():
		if is_instance_valid(door) and tiny():enter())

func enter()->void:
	var id:=Magic.room_of(play.town.here)
	if id.is_empty():return
	play.main.sound.feedback("pet",true,1.8)
	visit(id)

func visit(id:String)->bool:
	if not Magic.ROOMS.has(id) or not play.town.visit(id):return false
	if id not in data().doors:
		data().doors.append(id)
		play.store.dirty=true
		play.main.room.play_emote("ta_da")
		play.say("Secret room %d of %d: %s!"%[data().doors.size(),Magic.ROOMS.size(),Magic.ROOMS[id].name])
		play.earn(10,"secret")
	return true

## Back through the tiny door, to the island it belongs to.
func go_out()->void:
	var id:String=play.town.here
	if play.story.here():play.town.leave()
	if not Magic.ROOMS.has(id):return
	play.town.visit(Magic.ROOMS[id].at)
	if is_instance_valid(door):
		var p:=door_at+Vector2(sin(door.rotation.y),cos(door.rotation.y))*.75
		if play.town._open(p):play.main.room.place(p,door.rotation.y)

func near(me:Vector3)->void:
	for g in glimmers.duplicate():
		if Vector2(g.node.global_position.x-me.x,g.node.global_position.z-me.z).length()<.5:catch_glimmer(g)

func catch_glimmer(g:Dictionary)->void:
	if g not in glimmers:return
	glimmers.erase(g)
	var id:String=play.town.here
	var before:=spells().size()
	data().glimmers[id]=int(data().glimmers.get(id,0))|(1<<g.n)
	play.store.dirty=true
	play.burst(g.node.global_position,"star",18)
	for i in 4:play.main.sound.note(pow(2.,[0,4,7,12][i]/12.)*(1.+.06*g.n))
	var up:Tween=g.node.create_tween()
	up.tween_property(g.node,"scale",Vector3.ONE*2.2,.18)
	up.tween_property(g.node,"scale",Vector3.ONE*.01,.3)
	up.tween_callback(g.node.queue_free)
	play.main.room.play_emote("catch_glimmer")
	var n:=Magic.caught(data().glimmers[id])
	play.earn(2,"glimmer")
	if n==Magic.GLIMMERS:
		play.say("All five! You found the %s"%Magic.WANDS[Magic.ROOMS[id].wand][0])
		play.earn(15,"glimmer")
		data().wand.id=Magic.ROOMS[id].wand
	elif spells().size()>before:play.say("New spell: %s!"%Magic.SPELLS[spells()[-1]][0])
	else:play.say("A glimmer! %d of %d here"%[n,Magic.GLIMMERS])
	play.changed.emit()
