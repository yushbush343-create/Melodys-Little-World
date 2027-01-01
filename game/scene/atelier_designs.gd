extends RefCounted
## The themed sets, written by scripts/make_atelier_shared.gd.
const SETS := preload("res://scene/atelier_sets.json")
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
	"sunflower":["Sunflower field dress",{"Satin bodice":"#8CC28B","Petals deep":"#F7A93B","Petals light":"#FFD45C","Seeds":"#7A4B2E","Leaves":"#7CC08A","Honey":"#FFCB4D","Stripes":"#6A4A3F","Glass wings":"#DFF0FF"}],
	"watermelon":["Watermelon picnic dress",{"Satin flesh":"#FF7F8E","Pale rind":"#E6F7CF","Green rind":"#5DB075","Dark stripes":"#2F7D4A","Seeds":"#4A3230"}],
	"bumblebee":["Honey bumblebee dress",{"Fluff honey":"#FFCF5C","Fluff stripes":"#5A4038","Glass syrup":"#F5A623","Daisies":"#FFFFFF","Daisy hearts":"#FFC94F"}],
	"pumpkin":["Pumpkin patch dress",{"Velvet bodice":"#5C4470","Pumpkin":"#FF9A4A","Leaves":"#7CC08A","Vine":"#6FB27A","Glow face":"#FFE27A","Satin ribbon":"#8A62B0"}],
	"jellyfish":["Moon jellyfish dress",{"Satin bodice":"#C3B4F5","Glass bell":"#A9C8FF","Pearl beads":"#FFF6EE","Glow spots":"#FFE3F3","Satin tentacles":"#FFD0EA","Glass tentacles":"#BBD3FF"}],
	"gingerbread":["Gingerbread house dress",{"Gingerbread":"#C98A55","Icing":"#FFFBF5","Gumdrops red":"#EB5C73","Gumdrops green":"#7FCB8D","Gumdrops yellow":"#FFD25E","Candy white":"#FFFAF5","Candy red":"#E8566D"}],
	"pajamas":["Dreamy cloud pajamas",{"Knit cotton":"#C9DBFB","Glow stars":"#FFE58A","Glow moons":"#FFF0B3","Fluff clouds":"#FFFFFF","Fluff trim":"#FFFFFF","Satin piping":"#8FA9EC","Pearl buttons":"#FFFFFF","Eyes":"#3A2B35"}],
	"macaron":["Macaron tower dress",{"Satin bodice":"#FFE1EA","Macaron pink":"#FBB6CB","Cream":"#FFF8EC","Gold leaf":"#EDC062","Macaron mint":"#B5E8CF","Macaron lemon":"#FFEDA0","Satin ribbon":"#F59AB8"}],
	"peacock":["Peacock feather dress",{"Satin bodice":"#3F8FA8","Feathers light":"#79CDB6","Gold eyes":"#EDC062","Blue eyes":"#3E6BD6","Glow dots":"#BFF7FF","Feathers":"#3FA59C"}],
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
	"goldcrown":["Royal gold crown",{"Velvet cap":"#C23B57","Gold crown":"#EDC062","Fluff ermine":"#FFFFFF","Ermine spots":"#3B3342","Pearl beads":"#FFF6EE","Glass sapphires":"#5B8EF0","Glass rubies":"#F04A6C"}],
	"partyhat":["Birthday party hat",{"Satin cone":"#FFB3CB","Stripes":"#FFF4C9","Pompoms":"#FF9FBE","Glow confetti":"#FFE88F","Satin curls":"#A9D8FF"}],
	"catears":["Kitty ears with bells",{"Satin band":"#F29DB8","Fluff ears":"#FFF3F6","Satin lining":"#FFD3DF","Fluff tufts":"#FFFFFF","Satin bow":"#F4809F","Gold bell":"#EDC062"}],
	"chef":["Little baker hat",{"Cotton hat":"#FFFFFF","Satin ribbon":"#F59AB8","Strawberry":"#F0566F","Seeds":"#4A3230","Silver whisk":"#DDE6F2"}],
	"nightcap":["Sleepy moon nightcap",{"Knit stripes":"#C9D8FB","Knit cap":"#9DB8F2","Fluff trim":"#FFFFFF","Glow moon":"#FFF0B3","Glow stars":"#FFE58A"}],
	"friedegg":["Sunny egg hat",{"Porcelain egg":"#FFFFFF","Glass yolk":"#FFC23F","Yolk":"#FFC23F","Shine":"#FFFFFF","Eyes":"#3A2B35","Bacon":"#D9694F","Bacon fat":"#FBD9C0","Parsley":"#6DB868","Glow shine":"#FFFFFF","Blush":"#FFA9B8"}],
	"propeller":["Propeller cap",{"Red panel":"#F06D7F","Yellow panel":"#FFD766","Blue panel":"#6FA9EE","Stitches":"#FFFFFF","Gold pin":"#EDC062"}],
	"flowerpot":["Happy flowerpot",{"Terracotta":"#E59A73","Soil":"#6B4636","Eyes":"#3A2B35","Leaves":"#7CC08A","Petals pink":"#FFA9C6","Flower hearts":"#F8C44E","Petals yellow":"#FFDF7E","Petals lilac":"#D6BDF5","Glow shine":"#FFFFFF","Blush":"#FFA9B8"}],
	"snowglobe":["Snow globe hat",{"Velvet base":"#9B5E86","Gold rim":"#EDC062","Glass globe":"#D8F0FF","Fluff snow":"#FFFFFF","Fir tree":"#5FA877","Glow snow":"#FFFFFF","Baubles":"#F06A86"}],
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
	"sunburst":["Sunburst crown halo",{"Gold ring":"#EDC062","Glow rays":"#FFE48A","Pearl beads":"#FFF6EE"}],
	"candyring":["Candy cane halo",{"Candy white":"#FFFAF5","Candy swirl":"#F0718F","Gumdrops":"#F58CB0","Wrapper":"#FFE3EC"}],
	"butterflyring":["Butterfly circle",{"Glow ring":"#D9C4FF","Glass wings pink":"#FFBCD8","Gold veins":"#EDC062","Glass wings":"#A9C8FF"}],
	"snowring":["Icicle halo",{"Glow core":"#BFE8FF","Silver flakes":"#DDE6F2","Glass icicles":"#CDEBFF"}],
	"moonphases":["Moon phases halo",{"Gold chain":"#EDC062","Glow moon":"#FFF0B3","Glow stars":"#FFE58A","Pearl beads":"#FFF6EE"}],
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
	"turtle":["Blossom turtle shell",{"Shell":"#7DC48C","Shell rim":"#F3D9A0","Shell lines":"#4F9C6B","Shell plates":"#B3E3A5","Hearts":"#F56F95","Blossoms":"#FBC3D6","Skin":"#A9D98F","Straps":"#D9A66B"}],
	"teddypack":["Teddy bear backpack",{"Fluff teddy":"#CFA176","Muzzle":"#FFEBD3","Eyes":"#3A2B35","Satin bow":"#F4809F","Gold bell":"#EDC062","Stitches":"#8F6440","Straps":"#F7B8C9","Glow shine":"#FFFFFF","Blush":"#FFA9B8"}],
	"jetpack":["Rocket jetpack",{"Shiny tank":"#FF8FA9","Silver bands":"#DDE6F2","Glow flame":"#FFA64D","Glow flame core":"#FFF0A6","Glow stars":"#FFE58A","Fins":"#F06F8D","Hearts":"#F56F95","Straps":"#F7B8C9"}],
	"balloons":["Balloon bunch",{"Shiny pink":"#FF9DBD","Shine":"#FFFFFF","Strings":"#FFFFFF","Shiny yellow":"#FFDC72","Shiny blue":"#8FC6FA","Shiny mint":"#A5E6CB","Shiny lilac":"#CDB2F7","Satin bow":"#F4809F"}],
	"leafwings":["Forest leaf wings",{"Leaves light":"#B5E0A0","Gold veins":"#EDC062","Glow dew":"#DFFBFF","Leaves":"#7CC08A","Berries":"#E5526E"}],
	"heartwings":["Stained heart wings",{"Glass hearts":"#FF8FB0","Satin edge":"#FFF3F8","Glow hearts":"#FF9FBE","Pearl beads":"#FFF6EE"}],
	"moth":["Velvet moth wings",{"Velvet upper":"#A884B8","Eyespots":"#F6D9A8","Eyespot hearts":"#5B4470","Glow dots":"#BFF7FF","Fluff edge":"#FFF4E2","Velvet lower":"#C9A3C9"}],
	"mechanical":["Clockwork wings",{"Copper feathers":"#D98B62","Gold rods":"#EDC062","Brass feathers":"#E3B45E","Glow core":"#BFE8FF"}],
}
const NECK := {
	"heartpearls":["Pearl and heart necklace",{"Pearl beads":"#FFF6EE","Gold clasp":"#F2C661","Glass heart":"#F27F9C"}],
	"bell":["Kitty bell ribbon",{"Satin ribbon":"#E5647D","Gold bell":"#F6C95B","Bell slot":"#6B4A3A"}],
	"ruffle":["Royal ruffle collar",{"Lace":"#FFF9F4","Satin ribbon":"#7F96E0","Gold brooch":"#F2C661","Glass gem":"#7FD0F0"}],
	"scarf":["Chunky knit scarf",{"Fluff yarn":"#F0A08A","Fluff stripes":"#FFF1E0","Pompoms":"#FFF1E0"}],
	"berrychain":["Strawberry charm necklace",{"Gold chain":"#F2C661","Strawberry":"#E5485D","Seeds":"#FFE08A","Leaves":"#7DB46C"}],
	"starchoker":["Glowing star choker",{"Velvet band":"#3C4B96","Glow stars":"#FFE58A","Pearl beads":"#F4F1FF"}],
	"bowtie":["Dotted bow tie",{"Satin collar":"#FFFFFF","Satin bowtie":"#E8566D","Dots":"#FFFFFF","Gold button":"#EDC062"}],
	"lei":["Island flower lei",{"Petals pink":"#FFA9C6","Flower hearts":"#F8C44E","Leaves":"#7CC08A","Petals yellow":"#FFDF7E","Petals white":"#FFFFFF"}],
	"medal":["Best friend medal",{"Satin ribbon":"#F287A4","Satin stripe":"#FFFFFF","Gold medal":"#EDC062","Glow star":"#FFE27A","Pearl beads":"#FFF6EE"}],
	"bib":["Ducky lace bib",{"Lace":"#FFFFFF","Cotton bib":"#FFFDF6","Fluff duck":"#FFDF73","Beak":"#FFA552","Eyes":"#3A2B35","Hearts":"#F56F95","Satin ribbon":"#F287A4","Glow shine":"#FFFFFF","Blush":"#FFA9B8"}],
	"camera":["Tiny camera",{"Straps":"#F7B8C9","Camera":"#F7B3C8","Camera trim":"#FFF8EE","Silver lens":"#DDE6F2","Glass lens":"#5D7BB8","Glow flash":"#FFFBE0","Buttons":"#F2708F"}],
	"keylocket":["Winged heart key",{"Gold chain":"#EDC062","Gold key":"#EDC062","Glass gem":"#F2668B","Pearl wings":"#FFFFFF"}],
}
const FACE := {
	"heartglasses":["Heart glasses",{"Frames":"#F0668C","Glass lenses":"#FFC4D6","Pearl beads":"#FFF6EE"}],
	"roundglasses":["Little round glasses",{"Gold frames":"#E9B95A","Glass lenses":"#DDF1FF","Gold chain":"#F2C661"}],
	"starshades":["Star party glasses",{"Frames":"#FFD25E","Glass lenses":"#FFB07F","Pearl beads":"#FFFFFF"}],
	"catglasses":["Cat ear glasses",{"Frames":"#8E6FC0","Glass lenses":"#DCCBFA","Silver stars":"#F0F0FF"}],
	"monocle":["Flower monocle",{"Gold frames":"#E9B95A","Petals":"#FBC1D4","Glass lenses":"#E6F6FF","Gold chain":"#F2C661"}],
	"flowershades":["Daisy sunglasses",{"Petals":"#FFF7E0","Gold frames":"#EDC062","Glass lenses":"#FFB6CF","Pearl beads":"#FFF6EE"}],
	"sleepmask":["Sleepy eye mask",{"Satin mask":"#B9A5EA","Lace":"#FFFFFF","Lashes":"#4A3440","Satin bow":"#F4809F"}],
	"goggles":["Explorer goggles",{"Leather":"#A9714B","Brass":"#D9A94F","Glass lenses":"#9AD3E8","Glow star":"#FFE27A"}],
	"moonspecs":["Moon and star glasses",{"Gold frames":"#EDC062","Glass lenses":"#D9CFFF","Glow stars":"#FFE58A"}],
}
const CLIP := {
	"bows":["Ribbon hair bow",{"Satin bow":"#F27F9C","Lace":"#FFF6F2","Pearl beads":"#FFF9F0"}],
	"roses":["Rose cluster clip",{"Roses":"#EE7F9D","Roses light":"#FBD3DC","Leaves":"#86B878","Pearl beads":"#FFF9F0"}],
	"stars":["Shooting star clip",{"Glow stars":"#FFE070","Satin tail":"#A9B8FF","Satin tail light":"#D9C8FF"}],
	"mooncharm":["Moon and star charm",{"Gold moon":"#F6D37A","Glow stars":"#D9E3FF","Gold chain":"#F2C661"}],
	"butterflyclip":["Butterfly clip",{"Glass wings":"#A7C4FF","Gold veins":"#E9B95A","Pearl beads":"#FFF6EE"}],
	"candyclip":["Candy sweets clip",{"Candy swirl":"#F0668C","Candy white":"#FFFFFF","Wrapper":"#8FD3D0","Donut":"#E8B57A","Donut icing":"#FBC1D4","Sprinkles":"#79B8EE"}],
	"rainbowclip":["Rainbow cloud clip",{"Red arc":"#FF9DAE","Yellow arc":"#FFE08A","Green arc":"#9BDDAE","Blue arc":"#8FC0F5","Fluff clouds":"#FFFFFF","Glow stars":"#FFE58A"}],
	"bearclip":["Teddy bear clip",{"Fluff bear":"#C99B72","Muzzle":"#FFEBD3","Eyes":"#3A2B35","Satin bow":"#F4809F","Glow shine":"#FFFFFF","Blush":"#FFA9B8"}],
	"flakeclip":["Snowflake clip",{"Silver flakes":"#DDE6F2","Glow flakes":"#D6F2FF","Glass ice":"#BFE6FF","Pearl beads":"#FFF6EE"}],
	"featherclip":["Feather and daisy clip",{"Feathers":"#7FC4C9","Gold shafts":"#EDC062","Feathers light":"#BFE7DF","Petals":"#FFFFFF","Satin cords":"#C98B62","Beads":"#7ECFE0"}],
	"buttonclip":["Button bouquet clip",{"Buttons pink":"#F79BB7","Threads":"#FFFFFF","Buttons yellow":"#FFD977","Buttons blue":"#8CBDF0","Satin bow":"#F4809F"}],
	"sushiclip":["Sushi friends clip",{"Rice":"#FFFFFF","Salmon":"#FF9270","Salmon lines":"#FFE0CF","Seaweed":"#2F5B47","Eyes":"#3A2B35","Egg roll":"#FFD35E","Wasabi leaf":"#8FCB7A","Glow shine":"#FFFFFF","Blush":"#FFA9B8"}],
}
const WRIST := {
	"frills":["Frilly lace cuffs",{"Lace":"#FFF6EE","Satin ribbon":"#F2AEC2"}],
	"pearlcuffs":["Pearl bracelets",{"Pearl beads":"#FFF6EE","Pearl accents":"#F7C3D3","Gold charm":"#F2C661"}],
	"scrunchies":["Velvet scrunchies",{"Velvet":"#C97BA5","Gold charm":"#F2C661"}],
	"starbangles":["Glowing star bangles",{"Gold bangle":"#F2C661","Glow stars":"#FFE58A"}],
	"flowercuffs":["Flower cuffs",{"Vine":"#8FBF80","Blossoms":"#FFFFFF","Blossom hearts":"#F7C64E","Roses":"#EE8FA8"}],
	"watch":["Heart strap watch",{"Leather":"#A9714B","Gold case":"#EDC062","Dial":"#FFFDF5","Hands":"#5A3E4A"}],
	"bells":["Jingle bells",{"Satin cord":"#E8566D","Silver bells":"#DDE6F2","Bell slots":"#6E4A22","Gold bells":"#EDC062"}],
	"leafcuffs":["Berry vine cuffs",{"Vine":"#6FB27A","Leaves light":"#B5E0A0","Leaves":"#7CC08A","Berries":"#E5526E"}],
	"ribboncuffs":["Ballet ribbon wraps",{"Satin light":"#FFD9E5","Satin ribbon":"#F287A4","Pearl knot":"#FFF6EE"}],
	"candybands":["Candy bead bands",{"Candy pink":"#F991B5","Candy blue":"#9CCBF7","Candy yellow":"#FFE08A","Candy mint":"#A9E5CB","Candy white":"#FFFAF5","Candy swirl":"#F0718F","Wrapper":"#FFE3EC"}],
}
const SHOES := {
	"bunnyslippers":["Bunny slippers",{"Fluff bunny":"#FFFFFF","Ear pink":"#FBC1D4","Eyes":"#4A3A44","Nose":"#F0899F","Sole":"#F7DCE3"}],
	"starplatforms":["Star platform shoes",{"Satin shoe":"#8F9BEA","Platform":"#F6F2FF","Glow stars":"#FFE070","Straps":"#5E6CC9"}],
	"cloudbooties":["Cloud booties",{"Fluff clouds":"#FFFFFF","Knit boot":"#BFDDF7","Glow stars":"#FFE58A","Sole":"#E8F3FD"}],
	"maryjanes":["Bow Mary Janes",{"Satin shoe":"#D9486E","Straps":"#B8335A","Satin bow":"#FBC1D4","Pearl beads":"#FFF6EE","Sole":"#7A4A3A","Socks lace":"#FFF9F4"}],
	"berryshoes":["Strawberry shoes",{"Strawberry":"#E9566B","Seeds":"#FFE08A","Leaves":"#7DB46C","Blossoms":"#FFFFFF","Blossom hearts":"#F7C64E","Sole":"#FFF1E0"}],
	"rosebooties":["Rose lace booties",{"Velvet boot":"#A66E8E","Lace":"#FFF6EE","Roses":"#EE8FA8","Leaves":"#86B878","Satin laces":"#F2AEC2","Sole":"#6E4760"}],
	"duckslippers":["Ducky slippers",{"Fluff duck":"#FFDF73","Beak":"#FFA552","Eyes":"#3A2B35","Glow shine":"#FFFFFF","Blush":"#FFA9B8"}],
	"skates":["Roller skates",{"Satin boot":"#FFFFFF","Skate plate":"#E6E1EC","Fluff cuff":"#FFFFFF","Wheels":"#FF8FB0","Glow stars":"#FFE58A","Laces":"#FFFFFF","Hearts":"#F56F95"}],
	"frogboots":["Froggy boots",{"Shiny frog":"#8FD088","Frog belly":"#E9F7C8","Porcelain eyes":"#FFFFFF","Eyes":"#3A2B35","Blush":"#FFA9B8"}],
	"candyboots":["Peppermint boots",{"Candy white":"#FFFAF5","Candy swirl":"#F0718F","Icing":"#FFFBF5","Gumdrops mint":"#A3E3C9","Gumdrops":"#F58CB0","Wrapper":"#FFE3EC"}],
	"sandals":["Daisy sandals",{"Straw sole":"#E9CB94","Straps":"#F7B8C9","Petals":"#FFFFFF","Flower hearts":"#F8C44E","Leaves":"#7CC08A"}],
	"sneakers":["Winged sneakers",{"Canvas":"#F49AB6","Rubber":"#FFFFFF","Stripes":"#F2708F","Laces":"#FFFFFF","Glow star":"#FFE27A","Pearl wings":"#FFFFFF"}],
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
	"rainbow":["Rainbow with hearts",{"Red arc":"#FF9DAE","Orange arc":"#FFC08A","Yellow arc":"#FFE08A","Green arc":"#9BDDAE","Blue arc":"#8FC0F5","Glow hearts":"#FF9FBE"}],
	"frog":["Froggy",{"Border":"#E9F9DC","Felt":"#9AD68F","Shine":"#FFFFFF","Eyes":"#3A2B35","Blush":"#FFA9B8","Stitches":"#F2A9BD"}],
	"duck":["Bath duck",{"Border":"#D9F0FF","Felt":"#FFDD6B","Beak":"#FFA552","Eyes":"#3A2B35","Blush":"#FFA9B8","Wing":"#FFC94F","Water":"#6FBDEB","Stitches":"#F2A9BD"}],
	"kitty":["Kitty",{"Border":"#F9A9C0","Felt":"#FFFFFF","Blush":"#FFA9B8","Eyes":"#3A2B35","Glow shine":"#FFFFFF","Stitches":"#F2A9BD"}],
	"crown":["Princess crown",{"Border":"#EFC6E4","Gold crown":"#EDC062","Pearl beads":"#FFF6EE","Glass gems":"#A8D8FF","Stitches":"#F2A9BD"}],
	"bolt":["Lightning star",{"Border":"#7A78C9","Glow bolt":"#FFE066","Stitches":"#FFFFFF"}],
	"donut":["Sprinkle donut",{"Dough":"#E8B777","Icing":"#FF9DBF","Sprinkles pink":"#FFFFFF","Sprinkles blue":"#8FC0F5","Sprinkles yellow":"#FFE27A"}],
	"icecream":["Ice cream cone",{"Border":"#D6EFFA","Waffle":"#E9B26B","Waffle lines":"#B97A3E","Scoop pink":"#FFB3CB","Scoop mint":"#B2EBD0","Scoop cream":"#FFF3D1","Cherry":"#E23F5B","Stitches":"#F2A9BD"}],
	"melon":["Watermelon slice",{"Border":"#FFF6D9","Green rind":"#5DB075","Pale rind":"#E6F7CF","Flesh":"#FF7F8E","Seeds":"#4A3230","Eyes":"#3A2B35","Glow shine":"#FFFFFF","Blush":"#FFA9B8","Stitches":"#F2A9BD"}],
	"flake":["Snowflake",{"Border":"#8FB4EE","Silver flake":"#DDE6F2","Pearl beads":"#FFF6EE","Stitches":"#FFFFFF"}],
	"paw":["Paw print",{"Border":"#FFF1F4","Felt":"#F58CAB","Heart":"#FFFFFF","Stitches":"#F2A9BD"}],
	"toast":["Happy toast",{"Border":"#FFD9A8","Crust":"#C98B4F","Bread":"#FFE7BE","Eyes":"#3A2B35","Glow shine":"#FFFFFF","Blush":"#FFA9B8","Stitches":"#FFFFFF"}],
	"avocado":["Avocado",{"Skin":"#5D8F4E","Flesh":"#DDEDA0","Stone":"#9A6238","Shine":"#FFFFFF","Eyes":"#3A2B35","Glow shine":"#FFFFFF","Blush":"#FFA9B8"}],
	"sun":["Happy sun",{"Rays":"#FFB84D","Glow sun":"#FFD85E","Eyes":"#3A2B35","Glow shine":"#FFFFFF","Blush":"#FFA9B8"}],
	"clover":["Lucky clover",{"Border":"#F3FBE3","Felt":"#6FBF7C","Glow dew":"#DFFBFF","Stitches":"#F2A9BD"}],
	"unicorn":["Unicorn",{"Border":"#D9C9FA","Felt":"#FFFFFF","Gold horn":"#EDC062","Hair pink":"#FFB2D0","Hair blue":"#A9CFFF","Eyes":"#3A2B35","Glow shine":"#FFFFFF","Blush":"#FFA9B8","Stitches":"#F2A9BD"}],
	"stamp":["Flower stamp",{"Paper":"#FFFDF5","Picture":"#BFE3F7","Blossoms":"#FBC3D6","Blossom hearts":"#F5C24E","Ink":"#7A5D8C"}],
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
	"leaves":["Autumn leaves",{"Leaves red":"#E8705A","Stems":"#8A5A3C","Leaves gold":"#F2BF55","Leaves brown":"#B9774A","Glow light":"#FFD9A8"},"fall",15],
	"paws":["Paw parade",{"Glow paws":"#FFB0C8","Satin paws":"#FFE0EA","Glow light":"#FFD0DE"},"spiral",14],
	"planets":["Tiny planets",{"Planet peach":"#FFBE96","Gold ring":"#EDC062","Planet blue":"#8FC4F5","Clouds":"#FFFFFF","Glow stars":"#FFE58A","Planet lilac":"#C9AEF2","Glow light":"#C9C4FF"},"rings",10],
	"confetti":["Party confetti",{"Satin pink":"#FFB2CC","Satin yellow":"#FFE59A","Satin blue":"#A9CFFF","Satin mint":"#B2EBD0","Glow stars":"#FFE58A","Glow light":"#FFF0C9"},"fall",20],
	"clovers":["Lucky clovers",{"Leaves":"#7CC08A","Leaves light":"#B5E0A0","Glow dust":"#E9FFC9","Glow light":"#D3F5C4"},"drift",15],
	"lanterns":["Floating lanterns",{"Glow paper":"#FFC98A","Gold rims":"#EDC062","Hearts":"#F56F95","Glow light":"#FFD9A3"},"rise",9],
	"bees":["Busy bees",{"Honey":"#FFCB4D","Stripes":"#6A4A3F","Glass wings":"#A9C8FF","Petals":"#FFFFFF","Glow honey":"#FFC94F","Glow light":"#FFE9A8"},"flutter",10],
	"sparkle":["Diamond sparkles",{"Glow sparkles":"#FFF6C9","Glow pink":"#FFB3D1","Glass gems":"#A8D8FF","Glow light":"#FFE3F2"},"drift",18],
}
const EYES := {
	"stars":["Star sparkles",{"Glow stars":"#FFF4C2","Glow shine":"#FFFFFF"}],
	"hearts":["Heart sparkles",{"Glow hearts":"#FF9FBE","Glow shine":"#FFFFFF"}],
	"twinkle":["Big twinkle",{"Glow twinkle":"#FFFFFF","Glow shine":"#CFE6FF"}],
	"lashes":["Curly lashes",{"Lashes":"#4A3440","Glow shine":"#FFFFFF"}],
	"flowers":["Flower eyes",{"Glow petals":"#FFC2DA","Glow shine":"#FFFFFF"}],
	"moons":["Moon eyes",{"Glow moons":"#FFF0B3","Glow shine":"#FFFFFF"}],
	"rainbowshine":["Rainbow shine",{"Glow pink":"#FFB3D1","Glow yellow":"#FFF0A0","Glow blue":"#A9D4FF","Glow shine":"#FFFFFF"}],
	"doll":["Doll lashes",{"Lashes":"#4A3440","Glow shine":"#FFFFFF"}],
}
const CAPE := {
	"starcape":["Starry night cape",{"Velvet night":"#3E4585","Satin lining":"#9FA5EE","Glow stars":"#FFE58A","Gold trim":"#EDC062"}],
	"royal":["Royal ermine cape",{"Velvet cape":"#B23A58","Satin lining":"#FFD3DF","Fluff ermine":"#FFFFFF","Ermine spots":"#3B3342","Gold clasp":"#EDC062"}],
	"herocape":["Little hero cape",{"Satin cape":"#E8566D","Satin lining":"#FFD766","Gold clasp":"#EDC062","Emblem":"#FFF3C9"}],
	"leafcape":["Autumn leaf cape",{"Leaves":"#7CC08A","Vine":"#6FB27A","Leaves light":"#B5E0A0","Leaves gold":"#F2BF55","Berries":"#E5526E"}],
	"heartcape":["Cozy heart capelet",{"Fluff cape":"#FFF7FA","Satin lining":"#FFD3DF","Lace":"#FFFFFF","Hearts":"#F56F95","Satin ribbon":"#F287A4","Pearl beads":"#FFF6EE"}],
	"fairyveil":["Fairy veil",{"Glass veil":"#CFE4FF","Glass veil light":"#F3E1FF","Glow dew":"#DFFBFF","Blossoms":"#FBC3D6","Blossom hearts":"#F5C24E","Pearl beads":"#FFF6EE"}],
}
const WAIST := {
	"pouchbelt":["Adventure pouch belt",{"Leather":"#A9714B","Gold buckle":"#EDC062","Pouch":"#F2A7BC","Pouch flap":"#FFF3E4","Glow star":"#FFE27A"}],
	"obi":["Blossom obi sash",{"Satin sash":"#E8708C","Gold cord":"#EDC062","Satin lining":"#FFD3DF","Blossoms":"#FBC3D6"}],
	"pearlbelt":["Pearl swag belt",{"Pearl accents":"#FFC6DC","Pearl beads":"#FFF6EE","Gold shells":"#EDC062","Glass gem":"#F2668B"}],
	"flowerbelt":["Garden vine belt",{"Vine":"#6FB27A","Roses":"#F0718F","Daisies":"#FFFFFF","Daisy hearts":"#FFC94F"}],
	"peplum":["Tulle overskirt",{"Glass tulle":"#FFC4DA","Satin tulle":"#FFE3EE","Satin sash":"#E8708C","Pearl beads":"#FFF6EE"}],
	"candybelt":["Candy charm belt",{"Candy white":"#FFFAF5","Candy swirl":"#F0718F","Ribbon":"#FFFFFF","Wrapper":"#FFE3EC","Gumdrops":"#F58CB0","Lollipop":"#F991B5"}],
}
const TAIL := {
	"fox":["Fox tail",{"Fluff fox":"#F0935A","Fluff tip":"#FFF8EE","Satin bow":"#F4809F"}],
	"cat":["Tabby cat tail",{"Fluff cat":"#F6C08D","Stripes":"#D98F55","Satin bow":"#F4809F","Gold bell":"#EDC062"}],
	"dragon":["Baby dragon tail",{"Shiny scales":"#86CFA6","Shiny tip":"#FFD98A","Spikes":"#FFCB6B","Glow heart":"#FF8FB0"}],
	"mermaidtail":["Mermaid fin tail",{"Pearl scales":"#7FD4D0","Pearl accents":"#FFC6DC","Glass fins":"#8FE0E0"}],
	"comet":["Shooting star ribbons",{"Satin pink":"#FFB2CC","Satin yellow":"#FFE59A","Satin blue":"#A9CFFF","Glow stars":"#FFE58A"}],
	"squirrel":["Squirrel tail",{"Fluff squirrel":"#B97A4E","Fluff tip":"#FFF8EE","Acorn":"#B9793F","Acorn cap":"#7B4A2C"}],
	"unicorn":["Unicorn tail",{"Hair pink":"#FFB2D0","Hair lilac":"#D2B5F7","Hair blue":"#A9CFFF","Satin bow":"#F4809F","Glow stars":"#FFE58A"}],
	"bunnypuff":["Big bunny puff",{"Fluff puff":"#FFFFFF","Pearl beads":"#FFF6EE","Satin bow":"#F4809F"}],
}
const EARRING := {
	"cherries":["Cherry earrings",{"Gold hooks":"#EDC062","Stem":"#7BB36A","Cherry":"#E23F5B","Shine":"#FFFFFF","Leaves":"#7CC08A"}],
	"stardrops":["Falling star earrings",{"Gold hooks":"#EDC062","Glow stars":"#FFE58A"}],
	"pearldrops":["Pearl drops",{"Gold hooks":"#EDC062","Pearl beads":"#FFF6EE"}],
	"heartdrops":["Glass heart earrings",{"Gold hooks":"#EDC062","Glass hearts":"#FF8FB0","Glow hearts":"#FF9FBE"}],
	"lanterns":["Paper lantern earrings",{"Gold hooks":"#EDC062","Glow paper":"#FF9C7A","Lantern ribs":"#C9464F","Tassels":"#E55A6B"}],
	"candydrops":["Wrapped candy earrings",{"Gold hooks":"#EDC062","Candy white":"#FFFAF5","Candy swirl":"#F0718F","Wrapper":"#FFE3EC","Pearl beads":"#FFF6EE"}],
	"seashells":["Seashell earrings",{"Gold hooks":"#EDC062","Shells":"#FFC7B8","Pearl beads":"#FFF6EE","Starfish":"#FF9D7A"}],
}
const MOUTH := {
	"lollipop":["Swirl lollipop",{"Stick":"#FFF9F0","Candy pink":"#F991B5","Candy white":"#FFFAF5","Satin bow":"#F4809F"}],
	"pacifier":["Star pacifier",{"Shield":"#FFB9D0","Ring":"#FFFFFF","Button":"#FFFDF7","Glow star":"#FFE27A"}],
	"toast":["Jam toast",{"Crust":"#C98B4F","Bread":"#FFE7BE","Butter":"#FFE27A","Jam":"#E0455F"}],
	"bubblegum":["Bubblegum bubble",{"Glass gum":"#FF9CC4","Gum":"#FF8DBB","Shine":"#FFFFFF"}],
	"rose":["Rose in her teeth",{"Leaves":"#7CC08A","Roses":"#F0718F"}],
	"moustache":["Fancy moustache",{"Fluff moustache":"#7A4F3A"}],
	"catnose":["Kitty nose and whiskers",{"Nose":"#F2768F","Shine":"#FFFFFF","Whiskers":"#5A4350"}],
	"carrot":["Crunchy carrot",{"Carrot":"#FF9447","Carrot lines":"#E37429","Leaves":"#7CC08A"}],
	"icepop":["Rocket ice pop",{"Red ice":"#F26B7E","Cream ice":"#FFF6E6","Blue ice":"#7DB6F2","Stick":"#FFF9F0","Sprinkles":"#FFFFFF"}],
}
const GLOVES := {
	"mittens":["Snow mittens",{"Knit mittens":"#F0708A","Fluff cuff":"#FFFFFF","Silver flakes":"#DDE6F2"}],
	"catpaws":["Kitty paw mitts",{"Fluff paws":"#FFF1F4","Satin pads":"#FF9DB5","Satin bow":"#F4809F","Gold bell":"#EDC062"}],
	"lacegloves":["Rose lace gloves",{"Satin gloves":"#FFF4F8","Lace":"#FFFFFF","Pearl beads":"#FFF6EE","Roses":"#F0718F"}],
	"boxing":["Star boxing gloves",{"Shiny leather":"#EF5A72","White cuff":"#FFFFFF","Laces":"#FFFFFF","Glow star":"#FFE27A"}],
	"dinopaws":["Dino paws",{"Fluff dino":"#8FD3A5","Belly":"#FFF1D6","Claws":"#FFF6E3","Spikes":"#FFCB6B"}],
}
const LEGS := {
	"stripes":["Striped knit socks",{"Knit light":"#FFF9F4","Knit stripes":"#F0819E","Hearts":"#F56F95"}],
	"legwarmers":["Pompom leg warmers",{"Fluff bands":"#FFFFFF","Fluff knit":"#F5A8BF","Satin cord":"#E8566D","Pompoms":"#FF9FBE"}],
	"lacesocks":["Frilly lace socks",{"Cotton socks":"#FFFFFF","Lace":"#FFFFFF","Satin ribbon":"#F287A4","Pearl beads":"#FFF6EE"}],
	"starstockings":["Starry stockings",{"Satin stockings":"#5B5B9E","Glow stars":"#FFE58A","Gold trim":"#EDC062"}],
	"bunnysocks":["Bunny socks",{"Knit light":"#FFF9F4","Knit cuff":"#F6A5BD","Fluff bunny":"#FFFFFF","Blush":"#FFA9B8","Eyes":"#3A2B35","Glow shine":"#FFFFFF"}],
	"garters":["Flower garters",{"Vine":"#6FB27A","Daisies":"#FFFFFF","Daisy hearts":"#FFC94F","Roses":"#F0718F","Satin ribbon":"#F287A4"}],
}
const FRIEND := {
	"chick":["Baby chick",{"Fluff chick":"#FFE27F","Beak":"#FFA552","Eyes":"#3A2B35","Satin bow":"#F4809F","Glow shine":"#FFFFFF","Blush":"#FFA9B8"}],
	"kitty":["Cream kitten",{"Fluff kitty":"#F8E3CF","Fluff chest":"#FFFFFF","Satin ears":"#FFB3C6","Eyes":"#3A2B35","Collar":"#F0718F","Gold bell":"#EDC062","Glow shine":"#FFFFFF","Blush":"#FFA9B8"}],
	"ghost":["Friendly ghost",{"Porcelain ghost":"#FFFFFF","Eyes":"#3A2B35","Satin bow":"#F4809F","Glow heart":"#FF8FB0","Glow shine":"#FFFFFF","Blush":"#FFA9B8"}],
	"jelly":["Floating jellyfish",{"Glass jelly":"#C4B2FF","Satin frill":"#EBDDFF","Eyes":"#3A2B35","Glow spots":"#FFE3F3","Glow shine":"#FFFFFF","Blush":"#FFA9B8"}],
	"bee":["Berry bee",{"Honey":"#FFCB4D","Stripes":"#6A4A3F","Glass wings":"#A9C8FF","Eyes":"#3A2B35","Strawberry":"#F0566F","Seeds":"#4A3230","Leaves":"#7CC08A","Glow shine":"#FFFFFF","Blush":"#FFA9B8"}],
	"froggy":["Frog prince",{"Shiny frog":"#8FD088","Belly":"#FFF1D6","Porcelain eyes":"#FFFFFF","Eyes":"#3A2B35","Blush":"#FFA9B8","Gold crown":"#EDC062"}],
	"dragonet":["Baby dragon",{"Shiny dragon":"#A8DDB8","Belly":"#FFF1D6","Eyes":"#3A2B35","Horns":"#FFE7B8","Glass wings":"#A9C8FF","Glow heart":"#FF8FB0","Glow shine":"#FFFFFF","Blush":"#FFA9B8"}],
	"cloudy":["Rainbow rain cloud",{"Fluff clouds":"#FFFFFF","Eyes":"#3A2B35","Glass rain":"#8FCBFF","Red arc":"#FF9DAE","Yellow arc":"#FFE08A","Green arc":"#9BDDAE","Blue arc":"#8FC0F5","Glow shine":"#FFFFFF","Blush":"#FFA9B8"}],
	"starling":["Little shooting star",{"Glow star":"#FFE27A","Eyes":"#3A2B35","Satin pink":"#FFB2CC","Satin blue":"#A9CFFF","Glow shine":"#FFFFFF","Blush":"#FFA9B8"}],
	"hedgehog":["Apple hedgehog",{"Skin":"#F6D3AE","Spine tips":"#F5DDC0","Spines":"#9A6D54","Eyes":"#3A2B35","Apple":"#E8536B","Leaves":"#7CC08A","Glow shine":"#FFFFFF","Blush":"#FFA9B8"}],
}
const GROUND := {
	"magiccircle":["Magic circle",{"Glow lines":"#BFA8FF","Glow symbols":"#FFE3A8"}],
	"meadow":["Flower meadow",{"Grass":"#A5DB9A","Grass blades":"#6FBF74","Petals pink":"#FFA9C6","Flower hearts":"#F8C44E","Petals white":"#FFFFFF","Petals lilac":"#D6BDF5"}],
	"cloudrug":["Cloud cushion",{"Fluff blush":"#FFD7E4","Fluff clouds":"#FFFFFF","Glow stars":"#FFE58A"}],
	"lilypad":["Lotus lily pad",{"Lily pad":"#7CC98A","Lily veins":"#B8EBB0","Lotus deep":"#F587B1","Lotus":"#FFB7D3","Lotus light":"#FFE3EF","Flower hearts":"#F8C44E","Glass drops":"#BFE9FF"}],
	"heartrug":["Fluffy heart rug",{"Lace":"#FFFFFF","Fluff rug":"#FFC9D9","Satin stripe":"#FFFFFF","Fluff trim":"#FFFFFF","Hearts":"#F56F95"}],
	"pond":["Koi pond",{"Glass water":"#8FD6F2","Glow ripples":"#E3FBFF","Pebbles light":"#E3DDE6","Pebbles":"#B7AEBF","Koi":"#FFFFFF","Koi spots":"#FF7B4F"}],
	"cakestand":["Cake stand",{"Porcelain":"#FFFDFA","Gold rim":"#EDC062","Cream":"#FFF8EC","Cherry":"#E23F5B","Strawberry":"#F0566F","Seeds":"#4A3230","Leaves":"#7CC08A"}],
	"moonstage":["Crescent moon stage",{"Velvet night":"#3E4585","Glow moon":"#FFF0B3","Gold rim":"#EDC062","Glow stars":"#FFE58A"}],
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
	"tail_size":["Tail size",{"small":["Small",.75],"big":["Big",1.25],"huge":["Huge",1.5]},["shared_tail"]],
	"friend_size":["Friend size",{"small":["Small",.75],"big":["Big",1.3]},["shared_friend"]],
	"friend_side":["Friend stands",{"right":["On her right",-1.]},["shared_friend"]],
	"ground_size":["Floor piece size",{"small":["Small",.8],"big":["Big",1.25]},["shared_ground"]],
	"patch_size":["Patch size",{"small":["Small",.7],"big":["Big",1.35]},PATCHES],
	"patch_tilt":["Patch tilt",{"left":["To the left",18.],"right":["To the right",-18.]},PATCHES],
	"ear_match":["Ear colour",{"match":["Match her hood",1.]},["shared_ears"]],
	"print_size":["My print size",{"small":["Small",1.7],"big":["Big",.55]},["shared_print"]],
	"skin_print":["Skin print",{"none":["No print",0.],"small":["Small print",1.6],"big":["Big print",.6]},["shared_skin"]],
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
	"patch_chest":["Chest patch","Body",Vector3(0,.145,1),Vector3(0,0,-1),.7],
	"patch_hip_r":["Other skirt patch","Body",Vector3(-.6,-.035,.8),Vector3(.6,0,-.8),1.],
	"patch_behind":["Back of skirt patch","Body",Vector3(0,-.03,-1),Vector3(0,0,1),1.2],
	"patch_arm_l":["Left sleeve patch","Arm_L",Vector3(-.8,.12,.7),Vector3(.8,-.12,-.7),.6],
	"patch_arm_r":["Right sleeve patch","Arm_R",Vector3(.8,.12,.7),Vector3(-.8,-.12,-.7),.6],
	"patch_shoe_l":["Left shoe patch","Foot_L",Vector3(0,.72,.77),Vector3(0,-.74,-.67),.62],
	"patch_shoe_r":["Right shoe patch","Foot_R",Vector3(0,.72,.77),Vector3(0,-.74,-.67),.62],
}
const PATCHES := ["patch_forehead","patch_cheek_l","patch_cheek_r","patch_ear_l","patch_ear_r","patch_chest","patch_tummy","patch_hip","patch_hip_r","patch_behind","patch_arm_l","patch_arm_r","patch_shoe_l","patch_shoe_r"]
const LABELS := {"shared_print":"My prints","shared_aura":"Aura","shared_halo":"Halo","shared_clip":"Hair clip","shared_face":"Glasses","shared_eyes":"Eye sparkles","shared_neck":"Necklace","shared_wrist":"Bracelets","shared_cape":"Cape","shared_waist":"Belt or sash","shared_tail":"Tail","shared_earring":"Earrings","shared_mouth":"Mouth treat","shared_gloves":"Gloves","shared_legs":"Socks","shared_friend":"Little friend","shared_ring":"Paw rings","shared_ears":"Ears","shared_earcharm":"Ear charms","shared_over":"Over layer","shared_under":"Under layer","shared_skin":"Skin","shared_neck2":"Second necklace","shared_clip2":"Second hair clip","shared_ground":"Under her feet"}
# Spots that wear another spot's pieces a second time.
const LAYERS := {"shared_neck2":"shared_neck","shared_clip2":"shared_clip"}
# Which designs each spot offers, next to what it can borrow from other models.
# Made at the craft table: worn once she has made one.
const MADE := preload("res://scene/atelier_made.json")
const PRINTS := 8 # her own drawings

