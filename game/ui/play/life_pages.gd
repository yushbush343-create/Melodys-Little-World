extends RefCounted
## Town jobs, the cafe's menu and corners, favors, the mailbox and the festivals.
const Town := preload("res://play/town_data.gd")
const Things := preload("res://play/things.gd")
const Jobs := preload("res://play/jobs_data.gd")
const Work := preload("res://play/jobs.gd")
const Mail := preload("res://play/mail_data.gd")
const Fest := preload("res://play/festival_data.gd")
const TOOL := {"cafe":"tool_teacup","bakery":"tool_bun_1","flowers":"tool_vase_0","toyshop":"toy_plush_frog","boutique":"wear_carousel_shared_dress","library":"tool_book_4","station":"tool_trunk_1","post":"tool_mailbag","beach":"spot_beach_castle","forest":"tool_burrow","lake":"tool_lily","meadow":"tool_pen","snow":"tool_snowhat","farm":"crop_carrot","bamboo":"tool_kettle","spring":"tool_bathtub","festival":"tool_rocket","park":"tool_wheel_ring","aquarium":"fish_honey_koi","lighthouse":"tool_beacon"}
var s # the sheet
var life # play/errands.gd

func _init(sheet)->void:
	s=sheet
	life=s.play.life
func show(page:String,arg:String)->void:call(page,arg)

func _name(id:String)->String:return Town.NEIGHBORS[id][0]

# --- jobs ------------------------------------------------------------------
func jobs(_arg:String)->void:
	var cards:=[]
	for p in Jobs.JOBS:
		var n:int=life.shifts(p)
		cards.append(s.tile(s.art(TOOL[p]),Jobs.JOBS[p][0],s.open.bind("job:"+p),Jobs.RANKS[life.rank(p)] if n>0 else "New!",false,Vector2(150,132)))
	var all:int=s.play.store.data.jobs.values().reduce(func(a,b):return a+b,0)
	s._fill("Town jobs","%d shift%s worked. Every island needs a hand"%[all,"" if all==1 else "s"],s.grid(cards))

func job(p:String)->void:
	if not Jobs.JOBS.has(p):return jobs("")
	var j:Array=Jobs.JOBS[p]
	var n:int=life.shifts(p)
	var r:int=life.rank(p)
	var next:="The highest rank there is" if r==Jobs.RANKS.size()-1 else "%d more shift%s to become: %s"%[Jobs.NEED[r+1]-n,"" if Jobs.NEED[r+1]-n==1 else "s",Jobs.RANKS[r+1].to_lower()]
	var buttons:=[s.btn("Start the shift",s.open.bind("work:"+p),true,150)]
	if p=="cafe":buttons.append_array([s.btn("Menu",s.open.bind("menu"),false,90),s.btn("Decorate",s.open.bind("decor:window"),false,100)])
	s._fill(j[0],Town.PLACES[p].name,s._pair(s.art("place_"+p),s.column([s.text(j[1],18,s.BERRY,s.TITLE),s.text("Three customers. "+j[2]+".",15),s.text("%s. %s"%[Jobs.RANKS[r],next],14,s.MUTED),s.line(buttons)],10)))

## The shift itself, at a table on the island.
func work(p:String)->void:
	if not Jobs.JOBS.has(p):return jobs("")
	if s.play.town.here!=p and not s.play.town.visit(p):
		s.toast("Finish decorating first")
		return job(p)
	var b:Control=Work.job(p)
	b.rank=life.rank(p)
	s._stage(b,Jobs.JOBS[p][0],func(got:int,_points:int):
		var paid:Array=life.shift_done(p,got)
		s._leave()
		s.page="job:"+p # Back leads to the job, not to a finished shift
		s.ring("pet")
		var parts:=[s.stars(got,38),s.text(["","They all left smiling","What a team you are","Perfect! They want to clone you"][got],20,s.BERRY,s.TITLE),s.text("%d hearts"%paid[0],16)]
		if paid[1]!="":parts.append(s.text("New rank: "+paid[1],16,s.BERRY))
		parts.append(s.line([s.btn("Another shift",s._show_page.bind("work:"+p),true,140),s.btn("Look around",s.close,false,120)]))
		s._fill(Jobs.JOBS[p][0],"Shift done",s._pair(s.art("place_"+p),s.column(parts,10))))

