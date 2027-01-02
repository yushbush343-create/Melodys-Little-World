extends Node3D
## Makes the room answer: furniture, light switch, garden boxes, paintings,
## doors on foot, dust bunnies and the chick. Rules only; screens live in ui/play.
const Frames := preload("res://play/frame_data.gd")
const Frame := preload("res://play/frame.gd")
const Things := preload("res://play/things.gd")
const Store := preload("res://play/play_store.gd")
const Props := preload("res://scene/atelier_props.gd")
const Catalog := preload("res://scene/catalog.gd")
const House := preload("res://core/cottage.gd")
const Works := preload("res://play/works.gd")
const Toys := preload("res://play/toys.gd")
const Weather := preload("res://play/weather.gd")
const Party := preload("res://play/party.gd")
const Routine := preload("res://play/routine.gd")
const Pets := preload("res://play/pets.gd")
const Town := preload("res://play/town.gd")
# clock name: [sun strength, sun colour, room light, room tint, lamp strength]
const TIMES := {
	"day":[1.,"#fff3df",1.,"#ffffff",.34],
	"sunset":[.95,"#ffb585",.86,"#ffe2cf",.62],
	"night":[.16,"#9db2f2",.50,"#b9c2ee",1.05]
}
const TOUCH := 1.75
const PARTICLES := {"star":["star","#FFD45E"],"heart":["heart","#F36F8E"],"note":["star","#A48AD0"],"sparkle":["star","#FFF0A6"],"petal":["heart","#F9A9BC"],"bubble":["s","#CDEBFA"],"drop":["s","#7CC6E8"],"steam":["s","#FFFFFF"],"crumb":["s","#D9A066"],"leaf":["heart","#8CC56F"],"feather":["heart","#FFFFFF"],"leaves":["heart","#E8894A"],"snow":["s","#FFFFFF"],"confetti":["star","#F9A9BC"],"mint":["star","#9BD9C0"],"sky":["star","#A9C8F5"]}

signal words(text:String)
signal item_ready(row:Dictionary) # an item was tapped or reached: show its buttons
signal screen(page:String,arg:String,row:Dictionary)
signal changed
signal toy_tapped(toy:RigidBody3D)

var main:Node
var store:Store
var decor:=Node3D.new()
var works:=Works.new()
var toys:=Toys.new()
var outfits # the outfit book
var album # photos that can be decorated again
var keeps:=preload("res://play/keepsakes.gd").new()
var shop:=preload("res://play/workshop.gd").new(self)
var weather:=Weather.new()
var party:=Party.new()
var routine:=Routine.new()
var pets:=Pets.new()
var town:=Town.new()
var life:=preload("res://play/errands.gd").new()
var magic:=preload("res://play/magic.gd").new()
var story:=preload("res://play/story.gd").new()
var dev:=preload("res://play/dev.gd").new()
var _ride:={}
var seeking:={}
var _lamp:=OmniLight3D.new()
var _ambient_color:=Color.WHITE
var _sky:=Color.WHITE
var _held:Node3D
var _held_left:=0.
var _held_from:=1.
var _chick:Node3D
var _tick:=0.
var _save_in:=4.
var _refresh_due:=false
var _last_plan:=""
var _shapes:={} # mesh -> TriangleMesh, for finding seats
var _door_wait:=0.
var _clock:=0.

func setup(owner_:Node,folder:="user://play/")->void:
	main=owner_
	store=Store.new(folder)
	add_child(decor)
	main.sound.song_over.connect(next_song)
	for part in [works,toys,keeps,weather,party,routine,pets,town,life,magic,story,dev]:
		part.play=self
		add_child(part)
	_lamp.name="CeilingLamp"
	_lamp.omni_range=7.5
	_lamp.omni_attenuation=.9
	_lamp.light_color=Color("#ffd9a8")
	_lamp.light_specular=.1
	add_child(_lamp)
	if main.graphics._environment:
		_ambient_color=main.graphics._environment.ambient_light_color
		_sky=main.graphics._environment.background_color
	main.placement.changed.connect(refresh_soon)
	main.room.petted.connect(func():earn(0,"pet"))
	store.today(_today())
	set_size(store.data.size)
	refresh()
	pets.setup_pet()
	life.deliver()
	outfits=preload("res://play/outfits.gd").new(self)
	album=preload("res://play/album.gd").new(store)

func _today()->int:return int(Time.get_unix_time_from_system()+Time.get_time_zone_from_system().bias*60)/86400
func now()->int:return int(Time.get_unix_time_from_system())
func world()->Dictionary:return store.world(main.world_save.get_active_id())
## -1 while she is out in the town, where the home's things do not count.
func room_index()->int:return -1 if town.on() else int(main.cottage.get("active",0))
func key(id:String)->String:return "%d:%s"%[room_index(),id]
func rows()->Array:return [] if town.on() else main.placement.get_layout()
func row_of(id:String)->Dictionary:
	for r in rows():
		if r.id==id:return r
	return {}
func node_of(id:String)->Node3D:return main.placement._nodes.get(id)
func still()->bool:return bool(main.options.get("reduced_motion",false))
func hero()->Node3D:return main.room.get_character()
func tall()->float:return main.room.get_tall()
func piece(name:String)->Node3D:return load(Things.DIR+name+".scn").instantiate()

func set_size(id:String)->void:
	store.data.size=id
	store.dirty=true
	main.room.set_character_size(id)

# --- hearts ----------------------------------------------------------------
func say(text:String)->void:words.emit(text)

## Counts a deed and gives hearts, telling her about wishes and new levels.
func earn(hearts:int,deed:String)->void:
	if routine.acting:return # hearts are for playing together
	var was:=store.level()
	store.data.hearts+=hearts
	var granted:=store.did(deed)
	if store.level()>was:
		say("New: %s!"%Things.LEVELS[store.level()])
		burst(hero().global_position+Vector3(0,tall(),0),"heart",16)
		if main.room.perched().is_empty():cheer() # never out of her bed or bath
	elif not granted.is_empty():
		say("Wish done: %s"%granted[0])
		burst(hero().global_position+Vector3(0,tall(),0),"star",14)
	changed.emit()

func cheer()->void:
	if not main.room.play_emote("cheer"):main.room.play_emote("wave")

# --- the room's own extras -------------------------------------------------
func refresh_soon()->void:_refresh_due=true

