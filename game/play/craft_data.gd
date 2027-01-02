extends RefCounted
## The craft table: 20 crafts with five designs each, in three colours you pick.
const PARTS := ["#F28BA7","#FFF1DF","#8CCBB1"] # what the art is painted with until you choose
const GROUPS := {"wear":"Sew and wear","home":"For the home","paper":"Paper and wood"}
const PALETTE := ["#F28BA6","#EE5F7C","#C9506B","#FFB9A0","#F7A678","#E98A4B","#FFD98A","#F6CF6B","#CFE3A0","#8FCB8A","#8CCBB1","#5FA08C","#BFE3F5","#8FBDEB","#5F86C4","#C9B0EE","#9C82D6","#6C549E","#FFF1DF","#FFFFFF","#D8B08A","#8A5F48","#6B5470","#3F3B5E"]
const MAX := 120
const RANKS := ["Busy paws","Neat fingers","Pattern keeper","Workshop star","Master maker","Hands of wonder"]
const NEED := [0,5,15,35,70,120]
const STALL := ["First table","Friendly stall","Busy corner","Talk of the town","Market legend"]
const SOLD := [0,3,12,30,60]
## id: [name, group, first line, hint at the table, where it is worn, price, burst, [designs]]
const CRAFTS := {
	"plush":["Plushies","wear","Every friend starts out as a bag of fluff.","Hold on the plush to fill it with fluff","hold_right",9,"heart",["Bean bear","Cloud bunny","Dumpling cat","Pocket dino","Hug octopus"]],
	"embroid":["Embroidery","wear","A picture made of tiny hugs.","Follow the dots with the needle","patch_tummy",7,"sparkle",["Moon garden hoop","Teacup kitten hoop","Berry wreath hoop","Whale song hoop","Cottage hoop"]],
	"knit":["Knitting","wear","Click, clack, warm neck.","Tap the needle that glows","shared_neck",8,"petal",["Bobble scarf","Cable cowl","Heart row scarf","Leaf shawl","Tassel snood"]],
	"bracelet":["Bracelets","wear","One bead for every nice thing today.","String the beads in the order shown","shared_wrist",6,"star",["Candy pearls","Daisy chain","Star charms","Friendship braid","Sea shells"]],
	"ring":["Rings","wear","A very small treasure needs very big care.","Rub the gem until it shines","shared_ring",9,"sparkle",["Dewdrop ring","Twin heart ring","Moon cradle ring","Garden ring","Candy gem ring"]],
	"bow":["Hair bows","wear","Two loops, one knot, all the charm.","Pull the ribbon out to each side","shared_clip",6,"heart",["Ballroom bow","Bunny ear bow","Waterfall bow","Rosette bow","Butterfly bow"]],
	"crown":["Flower crowns","wear","The garden would like to sit on your head.","Drag flowers onto the gaps","shared_hat",8,"petal",["Daisy crown","Rose arch crown","Lavender crown","Berry vine crown","Blossom cloud crown"]],
	"print":["Fabric prints","wear","Stamp, stamp, stamp. Now it is yours.","Tap the cloth to stamp it","shared_print",7,"confetti",["Picnic cloth","Tote bag","Tassel cushion","Bunting","Wrapped parcel"]],
	"pottery":["Pottery","home","Mud with a dream.","Slide sideways to shape the clay","",9,"dust",["Belly vase","Cat ear mug","Cloud bowl","Twin jug","Bunny planter"]],
	"candle":["Candles","home","Sunlight you can keep in a drawer.","Dip the candle, then lift it out","",7,"sparkle",["Twist pillar","Macaron candle","Cake slice candle","Honeycomb candle","Moon candle"]],
	"soap":["Soap","home","Smells like a clean little cloud.","Draw swirls in the soap","",6,"bubble",["Paw soap","Cloud soap","Rose soap","Seashell soap","Jelly star soap"]],
	"perfume":["Perfume","home","A whole afternoon in one drop.","Hold a flask to add its scent","",9,"petal",["Heart bottle","Moon flask","Swan bottle","Tulip bottle","Star bottle"]],
	"bouquet":["Bouquets","home","Say it with stems.","Drag the tall flowers to the back","",7,"petal",["Sunday roses","Meadow bunch","Lavender cone","Tulip wrap","Moonflower posy"]],
	"lantern":["Lanterns","home","Paper that learned to glow.","Swipe each panel up","",8,"star",["Moon lantern","Goldfish lantern","Star lantern","Lotus lantern","House lantern"]],
	"globe":["Snow globes","home","A tiny world where it always snows softly.","Hold to pour in the water","",10,"snow",["Cottage globe","Bunny grove globe","Castle globe","Cake land globe","Coral globe"]],
	"terrarium":["Terrariums","home","A forest for your windowsill.","Hold the sack to pour a layer","",9,"leaf",["Moss hill jar","Cactus jar","Fairy door jar","Mushroom dome","Lily pond jar"]],
	"card":["Pop-up cards","paper","Open it and it jumps out to say hello.","Glue each piece on its shadow","",6,"confetti",["Birthday card","Heart burst card","Garden gate card","Rainbow card","Hello cat card"]],
	"sticker":["Sticker sheets","paper","Peel, press, giggle.","Cut along the dotted line","",5,"star",["Berry friends sheet","Night sky sheet","Cafe sheet","Ocean sheet","Boo sheet"]],
	"paper":["Paper folding","paper","One square, a hundred secrets.","Swipe along the arrow to fold","",6,"star",["Paper crane","Paper bunny","Paper fox","Paper boat","Paper butterfly"]],
	"wood":["Wooden toys","paper","It started as a plank and a good idea.","Saw back and forth","",9,"dust",["Pull along duck","Stacking bear","Little train","Spinning top","Rocking pony"]]
}
## For the page: which of the crafts Melody can put on.
static func wear(id:String)->String:return CRAFTS[id][4]
static func toy(id:String,n:int)->String:return "made_%s_%d"%[id,n]
static func known(kind:Variant)->bool:
	return kind is String and kind.get_slice_count("_")==2 and CRAFTS.has(kind.get_slice("_",0)) and kind.get_slice("_",1) in ["0","1","2","3","4"]
