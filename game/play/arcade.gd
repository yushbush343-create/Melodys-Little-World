extends "res://play/hands.gd"
## A game of the little fair on a real table: turns, a clock when there is one,
## score, two players on one phone, and balls that roll and fly.
const Data := preload("res://play/arcade_data.gd")
const TEAM := [Color("#ee5f7c"),Color("#5b9bd9")]
const NAMES := ["Strawberry","Blueberry"]
const G := 5.

static func make(id_:String)->Control:
	var b:Control=load("res://play/arcade_%s.gd"%Data.FILES[Data.GAMES[id_][4]]).game(id_)
	b.id=id_
	return b

var id:=""
var level:=1
var hard:=1
var calm:=false # no clock
var duo:=false
var score:=[0,0]
var who:=0
var shot:=0
var turns:=5 # per player
var goal:=100. # points for three stars
var limit:=0.
var left_:=0.
var rest:=0.
var ready_:=false # a finger may play now
var walls:Array=[] # {a,b,r,k}: things a ball bounces off, on a flat plane
var note_:="" # a small line under the score
var _joy:=0.
var _at:=Vector2.ZERO # the finger, in screen pixels of this board
var _dots:Array=[]
var _shown:=0.

# What each game fills in.
func open()->void:pass # once
func fresh()->void:pass # every turn
func go(_dt:float)->void:pass
func down(_p:Vector3)->void:pass
func move(_p:Vector3,_by:Vector3)->void:pass
func up(_p:Vector3)->void:pass
func ended()->void:pass

func start()->void:
	hint_y=275.
	hint=Data.GAMES[id][2]
	rng.seed=hash(id)+level*97
	open()
	goal*=[.75,1.,1.1][hard]
	if limit>0. and not calm and not duo:
		left_=limit
		turns=999
	_begin_turn()

## A game with a clock; without one it is this many tries instead.
func timed(seconds:float,tries:int)->void:
	limit=seconds
	turns=tries

## The same finish line whatever the difficulty.
func whole(n:float)->void:goal=n/[.75,1.,1.1][hard]

func ease_()->float:return [1.35,1.,.78][hard] # how kind sizes are
func pace()->float:return [.78,1.,1.22][hard]*(1.+.35*lv()) # how quick things are
func lv()->float:return (level-1)/19.
func clocked()->bool:return left_>0. or limit>0. and not calm and not duo

func _begin_turn()->void:
	for n in loose:
		if is_instance_valid(n):n.queue_free()
	loose.clear()
	ready_=true
	fresh()

## This turn is played. The next begins after a breath.
func used(wait_:=.8)->void:
	if not ready_:return
	ready_=false
	rest=wait_

func gain(n:int,at:Vector3,words:="")->void:
	score[who]+=n
	if cam:pop((words+"  " if words else "")+"+%d"%n,screen(stage.global_position+at),TEAM[who] if duo else BERRY)
	ring_out("place",1.+minf(.8,n/60.))
	if play:puff("star",at,4 if n<20 else 9)
	joy(n>=20)
func miss(at:Vector3,words:="So close!")->void:
	if cam:pop(words,screen(stage.global_position+at),MUTED)
	ring_out("select",.8)

## Melody hops when something good happens.
func joy(big:=true)->void:
	if big and _joy<=0. and play and not still and play.main.room.perched()=="work":
		_joy=1.1
		play.main.room._perch.clip="boing"

func work(dt:float)->void:
	if _joy>0.:
		_joy-=dt
		if _joy<=0. and play.main.room.perched()=="boing":play.main.room._perch.clip="work"
	if over:return
	if clocked():
		left_=maxf(0.,left_-dt)
		if left_<=0.:return wrap_up()
	go(dt)
	if over:return
	if not ready_:
		rest-=dt
		if rest<=0.:
			shot+=1
			if shot>=turns*(2 if duo else 1):return wrap_up()
			who=shot%2 if duo else 0
			if duo:ring_out("select",1.2+who*.3)
			_begin_turn()

func wrap_up()->void:
	if over:return
	ended()
	points=maxi(score[0],score[1])
	var q:float=score[0]/maxf(1.,goal)
	if play:play.main.room.perch(play.hero().global_position,0.,"boing" if not still else "work")
	puff("confetti",Vector3(0,.35,0),24)
	done(3 if q>=1. else (2 if q>=.55 else 1))

func winner()->int:return -1 if score[0]==score[1] else (0 if score[0]>score[1] else 1)

## The field itself, sculpted in metres, so nothing is resized.
func board(name_:String,at:Vector3)->Node3D:
	var n:=prop(name_,at)
	_near_layer(n)
	return n

# --- fingers ---------------------------------------------------------------
func feel(where:Vector2)->void:_at=where
func touch(p:Vector3)->void:
	if ready_:down(p)
