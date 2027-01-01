extends RefCounted
## The sleepy garden: 20 friends who nod off, 20 chapters that wake them and the
## 20 dreams they are having. Shapes are made by scripts/story_tailor.gd.
const HERE := "sleepygarden"
const STARS := 60 # three in every dream

# The same shape as an island in town_data.gd.
# spot: id, name, what the button says, how it moves, x, z, turn, width, depth, sparkle, what Melody does, extras
const GARDEN := {"name":"The Sleepy Garden","words":"Shh. Somebody yawned here once, and it was catching.","sky":["#8FB6E8","#FFE3EE"],"cake":["#B9DDA0","#A9825C","#FFF6DC"],"floor":"garden","hour":"day","spots":[
	["pip","Pip","Say hello","squash",1.8,-3.9,-16,.4,.4,"sparkle","wave",{}],
	["tuggle","Tuggle","Say hello","rock",3.4,-3.8,-32,.4,.4,"heart","curtsy",{}],
	["bloop","Bloop","Say hello","boing",5.1,-3.7,-44,.4,.4,"drop","hop",{}],
	["ding","The Dings","Ring them","notes",0.4,-3.9,-1,.4,.4,"note","dance",{"notes":[12,7,4,0,4,7,12,12,16,14,12]}],
	["puddle","Mother Puddle","Say hello","bob",5.1,-2.1,-55,.4,.4,"drop","hug_teddy",{}],
	["postie","Postie","Any mail?","ring",2.81,-0.26,125,.4,.4,"heart","read_letter",{}],
	["crumb","Crumb","Smell the oven","squash",-1.09,0.44,125,.4,.4,"crumb","berry_bite",{}],
	["drizzle","Drizzle","Say hello","tip",-2.11,0.44,-125,.4,.4,"drop","umbrella_pop",{}],
	["sunny","Sunny","Say hello","twirl",-4.8,-0.7,70,.4,.4,"star","smell_flower",{}],
	["woolly","Woolly","Pat the hedge","boing",-4.7,0.8,85,.4,.4,"heart","cuddle",{}],
	["whirly","Whirly","Blow","spin",5.2,0.45,-81,.4,.4,"sky","blow_kiss",{}],
	["fiddle","Fiddle","Play it again","notes",2.3,0.72,0,.4,.4,"note","disco",{"notes":[7,9,11,12,11,9,7,4,7,2,4,0]}],
	["patch","Patch","Hold on","lift",-4.7,2.3,102,.4,.4,"confetti","cheer",{}],
	["steep","Steep","Sip","squash",-1.6,1.42,0,.4,.4,"snow","sip_tea",{}],
	["glimmy","Glimmy","Say hello","swing",1.79,-0.26,-125,.4,.4,"star","ta_da",{}],
	["splosh","Splosh","Make a wish","bob",5,3.1,-112,.4,.4,"drop","surprised",{}],
	["hayward","Hayward","Shake paws","rock",3.3,4.3,-136,.4,.4,"crumb","salute",{}],
	["flip","Flip","Say hello, upside down","swing",-4.5,3.9,119,.4,.4,"petal","giggle",{}],
	["nimbus","Nimbus","Say hello","bob",-2.3,4.3,140,.4,.4,"drop","hands_on_hips",{}],
	["yawn","Old Yawn","Hug the tree","squash",-3.5,-3.3,20,3.0,2.4,"petal","group_hug",{}]]}

