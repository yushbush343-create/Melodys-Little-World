extends Control
## One paper sheet for everything playful: kitchen, garden, pond, games,
## notebook, easel, gallery, houses. The room itself stays live behind it.
signal closed
const Things := preload("res://play/things.gd")
const PetPages := preload("res://ui/play/pet_pages.gd")
const ShopPages := preload("res://ui/play/shop_pages.gd")
const HubPages := preload("res://ui/play/hub_pages.gd")
const Shop := preload("res://play/shop_data.gd")
const Board := preload("res://play/board.gd")
const Hands := preload("res://play/hands.gd")
const Games := preload("res://play/games.gd")
const Garden := preload("res://play/garden_board.gd")
const Houses := preload("res://play/houses.gd")
const Notebook := preload("res://ui/play/notebook.gd")
const Painter := preload("res://ui/play/painter.gd")
const FramePages := preload("res://ui/play/frame_pages.gd")
const FONT := preload("res://ui/type/Nunito_700Bold.ttf")
const TITLE := preload("res://ui/type/Fraunces_700Bold.ttf")
const PAPER := Color("#fff6e8")
const PINK := Color("#f5c6cf")
const BLOOM := Color("#ffe4df")
const INK := Color("#47283c")
const MUTED := Color("#705161")
const THREAD := Color("#845368")
const BERRY := Color("#943951")
const JAM := Color("#742b45")
const TownPages := preload("res://ui/play/town_pages.gd")
const MagicPages := preload("res://ui/play/magic_pages.gd")
const StoryPages := preload("res://ui/play/story_pages.gd")
const ArcadePages := preload("res://ui/play/arcade_pages.gd")
const LifePages := preload("res://ui/play/life_pages.gd")
const CraftPages := preload("res://ui/play/craft_pages.gd")
const StudioPages := preload("res://ui/play/studio_pages.gd")
const BrewPages := preload("res://ui/play/brew_pages.gd")
const HUB := [["Sleepy garden","story","icon_story","play"],["Dream book","dreams","icon_dreams","play"],["Magic wand","magic","icon_wandbook","play"],["Secret rooms","secrets","icon_secrets","play"],["Town","town","place_cafe","play"],["Neighbors","neighbors","guest_atelier_22","melody"],["Town jobs","jobs","icon_jobs","play"],["Favors","favors","icon_favors","melody"],["Festivals","days","icon_calendar","play"],["Collection","finds","find_beach_0","play"],["Heart shop","shop","shop_box","melody"],["Outfit book","outfits","wear_carousel_shared_dress","melody"],["Today's wishes","wishes","thing_dust","melody"],["Pets","pets","icon_pets","melody"],["Toy box","toys","icon_toys","play"],["Craft table","craft","icon_craft","make"],["Made by hand","shelf","toy_made_pottery_1","make"],["My prints","prints","icon_prints","melody"],["Secret pot","mixing","icon_secret","make"],["Market stall","stall","icon_stall","play"],["Kitchen","cook:meal","dish_omurice","make"],["Pantry","pantry","dish_shortcake","make"],["Garden","garden","icon_garden","make"],["Little bar","brew:bar","icon_bar","make"],["Cafe counter","brew:cafe","icon_cafe","make"],["Potion corner","brew:potion","icon_potion","make"],["Herb clinic","clinic","icon_clinic","play"],["Fishing","fish","icon_waters","play"],["Little fair","fair","icon_arcade","play"],["Prize shelf","prizes","icon_ticket","play"],["Games","arcade","icon_games","play"],["Notebook","notebook","icon_notebook","make"],["Photo studio","studio","set_cherry","make"],["Photo album","photos","pose_bigheart","make"],["Share codes","codes","dream_letter","melody"],["Painting","paint","icon_paint","make"],["Picture frames","frames","icon_frames","make"],["Gallery","gallery","icon_photo","make"],["Cleaning","chores","icon_clean","home"],["Piano","piano","icon_piano","play"],["Photo","photo","icon_view","make"],["Letters","mail","icon_mail","melody"],["Houses","houses","icon_house","home"],["Light and size","time","icon_light","home"],["Hide and seek","seek","icon_seek","play"],["Treasures","kept","crop_starflower","melody"],["Weather","weather","icon_weather","home"],["Tea party","party","icon_party","play"],["Music box","music","icon_music","home"],["Her own day","routine","icon_routine","melody"],["Rooms","rooms","icon_run","home"],["Easy buttons","ease","icon_use","home"],["Backup","backup","trail_letter","home"]]

var play # playground
var row := {} # the furniture this was opened from
var page := ""
var _back: Array = []
var _shade := ColorRect.new()
var _panel := PanelContainer.new()
var _body := MarginContainer.new()
var _title := Label.new()
var _sub := Label.new()
var _hearts: Button
var _back_button: Button
var _toast := Label.new()
var _toast_left := 0.
var _board: Board
var _bounds := Rect2()
var _unit := 1.
var _emulated := false
var _armed := true # a tap beside the paper closes it
var _since := 0
var _lens := Control.new()
var _filter := 0
var _cook := {}
var _hubs := HubPages.new(self) # remembers which idea was shown
var _scrolled := {} # page -> how far down it was

var _knocks:=0
var _knocked:=0

func _ready()->void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter=MOUSE_FILTER_IGNORE
	hide()
	_shade.color=Color(.25,.12,.18,.45)
	_shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_shade.mouse_filter=MOUSE_FILTER_STOP
	_shade.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.pressed and _armed and Time.get_ticks_msec()-_since>350:close())
	add_child(_shade)
	_panel.add_theme_stylebox_override("panel",_style(PAPER,THREAD,2,20,10))
	add_child(_panel)
	var all:=VBoxContainer.new()
	all.add_theme_constant_override("separation",6)
	_panel.add_child(all)
	var top:=HBoxContainer.new()
	top.add_theme_constant_override("separation",8)
	all.add_child(top)
	_back_button=btn("Back",go_back,false,64)
	top.add_child(_back_button)
	var names:=VBoxContainer.new()
	names.add_theme_constant_override("separation",-4)
	names.size_flags_horizontal=SIZE_EXPAND_FILL
	top.add_child(names)
	dress(_title,20,TITLE)
	dress(_sub,13,FONT,MUTED)
	_title.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	_sub.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	names.add_child(_title)
	_title.mouse_filter=MOUSE_FILTER_STOP
	_title.gui_input.connect(_knock)
	names.add_child(_sub)
	_hearts=btn("",open.bind("shop:today"),false,84)
	_hearts.tooltip_text="Hearts to spend in the heart shop"
	top.add_child(_hearts)
	top.add_child(btn("Close",close,true,64))
	_body.size_flags_vertical=SIZE_EXPAND_FILL
	_body.size_flags_horizontal=SIZE_EXPAND_FILL
	all.add_child(_body)
	_lens.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_lens.mouse_filter=MOUSE_FILTER_IGNORE
	_lens.draw.connect(_draw_lens)
	add_child(_lens)
	dress(_toast,16,FONT,PAPER)
	_toast.add_theme_stylebox_override("normal",_style(BERRY,JAM,1,16,8))
	_toast.mouse_filter=MOUSE_FILTER_IGNORE
	_toast.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_toast.hide()
	add_child(_toast)

