extends Node3D
## Sparse, locally saved selections. All existing character mesh resources
## remain immutable; recolouring duplicates only per-instance material overrides.
const Accessories=preload("res://scene/wardrobe_accessories.gd")
const OPTIONS := [
	{"slot":"hat","label":"Headwear","choices":[{"id":"original","name":"Original ears"},{"id":"berry_beret","name":"Berry beret"},{"id":"flower_crown","name":"Flower crown"},{"id":"cloud_sleep_cap","name":"Cloud sleep cap"},{"id":"lace_sunbonnet","name":"Lace sunbonnet"}]},
	{"slot":"bow","label":"Bow charms","choices":[{"id":"original","name":"Original ribbon"},{"id":"lace_bow","name":"Lace ribbon brooch"},{"id":"star_bow","name":"Star & heart charm"},{"id":"almond_biscuit_brooch","name":"Almond biscuit brooch"},{"id":"butterfly_ribbon","name":"Butterfly ribbon"}]},
	{"slot":"bag","label":"Bag accessories","choices":[{"id":"original","name":"Original satchel"},{"id":"heart_pouch","name":"Little heart pouch"},{"id":"blossom_satchel","name":"Blossom coin purse"},{"id":"shell_macaron_purse","name":"Shell macaron purse"},{"id":"love_letter_pouch","name":"Love-letter pouch"}]},
	{"slot":"neck","label":"Collars & capes","choices":[{"id":"original","name":"Original hood ties"},{"id":"petal_collar","name":"Petal lace collar"},{"id":"ribbon_cape","name":"Ribbon cape"},{"id":"sailor_lace_collar","name":"Sailor lace collar"},{"id":"cloud_shawl","name":"Cloud shawl"}]},
	{"slot":"dress","label":"Full outfit","choices":[{"id":"original","name":"Original plush"},{"id":"berry_market_apron","name":"Berry market apron"},{"id":"picnic_check_dress","name":"Bluebell picnic dress"},{"id":"moonbeam_bed_jacket","name":"Moonbeam bed jacket"},{"id":"tulip_tea_frock","name":"Tulip tea frock"},{"id":"almond_bakery_pinafore","name":"Almond bakery pinafore"},{"id":"ribbon_ballet_tutu","name":"Ribbon ballet tutu"},{"id":"rain_garden_coat","name":"Rain garden coat"},{"id":"sailor_day_dress","name":"Sailor day dress"},{"id":"cloud_sleep_set","name":"Cloud sleep set"},{"id":"photo_booth_gown","name":"Photo booth snapshot dress"}]},
	{"slot":"wrist_left","label":"Left wrist","choices":[{"id":"original","name":"Original cuff"},{"id":"pearl_bracelet","name":"Pearl heart bracelet"},{"id":"flower_bracelet","name":"Flower bracelet"},{"id":"candy_daisy_cuff","name":"Candy daisy cuff"},{"id":"ribbon_bell_cuff","name":"Ribbon bell cuff"}]},
	{"slot":"wrist_right","label":"Right wrist","choices":[{"id":"original","name":"Original cuff"},{"id":"pearl_bracelet","name":"Pearl heart bracelet"},{"id":"flower_bracelet","name":"Flower bracelet"},{"id":"candy_daisy_cuff","name":"Candy daisy cuff"},{"id":"ribbon_bell_cuff","name":"Ribbon bell cuff"}]},
	{"slot":"sticker","label":"Hood appliqué","choices":[{"id":"original","name":"Original hood"},{"id":"hood_heart","name":"Quilted heart patch"},{"id":"hood_star","name":"Embroidered star patch"},{"id":"moonfelt_patch","name":"Moon felt patch"},{"id":"berry_ribbon_patch","name":"Berry ribbon patch"}]}
]
const COLORS := [
	{"id":"hood","name":"Pink hood & ears","default":"#EA8FA9"},
	{"id":"face","name":"Face fur","default":"#FFF3DF"},
	{"id":"body","name":"Body fur","default":"#FFF3DF"},
	{"id":"blush","name":"Blush","default":"#EFAFBC"},
	{"id":"bow","name":"Ribbon & bow","default":"#F4D77D"},
	{"id":"bag","name":"Berry satchel","default":"#ECA7B6"},
	{"id":"paws","name":"Paw pads","default":"#E891AE"},
	{"id":"eyes","name":"Eyes","default":"#432B2A"},
	{"id":"mouth","name":"Embroidered smile","default":"#432B2A"},
	{"id":"nose","name":"Nose","default":"#E7B746"},
	{"id":"embroidery","name":"Hood stitches","default":"#C77589"},
	{"id":"cuffs","name":"Original cuffs","default":"#EDAFBF"},
	{"id":"berry","name":"Held strawberry","default":"#E45068"},
	{"id":"berry_leaves","name":"Strawberry leaves","default":"#72A47C"},
	{"id":"berry_seeds","name":"Strawberry seeds","default":"#F7DC96"},
	{"id":"ear_pin","name":"Ear flower pin","default":"#ECA7B6"},
	{"id":"patches","name":"Felt patches & badges","default":"#ECA7B6"},
	{"id":"outfit_primary","name":"New outfit colour","default":"#DFA3BB"},
	{"id":"outfit_trim","name":"New outfit trim","default":"#FFF0D7"}
]
signal changed(state:Dictionary)
var last_error:=""
var _room:Node3D
var _model:Node3D
var _anchors:Dictionary={}
var _parts:Dictionary={}
var _references:Dictionary={}
var _wearables:Dictionary={}
var _state:Dictionary={}

