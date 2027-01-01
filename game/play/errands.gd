extends Node
## What the town asks for and gives back: shifts at 20 jobs, 100 favors, the
## mail with its recipes, the cafe she decorates and 20 festival days.
const Jobs := preload("res://play/jobs_data.gd")
const Mail := preload("res://play/mail_data.gd")
const Fest := preload("res://play/festival_data.gd")
const Town := preload("res://play/town_data.gd")
const Things := preload("res://play/things.gd")
const AT_ONCE := 5 # favors in her pocket at a time
const LETTER_AT := 2 # friendship level for the first letter, and for a recipe
const RECIPE_AT := 3
const REPLIES := [["Send a heart","heart_hands","The heart arrives before supper"],["Tell a joke","giggle","They will laugh at it twice"],["Draw a tiny picture","ta_da","It will hang by their bed"]]

var play # playground
var fest := "" # the festival being held right now
var bits:Array[Dictionary]=[] # its little things still to collect
var _decor:Array[Node3D]=[]
var _spark := 2.
var _dance := 0.

func data()->Dictionary:return play.store.data
func _changed()->void:
	play.store.dirty=true
	play.changed.emit()
func _me()->String:return str(play.main.room.get_character_design().get("model",""))

# --- shifts ----------------------------------------------------------------
func shifts(place:String)->int:return int(data().jobs.get(place,0))
func rank(place:String)->int:return Jobs.rank(shifts(place))

## Returns what to tell her: hearts, and the new rank or "".
func shift_done(place:String,stars:int)->Array:
	var was:=rank(place)
	play.store.add(data().jobs,place)
	play.store.dirty=true
	var hearts:=1+stars+rank(place)
	for id in Town.neighbors(place):
		if id!=_me() and play.town._today("shift:"+id):play.town.grow_closer(id,1)
	note("job",place)
	play.earn(hearts,"job")
	if rank(place)==was:return [hearts,""]
	var gift:=Things.DISHES.keys().filter(func(d):return Things.DISHES[d][1]=="sweet" and knows(d)).pick_random() as String
	play.store.add(data().pantry,gift)
	return [hearts,"%s! A present: %s"%[Jobs.RANKS[rank(place)],Things.DISHES[gift][0].to_lower()]]

# --- favors ----------------------------------------------------------------
func _open_favor(i:int)->Dictionary:
	for f in data().favors:
		if f.i==i:return f
	return {}

## The next thing this neighbor would ask, or -1.
func offer(id:String)->int:
	for i in Mail.FAVORS.size():
		if Mail.FAVORS[i][0]==id and i not in data().helped and _open_favor(i).is_empty():return i
	return -1

## The favor of theirs she already carries, or -1.
func carrying(id:String)->int:
	for f in data().favors:
		if Mail.FAVORS[f.i][0]==id:return f.i
	return -1

func accept(i:int)->bool:
	if i in data().helped or not _open_favor(i).is_empty() or data().favors.size()>=AT_ONCE:return false
	data().favors.append({"i":i,"n":0})
	_changed()
	return true

func forget(i:int)->void:
	data().favors.erase(_open_favor(i))
	_changed()

func progress(i:int)->int:
	var row:Array=Mail.FAVORS[i]
	var have:int=_open_favor(i).get("n",0)
	match row[1]:
		"find":have=int(data().finds.has(row[2]))
		"fish":have=int(data().fish.get(row[2],0))
		"dish":have=int(data().pantry.get(row[2],0))
		"crop":have=int(data().basket.get(row[2],0))
		"carry":
			if row[2]==_me():have=1 # nobody else to hand it to
	return mini(have,row[3])
func ready(i:int)->bool:return progress(i)>=Mail.FAVORS[i][3]

## Something happened that a favor may be waiting for.
func note(kind:String,what:String)->void:
	play.story.note(kind,what)
	for f in data().favors:
		var row:Array=Mail.FAVORS[f.i]
		if row[1]!=kind or row[2]!=what or f.n>=row[3]:continue
		f.n+=1
		play.store.dirty=true
		if f.n>=row[3]:play.say("Done! Go and tell %s"%Town.NEIGHBORS[row[0]][0])

