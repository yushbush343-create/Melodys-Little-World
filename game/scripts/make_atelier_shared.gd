extends SceneTree
## Sews the handmade designs, and copies borrowed pieces out of their donor models
## into assets/atelier/shared, so borrowing one never loads a whole model.
## Run after importing or changing the models: godot --headless -s <this>.
const Atelier=preload("res://scene/atelier_actor.gd")
const Tailor=preload("res://scripts/atelier_tailor_two.gd")
const Sets=preload("res://scripts/atelier_sets.gd")
const CATALOG:="res://scene/atelier_sets.json"
var _failed:=0
func _initialize()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(Atelier.DIR+"shared"))
	if "made" in OS.get_cmdline_user_args():
		_sew_made()
		quit(_failed)
		return
	if "sets" in OS.get_cmdline_user_args(): # only the clothing sets, when nothing else changed
		var body:Node3D=load(Atelier.path_for("atelier_21")).instantiate()
		_sew_sets(body)
		body.free()
		quit(_failed)
		return
	var failed:=0
	for spot in Atelier.BONES:
		for id in Atelier.BORROWED.get(spot,{}):
			var donor:Array=Atelier.SHARED[spot][id]
			var model:Node3D=load(Atelier.path_for(donor[1])).instantiate()
			var piece:=Node3D.new()
			var found:={}
			for mesh in model.find_children("*","MeshInstance3D",true,false):
				var slot:String=mesh.get_meta("extras",{}).get("wardrobe_slot","")
				if slot not in donor[2]:continue
				found[slot]=true
				var at:Transform3D=mesh.transform
				var bone:Node3D=mesh.get_parent()
				while str(bone.name) not in Atelier.BONES[spot]:
					at=bone.transform*at
					bone=bone.get_parent()
				var part:=piece.get_node_or_null(str(bone.name))
				if part==null:
					part=Node3D.new()
					part.name=bone.name
					piece.add_child(part)
					part.owner=piece
				# Duplicates carry no path, so the file owns them instead of pointing at the donor.
				var copy:=MeshInstance3D.new()
				copy.mesh=mesh.mesh.duplicate()
				for i in copy.mesh.get_surface_count():copy.mesh.surface_set_material(i,mesh.get_active_material(i).duplicate())
				copy.transform=Atelier.fit(bone).affine_inverse()*at
				copy.layers=2
				part.add_child(copy)
				copy.owner=piece
			var path:=Atelier.shared_path(spot,id)
			var pack:=PackedScene.new()
			pack.pack(piece)
			var ok:bool=found.size()==donor[2].size() and ResourceSaver.save(pack,path,ResourceSaver.FLAG_COMPRESS)==OK
			for dep in ResourceLoader.get_dependencies(path):ok=ok and not ".glb" in dep.get_slice("::",2)
			if not ok:
				failed+=1
				print("FAIL ",spot," ",id," found ",found.keys())
			piece.free()
			model.free()
	# Handmade pieces are cut on model 21, so its joints undo the fit.
	var stand:Node3D=load(Atelier.path_for("atelier_21")).instantiate()
	var most:=0
	for spot in Atelier.SHARED:
		if spot=="shared_print" or spot in Atelier.Designs.PLACES and spot!="patch_tummy":continue
		for id in Atelier.SHARED[spot]:
			var row:Array=Atelier.SHARED[spot][id]
			if row.size()<2 or not row[1] is Dictionary or id.begins_with("made_") or Atelier.Designs.SETS.data.get({"patch_tummy":"patch","hold_left":"held","hold_right":"held"}.get(spot,spot),{}).has(id) or spot in Atelier.Designs.LAYERS:continue
			var tailor:=Tailor.new()
			for side in ["L","R"]:tailor.feet[side]=stand.find_child("Foot_"+side,true,false).get_node(Atelier.BARE["Foot_"+side]).mesh.generate_triangle_mesh()
			var piece:=tailor.sew("patch" if spot=="patch_tummy" else spot,id,row[1])
			var unused:Array=row[1].keys()
			var points:=0
			for mesh:MeshInstance3D in piece.find_children("*","MeshInstance3D",true,false):
				unused.erase(mesh.mesh.surface_get_material(0).resource_name)
				if mesh.mesh is ArrayMesh:points+=mesh.mesh.surface_get_array_index_len(0)/3
			if not unused.is_empty():
				failed+=1
				print("FAIL ",spot," ",id," unused colours ",unused)
			_save(piece,spot,id,stand)
			most=maxi(most,points)
			print("SEWN ",spot," ",id," ",points)
	_sew_sets(stand)
	stand.free()
	failed+=_failed
	print("SHARED most triangles=",most," failed=",failed)
	quit(1 if failed else 0)