static func title(kind:String)->String:return CRAFTS[kind.get_slice("_",0)][7][int(kind.get_slice("_",1))]
static func colours(raw:Variant)->bool:
	if not raw is String:return false
	var list:PackedStringArray=raw.split(",")
	return list.size()==4 and Array(list.slice(0,3)).all(func(h):return h.length()==7 and h.is_valid_html_color()) and list[3] in ["1","2","3"]
static func price(m:Dictionary)->int:return CRAFTS[m.k.get_slice("_",0)][5]+3*(stars(m)-1)
static func stars(m:Dictionary)->int:return int(m.c.get_slice(",",3))
static func rank(total:int,need:=NEED)->int:
	var r:=0
	while r<need.size()-1 and total>=need[r+1]:r+=1
	return r
## Everything made stands in the room like a keepsake.
static func toys()->Dictionary:
	var out:={}
	for id in CRAFTS:
		for n in 5:out[toy(id,n)]=[CRAFTS[id][7][n],PARTS[0],"box",.075,.25,.5,1.]
	return out

## Paints a made piece: its three stand-in colours become the ones she picked.
static func dress(node:Node,colours:Array)->void:
	var retiring:Array[Material]=[]
	for m in node.find_children("*","MeshInstance3D",true,false):
		for i in m.mesh.get_surface_count():
			var own:Material=m.mesh.surface_get_material(i)
			if not own is StandardMaterial3D:continue
			var k:=PARTS.find("#"+own.albedo_color.to_html(false).to_upper())
			if k<0 or k>=colours.size():continue
			var c:=Color(colours[k])
			var out:StandardMaterial3D=own.duplicate()
			out.albedo_color=Color(c,own.albedo_color.a)
			if out.emission_enabled:out.emission=c
			var previous:Material=m.get_surface_override_material(i)
			if previous!=null and previous not in retiring:retiring.append(previous)
			m.set_surface_override_material(i,out)
	var retire:=_retire_dyes.bind(node)
	if not node.tree_exiting.is_connected(retire):node.tree_exiting.connect(retire)
	if node.is_inside_tree():_keep_dyes_for_render_update(node.get_tree(),retiring)

## The rendering server can still consume the previous override RIDs during a
## deferred scene/material update. Retain only outgoing per-instance dyes for
## two process-frame boundaries. No delayed UI navigation or shared dye cache.
static func _retire_dyes(node:Node)->void:
	var retiring:Array[Material]=[]
	for m:MeshInstance3D in node.find_children("*","MeshInstance3D",true,false):
		if m.mesh==null:continue
		for i in m.mesh.get_surface_count():
			var material:Material=m.get_surface_override_material(i)
			if material!=null and material not in retiring:retiring.append(material)
	_keep_dyes_for_render_update(node.get_tree(),retiring)

static func _keep_dyes_for_render_update(tree:SceneTree,retiring:Array[Material])->void:
	if tree==null or retiring.is_empty():return
	# Both one-shot callbacks belong to this SceneTree. On shutdown, deleting
	# the tree disconnects them and frees refs; there is no static pending list.
	tree.process_frame.connect(func():
		tree.process_frame.connect(func():retiring.clear(),CONNECT_ONE_SHOT),CONNECT_ONE_SHOT)

const CHARMS := ["heart","star","daisy","cloud","rose","leaf","moon","butterfly","strawberry","blossom","cat","whale","toadstool","snail","bunny","duck"]
const TOOLS := ["craftwheel","crafthoop","craftneedle","craftknit","craftyarn","craftpot","craftmold","craftflask","craftwrap","craftsaw","craftscissors","craftstamp","craftpress","craftstall"]

## The word a neighbor would use for a colour.
static func colour_name(hex:String)->String:
	var c:=Color(hex)
	if c.v<.45:return "dark"
	if c.s<.13:return "white"
	var h:=c.h*360.
	if h<14. or h>=310.:return "pink"
	if h<42.:return "orange" if c.s>.5 else "brown"
	if h<70.:return "yellow"
	if h<175.:return "green"
	return "blue" if h<235. else "purple"
