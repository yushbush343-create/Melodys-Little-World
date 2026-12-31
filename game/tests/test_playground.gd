extends SceneTree
## Every furniture action, recipe, crop, game, page and house, on the real scene.
const Things := preload("res://play/things.gd")
const Store := preload("res://play/play_store.gd")
const Games := preload("res://play/games.gd")
const Kitchen := preload("res://play/kitchen.gd")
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
		for s in Things.DISHES[id][3]:check(Kitchen.STEP_NAMES.has(s),"step "+s)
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
	for id in Kitchen.STEP_NAMES:all["step "+id]=Kitchen.step_for(id)
	for k in Kitchen.Clean.LOOKS:
		var c:=Kitchen.Clean.new()
		c.kind=k
		all["clean "+k]=c
	for id in all:
		var b=all[id]
		b.rng.seed=7
		var got:=[0]
		b.finished.connect(func(s,_p):got[0]=s)
		b.begin()
		var p:=Vector2(300,150)
		for i in 9000:
			if b.over:break
			if id.begins_with("clean") or id=="step mix" or id=="step roll":
				var q:=Vector2(300+sin(i*.13)*230,160+cos(i*.17)*100)
				if id=="step mix":q=Vector2(300,160)+Vector2.from_angle(i*.3)*60
				if i==0:b.press(q)
				b.drag(q,q-p)
				p=q
			elif id=="slide":
				b.tiles=[0,1,2,3,4,5,6,8,7]
				b.press(b.at(8).get_center())
			elif id=="maze":
				_solve(b)
			elif id=="stars":b.press(b.dots()[b.step_]) if b.shine<=0. else null
			elif id=="swap":
				if b.busy<=0. and b.possible():
					var pair:Array=b.some_swap()
					b.swap(Vector2i(pair[0]%b.COLS,pair[0]/b.COLS),Vector2i(pair[1]%b.COLS,pair[1]/b.COLS))
			elif id=="step top":b.press(b.spots[mini(7,b.laid.size())][0])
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
	var pond:=Kitchen.Pond.new()
	var fish:=[]
	pond.caught.connect(func(id):fish.append(id))
	pond.begin()
	for i in 12000:
		if pond.state in ["idle","got","lost","bite"]:pond.press(Vector2.ZERO)
		if pond.state=="reel":pond.held=pond.net<pond.spot
		pond.tick(1./30.)
		if fish.size()>=3:break
	check(fish.size()>=3 and fish.all(func(f):return Things.FISH.has(f)),"fish can be caught")
	pond.free()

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
	var list:=["hub","cook:drink","cook:bake","cook:meal","cook:sweet","recipe:hot_cocoa","recipe:sushi","pantry","garden","fish","album","chores","arcade","piano","notebook","paint","gallery","photo","time","mail","houses","wishes","kept"]
	for id in Games.LIST:list.append("game:"+id)
	for k in Kitchen.Clean.LOOKS:list.append("clean:"+k)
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
				if a[2] in ["pose","move","find","wish","water","toggle"]:
					play.use(row,a)
					# Skip the walk: arrive at once.
					var arrive:Callable=main.room._arrive
					main.room._arrive=Callable()
					if arrive.is_valid():arrive.call()
					if a[2]=="pose":
						check(main.room.perched()==a[3],"%s %s"%[row.catalog,a[0]])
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
