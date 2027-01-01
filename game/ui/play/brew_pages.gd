extends RefCounted
## The little bar, the cafe counter, the potion corner, the herb clinic, and
## the six waters to fish in.
const Things := preload("res://play/things.gd")
const Brew := preload("res://play/brew_data.gd")
const Table := preload("res://play/brew.gd")
const Hands := preload("res://play/hands.gd")
const Town := preload("res://play/town_data.gd")
var s # the sheet

func _init(sheet)->void:s=sheet
func show(page:String,arg:String)->void:call(page,arg)
func _data()->Dictionary:return s.play.store.data

# --- lists --------------------------------------------------------------------------
func brew(station:String)->void:
	if not station in ["bar","cafe","potion"]:return clinic("")
	var info:Array=Brew.STATIONS[station]
	var ids:=Brew.of(station)
	var cards:=[]
	for id in ids:
		var got:int=_data().stars.get(id,0)
		cards.append(s.tile(s.art("dish_"+id),Brew.LIST[id].name,s.open.bind("blend:"+id),"best: %d stars"%got if got else "new"))
	var made:=ids.filter(func(id):return _data().stars.has(id)).size()
	var tabs:=[s.btn("Mix anything",s.open.bind("brewing:"+station),true,130)]
	for other in ["bar","cafe","potion"]:
		if other!=station:tabs.append(s.btn(Brew.STATIONS[other][0],s._show_page.bind("brew:"+other),false,120))
	s._fill(info[0],"%s %d of %d made"%[info[1],made,ids.size()],s.column([s.line(tabs),s.grid(cards)]))

func blend(id:String)->void:
	if not Brew.LIST.has(id):return s._hub()
	var d:Dictionary=Brew.LIST[id]
	var have:int=_data().pantry.get(id,0)
	var parts:=", ".join(d.mix.map(func(i):return Brew.SHELF[d.station][i][0].to_lower()))
	var buttons:=[s.btn("Make it",s.open.bind("brewing:"+id),true)]
	if have>0:
		buttons.append(s.btn("Drink one (%d)"%have,s._eat.bind(id),false,130))
		if s._is_table():buttons.append(s.btn("Serve it",s._serve.bind(id)))
	s._fill(d.name,Brew.STATIONS[d.station][0],s._pair(s.art("dish_"+id),s.column([s.text(d.line,17,s.BERRY,s.TITLE),
		s.text(Brew.says(d.fx),15),s.text("%s with %s."%[Brew.TECHNIQUES[d.way],parts],14,s.MUTED),s.stars(_data().stars.get(id,0)),s.line(buttons)],10)))

# --- at the table ---------------------------------------------------------------------
## "brewing:<drink>" follows a recipe, "brewing:<station>" takes any three.
func brewing(arg:String)->void:
	var known:=Brew.LIST.has(arg)
	if not known and not Brew.STATIONS.has(arg):return s._hub()
	var b:=Table.new()
	b.station=Brew.LIST[arg].station if known else arg
	b.goal=arg if known else ""
	s._stage(b,Brew.LIST[arg].name if known else Brew.STATIONS[arg][0],func(got:int,_p:int):_made(b.result,b.station,b.poured.duplicate(),got,arg))

