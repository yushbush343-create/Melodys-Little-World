extends SceneTree
## Bakes the studio's menu pictures, seen through the real studio. -- poses|sets FROM TO
const Things := preload("res://play/things.gd")
const Data := preload("res://play/studio_data.gd")
const Poses := preload("res://scene/atelier_poses.gd")
func _initialize()->void:run.call_deferred()
func run()->void:
	var a:=OS.get_cmdline_user_args()
	RenderingServer.render_loop_enabled=false
	var main=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(main)
	for i in 20:await process_frame
	main.hud.play_sheet.open("studio")
	var b=main.hud.play_sheet.get_node("Stage")
	var sets:bool=a[0]=="sets"
	var failed:=0
	if not sets:b.build("paper")
	for id in (Data.SETS if sets else Poses.TABLE).keys().slice(int(a[1]),int(a[2])):
		if sets:b.build(id)
		else:b.strike(id)
		main.room.get_character().visible=not sets
		var frame:=Vector2(1.,0.) if sets else Poses.postcard_frame(id)
		b.far=frame.x;b.postcard_lift=frame.y
		for i in 30:await process_frame
		RenderingServer.render_loop_enabled=true
		for i in 2:await RenderingServer.frame_post_draw
		RenderingServer.render_loop_enabled=false
		var lens:Rect2=b.lens()
		if not sets: # a square around her
			lens.position.x+=(lens.size.x-lens.size.y)*.5
			lens.size.x=lens.size.y
		lens=lens.grow(-4)
		var shot:=root.get_texture().get_image().get_region(Rect2i(lens))
		shot.convert(Image.FORMAT_RGB8)
		shot.resize(224 if sets else 160,168 if sets else 160,Image.INTERPOLATE_LANCZOS)
		failed+=int(ResourceSaver.save(ImageTexture.create_from_image(shot),Things.DIR+("set_" if sets else "pose_")+id+".res",ResourceSaver.FLAG_COMPRESS)!=OK)
	print("BAKED failed ",failed)
	quit(failed)
