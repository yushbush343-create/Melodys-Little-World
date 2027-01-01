extends Node3D
## The owner's secret menu: every cheat in one place. Saved things go through
## the same checks as real play; silly ones last until you stop them or quit.
const Store := preload("res://play/play_store.gd")
const Things := preload("res://play/things.gd")
const Shop := preload("res://play/shop_data.gd")
const Pets := preload("res://play/pets_data.gd")
const Town := preload("res://play/town_data.gd")
const Magic := preload("res://play/magic_data.gd")
const Jobs := preload("res://play/jobs_data.gd")
const Mail := preload("res://play/mail_data.gd")
const Fest := preload("res://play/festival_data.gd")
const Arcade := preload("res://play/arcade_data.gd")
const Secret := preload("res://play/secret_data.gd")
const Craft := preload("res://play/craft_data.gd")
const Story := preload("res://play/story_data.gd")
const Pet := preload("res://play/pet.gd")
const Atelier := preload("res://scene/atelier_actor.gd")
const KEY := "86728c4764e8d87e9b8a965ad24612098cd1c948fa8684eca8e7f78a4855e92b"
const POINT := "savepoint.json"
const TOP := 99999
# [name, save fields it fills]
const UNLOCKS := {"shop":["Heart shop and prizes",["owned"]],"pets":["Pets, tricks and friendship",["pets"]],"neighbors":["Neighbors, best friends",["bond","tastes"]],
	"places":["Town islands",["places"]],"finds":["Collection",["finds"]],"doors":["Secret rooms",["doors"]],"wands":["Glimmers, wands and spells",["glimmers"]],
	"jobs":["Jobs, top rank",["jobs"]],"favors":["Favors",["helped","favors"]],"mail":["Letters and recipes",["post"]],"fests":["Festivals",["fests"]],
	"fair":["Fair games, all levels",["fair"]],"secrets":["Secret recipes",["secrets"]],"crafts":["Handmade things",["crafted"]],
	"story":["Story friends awake",["story"]],"dreams":["Dream stars",["dreams"]],"kept":["Little treasures",["kept"]]}
const RAINS := {"heart":"Hearts","star":"Stars","petal":"Petals","bubble":"Bubbles","note":"Notes","sparkle":"Sparkles"}
var play:Node3D
var win:=false
var rain:=""
var glow:=false
var floating:=false
var _glow:=OmniLight3D.new()
var _t:=0.
var _drop:=0.
var _pets:Array=[]
var _twins:Array=[]
var _meter:CanvasLayer

func _ready()->void:
	_glow.omni_range=2.6
	_glow.light_energy=1.6
	_glow.hide()
	add_child(_glow)

func data()->Dictionary:return play.store.data
func open()->bool:return data().dev

func unlock(word:String)->bool:
	if word.strip_edges().sha256_text()!=KEY:return false
	data().dev=true
	if not has_point():make_point()
	_keep()
	return true

func lock()->void:
	calm_down()
	data().dev=false
	_keep()

func _keep()->void:
	play.store.dirty=true
	play.store.save()
	play.refresh_soon()
	play.changed.emit()

# --- a way back --------------------------------------------------------------
func has_point()->bool:return FileAccess.file_exists(play.store.root+POINT)
func make_point()->bool:return play.store._write(POINT,data())
func to_point()->bool:
	var was:Dictionary=play.store._read(POINT)
	if was.is_empty():return false
	_swap(Store._clean(was))
	return true

## Changes the whole save at once, with nothing of the old one still on stage.
func _swap(fresh:Dictionary)->void:
	if play.town.on():play.town.leave()
	fresh.dev=true
	play.store.data=fresh
	play.toys.refresh()
	play.set_size(fresh.size)
	play.pets._bring(fresh.pet)
	play.relight()
	_keep()

# --- hearts and things ----------------------------------------------------------
func hearts(n:int)->void:
	data().hearts=clampi(data().hearts+n,0,TOP)
	data().spent=mini(data().spent,data().hearts)
	_keep()
