extends RefCounted
## Food, garden, fish, hearts, notebook and paintings. Kept beside the worlds,
## never inside them, so a world file still opens in older versions.
const Frames := preload("res://play/frame_data.gd")
const Things := preload("res://play/things.gd")
const Pets := preload("res://play/pets_data.gd")
const Weather := preload("res://play/weather.gd")
const Magic := preload("res://play/magic_data.gd")
const Story := preload("res://play/story_data.gd")
const Town := preload("res://play/town_data.gd")
const Shop := preload("res://play/shop_data.gd")
const Jobs := preload("res://play/jobs_data.gd")
const Mail := preload("res://play/mail_data.gd")
const Fest := preload("res://play/festival_data.gd")
const Sound := preload("res://core/cozy_sound.gd")
const SILL := 6
const PAGES := 24
var root := "user://play/"
var data := {}
var pages: Array = []
var dirty := false
var pages_dirty := false
const Arcade := preload("res://play/arcade_data.gd")
const Craft := preload("res://play/craft_data.gd")
const Secret := preload("res://play/secret_data.gd")
const Atelier := preload("res://scene/atelier_actor.gd")

func _init(folder:="user://play/")->void:
	root=folder
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(root+"gallery"))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(root+"prints"))
	Atelier.prints=root+"prints/"
	data=_clean(_read("play.json"))
	pages=_clean_pages(_read("notebook.json").get("pages",[]))

static func _whole(v:Variant,low:=0,high:=99999)->int:
	return clampi(int(v),low,high) if v is int or (v is float and is_finite(v)) else low

static func _dict(v:Variant)->Dictionary:return v if v is Dictionary else {}
static func _list(v:Variant)->Array:return v if v is Array else []

static func _counts(raw:Variant,known:Dictionary,high:=99999)->Dictionary:
	var out:={}
	for id in _dict(raw):
		if known.has(id) and _whole(raw[id])>0:out[id]=_whole(raw[id],0,high)
	return out

static func _plot(raw:Variant)->Dictionary:
	var p:=_dict(raw)
	return {"c":p.c,"s":_whole(p.get("s"),0,3),"w":_whole(p.get("w"),0,1<<40)} if Things.CROPS.has(p.get("c","")) else {}

