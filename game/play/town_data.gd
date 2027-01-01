extends RefCounted
## The little town: 20 cake islands, the 60 neighbors who live on them and the
## 300 things to find. Pictures and shapes are made by scripts/town_tailor.gd.
const Magic := preload("res://play/magic_data.gd")
const FINDS := preload("res://play/town_finds.gd").FINDS
const GROUPS := {"town":"Town","nature":"Nature","special":"Special"}
const SIZE := 3.0 # how much bigger than a room, on every side

# Each thing to use: [id, name, button, how it moves, x, z, turn, width, depth,
#   sparkle, Melody's move, extra: a treat (once a day), notes, or a place to slide to]
const PLACES := {
	"cafe":{"name":"Cinnamon Cup Cafe","words":"The house is a teacup. The roof smells of cinnamon.","group":"town","sky":["#FFD9C2","#FFF3E2"],"cake":["#FBE9D2","#C98F62","#FFF7EA"],"sound":"birds","spots":[
		["machine","Steam machine","Pull the lever","squash",1.1,-3.1,0,1.3,.8,"bubble","stir_bowl",{"dish":"matcha_latte"}],
		["cup","Spinning teacup","Hop in","twirl",3.9,.9,-20,1.3,1.3,"heart","seat_sit",{}],
		["table","Parasol table","Sit for tea","sit",-.6,1.5,20,1.1,1.1,"heart","seat_tea",{}],
		["dome","Cake dome","Peek inside","pop",4.2,-2.6,-30,.9,.9,"crumb","berry_bite",{"dish":"shortcake"}]]},
	"bakery":{"name":"Rolling Pin Bakery","words":"A loaf you can live in, with a croissant on top.","group":"town","sky":["#FFE0B0","#FFF6DF"],"cake":["#F8E2B8","#B97A46","#FFF4DC"],"sound":"birds","spots":[
		["oven","Brick oven","Open the door","pop",1.6,-3.0,0,1.4,1.0,"crumb","clap",{"dish":"melon_bread"}],
		["sack","Flour sack","Bounce","boing",3.9,1.2,0,1.2,1.2,"snow","seat_boing",{}],
		["pretzel","Pretzel swing","Swing","swing",-1.0,1.6,0,1.7,.8,"crumb","seat_swing",{}],
		["pin","Rolling pin","Give it a roll","spin",4.4,-2.4,-25,1.3,.7,"star","ta_da",{"axis":"x"}]]},
	"flowers":{"name":"Petal Market","words":"Every stall is still growing.","group":"town","sky":["#FFCFE0","#FFF2F4"],"cake":["#CDE7B0","#A97B58","#F9E4EC"],"sound":"birds","spots":[
		["cart","Flower cart","Smell them all","squash",1.4,-2.7,-8,1.7,.9,"petal","smell_flower",{}],
		["can","Watering can fountain","Tip it","tip",4.3,.6,-40,1.2,1.0,"drop","curious",{}],
		["tulip","Tulip chair","Curl up","sit",-.8,1.8,25,1.1,1.1,"petal","seat_kick",{}],
		["wheel","Bouquet wheel","Spin for luck","spin",4.3,-2.9,-30,1.1,.7,"petal","cheer",{}]]},
	"toyshop":{"name":"Tumble Toy Shop","words":"Nobody has ever left without playing first.","group":"town","sky":["#BFE3FA","#FFF5D9"],"cake":["#FFE3A6","#E8899E","#FFFFFF"],"sound":"birds","spots":[
		["horse","Rocking pony","Giddy up","rock",3.9,1.1,-35,.9,1.4,"star","seat_ride",{}],
		["jack","Jack in the box","Wind it up","pop",1.2,-2.8,0,.9,.9,"confetti","surprised",{}],
		["train","Toy train","All aboard","orbit",-.4,1.4,0,.0,.0,"star","seat_sit",{"r":1.25}],
		["chimes","Giant xylophone","Play it","notes",4.1,-2.6,-30,1.6,.9,"note","dance",{"notes":[0,4,7,12,7,9,5,4,2,0]}]]},
	"boutique":{"name":"Bow and Button Boutique","words":"Three hat boxes tall, tied with one ribbon.","group":"town","sky":["#E9CFF4","#FFF0F6"],"cake":["#F6DCE8","#B98BC0","#FFFFFF"],"sound":"birds","spots":[
		["mirror","Magic mirror","Do a twirl","squash",1.3,-3.1,0,1.1,.6,"sparkle","twirl",{}],
		["form","Dress on a stand","Spin the dress","spin",4.2,-2.4,-30,.9,.9,"sparkle","heart_hands",{"axis":"y"}],
		["scent","Perfume bottle","Squeeze the puff","squash",4.2,1.2,-20,.9,.8,"petal","blow_kiss",{}],
		["pouf","Button pouf","Bounce","boing",-.8,1.6,0,1.2,1.2,"heart","seat_boing",{}]]},
	"library":{"name":"Turn-a-Page Library","words":"The roof is an open book. It reads itself at night.","group":"town","sky":["#CFD8F3","#F8EFE0"],"cake":["#E6D9BE","#7F6A9A","#F7F0E0"],"sound":"birds","spots":[
		["globe","Story globe","Spin the world","spin",1.3,-2.9,0,1.0,.9,"star","curious",{"axis":"y"}],
		["stack","Book stack seat","Read a while","sit",-.9,1.6,20,1.1,1.0,"note","seat_chat",{}],
		["owl","Owl lamp","Ask for a story","squash",4.3,-2.5,-30,.8,.8,"sparkle","listening",{"story":true}],
		["slide","Bookmark slide","Whee","slide",3.8,1.0,0,1.1,2.2,"star","seat_sit",{"from":[0,1.32,-.80],"to":[0,.24,1.0]}]]},
	"station":{"name":"Marshmallow Station","words":"The train is never late. It is always just in time for you.","group":"town","sky":["#BFD9F2","#FFF0DC"],"cake":["#E9DCC8","#8C7A86","#FFF9EE"],"sound":"birds","spots":[
		["engine","Puff the engine","Ride along","shuttle",-.6,-2.7,90,1.3,2.0,"snow","seat_sit",{"r":1.9}],
		["bell","Station bell","Ring it","ring",3.9,-2.6,-20,.7,.7,"note","salute",{"notes":[7,12]}],
		["trolley","Suitcase trolley","Bounce on top","boing",3.9,1.2,-25,1.4,1.0,"star","seat_boing",{}],
		["booth","Ticket booth","Take a ticket","pop",-1.2,1.6,20,1.1,.9,"confetti","nod_yes",{"story":true}]]},
	"post":{"name":"Paper Heart Post","words":"Letters come in as whispers and go out as hugs.","group":"town","sky":["#FFD0CB","#FFF5EA"],"cake":["#F7E4D3","#D06A74","#FFFFFF"],"sound":"birds","spots":[
		["stamp","Stamp stomper","Stomp","squash",1.4,-2.8,0,1.0,.9,"heart","jumping_jacks",{}],
		["parcels","Parcel pile","Open one","pop",4.2,-2.5,-30,1.3,1.0,"confetti","open_gift",{"dish":"heart_cookies"}],
		["plane","Paper plane launcher","Send it up","launch",4.0,1.2,-25,1.0,1.0,"sky","paper_plane",{}],
		["slide","Letter slide","Post yourself","slide",-.9,1.2,0,1.1,2.2,"heart","seat_sit",{"from":[0,1.32,-.80],"to":[0,.24,1.0]}]]},
	"beach":{"name":"Sugar Sand Beach","words":"The sea is lemonade. The sand is sugar. Mostly.","group":"nature","sky":["#9FDDF2","#FFF3D8"],"cake":["#FBE6BC","#E6B87A","#BFEBEF"],"sound":"birds","spots":[
		["castle","Sandcastle","Pat it","squash",1.3,-2.3,-10,1.8,1.4,"crumb","ta_da",{}],
		["duck","Duck float","Float about","bob",4.1,-2.6,-30,1.3,1.3,"drop","seat_sit",{}],
		["hammock","Palm hammock","Lie down","swing",3.9,1.3,0,2.0,.8,"leaf","seat_hammock",{}],
		["clam","Singing clam","Open wide","notes",-.9,1.8,20,1.1,.9,"bubble","sip_tea",{"notes":[12,9,7,4,7,9,12]}]]},
	"forest":{"name":"Hollow Oak Forest","words":"The oldest tree has a door, a bell and very good manners.","group":"nature","sky":["#BFE3C0","#F3F4D6"],"cake":["#A9CF8A","#8A6448","#D8EBB8"],"sound":"birds","spots":[
		["cap","Toadstool","Bounce","boing",3.9,1.1,0,1.2,1.2,"star","seat_boing",{}],
		["swing","Vine swing","Swing","swing",-1.0,1.6,0,1.7,.8,"leaf","seat_swing",{}],
		["drum","Acorn drums","Tap a tune","notes",1.5,-2.6,0,1.4,.8,"note","happy_feet",{"notes":[0,0,7,5,0,0,9,7]}],
		["door","Squirrel's door","Knock knock","pop",4.4,-2.7,-35,.9,.9,"leaf","peekaboo",{"story":true}]]},
	"lake":{"name":"Lily Pad Lake","words":"The frogs practise every evening. They are getting better.","group":"nature","sky":["#A9DFE6","#EFF8EE"],"cake":["#B9DDA2","#6E9C8E","#DDF1D9"],"sound":"birds","spots":[
		["swan","Swan boat","Glide","orbit",1.6,-2.2,0,.0,.0,"drop","seat_sit",{"r":1.25,"water":true}],
		["pad","Lily pad","Hop hop","boing",4.3,1.2,0,1.3,1.3,"drop","seat_boing",{}],
		["choir","Frog choir","Conduct","notes",4.6,-2.9,-35,1.2,.8,"note","magic_wand",{"notes":[0,5,0,5,9,7,5,2,0]}],
		["pier","Little pier","Dangle your feet","sit",-1.2,1.4,30,1.0,1.4,"drop","seat_kick",{}]]},
	"meadow":{"name":"Windmill Meadow","words":"The wind here has a favourite song.","group":"nature","sky":["#A8D8F8","#FFF9DF"],"cake":["#BFE08E","#9C7B4E","#F3F3B8"],"sound":"birds","spots":[
		["puff","Giant dandelion","Blow","launch",1.5,-2.5,0,.7,.7,"snow","blow_kiss",{}],
		["sheep","Cloud sheep","Cuddle","squash",4.0,1.1,-40,1.2,1.2,"heart","hug_teddy",{}],
		["picnic","Picnic blanket","Sit down","sit",-.9,1.6,15,1.6,1.4,"crumb","seat_tea",{"dish":"sandwich"}],
		["kite","Heart kite","Let it fly","launch",4.4,-2.6,-20,.6,.6,"sky","cheer",{}]]},
	"snow":{"name":"Powder Sugar Hill","words":"It snows sideways, upwards and on request.","group":"nature","sky":["#BFD6F2","#F6F4FF"],"cake":["#FBFDFF","#A9BFDD","#E4F0FF"],"sound":"","weather":"snow","spots":[
		["sled","Sled run","Zoom","slide",1.5,-2.0,20,1.4,2.8,"snow","seat_sit",{"from":[0,1.32,-1.1],"to":[0,.24,1.3]}],
		["snowman","Snow bunny","Pat its nose","squash",4.3,-2.6,-30,1.1,1.0,"snow","nose_boop",{}],
		["kettle","Cocoa kettle","Pour a cup","tip",4.1,1.2,-25,1.0,.9,"bubble","sip_tea",{"dish":"hot_cocoa"}],
		["ice","Snowflake spinner","Spin on the ice","twirl",-1.0,1.6,0,1.5,1.5,"snow","seat_sit",{}]]},
	"farm":{"name":"Berry Good Farm","words":"The barn grew from a very ambitious strawberry.","group":"nature","sky":["#BDE4F4","#FFF2D6"],"cake":["#D5C08A","#8E5B3F","#CFE6A2"],"sound":"birds","spots":[
		["tractor","Berry tractor","Drive","orbit",-.4,1.3,0,.0,.0,"leaf","seat_ride",{"r":1.3}],
		["jam","Jam pot","Stir","squash",1.5,-2.8,0,1.1,1.1,"heart","stir_bowl",{"dish":"berry_tart"}],
		["crow","Dancing scarecrow","Dance along","ring",4.4,-2.5,-30,.8,.7,"note","disco",{"notes":[0,4,7,4,9,7,4,0]}],
		["basket","Berry basket","Jump in","boing",4.0,1.2,0,1.3,1.3,"petal","seat_boing",{}]]},
	"bamboo":{"name":"Whispering Bamboo","words":"Listen. The bamboo is telling a very small joke.","group":"nature","sky":["#C7E6D2","#FBF6DF"],"cake":["#D8DDB0","#7E8B5C","#F2EFD0"],"sound":"birds","weather":"breeze","spots":[
		["tipper","Water bamboo","Wait for the tok","tip",1.6,-2.6,0,1.2,.9,"drop","listening",{}],
		["gong","Moon gong","Bong","ring",4.3,-2.6,-30,1.2,.6,"note","curtsy",{"notes":[-12]}],
		["panda","Panda rocker","Rock","rock",4.0,1.2,-30,1.0,1.2,"leaf","seat_ride",{}],
		["mat","Tea mat","Breathe","sit",-.9,1.6,20,1.3,1.2,"petal","seat_sit_floor",{"dish":"rose_tea"}]]},
	"spring":{"name":"Peach Cloud Hot Spring","words":"Leave your worries in the little basket. They will be folded.","group":"nature","sky":["#F6CFC8","#FFF1E4"],"cake":["#E7D6C4","#9A8076","#F9E8DC"],"sound":"","spots":[
		["bath","Peach bath","Soak","sit",1.6,-2.3,0,2.2,1.8,"bubble","seat_bath",{}],
		["bucket","Splash bucket","Pull the rope","tip",4.4,-2.6,-30,.9,.9,"drop","surprised",{}],
		["milk","Milk stand","Pick a bottle","pop",4.1,1.2,-25,1.1,.8,"heart","sip_tea",{"dish":"strawberry_milk"}],
		["paw","Paw massager","Pat pat pat","boing",-1.0,1.7,15,1.1,1.1,"heart","seat_boing",{}]]},
	"festival":{"name":"Thousand Lantern Night","words":"It is always the best part of the evening here.","group":"special","sky":["#3B3A78","#A06BA8"],"cake":["#8C7FB8","#5B4A85","#F2C77E"],"sound":"crickets","hour":"night","weather":"fireflies","spots":[
		["drum","Big festival drum","Boom","notes",1.4,-2.6,0,1.2,1.0,"star","drumroll",{"notes":[-12,-12,-5,-12,-12,-7,-12]}],
		["fish","Goldfish pool","Scoop","squash",4.0,1.1,-20,1.4,1.1,"drop","curious",{}],
		["candy","Cotton candy stall","Spin some sugar","spin",4.3,-2.8,-30,1.2,.9,"petal","clap",{"axis":"y","dish":"dango"}],
		["wish","Sky lantern","Make a wish","launch",-.9,1.7,0,.8,.8,"sparkle","heart_hands",{}]]},
	"park":{"name":"Whirligig Fun Park","words":"Screaming politely is encouraged.","group":"special","sky":["#A9D4FF","#FFE4EE"],"cake":["#FFD3DE","#7FB8E0","#FFF6C8"],"sound":"birds","spots":[
		["wheel","Ferris wheel","Ride up high","wheel",1.2,-3.3,0,2.4,1.0,"star","seat_sit",{}],
		["carousel","Swan carousel","Round we go","twirl",4.0,1.2,0,1.9,1.9,"heart","seat_ride",{}],
		["hammer","Strength tester","Whack","launch",4.6,-2.6,-30,.8,.7,"confetti","victory",{}],
		["balloons","Balloon bunch","Hold tight","lift",-1.1,1.7,0,.8,.8,"sky","seat_sit",{}]]},
	"aquarium":{"name":"Moon Whale Aquarium","words":"The whale is the building. She hums when it rains.","group":"special","sky":["#7FB4E6","#DFF3FA"],"cake":["#BFE0EA","#5B7FB8","#EAF8FA"],"sound":"","spots":[
		["jelly","Jellyfish lamp","Tap the glass","squash",1.5,-2.8,0,.9,.9,"bubble","daydream",{}],
		["bubbler","Bubble maker","Turn the crank","spin",4.4,-2.6,-30,1.0,.8,"bubble","blow_bubbles",{}],
		["seal","Juggling seal","Throw the ball","launch",4.1,1.2,-30,1.1,1.0,"drop","clap",{}],
		["sub","Pocket submarine","Dive and rise","lift",-1.0,1.6,20,1.3,1.0,"bubble","seat_sit",{}]]},
	"lighthouse":{"name":"Goodnight Lighthouse","words":"It says goodnight to every boat by name.","group":"special","sky":["#5F6FB4","#FFC9A8"],"cake":["#C9D8B0","#7A7F9C","#F5EFD8"],"sound":"crickets","hour":"sunset","spots":[
		["scope","Star telescope","Look up","tip",1.6,-2.6,-10,.9,1.0,"star","ta_da",{"story":true}],
		["horn","Seashell horn","Toot","notes",4.4,-2.5,-30,1.0,.8,"note","blow_kiss",{"notes":[-5,-5,2]}],
		["helm","Ship's wheel","Steer the island","spin",4.1,1.1,-25,.9,.7,"star","salute",{}],
		["boat","Rowing boat","Rock on the waves","rock",-1.0,1.6,60,1.0,1.7,"drop","seat_ride",{}]]}
}

