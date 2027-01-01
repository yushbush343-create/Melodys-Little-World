extends RefCounted
## Picture frames: 24 designs in 6 shapes and 4 sizes, three colours each, and
## how the photo sits inside. A frame's look lives beside its picture's spot.
const PARTS := ["#F28BA7","#FFF1DF","#8CCBB1"] # the stand-in colours of Craft
# [name, width, height, corner]; round and heart have no corners
const SHAPES := {"wide":["Wide",.80,.60,.06],"tall":["Tall",.60,.80,.06],"square":["Square",.68,.68,.06],"cinema":["Extra wide",.98,.54,.06],"round":["Round",.74,.74,0.],"heart":["Heart",.84,.80,0.]}
const SIZES := {"small":["Small",.65],"medium":["Medium",1.],"large":["Large",1.4],"giant":["Giant",1.9]}
const TILTS := {"left":["Left",7.],"none":["Straight",0.],"right":["Right",-7.]}
const ZOOM := 4.
const WORDS := 26
const STYLES := {
	"ribbon":["Big bow",["#F28BA6","#FFFDF8","#FFD98A"]],"daisy":["Daisy chain",["#CFE3A0","#FFFDF8","#F6CF6B"]],
	"biscuit":["Iced biscuit",["#F7A678","#FFFDF8","#F28BA6"]],"cloud":["Cloud nap",["#BFE3F5","#FFFDF8","#FFD98A"]],
	"bunny":["Bunny hug",["#FFFDF8","#F9D3DC","#F28BA6"]],"kitty":["Kitty peek",["#F7A678","#FFF1DF","#F28BA6"]],
	"shell":["Mermaid mail",["#7CC5B8","#FFF1DF","#F9D3DC"]],"rose":["Rose vine",["#8CCBB1","#EE5F7C","#FFB9A0"]],
	"candy":["Candy cane",["#EE5F7C","#FFFDF8","#8CCBB1"]],"star":["Wishing star",["#9C82D6","#FFD98A","#FFFDF8"]],
	"mushroom":["Snail walk",["#C98F5C","#EE5F6E","#CFE3A0"]],"castle":["Tiny castle",["#D9C8F0","#F28BA6","#FFD98A"]],
	"choco":["Melted chocolate",["#7A4A30","#F9D3DC","#EE5F6E"]],"lace":["Grandma's lace",["#FFF1DF","#FFFDF8","#F28BA6"]],
	"honey":["Honey drip",["#F6CF6B","#FFB347","#FFFDF8"]],"moon":["Moon and sleepy sheep",["#5F6FB5","#FFD98A","#FFFDF8"]],
	"toast":["Jam toast",["#D8A066","#FFF1DF","#E9394F"]],"pencil":["Art class",["#FFD36B","#F28BA6","#7CB8E8"]],
	"washi":["Taped snapshot",["#FFFDF8","#F28BA6","#8CCBB1"]],"winter":["Snow day",["#A9DDF5","#FFFDF8","#EE5F7C"]],
	"butterfly":["Butterfly garden",["#CFE3A0","#9C82D6","#F28BA6"]],"piano":["Little song",["#47283C","#FFFDF8","#F28BA6"]],
	"rainbow":["Over the rainbow",["#F28BA6","#FFD98A","#7CB8E8"]],"crown":["Royal portrait",["#C9506B","#F6CF6B","#A9DDF5"]]}

static func fresh(style:="ribbon",shape:="wide")->Dictionary:
	return {"style":style,"shape":shape,"size":"medium","c":STYLES[style][1].duplicate(),"zoom":1.,"x":.5,"y":.5,"turn":0,"tilt":"none","lights":false,"words":""}

## Whatever was saved, made safe to hang.
static func clean(raw:Dictionary)->Dictionary:
	var out:=fresh(raw.get("style") if STYLES.has(raw.get("style")) else "ribbon",raw.get("shape") if SHAPES.has(raw.get("shape")) else "wide")
	if SIZES.has(raw.get("size")):out.size=raw.size
	if TILTS.has(raw.get("tilt")):out.tilt=raw.tilt
	var c:Variant=raw.get("c")
	if c is Array:
		for i in mini(3,c.size()):
			if c[i] is String and c[i].is_valid_html_color():out.c[i]=c[i]
	for k in [["zoom",1.,ZOOM],["x",0.,1.],["y",0.,1.]]:
		var v:Variant=raw.get(k[0])
		if (v is float or v is int) and is_finite(v):out[k[0]]=clampf(v,k[1],k[2])
	if raw.get("turn") is float or raw.get("turn") is int:out.turn=posmod(int(raw.turn),4)
	out.lights=raw.get("lights") is bool and raw.lights
	if raw.get("words") is String:out.words=raw.words.strip_edges().left(WORDS)
	return out

static func extent(look:Dictionary)->Vector2: # the picture itself
	return Vector2(SHAPES[look.shape][1],SHAPES[look.shape][2])*SIZES[look.size][1]
static func outer(look:Dictionary)->Vector2:return extent(look)+Vector2(.16,.16)*SIZES[look.size][1]

## The picture's edge, clockwise from the top middle, evenly spaced.
static func outline(shape:String,n:=96)->PackedVector2Array:
	var s:Array=SHAPES[shape]
	var half:=Vector2(s[1],s[2])*.5
	var line:=PackedVector2Array()
	if shape in ["round","heart"]:
		for i in 240:
			var a:=TAU*i/240.
			if shape=="round":line.append(Vector2(sin(a),cos(a))*half)
			else:line.append(Vector2(pow(sin(a),3.),(13.*cos(a)-5.*cos(2.*a)-2.*cos(3.*a)-cos(4.*a)+2.5)/14.6)*half)
	else:
		line.append(Vector2(0,half.y))
		for k in 4:
			var mid:Vector2=(half-Vector2.ONE*s[3])*Vector2([1,1,-1,-1][k],[1,-1,-1,1][k])
			for i in 13:
				var a:=PI*.5*(k+i/12.)
				line.append(mid+Vector2(sin(a),cos(a))*s[3])
	var far:=[0.]
	for i in line.size():far.append(far[-1]+line[i].distance_to(line[(i+1)%line.size()]))
	var out:=PackedVector2Array()
	var at:=0
	for i in n:
		var want:float=far[-1]*i/n
		while far[at+1]<want:at+=1
		out.append(line[at].lerp(line[(at+1)%line.size()],(want-far[at])/maxf(.00001,far[at+1]-far[at])))
	return out

## Which part of the photo shows: [middle, width and height] in photo sizes.
static func window(look:Dictionary,photo:Vector2)->Rect2:
	var hole:=extent(look)
	if int(look.turn)%2:photo=Vector2(photo.y,photo.x)
	var fits:=Vector2(minf(1.,hole.x/hole.y*photo.y/photo.x),minf(1.,hole.y/hole.x*photo.x/photo.y))/float(look.zoom)
	return Rect2((Vector2.ONE-fits)*Vector2(look.x,look.y),fits)