func tickets(n:int)->void:
	data().tickets=clampi(data().tickets+n,0,TOP)
	_keep()

func fill(what:String)->void:
	var d:=data()
	if what in ["pantry","all"]:
		for id in Things.DISHES:
			d.pantry[id]=99
			d.stars[id]=3
	if what in ["basket","all"]:
		for id in Things.CROPS:d.basket[id]=99
		d.basket.fish=99
	if what in ["fish","all"]:
		for id in Things.FISH:d.fish[id]=maxi(1,int(d.fish.get(id,0)))
		for id in Things.Brew.TREASURES:d.loot[id]=maxi(1,int(d.loot.get(id,0)))
	if what=="all":
		for id in Things.Brew.of("remedy"):d.cured[id]=maxi(1,int(d.cured.get(id,0)))
	if what in ["shelf","all"]:
		for id in Craft.CRAFTS:
			if d.made.size()<Craft.MAX:d.made.append({"k":"%s_%d"%[id,randi()%5],"c":"%s,%s,%s,3"%[Craft.PALETTE.pick_random(),Craft.PALETTE.pick_random(),Craft.PALETTE.pick_random()]})
	_keep()

func ripen()->int:
	var n:=0
	for plots in data().worlds.values().map(func(w):return w.plots.values())+[data().sill]:
		for p in plots:
			if p.is_empty() or p.s==3:continue
			p.s=3
			p.w=0
			n+=1
	_keep()
	return n

func grant_wishes()->void:
	for i in play.store.wishes():
		if i in data().claimed:continue
		data().claimed.append(i)
		data().hearts=mini(TOP,data().hearts+5)
	_keep()

## As if the clock had just struck midnight: wishes, shop, finds and dust.
func new_day()->void:
	data().day=-1
	play.store.today(play._today())
	data().hidden={"day":-1}
	play.store.restock(play._today())
	_keep()

# --- unlock and lock again ---------------------------------------------------------
func have(id:String)->Array: # [now, all]
	var d:=data()
	match id:
		"shop":return [d.owned.filter(func(o):return Shop.all().has(o)).size(),Shop.all().size()]
		"pets":return [d.pets.size(),Pets.LIST.size()]
		"neighbors":return [d.bond.size(),Town.NEIGHBORS.size()]
		"places":return [d.places.size(),Town.PLACES.size()]
		"finds":return [d.finds.size(),Town.PLACES.size()*15]
		"doors":return [d.doors.size(),Magic.ROOMS.size()]
		"wands":return [play.magic.total(),Magic.ROOMS.size()*Magic.GLIMMERS]
		"jobs":return [d.jobs.size(),Jobs.JOBS.size()]
		"favors":return [d.helped.size(),Mail.FAVORS.size()]
		"mail":return [d.post.size(),Mail.LETTERS.size()+Mail.RECIPES.size()]
		"fests":return [d.fests.size(),Fest.DAYS.size()]
		"fair":return [d.fair.values().reduce(func(a,l):return a+l.size(),0),Arcade.GAMES.size()*Arcade.LEVELS]
		"secrets":return [d.secrets.size(),Secret.LIST.size()]
		"crafts":return [d.crafted.size(),Craft.CRAFTS.size()*5]
		"story":return [d.story.woken,Story.CHAPTERS.size()]
		"dreams":return [play.story.stars(),Story.STARS]
	return [d.kept.size(),Things.FINDS.size()]

