extends RefCounted
## The photo studio, the decorating table, the album and the share codes.
const Data := preload("res://play/studio_data.gd")
const Studio := preload("res://play/studio.gd")
const View := preload("res://ui/play/photo_view.gd")
const Codes := preload("res://play/codes.gd")
const Poses := preload("res://scene/atelier_poses.gd")
static var now := {"set":"cherry","pose":"peace","tab":"pose"} # kept while the game runs
static var pasted := ""
static var leaf := 0
var s # the sheet
var b:Studio
var strip:ScrollContainer
var view:View
var side:VBoxContainer
var tab:="friends"
var _busy:=false

func _init(sheet)->void:s=sheet
func show(page:String,arg:String)->void:call(page,arg)

# --- the studio ------------------------------------------------------------------
func studio(_arg:String)->void:
	b=Studio.new()
	b.set_id=now.set
	b.pose_id=now.pose
	s._stage(b,"Photo studio",Callable())
	b.set_meta("pages",self)
	b.resized.connect(_lay)
	_lay()

func _lay()->void:
	for n in ["Left","Right","Strip"]:
		if b.has_node(n):
			var old:=b.get_node(n)
			b.remove_child(old)
			old.queue_free()
	var k:float=s._unit
	var safe:Rect2=s._bounds
	var left:=VBoxContainer.new()
	left.name="Left"
	for t in [["pose","Poses"],["set","Places"],["face","Faces"]]:
		left.add_child(s.btn(t[1],func():
			now.tab=t[0]
			_lay(),now.tab==t[0],84))
	left.add_child(s.btn("Surprise",func():
		now.set=Data.SETS.keys().pick_random()
		now.pose=Poses.TABLE.keys().pick_random()
		b.build(now.set)
		b.strike(now.pose)
		_sound("shutter",1.2),false,84))
	var right:=VBoxContainer.new()
	right.name="Right"
	right.add_child(s.btn("Snap!",snap,true,88))
	right.add_child(s.btn("Closer",func():b.closer(.86),false,88))
	right.add_child(s.btn("Further",func():b.closer(1.16),false,88))
	right.add_child(s.btn("Turn her",func():b.turn_her(PI/6.),false,88))
	for side_ in [left,right]:
		side_.scale=Vector2.ONE*k
		side_.add_theme_constant_override("separation",5)
		b.add_child(side_)
		side_.reset_size()
	left.position=safe.position+Vector2(8,58)*k
	right.position=Vector2(safe.end.x-(right.size.x+8)*k,safe.position.y+58*k)
	strip=ScrollContainer.new()
	strip.name="Strip"
	strip.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	strip.scroll_deadzone=12
	strip.scale=Vector2.ONE*k
	var top:float=b.size.y*(Studio.LENS.position.y+Studio.LENS.size.y)+6*k
	strip.position=Vector2(safe.position.x+6*k,top)
	strip.size=Vector2(safe.size.x/k-12,(safe.end.y-top)/k-2)
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",5)
	strip.add_child(row)
	b.add_child(strip)
	var tall:=maxf(60.,strip.size.y-12)
	match now.tab:
		"pose":
			for id in Poses.TABLE:_card(row,"pose_"+id,Poses.TABLE[id][0],now.pose==id,Vector2(82,tall),func():
				now.pose=id
				b.strike(id))
		"set":
			for id in Data.SETS:_card(row,"set_"+id,Data.SETS[id][0],now.set==id,Vector2(112,tall),func():
				now.set=id
				b.build(id))
		"face":
			for m in Data.MOODS:row.add_child(s.btn(m[1],func():s.play.main.room.set_character_mood(m[0]),s.play.main.room.get_character_performance().mood==m[0],104))

func _card(row:HBoxContainer,pic:String,words:String,on:bool,size_:Vector2,go:Callable)->void:
	var c:Button=s.tile(s.art(pic),words,func():
		_sound("select",1.1)
		go.call(),"",false,size_)
	row.add_child(c)
	c.pressed.connect(func():
		for other in row.get_children():other.modulate=Color.WHITE
		c.modulate=Color(1.,.86,.90))
	if on:c.modulate=Color(1.,.86,.90)