func menu(_arg:String)->void:
	var cards:=[]
	var r:int=life.rank("cafe")
	for m in Jobs.MENU:
		var open:bool=m[4]<=r
		cards.append(s.tile(s.art("tool_teacup"),m[0] if open else "???",func():s.toast("%s, then %s, with a %s"%[m[1].capitalize(),m[2],m[3]] if open else "On the menu at rank: %s"%Jobs.RANKS[m[4]]),"" if open else Jobs.RANKS[m[4]],not open))
		if open:
			var cup:TextureRect=cards[-1].find_children("*","TextureRect",true,false)[0]
			cup.draw.connect(func():
				var side:=minf(cup.size.x,cup.size.y)
				cup.draw_set_transform(cup.size*.5+Vector2(-.015,-.165)*side,0.,Vector2(1.,.30))
				cup.draw_circle(Vector2.ZERO,side*.245,Color(Jobs.POURS[m[1]]).lerp(Color(Jobs.POURS[m[2]]),.35))
				cup.draw_circle(Vector2.ZERO,side*.15,Color(Jobs.POURS[m[2]]))
				cup.draw_circle(Vector2.ZERO,side*.07,Color(Jobs.TOPS[m[3]])))
	s._fill("Cafe menu","%d of %d drinks. Work shifts to add more"%[Jobs.menu(r).size(),Jobs.MENU.size()],s.grid(cards))

func decor(slot:String)->void:
	if not Jobs.DECOR.has(slot):slot="window"
	var r:int=life.rank("cafe")
	var now_:String=s.play.store.data.cafe.get(slot,"")
	var tabs:=[]
	for k in Jobs.DECOR:tabs.append(s.btn(Jobs.DECOR[k][0],s._show_page.bind("decor:"+k),k==slot,100))
	var pick:=func(piece:String):
		life.set_decor(slot,piece)
		s.ring("select")
		s._show_page("decor:"+slot)
	var cards:=[s.tile(s.art("icon_clean"),"Nothing",pick.bind(""),"now" if now_=="" else "")]
	var open:=Jobs.choices(slot,r)
	for piece:String in Jobs.DECOR[slot][2]:
		var id:=piece.substr(piece.find("_")+1)
		var words:String={"toy":Things.TOYS,"dish":Things.DISHES,"crop":Things.CROPS}[piece.get_slice("_",0)][id][0]
		var has:bool=piece in open
		var at:int=(Jobs.DECOR[slot][2].find(piece)-2)/2+1
		cards.append(s.tile(s.art(piece),words,pick.bind(piece) if has else func():s.toast("Yours at rank: %s"%Jobs.RANKS[at]),"now" if piece==now_ else ("" if has else Jobs.RANKS[at]),not has))
	s._fill("Decorate the cafe","See it at the teacup cafe",s.column([s.line(tabs),s.grid(cards)]))

# --- favors ----------------------------------------------------------------
func _wants(row:Array)->Array: # [picture, what to do]
	var n:="" if row[3]==1 else "%d x "%row[3]
	match row[1]:
		"find":return ["find_"+row[2],"Find and show: "+Town.find(row[2])[0]]
		"fish":return ["fish_"+row[2],"Catch and show: "+n+Things.FISH[row[2]][0]]
		"dish":return ["dish_"+row[2],"Cook and give: "+n+Things.DISHES[row[2]][0]]
		"crop":return ["crop_"+row[2],"Grow and give: "+n+Things.CROPS[row[2]][0]]
		"job":return ["tool_jobsign","Work %s as %s"%["a shift" if row[3]==1 else "%d shifts"%row[3],Jobs.JOBS[row[2]][0].to_lower()]]
		"carry":return ["shop_box","Bring a parcel to %s, %s"%[_name(row[2]),Town.PLACES[Town.NEIGHBORS[row[2]][2]].name]]
		"visit":return ["place_"+row[2],"Visit: "+Town.PLACES[row[2]].name]
	var place:String=row[2].get_slice("_",0)
	for r in Town.PLACES[place].spots:
		if place+"_"+r[0]==row[2]:return ["spot_"+row[2],"Try: %s, %s"%[r[1],Town.PLACES[place].name]]
	return ["place_"+place,"Visit: "+Town.PLACES[place].name]