# --- small parts -----------------------------------------------------------
static func _style(fill:Color,edge:Color,line:int,round_:int,pad:=5)->StyleBoxFlat:
	var s:=StyleBoxFlat.new()
	s.bg_color=fill
	s.border_color=edge
	s.set_border_width_all(line)
	s.set_corner_radius_all(round_)
	s.set_content_margin_all(pad)
	return s

static func dress(l:Label,size_:int,font:Font=FONT,color:=INK)->Label:
	l.add_theme_font_override("font",font)
	l.add_theme_font_size_override("font_size",size_)
	l.add_theme_color_override("font_color",color)
	return l

static func text(words:String,size_:=15,color:=INK,font:Font=FONT)->Label:
	var l:=dress(Label.new(),size_,font,color)
	l.text=words
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	return l

static func paint_button(b:Button,strong:bool,round_:=14)->void:
	b.focus_mode=FOCUS_ALL
	b.mouse_filter=MOUSE_FILTER_PASS
	b.add_theme_font_override("font",FONT)
	b.add_theme_font_size_override("font_size",15)
	for k in ["font_color","font_hover_color","font_focus_color"]:b.add_theme_color_override(k,PAPER if strong else INK)
	for k in ["font_pressed_color","font_hover_pressed_color"]:b.add_theme_color_override(k,PAPER)
	b.add_theme_color_override("font_disabled_color",Color(MUTED,.7))
	b.add_theme_stylebox_override("normal",_style(BERRY if strong else Color.WHITE,JAM if strong else PINK,2,round_))
	b.add_theme_stylebox_override("hover",_style(JAM if strong else BLOOM,JAM if strong else THREAD,2,round_))
	for k in ["pressed","hover_pressed"]:b.add_theme_stylebox_override(k,_style(JAM,INK,2,round_))
	b.add_theme_stylebox_override("disabled",_style(Color("#f3e6dc"),PINK,1,round_))
	var focus:=_style(Color.TRANSPARENT,Color("#225e52"),3,round_)
	focus.draw_center=false
	b.add_theme_stylebox_override("focus",focus)

static func btn(words:String,go:Callable,strong:=false,wide:=110)->Button:
	var b:=Button.new()
	b.text=words
	b.accessibility_name=words
	b.custom_minimum_size=Vector2(wide,42)
	paint_button(b,strong)
	b.pressed.connect(go)
	return b

static func swatch(c:Color,go:Callable,s:=34)->Button:
	var b:=Button.new()
	b.custom_minimum_size=Vector2(s,s)
	b.size_flags_horizontal=SIZE_SHRINK_CENTER
	b.accessibility_name="Colour "+c.to_html(false)
	b.add_theme_stylebox_override("normal",_style(c,Color.WHITE,3,s/2))
	b.add_theme_stylebox_override("hover",_style(c,THREAD,3,s/2))
	b.add_theme_stylebox_override("pressed",_style(c,INK,4,s/2))
	b.pressed.connect(go)
	return b

## A picture card: big icon, a name and an optional small note.
static func tile(art:Texture2D,words:String,go:Callable,note:="",dim:=false,s:=Vector2(104,112))->Button:
	var b:=Button.new()
	b.accessibility_name=words+(", "+note if not note.is_empty() else "")
	b.custom_minimum_size=s
	paint_button(b,false,16)
	b.pressed.connect(go)
	var v:=VBoxContainer.new()
	v.set_anchors_and_offsets_preset(PRESET_FULL_RECT,PRESET_MODE_MINSIZE,4)
	v.mouse_filter=MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation",-3)
	b.add_child(v)
	var p:=TextureRect.new()
	p.texture=art
	p.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	p.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	p.size_flags_vertical=SIZE_EXPAND_FILL
	p.mouse_filter=MOUSE_FILTER_IGNORE
	if dim:p.modulate=Color(1,1,1,.38)
	v.add_child(p)
	for part in [[words,12,INK],[note,11,MUTED]]:
		if part[0].is_empty():continue
		var l:=text(part[0],part[1],part[2])
		l.autowrap_mode=TextServer.AUTOWRAP_OFF
		l.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		l.mouse_filter=MOUSE_FILTER_IGNORE
		v.add_child(l)
	return b

func art(name:String)->Texture2D:return Board.picture(name)

func grid(cards:Array)->ScrollContainer:
	var s:=ScrollContainer.new()
	s.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	s.scroll_deadzone=12
	s.size_flags_vertical=SIZE_EXPAND_FILL
	var flow:=HFlowContainer.new()
	flow.alignment=FlowContainer.ALIGNMENT_CENTER
	flow.size_flags_horizontal=SIZE_EXPAND_FILL
	flow.add_theme_constant_override("h_separation",7)
	flow.add_theme_constant_override("v_separation",7)
	s.add_child(flow)
	for c in cards:flow.add_child(c)
	return s

static func column(parts:Array,gap:=6)->VBoxContainer:
	var v:=VBoxContainer.new()
	v.size_flags_vertical=SIZE_EXPAND_FILL
	v.size_flags_horizontal=SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation",gap)
	for p in parts:v.add_child(p)
	return v

static func line(parts:Array)->HFlowContainer:
	var h:=HFlowContainer.new()
	h.alignment=FlowContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("h_separation",7)
	h.add_theme_constant_override("v_separation",5)
	for p in parts:h.add_child(p)
	return h

static func stars(n:int,s:=30.)->Control:
	var c:=Control.new()
	c.custom_minimum_size=Vector2(s*3.4,s)
	c.size_flags_horizontal=SIZE_SHRINK_CENTER
	c.mouse_filter=MOUSE_FILTER_IGNORE
	c.accessibility_name="%d of 3 stars"%n
	c.draw.connect(func():
		for i in 3:c.draw_colored_polygon(Notebook.outline("star",Vector2(s*(.6+i*1.1),s*.5),s),Color("#ffc93c") if i<n else Color("#ead9cf")))
	return c

func still()->bool:return play.still()
func ring(kind:String,pitch:=1.)->void:
	if kind=="note":play.main.sound.note(pitch)
	else:play.main.sound.feedback(kind,false,pitch)

func toast(words:String)->void:
	_toast.text=words
	_toast.show()
	_toast.reset_size()
	_toast_left=2.4

