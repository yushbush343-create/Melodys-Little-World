extends Node3D
## Weather and seasons. In a garden or on a porch it falls on the room itself;
## indoors it falls outside, behind the back and left walls.
# id: [name, words, sun, room light, tint, background sound]
const KINDS := {
	"clear":["Clear","Blue sky and nothing to do",1.,1.,"#ffffff","birds"],
	"breeze":["Breezy","Everything small wants to fly",1.,1.,"#fffaf0","birds"],
	"clouds":["Fluffy clouds","One of them looks like a bun",.70,.97,"#f1f2fa","birds"],
	"rain":["Rain","Tip tap on the roof. The plants are drinking",.38,.90,"#d6e2f2","rain"],
	"rainbow":["Rainbow","The rain left a present",1.,1.03,"#fff4fa","birds"],
	"snow":["Snow","Quiet, white and very good for snowmen",.72,1.03,"#e6effb",""],
	"petals":["Petal shower","The trees are throwing a party",1.,1.,"#fff0f4","birds"],
	"fireflies":["Fireflies","Tiny lamps with somewhere to be",.85,.95,"#e6e2f8","crickets"]
}
# id: [name, words, what the sky picks from, garland charm]
const SEASONS := {
	"spring":["Spring","Flowers push up in the garden",["clear","petals","breeze","rain","rainbow","petals","clouds"],"charm_spring"],
	"summer":["Summer","Melon, pinwheels and late light",["clear","clear","breeze","clouds","rainbow","rain","fireflies"],"charm_summer"],
	"autumn":["Autumn","Leaf piles, made for kicking",["breeze","clouds","rain","breeze","clear","rainbow","clouds"],"charm_autumn"],
	"winter":["Winter","Snow to build with",["snow","clouds","snow","clear","snow","breeze","clouds"],"charm_winter"]
}
const ORDER := ["spring","summer","autumn","winter"]
const LEAF := ["#E8894A","#F2B25A","#D9644E","#C98F58"]
# Season pieces for the garden, in the order they claim a free spot.
const PIECES := {"spring":["blossoms","blossoms","pinwheel","blossoms"],"summer":["melon","pinwheel","blossoms","pinwheel"],"autumn":["leaves","leaves","pinwheel","leaves"],"winter":["snow","snow","pinwheel"]}

var play # playground
var _sky:=Node3D.new()
var _shown:=""
var _clouds:Array[Node3D]=[]
var _wheels:Array[Node3D]=[]
var _spin:=1.
var _time:=0.
static var _snowfield:ImageTexture

func _ready()->void:add_child(_sky)

# --- what it is right now --------------------------------------------------
func season()->String:
	if play.store.data.season!="auto":return play.store.data.season
	return ORDER[((int(Time.get_date_dict_from_system().month)+9)%12)/3] # March starts spring

## Changes every three hours, the same all day long for the same day.
static func pick(season_:String,day:int,part:int,hour:String)->String:
	var from:Array=SEASONS[season_][2]
	var found:String=from[(day*31+part*17+day*part)%from.size()]
	return "clear" if found=="fireflies" and hour=="day" else found

func sky()->String:
	if play.store.data.weather!="auto":return play.store.data.weather
	if play.town.on() and play.town.about().has("weather"):return play.town.about().weather
	return pick(season(),play.store.data.day,int(Time.get_time_dict_from_system().hour)/3,play.hour_name())

func outdoors()->bool:
	if play.town.on():return true
	var rooms:Array=play.main.cottage.get("rooms",[])
	return not rooms.is_empty() and rooms[play.room_index()].kind in ["Garden","Porch"]

func roofless()->bool:
	var rooms:Array=play.main.cottage.get("rooms",[])
	return not rooms.is_empty() and rooms[play.room_index()].kind=="Garden"

func light()->Array:return KINDS[sky()].slice(2,5)

func set_weather(id:String)->void:_choose("weather",id)
func set_season(id:String)->void:_choose("season",id)
func set_garland(on:bool)->void:_choose("garland",on)
func _choose(what:String,value:Variant)->void:
	play.store.data[what]=value
	play.store.dirty=true
	play.refresh()
	play.changed.emit()

func _sign()->String:return "%s %s %s %s %s %s"%[play.town.here,sky(),season(),play.hour_name(),outdoors(),play.still()]

