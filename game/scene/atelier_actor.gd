extends Node3D
## One of the sixty standing Collector models, shown in place of the seated
## hero. Clothing slots, dyes and motion clips all come from the model's GLB.
const DIR := "res://assets/atelier/"
const INDEX := preload("res://assets/atelier/index.json")
const Gaits := preload("res://scene/atelier_gaits.gd")
const HEIGHT_SCALE := .94 # 1.35 m authored body -> the hero's 1.27 m envelope.
const BLEND := .18
# The authored walk eases in and out of rest; only this span repeats exactly.
const WALK_START := 26./60.
const WALK_CYCLE := 78./60.
# Ground covered by the planted foot in one cycle, measured on the scaled rig.
const WALK_METRES := .238
# Her short standing legs would sprint at the seated hero's pace.
const PACE := .58

var entry:Dictionary={}
var _model:Node3D
var _player:AnimationPlayer
var _eyes:Array[Node3D]=[]
var _slots:Dictionary={}
var _dyes:Dictionary={}
var _state:Dictionary={}

static func find_entry(id:Variant)->Dictionary:
	for row:Dictionary in INDEX.data:
		if row.id==id:return row
	return {}

static func path_for(id:String)->String:return DIR+str(find_entry(id).get("file",""))

# Everything that makes Godot build a separate shader for a material.
static func shader_kind(m:BaseMaterial3D)->String:
	var k:=[m.transparency,m.cull_mode,m.shading_mode,m.diffuse_mode,m.specular_mode,m.blend_mode,m.depth_draw_mode,m.texture_filter,m.metallic_texture_channel,m.roughness_texture_channel]
	for i in BaseMaterial3D.FEATURE_MAX:k.append(int(m.get_feature(i)))
	for i in BaseMaterial3D.FLAG_MAX:k.append(int(m.get_flag(i)))
	return str(k)

static func owns(raw:Variant)->bool:
	return raw is Dictionary and raw.get("model") is String and raw.model.begins_with("atelier_")

static func get_presets()->Array[Dictionary]:
	var out:Array[Dictionary]=[]
	for row:Dictionary in INDEX.data:
		out.append({"id":row.id,"name":row.name,"description":"%s · %d clothing pieces"%[str(row.id).right(2),row.slots.size()],"swatch":row.swatch})
	return out

static func is_valid_state(raw:Dictionary)->bool:
	var row:=find_entry(raw.get("model"))
	if row.is_empty() or raw.size()>3:return false
	for key in raw:
		if key not in ["model","removed","dyes"]:return false
	var removed:Variant=raw.get("removed",[])
	var dyes:Variant=raw.get("dyes",{})
	if not removed is Array or not dyes is Dictionary or removed.size()>row.slots.size() or dyes.size()>row.dyes.size():return false
	var slots:Array=row.slots.map(func(s):return s[0])
	var parts:Array=row.dyes.map(func(d):return d[0])
	for slot in removed:
		if not slot is String or slot not in slots or removed.count(slot)>1:return false
	for part in dyes:
		if not part is String or part not in parts or not dyes[part] is String or dyes[part].length()!=7 or not dyes[part].begins_with("#") or not Color.html_is_valid(dyes[part]):return false
	return true

static func canonical_state(raw:Dictionary)->Dictionary:
	if not is_valid_state(raw):return {}
	var out:Dictionary={"model":raw.model}
	var removed:Array=raw.get("removed",[]).duplicate()
	removed.sort()
	if not removed.is_empty():out["removed"]=removed
	var dyes:Dictionary={}
	for part in raw.get("dyes",{}):dyes[part]=raw.dyes[part].to_upper()
	if not dyes.is_empty():out["dyes"]=dyes
	return out

# Saved edits of every model, keyed by model id.
static func is_valid_looks(raw:Variant)->bool:
	if not raw is Dictionary:return false
	for id in raw:
		if not owns(raw[id]) or raw[id].model!=id or not is_valid_state(raw[id]):return false
	return true