func refresh()->void:
	_refresh_due=false
	for c in decor.get_children():
		decor.remove_child(c)
		c.queue_free()
	_shapes.clear()
	var foot:Rect2=main.placement.footprint
	var rooms:Array=main.cottage.get("rooms",[])
	if not town.on() and (rooms.is_empty() or rooms[room_index()].kind not in ["Garden","Porch"]): # no wall out there
		var switch:=piece("thing_switch")
		switch.scale=Vector3.ONE*1.25
		_put(switch,Vector3(foot.end.x-.42,1.22,foot.position.y+.02),{"switch":true})
	for row in rows():
		var def:=Catalog.get_def(row.catalog)
		if store_plot(row.id).size()>0:_show_plot(row,def)
		var dishes:Array=world().served.get(key(row.id),[])
		for i in dishes.size():
			var spin:=TAU*(i+.5)/dishes.size() if dishes.size()>1 else 0.
			var reach:float=minf(def.size.x,def.size.y)*float(row.scale)*.24 if dishes.size()>1 else 0.
			var spot:=Vector3(sin(spin)*reach,0,cos(spin)*reach)
			var d:=piece("dish_"+dishes[i])
			_put(d,surface(row,spot,3.)-main.room.global_position,{"served":row.id,"dish":i})
	var up:Array=world().hung.map(func(h):return h.file)
	for file in _arts.keys():
		if file not in up:_arts.erase(file)
	for i in world().hung.size():
		var h:Dictionary=world().hung[i]
		if h.room==room_index():_show_painting(h,i)
	if not town.on():_scatter_dust()
	_place_chick()
	works.refresh()
	toys.refresh()
	weather.refresh()
	relight()

func _put(n:Node3D,at:Vector3,tags:Dictionary)->void:
	decor.add_child(n)
	n.position=at
	for t in tags:n.set_meta(t,tags[t])

func store_plot(id:String)->Dictionary:return world().plots.get(key(id),{})

func _show_plot(row:Dictionary,def:Dictionary)->void:
	if def.mount=="wall":return
	var plot:=store_plot(row.id)
	var box:=Node3D.new()
	var planter:=piece("thing_planter")
	box.add_child(planter)
	var n:=3 if def.mount=="floor" else 1
	for i in n:
		var green:=piece("crop_"+plot.c if plot.s==3 else "sprout_%d"%plot.s)
		green.position=Vector3((i-(n-1)*.5)*.13,.10,0)
		green.scale=Vector3.ONE*(1. if plot.s==3 else .9)
		box.add_child(green)
	var node:=node_of(row.id)
	var front:float=def.size.y*float(row.scale)*.5+.14
	box.rotation.y=deg_to_rad(float(row.yaw))
	var at:Vector3=node.global_transform.origin-main.room.global_position+Basis(Vector3.UP,box.rotation.y)*Vector3(0,0,front)
	var foot:Rect2=main.placement.footprint.grow(-.2)
	at.x=clampf(at.x,foot.position.x,foot.end.x)
	at.z=clampf(at.z,foot.position.y,foot.end.y)
	box.scale=Vector3.ONE*(1.25 if def.mount=="floor" else .7)
	_put(box,at,{"plot":row.id})

var _arts:={} # pictures on the walls, kept so a refresh is quick
var _popped:=-1
func _art_of(file:String)->Texture2D:
	if not _arts.has(file):
		var image:=store.load_picture(file)
		if image==null:return null
		image.generate_mipmaps()
		_arts[file]=ImageTexture.create_from_image(image)
	return _arts[file]

## The frame was just changed: show it, with a little bounce.
func reframed(index:int)->void:
	_popped=index
	store.dirty=true
	refresh_soon()

func _show_framed(h:Dictionary,index:int,art:Texture2D)->void:
	var f:=Frame.new(h.look,art,still())
	var foot:Rect2=main.placement.footprint
	f.rotation.y=PI*.5 if h.wall=="left" else 0.
	_put(f,Vector3(foot.position.x+.015,h.at[1],h.at[0]) if h.wall=="left" else Vector3(h.at[0],h.at[1],foot.position.y+.015),{"painting":index,"reach":Frames.extent(h.look)[Frames.extent(h.look).max_axis_index()]*.5})
	if index!=_popped:return
	_popped=-1
	if still():return
	var full:=f.scale
	f.scale=full*.86
	f.create_tween().tween_property(f,"scale",full,.55).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

func _show_painting(h:Dictionary,index:int)->void:
	var art:=_art_of(h.file)
	if art==null:return
	if h.item.is_empty() and h.has("look"):return _show_framed(h,index,art)
	var out:=Node3D.new()
	var size_:=Vector2(.80,.60)
	var at:=Vector3.ZERO
	var foot:Rect2=main.placement.footprint
	var yaw:=PI*.5 if h.wall=="left" else 0.
	if not h.item.is_empty():
		var row:=row_of(h.item)
		if row.is_empty():return
		var def:=Catalog.get_def(row.catalog)
		if def.mount=="wall":
			size_=Vector2(4,3)*minf(def.size.x/4.,def.height/3.)*.84
			out.transform=node_of(row.id).global_transform
			out.position-=main.room.global_position
			at=out.position+out.basis*Vector3(0,def.height*.5,def.size.y*.5+.012)
			yaw=out.rotation.y
			size_*=float(row.scale)
			out.scale=Vector3.ONE
	else:at=Vector3(foot.position.x+.02,h.at[1],h.at[0]) if h.wall=="left" else Vector3(h.at[0],h.at[1],foot.position.y+.02)
	out.rotation=Vector3(0,yaw,0)
	var frame:=MeshInstance3D.new()
	var wood:=BoxMesh.new()
	wood.size=Vector3(size_.x+.07,size_.y+.07,.035)
	wood.material=StandardMaterial3D.new()
	wood.material.albedo_color=Color(["#E9B9A0","#F3C9D2","#C9B6E8","#BFD9C4"][index%4])
	wood.material.roughness=.7
	frame.mesh=wood
	frame.position.z=.018
	out.add_child(frame)
	var canvas:=MeshInstance3D.new()
	var quad:=QuadMesh.new()
	quad.size=size_
	quad.material=StandardMaterial3D.new()
	quad.material.albedo_texture=art
	quad.material.roughness=1.
	canvas.mesh=quad
	canvas.position.z=.038
	out.add_child(canvas)
	for k in [-1.,1.]:
		var bow:=Props.sprite("heart",Color("#F28BA6"),.05)
		bow.get_child(0).layers=1
		bow.position=Vector3(k*(size_.x*.5+.02),size_.y*.5+.02,.05)
		out.add_child(bow)
	_put(out,at,{"painting":index})

