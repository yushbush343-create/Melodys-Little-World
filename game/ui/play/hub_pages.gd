extends RefCounted
## The To do menu: an idea for right now, your most used things, groups, a
## search over everything, easier buttons and the backup file.
const Things := preload("res://play/things.gd")
const Shop := preload("res://play/shop_data.gd")
const Pets := preload("res://play/pets_data.gd")
const Fest := preload("res://play/festival_data.gd")
const Backup := preload("res://play/backup.gd")
const GROUPS := {"you":"For you","make":"Make","play":"Play","melody":"Melody","home":"Home"}
const ALSO := {"brew:bar":"drinks bartender juice mocktail soda shake mixing glass","brew:cafe":"coffee latte tea milk boba milktea espresso matcha cocoa drinks","brew:potion":"magic brew mixing cauldron effect witch","clinic":"herbs heal cure doctor patient sick medicine remedy nurse","fish":"sea pond lake river bait treasure catch","frames":"photo picture image draw wall upload phone hang portrait","gallery":"photo picture image","story":"chapters friends wake old yawn tree","dreams":"sleep nap night games stars","craft":"make sew knit pottery candle soap perfume lantern card sticker origami wood ring bracelet bow crown plush embroidery workshop","shelf":"handmade gifts place wear","prints":"draw clothes pattern fabric dress design","mixing":"secret recipe cauldron potion mix foods","stall":"sell shop market hearts","fair":"arcade games kart sled boat pet derby race picnic run dance snowball fishing contest musical chairs treasure dig golf bowling basketball ring toss archery soccer ping pong hockey claw balloon marble pinball coin duck stack sport tickets two players","prizes":"plush trophy cup tickets toys","town":"visit places island beach forest cafe travel map outside","neighbors":"friends birthday gift people","finds":"treasure book shells collect","jobs":"work shift barista baker cafe hearts","favors":"help quest task neighbor","days":"calendar event party christmas halloween new year birthday lantern","mail":"post recipe letter friend","cook:meal":"food recipe eat","pantry":"food eat snack","shop":"buy hearts store","outfits":"clothes dress wardrobe look","ease":"left handed large size settings","backup":"save restore copy file","weather":"rain snow season","time":"night lamp melody size","pets":"animal cat dog","photo":"camera picture"}
var s # the sheet
var idea:=0

func _init(sheet)->void:s=sheet

func show(page:String,arg:String)->void:call(page,arg)

func _go(row:Array)->void:
	var used:Dictionary=s.play.store.data.used
	used[row[1]]=int(used.get(row[1],0))+1
	s.play.store.dirty=true
	s.open(row[1])

func _card(row:Array)->Button:
	var data:Dictionary=s.play.store.data
	var note:=""
	match row[1]:
		"wishes":note="%d of 3 done"%data.claimed.size()
		"shop":note="%d hearts"%s.play.store.purse()
		"mail":note="%d new"%s.play.life.unread() if s.play.life.unread()>0 else ""
		"favors":note="%d of 5 taken"%data.favors.size() if not data.favors.is_empty() else ""
		"outfits":note="%d looks"%s.play.outfits.looks.size()
	return s.tile(s.art(row[2]),row[0],_go.bind(row),note)