func _made(id:String,station:String,mix:Array,got:int,again:String)->void:
	if id=="":
		s.play.earn(1,"cook")
		var near:Array=Brew.nearly(station,mix)
		var words:="A cloud with hiccups. It is very proud of itself."
		var hint:="Nothing close to that. Try a whole new trio!"
		if near.size()==3 and near[0]!="":
			hint="So close to %s! Swap the %s for something else."%[Brew.LIST[near[0]].name,Brew.SHELF[station][near[2]][0].to_lower()]
		s._leave()
		s._fill("Oopsie!","+1 heart",s._pair(s.art("magic_cloud") if ResourceLoader.exists("res://assets/play/magic_cloud.res") else s.art("icon_potion"),
			s.column([s.text(words,18,s.BERRY,s.TITLE),s.text(hint,15),s.line([s.btn("Try again",s._show_page.bind("brewing:"+again),true),s.btn("Done",s.go_back)])],12)))
		return
	var new_:bool=not _data().stars.has(id)
	s.play.cooked(id,got)
	s.play.burst(s.play.hero().global_position+Vector3(0,s.play.tall(),0),"star",12)
	s.ring("pet")
	s._leave()
	s.page="blend:"+id
	var buttons:=[s.btn("Drink it",s._eat.bind(id),true)]
	if s._is_table():buttons.append(s.btn("Serve it",s._serve.bind(id)))
	buttons.append(s.btn("Mix again",s._show_page.bind("brewing:"+again)))
	s._fill(Brew.LIST[id].name,"You found a new one!" if new_ else "In the pantry",s._pair(s.art("dish_"+id),s.column([s.stars(got,38),
		s.text(Brew.LIST[id].line,18,s.BERRY,s.TITLE),s.text(Brew.says(Brew.LIST[id].fx),15),s.line(buttons)],12)))

# --- the herb clinic ---------------------------------------------------------------------
## Everybody lives in town, so the same neighbour always has the same sniffle today.
func who(id:String)->String:
	var folk:=Town.NEIGHBORS.keys()
	return folk[posmod(Brew.of("remedy").find(id)*7+s.play._today(),folk.size())]

func waiting()->Array: # four a day, the ones never cured first
	var ids:=Brew.of("remedy")
	var rng:=RandomNumberGenerator.new()
	rng.seed=s.play._today()
	var order:={}
	for id in ids:order[id]=rng.randf()+(1. if _data().cured.has(id) else 0.)
	ids.sort_custom(func(a,b):return order[a]<order[b])
	return ids.slice(0,4)

func clinic(tab:String)->void:
	var cured:Dictionary=_data().cured
	var ids:Array=waiting() if tab!="all" else Brew.of("remedy")
	var cards:=[]
	for id in ids:
		var d:Dictionary=Brew.LIST[id]
		if tab!="all":cards.append(s.tile(s.art("guest_"+who(id)),s.play.town.nick(who(id)),s.open.bind("heal:"+id),d.ill,false,Vector2(150,140)))
		else:cards.append(s.tile(s.art("dish_"+id),d.ill,s.open.bind("heal:"+id),"cured x %d"%cured[id] if cured.has(id) else "not met yet",not cured.has(id)))
	s._fill("Herb clinic","%d of %d funny troubles cured"%[cured.size(),Brew.of("remedy").size()],s.column([s.line([
		s.btn("Waiting room",s._show_page.bind("clinic"),tab!="all",120),s.btn("All troubles",s._show_page.bind("clinic:all"),tab=="all",110),
		s.btn("Herb book",s.open.bind("herbs"),false,100),s.btn("Mix herbs",s.open.bind("brewing:remedy"),false,100)]),s.grid(cards)]))

func heal(id:String)->void:
	if not Brew.LIST.has(id) or Brew.LIST[id].station!="remedy":return clinic("")
	var d:Dictionary=Brew.LIST[id]
	var b:=Table.new()
	b.station="remedy"
	b.goal=id
	b.patient=who(id)
	s._stage(b,d.ill,func(got:int,_p:int):
		var first:bool=not _data().cured.has(id)
		s.play.store.add(_data().cured,id)
		s.play.cooked(id,got)
		s.play.town.grow_closer(b.patient,4)
		s.play.earn(3 if first else 1,"cook")
		s.ring("pet")
		s._leave()
		s.page="clinic"
		s._fill("All better!","%s feels wonderful"%s.play.town.nick(b.patient),s._pair(s.art("guest_"+b.patient),s.column([s.stars(got,38),
			s.text("%s, cured with %s."%[d.ill,d.name],18,s.BERRY,s.TITLE),s.text("A bottle for you too. It is in the pantry.",14),
			s.line([s.btn("Next, please",s._show_page.bind("clinic"),true,120),s.btn("Taste it",s._eat.bind(id))])],12))))

