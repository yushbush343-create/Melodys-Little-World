extends SceneTree
## Reproducible developer-only model export. No room or character is loaded.
## godot --headless --path . --script res://scripts/export_catalog_thumbnails.gd -- /tmp/catalog.glb
const Catalog:=preload("res://scene/catalog.gd")
func _initialize()->void:
	call_deferred("_export")
func _export()->void:
	var args:=OS.get_cmdline_user_args()
	if args.size()!=1 or not args[0].ends_with(".glb"):
		printerr("Provide one GLB output path")
		quit(2)
		return
	var parent:=Node3D.new()
	parent.name="CatalogProof"
	root.add_child(parent)
	var i:=0
	for def in Catalog.get_defs():
		var model:=Catalog.create(def.id)
		if model==null:
			printerr("Invalid original catalog item: ",def.id)
			quit(1)
			return
		model.name=def.id
		model.position.x=i*2.0
		parent.add_child(model)
		i+=1
	var doc:=GLTFDocument.new()
	var state:=GLTFState.new()
	var err:=doc.append_from_scene(parent,state)
	if err==OK:
		err=doc.write_to_filesystem(state,args[0])
	print("Exported catalog items: ",i,"; result ",err)
	parent.queue_free()
	quit(0 if err==OK else 1)