func hub(tab:String)->void:
	if not GROUPS.has(tab):tab="you"
	var data:Dictionary=s.play.store.data
	var rows:Array=s.HUB.duplicate()
	var cards:=[]
	if tab=="you":
		# Most used first; ties keep the usual order.
		var order:={}
		for i in rows.size():order[rows[i][1]]=i
		rows.sort_custom(func(a,b):
			var ua:=int(data.used.get(a[1],0))
			var ub:=int(data.used.get(b[1],0))
			return ua>ub if ua!=ub else order[a[1]]<order[b[1]])
		for r in rows.slice(0,10):cards.append(_card(r))
	else:
		for r in rows:
			if r[3]==tab:cards.append(_card(r))
		if tab=="melody":cards.append(s.tile(s.art("thing_chick"),"Chick friend",func():
			s.play.set_chick(not data.chick)
			s.toast("The chick follows Melody" if data.chick else "The chick went home")))
	var grid:ScrollContainer=s.grid(cards)
	var tabs:=[]
	for g in GROUPS:tabs.append(s.btn(GROUPS[g],s._show_page.bind("hub:"+g),g==tab,76))
	var find:=LineEdit.new()
	find.placeholder_text="Find anything"
	find.clear_button_enabled=true
	find.max_length=30
	find.custom_minimum_size=Vector2(170,42)
	find.accessibility_name="Find anything"
	find.add_theme_font_override("font",s.FONT)
	find.add_theme_font_size_override("font_size",15)
	find.add_theme_color_override("font_color",s.INK)
	find.add_theme_color_override("font_placeholder_color",s.MUTED)
	find.add_theme_stylebox_override("normal",s._style(Color("#fffdf8"),s.THREAD,2,14,8))
	tabs.append(find)
	var hint:=_hint() if tab=="you" else null
	find.text_changed.connect(func(words:String):
		var flow:Node=grid.get_child(0)
		for c in flow.get_children():
			flow.remove_child(c)
			c.queue_free()
		if hint:hint.visible=words.strip_edges().is_empty()
		grid.scroll_vertical=0
		var found:=search(words) if not words.strip_edges().is_empty() else []
		for f in found:flow.add_child(s.tile(s.art(f[2]),f[0],s.open.bind(f[1]),f[3]))
		if words.strip_edges().is_empty():
			for r in s.HUB:
				if tab=="you" or r[3]==tab:flow.add_child(_card(r))
		elif found.is_empty():flow.add_child(s.text("Nothing by that name. Try one word, like cake or hat.",15)))
	var l:int=s.play.store.level()
	var to_go:String="" if l>=Things.LEVELS.size()-1 else ", %d hearts to the next"%(s.play.store.need(l+1)-data.hearts)
	s._fill("Things to do",Things.LEVELS[l]+to_go,s.column([s.line(tabs)]+([hint] if hint else [])+[grid]))

## [name, page, picture, what it is] for every word that matches.
func search(words:String)->Array:
	var out:=[]
	var want:=words.to_lower().strip_edges().split(" ",false)
	var fits:=func(name:String)->bool:return Array(want).all(func(w):return w in name.to_lower())
	for r in s.HUB:
		if fits.call(r[0]+" "+ALSO.get(r[1],"")):out.append([r[0],r[1],r[2],"Menu"])
	for id in Things.DISHES:
		if s.play.life.knows(id) and fits.call(Things.DISHES[id][0]+" recipe"):out.append([Things.DISHES[id][0],"recipe:"+id,"dish_"+id,"Recipe"])
	for id in Things.CROPS:
		if fits.call(Things.CROPS[id][0]+" seed"):out.append([Things.CROPS[id][0],"garden","crop_"+id,"Garden"])
	for id in s.Games.LIST:
		if fits.call(s.Games.LIST[id][0]+" game"):out.append([s.Games.LIST[id][0],"game:"+id,s.Games.LIST[id][2],"Game"])
	for id in Pets.LIST:
		if fits.call(Pets.LIST[id].name+" pet"):out.append([Pets.LIST[id].name,"pets:"+Pets.LIST[id].kind,"pet_"+id,"Pet"])
	for id in Shop.all():
		var it:Dictionary=Shop.all()[id]
		if fits.call(it.name+" shop"):out.append([it.name,"item:"+id.replace(":","/"),it.art,"Yours" if id in s.play.store.data.owned else "Shop"])
	return out.slice(0,40)