# How each kind of neighbor feels and talks: [mood, idles, hello, thanks, so-so, chatter]
const HEARTS := {
	"sweet":["happy",["gentle_sway","cuddle"],["Oh, it's you! My day just got better","I was hoping you would come by"],["For me? I'm going to keep it on my pillow","You remembered! I might cry a bit"],["Thank you, sweet bean"],["Did you eat today? Really eat?","I baked something and it only fell once","Your ears look extra soft"]],
	"shy":["shy",["shy","tiptoe_peek"],["Oh. Um. Hi","I practised saying hello. Hello!"],["You... you noticed that I like these?","I don't know where to look. Thank you"],["That's very kind"],["I like standing next to you. It's quiet","If I wave small, it still counts","I wrote you a note, but it's still shy"]],
	"bouncy":["excited",["toe_tap","heel_rock"],["You're here you're here you're here!","Race you to that tree! I won!"],["YES! This is the best thing in my whole paws!","I'm going to run around with it!"],["Ooh, a thing! Thank you!"],["I drank two cocoas and now I can hear colours","Bet you can't hop ten times. Bet I can","My shoes are fast today"]],
	"dreamy":["calm",["daydream","humming"],["Oh, hello. I was a cloud a moment ago","You walked right out of my dream"],["It looks just like the one in my dream","I shall name it after the moon"],["How lovely. It feels like a Tuesday"],["Do you think stars get ticklish?","I counted the wind. There were four","Sometimes I hear the island yawn"]],
	"sassy":["happy",["weight_shift","hood_adjust"],["Finally. I almost had to have fun alone","Look who has taste in islands"],["Well, well. Someone has excellent taste","Fine. You are my favourite. Tell no one"],["It's not me, but I'll make it work"],["This bow? Oh, just my everyday sparkle","I don't gossip. But sit down","I would lend you my walk, but it's one of a kind"]],
	"clever":["neutral",["ear_twitch","reading"],["Ah, a visitor. Statistically, my favourite one","Good timing. I need someone to hold this idea"],["Remarkable! I must draw a diagram of my joy","You studied what I like. I am impressed"],["Interesting. I'll look it up"],["Did you know a cup of tea has a tiny weather?","I made a list of my lists","If you hop at noon, your shadow gets lonely"]],
	"sleepy":["sleepy",["sleepy","stretching"],["Mmm? Oh. Good morning. Or evening","I saved you half of my nap"],["So soft. I'll dream about it","This is worth staying awake for"],["Thank you. Yawn. Sorry"],["I found the best spot for a nap. It's here","Five more minutes means five more minutes","My pillow says hello"]],
	"brave":["happy",["look_around","hands_behind"],["Friend! Any dragons on the way?","The island is safe. I checked twice"],["A treasure worthy of a hero! Me!","I'll guard this with my whole tail"],["A fine offering, brave friend"],["I climbed something today. It was a chair","I'm not scared of thunder. Thunder and I talked","One day I'll sail around the whole cake"]],
	"silly":["excited",["wing_flutter","heel_rock"],["Knock knock! It's me! I'm already here!","Quick, act like a teapot!"],["I'm going to wear it as a hat!","My giggle fell out! Thank you!"],["I will teach it to dance"],["What do you call a bun with jam? Lunch!","I tried to high five a cloud","I can do an impression of soup. Ready? ... That was it"]],
	"gentle":["calm",["tummy_breathe","listening"],["Welcome, dear one. Rest your paws","There you are. The kettle felt it"],["You have such a careful heart","I'll keep it where the light falls"],["Every gift is a small lamp"],["Slow is a perfectly good speed","I listened to the grass today. It's doing well","You may be quiet here. I like your quiet too"]]
}

