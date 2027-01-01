extends RefCounted
## The magic wand: 20 spells, 21 wands, and 20 secret rooms behind tiny doors.
## One door hides on every island. Shapes are made by scripts/magic_tailor.gd.
const GLIMMERS := 5 # in every secret room

# Same shape as an island in town_data.gd, plus: the island that hides the door,
# the riddle that leads there, the floor, and the wand that waits inside.
const ROOMS := {
	"sugarbowl":{"name":"Sugar Bowl Lounge","words":"Somebody made sofas out of sugar cubes. Nobody licks them. Much.","at":"cafe","clue":"Where the house is a cup, look for the sweetest lid.","sky":["#FFE3EC","#FFF8F0"],"cake":["#F3D3DA","#DDAFBB","#FFE9EF"],"floor":"cubes","hour":"day","door":["#F7B8C8","coffee"],"wand":"sugar","spots":[
		["slide","Spoon slide","Slide down","slide",1.5,-2.5,0,1.1,2.2,"snow","seat_sit",{"from":[0,1.32,-.80],"to":[0,.24,1.0]}],
		["tongs","Sugar tongs seesaw","Rock it","rock",4.0,.9,-25,1.0,1.7,"sparkle","seat_ride",{}]]},
	"gingerhearth":{"name":"Gingerbread Hearth","words":"It is always the night before something lovely in here.","at":"bakery","clue":"Follow the crumbs behind the loaf that someone lives in.","sky":["#7A4B3A","#F2A65A"],"cake":["#D99A5B","#8A5636","#FFF9F2"],"floor":"biscuit","hour":"sunset","door":["#C98F62","cookie"],"wand":"ginger","spots":[
		["drums","Gumdrop drums","Drum roll","notes",1.5,-2.7,0,1.7,.9,"star","dance",{"notes":[0,0,7,7,9,9,7,5,5,4,4,2,2,0]}],
		["pudding","Pudding bed","Sink in","boing",4.0,.9,-20,1.5,1.5,"crumb","seat_boing",{}]]},
	"honeyhall":{"name":"Honey Hive Hall","words":"Every bee has a chair, a cup and an opinion.","at":"flowers","clue":"Listen for humming where every stall is still growing.","sky":["#FFC94D","#FFF1C2"],"cake":["#FFD98A","#C98A35","#FFF3CF"],"floor":"comb","hour":"day","weather":"petals","door":["#F2B33D","bee"],"wand":"honey","spots":[
		["fountain","Honey fountain","Dip a paw","squash",1.5,-2.7,0,1.3,1.3,"star","berry_bite",{"dish":"honey_lemonade"}],
		["carousel","Bee carousel","Hold on","orbit",3.4,.5,0,.0,.0,"star","seat_ride",{"r":1.2}]]},
	"dollhouse":{"name":"House in the Dollhouse","words":"A dollhouse, and in it a dollhouse. Best not to look further.","at":"toyshop","clue":"Nobody leaves without playing, and somebody never left at all.","sky":["#F9C9DC","#FFF5FA"],"cake":["#EFC4D2","#BE7E9B","#FBE6EC"],"floor":"parquet","hour":"day","door":["#F0718F","teacup"],"wand":"ribbon","spots":[
		["key","Wind up key","Wind it","spin",1.5,-2.9,0,1.1,.8,"note","disco",{}],
		["teddy","Teddy throne","Cuddle up","sit",4.0,.9,-30,1.4,1.3,"heart","seat_sit",{}]]},
	"buttonbox":{"name":"The Button Box","words":"Every button that ever rolled under a sofa lives here now.","at":"boutique","clue":"Three hat boxes tall, and one more box that nobody counts.","sky":["#D9C2F2","#FFF2FA"],"cake":["#EBD9F7","#A77FC0","#FFF9F2"],"floor":"quilt","hour":"day","door":["#B98BC0","button"],"wand":"button","spots":[
		["bounce","Big button trampoline","Bounce","boing",1.5,-2.7,0,1.6,1.6,"confetti","seat_boing",{}],
		["spools","Spool tower","Spin the thread","spin",4.0,.9,-20,1.1,1.1,"sparkle","twirl",{"axis":"y"}]]},
	"popup":{"name":"The Pop Up Page","words":"Turn the page and the castle stands up by itself.","at":"library","clue":"One book on the shelf closes a little too carefully.","sky":["#9FC7F5","#FFF6E0"],"cake":["#F0DDB4","#D0AC78","#F0A3B8"],"floor":"page","hour":"day","door":["#8E7BE0","spellbook"],"wand":"story","spots":[
		["dragon","Paper dragon","Turn the page","pop",1.5,-2.8,0,1.6,.9,"confetti","surprised",{"story":true}],
		["boat","Paper boat","Set sail","bob",4.0,.9,-20,1.1,1.7,"drop","seat_sit",{}]]},
	"nighttrain":{"name":"Midnight Sleeper Car","words":"Next stop: Pillow. Change here for Dreams.","at":"station","clue":"The last train has one carriage more than the timetable says.","sky":["#1D2350","#5C5AA8"],"cake":["#4A4B8C","#2F2F66","#F2D58A"],"floor":"rails","hour":"night","door":["#5C5AA8","crescent"],"wand":"midnight","spots":[
		["bunk","Swinging bunk","Climb in","swing",1.5,-2.7,0,1.8,1.0,"star","seat_swing",{}],
		["whistle","Star whistle","Pull the cord","notes",4.0,.9,-25,1.0,.9,"steam","cheer",{"notes":[7,7,12,7,12,16]}]]},
	"letterattic":{"name":"Attic of Unsent Letters","words":"Dear you, it says. And then somebody got shy.","at":"post","clue":"The biggest envelope has a second pocket.","sky":["#E8A878","#FFE9CC"],"cake":["#D9AE7E","#8A5F42","#FFF3E0"],"floor":"planks","hour":"sunset","door":["#E0566A","letter"],"wand":"letter","spots":[
		["plane","Paper plane","Send it off","launch",1.5,-2.7,0,1.2,1.3,"sky","blow_kiss",{}],
		["trunk","Travel trunk","Open it","pop",4.0,.9,-30,1.4,.9,"heart","curious",{"story":true}]]},
	"undersea":{"name":"Undersea Ballroom","words":"You can breathe here. Nobody knows why, so nobody asks.","at":"beach","clue":"Hold the biggest shell to your ear and it says: come in.","sky":["#2F7FB8","#9FE3E8"],"cake":["#EACF9C","#6FA9B6","#F8E4BE"],"floor":"sand","hour":"day","door":["#8FE0D8","shell"],"wand":"coral","spots":[
		["clam","Clam sofa","Sit on the pearl","sit",1.5,-2.7,0,1.6,1.3,"bubble","seat_kick",{}],
		["jelly","Jellyfish lift","Going up","lift",4.0,.9,0,1.2,1.2,"bubble","seat_sit",{}]]},
	"hollow":{"name":"Hollow Tree Parlor","words":"The squirrel is out. The tea is still warm.","at":"forest","clue":"Knock on the oldest oak. It likes two short, one long.","sky":["#5F8A5A","#E9F2B8"],"cake":["#C99A66","#7A5238","#A7D08A"],"floor":"rings","hour":"sunset","weather":"fireflies","door":["#8A6448","acorn"],"wand":"acorn","spots":[
		["acorn","Acorn swing","Swing","swing",1.5,-2.7,0,1.5,1.0,"leaves","seat_swing",{}],
		["toads","Toadstool bells","Tap tap tap","notes",4.0,.9,-25,1.7,.9,"note","happy_feet",{"notes":[0,4,7,4,9,7,4,0,2,4,2,0]}]]},
	"raindrop":{"name":"Inside a Raindrop","words":"The whole world is upside down and slightly blue.","at":"lake","clue":"One lily never dries, not even at noon.","sky":["#7FB4E8","#E3F6FF"],"cake":["#A5D2E8","#6C9EC4","#E4F4FB"],"floor":"ripples","hour":"day","door":["#7CC6E8","drop"],"wand":"rain","spots":[
		["choir","Frog choir","Conduct them","notes",1.5,-2.7,0,1.8,.9,"note","cheer",{"notes":[0,7,0,7,5,4,2,7,0]}],
		["lily","Lily lift","Ride up","lift",4.0,.9,0,1.3,1.3,"drop","seat_kick",{}]]},
	"burrow":{"name":"Bunny Burrow","words":"Nineteen rooms, one teapot, and everybody is somebody's cousin.","at":"meadow","clue":"The tallest daisy is hiding somebody's chimney.","sky":["#B97F55","#FFE7C2"],"cake":["#D9AC7C","#8A5F42","#B9D98A"],"floor":"burrow","hour":"sunset","door":["#FF9A3D","bunny"],"wand":"carrot","spots":[
		["slide","Carrot slide","Wheee","slide",1.5,-2.5,0,1.1,2.2,"leaf","seat_sit",{"from":[0,1.32,-.80],"to":[0,.24,1.0]}],
		["pile","Cushion pile","Flop","boing",4.0,.9,-15,1.6,1.5,"feather","seat_boing",{}]]},
	"auroraice":{"name":"Aurora Ice Hall","words":"The ceiling hums. If you hum back it turns green.","at":"snow","clue":"One icicle points up instead of down.","sky":["#27356F","#7FE3C4"],"cake":["#DDF1FA","#8FB8DC","#FFFFFF"],"floor":"ice","hour":"night","weather":"snow","door":["#8FC0F5","snowflake"],"wand":"aurora","spots":[
		["chimes","Icicle chimes","Ring them","notes",1.5,-2.8,0,1.7,.8,"snow","ta_da",{"notes":[12,11,9,7,9,11,12,16]}],
		["penguin","Penguin sled","Belly first","shuttle",4.0,.6,0,1.0,1.2,"snow","seat_ride",{"r":1.2}]]},
	"jamcellar":{"name":"Berry Jam Cellar","words":"Shelf one: strawberry. Shelf two: more strawberry.","at":"farm","clue":"Under the ladder, where it smells of red.","sky":["#B8405A","#FFD3D9"],"cake":["#F2C9B8","#A85A5A","#F0566F"],"floor":"cobble","hour":"sunset","door":["#E9394F","strawberry"],"wand":"berry","spots":[
		["bath","Jam jar bath","Jump in","bob",1.5,-2.7,0,1.3,1.3,"heart","seat_sit",{}],
		["barrel","Rolling barrel","Give it a push","spin",4.0,.9,-20,1.4,1.1,"crumb","jumping_jacks",{"axis":"x"}]]},
	"craneroom":{"name":"Thousand Crane Room","words":"Nine hundred and ninety nine. Would you fold the last one?","at":"bamboo","clue":"Between the seventh stalk and the eighth there is a paper wall.","sky":["#C2E3B0","#FFF7E6"],"cake":["#CDC88E","#98925C","#EFE6C4"],"floor":"tatami","hour":"day","door":["#9BCB6A","bird"],"wand":"crane","spots":[
		["crane","Great paper crane","Fly a lap","orbit",3.4,.5,0,.0,.0,"feather","seat_ride",{"r":1.3}],
		["bell","Wind bell","Let it sing","ring",1.5,-2.8,0,1.0,.7,"note","heart_hands",{"notes":[12,9,7,4,7,9]}]]},
	"cloudcastle":{"name":"Cloud Castle","words":"Please wipe your feet. The floor is somebody.","at":"spring","clue":"Climb the steam. All of it.","sky":["#8FC7F7","#FFEFF6"],"cake":["#D3DEF4","#AFC3E6","#F3C6DB"],"floor":"cloud","hour":"day","door":["#FFFFFF","cloud"],"wand":"cloud","spots":[
		["slide","Rainbow slide","Slide home","slide",1.5,-2.5,0,1.1,2.2,"sparkle","seat_sit",{"from":[0,1.32,-.80],"to":[0,.24,1.0]}],
		["sheep","Sleepy cloud sheep","Lie on it","bob",4.0,.9,-25,1.3,1.5,"feather","seat_sit",{}]]},
	"starforge":{"name":"Firework Workshop","words":"Please do not sneeze near the blue ones.","at":"festival","clue":"Behind the last lantern somebody is mixing colors.","sky":["#2A1F4F","#C9567A"],"cake":["#6A4A7A","#3F2C55","#F2C14E"],"floor":"stars","hour":"night","door":["#C9464F","rocket"],"wand":"spark","spots":[
		["rocket","Practice rocket","Three, two, one","launch",1.5,-2.7,0,1.1,1.1,"confetti","cheer",{}],
		["wheel","Sparkler wheel","Spin the sparks","spin",4.0,.9,-25,1.3,.8,"star","twirl",{}]]},
	"musicbox":{"name":"Inside the Music Box","words":"She dances whenever the lid is open. She says it is never open enough.","at":"park","clue":"One tune in the park comes from under the ground.","sky":["#F2A9C4","#FFF3E0"],"cake":["#F9DCE4","#B9785A","#F2C14E"],"floor":"keys","hour":"sunset","door":["#F2C14E","note"],"wand":"melody","spots":[
		["dancer","Dancer's turntable","Dance with her","twirl",1.5,-2.7,0,1.5,1.5,"note","seat_sit",{}],
		["comb","Golden comb","Pluck it","notes",4.0,.9,-25,1.7,.9,"note","dance",{"notes":[4,7,12,11,7,9,5,4,2,4,0]}]]},
	"whale":{"name":"The Polite Whale","words":"Welcome in, says the whale, without opening his mouth too far.","at":"aquarium","clue":"The largest window looks back at you.","sky":["#4A6FA8","#F7C2CC"],"cake":["#F7B8C4","#C97F92","#FFE3E6"],"floor":"tummy","hour":"day","door":["#6C9BD6","whale"],"wand":"whale","spots":[
		["spout","Water spout","Whoosh","lift",1.5,-2.7,0,1.2,1.2,"drop","seat_kick",{}],
		["ribs","Rib xylophone","Play gently","notes",4.0,.9,-25,1.8,.9,"note","clap",{"notes":[0,2,4,7,9,12,9,7,4,2,0]}]]},
	"moonroom":{"name":"The Moon's Bedroom","words":"He works nights, so please whisper.","at":"lighthouse","clue":"Follow the beam the other way, to where it sleeps by day.","sky":["#171C44","#6F6AB8"],"cake":["#F7EBC2","#B9A878","#C9C2F2"],"floor":"craters","hour":"night","door":["#F2D58A","crescent"],"wand":"moon","spots":[
		["cradle","Crescent cradle","Rock to sleep","rock",1.5,-2.7,0,1.6,1.1,"star","seat_sit",{}],
		["mobile","Star mobile","Set it turning","twirl",4.0,.9,0,1.2,1.2,"sparkle","curious",{}]]}
}
# Around each room, as in town_data.gd: tall things, then low ones.
const DECO := {
	"sugarbowl":[["sugarstack #FFFFFF #F7B8C8","lolly #F7B8C8 #FFFFFF","lamp teacup #F2C14E"],["mug #FFE3EC #C98F62","cubes #FFFFFF #F7B8C8","macaron #F7B8C8 #C9E8C2"]],
	"gingerhearth":[["gingertree #7FB07A #FFFFFF","cane #F0566F #FFFFFF","lamp cookie #8A5636"],["loaves #E0A868 #F8E2B8","macaron #F2A65A #8A5636","cubes #F0718F #9BDDAE"]],
	"honeyhall":[["combwall #F2B33D #FFE08A","giant #FFFFFF #F7C948","combwall #FFC94D #FFF1C2"],["honeypots #F2B33D #8A5636","posies #FFFFFF #F7C948","candles #FFF3CF #F2B33D"]],
	"dollhouse":[["blocks #F7B8C8 #8FD6E8","topiary #9CCB92 #F7B8C8","lamp heart #EDC062"],["blocks2 #C9A2E8 #FFD35C","boxes #F7B8C8 #FFFFFF","ball #F0718F #FFE08A"]],
	"buttonbox":[["pins #F0718F #8FD6E8","spooltower #C9A2E8 #F28BA6","pins #FFD35C #9BDDAE"],["spools #8FC0F5 #F28BA6","buttons #F2C14E #C9A2E8","spools #F0718F #9BDDAE"]],
	"popup":[["papertree #9CCB92 #FFF8E6","books #8E7BE0 #F28BA6","papertree #F7B8C8 #FFF8E6"],["bookpile #8FC0F5 #F2C14E","papercloud #FFFFFF #BFE3FA","candles #FFF3DC #F2C14E"]],
	"nighttrain":[["starpole #F2D58A #2F2F66","lamp crescent #8C8AD0","starpole #C9C2F2 #2F2F66"],["trunks #8C6ABF #F2D58A","candles #FFF3DC #F2D58A","milk #C9C2F2 #F2D58A"]],
	"letterattic":[["letterpile #FFF6E6 #E0566A","mailbox #E0566A #FFFFFF","lamp letter #8A5F42"],["parcels #D9A66A #F28BA6","trunks #C68B5C #8FC0F5","bookpile #F2C14E #E0566A"]],
	"undersea":[["coral #FF7F8E #FFC2B8","kelp #7FCBA0 #FFE08A","coral #C9A2E8 #F7B8E0"],["shells #8FE0D8 #F7B8E0","bubbles #DDF6FF #8FC0F5","shells #FFB7A8 #E4D2FF"]],
	"hollow":[["roots #8A6448 #A7D08A","toad #E9394F #FFF3E0","roots #7A5238 #B9D98A"],["toads #C9A2E8 #FFF3E0","ferns #7CC07A #A7DF94","bookpile #C98F62 #9BCB7A"]],
	"raindrop":[["dropstem #7CC6E8 #DDF6FF","reeds #8FBF6A #A9704A","dropstem #A9C8F5 #FFFFFF"],["lilies #7CC98A #FFB7D3","bubbles #DDF6FF #8FC0F5","toads #8FC0F5 #FFFFFF"]],
	"burrow":[["roots #A9744A #B9D98A","carrots #FF9A3D #7CC07A","roots #8A5F42 #A7DF94"],["carrotbox #FF9A3D #7CC07A","pots #E2A97E #F0718F","mug #FFF9F2 #FF9A3D"]],
	"auroraice":[["icespire #BFE3FA #C9C2F2","snowpine #6FA0A8 #8A6448","icespire #9BE8D0 #BFE3FA"],["ice #BFE3FA #FFFFFF","drifts #FFFFFF #DDEBFA","ice #C9C2F2 #FFFFFF"]],
	"jamcellar":[["jamshelf #E9394F #8A5636","wheat #F2D58A #C99A45","jamshelf #8E5BB0 #8A5636"],["berries #E9394F #6FAE62","jars #E9394F #F7B8C8","sacks #F2E2C4 #E9394F"]],
	"craneroom":[["screen #FFFBF0 #A8865A","bamboo #9BCB6A #7FA84F","screen #FFFBF0 #A8865A"],["stones #B4B8A8 #8FC97A","cranes #F7B8C8 #8FC0F5","stonelamp #C4C6BC #FFE08A"]],
	"cloudcastle":[["cloudtower #FFFFFF #F7B8C8","starpole #FFE08A #FFFFFF","cloudtower #FFFFFF #BFD9F7"],["papercloud #FFFFFF #F9DCEA","drifts #FFFFFF #F7B8C8","papercloud #FFFFFF #C9E3FA"]],
	"starforge":[["rockets #F0566F #F2C14E","lanterns #FF9C7A #C9464F","rockets #8FC0F5 #FFE08A"],["powders #F0566F #8FC0F5","candles #FF9FBE #FFE58A","powders #F2C14E #9BDDAE"]],
	"musicbox":[["cylinder #F2C14E #B9785A","lamp note #B9785A","topiary #F7B8C8 #FFFFFF"],["posies #F7B8C8 #F2C14E","gears #F2C14E #E2A97E","gears #E9A4B4 #F2C14E"]],
	"whale":[["ribs #FFF3E6 #F7C2CC","kelp #7FCBA0 #FFE08A","books #6C9BD6 #F7C2CC"],["buoys #F0566F #FFFFFF","bubbles #DDF6FF #8FC0F5","bookpile #8FC0F5 #F7C2CC"]],
	"moonroom":[["starpole #FFE08A #C9C2F2","lamp star #6F6AB8","cloudtower #C9C2F2 #8C8AD0"],["moonrocks #E6D9AE #FFFFFF","candles #FFF3DC #C9C2F2","moonrocks #D9CBA0 #C9C2F2"]]
}