const DRESS_SWATCHES:={
	"berry_market_apron":["#CB647B","#FFF0D1"],
	"picnic_check_dress":["#79BABB","#FFF1DF"],
	"moonbeam_bed_jacket":["#A194C6","#F2D8AC"],
	"tulip_tea_frock":["#F1BD85","#F9DFE5"],
	"almond_bakery_pinafore":["#CC936E","#FFF1D2"],
	"ribbon_ballet_tutu":["#D686AE","#FFE6ED"],
	"rain_garden_coat":["#8FCBB9","#E8BF75"],
	"sailor_day_dress":["#799CB8","#FFF3DF"],
	"cloud_sleep_set":["#9A9BC8","#F7E6D1"],
	"photo_booth_gown":["#F1A0B8","#FFF7EA"]
}

# Choice-specific new palettes. Existing legacy accessory palettes
# remain unchanged when users reopen old sparse wardrobe saves.
const EXTRA_SWATCHES:={
	"cloud_sleep_cap":["#929BC9","#F8EDD9"],"lace_sunbonnet":["#E4BFA0","#FFF4DB"],
	"almond_biscuit_brooch":["#C79463","#FFF2C7"],"butterfly_ribbon":["#B39BCA","#EDE5E9"],
	"shell_macaron_purse":["#C79EC6","#F3EDDF"],"love_letter_pouch":["#E29EAD","#FFF2D9"],
	"sailor_lace_collar":["#7DABC1","#FFF1DF"],"cloud_shawl":["#B5A4C5","#F6E6DF"],
	"candy_daisy_cuff":["#CB86A8","#FFF2D8"],"ribbon_bell_cuff":["#B2A0CF","#EFCD8E"],
	"moonfelt_patch":["#A4A4CE","#F6D787"],"berry_ribbon_patch":["#DE7489","#FDEBD8"]
}
static func _component(slot:String,choice:String,colors:Dictionary,component:String,own:=true)->String:
	var i:=0 if component=="primary" else 1
	var default_color:String=DRESS_SWATCHES[choice][i] if slot=="dress" and DRESS_SWATCHES.has(choice) else ["#DFA3BB","#FFF0D7"][i]
	if EXTRA_SWATCHES.has(choice):default_color=EXTRA_SWATCHES[choice][i]
	return colors.get(slot+"_"+component,colors.get("outfit_"+component,default_color)) if own else colors.get("outfit_"+component,default_color)

static func _is_choice(slot:String,choice:String)->bool:
	for option in OPTIONS:
		if option.slot!=slot:continue
		for item in option.choices:
			if item.id==choice and choice!="original":return true
	return false