## Once a second: follow the clock, and let rain water the outdoor plants.
func tick()->void:
	if _sign()!=_shown.get_slice("|",0):play.refresh_soon()
	if sky()!="rain":return
	var rooms:Array=play.main.cottage.get("rooms",[])
	for k:String in play.world().plots:
		var n:=int(k.get_slice(":",0))
		var plot:Dictionary=play.world().plots[k]
		if n<rooms.size() and rooms[n].kind in ["Garden","Porch"] and play.store.thirsty(plot):
			plot.w=play.now()
			play.store.dirty=true

# --- building it -----------------------------------------------------------
func refresh()->void:
	var foot:Rect2=play.main.placement.footprint
	_season_pieces(foot)
	play.main.sound.set_scene(KINDS[sky()][5] if play.hour_name()!="night" or sky() in ["rain","snow"] else "crickets")
	var now_:="%s|%s"%[_sign(),foot]
	if now_==_shown:return # moving a chair must not restart the rain
	_shown=now_
	for c in _sky.get_children():
		_sky.remove_child(c)
		c.queue_free()
	_clouds.clear()
	var out:=outdoors()
	match sky():
		"rain":
			_fall("rain",foot,out)
			_cloud_row(foot,3)
			if out:_ground(foot,Color("#7fa0bd",.20),false)
		"snow":
			_fall("snow",foot,out)
			_cloud_row(foot,2)
			if out:_ground(foot,Color.WHITE,true)
		"petals":_fall("petals",foot,out)
		"breeze":_fall("leaves" if season()=="autumn" else "petals",foot,out,.35)
		"fireflies":_fall("fireflies",foot,out)
		"clouds":_cloud_row(foot,4)
		"rainbow":
			var bow:Node3D=play.piece("thing_rainbow")
			bow.scale=Vector3.ONE*minf(1.9,foot.size.x*.30)
			bow.position=Vector3(foot.get_center().x,1.15,foot.position.y-1.1)
			_sky.add_child(bow)
			_cloud_row(foot,2)

func _cloud_row(foot:Rect2,count:int)->void:
	for i in count:
		var c:Node3D=play.piece("thing_cloud")
		c.scale=Vector3.ONE*[1.5,1.1,1.75,1.25][i]
		c.position=Vector3(lerpf(foot.position.x+.4,foot.end.x-.4,(i+.5)/count),3.05+[.0,.28,.1,.34][i],foot.position.y-.75-.25*(i%2))
		c.set_meta("home",c.position)
		_clouds.append(c)
		_sky.add_child(c)

func _fall(kind:String,foot:Rect2,out:bool,share:=1.)->void:
	# [middle, half size] of each patch of sky that something falls from
	var high:=3.3
	var areas:=[[foot.get_center(),foot.size*.5]] if out else [
		[Vector2(foot.get_center().x,foot.position.y-1.45),Vector2(foot.size.x*.5+1.,.75)],
		[Vector2(foot.position.x-1.45,foot.get_center().y),Vector2(.75,foot.size.y*.5)]]
	for a in areas:
		var count:=maxi(4,int({"rain":150,"snow":150,"petals":80,"leaves":80,"fireflies":34}[kind]*share*(1. if out else .55)))
		if kind in ["rain","snow"]:
			# One non-instanced dynamic mesh per field; no GPU particle/instance buffer.
			var rain:=RainField.new(Vector2(a[1].x,a[1].y),count,false,play.still(),kind=="snow",24. if out else 5.)
			rain.position=Vector3(a[0].x,high,a[0].y)
			_sky.add_child(rain)
			if out and kind=="rain":
				var splash:=RainField.new(Vector2(a[1].x,a[1].y),46,true,play.still())
				splash.position=Vector3(a[0].x,play.main.room.FLOOR_Y+.01,a[0].y)
				_sky.add_child(splash)
			continue
		var p:=_particles(kind)
		p.amount=count
		if not out:p.spread=minf(p.spread,5.) # never drifts in through the wall
		p.emission_box_extents=Vector3(a[1].x,.1 if kind!="fireflies" else 1.,a[1].y)
		p.position=Vector3(a[0].x,high if kind!="fireflies" else 1.35,a[0].y)
		_sky.add_child(p)

