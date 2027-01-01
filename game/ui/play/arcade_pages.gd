extends RefCounted
## The little fair: 3D games with levels, and the prize shelf.
const Arcade := preload("res://play/arcade.gd")
const Data := preload("res://play/arcade_data.gd")
const Things := preload("res://play/things.gd")
const Catalog := preload("res://scene/catalog.gd")
var s # the sheet
var d:Dictionary

func _init(sheet)->void:
	s=sheet
	d=s.play.store.data
func show(page:String,arg:String)->void:call(page,arg)

func _total(id:String)->int:return d.fair.get(id,[]).reduce(func(a,b):return a+b,0)
## The first level that is still new, or the last.
func _next(id:String)->int:return mini(Data.LEVELS,d.fair.get(id,[]).size()+1)

func fair(_arg:String)->void:
	var cards:=[s.tile(s.art("icon_ticket"),"Prize shelf",s.open.bind("prizes"),"%d tickets"%d.tickets,false,Vector2(150,132))]
	for id in Data.GAMES:
		cards.append(s.tile(s.art(Data.GAMES[id][3]),Data.GAMES[id][0],s.open.bind("booth:"+id),"%d / 60 stars"%_total(id) if d.fair.has(id) else "new",false,Vector2(150,132)))
	s._fill("Little fair","Twenty-five 3D games, 20 levels each",s.grid(cards))

func booth(id:String)->void:
	if not Data.GAMES.has(id):return fair("")
	var g:Array=Data.GAMES[id]
	var won:Array=d.fair.get(id,[])
	var levels:=[]
	for n in range(1,Data.LEVELS+1):
		var open_:=n<=won.size()+1
		var b:Button=s.btn("%d\n%s"%[n,"*".repeat(won[n-1]) if n<=won.size() else ("new" if open_ else "-")],s._show_page.bind("fairplay:%s:%d"%[id,n]),n==_next(id),52)
		b.disabled=not open_
		b.accessibility_name="Level %d, %s"%[n,"%d of 3 stars"%won[n-1] if n<=won.size() else ("new" if open_ else "locked")]
		levels.append(b)
	var hard:=[]
	for i in 3:hard.append(s.btn(Data.HARD[i][0],_choose.bind("hard",i,id),d.hard==i,84))
	var ways:=[]
	if g[6]:ways.append(s.btn("No timer: %s"%("on" if d.calm else "off"),_choose.bind("calm",not d.calm,id),d.calm,130))
	if g[5]:ways.append(s.btn("Two players",s._show_page.bind("fairplay:%s:%d:duo"%[id,_next(id)]),false,120))
	var side:=[s.text(g[1],18,s.BERRY,s.TITLE),s.text(g[2],15),s.text("%s. %d of 30 stars for the cup"%[Data.HARD[d.hard][1],mini(30,_total(id))],14,s.MUTED),s.line(hard)]
	if not ways.is_empty():side.append(s.line(ways))
	side.append(s.grid(levels))
	s._fill(g[0],"%d tickets"%d.tickets,s._pair(s.art(g[3]),s.column(side,10)))

func _choose(key:String,value:Variant,id:String)->void:
	d[key]=value
	s.play.store.dirty=true
	s._show_page("booth:"+id)

func fairplay(arg:String)->void:
	var id:=arg.get_slice(":",0)
	if not Data.GAMES.has(id):return fair("")
	var level:=clampi(int(arg.get_slice(":",1)),1,_next(id))
	var b:Control=Arcade.make(id)
	b.level=level
	b.hard=d.hard
	b.calm=d.calm
	b.duo=arg.ends_with(":duo") and Data.GAMES[id][5]
	s._stage(b,Data.GAMES[id][0],func(got:int,_points:int):_over(b,id,level,got))