static func _is_part(part:String)->bool:
	for color in COLORS:
		if color.id==part:return true
	for option in OPTIONS:
		if part in [option.slot+"_primary",option.slot+"_trim"]:return true
	return false

static func _hex(value:Variant)->bool:
	if not value is String or value.length()!=7 or value[0]!="#":return false
	for i in range(1,7):
		if value[i].to_upper() not in "0123456789ABCDEF":return false
	return true

static func validate_state(raw:Variant)->Dictionary:
	var invalid:={"ok":false,"state":{}}
	if not raw is Dictionary or raw.size()>2:return invalid
	for key in raw:
		if key not in ["choices","colors"]:return invalid
	var choices:Variant=raw.get("choices",{})
	var colors:Variant=raw.get("colors",{})
	if not choices is Dictionary or choices.size()>OPTIONS.size() or not colors is Dictionary or colors.size()>COLORS.size()+OPTIONS.size()*2:return invalid
	var result:Dictionary={}
	var chosen:Dictionary={}
	var painted:Dictionary={}
	for slot in choices:
		var pick:Variant=choices[slot]
		if not slot is String or not pick is String or not _is_choice(slot,pick):return invalid
		chosen[slot]=pick
	for part in colors:
		var color:Variant=colors[part]
		if not part is String or not _is_part(part) or not _hex(color):return invalid
		painted[part]=color.to_upper()
	if not chosen.is_empty():result["choices"]=chosen
	if not painted.is_empty():result["colors"]=painted
	return {"ok":true,"state":result}

static func is_valid_state(raw:Variant)->bool:return validate_state(raw).ok
static func canonical_state(raw:Variant)->Dictionary:return validate_state(raw).state

func setup(room:Node3D)->bool:
	if _room!=null or not is_instance_valid(room) or not room.has_method("get_wardrobe_anchor"):return _fail("A live character room is required")
	var model:Node3D
	if room.has_method("get_character_model"):model=room.call("get_character_model")
	elif room.has_method("get_character"):
		var actor:Node3D=room.call("get_character")
		model=actor.find_child("My_Melody",true,false) as Node3D
	if not is_instance_valid(model):return _fail("Original character model was not loaded")
	var found:Dictionary={}
	for option in OPTIONS:
		var anchor:Node3D=room.call("get_wardrobe_anchor","hat" if option.slot=="sticker" else option.slot)
		if not is_instance_valid(anchor) or not (model==anchor or model.is_ancestor_of(anchor)):return _fail("Original animated wardrobe anchor missing: "+option.slot)
		found[option.slot]=anchor
	_room=room;_model=model;_anchors=found
	name="MelodyWardrobe"
	_index_materials()
	for def in COLORS:
		if def.id.begins_with("outfit_"):continue
		if not _parts.has(def.id):
			_room=null;_model=null;_anchors.clear();_parts.clear();_references.clear()
			return _fail("Original material role missing: "+def.id)
	last_error=""
	return true

func _fail(message:String)->bool:
	last_error=message
	return false