func give(id:String)->void:
	var d:=data()
	match id:
		"shop":
			for o in Shop.all():
				if o not in d.owned:d.owned.append(o)
			for g in Arcade.HUGS:_own("keep:hug_"+g)
			for g in Arcade.GAMES:_own("keep:cup_"+g)
			for f in Arcade.FURNITURE:_own("keep:"+f)
		"pets":
			for p in Pets.LIST:
				if not d.pets.has(p):d.pets[p]=Store._pet(p,{})
				d.pets[p].bond=maxi(d.pets[p].bond,Pets.bond_need(Pets.BONDS.size()))
				for t in Pets.TRICKS:d.pets[p].tricks[t]=3
		"neighbors":
			for n in Town.NEIGHBORS:d.bond[n]=999
			d.tastes=Town.NEIGHBORS.keys()
		"places":d.places=Town.PLACES.keys()
		"finds":
			for p in Town.PLACES:
				for f in Town.finds(p):d.finds[f]=maxi(1,int(d.finds.get(f,0)))
		"doors":d.doors=Magic.ROOMS.keys()
		"wands":
			for r in Magic.ROOMS:d.glimmers[r]=(1<<Magic.GLIMMERS)-1
		"jobs":
			for j in Jobs.JOBS:d.jobs[j]=maxi(Jobs.NEED[-1],int(d.jobs.get(j,0)))
		"favors":
			d.helped=range(Mail.FAVORS.size())
			d.favors=[]
		"mail":
			for l in Mail.LETTERS:_post("l:"+l)
			for r in Mail.RECIPES:_post("r:"+r)
		"fests":
			for f in Fest.DAYS:d.fests[f]=maxi(1,int(d.fests.get(f,0)))
		"fair":
			for g in Arcade.GAMES:
				var all:=[]
				for i in Arcade.LEVELS:all.append(3)
				d.fair[g]=all
		"secrets":d.secrets=Secret.LIST.keys()
		"crafts":
			for c in Craft.CRAFTS:
				for n in 5:d.crafted["%s_%d"%[c,n]]=maxi(1,int(d.crafted.get("%s_%d"%[c,n],0)))
		"story":chapter(Story.CHAPTERS.size())
		"dreams":
			for z in Story.DREAMS:d.dreams[z]=3
		"kept":d.kept=Array(Things.FINDS).duplicate()
	_keep()

func _own(id:String)->void:
	if Shop.known(id) and id not in data().owned:data().owned.append(id)
func _post(key:String)->void:
	if not data().post.has(key):data().post[key]=0

## Back to how a new player has it.
func take(id:String)->void:
	if id=="pets":play.pets.send_home()
	if id in ["story","doors","wands"] and play.town.on():play.town.leave()
	var fresh:=Store._clean({})
	for field in UNLOCKS[id][1]:data()[field]=fresh[field]
	if id=="shop":data().trail=""
	_keep()

func give_all()->void:
	for id in UNLOCKS:give(id)
	hearts(TOP)
	tickets(TOP)
	fill("all")

func chapter(n:int)->void:
	if play.town.on():play.town.leave()
	data().story={"woken":clampi(n,0,Story.CHAPTERS.size()),"done":[0,0],"bits":0}
	_keep()

## Ticks off both tasks of this chapter, so the friend can be woken for real.
func finish_tasks()->void:
	var t:Array=play.story.tasks()
	for i in t.size():
		if t[i][0]=="bits":data().story.bits=(1<<int(t[i][2]))-1
		else:data().story.done[i]=int(t[i][2])
	_keep()

# --- silly things ------------------------------------------------------------------
func room()->Node3D:return play.main.room
func size(tall:float)->void:
	room()._size=tall
	room()._mark_size()

func set_float(on:bool)->void:
	floating=on
	if not on:room().lift=0.
func set_glow(on:bool)->void:
	glow=on
	_glow.visible=on
func set_spells(on:bool)->void:
	play.magic.many=40 if on else 6
	play.magic.slow_end=8. if on else 1.

func toy_rain()->void:
	var at:Vector3=play.hero().global_position
	for i in Things.TOYS_MAX-play.world().toys.size():
		if not play.toys.add(Things.TOY_BOX.keys().pick_random(),at+Vector3(randf_range(-.7,.7),1.5+i*.08,randf_range(-.7,.7))):return

func clear_toys()->void:
	play.toys.tidy()

