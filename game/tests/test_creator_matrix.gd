extends SceneTree
## V21 Creator studio integration: real main scene, no model or art stand-ins.
## godot --path game --fixed-fps 60 --script res://tests/test_creator_matrix.gd -- MODEL
## Batch all 61 with one process: -- all. Shards: -- all 0/4 (then 1/4, 2/4, 3/4).
## Each model starts in a fresh real main scene; any partial exercise fails its shard.
## Run with a display and -- MODEL pictures OUTPUT_DIRECTORY to record actual 3D shots.
## Check one real baked card in isolation: -- card /path/to/pose_dab.res
## Fresh user data directory required. MODEL is original or atelier_01 .. atelier_60.
const StudioData = preload("res://play/studio_data.gd")
const Poses = preload("res://scene/atelier_poses.gd")
# Independent of the producer's override table: deleting a recipe must not
# silently delete the corresponding regression case.
const FRAMING_REGRESSIONS := [
	"dab","storytime","superhero","rocket","bouquet","balloony","nod","picnic","floorsit","kicky"
]
var checked := 0
var failed := 0
var args := OS.get_cmdline_user_args()

func _initialize() -> void:
	run.call_deferred()

func check(condition: bool, message: String) -> bool:
	checked += 1
	if not condition:
		failed += 1
		printerr("FAIL creator matrix ", message)
	return condition

func frames(n: int) -> void:
	for _i in n: await process_frame

func finish() -> void:
	print("CREATOR_MATRIX_RESULT checks=%d failed=%d" % [checked, failed])
	quit(1 if failed else 0)

func catalog(packaged_art: bool) -> void:
	check(Poses.TABLE.size() == 60, "60 poses")
	check(StudioData.SETS.size() == 40, "40 backdrops")
	check(StudioData.FRAMES.size() == 30, "30 frames")
	var groups := {}
	var names := {}
	var clips: Dictionary = Poses._rows()
	for id in Poses.TABLE:
		var pose: Array = Poses.TABLE[id]
		check(not names.has(pose[0]), "distinct pose display name: " + id)
		names[pose[0]] = true
		check(Poses.GROUPS.has(pose[1]), "declared pose group: " + id)
		groups[pose[1]] = true
		var clip_id: String = "seat_pose_" + id
		if check(clips.has(clip_id), "animation clip exists: " + id):
			var clip: Array = clips[clip_id]
			check(clip[2] > 0 and clip[3].size() >= 2 and clip[3][1][0] > clip[3][0][0], "timed pose animation: " + id)
			check(clip[3][0][1] != clip[3][1][1], "two distinct pose keyframes: " + id)
	check(groups.size() == Poses.GROUPS.size(), "all pose groups populated")
	for set_id in StudioData.SETS:
		var row: Array = StudioData.SETS[set_id]
		check(row.size() == 7 and not str(row[0]).is_empty(), "complete set: " + set_id)
		for i in range(1, 5): check(Color.html_is_valid(row[i]), "set color: " + set_id)
		for p in row[5]: check(p.size() in [5, 6] and not str(p[0]).is_empty() and p[3] > 0, "set prop dimensions: " + set_id)
		check(row[6][0] in ["star", "heart", "ball", "confetti"], "particle shape: " + set_id)
	var frame_titles := {}
	for frame in StudioData.FRAMES: frame_titles[frame] = true
	check(frame_titles.size() == StudioData.FRAMES.size(), "distinct frame names")
	# Don't require imported art or UI to check the actual catalogs on their own.
	var asset_dir := ""
	if packaged_art:
		var thing_defs: GDScript = load("res://play/things.gd")
		if not check(thing_defs != null, "game asset catalog loader"): return
		asset_dir = thing_defs.get_script_constant_map()["DIR"]
	var sticker_count := 0
	var sticker_ids := {}
	for group in StudioData.STICKERS.values():
		for id in group[1]:
			check(not sticker_ids.has(id), "distinct sticker: " + str(id))
			sticker_ids[id] = true
			sticker_count += 1
			if packaged_art: check(ResourceLoader.exists(asset_dir + "sticker_" + id + ".res"), "sticker art: " + id)
	check(sticker_count >= 100, "100+ stickers")
	if not packaged_art: return
	for i in StudioData.FRAMES.size():
		check(ResourceLoader.exists(asset_dir + "photo_%d.res" % i) and ResourceLoader.exists(asset_dir + "photo_%d_small.res" % i), "frame art and preview %d" % i)
	# A file name alone does not make a useful menu picture. Catch invalid
	# exports, authoring placeholders and copied pixels without pretending to
	# assess the pose itself (that still requires reviewing real rendered art).
	var seen_pictures: Dictionary = {}
	for id in Poses.TABLE:
		check_menu_picture(asset_dir, "pose_" + id, Vector2i(160,160), seen_pictures)
	var props := {}
	for id in StudioData.SETS:
		check_menu_picture(asset_dir, "set_" + id, Vector2i(224,168), seen_pictures)
		for prop in StudioData.SETS[id][5]: props[prop[0]] = true
	for id in props:
		check(ResourceLoader.exists(asset_dir + id + ".scn"), "3D prop: " + id)

