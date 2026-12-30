extends Node3D
## One of the sixty standing Collector models, shown in place of the seated
## hero. Clothing slots, dyes and motion clips all come from the model's GLB.
const DIR := "res://assets/atelier/"
const INDEX := preload("res://assets/atelier/index.json")
const Gaits := preload("res://scene/atelier_gaits.gd")
const Moves := preload("res://scene/atelier_moves.gd")
const Props := preload("res://scene/atelier_props.gd")
const HEIGHT_SCALE := .94 # 1.35 m authored body -> the hero's 1.27 m envelope.
const BLEND := .18
# The authored walk eases in and out of rest; only this span repeats exactly.
const WALK_START := 26./60.
const WALK_CYCLE := 78./60.
# Ground covered by the planted foot in one cycle, measured on the scaled rig.
const WALK_METRES := .238
# Her short standing legs would sprint at the seated hero's pace.
const PACE := .58
# Pieces any model can borrow: spot -> id -> [name, donor model, donor slots].
# scripts/make_atelier_shared.gd copies them out of the donor models.
const SHARED := {
	"shared_hat":{
		"frog":["Frog rain hat","atelier_05",["rainhat"]],
		"witch":["Witch hat","atelier_12",["headwear"]],
		"mushroom":["Mushroom cap","atelier_19",["headwear"]],
		"pudding":["Pudding hat","atelier_02",["headwear"]],
		"beret":["Strawberry beret","atelier_22",["headwear"]],
		"headphones":["Candy headphones","atelier_13",["headwear"]],
		"halo":["Angel halo","atelier_11",["halo"]],
		"moon":["Moon crown","atelier_04",["hero_headpiece"]],
		"blossom":["Blossom crown","atelier_10",["petal_coronet"]],
		"tiara":["Rose tiara","atelier_18",["signature_conservatory_diadem"]],
	},
	"shared_back":{
		"fairy":["Fairy wings","atelier_10",["wings"]],
		"angel":["Angel wings","atelier_11",["wing_l","wing_r"]],
		"bee":["Bee wings","atelier_15",["wings"]],
		"flower":["Flower wings","atelier_03",["hero_wings"]],
		"duck":["Duck backpack","atelier_05",["duck_fieldpack"]],
		"camp":["Camping backpack","atelier_09",["lodge_pack"]],
		"soda":["Soda backpack","atelier_13",["soda_backpack"]],
		"moon":["Moon cushion","atelier_40",["dream_cushion"]],
		"harp":["Harp","atelier_35",["harp_backpiece"]],
		"fan":["Folding fan","atelier_34",["large_folding_fan"]],
	},
	"shared_dress":{
		"raincoat":["Rain cape","atelier_05",["cape","hero_cape_hem"]],
		"tutu":["Ballet tutu","atelier_06",["tutu_dress"]],
		"garden":["Tea garden dress","atelier_07",["garden_dress","tea_salon_apron"]],
		"blossom":["Blossom dress","atelier_10",["dress","petal_mantle"]],
		"witch":["Witch dress","atelier_12",["witch_dress","witch_mantle"]],
		"porcelain":["Porcelain dress","atelier_56",["outfit","outfit_trim","tea_bib"]],
		"rose":["Rose gown","atelier_18",["gown","sash","embroidery_panel"]],
		"cafe":["Strawberry cafe dress","atelier_22",["main_outfit","apron","hero_hem","sleeve_l","sleeve_r"]],
		"sailor":["Sailor dress","atelier_25",["main_outfit","sailor_collar","hero_collar","sleeve_l","sleeve_r"]],
		"kimono":["Cherry kimono","atelier_26",["main_outfit","kimono_sash","sleeve_l","sleeve_r"]],
		"satin":["Satin dress","atelier_45",["dress","satin_floral_sash","satin_sash_tails"]],
		"pearl":["Pearl dress","atelier_55",["outfit","outfit_trim"]],
	},
	"shared_shoes":{
		"clogs":["Garden clogs","atelier_03",["clog_l","clog_r"]],
		"rain":["Rain boots","atelier_05",["boot_l","boot_r"]],
		"ballet":["Ballet slippers","atelier_06",["slipper_l","slipper_r"]],
		"snow":["Snow boots","atelier_09",["boot_l","boot_r"]],
		"witch":["Witch boots","atelier_12",["shoe_l","shoe_r"]],
		"space":["Space boots","atelier_17",["boot_l","boot_r"]],
		"forest":["Forest boots","atelier_19",["boot_l","boot_r"]],
		"cherry":["Cherry shoes","atelier_22",["footwear_l","footwear_r"]],
		"lilac":["Lilac shoes","atelier_29",["footwear_l","footwear_r"]],
		"vinyl":["Shiny vinyl boots","atelier_54",["vinyl_boot_l","vinyl_boot_r"]],
	},
	"hold_right":Props.HELD,
	"hold_left":Props.HELD,
}
const SHARED_LABELS := {"shared_hat":"Shared hat","shared_back":"Shared back piece","shared_dress":"Shared dress","shared_shoes":"Shared shoes","hold_right":"Right paw","hold_left":"Left paw"}
# Joints a borrowed piece may hang from.
const BONES := {"shared_hat":["Head"],"shared_back":["Back"],"shared_dress":["Body","Arm_L","Arm_R"],"shared_shoes":["Foot_L","Foot_R","Shin_L","Shin_R"]}
# Bare body parts that say how much to stretch a borrowed piece.
const BARE := {"Head":"Hood_and_inset_ivory_mask","Body":"Plump_ivory_belly","Arm_L":"Ivory_upper_arm_L","Arm_R":"Ivory_upper_arm_R","Foot_L":"Flat_standing_foot_L","Foot_R":"Flat_standing_foot_R"}
# Pieces pinned to the body that fill the space a shared back piece needs.
const BACK_SLOTS := ["pas_de_deux","petal_bustle","chanterelle_basket","sensu_fan","cream_ribbon_bustle"]
# Head slots that are part of her face or hood, not something a hat replaces.
const FACE_SLOTS := ["face","embroid","patchwork","cheek","eyewear","hood_","expression","finish","lash","blush"]