func _sound(kind:String,pitch:float)->void:s.ring("place" if kind=="shutter" else kind,pitch)

func snap()->void:
	if _busy:return
	_busy=true
	var photo:Image=await b.snap()
	_busy=false
	if not is_instance_valid(b) or not b.is_inside_tree():return
	_sound("shutter",1.5)
	keep(photo)

## Any new photo of her goes into the album and onto the decorating table.
func keep(photo:Image)->bool:
	var album=s.play.album
	var shot:Dictionary=album.add(photo)
	if shot.is_empty():
		s.toast("The album is full. Throw a photo away first" if album.shots.size()>=Data.MOST_SHOTS else "Could not save the photo. Is there room on the phone?")
		return false
	s.play.earn(1,"photo")
	s.open("decorate:"+shot.file)
	return true

# --- the decorating table ------------------------------------------------------------
func decorate(file:String)->void:
	var album=s.play.album
	var real:Dictionary=album.find(file)
	if real.is_empty():return photos("")
	var work:Dictionary=real.duplicate(true)
	var source:Image=album.editable_source(real)
	if source==null or source.is_empty():
		s.toast("The original can't be read. Your saved photo hasn't been changed.")
		s._show_page("shot:"+file)
		return
	view=View.new(work,ImageTexture.create_from_image(source),true)
	view.name="Photo"
	view.changed.connect(_tools)
	var frame:=AspectRatioContainer.new()
	frame.ratio=4./3.
	frame.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	frame.size_flags_vertical=Control.SIZE_EXPAND_FILL
	frame.size_flags_stretch_ratio=1.35
	frame.add_child(view)
	side=s.column([],6)
	var both:=HBoxContainer.new()
	both.add_theme_constant_override("separation",10)
	both.add_child(frame)
	both.add_child(side)
	# Going back keeps the decorations too: nothing she made is ever lost.
	both.tree_exiting.connect(func():
		if not _busy and work!=real:_save_on_leave(real,work))
	s._fill("Decorate","Drag a sticker to move it. Pull its little knob to turn it or make it bigger",both)
	_side()

## Done must not open a photo that is still being composed. On a device the
## renderer needs two frames before the JPEG and its small copy can be replaced.
func _finish_edit()->void:
	if _busy:return
	var file:String=view.shot.file
	var real:Dictionary=s.play.album.find(file)
	if real.is_empty():return
	var current:WeakRef=weakref(view)
	_busy=true
	var ok:=true
	if view.shot!=real or s.play.store.load_picture(file)==null:
		# A tapped button may stay pressed for several frames on a busy phone.
		view.process_mode=Node.PROCESS_MODE_DISABLED
		side.process_mode=Node.PROCESS_MODE_DISABLED
		ok=await _commit(real,view.shot.duplicate(true))
	_busy=false
	# If the owner went Back or closed the sheet, never steal navigation.
	var editor:=current.get_ref() as Control
	if editor==null or not editor.is_inside_tree():return
	editor.process_mode=Node.PROCESS_MODE_INHERIT
	side.process_mode=Node.PROCESS_MODE_INHERIT
	if ok:s._show_page("shot:"+file)

func _save_on_leave(real:Dictionary,work:Dictionary)->void:
	# The button callbacks that normally retain this short-lived page are
	# being detached. Keep its helpers available until the save completes.
	var owner_:RefCounted=self
	var ok:=await _commit(real,work.duplicate(true))
	# A synchronous save completes while the editor is still on screen;
	# the subsequent navigation already reads the new image in this case.
	if ok:
		var sheet=owner_.s
		if is_instance_valid(sheet) and sheet.is_inside_tree() and sheet.visible and sheet.page in ["photos","shot:"+real.file]:
			sheet._show_page(sheet.page)