# friend: [chapter title, how it begins, tasks, the dream, how it ends, what they say later]
# task: [kind, what, how many, words]. "bits" hide in the garden; "spell" goes on the friend.
const CHAPTERS := {
	"pip":["The clock that blew away","Pip is a dandelion clock. Every morning Pip told the garden the time. Then a yawn came by, and all the minutes blew off.",[["bits","minute",4,"Find the 4 minutes that blew away"],["spell","float",1,"Cast Float, so they drift back on"]],"pillow","Puff! Every minute is back in place. Pip looks at all of them at once. It is exactly time to get up.",["It is half past lovely","I am never late. I am a flower","Blow gently, please. That is my Tuesday"]],
	"tuggle":["A kettle with a house on","Tuggle is a snail who lives in a teapot. The tea went cold, so Tuggle went to bed.",[["bits","leaf",3,"Gather 3 tea leaves"],["emote","stir_bowl",1,"Stir the pot for Tuggle"]],"stairs","The lid rattles. Two eyes come up like periscopes. Tuggle sets off at once and will reach the gate by spring.",["I was fast once. It was a Thursday","Milk first, or the shell stains","Come in! Oh. You do not fit"]],
	"bloop":["Who drank the pond?","Bloop the frog has the best pond in the garden. It is milk tea. Somebody let it go flat.",[["bits","pearl",5,"Find 5 pearls that rolled off"],["spell","spin",1,"Cast Spin to stir the bubbles up"]],"milktea","The pond fizzes. Bloop takes a long sip, says one very deep bloop, and hands you the straw.",["Bloop","Half sugar, full frog","A lily pad is only a plate with plans"]],
	"ding":["Three bells, no ding","Big Ding, Middle Ding and Little Ding wake the whole garden. But who wakes the bells?",[["bits","clapper",3,"Find the 3 clappers"],["visit","lighthouse",1,"Ask at the lighthouse how to call far away"]],"blanket","Ding. Ding! DING! Little Ding was the loud one all along.",["Ding?","Ding ding","We had an argument. It was lovely in three parts"]],
	"puddle":["Ten tails and a nap","Mother Puddle counts her ducklings every night. She got to nine and never came back.",[["bits","feather",4,"Pick up 4 soft feathers"],["emote","hug_teddy",1,"Give her a cuddle"]],"ducklings","Ten! She says it out loud, twice, and then counts you as well. That makes eleven.",["Did you wash behind your ears? Both yards of them","Walk in a line, dear. Any line","Eleven. Good"]],
	"postie":["Undelivered","Postie is a mailbox with wings. There is one letter left in the bag, and no name on it.",[["bits","letter",4,"Find 4 letters in the grass"],["visit","post",1,"Ask at the post office"]],"comet","The letter says: To whoever wakes me up. Postie has been carrying it for a hundred years. It is for you.",["Nothing today. But nicely nothing","I know everybody's handwriting. Yours smiles","Wings are for express only"]],
	"crumb":["The oven under the hat","Crumb is a toadstool with an oven in the stalk. No smoke, no smell of buns. This is serious.",[["bits","bun",4,"Find 4 buns that got away"],["snack","",1,"Bring one dish from your pantry"]],"macaron","One sniff and the little door flies open. Crumb bakes forty buns before saying good morning. Good morning is the last bun.",["Mind the door. It is always buns","I am not short. I am a small batch","Butter is a feeling"]],
	"drizzle":["A can with a trunk","Drizzle waters the garden and hums. The flowers have been making do with dew and gossip.",[["bits","drop",5,"Collect 5 drops of dew"],["spell","rainbow",1,"Cast Rainbow for the sprinkler"]],"jelly","A sneeze, a gurgle, and then a rainbow comes out of the trunk. Drizzle looks as surprised as you.",["I never forget a flower","Excuse me. That was my good sneeze","Hum with me. You only need the one note"]],
	"sunny":["Somebody left the sun off","Sunny looks at the sun all day long. Now Sunny looks at the ground, and the sun is a bit hurt.",[["bits","ray",5,"Find 5 golden petals"],["visit","beach",1,"Fetch some sunshine from the beach"]],"pancakes","Up comes the face, round and warm as breakfast. The sun and Sunny both pretend they were not worried.",["Good morning! Is it? It is","I turned my head once. Wonderful. Would do it again","You look well lit"]],
	"woolly":["The hedge that counted itself","Woolly is a sheep and also a hedge. Counting sheep was a mistake. There was only one, and it was very close.",[["bits","wool",4,"Find 4 tufts of leafy wool"],["emote","nose_boop",1,"Boop the nose"]],"sheep","One shake, and leaves go everywhere. Three birds move out and two move in. Woolly does not mind.",["Baa. Rustle","I was cut once. We do not talk about the poodle years","Robins. In my ear. It tickles"]],
	"whirly":["No wind for Whirly","Whirly is a pinwheel who thinks it is a bird. A bird with no wind is only a brooch.",[["bits","vane",4,"Find 4 paper feathers"],["spell","spin",1,"Cast Spin for a good start"]],"paperplane","Round and round and round, and there it goes. Whirly flies exactly one circle. It is the best circle.",["Wheeeee","North is over there. And there. And there","I came. I saw. I spun"]],
	"fiddle":["A tune with a hole in it","Fiddle the cricket knows the Morning Song. All but the middle. He lay down to remember it.",[["bits","note",5,"Find 5 notes that hopped off"],["emote","dance",1,"Dance it for him"]],"piano","That is how it goes! He plays it nine times to be sure. By the seventh the daisies have a dance.",["This one is called Left Knee","I have six legs and no rhythm in two of them","Hush. That was a rest. Rests are music too"]],
	"patch":["The pumpkin who was nearly a balloon","Patch is round, orange and full of ideas. Round and orange is most of a balloon. What is missing?",[["bits","patchwork",4,"Find 4 scraps of cloth"],["spell","float",1,"Cast Float, for practice"]],"balloon","Patch is off the ground. A hand high, but off. From up here you can see all the way to the carrots.",["Do I look lighter?","I can see my house. It is me","Steady! No passengers over one bunny"]],
	"steep":["A robin in the good cup","Steep the robin moved into a teacup for one winter. The winter liked it and stayed.",[["bits","sugar",4,"Find 4 sugar lumps"],["visit","snow",1,"Take the winter back to the snowy hill"]],"teasnow","The last snowflake melts into the saucer. Steep fluffs up, sings one bar and offers you a biscuit.",["Two lumps, one song","My chest is red because I am brave. And jam","It is a nest if you say it is"]],
	"glimmy":["The lantern afraid of the dark","Glimmy is a lantern, and a little afraid of the dark. It went out so the dark could not see it.",[["bits","spark",5,"Catch 5 sparks"],["emote","heart_hands",1,"Tell Glimmy it is all right"]],"fireflies","A glow, as small as a seed. Then all of it. The dark turns out to be rather shy itself.",["The dark and I had tea. It takes it black","I am on. Are you on?","Moths. They mean well"]],
	"splosh":["A whale of a wish","Everyone throws wishes at Splosh the fountain. One was so big that Splosh swallowed it whole and had to lie down.",[["bits","coin",5,"Fish out 5 wishing coins"],["spell","big",1,"Cast Big to make some room"]],"skywhale","Hic! Out it comes. It was a wish for everybody to have a nice day. Well. That explains it.",["Hic","I am mostly plumbing and dreams","Heads or tails? I have both"]],
	"hayward":["Nobody to scare","Hayward is a scarecrow, and has never scared one crow. They bring him hats. He dozed off under nine.",[["bits","button",4,"Find 4 buttons off his coat"],["visit","farm",1,"Ask the farm for fresh straw"]],"lanterns","He stands up, pops two seams and shakes every paw in reach. The crows clap. It is their day too.",["Boo. Sorry. Hello","This hat? A gift. They are all a gift","I am outstanding in my field"]],
	"flip":["The wrong way up","Flip the sloth hangs under the swing and sees everything upside down. Asleep or awake? Hard to say. Ask the eyes.",[["bits","blossom",4,"Find 4 blossoms that fell up"],["emote","giggle",1,"Giggle, the right way up"]],"upside","Both eyes open. It takes an hour. Flip smiles, which from here is a frown, and waves, which is also slow.",["You are upside down. It suits you","Hang on. Hang on. That is all I have","Hurry? I have heard of it"]],
	"nimbus":["A cloud on a string","Nimbus is a very small cloud. Somebody tied it to a fence so it would not get lost. Nimbus cried itself flat.",[["bits","fluff",5,"Find 5 wisps of cloud"],["snack","",1,"Bring one dish from your pantry"]],"raindrops","Nimbus puffs up and lets go of the string. Then Nimbus comes back and holds it. By choice, this time.",["I might rain. Only a little. Only on him","That one looks like a cloud. Oh, it is","I am four years old and I have been to Norway"]],
	"yawn":["The first yawn","Old Yawn is the tree in the middle of it all. One deep, kind, hundred-year yawn, and a whole garden went with it. Nineteen friends are awake. They know the song now.",[["bits","acorn",5,"Gather 5 old acorns"],["visit","forest",1,"Plant one in the forest, as promised"]],"parade","Nineteen voices, one Morning Song. The bark creaks. The branches stretch. Old Yawn opens both eyes, looks at all of you and says: Oh, good. You stayed.",["Sit. I have a hundred years of shade","I dreamed of all of you. You were taller","Yaaa... no. No. I had better not"]]}

