extends SceneTree
## Actual Godot decoder paths. Host gate must also reject native error lines.
const Photo=preload("res://play/photo_in.gd")
const TYPE_REASON="That kind of picture does not open here. Use JPG, PNG or WebP, or a screenshot of it"
const SIZE_REASON="That photo is too big. Crop it or take a screenshot of it"
var checks:=0
var failed:=0
func _init()->void:run.call_deferred()
func ck(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failed+=1;printerr("FAIL ",msg)
func run()->void:
	var pic=Image.create(40,20,false,Image.FORMAT_RGB8)
	pic.fill(Color("#de5379"))
	var jpeg=pic.save_jpg_to_buffer()
	var png=pic.save_png_to_buffer()
	var webp=pic.save_webp_to_buffer()
	for row in [["JPEG",jpeg],["PNG",png],["WebP",webp]]:
		var got=Photo.read(row[1])
		ck(got.image!=null and got.image.get_size()==Vector2i(40,20) and got.why=="",row[0]+" original decoder behavior")
	var truncated=jpeg.slice(0,40)
	ck(Photo.about(truncated)[0]==0 and Photo.about(truncated)[1]==0,"truncated header has no real dimensions")
	var bad=Photo.read(truncated)
	ck(bad.image==null and bad.why==TYPE_REASON,"truncated JPEG reason preserved without decoder error")
	for off in [16,20]:
		var zero=png.duplicate()
		for i in 4:zero[off+i]=0
		var result=Photo.read(zero)
		ck(result.image==null and result.why==TYPE_REASON,"PNG zero width/height rejected")
	var oversized=png.duplicate()
	for i in 8:oversized[16+i]=[0,0,0x75,0x30,0,0,0x75,0x30][i]
	var big=Photo.read(oversized)
	ck(big.image==null and big.why==SIZE_REASON,"normal oversized header reason preserved")
	var overflow=png.duplicate()
	for i in 8:overflow[16+i]=255
	var absurd=Photo.read(overflow)
	ck(absurd.image==null and absurd.why==SIZE_REASON,"extreme positive dimensions rejected before overflow/decoder")
	var junk=Photo.read("this is definitely not a phone photo or screenshot".to_ascii_buffer())
	ck(junk.image==null and junk.why==TYPE_REASON,"unknown format reason preserved")
	var short=Photo.read(PackedByteArray())
	ck(short.image==null and short.why=="That file could not be read","short buffer reason preserved")
	print("PHOTO_IN_PREFLIGHT checks=%d failed=%d"%[checks,failed])
	quit(1 if failed else 0)
