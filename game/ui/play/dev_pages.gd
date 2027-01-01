extends RefCounted
## The secret menu: a password, then eight tabs of cheats.
const TABS := {"money":"Hearts","unlock":"Unlock","story":"Story","go":"Go to","world":"World","melody":"Melody","chaos":"Chaos","info":"Info"}
var s # the sheet
var d:Node3D # the cheats

func _init(sheet)->void:
	s=sheet
	d=s.play.dev

func show(tab:String)->void:
	if not d.open():return _password()
	if not TABS.has(tab):tab="money"
	s._fill("Dev menu","Anything goes. Make a save point first, in Info",s.column([
		s.line(TABS.keys().map(func(t):return s.btn(TABS[t],s._show_page.bind("dev:"+t),t==tab,74))),s.grid([_wide(call(tab))])]))

func _password()->void:
	var word:=LineEdit.new()
	word.secret=true
	word.placeholder_text="Password"
	word.max_length=40
	word.custom_minimum_size=Vector2(240,46)
	word.accessibility_name="Password"
	word.add_theme_font_override("font",s.FONT)
	word.add_theme_font_size_override("font_size",18)
	word.add_theme_color_override("font_color",s.INK)
	word.add_theme_color_override("font_placeholder_color",s.MUTED)
	word.add_theme_stylebox_override("normal",s._style(Color("#fffdf8"),s.THREAD,2,14,8))
	var go:=func():
		if d.unlock(word.text):
			s.ring("select")
			s._show_page("dev")
		else:
			word.clear()
			s.toast("Nope. That is not it")
	word.text_submitted.connect(func(_w):go.call())
	s._fill("A tiny locked door","Who goes there?",s.column([s.text("Say the secret word.",16),s.line([word,s.btn("Open",go,true,90)])],12))

# --- parts -----------------------------------------------------------------------
func _wide(c:Control)->Control:
	c.custom_minimum_size.x=560
	c.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	return c
func _again()->void:s._show_page(s.page)
func _do(words:String,go:Callable,said:="",wide:=120)->Button:
	return s.btn(words,func():
		go.call()
		if said!="":s.toast(said)
		if s.visible and s.page.begins_with("dev"):_again(),false,wide)
func _switch(words:String,on:bool,go:Callable)->Button:
	return s.btn(words+(": on" if on else ": off"),func():
		go.call(not on)
		_again(),on,150)
## One of many: [label, value] pairs, the one in use is filled in.
func _pick(rows:Array,now:Variant,go:Callable,wide:=72)->Control:
	return s.line(rows.map(func(r):return s.btn(r[0],func():
		go.call(r[1])
		_again(),(is_equal_approx(r[1],now) if r[1] is float else r[1]==now),wide)))
func _part(title:String,what:Control)->Control:return s.column([s.text(title,16,s.JAM),what],4)
func _all(parts:Array)->Control:return s.column(parts,12)
func _leave_to(go:Callable)->void:
	s.close()
	if go.call()==false:s.play.say("Not from here. Close editing or the house view first")

# --- tabs ------------------------------------------------------------------------
func money()->Control:
	var p:Node3D=s.play
	var data:Dictionary=d.data()
	return _all([
		_part("Hearts: %d to spend, %d earned"%[p.store.purse(),data.hearts],s.line([10,100,1000,10000].map(func(n):return _do("+%d"%n,d.hearts.bind(n),"",80))+[_do("Max",d.hearts.bind(d.TOP),"So many hearts",80),_do("None",d.hearts.bind(-d.TOP),"",80)])),
		_part("Tickets: %d"%data.tickets,s.line([10,100,1000].map(func(n):return _do("+%d"%n,d.tickets.bind(n),"",80))+[_do("Max",d.tickets.bind(d.TOP),"",80),_do("None",d.tickets.bind(-d.TOP),"",80)])),
		_part("Until you quit",s.line([_switch("Everything free",p.store.free,func(on):p.store.free=on),_switch("Always 3 stars",d.win,func(on):d.win=on)])),
		_part("Fill up",s.line([_do("99 of every dish",d.fill.bind("pantry"),"The pantry is bursting",150),_do("99 of every crop",d.fill.bind("basket"),"What a harvest",150),_do("Every fish",d.fill.bind("fish"),"The album is full"),_do("One of every craft",d.fill.bind("shelf"),"Look at that shelf",150)])),
		_part("Today",s.line([_do("Grant my wishes",d.grant_wishes,"Three wishes, done",150),_do("Ripen every plant",func():s.toast("%d plants shot up"%d.ripen()),"",150),_do("Start the day again",d.new_day,"Good morning, again",160)]))])

func unlock()->Control:
	var rows:=[s.line([s.btn("UNLOCK EVERYTHING",func():s.ask("Unlock every single thing? Info has a save point to go back to.","Unlock it all",func():
		d.give_all()
		d.fireworks()
		s.toast("Everything is yours")
		_again()),true,260)])]
	for id in d.UNLOCKS:
		var n:Array=d.have(id)
		var name_:Label=s.text("%s  %d / %d"%[d.UNLOCKS[id][0],n[0],n[1]],15)
		name_.custom_minimum_size.x=290
		rows.append(s.line([name_,_do("Unlock",d.give.bind(id),"Unlocked",90),s.btn("Reset",func():s.ask("Start again with: %s?"%d.UNLOCKS[id][0].to_lower(),"Reset",func():
			d.take(id)
			_again()),false,90)]))
	return _all(rows)