# Anything unreadable falls back to a fresh value; a bad file never stops play.
static func _clean(raw:Dictionary)->Dictionary:
	var crops:=Things.CROPS.duplicate()
	crops["fish"]=true
	var out:={"hearts":_whole(raw.get("hearts")),"pantry":_counts(raw.get("pantry"),Things.DISHES),"stars":_counts(raw.get("stars"),Things.DISHES,3),
		"basket":_counts(raw.get("basket"),crops),"fish":_counts(raw.get("fish"),Things.FISH),"best":{},"sill":[],"worlds":{},
		"day":_whole(raw.get("day")),"counts":{},"claimed":[],"dust":_whole(raw.get("dust"),0,9),"letter":_whole(raw.get("letter")),"kept":[],
		"time":raw.get("time") if raw.get("time") in ["clock","day","sunset","night"] else "day",
		"size":raw.get("size") if raw.get("size") in ["small","cozy","big"] else "cozy","chick":raw.get("chick")==true,
		"weather":raw.get("weather") if Weather.KINDS.has(raw.get("weather")) else "auto","season":raw.get("season") if Weather.SEASONS.has(raw.get("season")) else "auto",
		"garland":raw.get("garland")!=false,"routine":raw.get("routine")==true,"music":raw.get("music") if raw.get("music") is String and (Sound.TUNES.has(raw.music) or raw.music in ["off","mix"] or raw.music in Sound.Songs.all()) else "auto","songs_off":Sound.Songs.all().filter(func(id):return raw.get("songs_off") is Array and id in raw.songs_off),"friends":{}}
	out.spent=_whole(raw.get("spent"),0,out.hearts)
	for key in ["owned","stock"]:
		out[key]=[]
		for id in _list(raw.get(key)):
			if (Shop.known(id) if key=="owned" else Shop.all().has(id)) and id not in out[key]:out[key].append(id)
	out.stock_day=_whole(raw.get("stock_day"))
	out.trail=raw.get("trail") if raw.get("trail") is String and "trail:"+str(raw.get("trail")) in out.owned else ""
	out.left=raw.get("left")==true
	out.free_cook=raw.get("free_cook") is bool and raw.free_cook
	out.cured=_counts(raw.get("cured"),Things.Brew.LIST)
	out.fishlen=_counts(raw.get("fishlen"),Things.FISH,999)
	out.loot=_counts(raw.get("loot"),Things.Brew.TREASURES)
	out.bait=raw.get("bait") if Things.Brew.BAITS.has(raw.get("bait")) else "bread"
	out.large=raw.get("large")==true
	out.backup_day=_whole(raw.get("backup_day"))
	out.used={}
	for id in _dict(raw.get("used")):out.used[str(id)]=_whole(raw.used[id])
	out.last={}
	for id in ["dish","treat","seed"]:
		var was:Variant=_dict(raw.get("last")).get(id)
		if {"dish":Things.DISHES,"treat":Pets.TREATS,"seed":Things.CROPS}[id].has(was):out.last[id]=was
	out.pets={}
	for id in _dict(raw.get("pets")):
		if Pets.LIST.has(id):out.pets[id]=_pet(id,_dict(raw.pets[id]))
	out.pet=raw.get("pet") if raw.get("pet") is String and out.pets.has(raw.get("pet")) else ""
	for id in _dict(raw.get("best")):out.best[str(id)]=_whole(raw.best[id])
	for id in _dict(raw.get("counts")):out.counts[str(id)]=_whole(raw.counts[id])
	for id in _dict(raw.get("friends")):
		if _whole(raw.friends[id])>0:out.friends[str(id)]=_whole(raw.friends[id])
	# Tea guests from before the town was built already know her.
	out.bond=_counts(raw.get("bond",raw.get("friends")),Town.NEIGHBORS,999)
	out.finds={}
	for id in _dict(raw.get("finds")):
		if Town.known(id) and _whole(raw.finds[id])>0:out.finds[id]=_whole(raw.finds[id])
	out.places=Town.PLACES.keys().filter(func(id):return id in _list(raw.get("places")))
	# The wand, the secret rooms she has been in, and a bit for every glimmer.
	out.doors=Magic.ROOMS.keys().filter(func(id):return id in _list(raw.get("doors")))
	out.glimmers={}
	for id in Magic.ROOMS:
		var caught:=_whole(_dict(raw.get("glimmers")).get(id,0),0,(1<<Magic.GLIMMERS)-1)
		if caught>0:out.glimmers[id]=caught
	var held:=_dict(raw.get("wand"))
	out.wand={"id":held.get("id") if Magic.WANDS.has(held.get("id")) else "star","spell":held.get("spell") if Magic.SPELLS.has(held.get("spell")) else "float","tints":{}}
	for id in _dict(held.get("tints")):
		if Magic.WANDS.has(id) and Craft.colours(str(held.tints[id])+",1"):out.wand.tints[id]=held.tints[id]
	out.tastes=Town.NEIGHBORS.keys().filter(func(id):return id in _list(raw.get("tastes")))
	# Who is awake in the sleepy garden, this chapter's two tasks, and every dream's stars.
	var tale:=_dict(raw.get("story"))
	var ticks:=_list(tale.get("done"))
	out.story={"woken":_whole(tale.get("woken"),0,Story.CHAPTERS.size()),"done":range(2).map(func(i):return _whole(ticks[i],0,1) if i<ticks.size() else 0),"bits":_whole(tale.get("bits"),0,31)}
	out.dreams={}
	for id in Story.DREAMS:
		var best:=_whole(_dict(raw.get("dreams")).get(id,0),0,3)
		if best>0:out.dreams[id]=best
	out.tickets=_whole(raw.get("tickets"))
	out.calm=raw.get("calm") is bool and raw.calm
	out.dev=raw.get("dev") is bool and raw.dev
	out.hard=_whole(raw.get("hard",1),0,2)
	out.fair={}
	for id in Arcade.GAMES:
		var won:=_list(_dict(raw.get("fair")).get(id)).slice(0,Arcade.LEVELS).map(func(n):return _whole(n,1,3))
		if not won.is_empty():out.fair[id]=won
	# Made by hand: what is on the shelf, how often each was made, secret dishes, sales.
	out.made=[]
	for m in _list(raw.get("made")).slice(0,Craft.MAX+Things.TOYS_MAX):
		if m is Dictionary and Craft.known(m.get("k")) and Craft.colours(m.get("c")):out.made.append({"k":m.k,"c":m.c})
	out.crafted={}
	for k in _dict(raw.get("crafted")):
		if Craft.known(k) and _whole(raw.crafted[k])>0:out.crafted[k]=_whole(raw.crafted[k])
	out.secrets=Secret.LIST.keys().filter(func(id):return id in _list(raw.get("secrets")))
	out.sold=_whole(raw.get("sold"))
	out.jobs=_counts(raw.get("jobs"),Jobs.JOBS)
	out.fests=_counts(raw.get("fests"),Fest.DAYS)
	out.cafe={}
	for slot in Jobs.DECOR:
		if _dict(raw.get("cafe")).get(slot) in Jobs.choices(slot,Jobs.rank(int(out.jobs.get("cafe",0)))):out.cafe[slot]=raw.cafe[slot]
	out.post={}
	for key in _dict(raw.get("post")):
		if str(key).begins_with("l:") and Mail.LETTERS.has(key.substr(2)) or str(key).begins_with("r:") and Mail.RECIPES.has(key.substr(2)):out.post[key]=_whole(raw.post[key],0,2)
	out.helped=[]
	for i in _list(raw.get("helped")):
		if _whole(i,-1)>=0 and _whole(i)<Mail.FAVORS.size() and _whole(i) not in out.helped:out.helped.append(_whole(i))
	out.favors=[]
	for f in _list(raw.get("favors")).slice(0,5):
		var i:=_whole(_dict(f).get("i",-1),-1)
		if i>=0 and i<Mail.FAVORS.size() and i not in out.helped and not out.favors.any(func(g):return g.i==i):out.favors.append({"i":i,"n":_whole(f.get("n"),0,99)})
	out.hidden={"day":_whole(_dict(raw.get("hidden")).get("day",-1),-1)}
	for id in Town.PLACES:
		if _dict(raw.get("hidden")).has(id):out.hidden[id]=Town.finds(id).filter(func(f):return f in _list(raw.hidden[id]))
	for n in _list(raw.get("claimed")):out.claimed.append(_whole(n))
	for line in _list(raw.get("kept")):
		if line in Things.FINDS and line not in out.kept:out.kept.append(line)
	for i in SILL:out.sill.append(_plot(_list(raw.get("sill"))[i] if i<_list(raw.get("sill")).size() else {}))
	for id in _dict(raw.get("worlds")):
		var w:=_dict(raw.worlds[id])
		var mine:={"plots":{},"served":{},"hung":[],"dark":{},"on":{},"toys":[],"snow":{}}
		for key in _dict(w.get("plots")):
			if not _plot(w.plots[key]).is_empty():mine.plots[str(key)]=_plot(w.plots[key])
		for key in _dict(w.get("served")):
			var list:=_list(w.served[key]).filter(func(d):return Things.DISHES.has(d)).slice(0,4)
			if not list.is_empty():mine.served[str(key)]=list
		for h in _list(w.get("hung")):
			if h is Dictionary and h.get("file") is String and str(h.file).is_valid_filename() and h.get("at") is Array and h.at.size()==2 and h.at.all(func(n):return n is float or n is int):
				mine.hung.append({"file":h.file,"room":_whole(h.get("room")),"wall":"left" if h.get("wall")=="left" else "back","at":[float(h.at[0]),float(h.at[1])],"item":str(h.get("item",""))})
				if h.get("look") is Dictionary:mine.hung[-1].look=Frames.clean(h.look)
		for key in _dict(w.get("snow")):mine.snow[str(key)]=_whole(w.snow[key],0,2)
		for key in _dict(w.get("dark")):mine.dark[str(key)]=true
		for key in _dict(w.get("on")):mine.on[str(key)]=w.on[key]==true
		for toy in _list(w.get("toys")).slice(0,Things.TOYS_MAX):
			# [kind, colour or nothing, room, x, y, z, turn]
			if toy is Array and toy.size()==7 and Things.TOYS.has(toy[0]) and toy[1] is String and toy.slice(2).all(func(n):return (n is float or n is int) and is_finite(n) and absf(n)<99.) and (not toy[0].begins_with("made_") or Craft.colours(toy[1])):mine.toys.append(toy)
		out.worlds[str(id)]=mine
	return out

