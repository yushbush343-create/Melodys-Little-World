extends "res://scripts/atelier_motifs.gd"
## Twenty-four themed sets with one matching piece for every spot. Each theme has
## its own colours, three little motifs and a cut for each spot, so a whole set
## matches and no two pieces are alike. make_atelier_shared.gd sews them and
## writes scene/atelier_sets.json, the catalog the game reads.
# id: [name, main, light, dark, accent, metal, glow, motifs, print, ears, skin, repainted motif colours]
const THEMES := {
	"berrymilk":["Strawberry milk","#F8A8BE","#FFF2F3","#D94C6A","#F0708A","#EDC062","#FFB3C6",["strawberry","milk","blossom"],"seeds",["Floppy bunny","flop",.150,.36,.35],["Strawberry milk","#F7A9BC","#FFF6F2"],{"Petals":"#FFFFFF"}],
	"sakuratea":["Sakura tea","#F7BFD0","#FFF4F2","#8E4A5E","#B9D6A0","#D9A860","#FFC9DA",["blossom","teacup","dango"],"petals",["Fox","point",.205,.26,.85],["Sakura mochi","#F4B6C8","#FFF1EC"],{}],
	"deepsea":["Deep sea","#6FC3D6","#E4FAFA","#2F5F92","#FFB6A0","#E9CF9A","#A8F5F0",["whale","shell","starfish"],"scales",["Mermaid fin","fin",.170,.27,.5],["Mermaid pearl","#79C9D8","#EAFBF7"],{}],
	"moonbunny":["Moon bunny","#8C8CD0","#F3EFFF","#3C3F7C","#F6CF6B","#EDC062","#FFF0A8",["bunny","crescent","star"],"moons",["Tall bunny","tall",.150,.38,.30],["Midnight moon","#5A5C9E","#ECE8FF"],{}],
	"honeybee":["Honey bee","#FFCF5C","#FFF8E0","#6B4636","#FFFFFF","#E9A93A","#FFE08A",["bee","honeypot","daisy"],"honeycomb",["Honey bear","round",.165,.165,.0],["Honeycomb","#FFC857","#FFF6DC"],{}],
	"mushroomforest":["Mushroom forest","#D86A5E","#FFF3E2","#5E7B4C","#A9C48A","#C99A5B","#FFE7A3",["toadstool","snail","acorn"],"spots",["Forest mouse","round",.190,.190,.0],["Toadstool","#DB5F5A","#FFF5E6"],{"Shiny cap":"#DB5F5A"}],
	"ghostparty":["Ghost party","#9C82D6","#F6F1FF","#4B3B72","#FF9A4D","#E3C16F","#D7FF9E",["ghost","pumpkin","bat"],"bats",["Bat","point",.225,.28,1.],["Spooky night","#6C579F","#F4EEFF"],{}],
	"cloudnine":["Cloud nine","#AFD4F7","#FFFFFF","#6D96D0","#FFD1E0","#F1D58E","#E8F6FF",["cloud","rainbow","hotair"],"clouds",["Cloud lamb","lamb",.130,.24,.3],["Cotton sky","#A9D0F6","#FFFFFF"],{}],
	"candyland":["Candy land","#FF9CC6","#F2FFFB","#C04C95","#8FE0D2","#F6C95B","#FFC4E4",["candy","lollipop","gummy"],"stripes",["Candy kitten","point",.210,.235,.9],["Candy swirl","#FFA3C8","#FFF6FB"],{}],
	"wintersnow":["Winter snow","#BCD7F0","#FFFFFF","#5877A8","#F0708A","#DDE6F2","#E2F4FF",["penguin","snowflake","mitten"],"snow",["Snow fox","point",.200,.26,.8],["First snow","#C3DBF1","#FFFFFF"],{}],
	"bobacafe":["Boba cafe","#D9B08C","#FFF5E8","#6B4433","#FF9FBE","#D9A860","#FFE3C2",["boba","pudding","matcha"],"pearls",["Red panda","round",.175,.205,.45],["Brown sugar","#C89468","#FFF1DE"],{}],
	"lavenderfield":["Lavender field","#BBA2EA","#F8F3FF","#6C54A6","#A8C99A","#E3C98F","#DCC8FF",["lavender","butterfly","letter"],"sprigs",["Butterfly","wing",.170,.26,.2],["Lavender","#B7A0E6","#F9F5FF"],{"Wax seal":"#8B6BC9"}],
	"goldfishfestival":["Goldfish festival","#F26F5A","#FFF6EA","#2F6E93","#8FD6F2","#EDC062","#FFC48A",["goldfish","lantern","pinwheel"],"waves",["Koi fin","fin",.160,.25,.2],["Koi patches","#FFFFFF","#FFF8F0"],{}],
	"littleplanets":["Little planets","#6A6FC4","#EEF0FF","#2A2C5E","#FFB08A","#F0D080","#BFD4FF",["planet","rocket","star"],"stars",["Star antenna","bobble",.075,.27,.0],["Galaxy","#3F4390","#E9E9FF"],{}],
	"catcafe":["Cat cafe","#F2C49B","#FFF9F0","#7A5140","#F58FA6","#D9A860","#FFE0C0",["cat","fishbone","coffee"],"paws",["Cafe cat","point",.215,.240,.85],["Calico","#FFF4E6","#FFFDF8"],{}],
	"bearbakery":["Bear bakery","#C99263","#FFF3DF","#7B4F36","#F2A7BC","#E0B062","#FFE7B8",["bear","croissant","cookie"],"gingham",["Teddy bear","round",.180,.175,.0],["Butter toast","#D7A06C","#FFF0D6"],{}],
	"frogpond":["Frog pond","#8FCB8A","#F2FFE8","#3F7D5A","#FFB7D3","#E3C96B","#D8FFB8",["frog","lotus","drop"],"lilypads",["Frog eyes","frog",.150,.15,.0],["Lily frog","#8CCB88","#F6FFE9"],{}],
	"rosepalace":["Rose palace","#E0607C","#FFF0F1","#7E2742","#F6D3DA","#EDC062","#FFB3BF",["rose","crown","key"],"damask",["Royal deer","tall",.125,.25,.6],["Rose velvet","#C9486A","#FFF0EE"],{}],
	"peachgarden":["Peach garden","#FFB99F","#FFF6EC","#C76B5C","#A9D3A0","#EBC27A","#FFD9C2",["peach","bird","blossom"],"hearts",["Peach hamster","round",.165,.165,.15],["Peach fuzz","#FFBCA3","#FFF5EA"],{}],
	"musicbox":["Music box","#F3B6CF","#FFF8F4","#7B5CA8","#A9CFF5","#E3BE6E","#FFE6F2",["bell","note","locket"],"notes",["Puppy","flop",.165,.27,.1],["Music box pink","#EDB3CC","#FFF9F6"],{}],
	"potionshop":["Potion shop","#8E6BC4","#F3ECFF","#33284F","#9BE3B0","#D8B45C","#C9FFB0",["potion","crystal","spellbook"],"sparkles",["Elf cat","point",.180,.34,1.],["Enchanted","#7A5AB0","#F1EAFF"],{}],
	"rainyday":["Rainy day","#FFD95C","#F4FBFF","#4E7FB5","#7DBDEB","#E3C96B","#BFE6FF",["umbrella","duck","drop"],"drops",["Duckling tuft","tuft",.090,.20,.4],["Rain drops","#8CBFEA","#F6FCFF"],{"Umbrella a":"#7DBDEB"}],
	"rainbowparade":["Rainbow parade","#FF9DAE","#FFFFFF","#7A6BC8","#8FD9C0","#F6C95B","#FFF0A8",["heart","balloons","kite"],"rainbow",["Pony","tall",.120,.23,.5],["Rainbow pony","#FFE3EE","#FFFFFF"],{}],
	"fruitpicnic":["Fruit picnic","#FF8A80","#FFFBEA","#4E9A5B","#FFE14D","#E8BE5C","#FFF3A0",["cherries","lemon","melon"],"checks",["Squirrel","point",.155,.25,.95],["Watermelon","#7CCB86","#FFF1EE"],{}],
	# Only in the heart shop (play/shop_data.gd).
	"carousel":["Carousel","#F58FA8","#FFF6E6","#8A5FA8","#F6C85F","#E8BD62","#FFE9A0",["pony","popcorn","hotair"],"stripes",["Carousel pony","tall",.125,.25,.6],["Carousel stripe","#FFF1E4","#FFFDF8"],{}],
	"clouddragon":["Cloud dragon","#7FD0C8","#F4FFFB","#3F7E8C","#F7A1A8","#EBC36B","#BFF6FF",["dragon","bun","lantern"],"scales",["Baby dragon","point",.170,.30,.7],["Jade dragon","#BDEBE0","#FFF8E8"],{}],
	# For makers. New rows go last: the order picks each cut.
	"sewingroom":["Sewing room","#F0879F","#FFF6E9","#5F7FB0","#8FD0C8","#E0B45C","#FFE3A8",["bobbin","button","scissors"],"stitches",["Button bear","round",.180,.175,.0],["Patchwork","#F7C9CF","#FFF9F0"],{}],
	"artstudio":["Art studio","#8FB8F2","#FFFDF6","#5B4A8A","#FF9A7B","#F3C54F","#FFD0E6",["palette","pencil","paintpot"],"splashes",["Paint fox","point",.200,.27,.9],["Paint splash","#FFF4EA","#FFFFFF"],{}],
	"gardenkeeper":["Garden keeper","#8FCB9B","#FFFBEF","#4F7A4C","#F6A5B8","#E3B04F","#DDF7B5",["wateringcan","sprout","bellflower"],"sprouts",["Garden mole","round",.140,.140,.1],["Morning dew","#BFE3C0","#FFFDF4"],{}],
	"dreamland":["Dreamland","#B9B4F0","#FFF8FF","#5A5296","#FFC2D4","#F0CE7A","#E3D8FF",["dreampillow","dreamsheep","nightcap"],"naps",["Dream lamb","lamb",.140,.26,.3],["Pillow cloud","#D5CCF7","#FFFFFF"],{}],
	"photobooth":["Photo booth","#F7A8BE","#FFF8F4","#57507E","#8ECFC4","#F2C560","#FFE9A8",["toycamera","filmroll","snapshot"],"snaps",["Flash bunny","flop",.150,.36,.35],["Flash pink","#FBD0DC","#FFFDFA"],{}],
}
const BUILD := {
	"shared_dress":["tiered dress","pinafore","petal gown","ball gown","sailor dress","bubble dress","winter coat","party dress"],
	"shared_hat":["beret","plush hat","bonnet","mini top hat","bucket hat","pompom beanie","party hat","sun hat"],
	"shared_halo":["carousel halo","twin ring halo","flower crown halo","charm mobile"],
	"shared_back":["wings","plush backpack","giant bow","balloon bunch","feather wings","picnic basket"],
	"shared_neck":["pendant","ribbon choker","charm necklace","scarf","lace collar","pearl strands"],
	"shared_face":["glasses","sparkle shades","party goggles","pearl spectacles"],
	"shared_clip":["ribbon clip","barrettes","hair bouquet","dangling hairpin","big bow"],
	"shared_wrist":["charm bracelet","bangles","ribbon cuffs","candy beads","fluffy cuffs","wrist corsage"],
	"shared_shoes":["mary janes","fluffy boots","plush slippers","ribbon slippers","platform sneakers","rain boots"],
	"shared_aura":["aura"],"shared_eyes":["eyes"],
	"shared_cape":["cape","fluffy cloak","petal capelet","fairy veil"],
	"shared_waist":["buckle belt","bow sash","charm chain","ruffle peplum","garland belt"],
	"shared_tail":["fluffy tail","charm tail","ribbon tail","puff tail","fan tail"],
	"shared_earring":["drop earrings","hoops","waterfall earrings","tassel earrings","bow earrings"],
	"shared_mouth":["ice pop","snack","pacifier","party whistle"],
	"shared_gloves":["mittens","lace gloves","paw mitts","ribbon gloves"],
	"shared_legs":["striped socks","lace socks","ribbon stockings","fluffy leg warmers","picture socks"],
	"shared_friend":["buddy"],"shared_ground":["fluffy rug","garden ring","dream stage","picnic mat","sparkle circle"],
	"shared_ring":["cocktail ring","stacked rings","bow ring","crown ring"],
	"shared_ears":["ears"],"shared_earcharm":["ear charms","ear ribbons","ear garland","ear cuffs"],
	"shared_over":["apron","vest","capelet","harness","cardigan"],
	"shared_under":["lace petticoat","tulle petticoat","bloomer frills","petal underskirt","ribbon streamers"],
	"held":["wand","balloon","plushie","lollipop","parasol"],
}
# Skin prints: ink colour, and an SVG tile of 64 by 64.
const PRINTS := {
	"seeds":["#FFFFFF",'<path d="M0 -6C4 0 4 5 0 5C-4 5 -4 0 0 -6Z" transform="translate(10 10) rotate(10) scale(0.55)"/><path d="M0 -6C4 0 4 5 0 5C-4 5 -4 0 0 -6Z" transform="translate(32 20) rotate(-15) scale(0.55)"/><path d="M0 -6C4 0 4 5 0 5C-4 5 -4 0 0 -6Z" transform="translate(54 10) rotate(20) scale(0.55)"/><path d="M0 -6C4 0 4 5 0 5C-4 5 -4 0 0 -6Z" transform="translate(18 38) rotate(-20) scale(0.55)"/><path d="M0 -6C4 0 4 5 0 5C-4 5 -4 0 0 -6Z" transform="translate(42 44) rotate(12) scale(0.55)"/><path d="M0 -6C4 0 4 5 0 5C-4 5 -4 0 0 -6Z" transform="translate(10 56) rotate(8) scale(0.55)"/><path d="M0 -6C4 0 4 5 0 5C-4 5 -4 0 0 -6Z" transform="translate(56 34) rotate(-8) scale(0.55)"/><path d="M0 -6C4 0 4 5 0 5C-4 5 -4 0 0 -6Z" transform="translate(32 57) rotate(25) scale(0.55)"/>'],
	"petals":["#FFFFFF",'<circle cx="16.0" cy="13.2" r="3.36"/><circle cx="20.57" cy="16.52" r="3.36"/><circle cx="18.82" cy="21.88" r="3.36"/><circle cx="13.18" cy="21.88" r="3.36"/><circle cx="11.43" cy="16.52" r="3.36"/><circle cx="48.0" cy="40.6" r="3.78"/><circle cx="53.14" cy="44.33" r="3.78"/><circle cx="51.17" cy="50.37" r="3.78"/><circle cx="44.83" cy="50.37" r="3.78"/><circle cx="42.86" cy="44.33" r="3.78"/><path d="M0 -6C4 0 4 5 0 5C-4 5 -4 0 0 -6Z" transform="translate(44 14) rotate(50) scale(0.6)"/><path d="M0 -6C4 0 4 5 0 5C-4 5 -4 0 0 -6Z" transform="translate(18 48) rotate(-40) scale(0.6)"/><circle cx="32" cy="32" r="1.6"/>'],
	"scales":["#C9F3F0",'<path d="M0 4a8 8 0 0 0 16 0" fill="none" stroke="#fff" stroke-width="1.8"/><path d="M16 4a8 8 0 0 0 16 0" fill="none" stroke="#fff" stroke-width="1.8"/><path d="M32 4a8 8 0 0 0 16 0" fill="none" stroke="#fff" stroke-width="1.8"/><path d="M48 4a8 8 0 0 0 16 0" fill="none" stroke="#fff" stroke-width="1.8"/><path d="M0 36a8 8 0 0 0 16 0" fill="none" stroke="#fff" stroke-width="1.8"/><path d="M16 36a8 8 0 0 0 16 0" fill="none" stroke="#fff" stroke-width="1.8"/><path d="M32 36a8 8 0 0 0 16 0" fill="none" stroke="#fff" stroke-width="1.8"/><path d="M48 36a8 8 0 0 0 16 0" fill="none" stroke="#fff" stroke-width="1.8"/><path d="M-8 20a8 8 0 0 0 16 0" fill="none" stroke="#fff" stroke-width="1.8"/><path d="M8 20a8 8 0 0 0 16 0" fill="none" stroke="#fff" stroke-width="1.8"/><path d="M24 20a8 8 0 0 0 16 0" fill="none" stroke="#fff" stroke-width="1.8"/><path d="M40 20a8 8 0 0 0 16 0" fill="none" stroke="#fff" stroke-width="1.8"/><path d="M56 20a8 8 0 0 0 16 0" fill="none" stroke="#fff" stroke-width="1.8"/><path d="M-8 52a8 8 0 0 0 16 0" fill="none" stroke="#fff" stroke-width="1.8"/><path d="M8 52a8 8 0 0 0 16 0" fill="none" stroke="#fff" stroke-width="1.8"/><path d="M24 52a8 8 0 0 0 16 0" fill="none" stroke="#fff" stroke-width="1.8"/><path d="M40 52a8 8 0 0 0 16 0" fill="none" stroke="#fff" stroke-width="1.8"/><path d="M56 52a8 8 0 0 0 16 0" fill="none" stroke="#fff" stroke-width="1.8"/>'],
	"moons":["#FFE9A0",'<path d="M20 8a11 11 0 1 0 6 18a9 9 0 0 1 -6 -18Z"/><polygon points="46.00,13.00 47.32,16.18 50.76,16.45 48.14,18.70 48.94,22.05 46.00,20.25 43.06,22.05 43.86,18.70 41.24,16.45 44.68,16.18"/><polygon points="16.00,44.00 17.06,46.54 19.80,46.76 17.71,48.56 18.35,51.24 16.00,49.80 13.65,51.24 14.29,48.56 12.20,46.76 14.94,46.54"/><path d="M50 38a8 8 0 1 0 5 13a6.500 6.500 0 0 1 -5 -13Z"/><circle cx="34" cy="34" r="1.3"/><circle cx="34" cy="58" r="1.3"/><circle cx="58" cy="30" r="1.3"/>'],
	"honeycomb":["#F29F22",'<path d="M16 0L32 10.700V32L16 42.700L0 32V10.700Z" fill="none" stroke="#fff" stroke-width="2.2"/><path d="M48 0L64 10.700V32L48 42.700L32 32V10.700Z" fill="none" stroke="#fff" stroke-width="2.2"/><path d="M16 42.700V64M48 42.700V64" fill="none" stroke="#fff" stroke-width="2.2"/>'],
	"spots":["#FFFFFF",'<circle cx="14" cy="14" r="8"/><circle cx="44" cy="20" r="6"/><circle cx="26" cy="42" r="7"/><circle cx="54" cy="50" r="8"/><circle cx="8" cy="54" r="4"/><circle cx="34" cy="8" r="2.5"/><circle cx="42" cy="38" r="3"/>'],
	"bats":["#FFB46A",'<path d="M16 14l2 -3l2 3q8 -6 14 0q-4 0 -5 5q-4 -3 -6 0q-2 3 -5 5q-3 -2 -5 -5q-2 -3 -6 0q-1 -5 -5 -5q6 -6 14 0Z"/><path d="M44 44l2 -3l2 3q8 -6 14 0q-4 0 -5 5q-4 -3 -6 0q-2 3 -5 5q-3 -2 -5 -5q-2 -3 -6 0q-1 -5 -5 -5q6 -6 14 0Z"/><polygon points="50.00,10.00 51.06,12.54 53.80,12.76 51.71,14.56 52.35,17.24 50.00,15.80 47.65,17.24 48.29,14.56 46.20,12.76 48.94,12.54"/><polygon points="14.00,44.00 15.06,46.54 17.80,46.76 15.71,48.56 16.35,51.24 14.00,49.80 11.65,51.24 12.29,48.56 10.20,46.76 12.94,46.54"/>'],
	"clouds":["#FFFFFF",'<circle cx="12.0" cy="18" r="4.5"/><circle cx="24.0" cy="18" r="4.5"/><circle cx="18" cy="15.0" r="6.300000000000001"/><rect x="12.0" y="16.5" width="12.0" height="6.0"/><circle cx="39.2" cy="48" r="5.1"/><circle cx="52.8" cy="48" r="5.1"/><circle cx="46" cy="44.6" r="7.14"/><rect x="39.2" y="46.3" width="13.6" height="6.8"/><circle cx="47.2" cy="16" r="2.0999999999999996"/><circle cx="52.8" cy="16" r="2.0999999999999996"/><circle cx="50" cy="14.6" r="2.94"/><rect x="47.2" y="15.3" width="5.6" height="2.8"/><circle cx="11.2" cy="46" r="2.0999999999999996"/><circle cx="16.8" cy="46" r="2.0999999999999996"/><circle cx="14" cy="44.6" r="2.94"/><rect x="11.2" y="45.3" width="5.6" height="2.8"/>'],
	"stripes":["#FFFFFF",'<path d="M0 0H16L0 16ZM32 0H48L0 48V32ZM64 0V16L16 64H0ZM64 32V48L48 64H32Z"/>'],
	"snow":["#FFFFFF",'<g transform="translate(16 16) scale(1.2)"><g transform="rotate(0)"><rect x="-.7" y="-9" width="1.400" height="9"/><rect x="-3" y="-7" width="6" height="1.300"/></g><g transform="rotate(60)"><rect x="-.7" y="-9" width="1.400" height="9"/><rect x="-3" y="-7" width="6" height="1.300"/></g><g transform="rotate(120)"><rect x="-.7" y="-9" width="1.400" height="9"/><rect x="-3" y="-7" width="6" height="1.300"/></g><g transform="rotate(180)"><rect x="-.7" y="-9" width="1.400" height="9"/><rect x="-3" y="-7" width="6" height="1.300"/></g><g transform="rotate(240)"><rect x="-.7" y="-9" width="1.400" height="9"/><rect x="-3" y="-7" width="6" height="1.300"/></g><g transform="rotate(300)"><rect x="-.7" y="-9" width="1.400" height="9"/><rect x="-3" y="-7" width="6" height="1.300"/></g></g><g transform="translate(48 46) scale(1.4)"><g transform="rotate(0)"><rect x="-.7" y="-9" width="1.400" height="9"/><rect x="-3" y="-7" width="6" height="1.300"/></g><g transform="rotate(60)"><rect x="-.7" y="-9" width="1.400" height="9"/><rect x="-3" y="-7" width="6" height="1.300"/></g><g transform="rotate(120)"><rect x="-.7" y="-9" width="1.400" height="9"/><rect x="-3" y="-7" width="6" height="1.300"/></g><g transform="rotate(180)"><rect x="-.7" y="-9" width="1.400" height="9"/><rect x="-3" y="-7" width="6" height="1.300"/></g><g transform="rotate(240)"><rect x="-.7" y="-9" width="1.400" height="9"/><rect x="-3" y="-7" width="6" height="1.300"/></g><g transform="rotate(300)"><rect x="-.7" y="-9" width="1.400" height="9"/><rect x="-3" y="-7" width="6" height="1.300"/></g></g><circle cx="46" cy="14" r="2"/><circle cx="16" cy="46" r="2.2"/><circle cx="32" cy="32" r="1.5"/>'],
	"pearls":["#5A372A",'<circle cx="12" cy="12" r="5"/><circle cx="28" cy="18" r="5"/><circle cx="48" cy="12" r="5"/><circle cx="56" cy="30" r="5"/><circle cx="38" cy="34" r="5"/><circle cx="16" cy="38" r="5"/><circle cx="26" cy="54" r="5"/><circle cx="48" cy="52" r="5"/><circle cx="8" cy="58" r="3"/>'],
	"sprigs":["#6FAE78",'<g transform="translate(16 18) rotate(15)"><rect x="-.6" y="-4" width="1.200" height="14"/><ellipse cx="2.2" cy="-10.0" rx="2.100" ry="1.700"/><ellipse cx="-2.2" cy="-7.4" rx="2.100" ry="1.700"/><ellipse cx="2.2" cy="-4.8" rx="2.100" ry="1.700"/><ellipse cx="-2.2" cy="-2.1999999999999993" rx="2.100" ry="1.700"/><ellipse cx="2.2" cy="0.40000000000000036" rx="2.100" ry="1.700"/><ellipse cx="-2.2" cy="3.0" rx="2.100" ry="1.700"/></g><g transform="translate(48 48) rotate(-15)"><rect x="-.6" y="-4" width="1.200" height="14"/><ellipse cx="2.2" cy="-10.0" rx="2.100" ry="1.700"/><ellipse cx="-2.2" cy="-7.4" rx="2.100" ry="1.700"/><ellipse cx="2.2" cy="-4.8" rx="2.100" ry="1.700"/><ellipse cx="-2.2" cy="-2.1999999999999993" rx="2.100" ry="1.700"/><ellipse cx="2.2" cy="0.40000000000000036" rx="2.100" ry="1.700"/><ellipse cx="-2.2" cy="3.0" rx="2.100" ry="1.700"/></g><g transform="translate(48 16) rotate(40)"><rect x="-.6" y="-4" width="1.200" height="14"/><ellipse cx="2.2" cy="-10.0" rx="2.100" ry="1.700"/><ellipse cx="-2.2" cy="-7.4" rx="2.100" ry="1.700"/><ellipse cx="2.2" cy="-4.8" rx="2.100" ry="1.700"/><ellipse cx="-2.2" cy="-2.1999999999999993" rx="2.100" ry="1.700"/><ellipse cx="2.2" cy="0.40000000000000036" rx="2.100" ry="1.700"/><ellipse cx="-2.2" cy="3.0" rx="2.100" ry="1.700"/></g><g transform="translate(16 50) rotate(-40)"><rect x="-.6" y="-4" width="1.200" height="14"/><ellipse cx="2.2" cy="-10.0" rx="2.100" ry="1.700"/><ellipse cx="-2.2" cy="-7.4" rx="2.100" ry="1.700"/><ellipse cx="2.2" cy="-4.8" rx="2.100" ry="1.700"/><ellipse cx="-2.2" cy="-2.1999999999999993" rx="2.100" ry="1.700"/><ellipse cx="2.2" cy="0.40000000000000036" rx="2.100" ry="1.700"/><ellipse cx="-2.2" cy="3.0" rx="2.100" ry="1.700"/></g>'],
	"waves":["#F2703F",'<path d="M6 8q12 -8 20 4q8 12 -4 16q-6 2 -10 8q-8 4 -10 -8q-4 -12 4 -20Z"/><path d="M42 34q14 -4 16 8q2 12 -10 16q-12 2 -14 -8q-2 -12 8 -16Z"/><circle cx="48" cy="12" r="5"/><circle cx="16" cy="54" r="4"/>'],
	"stars":["#FFE58A",'<polygon points="14.00,9.00 15.85,13.45 20.66,13.84 17.00,16.97 18.11,21.66 14.00,19.15 9.89,21.66 11.00,16.97 7.34,13.84 12.15,13.45"/><polygon points="46.00,8.00 47.06,10.54 49.80,10.76 47.71,12.56 48.35,15.24 46.00,13.80 43.65,15.24 44.29,12.56 42.20,10.76 44.94,10.54"/><polygon points="54.73,35.55 54.70,40.37 58.97,42.60 54.38,44.06 53.58,48.82 50.77,44.90 46.00,45.61 48.86,41.73 46.71,37.42 51.29,38.93"/><polygon points="22.52,41.22 24.73,43.87 28.09,43.12 26.25,46.03 28.00,49.00 24.66,48.15 22.39,50.73 22.16,47.30 19.00,45.93 22.20,44.65"/><circle cx="32" cy="28" r="1.2"/><circle cx="6" cy="36" r="1.2"/><circle cx="38" cy="56" r="1.2"/><circle cx="60" cy="24" r="1.2"/><circle cx="30" cy="6" r="1.2"/><circle cx="8" cy="58" r="1.2"/>'],
	"paws":["#F0A25F",'<ellipse cx="16" cy="19.0" rx="6.0" ry="4.800000000000001"/><circle cx="9.100000000000001" cy="13.75" r="2.25"/><circle cx="13.45" cy="10.0" r="2.25"/><circle cx="18.55" cy="10.0" r="2.25"/><circle cx="22.9" cy="13.75" r="2.25"/><ellipse cx="47" cy="50.4" rx="6.8" ry="5.44"/><circle cx="39.18" cy="44.45" r="2.55"/><circle cx="44.11" cy="40.2" r="2.55"/><circle cx="49.89" cy="40.2" r="2.55"/><circle cx="54.82" cy="44.45" r="2.55"/><ellipse cx="50" cy="15.6" rx="3.2" ry="2.5600000000000005"/><circle cx="46.32" cy="12.8" r="1.2000000000000002"/><circle cx="48.64" cy="10.8" r="1.2000000000000002"/><circle cx="51.36" cy="10.8" r="1.2000000000000002"/><circle cx="53.68" cy="12.8" r="1.2000000000000002"/><ellipse cx="14" cy="49.6" rx="3.2" ry="2.5600000000000005"/><circle cx="10.32" cy="46.8" r="1.2000000000000002"/><circle cx="12.64" cy="44.8" r="1.2000000000000002"/><circle cx="15.36" cy="44.8" r="1.2000000000000002"/><circle cx="17.68" cy="46.8" r="1.2000000000000002"/>'],
	"gingham":["#FFF3DC",'<g fill-opacity=".5"><path d="M0 0H16V64H0ZM32 0H48V64H32Z"/><path d="M0 0H64V16H0ZM0 32H64V48H0Z"/></g>'],
	"lilypads":["#4FA565",'<path d="M16 18L25.5 14.5A10 10 0 1 0 22.0 26.0Z"/><path d="M48 46L58.45 42.15A11 11 0 1 0 54.6 54.8Z"/><path d="M46 14L50.75 12.25A5 5 0 1 0 49.0 18.0Z"/><path d="M14 50L18.75 48.25A5 5 0 1 0 17.0 54.0Z"/>'],
	"damask":["#FFD9E0",'<circle cx="32.0" cy="25.4" r="4.62"/><circle cx="38.28" cy="29.96" r="4.62"/><circle cx="35.88" cy="37.34" r="4.62"/><circle cx="28.12" cy="37.34" r="4.62"/><circle cx="25.72" cy="29.96" r="4.62"/><path d="M0 5C-9 -2 -5 -8 0 -4C5 -8 9 -2 0 5Z" transform="translate(32 12) scale(1)"/><path d="M0 5C-9 -2 -5 -8 0 -4C5 -8 9 -2 0 5Z" transform="translate(32 54) scale(1)"/><path d="M0 5C-9 -2 -5 -8 0 -4C5 -8 9 -2 0 5Z" transform="translate(10 32) scale(0.8)"/><path d="M0 5C-9 -2 -5 -8 0 -4C5 -8 9 -2 0 5Z" transform="translate(54 32) scale(0.8)"/><circle cx="4.0" cy="2.2" r="1.26"/><circle cx="5.71" cy="3.44" r="1.26"/><circle cx="5.06" cy="5.46" r="1.26"/><circle cx="2.94" cy="5.46" r="1.26"/><circle cx="2.29" cy="3.44" r="1.26"/><circle cx="60.0" cy="58.2" r="1.26"/><circle cx="61.71" cy="59.44" r="1.26"/><circle cx="61.06" cy="61.46" r="1.26"/><circle cx="58.94" cy="61.46" r="1.26"/><circle cx="58.29" cy="59.44" r="1.26"/><circle cx="60.0" cy="2.2" r="1.26"/><circle cx="61.71" cy="3.44" r="1.26"/><circle cx="61.06" cy="5.46" r="1.26"/><circle cx="58.94" cy="5.46" r="1.26"/><circle cx="58.29" cy="3.44" r="1.26"/><circle cx="4.0" cy="58.2" r="1.26"/><circle cx="5.71" cy="59.44" r="1.26"/><circle cx="5.06" cy="61.46" r="1.26"/><circle cx="2.94" cy="61.46" r="1.26"/><circle cx="2.29" cy="59.44" r="1.26"/>'],
	"hearts":["#FF8C7E",'<path d="M0 5C-9 -2 -5 -8 0 -4C5 -8 9 -2 0 5Z" transform="translate(16 16) scale(1.3)"/><path d="M0 5C-9 -2 -5 -8 0 -4C5 -8 9 -2 0 5Z" transform="translate(48 48) scale(1.5)"/><path d="M0 5C-9 -2 -5 -8 0 -4C5 -8 9 -2 0 5Z" transform="translate(48 14) scale(0.7)"/><path d="M0 5C-9 -2 -5 -8 0 -4C5 -8 9 -2 0 5Z" transform="translate(16 48) scale(0.7)"/><circle cx="32" cy="32" r="1.5"/>'],
	"notes":["#8B6BC9",'<g transform="translate(16 18) scale(1.2)"><ellipse cx="-4" cy="6" rx="3.200" ry="2.400"/><ellipse cx="6" cy="4" rx="3.200" ry="2.400"/><path d="M-2 6V-8L9 -10V4H7.500V-5L-.5 -3.500V6Z"/></g><g transform="translate(46 48) scale(1.3)"><ellipse cx="-4" cy="6" rx="3.200" ry="2.400"/><ellipse cx="6" cy="4" rx="3.200" ry="2.400"/><path d="M-2 6V-8L9 -10V4H7.500V-5L-.5 -3.500V6Z"/></g><polygon points="48.00,10.00 49.06,12.54 51.80,12.76 49.71,14.56 50.35,17.24 48.00,15.80 45.65,17.24 46.29,14.56 44.20,12.76 46.94,12.54"/><polygon points="14.00,46.00 15.06,48.54 17.80,48.76 15.71,50.56 16.35,53.24 14.00,51.80 11.65,53.24 12.29,50.56 10.20,48.76 12.94,48.54"/>'],
	"sparkles":["#C9FFB0",'<polygon points="16.00,6.00 17.56,14.44 26.00,16.00 17.56,17.56 16.00,26.00 14.44,17.56 6.00,16.00 14.44,14.44"/><polygon points="48.00,35.00 49.71,44.29 59.00,46.00 49.71,47.71 48.00,57.00 46.29,47.71 37.00,46.00 46.29,44.29"/><polygon points="48.00,7.00 48.78,11.22 53.00,12.00 48.78,12.78 48.00,17.00 47.22,12.78 43.00,12.00 47.22,11.22"/><polygon points="14.00,45.00 14.78,49.22 19.00,50.00 14.78,50.78 14.00,55.00 13.22,50.78 9.00,50.00 13.22,49.22"/><circle cx="32" cy="32" r="1.6"/><circle cx="32" cy="58" r="1.3"/>'],
	"drops":["#5B9BDB",'<path d="M0 -6C4 0 4 5 0 5C-4 5 -4 0 0 -6Z" transform="translate(14 16) rotate(0) scale(1.2)"/><path d="M0 -6C4 0 4 5 0 5C-4 5 -4 0 0 -6Z" transform="translate(46 22) rotate(0) scale(1)"/><path d="M0 -6C4 0 4 5 0 5C-4 5 -4 0 0 -6Z" transform="translate(28 46) rotate(0) scale(1.1)"/><path d="M0 -6C4 0 4 5 0 5C-4 5 -4 0 0 -6Z" transform="translate(56 54) rotate(0) scale(0.8)"/><path d="M0 -6C4 0 4 5 0 5C-4 5 -4 0 0 -6Z" transform="translate(8 54) rotate(0) scale(0.6)"/>'],
	"rainbow":["#FF9DAE",'<path d="M13 22a5 5 0 0 1 10 0" fill="none" stroke="#fff" stroke-width="2.4"/><path d="M8.5 22a9.5 9.5 0 0 1 19.0 0" fill="none" stroke="#fff" stroke-width="2.4"/><path d="M4 22a14 14 0 0 1 28 0" fill="none" stroke="#fff" stroke-width="2.4"/><path d="M41 54a5 5 0 0 1 10 0" fill="none" stroke="#fff" stroke-width="2.4"/><path d="M36.5 54a9.5 9.5 0 0 1 19.0 0" fill="none" stroke="#fff" stroke-width="2.4"/><path d="M32 54a14 14 0 0 1 28 0" fill="none" stroke="#fff" stroke-width="2.4"/><path d="M0 5C-9 -2 -5 -8 0 -4C5 -8 9 -2 0 5Z" transform="translate(50 16) scale(0.8)"/><path d="M0 5C-9 -2 -5 -8 0 -4C5 -8 9 -2 0 5Z" transform="translate(12 48) scale(0.8)"/><polygon points="32.00,31.00 32.79,32.91 34.85,33.07 33.28,34.42 33.76,36.43 32.00,35.35 30.24,36.43 30.72,34.42 29.15,33.07 31.21,32.91"/>'],
	"stitches":["#E0667F",'<path d="M0 0H64M0 32H64M0 0V64M32 0V64" fill="none" stroke="#fff" stroke-width="2.2" stroke-dasharray="5 3"/><circle cx="16" cy="16" r="7" fill="none" stroke="#fff" stroke-width="2.4"/><circle cx="13.6" cy="13.6" r="1.2"/><circle cx="18.4" cy="13.6" r="1.2"/><circle cx="13.6" cy="18.4" r="1.2"/><circle cx="18.4" cy="18.4" r="1.2"/><path d="M0 5C-9 -2 -5 -8 0 -4C5 -8 9 -2 0 5Z" transform="translate(48 49) scale(1.3)"/><path d="M42 10L54 22M54 10L42 22" stroke="#fff" stroke-width="2.4"/><path d="M10 42L22 54M22 42L10 54" stroke="#fff" stroke-width="2.4"/>'],
	"splashes":["#6FA3EE",'<circle cx="16" cy="16" r="6.5"/><circle cx="24" cy="12" r="2.4"/><circle cx="9" cy="9" r="2.8"/><circle cx="11" cy="25" r="2"/><circle cx="25" cy="21" r="1.6"/><circle cx="46" cy="44" r="8"/><circle cx="57" cy="40" r="2.6"/><circle cx="38" cy="54" r="3"/><circle cx="51" cy="56" r="2.2"/><circle cx="37" cy="37" r="1.8"/><path d="M40 12q5 -6 9 0t9 0" fill="none" stroke="#fff" stroke-width="3.6" stroke-linecap="round"/><path d="M6 48q4 -6 8 0t8 0" fill="none" stroke="#fff" stroke-width="3.6" stroke-linecap="round"/><circle cx="32" cy="28" r="1.5"/>'],
	"sprouts":["#5FA86B",'<path d="M16 28V16M16 17C6 17 4 9 5 5C13 5 16 10 16 17C16 10 20 6 27 7C27 14 23 17 16 17Z" stroke="#fff" stroke-width="2"/><path d="M48 60V47M48 48C38 48 36 40 37 36C45 36 48 41 48 48C48 41 52 37 59 38C59 45 55 48 48 48Z" stroke="#fff" stroke-width="2"/><path d="M48 9C52 14 54 17 54 20A6 6 0 0 1 42 20C42 17 44 14 48 9Z"/><path d="M16 41C20 46 22 49 22 52A6 6 0 0 1 10 52C10 49 12 46 16 41Z"/><circle cx="32" cy="32" r="2"/><circle cx="2" cy="32" r="1.6"/>'],
	"snaps":["#F08CA8",'<rect x="6" y="11" width="22" height="16" rx="4" fill="#fff"/><path d="M12 11L14 7H20L22 11Z" fill="#fff"/><circle cx="17" cy="19" r="5" fill="#57507E"/><circle cx="15.4" cy="17.4" r="1.6" fill="#fff"/><g transform="rotate(12 47 46)"><rect x="38" y="35" width="18" height="22" rx="2" fill="#fff"/><rect x="40.5" y="37.500" width="13" height="12" rx="1" fill="#8ECFC4"/><path d="M47 47C43.500 44.500 43.500 41 45.500 41C46.500 41 47 42 47 42.500C47 42 47.500 41 48.500 41C50.500 41 50.500 44.500 47 47Z" fill="#F0718F"/></g><path d="M50 8L51.800 13L57 14.500L51.800 16L50 21L48.200 16L43 14.500L48.200 13Z" fill="#FFE39A"/><circle cx="14" cy="48" r="3" fill="#FFE39A"/><circle cx="23" cy="42" r="1.800" fill="#fff"/>'],
	"naps":["#8F86D8",'<path d="M6 8H18L7 20H19" fill="none" stroke="#fff" stroke-width="3.4" stroke-linecap="round" stroke-linejoin="round"/><path d="M23 20H30L23 27H30" fill="none" stroke="#fff" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/><path d="M52 6A10 10 0 1 0 58 22A8 8 0 0 1 52 6Z"/><path d="M36 52a6 6 0 0 1 2-11a8 8 0 0 1 15-1a6 6 0 0 1 3 12Z"/><path d="M14 38L16.5 43.5L22 44L18 48L19 54L14 51L9 54L10 48L6 44L11.5 43.5Z"/><circle cx="32" cy="36" r="1.8"/><circle cx="60" cy="33" r="1.6"/>'],
	"checks":["#3F9450",'<path d="M8 0q5 8 0 16t0 16t0 16t0 16" fill="none" stroke="#fff" stroke-width="5.5"/><path d="M40 0q5 8 0 16t0 16t0 16t0 16" fill="none" stroke="#fff" stroke-width="5.5"/><path d="M24 0q-4 8 0 16t0 16t0 16t0 16" fill="none" stroke="#fff" stroke-width="2"/><path d="M56 0q-4 8 0 16t0 16t0 16t0 16" fill="none" stroke="#fff" stroke-width="2"/>'],
}
# Everyday names for the motif stickers.
const STICKERS := {"strawberry":"Berry smile","milk":"Milk carton","blossom":"Cherry blossom","teacup":"Steaming teacup","dango":"Dango trio","whale":"Baby whale","shell":"Pearl shell","starfish":"Happy starfish","bunny":"Bow bunny","crescent":"Moon and star","star":"Sleepy star","bee":"Busy bee","honeypot":"Honey pot","daisy":"White daisy","toadstool":"Toadstool","snail":"Little snail","acorn":"Acorn","ghost":"Bow ghost","pumpkin":"Jolly pumpkin","bat":"Baby bat","cloud":"Smiling cloud","rainbow":"Rainbow clouds","hotair":"Hot air balloon","candy":"Twist candy","lollipop":"Swirl lollipop","gummy":"Gummy bear","penguin":"Scarf penguin","snowflake":"Silver snowflake","mitten":"Snow mitten","boba":"Boba tea","pudding":"Cherry pudding","matcha":"Tea leaves","lavender":"Lavender bunch","butterfly":"Glass butterfly","letter":"Sealed letter","goldfish":"Goldfish","lantern":"Paper lantern","pinwheel":"Pinwheel","planet":"Ringed planet","rocket":"Rocket","cat":"Tabby cat","fishbone":"Fishbone","coffee":"Cat latte","bear":"Toasty bear","croissant":"Croissant","cookie":"Choco cookie","frog":"Frog smile","lotus":"Lotus","drop":"Raindrop","rose":"Red rose","crown":"Royal crown","key":"Heart key","peach":"Peach","bird":"Blue bird","note":"Music notes","bell":"Bow bell","locket":"Heart locket","potion":"Magic potion","crystal":"Crystals","spellbook":"Spell book","umbrella":"Umbrella","duck":"Rubber duck","heart":"Happy heart","kite":"Rainbow kite","balloons":"Balloon trio","lemon":"Lemon slice","melon":"Melon slice","cherries":"Cherries","jamtoast":"Jam toast","bobbin":"Thread spool","button":"Happy button","scissors":"Bow scissors","palette":"Paint palette","pencil":"Star pencil","paintpot":"Paint jar","wateringcan":"Watering can","sprout":"Happy sprout","bellflower":"Bellflower","dreampillow":"Flying pillow","dreamsheep":"Counting sheep","nightcap":"Nightcap","toycamera":"Toy camera","filmroll":"Film roll","snapshot":"Snapshots"}
const M := "Satin main"
const L := "Satin light"
const D := "Velvet dark"
const S := "Satin accent"
const F := "Fluff trim"
const G := "Gold trim"
const P := "Pearl beads"
const T := "Glass tulle"
const W := "Lace"
const U := "Glow gem"
var a_:=""
var b_:=""
var c_:=""
var style:=0
var index:=0