# --- spells -----------------------------------------------------------------
# [name, what it does, glimmers needed, sparkle, its little tune, seconds]
const SPELLS := {
	"float":["Float","Up, like a polite balloon",0,"sky",[0,4,7,12],14.],
	"tiny":["Tiny","Opens tiny doors",0,"sparkle",[12,7,4,0],16.],
	"big":["Big","Big and very proud",0,"star",[0,5,9,12],14.],
	"sparkle":["Sparkle","Stars circle round it",0,"sparkle",[7,9,11,14],14.],
	"rainbow":["Rainbow","All the colors, one by one",0,"confetti",[0,2,4,5,7,9,11,12],16.],
	"spin":["Spin","Round, and a bit dizzy",0,"star",[0,7,0,7,12],9.],
	"bounce":["Bounce","Boing, and boing again",5,"heart",[0,12,0,12],12.],
	"giggle":["Giggle","Gives anything a face",10,"heart",[7,9,7,9,12],15.],
	"bubble":["Bubble","Safe, round and wobbly",16,"bubble",[12,14,16,19],14.],
	"bloom":["Bloom","Flowers at its feet",22,"petal",[0,4,7,11,12],16.],
	"cloud":["Little cloud","With its own rainbow",28,"drop",[9,7,4,2,0],15.],
	"glow":["Glow","Lights up from the inside",34,"star",[4,7,11,16],16.],
	"jelly":["Jelly","Pudding on a train",41,"heart",[0,1,0,1,5],12.],
	"flutter":["Flutter","Butterflies drop by",48,"petal",[7,11,14,11,16],15.],
	"balloons":["Balloons","Three balloons and no plan",55,"confetti",[0,4,7,9,12],14.],
	"gold":["Gold","Shiny, until it is not",62,"star",[0,7,12,16,19],15.],
	"waddle":["Waddle","It grows little boots",70,"star",[0,2,0,2,4,2],13.],
	"dotty":["Dotty","Toadstool polka dots",78,"sky",[12,12,7,7,4],12.],
	"party":["Party","Hat on. Confetti. Go",86,"confetti",[0,0,7,7,9,9,12],14.],
	"dance":["Dance along","Melody joins in",95,"note",[0,4,7,4,9,7,12],12.]
}
static func ready(id:String,glimmers:int)->bool:return glimmers>=SPELLS[id][2]