func setup(id:String)->bool:
	entry=find_entry(id)
	var scene:=load(path_for(id)) as PackedScene
	if scene==null:return false
	_model=scene.instantiate()
	add_child(_model)
	_model.scale=Vector3.ONE*HEIGHT_SCALE
	_player=_model.find_children("*","AnimationPlayer",true,false)[0]
	_player.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	Gaits.add_to(_player)
	_player.get_animation("idle").loop_mode=Animation.LOOP_LINEAR
	for label in ["Eye_L","Eye_R"]:_eyes.append(_model.find_child(label,true,false))
	for mesh:MeshInstance3D in _model.find_children("*","MeshInstance3D",true,false):
		mesh.layers=2
		var slot:String=mesh.get_meta("extras",{}).get("wardrobe_slot","")
		if not slot.is_empty():_slots.get_or_add(slot,[]).append(mesh)
		for i in mesh.mesh.get_surface_count():
			var mat:=mesh.get_active_material(i) as BaseMaterial3D
			_dyes.get_or_add(mat.resource_name,[]).append([mesh,i,mat])
	_state={"model":id}
	return true

func get_state()->Dictionary:return _state.duplicate(true)

func apply(state:Dictionary)->void:
	_state=canonical_state(state)
	var removed:Array=_state.get("removed",[])
	for slot in _slots:
		for mesh in _slots[slot]:mesh.visible=slot not in removed
	var colors:Dictionary=_state.get("dyes",{})
	for part in _dyes:
		var dyed:BaseMaterial3D=null
		for ref in _dyes[part]:
			if colors.has(part) and dyed==null:
				dyed=ref[2].duplicate()
				dyed.albedo_color=Color(Color(colors[part]),ref[2].albedo_color.a)
			ref[0].set_surface_override_material(ref[1],dyed)

func get_options()->Array[Dictionary]:
	var out:Array[Dictionary]=[]
	for slot in entry.slots:
		out.append({"slot":slot[0],"label":slot[1],"choices":[{"id":"original","name":"On"},{"id":"off","name":"Off"}]})
	return out

func get_color_parts()->Array[Dictionary]:
	var labels:Dictionary={"":"Body & shared"}
	for slot in entry.slots:labels[slot[0]]=slot[1]
	var out:Array[Dictionary]=[]
	for dye in entry.dyes:out.append({"id":dye[0],"name":dye[1],"default":dye[2],"group":labels[dye[3]]})
	return out

func get_wardrobe_state()->Dictionary:
	var choices:Dictionary={}
	for slot in _state.get("removed",[]):choices[slot]="off"
	return {"choices":choices,"colors":_state.get("dyes",{}).duplicate()}

func get_emotes()->Array[Dictionary]:
	var out:Array[Dictionary]=[]
	for clip:String in [entry.signature,"wave","ear_twitch","bow"]:
		out.append({"id":clip,"name":clip.capitalize(),"duration":duration(clip),"description":"Her own signature moment" if clip==entry.signature else ""})
	return out

func duration(clip:String)->float:return _player.get_animation(clip).length

## speed is ground metres per second; walking clips follow it so feet do not slide.
func animate(clip:String,dt:float,speed:float,eyes_closed:float)->void:
	if _player.assigned_animation!=clip or not _player.is_playing() and clip in ["idle","walk"]:
		_player.play(clip,BLEND)
		if clip=="walk":_player.seek(WALK_START)
	var rate:=1.
	if clip=="walk":rate=speed/WALK_METRES*WALK_CYCLE
	elif Gaits.GAITS.has(clip):rate=speed/(Gaits.stride(clip)*HEIGHT_SCALE)
	_player.advance(dt*rate)
	if clip=="walk" and _player.current_animation_position>=WALK_START+WALK_CYCLE:
		_player.seek(WALK_START+fposmod(_player.current_animation_position-WALK_START,WALK_CYCLE))
	for eye in _eyes:eye.scale.y*=1.-.91*eyes_closed