func _commit(real:Dictionary,work:Dictionary)->bool:
	var play_=s.play
	if not await play_.album.finish(play_,real,work):
		if is_instance_valid(s):s.toast("Could not save that. Is there room on the phone?")
		return false
	play_._arts.erase(real.file)
	play_.refresh()
	return true

func _side()->void:
	for c in side.get_children():
		side.remove_child(c)
		c.queue_free()
	var tabs:=[]
	for g in Data.STICKERS:tabs.append([g,Data.STICKERS[g][0]])
	tabs+=[["frames","Frames"],["looks","Colours"],["say","My words"]]
	side.add_child(s.line(tabs.map(func(t):return s.btn(t[1],func():
		tab=t[0]
		_side(),tab==t[0],74))))
	var shot:Dictionary=view.shot
	match tab:
		"frames":
			var cards:=[s.tile(null,"No frame",func():_put("frame",-1),"",shot.frame<0,Vector2(104,92))]
			for i in Data.FRAMES.size():cards.append(s.tile(s.art("photo_%d_small"%i),Data.FRAMES[i],func():_put("frame",i),"",false,Vector2(104,92)))
			side.add_child(s.grid(cards))
		"looks":side.add_child(s.grid(Data.LOOKS.keys().map(func(id):return s.btn(Data.LOOKS[id][0],func():_put("look",id),shot.look==id,122))))
		"say":
			var box:=s.column([],8) as VBoxContainer
			var say:=_field("A ribbon with your words",24,"")
			box.add_child(say)
			box.add_child(s.line([s.btn("Add the ribbon",func():
				if not say.text.strip_edges().is_empty():_add("say:"+say.text.strip_edges()),true,150)]))
			var under:=_field("Words under the photo",40,shot.words)
			under.text_changed.connect(func(w):
				shot.words=w.strip_edges()
				view.again())
			box.add_child(under)
			side.add_child(box)
		_:side.add_child(s.grid(Data.STICKERS[tab][1].map(func(id):return s.tile(s.art("sticker_"+id),"",_add.bind(id),"",false,Vector2(66,66)))))
	var foot:Control=s.line([])
	foot.name="Foot"
	side.add_child(foot)
	_tools()

func _field(hint:String,most:int,words:String)->LineEdit:
	var f:=LineEdit.new()
	f.text=words
	f.placeholder_text=hint
	f.max_length=most
	f.custom_minimum_size=Vector2(200,44)
	f.accessibility_name=hint
	f.add_theme_font_override("font",s.TITLE)
	f.add_theme_font_size_override("font_size",17)
	f.add_theme_color_override("font_color",s.BERRY)
	f.add_theme_color_override("font_placeholder_color",s.MUTED)
	f.add_theme_stylebox_override("normal",s._style(Color("#fffdf8"),s.THREAD,2,14,8))
	return f

func _put(field:String,value:Variant)->void:
	view.shot[field]=value
	view.again()
	if field=="look":_side()

func _add(id:String)->void:
	var all:Array=view.shot.stickers
	if all.size()>=Data.MOST_STICKERS:return s.toast("That photo is full. Take a sticker off first")
	# New ones land in a loose ring, never all on one spot over her face.
	var a:=all.size()*2.4-2.2
	all.append([id,.5+cos(a)*.30,.46+sin(a)*.28,.42 if id.begins_with("say:") else .24,0.,1.])
	view.picked=all.size()-1
	view.again()
	_sound("select",1.3)
	_tools()

func _tools()->void:
	if not side.has_node("Foot"):return
	var foot:=side.get_node("Foot")
	for c in foot.get_children():
		foot.remove_child(c)
		c.queue_free()
	var all:Array=view.shot.stickers
	if view.picked>=0 and view.picked<all.size():
		foot.add_child(s.btn("Flip",func():
			all[view.picked][5]*=-1.
			view.again(),false,58))
		foot.add_child(s.btn("To front",func():
			all.append(all.pop_at(view.picked))
			view.picked=all.size()-1
			view.again(),false,82))
		foot.add_child(s.btn("Take off",func():
			all.remove_at(view.picked)
			view.picked=-1
			view.again()
			_tools(),false,84))
	foot.add_child(s.btn("Done",_finish_edit,true,80))