# dream: [name, words, how to play, game, sky high, sky low, settings]
# ride: what she sits on. pick, big, bump: what she meets. side: what stands around.
const DREAMS := {
	"pillow":["Pillow Flight","Seat belts are made of blanket.","Drag to steer the pillow","fly","#4B4FA8","#F7B8D8",{"ride":"pillow","pick":["dream_star"],"big":"hoop","bump":["clock"],"side":["thing_cloud","tool_sleepcloud","dream_moonlet"]}],
	"stairs":["Toadstool Stairs","Somebody grew them all the way up.","Drag left and right to land on the caps","hop","#2F6F7A","#CFF2C9",{"pads":["shroompad_0","shroompad_1","shroompad_2"],"pick":["tool_charm_daisy"],"bump":[],"side":["dream_vine","tool_charm_leaf"]}],
	"milktea":["The Milk Tea Sea","The tide is half sugar today.","Hold to rise, let go to sink","swim","#C98F62","#FFF1DC",{"ride":"donut","pick":["dream_sugar"],"bump":["boba"],"rise":true,"side":["dream_straw","dream_icecube"]}],
	"blanket":["Catch a Falling Star","The sky is shaking out its pockets.","Drag to hold the blanket under the stars","catch","#1E2460","#8C7BE0",{"hold":"blanket","pick":["dream_star"],"gold":true,"bump":["sock"],"side":["dream_moonlet","thing_cloud"]}],
	"ducklings":["Ten on the Moon","Small steps, in yellow.","Lead the ducklings to the nest. Mind the hedgehogs","lead","#12173F","#4E55A8",{"friend":["thing_chick"],"nest":"nest","ground":"#A8A2CE","bump":["tool_hedgehog"],"n":10,"side":["dream_crater","dream_moonlet"]}],
	"comet":["Comet Post","Every star has a letter slot.","Fly close to the mailboxes to deliver","fly","#1B1F52","#F08FB0",{"ride":"comet","pick":["dream_letter"],"big":"starbox","mail":true,"bump":["rock"],"side":["dream_moonlet","dream_planet_0","dream_planet_1"]}],
	"macaron":["Macaron Tower","Lunch, but tall.","Hop on. They crumble, so keep going","hop","#E87FA6","#FFF0D9",{"pads":["macpad_0","macpad_1","macpad_2"],"crumble":true,"pick":["tool_charm_strawberry"],"bump":[],"side":["tool_sweettree_0","tool_sweettree_2"]}],
	"jelly":["Jelly Ballroom","They dance by appointment.","Hold to rise, let go to sink. The jellies bob","swim","#25408F","#9BE0E8",{"ride":"bubble","pick":["tool_charm_heart"],"bump":["jelly_0","jelly_1"],"bob":true,"side":["dream_coral","dream_weed"]}],
	"pancakes":["Pancake Weather","Mostly golden, with syrup later.","Stack ten. A fork eats the stack","catch","#F29A4B","#FFF3CF",{"hold":"plate","pick":["dream_pancake"],"stack":10,"bump":["fork"],"side":["dream_syrup","thing_cloud"]}],
	"sheep":["Hedge Your Sheep","They go the other way. Any other way.","Walk behind the sheep and steer them into the pen","herd","#7FB8E8","#FDF3D8",{"friend":["hedgesheep"],"nest":"pen","ground":"#A9D88F","bump":[],"n":8,"side":["tool_sweettree_1","dream_haybale"]}],
	"paperplane":["Folded and Gone","The wind has read this page already.","Drag to steer. The wind pushes back","fly","#6FB2E8","#FFFBEF",{"ride":"paperplane","pick":["dream_crane"],"big":"hoop","wind":true,"bump":["grump"],"side":["thing_cloud","dream_papertree"]}],
	"piano":["Stairs in C","Each step is the next note.","Land on the keys to play the tune","hop","#3A2A66","#F7C6DD",{"pads":["keypad_0","keypad_1"],"notes":true,"pick":["dream_quaver"],"bump":[],"side":["dream_gramophone","dream_moonlet"]}],
	"balloon":["Nearly a Balloon","Mind the chimneys.","Hold to rise, let go to sink","swim","#F2A65A","#FFE3EE",{"ride":"pumpkin","pick":["tool_charm_leaf"],"bump":["kite"],"roofs":true,"side":["tool_cabin_0","tool_cabin_1","tool_cabin_2"]}],
	"teasnow":["It Snows in Teacups","Catch only what is ordered.","Catch the one over her head","catch","#7FA9D8","#F3F8FF",{"hold":"teacup","pick":["dream_flake","dream_marsh","dream_mint"],"order":true,"bump":[],"side":["tool_snowpine","tool_teacup"]}],
	"fireflies":["The Dark Is Shy","It only wants to be asked.","Find the fireflies. Each one makes more light","lead","#05071C","#141A40",{"friend":["firefly"],"nest":"lantern","ground":"#2B3A55","dark":true,"bump":[],"n":12,"side":["dream_shynight","tool_shroom"]}],
	"skywhale":["Wishes, Express","The whale knows the way. Roughly.","Drag to steer. The hoops are dancing","fly","#2C5FA8","#FFD9C2",{"ride":"whale","pick":["tool_faircoin"],"big":"hoop","sway":true,"bump":["grump"],"side":["thing_cloud","dream_fishcloud"]}],
	"lanterns":["Up the Lantern Festival","All the crows are holding one.","The lanterns drift. Land on them","hop","#2A1F55","#F58F6C",{"pads":["lamppad_0","lamppad_1","lamppad_2"],"drift":true,"pick":["dream_hat"],"bump":[],"side":["thing_lantern","tool_charm_moon"]}],
	"upside":["The Garden Overhead","Fall up. It is quicker.","Tap to turn the world over","swim","#B98BD8","#D6F2D0",{"ride":"parasol","flip":true,"pick":["tool_charm_blossom"],"bump":["pot"],"side":["dream_bush"]}],
	"raindrops":["Rain in Four Parts","Nimbus wrote it. Be nice.","Catch the drops. They play the song","catch","#5B6FA8","#DDEBFA",{"hold":"brolly","pick":["dream_drop_0","dream_drop_1","dream_drop_2","dream_drop_3"],"song":true,"bump":["zap"],"side":["thing_cloud","thing_puddle"]}],
	"parade":["The Morning Parade","Everyone you woke, in one long line.","Fetch each friend, then lead them to the tree","lead","#F58FA8","#FFF0B8",{"friend":[],"nest":"bigtree","ground":"#B9DDA0","bump":[],"n":19,"side":["tool_sweettree_0","tool_racearch"]}]}