static func palette(id:String)->Dictionary:
	var t:Array=THEMES[id]
	var out:=PAINT.duplicate()
	out.merge({M:t[1],L:t[2],D:t[3],S:t[4],F:t[2],G:t[5],P:"#FFF9F2",T:t[1],W:"#FFFDFB",U:t[6],"Fluff main":t[1],"Fluff ear":t[1],"Satin inner ear":t[2],"Glow light":t[6],"Shiny lenses":t[3],"Glass lenses":t[6],"Shiny boots":t[1],"Eyelashes":"#3A2B35","Glow iris":t[6],"Border":"#FFFFFF","Felt":t[1]},true)
	out.merge(t[11],true)
	return out

static func cut_of(spot:String,id:String)->int:return (THEMES.keys().find(id)*(3 if BUILD[spot].size()%3 else 1)+BUILD.keys().find(spot))%BUILD[spot].size()
static func title(spot:String,id:String)->String:
	if spot=="shared_ears":return THEMES[id][9][0]+" ears"
	return THEMES[id][0]+" "+BUILD[spot][cut_of(spot,id)]

func sew_set(spot:String,id:String)->Node3D:
	var out:=start(palette(id))
	if spot=="shared_face" and id=="photobooth":
		# Pearl spectacles, not sunglasses: two modeled lens surfaces compound
		# their tint. Keep both of Melody's eyes readable in a portrait.
		var glass:StandardMaterial3D=cloth["Glass lenses"]
		glass.albedo_color.a=.12
	index=THEMES.keys().find(id)
	a_=THEMES[id][7][0];b_=THEMES[id][7][1];c_=THEMES[id][7][2]
	style=cut_of(spot,id)
	call("set_"+spot.trim_prefix("shared_"),THEMES[id])
	finish()
	if spot=="shared_ears":
		# Ear stickers look for a mesh by this name.
		for mesh:MeshInstance3D in out.find_children("*","MeshInstance3D",true,false):
			if mesh.mesh.surface_get_material(0).resource_name=="Fluff ear":mesh.name="Padded_ear_set"
	return out