func ask(words:String,yes:String,go:Callable,stop:=Callable())->void:
	var cover:=ColorRect.new()
	cover.color=Color(.25,.12,.18,.45)
	cover.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(cover)
	var card:=PanelContainer.new()
	card.add_theme_stylebox_override("panel",_style(PAPER,THREAD,2,18,14))
	card.scale=Vector2.ONE*_unit
	cover.add_child(card)
	var said:=text(words,16)
	said.custom_minimum_size.x=280
	var no:=btn("Keep it",func():
		cover.queue_free()
		if stop.is_valid():stop.call())
	card.add_child(column([said,line([no,btn(yes,func():
		cover.queue_free()
		go.call(),true)])],12))
	card.reset_size()
	await get_tree().process_frame
	if is_instance_valid(card):
		card.position=_bounds.get_center()-card.size*_unit*.5
		no.grab_focus()

## What a control looks like on screen right now, as a picture.
func snapshot(c:Control)->Image:
	var was:=_toast.visible
	_toast.hide()
	await RenderingServer.frame_post_draw
	_toast.visible=was
	var full:=get_viewport().get_texture().get_image()
	if full==null or full.is_empty():return null
	var k:=full.get_width()/get_viewport_rect().size.x
	var r:=Rect2i((c.global_position*k).round(),(c.size*c.get_global_transform().get_scale()*k).round()).intersection(Rect2i(Vector2i.ZERO,full.get_size()))
	return full.get_region(r) if r.has_area() else null

# --- opening and closing ---------------------------------------------------
func arrange(bounds:Rect2,unit:float)->void:
	_bounds=bounds
	_unit=unit
	_panel.scale=Vector2.ONE*unit
	var room_:=bounds.size/unit
	var want:=Vector2(minf(room_.x-12,980),room_.y-10)
	_panel.size=want
	_panel.position=bounds.position+(bounds.size-want*unit)*.5
	_toast.scale=Vector2.ONE*unit

func open(id:String,from:={})->void:
	if not from.is_empty():row=from
	if not visible:
		_back=[]
		_emulated=Input.emulate_mouse_from_touch
		Input.emulate_mouse_from_touch=true # text fields, sliders and boards want a mouse
		show()
	elif not page.is_empty() and page!=id:_back.append(page)
	_show_page(id)

## A list comes back to where it was left.
func _restore(id:String)->void:
	await get_tree().process_frame
	var now_:=_scroll_of(_body) if page==id else null
	if now_ and _scrolled.has(id):now_.scroll_vertical=_scrolled[id]

## Seven quick taps on the To do title open the door nobody else knows.
func _knock(event:InputEvent)->void:
	if page.get_slice(":",0)!="hub" or not event is InputEventMouseButton or not event.pressed or event.button_index!=MOUSE_BUTTON_LEFT:return
	var at:=Time.get_ticks_msec()
	_knocks=_knocks+1 if at-_knocked<700 else 1
	_knocked=at
	if _knocks<7:return
	_knocks=0
	open("dev")

func go_back()->void:
	if _back.is_empty():
		if page=="hub":close()
		else:_show_page("hub")
	else:_show_page(_back.pop_back())

func close()->void:
	if not visible:return
	_leave()
	page=""
	row={}
	_back=[]
	for c in get_children():
		if c not in [_shade,_panel,_lens,_toast]:c.queue_free()
	hide()
	Input.emulate_mouse_from_touch=_emulated
	play.store.save()
	closed.emit()

func _leave()->void:
	for c in _body.get_children():
		# An unfinished painting is kept, never lost by closing the sheet.
		if c is Painter and not c.saved:
			if not c.save(false).is_empty():play.say("Painting saved in the gallery")
		_body.remove_child(c)
		c.queue_free()
	_board=null
	if has_node("Stage"):
		var stage_:=get_node("Stage")
		remove_child(stage_)
		stage_.queue_free()
	if has_node("Shutter"):
		var bar:=get_node("Shutter")
		remove_child(bar)
		bar.queue_free()
	_panel.show()
	_shade.show()
	_lens.queue_redraw()

func _exit_tree()->void:
	if visible:Input.emulate_mouse_from_touch=_emulated

func _fill(title:String,sub:String,body:Control)->void:
	_title.text=title
	_sub.text=sub
	_sub.visible=not sub.is_empty()
	body.size_flags_vertical=SIZE_EXPAND_FILL
	body.size_flags_horizontal=SIZE_EXPAND_FILL
	_body.add_child(body)

func _process(dt:float)->void:
	if not visible:return
	if _toast.visible:
		_toast_left-=dt
		_toast.position=Vector2(_bounds.get_center().x-_toast.size.x*_unit*.5,_bounds.end.y-(_toast.size.y+14)*_unit)
		if _toast_left<=0.:_toast.hide()
	if is_instance_valid(_board) and not _board.hint.is_empty():
		_sub.text=_board.hint
		_sub.show()
	_hearts.text="%d hearts"%play.store.purse()