# Names below are the exact authored V4 node names or stable prefixes.
# Eye glints intentionally remain reflective white, regardless of eye color.
func _part_for(label:String,material:String)->String:
	var s:=label.to_lower()
	var m:=material.to_lower()
	if "eye_glint" in s:return ""
	if "cuff" in s or "wristlace" in s:return "cuffs"
	if "paw_pad" in s or "toe_bean" in s:return "paws"
	if s=="ivory_face_inset":return "face"
	if m=="ivory plush" or "sitting_torso" in s or "mitten_embracing" in s or "cuddling_arm" in s or "seated_foot" in s or "cotton_tail" in s:return "body"
	if s.begins_with("ch_satchel") or s.begins_with("ch_clasp") or s.begins_with("ch_milkribbon") or s.begins_with("ch_rear_shoulder") or s.begins_with("ch_strap"):return "bag"
	if s.begins_with("ch_pin"):return "ear_pin"
	if s.begins_with("ch_bowtail") or s.begins_with("bow_") or "_bow_gather" in s or "wrapped_yellow_bow" in s or "fine_bow_topstitch" in s or "folded_ribbon_tail" in s or s.begins_with("ribbon_charm"):return "bow"
	if "eye_button" in s:return "eyes"
	if "smile" in s:return "mouth"
	if s.begins_with("blush"):return "blush"
	if "oval_nose" in s:return "nose"
	if "hand_sculpted_strawberry" in s:return "berry"
	if "golden_achenes" in s:return "berry_seeds"
	if "calyx_lobe" in s or "fine_midrib" in s or "strawberry_stem" in s:return "berry_leaves"
	if "badge" in s or "hand-sewn_oval_patch" in s or "mini_strawberry_appliqu" in s or s.begins_with("applique_") or s.begins_with("ch_little_heart") or s.begins_with("ch_sidepatch") or s.begins_with("ch_cherry"):return "patches"
	if "strawberry pink brushed fleece" in m or "fitted_hood" in s or "hood_tab" in s or "hood_piping" in s or "soft_plush_ear" in s and not "seam" in s or "floppy_ear" in s and not "stitch" in s:return "hood"
	if "stitch" in s or "seam" in s or "embroidery" in m:return "embroidery"
	return ""

func _index_materials()->void:
	_parts.clear();_references.clear()
	# The set is captured before any wearer props are attached; never scan an
	# accessory MeshInstance3D as if it were source character geometry.
	for node in _model.find_children("*","MeshInstance3D",true,false):
		if node.mesh==null:continue
		for surface in range(node.mesh.get_surface_count()):
			var mat:Material=node.get_active_material(surface)
			if not mat is BaseMaterial3D:continue
			var role:=_part_for(String(node.name),String(mat.resource_name))
			if role.is_empty():continue
			var color:Color=mat.albedo_color
			var ref:Dictionary={"node":node,"surface":surface,"material":mat,"base_color":color,"override":node.get_surface_override_material(surface),"whole":node.material_override}
			if not _parts.has(role):_parts[role]=[]
			_parts[role].append(ref)
			# Prefer the first authored primary part, not a later seam or accent.
			if not _references.has(role):_references[role]=color

func get_options()->Array[Dictionary]:
	var output:Array[Dictionary]=[]
	for item in OPTIONS:output.append(item.duplicate(true))
	return output

func get_color_parts()->Array[Dictionary]:
	var output:Array[Dictionary]=[]
	for source in COLORS:
		var item:Dictionary=source.duplicate(true)
		if _references.has(item.id):
			item.default="#"+(_references[item.id] as Color).to_html(false).to_upper()
		item["group"]="Outfit defaults" if String(item.id).begins_with("outfit_") else "Character"
		output.append(item)
	var colors:Dictionary=_state.get("colors",{})
	for option in OPTIONS:
		for component in ["primary","trim"]:
			output.append({"id":option.slot+"_"+component,"name":option.label+(" colour" if component=="primary" else " trim"),"group":option.label,"slot":option.slot,"default":_component(option.slot,_state.get("choices",{}).get(option.slot,""),colors,component,false)})
	return output

func get_state()->Dictionary:return _state.duplicate(true)

func set_choice(slot:String,choice:String)->bool:
	if not is_instance_valid(_room):return _fail("Wardrobe not ready")
	var valid_slot:=false
	for slot_def in OPTIONS:
		if slot_def.slot==slot:valid_slot=true;break
	if not valid_slot or choice!="original" and not _is_choice(slot,choice):return _fail("Unknown outfit choice")
	var next:=get_state()
	var selected:Dictionary=next.get("choices",{})
	if choice=="original":selected.erase(slot)
	else:selected[slot]=choice
	next["choices"]=selected
	return set_state(next)

func set_color(part:String,color:String)->bool:
	if not is_instance_valid(_room) or not _is_part(part) or not color.is_empty() and not _hex(color):return _fail("Unknown colour or invalid #RRGGBB")
	var next:=get_state()
	var colors:Dictionary=next.get("colors",{})
	if color.is_empty():colors.erase(part)
	else:colors[part]=color.to_upper()
	next["colors"]=colors
	return set_state(next)

