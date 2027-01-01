extends SceneTree
const Catalog=preload("res://scene/catalog.gd")
func _initialize():
	var defs=Catalog.get_defs()
	assert(defs.size()==668)
	var ids={}
	var themes={}
	var geometry={}
	for d in defs:
		assert(not ids.has(d.id))
		ids[d.id]=true
		if not d.has("collection"):continue
		themes[d.collection]=themes.get(d.collection,0)+1
		var n=Catalog.create(d.id,0,"plush",false,{"body":"#AA7777"})
		assert(n!=null,d.id)
		var a=n.get_node("Body").mesh.get_aabb()
		assert(a.size.x<=d.size.x+.005 and a.size.z<=d.size.y+.005 and a.end.y<=d.height+.003,d.id)
		var signature=hash(n.get_node("Body").mesh.surface_get_arrays(0)[0])
		assert(not geometry.has(signature),d.id)
		geometry[signature]=true
		if d.interactive!="none":assert(Catalog.apply_state(n,d.id,true))
		n.free()
		# Validation visits once; do not pin hundreds of unused geometry templates.
		Catalog._templates.clear()
	assert(themes.size()==15)
	for count in themes.values():assert(count>=12)
	print("CATALOG PASS ",geometry.size())
	quit()