static func _pet(id:String,raw:Dictionary)->Dictionary:
	var out:={"name":str(raw.get("name","")).strip_edges().left(14),"bond":_whole(raw.get("bond")),"dyes":["","",""],"wear":{},"colours":{},"tricks":_counts(raw.get("tricks"),Pets.TRICKS,3),"fav":raw.get("fav")==true}
	if out.name.is_empty():out.name=Pets.LIST[id].call
	for i in 3:
		var hex:=str(_list(raw.get("dyes"))[i] if i<_list(raw.get("dyes")).size() else "")
		if hex.is_valid_html_color():out.dyes[i]=hex
	for slot in Pets.SLOTS:
		var kind:Variant=_dict(raw.get("wear")).get(slot)
		if Pets.WEAR.has(kind) and Pets.WEAR[kind][1]==slot:out.wear[slot]=kind
	for kind in _dict(raw.get("colours")):
		if Pets.WEAR.has(kind) and str(raw.colours[kind]).is_valid_html_color():out.colours[kind]=str(raw.colours[kind])
	return out

static func _clean_pages(raw:Variant)->Array:
	var out:=[]
	for i in PAGES:
		var p:=_dict(_list(raw)[i] if i<_list(raw).size() else {})
		var page:={"text":str(p.get("text","")).left(4000),"paper":_whole(p.get("paper"),0,4),"marks":[]}
		for m in _list(p.get("marks")):
			# [kind, colour, width, x, y, x, y, ...]
			if m is Array and m.size()>=5 and m.size()%2==1 and m[0] is String and m[1] is String and m.slice(2).all(func(n):return n is float or n is int):page.marks.append(m)
		out.append(page)
	return out