## Pages that need the room around her: opening one in town goes home first.
const AT_HOME := ["studio","craftwork","mixwork","fairplay","garden","clean","chores","toys","party","routine","seek","recipe","fish","art","painting","gallery","frames","framing","framepick","brewing","heal"]
func _show_page(id:String)->void:
	if play.town.on() and id.get_slice(":",0) in AT_HOME:
		play.town.leave()
		toast("Home again")
	var old:=_scroll_of(_body) if not page.is_empty() else null
	if old:_scrolled[page]=old.scroll_vertical
	_leave()
	page=id
	_armed=id.get_slice(":",0) not in ["studio","decorate","codes","paint","notebook","game","recipe","clean","fish","piano","garden","box","photo","work","fairplay","craftwork","mixwork","stallwork","drawprint","dreamplay","framing","brewing","heal"]
	_since=Time.get_ticks_msec()
	_restore.call_deferred(id)
	var arg:=id.trim_prefix("fairplay:") if id.begins_with("fairplay:") else (id.get_slice(":",1) if ":" in id else "")
	_back_button.text="Back" if not _back.is_empty() or id!="hub" else "Room"
	match id.get_slice(":",0):
		"hub","rooms","ease","backup":_hubs.show(id.get_slice(":",0),arg)
		"shop","item","box","outfits","outfit":ShopPages.new(self).show(id.get_slice(":",0),arg)
		"magic","wands","wand","secrets","secretroom":MagicPages.new(self).show(id.get_slice(":",0),arg)
		"story","chapter","snack","dreams","dream","dreamplay":StoryPages.new(self).show(id.get_slice(":",0),arg)
		"town","place","neighbors","neighbor","gift","finds","find":TownPages.new(self).show(id.get_slice(":",0),arg)
		"jobs","job","work","menu","decor","favors","favor","mail","letter","note","days","day":LifePages.new(self).show(id.get_slice(":",0),arg)
		"fair","booth","fairplay","prizes","prize":ArcadePages.new(self).show(id.get_slice(":",0),arg)
		"craft","make","craftwork","shelf","handmade","prints","print","drawprint","mixing","mixwork","stall","stallwork":CraftPages.new(self).show(id.get_slice(":",0),arg)
		"dev":preload("res://ui/play/dev_pages.gd").new(self).show(id.trim_prefix("dev").trim_prefix(":"))
		"frames","framing","framepick":FramePages.new(self).show(id.get_slice(":",0),arg)
		"studio","decorate","photos","shot","codes":StudioPages.new(self).show(id.get_slice(":",0),arg)
		"cook":_recipes(arg)
		"recipe":_recipe(arg)
		"pantry":_pantry()
		"food":_food(arg)
		"garden":
			var g:=Garden.new()
			g.garden=play
			_host(g,"Garden",Callable())
			_body.remove_child(g)
			_body.add_child(column([g,line([btn("Water all",func():toast("%d drank it up"%play.care(false)),false,100),btn("Pick all",func():toast("Picked %d"%play.care(true)),false,100),
				btn("Plant the same again",func():toast("%d pots sown"%play.replant()),false,170)])]))
		"brew","blend","brewing","clinic","heal","herbs","fish","album":BrewPages.new(self).show(id.get_slice(":",0),arg)
		"chores":_chores()
		"clean":_scrub(arg)
		"toys":_toys()
		"pets","pet","pet_food","pet_wear","pet_colour","pet_tricks","pet_trail":PetPages.new(self).show(id.get_slice(":",0),arg)
		"arcade":_arcade()
		"game":_game(arg)
		"piano":_host(Piano.new(),"Little piano",Callable())
		"notebook":
			var n:=Notebook.new()
			n.sheet=self
			n.store=play.store
			_fill("Notebook","",n)
		"paint":
			var p:=Painter.new()
			p.sheet=self
			p.store=play.store
			var which:=int(arg) if arg.get_slice("-",0).is_valid_int() else -1
			if which>=0 and which<play.world().hung.size() and play.world().hung[which].has("look"):
				var h:Dictionary=play.world().hung[which]
				var look:Dictionary=h.look
				p.for_frame=which
				if arg.ends_with("over"):
					p.under=play.store.load_picture(h.file)
					if p.under:
						for i in int(look.turn):p.under.rotate_90(CLOCKWISE)
				else:
					var shape:Vector2=FramePages.Frames.extent(look)
					p.area=Vector2i(shape*640./shape[shape.max_axis_index()])
			_fill("Painting","",p)
		"gallery":_gallery()
		"art":_art(arg)
		"painting":_hung(int(arg))
		"photo":_photo()
		"time":_time()
		"weather":_weather()
		"party":_party()
		"music":_music()
		"routine":_routine()
		"houses":_houses()
		"wishes":_wishes()
		"kept":_kept()
		"seek":
			close()
			play.start_seek()
		"dress":
			close()
			play.main.hud.open_phase2("wardrobe")
		_:_hub()

func _host(b:Board,title:String,done:Callable)->void:
	b.still=still()
	b.sound=ring
	_board=b
	_fill(title,"",b)
	if done.is_valid():
		b.finished.connect(func(stars_:int,points:int):
			await get_tree().create_timer(.9).timeout
			if is_instance_valid(b) and b.is_inside_tree() and _board==b:done.call(stars_,points))

## Work in the room itself: the paper goes away and the camera leans in.
func _stage(b:Board,title:String,done:Callable,more:=[])->void:
	b.still=still()
	b.sound=ring
	b.play=play
	_board=b
	_title.text=title
	_panel.hide()
	_shade.hide()
	b.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	b.name="Stage"
	add_child(b)
	move_child(b,0)
	var bar:=HBoxContainer.new()
	bar.name="Shutter"
	bar.scale=Vector2.ONE*_unit
	bar.add_theme_constant_override("separation",8)
	bar.add_child(btn("Back",go_back,false,64))
	for extra in more:bar.add_child(extra)
	add_child(bar)
	bar.position=_bounds.position+Vector2(8,8)*_unit
	if done.is_valid():
		b.finished.connect(func(stars_:int,points:int):
			await get_tree().create_timer(1.3).timeout
			if is_instance_valid(b) and b.is_inside_tree() and _board==b:done.call(stars_,points))

# --- pages -----------------------------------------------------------------
func _hub()->void:_hubs.show("hub","")

## Puts a toy into the room in front of her.
func toss(id:String,hex:="")->bool:
	var her:Node3D=play.hero()
	var ahead:=her.global_basis.z.normalized()
	if not play.toys.add(id,her.global_position+Vector3(0,1.15,0)+ahead*.35,ahead*1.1+Vector3(0,1.6,0),hex):return false
	play.main.room.play_emote("cheer")
	return true

## Toys with weight. A tap tosses one into the room; the colour goes on the next.
func _toys()->void:
	var t:Node3D=play.toys
	var cards:=[]
	var toys:=Things.TOYS.keys().filter(func(id):return not "_" in id or "keep:"+id in play.store.data.owned)
	toys.sort_custom(func(a,b):return "_" in a and not "_" in b)
	for id in toys:
		cards.append(tile(art("toy_"+id),Things.TOYS[id][0],func():
			if toss(id):close()))
	cards.append(tile(art("shop_box"),"More in the shop",open.bind("shop:keep")))
	var colours:=line([])
	for c in t.PALETTE:
		var words:=c as String
		var b:=swatch(Color(words) if not words.is_empty() else PAPER,func():
			t.colour=words
			if is_instance_valid(t.last):t.paint(t.last,words)
			toast("Its own colours" if words.is_empty() else ("Painted. New toys match it" if is_instance_valid(t.last) else "The next toy gets this colour")),30)
		if words.is_empty():b.accessibility_name="Its own colours"
		colours.add_child(b)
	var out:int=play.world().toys.size()
	var buttons:=[]
	if is_instance_valid(t.last):buttons.append(btn("Put %s away"%Things.TOYS[t.last.get_meta("toy")[0]][0].to_lower(),func():
		t.tidy(t.last)
		_show_page("toys"),false,150))
	if not t.away.is_empty():buttons.append(btn("Bring them back",func():
		t.bring_back()
		_show_page("toys"),false,140))
	if not t.bodies.is_empty():buttons.append(btn("Tidy all",func():
		t.tidy()
		_show_page("toys"),false,96))
	_fill("Toy box","Drag a toy to throw it, tap it to make it hop. %d of %d out"%[out,Things.TOYS_MAX],column([grid(cards),colours,line(buttons)] if not buttons.is_empty() else [grid(cards),colours]))

