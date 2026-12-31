extends RefCounted
## The heart shop, the surprise box and the outfit book on the paper sheet.
const Shop := preload("res://play/shop_data.gd")
const Pets := preload("res://play/pets_data.gd")
const Things := preload("res://play/things.gd")
const View := preload("res://ui/play/shop_view.gd")
var s # the sheet

func _init(sheet)->void:s=sheet

func show(page:String,arg:String)->void:call(page,arg)

func _today()->int:return s.play._today()

# --- the shop ------------------------------------------------------------------
func shop(tab:String)->void:
	var store=s.play.store
	if tab!="today" and not Shop.GROUPS.has(tab):tab="today"
	var ids:Array=store.stock(_today()) if tab=="today" else Shop.all().keys().filter(func(id):return Shop.all()[id].group==tab)
	var cards:=[]
	if tab=="today":
		cards.append(s.tile(s.art("shop_box"),"Surprise box",s.open.bind("box"),"%d hearts"%Shop.BOX if not store.missing().is_empty() else "You have it all",store.missing().is_empty(),Vector2(118,132)))
	for id in ids:
		var it:Dictionary=Shop.all()[id]
		var mine:bool=id in store.data.owned
		var here:bool=mine or id in store.stock(_today())
		cards.append(s.tile(s.art(it.art),it.name,s.open.bind("item:"+id.replace(":","/")),"Yours" if mine else ("%d hearts"%it.price if here else "Another day"),not here,Vector2(118,132)))
	var tabs:=[s.btn("Today",s._show_page.bind("shop:today"),tab=="today",84)]
	for g in Shop.GROUPS:tabs.append(s.btn(Shop.GROUPS[g][0],s._show_page.bind("shop:"+g),tab==g,100))
	var foot:=[]
	if tab=="today" and store.missing().size()>Shop.DAILY:foot.append(s.btn("Ten other things, %d hearts"%Shop.RESTOCK,func():
		if store.pay(Shop.RESTOCK):
			store.restock(_today())
			s.ring("place",1.3)
			s._show_page("shop:today")
		else:_poor(Shop.RESTOCK),false,210))
	var sub:String="Ten things a day, and a box that never repeats. %d of %d are yours"%[store.data.owned.filter(func(id):return Shop.all().has(id)).size(),Shop.all().size()] if tab=="today" else Shop.GROUPS[tab][1]
	s._fill("Heart shop",sub,s.column([s.line(tabs),s.grid(cards),s.line(foot)]))

func _poor(price:int)->bool:
	s.toast("%d more hearts. Wishes give five each"%(price-s.play.store.purse()))
	return false

func item(arg:String)->void:
	var id:=arg.replace("/",":")
	if not Shop.all().has(id):return shop("today")
	var store=s.play.store
	var it:Dictionary=Shop.all()[id]
	var words:=[s.text(it.name,20,s.BERRY,s.TITLE),s.text(it.note+".",15)]
	var buttons:=[]
	if id in store.data.owned:buttons.append(_use(id))
	elif id in store.stock(_today()):
		buttons.append(s.btn("Buy for %d hearts"%it.price,func():
			if not store.buy(id):return _poor(it.price)
			store.save()
			s.ring("pet",1.4)
			s.play.main.room.play_emote("cheer")
			s._show_page("item:"+arg)
			s.toast("It is yours"),true,170))
	else:words.append(s.text("Not in the shop today. It comes round again, or it may hide in a surprise box.",14,s.MUTED))
	words.append(s.line(buttons))
	s._fill(it.name,Shop.GROUPS[it.group][0],_beside(View.new(id,s),s.column(words,10)))

func _beside(left:Control,right:Control)->HBoxContainer:
	var h:=HBoxContainer.new()
	h.add_theme_constant_override("separation",12)
	h.add_child(left)
	right.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	h.add_child(right)
	return h

## The one thing you want to do with it right after getting it.
func _use(id:String)->Button:
	var play=s.play
	var what:=id.get_slice(":",1)
	match id.get_slice(":",0):
		"keep":return s.btn("Put it in the room",func():
			if s.toss(what):s.close(),true,170)
		"pet":return s.btn("Dress my pet",func():
			if play.pets.pet==null:return s.open("pets")
			play.pets.mine().wear[Pets.WEAR[what][1]]=what
			play.pets.redress()
			s.open("pet_wear:"+Pets.WEAR[what][1]),true,150)
		"trail":return s.btn("Stop this trail" if play.store.data.trail==what else "Follow my pet",func():
			play.pets.set_trail("" if play.store.data.trail==what else what)
			if play.pets.pet==null:s.open("pets")
			else:
				s._show_page(s.page)
				s.toast("Take a walk together to see it" if play.store.data.trail==what else "The trail is put away"),true,150)
	return s.btn("Wear it now",func():
		var spot:=id.get_slice(":",2)
		if play.main.room.get_atelier()==null:return s.toast("Choose one of the 60 models first, in Wardrobe")
		play.outfits.before=play.outfits.now()
		play.main._wardrobe_choice("hold_right" if spot=="held" else spot,what)
		s.close()
		play.main.room.play_emote("twirl"),true,130)