func _read(name:String)->Dictionary:
	for path in [root+name,root+name+".bak"]:
		if not FileAccess.file_exists(path):continue
		var parser:=JSON.new()
		if parser.parse(FileAccess.get_file_as_string(path))==OK and parser.data is Dictionary:return parser.data
	return {}

func _write(name:String,value:Dictionary)->bool:
	var path:=root+name
	var file:=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if file==null:return false
	file.store_string(JSON.stringify(value))
	file.flush()
	var good:=file.get_error()==OK
	file.close()
	if not good:return false
	if FileAccess.file_exists(path):DirAccess.copy_absolute(path,path+".bak")
	return DirAccess.rename_absolute(path+".tmp",path)==OK

func save()->bool:
	if dirty and _write("play.json",data):dirty=false
	if pages_dirty and _write("notebook.json",{"pages":pages}):pages_dirty=false
	return not dirty and not pages_dirty

func world(id:String)->Dictionary:
	if not data.worlds.has(id):data.worlds[id]={"plots":{},"served":{},"hung":[],"dark":{},"on":{},"toys":[],"snow":{}}
	return data.worlds[id]

static func add(bag:Dictionary,id:String,by:=1)->void:
	bag[id]=int(bag.get(id,0))+by
	if bag[id]<=0:bag.erase(id)

