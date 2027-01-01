extends SceneTree
## Host release preflight. Never shipped in the APK. The expected resource names
## come from the actual authoring/generation catalogs, not from the files that
## happen to exist in a working directory.
const PlayBake:=preload("res://scripts/make_play_things.gd")
const Atelier:=preload("res://scene/atelier_actor.gd")
const Sets:=preload("res://scripts/atelier_sets.gd")
const Craft:=preload("res://play/craft_data.gd")
const Studio:=preload("res://play/studio_data.gd")
const Poses:=preload("res://scene/atelier_poses.gd")
const Songs:=preload("res://core/songs.gd")
const DIR:="res://assets/play/"
# Keep the previously accepted progression intact. New art may grow this list,
# but removing a legacy content family requires an explicit release change.
const MINIMUM:={"play_scenes":2088,"legacy_pictures":2110,"wardrobe":1249,"creator_pictures":261,"songs":25}

func _initialize()->void:run.call_deferred()

func groups()->Dictionary:
	var out:={"play_scenes":{},"legacy_pictures":{},"wardrobe":{},"creator_pictures":{},"songs":{}}
	for job in PlayBake.authored_jobs():
		var name:="%s_%s"%job
		if job[0] not in ["wear","play"]:out.play_scenes[DIR+name+".scn"]=true
		if job[0]!="frame" or job[1].ends_with("_wide"):out.legacy_pictures[DIR+name+".res"]=true
	for row in Atelier.INDEX.data:out.legacy_pictures[DIR+"guest_"+row.id+".res"]=true
	for spot in Atelier.BONES:
		for id in Atelier.BORROWED.get(spot,{}):out.wardrobe[Atelier.shared_path(spot,id)]=true
	for spot in Atelier.SHARED:
		if spot=="shared_print" or spot in Atelier.Designs.PLACES and spot!="patch_tummy":continue
		for id in Atelier.SHARED[spot]:
			var row:Array=Atelier.SHARED[spot][id]
			if row.size()<2 or not row[1] is Dictionary or id.begins_with("made_") or Atelier.Designs.SETS.data.get({"patch_tummy":"patch","hold_left":"held","hold_right":"held"}.get(spot,spot),{}).has(id) or spot in Atelier.Designs.LAYERS:continue
			out.wardrobe[Atelier.shared_path(spot,id)]=true
	for spot in Sets.BUILD:
		for id in Sets.THEMES:out.wardrobe[Atelier.shared_path("hold_right" if spot=="held" else spot,id)]=true
	for id in Sets.STICKERS:out.wardrobe[Atelier.shared_path("patch_tummy","mini_"+id)]=true
	for id in Sets.THEMES:out.wardrobe[Atelier.DIR+"shared/print_%s.res"%id]=true
	for craft in Craft.CRAFTS:
		var spot:=Craft.wear(craft)
		if spot in ["","shared_print"]:continue
		for i in 5:out.wardrobe[Atelier.shared_path(spot,Craft.toy(craft,i))]=true
	for group in Studio.STICKERS.values():
		for id in group[1]:out.creator_pictures[DIR+"sticker_"+id+".res"]=true
	for i in Studio.FRAMES.size():
		out.creator_pictures[DIR+"photo_%d.res"%i]=true
		out.creator_pictures[DIR+"photo_%d_small.res"%i]=true
	for id in Studio.SETS:out.creator_pictures[DIR+"set_"+id+".res"]=true
	for id in Poses.TABLE:out.creator_pictures[DIR+"pose_"+id+".res"]=true
	for id in Songs.all():out.songs["res://assets/audio/songs/"+id+".ogg"]=true
	return out