## Rain, splashes and snow: the original primitive shape, count, physical
## sizes, speeds, colors and lifetimes. Build one actual vertex/index batch
## per field; no CPUParticles or MultiMesh instance transform buffer.
class RainField extends MeshInstance3D:
	var _extent:Vector2
	var _count:int
	var _splash:bool
	var _snow:bool
	var _spread:float
	var _still:bool
	var _life:float
	var _random:=RandomNumberGenerator.new()
	var _age:=PackedFloat32Array()
	var _size:=PackedFloat32Array()
	var _origin:=PackedVector3Array()
	var _speed:=PackedVector3Array()
	var _base_mesh:PrimitiveMesh
	var _base_vertices:PackedVector3Array
	var _base_indices:PackedInt32Array
	var _vertices:PackedVector3Array
	var _indices:PackedInt32Array
	var _batch:=ArrayMesh.new()

	func _init(extent:Vector2,count:int,splash:bool,still:bool,snow:=false,spread:=24.)->void:
		_extent=extent.abs();_count=count;_splash=splash;_still=still;_snow=snow;_spread=spread
		_life=5.2 if snow else (.34 if splash else .62)
		_random.seed=hash(extent)^(0xBA7F if snow else (0x8FA7 if splash else 0x932B))
		_age.resize(count);_size.resize(count);_origin.resize(count);_speed.resize(count)
		var skin:=StandardMaterial3D.new()
		skin.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		if splash or snow:
			var ball:=SphereMesh.new()
			ball.radius=.5;ball.height=1.;ball.radial_segments=8;ball.rings=4
			_base_mesh=ball
			skin.albedo_color=Color("#ffffff" if snow else "#eaf7ff")
		else:
			var drop:=CapsuleMesh.new()
			drop.radius=.009;drop.height=.22;drop.radial_segments=5;drop.rings=1
			_base_mesh=drop
			skin.albedo_color=Color("#e4f4ff",.85)
			skin.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		var geometry:=_base_mesh.get_mesh_arrays()
		_base_vertices=geometry[Mesh.ARRAY_VERTEX]
		_base_indices=geometry[Mesh.ARRAY_INDEX]
		_vertices.resize(_base_vertices.size()*count)
		_indices.resize(_base_indices.size()*count)
		for i in count:
			_birth(i)
			_age[i]=_life*float(i)/count
			_write_pose(i)
			var base:=i*_base_vertices.size()
			for j in _base_indices.size():_indices[i*_base_indices.size()+j]=base+_base_indices[j]
		var arrays:Array=[]
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX]=_vertices
		arrays[Mesh.ARRAY_INDEX]=_indices
		# Unshaded primitives need no normal/tangent/UV stream; vertex positions
		# are exactly the original primitive's with a uniform scale+translation.
		_batch.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},Mesh.ARRAY_FLAG_USE_DYNAMIC_UPDATE)
		var margin:=1.7 if snow else .23
		var low:=4.1 if snow else (.03 if splash else 3.9)
		_batch.custom_aabb=AABB(Vector3(-_extent.x-margin,-low,-_extent.y-margin),Vector3(2.*(_extent.x+margin),low+.22,2.*(_extent.y+margin)))
		mesh=_batch
		material_override=skin
		cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	func _ready()->void:set_process(not _still)

	func _birth(i:int)->void:
		var h:=.01 if _splash else .1
		_origin[i]=Vector3(_random.randf_range(-_extent.x,_extent.x),_random.randf_range(-h,h),_random.randf_range(-_extent.y,_extent.y))
		var turn:=_random.randf_range(0.,TAU)
		var lean:=deg_to_rad(_random.randf_range(0.,_spread if _snow else (38. if _splash else 1.)))
		var direction:=1. if _splash else -1.
		var speed:=_random.randf_range(.45,.75) if _snow else (_random.randf_range(.5,.9) if _splash else _random.randf_range(5.,5.8))
		_speed[i]=Vector3(sin(turn)*sin(lean),direction*cos(lean),cos(turn)*sin(lean))*speed
		_size[i]=_random.randf_range(.018,.045) if _snow else (_random.randf_range(.014,.024) if _splash else 1.)

	func _pose(i:int)->Transform3D:
		var t:=float(_age[i])
		var point:=_origin[i]+_speed[i]*t
		var size:=float(_size[i])
		if _splash:
			point.y-=2.5*t*t
			point.y=maxf(size*.5,point.y)
		return Transform3D(Basis.from_scale(Vector3.ONE*size),point)

	func _write_pose(i:int)->void:
		var t:=_pose(i)
		var base:=i*_base_vertices.size()
		var scale:=float(_size[i])
		for j in _base_vertices.size():
			_vertices[base+j]=_base_vertices[j]*scale+t.origin

	func _process(dt:float)->void:
		if _still:return
		for i in _count:
			var age:=float(_age[i])+clampf(dt,0.,_life)
			if age>=_life:
				_birth(i)
				age=fposmod(age,_life)
			_age[i]=age
			_write_pose(i)
		_batch.surface_update_vertex_region(0,0,_vertices.to_byte_array())