## A clear stretch of wall for a new picture, or nothing when walls are full.
func wall_spot(skip:=-1,size_:=Vector2(.9,.72))->Dictionary:
	var foot:Rect2=main.placement.footprint
	var doors:Array=main.placement.doorways
	var found:=[]
	for wall in ["back","left"]:
		var low:=foot.position.x if wall=="back" else foot.position.y
		var high:=foot.end.x if wall=="back" else foot.end.y
		var taken:Array=main.room.get_wall_placement_blocks("wall_"+wall)
		for d:Rect2 in doors:
			if wall=="back" and d.position.y<foot.position.y+.7:taken.append(Rect2(d.position.x-.15,0,d.size.x+.3,2.7))
			if wall=="left" and d.position.x<foot.position.x+.7:taken.append(Rect2(d.position.y-.15,0,d.size.y+.3,2.7))
		if wall=="back":taken.append(Rect2(foot.end.x-.75,.9,.7,.7))
		if main.shell and wall=="back":
			for x in [-2.,2.]:taken.append(Rect2(x-.75,.9,1.5,1.7))
		for row in rows():
			var def:=Catalog.get_def(row.catalog)
			var half:float=maxf(def.size.x,def.size.y)*float(row.scale)*.5
			var along:float=row.x if wall=="back" else row.z
			var away:float=row.z-foot.position.y if wall=="back" else row.x-foot.position.x
			if away<half+.35:taken.append(Rect2(along-half,row.y,half*2.,def.height*float(row.scale)))
		for h in world().hung:
			if h.room==room_index() and h.wall==wall and h.item.is_empty():
				var big:Vector2=Frames.outer(h.look) if h.has("look") else Vector2(.9,.72)
				taken.append(Rect2(Vector2(h.at[0],h.at[1])-big*.5,big))
		var x:=low+size_.x*.5+.10
		while x<high-size_.x*.5-.05:
			for y in [1.75,1.40,2.1]:
				if not taken.any(func(r):return r.intersects(Rect2(Vector2(x,y)-size_*.5,size_))):found.append({"wall":wall,"at":[x,y]})
			x+=.25
	if found.is_empty():return {}
	return found[0 if skip<0 else (skip*7+3)%found.size()]

func hang(file:String,item:="",look:={})->bool:
	var row:=row_of(item) if not item.is_empty() else {}
	var spot:={"wall":"back","at":[0.,0.]}
	if not row.is_empty() and Catalog.get_def(row.catalog).mount=="wall":
		world().hung=world().hung.filter(func(h):return h.item!=item or h.room!=room_index())
	else:
		item=""
		if look.is_empty():look=Frames.fresh(Frames.STYLES.keys().pick_random())
		spot=wall_spot(-1,Frames.outer(look))
		if spot.is_empty():
			say("Every wall is full. Take one down first")
			return false
	town.leave()
	world().hung.append({"file":file,"room":room_index(),"wall":spot.wall,"at":spot.at,"item":item})
	if item.is_empty():world().hung[-1].look=look
	store.dirty=true
	refresh()
	main.sound.feedback("place",true)
	say("Hung on the wall")
	earn(1,"hang")
	return true

func move_painting(index:int)->void:
	var h:Dictionary=world().hung[index]
	world().hung.remove_at(index)
	_clock+=1.
	if not h.has("look"):h.look=Frames.fresh()
	var spot:=wall_spot(int(_clock*13.)%97,Frames.outer(h.look))
	if not spot.is_empty():
		h.wall=spot.wall
		h.at=spot.at
		h.item=""
	world().hung.append(h)
	store.dirty=true
	refresh()

## Slides a frame along its wall, or over to the other one; it stays on the wall.
func nudge(index:int,by:Vector2,swap:=false)->void:
	var h:Dictionary=world().hung[index]
	var foot:Rect2=main.placement.footprint
	if swap:h.wall="left" if h.wall=="back" else "back"
	var half:Vector2=Frames.outer(h.look)*.5
	var low:=foot.position.y if h.wall=="left" else foot.position.x
	var high:=foot.end.y if h.wall=="left" else foot.end.x
	# Along the left wall her right is toward the corner.
	var along:float=h.at[0]+(-by.x if h.wall=="left" else by.x)
	h.at=[clampf(along,low+half.x,maxf(low+half.x,high-half.x)),clampf(h.at[1]+by.y,half.y+.05,maxf(half.y+.05,2.65-half.y))]
	store.dirty=true
	refresh_soon()

func take_down(index:int)->void:
	world().hung.remove_at(index)
	store.dirty=true
	refresh()

# --- light -----------------------------------------------------------------
func hour_name()->String:
	if town.on() and town.about().has("hour"):return town.about().hour
	if store.data.time!="clock":return store.data.time
	var h:int=Time.get_datetime_dict_from_system().hour
	return "night" if h<6 or h>=20 else ("sunset" if h>=17 else "day")

func lit()->bool:return not world().dark.has(str(room_index()))

func flip_lights()->void:
	if town.on():return
	if lit():world().dark[str(room_index())]=true
	else:world().dark.erase(str(room_index()))
	store.dirty=true
	relight()
	main.sound.feedback("select",true,1.3 if lit() else .8)
	say("Lights on" if lit() else "Lights off")
	changed.emit()

## The tune that fits now, unless one was picked or the music box is shut.
func tune()->String:
	if store.data.music=="off":return ""
	if store.data.music not in ["auto","mix"]:return store.data.music
	var pool:=songs()
	if _song not in main.sound.Songs.all() or _song in store.data.songs_off:_song=pool.pick_random() if not pool.is_empty() else ""
	if _song!="":return _song
	if party.on():return "tea"
	if weather.sky() in ["rain","snow"]:return "rain"
	return "moon" if hour_name()=="night" else ("garden" if weather.outdoors() else "morning")

var _song:=""
## Songs switched on: all of them for the mix, or the ones that fit right now.
func songs()->Array:
	var on:Array=main.sound.Songs.all().filter(func(id):return id not in store.data.songs_off)
	if store.data.music=="mix":return on
	var now_:String="tea" if party.on() else "rain" if weather.sky() in ["rain","snow"] else "night" if hour_name()=="night" else "garden" if weather.outdoors() else "day"
	return on.filter(func(id):return now_ in main.sound.Songs.row(id)[2])

func next_song()->void:
	var pool:=songs().filter(func(id):return id!=_song)
	if not pool.is_empty():_song=pool.pick_random()
	main.sound.set_tune(tune())

func switch_song(id:String,on:bool)->void:
	store.data.songs_off.erase(id)
	if not on:store.data.songs_off.append(id)
	store.dirty=true
	main.sound.set_tune(tune())

func set_music(id:String)->void:
	store.data.music=id
	store.dirty=true
	main.sound.set_tune(tune())
	changed.emit()

func set_routine(on:bool)->void:
	store.data.routine=on
	store.dirty=true
	changed.emit()

func set_time(id:String)->void:
	store.data.time=id
	store.dirty=true
	refresh()
	changed.emit()

## Called after the graphics settings too, since those reset the sun.
func relight()->void:
	var rich:bool=main.options.get("lighting",true)
	var t:Array=TIMES[hour_name()]
	var w:=weather.light()
	var on:=lit()
	# Indoors the roof keeps the sun out, so the lamp and sky work harder.
	var inside:bool=main.rig.view_name in ["first","third"] and not town.on() and not weather.roofless()
	# Pale things glare in full sun, so the open air is kept softer.
	var open:bool=weather.outdoors() and not inside # a porch has its roof on while she walks
	var sun:DirectionalLight3D=main.graphics._sun
	var env:Environment=main.graphics._environment
	if sun:
		sun.light_energy=.55*t[0]*w[0]*(.66 if open else 1.) if rich else 0.
		sun.light_color=Color(t[1])
	if env:
		env.ambient_light_energy=(.39 if rich else .82)*t[2]*w[1]*(1. if on else .62)*(1.55 if inside and rich and on else 1.)*(.74 if open else 1.)
		env.ambient_light_color=_ambient_color*Color(t[3])*Color(w[2])
		env.background_color=_sky*Color(w[2])*Color(t[3]).darkened(.45 if hour_name()=="night" else 0.)
	# With several models out at once, details smaller than a pixel are skipped.
	get_viewport().mesh_lod_threshold=1. if town.on() or party.on() else 0.
	var foot:Rect2=main.placement.footprint
	_lamp.visible=on and rich and not (open and hour_name()=="day")
	town.shine()
	_lamp.position=Vector3(foot.get_center().x,2.35,foot.get_center().y+.3)
	_lamp.light_energy=t[4]*(2.2 if inside else 1.)
	for c in decor.get_children():
		if c.has_meta("switch"):c.rotation.z=0. if on else PI

