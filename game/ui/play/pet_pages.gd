extends RefCounted
## The pet pages of the paper sheet: choosing, caring, dressing and teaching.
const Pets := preload("res://play/pets_data.gd")
const Shop := preload("res://play/shop_data.gd")
const View := preload("res://ui/play/pet_view.gd")
var s # the sheet
var pets:Node3D

func _init(sheet)->void:
	s=sheet
	pets=sheet.play.pets

func show(page:String,arg:String)->void:
	if page!="pets" and pets.pet==null:page="pets"
	if page=="pets":_choose(arg)
	else:call(page,arg)

func _stage(side:=232.)->Control:
	var v:=View.new(pets.pet.id,s.play.still(),side)
	v.pet.dye(pets.mine().dyes)
	v.pet.wear(pets.mine().wear,pets.mine().colours)
	return v

func _beside(left:Control,right:Control)->HBoxContainer:
	var h:=HBoxContainer.new()
	h.add_theme_constant_override("separation",12)
	h.add_child(left)
	right.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	right.size_flags_vertical=Control.SIZE_EXPAND_FILL
	h.add_child(right)
	return h

func _again(page:String)->void:s._show_page(page)

func _tabs(names:Array,page:String,now:String)->Control:
	return s.line(names.map(func(n):return s.btn(n[1],_again.bind(page+":"+n[0]),n[0]==now,92)))

# --- choosing ------------------------------------------------------------------
func _choose(kind:String)->void:
	var kinds:=["Fluffy","Farm and water","Magic"]
	if kind not in kinds:kind=Pets.LIST[s.play.store.data.pet].kind if s.play.store.data.pet!="" else kinds[0]
	var foot:=[]
	if pets.pet:foot=[s.btn("Back to %s"%pets.called(),_again.bind("pet"),true,170)]
	s._fill("Pets","One comes out to play, the others wait at home. All free",s.column([_tabs(kinds.map(func(k):return [k,k]),"pets",kind),s.grid(_cards(kind)),s.line(foot)]))

func _cards(kind:String)->Array:
	var out:=[]
	var store:Dictionary=s.play.store.data
	for id in Pets.LIST:
		var spec:Dictionary=Pets.LIST[id]
		if spec.kind!=kind:continue
		var known:bool=store.pets.has(id)
		var b:Button=s.tile(s.art("pet_"+id),store.pets[id].name if known else spec.name,func():
			pets.adopt(id)
			_again("pet"),Pets.BONDS[Pets.bond(store.pets[id].bond)] if known else spec.mood,false,Vector2(118,132))
		if store.pet==id:s._chosen(b)
		out.append(b)
	return out