# --- the album ------------------------------------------------------------------------
func photos(_arg:String)->void:
	var album=s.play.album
	album.tidy()
	if album.shots.is_empty():
		return s._fill("Photo album","No photos yet",s.column([s.text("Dress Melody up, pick a place and a pose, and snap!",17),s.line([s.btn("Open the studio",s.open.bind("studio"),true,160)])],14))
	var book:=Book.new()
	book.album=album
	book.calm=s.still()
	book.leaf=leaf
	book.turned.connect(func(n):
		leaf=n
		s.ring("select",.9))
	book.opened.connect(func(file):s.open("shot:"+file))
	s._fill("Photo album","%d of %d photos"%[album.shots.size(),Data.MOST_SHOTS],s.column([book,s.line([s.btn("Page back",func():book.turn(-1),false,110),s.btn("New photo",s.open.bind("studio"),true,120),s.btn("Next page",func():book.turn(1),false,110)])],6))

func shot(file:String)->void:
	var album=s.play.album
	var one:Dictionary=album.find(file)
	var pic:Texture2D=s.play.store.picture(file)
	if one.is_empty():return photos("")
	var buttons:=[]
	var note:String=one.words
	var saved:=pic!=null
	if not saved:
		var raw:Image=album.raw(one)
		if raw!=null and not raw.is_empty():pic=ImageTexture.create_from_image(raw)
		note="The saved picture can't be read."
	if pic and album.has_original(one):
		buttons.append(s.btn("Decorate",s.open.bind("decorate:"+file),true,170))
	elif saved:
		note="Only the finished photo remains. You can still hang it on a wall."
	if saved:buttons.append(s.btn("Hang on the wall",func():
		if s.play.hang(file,""):s.close()
		else:s.toast("Every wall is full. Take one down first"),false,170))
	buttons.append(s.btn("Album",s.open.bind("photos"),false,170))
	buttons.append(s.btn("Throw away",func():s.ask("Throw this photo away? It also comes off the wall.","Throw away",func():
		album.drop(one)
		s.play.refresh()
		s.open("photos")),false,170))
	var actions:Control=s.column(buttons,9)
	s._fill("Photo",note,s._pair(pic,actions) if pic else actions)

