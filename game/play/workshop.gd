extends RefCounted
## What happens to things made by hand: kept, worn, placed, given or sold.
## And the pot where two foods may turn into a secret dish.
const Craft := preload("res://play/craft_data.gd")
const Secret := preload("res://play/secret_data.gd")
const Things := preload("res://play/things.gd")
const Atelier := preload("res://scene/atelier_actor.gd")
const FOOD := {"meal":"a warm meal","drink":"something to drink","bake":"something from the oven","sweet":"something sweet","secret":"another secret dish","bar":"a drink from the bar","cafe":"something from the cafe","potion":"a potion","remedy":"a herb remedy"}
var play

func _init(playground)->void:play=playground
func data()->Dictionary:return play.store.data
func total()->int:return data().crafted.values().reduce(func(a,b):return a+b,0)
func rank()->int:return Craft.rank(total())
func stall_rank()->int:return Craft.rank(data().sold,Craft.SOLD)

## "made:3" is the fourth thing on the shelf; anything else is nothing.
func item(id:String)->Dictionary:
	var i:=int(id.trim_prefix("made:"))
	return data().made[i] if id.begins_with("made:") and i>=0 and i<data().made.size() else {}

func full()->bool:return data().made.size()>=Craft.MAX

## Returns [hearts, new rank or ""].
func finish(kind:String,cols:Array,stars:int)->Array:
	var was:=rank()
	data().made.append({"k":kind,"c":"%s,%s,%s,%d"%(cols.slice(0,3)+[clampi(stars,1,3)])})
	play.store.add(data().crafted,kind)
	play.store.dirty=true
	var up:=rank()>was
	var hearts:=stars+(10 if up else 0)
	play.earn(hearts,"craft")
	return [hearts,Craft.RANKS[rank()] if up else ""]

## Puts it in the room in front of her.
func place(i:int,sheet)->bool:
	var m:=item("made:%d"%i)
	if m.is_empty() or not sheet.toss("made_"+m.k,m.c):return false
	data().made.erase(m)
	play.store.dirty=true
	return true

func wear(i:int)->bool:
	var m:=item("made:%d"%i)
	if m.is_empty():return false
	var craft:String=m.k.get_slice("_",0)
	var spot:=Craft.wear(craft)
	if spot=="shared_print":
		var id:=free_print()
		return play.store.keep_print(stamped(int(m.k.get_slice("_",1)),m.c.split(",")),id) and wear_print(id)
	if spot.is_empty() or not _can_dress():return false
	var design:Dictionary=play.main.room.get_character_design()
	var id:String="made_"+m.k
	_part(design,"shared")[spot]=id
	var dyes:=_part(design,"dyes")
	for part:String in Atelier.SHARED[spot][id][1]:
		var k:=["main","second","accent"].find(part.get_slice(" ",part.get_slice_count(" ")-1))
		if k>=0:dyes["%s/%s/%s"%[spot,id,part]]=m.c.get_slice(",",k)
	return play.main._atelier_requested(design)

func wear_print(id:String)->bool:
	if not play.store.has_print(id) or not _can_dress():return false
	var design:Dictionary=play.main.room.get_character_design()
	_part(design,"shared")["shared_print"]=id
	return play.main._atelier_requested(design)

func _part(design:Dictionary,key:String)->Dictionary:
	if not design.has(key):design[key]={}
	return design[key]

func _can_dress()->bool:
	if play.main.room.get_atelier():return true
	play.say("Pick one of the 60 models first. This look has its own clothes")
	return false

# --- prints ------------------------------------------------------------------
func slots()->Array:return range(1,Atelier.Designs.PRINTS+1).map(func(n):return "print_%d"%n)
func free_print()->String:
	for id in slots():
		if not play.store.has_print(id):return id
	return slots()[-1]

