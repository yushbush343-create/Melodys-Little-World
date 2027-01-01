extends SceneTree
## A text code must round-trip a portable copy, never someone's photos or ink.
## Run with: godot --headless --path game --script res://tests/test_share_codes.gd
const Codes = preload("res://play/codes.gd")
const House = preload("res://core/cottage.gd")
const Presets = preload("res://play/houses.gd")
const Save = preload("res://core/world_save.gd")
const Fabric = preload("res://core/fabric_patterns.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("SHARE CODE FAIL: ", label)

func _initialize() -> void:
	run.call_deferred()

func decoded(code: String, kind: String) -> Dictionary:
	var packet := Codes.read(code)
	check(packet.get("kind") == kind and packet.get("data") is Dictionary, "reads " + kind)
	return packet.get("data", {})

func _item(id: String) -> Dictionary:
	return {"id":id,"catalog":"berry_cushion","x":0.,"y":.045,"z":0.,"yaw":0.,"scale":1.,
		"variant":1,"support":"floor","group":"","state":false}

# JSON reads integers as floats. Compare the values the editor uses rather
# than the spelling of "0" versus "0.0"; keep non-numeric fields exact.
func same_values(a:Variant,b:Variant)->bool:
	if (a is int or a is float) and (b is int or b is float):
		return absf(float(a)-float(b))<0.000001
	if a is Array and b is Array:
		if a.size()!=b.size():return false
		for i in a.size():
			if not same_values(a[i],b[i]):return false
		return true
	if a is Dictionary and b is Dictionary:
		if a.size()!=b.size():return false
		for key in a:
			if not b.has(key) or not same_values(a[key],b[key]):return false
		return true
	return typeof(a)==typeof(b) and a==b

func _clean(path: String) -> void:
	var d := DirAccess.open(path)
	if d == null: return
	for file in d.get_files(): d.remove(file)
	for folder in d.get_directories():
		_clean(path.path_join(folder))
		d.remove(folder)

func run() -> void:
	var qa := "user://share-codes-test-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	var save := Save.new(qa, qa.path_join("none.json"))
	var before := save.get_active_id()
	var before_state := JSON.stringify(save.load_world(before))
	var look := {"name":"Peach","file":"personal-photo.png","design":{},
		"dress":{"choices":{"hat":"berry_beret"},"colors":{"hood":"#FFB6C0"}}}
	var look_code := Codes.look(look)
	var look_data := decoded(look_code,"LOOK")
	var fresh := Codes.as_look(look_data)
	check(fresh.get("name") == "Peach" and fresh.get("dress") == look.dress, "outfit and dye match")
	check(fresh.get("file") == "" and not look_data.has("file"), "outfit photo stays local")
	var middle := int(look_code.length()/2.)
	check(Codes.read("Here! " + look_code.left(middle) + "\r\n " + look_code.substr(middle) + " enjoy").get("data") == look_data, "wrapped chat code")
	check(Codes.read(look_code.trim_suffix("-END")).has("why"), "missing END")
	check(Codes.read(look_code.replace("MELODY-LOOK-","MELODY-NEXT-")).has("why"), "unknown kind")
	check(Codes.read("MELODY-ROOM-ABC#ABC-END").has("why"), "illegal alphabet")
	check(Codes.read("x".repeat(Codes.MOST+1)).has("why"), "bounded pasted text")
	check(Codes.write("ROOM",{"name":"x".repeat(Save.MAX_BYTES)}).is_empty(), "never issue a code too large to read back")
	check(Codes.deep_ok(JSON.stringify({"name":"[".repeat(76),"text":"two \\\"quoted\\\" [] words"}).to_utf8_buffer()), "literal brackets in strings are not nested objects")
	check(Codes.as_look({"design":{"model":"not_a_model"},"dress":{}}).is_empty(), "unknown outfit model")
	check(Codes.as_look(look_data.merged({"future_feature":true})).is_empty(), "unknown outfit version is not partly applied")
	var changed_at := look_code.length()-8
	var changed := "A" if look_code[changed_at] != "A" else "B"
	check(Codes.read(look_code.left(changed_at)+changed+look_code.substr(changed_at+1)).has("why"), "changed payload")
	var design_copy := {"model":"atelier_01","shared":{"shared_print":"print_my_drawing","shared_hat":"frog"},
		"dyes":{"shared_print/print_my_drawing/Tint":"#ABCDEF"}}
	var personal := {"name":"","design":design_copy,"dress":{}}
	var portable := decoded(Codes.look(personal),"LOOK")
	check(not JSON.stringify(portable).contains("print_my_drawing") and portable.design.shared.shared_hat == "frog", "only private cloth removed")
	check(personal.design.shared.has("shared_print") and personal.design.dyes.size()==1, "original cloth unchanged")
	design_copy.shared.erase("shared_print")
	check(not JSON.stringify(decoded(Codes.look(personal),"LOOK")).contains("print_my_drawing"), "unworn private cloth dye also stays local")
	# Check the actual authored outfit metadata for every Collector: model, own
	# dye names and removable slots survive; the local photo never travels.
	var collector_rows:Array=preload("res://scene/atelier_actor.gd").INDEX.data
	check(collector_rows.size()==60,"all 60 real Collector entries present")
	for row in collector_rows:
		var own_design:={"model":row.id,"shared":{"shared_hat":"frog"}}
		if not row.dyes.is_empty():own_design.dyes={row.dyes[0][0]:"#DEAACC"}
		if not row.slots.is_empty():own_design.removed=[row.slots[0][0]]
		var local:={"name":"Peach","design":own_design,"dress":{},"file":"private.png"}
		var imported_look:=Codes.as_look(decoded(Codes.look(local),"LOOK"))
		check(not imported_look.is_empty() and imported_look.file=="" and same_values(own_design,imported_look.design),"Collector outfit round-trip "+str(row.id))
	var rooms := House.start()
	rooms.rooms.append(House.room("Kitchen",1,0))
	rooms.rooms[0].layout=[_item("bedroom_cushion")]
	rooms.rooms[1].layout=[_item("kitchen_cushion")]
	var state := House.unpack(Save.default_state(),rooms,1)
	state.style="clay"
	state.palettes=[["#FFB6C0","#FAFFE0"]]
	var room_code := Codes.room(state,"Peach cottage",false)
	var home_code := Codes.room(state,"Peach cottage",true)
	var room := decoded(room_code,"ROOM")
	var home := decoded(home_code,"ROOM")
	var single := Codes.as_state(room)
	var all_rooms := Codes.as_state(home)
	check(single.cottage.rooms.size()==1 and single.cottage.active==0 and single.layout[0].id=="kitchen_cushion", "only active room shared")
	check(all_rooms.cottage.rooms.size()==2 and all_rooms.cottage.active==1 and all_rooms.cottage.rooms[0].layout[0].id=="bedroom_cushion", "whole home keeps inactive room and current index")
	check(all_rooms.style=="clay" and all_rooms.palettes==state.palettes and Codes.things(home)==2, "style, palette and furniture")
	var new_slot := save._new_world("A friend's cottage",all_rooms)
	check(not new_slot.is_empty() and new_slot != before, "confirmed share creates separate world")
	if not new_slot.is_empty():
		var reopened := Save.new(qa,qa.path_join("none.json"))
		var from_disk := reopened.load_world(new_slot)
		check(from_disk.get("style")=="clay" and from_disk.get("layout",[{}])[0].get("id")=="kitchen_cushion","world survives restart")
	check(save.get_active_id()==before and JSON.stringify(save.load_world(before))==before_state, "original world untouched")
	check(Codes.as_state({"house":{"rooms":[],"active":0}}).is_empty(), "empty unknown home rejected")
	check(Codes.as_state(home.merged({"future_feature":true})).is_empty(), "unknown home version rejected")
	var unknown := home.duplicate(true)
	unknown.house.rooms[0].layout[0].catalog="not_in_this_game"
	check(Codes.as_state(unknown).is_empty(), "unavailable furniture refused before import")
	var incoming := home.duplicate(true)
	incoming.house.rooms[0].layout[0].patterns={"fabric":Fabric.default_design()}
	check(Codes.as_state(incoming).is_empty(), "recipient never accepts a drawing in a code")
	check(Codes.as_state(home.merged({"style":"future"}, true)).is_empty(), "unknown world style refused")
	check(Codes.as_state(home.merged({"name":{}},true)).is_empty(), "invalid field type refused")
	var private_state := state.duplicate(true)
	var ink := Fabric.default_design()
	ink.cells="01234567".repeat(32)
	private_state.layout[0].patterns={"fabric":ink}
	private_state.cottage.rooms[0].layout[0].patterns={"fabric":ink}
	var stored := _item("away")
	stored.patterns={"fabric":ink}
	private_state.cottage.rooms[0].storage={"drawer":[stored]}
	private_state.photos=["private-photo.png"]
	var clean_home := decoded(Codes.room(private_state,"A little home",true),"ROOM")
	var clean_room := decoded(Codes.room(private_state,"One room",false),"ROOM")
	check(not JSON.stringify(clean_home).contains("patterns") and not JSON.stringify(clean_room).contains("patterns"),"private ink stays out of active, inactive and stored items")
	check(not JSON.stringify(clean_home).contains("private-photo") and not clean_home.has("photos"),"phone photos stay local")
	check(private_state.layout[0].has("patterns") and private_state.cottage.rooms[0].storage.drawer[0].has("patterns"),"export never mutates sender's art")
	var furnished := House.unpack(Save.default_state(), House.complete(), 0)
	print("SHARE CODE LENGTHS (characters): outfit=",look_code.length(),
		" furnished bedroom=",Codes.room(furnished,"Berry cottage",false).length(),
		" furnished 8-room home=",Codes.room(furnished,"Berry cottage",true).length())
	# Measure real authored houses, not made-up random strings. Keep the actual
	# room layout (including supports and transforms), active cell and style.
	var room_lengths:=PackedInt32Array()
	var home_lengths:=PackedInt32Array()
	for id in Presets.PLANS:
		var plan:=Presets.plan(id)
		var label:String=Presets.PLANS[id][0]
		var first:=House.unpack(Save.default_state(),plan,0)
		first.style=Presets.PLANS[id][2]
		var code:=Codes.room(first,label,true)
		var imported:=Codes.as_state(decoded(code,"ROOM"))
		var checked:Dictionary=save._validated(imported)
		check(not checked.is_empty() and checked.cottage.rooms.size()==plan.rooms.size(),"all rooms load in "+label)
		home_lengths.append(code.length())
		for i in plan.rooms.size():
			var active:=House.unpack(first,plan,i)
			var one_code:=Codes.room(active,label,false)
			var got:=Codes.as_state(decoded(one_code,"ROOM"))
			check(not got.is_empty() and got.cottage.rooms.size()==1 and int(got.cottage.active)==0 and got.cottage.rooms[0].kind==plan.rooms[i].kind and same_values(got.layout,active.layout),"active layout and transforms round-trip: "+label+" room "+str(i))
			room_lengths.append(one_code.length())
	room_lengths.sort()
	home_lengths.sort()
	print("SHARE PRESET LENGTHS: ",room_lengths.size()," rooms ",room_lengths[0],"..",room_lengths[-1]," chars; ",home_lengths.size()," whole homes ",home_lengths[0],"..",home_lengths[-1]," chars")
	_clean(qa)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(qa))
	print("SHARE CODES: ", checks-failures, "/",checks, " checks passed")
	quit(1 if failures else 0)