## Two pages with tape, tilted photos and a leaf that turns.
class Book extends Control:
	signal turned(leaf:int)
	signal opened(file:String)
	const PER := 6
	var album
	var leaf:=0
	var calm:=false
	var _going:=0
	var _k:=1.
	var _pics:={}
	var _from:=Vector2.ZERO

	func _init()->void:
		size_flags_horizontal=SIZE_EXPAND_FILL
		size_flags_vertical=SIZE_EXPAND_FILL
		custom_minimum_size=Vector2(320,180)
		mouse_filter=MOUSE_FILTER_STOP
		accessibility_name="Photo album"

	func leaves()->int:return maxi(1,ceili(album.shots.size()/float(PER)))
	func _ready()->void:leaf=clampi(leaf,0,leaves()-1)

	func turn(by:int)->void:
		if _k<1. or leaf+by<0 or leaf+by>=leaves():return
		_going=by
		_k=1. if calm else 0.
		leaf+=by
		turned.emit(leaf)
		queue_redraw()

	func _process(dt:float)->void:
		if _k>=1.:return
		_k=minf(1.,_k+dt*2.6)
		queue_redraw()

	func _slot(i:int)->Rect2:
		var half:=Vector2(size.x*.5,size.y)
		var right:=i>=3
		var w:=minf(half.x*.43,half.y*.40*4./3.)
		var box:=Vector2(w,w*.75)
		var p:Vector2=[Vector2(.27,.28),Vector2(.73,.34),Vector2(.48,.75)][i%3]
		return Rect2(Vector2(half.x if right else 0.,0)+p*half-box*.5,box)

	func _pic(file:String)->Texture2D:
		if not _pics.has(file):_pics[file]=album.store.picture(file,true)
		return _pics[file]

	func _page(which:int,right:bool,wide:=1.)->void:
		var mid:=size.x*.5
		draw_set_transform(Vector2(mid*(1.-wide),0),0,Vector2(wide,1))
		var r:=Rect2(Vector2(mid if right else 0.,0),Vector2(mid,size.y)).grow(-3)
		var box:=StyleBoxFlat.new()
		box.bg_color=Color("#fff3e4")
		box.border_color=Color("#eebfca")
		box.set_border_width_all(2)
		box.set_corner_radius_all(14)
		draw_style_box(box,r)
		for i in 9:draw_circle(Vector2(mid+(9. if right else -9.),size.y*(i+.5)/9.),2.6,Color("#e9a9b9"))
		for i in 3:
			var n:=which*PER+i+(3 if right else 0)
			if n>=album.shots.size():break
			var s_:=_slot(i+(3 if right else 0))
			var tilt:float=[-.05,.04,-.02][(n*7+i)%3]
			var c:=s_.get_center()
			draw_set_transform(Vector2(mid*(1.-wide)+c.x*wide,c.y),tilt*wide,Vector2(wide,1))
			var card:=Rect2(-s_.size*.5-Vector2(5,5),s_.size+Vector2(10,18))
			draw_rect(Rect2(card.position+Vector2(2,3),card.size),Color(.35,.15,.25,.16))
			draw_rect(card,Color("#fffdfa"))
			var pic:=_pic(album.shots[n].file)
			if pic:draw_texture_rect(pic,Rect2(-s_.size*.5,s_.size),false)
			var words:String=album.shots[n].words
			if not words.is_empty():draw_string(Board.TITLE,Vector2(-s_.size.x*.5,s_.size.y*.5+10),words,HORIZONTAL_ALIGNMENT_CENTER,s_.size.x,9,Board.BERRY)
			draw_rect(Rect2(Vector2(-16,-s_.size.y*.5-11),Vector2(32,11)),Color(["#f9b9c9","#bfe3cf","#cfc0f2","#ffe19a"][n%4],.85))
			draw_set_transform(Vector2(mid*(1.-wide),0),0,Vector2(wide,1))
		draw_set_transform(Vector2.ZERO)

	func _draw()->void:
		var was:=leaf-_going
		if _k>=1.:
			_page(leaf,false)
			_page(leaf,true)
			return
		var fwd:=_going>0
		_page(was if fwd else leaf,false)
		_page(leaf if fwd else was,true)
		# The leaf itself: first its old face folds away, then the new one opens.
		var k:=smoothstep(0.,1.,_k)
		if k<.5:_page(was,fwd,cos(k*PI))
		else:_page(leaf,not fwd,-cos(k*PI))

	func _gui_input(e:InputEvent)->void:
		if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
		accept_event()
		if e.pressed:
			_from=e.position
			return
		var by:Vector2=e.position-_from
		if absf(by.x)>40.:return turn(1 if by.x<0 else -1)
		if _k<1.:return
		for i in PER:
			var n:=leaf*PER+i
			if n<album.shots.size() and _slot(i).grow(5).has_point(e.position):return opened.emit(album.shots[n].file)
	const Board := preload("res://play/board.gd")