# --- what can I do now? --------------------------------------------------------------
## Best ideas first: [words, button, what it does].
func ideas()->Array:
	var play=s.play
	var store=play.store
	var d:Dictionary=store.data
	var out:=[]
	var ripe:int=play.plants(true).size()
	var dry:int=play.plants(false).size()
	var fest:String=Fest.today()
	if fest!="" and not d.fests.has(fest):out.append(["Today is %s!"%Fest.DAYS[fest][0],"Let us go",s.open.bind("day:"+fest)])
	if play.life.unread()>0:out.append(["The mail is here","Read it",s.open.bind("mail")])
	for f in d.favors:
		if play.life.ready(f.i):out.append(["A favor is ready to give","Look",s.open.bind("favor:%d"%f.i)])
	if ripe>0:out.append(["%d plant%s ready to pick"%[ripe," is" if ripe==1 else "s are"],"Pick all",func():
		play.care(true)
		s._show_page("hub")])
	if dry>0:out.append(["%d thirsty plant%s waiting"%[dry,"" if dry==1 else "s"],"Water all",func():
		play.care(false)
		s._show_page("hub")])
	if play.pets.pet and play.pets.want!="":out.append(["%s is thinking of something"%play.pets.called(),"Go and look",s.open.bind("pet")])
	for i in store.wishes():
		if i in d.claimed:continue
		var w:Array=Things.WISHES[i]
		out.append(["Wish: "+w[2],"Do it",wish.bind(w[0])])
	if store.purse()>=Shop.BOX and not store.missing().is_empty():out.append(["You can open a surprise box","Open one",s.open.bind("box")])
	var cookable:=Things.DISHES.keys().filter(func(id):return play.life.knows(id) and play.lacking(id).is_empty() and not d.stars.has(id) and not Things.Brew.LIST.has(id))
	if not cookable.is_empty():
		var id:String=cookable[posmod(play._today(),cookable.size())]
		out.append(["You have never made %s"%Things.DISHES[id][0].to_lower(),"Cook it",s.open.bind("recipe:"+id)])
	if d.pets.is_empty():out.append(["Thirty pets would love to meet you","Meet them",s.open.bind("pets")])
	if play.outfits.looks.is_empty():out.append(["Keep the look she wears now","Outfit book",s.open.bind("outfits")])
	if play._today()-d.backup_day>=14 and d.hearts>=20:out.append(["Keep a copy of your rooms safe","Backup",s.open.bind("backup")])
	out.append(["A surprise outfit from two themes","Surprise me",func():
		if play.outfits.surprise():s.close()])
	out.append(["The fish are biting","Go fishing",s.open.bind("fish")])
	return out

const PLACES := {"cook":"cook:meal","eat":"pantry","water":"garden","harvest":"garden","fish":"fish","clean":"chores","game":"arcade","paint":"paint","write":"notebook","party":"party","season":"weather","pet_feed":"pet_food","pet_wash":"pet","pet_fetch":"toys","pet_stroke":"pet","job":"jobs","favor":"favors","craft":"craft","mix":"mixing"}

## A wish takes you to where it can be granted.
func wish(kind:String)->void:
	if PLACES.has(kind):
		s.open(PLACES[kind])
		return
	s.close()
	s.play.say({"nap":"Tap a bed or a sofa, then choose a nap","dust":"Dust bunnies hide in the room. Tap one"}.get(kind,"Tap the furniture in the room"))

func _hint()->Control:
	var all:=ideas()
	var one:Array=all[idea%all.size()]
	var h:=HBoxContainer.new()
	h.add_theme_constant_override("separation",7)
	var words:Label=s.text(one[0],15,s.BERRY)
	words.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	words.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	h.add_child(words)
	h.add_child(s.btn(one[1],one[2],true,110))
	h.add_child(s.btn("Another idea",func():
		idea+=1
		s._show_page("hub"),false,110))
	var card:=PanelContainer.new()
	card.add_theme_stylebox_override("panel",s._style(s.BLOOM,s.PINK,2,16,5))
	card.add_child(h)
	return card

# --- rooms, easy buttons, backup ---------------------------------------------------------
func rooms(_arg:String)->void:
	var main:Node=s.play.main
	var cards:=[]
	var list:Array=main.cottage.get("rooms",[])
	for i in list.size():
		var b:Button=s.btn(str(list[i].kind).capitalize(),func():
			s.close()
			if i!=int(main.cottage.active):main.go_to_room(i),i==int(main.cottage.active),170)
		cards.append(b)
	if cards.is_empty():cards=[s.text("This world has one room. Houses have more.",16),s.btn("See the houses",s.open.bind("houses"),true,150)]
	s._fill("Rooms","Hop straight to any room of this house",s.grid(cards))

