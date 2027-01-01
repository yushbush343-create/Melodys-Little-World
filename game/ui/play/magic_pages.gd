extends RefCounted
## The spell book, the wands and the secret rooms.
const Magic := preload("res://play/magic_data.gd")
const Craft := preload("res://play/craft_data.gd")
const ShopView := preload("res://ui/play/shop_view.gd")
const PartNames := ["Handle","Gold","Wings"]
const SIGNS := {"float":"thing_cloud","tiny":"tool_charm_snail","big":"tool_charm_whale","sparkle":"tool_charm_star","rainbow":"secret_cloudcastle","spin":"nook_musicbox_dancer","bounce":"nook_buttonbox_bounce","giggle":"magic_face","bubble":"nook_undersea_jelly","bloom":"tool_charm_daisy","cloud":"magic_cloud","glow":"glimmer_0","jelly":"nook_gingerhearth_pudding","flutter":"tool_charm_butterfly","balloons":"magic_balloons","gold":"nook_dollhouse_key","waddle":"magic_boot","dotty":"tool_charm_toadstool","party":"magic_hat","dance":"icon_wandbook"}
static var _part := 0
var s # the sheet

func _init(sheet)->void:s=sheet
func show(page:String,arg:String)->void:call(page,arg)

func _tabs(open:String)->Control:
	return s.line([["Spells","magic"],["Wands","wands"],["Secret rooms","secrets"]].map(func(t):return s.btn(t[0],s._show_page.bind(t[1]),t[1]==open,120)))

func magic(_arg:String)->void:
	var wand:Node3D=s.play.magic
	var have:int=wand.total()
	var cards:=[]
	for id in Magic.SPELLS:
		var row:Array=Magic.SPELLS[id]
		var open:=Magic.ready(id,have)
		cards.append(s.tile(s.art(SIGNS[id]),row[0],func():
			if not open:return s.toast("%d more glimmers from the secret rooms"%(row[2]-have))
			s.close()
			if not wand.ready_spell(id):s.play.say("Put the furniture tools away first"),row[1] if open else "%d glimmers"%row[2],not open,Vector2(150,142)))
	s._fill("Magic wand","%d of %d spells. Pick one, then tap anything"%[wand.spells().size(),Magic.SPELLS.size()],s.column([_tabs("magic"),s.grid(cards)]))

func wands(_arg:String)->void:
	var mine:Array=s.play.magic.wands()
	var cards:=[]
	for id in Magic.WANDS:
		var home:=Magic.home_of(id)
		cards.append(s.tile(s.art("wand_"+id),Magic.WANDS[id][0],s.open.bind("wand:"+id),"In her paw" if s.play.magic.wand()==id else ("Yours" if id in mine else ("In the "+Magic.ROOMS[home].name if home in s.play.store.data.doors else "In a secret room")),id not in mine,Vector2(128,140)))
	s._fill("Wands","%d of %d found"%[mine.size(),Magic.WANDS.size()],s.column([_tabs("wands"),s.grid(cards)]))

func wand(id:String)->void:
	if not Magic.WANDS.has(id):return wands("")
	var cols:Array=s.play.magic.colours(id)
	var view:=ShopView.new("wand:%s:%s"%[id,",".join(cols)],s,232.)
	var side:Array=[]
	if id in s.play.magic.wands():
		var colours:=GridContainer.new()
		colours.columns=12
		colours.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
		for hex in Craft.PALETTE:
			colours.add_child(s.swatch(Color(hex),func():
				cols=cols.duplicate()
				cols[_part]=hex
				s.play.store.data.wand.tints[id]=",".join(cols)
				s.play.store.dirty=true
				s._show_page("wand:"+id),28))
		side=[s.line(range(3).map(func(k):return s.btn(PartNames[k],func():
			_part=k
			s._show_page("wand:"+id),k==_part,84))),colours,
			s.line([s.btn("Hold this one",func():
				s.play.store.data.wand.id=id
				s.play.store.dirty=true
				s.close()
				s.play.magic.ready_spell(s.play.store.data.wand.spell),true,150),
			s.btn("First colors",func():
				s.play.store.data.wand.tints.erase(id)
				s.play.store.dirty=true
				s._show_page("wand:"+id),false,120)])]
	else:side=[s.text("It waits in a secret room. Catch all five glimmers there and it is yours.",16),s.line([s.btn("Secret rooms",s.open.bind("secrets"),true,150)])]
	var h:=HBoxContainer.new()
	h.add_theme_constant_override("separation",12)
	view.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	h.add_child(view)
	var right:Control=s.column(side,10)
	right.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	h.add_child(right)
	s._fill(Magic.WANDS[id][0],"",h)

func secrets(_arg:String)->void:
	var data:Dictionary=s.play.store.data
	var cards:=[]
	for id in Magic.ROOMS:
		var room:Dictionary=Magic.ROOMS[id]
		var known:bool=id in data.doors
		cards.append(s.tile(s.art("secret_"+id if known else "tinydoor_"+id),room.name if known else "???",s.open.bind("secretroom:"+id),"%d of 5 glimmers"%Magic.caught(data.glimmers.get(id,0)) if known else "Not found yet",false,Vector2(178,142)))
	s._fill("Secret rooms","%d of %d found, %d of 100 glimmers"%[data.doors.size(),Magic.ROOMS.size(),s.play.magic.total()],s.column([_tabs("secrets"),s.grid(cards)]))

func secretroom(id:String)->void:
	if not Magic.ROOMS.has(id):return secrets("")
	var room:Dictionary=Magic.ROOMS[id]
	var known:bool=id in s.play.store.data.doors
	if not known:
		var lost:=TextureRect.new()
		lost.texture=s.art("tinydoor_"+id)
		lost.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		lost.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lost.custom_minimum_size=Vector2(180,150)
		return s._fill("A tiny door somewhere in town","",s.column([lost,s.text(room.clue,18),s.text("Find the door, then use the Tiny spell on Melody.",15),s.line([s.btn("Town map",s.open.bind("town"),true,140)])],10))
	var there:bool=s.play.town.here==id
	var go:=func():
		s.close()
		if there:s.play.magic.go_out()
		else:s.play.magic.visit(id)
	s._fill(room.name,"%d of 5 glimmers"%Magic.caught(s.play.store.data.glimmers.get(id,0)),s.column([s.text(room.words,16),s.line([s.btn("Go back out" if there else "Go there",go,true,150)]),
		s.grid(room.spots.map(func(row):return s.tile(s.art("nook_%s_%s"%[id,row[0]]),row[1],go,row[2]))+[s.tile(s.art("wand_"+room.wand),Magic.WANDS[room.wand][0],s.open.bind("wand:"+room.wand),"Catch all five")])],10))