# The Morning Song, in half steps. Every friend brings one note.
const SONG := [0,4,7,12,11,7,9,7,5,9,12,16,14,12,7,9,11,14,12,12]
const PIECES := ["star","letter","pillow","comet","paperplane","whale","donut","bubble","pumpkin","parasol","blanket","plate","teacup","brolly","hoop","starbox","gate","clock","sock","rock","grump","fork","zap","kite","pot","boba","jelly_0","jelly_1",
	"shroompad_0","shroompad_1","shroompad_2","macpad_0","macpad_1","macpad_2","keypad_0","keypad_1","lamppad_0","lamppad_1","lamppad_2","nest","pen","lantern","bigtree","firefly","hedgesheep",
	"moonlet","vine","sugar","straw","icecube","crater","planet_0","planet_1","coral","weed","pancake","syrup","haybale","crane","papertree","quaver","gramophone","flake","marsh","mint","shynight","fishcloud","hat","bush","drop_0","drop_1","drop_2","drop_3"]

static func friends()->Array:return CHAPTERS.keys()
static func row(id:String)->Array:
	for r in GARDEN.spots:
		if r[0]==id:return r
	return []
static func dreamer(dream:String)->String:
	for id in CHAPTERS:
		if CHAPTERS[id][3]==dream:return id
	return ""