# id: [nickname, heart, place, favourite treat, birthday, three own lines, a secret for good friends]
const NEIGHBORS := {
	"atelier_37":["Peaches","sassy","cafe","peach_tea","06-14",["I can draw a bunny in your foam. Two, if you tip in hugs","The secret is one extra stir. And flair","No, we don't do small cups. We do happy cups"],"I named a drink after you. It's the sweetest one"],
	"atelier_22":["Milkie","sweet","cafe","strawberry_milk","02-22",["Pink milk makes pink cheeks. It's science","I put a berry on everything. Even the bill","Sit, sit! The cushions are warm"],"I keep your cup on the top shelf, where I can see it"],
	"atelier_07":["Camellia","gentle","cafe","rose_tea","04-03",["Good tea waits for no one, but it will wait for you","I water the garden first, then the guests","Three minutes. Not two. Not four"],"This teapot was my gran's. It pours better when you're near"],
	"atelier_02":["Almond","sweet","bakery","croissant","10-17",["Butter first, worries later","This dough and I have an understanding","The first one out of the oven is always for a friend"],"I used to be scared of ovens. Then I baked for you"],
	"atelier_32":["Macarena","sassy","bakery","macarons","03-20",["Smooth tops, frilly feet. Like me","A macaron is a tiny sandwich with dreams","I rejected eleven today. They were delicious"],"My first macaron looked like a sock. I still have it"],
	"atelier_31":["Creamy","shy","bakery","cream_puff","05-08",["I only came for one bun. That was this morning","There is cream on my nose, isn't there","I like the corner table. It hugs you"],"I come here because it smells like being little"],
	"atelier_28":["Posy","gentle","flowers","honey_lemonade","04-21",["Every flower means something. This one means hello","I talk to the buds so they open brave","Yellow for friends, pink for best friends"],"I grew one flower that only opens when you laugh"],
	"atelier_18":["Rosaline","sassy","flowers","berry_tart","06-01",["A princess can carry her own buckets. Watch","My thorns are only for show","I rule this rose and that one. The third is free"],"I gave my crown a day off, to be just your friend"],
	"atelier_21":["Gingham","bouncy","flowers","sandwich","07-09",["I brought a blanket! And a spare blanket!","Ants are guests too, just small","Squares are the happiest pattern"],"My basket always has room for one more. That's your spot"],
	"atelier_50":["Voxie","clever","toyshop","waffle","09-15",["Everything is made of cubes if you squint","I built a cat. It's mostly corners","One more block and it touches the sun"],"I left one block out of my castle, so you can finish it"],
	"atelier_54":["Vinnie","bouncy","toyshop","jelly","08-08",["Shiny today! I polished my ears!","Knock on my hat. It goes tok!","I never leave the box closed"],"I was the last toy on the shelf once. Then you waved"],
	"atelier_53":["Clay","gentle","toyshop","mochi","11-02",["If I get dented, I just become new","I shaped a tiny you. The ears took all day","Thumbprints are signatures"],"The clay remembers every hug. So do I"],
	"atelier_45":["Satine","sassy","boutique","parfait","02-14",["Ribbons should swish when you leave","I sleep in curlers. For my bow","Stand up tall. There. Magnificent"],"I tied this bow the day we met. I never undid it"],
	"atelier_06":["Pirouette","dreamy","boutique","macarons","12-12",["I am always a little bit dancing","My slippers know the way home","One, two, and float"],"I trip a lot when nobody looks. You can look"],
	"atelier_35":["Aria","shy","boutique","rose_tea","10-05",["I sing best to mirrors. And to you","Do you hear that? It's my sleeve sparkling","I hum when I'm nervous. Hmm hmm hmm"],"I wrote a song. The chorus is just your name"],
	"atelier_27":["Paige","clever","library","matcha_latte","09-08",["Shh. The books are having a meeting","I read the ending first, in case it needs help","Overdue? Bring it back with a cookie"],"There's a book here with a rabbit just like you. I hid it, so it's ours"],
	"atelier_38":["Lavinia","dreamy","library","moon_milk","07-28",["Lavender between the pages keeps the story sleepy","I shelve books by how they feel","This one smells like rain"],"I write tiny poems on bookmarks and set them free"],
	"atelier_01":["Storie","sweet","library","hot_cocoa","01-01",["Once upon a time, you walked in","Every chapter should have a snack","I save the good words in a jar"],"If I were a book, you'd be on every page"],
	"atelier_23":["Memo","clever","station","onigiri","04-01",["I have a timetable for my timetable","Pencils sharp, ears straight, off we go","I put a sticker on every good day. I need more stickers"],"I missed a train on purpose once, to talk to you longer"],
	"atelier_13":["Pop","bouncy","station","boba_tea","08-19",["These shoes have never touched a boring street","Catch! It's a gummy. It's always a gummy","Next stop: everywhere!"],"I act loud. But I kept every ticket from our days"],
	"atelier_44":["Cordy","gentle","station","pumpkin_pie","11-11",["I knit while I wait. This scarf is two hours long","Pockets are proof that someone loves you","The late train has the best sunset"],"I knitted you into the row of hearts. Third from the left"],
	"atelier_08":["Pippa","brave","post","sandwich","10-09",["Neither rain nor puddles nor very big ducks!","I carried a letter to a snail once. He's still reading","Stamp, stomp, sent!"],"I read no one's letters. But I hugged yours"],
	"atelier_58":["Stickie","silly","post","donut","03-03",["I put a sticker on a sticker on a sticker!","You have something on your back. It's a star. I put it there","Peel slowly. Enjoy it"],"My scrapbook has forty pages. You're on thirty-nine"],
	"atelier_57":["Crane","shy","post","dango","05-05",["I fold my feelings into birds","Careful, I crease","A square can be anything, if it's patient"],"I folded a thousand cranes. I wished for a friend. Hi"],
	"atelier_14":["Pearlie","dreamy","beach","melon_soda","06-08",["The tide brought me a button and a compliment","I comb my hair with the moon's reflection","Shells are how the sea says keep in touch"],"I told the sea about you. That's why it waves"],
	"atelier_25":["Skipper","brave","beach","blueberry_float","07-20",["All paws on deck!","I can tie nine knots and untie seven","My ship is that log. She's fast"],"I get seasick. A captain never tells. I'm telling you"],
	"atelier_33":["Minty","bouncy","beach","ice_cream","08-01",["Beep beep! No brakes!","Sand in my wheels, wind in my ears!","I can do a spin and a half. The half is hard"],"I fall a lot at sunrise, so I look cool by noon"],
	"atelier_19":["Morel","clever","forest","tomato_soup","10-23",["Red with dots: look. Brown with a hat: also look","I know thirty mushrooms by their first names","Walk softly, the moss is thinking"],"I know a spot where they glow. I'll only show you"],
	"atelier_12":["Hexie","silly","forest","pumpkin_pie","10-31",["I turned a frog into a frog. He was thrilled","My broom is ticklish, so we fly in giggles","Abraca... I forgot the rest. Dabra?"],"My best spell is just tea and listening"],
	"atelier_42":["Felicity","gentle","forest","apple_pie","11-24",["I sew leaves back on, when they ask","A blanket stitch can fix most days","Feel this. No, really feel it"],"I patched my heart with a green scrap. It matches you"],
	"atelier_05":["Puddles","bouncy","lake","melon_bread","05-19",["Splash first, ask later!","That puddle is two boots deep. I measured with me","Rain is just the sky playing"],"When I'm sad I look for a puddle. You're in it, waving"],
	"atelier_51":["Aqua","dreamy","lake","peach_tea","03-28",["I ran a little at the edges today","The lake let me borrow its blue","If I cry, I get prettier. It's handy"],"I painted our friendship. It took all the warm colours"],
	"atelier_56":["Sugar","shy","lake","pudding","12-03",["Please hug me gently. But do hug me","I go clink when I'm happy","I have one tiny crack. It lets the light in"],"I was kept on a high shelf. I like the grass more"],
	"atelier_03":["Daisy","sweet","meadow","honey_lemonade","05-01",["He loves me, he loves me not, he loves lunch","I braid the grass so it feels fancy","The bees know my name!"],"I saved the last petal. It said yes, be friends"],
	"atelier_36":["Teddie","sleepy","meadow","bear_curry","09-09",["Picnics are just naps with sandwiches","My bear says you're nice. He's never wrong","The sun is a big yellow blanket"],"My bear has a bear. Nobody knows. Now you do"],
	"atelier_11":["Cumulie","gentle","meadow","cream_puff","08-26",["I left my cloud over there. It's shy","From up high, every home looks like a crumb","Feathers fall when I laugh. Sorry about that"],"I could live up there. But you live down here"],
	"atelier_09":["Berrie","sweet","snow","hot_cocoa","12-21",["Mittens on! No? Take one of mine","Snow is a hush you can touch","I knitted a hat for the hill"],"I saved a snowflake for you. It's in the ice box, with a bow"],
	"atelier_59":["Glint","silly","snow","jelly","01-15",["Shake me and I sneeze sparkles!","I found glitter in my soup. It was my soup's best day","It's not snow, it's confetti that sat down"],"When it's quiet, my glitter settles. I like quiet with you"],
	"atelier_43":["Purl","sleepy","snow","dumplings","02-02",["I'm made of one long yarn and many yawns","Knit one, nap two","If I unravel, just tug me home"],"There's a knot in me I never fixed. It's from missing you"],
	"atelier_30":["Clover","brave","farm","carrot_cake","06-25",["Up with the sun! The sun was late","I wrestled a pumpkin. It was a draw","Dirt washes off. Fun doesn't"],"I planted a row just for you. It came up heart shaped"],
	"atelier_15":["Buzzy","bouncy","farm","pancakes","05-20",["Bzz! That means hello! Bzz bzz! That means hello hello!","So many flowers, so few naps!","I waggle danced the way to your house"],"Bees only dance for family. Watch this"],
	"atelier_16":["Nettie","clever","farm","swiss_roll","08-13",["I can make that. Whatever it is, I can make that","Glue, patience, more glue","I turned a broken chair into two happy shelves"],"I made you something once and hid it. It was too good. I got shy"],
	"atelier_20":["Origami","dreamy","bamboo","mochi","04-09",["I folded the morning in half and saved some","A fold can't be undone, only loved","The wind reads my wings"],"I leave one corner unfolded, in case you want in"],
	"atelier_26":["Sakura","sweet","bamboo","dango","03-30",["Catch a petal before it lands and you get a wish","I wore my best sleeves for no reason. Best reason","The blossoms are early. They heard you were coming"],"Petals fall so there's room for next year. I'll be here"],
	"atelier_39":["Primrose","sassy","bamboo","shortcake","04-15",["A garden party needs three things: cake, cake and me","My hat has its own garden. It needs watering","You're early. How delightful. So am I"],"I send invitations every week. Yours is the only one I sign with a heart"],
	"atelier_29":["Mallow","sleepy","spring","moon_milk","01-22",["Is it bedtime? It's always nearly bedtime","I brought four pillows. You may have five","My pajamas have pajamas"],"I sleep best when I know you had a good day"],
	"atelier_41":["Velvetine","gentle","spring","rose_tea","12-26",["I have been loved very hard. It shows, doesn't it","My left ear was mended with gold thread","Old things are only new things with stories"],"Being real takes a long time. You helped"],
	"atelier_40":["Orion","dreamy","spring","blueberry_float","11-17",["I connected my freckles and got a whale","The stars nap in the daytime. We have that in common","Steam is how water daydreams"],"There's a star with no name. I've been calling it you"],
	"atelier_34":["Lumi","gentle","festival","sushi","08-15",["I light the first lantern and the last one","Every flame is somebody saying I'm here","Mind your ears, they glow too"],"When I'm lost, I look for your window"],
	"atelier_10":["Fae","shy","festival","berry_smoothie","03-21",["I'm only this big on special days","My wings go flutter when somebody's kind","Shh, that flower is asleep"],"Fairies get one true friend per spring. I didn't wait for spring"],
	"atelier_52":["Inka","silly","festival","ramen","07-07",["BAM! POW! Hello!","I can only be sad in black and white","My outline is my best feature"],"In my comic, you always arrive just in time"],
	"atelier_24":["Floss","silly","park","ice_cream","06-30",["I'm ninety percent sugar and ten percent sticky","Hold my balloon! No, the other one! No, me!","I rode the teacups nine times. The ground is a teacup now"],"When the lights go off, I stay and thank the rides"],
	"atelier_60":["Neon","brave","park","pizza","09-29",["New high score! In hopping!","I run on batteries and praise","Player two, get in here!"],"I put our initials on the score board. First place"],
	"atelier_49":["Chibi","bouncy","park","boba_tea","02-11",["I'm small, so the slide is HUGE!","Big eyes, bigger snacks!","Again! Again! Again!"],"I saved you the seat with the best view. I can't see over it anyway"],
	"atelier_55":["Opaline","dreamy","aquarium","jelly","06-18",["Tilt me and I turn into evening","The jellyfish and I have the same tailor","I catch light and forget to give it back"],"I'm a different colour from every side. You like all of them"],
	"atelier_46":["Dottie","clever","aquarium","fish_pie","10-12",["I counted the fish. They counted me back","Half of me is squares. The rest is opinions","That one is called Gerald"],"I made you a map of the calmest fish"],
	"atelier_47":["Pixelle","shy","aquarium","sushi","01-27",["I pause sometimes. I'm just loading courage","The little clownfish hides too. We wave","I saved the game. And this moment"],"You're my save point"],
	"atelier_17":["Comet","clever","lighthouse","parfait","12-14",["That one is a star, that one's a planet, that one's a moth","I named my telescope Barbara","Space is mostly quiet with good lighting"],"I looked for the best thing in the sky. Then I looked down, at you"],
	"atelier_04":["Luna","sleepy","lighthouse","moon_milk","09-22",["I sing the lighthouse to sleep. It sings back","The moon left her slippers at my house","Hush now. The waves are counting sheep"],"I had a bad dream once. You were in it, fixing it"],
	"atelier_48":["Bit","brave","lighthouse","onigiri","11-30",["It's dangerous to go alone! Take a snack!","I have three hearts. I'd share one","Up, up, down, down, hug!"],"The final treasure was a friend. I read ahead"]
}
# Friendship points for levels 1 to 10, and what each level is called.
const LEVELS := [1,3,6,10,15,21,28,36,45,55]
const TITLES := ["New face","Hello friend","Tea friend","Pocket friend","Rainy day friend","Secret friend","Giggle friend","Moonlight friend","Heart friend","Nearly family","Forever friend"]