var entry:Dictionary={}
var _model:Node3D
var _player:AnimationPlayer
var _moves:=Moves.new()
var _clip:=""
var _time:=0.
var _clock:=0.
var _mood:=""
var _from:Dictionary={}
var _blend:=1.
var _staged:=""
var _prop:Node3D
var _sparks:Array[Node3D]=[]
var _slots:Dictionary={}
var _dyes:Dictionary={}
var _shared:Dictionary={}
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
	if row.is_empty() or raw.size()>4:return false
	for key in raw:
		if key not in ["model","removed","dyes","shared"]:return false
	var removed:Variant=raw.get("removed",[])
	var dyes:Variant=raw.get("dyes",{})
	if not removed is Array or not dyes is Dictionary or removed.size()>row.slots.size():return false
	var shared:Variant=raw.get("shared",{})
	if not shared is Dictionary:return false
	for spot in shared:
		if not SHARED.has(spot) or not SHARED[spot].has(shared[spot]):return false
	var slots:Array=row.slots.map(func(s):return s[0])
	var parts:Array=row.dyes.map(func(d):return d[0])
	for slot in removed:
		if not slot is String or slot not in slots or removed.count(slot)>1:return false
	for part in dyes:
		if not part is String or part not in parts and shared_dye(part).is_empty() or not dyes[part] is String or dyes[part].length()!=7 or not dyes[part].begins_with("#") or not Color.html_is_valid(dyes[part]):return false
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
	if not raw.get("shared",{}).is_empty():out["shared"]=raw.shared.duplicate()
	return out

# A borrowed piece's colour part, "spot/piece/material", as an index dye row.
static func shared_dye(part:String)->Array:
	var at:=part.split("/",true,2)
	if at.size()<3 or not SHARED.has(at[0]) or not SHARED[at[0]].has(at[1]):return []
	if not BONES.has(at[0]):return [at[2],at[2].capitalize(),Props.COLORS[at[1]][at[2]]] if Props.COLORS[at[1]].has(at[2]) else []
	for row in find_entry(SHARED[at[0]][at[1]][1]).dyes:
		if row[0]==at[2]:return row
	return []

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
	_moves.setup(_model.find_child("Body",true,false))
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
		for mesh in _slots[slot]:mesh.visible=slot not in removed and not _covered(slot,mesh)
	for spot in SHARED:_wear_shared(spot,_state.get("shared",{}).get(spot,""))
	var colors:Dictionary=_state.get("dyes",{})
	for part in _dyes:_paint(_dyes[part],colors.get(part,""))
	for spot in _shared:
		var parts:=_shared_parts(spot)
		for part in parts:_paint(parts[part],colors.get(part,""))

func _paint(refs:Array,color:String)->void:
	var dyed:BaseMaterial3D=null
	for ref in refs:
		if not color.is_empty() and dyed==null:
			dyed=ref[2].duplicate()
			dyed.albedo_color=Color(Color(color),ref[2].albedo_color.a)
		ref[0].set_surface_override_material(ref[1],dyed)

func _shared_parts(spot:String)->Dictionary:
	var out:={}
	for node in _shared[spot].nodes:
		for mesh:MeshInstance3D in node.find_children("*","MeshInstance3D",true,false):
			for i in mesh.mesh.get_surface_count():
				var mat:Material=mesh.mesh.surface_get_material(i)
				out.get_or_add("%s/%s/%s"%[spot,_shared[spot].id,mat.resource_name],[]).append([mesh,i,mat])
	return out