# --- one pet ---------------------------------------------------------------------
func pet(_arg:String)->void:
	var m:Dictionary=pets.mine()
	var spec:Dictionary=Pets.LIST[pets.pet.id]
	var name_:=LineEdit.new()
	name_.text=m.name
	name_.max_length=14
	name_.custom_minimum_size=Vector2(150,42)
	name_.accessibility_name="Its name"
	name_.add_theme_font_override("font",s.TITLE)
	name_.add_theme_font_size_override("font_size",19)
	name_.add_theme_color_override("font_color",s.BERRY)
	name_.add_theme_stylebox_override("normal",s._style(Color("#fffdf8"),s.THREAD,2,14,8))
	name_.text_changed.connect(func(words):
		m.name=words.strip_edges() if not words.strip_edges().is_empty() else spec.call
		s.play.store.dirty=true)
	var at:=Pets.bond(m.bond)
	var bar:=ProgressBar.new()
	bar.custom_minimum_size=Vector2(200,16)
	bar.show_percentage=false
	bar.min_value=Pets.bond_need(at)
	bar.max_value=Pets.bond_need(at+1) if at+1<Pets.BONDS.size() else m.bond+1
	bar.value=m.bond
	bar.add_theme_stylebox_override("background",s._style(Color("#ffe9ee"),s.THREAD,1,8,0))
	bar.add_theme_stylebox_override("fill",s._style(Color("#f28ba6"),Color("#f28ba6"),0,8,0))
	var go:=func(what:Callable):return func():
		s.close()
		what.call()
	var acts:Control=s.grid([
		s.tile(s.art("treat_"+(spec.fav if m.fav else "seed_mix")),"Treats",_again.bind("pet_food")),
		s.tile(s.art("tool_petbath"),"Bath",go.call(pets.wash)),
		s.tile(s.art("tool_petbrush"),"Brush",go.call(pets.brush)),
		s.tile(s.art("icon_pets"),"Cuddle",go.call(pets.cuddle)),
		s.tile(s.art("petwear_party_hat") if Pets.WEAR.has("party_hat") else s.art("petwear_"+Pets.WEAR.keys()[0]),"Dress up",_again.bind("pet_wear:hat")),
		s.tile(s.art("icon_paint"),"Fur colors",_again.bind("pet_colour")),
		s.tile(s.art("icon_games"),"Tricks",_again.bind("pet_tricks")),
		s.tile(s.art("toy_ball"),"Fetch",func():
			s.close()
			_throw()),
		s.tile(s.art("icon_routine"),"Nap",go.call(pets.settle))])
	s._fill(spec.name,"%s. Drag to turn it, tap to say hello"%spec.mood,_beside(
		s.column([_stage(),s.btn("Come here",go.call(pets.call_pet),true,140)]),
		s.column([s.line([name_,s.column([s.text(Pets.BONDS[at],15,s.BERRY),bar],2)]),acts,
			s.line([s.btn("Another pet",_again.bind("pets"),false,130),s.btn("Rest at home",func():
				pets.send_home()
				_again("pets"),false,130)])])))

func _throw()->void: # a ball flies from Melody's paws
	var toys:Node3D=s.play.toys
	var her:Node3D=s.play.hero()
	var ahead:=her.global_basis.z.normalized()
	if toys.bodies.is_empty():toys.add("ball",her.global_position+Vector3(0,1.1,0)+ahead*.35,Vector3.ZERO)
	if toys.bodies.is_empty():return
	var b:RigidBody3D=toys.last if is_instance_valid(toys.last) else toys.bodies[0]
	b.freeze=false
	b.sleeping=false
	b.global_position=her.global_position+Vector3(0,1.1,0)+ahead*.35
	b.linear_velocity=ahead*2.2+Vector3(randf_range(-.8,.8),2.,0)
	s.play.main.room.play_emote("cheer")
	pets.fetch(b)

# --- treats ------------------------------------------------------------------------
func pet_food(_arg:String)->void:
	var m:Dictionary=pets.mine()
	var fav:String=Pets.LIST[pets.pet.id].fav
	var cards:=[]
	for id in Pets.TREATS:
		var b:Button=s.tile(s.art("treat_"+id),Pets.TREATS[id] if Pets.TREATS[id] is String else Pets.TREATS[id][0],func():
			s.close()
			pets.feed(id),"favourite!" if m.fav and id==fav else "")
		if m.fav and id==fav:s._chosen(b)
		cards.append(b)
	s._fill("Treats","%s loves one of these best of all"%m.name if not m.fav else "Never run out",s.column([s.grid(cards)]))

# --- dressing up ---------------------------------------------------------------------
func pet_wear(slot:String)->void:
	if not Pets.SLOTS.has(slot):slot="hat"
	var m:Dictionary=pets.mine()
	var stage:=_stage(210.)
	var refresh:=func():
		pets.redress()
		stage.pet.wear(m.wear,m.colours)
		stage.pet.act("spin",1.2)
	var cards:=[]
	var none:Button=s.tile(null,"Nothing",func():
		m.wear.erase(slot)
		pets.redress()
		_again("pet_wear:"+slot))
	if not m.wear.has(slot):s._chosen(none)
	cards.append(none)
	for id in Pets.WEAR:
		if Pets.WEAR[id][1]!=slot or not _mine(id):continue
		var b:Button=s.tile(s.art("petwear_"+id),Pets.WEAR[id][0],func():
			m.wear[slot]=id
			pets.redress()
			_again("pet_wear:"+slot))
		if m.wear.get(slot,"")==id:s._chosen(b)
		cards.append(b)
	var colours:Control=s.line([])
	if m.wear.has(slot):
		var worn:String=m.wear[slot]
		colours.add_child(_own(func():
			m.colours.erase(worn)
			refresh.call()))
		for hex in Pets.DYES:colours.add_child(s.swatch(Color(hex),func():
			m.colours[worn]=hex
			refresh.call(),30))
	var tabs:=[]
	for id in Pets.SLOTS:tabs.append([id,Pets.SLOTS[id][0]])
	cards.append(s.tile(s.art("shop_box"),"More in the shop",s.open.bind("shop:pet")))
	s._fill("Dress up","Wear one from each page at once",_beside(s.column([stage,s.line([s.btn("Done",_again.bind("pet"),true,90),s.btn("Trails",_again.bind("pet_trail"),false,90)])]),s.column([_tabs(tabs,"pet_wear",slot),s.grid(cards),colours])))