func _recipes(kind:String)->void:
	if not Things.DISH_KINDS.has(kind):kind="meal"
	var tabs:=[]
	for k in Things.DISH_KINDS:
		var b:=btn(Things.DISH_KINDS[k],_show_page.bind("cook:"+k),k==kind,96)
		tabs.append(b)
	var cards:=[]
	for id in Things.DISHES:
		if Things.DISHES[id][1]!=kind:continue
		if not play.life.knows(id) and kind=="secret":
			cards.append(tile(art("dish_"+id),"???",toast.bind(play.shop.riddle(id)),"a riddle",true))
			cards[-1].get_child(0).get_child(0).modulate=Color(.25,.12,.2,.28)
			continue
		if not play.life.knows(id):
			cards.append(tile(art("dish_"+id),"???",toast.bind("%s shares this recipe with good friends"%play.town.nick(play.life.sender("r:"+id))),"by mail",true))
			continue
		var got:int=play.store.data.stars.get(id,0)
		var lacks:Array=play.lacking(id)
		cards.append(tile(art("dish_"+id),Things.DISHES[id][0],open.bind("recipe:"+id),"needs "+_named(lacks) if not lacks.is_empty() else ("best: %d stars"%got if got else "new"),not lacks.is_empty()))
	_fill("Kitchen","Cook anything you like, no garden needed." if play.store.data.free_cook else "Pick a recipe. Some want things from the garden or the pond.",column([line(tabs),grid(cards)]))
	tabs[0].get_parent().add_child(btn("Ingredients: free" if play.store.data.free_cook else "Skip ingredients",_free_cook.bind(kind),play.store.data.free_cook,140))
	if kind=="secret":tabs[0].get_parent().add_child(btn("Open the pot",open.bind("mixing"),true,130))
	var last:String=play.store.data.last.get("dish","")
	if last!="" and play.lacking(last).is_empty():tabs[0].get_parent().add_child(btn("Cook the last one again",func():
		_cook={"id":last,"step":0,"sum":0}
		_next_step(),true,180))

## For when you only want to cook: nothing has to be grown or caught first.
func _free_cook(kind:String)->void:
	play.store.data.free_cook=not play.store.data.free_cook
	play.store.dirty=true
	_show_page("cook:"+kind)
	toast("Cook anything, the shelves are full" if play.store.data.free_cook else "Back to garden and pond things")

func _named(ids:Array)->String:
	return ", ".join(ids.map(func(i):return "a fish" if i=="fish" else Things.CROPS[i][0].to_lower()))

func _recipe(id:String)->void:
	if not Things.DISHES.has(id):return _hub()
	if Things.Brew.LIST.has(id):return BrewPages.new(self).blend(id)
	if not play.life.knows(id):return _recipes(Things.DISHES[id][1])
	var d:Array=Things.DISHES[id]
	var lacks:Array=play.lacking(id)
	var steps:=", then ".join(d[3].map(func(s):return Hands.STEP_NAMES[s].to_lower()))
	var buttons:=[]
	if lacks.is_empty():buttons.append(btn("Start cooking",func():
		_cook={"id":id,"step":0,"sum":0}
		_next_step(),true,150))
	else:
		if "fish" in lacks:buttons.append(btn("Go fishing",open.bind("fish"),true))
		if lacks.any(func(x):return x!="fish"):buttons.append(btn("Grow it",open.bind("garden"),true))
	var words:=[text(d[2],17,BERRY,TITLE),text(steps.left(1).to_upper()+steps.substr(1)+".",14)]
	if not lacks.is_empty():words.append(text("Still needs "+_named(lacks)+".",14,MUTED))
	words.append(line(buttons))
	_fill(d[0],Things.DISH_KINDS[d[1]],_pair(art("dish_"+id),column(words,10)))

func _pair(pic:Texture2D,side:Control)->HBoxContainer:
	var h:=HBoxContainer.new()
	h.add_theme_constant_override("separation",14)
	var p:=TextureRect.new()
	p.texture=pic
	p.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	p.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	p.size_flags_horizontal=SIZE_EXPAND_FILL
	p.size_flags_vertical=SIZE_EXPAND_FILL
	h.add_child(p)
	side.size_flags_horizontal=SIZE_EXPAND_FILL
	if side is VBoxContainer:side.alignment=BoxContainer.ALIGNMENT_CENTER
	h.add_child(side)
	return h

func _next_step()->void:
	var d:Array=Things.DISHES[_cook.id]
	_leave()
	if _cook.step>=d[3].size():
		var got:=clampi(int(round(float(_cook.sum)/d[3].size())),1,3)
		play.cooked(_cook.id,got)
		play.burst(play.hero().global_position+Vector3(0,play.tall(),0),"star",12)
		ring("pet")
		page="recipe:"+_cook.id
		var words:=[stars(got,38),text(["","Homemade and charming","Really good!","Perfect!"][got],20,BERRY,TITLE)]
		var id:String=_cook.id
		var buttons:=[btn("Eat it now",_eat.bind(id),true)]
		if _is_table():buttons.append(btn("Serve it",_serve.bind(id)))
		buttons.append(btn("Cook more",_show_page.bind("cook:"+d[1])))
		words.append(line(buttons))
		_fill(d[0],"In the pantry",_pair(art("dish_"+id),column(words,12)))
		return
	var kind:String=d[3][_cook.step]
	var b:=Hands.step_for(kind)
	b.dish_id=_cook.id
	b.needs=d[4]
	b.tint={"drink":Color("#f7a1b5"),"bake":Color("#f3c78a"),"meal":Color("#ef8f62"),"sweet":Color("#c9b0ee"),"secret":Color("#9c82d6")}[d[1]]
	for need in d[4]:
		if Things.CROPS.has(need):b.tint=Color(Things.CROPS[need][1])
	_stage(b,"%s, step %d of %d"%[Hands.STEP_NAMES[kind],_cook.step+1,d[3].size()],func(got:int,_points:int):
		_cook.step+=1
		_cook.sum+=got
		_next_step())

func _is_table()->bool:
	if row.is_empty() or play.row_of(row.id).is_empty():return false
	return Things.use_of(play.Catalog.get_def(row.catalog)) in ["table","desk","cart","plate","cake","cook","cupboard","gazebo"]

func _eat(id:String)->void:
	close()
	play.eat(id)

func _serve(id:String)->void:
	if play.serve(id,row.id):close()
	else:toast("The table is full")