func check_menu_picture(asset_dir: String, key: String, expected: Vector2i, seen: Dictionary) -> void:
	var path := asset_dir + key + ".res"
	if not check(ResourceLoader.exists(path), "menu art exists: " + key): return
	var tex := ResourceLoader.load(path,"Texture2D",ResourceLoader.CACHE_MODE_IGNORE) as Texture2D
	if not check(tex != null, "menu texture decodes: " + key): return
	var img := tex.get_image()
	if not check(img != null and img.get_size() == expected, "menu image dimensions: " + key): return
	var colors := {}
	for x in range(4,expected.x,8):
		for y in range(4,expected.y,8): colors[img.get_pixel(x,y).to_rgba32()] = true
	check(colors.size() >= 12, "menu art is not a single tint: " + key)
	var fingerprint := hash(img.get_data())
	check(not seen.has(fingerprint), "duplicate menu pixels: " + key + " vs " + str(seen.get(fingerprint,"")))
	seen[fingerprint] = key
	if key.begins_with("pose_"):
		# The actual Original-model bake is pink on pale paper. A wide run
		# of saturated hood/prop pixels at the crop edge is not confetti.
		# The original Dab, Superhero and Rocket lost ear tips; Storytime
		# lost the book. This gate complements inspection of non-pink props.
		for edge in ["top", "bottom", "left", "right"]:
			var run := 0
			var longest := 0
			var horizontal: bool = edge == "top" or edge == "bottom"
			for i in range(img.get_width() if horizontal else img.get_height()):
				var x: int = i if horizontal else (0 if edge == "left" else img.get_width()-1)
				var y: int = (0 if edge == "top" else img.get_height()-1) if horizontal else i
				var c := img.get_pixel(x, y)
				run = run + 1 if c.r-c.g > 80.0/255.0 and c.b-c.g > 15.0/255.0 else 0
				longest = maxi(longest, run)
			check(longest < 5, "card detail cut by %s boundary: %s (%d pixels)" % [edge,key,longest])
		if key == "pose_bouquet":
			# The real green flower stem is only three pixels wide, so it
			# would not be detected by the saturated pink-material check.
			var bottom_green := 0
			for x in range(img.get_width()/4, 3*img.get_width()/4):
				var c := img.get_pixel(x, img.get_height()-1)
				if c.g-c.r > 8.0/255.0 and c.g-c.b > 8.0/255.0: bottom_green += 1
			check(bottom_green == 0, "bouquet stem cut by bottom boundary (%d pixels)" % bottom_green)

