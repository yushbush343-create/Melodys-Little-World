extends RefCounted

const TYPES = ["Bedroom","Kitchen","Tea nook","Bathroom","Nursery","Hobby room","Porch","Garden"]
const LIMITS = {"extension":3,"rotation":4,"floor":24,"back":30,"left":30,"door":12,"window":12,"roof":8}
const SIDES = [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]

static func room(kind:String,x:int,z:int)->Dictionary:
	var r={"kind":kind,"x":x,"z":z,"layout":[],"template":"blank","storage":{}}
	for key in LIMITS:r[key]=0
	return r

static func start()->Dictionary:
	return {"active":0,"rooms":[room("Bedroom",0,0)]}

static func cell(r:Dictionary)->Vector2i:
	return Vector2i(int(r.x),int(r.z))

static func index_at(h:Dictionary,pos:Vector2i)->int:
	for i in h.rooms.size():
		if cell(h.rooms[i])==pos:return i
	return -1

static func integer(n:Variant,low:int,high:int)->bool:
	return (n is int or n is float) and n>=low and n<=high and n==floor(n)

static func valid(h:Variant)->bool:
	if not h is Dictionary or h.size()!=2 or not h.get("rooms") is Array:return false
	if h.rooms.size()>32 or not integer(h.get("active"),0,h.rooms.size()-1):return false
	var cells={}
	for r in h.rooms:
		if not r is Dictionary or r.size()!=6+LIMITS.size() or r.get("kind") not in TYPES:return false
		if not integer(r.get("x"),-32,32) or not integer(r.get("z"),-32,32):return false
		if not r.get("layout") is Array or not r.get("storage") is Dictionary:return false
		if r.get("template") not in ["blank","furnished"]:return false
		for key in LIMITS:
			if not integer(r.get(key),0,LIMITS[key]-1):return false
		if cells.has(cell(r)):return false
		cells[cell(r)]=true
	# Adjacent cells share a doorway. Reject disconnected islands after edits.
	var queue=[cell(h.rooms[0])]
	while not queue.is_empty():
		var p:Vector2i=queue.pop_back()
		if not cells.erase(p):continue
		for side in SIDES:
			if cells.has(p+side):queue.append(p+side)
	return cells.is_empty()

# Local coordinates keep existing furniture transforms intact across plan edits.
const PRESETS={
	"Bedroom":["sleigh_bed","wardrobe","nightstand","dressing_table","ottoman"],
	"Kitchen":["farm_sink","refrigerator","range_oven","island","breakfast_stool"],
	"Tea nook":["tea_table","china_hutch","bistro_chair","serving_cart","bistro_chair"],
	"Bathroom":["soaking_tub","linen_cabinet","washstand","laundry_hamper","bath_mat"],
	"Nursery":["cot","changing_station","stacking_tower","toy_chest","nursery_rocker"],
	"Hobby room":["craft_desk","easel","art_trolley","studio_bench","yarn_basket"],
	"Porch":["swing_bench","shoe_rack","boot_basket","porch_rocker","welcome_mat"],
	"Garden":["gazebo","bird_fountain","flower_bed","garden_bridge","topiary"]
}
const SPOTS=[Vector2(-1.99,-1.19),Vector2(2.52,-1.65),Vector2(1.10,-1.65),Vector2(-1.99,1.45),Vector2(2.6,1.73)]
static func furnished(kind:String,x:int,z:int)->Dictionary:
	var r=room(kind,x,z)
	var theme=TYPES.find(kind)
	r.back=theme*3
	r.left=theme*3
	r.floor=theme*2
	for i in SPOTS.size():
		r.layout.append({"id":"starter_"+str(i),"catalog":"home_"+PRESETS[kind][i]+"_"+str((i+theme)%4),
			"x":-1.72 if i==0 else SPOTS[i].x,"y":.045,"z":SPOTS[i].y,"yaw":0,"scale":.79 if kind=="Garden" and i==0 else (.68 if i==2 else 1),"variant":theme%4,"support":"floor","group":"","state":false})
	return r

static func complete()->Dictionary:
	var h={"rooms":[],"active":0}
	for i in TYPES.size():
		h.rooms.append(furnished(TYPES[i],i%3,floori(i/3.0)))
	return h

static func pack(state:Dictionary)->Dictionary:
	var h:Dictionary=state.get("cottage",start()).duplicate(true)
	var r:Dictionary=h.rooms[int(h.active)]
	r.layout=state.layout.duplicate(true)
	r.template=state.template
	return h

static func unpack(state:Dictionary,h:Dictionary,index:int)->Dictionary:
	var next=state.duplicate(true)
	next.cottage=h.duplicate(true)
	next.cottage.active=index
	var r:Dictionary=next.cottage.rooms[index]
	next.layout=r.layout
	r.layout=[]
	next.template=r.template
	return next

static func neighbor(h:Dictionary,index:int,side:int)->int:
	var r:Dictionary=h.rooms[index]
	return index_at(h,cell(r)+SIDES[(side+int(r.rotation))%4])

static func thresholds(h:Dictionary,index:int)->Array[Rect2]:
	var result:Array[Rect2]=[]
	if h.is_empty() or h.rooms[index].template=="furnished":return result
	for side in 4:
		if neighbor(h,index,side)<0:continue
		var center=Vector2(SIDES[side])*(Vector2(3.09,2.18)+Vector2.ONE*margin(h,index))
		var span=Vector2(1.26,.64) if side%2==0 else Vector2(.64,1.26)
		result.append(Rect2(center-span*.5,span))
	return result

static func margin(h:Dictionary,index:int)->float:
	if h.is_empty() or h.rooms[index].template=="furnished":return 0.
	return float(h.rooms[index].extension)*.4
