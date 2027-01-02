extends RefCounted
## Opens a photo from the phone: right way up, a sensible size, or a plain
## reason why not. Photos never leave the phone.
const LONG := 1600 # pixels on the long side, sharper than any wall needs
const BIGGEST := 60*1024*1024
const MOST := 64_000_000 # pixels; more could run the phone out of memory

static func _two(b:PackedByteArray,at:int,small_end:=false)->int:
	if at<0 or at+1>=b.size():return 0
	return b[at]|b[at+1]<<8 if small_end else b[at]<<8|b[at+1]
static func _four(b:PackedByteArray,at:int,small_end:=false)->int:
	return _two(b,at,small_end)|_two(b,at+2,small_end)<<16 if small_end else _two(b,at)<<16|_two(b,at+2)

## [width, height, EXIF orientation] read from the headers, before decoding.
static func about(b:PackedByteArray)->Array:
	if b.size()<30:return [0,0,1]
	if b[0]==0x89:return [_four(b,16),_four(b,20),1]
	if b[0]!=0xFF:return [0,0,1]
	var turn:=1
	var at:=2
	while at+9<b.size() and b[at]==0xFF:
		var kind:=b[at+1]
		if kind==0xFF: # padding
			at+=1
			continue
		if kind>=0xC0 and kind<=0xCF and kind not in [0xC4,0xC8,0xCC]:return [_two(b,at+7),_two(b,at+5),turn]
		if kind==0xDA:break
		if kind==0xE1 and b.slice(at+4,at+8).get_string_from_ascii()=="Exif":
			var t:=at+10
			var end:=b[t]==0x49 if t<b.size() else false
			var dir:=t+_four(b,t+4,end)
			for i in mini(_two(b,dir,end),64):
				if _two(b,dir+2+i*12,end)==0x112:turn=clampi(_two(b,dir+10+i*12,end),1,8)
		at+=2+maxi(2,_two(b,at+2))
	return [0,0,turn]

static func read(b:PackedByteArray)->Dictionary: # {image, why}
	if b.size()<30:return {"image":null,"why":"That file could not be read"}
	if b.size()>BIGGEST:return {"image":null,"why":"That photo is too big. Crop it or take a screenshot of it"}
	var info:=about(b)
	var jpeg:=b[0]==0xFF and b[1]==0xD8
	var png:=b[0]==0x89 and b[1]==0x50
	# JPEG and PNG need positive header dimensions before the native decoder.
	# WebP uses the separate existing decoder path; about() does not parse it.
	if (jpeg or png) and (info[0]<=0 or info[1]<=0):return {"image":null,"why":"That kind of picture does not open here. Use JPG, PNG or WebP, or a screenshot of it"}
	# Test each dimension first so forged 32-bit PNG sizes cannot overflow
	# the signed product and bypass the existing pixel limit.
	if info[0]>MOST or info[1]>MOST or info[0]*info[1]>MOST:return {"image":null,"why":"That photo is too big. Crop it or take a screenshot of it"}
	var image:=Image.new()
	var good:=ERR_FILE_UNRECOGNIZED
	if jpeg:good=image.load_jpg_from_buffer(b)
	elif png:good=image.load_png_from_buffer(b)
	elif b.slice(0,4).get_string_from_ascii()=="RIFF" and b.slice(8,12).get_string_from_ascii()=="WEBP":good=image.load_webp_from_buffer(b)
	if good!=OK or image.is_empty():return {"image":null,"why":"That kind of picture does not open here. Use JPG, PNG or WebP, or a screenshot of it"}
	var k:=float(LONG)/maxi(image.get_width(),image.get_height())
	if k<1.:image.resize(maxi(1,roundi(image.get_width()*k)),maxi(1,roundi(image.get_height()*k)),Image.INTERPOLATE_LANCZOS)
	if info[2] in [2,4,5,7]:image.flip_x()
	match info[2]:
		3,4:image.rotate_180()
		5,8:image.rotate_90(COUNTERCLOCKWISE)
		6,7:image.rotate_90(CLOCKWISE)
	# See-through stickers and logos get paper behind them.
	if image.detect_alpha()!=Image.ALPHA_NONE:
		image.convert(Image.FORMAT_RGBA8)
		var paper:=Image.create(image.get_width(),image.get_height(),false,Image.FORMAT_RGBA8)
		paper.fill(Color("#fffdf6"))
		paper.blend_rect(image,Rect2i(Vector2i.ZERO,image.get_size()),Vector2i.ZERO)
		image=paper
	image.convert(Image.FORMAT_RGB8)
	return {"image":image,"why":""}