func _pantry()->void:
	var have:Dictionary=play.store.data.pantry
	var cards:=[]
	for id in Things.DISHES:
		if have.has(id):cards.append(tile(art("dish_"+id),Things.DISHES[id][0],open.bind("food:"+id),"x %d"%have[id]))
	for id in play.store.data.basket:
		cards.append(tile(art("fish_honey_koi" if id=="fish" else "crop_"+id),"Fresh fish" if id=="fish" else Things.CROPS[id][0],func():toast("Use it in the kitchen"),"x %d"%play.store.data.basket[id]))
	if cards.is_empty():
		_fill("Pantry","Nothing here yet",_pair(art("dish_cupcake"),column([text("Cook something and it waits here until snack time.",16),line([btn("Cook",open.bind("cook:bake"),true)])],12)))
		return
	_fill("Pantry","Tap a treat to eat it"+(" or set it on the table" if _is_table() else ""),column([grid(cards),line([btn("Cook more",open.bind("cook:meal"),true),btn("Pick and plant",open.bind("garden"))])]))

func _food(id:String)->void:
	if not Things.DISHES.has(id) or not play.store.data.pantry.has(id):return _pantry()
	var buttons:=[btn("Feed Melody",_eat.bind(id),true)]
	if _is_table():buttons.append(btn("Set on the table",_serve.bind(id),false,140))
	_fill(Things.DISHES[id][0],"x %d in the pantry"%play.store.data.pantry[id],_pair(art("dish_"+id),column([text(Things.DISHES[id][2],17,BERRY,TITLE),stars(play.store.data.stars.get(id,0)),line(buttons)],12)))

func _chores()->void:
	var cards:=[]
	for k in Hands.Clean.LOOKS:cards.append(tile(art("icon_clean"),Hands.Clean.LOOKS[k][0],open.bind("clean:"+k)))
	_fill("Cleaning","Rub until it shines",grid(cards))

func _scrub(kind:String)->void:
	if not Hands.Clean.LOOKS.has(kind):kind="dishes"
	var c:=Hands.Clean.new()
	c.kind=kind
	c.item=str(row.get("id",""))
	if c.item.is_empty(): # from the chores list: whatever stands in the room
		for r in play.rows():
			if play.actions(r).any(func(x):return str(x[3])=="clean:"+kind):c.item=r.id
	_stage(c,"Clean the "+Hands.Clean.LOOKS[kind][0].to_lower(),func(got:int,_p:int):
		play.earn(got,"clean")
		_result("Sparkling!",got,"",_show_page.bind("clean:"+kind)))

func _arcade()->void:
	var cards:=[]
	for id in Games.LIST:
		cards.append(tile(art(Games.LIST[id][2]),Games.LIST[id][0],open.bind("game:"+id),"best %d"%play.store.data.best[id] if play.store.data.best.has(id) else "new"))
	cards.append(tile(art("icon_seek"),"Hide and seek",open.bind("seek"),"in the room"))
	_fill("Games","Fourteen little games",grid(cards))

func _game(id:String)->void:
	if not Games.LIST.has(id):return _arcade()
	var g:=Games.make(id)
	g.hint=Games.LIST[id][1]
	_host(g,Games.LIST[id][0],func(got:int,points:int):
		var best:int=play.store.data.best.get(id,0)
		play.store.data.best[id]=maxi(best,points)
		play.earn(got,"game")
		_result(["","Good try!","Well played!","Wonderful!"][got],got,"%d points%s"%[points,", a new best" if points>best else ", best %d"%best],_show_page.bind("game:"+id)))

func _result(words:String,got:int,note:String,again:Callable)->void:
	ring("pet")
	_leave()
	var parts:=[text(words,28,BERRY,TITLE),stars(got,46)]
	if not note.is_empty():parts.append(text(note,16))
	parts.append(line([btn("Again",again,true),btn("Done",go_back)]))
	var v:=column(parts,12)
	v.alignment=BoxContainer.ALIGNMENT_CENTER
	_fill(_title.text,"+%d hearts"%got,v)

func _gallery()->void:
	var cards:=[tile(art("icon_paint"),"Paint a new one",open.bind("paint"),"",false,Vector2(150,128)),tile(art("icon_view"),"Take a photo",open.bind("photo"),"",false,Vector2(150,128)),tile(art("icon_frames"),"Photos from my phone",open.bind("frames"),"",false,Vector2(150,128))]
	# shortcut: the newest 60 pictures, add pages if anyone paints more
	for f in play.store.gallery().slice(0,60):
		cards.append(tile(play.store.picture(f,true),"",open.bind("art:"+f),"",false,Vector2(150,128)))
	_fill("Gallery","Tap a picture to hang it",grid(cards))

func _art(file:String)->void:
	var pic:Texture2D=play.store.picture(file)
	if pic==null:return _gallery()
	_fill("Picture","",_pair(pic,column([btn("Hang on the wall",func():
		if play.hang(file,row.get("id","")):close()
		else:toast("Every wall is full. Take one down first"),true,160),btn("Throw away",func():ask("Throw this picture away? It also comes off the wall.","Throw away",func():
			play.store.drop_picture(file)
			play.refresh()
			go_back()),false,160)],10)))

func _hung(index:int)->void:
	var list:Array=play.world().hung
	if index<0 or index>=list.size():return _gallery()
	_fill("On the wall","",_pair(play.store.picture(list[index].file),column(([btn("Change the frame",open.bind("framing:%d"%index),true,160)] if list[index].item.is_empty() else [])+[btn("Move it",func():
		play.move_painting(index)
		close(),true,160),btn("Take it down",func():
		play.take_down(index)
		close(),false,160),btn("Gallery",open.bind("gallery"),false,160)],10)))

const FILTERS := [["Plain",Color(0,0,0,0),1.,1.],["Peach",Color(1.,.72,.55,.20),1.05,1.1],["Dream",Color(.86,.70,1.,.22),1.08,.95],["Old photo",Color(.80,.62,.38,.28),.98,.45],["Moon",Color(.40,.52,.95,.24),.95,.85]]

func _photo()->void:
	_title.text=""
	_panel.hide()
	_shade.hide()
	var bar:=HBoxContainer.new()
	bar.name="Shutter"
	bar.scale=Vector2.ONE*_unit
	bar.add_theme_constant_override("separation",8)
	bar.add_child(btn("Back",go_back,false,64))
	bar.add_child(btn("New pose",func():
		var options:Array=play.main.room.get_emote_options()
		play.main.room.play_emote(options.pick_random().id),false,92))
	bar.add_child(btn("Filter",func():
		_filter=(_filter+1)%FILTERS.size()
		toast(FILTERS[_filter][0])
		_lens.queue_redraw(),false,72))
	bar.add_child(btn("Snap!",_snap,true,90))
	add_child(bar)
	bar.reset_size()
	bar.position=Vector2(_bounds.get_center().x-bar.size.x*_unit*.5,_bounds.end.y-(bar.size.y+10)*_unit)
	_lens.queue_redraw()

func _lens_rect()->Rect2:
	var h:=size.y*.80
	return Rect2(Vector2(size.x-h*4./3.,size.y*.03)*Vector2(.5,1.),Vector2(h*4./3.,h))