func slide(p:Vector3,by:Vector3)->void:
	if ready_:move(p,by)
func let_go(p:Vector3)->void:
	if ready_:up(p)

## Where the finger points on an upright plane at this depth.
func aim(z:float)->Vector3:
	var ray:=_ray(_at)
	var hit=Plane(Vector3.BACK,stage.global_position.z+z).intersects_ray(ray[0],ray[1])
	return stage.to_local(hit) if hit!=null else Vector3.ZERO

## How far the finger is from something in the air, in metres.
func off(at:Vector3)->float:
	var ray:=_ray(_at)
	var to:Vector3=stage.global_position+at-ray[0]
	return (to-ray[1]*to.dot(ray[1])).length()

# --- balls -----------------------------------------------------------------
func wall(a:Vector2,b:Vector2,k:=.7,r:=.012)->Dictionary:
	var w:={"a":a,"b":b,"r":r,"k":k}
	walls.append(w)
	return w
func peg(p:Vector2,r:float,k:=.8)->Dictionary:return wall(p,p,k,r)

func roll(b:Dictionary,dt:float,drag:=.8,on_hit:=Callable())->void:
	var n:=clampi(ceili(b.v.length()*dt/(b.r*.4)),1,24)
	for i in n:
		b.p+=b.v*dt/n
		for w in walls:
			var q:=Geometry2D.get_closest_point_to_segment(b.p,w.a,w.b)
			var d:Vector2=b.p-q
			var l:=d.length()
			if l>=b.r+w.r:continue
			var out_:Vector2=d/l if l>.0001 else (Vector2.UP if w.a==w.b else (w.b-w.a).orthogonal().normalized())
			b.p=q+out_*(b.r+w.r)
			var spin:float=w.get("w",0.)
			var push:Vector2=(q-w.a).orthogonal()*-spin if spin else Vector2.ZERO
			var into:float=(b.v-push).dot(out_)
			if into<0.:
				b.v-=out_*into*(1.+w.k)
				if on_hit.is_valid():on_hit.call(w,-into)
	b.v*=exp(-drag*dt)

## Two round things meet. Gives back how hard.
func knock(a:Dictionary,b:Dictionary,k:=.8)->float:
	var d:Vector2=b.p-a.p
	var l:=d.length()
	if l>=a.r+b.r or l<.00001:return 0.
	var out_:=d/l
	var both:float=1./a.m+1./b.m
	var over_:float=a.r+b.r-l
	a.p-=out_*over_*(1./a.m)/both
	b.p+=out_*over_*(1./b.m)/both
	var into:float=(a.v-b.v).dot(out_)
	if into<=0.:return 0.
	var j:=into*(1.+k)/both
	a.v-=out_*j/a.m
	b.v+=out_*j/b.m
	return into

## Turns a ball the way it rolls.
func show_ball(b:Dictionary,dt:float,y:float)->void:
	b.node.position=Vector3(b.p.x,y,b.p.y)
	var fast:float=b.v.length()
	if fast>.01 and not still:b.node.rotate(Vector3(b.v.y,0,-b.v.x).normalized(),fast*dt/b.r)

# --- plush friends who play along ---------------------------------------------
var _cast:Array=[]
## Number 0 is the newest plush she owns, the others change with the level.
func mate(i:int)->String:
	if _cast.is_empty():
		var mine:Array=play.store.data.owned.filter(func(o):return o.begins_with("keep:hug_")).map(func(o):return o.trim_prefix("keep:hug_"))
		_cast=Data.HUGS.keys()
		_cast.sort_custom(func(a,b):return hash(a+str(level))<hash(b+str(level)))
		var me:String=mine.back() if not mine.is_empty() and Data.HUGS.has(mine.back()) else "strawberrycow"
		_cast.erase(me)
		_cast.push_front(me)
	return _cast[i%_cast.size()]
func pal(i:int,at:Vector3,size:float,turn_:=0.)->Node3D:return put("toy_hug_"+mate(i),at,size,turn_,true)

## Puts one thing on another, so they move together.
func ride(n:Node3D,on:Node3D,at:Vector3)->Node3D:
	n.get_parent().remove_child(n)
	on.add_child(n)
	n.position=at
	return n

## A little hopping heart over the one you play.
var _mark:Node3D
func you_are(at:Vector3)->void:
	if _mark==null:
		_mark=token("heart",Color("#EE3F5C"),at,.034,false,true)
	_mark.position=at+Vector3(0,0. if still else absf(sin(clock*5.))*.012,0)
	_mark.rotation.y=0. if still else sin(clock*2.5)*.6