func _save(piece:Node3D,spot:String,id:String,stand:Node3D)->void:
	for part in piece.get_children():
		if not Atelier.BONES.has(spot):continue
		# A node of its own, so wings and halos below it still turn true.
		var cut:=Node3D.new()
		cut.transform=Atelier.fit(Atelier.joint_of(stand,str(part.name))).affine_inverse()
		for child in part.get_children():child.reparent(cut,false)
		part.add_child(cut)
	for node in piece.find_children("*","",true,false):node.owner=piece
	var pack:=PackedScene.new()
	pack.pack(piece)
	if ResourceSaver.save(pack,Atelier.shared_path(spot,id),ResourceSaver.FLAG_COMPRESS)!=OK:
		_failed+=1
		print("FAIL saving ",spot," ",id)
	piece.free()

# The themed sets, and the catalog that names them with the colours each one uses.
func _sew_sets(stand:Node3D)->void:
	var feet:={}
	for side in ["L","R"]:feet[side]=stand.find_child("Foot_"+side,true,false).get_node(Atelier.BARE["Foot_"+side]).mesh.generate_triangle_mesh()
	var catalog:={}
	for spot in Sets.BUILD:
		catalog[spot]={}
		for id in Sets.THEMES:
			var tailor:=Sets.new()
			tailor.feet=feet
			var piece:=tailor.sew_set(spot,id)
			var row:=[Sets.title(spot,id),_used(piece,Sets.palette(id))]
			if spot=="shared_aura":
				var i:int=Sets.THEMES.keys().find(id)
				row.append_array([["orbit","flutter","rings","drift","spiral","rise","fall"][i%7],[12,12,14,15,14,14,16][i%7]])
			catalog[spot][id]=row
			_save(piece,"hold_right" if spot=="held" else spot,id,stand)
	catalog["patch"]={}
	for id in Sets.STICKERS:
		var colors:=Sets.PAINT.duplicate()
		colors.merge({"Border":"#FFFFFF","Felt":["#FFD3DF","#CFE6FA","#E3D6FA","#D5F0DC","#FFE9B8","#FFDCC8"][Sets.STICKERS.keys().find(id)%6]})
		var piece:=Sets.new().sew_sticker(id,colors)
		catalog.patch["mini_"+id]=[Sets.STICKERS[id],_used(piece,colors)]
		_save(piece,"patch_tummy","mini_"+id,stand)
	catalog["shared_skin"]={}
	for id in Sets.THEMES:
		var t:Array=Sets.THEMES[id]
		catalog.shared_skin[id]=[t[10][0]+" skin",{"Fur":t[10][1],"Cream":t[10][2],"Trim":t[3],"Print":Sets.PRINTS[t[8]][0] if not Sets.PRINTS[t[8]][0].is_empty() else t[2]}]
		var image:=Image.new()
		image.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 64 64"><rect width="64" height="64"/><g fill="#fff" stroke="none">%s</g></svg>'%Sets.PRINTS[t[8]][1])
		image.convert(Image.FORMAT_L8)
		image.generate_mipmaps()
		if ResourceSaver.save(ImageTexture.create_from_image(image),Atelier.DIR+"shared/print_%s.res"%id,ResourceSaver.FLAG_COMPRESS)!=OK:_failed+=1
	var file:=FileAccess.open(CATALOG,FileAccess.WRITE)
	file.store_string(JSON.stringify(catalog,"\t",false)+"\n")
	print("SETS ",catalog.keys().map(func(k):return "%s %d"%[k,catalog[k].size()]))

# What the craft table makes to wear, in the three colours she picks. Run alone with "-- made".
func _sew_made()->void:
	const Craft:=preload("res://play/craft_data.gd")
	const Bench:=preload("res://scripts/craft_tailor.gd")
	var stand:Node3D=load(Atelier.path_for("atelier_21")).instantiate()
	var catalog:={}
	for craft in Craft.CRAFTS:
		var spot:=Craft.wear(craft)
		if spot in ["","shared_print"]:continue
		catalog[spot]={}
		for n in 5:
			var piece:=Bench.new().sew_made(craft,n)
			var colors:={}
			var points:=0
			for mesh:MeshInstance3D in piece.find_children("*","MeshInstance3D",true,false):
				var cloth:BaseMaterial3D=mesh.mesh.surface_get_material(0)
				colors[cloth.resource_name]="#"+cloth.albedo_color.to_html(false).to_upper()
				points+=mesh.mesh.surface_get_array_index_len(0)/3
			catalog[spot][Craft.toy(craft,n)]=[Craft.CRAFTS[craft][7][n],colors]
			print("MADE ",craft," ",n," ",points," ",colors.keys())
			_save(piece,spot,Craft.toy(craft,n),stand)
	stand.free()
	var file:=FileAccess.open("res://scene/atelier_made.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(catalog,"\t",false)+"\n")

func _used(piece:Node3D,colors:Dictionary)->Dictionary:
	var out:={}
	for mesh:MeshInstance3D in piece.find_children("*","MeshInstance3D",true,false):
		var part:String=mesh.mesh.surface_get_material(0).resource_name
		out[part]=colors[part]
	return out