func _draw_lens()->void:
	if page!="photo":return
	var r:=_lens_rect()
	_lens.draw_rect(r,FILTERS[_filter][1])
	for c in [[r.position,Vector2(1,1)],[Vector2(r.end.x,r.position.y),Vector2(-1,1)],[r.end,Vector2(-1,-1)],[Vector2(r.position.x,r.end.y),Vector2(1,-1)]]:
		_lens.draw_line(c[0],c[0]+Vector2(c[1].x*40,0)*_unit,PAPER,5*_unit)
		_lens.draw_line(c[0],c[0]+Vector2(0,c[1].y*40)*_unit,PAPER,5*_unit)

func _snap()->void:
	hide()
	var hud:Control=play.main.hud
	hud.hide()
	await RenderingServer.frame_post_draw
	var full:=get_viewport().get_texture().get_image()
	hud.show()
	show()
	if full==null or full.is_empty():return
	var k:=full.get_width()/get_viewport_rect().size.x
	var r:=_lens_rect()
	full=full.get_region(Rect2i((r.position*k).round(),(r.size*k).round()))
	full.convert(Image.FORMAT_RGBA8)
	full.resize(800,600,Image.INTERPOLATE_LANCZOS)
	var f:Array=FILTERS[_filter]
	if _filter>0:
		full.adjust_bcs(f[2],1.,f[3])
		var tint:=Image.create(800,600,false,Image.FORMAT_RGBA8)
		tint.fill(f[1])
		full.blend_rect(tint,Rect2i(0,0,800,600),Vector2i.ZERO)
	ring("place",1.5)
	StudioPages.new(self).keep(full)

func _time()->void:
	var times:=[]
	for t in [["day","Daytime"],["sunset","Sunset"],["night","Night"],["clock","Real clock"]]:times.append(btn(t[1],func():
		play.set_time(t[0])
		_show_page("time"),play.store.data.time==t[0]))
	var sizes:=[]
	for s in [["small","Small"],["cozy","Cozy"],["big","Big"]]:sizes.append(btn(s[1],func():
		play.set_size(s[0])
		_show_page("time"),play.store.data.size==s[0]))
	var now_:=Time.get_time_dict_from_system()
	_fill("Light and size","It is %02d:%02d outside"%[now_.hour,now_.minute],column([text("What time is it in the house?",17,BERRY,TITLE),line(times),line([btn("Lights off" if play.lit() else "Lights on",func():
		play.flip_lights()
		_show_page("time"),true)]),text("How big is Melody?",17,BERRY,TITLE),line(sizes)],9))

func _choices(rows:Array,now_:String,pick:Callable,back:String)->Array:
	var out:=[]
	for r in rows:out.append(btn(r[1],func():
		pick.call(r[0])
		_show_page(back),now_==r[0]))
	return out

func _weather()->void:
	var w:Node3D=play.weather
	var auto:=[["auto","By itself"]]
	var skies:Array=auto+w.KINDS.keys().map(func(k):return [k,w.KINDS[k][0]])
	var seasons:Array=auto+w.ORDER.map(func(k):return [k,w.SEASONS[k][0]])
	var body:=[text("Weather",17,BERRY,TITLE),line(_choices(skies,play.store.data.weather,w.set_weather,"weather")),
		text("Season",17,BERRY,TITLE),line(_choices(seasons,play.store.data.season,w.set_season,"weather"))]
	var trim:=btn("Season decorations: "+("on" if play.store.data.garland else "off"),func():
		w.set_garland(not play.store.data.garland)
		_show_page("weather"),play.store.data.garland,220)
	body.append(line([trim]))
	body.append(text(w.SEASONS[w.season()][1]+". Tap puddles, leaf piles and snow in a garden room." if w.outdoors() else "Indoors you see it over the walls. In a garden or porch room it falls all around her.",14))
	_fill("Weather",w.KINDS[w.sky()][1],column(body,8))

var _guests:Array=[]
var _treats:Array=[]
func _party()->void:
	var p:Node3D=play.party
	if p.on():
		_fill("Tea party","The cups are still warm",_pair(art("icon_party"),column([text("Your guests are on the quilt with Melody.",16),line([btn("Watch",close,true),btn("End it early",func():
			p.stop()
			_show_page("party"),false,140)])],12)))
		return
	var have:Dictionary=play.store.data.pantry
	_treats=_treats.filter(func(d):return have.has(d))
	if have.is_empty():
		_fill("Tea party","No treats yet",_pair(art("icon_party"),column([text("A party needs something to nibble. Cook or bake first.",16),line([btn("Bake",open.bind("cook:bake"),true),btn("Cook",open.bind("cook:meal"))])],12)))
		return
	var me:String=play.main.room.get_character_design().get("model","")
	var cards:=[]
	for d in have:
		cards.append(tile(art("dish_"+d),Things.DISHES[d][0],_pick.bind(_treats,d,3),"On the quilt" if d in _treats else "x %d"%have[d]))
		if d in _treats:_chosen(cards[-1])
	for e in p.Atelier.INDEX.data:
		if e.id==me:continue
		var met:=int(play.store.data.friends.get(e.id,0))
		cards.append(tile(art("guest_"+e.id),e.name,_pick.bind(_guests,e.id,2),"Coming!" if e.id in _guests else ("%d tea%s together"%[met,"" if met==1 else "s"] if met>0 else "New friend")))
		if e.id in _guests:_chosen(cards[-1])
	var ready:=not _treats.is_empty() and not _guests.is_empty()
	var go:=btn("Start the party",func():
		if p.start(_guests.duplicate(),_treats.duplicate()):
			close()
		else:toast("Clear a bit of floor first. The quilt is big"),true,180)
	go.disabled=not ready
	_fill("Tea party","Pick up to 3 treats and 2 guests",column([grid(cards),line([go,btn("Surprise me",func():
		_treats.assign([have.keys().pick_random()])
		var all:Array=p.Atelier.INDEX.data.map(func(e):return e.id).filter(func(id):return id!=me)
		all.shuffle()
		_guests.assign(all.slice(0,2))
		_show_page("party"),false,140)])],8))

func _chosen(b:Button)->void:
	for k in ["normal","hover","focus","pressed"]:b.add_theme_stylebox_override(k,_style(Color("#ffe1e8"),BERRY,4,16))

func _pick(list:Array,id:String,most:int)->void:
	if id in list:list.erase(id)
	else:
		if list.size()>=most:list.pop_front()
		list.append(id)
	var scroll:=_scroll_of(_body)
	var at:=scroll.scroll_vertical if scroll else 0
	_show_page("party")
	await get_tree().process_frame # keep the place in the list
	scroll=_scroll_of(_body)
	if scroll and page=="party":scroll.scroll_vertical=at