# --- touching things -------------------------------------------------------
## True when the tap landed on one of the extras.
func tap(origin:Vector3,direction:Vector3)->bool:
	if magic.tap(origin,direction) or town.on() and town.tap(origin,direction):return true
	var best:Node3D
	var near:=INF
	for c in decor.get_children():
		if not (c.has_meta("switch") or c.has_meta("dust") or c.has_meta("plot") or c.has_meta("painting") or c.has_meta("chick") or c.has_meta("served") or c.has_meta("nature")):continue
		var reach:float=c.get_meta("reach",.38) if c.has_meta("painting") else (.20 if c.has_meta("served") else .26)
		var p:Vector3=c.global_position+Vector3(0,0. if c.has_meta("painting") or c.has_meta("switch") else .10,0)
		var along:float=(p-origin).dot(direction)
		if along>0. and along<near and (origin+direction*along).distance_to(p)<reach:
			near=along
			best=c
	if best==null:return false
	if best.has_meta("switch"):flip_lights()
	elif best.has_meta("dust"):_catch_dust(best)
	elif best.has_meta("nature"):weather.touch(best)
	elif best.has_meta("plot"):tend(best.get_meta("plot"))
	elif best.has_meta("painting"):screen.emit("painting",str(best.get_meta("painting")),{})
	elif best.has_meta("chick"):
		say("Peep!")
		main.sound.feedback("pet",true,1.6)
		burst(best.global_position+Vector3(0,.2,0),"heart",5)
	elif best.has_meta("served"):take_dish(best.get_meta("served"),best.get_meta("dish"))
	return true

func tap_item(id:String)->void:
	var row:=row_of(id)
	if row.is_empty():return
	magic.settle(node_of(id))
	if not seeking.is_empty():
		_look_in(row)
		return
	jiggle(id)
	item_ready.emit(row)

func actions(row:Dictionary)->Array:return Things.uses(Catalog.get_def(row.catalog))

## The closest piece she could use from where she stands, favouring what she faces.
func in_reach()->Dictionary:
	if town.on():return town.in_reach()
	var me:=hero().global_position
	var ahead:=Vector3(sin(hero().global_rotation.y),0,cos(hero().global_rotation.y))
	if main.rig.view_name=="first":ahead=-main.rig.global_basis.z
	ahead=Vector3(ahead.x,0,ahead.z).normalized()
	var best:={}
	var score:=TOUCH
	for row in rows():
		var def:=Catalog.get_def(row.catalog)
		var to:Vector3=node_of(row.id).global_position-me
		to.y=0
		var away:=maxf(0.,to.length()-minf(def.size.x,def.size.y)*float(row.scale)*.5)
		var facing:=ahead.dot(to.normalized())
		if away>TOUCH or (facing<.1 and away>.5):continue
		var s:=away+(1.-facing)*.75
		if s<score:
			score=s
			best=row
	return best

func use(row:Dictionary,action:Array)->void:
	if main.room.photo_pose_owned():return
	if row_of(row.id).is_empty():return
	main.sound.feedback("select",true)
	match action[2]:
		"open":
			walk_to(row,Callable())
			screen.emit(action[3],"",row)
		"toggle":
			main.placement.select(row.id)
			main.sound.feedback("place" if main.placement.toggle_state() else "invalid",true)
			main.placement.clear_selection()
		"pose":walk_to(row,_sit.bind(row.id,action[3]))
		"move":walk_to(row,_perform.bind(row.id,action[3]))
		"find":walk_to(row,_rummage.bind(row.id))
		"wish":walk_to(row,_wish.bind(row.id))
		"water":walk_to(row,_water_all.bind(row.id))
		"photo":screen.emit("photo","",row)
		"pet":pets.use(action[3],row)
		"hang":screen.emit("gallery","hang",row)
		"clock":screen.emit("time","",row)
		"lights":flip_lights()
		"seek":start_seek()
		"run":
			jiggle(row.id)
			walk_to(row,works.run.bind(row.id))
		"wash":walk_to(row,_wash.bind(row.id))
		"treat":walk_to(row,_treat.bind(row.id))
		"gift":walk_to(row,_gift.bind(row.id))
		"slide":walk_to(row,_slide.bind(row.id,maxi(1,int(action[3]))))
		"tune":walk_to(row,_tune.bind(row.id))
		"stars":walk_to(row,_stars.bind(row.id))
	earn(0,"use")

func walk_to(row:Dictionary,then:Callable)->void:
	if main.room.photo_pose_owned():return
	var on:=row
	while row_of(str(on.support)).size()>0:on=row_of(str(on.support))
	var def:=Catalog.get_def(on.catalog)
	var node:=node_of(on.id)
	var spot:=node.global_position
	var arrive:=func():
		main.room.face_point(spot)
		if then.is_valid():then.call()
	if not main.room.approach(spot,def.size*float(on.scale)*.5,float(on.yaw),arrive):arrive.call()

func _middle(id:String,up:=.7)->Vector3:
	var row:=row_of(id)
	if row.is_empty():return hero().global_position+Vector3(0,.8,0)
	return node_of(id).global_position+Vector3(0,Catalog.get_def(row.catalog).height*float(row.scale)*up,0)

func _perform(id:String,what:Array)->void:
	if not main.room.play_emote(what[0]) and not main.room.busy(what[0],3.6):main.room.play_emote("wave")
	burst(_middle(id) if what[1] in ["petal","drop","steam","leaf"] else hero().global_position+Vector3(0,tall()*1.05,0),what[1],9)
	say(what[2])

## Height of the real surface under a spot of the item, in world space.
func surface(row:Dictionary,local:=Vector3.ZERO,from:=.80)->Vector3:
	var node:=node_of(row.id)
	var top:=-INF
	for m:MeshInstance3D in node.find_children("*","MeshInstance3D",true,false):
		if m.mesh==null or not m.visible:continue
		if not _shapes.has(m.mesh):_shapes[m.mesh]=m.mesh.generate_triangle_mesh()
		var solid:TriangleMesh=_shapes[m.mesh]
		if solid==null:continue
		var to:=m.global_transform.affine_inverse()
		var at:Vector3=node.global_transform*local
		var hit:=solid.intersect_ray(to*Vector3(at.x,node.global_position.y+from,at.z),(to.basis*Vector3.DOWN).normalized())
		if not hit.is_empty():top=maxf(top,(m.global_transform*hit.position).y)
	var out:Vector3=node.global_transform*local
	out.y=top if top>-INF else node.global_position.y+minf(from,Catalog.get_def(row.catalog).height*float(row.scale))
	return out

