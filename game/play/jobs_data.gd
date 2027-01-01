extends RefCounted
## The 20 jobs, one on each island. How each one is played is in play/jobs.gd.
const RANKS := ["First day","Helper","Proud helper","Star worker","Island expert","Living legend"]
const NEED := [0,1,3,6,10,15] # shifts worked for each rank

# place: [title, what it is like, what to do first, what is said when it went well]
const JOBS := {
	"cafe":["Barista","Two layers, one topping, no spills. The cup is watching.","Hold a jug to pour the drink on the card","This tastes like a hug with foam"],
	"bakery":["Baker","The buns blush when they are ready. Do not let them sulk.","Tap a bun when it turns golden","Still warm! It sighed when I bit it"],
	"flowers":["Florist","Every bunch says something. Please check the spelling.","Tap the flowers on the card","I will put it where the morning lands"],
	"toyshop":["Toy doctor","Nobody is broken here. Some are only in pieces.","Drag each part to its place","It winked at me! Did you see?"],
	"boutique":["Seamstress","Small stitches, big opinions.","Follow the dots with your needle","I have to twirl. Stand back"],
	"library":["Librarian","The books line up by height. They argue about it.","Drag the books from small to tall","Shh. That was perfect. Shh"],
	"station":["Porter","Stack it high, stack it straight, wave it goodbye.","Tap to drop the trunk","Not one wobble! My socks are safe"],
	"post":["Mail carrier","Every letter knows its bag. Help it get there.","Drag each letter to the bag with its mark","It smells of ink and good news"],
	"beach":["Treasure digger","The sand keeps secrets, but only from people who do not tickle it.","Rub the sand away","It was right under my towel!"],
	"forest":["Bedtime keeper","Nine burrows, one bedtime, a lot of excuses.","Tap whoever pops up to tuck them in","Zzz... thank... zzz"],
	"lake":["Choir leader","The frogs sing it first. Then it is your turn.","Listen, then tap the frogs in the same order","Bravo! Ribbit! Bravo!"],
	"meadow":["Shepherd","Lambs go where your hand is not.","Move your finger behind the lambs to guide them home","All home, all fluffy, all counted"],
	"snow":["Snow sculptor","Roll it, stop it, stack it, name it.","Draw circles to roll. Let go when it fits the ring","It has your smile!"],
	"farm":["Farmer","Pull gently. Some of them hold on for a joke.","Pull up what is on the card","Plop! What a sound"],
	"bamboo":["Tea host","One long breath, four full cups.","Hold and move the kettle over the cups","I can hear my own eyelashes. Lovely"],
	"spring":["Bath keeper","Not too hot. Not too cold. Somewhere near a hug.","Hold left for cool, right for warm","I have become a noodle. A happy one"],
	"festival":["Firework maker","Wait for it. Wait for it. Now.","Tap when the rocket is inside the ring","Ooooh. Aaaah. Again!"],
	"park":["Wheel captain","Bring an empty cabin down and mind the little paws.","Tap when an empty cabin is at the bottom","I could see my own house! And yours!"],
	"aquarium":["Fish feeder","Everyone gets their favourite colour. They do check.","Drag each snack to the fish that dreams of it","Blub. That means thank you"],
	"lighthouse":["Light keeper","Hold the light still and the boats find their way.","Drag to turn the light on to the boats","Home before supper, thanks to you"]
}

# The cafe menu grows with your rank: [name, bottom, top, topping, rank it opens at]
const POURS := {"coffee":"#7A4A30","milk":"#FFF6E6","matcha":"#A9C96A","berry":"#F27E9C","sky":"#7FB9F0","honey":"#F4B63F"}
const TOPS := {"heart":"#F0566F","star":"#FFD45E","cloud":"#FFFFFF","blossom":"#FFB7D3"}
const MENU := [["Bunny latte","coffee","milk","heart",0],["Matcha cloud","matcha","milk","cloud",0],["Strawberry blush","berry","milk","heart",0],["Honey nap","honey","milk","star",0],
	["Mossy morning","coffee","matcha","blossom",1],["Rosy espresso","berry","coffee","heart",1],["Sunny bee","milk","honey","blossom",1],
	["Blueberry sky","sky","milk","cloud",2],["Mermaid latte","matcha","sky","star",2],["Sunset au lait","honey","berry","heart",2],
	["Midnight cocoa","coffee","sky","star",3],["Spring picnic","matcha","berry","blossom",3],["Lemon rain","sky","honey","cloud",3],
	["Garden party","berry","matcha","blossom",4],["Golden hour","coffee","honey","star",4],["Bubble dream","sky","berry","heart",4],
	["Tiger tail","honey","coffee","cloud",5],["Cotton candy storm","berry","sky","cloud",5],["Snow bunny","milk","coffee","blossom",5],["The Melody","milk","berry","star",5]]

# Where the cafe can be dressed up: name, [x, height, z, turn, size], then the choices, two for each rank.
const DECOR := {
	"window":["By the door",[-1.55,0.,-1.55,20,3.2],["toy_lamp_toadstool","toy_lamp_tulip","toy_lamp_jar","toy_lamp_moon","toy_lamp_jelly","toy_lamp_lantern","toy_lamp_cloud","toy_lamp_ghost"]],
	"seat":["Cosy corner",[-2.95,0.,2.75,40,4.2],["toy_plush_strawberry","toy_plush_boba","toy_plush_croissant","toy_plush_pudding","toy_plush_peach","toy_plush_dango","toy_plush_frog","toy_plush_pumpkin"]],
	"music":["Music stand",[2.75,0.,-2.25,-20,3.4],["toy_tune_teacup","toy_tune_bunny","toy_tune_bird","toy_tune_pony","toy_tune_duck","toy_tune_rose","toy_tune_star","toy_tune_planet"]],
	"cake":["Cake of the day",[.2,0.,-1.9,0,5.],["dish_shortcake","dish_cupcake","dish_macarons","dish_carrot_cake","dish_swiss_roll","dish_parfait","dish_pudding","dish_cream_puff"]],
	"garden":["Little garden",[5.0,0.,3.1,-30,3.4],["crop_strawberry","crop_tulip","crop_rose","crop_lavender","crop_sunflower","crop_blueberry","crop_pumpkin","crop_starflower"]]
}

static func rank(shifts:int)->int:
	var r:=0
	while r<NEED.size()-1 and shifts>=NEED[r+1]:r+=1
	return r
static func menu(level:int)->Array:return MENU.filter(func(m):return m[4]<=level)
static func choices(slot:String,level:int)->Array:return DECOR[slot][2].slice(0,2+level*2)
