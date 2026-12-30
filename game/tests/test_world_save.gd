extends SceneTree
## Test files always live in newly allocated user://world-save-qa-<pid>.
const Store = preload("res://core/world_save.gd")
const Legacy = preload("res://core/local_save.gd")
var root_path: String
var checks := 0
var failed := 0
var _serial := 0

func _initialize() -> void: _run.call_deferred()

func ck(ok: bool, title: String) -> void:
	checks+=1
	if not ok:
		failed+=1
		printerr("WORLD_SAVE FAIL: ",title)

func store() -> RefCounted:
	_serial+=1
	return Store.new(root_path.path_join("case_"+str(_serial)),root_path.path_join("absent.json"))

func reopen(s: RefCounted) -> RefCounted:
	return Store.new(s._root,s._legacy_path)

func put(path: String, text: String) -> void:
	var f:=FileAccess.open(path,FileAccess.WRITE)
	assert(f!=null)
	assert(f.store_string(text))
	f.close()

func item(i: int) -> Dictionary:
	return {"id":"i_"+str(i),"catalog":"berry_cushion","x":float(i%12)*.4-2.0,"y":.045,
		"z":float(i/12)*.1,"yaw":float(i%4)*90.0,"scale":1.0,"variant":i%4,
		"support":"floor","group":"sample_group","state":false}

func many(count: int) -> Dictionary:
	var result:=Store.default_state()
	result.style="clay"
	result.playing=true
	result.settings.preset="custom"
	result.settings.fps=30
	result.settings.scale=.65
	result.settings.volume=.35
	result.settings.audio=false
	result.favorites=["berry_cushion","ribbon_stool"]
	for i in count:
		result.layout.append(item(i))
	return result

func equivalent(a: Variant,b: Variant) -> bool:
	if a is Array and b is Array:
		if a.size()!=b.size(): return false
		for i in a.size():
			if not equivalent(a[i],b[i]): return false
		return true
	if a is Dictionary and b is Dictionary:
		if a.size()!=b.size(): return false
		for key in a:
			if not b.has(key) or not equivalent(a[key],b[key]): return false
		return true
	if a is float and b is float:
		return absf(a-b)<0.000000001
	return typeof(a)==typeof(b) and a==b

func payload(s: RefCounted,id: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(s._base(id)))