func fireworks()->void:
	for i in 10:
		var kind:String=RAINS.keys().pick_random()
		get_tree().create_timer(i*.35).timeout.connect(func():
			play.burst(play.hero().global_position+Vector3(randf_range(-1.2,1.2),randf_range(.9,2.),randf_range(-1.2,1.2)),kind,30)
			play.main.sound.note(pow(2.,[0,4,7,12].pick_random()/12.)))

## A ring of pets you do not even need to own, all dancing.
func parade(n:int)->void:
	for p in _pets:p.queue_free()
	_pets=[]
	var ids:=Pets.LIST.keys()
	ids.shuffle()
	for i in n:
		var p:=Pet.new(ids[i%ids.size()])
		add_child(p)
		p.scale=Vector3.ONE*play.pets.size_()
		_pets.append(p)

## Copies of Melody that copy her dance.
func twins(n:int)->void:
	for g in _twins:g.queue_free()
	_twins=[]
	if room()._atelier==null:return
	for i in n:
		var g:=Atelier.new()
		add_child(g)
		if not g.setup(room()._atelier.entry.id):
			g.queue_free()
			return
		_twins.append(g)

func meter(on:bool)->void:
	if on==(_meter!=null):return
	if not on:
		_meter.queue_free()
		_meter=null
		return
	_meter=CanvasLayer.new()
	_meter.layer=90
	var l:=Label.new()
	l.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP,Control.PRESET_MODE_MINSIZE,4)
	l.grow_horizontal=Control.GROW_DIRECTION_BOTH
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size",20)
	l.add_theme_color_override("font_outline_color",Color("#4a2033"))
	l.add_theme_constant_override("outline_size",7)
	_meter.add_child(l)
	add_child(_meter)
func metering()->bool:return _meter!=null
func short()->String:
	return "%d fps   %dk triangles   %d draws"%[Engine.get_frames_per_second(),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)/1000,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)]

func calm_down()->void:
	Engine.time_scale=1.
	play.store.free=false
	win=false
	rain=""
	room().zip=1.
	room().spring=1.
	room().ghost=false
	set_float(false)
	set_glow(false)
	set_spells(false)
	parade(0)
	twins(0)
	play.set_size(data().size)

func _process(dt:float)->void:
	_t+=dt
	if play.store.free and data().tickets<9999:data().tickets=9999
	if _meter and Engine.get_process_frames()%15==0:_meter.get_child(0).text=short()
	var her:Node3D=play.hero()
	if floating:room().lift=.55+(0. if play.still() else sin(_t*1.7)*.09)
	if glow:
		_glow.global_position=her.global_position+Vector3(0,play.tall()*.7,.5)
		_glow.light_color=Color.from_hsv(fmod(_t*.07,1.),.5,1.) # slow on purpose: nothing flashes
	_drop-=dt
	if rain!="" and _drop<=0.:
		_drop=.3
		play.burst(her.global_position+Vector3(randf_range(-1.2,1.2),randf_range(.8,1.8),randf_range(-1.2,1.2)),rain,12)
	for i in _pets.size():
		var p:Node3D=_pets[i]
		var turn:=TAU*i/_pets.size()+(0. if play.still() else _t*.25)
		p.global_position=her.global_position*Vector3(1,0,1)+Vector3(sin(turn),0,cos(turn))*1.05
		p.rotation.y=turn+PI
		if p.acting=="":p.act(Pets.TRICKS.keys().pick_random(),2.4)
	for i in _twins.size():
		var g:Node3D=_twins[i]
		var side:=(i/2+1)*.95*(1. if i%2 else -1.)
		g.global_position=her.global_position+her.global_basis.x.normalized()*side*play.tall()/1.3
		g.rotation.y=her.rotation.y
		g.scale=Vector3.ONE*play.tall()
		g.animate("dance",dt,0.,0.,fmod(_t+i*.12,4.),"happy",play.still())

func _exit_tree()->void:Engine.time_scale=1.