func favors(_arg:String)->void:
	var d:Dictionary=s.play.store.data
	var cards:=[]
	for f in d.favors:
		var row:Array=Mail.FAVORS[f.i]
		cards.append(s.tile(s.art(_wants(row)[0]),"For "+_name(row[0]),s.open.bind("favor:%d"%f.i),"Ready!" if life.ready(f.i) else "%d of %d"%[life.progress(f.i),row[3]],false,Vector2(178,142)))
	# A few who would be glad of help today; a new handful every day.
	var asking:=Town.NEIGHBORS.keys().filter(func(id):return life.carrying(id)<0 and life.offer(id)>=0)
	var rng:=RandomNumberGenerator.new()
	rng.seed=d.day
	for k in mini(6,asking.size()):
		var id:String=asking.pop_at(rng.randi()%asking.size())
		cards.append(s.tile(s.art("guest_"+id),_name(id),s.open.bind("favor:%d"%life.offer(id)),"needs a hand",false,Vector2(178,142)))
	s._fill("Favors","%d of %d done. %d of %d in your pocket"%[d.helped.size(),Mail.FAVORS.size(),d.favors.size(),life.AT_ONCE],
		s.grid(cards) if not cards.is_empty() else s.column([s.text("You helped everybody. The whole town hums your name.",18,s.BERRY,s.TITLE)]))

func favor(arg:String)->void:
	var i:=int(arg)
	if not arg.is_valid_int() or i<0 or i>=Mail.FAVORS.size() or i in s.play.store.data.helped:return favors("")
	var row:Array=Mail.FAVORS[i]
	var mine:bool=not life._open_favor(i).is_empty()
	var want:=_wants(row)
	var parts:=[s.text("\"%s\""%row[4],18,s.INK,s.TITLE),s.text(want[1],15,s.BERRY)]
	var buttons:=[]
	if not mine:
		buttons.append(s.btn("I will do it",func():
			if life.accept(i):s._show_page("favor:%d"%i)
			else:s.toast("Your pocket is full. Finish one first"),true,130))
	elif life.ready(i):
		var by_mail:bool=life._me()==row[0]
		parts.append(s.text("Ready! "+("Melody wears their look today, so send it by mail." if by_mail else "They are waiting at %s."%Town.PLACES[Town.NEIGHBORS[row[0]][2]].name),15))
		if by_mail or not s.play.town.find_folk(row[0]).is_empty():buttons.append(s.btn("Send it" if by_mail else "Here you go!",func():
			s.close()
			if life.finish(i) and by_mail:s.play.say(row[5]),true,130))
		else:buttons.append(s.btn("Go to them",s.open.bind("place:"+Town.NEIGHBORS[row[0]][2]),true,130))
	else:
		parts.append(s.text("%d of %d"%[life.progress(i),row[3]],15,s.MUTED))
		buttons.append(s.btn("Show me where",func():_lead(row),true,130))
	if mine:buttons.append(s.btn("Give it back",func():
		life.forget(i)
		s._show_page("favors"),false,120))
	parts.append(s.line(buttons))
	s._fill("A favor for "+_name(row[0]),Town.PLACES[Town.NEIGHBORS[row[0]][2]].name,s._pair(s.art(want[0]),s.column(parts,10)))

func _lead(row:Array)->void:
	match row[1]:
		"find":s.open("place:"+row[2].get_slice("_",0))
		"spot":s.open("place:"+row[2].get_slice("_",0))
		"visit":s.open("place:"+row[2])
		"job":s.open("job:"+row[2])
		"carry":s.open("place:"+Town.NEIGHBORS[row[2]][2])
		"fish":s.open("fish")
		"crop":s.open("garden")
		"dish":s.open("recipe:"+row[2])