func sew_sticker(id:String,colors:Dictionary)->Node3D:
	var out:=start(colors)
	on("Patch")
	var shape:String=["scallop","circle","cloud","heart","flower","square","star"][STICKERS.keys().find(id)%7]
	var big:=.128 if shape in ["heart","star","flower"] else .116
	pad("Border",shape,X(Vector3.ZERO),Vector2(big,big),.007,60)
	cord("Border",outline(shape,120).map(func(p):return Vector3(p.x,p.y,0)*big*.95+Vector3(0,0,.0025)),.0026,true,7)
	pad("Felt",shape,X(Vector3(0,0,.002)),Vector2(big,big)*.88,.0075,60)
	stitches("Border",outline(shape,120).map(func(p):return Vector3(p.x,p.y,0)*big*.76+Vector3(0,0,.0075)),22,.0015)
	motif(id,X(Vector3(0,-.002,.013)),.070 if shape in ["heart","star"] else .078,.42)
	for g in _geo.values():
		for i in g[0].size():g[0][i].z+=.003-(g[0][i].x*g[0][i].x+g[0][i].y*g[0][i].y)/.5
	finish()
	return out

# --- clothes ---------------------------------------------------------------
func front(y:float,off:=.020,a:=0.)->Transform3D:return lie(around(body(y)+off,a,y),Vector3(sin(a),.12,cos(a)))
func spread(n:int,s:Array,t:float,size:float,id:String,lift:=.012,from:=0.)->void:
	for i in n:
		var g:=TAU*(i+from)/n
		motif(id,lie(hem(s,g,t)+out_(s,g,t)*lift,out_(s,g,t),1.,9.*sin(i*2.1)),size)
static func out_(s:Array,a:float,t:float)->Vector3:return out(s,a,t)
func puffsleeves(cuff:=W,band_:=G)->void:sleeves(M if style%2 else L,cuff,band_)

func set_dress(_t:Array)->void:
	on("Body")
	match style:
		0:
			bodice(M)
			for i in 3:
				var s:=[.055-.045*i,-.012-.046*i,WAIST+.006+.021*i,.220+.020*i,15,.050,.7]
				skirt([M,L,M][i],s);lace(W,s,34,.022);cord(G,hemline(s,.86).map(func(p):return p*Vector3(1.012,1,1.012)),.0028,true,6)
				spread([7,8,9][i],s,.52,.034,c_ if i%2 else b_,.010,.5*(i%2))
			frill(W,func(a):return around(body(.176)+.012,a,.178),15,.026,.020)
			motif(a_,front(.118,.030),.076);bow(S,X(Vector3(0,.056,-.150),Vector3(0,180,0)),.22);puffsleeves()
		1:
			bodice(L);var s:=[.052,-.098,WAIST+.006,.252,14,.045,.75]
			skirt(M,s);lace(W,s,38,.020);cord(L,hemline(s,.82),.0045,true,6);cord(L,hemline(s,.74),.0025,true,6)
			var panel:=range(11).map(func(i):return PackedVector3Array(range(17).map(func(j):
				var g=lerpf(-.62,.62,j/16.)
				return hem(s,g,i/12.)*Vector3(1.03,1,1.03)+Vector3(0,0,.010))))
			sheet(L,panel,false);frill(W,func(a):return hem(s,.62*sin(a),.83)*Vector3(1.03,1,1.03)+Vector3(0,0,.012),12,.018,.010)
			for q in [-.30,.30]:motif(b_ if q<0. else c_,lie(hem(s,q,.42)*Vector3(1.05,1,1.05)+Vector3(0,.0,.022),out(s,q,.4),1.,-q*40.),.062)
			for q in [-1.,1.]:cord(M,smooth([around(body(.05)+.016,q*.42,.055),around(body(.12)+.018,q*.42,.12),around(body(.18)+.020,q*.60,.182)]),.011,false,8,.6)
			motif(a_,front(.120,.028),.070);cord(S,hemline(s,.02),.009,true,8,.6);bow(S,X(Vector3(0,.055,-.155),Vector3(0,180,0)),.26);puffsleeves()
		2:
			bodice(M);skirt(L,[.05,-.080,WAIST+.004,.212,12,.03,.8])
			for row in 4:petals([M,L,S,M][row],[17,16,15,14][row],[.232,.216,.202,.190][row],[-.030,-.002,.026,.052][row],.086,.084,.34,.5*(row%2),.26,.25)
			for i in 9:motif(c_,lie(around(.206,TAU*i/9.,.050),Vector3(sin(TAU*i/9.),.3,cos(TAU*i/9.))),.040)
			for i in 14:leaf("Leaves",lie(around(body(.17)+.008,TAU*i/14.,.172),Vector3(sin(TAU*i/14.),.6,cos(TAU*i/14.)),1.,180.),.050)
			for i in 18:ball(U,around(.240+.008*sin(i*2.),TAU*fmod(i*.618,1.),-.07+.10*fmod(i*.37,1.)),Vector3.ONE*.009,6)
			motif(a_,front(.118,.028),.074);puffsleeves(L)
		3:
			bodice(D);var s:=[.054,-.100,WAIST+.010,.262,12,.045,.7];var o:=[.056,-.070,WAIST+.018,.286,16,.06,.6]
			skirt(M,s);skirt(T,o);lace(W,s,38,.020)
			for i in 8:
				var g:=TAU*i/8.
				cord(G,range(13).map(func(k):return hem(o,g+TAU/8.*k/12.,.30+.30*sin(PI*k/12.))*Vector3(1.02,1,1.02)),.0035,false,6)
				motif(b_ if i%2 else c_,lie(hem(o,g,.30)*Vector3(1.04,1,1.04),out(o,g,.3)),.046)
			beads(P,hemline(o,1.),60,.008,U,6)
			for k in 3:beads(P,range(40).map(func(i):return around(body(.13)+.015,-.8+1.6*i/39.,.160-.024*k-.016*sin(PI*i/39.))),20,.007)
			motif(a_,front(.112,.034),.074);cord(G,hemline(s,.0),.008,true,8);bow(S,X(Vector3(0,.060,-.158),Vector3(0,180,0)),.28);puffsleeves(T,G)
		4:
			bodice(L);var s:=[.052,-.092,WAIST+.006,.248,18,.055,.75]
			skirt(M,s,L,36);for t in [.80,.88]:cord(D,hemline(s,t).map(func(p):return p*Vector3(1.008,1,1.008)),.0030,true,6)
			sheet(D,range(8).map(func(i):return PackedVector3Array(range(41).map(func(j):
				var g=TAU*j/40.
				return around(body(.182)+.012+.042*i/7.,g,.186-.050*i/7.-(.026*maxf(0.,cos(g*2.))*i/7.)))))) 
			for off in [.80,.92]:cord(L,range(60).map(func(j):return around(body(.182)+.012+.044*off,TAU*j/60.,.189-.050*off-.026*maxf(0.,cos(TAU*j/30.))*off)),.0024,true,6)
			bow(S,X(Vector3(0,.122,.176),Vector3(-8,0,0)),.150);motif(a_,X(Vector3(0,.122,.200),Vector3(-6,0,0)),.056)
			spread(8,s,.48,.044,b_,.014,.5);cord(D,hemline(s,.02),.008,true,8);sleeves(L,"",D)
		5:
			bodice(M)
			sheet(M,range(17).map(func(i):
				var u=PI*(.10+.82*i/16.)
				return PackedVector3Array(range(112).map(func(j):
					var a=TAU*j/112.
					return around((.126+.122*sin(u))*(1.-.045*pow(absf(cos(a*7.)),5.)),a,-.020+.090*cos(u))))))
			for i in 22:
				var g:=TAU*fmod(i*.618,1.);var u:=PI*(.34+.42*fmod(i*.37,1.))
				motif(c_ if i%3 else b_,lie(around(.126+.122*sin(u)+.008,g,-.020+.090*cos(u)),Vector3(sin(g),cos(u)*.8,cos(g)),1.,i*47.),.030+.012*float(i%3==0))
			fluff(F,range(40).map(func(i):return around(.172,TAU*i/40.,-.100)),.030)
			frill(L,func(a):return around(body(.178)+.012,a,.182),13,.034,.028)
			motif(a_,front(.116,.030),.078);cord(S,range(60).map(func(i):return around(.190,TAU*i/60.,.056)),.010,true,8,.6);bow(S,X(Vector3(0,.056,-.170),Vector3(0,180,0)),.24);sleeves(M,W,S,.080,.096)
		6:
			bodice(D,.018);var s:=[.055,-.100,WAIST+.012,.256,10,.032,.8]
			skirt(D,s);fluff(F,hemline(s,1.,52),.034);fluff(F,range(34).map(func(i):return around(body(.165)+.030,TAU*i/34.,.170)),.040)
			for i in 10:
				var g:=TAU*(i+.5)/10.
				motif(b_ if i%2 else c_,lie(hem(s,g,.55)+out(s,g,.55)*.012,out(s,g,.55)),.052)
				cord(G,smooth([hem(s,g-.24,.84),hem(s,g-.12,.74),hem(s,g,.84),hem(s,g+.12,.74),hem(s,g+.24,.84)]).map(func(p):return p*Vector3(1.012,1,1.012)),.0026,false,5)
			for i in 3:
				ball(G,around(body(.06+.030*i)+.030,.16,.06+.030*i),Vector3(.020,.020,.012),9);cord(G,[around(body(.06+.030*i)+.026,-.10,.06+.030*i),around(body(.06+.030*i)+.030,.16,.06+.030*i)],.0030,false,6)
			motif(a_,front(.140,.052),.070);cord(S,hemline(s,.02),.010,true,8,.6);sleeves(D,"",F)
		7:
			bodice(S);var s:=[.054,-.060,WAIST+.008,.268,20,.075,.55];var u:=[.040,-.096,WAIST+.010,.236,16,.05,.75]
			skirt(L,u);skirt(T,s);skirt(M,[.056,-.030,WAIST+.012,.244,20,.07,.55]);lace(W,u,34,.018)
			for i in 40:
				var g:=TAU*fmod(i*.618,1.);var t:=.2+.75*fmod(i*.37,1.)
				if i%3:ball(U if i%2 else P,hem(s,g,t)+out(s,g,t)*.006,Vector3.ONE*.009,6)
				else:motif(c_,lie(hem(s,g,t)+out(s,g,t)*.010,out(s,g,t),1.,i*30.),.030)
			for i in 9:motif(a_ if i%3==0 else b_,lie(around(.196,TAU*i/9.,.054),Vector3(sin(TAU*i/9.),.2,cos(TAU*i/9.))),.046)
			for q in [-1.,1.]:bow(M,lie(around(body(.17)+.018,q*.62,.172),Vector3(q*.6,.5,1)),.070)
			motif(a_,front(.118,.028),.064);puffsleeves(T)

