extends SceneTree
const Preview=preload("res://ui/cottage_preview.gd")
func _initialize():
	var sheet=Image.create(20*80,19*80,false,Image.FORMAT_RGBA8)
	sheet.fill(Color("#FFF7ED"))
	var i=0
	for id in Preview.Catalog.extras:
		var img=Preview.render(id)
		assert(img.get_used_rect().get_area()>50,id)
		sheet.blend_rect(img,Rect2i(0,0,80,80),Vector2i(i%20,int(i/20.0))*80)
		i+=1
	assert(i==380)
	assert(sheet.save_png("user://cottage-previews.png")==OK)
	print("PREVIEWS PASS ",ProjectSettings.globalize_path("user://cottage-previews.png"))
	quit()