func _over(b:Control,id:String,level:int,got:int)->void:
	if s.play.dev.win:got=3
	var duo:bool=b.duo
	var score:Array=b.score
	var side:int=b.winner()
	var tickets:=Data.pay(got,d.hard,level,duo)
	d.tickets+=tickets
	var cup:="keep:cup_"+id
	var won_cup:=false
	if not duo:
		var won:Array=d.fair.get_or_add(id,[])
		if level>won.size():won.append(got)
		else:won[level-1]=maxi(won[level-1],got)
		if _total(id)>=Data.CUP_STARS and cup not in d.owned:
			d.owned.append(cup)
			won_cup=true
	s.play.store.dirty=true
	s.play.earn(got,"game")
	s._leave()
	s.page="booth:"+id
	s.ring("pet")
	var words:String=["","Good try!","So well played!","Wonderful! Again, again!"][got]
	if duo:words="A tie! Cake for both" if side<0 else "%s wins!"%Arcade.NAMES[side]
	var parts:=[s.text(words,26,s.BERRY,s.TITLE)]
	if duo:parts.append(s.text("%d to %d"%[score[0],score[1]],20))
	else:parts.append(s.stars(got,42))
	parts.append(s.text("+%d tickets, %d in all"%[tickets,d.tickets],16))
	if won_cup:parts.append(s.text("You won the %s cup! It is in your toy box"%Data.GAMES[id][0],16,s.BERRY))
	var way:="fairplay:%s:%d%s"%[id,level,":duo" if duo else ""]
	var buttons:=[]
	if not duo and level<Data.LEVELS:buttons.append(s.btn("Level %d"%(level+1),s._show_page.bind("fairplay:%s:%d"%[id,level+1]),true,110))
	buttons.append_array([s.btn("Again",s._show_page.bind(way),buttons.is_empty(),90),s.btn("Prizes",s.open.bind("prizes"),false,90),s.btn("Done",s.go_back,false,80)])
	parts.append(s.line(buttons))
	s._fill(Data.GAMES[id][0],"+%d hearts"%got,s._pair(s.art("toy_cup_"+id if won_cup else Data.GAMES[id][3]),s.column(parts,10)))

const SHELVES := {"plush":"Plush friends","home":"Furniture","cups":"Cups"}
func _name(id:String)->String:return Catalog.get_def(id).name if id.begins_with("home_") else Things.TOYS[id][0]
func _picture(id:String)->Texture2D:return s.art("play_"+id if id.begins_with("home_") else "toy_"+id)

func prizes(shelf:String)->void:
	if not SHELVES.has(shelf):shelf="plush"
	var cards:=[]
	var ids:Array={"plush":Data.HUGS.keys().map(func(id):return "hug_"+id),"cups":Data.GAMES.keys().map(func(id):return "cup_"+id),"home":[]}[shelf]
	if shelf=="home":
		for family in Data.FURNITURE:for n in 4:ids.append("%s_%d"%[family,n])
	for id in ids:
		var words:="%d tickets"%Data.price(id) if shelf!="cups" else "%d / 30 stars"%mini(30,_total(id.substr(4)))
		cards.append(s.tile(_picture(id),_name(id).trim_suffix(" plush"),s.open.bind("prize:"+id),"yours" if "keep:"+id in d.owned else words,false,Vector2(150,140)))
	var tabs:Control=s.line(SHELVES.keys().map(func(k):return s.btn(SHELVES[k],s._show_page.bind("prizes:"+k),k==shelf,118)))
	s._fill("Prize shelf","%d tickets"%d.tickets,s.column([tabs,s.grid(cards)],8))

func prize(id:String)->void:
	if not Data.prize(id):return prizes("")
	var mine:bool="keep:"+id in d.owned
	var home:=id.begins_with("home_")
	var price:=Data.price(id)
	var buttons:=[]
	var words:="Soft, squeaky and ready for a hug."
	if home:words="Real furniture. Dye it, move it, use it as often as you like."
	elif price==0:words="Win 30 stars in %s."%Data.GAMES[id.substr(4)][0]
	if mine:buttons.append(s.btn("Put it in the room",func():
		if home:
			s.close()
			s.play.main._catalog_item(id)
		elif s.toss(id):s.close(),true,170))
	elif price==0:buttons.append(s.btn("Play",s.open.bind("booth:"+id.substr(4)),true,90))
	elif d.tickets>=price:buttons.append(s.btn("Take it home for %d"%price,buy.bind(id),true,190))
	else:
		words+=" %d more tickets to go."%(price-d.tickets)
		buttons.append(s.btn("Go to the fair",s.open.bind("fair"),true,140))
	s._fill(_name(id),"Yours, for always" if mine else "%d tickets"%d.tickets,s._pair(_picture(id),s.column([s.text(words,17,s.BERRY,s.TITLE),s.line(buttons)],12)))

func buy(id:String)->void:
	var price:=Data.price(id)
	if price==0 or "keep:"+id in d.owned or d.tickets<price:return
	d.tickets-=price
	d.owned.append("keep:"+id)
	s.play.store.dirty=true
	s.ring("pet")
	s.toast("%s is yours"%_name(id))
	s._show_page("prize:"+id)
