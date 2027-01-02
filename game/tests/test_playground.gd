extends SceneTree
## Every furniture action, recipe, crop, game, page and house, on the real scene.
const Things := preload("res://play/things.gd")
const Store := preload("res://play/play_store.gd")
const Games := preload("res://play/games.gd")
const Hands := preload("res://play/hands.gd")
const Houses := preload("res://play/houses.gd")
const House := preload("res://core/cottage.gd")
const Catalog := preload("res://scene/catalog.gd")
const Moves := preload("res://scene/atelier_moves.gd")
var checks:=0
var failed:=0
var main:Node
var play:Node
var sheet:Control

func _initialize()->void:run.call_deferred()

func check(ok:bool,what:String)->void:
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL ",what)

func frames(n:int)->void:
	for i in n:await process_frame

func run()->void:
	data()
	stores()
	boards()
	main=load("res://main.tscn").instantiate() if ResourceLoader.exists("res://main.tscn") else load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(main)
	await frames(6)
	play=main.play
	sheet=main.hud.play_sheet
	check(play!=null and sheet!=null,"playground starts")
	if play==null or sheet==null:return end()
	play.store.data.time="day"
	# "-- a", "-- b" and "-- c" each run a third, so they can run side by side.
	var part:String=(OS.get_cmdline_user_args()+PackedStringArray([""]))[0]
	if part in ["","a"]:
		await hands()
		await toys()
		await living()
	if part in ["","c"]:
		await weather()
		await party()
		await routine()
		tunes()
	if part in ["","f"]:
		town_data()
		await town()
	if part in ["","g"]:await shifts(0,10)
	if part in ["","h"]:await shifts(10,20)
	if part in ["","j"]:await fair_games(0,5)
	if part in ["","k"]:await fair_games(5,10)
	if part in ["","l"]:await fair_games(10,15)
	if part in ["","n"]:await fair_games(15,18)
	if part in ["","o"]:await fair_games(18,22)
	if part in ["","p"]:await fair_games(22,25)
	if part=="x":await fair_games(int(OS.get_cmdline_user_args()[1]),int(OS.get_cmdline_user_args()[1])+1)
	if part in ["","q"]:await handmade(0,10)
	if part in ["","r"]:await handmade(10,20)
	if part in ["","s"]:
		await workshop()
		await secret_pot()
		await market()
	if part in ["","t"]:
		magic_data()
		await secret_rooms()
	if part in ["","u"]:
		await spells()
		await tiny_doors()
		await magic_pages()
	if part in ["","v"]:
		story_data()
		await sleepy_garden()
		await story_pages()
	if part in ["","w"]:await dreams(0,10)
	if part in ["","y"]:await dreams(10,20)
	if part in ["","z"]:await dev_menu()
	if part in ["","A"]:await frames_test()
	if part in ["","B"]:
		brew_data()
		await brew_tables(["bar"])
		await brew_pages()
	if part in ["","C"]:await brew_tables(["cafe","potion"])
	if part in ["","D"]:
		await clinic()
		await waters()
		await naps()
	if part in ["","m"]:
		await fair_courses()
		await fair_pages()
	if part in ["","i"]:
		await errands()
		await festivals()
	if part in ["","e"]:
		await shop()
		await keepsakes()
		await outfit_book()
		await wheel_and_menu()
		backup()
	if part in ["","d"]:
		await zoo()
		await pet_life()
		await pet_pages()
	if part in ["","b"]:
		await pages()
		await lights()
		await furniture()
		await garden_and_food()
		await pictures()
		await writing()
		await doors()
		await houses()
	end()

func end()->void:
	print("PLAYGROUND_RESULT checks=%d failed=%d"%[checks,failed])
	quit(1 if failed else 0)

func data()->void:
	for def in Catalog.get_defs():
		var rows:=Things.uses(def)
		check(rows.size()>0 and rows.any(func(r):return r[2]!="toggle"),"%s does something"%def.id)
		for r in rows:
			if r[2]=="move":check(Moves.EMOTES.has(r[3][0]) or Moves.IDLES.has(r[3][0]) or r[3][0]=="wave","move %s"%r[3][0])
			if r[2]=="pose":check(Moves.SEATS.has("seat_"+r[3]),"pose %s"%r[3])
	check(Things.DISHES.size()>=30,"thirty dishes")
	check(Games.LIST.size()>=10,"ten games")
	for set_ in [["dish_",Things.DISHES],["fish_",Things.FISH],["crop_",Things.CROPS]]:
		for id in set_[1]:
			check(ResourceLoader.exists(Things.DIR+set_[0]+id+".scn") and ResourceLoader.exists(Things.DIR+set_[0]+id+".res"),"art "+id)
	for id in Things.DISHES:
		for s in Things.DISHES[id][3]:check(Hands.STEP_NAMES.has(s),"step "+s)
		for n in Things.DISHES[id][4]:check(n=="fish" or Things.CROPS.has(n),"ingredient "+n)
	for id in Houses.PLANS:
		var h:=Houses.plan(id)
		check(House.valid(h),"house "+id)

func stores()->void:
	var dir:="user://play_test_%d/"%Time.get_ticks_usec()
	var s:=Store.new(dir)
	check(s.pages.size()==Store.PAGES and s.data.hearts==0,"fresh store")
	s.data.hearts=12
	s.data.pantry={"pudding":2}
	s.data.sill[0]={"c":"carrot","s":1,"w":5}
	s.world("w1").served["0:a"]=["pudding"]
	s.world("w1").hung.append({"file":"a.png","room":0,"wall":"left","at":[1.,1.5],"item":""})
	s.pages[3].text="hello"
	s.pages[3].marks=[["pen","#ff0000",4.,1.,2.,3.,4.]]
	s.dirty=true
	s.pages_dirty=true
	check(s.save(),"saves")
	var t:=Store.new(dir)
	check(t.data.hearts==12 and t.data.pantry=={"pudding":2} and t.data.sill[0].c=="carrot" and t.world("w1").served["0:a"]==["pudding"] and t.world("w1").hung.size()==1,"reads back")
	check(t.pages[3].text=="hello" and t.pages[3].marks.size()==1,"pages read back")
	t.dirty=true
	t.save()
	var f:=FileAccess.open(dir+"play.json",FileAccess.WRITE)
	f.store_string("{broken")
	f.close()
	check(Store.new(dir).data.hearts==12,"backup used after damage")
	var odd:=Store._clean({"hearts":"x","pantry":[1],"sill":{"a":1},"worlds":{"w":{"hung":[{"file":"../x","at":[0,0]}],"plots":{"k":{"c":"nope"}}}},"best":{"a":INF}})
	check(odd.hearts==0 and odd.sill.size()==Store.SILL and odd.worlds.w.hung.is_empty() and odd.worlds.w.plots.is_empty(),"damaged values are dropped")
	var plot:={"c":"carrot","s":0,"w":100}
	check(Store.grow(plot.duplicate(),110).s==0 and Store.grow(plot.duplicate(),135).s==1 and Store.thirsty(Store.grow(plot.duplicate(),135)),"plants grow after a drink")
	for day in 40:
		t.data.day=day
		var w:=t.wishes()
		check(w.size()==3 and w[0]!=w[1] and w[1]!=w[2] and w[0]!=w[2],"three wishes on day %d"%day)

# A clumsy player taps and drags at random: nothing may break, all must end.
func boards()->void:
	var all:={}
	for id in Games.LIST:all[id]=Games.make(id)
	for id in all:
		var b=all[id]
		b.rng.seed=7
		var got:=[0]
		b.finished.connect(func(s,_p):got[0]=s)
		b.begin()
		var p:=Vector2(300,150)
		for i in 9000:
			if b.over:break
			if id=="slide":
				b.tiles=[0,1,2,3,4,5,6,8,7]
				b.press(b.at(8).get_center())
			elif id=="maze":
				_solve(b)
			elif id=="stars":b.press(b.dots()[b.step_]) if b.shine<=0. else null
			elif id=="swap":
				if b.busy<=0. and b.possible():
					var pair:Array=b.some_swap()
					b.swap(Vector2i(pair[0]%b.COLS,pair[0]/b.COLS),Vector2i(pair[1]%b.COLS,pair[1]/b.COLS))
			else:
				if i%7==0:
					b.press(Vector2(b.rng.randf_range(20,580),b.rng.randf_range(20,270)))
				if i%7==3:b.release(p)
			b.step(1./30.)
		check(b.over and got[0] in [1,2,3],"%s can be finished"%id)
		b.free()
	var swap:=Games.make("swap")
	swap.rng.seed=3
	swap.begin()
	check(swap.matched().is_empty() and swap.possible(),"candy board starts fair")
	swap.free()

# A finger on a point of the 3D table, sent through the camera like a real one.
func _finger(b,local:Vector3,kind:String)->void:
	var where:Vector2=b.get_global_transform_with_canvas().affine_inverse()*b.cam.unproject_position(b.stage.global_position+local)
	var e:InputEvent
	if kind=="move":
		e=InputEventMouseMotion.new()
		e.button_mask=MOUSE_BUTTON_MASK_LEFT
	else:
		e=InputEventMouseButton.new()
		e.button_index=MOUSE_BUTTON_LEFT
		e.pressed=kind=="down"
	e.position=where
	b._gui_input(e)

## Every hands-on job on the real scene, start to stars, and the room is as it was.
func hands()->void:
	var id:String=main.world_save.create_house("Hands",{"active":0,"rooms":[House.furnished("Kitchen",0,0)]})
	check(main._switch_world(id),"kitchen opens")
	await frames(4)
	main.hud.open_play("kitchen")
	var jobs:={}
	for k in Hands.STEP_NAMES:jobs[k]=Hands.step_for(k)
	for k in Hands.Clean.LOOKS:
		jobs["clean "+k]=Hands.Clean.new()
		jobs["clean "+k].kind=k
	jobs.pond=Hands.Pond.new()
	for row in play.rows():
		if Catalog.get_def(row.catalog).height<.4:continue
		jobs["scrub "+row.catalog]=Hands.Clean.new()
		jobs["scrub "+row.catalog].kind="shelf"
		jobs["scrub "+row.catalog].item=row.id
	for name_ in jobs:
		var b=jobs[name_]
		var shown:Array=play.rows().filter(func(r):return play.node_of(r.id).visible).map(func(r):return r.id)
		var got:=[0]
		var fish:=[]
		b.rng.seed=11
		b.needs=["carrot"]
		b.finished.connect(func(s,_p):got[0]=s)
		if name_=="pond":b.caught.connect(func(f):fish.append(f))
		sheet._stage(b,name_,Callable())
		await frames(1)
		check(b.cam!=null and b.cam.is_current(),name_+" has its own camera")
		check(main.placement.footprint.grow(.4).has_point(Vector2(b.cam.global_position.x-main.room.global_position.x,b.cam.global_position.z-main.room.global_position.z)),name_+" camera stays in the room")
		var middle:Vector2=b.cam.unproject_position(b.stage.global_position)
		check(Rect2(Vector2.ZERO,root.get_visible_rect().size).has_point(middle),name_+" is in the picture")
		var down:=false
		var turn:=0.
		for i in 7000:
			if b.over or fish.size()>=3:break
			if name_=="chop":
				var next:=range(b.CUTS).filter(func(c):return c not in b.open)
				if i%20==0:_finger(b,Vector3((next[0]-2)*.082,0,.05),"down")
				if i%20==10:_finger(b,Vector3((next[0]-2)*.082,0,.05),"up")
			elif name_=="mix":
				if not b.food.is_empty():
					if i%6==0:_finger(b,b.food[0].position*Vector3(1,0,1),"down")
					if i%6==2:_finger(b,Vector3(0,0,.05),"move")
					if i%6==4:_finger(b,Vector3(0,0,.05),"up")
				else:
					turn+=.3
					_finger(b,Vector3(cos(turn)*.12,0,.05+sin(turn)*.12),"move" if down else "down")
					down=true
			elif name_=="pour":
				if b.level>=b.line_-.02 and down:
					_finger(b,Vector3.ZERO,"up")
					down=false
				elif not down:
					_finger(b,Vector3.ZERO,"down")
					down=true
			elif name_=="heat":
				if b.heat>.70:
					_finger(b,Vector3.ZERO,"down")
					_finger(b,Vector3.ZERO,"up")
			elif name_=="roll":
				_finger(b,Vector3(sin(i*.2)*.28,0,.05),"move" if down else "down")
				down=true
			elif name_=="top":
				if i%12==0:
					_finger(b,b.spots[mini(b.laid,7)][0],"down")
					_finger(b,b.spots[mini(b.laid,7)][0],"up")
			elif name_=="pond":
				if b.state in ["idle","got","lost","bite"] and i%6==0:
					_finger(b,Vector3(.1,0,.1),"up")
					_finger(b,Vector3(.1,0,.1),"down")
				elif b.state=="reel":b.held=not b.tug and b.strain<.8
			elif b.sponge:
				var left:Array=b.dirt.filter(func(d):return d[2]>0.)
				if not left.is_empty():
					var near:Vector3=left[0][1]-b.stage.global_position+b.cam.global_basis.x*(.03 if i%2 else -.03)
					_finger(b,near,"move" if down else "down")
					down=true
			b.step(1./30.)
		if name_=="pond":check(fish.size()>=3 and fish.all(func(f):return Things.FISH.has(f)),"fish can be caught")
		else:check(b.over and got[0]>=2,"%s ends with stars (%d)"%[name_,got[0]])
		if b is Hands.Clean:check(b.dirt.size()>=5,"%s finds dirt on the shape (%d)"%[name_,b.dirt.size()])
		sheet._leave()
		await frames(2)
		check(play.rows().filter(func(r):return play.node_of(r.id).visible).map(func(r):return r.id)==shown,name_+" puts the furniture back")
		check(main.rig.is_current() and main.room.perched().is_empty(),name_+" gives the room back")
	sheet.close()

## The newer furniture: water runs, screens glow, sweets drop, slides are ridden.
func living()->void:
	var kinds:=Catalog.get_defs().filter(func(d):return play.works.More.SPOTS.has(d.get("kind","")))
	var seen:={}
	for def in kinds:
		if seen.has(def.kind):continue
		seen[def.kind]=true
		var room_:=House.furnished("Garden",0,0)
		var row:Dictionary=room_.layout[0].duplicate(true)
		row.merge({"id":"thing","catalog":def.id,"x":0.,"y":.045,"z":-1.3,"yaw":0.,"scale":1.,"variant":0,"support":"floor","group":"","state":false},true)
		room_.layout.assign([row])
		var id:String=main.world_save.create_house("Living "+def.kind,{"active":0,"rooms":[room_]})
		check(not id.is_empty() and main._switch_world(id),"open a room with %s (%s)"%[def.kind,main.world_save.last_status])
		await frames(3)
		if play.rows().is_empty():
			check(false,def.kind+" stands in the room")
			continue
		for a in play.actions(play.rows()[0]):
			if a[2]=="open":continue
			play.use(play.rows()[0],a)
			var arrive:Callable=main.room._arrive
			main.room._arrive=Callable()
			if arrive.is_valid():arrive.call()
			if a[2]=="pose":check(main.room.perched() in [a[3],"boing"],"%s %s"%[def.kind,a[0]])
			await create_timer(4.2 if a[2]=="slide" and str(a[3])!="3" else .5).timeout
			if a[2]=="slide":
				var at:Vector3=main.room.get_character().position
				check(at.is_finite() and at.length()<4.,"the slide ends in the room")
			main.room.unperch()
			play.toys.tidy()
		await create_timer(.4).timeout
		check(play.node_of("thing").scale.is_equal_approx(Vector3.ONE*play.node_of("thing").scale.x),def.kind+" keeps its shape")

## Toys: they fall, stay in the room, can be thrown and kicked, and are kept.
func toys()->void:
	var t:Node3D=play.toys
	for kind in Things.TOYS:
		if play.world().toys.size()<Things.TOYS_MAX:check(t.add(kind,play.hero().global_position+Vector3(0,1.3,.5)),"toy "+kind)
	while t.add("ball",play.hero().global_position+Vector3(0,1.5,0)):pass
	check(t.bodies.size()==Things.TOYS_MAX,"the toy box has a limit")
	for b in t.bodies:b.linear_velocity=Vector3(randf_range(-5,5),2,randf_range(-5,5))
	await create_timer(3.).timeout
	var foot:Rect2=main.placement.footprint.grow(.1)
	for b in t.bodies:
		var at:Vector3=b.global_position-main.room.global_position
		check(foot.has_point(Vector2(at.x,at.z)) and at.y>-.1 and at.y<3.,"%s stays in the room %s"%[b.get_meta("toy")[0],at])
	var one:RigidBody3D=t.bodies[0]
	main.remove_child(play)
	check(play.store.data.worlds[main.world_save.get_active_id()].toys.all(func(r):return Vector2(r[3],r[5]).length()>.02),"leaving keeps the toys where they are")
	main.add_child(play)
	# A real finger: down on the toy, across the glass, up again.
	t.held=null
	for b in t.bodies.slice(1):t.tidy(b)
	one.global_position=play.hero().global_position+Vector3(.45,.5,.45)
	one.linear_velocity=Vector3.ZERO
	await physics_frame
	var where:Vector2=main.rig.unproject_position(one.global_position)
	var e:=InputEventScreenTouch.new()
	e.position=where
	e.pressed=true
	root.push_input(e,true)
	check(t.held==one,"a finger picks up the toy")
	var rig_was:Transform3D=main.rig.global_transform
	for i in 8:
		var d:=InputEventScreenDrag.new()
		d.position=where+Vector2(i*6,-i*6)
		d.relative=Vector2(6,-6)
		root.push_input(d,true)
		await physics_frame
	check(main.rig.global_transform.is_equal_approx(rig_was),"the camera stays still while a toy is held")
	e=e.duplicate()
	e.pressed=false
	root.push_input(e,true)
	check(t.held==null and one.linear_velocity.length()<=5.3 and one.linear_velocity.length()>.2,"letting go throws it")
	while t.add("ball",play.hero().global_position+Vector3(0,1.5,0)):pass
	t.paint(one,"#F6CF6B")
	t.remember()
	check(play.world().toys[0][1]=="#F6CF6B","colour is kept")
	play.store.save()
	check(Store.new().world(main.world_save.get_active_id()).toys.size()==Things.TOYS_MAX,"toys survive a save")
	main.options.physics=false
	t.set_physics(false)
	check(t.bodies.all(func(b):return b.freeze),"physics off: toys rest")
	main.options.physics=true
	t.set_physics(true)
	check(t.bodies.all(func(b):return not b.freeze),"physics on: toys move")
	t.held=one
	t._goal=play.hero().global_position+Vector3(0,1.2,.6)
	await create_timer(.8).timeout
	check(one.global_position.distance_to(t._goal)<.35,"a held toy follows the finger")
	t._moved=50.
	t.drop()
	t.tidy()
	check(t.bodies.is_empty() and play.world().toys.is_empty(),"toys tidied")

func weather()->void:
	var w:Node3D=play.weather
	for month_like in w.ORDER:
		for day in 40:
			for part in 8:check(w.KINDS.has(w.pick(month_like,day,part,"day")) and w.pick(month_like,day,part,"day")!="fireflies","%s day %d has weather"%[month_like,day])
	for kind in ["Bedroom","Garden"]:
		check(_go("Garden" if kind=="Garden" else "Kitchen"),"a room opens for the weather")
		await frames(3)
		check(w.outdoors()==(kind=="Garden"),"%s knows whether it has a roof"%kind)
		for s in w.ORDER:
			w.set_season(s)
			for id in w.KINDS:
				w.set_weather(id)
				await frames(1)
				check(w.sky()==id and w.season()==s,"%s in %s in the %s"%[id,s,kind])
				check(main.graphics._environment.ambient_light_energy>.2,"still bright enough in "+id)
				var kinds:Array=play.decor.get_children().filter(func(n):return n.has_meta("nature")).map(func(n):return n.get_meta("nature"))
				if kind=="Garden":
					check(not kinds.is_empty(),"%s leaves something to play with"%s)
					if id=="rain":check("puddle" in kinds,"rain leaves puddles")
				else:check(kinds.is_empty(),"no puddles on the carpet")
	# every garden piece can be tapped
	w.set_weather("rain")
	for s in w.ORDER:
		w.set_season(s)
		await frames(1)
		for i in play.decor.get_child_count():
			var n:Node3D=play.decor.get_child(i)
			if not n.has_meta("nature"):continue
			var at:=n.global_position+Vector3(0,.10,0)
			play.store.data.counts.erase("season")
			var was:int=play.store.data.counts.get("season",0)
			var snow:bool=n.get_meta("nature")=="snow"
			check(play.tap(at+Vector3(0,3,0),Vector3.DOWN),"%s can be touched"%n.get_meta("nature"))
			await frames(2)
			if not snow:check(play.store.data.counts.get("season",0)>was,"%s counts"%n.get_meta("nature"))
			if snow:break
	# three taps: pile, body, bunny, pile again
	w.set_season("winter")
	await frames(1)
	for stage in 4:
		var pile:Node3D=null
		for n in play.decor.get_children():
			if n.get_meta("nature","")=="snow" and n.get_meta("spot")==0:pile=n
		check(pile!=null,"snow at step %d"%stage)
		if pile==null:break
		var before:int=w._built(0)
		w.touch(pile)
		await frames(2)
		check(w._built(0)==(before+1)%3,"the snow bunny grows from %d"%before)
	# rain does the watering outside, and only outside
	play.world().plots["%d:rain test"%play.room_index()]={"c":Things.CROPS.keys()[0],"s":0,"w":0}
	w.set_weather("clear")
	w.tick()
	check(play.world().plots["%d:rain test"%play.room_index()].w==0,"no rain, no water")
	w.set_weather("rain")
	w.tick()
	check(play.world().plots["%d:rain test"%play.room_index()].w>0,"rain waters the garden")
	play.world().plots.erase("%d:rain test"%play.room_index())
	# decorations can be put away; bad saves fall back
	w.set_garland(false)
	check(not play.decor.get_children().any(func(n):return n.has_meta("nature")),"season pieces can be switched off")
	w.set_garland(true)
	var bad:=Store._clean({"weather":"lava","season":7,"music":[],"friends":{"x":-3,"y":2},"worlds":{"w":{"snow":{"0:0":9}}}})
	check(bad.weather=="auto" and bad.season=="auto" and bad.music=="auto" and bad.friends=={"y":2} and bad.worlds.w.snow["0:0"]==2 and bad.garland and not bad.routine,"odd weather in a save is ignored")
	var kept:=Store._clean(JSON.parse_string(JSON.stringify(play.store.data)))
	check(kept.weather=="rain" and kept.season=="winter","weather is kept")
	w.set_weather("auto")
	w.set_season("auto")