## Cloth stamped at the craft table, in the colours that were picked.
static func stamped(n:int,cols:PackedStringArray)->Image:
	var image:=Image.create(256,256,false,Image.FORMAT_RGB8)
	var ink:=[Color(cols[0]),Color(cols[1]),Color(cols[2])]
	for y in 256:
		for x in 256:
			var c:Color=ink[1]
			if n==0 and (x/16%4==0 or y/16%4==0):c=c.lerp(ink[0],.55 if x/16%4==0 and y/16%4==0 else .28)
			elif n==2 and (x+y)/16%4==0:c=c.lerp(ink[2],.45)
			elif n==4 and y/16%4==0:c=c.lerp(ink[0],.35)
			# Two rows of motifs, the second half a step along, so the tile repeats.
			var cell:=Vector2(fposmod(x+(32. if y/64%2 else 0.),64.)-32.,y%64-32.)
			var a:=atan2(cell.x,-cell.y)
			var odd:=(x+(32 if y/64%2 else 0))/64%2==(y/64/2)%2
			var r:=cell.length()
			var edge:=0.
			match (n+int(odd))%3:
				0:edge=19.*(.76+.24*cos(a*5.)) # flower
				1: # heart
					var q:=Vector2(cell.x,-cell.y+2.)/14.
					edge=99. if pow(q.length_squared()-1.,3.)<q.x*q.x*q.y*q.y*q.y else 0.
				2:edge=16.*(.70+.30*cos(a*5.)) if absf(cos(a*2.5))>.2 else 7. # star
			if r<edge:c=ink[0] if odd else ink[2]
			if r<4.5 and (n+int(odd))%3==0:c=Color("#FFD45E")
			image.set_pixel(x,y,c)
	return image

# --- the secret pot --------------------------------------------------------------
func foods()->Array:
	return data().pantry.keys()+data().basket.keys()
func count(food:String)->int:return int(data().pantry.get(food,data().basket.get(food,0)))
static func food_name(food:String)->String:
	return "Fresh fish" if food=="fish" else (Things.DISHES if Things.DISHES.has(food) else Things.CROPS)[food][0]
static func food_art(food:String)->String:
	return "fish_honey_koi" if food=="fish" else ("dish_" if Things.DISHES.has(food) else "crop_")+food

static func hint_of(food:String)->String:
	return FOOD[Things.DISHES[food][1]] if Things.DISHES.has(food) else ("something from the pond" if food=="fish" else "something from the garden")
func riddle(id:String)->String:
	var b:String=Secret.LIST[id][3]
	return "%s with %s?"%[food_name(Secret.LIST[id][2]),hint_of(b)]

## Returns [dish or "", is it new, hearts]. Two foods with no secret stay hers.
func mix(a:String,b:String)->Array:
	var id:=Secret.mix(a,b)
	if a==b or count(a)<1 or count(b)<1 or id.is_empty():return ["",false,0]
	for f in [a,b]:play.store.add(data().pantry if data().pantry.has(f) else data().basket,f,-1)
	var fresh:bool=id not in data().secrets
	if fresh:data().secrets.append(id)
	play.store.add(data().pantry,id)
	play.store.dirty=true
	play.earn(5 if fresh else 1,"mix")
	return [id,fresh,5 if fresh else 1]

## A nudge for a mix that made nothing.
func nudge(a:String,b:String)->String:
	for f in [a,b]:
		for id in Secret.LIST:
			if id not in data().secrets and f in [Secret.LIST[id][2],Secret.LIST[id][3]]:
				var other:String=Secret.LIST[id][3] if Secret.LIST[id][2]==f else Secret.LIST[id][2]
				return "%s would love to meet %s"%[food_name(f),hint_of(other)]
	return "These two have told all their secrets"

# --- the market stall ----------------------------------------------------------------
## `sales` holds [thing, was it what they asked for]. Returns [hearts, new rank or ""].
func sell(sales:Array,folk:Array)->Array:
	var was:=stall_rank()
	var hearts:=0
	for one in sales:
		if one[0] not in data().made:continue
		data().made.erase(one[0])
		hearts+=Craft.price(one[0])+(3 if one[1] else 0)
		data().sold+=1
	for id in folk:
		if play.town._today("stall:"+id):play.town.grow_closer(id,2)
	var up:=stall_rank()>was
	if up:hearts+=10
	play.store.dirty=true
	play.earn(hearts,"job")
	return [hearts,Craft.STALL[stall_rank()] if up else ""]