# Worn over any dress; the actor widens it to fit.
func set_over(_t:Array)->void:
	on("Body")
	var s:=[.056,-.082,.206,.262,14,.030,.8]
	var tie:=func()->void:
		cord(S,range(60).map(func(i):return around(.208,TAU*i/60.,.052)),.009,true,8,.6);bow(S,X(Vector3(0,.052,-.168),Vector3(0,180,0)),.25)
	match style:
		0:
			sheet(L,range(13).map(func(i):return PackedVector3Array(range(25).map(func(j):return hem(s,lerpf(-.95,.95,j/24.),i/12.*(1.-.10*pow(absf(j/12.-1.),4.)))))),false)
			var rim:=range(41).map(func(j):
				var u=j/20.-1.
				return hem(s,u*.95,1.-.10*pow(absf(u),4.)))
			for i in range(0,41,2):put(lie(rim[i],Vector3(sin((i/20.-1.)*.95),.1,cos((i/20.-1.)*.95))),func():pad(W,"circle",X(Vector3(0,-.004,0)),Vector2(.026,.026),.004,14))
			cord(M,rim.map(func(p):return p*Vector3(.995,1,.995)+Vector3(0,.012,.002)),.0035,false,6)
			sheet(L,range(7).map(func(i):return PackedVector3Array(range(11).map(func(j):return around(body(.06+.016*i)+.030,lerpf(-.46,.46,j/10.)*(1.-.03*i),.060+.0165*i)))),false)
			for q in [-1.,1.]:cord(W,smooth([around(body(.06)+.032,q*.46,.062),around(body(.15)+.032,q*.40,.158),around(body(.18)+.040,q*.75,.186)]),.008,false,7)
			motif(a_,front(.118,.044),.076)
			for q in [-.42,.42]:put(lie(hem(s,q,.45)+out(s,q,.45)*.005,out(s,q,.45)),func():pad(M,"square",X(Vector3.ZERO),Vector2(.066,.056),.006,30);cord(W,[Vector3(-.030,.026,.005),Vector3(.030,.026,.005)],.004,false,6);motif(b_ if q<0. else c_,X(Vector3(0,.018,.010),Vector3(0,0,-q*30.)),.044))
			tie.call()
		1:
			sheet(D,range(11).map(func(i):
				var y=lerpf(.180,.040,i/10.)
				return PackedVector3Array(range(49).map(func(j):return around(body(y)+.032,lerpf(.34+.10*i/10.,TAU-.34-.10*i/10.,j/48.),y)))),false)
			for q in [-1.,1.]:
				cord(G,range(12).map(func(i):return around(body(lerpf(.180,.040,i/11.))+.034,q*(.34+.10*i/11.),lerpf(.180,.040,i/11.))),.0040,false,7)
				motif(b_ if q<0. else c_,front(.112,.040,q*.66),.046)
				for k in 2:ball(G,around(body(.07+.05*k)+.037,q*.44,.07+.05*k),Vector3(.013,.013,.008),7)
			for k in 2:cord(G,smooth([around(body(.07+.05*k)+.037,-.44,.07+.05*k),around(body(.07+.05*k)+.040,0.,.055+.05*k),around(body(.07+.05*k)+.037,.44,.07+.05*k)]),.0028,false,6)
			motif(a_,X(around(body(.10)+.042,0.,.094)),.052);cord(G,range(60).map(func(i):return around(body(.04)+.034,TAU*i/60.,.040)),.0045,true,7)
		2:
			for k in 3:
				var s2:=[.186-.034*k,.136-.034*k,.150+.026*k,.192+.022*k,16,.040,.8]
				skirt([D,M,D][k],s2);lace(W,s2,30,.018);beads(P,hemline(s2,.86).map(func(p):return p*Vector3(1.012,1,1.012)),46,.007)
			for i in 9:motif(b_ if i%2 else c_,lie(around(.236,TAU*(i+.5)/9.,.092),Vector3(sin(TAU*(i+.5)/9.),.3,cos(TAU*(i+.5)/9.))),.044)
			bow(S,X(Vector3(0,.172,.150),Vector3(-16,0,0)),.150);motif(a_,X(Vector3(0,.174,.176),Vector3(-14,0,0)),.056)
		3:
			for q in [-1.,1.]:
				cord(D,smooth([around(.206,q*.42,.054),around(body(.12)+.034,q*.40,.12),around(body(.18)+.036,q*.72,.184),around(body(.18)+.034,q*2.3,.184),around(body(.12)+.034,q*2.7,.12),around(.206,q*2.7,.054)]),.009,false,8,.55)
				for k in 3:ball(U,around(body(.08+.032*k)+.044,q*.41,.08+.032*k),Vector3(.012,.012,.008),7)
				put(front(.052,.050,q*1.15),func():cord(G,[Vector3(0,0,0),Vector3(0,-.036,.004)],.0022,false,5);motif(b_ if q<0. else c_,X(Vector3(0,-.062,.006)),.052))
			cord(D,range(60).map(func(i):return around(.208,TAU*i/60.,.052)),.011,true,8,.55);cord(D,range(16).map(func(i):return around(body(.13)+.036,-.42+.84*i/15.,.132)),.007,false,7,.6)
			motif(a_,X(around(body(.12)+.050,0.,.130)),.064);pad(G,"heart",X(around(.216,0.,.052)),Vector2(.044,.042),.010,30)
			bow(S,X(Vector3(0,.115,-.150),Vector3(0,180,0)),.20)
		4:
			sheet("Fluff main",range(13).map(func(i):
				var y=lerpf(.186,.026,i/12.)
				return PackedVector3Array(range(81).map(func(j):return around(body(y)+.036+.0035*cos(j*PI*.5),lerpf(.30,TAU-.30,j/80.),y)))),false)
			# Cables knitted down it, and a ribbed hem.
			for i in 9:
				var a:=lerpf(.62,TAU-.62,i/8.)
				for q in [-1.,1.]:cord(L if i%2 else "Fluff main",range(19).map(func(k):return around(body(lerpf(.180,.044,k/18.))+.041+.003*cos(k*PI/3.)*q,a+q*.040*sin(k*PI/3.),lerpf(.180,.044,k/18.))),.0062,false,6)
			cord(L,range(60).map(func(i):return around(body(.03)+.038,lerpf(.30,TAU-.30,i/59.),.030)),.0095,false,8)
			for q in [-1.,1.]:
				fluff(F,range(12).map(func(i):return around(body(lerpf(.186,.030,i/11.))+.042,q*.27,lerpf(.186,.030,i/11.))),.022)
				put(front(.066,.054,q*.72),func():pad(L,"heart",X(Vector3.ZERO),Vector2(.050,.047),.008,30);motif(c_,X(Vector3(0,.002,.014)),.032)
				)
			for k in 3:motif(b_,X(around(body(.06+.04*k)+.048,.30,.064+.04*k)),.026)
			motif(a_,front(.140,.052,-.62),.052);bow(S,X(Vector3(0,.176,.156),Vector3(-14,0,0)),.10)

# Peeks out below any hem.
func set_under(_t:Array)->void:
	on("Body")
	match style:
		0:
			for k in 3:
				var s:=[-.030-.018*k,-.098-.013*k,.206-.004*k,.262-.012*k,18,.055,.8]
				skirt([L,M,L][k],s);lace(W,s,42,.017);
				if k==0:beads(P,hemline(s,.90),50,.006)
			var h:=[-.030,-.098,.206,.262,18,.055,.8]
			for i in 9:put(lie(hem(h,TAU*i/9.,.88)+out(h,TAU*i/9.,.88)*.006,out(h,TAU*i/9.,.88)),func():bow(S,X(Vector3.ZERO),.040);motif(c_,X(Vector3(0,.0,.012)),.024))
		1:
			for k in 4:skirt([T,M,T,L][k],[-.020-.010*k,-.106-.008*k,.200,.278-.016*k,20-2*k,.075,.65])
			var s:=[-.020,-.106,.200,.278,20,.075,.65]
			for i in 30:
				var g:=TAU*fmod(i*.618,1.);var t:=.45+.5*fmod(i*.37,1.)
				if i%3:star(U,lie(hem(s,g,t)+out(s,g,t)*.004,out(s,g,t),1.,i*40.),.016)
				else:motif(c_,lie(hem(s,g,t)+out(s,g,t)*.008,out(s,g,t)),.026)
		2:
			for k in 5:frill([W,M,W,S,W][k],func(a):return around(.198-.012*k,a,-.052-.017*k),20-k,.032,.026)
			for i in 12:motif(b_ if i%2 else c_,lie(around(.232,TAU*i/12.,-.080),Vector3(sin(TAU*i/12.),-.1,cos(TAU*i/12.))),.030)
			cord(S,range(60).map(func(i):return around(.202,TAU*i/60.,-.050)),.006,true,7)
		3:
			skirt(L,[-.02,-.100,.196,.232,14,.05,.8])
			for row in 3:petals([L,S,M][row],20-row,.232-.010*row,-.056+.014*row,.064,.066-.004*row,.22,.5*(row%2),.24,.4)
			for i in 20:ball(U,around(.250,TAU*i/20.,-.122+.012*(i%2)),Vector3.ONE*.010,6)
			for i in 10:motif(c_,lie(around(.236,TAU*i/10.,-.040),Vector3(sin(TAU*i/10.),.3,cos(TAU*i/10.))),.030)
		4:
			skirt(T,[-.02,-.105,.200,.262,16,.06,.7])
			for i in 20:
				var g:=TAU*i/20.
				ribbon([M,S,L,D][i%4],range(12).map(func(k):return around(.226+.040*k/11.+.006*sin(k*.9+i),g+.03*sin(k*.8+i*2.),-.040-.0078*k)),.020,Vector3(sin(g),0,cos(g)))
				if i%2==0:motif([a_,b_,c_][i/2%3],lie(around(.272,g,-.128),Vector3(sin(g),.0,cos(g))),.030)

func set_cape(_t:Array)->void:
	on("Body")
	var low:float=[-.180,-.185,-.040,-.190][style]
	var wide:float=[.300,.310,.250,.330][style]
	var n:int=[13,11,12,16][style]
	var tie:=func(part:String)->void:cord(part,range(60).map(func(i):return around(.142,TAU*i/60.,.178)),.010,true,8)
	var place:=func(u:float,t:float)->Transform3D:return lie(fold(u,t,low,wide,n)+Vector3(0,0,-.010),Vector3(u*.5,.25,-1.))
	match style:
		0:
			cloak(M,L,low,wide,n,func(u):return .020*absf(cos(u*PI*4.)))
			var e:=edge_of(low,wide,n,81,func(u):return .020*absf(cos(u*PI*4.)))
			cord(G,e,.0055,false,7);beads(P,e.map(func(p):return p+Vector3(0,.018,-.008)),36,.008)
			for i in 15:motif(c_ if i%2 else b_,place.call(1.7*fmod(i*.7549,1.)-.85,.34+.56*fmod(i*.5698,1.)),.040)
			motif(a_,place.call(0.,.40),.130);tie.call(G)
		1:
			cloak(D,M,low,wide,n);fluff(F,edge_of(low,wide,n,46),.040)
			for q in [-1.,1.]:fluff(F,range(16).map(func(i):return fold(q,i/15.,low,wide,n)),.026)
			fluff(F,range(30).map(func(i):return around(.150,TAU*i/30.,.182)),.036)
			for i in 9:motif([c_,b_,a_][i%3],place.call([-.6,0.,.6][i%3],[.34,.56,.78][i/3]),.062)
			for i in 26:ball(U,place.call(1.8*fmod(i*.7549,1.)-.9,.2+.75*fmod(i*.5698,1.)).origin,Vector3.ONE*.009,6)
		2:
			cloak(L,M,low,wide,n)
			for row in 4:
				for i in 9+row:
					var u:=2.*(i+.5)/(9+row)-1.
					var x:Transform3D=place.call(u*.96,.92-.22*row)
					petal([M,S,L,M][row],x*X(Vector3.ZERO,Vector3(0,0,180)),.070,.074,.16,.2)
			for i in 9:motif(c_ if i%2 else b_,place.call(i/4.-1.,.16),.034)
			tie.call(S);motif(a_,place.call(0.,.52),.085)
		3:
			cloak(T,T,low,wide,n);cloak(T,T,-.080,.260,12)
			for i in 40:star(U,place.call(1.8*fmod(i*.7549,1.)-.9,.1+.85*fmod(i*.5698,1.)),.014+.012*fmod(i*.71,1.))
			for i in 9:motif([a_,b_,c_][i%3],lie(edge_of(low,wide,n,9)[i]+Vector3(0,.012,-.010),Vector3(0,.1,-1.)),.050)
			beads(P,edge_of(low,wide,n,90),44,.008);tie.call(P)
	bow(S,X(Vector3(0,.166,.146),Vector3(-12,0,0)),.105);motif(b_,X(Vector3(0,.167,.164),Vector3(-12,0,0)),.038)

func set_waist(_t:Array)->void:
	on("Body")
	var line:=func(off:float,y:float,n:int)->Array:return range(n).map(func(i):return around(.200+off,TAU*i/n,.052+y))
	var face_:=func(a:float,y:=0.,off:=.010)->Transform3D:return lie(around(.200+off,a,.052+y),Vector3(sin(a),0,cos(a)))
	match style:
		0:
			cord(D,line.call(.003,0.,64),.014,true,8,.5)
			for i in 15:ball(U if i%2 else G,face_.call(TAU*(i+.5)/15.,0.,.013).origin,Vector3.ONE*.011,7)
			pad(G,"scallop",face_.call(0.),Vector2(.080,.080),.010,64);beads(P,outline("circle",60).map(func(p):return face_.call(0.)*Vector3(p.x*.070,p.y*.070,.007)),18,.007);motif(a_,face_.call(0.,0.,.028),.056)
			for q in [-1.,1.]:put(face_.call(q*1.0,-.030,.020),func():pad(M,"heart",X(Vector3.ZERO),Vector2(.080,.076),.026,40,true);motif(b_ if q<0. else c_,X(Vector3(0,.002,.032)),.040))
		1:
			for k in 3:cord([L,M,S][k],line.call(.004,.012-.012*k,64),.009,true,8,.6)
			bow(M,X(Vector3(0,.052,-.170),Vector3(0,180,0)),.36,"",1.2);bow(S,X(Vector3(0,.052,-.186),Vector3(0,180,0)),.24,"",.0);motif(a_,X(Vector3(0,.054,-.215),Vector3(0,180,0)),.070)
			for q in [-.32,0.,.32]:motif(b_ if q==0. else c_,face_.call(q,0.,.016),.044)
		2:
			for k in 2:
				for i in 9:
					var g:=TAU*i/9.
					beads(G if k else P,range(24).map(func(j):return around(.206+.004*k,g+TAU/9.*j/23.,.052-(.016+.018*k)*sin(PI*j/23.))),14,.0065)
			for i in 9:put(face_.call(TAU*i/9.,-.004,.012),func():cord(G,[Vector3.ZERO,Vector3(0,-.014,0)],.0018,false,5);motif([a_,b_,c_][i%3],X(Vector3(0,-.034,.003)),.042))
			cord(G,line.call(.002,0.,64),.0055,true,7)
		3:
			for k in 2:
				var s:=[.056-.004*k,-.004-.022*k,.204,.252+.010*k,18,.075,.6]
				skirt([S,T][k],s);lace(W,s,34,.015)
			cord(M,line.call(.006,0.,64),.012,true,8,.6);bow(S,X(Vector3(0,.052,-.172),Vector3(0,180,0)),.24)
			for i in 7:motif([a_,b_,c_,b_,c_,b_,c_][i],face_.call(TAU*i/7.,0.,.018),.044 if i else .058)
		4:
			cord("Stem",range(120).map(func(i):return around(.206,TAU*i/120.,.052+.006*sin(i*.42))),.0050,true,6)
			for i in 26:leaf("Leaves",face_.call(TAU*i/26.,0.,.006)*X(Vector3.ZERO,Vector3(20,0,55.+70.*(i%2)+180.*(i%2))),.034)
			for i in 14:motif([a_,c_,b_,c_][i%4],face_.call(TAU*i/14.,.004*sin(i*2.),.016),.046 if i%4==0 else .034)
			for i in 3:ribbon(S,range(10).map(func(k):return around(.214+.03*k/9.,1.15+.07*(i-1)+.02*sin(k*.9+i),.046-.010*k)),.012,Vector3(.9,0,.4))