func _go(kind:String)->bool:
	for again in 2:
		for i in main.cottage.get("rooms",[]).size():
			if main.cottage.rooms[i].kind==kind:return i==play.room_index() or main.go_to_room(i)
		main.move_into("greenhouse")
	return false

func party()->void:
	var p:Node3D=play.party
	var bag:Dictionary=play.store.data.pantry
	bag.clear()
	bag["cupcake"]=2
	bag["shortcake"]=1
	check(not p.start([],["cupcake"]) and not p.start(["atelier_05"],[]),"a party needs guests and treats")
	# somewhere with floor: an empty room always has it
	var layout:Array=play.rows()
	if p.find_spot()==Vector2.INF:
		main.placement.replace_layout([])
		await frames(2)
	check(p.find_spot()!=Vector2.INF,"there is room for the quilt")
	check(p.start(["atelier_05","atelier_21"],["cupcake","shortcake"]),"the party starts")
	check(bag.get("cupcake")==1 and not bag.has("shortcake"),"treats leave the pantry")
	for i in 900:
		if p._state!="load":break
		await process_frame
	check(p._state=="hello" and p.guests.size()==2,"both guests arrive")
	check(main.room.perched()=="sit_floor","Melody sits down")
	for i in 2:check(p.guests[i].find_children("*","MeshInstance3D",true,false).size()>5,"guest %d is a whole model"%i)
	var said:={}
	for i in 700:
		p._process(.1)
		if p._state=="tea":
			said[p._words.text]=true
			if p._turn%3==0:check(main.room.perched()=="tea","she sips on her turn")
		if not p.on():break
	check(not p.on() and p.guests.is_empty(),"the party ends by itself")
	check(said.size()>=4,"guests chat about different things")
	check(play.store.data.friends.get("atelier_05")==1 and play.store.data.friends.get("atelier_21")==1,"friends are remembered")
	check(play.store.data.counts.get("party",0)==1,"the party counts")
	check(main.room.perched().is_empty(),"she stands up again")
	await frames(2)
	check(p.get_child_count()==0 and main.hud.get_children().all(func(n):return not n is PanelContainer or n!=p._bubble),"nothing is left on the floor")
	# called off while loading and after: food comes back, nothing stays loaded
	for wait in [1,400]:
		bag.clear()
		bag["cupcake"]=1
		check(p.start(["atelier_33"],["cupcake"]),"another party")
		for i in wait:
			if p._state=="hello":break
			await process_frame
		p.stop()
		check(bag.get("cupcake")==1 and not p.on(),"a party called off gives the cake back")
		await frames(3)
		check(ResourceLoader.load_threaded_get_status(p.Atelier.path_for("atelier_33"))==ResourceLoader.THREAD_LOAD_INVALID_RESOURCE,"no guest is left half loaded")
	main.placement.replace_layout(layout)

func routine()->void:
	var r:Node=play.routine
	r._process(60.)
	check(not r.acting,"she waits to be told")
	play.set_routine(true)
	var hearts:int=play.store.data.hearts
	for hour in ["day","sunset","night"]:
		play.set_time(hour)
		r._wake()
		r._last=""
		r._process(5.)
		check(not r.acting,"not while someone is there")
		r._process(8.)
		check(r.acting,"she finds something to do at "+hour)
		for i in 12:
			r._left=0.
			r.step()
			await frames(2)
	check(play.store.data.hearts==hearts,"no hearts while nobody plays")
	var tap_:=InputEventScreenTouch.new()
	tap_.pressed=true
	r._input(tap_)
	check(not r.acting and r._quiet==0.,"a touch gives her back")
	play.set_routine(false)
	play.set_time("day")
	main.room.unperch()

func tunes()->void:
	var s:Node=main.sound
	for id in s.TUNES:
		var t:Dictionary=s.TUNES[id]
		var beats:=0.
		for n in t.tune:beats+=n[1]
		check(is_equal_approx(beats,t.chords.size()*t.bar),"%s fills its bars: %s of %s"%[id,beats,t.chords.size()*t.bar])
		var score:Array=s.score(id)
		check(score.all(func(n):return n[0]>=0. and n[0]<s.length(id) and absi(n[1])<=24),"%s stays on the comb"%id)
	check(s.Songs.MELODY.size()==10 and s.Songs.BAND.size()==15,"ten of hers, fifteen for the band")
	var seen:={}
	for id in s.Songs.all():
		var row:Array=s.Songs.row(id)
		var song:AudioStream=load("res://assets/audio/songs/%s.ogg"%id)
		check(song!=null and song.get_length()>80.,id+" is recorded")
		check(not seen.has(row[0]) and ResourceLoader.exists("res://assets/play/%s.res"%row[3]) and not row[2].is_empty(),id+" has its own name, picture and moment")
		seen[row[0]]=1
	for when in ["day","night","garden","rain","tea"]:check(s.Songs.all().filter(func(id):return when in s.Songs.row(id)[2]).size()>=3,"songs for "+when)
	play.set_music("mix")
	check(play.songs().size()==25,"the mix has them all")
	var first:String=play.tune()
	play.next_song()
	check(play.tune()!=first and play.tune() in s.Songs.all(),"next song")
	for id in s.Songs.all().slice(1):play.switch_song(id,false)
	check(play.tune()==s.Songs.all()[0],"only the one left on plays")
	play.switch_song(s.Songs.all()[0],false)
	check(play.tune() in s.TUNES,"all off goes back to the music box")
	var kept:Dictionary=Store._clean(play.store.data)
	check(kept.songs_off.size()==25 and kept.music=="mix" and Store._clean({"songs_off":["x",3]}).songs_off.is_empty(),"switches are kept")
	for id in s.Songs.all():play.switch_song(id,true)
	sheet.open("music")
	check(sheet._body.find_children("*","Button",true,false).filter(func(b):return b.accessibility_name.ends_with(", on")).size()==25,"a switch for every song")
	sheet.close()
	for id in ["auto","off"]+s.TUNES.keys()+s.Songs.all():
		play.set_music(id)
		check((play.tune()=="") == (id=="off") and (id in ["auto","off"] or play.tune()==id),"music box: "+id)
	play.set_music("auto")

func _solve(b)->void:
	var goal:=Vector2i(b.COLS-1,b.ROWS-1)
	var from:={Vector2i.ZERO:Vector2i(-1,-1)}
	var todo:=[Vector2i.ZERO]
	while not todo.is_empty():
		var c:Vector2i=todo.pop_front()
		for n in b.open[c]:
			if not from.has(n):
				from[n]=c
				todo.append(n)
	check(from.size()==b.COLS*b.ROWS,"maze reaches every cell")
	var way:=[goal]
	while way[0]!=Vector2i.ZERO:way.push_front(from[way[0]])
	for c in way:b.drag(b.mid(c),Vector2.ZERO)

func pages()->void:
	var list:=["hub","cook:drink","cook:bake","cook:meal","cook:sweet","recipe:hot_cocoa","recipe:sushi","pantry","garden","fish","album","chores","arcade","piano","notebook","paint","gallery","photo","time","weather","party","music","routine","mail","houses","wishes","kept"]
	for id in Games.LIST:list.append("game:"+id)
	for k in Hands.Clean.LOOKS:list.append("clean:"+k)
	for id in list:
		main.hud.open_play(id)
		await frames(2)
		check(sheet.visible and sheet.page==id and main.hud.is_menu_open(),"page "+id)
	check(Input.emulate_mouse_from_touch,"touch works inside the sheet")
	sheet.close()
	check(not sheet.visible and not Input.emulate_mouse_from_touch and main.hud._sheet.visible,"sheet closes cleanly")

func lights()->void:
	var env:Environment=main.graphics._environment
	var on:=env.ambient_light_energy
	play.flip_lights()
	check(not play.lit() and env.ambient_light_energy<on and not play._lamp.visible,"lights go out")
	play.flip_lights()
	check(play.lit() and is_equal_approx(env.ambient_light_energy,on),"lights come back")
	play.set_time("night")
	check(main.graphics._sun.light_energy<.2 or not main.options.lighting,"night is dark")
	main._apply_options(main.options,false)
	check(main.graphics._sun.light_energy<.2 or not main.options.lighting,"graphics settings keep the night")
	play.set_time("day")

func furniture()->void:
	for kind in ["Bedroom","Kitchen","Tea nook","Bathroom","Nursery","Hobby room","Porch","Garden"]:
		var h:={"active":0,"rooms":[House.furnished(kind,0,0)]}
		var id:String=main.world_save.create_house("Test "+kind,h)
		check(not id.is_empty() and main._switch_world(id),"open "+kind)
		await frames(3)
		for row in play.rows():
			for a in play.actions(row):
				if a[2] in ["pose","move","find","wish","water","toggle","run","wash","treat","gift","slide","tune","stars"]:
					play.use(row,a)
					# Skip the walk: arrive at once.
					var arrive:Callable=main.room._arrive
					main.room._arrive=Callable()
					if arrive.is_valid():arrive.call()
					if a[2]=="pose":
						play.store.data.hearts=0
						play.earn(10,"test") # a new level must not lift her off the seat
						check(main.room.perched() in [a[3],"boing"],"%s %s"%[row.catalog,a[0]])
						var y:float=main.room._perch.get("seat",0.)
						check(y>=-.01 and y<1.4,"%s seat height %.2f"%[row.catalog,y])
						main.room.unperch()
					elif a[2]=="move":check(not str(main.room.get_character_performance().emote).is_empty() or main.room._errand_left>0.,"%s %s moves"%[row.catalog,a[0]])
				elif a[2]=="open":
					play.use(row,a)
					check(sheet.visible or a[3]=="dress" and main.hud.is_menu_open(),"%s opens %s"%[row.catalog,a[3]])
					while main.hud.is_menu_open():
						sheet.close()
						main.hud.close_menu()
			await process_frame

func garden_and_food()->void:
	var plants:=(play.rows() as Array).filter(func(r):return Things.use_of(Catalog.get_def(r.catalog))=="plant")
	check(not plants.is_empty(),"garden has plants")
	if not plants.is_empty():
		var id:String=plants[0].id
		play.sow(id,"carrot")
		await frames(2)
		check(play.decor.get_children().any(func(c):return c.has_meta("plot")),"planter box appears")
		for s in 3:
			play.tend(id)
			check(play.store_plot(id).w>0,"watered")
			play.store_plot(id).w-=100
			play.store.grow(play.store_plot(id),play.now())
		var had:int=play.store.data.basket.get("carrot",0)
		play.tend(id)
		check(play.store.data.basket.get("carrot",0)==had+2 and play.store_plot(id).is_empty(),"carrots picked")
	check(play.lacking("orange_juice").is_empty() and not play.lacking("sushi").is_empty(),"recipes know what is missing")
	play.cooked("orange_juice",3)
	check(play.store.data.pantry.orange_juice==1 and play.store.data.basket.get("carrot",0)==1,"cooking uses a carrot")
	play.eat("orange_juice")
	check(not play.store.data.pantry.has("orange_juice") and is_instance_valid(play._held),"eating uses it up")
	play.store.add(play.store.data.pantry,"pudding",5)
	var any:Dictionary=play.rows()[0]
	for i in 5:play.serve("pudding",any.id)
	check(play.world().served[play.key(any.id)].size()==4 and play.store.data.pantry.pudding==1,"four dishes fit, the fifth is kept")
	await frames(2)
	play.take_dish(any.id,0)
	check(play.world().served[play.key(any.id)].size()==3,"dish taken")

func pictures()->void:
	main.hud.open_play("paint")
	await frames(2)
	var p:Node=sheet._body.get_child(0)
	var before:PackedByteArray=p.image.get_data()
	for b in p.BRUSHES:
		p._choose(b[0])
		if b[0]=="fill":p.fill(Vector2i(5,5))
		else:p.dab(Vector2(300,200))
	check(p.image.get_data()!=before and p.image.get_size()==p.SIZE,"brushes leave paint")
	p.saved=false
	sheet.close()
	check(play.store.gallery().size()==1,"unfinished painting is kept")
	var file:String=play.store.gallery()[0]
	check(play.hang(file) and play.world().hung.size()==1,"painting hangs")
	play.move_painting(0)
	for i in 40:play.hang(file)
	var full:int=play.world().hung.size()
	check(full<40 and full>1,"walls fill up politely (%d)"%full)
	play.store.drop_picture(file)
	play.refresh()
	check(play.world().hung.is_empty() and play.store.gallery().is_empty(),"thrown away everywhere")

func writing()->void:
	main.hud.open_play("notebook")
	await frames(2)
	var n:Node=sheet._body.get_child(0)
	n._now().marks=[["pen","#000000",4.,10.,100.,60.,100.,110.,100.,160.,100.]]
	n._rub(Vector2(85,100))
	check(n._now().marks.size()==2,"eraser cuts a line in two")
	n._writing.text="Dear diary"
	n._typed()
	n.turn(1)
	await create_timer(.6).timeout
	check(n.page==1 and n._writing.text.is_empty(),"next page is blank")
	n.turn(-1)
	await create_timer(.6).timeout
	check(n._writing.text=="Dear diary","words are still there")
	sheet.close()

func doors()->void:
	var id:String=main.world_save.create_world("Doors","cottage")
	check(main._switch_world(id),"cottage opens")
	await frames(3)
	for view in ["first","third"]:
		main._set_view(view)
		check(main.hud.stick.visible,"stick in "+view)
		var from:int=play.room_index()
		var went:=false
		for side in 4:
			if House.neighbor(main.cottage,from,side)<0:continue
			var out:=Vector2(House.SIDES[side])
			var foot:Rect2=main.placement.footprint
			main.room.get_character().position=Vector3(foot.get_center().x+out.x*(foot.size.x*.5-.4),0,foot.get_center().y+out.y*(foot.size.y*.5-.4))
			play._door_wait=0.
			went=play.walk_through(out)
			break
		check(went and play.room_index()!=from and main.rig.view_name==view,"walks through a door in "+view)
		await frames(3)
		var at:Vector3=main.room.get_character().position
		check(main.placement.footprint.has_point(Vector2(at.x,at.z)),"lands inside")
	main._set_view("dollhouse")

func houses()->void:
	for id in Houses.PLANS:
		var h:=Houses.plan(id)
		for i in h.rooms.size():check(main.placement.fits_doors(h.rooms[i].layout,House.thresholds(h,i)),"%s room %d keeps its doors clear"%[id,i])
		main.move_into(id)
		await frames(2)
		check(main.cottage.rooms.size()==h.rooms.size(),"moved into "+id)
		if id=="splash":
			for i in h.rooms.size():check(main.go_to_room(i),"splash room %d opens"%i)

# --- the pets ---------------------------------------------------------------
const Pet := preload("res://play/pet.gd")
const Zoo := preload("res://play/pets_data.gd")

func zoo()->void:
	check(Zoo.LIST.size()==30 and Zoo.TREATS.size()>=30 and Zoo.WEAR.size()>=40,"30 pets, treats and things to wear")
	var favs:={}
	for id in Zoo.LIST:
		var spec:Dictionary=Zoo.LIST[id]
		favs[spec.fav]=true
		check(Zoo.TREATS.has(spec.fav),id+" has a real favourite")
		var p:=Pet.new(id)
		root.add_child(p)
		p.set_process(false)
		for part_ in ["Body","Head","Eyes","Lids","Hat","Face","Neck","Back"]:check(p.joint(part_)!=null,"%s has %s"%[id,part_])
		# Every trick starts and ends in the same calm pose, and nothing flies off.
		for act in Zoo.TRICKS.keys()+[spec.move]:
			p.act(act,1.)
			var far:=0.
			for i in 150:
				p._process(.02)
				for j in p._joints.values():
					if not j.global_position.is_finite():far=INF
				far=maxf(far,p.joint("Head").global_position.length())
			check(far<1.2,"%s %s stays together (%.2f)"%[id,act,far])
			check(p.acting=="","%s %s ends"%[id,act])
		for i in 160:p._process(.02)
		check(absf(p.joint("Body").rotation.x)<.45 and p.joint("Body").position.y>-.02,id+" stands up again")
		for pace in [.5,1.4]:
			p.pace=pace
			for i in 40:p._process(.02)
		p.pace=0.
		var low:=0.
		for slot in Zoo.SLOTS:
			for kind in Zoo.WEAR:
				if Zoo.WEAR[kind][1]==slot and hash(id+kind)%5==0:
					p.wear({slot:kind},{kind:"#8CC56F"})
					low+=p._worn.size()
		check(low>0.,id+" can dress up")
		p.dye(["#ff0000","",""])
		check(p._coat.get_shader_parameter("fur")==Color("#ff0000"),id+" takes a new fur color")
		p.free()
	check(favs.size()==30,"thirty different favourites")
	var odd:Dictionary=Store._clean({"pet":"wolf","pets":{"wolf":{},"kitten":{"name":"   ","bond":-4,"dyes":["red!",7],"wear":{"hat":"nope","neck":5},"colours":{"x":1},"tricks":{"sit":99,"fly":3}},"puppy":9}})
	check(odd.pet=="" and odd.pets.size()==2 and odd.pets.kitten.name==Zoo.LIST.kitten.call and odd.pets.kitten.bond==0 and odd.pets.kitten.wear.is_empty() and odd.pets.kitten.tricks=={"sit":3},"odd pet data is cleaned")

func wait_for(what:Callable,seconds:float)->bool:
	var until:=Time.get_ticks_msec()+seconds*1000.
	while Time.get_ticks_msec()<until:
		if what.call():return true
		await process_frame
	return what.call()

func pet_life()->void:
	var pets:Node3D=play.pets
	check(pets.pet==null,"no pet at first")
	pets.call_pet()
	pets.wash()
	pets.use("bed",{})
	pets.adopt("puppy")
	check(pets.pet!=null and pets.mine().name==Zoo.LIST.puppy.call,"a puppy moves in")
	await frames(3)
	var foot:Rect2=main.placement.footprint
	check(foot.has_point(Vector2(pets.pet.position.x,pets.pet.position.z)),"it stands in the room")
	pets.feed(Zoo.LIST.puppy.fav)
	check(await wait_for(func():return pets.mine().fav,14.),"runs over, eats and finds its favourite")
	pets._want_in=999.
	var bond:int=pets.mine().bond
	# Tricks: two clumsy tries, then learned for good.
	for i in 3:
		pets.trick("spin")
		await create_timer(.15).timeout
	check(pets.mine().tricks.spin==3 and pets.mine().bond>bond,"three tries teach a trick")
	pets.trick(Zoo.LIST.puppy.move)
	check(pets.pet.acting==Zoo.LIST.puppy.move,"its own move needs no lesson")
	# Bath: soap, rinse, shake, all with a finger.
	pets.wash()
	await create_timer(.7).timeout
	var cam:Camera3D=main.rig
	var spot:=func()->Vector2:return cam.unproject_position(pets.pet.global_position+Vector3(0,pets.pet.height()*.5*pets.size_(),0))
	check(pets.grab(cam,spot.call(),0),"a finger lands on it in the tub")
	for i in 30:pets.drag(cam,spot.call(),Vector2(45,0))
	check(pets.step=="rinse","soap, then rinse")
	for i in 30:pets.drag(cam,spot.call(),Vector2(45,0))
	check(pets.step=="shake","then it shakes")
	pets.drop()
	check(await wait_for(func():return pets.job=="",4.) and play.store.data.counts.get("pet_wash",0)==1,"bath is done")
	pets.brush()
	pets.grab(cam,spot.call(),0)
	for i in 40:pets.drag(cam,spot.call(),Vector2(45,0))
	pets.drop()
	check(pets.job=="" and play.store.data.counts.get("pet_brush",0)==1,"brushing is done")
	pets.wash()
	pets.call_pet()
	check(pets.job=="" and pets._tools.is_empty(),"a call ends the bath")
	# Stroking and a tap.
	var got:=[0]
	pets.tapped.connect(func():got[0]+=1)
	pets._clear()
	pets._air=[]
	pets.pet.position.y=0.
	pets._state="stay"
	if pets.grab(cam,spot.call(),0):
		pets.drop()
		check(got[0]==1 and main.hud.play_pad._card.visible,"a tap opens its card")
		pets.grab(cam,spot.call(),0)
		for i in 12:pets.drag(cam,spot.call(),Vector2(30,0))
		pets.drop()
		check(play.store.data.counts.get("pet_stroke",0)>0 and got[0]==1,"stroking makes it happy")
	else:check(false,"a finger can reach it")
	# Fetch.
	var her:Node3D=play.hero()
	play.toys.tidy()
	play.toys.add("ball",her.global_position+Vector3(0,.6,.4),Vector3(.4,.5,.6))
	pets.fetch(play.toys.bodies[0])
	check(pets._state=="fetch","it runs after a ball")
	check(await wait_for(func():return play.store.data.counts.get("pet_fetch",0)==1 or pets._state=="stay",22.),"fetch ends")
	check(play.store.data.counts.get("pet_fetch",0)==1,"and it brings the ball back")
	check(is_instance_valid(play.toys.bodies[0]) and not play.toys.bodies[0].freeze,"the ball is free again")
	# Thought bubbles come and go, and cost nothing when missed.
	for kind in pets.WANTS:
		pets._show_want(kind)
		await frames(1)
	bond=pets.mine().bond
	pets._hide_want()
	check(pets.want=="" and pets.mine().bond==bond,"a missed wish costs nothing")
	# Furniture for pets, and a nap anywhere.
	for kind in ["petbasket","pethouse","pettree","pettunnel","petbowls","petbath"]:
		var n:=0
		for def in Catalog.get_defs():
			if def.get("kind","")==kind:
				n+=1
				check(not Things.uses(def).is_empty(),def.name+" can be used")
		check(n==4,"four shapes of "+kind)
	pets.settle()
	check(await wait_for(func():return pets.pet.rest=="sleep",16.),"it finds a place to nap")
	pets.call_pet()
	check(await wait_for(func():return pets.pet.position.y<.01 and pets.pet.rest!="sleep",6.),"and wakes when called")
	# A new room, a rename, a save.
	var from:int=play.room_index()
	pets.mine().name="Biscuit"
	play.store.dirty=true
	if main.cottage.get("rooms",[]).size()>1:main.go_to_room((from+1)%main.cottage.rooms.size())
	await frames(3)
	check(pets.pet.position.distance_to(play.hero().position)<3.,"it comes along through doors")
	var copy:Dictionary=Store._clean(JSON.parse_string(JSON.stringify(play.store.data)))
	check(copy.pet=="puppy" and copy.pets.puppy.name=="Biscuit" and copy.pets.puppy.tricks.spin==3 and copy.pets.puppy.fav,"it is remembered")
	pets.adopt("ghost")
	await frames(2)
	for id in ["dragon","slime","cloud_bunny","squirrel","unicorn","moon_cat"]:
		pets.adopt(id)
		await frames(2)
		pets.special()
		await create_timer(.5).timeout
	check(play.store.data.pets.size()==8,"every friend waits at home")
	pets.send_home()
	await frames(2)
	check(pets.pet==null and pets.get_child_count()<8,"home to rest")