func _run():
	root_path=ProjectSettings.globalize_path("user://world-save-qa-"+str(OS.get_process_id()))
	if DirAccess.dir_exists_absolute(root_path):
		ck(false,"test directory must not already exist")
		finish()
		return
	assert(DirAccess.make_dir_recursive_absolute(root_path)==OK)
	var s:=store()
	var a: String=s.get_active_id()
	ck(not a.is_empty() and s.last_status=="created","boot creates a durable empty first world")
	ck(s.list_worlds().size()==1,"one slot initially")
	ck(s.load_world(a)==Store.default_state(),"default state exact")
	var b: String=s.create_world("Strawberry café 🍓")
	var blank:=Store.default_state()
	blank.template="blank"
	ck(not b.is_empty() and b!=a,"unique new world ID")
	ck(s.list_worlds().size()==2 and s.get_active_id()==a,"create does not change active or overwrite first")
	ck(s.select_world(b) and reopen(s).get_active_id()==b,"active selection survives reopen")
	ck(s.rename_world(b,"My cosy workshop"),"rename stable world")
	ck(s.get_active_id()==b and s.load_world(b)==blank,"rename changes metadata not identity/state")
	ck(reopen(s).list_worlds().any(func(w):return w.id==b and w.name=="My cosy workshop"),"renamed metadata persisted")
	var big:=many(128)
	big.layout[1].support="wall_back"
	big.layout[2].support=big.layout[1].id
	big.layout[3].support=big.layout[2].id
	big.layout[2].y=.8
	big.layout[3].y=.9
	big.template="blank"
	ck(s.save_world(a,big),"128 entries and stacked supports save")
	ck(equivalent(s.load_world(a),big),"128 entry typed roundtrip")
	ck(equivalent(reopen(s).load_world(a),big),"large world exact after reopen")
	ck(s.load_world(b)==blank,"second world remains independent")
	var full:=many(Store.MAX_ITEMS)
	ck(s.save_world(a,full) and equivalent(s.load_world(a),full),"entire technical placement capacity works")
	ck(not s.save_world(a,many(Store.MAX_ITEMS+1)) and s.last_status=="invalid_state","technical bounds rejected safely")
	ck(equivalent(s.load_world(a),full),"refused huge layout preserves original")
	var bad:=big.duplicate(true)
	bad.layout[1].id=bad.layout[0].id
	ck(not s.save_world(a,bad),"duplicate IDs denied")
	bad=big.duplicate(true);bad.layout[1].support="not_present"
	ck(not s.save_world(a,bad),"dangling support denied")
	bad=big.duplicate(true);bad.layout[1].support=bad.layout[2].id
	ck(not s.save_world(a,bad),"support cycle denied")
	bad=big.duplicate(true);bad.layout[1].support=bad.layout[1].id
	ck(not s.save_world(a,bad),"self support denied")
	bad=big.duplicate(true);bad.layout[0].id="../evil"
	ck(not s.save_world(a,bad),"instance traversal denied")
	bad=big.duplicate(true);bad.layout[0].x=INF
	ck(not s.save_world(a,bad),"nonfinite coordinates denied")
	bad=big.duplicate(true);bad.layout[0].state=1
	ck(not s.save_world(a,bad),"non-boolean interactive state denied")
	bad=big.duplicate(true);bad.layout[0].variant=1.5
	ck(not s.save_world(a,bad),"fractional variant denied")
	bad=big.duplicate(true);bad.layout[0].scale=0.01
	ck(not s.save_world(a,bad),"unsafe scale denied")
	bad=big.duplicate(true);bad.favorites.append(bad.favorites[0])
	ck(not s.save_world(a,bad),"duplicate favorites denied")
	bad=big.duplicate(true);bad.style="unsupported"
	ck(not s.save_world(a,bad),"unknown visual style denied")
	bad=big.duplicate(true);bad.settings.volume=NAN
	ck(not s.save_world(a,bad),"bad setting denied")
	ck(not s.select_world("../escape") and s.load_world("../escape").is_empty() and not s.rename_world("../escape","x") and not s.save_world("../escape",big),"slot traversal denied by every operation")
	ck(s.create_world("  ").is_empty() and not s.rename_world(a,"x".repeat(49)),"invalid display names denied")
	ck(s.create_world("Bad template","invalid").is_empty(),"invalid template denied")
	var f_id: String=s.create_world("Furnished world","furnished")
	ck(s.load_world(f_id).template=="furnished","explicit furnished template")
	var fixture:=payload(s,f_id)
	fixture.version=2
	fixture.state.erase("template")
	put(s._base(f_id),JSON.stringify(fixture))
	ck(s.load_world(f_id).template=="furnished","older v2 fixture without template restored as furnished")
	ck(s.create_world("Name\nwith newline").is_empty(),"control character name denied")
	# Corrupt primary recovers prior good snapshot, never moves corruption over backup.
	ck(s.save_world(a,big),"prepare recovery primary")
	put(s._base(a),"{\"version\":")
	ck(equivalent(s.load_world(a),full) and s.last_status=="recovered_backup","truncated slot recovers prior known good state")
	ck(s.save_world(a,big),"save after backup recovery")
	put(s._base(a),"broken")
	ck(equivalent(s.load_world(a),full) and s.last_status=="recovered_backup","backup not replaced by corrupt data")
	# Wrong slot payload copied into another slot must not alias original.
	var x:=store()
	var xid: String=x.get_active_id()
	var yid: String=x.create_world("Another world")
	put(x._base(yid),FileAccess.get_file_as_string(x._base(xid)))
	ck(x.load_world(yid).is_empty() and x.last_status=="invalid","payload id pinned to filename")
	ck(x.load_world(xid)==Store.default_state(),"source slot not affected")
	# Future schema main never downgraded even with older backup.
	x=store(); xid=x.get_active_id(); ck(x.save_world(xid,big),"prepare future fixture")
	var d:=payload(x,xid);d.version=99
	put(x._base(xid),JSON.stringify(d))
	var raw:=FileAccess.get_file_as_string(x._base(xid))
	ck(x.load_world(xid).is_empty() and x.last_status=="unsupported_version","future world refuses load")
	ck(not x.save_world(xid,full) and not x.rename_world(xid,"New") and FileAccess.get_file_as_string(x._base(xid))==raw,"future world protected from overwrite")
	ck(reopen(x).get_active_id().is_empty(),"unsupported active does not silently select another slot")
	# Staging and rotation failures: last known good primary survives.
	x=store();xid=x.get_active_id()
	ck(DirAccess.make_dir_absolute(x._base(xid)+".tmp")==OK,"fixture staging path is directory")
	ck(not x.save_world(xid,big) and x.last_status=="write_failed","failed temp open surfaced")
	ck(x.load_world(xid)==Store.default_state(),"last primary survives staging failure")
	ck(DirAccess.remove_absolute(x._base(xid)+".tmp")==OK,"fixture cleanup")
	ck(DirAccess.make_dir_absolute(x._base(xid)+".bak")==OK,"fixture backup path is directory")
	ck(not x.save_world(xid,big) and x.last_status=="write_failed","failed backup rotation surfaced")
	ck(x.load_world(xid)==Store.default_state(),"last primary survives rotation error")
	# Disrupted new-slot write: only temp available; recovered first save.
	x=store();xid=x.get_active_id()
	ck(DirAccess.rename_absolute(x._base(xid),x._base(xid)+".tmp")==OK,"simulate interruption before first rename")
	ck(x.load_world(xid)==Store.default_state() and x.last_status=="recovered_temp","temp-only slot recovered")
	ck(x.save_world(xid,big),"new save preserves recovered temp as validated backup")
	put(x._base(xid),"bad")
	ck(x.load_world(xid)==Store.default_state(),"temp-only snapshot remains recoverable")
	# Bounded parsing and defaults when all snapshots corrupt.
	x=store();xid=x.get_active_id()
	put(x._base(xid),"[".repeat(600)+"]".repeat(600))
	ck(x.load_world(xid).is_empty(),"deep input safely rejected pre-parser")
	put(x._base(xid)," ".repeat(Store.MAX_BYTES+1))
	ck(x.load_world(xid).is_empty(),"oversize input safely rejected before reading")
	ck(reopen(x).get_active_id().is_empty(),"all-corrupt slot left intact rather than replaced")
	# Active pointer recovery cannot make the wrong world look saved.
	x=store();xid=x.get_active_id(); yid=x.create_world("Second")
	ck(x.select_world(yid),"select second active snapshot")
	put(x._active_path(),"{")
	var recovered:=reopen(x)
	ck(recovered.get_active_id()==xid and recovered.last_status=="recovered_backup","active pointer backup recovered")
	ck(recovered.select_world(yid),"explicit selection repairs bad pointer")
	put(x._active_path(),JSON.stringify({"version":99,"active":yid}))
	var future_pointer:=FileAccess.get_file_as_string(x._active_path())
	var blocked:=reopen(x)
	ck(blocked.get_active_id().is_empty() and blocked.last_status=="unsupported_version","unknown active pointer refuses selection")
	ck(not blocked.select_world(xid) and FileAccess.get_file_as_string(x._active_path())==future_pointer,"unknown active pointer cannot be overwritten")
	x=store();xid=x.get_active_id()
	d=payload(x,xid);d.version=99
	put(x._base(xid)+".tmp",JSON.stringify(d))
	ck(x.load_world(xid)==Store.default_state(),"committed primary precedes uncommitted future temp")
	ck(not x.save_world(xid,big) and x.last_status=="unsupported_version","future temporary snapshot protected")
	# Exact legacy migration: old v1 save retained, original transforms preserved.
	var old_path:=root_path.path_join("legacy.json")
	var old:=Legacy.new(old_path)
	var v1:=Store.default_state()
	v1.erase("style");v1.erase("favorites");v1.erase("template")
	v1.layout=[{"id":"berry_cushion","x":2.25,"z":1.75,"quarter":3},
		{"id":"honey_basket","x":-.36,"z":1.95,"quarter":0},
		{"id":"ribbon_stool","x":3.02,"z":-.17,"quarter":1}]
	ck(old.save_state(v1),"prepare real v1 fixture")
	var original:=FileAccess.get_file_as_string(old_path)
	var migrated:=Store.new(root_path.path_join("migration"),old_path)
	var mid:=migrated.get_active_id()
	ck(migrated.last_status=="migrated" and not mid.is_empty(),"bootstrap imports supported v1")
	var got:=migrated.load_world(mid)
	ck(got.layout.size()==3 and got.layout[0].id=="berry_cushion" and got.layout[0].catalog=="berry_cushion","legacy catalog mapping")
	ck(got.layout[0].x==2.25 and got.layout[0].z==1.75 and got.layout[0].yaw==270.0 and got.layout[0].y==.045,"legacy transforms preserved")
	ck(got.settings==v1.settings and got.style=="plush" and got.template=="furnished" and got.favorites.is_empty(),"legacy settings and new defaults")
	ck(FileAccess.get_file_as_string(old_path)==original,"legacy bytes never modified")
	ck(reopen(migrated).list_worlds().size()==1 and reopen(migrated).get_active_id()==mid,"legacy migration occurs once")
	finish()

func finish():
	print("WORLD_SAVE_RESULT checks=%d failed=%d" % [checks,failed])
	quit(0 if failed==0 else 1)