## Top of the cushion, with air above it: looks through roofs, hoops and mobiles.
## Returns [height, free room above].
func cushion(row:Dictionary,local:Vector3)->Array:
	var floor_:float=node_of(row.id).global_position.y
	var from:float=Catalog.get_def(row.catalog).height*float(row.scale)+.1
	var above:=INF
	var best:=[]
	for i in 24:
		var y:=surface(row,local,from).y
		if y>=floor_+from-.001 or y<floor_+.04:break
		if above-y>.55 and y<floor_+1.15:
			best=[y,above-y]
			break
		above=y
		from=y-floor_-.02
	return best

## Tallest point along one edge of a seat, to tell its back from its front.
func _edge(row:Dictionary,def:Dictionary,side:float)->float:
	var top:=-INF
	for z in [.34,.40,.46]:
		for x in [-.2,0.,.2]:top=maxf(top,surface(row,Vector3(def.size.x*x,0,def.size.y*z*side),def.height*float(row.scale)+.1).y)
	return top

## The emptiest part of a rug: tables and toys often stand in the middle.
func _clear_spot(row:Dictionary,def:Dictionary)->Vector3:
	var best:=Vector3.ZERO
	var most:=-1.
	for k:Vector2 in [Vector2.ZERO,Vector2(0,.30),Vector2(.30,0),Vector2(-.30,0),Vector2(0,-.30)]:
		var local:=Vector3(def.size.x*k.x,0,def.size.y*k.y)
		var at:Vector3=node_of(row.id).global_transform*local
		var room_:=1.
		for other in rows():
			var d:=Catalog.get_def(other.catalog)
			if other.id==row.id or d.height<.15 or d.mount=="wall":continue
			var p:Vector3=node_of(other.id).global_position
			room_=minf(room_,Vector2(p.x-at.x,p.z-at.z).length()-maxf(d.size.x,d.size.y)*float(other.scale)*.5)
		if room_>most+.05:
			most=room_
			best=local
	return best

func _sit(id:String,pose:String)->void:
	var row:=row_of(id)
	if row.is_empty():return
	var def:=Catalog.get_def(row.catalog)
	var scale_:=float(row.scale)
	var spot:=Vector3.ZERO
	var turn:=deg_to_rad(float(row.yaw))
	if pose in ["sit","kick","swing"]:
		# Some chairs have the backrest on +Z: sit with her back against it.
		var front:=1. if _edge(row,def,1.)<=_edge(row,def,-1.)+.15 else -1.
		spot.z=def.size.y*.10*front
		if front<0.:turn+=PI
	var kind:String=def.get("kind","")
	if kind=="photobooth" and pose=="sit":
		# The stool sits inside the open skylight, clear of the side curtains.
		spot=Vector3(def.size.x*.03,0.,-.02)
		turn=deg_to_rad(float(row.yaw))
	if pose in ["lie","hammock"] and def.size.x>def.size.y*1.4:turn+=PI*.5 # along the sofa, not across it
	if pose=="sit_floor" and def.height<.4:spot=_clear_spot(row,def)
	elif pose=="sit_floor" and def.height*scale_<1.3*main.room.get_tall():spot.z=def.size.y*.5+.4/scale_ # shrunk too small to fit in: sit in front
	var at:=surface(row,spot,maxf(.28,minf(1.30 if pose=="swing" or def.size.x>1.6 and def.height>1.6 else .80,def.height*scale_*(.62 if pose!="lie" else .8))))
	if pose in ["sit","kick","swing","lie","bounce","tea","chat"]:
		var soft:=cushion(row,spot)
		if not soft.is_empty():
			at.y=soft[0]
		if pose=="bounce" and kind!="trampoline" and (soft.is_empty() or soft[1]<1.4*main.room.get_tall()):pose="lie" # a canopy overhead: flop into the quilt instead
	if pose=="sit_floor" and def.height*scale_>.5:
		at.y=surface(row,spot,.3).y
		if at.y>node_of(id).global_position.y+.29:at.y=node_of(id).global_position.y # no floor of its own
	if kind=="bunk":at=surface(row,spot,1.6*scale_)
	if kind=="washer":at=surface(row,Vector3.ZERO,(def.height+.1)*scale_) # on the lid
	if pose=="shower":at.y=node_of(id).global_position.y+.11*scale_
	if pose=="hammock":at.y=node_of(id).global_position.y+.42*scale_
	if pose=="ride":at=node_of(id).global_transform*Vector3(0,.67,-.04)
	if pose=="bounce" and kind=="trampoline":
		at.y=node_of(id).global_position.y+.39*scale_
		pose="boing"
	if pose=="bath_balls":at.y=node_of(id).global_position.y+.24*scale_
	if pose in ["shower","bath"]:works.water_on(id)
	if pose=="bath":at.y=node_of(id).global_position.y+def.height*scale_*.60
	var along:=Basis(Vector3.UP,turn)*Vector3.BACK
	var back_to:=node_of(id).global_transform.affine_inverse()
	var known:={} # the bed is felt once every 4 cm
	main.room.perch(at,turn,pose,func(z:float)->float:
		var k:=roundi(z*25.)
		if not known.has(k):known[k]=surface(row,back_to*(at+along*k*.04)*Vector3(1,0,1),minf(at.y-node_of(id).global_position.y+.22,1.9)).y
		# Off the end of the bed there is nothing to rest on.
		return known[k] if known[k]>at.y-.3 else at.y-.3)
	if kind in ["swing","mooncradle","pony"] and pose in ["swing","hammock","ride"]:main.room.rock_with(node_of(id))
	if pose=="lie":
		say("Shh. Melody is dreaming")
		burst(at+Vector3(0,.5,0),"note",5)
		earn(1,"nap")
		story.nap()
	elif pose=="bath":
		say("Bubbles up to the ears")
		burst(at+Vector3(0,.35,0),"bubble",22)
	elif pose in ["bounce","boing"]:say("Boing!")
	elif pose=="shower":
		say(["La la la, bubbles everywhere","Behind the ears too","Warm rain, but indoors"].pick_random())
		earn(1,"clean")
	elif pose=="hammock":say("Sway, sway. Nothing to do today")
	elif pose=="ride":say("Giddy up, little pony!")
	elif pose=="bath_balls":
		say("Splash! But with balls")
		burst(at+Vector3(0,.3,0),"heart",18)

## A soft squash when furniture is touched, so nothing feels nailed down.
func jiggle(id:String)->void:
	var node:=node_of(id)
	if still() or main.editing or not is_instance_valid(node) or node.has_meta("jiggle"):return
	node.set_meta("jiggle",node.scale)
	var base:=node.scale
	var tween:=node.create_tween() # ends with the node
	tween.tween_method(func(k:float):
		if is_instance_valid(node):
			var wave:=sin(k*TAU*2.)*exp(-k*4.)*.055
			node.scale=base*Vector3(1.+wave*.7,1.-wave,1.+wave*.7),0.,1.,.5)
	tween.tween_callback(func():
		if is_instance_valid(node):
			node.scale=base
			node.remove_meta("jiggle"))