func pet_pages()->void:
	for kind in ["Fluffy","Farm and water","Magic"]:
		sheet.open("pets:"+kind)
		await frames(2)
	play.pets.adopt("fox")
	for page in ["pet","pet_food","pet_wear:hat","pet_wear:face","pet_wear:neck","pet_wear:back","pet_colour","pet_tricks"]:
		sheet.open(page)
		await frames(2)
		check(sheet.visible and not sheet.find_children("*","Button",true,false).is_empty(),page+" opens")
		for b in sheet.find_children("*","Button",true,false):
			if b.accessibility_name.is_empty() and b.text.is_empty():check(false,page+" has a nameless button")
	sheet.close()

# --- v16 part 2: shop, outfit book, quick wheel, menu, backup ----------------
const Shop := preload("res://play/shop_data.gd")
const Backup := preload("res://play/backup.gd")
const Atelier := preload("res://scene/atelier_actor.gd")

func shop()->void:
	var all:=Shop.all()
	check(all.size()==150,"150 things in the shop, %d"%all.size())
	for id in all:
		var it:Dictionary=all[id]
		check(ResourceLoader.exists("res://assets/play/"+it.art+".res"),"shop picture "+it.art)
		check(it.price>0 and not it.name.is_empty(),"shop row "+id)
		if it.group in ["keep","trail"]:check(ResourceLoader.exists("res://assets/play/"+it.art+".scn"),"shop piece "+it.art)
	var store:=Store.new("user://test_shop/")
	store.data=Store._clean({"hearts":100000})
	var total:=0
	var levels:=store.level()
	var first:Array=store.stock(5).duplicate()
	check(first.size()==10 and store.stock(5)==first,"the day's stock stays the day long")
	var next:Array=store.stock(6)
	check(next.size()==10 and next.all(func(id):return id not in first),"a new day brings new things")
	check(store.buy(next[0]) and not store.buy(next[0]),"a thing is bought once")
	for i in 149:
		var got:=store.surprise()
		check(not got.is_empty(),"a box is never empty")
		total+=1
	check(store.data.owned.size()==150 and store.missing().is_empty(),"149 boxes and no repeat")
	check(store.surprise()=="" and store.data.spent==149*Shop.BOX+all[next[0]].price,"nothing left costs nothing")
	check(store.level()==levels,"spending never takes a level")
	check(store.stock(7).is_empty(),"an empty shop is calm")
	var again:=Store._clean(JSON.parse_string(JSON.stringify(store.data)))
	check(again.owned.size()==150 and again.spent==store.data.spent,"the shop is saved")
	store.data=Store._clean({"hearts":5,"spent":99,"owned":["nope","keep:globe_cat","keep:globe_cat",7],"trail":"star","last":{"dish":3},"used":[]})
	check(store.purse()==0 and store.data.owned==["keep:globe_cat"] and store.data.trail=="","bad shop data is dropped")
	check(not store.buy("keep:tune_pony") and store.surprise()=="" and store.data.spent==5,"no hearts, no sale")
	check(not store.has_wear("shared_hat","carousel") and store.has_wear("shared_hat","moon"),"only dream sets need the shop")
	check(Shop.wear_id("hold_left","carousel")=="wear:carousel:held","either paw is one thing")
	# Every page and item draws, bought or not.
	var d:Dictionary=play.store.data
	d.hearts=9000
	d.spent=0
	for tab in ["today","keep","pet","trail","wear"]:
		sheet.open("shop:"+tab)
		await frames(1)
		check(sheet._body.get_child_count()==1,"shop page "+tab)
	if play.pets.pet==null:play.pets.adopt("fox")
	for mine in [false,true]:
		for id in all.keys().filter(func(k):return not mine or hash(k)%4==0):
			if mine and id not in d.owned:d.owned.append(id)
			sheet.open("item:"+id.replace(":","/"))
			await frames(1)
			check(sheet._title.text==all[id].name,"shop item "+id)
	d.owned=[]
	d.spent=0
	sheet._back=[]
	sheet.open("box")
	await frames(1)
	var view=sheet._body.find_children("*","SubViewportContainer",true,false)[0]
	for i in 3:view.tap()
	await frames(2)
	check(d.owned.size()==1 and d.spent==Shop.BOX,"three taps open the box")
	view.tap()
	check(d.owned.size()==1,"an open box stays open")
	d.spent=d.hearts
	sheet._show_page("box")
	await frames(1)
	view=sheet._body.find_children("*","SubViewportContainer",true,false)[0]
	for i in 3:view.tap()
	await frames(2)
	check(d.owned.size()==1,"no hearts, no box")
	d.spent=0
	sheet.close()

func keepsakes()->void:
	play.toys.tidy()
	var ids:=Things.TOYS.keys().filter(func(id):return "_" in id)
	check(ids.size()==243,"143 keepsakes and 100 handmade things")
	for id in ids:
		if play.toys.bodies.size()>12:play.toys.tidy()
		check(play.toys.add(id,Vector3(0,.6,.6)),"keepsake "+id)
		var b:RigidBody3D=play.toys.bodies[-1]
		var kind:String=id.get_slice("_",0)
		var look:Node3D=b.get_meta("look")
		if kind=="tune":check(look.find_child("Spin",true,false)!=null and play.keeps.SONGS.has(id.get_slice("_",1)),"song "+id)
		if kind=="pop":check(play.keeps.PARTY.has(id.get_slice("_",1)),"party "+id)
		play.keeps.tap(b)
		play.keeps._process(.1)
		if kind=="lamp" or id.begins_with("made_candle") or id.begins_with("made_lantern"):
			check(b.has_meta("lit"),"lamp on "+id)
			play.keeps.tap(b)
			check(not b.has_meta("lit"),"lamp off "+id)
		else:
			check(play.keeps.acts.has(b),"acts "+id)
			for i in 90:play.keeps._process(.1)
			check(not play.keeps.acts.has(b) and look.scale==Vector3.ONE,"rests again "+id)
	play.toys.tidy() # handmade things go to the shelf, not away
	play.toys.away.clear()
	for id in ids.filter(func(k):return k.begins_with("lamp")).slice(0,6):
		if play.toys.add(id,Vector3(0,.6,.6)):play.keeps.tap(play.toys.bodies[-1])
	check(play.toys.bodies.filter(func(o):return o.has_node("Lamp")).size()<=play.keeps.LAMPS,"few real lamps")
	var n:int=play.toys.bodies.size()
	play.toys.tidy()
	play.toys.bring_back()
	await frames(2)
	check(play.toys.bodies.size()==n and play.toys.away.is_empty(),"toys come back")
	play.toys.tidy()
	var Trail:=preload("res://play/trail.gd")
	for id in Shop.TRAILS:
		var t:=Trail.new(id,false)
		root.add_child(t)
		for i in 60:t.step(.05,Vector3(i*.04,0,0),1.)
		check(t._bits.any(func(b):return b[0].visible),"trail shows "+id)
		for i in 60:t.step(.05,Vector3(2.4,0,0),1.)
		check(t._bits.all(func(b):return not b[0].visible),"trail ends "+id)
		t.free()
	play.pets.set_trail("star")
	play.pets.send_home()
	check(play.pets.trail==null,"the trail goes home too")
	play.pets.bring("fox")
	check(play.pets.trail!=null,"and comes back")
	play.pets.set_trail("")

func outfit_book()->void:
	var book=play.outfits
	book.looks.clear()
	var a:String=Atelier.INDEX.data[2].id
	var b:String=Atelier.INDEX.data[5].id
	check(book.wear({"design":{"model":a,"shared":{"shared_hat":"moon"}},"dress":{}}),"wears a look")
	for i in 400:
		if main.room.get_atelier() and main.room.get_atelier().entry.id==a:break
		await process_frame
	check(book.now().design.get("shared",{}).get("shared_hat")=="moon","the hat came along")
	check(book.add(Image.create(4,4,false,Image.FORMAT_RGBA8))==0 and book.picture(0)!=null,"a look with a photo")
	check(book.wear({"design":{"model":b},"dress":{}}),"another model")
	for i in 400:
		if main.room.get_atelier().entry.id==b:break
		await process_frame
	check(book.now().design=={"model":b},"plain look")
	check(book.wear(book.looks[0]),"one tap back")
	for i in 400:
		if main.room.get_atelier().entry.id==a:break
		await process_frame
	check(book.now().design==book.looks[0].design,"the whole look is back")
	for i in 40:
		check(book.surprise(),"surprise outfit")
		var shared:Dictionary=book.now().design.get("shared",{})
		check(shared.size()>=3,"a surprise is a real outfit")
		for spot in shared:check(play.store.has_wear(spot,shared[spot]),"surprise uses what she owns")
	check(book.wear(book.before),"last outfit back")
	check(not book.wear({"design":{"model":"nobody"},"dress":{}}) and not book.wear({}),"a broken look is refused")
	while book.looks.size()<100:book.looks.append(book.looks[0].duplicate(true))
	check(book.add(null)==-1,"100 looks and no more")
	check(book.save(),"book saved")
	var other=book.get_script().new(play)
	check(other.looks.size()==100,"book opens again")
	for page in ["outfits","outfits:edit","outfit:0","outfit:99","outfit:500"]:
		sheet.open(page)
		await frames(1)
		check(sheet._body.get_child_count()==1,"page "+page)
	sheet.close()
	book.remove(0)
	check(book.looks.size()==99,"a look can go")
	book.looks.clear()
	book.save()
	# The wardrobe only offers dream pieces she owns.
	play.store.data.owned=[]
	var asks:=func()->bool:return main.room.get_atelier().get_options().any(func(r):return r.slot=="shared_hat" and r.choices.any(func(c):return c.id=="carousel"))
	check(asks.call(),"the piece exists")
	check(not play.store.has_wear("shared_hat","carousel"),"and is not hers yet")
	# The old ten looks are kept with their own wardrobe.
	main._character_model_requested("original")
	await frames(3)
	check(book.wear({"design":main.room.get_character_design(),"dress":{"choices":{"hat":"berry_beret"}}}) and main.wardrobe.get_state().get("choices",{}).get("hat")=="berry_beret","an old look with a hat")
	for i in 10:check(book.surprise(),"surprise for the old looks")
	book.wear({"design":{"model":a},"dress":{}})
	for i in 400:
		if main.room.get_atelier():break
		await process_frame

func wheel_and_menu()->void:
	var pad=main.hud.play_pad
	var wheel=pad.wheel
	play.store.data.pantry={"shortcake":2}
	play.store.data.last={}
	for tab in ["emotes","snacks","looks","pet"]:
		wheel.tab=tab
		wheel.page=0
		wheel.open(Vector2(300,200))
		await frames(2)
		check(wheel.visible and wheel.options().size()>=1 and main.hud.is_menu_open(),"wheel "+tab)
		for o in wheel.options():check(o[1] is Texture2D or tab=="looks","wheel picture %s %s"%[tab,o[0]])
		check(wheel._petals.size()>=wheel.TABS.size()+1,"petals "+tab)
	wheel.tab="emotes"
	check(wheel.options().size()==24,"24 moves on the wheel, %d"%wheel.options().size())
	check(main.hud.close_menu() and not wheel.visible,"back closes the wheel")
	# Holding a finger on her opens it, a quick tap does not.
	main._set_view("dollhouse")
	await frames(3)
	var at:Vector2=main.rig.unproject_position(main.room.get_character().global_position+Vector3(0,.7*main.room.get_tall(),0))
	check(main._over_her(at) and not main._over_her(at+Vector2(4000,0)),"finds her under the finger")
	main.touches={0:at}
	main.gesture_cancelled=false
	main._press(at)
	main._holding(.2)
	check(not wheel.visible,"not yet")
	main._holding(.3)
	check(wheel.visible and main.touches.is_empty(),"held long enough")
	wheel.close()
	main.touches={0:at}
	main._press(at)
	main.gesture_cancelled=true
	main._holding(.6)
	check(not wheel.visible,"a drag is not a hold")
	main.touches={}
	# The menu.
	for page in ["hub:you","hub:make","hub:play","hub:melody","hub:home","rooms","ease","backup","pet_trail"]:
		sheet.open(page)
		await frames(1)
		check(sheet._body.get_child_count()==1,"page "+page)
	for g in ["make","play","melody","home"]:check(sheet.HUB.any(func(r):return r[3]==g),"group "+g)
	for r in sheet.HUB:
		check(r.size()==4 and sheet._hubs.GROUPS.has(r[3]),"menu row "+r[0])
		check(sheet.art(r[2])!=null,"menu picture "+r[0])
	play.store.data.used={"piano":50}
	var hubs=sheet._hubs
	check(hubs.search("shortcake").any(func(f):return f[1]=="recipe:shortcake"),"finds a recipe")
	check(hubs.search("fox").any(func(f):return f[1].begins_with("pets")),"finds a pet")
	check(hubs.search("zzzz").is_empty() and hubs.search("music box").size()>0,"search")
	for word in ["a","e","shop","game"]:
		for f in hubs.search(word):check(sheet.art(f[2])!=null,"search picture "+f[0])
	play.store.data.sill[0]={"c":Things.CROPS.keys()[0],"s":0,"w":0}
	play.store.data.sill[1]={"c":Things.CROPS.keys()[1],"s":3,"w":0}
	var some:Array=hubs.ideas()
	# On a festival day the festival comes first.
	var first:=1 if preload("res://play/festival_data.gd").today()!="" else 0
	check(some.size()>=3+first and "ready" in some[first][0] and "thirsty" in some[first+1][0],"ideas start with the garden")
	check(play.care(false)>=1 and play.plants(false).is_empty(),"waters all")
	check(play.care(true)>=1 and play.plants(true).is_empty(),"picks all")
	check(play.replant()>=1 and play.replant()==0,"plants again")
	for w in Things.WISHES:
		hubs.wish(w[0])
		await frames(1)
	sheet.close()
	check(hubs.write_copy("user://copy.zip") and FileAccess.file_exists("user://copy.zip"),"the menu writes a copy")
	check(play.store.data.backup_day==play._today(),"and remembers the day")
	hubs.read_copy("user://copy.zip")
	check(not Backup.pending().is_empty() and not FileAccess.file_exists("user://restore/ready"),"the menu previews without replacing the current save")
	Backup.wipe("user://restore/")
	hubs.read_copy("user://nothing.zip")
	check(not FileAccess.file_exists("user://restore/ready"),"a missing file is refused")
	DirAccess.remove_absolute("user://copy.zip")
	for left in [false,true]:
		for large in [false,true]:
			play.store.data.left=left
			play.store.data.large=large
			main._set_view("third")
			main.hud._layout()
			await frames(2)
			var area:=Rect2(Vector2.ZERO,pad.size)
			var seen:=[]
			for k in pad._keys:
				var b:Control=pad._keys[k]
				if not b.visible:continue
				var r:=Rect2(b.position,b.size)
				check(area.grow(1).encloses(r),"button on screen %s %s %s"%[k,left,large])
				check(not r.grow(-6).intersects(Rect2(main.hud.stick.position,main.hud.stick.size)),"button clear of the stick %s %s %s"%[k,left,large])
				for o in seen:check(r.get_center().distance_to(o.get_center())>(r.size.x+o.size.x)*.5-7.,"buttons apart %s %s %s"%[k,left,large])
				seen.append(r)
	play.store.data.left=false
	play.store.data.large=false
	main._set_view("dollhouse")

func backup()->void:
	var base:="user://test_backup/"
	Backup.wipe(base)
	var old:=preload("res://core/world_save.gd").new(base+"worlds",base+"none.json")
	var old_id:=old.get_active_id()
	var local:=Store.new(base+"play/")
	local.data.hearts=7
	local.dirty=true
	check(local.save(),"writes the genuine old play record")
	var art:=Image.create(24,24,false,Image.FORMAT_RGB8)
	art.fill(Color("#ffc0d9"))
	check(art.save_png(base+"play/gallery/a.png")==OK,"writes a real picture")
	var bytes:=Backup.pack(base)
	check(bytes.size()>100,"packs a copy")
	local.data.hearts=1
	local.dirty=true
	local.save()
	var more:=old.create_world("Only in the current game")
	check(Backup.stage(bytes,base)=="","reads its own copy")
	check(not FileAccess.file_exists(base+"restore/ready"),"preview is not a confirmed restore")
	check(Store.new(base+"play/").data.hearts==1,"nothing changes before the swap")
	check(Backup.approve(Backup.pending(base),base),"explicitly choose this copy")
	check(Backup.finish(base),"swaps the copy in")
	check(Store.new(base+"play/").data.hearts==7 and Image.load_from_file(base+"play/gallery/a.png")!=null,"everything is back")
	check(not FileAccess.file_exists(old._base(more)) and FileAccess.file_exists(base+"before_restore/worlds/"+more+".json"),"the old rooms wait beside it")
	check(preload("res://core/world_save.gd").new(base+"worlds",base+"none.json").get_active_id()==old_id,"active room returns")
	check(not Backup.finish(base),"only once")
	check(Backup.stage("hello".to_utf8_buffer(),base)!="" and Backup.stage(PackedByteArray(),base)!="","other files are refused")
	for bad in [{"../evil.json":"{}"},{"play/../../evil.json":"{}"},{"other/x.json":"{}"},{"play/play.json":"{broken"}]:
		var zip:=ZIPPacker.new()
		zip.open(base+"bad.zip")
		zip.start_file("melody.json")
		zip.write_file("{\"kind\":\"melody-backup\",\"version\":1}".to_utf8_buffer())
		zip.close_file()
		for name in bad:
			zip.start_file(name)
			zip.write_file(bad[name].to_utf8_buffer())
			zip.close_file()
		zip.close()
		check(Backup.stage(FileAccess.get_file_as_bytes(base+"bad.zip"),base)!="","refuses "+str(bad.keys()))
		check(not Backup.finish(base),"and changes nothing")
	check(not FileAccess.file_exists("user://evil.json") and Store.new(base+"play/").data.hearts==7,"the good rooms are safe")
	Backup.wipe(base)
	check(not DirAccess.dir_exists_absolute(base),"cleans up")