# --- head ------------------------------------------------------------------
func set_hat(_t:Array)->void:
	on("Head")
	at=X(Vector3(-.045,.222,.120),Vector3(24,0,7))
	var round:=func(r:float,y:float,n:=48)->Array:return ring(r,n).map(func(p):return p+Vector3(0,y,0))
	match style:
		0:
			turn(D,[Vector2(.075,.0),Vector2(.100,.006),Vector2(.150,.030),Vector2(.158,.056),Vector2(.110,.082),Vector2(.0,.088)],48,9,.02)
			cord(G,round.call(.092,.006),.006,true,7);cord(D,smooth([Vector3(0,.086,0),Vector3(.004,.100,0),Vector3(.014,.108,0)]),.006,false,6)
			for i in 9:motif(c_,lie(Vector3(sin(TAU*i/9.)*.118,.076,cos(TAU*i/9.)*.118),Vector3(sin(TAU*i/9.)*.5,1,cos(TAU*i/9.)*.5)),.030)
			motif(a_,X(Vector3(.060,.074,.118),Vector3(-20,20,-8)),.090);bow(S,X(Vector3(.060,.036,.140),Vector3(-10,18,0)),.090)
		1:
			motif(a_,X(Vector3(0,.092,0),Vector3(-20,0,0)),.215)
			fluff(F,round.call(.088,.004,22),.030)
			for q in [-1.,1.]:motif(b_ if q<0. else c_,X(Vector3(q*.108,.028,.050),Vector3(-16,q*20.,-q*10.)),.062)
			bow(S,X(Vector3(0,.006,.108),Vector3(-18,0,0)),.110)
		2:
			at=Transform3D.IDENTITY
			var edge:=band(D,.05,.020,.006,.7)
			for k in 2:
				var line:=smooth(edge,2);var rows:=[]
				for j in 5:rows.append(PackedVector3Array(range(line.size()).map(func(i):return line[i]*(1.+(.045+.030*j)*(1.-.25*k))+Vector3(0,0,.012*j+.010*k)+line[i].normalized()*.007*j*.25*cos(i*1.6))))
				sheet([W,M][k],rows,false)
			for i in 7:motif([c_,b_,c_,a_,c_,b_,c_][i],lie(edge[3+3*i]*1.06+Vector3(0,.004,.052),edge[3+3*i].normalized()*.4+Vector3(0,0,1)),[.040,.050,.044,.075,.044,.050,.040][i])
			for q in [0,24]:bow(S,X(edge[q]+Vector3(0,-.01,.02),Vector3(0,signf(q-12.)*30.,0)),.12)
		3:
			turn(D,[Vector2(.0,.150),Vector2(.066,.150),Vector2(.072,.146),Vector2(.062,.080),Vector2(.066,.012),Vector2(.074,.006),Vector2(.128,.008),Vector2(.132,.014)],44)
			cord(G,round.call(.131,.012,60),.004,true,6);cord(S,round.call(.066,.030),.013,true,8,1.3);beads(P,round.call(.080,.040,90),24,.008)
			motif(a_,X(Vector3(0,.052,.090),Vector3(-8,0,0)),.080);motif(b_,X(Vector3(-.050,.166,.010),Vector3(-10,0,12)),.062);motif(c_,X(Vector3(.040,.162,.014),Vector3(-10,0,-12)),.048)
			for i in 3:feather(L if i%2 else M,G,X(Vector3(-.066,.040,-.010),Vector3(-10,0,22.+16.*i)),.110)
		4:
			turn(M,[Vector2(.0,.090),Vector2(.070,.088),Vector2(.094,.074),Vector2(.100,.020),Vector2(.112,.004),Vector2(.158,-.018)],48,8,.015)
			for r in [.122,.134,.146]:stitches(L,round.call(r,-.001-.42*(r-.115),160),44,.0022)
			cord(S,round.call(.104,.020),.008,true,8)
			for i in 7:motif([a_,c_,b_][i%3],lie(Vector3(sin(TAU*i/7.)*.106,.050,cos(TAU*i/7.)*.106),Vector3(sin(TAU*i/7.),.15,cos(TAU*i/7.))),.054)
			motif(c_,X(Vector3(0,.104,0),Vector3(-30,0,0)),.040)
		5:
			for k in 7:
				var u:=PI*.5*k/6.6
				cord("Fluff main" if k%2 else F,round.call(.112*cos(u)+.004,.018+.100*sin(u),44),.0125,true,7)
			fluff(F,round.call(.114,.004,26),.036);puff("Fluff main",Vector3(0,.150,0),Vector3(.085,.080,.080),12)
			motif(a_,X(Vector3(0,.050,.124),Vector3(-16,0,0)),.092)
			for q in [-1.,1.]:cord(S,smooth([Vector3(q*.112,.0,.02),Vector3(q*.135,-.05,.04),Vector3(q*.130,-.10,.05)]),.0045,false,6);motif(b_ if q<0. else c_,X(Vector3(q*.130,-.122,.056),Vector3(-20,0,0)),.050)
		6:
			for i in 8:sheet([M,L,S,L][i%4],range(9).map(func(k):return PackedVector3Array(range(5).map(func(j):
				var t=k/8.
				var a=TAU*(i+j/4.)/8.+t*1.4
				return Vector3(sin(a)*.082*(1.-t),.205*t,cos(a)*.082*(1.-t))))),false)
			frill(W,func(a):return Vector3(sin(a)*.084,.008,cos(a)*.084),13,.024,.030)
			for i in 12:ball(U if i%2 else G,Vector3(sin(i*2.4)*.084*(1.-i/14.),.205*i/14.+.006,cos(i*2.4)*.084*(1.-i/14.)),Vector3.ONE*.012,7)
			motif(a_,X(Vector3(0,.222,0),Vector3(-22,0,0)),.092);motif(b_,X(Vector3(0,.052,.080),Vector3(-22,0,0)),.056)
			for q in [-1.,1.]:motif(c_,X(Vector3(q*.090,.004,.030),Vector3(-20,q*40.,0)),.044)
		7:
			turn(L,[Vector2(.0,.082),Vector2(.060,.078),Vector2(.084,.052),Vector2(.088,.010),Vector2(.110,.004),Vector2(.190,-.012),Vector2(.196,-.014)],60,9,.05)
			for r in [.112,.130,.148,.166]:cord(M,range(80).map(func(i):return Vector3(sin(TAU*i/80.)*r,.0045-.21*(r-.110),cos(TAU*i/80.)*r)*(1.+.028*cos(9.*TAU*i/80.)*(r-.1)*10.*.4)),.0016,true,5)
			cord(S,round.call(.088,.016),.012,true,8,1.2)
			for i in 9:motif([a_,c_,b_,c_,b_,c_,b_,c_,b_][i],lie(Vector3(sin(TAU*i/9.)*.108,.026,cos(TAU*i/9.)*.108),Vector3(sin(TAU*i/9.),.7,cos(TAU*i/9.))),.078 if i==0 else .044)
			bow(S,X(Vector3(0,.018,-.100),Vector3(0,180,0)),.18,"",1.6)

func set_halo(_t:Array)->void:
	# Behind her ears, so none of them cut through it.
	on("Head","spin",Vector3(0,.44,-.31))
	var n:=8
	match style:
		0:
			cord(G,ring(.250,64),.0065,true,8);cord(G,ring(.250,64).map(func(p):return p*.9+Vector3(0,.06,0)),.0035,true,6)
			for i in n:
				var g:=TAU*i/n
				cord(G,[Vector3(sin(g)*.225,.06,cos(g)*.225),Vector3(sin(g)*.250,-.012,cos(g)*.250)],.0022,false,5);motif([a_,b_,c_,b_][i%4],X(Vector3(sin(g),0,cos(g))*.250+Vector3(0,-.030,0),Vector3(0,rad_to_deg(g),0)),.072)
				ball(U,Vector3(sin(g)*.225,.068,cos(g)*.225),Vector3.ONE*.014,7)
		1:
			for q in [[.260,9.],[.205,-13.]]:
				put(X(Vector3.ZERO,Vector3(q[1],0,q[1]*.6)),func():
					cord(U if q[1]>0. else G,ring(q[0],64),.0060,true,8);beads(P,ring(q[0],160),32,.011,U,4)
					for i in 6:motif([a_,b_,c_][i%3],X(Vector3(sin(TAU*i/6.),0,cos(TAU*i/6.))*q[0],Vector3(0,60.*i,0)),.060 if q[1]>0. else .044))
		2:
			cord("Stem",range(96).map(func(i):return Vector3(sin(TAU*i/96.)*.235,.010*sin(i*.55),cos(TAU*i/96.)*.235)),.0075,true,7)
			for i in 30:leaf("Leaves",X(Vector3(sin(TAU*i/30.)*.238,.006*sin(i*2.),cos(TAU*i/30.)*.238),Vector3(0,12.*i,0))*X(Vector3.ZERO,Vector3(60.-90.*(i%2),0,50.*sin(i*1.7))),.052)
			for i in 14:motif([a_,c_,b_,c_][i%4],X(Vector3(sin(TAU*i/14.)*.246,.010,cos(TAU*i/14.)*.246),Vector3(-15,360.*i/14.,0)),.066 if i%2==0 else .044)
			for i in 10:ball(U,Vector3(sin(TAU*(i+.5)/10.)*.262,.026,cos(TAU*(i+.5)/10.)*.262),Vector3.ONE*.012,6)
		3:
			puff(F,Vector3(0,.02,0),Vector3(.20,.10,.13),11);cord(G,ring(.215,56),.0045,true,7)
			for i in 4:cord(G,[Vector3(0,.03,0),Vector3(sin(TAU*i/4.),0,cos(TAU*i/4.))*.215],.0025,false,5)
			for i in n:
				var g:=TAU*i/n
				cord(P,[Vector3(sin(g),0,cos(g))*.215,Vector3(sin(g)*.215,-.022-.018*(i%2),cos(g)*.215)],.0016,false,4);motif([a_,c_,b_,c_][i%4],X(Vector3(sin(g)*.215,-.050-.018*(i%2),cos(g)*.215),Vector3(0,rad_to_deg(g),0)),.062)

func set_neck(_t:Array)->void:
	on("Body")
	var line:=func(r:float,y:float,dip:float,n:int)->Array:return range(n).map(func(i):return around(r,TAU*i/n,y-dip*pow(maxf(0.,cos(TAU*i/n)),3.)))
	match style:
		0:
			cord(G,line.call(.169,.160,.036,90),.0032,true,6);beads(P,line.call(.170,.160,.036,240),22,.009,U,4);motif(a_,X(Vector3(0,.090,.186),Vector3(-6,0,0)),.078)
			for q in [-1.,1.]:motif(c_,X(around(.176,q*.34,.128),Vector3(-4,q*18.,0)),.036)
		1:
			var l:Array=line.call(.166,.166,.010,72)
			cord(D,l,.015,true,10,.5);frill(W,func(a):return around(.168,a,.160-.010*pow(maxf(0.,cos(a)),3.)),16,.020,.014);beads(U,l.map(func(p):return p*Vector3(1.045,1,1.045)),20,.008)
			bow(S,X(Vector3(0,.146,.170),Vector3(-8,0,0)),.150);motif(a_,X(Vector3(0,.128,.196),Vector3(-6,0,0)),.066)
		2:
			var l:Array=line.call(.172,.158,.044,220)
			beads(M,l,38,.013,G,4)
			for i in 7:
				var g:=(i-3)*.27
				var p:=around(.176,g,.158-.044*pow(cos(g),3.))
				cord(G,[p,p+Vector3(0,-.012,.004)],.0016,false,5);motif([c_,b_,c_,a_,c_,b_,c_][i],X(p+Vector3(0,-.034-.006*float(i==3),.008),Vector3(-6,rad_to_deg(g)*.6,0)),.062 if i==3 else .040)
		3:
			for k in 2:cord("Fluff main",line.call(.166+.006*k,.170-.018*k,.014,72),.021,true,10,.8)
			for i in 8:put(X(Vector3(.070+.010*sin(i*.9),.128-.021*i,.186+.003*i),Vector3(-4,0,4)),func():ball("Fluff main" if i%2 else F,Vector3.ZERO,Vector3(.068,.026,.026),9))
			for i in 5:cord(F,[Vector3(.046+.012*i,-.034,.206),Vector3(.044+.013*i,-.060,.208)],.0050,false,5)
			motif(a_,X(Vector3(-.030,.146,.200),Vector3(-6,-8,0)),.080);motif(b_,X(Vector3(.076,.040,.216),Vector3(-4,6,0)),.050)
		4:
			for k in 2:frill([W,M][k],func(a):return around(.140+.022*k,a,.186-.010*k),17-2*k,.034,.036)
			beads(P,range(90).map(func(i):return around(.146,TAU*i/90.,.190)),42,.008);pad(G,"scallop",X(Vector3(0,.150,.180),Vector3(-14,0,0)),Vector2(.080,.076),.010,64);motif(a_,X(Vector3(0,.150,.200),Vector3(-12,0,0)),.056)
			for q in [-1.,1.]:ribbon(S,smooth([Vector3(q*.016,.124,.186),Vector3(q*.028,.092,.194),Vector3(q*.022,.060,.198)]),.018);motif(c_,X(Vector3(q*.022,.050,.204)),.032)
		5:
			for k in 3:beads([P,L,P][k],line.call(.166+.006*k,.164-.014*k,.020+.020*k,240),[44,40,34][k],[.012,.010,.014][k],U,6)
			motif(b_,X(Vector3(0,.076,.190),Vector3(-4,0,0)),.060);motif(a_,X(around(.186,-.60,.140),Vector3(-6,-30,0)),.064);motif(c_,X(around(.186,-.86,.128),Vector3(-6,-44,0)),.040)

func set_face(_t:Array)->void:
	on("Head")
	var z:=.262
	var eye:=.155
	var shape:String=["heart","flower","scallop","circle","star","cloud","square"][index%7]
	var size:=.168 if shape!="star" else .196
	for s in [-1.,1.]:
		var l:=outline(shape,72).map(func(p):return Vector3(s*eye+p.x*size,p.y*size-.080,z))
		cord(["Shiny lenses",G,S,D][style],l,[.0085,.0055,.0110,.0050][style],true,10);pad("Glass lenses",shape,X(Vector3(s*eye,-.080,z-.002)),Vector2(size,size)*.97,.006,48)
		cord(["Shiny lenses",G,S,D][style],smooth([Vector3(s*(eye+size*.48),-.070,z),Vector3(s*.300,-.060,.200),Vector3(s*.345,-.050,.080)]),.0055,false,8)
		var corner:=X(Vector3(s*(eye+size*.40),-.080+size*.42,z+.014),Vector3(-6,s*14.,-s*10.))
		match style:
			0:motif(a_ if s>0. else b_,corner,.062);beads(P,l.map(func(p):return p+Vector3(0,0,.008)),20,.007)
			1:
				motif(c_,corner,.046);motif(b_,X(Vector3(s*(eye+size*.52),-.080+size*.14,z+.010)),.030)
				for i in 9:star(U,X(Vector3(s*eye+sin(i*2.4)*size*.30,-.080+cos(i*2.4)*size*.30,z+.006),Vector3(0,0,i*40.)),.012)
			2:
				for i in 6:motif([a_,c_,b_,c_,b_,c_][i],X(Vector3(s*eye+sin(TAU*i/6.)*size*.53,-.080+cos(TAU*i/6.)*size*.53,z+.012)),.036 if i else .058)
			3:
				motif(a_,corner,.050);beads(G,smooth([Vector3(s*.300,-.066,.200),Vector3(s*.322,-.150,.190),Vector3(s*.300,-.205,.120)],14),18,.007,P,5);motif(c_,X(Vector3(s*.322,-.170,.196),Vector3(0,s*30.,0)),.036)
	cord(["Shiny lenses",G,S,D][style],smooth([Vector3(-eye+size*.47,-.072,z),Vector3(0,-.058,z+.010),Vector3(eye-size*.47,-.072,z)]),.0065,false,8)
	if style==2:motif(a_,X(Vector3(0,-.054,z+.020)),.042)

func set_clip(_t:Array)->void:
	on("Head")
	var d:=Vector3(-.72,.62,.62)
	at=lie(hood(d,.012),d+Vector3(.12,0,.25))
	match style:
		0:
			bow(M,X(Vector3(0,-.006,.004)),.190,"",.9);bow(L,X(Vector3(0,-.004,.022)),.120,"",0.);motif(a_,X(Vector3(0,0,.046)),.082)
			for q in [-1.,1.]:motif(c_,X(Vector3(q*.044,-.098,.026)),.034)
		1:
			for k in 3:put(X(Vector3(.010*k-.01,.044-.044*k,.006),Vector3(0,0,-14.+5.*k)),func():
				pad([M,L,S][k],"square",X(Vector3.ZERO),Vector2(.130,.026),.010,40);cord(G,outline("square",60).map(func(p):return Vector3(p.x*.130,p.y*.026,.002)),.0022,true,6);motif([a_,b_,c_][k],X(Vector3(-.046+.040*k,.002,.020)),.056))
		2:
			for i in 7:leaf("Leaves",X(Vector3(0,0,.002),Vector3(0,0,51.*i))*X(Vector3(0,.030,0),Vector3(14,0,0)),.066)
			motif(a_,X(Vector3(-.006,.006,.030)),.094);motif(b_,X(Vector3(.066,-.026,.022),Vector3(0,14,-12)),.064);motif(c_,X(Vector3(-.062,-.040,.018),Vector3(0,-12,10)),.054);motif(c_,X(Vector3(.030,.070,.016)),.044)
			for i in 6:ball(P,Vector3(sin(i*1.05+.4)*.078,cos(i*1.05+.4)*.070,.014),Vector3.ONE*.011,7)
			for i in 3:ribbon(S,range(10).map(func(k):return Vector3(-.03+.03*i+.006*sin(k*.9+i),-.050-.010*k,.012+.003*sin(k*.7))),.012)
		3:
			cord(G,[Vector3(-.110,.030,.012),Vector3(.110,-.010,.012)],.0055,false,8);motif(a_,X(Vector3(-.052,.026,.034)),.088);motif(b_,X(Vector3(.020,.016,.026)),.050)
			for i in 4:
				var q:=Vector3(-.080+.052*i,.014-.010*i,.014)
				var long:=.044+.022*(i%2)
				beads(P if i%2 else G,range(12).map(func(k):return q+Vector3(0,-long*k/11.,.006)),6,.0070);motif([c_,b_,c_,b_][i],X(q+Vector3(0,-long-.018,.010)),.036)
		4:
			for k in 2:bow([D,S][k],X(Vector3(0,0,.004+.016*k),Vector3(0,0,-8)),.260-.070*k,"",1.1-1.1*k)
			pad(G,"flower",X(Vector3(0,0,.040)),Vector2(.080,.080),.012,50);motif(b_,X(Vector3(0,0,.060)),.060)
			for q in [-1.,1.]:motif(a_ if q>0. else c_,X(Vector3(q*.082,.012,.044),Vector3(0,q*14.,-q*8.)),.048);
			for i in 8:ball(P,Vector3(sin(TAU*i/8.)*.040,cos(TAU*i/8.)*.040,.050),Vector3.ONE*.008,6)

