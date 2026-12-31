extends Control
## The quick wheel: hold Melody and her emotes, snacks, looks and pet spring
## out around the finger.
const Sheet := preload("res://ui/play/sheet.gd")
const Things := preload("res://play/things.gd")
const TABS := [["emotes","Moves","icon_routine"],["snacks","Snacks","dish_strawberry_milk"],["looks","Looks","wear_carousel_shared_dress"],["pet","Pet","icon_pets"]]
const EMOTES := [["blow_kiss","Kiss","toy_pop_hearts"],["heart_hands","Heart","trail_heart"],["dance","Dance","icon_music"],["twirl","Twirl","trail_blossom"],["spin_jump","Jump","trail_star"],["giggle","Giggle","trail_cookie"],["hug_teddy","Hug","toy_plush_frog"],["cheer","Cheer","toy_pop_confetti"],
	["belly_laugh","Laugh","trail_bat"],["wink","Wink","trail_crescent"],["disco","Disco","trail_planet"],["swim","Swim","trail_goldfish"],["robot","Robot","toy_wind_rocket"],["zoomies","Zoomies","trail_bee"],["shy_blush","Shy","trail_cherries"],["clap","Clap","trail_note"],
	["sleepy_yawn","Yawn","toy_lamp_moon"],["pout","Pout","trail_drop"],["stretch","Stretch","trail_lavender"],["victory","Victory","icon_party"],["sneeze","Sneeze","trail_snowflake"],["curtsy","Curtsy","trail_lotus"],["wiggle","Wiggle","trail_candy"],["ear_shake","Ears","toy_globe_bunny"]]
var pad
var tab:="emotes"
var page:=0
var _mid:=Vector2.ZERO
var _petals:Array=[] # [button, where it rests, delay]
var _t:=0.

func _ready()->void:
	mouse_filter=MOUSE_FILTER_STOP
	hide()

func _gui_input(event:InputEvent)->void:
	if event is InputEventMouseButton and event.pressed or event is InputEventScreenTouch and event.pressed:
		accept_event()
		close()

func open(at:Vector2)->void:
	size=pad.size
	_mid=Vector2(clampf(at.x,176.,maxf(176.,size.x-176.)),clampf(at.y,168.,maxf(168.,size.y-172.)))
	pad.dismiss()
	show()
	pad.play.main.sound.feedback("pet",true,1.4)
	_fill()

func close()->void:
	hide()
	for c in get_children():c.queue_free()
	_petals=[]

func _round(words:String,art:Texture2D,go:Callable,s:float)->Button:
	var b:Button=pad.round_button(art if art else Sheet.Board.picture("trail_letter"),words,words)
	b.size=Vector2.ONE*s
	b.pressed.connect(go)
	add_child(b)
	return b

func _do(go:Callable)->void:
	close()
	go.call()

## [words, picture, what it does] for the open tab.
func options()->Array:
	var play=pad.play
	var out:=[]
	match tab:
		"emotes":
			var known:Array=play.main.room.get_emote_options()
			for e in EMOTES:
				if known.any(func(k):return k.id==e[0]):out.append([e[1],Sheet.Board.picture(e[2]),play.main.room.play_emote.bind(e[0])])
			if out.size()<8:
				for i in known.size():
					if not EMOTES.any(func(e):return e[0]==known[i].id):out.append([str(known[i].get("name",known[i].id)).left(9),Sheet.Board.picture(EMOTES[i%EMOTES.size()][2]),play.main.room.play_emote.bind(known[i].id)])
		"snacks":
			for id in play.store.data.pantry:out.append([Things.DISHES[id][0].get_slice(" ",Things.DISHES[id][0].get_slice_count(" ")-1).left(9).capitalize(),Sheet.Board.picture("dish_"+id),play.eat.bind(id)])
			var last:String=play.store.data.last.get("dish","")
			if last!="":out.append(["Again",Sheet.Board.picture("dish_"+last),pad.sheet.open.bind("recipe:"+last)])
			out.append(["Cook",Sheet.Board.picture("dish_omurice"),pad.sheet.open.bind("cook:meal")])
		"looks":
			out.append(["Surprise",Sheet.Board.picture("shop_box"),func():
				if play.outfits.surprise():play.burst(play.hero().global_position+Vector3(0,play.tall()*.7,0),"star",18)])
			if not play.outfits.before.is_empty():out.append(["Last one",Sheet.Board.picture("icon_routine"),func():play.outfits.wear(play.outfits.before)])
			for look in play.outfits.looks:out.append([look.name.left(10),play.outfits.picture(play.outfits.looks.find(look)),play.outfits.wear.bind(look)])
			out.append(["Book",Sheet.Board.picture("wear_carousel_shared_dress"),pad.sheet.open.bind("outfits")])
		"pet":
			var pets=play.pets
			if pets.pet==null:return [["Adopt",Sheet.Board.picture("icon_pets"),pad.sheet.open.bind("pets")]]
			out=[["Come",Sheet.Board.picture("pet_"+pets.pet.id),pets.call_pet],["Cuddle",Sheet.Board.picture("trail_heart"),pets.cuddle],["Show off",Sheet.Board.picture("trail_star"),pets.special]]
			var treat:String=play.store.data.last.get("treat","")
			out.append(["Same again",Sheet.Board.picture("treat_"+treat),pets.feed.bind(treat)] if treat!="" else ["Feed",Sheet.Board.picture("dish_omurice"),pad.sheet.open.bind("pet_food")])
			out.append_array([["Bath",Sheet.Board.picture("toy_pop_bubbles"),pets.wash],["Brush",Sheet.Board.picture("trail_lavender"),pets.brush],["Tricks",Sheet.Board.picture("trail_candy"),pad.sheet.open.bind("pet_tricks")],["Dress up",Sheet.Board.picture("petwear_carousel_hat"),pad.sheet.open.bind("pet_wear")]])
	return out

func _fill()->void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	_petals=[]
	_t=0.
	var all:=options()
	var pages:=ceili(all.size()/8.)
	page=posmod(page,maxi(1,pages))
	var some:=all.slice(page*8,page*8+8)
	for i in some.size():
		var b:=_round(some[i][0],some[i][1],_do.bind(some[i][2]),64.)
		_petals.append([b,Vector2.from_angle(-PI*.5+TAU*i/maxi(some.size(),5))*132.,.03*i])
	for i in TABS.size():
		var row:Array=TABS[i]
		var b:=_round(row[1],Sheet.Board.picture(row[2]),func():
			tab=row[0]
			page=0
			_fill(),50.)
		b.button_pressed=false
		b.lit=row[0]==tab
		_petals.append([b,Vector2.from_angle(-PI*.75+TAU*i/4.)*56.,0.])
	if pages>1:_petals.append([_round("More",Sheet.Board.picture("icon_hub"),func():
		page+=1
		_fill(),46.),Vector2.ZERO,.1])
	if pad.play.still():_t=9.
	queue_redraw()
	_process(0.)

func _draw()->void:
	draw_rect(Rect2(Vector2.ZERO,size),Color(.25,.12,.18,.28))
	draw_circle(_mid,172.,Color("#fff6e8",.86),true,-1.,true)
	draw_arc(_mid,172.,0,TAU,64,Color("#f5c6cf"),4.,true)

func _process(dt:float)->void:
	if not visible:return
	_t+=dt
	for p in _petals:
		var t:=maxf(0.,_t-p[2])
		var k:=1.-exp(-9.*t)*cos(13.*t)
		p[0].scale=Vector2.ONE*maxf(.02,k)
		p[0].position=_mid+p[1]*k-p[0].size*.5*p[0].scale