# --- the little town ---------------------------------------------------------
## One step of a good worker's finger. Returns what to do now: [] or [[kind,place],...].
func _worker(p:String,b)->Array:
	var at:=func(v:Vector3)->Vector3:return Vector3(v.x,b.plane,v.z)
	var drag:=func(from:Vector3,to:Vector3)->Array:return [["down",at.call(from)],["move",at.call(from.lerp(to,.5))],["move",at.call(to)],["up",at.call(to)]]
	match p:
		"cafe":
			if b.step_==2:return [["down",at.call(b.tops.filter(func(t):return t.kind==b.order[3])[0].node.position)]]
			if b.step_<2 and b.held<0:return [["down",at.call(b.jugs.filter(func(j):return j.kind==b.order[1+b.step_])[0].home)]]
			if b.held>=0 and b.level>=.5*(b.step_+1)-.01:return [["up",Vector3.ZERO]]
		"bakery":
			for k in b.buns:
				if k.t>.68 and k.t<.86:return [["down",at.call(k.at)]]
		"flowers":
			for w in b.want:
				if not w[1]:return [["down",at.call(b.pots.filter(func(k):return k.kind==w[0])[0].node.position)]]
		"toyshop":
			for e in b.parts:
				if e.done:continue
				for o in b.parts:
					if not o.has("full") and o.row[0]==e.row[0] and o.row[1]==e.row[1] and absf(o.row[4]-e.row[4])<.01 and absf(o.row[5]-e.row[5])<.01:
						return drag.call(e.home+b.all_.position,Vector3(o.row[2],0,o.row[3])+b.all_.position)
		"boutique":
			if b.at_<b.dots.size():return [["move" if b.at_>0 else "down",at.call(b.dots[b.at_].at)],["move",at.call(b.dots[b.at_].at)]]
		"library":
			for i in b.row.size():
				if b.row[i].tall!=i:
					var from:Vector3=b.row.filter(func(k):return k.tall==i)[0].node.position
					return drag.call(from,Vector3(b._x(i,b.row.size()),0,from.z))
		"station":
			if b.next_ and b.falling<0. and absf(b.next_.position.x-(b.pile[-1].position.x if not b.pile.is_empty() else 0.))<.03:return [["down",Vector3.ZERO]]
		"post":
			for e in b.mail:
				if e.node.position.x>-.38:return drag.call(e.node.position,b.bags[e.kind].node.position)
		"beach":
			if not b.sand.is_empty():
				var s:Vector3=at.call(b.sand[0].node.position)
				return [["down",s],["move",s+Vector3(.06,0,0)],["move",s-Vector3(.06,0,0)],["move",s+Vector3(.06,0,0)],["up",s]]
		"forest":
			for h in b.holes:
				if h.state=="up" and h.t>.2:return [["down",at.call(h.at)]]
		"lake":
			if b.show_<=-9. and b.at_<b.song.size():return [["down",at.call(b.frogs[b.song[b.at_]].node.position)]]
		"meadow":
			for l in b.flock:
				if l.home:continue
				var n:=Vector2(l.node.position.x,l.node.position.z)
				var goal:Vector2=b.PEN if n.x<b.PEN.x-.1 else Vector2(b.PEN.x-.25,n.y)
				var hand:Vector2=n+(n-goal).normalized()*.09
				return [["move" if b.hand_!=Vector3.INF else "down",Vector3(hand.x,b.plane,hand.y)]]
		"snow":
			if b.ball==null:return []
			if absf(b.size_-b.goal)<.012:return [["up",Vector3.ZERO]]
			var a:float=b.clock*9.
			return [["move" if b.size_>.05 else "down",Vector3(sin(a)*.1,b.plane,cos(a)*.1)],["move",Vector3(sin(a+.6)*.1,b.plane,cos(a+.6)*.1)]]
		"farm":
			for w in b.want:
				if w[1]:continue
				for e in b.beds:
					if e.kind==w[0]:return drag.call(e.at,e.at+Vector3(0,0,-.3))
		"bamboo":
			for c in b.cups:
				if c.fill>=b.LINE:continue
				if b.pouring and Vector2(b.hand_.x-c.at.x,b.hand_.z-c.at.z).length()>.03:return [["up",at.call(c.at)]]
				return [] if b.pouring else [["down",at.call(c.at)]]
		"spring":
			var off:float=b.goal-b.heat_
			return [["up",Vector3.ZERO]] if absf(off)<.03 else [["down",Vector3(signf(off)*.3,b.plane,.1)]]
		"festival":
			if b.rocket and absf(b.rocket.position.y+.06-b.high)<.02:return [["down",Vector3.ZERO]]
		"park":
			for i in 6:
				if b.cabins[i].rider==null and b._low(i)<.08 and not b.riders.is_empty():return [["down",Vector3.ZERO]]
		"aquarium":
			return drag.call(b.bowls.filter(func(k):return k.kind==b.fish[0].want)[0].at,b.fish[0].node.position)
		"lighthouse":
			for k in b.boats:
				if not k.home:return [["down",at.call(k.node.position)]]
	return []

## Every town job, three customers long, worked well by a finger and paid.
func shifts(from:int,to:int)->void:
	var J:=preload("res://play/jobs_data.gd")
	var t:Node3D=play.town
	var life=play.life
	for p in J.JOBS.keys().slice(from,to):
		check(t.visit(p),"go to work at "+p)
		await frames(4)
		var ran:int=life.shifts(p)
		var hearts:int=play.store.data.hearts
		main.hud.open_play("work:"+p)
		await frames(3)
		var b=sheet.find_children("*","Control",true,false).filter(func(c):return c.get_script() and "ROUNDS" in c).front()
		check(b!=null,p+" has a table")
		if b==null:continue
		b.rng.seed=5
		var stars:=[0]
		b.finished.connect(func(s,_p):stars[0]=s)
		Engine.time_scale=3.
		var todo:=[]
		var began:=Time.get_ticks_msec()
		while not b.over and Time.get_ticks_msec()-began<45000:
			await process_frame
			if not is_instance_valid(b) or b.over:break
			if b.wait>0.:todo.clear()
			elif todo.is_empty():todo=_worker(p,b)
			if not todo.is_empty():
				var now:Array=todo.pop_front()
				_finger(b,now[1],now[0])
		Engine.time_scale=1.
		await create_timer(2.2).timeout
		check(stars[0]>=2,"%s earns good stars: %d"%[p,stars[0]])
		check(life.shifts(p)==ran+1 and play.store.data.hearts>hearts,p+" is paid once")
		sheet.close()
		await frames(2)
		check(main.rig.is_current() and t.on() and t.treasure.all(func(f):return f.node.visible),p+" gives the island back")
	t.leave()
	await frames(3)

func errands()->void:
	var J:=preload("res://play/jobs_data.gd")
	var M:=preload("res://play/mail_data.gd")
	var T:=preload("res://play/town_data.gd")
	var S:=preload("res://play/play_store.gd")
	var life=play.life
	var d:Dictionary=play.store.data
	check(J.JOBS.size()==20 and M.FAVORS.size()==100 and M.LETTERS.size()==60 and M.RECIPES.size()==20 and J.MENU.size()==20,"job, favor and mail sizes")
	for r in J.NEED.size():check(J.rank(J.NEED[r])==r and (r==0 or J.rank(J.NEED[r]-1)==r-1),"rank %d starts on time"%r)
	for slot in J.DECOR:
		for piece in J.DECOR[slot][2]:check(ResourceLoader.exists("res://assets/play/%s.scn"%piece),"decor art "+piece)
		check(J.choices(slot,5).size()==J.DECOR[slot][2].size(),slot+" opens fully")
	for m in J.MENU:check(J.POURS.has(m[1]) and J.POURS.has(m[2]) and J.TOPS.has(m[3]),"drink "+m[0])
	for id in M.LETTERS:check(T.NEIGHBORS.has(id),"letter from "+id)
	for dish in M.RECIPES:check(Things.DISHES.has(dish) and T.NEIGHBORS.has(M.RECIPES[dish][0]) and ResourceLoader.exists("res://assets/play/dish_%s.scn"%dish),"recipe "+dish)
	var W:=preload("res://play/jobs.gd")
	var art:=W.Bedtime.WHO.map(func(x):return "pet_"+x)+W.Bath.GUESTS.map(func(x):return "pet_"+x)+W.Wheel.RIDERS.map(func(x):return "pet_"+x)+W.Feed.FISH.map(func(x):return "fish_"+x)
	art+=W.Farm.KINDS.map(func(x):return "crop_"+x)+W.Flowers.KINDS.map(func(x):return "crop_"+x)+W.Sew.LOOKS.map(func(x):return "trail_"+x[2])
	for a in art:check(ResourceLoader.exists("res://assets/play/%s.scn"%a),"shift art "+a)
	d.helped=[]
	d.favors=[]
	d.post={}
	d.bond={}
	var own:String=life._me()
	for i in M.FAVORS.size():
		var row:Array=M.FAVORS[i]
		var what:String=row[2]
		var real:bool={"job":J.JOBS.has(what),"visit":T.PLACES.has(what),"dish":Things.DISHES.has(what),"crop":Things.CROPS.has(what),"fish":Things.FISH.has(what),
			"find":what in T.finds(what.get_slice("_",0)),"carry":T.NEIGHBORS.has(what) and what!=row[0],
			"spot":T.PLACES.keys().any(func(p):return T.PLACES[p].spots.any(func(s):return p+"_"+s[0]==what))}.get(row[1],false)
		check(T.NEIGHBORS.has(row[0]) and real and row[3]>0,"favor %d %s %s can be done"%[i,row[1],what])
		if row[1]=="dish":check(not M.RECIPES.has(what),"favor %d needs no secret recipe"%i)
		d.pantry.erase(what)
		d.basket.erase(what)
		d.fish.erase(what)
		d.finds.erase(what)
		check(life.accept(i) and not life.accept(i) and (life.ready(i)==(row[1]=="carry" and what==own)),"favor %d starts open"%i)
		check(life.ready(i) or not life.finish(i),"favor %d cannot be claimed early"%i)
		for k in row[3]:
			match row[1]:
				"dish":play.store.add(d.pantry,what)
				"crop":play.store.add(d.basket,what)
				"fish":play.store.add(d.fish,what)
				"find":play.store.add(d.finds,what)
				"carry":life.met(what)
				_:life.note(row[1],what)
		var hearts:int=d.hearts
		d.bond[row[0]]=1 # far from a level, whose present could be the same dish
		var close:int=play.town.points(row[0])
		check(life.ready(i) and life.finish(i),"favor %d is finished"%i)
		check(d.hearts>hearts and play.town.points(row[0])==close+3 and not life.accept(i),"favor %d is paid once"%i)
		if row[1] in ["dish","crop"]:check(int(d[{"dish":"pantry","crop":"basket"}[row[1]]].get(what,0))==0,"favor %d takes the gift"%i)
	check(T.NEIGHBORS.keys().all(func(id):return life.offer(id)<0),"no favor is left over")
	d.helped=[]
	for i in 5:check(life.accept(i),"carry five")
	check(not life.accept(5),"six is too many")
	life.forget(0)
	check(life.accept(5),"room again")
	d.post={}
	d.bond={}
	life.deliver()
	check(d.post.is_empty() and M.RECIPES.keys().all(func(x):return not life.knows(x)),"strangers do not write")
	for id in T.NEIGHBORS:d.bond[id]=9999
	check(life.deliver()==80 and life.unread()==80 and life.deliver()==0,"all mail comes once")
	check(M.RECIPES.keys().all(func(x):return life.knows(x)),"recipes are learned by mail")
	life.read("l:atelier_01")
	check(life.unread()==79,"one is read")
	var before:int=d.hearts
	life.answer("l:atelier_01",0)
	life.answer("l:atelier_01",1)
	check(d.hearts==before+1 or d.hearts>before,"an answer is paid")
	var after:int=d.hearts
	life.answer("l:atelier_01",2)
	check(d.hearts==after,"an answer is paid once")
	d.jobs={"cafe":999}
	play.town.visit("cafe")
	await frames(4)
	for slot in J.DECOR:
		for piece in J.DECOR[slot][2]:life.set_decor(slot,piece)
		check(play.town._open(Vector2(1.,3.)) and life.decor_blocks().size()>0,slot+" leaves the way in open")
	check(life._decor.size()==5,"five things in the cafe")
	check(JSON.stringify(S._clean(JSON.parse_string(JSON.stringify(d))).cafe)==JSON.stringify(d.cafe),"the cafe is saved")
	for page in ["jobs","menu","favors","mail","days","letter:l/atelier_02","letter:r/cloud_latte","note"]+J.JOBS.keys().map(func(p):return "job:"+p)+J.DECOR.keys().map(func(s):return "decor:"+s)+range(100).map(func(i):return "favor:%d"%i)+preload("res://play/festival_data.gd").DAYS.keys().map(func(f):return "day:"+f):
		main.hud.open_play(page)
		await process_frame
		check(sheet.is_visible_in_tree() and sheet.find_children("*","Label",true,false).size()>0,"page "+page)
	sheet.close()
	var c:Dictionary=S._clean({"jobs":{"cafe":2,"moon":4},"fests":{"tea":1,"x":2},"cafe":{"window":"toy_lamp_ghost","seat":"toy_plush_strawberry","x":"y"},"post":{"l:atelier_01":7,"l:x":1,"r:cloud_latte":1,"z":2},"helped":[1,1,400,"a",-2],"favors":[{"i":1,"n":0},{"i":3,"n":1},{"i":3,"n":1},7,{"i":900}]})
	check(c.jobs=={"cafe":2} and c.fests=={"tea":1} and c.cafe=={"seat":"toy_plush_strawberry"} and c.helped==[1] and c.favors==[{"i":3,"n":1}] and c.post.keys()==["l:atelier_01","r:cloud_latte"],"broken save is cleaned: %s"%[[c.jobs,c.fests,c.cafe,c.helped,c.favors,c.post]])
	var empty:Dictionary=S._clean({})
	check(empty.jobs=={} and empty.favors==[] and empty.post=={},"an old save opens")
	play.town.leave()
	await frames(3)

func festivals()->void:
	var F:=preload("res://play/festival_data.gd")
	var W:=preload("res://play/weather.gd")
	var life=play.life
	var d:Dictionary=play.store.data
	d.fests={}
	check(F.DAYS.size()==20,"20 festivals")
	var seen:={}
	for f in F.DAYS:
		var row:Array=F.DAYS[f]
		seen[row[1]]=true
		check(W.KINDS.has(row[8]) and play.PARTICLES.has(row[7]) and Moves.EMOTES.has(row[6]),"%s weather, sparkle and moves"%f)
		check(play.town.visit(row[2],f) and life.fest==f,"visit "+f)
		await frames(3)
		check(life.bits.size()==F.BITS and play.town.spots.any(func(s):return s.row[0]=="fair"),"%s has %d things to find"%[f,life.bits.size()])
		check(life.bits.all(func(b):return play.town._open(b.at)),f+" things can be reached")
		check(ResourceLoader.exists("res://assets/play/toy_globe_fair_%s.scn"%f),f+" globe")
		var hearts:int=d.hearts
		for b in life.bits.duplicate():life.gather(b)
		check(int(d.fests.get(f,0))==1 and "keep:globe_fair_"+f in d.owned and d.hearts>hearts,f+" gives its globe")
		play.town.use(play.town.spots.filter(func(s):return s.row[0]=="fair")[0])
		await create_timer(.6).timeout
	check(seen.size()==20,"20 different dates")
	play.town.leave()
	await frames(3)
	check(life.fest.is_empty() and life.bits.is_empty(),"the festival packs up")

func town_data()->void:
	var T:=preload("res://play/town_data.gd")
	var Moves:=preload("res://scene/atelier_moves.gd")
	var names:={}
	check(T.PLACES.size()==20 and T.NEIGHBORS.size()==60 and T.LEVELS.size()==10,"town sizes")
	for id in T.PLACES:
		check(T.FINDS[id].size()==15 and T.neighbors(id).size()==3 and T.PLACES[id].spots.size()==4,"%s is full"%id)
		check(ResourceLoader.exists("res://assets/play/place_%s.scn"%id) and ResourceLoader.exists("res://assets/play/place_%s.res"%id),"place art "+id)
		for f in T.finds(id):
			names[T.find(f)[0]]=true
			check(ResourceLoader.exists("res://assets/play/find_%s.scn"%f) and ResourceLoader.exists("res://assets/play/find_%s.res"%f),"find art "+f)
		for row in T.PLACES[id].spots:
			var move:String=row[10]
			check(Moves.SEATS.has(move) if move.begins_with("seat_") else Moves.EMOTES.has(move) or Moves.IDLES.has(move),"%s %s move %s"%[id,row[0],move])
			check(play.PARTICLES.has(row[9]),"%s %s sparkle %s"%[id,row[0],row[9]])
			check(not row[11].has("dish") or play.Things.DISHES.has(row[11].dish),"%s %s dish"%[id,row[0]])
	check(names.size()==300,"300 different finds, got %d"%names.size())
	for id in T.NEIGHBORS:
		var who:Array=T.NEIGHBORS[id]
		check(play.Things.DISHES.has(who[3]) and T.HEARTS.has(who[1]) and T.PLACES.has(who[2]),"neighbor "+id)
	for h in T.HEARTS:
		check(Moves.MOODS.has(T.HEARTS[h][0]) or T.HEARTS[h][0]=="neutral","mood "+h)
		for idle in T.HEARTS[h][1]:check(not Moves.row("idle_"+idle).is_empty(),"idle "+idle)
	var S:=preload("res://play/play_store.gd")
	var old:Dictionary=S._clean({"friends":{"atelier_01":4,"nobody":3},"finds":{"cafe_3":2,"cafe_99":1,"x":4},"places":["cafe","mars"],"hidden":{"day":3,"cafe":["cafe_1","lake_2"]}})
	check(old.bond=={"atelier_01":4} and old.finds=={"cafe_3":2} and old.places==["cafe"] and old.hidden=={"day":3,"cafe":["cafe_1"]},"town save is cleaned: %s"%[old.hidden])

func town()->void:
	var T:=preload("res://play/town_data.gd")
	var t:Node3D=play.town
	var room:Node3D=main.room
	main._switch_world(main.world_save.create_house("Town test",{"active":0,"rooms":[play.House.furnished("Bedroom",0,0)]}))
	await frames(4)
	var before:String=JSON.stringify(main._capture_state())
	var pose:Transform3D=play.hero().transform
	var foot:Rect2=main.placement.footprint
	var blocks:Array=room._dynamic.duplicate()
	var origin:Vector2=room.walk_origin
	var view:String=main.rig.view_name
	for id in T.PLACES:
		check(t.visit(id) and t.on(),"visit "+id)
		check(main.rig.view_name=="third" and not main.placement.visible and room.get_character().visible,"home hidden, Melody seen")
		check(t.treasure.size()==6,"%s hides %d finds"%[id,t.treasure.size()])
		check(t.spots.size()==(4 if play.life.fest=="" else 5) and t.spots.all(func(s):return not str(s.row[10]).begins_with("seat_") or s.seat!=null),"%s seats"%id)
		for h in t.HOMES:check(t._open(Vector2(h[0],h[1])) or t._open(t._near(Vector2(h[0],h[1]),2.5)),"%s neighbor spot"%id)
		for f in t.treasure:check(room.set_character_target(f.node.global_position),"%s find in reach"%id)
		check(JSON.stringify(main._capture_state())==before,"a save from %s is the home room"%id)
		for s in t.spots:
			room.place(Vector2(1.,3.),PI)
			var half:=Vector2.ONE*(float(s.row[11].r)+.35) if s.row[3]=="orbit" else Vector2(maxf(s.row[7],.1),maxf(s.row[8],.1))*.5
			check(room.approach(t.to_global(s.home.origin),half,s.row[6],func():pass),"%s %s can be walked to"%[id,s.row[0]])
			room._clear_route()
			t._start(s)
			for i in 12:t._run(s,.1)
			var top:Transform3D=s.node.transform
			check(top.is_finite() and play.hero().position.is_finite(),"%s %s moves"%[id,s.row[0]])
			if str(s.row[10]).begins_with("seat_"):check(not room.perched().is_empty(),"%s %s seats her"%[id,s.row[0]])
			else:check(not room._character_emote.is_empty() or room._errand_left>0.,"%s %s has a move"%[id,s.row[0]])
			room.unperch()
			for i in 60:t._run(s,.1)
			check(t.riding.is_empty() and s.t<0. and (s.row[3]=="orbit" or s.node.transform.is_equal_approx(s.home)),"%s %s settles"%[id,s.row[0]])
		await frames(1)
	check(play.store.data.places.size()==20,"places remembered")
	# finds
	t.visit("beach")
	var one:Dictionary=t.treasure[0]
	room.place(one.at,0.)
	await frames(3)
	check(play.store.data.finds.has(one.id) and t.treasure.size()==5,"walking up to a find picks it up")
	t.visit("cafe")
	t.visit("beach")
	check(t.treasure.size()==5,"a found thing stays found today")
	# neighbors
	for i in 1500:
		if t.folk.size()==3:break
		await frames(1)
	check(t.folk.size()==3,"three neighbors are out")
	if t.folk.size()==3:
		var f:Dictionary=t.folk[0]
		var love:String=T.NEIGHBORS[f.id][3]
		play.store.data.bond.erase(f.id)
		play.hero().position=f.node.position+Vector3(.9,room.FLOOR_Y,0)
		t.greet(f)
		check(t.points(f.id)==1 and main.hud.play_pad._card.visible,"hello counts and shows the card")
		t.chat(f.id)
		t.chat(f.id)
		check(t.points(f.id)==2,"chat counts once a day")
		t.together(f.id)
		check(t.points(f.id)==4,"dancing together counts")
		play.store.data.pantry[love]=2
		check(t.gift(f.id,love) and t.points(f.id)>=9 and int(play.store.data.pantry[love])>=1,"a favourite gift")
		var left:=int(play.store.data.pantry[love])
		check(not t.gift(f.id,love) and int(play.store.data.pantry[love])==left,"one gift a day, the second is kept")
		check(T.level(0)==0 and T.level(1)==1 and T.level(54)==9 and T.level(999)==10,"levels")
		for i in 400:t._live(f,.05)
		check(f.node.position.is_finite() and t._open(t._flat(f.node.position)),"neighbors stay on free ground")
	for page in ["town","town:nature","place:cafe","neighbors:special","neighbor:atelier_22","gift:atelier_22","finds","finds:beach","find:"+str(one.id)]:
		sheet.open(page)
		await frames(1)
		check(sheet._body.get_child_count()==1,"page "+page)
	sheet.close()
	check(not play.toys.add("ball",Vector3.ONE),"toys stay home")
	play.flip_lights()
	check(not play.world().dark.has("-1"),"no light switch out here")
	for page in sheet.AT_HOME:
		t.visit("cafe")
		sheet.open(page if page not in ["recipe","painting"] else {"recipe":"recipe:cupcake","painting":"painting:0"}[page])
		check(not t.on(),page+" goes home first")
		await frames(1)
		sheet.close()
		if play.party.on():play.party.stop()
	t.visit("beach")
	# home again, exactly as it was
	t.leave()
	await frames(2)
	check(not t.on() and main.placement.visible and main.placement.footprint==foot and room._dynamic==blocks and room.walk_origin==origin and main.rig.view_name==view,"home is back")
	check(play.hero().transform.origin.distance_to(pose.origin)<.2,"she stands where she stood")
	check(JSON.stringify(main._capture_state())==before,"nothing in the room changed")
	t.visit("lake")
	main._set_edit(true)
	check(not t.on() and main.editing,"arranging goes home first")
	main._set_edit(false)
	t.visit("lake")
	await frames(3)
	main._switch_world(main.world_save.create_house("Other",{"active":0,"rooms":[play.House.furnished("Tea nook",0,0)]}))
	check(not t.on() and main.placement.visible and main.cottage.rooms[0].kind=="Tea nook","another house opens from the town")