func _wash(id:String)->void:
	works.water_on(id)
	main.room.busy("paw_groom",3.)
	for i in 3:get_tree().create_timer(.4+i*.7).timeout.connect(func():
		burst(hero().global_position+Vector3(0,.5*tall(),0)+hero().global_basis.z.normalized()*.2*tall(),"bubble",9))
	say("Squeaky clean paws")
	earn(1,"clean")

# A sweet drops out of the slot, hops to her and gets eaten on the spot.
func _treat(id:String)->void:
	if has_node("Treat") or not is_instance_valid(node_of(id)):return
	var kinds:=["sweet"] if Catalog.get_def(row_of(id).catalog).get("kind","")=="candy" else ["sweet","drink","bake"]
	var dish:String=Things.DISHES.keys().filter(func(d):return Things.DISHES[d][1] in kinds and life.knows(d)).pick_random()
	var from:Vector3=node_of(id).global_transform*Works.More.SPOTS[Catalog.get_def(row_of(id).catalog).kind].slot
	var d:=piece("dish_"+dish)
	d.name="Treat"
	add_child(d)
	main.sound.feedback("place",true,1.4)
	var tween:=create_tween()
	tween.tween_method(func(k:float):
		var to:=hero().global_position+Vector3(0,.4*tall(),0)+hero().global_basis.z.normalized()*.3*tall()
		d.global_position=from.lerp(to,smoothstep(.35,1.,k))+Vector3(0,sin(PI*clampf((k-.35)/.65,0.,1.))*.45+absf(sin(k*18.))*.05*(1. if k<.35 else 0.),0)
		d.scale=Vector3.ONE*minf(1.,.3+k*3.)
		d.rotation.y=k*TAU,0.,1.,1.5)
	tween.tween_callback(func():
		d.queue_free()
		_taste(dish))

func _gift(id:String)->void:
	var row:=row_of(id)
	if row.is_empty():return
	var kinds:=Things.TOYS.keys()
	var at:=_middle(id,1.05)
	for i in 3 if Catalog.get_def(row.catalog).get("kind","")=="ballpit" else 1:
		if not toys.add("ball" if Catalog.get_def(row.catalog).get("kind","")=="ballpit" else kinds.pick_random(),at,Vector3(randf_range(-.9,.9),2.4,randf_range(.4,1.4))):return
	main.room.play_emote("cheer")
	say("Catch!")

func _slide(id:String,times:int)->void:
	var row:=row_of(id)
	if row.is_empty():return
	var node:=node_of(id)
	main.room.perch(node.global_transform*Vector3(0,.10,-.95),deg_to_rad(float(row.yaw)),"climb")
	_ride={"id":id,"t":0.,"times":times}

const RIDE := 3.3
## Up the steps, a moment at the top, and down the chute.
func _ride_on(dt:float)->void:
	if main.room.perched() not in ["climb","sit","kick"] or row_of(_ride.id).is_empty():
		_ride={}
		return
	var node:=node_of(_ride.id)
	var was:float=_ride.t
	_ride.t+=dt
	var t:float=_ride.t
	var at:Vector3
	if t<1.3:
		var k:=t/1.3
		at=Vector3(0,lerpf(.0,1.02,k)+(0. if still() else absf(sin(k*PI*5.))*.04),lerpf(-1.02,-.62,smoothstep(.2,1.,k)))
	elif t<1.9:at=Vector3(0,1.04,-.55)
	else:
		var k:=pow(clampf((t-1.9)/(RIDE-1.9),0.,1.),1.7)
		at=Vector3(0,.15+.88*(1.-smoothstep(0.,1.,k)),lerpf(-.42,.98,k))
	if was<1.3 and t>=1.3:
		main.room.perch(node.global_transform*at,deg_to_rad(float(row_of(_ride.id).yaw)),"kick")
		say("Ready?")
	if was<1.9 and t>=1.9:say("Wheee!")
	main.room.perch_to(node.global_transform*at)
	if t<RIDE:return
	burst(hero().global_position+Vector3(0,.3,0),"star",16)
	main.sound.feedback("pet",true,1.5)
	_ride.times-=1
	if _ride.times>0:
		main.room.perch(node.global_transform*Vector3(0,.10,-1.02),deg_to_rad(float(row_of(_ride.id).yaw)),"climb")
		_ride.t=0.
		return
	_ride={}
	earn(1,"slide")

func _tune(id:String)->void:
	main.room.busy("knitting",6.)
	say("Melody plays the one she knows")
	var tune:=[0,0,7,7,9,9,7,-1,5,5,4,4,2,2,0]
	for i in tune.size():
		if tune[i]<0:continue
		get_tree().create_timer(.3+i*.36).timeout.connect(func():
			main.sound.note(pow(2.,tune[i]/12.))
			if i%2==0:burst(_middle(id,1.05),"note",2))
	earn(1,"tune")

func _stars(id:String)->void:
	if not main.room.busy("tiptoe_peek",4.):main.room.play_emote("wave")
	var top:=_middle(id,1.)
	var sky:=[[0,0],[.35,.22],[.62,.10],[.95,.30],[1.2,.06],[1.05,-.28],[.70,-.22]]
	for i in sky.size():
		get_tree().create_timer(.25*i).timeout.connect(func():
			burst(top+Vector3(sky[i][0]-.6,.75+sky[i][1],0),"star",7)
			main.sound.note(1.+i*.14))
	say(["That one is the Great Teapot","Look, the Sleeping Cat","A shooting star! Quick, a wish","The Little Bow is out tonight"].pick_random())
	earn(1,"wish")

func _rummage(id:String)->void:
	if not main.room.busy("tiptoe_peek",3.):main.room.play_emote("wave")
	var find:String=Things.FINDS.pick_random()
	burst(_middle(id,1.),"star",10)
	say("Found "+find)
	if find not in store.data.kept:
		store.data.kept.append(find)
		earn(2,"find")

func _wish(id:String)->void:
	if not main.room.play_emote("heart_hands"):main.room.play_emote("wave")
	burst(_middle(id,1.),"star",20)
	say(["The coin blinked. Good sign.","The water says: soon.","Plip. That one will come true.","A wish for cake is still a wish."].pick_random())
	earn(1,"wish")

# --- garden ----------------------------------------------------------------
func sow(id:String,crop:String)->void:
	world().plots[key(id)]={"c":crop,"s":0,"w":0}
	store.dirty=true
	refresh_soon()