func finish(i:int)->bool:
	if _open_favor(i).is_empty() or not ready(i):return false
	var row:Array=Mail.FAVORS[i]
	if row[1]=="dish":play.store.add(data().pantry,row[2],-row[3])
	elif row[1]=="crop":play.store.add(data().basket,row[2],-row[3])
	data().favors.erase(_open_favor(i))
	data().helped.append(i)
	var f:Dictionary=play.town.find_folk(row[0])
	if not f.is_empty():
		play.town._face(f,play.hero().global_position)
		play.town.act(f,["group_hug","heart_hands","twirl","victory"].pick_random())
		f.busy=10.
		play.town.speak(f,row[5])
		play.main.room.play_emote("give_gift" if row[1] in ["dish","crop"] else "ta_da")
		play.burst(f.node.global_position+Vector3(0,play.tall(),0),"heart",22)
	play.main.sound.feedback("pet",true,1.4)
	play.town.grow_closer(row[0],3)
	play.earn(4,"favor")
	_changed()
	return true

## A parcel is handed over by simply saying hello.
func met(id:String)->bool:
	for f in data().favors:
		var row:Array=Mail.FAVORS[f.i]
		if row[1]=="carry" and row[2]==id and f.n<row[3]:
			note("carry",id)
			var who:Dictionary=play.town.find_folk(id)
			if not who.is_empty():
				play.town.act(who,"open_gift")
				play.town.speak(who,"For me? From %s? Oh, tell them I love it!"%Town.NEIGHBORS[row[0]][0])
			return true
	return false

# --- mail ------------------------------------------------------------------
func knows(dish:String)->bool:
	if Things.DISHES[dish][1]=="secret":return dish in data().secrets
	return not Mail.RECIPES.has(dish) or data().post.has("r:"+dish)

## Brings what good friends have written. 0 is unread, 1 read, 2 answered.
func deliver()->int:
	var fresh:=0
	for id in Mail.LETTERS:
		if Town.level(play.town.points(id))>=LETTER_AT and not data().post.has("l:"+id):
			data().post["l:"+id]=0
			fresh+=1
	for dish in Mail.RECIPES:
		if Town.level(play.town.points(Mail.RECIPES[dish][0]))>=RECIPE_AT and not data().post.has("r:"+dish):
			data().post["r:"+dish]=0
			fresh+=1
	if fresh>0:_changed()
	return fresh

func unread()->int:return data().post.values().count(0)

func read(key:String)->void:
	if data().post.get(key,1)==0:
		data().post[key]=1
		_changed()

func answer(key:String,k:int)->void:
	if data().post.get(key,2)==2:return
	data().post[key]=2
	play.town.grow_closer(sender(key),1)
	play.main.room.play_emote(REPLIES[k][1])
	play.earn(1,"mail")

static func sender(key:String)->String:return key.substr(2) if key.begins_with("l:") else Mail.RECIPES[key.substr(2)][0]

## Something waits for her: shown as a dot on the To do button.
func waits()->bool:
	return unread()>0 or data().favors.any(func(f):return ready(f.i)) or Fest.today()!="" and not data().fests.has(Fest.today())

# --- the island, dressed ---------------------------------------------------
## The nearest free place to `want` with `room` around it.
func _clearing(want:Vector2,room:float,rows:Array)->Vector2:
	var best:=want
	var score:=-INF
	for x in 41:
		for y in 33:
			var p:=Vector2(-5.+.25*x,-3.5+.25*y)
			if p.distance_to(Vector2(1.,3.))<1.1+room or not play.town._open(p):continue
			var gap:=INF
			for r in rows:gap=minf(gap,p.distance_to(Vector2(r[4],r[5]))-.5*maxf(r[7],r[8])-(float(r[11].get("r",0.)) if r[11] is Dictionary else 0.))
			var s:=minf(gap-room,0.)*6.-p.distance_to(want)
			if s>score:
				score=s
				best=p
	return best

## Rows like the island's own spots: the festival's big thing.
func extra_spots()->Array:
	if fest.is_empty():return []
	var d:Array=Fest.DAYS[fest]
	var p:=_clearing(Vector2(-.6,.2),.95,play.town.about().spots)
	return [["fair",d[0],d[3],d[5],p.x,p.y,0.,1.25,1.25,d[7],d[6],{}]]

func sign_spot(rows:Array)->Vector2:return _clearing(Vector2(2.4,.6),.45,rows)

