extends Node
## Melody's own day. When it is switched on and nobody has touched the screen
## for a while, she uses the room by herself, in a way that fits the hour.
const WAIT := 12.
# hour: what she likes then, by action kind or pose, and how much
const LIKES := {
	"day":{"move":3,"run":3,"tune":2,"slide":3,"water":4,"wash":2,"sit":2,"kick":2,"swing":3,"bounce":3,"ride":3,"shower":1},
	"sunset":{"sit":4,"kick":3,"sit_floor":3,"tune":4,"move":2,"swing":3,"hammock":3,"bath":4,"shower":3,"run":1},
	"night":{"lie":9,"hammock":4,"stars":6,"sit":2,"sit_floor":2,"bath":2}
}
const TALK := {"day":"Melody found something to do","sunset":"Melody is winding down","night":"Melody is getting sleepy"}

var play # playground
var acting:=false
var _quiet:=0.
var _left:=0.
var _last:=""

func _input(event:InputEvent)->void:
	if event is InputEventScreenTouch or event is InputEventMouseButton or event is InputEventKey:_wake()

func _wake()->void:
	_quiet=0.
	_left=0.
	acting=false

func _busy()->bool:
	var main:Node=play.main
	return not play.store.data.routine or main.editing or main.hud.play_sheet.visible or play.party.on() or not play.seeking.is_empty() or not main.room.steering.is_zero_approx()

func _process(dt:float)->void:
	if play==null:return
	if _busy():return _wake()
	_quiet+=dt
	if _quiet<WAIT:return
	_left-=dt
	if _left<=0.:step()

## What she could do now: [weight, words for the last-thing check, call, seconds].
func choices()->Array:
	var out:=[]
	var likes:Dictionary=LIKES[play.hour_name()]
	for row in play.rows():
		var plot:Dictionary=play.store_plot(row.id)
		if not plot.is_empty() and (plot.s==3 or play.store.thirsty(plot)):out.append([8,"garden "+row.id,play.tend.bind(row.id),6.])
		for a in play.actions(row):
			var kind:String=a[3] if a[2]=="pose" else a[2]
			if likes.has(kind):out.append([likes[kind],kind+" "+row.id,play.use.bind(row,a),24. if a[2]=="pose" else 9.])
	return out

func step()->void:
	var all:=choices().filter(func(c):return c[1]!=_last)
	if play.main.room.perched()!="":play.main.room.unperch()
	acting=true
	if all.is_empty():
		play.main.room.play_emote(["stretch","wave","twirl"].pick_random())
		_left=9.
		return
	var total:=0
	for c in all:total+=c[0]
	var n:=randi()%total
	for c in all:
		n-=c[0]
		if n>=0:continue
		if _last.is_empty():play.say(TALK[play.hour_name()])
		_last=c[1]
		_left=c[3]
		c[2].call()
		return