func _particles(kind:String)->CPUParticles3D:
	var p:=CPUParticles3D.new()
	p.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	p.direction=Vector3.DOWN
	p.gravity=Vector3.ZERO
	p.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var skin:=StandardMaterial3D.new()
	skin.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	var ball:=SphereMesh.new()
	ball.radius=.5
	ball.height=1.
	ball.radial_segments=8
	ball.rings=4
	p.mesh=ball
	match kind:
		"petals","leaves":
			var shape:Node3D=play.Props.sprite("heart",Color("#F9B9C9"),1.)
			p.mesh=shape.get_child(0).mesh
			shape.free()
			skin=null
			p.spread=30.
			p.initial_velocity_min=.45
			p.initial_velocity_max=.8
			p.scale_amount_min=.09
			p.scale_amount_max=.16
			p.angle_min=-180.
			p.angle_max=180.
			p.angular_velocity_min=-90.
			p.angular_velocity_max=90.
			p.lifetime=5.
			var tones:=Gradient.new()
			var all:Array=LEAF if kind=="leaves" else ["#F9B9C9","#FFDCE4","#FFF3F0","#F6A3BA"]
			tones.offsets=PackedFloat32Array([0.,.33,.66,1.])
			tones.colors=PackedColorArray(all.map(func(c):return Color(c)))
			p.color_initial_ramp=tones
			var paint:=StandardMaterial3D.new()
			paint.vertex_color_use_as_albedo=true
			paint.vertex_color_is_srgb=true
			paint.roughness=.9
			skin=paint
		"fireflies":
			skin.albedo_color=Color("#fff2a0")
			p.direction=Vector3.UP
			p.spread=180.
			p.initial_velocity_min=.05
			p.initial_velocity_max=.16
			p.scale_amount_min=.050
			p.scale_amount_max=.045
			p.lifetime=6.
			var pulse:=Curve.new()
			# Slow swells, never a flash.
			for at in [[0.,0.],[.2,1.],[.4,.35],[.6,1.],[.8,.35],[1.,0.]]:pulse.add_point(Vector2(at[0],at[1]))
			p.scale_amount_curve=pulse
	p.material_override=skin
	p.preprocess=p.lifetime
	if play.still():p.speed_scale=0.
	return p

func _ground(foot:Rect2,colour:Color,patchy:bool)->void:
	var m:=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=foot.size
	var skin:=StandardMaterial3D.new()
	skin.albedo_color=colour
	skin.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	skin.roughness=.95 if patchy else .12
	if patchy:
		if _snowfield==null:_snowfield=_drifts()
		skin.albedo_texture=_snowfield
	plane.material=skin
	m.mesh=plane
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.position=Vector3(foot.get_center().x,play.main.room.FLOOR_Y+.008,foot.get_center().y)
	_sky.add_child(m)

# Snow that lies thick in places and lets the grass through in others.
static func _drifts()->ImageTexture:
	var noise:=FastNoiseLite.new()
	noise.seed=7
	noise.frequency=.022
	var im:=Image.create(128,128,false,Image.FORMAT_RGBA8)
	for y in 128:
		for x in 128:
			var edge:=minf(minf(x,127-x),minf(y,127-y))/10.
			im.set_pixel(x,y,Color(1,1,1,smoothstep(-.62,-.08,noise.get_noise_2d(x,y))*.94*minf(1.,edge)))
	return ImageTexture.create_from_image(im)

func _season_pieces(foot:Rect2)->void:
	_wheels.clear()
	if not play.store.data.garland or play.town.on():return
	var s:=season()
	if not outdoors():
		var n:=maxi(2,int(foot.size.x-.3))
		var wide:=(foot.size.x-.3)/n
		for i in n:
			var g:Node3D=play.piece("thing_bunting")
			g.scale=Vector3(wide,1,1)
			play._put(g,Vector3(foot.position.x+.15+wide*(i+.5),HANG,foot.position.y+.05),{})
			if i>0:
				var charm:Node3D=play.piece("thing_"+SEASONS[s][3])
				play._put(charm,Vector3(foot.position.x+.15+wide*i,HANG-.02,foot.position.y+.07),{})
		return
	var want:Array=(["puddle","puddle"] if sky()=="rain" else [])+PIECES[s]
	var puddles:=want.count("puddle")
	var taken:Array[Vector2]=[]
	for i in want.size():
		var at:=_free_spot(foot,i,taken)
		if at==Vector2.INF:continue
		taken.append(at)
		var kind:String=want[i]
		var name_:=kind
		if kind=="snow":name_="snow%d"%_built(i-puddles)
		var n:Node3D=play.piece("thing_"+name_)
		n.rotation.y=.5-.3*(i%4)
		n.scale=Vector3.ONE*PIECE
		if kind=="pinwheel":
			var w:Node3D=play.piece("thing_wheel")
			w.position=Vector3(0,.60,.03)
			n.add_child(w)
			_wheels.append(w)
		play._put(n,Vector3(at.x,play.main.room.FLOOR_Y+(.012 if kind=="puddle" else 0.),at.y),{"nature":kind,"spot":i-puddles})