func decor_blocks()->Array[Rect2]:
	var out:Array[Rect2]=[]
	if play.town.here=="cafe":
		for slot in data().cafe:
			var at:Array=Jobs.DECOR[slot][1]
			out.append(Rect2(at[0]-.3,at[2]-.3,.6,.6))
	return out

## Her own choices around the cafe.
func decorate()->void:
	for n in _decor:
		if is_instance_valid(n):n.queue_free()
	_decor.clear()
	if play.town.here!="cafe":return
	for slot in data().cafe:
		var at:Array=Jobs.DECOR[slot][1]
		var n:Node3D=play.piece(data().cafe[slot])
		n.position=Vector3(at[0],at[1],at[2])
		n.rotation.y=deg_to_rad(at[3])
		n.scale=Vector3.ONE*at[4]
		play.town.add_child(n)
		_decor.append(n)

func set_decor(slot:String,piece:String)->void:
	if piece.is_empty():data().cafe.erase(slot)
	else:data().cafe[slot]=piece
	_changed()
	if play.town.here=="cafe":
		play.town.fence()
		decorate()

## Eight little things to collect around the big one.
func scatter()->void:
	bits.clear()
	if fest.is_empty():return
	var rng:=RandomNumberGenerator.new()
	rng.seed=hash(fest)+data().day
	for tries in 400:
		if bits.size()==Fest.BITS:break
		var p:=Vector2(rng.randf_range(-5.2,5.2),rng.randf_range(-3.2,4.2))
		if not play.town._open(p) or p.distance_to(Vector2(1.,3.))<1.2:continue
		if bits.any(func(b):return b.at.distance_to(p)<1.1) or play.town.treasure.any(func(t):return t.at.distance_to(p)<.7):continue
		var n:Node3D=play.piece("tool_token_"+fest)
		play.town.add_child(n)
		n.position=Vector3(p.x,.35,p.y)
		bits.append({"node":n,"at":p})

func gather(b:Dictionary)->void:
	bits.erase(b)
	var got:=Fest.BITS-bits.size()
	play.main.sound.note(pow(2.,[0,2,4,5,7,9,11,12][clampi(got-1,0,7)]/12.))
	play.burst(b.node.global_position,Fest.DAYS[fest][7],10)
	var up:Tween=b.node.create_tween()
	up.tween_property(b.node,"scale",b.node.scale*1.5,.12)
	up.tween_property(b.node,"scale",Vector3.ONE*.01,.18)
	up.tween_callback(b.node.queue_free)
	if not bits.is_empty():
		play.say("%d of %d"%[got,Fest.BITS])
		return
	var first:bool=not data().fests.has(fest)
	play.store.add(data().fests,fest)
	play.store.dirty=true
	celebrate()
	if first:
		data().owned.append("keep:globe_fair_"+fest)
		play.say("You found them all! A %s globe waits in your toy box"%Fest.DAYS[fest][0])
	else:play.say("You found them all! %s was lovely"%Fest.DAYS[fest][0])
	play.earn(15 if first else (5 if play.town._today("fest:"+fest) else 0),"festival")

## Everybody dances around the big thing.
func celebrate()->void:
	if fest.is_empty():return
	_dance=7.
	for f in play.town.folk:
		if f.busy<=0.:play.town.act(f,["dance","disco","happy_feet","twirl","cheer"].pick_random())
	play.main.room.play_emote(Fest.DAYS[fest][6])

func _process(dt:float)->void:
	if fest.is_empty() or not play.town.on():return
	var me:Vector2=play.town._flat(play.hero().position)
	for b in bits.duplicate():
		if not play.still():
			b.node.rotation.y+=dt*1.6
			b.node.position.y=.35+sin(play.town._clock*2.6+b.at.x*2.)*.05
		if b.at.distance_to(me)<.55:gather(b)
	_dance=maxf(0.,_dance-dt)
	_spark-=dt*(3. if _dance>0. else 1.)
	if _spark<=0.:
		_spark=2.6
		var big:Array=play.town.spots.filter(func(s):return s.row[0]=="fair")
		if not big.is_empty():play.burst(big[0].node.global_position+Vector3(randf_range(-.6,.6),1.7,randf_range(-.2,.5)),Fest.DAYS[fest][7],6)
