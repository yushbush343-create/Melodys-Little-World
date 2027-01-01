extends RefCounted
## Twenty festival days, one on each island. Every one can be held again on any
## day from the calendar, so nothing is ever missed.
## [name, month-day, island, what it is, the big thing's button, how it moves, Melody's move, sparkle,
##  weather, hour, colours, the little things to collect, what neighbors say]
const DAYS := {
	"newyear":["First Light Day","01-01","lighthouse","The year is new and still has its label on. Ring it in gently.","Ring in the year","ring","cheer","star","fireflies","night",["#F6CF6B","#5C6FA8","#FFF6E8"],"bell",["This year smells of fresh paper","I promised to nap more. I started already"]],
	"mitten":["Lost Mitten Day","01-20","snow","Every lost mitten finds a hand today.","Shake the mitten tree","squash","group_hug","snow","snow","day",["#E9586B","#BFD6F2","#FFFFFF"],"mitten",["I came with one. I am leaving with three","This one has a biscuit in it!"]],
	"hearts":["Heart Post Day","02-14","post","Nobody signs their letters today. Everybody knows.","Open the heart box","pop","heart_hands","heart","clear","day",["#F0566F","#FFD9E1","#FFFFFF"],"letter",["I sent one to everyone. Even the stamp","Mine only says you. I ran out of ink"]],
	"books":["Open Book Night","03-05","library","Tonight the stories come out and stretch.","Wake the big book","squash","ta_da","sparkle","fireflies","night",["#8E7BE0","#F2C14E","#FFF3DC"],"spellbook",["A pirate asked me for directions","I was in a poem for a minute. It was roomy"]],
	"blossom":["Blossom Picnic","03-28","bamboo","The trees throw confetti and never clean up.","Shake the blossom tree","squash","twirl","petal","petals","day",["#FFC2D6","#C9E2B0","#FFFFFF"],"blossom",["Do not move. You have one on your nose. It suits you","I caught nine petals and one bee"]],
	"egg":["Hide and Egg","04-12","meadow","Somebody hid eggs. Somebody forgot where. That somebody was everybody.","Tap the big egg","pop","peekaboo","confetti","petals","day",["#FFD35C","#9BDDAE","#F7B8E0"],"bunny",["I found mine! It was in my hood!","Is it an egg if it wiggles?"]],
	"rain":["Puddle Parade","05-15","lake","Boots on. Umbrellas up. March through every single one.","Spin the umbrella","twirl","hop","drop","rain","day",["#7FC6E8","#FFD75E","#8FD088"],"umbrella",["I am wet up to my opinions","The frogs brought drums!"]],
	"tea":["Grand Tea Day","06-02","cafe","One pot, one hundred cups, no elbows.","Tip the giant pot","tip","sip_tea","steam","clear","day",["#F7B8C8","#FFF6E8","#EDC062"],"teacup",["Pinkies up! Ears too!","I have had eleven cups and I can see tomorrow"]],
	"bubbles":["Bubble Bath Day","06-20","spring","The whole hill is one big bubble bath.","Blow a giant bubble","launch","blow_bubbles","bubble","clear","day",["#CDEBFA","#F9C4E4","#FFFFFF"],"duck",["I have a beard now. It is clean","A bubble followed me here"]],
	"star":["Wish Star Night","07-07","festival","Tie a wish to the tree. The stars take the late shift.","Send your wish up","launch","blow_kiss","star","fireflies","night",["#5C61B8","#FFE58A","#F7B8D8"],"star",["I wished for tonight. It worked!","I cannot tell you. But you are in it"]],
	"icecream":["Melting Day","07-25","beach","Eat faster than the sun. That is the whole sport.","Turn the giant cone","spin","berry_bite","crumb","clear","day",["#FFB7C9","#BDE6D2","#F2C98A"],"lollipop",["It is on my ear. Leave it. It is for later","Three scoops, two paws, no plan"]],
	"splash":["Splash and Bubbles","08-08","aquarium","The whale throws a party. Bring a towel. Bring two.","Splash the whale","squash","surprised","drop","clear","day",["#7FB2E5","#8FE0D8","#FFFFFF"],"whale",["She winked at me. With the big eye","I am dry! Wait. No"]],
	"train":["Little Train Day","08-30","station","The smallest train pulls the biggest day.","Blow the whistle","shuttle","salute","snow","clear","sunset",["#E9586B","#8FC0F5","#F2C14E"],"rainbow",["Choo choo. I waited all year to say that","I have a ticket for every seat. I will use them all"]],
	"harvest":["Big Pumpkin Fair","09-22","farm","Who grew the biggest one? The pumpkin did. It worked very hard.","Knock on the pumpkin","squash","clap","leaves","breeze","day",["#FF9A3D","#6FAE62","#FFE7A8"],"pumpkin",["It has its own weather!","I hugged it. My arms did not meet"]],
	"mushroom":["Mushroom Ball","10-10","forest","The toadstools put on their good dots and dance.","Bounce the dance floor","boing","dance","leaf","fireflies","sunset",["#E9394F","#FFF3E0","#8FC97A"],"toadstool",["I danced with one for an hour. Good listener","Mind the small ones. They lead"]],
	"boo":["Gentle Ghost Night","10-31","boutique","Dress up, say boo softly, and mean it as a compliment.","Say boo","pop","peekaboo","sky","fireflies","night",["#8E7BE0","#FF9A4D","#F3EEFF"],"ghost",["Boo. Sorry. Was that too much?","I came as myself, but spooky"]],
	"lantern":["Bread Lantern Eve","11-11","bakery","Bake a light, share the light, eat the light.","Light the great loaf","squash","heart_hands","crumb","clear","night",["#F2C98A","#B9743F","#FFE7A8"],"croissant",["Mine went out. Then somebody shared. That is the point","It is a lamp AND a snack!"]],
	"toys":["Toy Parade","11-27","toyshop","Every toy gets a drum. Nobody gets a nap.","Wind up the parade","twirl","jumping_jacks","confetti","clear","day",["#F0566F","#8FC0F5","#FFD35C"],"rocket",["Left, right, left, hop, I do not know!","I am the big drum. Ask anyone. They cannot hear you"]],
	"flower":["Winter Bloom Day","12-08","flowers","One flower opens in the cold, only to be polite.","Wake the winter bloom","twirl","smell_flower","petal","snow","day",["#F4F1FF","#F7B8C8","#B8D8C0"],"rose",["It opened! It looked at me first!","Hush. It is stretching"]],
	"cosy":["Cosy Lights Day","12-24","park","One tree, a thousand little lights, everybody close.","Light the big tree","squash","open_gift","sparkle","snow","night",["#5F9A6A","#E9394F","#FFE27A"],"candy",["I made you something. It is a hug. Ready?","The tree is taller than my dreams"]]
}
const BITS := 8 # little things to collect at each festival

static func on(place:String)->String:
	for id in DAYS:
		if DAYS[id][2]==place:return id
	return ""

## The festival of this very day, or nothing.
static func today()->String:
	var d:=Time.get_date_dict_from_system()
	for id in DAYS:
		if DAYS[id][1]=="%02d-%02d"%[d.month,d.day]:return id
	return ""

static func date(id:String)->String:
	const MONTHS := ["January","February","March","April","May","June","July","August","September","October","November","December"]
	return "%s %d"%[MONTHS[int(DAYS[id][1].left(2))-1],int(DAYS[id][1].right(2))]
