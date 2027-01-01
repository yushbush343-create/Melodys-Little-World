extends SceneTree
## V21 Creator studio integration: real main scene, no model or art stand-ins.
## godot --path game --fixed-fps 60 --script res://tests/test_creator_matrix.gd -- MODEL
## Batch all 61 with one process: -- all. Shards: -- all 0/4 (then 1/4, 2/4, 3/4).
## Each model starts in a fresh real main scene; any partial exercise fails its shard.
## Run with a display and -- MODEL pictures OUTPUT_DIRECTORY to record actual 3D shots.
## Fresh user data directory required. MODEL is original or atelier_01 .. atelier_60.
const StudioData = preload("res://play/studio_data.gd")
const Poses = preload("res://scene/atelier_poses.gd")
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

func record(stage: Node, out_dir: String, key: String, full_size := false) -> void:
	# This is always the game's own 3D snap under a real rendering backend.
	var shot: Image = await stage.snap()
	if not check(shot != null and not shot.is_empty() and shot.get_size() == Vector2i(1600, 1200), "actual 1600x1200 snap " + key): return
	if not full_size: shot.resize(320, 240, Image.INTERPOLATE_LANCZOS)
	check(shot.save_png(out_dir.path_join(key + ".png")) == OK, "saved visual " + key)

func run() -> void:
	var requested: String = args[0] if args.size() else "original"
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
		if pictures: await record(stage, out_dir, model + "-pose-" + id, id in ["peace", "floorsit", "bigheart"])
	sheet.close()
	await frames(6)
	check(not is_instance_id_valid(stage_id), "studio set removed")
	check(game.room.perched().is_empty() and game.room.get_character().global_position.distance_to(initial_pos) < 0.15, "returned to room position")
	game.queue_free()
	await frames(3)
	return true