# --- the little fair --------------------------------------------------------
## Plays one frame of a fair game the way a good player would: [[kind, point]].
func _fairhand(id:String,b)->Array:
	var pull:=func(d:Vector2)->Array:
		var from:=Vector3(0,0,.12)
		return [["down",from],["move",from+Vector3(d.x*.5,0,d.y*.5)],["move",from+Vector3(d.x,0,d.y)],["up",from+Vector3(d.x,0,d.y)]]
	match id:
		"golf":
			if b.ball.v!=Vector2.ZERO or b.sunk>0.:return []
			var way:Vector2=(b.cup-b.ball.p)
			if way.length()<.001:return []
			return pull.call(-way.normalized().rotated((b.strokes%3-1)*.25*mini(1,b.strokes))*clampf(way.length()*1.35,.25,1.4)/5.)
		"bowling":
			if b.thrown:return []
			var x:float=[.018,-.03][b.throws] if b.throws==0 or b.pins.is_empty() else clampf(b.pins[0].p.x,-.13,.13)
			return [["down",Vector3(x,0,.36)],["move",Vector3(x,0,.2)],["move",Vector3(x,0,.0)],["up",Vector3(x,0,.0)]]
		"basket":
			if b.mine==null:return []
			var low:=0.
			var high:=1.
			var t:=0.
			for i in 20:
				var k:=(low+high)/2.
				var vy:=lerpf(1.7,3.1,k)
				t=(vy+sqrt(maxf(0.,vy*vy-10.*(b.hoop.y-.055))))/5.
				if .32-lerpf(.45,1.05,k)*t>b.hoop.z:low=k
				else:high=k
			var wide:float=0. if b.level<4 else minf(.24,.05+.012*b.level)
			var x:float=sin((b.clock+t+.1)*.9*b.pace())*wide
			var dx:float=-x/t/3.
			return pull.call(Vector2(dx,sqrt(maxf(.0004,pow(low*.26,2.)-dx*dx))))
		"rings":
			if not b.fly.is_empty():return []
			var best=b.bunnies.reduce(func(a,c):return c if c.n+(5 if c.got==0 else 0)>=a.n+(5 if a.got==0 else 0) else a)
			var i:int=b.bunnies.find(best)
			var x:float=best.home.x+(sin((b.clock+.75)*.8*b.pace()+i*2.)*(.02+.05*b.lv()) if b.level>5 else 0.)
			var dx:float=-x/.659/2.4
			var l:float=clampf(((.36-best.p.z)/.659-.45)/1.05,0.,1.)*.26
			return pull.call(Vector2(dx,sqrt(maxf(.0005,l*l-dx*dx))))
		"archery":
			if b.fly>=0.:return []
			var m:Dictionary=b.marks_[0]
			var w:float=(b.clock+.36)*b.pace()*.9
			var at:Vector3=m.home+(Vector3(sin(w)*(.05+.16*b.lv()),sin(w*1.4)*.05*b.lv(),0) if b.level>2 else Vector3.ZERO)-Vector3(b.wind,0,0)
			if not b.hold:return [["down",at]]
			return [["move",at]] if Vector2(b.spot.x-at.x,b.spot.y-at.y).length()>.022 else [["up",at]]
		"soccer":
			if not b.path.is_empty() or not b.line.is_empty():return []
			for n in 120:
				var mid:=Vector2(randf_range(-.36,.36),randf_range(.02,.16))
				var aim_:=Vector2(randf_range(-.24,.24),-.31)
				var p:Vector2=b.ball.p
				var kx:float=b.kx
				var t:=.12
				var free:=true
				for q in [mid,aim_]:
					while p.distance_to(q)>.001 and free:
						p=p.move_toward(q,.019)
						t+=.02
						kx=move_toward(kx,clampf(p.x,-.18,.18),.02*(.16+.20*b.lv())*b.pace())
						for h in b.hogs:
							if Vector2(sin((b.clock+t)*.7*b.pace()+h.i*2.2)*.20,-.02-.055*h.i).distance_to(p)<.066:free=false
						if p.y<-.24 and absf(p.x-kx)<.075:free=false
				if free:
					var at:=func(q:Vector2)->Vector3:return Vector3(q.x,0,q.y)
					return [["down",at.call(b.ball.p)],["move",at.call(mid)],["move",at.call(mid.lerp(aim_,.5))],["move",at.call(aim_)],["up",at.call(aim_)]]
			return []
		"pingpong":return [["down",Vector3(b.to+(.045 if b.x[1]>0. else -.045),0,.3)]] if b.side==0 else [["move",Vector3(0,0,.3)]]
		"hockey":
			var p:Vector2=b.puck.p
			var c:Vector2=b.cups[0].p
			if p.y<-.01:return [["down",Vector3(p.x*.6,0,.26)]]
			if b.puck.v.y>.12:return [["down",Vector3(p.x+b.puck.v.x*.08,0,.29)]] # catch it first
			var way:=(Vector2(.10 if p.x<=0. else -.10,-.40)-p).normalized()
			var from:=c-p
			if from.normalized().dot(way)<-.93:return [["down",Vector3(p.x+way.x*.06,0,p.y+way.y*.06)]]
			var behind:=p-way*.10
			if from.y<.03:behind.x+=.09*(1. if c.x>p.x else -1.)
			return [["down",Vector3(behind.x,0,minf(.31,behind.y))]]
		"claw":
			if b.act!="steer":return []
			var best=null
			for e in b.toys:
				if not e.gone and (best==null or e.n>best.n):best=e
			var a:float=best.a+(.90*(.10+.45*b.lv())*b.pace() if b.level>3 else 0.)
			var at:=Vector3(sin(a)*best.r-.03,.0,cos(a)*best.r*.8-.04)
			if not b.has_meta("on") or b.get_meta("on")!=b.shot:
				b.set_meta("on",b.shot)
				return [["down",at]]
			return [["move",at]] if Vector2(b.at.x-at.x,b.at.z-at.z).length()>.03 else [["up",at]]
		"balloons":
			if Engine.get_process_frames()%6:return []
			var best=null
			var most:=0.
			for e in b.air:
				if e.kind<0 or e.p.y<.1 or b.air.any(func(o):return o.kind<0 and Vector2(o.p.x-e.p.x,o.p.y-e.p.y).length()<.12):continue
				var worth:float=1.+(5. if e.kind==b.last_ else 0.)+(9. if e.gold else 0.)+b.air.filter(func(o):return o.kind==e.kind).size()
				if worth>most:
					most=worth
					best=e
			return [] if best==null else [["down",best.p],["up",best.p]]
		"marble":
			if not b.run_.is_empty() or b.on_>0:return []
			var answer:Dictionary=b.plan(b.level).answer
			for c in answer:
				if b.set_[c]!=answer[c]:return [["down",b.spot(c)],["up",b.spot(c)]]
			var h:Vector3=b.hop_.position+Vector3(0,.04,0)
			return [["down",h],["up",h]]
		"pinball":
			if not b.launched:return [["down",Vector3(0,0,.2)],["up",Vector3(0,0,.2)]]
			if b.ball.p.y>.27 and b.ball.v.y>0. and absf(b.ball.p.x)<.13:
				var at:=Vector3(signf(b.ball.p.x)*.1,0,.3)
				return [["down",at],["up",at]]
			return []
		"coins":
			if b.coin.live:return []
			return [["down",Vector3(0,.5,-.10)],["up",Vector3(0,.5,-.10)]]
		"ducks":
			if b.dip!=0. or not b.held.is_empty():return []
			var best=null
			for d in b.flock:
				if d.away<=0. and d.under<.1 and (best==null or d.n>best.n):best=d
			var a:float=best.a+.24*(1. if best.lane==0 else -1.)*(.32+.30*b.lv()+(.35 if best.gold else 0.))*b.pace()
			var r:=Vector2(.36,.26) if best.lane==0 else Vector2(.19,.12)
			var at:=Vector3(sin(a)*r.x,0,cos(a)*r.y+.02)
			return [["down",at],["up",at]]
		"stack":
			if b.cat.is_empty() or b.cat.fall:return []
			var under:float=b.pile.back().x if not b.pile.is_empty() else 0.
			return [["down",Vector3(0,.1,0)],["up",Vector3(0,.1,0)]] if absf(b.cat.x-under)<.012 else []
		"kart":
			var k:Dictionary=b.karts[0]
			var go_:bool=b.racing>=0. and k.v<b.safe(k.s+k.v*.10,.90)
			if go_!=b.held:return [["down" if go_ else "up",Vector3(0,0,.1)]]
		"sled":
			var to:=0.
			var near:=9.
			for e in b.items:
				var far:float=e.s-b.dist
				if e.kind=="gate" and far>0. and far<near:
					near=far
					to=e.x
			for e in b.items:
				if e.kind in ["man","pine"] and e.s-b.dist>-.03 and e.s-b.dist<minf(near,.30) and absf(e.x-to)<.10:to=e.x+(.10 if to>=e.x else -.10)
			return [["down",Vector3(to,0,.2)]]
		"boats":
			if b.racing<0.:return []
			var boat:Dictionary=b.boats[0]
			var way:Vector2=b.rings[boat.next].p-boat.p
			var want:=way.normalized()*clampf(way.length()*2.,.13,.27)
			for q in b.pads:
				if boat.p.distance_to(q)<.11 and (q-boat.p).dot(way)>0.:want=want.rotated(.8 if way.cross(q-boat.p)<0. else -.8)
			var push:Vector2=(want-boat.v)/1.05
			if push.length()<.05:return []
			return [["down",Vector3.ZERO],["move",Vector3(push.x,0,push.y).limit_length(.2)],["up",Vector3.ZERO]]
		"petrace":
			var i:int=b.soon()
			if i>=0 and b.racing>=0. and b.beats[i].t-b.racing<.05:return [["down",Vector3.ZERO],["up",Vector3.ZERO]]
		"dashrun":
			if b.trip>0.:return []
			var next_=null
			for e in b.items:
				if e.s>b.dist+.01 and e.has("lane") and (e.kind=="star" or e.get("best",false)) and (next_==null or e.s<next_.s):next_=e
			if next_==null:return []
			var from:=Vector3(0,0,.1)
			if next_.lane!=b.lane:
				var side:=.12*signf(next_.lane-b.lane)
				return [["down",from],["move",from+Vector3(side,0,0)],["up",from+Vector3(side,0,0)]]
			for e in b.items:
				if e.get("lane",-1)!=b.lane or e.s<b.dist or e.s-b.dist>b.speed*.30:continue
				if e.kind=="hedge" and b.jump<=0.:return [["down",from],["move",from-Vector3(0,0,.12)],["up",from]]
				if e.kind=="sign" and b.duck<=0.:return [["down",from],["move",from+Vector3(0,0,.12)],["up",from]]
		"dance":
			for e in b.petals:
				if not e.done and e.t-b.time_<.04:return [["down",Vector3(b.px(e.lane),.0,b.PAD_Z)],["up",Vector3.ZERO]]
		"snowfight":
			var danger:bool=b.balls.any(func(o):return o.who<0) or b.foes.any(func(f):return f.state=="aim" and f.t<.10)
			if danger:return [] if b.hide_ else [["down",Vector3(0,0,.28)]]
			if b.hide_:return [["up",Vector3(0,0,.28)]]
			for i in 5:
				if b.foes[i].state in ["peek","aim"] and not b.balls.any(func(o):return o.who==i):
					return [["down",b.at(i)],["up",b.at(i)]]
		"angling":
			if b.state=="aim":
				var f:Dictionary=b.fish[0]
				for o in b.fish:
					if o.p.distance_to(b.at_)<f.p.distance_to(b.at_):f=o
				var at:Vector2=f.p+Vector2.from_angle(f.a)*.075
				return [["down",Vector3(at.x,0,at.y)],["up",Vector3(at.x,0,at.y)]]
			if b.state=="reel":
				if b.dash>0. or b.strain>.75:return []
				var a:float=b.before+.32
				var c_:=Vector3(cos(a)*.15,0,.05+sin(a)*.15)
				return [["move",c_]] if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or b.turn_>0. and b.pull>0. else [["down",c_],["move",Vector3(cos(a+.3)*.15,0,.05+sin(a+.3)*.15)]]
		"chairs":
			if b.state=="grab" and b.gang[0].to<0 and b.away>.42:
				var best=null
				for c_ in b.chairs:
					if c_.by<0 and (best==null or b.at(c_).distance_to(b.gang[0].p)<b.at(best).distance_to(b.gang[0].p)):best=c_
				if best!=null:return [["down",Vector3(b.at(best).x,0,b.at(best).y)],["up",Vector3.ZERO]]
		"digging":
			if b.busy>0.:return []
			var best:=-1
			var worth:=-99.
			for i in b.tiles.size():
				if b.tiles[i].open:continue
				var v:float=-.01*absf(i%8-3.5)-.01*absf(i/8-2.)
				for j in b.tiles.size():
					if not b.tiles[j].has("far"):continue
					var gap:int=b.far(i,j)
					if gap<b.tiles[j].far:v-=50.
					elif gap==b.tiles[j].far:v+=1./gap
				if v>worth:
					worth=v
					best=i
			return [["down",b.spot(best)*Vector3(1,0,1)],["up",Vector3.ZERO]]
	return []

func _fairplay(id:String,way:String,most:=180000)->Array:
	main.hud.open_play("fairplay:"+way)
	await frames(3)
	var b=sheet._board
	check(b!=null and is_instance_valid(b) and "shot" in b,way+" has a table")
	if b==null or not is_instance_valid(b):return [0,0,null]
	b.rng.seed=7
	var stars:=[0]
	b.finished.connect(func(s,_p):stars[0]=s)
	Engine.time_scale=2.5
	var todo:=[]
	var began:=Time.get_ticks_msec()
	while is_instance_valid(b) and not b.over and Time.get_ticks_msec()-began<most:
		await process_frame
		if not is_instance_valid(b) or b.over:break
		if not b.ready_:todo.clear()
		elif todo.is_empty():todo=_fairhand(id,b)
		if not todo.is_empty():
			var now:Array=todo.pop_front()
			_finger(b,now[1],now[0])
	Engine.time_scale=1.
	check(is_instance_valid(b) and b.over,way+" comes to an end")
	var got:=[stars[0],b.score.duplicate(),b.goal,b.shot]
	await create_timer(1.6).timeout
	return got

func fair_games(from:int,to:int)->void:
	var A:=preload("res://play/arcade_data.gd")
	var d:Dictionary=play.store.data
	for id in A.GAMES.keys().slice(from,to):
		d.fair[id]=[]
		for i in 19:d.fair[id].append(1)
		for lv in ([1,5,10,15,18,20] if "x" in OS.get_cmdline_user_args() else [1,10,20]):
			var tickets:int=d.tickets
			var hearts:int=d.hearts
			var got:Array=await _fairplay(id,"%s:%d"%[id,lv])
			print("FAIR %s %d: %d stars, %s of %d"%[id,lv,got[0],got[1],got[2]])
			check(got[0]>=2 or id in ["golf","pinball","hockey"] and got[0]>=1,"%s level %d can be won: %d"%[id,lv,got[0]])
			check(d.tickets>tickets and d.hearts>hearts,id+" pays tickets and hearts")
			check(d.fair[id][lv-1]>=got[0],id+" keeps its stars")
			check(main.rig.is_current() or not sheet._board,id+" gives the room back")
		if A.GAMES[id][5]:
			var kept:Array=d.fair[id].duplicate()
			var got:Array=await _fairplay(id,id+":1:duo")
			check(got[1][0]+got[1][1]>0,id+" for two scores: %s"%[got[1]])
			check(d.fair[id]==kept,id+" for two leaves the levels alone")
		if A.GAMES[id][6]:
			d.calm=true
			d.hard=0
			var got:Array=await _fairplay(id,id+":1")
			check(got[0]>=2 or id=="hockey" and got[0]>=1,id+" without a clock: %d"%got[0])
			d.calm=false
			d.hard=2
			got=await _fairplay(id,id+":3")
			check(got[0]>=1,id+" on hard")
			d.hard=1
		sheet.close()
		await frames(2)

## Every golf course can be done in par plus two and every marble board has an answer.
func fair_courses()->void:
	var A:=preload("res://play/arcade_data.gd")
	var Booth:=preload("res://play/arcade_booth.gd")
	for lv in range(1,A.LEVELS+1):
		var p:Dictionary=Booth.Marble.plan(lv)
		check(Booth.Marble.ends_of(p.from,p.rows,p.answer,lv>7)==p.to and Booth.Marble.ends_of(p.from,p.rows,p.ways,lv>7)!=p.to,"marble board %d"%lv)
	play.store.data.fair.golf=[]
	for i in 20:play.store.data.fair.golf.append(1)
	for lv in range(1,A.LEVELS+1):
		main.hud.open_play("fairplay:golf:%d"%lv)
		await frames(2)
		var b=sheet._board
		b.set_process(false)
		b.still=true
		b.sound=Callable()
		var beam:=[b.start_]
		var need:=0
		for stroke in int(b.course.par)+2:
			var next:=[]
			for at in beam:
				for a in 40:
					for v in [.45,.8,1.15,1.5]:
						b.ball.p=at
						b.ball.v=Vector2.from_angle(TAU*a/40.)*v
						b.warp=0.
						b.strokes=0
						for i in 200:
							b.clock+=.03
							b.go(.03)
							if b.sunk>0. or b.ball.v==Vector2.ZERO:break
						if b.sunk>0.:
							need=stroke+1
							b.sunk=0.
							b.score=[0,0]
							break
						if not next.any(func(q):return q.distance_to(b.ball.p)<.05):next.append(b.ball.p)
					if need:break
				if need:break
			if need:break
			next.sort_custom(func(q,w):return q.distance_to(b.cup)<w.distance_to(b.cup))
			beam=next.slice(0,3)+next.slice(3).filter(func(_q):return randf()<.10).slice(0,5)
		check(need>0,"golf course %d can be done"%lv)
		print("GOLF %d par %d solved in %d"%[lv,b.course.par,need])
		sheet.close()
		await frames(1)