static func add_to(shared:Dictionary)->Dictionary:
	var own:={"shared_aura":AURA,"shared_hat":HAT,"shared_halo":HALO,"shared_clip":CLIP,"shared_face":FACE,"shared_eyes":EYES,"shared_neck":NECK,"shared_dress":DRESS,"shared_wrist":WRIST,"shared_back":BACK,"shared_shoes":SHOES,"shared_cape":CAPE,"shared_waist":WAIST,"shared_tail":TAIL,"shared_earring":EARRING,"shared_mouth":MOUTH,"shared_gloves":GLOVES,"shared_legs":LEGS,"shared_friend":FRIEND,"shared_ground":GROUND}
	var out:={}
	for spot in MADE.data:
		if own.has(spot):own[spot]=own[spot].merged(MADE.data[spot])
	for spot in own:
		out[spot]=own[spot].duplicate()
		out[spot].merge(SETS.data[spot])
		out[spot].merge(shared.get(spot,{}))
	for spot in ["shared_ears","shared_earcharm","shared_ring","shared_over","shared_under","shared_skin"]:out[spot]=SETS.data[spot]
	out.shared_ring=out.shared_ring.merged(MADE.data.shared_ring)
	out.shared_print={}
	for i in PRINTS:out.shared_print["print_%d"%(i+1)]=["My print %d"%(i+1),{"Tint":"#FFFFFF"}]
	for spot in LAYERS:out[spot]=out[LAYERS[spot]]
	var patches:=PATCH.duplicate()
	patches.merge(SETS.data.patch)
	patches.merge(MADE.data.patch_tummy)
	for spot in PLACES:out[spot]=patches
	for spot in ["hold_right","hold_left"]:
		out[spot]=shared[spot].duplicate()
		out[spot].merge(SETS.data.held)
		out[spot].merge(MADE.data.hold_right)
	out.merge(shared)
	for spot in TUNE:out[spot]=TUNE[spot][1]
	return out