# --- garden ----------------------------------------------------------------
## Brings a plot up to now. Stages 0 to 2 want water, stage 3 is ripe.
static func grow(plot:Dictionary,now:int)->Dictionary:
	if not plot.is_empty() and plot.w>0 and (now-plot.w>=Things.CROPS[plot.c][2] or now<plot.w-60):
		plot.s=mini(3,plot.s+1)
		plot.w=0
	return plot

static func thirsty(plot:Dictionary)->bool:return not plot.is_empty() and plot.s<3 and plot.w==0

# --- the heart shop -----------------------------------------------------------
## Hearts left to spend. The total only grows, so levels never drop.
var free:=false # the dev menu: everything costs nothing
func purse()->int:return 99999 if free else data.hearts-data.spent

func missing()->Array:return Shop.all().keys().filter(func(id):return id not in data.owned)

## Ten things a day, never one that is already hers.
func stock(day:int)->Array:
	if data.stock_day!=day:restock(day)
	return data.stock

func restock(day:int)->void:
	var left:=missing()
	left.shuffle()
	var fresh:=left.filter(func(id):return id not in data.stock)
	data.stock=(fresh+left.filter(func(id):return id in data.stock)).slice(0,Shop.DAILY)
	data.stock_day=day
	dirty=true

func pay(hearts:int)->bool:
	if free:return true
	if purse()<hearts:return false
	data.spent+=hearts
	dirty=true
	return true

func buy(id:String)->bool:
	if not Shop.all().has(id) or id in data.owned or not pay(Shop.all()[id].price):return false
	data.owned.append(id)
	return true

## A surprise she does not have yet, or "" when hearts or surprises run out.
func surprise()->String:
	var left:=missing()
	if left.is_empty() or not pay(Shop.BOX):return ""
	var id:String=left.pick_random()
	data.owned.append(id)
	return id

func has_print(id:String)->bool:return FileAccess.file_exists(root+"prints/"+id+".png")

## A drawing becomes cloth: the middle square of it, small enough for a dress.
func keep_print(image:Image,id:String)->bool:
	var side:=mini(image.get_width(),image.get_height())
	var cloth:=image.get_region(Rect2i((image.get_width()-side)/2,(image.get_height()-side)/2,side,side))
	cloth.resize(256,256,Image.INTERPOLATE_LANCZOS)
	cloth.convert(Image.FORMAT_RGB8)
	var good:=cloth.save_png(root+"prints/"+id+".png")==OK
	Atelier.forget_print(id)
	return good

func drop_print(id:String)->void:
	DirAccess.remove_absolute(root+"prints/"+id+".png")
	Atelier.forget_print(id)

func has_wear(spot:String,choice:String)->bool:
	if choice.begins_with("made_"):return data.crafted.has(choice.trim_prefix("made_"))
	if spot=="shared_print":return choice=="none" or has_print(choice)
	var id:=Shop.wear_id(spot,choice)
	return id.is_empty() or id in data.owned

# --- hearts and wishes -----------------------------------------------------
func level()->int:
	var l:=0
	while l<Things.LEVELS.size()-1 and data.hearts>=need(l+1):l+=1
	return l

static func need(l:int)->int:return 5*l*(l+1)

func today(day:int)->bool:
	if data.day==day:return false
	data.day=day
	data.counts={}
	data.claimed=[]
	data.dust=0
	dirty=true
	return true

func wishes()->Array:
	var out:=[]
	for k in 3:out.append((data.day*5+k*(1+data.day%3)*4+k)%Things.WISHES.size())
	for k in 3:
		while out.find(out[k])!=k:out[k]=(out[k]+1)%Things.WISHES.size()
	return out