## An editor export can wrap a partly clipped image in a perfectly valid .res.
## Check the Original's actual meshes AND detachable photo prop in the producer's
## square lens, for the raised and low poses that failed real image inspection.
func check_postcard_geometry(game: Node, stage: Node, id: String) -> void:
	var restore_far: float = stage.far
	var restore_lift: float = stage.postcard_lift
	var recipe: Vector2 = Poses.postcard_frame(id)
	stage.far = recipe.x
	stage.postcard_lift = recipe.y
	stage.tick(0.)
	var lens: Rect2 = stage.lens()
	lens.position.x += (lens.size.x-lens.size.y)*.5
	lens.size.x = lens.size.y
	lens = lens.grow(-4.)
	var cam: Camera3D = stage.cam
	var vp: Vector2 = cam.get_viewport().get_visible_rect().size
	var meshes := game.room._model.find_children("*","MeshInstance3D",true,false) as Array
	var prop: Node3D = game.room._motion._active_prop
	if is_instance_valid(prop):
		meshes.append_array(prop.find_children("*","MeshInstance3D",true,false))
		if prop is MeshInstance3D: meshes.append(prop)
	elif Poses.TABLE[id][5].has("prop"):
		check(false, "handheld mesh missing from " + id)
	var lo := Vector2(INF,INF)
	var hi := Vector2(-INF,-INF)
	var projected := 0
	for m: MeshInstance3D in meshes:
		if not m.is_visible_in_tree() or m.mesh == null: continue
		for surf in m.mesh.get_surface_count():
			var verts: PackedVector3Array = m.mesh.surface_get_arrays(surf)[Mesh.ARRAY_VERTEX]
			# All vertices, not a node origin or an oversized rotated AABB.
			for vertex in verts:
				var world: Vector3 = m.global_transform * vertex
				var pos: Vector2 = (cam.unproject_position(world)*stage.size/vp-lens.position)/lens.size*160.
				lo = lo.min(pos)
				hi = hi.max(pos)
				projected += 1
	check(projected > 100, "measured visible geometry " + id)
	check(lo.x>=1. and lo.y>=1. and hi.x<=159. and hi.y<=159., "postcard actor/prop exceeds square crop: %s lo=%s hi=%s" % [id,lo,hi])
	stage.far = restore_far
	stage.postcard_lift = restore_lift
	stage.tick(0.)

func record(stage: Node, out_dir: String, key: String, full_size := false) -> void:
	# This is always the game's own 3D snap under a real rendering backend.
	var shot: Image = await stage.snap()
	if not check(shot != null and not shot.is_empty() and shot.get_size() == Vector2i(1600, 1200), "actual 1600x1200 snap " + key): return
	if not full_size: shot.resize(320, 240, Image.INTERPOLATE_LANCZOS)
	check(shot.save_png(out_dir.path_join(key + ".png")) == OK, "saved visual " + key)

func run() -> void:
	var requested: String = args[0] if args.size() else "original"
	if requested == "card":
		if not check(args.size() == 2, "use card PATH/pose_ID.res or PATH/set_ID.res"):
			finish()
			return
		var p := args[1]
		var key := p.get_file().get_basename()
		if check(p.get_extension()=="res" and (key.begins_with("pose_") or key.begins_with("set_")), "expected a pose/set native card"):
			check_menu_picture(p.get_base_dir()+"/",key,Vector2i(160,160) if key.begins_with("pose_") else Vector2i(224,168),{})
		finish()
		return
	if requested == "catalog":
		catalog(false)
		finish()
		return
	catalog(true)
	if failed:
		printerr("Game art is incomplete; refusing to score a placeholder studio.")
		finish()
		return
	var selected: Array[String] = []
	var pictures := false
	var out_dir := ""
	if requested == "all":
		var shard_idx := 0
		var shard_count := 1
		if args.size() > 1:
			var pair := args[1].split("/")
			if not check(pair.size() == 2 and pair[0].is_valid_int() and pair[1].is_valid_int(), "use all INDEX/COUNT"):
				finish()
				return
			shard_idx = int(pair[0])
			shard_count = int(pair[1])
			if not check(shard_count >= 1 and shard_count <= 60 and shard_idx >= 0 and shard_idx < shard_count, "valid shard range"):
				finish()
				return
		if shard_idx == 0: selected.append("original")
		for n in range(60):
			if n % shard_count == shard_idx: selected.append("atelier_%02d" % (n + 1))
	else:
		selected.append(requested)
		pictures = args.size() >= 3 and args[1] == "pictures"
		if pictures:
			out_dir = args[2]
			if not check(DisplayServer.get_name() != "headless", "visual acceptance requires a display"):
				finish()
				return
	var completed := 0
	for model in selected:
		var before := failed
		var completed_model: bool = await exercise(model, pictures, out_dir)
		check(completed_model, "finished complete exercise: " + model)
		if completed_model and failed == before: completed += 1
		print("CREATOR_MATRIX_MODEL %s passed=%s" % [model, str(failed == before).to_lower()])
	check(completed == selected.size(), "all requested models passed, not just loaded")
	print("CREATOR_MATRIX_COVERAGE completed=%d requested=%d models=%s" % [completed, selected.size(), ",".join(selected)])
	finish()