# How wide an ear is along its length.
static func ear_width(kind:String,u:float)->float:
	if kind=="point":return pow(maxf(0.,1.-pow(u,1.7)),.9)*(.82+.30*sin(minf(1.,u*2.6)*PI*.5))*.93+.02
	var middle:float={"round":.52,"flop":.58,"lamb":.52,"tall":.48}[kind]
	var q:=(u-middle)/(1.-middle if u>middle else middle*1.35)
	return sqrt(maxf(.0004,1.-q*q))
func set_ears(t:Array)->void:
	var kind:String=t[9][1]
	var w:float=t[9][2]
	var h:float=t[9][3]
	var sharp:float=t[9][4]
	for s in [-1.,1.]:
		on("Ear_L" if s<0. else "Ear_R")
		var lean:float={"point":16.,"round":24.,"flop":30.,"lamb":74.,"tall":9.,"fin":34.,"wing":36.,"bobble":16.,"frog":4.,"tuft":10.}[kind]
		at=X(Vector3(s*(.022 if kind=="lamb" else -.012),{"point":-.012,"tall":-.010,"round":.016,"flop":-.030,"lamb":-.030,"frog":.030}.get(kind,-.010),.030),Vector3(0,0,-s*lean))
		var line:=[]
		for i in 15:
			var u:=i/14.
			line.append(Vector3(0,h*u,-.018*sin(u*PI)))
			if kind=="flop":
				# Up, over and down beside her face.
				var a:=minf(PI*.94,u*3.5)
				line[i]=Vector3(s*.085*(1.-cos(a)),.110*sin(a)-maxf(0.,u-.84)*h*1.2-.0,.030*u+.030*sin(a))
				line[i]=Vector3(line[i].x,line[i].y-maxf(0.,u-.55)*h*.75,line[i].z)
		var tube:=func(part:String,width:float,thick:float,front_:float,from:float,to:float)->void:
			var rows:=[]
			for i in 29:
				var u:=lerpf(from,to,sin(PI*.5*i/28.))
				var f:=ear_width(kind,u)
				# The lining closes at both ends.
				if part!="Fluff ear":f*=sqrt(maxf(.0004,1.-pow(2.*inverse_lerp(from,to,u)-1.,4.)))
				var q:=u*14.
				var p:Vector3=line[int(minf(13.,q))].lerp(line[mini(14,int(minf(13.,q))+1)],q-int(minf(13.,q)))
				var dir:Vector3=(line[mini(14,int(q)+1)]-line[maxi(0,int(q)-1)]).normalized()
				var side:=dir.cross(Vector3.BACK).normalized()
				var fore:=side.cross(dir).normalized()
				rows.append(PackedVector3Array(range(22).map(func(j):return p+side*cos(TAU*j/22.)*width*.5*f+fore*(front_*sqrt(f)+sin(TAU*j/22.)*thick*.5*sqrt(f)))))
			sheet(part,rows)
		match kind:
			"point","round","flop","lamb","tall":
				tube.call("Fluff ear",w,.052,0.,0.,1.);tube.call("Satin inner ear",w*.60,.016,.024,.12,.86)
				if sharp>=.8:
					for k in 3:petal(F,X(Vector3((k-1)*.022,.046,.030),Vector3(8,0,-(k-1)*18.)),.030,.085,.10,.6)
				if kind=="lamb":fluff("Fluff ear",[Vector3(0,-.01,0),Vector3(0,.030,0)],.075)
				motif(c_,X(line[5]+Vector3(s*w*.34,.0,.040),Vector3(0,s*8.,s*lean)),.060)
				if index%2==0:bow(S,X(line[4]+Vector3(-s*w*.20,.0,.044),Vector3(0,0,s*lean)),.105)
				else:motif(b_,X(line[4]+Vector3(-s*w*.30,.0,.044),Vector3(0,0,s*lean)),.058)
			"fin":
				for i in 5:
					petal("Fluff ear" if i%2==0 else T,X(Vector3(0,0,-.004*(i%2)),Vector3(0,0,-s*(i-1.5)*25.)),w*.62,h*(1.-.11*absf(i-1.5)),.10,.5);cord(G,[Vector3.ZERO,Vector3(sin(deg_to_rad(s*(i-1.5)*25.)),cos(deg_to_rad(s*(i-1.5)*25.)),.10)*h*.86*(1.-.11*absf(i-1.5))],[.005,.004,.0015],false,6)
				ball("Fluff ear",Vector3(0,.012,0),Vector3(.090,.080,.060),10);beads(P,range(10).map(func(i):return Vector3(sin(-1.+i*.24)*.054,cos(-1.+i*.24)*.054,.034)),8,.012);motif(c_,X(Vector3(0,.010,.042),Vector3(0,0,s*lean)),.060)
			"wing":
				petal("Fluff ear",X(Vector3.ZERO,Vector3(8,0,-s*8.)),w*1.15,h,.12,.1);petal("Fluff ear",X(Vector3(0,.0,-.004),Vector3(4,0,-s*72.)),w*.85,h*.68,.12,.1)
				petal("Satin inner ear",X(Vector3(0,.012,.012),Vector3(8,0,-s*8.)),w*.76,h*.78,.14,.1);petal("Satin inner ear",X(Vector3(0,.004,.008),Vector3(4,0,-s*72.)),w*.55,h*.50,.14,.1)
				for v in [-34.,-20.,-8.,4.,18.]:cord(G,[Vector3(0,0,.014),Vector3(sin(deg_to_rad(-v)*s)*.6,cos(deg_to_rad(v))*.55,.10)*h,Vector3(sin(deg_to_rad(-v)*s)*.95,cos(deg_to_rad(v))*.88,.19)*h],[.0040,.0028,.0012],false,5)
				for i in 5:ball(U,Vector3(s*(-.05+.03*i),h*(.90-.06*absf(i-2.)),.034),Vector3.ONE*.012,6)
				ball("Fluff ear",Vector3(0,.004,0),Vector3(.070,.070,.050),9);motif(c_,X(Vector3(0,.004,.040),Vector3(0,0,s*lean)),.058)
			"bobble":
				ball("Fluff ear",Vector3(0,.010,0),Vector3(.120,.085,.075),12);cord(G,smooth([Vector3(0,.03,0),Vector3(-s*.012,h*.5,.01),Vector3(s*.012,h*.86,.02)]),[.010,.007,.006],false,8);motif(a_ if s<0. else c_,X(Vector3(s*.014,h,.024),Vector3(0,0,s*lean)),.115);cord(U,ring(.030,24).map(func(p):return p+Vector3(0,h*.50,.01)),.004,true,6);cord(U,ring(.022,24).map(func(p):return p+Vector3(0,h*.66,.012)),.0035,true,6)
			"frog":
				ball("Fluff ear",Vector3(0,.060,0),Vector3(w,w,w*.86),16);ball("Satin inner ear",Vector3(0,.064,.034),Vector3(w*.76,w*.76,w*.56),14);ball("Eyes",Vector3(-s*.004,.064,.066),Vector3(.066,.074,.030),12);ball("Glow shine",Vector3(-.014,.080,.080),Vector3(.022,.024,.010),7);ball("Glow shine",Vector3(.012,.050,.081),Vector3(.011,.011,.006),6);motif(b_,X(Vector3(s*.050,.120,.030),Vector3(-20,0,-s*20.)),.066)
			"tuft":
				ball("Fluff ear",Vector3(0,.020,0),Vector3(.120,.095,.080),12)
				for k in 5:petal("Fluff ear" if k%2==0 else F,X(Vector3(0,.030,.004*k),Vector3(6.*k-10.,0,-s*(k-2)*22.)),w,h*(1.-.12*absf(k-2.)),.24,.5)
				motif(c_,X(Vector3(0,.010,.050),Vector3(0,0,s*lean)),.064)

# Laid on whichever ears she has; the actor finds the cloth.
func set_earcharm(_t:Array)->void:
	for s in [-1.,1.]:
		on("Ear_L" if s<0. else "Ear_R")
		match style:
			0:
				motif(a_,X(Vector3(0,.012,.016)),.062);motif(c_,X(Vector3(s*.026,-.030,.012)),.036);motif(b_,X(Vector3(-s*.022,-.044,.010)),.030)
			1:
				bow(S,X(Vector3(0,0,.006)),.120,"",1.3);motif(b_ if s<0. else a_,X(Vector3(0,.0,.026)),.050);for q in [-1.,1.]:motif(c_,X(Vector3(q*.028,-.074,.016)),.022)
			2:
				for i in 5:motif([c_,a_,c_,b_,c_][i],X(Vector3(s*.020*sin(i*1.4),.052-.027*i,.012)),[.028,.040,.030,.040,.028][i])
				cord("Stem",smooth(range(5).map(func(i):return Vector3(s*.020*sin(i*1.4),.052-.027*i,.003))),.0026,false,6);for i in 6:leaf("Leaves",X(Vector3(s*.018*sin(i*1.2),.046-.022*i,.004),Vector3(10,0,70.-140.*(i%2))),.024)
			3:
				for k in 3:cord([G,U,G][k],ring(.030-.004*k,28).map(func(p):return Vector3(p.x,.034-.026*k+p.z*.20,absf(p.z)*.5+.004)),.0038,true,7)
				cord(G,smooth([Vector3(0,.034,.018),Vector3(s*.026,.0,.022),Vector3(0,-.030,.018)]),.0016,false,5);motif(c_,X(Vector3(0,.036,.022)),.034);motif(a_,X(Vector3(0,-.048,.018)),.044)

func set_earring(_t:Array)->void:
	on("Head")
	for s in [-1.,1.]:
		at=X(Vector3(s*.298,-.122,.072),Vector3(0,s*24.,0))
		match style:
			0:ball(U,Vector3(0,.004,0),Vector3.ONE*.022,9);cord(G,[Vector3.ZERO,Vector3(0,-.030,.002)],.0024,false,6);motif(a_ if s<0. or index%2 else b_,X(Vector3(0,-.064,.006)),.072)
			1:cord(G,ring(.036,40).map(func(p):return Vector3(p.x,p.z-.032,0)),.0055,true,8);motif(b_,X(Vector3(0,-.070,.006)),.050);for q in [-1.,1.]:motif(c_,X(Vector3(q*.034,-.042,.006)),.028)
			2:
				motif(c_,X(Vector3(0,.0,.008)),.040)
				for k in 3:beads([G,P,G][k],range(14).map(func(i):return Vector3((k-1)*.018,-.014-.0052*i*(1.+.35*float(k==1)),.004)),7,.0065);motif([c_,a_,b_][k],X(Vector3((k-1)*.020,-.096-.030*float(k==1),.006)),[.030,.050,.030][k])
			3:
				motif(b_,X(Vector3(0,-.008,.010)),.052);ball(G,Vector3(0,-.040,0),Vector3(.024,.018,.024),8)
				for i in 9:cord(M if i%2 else S,[Vector3(sin(i*.7)*.007,-.044,cos(i*.7)*.007),Vector3(sin(i*.7)*.014,-.106,cos(i*.7)*.014)],[.0036,.0034,.0020],false,5)
			4:bow(S,X(Vector3(0,.0,.008)),.090,"",0.);motif(c_,X(Vector3(0,.0,.022)),.026);cord(G,[Vector3(0,-.010,.006),Vector3(0,-.034,.006)],.0022,false,5);motif(a_,X(Vector3(0,-.062,.008)),.058)

func set_eyes(_t:Array)->void:
	var shape:String=["heart","star","flower","circle","drop","cloud","scallop","square"][index%8]
	for s in [-1.,1.]:
		on("Eye_L" if s<0. else "Eye_R")
		# A coloured gleam low in the eye, a shaped sparkle high in it, and lashes.
		sheet("Glow iris",range(5).map(func(i):return PackedVector3Array(range(15).map(func(j):
			var a=lerpf(-1.25,1.25,j/14.)
			var r=1.-(.10+.40*cos(a))*i/4.
			return Vector3(sin(a)*.0245*r,-cos(a)*.0420*r,.0095)))),false)
		pad("Glow shine",shape,X(Vector3(-.008,.019,.012),Vector3(0,0,index*17%40-20)),Vector2(.026,.026)*(1.15 if shape=="star" else 1.),.005,40)
		match index/8:
			0:pad("Glow shine",shape,X(Vector3(.011,-.018,.012)),Vector2(.013,.013),.004,24)
			1:for i in 3:ball("Glow shine",Vector3(-.010+.010*i,-.024-.005*float(i==1),.012),Vector3(.006,.006,.003),5)
			2:for i in 4:petal("Glow shine",X(Vector3(.011,-.018,.013),Vector3(0,0,90.*i)),.006,.013,.0,1.)
		for i in 2+index%3:cord("Eyelashes",smooth([Vector3(s*(.013+.007*i),.044-.013*i,.008),Vector3(s*(.026+.008*i),.053-.012*i,.012),Vector3(s*(.036+.008*i),.066-.012*i,.012)]),[.0040,.0030,.0010],false,6)
		if index%2:ball(U,Vector3(s*.040,-.034,.008),Vector3(.010,.010,.005),6)
		else:pad(S,shape,X(Vector3(s*.044,-.042,.008)),Vector2(.016,.016),.004,20)

func set_mouth(_t:Array)->void:
	on("Head")
	at=X(Vector3(0,-.182,.240))
	match style:
		0:
			at=X(Vector3(.020,-.186,.246),Vector3(20,28,0))
			cord("Stick",[Vector3(0,0,-.010),Vector3(0,0,.040)],.0055,false,8)
			put(X(Vector3(0,0,.078)),func():
				pad(M,"square",X(Vector3.ZERO),Vector2(.070,.094),.018,40,true);pad(L,"cloud",X(Vector3(0,.022,.004)),Vector2(.074,.052),.020,40);motif(a_,X(Vector3(0,-.002,.028)),.050)
				for i in 7:ball([U,S,P][i%3],Vector3(sin(i*2.4)*.026,.026+cos(i*2.4)*.014,.022),Vector3(.009,.004,.004),5,Vector3(0,0,i*50.)))
		1:motif(b_,X(Vector3(0,-.012,.030),Vector3(-4,0,-8)),.088);motif(c_,X(Vector3(.046,.012,.024)),.034)
		2:
			pad(M,"heart" if index%2 else "flower",X(Vector3(0,0,.010)),Vector2(.086,.080),.012,50);pad(L,"circle",X(Vector3(0,0,.018)),Vector2(.052,.052),.010,30);motif(c_ if index%2 else a_,X(Vector3(0,0,.034)),.042);cord(G,ring(.026,28).map(func(p):return Vector3(p.x,p.z-.040,.024)),.0045,true,7)
			beads(P,outline("circle",40).map(func(p):return Vector3(p.x*.060,p.y*.060,.021)),16,.006)
		3:
			# A swirl lollipop, its face to us and its stick in her mouth.
			at=X(Vector3(.052,-.196,.262),Vector3(-6,14,0))
			cord(W,[Vector3(-.050,.010,-.016),Vector3(-.012,.002,0)],.0055,false,8);pad(M,"circle",X(Vector3.ZERO),Vector2(.082,.082),.014,40)
			cord(L,range(40).map(func(i):return Vector3(sin(i*.42),cos(i*.42),0)*.036*(1.-i/42.)+Vector3(0,0,.011)),.0045,false,7)
			motif(c_,X(Vector3(.022,.026,.020)),.036);bow(S,X(Vector3(-.036,-.008,.010),Vector3(0,0,-14)),.052,"",.8)

# --- paws and feet ---------------------------------------------------------
func _wrist(s:float)->void:
	on("Forearm_L" if s<0. else "Forearm_R")
	at=Transform3D(Basis(Quaternion(Vector3.DOWN,Vector3(s*.52,-.72,.46).normalized())),Vector3(s*.004,-.002,.004))

