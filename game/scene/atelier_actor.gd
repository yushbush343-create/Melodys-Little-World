extends Node3D
## One of the sixty standing Collector models, shown in place of the seated
## hero. Clothing slots, dyes and motion clips all come from the model's GLB.
const Life := preload("res://scene/atelier_life.gd")
const DIR := "res://assets/atelier/"
const INDEX := preload("res://assets/atelier/index.json")
const Gaits := preload("res://scene/atelier_gaits.gd")
const Moves := preload("res://scene/atelier_moves.gd")
const Props := preload("res://scene/atelier_props.gd")
const Designs := preload("res://scene/atelier_designs.gd")
const HEIGHT_SCALE := .94 # 1.35 m authored body -> the hero's 1.27 m envelope.
const BLEND := .18
# The authored walk eases in and out of rest; only this span repeats exactly.
const WALK_START := 26./60.
const WALK_CYCLE := 78./60.
# Ground covered by the planted foot in one cycle, measured on the scaled rig.
const WALK_METRES := .238
# Her short standing legs would sprint at the seated hero's pace.
const PACE := .58
# Everything any model can wear: spot -> id -> row. A row is [name, donor model,
# donor slots] for borrowed pieces and [name, colours] for the handmade ones.
# scripts/make_atelier_shared.gd copies or sews them into assets/atelier/shared.
static var SHARED := Designs.add_to(BORROWED)
const BORROWED := {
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
# Sizes grow from here, in the joint's own space.
const GROW := {"hat_size":Vector3(0,.2,0),"halo_size":Vector3(0,.42,-.03),"back_size":Vector3.ZERO,"clip_size":Vector3(-.20,.17,.17),"tail_size":Vector3(0,-.030,-.105),"friend_size":Vector3(.47,0,.14),"ground_size":Vector3.ZERO}
# Joints a borrowed piece may hang from.
const BONES := {"shared_hat":["Head"],"shared_back":["Back"],"shared_dress":["Body","Arm_L","Arm_R"],"shared_shoes":["Foot_L","Foot_R","Shin_L","Shin_R"],
	"shared_halo":["Head"],"shared_clip":["Head"],"shared_face":["Head"],"shared_eyes":["Eye_L","Eye_R"],"shared_neck":["Body"],"shared_wrist":["Forearm_L","Forearm_R"],
	"shared_cape":["Body"],"shared_waist":["Body"],"shared_tail":["Body"],"shared_earring":["Head"],"shared_mouth":["Head"],"shared_gloves":["Forearm_L","Forearm_R"],"shared_legs":["Foot_L","Foot_R"],"shared_friend":["Stand"],"shared_ground":["Stand"],
	"shared_ears":["Ear_L","Ear_R"],"shared_earcharm":["Ear_L","Ear_R"],"shared_ring":["Forearm_L","Forearm_R"],"shared_over":["Body"],"shared_under":["Body"],"shared_neck2":["Body"],"shared_clip2":["Head"]}
# Which parts of her own cloth each colour of a skin covers, and which are printed.
const SKIN := {"Fur":["Hood"],"Cream":["Arm","Belly","Feet","Tail","Face"],"Trim":["Edge","Seam"]}
const PRINTED := ["Hood","Feet","Tail"]
# Bare body parts that say how much to stretch a borrowed piece.
const BARE := {"Head":"Hood_and_inset_ivory_mask","Body":"Plump_ivory_belly","Arm_L":"Ivory_upper_arm_L","Arm_R":"Ivory_upper_arm_R","Foot_L":"Flat_standing_foot_L","Foot_R":"Flat_standing_foot_R","Forearm_L":"Ivory_plush_paw_L","Forearm_R":"Ivory_plush_paw_R"}
# Pieces pinned to the body that fill the space a shared back piece needs.
const BACK_SLOTS := ["pas_de_deux","petal_bustle","chanterelle_basket","sensu_fan","cream_ribbon_bustle"]
# The fit of model 21's body, which every belt was sewn on.
const SEWN_ON := Transform3D(Vector3(.349505,0,0),Vector3(0,1,0),Vector3(0,0,.260239),Vector3(-.174753,0,-.114119))
# Joints that hang from her body but don't count toward its width.
const LIMBS := ["Head","Back","Arm_L","Arm_R","Leg_L","Leg_R"]
# Head slots that are part of her face or hood, not something a hat replaces.
const FACE_SLOTS := ["face","embroid","patchwork","cheek","eyewear","hood_","expression","finish","lash","blush"]

var entry:Dictionary={}
var _model:Node3D
var _player:AnimationPlayer
var _moves:=Moves.new()
var _clip:=""
var _time:=0.
var _clock:=0.
var _life:=Life.new()
var _pure:={} # the pose before the springs, which the next move blends from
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
var _swings:Array[Node3D]=[]
var _drift:=0.
var _lamp:OmniLight3D
var _grown:Dictionary={}
var _ears:Array[MeshInstance3D]=[]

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
	var made:Array=SHARED[at[0]][at[1]]
	if Designs.TUNE.has(at[0]):return []
	if made.size()==1 or made[1] is Dictionary:
		var colors:Dictionary=Props.COLORS[at[1]] if made.size()==1 else made[1]
		return [at[2],at[2].capitalize(),colors[at[2]]] if colors.has(at[2]) else []
	for row in find_entry(made[1]).dyes:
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
		elif mesh.get_parent().name.begins_with("Ear_"):_ears.append(mesh)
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
	var puff:MeshInstance3D=_model.find_child("Small_back_puff",true,false)
	puff.visible=not _covered("",puff)
	for mesh in _ears:mesh.visible=not _state.get("shared",{}).has("shared_ears")
	for spot in SHARED:
		if not Designs.TUNE.has(spot):_wear_shared(spot,_state.get("shared",{}).get(spot,""))
	_fit_to_outfit()
	var colors:Dictionary=_state.get("dyes",{})
	for part in _dyes:_paint(_dyes[part],colors.get(part,""))
	_paint_skin(colors)
	for spot in _shared:
		if spot in ["shared_skin","shared_print"]:continue
		var parts:=_shared_parts(spot)
		for part in parts:_paint(parts[part],colors.get(part,""))
	_paint_print(colors)
	if _tuned("ear_match",0.)>0.:
		var hood:MeshInstance3D=_model.find_child(BARE.Head,true,false)
		for i in hood.mesh.get_surface_count():
			var mat:=hood.get_active_material(i)
			if mat.resource_name.begins_with("Hood"):
				for ref in _shared_parts("shared_ears").get("shared_ears/%s/Fluff ear"%_shared.shared_ears.id,[]):ref[0].set_surface_override_material(ref[1],mat)

func _paint(refs:Array,color:String)->void:
	var dyed:BaseMaterial3D=null
	for ref in refs:
		if not color.is_empty() and dyed==null:
			dyed=ref[2].duplicate()
			dyed.albedo_color=Color(Color(color),ref[2].albedo_color.a)
			if dyed.emission_enabled and dyed.resource_name.begins_with("Glow"):dyed.emission=Color(color)
		ref[0].set_surface_override_material(ref[1],dyed)

# A skin goes over her own cloth, under any colour she picked herself.
func _paint_skin(colors:Dictionary)->void:
	if not _shared.has("shared_skin"):return
	var id:String=_shared.shared_skin.id
	var made:Array=SHARED.shared_skin[id]
	var tone:=func(name_:String)->Color:return Color(colors.get("shared_skin/%s/%s"%[id,name_],made[1][name_]))
	var zoom:=_tuned("skin_print")
	for part in SKIN:
		for cloth in _dyes:
			var kind:String=cloth.get_slice(" ",0)
			if kind not in SKIN[part] or colors.has(cloth):continue
			for ref in _dyes[cloth]:ref[0].set_surface_override_material(ref[1],skin_material(ref[2],tone.call(part),id if kind in PRINTED and zoom>0. else "",tone.call("Print"),zoom))

# Her own drawing, over the dress she wears, or over her suit when there is none.
static var prints := "user://play/prints/"
static var _pictures := {}

static func forget_print(id:String)->void:_pictures.erase(prints+id)
static func print_picture(id:String)->Texture2D:
	var path:=prints+id
	if not _pictures.has(path):
		if not FileAccess.file_exists(path+".png"):return null
		var image:=Image.load_from_file(path+".png")
		if image==null or image.is_empty():return null
		image.generate_mipmaps()
		_pictures[path]=ImageTexture.create_from_image(image)
	return _pictures[path]

func _print_on()->Array:
	var size:=func(mesh:MeshInstance3D)->float: # tall before wide, so a lace hem never wins
		var box:=mesh.get_aabb().size*(mesh.basis.get_scale())
		return box.x*box.y*box.y
	if _shared.has("shared_dress"):
		var parts:=_shared_parts("shared_dress")
		var best:Array=[]
		for part in parts:
			if best.is_empty() or parts[part].map(func(r):return size.call(r[0])).max()>best.map(func(r):return size.call(r[0])).max():best=parts[part]
		return best
	var dress:MeshInstance3D=null
	for slot in _slots:
		for mesh:MeshInstance3D in _slots[slot]:
			if mesh.visible and mesh.get_parent().name=="Body" and slot not in BACK_SLOTS and (dress==null or size.call(mesh)>size.call(dress)):dress=mesh
	if dress and dress.get_aabb().size.y>.16:return range(dress.mesh.get_surface_count()).map(func(i):return [dress,i])
	var out:=[]
	for cloth in _dyes:
		if cloth.get_slice(" ",0) in PRINTED:out.append_array(_dyes[cloth])
	return out

func _paint_print(colors:Dictionary)->void:
	if not _shared.has("shared_print"):return
	var id:String=_shared.shared_print.id
	var picture:=print_picture(id)
	if picture==null:return
	for ref in _print_on():
		var cloth:BaseMaterial3D=ref[0].get_active_material(ref[1]).duplicate()
		cloth.albedo_color=Color(colors.get("shared_print/%s/Tint"%id,"#FFFFFF"))
		cloth.albedo_texture=picture
		cloth.normal_enabled=false
		cloth.detail_enabled=false
		cloth.uv1_triplanar=true
		cloth.uv1_triplanar_sharpness=6.
		cloth.uv1_scale=Vector3.ONE*5.*_tuned("print_size")
		ref[0].set_surface_override_material(ref[1],cloth)

# What a mesh may be drawn with: its own cloth, and that cloth under a printed skin.
static func worn_materials(mesh:MeshInstance3D)->Array:
	var out:=[]
	for i in mesh.mesh.get_surface_count():
		var own:Material=mesh.mesh.surface_get_material(i)
		out.append(own)
		if own.resource_name.get_slice(" ",0) in SKIN.values().reduce(func(a,b):return a+b,[]):
			for id in ["",SHARED.shared_skin.keys()[0]]:out.append(skin_material(own,Color.WHITE,id,Color.WHITE))
	return out

static func skin_material(own:BaseMaterial3D,color:Color,print_:String,ink:Color,zoom:=1.)->BaseMaterial3D:
	var out:BaseMaterial3D=own.duplicate()
	out.albedo_color=color
	out.albedo_texture=null
	if print_.is_empty():return out
	var dot:=Image.create(1,1,false,Image.FORMAT_RGBA8)
	dot.fill(ink)
	out.normal_enabled=false
	out.uv1_triplanar=true
	out.uv1_triplanar_sharpness=6.
	out.uv1_scale=Vector3.ONE*6.*zoom
	out.detail_enabled=true
	out.detail_mask=load(DIR+"shared/print_%s.res"%print_)
	out.detail_albedo=ImageTexture.create_from_image(dot)
	return out

func _shared_parts(spot:String)->Dictionary:
	var out:={}
	if spot=="shared_skin":
		for part in SHARED.shared_skin[_shared[spot].id][1]:
			out["%s/%s/%s"%[spot,_shared[spot].id,part]]=_dyes[_dyes.keys().filter(func(k):return k.get_slice(" ",0) in SKIN.get(part,["Hood"]))[0]]
		return out
	if spot=="shared_print":return {"shared_print/%s/Tint"%_shared[spot].id:_print_on()}
	for node in _shared[spot].nodes:
		for mesh:MeshInstance3D in node.find_children("*","MeshInstance3D",true,false):
			for i in mesh.mesh.get_surface_count():
				var mat:Material=mesh.mesh.surface_get_material(i)
				out.get_or_add("%s/%s/%s"%[spot,_shared[spot].id,mat.resource_name],[]).append([mesh,i,mat])
	return out

# Her own hat, bag, dress or shoes step aside while a borrowed one is on. A
# tail or cape needs the bag's place too.
func _covered(slot:String,mesh:Node)->bool:
	var worn:Dictionary=_state.get("shared",{})
	if (worn.has("shared_back") or worn.has("shared_tail") or worn.has("shared_cape")) and (slot in BACK_SLOTS or _model.find_child("Back",true,false).is_ancestor_of(mesh)):return true
	var joint:=str(mesh.get_parent().name)
	if worn.has("shared_dress") and joint in ["Body","Arm_L","Arm_R","Leg_L","Leg_R"] or (worn.has("shared_shoes") or worn.has("shared_legs")) and joint in BONES.shared_shoes:return true
	if worn.has("shared_face") and "eyewear" in slot:return true
	if worn.has("shared_ears") and joint.begins_with("Ear_"):return true
	if worn.has("shared_tail") and mesh.name=="Small_back_puff":return true
	if worn.has("shared_gloves") and "mitten" in slot:return true
	# A new hair clip needs the place of her own on that side.
	var head:Node3D=_model.find_child("Head",true,false)
	if (worn.has("shared_clip") or worn.has("shared_clip2")) and head.is_ancestor_of(mesh) and not joint.begins_with("Ear_") and not joint.begins_with("Eye_") and not FACE_SLOTS.any(func(word):return word in slot):
		var side:float=(_within(head,mesh)*mesh.get_aabb()).get_center().x
		if worn.has("shared_clip") and side<-.10 or worn.has("shared_clip2") and side>.10:return true
	return worn.has("shared_hat") and head.is_ancestor_of(mesh) and not FACE_SLOTS.any(func(word):return word in slot)

static func shared_path(spot:String,id:String)->String:return DIR+"shared/%s_%s.scn"%["patch" if Designs.PLACES.has(spot) else "held" if spot.begins_with("hold_") else Designs.LAYERS.get(spot,spot),id]

# Maps a unit box to a bare body part, so a piece cut for one model fits another.
# A dress keeps its height: every model's legs start at the same place.
static func fit(bone:Node)->Transform3D:
	if not BARE.has(str(bone.name)):return Transform3D.IDENTITY
	var box:AABB=bone.get_node(BARE[str(bone.name)]).get_aabb()
	if bone.name=="Body":
		box.position.y=0.
		box.size.y=1.
	return Transform3D(Basis.from_scale(box.size),box.position)

# "Stand" is the floor she stands on, which is the model itself.
static func joint_of(model:Node3D,joint:String)->Node3D:return model if joint=="Stand" else model.find_child(joint,true,false)

# Every sewn or borrowed piece there is, for tools and tests.
static func warm_paths()->Array:
	var out:={}
	for spot in SHARED:
		if BONES.has(spot) or spot=="shared_aura" or Designs.PLACES.has(spot):
			for id in SHARED[spot]:out[shared_path(spot,id)]=true
	for id in SHARED.hold_right:
		if not Props.HELD.has(id):out[shared_path("hold_right",id)]=true
	return out.keys()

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
			var bone:=joint_of(_model,str(part.name))
			var copy:Node3D=part.duplicate()
			copy.transform=fit(bone)
			bone.add_child(copy)
			nodes.append(copy)
		piece.free()
	elif spot=="shared_aura" or Designs.PLACES.has(spot):
		var piece:Node3D=load(shared_path(spot,id)).instantiate()
		var motes:=piece.get_children()
		var kinds:=motes.size()-1
		var on:Node3D=_model if spot=="shared_aura" else _model.find_child(Designs.PLACES[spot][1],true,false)
		for i in (int(SHARED.shared_aura[id][3]*Designs.TUNE.aura_amount[1].many[1]) if spot=="shared_aura" else 1):
			nodes.append(motes[i%maxi(1,kinds)].duplicate())
		if spot=="shared_aura":nodes.append(motes[kinds].duplicate())
		for node in nodes:on.add_child(node)
		piece.free()
	elif spot not in ["shared_skin","shared_print"]:
		if Props.HELD.has(id):nodes.append(Props.build(id))
		else:
			var piece:Node3D=load(shared_path(spot,id)).instantiate()
			nodes.append(piece.get_child(0).duplicate())
			piece.free()
		_moves.nodes.Body.add_child(nodes[0])
	_shared[spot]={"id":id,"nodes":nodes}

func _tuned(slot:String,normal:=1.)->float:
	if not Designs.TUNE[slot][2].is_empty() and not Designs.TUNE[slot][2].any(func(spot):return _shared.has(spot)):return normal
	var choice:String=_state.get("shared",{}).get(slot,"")
	return Designs.TUNE[slot][1][choice][1] if not choice.is_empty() else normal

# Sizes, patches and necklaces, once everything she wears is on.
func _fit_to_outfit()->void:
	_swings.clear()
	for spot in _shared:
		for node in _shared[spot].nodes:
			for label in ["flap_*","spin","float","hop","bob"]:_swings.append_array(node.find_children(label,"Node3D",true,false))
	for slot in GROW:
		var spot:String=Designs.TUNE[slot][2][0]
		if _shared.has(spot):
			for node:Node3D in _shared[spot].nodes:
				var grow:=Basis.from_scale(Vector3.ONE*_tuned(slot))
				node.transform=Transform3D(grow,GROW[slot]-grow*GROW[slot])*fit(node.get_parent())
	for slot in ["eye_size","ear_size"]:
		for joint in (["Eye_L","Eye_R"] if slot=="eye_size" else ["Ear_L","Ear_R"]):
			for mesh in _model.find_child(joint,true,false).get_children():
				if not mesh is MeshInstance3D and not _is_shared(mesh,"shared_eyes") and not _is_shared(mesh,"shared_ears"):continue
				if not _grown.has(mesh):_grown[mesh]=mesh.transform
				mesh.transform=Transform3D(Basis.from_scale(Vector3.ONE*_tuned(slot)),Vector3.ZERO)*_grown[mesh]
	if _shared.has("shared_friend") and _tuned("friend_side")<0.:
		for node:Node3D in _shared.shared_friend.nodes:node.position.x-=2.*GROW.friend_size.x
	if _shared.has("shared_clip2"):
		var node:Node3D=_shared.shared_clip2.nodes[0]
		node.transform=Transform3D(Basis.from_scale(Vector3(-1,1,1)))*fit(node.get_parent())
	if _shared.has("shared_ring"):
		# Every paw, and any glove on it, is round in its own way.
		var hung:=_hide_worn(["shared_ring","shared_wrist"])
		for node:Node3D in _shared.shared_ring.nodes:
			var joint:=str(node.get_parent().name)
			var side:=-1. if joint.ends_with("L") else 1.
			var turn:=Basis(Quaternion(Vector3.DOWN,Vector3(side*.52,-.72,.46).normalized()))
			var middle:=Vector3(side*.012,-.024,.010)+turn*Vector3(0,-.044,0)
			var shift:=Vector3.ZERO
			var wide:=0.
			for i in 8:
				var out:=turn*Vector3(sin(TAU*i/8.),0,cos(TAU*i/8.))
				var r:=(_touch(joint,middle+out*.3,-out).origin-middle).dot(out)
				if r<.02 or r>.11:r=.0525
				shift+=out*r*.25
				wide+=r/8.
			# The hoop is sewn .0575 wide, so its middle runs in the fur.
			var grow:=Basis.from_scale(Vector3.ONE*wide/.0575)
			node.transform=Transform3D(grow,middle+shift-grow*middle)*fit(node.get_parent())
		for part in hung:part.show()
	# Outer layers first, so belts and then necklaces lie on top of them.
	for spot in ["shared_over","shared_waist"]:
		if not _shared.has(spot):continue
		var node:Node3D=_shared[spot].nodes[0]
		var hung:=_hide_worn([spot,"shared_waist","shared_cape","shared_tail","shared_neck","shared_neck2","shared_under"])
		# As wide and deep as whatever dress she has on, plus a hair. A bag on one hip does not count.
		var reach:=[Vector3.RIGHT,Vector3.LEFT,Vector3.BACK,Vector3.FORWARD].map(func(d):return absf(_touch("Body",Vector3(0,.052,0)+d,-d,true).origin.dot(d)))
		for part in hung:part.show()
		var wide:=clampf((minf(reach[0],reach[1])+.006)/.200,.85,1.5)
		var deep:=clampf(((reach[2]+reach[3])*.5+.006)/.164,.85,1.6)
		node.transform=Transform3D(Basis.from_scale(Vector3(wide,1,deep)),Vector3(0,0,(reach[2]-reach[3])*.5-.016*deep))*SEWN_ON
	if _shared.has("shared_neck") or _shared.has("shared_neck2"):
		var hung:=_hide_worn(["shared_neck","shared_neck2"])
		var hit:=_touch("Body",Vector3(0,.145,1),Vector3(0,0,-1))
		for part in hung:part.show()
		# Only its front moves out to clear a collar or bib.
		var room:=clampf(hit.origin.z+.012-.150,0.,.09)
		for spot in ["shared_neck","shared_neck2"]:
			if not _shared.has(spot):continue
			var node:Node3D=_shared[spot].nodes[0]
			# The second one hangs lower and a little wider than the first.
			var layer:=Transform3D(Basis.from_scale(Vector3(1.10,1.,1.10)),Vector3(0,-.030,.004)) if spot=="shared_neck2" else Transform3D.IDENTITY
			node.transform=Transform3D(Basis.from_scale(Vector3(1,1,1.+room/.30)),Vector3(0,0,room*.5))*layer*fit(node.get_parent())
	if _shared.has("shared_earcharm"):
		for node:Node3D in _shared.shared_earcharm.nodes:node.transform=_touch(str(node.get_parent().name),Vector3.ZERO,Vector3.FORWARD)
	for spot in Designs.PLACES:
		if not _shared.has(spot):continue
		var place:Array=Designs.PLACES[spot]
		var node:Node3D=_shared[spot].nodes[0]
		node.hide()
		var at:=_touch(place[1],place[2],place[3])
		node.show()
		node.transform=at*Transform3D(Basis(Vector3.BACK,deg_to_rad(_tuned("patch_tilt",0.))).scaled(Vector3.ONE*place[4]*_tuned("patch_size")),Vector3.ZERO)
	if _lamp:_lamp.hide()
	if _shared.has("shared_aura"):
		if _lamp==null:
			_lamp=OmniLight3D.new()
			_lamp.position=Vector3(0,.5,-.35)
			_lamp.omni_range=1.9
			_model.add_child(_lamp)
		var glow:=_tuned("aura_glow")
		_lamp.visible=glow>0.
		_lamp.light_energy=.45*glow
		_lamp.light_color=Color(_state.get("dyes",{}).get("shared_aura/%s/Glow light"%_shared.shared_aura.id,SHARED.shared_aura[_shared.shared_aura.id][1]["Glow light"]))
		var halo:Node3D=_shared.shared_aura.nodes[-1]
		halo.visible=glow>0.
		halo.position=Vector3(0,.62,0)
		halo.scale=Vector3.ONE*(.65+.35*glow)

func _hide_worn(spots:Array)->Array:
	var out:=[]
	for spot in spots:
		if _shared.has(spot):out.append_array(_shared[spot].nodes)
	for part in out:part.hide()
	return out

func _is_shared(node:Node,spot:String)->bool:return _shared.has(spot) and node in _shared[spot].nodes

static func _within(bone:Node3D,mesh:Node3D)->Transform3D:
	var at:=mesh.transform
	var up:=mesh.get_parent()
	while up!=bone:
		at=up.transform*at
		up=up.get_parent()
	return at

# Where a line toward this joint first meets what she shows there, facing out.
func _touch(joint:String,from:Vector3,toward:Vector3,trunk:=false)->Transform3D:
	var bone:Node3D=_model.find_child(joint,true,false)
	var meshes:=bone.find_children("*","MeshInstance3D",true,false).filter(func(m):
		if not m.is_visible_in_tree():return false
		if trunk and LIMBS.any(func(limb):return _model.find_child(limb,true,false).is_ancestor_of(m)):return false
		# Faces and ears take a sticker on the hood itself, not on a hat or glasses.
		if joint=="Head":return str(m.name)==BARE.Head
		if joint.begins_with("Ear") and _shared.has("shared_ears"):return _shared.shared_ears.nodes.any(func(n):return n.is_ancestor_of(m))
		if joint.begins_with("Ear"):return str(m.name).begins_with("Padded_ear") or m.get_meta("extras",{}).get("wardrobe_slot","").begins_with("ear_facing")
		return true)
	var starts:=[from]
	if joint.begins_with("Ear"):
		# Every ear is folded its own way: aim at its middle, then around it.
		var pad:MeshInstance3D=meshes[0] if _shared.has("shared_ears") else meshes.filter(func(m):return str(m.name).begins_with("Padded_ear"))[0]
		var box:=_within(bone,pad)*pad.get_aabb()
		starts=[Vector2(.5,.62),Vector2(.4,.62),Vector2(.6,.62),Vector2(.5,.45),Vector2(.35,.4),Vector2(.65,.4),Vector2(.5,.8)].map(func(q):return Vector3(box.position.x+box.size.x*q.x,box.position.y+box.size.y*q.y,1.))
	var best:=Transform3D(Basis.looking_at(toward),from+toward*.85)
	for start in starts:
		var near:=INF
		for mesh:MeshInstance3D in meshes:
			var at:=_within(bone,mesh)
			var back:=at.affine_inverse()
			if mesh.get_aabb().intersects_ray(back*start,back.basis*toward)==null:continue
			var hit:=mesh.mesh.generate_triangle_mesh().intersect_ray(back*start,(back.basis*toward).normalized())
			if hit.is_empty():continue
			var p:Vector3=at*hit.position
			if start.distance_to(p)>=near:continue
			near=start.distance_to(p)
			var out:Vector3=(back.basis.transposed()*hit.normal).normalized()
			if out.dot(toward)>0.:out=-out
			best=Transform3D(Basis.looking_at(-(out-toward)),p-toward*(.005 if joint=="Head" else 0.))
		if near<INF:break
	return best

# Wings flap, halos turn and the aura drifts around her.
func _sway(dt:float,speed:float,still:bool)->void:
	for node in _swings:
		if node.name.begins_with("flap"):
			var small:=str(node.get_parent().name).begins_with("Mote")
			var beat:=sin(_clock*(11. if small else 2.3+2.*minf(speed,1.5)))
			node.rotation.y=(1. if node.name.ends_with("l") else -1.)*((.55+.55*beat) if small else (.10+.20*beat))
		elif node.name=="spin":node.rotation.y=_clock*.5
		elif node.name=="hop":node.position.y=.045*maxf(0.,sin(_clock*(3.+3.*minf(speed,1.5))))
		elif node.name=="bob":node.position.y=.025*sin(_clock*1.9)
		else:node.rotation.z=.05*sin(_clock*1.4)
	if not _shared.has("shared_aura"):return
	_drift+=0. if still else dt*_tuned("aura_speed")
	var motes:Array=_shared.shared_aura.nodes
	var row:Array=SHARED.shared_aura[_shared.shared_aura.id]
	var count:=int(row[3]*_tuned("aura_amount"))
	for i in motes.size()-1:
		motes[i].visible=i<count
		if i<count:motes[i].transform=_mote(row[2],i,count,_drift,_tuned("aura_size"))
	motes[-1].scale=Vector3.ONE*(.65+.35*_tuned("aura_glow"))*(1.+.04*sin(_drift*1.6))

static func _mote(style:String,i:int,count:int,t:float,size:float)->Transform3D:
	var k:=fposmod(i*.618034,1.)
	var a:=TAU*i/count
	var r:=.60+.08*sin(i*2.4)
	var y:=0.
	var spin:=Vector3(.2*sin(t+i),.7*sin(t*.8+i*1.7),.25*sin(t*.9+i*2.3))
	var fade:=1.
	match style:
		"orbit":
			# A tilted ring: low in front, high behind, clear of her face.
			a+=t*.45
			y=.72-.46*cos(a)+.10*sin(i*2.7)+.03*sin(t*1.7+i)
		"rings":
			var turn:=1. if i%2==0 else -1.
			a=turn*(a+t*.5)
			r=.52+.10*(i%2)
			y=.70-.44*cos(a)+turn*.30*sin(a)
		"drift":
			a+=.35*sin(t*.35+i*2.1)
			y=.12+1.25*k+.09*sin(t*.7+i*1.3)
			fade=.55+.45*sin(t*1.9+i*2.6)
		"flutter":
			a+=t*.38+.3*sin(t*.9+i)
			y=.25+1.0*k+.10*sin(t*1.5+i*2.)
			spin=Vector3(-.5,a+PI*.5,.2*sin(t*2.+i))
		"fall","rise","spiral":
			var f:=fposmod(k+t*(.11 if style=="fall" else .10),1.)
			if style=="spiral":f=fposmod(float(i)/count+t*.07,1.)
			y=lerpf(1.55,.03,f) if style=="fall" else lerpf(.05,1.5,f)
			a=a+.4*sin(t*.6+i*1.9) if style!="spiral" else f*TAU*2.+t*.5
			fade=smoothstep(0.,.12,f)*smoothstep(1.,.88,f)
			if style=="fall":spin=Vector3(t*.8+i,t*.6+i*2.,.5*sin(t+i))
	# Nothing big floats in front of her face.
	if cos(a)>0. and y>.38 and y<1.2:fade*=1.-.85*smoothstep(.55,.85,cos(a))
	return Transform3D(Basis.from_euler(spin).scaled_local(Vector3.ONE*maxf(.02,fade)*size*(.8+.4*k)),Vector3(sin(a)*r,y,cos(a)*r))

func get_options()->Array[Dictionary]:
	var out:Array[Dictionary]=[]
	for spot in SHARED:
		var tune:Array=Designs.TUNE.get(spot,[])
		if tune.size()>0 and not tune[2].is_empty() and not tune[2].any(func(s):return _shared.has(s)):continue
		var choices:=[{"id":"original","name":"Normal" if tune.size()>0 else "Her own" if BORROWED.has(spot) and BONES.has(spot) else "Empty" if BORROWED.has(spot) else "None"}]
		for id in SHARED[spot]:choices.append({"id":id,"name":SHARED[spot][id][0]})
		out.append({"slot":spot,"label":_label(spot),"choices":choices})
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
			out.append({"id":part,"name":dye[1],"default":dye[2],"group":_label(spot)})
	return out

static func _label(spot:String)->String:
	if Designs.TUNE.has(spot):return Designs.TUNE[spot][0]
	return Designs.PLACES[spot][0] if Designs.PLACES.has(spot) else Designs.LABELS.get(spot,SHARED_LABELS.get(spot,spot))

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
			for label in _moves.nodes:_from[label]=_pure.get(label,_moves.nodes[label].transform)
			_blend=0.
			if again:_life.pop(1.3 if not clip.begins_with("idle") else .5)
		_mood=mood
	_clip=clip
	_time=time
	var p:={}
	if move.is_empty():
		_play(clip,dt,speed,again)
	else:
		if still:time=0. if clip.begins_with("idle_") else move[3][move[3].size()/2][0]
		p=Moves.pose(clip,time)
		if not still:
			# The head follows the body, and the ears follow the head.
			var late:=Moves.pose(clip,time-.05)
			if late.has("h"):p["h"]=late.h
			late=Moves.pose(clip,time-.11)
			for ear in ["e","eL","eR"]:
				if late.has(ear):p[ear]=late[ear]
		if clip.begins_with("idle_"):
			p["s"]=p.get("s",Vector3.ZERO)+Vector3(0,.003*sin(_clock*2.),0)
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
	if not still and p.get("eyes",0.)>-.3:p["eyes"]=maxf(p.get("eyes",0.),_life.blink(dt))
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
	_moves.keep_off_floor(Gaits.FOOT_Y)
	for label in _moves.nodes:_pure[label]=_moves.nodes[label].transform
	if still:_life.settle(_model,HEIGHT_SCALE)
	else:
		var stride:=-1.
		if clip=="walk":stride=(_player.current_animation_position-WALK_START)/WALK_CYCLE
		elif Gaits.GAITS.has(clip):stride=_player.current_animation_position
		var feel:="seat" if clip.begins_with("idle_seat_") else ("calm" if clip in ["idle","neutral"] else "busy")
		_life.step(_model,_moves,dt,HEIGHT_SCALE,feel,stride,_energy())
	for side in carried:carried[side].nodes[0].transform=_moves.held(side,Props.PLACE.get(carried[side].id,[Vector3(0,.03,.02),Vector3(12,0,-22)]))
	_stage(clip,options,time,still)
	_sway(dt,speed,still)

# Sleepy and sad Melodies move less, excited ones more.
func _energy()->float:return {"sleepy":.45,"sad":.55,"calm":.7,"excited":1.45,"happy":1.2}.get(_mood,1.)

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