func fair_pages()->void:
	var A:=preload("res://play/arcade_data.gd")
	var S:=preload("res://play/play_store.gd")
	var P:=preload("res://ui/play/arcade_pages.gd")
	var d:Dictionary=play.store.data
	d.fair={}
	d.tickets=0
	for page in ["fair","prizes","prizes:home","prizes:cups"]+A.FURNITURE.keys().map(func(i):return "prize:%s_2"%i)+A.GAMES.keys().map(func(i):return "booth:"+i)+A.HUGS.keys().map(func(i):return "prize:hug_"+i)+A.GAMES.keys().map(func(i):return "prize:cup_"+i)+["booth:nope","prize:nope","fairplay:nope"]:
		main.hud.open_play(page)
		await frames(1)
		check(sheet._panel.visible and sheet._body.get_child_count()>0,"page "+page)
	for id in A.HUGS:check(ResourceLoader.exists("res://assets/play/toy_hug_%s.scn"%id) and sheet.art("toy_hug_"+id)!=null and play.Things.TOYS.has("hug_"+id),"plush "+id)
	for id in A.GAMES:check(ResourceLoader.exists("res://assets/play/toy_cup_%s.scn"%id) and sheet.art("toy_cup_"+id)!=null and sheet.art(A.GAMES[id][3])!=null,"cup "+id)
	var pages=P.new(sheet)
	pages.buy("hug_moonbear")
	check(not "keep:hug_moonbear" in d.owned,"no tickets, no plush")
	d.tickets=100
	pages.buy("hug_moonbear")
	pages.buy("hug_moonbear")
	check(d.tickets==100-A.HUGS.moonbear[2] and d.owned.count("keep:hug_moonbear")==1,"a plush is paid once")
	# Fair furniture: locked until paid, then it opens like any other piece.
	d.tickets=100
	main._catalog_item("home_macaron_kart_1")
	await frames(2)
	check(not main.editing and sheet._panel.visible and main.pending_catalog!="home_macaron_kart_1","a locked piece shows its price")
	pages.buy("home_macaron_kart_1")
	pages.buy("home_macaron_kart_1")
	check(d.tickets==40 and "keep:home_macaron_kart_1" in d.owned,"furniture is paid once")
	pages.buy("cup_golf")
	check(not "keep:cup_golf" in d.owned,"a cup is not for sale")
	sheet.close()
	main._catalog_item("home_macaron_kart_1")
	check(main.editing and main.pending_catalog=="home_macaron_kart_1","an owned piece can be placed")
	main._set_edit(false)
	for family in A.FURNITURE:for n in 4:check(play.Things.USES.has(Catalog.get_def("%s_%d"%[family,n]).get("kind","")) and sheet.art("play_%s_%d"%[family,n])!=null,"%s %d has a use and a picture"%[family,n])
	var back_home:String=main.world_save.get_active_id()
	for family in A.FURNITURE:
		var bare:Dictionary=House.furnished("Bedroom",0,0)
		var piece:Dictionary=bare.layout[0].duplicate(true)
		piece.catalog=family+"_1"
		piece.x=-1.6
		piece.z=-.9
		bare.layout=[piece]
		var id:String=main.world_save.create_house("Fair",{"active":0,"rooms":[bare]})
		check(main._switch_world(id) and main._capture_state().layout.size()==1,"a room with %s opens"%family)
		main._switch_world(back_home)
	check(A.prize("home_macaron_kart_1") and not A.prize("home_macaron_kart_9") and not A.prize("home_sofa_1"),"only fair furniture is a prize")
	for id in ["hug_moonbear","cup_golf"]:
		d.owned.append("keep:"+id)
		check(sheet.toss(id),"put %s in the room"%id)
		await frames(20)
		play.keeps.tap(play.toys.find_children("*","RigidBody3D",true,false).back())
		await frames(20)
	main.hud.open_play("fairplay:golf:9")
	await frames(2)
	check(sheet._board.level==1,"a locked level opens the first new one")
	sheet.close()
	d.fair={"golf":[3,2,1]}
	d.hard=2
	d.calm=true
	var back:Dictionary=S._clean(JSON.parse_string(JSON.stringify(d)))
	check(back.fair==d.fair and back.tickets==d.tickets and back.hard==2 and back.calm and "keep:hug_moonbear" in back.owned,"the fair is saved")
	back=S._clean({"fair":{"golf":[9,"x",-4],"nope":[1],"claw":7},"tickets":-5,"hard":8,"calm":"yes"})
	check(back.fair=={"golf":[3,1,1]} and back.tickets==0 and back.hard==2 and not back.calm,"a broken fair save is mended: %s"%[back.fair])
	check(S._clean({}).hard==1 and S._clean({}).fair=={},"an old save opens")

# --- made by hand ------------------------------------------------------------------
const Crafts := preload("res://play/crafts.gd")
const Craft := preload("res://play/craft_data.gd")
const Secret := preload("res://play/secret_data.gd")

## The next finger moves at the craft table, read from its own glowing hint.
func _crafthand(b)->Array:
	var g:Dictionary=b.guide()
	if g.is_empty() or g.get("wait",false):return []
	var path:Array=g.path
	var out:=[["down",path[0]]]
	if g.has("hold"):
		for k in ceili(g.hold/.05):out.append(["wait",path[0]])
	for k in range(1,path.size()):
		var steps:=maxi(2,int((path[k]-path[k-1]).length()/.04))
		for j in steps:out.append(["move",path[k-1].lerp(path[k],(j+1.)/steps)])
	out.append(["up",path[-1]])
	return out

## Makes one thing with a finger. Returns the stars, or 0 when it never ended.
func _craft_it(b)->int:
	var got:=[0]
	b.finished.connect(func(n,_p):got[0]=n)
	b.set_process(false)
	var todo:=[]
	for f in 3000:
		if b.over:break
		if todo.is_empty():todo=_crafthand(b)
		if not todo.is_empty():
			var m:Array=todo.pop_front()
			if m[0]!="wait":_finger(b,Vector3(m[1].x,0,m[1].z),m[0])
		b.step(.05)
		if f%40==0:await process_frame
	return got[0]

func handmade(from:int,to:int)->void:
	var d:Dictionary=play.store.data
	for id:String in Craft.CRAFTS.keys().slice(from,to):
		for n in 5:
			var kind:="%s_%d"%[id,n]
			var had:int=d.made.size()
			sheet.open("make:"+kind)
			await frames(1)
			sheet.open("craftwork:"+kind)
			await frames(1)
			var b=sheet._board
			check(b!=null and b.kind==kind,"%s opens at the table"%kind)
			if b==null:continue
			if n==0: # wild tapping never breaks it and never finishes it
				for k in 60:
					var at:=Vector3(randf_range(-.5,.5),0,randf_range(-.4,.4))
					_finger(b,at,"down")
					_finger(b,at+Vector3(randf_range(-.2,.2),0,0),"move")
					_finger(b,at,"up")
					b.step(.03)
				check(not b.over,"%s is not done by poking"%kind)
			var stars:int=await _craft_it(b)
			check(stars==3 or n==0 and stars>0,"%s made with care gets three stars, got %d at step %d"%[kind,stars,b.at_step])
			await create_timer(1.5).timeout
			check(d.made.size()==had+1 and d.made[-1].k==kind and Craft.colours(d.made[-1].c),"%s lands on the shelf"%kind)
			check(play.store.has_wear("shared_hat","made_"+kind),"%s can be worn now"%kind)
			sheet.close()
			check(play.main.room.perched().is_empty(),"%s lets her go"%kind)
			await frames(1)
	d.made.clear()

func workshop()->void:
	var d:Dictionary=play.store.data
	d.made.clear()
	d.crafted.clear()
	for page in ["craft","craft:home","craft:paper","shelf","prints","mixing","stall","cook:secret","make:pottery_3","make:nothing_9","handmade:77","print:print_4","drawprint:bad","stallwork"]:
		sheet.open(page)
		await frames(2)
		check(sheet.visible and sheet._body.get_child_count()==1,"%s shows a page"%page)
	sheet.close()
	# Empty and one-food fallback must not build unparented menu Controls.
	var saved_pantry:Dictionary=d.pantry.duplicate()
	var saved_basket:Dictionary=d.basket.duplicate()
	for amount in [0,1]:
		d.pantry={} if amount==0 else {"pudding":1}
		d.basket={}
		await frames(3)
		var old_orphans=Node.get_orphan_node_ids()
		sheet.open("mixing")
		await frames(3)
		check(sheet.visible and sheet._body.get_child_count()==1 and sheet._title.text=="Secret pot","%d available foods keep the expected fallback page"%amount)
		sheet.close()
		await frames(3)
		check(Array(Node.get_orphan_node_ids()).all(func(oid):return oid in old_orphans),"%d available foods leave no orphan controls"%amount)
	d.pantry=saved_pantry
	d.basket=saved_basket
	check(not play.store.has_wear("shared_hat","made_crown_0"),"a crown is locked until it is made")
	main._character_model_requested("atelier_05")
	await create_timer(2.5).timeout
	for id:String in Craft.CRAFTS:
		play.shop.finish(id+"_1",["#112233","#445566","#778899"],2)
		var spot:=Craft.wear(id)
		if spot.is_empty():continue
		check(play.shop.wear(d.made.size()-1),"%s can be put on"%id)
		var look:Dictionary=main.room.get_character_design()
		if id=="print":check(look.shared.shared_print=="print_1" and play.store.has_print("print_1"),"stamped cloth becomes a print")
		else:
			check(look.shared.get(spot)=="made_%s_1"%id,"%s is worn"%id)
			check(look.dyes.values().has("#112233"),"%s keeps its colours when worn"%id)
	check(play.shop.rank()==2 and d.made.size()==20,"twenty things made: %s"%Craft.RANKS[play.shop.rank()])
	for i in 20:
		sheet.open("handmade:%d"%i)
		await frames(1)
	sheet.close()
	# Every made thing goes into the room and comes back to the shelf the same.
	while not d.made.is_empty():
		var m:Dictionary=d.made[0]
		check(play.shop.place(0,sheet),"%s goes in the room"%m.k)
		await frames(2)
		var body=play.toys.bodies[-1]
		var seen:={}
		for mesh:MeshInstance3D in body.find_children("*","MeshInstance3D",true,false):
			for k in mesh.mesh.get_surface_count():
				var mat:=mesh.get_surface_override_material(k) as StandardMaterial3D
				if mat:seen["#"+mat.albedo_color.to_html(false)]=true
		check(seen.has("#112233") or seen.has("#445566"),"%s wears its colours in the room"%m.k)
		play.keeps.tap(body)
		await frames(3)
		play.toys.paint(body,"#FF0000")
		check(body.get_meta("toy")[1]=="#FF0000,#445566,#778899,2","%s can be painted, stars stay"%m.k)
		var again:=Store._clean(JSON.parse_string(JSON.stringify(d)))
		check(again.worlds[main.world_save.get_active_id()].toys.size()==play.world().toys.size(),"%s is saved in the room"%m.k)
		if play.toys.bodies.size()>=8 or d.made.is_empty():break
	var out:int=play.toys.bodies.size()
	var left:int=d.made.size()
	play.toys.tidy()
	check(d.made.size()==left+out and play.toys.away.is_empty(),"tidying brings made things back to the shelf")
	# A drawing becomes cloth.
	sheet.open("drawprint:print_2")
	await frames(2)
	var p=sheet._body.get_child(0)
	p.image.fill(Color("#3366ff"))
	p.saved=false
	check(p.save(true)=="print_2" and main.room.get_character_design().shared.shared_print=="print_2","my own drawing is worn")
	check(main.room.get_atelier()._print_on().size()>0,"the drawing is on her clothes")
	var cloth:Texture2D=play.shop.Atelier.print_picture("print_2")
	check(cloth!=null and cloth.get_width()==256,"the cloth is a small square")
	play.store.drop_print("print_2")
	check(not play.store.has_print("print_2"),"a print can be thrown away")
	await frames(3)
	var saved:=Store._clean(JSON.parse_string(JSON.stringify(d)))
	check(saved.made==d.made and saved.crafted==d.crafted and saved.secrets==d.secrets,"the shelf is saved")
	check(Store._clean({"made":[{"k":"x"},7,{"k":"pottery_9","c":"red"},{"k":"pottery_1","c":"#FFFFFF,#FFFFFF,#FFFFFF,9"}],"crafted":[],"secrets":"no","sold":-4}).made.is_empty(),"a broken shelf is left out")

func secret_pot()->void:
	var d:Dictionary=play.store.data
	d.pantry.clear()
	d.basket.clear()
	check(Secret.LIST.size()==100,"a hundred secrets")
	var names:={}
	for id:String in Secret.LIST:
		names[Things.DISHES[id][0]]=true
		check(not play.life.knows(id),"%s starts as a secret"%id)
		var two:=[Secret.LIST[id][2],Secret.LIST[id][3]]
		for f in two:
			check(Things.DISHES.has(f) or Things.CROPS.has(f) or f=="fish","%s: %s is a real food"%[id,f])
			var path:String=Things.DIR+Crafts.food(f)+".scn"
			var ingredient:Node3D=play.piece(Crafts.food(f)) if ResourceLoader.exists(path) else null
			check(ingredient!=null and ingredient.find_children("*","MeshInstance3D",true,false).any(func(m):return m.mesh!=null and m.mesh.get_surface_count()>0),"%s has a shape"%f)
			if ingredient!=null:ingredient.free()
			play.store.add(d.pantry if Things.DISHES.has(f) else d.basket,f)
		check(play.shop.riddle(id).length()>8,"%s has a riddle"%id)
		var out:Array=play.shop.mix(two[1],two[0])
		check(out[0]==id and out[1] and play.life.knows(id) and d.pantry.get(id,0)==1,"%s comes out of the pot"%id)
		check(two.all(func(f):return play.shop.count(f)==0),"%s uses up both foods"%id)
		play.store.add(d.pantry,id,-1)
	check(names.size()==100 and d.secrets.size()==100,"all hundred can be found")
	d.secrets.clear()
	# At the table: one that works and one that does not.
	for pair in [["strawberry","mochi"],[Secret.LIST.cookie_milk[2],Secret.LIST.cookie_milk[3]]]:
		for f in pair:play.store.add(d.pantry if Things.DISHES.has(f) else d.basket,f)
		sheet.open("mixing")
		sheet.CraftPages.pot=pair.duplicate()
		sheet.open("mixwork")
		await frames(2)
		var works:=Secret.mix(pair[0],pair[1])
		check(await _craft_it(sheet._board)==3,"%s stirred"%[pair])
		await create_timer(1.5).timeout
		check(works!="" and d.secrets==[works] or works=="" and pair.all(func(f):return play.shop.count(f)==1),"%s gives %s"%[pair,"a secret" if works else "both foods back"])
	sheet.open("cook:secret")
	await frames(2)
	sheet.open("recipe:cookie_milk")
	await frames(2)
	sheet.close()
	d.pantry.clear()
	d.basket.clear()

func market()->void:
	var d:Dictionary=play.store.data
	d.made.clear()
	d.sold=0
	for id in ["plush_0","candle_2","card_1","pottery_4","bow_3"]:play.shop.finish(id,["#5F86C4","#FFFFFF","#EE5F7C"],3)
	for go in 2:
		var had:int=d.made.size()
		if had<3:for id in ["soap_0","ring_1","wood_2"]:play.shop.finish(id,["#5F86C4","#FFFFFF","#EE5F7C"],1)
		had=d.made.size()
		var hearts:int=d.hearts
		sheet.open("stallwork")
		var b=sheet._board
		# Guest GLBs arrive via a real background loader, not virtual gameplay
		# seconds. Wait for the existing queue contract without racing fast
		# fixed-fps host tests; still fail a genuinely missing guest.
		var deadline:=Time.get_ticks_msec()+20000
		while is_instance_valid(b) and b.line.size()<3 and Time.get_ticks_msec()<deadline:
			await process_frame
		check(is_instance_valid(b) and b.line.size()==3,"three neighbors line up")
		if not is_instance_valid(b) or b.line.size()!=3:
			sheet.close()
			return
		b.set_process(false)
		for f in 900:
			if b.over:break
			if b.wait<=0. and b.picked<0:
				var pick:=0
				for i in b.goods.size():
					if b.fits(b.goods[i])==(go==0):pick=i
				_finger(b,b.out[pick].position*Vector3(1,0,1),"down")
				_finger(b,b.paper.position*Vector3(1,0,1),"move")
				_finger(b,b.paper.position*Vector3(1,0,1),"up")
			elif b.picked>=0:
				_finger(b,Vector3(-.2,0,.1),"down")
				for k in 8:_finger(b,Vector3(.2 if k%2==0 else -.2,0,.1),"move")
				_finger(b,Vector3(-.2,0,.1),"up")
			b.step(.05)
			if f%10==0:await process_frame
		check(b.over and b.sold.size()==3,"three things sold")
		check(go==1 or b.sold.all(func(x):return x[1]),"the right thing is always on the table")
		await create_timer(1.6).timeout
		check(d.made.size()==had-3 and d.hearts>hearts and d.sold==3*(go+1),"sold things leave the shelf and hearts come in")
		sheet.close()
	check(play.shop.stall_rank()==1,"the stall grows")
	play.shop.finish("globe_0",["#5F86C4","#FFFFFF","#EE5F7C"],3)
	var f0:Dictionary=play.town.folk[0]
	sheet.open("gift:"+f0.id)
	await frames(2)
	sheet.close()
	var had_:int=d.made.size()
	check(play.town.gift(f0.id,"made:%d"%(had_-1)) and d.made.size()==had_-1,"a neighbor gets something handmade")
	play.town.leave()
	await frames(4)
	d.made.clear()

# --- v20: the wand, the secret rooms and the glimmers ------------------------------------
func magic_data()->void:
	var M:=preload("res://play/magic_data.gd")
	var T:=preload("res://play/town_data.gd")
	var Moves:=preload("res://scene/atelier_moves.gd")
	check(M.ROOMS.size()==20 and M.SPELLS.size()==20 and M.WANDS.size()==21,"magic sizes")
	var islands:={}
	for id in M.ROOMS:
		var r:Dictionary=M.ROOMS[id]
		islands[r.at]=true
		check(T.PLACES.has(r.at) and M.WANDS.has(r.wand) and M.home_of(r.wand)==id and M.room_of(r.at)==id,"%s links up"%id)
		check(not T.PLACES.has(id) and not r.clue.is_empty(),"%s has its own name and clue"%id)
		for n in ["secret_"+id,"tinydoor_"+id]+r.spots.map(func(row):return "nook_%s_%s"%[id,row[0]]):
			check(ResourceLoader.exists("res://assets/play/"+n+".scn") and ResourceLoader.exists("res://assets/play/"+n+".res"),"art "+n)
		for row in r.spots:
			var move:String=row[10]
			check(Moves.SEATS.has(move) if move.begins_with("seat_") else Moves.EMOTES.has(move) or Moves.IDLES.has(move),"%s %s move %s"%[id,row[0],move])
			check(play.PARTICLES.has(row[9]),"%s %s sparkle %s"%[id,row[0],row[9]])
			check(not row[11].has("dish") or play.Things.DISHES.has(row[11].dish),"%s %s dish"%[id,row[0]])
	check(islands.size()==20,"one tiny door on every island")
	for id in M.WANDS:check(ResourceLoader.exists("res://assets/play/wand_%s.scn"%id) and M.WANDS[id][3].size()==3,"wand "+id)
	var need:=0
	for id in M.SPELLS:
		check(play.PARTICLES.has(M.SPELLS[id][3]) and M.SPELLS[id][2]>=need and M.SPELLS[id][2]<=100,"spell "+id)
		need=M.SPELLS[id][2]
	for n in M.GLIMMERS:check(ResourceLoader.exists("res://assets/play/glimmer_%d.scn"%n),"glimmer %d"%n)
	for id in ["face","hat","boot","cloud","balloons"]:check(ResourceLoader.exists("res://assets/play/magic_%s.scn"%id),"spell piece "+id)
	var S=preload("res://play/play_store.gd")
	var old:Dictionary=S._clean({"doors":["sugarbowl","mars"],"glimmers":{"sugarbowl":99999,"whale":3,"x":4},"wand":{"id":"nope","spell":"big","tints":{"star":"#ff0000,#00ff00,#0000ff","honey":"bad","zz":"#ff0000,#00ff00,#0000ff"}}})
	check(old.doors==["sugarbowl"] and old.glimmers=={"sugarbowl":31,"whale":3},"magic save is cleaned %s %s"%[old.doors,old.glimmers])
	check(old.wand=={"id":"star","spell":"big","tints":{"star":"#ff0000,#00ff00,#0000ff"}},"wand save is cleaned %s"%[old.wand])
	check(S._clean({}).wand.id=="star" and S._clean({}).doors==[],"an old save gets a star wand")
	check(S._clean({"secrets":["cloud_soup"]}).secrets==S._clean({"secrets":["cloud_soup"],"doors":["whale"]}).secrets,"secret recipes and secret rooms stay apart")

func secret_rooms()->void:
	var M:=preload("res://play/magic_data.gd")
	var t:Node3D=play.town
	var g:Node3D=play.magic
	var room:Node3D=main.room
	main._switch_world(main.world_save.create_house("Secret test",{"active":0,"rooms":[play.House.furnished("Bedroom",0,0)]}))
	await frames(4)
	var before:String=JSON.stringify(main._capture_state())
	play.store.data.doors=[]
	play.store.data.glimmers={}
	play.store.data.wand.id="star"
	var places:int=play.store.data.places.size()
	for id in M.ROOMS:
		check(g.visit(id) and t.secret() and id in play.store.data.doors,"visit "+id)
		check(t.spots.size()==3 and t.folk.is_empty() and t.treasure.is_empty(),"%s has two things and a door"%id)
		check(t.spots.all(func(s):return not str(s.row[10]).begins_with("seat_") or s.seat!=null),"%s seats"%id)
		check(g.glimmers.size()==5,"%s hides five glimmers"%id)
		check(JSON.stringify(main._capture_state())==before,"a save from %s is the home room"%id)
		for s in t.spots:
			room.place(Vector2(1.,3.),PI)
			var half:=Vector2.ONE*(float(s.row[11].r)+.35) if s.row[3]=="orbit" else Vector2(maxf(s.row[7],.1),maxf(s.row[8],.1))*.5
			check(room.approach(t.to_global(s.home.origin),half,s.row[6],func():pass),"%s %s can be walked to"%[id,s.row[0]])
			room._clear_route()
			if s.row[0]=="out":continue
			t._start(s)
			for i in 12:
				t._run(s,.1)
			check(s.node.transform.is_finite() and play.hero().position.is_finite(),"%s %s moves"%[id,s.row[0]])
			s.go=0.
			room._clear_route()
			room.place(Vector2(1.,3.),PI)
		for c in g.glimmers.duplicate():
			check(room.set_character_target(Vector3(c.node.global_position.x,t.global_position.y,c.node.global_position.z)),"%s glimmer %d in reach"%[id,c.n])
			room._clear_route()
			g.catch_glimmer(c)
		check(g.glimmers.is_empty() and M.ROOMS[id].wand in g.wands() and g.wand()==M.ROOMS[id].wand,"%s gives its wand"%id)
		await frames(2)
		g.go_out()
		check(t.here==M.ROOMS[id].at and is_instance_valid(g.door),"%s leads back to its island"%id)
		await frames(1)
	check(g.total()==100 and g.spells().size()==20 and g.wands().size()==21,"all glimmers, spells and wands")
	g.visit("whale")
	check(g.glimmers.is_empty(),"caught glimmers stay caught")
	t.leave()
	await frames(3)
	check(JSON.stringify(main._capture_state())==before and not t.on(),"home is as it was")