func _mine(id:String)->bool:
	return Pets.WEAR.keys().find(id)<Shop.OLD_WEAR or "pet:"+id in s.play.store.data.owned

func pet_trail(_arg:String)->void:
	var data:Dictionary=s.play.store.data
	var cards:=[]
	for id in [""]+data.owned.filter(func(o):return o.begins_with("trail:")).map(func(o):return o.trim_prefix("trail:")):
		var b:Button=s.tile(s.art("trail_"+id) if id!="" else null,Shop.TRAILS[id][0] if id!="" else "Nothing",func():
			pets.set_trail(id)
			_again("pet_trail"))
		if data.trail==id:s._chosen(b)
		cards.append(b)
	cards.append(s.tile(s.art("shop_box"),"More in the shop",s.open.bind("shop:trail")))
	s._fill("Trails","What follows its paws on a walk",s.grid(cards))

func _own(go:Callable)->Button:
	var b:Button=s.swatch(s.PAPER,go,30)
	b.accessibility_name="Its own color"
	b.tooltip_text="Its own color"
	return b

func pet_colour(_arg:String)->void:
	var m:Dictionary=pets.mine()
	var stage:=_stage()
	var parts:=[]
	for i in 3:
		var row:Control=s.line([])
		row.add_child(_own(_dye.bind(i,"",stage)))
		for hex in Pets.DYES:row.add_child(s.swatch(Color(hex),_dye.bind(i,hex,stage),28))
		parts.append(s.text(["Fur","Tummy and face","Markings"][i],16,s.BERRY))
		parts.append(row)
	parts.append(s.line([s.btn("Surprise me",func():
		for i in 3:_dye(i,Pets.DYES.pick_random(),stage),false,130),s.btn("Its own colors",func():
		for i in 3:_dye(i,"",stage),false,140),s.btn("Done",_again.bind("pet"),true,100)]))
	s._fill("Fur colors","The paper dot brings its own color back",_beside(stage,s.column(parts)))

func _dye(i:int,hex:String,stage:Control)->void:
	pets.mine().dyes[i]=hex
	pets.redress()
	stage.pet.dye(pets.mine().dyes)
	stage.pet.joy(.8)
	stage.pet.squish()

# --- tricks ----------------------------------------------------------------------------
func pet_tricks(_arg:String)->void:
	var m:Dictionary=pets.mine()
	var spec:Dictionary=Pets.LIST[pets.pet.id]
	var stage:=_stage(210.)
	var cards:=[s.btn(spec.move_name,_do.bind(spec.move),true,148)]
	for id in Pets.TRICKS:
		var had:int=m.tricks.get(id,0)
		cards.append(s.btn(Pets.TRICKS[id][0]+("" if had>=pets.TRIES else "  %d/%d"%[had,pets.TRIES]),_do.bind(id),had>=pets.TRIES,148))
	var known:int=m.tricks.values().filter(func(n):return n>=pets.TRIES).size()
	s._fill("Tricks","%d of %d learned. Three tries teach a trick"%[known,Pets.TRICKS.size()],_beside(s.column([stage,s.btn("Back",_again.bind("pet"),false,120)]),s.grid(cards)))

func _do(id:String)->void:
	s.close()
	pets.trick(id)
