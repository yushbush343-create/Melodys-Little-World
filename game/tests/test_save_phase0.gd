extends SceneTree

const Save = preload("res://core/local_save.gd")
var checks := 0
var failed := 0
var base: String
var saver
const SETTINGS := {"preset":"balanced","fps":60,"scale":0.8,"shadows":true,"lighting":true,"effects":false,"reduced_motion":false,"audio":true,"haptics":false,"diagnostics":false,"volume":0.7}

func _initialize() -> void:
	_run.call_deferred()

func ck(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		printerr("SAVE FAIL: ",label)

func snapshot(fps: int = 60) -> Dictionary:
	var settings := SETTINGS.duplicate(true)
	settings.fps = fps
	settings.preset = "custom"
	var layout: Array = []
	if fps == 30:
		settings.volume = 0.35
		settings.scale = 0.65
		layout = [{"id":"berry_cushion","x":0.0,"z":1.0,"quarter":0},{"id":"honey_basket","x":1.9,"z":0.0,"quarter":1},{"id":"ribbon_stool","x":1.3,"z":-0.5,"quarter":3}]
	return {"settings":settings,"layout":layout,"playing":fps == 30}

func put(path: String, body: String) -> void:
	var f := FileAccess.open(path,FileAccess.WRITE)
	assert(f)
	assert(f.store_string(body))
	f.close()

func encoded(d: Dictionary, version: int = 1) -> String:
	var full := d.duplicate(true)
	full.version = version
	return JSON.stringify(full)

func clear_files() -> void:
	for suffix in ["",".tmp",".bak"]:
		var path: String = base + suffix
		if FileAccess.file_exists(path) or DirAccess.dir_exists_absolute(path):
			assert(DirAccess.remove_absolute(path) == OK)

func _run() -> void:
	base = ProjectSettings.globalize_path("user://save-qa-" + str(OS.get_process_id()) + ".json")
	clear_files()
	saver = Save.new(base)
	ck(saver.load_state().is_empty() and saver.last_status=="missing","first boot uses defaults")
	var a := snapshot()
	var b := snapshot(30)
	ck(saver.save_state(a) and saver.last_status=="saved","first atomic write")
	ck(Save.new(base).load_state()==a,"relaunch reads typed snapshot")
	ck(saver.save_state(b),"second write")
	ck(Save.new(base).load_state()==b,"latest persisted")
	ck(FileAccess.file_exists(base+".bak"),"previous state retained")
	put(base, "{\"version\":1,")
	ck(saver.load_state()==a and saver.last_status=="recovered_backup","truncated primary recovers backup")
	put(base,"not JSON")
	ck(saver.load_state()==a and saver.last_status=="recovered_backup","corrupt primary recovers backup")
	ck(saver.save_state(b),"save after recovery succeeds")
	put(base,"broken again")
	ck(saver.load_state()==a and saver.last_status=="recovered_backup","last good backup is not overwritten by corrupt primary")
	clear_files()
	put(base,encoded(a,99))
	var unknown := FileAccess.get_file_as_string(base)
	ck(saver.load_state().is_empty() and saver.last_status=="unsupported_version","unknown schema refuses load")
	ck(not saver.save_state(b) and saver.last_status=="unsupported_version" and FileAccess.get_file_as_string(base)==unknown,"unknown schema preserved against overwrite")
	clear_files()
	put(base,encoded(a,99))
	put(base+".bak",encoded(b))
	ck(saver.load_state().is_empty() and saver.last_status=="unsupported_version","future main not silently rolled back")
	clear_files()
	put(base,"[]")
	put(base+".bak","{")
	ck(saver.load_state().is_empty() and saver.last_status=="invalid","total corruption retains app defaults")
	clear_files()
	put(base+".tmp",encoded(a))
	ck(saver.load_state()==a and saver.last_status=="recovered_temp","interrupted first save can recover temp")
	ck(saver.save_state(b),"save after temp-only recovery")
	put(base,"broken")
	ck(saver.load_state()==a and saver.last_status=="recovered_backup","recovered temp protected by backup")
	clear_files()
	ck(saver.save_state(a),"prepare failure tests")
	ck(DirAccess.make_dir_absolute(base+".tmp")==OK,"simulate unwritable staging via directory")
	ck(not saver.save_state(b) and saver.last_status=="write_failed","file open failure surfaced")
	ck(saver.load_state()==a,"failure keeps primary")
	ck(DirAccess.remove_absolute(base+".tmp")==OK,"remove failure fixture")
	ck(DirAccess.make_dir_absolute(base+".bak")==OK,"simulate backup rotation failure")
	ck(not saver.save_state(b) and saver.last_status=="write_failed","backup rename failure surfaced")
	ck(saver.load_state()==a,"failed rotation keeps last primary")
	clear_files()
	var malformed := a.duplicate(true)
	malformed.settings.fps=120
	ck(not saver.save_state(malformed) and saver.last_status=="invalid_state","unsupported fps rejected")
	malformed=a.duplicate(true)
	malformed.settings.shadows=1
	ck(not saver.save_state(malformed),"numeric boolean rejected")
	malformed=a.duplicate(true)
	malformed.settings.scale=NAN
	ck(not saver.save_state(malformed),"nonfinite scale rejected")
	malformed=a.duplicate(true)
	malformed.layout=[{"bad":Vector3.ZERO}]
	ck(not saver.save_state(malformed),"objects/native vectors never serialized")
	malformed=a.duplicate(true)
	malformed.layout.resize(129)
	ck(not saver.save_state(malformed),"layout item cap")
	malformed=a.duplicate(true)
	var cycle: Array=[]
	cycle.append(cycle)
	malformed.layout=[{"bad":cycle}]
	ck(not saver.save_state(malformed),"cyclic value safe rejection")
	cycle.clear()
	malformed=a.duplicate(true)
	malformed.layout=[{"name":"x".repeat(257)}]
	ck(not saver.save_state(malformed),"overlong string rejected")
	malformed=b.duplicate(true)
	malformed.layout[1].id=malformed.layout[0].id
	ck(not saver.save_state(malformed),"duplicate prop id rejected")
	malformed=b.duplicate(true)
	malformed.layout[2].quarter=1.3
	ck(not saver.save_state(malformed),"fractional quarter turn rejected")
	malformed=b.duplicate(true)
	malformed.settings.volume=2.0
	ck(not saver.save_state(malformed),"out-of-bounds volume rejected")
	put(base,"[".repeat(500)+"]".repeat(500))
	ck(saver.load_state().is_empty(),"nesting rejected before parse")
	put(base," ".repeat(Save.MAX_BYTES+1))
	ck(saver.load_state().is_empty(),"oversize file rejected before parse")
	put(base,encoded(a).replace("\"fps\":60","\"fps\":0"))
	ck(saver.load_state().is_empty(),"on-disk malformed settings rejected")
	clear_files()
	put(base, encoded(a,8))
	put(base+".tmp",encoded(b))
	ck(not saver.save_state(a) and saver.last_status=="unsupported_version","newer main protected despite valid temp")
	clear_files()
	put(base,encoded(a))
	put(base+".tmp",encoded(b))
	ck(saver.load_state()==a and saver.last_status=="loaded","uncommitted temp never wins over primary")
	clear_files()
	put(base+".bak",encoded(a))
	put(base+".tmp",encoded(b))
	ck(saver.load_state()==a and saver.last_status=="recovered_backup","valid backup takes precedence over uncommitted temp")
	clear_files()
	print("SAVE_PHASE0_RESULT checks=%d failed=%d" % [checks,failed])
	quit(0 if failed==0 else 1)
