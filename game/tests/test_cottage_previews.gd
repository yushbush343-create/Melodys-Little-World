extends SceneTree
const Preview=preload("res://ui/cottage_preview.gd")
func _initialize():
	var cols:=20
	var rows:=ceili(Preview.Catalog.extras.size()/float(cols))
	var sheet=Image.create(cols*80,rows*80,false,Image.FORMAT_RGBA8)
	sheet.fill(Color("#FFF7ED"))
	var i=0
	for id in Preview.Catalog.extras:
		var img=Preview.render(id)
		assert(img.get_used_rect().get_area()>50,id)
		sheet.blend_rect(img,Rect2i(0,0,80,80),Vector2i(i%cols,int(i/float(cols)))*80)
		i+=1
		# Validation visits once; do not pin hundreds of unused geometry templates.
		Preview.Catalog._templates.clear()
	assert(i==628)
	assert(sheet.save_png("user://cottage-previews.png")==OK)
	print("PREVIEWS PASS ",ProjectSettings.globalize_path("user://cottage-previews.png"))
	quit()
