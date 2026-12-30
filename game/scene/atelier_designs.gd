extends RefCounted
## Handmade designs any standing model can wear: names and default colours.
## scripts/atelier_tailor.gd sews the geometry. The first word of a colour part
## picks its cloth: Satin, Fluff, Gold, Pearl, Glass and Glow behave like that.
const DRESS := {
	"shortcake":["Strawberry shortcake dress",{"Satin bodice":"#F7A8B8","Cream":"#FFF6E8","Sponge":"#F4CF96","Strawberry":"#E5485D","Seeds":"#FFE08A","Leaves":"#7DB46C","Satin ribbon":"#E5647D"}],
	"starlight":["Starry night ballgown",{"Satin bodice":"#2F3B78","Satin skirt":"#3C4B96","Glass tulle":"#8FA4F2","Glow stars":"#FFE58A","Gold trim":"#F2C661","Pearl beads":"#F4F1FF"}],
	"rosegarden":["Rose garden gown",{"Satin bodice":"#F3B6C6","Petals light":"#FBD3DC","Petals deep":"#EE92AB","Roses":"#D9486E","Leaves":"#7FAE78","Pearl beads":"#FFF7EE"}],
	"rainbow":["Rainbow cloud dress",{"Satin bodice":"#A9D8F5","Red band":"#F79AA0","Yellow band":"#FBE08D","Green band":"#A9DDB0","Blue band":"#9CCBF2","Violet band":"#C9B2EE","Fluff clouds":"#FFFFFF","Glow sun":"#FFD766"}],
	"mermaid":["Mermaid pearl dress",{"Satin bodice":"#B9A4EC","Pearl scales":"#7FD6CF","Pearl scale tips":"#B7A7F0","Glass fins":"#A6EDE6","Pearl beads":"#FFF8F2","Shells":"#FBC2CE"}],
	"snowqueen":["Snow queen coat",{"Velvet coat":"#8FB9E8","Fluff trim":"#FFFFFF","Silver embroidery":"#E6F1FF","Glow snowflakes":"#D8F1FF","Satin ribbon":"#5E86C9"}],
	"peppermint":["Peppermint candy dress",{"Satin stripes":"#F05B72","Cream stripes":"#FFF8F0","Satin bow":"#8ED6BE","Candy swirl":"#F05B72","Candy white":"#FFFFFF"}],
	"tulip":["Tulip fairy dress",{"Satin bodice":"#A6D28D","Petals outer":"#F7A86F","Petals inner":"#FFD28A","Leaves":"#7DB871","Ladybug":"#E04A4A","Ladybug spots":"#3D3238","Glow dew":"#E8FFF6"}],
	"lace":["Frilly lace doll dress",{"Velvet bodice":"#8E5A79","Velvet skirt":"#A66E8E","Lace":"#FFF6EE","Satin ribbon":"#F2AEC2","Pearl beads":"#FFF9F0","Roses":"#EE8FA8"}],
	"cupcake":["Cupcake dress",{"Paper cup":"#8FD3D0","Paper cup trim":"#FFFFFF","Frosting":"#FBC1D4","Sprinkles pink":"#F0668C","Sprinkles yellow":"#FFD766","Sprinkles blue":"#79B8EE","Cherry":"#DE3F57","Stem":"#7DA765"}],
}
const HAT := {
	"cakehat":["Strawberry cake hat",{"Sponge":"#F4CF96","Cream":"#FFF6E8","Strawberry":"#E5485D","Seeds":"#FFE08A","Leaves":"#7DB46C","Plate":"#BFE3E6","Gold rim":"#F2C661"}],
	"starband":["Wobbly star headband",{"Satin band":"#8F9BEA","Springs":"#C9D2FF","Glow stars":"#FFE070","Pearl beads":"#FFFFFF"}],
	"sunhat":["Daisy sun hat",{"Straw":"#F0D49A","Straw weave":"#DDB873","Satin ribbon":"#F08FA8","Daisies":"#FFFFFF","Daisy hearts":"#F7C64E","Leaves":"#86B878"}],
	"giantbow":["Giant satin bow",{"Satin bow":"#F27F9C","Lace":"#FFF6F2","Pearl beads":"#FFF9F0"}],
	"icecrown":["Ice crystal crown",{"Glass crystals":"#A9E4FF","Glow core":"#D9F6FF","Silver band":"#DCE8F7","Pearl beads":"#FFFFFF"}],
	"rainbowband":["Rainbow cloud headband",{"Red arc":"#F79AA0","Yellow arc":"#FBE08D","Green arc":"#A9DDB0","Blue arc":"#9CCBF2","Fluff clouds":"#FFFFFF","Satin band":"#C9B2EE"}],
	"teacup":["Teacup hat",{"Porcelain":"#FFF8F0","Tea":"#C98A56","Roses":"#EE8FA8","Leaves":"#86B878","Gold rim":"#F2C661","Sugar":"#FFFFFF"}],
	"berrycrown":["Berry garland",{"Vine":"#7DA765","Leaves":"#8FC07E","Strawberry":"#E5485D","Seeds":"#FFE08A","Blueberry":"#6E7FD1","Blossoms":"#FFFFFF","Blossom hearts":"#F7C64E"}],
}
const HALO := {
	"golden":["Golden star halo",{"Glow ring":"#FFE28A","Gold stars":"#F6C95B"}],
	"double":["Double ribbon halo",{"Glow ring":"#FFD0E2","Satin ribbon":"#C9A7F0","Pearl beads":"#FFFFFF"}],
	"pearls":["Pearl loop halo",{"Pearl beads":"#FFF6EE","Pearl accents":"#F7C3D3","Glow core":"#FFF0D8"}],
	"rosevine":["Rose vine halo",{"Vine":"#7DA765","Leaves":"#93C284","Roses":"#EE7F9D","Glow dew":"#F4FFE8"}],
	"orbit":["Planet orbit halo",{"Glow ring":"#A9B8FF","Planet":"#F7B28C","Planet ring":"#FBE3A6","Moon":"#E8E4FF","Glow stars":"#FFE58A"}],
	"cloudring":["Cloud halo",{"Fluff clouds":"#FFFFFF","Fluff blush":"#FBD3E0","Glow stars":"#FFE58A"}],
	"heartring":["Heart halo",{"Glow heart":"#FF9FBE","Satin ribbon":"#E5647D","Pearl beads":"#FFF6F2"}],
	"crescent":["Crescent moon halo",{"Glow moon":"#FFF0B3","Gold chain":"#F2C661","Glow stars":"#D9E3FF"}],
}
const BACK := {
	"butterfly":["Stained glass butterfly wings",{"Glass upper":"#F59BC0","Glass lower":"#9CB6F5","Gold veins":"#E9B95A","Pearl spots":"#FFF6D8"}],
	"crystal":["Ice crystal wings",{"Glass crystals":"#A9E4FF","Glass tips":"#D6C8FF","Glow core":"#E3FAFF"}],
	"cloudwings":["Fluffy cloud wings",{"Fluff clouds":"#FFFFFF","Fluff blush":"#CFE6FB","Glow stars":"#FFE58A"}],
	"bat":["Sweet bat wings",{"Velvet wings":"#7B5C9E","Satin lining":"#B892D8","Hearts":"#F58CAB","Satin bow":"#F2AEC2"}],
	"dragonfly":["Dragonfly wings",{"Glass wings":"#A9F0D8","Glass edges":"#7FC9EE","Silver veins":"#DDF3F0","Glow dew":"#F0FFD8"}],
	"bigbow":["Giant ribbon bow",{"Satin bow":"#F7A3BA","Satin lining":"#F07C9B","Lace":"#FFF6F2","Roses":"#D9486E","Leaves":"#7FAE78"}],
	"berrypack":["Strawberry backpack",{"Fluff strawberry":"#E9566B","Seeds":"#FFE08A","Leaves":"#7DB46C","Straps":"#C98A6A","Gold buckle":"#F2C661","Smile":"#5A3040","Blush":"#FFB3BE"}],
	"feather":["Rainbow feather wings",{"Feathers pink":"#FBC3D6","Feathers yellow":"#FDEBAF","Feathers blue":"#B9DDF9","Gold shafts":"#EFC877"}],
}
const NECK := {
	"heartpearls":["Pearl and heart necklace",{"Pearl beads":"#FFF6EE","Gold clasp":"#F2C661","Glass heart":"#F27F9C"}],
	"bell":["Kitty bell ribbon",{"Satin ribbon":"#E5647D","Gold bell":"#F6C95B","Bell slot":"#6B4A3A"}],
	"ruffle":["Royal ruffle collar",{"Lace":"#FFF9F4","Satin ribbon":"#7F96E0","Gold brooch":"#F2C661","Glass gem":"#7FD0F0"}],
	"scarf":["Chunky knit scarf",{"Fluff yarn":"#F0A08A","Fluff stripes":"#FFF1E0","Pompoms":"#FFF1E0"}],
	"berrychain":["Strawberry charm necklace",{"Gold chain":"#F2C661","Strawberry":"#E5485D","Seeds":"#FFE08A","Leaves":"#7DB46C"}],
	"starchoker":["Glowing star choker",{"Velvet band":"#3C4B96","Glow stars":"#FFE58A","Pearl beads":"#F4F1FF"}],
}
const FACE := {
	"heartglasses":["Heart glasses",{"Frames":"#F0668C","Glass lenses":"#FFC4D6","Pearl beads":"#FFF6EE"}],
	"roundglasses":["Little round glasses",{"Gold frames":"#E9B95A","Glass lenses":"#DDF1FF","Gold chain":"#F2C661"}],
	"starshades":["Star party glasses",{"Frames":"#FFD25E","Glass lenses":"#FFB07F","Pearl beads":"#FFFFFF"}],
	"catglasses":["Cat ear glasses",{"Frames":"#8E6FC0","Glass lenses":"#DCCBFA","Silver stars":"#F0F0FF"}],
	"monocle":["Flower monocle",{"Gold frames":"#E9B95A","Petals":"#FBC1D4","Glass lenses":"#E6F6FF","Gold chain":"#F2C661"}],
}
const CLIP := {
	"bows":["Ribbon hair bow",{"Satin bow":"#F27F9C","Lace":"#FFF6F2","Pearl beads":"#FFF9F0"}],
	"roses":["Rose cluster clip",{"Roses":"#EE7F9D","Roses light":"#FBD3DC","Leaves":"#86B878","Pearl beads":"#FFF9F0"}],
	"stars":["Shooting star clip",{"Glow stars":"#FFE070","Satin tail":"#A9B8FF","Satin tail light":"#D9C8FF"}],
	"mooncharm":["Moon and star charm",{"Gold moon":"#F6D37A","Glow stars":"#D9E3FF","Gold chain":"#F2C661"}],
	"butterflyclip":["Butterfly clip",{"Glass wings":"#A7C4FF","Gold veins":"#E9B95A","Pearl beads":"#FFF6EE"}],
	"candyclip":["Candy sweets clip",{"Candy swirl":"#F0668C","Candy white":"#FFFFFF","Wrapper":"#8FD3D0","Donut":"#E8B57A","Donut icing":"#FBC1D4","Sprinkles":"#79B8EE"}],
}
const WRIST := {
	"frills":["Frilly lace cuffs",{"Lace":"#FFF6EE","Satin ribbon":"#F2AEC2"}],
	"pearlcuffs":["Pearl bracelets",{"Pearl beads":"#FFF6EE","Pearl accents":"#F7C3D3","Gold charm":"#F2C661"}],
	"scrunchies":["Velvet scrunchies",{"Velvet":"#C97BA5","Gold charm":"#F2C661"}],
	"starbangles":["Glowing star bangles",{"Gold bangle":"#F2C661","Glow stars":"#FFE58A"}],
	"flowercuffs":["Flower cuffs",{"Vine":"#8FBF80","Blossoms":"#FFFFFF","Blossom hearts":"#F7C64E","Roses":"#EE8FA8"}],
}
const SHOES := {
	"bunnyslippers":["Bunny slippers",{"Fluff bunny":"#FFFFFF","Ear pink":"#FBC1D4","Eyes":"#4A3A44","Nose":"#F0899F","Sole":"#F7DCE3"}],
	"starplatforms":["Star platform shoes",{"Satin shoe":"#8F9BEA","Platform":"#F6F2FF","Glow stars":"#FFE070","Straps":"#5E6CC9"}],
	"cloudbooties":["Cloud booties",{"Fluff clouds":"#FFFFFF","Knit boot":"#BFDDF7","Glow stars":"#FFE58A","Sole":"#E8F3FD"}],
	"maryjanes":["Bow Mary Janes",{"Satin shoe":"#D9486E","Straps":"#B8335A","Satin bow":"#FBC1D4","Pearl beads":"#FFF6EE","Sole":"#7A4A3A","Socks lace":"#FFF9F4"}],
	"berryshoes":["Strawberry shoes",{"Strawberry":"#E9566B","Seeds":"#FFE08A","Leaves":"#7DB46C","Blossoms":"#FFFFFF","Blossom hearts":"#F7C64E","Sole":"#FFF1E0"}],
	"rosebooties":["Rose lace booties",{"Velvet boot":"#A66E8E","Lace":"#FFF6EE","Roses":"#EE8FA8","Leaves":"#86B878","Satin laces":"#F2AEC2","Sole":"#6E4760"}],
}
const PATCH := {
	"heart":["Stitched heart",{"Felt":"#F27F9C","Border":"#FFF6F2","Stitches":"#D9486E","Pearl button":"#FFF6EE"}],
	"star":["Sparkle star",{"Felt":"#FFD766","Border":"#FFF8E6","Stitches":"#E9A93F","Glow gem":"#FFF4C2"}],
	"berry":["Strawberry patch",{"Strawberry":"#E5485D","Seeds":"#FFE08A","Leaves":"#7DB46C","Border":"#FFF6F2","Stitches":"#F7A8B8"}],
	"bunny":["Bunny face",{"Felt":"#FFFFFF","Ear pink":"#FBC1D4","Border":"#BFE3E6","Eyes":"#4A3A44","Blush":"#F9A9B8","Stitches":"#8FC7CC"}],
	"bear":["Teddy face",{"Felt":"#D9A577","Muzzle":"#F6E0C4","Border":"#FFF1DC","Eyes":"#4A3A44","Blush":"#F0A090","Stitches":"#B98050"}],
	"cloud":["Rainbow cloud",{"Fluff cloud":"#FFFFFF","Red arc":"#F79AA0","Yellow arc":"#FBE08D","Blue arc":"#9CCBF2","Eyes":"#5A6A8A","Blush":"#FBC1D4"}],
	"moon":["Sleepy moon",{"Felt":"#FFE9A8","Border":"#4B5AA5","Stitches":"#8F9BEA","Eyes":"#6B5A3A","Glow stars":"#FFF4C2"}],
	"cherry":["Twin cherries",{"Cherry":"#DE3F57","Stem":"#7DA765","Leaves":"#8FC07E","Border":"#FFF6F2","Stitches":"#F7A8B8","Shine":"#FFD9DF"}],
	"daisy":["Daisy patch",{"Blossoms":"#FFFFFF","Blossom hearts":"#F7C64E","Border":"#BFE0B0","Stitches":"#86B878"}],
	"mushroom":["Tiny mushroom",{"Cap":"#E9566B","Spots":"#FFFFFF","Stalk":"#FFF1DC","Border":"#D9ECC8","Stitches":"#86B878","Eyes":"#4A3A44"}],
	"blush":["Rosy blush",{"Blush":"#F9A9B8","Shine":"#FFFFFF"}],
	"bandage":["Heart bandage",{"Bandage":"#F9C9A8","Pad":"#FFE6D2","Heart":"#F0668C","Dots":"#E8A982"}],
	"cupcake":["Cupcake patch",{"Paper cup":"#8FD3D0","Frosting":"#FBC1D4","Cherry":"#DE3F57","Sprinkles":"#FFD766","Border":"#FFF9F4","Stitches":"#BFE3E6"}],
	"butterfly":["Butterfly sticker",{"Upper wings":"#B9A4EC","Lower wings":"#F7A8C8","Gold veins":"#E9B95A","Border":"#FFFFFF"}],
	"planet":["Little planet",{"Planet":"#F7B28C","Planet bands":"#F4926F","Gold ring":"#F6D37A","Border":"#3C4B96","Glow stars":"#FFE58A","Stitches":"#8F9BEA"}],
	"letter":["Love letter",{"Paper":"#FFF9EE","Paper fold":"#F3E2C8","Heart":"#E5485D","Border":"#F7C3D3","Stitches":"#E98FA8"}],
	"gem":["Jewel sticker",{"Glass gem":"#7FD0F0","Gold setting":"#F2C661","Pearl beads":"#FFFFFF"}],
}
# Two more fields: how the motes move and how many there are.
const AURA := {
	"hearts":["Soft heart orbit",{"Glow hearts":"#FF9FBE","Satin hearts":"#F56F95","Glow light":"#FFC4D8"},"orbit",12],
	"stars":["Tiny floating stars",{"Glow stars":"#FFE58A","Gold stars":"#F6C95B","Glow light":"#FFF0BF"},"drift",16],
	"rosefall":["Falling rose petals",{"Petals deep":"#E5647D","Petals light":"#FBC1D0","Glow light":"#FFD6DE"},"fall",16],
	"clouds":["Cloud puffs",{"Fluff clouds":"#FFFFFF","Fluff blush":"#D3E8FC","Glow light":"#DDF0FF"},"orbit",8],
	"butterflies":["Butterfly motes",{"Glass wings":"#A7C4FF","Glass wings pink":"#F9B6D2","Gold bodies":"#E9B95A","Glow light":"#D9E3FF"},"flutter",9],
	"moondust":["Moon dust",{"Glow moons":"#FFF0B3","Glow dust":"#C9D2FF","Glow light":"#C9CCFF"},"rings",16],
	"snow":["Snowflake drift",{"Glow snowflakes":"#E3F6FF","Pearl snow":"#FFFFFF","Glow light":"#D3EEFF"},"fall",16],
	"blossoms":["Cherry blossoms",{"Blossoms":"#FBC1D4","Blossom hearts":"#E5647D","Petals light":"#FDDDE7","Glow light":"#FFDCE8"},"fall",15],
	"pearls":["Twinkling pearls",{"Pearl beads":"#FFF6EE","Pearl accents":"#D9C8FF","Glow light":"#FFF3E3"},"rings",18],
	"ribbons":["Ribbon spiral",{"Satin ribbon":"#F27F9C","Satin ribbon light":"#FBD3DC","Glow stars":"#FFE9A8","Glow light":"#FFD0E0"},"spiral",12],
	"candy":["Candy sparkles",{"Candy swirl":"#F0668C","Candy white":"#FFFFFF","Wrapper":"#8FD3D0","Glow stars":"#FFE58A","Glow light":"#FFE0EC"},"orbit",11],
	"feathers":["Feather fall",{"Feathers white":"#FFFFFF","Feathers blue":"#CFE2FA","Gold shafts":"#EFC877","Glow light":"#EEF5FF"},"fall",12],
	"bubbles":["Rainbow bubbles",{"Glass bubbles":"#BFE8FF","Glass bubbles pink":"#FBD0EC","Glow shine":"#FFFFFF","Glow light":"#DDF5FF"},"rise",14],
	"berries":["Strawberry blossom orbit",{"Strawberry":"#E5485D","Seeds":"#FFE08A","Leaves":"#7DB46C","Blossoms":"#FFFFFF","Blossom hearts":"#F7C64E","Glow light":"#FFD3D8"},"orbit",10],
	"fireflies":["Warm firefly glow",{"Glow fireflies":"#FFE36E","Glow halo":"#FFF3B0","Glow light":"#FFF0B8"},"drift",18],
	"music":["Happy music notes",{"Notes":"#8E6FC0","Notes pink":"#F27F9C","Glow stars":"#FFE58A","Glow light":"#E6D9FF"},"rise",12],
}
const EYES := {
	"stars":["Star sparkles",{"Glow stars":"#FFF4C2","Glow shine":"#FFFFFF"}],
	"hearts":["Heart sparkles",{"Glow hearts":"#FF9FBE","Glow shine":"#FFFFFF"}],
	"twinkle":["Big twinkle",{"Glow twinkle":"#FFFFFF","Glow shine":"#CFE6FF"}],
	"lashes":["Curly lashes",{"Lashes":"#4A3440","Glow shine":"#FFFFFF"}],
}
# Slot -> [menu label, {choice: [name, factor]}, the slots it adjusts]. The
# unlisted choice is "original". No slots listed means it is always offered.
const TUNE := {
	"aura_glow":["Aura glow",{"off":["Off",0.],"soft":["Soft",.5],"bright":["Bright",1.6]},["shared_aura"]],
	"aura_amount":["Aura amount",{"few":["A few",.5],"many":["Many",1.6]},["shared_aura"]],
	"aura_size":["Aura size",{"tiny":["Tiny",.65],"big":["Big",1.4],"huge":["Huge",1.9]},["shared_aura"]],
	"aura_speed":["Aura speed",{"slow":["Slow",.45],"fast":["Fast",2.]},["shared_aura"]],
	"hat_size":["Hat size",{"tiny":["Tiny",.7],"small":["Small",.85],"big":["Big",1.2],"huge":["Huge",1.45]},["shared_hat"]],
	"halo_size":["Halo size",{"small":["Small",.8],"big":["Big",1.2]},["shared_halo"]],
	"back_size":["Back piece size",{"small":["Small",.75],"big":["Big",1.25],"huge":["Huge",1.5]},["shared_back"]],
	"clip_size":["Hair clip size",{"small":["Small",.75],"big":["Big",1.35]},["shared_clip"]],
	"patch_size":["Patch size",{"small":["Small",.7],"big":["Big",1.35]},PATCHES],
	"patch_tilt":["Patch tilt",{"left":["To the left",18.],"right":["To the right",-18.]},PATCHES],
	"eye_size":["Eye size",{"small":["Smaller",.88],"big":["Bigger",1.14],"huge":["Sparkly huge",1.28]},[]],
	"ear_size":["Ear size",{"small":["Small",.85],"big":["Big",1.12],"huge":["Extra floppy",1.25]},[]],
}
# Where a patch goes: menu label, joint, a point in front of it, the way toward
# her, and its size. The actor lays it on whatever cloth it meets there.
const PLACES := {
	"patch_forehead":["Forehead patch","Head",Vector3(0,.125,1),Vector3(0,0,-1),.85],
	"patch_cheek_l":["Left cheek sticker","Head",Vector3(-.205,-.168,1),Vector3(0,0,-1),.52],
	"patch_cheek_r":["Right cheek sticker","Head",Vector3(.205,-.168,1),Vector3(0,0,-1),.52],
	"patch_ear_l":["Left ear patch","Ear_L",Vector3.ZERO,Vector3(0,0,-1),.95],
	"patch_ear_r":["Right ear patch","Ear_R",Vector3.ZERO,Vector3(0,0,-1),.95],
	"patch_tummy":["Tummy patch","Body",Vector3(0,.075,1),Vector3(0,0,-1),1.],
	"patch_hip":["Skirt patch","Body",Vector3(.6,-.035,.8),Vector3(-.6,0,-.8),1.],
	"patch_shoe_l":["Left shoe patch","Foot_L",Vector3(0,.72,.77),Vector3(0,-.74,-.67),.62],
	"patch_shoe_r":["Right shoe patch","Foot_R",Vector3(0,.72,.77),Vector3(0,-.74,-.67),.62],
}
const PATCHES := ["patch_forehead","patch_cheek_l","patch_cheek_r","patch_ear_l","patch_ear_r","patch_tummy","patch_hip","patch_shoe_l","patch_shoe_r"]
const LABELS := {"shared_aura":"Aura","shared_halo":"Halo","shared_clip":"Hair clip","shared_face":"Glasses","shared_eyes":"Eye sparkles","shared_neck":"Necklace","shared_wrist":"Bracelets"}
# Which designs each spot offers, next to what it can borrow from other models.
static func add_to(shared:Dictionary)->Dictionary:
	var own:={"shared_aura":AURA,"shared_hat":HAT,"shared_halo":HALO,"shared_clip":CLIP,"shared_face":FACE,"shared_eyes":EYES,"shared_neck":NECK,"shared_dress":DRESS,"shared_wrist":WRIST,"shared_back":BACK,"shared_shoes":SHOES}
	var out:={}
	for spot in own:
		out[spot]=own[spot].duplicate()
		out[spot].merge(shared.get(spot,{}))
	for spot in PLACES:out[spot]=PATCH
	out.merge(shared)
	for spot in TUNE:out[spot]=TUNE[spot][1]
	return out