## One tap does what the plant needs next.
func tend(id:String)->void:
	var plot:=store.grow(store_plot(id),now())
	if plot.is_empty():return
	var at:=hero().global_position+Vector3(0,.4,0)
	for c in decor.get_children():
		if c.get_meta("plot","")==id:at=c.global_position+Vector3(0,.3,0)
	main.room.face_point(at)
	if plot.s==3:
		pick(plot)
		world().plots.erase(key(id))
		burst(at,"leaf",12)
	elif store.thirsty(plot):
		water(plot)
		_can(at)
	else:say("%s is growing. %d seconds"%[Things.CROPS[plot.c][0],maxi(1,Things.CROPS[plot.c][2]-(now()-plot.w))])
	refresh_soon()

## A real watering can floats in, tips over the plant and leaves.
func _can(at:Vector3)->void:
	if has_node("Can"):return
	var can:=piece("tool_can")
	can.name="Can"
	add_child(can)
	can.scale=Vector3.ONE*1.5
	var side:=main.rig.global_basis.x*.34 as Vector3
	can.rotation.y=main.rig.global_rotation.y
	main.sound.water(.5)
	var tween:=can.create_tween()
	tween.tween_method(func(k:float):
		var in_:=smoothstep(0.,.2,k)*(1.-smoothstep(.85,1.,k))
		can.global_position=at+side+Vector3(0,.30+(1.-in_)*.5,0)
		can.scale=Vector3.ONE*maxf(.01,1.5*in_)
		can.rotation.z=.75*smoothstep(.2,.35,k)*(1.-smoothstep(.75,.85,k))
		if k>.3 and k<.8 and randf()<.45:burst(at+Vector3(0,.12,0),"drop",2),0.,1.,2.)
	tween.tween_callback(can.queue_free)

func water(plot:Dictionary)->void:
	plot.w=now()
	main.sound.feedback("place",true,1.3)
	say("%s drinks it all up"%Things.CROPS[plot.c][0])
	earn(0,"water")

func pick(plot:Dictionary)->int:
	var n:int=Things.CROPS[plot.c][3]
	store.add(store.data.basket,plot.c,n)
	main.sound.feedback("pet",true)
	say("Picked %d x %s"%[n,Things.CROPS[plot.c][0].to_lower()])
	earn(1,"harvest")
	return n

## Everything growing anywhere, in one go: drinks, or ripe crops into the basket.
func plants(ripe:bool)->Array:
	var out:=[]
	for bed in store.data.worlds.values().map(func(w):return w.plots)+[store.data.sill]:
		for k in (bed.keys() if bed is Dictionary else range(bed.size())):
			var plot:=store.grow(bed[k],now())
			if store.thirsty(plot) if not ripe else (not plot.is_empty() and plot.s==3):out.append([bed,k])
	return out

func care(ripe:bool)->int:
	var list:=plants(ripe)
	for spot in list:
		var plot:Dictionary=spot[0][spot[1]]
		if ripe:
			store.add(store.data.basket,plot.c,Things.CROPS[plot.c][3])
			earn(1,"harvest")
			if spot[0] is Dictionary:spot[0].erase(spot[1])
			else:spot[0][spot[1]]={}
		else:
			plot.w=now()
			earn(0,"water")
	if not list.is_empty():
		main.sound.feedback("pet",true)
		burst(hero().global_position+Vector3(0,tall(),0),"leaf" if ripe else "drop",16)
	store.dirty=true
	refresh_soon()
	return list.size()

## The same seeds again in every empty pot on the sill.
func replant()->int:
	var n:=0
	for i in store.data.sill.size():
		if store.data.sill[i].is_empty():
			store.data.sill[i]={"c":store.data.last.get("seed",Things.CROPS.keys()[0]),"s":0,"w":now()}
			n+=1
	store.dirty=true
	return n

func _water_all(id:String)->void:
	var n:=0
	for k in world().plots:
		if k.begins_with("%d:"%room_index()) and store.thirsty(store.grow(world().plots[k],now())):
			world().plots[k].w=now()
			n+=1
			earn(0,"water")
	burst(_middle(id),"drop",16)
	main.room.play_emote("offer_flower")
	say("Watered %d"%n if n>0 else "The leaves are happy already")
	refresh_soon()

# --- food ------------------------------------------------------------------
func cooked(id:String,stars:int)->void:
	store.add(store.data.pantry,id)
	store.data.stars[id]=maxi(stars,int(store.data.stars.get(id,0)))
	if not store.data.free_cook:
		for need in Things.DISHES[id][4]:store.add(store.data.basket,need,-1)
	if not Things.Brew.LIST.has(id):store.data.last.dish=id
	earn(stars,"cook")

func lacking(id:String)->Array:
	return [] if store.data.free_cook else Things.DISHES[id][4].filter(func(n):return int(store.data.basket.get(n,0))<1)

func eat(id:String)->void:
	if int(store.data.pantry.get(id,0))<1:return
	store.add(store.data.pantry,id,-1)
	_taste(id)

func _taste(id:String)->void:
	if is_instance_valid(_held):_held.queue_free()
	_held=piece("dish_"+id)
	_held.scale=Vector3.ONE*tall()
	add_child(_held)
	_held_from=3.4
	_held_left=_held_from
	_follow_held()
	if not main.room.perched().is_empty():pass
	elif not main.room.play_emote("nod_yes"):main.room.play_emote("wave")
	burst(hero().global_position+Vector3(0,.8*tall(),0),"steam" if Things.DISHES[id][1] in ["drink","cafe","remedy"] else "crumb",9)
	if Things.Brew.LIST.has(id):
		var fx:Dictionary=Things.Brew.LIST[id].fx
		magic.sip(magic.targets()[0],fx,22. if Things.DISHES[id][1]=="potion" else 14.)
		say(Things.Brew.says(fx))
	else:say(Things.DISHES[id][2])
	main.sound.feedback("pet",true)
	earn(1,"eat")

func serve(id:String,item:String)->bool:
	var row:=row_of(item)
	if row.is_empty() or int(store.data.pantry.get(id,0))<1:return false
	var list:Array=world().served.get_or_add(key(item),[])
	if list.size()>=4:
		say("The table is full")
		return false
	list.append(id)
	store.add(store.data.pantry,id,-1)
	store.dirty=true
	refresh()
	main.sound.feedback("place",true)
	return true

func take_dish(item:String,index:int)->void:
	var list:Array=world().served.get(key(item),[])
	if index>=list.size():return
	var id:String=list[index]
	list.remove_at(index)
	if list.is_empty():world().served.erase(key(item))
	refresh_soon()
	_taste(id)

func _follow_held()->void:
	if not is_instance_valid(_held):return
	var me:=hero().global_transform
	var bob:=0. if still() else sin(_clock*6.)*.012
	_held.global_position=me.origin+me.basis.z.normalized()*.34*tall()+Vector3(0,float(hero().get_meta("lift",0.))+(.36+bob)*tall(),0)
	_held.scale=Vector3.ONE*tall()*clampf(_held_left/_held_from*1.4,.05,1.)