# --- mail ------------------------------------------------------------------
func mail(_arg:String)->void:
	life.deliver()
	var post:Dictionary=s.play.store.data.post
	var cards:=[s.tile(s.art("icon_mail"),Things.LETTERS[s.play.store.data.letter%Things.LETTERS.size()][0],s.open.bind("note"),"Letter of the day",false,Vector2(150,132))]
	var keys:=post.keys()
	keys.reverse()
	keys.sort_custom(func(a,b):return post[a]==0 and post[b]!=0)
	for k in keys:
		var recipe:bool=k.begins_with("r:")
		cards.append(s.tile(s.art("dish_"+k.substr(2) if recipe else "guest_"+k.substr(2)),_name(life.sender(k)),s.open.bind("letter:"+k.replace(":","/")),"New!" if post[k]==0 else ("Recipe" if recipe else ("Answered" if post[k]==2 else "Read")),false,Vector2(150,132)))
	s._fill("Letters","%d new. Friends write when they know you better"%life.unread(),s.grid(cards))

func letter(arg:String)->void:
	var key:=arg.replace("/",":")
	if not s.play.store.data.post.has(key):return mail("")
	life.read(key)
	var from:String=life.sender(key)
	var id:=key.substr(2)
	var recipe:=key.begins_with("r:")
	var parts:=[s.text("Dear friend,",15,s.MUTED),s.text(Mail.RECIPES[id][1] if recipe else Mail.LETTERS[id],19,s.INK,s.TITLE)]
	if recipe:parts.append(s.text("New recipe: "+Things.DISHES[id][0],16,s.BERRY))
	var buttons:=[]
	if recipe:buttons.append(s.btn("Cook it",s.open.bind("recipe:"+id),true,100))
	if s.play.store.data.post[key]<2:
		for k in life.REPLIES.size():buttons.append(s.btn(life.REPLIES[k][0],func():
			life.answer(key,k)
			s.toast(life.REPLIES[k][2])
			s._show_page("letter:"+arg),k==0 and not recipe,120))
	else:parts.append(s.text("You wrote back.",14,s.MUTED))
	parts.append(s.line(buttons))
	s._fill("From "+_name(from),Town.PLACES[Town.NEIGHBORS[from][2]].name,s._pair(s.art("dish_"+id if recipe else "guest_"+from),s.column(parts,10)))

func note(_arg:String)->void:s._mail()

# --- festivals -------------------------------------------------------------
## Days until it comes round again.
func _away(id:String)->int:
	var now_:=Time.get_date_dict_from_system()
	var from:=Time.get_unix_time_from_datetime_dict({"year":now_.year,"month":now_.month,"day":now_.day})
	for y in 2:
		var at:=Time.get_unix_time_from_datetime_dict({"year":now_.year+y,"month":int(Fest.DAYS[id][1].left(2)),"day":int(Fest.DAYS[id][1].right(2))})
		if at>=from:return int(at-from)/86400
	return 0

func days(_arg:String)->void:
	var ids:=Fest.DAYS.keys()
	ids.sort_custom(func(a,b):return _away(a)<_away(b))
	var cards:=[]
	for id in ids:
		var n:=_away(id)
		cards.append(s.tile(s.art("spot_fair_"+id),Fest.DAYS[id][0],s.open.bind("day:"+id),"Today!" if n==0 else Fest.date(id)+(", tomorrow" if n==1 else ""),false,Vector2(178,142)))
	s._fill("Festivals","%d of %d kept in a globe. Hold any of them on any day"%[s.play.store.data.fests.size(),Fest.DAYS.size()],s.grid(cards))

func day(id:String)->void:
	if not Fest.DAYS.has(id):return days("")
	var d:Array=Fest.DAYS[id]
	var n:int=s.play.store.data.fests.get(id,0)
	s._fill(d[0],"%s, %s"%[Fest.date(id),Town.PLACES[d[2]].name],s._pair(s.art("spot_fair_"+id),s.column([s.text(d[3],18,s.BERRY,s.TITLE),
		s.text("Collect the eight little things and dance with everybody."+(" The first time, a globe with the whole festival inside is yours to keep." if n<1 else " Your globe is in the toy box."),15),
		s.line([s.btn("Go now",func():
			s.close()
			s.play.town.visit(d[2],id),true,120)]+([s.btn("Toy box",s.open.bind("toys"),false,100)] if n>0 else []))],10)))
