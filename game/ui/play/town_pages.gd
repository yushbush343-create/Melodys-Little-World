extends RefCounted
## The town map, the neighbors, gifts and the collection book.
const Town := preload("res://play/town_data.gd")
const Fest := preload("res://play/festival_data.gd")
const Things := preload("res://play/things.gd")
var s # the sheet

func _init(sheet)->void:s=sheet
func show(page:String,arg:String)->void:call(page,arg)

func _found(place:String)->int:
	return Town.finds(place).filter(func(id):return s.play.store.data.finds.has(id)).size()

func _tabs(page:String,open:String)->Control:
	var out:=[]
	for g in Town.GROUPS:out.append(s.btn(Town.GROUPS[g],s._show_page.bind(page+":"+g),g==open,96))
	return s.line(out)

func _in(group:String)->Array:return Town.PLACES.keys().filter(func(id):return Town.PLACES[id].group==group)

func town(tab:String)->void:
	if not Town.GROUPS.has(tab):tab="town"
	var cards:=[]
	for id in _in(tab):
		var note:="You are here" if s.play.town.here==id else ("%d of 15 finds"%_found(id) if id in s.play.store.data.places else "New!")
		cards.append(s.tile(s.art("place_"+id),Town.PLACES[id].name,s.open.bind("place:"+id),note,false,Vector2(178,142)))
	s._fill("Little town","%d of 20 places visited"%s.play.store.data.places.size(),s.column([_tabs("town",tab),s.grid(cards)]))

func place(id:String)->void:
	if not Town.PLACES.has(id):return town("")
	var p:Dictionary=Town.PLACES[id]
	var faces:=[]
	for who in Town.neighbors(id):faces.append(_face(who))
	var there:bool=s.play.town.here==id
	var go:=func():
		s.close()
		if there:s.play.town.leave()
		else:s.play.town.visit(id)
	s._fill(p.name,"%d of 15 finds"%_found(id),s.column([s.text(p.words,16),s.line([s.btn("Go home" if there else "Go there",go,true,150),s.btn("Work here",s.open.bind("job:"+id),false,110),s.btn("Festival",s.open.bind("day:"+Fest.on(id)),false,100),s.btn("Finds",s.open.bind("finds:"+id),false,90)]),
		s.grid(faces+p.spots.map(func(row):return s.tile(s.art("spot_%s_%s"%[id,row[0]]),row[1],go,row[2])))],10))

func _face(id:String)->Button:
	var level:=Town.level(s.play.town.points(id))
	return s.tile(s.art("guest_"+id),Town.NEIGHBORS[id][0],s.open.bind("neighbor:"+id),"Birthday!" if s.play.town.birthday(id) else ("%d of 10 hearts"%level if level>0 else "Say hello"))

func neighbors(tab:String)->void:
	if not Town.GROUPS.has(tab):tab="town"
	var cards:=[]
	for p in _in(tab):
		for id in Town.neighbors(p):cards.append(_face(id))
	var met:int=s.play.store.data.bond.size()
	s._fill("Neighbors","%d of 60 met"%met,s.column([_tabs("neighbors",tab),s.grid(cards)]))

func neighbor(id:String)->void:
	if not Town.NEIGHBORS.has(id):return neighbors("")
	var who:Array=Town.NEIGHBORS[id]
	var pts:int=s.play.town.points(id)
	var level:=Town.level(pts)
	var pic:=TextureRect.new()
	pic.texture=s.art("guest_"+id)
	pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.custom_minimum_size=Vector2(0,150)
	var months:=["January","February","March","April","May","June","July","August","September","October","November","December"]
	var lines:=["Next heart: %d of %d"%[pts,Town.LEVELS[level]] if level<10 else "Every heart is full","Lives at %s"%Town.PLACES[who[2]].name,
		"Birthday: %s %d"%[months[int(who[4].left(2))-1],int(who[4].right(2))],
		"Favourite treat: %s"%(Things.DISHES[who[3]][0] if level>=2 or id in s.play.store.data.tastes else "ask again when you know them better")]
	if level>=6:lines.append("\"%s\""%who[6])
	s._fill(who[0],"%s, %s"%[who[1].capitalize(),Town.TITLES[level].to_lower()],s.column([pic,s.text("\n".join(lines),15),s.line([s.btn("Visit",s.open.bind("place:"+who[2]),true,120)])],8))

func gift(id:String)->void:
	var cards:=[]
	var bag:Dictionary=s.play.store.data.pantry
	for dish in bag:
		if not Things.DISHES.has(dish):continue
		cards.append(s.tile(s.art("dish_"+dish),Things.DISHES[dish][0],func():
			s.close()
			s.play.town.gift(id,dish),"Favourite!" if Town.NEIGHBORS[id][3]==dish and id in s.play.store.data.tastes else "%d left"%bag[dish]))
	var made:Array=s.play.store.data.made
	for i in made.size():
		cards.append(s.CraftPages.card(s,made[i],func():
			s.close()
			s.play.town.gift(id,"made:%d"%i)))
	s._fill("A gift for "+Town.NEIGHBORS[id][0],"One gift a day each",s.grid(cards) if not cards.is_empty() else s.column([s.text("The pantry is empty. Cook something first",16),s.line([s.btn("Kitchen",s.open.bind("cook:meal"),true)])]))

func finds(arg:String)->void:
	if Town.PLACES.has(arg):
		var cards:=[]
		for id in Town.finds(arg):
			var n:=int(s.play.store.data.finds.get(id,0))
			cards.append(s.tile(s.art("find_"+id),Town.find(id)[0] if n>0 else "???",s.open.bind("find:"+id) if n>0 else func():s.toast("Still hiding on the island"),"%d found"%n if n>0 else "",n<1))
			if n<1:cards[-1].get_child(0).get_child(0).modulate=Color(.25,.12,.2,.28) # only its shape
		return s._fill(Town.PLACES[arg].name,"%d of 15 finds"%_found(arg),s.grid(cards))
	if not Town.GROUPS.has(arg):arg="town"
	var places:=[]
	for id in _in(arg):places.append(s.tile(s.art("place_"+id),Town.PLACES[id].name,s.open.bind("finds:"+id),"%d of 15"%_found(id),false,Vector2(178,142)))
	s._fill("Collection book","%d of 300 finds. Six new hiding spots on every island each day"%s.play.store.data.finds.size(),s.column([_tabs("finds",arg),s.grid(places)]))

func find(id:String)->void:
	if not Town.known(id):return finds("")
	var pic:=TextureRect.new()
	pic.texture=s.art("find_"+id)
	pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.size_flags_vertical=Control.SIZE_EXPAND_FILL
	s._fill(Town.find(id)[0],Town.PLACES[id.get_slice("_",0)].name,s.column([pic,s.text(Town.find(id)[1],18,s.BERRY,s.TITLE),s.text("%d found"%s.play.store.data.finds.get(id,0))],8))