# --- share codes ------------------------------------------------------------------------
func codes(_arg:String)->void:
	var main:Node=s.play.main
	var give:=[s.text("Send",19,s.BERRY,s.TITLE),s.text("Copies a code. Paste it in a chat with a friend who has the game.",14),
		s.btn("Copy her outfit",func():_copy(Codes.look(s.play.outfits.now().merged({"name":""})),"Outfit"),true,190),
		s.btn("Copy this room",func():_copy(_room(false),"Room"),true,190),
		s.btn("Copy the whole home",func():_copy(_room(true),"Home"),false,190)]
	if s.play.town.on():give=[give[0],give[1],give[2],s.text("Go home to copy a room.",14)]
	var box:=TextEdit.new()
	box.text=pasted
	box.placeholder_text="Paste a friend's code here"
	box.accessibility_name="Code from a friend"
	box.wrap_mode=TextEdit.LINE_WRAPPING_BOUNDARY
	box.custom_minimum_size=Vector2(200,76)
	box.size_flags_vertical=Control.SIZE_EXPAND_FILL
	box.add_theme_font_override("font",s.FONT)
	box.add_theme_font_size_override("font_size",12)
	box.add_theme_color_override("font_color",s.INK)
	box.add_theme_color_override("font_placeholder_color",s.MUTED)
	box.add_theme_stylebox_override("normal",s._style(Color("#fffdf8"),s.THREAD,2,14,8))
	box.add_theme_stylebox_override("focus",s._style(Color("#fffdf8"),s.BERRY,2,14,8))
	box.text_changed.connect(func():pasted=box.text.left(Codes.MOST+1))
	var take:=[s.text("Get",19,s.BERRY,s.TITLE),box,s.line([s.btn("Paste",func():
		pasted=DisplayServer.clipboard_get().left(Codes.MOST+1)
		box.text=pasted,false,84),s.btn("Open it",func():open_code(pasted),true,100)])]
	var both:=HBoxContainer.new()
	both.add_theme_constant_override("separation",18)
	both.add_child(s.column(give,9))
	both.add_child(s.column(take,9))
	s._fill("Share codes","Photos and drawings stay on your phone and are never in a code",both)

func _room(whole:bool)->String:
	var main:Node=s.play.main
	var name_:=""
	for w in main.world_save.list_worlds():
		if w.id==main.world_save.get_active_id():name_=w.name
	return Codes.room(main._capture_state(),name_,whole)

func _copy(code:String,what:String)->void:
	if code.is_empty():
		var hint:String={"Home":"Try copying one room instead","Room":"Try sharing a less crowded room","Outfit":"Try a simpler outfit"}.get(what,"Try a smaller selection")
		s.toast("That %s is too large to share. %s" % [what.to_lower(),hint])
		return
	DisplayServer.clipboard_set(code)
	s.ring("place",1.3)
	s.toast("%s copied, %d letters. Now paste it in a chat"%[what,code.length()] if code.length()<15000 else "%s copied, but it is very long (%d letters). Some chat apps cut it"%[what,code.length()])

func open_code(words:String)->bool:
	var got:=Codes.read(words)
	if got.has("why"):
		s.toast(got.why)
		return false
	if got.kind=="LOOK":
		var one:=Codes.as_look(got.data)
		if one.is_empty():
			s.toast("This game does not know that outfit. Is it a newer version?")
			return false
		var book=s.play.outfits
		if book.looks.size()>=book.MOST:
			s.toast("The outfit book is full. Remove a look first")
			return false
		book.looks.append(one)
		if not book.save():
			book.looks.pop_back()
			s.toast("That did not save. Is there room on the phone?")
			return false
		pasted=""
		s.open("outfit:%d"%(book.looks.size()-1))
		s.toast("A new look for the outfit book!")
		return true
	var main:Node=s.play.main
	var state:=Codes.as_state(got.data)
	if state.is_empty() or main.world_save._validated(state).is_empty():
		s.toast("This game does not know that room. Is it a newer version?")
		return false
	var name_:String=main.world_save._name(got.data.get("name",""))
	if name_.is_empty():name_="From a friend"
	s.ask("\"%s\" has %d rooms and %d things. It opens as a new world. Your own rooms stay as they are."%[name_,got.data.house.rooms.size(),Codes.things(got.data)],"Open it",func():
		pasted=""
		s.close()
		main.move_to_state(name_,state))
	return true