func ease(_arg:String)->void:
	var d:Dictionary=s.play.store.data
	var flip:=func(key:String,on:bool):
		d[key]=on
		s.play.store.dirty=true
		s.play.main.hud._layout()
		s._show_page("ease")
	s._fill("Easy buttons","For the round buttons over the room",s.column([
		s.text("Which hand holds the phone?",17,s.BERRY,s.TITLE),s.line([s.btn("Walk left, buttons right",flip.bind("left",false),not d.left,190),s.btn("Walk right, buttons left",flip.bind("left",true),d.left,190)]),
		s.text("How big are the buttons?",17,s.BERRY,s.TITLE),s.line([s.btn("Normal",flip.bind("large",false),not d.large),s.btn("Large",flip.bind("large",true),d.large)]),
		s.text("Hold a finger on Melody for the quick wheel: emotes, snacks, outfits and your pet.",15,s.MUTED)],9))

func backup(_arg:String)->void:
	var d:Dictionary=s.play.store.data
	var ago:int=s.play._today()-d.backup_day
	var last:="You have no copy yet." if d.backup_day==0 else ("Last copy: today." if ago<=0 else "Last copy: %d day%s ago."%[ago,"" if ago==1 else "s"])
	s._fill("Backup","One file with everything you made",s._pair(s.art("trail_letter"),s.column([
		s.text("Rooms, outfits, notebook, paintings, garden and pets. Removing the game deletes them, so keep this file somewhere safe, like your Drive.",15),s.text(last,15,s.BERRY),
		s.line([s.btn("Save a copy",save_copy,true,130),s.btn("Open a copy",open_copy,false,130)])],12)))

func _picker()->bool:
	if DisplayServer.has_feature(DisplayServer.FEATURE_NATIVE_DIALOG_FILE):return true
	s.toast("This phone has no file picker")
	return false

func save_copy()->void:
	if not _picker():return
	DisplayServer.file_dialog_show("Save a copy","",Backup.file_name(),false,DisplayServer.FILE_DIALOG_MODE_SAVE_FILE,PackedStringArray(["*.zip;Backup;application/zip"]),func(ok:bool,paths:PackedStringArray,_filter:int):
		if ok and not paths.is_empty():write_copy.call_deferred(paths[0]))

func write_copy(path:String)->bool:
	var main:Node=s.play.main
	s.play.toys.remember()
	if not s.play.store.save() or not main._save_room(false):
		s.toast("The room could not be saved first")
		return false
	var bytes:=Backup.pack()
	var f:=FileAccess.open(path,FileAccess.WRITE) if not bytes.is_empty() else null
	var good:=f!=null and f.store_buffer(bytes)
	if f:
		f.flush()
		good=good and f.get_error()==OK
		f.close()
	if good:
		s.play.store.data.backup_day=s.play._today()
		s.play.store.dirty=true
		if s.page=="backup":s._show_page("backup")
	s.toast("Your copy is safe, %.1f MB"%(bytes.size()/1048576.) if good else "The copy could not be written. Try another place")
	return good

func open_copy()->void:
	if not _picker():return
	DisplayServer.file_dialog_show("Open a copy","","",false,DisplayServer.FILE_DIALOG_MODE_OPEN_FILE,PackedStringArray(["*.zip;Backup;application/zip"]),func(ok:bool,paths:PackedStringArray,_filter:int):
		if ok and not paths.is_empty():read_copy.call_deferred(paths[0]))

func read_copy(path:String)->void:
	var why:=Backup.stage_file(path)
	if not why.is_empty():return s.toast(why)
	var token:=Backup.pending()
	s.ask("Use this copy? It takes the place of the rooms, outfits and things in the game now.","Use the copy",func():
		s.play.toys.remember()
		if not s.play.store.save() or not s.play.main._save_room(false):
			return s.toast("The current room could not be saved. The copy has not replaced it")
		if not Backup.approve(token):
			return s.toast("That copy is no longer ready. Open it again")
		s.close()
		s.play.main.restart(),func():Backup.cancel(token))