## Counts one deed; returns the wishes it just completed.
func did(what:String)->Array:
	data.counts[what]=int(data.counts.get(what,0))+1
	dirty=true
	var done:=[]
	for i in wishes():
		var w:Array=Things.WISHES[i]
		if w[0]==what and data.counts[what]>=w[1] and i not in data.claimed:
			data.claimed.append(i)
			data.hearts+=5
			done.append(w[2])
	return done

# --- gallery ---------------------------------------------------------------
func gallery()->Array:
	var out:=Array(DirAccess.get_files_at(root+"gallery")).filter(func(f):return f.ends_with(".png") or f.ends_with(".jpg"))
	out.sort()
	out.reverse()
	return out

func keep_picture(image:Image,photo:=false)->String:
	var ext:="jpg" if photo else "png"
	var stamp:="%d_%03d"%[int(Time.get_unix_time_from_system()),Time.get_ticks_msec()%1000]
	var name:=stamp+"."+ext
	var serial:=0
	while FileAccess.file_exists(root+"gallery/"+name) or (photo and FileAccess.file_exists(root+"album/"+name)):
		serial+=1
		name="%s_%03d.%s"%[stamp,serial,ext]
	if (image.save_jpg(root+"gallery/"+name,.93) if photo else image.save_png(root+"gallery/"+name))!=OK:return ""
	if photo:_small(image,name)
	return name

## A small copy, so the gallery opens quickly.
func _small(image:Image,name:String)->void:
	var small:Image=image.duplicate()
	var k:=320./maxi(image.get_width(),image.get_height())
	if k<1.:small.resize(maxi(1,int(image.get_width()*k)),maxi(1,int(image.get_height()*k)),Image.INTERPOLATE_LANCZOS)
	DirAccess.make_dir_recursive_absolute(root+"gallery/small")
	var path:=root+"gallery/small/"+name
	var tmp:=path+".tmp"
	if small.save_jpg(tmp,.85)==OK and DirAccess.rename_absolute(tmp,path)==OK:return
	# The thumbnail is optional. Never show a stale, undecorated version.
	if FileAccess.file_exists(path):DirAccess.remove_absolute(path)
	if FileAccess.file_exists(tmp):DirAccess.remove_absolute(tmp)

## The same photo with other decorations. The old one stays until the new one is safe.
func change_picture(name:String,image:Image)->bool:
	if not name.is_valid_filename() or not name.ends_with(".jpg"):return false
	var path:=root+"gallery/"+name
	if image.save_jpg(path+".tmp",.93)!=OK or DirAccess.rename_absolute(path+".tmp",path)!=OK:return false
	_small(image,name)
	return true

func picture(name:String,small:=false)->ImageTexture:
	var image:=load_picture(name,small)
	return null if image==null else ImageTexture.create_from_image(image)

func load_picture(name:String,small:=false)->Image:
	if not name.is_valid_filename() or not FileAccess.file_exists(root+"gallery/"+name):return null
	var path:=root+"gallery/"+name
	if small:
		var thumb:=root+"gallery/small/"+name
		if FileAccess.file_exists(thumb) and FileAccess.get_size(thumb)>0:
			var preview:=Image.load_from_file(thumb)
			if preview!=null and not preview.is_empty():return preview
	if FileAccess.get_size(path)<=0:return null
	var image:=Image.load_from_file(path)
	return null if image==null or image.is_empty() else image

func drop_picture(name:String)->void:
	if not name.is_valid_filename():return
	DirAccess.remove_absolute(root+"gallery/"+name)
	if FileAccess.file_exists(root+"gallery/small/"+name):DirAccess.remove_absolute(root+"gallery/small/"+name)
	for w in data.worlds.values():w.hung=w.hung.filter(func(h):return h.file!=name)
	dirty=true