# Her own hat, bag, dress or shoes step aside while a borrowed one is on.
func _covered(slot:String,mesh:Node)->bool:
	var worn:Dictionary=_state.get("shared",{})
	if worn.has("shared_back") and (slot in BACK_SLOTS or _model.find_child("Back",true,false).is_ancestor_of(mesh)):return true
	var joint:=str(mesh.get_parent().name)
	if worn.has("shared_dress") and joint in ["Body","Arm_L","Arm_R","Leg_L","Leg_R"] or worn.has("shared_shoes") and joint in BONES.shared_shoes:return true
	return worn.has("shared_hat") and _model.find_child("Head",true,false).is_ancestor_of(mesh) and not FACE_SLOTS.any(func(word):return word in slot)

static func shared_path(spot:String,id:String)->String:return DIR+"shared/%s_%s.scn"%[spot,id]

# Maps a unit box to a bare body part, so a piece cut for one model fits another.
# A dress keeps its height: every model's legs start at the same place.
static func fit(bone:Node)->Transform3D:
	if not BARE.has(str(bone.name)):return Transform3D.IDENTITY
	var box:AABB=bone.get_node(BARE[str(bone.name)]).get_aabb()
	if bone.name=="Body":
		box.position.y=0.
		box.size.y=1.
	return Transform3D(Basis.from_scale(box.size),box.position)

func _wear_shared(spot:String,id:String)->void:
	if _shared.has(spot):
		if _shared[spot].id==id:return
		for node in _shared[spot].nodes:node.free()
		_shared.erase(spot)
	if id.is_empty():return
	var nodes:Array[Node3D]=[]
	if BONES.has(spot):
		var piece:Node3D=load(shared_path(spot,id)).instantiate()
		for part in piece.get_children():
			var bone:Node3D=_model.find_child(str(part.name),true,false)
			var copy:Node3D=part.duplicate()
			copy.transform=fit(bone)
			bone.add_child(copy)
			nodes.append(copy)
		piece.free()
	else:
		nodes.append(Props.build(id))
		_moves.nodes.Body.add_child(nodes[0])
	_shared[spot]={"id":id,"nodes":nodes}

func get_options()->Array[Dictionary]:
	var out:Array[Dictionary]=[]
	for spot in SHARED:
		var choices:=[{"id":"original","name":"Her own" if BONES.has(spot) else "Empty"}]
		for id in SHARED[spot]:choices.append({"id":id,"name":SHARED[spot][id][0]})
		out.append({"slot":spot,"label":SHARED_LABELS[spot],"choices":choices})
	for slot in entry.slots:
		out.append({"slot":slot[0],"label":slot[1],"choices":[{"id":"original","name":"On"},{"id":"off","name":"Off"}]})
	return out

func get_color_parts()->Array[Dictionary]:
	var labels:Dictionary={"":"Body & shared"}
	for slot in entry.slots:labels[slot[0]]=slot[1]
	var out:Array[Dictionary]=[]
	for dye in entry.dyes:out.append({"id":dye[0],"name":dye[1],"default":dye[2],"group":labels[dye[3]]})
	for spot in _shared:
		for part in _shared_parts(spot):
			var dye:=shared_dye(part)
			out.append({"id":part,"name":dye[1],"default":dye[2],"group":SHARED_LABELS[spot]})
	return out

func get_wardrobe_state()->Dictionary:
	var choices:Dictionary=_state.get("shared",{}).duplicate()
	for slot in _state.get("removed",[]):choices[slot]="off"
	return {"choices":choices,"colors":_state.get("dyes",{}).duplicate()}

func get_emotes()->Array[Dictionary]:
	var out:Array[Dictionary]=[]
	for clip:String in [entry.signature,"wave","ear_twitch","bow"]:
		out.append({"id":clip,"name":clip.capitalize(),"duration":duration(clip),"description":"Her own signature moment" if clip==entry.signature else ""})
	for clip in Moves.EMOTES:out.append({"id":clip,"name":Moves.EMOTES[clip][0],"duration":duration(clip),"description":Moves.EMOTES[clip][1]})
	return out

static func get_idles()->Array[Dictionary]:
	var out:Array[Dictionary]=[]
	for id in Moves.IDLES:out.append({"id":id,"name":Moves.IDLES[id][0],"duration":Moves.IDLES[id][2],"description":Moves.IDLES[id][1]})
	return out

func duration(clip:String)->float:
	var move:=Moves.row(clip)
	return _player.get_animation(clip).length if move.is_empty() else move[2]

