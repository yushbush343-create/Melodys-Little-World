extends RefCounted

const TYPES = ["Bedroom","Kitchen","Tea nook","Bathroom","Nursery","Hobby room","Porch","Garden"]
const MARGINS=[0.,.4,.8,1.6]
const LIMITS = {"extension":4,"rotation":4,"floor":24,"back":30,"left":30,"door":12,"window":12,"roof":8}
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
const Arrangements=preload("res://scene/cottage_arrangements.gd")
static func furnished(kind:String,x:int,z:int)->Dictionary:
	var r=room(kind,x,z)
	var theme=TYPES.find(kind)
	r.back=[0,13,20,15,22,8,1,4][theme]
	r.left=[10,3,0,5,2,18,1,4][theme]
	r.floor=[0,15,6,17,4,2,1,10][theme]
	r.door=r.back%10
	r.layout=Arrangements.new().furnish(kind)
	return r

static func complete()->Dictionary:
	var h={"rooms":[],"active":0}
	# Keep the room indices stable. The entry opens into the tea room,
	# with the kitchen beside the veranda and sleeping rooms at the back.
	var cells=[Vector2i(0,0),Vector2i(0,1),Vector2i(1,1),Vector2i(1,0),
		Vector2i(2,0),Vector2i(2,1),Vector2i(0,2),Vector2i(1,2)]
	for i in TYPES.size():
		h.rooms.append(furnished(TYPES[i],cells[i].x,cells[i].y))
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
	return MARGINS[int(h.rooms[index].extension)]