func set_wrist(_t:Array)->void:
	var r:=.073
	for s in [-1.,1.]:
		_wrist(s)
		match style:
			0:
				cord(G,ring(r+.003),.0045,true,8)
				for i in 8:put(X(Vector3(sin(TAU*i/8.)*(r+.008),-.004,cos(TAU*i/8.)*(r+.008)),Vector3(0,45.*i,0)),func():cord(G,[Vector3.ZERO,Vector3(0,-.012,0)],.0018,false,5);motif([a_,c_,b_,c_][i%4],X(Vector3(0,-.028,.003)),.036))
			1:
				for k in 3:cord([M,G,S][k],ring(r+.003).map(func(p):return p+Vector3(0,.014-.014*k,0)),.0062,true,10)
				for i in 12:ball(U,Vector3(sin(TAU*i/12.),0,cos(TAU*i/12.))*(r+.010),Vector3.ONE*.008,6)
				motif(a_,X(Vector3(0,.0,r+.018)),.056)
			2:
				for k in 2:frill([W,M][k],func(a):return Vector3(sin(a)*r,.012-.010*k,cos(a)*r),12-k,.026,.020)
				cord(S,ring(r+.004).map(func(p):return p+Vector3(0,.012,0)),.0070,true,8);bow(S,X(Vector3(0,.012,r+.010)),.090);motif(b_ if s<0. else c_,X(Vector3(0,.012,r+.026)),.040)
			3:
				for k in 2:beads([M,L][k],ring(r+.003,240).map(func(p):return p+Vector3(0,.010-.018*k,0)),20,.017,[S,U][k],5)
				motif(b_,X(Vector3(0,-.008,r+.020)),.046);motif(c_,X(Vector3(.030,.012,r+.006),Vector3(0,20,0)),.030)
			4:
				fluff(F,ring(r+.004,20),.032);cord(S,ring(r+.018),.0045,true,7);motif(a_,X(Vector3(0,.004,r+.030)),.050);for q in [-1.,1.]:cord(S,[Vector3(q*.012,-.010,r+.018),Vector3(q*.018,-.034,r+.016)],.0024,false,5);motif(c_,X(Vector3(q*.019,-.044,r+.016)),.024)
			5:
				cord(S,ring(r+.003),.0085,true,8,1.4);for i in 6:leaf("Leaves",X(Vector3(0,0,r+.006),Vector3(0,0,60.*i))*X(Vector3(0,.014,0),Vector3(14,0,0)),.042)
				motif(a_,X(Vector3(0,.004,r+.022)),.052);motif(c_,X(Vector3(.034,-.012,r+.010),Vector3(0,20,0)),.036);motif(b_,X(Vector3(-.034,-.010,r+.010),Vector3(0,-20,0)),.036)
				for i in 2:ribbon(S,range(8).map(func(k):return Vector3(-.012+.024*i,-.022-.006*k,r+.010+.002*sin(k*1.1))),.009)

# Worn on the end of the paw.
func set_ring(_t:Array)->void:
	for s in [-1.,1.]:
		_wrist(s)
		# Round the middle of the paw itself, near its end.
		at.origin=Vector3(s*.012,-.024,.010)
		var y:=-.044
		var r:=.0575
		var hoop:=func(part:String,dy:float,thick:float)->Array:
			var l:=ring(r-dy*.7,44).map(func(p):return p+Vector3(0,y-dy,0))
			cord(part,l,thick,true,8)
			return l
		match style:
			0:
				hoop.call(G,0.,.0060);pad(G,"scallop",X(Vector3(0,y,r+.002)),Vector2(.060,.060),.012,56);beads(P,outline("circle",48).map(func(p):return Vector3(p.x*.050,y+p.y*.050,r+.010)),14,.007);motif(a_ if s<0. else b_,X(Vector3(0,y,r+.022)),.050)
			1:
				for k in 3:hoop.call([G,U,G][k],-.010+.010*k,.0042)
				for i in 10:ball(U if i%2 else P,Vector3(sin(TAU*i/10.)*(r+.005),y,cos(TAU*i/10.)*(r+.005)),Vector3.ONE*.009,6)
				motif(c_,X(Vector3(-.016,y+.004,r+.012),Vector3(0,-10,0)),.036);motif(b_,X(Vector3(.020,y-.004,r+.010),Vector3(0,14,0)),.036)
			2:hoop.call(G,0.,.0050);bow(S,X(Vector3(0,y,r+.006)),.076,"",.6);crystal(U,X(Vector3(0,y,r+.014),Vector3(90,0,0)),.026,.018);for q in [-1.,1.]:motif(c_,X(Vector3(q*.030,y-.010,r+.014)),.022)
			3:
				var l:Array=hoop.call(G,0.,.0060)
				for i in 11:put(X(l[i*4],Vector3(0,rad_to_deg(TAU*i/11.),0)),func():petal(G,X(Vector3(0,.002,0)),.026,.020,.05,.8);ball(P,Vector3(0,.023,.001),Vector3.ONE*.007,5))
				motif(a_,X(Vector3(0,y+.004,r+.018)),.046)

func set_gloves(_t:Array)->void:
	for s in [-1.,1.]:
		on("Forearm_L" if s<0. else "Forearm_R")
		var c:=Vector3(s*.012,-.024,.010)
		var axis:=Vector3(s*.52,-.72,.46).normalized()
		var b:=Basis(Quaternion(Vector3.UP,-axis))
		var skin:=func(part:String,grow:float,from:=.15,to:=1.)->void:
			sheet(part,range(17).map(func(i):
				var u=PI*lerpf(from,to,i/16.)
				return PackedVector3Array(range(36).map(func(j):
					var a=TAU*j/36.
					return c+b*(Vector3(sin(u)*cos(a),cos(u),sin(u)*sin(a))*Vector3(.0765,.0850,.0790)*grow)))))
		# Points on the back of the paw, seen from the front.
		var knob:=func(x:float,y:float,off:float)->Transform3D:
			var n:=Vector3(x,y,1.).normalized()
			return lie(c+n*Vector3(.0790,.0870,.0815)+n*off,n)
		skin.call([M,W,"Fluff main",S][style],1.04)
		match style:
			0:
				for k in 4:cord([L,M][k%2],ring(.0745-.001*k,40).map(func(p):return c+b*(p+Vector3(0,.052-.010*k,0))),.0075,true,7)
				motif(a_,knob.call(0.,-.15,.010),.066);cord(L,range(20).map(func(i):return c+b*Vector3(cos(PI*i/19.)*.0800,-sin(PI*i/19.)*.0890,0)),.0030,false,6);for q in [-1.,1.]:motif(c_,knob.call(q*.75,.20,.004),.028)
			1:
				for k in 2:frill(W if k else M,func(a):return c+b*(Vector3(sin(a)*.072,.056-.010*k,cos(a)*.072)),14,.024,.018)
				for i in 26:ball(P,c+b*(Vector3(sin(i*2.4)*sin(1.+i*.07),cos(1.+i*.07),cos(i*2.4)*sin(1.+i*.07))*Vector3(.0800,.0890,.0825)),Vector3.ONE*.0065,5)
				bow(S,knob.call(0.,.45,.012),.075);motif(b_,knob.call(0.,-.20,.008),.052)
			2:
				fluff(F,ring(.072,18).map(func(p):return c+b*(p+Vector3(0,.052,0))),.028);ball(S,c+Vector3(0,-.012,.0790),Vector3(.044,.034,.016),9)
				for i in 4:ball(S,c+Vector3((i-1.5)*.024,.020-.007*absf(i-1.5),.0760-.004*absf(i-1.5)),Vector3(.017,.020,.012),8)
				motif(c_,X(c+b*Vector3(0,.052,0)+Vector3(0,.004,.080)),.040)
			3:
				for k in 3:
					for q in [-1.,1.]:cord(L,range(12).map(func(i):
						var x=lerpf(-.62,.62,i/11.)*q
						return knob.call(x,.42-.34*k-.26*(i/11.)*1.,.001).origin),.0032,false,6)
				cord(G,ring(.0790,40).map(func(p):return c+b*(p+Vector3(0,.030,0))),.0060,true,8);motif(a_,knob.call(0.,.34,.012),.048);motif(c_,knob.call(0.,-.44,.006),.030)

func set_legs(_t:Array)->void:
	for s in [-1.,1.]:
		on("Foot_L" if s<0. else "Foot_R")
		var round:=func(y:float,off:float,n:int)->Array:return range(n).map(func(i):return sole(y,TAU*i/n,off))
		var spot:=func(y:float,a:float,off:=.010)->Transform3D:return lie(sole(y,a,off),Vector3(sin(a),.45,cos(a)))
		match style:
			0:
				sock(L,.092,M,9);cord(S,round.call(.092,.007,56),.010,true,8);motif(a_,spot.call(.028,0.,.014),.070);for q in [-1.,1.]:motif(c_,spot.call(.064,q*.9),.034)
			1:
				sock(W,.092);for k in 2:frill([W,M][k],func(a):return sole(.095-.014*k,a,.006),15,.028,.016)
				cord(S,round.call(.095,.009,56),.0060,true,8);bow(S,X(sole(.082,0.,.022),Vector3(-14,0,0)),.100,"",.8);motif(b_,X(sole(.084,0.,.040),Vector3(-14,0,0)),.042)
				for i in 12:motif(c_,spot.call(.050-.0095*i,TAU*fmod(i*.618,1.),.006),.024)
			2:
				sock(D,.094)
				for k in 3:
					for q in [-1.,1.]:cord(S,range(12).map(func(i):return sole(.078-.030*k-.026*i/11.,q*lerpf(-.8,.8,i/11.),.010)),.0040,false,6)
				bow(S,X(sole(.088,0.,.018),Vector3(-10,0,0)),.100,"",1.);cord(G,round.call(.094,.006,56),.0055,true,8);motif(a_ if s<0. else b_,spot.call(-.010,0.,.018),.046)
				for i in 16:star(U,spot.call(.070-.0085*i,1.1+TAU*.65*fmod(i*.618,1.),.005),.016)
			3:
				for k in 7:cord("Fluff main" if k%2 else F,round.call(.092-.0155*k,.008+.004*sin(k*1.7),52),.0115,true,8)
				fluff(F,round.call(.096,.012,22),.028)
				for e in 2:cord(S,[sole(.088,s*(.40+.30*e),.022),sole(.040-.022*e,s*(.40+.30*e),.030)],.0026,false,5);motif([a_,c_][e],spot.call(.026-.022*e,s*(.40+.30*e),.036),.044)
			4:
				sock(M,.092);sock(L,-.044,"",1,.0065);cord(W,round.call(-.044,.008,72),.0050,true,7)
				for i in 7:motif([a_,c_,b_,c_,a_,c_,b_][i],spot.call(.054-.056*(i%2),TAU*i/7.,.013),.046)
				cord(G,round.call(.092,.006,56),.0060,true,8);beads(P,round.call(.080,.006,200),30,.007)

func set_shoes(_t:Array)->void:
	for s in [-1.,1.]:
		on("Foot_L" if s<0. else "Foot_R")
		var under:=func(part:String,tall:float,off:float)->void:
			sheet(part,range(6).map(func(i):return PackedVector3Array(range(48).map(func(j):return sole(-.0835,TAU*j/48.,off-.004*absf(i-2.5)/2.5)+Vector3(0,tall*i/5.,0)))))
			sheet(part,[PackedVector3Array(range(48).map(func(j):return sole(-.0835,TAU*j/48.,off-.004))),PackedVector3Array(range(48).map(func(_j):return Vector3(0,-.0835,.02)))])
		var edge:=func(rim:Callable,n:int)->Array:return range(n).map(func(i):return rim.call(TAU*i/n))
		var toe:=func(y:float,off:float,a:=0.)->Transform3D:return lie(sole(y,a,off),Vector3(sin(a),.75,cos(a)))
		match style:
			0:
				var rim:=shell("Shiny boots",.010,.040,.012);under.call(D,.018,.018);cord(G,edge.call(rim,56),.0040,true,7)
				cord(D,range(18).map(func(i):return sole(.036,lerpf(-1.5,1.5,i/17.),.012)),.0085,false,8,.6);motif(b_,X(sole(.036,s*1.1,.022),Vector3(0,s*60.,0)),.034)
				motif(a_,toe.call(-.022,.024),.066);bow(S,toe.call(-.032,.014),.095,"",0.)
			1:
				var rim:=shell("Fluff main",.080,.012,.016);under.call(L,.020,.022);fluff(F,edge.call(rim,24),.036)
				motif(a_,X(sole(.030,0.,.032),Vector3(-14,0,0)),.066);for q in [-1.,1.]:motif(c_,X(sole(.034,q*1.2,.024),Vector3(0,q*66.,0)),.040)
				for q in [-1.,1.]:cord(S,[sole(.070,q*.35,.028),sole(.034,q*.55,.036)],.0026,false,5);fluff(S,[sole(.028,q*.58,.038)],.020)
			2:
				var rim:=shell("Fluff main",.030,.034,.016);under.call(L,.016,.020);fluff(F,edge.call(rim,28),.026)
				motif(a_,X(sole(-.026,0.,.030),Vector3(-22,0,0)),.112);for q in [-1.,1.]:motif(c_,X(sole(-.030,q*.95,.020),Vector3(-10,q*50.,0)),.036)
			3:
				var rim:=shell(M,.0,.036,.010);under.call(L,.010,.014);cord(S,edge.call(rim,56),.0045,true,7)
				for k in 2:
					for q in [-1.,1.]:cord(S,range(14).map(func(i):return sole(.010+.036*k+.036*i/13.,q*lerpf(-2.,2.,i/13.),.008)),.0050,false,7,.6)
				bow(S,X(sole(.084,0.,.014),Vector3(-6,0,0)),.110,"",1.2);motif(b_,X(sole(.084,0.,.030),Vector3(-6,0,0)),.036);motif(c_,toe.call(-.034,.016),.048)
			4:
				var rim:=shell(L,.050,.026,.014);under.call(M,.036,.024);cord(S,range(56).map(func(i):return sole(-.050,TAU*i/56.,.026)),.0035,true,6);cord(D,edge.call(rim,56),.0070,true,8)
				for k in 3:cord(S,range(9).map(func(i):return sole(.012-.016*k,lerpf(-.42,.42,i/8.),.020)),.0040,false,6)
				bow(S,toe.call(.022,.024),.080,"",.5);for q in [-1.,1.]:motif(a_ if q*s>0. else b_,X(sole(-.012,q*1.35,.022),Vector3(0,q*76.,0)),.054)
				for i in 9:star(U,lie(sole(-.066,TAU*(i+.5)/9.,.026),Vector3(sin(TAU*(i+.5)/9.),0,cos(TAU*(i+.5)/9.))),.018)
			5:
				var rim:=shell("Shiny boots",.086,.008,.014);under.call(D,.020,.020);cord(L,edge.call(rim,56),.0080,true,8);cord(L,range(56).map(func(i):return sole(.066,TAU*i/56.,.015)),.0030,true,6)
				for i in 8:motif([a_,c_,b_,c_][i%4],lie(sole(.024-.050*(i%2),TAU*i/8.,.020),Vector3(sin(TAU*i/8.),.25,cos(TAU*i/8.))),.044 if i%4 else .056)
				bow(S,X(sole(.074,PI,.016),Vector3(0,180,0)),.080)

func set_tail(_t:Array)->void:
	on("Body","flap_l",Vector3(0,-.030,-.105))
	var tube:=func(parts:Array,path:Array,fat:Array,stripes:int)->Array:
		var line:=smooth(path,8)
		for k in stripes:
			var rows:=[]
			for i in 7:
				var u:float=(k+i/6.)/stripes
				var q:=u*(line.size()-1)
				var p:Vector3=line[int(q)].lerp(line[mini(line.size()-1,int(q)+1)],q-int(q))
				var dir:Vector3=(line[mini(line.size()-1,int(q)+1)]-line[maxi(0,int(q)-1)]).normalized()
				var side:=Vector3.RIGHT
				var up:=dir.cross(side).normalized()
				var f:=u*(fat.size()-1)
				var r:=lerpf(fat[int(f)],fat[mini(fat.size()-1,int(f)+1)],smoothstep(0.,1.,f-int(f)))
				rows.append(PackedVector3Array(range(26).map(func(j):return p+(side*cos(TAU*j/26.)+up*sin(TAU*j/26.))*r*(1.+.05*cos(j*TAU/26.*6.)))))
			sheet(parts[k%parts.size()],rows)
		return line
	var up_:=[Vector3(0,0,.01),Vector3(0,.004,-.080),Vector3(.030,.060,-.160),Vector3(.050,.160,-.170),Vector3(.020,.240,-.130)]
	match style:
		0:
			var l:Array=tube.call(["Fluff main","Fluff main",F],up_,[.030,.056,.074,.070,.006],3)
			bow(S,X(Vector3(0,.012,-.034),Vector3(20,180,0)),.150);motif(a_,X(Vector3(0,.014,-.062),Vector3(10,180,0)),.056)
			for i in 6:motif(c_,X(l[8+3*i]+Vector3(.062*(1. if i%2 else -1.),0,-.030),Vector3(0,180.-40.*(1. if i%2 else -1.),0)),.034)
		1:
			var l:Array=tube.call([M,L],[Vector3(0,0,.01),Vector3(0,-.020,-.080),Vector3(.050,-.010,-.170),Vector3(.090,.080,-.200),Vector3(.060,.160,-.170)],[.022,.020,.019,.018,.014],13)
			motif(a_,X(l[-1]+Vector3(0,.040,0),Vector3(0,180,0)),.115);bow(S,X(l[-1]+Vector3(0,-.016,-.014),Vector3(0,180,0)),.110);for i in 3:motif([b_,c_,b_][i],X(l[8+7*i]+Vector3(0,-.030,-.006),Vector3(0,180,0)),.040);cord(G,ring(.024,24).map(func(p):return l[4]+Vector3(p.x,p.z,0)),.0050,true,7)
		2:
			for i in 5:
				var q:=(i-2)
				ribbon([M,S,L,S,M][i],range(22).map(func(k):return Vector3(q*(.012+.0085*k)+.014*sin(k*.55+i),.004-.0085*k+.010*sin(k*.6+i*1.3),-.030-.0080*k)),.036,Vector3(0,.5,-1));motif([c_,b_,a_,b_,c_][i],X(Vector3(q*.190+.014*sin(21*.55+i),-.186+.010*sin(21*.6+i*1.3),-.205),Vector3(0,180,0)),.058)
			bow(D,X(Vector3(0,.012,-.040),Vector3(10,180,0)),.240,"",0.);motif(a_,X(Vector3(0,.014,-.084),Vector3(5,180,0)),.080)
		3:
			puff("Fluff main",Vector3(0,.010,-.060),Vector3(.190,.180,.150),16);puff(F,Vector3(0,.022,-.110),Vector3(.110,.100,.070),10)
			for i in 9:motif([a_,c_,b_][i%3],X(Vector3(sin(TAU*i/9.)*.082,.012+cos(TAU*i/9.)*.076,-.118),Vector3(0,180,0)),.040);
			bow(S,X(Vector3(0,.090,-.060),Vector3(-30,180,0)),.150)
		4:
			for i in 9:
				var a:=(i-4)*17.
				petal([M,S,L][i%3],X(Vector3(0,.0,-.020-.004*(i%2)),Vector3(20,180,a)),.090,.300,.05,.2);cord(G,[Vector3(0,0,-.026),X(Vector3(0,0,-.030),Vector3(20,180,a))*Vector3(0,.260,.008)],[.005,.003,.001],false,5)
				motif([a_,c_,b_,c_][i%4],X(X(Vector3(0,.0,-.040),Vector3(20,180,a))*Vector3(0,.255,.0),Vector3(-10,180,0)),.050)
			bow(D,X(Vector3(0,.006,-.052),Vector3(5,180,0)),.160);motif(a_,X(Vector3(0,.008,-.082),Vector3(5,180,0)),.064)

