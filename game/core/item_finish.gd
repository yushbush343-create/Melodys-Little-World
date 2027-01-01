extends RefCounted
## Label, tint, roughness, metallic fraction.
const PRESETS=[
	["Natural","ffffff",1.,0.],["Birch","ffe7bd",.78,0.],["Oak","d8af83",.71,0.],["Walnut","976c5e",.62,0.],
	["Rose enamel","ffc3ca",.24,.06],["Mint enamel","c9f6dc",.22,.06],["Lilac paint","e4cefa",.58,0.],["Peach paint","ffd4bb",.58,0.],
	["Porcelain","fff6f0",.13,0.],["Sea glass","c5eced",.09,.12],["Polished brass","efd28b",.25,.76],["Pewter","c6cddd",.42,.61],
	["Ivory marble","f3eadf",.21,.04],["Blush marble","e3b8b7",.23,.04],["Wicker","d6ab80",.92,0.],["Rattan","f1ca8d",.86,0.],
	["Cotton","ffecea",.94,0.],["Linen","e9dece",.97,0.],["Plum velvet","bd8cb1",.76,.08],["Blue velvet","8daed7",.73,.08],
	["Lace","fff5df",.96,0.],["Rose knit","ec9eae",.99,0.],["Sage knit","c0d6bb",.99,0.],["Pearl","faf2ff",.19,.28]]
const KEYS=["locked","mirror","finish","tray"]

static func read(src:Dictionary,dst:Dictionary)->bool:
	for key in KEYS:
		if not src.has(key):continue
		var v:Variant=src[key]
		if key=="tray":
			var def=preload("res://scene/catalog.gd").get_def(src.catalog)
			if not (v is int or v is float) or v<0 or v>=def.get("trays",1) or v!=floor(v):return false
			if v!=0:dst[key]=int(v)
		elif key=="finish":
			if not (v is int or v is float) or v<0 or v>=PRESETS.size() or v!=floor(v):return false
			if v!=0:dst[key]=int(v)
		else:
			if not v is bool:return false
			if v:dst[key]=true
	return true

static func apply(node:Node3D,index:int):
	if index==0:return
	var preset:Array=PRESETS[index]
	for part in node.get_children():
		if not part is MeshInstance3D or part.name=="Bulb":continue
		if not part.material_override is StandardMaterial3D:continue
		var mat:StandardMaterial3D=part.material_override.duplicate()
		mat.albedo_color=Color(preset[1])
		mat.roughness=preset[2]
		mat.metallic=preset[3]
		part.material_override=mat