func exercise(model: String, pictures: bool, out_dir: String) -> bool:
	var game: Node = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(game)
	await frames(15)
	if model != "original":
		game._character_model_requested(model)
		for _step in 1200:
			await process_frame
			if game.room.get_atelier() != null and game.room.get_atelier().entry.id == model: break
		if not check(game.room.get_atelier() != null and game.room.get_atelier().entry.id == model, "loaded " + model):
			game.queue_free()
			await frames(2)
			return false
	else:
		check(game.room.get_atelier() == null and game.room.get_character_model().visible, "original Melody active")
	var initial_pos: Vector3 = game.room.get_character().global_position
	var sheet: Control = game.hud.play_sheet
	sheet.open("studio")
	await frames(5)
	var stage = sheet.get_node_or_null("Stage")
	if not check(is_instance_valid(stage), "studio mounted"):
		game.queue_free()
		await frames(2)
		return false
	if pictures and not check(DirAccess.make_dir_recursive_absolute(out_dir) == OK, "evidence directory available"):
		game.queue_free()
		await frames(2)
		return false
	var stage_id := int(stage.stage.get_instance_id())
	for id in StudioData.SETS:
		stage.build(id)
		await frames(2)
		check(stage.set_id == id and stage.loose.size() == StudioData.SETS[id][5].size(), "placed set " + id)
		for node in stage.loose:
			check(is_instance_valid(node) and node.is_inside_tree() and (node is MeshInstance3D or not node.find_children("*", "MeshInstance3D", true, false).is_empty()), "real set meshes: " + id)
		if pictures: await record(stage, out_dir, model + "-set-" + id)
	stage.build("paper")
	for id in Poses.TABLE:
		stage.strike(id)
		await frames(8)
		check(stage.pose_id == id and game.room.perched() == "pose_" + id and game.room.get_pose_state() == "pose_" + id, "active pose: " + id)
		var cam: Camera3D = stage.cam
		var mid: Vector3 = game.room.get_character().global_position + Vector3.UP * game.room.get_tall() * 0.55
		check(cam.is_current() and not cam.is_position_behind(mid) and stage.lens().has_point(cam.unproject_position(mid)), "character inside camera lens: " + id)
		if model == "original" and id in FRAMING_REGRESSIONS:
			# Match the production bake's 30-frame pose phase before measuring.
			await frames(22)
			check_postcard_geometry(game,stage,id)
		if pictures: await record(stage, out_dir, model + "-pose-" + id, id in ["peace", "floorsit", "bigheart"])
	sheet.close()
	await frames(6)
	check(not is_instance_id_valid(stage_id), "studio set removed")
	check(game.room.perched().is_empty() and game.room.get_character().global_position.distance_to(initial_pos) < 0.15, "returned to room position")
	game.queue_free()
	await frames(3)
	return true