func box(_arg:String)->void:
	var store=s.play.store
	var view:=View.new("box",s,236.)
	var words:Label=s.text("Tap the box three times",20,s.BERRY,s.TITLE)
	var note:Label=s.text("%d hearts. Something you do not have yet, every time."%Shop.BOX,15)
	var foot:Control=s.line([])
	view.opened.connect(func():
		var id:String=store.surprise()
		if id.is_empty():
			s._show_page("box")
			if store.missing().is_empty():s.toast("Every surprise is already yours")
			else:_poor(Shop.BOX)
			return
		store.save()
		var it:Dictionary=Shop.all()[id]
		s.ring("pet",1.4)
		for i in 5:
			s.play.main.sound.note(pow(2.,[0,4,7,12,16][i]/12.))
			await s.get_tree().create_timer(.11).timeout
			if not is_instance_valid(view):return
		words.text=it.name+"!"
		note.text=it.note+"."
		var prize:TextureRect=TextureRect.new()
		prize.texture=s.art(it.art)
		prize.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		prize.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		prize.mouse_filter=Control.MOUSE_FILTER_IGNORE
		view.get_parent().add_child(prize)
		view.get_parent().move_child(prize,1)
		prize.custom_minimum_size=Vector2(130,130)
		prize.pivot_offset=Vector2(65,65)
		if not s.still():
			prize.scale=Vector2.ONE*.05
			prize.create_tween().tween_property(prize,"scale",Vector2.ONE,.7).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		foot.add_child(s.btn("Look at it",s.open.bind("item:"+id.replace(":","/")),true,120))
		if store.purse()>=Shop.BOX and not store.missing().is_empty():foot.add_child(s.btn("Another box",s._show_page.bind("box"),false,120)))
	s._fill("Surprise box","%d things still to find"%store.missing().size(),_beside(view,s.column([words,note,foot],10)))

# --- the outfit book --------------------------------------------------------------
func outfits(mode:String)->void:
	var book=s.play.outfits
	var cards:=[]
	for i in book.looks.size():
		cards.append(s.tile(book.picture(i),book.looks[i].name,func():
			if mode=="edit":s.open("outfit:%d"%i)
			else:_wear(func():return book.wear(book.looks[i])),"Tap to change" if mode=="edit" else "",false,Vector2(112,146)))
	if cards.is_empty():cards.append(s.text("Dress her the way you like, then save it here. One tap brings the whole look back.",16))
	var foot:=[s.btn("Save this look",func():
		var photo:Image=await book.photo()
		if book.add(photo)<0:s.toast("The book is full. Remove a look first" if book.looks.size()>=book.MOST else "That did not save. Is there room on the phone?")
		else:
			s.ring("place",1.3)
			s._show_page("outfits"),true,130),
		s.btn("Surprise me",func():_wear(book.surprise),false,120)]
	if not book.before.is_empty():foot.append(s.btn("Last outfit back",func():_wear(func():return book.wear(book.before)),false,140))
	if not book.looks.is_empty():foot.append(s.btn("Done" if mode=="edit" else "Change the book",s._show_page.bind("outfits" if mode=="edit" else "outfits:edit"),false,140))
	s._fill("Outfit book","%d of %d looks"%[book.looks.size(),book.MOST],s.column([s.grid(cards),s.line(foot)]))

func _wear(go:Callable)->void:
	if not go.call():return s.toast("That look does not fit any more")
	s.close()
	s.play.say("Ta-da!")
	s.play.burst(s.play.hero().global_position+Vector3(0,s.play.tall()*.7,0),"star",18)

func outfit(arg:String)->void:
	var book=s.play.outfits
	var i:=int(arg)
	if i<0 or i>=book.looks.size():return outfits("")
	var name_:=LineEdit.new()
	name_.text=book.looks[i].name
	name_.max_length=18
	name_.custom_minimum_size=Vector2(200,44)
	name_.accessibility_name="Name of this look"
	name_.add_theme_font_override("font",s.TITLE)
	name_.add_theme_font_size_override("font_size",19)
	name_.add_theme_color_override("font_color",s.BERRY)
	name_.add_theme_stylebox_override("normal",s._style(Color("#fffdf8"),s.THREAD,2,14,8))
	name_.text_changed.connect(func(words):
		book.looks[i].name=words.strip_edges() if not words.strip_edges().is_empty() else "Look %d"%(i+1)
		book.save())
	s._fill("A look","",s._pair(book.picture(i),s.column([name_,s.line([s.btn("Wear it",func():_wear(func():return book.wear(book.looks[i])),true,100),
		s.btn("Take a new photo",func():
			book.rephoto(i,await book.photo())
			s._show_page(s.page),false,150),
		s.btn("Remove",func():s.ask("Take this look out of the book?","Remove",func():
			book.remove(i)
			s.go_back()),false,100)])],14)))
