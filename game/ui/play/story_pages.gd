extends RefCounted
## The story of the sleepy garden, and the dream book.
const Story := preload("res://play/story_data.gd")
const Dream := preload("res://play/dream.gd")
const Things := preload("res://play/things.gd")
const Magic := preload("res://play/magic_data.gd")
const Town := preload("res://play/town_data.gd")
var s # the sheet
var t:Node3D # the story itself

func _init(sheet)->void:
	s=sheet
	t=s.play.story
func show(page:String,arg:String)->void:call(page,arg)

func _tabs(open:String)->Control:
	return s.line([["Story","story"],["Dreams","dreams"]].map(func(x):return s.btn(x[0],s._show_page.bind(x[1]),x[1]==open,120)))
func _friend(id:String)->Texture2D:return s.art("nook_%s_%s"%[Story.HERE,id])
static func picture(dream:String)->String:
	var o:Dictionary=Story.DREAMS[dream][6]
	var id:String=o.get("ride",o.get("hold",o.pads[0] if o.has("pads") else o.get("nest","")))
	return "dream_"+id
func _to_garden()->Control:
	return s.btn("Go to the garden" if not t.here() else "Back to the garden",func():
		s.close()
		if not t.here():t.visit(),true,180)

func story(_arg:String)->void:
	var cards:=[]
	var i:=0
	for id in Story.friends():
		var up:bool=i<t.woken()
		var now:bool=i==t.woken()
		cards.append(s.tile(_friend(id) if up or now else s.art("tool_sleepcloud"),Story.CHAPTERS[id][0] if up or now else "???",
			s._show_page.bind("chapter:"+id) if up or now else s.ring.bind("select"),"awake" if up else ("chapter %d"%(i+1) if now else "zzz"),not up and not now,Vector2(150,150)))
		i+=1
	s._fill("The sleepy garden","%d of 20 friends awake"%t.woken(),s.column([_tabs("story"),s.line([_to_garden()]),s.grid(cards)],8))

func chapter(id:String)->void:
	if not Story.CHAPTERS.has(id) or Story.friends().find(id)>t.woken():return story("")
	var row:Array=Story.CHAPTERS[id]
	var n:int=Story.friends().find(id)+1
	if id!=t.now():
		return s._fill(row[0],"Chapter %d"%n,s._pair(_friend(id),s.column([s.text(row[1],16),s.text(row[4],16,s.BERRY),s.line([s.btn("Dream it again",s._show_page.bind("dream:"+row[3]),true,160),s.btn("Story",s._show_page.bind("story"),false,90)])],10)))
	var parts:=[s.text(row[1],16)]
	for i in t.tasks().size():
		var task:Array=t.tasks()[i]
		var words:String=task[3]
		if task[0]=="bits":words+="  (%d of %d)"%[t.got(i),task[2]]
		parts.append(s.text(("Done: " if t.done(i) else "")+words,16,s.BERRY if t.done(i) else Color("#6B4A55")))
		if t.done(i):continue
		match task[0]:
			"bits":
				if not t.here():parts.append(s.line([_to_garden()]))
			"spell":parts.append(s.line([s.btn("Cast "+Magic.SPELLS[task[1]][0],_do.bind(i),true,160)] if t.here() else [_to_garden()]))
			"emote":parts.append(s.line([s.btn("Do it",_do.bind(i),true,120)]))
			"visit":parts.append(s.line([s.btn("Go to "+Town.PLACES[task[1]].name,_do.bind(i),true,230)]))
			"snack":parts.append(s.line([s.btn("Open the pantry",s._show_page.bind("snack"),true,180)]))
	if t.all_done():parts.append(s.line([s.btn("Nap here and dream along",s._show_page.bind("dreamplay:"+row[3]),true,250)]))
	s._fill(row[0],"Chapter %d of 20"%n,s._pair(_friend(id),s.column(parts,9)))
func _do(i:int)->void:
	s.close()
	t.help(i)

func snack(_arg:String)->void:
	var at:=-1
	for i in t.tasks().size():
		if t.tasks()[i][0]=="snack" and not t.done(i):at=i
	if at<0:return story("")
	var have:Dictionary=s.play.store.data.pantry
	var who:String=Story.row(t.now())[1]
	var cards:=have.keys().filter(func(id):return Things.DISHES.has(id)).map(func(id):return s.tile(s.art("dish_"+id),Things.DISHES[id][0],func():
		t.help(at,id)
		s._show_page("chapter:"+t.now()),"x %d"%have[id]))
	s._fill("Something for "+who,"Pick one dish",s.grid(cards) if not cards.is_empty() else s.column([s.text("The pantry is empty. Cook something first, then come back.",17),s.line([s.btn("Kitchen",s.open.bind("cook:meal"),true,120)])]))

func dreams(_arg:String)->void:
	var open:Array=t.dreams()
	var cards:=[]
	for id in Story.DREAMS:
		var got:int=s.play.store.data.dreams.get(id,0)
		var ok:bool=id in open
		cards.append(s.tile(s.art(picture(id)),Story.DREAMS[id][0] if ok else "???",s._show_page.bind("dream:"+id) if ok else s.ring.bind("select"),("%d of 3 stars"%got if got else "new") if ok else "wake %s"%Story.row(Story.dreamer(id))[1] if Story.friends().find(Story.dreamer(id))<=t.woken()+1 else "zzz",not ok,Vector2(150,150)))
	s._fill("Dream book","%d of %d stars. Naps at home bring dreams too"%[t.stars(),Story.STARS],s.column([_tabs("dreams"),s.grid(cards)],8))

func dream(id:String)->void:
	if id not in t.dreams():return dreams("")
	var row:Array=Story.DREAMS[id]
	s._fill(row[0],"%s's dream"%Story.row(Story.dreamer(id))[1],s._pair(s.art(picture(id)),s.column([s.text(row[1],19,s.BERRY,s.TITLE),s.text(row[2],16),s.stars(s.play.store.data.dreams.get(id,0),36),s.line([s.btn("Fall asleep",s._show_page.bind("dreamplay:"+id),true,150),s.btn("Dream book",s._show_page.bind("dreams"),false,130)])],10)))

func dreamplay(id:String)->void:
	if id not in t.dreams() and not s.play.dev.open():return dreams("")
	s._stage(Dream.dream(id),Story.DREAMS[id][0],func(got:int,_points:int):_over(got,id))

func _over(got:int,id:String)->void:
	var woke:String=t.dreamed(id,got)
	s._leave()
	s.page="dream:"+id
	s.ring("pet")
	if woke!="":
		return s._fill("Good morning, %s!"%Story.row(woke)[1],"+%d hearts"%(10+got),s._pair(_friend(woke),s.column([s.text(Story.CHAPTERS[woke][4],17),s.stars(got,36),s.line([s.btn("Go and see",func():
			s.close()
			t.rouse(woke),true,150)])],12)))
	s._fill(Story.DREAMS[id][0],"+%d hearts"%got,s._pair(s.art(picture(id)),s.column([s.text(["","A lovely nap!","Sweet dreams indeed!","The sweetest dream of all!"][got],25,s.BERRY,s.TITLE),s.stars(got,42),
		s.line([s.btn("Again",s._show_page.bind("dreamplay:"+id),true,90),s.btn("Dream book",s._show_page.bind("dreams"),false,130),s.btn("Wake up",s.close,false,100)])],10)))