static func neighbors(place:String)->Array:
	return NEIGHBORS.keys().filter(func(id):return NEIGHBORS[id][2]==place)

static func level(points:int)->int:
	var n:=0
	while n<LEVELS.size() and points>=LEVELS[n]:n+=1
	return n

static func finds(place:String)->Array:return range(15).map(func(i):return "%s_%d"%[place,i])
static func find(id:String)->Array:return FINDS[id.get_slice("_",0)][int(id.get_slice("_",1))]
static func known(id:Variant)->bool:
	return id is String and FINDS.has(id.get_slice("_",0)) and id in finds(id.get_slice("_",0))

# Trees behind and to the left, low things in front, so nothing hides Melody.
const HOUSE := Vector2(-3.5,-3.35)
const TALL := [[-5.7,-4.7],[-.7,-4.8],[3.0,-4.8],[5.7,-4.6],[-5.8,-.7],[-5.8,1.5],[-5.6,3.9]]
const LOW := [[5.8,-1.0],[5.8,1.9],[5.6,4.4],[-3.4,4.8],[-.9,4.9],[2.6,4.9]]
# Around each place: what stands tall, then what sits low. "kind #main #second"
const DECO := {
	"cafe":[["lolly #F28BA6 #FFF9F2","lamp teacup #C98F62","puffs #FFD9C2 #A9744A"],["bush #A7D99A #F28BA6","mug #FFF9F2 #C98F62","beans #6A3F2A #A9704A"]],
	"bakery":[["wheat #E9C069 #C99A45","lamp croissant #B9743F","puffs #FFE3A6 #A9744A"],["loaves #E0A868 #F8E2B8","bush #B9D98A #FFC94D","sacks #F2E2C4 #B9743F"]],
	"flowers":[["giant #FF9FBE #FFD35C","blossom #FFC2D6 #9A6A4A","giant #C9A2E8 #FFE08A"],["posies #FF9FBE #FFD35C","pots #E2A97E #F0718F","posies #9BB8F2 #FFFFFF"]],
	"toyshop":[["lolly #8FD6E8 #FFFFFF","blocks #F0718F #8FC0F5","balloons #FFD35C #F28BA6"],["ball #F0566F #FFE08A","marbles #8E7BE0 #8FD6E8","blocks2 #9BDDAE #FFD35C"]],
	"boutique":[["topiary #9CCB92 #F7B8C8","lamp bow #EDC062","topiary #8FBF9A #C9A2E8"],["boxes #F7B8C8 #C9A2E8","spools #C9A2E8 #F28BA6","bush #A9D39F #FFFFFF"]],
	"library":[["books #8E7BE0 #F28BA6","oak #A9C98A #8A6448","lamp spellbook #7F6A9A"],["bookpile #8FC0F5 #F2C14E","bush #A7C98F #C9A2E8","candles #FFF3DC #F2C14E"]],
	"station":[["puffs #F7F3FF #8C7A86","lamp crescent #6A5A7A","sign #C98F62 #F0718F"],["trunks #C68B5C #8FC0F5","bush #A7CFA0 #FFD35C","milk #DDE6F2 #F28BA6"]],
	"post":[["mailbox #E0566A #FFFFFF","oak #A9D39F #9A6A4A","lamp letter #C9464F"],["parcels #D9A66A #F28BA6","bush #A7D99A #F0566F","pots #8FC0F5 #FFD35C"]],
	"beach":[["palm #7FC98A #B98A58","parasol #FF9FBE #FFFFFF","palm #8FD49A #C99A6B"],["shells #FFB7A8 #E4D2FF","rocks #C9B7A8 #8FE0D8","ball #8FD6E8 #FFE08A"]],
	"forest":[["oak #7FB86A #8A6448","toad #E9394F #FFF3E0","pine #5F9A6A #7A5238"],["ferns #7CC07A #A7DF94","toads #C9A2E8 #FFF3E0","rocks #A9B0A0 #8FC97A"]],
	"lake":[["willow #9BCB7A #8A6B4A","reeds #8FBF6A #A9704A","willow #A9D48A #8A6B4A"],["lilies #7CC98A #FFB7D3","rocks #B4C4CC #8FC97A","reeds #9BCB7A #B97745"]],
	"meadow":[["blossom #FFF3CF #9C7B4E","giant #FFFFFF #F7C948","giant #FFD35C #6A3F2A"],["posies #FFFFFF #F7C948","posies #F0566F #40302C","ferns #A7DF94 #CFF0A0"]],
	"snow":[["snowpine #7FB0A0 #8A6448","snowpine #6FA0A8 #8A6448","lamp snowflake #8FA8D0"],["drifts #FFFFFF #DDEBFA","ice #BFE3FA #FFFFFF","drifts #FFFFFF #F7B8C8"]],
	"farm":[["wheat #F2D58A #C99A45","oak #A7CF7A #8E5B3F","giant #FFC62E #6A3F2A"],["pumpkins #FF9A3D #6FAE62","hay #F2D58A #D9B25A","berries #E9394F #6FAE62"]],
	"bamboo":[["bamboo #9BCB6A #7FA84F","blossom #FFC2D6 #8A5A4A","bamboo #A9D47A #8AB05A"],["stones #B4B8A8 #8FC97A","ferns #8FCB8A #B9E08A","stonelamp #C4C6BC #FFE08A"]],
	"spring":[["blossom #FFCFC0 #9A6A5A","bamboo #A9CF8A #8AB05A","lamp drop #A97A5A"],["stones #B9ADB0 #F7B8C8","buckets #D9AE7A #8FD6E8","bush #A9CFA0 #FFB59A"]],
	"festival":[["lanterns #FF9C7A #C9464F","blossom #F7B8D8 #6A4A5A","lanterns #FFD35C #E0566A"],["candles #FF9FBE #FFE58A","drums #E0566A #EDC062","bush #7FA88A #FFE58A"]],
	"park":[["balloons #FF9FBE #8FD6E8","lolly #FFD35C #F0566F","tent #F0566F #FFF9F2"],["popcorns #F0566F #FFF3CF","ball #8E7BE0 #FFD35C","bush #A7D99A #8FC0F5"]],
	"aquarium":[["coral #FF7F8E #FFC2B8","kelp #7FCBA0 #FFE08A","coral #C9A2E8 #F7B8E0"],["shells #8FE0D8 #F7B8E0","bubbles #DDF6FF #8FC0F5","rocks #8FA8C4 #FF9D7A"]],
	"lighthouse":[["pine #6FA08A #7A5238","lamp star #5C6FA8","pine #7FB09A #7A5238"],["rocks #A9A6B4 #8FC97A","buoys #F0566F #FFFFFF","posies #C9A2E8 #FFE58A"]]}

## Everything in a place Melody walks round: Rect2 on the floor.
## An island, or a secret room behind a tiny door.
const Story := preload("res://play/story_data.gd")
static func about(id:String)->Dictionary:return Story.GARDEN if id==Story.HERE else PLACES.get(id,Magic.ROOMS.get(id,{}))
static func blocks(place:String)->Array[Rect2]:
	var out:Array[Rect2]=[Rect2(HOUSE-Vector2(1.75,1.5),Vector2(3.5,2.9))]
	for spot in about(place).spots:
		if spot[7]>0.:
			var turn:=deg_to_rad(spot[6])
			var size:=Vector2(absf(cos(turn))*spot[7]+absf(sin(turn))*spot[8],absf(sin(turn))*spot[7]+absf(cos(turn))*spot[8])
			out.append(Rect2(Vector2(spot[4],spot[5])-size*.5,size))
	for t in TALL:out.append(Rect2(Vector2(t[0],t[1])-Vector2.ONE*.35,Vector2.ONE*.7))
	return out