const HANG := 2.92
const PIECE := 1.55 # beside a 1.3 times bigger Melody

## Round the edge first, where nobody walks, clear of furniture.
func _free_spot(foot:Rect2,i:int,taken:Array[Vector2])->Vector2:
	var inner:=foot.grow(-.42)
	for n in 72:
		var a:=TAU*(n*7%24)/24.+i*1.7
		var d:=Vector2(cos(a),sin(a))
		var k:float=minf(inner.size.x*.5/maxf(.001,absf(d.x)),inner.size.y*.5/maxf(.001,absf(d.y)))*[1.,.72,.45][n/24]
		var p:Vector2=inner.get_center()+d*k
		if taken.any(func(t):return t.distance_to(p)<.85):continue
		var clear:=true
		for r in 8:clear=clear and play.main.room._free(p+Vector2.from_angle(TAU*r/8.)*.34)
		if clear:return p
	return Vector2.INF

func _built(i:int)->int:return clampi(int(play.world().snow.get("%d:%d"%[play.room_index(),i],0)),0,2)

# --- touching it -----------------------------------------------------------
func touch(n:Node3D)->void:
	var at:=n.global_position+Vector3(0,.2,0)
	var sound:Node=play.main.sound
	play.main.room.face_point(at)
	match n.get_meta("nature"):
		"puddle":
			play.main.room.request_jump()
			play.burst(at,"drop",26)
			sound.water(1.)
			play.say(["Splash!","Boots would have been a good idea","Again, again!"].pick_random())
		"leaves":
			play.burst(at,"leaves",34)
			play.main.room.play_emote("cheer")
			sound.feedback("place",true,.7)
			play.say(["Whoosh! Leaves everywhere","A hedgehog could live in there","Crunch crunch"].pick_random())
			_squash(n)
		"blossoms":
			play.burst(at,"petal",18)
			play.main.room.play_emote("offer_flower")
			play.say(["For you","They smell like honey","One for each ear"].pick_random())
		"melon":
			play.main.room.play_emote("cheer")
			play.burst(at,"drop",12)
			play.say("Cold, sweet and mostly water")
		"pinwheel":
			_spin=9.
			sound.feedback("select",true,1.5)
			play.say("Round and round it goes")
		"snow":
			var k:="%d:%d"%[play.room_index(),n.get_meta("spot")]
			var stage:=_built(n.get_meta("spot"))
			play.burst(at,"steam",22)
			sound.feedback("place",true,.8+.2*stage)
			if stage<2:
				play.world().snow[k]=stage+1
				play.say(["Now the middle","And a face, ears and a scarf"][stage])
				if stage==1:play.earn(3,"season")
			else:
				play.world().snow.erase(k)
				play.say("Poof! A fresh pile to start again")
			play.store.dirty=true
			play.refresh_soon()
			return
	# Hearts for the first few each day, fun for the rest.
	play.earn(1 if int(play.store.data.counts.get("season",0))<4 else 0,"season")

func _squash(n:Node3D)->void:
	if play.still():return
	var t:=n.create_tween()
	t.tween_property(n,"scale",Vector3(1.35,.35,1.35)*PIECE,.12)
	t.tween_property(n,"scale",Vector3.ONE*PIECE,.7).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

func _process(dt:float)->void:
	if play==null or play.still():return
	_time+=dt
	for i in _clouds.size():
		var home:Vector3=_clouds[i].get_meta("home")
		_clouds[i].position=home+Vector3(sin(_time*.16+i*2.)*.35,sin(_time*.5+i)*.05,0)
	_spin=lerpf(_spin,2.6 if sky()=="breeze" else .7,dt*.6)
	for w in _wheels:
		if is_instance_valid(w):w.rotation.z-=dt*_spin