# --- wands ------------------------------------------------------------------
# id: [name, topper, handle, three colours]. All but the first wait in a room.
const WANDS := {
	"star":["First wand","star","twist",["#F28BA6","#FFD35C","#FFF9F2"]],
	"sugar":["Sugar tongs","candy","pearls",["#FFE3EC","#F7B8C8","#F2C14E"]],
	"ginger":["Cinnamon stick","cookie","stripe",["#A9683A","#FFF9F2","#F0566F"]],
	"honey":["Honey dipper","bee","dipper",["#F2B33D","#8A5636","#FFF1C2"]],
	"ribbon":["Ribbon baton","rose","ribbon",["#F0718F","#FFFFFF","#FFC2D6"]],
	"button":["Needle and button","button","needle",["#DCE4EE","#C9A2E8","#F28BA6"]],
	"story":["Bookmark wand","spellbook","quill",["#8E7BE0","#F2C14E","#FFF8E6"]],
	"midnight":["Midnight signal","crescent","stripe",["#3F3F80","#F2D58A","#C9C2F2"]],
	"letter":["Sealing wax","letter","quill",["#E0566A","#FFF6E6","#F2C14E"]],
	"coral":["Coral twig","shell","branch",["#FF8F9C","#8FE0D8","#FFF3DC"]],
	"acorn":["Oak twig","acorn","branch",["#8A6448","#A7D08A","#F2C14E"]],
	"rain":["Umbrella handle","umbrella","hook",["#7CC6E8","#FFFFFF","#FFD35C"]],
	"carrot":["Carrot top","bunny","carrot",["#FF9A3D","#7CC07A","#FFF9F2"]],
	"aurora":["Aurora icicle","snowflake","icicle",["#BFE3FA","#9BE8D0","#C9C2F2"]],
	"berry":["Berry spoon","strawberry","spoon",["#F7B8C8","#E9394F","#7CC08A"]],
	"crane":["Folded crane","bird","bamboo",["#9BCB6A","#F7B8C8","#FFFBF0"]],
	"cloud":["Cloud on a stick","cloud","twist",["#FFFFFF","#BFD9F7","#F7B8C8"]],
	"spark":["Sparkler","rocket","fringe",["#C9464F","#F2C14E","#8FC0F5"]],
	"melody":["Conductor's baton","note","pearls",["#B9785A","#F2C14E","#F9DCE4"]],
	"whale":["Whale tail","whale","ribbon",["#6C9BD6","#F7C2CC","#FFFFFF"]],
	"moon":["Moon lantern","lantern","hook",["#F2D58A","#8C8AD0","#FFF9F2"]]
}

static func room_of(island:String)->String:
	for id in ROOMS:
		if ROOMS[id].at==island:return id
	return ""
## The room whose wand this is, or nothing for the first one.
static func home_of(wand:String)->String:
	for id in ROOMS:
		if ROOMS[id].wand==wand:return id
	return ""
static func caught(mask:int)->int:
	var n:=0
	for i in GLIMMERS:n+=(mask>>i)&1
	return n