func set_back(_t:Array)->void:
	match style:
		0,4:
			for s in [-1.,1.]:
				on("Back","flap_l" if s<0. else "flap_r",Vector3(s*.030,.01,-.020))
				if style==0:
					for w in [[M,44.,.23,.37],[S,100.,.19,.28]]:
						petal(T if w[0]==M else L,X(Vector3(0,0,-.004),Vector3(-8,0,-s*w[1])),w[2],w[3],-.10,.1);cord(w[0],range(2).map(func(_i):return Vector3.ZERO)+[X(Vector3.ZERO,Vector3(-8,0,-s*w[1]))*Vector3(0,w[3]*.9,-.02)],[.006,.004,.002],false,6)
						for v in [-.30,-.15,.15,.30]:cord(G,smooth([Vector3.ZERO,X(Vector3.ZERO,Vector3(-8,0,-s*w[1]))*Vector3(v*w[2]*.9,w[3]*.5,-.012),X(Vector3.ZERO,Vector3(-8,0,-s*w[1]))*Vector3(v*w[2]*1.3,w[3]*.84,-.030)]),[.0038,.0026,.0012],false,5)
						for k in 5:
							var p:=X(Vector3.ZERO,Vector3(-8,0,-s*w[1]))*Vector3((k-2)*.040*w[2]/.23,w[3]*(.92-.05*absf(k-2.)),-.034)
							motif([c_,b_,a_,b_,c_][k],X(p,Vector3(0,180,0)),.046 if w[0]==M else .034)
					for k in 10:ball(U,X(Vector3.ZERO,Vector3(-8,0,-s*(40.+40.*fmod(k*.618,1.))))*Vector3(0,.12+.16*fmod(k*.37,1.),-.020),Vector3.ONE*.011,6)
				else:
					for row in 3:
						for k in 7-row:feather([L,M,S][row],G,X(Vector3(s*.010*k,.012*k-.018*row,-.006*row-.004),Vector3(-6,0,-s*(28.+13.*k+6.*row))),.330-.070*row-.012*k)
					motif(a_,X(Vector3(s*.052,.040,-.044),Vector3(0,180,0)),.070)
			on("Back");bow(S,X(Vector3(0,.0,-.040),Vector3(0,180,0)),.170);motif(b_,X(Vector3(0,.004,-.066),Vector3(0,180,0)),.054)
		1:
			on("Back")
			ball("Fluff main",Vector3(0,-.010,-.066),Vector3(.230,.230,.130),18);motif(a_,X(Vector3(0,.006,-.148),Vector3(0,180,0)),.200)
			for s in [-1.,1.]:cord(D,smooth([Vector3(s*.060,.080,-.040),Vector3(s*.090,.095,.040),Vector3(s*.105,.020,.080),Vector3(s*.080,-.070,-.020)]),.011,false,8,.6);puff(F,Vector3(s*.104,-.050,-.060),Vector3(.070,.080,.060),8);motif(b_ if s<0. else c_,X(Vector3(s*.108,-.080,-.110),Vector3(0,180.+s*-24.,0)),.052)
			cord(G,range(30).map(func(i):return Vector3(sin(PI*i/29.-PI*.5)*.112,.010+cos(PI*i/29.-PI*.5)*.110,-.066)),.0050,false,7);cord(G,ring(.012,20).map(func(p):return Vector3(p.x,p.z+.120,-.066)),.0035,true,6)
		2:
			on("Back")
			for k in 3:bow([M,L,S][k],X(Vector3(0,.0,-.030-.022*k),Vector3(0,180,0)),.500-.110*k,"",[1.1,0.,.9][k])
			pad(G,"scallop",X(Vector3(0,.004,-.118),Vector3(0,180,0)),Vector2(.110,.110),.012,64);motif(a_,X(Vector3(0,.004,-.142),Vector3(0,180,0)),.088)
			for s in [-1.,1.]:
				for k in 3:motif([b_,c_,c_][k],X(Vector3(s*(.100+.050*k),.030-.030*absf(k-1.),-.108+.012*k),Vector3(0,180,0)),.048)
		3:
			on("Back","float",Vector3(0,.02,-.05))
			for i in 6:
				var p:=Vector3([-.17,.0,.17,-.09,.09,.0][i],[.30,.38,.30,.44,.45,.54][i],[-.06,-.11,-.06,-.03,-.04,-.07][i])
				cord(L,smooth([Vector3(0,-.02,0),p*.5+Vector3(0,-.03,-.02),p+Vector3(0,-.070,0)]),.0020,false,5)
				if i%2==0:motif([a_,b_,c_][i/2],X(p,Vector3(0,180,0)),.150)
				else:ball([M,S,"Shiny boots"][i/2],p,Vector3(.125,.145,.120),14);motif(c_,X(p+Vector3(0,.0,-.064),Vector3(0,180,0)),.050);ball("Glow shine",p+Vector3(-.03,.04,-.044),Vector3(.018,.026,.012),6)
			bow(S,X(Vector3(0,-.020,-.012),Vector3(0,180,0)),.150);motif(b_,X(Vector3(0,-.018,-.036),Vector3(0,180,0)),.050)
		5:
			on("Back")
			for k in 9:cord("Basket",range(44).map(func(i):
				var a=TAU*i/44.
				var r=.086+.0042*k
				return Vector3(sin(a)*r*1.12,-.090+.0165*k+.0030*cos(i*PI*.5+k*PI),-.080+cos(a)*r*.62)),.0100,true,7)
			for i in 12:motif([a_,b_,c_][i%3],X(Vector3(sin(i*2.4)*.088,.066+.022*(i%2),-.080+cos(i*2.4)*.044),Vector3(-16,180.+30.*sin(i*2.),0)),.074)
			for i in 9:leaf("Leaves",X(Vector3(sin(TAU*i/9.)*.118,.052,-.080+cos(TAU*i/9.)*.066),Vector3(0,40.*i,0))*X(Vector3.ZERO,Vector3(70,0,0)),.060)
			cord("Basket",range(24).map(func(i):return Vector3(cos(PI*i/23.)*.128,.050+sin(PI*i/23.)*.150,-.080)),.0090,false,8);bow(S,X(Vector3(0,.204,-.086),Vector3(0,180,0)),.120)
			frill(W,func(a):return Vector3(sin(a)*.140,.056,-.080+cos(a)*.078),15,.034,.014)
			for s in [-1.,1.]:cord(D,smooth([Vector3(s*.060,.060,-.040),Vector3(s*.090,.095,.040),Vector3(s*.105,.020,.080),Vector3(s*.080,-.070,-.020)]),.009,false,8,.6)

# --- around her ------------------------------------------------------------
func set_aura(_t:Array)->void:
	on("Mote0");motif(a_,X(Vector3.ZERO),.095)
	on("Mote1");motif(c_,X(Vector3.ZERO,Vector3(0,0,14)),.062);star(U,X(Vector3(.040,.034,0)),.024)
	on("Mote2")
	for i in 4:petal(U,X(Vector3.ZERO,Vector3(0,0,90.*i)),.018,.054 if i%2 else .042,0.,1.)
	on("Mote3");motif(b_,X(Vector3.ZERO,Vector3(0,0,-8)),.080)
	on("Mote4");ball(U,Vector3.ZERO,Vector3.ONE*.022,8);ball(U,Vector3(.024,.018,0),Vector3.ONE*.012,6)
	on("Light");light(1.9,Vector3.ZERO)

func set_friend(_t:Array)->void:
	var floats:=a_ in ["ghost","bee","cloud","whale","goldfish","planet","umbrella","bat","blossom","lavender","candy","rose","bell","potion","heart"]
	on("Stand","bob" if floats else "hop")
	at=X(Vector3(.47,0,.14),Vector3(0,-14,0))
	if floats:
		motif(a_,X(Vector3(0,.40,0)),.250)
		for i in 5:star(U,X(Vector3(.17*sin(i*1.4),.40+.15*cos(i*1.4),.02*(i%2)),Vector3(0,0,i*30.)),.030)
		puff(F,Vector3(0,.230,0),Vector3(.200,.070,.110),9);motif(c_,X(Vector3(.100,.272,.052),Vector3(0,20,-10)),.076);motif(b_,X(Vector3(-.105,.276,.050),Vector3(0,-16,8)),.082)
		for q in [-1.,1.]:ribbon(S,range(12).map(func(k):return Vector3(q*(.030+.004*k)+.010*sin(k*.8),.210-.010*k,.046)),.016)
	else:
		# A plush body, stubby paws and a cushion of its own.
		turn(S,[Vector2(0,.0),Vector2(.115,.002),Vector2(.135,.020),Vector2(.115,.040),Vector2(0,.044)],40,8,.03);for i in 8:fluff(F,[Vector3(sin(TAU*i/8.)*.138,.020,cos(TAU*i/8.)*.138)],.022)
		ball("Fluff main",Vector3(0,.105,0),Vector3(.140,.140,.120),14);ball(F,Vector3(0,.098,.030),Vector3(.092,.095,.070),11)
		for q in [-1.,1.]:ball("Fluff main",Vector3(q*.072,.118,.030),Vector3(.044,.070,.044),9,Vector3(-30,0,q*34.));ball("Fluff main",Vector3(q*.046,.056,.058),Vector3(.056,.042,.072),9)
		motif(a_,X(Vector3(0,.262,.012)),.225);bow(S,X(Vector3(0,.158,.062),Vector3(-14,0,0)),.100);motif(b_,X(Vector3(0,.110,.086),Vector3(-10,0,0)),.066);motif(c_,X(Vector3(.095,.050,.070),Vector3(-10,24,0)),.060)

func set_ground(_t:Array)->void:
	on("Stand")
	var flat:=func(part:String,shape:String,size:float,y:float)->void:pad(part,shape,X(Vector3(0,y,0),Vector3(-90,0,0)),Vector2(size,size),.004,96)
	var shape:String=["scallop","flower","heart","star","cloud","circle"][index%6]
	var ring_:=func(n:int,r:float,size:float,ids:Array,y:float,from:=0.)->void:
		for i in n:
			var g:float=TAU*(i+from)/n
			motif(ids[i%ids.size()],X(Vector3(sin(g)*r,y+size*.46,cos(g)*r),Vector3(-12,rad_to_deg(g),0)),size)
	match style:
		0:
			flat.call(F,shape,.98,.004);flat.call(M,shape,.86,.008);flat.call(L,shape,.52,.012)
			fluff(F,outline(shape,64).map(func(p):return Vector3(p.x*.96,.012,-p.y*.96)),.040)
			for i in 9:put(X(Vector3(sin(TAU*i/9.)*.335,.018,cos(TAU*i/9.)*.335),Vector3(-90,rad_to_deg(TAU*i/9.),0)),func():motif([a_,c_,b_][i%3],X(Vector3.ZERO),.090,.35))
		1:
			flat.call("Leaves","cloud",.96,.004)
			for i in 46:petal("Stem",X(Vector3(sin(i*2.4)*(.28+.17*fmod(i*.37,1.)),.004,cos(i*2.4)*(.28+.17*fmod(i*.37,1.))),Vector3(12.*sin(i*1.3),i*50.,14.*cos(i*2.1))),.014,.045+.02*fmod(i*.7,1.),.3,.9)
			ring_.call(13,.41,.105,[a_,c_,b_,c_],.012);ring_.call(8,.33,.060,[c_],.006,.5)
		2:
			turn(M,[Vector2(0,.0),Vector2(.46,.0),Vector2(.47,.012),Vector2(.45,.022),Vector2(0,.024)],72);turn(L,[Vector2(0,.024),Vector2(.37,.024),Vector2(.38,.034),Vector2(.36,.042),Vector2(0,.0425)],72)
			cord(G,ring(.468,90).map(func(p):return p+Vector3(0,.014,0)),.0060,true,7);beads(P,ring(.415,220).map(func(p):return p+Vector3(0,.030,0)),46,.016,U,4)
			for i in 12:put(X(Vector3(sin(TAU*i/12.)*.472,.010,cos(TAU*i/12.)*.472),Vector3(0,30.*i,0)),func():pad(S,"heart",X(Vector3(0,.002,.004)),Vector2(.034,.030),.008,24))
			ring_.call(7,.415,.095,[a_,b_,c_],.030,.5)
		3:
			var n:=9
			for i in n:
				for j in n:put(X(Vector3((i-(n-1)*.5)*.100,.004+.001*sin(i*2.+j),(j-(n-1)*.5)*.100),Vector3(-90,0,0)),func():pad([M,L][(i+j)%2],"square",X(Vector3.ZERO),Vector2(.101,.101),.003,16))
			var edge:=[]
			for k in 80:
				var p:Vector2=outline("square",80)[k]
				edge.append(Vector3(clampf(p.x*1.1,-.5,.5)*.92,.006,clampf(-p.y*1.1,-.5,.5)*.92))
			for i in range(0,80,2):ball(W,edge[i],Vector3(.030,.008,.030),6)
			ring_.call(9,.385,.100,[a_,c_,b_],.008)
			for i in 2:bow(S,X(Vector3([-.40,.40][i],.014,.40),Vector3(-70,[-40,40][i],0)),.110)
		4:
			on("Stand","spin",Vector3(0,.008,0))
			for q in [[.47,.0060],[.44,.0030],[.30,.0040]]:cord(U,ring(q[0],96),q[1],true,6)
			cord(U,outline("star",120).map(func(p):return Vector3(p.x*.86,0,-p.y*.86)),.0035,true,6)
			for i in 12:put(X(Vector3(sin(TAU*i/12.)*.370,.004,cos(TAU*i/12.)*.370),Vector3(-90,30.*i,0)),func():motif([a_,c_,b_,c_][i%4],X(Vector3.ZERO),.082 if i%4==0 else .056,.35))
			for i in 24:ball(P,Vector3(sin(TAU*i/24.)*.455,.002,cos(TAU*i/24.)*.455),Vector3.ONE*.014,6)

# Held in a paw: the grip is the origin.
func set_held(_t:Array)->void:
	on("Grip")
	match style:
		0:
			cord(L,[Vector3(0,-.080,0),Vector3(0,.110,0)],.0070,false,9);cord(M,range(60).map(func(i):return Vector3(sin(i*.62)*.0085,-.076+.003*i,cos(i*.62)*.0085)),.0024,false,5);ball(G,Vector3(0,-.086,0),Vector3.ONE*.020,8)
			cord(G,ring(.066,48).map(func(p):return Vector3(p.x,p.z+.176,0)),.0050,true,7);motif(a_,X(Vector3(0,.176,.004)),.098);bow(S,X(Vector3(0,.104,.010)),.090,"",1.4)
			for i in 5:star(U,X(Vector3(sin(i*1.26)*.082,.176+cos(i*1.26)*.082,.0),Vector3(0,0,i*30.)),.024)
			for q in [-1.,1.]:motif(c_,X(Vector3(q*.020,.036,.014)),.028)
		1:
			cord(L,smooth([Vector3(0,-.060,0),Vector3(.010,.060,0),Vector3(0,.200,0)]),.0024,false,5);pad(M,"heart" if index%2 else "circle",X(Vector3(0,.310,0)),Vector2(.200,.200),.080,48,true);motif(a_,X(Vector3(0,.312,.074)),.110,.6);ball(M,Vector3(0,.208,0),Vector3(.018,.018,.014),7);bow(S,X(Vector3(0,.196,.006)),.080,"",1.6);ball("Glow shine",Vector3(-.052,.362,.052),Vector3(.022,.032,.010),6);motif(b_,X(Vector3(0,-.058,.006)),.038)
		2:
			motif(a_,X(Vector3(0,.092,.0)),.130);ball("Fluff main",Vector3(0,.0,0),Vector3(.092,.100,.080),12);ball(F,Vector3(0,-.004,.024),Vector3(.060,.066,.044),10)
			for q in [-1.,1.]:ball("Fluff main",Vector3(q*.050,.014,.014),Vector3(.030,.056,.030),8,Vector3(0,0,q*40.));ball("Fluff main",Vector3(q*.030,-.048,.020),Vector3(.040,.034,.052),8)
			bow(S,X(Vector3(0,.034,.040)),.070);motif(c_,X(Vector3(0,-.004,.050)),.034)
		3:
			cord("Stick",[Vector3(0,-.080,0),Vector3(0,.080,0)],.0050,false,8);pad(M,"scallop",X(Vector3(0,.146,0)),Vector2(.150,.150),.022,72,true);for z in [1.,-1.]:swirl(L,X(Vector3(0,.146,.018*z)),.130,2.6)
			motif(b_,X(Vector3(0,.146,.030)),.078);bow(S,X(Vector3(0,.066,.008)),.100,"",.9);for i in 8:ball([U,S,P][i%3],Vector3(sin(TAU*i/8.)*.060,.146+cos(TAU*i/8.)*.060,.016),Vector3.ONE*.010,6)
		4:
			cord(D,smooth([Vector3(0,.300,0),Vector3(0,.0,0),Vector3(0,-.090,0),Vector3(.018,-.108,0),Vector3(.036,-.094,0)]),.0055,false,8)
			for i in 8:sheet([M,L][i%2],range(8).map(func(k):
				var u=PI*.5*k/7.
				return PackedVector3Array(range(6).map(func(j):
					var a=TAU*(i+j/5.)/8.
					return Vector3(sin(a)*sin(u)*.190,.190+cos(u)*.115-.016*sin(u)*absf(sin(a*4.)),cos(a)*sin(u)*.190)))),false)
			lace(W,[.300,.176,.02,.192,8,.0,.5],30,.020);for i in 8:motif([a_,c_,b_,c_][i%4],lie(Vector3(sin(TAU*i/8.)*.165,.245,cos(TAU*i/8.)*.165),Vector3(sin(TAU*i/8.),.9,cos(TAU*i/8.))),.044)
			motif(c_,X(Vector3(0,.318,0)),.036);bow(S,X(Vector3(0,.030,.008)),.070)