## Authoring bakes are declarative geometry/texture data. Reject both embedded
## and externally referenced scripts in imported legacy art; do not instantiate it.
func declarative_geometry(packed:PackedScene,seen:Dictionary)->Vector2i:
	if packed==null or packed.get_script()!=null:return Vector2i(0,0)
	var id:=packed.get_instance_id()
	if seen.has(id):return Vector2i(0,1)
	seen[id]=true
	var meshes:=0
	var state:=packed.get_state()
	for node in state.get_node_count():
		var nested:=state.get_node_instance(node)
		if nested!=null:
			var result:=declarative_geometry(nested,seen)
			if result.y==0:return Vector2i(0,0)
			meshes+=result.x
		for property in state.get_node_property_count(node):
			var value:Variant=state.get_node_property_value(node,property)
			if value is Script or (state.get_node_property_name(node,property)=="script" and value!=null):
				return Vector2i(0,0)
			if value is Mesh and value.get_surface_count()>0:meshes+=1
	return Vector2i(meshes,1)

func complete(path:String,preview:bool)->bool:
	var f:=FileAccess.open(path,FileAccess.READ)
	if f==null or f.get_length()<20:return false
	var head:=f.get_buffer(4).get_string_from_ascii()
	if path.ends_with(".ogg"):return head=="OggS" and ResourceLoader.exists(path,"AudioStreamOggVorbis")
	if head=="RSCC":
		f.seek_end(-4)
		if f.get_buffer(4).get_string_from_ascii()!=head:return false
	elif head!="RSRC":return false
	if not ResourceLoader.exists(path,"PackedScene" if path.ends_with(".scn") else "ImageTexture"):return false
	for dependency:String in ResourceLoader.get_dependencies(path):
		var lower:=dependency.to_lower()
		if lower.ends_with(".gd") or lower.ends_with(".gdc") or lower.ends_with(".cs") or "::gdscript::" in lower or "::csharpscript::" in lower:return false
	if path.ends_with(".scn"):
		# A valid PackedScene can still contain no authored geometry.
		var packed:=ResourceLoader.load(path,"PackedScene",ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
		var result:=declarative_geometry(packed,{})
		return result.x>0 and result.y==1
	var texture:=ResourceLoader.load(path,"ImageTexture",ResourceLoader.CACHE_MODE_IGNORE) as ImageTexture
	if texture==null or texture.get_script()!=null:return false
	if not preview:return true
	var picture:=texture.get_image()
	return picture!=null and not picture.is_empty() and picture.get_width()>1 and picture.get_height()>1 and picture.get_used_rect().get_area()>10

func run()->void:
	var args:=OS.get_cmdline_user_args()
	if args.size()!=1 or args[0].strip_edges().is_empty():
		printerr("Usage: audit-authored-assets.gd -- OUTPUT.json")
		quit(2)
		return
	var catalog:=groups()
	var paths:={}
	var counts:={}
	var missing:={}
	var seen:={}
	var failed:=0
	for group in catalog:
		var items:Array=catalog[group].keys()
		items.sort()
		counts[group]=items.size()
		paths[group]=[]
		missing[group]=[]
		if items.size()<MINIMUM[group]:
			printerr("Authored content below retained minimum: ",group)
			failed+=1
		for path:String in items:
			var relative:=path.trim_prefix("res://")
			if not path.begins_with("res://assets/") or seen.has(path):
				printerr("Invalid/duplicate authored entry: ",path)
				failed+=1
				continue
			seen[path]=true
			paths[group].append(relative)
			if not complete(path,group in ["legacy_pictures","creator_pictures"]):missing[group].append(relative)
		failed+=missing[group].size()
		print("AUTHORED ",group," required=",counts[group]," missing=",missing[group].size())
		for absent in missing[group].slice(0,10):print("  missing or invalid: ",absent)
	var output:=FileAccess.open(args[0],FileAccess.WRITE)
	if output==null:
		quit(2)
		return
	output.store_string(JSON.stringify({"groups":paths,"counts":counts,"missing":missing}))
	print("AUTHORED_ASSET_RESULT total=",seen.size()," failed=",failed)
	quit(1 if failed else 0)
