extends "res://play/jobs.gd"
## The market stall: three neighbors, and only things made by hand on the table.
const Craft := preload("res://play/craft_data.gd")
const WANTS := {"wear":"something to wear","home":"something for my home","paper":"something of paper or wood"}
var goods:Array=[] # up to six things from her shelf
var sold:Array=[] # [thing, was it what they asked for]
var wish:=["","",""] # what about it, the answer, the words
var held:=-1
var out:Array=[]
var paper:Node3D
var picked:=-1
var tied:=0.
var bow:Array=[]

func start()->void:
	hint_y=275.
	open()
	_deal()

func open()->void:
	cloth("#c98a9c")
	put("tool_craftstall",Vector3(-.40,0,-.26),.24,18.,true)

static func about(m:Dictionary)->Dictionary:
	var id:String=m.k.get_slice("_",0)
	return {"craft":id,"group":Craft.CRAFTS[id][1],"colour":Craft.colour_name(m.c.get_slice(",",0))}

func deal()->void:
	held=-1
	picked=-1
	tied=0.
	bow=[]
	paper=put("tool_craftwrap",Vector3(.10,0,-.12),.30)
	out=[]
	for i in goods.size():
		var p:=put("toy_made_"+goods[i].k,Vector3(-.35+.14*i,0,.17+.05*(i%2)),.135)
		Craft.dress(p,Array(goods[i].c.split(",")))
		out.append(p)
	var m:Dictionary=goods.pick_random()
	var what:String=["colour","craft","group"][turn%3]
	var is_:String=about(m)[what]
	var words:String={"colour":"something "+is_,"craft":"one of your "+Craft.CRAFTS[about(m).craft][0].to_lower(),"group":WANTS.get(is_,"")}[what]
	wish=[what,is_,words]
	said=["Do you have %s?"%words,INF]
	card=[["toy_made_%s_0"%about(m).craft,false]] if what=="craft" else []
	hint="Drag %s onto the paper"%words

func fits(m:Dictionary)->bool:return about(m)[wish[0]]==wish[1]

func down(p:Vector3)->void:
	if picked>=0:return
	held=-1
	var best:=.13
	for i in out.size():
		var d:=Vector2(out[i].position.x-p.x,out[i].position.z-p.z).length()
		if d<best:
			best=d
			held=i
	if held>=0:ring_out("select",1.2)

func move(p:Vector3,by:Vector3)->void:
	if picked<0:
		if held>=0:out[held].position=Vector3(p.x,.06,p.z)
		return
	tied+=by.length()
	part=.5+minf(tied,.7)*.7
	while bow.size()<int(minf(tied,.7)/.1): # the ribbon goes round while you swipe
		var a:=TAU*bow.size()/7.
		bow.append(shape3(ball_mesh(),Color("#ee5f7c"),paper.position+Vector3(sin(a)*.10,.035,cos(a)*.08),Vector3(.07,.022,.05)))
		loose.append(bow[-1])
		ring_out("select",1.+bow.size()*.06)
	if tied>=.7:
		var m:Dictionary=goods[picked]
		var good:=fits(m)
		sold.append([m,good])
		goods.remove_at(picked)
		picked=-1
		served(1. if good else .6,paper.position+Vector3(0,.2,0))
		said=["Exactly what I dreamed of!" if good else "Not what I had in mind, but I love it",1.7]
		play.burst(paper.global_position+Vector3(0,.15,0),"confetti",16)

func up(p:Vector3)->void:
	if held<0 or picked>=0:return
	if Vector2(p.x-paper.position.x,p.z-paper.position.z).length()<.20:
		picked=held
		hop(out[held],paper.position+Vector3(0,.03,0),.08,.2)
		part=.5
		hint="Swipe round it to tie the bow"
		ring_out("place",1.1)
	else:hop(out[held],Vector3(-.35+.14*held,0,.17+.05*(held%2)),.08,.25)
	held=-1

func go(_dt:float)->void:
	if picked>=0 and not still:out[picked].rotation.y+=.02