# --- the sleepy garden and its dreams --------------------------------------------------
const Tale := preload("res://play/story_data.gd")
func story_data()->void:
	var art:=func(n:String)->bool:return ResourceLoader.exists("res://assets/play/%s.scn"%n)
	check(Tale.CHAPTERS.size()==20 and Tale.DREAMS.size()==20 and Tale.SONG.size()==20,"20 chapters and 20 dreams")
	check(Tale.GARDEN.spots.map(func(r):return r[0])==Tale.friends() or Tale.friends().all(func(f):return not Tale.row(f).is_empty()),"every friend has a place in the garden")
	var used:={}
	for id in Tale.CHAPTERS:
		var c:Array=Tale.CHAPTERS[id]
		check(art.call("nook_sleepygarden_"+id) and Tale.DREAMS.has(c[3]) and c[5].size()==3 and c[2].size()==2,"chapter "+id)
		used[c[3]]=true
		for t in c[2]:match t[0]:
			"bits":check(art.call("bit_"+t[1]) and t[2]<=5,"lost piece "+t[1])
			"spell":check(play.magic.Magic.SPELLS.has(t[1]) and play.magic.Magic.SPELLS[t[1]][2]==0,"a spell anyone has: "+t[1])
			"emote":check(Moves.EMOTES.has(t[1]),"emote "+t[1])
			"visit":check(play.town.Town.PLACES.has(t[1]),"place "+t[1])
			"snack":pass
			_:check(false,"unknown task "+t[0])
		var n:Node3D=play.piece("nook_sleepygarden_"+id)
		check(n.get_node_or_null("Asleep")!=null and n.get_node_or_null("Awake")!=null,id+" can sleep and wake")
		n.free()
	check(used.size()==20,"every dream belongs to somebody")
	for id in Tale.DREAMS:
		var o:Dictionary=Tale.DREAMS[id][6]
		for k in o.get("pick",[])+o.get("bump",[])+o.get("side",[])+o.get("friend",[])+o.get("pads",[])+[o.get("ride","gate"),o.get("hold","gate"),o.get("nest","gate"),o.get("big","gate")]:
			check(art.call("dream_"+k if Tale.PIECES.has(k) else k),id+" has its "+k)
	# A spoiled save still opens, and never wakes more than there are.
	var out:Dictionary=Store._clean({"story":{"woken":99,"done":["x"],"bits":-4},"dreams":{"pillow":9,"nope":3,"jelly":2}})
	check(out.story.woken==20 and out.story.done==[0,0] and out.story.bits==0,"story is cleaned: %s"%out.story)
	check(out.dreams=={"pillow":3,"jelly":2},"dreams are cleaned: %s"%out.dreams)
	check(Store._clean({"story":7,"dreams":[]}).story.woken==0,"an old save starts at chapter one")

func sleepy_garden()->void:
	var st:Node3D=play.story
	var d:Dictionary=play.store.data
	d.story={"woken":0,"done":[0,0],"bits":0}
	d.dreams={}
	var hearts:int=d.hearts
	check(st.visit() and st.here() and play.town.spots.size()==21,"the garden opens")
	await frames(4)
	check(not st.awake("pip") and st._zs.size()==20,"everybody sleeps")
	var shut:=[]
	for s in play.town.spots:
		if s.row[0]=="yawn":continue
		var a:=deg_to_rad(s.row[6])
		var free:=false
		for side in 4:
			for off in [.35,.5,.65,.8,1.,1.15]:
				var q:float=a+side*PI*.5
				free=free or play.town._open(Vector2(s.row[4],s.row[5])+Vector2(sin(q),cos(q))*(s.row[8 if side%2==0 else 7]*.5+off))
		if not free:shut.append(s.row[0])
	check(shut.is_empty(),"room to stand by each friend: %s"%[shut])
	for id in Tale.friends():
		check(st.now()==id,"chapter of "+id)
		var s:Dictionary=st.spot(id)
		var bits:int=st.tasks()[0][2]
		check(st.bits.size()==bits,"%s lost %d: %d"%[id,bits,st.bits.size()])
		check(st.bits.all(func(b):return play.town._open(b.at)),id+"'s pieces can be reached")
		check(st.dreamed(Tale.CHAPTERS[id][3],1)=="" and not st.awake(id),id+" does not wake before time")
		for b in st.bits.duplicate():st.touch(b)
		for k in 20:
			if st.bits.is_empty():break
			st.near(st.bits[0].node.global_position)
		check(st.done(0) and not st.all_done(),id+" has its pieces")
		var t:Array=st.tasks()[1]
		match t[0]:
			"snack":
				d.pantry={"omurice":1}
				st.help(1,"omurice")
				check(d.pantry.get("omurice",0)==0,"the dish is given")
			"visit":
				st.help(1)
				check(play.town.here==t[1],"she goes to "+t[1])
				st.visit()
			_:st.help(1)
		check(st.all_done(),"%s is ready after %s"%[id,t[0]])
		await frames(2)
		check(st.dreamed(Tale.CHAPTERS[id][3],2)==id and st.late==id and not st.awake(id),id+" stirs")
		st.rouse(id)
		for k in 900:
			if st.awake(id) and st.waking.is_empty():break
			await process_frame
		s=st.spot(id)
		check(st.awake(id) and s.node.get_node("Awake").visible and not s.node.get_node("Asleep").visible,id+" is awake")
	check(st.woken()==20 and st.now()=="" and st.tasks().is_empty() and st._song>=0. and st._zs.is_empty(),"the whole garden sings")
	check(d.hearts>hearts+200,"waking a garden pays: %d"%(d.hearts-hearts))
	check(st.dreams().size()==20,"all dreams are open")
	check(not st.meet(st.spot("pip")),"an awake friend plays along")
	st.visit()
	await frames(3)
	check(play.town.about().weather=="petals" and st._zs.is_empty(),"petals fall for good")
	play.magic.go_out()
	check(not play.town.on(),"the little door leads home")
	# A nap at home asks for a dream.
	st.nap()
	check(st._dreamy>0.,"a nap brings one")

func story_pages()->void:
	var d:Dictionary=play.store.data
	for n in [0,6,20]:
		d.story={"woken":n,"done":[0,0],"bits":0}
		for page in ["story","dreams","snack","chapter:"+Tale.friends()[mini(n,19)],"chapter:pip","dream:pillow","dream:parade","chapter:nobody","dreamplay:nope"]:
			main.hud.open_play(page)
			await frames(2)
			check(sheet.visible and sheet._board==null,"%s with %d awake"%[page,n])
	sheet.close()

func dreams(from:int,to:int)->void:
	var d:Dictionary=play.store.data
	d.story={"woken":20,"done":[0,0],"bits":0}
	for id in Tale.DREAMS.keys().slice(from,to):
		d.dreams.erase(id)
		main.hud.open_play("dreamplay:"+id)
		await frames(3)
		var b=sheet._board
		check(b!=null and "course" in b,id+" begins")
		if b==null:continue
		b.rng.seed=7
		check(main.room.perched()!="","Melody is in "+id)
		# A finger on the glass moves her.
		_finger(b,Vector3(.5,.5,0)*b.u,"down")
		await frames(2)
		_finger(b,Vector3(.5,.5,0)*b.u,"up")
		var stars:=[0]
		b.finished.connect(func(s,_p):stars[0]=s)
		Engine.time_scale=2.5
		var began:=Time.get_ticks_msec()
		while is_instance_valid(b) and not b.over and Time.get_ticks_msec()-began<90000:
			await process_frame
			if is_instance_valid(b) and b.ready_ and not b.over:b.bot()
		Engine.time_scale=1.
		check(is_instance_valid(b) and b.over,id+" comes to an end")
		print("DREAM %s: %d stars, %d of %d in %.0f s"%[id,stars[0],b.score[0],b.goal,(Time.get_ticks_msec()-began)*.0025])
		check(stars[0]>=2,"%s can be dreamed well: %d"%[id,stars[0]])
		await create_timer(1.6).timeout
		check(d.dreams.get(id,0)==stars[0],id+" keeps its stars")
		check(main.room.perched()=="" and main.rig.is_current(),id+" gives her back")
		sheet.close()
		await frames(2)

func _pose_of(t:Dictionary)->Array:return t.parts.map(func(p):return p.transform)
func spells()->void:
	var M:=preload("res://play/magic_data.gd")
	var g:Node3D=play.magic
	main._switch_world(main.world_save.create_house("Spell test",{"active":0,"rooms":[play.House.furnished("Bedroom",0,0)]}))
	await frames(4)
	play.store.data.glimmers={}
	check(g.spells().size()==6 and not g.ready_spell("dance") and not g.aiming,"locked spells stay locked: %d open"%g.spells().size())
	for id in M.ROOMS:play.store.data.glimmers[id]=31
	var before:String=JSON.stringify(main._capture_state())
	var id:String=play.rows()[0].id
	var node:Node3D=play.node_of(id)
	var chair:={"node":node,"parts":g._parts(node),"high":0.,"wide":0.,"who":"thing","id":id}
	check(not chair.parts.is_empty(),"furniture has something to move")
	g.set_process(false)
	for who in ["melody","thing"]:
		var t:Dictionary=g._body(play.hero(),play.tall()) if who=="melody" else chair
		for spell in M.SPELLS:
			var was:=_pose_of(t)
			var coats:Array=t.parts[0].find_children("*","MeshInstance3D",true,false).map(func(m):return m.material_overlay)
			check(g.cast(spell,t) and g.active.size()==1,"%s on %s"%[spell,who])
			var s:Dictionary=g.active[0]
			var changed:=false
			for i in 60:
				s.t+=s.long/61.
				g._move(s)
				if i%12==0:
					changed=changed or _pose_of(t)!=was or s.aura.get_child_count()>0 or not s.coat.is_empty()
					check(t.parts.all(func(p):return p.transform.is_finite() and p.transform.basis.determinant()>.001),"%s on %s keeps its shape"%[spell,who])
					check(s.bits.all(func(b):return b.transform.is_finite()),"%s on %s pieces"%[spell,who])
			check(changed,"%s on %s shows"%[spell,who])
			g.settle(t.node)
			check(_pose_of(t)==was and g.active.is_empty(),"%s on %s is undone"%[spell,who])
			check(t.parts[0].find_children("*","MeshInstance3D",true,false).map(func(m):return m.material_overlay)==coats,"%s on %s gives the paint back"%[spell,who])
		await frames(1)
	g.set_process(true)
	check(JSON.stringify(main._capture_state())==before,"spells never reach the saved room")
	# one at a time on a thing, and never too many
	g.cast("big",chair)
	g.cast("tiny",chair)
	check(g.active.size()==1 and g.has_spell(node,"tiny"),"a new spell replaces the old one")
	g.stop()
	check(g.active.is_empty() and not g.aiming,"stop ends everything")
	# tapping with the wand up
	check(g.ready_spell("float") and g.aiming and is_instance_valid(g._wand),"the wand comes up")
	main._request_view("third") if main.has_method("_request_view") else null
	await frames(10)
	var aim:Vector3=play.hero().global_position+Vector3(0,.6*play.tall(),0)
	var from:Vector3=main.rig.global_position
	check(play.tap(from,(aim-from).normalized()) and g.active.size()==1,"a tap casts it")
	check(not g.tap(from,Vector3.UP),"the sky is left alone")
	main._set_edit(true)
	await frames(2)
	check(not g.aiming and g.active.is_empty(),"arranging furniture ends the magic")
	main._set_edit(false)
	# it runs out by itself
	g.ready_spell("giggle")
	g.cast("giggle",chair)
	g.active[0].t=g.active[0].long-.01
	await frames(3)
	check(g.active.is_empty(),"spells wear off")
	g.put_away()
	# a room that goes away takes its spells along
	g.cast("gold",chair)
	main._switch_world(main.world_save.create_house("Spell test 2",{"active":0,"rooms":[play.House.furnished("Kitchen",0,0)]}))
	await frames(5)
	check(g.active.is_empty(),"no spell outlives its room")

func tiny_doors()->void:
	var M:=preload("res://play/magic_data.gd")
	var T:=preload("res://play/town_data.gd")
	var g:Node3D=play.magic
	var t:Node3D=play.town
	var room:Node3D=main.room
	for id in T.PLACES:
		t.visit(id)
		check(g.door_at!=Vector2.INF and is_instance_valid(g.door),"%s has a tiny door"%id)
		check(t.spots.all(func(s):return Vector2(s.node.position.x,s.node.position.z).distance_to(g.door_at)>.5),"%s door stands free"%id)
		room.place(Vector2(1.,3.),PI)
		check(room.approach(g.door.global_position,Vector2(.22,.18),g.door.rotation_degrees.y,func():pass),"%s door can be walked to"%id)
		room._clear_route()
		await frames(1)
	t.visit("cafe")
	var row:Array=g.things().filter(func(r):return r[0]=="tinydoor")[0]
	room.place(g.door_at+Vector2(.6,.6),0.)
	g.touch(row)
	for i in 200:
		await frames(1)
	check(t.here=="cafe","too big for the door")
	g.shrink_and_enter()
	check(g.tiny(),"she shrinks")
	await create_timer(1.6).timeout
	check(t.here==M.room_of("cafe") and not g.tiny(),"and goes in")
	var out:Dictionary=t.spots.filter(func(s):return s.row[0]=="out")[0]
	t._start(out)
	await create_timer(.8).timeout
	check(t.here=="cafe","the door leads out again")
	# Neighbor meshes arrive on a real threaded loader; virtual fixed-fps
	# time is not a CPU or I/O deadline. Wait for the actual first authored
	# Cafe neighbor instead of indexing an array that may still be empty.
	var expected_ids:Array=T.neighbors("cafe").filter(func(id):return id!=str(room.get_character_design().get("model","")))
	var expected_id:=str(expected_ids[0]) if not expected_ids.is_empty() else ""
	var deadline:=Time.get_ticks_msec()+20000
	var f:Dictionary=t.find_folk(expected_id)
	while f.is_empty() and Time.get_ticks_msec()<deadline:
		await frames(1)
		f=t.find_folk(expected_id)
	check(not f.is_empty() and is_instance_valid(f.get("node")) and t.here=="cafe","actual authored Cafe neighbor loads before the magic test")
	if f.is_empty() or not is_instance_valid(f.get("node")):
		t.leave()
		await frames(3)
		return
	# spells on neighbors and on things that are busy
	check(g.cast("jelly",g._body(f.node,play.tall(),"folk")),"a neighbor can be magic too")
	var s:Dictionary=t.spots[0]
	g.cast("big",{"node":s.node,"parts":g._parts(s.node),"high":0.,"wide":0.,"who":"thing","spot":s})
	t._start(s)
	check(not g.has_spell(s.node,"big"),"using a thing ends its spell")
	check(not g.cast("big",{"node":s.node,"parts":g._parts(s.node),"high":0.,"wide":0.,"who":"thing","spot":s}),"busy things wait")
	t.leave()
	await frames(3)
	check(g.active.is_empty() and g.things().is_empty(),"home has no island magic left")

func magic_pages()->void:
	var M:=preload("res://play/magic_data.gd")
	for full in [false,true]:
		play.store.data.doors=M.ROOMS.keys() if full else []
		play.store.data.glimmers={}
		if full:for id in M.ROOMS:play.store.data.glimmers[id]=31
		for p in ["magic","wands","secrets"]+M.WANDS.keys().map(func(w):return "wand:"+w)+M.ROOMS.keys().map(func(r):return "secretroom:"+r):
			sheet.open(p)
			await frames(1)
			check(sheet.visible,"page "+p)
	check(play.magic.Magic.SPELLS.keys().all(func(id):return ResourceLoader.exists("res://assets/play/%s.res"%sheet.MagicPages.SIGNS[id])),"every spell has a picture")
	sheet.close()
	play.magic.ready_spell("float")
	main.hud.play_pad.show_door()
	await frames(2)
	play.magic.put_away()

## The saved data must come back from a save exactly as the cheats left it.
func survives(what:String)->void:
	var plain:=func(d:Dictionary)->String:
		d=d.duplicate(true)
		for w in d.worlds.values():w.toys=w.toys.map(func(t):return t[0])
		for k in d.hidden:if d.hidden[k] is Array:d.hidden[k].sort()
		return JSON.stringify(d,"",true)
	var mine:String=plain.call(play.store.data)
	var back:String=plain.call(Store._clean(JSON.parse_string(JSON.stringify(play.store.data))))
	check(mine==back,what+" survives a save")

func dev_menu()->void:
	var d=play.dev
	play.store.data=Store._clean({"hearts":12,"sill":[{"c":"carrot","s":1,"w":5}]})
	check(not play.store.data.dev,"a new player has no dev menu")
	sheet.open("hub")
	await frames(2)
	check(not sheet.HUB.any(func(r):return r[1]=="dev") and sheet._hubs.search("dev").all(func(f):return f[1]!="dev") and sheet._hubs.search("cheat").all(func(f):return f[1]!="dev"),"and nothing gives it away")
	var tap:=InputEventMouseButton.new()
	tap.button_index=MOUSE_BUTTON_LEFT
	tap.pressed=true
	for i in 6:sheet._title.gui_input.emit(tap)
	check(sheet.page=="hub","six taps do nothing")
	sheet._title.gui_input.emit(tap)
	check(sheet.page=="dev" and sheet._title.text=="A tiny locked door","the seventh finds the door")
	for w in ["","mango","MANGO",d.KEY]:check(not d.unlock(w) and not d.open(),"a wrong word stays out")
	check(not FileAccess.get_file_as_string("res://play/dev.gd").contains("ma"+"ngo"),"the word is not in the code")
	d.data().dev=true
	d.make_point()
	survives("the dev mark")
	for id in d.UNLOCKS:
		d.give(id)
		check(d.have(id)[0]==d.have(id)[1],"all of "+id+" %s"%[d.have(id)])
		survives("unlocking "+id)
	for t in ["money","unlock","story","go","world","melody","chaos","info"]:
		sheet.open("dev:"+t)
		await frames(2)
		check(sheet._title.text=="Dev menu" and sheet._body.find_children("*","Button",true,false).size()>9,"tab "+t)
	for id in d.UNLOCKS:
		d.take(id)
		check(d.have(id)[0]==0,"none of "+id)
		survives("resetting "+id)
	# Press every button that stays in the menu, twice, so switches go back.
	for t in ["money","world","chaos","info"]:
		sheet.open("dev:"+t)
		await frames(1)
		var words:Array=sheet._body.find_children("*","Button",true,false).map(func(b):return b.text.get_slice(":",0))
		for w in words:
			if w in ["Hearts","Unlock","Story","Go to","World","Melody","Chaos","Info","Fireworks"] or w in ["Toy storm","Make a save point","Go back to it","Lock this menu"]:continue
			for twice in 2:
				for b in sheet._body.find_children("*","Button",true,false):
					if b.text.get_slice(":",0)==w:
						b.pressed.emit()
						break
				await frames(1)
			check(sheet.page=="dev:"+t,"%s, %s"%[t,w])
			if w=="x4":check(Engine.time_scale==4.,"game speed changes")
	survives("pressing everything")
	d.calm_down()
	await frames(2)
	check(Engine.time_scale==1. and d._twins.is_empty() and d._pets.is_empty() and play.hero().is_inside_tree() and main.room.zip==1.,"and everything calms down")
	# wake the chapters in order, tasks and all
	d.chapter(0)
	for n in d.Story.CHAPTERS.size():
		d.finish_tasks()
		check(play.story.all_done(),"chapter %d can be finished"%n)
		survives("chapter %d"%n)
		d.chapter(n+1)
	d.chapter(3)
	check(play.story.woken()==3,"chapters go back too")
	# free shopping
	play.store.free=true
	var spent:int=play.store.data.spent
	check(play.store.buy(play.store.missing()[0]) and play.store.data.spent==spent,"free means free")
	play.store.free=false
	# silly bodies
	sheet.close()
	for tall in [.25,5.]:
		d.size(tall)
		await frames(3)
		check(is_equal_approx(main.room._size,tall),"size %s"%tall)
	d.set_float(true)
	d.set_glow(true)
	d.parade(30)
	await frames(20)
	check(main.room.lift>.3 and d._pets.size()==30,"she floats, thirty pets dance")
	main.room.ghost=true
	check(main.room._slide(Vector2.ZERO,Vector2(.3,.3)).is_equal_approx(Vector2(.3,.3)),"and walks through things")
	d.toy_rain()
	check(play.world().toys.size()==play.toys.Things.TOYS_MAX,"toys everywhere")
	survives("a toy storm")
	d.calm_down()
	check(main.room.lift==0. and is_equal_approx(main.room._size,1.3),"back on the ground")
	check(play.town.visit("cafe",""),"town while cheating")
	await frames(3)
	d.give_all()
	survives("everything at once")
	check(d.to_point() and play.store.data.hearts==12 and play.store.data.owned.is_empty() and not play.town.on() and d.open(),"the save point brings it all back")
	d.lock()
	sheet.open("dev:money")
	await frames(1)
	check(sheet._title.text=="A tiny locked door" and not d.open(),"locked again")
	sheet.close()

## A small JPG with a phone's "this way up" note in it.
func sideways(image:Image,turn:int)->PackedByteArray:
	var b:=image.save_jpg_to_buffer(.95)
	var note:=PackedByteArray([0xFF,0xE1,0,34])+"Exif".to_ascii_buffer()+PackedByteArray([0,0,0x4D,0x4D,0,42,0,0,0,8,0,1,0x01,0x12,0,3,0,0,0,1,0,turn,0,0,0,0,0,0])
	return b.slice(0,2)+note+b.slice(2)