func _tinted(ref:Dictionary,part:String,target:Color)->Color:
	var original:Color=ref.base_color
	var primary:Color=_references[part]
	# Preserve relief contrast and cream accents while the chosen primary
	# colour itself remains exactly the selected hue.
	if original.is_equal_approx(primary):
		return Color(target.r,target.g,target.b,original.a)
	var ratio:=clampf(original.v/maxf(primary.v,.04),.48,1.34)
	var saturation:=clampf(target.s*clampf(original.s/maxf(primary.s,.08),.35,1.50),0,1)
	var result:=Color.from_hsv(target.h,saturation,clampf(target.v*ratio,0,1),original.a)
	return result

func _restore_ref(ref:Dictionary)->void:
	var mesh:MeshInstance3D=ref.node
	if not is_instance_valid(mesh):return
	if ref.whole!=null:mesh.material_override=ref.whole
	else:mesh.set_surface_override_material(ref.surface,ref.override)

func _apply_color(role:String,value:String)->void:
	for ref in _parts.get(role,[]):
		var mesh:MeshInstance3D=ref.node
		if not is_instance_valid(mesh):continue
		if value.is_empty():
			_restore_ref(ref)
		else:
			var clone:BaseMaterial3D=ref.material.duplicate() as BaseMaterial3D
			clone.albedo_color=_tinted(ref,role,Color(value))
			if ref.whole!=null:mesh.material_override=clone
			else:mesh.set_surface_override_material(ref.surface,clone)

func set_state(raw:Dictionary)->bool:
	if not is_instance_valid(_room):return _fail("Wardrobe not ready")
	var valid:=validate_state(raw)
	if not valid.ok:return _fail("Invalid saved wardrobe selection")
	var next:Dictionary=valid.state
	if next==_state:
		last_error="";return true
	var choices:Dictionary=next.get("choices",{})
	var old_choices:Dictionary=_state.get("choices",{})
	var colors:Dictionary=next.get("colors",{})
	var old_colors:Dictionary=_state.get("colors",{})
	var staged:Dictionary={}
	# Validate all new choices/attachments before any live scene mutation.
	for option in OPTIONS:
		var slot:String=option.slot
		var chosen:String=choices.get(slot,"")
		var old:String=old_choices.get(slot,"")
		var primary:String=_component(slot,chosen,colors,"primary")
		var trim:String=_component(slot,chosen,colors,"trim")
		var old_primary:String=_component(slot,old,old_colors,"primary")
		var old_trim:String=_component(slot,old,old_colors,"trim")
		var outfit_changed:bool=primary!=old_primary or trim!=old_trim
		if chosen.is_empty() or chosen==old and not outfit_changed:continue
		if not is_instance_valid(_anchors[slot]):
			for obj in staged.values():obj.free()
			return _fail("Wardrobe anchor no longer available")
		var node:=Accessories.create(slot,chosen,Color(primary),Color(trim))
		if node==null:
			for obj in staged.values():obj.free()
			return _fail("Could not build outfit item")
		staged[slot]=node
	for option in OPTIONS:
		var slot:String=option.slot
		if _wearables.has(slot) and (not choices.has(slot) or staged.has(slot)):
			var old_node:Node3D=_wearables[slot]
			old_node.get_parent().remove_child(old_node);old_node.queue_free()
			_wearables.erase(slot)
		if staged.has(slot):
			_anchors[slot].add_child(staged[slot]);_wearables[slot]=staged[slot]
	for part in _parts:
		var value:String=colors.get(part,"")
		if value!=old_colors.get(part,""):_apply_color(part,value)
	_state=next
	last_error=""
	changed.emit(get_state())
	return true

func _exit_tree()->void:
	# If the room remains alive while the wardrobe controller is removed,
	# restore all overrides and detach all original accessories owned by us.
	for part in _parts:
		for ref in _parts[part]:_restore_ref(ref)
	for node in _wearables.values():
		if is_instance_valid(node):node.queue_free()
	_wearables.clear()