# --- small company ---------------------------------------------------------
func _scatter_dust()->void:
	var rng:=RandomNumberGenerator.new()
	rng.seed=store.data.day*31+room_index()
	for n in 3-mini(3,store.data.dust):
		for tries in 30:
			var foot:Rect2=main.placement.footprint.grow(-.5)
			var p:=Vector2(rng.randf_range(foot.position.x,foot.end.x),rng.randf_range(foot.position.y,foot.end.y))
			if not main.room._free(p):continue
			_put(piece("thing_dust"),Vector3(p.x,0,p.y),{"dust":true})
			break

func _catch_dust(n:Node3D)->void:
	burst(n.global_position+Vector3(0,.12,0),"steam",12)
	n.remove_meta("dust")
	n.hide()
	store.data.dust+=1
	main.sound.feedback("pet",true,1.4)
	say("Got one! It was softer than it looked")
	earn(1,"dust")

func set_chick(on:bool)->void:
	store.data.chick=on
	store.dirty=true
	refresh()

func _place_chick()->void:
	_chick=null
	if not store.data.chick:return
	_chick=piece("thing_chick")
	_chick.scale=Vector3.ONE*1.15
	_put(_chick,hero().position+Vector3(.4,0,.2),{"chick":true})

func start_seek()->void:
	var spots:=rows().filter(func(r):return Catalog.get_def(r.catalog).height*float(r.scale)>.3)
	if spots.size()<3:
		say("Add a few more things to hide behind first")
		return
	seeking={"id":spots.pick_random().id,"tries":6}
	main.room.play_emote("peekaboo")
	say("The chick is hiding! Tap where you think it is")
	changed.emit()

func _look_in(row:Dictionary)->void:
	main.room.face_point(node_of(row.id).global_position)
	if row.id==seeking.id or not is_instance_valid(node_of(seeking.id)):
		var c:=piece("thing_chick")
		c.scale=Vector3.ONE*1.6
		_put(c,_middle(row.id,1.)-main.room.global_position,{})
		burst(_middle(row.id,1.),"feather",14)
		get_tree().create_timer(3.).timeout.connect(func():
			if is_instance_valid(c):c.queue_free())
		say("Peep! You found it")
		cheer()
		seeking={}
		earn(3,"game")
		return
	seeking.tries-=1
	burst(_middle(row.id,1.),"steam",5)
	main.sound.feedback("select",false,.9)
	if seeking.tries<=0:
		say("It was behind the "+Catalog.get_def(row_of(seeking.id).catalog).name.to_lower())
		seeking={}
		changed.emit()
		return
	var away:=node_of(row.id).global_position.distance_to(node_of(seeking.id).global_position)
	say(("Hot! Very close" if away<1.2 else ("Warm" if away<2.4 else "Cold"))+". %d looks left"%seeking.tries)

# --- sparkle ---------------------------------------------------------------
func burst(at:Vector3,kind:String,amount:int)->void:
	if DisplayServer.get_name()=="headless":return
	var spec:Array=PARTICLES.get(kind,PARTICLES.star)
	var p:=CPUParticles3D.new()
	var shape:=Props.sprite(spec[0],Color(spec[1]),1.)
	p.mesh=shape.get_child(0).mesh
	shape.free()
	p.one_shot=true
	p.emitting=true
	p.amount=maxi(1,amount/(3 if still() else 1))
	p.lifetime=1.3
	p.explosiveness=.85
	p.direction=Vector3.UP
	p.spread=70.
	var falls:=kind in ["crumb","drop","petal","leaf","leaves","feather"]
	p.initial_velocity_min=.35 if not still() else .02
	p.initial_velocity_max=1.0 if not still() else .05
	p.gravity=Vector3(0,-2.2 if falls else .25,0)
	p.emission_shape=CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius=.16
	p.angle_max=40.
	p.scale_amount_min=.03
	p.scale_amount_max=.065
	var fade:=Curve.new()
	fade.add_point(Vector2(0,.2))
	fade.add_point(Vector2(.15,1.))
	fade.add_point(Vector2(.6,.9))
	fade.add_point(Vector2(1,0))
	p.scale_amount_curve=fade
	add_child(p)
	p.global_position=at
	p.finished.connect(p.queue_free)

# --- every frame -----------------------------------------------------------
func _process(dt:float)->void:
	_clock+=dt
	_door_wait=maxf(0.,_door_wait-dt)
	if not _ride.is_empty():_ride_on(dt)
	if is_instance_valid(_held):
		_held_left-=dt
		if _held_left<=0.:_held.queue_free()
		else:_follow_held()
	if is_instance_valid(_chick):
		var goal:=hero().position-hero().basis.z.normalized()*.42*tall()+hero().basis.x.normalized()*.34*tall()
		goal.y=0
		var to:=goal-_chick.position
		to.y=0
		if to.length()>.05:
			_chick.position+=to*minf(1.,dt*2.6)
			if to.length()>.15:_chick.rotation.y=lerp_angle(_chick.rotation.y,atan2(to.x,to.z),minf(1.,dt*8.))
		_chick.position.y=0. if still() or to.length()<.15 else absf(sin(_clock*11.))*.07
	_tick-=dt
	if _tick<=0.:
		_tick=1.
		if store.today(_today()):_refresh_due=true
		for plots in [world().plots.values(),store.data.sill]:
			for plot in plots:
				if plot.is_empty():continue
				var was:int=plot.s
				if store.grow(plot,now()).s!=was:
					store.dirty=true
					_refresh_due=true
		if store.data.time=="clock":relight()
		weather.tick()
		main.sound.set_tune(tune())
	if _refresh_due:refresh()
	_save_in-=dt
	if _save_in<=0.:
		_save_in=4.
		toys.remember()
		store.save()

func _exit_tree()->void:
	toys.remember()
	if store:store.save()

## In the walking views, pushing on through an open door goes to the next room.
func walk_through(motion:Vector2)->bool:
	if town.on() or _door_wait>0. or motion.length()<.2 or main.shell==null or main.cottage.is_empty():return false
	var me:=Vector2(hero().position.x,hero().position.z)
	var foot:Rect2=main.placement.footprint
	for side in 4:
		var out:=Vector2(House.SIDES[side])
		var edge:=absf(out.x)*foot.size.x*.5+absf(out.y)*foot.size.y*.5
		if (me-foot.get_center()).dot(out)<edge-.66 or absf((me-foot.get_center()).dot(out.orthogonal()))>.62 or motion.normalized().dot(out)<.6:continue
		var next:=House.neighbor(main.cottage,room_index(),side)
		if next<0:continue
		_door_wait=1.2
		var turned:int=int(main.cottage.rooms[room_index()].rotation)
		var back:=(side+turned+2-int(main.cottage.rooms[next].rotation)+8)%4
		if not main.go_to_room(next):return false
		var inside:=Vector2(House.SIDES[back])
		foot=main.placement.footprint
		var deep:=absf(inside.x)*foot.size.x*.5+absf(inside.y)*foot.size.y*.5
		for step in [.75,.95,1.2,1.5]:
			if main.room.place(foot.get_center()+inside*(deep-step),atan2(-inside.x,-inside.y)):break
		main.rig.look_along(atan2(-inside.x,-inside.y))
		return true
	return false