func frames_test()->void:
	var F:=preload("res://play/frame_data.gd")
	var P:=preload("res://play/photo_in.gd")
	check(F.STYLES.size()==24 and F.SHAPES.size()==6,"24 designs in 6 shapes")
	for id in F.STYLES:
		check(ResourceLoader.exists("res://assets/play/frame_%s_wide.res"%id),"picture of "+id)
		for form in F.SHAPES:
			var n:Node3D=load("res://assets/play/frame_%s_%s.scn"%[id,form]).instantiate()
			var tris:=0
			var dyed:={}
			for m in n.find_children("*","MeshInstance3D",true,false):
				for k in m.mesh.get_surface_count():
					var own:Material=m.mesh.surface_get_material(k)
					tris+=m.mesh.surface_get_array_index_len(k)/3
					if own is StandardMaterial3D and "#"+own.albedo_color.to_html(false).to_upper() in F.PARTS:dyed["#"+own.albedo_color.to_html(false).to_upper()]=1
			check(tris>3000 and tris<32000 and dyed.size()==3,"%s %s has %d triangles and %d colours to change"%[id,form,tris,dyed.size()])
			n.free()
	check(F.clean({"style":"x","shape":3,"size":[],"c":["red?",7],"zoom":"a","x":INF,"y":9,"turn":-1,"words":"w".repeat(90),"lights":1}).hash()!=0 and F.clean({}).hash()==F.fresh().hash(),"odd looks become a plain frame")
	# photos: every way up, every kind
	var pic:=Image.create(40,20,false,Image.FORMAT_RGB8)
	pic.fill(Color.BLUE)
	pic.fill_rect(Rect2i(0,0,10,20),Color.RED) # red on the left
	var red:=func(i:Image,x:float,y:float)->bool:return i.get_pixel(int(x*(i.get_width()-1)),int(y*(i.get_height()-1))).r>.6
	for spec in [[1,40,.05,.5],[2,40,.95,.5],[3,40,.95,.5],[4,40,.05,.5],[5,20,.5,.05],[6,20,.5,.05],[7,20,.5,.95],[8,20,.5,.95]]:
		var got:Dictionary=P.read(sideways(pic,spec[0]))
		check(got.image!=null and got.image.get_width()==spec[1] and red.call(got.image,spec[2],spec[3]),"photo the right way up, %d"%spec[0])
	check(P.read(pic.save_png_to_buffer()).image!=null and P.read(pic.save_webp_to_buffer()).image!=null,"png and webp too")
	for junk in [PackedByteArray(),"hello there, this is not a picture at all".to_ascii_buffer(),pic.save_jpg_to_buffer().slice(0,40)]:
		check(P.read(junk).image==null and P.read(junk).why!="","junk gets a reason, not a crash")
	var bomb:=pic.save_png_to_buffer()
	for i in 8:bomb[16+i]=[0,0,0x75,0x30,0,0,0x75,0x30][i]
	check(P.read(bomb).image==null,"a giant is refused before it is opened")
	var big:=Image.create(2400,1200,false,Image.FORMAT_RGB8)
	check(P.read(big.save_jpg_to_buffer()).image.get_width()==1600,"big photos become a good size")
	# a photo on the wall
	play.world().hung=[]
	sheet.open("frames")
	await frames(2)
	check(sheet.page=="frames" and sheet.HUB.any(func(r):return r[1]=="frames"),"frames are in the menu")
	var pages=sheet.FramePages.new(sheet)
	check(pages.take_in(sideways(big,6),-1),"a photo comes in")
	await frames(4)
	var h:Dictionary=play.world().hung[0]
	check(sheet.page=="framing:0" and h.look.shape=="tall" and h.file.ends_with(".jpg"),"and gets a tall frame: "+sheet.page)
	check(play.store.picture(h.file,true).get_height()==320 and play.store.gallery().has(h.file),"with a small copy for the gallery")
	check(not pages.take_in(PackedByteArray([1,2,3]),-1) and play.world().hung.size()==1,"a broken one does not")
	survives("a framed photo")
	for id in F.STYLES:
		for form in F.SHAPES:
			h.look=F.fresh(id,form)
			h.look.lights=true
			h.look.words="Me and my tiny best friend"
			play.reframed(0)
			play.refresh()
			check(play.decor.get_children().any(func(c):return c.has_meta("painting") and c.get_script()==preload("res://play/frame.gd")),"%s %s hangs"%[id,form])
		await frames(1)
	for t in sheet.FramePages.TABS:
		sheet._show_page("framing:0-"+t)
		await frames(1)
		var names:Array=sheet._body.find_children("*","Button",true,false).map(func(b):return b.accessibility_name)
		for w in names:
			if w in ["Take it down","See the room","A photo from my phone","From the gallery","Draw on this picture","Draw a new one"] or w in sheet.FramePages.TABS.values():continue
			for b in sheet._body.find_children("*","Button",true,false):
				if b.accessibility_name==w:
					b.pressed.emit()
					break
			await frames(1)
			check(sheet.page=="framing:0-"+t,"%s, %s"%[t,w])
	survives("pressing every frame button")
	# moving the picture behind the frame stays inside the picture
	h.look=F.fresh("daisy","heart")
	h.look.zoom=2.
	sheet._show_page("framing:0")
	await frames(1)
	var bench=sheet.FramePages.new(sheet)
	bench.at=0
	bench._stage=Node3D.new()
	root.add_child(bench._stage)
	bench._redraw()
	for by in [Vector2(5,5),Vector2(-9,-9)]:
		bench.slide(by)
		var see:=F.window(h.look,play._art_of(h.file).get_size())
		check(Rect2(-.001,-.001,1.002,1.002).encloses(see),"no edge ever shows")
	bench._stage.queue_free()
	# moving the frame stays on the wall
	for i in 60:play.nudge(0,Vector2(.3,.2),i%7==0)
	var foot:Rect2=main.placement.footprint
	check(h.at[1]<2.65 and h.at[0]>minf(foot.position.x,foot.position.y) and h.at[0]<maxf(foot.end.x,foot.end.y),"a frame never leaves its wall")
	# draw on the photo
	h.look.turn=1
	h.look.words="Us"
	var was:String=h.file
	sheet._show_page("framing:0-picture")
	sheet.open("paint:0-over")
	await frames(2)
	var easel=sheet._body.find_children("*","",true,false).filter(func(c):return c.get_script()==preload("res://ui/play/painter.gd"))[0]
	check(easel.under!=null and easel.area.x==640,"the photo lies under the easel, turned")
	easel.ink=Color.GREEN
	easel.wide=52
	easel.dab(Vector2(easel.area)*.5)
	var done:Image=easel.finished()
	check(done.get_size()==easel.under.get_size() and done.get_pixel(done.get_width()/2,done.get_height()/2).g>.9 and done.get_pixel(5,5).g<.2,"drawn on, as sharp as before")
	easel.brush="eraser"
	easel.dab(Vector2(easel.area)*.5)
	check(easel.image.get_pixel(easel.area.x/2,easel.area.y/2).a<.01,"the eraser brings the photo back")
	await create_timer(.05).timeout
	easel.saved=false
	easel.save(true)
	await frames(3)
	check(h.file!=was and h.look.turn==0 and h.look.words=="Us" and sheet.page=="framing:0-picture","the same frame, the new picture")
	check(play.store.gallery().has(was),"and the first photo is still there")
	sheet.open("paint:0-new")
	await frames(1)
	easel=sheet._body.find_children("*","",true,false).filter(func(c):return c.get_script()==preload("res://ui/play/painter.gd"))[0]
	check(easel.under==null and absf(float(easel.area.x)/easel.area.y-F.extent(h.look).x/F.extent(h.look).y)<.02,"a new sheet fits the frame")
	easel.fill(Vector2i(3,3))
	sheet.close()
	# pictures from before frames keep the look they had
	var old:=Store._clean({"worlds":{"w":{"hung":[{"file":"a.png","at":[0,1]}]}}})
	check(not old.worlds.w.hung[0].has("look"),"old paintings stay as they were")
	play.store.drop_picture(h.file)
	check(play.world().hung.is_empty(),"throwing a picture away takes its frame down")

# --- bar, cafe, potions, clinic, waters -------------------------------------------------
const Brew := preload("res://play/brew_data.gd")
const Town := preload("res://play/town_data.gd")
func _brew_home(name_:String)->void:
	check(main._switch_world(main.world_save.create_house(name_,{"active":0,"rooms":[House.furnished("Kitchen",0,0)]})),name_+" opens")
	await frames(4)

func brew_data()->void:
	var n:={}
	var mixes:={}
	var effects:={}
	for id in Brew.LIST:
		var d:Dictionary=Brew.LIST[id]
		n[d.station]=int(n.get(d.station,0))+1
		var mix:Array=d.mix.duplicate()
		mix.sort()
		var k:="%s:%s"%[d.station,mix]
		check(mix.size()==3 and mix.all(func(i):return Brew.SHELF[d.station].has(i)),id+" uses what is on the shelf")
		check(not mixes.has(k),"%s is mixed like no other"%id)
		mixes[k]=id
		check(not effects.has(str(d.fx)),"%s has its own effect"%id)
		effects[str(d.fx)]=id
		check(Brew.match_(d.station,[mix[2],mix[0],mix[1]])==id,id+" comes out in any order")
		check(not "<" in Brew.says(d.fx) and Things.DISHES.has(id),id+" says what it does")
	check(n.bar>=80 and n.cafe>=40 and n.potion>=40 and n.remedy>=60,"drinks %s"%n)
	check(Brew.dishes().size()-Brew.LIST.size()>=60,"60 new things to cook")
	for w in Brew.WATERS:check(Things.FISH.keys().filter(func(f):return Things.water(f)==w).size()>=7,w+" has its own fish")
	for c in Brew.charms():
		var charm:Node=load("res://assets/play/tool_charm_%s.scn"%c).instantiate()
		check(not charm.find_children("*","MeshInstance3D",true,false).is_empty(),"charm "+c)
		charm.free()
	for s in Brew.SHELF:
		for i in Brew.SHELF[s]:check(ResourceLoader.exists("res://assets/play/tool_charm_%s.scn"%Brew.SHELF[s][i][2]),"charm on "+i)
	# A save from before, and a broken one.
	var old:Dictionary=Store._clean({})
	check(not old.free_cook and old.cured.is_empty() and old.bait=="bread","old saves open")
	old=Store._clean({"free_cook":"yes","cured":{"nope":3},"fishlen":{"honey_koi":1e20,"x":2},"loot":[],"bait":7})
	check(not old.free_cook and old.cured.is_empty() and old.loot.is_empty() and old.bait=="bread","bad saves are cleaned")

## A patient robot with one finger. Returns the stars.
func _brew_it(b,mix:Array)->int:
	var got:=[0]
	b.finished.connect(func(st:int,_p:int):got[0]=st)
	for i in 900: # a guest walks in on real time
		if b.phase not in ["arrive"]:break
		b.step(1./30.)
		await process_frame
	for c in b.clues:_tap(b,c.node.position)
	for id in mix:
		check(b.phase=="pour","%s: ready to pour, not %s"%[b.goal,b.phase])
		_finger(b,b.jar_of(id).node.position+Vector3(0,.05,0),"down")
		if b.held<0 or b.jars[b.held].id!=id:
			check(false,"%s: the finger finds %s"%[b.station,id])
			return 0
		for i in 200:
			b.step(1./30.)
			if b.amount>=.79:break
		_finger(b,Vector3.ZERO,"up")
		for i in 14:b.step(1./30.)
	check(b.phase=="work","%s: all in, now %s"%[mix,b.phase])
	for i in 1500:
		if b.phase!="work":break
		match b._way:
			"shake":
				if i==0:_finger(b,b.POT,"down")
				_finger(b,b.POT+Vector3(.1 if i/3%2 else -.1,0,0),"move")
			"stir":
				var at:Vector3=b.POT+Vector3(sin(i*.35),0,cos(i*.35))*.12
				_finger(b,at,"down" if i==0 else "move")
			"froth":
				if b._down!=(b._foam<.70):_finger(b,b.POT,"down" if b._foam<.70 else "up")
			"boil":
				for x in b.bubbles:
					if x.life>0. and x.life<1.5:
						_tap(b,x.node.position)
						break
			"grind":
				if absf(b._ring())<.04:_tap(b,b.POT)
		b.step(1./30.)
	check(b.phase!="work","%s: %s ends"%[mix,b._way])
	for i in 300:
		if b.over:break
		b.step(1./30.)
	check(b.over,"%s is done"%b.station)
	return got[0]

func _tap(b,at:Vector3)->void:
	_finger(b,at,"down")
	_finger(b,at,"up")

func brew_tables(stations:Array)->void:
	await _brew_home("Bar "+stations[0])
	main.hud.open_play("kitchen")
	for s in stations:
		for id in Brew.of(s):
			sheet._show_page("brewing:"+id)
			await process_frame
			var b=sheet._board
			check(b!=null and b.jars.size()==Brew.SHELF[s].size(),id+" on the table")
			var got:int=await _brew_it(b,Brew.LIST[id].mix)
			check(got==3 and b.result==id,"%s comes out with %d stars"%[id,got])
	# A wrong jar is refused, a peek is taken back, and nobody is stuck.
	var first:String=Brew.of(stations[0])[0]
	sheet._show_page("brewing:"+first)
	await process_frame
	var b=sheet._board
	var wrong:String=Brew.SHELF[b.station].keys().filter(func(i):return i not in Brew.LIST[first].mix)[0]
	_finger(b,b.jar_of(wrong).node.position+Vector3(0,.05,0),"down")
	check(b.held<0,"a wrong jar stays shut")
	_finger(b,Vector3.ZERO,"up")
	_finger(b,b.jar_of(Brew.LIST[first].mix[0]).node.position+Vector3(0,.05,0),"down")
	_finger(b,Vector3.ZERO,"up")
	check(b.poured.is_empty() and b.layers.is_empty() and b.phase=="pour","a peek is taken back")
	# Mixed by guess: one that exists, one that does not.
	sheet._show_page("brewing:"+stations[0])
	await process_frame
	check(await _brew_it(sheet._board,Brew.LIST[first].mix)==3 and sheet._board.result==first,"found by guessing")
	var keys:Array=Brew.SHELF[stations[0]].keys()
	var odd:=[]
	for i in keys.size()-2:
		if odd.is_empty() and Brew.match_(stations[0],keys.slice(i,i+3))=="":odd=keys.slice(i,i+3)
	sheet._show_page("brewing:"+stations[0])
	await process_frame
	check(await _brew_it(sheet._board,odd)==1 and sheet._board.result=="","an oopsie gets one star")
	await create_timer(1.6).timeout
	check(sheet._title.text=="Oopsie!","and a hint")
	sheet.close()
	await frames(2)
	check(main.rig.is_current() and main.room.perched()=="","the room is hers again")

func brew_pages()->void:
	main.hud.open_play("kitchen")

	for p in ["brew:bar","brew:cafe","brew:potion","clinic","clinic:all","herbs","blend:cherry_kiss","blend:nope","recipe:cherry_kiss","fish","album","album:sea","album:loot","brewing:nope","heal:nope"]:
		sheet._show_page(p)
		await frames(2)
		check(sheet.visible and sheet._body.get_child_count()==1,p+" shows")
	var d:Dictionary=play.store.data
	# Cooking without the garden.
	d.basket={}
	check(play.lacking("sushi").size()>0,"sushi wants things")
	sheet._show_page("cook:meal")
	sheet._free_cook("meal")
	check(d.free_cook and play.lacking("sushi").is_empty(),"the toggle skips them")
	play.cooked("sushi",3)
	check(d.basket.is_empty() and d.pantry.sushi>=1,"and takes nothing")
	check(Store._clean(d).free_cook,"the toggle is saved")
	sheet._free_cook("meal")
	check(play.lacking("sushi").size()>0,"and back")
	sheet.close()
	# Every drink lets go of her again, exactly as she was.
	var t:Dictionary=play.magic.targets()[0]
	var was:Array=t.parts.map(func(p):return p.transform)
	for id in Brew.LIST:
		d.pantry[id]=1
		play.eat(id)
		check(play.magic.active.any(func(s):return s.spell=="sip"),id+" does something")
		for i in 12:play.magic._process(1./20.)
		for p in t.parts:check(p.transform.is_finite(),id+" stays finite")
		play.magic.settle(t.node)
		for i in t.parts.size():check(t.parts[i].transform.is_equal_approx(was[i]),id+" gives her back")
		check(not d.pantry.has(id),id+" is drunk")
	for i in 30:await process_frame
	check(play.magic.active.is_empty(),"nothing is left behind")

func clinic()->void:
	await _brew_home("Clinic")
	main.hud.open_play("kitchen")

	var pages_=sheet.BrewPages.new(sheet)
	check(pages_.waiting().size()==4,"four in the waiting room")
	var n:=0
	for id in Brew.of("remedy"):
		sheet._show_page("heal:"+id)
		await process_frame
		var b=sheet._board
		var guest_:String=b.patient
		check(Town.NEIGHBORS.has(guest_),id+" has a patient")
		if n>=5: # five real visits, the rest without the long walk
			b._meet()
		var bond:int=play.town.points(guest_)
		var got:int=await _brew_it(b,Brew.LIST[id].mix)
		check(got==3 and b.result==id,"%s cured with %d stars"%[Brew.LIST[id].ill,got])
		if n<5:
			check(is_instance_valid(b.guest),guest_+" came in")
			await create_timer(1.8).timeout
			check(play.store.data.cured.get(id,0)==1 and play.town.points(guest_)==bond+4,"cured, and a better friend")
			check(sheet._title.text=="All better!","says so")
		n+=1
	# Wrong herb, then home again.
	var id:String=Brew.of("remedy")[0]
	sheet._show_page("heal:"+id)
	await process_frame
	var b=sheet._board
	b._meet()
	for c in b.clues:_tap(b,c.node.position)
	check(b.phase=="pour","three clues, then herbs")
	var wrong:String=Brew.SHELF.remedy.keys().filter(func(i):return i not in Brew.LIST[id].mix)[0]
	_finger(b,b.jar_of(wrong).node.position+Vector3(0,.05,0),"down")
	check(b.held<0 and b.marks.size()==1,"the wrong herb is refused")
	sheet.close()
	await frames(2)
	check(main.rig.is_current() and main.room.perched()=="","the clinic closes")
	check(play.magic.active.is_empty(),"and takes its magic along")

func waters()->void:
	main.hud.open_play("kitchen")

	var d:Dictionary=play.store.data
	d.hearts=500
	for w in Brew.WATERS:
		for bait in Brew.BAITS:
			d.bait=bait
			var purse:int=play.store.purse()
			sheet._show_page("fish:"+w)
			await process_frame
			check(play.store.purse()==purse-Brew.BAITS[bait][2],"%s costs what it says"%bait)
			var b=sheet._board
			check(b!=null and b.where==w and b.swimmers.size()==5,w+" has swimmers")
			var loot:=0
			for i in 200:
				var f:String=b.pick()
				if f.begins_with("*"):loot+=1
				else:check(Things.water(f)==w,f+" lives in "+w)
			check(loot>50 if bait=="magnet" else loot<40,"%s: %d treasures"%[bait,loot])
			for turn in 2:
				for i in 10:b.step(1./30.)
				_tap(b,Vector3(.1,0,.1))
				for i in 2000:
					b.step(1./30.)
					if b.state=="bite":_finger(b,Vector3(.1,0,.1),"down")
					elif b.state=="reel" and b.held==b.tug:_finger(b,Vector3(.1,0,.1),"up" if b.tug else "down")
					elif b.state in ["got","lost"]:break
				check(b.state=="got","%s with %s: %s"%[w,bait,b.state])
				_finger(b,Vector3.ZERO,"up")
				for i in 10:b.step(1./30.)
	check(d.fishlen.size()>5 and d.loot.size()>1,"%d lengths, %d treasures"%[d.fishlen.size(),d.loot.size()])
	check(Store._clean(d).fishlen==d.fishlen and Store._clean(d).loot==d.loot,"kept in the save")
	d.hearts=0
	d.spent=0
	d.bait="magnet"
	sheet._show_page("fish:pond")
	check(d.bait=="bread" and sheet._board!=null,"no hearts, still fishing")
	sheet.close()
	await frames(2)

## Nobody floats over her bed any more.
func naps()->void:
	check(main._switch_world(main.world_save.create_house("Naps",Houses.plan("library"))),"library opens")
	await frames(4)
	for r in main.cottage.rooms.size():
		main.go_to_room(r)
		await create_timer(1.3).timeout
		for row in play.rows():
			for act in play.actions(row):
				if str(act[3])!="lie":continue
				for size in ["small","cozy","big"]:
					main.room.set_character_size(size)
					play.use(row,act)
					for i in 300:
						await process_frame
						if main.room.perched()!="":break
					await create_timer(1.1).timeout
					var spot:Dictionary=main.room._perch
					var what:="%s on %s"%[size,row.catalog]
					check(spot.has("lean") and main.room._visual.global_transform.is_finite(),what+" lies down")
					var gaps:=[]
					var tall:float=main.room.get_tall()
					for p in main.room.BACK:
						var z:float=(main.room.LIE-p[0]*cos(spot.lean)+p[1]*sin(spot.lean))*tall
						gaps.append(spot.rise+(p[0]*sin(spot.lean)-p[1]*cos(spot.lean))*tall-(float(spot.bed.call(z))-spot.seat))
					check(gaps[0]<.10*tall and gaps.min()>-.05*tall and gaps.min()<.01,"%s rests: %s"%[what,gaps])
					main.room.unperch()