## speed is ground metres per second; walking clips follow it so feet do not slide.
## time is seconds into the move. still holds one pose, for reduced motion.
func animate(clip:String,dt:float,speed:float,eyes_closed:float,time:=0.,mood:="",still:=false)->void:
	var move:=Moves.row(clip)
	var again:=clip!=_clip or time<_time
	_clock+=0. if still else dt
	if again or mood!=_mood:
		if not _clip.is_empty() and not still:
			_from={}
			for label in _moves.nodes:_from[label]=_moves.nodes[label].transform
			_blend=0.
		_mood=mood
	_clip=clip
	_time=time
	var p:={}
	if move.is_empty():
		_play(clip,dt,speed,again)
	else:
		if still:time=0. if clip.begins_with("idle_") else move[3][move[3].size()/2][0]
		p=Moves.pose(clip,time)
		if clip.begins_with("idle_"):
			p["s"]=p.get("s",Vector3.ZERO)+Vector3(0,.003*sin(_clock*2.),0)
			p["eyes"]=maxf(p.get("eyes",0.),1.-minf(1.,absf(fposmod(_clock,3.7)-.1)/.1))
	if move.is_empty() or clip.begins_with("idle_"):
		var feel:Dictionary=Moves.MOODS.get(mood,{})
		var osc:Dictionary=feel.get("osc",{})
		for field in feel:
			if field in ["L","R"]:
				if clip in ["idle","neutral"]:p[field]=feel[field]
			elif field=="eyes":p[field]=maxf(p.get(field,0.),feel[field]) if feel[field]>0. else p.get(field,0.)+feel[field]
			elif field=="m":p[field]=feel[field]
			elif field!="osc":p[field]=p.get(field,Vector3.ZERO)+feel[field]
		for field in osc:p[field]=p.get(field,Vector3.ZERO)+osc[field][0]*sin(TAU*osc[field][1]*_clock)
	p["eyes"]=maxf(p.get("eyes",0.),eyes_closed) if eyes_closed>0. else p.get("eyes",0.)
	# What she carries is put away while a move needs that paw, then comes back.
	var carried:={}
	var options:Dictionary=move[4] if move.size()>4 else {}
	for side in ["R","L"]:
		var spot:="hold_right" if side=="R" else "hold_left"
		if not _shared.has(spot):continue
		var busy:bool=options.has("prop") or move.any(func(v):return v is Array and v.any(func(k):return k[1].has(side)))
		if move.is_empty():busy=clip not in ["idle","neutral","walk"] and not Gaits.GAITS.has(clip)
		_shared[spot].nodes[0].visible=not busy
		if busy:continue
		carried[side]=_shared[spot]
		p[side]=Moves.HOLD
	if not move.is_empty():_moves.solve(p)
	for side in ["L","R"]:
		if p.has(side):_moves.aim_paw(side,p[side],p.get("w"+side,1.))
	_moves.face(p)
	if _blend<1.:
		_blend=minf(1.,_blend+dt/BLEND)
		for label in _moves.nodes:_moves.nodes[label].transform=_from[label].interpolate_with(_moves.nodes[label].transform,smoothstep(0.,1.,_blend))
	for side in carried:carried[side].nodes[0].transform=_moves.held(side,Props.PLACE[carried[side].id])
	_stage(clip,options,time,still)

func _play(clip:String,dt:float,speed:float,again:bool)->void:
	if again or not _player.is_playing() and clip in ["idle","walk"]:
		_player.stop()
		_player.play(clip)
		if clip=="walk":_player.seek(WALK_START)
	var rate:=1.
	if clip=="walk":rate=speed/WALK_METRES*WALK_CYCLE
	elif Gaits.GAITS.has(clip):rate=speed/(Gaits.stride(clip)*HEIGHT_SCALE)
	_player.advance(dt*rate)
	if clip=="walk" and _player.current_animation_position>=WALK_START+WALK_CYCLE:
		_player.seek(WALK_START+fposmod(_player.current_animation_position-WALK_START,WALK_CYCLE))

# The thing a move brings out, and its little hearts, stars or bubbles.
func _stage(clip:String,options:Dictionary,time:float,still:bool)->void:
	if _staged!=clip:
		_staged=clip
		if _prop:_prop.free()
		_prop=null
		for spark in _sparks:spark.free()
		_sparks.clear()
		if options.has("prop"):
			_prop=Props.build(options.prop)
			_moves.nodes.Body.add_child(_prop)
		if options.has("fx"):
			for i in 7:
				var color:=Color(options.fx[1]) if not options.fx[1].is_empty() else Color.from_hsv(i/7.,.45,.95)
				_sparks.append(Props.sprite(options.fx[0],color,[.06,.085,.07][i%3]*(.5 if options.fx[0]=="b" else 1.)))
				_model.add_child(_sparks[i])
	if _prop:_moves.place(_prop,options,time,duration(clip),clip.begins_with("idle_"))
	for i in _sparks.size():
		_sparks[i].visible=not still
		_moves.spark(_sparks[i],i,options.fx[2],time,duration(clip),clip.begins_with("idle_"))