func _scroll_of(n:Node)->ScrollContainer:
	for c in n.find_children("*","ScrollContainer",true,false):
		if not c.is_queued_for_deletion():return c
	return null

func _music()->void:
	var sound:Node=play.main.sound
	var on:String=play.tune()
	var body:=[line(_choices([["auto","Fits the moment"],["mix","Mix them all"],["off","Quiet"]],play.store.data.music,play.set_music,"music")+([btn("Next song",func():
		play.next_song()
		_show_page("music"))] if play.songs().size()>1 and play.store.data.music in ["auto","mix"] else []))]
	for shelf in [["Melody sings",sound.Songs.MELODY],["The tiny band",sound.Songs.BAND]]:
		var cards:=[]
		for id in shelf[1]:
			var s:Array=shelf[1][id]
			var plays:bool=id not in play.store.data.songs_off
			cards.append(column([tile(art(s[3]),s[0],func():
				play.set_music(id)
				_show_page("music"),"Playing" if id==on else s[1],not plays,Vector2(168,112)),btn("On" if plays else "Off",func():
				play.switch_song(id,not plays)
				_show_page("music"),plays,168)],3))
			cards[-1].size_flags_horizontal=SIZE_SHRINK_CENTER
			cards[-1].get_child(1).accessibility_name=s[0]+(", on" if plays else ", off")
		body.append_array([text(shelf[0],17,BERRY,TITLE),line(cards)])
	body.append_array([text("Little music box",17,BERRY,TITLE),line(_choices(sound.TUNES.keys().map(func(k):return [k,sound.TUNES[k].name]),play.store.data.music,play.set_music,"music"))])
	var s:=ScrollContainer.new()
	s.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	s.scroll_deadzone=12
	s.size_flags_vertical=SIZE_EXPAND_FILL
	var all:=column(body,8)
	all.size_flags_vertical=SIZE_FILL
	s.add_child(all)
	_fill("Music box",("Now: "+(sound.Songs.row(on)[0] if sound.TUNES.get(on)==null else sound.TUNES[on].name)) if not on.is_empty() else "All quiet",s)

func _routine()->void:
	var on:bool=play.store.data.routine
	_fill("Her own day","On" if on else "Off",_pair(art("icon_routine"),column([text("When you put the phone down for a moment, Melody uses the room by herself. She plays and gardens by day, slows down at sunset and naps at night. Touch the screen and she is yours again.",16),
		text("Hearts only come from playing together.",14),line([btn("Turn off" if on else "Turn on",func():
			play.set_routine(not on)
			_show_page("routine"),true,140)])],12)))

func _mail()->void:
	var n:int=play.store.data.letter%Things.LETTERS.size()
	var l:Array=Things.LETTERS[n]
	var said:=text(l[1],19,INK,TITLE)
	_fill("Letters","From "+l[0],_pair(art("icon_mail"),column([said,line([btn("Send a heart back",func():
		play.store.data.letter+=1
		play.earn(1,"mail")
		toast("Off it flies")
		_show_page("note"),true,150),btn("Write a note",open.bind("notebook"))])],16)))

func _houses()->void:
	var cards:=[]
	for id in Houses.PLANS:
		var h:Array=Houses.PLANS[id]
		cards.append(tile(art(h[3]),h[0],func():ask(h[1]+" It opens as a new world. Your rooms stay as they are.","Move in",func():
			close()
			play.main.move_into(id)),"%d rooms"%h[4].size(),false,Vector2(150,132)))
	_fill("New houses","Furnished and ready. Go back to your other rooms any time from Room",grid(cards))

func _wishes()->void:
	var cards:=[]
	var data:Dictionary=play.store.data
	for i in play.store.wishes():
		var w:Array=Things.WISHES[i]
		var done:bool=i in data.claimed
		cards.append(tile(art("crop_starflower"),w[2],(func():toast("Five hearts, done!")) if done else _hubs.wish.bind(w[0]),"done" if done else "%d of %d"%[mini(w[1],data.counts.get(w[0],0)),w[1]],not done,Vector2(230,140)))
	_fill("Today's wishes","Three new ones every day, five hearts each",grid(cards))

func _kept()->void:
	var have:Array=play.store.data.kept
	var words:=have.map(func(f):return text(f.left(1).to_upper()+f.substr(1),16))
	if words.is_empty():words=[text("Rummage in drawers, chests and baskets. Something always turns up.",16)]
	var s:=ScrollContainer.new()
	s.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	s.add_child(column(words,8))
	_fill("Treasures","%d of %d found"%[have.size(),Things.FINDS.size()],s)

class Piano extends Board:
	const WHITE := [0,2,4,5,7,9,11,12,14,16,17,19,21,23]
	const BLACK := {0:1,1:3,3:6,4:8,5:10,7:13,8:15,10:18,11:20,12:22}
	const SONG := [0,0,7,7,9,9,7,5,5,4,4,2,2,0]
	var lit:={}
	var last:=-1
	var at_note:=0
	func begin()->void:hint="Follow the hearts, or play your own tune"
	func key_at(p:Vector2)->int:
		if p.y<70 or p.y>275:return -1
		for i in BLACK:
			if Rect2(20+(i+1)*40-13,70,26,120).has_point(p):return BLACK[i]
		var i:=int((p.x-20)/40.)
		return WHITE[i] if p.x>=20 and i<14 else -1
	func press(p:Vector2)->void:
		last=-1
		drag(p,Vector2.ZERO)
	func drag(p:Vector2,_by:Vector2)->void:
		var k:=key_at(p)
		if k<0 or k==last:return
		last=k
		lit[k]=1.
		ring_out("note",pow(2.,k/12.))
		pop(["la","do","mi","sol"][rng.randi()%4],p-Vector2(0,30))
		if k==SONG[at_note]:at_note=(at_note+1)%SONG.size()
	func tick(dt:float)->void:
		for k in lit.keys():
			lit[k]-=dt*3.
			if lit[k]<=0.:lit.erase(k)
	func paint()->void:
		box(Rect2(4,10,592,276),Color("#f7b4c2"),26,Color("#e58fa4"),4)
		for i in 7:shape("heart",Vector2(60+i*80,42),22,Color.WHITE)
		for i in 14:
			var on:float=lit.get(WHITE[i],0.)
			box(Rect2(21+i*40,70+on*4,38,205),Color.WHITE.lerp(Color("#ffd98a"),on),9,Color("#ecd3c6"),1)
			if WHITE[i]==SONG[at_note]:shape("heart",Vector2(40+i*40,250),22+sin(clock*5.)*2.,Color("#ee5b73"))
		for i in BLACK:box(Rect2(20+(i+1)*40-13,70+lit.get(BLACK[i],0.)*4,26,120),Color("#5a3440").lerp(Color("#b79ae6"),lit.get(BLACK[i],0.)),7)