func story()->Control:
	var numbers:=range(d.Story.CHAPTERS.size()+1).map(func(i):return [str(i),i])
	var dreams:=[]
	for z in d.Story.DREAMS:dreams.append(s.btn(d.Story.DREAMS[z][0],s.open.bind("dreamplay:"+z),false,150))
	return _all([
		_part("Friends awake in the garden",_pick(numbers,d.data().story.woken,d.chapter,46)),
		_part("This chapter",s.line([_do("Finish both tasks",d.finish_tasks,"Ready to wake",160),s.btn("Go to the garden",_leave_to.bind(s.play.story.visit),true,160)])),
		_part("Play any dream",s.line(dreams))])

func go()->Control:
	var p:Node3D=s.play
	var spots:=func(list:Array,name_:Callable,trip:Callable)->Control:return s.line(list.map(func(id):return s.btn(name_.call(id),_leave_to.bind(trip.bind(id)),false,140)))
	return _all([
		_part("Islands",spots.call(d.Town.PLACES.keys(),func(id):return d.Town.PLACES[id].name,p.town.visit)),
		_part("Secret rooms",spots.call(d.Magic.ROOMS.keys(),func(id):return d.Magic.ROOMS[id].name,p.magic.visit)),
		_part("Any festival, today",spots.call(d.Fest.DAYS.keys(),func(id):return d.Fest.DAYS[id][0],func(id):return p.town.visit(d.Fest.DAYS[id][2],id))),
		_part("Any page",s.line(s.HUB.map(func(r):return s.btn(r[0],s.open.bind(r[1]),false,120))))])

func world()->Control:
	var p:Node3D=s.play
	var data:Dictionary=d.data()
	var named:=func(list:Array)->Array:return list.map(func(id):return [str(id).capitalize(),id])
	return _all([
		_part("Time of day",_pick(named.call(["clock","day","sunset","night"]),data.time,p.set_time,90)),
		_part("Weather",_pick(named.call(p.weather.KINDS.keys()),data.weather,p.weather.set_weather,90)),
		_part("Season",_pick(named.call(p.weather.SEASONS.keys()),data.season,p.weather.set_season,90)),
		_part("Game speed",_pick([["Quarter",.25],["Half",.5],["Normal",1.],["Double",2.],["x4",4.]],Engine.time_scale,func(v):Engine.time_scale=v,84)),
		_part("Spells",s.line([_switch("Long spells, 40 at once",d.play.magic.many>6,d.set_spells)]))])

func melody()->Control:
	var r:Node3D=d.room()
	var emotes:=[]
	for e in r.get_emote_options():emotes.append(s.btn(e.name,func():
		s.close()
		r.play_emote(e.id),false,120))
	return _all([
		_part("Size" if r._atelier else "Size (pick one of the 60 models first)",_pick([["Crumb",.25],["Tiny",.6],["Cozy",1.3],["Big",2.],["Huge",3.],["Giant",5.]],r.get_tall(),d.size)),
		_part("Walking speed",_pick([["Snail",.3],["Normal",1.],["Fast",2.],["Zoom",4.],["Rocket",8.]],r.zip,func(v):r.zip=v)),
		_part("Jump",_pick([["Normal",1.],["High",3.],["Moon",7.]],r.spring,func(v):r.spring=v)),
		_part("Body",s.line([_switch("Float",d.floating,d.set_float),_switch("Walk through things",r.ghost,func(on):r.ghost=on),_switch("Rainbow glow",d.glow,d.set_glow)])),
		_part("Any emote",s.line(emotes))])

func chaos()->Control:
	return _all([
		_part("Copies of Melody, dancing",_pick([["None",0],["1",1],["2",2],["4",4],["6",6]],d._twins.size(),d.twins)),
		_part("Pet parade",_pick([["None",0],["4",4],["8",8],["15",15],["All 30",30]],d._pets.size(),d.parade)),
		_part("It is raining",_pick([["Nothing",""]]+d.RAINS.keys().map(func(k):return [d.RAINS[k],k]),d.rain,func(k):d.rain=k,90)),
		_part("Right now",s.line([_do("Fireworks",d.fireworks),_do("Toy storm",func():_leave_to(func():
			if d.play.town.on():return false
			d.toy_rain()
			return true)),_do("Put toys away",d.clear_toys,"All tidy",140)])),
		s.line([s.btn("STOP IT ALL",func():
			d.calm_down()
			s.toast("Phew. Back to normal")
			_again(),true,200)])])

func info()->Control:
	var facts:Label=s.text("",15)
	var tell:=func():
		var at:Vector3=d.play.hero().global_position
		facts.text="%s\n%d MB graphics memory   %d MB game memory   %d nodes\n%s   Model %s\nMelody is at %.2f, %.2f, %.2f in %s\nSave file: %d KB"%[d.short(),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)/1048576,OS.get_static_memory_usage()/1048576,Performance.get_monitor(Performance.OBJECT_NODE_COUNT),OS.get_name(),d.room()._atelier.entry.name if d.room()._atelier else "QA22B",at.x,at.y,at.z,d.play.town.here if d.play.town.on() else "her room",JSON.stringify(d.data()).length()/1024]
	tell.call()
	var beat:=Timer.new()
	beat.wait_time=.5
	beat.autostart=true
	beat.timeout.connect(tell)
	facts.add_child(beat)
	return _all([facts,
		s.line([_switch("Speed meter on screen",d.metering(),d.meter)]),
		_part("Save point: one copy of hearts, unlocks, pets, story and toys",s.line([_do("Make a save point",func():s.toast("Saved. You can come back here" if d.make_point() else "Could not save. Is the phone full?"),"",170),s.btn("Go back to it",func():s.ask("Go back? Everything after the save point is lost.","Go back",func():
			s.toast("Back to the save point" if d.to_point() else "There is no save point yet")
			_again()),false,140)])),
		_part("Done for now",s.line([s.btn("Lock this menu",func():
			d.lock()
			s.toast("Locked. Shh")
			s._show_page("hub"),true,160)]))])
