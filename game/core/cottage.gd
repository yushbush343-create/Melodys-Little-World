extends RefCounted

const TYPES = ["Bedroom","Kitchen","Tea nook","Bathroom","Nursery","Hobby room","Porch","Garden"]
const LIMITS = {"rotation":4,"floor":24,"back":30,"left":30,"door":12,"window":12,"roof":8}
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