func herbs(_arg:String)->void:
	var cards:=[]
	for h in Brew.SHELF.remedy:
		var d:Array=Brew.SHELF.remedy[h]
		cards.append(s.tile(s.art("tool_charm_"+d[2]),d[0],func():
			s.close()
			s.play.magic.sip(s.play.magic.targets()[0],Brew.effect(d[4],d[2]))
			s.play.say("%s: %s"%[d[0],d[3]]),d[3]))
	s._fill("Herb book","Nibble a leaf to feel what it does",s.grid(cards))

# --- fishing ---------------------------------------------------------------------------------
func fish(where:String)->void:
	if not Brew.WATERS.has(where):return _waters()
	var bait:String=_data().bait
	if not s.play.store.pay(Brew.BAITS[bait][2]):
		_data().bait="bread"
		bait="bread"
		s.toast("Not enough hearts, so bread it is")
	var p:=Hands.Pond.new()
	p.night=s.play.hour_name()=="night"
	p.where=where
	p.bait=bait
	p.caught.connect(func(id:String):
		var d:=_data()
		var new_:bool=not d.fish.has(id)
		s.play.store.add(d.fish,id)
		s.play.store.add(d.basket,"fish")
		s.play.earn(Things.FISH[id][4],"fish")
		var best:int=d.fishlen.get(id,0)
		d.fishlen[id]=maxi(best,p.long_)
		if new_:s.toast("New in the album!")
		elif p.long_>best:s.toast("Your biggest yet: %d cm!"%p.long_))
	p.found.connect(func(id:String):
		s.play.store.add(_data().loot,id)
		s.play.earn(Brew.TREASURES[id][2],"fish"))
	s._stage(p,Brew.WATERS[where][0],Callable(),[s.btn("Fish album",s.open.bind("album:"+where),false,110)])

func _in(where:String)->Array:return Things.FISH.keys().filter(func(id):return Things.water(id)==where)

func _waters()->void:
	var cards:=[]
	for w in Brew.WATERS:
		var all:=_in(w)
		var met:=all.filter(func(id):return _data().fish.has(id)).size()
		cards.append(s.tile(s.art("fish_"+all[0]),Brew.WATERS[w][0],s.open.bind("fish:"+w),"%s, %d of %d"%[["","gentle","lively","wild"][Brew.WATERS[w][4]],met,all.size()],false,Vector2(150,128)))
	var baits:=[]
	for b in Brew.BAITS:
		var d:Array=Brew.BAITS[b]
		baits.append(s.btn(d[0]+(" (%d hearts)"%d[2] if d[2] else ""),func():
			_data().bait=b
			s.play.store.dirty=true
			s._show_page("fish")
			s.toast(d[1]),b==_data().bait,150))
	s._fill("Fishing","Pick a bait, then a water. What is biting today?",s.column([s.line(baits),s.grid(cards)]))

func album(where:String)->void:
	var tabs:=[]
	for w in Brew.WATERS:tabs.append(s.btn(Brew.WATERS[w][0],s._show_page.bind("album:"+w),w==where,104))
	tabs.append(s.btn("Treasure",s._show_page.bind("album:loot"),where=="loot",90))
	var cards:=[]
	if where=="loot":
		for id in Brew.TREASURES:
			var n:int=_data().loot.get(id,0)
			var d:Array=Brew.TREASURES[id]
			cards.append(s.tile(s.art("tool_charm_"+d[3]),d[0] if n else "?",s.toast.bind(d[1] if n else "Still down there"),"x %d"%n if n else "lost",n==0))
	else:
		if not Brew.WATERS.has(where):where="pond"
		for id in _in(where):
			var n:int=_data().fish.get(id,0)
			var f:Array=Things.FISH[id]
			var cm:int=_data().fishlen.get(id,0)
			cards.append(s.tile(s.art("fish_"+id),f[0] if n else "?",s.toast.bind(f[5] if n else "Still out there"),
				("x %d"%n+(", %d cm"%cm if cm else "")) if n else ["","common","uncommon","rare","very rare"][f[4]],n==0))
	s._fill("Fish album","%d of %d friends met"%[_data().fish.size(),Things.FISH.size()],s.column([s.line(tabs),s.grid(cards)]))