## A flat ribbon along a line: a road, a river, a slope.
func strip(line:Array,wide:float,color:Color,y:float,closed:=true)->MeshInstance3D:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n:=line.size()
	var most:=n if closed else n-1
	for i in n:
		var a:Vector2=line[(i-1+n)%n] if closed or i>0 else line[0]
		var b:Vector2=line[(i+1)%n] if closed or i<n-1 else line[n-1]
		var side:=(b-a).orthogonal().normalized()*wide*.5
		for k in [-1.,1.]:
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3(line[i].x+side.x*k,0,line[i].y+side.y*k))
	for i in most:
		var j:=(i+1)%n
		for v in [i*2,i*2+1,j*2,i*2+1,j*2+1,j*2]:st.add_index(v)
	var out:=shape3(st.commit(),color,Vector3(0,y,0))
	out.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED
	out.layers=1
	return out

## Many small sweets in one go. rows: [where, size, colour]
func sprinkle(rows:Array)->void:
	var m:=MultiMesh.new()
	m.transform_format=MultiMesh.TRANSFORM_3D
	m.use_colors=true
	m.mesh=ball_mesh()
	m.mesh.radial_segments=16
	m.mesh.rings=8
	m.instance_count=rows.size()
	for i in rows.size():
		m.set_instance_transform(i,Transform3D(Basis.from_scale(rows[i][1]),rows[i][0]))
		m.set_instance_color(i,rows[i][2])
	var n:=MultiMeshInstance3D.new()
	n.multimesh=m
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.roughness=.45
	n.material_override=mat
	n.layers=1
	stage.add_child(n)

## First gets everything, the others a good part. For two players the time counts.
func placed(place:int,seconds:float)->void:
	gain(maxi(10,300-int(seconds*6.)) if duo else [100,70,40,20][mini(3,place)],Vector3(0,.22,0),["First!","Second!","Third!","Home!"][mini(3,place)])
	puff("confetti" if place==0 else "star",Vector3(0,.3,0),26)

# --- a dotted line that shows where it will go -------------------------------
func dots(line:Array)->void:
	while _dots.size()<14:
		var d:=shape3(ball_mesh(),Color("#fff6e8"),Vector3.ZERO,Vector3.ONE*.012,true)
		d.layers=1
		_dots.append(d)
	for i in 14:
		_dots[i].visible=i<line.size()
		if i<line.size():
			_dots[i].position=line[i]
			_dots[i].scale=Vector3.ONE*(.015-.0006*i)
			_dots[i].material_override.albedo_color=TEAM[who]
			_dots[i].material_override.emission=TEAM[who]
func arc(from:Vector3,v:Vector3,floor_:=0.,g:=G)->Array:
	var out:=[]
	var most:int=[14,9,5][hard]
	for i in most:
		var t:=.07*(i+1)
		var p:=from+v*t+Vector3(0,-.5*g*t*t,0)
		if p.y<floor_:break
		out.append(p)
	return out

## Leans something the way it moves, breathes when it stands.
func breathe(n:Node3D,i:int,much:=.04)->void:
	if still or not is_instance_valid(n):return
	squash(n,sin(clock*2.6+i*1.7)*much)
	n.rotation.z=sin(clock*1.3+i*2.1)*much*1.4

func meter()->float:return left_/limit if clocked() else -1.

## Under the Back button, clear of her face and of the game.
func corner()->Vector2:
	var back:=get_parent().get_node_or_null("Shutter") as Control if get_parent() else null
	if back==null:return Vector2(8,8)
	var r:=back.get_global_rect()
	return fit().affine_inverse()*(get_global_transform().affine_inverse()*Vector2(r.position.x,r.end.y))+Vector2(0,6)

func paint()->void:
	super()
	var at:=corner()
	var line:=""
	if duo:
		for i in 2:
			var r:=Rect2(at+Vector2(0,i*32),Vector2(118,28))
			box(r,TEAM[i] if i==who and not over else Color(PAPER,.94),14,TEAM[i],2)
			word("%s  %d"%[NAMES[i],score[i]],r.get_center(),14,Color.WHITE if i==who and not over else INK)
	else:
		line="%d / %d"%[score[0],ceili(goal)]
		box(Rect2(at,Vector2(118,28)),Color(PAPER,.94),14,PINK,2)
		bar(Rect2(at+Vector2(9,20),Vector2(100,4)),score[0]/goal,Color("#f6b73c"))
		word(line,at+Vector2(59,12),15)
	var small:="Level %d"%level if not duo and level>0 else "" # dreams have no levels
	if not clocked():small+=("   " if small else "")+note_
	if small.is_empty():return
	var wide:=FONT.get_string_size(small,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x+24.
	var low:=at+Vector2(0,66 if duo else 33)
	box(Rect2(low,Vector2(wide,20)),Color(PAPER,.86),10)
	word(small,low+Vector2(wide*.5,10),13)
